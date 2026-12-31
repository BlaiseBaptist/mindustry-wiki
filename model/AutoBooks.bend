import Base
import ./Arith.bend as A
import ./AutoCount.bend as Co
import ./AutoFire.bend as Fi
import ./AutoOpen.bend as Op
import ./AutoOutlet.bend as Ou
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSell.bend as Sl
import ./AutoSold.bend as Sd
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoStow.bend as Sw
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Oven.bend as Ov
import ./Stock.bend as St
import ./Timing.bend as T

# The whole update of a smelter: what it cooks and what it hands over. The books
# are those of ThreeRuns.bend, for any print.

# ---- What is kept while silicon leaves ----

# i: the smelter, near: its neighbours, x0: its spot, that keeps its old value. xs:
# the spots at the start. o: its outlet, that owes g rounds for an item.
type Owner is Data:
  Owner{e: S.Hall, t: B.Tick, i: Nat, near: +List<B.Way>, xs: +List<Sp.Spot>, x0: Sp.Spot, item: M.Item, m: Nat, o: Nat, g: Nat, quick: Bool, side: Bool, z: Pu.Sizes, n: Nat, top: Nat, had: Nat}

def oven(u: Owner) -> Ov.Oven:
  match u:
    case Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}:
      Ov.Oven{S.h_parts(e), t, i, near}

def ts(u: Owner) -> M.Timing:
  match u:
    case Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}:
      Sp.r_t(S.h_r(e))

# had: sold before.
def had_of(u: Owner) -> Nat:
  match u:
    case Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}:
      had

# What was checked of its ways.
def Fixed(+u: Owner) -> Data:
  match u:
    case Owner{+e, +t, +i, +near, +xs, +x0, +item, +m, +o, +g, +quick, +side, +z, +n, +top, +had}:
      M.Both(M.Both(M.Yes(Pl.is_melt(Some{x0})), T.Le(1n, g)), M.Both(M.Both(M.Yes(Sw.sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side)), Pu.Gears(S.h_r(e), z)),
        M.Yes(Pl.all_ways(near, Pl.Drops{o, g, quick, side}, S.h_parts(e), i))))

def Now(+u: Owner, +k: Nat, +w: B.Work, +ys: +List<Sp.Spot>) -> Data:
  match u:
    case Owner{+e, +t, +i, +near, +xs, +x0, +item, +m, +o, +g, +quick, +side, +z, +n, +top, +had}:
      M.Both(Pu.Stand(e, Some{i}, ys, w), M.Both({Co.five(ys, item, m) == Co.more_worth(Nat.mul(40n, k), Co.five(xs, item, m)) : Co.Five},
        M.Both({List.get(&2, Sp.Spot, ys, i) == Some{x0} : Maybe<&2, Sp.Spot>}, M.Both(St.OneOf({k == 0n : Nat}, T.Le(1n, Ta.open_in(ys, o))),
          M.Both(Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, o, Ou.given(g, k)), Pu.Fuel(Nat.add(k, n), top, w))))))

# k silicon left.
def Gives(+u: Owner, +k: Nat, +w: B.Work) -> Data:
  M.Both(M.Both(Fixed(u), T.Le(had_of(u), Sl.sold_of(w))), Sigma<&2, &2, +List<Sp.Spot>, +ys => Now(u, k, w, ys)>)

def gives_valves(+u: Owner, +k: Nat, +w: B.Work, +h: Gives(u, k, w)) -> Mo.Valves(Ov.parts_of(oven(u)), B.cells_of(w)):
  match u:
    case Owner{+e, +t, +i, +near, +xs, +x0, +item, +m, +o, +g, +quick, +side, +z, +n, +top, +had}:
      (l, s) = h
      (+ys, r) = s
      (+st, r1) = r
      S.b_valves(e, ys, B.cells_of(w), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{i}, ys, w, st))

