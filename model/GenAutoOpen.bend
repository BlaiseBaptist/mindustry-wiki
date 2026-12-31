import Base
import ./Arith.bend as A
import ./GenAutoRefuse.bend as Rf
import ./GenAutoCert.bend as C
import ./GenAutoDoor.bend as D
import ./GenAutoInv.bend as In
import ./GenAutoRead.bend as Rd
import ./GenAutoDrop.bend as De
import ./GenAutoFire.bend as Fi
import ./GenAutoGoes.bend as Go
import ./GenAutoLand.bend as La
import ./AutoPlan.bend as Pl
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenAutoStow.bend as Sw
import ./GenAutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Timing.bend as T

# An outlet that should be open takes what the makers make.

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
      one_is(T.val(Sp.r_o(r)), Nat.mul(C.room(quick, side), Sp.r_v(r, quick)), T.val(Pu.z_free(z, side)), Pu.room_at(side, quick, r, z, Pu.gear_at(quick, r, z, g)), x)
    case Inr{x}:
      A.false_true(x)

def low_empty(load: G.Load, +o: U32, +v: Nat, +c: Nat, +it: Nat, +eo: {M.one() == o : U32}, +row: Sp.Row(o, v, c, it, Dr.D0{}, load)) -> {Sp.lowest(load) == o : U32}:
  match load:
    case G.Empty{}:
      eo
    case G.One{+a, +p}:
      Empty.absurd({Sp.lowest(G.One{a, p}) == o : U32}, row)
    case G.Two{+a, +p, +b, +q}:
      Empty.absurd({Sp.lowest(G.Two{a, p, b, q}) == o : U32}, row)
    case G.Three{+a, +p, +b, +q, +c1, +r}:
      Empty.absurd({Sp.lowest(G.Three{a, p, b, q, c1, r}) == o : U32}, row)

def empty_runs(+r: Sp.Rule, +quick: Bool, +p: G.Part, +c: G.Cell, +side: Bool, +z: Pu.Sizes, +g: Pu.Gears(r, z), +shut: La.Shut(Sp.load_of(c), Sp.low_of(c), side), h: Sp.Runs(r, G.makes_of(Sp.r_mk(r)), quick, p, c, Dr.D0{})) -> Empty:
  (a, x1) = h
  (b, x2) = x1
  (+row, x3) = x2
  (tall, x4) = x3
  (+lw, x5) = x4
  +el = {low_empty(Sp.load_of(c), Sp.r_o(r), Sp.r_v(r, quick), C.apart(quick), G.makes_of(Sp.r_mk(r)), one_of(r, z, quick, Pu.gear_at(quick, r, z, g)), row) : {Sp.lowest(Sp.load_of(c)) == Sp.r_o(r) : U32}}
  empty_shut(r, quick, side, z, g, (%el : T.Le(1n+T.val(_), T.val(Pu.z_free(z, side))) | T.Le(3n, 0n)
    Pu.shut_why(r, quick, z, Sp.load_of(c), Sp.low_of(c), side, Dr.D0{}, G.makes_of(Sp.r_mk(r)), M.fst(Pu.Named(z), M.Both(Pu.Gear(r, z, True{}), Pu.Gear(r, z, False{})), g), row, lw, shut)))

# A belt refuses only if its last item is still near the start.
def rear_shut(+r: Sp.Rule, +quick: Bool, +p: G.Part, +c: G.Cell, due: Dr.Due, +side: Bool, +z: Pu.Sizes, +g: Pu.Gears(r, z), +ru: Sp.Runs(r, G.makes_of(Sp.r_mk(r)), quick, p, c, due), +shut: La.Shut(Sp.load_of(c), Sp.low_of(c), side)) -> T.Le(1n+C.room(quick, side), Dr.rear(due)):
  match due:
    case Dr.D0{}:
      Empty.absurd(T.Le(1n+C.room(quick, side), 0n), empty_runs(r, quick, p, c, side, z, g, shut, ru))
    case Dr.D1{+a}:
      Pu.full_is(r, G.makes_of(Sp.r_mk(r)), quick, p, c, Dr.D1{a}, side, z, g, {==}, ru, shut)
    case Dr.D2{+a, +b}:
      Pu.full_is(r, G.makes_of(Sp.r_mk(r)), quick, p, c, Dr.D2{a, b}, side, z, g, {==}, ru, shut)
    case Dr.D3{+a, +b, +d}:
      Pu.full_is(r, G.makes_of(Sp.r_mk(r)), quick, p, c, Dr.D3{a, b, d}, side, z, g, {==}, ru, shut)

