import Base
import ./Arith.bend as A
import ./AutoFire.bend as Fi
import ./AutoList.bend as Ls
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./Timing.bend as T

# An update ends: the block gets its new spot and leaves the list, or falls asleep.

def ends(b: Bool) -> Ls.Shift:
  match b:
    case True{}:
      Ls.Nap{}
    case False{}:
      Ls.Pop{}

def one_same(+i: Nat) -> {Or.one(i, i) == 1n : Nat}:
  %Equal.sym(Bool, Nat.is_eq(i, i), True{}, Se.same(i)) : {M.ones(_) == 1n : Nat}
  {==}

# It was listed once, so it was still to be updated.
def listed(fresh: Bool, +n: Nat, +h: {1n+n == M.ones(fresh) : Nat}) -> M.Both({fresh == True{} : Bool}, {n == 0n : Nat}):
  match fresh n:
    case True{} 0n:
      ({==}, {==})
    case True{} 1n+k:
      Empty.absurd(M.Both({True{} == True{} : Bool}, {1n+k == 0n : Nat}), A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(2n+k, 2n+k), False{}, Equal.sym(Bool, Nat.is_eq(2n+k, 2n+k), True{}, Se.same(2n+k)), Equal.cong(Nat, Bool, z => Nat.is_eq(z, 2n+k), 2n+k, 1n, h))))
    case False{} +n:
      Empty.absurd(M.Both({False{} == True{} : Bool}, {n == 0n : Nat}), A.true_false(Equal.cong(Nat, Bool, z => Bool.not(Nat.is_eq(z, 0n)), 1n+n, 0n, h)))

def place_end(b: Bool, +i: Nat, +fresh: Bool, +todo: +List<Nat>, +done: +List<Nat>, +f: {fresh == True{} : Bool}, +c: {L.count(todo, i) == 0n : Nat}, +d: {L.count(done, i) == 0n : Nat}) -> Se.Place(i, False{}, b, Ls.todo1(ends(b), i, todo), Ls.done1(ends(b), i, done)):
  match b:
    case False{}:
      (c, ((%Equal.sym(Nat, L.count(done, i), 0n, d) : {Nat.add(Or.one(i, i), _) == 1n : Nat}
        %Equal.sym(Nat, Or.one(i, i), 1n, one_same(i)) : {Nat.add(_, 0n) == 1n : Nat}
        {==}), {==}))
    case True{}:
      (Equal.trans(Nat, L.count(M.swap(todo), i), L.count(todo, i), 0n, Or.count_swap(todo, i), c), (d, {==}))

# Once on the list: then nowhere else.
def alone(+i: Nat, +fresh: Bool, +naps: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Se.Place(i, fresh, naps, i <> todo, done)) -> M.Both({fresh == True{} : Bool}, M.Both({L.count(todo, i) == 0n : Nat}, {L.count(done, i) == 0n : Nat})):
  (+a, r) = h
  (+b, no) = r
  +l = {listed(fresh, L.count(todo, i), (%one_same(i) : {Nat.add(_, L.count(todo, i)) == M.ones(fresh) : Nat}
    a)) : M.Both({fresh == True{} : Bool}, {L.count(todo, i) == 0n : Nat})}
  +f = {M.fst({fresh == True{} : Bool}, {L.count(todo, i) == 0n : Nat}, l) : {fresh == True{} : Bool}}
  (f, (M.snd({fresh == True{} : Bool}, {L.count(todo, i) == 0n : Nat}, l), (%f : {L.count(done, i) == M.ones(Bool.not(_) && Bool.not(naps)) : Nat}
    b)))

