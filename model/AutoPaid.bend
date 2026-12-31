import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./AutoBoard.bend as Bo
import ./AutoDrop.bend as De
import ./AutoFeed.bend as Fd
import ./AutoFill.bend as Fl
import ./AutoFire.bend as Fi
import ./AutoLand.bend as La
import ./AutoLine.bend as Li
import ./AutoList.bend as Ls
import ./AutoOpen.bend as Op
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Stock.bend as St
import ./ThreeDebt.bend as Dt
import ./Timing.bend as T

# After an inlet's items: the credit of the line, whether the head took them all
# or said no, and the head's own entry with that credit in it.

# ---- A line says no only if its last item is still near the start ----

def bare_low(load: M.Load, +o: U32, +v: Nat, +c: Nat, +it: M.Item, +eo: {M.one() == o : U32}, +row: Dr.Row(o, v, c, it, Dr.D0{}, load)) -> {Dr.lowest(load) == o : U32}:
  Op.low_empty(load, o, v, c, it, eo, row)

def bare_runs(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +side: Bool, +z: Pu.Sizes, +g: Pu.Gears(r, z), +shut: La.Shut(Sp.load_of(c), Sp.low_of(c), side), h: Sp.Runs(r, item, quick, p, c, Dr.D0{})) -> Empty:
  (a, x1) = h
  (b, x2) = x1
  (+row, x3) = x2
  (tall, x4) = x3
  (+lw, x5) = x4
  +el = {bare_low(Sp.load_of(c), Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), item, Op.one_of(r, z, quick, Pu.gear_at(quick, r, z, g)), row) : {Dr.lowest(Sp.load_of(c)) == Sp.r_o(r) : U32}}
  Op.empty_shut(r, quick, side, z, g, (%el : T.Le(1n+T.val(_), T.val(Pu.z_free(z, side))) | T.Le(3n, 0n)
    Pu.shut_why(r, quick, z, Sp.load_of(c), Sp.low_of(c), side, Dr.D0{}, item, M.fst(Pu.Named(z), M.Both(Pu.Gear(r, z, True{}), Pu.Gear(r, z, False{})), g), row, lw, shut)))

def near_shut(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, due: Dr.Due, +side: Bool, +z: Pu.Sizes, +g: Pu.Gears(r, z), +ru: Sp.Runs(r, item, quick, p, c, due), +shut: La.Shut(Sp.load_of(c), Sp.low_of(c), side)) -> T.Le(1n+Sp.room(quick, side), Dr.rear(due)):
  match due:
    case Dr.D0{}:
      Empty.absurd(T.Le(1n+Sp.room(quick, side), 0n), bare_runs(r, item, quick, p, c, side, z, g, shut, ru))
    case Dr.D1{+a}:
      Pu.full_is(r, item, quick, p, c, Dr.D1{a}, side, z, g, {==}, ru, shut)
    case Dr.D2{+a, +b}:
      Pu.full_is(r, item, quick, p, c, Dr.D2{a, b}, side, z, g, {==}, ru, shut)
    case Dr.D3{+a, +b, +d}:
      Pu.full_is(r, item, quick, p, c, Dr.D3{a, b, d}, side, z, g, {==}, ru, shut)

def ready_is(w: Maybe<&2, Bool>, +h: M.Yes(Pl.ready(False{}, w))) -> {w == Some{False{}} : Maybe<&2, Bool>}:
  match w:
    case None{}:
      Empty.absurd({None{} == Some{False{}} : Maybe<&2, Bool>}, M.clash(h))
    case Some{False{}}:
      {==}
    case Some{True{}}:
      Empty.absurd({Some{True{}} == Some{False{}} : Maybe<&2, Bool>}, M.clash(h))

# A door that passes q and takes nothing.
def Closed(+q: Pl.Test, +parts: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item) -> Data:
  Sigma<&2, &2, Mo.Door, +d => M.Both(Mo.Real(parts, [d]), M.Both(M.Yes(Pl.passes(q, d)), M.No(Mo.takes(cells, item, d))))>

