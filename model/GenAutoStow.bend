import Base
import ./Arith.bend as A
import ./Stock.bend as St
import ./GenAutoSell.bend as Sl
import ./GenAutoCert.bend as C
import ./GenAutoInv.bend as In
import ./GenAutoRead.bend as Rd
import ./GenAutoCount.bend as Co
import ./GenAutoDoor.bend as D
import ./GenAutoDrop.bend as De
import ./GenAutoFire.bend as Fi
import ./GenAutoFuel.bend as Fu
import ./GenAutoGoes.bend as Go
import ./GenAutoOutlet.bend as Ou
import ./GenAutoPut.bend as Pu
import ./GenAutoMute.bend as Mu
import ./GenAutoShut.bend as Sh
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenAutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Timing.bend as T

# What a maker makes lands on its outlet, whatever door it takes.

# ---- The outlet's spot ----

def Drained(+xs: +List<C.Spot>, +k: Nat, +quick: Bool, +side: Bool) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Dr.Due, +due => Sigma<&2, &2, Nat, +s => {List.get(&2, C.Spot, xs, k) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}>>>

# The kind says it is an outlet of this sort.
def sort_of(x: Maybe<&2, C.Spot>, quick: Bool, side: Bool) -> Bool:
  match x:
    case Some{C.Drain{fresh, q, d, due, s}}:
      Bool.not(Bool.xor(q, quick)) && Bool.not(Bool.xor(d, side))
    case o:
      False{}

def drained_head(x: C.Spot, +r: +List<C.Spot>, quick: Bool, side: Bool, +h: M.Yes(sort_of(Some{In.kind(x)}, quick, side))) -> Drained(x <> r, 0n, quick, side):
  match x quick side:
    case C.Make{+a0, +a1, +a2, +a3, +a4, +a7, +a8} +quick +side:
      Empty.absurd(Drained(C.Make{a0, a1, a2, a3, a4, a7, a8} <> r, 0n, quick, side), M.clash(h))
    case C.Head{+a0, +a1, +a2, +a3, +a4} +quick +side:
      Empty.absurd(Drained(C.Head{a0, a1, a2, a3, a4} <> r, 0n, quick, side), M.clash(h))
    case C.Idle{+a0} +quick +side:
      Empty.absurd(Drained(C.Idle{a0} <> r, 0n, quick, side), M.clash(h))
    case C.Link{+a0, +lit, +lk, +odd, +had, +far} +quick +side:
      Empty.absurd(Drained(C.Link{a0, lit, lk, odd, had, far} <> r, 0n, quick, side), M.clash(h))
    case C.Tail{+a0, +lit, +lk, +lr, +lh, +from, +froms} +quick +side:
      Empty.absurd(Drained(C.Tail{a0, lit, lk, lr, lh, from, froms} <> r, 0n, quick, side), M.clash(h))
    case C.Rest{} +quick +side:
      Empty.absurd(Drained(C.Rest{} <> r, 0n, quick, side), M.clash(h))
    case C.Drain{+fresh, True{}, True{}, +due, +s} True{} True{}:
      (fresh, (due, (s, {==})))
    case C.Drain{+fresh, True{}, True{}, +due, +s} True{} False{}:
      Empty.absurd(Drained(C.Drain{fresh, True{}, True{}, due, s} <> r, 0n, True{}, False{}), M.clash(h))
    case C.Drain{+fresh, True{}, True{}, +due, +s} False{} True{}:
      Empty.absurd(Drained(C.Drain{fresh, True{}, True{}, due, s} <> r, 0n, False{}, True{}), M.clash(h))
    case C.Drain{+fresh, True{}, True{}, +due, +s} False{} False{}:
      Empty.absurd(Drained(C.Drain{fresh, True{}, True{}, due, s} <> r, 0n, False{}, False{}), M.clash(h))
    case C.Drain{+fresh, True{}, False{}, +due, +s} True{} True{}:
      Empty.absurd(Drained(C.Drain{fresh, True{}, False{}, due, s} <> r, 0n, True{}, True{}), M.clash(h))
    case C.Drain{+fresh, True{}, False{}, +due, +s} True{} False{}:
      (fresh, (due, (s, {==})))
    case C.Drain{+fresh, True{}, False{}, +due, +s} False{} True{}:
      Empty.absurd(Drained(C.Drain{fresh, True{}, False{}, due, s} <> r, 0n, False{}, True{}), M.clash(h))
    case C.Drain{+fresh, True{}, False{}, +due, +s} False{} False{}:
      Empty.absurd(Drained(C.Drain{fresh, True{}, False{}, due, s} <> r, 0n, False{}, False{}), M.clash(h))
    case C.Drain{+fresh, False{}, True{}, +due, +s} True{} True{}:
      Empty.absurd(Drained(C.Drain{fresh, False{}, True{}, due, s} <> r, 0n, True{}, True{}), M.clash(h))
    case C.Drain{+fresh, False{}, True{}, +due, +s} True{} False{}:
      Empty.absurd(Drained(C.Drain{fresh, False{}, True{}, due, s} <> r, 0n, True{}, False{}), M.clash(h))
    case C.Drain{+fresh, False{}, True{}, +due, +s} False{} True{}:
      (fresh, (due, (s, {==})))
    case C.Drain{+fresh, False{}, True{}, +due, +s} False{} False{}:
      Empty.absurd(Drained(C.Drain{fresh, False{}, True{}, due, s} <> r, 0n, False{}, False{}), M.clash(h))
    case C.Drain{+fresh, False{}, False{}, +due, +s} True{} True{}:
      Empty.absurd(Drained(C.Drain{fresh, False{}, False{}, due, s} <> r, 0n, True{}, True{}), M.clash(h))
    case C.Drain{+fresh, False{}, False{}, +due, +s} True{} False{}:
      Empty.absurd(Drained(C.Drain{fresh, False{}, False{}, due, s} <> r, 0n, True{}, False{}), M.clash(h))
    case C.Drain{+fresh, False{}, False{}, +due, +s} False{} True{}:
      Empty.absurd(Drained(C.Drain{fresh, False{}, False{}, due, s} <> r, 0n, False{}, True{}), M.clash(h))
    case C.Drain{+fresh, False{}, False{}, +due, +s} False{} False{}:
      (fresh, (due, (s, {==})))

