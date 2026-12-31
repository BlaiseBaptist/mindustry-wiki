import Base
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorKind.bend as K
import ./FloorRoom.bend as R
import ./FloorStill.bend as F
import ./FloorSums.bend as U
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Nothing a print delivers comes from nowhere. Every item of the goal inside a
# print counts as many ticks as a craft takes, every machine's progress counts
# too, and what was delivered counts on. A tick adds to this sum at most what
# the machines that may work add to their progress.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- What things count ----

def goal(k: FF.Orb) -> Nat:
  match k:
    case FF.Orb{g, count, ticks, whole}:
      g

def count(k: FF.Orb) -> Nat:
  match k:
    case FF.Orb{g, c, ticks, whole}:
      c

def ticks(k: FF.Orb) -> Nat:
  match k:
    case FF.Orb{g, c, t, whole}:
      t

def pay(yes: Bool, n: Nat) -> Nat:
  match yes:
    case True{}:
      n
    case False{}:
      0n

# An item.
def wt(+k: FF.Orb, item: Nat) -> Nat:
  pay(Nat.is_eq(item, goal(k)), ticks(k))

def wts(+k: FF.Orb, item: Maybe<&2, Nat>) -> Nat:
  match item:
    case None{}:
      0n
    case Some{i}:
      wt(k, i)

def in_load(+k: FF.Orb, l: G.Load) -> Nat:
  match l:
    case G.Empty{}:
      0n
    case G.One{a, p}:
      wt(k, a)
    case G.Two{a, p, b, q}:
      Nat.add(wt(k, a), wt(k, b))
    case G.Three{a, p, b, q, c, r}:
      Nat.add(wt(k, a), Nat.add(wt(k, b), wt(k, c)))

def in_queue(+k: FF.Orb, q: +List<G.Parcel>) -> Nat:
  match q:
    case Nil{}:
      0n
    case Con{G.Parcel{item, age}, r}:
      Nat.add(wt(k, item), in_queue(k, r))

def in_store(+k: FF.Orb, held: +List<Nat>) -> Nat:
  Nat.mul(G.nth0(held, goal(k)), ticks(k))

def pick(yes: Bool, a: Nat, b: Nat) -> Nat:
  match yes:
    case True{}:
      a
    case False{}:
      b

# How many of the n numbers from 0 on come before p, at most n.
def place(n: Nat, +p: U32) -> Nat:
  match n:
    case 0n:
      0n
    case 1n++m:
      pick(U32.is_eq(p, U32.from_nat(m)), m, place(m, p))

def made(+k: FF.Orb, +p: U32) -> Nat:
  Nat.mul(count(k), place(ticks(k), p))

def in_stack(+k: FF.Orb, last: Maybe<&2, Nat>, +n: Nat) -> Nat:
  match last:
    case None{}:
      0n
    case Some{i}:
      Nat.mul(n, wt(k, i))

def mass(+k: FF.Orb, c: G.Cell) -> Nat:
  match c:
    case G.Belt{load, low, nap}:
      in_load(k, load)
    case G.Craft{m, held, p, turn}:
      Nat.add(in_store(k, held), made(k, p))
    case G.Held{item, from, gate, age, turns}:
      wts(k, item)
    case G.Lanes{sn, e, n, w, s}:
      Nat.add(Nat.add(in_queue(k, e), in_queue(k, n)), Nat.add(in_queue(k, w), in_queue(k, s)))
    case G.Stock{held, take, turn, buffer, ct, had}:
      Nat.add(in_store(k, held), in_queue(k, buffer))
    case G.Tray{last, n, full, cool, warm, turn}:
      in_stack(k, last, n)
    case o:
      0n

# All cells but the one at x.
def total(+k: FF.Orb, cs: +List<G.Cell>, x: Maybe<&2, Nat>) -> Nat:
  match cs x:
    case Nil{} x:
      0n
    case Con{c, r} None{}:
      Nat.add(mass(k, c), total(k, r, None{}))
    case Con{c, r} Some{0n}:
      total(k, r, None{})
    case Con{c, r} Some{1n+p}:
      Nat.add(mass(k, c), total(k, r, Some{p}))

