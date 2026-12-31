import Base
import ./Arith.bend as A
import ./GenAutoDoor.bend as D
import ./GenAutoCert.bend as C
import ./GenAutoRead.bend as Rd
import ./Arrive.bend as Arr
import ./GenAutoBoard.bend as Bo
import ./GenAutoCaps.bend as Ca
import ./GenAutoFeed.bend as Fd
import ./GenAutoFill.bend as Fl
import ./GenAutoFire.bend as Fi
import ./AutoLine.bend as Li
import ./GenAutoPaid.bend as Pd
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenAutoFirm.bend as Fm
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenAutoTie.bend as Ti
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./ThreeDebt.bend as Dt
import ./Timing.bend as T

# One inlet's turn in a tick: the items that fit go into the head of its line,
# and the line's credit keeps the books.

def rest_of(f: G.Fill) -> Nat:
  match f:
    case G.Fill{rest, k, w}:
      rest

# What is left behind. k: the items that went in, h: the new credit.
def Taken(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +fresh: Bool, +due: Dr.Due, +g: Nat, +top: Nat, +n: Nat, +pp: Nat, +came: Bool, +dd: Nat, f: G.Fill) -> Data:
  match f:
    case G.Fill{+rest, +k, +w}:
      Sigma<&2, &2, Nat, +h => Sigma<&2, &2, Dr.Due, +du => Sigma<&2, &2, Bool, +fr => M.Both(Pu.Stand(e, None{}, List.set(&2, C.Spot, xs, j, C.Head{fr, item, quick, du, h}), w), M.Both(T.Le(h, Nat.mul(5n, Sp.item_worth(S.h_r(e)))), M.Both(Li.Went(g, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), k, h),
        M.Both(Arr.Covered(h, Sp.item_worth(S.h_r(e)), 1n+pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd))), M.Both({Dr.many(du) == Nat.add(k, Dr.many(due)) : Nat}, M.Both({Se.done_of(w) == Nil{} : +List<Nat>}, Pu.Fuel(Nat.mul(3n, top), top, w)))))))>>>

# ---- The numbers of the line ----

def scale_num(+r: Sp.Rule, +k: Nat, +item: Nat, +l: Nat, +hw: T.Le(Sp.r_owed(r), Nat.mul(Sp.r_m(r), k)), +h: M.Yes(C.spare(Sp.r_mk(r), k, item, l, 1n))) -> T.Le(Nat.mul(l, Sp.item_owed(r, item)), Sp.item_worth(r)):
  %A.one_mul(Sp.item_worth(r)) : T.Le(Nat.mul(l, Sp.item_owed(r, item)), _)
  Fm.spare_num(Sp.r_owed(r), Sp.r_m(r), k, C.need(Sp.r_mk(r), item), G.ticks_of(Sp.r_mk(r)), l, 1n, hw, h)

def Fine(+mk: G.Maker, +k: Nat, +item: Nat, +quick: Bool) -> Data:
  M.Both(M.Yes(C.spare(mk, k, item, C.apart(quick), 1n)), M.Yes(C.spare(mk, k, item, Nat.sub(1n+C.whole(quick), C.room(quick, False{})), 1n)))

def and_go(a: Bool, b: Bool, c: Bool, h: M.Yes(a && (b && c))) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case True{} True{}:
      ({==}, {==})
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), M.clash(h))
    case False{} b2:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b2)), M.clash(h))

def fine_is(+mk: G.Maker, +k: Nat, +short: Nat, +item: Nat, +quick: Bool, +h: M.Yes(C.line_ok(mk, k, short, item, C.Onto{quick}))) -> Fine(mk, k, item, quick):
  and_go(C.spare(mk, k, item, C.apart(quick), 1n), C.spare(mk, k, item, Nat.sub(1n+C.whole(quick), C.room(quick, False{})), 1n),
    C.spare(mk, k, item, Nat.sub(1n+Nat.add(C.whole(quick), Nat.add(C.apart(quick), C.apart(quick))), C.room(quick, False{})), 4n) &&
      (C.plenty(mk, k, short, item, C.Onto{quick}, Nat.sub(C.whole(quick), C.room(quick, False{})), 7n) && C.plenty(mk, k, short, item, C.Onto{quick}, Nat.sub(Nat.add(C.whole(quick), C.apart(quick)), C.room(quick, False{})), 8n)), h)

def worth_some(+m: Nat, t: Nat, +h: T.Le(1n, m), +ht: T.Le(1n, t)) -> T.Le(1n, Nat.mul(m, t)):
  match t:
    case 0n:
      Empty.absurd(T.Le(1n, Nat.mul(m, 0n)), A.false_true(ht))
    case 1n++n:
      A.le_trans(1n, m, Nat.mul(m, 1n+n), h, (%Equal.sym(Nat, Nat.mul(m, 1n+n), Nat.add(m, Nat.mul(m, n)), A.mul_succ(m, n)) : T.Le(m, _)
        A.le_add_r(m, Nat.mul(m, n))))

