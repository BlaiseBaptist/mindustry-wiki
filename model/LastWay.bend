import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./Last.bend as Last
import ./LastFrame.bend as W
import ./LastLead.bend as V
import ./LastQuiet.bend as Q
import ./LastSplit.bend as S
import ./LastTrail.bend as X
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# A trail over the first 39 ticks: which of its blocks leads, and that the time suffices.

def is_nil(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      False{}

# ---- The blocks of the trail after the lead ----

def part_of(+parts: +List<B.Part>, +j: Nat) -> Maybe<&2, B.Part>:
  List.get(&2, B.Part, parts, j)

def cell_of(+w: B.Work, +j: Nat) -> Maybe<&2, B.Cell>:
  List.get(&2, B.Cell, B.cells_of(w), j)

# Block j can still take an item, or has got one it knows nothing about: it handed nothing out yet.
def open_one(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +w: B.Work) -> Bool:
  S.is_sink(p) || V.placed(V.Somewhere{}, X.ready(parts, last, p, j), j, w)

def later(path: +List<Nat>, +far: Nat, +parts: +List<B.Part>, +w: B.Work) -> Bool:
  match path:
    case Nil{}:
      True{}
    case Con{+j, +rest}:
      open_one(parts, S.Pace{is_nil(rest), far}, part_of(parts, j), j, w) && later(rest, far, parts, w)

# It holds nothing.
def bare_one(+p: Maybe<&2, B.Part>, +c: Maybe<&2, B.Cell>) -> Bool:
  S.is_sink(p) || X.vacant(c)

def spare(path: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Bool:
  match path:
    case Nil{}:
      True{}
    case Con{+j, +rest}:
      bare_one(part_of(parts, j), cell_of(w, j)) && spare(rest, parts, w)

# What the laws of LastLead ask of a watched block.
def good_one(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat) -> Bool:
  S.is_sink(p) || (X.plain_part(p) && V.clear(parts, X.ready(parts, last, p, j)))

def good(path: +List<Nat>, +far: Nat, +parts: +List<B.Part>) -> Bool:
  match path:
    case Nil{}:
      True{}
    case Con{+j, +rest}:
      good_one(parts, S.Pace{is_nil(rest), far}, part_of(parts, j), j) && good(rest, far, parts)

def quick_one(k: Nat) -> M.Yes(S.quick(k, M.one())):
  match k:
    case 0n:
      {==}
    case 1n+n:
      {==}

def over_same(p: Maybe<&2, B.Part>, +h: M.Yes(Bool.not(S.is_over(p)))) -> M.Yes(Bool.not(V.overflow(p))):
  match p:
    case Some{B.Gate{B.Over{}, i, n}}:
      h
    case Some{B.Gate{B.Under{}, i, n}}:
      {==}
    case Some{B.Gate{B.Sort{}, i, n}}:
      {==}
    case Some{B.Gate{B.Invert{}, i, n}}:
      {==}
    case Some{B.Track{a, b, c, d, e}}:
      {==}
    case Some{B.Oven{a, b, c, d}}:
      {==}
    case Some{B.Hub{a}}:
      {==}
    case Some{B.Cross{a}}:
      {==}
    case Some{B.Span{a, b, c, d, e}}:
      {==}
    case Some{B.Lifter{a, b, c}}:
      {==}
    case Some{B.Stack{a, b, c}}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}
    case None{}:
      {==}

# No gate is there.
def no_gate(+parts: +List<B.Part>, +i: Nat, +p: Maybe<&2, B.Part>, +ep: {part_of(parts, i) == p : Maybe<&2, B.Part>}, +n: M.Yes(Bool.not(V.overflow(p)))) -> M.Yes(Bool.not(V.overflow(part_of(parts, i)))):
  %Equal.sym(Maybe<&2, B.Part>, part_of(parts, i), p, ep) : M.Yes(Bool.not(V.overflow(_)))
  n

def hands_good(p: Maybe<&2, B.Part>, +far: Nat, +parts: +List<B.Part>, +i: Nat, +j: Nat, +ep: {part_of(parts, i) == p : Maybe<&2, B.Part>}, +h: M.Yes(S.hands(far, parts, p, i, j))) -> M.Yes(good_one(parts, S.Pace{False{}, far}, p, i)):
  match p:
    case Some{B.Track{+speed, +arm, +rot, Some{+to}, False{}}}:
      M.joined(Bool.not(V.overflow(part_of(parts, i))), S.quick(S.soonest(far, 0n, speed), speed), no_gate(parts, i, Some{B.Track{speed, arm, rot, Some{to}, False{}}}, ep, {==}),
        M.left(S.quick(S.soonest(far, 0n, speed), speed), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), rot, B.supply(i), j), h))
    case Some{B.Hub{Con{B.Way{+to, +dir}, +more}}}:
      +slow = B.slow(part_of(parts, to))
      M.joined(Bool.not(V.overflow(part_of(parts, to))), S.quick(X.or_seven(slow, A.pred(S.eight(slow))), M.one()),
        over_same(part_of(parts, to), M.left(Bool.not(S.is_over(part_of(parts, to))), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j), h)), quick_one(X.or_seven(slow, A.pred(S.eight(slow)))))
    case Some{B.Span{True{}, True{}, Some{+way}, +open, +near}}:
      M.joined(Bool.not(V.overflow(part_of(parts, i))), True{}, no_gate(parts, i, Some{B.Span{True{}, True{}, Some{way}, open, near}}, ep, {==}), {==})
    case Some{B.Span{True{}, +pw, None{}, +open, +near}}:
      M.joined(Bool.not(V.overflow(part_of(parts, i))), True{}, no_gate(parts, i, Some{B.Span{True{}, pw, None{}, open, near}}, ep, {==}), {==})
    case Some{B.Span{False{}, +pw, None{}, +open, +near}}:
      M.joined(Bool.not(V.overflow(part_of(parts, i))), True{}, no_gate(parts, i, Some{B.Span{False{}, pw, None{}, open, near}}, ep, {==}), {==})
    case None{}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, None{}, i)), h)
    case Some{B.Track{+speed, +arm, +rot, None{}, +al}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Track{speed, arm, rot, None{}, al}}, i)), h)
    case Some{B.Track{+speed, +arm, +rot, Some{+to}, True{}}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Track{speed, arm, rot, Some{to}, True{}}}, i)), h)
    case Some{B.Hub{Nil{}}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Hub{Nil{}}}, i)), h)
    case Some{B.Span{True{}, False{}, Some{+way}, +open, +near}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Span{True{}, False{}, Some{way}, open, near}}, i)), h)
    case Some{B.Span{False{}, +pw, Some{+way}, +open, +near}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Span{False{}, pw, Some{way}, open, near}}, i)), h)
    case Some{B.Oven{+z0, +z1, +z2, +z3}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Oven{z0, z1, z2, z3}}, i)), h)
    case Some{B.Cross{+z0}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Cross{z0}}, i)), h)
    case Some{B.Gate{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Gate{z0, z1, z2}}, i)), h)
    case Some{B.Lifter{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Lifter{z0, z1, z2}}, i)), h)
    case Some{B.Stack{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Stack{z0, z1, z2}}, i)), h)
    case Some{B.Sink{}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Sink{}}, i)), h)
    case Some{B.Fixed{}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{False{}, far}, Some{B.Fixed{}}, i)), h)

def out_good(p: Maybe<&2, B.Part>, +far: Nat, +parts: +List<B.Part>, +i: Nat, +ep: {part_of(parts, i) == p : Maybe<&2, B.Part>}, +h: M.Yes(S.way_out(far, parts, p))) -> M.Yes(good_one(parts, S.Pace{True{}, far}, p, i)):
  match p:
    case Some{B.Sink{}}:
      {==}
    case Some{B.Track{+speed, +arm, +rot, Some{+to}, False{}}}:
      M.joined(Bool.not(V.overflow(part_of(parts, i))), S.quick(far, speed), no_gate(parts, i, Some{B.Track{speed, arm, rot, Some{to}, False{}}}, ep, {==}), M.left(S.quick(far, speed), S.is_sink(part_of(parts, to)), h))
    case None{}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{True{}, far}, None{}, i)), h)
    case Some{B.Track{+speed, +arm, +rot, None{}, +al}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{True{}, far}, Some{B.Track{speed, arm, rot, None{}, al}}, i)), h)
    case Some{B.Track{+speed, +arm, +rot, Some{+to}, True{}}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{True{}, far}, Some{B.Track{speed, arm, rot, Some{to}, True{}}}, i)), h)
    case Some{B.Oven{+z0, +z1, +z2, +z3}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{True{}, far}, Some{B.Oven{z0, z1, z2, z3}}, i)), h)
    case Some{B.Hub{+z0}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{True{}, far}, Some{B.Hub{z0}}, i)), h)
    case Some{B.Cross{+z0}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{True{}, far}, Some{B.Cross{z0}}, i)), h)
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{True{}, far}, Some{B.Span{z0, z1, z2, z3, z4}}, i)), h)
    case Some{B.Gate{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{True{}, far}, Some{B.Gate{z0, z1, z2}}, i)), h)
    case Some{B.Lifter{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{True{}, far}, Some{B.Lifter{z0, z1, z2}}, i)), h)
    case Some{B.Stack{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{True{}, far}, Some{B.Stack{z0, z1, z2}}, i)), h)
    case Some{B.Fixed{}}:
      H.no_yes(M.Yes(good_one(parts, S.Pace{True{}, far}, Some{B.Fixed{}}, i)), h)

def leads_good(path: +List<Nat>, +far: Nat, +parts: +List<B.Part>, +h: M.Yes(S.leads(path, far, parts))) -> M.Yes(good(path, far, parts)):
  match path:
    case Nil{}:
      {==}
    case Con{+i, Nil{}}:
      M.joined(good_one(parts, S.Pace{True{}, far}, part_of(parts, i), i), True{}, out_good(part_of(parts, i), far, parts, i, {==}, h), {==})
    case Con{+i, Con{+j, +rest}}:
      +a = S.hands(far, parts, part_of(parts, i), i, j)
      +b = S.leads(j <> rest, far, parts)
      M.joined(good_one(parts, S.Pace{False{}, far}, part_of(parts, i), i), good(j <> rest, far, parts), hands_good(part_of(parts, i), far, parts, i, j, {==}, M.left(a, b, h)), leads_good(j <> rest, far, parts, M.right(a, b, h)))

# ---- One block's own update when it holds nothing ----

def less_one(s: Bool, a: Nat, +b: Nat, +h: M.Yes(Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, 1n+b)), 1n))) -> M.Yes(Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, b)), 0n)):
  match s:
    case False{}:
      (%A.add_succ(a, b) : M.Yes(Nat.is_eq(_, 1n))
        h)
    case True{}:
      (%A.add_succ(a, b) : M.Yes(Nat.is_eq(1n+_, 1n))
        h)

# A block that stands once in the order, taken from its head.
def pop_some(+y: V.Eye, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(V.placed(V.Somewhere{}, y, i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(V.placed(V.Midway{}, y, i, B.Work{cells, done, rest, sold, wrong, lost})):
  +s = B.asleep(List.get(&2, B.Cell, cells, i))
  +e = V.eye(y, List.get(&2, B.Cell, cells, i))
  +a = V.tally(done, i)
  +b = V.tally(rest, i)
  +g = {(%A.is_eq_refl(i) : M.Yes(e && Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, Nat.add(M.ones(_), b))), 1n))
    h) : M.Yes(e && Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, 1n+b)), 1n))}
  M.joined(e, V.lined(V.Midway{}, s, a, b), M.left(e, Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, 1n+b)), 1n), g), less_one(s, a, b, M.right(e, Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, 1n+b)), 1n), g)))