# The way in from behind has the most room.
def room_side(quick: Bool, side: Bool) -> T.Le(C.room(quick, side), C.room(quick, False{})):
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

def late_rear(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, h: Sp.Fit(r, p, C.Drain{fresh, quick, side, due, 0n}, c, c0)) -> T.Le(1n+Dr.rear(due), Nat.add(Nat.add(C.room(quick, side), 0n), M.ones(fresh))):
  (nm, h1) = h
  (ru, h2) = h1
  (ti, re) = h2
  ti

def belt_shape(+r: Sp.Rule, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, h: Sp.Runs(r, G.makes_of(Sp.r_mk(r)), quick, p, c, due)) -> {c == Sp.belt_cell(c) : G.Cell}:
  (a, x1) = h
  (b, x2) = x1
  b

def open_way(w: Maybe<&2, Bool>, +r: Sp.Rule, +k: Nat, +dir: Game.Rot, +f: B.From, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +quick: Bool, side: Bool, +due: Dr.Due, +z: Pu.Sizes, +g: Pu.Gears(r, z), +fit: Sp.Fit(r, p, C.Drain{fresh, quick, side, due, 0n}, c, c0),
  +way: {D.way_of(Mo.Door{Some{k}, dir, f, Some{p}}) == w : Maybe<&2, Bool>}, +rd: M.Yes(D.ready(side, w)), +no: M.No(Mo.taker(Some{p}, Some{c}, dir, f, G.makes_of(Sp.r_mk(r))))) -> Empty:
  match w side:
    case None{} True{}:
      A.false_true(rd)
    case None{} False{}:
      A.false_true(rd)
    case Some{True{}} False{}:
      A.false_true(rd)
    case Some{True{}} True{}:
      +ru = {De.drain_runs(r, p, c, c0, fresh, quick, True{}, due, 0n, fit) : Sp.Runs(r, G.makes_of(Sp.r_mk(r)), quick, p, c, due)}
      too_far(Dr.rear(due), C.room(quick, True{}), C.room(quick, True{}), M.ones(fresh), late_rear(r, p, c, c0, fresh, quick, True{}, due, fit), ones_one(fresh), A.le_refl(C.room(quick, True{})),
        rear_shut(r, quick, p, c, due, True{}, z, g, ru, La.refuses_is(k, dir, f, p, c, G.makes_of(Sp.r_mk(r)), True{}, way, belt_shape(r, quick, p, c, due, ru), no)))
    case Some{False{}} +s:
      +ru = {De.drain_runs(r, p, c, c0, fresh, quick, s, due, 0n, fit) : Sp.Runs(r, G.makes_of(Sp.r_mk(r)), quick, p, c, due)}
      too_far(Dr.rear(due), C.room(quick, s), C.room(quick, False{}), M.ones(fresh), late_rear(r, p, c, c0, fresh, quick, s, due, fit), ones_one(fresh), room_side(quick, s),
        rear_shut(r, quick, p, c, due, False{}, z, g, ru, La.refuses_is(k, dir, f, p, c, G.makes_of(Sp.r_mk(r)), False{}, way, belt_shape(r, quick, p, c, due, ru), no)))

# ---- The door that leads there ----

