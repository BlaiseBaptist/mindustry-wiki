import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./AutoBoard.bend as Bo
import ./AutoCaps.bend as Ca
import ./AutoCount.bend as Co
import ./AutoFeed.bend as Fd
import ./AutoFill.bend as Fl
import ./AutoFire.bend as Fi
import ./AutoLine.bend as Li
import ./AutoPaid.bend as Pd
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoScene.bend as Sc
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTie.bend as Ti
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./ThreeDebt.bend as Dt
import ./Timing.bend as T

# One inlet's turn in a tick: the items that fit go into the head of its line,
# and the line's credit keeps the books.

def rest_of(f: B.Fill) -> Nat:
  match f:
    case B.Fill{rest, k, w}:
      rest

# What is left behind. k: the items that went in, h: the new credit.
def Taken(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +fresh: Bool, +due: Dr.Due, +g: Nat, +top: Nat, +n: Nat, +pp: Nat, +came: Bool, +dd: Nat, f: B.Fill) -> Data:
  match f:
    case B.Fill{+rest, +k, +w}:
      Sigma<&2, &2, Nat, +h => Sigma<&2, &2, Dr.Due, +du => Sigma<&2, &2, Bool, +fr => M.Both(Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, j, Sp.Head{fr, item, quick, du, h}), w), M.Both(T.Le(h, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), M.Both(Li.Went(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k, h),
        M.Both(Arr.Covered(h, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd))), M.Both({Dr.many(du) == Nat.add(k, Dr.many(due)) : Nat}, M.Both({Se.done_of(w) == Nil{} : +List<Nat>}, Pu.Fuel(Nat.mul(3n, top), top, w)))))))>>>

# ---- The numbers of the line ----

def scale_num(+owed: Nat, +m: Nat, +k: Nat, +w: Nat, +l: Nat, +hw: T.Le(owed, Nat.mul(m, k)), +h: T.Le(Nat.mul(l, k), Nat.mul(1n, w))) -> T.Le(Nat.mul(l, owed), Nat.mul(m, w)):
  A.le_trans(Nat.mul(l, owed), Nat.mul(m, Nat.mul(l, k)), Nat.mul(m, w), (%Ca.eight(l, m, k) : T.Le(Nat.mul(l, owed), _)
    A.mul_le_mul_l(l, owed, Nat.mul(m, k), hw)), A.mul_le_mul_l(m, Nat.mul(l, k), w, (%A.one_mul(w) : T.Le(Nat.mul(l, k), _)
      h)))

def Fine(+k: Nat, +w: Nat, +quick: Bool) -> Data:
  M.Both(T.Le(Nat.mul(Sp.apart(quick), k), Nat.mul(1n, w)), T.Le(Nat.mul(Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{})), k), Nat.mul(1n, w)))

def and_go(a: Bool, b: Bool, c: Bool, h: M.Yes((a && b) && c)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case True{} True{}:
      ({==}, {==})
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), M.clash(h))
    case False{} b2:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b2)), M.clash(h))

def fine_is(+k: Nat, +item: M.Item, +quick: Bool, +h: M.Yes(Pl.line_ok(k, item, quick))) -> Fine(k, Sp.worth(item), quick):
  and_go(Nat.is_le(Nat.mul(Sp.apart(quick), k), Nat.mul(1n, Sp.worth(item))), Nat.is_le(Nat.mul(Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{})), k), Nat.mul(1n, Sp.worth(item))),
    (Nat.is_le(Nat.mul(Nat.sub(1n+Nat.add(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.apart(quick)), Sp.room(quick, False{})), k), Nat.mul(4n, Sp.worth(item))) &&
      (Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(7n, Sp.worth(item)))) &&
        Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(8n, Sp.worth(item)))))), h)