def both_ones(s: Bool, a: Nat, b: Nat, +h: M.Yes(Nat.is_eq(b, 1n) && Nat.is_eq(Nat.add(M.ones(s), a), 0n))) -> M.Yes(Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, b)), 1n)):
  match s a b:
    case False{} 0n b:
      M.left(Nat.is_eq(b, 1n), True{}, h)
    case False{} 1n++a +b:
      H.no_yes(M.Yes(Nat.is_eq(1n+Nat.add(a, b), 1n)), M.right(Nat.is_eq(b, 1n), False{}, h))
    case True{} +a +b:
      H.no_yes(M.Yes(Nat.is_eq(1n+Nat.add(a, b), 1n)), M.right(Nat.is_eq(b, 1n), False{}, h))

def both_done(s: Bool, a: Nat, b: Nat, +h: M.Yes(Nat.is_eq(Nat.add(M.ones(s), b), 0n) && Nat.is_eq(a, 1n))) -> M.Yes(Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, b)), 1n)):
  match s a b:
    case False{} +a 0n:
      %Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a)) : M.Yes(Nat.is_eq(_, 1n))
      h
    case False{} +a 1n++b:
      H.no_yes(M.Yes(Nat.is_eq(Nat.add(a, 1n+b), 1n)), h)
    case True{} +a +b:
      H.no_yes(M.Yes(Nat.is_eq(1n+Nat.add(a, b), 1n)), h)

def wait_some(w: B.Work, +y: V.Eye, +j: Nat, +h: M.Yes(V.placed(V.Awaits{}, y, j, w))) -> M.Yes(V.placed(V.Somewhere{}, y, j, w)):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +c = List.get(&2, B.Cell, cells, j)
      +s = B.asleep(c)
      M.joined(V.eye(y, c), V.lined(V.Somewhere{}, s, V.tally(done, j), V.tally(todo, j)), M.left(V.eye(y, c), V.lined(V.Awaits{}, s, V.tally(done, j), V.tally(todo, j)), h),
        both_ones(s, V.tally(done, j), V.tally(todo, j), M.right(V.eye(y, c), V.lined(V.Awaits{}, s, V.tally(done, j), V.tally(todo, j)), h)))

def done_some(w: B.Work, +y: V.Eye, +j: Nat, +h: M.Yes(V.placed(V.Updated{}, y, j, w))) -> M.Yes(V.placed(V.Somewhere{}, y, j, w)):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +c = List.get(&2, B.Cell, cells, j)
      +s = B.asleep(c)
      M.joined(V.eye(y, c), V.lined(V.Somewhere{}, s, V.tally(done, j), V.tally(todo, j)), M.left(V.eye(y, c), V.lined(V.Updated{}, s, V.tally(done, j), V.tally(todo, j)), h),
        both_done(s, V.tally(done, j), V.tally(todo, j), M.right(V.eye(y, c), V.lined(V.Updated{}, s, V.tally(done, j), V.tally(todo, j)), h)))

def same_sleep(c: B.Cell) -> {B.cell_asleep(c) == B.asleep(Some{c}) : Bool}:
  match c:
    case B.Belt{z0, z1, z2}:
      {==}
    case B.Smelt{z0, z1, z2, z3, z4}:
      {==}
    case B.Held{z0, z1, z2, z3, z4, z5, z6}:
      {==}
    case B.Lanes{z0, z1, z2, z3, z4}:
      {==}
    case B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}:
      {==}
    case B.Flips{z0, z1, z2, z3}:
      {==}
    case B.Lift{z0, z1, z2}:
      {==}
    case B.Tray{z0, z1, z2, z3, z4, z5}:
      {==}
    case B.Still{}:
      {==}

# After its own update the block has its place again, or sleeps.
def own_place(gone: Bool, +c: B.Cell, +i: Nat, w: B.Work, +y0: V.Eye, +y: V.Eye, +eg: {B.cell_asleep(c) == gone : Bool}, +h: M.Yes(V.placed(V.Midway{}, y0, i, w)), +hc: M.Yes(V.eye(y, Some{c}))) ->
    M.Yes(V.placed(V.Somewhere{}, y, i, B.settle(i, B.Moved{c, w}))):
  match gone w:
    case False{} +w:
      done_some(B.settle(i, B.Moved{c, w}), y, i, Q.own_awake(c, i, w, y0, y, h, hc, eg, Equal.trans(Bool, B.asleep(Some{c}), B.cell_asleep(c), False{}, Equal.sym(Bool, B.cell_asleep(c), B.asleep(Some{c}), same_sleep(c)), eg)))
    case True{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      %Equal.sym(Bool, B.cell_asleep(c), True{}, eg) : M.Yes(V.placed(V.Somewhere{}, y, i, B.requeue(_, c, i, B.Work{cells, done, todo, sold, wrong, lost})))
      +s = B.asleep(List.get(&2, B.Cell, cells, i))
      +e = V.eye(y0, List.get(&2, B.Cell, cells, i))
      +a = V.tally(done, i)
      +b = V.tally(todo, i)
      +l = V.lined(V.Midway{}, s, a, b)
      +z = {Q.place_new(s, a, b, M.right(e, l, h)) : M.Both({a == 0n : Nat}, {b == 0n : Nat})}
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, c), i), Some{c}, V.get_same(cells, i, c, i, A.is_eq_refl(i), y0, M.left(e, l, h))) :
        M.Yes(V.eye(y, _) && Nat.is_eq(Nat.add(M.ones(B.asleep(_)), Nat.add(a, V.tally(M.swap(todo), i))), 1n))
      %Equal.sym(Bool, B.asleep(Some{c}), True{}, Equal.trans(Bool, B.asleep(Some{c}), B.cell_asleep(c), True{}, Equal.sym(Bool, B.cell_asleep(c), B.asleep(Some{c}), same_sleep(c)), eg)) :
        M.Yes(V.eye(y, Some{c}) && Nat.is_eq(Nat.add(M.ones(_), Nat.add(a, V.tally(M.swap(todo), i))), 1n))
      %Equal.sym(Nat, V.tally(M.swap(todo), i), b, V.tally_swap(todo, i)) : M.Yes(V.eye(y, Some{c}) && Nat.is_eq(1n+Nat.add(a, _), 1n))
      %Equal.sym(Nat, a, 0n, T.first({a == 0n : Nat}, {b == 0n : Nat}, z)) : M.Yes(V.eye(y, Some{c}) && Nat.is_eq(1n+Nat.add(_, b), 1n))
      %Equal.sym(Nat, b, 0n, T.second({a == 0n : Nat}, {b == 0n : Nat}, z)) : M.Yes(V.eye(y, Some{c}) && Nat.is_eq(1n+_, 1n))
      M.joined(V.eye(y, Some{c}), True{}, hc, {==})

def idle_place(r: B.Moved, +i: Nat, +w: B.Work, +y: V.Eye, +h: M.Yes(V.placed(V.Midway{}, y, i, w)), x: X.Idle(r, w, y)) -> M.Yes(V.placed(V.Somewhere{}, y, i, B.settle(i, r))):
  match r:
    case B.Moved{+c, +v}:
      (+e, +q) = x
      %Equal.sym(B.Work, v, w, q) : M.Yes(V.placed(V.Somewhere{}, y, i, B.settle(i, B.Moved{c, _})))
      own_place(B.cell_asleep(c), c, i, w, y, y, {==}, h, e)