# ps: the parts, ms: the marks of FloorWork. A place that may work counts one
# for every time it is still to be visited.
type Crew is Data:
  Crew{ps: +List<G.Part>, ms: +List<W.Mark>}

# A place without a mark counts too.
def nth_mark(ms: +List<W.Mark>, i: Nat) -> Nat:
  match ms i:
    case Nil{} i:
      1n
    case Con{a, r} 0n:
      W.one(a)
    case Con{a, r} 1n+p:
      nth_mark(r, p)

def is_track(p: Maybe<&2, G.Part>) -> Bool:
  match p:
    case Some{G.Track{speed, armored, rot, front, aligned}}:
      True{}
    case o:
      False{}

def worth(rail: Bool, n: Nat) -> Nat:
  match rail:
    case True{}:
      0n
    case False{}:
      n

def turn_of(u: Crew, +i: Nat) -> Nat:
  match u:
    case Crew{ps, ms}:
      worth(is_track(List.get(&2, G.Part, ps, i)), nth_mark(ms, i))

def turns(+u: Crew, js: +List<Nat>) -> Nat:
  match js:
    case Nil{}:
      0n
    case Con{+i, r}:
      Nat.add(turn_of(u, i), turns(u, r))

def parts_of(u: Crew) -> +List<G.Part>:
  match u:
    case Crew{ps, ms}:
      ps

def sold_of(w: G.Work) -> Nat:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      sold

def todo_of(w: G.Work) -> +List<Nat>:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      todo

def done_of(w: G.Work) -> +List<Nat>:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      done

# The sum, but for the cell at x.
def sum(+k: FF.Orb, +u: Crew, +w: G.Work, +x: Maybe<&2, Nat>) -> Nat:
  Nat.add(Nat.mul(sold_of(w), ticks(k)), Nat.add(total(k, G.cells_of(w), x), Nat.mul(count(k), turns(u, todo_of(w)))))

def order(+u: Crew, +w: G.Work) -> Nat:
  Nat.add(turns(u, done_of(w)), turns(u, todo_of(w)))

# From w to v at most a is added, and no visit.
def step(+k: FF.Orb, +u: Crew, +x: Maybe<&2, Nat>, +v: G.Work, +w: G.Work, +a: Nat) -> Bool:
  Bool.and(Nat.is_le(sum(k, u, v, x), Nat.add(sum(k, u, w, x), a)), Nat.is_le(order(u, v), order(u, w)))

# w and a more stay within b, and its visits within n.
type Box is Data:
  Box{k: FF.Orb, u: Crew, x: Maybe<&2, Nat>, b: Nat, n: Nat}

def Fits(o: Box, +w: G.Work, +a: Nat) -> Data:
  match o:
    case Box{+k, +u, +x, +b, +n}:
      Yes(Bool.and(Nat.is_le(Nat.add(sum(k, u, w, x), a), b), Nat.is_le(order(u, w), n)))

def orb(o: Box) -> FF.Orb:
  match o:
    case Box{k, u, x, b, n}:
      k

def crew(o: Box) -> Crew:
  match o:
    case Box{k, u, x, b, n}:
      u

def left_out(o: Box) -> Maybe<&2, Nat>:
  match o:
    case Box{k, u, x, b, n}:
      x

def shift(o: Box, +w: G.Work, +a: Nat, +c: Nat, y: Fits(o, w, a), +l: Le(c, a)) -> Fits(o, w, c):
  match o:
    case Box{+k, +u, +x, +b, +n}:
      +y1 = {y : Yes(Bool.and(Nat.is_le(Nat.add(sum(k, u, w, x), a), b), Nat.is_le(order(u, w), n)))}
      +s = {sum(k, u, w, x) : Nat}
      R.and_i(Nat.is_le(Nat.add(s, c), b), Nat.is_le(order(u, w), n),
        A.le_trans(Nat.add(s, c), Nat.add(s, a), b, A.add_le_add_l(s, c, a, l), R.and_l(Nat.is_le(Nat.add(s, a), b), Nat.is_le(order(u, w), n), y1)),
        R.and_r(Nat.is_le(Nat.add(s, a), b), Nat.is_le(order(u, w), n), y1))