def closed_go(b: Bool, +q: Pl.Test, +parts: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +x: Mo.Door, -More: Bool, +is0: {Pl.passes(q, x) == b : Bool}, +re: Mo.Real(parts, [x]), +no: M.No(Mo.takes(cells, item, x)), +h: M.Yes(b || More), next: M.Yes(More) -> Closed(q, parts, cells, item)) -> Closed(q, parts, cells, item):
  match b:
    case True{}:
      (x, (re, (is0, no)))
    case False{}:
      next(h)

def closed(es: +List<Mo.Door>, +q: Pl.Test, +parts: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +re: Mo.Real(parts, es), +h: M.Yes(Pl.some(q, es)), +no: M.No(Mo.any(es, cells, item))) -> Closed(q, parts, cells, item):
  match es:
    case Nil{}:
      Empty.absurd(Closed(q, parts, cells, item), M.clash(h))
    case Con{+x, +r}:
      closed_go(Pl.passes(q, x), q, parts, cells, item, x, Pl.some(q, r), {==}, Mo.real_head(parts, x, r, re), Pl.or_no_l(Mo.takes(cells, item, x), Mo.any(r, cells, item), no), h,
        m => closed(r, q, parts, cells, item, Mo.real_tail(parts, x, r, re), m, Pl.or_no_r(Mo.takes(cells, item, x), Mo.any(r, cells, item), no)))

def no_door(to: Maybe<&2, Nat>, +e: S.Hall, +j: Nat, +p: B.Part, +c: B.Cell, +w: B.Work, +item: M.Item, +quick: Bool, +due: Dr.Due, +z: Pu.Sizes, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +gears: Pu.Gears(S.h_r(e), z),
  +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +ru: Sp.Runs(S.h_r(e), item, quick, p, c, due),
  +he: {B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}, +pa: M.Yes(B.is_place(to, j) && Pl.ready(False{}, Pl.door_way(Mo.Door{to, dir, f, part}))), +no: M.No(Mo.taker(part, B.cell_at(B.cells_of(w), to), dir, f, item))) -> T.Le(1n+Sp.room(quick, False{}), Dr.rear(due)):
  match to:
    case None{}:
      Empty.absurd(T.Le(1n+Sp.room(quick, False{}), Dr.rear(due)), M.clash(pa))
    case Some{+i}:
      +ij = {A.eq_of_is_eq(i, j, M.left(Nat.is_eq(i, j), Pl.ready(False{}, Pl.door_way(Mo.Door{Some{i}, dir, f, part})), pa)) : {i == j : Nat}}
      +hi = {(%ij : {List.get(&2, B.Part, S.h_parts(e), _) == part : Maybe<&2, B.Part>}
        he) : {List.get(&2, B.Part, S.h_parts(e), j) == part : Maybe<&2, B.Part>}}
      +hp = {Equal.trans(Maybe<&2, B.Part>, part, List.get(&2, B.Part, S.h_parts(e), j), Some{p}, Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), j), part, hi), gp) : {part == Some{p} : Maybe<&2, B.Part>}}
      +rd = {(%hp : M.Yes(Pl.ready(False{}, Pl.door_way(Mo.Door{Some{j}, dir, f, _})))
        %ij : M.Yes(Pl.ready(False{}, Pl.door_way(Mo.Door{Some{_}, dir, f, part})))
        M.right(Nat.is_eq(i, j), Pl.ready(False{}, Pl.door_way(Mo.Door{Some{i}, dir, f, part})), pa)) : M.Yes(Pl.ready(False{}, Pl.door_way(Mo.Door{Some{j}, dir, f, Some{p}})))}
      near_shut(S.h_r(e), item, quick, p, c, due, False{}, z, gears, ru, La.refuses_is(j, dir, f, p, c, item, False{}, ready_is(Pl.door_way(Mo.Door{Some{j}, dir, f, Some{p}}), rd), De.cell_is(S.h_r(e), item, quick, p, c, due, ru),
        (%gc : M.No(Mo.taker(Some{p}, _, dir, f, item))
          %hp : M.No(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), j), dir, f, item))
          %ij : M.No(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), _), dir, f, item))
          no)))