def idle_own(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +ec: {List.get(&2, B.Cell, cells, i) == cell : Maybe<&2, B.Cell>}, +pl: M.Yes(X.plain_part(part)), +va: M.Yes(X.vacant(cell)),
  +h: M.Yes(V.placed(V.Somewhere{}, X.ready(parts, last, part, i), i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) ->
    M.Yes(V.placed(V.Somewhere{}, X.ready(parts, last, part, i), i, B.visit(cell, part, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match part cell:
    case +part None{}:
      H.no_yes(M.Yes(V.placed(V.Somewhere{}, X.ready(parts, last, part, i), i, B.visit(None{}, part, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))), va)
    case None{} Some{+c}:
      +y = X.ready(parts, last, None{}, i)
      Empty.absurd(M.Yes(V.placed(V.Somewhere{}, y, i, B.visit(Some{c}, None{}, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))), X.odd_kind(c, 7n, M.one(), i, va, (%ec : M.Yes(V.eye(y, _))
        V.placed_eye(B.Work{cells, done, i <> rest, sold, wrong, lost}, V.Somewhere{}, y, i, h))))
    case Some{+p} Some{+c}:
      +y = X.ready(parts, last, Some{p}, i)
      +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      idle_place(B.update(Some{p}, c, parts, t, i, w), i, w, y, pop_some(y, cells, done, i, rest, sold, wrong, lost, h),
        X.idle_step(p, c, parts, t, i, w, X.width(parts, Some{p}, X.count(parts, last, Some{p})), X.speed_part(Some{p}), X.skip_part(Some{p}, i), pl, va, (%ec : M.Yes(V.eye(y, _))
          V.placed_eye(B.Work{cells, done, i <> rest, sold, wrong, lost}, V.Somewhere{}, y, i, h))))

# ---- Every block after the lead, through one visit ----

def one_visit(same: Bool, +j: Nat, +last: S.Pace, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +e: {Nat.is_eq(i, j) == same : Bool}, +h: M.Yes(V.placed(V.Somewhere{}, X.ready(parts, last, part_of(parts, j), j), j, B.Work{cells, done, i <> rest, sold, wrong, lost})), +pl: M.Yes(X.plain_part(part_of(parts, j))), +np: M.Yes(V.clear(parts, X.ready(parts, last, part_of(parts, j), j))),
  +va: M.Yes(X.vacant(List.get(&2, B.Cell, cells, j)))) ->
    M.Yes(V.placed(V.Somewhere{}, X.ready(parts, last, part_of(parts, j), j), j, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match same:
    case False{}:
      +y = X.ready(parts, last, part_of(parts, j), j)
      V.visit_seen(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, V.Sits{V.Somewhere{}}, y, j, np, e, Q.pop_other(V.Somewhere{}, y, j, cells, done, i, rest, sold, wrong, lost, e, h))
    case True{}:
      +q = M.nat_sound(i, j, e)
      +r = Equal.sym(Nat, i, j, q)
      %q : M.Yes(V.placed(V.Somewhere{}, X.ready(parts, last, part_of(parts, _), _), _, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})))
      idle_own(part_of(parts, i), List.get(&2, B.Cell, cells, i), parts, last, t, cells, done, i, rest, sold, wrong, lost, {==}, (%r : M.Yes(X.plain_part(part_of(parts, _)))
        pl), (%r : M.Yes(X.vacant(List.get(&2, B.Cell, cells, _)))
        va), (%r : M.Yes(V.placed(V.Somewhere{}, X.ready(parts, last, part_of(parts, _), _), _, B.Work{cells, done, i <> rest, sold, wrong, lost}))
        h))

def one_later(same: Bool, +j: Nat, +last: S.Pace, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +e: {Nat.is_eq(i, j) == same : Bool}, +h: M.Yes(open_one(parts, last, part_of(parts, j), j, B.Work{cells, done, i <> rest, sold, wrong, lost})), +g: M.Yes(good_one(parts, last, part_of(parts, j), j)), +b: M.Yes(bare_one(part_of(parts, j), List.get(&2, B.Cell, cells, j)))) ->
    M.Yes(open_one(parts, last, part_of(parts, j), j, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  +sk = S.is_sink(part_of(parts, j))
  +y = X.ready(parts, last, part_of(parts, j), j)
  +w = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
  +v = B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})
  +pl = X.plain_part(part_of(parts, j))
  +cl = V.clear(parts, y)
  W.or_else(sk, V.placed(V.Somewhere{}, y, j, w), M.Yes(sk || V.placed(V.Somewhere{}, y, j, v)), h, a => W.or_left(sk, V.placed(V.Somewhere{}, y, j, v), a),
    +p => W.or_else(sk, pl && cl, M.Yes(sk || V.placed(V.Somewhere{}, y, j, v)), g, a => W.or_left(sk, V.placed(V.Somewhere{}, y, j, v), a),
      +c => W.or_else(sk, X.vacant(List.get(&2, B.Cell, cells, j)), M.Yes(sk || V.placed(V.Somewhere{}, y, j, v)), b, a => W.or_left(sk, V.placed(V.Somewhere{}, y, j, v), a),
        +x => W.or_right(sk, V.placed(V.Somewhere{}, y, j, v), one_visit(same, j, last, parts, t, cells, done, i, rest, sold, wrong, lost, e, p, M.left(pl, cl, c), M.right(pl, cl, c), x)))))

def later_visit(path: +List<Nat>, +far: Nat, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(later(path, far, parts, B.Work{cells, done, i <> rest, sold, wrong, lost})), +g: M.Yes(good(path, far, parts)), +b: M.Yes(spare(path, parts, B.Work{cells, done, i <> rest, sold, wrong, lost}))) ->
    M.Yes(later(path, far, parts, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match path:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +w = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +v = B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})
      +l = {S.Pace{is_nil(r), far} : S.Pace}
      +p = part_of(parts, j)
      M.joined(open_one(parts, l, p, j, v), later(r, far, parts, v),
        one_later(Nat.is_eq(i, j), j, l, parts, t, cells, done, i, rest, sold, wrong, lost, {==}, M.left(open_one(parts, l, p, j, w), later(r, far, parts, w), h), M.left(good_one(parts, l, p, j), good(r, far, parts), g), M.left(bare_one(p, cell_of(w, j)), spare(r, parts, w), b)),
        later_visit(r, far, parts, t, cells, done, i, rest, sold, wrong, lost, M.right(open_one(parts, l, p, j, w), later(r, far, parts, w), h), M.right(good_one(parts, l, p, j), good(r, far, parts), g), M.right(bare_one(p, cell_of(w, j)), spare(r, parts, w), b)))

# ---- Where the item is, and whether the time suffices ----

# Gone: something other than silicon got out, or the update loop failed. Hopes: no block of the trail is known
# to hold an item, and hope says that its inlet is not due yet. Leads: block i holds one and hands it on within 1 + k updates; more are the blocks after it.
# waits: its update of this tick is still to come.
type Spot is Data:
  Gone{}
  Hopes{}
  Leads{waits: Bool, i: Nat, k: Nat, more: +List<Nat>}

def line_of(aw: Bool) -> V.Line:
  match aw:
    case True{}:
      V.Awaits{}
    case False{}:
      V.Somewhere{}

# How many updates it takes at most until the last block has the item.
def cost(k: Nat, more: +List<Nat>, +far: Nat, +parts: +List<B.Part>) -> Nat:
  match more:
    case Nil{}:
      0n
    case Con{j, r}:
      1n+Nat.add(k, S.waits(j <> r, far, parts))

# n updates, one a tick, in d ticks with the present one; without it if this tick's is done.
def in_time(aw: Bool, n: Nat, d: Nat) -> Bool:
  match aw:
    case True{}:
      Nat.is_le(n, d)
    case False{}:
      Nat.is_le(1n+n, d)

def last_count(more: +List<Nat>, k: Nat, n: Nat) -> Bool:
  match more:
    case Nil{}:
      Nat.is_eq(k, n)
    case Con{j, r}:
      True{}

def pace(more: +List<Nat>, far: Nat) -> S.Pace:
  S.Pace{is_nil(more), far}

def Stage(s: Spot, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work) -> Data:
  match s:
    case Gone{}:
      M.Yes(W.broken(w))
    case Hopes{}:
      M.Both(M.Yes(later(path, far, parts, w)), M.Both(M.Yes(S.leads(path, far, parts)), M.Both(M.Yes(S.distinct(path)), M.Both(M.Yes(Nat.is_le(1n+S.waits(path, far, parts), d)), M.Yes(hope)))))
    case Leads{+aw, +i, +k, +more}:
      M.Both(M.Yes(V.placed(line_of(aw), X.full(parts, part_of(parts, i), i, k), i, w)), M.Both(M.Yes(later(more, far, parts, w)), M.Both(M.Yes(S.leads(i <> more, far, parts)), M.Both(M.Yes(S.distinct(i <> more)),
        M.Both(M.Yes(in_time(aw, cost(k, more, far, parts), d)), M.Both(M.Yes(last_count(more, k, X.count(parts, pace(more, far), part_of(parts, i)))), M.Yes(Bool.not(aw) || warm)))))))

# No later block holds anything.
def bare_spot(s: Spot, +path: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Bool:
  match s:
    case Gone{}:
      True{}
    case Hopes{}:
      spare(path, parts, w)
    case Leads{aw, i, k, more}:
      spare(more, parts, w)

def Tight(+s: Spot, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(Stage(s, path, far, d, hope, warm, parts, w), M.Yes(bare_spot(s, path, parts, w)))

def Somehow(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work) -> Type:
  &s:Spot -> Stage(s, path, far, d, hope, warm, parts, w)

def Tightly(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work) -> Type:
  &s:Spot -> Tight(s, path, far, d, hope, warm, parts, w)

# ---- The lead is the furthest block that holds something ----

def or_type(a: Bool, -b: Bool, -P: Type, e: M.Yes(a || b), f: M.Yes(a) -> P, g: M.Yes(b) -> P) -> P:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(e)

def eight_succ(b: Bool) -> {S.eight(b) == 1n+A.pred(S.eight(b)) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def wait_succ(p: Maybe<&2, B.Part>, +far: Nat, +parts: +List<B.Part>) -> {S.wait(far, parts, p) == 1n+A.pred(S.wait(far, parts, p)) : Nat}:
  match p:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      {==}
    case Some{B.Hub{Nil{}}}:
      {==}
    case Some{B.Hub{Con{B.Way{+to, dir}, more}}}:
      eight_succ(B.slow(List.get(&2, B.Part, parts, to)))
    case Some{B.Span{phase, powered, Some{w}, open, near}}:
      {==}
    case Some{B.Span{phase, powered, None{}, open, near}}:
      {==}
    case Some{B.Oven{a, b, c, d}}:
      {==}
    case Some{B.Cross{a}}:
      {==}
    case Some{B.Gate{a, b, c}}:
      {==}
    case Some{B.Lifter{a, b, c}}:
      {==}
    case Some{B.Stack{a, b, c}}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}
    case None{}:
      {==}

def cost_waits(more: +List<Nat>, +i: Nat, +far: Nat, +parts: +List<B.Part>) -> {S.waits(i <> more, far, parts) == cost(X.count(parts, pace(more, far), part_of(parts, i)), more, far, parts) : Nat}:
  match more:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(z, S.waits(j <> r, far, parts)), S.wait(far, parts, part_of(parts, i)), 1n+A.pred(S.wait(far, parts, part_of(parts, i))), wait_succ(part_of(parts, i), far, parts))

def count_kept(more: +List<Nat>, +n: Nat) -> M.Yes(last_count(more, n, n)):
  match more:
    case Nil{}:
      A.is_eq_refl(n)
    case Con{j, r}:
      {==}

def none_left(a: Bool, +b: Bool, +e: {(a || b) == False{} : Bool}) -> M.Yes(Bool.not(a)):
  match a:
    case True{}:
      H.no_yes(M.Yes(False{}), Equal.sym(Bool, True{}, False{}, e))
    case False{}:
      {==}

def none_right(a: Bool, b: Bool, +e: {(a || b) == False{} : Bool}) -> M.Yes(Bool.not(b)):
  match a b:
    case True{} +b:
      H.no_yes(M.Yes(Bool.not(b)), Equal.sym(Bool, True{}, False{}, e))
    case False{} True{}:
      H.no_yes(M.Yes(False{}), Equal.sym(Bool, True{}, False{}, e))
    case False{} False{}:
      {==}

def fits_none(p: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>, +i: Nat, +parts: +List<B.Part>, +h: M.Yes(H.fits(p, Q.some_part(p), c, i, parts, Q.raws(parts)))) -> M.Yes(X.no_silicon(c)):
  match p c:
    case Some{+p} Some{B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}}:
      X.no_sil(coal, sand, silicon, M.left(H.store_ok(Q.rawk(), coal, sand, silicon), H.queue_ok(Q.rawk(), buffer), h))
    case p None{}:
      {==}
    case None{} Some{B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}}:
      H.no_yes(M.Yes(X.no_silicon(Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}})), h)
    case p Some{B.Belt{z0, z1, z2}}:
      {==}
    case p Some{B.Smelt{z0, z1, z2, z3, z4}}:
      {==}
    case p Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}:
      {==}
    case p Some{B.Lanes{z0, z1, z2, z3, z4}}:
      {==}
    case p Some{B.Flips{z0, z1, z2, z3}}:
      {==}
    case p Some{B.Lift{z0, z1, z2}}:
      {==}
    case p Some{B.Tray{z0, z1, z2, z3, z4, z5}}:
      {==}
    case p Some{B.Still{}}:
      {==}

# The same place in the order, seen with another eye.
def new_eye(w: B.Work, +l: V.Line, +y: V.Eye, +z: V.Eye, +j: Nat, +h: M.Yes(V.placed(l, y, j, w)), +e: M.Yes(V.eye(z, cell_of(w, j)))) -> M.Yes(V.placed(l, z, j, w)):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +c = List.get(&2, B.Cell, cells, j)
      +n = V.lined(l, B.asleep(c), V.tally(done, j), V.tally(todo, j))
      M.joined(V.eye(z, c), n, e, M.right(V.eye(y, c), n, h))

def first_bare(b: Bool, +i: Nat, +more: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +e: {bare_one(part_of(parts, i), cell_of(w, i)) == b : Bool}, +h: M.Yes(later(i <> more, far, parts, w)), +sp: M.Yes(spare(more, parts, w)),
  +l: M.Yes(S.leads(i <> more, far, parts)), +di: M.Yes(S.distinct(i <> more)), +ti: M.Yes(Nat.is_le(1n+S.waits(i <> more, far, parts), d)), +ho: M.Yes(hope), +hw: M.Yes(H.sane(parts, Q.raws(parts), w))) -> Tightly(i <> more, far, d, hope, warm, parts, w):
  match b:
    case True{}:
      (Hopes{}, ((h, (l, (di, (ti, ho)))), M.joined(bare_one(part_of(parts, i), cell_of(w, i)), spare(more, parts, w), e, sp)))
    case False{}:
      +p = part_of(parts, i)
      +pc = pace(more, far)
      +sk = S.is_sink(p)
      +va = X.vacant(cell_of(w, i))
      +n = X.count(parts, pc, p)
      +y = X.ready(parts, pc, p, i)
      +pl = {X.not_sink(sk, V.placed(V.Somewhere{}, y, i, w), none_left(sk, va, e), M.left(open_one(parts, pc, p, i, w), later(more, far, parts, w), h)) : M.Yes(V.placed(V.Somewhere{}, y, i, w))}
      (Leads{False{}, i, n, more}, ((new_eye(w, V.Somewhere{}, y, X.full(parts, p, i, n), i, pl,
          X.filled(cell_of(w, i), X.kind_part(p), X.width(parts, p, n), X.speed_part(p), X.skip_part(p, i), X.wide_ready(p, pc, parts), none_right(sk, va, e), fits_none(p, cell_of(w, i), i, parts, Q.fits_at(parts, i, p, w, {==}, hw)), V.placed_eye(w, V.Somewhere{}, y, i, pl))),
        (M.right(open_one(parts, pc, p, i, w), later(more, far, parts, w), h), (l, (di, ((%cost_waits(more, i, far, parts) : M.Yes(Nat.is_le(1n+_, d))
          ti), (count_kept(more, n), {==})))))), sp))

def less_time(+a: Nat, +b: Nat, +d: Nat, +h: M.Yes(Nat.is_le(1n+Nat.add(a, b), d))) -> M.Yes(Nat.is_le(1n+b, d)):
  A.le_trans(1n+b, 1n+Nat.add(a, b), d, A.le_add_l(a, b), h)

def tight_more(s: Spot, +i: Nat, +j: Nat, +r: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(later(i <> (j <> r), far, parts, w)),
  +l: M.Yes(S.leads(i <> (j <> r), far, parts)), +di: M.Yes(S.distinct(i <> (j <> r))), +ti: M.Yes(Nat.is_le(1n+S.waits(i <> (j <> r), far, parts), d)), +ho: M.Yes(hope), +hw: M.Yes(H.sane(parts, Q.raws(parts), w)), x: Tight(s, j <> r, far, d, hope, warm, parts, w)) ->
    Tightly(i <> (j <> r), far, d, hope, warm, parts, w):
  match s:
    case Gone{}:
      (Gone{}, x)
    case Leads{+aw, +m, +k, +more}:
      (Leads{aw, m, k, more}, x)
    case Hopes{}:
      first_bare(bare_one(part_of(parts, i), cell_of(w, i)), i, j <> r, far, d, hope, warm, parts, w, {==}, h, T.second(Stage(Hopes{}, j <> r, far, d, hope, warm, parts, w), M.Yes(spare(j <> r, parts, w)), x), l, di, ti, ho, hw)

def tight_with(+i: Nat, +j: Nat, +r: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(later(i <> (j <> r), far, parts, w)),
  +l: M.Yes(S.leads(i <> (j <> r), far, parts)), +di: M.Yes(S.distinct(i <> (j <> r))), +ti: M.Yes(Nat.is_le(1n+S.waits(i <> (j <> r), far, parts), d)), +ho: M.Yes(hope), +hw: M.Yes(H.sane(parts, Q.raws(parts), w)), g: Tightly(j <> r, far, d, hope, warm, parts, w)) ->
    Tightly(i <> (j <> r), far, d, hope, warm, parts, w):
  (+s, x) = g
  tight_more(s, i, j, r, far, d, hope, warm, parts, w, h, l, di, ti, ho, hw, x)

# From blocks that may hold something to a lead with only empty blocks after it.
def tighten(path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(later(path, far, parts, w)),
  +l: M.Yes(S.leads(path, far, parts)), +di: M.Yes(S.distinct(path)), +ti: M.Yes(Nat.is_le(1n+S.waits(path, far, parts), d)), +ho: M.Yes(hope), +hw: M.Yes(H.sane(parts, Q.raws(parts), w))) -> Tightly(path, far, d, hope, warm, parts, w):
  match path:
    case Nil{}:
      (Gone{}, Empty.absurd(Tight(Gone{}, Nil{}, far, d, hope, warm, parts, w), M.clash(l)))
    case Con{+i, Nil{}}:
      first_bare(bare_one(part_of(parts, i), cell_of(w, i)), i, Nil{}, far, d, hope, warm, parts, w, {==}, h, {==}, l, di, ti, ho, hw)
    case Con{+i, Con{+j, +r}}:
      tight_with(i, j, r, far, d, hope, warm, parts, w, h, l, di, ti, ho, hw,
        tighten(j <> r, far, d, hope, warm, parts, w, M.right(open_one(parts, pace(j <> r, far), part_of(parts, i), i, w), later(j <> r, far, parts, w), h), M.right(S.hands(far, parts, part_of(parts, i), i, j), S.leads(j <> r, far, parts), l),
          M.right(Bool.not(B.has_nat(j <> r, i)), S.distinct(j <> r), di), less_time(S.wait(far, parts, part_of(parts, i)), S.waits(j <> r, far, parts), d, ti), ho, hw))

# ---- The lead's own visit ----

def not_same(b: Bool, +r: Bool, +e: M.Yes(Bool.not(b || r))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      H.no_yes({True{} == False{} : Bool}, e)
    case False{}:
      {==}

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

def apart(+i: Nat, +j: Nat, +r: +List<Nat>, +h: M.Yes(S.distinct(i <> (j <> r)))) -> {Nat.is_eq(i, j) == False{} : Bool}:
  %eq_flip(j, i) : {_ == False{} : Bool}
  not_same(Nat.is_eq(j, i), B.has_nat(r, i), M.left(Bool.not(B.has_nat(j <> r, i)), S.distinct(j <> r), h))

def time_next(aw: Bool, +k: Nat, +b: Nat, +d: Nat, +h: M.Yes(in_time(aw, 1n+Nat.add(k, b), d))) -> M.Yes(Nat.is_le(1n+b, d)):
  match aw:
    case True{}:
      less_time(k, b, d, h)
    case False{}:
      less_time(1n+k, b, d, h)

def time_less(aw: Bool, +k: Nat, +b: Nat, +d: Nat, +h: M.Yes(in_time(aw, 1n+Nat.add(1n+k, b), d))) -> M.Yes(in_time(False{}, 1n+Nat.add(k, b), d)):
  match aw:
    case True{}:
      h
    case False{}:
      less_time(1n, 1n+Nat.add(k, b), d, h)

def time_same(aw: Bool, warm: Bool, +n: Nat, +d: Nat, +c: M.Yes(Bool.not(aw) || warm), +w: M.Yes(Bool.not(warm)), +h: M.Yes(in_time(aw, n, d))) -> M.Yes(in_time(False{}, n, d)):
  match aw warm:
    case False{} warm:
      h
    case True{} True{}:
      H.no_yes(M.Yes(in_time(False{}, n, d)), w)
    case True{} False{}:
      H.no_yes(M.Yes(in_time(False{}, n, d)), c)

# What is known of the lead i and of the block j after it, but for the lead's own cell.
def Behind(+i: Nat, +j: Nat, +r: +List<Nat>, +far: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(M.Yes(later(j <> r, far, parts, w)), M.Both(M.Yes(S.leads(i <> (j <> r), far, parts)), M.Yes(S.distinct(i <> (j <> r)))))

def lead_less(k: Nat, +aw: Bool, +c: B.Cell, +v: B.Work, +i: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +y0: V.Eye,
  +x: M.Yes(X.less(k, parts, part_of(parts, i), i, c)), +mid: M.Yes(V.placed(V.Midway{}, y0, i, v)), +b: Behind(i, j, r, far, parts, B.settle(i, B.Moved{c, v})), +ti: M.Yes(in_time(aw, cost(k, j <> r, far, parts), d))) ->
    Somehow(path, far, d, hope, warm, parts, B.settle(i, B.Moved{c, v})):
  match k:
    case 0n:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.settle(i, B.Moved{c, v}))), M.clash(x)))
    case 1n++n:
      (+la, b2) = b
      (+le, +di) = b2
      (Leads{False{}, i, n, j <> r}, (own_place(B.cell_asleep(c), c, i, v, y0, X.full(parts, part_of(parts, i), i, n), {==}, mid, x), (la, (le, (di, (time_less(aw, n, S.waits(j <> r, far, parts), d, ti), ({==}, {==})))))))