def queue_end(+b: Bool, +i: Nat, +x: Sp.Spot, +y: Sp.Spot, +c: B.Cell, +d: B.Cell, +todo: +List<Nat>, +done: +List<Nat>, +lx: M.Yes(Sp.live(x)), +ly: M.Yes(Sp.live(y)), +fy: {Sp.fresh_of(y) == False{} : Bool}, +sd: {B.cell_asleep(d) == b : Bool}, +q: Sp.Queue(i, x, c, i <> todo, done)) ->
    Sp.Queue(i, y, d, Ls.todo1(ends(b), i, todo), Ls.done1(ends(b), i, done)):
  +a = {alone(i, Sp.fresh_of(x), B.cell_asleep(c), todo, done, Se.place_of(i, x, c, i <> todo, done, lx, q)) : M.Both({Sp.fresh_of(x) == True{} : Bool}, M.Both({L.count(todo, i) == 0n : Nat}, {L.count(done, i) == 0n : Nat}))}
  +a2 = {M.snd({Sp.fresh_of(x) == True{} : Bool}, M.Both({L.count(todo, i) == 0n : Nat}, {L.count(done, i) == 0n : Nat}), a) : M.Both({L.count(todo, i) == 0n : Nat}, {L.count(done, i) == 0n : Nat})}
  Se.queue_of(i, y, d, Ls.todo1(ends(b), i, todo), Ls.done1(ends(b), i, done), ly,
    (%Equal.sym(Bool, Sp.fresh_of(y), False{}, fy) : Se.Place(i, _, B.cell_asleep(d), Ls.todo1(ends(b), i, todo), Ls.done1(ends(b), i, done))
      %Equal.sym(Bool, B.cell_asleep(d), b, sd) : Se.Place(i, False{}, _, Ls.todo1(ends(b), i, todo), Ls.done1(ends(b), i, done))
      place_end(b, i, Sp.fresh_of(x), todo, done, M.fst({Sp.fresh_of(x) == True{} : Bool}, M.Both({L.count(todo, i) == 0n : Nat}, {L.count(done, i) == 0n : Nat}), a), M.fst({L.count(todo, i) == 0n : Nat}, {L.count(done, i) == 0n : Nat}, a2), M.snd({L.count(todo, i) == 0n : Nat}, {L.count(done, i) == 0n : Nat}, a2))))

def requeued(b: Bool, +e: S.Hall, +xs: +List<Sp.Spot>, +i: Nat, +d: B.Cell, +cells: +List<B.Cell>, +todo: +List<Nat>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: S.Blocks(e, xs, List.set(&2, B.Cell, cells, i, d), Ls.todo1(ends(b), i, todo), Ls.done1(ends(b), i, done)), +ok: M.Both(M.No(wrong), M.No(lost))) ->
    Pu.Stand(e, None{}, xs, B.requeue(b, d, i, B.Work{cells, done, todo, sold, wrong, lost})):
  match b:
    case True{}:
      (h, ok)
    case False{}:
      (h, ok)

def back0(b: Bool, +e: S.Hall, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +h: S.Blocks(e, xs, cells, i <> todo, done)) -> S.Blocks(e, xs, cells, Ls.todo0(ends(b), i, todo), done):
  match b:
    case True{}:
      h
    case False{}:
      h

# x: its spot during the update, y: the new one. d: its new cell.
law stand_end:
  for +e: S.Hall
  for +xs: +List<Sp.Spot>
  for w: B.Work
  for +i: Nat
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +x: Sp.Spot
  for +y: Sp.Spot
  for +d: B.Cell
  for +get: {List.get(&2, Sp.Spot, xs, i) == Some{x} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}
  for +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}
  for +pl: M.Yes(Mo.plain(Some{p}))
  for +same: {Pl.kind(x) == Pl.kind(y) : Sp.Spot}
  for +lx: M.Yes(Sp.live(x))
  for +ly: M.Yes(Sp.live(y))
  for +fy: {Sp.fresh_of(y) == False{} : Bool}
  for +fit: Sp.Fit(S.h_r(e), p, y, d, c0)
  for +q: Sp.Queue(i, x, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))
  for +all: Pu.Stand(e, Some{i}, xs, w)
  Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, i, y), B.settle(i, B.Moved{d, w}))

def stand_end(e, xs, w, i, p, c, c0, x, y, d, get, gp, go, pl, same, lx, ly, fy, fit, q, all):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (+h, +ok) = all
      +b = {B.cell_asleep(d) : Bool}
      requeued(b, e, List.set(&2, Sp.Spot, xs, i, y), i, d, cells, todo, done, sold, wrong, lost,
        S.blocks_set(e, xs, cells, ends(b), i, todo, done, p, c0, x, y, d, get, gp, go, pl, same, lx, fit, queue_end(b, i, x, y, c, d, todo, done, lx, ly, fy, {==}, q), back0(b, e, xs, cells, i, todo, done, h)), ok)

