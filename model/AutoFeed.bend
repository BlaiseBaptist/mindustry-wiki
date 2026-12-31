import Base
import ./Arith.bend as A
import ./AutoBoard.bend as Bo
import ./AutoDoor.bend as D
import ./AutoDrop.bend as De
import ./AutoFill.bend as Fl
import ./AutoFire.bend as Fi
import ./AutoFuel.bend as Fu
import ./AutoGoes.bend as Go
import ./AutoLine.bend as Li
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# One item from outside goes on the head of its line, or the head says no
# because its last item is still near the start.

def many_of(x: Sp.Spot) -> Nat:
  match x:
    case Sp.Head{fresh, item, quick, due, h}:
      Dr.many(due)
    case o:
      0n

# The print before the feed: its blocks xs, the head x at j, its credit g.
type Dock is Data:
  Dock{e: S.Hall, t: B.Tick, xs: +List<Sp.Spot>, x: Sp.Spot, j: Nat, p: B.Part, item: M.Item, quick: Bool, entry: Maybe<&2, Nat>, dir: Game.Rot, back: Nat, z: Pu.Sizes, g: Nat, top: Nat}

def site(d: Dock) -> Dr.Site:
  match d:
    case Dock{+e, +t, +xs, +x, +j, +p, +item, +quick, +entry, +dir, +back, +z, +g, +top}:
      Dr.Site{S.h_parts(e), t, back, entry, dir, item}

# What is checked of the way in, and of the line.
def Way(d: Dock) -> Data:
  match d:
    case Dock{+e, +t, +xs, +x, +j, +p, +item, +quick, +entry, +dir, +back, +z, +g, +top}:
      M.Both(Pu.Gears(S.h_r(e), z), M.Both(Bo.Long(S.h_r(e), item, quick), M.Both({List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, M.Both({List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, M.Both(M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), M.Both(M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), M.Both(T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), M.Both(T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))))))))))

# After k items. The head's own entry holds no credit; the true one is beside it.
def Fed(d: Dock, +k: Nat, +w: B.Work) -> Data:
  match d:
    case Dock{+e, +t, +xs, +x, +j, +p, +item, +quick, +entry, +dir, +back, +z, +g, +top}:
      M.Both(Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}), Sigma<&2, &2, Dr.Due, +due => Sigma<&2, &2, Bool, +fresh => M.Both(Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), M.Both(Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), M.Both({Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, M.Both({Se.done_of(w) == Nil{} : +List<Nat>}, Pu.Fuel(Nat.mul(3n, top), top, w)))))>>)

def due_few(due: Dr.Due) -> T.Le(Dr.many(due), 3n):
  match due:
    case Dr.D0{}:
      {==}
    case Dr.D1{a}:
      {==}
    case Dr.D2{a, b}:
      {==}
    case Dr.D3{a, b, c}:
      {==}

def fed_few(d: Dock, +k: Nat, +w: B.Work, h: Fed(d, k, w)) -> T.Le(k, 3n):
  match d:
    case Dock{+e, +t, +xs, +x, +j, +p, +item, +quick, +entry, +dir, +back, +z, +g, +top}:
      (a, h1) = h
      (+due, h2) = h1
      (+fresh, h3) = h2
      (st, h4) = h3
      (ca, h5) = h4
      (ma, h6) = h5
      A.le_trans(k, Dr.many(due), 3n, (%Equal.sym(Nat, Dr.many(due), Nat.add(k, many_of(x)), ma) : T.Le(k, _)
        A.le_add_r(k, many_of(x))), due_few(due))

# ---- Lists ----

def get_set(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +y: Sp.Spot, +h: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}) -> {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, y), j) == Some{y} : Maybe<&2, Sp.Spot>}:
  match xs j:
    case Nil{} j2:
      Empty.absurd({List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, Nil{}, j2, y), j2) == Some{y} : Maybe<&2, Sp.Spot>}, Su.none_no(~Sp.Spot, x, h))
    case Con{+a, +r} 0n:
      {==}
    case Con{+a, +r} 1n++m:
      get_set(r, m, x, y, h)

