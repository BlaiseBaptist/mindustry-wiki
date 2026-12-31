import Base
import ./Arith.bend as A
import ./AutoLand.bend as La
import ./AutoList.bend as Ls
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./Timing.bend as T

# A block of the print gets a new cell in the middle of an update, and wakes if
# it slept. Gates that flip on the way change nothing.

def shift(woke: Bool) -> Ls.Shift:
  match woke:
    case True{}:
      Ls.Wake{}
    case False{}:
      Ls.Keep{}

def wakes(woke: Bool, +j: Nat, v: Maybe<&2, Nat>, +todo: +List<Nat>) -> {Pu.before(v, M.wake(woke, j, todo)) == Ls.todo1(shift(woke), j, Pu.before(v, todo)) : +List<Nat>}:
  match woke v:
    case True{} None{}:
      {==}
    case True{} Some{+i}:
      {==}
    case False{} None{}:
      {==}
    case False{} Some{+i}:
      {==}

def keeps0(woke: Bool, +j: Nat, +todo: +List<Nat>) -> {todo == Ls.todo0(shift(woke), j, todo) : +List<Nat>}:
  match woke:
    case True{}:
      {==}
    case False{}:
      {==}

def keeps1(woke: Bool, +j: Nat, +done: +List<Nat>) -> {done == Ls.done1(shift(woke), j, done) : +List<Nat>}:
  match woke:
    case True{}:
      {==}
    case False{}:
      {==}

def or_no(a: Bool) -> {(a || False{}) == a : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def no_both(a: Bool, h: M.No(a && True{})) -> M.No(a):
  match a:
    case True{}:
      Empty.absurd(M.No(True{}), A.true_false(h))
    case False{}:
      {==}

def none_else(a: Bool) -> {(a && False{}) == False{} : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

# Its place in the lists, as far as fresh and asleep say it.
def Place(+k: Nat, +fresh: Bool, +naps: Bool, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both({L.count(todo, k) == M.ones(fresh) : Nat}, M.Both({L.count(done, k) == M.ones(Bool.not(fresh) && Bool.not(naps)) : Nat}, M.No(fresh && naps)))

def place_of(+k: Nat, +x: Sp.Spot, +c: B.Cell, +todo: +List<Nat>, +done: +List<Nat>, +l: M.Yes(Sp.live(x)), h: Sp.Queue(k, x, c, todo, done)) -> Place(k, Sp.fresh_of(x), B.cell_asleep(c), todo, done):
  (a, r) = h
  (b, d) = r
  (a, ((%l : {L.count(done, k) == M.ones(_ && (Bool.not(Sp.fresh_of(x)) && Bool.not(B.cell_asleep(c)))) : Nat}
    b), d))

def queue_of(+k: Nat, +x: Sp.Spot, +c: B.Cell, +todo: +List<Nat>, +done: +List<Nat>, +l: M.Yes(Sp.live(x)), h: Place(k, Sp.fresh_of(x), B.cell_asleep(c), todo, done)) -> Sp.Queue(k, x, c, todo, done):
  (a, r) = h
  (b, d) = r
  (a, ((%Equal.sym(Bool, Sp.live(x), True{}, l) : {L.count(done, k) == M.ones(_ && (Bool.not(Sp.fresh_of(x)) && Bool.not(B.cell_asleep(c)))) : Nat}
    b), d))

def same(k: Nat) -> M.Yes(Nat.is_eq(k, k)):
  match k:
    case 0n:
      {==}
    case 1n+j:
      same(j)

def place_wake(naps: Bool, +k: Nat, +fresh: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Place(k, fresh, naps, todo, done)) -> Place(k, fresh || naps, False{}, Ls.todo1(shift(naps), k, todo), Ls.done1(shift(naps), k, done)):
  match naps:
    case False{}:
      %Equal.sym(Bool, fresh || False{}, fresh, or_no(fresh)) : Place(k, _, False{}, todo, done)
      h
    case True{}:
      (+a, r) = h
      (+b, d) = r
      +f = {no_both(fresh, d) : M.No(fresh)}
      %Equal.sym(Bool, fresh, False{}, f) : Place(k, _ || True{}, False{}, M.wake(True{}, k, todo), done)
      (Equal.trans(Nat, L.count(M.wake(True{}, k, todo), k), Nat.add(L.count(todo, k), Or.one(k, k)), 1n, Or.count_wake(todo, k, k),
          (%Equal.sym(Nat, L.count(todo, k), M.ones(fresh), a) : {Nat.add(_, Or.one(k, k)) == 1n : Nat}
            %Equal.sym(Bool, fresh, False{}, f) : {Nat.add(M.ones(_), Or.one(k, k)) == 1n : Nat}
            %Equal.sym(Bool, Nat.is_eq(k, k), True{}, same(k)) : {Nat.add(0n, M.ones(_)) == 1n : Nat}
            {==})),
        (Equal.trans(Nat, L.count(done, k), M.ones(Bool.not(fresh) && False{}), 0n, b, Equal.cong(Bool, Nat, z => M.ones(z), Bool.not(fresh) && False{}, False{}, none_else(Bool.not(fresh)))), {==}))

def todo_of(w: B.Work) -> +List<Nat>:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      todo

def done_of(w: B.Work) -> +List<Nat>:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      done

# d is awake, y is x with the item: still to be updated if x was or slept.
law stand_put:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for w: B.Work
  for +j: Nat
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +x: Sp.Spot
  for +y: Sp.Spot
  for +d: B.Cell
  for +get: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}
  for +go: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>}
  for +pl: M.Yes(Mo.plain(Some{p}))
  for +same: {Pl.kind(x) == Pl.kind(y) : Sp.Spot}
  for +lx: M.Yes(Sp.live(x))
  for +ly: M.Yes(Sp.live(y))
  for +aw: {B.cell_asleep(d) == False{} : Bool}
  for +fr: {Sp.fresh_of(y) == (Sp.fresh_of(x) || B.cell_asleep(c)) : Bool}
  for +fit: Sp.Fit(S.h_r(e), p, y, d, c0)
  for +queue: Sp.Queue(j, x, c, Pu.before(v, todo_of(w)), done_of(w))
  for +all: Pu.Stand(e, v, xs, w)
  Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, y), B.put(j, d, B.cell_asleep(c), w))