def near_all(ws: +List<B.Way>, +y: B.Way, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +h: M.Yes(Pl.all_ways(ws, q, ps, i)), n: Mo.Near(y, ws)) -> M.Yes(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), y))):
  match ws:
    case Nil{}:
      Empty.absurd(M.Yes(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), y))), n)
    case Con{+x, +r}:
      match n:
        case Inl{e}:
          %e : M.Yes(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), _)))
          M.left(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), x)), Pl.all_ways(r, q, ps, i), h)
        case Inr{j}:
          near_all(r, y, q, ps, i, M.right(Pl.every(q, Pl.beyond(ps, i, Pl.about(q), x)), Pl.all_ways(r, q, ps, i), h), j)

def beyond_real(+ps: +List<B.Part>, +i: Nat, +item: M.Item, y: B.Way) -> Mo.Real(ps, Mo.beyond(ps, B.plain(i), item, y)):
  match y:
    case B.Way{+to, +dir}:
      Mo.outs_real(3n, B.part_at(ps, Some{to}), ps, Some{to}, dir, B.plain(i), item, {==})

def same_beyond(+ps: +List<B.Part>, +i: Nat, +item: M.Item, y: B.Way) -> {Mo.beyond(ps, B.plain(i), item, y) == Pl.beyond(ps, i, item, y) : +List<Mo.Door>}:
  match y:
    case B.Way{+to, +dir}:
      {==}

def worth_twice(+k: Nat, a: Co.Five) -> {Co.more_worth(40n, Co.more_worth(Nat.mul(40n, k), a)) == Co.more_worth(Nat.mul(40n, 1n+k), a) : Co.Five}:
  match a:
    case Co.Five{+h, +o, +y, +d, +w}:
      %Equal.sym(Nat, Nat.mul(40n, 1n+k), Nat.add(40n, Nat.mul(40n, k)), A.mul_succ(40n, k)) : {Co.Five{h, o, y, d, Nat.add(Nat.add(w, Nat.mul(40n, k)), 40n)} == Co.Five{h, o, y, d, Nat.add(w, _)} : Co.Five}
      %Equal.sym(Nat, Nat.add(Nat.add(w, Nat.mul(40n, k)), 40n), Nat.add(w, Nat.add(Nat.mul(40n, k), 40n)), A.add_assoc(w, Nat.mul(40n, k), 40n)) : {Co.Five{h, o, y, d, _} == Co.Five{h, o, y, d, Nat.add(w, Nat.add(40n, Nat.mul(40n, k)))} : Co.Five}
      %A.add_comm(40n, Nat.mul(40n, k)) : {Co.Five{h, o, y, d, Nat.add(w, _)} == Co.Five{h, o, y, d, Nat.add(w, Nat.add(40n, Nat.mul(40n, k)))} : Co.Five}
      {==}

def gives_on(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +x0: Sp.Spot, +item: M.Item, +m: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n: Nat, +top: Nat, +had: Nat, +k: Nat, +v: B.Work, +ys: +List<Sp.Spot>, +fi: M.Both(Fixed(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}), T.Le(had, Sl.sold_of(v))), +sum: {Co.five(ys, item, m) == Co.more_worth(Nat.mul(40n, k), Co.five(xs, item, m)) : Co.Five},
  h: Sw.Stows(e, Some{i}, ys, i, x0, item, m, Nat.add(k, n), top, o, g, Ou.given(g, k), v)) -> Gives(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}, 1n+k, v):
  (+zs, h1) = h
  (st, h2) = h1
  (+five, h3) = h2
  (get, h4) = h3
  (+op, h5) = h4
  (+ou, fu) = h5
  (fi, (zs, (st, (Equal.trans(Co.Five, Co.five(zs, item, m), Co.more_worth(40n, Co.five(ys, item, m)), Co.more_worth(Nat.mul(40n, 1n+k), Co.five(xs, item, m)), five,
      (%Equal.sym(Co.Five, Co.five(ys, item, m), Co.more_worth(Nat.mul(40n, k), Co.five(xs, item, m)), sum) : {Co.more_worth(40n, _) == Co.more_worth(Nat.mul(40n, 1n+k), Co.five(xs, item, m)) : Co.Five}
        worth_twice(k, Co.five(xs, item, m)))),
    (get, (Inr{op}, ((%Equal.sym(Nat, Ou.given(g, 1n+k), Nat.add(Nat.mul(40n, Nat.mul(5n, g)), Ou.given(g, k)), Ou.given_more(g, k)) : Ta.Outlets(Pl.p_outs(S.h_p(e)), zs, o, _)
      ou), fu)))))))