def no_room(+e: S.Hall, +j: Nat, +p: B.Part, +c: B.Cell, +w: B.Work, +item: M.Item, +quick: Bool, +due: Dr.Due, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z),
  +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +ru: Sp.Runs(S.h_r(e), item, quick, p, c, due), d: Mo.Door,
  r: M.Both(Mo.Real(S.h_parts(e), [d]), M.Both(M.Yes(Pl.passes(Pl.Opens{j, False{}}, d)), M.No(Mo.takes(B.cells_of(w), item, d))))) -> T.Le(1n+Sp.room(quick, False{}), Dr.rear(due)):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      (re, r1) = r
      (+pa, no) = r1
      no_door(to, e, j, p, c, w, item, quick, due, z, dir, f, part, gears, gp, gc, ru,
        M.fst({B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}, M.Yes(Mo.plain(part)), M.fst(Mo.Here(S.h_parts(e), to, part), Unit, re)), pa, no)

def no_rooms(+e: S.Hall, +j: Nat, +p: B.Part, +c: B.Cell, +w: B.Work, +item: M.Item, +quick: Bool, +due: Dr.Due, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z),
  +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +ru: Sp.Runs(S.h_r(e), item, quick, p, c, due), h: Closed(Pl.Opens{j, False{}}, S.h_parts(e), B.cells_of(w), item)) -> T.Le(1n+Sp.room(quick, False{}), Dr.rear(due)):
  (+d, r) = h
  no_room(e, j, p, c, w, item, quick, due, z, gears, gp, gc, ru, d, r)

def refused_is(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +w: B.Work, +due: Dr.Due, +fresh: Bool, +c: B.Cell, +got: Maybe<&2, B.Work>, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +ru: Sp.Runs(S.h_r(e), item, quick, p, c, due), +is0: {got == None{} : Maybe<&2, B.Work>},
  gv: Mo.Given(S.h_parts(e), t, item, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item), w, got)) -> T.Le(1n+Sp.room(quick, False{}), Dr.rear(due)):
  match gv:
    case Inl{h}:
      (none, any) = h
      no_rooms(e, j, p, c, w, item, quick, due, z, gears, gp, gc, ru, closed(Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item), Pl.Opens{j, False{}}, S.h_parts(e), B.cells_of(w), item, Mo.outs_real(3n, B.part_at(S.h_parts(e), entry), S.h_parts(e), entry, dir, B.supply(back), item, {==}), so, any))
    case Inr{h}:
      (+out, h1) = h
      (+some, l) = h1
      Empty.absurd(T.Le(1n+Sp.room(quick, False{}), Dr.rear(due)), Su.none_no(~B.Work, out, Equal.trans(Maybe<&2, B.Work>, None{}, got, Some{out}, Equal.sym(Maybe<&2, B.Work>, got, None{}, is0), some)))

# ---- The credit in the head's entry ----

def set_same(xs: +List<B.Cell>, j: Nat, +c: B.Cell, +h: {List.get(&2, B.Cell, xs, j) == Some{c} : Maybe<&2, B.Cell>}) -> {List.set(&2, B.Cell, xs, j, c) == xs : +List<B.Cell>}:
  match xs j:
    case Nil{} j2:
      {==}
    case Con{+a, +r} 0n:
      Equal.cong(B.Cell, +List<B.Cell>, y => y <> r, c, a, Equal.sym(B.Cell, a, c, Su.some_is(~B.Cell, a, c, h)))
    case Con{+a, +r} 1n++m:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, s => a <> s, List.set(&2, B.Cell, r, m, c), r, set_same(r, m, c, h))