def Shuts(+q: D.Test, +item: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>) -> Data:
  Sigma<&2, &2, Mo.Door, +d => M.Both(Mo.Real(parts, [d]), M.Both(M.Yes(D.passes(q, d)), M.No(Mo.takes(cells, item, d))))>

def shuts_go(b: Bool, +q: D.Test, +item: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +x: Mo.Door, -More: Bool, +is0: {D.passes(q, x) == b : Bool}, +re: Mo.Real(parts, [x]), +no: M.No(Mo.takes(cells, item, x)), +h: M.Yes(b || More), next: M.Yes(More) -> Shuts(q, item, parts, cells)) -> Shuts(q, item, parts, cells):
  match b:
    case True{}:
      (x, (re, (is0, no)))
    case False{}:
      next(h)

def shuts(es: +List<Mo.Door>, +q: D.Test, +item: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +re: Mo.Real(parts, es), +h: M.Yes(D.some(q, es)), +no: M.No(Mo.any(es, cells, item))) -> Shuts(q, item, parts, cells):
  match es:
    case Nil{}:
      Empty.absurd(Shuts(q, item, parts, cells), M.clash(h))
    case Con{+x, +r}:
      shuts_go(D.passes(q, x), q, item, parts, cells, x, D.some(q, r), {==}, Mo.real_head(parts, x, r, re), Rf.or_no_l(Mo.takes(cells, item, x), Mo.any(r, cells, item), no), h,
        m => shuts(r, q, item, parts, cells, Mo.real_tail(parts, x, r, re), m, Rf.or_no_r(Mo.takes(cells, item, x), Mo.any(r, cells, item), no)))

# Beyond one neighbour.
def shuts_way(y: B.Way, +i: Nat, +q: D.Test, +item: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +va: Mo.Valves(parts, cells), +h: M.Yes(D.some(q, D.beyond(parts, i, item, y))), +no: M.No(Mo.would(parts, cells, B.plain(i), item, y))) -> Shuts(q, item, parts, cells):
  match y:
    case B.Way{+to, +dir}:
      +es = {Mo.outs(3n, parts, Some{to}, G.part_at(parts, Some{to}), dir, B.plain(i), item) : +List<Mo.Door>}
      shuts(es, q, item, parts, cells, Mo.outs_real(3n, G.part_at(parts, Some{to}), parts, Some{to}, dir, B.plain(i), item, {==}), h,
        (%Mo.accepts_is(3n, G.part_at(parts, Some{to}), G.cell_at(cells, Some{to}), parts, cells, Some{to}, dir, B.plain(i), item, va, Mo.sound_at(parts, cells, Some{to}, va), {==}) : M.No(_)
          no))

def shuts_or(b: Bool, -O: Bool, -A: Data, +h: M.Yes(b || O), one: M.Yes(b) -> A, next: M.Yes(O) -> A) -> A:
  match b:
    case True{}:
      one({==})
    case False{}:
      next(h)

def shuts_ways(ws: +List<B.Way>, +i: Nat, +q: D.Test, +item: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +va: Mo.Valves(parts, cells), +h: M.Yes(D.some_way(ws, q, parts, i, item)), no: Mo.Nobody(ws, parts, cells, B.plain(i), item)) -> Shuts(q, item, parts, cells):
  match ws:
    case Nil{}:
      Empty.absurd(Shuts(q, item, parts, cells), M.clash(h))
    case Con{+y, +r}:
      (+n1, +n2) = no
      shuts_or(D.some(q, D.beyond(parts, i, item, y)), D.some_way(r, q, parts, i, item), Shuts(q, item, parts, cells), h, a => shuts_way(y, i, q, item, parts, cells, va, a, n1), b => shuts_ways(r, i, q, item, parts, cells, va, b, n2))

# ---- The outlet o has no room only if it said so ----