def on(o: Box, +w: G.Work, +v: G.Work, +a: Nat, +c: Nat, y: Fits(o, w, Nat.add(a, c)), z: Yes(step(orb(o), crew(o), left_out(o), v, w, a))) -> Fits(o, v, c):
  match o:
    case Box{+k, +u, +x, +b, +n}:
      +y1 = {y : Yes(Bool.and(Nat.is_le(Nat.add(sum(k, u, w, x), Nat.add(a, c)), b), Nat.is_le(order(u, w), n)))}
      +z1 = {z : Yes(step(k, u, x, v, w, a))}
      +s = {sum(k, u, w, x) : Nat}
      +t = {sum(k, u, v, x) : Nat}
      +xs = {[s, a, c, t] : +List<Nat>}
      R.and_i(Nat.is_le(Nat.add(t, c), b), Nat.is_le(order(u, v), n),
        A.le_trans(Nat.add(t, c), Nat.add(s, Nat.add(a, c)), b,
          U.by(xs, U.P{U.V{3n}, U.V{2n}}, U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, U.V{3n}, U.P{U.V{0n}, U.V{1n}}, {==}, R.and_l(Nat.is_le(t, Nat.add(s, a)), Nat.is_le(order(u, v), order(u, w)), z1)),
          R.and_l(Nat.is_le(Nat.add(s, Nat.add(a, c)), b), Nat.is_le(order(u, w), n), y1)),
        A.le_trans(order(u, v), order(u, w), n, R.and_r(Nat.is_le(t, Nat.add(s, a)), Nat.is_le(order(u, v), order(u, w)), z1), R.and_r(Nat.is_le(Nat.add(s, Nat.add(a, c)), b), Nat.is_le(order(u, w), n), y1)))

# ---- Setting a cell ----

# c holds at most a more than what stood there.
def adds(+k: FF.Orb, old: Maybe<&2, G.Cell>, +c: G.Cell, +a: Nat) -> Bool:
  match old:
    case None{}:
      True{}
    case Some{d}:
      Nat.is_le(mass(k, c), Nat.add(mass(k, d), a))

def all_add(+k: FF.Orb, +old: Maybe<&2, G.Cell>, got: Maybe<&2, G.Cell>, +a: Nat) -> Bool:
  match got:
    case None{}:
      True{}
    case Some{+c}:
      adds(k, old, c, a)

# c holds at least a less than what stood there.
def loses(+k: FF.Orb, old: Maybe<&2, G.Cell>, +c: G.Cell, +a: Nat) -> Bool:
  match old:
    case None{}:
      False{}
    case Some{d}:
      Nat.is_le(Nat.add(mass(k, c), a), mass(k, d))

