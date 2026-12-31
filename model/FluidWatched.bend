import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./FluidWatch.bend as W
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Timing.bend as Tm

# A tick takes the watched machine at most one step: its progress p is after the
# tick p again, or adv(p), one step on. It also stays at most once in the order.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def adv(+p: U32, +gain: U32, +whole: U32) -> U32:
  W.stepped(U32.is_lt(M.rounded((p + gain : U32)), whole), M.rounded((p + gain : U32)), whole, whole)

# ---- Counting in the order ----

def swap3(+a: Nat, +b: Nat, +c: Nat) -> {Nat.add(a, Nat.add(b, c)) == Nat.add(b, Nat.add(a, c)) : Nat}:
  Equal.trans(Nat, Nat.add(a, Nat.add(b, c)), Nat.add(Nat.add(a, b), c), Nat.add(b, Nat.add(a, c)), Equal.sym(Nat, Nat.add(Nat.add(a, b), c), Nat.add(a, Nat.add(b, c)), A.add_assoc(a, b, c)),
    (%A.add_comm(b, a) : {Nat.add(_, c) == Nat.add(b, Nat.add(a, c)) : Nat}
      A.add_assoc(b, a, c)))

def rev_times(+j: Nat, xs: +List<Nat>, +acc: +List<Nat>) -> {W.times(j, List.reverse.go(&2, Nat, xs, acc)) == Nat.add(W.times(j, xs), W.times(j, acc)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +o = {M.ones(Nat.is_eq(x, j)) : Nat}
      Equal.trans(Nat, W.times(j, List.reverse.go(&2, Nat, r, x <> acc)), Nat.add(W.times(j, r), Nat.add(o, W.times(j, acc))), Nat.add(Nat.add(o, W.times(j, r)), W.times(j, acc)),
        rev_times(j, r, x <> acc),
        Equal.trans(Nat, Nat.add(W.times(j, r), Nat.add(o, W.times(j, acc))), Nat.add(o, Nat.add(W.times(j, r), W.times(j, acc))), Nat.add(Nat.add(o, W.times(j, r)), W.times(j, acc)),
          swap3(W.times(j, r), o, W.times(j, acc)), Equal.sym(Nat, Nat.add(Nat.add(o, W.times(j, r)), W.times(j, acc)), Nat.add(o, Nat.add(W.times(j, r), W.times(j, acc))), A.add_assoc(o, W.times(j, r), W.times(j, acc)))))

def moved4(+q: Nat, +r: Nat, +o: Nat, +a: Nat) -> {Nat.add(q, Nat.add(r, Nat.add(o, a))) == Nat.add(o, Nat.add(Nat.add(q, r), a)) : Nat}:
  Equal.trans(Nat, Nat.add(q, Nat.add(r, Nat.add(o, a))), Nat.add(Nat.add(q, r), Nat.add(o, a)), Nat.add(o, Nat.add(Nat.add(q, r), a)), Equal.sym(Nat, Nat.add(Nat.add(q, r), Nat.add(o, a)), Nat.add(q, Nat.add(r, Nat.add(o, a))), A.add_assoc(q, r, Nat.add(o, a))), swap3(Nat.add(q, r), o, a))

def swap_times(+j: Nat, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {W.times(j, M.swap.go(t, h, acc)) == Nat.add(M.ones(Nat.is_eq(h, j)), Nat.add(W.times(j, t), W.times(j, acc))) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(Nat.is_eq(h, j)), n), W.times(j, List.reverse(&2, Nat, acc)), W.times(j, acc),
        Equal.trans(Nat, W.times(j, List.reverse(&2, Nat, acc)), Nat.add(W.times(j, acc), 0n), W.times(j, acc), rev_times(j, acc, Nil{}), A.add_zero(W.times(j, acc))))
    case Con{+x, +r}:
      +o = {M.ones(Nat.is_eq(h, j)) : Nat}
      +q = {M.ones(Nat.is_eq(x, j)) : Nat}
      Equal.trans(Nat, W.times(j, M.swap.go(r, x, h <> acc)), Nat.add(q, Nat.add(W.times(j, r), Nat.add(o, W.times(j, acc)))), Nat.add(o, Nat.add(Nat.add(q, W.times(j, r)), W.times(j, acc))),
        swap_times(j, r, x, h <> acc), moved4(q, W.times(j, r), o, W.times(j, acc)))

def swapped_times(+j: Nat, todo: +List<Nat>) -> {W.times(j, M.swap(todo)) == W.times(j, todo) : Nat}:
  match todo:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, W.times(j, M.swap.go(t, h, Nil{})), Nat.add(M.ones(Nat.is_eq(h, j)), Nat.add(W.times(j, t), 0n)), Nat.add(M.ones(Nat.is_eq(h, j)), W.times(j, t)), swap_times(j, t, h, Nil{}),
        Equal.cong(Nat, Nat, n => Nat.add(M.ones(Nat.is_eq(h, j)), n), Nat.add(W.times(j, t), 0n), W.times(j, t), A.add_zero(W.times(j, t))))

# ---- Storing the block that had its turn ----

def swap_seats(+done: +List<Nat>, +todo: +List<Nat>, k: W.Eye, y: Yes(W.seats_in(done, todo, k))) -> Yes(W.seats_in(done, M.swap(todo), k)):
  match k:
    case W.Eye{+j, a, b, +left, +cap, gain, whole}:
      %Equal.sym(Nat, W.times(j, M.swap(todo)), W.times(j, todo), swapped_times(j, todo)) : Yes(Bool.and(Nat.is_le(_, left), Nat.is_le(Nat.add(W.times(j, done), _), cap)))
      y

def done_seats(+i: Nat, +done: +List<Nat>, +todo: +List<Nat>, k: W.Eye, +n: {Nat.is_eq(i, W.at(k)) == False{} : Bool}, y: Yes(W.seats_in(done, todo, k))) -> Yes(W.seats_in(i <> done, todo, k)):
  match k:
    case W.Eye{+j, a, b, +left, +cap, gain, whole}:
      %Equal.sym(Bool, Nat.is_eq(i, j), False{}, n) : Yes(Bool.and(Nat.is_le(W.times(j, todo), left), Nat.is_le(Nat.add(Nat.add(M.ones(_), W.times(j, done)), W.times(j, todo)), cap)))
      y

def next_l(b: Bool, +t: Nat, +d: Nat, +left: Nat, +cap: Nat, n: {b == False{} : Bool}, y: Yes(Bool.and(Nat.is_le(Nat.add(M.ones(b), t), left), Nat.is_le(Nat.add(d, Nat.add(M.ones(b), t)), cap)))) -> Le(t, left):
  match b:
    case False{}:
      R.and_l(Nat.is_le(t, left), Nat.is_le(Nat.add(d, t), cap), y)
    case True{}:
      Empty.absurd(Le(t, left), A.true_false(n))

def next_r(b: Bool, +t: Nat, +d: Nat, +left: Nat, +cap: Nat, n: {b == False{} : Bool}, y: Yes(Bool.and(Nat.is_le(Nat.add(M.ones(b), t), left), Nat.is_le(Nat.add(d, Nat.add(M.ones(b), t)), cap)))) -> Le(Nat.add(d, t), cap):
  match b:
    case False{}:
      R.and_r(Nat.is_le(t, left), Nat.is_le(Nat.add(d, t), cap), y)
    case True{}:
      Empty.absurd(Le(Nat.add(d, t), cap), A.true_false(n))

def next_seats(+i: Nat, +done: +List<Nat>, +r: +List<Nat>, k: W.Eye, +n: {Nat.is_eq(i, W.at(k)) == False{} : Bool}, +y: Yes(W.seats_in(done, i <> r, k))) -> Yes(W.seats_in(done, r, k)):
  match k:
    case W.Eye{+j, a, b, +left, +cap, gain, whole}:
      R.and_i(Nat.is_le(W.times(j, r), left), Nat.is_le(Nat.add(W.times(j, done), W.times(j, r)), cap), next_l(Nat.is_eq(i, j), W.times(j, r), W.times(j, done), left, cap, n, y), next_r(Nat.is_eq(i, j), W.times(j, r), W.times(j, done), left, cap, n, y))

def requeue_other(gone: Bool, +c: G.Cell, +i: Nat, w: G.Work, +k: W.Eye, +n: {Nat.is_eq(i, W.at(k)) == False{} : Bool}, +h: Yes(W.fits(Some{i}, c, k)), +y: W.Fit(w, k)) -> W.Fit(G.requeue(gone, c, i, w), k):
  match gone w:
    case True{} G.Work{+cells, +done, +todo, sold, wrong, lost}:
      R.and_i(W.clean(List.set(&2, G.Cell, cells, i, c), k), W.seats_in(done, M.swap(todo), k), W.set_clean(cells, i, k, c, R.and_l(W.clean(cells, k), W.seats_in(done, todo, k), y), h), swap_seats(done, todo, k, R.and_r(W.clean(cells, k), W.seats_in(done, todo, k), y)))
    case False{} G.Work{+cells, +done, +todo, sold, wrong, lost}:
      R.and_i(W.clean(List.set(&2, G.Cell, cells, i, c), k), W.seats_in(i <> done, todo, k), W.set_clean(cells, i, k, c, R.and_l(W.clean(cells, k), W.seats_in(done, todo, k), y), h), done_seats(i, done, todo, k, n, R.and_r(W.clean(cells, k), W.seats_in(done, todo, k), y)))

# What may stand at the place doesn't hang on the turns, and a wider choice of
# progress allows more.
def same_bare(c: Maybe<&2, G.Cell>, +j: Nat, +a: U32, +b: U32, +gain: U32, +whole: U32, +l1: Nat, +c1: Nat, +l2: Nat, +c2: Nat, y: Yes(W.bare_at(c, W.Eye{j, a, b, l1, c1, gain, whole}))) -> Yes(W.bare_at(c, W.Eye{j, a, b, l2, c2, gain, whole})):
  match c:
    case None{}:
      {==}
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Craft{+m, +held, +p, +turn}}:
      y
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

