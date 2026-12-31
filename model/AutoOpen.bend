import Base
import ./Arith.bend as A
import ./AutoDrop.bend as De
import ./AutoFire.bend as Fi
import ./AutoGoes.bend as Go
import ./AutoLand.bend as La
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoStow.bend as Sw
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Stock.bend as St
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# An outlet that should be open takes the silicon.

# An empty belt never refuses.
def one_is(+o: Nat, +a: Nat, +f: Nat, +short: T.Le(Nat.add(a, f), o), +low: T.Le(1n+o, f)) -> Empty:
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{1n}}], [a, f, o], (short, (low, Unit{})), {==}))

def one_of(+r: Sp.Rule, +z: Pu.Sizes, +quick: Bool, h: Pu.Gear(r, z, quick)) -> {M.one() == Sp.r_o(r) : U32}:
  (a, b) = h
  (c, d) = a
  (x, y) = c
  (q, w) = x
  q

def empty_shut(+r: Sp.Rule, +quick: Bool, +side: Bool, +z: Pu.Sizes, +g: Pu.Gears(r, z), k: T.Le(1n+T.val(Sp.r_o(r)), T.val(Pu.z_free(z, side))) | T.Le(3n, 0n)) -> Empty:
  match k:
    case Inl{+x}:
      one_is(T.val(Sp.r_o(r)), Nat.mul(Sp.room(quick, side), Sp.r_v(r, quick)), T.val(Pu.z_free(z, side)), Pu.room_at(side, quick, r, z, Pu.gear_at(quick, r, z, g)), x)
    case Inr{x}:
      A.false_true(x)

def low_empty(load: M.Load, +o: U32, +v: Nat, +c: Nat, +it: M.Item, +eo: {M.one() == o : U32}, +row: Dr.Row(o, v, c, it, Dr.D0{}, load)) -> {Dr.lowest(load) == o : U32}:
  match load:
    case M.Empty{}:
      eo
    case M.One{+a, +p}:
      Empty.absurd({Dr.lowest(M.One{a, p}) == o : U32}, row)
    case M.Two{+a, +p, +b, +q}:
      Empty.absurd({Dr.lowest(M.Two{a, p, b, q}) == o : U32}, row)
    case M.Three{+a, +p, +b, +q, +c1, +r}:
      Empty.absurd({Dr.lowest(M.Three{a, p, b, q, c1, r}) == o : U32}, row)

def empty_runs(+r: Sp.Rule, +quick: Bool, +p: B.Part, +c: B.Cell, +side: Bool, +z: Pu.Sizes, +g: Pu.Gears(r, z), +shut: La.Shut(Sp.load_of(c), Sp.low_of(c), side), h: Sp.Runs(r, M.Silicon{}, quick, p, c, Dr.D0{})) -> Empty:
  (a, x1) = h
  (b, x2) = x1
  (+row, x3) = x2
  (tall, x4) = x3
  (+lw, x5) = x4
  +el = {low_empty(Sp.load_of(c), Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), M.Silicon{}, one_of(r, z, quick, Pu.gear_at(quick, r, z, g)), row) : {Dr.lowest(Sp.load_of(c)) == Sp.r_o(r) : U32}}
  empty_shut(r, quick, side, z, g, (%el : T.Le(1n+T.val(_), T.val(Pu.z_free(z, side))) | T.Le(3n, 0n)
    Pu.shut_why(r, quick, z, Sp.load_of(c), Sp.low_of(c), side, Dr.D0{}, M.Silicon{}, M.fst(Pu.Named(z), M.Both(Pu.Gear(r, z, True{}), Pu.Gear(r, z, False{})), g), row, lw, shut)))