def drained(xs: +List<C.Spot>, k: Nat, +quick: Bool, +side: Bool, +h: M.Yes(sort_of(List.get(&2, C.Spot, In.kinds_of(xs), k), quick, side))) -> Drained(xs, k, quick, side):
  match xs k:
    case Nil{} +k:
      Empty.absurd(Drained(Nil{}, k, quick, side), M.clash(h))
    case Con{+x, +r} 0n:
      drained_head(x, r, quick, side, h)
    case Con{+x, +r} 1n++j:
      drained(r, j, quick, side, h)

# ---- What there is ----

# An outlet holds nothing that a line does.
def ones_drain(+mk: G.Maker, +short: Nat, +item: Nat, +m: Nat, n: Nat, +i: Nat, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +fresh2: Bool, +due2: Dr.Due, +s2: Nat) ->
    {Co.ones_of(Ta.Of{mk, short}, C.Drain{fresh, quick, side, due, s}, item, m, n, i) == Co.ones_of(Ta.Of{mk, short}, C.Drain{fresh2, quick, side, due2, s2}, item, m, n, i) : +List<Nat>}:
  match n:
    case 0n:
      {==}
    case 1n++k:
      Co.cons_is(C.when(Bool.not(Nat.is_eq(i, item)), 0n), C.when(Bool.not(Nat.is_eq(i, item)), 0n), Co.ones_of(Ta.Of{mk, short}, C.Drain{fresh, quick, side, due, s}, item, m, k, 1n+i), Co.ones_of(Ta.Of{mk, short}, C.Drain{fresh2, quick, side, due2, s2}, item, m, k, 1n+i),
        {==}, ones_drain(mk, short, item, m, k, 1n+i, fresh, quick, side, due, s, fresh2, due2, s2))