def wide_mine(x: Bool, a: Bool, b: Bool, y: Yes(Bool.and(x, Bool.or(a, a)))) -> Yes(Bool.and(x, Bool.or(a, b))):
  match x a:
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(Yes(b), A.true_false(Equal.sym(Bool, False{}, True{}, y)))
    case False{} a:
      y

def wide_bare(c: Maybe<&2, G.Cell>, +j: Nat, +a: U32, +b: U32, +gain: U32, +whole: U32, +l1: Nat, +c1: Nat, +l2: Nat, +c2: Nat, y: Yes(W.bare_at(c, W.Eye{j, a, a, l1, c1, gain, whole}))) -> Yes(W.bare_at(c, W.Eye{j, a, b, l2, c2, gain, whole})):
  match c:
    case None{}:
      {==}
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Craft{+m, +held, +p, +turn}}:
      wide_mine(U32.is_eq(G.whole_of(m), whole), U32.is_eq(p, a), U32.is_eq(p, b), y)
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

# The place itself had its turn: from no turn left and none taken, to one taken.
def own_swap(+i: Nat, +a: U32, +b: U32, +gain: U32, +whole: U32, +done: +List<Nat>, +todo: +List<Nat>, +y: Yes(W.seats_in(done, todo, W.Eye{i, a, b, 0n, 0n, gain, whole}))) -> Yes(W.seats_in(done, M.swap(todo), W.Eye{i, a, b, 0n, 1n, gain, whole})):
  %Equal.sym(Nat, W.times(i, M.swap(todo)), W.times(i, todo), swapped_times(i, todo)) : Yes(Bool.and(Nat.is_le(_, 0n), Nat.is_le(Nat.add(W.times(i, done), _), 1n)))
  R.and_i(Nat.is_le(W.times(i, todo), 0n), Nat.is_le(Nat.add(W.times(i, done), W.times(i, todo)), 1n), R.and_l(Nat.is_le(W.times(i, todo), 0n), Nat.is_le(Nat.add(W.times(i, done), W.times(i, todo)), 0n), y),
    A.le_trans(Nat.add(W.times(i, done), W.times(i, todo)), 0n, 1n, R.and_r(Nat.is_le(W.times(i, todo), 0n), Nat.is_le(Nat.add(W.times(i, done), W.times(i, todo)), 0n), y), {==}))