def went_five(+g: Nat, +owed: Nat, +q: Nat, +z: Nat, +r: Nat, +h: Li.Calm(g, owed, q, z, 0n, r)) -> T.Le(g, Nat.mul(5n, q)):
  Ca.calm_five(g, owed, q, z, r, h)

# ---- The feed ----

def inlet_by(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +fresh: Bool, +due: Dr.Due, +g: Nat, +top: Nat, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +k: Nat, +w: G.Work, +p: G.Part, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +gears: Pu.Gears(S.h_r(e), z), +some: T.Le(1n, Sp.r_m(S.h_r(e))), +tk: T.Le(1n, G.ticks_of(Sp.r_mk(S.h_r(e)))), +hw: T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), k)), +ok: M.Yes(C.line_ok(Sp.r_mk(S.h_r(e)), k, Sp.r_short(S.h_r(e)), item, C.Onto{quick})), +ev: M.Yes(D.every(D.Feeds{j}, Mo.outs(3n, S.h_parts(e), entry, G.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +op: M.Yes(D.some(D.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, G.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +cov: Arr.Covered(g, Sp.item_worth(S.h_r(e)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.item_owed(S.h_r(e), item), 1n+pp), Nat.mul(Sp.item_worth(S.h_r(e)), n)), +was: T.Le(dd, pp), f: G.Fill, +low: T.Le(Dt.debt(rest_of(f), n, pp, came, dd), pp), h: Fl.Filled(~Fd.Dock, ~(d => k => w => Fd.Fed(d, k, w)), ~(d => Fd.site(d)), Fd.Dock{e, t, xs, C.Head{fresh, item, quick, due, g}, j, p, item, quick, entry, dir, back, z, g, top}, 1n, Nat.add(M.ones(came), l), f)) -> Taken(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, n, pp, came, dd, f):
  match f:
    case G.Fill{+rest, +k2, +w2}:
      Pd.paid_is(e, t, xs, C.Head{fresh, item, quick, due, g}, j, p, item, quick, entry, dir, back, z, g, top, k2, w2, came, n, pp, l, dd, rest, worth_some(Sp.r_m(S.h_r(e)), G.ticks_of(Sp.r_mk(S.h_r(e))), some, tk), cov, inn, was, low, Fm.far_is(S.h_r(e), item, quick, k, hw, ok), free, h)

def fed_new(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +fresh: Bool, +due: Dr.Due, +g: Nat, +top: Nat, +k: Nat, +w: G.Work, +p: G.Part, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +gears: Pu.Gears(S.h_r(e), z), +some: T.Le(1n, Sp.r_m(S.h_r(e))), +tk: T.Le(1n, G.ticks_of(Sp.r_mk(S.h_r(e)))), +hw: T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), k)), +ok: M.Yes(C.line_ok(Sp.r_mk(S.h_r(e)), k, Sp.r_short(S.h_r(e)), item, C.Onto{quick})), +ev: M.Yes(D.every(D.Feeds{j}, Mo.outs(3n, S.h_parts(e), entry, G.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +op: M.Yes(D.some(D.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, G.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +get: {List.get(&2, C.Spot, xs, j) == Some{C.Head{fresh, item, quick, due, g}} : Maybe<&2, C.Spot>}, +ca: Li.Calm(g, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), C.room(quick, False{}), 0n, Dr.rear(due)), +st: Pu.Stand(e, None{}, xs, w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}, +fi: Fine(Sp.r_mk(S.h_r(e)), k, item, quick)) -> Fd.Fed(Fd.Dock{e, t, xs, C.Head{fresh, item, quick, due, g}, j, p, item, quick, entry, dir, back, z, g, top}, 0n, w):
  +long = {Fm.long_is(S.h_r(e), item, quick, k, hw, ok) : Bo.Long(S.h_r(e), item, quick)}
  ((gears, (long, (get, (gp, (ev, (op, (went_five(g, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), C.room(quick, False{}), Dr.rear(due), ca),
      (scale_num(S.h_r(e), k, item, C.apart(quick), hw, M.fst(M.Yes(C.spare(Sp.r_mk(S.h_r(e)), k, item, C.apart(quick), 1n)), M.Yes(C.spare(Sp.r_mk(S.h_r(e)), k, item, Nat.sub(1n+C.whole(quick), C.room(quick, False{})), 1n)), fi)),
        scale_num(S.h_r(e), k, item, Nat.sub(1n+C.whole(quick), C.room(quick, False{})), hw, M.snd(M.Yes(C.spare(Sp.r_mk(S.h_r(e)), k, item, C.apart(quick), 1n)), M.Yes(C.spare(Sp.r_mk(S.h_r(e)), k, item, Nat.sub(1n+C.whole(quick), C.room(quick, False{})), 1n)), fi)))))))))),
    (due, (fresh, (Ti.zero_head(e, xs, w, j, fresh, item, quick, due, g, long, get, st), (ca, ({==}, (dn, fu)))))))

def inlet_found(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +quick: Bool, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +fresh: Bool, +due: Dr.Due, +g: Nat, +top: Nat, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +k: Nat, +w: G.Work, +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}, +gears: Pu.Gears(S.h_r(e), z), +some: T.Le(1n, Sp.r_m(S.h_r(e))), +tk: T.Le(1n, G.ticks_of(Sp.r_mk(S.h_r(e)))), +hw: T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), k)), +ok: M.Yes(C.line_ok(Sp.r_mk(S.h_r(e)), k, Sp.r_short(S.h_r(e)), item, C.Onto{quick})), +ev: M.Yes(D.every(D.Feeds{j}, Mo.outs(3n, S.h_parts(e), entry, G.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +op: M.Yes(D.some(D.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, G.part_at(S.h_parts(e), entry), dir, B.supply(back), item))), +get: {List.get(&2, C.Spot, xs, j) == Some{C.Head{fresh, item, quick, due, g}} : Maybe<&2, C.Spot>}, +ca: Li.Calm(g, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), C.room(quick, False{}), 0n, Dr.rear(due)), +st: Pu.Stand(e, None{}, xs, w), +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +cov: Arr.Covered(g, Sp.item_worth(S.h_r(e)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul(Sp.item_owed(S.h_r(e), item), 1n+pp), Nat.mul(Sp.item_worth(S.h_r(e)), n)), +was: T.Le(dd, pp), +low: T.Le(Dt.debt(rest_of(G.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, G.Fill{Nat.add(M.ones(came), l), 0n, w})), n, pp, came, dd), pp),
  fo: Rd.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, C.Head{fresh, item, quick, due, g}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> Taken(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, n, pp, came, dd, G.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, G.Fill{Nat.add(M.ones(came), l), 0n, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+gp, g23) = gs
  inlet_by(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, came, n, pp, l, dd, k, w, p, free, gears, some, tk, hw, ok, ev, op, cov, inn, was, G.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, G.Fill{Nat.add(M.ones(came), l), 0n, w}), low,
    Fd.feed_is(Fd.Dock{e, t, xs, C.Head{fresh, item, quick, due, g}, j, p, item, quick, entry, dir, back, z, g, top}, 1n, Nat.add(M.ones(came), l), w, fed_new(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, k, w, p, free, gears, some, tk, hw, ok, ev, op, get, ca, st, dn, fu, gp, fine_is(Sp.r_mk(S.h_r(e)), k, Sp.r_short(S.h_r(e)), item, quick, ok))))

# came: an item came in this tick, l: those that waited, dd: what the supply
# still owes. n in 1 + pp ticks: what it guarantees.
law inlet_is:
  for +e: S.Hall
  for +t: B.Tick
  for +z: Pu.Sizes
  for +xs: +List<C.Spot>
  for +j: Nat
  for +item: Nat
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
  for +w: G.Work
  for +free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}
  for +gears: Pu.Gears(S.h_r(e), z)
  for +some: T.Le(1n, Sp.r_m(S.h_r(e)))
  for +tk: T.Le(1n, G.ticks_of(Sp.r_mk(S.h_r(e))))
  for +hw: T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), k))
  for +ok: M.Yes(C.line_ok(Sp.r_mk(S.h_r(e)), k, Sp.r_short(S.h_r(e)), item, C.Onto{quick}))
  for +ev: M.Yes(D.every(D.Feeds{j}, Mo.outs(3n, S.h_parts(e), entry, G.part_at(S.h_parts(e), entry), dir, B.supply(back), item)))
  for +op: M.Yes(D.some(D.Opens{j, False{}}, Mo.outs(3n, S.h_parts(e), entry, G.part_at(S.h_parts(e), entry), dir, B.supply(back), item)))
  for +get: {List.get(&2, C.Spot, xs, j) == Some{C.Head{fresh, item, quick, due, g}} : Maybe<&2, C.Spot>}
  for +ca: Li.Calm(g, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), C.room(quick, False{}), 0n, Dr.rear(due))
  for +st: Pu.Stand(e, None{}, xs, w)
  for +dn: {Se.done_of(w) == Nil{} : +List<Nat>}
  for +fu: Pu.Fuel(Nat.mul(3n, top), top, w)
  for +cov: Arr.Covered(g, Sp.item_worth(S.h_r(e)), 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd))
  for +inn: T.Le(Nat.mul(Sp.item_owed(S.h_r(e), item), 1n+pp), Nat.mul(Sp.item_worth(S.h_r(e)), n))
  for +was: T.Le(dd, pp)
  for +low: T.Le(Dt.debt(rest_of(G.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, G.Fill{Nat.add(M.ones(came), l), 0n, w})), n, pp, came, dd), pp)
  Taken(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, n, pp, came, dd, G.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, G.Fill{Nat.add(M.ones(came), l), 0n, w}))

def inlet_is(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, came, n, pp, l, dd, k, w, free, gears, some, tk, hw, ok, ev, op, get, ca, st, dn, fu, cov, inn, was, low):
  inlet_found(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, came, n, pp, l, dd, k, w, free, gears, some, tk, hw, ok, ev, op, get, ca, st, dn, fu, cov, inn, was, low, Fi.found(e, None{}, xs, w, j, C.Head{fresh, item, quick, due, g}, get, st))