def lead_same(+k: Nat, +aw: Bool, +c: B.Cell, +v: B.Work, +i: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +y0: V.Eye,
  +x: M.Yes(Bool.not(warm) && V.eye(X.full(parts, part_of(parts, i), i, k), Some{c})), +mid: M.Yes(V.placed(V.Midway{}, y0, i, v)), +b: Behind(i, j, r, far, parts, B.settle(i, B.Moved{c, v})), +ti: M.Yes(in_time(aw, cost(k, j <> r, far, parts), d)), +cw: M.Yes(Bool.not(aw) || warm)) ->
    Somehow(path, far, d, hope, warm, parts, B.settle(i, B.Moved{c, v})):
  (+la, b2) = b
  (+le, +di) = b2
  +e = V.eye(X.full(parts, part_of(parts, i), i, k), Some{c})
  (Leads{False{}, i, k, j <> r}, (own_place(B.cell_asleep(c), c, i, v, y0, X.full(parts, part_of(parts, i), i, k), {==}, mid, M.right(Bool.not(warm), e, x)), (la, (le, (di, (time_same(aw, warm, cost(k, j <> r, far, parts), d, cw, M.left(Bool.not(warm), e, x), ti), ({==}, {==})))))))

def lead_on(+k: Nat, +aw: Bool, +c: B.Cell, +v: B.Work, +i: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>,
  +x: M.Yes(V.placed(V.Somewhere{}, X.full(parts, part_of(parts, j), j, X.count(parts, pace(r, far), part_of(parts, j))), j, v)), +b: Behind(i, j, r, far, parts, B.settle(i, B.Moved{c, v})), +ti: M.Yes(in_time(aw, cost(k, j <> r, far, parts), d))) ->
    Somehow(path, far, d, hope, warm, parts, B.settle(i, B.Moved{c, v})):
  (+la, b2) = b
  (+le, +di) = b2
  +p = part_of(parts, j)
  +n = X.count(parts, pace(r, far), p)
  +w = B.settle(i, B.Moved{c, v})
  (Leads{False{}, j, n, r}, (V.requeue_seen(B.cell_asleep(c), c, i, v, V.Sits{V.Somewhere{}}, X.full(parts, p, j, n), j, apart(i, j, r, di), x),
    (M.right(open_one(parts, pace(r, far), p, j, w), later(r, far, parts, w), la), (M.right(S.hands(far, parts, part_of(parts, i), i, j), S.leads(j <> r, far, parts), le),
      (M.right(Bool.not(B.has_nat(j <> r, i)), S.distinct(j <> r), di), ((%cost_waits(r, j, far, parts) : M.Yes(Nat.is_le(1n+_, d))
        time_next(aw, k, S.waits(j <> r, far, parts), d, ti)), (count_kept(r, n), {==})))))))

def lead_done(m: B.Moved, +k: Nat, +aw: Bool, +i: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +y0: V.Eye,
  x: X.Stepped(parts, pace(r, far), j, part_of(parts, i), i, k, warm, m), mid: V.Moved_seen(m, V.Sits{V.Midway{}}, y0, i), +b: Behind(i, j, r, far, parts, B.settle(i, m)), +ti: M.Yes(in_time(aw, cost(k, j <> r, far, parts), d)), +cw: M.Yes(Bool.not(aw) || warm)) ->
    Somehow(path, far, d, hope, warm, parts, B.settle(i, m)):
  match m:
    case B.Moved{+c, +v}:
      +t = {B.settle(i, B.Moved{c, v}) : B.Work}
      +p = part_of(parts, i)
      +y1 = X.full(parts, part_of(parts, j), j, X.count(parts, pace(r, far), part_of(parts, j)))
      +e2 = {Bool.not(warm) && V.eye(X.full(parts, p, i, k), Some{c}) : Bool}
      +mi = {mid : M.Yes(V.placed(V.Midway{}, y0, i, v))}
      or_type(X.lit(parts, pace(r, far), part_of(parts, j), j, v), X.less(k, parts, p, i, c) || e2, Somehow(path, far, d, hope, warm, parts, t), x,
        +z => or_type(W.broken(v), V.placed(V.Somewhere{}, y1, j, v), Somehow(path, far, d, hope, warm, parts, t), z,
          +q => (Gone{}, W.requeue_broken(B.cell_asleep(c), c, i, v, q)),
          +q => lead_on(k, aw, c, v, i, j, r, path, far, d, hope, warm, parts, q, b, ti)),
        +z => or_type(X.less(k, parts, p, i, c), e2, Somehow(path, far, d, hope, warm, parts, t), z,
          +q => lead_less(k, aw, c, v, i, j, r, path, far, d, hope, warm, parts, y0, q, mi, b, ti),
          +q => lead_same(k, aw, c, v, i, j, r, path, far, d, hope, warm, parts, y0, q, mi, b, ti, cw)))