def own_done(+i: Nat, +a: U32, +b: U32, +gain: U32, +whole: U32, +done: +List<Nat>, +todo: +List<Nat>, +y: Yes(W.seats_in(done, todo, W.Eye{i, a, b, 0n, 0n, gain, whole}))) -> Yes(W.seats_in(i <> done, todo, W.Eye{i, a, b, 0n, 1n, gain, whole})):
  %Equal.sym(Bool, Nat.is_eq(i, i), True{}, A.is_eq_refl(i)) : Yes(Bool.and(Nat.is_le(W.times(i, todo), 0n), Nat.is_le(Nat.add(Nat.add(M.ones(_), W.times(i, done)), W.times(i, todo)), 1n)))
  y

def requeue_own(gone: Bool, +c: G.Cell, +i: Nat, w: G.Work, +a: U32, +b: U32, +gain: U32, +whole: U32, +h: Yes(W.fits(Some{i}, c, W.Eye{i, a, b, 0n, 0n, gain, whole})), +y: W.Fit(w, W.Eye{i, a, b, 0n, 0n, gain, whole})) -> W.Fit(G.requeue(gone, c, i, w), W.Eye{i, a, b, 0n, 1n, gain, whole}):
  match gone w:
    case True{} G.Work{+cells, +done, +todo, sold, wrong, lost}:
      R.and_i(W.clean(List.set(&2, G.Cell, cells, i, c), W.Eye{i, a, b, 0n, 1n, gain, whole}), W.seats_in(done, M.swap(todo), W.Eye{i, a, b, 0n, 1n, gain, whole}), same_bare(List.get(&2, G.Cell, List.set(&2, G.Cell, cells, i, c), i), i, a, b, gain, whole, 0n, 0n, 0n, 1n, W.set_clean(cells, i, W.Eye{i, a, b, 0n, 0n, gain, whole}, c, R.and_l(W.clean(cells, W.Eye{i, a, b, 0n, 0n, gain, whole}), W.seats_in(done, todo, W.Eye{i, a, b, 0n, 0n, gain, whole}), y), h)), own_swap(i, a, b, gain, whole, done, todo, R.and_r(W.clean(cells, W.Eye{i, a, b, 0n, 0n, gain, whole}), W.seats_in(done, todo, W.Eye{i, a, b, 0n, 0n, gain, whole}), y)))
    case False{} G.Work{+cells, +done, +todo, sold, wrong, lost}:
      R.and_i(W.clean(List.set(&2, G.Cell, cells, i, c), W.Eye{i, a, b, 0n, 1n, gain, whole}), W.seats_in(i <> done, todo, W.Eye{i, a, b, 0n, 1n, gain, whole}), same_bare(List.get(&2, G.Cell, List.set(&2, G.Cell, cells, i, c), i), i, a, b, gain, whole, 0n, 0n, 0n, 1n, W.set_clean(cells, i, W.Eye{i, a, b, 0n, 0n, gain, whole}, c, R.and_l(W.clean(cells, W.Eye{i, a, b, 0n, 0n, gain, whole}), W.seats_in(done, todo, W.Eye{i, a, b, 0n, 0n, gain, whole}), y), h)), own_done(i, a, b, gain, whole, done, todo, R.and_r(W.clean(cells, W.Eye{i, a, b, 0n, 0n, gain, whole}), W.seats_in(done, todo, W.Eye{i, a, b, 0n, 0n, gain, whole}), y)))

# ---- One turn ----

def settle_other(+i: Nat, r: G.Moved, +k: W.Eye, +n: {Nat.is_eq(i, W.at(k)) == False{} : Bool}, +z: Yes(W.ok(r, i, k))) -> W.Fit(G.settle(i, r), k):
  match r:
    case G.Moved{+c, +w}:
      requeue_other(G.cell_asleep(c), c, i, w, k, n, R.and_r(W.good(w, k), W.fits(Some{i}, c, k), z), R.and_l(W.good(w, k), W.fits(Some{i}, c, k), z))

def settle_own(+i: Nat, r: G.Moved, +a: U32, +b: U32, +gain: U32, +whole: U32, +z: Yes(W.ok(r, i, W.Eye{i, a, b, 0n, 0n, gain, whole}))) -> W.Fit(G.settle(i, r), W.Eye{i, a, b, 0n, 1n, gain, whole}):
  match r:
    case G.Moved{+c, +w}:
      requeue_own(G.cell_asleep(c), c, i, w, a, b, gain, whole, R.and_r(W.good(w, W.Eye{i, a, b, 0n, 0n, gain, whole}), W.fits(Some{i}, c, W.Eye{i, a, b, 0n, 0n, gain, whole}), z), R.and_l(W.good(w, W.Eye{i, a, b, 0n, 0n, gain, whole}), W.fits(Some{i}, c, W.Eye{i, a, b, 0n, 0n, gain, whole}), z))

# Another place: whatever its machine does is all right.
def far(b: Bool, -x: Bool, n: {b == False{} : Bool}) -> Yes(Bool.or(Bool.not(b), x)):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(Yes(Bool.or(Bool.not(True{}), x)), A.true_false(n))

def onward_far(part: Maybe<&2, G.Part>, c: G.Cell, +i: Nat, +k: W.Eye, +n: {Nat.is_eq(i, W.at(k)) == False{} : Bool}) -> Yes(W.onward(part, c, i, k)):
  match part:
    case None{}:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      {==}
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      match c:
        case G.Belt{+load, +low, +nap}:
          {==}
        case G.Craft{+m, +held, +p, +turn}:
          far(Nat.is_eq(i, W.at(k)), W.mine(m, W.stepped(U32.is_lt(M.rounded((p + gn : U32)), fu), M.rounded((p + gn : U32)), fu, G.whole_of(m)), k), n)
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
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          {==}
        case G.Still{}:
          {==}
    case Some{G.Hub{+nr}}:
      {==}
    case Some{G.Cross{+nr}}:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