def five_stow(+mk: G.Maker, +short: Nat, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +m: Nat, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +fresh2: Bool, +due2: Dr.Due, +s2: Nat, +e: {List.get(&2, C.Spot, xs, j) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>},
  +one: {Dr.many(due2) == 1n+Dr.many(due) : Nat}) -> {Co.five(Ta.Of{mk, short}, List.set(&2, C.Spot, xs, j, C.Drain{fresh2, quick, side, due2, s2}), item, m) == Co.more_worth(G.ticks_of(mk), Co.five(Ta.Of{mk, short}, xs, item, m)) : Co.Five}:
  +q = {Ta.Of{mk, short} : Ta.Of}
  +x = {C.Drain{fresh, quick, side, due, s} : C.Spot}
  +y = {C.Drain{fresh2, quick, side, due2, s2} : C.Spot}
  +ys = {List.set(&2, C.Spot, xs, j, y) : +List<C.Spot>}
  +n = {Co.items_of(q) : Nat}
  Co.five_is(Ta.sum(q, ys, Ta.InLine{item, m}), Co.others(q, ys, item, m, n, 0n), Ta.sum(q, ys, Ta.Yet{}), Ta.sum(q, ys, Ta.Did{}), Ta.sum(q, ys, Ta.Worth{}),
    Ta.sum(q, xs, Ta.InLine{item, m}), Co.others(q, xs, item, m, n, 0n), Ta.sum(q, xs, Ta.Yet{}), Ta.sum(q, xs, Ta.Did{}), Nat.add(Ta.sum(q, xs, Ta.Worth{}), G.ticks_of(mk)),
    Ta.sum_same(q, xs, j, Ta.InLine{item, m}, x, y, e, {==}), Co.others_same(q, xs, j, x, y, item, m, n, 0n, e, ones_drain(mk, short, item, m, n, 0n, fresh, quick, side, due, s, fresh2, due2, s2)), Ta.sum_same(q, xs, j, Ta.Yet{}, x, y, e, {==}), Ta.sum_same(q, xs, j, Ta.Did{}, x, y, e, {==}),
    Co.sum_more(q, xs, j, Ta.Worth{}, x, y, G.ticks_of(mk), e, (%Equal.sym(Nat, Dr.many(due2), 1n+Dr.many(due), one) : {Nat.mul(G.ticks_of(mk), _) == Nat.add(G.ticks_of(mk), Nat.mul(G.ticks_of(mk), Dr.many(due))) : Nat}
      A.mul_succ(G.ticks_of(mk), Dr.many(due)))))

# ---- One landing ----

# How many items are on an outlet.
def laden(x: Maybe<&2, C.Spot>) -> Nat:
  match x:
    case Some{C.Drain{fresh, quick, side, due, s}}:
      Dr.many(due)
    case o:
      0n

# The updates left: n, or one more once the outlet x has an item. More items there wake nothing.
def Room(+n: Nat, +top: Nat, +x: Maybe<&2, C.Spot>, +w: G.Work) -> Data:
  St.OneOf(Pu.Fuel(n, top, w), M.Both(T.Le(1n, laden(x)), Pu.Fuel(1n+n, top, w)))

def room_flip(+n: Nat, +top: Nat, +x: Maybe<&2, C.Spot>, +parts: +List<G.Part>, +w: G.Work, +ds: +List<G.Cell>, +fl: Mo.Flipped(parts, G.cells_of(w), ds), h: Room(n, top, x, w)) -> Room(n, top, x, Mo.recell(w, ds)):
  match h:
    case Inl{a}:
      Inl{Fu.fuel_flip(n, top, parts, w, ds, fl, a)}
    case Inr{b}:
      (le, a) = b
      Inr{(le, Fu.fuel_flip(1n+n, top, parts, w, ds, fl, a))}

def fewer(+a: Nat, +t: Nat, +y: Nat, +c: Nat, +x: Nat, +n: Nat, +top: Nat, +e: T.Le(Nat.add(y, c), x), h: M.Both(T.Le(Nat.add(Nat.mul(3n, a), Nat.mul(2n, x)), n), T.Le(Nat.add(t, x), top))) -> M.Both(T.Le(Nat.add(Nat.mul(3n, a), Nat.mul(2n, y)), n), T.Le(Nat.add(t, y), top)):
  (+f, +g) = h
  +le = {A.le_trans(y, Nat.add(y, c), x, A.le_add_r(y, c), e) : T.Le(y, x)}
  (A.le_trans(Nat.add(Nat.mul(3n, a), Nat.mul(2n, y)), Nat.add(Nat.mul(3n, a), Nat.mul(2n, x)), n, A.add_le_add_l(Nat.mul(3n, a), Nat.mul(2n, y), Nat.mul(2n, x), A.mul_le_mul_l(2n, y, x, le)), f),
    A.le_trans(Nat.add(t, y), Nat.add(t, x), top, A.add_le_add_l(t, y, x, le), g))

