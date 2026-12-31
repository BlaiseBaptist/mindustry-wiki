import Base
import ./Arith.bend as A
import ./GenAutoDoor.bend as D
import ./GenAutoCert.bend as C
import ./GenBlocks.bend as G
import ./GenAutoCount.bend as Co
import ./GenAutoFire.bend as Fi
import ./GenAutoOutlet.bend as Ou
import ./GenAutoPut.bend as Pu
import ./GenAutoSell.bend as Sl
import ./GenAutoSold.bend as Sd
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenAutoStow.bend as Sw
import ./GenAutoTally.bend as Ta
import ./Blocks.bend as B
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./GenAutoOven.bend as Ov
import ./GenAutoPay.bend as Pa
import ./GenAutoGoes.bend as Go
import ./Stock.bend as St
import ./Timing.bend as T

# What is kept while a maker hands over what it made, one item after another: AutoBooks' first part for any recipe.

# i: the maker, near: its neighbours, x0: its spot, that keeps its old value. xs:
# the spots at the start. o: its outlet, that owes g rounds for an item.
type Owner is Data:
  Owner{e: S.Hall, t: B.Tick, i: Nat, near: +List<B.Way>, xs: +List<C.Spot>, x0: C.Spot, item: Nat, m: Nat, o: Nat, g: Nat, quick: Bool, side: Bool, z: Pu.Sizes, n: Nat, top: Nat, had: Nat}

def oven(u: Owner) -> Ov.Oven:
  match u:
    case Owner{+e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}:
      Ov.Oven{S.h_parts(e), t, i, near, Sp.r_mk(S.h_r(e))}

# had: sold before.
def had_of(u: Owner) -> Nat:
  match u:
    case Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}:
      had

# What was checked of its ways.
def Fixed(+u: Owner) -> Data:
  match u:
    case Owner{+e, +t, +i, +near, +xs, +x0, +item, +m, +o, +g, +quick, +side, +z, +n, +top, +had}:
      M.Both(M.Both(M.Yes(D.is_make(Some{x0})), T.Le(1n, g)), M.Both(M.Both(M.Yes(Sw.sort_of(List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), o), quick, side)), Pu.Gears(S.h_r(e), z)),
        M.Both(M.Yes(D.all_ways(near, D.Drops{o, g, quick, side}, S.h_parts(e), i, G.makes_of(Sp.r_mk(S.h_r(e))))), Go.Free(Sp.r_mk(S.h_r(e))))))

def Now(+u: Owner, +k: Nat, +w: G.Work, +ys: +List<C.Spot>) -> Data:
  match u:
    case Owner{+e, +t, +i, +near, +xs, +x0, +item, +m, +o, +g, +quick, +side, +z, +n, +top, +had}:
      M.Both(Pu.Stand(e, Some{i}, ys, w), M.Both({Co.five(S.h_q(e), ys, item, m) == Co.more_worth(Nat.mul(G.ticks_of(Sp.r_mk(S.h_r(e))), k), Co.five(S.h_q(e), xs, item, m)) : Co.Five},
        M.Both({List.get(&2, C.Spot, ys, i) == Some{x0} : Maybe<&2, C.Spot>}, M.Both(St.OneOf({k == 0n : Nat}, T.Le(1n, Ta.open_in(ys, o))),
          M.Both(Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), ys, o, Pa.given(Ta.pace_of(S.h_q(e)), g, k)), Sw.Room(n, top, List.get(&2, C.Spot, ys, o), w))))))

# k items left.
def Gives(+u: Owner, +k: Nat, +w: G.Work) -> Data:
  M.Both(M.Both(Fixed(u), T.Le(had_of(u), Sl.sold_of(w))), Sigma<&2, &2, +List<C.Spot>, +ys => Now(u, k, w, ys)>)

def gives_valves(+u: Owner, +k: Nat, +w: G.Work, +h: Gives(u, k, w)) -> Mo.Valves(Ov.parts_of(oven(u)), G.cells_of(w)):
  match u:
    case Owner{+e, +t, +i, +near, +xs, +x0, +item, +m, +o, +g, +quick, +side, +z, +n, +top, +had}:
      (l, s) = h
      (+ys, r) = s
      (+st, r1) = r
      S.b_valves(e, ys, G.cells_of(w), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{i}, ys, w, st))

def near_all(ws: +List<B.Way>, +y: B.Way, +q: D.Test, +ps: +List<G.Part>, +i: Nat, +item: Nat, +h: M.Yes(D.all_ways(ws, q, ps, i, item)), n: Mo.Near(y, ws)) -> M.Yes(D.every(q, D.beyond(ps, i, item, y))):
  match ws:
    case Nil{}:
      Empty.absurd(M.Yes(D.every(q, D.beyond(ps, i, item, y))), n)
    case Con{+x, +r}:
      match n:
        case Inl{e}:
          %e : M.Yes(D.every(q, D.beyond(ps, i, item, _)))
          M.left(D.every(q, D.beyond(ps, i, item, x)), D.all_ways(r, q, ps, i, item), h)
        case Inr{j}:
          near_all(r, y, q, ps, i, item, M.right(D.every(q, D.beyond(ps, i, item, x)), D.all_ways(r, q, ps, i, item), h), j)