def set_set(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +y: Sp.Spot) -> {List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, x), j, y) == List.set(&2, Sp.Spot, xs, j, y) : +List<Sp.Spot>}:
  match xs j:
    case Nil{} j2:
      {==}
    case Con{+a, +r} 0n:
      {==}
    case Con{+a, +r} 1n++m:
      Equal.cong(+List<Sp.Spot>, +List<Sp.Spot>, s => a <> s, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, r, m, x), m, y), List.set(&2, Sp.Spot, r, m, y), set_set(r, m, x, y))

# ---- The updates left ----

def fuel_go(+top: Nat, +t: Nat, +d: Nat, +x: Nat, +b: T.Le(Nat.add(Nat.add(t, d), x), top)) -> M.Both(T.Le(Nat.add(Nat.mul(3n, t), Nat.mul(2n, x)), Nat.mul(3n, top)), T.Le(Nat.add(Nat.add(t, d), x), top)):
  (T.lin(T.Claim{T.Plus{T.Times{3n, T.V{1n}}, T.Times{2n, T.V{3n}}}, T.Times{3n, T.V{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{0n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{0n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{0n}}], [top, t, d, x], (b, (b, (b, Unit{}))), {==}), b)

def fuel_all(+n: Nat, +top: Nat, w: B.Work, h: Pu.Fuel(n, top, w)) -> Pu.Fuel(Nat.mul(3n, top), top, w):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      (+a, b) = h
      fuel_go(top, M.len(todo), M.len(done), S.naps(cells), b)

def done_put(+j: Nat, +c: B.Cell, +woke: Bool, w: B.Work) -> {Se.done_of(B.put(j, c, woke, w)) == Se.done_of(w) : +List<Nat>}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def done_cells(+ds: +List<B.Cell>, w: B.Work) -> {Se.done_of(Mo.recell(w, ds)) == Se.done_of(w) : +List<Nat>}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

# Nothing is done yet, so a belt that isn't due sleeps.
def awake_go(fresh: Bool, nap: Bool, +h: {0n == M.ones(True{} && (Bool.not(fresh) && Bool.not(nap))) : Nat}) -> {fresh || nap == True{} : Bool}:
  match fresh nap:
    case True{} n:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      Empty.absurd({False{} == True{} : Bool}, A.false_true(A.le_of_eq(1n, 0n, Equal.sym(Nat, 0n, 1n, h))))

def awake(+j: Nat, +fresh: Bool, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +c: B.Cell, +todo: +List<Nat>, +done: +List<Nat>, +dn: {done == Nil{} : +List<Nat>}, h: Sp.Queue(j, Sp.Head{fresh, item, quick, due, g}, c, todo, done)) -> {fresh || B.cell_asleep(c) == True{} : Bool}:
  (a, h1) = h
  (+b, n) = h1
  awake_go(fresh, B.cell_asleep(c), (%dn : {L.count(_, j) == M.ones(True{} && (Bool.not(fresh) && Bool.not(B.cell_asleep(c)))) : Nat}
    b))

# ---- An item gets in ----

def behind_is(w: Maybe<&2, Bool>, +h: M.Yes(Pl.behind(w))) -> {w == Some{False{}} : Maybe<&2, Bool>}:
  match w:
    case None{}:
      Empty.absurd({None{} == Some{False{}} : Maybe<&2, Bool>}, M.clash(h))
    case Some{False{}}:
      {==}
    case Some{True{}}:
      Empty.absurd({Some{True{}} == Some{False{}} : Maybe<&2, Bool>}, M.clash(h))

def in_make(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +set: Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}), +due: Dr.Due, +fresh: Bool, +c: B.Cell, +du: Dr.Due, +out: B.Work,
  +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), j, Sp.Head{fresh || B.cell_asleep(c), item, quick, du, 0n}), out), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 1n+k, Dr.rear(du)), +ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +mn: {Dr.many(du) == 1n+Dr.many(due) : Nat}, +dn: {Se.done_of(out) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, out)) -> Fed(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, 1n+k, out):
  (set, (du, (fresh || B.cell_asleep(c), ((%set_set(xs, j, Sp.Head{fresh, item, quick, due, 0n}, Sp.Head{fresh || B.cell_asleep(c), item, quick, du, 0n}) : Pu.Stand(e, None{}, _, out)
    st), (ca, (Equal.trans(Nat, Dr.many(du), 1n+Dr.many(due), 1n+Nat.add(k, many_of(x)), mn, Equal.cong(Nat, Nat, y => 1n+y, Dr.many(due), Nat.add(k, many_of(x)), ma)), (dn, fu)))))))