def stand_note(+e: S.Hall, +zs: +List<Sp.Spot>, w: B.Work, +j: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +h: Nat,
  +get: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>},
  +go: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>}, +pl: M.Yes(Mo.plain(Some{p})), +fit: Sp.Fit(S.h_r(e), p, Sp.Head{fresh, item, quick, due, h}, c, c0), +q: Sp.Queue(j, Sp.Head{fresh, item, quick, due, g}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w)),
  all: Pu.Stand(e, None{}, zs, w)) -> Pu.Stand(e, None{}, List.set(&2, Sp.Spot, zs, j, Sp.Head{fresh, item, quick, due, h}), w):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (+b, ok) = all
      ((%set_same(cells, j, c, gc) : S.Blocks(e, List.set(&2, Sp.Spot, zs, j, Sp.Head{fresh, item, quick, due, h}), _, todo, done)
        S.blocks_set(e, zs, cells, Ls.Keep{}, j, todo, done, p, c0, Sp.Head{fresh, item, quick, due, g}, Sp.Head{fresh, item, quick, due, h}, c, get, gp, go, pl, {==}, {==}, fit, q, b)), ok)

# ---- The line one update later ----

def asleep_nap(c: B.Cell, +h: {B.cell_asleep(c) == True{} : Bool}, +n: {Sp.nap_of(c) == 0n : Nat}, +b: {c == Sp.belt_cell(c) : B.Cell}) -> Empty:
  match c:
    case B.Belt{+x0, +x1, +x2}:
      A.false_true((%n : {Nat.is_eq(_, 60n) == True{} : Bool}
        h))
    case B.Smelt{+x0, +x1, +x2, +x3, +x4}:
      A.false_true(Equal.cong(B.Cell, Bool, x => La.is_belt(x), B.Smelt{x0, x1, x2, x3, x4}, Sp.belt_cell(B.Smelt{x0, x1, x2, x3, x4}), b))
    case B.Held{+x0, +x1, +x2, +x3, +x4, +x5, +x6}:
      A.false_true(Equal.cong(B.Cell, Bool, x => La.is_belt(x), B.Held{x0, x1, x2, x3, x4, x5, x6}, Sp.belt_cell(B.Held{x0, x1, x2, x3, x4, x5, x6}), b))
    case B.Lanes{+x0, +x1, +x2, +x3, +x4}:
      A.false_true(Equal.cong(B.Cell, Bool, x => La.is_belt(x), B.Lanes{x0, x1, x2, x3, x4}, Sp.belt_cell(B.Lanes{x0, x1, x2, x3, x4}), b))
    case B.Stock{+x0, +x1, +x2, +x3, +x4, +x5, +x6, +x7}:
      A.false_true(Equal.cong(B.Cell, Bool, x => La.is_belt(x), B.Stock{x0, x1, x2, x3, x4, x5, x6, x7}, Sp.belt_cell(B.Stock{x0, x1, x2, x3, x4, x5, x6, x7}), b))
    case B.Flips{+x0, +x1, +x2, +x3}:
      A.false_true(Equal.cong(B.Cell, Bool, x => La.is_belt(x), B.Flips{x0, x1, x2, x3}, Sp.belt_cell(B.Flips{x0, x1, x2, x3}), b))
    case B.Lift{+x0, +x1, +x2}:
      A.false_true(Equal.cong(B.Cell, Bool, x => La.is_belt(x), B.Lift{x0, x1, x2}, Sp.belt_cell(B.Lift{x0, x1, x2}), b))
    case B.Tray{+x0, +x1, +x2, +x3, +x4, +x5}:
      A.false_true(Equal.cong(B.Cell, Bool, x => La.is_belt(x), B.Tray{x0, x1, x2, x3, x4, x5}, Sp.belt_cell(B.Tray{x0, x1, x2, x3, x4, x5}), b))
    case B.Still{}:
      A.false_true(Equal.cong(B.Cell, Bool, x => La.is_belt(x), B.Still{}, Sp.belt_cell(B.Still{}), b))