def beyond_real(+ps: +List<G.Part>, +i: Nat, +item: Nat, y: B.Way) -> Mo.Real(ps, Mo.beyond(ps, B.plain(i), item, y)):
  match y:
    case B.Way{+to, +dir}:
      Mo.outs_real(3n, G.part_at(ps, Some{to}), ps, Some{to}, dir, B.plain(i), item, {==})

def same_beyond(+ps: +List<G.Part>, +i: Nat, +item: Nat, y: B.Way) -> {Mo.beyond(ps, B.plain(i), item, y) == D.beyond(ps, i, item, y) : +List<Mo.Door>}:
  match y:
    case B.Way{+to, +dir}:
      {==}

def worth_twice(+t: Nat, +k: Nat, a: Co.Five) -> {Co.more_worth(t, Co.more_worth(Nat.mul(t, k), a)) == Co.more_worth(Nat.mul(t, 1n+k), a) : Co.Five}:
  match a:
    case Co.Five{+h, +o, +y, +d, +w}:
      %Equal.sym(Nat, Nat.mul(t, 1n+k), Nat.add(t, Nat.mul(t, k)), A.mul_succ(t, k)) : {Co.Five{h, o, y, d, Nat.add(Nat.add(w, Nat.mul(t, k)), t)} == Co.Five{h, o, y, d, Nat.add(w, _)} : Co.Five}
      %Equal.sym(Nat, Nat.add(Nat.add(w, Nat.mul(t, k)), t), Nat.add(w, Nat.add(Nat.mul(t, k), t)), A.add_assoc(w, Nat.mul(t, k), t)) : {Co.Five{h, o, y, d, _} == Co.Five{h, o, y, d, Nat.add(w, Nat.add(t, Nat.mul(t, k)))} : Co.Five}
      %A.add_comm(t, Nat.mul(t, k)) : {Co.Five{h, o, y, d, Nat.add(w, _)} == Co.Five{h, o, y, d, Nat.add(w, Nat.add(t, Nat.mul(t, k)))} : Co.Five}
      {==}

def given_turn(+t: Nat, +g: Nat, +k: Nat) -> {Pa.given(t, g, 1n+k) == Nat.add(Nat.mul(t, Nat.mul(5n, g)), Pa.given(t, g, k)) : Nat}:
  %A.mul_comm(Nat.mul(5n, g), t) : {Pa.given(t, g, 1n+k) == Nat.add(_, Pa.given(t, g, k)) : Nat}
  Pa.given_more(t, g, k)

def gives_on(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<C.Spot>, +x0: C.Spot, +item: Nat, +m: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n: Nat, +top: Nat, +had: Nat, +k: Nat, +v: G.Work, +ys: +List<C.Spot>, +fi: M.Both(Fixed(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}), T.Le(had, Sl.sold_of(v))), +sum: {Co.five(S.h_q(e), ys, item, m) == Co.more_worth(Nat.mul(G.ticks_of(Sp.r_mk(S.h_r(e))), k), Co.five(S.h_q(e), xs, item, m)) : Co.Five},
  h: Sw.Stows(e, Some{i}, ys, i, x0, item, m, n, top, o, g, Pa.given(Ta.pace_of(S.h_q(e)), g, k), v)) -> Gives(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}, 1n+k, v):
  (+zs, h1) = h
  (st, h2) = h1
  (+five, h3) = h2
  (get, h4) = h3
  (+op0, h5) = h4
  (+ou, fu) = h5
  (fi, (zs, (st, (Equal.trans(Co.Five, Co.five(S.h_q(e), zs, item, m), Co.more_worth(G.ticks_of(Sp.r_mk(S.h_r(e))), Co.five(S.h_q(e), ys, item, m)), Co.more_worth(Nat.mul(G.ticks_of(Sp.r_mk(S.h_r(e))), 1n+k), Co.five(S.h_q(e), xs, item, m)), five,
      (%Equal.sym(Co.Five, Co.five(S.h_q(e), ys, item, m), Co.more_worth(Nat.mul(G.ticks_of(Sp.r_mk(S.h_r(e))), k), Co.five(S.h_q(e), xs, item, m)), sum) : {Co.more_worth(G.ticks_of(Sp.r_mk(S.h_r(e))), _) == Co.more_worth(Nat.mul(G.ticks_of(Sp.r_mk(S.h_r(e))), 1n+k), Co.five(S.h_q(e), xs, item, m)) : Co.Five}
        worth_twice(G.ticks_of(Sp.r_mk(S.h_r(e))), k, Co.five(S.h_q(e), xs, item, m)))),
    (get, (Inr{M.fst(T.Le(1n, Ta.open_in(zs, o)), T.Le(1n, Sw.laden(List.get(&2, C.Spot, zs, o))), op0)}, ((%Equal.sym(Nat, Pa.given(Ta.pace_of(S.h_q(e)), g, 1n+k), Nat.add(Nat.mul(Ta.pace_of(S.h_q(e)), Nat.mul(5n, g)), Pa.given(Ta.pace_of(S.h_q(e)), g, k)), given_turn(Ta.pace_of(S.h_q(e)), g, k)) : Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), zs, o, _)
      ou), Inr{(M.snd(T.Le(1n, Ta.open_in(zs, o)), T.Le(1n, Sw.laden(List.get(&2, C.Spot, zs, o))), op0), fu)})))))))