def worth_some(+m: Nat, item: M.Item, +so: M.Yes(Co.solid(item)), +h: T.Le(1n, m)) -> T.Le(1n, Nat.mul(m, Sp.worth(item))):
  match item:
    case M.Coal{}:
      A.le_trans(1n, m, Nat.mul(m, 40n), h, (%Equal.sym(Nat, Nat.mul(m, 40n), Nat.add(m, Nat.mul(m, 39n)), A.mul_succ(m, 39n)) : T.Le(m, _)
        A.le_add_r(m, Nat.mul(m, 39n))))
    case M.Sand{}:
      A.le_trans(1n, m, Nat.mul(m, 20n), h, (%Equal.sym(Nat, Nat.mul(m, 20n), Nat.add(m, Nat.mul(m, 19n)), A.mul_succ(m, 19n)) : T.Le(m, _)
        A.le_add_r(m, Nat.mul(m, 19n))))
    case M.Silicon{}:
      Empty.absurd(T.Le(1n, Nat.mul(m, 0n)), M.clash(so))

def went_five(+g: Nat, +owed: Nat, +q: Nat, +z: Nat, +r: Nat, +h: Li.Calm(g, owed, q, z, 0n, r)) -> T.Le(g, Nat.mul(5n, q)):
  Ca.calm_five(g, owed, q, z, r, h)

# ---- The feed ----

def inlet_by(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +fresh: Bool, +due: Dr.Due, +g: Nat, +top: Nat, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +k: Nat, +w: B.Work, +p: B.Part, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +gears: Pu.Gears(S.h_r(e), z), +some: T.Le(1n, Sp.r_m(S.h_r(e))), +hw: T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), k)), +so: M.Yes(Co.solid(item)), +ok: M.Yes(Pl.line_ok(k, item, quick)), +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +op: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n)), +was: T.Le(dd, pp), f: B.Fill, +low: T.Le(Dt.debt(rest_of(f), n, pp, came, dd), pp), h: Fl.Filled(~Fd.Dock, ~(d => k => w => Fd.Fed(d, k, w)), ~(d => Fd.site(d)), Fd.Dock{e, t, xs, Sp.Head{fresh, item, quick, due, g}, j, p, item, quick, entry, dir, back, z, g, top}, 1n, Nat.add(M.ones(came), l), f)) -> Taken(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, n, pp, came, dd, f):
  match f:
    case B.Fill{+rest, +k2, +w2}:
      Pd.paid_is(e, t, xs, Sp.Head{fresh, item, quick, due, g}, j, p, item, quick, entry, dir, back, z, g, top, k2, w2, came, n, pp, l, dd, rest, worth_some(Sp.r_m(S.h_r(e)), item, so, some), cov, inn, was, low, Sc.far_is(S.h_r(e), item, quick, k, hw, ok), free, h)

def fed_new(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +fresh: Bool, +due: Dr.Due, +g: Nat, +top: Nat, +k: Nat, +w: B.Work, +p: B.Part, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +gears: Pu.Gears(S.h_r(e), z), +some: T.Le(1n, Sp.r_m(S.h_r(e))), +hw: T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), k)), +so: M.Yes(Co.solid(item)), +ok: M.Yes(Pl.line_ok(k, item, quick)), +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +op: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}, +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, Dr.rear(due)), +st: Pu.Stand(e, None{}, xs, w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +fi: Fine(k, Sp.worth(item), quick)) -> Fd.Fed(Fd.Dock{e, t, xs, Sp.Head{fresh, item, quick, due, g}, j, p, item, quick, entry, dir, back, z, g, top}, 0n, w):
  +long = {Sc.long_is(S.h_r(e), item, quick, k, hw, ok) : Bo.Long(S.h_r(e), item, quick)}
  ((gears, (long, (get, (gp, (ev, (op, (went_five(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), Dr.rear(due), ca),
      (scale_num(Sp.r_owed(S.h_r(e)), Sp.r_m(S.h_r(e)), k, Sp.worth(item), Sp.apart(quick), hw, M.fst(T.Le(Nat.mul(Sp.apart(quick), k), Nat.mul(1n, Sp.worth(item))), T.Le(Nat.mul(Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{})), k), Nat.mul(1n, Sp.worth(item))), fi)),
        scale_num(Sp.r_owed(S.h_r(e)), Sp.r_m(S.h_r(e)), k, Sp.worth(item), Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{})), hw, M.snd(T.Le(Nat.mul(Sp.apart(quick), k), Nat.mul(1n, Sp.worth(item))), T.Le(Nat.mul(Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{})), k), Nat.mul(1n, Sp.worth(item))), fi)))))))))),
    (due, (fresh, (Ti.zero_head(e, xs, w, j, fresh, item, quick, due, g, long, get, st), (ca, ({==}, (dn, fu)))))))