def open_found(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +o: Nat, +quick: Bool, +side: Bool, +fresh: Bool, +due: Dr.Due, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +dir: Game.Rot, +f: B.From, +part: Maybe<&2, G.Part>, +he: {List.get(&2, G.Part, S.h_parts(e), o) == part : Maybe<&2, G.Part>},
  +rd: M.Yes(D.ready(side, D.way_of(Mo.Door{Some{o}, dir, f, part}))), +no: M.No(Mo.taker(part, List.get(&2, G.Cell, G.cells_of(w), o), dir, f, G.makes_of(Sp.r_mk(S.h_r(e))))),
  fo: Rd.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), o, o, C.Drain{fresh, quick, side, due, 0n}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> Empty:
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gl, r4) = r3
  (+g1, g23) = gl
  (+g2, g3) = g23
  (+fit, q) = r4
  +hp = {Equal.trans(Maybe<&2, G.Part>, part, List.get(&2, G.Part, S.h_parts(e), o), Some{p}, Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, S.h_parts(e), o), part, he), g1) : {part == Some{p} : Maybe<&2, G.Part>}}
  open_way(D.way_of(Mo.Door{Some{o}, dir, f, Some{p}}), S.h_r(e), o, dir, f, p, c, c0, fresh, quick, side, due, z, gears, fit, {==},
    (%hp : M.Yes(D.ready(side, D.way_of(Mo.Door{Some{o}, dir, f, _})))
      rd),
    (%g2 : M.No(Mo.taker(Some{p}, _, dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))))
      %hp : M.No(Mo.taker(_, List.get(&2, G.Cell, G.cells_of(w), o), dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))))
      no))

def open_s(s: Nat, +e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +o: Nat, +quick: Bool, +side: Bool, +fresh: Bool, +due: Dr.Due, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +dir: Game.Rot, +f: B.From, +part: Maybe<&2, G.Part>, +st: Pu.Stand(e, v, xs, w),
  +gx: {List.get(&2, C.Spot, xs, o) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}, +he: {List.get(&2, G.Part, S.h_parts(e), o) == part : Maybe<&2, G.Part>},
  +rd: M.Yes(D.ready(side, D.way_of(Mo.Door{Some{o}, dir, f, part}))), +no: M.No(Mo.taker(part, List.get(&2, G.Cell, G.cells_of(w), o), dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))))) -> T.Le(1n, s):
  match s:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), open_found(e, v, xs, w, o, quick, side, fresh, due, z, gears, dir, f, part, he, rd, no, Fi.found(e, v, xs, w, o, C.Drain{fresh, quick, side, due, 0n}, gx, st)))
    case 1n++k:
      A.le_add_r(1n, k)

def open_drained(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +o: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +dir: Game.Rot, +f: B.From, +part: Maybe<&2, G.Part>, +st: Pu.Stand(e, v, xs, w), +he: {List.get(&2, G.Part, S.h_parts(e), o) == part : Maybe<&2, G.Part>},
  +rd: M.Yes(D.ready(side, D.way_of(Mo.Door{Some{o}, dir, f, part}))), +no: M.No(Mo.taker(part, List.get(&2, G.Cell, G.cells_of(w), o), dir, f, G.makes_of(Sp.r_mk(S.h_r(e))))), h: Sw.Drained(xs, o, quick, side)) -> T.Le(1n, Ta.open_in(xs, o)):
  (+fresh, h1) = h
  (+due, h2) = h1
  (+s, +gx) = h2
  %Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, xs, o), Some{C.Drain{fresh, quick, side, due, s}}, gx) : T.Le(1n, Ta.s_of(_))
  open_s(s, e, v, xs, w, o, quick, side, fresh, due, z, gears, dir, f, part, st, gx, he, rd, no)