def soon_go(fresh: Bool, +c: B.Cell, +due: Dr.Due, +aw: {fresh || B.cell_asleep(c) == True{} : Bool}, +b: {c == Sp.belt_cell(c) : B.Cell}, na: St.OneOf({Sp.nap_of(c) == 0n : Nat}, {due == Dr.D0{} : Dr.Due})) -> T.Le(Sp.togo(fresh, Dr.rear(due)), A.pred(Dr.rear(due))):
  match fresh na:
    case True{} x:
      A.le_refl(A.pred(Dr.rear(due)))
    case False{} Inl{+n}:
      Empty.absurd(T.Le(Dr.rear(due), A.pred(Dr.rear(due))), asleep_nap(c, aw, n, b))
    case False{} Inr{+n}:
      %Equal.sym(Dr.Due, due, Dr.D0{}, n) : T.Le(Dr.rear(_), A.pred(Dr.rear(_)))
      {==}

def soon(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +fresh: Bool, +aw: {fresh || B.cell_asleep(c) == True{} : Bool}, h: Sp.Runs(r, item, quick, p, c, due)) -> T.Le(Sp.togo(fresh, Dr.rear(due)), A.pred(Dr.rear(due))):
  (a, h1) = h
  (+b, h2) = h1
  (row, h3) = h2
  (tall, h4) = h3
  (lw, na) = h4
  soon_go(fresh, c, due, aw, b, na)

def far_now(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +q: Nat, +far: T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(r)), Nat.mul(4n, q)), +h: Sp.Runs(r, item, quick, p, c, due)) -> T.Le(Nat.mul(Li.wait(Dr.rear(due), Sp.room(quick, False{})), Sp.r_owed(r)), Nat.mul(4n, q)):
  A.le_trans(Nat.mul(Li.wait(Dr.rear(due), Sp.room(quick, False{})), Sp.r_owed(r)), Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(r)), Nat.mul(4n, q),
    A.mul_le_mul_r(Li.wait(Dr.rear(due), Sp.room(quick, False{})), Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(r),
      Li.sub_mono(Sp.room(quick, False{}), Dr.rear(due), Bo.top(quick), A.le_trans(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick)), Bo.top(quick), Bo.runs_tall(r, item, quick, p, c, due, h), Bo.roof_top(due, Sp.whole(quick), Sp.apart(quick))))), far)

# ---- All of it ----

# lv: what waits at the inlet now, in parts of an item.
def Paid(d: Fd.Dock, +k: Nat, +pp: Nat, +lv: Nat, +w: B.Work) -> Data:
  match d:
    case Fd.Dock{+e, +t, +xs, +x, +j, +p, +item, +quick, +entry, +dir, +back, +z, +g, +top}:
      Sigma<&2, &2, Nat, +h => Sigma<&2, &2, Dr.Due, +due => Sigma<&2, &2, Bool, +fresh => M.Both(Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, h}), w), M.Both(T.Le(h, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), M.Both(Li.Went(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, h), M.Both(Arr.Covered(h, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, lv), M.Both({Dr.many(due) == Nat.add(k, Fd.many_of(x)) : Nat}, M.Both({Se.done_of(w) == Nil{} : +List<Nat>}, Pu.Fuel(Nat.mul(3n, top), top, w)))))))>>>

def free_under(+a: Sp.Caps, +item: M.Item, +h: Nat, +e: {a == Sp.Free{} : Sp.Caps}) -> Sp.Under(a, item, h):
  %Equal.sym(Sp.Caps, a, Sp.Free{}, e) : Sp.Under(_, item, h)
  Unit{}