# A belt refuses only if its last item is still near the start.
def rear_shut(+r: Sp.Rule, +quick: Bool, +p: B.Part, +c: B.Cell, due: Dr.Due, +side: Bool, +z: Pu.Sizes, +g: Pu.Gears(r, z), +ru: Sp.Runs(r, M.Silicon{}, quick, p, c, due), +shut: La.Shut(Sp.load_of(c), Sp.low_of(c), side)) -> T.Le(1n+Sp.room(quick, side), Dr.rear(due)):
  match due:
    case Dr.D0{}:
      Empty.absurd(T.Le(1n+Sp.room(quick, side), 0n), empty_runs(r, quick, p, c, side, z, g, shut, ru))
    case Dr.D1{+a}:
      Pu.full_is(r, M.Silicon{}, quick, p, c, Dr.D1{a}, side, z, g, {==}, ru, shut)
    case Dr.D2{+a, +b}:
      Pu.full_is(r, M.Silicon{}, quick, p, c, Dr.D2{a, b}, side, z, g, {==}, ru, shut)
    case Dr.D3{+a, +b, +d}:
      Pu.full_is(r, M.Silicon{}, quick, p, c, Dr.D3{a, b, d}, side, z, g, {==}, ru, shut)

# The way in from behind has the most room.
def room_side(quick: Bool, side: Bool) -> T.Le(Sp.room(quick, side), Sp.room(quick, False{})):
  match quick side:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def too_far(+rear: Nat, +a: Nat, +b: Nat, +f: Nat, +t: T.Le(1n+rear, Nat.add(Nat.add(a, 0n), f)), +one: T.Le(f, 1n), +ab: T.Le(a, b), +far: T.Le(1n+b, rear)) -> Empty:
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{0n}}], [rear, a, b, f], (t, (one, (ab, (far, Unit{})))), {==}))