def open_door(to: Maybe<&2, Nat>, +e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +o: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +dir: Game.Rot, +f: B.From, +part: Maybe<&2, G.Part>, +st: Pu.Stand(e, v, xs, w), +dr: Sw.Drained(xs, o, quick, side), +he: {G.part_at(S.h_parts(e), to) == part : Maybe<&2, G.Part>},
  +pa: M.Yes(B.is_place(to, o) && D.ready(side, D.way_of(Mo.Door{to, dir, f, part}))), +no: M.No(Mo.taker(part, G.cell_at(G.cells_of(w), to), dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))))) -> T.Le(1n, Ta.open_in(xs, o)):
  match to:
    case None{}:
      Empty.absurd(T.Le(1n, Ta.open_in(xs, o)), M.clash(pa))
    case Some{+k}:
      +ko = {A.eq_of_is_eq(k, o, M.left(Nat.is_eq(k, o), D.ready(side, D.way_of(Mo.Door{Some{k}, dir, f, part})), pa)) : {k == o : Nat}}
      open_drained(e, v, xs, w, o, quick, side, z, gears, dir, f, part, st,
        (%ko : {List.get(&2, G.Part, S.h_parts(e), _) == part : Maybe<&2, G.Part>}
          he), (%ko : M.Yes(D.ready(side, D.way_of(Mo.Door{Some{_}, dir, f, part})))
          M.right(Nat.is_eq(k, o), D.ready(side, D.way_of(Mo.Door{Some{k}, dir, f, part})), pa)), (%ko : M.No(Mo.taker(part, List.get(&2, G.Cell, G.cells_of(w), _), dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))))
          no), dr)

def open_shut(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +o: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +st: Pu.Stand(e, v, xs, w), +dr: Sw.Drained(xs, o, quick, side), d: Mo.Door, r: M.Both(Mo.Real(S.h_parts(e), [d]), M.Both(M.Yes(D.passes(D.Opens{o, side}, d)), M.No(Mo.takes(G.cells_of(w), G.makes_of(Sp.r_mk(S.h_r(e))), d))))) -> T.Le(1n, Ta.open_in(xs, o)):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      (+re, r1) = r
      (pa, no) = r1
      open_door(to, e, v, xs, w, o, quick, side, z, gears, dir, f, part, st, dr,
        M.fst({G.part_at(S.h_parts(e), to) == part : Maybe<&2, G.Part>}, M.Yes(Mo.plain(part)), M.fst(Mo.Here(S.h_parts(e), to, part), Unit, re)), pa, no)

def open_shuts(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +o: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +st: Pu.Stand(e, v, xs, w), +dr: Sw.Drained(xs, o, quick, side), h: Shuts(D.Opens{o, side}, G.makes_of(Sp.r_mk(S.h_r(e))), S.h_parts(e), G.cells_of(w))) -> T.Le(1n, Ta.open_in(xs, o)):
  (+d, r) = h
  open_shut(e, v, xs, w, o, quick, side, z, gears, st, dr, d, r)

# Nobody takes what the makers make of the smelter i: its outlet isn't open yet.
law open_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +i: Nat
  for +o: Nat
  for +quick: Bool
  for +side: Bool
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +near: +List<B.Way>
  for +st: Pu.Stand(e, v, xs, w)
  for +so: M.Yes(Sw.sort_of(List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), o), quick, side))
  for +som: M.Yes(D.some_way(near, D.Opens{o, side}, S.h_parts(e), i, G.makes_of(Sp.r_mk(S.h_r(e)))))
  for +no: Mo.Nobody(near, S.h_parts(e), G.cells_of(w), B.plain(i), G.makes_of(Sp.r_mk(S.h_r(e))))
  T.Le(1n, Ta.open_in(xs, o))

def open_is(e, v, xs, w, i, o, quick, side, z, gears, near, st, so, som, no):
  open_shuts(e, v, xs, w, o, quick, side, z, gears, st,
    Sw.drained(xs, o, quick, side, (%Equal.sym(+List<C.Spot>, In.kinds_of(xs), S.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : M.Yes(Sw.sort_of(List.get(&2, C.Spot, _, o), quick, side))
      so)),
    shuts_ways(near, i, D.Opens{o, side}, G.makes_of(Sp.r_mk(S.h_r(e))), S.h_parts(e), G.cells_of(w), S.b_valves(e, xs, G.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st)), som, no))