# An item on a belt that is awake.
def fuel_awake(+n: Nat, +top: Nat, w: G.Work, +j: Nat, +c: G.Cell, +d: G.Cell, +get: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +aw: {G.cell_asleep(d) == False{} : Bool}, +h: Pu.Fuel(n, top, w)) -> Pu.Fuel(n, top, G.put(j, d, False{}, w)):
  match w:
    case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      fewer(M.len(todo), Nat.add(M.len(todo), M.len(done)), In.naps(List.set(&2, G.Cell, cells, j, d)), In.nap(c), In.naps(cells), n, top, Fu.naps_set(cells, j, c, d, get, aw), h)

# The spots after it. o: the outlet, that owes g rounds more. x0: the smelter's
# spot, that has its turn.
def Stows(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +extra: Nat, +out: G.Work) -> Data:
  Sigma<&2, &2, +List<C.Spot>, +ys => M.Both(Pu.Stand(e, v, ys, out), M.Both({Co.five(S.h_q(e), ys, item, m) == Co.more_worth(G.ticks_of(Sp.r_mk(S.h_r(e))), Co.five(S.h_q(e), xs, item, m)) : Co.Five},
    M.Both({List.get(&2, C.Spot, ys, i) == Some{x0} : Maybe<&2, C.Spot>}, M.Both(M.Both(T.Le(1n, Ta.open_in(ys, o)), T.Le(1n, laden(List.get(&2, C.Spot, ys, o)))), M.Both(Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), ys, o, Nat.add(Nat.mul(Ta.pace_of(S.h_q(e)), Nat.mul(5n, g)), extra)), Pu.Fuel(1n+n, top, out))))))>

def melt_kept(q: Bool, +xs: +List<C.Spot>, +k: Nat, +i: Nat, +x: C.Spot, +x0: C.Spot, +y: C.Spot, +is0: {Nat.is_eq(k, i) == q : Bool}, +mx: M.No(D.is_make(Some{x})), +no: M.Yes(D.is_make(Some{x0})),
  +gx: {List.get(&2, C.Spot, xs, k) == Some{x} : Maybe<&2, C.Spot>}, +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}) -> {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, k, y), i) == Some{x0} : Maybe<&2, C.Spot>}:
  match q:
    case False{}:
      Equal.trans(Maybe<&2, C.Spot>, List.get(&2, C.Spot, List.set(&2, C.Spot, xs, k, y), i), List.get(&2, C.Spot, xs, i), Some{x0}, Ta.get_other(xs, k, i, y, is0), g0)
    case True{}:
      Empty.absurd({List.get(&2, C.Spot, List.set(&2, C.Spot, xs, k, y), i) == Some{x0} : Maybe<&2, C.Spot>}, A.true_false((%mx : {True{} == _ : Bool}
        %gx : {True{} == D.is_make(_) : Bool}
        %Equal.sym(Nat, k, i, A.eq_of_is_eq(k, i, is0)) : {True{} == D.is_make(List.get(&2, C.Spot, xs, _)) : Bool}
        %Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, xs, i), Some{x0}, g0) : {True{} == D.is_make(_) : Bool}
        %Equal.sym(Bool, D.is_make(Some{x0}), True{}, no) : {True{} == _ : Bool}
        {==})))

def round_some(g: Nat, +h: T.Le(1n, g)) -> T.Le(1n, Nat.mul(5n, g)):
  match g:
    case 0n:
      Empty.absurd(T.Le(1n, Nat.mul(5n, 0n)), A.false_true(h))
    case 1n++k:
      A.le_add_r(1n, Nat.add(k, Nat.mul(4n, 1n+k)))

def room_put(+n: Nat, +top: Nat, +w: G.Work, +j: Nat, +c: G.Cell, +d: G.Cell, +k: Nat, +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +aw: {G.cell_asleep(d) == False{} : Bool}, ac: T.Le(1n, k) -> {G.cell_asleep(c) == False{} : Bool},
  h: St.OneOf(Pu.Fuel(n, top, w), M.Both(T.Le(1n, k), Pu.Fuel(1n+n, top, w)))) -> Pu.Fuel(1n+n, top, G.put(j, d, G.cell_asleep(c), w)):
  match h:
    case Inl{a}:
      Fu.fuel_put(n, top, w, j, c, d, gc, aw, a)
    case Inr{a}:
      (le, f) = a
      %Equal.sym(Bool, G.cell_asleep(c), False{}, ac(le)) : Pu.Fuel(1n+n, top, G.put(j, d, _, w))
      fuel_awake(1n+n, top, w, j, c, d, gc, aw, f)