def ones_one(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def late_rear(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, h: Sp.Fit(r, p, Sp.Drain{fresh, quick, side, due, 0n}, c, c0)) -> T.Le(1n+Dr.rear(due), Nat.add(Nat.add(Sp.room(quick, side), 0n), M.ones(fresh))):
  (nm, h1) = h
  (ru, h2) = h1
  (ti, re) = h2
  ti

def belt_shape(+r: Sp.Rule, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, h: Sp.Runs(r, M.Silicon{}, quick, p, c, due)) -> {c == Sp.belt_cell(c) : B.Cell}:
  (a, x1) = h
  (b, x2) = x1
  b

def open_way(w: Maybe<&2, Bool>, +r: Sp.Rule, +k: Nat, +dir: Game.Rot, +f: B.From, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +quick: Bool, side: Bool, +due: Dr.Due, +z: Pu.Sizes, +g: Pu.Gears(r, z), +fit: Sp.Fit(r, p, Sp.Drain{fresh, quick, side, due, 0n}, c, c0),
  +way: {Pl.door_way(Mo.Door{Some{k}, dir, f, Some{p}}) == w : Maybe<&2, Bool>}, +rd: M.Yes(Pl.ready(side, w)), +no: M.No(Mo.taker(Some{p}, Some{c}, dir, f, M.Silicon{}))) -> Empty:
  match w side:
    case None{} True{}:
      A.false_true(rd)
    case None{} False{}:
      A.false_true(rd)
    case Some{True{}} False{}:
      A.false_true(rd)
    case Some{True{}} True{}:
      +ru = {De.drain_runs(r, p, c, c0, fresh, quick, True{}, due, 0n, fit) : Sp.Runs(r, M.Silicon{}, quick, p, c, due)}
      too_far(Dr.rear(due), Sp.room(quick, True{}), Sp.room(quick, True{}), M.ones(fresh), late_rear(r, p, c, c0, fresh, quick, True{}, due, fit), ones_one(fresh), A.le_refl(Sp.room(quick, True{})),
        rear_shut(r, quick, p, c, due, True{}, z, g, ru, La.refuses_is(k, dir, f, p, c, M.Silicon{}, True{}, way, belt_shape(r, quick, p, c, due, ru), no)))
    case Some{False{}} +s:
      +ru = {De.drain_runs(r, p, c, c0, fresh, quick, s, due, 0n, fit) : Sp.Runs(r, M.Silicon{}, quick, p, c, due)}
      too_far(Dr.rear(due), Sp.room(quick, s), Sp.room(quick, False{}), M.ones(fresh), late_rear(r, p, c, c0, fresh, quick, s, due, fit), ones_one(fresh), room_side(quick, s),
        rear_shut(r, quick, p, c, due, False{}, z, g, ru, La.refuses_is(k, dir, f, p, c, M.Silicon{}, False{}, way, belt_shape(r, quick, p, c, due, ru), no)))

# ---- The door that leads there ----

def Shuts(+q: Pl.Test, +parts: +List<B.Part>, +cells: +List<B.Cell>) -> Data:
  Sigma<&2, &2, Mo.Door, +d => M.Both(Mo.Real(parts, [d]), M.Both(M.Yes(Pl.passes(q, d)), M.No(Mo.takes(cells, Pl.about(q), d))))>

def shuts_go(b: Bool, +q: Pl.Test, +parts: +List<B.Part>, +cells: +List<B.Cell>, +x: Mo.Door, -More: Bool, +is0: {Pl.passes(q, x) == b : Bool}, +re: Mo.Real(parts, [x]), +no: M.No(Mo.takes(cells, Pl.about(q), x)), +h: M.Yes(b || More), next: M.Yes(More) -> Shuts(q, parts, cells)) -> Shuts(q, parts, cells):
  match b:
    case True{}:
      (x, (re, (is0, no)))
    case False{}:
      next(h)

def shuts(es: +List<Mo.Door>, +q: Pl.Test, +parts: +List<B.Part>, +cells: +List<B.Cell>, +re: Mo.Real(parts, es), +h: M.Yes(Pl.some(q, es)), +no: M.No(Mo.any(es, cells, Pl.about(q)))) -> Shuts(q, parts, cells):
  match es:
    case Nil{}:
      Empty.absurd(Shuts(q, parts, cells), M.clash(h))
    case Con{+x, +r}:
      shuts_go(Pl.passes(q, x), q, parts, cells, x, Pl.some(q, r), {==}, Mo.real_head(parts, x, r, re), Pl.or_no_l(Mo.takes(cells, Pl.about(q), x), Mo.any(r, cells, Pl.about(q)), no), h,
        m => shuts(r, q, parts, cells, Mo.real_tail(parts, x, r, re), m, Pl.or_no_r(Mo.takes(cells, Pl.about(q), x), Mo.any(r, cells, Pl.about(q)), no)))

# Beyond one neighbour.
def shuts_way(y: B.Way, +i: Nat, +q: Pl.Test, +parts: +List<B.Part>, +cells: +List<B.Cell>, +va: Mo.Valves(parts, cells), +h: M.Yes(Pl.some(q, Pl.beyond(parts, i, Pl.about(q), y))), +no: M.No(Mo.would(parts, cells, B.plain(i), Pl.about(q), y))) -> Shuts(q, parts, cells):
  match y:
    case B.Way{+to, +dir}:
      +es = {Mo.outs(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), Pl.about(q)) : +List<Mo.Door>}
      shuts(es, q, parts, cells, Mo.outs_real(3n, B.part_at(parts, Some{to}), parts, Some{to}, dir, B.plain(i), Pl.about(q), {==}), h,
        (%Mo.accepts_is(3n, B.part_at(parts, Some{to}), B.cell_at(cells, Some{to}), parts, cells, Some{to}, dir, B.plain(i), Pl.about(q), va, Mo.sound_at(parts, cells, Some{to}, va), {==}) : M.No(_)
          no))

def shuts_or(b: Bool, -O: Bool, -A: Data, +h: M.Yes(b || O), one: M.Yes(b) -> A, next: M.Yes(O) -> A) -> A:
  match b:
    case True{}:
      one({==})
    case False{}:
      next(h)