def stand_put(e, v, xs, w, j, p, c, c0, x, y, d, get, gp, go, pl, same, lx, ly, aw, fr, fit, queue, all):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (+b, ok) = all
      +woke = {B.cell_asleep(c) : Bool}
      +td = {Pu.before(v, todo) : +List<Nat>}
      +pw = {place_wake(woke, j, Sp.fresh_of(x), td, done, place_of(j, x, c, td, done, lx, queue)) : Place(j, Sp.fresh_of(x) || woke, False{}, Ls.todo1(shift(woke), j, td), Ls.done1(shift(woke), j, done))}
      +q = {queue_of(j, y, d, Ls.todo1(shift(woke), j, td), Ls.done1(shift(woke), j, done), ly, (%Equal.sym(Bool, Sp.fresh_of(y), Sp.fresh_of(x) || woke, fr) : Place(j, _, B.cell_asleep(d), Ls.todo1(shift(woke), j, td), Ls.done1(shift(woke), j, done))
          %Equal.sym(Bool, B.cell_asleep(d), False{}, aw) : Place(j, Sp.fresh_of(x) || woke, _, Ls.todo1(shift(woke), j, td), Ls.done1(shift(woke), j, done))
          pw)) : Sp.Queue(j, y, d, Ls.todo1(shift(woke), j, td), Ls.done1(shift(woke), j, done))}
      +b0 = {(%keeps0(woke, j, td) : S.Blocks(e, xs, cells, _, done)
        b) : S.Blocks(e, xs, cells, Ls.todo0(shift(woke), j, td), done)}
      ((%Equal.sym(+List<Nat>, Pu.before(v, M.wake(woke, j, todo)), Ls.todo1(shift(woke), j, td), wakes(woke, j, v, todo)) : S.Blocks(e, List.set(&2, Sp.Spot, xs, j, y), List.set(&2, B.Cell, cells, j, d), _, done)
        %Equal.sym(+List<Nat>, done, Ls.done1(shift(woke), j, done), keeps1(woke, j, done)) : S.Blocks(e, List.set(&2, Sp.Spot, xs, j, y), List.set(&2, B.Cell, cells, j, d), Ls.todo1(shift(woke), j, td), _)
        S.blocks_set(e, xs, cells, shift(woke), j, td, done, p, c0, x, y, d, get, gp, go, pl, same, lx, fit, q, b0)), ok)