def visit_other(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +k: W.Eye, +nt: Yes(W.calm(parts, k)), +n: {Nat.is_eq(i, W.at(k)) == False{} : Bool}, +h: Yes(W.fits_at(Some{i}, cell, k)), +y: W.Fit(w, k)) -> W.Fit(G.visit(cell, part, parts, t, i, w), k):
  match cell w:
    case None{} G.Work{+cells, +done, +todo, sold, wrong, lost}:
      R.and_i(W.clean(cells, k), W.seats_in(i <> done, todo, k), R.and_l(W.clean(cells, k), W.seats_in(done, todo, k), y), done_seats(i, done, todo, k, n, R.and_r(W.clean(cells, k), W.seats_in(done, todo, k), y)))
    case Some{+c} +w:
      settle_other(i, G.update(part, c, parts, t, i, w), k, n, W.update_ok(part, c, parts, t, i, w, k, nt, h, onward_far(part, c, i, k, n), y))

# The place itself: before its turn its progress is a, after it a or adv(a).
def two_same(a: Bool, y: Yes(Bool.or(a, a))) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      y

# A place that is itself.
def near(b: Bool, -x: Bool, e: {b == True{} : Bool}, y: Yes(Bool.or(Bool.not(b), x))) -> Yes(x):
  match b:
    case True{}:
      y
    case False{}:
      Empty.absurd(Yes(x), A.true_false(Equal.sym(Bool, False{}, True{}, e)))

def is_a(+m: G.Maker, +p: U32, +i: Nat, +a: U32, +gain: U32, +whole: U32, +h: Yes(W.own(m, p, i, W.Eye{i, a, a, 1n, 1n, gain, whole}))) -> Yes(Bool.and(U32.is_eq(G.whole_of(m), whole), U32.is_eq(p, a))):
  +z = {near(Nat.is_eq(i, i), W.mine(m, p, W.Eye{i, a, a, 1n, 1n, gain, whole}), A.is_eq_refl(i), h) : Yes(W.mine(m, p, W.Eye{i, a, a, 1n, 1n, gain, whole}))}
  R.and_i(U32.is_eq(G.whole_of(m), whole), U32.is_eq(p, a), R.and_l(U32.is_eq(G.whole_of(m), whole), Bool.or(U32.is_eq(p, a), U32.is_eq(p, a)), z),
    two_same(U32.is_eq(p, a), R.and_r(U32.is_eq(G.whole_of(m), whole), Bool.or(U32.is_eq(p, a), U32.is_eq(p, a)), z)))

def stay(+m: G.Maker, +p: U32, +i: Nat, +a: U32, +gain: U32, +whole: U32, +h: Yes(W.own(m, p, i, W.Eye{i, a, a, 1n, 1n, gain, whole}))) -> Yes(W.own(m, p, i, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole})):
  +z = {is_a(m, p, i, a, gain, whole, h) : Yes(Bool.and(U32.is_eq(G.whole_of(m), whole), U32.is_eq(p, a)))}
  T.or_r(Bool.not(Nat.is_eq(i, i)), W.mine(m, p, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole}), R.and_i(U32.is_eq(G.whole_of(m), whole), Bool.or(U32.is_eq(p, a), U32.is_eq(p, adv(a, gain, whole))), R.and_l(U32.is_eq(G.whole_of(m), whole), U32.is_eq(p, a), z),
    T.or_l(U32.is_eq(p, a), U32.is_eq(p, adv(a, gain, whole)), R.and_r(U32.is_eq(G.whole_of(m), whole), U32.is_eq(p, a), z))))

def step_eq(+p: U32, +gain2: U32, +full: U32, +big: U32, +a: U32, +gain: U32, +whole: U32, +e1: {p == a : U32}, +e2: {gain2 == gain : U32}, +e3: {full == whole : U32}, +e4: {big == whole : U32}) -> {W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, big) == adv(a, gain, whole) : U32}:
  %e1 : {W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, big) == adv(_, gain, whole) : U32}
  %e2 : {W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, big) == adv(p, _, whole) : U32}
  %e4 : {W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, big) == W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), _), M.rounded((p + gain2 : U32)), _, _) : U32}
  %Equal.trans(U32, full, whole, big, e3, Equal.sym(U32, big, whole, e4)) : {W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, big) == W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), _), M.rounded((p + gain2 : U32)), _, big) : U32}
  {==}

def eq_yes(+x: U32, +y: U32, e: {x == y : U32}) -> Yes(U32.is_eq(x, y)):
  %e : Yes(U32.is_eq(x, _))
  M.u32_same(x)

def go_on(+m: G.Maker, +p: U32, +gain2: U32, +full: U32, +i: Nat, +a: U32, +gain: U32, +whole: U32, +h: Yes(W.own(m, p, i, W.Eye{i, a, a, 1n, 1n, gain, whole})), +c: Yes(Bool.and(U32.is_eq(gain2, gain), U32.is_eq(full, whole)))) -> Yes(W.own(m, W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, G.whole_of(m)), i, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole})):
  +big = {G.whole_of(m) : U32}
  +z = {is_a(m, p, i, a, gain, whole, h) : Yes(Bool.and(U32.is_eq(big, whole), U32.is_eq(p, a)))}
  +w1 = {R.and_l(U32.is_eq(big, whole), U32.is_eq(p, a), z) : Yes(U32.is_eq(big, whole))}
  T.or_r(Bool.not(Nat.is_eq(i, i)), W.mine(m, W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, big), W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole}), R.and_i(U32.is_eq(big, whole), Bool.or(U32.is_eq(W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, big), a), U32.is_eq(W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, big), adv(a, gain, whole))), w1,
    T.or_r(U32.is_eq(W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, big), a), U32.is_eq(W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, big), adv(a, gain, whole)), eq_yes(W.stepped(U32.is_lt(M.rounded((p + gain2 : U32)), full), M.rounded((p + gain2 : U32)), full, big), adv(a, gain, whole),
      step_eq(p, gain2, full, big, a, gain, whole, M.u32_sound(p, a, R.and_r(U32.is_eq(big, whole), U32.is_eq(p, a), z)), M.u32_sound(gain2, gain, R.and_l(U32.is_eq(gain2, gain), U32.is_eq(full, whole), c)),
        M.u32_sound(full, whole, R.and_r(U32.is_eq(gain2, gain), U32.is_eq(full, whole), c)), M.u32_sound(big, whole, w1))))))