def board_fuel(+r: Sp.Rule, +n: Nat, +top: Nat, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +t: B.Tick, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, +in: Bool, +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +ru: Sp.Runs(r, G.makes_of(Sp.r_mk(r)), quick, p, c, due), h: St.OneOf(Pu.Fuel(n, top, w), M.Both(T.Le(1n, Dr.many(due)), Pu.Fuel(1n+n, top, w))),
  b: De.Boarded(r, w, j, dir, f, G.makes_of(Sp.r_mk(r)), t, quick, p, c, due, in)) -> Pu.Fuel(1n+n, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, G.makes_of(Sp.r_mk(r)), t, w)):
  (+next, b1) = b
  (+land, gr) = b1
  %Equal.sym(G.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, G.makes_of(Sp.r_mk(r)), t, w), G.put(j, G.Belt{next, Sp.low_of(c), 0n}, G.cell_asleep(c), w), land) : Pu.Fuel(1n+n, top, _)
  room_put(n, top, w, j, c, G.Belt{next, Sp.low_of(c), 0n}, Dr.many(due), gc, {==}, le => Sl.awake_belt(r, G.makes_of(Sp.r_mk(r)), quick, p, c, due, le, ru), h)

def stow_ends(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: G.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +p: G.Part, +c: G.Cell, +fresh: Bool, +due: Dr.Due, +s: Nat, +in: Bool, +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +me: M.Yes(D.is_make(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, extra), +fu: Room(n, top, List.get(&2, C.Spot, xs, o), w),
  +gx: {List.get(&2, C.Spot, xs, o) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}, +ff: Pu.Fuel(1n+n, top, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w)),
  d: De.Dropped(e, v, xs, o, quick, side, in, g, fresh, due, s, c, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w)):
  (sd, +one) = d
  +du = {En.added(due, C.apart(quick), Pu.path(in, quick)) : Dr.Due}
  +fr = {fresh || G.cell_asleep(c) : Bool}
  +y = {De.drop_to(quick, side, in, g, fresh, due, s, c) : C.Spot}
  (List.set(&2, C.Spot, xs, o, y), (sd, (five_stow(Sp.r_mk(S.h_r(e)), Sp.r_short(S.h_r(e)), xs, o, item, m, fresh, quick, side, due, s, fr, du, Nat.add(s, Nat.mul(5n, g)), gx, one),
    (melt_kept(Nat.is_eq(o, i), xs, o, i, C.Drain{fresh, quick, side, due, s}, x0, y, {==}, {==}, me, gx, g0),
      (((%Equal.sym(Nat, Ta.open_in(List.set(&2, C.Spot, xs, o, y), o), Nat.add(s, Nat.mul(5n, g)), Ta.open_at(xs, o, C.Drain{fresh, quick, side, due, s}, y, gx)) : T.Le(1n, _)
        A.le_trans(1n, Nat.mul(5n, g), Nat.add(s, Nat.mul(5n, g)), round_some(g, gs), A.le_add_l(s, Nat.mul(5n, g)))),
        (%Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, List.set(&2, C.Spot, xs, o, y), o), Some{y}, Ta.get_set(xs, o, C.Drain{fresh, quick, side, due, s}, y, gx)) : T.Le(1n, laden(_))
          %Equal.sym(Nat, Dr.many(du), 1n+Dr.many(due), one) : T.Le(1n, _)
          A.le_add_r(1n, Dr.many(due)))),
        (Ou.outlets_on(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, Nat.mul(5n, g), extra, fresh, quick, side, due, s, fr, quick, side, du, gx, round_some(g, gs), ou), ff))))))