def set_adds(+k: FF.Orb, cs: +List<G.Cell>, j: Nat, x: Maybe<&2, Nat>, +c: G.Cell, +a: Nat, +y: Yes(adds(k, List.get(&2, G.Cell, cs, j), c, a))) ->
    Le(total(k, List.set(&2, G.Cell, cs, j, c), x), Nat.add(total(k, cs, x), a)):
  match cs j x:
    case Nil{} j x:
      A.zero_le(a)
    case Con{+d, +r} 0n None{}:
      U.by([mass(k, d), mass(k, c), total(k, r, None{}), a], U.P{U.V{1n}, U.V{2n}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.V{3n}}, U.V{1n}, U.P{U.V{0n}, U.V{3n}}, {==}, y)
    case Con{+d, +r} 0n Some{0n}:
      A.le_add_r(total(k, r, None{}), a)
    case Con{+d, +r} 0n Some{1n++q}:
      U.by([mass(k, d), mass(k, c), total(k, r, Some{q}), a], U.P{U.V{1n}, U.V{2n}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.V{3n}}, U.V{1n}, U.P{U.V{0n}, U.V{3n}}, {==}, y)
    case Con{+d, +r} 1n++p None{}:
      +t = {total(k, List.set(&2, G.Cell, r, p, c), None{}) : Nat}
      U.by([mass(k, d), t, total(k, r, None{}), a], U.P{U.V{0n}, U.V{1n}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.V{3n}}, U.V{1n}, U.P{U.V{2n}, U.V{3n}}, {==}, set_adds(k, r, p, None{}, c, a, y))
    case Con{+d, +r} 1n+p Some{0n}:
      set_adds(k, r, p, None{}, c, a, y)
    case Con{+d, +r} 1n++p Some{1n++q}:
      +t = {total(k, List.set(&2, G.Cell, r, p, c), Some{q}) : Nat}
      U.by([mass(k, d), t, total(k, r, Some{q}), a], U.P{U.V{0n}, U.V{1n}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.V{3n}}, U.V{1n}, U.P{U.V{2n}, U.V{3n}}, {==}, set_adds(k, r, p, Some{q}, c, a, y))

def set_loses(+k: FF.Orb, cs: +List<G.Cell>, j: Nat, x: Maybe<&2, Nat>, +c: G.Cell, +a: Nat, +y: Yes(loses(k, List.get(&2, G.Cell, cs, j), c, a)), +o: Yes(F.off(j, x))) ->
    Le(Nat.add(total(k, List.set(&2, G.Cell, cs, j, c), x), a), total(k, cs, x)):
  match cs j x:
    case Nil{} j x:
      Empty.absurd(Le(Nat.add(0n, a), 0n), M.clash(y))
    case Con{+d, +r} 0n None{}:
      U.by([mass(k, d), mass(k, c), total(k, r, None{}), a], U.P{U.P{U.V{1n}, U.V{2n}}, U.V{3n}}, U.P{U.V{0n}, U.V{2n}}, U.P{U.V{1n}, U.V{3n}}, U.V{0n}, {==}, y)
    case Con{+d, +r} 0n Some{0n}:
      Empty.absurd(Le(Nat.add(total(k, r, None{}), a), total(k, r, None{})), M.clash(o))
    case Con{+d, +r} 0n Some{1n++q}:
      U.by([mass(k, d), mass(k, c), total(k, r, Some{q}), a], U.P{U.P{U.V{1n}, U.V{2n}}, U.V{3n}}, U.P{U.V{0n}, U.V{2n}}, U.P{U.V{1n}, U.V{3n}}, U.V{0n}, {==}, y)
    case Con{+d, +r} 1n++p None{}:
      +t = {total(k, List.set(&2, G.Cell, r, p, c), None{}) : Nat}
      U.by([mass(k, d), t, total(k, r, None{}), a], U.P{U.P{U.V{0n}, U.V{1n}}, U.V{3n}}, U.P{U.V{0n}, U.V{2n}}, U.P{U.V{1n}, U.V{3n}}, U.V{2n}, {==}, set_loses(k, r, p, None{}, c, a, y, {==}))
    case Con{+d, +r} 1n+p Some{0n}:
      set_loses(k, r, p, None{}, c, a, y, {==})
    case Con{+d, +r} 1n++p Some{1n++q}:
      +t = {total(k, List.set(&2, G.Cell, r, p, c), Some{q}) : Nat}
      U.by([mass(k, d), t, total(k, r, Some{q}), a], U.P{U.P{U.V{0n}, U.V{1n}}, U.V{3n}}, U.P{U.V{0n}, U.V{2n}}, U.P{U.V{1n}, U.V{3n}}, U.V{2n}, {==}, set_loses(k, r, p, Some{q}, c, a, y, o))