def gives_go(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +x0: Sp.Spot, +item: M.Item, +m: Nat, +o: Nat, +g: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n: Nat, +top: Nat, +had: Nat, +k: Nat, +w: B.Work, +v: B.Work, +h: Gives(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}, k, w), l: T.Le(had, Sl.sold_of(v)) & Ov.Sends(oven(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}), w, v)) -> Gives(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}, 1n+k, v):
  (fh, s) = h
  (+fi, hd) = fh
  (+a, b) = fi
  (+me, gs) = a
  (c, ev) = b
  (+so, gears) = c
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
    Sw.stows_is(e, Some{i}, ys, i, x0, item, m, Nat.add(k, n), top, o, g, quick, side, Ou.given(g, k), z, gears, w, t, Mo.beyond(S.h_parts(e), B.plain(i), M.Silicon{}, y), v, get, me, gs, st, ou, fu, so, beyond_real(S.h_parts(e), i, M.Silicon{}, y),
      (%Equal.sym(+List<Mo.Door>, Mo.beyond(S.h_parts(e), B.plain(i), M.Silicon{}, y), Pl.beyond(S.h_parts(e), i, M.Silicon{}, y), same_beyond(S.h_parts(e), i, M.Silicon{}, y)) : M.Yes(Pl.every(Pl.Drops{o, g, quick, side}, _))
        near_all(near, y, Pl.Drops{o, g, quick, side}, S.h_parts(e), i, ev, nr)), l2))

def sends_with(+x: Ov.Oven, +had: Nat, +w: B.Work, +v: B.Work, +y: B.Way, n: Mo.Near(y, Ov.near_of(x)), r: T.Le(had, Sl.sold_of(v)) & Mo.Landing(Ov.parts_of(x), Ov.tick_of(x), M.Silicon{}, Mo.beyond(Ov.parts_of(x), B.plain(Ov.me_of(x)), M.Silicon{}, y), w, v)) -> T.Le(had, Sl.sold_of(v)) & Ov.Sends(x, w, v):
  (le, l) = r
  (le, (y, (n, l)))

def sends_sold(+x: Ov.Oven, +had: Nat, +w: B.Work, +v: B.Work, +h: T.Le(had, Sl.sold_of(w)), l: Ov.Sends(x, w, v)) -> T.Le(had, Sl.sold_of(v)) & Ov.Sends(x, w, v):
  (+y, l1) = l
  (nr, l2) = l1
  sends_with(x, had, w, v, y, nr, Sd.pass_sold(had, Ov.parts_of(x), Ov.tick_of(x), M.Silicon{}, Mo.beyond(Ov.parts_of(x), B.plain(Ov.me_of(x)), M.Silicon{}, y), w, v, h, l2))

def gives_pass(+u: Owner, +k: Nat, +w: B.Work, +v: B.Work, +h: Gives(u, k, w), l: Ov.Sends(oven(u), w, v)) -> Gives(u, 1n+k, v):
  match u:
    case Owner{+e, +t, +i, +near, +xs, +x0, +item, +m, +o, +g, +quick, +side, +z, +n, +top, +had}:
      (+fh, s) = h
      gives_go(e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had, k, w, v, (fh, s), sends_sold(oven(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}), had, w, v, M.snd(Fixed(Owner{e, t, i, near, xs, x0, item, m, o, g, quick, side, z, n, top, had}), T.Le(had, Sl.sold_of(w)), fh), l))