def stow_seen(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: G.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +p: G.Part, +c: G.Cell, +fresh: Bool, +due: Dr.Due, +s: Nat, +in: Bool, +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +me: M.Yes(D.is_make(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, extra), +fu: Room(n, top, List.get(&2, C.Spot, xs, o), w),
  +gx: {List.get(&2, C.Spot, xs, o) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), o) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), o) == Some{c} : Maybe<&2, G.Cell>},
  +way: {D.way_of(Mo.Door{Some{o}, dir, f, Some{p}}) == Some{in} : Maybe<&2, Bool>}, +fits: De.Fits(g, quick, side, in), +tk: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, G.makes_of(Sp.r_mk(S.h_r(e))))), h: De.Seen(e, v, w, o, C.Drain{fresh, quick, side, due, s}, p, c)) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w)):
  (+c0, h1) = h
  (go0, h2) = h1
  (+fit, q) = h2
  stow_ends(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, dir, f, p, c, fresh, due, s, in, g0, me, gs, st, ou, fu, gx,
    board_fuel(S.h_r(e), n, top, w, o, dir, f, t, quick, p, c, due, in, gc, De.drain_runs(S.h_r(e), p, c, c0, fresh, quick, side, due, s, fit),
      (%gx : Room(n, top, _, w)
        fu),
      De.boarded_is(S.h_r(e), w, o, dir, f, G.makes_of(Sp.r_mk(S.h_r(e))), t, quick, p, c, due, in, z, gears, De.drain_runs(S.h_r(e), p, c, c0, fresh, quick, side, due, s, fit), way, gc, tk)),
    De.drop_is(e, v, xs, w, o, dir, f, t, p, c, fresh, quick, side, in, g, due, s, z, gears, gx, gp, gc, way, fits, tk, st))

# How it gets on the belt.
def stow_way(y: Maybe<&2, Bool>, +e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: G.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +p: G.Part, +c: G.Cell, +fresh: Bool, +due: Dr.Due, +s: Nat, +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +me: M.Yes(D.is_make(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, extra), +fu: Room(n, top, List.get(&2, C.Spot, xs, o), w),
  +gx: {List.get(&2, C.Spot, xs, o) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), o) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), o) == Some{c} : Maybe<&2, G.Cell>},
  +way: {D.way_of(Mo.Door{Some{o}, dir, f, Some{p}}) == y : Maybe<&2, Bool>}, +fits: M.Yes(D.fits(g, quick, side, y)), +tk: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w)):
  match y:
    case None{}:
      Empty.absurd(Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, Some{p}}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w)), M.clash(fits))
    case Some{+in}:
      stow_seen(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, dir, f, p, c, fresh, due, s, in, g0, me, gs, st, ou, fu, gx, gp, gc, way, De.fits_is(in, g, quick, side, fits), tk,
        De.seen_is(e, v, w, o, C.Drain{fresh, quick, side, due, s}, p, c, gp, gc, Fi.found(e, v, xs, w, o, C.Drain{fresh, quick, side, due, s}, gx, st)))

def stow_found(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: G.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, G.Part>, +fresh: Bool, +due: Dr.Due, +s: Nat, +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +me: M.Yes(D.is_make(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, extra), +fu: Room(n, top, List.get(&2, C.Spot, xs, o), w),
  +gx: {List.get(&2, C.Spot, xs, o) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}, +he: {List.get(&2, G.Part, S.h_parts(e), o) == part : Maybe<&2, G.Part>}, +fits: M.Yes(D.fits(g, quick, side, D.way_of(Mo.Door{Some{o}, dir, f, part}))), +tk: M.Yes(Mo.taker(part, List.get(&2, G.Cell, G.cells_of(w), o), dir, f, G.makes_of(Sp.r_mk(S.h_r(e))))),
  fo: Rd.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), o, o, C.Drain{fresh, quick, side, due, s}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, part}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w)):
  (+p, r1) = fo
  (+c, r2) = r1
  (c0, r3) = r2
  (gl, r4) = r3
  (+g1, g23) = gl
  (+g2, g3) = g23
  +hp = {Equal.trans(Maybe<&2, G.Part>, part, List.get(&2, G.Part, S.h_parts(e), o), Some{p}, Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, S.h_parts(e), o), part, he), g1) : {part == Some{p} : Maybe<&2, G.Part>}}
  %Equal.sym(Maybe<&2, G.Part>, part, Some{p}, hp) : Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, _}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w))
  stow_way(D.way_of(Mo.Door{Some{o}, dir, f, Some{p}}), e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, dir, f, p, c, fresh, due, s, g0, me, gs, st, ou, fu, gx, g1, g2, {==},
    (%hp : M.Yes(D.fits(g, quick, side, D.way_of(Mo.Door{Some{o}, dir, f, _})))
      fits),
    (%g2 : M.Yes(Mo.taker(Some{p}, _, dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))))
      %hp : M.Yes(Mo.taker(_, List.get(&2, G.Cell, G.cells_of(w), o), dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))))
      tk))

