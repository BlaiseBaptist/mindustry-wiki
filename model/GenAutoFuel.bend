import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoInv.bend as In
import ./GenBlocks.bend as G
import ./GenAutoRead.bend as Rd
import ./GenAutoPut.bend as Pu
import ./GenAutoState.bend as S
import ./AutoSums.bend as Su
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Order.bend as Or
import ./Timing.bend as T

# Gates that flip on the way change nothing that is known, and how many updates
# are left after a block woke.

law stand_flip:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<C.Spot>
  for w: G.Work
  for +ds: +List<G.Cell>
  for +fl: Mo.Flipped(S.h_parts(e), G.cells_of(w), ds)
  for +all: Pu.Stand(e, v, xs, w)
  Pu.Stand(e, v, xs, Mo.recell(w, ds))

def stand_flip(e, v, xs, w, ds, fl, all):
  match w:
    case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (+b, ok) = all
      +td = {Pu.before(v, todo) : +List<Nat>}
      ((Rd.good_flip(S.h_parts(e), xs, cells, S.h_olds(e), ds, S.h_r(e), td, done, 0n, S.b_good(e, xs, cells, td, done, b), fl),
        (S.b_kinds(e, xs, cells, td, done, b), (Mo.flipped_valves(S.h_parts(e), cells, ds, S.b_valves(e, xs, cells, td, done, b), fl),
          (S.b_todo(e, xs, cells, td, done, b), S.b_done(e, xs, cells, td, done, b))))), ok)

def nap_same(+c: G.Cell, +d: G.Cell, h: Rd.Twin(c, d)) -> {In.nap(d) == In.nap(c) : Nat}:
  (a, b) = h
  Equal.cong(Bool, Nat, z => M.ones(z), G.cell_asleep(d), G.cell_asleep(c), Equal.sym(Bool, G.cell_asleep(c), G.cell_asleep(d), b))

def naps_flip(parts: +List<G.Part>, cs: +List<G.Cell>, ds: +List<G.Cell>, +fl: Mo.Flipped(parts, cs, ds)) -> {In.naps(ds) == In.naps(cs) : Nat}:
  match parts cs ds:
    case Nil{} +cs +ds:
      Equal.cong(+List<G.Cell>, Nat, z => In.naps(z), ds, cs, Equal.sym(+List<G.Cell>, cs, ds, fl))
    case Con{+p, +ps} Nil{} Nil{}:
      {==}
    case Con{+p, +ps} Nil{} Con{+d, +dr}:
      Empty.absurd({In.naps(d <> dr) == In.naps(Nil{}) : Nat}, fl)
    case Con{+p, +ps} Con{+c, +cr} Nil{}:
      Empty.absurd({In.naps(Nil{}) == In.naps(c <> cr) : Nat}, fl)
    case Con{+p, +ps} Con{+c, +cr} Con{+d, +dr}:
      (+a, more) = fl
      %Equal.sym(Nat, In.nap(d), In.nap(c), nap_same(c, d, Rd.twin_of(p, c, d, a))) : {Nat.add(_, In.naps(dr)) == Nat.add(In.nap(c), In.naps(cr)) : Nat}
      %Equal.sym(Nat, In.naps(dr), In.naps(cr), naps_flip(ps, cr, dr, more)) : {Nat.add(In.nap(c), _) == Nat.add(In.nap(c), In.naps(cr)) : Nat}
      {==}

law fuel_flip:
  for +n: Nat
  for +top: Nat
  for +parts: +List<G.Part>
  for w: G.Work
  for +ds: +List<G.Cell>
  for +fl: Mo.Flipped(parts, G.cells_of(w), ds)
  for +h: Pu.Fuel(n, top, w)
  Pu.Fuel(n, top, Mo.recell(w, ds))

def fuel_flip(n, top, parts, w, ds, fl, h):
  match w:
    case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      %Equal.sym(Nat, In.naps(ds), In.naps(cells), naps_flip(parts, cells, ds, fl)) : M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, _)), n), T.Le(Nat.add(Nat.add(M.len(todo), M.len(done)), _), top))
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

def naps_set(+cells: +List<G.Cell>, +j: Nat, +c: G.Cell, +d: G.Cell, +e: {List.get(&2, G.Cell, cells, j) == Some{c} : Maybe<&2, G.Cell>}, +aw: {G.cell_asleep(d) == False{} : Bool}) -> T.Le(Nat.add(In.naps(List.set(&2, G.Cell, cells, j, d)), In.nap(c)), In.naps(cells)):
  A.le_of_eq(Nat.add(In.naps(List.set(&2, G.Cell, cells, j, d)), In.nap(c)), In.naps(cells),
    Equal.trans(Nat, Nat.add(In.naps(List.set(&2, G.Cell, cells, j, d)), In.nap(c)), Nat.add(In.naps(cells), In.nap(d)), In.naps(cells), Su.tot_set(~G.Cell, ~(z => In.nap(z)), cells, j, c, d, e),
      (%Equal.sym(Bool, G.cell_asleep(d), False{}, aw) : {Nat.add(In.naps(cells), M.ones(_)) == In.naps(cells) : Nat}
        A.add_zero(In.naps(cells)))))

law fuel_put:
  for +n: Nat
  for +top: Nat
  for w: G.Work
  for +j: Nat
  for +c: G.Cell
  for +d: G.Cell
  for +get: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}
  for +aw: {G.cell_asleep(d) == False{} : Bool}
  for +h: Pu.Fuel(n, top, w)
  Pu.Fuel(1n+n, top, G.put(j, d, G.cell_asleep(c), w))

def fuel_put(n, top, w, j, c, d, get, aw, h):
  match w:
    case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      woke_size(G.cell_asleep(c), n, top, j, todo, done, In.naps(cells), In.naps(List.set(&2, G.Cell, cells, j, d)), naps_set(cells, j, c, d, get, aw), h)