def shuts_ways(ws: +List<B.Way>, +i: Nat, +q: Pl.Test, +parts: +List<B.Part>, +cells: +List<B.Cell>, +va: Mo.Valves(parts, cells), +h: M.Yes(Pl.some_way(ws, q, parts, i)), no: Mo.Nobody(ws, parts, cells, B.plain(i), Pl.about(q))) -> Shuts(q, parts, cells):
  match ws:
    case Nil{}:
      Empty.absurd(Shuts(q, parts, cells), M.clash(h))
    case Con{+y, +r}:
      (+n1, +n2) = no
      shuts_or(Pl.some(q, Pl.beyond(parts, i, Pl.about(q), y)), Pl.some_way(r, q, parts, i), Shuts(q, parts, cells), h, a => shuts_way(y, i, q, parts, cells, va, a, n1), b => shuts_ways(r, i, q, parts, cells, va, b, n2))

# ---- The outlet o has no room only if it said so ----

def open_found(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +o: Nat, +quick: Bool, +side: Bool, +fresh: Bool, +due: Dr.Due, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +he: {List.get(&2, B.Part, S.h_parts(e), o) == part : Maybe<&2, B.Part>},
  +rd: M.Yes(Pl.ready(side, Pl.door_way(Mo.Door{Some{o}, dir, f, part}))), +no: M.No(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), o), dir, f, M.Silicon{})),
  fo: Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), o, o, Sp.Drain{fresh, quick, side, due, 0n}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Empty:
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gl, r4) = r3
  (+g1, g23) = gl
  (+g2, g3) = g23
  (+fit, q) = r4
  +hp = {Equal.trans(Maybe<&2, B.Part>, part, List.get(&2, B.Part, S.h_parts(e), o), Some{p}, Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), o), part, he), g1) : {part == Some{p} : Maybe<&2, B.Part>}}
  open_way(Pl.door_way(Mo.Door{Some{o}, dir, f, Some{p}}), S.h_r(e), o, dir, f, p, c, c0, fresh, quick, side, due, z, gears, fit, {==},
    (%hp : M.Yes(Pl.ready(side, Pl.door_way(Mo.Door{Some{o}, dir, f, _})))
      rd),
    (%g2 : M.No(Mo.taker(Some{p}, _, dir, f, M.Silicon{}))
      %hp : M.No(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), o), dir, f, M.Silicon{}))
      no))

def open_s(s: Nat, +e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +o: Nat, +quick: Bool, +side: Bool, +fresh: Bool, +due: Dr.Due, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +st: Pu.Stand(e, v, xs, w),
  +gx: {List.get(&2, Sp.Spot, xs, o) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +he: {List.get(&2, B.Part, S.h_parts(e), o) == part : Maybe<&2, B.Part>},
  +rd: M.Yes(Pl.ready(side, Pl.door_way(Mo.Door{Some{o}, dir, f, part}))), +no: M.No(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), o), dir, f, M.Silicon{}))) -> T.Le(1n, s):
  match s:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), open_found(e, v, xs, w, o, quick, side, fresh, due, z, gears, dir, f, part, he, rd, no, Fi.found(e, v, xs, w, o, Sp.Drain{fresh, quick, side, due, 0n}, gx, st)))
    case 1n++k:
      A.le_add_r(1n, k)

def open_drained(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +o: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +st: Pu.Stand(e, v, xs, w), +he: {List.get(&2, B.Part, S.h_parts(e), o) == part : Maybe<&2, B.Part>},
  +rd: M.Yes(Pl.ready(side, Pl.door_way(Mo.Door{Some{o}, dir, f, part}))), +no: M.No(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), o), dir, f, M.Silicon{})), h: Sw.Drained(xs, o, quick, side)) -> T.Le(1n, Ta.open_in(xs, o)):
  (+fresh, h1) = h
  (+due, h2) = h1
  (+s, +gx) = h2
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, xs, o), Some{Sp.Drain{fresh, quick, side, due, s}}, gx) : T.Le(1n, Ta.s_of(_))
  open_s(s, e, v, xs, w, o, quick, side, fresh, due, z, gears, dir, f, part, st, gx, he, rd, no)