def stow_drained(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: G.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, G.Part>, +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +me: M.Yes(D.is_make(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, extra), +fu: Room(n, top, List.get(&2, C.Spot, xs, o), w), +he: {List.get(&2, G.Part, S.h_parts(e), o) == part : Maybe<&2, G.Part>},
  +fits: M.Yes(D.fits(g, quick, side, D.way_of(Mo.Door{Some{o}, dir, f, part}))), +tk: M.Yes(Mo.taker(part, List.get(&2, G.Cell, G.cells_of(w), o), dir, f, G.makes_of(Sp.r_mk(S.h_r(e))))), h: Drained(xs, o, quick, side)) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{o}, dir, f, part}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w)):
  (+fresh, h1) = h
  (+due, h2) = h1
  (+s, +gx) = h2
  stow_found(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, dir, f, part, fresh, due, s, g0, me, gs, st, ou, fu, gx, he, fits, tk, Fi.found(e, v, xs, w, o, C.Drain{fresh, quick, side, due, s}, gx, st))

def stow_door(to: Maybe<&2, Nat>, +e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: G.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, G.Part>, +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +me: M.Yes(D.is_make(Some{x0})), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, extra), +fu: Room(n, top, List.get(&2, C.Spot, xs, o), w), +he: {G.part_at(S.h_parts(e), to) == part : Maybe<&2, G.Part>}, +so: M.Yes(sort_of(List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), o), quick, side)),
  +pa: M.Yes(B.is_place(to, o) && D.fits(g, quick, side, D.way_of(Mo.Door{to, dir, f, part}))), +tk: M.Yes(Mo.taker(part, G.cell_at(G.cells_of(w), to), dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{to, dir, f, part}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w)):
  match to:
    case None{}:
      Empty.absurd(Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{None{}, dir, f, part}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w)), M.clash(pa))
    case Some{+k}:
      +ko = {A.eq_of_is_eq(k, o, M.left(Nat.is_eq(k, o), D.fits(g, quick, side, D.way_of(Mo.Door{Some{k}, dir, f, part})), pa)) : {k == o : Nat}}
      %Equal.sym(Nat, k, o, ko) : Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(Mo.Door{Some{_}, dir, f, part}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w))
      stow_drained(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, dir, f, part, g0, me, gs, st, ou, fu,
        (%ko : {List.get(&2, G.Part, S.h_parts(e), _) == part : Maybe<&2, G.Part>}
          he), (%ko : M.Yes(D.fits(g, quick, side, D.way_of(Mo.Door{Some{_}, dir, f, part})))
          M.right(Nat.is_eq(k, o), D.fits(g, quick, side, D.way_of(Mo.Door{Some{k}, dir, f, part})), pa)), (%ko : M.Yes(Mo.taker(part, List.get(&2, G.Cell, G.cells_of(w), _), dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))))
          tk), drained(xs, o, quick, side, (%Equal.sym(+List<C.Spot>, In.kinds_of(xs), S.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : M.Yes(sort_of(List.get(&2, C.Spot, _, o), quick, side))
          so)))

# ---- Whatever door it takes ----

def stow_new(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: G.Work, +t: B.Tick, +ds: +List<G.Cell>, d: Mo.Door, +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +me: M.Yes(D.is_make(Some{x0})), +fr: Go.Free(Sp.r_mk(S.h_r(e))), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, Mo.recell(w, ds)), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, extra), +fu: Room(n, top, List.get(&2, C.Spot, xs, o), Mo.recell(w, ds)), +so: M.Yes(sort_of(List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), o), quick, side)),
  +re: Mo.Real(S.h_parts(e), [d]), +tk: M.Yes(Mo.takes(G.cells_of(Mo.recell(w, ds)), G.makes_of(Sp.r_mk(S.h_r(e))), d)), +pa: M.Yes(D.passes(D.Drops{o, g, quick, side}, d))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, Mo.land(d, G.makes_of(Sp.r_mk(S.h_r(e))), t, Mo.recell(w, ds))):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      +h1 = {M.fst(Mo.Here(S.h_parts(e), to, part), Unit, re) : Mo.Here(S.h_parts(e), to, part)}
      +he = {M.fst({G.part_at(S.h_parts(e), to) == part : Maybe<&2, G.Part>}, M.Yes(Mo.plain(part)), h1) : {G.part_at(S.h_parts(e), to) == part : Maybe<&2, G.Part>}}
      stow_door(to, e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, Mo.recell(w, ds), t, dir, f, part, g0, me, gs, st, ou, fu, he, so,
        Go.not_dead(D.dead_part(part, dir, f, False{}), B.is_place(to, o) && D.fits(g, quick, side, D.way_of(Mo.Door{to, dir, f, part})), pa,
          q => A.true_false(Equal.trans(Bool, True{}, Mo.taker(part, G.cell_at(G.cells_of(Mo.recell(w, ds)), to), dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))), False{}, Equal.sym(Bool, Mo.taker(part, G.cell_at(G.cells_of(Mo.recell(w, ds)), to), dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))), True{}, tk), Sh.dead_shut(part, G.cell_at(G.cells_of(Mo.recell(w, ds)), to), dir, f, G.makes_of(Sp.r_mk(S.h_r(e))), False{}, q, Mu.mute_at(to, e, v, xs, Mo.recell(w, ds), fr, st))))), tk)