def gives_go(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<C.Spot>, +x0: C.Spot, +item: Nat, +m: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n: Nat, +top: Nat, +had: Nat, +k: Nat, +w: G.Work, +v: G.Work, +h: Gives(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}, k, w), l: T.Le(had, Sl.sold_of(v)) & Ov.Sends(oven(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}), w, v)) -> Gives(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}, 1n+k, v):
  (fh, s) = h
  (+fi, hd) = fh
  (+a, b) = fi
  (+me, gs) = a
  (c, b2) = b
  (+so, gears) = c
  (+ev, fr) = b2
  (+ys, r) = s
  (+st, r1) = r
  (+sum, r2) = r1
  (+get, r3) = r2
  (op, r4) = r3
  (+ou, fu) = r4
  (+hv, l0) = l
  (+y, l1) = l0
  (nr, l2) = l1
  gives_on(e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had, k, v, ys, (fi, hv), sum,
    Sw.stows_is(e, Some{i}, ys, i, x0, item, m, n, top, o, g, quick, side, Pa.given(Ta.pace_of(S.h_q(e)), g, k), z, gears, w, t, Mo.beyond(S.h_parts(e), B.plain(i), G.makes_of(Sp.r_mk(S.h_r(e))), y), v, get, me, fr, gs, st, ou, fu, so, beyond_real(S.h_parts(e), i, G.makes_of(Sp.r_mk(S.h_r(e))), y),
      (%Equal.sym(+List<Mo.Door>, Mo.beyond(S.h_parts(e), B.plain(i), G.makes_of(Sp.r_mk(S.h_r(e))), y), D.beyond(S.h_parts(e), i, G.makes_of(Sp.r_mk(S.h_r(e))), y), same_beyond(S.h_parts(e), i, G.makes_of(Sp.r_mk(S.h_r(e))), y)) : M.Yes(D.every(D.Drops{o, g, quick, side}, _))
        near_all(near, y, D.Drops{o, g, quick, side}, S.h_parts(e), i, G.makes_of(Sp.r_mk(S.h_r(e))), ev, nr)), l2))

def sends_with(+x: Ov.Oven, +had: Nat, +w: G.Work, +v: G.Work, +y: B.Way, n: Mo.Near(y, Ov.near_of(x)), r: T.Le(had, Sl.sold_of(v)) & Mo.Landing(Ov.parts_of(x), Ov.tick_of(x), Ov.goal_of(x), Mo.beyond(Ov.parts_of(x), B.plain(Ov.me_of(x)), Ov.goal_of(x), y), w, v)) -> T.Le(had, Sl.sold_of(v)) & Ov.Sends(x, w, v):
  (le, l) = r
  (le, (y, (n, l)))

def sends_sold(+x: Ov.Oven, +had: Nat, +w: G.Work, +v: G.Work, +h: T.Le(had, Sl.sold_of(w)), l: Ov.Sends(x, w, v)) -> T.Le(had, Sl.sold_of(v)) & Ov.Sends(x, w, v):
  (+y, l1) = l
  (nr, l2) = l1
  sends_with(x, had, w, v, y, nr, Sd.pass_sold(had, Ov.parts_of(x), Ov.tick_of(x), Ov.goal_of(x), Mo.beyond(Ov.parts_of(x), B.plain(Ov.me_of(x)), Ov.goal_of(x), y), w, v, h, l2))

def gives_pass(+u: Owner, +k: Nat, +w: G.Work, +v: G.Work, +h: Gives(u, k, w), l: Ov.Sends(oven(u), w, v)) -> Gives(u, 1n+k, v):
  match u:
    case Owner{+e, +t, +i, +near, +xs, +x0, +item, +m, +o, +g, +quick, +side, +z, +n, +top, +had}:
      (+fh, s) = h
      gives_go(e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had, k, w, v, (fh, s), sends_sold(oven(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}), had, w, v, M.snd(Fixed(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}), T.Le(had, Sl.sold_of(w)), fh), l))