def open_door(to: Maybe<&2, Nat>, +e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +o: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +st: Pu.Stand(e, v, xs, w), +dr: Sw.Drained(xs, o, quick, side), +he: {B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>},
  +pa: M.Yes(B.is_place(to, o) && Pl.ready(side, Pl.door_way(Mo.Door{to, dir, f, part}))), +no: M.No(Mo.taker(part, B.cell_at(B.cells_of(w), to), dir, f, M.Silicon{}))) -> T.Le(1n, Ta.open_in(xs, o)):
  match to:
    case None{}:
      Empty.absurd(T.Le(1n, Ta.open_in(xs, o)), M.clash(pa))
    case Some{+k}:
      +ko = {A.eq_of_is_eq(k, o, M.left(Nat.is_eq(k, o), Pl.ready(side, Pl.door_way(Mo.Door{Some{k}, dir, f, part})), pa)) : {k == o : Nat}}
      open_drained(e, v, xs, w, o, quick, side, z, gears, dir, f, part, st,
        (%ko : {List.get(&2, B.Part, S.h_parts(e), _) == part : Maybe<&2, B.Part>}
          he), (%ko : M.Yes(Pl.ready(side, Pl.door_way(Mo.Door{Some{_}, dir, f, part})))
          M.right(Nat.is_eq(k, o), Pl.ready(side, Pl.door_way(Mo.Door{Some{k}, dir, f, part})), pa)), (%ko : M.No(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), _), dir, f, M.Silicon{}))
          no), dr)

def open_shut(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +o: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +st: Pu.Stand(e, v, xs, w), +dr: Sw.Drained(xs, o, quick, side), d: Mo.Door, r: M.Both(Mo.Real(S.h_parts(e), [d]), M.Both(M.Yes(Pl.passes(Pl.Opens{o, side}, d)), M.No(Mo.takes(B.cells_of(w), M.Silicon{}, d))))) -> T.Le(1n, Ta.open_in(xs, o)):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      (+re, r1) = r
      (pa, no) = r1
      open_door(to, e, v, xs, w, o, quick, side, z, gears, dir, f, part, st, dr,
        M.fst({B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}, M.Yes(Mo.plain(part)), M.fst(Mo.Here(S.h_parts(e), to, part), Unit, re)), pa, no)

def open_shuts(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +o: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +st: Pu.Stand(e, v, xs, w), +dr: Sw.Drained(xs, o, quick, side), h: Shuts(Pl.Opens{o, side}, S.h_parts(e), B.cells_of(w))) -> T.Le(1n, Ta.open_in(xs, o)):
  (+d, r) = h
  open_shut(e, v, xs, w, o, quick, side, z, gears, st, dr, d, r)

# Nobody takes the silicon of the smelter i: its outlet isn't open yet.
law open_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +i: Nat
  for +o: Nat
  for +quick: Bool
  for +side: Bool
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +near: +List<B.Way>
  for +st: Pu.Stand(e, v, xs, w)
  for +so: M.Yes(Sw.sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side))
  for +som: M.Yes(Pl.some_way(near, Pl.Opens{o, side}, S.h_parts(e), i))
  for +no: Mo.Nobody(near, S.h_parts(e), B.cells_of(w), B.plain(i), M.Silicon{})
  T.Le(1n, Ta.open_in(xs, o))

def open_is(e, v, xs, w, i, o, quick, side, z, gears, near, st, so, som, no):
  open_shuts(e, v, xs, w, o, quick, side, z, gears, st,
    Sw.drained(xs, o, quick, side, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : M.Yes(Sw.sort_of(List.get(&2, Sp.Spot, _, o), quick, side))
      so)),
    shuts_ways(near, i, Pl.Opens{o, side}, S.h_parts(e), B.cells_of(w), S.b_valves(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st)), som, no))