def fits_now(c: G.Cell, +i: Nat, +a: U32, +gain: U32, +whole: U32, +h: Yes(W.fits(Some{i}, c, W.Eye{i, a, a, 1n, 1n, gain, whole}))) -> Yes(W.fits(Some{i}, c, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole})):
  match c:
    case G.Craft{+m, held, +p, turn}:
      stay(m, p, i, a, gain, whole, h)
    case G.Belt{+load, +low, +nap}:
      h
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      h
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      h
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      h
    case G.Flips{+e1, +n1, +w1, +s1}:
      h
    case G.Lift{+tm, +ls, +pp}:
      h
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      h
    case G.Still{}:
      h

def onward_now(part: Maybe<&2, G.Part>, c: G.Cell, +i: Nat, +a: U32, +gain: U32, +whole: U32, +h: Yes(W.fits(Some{i}, c, W.Eye{i, a, a, 1n, 1n, gain, whole})), +nt: Yes(W.calm_at(part, W.Eye{i, a, a, 1n, 1n, gain, whole}))) -> Yes(W.onward(part, c, i, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole})):
  match part:
    case None{}:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      {==}
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      match c:
        case G.Belt{+load, +low, +nap}:
          {==}
        case G.Craft{+m, +held, +p, +turn}:
          go_on(m, p, gn, fu, i, a, gain, whole, h, nt)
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
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          {==}
        case G.Still{}:
          {==}
    case Some{G.Hub{+nr}}:
      {==}
    case Some{G.Cross{+nr}}:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

# ---- All turns ----

def rest_fit(+cells: +List<G.Cell>, +done: +List<Nat>, +i: Nat, +r: +List<Nat>, +k: W.Eye, +n: {Nat.is_eq(i, W.at(k)) == False{} : Bool}, +y: Yes(Bool.and(W.clean(cells, k), W.seats_in(done, i <> r, k)))) -> Yes(Bool.and(W.clean(cells, k), W.seats_in(done, r, k))):
  R.and_i(W.clean(cells, k), W.seats_in(done, r, k), R.and_l(W.clean(cells, k), W.seats_in(done, i <> r, k), y), next_seats(i, done, r, k, n, R.and_r(W.clean(cells, k), W.seats_in(done, i <> r, k), y)))

def none_left(b: Bool, +t: Nat, y: Le(Nat.add(M.ones(b), t), 0n)) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(Equal.sym(Bool, False{}, True{}, y)))

# After its turn the place is only left alone.
def run_late(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +j: Nat, +a: U32, +b: U32, +gain: U32, +whole: U32, +nt: Yes(W.calm(parts, W.Eye{j, a, b, 0n, 1n, gain, whole})), +y: W.Fit(w, W.Eye{j, a, b, 0n, 1n, gain, whole})) -> W.Fit(G.run(fuel, parts, t, w), W.Eye{j, a, b, 0n, 1n, gain, whole}):
  match fuel w:
    case 0n G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 0n G.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      y
    case 1n+f G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 1n+f G.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +n = {none_left(Nat.is_eq(i, j), W.times(j, r), R.and_l(Nat.is_le(W.times(j, i <> r), 0n), Nat.is_le(Nat.add(W.times(j, done), W.times(j, i <> r)), 1n), R.and_r(W.clean(cells, W.Eye{j, a, b, 0n, 1n, gain, whole}), W.seats_in(done, i <> r, W.Eye{j, a, b, 0n, 1n, gain, whole}), y))) : {Nat.is_eq(i, j) == False{} : Bool}}
      +y2 = {rest_fit(cells, done, i, r, W.Eye{j, a, b, 0n, 1n, gain, whole}, n, y) : W.Fit(G.Work{cells, done, r, sold, wrong, lost}, W.Eye{j, a, b, 0n, 1n, gain, whole})}
      run_late(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost}), j, a, b, gain, whole, nt,
        visit_other(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost}, W.Eye{j, a, b, 0n, 1n, gain, whole}, nt, n, W.seen_at(cells, i, W.Eye{j, a, b, 0n, 1n, gain, whole}, R.and_l(W.clean(cells, W.Eye{j, a, b, 0n, 1n, gain, whole}), W.seats_in(done, r, W.Eye{j, a, b, 0n, 1n, gain, whole}), y2)), y2))

def widen(w: G.Work, +j: Nat, +a: U32, +b: U32, +gain: U32, +whole: U32, +y: W.Fit(w, W.Eye{j, a, b, 0n, 1n, gain, whole})) -> W.Fit(w, W.Eye{j, a, b, 1n, 1n, gain, whole}):
  match w:
    case G.Work{+cells, +done, +todo, sold, wrong, lost}:
      +s = {R.and_r(W.clean(cells, W.Eye{j, a, b, 0n, 1n, gain, whole}), W.seats_in(done, todo, W.Eye{j, a, b, 0n, 1n, gain, whole}), y) : Yes(W.seats_in(done, todo, W.Eye{j, a, b, 0n, 1n, gain, whole}))}
      R.and_i(W.clean(cells, W.Eye{j, a, b, 1n, 1n, gain, whole}), W.seats_in(done, todo, W.Eye{j, a, b, 1n, 1n, gain, whole}), same_bare(List.get(&2, G.Cell, cells, j), j, a, b, gain, whole, 0n, 1n, 1n, 1n, R.and_l(W.clean(cells, W.Eye{j, a, b, 0n, 1n, gain, whole}), W.seats_in(done, todo, W.Eye{j, a, b, 0n, 1n, gain, whole}), y)),
        R.and_i(Nat.is_le(W.times(j, todo), 1n), Nat.is_le(Nat.add(W.times(j, done), W.times(j, todo)), 1n), A.le_trans(W.times(j, todo), 0n, 1n, R.and_l(Nat.is_le(W.times(j, todo), 0n), Nat.is_le(Nat.add(W.times(j, done), W.times(j, todo)), 1n), s), {==}),
          R.and_r(Nat.is_le(W.times(j, todo), 0n), Nat.is_le(Nat.add(W.times(j, done), W.times(j, todo)), 1n), s)))

