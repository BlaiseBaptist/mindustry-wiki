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
NOHANDS
def out_good(p: Maybe<&2, B.Part>, +far: Nat, +parts: +List<B.Part>, +i: Nat, +ep: {part_of(parts, i) == p : Maybe<&2, B.Part>}, +h: M.Yes(S.way_out(far, parts, p))) -> M.Yes(good_one(parts, S.Pace{True{}, far}, p, i)):
  match p:
    case Some{B.Sink{}}:
      {==}
    case Some{B.Track{+speed, +arm, +rot, Some{+to}, False{}}}:
      M.joined(Bool.not(V.overflow(part_of(parts, i))), S.quick(far, speed), no_gate(parts, i, Some{B.Track{speed, arm, rot, Some{to}, False{}}}, ep, {==}), M.left(S.quick(far, speed), S.is_sink(part_of(parts, to)), h))
NOOUT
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
SLEEPS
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