def stows_go(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +extra: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +w: G.Work, +t: B.Tick, +ds: +List<G.Cell>, +out: G.Work, +d: Mo.Door, +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +me: M.Yes(D.is_make(Some{x0})), +fr: Go.Free(Sp.r_mk(S.h_r(e))), +gs: T.Le(1n, g), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, extra), +fu: Room(n, top, List.get(&2, C.Spot, xs, o), w), +so: M.Yes(sort_of(List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), o), quick, side)),
  +fl: Mo.Flipped(S.h_parts(e), G.cells_of(w), ds), +tk: M.Yes(Mo.takes(G.cells_of(w), G.makes_of(Sp.r_mk(S.h_r(e))), d)), +eq: {out == Mo.land(d, G.makes_of(Sp.r_mk(S.h_r(e))), t, Mo.recell(w, ds)) : G.Work}, both: M.Both(Mo.Real(S.h_parts(e), [d]), M.Yes(D.passes(D.Drops{o, g, quick, side}, d)))) -> Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, out):
  (+r1, +pa) = both
  %Equal.sym(G.Work, out, Mo.land(d, G.makes_of(Sp.r_mk(S.h_r(e))), t, Mo.recell(w, ds)), eq) : Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, _)
  stow_new(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, ds, d, g0, me, fr, gs, Fu.stand_flip(e, v, xs, w, ds, fl, st), ou, room_flip(n, top, List.get(&2, C.Spot, xs, o), S.h_parts(e), w, ds, fl, fu), so, r1,
    (%Equal.sym(+List<G.Cell>, G.cells_of(Mo.recell(w, ds)), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, G.makes_of(Sp.r_mk(S.h_r(e))), d))
      Go.door_in(d, S.h_parts(e), G.cells_of(w), ds, G.makes_of(Sp.r_mk(S.h_r(e))), fl, r1, tk)), pa)

law stows_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<C.Spot>
  for +i: Nat
  for +x0: C.Spot
  for +item: Nat
  for +m: Nat
  for +n: Nat
  for +top: Nat
  for +o: Nat
  for +g: Nat
  for +quick: Bool
  for +side: Bool
  for +extra: Nat
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +w: G.Work
  for +t: B.Tick
  for +es: +List<Mo.Door>
  for +out: G.Work
  for +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}
  for +me: M.Yes(D.is_make(Some{x0}))
  for +fr: Go.Free(Sp.r_mk(S.h_r(e)))
  for +gs: T.Le(1n, g)
  for +st: Pu.Stand(e, v, xs, w)
  for +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, extra)
  for +fu: Room(n, top, List.get(&2, C.Spot, xs, o), w)
  for +so: M.Yes(sort_of(List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), o), quick, side))
  for +re: Mo.Real(S.h_parts(e), es)
  for +ev: M.Yes(D.every(D.Drops{o, g, quick, side}, es))
  for l: Mo.Landing(S.h_parts(e), t, G.makes_of(Sp.r_mk(S.h_r(e))), es, w, out)
  Stows(e, v, xs, i, x0, item, m, n, top, o, g, extra, out)

def stows_is(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, es, out, g0, me, fr, gs, st, ou, fu, so, re, ev, l):
  (+ds, l1) = l
  (+d, l2) = l1
  (+fl, l3) = l2
  (in, l4) = l3
  (tk, eq) = l4
  stows_go(e, v, xs, i, x0, item, m, n, top, o, g, quick, side, extra, z, gears, w, t, ds, out, d, g0, me, fr, gs, st, ou, fu, so, fl, tk, eq, Go.in_both(D.Drops{o, g, quick, side}, S.h_parts(e), es, d, re, ev, in))