def in_seen(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +f: B.From, +way0: Game.Rot, +set: Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}), +due: Dr.Due, +fresh: Bool, +c: B.Cell, +c0: B.Cell, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w),
  +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +go: M.Yes(Mo.taker(Some{p}, Some{c}, way0, f, item)), +wy: {Pl.door_way(Mo.Door{Some{j}, way0, f, Some{p}}) == Some{False{}} : Maybe<&2, Bool>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Head{fresh, item, quick, due, 0n}, c, c0), he: Bo.Headed(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), j, item, quick, fresh, due, c, Mo.land(Mo.Door{Some{j}, way0, f, Some{p}}, item, t, w)),
  bo: De.Boarded(S.h_r(e), w, j, way0, f, item, t, quick, p, c, due, False{})) -> Fed(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, 1n+k, Mo.land(Mo.Door{Some{j}, way0, f, Some{p}}, item, t, w)):
  (+s1, he1) = he
  (+mn, gr) = he1
  (+next, b1) = bo
  (+land, grew) = b1
  +du = {En.added(due, Sp.apart(quick), Pu.path(False{}, quick)) : Dr.Due}
  +out = {Mo.land(Mo.Door{Some{j}, way0, f, Some{p}}, item, t, w) : B.Work}
  +d = {B.Belt{next, Sp.low_of(c), 0n} : B.Cell}
  in_make(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, set, due, fresh, c, du, out, s1,
    Li.calm_in(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Sp.apart(quick), Pu.path(False{}, quick), Dr.rear(due), Dr.rear(du), most, gap, way, ca, gr), ma, mn,
    (%Equal.sym(B.Work, out, B.put(j, d, B.cell_asleep(c), w), land) : {Se.done_of(_) == Nil{} : +List<Nat>}
      Equal.trans(+List<Nat>, Se.done_of(B.put(j, d, B.cell_asleep(c), w)), Se.done_of(w), Nil{}, done_put(j, d, B.cell_asleep(c), w), dn)),
    (%Equal.sym(B.Work, out, B.put(j, d, B.cell_asleep(c), w), land) : Pu.Fuel(Nat.mul(3n, top), top, _)
      fuel_all(1n+Nat.mul(3n, top), top, B.put(j, d, B.cell_asleep(c), w), Fu.fuel_put(Nat.mul(3n, top), top, w, j, c, d, gc, {==}, fu))))