# The next block can take the item.
def sink_clear(p: Maybe<&2, B.Part>, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +ep: {part_of(parts, j) == p : Maybe<&2, B.Part>}, +h: M.Yes(S.is_sink(p))) -> M.Yes(V.clear(parts, X.ready(parts, last, p, j))):
  match p:
    case Some{B.Sink{}}:
      M.joined(Bool.not(V.overflow(part_of(parts, j))), True{}, no_gate(parts, j, Some{B.Sink{}}, ep, {==}), {==})
    case None{}:
      H.no_yes(M.Yes(V.clear(parts, X.ready(parts, last, None{}, j))), h)
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(V.clear(parts, X.ready(parts, last, Some{B.Track{z0, z1, z2, z3, z4}}, j))), h)
    case Some{B.Oven{+z0, +z1, +z2, +z3}}:
      H.no_yes(M.Yes(V.clear(parts, X.ready(parts, last, Some{B.Oven{z0, z1, z2, z3}}, j))), h)
    case Some{B.Hub{+z0}}:
      H.no_yes(M.Yes(V.clear(parts, X.ready(parts, last, Some{B.Hub{z0}}, j))), h)
    case Some{B.Cross{+z0}}:
      H.no_yes(M.Yes(V.clear(parts, X.ready(parts, last, Some{B.Cross{z0}}, j))), h)
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(V.clear(parts, X.ready(parts, last, Some{B.Span{z0, z1, z2, z3, z4}}, j))), h)
    case Some{B.Gate{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(V.clear(parts, X.ready(parts, last, Some{B.Gate{z0, z1, z2}}, j))), h)
    case Some{B.Lifter{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(V.clear(parts, X.ready(parts, last, Some{B.Lifter{z0, z1, z2}}, j))), h)
    case Some{B.Stack{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(V.clear(parts, X.ready(parts, last, Some{B.Stack{z0, z1, z2}}, j))), h)
    case Some{B.Fixed{}}:
      H.no_yes(M.Yes(V.clear(parts, X.ready(parts, last, Some{B.Fixed{}}, j))), h)

def next_clear(+parts: +List<B.Part>, +last: S.Pace, +j: Nat, +g: M.Yes(good_one(parts, last, part_of(parts, j), j))) -> M.Yes(V.clear(parts, X.ready(parts, last, part_of(parts, j), j))):
  +p = part_of(parts, j)
  +c = V.clear(parts, X.ready(parts, last, p, j))
  W.or_else(S.is_sink(p), X.plain_part(p) && c, M.Yes(c), g, +a => sink_clear(p, parts, last, j, {==}, a), +a => M.right(X.plain_part(p), c, a))

def next_free(+parts: +List<B.Part>, +last: S.Pace, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +ne: {Nat.is_eq(i, j) == False{} : Bool},
  +h: M.Yes(open_one(parts, last, part_of(parts, j), j, B.Work{cells, done, i <> rest, sold, wrong, lost})), +b: M.Yes(bare_one(part_of(parts, j), List.get(&2, B.Cell, cells, j)))) -> M.Yes(X.free(parts, last, part_of(parts, j), j, B.Work{cells, done, rest, sold, wrong, lost})):
  +p = part_of(parts, j)
  +y = X.ready(parts, last, p, j)
  +sk = S.is_sink(p)
  +va = X.vacant(List.get(&2, B.Cell, cells, j))
  +o = V.placed(V.Somewhere{}, y, j, B.Work{cells, done, rest, sold, wrong, lost})
  W.or_else(sk, V.placed(V.Somewhere{}, y, j, B.Work{cells, done, i <> rest, sold, wrong, lost}), M.Yes(sk || (o && va)), h, a => W.or_left(sk, o && va, a),
    +q => W.or_else(sk, va, M.Yes(sk || (o && va)), b, a => W.or_left(sk, o && va, a),
      +z => W.or_right(sk, o && va, M.joined(o, va, Q.pop_other(V.Somewhere{}, y, j, cells, done, i, rest, sold, wrong, lost, ne, q), z))))

def pop_line(aw: Bool, +y: V.Eye, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(V.placed(line_of(aw), y, i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(V.placed(V.Midway{}, y, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match aw:
    case True{}:
      Q.pop_own(y, cells, done, i, rest, sold, wrong, lost, h)
    case False{}:
      pop_some(y, cells, done, i, rest, sold, wrong, lost, h)

def lead_goes(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +aw: Bool, +k: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +ep: {part_of(parts, i) == part : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, cells, i) == cell : Maybe<&2, B.Cell>},
  +ro: M.Yes(S.hands(far, parts, part, i, j)), +fi: M.Yes(H.fits(part, Q.some_part(part), cell, i, parts, Q.raws(parts))), +mid: M.Yes(V.placed(V.Midway{}, X.full(parts, part, i, k), i, B.Work{cells, done, rest, sold, wrong, lost})),
  +np: M.Yes(V.clear(parts, X.full(parts, part, i, k))),
  +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.Work{cells, done, rest, sold, wrong, lost})), +nj: M.Yes(V.clear(parts, X.ready(parts, pace(r, far), part_of(parts, j), j))), +fr: M.Yes(X.free(parts, pace(r, far), part_of(parts, j), j, B.Work{cells, done, rest, sold, wrong, lost})),
  +b: Behind(i, j, r, far, parts, B.visit(cell, part, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})), +ti: M.Yes(in_time(aw, cost(k, j <> r, far, parts), d)), +cw: M.Yes(Bool.not(aw) || B.warm_of(t))) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(cell, part, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match part cell:
    case None{} +cell:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(cell, None{}, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))), M.clash(ro)))
    case Some{+p} None{}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(None{}, Some{p}, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))), M.clash(fi)))
    case Some{+p} Some{+c}:
      +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +y = X.full(parts, Some{p}, i, k)
      +m = B.update(Some{p}, c, parts, t, i, w)
      lead_done(m, k, aw, i, j, r, path, far, d, hope, B.warm_of(t), parts, y,
        (%Equal.sym(Maybe<&2, B.Part>, part_of(parts, i), Some{p}, ep) : X.Stepped(parts, pace(r, far), j, _, i, k, B.warm_of(t), m)
          X.lead_step(p, far, c, parts, pace(r, far), t, i, j, w, k, ro, (%ec : M.Yes(V.eye(y, _))
            V.placed_eye(w, V.Midway{}, y, i, mid)), fi, ga, nj, fr)), V.update_seen(Some{p}, c, parts, t, i, w, V.Sits{V.Midway{}}, y, i, np, mid), b, ti, cw)

# ---- The last belt ----

def nears_more(load: M.Load, +n: Nat, +speed: U32, +h: M.Yes(V.nears(load, n, speed))) -> M.Yes(V.nears(load, 1n+n, speed)):
  match load:
    case M.Empty{}:
      h
    case M.One{a, +p}:
      Last.soon_more(n, speed, p, h)
    case M.Two{a, +p, b, q}:
      Last.soon_more(n, speed, p, h)
    case M.Three{a, +p, b, q, c, r}:
      Last.soon_more(n, speed, p, h)