def early_end(w: G.Work, +j: Nat, +a: U32, +gain: U32, +whole: U32, +y: W.Fit(w, W.Eye{j, a, a, 1n, 1n, gain, whole})) -> W.Fit(w, W.Eye{j, a, adv(a, gain, whole), 1n, 1n, gain, whole}):
  match w:
    case G.Work{+cells, +done, +todo, sold, wrong, lost}:
      R.and_i(W.clean(cells, W.Eye{j, a, adv(a, gain, whole), 1n, 1n, gain, whole}), W.seats_in(done, todo, W.Eye{j, a, adv(a, gain, whole), 1n, 1n, gain, whole}), wide_bare(List.get(&2, G.Cell, cells, j), j, a, adv(a, gain, whole), gain, whole, 1n, 1n, 1n, 1n, R.and_l(W.clean(cells, W.Eye{j, a, a, 1n, 1n, gain, whole}), W.seats_in(done, todo, W.Eye{j, a, a, 1n, 1n, gain, whole}), y)),
        R.and_r(W.clean(cells, W.Eye{j, a, a, 1n, 1n, gain, whole}), W.seats_in(done, todo, W.Eye{j, a, a, 1n, 1n, gain, whole}), y))

def first_out(+d: Nat, +r: Nat, +y: Le(Nat.add(d, 1n+r), 1n)) -> Yes(Bool.and(Nat.is_le(r, 0n), Nat.is_le(Nat.add(d, r), 0n))):
  +z = {(%A.add_succ(d, r) : Le(_, 1n); y) : Le(Nat.add(d, r), 0n)}
  R.and_i(Nat.is_le(r, 0n), Nat.is_le(Nat.add(d, r), 0n), A.le_trans(r, Nat.add(d, r), 0n, A.le_add_l(d, r), z), z)

# The place has its turn.
def before_own(+cells: +List<G.Cell>, +done: +List<Nat>, +i: Nat, +r: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: U32, +gain: U32, +whole: U32, +y: W.Fit(G.Work{cells, done, i <> r, sold, wrong, lost}, W.Eye{i, a, a, 1n, 1n, gain, whole})) -> W.Fit(G.Work{cells, done, r, sold, wrong, lost}, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole}):
  +s = {R.and_r(W.clean(cells, W.Eye{i, a, a, 1n, 1n, gain, whole}), W.seats_in(done, i <> r, W.Eye{i, a, a, 1n, 1n, gain, whole}), y) : Yes(W.seats_in(done, i <> r, W.Eye{i, a, a, 1n, 1n, gain, whole}))}
  +o = {Nat.add(M.ones(Nat.is_eq(i, i)), W.times(i, r)) : Nat}
  R.and_i(W.clean(cells, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole}), W.seats_in(done, r, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole}), wide_bare(List.get(&2, G.Cell, cells, i), i, a, adv(a, gain, whole), gain, whole, 1n, 1n, 0n, 0n, R.and_l(W.clean(cells, W.Eye{i, a, a, 1n, 1n, gain, whole}), W.seats_in(done, i <> r, W.Eye{i, a, a, 1n, 1n, gain, whole}), y)),
    first_out(W.times(i, done), W.times(i, r), (%A.is_eq_refl(i) : Le(Nat.add(W.times(i, done), Nat.add(M.ones(_), W.times(i, r))), 1n)
      R.and_r(Nat.is_le(o, 1n), Nat.is_le(Nat.add(W.times(i, done), o), 1n), s))))

def calm_same(p: Maybe<&2, G.Part>, +j: Nat, +a: U32, +b: U32, +a2: U32, +b2: U32, +gain: U32, +whole: U32, +l1: Nat, +c1: Nat, +l2: Nat, +c2: Nat, y: Yes(W.calm_at(p, W.Eye{j, a, b, l1, c1, gain, whole}))) -> Yes(W.calm_at(p, W.Eye{j, a2, b2, l2, c2, gain, whole})):
  match p:
    case None{}:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      y
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      y
    case Some{G.Hub{+nr}}:
      {==}
    case Some{G.Cross{+nr}}:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

def visit_own(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +a: U32, +gain: U32, +whole: U32, +nt: Yes(W.calm_at(part, W.Eye{i, a, a, 1n, 1n, gain, whole})), +nt2: Yes(W.calm(parts, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole})), +h: Yes(W.fits_at(Some{i}, cell, W.Eye{i, a, a, 1n, 1n, gain, whole})), +y: W.Fit(w, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole})) -> W.Fit(G.visit(cell, part, parts, t, i, w), W.Eye{i, a, adv(a, gain, whole), 0n, 1n, gain, whole}):
  match cell w:
    case None{} G.Work{+cells, +done, +todo, sold, wrong, lost}:
      R.and_i(W.clean(cells, W.Eye{i, a, adv(a, gain, whole), 0n, 1n, gain, whole}), W.seats_in(i <> done, todo, W.Eye{i, a, adv(a, gain, whole), 0n, 1n, gain, whole}), same_bare(List.get(&2, G.Cell, cells, i), i, a, adv(a, gain, whole), gain, whole, 0n, 0n, 0n, 1n, R.and_l(W.clean(cells, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole}), W.seats_in(done, todo, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole}), y)), own_done(i, a, adv(a, gain, whole), gain, whole, done, todo, R.and_r(W.clean(cells, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole}), W.seats_in(done, todo, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole}), y)))
    case Some{+c} +w:
      settle_own(i, G.update(part, c, parts, t, i, w), a, adv(a, gain, whole), gain, whole, W.update_ok(part, c, parts, t, i, w, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole}, nt2, fits_now(c, i, a, gain, whole, h), onward_now(part, c, i, a, gain, whole, h, nt), y))