# ---- The books of one update ----

type Pot is Data:
  Pot{coal: Nat, sand: Nat, made: Nat, prog: U32, turn: Nat, left: Nat, seen: Bool, did: Nat}

def p_coal(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      coal

def p_sand(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      sand

def p_made(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      made

def p_prog(x: Pot) -> U32:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      prog

def p_turn(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      turn

def p_left(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      left

def p_seen(x: Pot) -> Bool:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      seen

def p_did(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      did

def Honest(t: M.Timing, +x: Nat, +y: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(x, y)

def Books(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32) -> Data:
  M.Both(T.Le(a, p_coal(p)), M.Both(T.Le(s, p_sand(p)), M.Both(Cr.Craft(t, lf, q), M.Both(St.OneOf(M.Both({did == 1n : Nat}, {q == T.pace(t, p_prog(p)) : U32}), M.Both({did == 0n : Nat}, {q == p_prog(p) : U32})), M.Both(T.Le(Nat.add(m, n), Nat.add(p_made(p), fin)), M.Both(T.Le(Nat.add(p_made(p), fin), Nat.add(m, n)), M.Both(T.Le(Nat.add(p_left(p), Nat.mul(40n, fin)), 1n+lf), M.Both(T.Le(Nat.add(Nat.mul(40n, p_coal(p)), p_left(p)), Nat.add(Nat.mul(40n, a), Nat.add(lf, did))), M.Both(T.Le(Nat.add(Nat.mul(40n, a), lf), Nat.add(Nat.mul(40n, p_coal(p)), p_left(p))), M.Both(T.Le(Nat.add(Nat.mul(20n, p_sand(p)), p_left(p)), Nat.add(Nat.mul(20n, s), Nat.add(lf, did))), M.Both(T.Le(Nat.add(Nat.mul(20n, s), lf), Nat.add(Nat.mul(20n, p_sand(p)), p_left(p))), M.Both(Honest(t, Nat.add(did, lf), Nat.add(p_left(p), Nat.mul(40n, fin))), St.OneOf({did == 1n : Nat}, St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(p_coal(p), 0n), T.Le(p_sand(p), 1n))))))))))))))))

def books_ca(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(a, p_coal(p)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x0

def books_sa(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(s, p_sand(p)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x1

def books_craft(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> Cr.Craft(t, lf, q):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x2

def books_shift(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> St.OneOf(M.Both({did == 1n : Nat}, {q == T.pace(t, p_prog(p)) : U32}), M.Both({did == 0n : Nat}, {q == p_prog(p) : U32})):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x3

def books_out(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(m, n), Nat.add(p_made(p), fin)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x4

def books_all(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(p_made(p), fin), Nat.add(m, n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x5

def books_grow(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(p_left(p), Nat.mul(40n, fin)), 1n+lf):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x6

def books_cx(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(40n, p_coal(p)), p_left(p)), Nat.add(Nat.mul(40n, a), Nat.add(lf, did))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x7

def books_cy(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(40n, a), lf), Nat.add(Nat.mul(40n, p_coal(p)), p_left(p))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x8

def books_sx(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(20n, p_sand(p)), p_left(p)), Nat.add(Nat.mul(20n, s), Nat.add(lf, did))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x9

def books_sy(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(20n, s), lf), Nat.add(Nat.mul(20n, p_sand(p)), p_left(p))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x10

def books_true(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> Honest(t, Nat.add(did, lf), Nat.add(p_left(p), Nat.mul(40n, fin))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x11

def books_stall(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> St.OneOf({did == 1n : Nat}, St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(p_coal(p), 0n), T.Le(p_sand(p), 1n)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x12

def honest_same(t: M.Timing, +l: Nat) -> Honest(t, Nat.add(0n, l), Nat.add(l, Nat.mul(40n, 0n))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.Times{40n, T.K{0n}}}}, [], [l], Unit{}, {==})

def honest_on(t: M.Timing, l: Nat, +ex: Cr.Exact(t, l)) -> Honest(t, Nat.add(1n, A.pred(l)), Nat.add(l, Nat.mul(40n, 0n))):
  match t l:
    case M.Float{} +r:
      Unit{}
    case M.Nominal{} 0n:
      Empty.absurd(T.Le(1n, 0n), A.false_true(ex))
    case M.Nominal{} 1n++r:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{40n, T.K{0n}}}}, [], [r], Unit{}, {==})

def honest_over(t: M.Timing, +l: Nat, +z: {l == 0n : Nat}) -> Honest(t, 40n, Nat.add(l, Nat.mul(40n, 1n))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      %Equal.sym(Nat, l, 0n, z) : T.Le(40n, Nat.add(_, Nat.mul(40n, 1n)))
      {==}

def lacking(+ready: Bool, +x: Nat, +y: Nat, l: Ov.Lacks(ready, x, y)) -> St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(x, 0n), T.Le(y, 1n))):
  match l:
    case Inl{e}:
      Inl{e}
    case Inr{Inl{e}}:
      Inr{Inl{e}}
    case Inr{Inr{e}}:
      Inr{Inr{e}}

def books_lack(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +c: Cr.Craft(t, l, g), l0: Ov.Lacks(ready, x, y)) -> Books(t, Pot{x, y, k, g, u, l, sn, dd}, ready, 0n, l, 0n, 0n, x, y, k, g):
  +why = {lacking(ready, x, y, l0) : St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(x, 0n), T.Le(y, 1n)))}
  (A.le_refl(x), (A.le_refl(y), (c, (Inr{({==}, {==})}, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{0n}}}, T.Plus{T.K{1n}, T.V{0n}}}, [], [l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{1n}, T.K{0n}}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{1n}, T.K{0n}}}}, [], [y, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}}, [], [y, l], Unit{}, {==}), (honest_same(t, l), Inr{why}))))))))))))