def inlet_found(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +fresh: Bool, +due: Dr.Due, +g: Nat, +top: Nat, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +k: Nat, +w: B.Work, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +gears: Pu.Gears(S.h_r(e), z), +some: T.Le(1n, Sp.r_m(S.h_r(e))), +hw: T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), k)), +so: M.Yes(Co.solid(item)), +ok: M.Yes(Pl.line_ok(k, item, quick)), +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +op: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}, +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, Dr.rear(due)), +st: Pu.Stand(e, None{}, xs, w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n)), +was: T.Le(dd, pp), +low: T.Le(Dt.debt(rest_of(B.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w})), n, pp, came, dd), pp),
  fo: Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Head{fresh, item, quick, due, g}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Taken(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, n, pp, came, dd, B.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+gp, g23) = gs
  inlet_by(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, came, n, pp, l, dd, k, w, p, free, gears, some, hw, so, ok, ev, op, cov, inn, was, B.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w}), low,
    Fd.feed_is(Fd.Dock{e, t, xs, Sp.Head{fresh, item, quick, due, g}, j, p, item, quick, entry, dir, back, z, g, top}, 1n, Nat.add(M.ones(came), l), w, fed_new(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, k, w, p, free, gears, some, hw, so, ok, ev, op, get, ca, st, dn, fu, gp, fine_is(k, item, quick, ok))))

# came: an item came in this tick, l: those that waited, dd: what the supply
# still owes. n in 1 + pp ticks: what it guarantees.
law inlet_is:
  for +e: S.Hall
  for +t: B.Tick
  for +z: Pu.Sizes
  for +xs: +List<Sp.Spot>
  for +j: Nat
  for +item: M.Item
  for +quick: Bool
  for +entry: Maybe<&2, Nat>
  for +dir: Game.Rot
  for +back: Nat
  for +fresh: Bool
  for +due: Dr.Due
  for +g: Nat
  for +top: Nat
  for +came: Bool
  for +n: Nat
  for +pp: Nat
  for +l: Nat
  for +dd: Nat
  for +k: Nat
  for +w: B.Work
  for +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}
  for +gears: Pu.Gears(S.h_r(e), z)
  for +some: T.Le(1n, Sp.r_m(S.h_r(e)))
  for +hw: T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), k))
  for +so: M.Yes(Co.solid(item))
  for +ok: M.Yes(Pl.line_ok(k, item, quick))
  for +ev: M.Yes(Pl.every(Pl.Feeds{j, item}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item)))
  for +op: M.Yes(Pl.some(Pl.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item)))
  for +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}
  for +ca: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, Dr.rear(due))
  for +st: Pu.Stand(e, None{}, xs, w)
  for +dn: {Se.done_of(w) == Nil{} : +List<Nat>}
  for +fu: Pu.Fuel(Nat.mul(3n, top), top, w)
  for +cov: Arr.Covered(g, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd))
  for +inn: T.Le(Nat.mul(Sp.r_owed(S.h_r(e)), 1n+pp), Nat.mul(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), n))
  for +was: T.Le(dd, pp)
  for +low: T.Le(Dt.debt(rest_of(B.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w})), n, pp, came, dd), pp)
  Taken(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, n, pp, came, dd, B.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w}))

def inlet_is(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, came, n, pp, l, dd, k, w, free, gears, some, hw, so, ok, ev, op, get, ca, st, dn, fu, cov, inn, was, low):
  inlet_found(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, came, n, pp, l, dd, k, w, free, gears, some, hw, so, ok, ev, op, get, ca, st, dn, fu, cov, inn, was, low, Fi.found(e, None{}, xs, w, j, Sp.Head{fresh, item, quick, due, g}, get, st))