def some_mass(+k: FF.Orb, c: Maybe<&2, G.Cell>) -> Nat:
  match c:
    case None{}:
      0n
    case Some{d}:
      mass(k, d)

def take_out(+k: FF.Orb, cs: +List<G.Cell>, i: Nat, +c: G.Cell, e: {List.get(&2, G.Cell, cs, i) == Some{c} : Maybe<&2, G.Cell>}) -> Le(Nat.add(total(k, cs, Some{i}), mass(k, c)), total(k, cs, None{})):
  match cs i:
    case Nil{} i:
      Empty.absurd(Le(mass(k, c), 0n), M.clash(Equal.cong(Maybe<&2, G.Cell>, Bool, z => G.taken(z), None{}, Some{c}, e)))
    case Con{+d, +r} 0n:
      %Equal.cong(Maybe<&2, G.Cell>, Nat, z => some_mass(k, z), Some{d}, Some{c}, e) : Le(Nat.add(total(k, r, None{}), _), Nat.add(mass(k, d), total(k, r, None{})))
      U.plain([mass(k, d), total(k, r, None{})], U.P{U.V{1n}, U.V{0n}}, U.P{U.V{0n}, U.V{1n}}, {==})
    case Con{+d, +r} 1n++p:
      U.by([mass(k, d), mass(k, c), total(k, r, Some{p}), total(k, r, None{})], U.P{U.P{U.V{0n}, U.V{2n}}, U.V{1n}}, U.P{U.V{0n}, U.V{3n}}, U.P{U.V{2n}, U.V{1n}}, U.V{3n}, {==}, take_out(k, r, p, c, e))

def put_back(+k: FF.Orb, cs: +List<G.Cell>, i: Nat, +c: G.Cell) -> Le(total(k, List.set(&2, G.Cell, cs, i, c), None{}), Nat.add(total(k, cs, Some{i}), mass(k, c))):
  match cs i:
    case Nil{} i:
      A.zero_le(mass(k, c))
    case Con{+d, +r} 0n:
      U.plain([mass(k, c), total(k, r, None{})], U.P{U.V{0n}, U.V{1n}}, U.P{U.V{1n}, U.V{0n}}, {==})
    case Con{+d, +r} 1n++p:
      U.by([mass(k, d), mass(k, c), total(k, r, Some{p}), total(k, List.set(&2, G.Cell, r, p, c), None{})], U.P{U.V{0n}, U.V{3n}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.V{1n}}, U.V{3n}, U.P{U.V{2n}, U.V{1n}}, {==}, put_back(k, r, p, c))

# ---- The visits still to come ----

def turns_app(+u: Crew, js: +List<Nat>, +j: Nat) -> {turns(u, List.append(&2, Nat, js, [j])) == Nat.add(turns(u, js), turn_of(u, j)) : Nat}:
  match js:
    case Nil{}:
      A.add_zero(turn_of(u, j))
    case Con{+i, +r}:
      Equal.trans(Nat, Nat.add(turn_of(u, i), turns(u, List.append(&2, Nat, r, [j]))), Nat.add(turn_of(u, i), Nat.add(turns(u, r), turn_of(u, j))), Nat.add(Nat.add(turn_of(u, i), turns(u, r)), turn_of(u, j)),
        Equal.cong(Nat, Nat, z => Nat.add(turn_of(u, i), z), turns(u, List.append(&2, Nat, r, [j])), Nat.add(turns(u, r), turn_of(u, j)), turns_app(u, r, j)),
        Equal.sym(Nat, Nat.add(Nat.add(turn_of(u, i), turns(u, r)), turn_of(u, j)), Nat.add(turn_of(u, i), Nat.add(turns(u, r), turn_of(u, j))), A.add_assoc(turn_of(u, i), turns(u, r), turn_of(u, j))))

# A part that wakes when it is handed something is a belt.
def hush(part: Maybe<&2, G.Part>, got: Maybe<&2, G.Cell>, woke: Bool) -> Bool:
  match got woke:
    case None{} woke:
      True{}
    case Some{c} False{}:
      True{}
    case Some{c} True{}:
      is_track(part)