def books_on(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +q: U32, +o: Cr.On(t, l, g, q)) -> Books(t, Pot{x, y, k, g, u, l, sn, dd}, ready, 0n, A.pred(l), 1n, 0n, x, y, k, q):
  +o2 = {M.snd(Cr.Craft(t, A.pred(l), q), M.Both({q == T.pace(t, g) : U32}, Cr.Exact(t, l)), o) : M.Both({q == T.pace(t, g) : U32}, Cr.Exact(t, l))}
  +up = {St.pred_least(l) : T.Le(l, 1n+A.pred(l))}
  +dn = {Cr.pred_le(l) : T.Le(A.pred(l), l)}
  (A.le_refl(x), (A.le_refl(y), (M.fst(Cr.Craft(t, A.pred(l), q), M.Both({q == T.pace(t, g) : U32}, Cr.Exact(t, l)), o), (Inl{({==}, M.fst({q == T.pace(t, g) : U32}, Cr.Exact(t, l), o2))}, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{0n}}}, T.Plus{T.K{1n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [l, A.pred(l)], (up, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{2n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [x, l, A.pred(l)], (up, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.V{2n}}], [x, A.pred(l), l], (dn, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{2n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [y, l, A.pred(l)], (up, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.V{2n}}], [y, A.pred(l), l], (dn, Unit{}), {==}), (honest_on(t, l, M.snd({q == T.pace(t, g) : U32}, Cr.Exact(t, l), o2)), Inl{{==}}))))))))))))