def in_found(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +f: B.From, +way0: Game.Rot, +part: Maybe<&2, B.Part>, +set: Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}), +due: Dr.Due, +fresh: Bool, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w),
  +he: {List.get(&2, B.Part, S.h_parts(e), j) == part : Maybe<&2, B.Part>}, +go: M.Yes(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), j), way0, f, item)), +wy: {Pl.door_way(Mo.Door{Some{j}, way0, f, part}) == Some{False{}} : Maybe<&2, Bool>},
  fo: Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Head{fresh, item, quick, due, 0n}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Fed(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, 1n+k, Mo.land(Mo.Door{Some{j}, way0, f, part}, item, t, w)):
  (+p1, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, g3) = g23
  (+fit1, q) = r4
  +fit = {(%De.same_part(S.h_parts(e), j, p1, p, g1, gp) : Sp.Fit(S.h_r(e), _, Sp.Head{fresh, item, quick, due, 0n}, c, c0)
    fit1) : Sp.Fit(S.h_r(e), p, Sp.Head{fresh, item, quick, due, 0n}, c, c0)}
  +hp = {Equal.trans(Maybe<&2, B.Part>, part, List.get(&2, B.Part, S.h_parts(e), j), Some{p}, Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), j), part, he), gp) : {part == Some{p} : Maybe<&2, B.Part>}}
  +wy2 = {(%hp : {Pl.door_way(Mo.Door{Some{j}, way0, f, _}) == Some{False{}} : Maybe<&2, Bool>}
    wy) : {Pl.door_way(Mo.Door{Some{j}, way0, f, Some{p}}) == Some{False{}} : Maybe<&2, Bool>}}
  +go2 = {(%g2 : M.Yes(Mo.taker(Some{p}, _, way0, f, item))
    %hp : M.Yes(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), j), way0, f, item))
    go) : M.Yes(Mo.taker(Some{p}, Some{c}, way0, f, item))}
  %Equal.sym(Maybe<&2, B.Part>, part, Some{p}, hp) : Fed(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, 1n+k, Mo.land(Mo.Door{Some{j}, way0, f, _}, item, t, w))
  in_seen(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, f, way0, set, due, fresh, c, c0, gears, long, gx, gp, ev, so, most, gap, way, st, ca, ma, dn, fu, g2, go2, wy2, fit,
    Bo.head_is(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w, j, way0, f, item, t, p, c, fresh, quick, due, 0n, z, gears, long, get_set(xs, j, x, Sp.Head{fresh, item, quick, due, 0n}, gx), gp, g2, wy2, go2, st),
    De.boarded_is(S.h_r(e), w, j, way0, f, item, t, quick, p, c, due, False{}, z, gears, Bo.head_runs(S.h_r(e), p, c, c0, fresh, item, quick, due, 0n, fit), wy2, g2, go2))

def in_door(to: Maybe<&2, Nat>, +e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +f: B.From, +way0: Game.Rot, +part: Maybe<&2, B.Part>, +set: Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}), +due: Dr.Due, +fresh: Bool, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w),
  +he: {B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}, +go: M.Yes(Mo.taker(part, B.cell_at(B.cells_of(w), to), way0, f, item)), +pa: M.Yes(B.is_place(to, j) && Pl.behind(Pl.door_way(Mo.Door{to, way0, f, part})))) -> Fed(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, 1n+k, Mo.land(Mo.Door{to, way0, f, part}, item, t, w)):
  match to:
    case None{}:
      Empty.absurd(Fed(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, 1n+k, Mo.land(Mo.Door{None{}, way0, f, part}, item, t, w)), M.clash(pa))
    case Some{+i}:
      +ij = {A.eq_of_is_eq(i, j, M.left(Nat.is_eq(i, j), Pl.behind(Pl.door_way(Mo.Door{Some{i}, way0, f, part})), pa)) : {i == j : Nat}}
      %Equal.sym(Nat, i, j, ij) : Fed(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, 1n+k, Mo.land(Mo.Door{Some{_}, way0, f, part}, item, t, w))
      in_found(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, f, way0, part, set, due, fresh, gears, long, gx, gp, ev, so, most, gap, way, st, ca, ma, dn, fu,
        (%ij : {List.get(&2, B.Part, S.h_parts(e), _) == part : Maybe<&2, B.Part>}
          he), (%ij : M.Yes(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), _), way0, f, item))
          go), behind_is(Pl.door_way(Mo.Door{Some{j}, way0, f, part}), (%ij : M.Yes(Pl.behind(Pl.door_way(Mo.Door{Some{_}, way0, f, part})))
          M.right(Nat.is_eq(i, j), Pl.behind(Pl.door_way(Mo.Door{Some{i}, way0, f, part})), pa))),
        Fi.found(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w, j, Sp.Head{fresh, item, quick, due, 0n}, get_set(xs, j, x, Sp.Head{fresh, item, quick, due, 0n}, gx), st))