def paid_note(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +w: B.Work, +due: Dr.Due, +fresh: Bool, +k: Nat, +c: B.Cell, +c0: B.Cell, +pp: Nat, +lv: Nat, +h: Nat, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, Fd.many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +far: T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(4n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Head{fresh, item, quick, due, 0n}, c, c0), +q: Sp.Queue(j, Sp.Head{fresh, item, quick, due, 0n}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w)), +cv: Arr.Covered(h, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, lv), +hm: T.Le(h, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +wn: Li.Went(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, h)) -> Paid(Fd.Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, pp, lv, w):
  +ru = {Bo.head_runs(S.h_r(e), p, c, c0, fresh, item, quick, due, 0n, fit) : Sp.Runs(S.h_r(e), item, quick, p, c, due)}
  (h, (due, (fresh, ((%Fd.set_set(xs, j, Sp.Head{fresh, item, quick, due, 0n}, Sp.Head{fresh, item, quick, due, h}) : Pu.Stand(e, None{}, _, w)
    stand_note(e, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w, j, p, c, c0, fresh, item, quick, due, 0n, h, Fd.get_set(xs, j, x, Sp.Head{fresh, item, quick, due, 0n}, gx), gp, gc, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), item, quick, p, c, due, ru)),
      ((Bo.head_belt(S.h_r(e), p, c, c0, fresh, item, quick, due, 0n, fit), free_under(Sp.r_cap(S.h_r(e)), item, h, free)), (ru,
        Li.line_turn(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, h, Dr.rear(due), Sp.togo(fresh, Dr.rear(due)), far_now(S.h_r(e), item, quick, p, c, due, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), far, ru), ca,
          soon(S.h_r(e), item, quick, p, c, due, fresh, Fd.awake(j, fresh, item, quick, due, 0n, c, Se.todo_of(w), Se.done_of(w), dn, q), ru), wn))), q, st)), (hm, (wn, (cv, (ma, (dn, fu)))))))))

def went_most(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, w: Li.Went(g, owed, q, k, h)) -> T.Le(h, Nat.mul(5n, q)):
  (a, b) = w
  a

def paid_three(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +w: B.Work, +due: Dr.Due, +fresh: Bool, +k: Nat, +c: B.Cell, +c0: B.Cell, +pp: Nat, +lv: Nat, +h: Nat, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, Fd.many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +far: T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(4n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Head{fresh, item, quick, due, 0n}, c, c0), +q: Sp.Queue(j, Sp.Head{fresh, item, quick, due, 0n}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w)), +cv: Arr.Covered(h, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, lv), +wn: Li.Went(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, h)) -> Paid(Fd.Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, pp, lv, w):
  paid_note(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, w, due, fresh, k, c, c0, pp, lv, h, gears, long, gx, gp, ev, so, most, gap, way, st, ca, ma, dn, fu, far, free, gc, g3, fit, q, cv, went_most(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, h, wn), wn)

def paid_two(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +w: B.Work, +due: Dr.Due, +fresh: Bool, +k: Nat, +c: B.Cell, +c0: B.Cell, +pp: Nat, +lv: Nat, +h: Nat, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, Fd.many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +far: T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(4n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Head{fresh, item, quick, due, 0n}, c, c0), +q: Sp.Queue(j, Sp.Head{fresh, item, quick, due, 0n}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w)), +cv: Arr.Covered(h, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, lv), ar: Arr.Arrival(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, h, T.Le(1n+Sp.room(quick, False{}), Dr.rear(due)))) -> Paid(Fd.Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, pp, lv, w):
  paid_three(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, w, due, fresh, k, c, c0, pp, lv, h, gears, long, gx, gp, ev, so, most, gap, way, st, ca, ma, dn, fu, far, free, gc, g3, fit, q, cv, Li.line_went(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, h, Dr.rear(due), ca, ar))

