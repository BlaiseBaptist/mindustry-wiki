import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Timing.bend as T

# The order in which blocks update, for any print. How often a block is listed
# (Law.count) stays the same when a sleeping belt leaves the list and the last
# entry takes its place, when a belt wakes, and when the lists are put together
# at the end of a tick. And the update loop: what each visit keeps, holds after it.

def tally(+xs: +List<Nat>, +k: Nat) -> Nat:
  L.count(xs, k)

def one(+x: Nat, +k: Nat) -> Nat:
  M.ones(Nat.is_eq(x, k))

def count_reverse(xs: +List<Nat>, +ys: +List<Nat>, +k: Nat) -> {L.count(List.reverse.go(&2, Nat, xs, ys), k) == Nat.add(L.count(xs, k), L.count(ys, k)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, L.count(List.reverse.go(&2, Nat, r, Con{x, ys}), k), Nat.add(L.count(r, k), Nat.add(one(x, k), L.count(ys, k))),
        Nat.add(Nat.add(one(x, k), L.count(r, k)), L.count(ys, k)),
        count_reverse(r, Con{x, ys}, k),
        Equal.trans(Nat, Nat.add(L.count(r, k), Nat.add(one(x, k), L.count(ys, k))), Nat.add(one(x, k), Nat.add(L.count(r, k), L.count(ys, k))),
          Nat.add(Nat.add(one(x, k), L.count(r, k)), L.count(ys, k)),
          A.add_left_comm(L.count(r, k), one(x, k), L.count(ys, k)),
          Equal.sym(Nat, Nat.add(Nat.add(one(x, k), L.count(r, k)), L.count(ys, k)), Nat.add(one(x, k), Nat.add(L.count(r, k), L.count(ys, k))),
            A.add_assoc(one(x, k), L.count(r, k), L.count(ys, k)))))

def count_append(xs: +List<Nat>, +ys: +List<Nat>, +k: Nat) -> {L.count(List.append(&2, Nat, xs, ys), k) == Nat.add(L.count(xs, k), L.count(ys, k)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %Equal.sym(Nat, L.count(List.append(&2, Nat, r, ys), k), Nat.add(L.count(r, k), L.count(ys, k)), count_append(r, ys, k)) :
        {Nat.add(one(x, k), _) == Nat.add(Nat.add(one(x, k), L.count(r, k)), L.count(ys, k)) : Nat}
      Equal.sym(Nat, Nat.add(Nat.add(one(x, k), L.count(r, k)), L.count(ys, k)), Nat.add(one(x, k), Nat.add(L.count(r, k), L.count(ys, k))),
        A.add_assoc(one(x, k), L.count(r, k), L.count(ys, k)))

# A belt that wakes is listed once more.
def count_wake(+xs: +List<Nat>, +i: Nat, +k: Nat) -> {L.count(M.wake(True{}, i, xs), k) == Nat.add(L.count(xs, k), one(i, k)) : Nat}:
  Equal.trans(Nat, L.count(List.append(&2, Nat, xs, [i]), k), Nat.add(L.count(xs, k), Nat.add(one(i, k), 0n)), Nat.add(L.count(xs, k), one(i, k)),
    count_append(xs, [i], k), Equal.cong(Nat, Nat, x => Nat.add(L.count(xs, k), x), Nat.add(one(i, k), 0n), one(i, k), A.add_zero(one(i, k))))

# x + (r + (h + a)) = h + ((x + r) + a)
def mixed(+x: Nat, +r: Nat, +h: Nat, +a: Nat) -> {Nat.add(x, Nat.add(r, Nat.add(h, a))) == Nat.add(h, Nat.add(Nat.add(x, r), a)) : Nat}:
  %A.add_assoc(x, r, Nat.add(h, a)) : {_ == Nat.add(h, Nat.add(Nat.add(x, r), a)) : Nat}
  A.add_left_comm(Nat.add(x, r), h, a)

def count_swap_go(t: +List<Nat>, +h: Nat, +acc: +List<Nat>, +k: Nat) ->
    {L.count(M.swap.go(t, h, acc), k) == Nat.add(one(h, k), Nat.add(L.count(t, k), L.count(acc, k))) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, x => Nat.add(one(h, k), x), L.count(List.reverse(&2, Nat, acc), k), L.count(acc, k),
        Equal.trans(Nat, L.count(List.reverse.go(&2, Nat, acc, Nil{}), k), Nat.add(L.count(acc, k), 0n), L.count(acc, k),
          count_reverse(acc, Nil{}, k), A.add_zero(L.count(acc, k))))
    case Con{+x, +r}:
      Equal.trans(Nat, L.count(M.swap.go(r, x, Con{h, acc}), k), Nat.add(one(x, k), Nat.add(L.count(r, k), Nat.add(one(h, k), L.count(acc, k)))),
        Nat.add(one(h, k), Nat.add(Nat.add(one(x, k), L.count(r, k)), L.count(acc, k))),
        count_swap_go(r, x, Con{h, acc}, k), mixed(one(x, k), L.count(r, k), one(h, k), L.count(acc, k)))

def count_swap(xs: +List<Nat>, +k: Nat) -> {L.count(M.swap(xs), k) == L.count(xs, k) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, L.count(M.swap.go(t, h, Nil{}), k), Nat.add(one(h, k), Nat.add(L.count(t, k), 0n)), Nat.add(one(h, k), L.count(t, k)),
        count_swap_go(t, h, Nil{}, k), Equal.cong(Nat, Nat, x => Nat.add(one(h, k), x), Nat.add(L.count(t, k), 0n), L.count(t, k), A.add_zero(L.count(t, k))))

# ---- Lengths ----

def len_append(xs: +List<Nat>, +ys: +List<Nat>) -> {M.len(List.append(&2, Nat, xs, ys)) == Nat.add(M.len(xs), M.len(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +r}:
      A.succ_cong(M.len(List.append(&2, Nat, r, ys)), Nat.add(M.len(r), M.len(ys)), len_append(r, ys))

def len_wake(+xs: +List<Nat>, +i: Nat) -> {M.len(M.wake(True{}, i, xs)) == 1n+M.len(xs) : Nat}:
  Equal.trans(Nat, M.len(List.append(&2, Nat, xs, [i])), Nat.add(M.len(xs), 1n), 1n+M.len(xs), len_append(xs, [i]),
    A.add_comm(M.len(xs), 1n))

# ---- All entries are of one kind ----

def All(~Good: Nat -> Bool, xs: +List<Nat>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{x, r}:
      M.Both(M.Yes(Good(x)), All(~Good, r))

def all_reverse(~Good: Nat -> Bool, xs: +List<Nat>, +ys: +List<Nat>, +a: All(~Good, xs), +b: All(~Good, ys)) -> All(~Good, List.reverse.go(&2, Nat, xs, ys)):
  match xs:
    case Nil{}:
      b
    case Con{+x, +r}:
      all_reverse(~Good, r, Con{x, ys}, M.snd(M.Yes(Good(x)), All(~Good, r), a), (M.fst(M.Yes(Good(x)), All(~Good, r), a), b))

def all_wake(~Good: Nat -> Bool, xs: +List<Nat>, +i: Nat, +a: All(~Good, xs), +g: M.Yes(Good(i))) -> All(~Good, List.append(&2, Nat, xs, [i])):
  match xs:
    case Nil{}:
      (g, Unit{})
    case Con{+x, +r}:
      (M.fst(M.Yes(Good(x)), All(~Good, r), a), all_wake(~Good, r, i, M.snd(M.Yes(Good(x)), All(~Good, r), a), g))

def all_swap_go(~Good: Nat -> Bool, t: +List<Nat>, +h: Nat, +acc: +List<Nat>, +a: All(~Good, t), +g: M.Yes(Good(h)), +b: All(~Good, acc)) ->
    All(~Good, M.swap.go(t, h, acc)):
  match t:
    case Nil{}:
      (g, all_reverse(~Good, acc, Nil{}, b, Unit{}))
    case Con{+x, +r}:
      all_swap_go(~Good, r, x, Con{h, acc}, M.snd(M.Yes(Good(x)), All(~Good, r), a), M.fst(M.Yes(Good(x)), All(~Good, r), a), (g, b))

def all_swap(~Good: Nat -> Bool, xs: +List<Nat>, +a: All(~Good, xs)) -> All(~Good, M.swap(xs)):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+h, +t}:
      all_swap_go(~Good, t, h, Nil{}, M.snd(M.Yes(Good(h)), All(~Good, t), a), M.fst(M.Yes(Good(h)), All(~Good, t), a), Unit{})

# ---- The update loop ----

# The plant and the tick.
type Hall is Data:
  Hall{parts: +List<B.Part>, t: B.Tick}

def parts_of(x: Hall) -> +List<B.Part>:
  match x:
    case Hall{parts, t}:
      parts

def tick_of(x: Hall) -> B.Tick:
  match x:
    case Hall{parts, t}:
      t

def naps(cells: +List<B.Cell>) -> Nat:
  match cells:
    case Nil{}:
      0n
    case Con{c, r}:
      Nat.add(M.ones(B.cell_asleep(c)), naps(r))

# What a visit makes smaller, though it may put a belt to sleep or wake one.
def size(w: B.Work) -> Nat:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      Nat.add(naps(cells), Nat.mul(2n, M.len(todo)))

# Anything left to visit?
def more(w: B.Work) -> Bool:
  match w:
    case B.Work{cells, done, Nil{}, sold, wrong, lost}:
      False{}
    case B.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
      True{}

# w after its first visit.
def next(+parts: +List<B.Part>, +t: B.Tick, w: B.Work) -> B.Work:
  match w:
    case B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      B.Work{cells, done, Nil{}, sold, wrong, lost}
    case B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})

def run_next(+f: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work, +m: {more(w) == True{} : Bool}) -> {B.run(1n+f, parts, t, w) == B.run(f, parts, t, next(parts, t, w)) : B.Work}:
  match w:
    case B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      Empty.absurd({B.run(1n+f, parts, t, B.Work{cells, done, Nil{}, sold, wrong, lost}) == B.run(f, parts, t, B.Work{cells, done, Nil{}, sold, wrong, lost}) : B.Work}, A.false_true(m))
    case B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      {==}

def run_stops(+f: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work, +m: {more(w) == False{} : Bool}) -> {B.run(1n+f, parts, t, w) == w : B.Work}:
  match w:
    case B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      {==}
    case B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      Empty.absurd({B.run(1n+f, parts, t, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}) == B.Work{cells, done, Con{i, rest}, sold, wrong, lost} : B.Work}, A.true_false(m))

def run_dry(+parts: +List<B.Part>, +t: B.Tick, w: B.Work, +m: {more(w) == False{} : Bool}) -> {B.run(0n, parts, t, w) == w : B.Work}:
  match w:
    case B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      {==}
    case B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      Empty.absurd({B.run(0n, parts, t, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}) == B.Work{cells, done, Con{i, rest}, sold, wrong, lost} : B.Work}, A.true_false(m))

# One round: over, or a visit and the rest.
def run_step(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~R: E -> B.Work -> Data, ~at: E -> Hall,
  ~turn: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, 1n+n, w) -> @+m:{more(w) == True{} : Bool} -> P(e, n, next(parts_of(at(e)), tick_of(at(e)), w)),
  ~over: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> @+m:{more(w) == False{} : Bool} -> R(e, w),
  b: Bool, +f: Nat, +e: E, +w: B.Work, +h: P(e, 1n+f, w), +m: {more(w) == b : Bool},
  then: @+h:P(e, f, next(parts_of(at(e)), tick_of(at(e)), w)) -> R(e, B.run(f, parts_of(at(e)), tick_of(at(e)), next(parts_of(at(e)), tick_of(at(e)), w)))) ->
    R(e, B.run(1n+f, parts_of(at(e)), tick_of(at(e)), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(1n+f, parts_of(at(e)), tick_of(at(e)), w), w, run_stops(f, parts_of(at(e)), tick_of(at(e)), w, m)) : R(e, _)
      over(e, 1n+f, w, h, m)
    case True{}:
      %Equal.sym(B.Work, B.run(1n+f, parts_of(at(e)), tick_of(at(e)), w), B.run(f, parts_of(at(e)), tick_of(at(e)), next(parts_of(at(e)), tick_of(at(e)), w)),
        run_next(f, parts_of(at(e)), tick_of(at(e)), w, m)) : R(e, _)
      then(turn(e, f, w, h, m))

def run_end(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~R: E -> B.Work -> Data, ~at: E -> Hall,
  ~over: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> @+m:{more(w) == False{} : Bool} -> R(e, w),
  ~short: @+e:E -> @+w:B.Work -> @+h:P(e, 0n, w) -> @+m:{more(w) == True{} : Bool} -> @+v:B.Work -> R(e, v),
  b: Bool, +e: E, +w: B.Work, +h: P(e, 0n, w), +m: {more(w) == b : Bool}) -> R(e, B.run(0n, parts_of(at(e)), tick_of(at(e)), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(0n, parts_of(at(e)), tick_of(at(e)), w), w, run_dry(parts_of(at(e)), tick_of(at(e)), w, m)) : R(e, _)
      over(e, 0n, w, h, m)
    case True{}:
      short(e, w, h, m, B.run(0n, parts_of(at(e)), tick_of(at(e)), w))

# P(e, n, w): what holds before every visit, with at most n visits left. R: what
# is wanted of the work when the list is empty. short: n = 0 and a list that is
# not empty can't both be.
law run_is:
  for ~E: Data
  for ~P: E -> Nat -> B.Work -> Data
  for ~R: E -> B.Work -> Data
  for ~at: E -> Hall
  for ~turn: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, 1n+n, w) -> @+m:{more(w) == True{} : Bool} -> P(e, n, next(parts_of(at(e)), tick_of(at(e)), w))
  for ~over: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> @+m:{more(w) == False{} : Bool} -> R(e, w)
  for ~short: @+e:E -> @+w:B.Work -> @+h:P(e, 0n, w) -> @+m:{more(w) == True{} : Bool} -> @+v:B.Work -> R(e, v)
  for fuel: Nat
  for +e: E
  for +w: B.Work
  for +h: P(e, fuel, w)
  R(e, B.run(fuel, parts_of(at(e)), tick_of(at(e)), w))

def run_is(E, P, R, at, turn, over, short, fuel, e, w, h):
  match fuel:
    case 0n:
      run_end(~E, ~P, ~R, ~at, ~over, ~short, more(w), e, w, h, {==})
    case 1n++f:
      run_step(~E, ~P, ~R, ~at, ~turn, ~over, more(w), f, e, w, h, {==},
        +h1 => run_is(~E, ~P, ~R, ~at, ~turn, ~over, ~short, f, e, next(parts_of(at(e)), tick_of(at(e)), w), h1))