def books_gave(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +q: U32, +o: Cr.Ended(t, l, g, q)) -> Books(t, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, 1n, 39n, 1n, 1n, x, y, k, q):
  +z = {M.fst({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : {l == 0n : Nat}}
  +o2 = {M.snd({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32})}
  +lz = {A.le_of_eq(l, 0n, z) : T.Le(l, 0n)}
  (A.le_succ(x), (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{2n}, T.V{0n}}}, [], [y], Unit{}, {==}), (M.fst(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2), (Inl{({==}, M.snd(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2))}, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{1n}}}, T.Plus{T.K{1n}, T.K{39n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [x, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [y, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}}, [], [y, l], Unit{}, {==}), (honest_over(t, l, z), Inl{{==}}))))))))))))

def books_kept(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +q: U32, +o: Cr.Ended(t, l, g, q)) -> Books(t, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, 0n, 39n, 1n, 1n, x, y, 1n+k, q):
  +z = {M.fst({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : {l == 0n : Nat}}
  +o2 = {M.snd({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32})}
  +lz = {A.le_of_eq(l, 0n, z) : T.Le(l, 0n)}
  (A.le_succ(x), (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{2n}, T.V{0n}}}, [], [y], Unit{}, {==}), (M.fst(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2), (Inl{({==}, M.snd(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2))}, (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{1n}}}, T.Plus{T.K{1n}, T.K{39n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [x, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [y, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}}, [], [y, l], Unit{}, {==}), (honest_over(t, l, z), Inl{{==}}))))))))))))

def books_more(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +k: Nat, +q: U32, +b: Books(t, p, ready, n, lf, did, fin, a, s, 1n+k, q)) -> Books(t, p, ready, 1n+n, lf, did, fin, a, s, k, q):
  (books_ca(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_sa(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_craft(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_shift(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [k, n, p_made(p), fin], (books_out(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}], [p_made(p), fin, k, n], (books_all(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), Unit{}), {==}), (books_grow(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_cx(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_cy(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_sx(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_sy(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_true(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), books_stall(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b)))))))))))))

# ---- Through B.cook and B.dump ----

def Cooked(+h: Owner, +p: Pot, +ready: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(ts(h), p, ready, n, lf, did, fin, a, s, m, q), M.Both(T.Le(n, 1n), Gives(h, n, w)))>>>>
    case o:
      Empty

def Done(+h: Owner, +p: Pot, +ready: Bool, +fire: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(ts(h), p, ready, n, lf, did, fin, a, s, m, q), M.Both(M.Both(T.Le(n, 2n), Gives(h, n, w)), St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(oven(h), w))))))>>>>
    case o:
      Empty

def lacked(+h: Owner, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(ts(h), l, g), x0: Ov.Lacks(ready, x, y) & ({a == x : Nat} & ({s == y : Nat} & ({m == k : Nat} & ({q == g : U32} & Gives(h, 0n, w)))))) -> Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (why, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, x, ea) : Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
  %Equal.sym(U32, q, g, eq) : Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, k, _, turn}, w})
  (0n, (l, (0n, (0n, (books_lack(x, y, k, g, u, l, sn, dd, ts(h), ready, c, why), ({==}, i))))))

def worked(+h: Owner, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(ts(h), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(ts(h)) : U32)), Cr.full(ts(h))) == True{} : Bool} & ({a == 1n+x : Nat} & ({s == 2n+y : Nat} & ({m == k : Nat} & ({q == M.within(M.rounded((g + Cr.gain(ts(h)) : U32))) : U32} & Gives(h, 0n, w)))))) -> Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, 1n+x, ea) : Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, 2n+y, es) : Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, _, q, turn}, w})
  %Equal.sym(U32, q, M.within(M.rounded((g + Cr.gain(ts(h)) : U32))), eq) : Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, k, _, turn}, w})
  (0n, (A.pred(l), (1n, (0n, (books_on(1n+x, 2n+y, k, g, u, l, sn, dd, ts(h), ready, M.within(M.rounded((g + Cr.gain(ts(h)) : U32))), Cr.craft_on(ts(h), l, g, c, lt)), ({==}, i))))))

