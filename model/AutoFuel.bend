import Base
import ./Arith.bend as A
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./Timing.bend as T

# Gates that flip on the way change nothing that is known, and how many updates
# are left after a block woke.

law stand_flip:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for w: B.Work
  for +ds: +List<B.Cell>
  for +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds)
  for +all: Pu.Stand(e, v, xs, w)
  Pu.Stand(e, v, xs, Mo.recell(w, ds))

def stand_flip(e, v, xs, w, ds, fl, all):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (+b, ok) = all
      +td = {Pu.before(v, todo) : +List<Nat>}
      ((Sp.good_flip(S.h_parts(e), xs, cells, S.h_olds(e), ds, S.h_r(e), td, done, 0n, S.b_good(e, xs, cells, td, done, b), fl),
        (S.b_kinds(e, xs, cells, td, done, b), (Mo.flipped_valves(S.h_parts(e), cells, ds, S.b_valves(e, xs, cells, td, done, b), fl),
          (S.b_todo(e, xs, cells, td, done, b), S.b_done(e, xs, cells, td, done, b))))), ok)

def nap_same(+c: B.Cell, +d: B.Cell, h: Sp.Twin(c, d)) -> {S.nap(d) == S.nap(c) : Nat}:
  (a, b) = h
  Equal.cong(Bool, Nat, z => M.ones(z), B.cell_asleep(d), B.cell_asleep(c), Equal.sym(Bool, B.cell_asleep(c), B.cell_asleep(d), b))

def naps_flip(parts: +List<B.Part>, cs: +List<B.Cell>, ds: +List<B.Cell>, +fl: Mo.Flipped(parts, cs, ds)) -> {S.naps(ds) == S.naps(cs) : Nat}:
  match parts cs ds:
    case Nil{} +cs +ds:
      Equal.cong(+List<B.Cell>, Nat, z => S.naps(z), ds, cs, Equal.sym(+List<B.Cell>, cs, ds, fl))
    case Con{+p, +ps} Nil{} Nil{}:
      {==}
    case Con{+p, +ps} Nil{} Con{+d, +dr}:
      Empty.absurd({S.naps(d <> dr) == S.naps(Nil{}) : Nat}, fl)
    case Con{+p, +ps} Con{+c, +cr} Nil{}:
      Empty.absurd({S.naps(Nil{}) == S.naps(c <> cr) : Nat}, fl)
    case Con{+p, +ps} Con{+c, +cr} Con{+d, +dr}:
      (+a, more) = fl
      %Equal.sym(Nat, S.nap(d), S.nap(c), nap_same(c, d, Sp.twin_of(p, c, d, a))) : {Nat.add(_, S.naps(dr)) == Nat.add(S.nap(c), S.naps(cr)) : Nat}
      %Equal.sym(Nat, S.naps(dr), S.naps(cr), naps_flip(ps, cr, dr, more)) : {Nat.add(S.nap(c), _) == Nat.add(S.nap(c), S.naps(cr)) : Nat}
      {==}

law fuel_flip:
  for +n: Nat
  for +top: Nat
  for +parts: +List<B.Part>
  for w: B.Work
  for +ds: +List<B.Cell>
  for +fl: Mo.Flipped(parts, B.cells_of(w), ds)
  for +h: Pu.Fuel(n, top, w)
  Pu.Fuel(n, top, Mo.recell(w, ds))

def fuel_flip(n, top, parts, w, ds, fl, h):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      %Equal.sym(Nat, S.naps(ds), S.naps(cells), naps_flip(parts, cells, ds, fl)) : M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, _)), n), T.Le(Nat.add(Nat.add(M.len(todo), M.len(done)), _), top))
      h

# x: the blocks that sleep, y: those after one woke.
def woke_size(woke: Bool, +n: Nat, +top: Nat, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>, +x: Nat, +y: Nat, +e: T.Le(Nat.add(y, M.ones(woke)), x), +h: M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, x)), n), T.Le(Nat.add(Nat.add(M.len(todo), M.len(done)), x), top))) ->
    M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(M.wake(woke, j, todo))), Nat.mul(2n, y)), 1n+n), T.Le(Nat.add(Nat.add(M.len(M.wake(woke, j, todo)), M.len(done)), y), top)):
  match woke:
    case True{}:
      (+a, +b) = h
      %Equal.sym(Nat, M.len(M.wake(True{}, j, todo)), 1n+M.len(todo), Or.len_wake(todo, j)) : M.Both(T.Le(Nat.add(Nat.mul(3n, _), Nat.mul(2n, y)), 1n+n), T.Le(Nat.add(Nat.add(_, M.len(done)), y), top))
      (T.lin(T.Claim{T.Plus{T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}, T.Times{2n, T.V{1n}}}, T.Plus{T.K{1n}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{2n, T.V{2n}}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.V{2n}}, T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.V{2n}}], [M.len(todo), y, x, n], (a, (e, (e, Unit{}))), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}, T.V{1n}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.V{2n}}], [M.len(todo), y, x, top, M.len(done)], (b, (e, Unit{})), {==}))
    case False{}:
      (+a, +b) = h
      (T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.K{1n}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{2n, T.V{2n}}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.K{0n}}, T.V{2n}}, T.Claim{T.Plus{T.V{1n}, T.K{0n}}, T.V{2n}}], [M.len(todo), y, x, n], (a, (e, (e, Unit{}))), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{1n}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.K{0n}}, T.V{2n}}], [M.len(todo), y, x, top, M.len(done)], (b, (e, Unit{})), {==}))

def naps_set(+cells: +List<B.Cell>, +j: Nat, +c: B.Cell, +d: B.Cell, +e: {List.get(&2, B.Cell, cells, j) == Some{c} : Maybe<&2, B.Cell>}, +aw: {B.cell_asleep(d) == False{} : Bool}) -> T.Le(Nat.add(S.naps(List.set(&2, B.Cell, cells, j, d)), S.nap(c)), S.naps(cells)):
  A.le_of_eq(Nat.add(S.naps(List.set(&2, B.Cell, cells, j, d)), S.nap(c)), S.naps(cells),
    Equal.trans(Nat, Nat.add(S.naps(List.set(&2, B.Cell, cells, j, d)), S.nap(c)), Nat.add(S.naps(cells), S.nap(d)), S.naps(cells), Su.tot_set(~B.Cell, ~(z => S.nap(z)), cells, j, c, d, e),
      (%Equal.sym(Bool, B.cell_asleep(d), False{}, aw) : {Nat.add(S.naps(cells), M.ones(_)) == S.naps(cells) : Nat}
        A.add_zero(S.naps(cells)))))

law fuel_put:
  for +n: Nat
  for +top: Nat
  for w: B.Work
  for +j: Nat
  for +c: B.Cell
  for +d: B.Cell
  for +get: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}
  for +aw: {B.cell_asleep(d) == False{} : Bool}
  for +h: Pu.Fuel(n, top, w)
  Pu.Fuel(1n+n, top, B.put(j, d, B.cell_asleep(c), w))

def fuel_put(n, top, w, j, c, d, get, aw, h):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      woke_size(B.cell_asleep(c), n, top, j, todo, done, S.naps(cells), S.naps(List.set(&2, B.Cell, cells, j, d)), naps_set(cells, j, c, d, get, aw), h)