def in_new(d: Mo.Door, +e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +ds: +List<B.Cell>, +set: Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}), +due: Dr.Due, +fresh: Bool, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), Mo.recell(w, ds)), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +dn: {Se.done_of(Mo.recell(w, ds)) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, Mo.recell(w, ds)),
  +re: Mo.Real(S.h_parts(e), [d]), +tk: M.Yes(Mo.takes(B.cells_of(Mo.recell(w, ds)), item, d)), +pa: M.Yes(Pl.passes(Pl.Feeds{j, item}, d))) -> Fed(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, 1n+k, Mo.land(d, item, t, Mo.recell(w, ds))):
  match d:
    case Mo.Door{+to, +way0, +f, +part}:
      +o = {M.fst(Mo.Here(S.h_parts(e), to, part), Unit, re) : Mo.Here(S.h_parts(e), to, part)}
      +he = {M.fst({B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}, M.Yes(Mo.plain(part)), o) : {B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}}
      in_door(to, e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, Mo.recell(w, ds), f, way0, part, set, due, fresh, gears, long, gx, gp, ev, so, most, gap, way, st, ca, ma, dn, fu, he, tk,
        Go.not_dead(D.dead_part(part, way0, f, item), B.is_place(to, j) && Pl.behind(Pl.door_way(Mo.Door{to, way0, f, part})), pa,
          q => A.true_false(Equal.trans(Bool, True{}, Mo.taker(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), way0, f, item), False{}, Equal.sym(Bool, Mo.taker(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), way0, f, item), True{}, tk), D.dead_shut(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), way0, f, item, q)))))

def in_go(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +out: B.Work, +set: Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}), +due: Dr.Due, +fresh: Bool, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w),
  +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds), +tk: M.Yes(Mo.takes(B.cells_of(w), item, d)), +eq: {out == Mo.land(d, item, t, Mo.recell(w, ds)) : B.Work},
  both: M.Both(Mo.Real(S.h_parts(e), [d]), M.Yes(Pl.passes(Pl.Feeds{j, item}, d)))) -> Fed(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, 1n+k, out):
  (+r1, +pa) = both
  %Equal.sym(B.Work, out, Mo.land(d, item, t, Mo.recell(w, ds)), eq) : Fed(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, 1n+k, _)
  in_new(d, e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, ds, set, due, fresh, gears, long, gx, gp, ev, so, most, gap, way, Fu.stand_flip(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w, ds, fl, st), ca, ma,
    Equal.trans(+List<Nat>, Se.done_of(Mo.recell(w, ds)), Se.done_of(w), Nil{}, done_cells(ds, w), dn), Fu.fuel_flip(Nat.mul(3n, top), top, S.h_parts(e), w, ds, fl, fu), r1,
    (%Equal.sym(+List<B.Cell>, B.cells_of(Mo.recell(w, ds)), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, item, d))
      Go.door_in(d, S.h_parts(e), B.cells_of(w), ds, item, fl, r1, tk)), pa)

def in_got(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +got: Maybe<&2, B.Work>, +set: Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}), +due: Dr.Due, +fresh: Bool, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w),
  gv: Mo.Given(S.h_parts(e), t, item, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item), w, got)) -> Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, got):
  match gv:
    case Inl{h}:
      (none, any) = h
      Inl{none}
    case Inr{h}:
      (+out, h1) = h
      (some, l) = h1
      (+ds, l1) = l
      (+d, l2) = l1
      (+fl, l3) = l2
      (in, l4) = l3
      (tk, eq) = l4
      Inr{(out, (some, in_go(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, ds, d, out, set, due, fresh, gears, long, gx, gp, ev, so, most, gap, way, st, ca, ma, dn, fu, fl, tk, eq,
        Go.in_both(Pl.Feeds{j, item}, S.h_parts(e), Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item), d, Mo.outs_real(3n, B.part_at(S.h_parts(e), entry), S.h_parts(e), entry, dir, B.supply(back), item, {==}), ev, in))))}