def bear_more(c: B.Cell, +n: Nat, +speed: U32, +skip: Nat, +h: M.Yes(V.eye(V.Bearing{0n, n, speed, skip}, Some{c}))) -> M.Yes(V.eye(V.Bearing{0n, 1n+n, speed, skip}, Some{c})):
  match c:
    case B.Belt{+load, +low, +nap}:
      +a = Nat.is_eq(nap, 0n)
      M.joined(a, V.nears(load, 1n+n, speed), M.left(a, V.nears(load, n, speed), h), nears_more(load, n, speed, M.right(a, V.nears(load, n, speed), h)))
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(M.Yes(V.eye(V.Bearing{0n, 1n+n, speed, skip}, Some{B.Smelt{z0, z1, z2, z3, z4}})), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(M.Yes(V.eye(V.Bearing{0n, 1n+n, speed, skip}, Some{B.Held{z0, z1, z2, z3, z4, z5, z6}})), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(M.Yes(V.eye(V.Bearing{0n, 1n+n, speed, skip}, Some{B.Lanes{z0, z1, z2, z3, z4}})), h)
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      H.no_yes(M.Yes(V.eye(V.Bearing{0n, 1n+n, speed, skip}, Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}})), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(M.Yes(V.eye(V.Bearing{0n, 1n+n, speed, skip}, Some{B.Flips{z0, z1, z2, z3}})), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(M.Yes(V.eye(V.Bearing{0n, 1n+n, speed, skip}, Some{B.Lift{z0, z1, z2}})), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(M.Yes(V.eye(V.Bearing{0n, 1n+n, speed, skip}, Some{B.Tray{z0, z1, z2, z3, z4, z5}})), h)
    case B.Still{}:
      H.no_yes(M.Yes(V.eye(V.Bearing{0n, 1n+n, speed, skip}, Some{B.Still{}})), h)

def less_last(k: Nat, +parts: +List<B.Part>, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +c: B.Cell, +h: M.Yes(X.less(k, parts, X.belt_part(speed, arm, rot, to), i, c))) -> M.Yes(V.eye(X.full(parts, X.belt_part(speed, arm, rot, to), i, k), Some{c})):
  match k:
    case 0n:
      H.no_yes(M.Yes(V.eye(X.full(parts, X.belt_part(speed, arm, rot, to), i, 0n), Some{c})), h)
    case 1n++n:
      bear_more(c, n, speed, i, h)

# The outside holds nothing.
def none_sunk(c: Maybe<&2, B.Cell>, +k: Nat, +speed: U32, +skip: Nat, +h: M.Yes(V.eye(V.Bearing{3n, k, speed, skip}, c))) -> Empty:
  match c:
    case None{}:
      M.clash(h)
    case Some{B.Belt{+z0, +z1, +z2}}:
      M.clash(h)
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      M.clash(h)
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      M.clash(h)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      M.clash(h)
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      M.clash(h)
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      M.clash(h)
    case Some{B.Lift{+z0, +z1, +z2}}:
      M.clash(h)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      M.clash(h)
    case Some{B.Still{}}:
      M.clash(h)

def sink_lit(p: Maybe<&2, B.Part>, +parts: +List<B.Part>, +last: S.Pace, +v: Nat, +w: B.Work, +s: M.Yes(S.is_sink(p)), +h: M.Yes(X.lit(parts, last, p, v, w))) -> M.Yes(W.broken(w)):
  match p:
    case Some{B.Sink{}}:
      +y = X.full(parts, Some{B.Sink{}}, v, X.count(parts, last, Some{B.Sink{}}))
      W.or_else(W.broken(w), V.placed(V.Somewhere{}, y, v, w), M.Yes(W.broken(w)), h, a => a,
        +a => Empty.absurd(M.Yes(W.broken(w)), none_sunk(cell_of(w, v), 7n, M.one(), v, V.placed_eye(w, V.Somewhere{}, y, v, a))))
    case None{}:
      H.no_yes(M.Yes(W.broken(w)), s)
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(W.broken(w)), s)
    case Some{B.Oven{+z0, +z1, +z2, +z3}}:
      H.no_yes(M.Yes(W.broken(w)), s)
    case Some{B.Hub{+z0}}:
      H.no_yes(M.Yes(W.broken(w)), s)
    case Some{B.Cross{+z0}}:
      H.no_yes(M.Yes(W.broken(w)), s)
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(W.broken(w)), s)
    case Some{B.Gate{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(W.broken(w)), s)
    case Some{B.Lifter{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(W.broken(w)), s)
    case Some{B.Stack{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(W.broken(w)), s)
    case Some{B.Fixed{}}:
      H.no_yes(M.Yes(W.broken(w)), s)

def sink_lands(p: Maybe<&2, B.Part>, +parts: +List<B.Part>, +v: Nat, +dir: Game.Rot, +f: B.From, +s: M.Yes(S.is_sink(p))) -> M.Yes(S.lands(3n, parts, Some{v}, p, dir, f, v)):
  match p:
    case Some{B.Sink{}}:
      M.joined(Nat.is_eq(v, v), True{}, A.is_eq_refl(v), {==})
    case None{}:
      H.no_yes(M.Yes(S.lands(3n, parts, Some{v}, None{}, dir, f, v)), s)
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(S.lands(3n, parts, Some{v}, Some{B.Track{z0, z1, z2, z3, z4}}, dir, f, v)), s)
    case Some{B.Oven{+z0, +z1, +z2, +z3}}:
      H.no_yes(M.Yes(S.lands(3n, parts, Some{v}, Some{B.Oven{z0, z1, z2, z3}}, dir, f, v)), s)
    case Some{B.Hub{+z0}}:
      H.no_yes(M.Yes(S.lands(3n, parts, Some{v}, Some{B.Hub{z0}}, dir, f, v)), s)
    case Some{B.Cross{+z0}}:
      H.no_yes(M.Yes(S.lands(3n, parts, Some{v}, Some{B.Cross{z0}}, dir, f, v)), s)
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(S.lands(3n, parts, Some{v}, Some{B.Span{z0, z1, z2, z3, z4}}, dir, f, v)), s)
    case Some{B.Gate{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(S.lands(3n, parts, Some{v}, Some{B.Gate{z0, z1, z2}}, dir, f, v)), s)
    case Some{B.Lifter{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(S.lands(3n, parts, Some{v}, Some{B.Lifter{z0, z1, z2}}, dir, f, v)), s)
    case Some{B.Stack{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(S.lands(3n, parts, Some{v}, Some{B.Stack{z0, z1, z2}}, dir, f, v)), s)
    case Some{B.Fixed{}}:
      H.no_yes(M.Yes(S.lands(3n, parts, Some{v}, Some{B.Fixed{}}, dir, f, v)), s)

def last_stays(m: B.Moved, +k: Nat, +i: Nat, +v: Nat, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +y0: V.Eye, +speed: U32, +arm: Bool, +rot: Game.Rot,
  +ep: {part_of(parts, i) == X.belt_part(speed, arm, rot, v) : Maybe<&2, B.Part>}, +sv: M.Yes(S.is_sink(part_of(parts, v))), x: X.Stepped(parts, S.Pace{True{}, far}, v, X.belt_part(speed, arm, rot, v), i, k, warm, m), mid: V.Moved_seen(m, V.Sits{V.Midway{}}, y0, i),
  +le: M.Yes(S.leads([i], far, parts)), +di: M.Yes(S.distinct([i])), +lc: M.Yes(last_count(Nil{}, k, X.count(parts, S.Pace{True{}, far}, part_of(parts, i)))), +d1: M.Yes(Nat.is_le(1n, d))) ->
    Somehow(path, far, d, hope, warm, parts, B.settle(i, m)):
  match m:
    case B.Moved{+c, +w}:
      +t = {B.settle(i, B.Moved{c, w}) : B.Work}
      +p = X.belt_part(speed, arm, rot, v)
      +ey = V.eye(X.full(parts, p, i, k), Some{c})
      +e2 = {Bool.not(warm) && ey : Bool}
      +mi = {mid : M.Yes(V.placed(V.Midway{}, y0, i, w))}
      or_type(X.lit(parts, S.Pace{True{}, far}, part_of(parts, v), v, w), X.less(k, parts, p, i, c) || e2, Somehow(path, far, d, hope, warm, parts, t), x,
        +z => (Gone{}, W.requeue_broken(B.cell_asleep(c), c, i, w, sink_lit(part_of(parts, v), parts, S.Pace{True{}, far}, v, w, sv, z))),
        +z => +e = {W.or_else(X.less(k, parts, p, i, c), e2, M.Yes(ey), z, +a => less_last(k, parts, speed, arm, rot, v, i, c, a), +a => M.right(Bool.not(warm), ey, a)) : M.Yes(ey)}
          (Leads{False{}, i, k, Nil{}}, (own_place(B.cell_asleep(c), c, i, w, y0, X.full(parts, part_of(parts, i), i, k), {==}, mi, (%Equal.sym(Maybe<&2, B.Part>, part_of(parts, i), p, ep) : M.Yes(V.eye(X.full(parts, _, i, k), Some{c}))
            e)), ({==}, (le, (di, (d1, (lc, {==}))))))))

def no_cell(y: V.Eye, +h: M.Yes(V.eye(y, None{}))) -> Empty:
  match y:
    case V.Unused{+n, k, speed, skip}:
      X.and_no(Nat.is_eq(n, 3n), h)
    case V.Bearing{+n, k, speed, skip}:
      X.and_no(Nat.is_eq(n, 3n), h)
    case V.Young{n}:
      M.clash(h)
    case V.Turns{}:
      M.clash(h)

def last_goes(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +k: Nat, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work,
  +ep: {part_of(parts, i) == part : Maybe<&2, B.Part>}, +ec: {cell_of(w, i) == cell : Maybe<&2, B.Cell>},
  +ro: M.Yes(S.way_out(far, parts, part)), +fi: M.Yes(H.fits(part, Q.some_part(part), cell, i, parts, Q.raws(parts))), +mid: M.Yes(V.placed(V.Midway{}, X.full(parts, part, i, k), i, w)),
  +np: M.Yes(V.clear(parts, X.full(parts, part, i, k))),
  +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), +le: M.Yes(S.leads([i], far, parts)), +di: M.Yes(S.distinct([i])), +lc: M.Yes(last_count(Nil{}, k, X.count(parts, S.Pace{True{}, far}, part_of(parts, i)))), +d1: M.Yes(Nat.is_le(1n, d))) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(cell, part, parts, t, i, w)):
  match part cell:
    case +part None{}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(None{}, part, parts, t, i, w))), no_cell(X.full(parts, part, i, k), (%ec : M.Yes(V.eye(X.full(parts, part, i, k), _))
        V.placed_eye(w, V.Midway{}, X.full(parts, part, i, k), i, mid)))))
    case Some{B.Track{+speed, +arm, +rot, Some{+v}, False{}}} Some{+c}:
      +p = X.belt_part(speed, arm, rot, v)
      +last = {S.Pace{True{}, far} : S.Pace}
      +y = X.full(parts, p, i, k)
      +sv = {M.right(S.quick(far, speed), S.is_sink(part_of(parts, v)), ro) : M.Yes(S.is_sink(part_of(parts, v)))}
      last_stays(B.update(p, c, parts, t, i, w), k, i, v, path, far, d, hope, B.warm_of(t), parts, y, speed, arm, rot, ep, sv,
        X.lead_belt(c, speed, arm, rot, v, parts, last, t, i, v, w, k, (%ec : M.Yes(V.eye(y, _))
          V.placed_eye(w, V.Midway{}, y, i, mid)), fi, sink_lands(part_of(parts, v), parts, v, rot, B.supply(i), sv), ga, sink_clear(part_of(parts, v), parts, last, v, {==}, sv),
          W.or_left(S.is_sink(part_of(parts, v)), V.placed(V.Somewhere{}, X.ready(parts, last, part_of(parts, v), v), v, w) && X.vacant(cell_of(w, v)), sv)),
        V.update_seen(p, c, parts, t, i, w, V.Sits{V.Midway{}}, y, i, np, mid), le, di, lc, d1)
    case Some{B.Sink{}} Some{+c}:
      +y = X.full(parts, Some{B.Sink{}}, i, k)
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Sink{}}, parts, t, i, w))), none_sunk(cell_of(w, i), 7n, M.one(), i, V.placed_eye(w, V.Midway{}, y, i, mid))))
    case None{} Some{+c}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, None{}, parts, t, i, w))), M.clash(ro)))
    case Some{B.Track{+speed, +arm, +rot, None{}, +al}} Some{+c}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Track{speed, arm, rot, None{}, al}}, parts, t, i, w))), M.clash(ro)))
    case Some{B.Track{+speed, +arm, +rot, Some{+to}, True{}}} Some{+c}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Track{speed, arm, rot, Some{to}, True{}}}, parts, t, i, w))), M.clash(ro)))
    case Some{B.Oven{+z0, +z1, +z2, +z3}} Some{+c}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Oven{z0, z1, z2, z3}}, parts, t, i, w))), M.clash(ro)))
    case Some{B.Hub{+z0}} Some{+c}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Hub{z0}}, parts, t, i, w))), M.clash(ro)))
    case Some{B.Cross{+z0}} Some{+c}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Cross{z0}}, parts, t, i, w))), M.clash(ro)))
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} Some{+c}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Span{z0, z1, z2, z3, z4}}, parts, t, i, w))), M.clash(ro)))
    case Some{B.Gate{+z0, +z1, +z2}} Some{+c}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Gate{z0, z1, z2}}, parts, t, i, w))), M.clash(ro)))
    case Some{B.Lifter{+z0, +z1, +z2}} Some{+c}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Lifter{z0, z1, z2}}, parts, t, i, w))), M.clash(ro)))
    case Some{B.Stack{+z0, +z1, +z2}} Some{+c}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Stack{z0, z1, z2}}, parts, t, i, w))), M.clash(ro)))
    case Some{B.Fixed{}} Some{+c}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Fixed{}}, parts, t, i, w))), M.clash(ro)))

# ---- Gates and sorters keep their flip bits ----

def gate_one(+parts: +List<B.Part>, +j: Nat, +w: B.Work) -> Bool:
  Bool.not(X.is_gate(part_of(parts, j))) || V.placed(V.Midway{}, V.Turns{}, j, w)

def full_sum(s: Bool, a: Nat, +b: Nat, +h: M.Yes(Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, 1n+b)), 0n))) -> Empty:
  match s a:
    case False{} 0n:
      M.clash(h)
    case False{} 1n+a:
      M.clash(h)
    case True{} a:
      M.clash(h)

# What is never updated is not in the list.
def no_head(+cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +y: V.Eye, +h: M.Yes(V.placed(V.Midway{}, y, i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> Empty:
  +s = B.asleep(List.get(&2, B.Cell, cells, i))
  +e = V.eye(y, List.get(&2, B.Cell, cells, i))
  +a = V.tally(done, i)
  +b = V.tally(rest, i)
  +g = {(%A.is_eq_refl(i) : M.Yes(e && Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, Nat.add(M.ones(_), b))), 0n))
    h) : M.Yes(e && Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, 1n+b)), 0n))}
  full_sum(s, a, b, M.right(e, Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, 1n+b)), 0n), g))