def no_turn(p: Maybe<&2, G.Part>, +n: Nat, y: Yes(is_track(p))) -> {worth(is_track(p), n) == 0n : Nat}:
  match p:
    case Some{G.Track{speed, armored, rot, front, aligned}}:
      {==}
    case None{}:
      Empty.absurd({n == 0n : Nat}, M.clash(y))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      Empty.absurd({n == 0n : Nat}, M.clash(y))
    case Some{G.Hub{+nr}}:
      Empty.absurd({n == 0n : Nat}, M.clash(y))
    case Some{G.Cross{+nr}}:
      Empty.absurd({n == 0n : Nat}, M.clash(y))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      Empty.absurd({n == 0n : Nat}, M.clash(y))
    case Some{G.Gate{+kd, +it, +nr}}:
      Empty.absurd({n == 0n : Nat}, M.clash(y))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      Empty.absurd({n == 0n : Nat}, M.clash(y))
    case Some{G.Stack{+dk, +fr, +nr}}:
      Empty.absurd({n == 0n : Nat}, M.clash(y))
    case Some{G.Sink{+gl}}:
      Empty.absurd({n == 0n : Nat}, M.clash(y))
    case Some{G.Fixed{}}:
      Empty.absurd({n == 0n : Nat}, M.clash(y))

def track_free(u: Crew, +j: Nat, y: Yes(is_track(List.get(&2, G.Part, parts_of(u), j)))) -> {turn_of(u, j) == 0n : Nat}:
  match u:
    case Crew{+ps, +ms}:
      no_turn(List.get(&2, G.Part, ps, j), nth_mark(ms, j), y)

def woken(+u: Crew, woke: Bool, +j: Nat, +js: +List<Nat>, +c: G.Cell, h: Yes(hush(List.get(&2, G.Part, parts_of(u), j), Some{c}, woke))) -> {turns(u, M.wake(woke, j, js)) == turns(u, js) : Nat}:
  match woke:
    case False{}:
      {==}
    case True{}:
      Equal.trans(Nat, turns(u, List.append(&2, Nat, js, [j])), Nat.add(turns(u, js), turn_of(u, j)), turns(u, js), turns_app(u, js, j),
        Equal.trans(Nat, Nat.add(turns(u, js), turn_of(u, j)), Nat.add(turns(u, js), 0n), turns(u, js),
          Equal.cong(Nat, Nat, z => Nat.add(turns(u, js), z), turn_of(u, j), 0n, track_free(u, j, h)), A.add_zero(turns(u, js))))

# ---- Steps of the work ----

def small(+k: FF.Orb, +u: Crew, +x: Maybe<&2, Nat>, +w: G.Work, +a: Nat) -> Yes(step(k, u, x, w, w, a)):
  R.and_i(Nat.is_le(sum(k, u, w, x), Nat.add(sum(k, u, w, x), a)), Nat.is_le(order(u, w), order(u, w)), A.le_add_r(sum(k, u, w, x), a), A.le_refl(order(u, w)))

def lost(+k: FF.Orb, +u: Crew, +x: Maybe<&2, Nat>, w: G.Work, +a: Nat) -> Yes(step(k, u, x, G.lose(w), w, a)):
  match w:
    case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      small(k, u, x, G.Work{cells, done, todo, sold, wrong, lost}, a)