def paid_line(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +w: B.Work, +due: Dr.Due, +fresh: Bool, +k: Nat, +c: B.Cell, +c0: B.Cell, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +rest: Nat, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, Fd.many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +qp: T.Le(1n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n)), +was: T.Le(dd, pp), +low: T.Le(Dt.debt(rest, n, pp, came, dd), pp), +far: T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(4n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Head{fresh, item, quick, due, 0n}, c, c0), +q: Sp.Queue(j, Sp.Head{fresh, item, quick, due, 0n}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w)),
  cr: Dt.Credited(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, 1n+pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd)), T.Le(1n+Sp.room(quick, False{}), Dr.rear(due)))) -> Paid(Fd.Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd)), w):
  (+h, cx) = cr
  (ar, cv) = cx
  paid_two(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, w, due, fresh, k, c, c0, pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd)), h, gears, long, gx, gp, ev, so, most, gap, way, st, ca, ma, dn, fu, far, free, gc, g3, fit, q, cv, ar)

def paid_end(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +w: B.Work, +due: Dr.Due, +fresh: Bool, +k: Nat, +c: B.Cell, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +rest: Nat, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +ru: Sp.Runs(S.h_r(e), item, quick, p, c, due), +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>},
  end: Either<&2, &2, T.Le(1n+rest, 1n), {B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w) == None{} : Maybe<&2, B.Work>}>, va: Mo.Valves(S.h_parts(e), B.cells_of(w))) -> T.Le(1n+rest, 1n) | T.Le(1n+Sp.room(quick, False{}), Dr.rear(due)):
  match end:
    case Inl{h}:
      Inl{h}
    case Inr{+h}:
      Inr{refused_is(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, w, due, fresh, c, B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w), gears, long, gx, gp, ev, so, most, gap, way, gc, ru, h, Mo.give_is(S.h_parts(e), t, entry, dir, B.supply(back), item, w, va))}

def sum_ones(+r: Nat, +k: Nat, +a: Nat, +e: {Nat.add(r, Nat.mul(k, 1n)) == a : Nat}) -> {Nat.add(r, k) == a : Nat}:
  %A.mul_one(k) : {Nat.add(r, _) == a : Nat}
  e

def paid_found(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +w: B.Work, +due: Dr.Due, +fresh: Bool, +k: Nat, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +rest: Nat, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, Fd.many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +qp: T.Le(1n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n)), +was: T.Le(dd, pp), +low: T.Le(Dt.debt(rest, n, pp, came, dd), pp), +far: T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(4n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +sum: {Nat.add(rest, Nat.mul(k, 1n)) == Nat.add(M.ones(came), l) : Nat}, +end: Either<&2, &2, T.Le(1n+rest, 1n), {B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w) == None{} : Maybe<&2, B.Work>}>,
  fo: Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Head{fresh, item, quick, due, 0n}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Paid(Fd.Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd)), w):
  (+p1, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, g3) = g23
  (+fit1, q) = r4
  +fit = {(%De.same_part(S.h_parts(e), j, p1, p, g1, gp) : Sp.Fit(S.h_r(e), _, Sp.Head{fresh, item, quick, due, 0n}, c, c0)
    fit1) : Sp.Fit(S.h_r(e), p, Sp.Head{fresh, item, quick, due, 0n}, c, c0)}
  +ru = {Bo.head_runs(S.h_r(e), p, c, c0, fresh, item, quick, due, 0n, fit) : Sp.Runs(S.h_r(e), item, quick, p, c, due)}
  paid_line(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, w, due, fresh, k, c, c0, came, n, pp, l, dd, rest, gears, long, gx, gp, ev, so, most, gap, way, st, ca, ma, dn, fu, qp, cov, inn, was, low, far, free, g2, g3, fit, q,
    Dt.credit_on(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, n, pp, l, dd, came, rest, T.Le(1n+Sp.room(quick, False{}), Dr.rear(due)), qp, cov, inn, was, low, sum_ones(rest, k, Nat.add(M.ones(came), l), sum),
      paid_end(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, w, due, fresh, k, c, came, n, pp, l, dd, rest, gears, long, gx, gp, ev, so, most, gap, way, ru, g2, end, S.b_valves(e, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), B.cells_of(w), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w, st)))))