def sent(+h: Owner, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(ts(h), l, g), +o: Cr.Ended(ts(h), l, g, q), r: Ov.Kept(~Owner, ~e => n => w => Gives(e, n, w), ~oven, h, k, 0n, m, w)) -> Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  match r:
    case Inl{z}:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
      (1n, (39n, (1n, (1n, (books_gave(x, y, k, g, u, l, sn, dd, ts(h), ready, q, o), ({==}, i))))))
    case Inr{z}:
      (em, z1) = z
      (i, dry) = z1
      %Equal.sym(Nat, m, 1n+k, em) : Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
      (0n, (39n, (1n, (1n, (books_kept(x, y, k, g, u, l, sn, dd, ts(h), ready, q, o), ({==}, i))))))

def ended(+h: Owner, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(ts(h), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(ts(h)) : U32)), Cr.full(ts(h))) == False{} : Bool} & ({a == x : Nat} & ({s == y : Nat} & ({q == M.within((M.rounded((g + Cr.gain(ts(h)) : U32)) - Cr.full(ts(h)) : U32)) : U32} & Ov.Kept(~Owner, ~e => n => w => Gives(e, n, w), ~oven, h, k, 0n, m, w))))) -> Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (eq, i) = x3
  %Equal.sym(Nat, a, x, ea) : Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(U32, q, M.within((M.rounded((g + Cr.gain(ts(h)) : U32)) - Cr.full(ts(h)) : U32)), eq) : Cooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, _, turn}, w})
  sent(h, ready, x, y, k, g, u, l, sn, dd, turn, w, x, y, m, M.within((M.rounded((g + Cr.gain(ts(h)) : U32)) - Cr.full(ts(h)) : U32)), c, Cr.craft_over(ts(h), l, g, c, lt), i)

def works(+h: Owner, +ready: Bool, x: Nat, y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(ts(h), l, g), r: Ov.Works(~Owner, ~e => n => w => Gives(e, n, w), ~oven, h, x, y, k, g, Cr.gain(ts(h)), Cr.full(ts(h)), a, s, m, q, w)) -> Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match x y r:
    case 1n++x1 2n++y1 Inl{z}:
      worked(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 1n++x1 2n++y1 Inr{z}:
      ended(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 0n +y1 z:
      Empty.absurd(Cooked(h, Pot{0n, y1, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 0n z:
      Empty.absurd(Cooked(h, Pot{1n+x1, 0n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 1n z:
      Empty.absurd(Cooked(h, Pot{1n+x1, 1n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)

def cooked(+h: Owner, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(ts(h), l, g), r: B.Moved, x0: Ov.Cooked(~Owner, ~e => n => w => Gives(e, n, w), ~oven, h, ready, x, y, k, g, Cr.gain(ts(h)), Cr.full(ts(h)), r)) -> Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, r):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inl{z}:
      lacked(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inr{z}:
      works(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(Cooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Still{}, w}), z)

def offers(+h: Owner, +p: Pot, +ready: Bool, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, fire: Bool, m0: Nat, +b: Books(ts(h), p, ready, n, lf, did, fin, a, s, m0, q), +le: T.Le(n, 1n), x: Ov.Offers(~Owner, ~e => n => w => Gives(e, n, w), ~oven, h, fire, m0, n, m, w)) -> Done(h, p, ready, fire, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match fire m0 x:
    case True{} 1n++k Inl{z}:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : Done(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (1n+n, (lf, (did, (fin, (books_more(ts(h), p, ready, n, lf, did, fin, a, s, k, q, b), ((le, i), Inr{Inr{Inl{A.zero_le(n)}}}))))))
    case True{} 1n++k Inr{z}:
      (em, z1) = z
      (i, dry) = z1
      %Equal.sym(Nat, m, 1n+k, em) : Done(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, ((A.le_trans(n, 1n, 2n, le, {==}), i), Inr{Inr{Inr{dry}}}))))))
    case True{} 0n z:
      (em, i) = z
      %Equal.sym(Nat, m, 0n, em) : Done(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, ((A.le_trans(n, 1n, 2n, le, {==}), i), Inr{Inl{{==}}}))))))
    case False{} +k z:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : Done(h, p, ready, False{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, ((A.le_trans(n, 1n, 2n, le, {==}), i), Inl{{==}}))))))