def put_step(+k: FF.Orb, +u: Crew, +x: Maybe<&2, Nat>, +j: Nat, +c: G.Cell, +woke: Bool, w: G.Work, +a: Nat, +y: Yes(adds(k, List.get(&2, G.Cell, G.cells_of(w), j), c, a)), h: Yes(hush(List.get(&2, G.Part, parts_of(u), j), Some{c}, woke))) ->
    Yes(step(k, u, x, G.put(j, c, woke, w), w, a)):
  match w:
    case G.Work{+cells, +done, +todo, +sold, wrong, lost}:
      +s = {Nat.mul(sold, ticks(k)) : Nat}
      +q = {turns(u, todo) : Nat}
      %Equal.sym(Nat, turns(u, M.wake(woke, j, todo)), q, woken(u, woke, j, todo, c, h)) :
        Yes(Bool.and(Nat.is_le(Nat.add(s, Nat.add(total(k, List.set(&2, G.Cell, cells, j, c), x), Nat.mul(count(k), _))), Nat.add(Nat.add(s, Nat.add(total(k, cells, x), Nat.mul(count(k), q))), a)),
          Nat.is_le(Nat.add(turns(u, done), _), Nat.add(turns(u, done), q))))
      R.and_i(Nat.is_le(Nat.add(s, Nat.add(total(k, List.set(&2, G.Cell, cells, j, c), x), Nat.mul(count(k), q))), Nat.add(Nat.add(s, Nat.add(total(k, cells, x), Nat.mul(count(k), q))), a)),
        Nat.is_le(Nat.add(turns(u, done), q), Nat.add(turns(u, done), q)),
        U.by([s, total(k, List.set(&2, G.Cell, cells, j, c), x), Nat.mul(count(k), q), total(k, cells, x), a],
          U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, U.P{U.P{U.V{0n}, U.P{U.V{3n}, U.V{2n}}}, U.V{4n}}, U.V{1n}, U.P{U.V{3n}, U.V{4n}}, {==}, set_adds(k, cells, j, x, c, a, y)),
        A.le_refl(Nat.add(turns(u, done), q)))

# me: a place, whose part and cell are part and cell.
def stored_step(+k: FF.Orb, +u: Crew, +x: Maybe<&2, Nat>, got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work, +a: Nat, +y: Yes(all_add(k, G.cell_at(G.cells_of(w), me), got, a)), +h: Yes(hush(G.part_at(parts_of(u), me), got, woke))) ->
    Yes(step(k, u, x, G.stored(got, woke, me, w), w, a)):
  match got me:
    case None{} me:
      lost(k, u, x, w, a)
    case Some{c} None{}:
      lost(k, u, x, w, a)
    case Some{+c} Some{+i}:
      put_step(k, u, x, i, c, woke, w, a, y, h)

def ship_go(+k: FF.Orb, +u: Crew, +x: Maybe<&2, Nat>, yes: Bool, w: G.Work) -> Yes(step(k, u, x, G.ship(yes, w), w, pay(yes, ticks(k)))):
  match yes w:
    case True{} G.Work{+cells, +done, +todo, +sold, wrong, lost}:
      +s = {Nat.mul(sold, ticks(k)) : Nat}
      +r = {Nat.add(total(k, cells, x), Nat.mul(count(k), turns(u, todo))) : Nat}
      +o = {Nat.add(turns(u, done), turns(u, todo)) : Nat}
      R.and_i(Nat.is_le(Nat.add(Nat.add(ticks(k), s), r), Nat.add(Nat.add(s, r), ticks(k))), Nat.is_le(o, o),
        U.plain([ticks(k), s, r], U.P{U.P{U.V{0n}, U.V{1n}}, U.V{2n}}, U.P{U.P{U.V{1n}, U.V{2n}}, U.V{0n}}, {==}), A.le_refl(o))
    case False{} G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      small(k, u, x, G.Work{cells, done, todo, sold, wrong, lost}, 0n)

def ship_step(+k: FF.Orb, +u: Crew, +x: Maybe<&2, Nat>, +item: Nat, +want: Nat, +w: G.Work, +e: Yes(Nat.is_eq(want, goal(k)))) -> Yes(step(k, u, x, G.ship(Nat.is_eq(item, want), w), w, wt(k, item))):
  %Equal.sym(Nat, want, goal(k), A.eq_of_is_eq(want, goal(k), e)) : Yes(step(k, u, x, G.ship(Nat.is_eq(item, _), w), w, wt(k, item)))
  ship_go(k, u, x, Nat.is_eq(item, goal(k)), w)