def run_own(+f: Nat, +parts: +List<G.Part>, +t: B.Tick, +cells: +List<G.Cell>, +done: +List<Nat>, +i: Nat, +r: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: U32, +gain: U32, +whole: U32, +nt: Yes(W.calm(parts, W.Eye{i, a, a, 1n, 1n, gain, whole})), +y: W.Fit(G.Work{cells, done, i <> r, sold, wrong, lost}, W.Eye{i, a, a, 1n, 1n, gain, whole})) ->
    W.Fit(G.run(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost})), W.Eye{i, a, adv(a, gain, whole), 1n, 1n, gain, whole}):
  +y2 = {before_own(cells, done, i, r, sold, wrong, lost, a, gain, whole, y) : W.Fit(G.Work{cells, done, r, sold, wrong, lost}, W.Eye{i, a, adv(a, gain, whole), 0n, 0n, gain, whole})}
  +v = {G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost}) : G.Work}
  widen(G.run(f, parts, t, v), i, a, adv(a, gain, whole), gain, whole,
    run_late(f, parts, t, v, i, a, adv(a, gain, whole), gain, whole, calm_same(List.get(&2, G.Part, parts, i), i, a, a, a, adv(a, gain, whole), gain, whole, 1n, 1n, 0n, 1n, nt),
      visit_own(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost}, a, gain, whole, nt, calm_same(List.get(&2, G.Part, parts, i), i, a, a, a, adv(a, gain, whole), gain, whole, 1n, 1n, 0n, 0n, nt),
        W.seen_at(cells, i, W.Eye{i, a, a, 1n, 1n, gain, whole}, R.and_l(W.clean(cells, W.Eye{i, a, a, 1n, 1n, gain, whole}), W.seats_in(done, i <> r, W.Eye{i, a, a, 1n, 1n, gain, whole}), y)), y2)))

def run_here(+f: Nat, +parts: +List<G.Part>, +t: B.Tick, +cells: +List<G.Cell>, +done: +List<Nat>, +i: Nat, +r: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +j: Nat, +a: U32, +gain: U32, +whole: U32, +nt: Yes(W.calm(parts, W.Eye{j, a, a, 1n, 1n, gain, whole})), +y: W.Fit(G.Work{cells, done, i <> r, sold, wrong, lost}, W.Eye{j, a, a, 1n, 1n, gain, whole}), +e: {i == j : Nat}) -> W.Fit(G.run(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost})), W.Eye{j, a, adv(a, gain, whole), 1n, 1n, gain, whole}):
  +nt2 = {(%Equal.sym(Nat, i, j, e) : Yes(W.calm(parts, W.Eye{_, a, a, 1n, 1n, gain, whole})); nt) : Yes(W.calm(parts, W.Eye{i, a, a, 1n, 1n, gain, whole}))}
  +y2 = {(%Equal.sym(Nat, i, j, e) : W.Fit(G.Work{cells, done, i <> r, sold, wrong, lost}, W.Eye{_, a, a, 1n, 1n, gain, whole}); y) : W.Fit(G.Work{cells, done, i <> r, sold, wrong, lost}, W.Eye{i, a, a, 1n, 1n, gain, whole})}
  %e : W.Fit(G.run(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost})), W.Eye{_, a, adv(a, gain, whole), 1n, 1n, gain, whole})
  run_own(f, parts, t, cells, done, i, r, sold, wrong, lost, a, gain, whole, nt2, y2)

def pick_run(b: Bool, +f: Nat, +parts: +List<G.Part>, +t: B.Tick, +cells: +List<G.Cell>, +done: +List<Nat>, +i: Nat, +r: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +j: Nat, +a: U32, +gain: U32, +whole: U32, +nt: Yes(W.calm(parts, W.Eye{j, a, a, 1n, 1n, gain, whole})), +y: W.Fit(G.Work{cells, done, i <> r, sold, wrong, lost}, W.Eye{j, a, a, 1n, 1n, gain, whole}), +e: {Nat.is_eq(i, j) == b : Bool},
  more: W.Fit(G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost}), W.Eye{j, a, a, 1n, 1n, gain, whole}) -> W.Fit(G.run(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost})), W.Eye{j, a, adv(a, gain, whole), 1n, 1n, gain, whole})) -> W.Fit(G.run(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost})), W.Eye{j, a, adv(a, gain, whole), 1n, 1n, gain, whole}):
  match b:
    case True{}:
      run_here(f, parts, t, cells, done, i, r, sold, wrong, lost, j, a, gain, whole, nt, y, A.eq_of_is_eq(i, j, e))
    case False{}:
      +y2 = {rest_fit(cells, done, i, r, W.Eye{j, a, a, 1n, 1n, gain, whole}, e, y) : W.Fit(G.Work{cells, done, r, sold, wrong, lost}, W.Eye{j, a, a, 1n, 1n, gain, whole})}
      more(visit_other(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost}, W.Eye{j, a, a, 1n, 1n, gain, whole}, nt, e, W.seen_at(cells, i, W.Eye{j, a, a, 1n, 1n, gain, whole}, R.and_l(W.clean(cells, W.Eye{j, a, a, 1n, 1n, gain, whole}), W.seats_in(done, r, W.Eye{j, a, a, 1n, 1n, gain, whole}), y2)), y2))

def run_early(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +j: Nat, +a: U32, +gain: U32, +whole: U32, +nt: Yes(W.calm(parts, W.Eye{j, a, a, 1n, 1n, gain, whole})), +y: W.Fit(w, W.Eye{j, a, a, 1n, 1n, gain, whole})) -> W.Fit(G.run(fuel, parts, t, w), W.Eye{j, a, adv(a, gain, whole), 1n, 1n, gain, whole}):
  match fuel w:
    case 0n G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      early_end(G.Work{cells, done, Nil{}, sold, wrong, lost}, j, a, gain, whole, y)
    case 0n G.Work{+cells, +done, Con{+i, +r}, +sold, wrong, lost}:
      early_end(G.Work{cells, done, i <> r, sold, False{}, True{}}, j, a, gain, whole, y)
    case 1n+f G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      early_end(G.Work{cells, done, Nil{}, sold, wrong, lost}, j, a, gain, whole, y)
    case 1n++f G.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      pick_run(Nat.is_eq(i, j), f, parts, t, cells, done, i, r, sold, wrong, lost, j, a, gain, whole, nt, y, {==},
        z => run_early(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost}), j, a, gain, whole, nt, z))

# ---- A tick ----

# The watched place in a state: k says what may stand there.
def held(s: G.State, +k: W.Eye) -> Bool:
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      Bool.and(W.clean(cells, k), Nat.is_le(W.times(W.at(k), order), 1n))