def enter_by(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +set: Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}), +due: Dr.Due, +fresh: Bool, +gears: Pu.Gears(S.h_r(e), z), +long: Bo.Long(S.h_r(e), item, quick), +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +so: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +most: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +gap: T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +way: T.Le(Nat.mul(Li.wait(1n+Pu.path(False{}, quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w)) ->
    Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w)):
  in_got(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w), set, due, fresh, gears, long, gx, gp, ev, so, most, gap, way, st, ca, ma, dn, fu,
    Mo.give_is(S.h_parts(e), t, entry, dir, B.supply(back), item, w, S.b_valves(e, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), B.cells_of(w), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w, st))))

def enter_own(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +set: Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}), +due: Dr.Due, +fresh: Bool, +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), own: Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top})) -> Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w)):
  (+gears, s1) = own
  (+long, s2) = s1
  (+gx, s3) = s2
  (+gp, s4) = s3
  (+ev, s5) = s4
  (+so, s6) = s5
  (+most, s7) = s6
  (+gap, way) = s7
  enter_by(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, set, due, fresh, gears, long, gx, gp, ev, so, most, gap, way, st, ca, ma, dn, fu)

def enter_set(+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +x: Sp.Spot, +j: Nat, +p: B.Part, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +z: Pu.Sizes, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +set: Way(Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}), +due: Dr.Due, +fresh: Bool, +st: Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fresh, item, quick, due, 0n}), w), +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), k, Dr.rear(due)), +ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w)) -> Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), Dock{e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top}, k, B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w)):
  enter_own(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, set, due, fresh, st, ca, ma, dn, fu, set)

def enter_in(d: Dock, +k: Nat, +w: B.Work, h: Fed(d, k, w)) -> Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), d, k, B.give(Dr.parts_of(site(d)), Dr.tick_of(site(d)), Dr.front_of(site(d)), Dr.rot_of(site(d)), Dr.giver(site(d)), Dr.item_of(site(d)), w)):
  match d:
    case Dock{+e, +t, +xs, +x, +j, +p, +item, +quick, +entry, +dir, +back, +z, +g, +top}:
      (+set, h1) = h
      (+due, h2) = h1
      (+fresh, h3) = h2
      (+st, h4) = h3
      (+ca, h5) = h4
      (+ma, h6) = h5
      (+dn, fu) = h6
      enter_set(e, t, xs, x, j, p, item, quick, entry, dir, back, z, g, top, k, w, set, due, fresh, st, ca, ma, dn, fu)

def enter(+d: Dock, +k: Nat, +w: B.Work, +h: Fed(d, k, w)) -> M.Both(T.Le(k, 3n), Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), d, k, B.give(Dr.parts_of(site(d)), Dr.tick_of(site(d)), Dr.front_of(site(d)), Dr.rot_of(site(d)), Dr.giver(site(d)), Dr.item_of(site(d)), w))):
  (fed_few(d, k, w, h), enter_in(d, k, w, h))

# All that an inlet gives in one tick, level units waiting.
law feed_is:
  for +d: Dock
  for +unit: Nat
  for +level: Nat
  for +w: B.Work
  for +h: Fed(d, 0n, w)
  Fl.Filled(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), d, unit, level,
    B.fill.go(6n, Dr.parts_of(site(d)), Dr.tick_of(site(d)), Dr.front_of(site(d)), Dr.rot_of(site(d)), Dr.me_of(site(d)), unit, Dr.item_of(site(d)), B.Fill{level, 0n, w}))

def feed_is(d, unit, level, w, h):
  Fl.fill_is(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), ~enter, 6n, d, unit, level, level, 0n, w, h, A.add_zero(level), {==})