# ---- The updates left ----

def len_swap(+todo: +List<Nat>) -> {M.len(M.swap(todo)) == M.len(todo) : Nat}:
  M.swapped_len(todo)

# x: those asleep before, y: after.
def end_size(b: Bool, +n: Nat, +top: Nat, +i: Nat, +d: B.Cell, +cells: +List<B.Cell>, +todo: +List<Nat>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +x: Nat, +e: {S.naps(List.set(&2, B.Cell, cells, i, d)) == Nat.add(x, M.ones(b)) : Nat},
  +h: M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, x)), n), T.Le(Nat.add(Nat.add(M.len(todo), M.len(done)), x), top))) -> Pu.Fuel(Nat.add(Nat.mul(2n, M.ones(b)), n), 1n+top, B.requeue(b, d, i, B.Work{cells, done, todo, sold, wrong, lost})):
  match b:
    case True{}:
      (a, g) = h
      %Equal.sym(Nat, S.naps(List.set(&2, B.Cell, cells, i, d)), Nat.add(x, 1n), e) : M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(M.swap(todo))), Nat.mul(2n, _)), 2n+n), T.Le(Nat.add(Nat.add(M.len(M.swap(todo)), M.len(done)), _), 1n+top))
      %Equal.sym(Nat, M.len(M.swap(todo)), M.len(todo), len_swap(todo)) : M.Both(T.Le(Nat.add(Nat.mul(3n, _), Nat.mul(2n, Nat.add(x, 1n))), 2n+n), T.Le(Nat.add(Nat.add(_, M.len(done)), Nat.add(x, 1n)), 1n+top))
      (T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{2n, T.Plus{T.V{1n}, T.K{1n}}}}, T.Plus{T.K{2n}, T.V{2n}}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.V{2n}}], [M.len(todo), x, n], (a, Unit{}), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.K{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{1n}}, T.V{2n}}], [M.len(todo), x, top, M.len(done)], (g, Unit{}), {==}))
    case False{}:
      (a, g) = h
      %Equal.sym(Nat, S.naps(List.set(&2, B.Cell, cells, i, d)), Nat.add(x, 0n), e) : M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, _)), n), T.Le(Nat.add(Nat.add(M.len(todo), 1n+M.len(done)), _), 1n+top))
      (T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{2n, T.Plus{T.V{1n}, T.K{0n}}}}, T.V{2n}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.V{2n}}], [M.len(todo), x, n], (a, Unit{}), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.K{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{1n}}, T.V{2n}}], [M.len(todo), x, top, M.len(done)], (g, Unit{}), {==}))

# c: its cell during the update.
law fuel_end:
  for +n: Nat
  for +top: Nat
  for w: B.Work
  for +i: Nat
  for +c: B.Cell
  for +d: B.Cell
  for +get: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}
  for +ac: {B.cell_asleep(c) == False{} : Bool}
  for +h: Pu.Fuel(n, top, w)
  Pu.Fuel(Nat.add(Nat.mul(2n, M.ones(B.cell_asleep(d))), n), 1n+top, B.settle(i, B.Moved{d, w}))

def fuel_end(n, top, w, i, c, d, get, ac, h):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      end_size(B.cell_asleep(d), n, top, i, d, cells, todo, done, sold, wrong, lost, S.naps(cells),
        Equal.trans(Nat, S.naps(List.set(&2, B.Cell, cells, i, d)), Nat.add(S.naps(List.set(&2, B.Cell, cells, i, d)), 0n), Nat.add(S.naps(cells), S.nap(d)), Equal.sym(Nat, Nat.add(S.naps(List.set(&2, B.Cell, cells, i, d)), 0n), S.naps(List.set(&2, B.Cell, cells, i, d)), A.add_zero(S.naps(List.set(&2, B.Cell, cells, i, d)))),
          (%ac : {Nat.add(S.naps(List.set(&2, B.Cell, cells, i, d)), M.ones(_)) == Nat.add(S.naps(cells), S.nap(d)) : Nat}
            Su.tot_set(~B.Cell, ~(z => S.nap(z)), cells, i, c, d, get))), h)