def after_state(r: G.After) -> G.State:
  match r:
    case G.After{s, sold}:
      s

def close_ok(p: G.Pour, +clock: Nat, +fault: Bool, +j: Nat, +a: U32, +b: U32, +gain: U32, +whole: U32, +y: W.Fit(G.work_of(p), W.Eye{j, a, b, 1n, 1n, gain, whole})) -> Yes(held(after_state(G.close(p, clock, fault)), W.Eye{j, a, b, 1n, 1n, gain, whole})):
  match p:
    case G.Pour{levels, G.Work{+cells, +done, +todo, sold, wrong, lost}}:
      R.and_i(W.clean(cells, W.Eye{j, a, b, 1n, 1n, gain, whole}), Nat.is_le(W.times(j, List.reverse.go(&2, Nat, done, todo)), 1n), R.and_l(W.clean(cells, W.Eye{j, a, b, 1n, 1n, gain, whole}), W.seats_in(done, todo, W.Eye{j, a, b, 1n, 1n, gain, whole}), y),
        (%Equal.sym(Nat, W.times(j, List.reverse.go(&2, Nat, done, todo)), Nat.add(W.times(j, done), W.times(j, todo)), rev_times(j, done, todo)) : Le(_, 1n)
          R.and_r(Nat.is_le(W.times(j, todo), 1n), Nat.is_le(Nat.add(W.times(j, done), W.times(j, todo)), 1n), R.and_r(W.clean(cells, W.Eye{j, a, b, 1n, 1n, gain, whole}), W.seats_in(done, todo, W.Eye{j, a, b, 1n, 1n, gain, whole}), y))))

def ran_ok(+parts: +List<G.Part>, +t: B.Tick, p: G.Pour, +j: Nat, +a: U32, +gain: U32, +whole: U32, +nt: Yes(W.calm(parts, W.Eye{j, a, a, 1n, 1n, gain, whole})), +y: W.Fit(G.work_of(p), W.Eye{j, a, a, 1n, 1n, gain, whole})) -> W.Fit(G.work_of(G.ran(parts, t, p)), W.Eye{j, a, adv(a, gain, whole), 1n, 1n, gain, whole}):
  match p:
    case G.Pour{levels, +w}:
      run_early(Nat.mul(4n, List.length(&2, G.Part, parts)), parts, t, w, j, a, gain, whole, nt, y)

def start_ok(+cells: +List<G.Cell>, +order: +List<Nat>, +j: Nat, +a: U32, +gain: U32, +whole: U32, +y: Yes(Bool.and(W.clean(cells, W.Eye{j, a, a, 1n, 1n, gain, whole}), Nat.is_le(W.times(j, order), 1n)))) -> W.Fit(G.Work{cells, Nil{}, order, 0n, False{}, False{}}, W.Eye{j, a, a, 1n, 1n, gain, whole}):
  +o = {R.and_r(W.clean(cells, W.Eye{j, a, a, 1n, 1n, gain, whole}), Nat.is_le(W.times(j, order), 1n), y) : Le(W.times(j, order), 1n)}
  R.and_i(W.clean(cells, W.Eye{j, a, a, 1n, 1n, gain, whole}), W.seats_in(Nil{}, order, W.Eye{j, a, a, 1n, 1n, gain, whole}), R.and_l(W.clean(cells, W.Eye{j, a, a, 1n, 1n, gain, whole}), Nat.is_le(W.times(j, order), 1n), y), R.and_i(Nat.is_le(W.times(j, order), 1n), Nat.is_le(W.times(j, order), 1n), o, o))

def plant_parts(m: G.Plant) -> +List<G.Part>:
  match m:
    case G.Plant{parts, feeds, gauge}:
      parts

def tick_ok(m: G.Plant, s: G.State, +j: Nat, +a: U32, +gain: U32, +whole: U32, +nt: Yes(W.calm(plant_parts(m), W.Eye{j, a, a, 1n, 1n, gain, whole})), +y: Yes(held(s, W.Eye{j, a, a, 1n, 1n, gain, whole}))) -> Yes(held(after_state(G.tick(m, s)), W.Eye{j, a, adv(a, gain, whole), 1n, 1n, gain, whole})):
  match m s:
    case G.Plant{+parts, +feeds, gauge} G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +p0 = {G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}} : G.Pour}
      close_ok(G.ran(parts, t, G.pour(feeds, parts, t, levels, p0)), B.later(clock), fault, j, a, adv(a, gain, whole), gain, whole,
        ran_ok(parts, t, G.pour(feeds, parts, t, levels, p0), j, a, gain, whole, nt, W.pour_ok(feeds, parts, t, levels, p0, W.Eye{j, a, a, 1n, 1n, gain, whole}, nt, start_ok(cells, order, j, a, gain, whole, y))))

def after_ok(+m: G.Plant, r: G.After, +k: W.Eye, y: Yes(held(after_state(r), k))) -> Yes(held(L.live_state(G.after(m, r)), k)):
  match r:
    case G.After{s, sold}:
      y

# ONE TICK: the machine at j, whose progress was a, has a or adv(a) after it,
# whatever the inlets bring (h).
law one_step:
  for m: G.Plant
  for h: S.Haul
  for +s: G.State
  for +j: Nat
  for +a: U32
  for +gain: U32
  for +whole: U32
  for +nt: Yes(W.calm(plant_parts(m), W.Eye{j, a, a, 1n, 1n, gain, whole}))
  for +y: Yes(held(s, W.Eye{j, a, a, 1n, 1n, gain, whole}))
  Yes(held(L.after(m, h, s), W.Eye{j, a, adv(a, gain, whole), 1n, 1n, gain, whole}))

def one_step(m, h, s, j, a, gain, whole, nt, y):
  match m h:
    case G.Plant{+parts, +feeds, +gauge} S.Haul{+bs}:
      +m2 = {G.Plant{parts, L.loaded(feeds, bs), gauge} : G.Plant}
      after_ok(m2, G.tick(m2, s), W.Eye{j, a, adv(a, gain, whole), 1n, 1n, gain, whole}, tick_ok(m2, s, j, a, gain, whole, nt, y))