def timed(+h: Owner, +p: Pot, +ready: Bool, +fire: Bool, +a: Nat, +s: Nat, +m0: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: Books(ts(h), p, ready, n, lf, did, fin, a, s, m0, q), +le: T.Le(n, 1n), r: B.Moved, x0: Ov.Timed(~Owner, ~e => n => w => Gives(e, n, w), ~oven, h, fire, a, s, m0, q, n, r)) -> Done(h, p, ready, fire, r):
  match r x0:
    case B.Moved{B.Smelt{+a1, +s1, +m, +q1, +turn}, +w} z:
      (ea, z1) = z
      (es, z2) = z1
      (eq, i) = z2
      %Equal.sym(Nat, a1, a, ea) : Done(h, p, ready, fire, B.Moved{B.Smelt{_, s1, m, q1, turn}, w})
      %Equal.sym(Nat, s1, s, es) : Done(h, p, ready, fire, B.Moved{B.Smelt{a, _, m, q1, turn}, w})
      %Equal.sym(U32, q1, q, eq) : Done(h, p, ready, fire, B.Moved{B.Smelt{a, s, m, _, turn}, w})
      offers(h, p, ready, turn, w, a, s, m, q, n, lf, did, fin, fire, m0, b, le, i)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.Moved{B.Still{}, w}), z)

def tock(+h: Owner, +p: Pot, +ready: Bool, +fire: Bool, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x0: Cooked(h, p, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> Done(h, p, ready, fire, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+n, x1) = x0
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (+b, i0) = x4
  (+le, i) = i0
  timed(h, p, ready, fire, a, s, m, q, n, lf, did, fin, b, le, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w}),
    Ov.dump_is(~Owner, ~e => n => w => Gives(e, n, w), ~oven, ~+e => +n => +w => +h => gives_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => gives_pass(e, n, w, v, h, l), h, fire, a, s, m, q, turn, n, w, i))

def tick(+h: Owner, +p: Pot, +ready: Bool, +fire: Bool, r: B.Moved, x0: Cooked(h, p, ready, r)) -> Done(h, p, ready, fire, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), r)):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} z:
      tock(h, p, ready, fire, a, s, m, q, turn, w, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), B.Moved{B.Belt{q0, q1, q2}, w})), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), B.Moved{B.Flips{q0, q1, q2, q3}, w})), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), B.Moved{B.Lift{q0, q1, q2}, w})), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(Done(h, p, ready, fire, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), B.Moved{B.Still{}, w})), z)

def burns(+h: Owner, +ready: Bool, +fire: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(ts(h), l, g), +w: B.Work, +i: Gives(h, 0n, w)) ->
    Done(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.dump(fire, Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), B.cook(ready, x, y, k, g, u, Cr.gain(ts(h)), Cr.full(ts(h)), Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), w))):
  tick(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.cook(ready, x, y, k, g, u, Cr.gain(ts(h)), Cr.full(ts(h)), Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), w),
    cooked(h, ready, x, y, k, g, u, l, sn, dd, c, B.cook(ready, x, y, k, g, u, Cr.gain(ts(h)), Cr.full(ts(h)), Ov.parts_of(oven(h)), Ov.tick_of(oven(h)), Ov.me_of(oven(h)), Ov.near_of(oven(h)), w),
      Ov.cook_is(~Owner, ~e => n => w => Gives(e, n, w), ~oven, ~+e => +n => +w => +h => gives_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => gives_pass(e, n, w, v, h, l), h, ready, x, y, k, g, Cr.gain(ts(h)), Cr.full(ts(h)), u, w, i)))