def gate_pop(same: Bool, +j: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +e: {Nat.is_eq(i, j) == same : Bool}, +h: M.Yes(V.placed(V.Midway{}, V.Turns{}, j, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Both({same == False{} : Bool}, M.Yes(V.placed(V.Midway{}, V.Turns{}, j, B.Work{cells, done, rest, sold, wrong, lost}))):
  match same:
    case False{}:
      ({==}, Q.pop_other(V.Midway{}, V.Turns{}, j, cells, done, i, rest, sold, wrong, lost, e, h))
    case True{}:
      Empty.absurd(M.Both({True{} == False{} : Bool}, M.Yes(V.placed(V.Midway{}, V.Turns{}, j, B.Work{cells, done, rest, sold, wrong, lost}))), no_head(cells, done, i, rest, sold, wrong, lost, V.Turns{},
        (%Equal.sym(Nat, i, j, M.nat_sound(i, j, e)) : M.Yes(V.placed(V.Midway{}, V.Turns{}, _, B.Work{cells, done, i <> rest, sold, wrong, lost}))
          h)))

def gated_pop(n: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(X.gated(n, parts, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(X.gated(n, parts, B.Work{cells, done, rest, sold, wrong, lost})):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +v = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +g = Bool.not(X.is_gate(part_of(parts, j)))
      +p = V.placed(V.Midway{}, V.Turns{}, j, v)
      M.joined(gate_one(parts, j, v), X.gated(j, parts, v), W.or_else(g, V.placed(V.Midway{}, V.Turns{}, j, w), M.Yes(g || p), M.left(gate_one(parts, j, w), X.gated(j, parts, w), h), a => W.or_left(g, p, a),
        +a => W.or_right(g, p, T.second({Nat.is_eq(i, j) == False{} : Bool}, M.Yes(p), gate_pop(Nat.is_eq(i, j), j, parts, cells, done, i, rest, sold, wrong, lost, {==}, a)))),
        gated_pop(j, parts, cells, done, i, rest, sold, wrong, lost, M.right(gate_one(parts, j, w), X.gated(j, parts, w), h)))

def gated_visit(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(X.gated(n, parts, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(X.gated(n, parts, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +u = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +v = B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, u)
      +g = Bool.not(X.is_gate(part_of(parts, j)))
      +p = V.placed(V.Midway{}, V.Turns{}, j, v)
      M.joined(gate_one(parts, j, v), X.gated(j, parts, v), W.or_else(g, V.placed(V.Midway{}, V.Turns{}, j, w), M.Yes(g || p), M.left(gate_one(parts, j, w), X.gated(j, parts, w), h), a => W.or_left(g, p, a),
        +a => +z = {gate_pop(Nat.is_eq(i, j), j, parts, cells, done, i, rest, sold, wrong, lost, {==}, a) : M.Both({Nat.is_eq(i, j) == False{} : Bool}, M.Yes(V.placed(V.Midway{}, V.Turns{}, j, u)))}
          W.or_right(g, p, V.visit_seen(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, u, V.Sits{V.Midway{}}, V.Turns{}, j, {==},
            T.first({Nat.is_eq(i, j) == False{} : Bool}, M.Yes(V.placed(V.Midway{}, V.Turns{}, j, u)), z), T.second({Nat.is_eq(i, j) == False{} : Bool}, M.Yes(V.placed(V.Midway{}, V.Turns{}, j, u)), z)))),
        gated_visit(j, parts, t, cells, done, i, rest, sold, wrong, lost, M.right(gate_one(parts, j, w), X.gated(j, parts, w), h)))

# ---- One visit ----

def lead_clear(+parts: +List<B.Part>, +i: Nat, +k: Nat, +more: +List<Nat>, +far: Nat, +le: M.Yes(S.leads(i <> more, far, parts))) -> M.Yes(V.clear(parts, X.full(parts, part_of(parts, i), i, k))):
  +last = pace(more, far)
  X.bear_clear(parts, last, part_of(parts, i), i, k, next_clear(parts, last, i, M.left(good_one(parts, last, part_of(parts, i), i), good(more, far, parts), leads_good(i <> more, far, parts, le))))

def lead_self(more: +List<Nat>, +aw: Bool, +k: Nat, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +st: Stage(Leads{aw, i, k, more}, path, far, d, hope, B.warm_of(t), parts, B.Work{cells, done, i <> rest, sold, wrong, lost}), +sp: M.Yes(spare(more, parts, B.Work{cells, done, i <> rest, sold, wrong, lost})),
  +hw: M.Yes(H.sane(parts, Q.raws(parts), B.Work{cells, done, i <> rest, sold, wrong, lost})), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})), +d1: M.Yes(Nat.is_le(1n, d))) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match more:
    case Nil{}:
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      (+di, s4) = s3
      (+ti, s5) = s4
      (+lc, +cw) = s5
      +p = part_of(parts, i)
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      last_goes(p, List.get(&2, B.Cell, cells, i), k, path, far, d, hope, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, {==}, {==}, le, Q.fits_at(parts, i, p, w0, {==}, hw), pop_line(aw, X.full(parts, p, i, k), cells, done, i, rest, sold, wrong, lost, pl),
        lead_clear(parts, i, k, Nil{}, far, le), gated_pop(List.length(&2, B.Part, parts), parts, cells, done, i, rest, sold, wrong, lost, ga), le, di, lc, d1)
    case Con{+j, +r}:
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      (+di, s4) = s3
      (+ti, s5) = s4
      (+lc, +cw) = s5
      +p = part_of(parts, i)
      +pj = part_of(parts, j)
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +last = pace(r, far)
      +hd = S.hands(far, parts, p, i, j)
      +tl = S.leads(j <> r, far, parts)
      +go = {leads_good(j <> r, far, parts, M.right(hd, tl, le)) : M.Yes(good(j <> r, far, parts))}
      lead_goes(p, List.get(&2, B.Cell, cells, i), aw, k, j, r, path, far, d, hope, parts, t, cells, done, i, rest, sold, wrong, lost, {==}, {==}, M.left(hd, tl, le), Q.fits_at(parts, i, p, w0, {==}, hw), pop_line(aw, X.full(parts, p, i, k), cells, done, i, rest, sold, wrong, lost, pl),
        lead_clear(parts, i, k, j <> r, far, le), gated_pop(List.length(&2, B.Part, parts), parts, cells, done, i, rest, sold, wrong, lost, ga),
        next_clear(parts, last, j, M.left(good_one(parts, last, pj, j), good(r, far, parts), go)),
        next_free(parts, last, j, cells, done, i, rest, sold, wrong, lost, apart(i, j, r, di), M.left(open_one(parts, last, pj, j, w0), later(r, far, parts, w0), la), M.left(bare_one(pj, List.get(&2, B.Cell, cells, j)), spare(r, parts, w0), sp)),
        (later_visit(j <> r, far, parts, t, cells, done, i, rest, sold, wrong, lost, la, go, sp), (le, di)), ti, cw)

def leads_more(+more: +List<Nat>, +i: Nat, +far: Nat, +parts: +List<B.Part>, +le: M.Yes(S.leads(i <> more, far, parts))) -> M.Yes(good(more, far, parts)):
  M.right(good_one(parts, pace(more, far), part_of(parts, i), i), good(more, far, parts), leads_good(i <> more, far, parts, le))

def lead_visit(same: Bool, +more: +List<Nat>, +aw: Bool, +m: Nat, +k: Nat, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +e: {Nat.is_eq(i, m) == same : Bool}, +st: Stage(Leads{aw, m, k, more}, path, far, d, hope, B.warm_of(t), parts, B.Work{cells, done, i <> rest, sold, wrong, lost}), +sp: M.Yes(spare(more, parts, B.Work{cells, done, i <> rest, sold, wrong, lost})),
  +hw: M.Yes(H.sane(parts, Q.raws(parts), B.Work{cells, done, i <> rest, sold, wrong, lost})), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})), +d1: M.Yes(Nat.is_le(1n, d))) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match same:
    case True{}:
      lead_self(more, aw, k, path, far, d, hope, parts, t, cells, done, i, rest, sold, wrong, lost, (%Equal.sym(Nat, i, m, M.nat_sound(i, m, e)) : Stage(Leads{aw, _, k, more}, path, far, d, hope, B.warm_of(t), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})
        st), sp, hw, ga, d1)
    case False{}:
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      +y = X.full(parts, part_of(parts, m), m, k)
      (Leads{aw, m, k, more}, (V.visit_seen(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, V.Sits{line_of(aw)}, y, m, lead_clear(parts, m, k, more, far, le), e,
          Q.pop_other(line_of(aw), y, m, cells, done, i, rest, sold, wrong, lost, e, pl)),
        (later_visit(more, far, parts, t, cells, done, i, rest, sold, wrong, lost, la, leads_more(more, m, far, parts, le), sp), (le, s3))))

def visit_spot(s: Spot, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +x: Tight(s, path, far, d, hope, B.warm_of(t), parts, B.Work{cells, done, i <> rest, sold, wrong, lost}),
  +hw: M.Yes(H.sane(parts, Q.raws(parts), B.Work{cells, done, i <> rest, sold, wrong, lost})), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})), +d1: M.Yes(Nat.is_le(1n, d))) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match s:
    case Gone{}:
      (+br, +u) = x
      (Gone{}, Last.visit_broken(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, br))
    case Hopes{}:
      (+st, +sp) = x
      (+la, s1) = st
      (+le, s2) = s1
      (Hopes{}, (later_visit(path, far, parts, t, cells, done, i, rest, sold, wrong, lost, la, leads_good(path, far, parts, le), sp), (le, s2)))
    case Leads{+aw, +m, +k, +more}:
      (+st, +sp) = x
      lead_visit(Nat.is_eq(i, m), more, aw, m, k, path, far, d, hope, parts, t, cells, done, i, rest, sold, wrong, lost, {==}, st, sp, hw, ga, d1)

# ---- All visits of a tick ----

def tight_lead(s: Spot, +aw: Bool, +i: Nat, +k: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +st: Stage(Leads{aw, i, k, j <> r}, path, far, d, hope, warm, parts, w), +x: Tight(s, j <> r, far, d, True{}, warm, parts, w)) ->
    Tightly(path, far, d, hope, warm, parts, w):
  match s:
    case Gone{}:
      (Gone{}, x)
    case Leads{+aw2, +m, +k2, +more}:
      (Leads{aw2, m, k2, more}, x)
    case Hopes{}:
      (Leads{aw, i, k, j <> r}, (st, T.second(Stage(Hopes{}, j <> r, far, d, True{}, warm, parts, w), M.Yes(spare(j <> r, parts, w)), x)))

def tight_leads(+aw: Bool, +i: Nat, +k: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +st: Stage(Leads{aw, i, k, j <> r}, path, far, d, hope, warm, parts, w), g: Tightly(j <> r, far, d, True{}, warm, parts, w)) ->
    Tightly(path, far, d, hope, warm, parts, w):
  (+s, x) = g
  tight_lead(s, aw, i, k, j, r, path, far, d, hope, warm, parts, w, st, x)

def tight_spot(s: Spot, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +st: Stage(s, path, far, d, hope, warm, parts, w), +hw: M.Yes(H.sane(parts, Q.raws(parts), w))) -> Tightly(path, far, d, hope, warm, parts, w):
  match s:
    case Gone{}:
      (Gone{}, (st, {==}))
    case Hopes{}:
      (+la, s1) = st
      (+le, s2) = s1
      (+di, s3) = s2
      (+ti, +ho) = s3
      tighten(path, far, d, hope, warm, parts, w, la, le, di, ti, ho, hw)
    case Leads{+aw, +i, +k, Nil{}}:
      (Leads{aw, i, k, Nil{}}, (st, {==}))
    case Leads{+aw, +i, +k, Con{+j, +r}}:
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      (+di, s4) = s3
      (+ti, +s5) = s4
      tight_leads(aw, i, k, j, r, path, far, d, hope, warm, parts, w, st, tighten(j <> r, far, d, True{}, warm, parts, w, la, M.right(S.hands(far, parts, part_of(parts, i), i, j), S.leads(j <> r, far, parts), le),
        M.right(Bool.not(B.has_nat(j <> r, i)), S.distinct(j <> r), di), time_next(aw, k, S.waits(j <> r, far, parts), d, ti), {==}, hw))

def tight_some(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +hw: M.Yes(H.sane(parts, Q.raws(parts), w)), g: Somehow(path, far, d, hope, warm, parts, w)) -> Tightly(path, far, d, hope, warm, parts, w):
  (+s, st) = g
  tight_spot(s, path, far, d, hope, warm, parts, w, st, hw)

