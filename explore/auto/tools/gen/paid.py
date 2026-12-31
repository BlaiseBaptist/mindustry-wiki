import sys; sys.path.insert(0,'/tmp/gen')
import feed, re
from feed import *
N2=", ".join(a for a,_ in DF)
HD=lambda f,d,h:f"Sp.Head{{{f}, item, quick, {d}, {h}}}"
CX=f"{PAR}, +w: B.Work, +due: Dr.Due, +fresh: Bool"
RUNS="Sp.Runs(S.h_r(e), item, quick, p, c, due)"
AR="Sp.Runs(r, item, quick, p, c, "
TOP="Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(S.h_r(e)))"
SHUT="T.Le(1n+Sp.room(quick, False{}), Dr.rear(due))"
OP="Pl.Opens{j, False{}}"
LV="Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd))"
PAID=both([f"Pu.Stand(e, None{{}}, List.set(&2, Sp.Spot, xs, j, {HD('fresh','due','h')}), w)",f"T.Le(h, Nat.mul(5n, {Q}))",f"Li.Went(g, Sp.r_owed(S.h_r(e)), {Q}, k, h)",f"Arr.Covered(h, {Q}, 1n+pp, lv)","{Dr.many(due) == Nat.add(k, many_of(x)) : Nat}","{Se.done_of(w) == Nil{} : +List<Nat>}","Pu.Fuel(Nat.mul(3n, top), top, w)"])
SUPN="qp, cov, inn, was, low, far, free"
SUPT=lambda:f"+qp: T.Le(1n, {Q}), +cov: Arr.Covered(g, {Q}, 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul({Q}, n)), +was: T.Le(dd, pp), +low: T.Le(Dt.debt(rest, n, pp, came, dd), pp), +far: T.Le({TOP}, Nat.mul(4n, {Q})), +free: {{Sp.r_cap(S.h_r(e)) == Sp.Free{{}} : Sp.Caps}}"
CN="came, n, pp, l, dd, rest"
CT="+came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +rest: Nat"
H=f'''# After an inlet's items: the credit of the line, whether the head took them all
# or said no, and the head's own entry with that credit in it.

# ---- A line says no only if its last item is still near the start ----

def bare_low(load: M.Load, +o: U32, +v: Nat, +c: Nat, +it: M.Item, +eo: {{M.one() == o : U32}}, +row: Dr.Row(o, v, c, it, Dr.D0{{}}, load)) -> {{Dr.lowest(load) == o : U32}}:
  Op.low_empty(load, o, v, c, it, eo, row)

def bare_runs(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +side: Bool, +z: Pu.Sizes, +g: Pu.Gears(r, z), +shut: La.Shut(Sp.load_of(c), Sp.low_of(c), side), h: {AR}Dr.D0{{}})) -> Empty:
  (a, x1) = h
  (b, x2) = x1
  (+row, x3) = x2
  (tall, x4) = x3
  (+lw, x5) = x4
  +el = {{bare_low(Sp.load_of(c), Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), item, Op.one_of(r, z, quick, Pu.gear_at(quick, r, z, g)), row) : {{Dr.lowest(Sp.load_of(c)) == Sp.r_o(r) : U32}}}}
  Op.empty_shut(r, quick, side, z, g, (%el : T.Le(1n+T.val(_), T.val(Pu.z_free(z, side))) | T.Le(3n, 0n)
    Pu.shut_why(r, quick, z, Sp.load_of(c), Sp.low_of(c), side, Dr.D0{{}}, item, M.fst(Pu.Named(z), M.Both(Pu.Gear(r, z, True{{}}), Pu.Gear(r, z, False{{}})), g), row, lw, shut)))

def near_shut(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, due: Dr.Due, +side: Bool, +z: Pu.Sizes, +g: Pu.Gears(r, z), +ru: {AR}due), +shut: La.Shut(Sp.load_of(c), Sp.low_of(c), side)) -> T.Le(1n+Sp.room(quick, side), Dr.rear(due)):
  match due:
    case Dr.D0{{}}:
      Empty.absurd(T.Le(1n+Sp.room(quick, side), 0n), bare_runs(r, item, quick, p, c, side, z, g, shut, ru))
    case Dr.D1{{+a}}:
      Pu.full_is(r, item, quick, p, c, Dr.D1{{a}}, side, z, g, {{==}}, ru, shut)
    case Dr.D2{{+a, +b}}:
      Pu.full_is(r, item, quick, p, c, Dr.D2{{a, b}}, side, z, g, {{==}}, ru, shut)
    case Dr.D3{{+a, +b, +d}}:
      Pu.full_is(r, item, quick, p, c, Dr.D3{{a, b, d}}, side, z, g, {{==}}, ru, shut)

def ready_is(w: Maybe<&2, Bool>, +h: M.Yes(Pl.ready(False{{}}, w))) -> {{w == Some{{False{{}}}} : Maybe<&2, Bool>}}:
  match w:
    case None{{}}:
      Empty.absurd({{None{{}} == Some{{False{{}}}} : Maybe<&2, Bool>}}, M.clash(h))
    case Some{{False{{}}}}:
      {{==}}
    case Some{{True{{}}}}:
      Empty.absurd({{Some{{True{{}}}} == Some{{False{{}}}} : Maybe<&2, Bool>}}, M.clash(h))

# A door that passes q and takes nothing.
def Closed(+q: Pl.Test, +parts: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item) -> Data:
  Sigma<&2, &2, Mo.Door, +d => M.Both(Mo.Real(parts, [d]), M.Both(M.Yes(Pl.passes(q, d)), M.No(Mo.takes(cells, item, d))))>

def closed_go(b: Bool, +q: Pl.Test, +parts: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +x: Mo.Door, -More: Bool, +is0: {{Pl.passes(q, x) == b : Bool}}, +re: Mo.Real(parts, [x]), +no: M.No(Mo.takes(cells, item, x)), +h: M.Yes(b || More), next: M.Yes(More) -> Closed(q, parts, cells, item)) -> Closed(q, parts, cells, item):
  match b:
    case True{{}}:
      (x, (re, (is0, no)))
    case False{{}}:
      next(h)

def closed(es: +List<Mo.Door>, +q: Pl.Test, +parts: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +re: Mo.Real(parts, es), +h: M.Yes(Pl.some(q, es)), +no: M.No(Mo.any(es, cells, item))) -> Closed(q, parts, cells, item):
  match es:
    case Nil{{}}:
      Empty.absurd(Closed(q, parts, cells, item), M.clash(h))
    case Con{{+x, +r}}:
      closed_go(Pl.passes(q, x), q, parts, cells, item, x, Pl.some(q, r), {{==}}, Mo.real_head(parts, x, r, re), Pl.or_no_l(Mo.takes(cells, item, x), Mo.any(r, cells, item), no), h,
        m => closed(r, q, parts, cells, item, Mo.real_tail(parts, x, r, re), m, Pl.or_no_r(Mo.takes(cells, item, x), Mo.any(r, cells, item), no)))

def no_door(to: Maybe<&2, Nat>, +e: S.Hall, +j: Nat, +p: B.Part, +c: B.Cell, +w: B.Work, +item: M.Item, +quick: Bool, +due: Dr.Due, +z: Pu.Sizes, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +gears: Pu.Gears(S.h_r(e), z),
  +gp: {{List.get(&2, B.Part, S.h_parts(e), j) == Some{{p}} : Maybe<&2, B.Part>}}, +gc: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}}, +ru: {RUNS},
  +he: {{B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}}, +pa: M.Yes(B.is_place(to, j) && Pl.ready(False{{}}, Pl.door_way(Mo.Door{{to, dir, f, part}}))), +no: M.No(Mo.taker(part, B.cell_at(B.cells_of(w), to), dir, f, item))) -> {SHUT}:
  match to:
    case None{{}}:
      Empty.absurd({SHUT}, M.clash(pa))
    case Some{{+i}}:
      +ij = {{A.eq_of_is_eq(i, j, M.left(Nat.is_eq(i, j), Pl.ready(False{{}}, Pl.door_way(Mo.Door{{Some{{i}}, dir, f, part}})), pa)) : {{i == j : Nat}}}}
      +hi = {{(%ij : {{List.get(&2, B.Part, S.h_parts(e), _) == part : Maybe<&2, B.Part>}}
        he) : {{List.get(&2, B.Part, S.h_parts(e), j) == part : Maybe<&2, B.Part>}}}}
      +hp = {{Equal.trans(Maybe<&2, B.Part>, part, List.get(&2, B.Part, S.h_parts(e), j), Some{{p}}, Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), j), part, hi), gp) : {{part == Some{{p}} : Maybe<&2, B.Part>}}}}
      +rd = {{(%hp : M.Yes(Pl.ready(False{{}}, Pl.door_way(Mo.Door{{Some{{j}}, dir, f, _}})))
        %ij : M.Yes(Pl.ready(False{{}}, Pl.door_way(Mo.Door{{Some{{_}}, dir, f, part}})))
        M.right(Nat.is_eq(i, j), Pl.ready(False{{}}, Pl.door_way(Mo.Door{{Some{{i}}, dir, f, part}})), pa)) : M.Yes(Pl.ready(False{{}}, Pl.door_way(Mo.Door{{Some{{j}}, dir, f, Some{{p}}}})))}}
      near_shut(S.h_r(e), item, quick, p, c, due, False{{}}, z, gears, ru, La.refuses_is(j, dir, f, p, c, item, False{{}}, ready_is(Pl.door_way(Mo.Door{{Some{{j}}, dir, f, Some{{p}}}}), rd), De.cell_is(S.h_r(e), item, quick, p, c, due, ru),
        (%gc : M.No(Mo.taker(Some{{p}}, _, dir, f, item))
          %hp : M.No(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), j), dir, f, item))
          %ij : M.No(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), _), dir, f, item))
          no)))

def no_room(+e: S.Hall, +j: Nat, +p: B.Part, +c: B.Cell, +w: B.Work, +item: M.Item, +quick: Bool, +due: Dr.Due, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z),
  +gp: {{List.get(&2, B.Part, S.h_parts(e), j) == Some{{p}} : Maybe<&2, B.Part>}}, +gc: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}}, +ru: {RUNS}, d: Mo.Door,
  r: M.Both(Mo.Real(S.h_parts(e), [d]), M.Both(M.Yes(Pl.passes({OP}, d)), M.No(Mo.takes(B.cells_of(w), item, d))))) -> {SHUT}:
  match d:
    case Mo.Door{{+to, +dir, +f, +part}}:
      (re, r1) = r
      (+pa, no) = r1
      no_door(to, e, j, p, c, w, item, quick, due, z, dir, f, part, gears, gp, gc, ru,
        M.fst({{B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}}, M.Yes(Mo.plain(part)), M.fst(Mo.Here(S.h_parts(e), to, part), Unit, re)), pa, no)

def no_rooms(+e: S.Hall, +j: Nat, +p: B.Part, +c: B.Cell, +w: B.Work, +item: M.Item, +quick: Bool, +due: Dr.Due, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z),
  +gp: {{List.get(&2, B.Part, S.h_parts(e), j) == Some{{p}} : Maybe<&2, B.Part>}}, +gc: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}}, +ru: {RUNS}, h: Closed({OP}, S.h_parts(e), B.cells_of(w), item)) -> {SHUT}:
  (+d, r) = h
  no_room(e, j, p, c, w, item, quick, due, z, gears, gp, gc, ru, d, r)

def refused_is({CX}, +c: B.Cell, +got: {MB}, {SH}, +gc: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}}, +ru: {RUNS}, +is0: {{got == None{{}} : {MB}}},
  gv: Mo.Given(S.h_parts(e), t, item, {ES}, w, got)) -> {SHUT}:
  match gv:
    case Inl{{h}}:
      (none, any) = h
      no_rooms(e, j, p, c, w, item, quick, due, z, gears, gp, gc, ru, closed({ES}, {OP}, S.h_parts(e), B.cells_of(w), item, Mo.outs_real(3n, B.part_at(S.h_parts(e), entry), S.h_parts(e), entry, dir, B.supply(back), item, {{==}}), so, any))
    case Inr{{h}}:
      (+out, h1) = h
      (+some, l) = h1
      Empty.absurd({SHUT}, Su.none_no(~B.Work, out, Equal.trans({MB}, None{{}}, got, Some{{out}}, Equal.sym({MB}, got, None{{}}, is0), some)))

# ---- The credit in the head's entry ----

def set_same(xs: +List<B.Cell>, j: Nat, +c: B.Cell, +h: {{List.get(&2, B.Cell, xs, j) == Some{{c}} : Maybe<&2, B.Cell>}}) -> {{List.set(&2, B.Cell, xs, j, c) == xs : +List<B.Cell>}}:
  match xs j:
    case Nil{{}} j2:
      {{==}}
    case Con{{+a, +r}} 0n:
      Equal.cong(B.Cell, +List<B.Cell>, y => y <> r, c, a, Equal.sym(B.Cell, a, c, Su.some_is(~B.Cell, a, c, h)))
    case Con{{+a, +r}} 1n++m:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, s => a <> s, List.set(&2, B.Cell, r, m, c), r, set_same(r, m, c, h))

def stand_note(+e: S.Hall, +zs: +List<Sp.Spot>, w: B.Work, +j: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +h: Nat,
  +get: {{List.get(&2, Sp.Spot, zs, j) == Some{{{HD("fresh","due","g")}}} : Maybe<&2, Sp.Spot>}}, +gp: {{List.get(&2, B.Part, S.h_parts(e), j) == Some{{p}} : Maybe<&2, B.Part>}}, +gc: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}},
  +go: {{List.get(&2, B.Cell, S.h_olds(e), j) == Some{{c0}} : Maybe<&2, B.Cell>}}, +pl: M.Yes(Mo.plain(Some{{p}})), +fit: Sp.Fit(S.h_r(e), p, {HD("fresh","due","h")}, c, c0), +q: Sp.Queue(j, {HD("fresh","due","g")}, c, Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w)),
  all: Pu.Stand(e, None{{}}, zs, w)) -> Pu.Stand(e, None{{}}, List.set(&2, Sp.Spot, zs, j, {HD("fresh","due","h")}), w):
  match w:
    case B.Work{{+cells, +done, +todo, +sold, +wrong, +lost}}:
      (+b, ok) = all
      ((%set_same(cells, j, c, gc) : S.Blocks(e, List.set(&2, Sp.Spot, zs, j, {HD("fresh","due","h")}), _, todo, done)
        S.blocks_set(e, zs, cells, Ls.Keep{{}}, j, todo, done, p, c0, {HD("fresh","due","g")}, {HD("fresh","due","h")}, c, get, gp, go, pl, {{==}}, {{==}}, fit, q, b)), ok)

# ---- The line one update later ----

def asleep_nap(c: B.Cell, +h: {{B.cell_asleep(c) == True{{}} : Bool}}, +n: {{Sp.nap_of(c) == 0n : Nat}}, +b: {{c == Sp.belt_cell(c) : B.Cell}}) -> Empty:
  match c:
    case B.Belt{{+x0, +x1, +x2}}:
      A.false_true((%n : {{Nat.is_eq(_, 60n) == True{{}} : Bool}}
        h))
@@OTHER@@
def soon_go(fresh: Bool, +c: B.Cell, +due: Dr.Due, +aw: {{fresh || B.cell_asleep(c) == True{{}} : Bool}}, +b: {{c == Sp.belt_cell(c) : B.Cell}}, na: St.OneOf({{Sp.nap_of(c) == 0n : Nat}}, {{due == Dr.D0{{}} : Dr.Due}})) -> T.Le(Sp.togo(fresh, Dr.rear(due)), A.pred(Dr.rear(due))):
  match fresh na:
    case True{{}} x:
      A.le_refl(A.pred(Dr.rear(due)))
    case False{{}} Inl{{+n}}:
      Empty.absurd(T.Le(Dr.rear(due), A.pred(Dr.rear(due))), asleep_nap(c, aw, n, b))
    case False{{}} Inr{{+n}}:
      %Equal.sym(Dr.Due, due, Dr.D0{{}}, n) : T.Le(Dr.rear(_), A.pred(Dr.rear(_)))
      {{==}}

def soon(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +fresh: Bool, +aw: {{fresh || B.cell_asleep(c) == True{{}} : Bool}}, h: {AR}due)) -> T.Le(Sp.togo(fresh, Dr.rear(due)), A.pred(Dr.rear(due))):
  (a, h1) = h
  (+b, h2) = h1
  (row, h3) = h2
  (tall, h4) = h3
  (lw, na) = h4
  soon_go(fresh, c, due, aw, b, na)

def far_now(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +q: Nat, +far: T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{{}})), Sp.r_owed(r)), Nat.mul(4n, q)), +h: {AR}due)) -> T.Le(Nat.mul(Li.wait(Dr.rear(due), Sp.room(quick, False{{}})), Sp.r_owed(r)), Nat.mul(4n, q)):
  A.le_trans(Nat.mul(Li.wait(Dr.rear(due), Sp.room(quick, False{{}})), Sp.r_owed(r)), Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{{}})), Sp.r_owed(r)), Nat.mul(4n, q),
    A.mul_le_mul_r(Li.wait(Dr.rear(due), Sp.room(quick, False{{}})), Li.wait(Bo.top(quick), Sp.room(quick, False{{}})), Sp.r_owed(r),
      Li.sub_mono(Sp.room(quick, False{{}}), Dr.rear(due), Bo.top(quick), A.le_trans(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick)), Bo.top(quick), Bo.runs_tall(r, item, quick, p, c, due, h), Bo.roof_top(due, Sp.whole(quick), Sp.apart(quick))))), far)

# ---- All of it ----

# lv: what waits at the inlet now, in parts of an item.
def Paid(d: Dock, +k: Nat, +pp: Nat, +lv: Nat, +w: B.Work) -> Data:
  match d:
    case {PD}:
      Sigma<&2, &2, Nat, +h => Sigma<&2, &2, Dr.Due, +due => Sigma<&2, &2, Bool, +fresh => {PAID}>>>

def free_under(+a: Sp.Caps, +item: M.Item, +h: Nat, +e: {{a == Sp.Free{{}} : Sp.Caps}}) -> Sp.Under(a, item, h):
  %Equal.sym(Sp.Caps, a, Sp.Free{{}}, e) : Sp.Under(_, item, h)
  Unit{{}}

def paid_note({CX}, +k: Nat, +c: B.Cell, +c0: B.Cell, +pp: Nat, +lv: Nat, +h: Nat, {SH}, {FH}, +far: T.Le({TOP}, Nat.mul(4n, {Q})), +free: {{Sp.r_cap(S.h_r(e)) == Sp.Free{{}} : Sp.Caps}}, +gc: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}}, +g3: {{List.get(&2, B.Cell, S.h_olds(e), j) == Some{{c0}} : Maybe<&2, B.Cell>}},
  +fit: Sp.Fit(S.h_r(e), p, {HD("fresh","due","0n")}, c, c0), +q: Sp.Queue(j, {HD("fresh","due","0n")}, c, Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w)), +cv: Arr.Covered(h, {Q}, 1n+pp, lv), +hm: T.Le(h, Nat.mul(5n, {Q})), +wn: Li.Went(g, Sp.r_owed(S.h_r(e)), {Q}, k, h)) -> Paid({D}, k, pp, lv, w):
  +ru = {{Bo.head_runs(S.h_r(e), p, c, c0, fresh, item, quick, due, 0n, fit) : {RUNS}}}
  (h, (due, (fresh, ((%set_set(xs, j, {HD("fresh","due","0n")}, {HD("fresh","due","h")}) : Pu.Stand(e, None{{}}, _, w)
    stand_note(e, {YS("fresh","due")}, w, j, p, c, c0, fresh, item, quick, due, 0n, h, get_set(xs, j, x, {HD("fresh","due","0n")}, gx), gp, gc, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), item, quick, p, c, due, ru)),
      ((Bo.head_belt(S.h_r(e), p, c, c0, fresh, item, quick, due, 0n, fit), free_under(Sp.r_cap(S.h_r(e)), item, h, free)), (ru,
        Li.line_turn(g, Sp.r_owed(S.h_r(e)), {Q}, Sp.room(quick, False{{}}), k, h, Dr.rear(due), Sp.togo(fresh, Dr.rear(due)), far_now(S.h_r(e), item, quick, p, c, due, {Q}, far, ru), ca,
          soon(S.h_r(e), item, quick, p, c, due, fresh, awake(j, fresh, item, quick, due, 0n, c, Se.todo_of(w), Se.done_of(w), dn, q), ru), wn))), q, st)), (hm, (wn, (cv, (ma, (dn, fu)))))))))

def went_most(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, w: Li.Went(g, owed, q, k, h)) -> T.Le(h, Nat.mul(5n, q)):
  (a, b) = w
  a

def paid_three({CX}, +k: Nat, +c: B.Cell, +c0: B.Cell, +pp: Nat, +lv: Nat, +h: Nat, {SH}, {FH}, +far: T.Le({TOP}, Nat.mul(4n, {Q})), +free: {{Sp.r_cap(S.h_r(e)) == Sp.Free{{}} : Sp.Caps}}, +gc: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}}, +g3: {{List.get(&2, B.Cell, S.h_olds(e), j) == Some{{c0}} : Maybe<&2, B.Cell>}},
  +fit: Sp.Fit(S.h_r(e), p, {HD("fresh","due","0n")}, c, c0), +q: Sp.Queue(j, {HD("fresh","due","0n")}, c, Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w)), +cv: Arr.Covered(h, {Q}, 1n+pp, lv), +wn: Li.Went(g, Sp.r_owed(S.h_r(e)), {Q}, k, h)) -> Paid({D}, k, pp, lv, w):
  paid_note({NM}, w, due, fresh, k, c, c0, pp, lv, h, {", ".join(SN)}, st, ca, ma, dn, fu, far, free, gc, g3, fit, q, cv, went_most(g, Sp.r_owed(S.h_r(e)), {Q}, k, h, wn), wn)

def paid_two({CX}, +k: Nat, +c: B.Cell, +c0: B.Cell, +pp: Nat, +lv: Nat, +h: Nat, {SH}, {FH}, +far: T.Le({TOP}, Nat.mul(4n, {Q})), +free: {{Sp.r_cap(S.h_r(e)) == Sp.Free{{}} : Sp.Caps}}, +gc: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}}, +g3: {{List.get(&2, B.Cell, S.h_olds(e), j) == Some{{c0}} : Maybe<&2, B.Cell>}},
  +fit: Sp.Fit(S.h_r(e), p, {HD("fresh","due","0n")}, c, c0), +q: Sp.Queue(j, {HD("fresh","due","0n")}, c, Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w)), +cv: Arr.Covered(h, {Q}, 1n+pp, lv), ar: Arr.Arrival(g, Sp.r_owed(S.h_r(e)), {Q}, k, h, {SHUT})) -> Paid({D}, k, pp, lv, w):
  paid_three({NM}, w, due, fresh, k, c, c0, pp, lv, h, {", ".join(SN)}, st, ca, ma, dn, fu, far, free, gc, g3, fit, q, cv, Li.line_went(g, Sp.r_owed(S.h_r(e)), {Q}, Sp.room(quick, False{{}}), k, h, Dr.rear(due), ca, ar))

def paid_line({CX}, +k: Nat, +c: B.Cell, +c0: B.Cell, {CT}, {SH}, {FH}, {SUPT()}, +gc: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}}, +g3: {{List.get(&2, B.Cell, S.h_olds(e), j) == Some{{c0}} : Maybe<&2, B.Cell>}},
  +fit: Sp.Fit(S.h_r(e), p, {HD("fresh","due","0n")}, c, c0), +q: Sp.Queue(j, {HD("fresh","due","0n")}, c, Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w)),
  cr: Dt.Credited(g, Sp.r_owed(S.h_r(e)), {Q}, k, 1n+pp, {LV}, {SHUT})) -> Paid({D}, k, pp, {LV}, w):
  (+h, cx) = cr
  (ar, cv) = cx
  paid_two({NM}, w, due, fresh, k, c, c0, pp, {LV}, h, {", ".join(SN)}, st, ca, ma, dn, fu, far, free, gc, g3, fit, q, cv, ar)

def paid_end({CX}, +k: Nat, +c: B.Cell, {CT}, {SH}, +ru: {RUNS}, +gc: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}},
  end: Either<&2, &2, T.Le(1n+rest, 1n), {{B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w) == None{{}} : {MB}}}>, va: Mo.Valves(S.h_parts(e), B.cells_of(w))) -> T.Le(1n+rest, 1n) | {SHUT}:
  match end:
    case Inl{{h}}:
      Inl{{h}}
    case Inr{{+h}}:
      Inr{{refused_is({NM}, w, due, fresh, c, B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w), {", ".join(SN)}, gc, ru, h, Mo.give_is(S.h_parts(e), t, entry, dir, B.supply(back), item, w, va))}}

def sum_ones(+r: Nat, +k: Nat, +a: Nat, +e: {{Nat.add(r, Nat.mul(k, 1n)) == a : Nat}}) -> {{Nat.add(r, k) == a : Nat}}:
  %A.mul_one(k) : {{Nat.add(r, _) == a : Nat}}
  e

def paid_found({CX}, +k: Nat, {CT}, {SH}, {FH}, {SUPT()}, +sum: {{Nat.add(rest, Nat.mul(k, 1n)) == Nat.add(M.ones(came), l) : Nat}}, +end: Either<&2, &2, T.Le(1n+rest, 1n), {{B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w) == None{{}} : {MB}}}>,
  fo: Sp.Found(S.h_r(e), Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w), j, j, {HD("fresh","due","0n")}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Paid({D}, k, pp, {LV}, w):
  (+p1, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, g3) = g23
  (+fit1, q) = r4
  +fit = {{(%De.same_part(S.h_parts(e), j, p1, p, g1, gp) : Sp.Fit(S.h_r(e), _, {HD("fresh","due","0n")}, c, c0)
    fit1) : Sp.Fit(S.h_r(e), p, {HD("fresh","due","0n")}, c, c0)}}
  +ru = {{Bo.head_runs(S.h_r(e), p, c, c0, fresh, item, quick, due, 0n, fit) : {RUNS}}}
  paid_line({NM}, w, due, fresh, k, c, c0, {CN}, {", ".join(SN)}, st, ca, ma, dn, fu, {SUPN}, g2, g3, fit, q,
    Dt.credit_on(g, Sp.r_owed(S.h_r(e)), {Q}, k, n, pp, l, dd, came, rest, {SHUT}, qp, cov, inn, was, low, sum_ones(rest, k, Nat.add(M.ones(came), l), sum),
      paid_end({NM}, w, due, fresh, k, c, {CN}, {", ".join(SN)}, ru, g2, end, S.b_valves(e, {YS("fresh","due")}, B.cells_of(w), Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, None{{}}, {YS("fresh","due")}, w, st)))))

def paid_own({PAR}, +k: Nat, +w: B.Work, {CT}, +due: Dr.Due, +fresh: Bool, {FH}, {SUPT()}, +sum: {{Nat.add(rest, Nat.mul(k, 1n)) == Nat.add(M.ones(came), l) : Nat}}, +end: Either<&2, &2, T.Le(1n+rest, 1n), {{B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w) == None{{}} : {MB}}}>, own: Way({D})) -> Paid({D}, k, pp, {LV}, w):
  (+gears, s1) = own
  (+long, s2) = s1
  (+gx, s3) = s2
  (+gp, s4) = s3
  (+ev, s5) = s4
  (+so, s6) = s5
  (+most, s7) = s6
  (+gap, way) = s7
  paid_found({NM}, w, due, fresh, k, {CN}, {", ".join(SN)}, st, ca, ma, dn, fu, {SUPN}, sum, end, Fi.found(e, None{{}}, {YS("fresh","due")}, w, j, {HD("fresh","due","0n")}, get_set(xs, j, x, {HD("fresh","due","0n")}, gx), st))

def paid_fed({PAR}, +k: Nat, +w: B.Work, {CT}, {SUPT()}, +sum: {{Nat.add(rest, Nat.mul(k, 1n)) == Nat.add(M.ones(came), l) : Nat}}, +end: Either<&2, &2, T.Le(1n+rest, 1n), {{B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w) == None{{}} : {MB}}}>, h: Fed({D}, k, w)) -> Paid({D}, k, pp, {LV}, w):
  (set, h1) = h
  (+due, h2) = h1
  (+fresh, h3) = h2
  (+st, h4) = h3
  (+ca, h5) = h4
  (+ma, h6) = h5
  (+dn, fu) = h6
  paid_own({NM}, k, w, {CN}, due, fresh, st, ca, ma, dn, fu, {SUPN}, sum, end, set)

# What an inlet leaves behind. came: an item came in this tick, l: those that
# waited, dd: the part of the next one that the supply still owes.
law paid_is:
  @@FORS@@
  for +k: Nat
  for +w: B.Work
  for +came: Bool
  for +n: Nat
  for +pp: Nat
  for +l: Nat
  for +dd: Nat
  for +rest: Nat
  @@SUPS@@
  for h: Fl.Filled(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), {D}, 1n, Nat.add(M.ones(came), l), B.Fill{{rest, k, w}})
  Paid({D}, k, pp, {LV}, w)

def paid_is({N2}, k, w, {CN}, {SUPN}, h):
  (fe, h1) = h
  (sum, end) = h1
  paid_fed({NM}, k, w, {CN}, {SUPN}, sum, end, fe)
'''
OTHER=""
ct=dict(Smelt=5,Held=7,Lanes=5,Stock=8,Flips=4,Lift=3,Tray=6,Still=0)
for k,n in ct.items():
    v=", ".join(f"x{i}" for i in range(n)); pv=", ".join(f"+x{i}" for i in range(n))
    OTHER+=f"    case B.{k}{{{pv}}}:\n      A.false_true(Equal.cong(B.Cell, Bool, x => La.is_belt(x), B.{k}{{{v}}}, Sp.belt_cell(B.{k}{{{v}}}), b))\n"
H=H.replace('@@FORS@@','\n  '.join(f'for +{a}: {b}' for a,b in DF)).replace('@@SUPS@@','\n  '.join('for '+x for x in re.split(r', (?=\+\w+: T\.Le|\+\w+: Arr|\+free)',SUPT())))
H=H.replace("@@OTHER@@\n",OTHER+"\n")
EX2=EX+[f"import ./{f}.bend as {n}" for f,n in [("ThreeDebt","Dt"),("AutoList","Ls"),("AutoFeed","Fd")]]
import re
def qual(H):
    for n in ["Dock{","site(","Way(","Fed(","get_set(","set_set(","awake(","due_few(","many_of("]:
        H=re.sub(r"(?<![\w.])"+re.escape(n),"Fd."+n,H)
    return H
if __name__=="__main__":
    H=qual(H); H=re.sub(r"(?<![\w.])d: Dock\b","d: Fd.Dock",H); H=re.sub(r"~Dock\b","~Fd.Dock",H)
    open('/home/user/mindustry-wiki/model/AutoPaid.bend','w').write(imports(H,EX2)+H)