def paid_own(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +rest: Nat, +due: Dr.Due, +fresh: Bool, +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, Fd.many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +qp: T.Le(1n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n)), +was: T.Le(dd, pp), +low: T.Le(Dt.debt(rest, n, pp, came, dd), pp), +far: T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(4n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +sum: {Nat.add(rest, Nat.mul(k, 1n)) == Nat.add(M.ones(came), l) : Nat}, +end: Either<&2, &2, T.Le(1n+rest, 1n), {B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w) == None{} : Maybe<&2, B.Work>}>, own: Fd.Way(Fd.Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top})) -> Paid(Fd.Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd)), w):
  (+gears, s1) = own
  (+long, s2) = s1
  (+gx, s3) = s2
  (+gp, s4) = s3
  (+ev, s5) = s4
  (+so, s6) = s5
  (+most, s7) = s6
  (+gap, way) = s7
  paid_found(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, w, due, fresh, k, came, n, pp, l, dd, rest, gears, long, gx, gp, ev, so, most, gap, way, st, ca, ma, dn, fu, qp, cov, inn, was, low, far, free, sum, end, Fi.found(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w, j, Sp.Head{fresh, item, quick, due, 0n}, Fd.get_set(xs, j, x, Sp.Head{fresh, item, quick, due, 0n}, gx), st))

def paid_fed(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +rest: Nat, +qp: T.Le(1n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n)), +was: T.Le(dd, pp), +low: T.Le(Dt.debt(rest, n, pp, came, dd), pp), +far: T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(4n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +sum: {Nat.add(rest, Nat.mul(k, 1n)) == Nat.add(M.ones(came), l) : Nat}, +end: Either<&2, &2, T.Le(1n+rest, 1n), {B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w) == None{} : Maybe<&2, B.Work>}>, h: Fd.Fed(Fd.Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, w)) -> Paid(Fd.Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd)), w):
  (set, h1) = h
  (+due, h2) = h1
  (+fresh, h3) = h2
  (+st, h4) = h3
  (+ca, h5) = h4
  (+ma, h6) = h5
  (+dn, fu) = h6
  paid_own(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, came, n, pp, l, dd, rest, due, fresh, st, ca, ma, dn, fu, qp, cov, inn, was, low, far, free, sum, end, set)

# What an inlet leaves behind. came: an item came in this tick, l: those that
# waited, dd: the part of the next one that the supply still owes.
law paid_is:
  for +e: S.Hall
  for +t: B.Tick
  for +xs: +List<Sp.Spot>
  for +x: Sp.Spot
  for +j: Nat
  for +p: B.Part
  for +item: M.Item
  for +quick: Bool
  for +entry: Maybe<&2, Nat>
  for +dir: Game.Rot
  for +back: Nat
  for +z: Pu.Sizes
  for +g: Nat
  for +top: Nat
  for +k: Nat
  for +w: B.Work
  for +came: Bool
  for +n: Nat
  for +pp: Nat
  for +l: Nat
  for +dd: Nat
  for +rest: Nat
  for +qp: T.Le(1n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))
  for +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd))
  for +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n))
  for +was: T.Le(dd, pp)
  for +low: T.Le(Dt.debt(rest, n, pp, came, dd), pp)
  for +far: T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(4n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))))
  for +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}
  for h: Fl.Filled(~Fd.Dock, ~(d => k => w => Fd.Fed(d, k, w)), ~(d => Fd.site(d)), Fd.Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, 1n, Nat.add(M.ones(came), l), B.Fill{rest, k, w})
  Paid(Fd.Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd)), w)

def paid_is(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, came, n, pp, l, dd, rest, qp, cov, inn, was, low, far, free, h):
  (fe, h1) = h
  (sum, end) = h1
  paid_fed(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, came, n, pp, l, dd, rest, qp, cov, inn, was, low, far, free, sum, end, fe)