def visit_tight(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +hw: M.Yes(H.sane(parts, Q.raws(parts), B.Work{cells, done, i <> rest, sold, wrong, lost})), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})), +d1: M.Yes(Nat.is_le(1n, d)),
  g: Tightly(path, far, d, hope, B.warm_of(t), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  (+s, x) = g
  visit_spot(s, path, far, d, hope, parts, t, cells, done, i, rest, sold, wrong, lost, x, hw, ga, d1)

def no_todo(w: B.Work) -> Bool:
  match w:
    case B.Work{cells, done, Nil{}, sold, wrong, lost}:
      True{}
    case o:
      False{}

# What else holds after the last visit, as long as nothing went wrong.
def Calm(s: Spot, +n: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  match s:
    case Gone{}:
      Unit
    case o:
      M.Both(M.Yes(Q.quiet(n, parts, w)), M.Both(M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), M.Yes(no_todo(w))))

def Ran(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +n: Nat, +parts: +List<B.Part>, +w: B.Work) -> Type:
  &s:Spot -> M.Both(Stage(s, path, far, d, hope, warm, parts, w), Calm(s, n, parts, w))

def calm_of(s: Spot, +n: Nat, +parts: +List<B.Part>, +w: B.Work, +a: M.Yes(Q.quiet(n, parts, w)), +b: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), +c: M.Yes(no_todo(w))) -> Calm(s, n, parts, w):
  match s:
    case Gone{}:
      Unit{}
    case Hopes{}:
      (a, (b, c))
    case Leads{aw, i, k, more}:
      (a, (b, c))

def ran_out(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +n: Nat, +parts: +List<B.Part>, +w: B.Work, +a: M.Yes(Q.quiet(n, parts, w)), +b: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), +c: M.Yes(no_todo(w)), g: Somehow(path, far, d, hope, warm, parts, w)) ->
    Ran(path, far, d, hope, warm, n, parts, w):
  (+s, st) = g
  (s, (st, calm_of(s, n, parts, w, a, b, c)))

def from_zero(q: Nat) -> M.Yes(Nat.is_le(1n, 1n+q)):
  match q:
    case 0n:
      {==}
    case 1n+q:
      {==}

def run_spot(fuel: Nat, w: B.Work, +path: +List<Nat>, +far: Nat, +q: Nat, +hope: Bool, +n: Nat, +parts: +List<B.Part>, +t: B.Tick, +en: {Nat.add(q, 2n+n) == 40n : Nat}, +sn: M.Yes(Q.steps(1n+n)), +ev: M.Yes(Q.evens(parts)),
  +hq: M.Yes(Q.quiet(n, parts, w)), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), g: Somehow(path, far, 1n+q, hope, B.warm_of(t), parts, w)) -> Ran(path, far, 1n+q, hope, B.warm_of(t), n, parts, B.run(fuel, parts, t, w)):
  match fuel w:
    case 0n B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ran_out(path, far, 1n+q, hope, B.warm_of(t), n, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}, hq, ga, {==}, g)
    case 0n B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      (Gone{}, ({==}, Unit{}))
    case 1n+f B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ran_out(path, far, 1n+q, hope, B.warm_of(t), n, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}, hq, ga, {==}, g)
    case 1n+f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +len = List.length(&2, B.Part, parts)
      +hw = {M.left(H.sane(parts, Q.raws(parts), w0), Q.calms(len, n, parts, w0), hq) : M.Yes(H.sane(parts, Q.raws(parts), w0))}
      run_spot(f, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}), path, far, q, hope, n, parts, t, en, sn, ev,
        Q.quiet_visit(parts, n, q, t, cells, done, i, rest, sold, wrong, lost, en, sn, ev, hq), gated_visit(len, parts, t, cells, done, i, rest, sold, wrong, lost, ga),
        visit_tight(path, far, 1n+q, hope, parts, t, cells, done, i, rest, sold, wrong, lost, hw, ga, from_zero(q), tight_some(path, far, 1n+q, hope, B.warm_of(t), parts, w0, hw, g)))

# ---- From one tick to the next ----

def rev_tally(+done: +List<Nat>, +j: Nat) -> {V.tally(List.reverse.go(&2, Nat, done, Nil{}), j) == Nat.add(V.tally(done, j), 0n) : Nat}:
  V.tally_rev(done, Nil{}, j)

# The line it has in the next tick.
def next_ok(l: V.Line, s: Bool, b: Nat) -> Bool:
  match l:
    case V.Awaits{}:
      False{}
    case V.Updated{}:
      True{}
    case V.Midway{}:
      V.lined(V.Midway{}, s, 0n, b)
    case V.Somewhere{}:
      V.lined(V.Somewhere{}, s, 0n, b)

def next_line(l: V.Line, s: Bool, +a: Nat, +h: M.Yes(V.lined(l, s, a, 0n))) -> M.Yes(next_ok(l, s, Nat.add(a, 0n))):
  match l s:
    case V.Awaits{} +s:
      H.no_yes(M.Yes(next_ok(V.Awaits{}, s, Nat.add(a, 0n))), h)
    case V.Updated{} s:
      {==}
    case V.Midway{} s:
      h
    case V.Somewhere{} s:
      h

def next_some(+y: V.Eye, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(V.placed(V.Somewhere{}, y, j, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(V.placed(V.Somewhere{}, y, j, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  +c = List.get(&2, B.Cell, cells, j)
  +s = B.asleep(c)
  +a = V.tally(done, j)
  %Equal.sym(Nat, V.tally(List.reverse.go(&2, Nat, done, Nil{}), j), Nat.add(a, 0n), rev_tally(done, j)) : M.Yes(V.eye(y, c) && V.lined(V.Somewhere{}, s, 0n, _))
  M.joined(V.eye(y, c), V.lined(V.Somewhere{}, s, 0n, Nat.add(a, 0n)), M.left(V.eye(y, c), V.lined(V.Somewhere{}, s, a, 0n), h), next_line(V.Somewhere{}, s, a, M.right(V.eye(y, c), V.lined(V.Somewhere{}, s, a, 0n), h)))

def next_mid(+y: V.Eye, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(V.placed(V.Midway{}, y, j, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(V.placed(V.Midway{}, y, j, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  +c = List.get(&2, B.Cell, cells, j)
  +s = B.asleep(c)
  +a = V.tally(done, j)
  %Equal.sym(Nat, V.tally(List.reverse.go(&2, Nat, done, Nil{}), j), Nat.add(a, 0n), rev_tally(done, j)) : M.Yes(V.eye(y, c) && V.lined(V.Midway{}, s, 0n, _))
  M.joined(V.eye(y, c), V.lined(V.Midway{}, s, 0n, Nat.add(a, 0n)), M.left(V.eye(y, c), V.lined(V.Midway{}, s, a, 0n), h), next_line(V.Midway{}, s, a, M.right(V.eye(y, c), V.lined(V.Midway{}, s, a, 0n), h)))

def awake_line(s: Bool, +b: Nat, +n: {s == False{} : Bool}, +h: M.Yes(V.lined(V.Somewhere{}, s, 0n, b))) -> M.Yes(V.lined(V.Awaits{}, s, 0n, b)):
  match s:
    case False{}:
      M.joined(Nat.is_eq(b, 1n), True{}, h, {==})
    case True{}:
      H.no_yes(M.Yes(V.lined(V.Awaits{}, True{}, 0n, b)), Equal.sym(Bool, True{}, False{}, n))

def zero_eq(n: Nat, +h: M.Yes(Nat.is_eq(n, 0n))) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+n:
      H.no_yes({Nat.is_eq(1n+n, 60n) == False{} : Bool}, h)

# A block that holds an item is awake.
def bear_awake(c: Maybe<&2, B.Cell>, +kd: Nat, +k: Nat, +speed: U32, +skip: Nat, +h: M.Yes(V.eye(V.Bearing{kd, k, speed, skip}, c))) -> {B.asleep(c) == False{} : Bool}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+load, +low, +nap}}:
      +v = {Nat.is_eq(nap, 0n) && V.nears(load, k, speed) : Bool}
      zero_eq(nap, M.left(Nat.is_eq(nap, 0n), V.nears(load, k, speed), M.right(Nat.is_eq(kd, 0n), v, h)))
    case Some{B.Smelt{z0, z1, z2, z3, z4}}:
      {==}
    case Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}:
      {==}
    case Some{B.Lanes{z0, z1, z2, z3, z4}}:
      {==}
    case Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}:
      {==}
    case Some{B.Flips{z0, z1, z2, z3}}:
      {==}
    case Some{B.Lift{z0, z1, z2}}:
      {==}
    case Some{B.Tray{z0, z1, z2, z3, z4, z5}}:
      {==}
    case Some{B.Still{}}:
      {==}

def later_next(path: +List<Nat>, +far: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(later(path, far, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(later(path, far, parts, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  match path:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +w = {B.Work{cells, done, Nil{}, sold, wrong, lost} : B.Work}
      +v = Q.next_work(w)
      +l = {S.Pace{is_nil(r), far} : S.Pace}
      +p = part_of(parts, j)
      +y = X.ready(parts, l, p, j)
      +sk = S.is_sink(p)
      M.joined(open_one(parts, l, p, j, v), later(r, far, parts, v), W.or_else(sk, V.placed(V.Somewhere{}, y, j, w), M.Yes(sk || V.placed(V.Somewhere{}, y, j, v)), M.left(open_one(parts, l, p, j, w), later(r, far, parts, w), h), a => W.or_left(sk, V.placed(V.Somewhere{}, y, j, v), a),
        +a => W.or_right(sk, V.placed(V.Somewhere{}, y, j, v), next_some(y, j, cells, done, sold, wrong, lost, a))), later_next(r, far, parts, cells, done, sold, wrong, lost, M.right(open_one(parts, l, p, j, w), later(r, far, parts, w), h)))

def gated_next(n: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(X.gated(n, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(X.gated(n, parts, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = {B.Work{cells, done, Nil{}, sold, wrong, lost} : B.Work}
      +v = Q.next_work(w)
      +g = Bool.not(X.is_gate(part_of(parts, j)))
      +p = V.placed(V.Midway{}, V.Turns{}, j, v)
      M.joined(gate_one(parts, j, v), X.gated(j, parts, v), W.or_else(g, V.placed(V.Midway{}, V.Turns{}, j, w), M.Yes(g || p), M.left(gate_one(parts, j, w), X.gated(j, parts, w), h), a => W.or_left(g, p, a),
        +a => W.or_right(g, p, next_mid(V.Turns{}, j, cells, done, sold, wrong, lost, a))), gated_next(j, parts, cells, done, sold, wrong, lost, M.right(gate_one(parts, j, w), X.gated(j, parts, w), h)))

# The lead waits for its update of the new tick.
def lead_next(+y: V.Eye, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +n: {B.asleep(List.get(&2, B.Cell, cells, j)) == False{} : Bool}, +h: M.Yes(V.placed(V.Somewhere{}, y, j, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(V.placed(V.Awaits{}, y, j, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  +c = List.get(&2, B.Cell, cells, j)
  +s = B.asleep(c)
  +g = {next_some(y, j, cells, done, sold, wrong, lost, h) : M.Yes(V.placed(V.Somewhere{}, y, j, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost})))}
  +b = V.tally(List.reverse.go(&2, Nat, done, Nil{}), j)
  M.joined(V.eye(y, c), V.lined(V.Awaits{}, s, 0n, b), M.left(V.eye(y, c), V.lined(V.Somewhere{}, s, 0n, b), g), awake_line(s, b, n, M.right(V.eye(y, c), V.lined(V.Somewhere{}, s, 0n, b), g)))
