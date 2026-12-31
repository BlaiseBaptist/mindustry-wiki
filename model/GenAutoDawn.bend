import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoInv.bend as In
import ./GenBlocks.bend as G
import ./GenAutoRead.bend as Rd
import ./GenPhaseLag.bend as Lg
import ./GenAutoFire.bend as Fi
import ./AutoLine.bend as Li
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./Game.bend as Game
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./AutoSums.bend as Su
import ./GenAutoTie.bend as Ti
import ./GenAutoTies.bend as Tz
import ./GenAutoWake.bend as Wa
import ./Drift.bend as Dr
import ./Law.bend as L
import ./Machine.bend as M
import ./Timing.bend as T

# The print between two ticks, and how the evening becomes the next morning.

# ---- The head of a line, between two ticks ----

# g: the credit.
def Front(+xs: +List<C.Spot>, +j: Nat, +item: Nat, lip: C.Lip, +owed: Nat, +q: Nat, +g: Nat) -> Data:
  match lip:
    case C.Onto{+quick}:
      Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Dr.Due, +due => M.Both({List.get(&2, C.Spot, xs, j) == Some{C.Head{fresh, item, quick, due, g}} : Maybe<&2, C.Spot>}, Li.Calm(g, owed, q, C.room(quick, False{}), 0n, Dr.rear(due)))>>
    case C.Thru{+far}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => Sigma<&2, &2, Nat, +n2 => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Game.Rot, +side => M.Both({List.get(&2, C.Spot, xs, j) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, M.Both({List.get(&2, C.Spot, xs, far) == Some{C.Tail{True{}, item, n2, r, g, j, side}} : Maybe<&2, C.Spot>}, M.Both(T.Le(Lg.lag_of(Nat.is_lt(n, 10n), 1n+Lg.lag(True{}, had, odd, Lg.is_full(n2), True{})), r), T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)))))>>>>>>

# ---- A head in the evening ----

def wake_get(xs: +List<C.Spot>, j: Nat, +cs: +List<G.Cell>, +x: C.Spot, +h: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) -> Sigma<&2, &2, Bool, +n => {List.get(&2, C.Spot, Wa.wake_all(xs, cs), j) == Some{Wa.wake_spot(x, n)} : Maybe<&2, C.Spot>}>:
  match xs j:
    case Nil{} i:
      Empty.absurd(Sigma<&2, &2, Bool, +n => {List.get(&2, C.Spot, Wa.wake_all(Nil{}, cs), i) == Some{Wa.wake_spot(x, n)} : Maybe<&2, C.Spot>}>, Su.none_no(~C.Spot, x, h))
    case Con{+y, +r} 0n:
      (Wa.nap_head(cs), (%Su.some_is(~C.Spot, y, x, h) : {Some{Wa.wake_spot(y, Wa.nap_head(cs))} == Some{Wa.wake_spot(_, Wa.nap_head(cs))} : Maybe<&2, C.Spot>}
        {==}))
    case Con{+y, +r} 1n++i:
      wake_get(r, i, Wa.after_head(cs), x, h)

# The credit is at most its cap, and what the head's spot says of it.
def Even_on(+zs: +List<C.Spot>, +j: Nat, +item: Nat, +quick: Bool, +owed: Nat, +q: Nat, +a: Sp.Caps) -> Data:
  Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(a, item, h), Sigma<&2, &2, Dr.Due, +due => M.Both({List.get(&2, C.Spot, zs, j) == Some{C.Head{False{}, item, quick, due, h}} : Maybe<&2, C.Spot>}, Li.Calm(h, owed, q, C.room(quick, False{}), 0n, Dr.rear(due)))>)>

def even_go(+e: S.Hall, +zs: +List<C.Spot>, +w: G.Work, +j: Nat, +item: Nat, +quick: Bool, fresh: Bool, +due: Dr.Due, +h: Nat, +fr: {fresh == False{} : Bool}, +get: {List.get(&2, C.Spot, zs, j) == Some{C.Head{fresh, item, quick, due, h}} : Maybe<&2, C.Spot>}, +un: Sp.Under(Sp.r_cap(S.h_r(e)), item, h), +ca: Li.Calm(h, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), C.room(quick, False{}), 0n, Sp.togo(fresh, Dr.rear(due)))) -> Even_on(zs, j, item, quick, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), Sp.r_cap(S.h_r(e))):
  match fresh:
    case True{}:
      Empty.absurd(Even_on(zs, j, item, quick, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), Sp.r_cap(S.h_r(e))), A.true_false(fr))
    case False{}:
      (h, (un, (due, (get, ca))))

def even_found(+e: S.Hall, +zs: +List<C.Spot>, +w: G.Work, +j: Nat, +item: Nat, +quick: Bool, +fresh: Bool, +due: Dr.Due, +h: Nat, +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}, +get: {List.get(&2, C.Spot, zs, j) == Some{C.Head{fresh, item, quick, due, h}} : Maybe<&2, C.Spot>},
  fo: Rd.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, C.Head{fresh, item, quick, due, h}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> Even_on(zs, j, item, quick, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), Sp.r_cap(S.h_r(e))):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (fit, q) = r4
  (a, f1) = fit
  (nm, un) = a
  (ru, ca) = f1
  (qa, qb) = q
  even_go(e, zs, w, j, item, quick, fresh, due, h, Lg.none_due(fresh, (%nil : {L.count(_, j) == M.ones(fresh) : Nat}
    qa)), get, un, ca)

def even_lead(+e: S.Hall, +zs: +List<C.Spot>, +w: G.Work, +j: Nat, +item: Nat, +quick: Bool, +st: Pu.Stand(e, None{}, zs, w), +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}, l: Ti.Lead(zs, j, item, quick)) -> Even_on(zs, j, item, quick, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), Sp.r_cap(S.h_r(e))):
  (+fresh, l1) = l
  (+due, l2) = l1
  (+h, +get) = l2
  even_found(e, zs, w, j, item, quick, fresh, due, h, nil, get, Fi.found(e, None{}, zs, w, j, C.Head{fresh, item, quick, due, h}, get, st))

law even_on_is:
  for +e: S.Hall
  for +zs: +List<C.Spot>
  for +w: G.Work
  for +j: Nat
  for +item: Nat
  for +quick: Bool
  for +kj: {List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), j) == Some{C.Head{False{}, item, quick, Dr.D0{}, 0n}} : Maybe<&2, C.Spot>}
  for +st: Pu.Stand(e, None{}, zs, w)
  for +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}
  Even_on(zs, j, item, quick, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), Sp.r_cap(S.h_r(e)))

def even_on_is(e, zs, w, j, item, quick, kj, st, nil):
  even_lead(e, zs, w, j, item, quick, st, nil, Ti.lead_is(e, None{}, zs, w, j, item, quick, kj, st))

def front_woken(+zs: +List<C.Spot>, +cs: +List<G.Cell>, +j: Nat, +item: Nat, +quick: Bool, +owed: Nat, +q: Nat, +h: Nat, +due: Dr.Due, +ca: Li.Calm(h, owed, q, C.room(quick, False{}), 0n, Dr.rear(due)), g: Sigma<&2, &2, Bool, +n => {List.get(&2, C.Spot, Wa.wake_all(zs, cs), j) == Some{Wa.wake_spot(C.Head{False{}, item, quick, due, h}, n)} : Maybe<&2, C.Spot>}>) -> Front(Wa.wake_all(zs, cs), j, item, C.Onto{quick}, owed, q, h):
  (+n, gn) = g
  (Bool.not(n), (due, (gn, ca)))

# The credit in the morning.
def Dawn_on(+ys: +List<C.Spot>, +j: Nat, +item: Nat, +quick: Bool, +owed: Nat, +q: Nat, +a: Sp.Caps, +zs: +List<C.Spot>) -> Data:
  Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(a, item, h), Front(ys, j, item, C.Onto{quick}, owed, q, h))>

def dawn_on_is(+zs: +List<C.Spot>, +cs: +List<G.Cell>, +j: Nat, +item: Nat, +quick: Bool, +owed: Nat, +q: Nat, +a: Sp.Caps, h: Even_on(zs, j, item, quick, owed, q, a)) -> Dawn_on(Wa.wake_all(zs, cs), j, item, quick, owed, q, a, zs):
  (+g, h1) = h
  (un, h2) = h1
  (+due, h3) = h2
  (+get, ca) = h3
  (g, (un, front_woken(zs, cs, j, item, quick, owed, q, g, due, ca, wake_get(zs, j, cs, C.Head{False{}, item, quick, due, g}, get))))

# ---- A phase conveyor in the evening ----

# The same for both kinds of line.
def Even(+zs: +List<C.Spot>, +j: Nat, +item: Nat, lip: C.Lip, +owed: Nat, +q: Nat, +a: Sp.Caps) -> Data:
  match lip:
    case C.Onto{+quick}:
      Even_on(zs, j, item, quick, owed, q, a)
    case C.Thru{+far}:
      Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(a, item, h), Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => Sigma<&2, &2, Nat, +n2 => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Game.Rot, +side => M.Both({List.get(&2, C.Spot, zs, j) == Some{C.Link{False{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, M.Both({List.get(&2, C.Spot, zs, far) == Some{C.Tail{False{}, item, n2, r, h, j, side}} : Maybe<&2, C.Spot>}, M.Both(T.Le(Lg.lag_of(Nat.is_lt(n, 10n), Lg.lag(False{}, had, odd, Lg.is_full(n2), False{})), r), T.Le(Nat.add(h, Nat.mul(r, owed)), Nat.mul(5n, q)))))>>>>>>)>

# The credit in the morning.
def Dawn(+ys: +List<C.Spot>, +j: Nat, +item: Nat, +lip: C.Lip, +owed: Nat, +q: Nat, +a: Sp.Caps, +zs: +List<C.Spot>) -> Data:
  Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(a, item, h), Front(ys, j, item, lip, owed, q, h))>

def even_thru(+e: S.Hall, +zs: +List<C.Spot>, +j: Nat, +item: Nat, +far: Nat, +owed: Nat, +q: Nat, +a: Sp.Caps, +fr: Bool, +n: Nat, +odd: Bool, +had: Bool, +fr2: Bool, +n2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +e1: {fr == False{} : Bool}, +e2: {fr2 == False{} : Bool},
  +gl: {List.get(&2, C.Spot, zs, j) == Some{C.Link{fr, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, +gt: {List.get(&2, C.Spot, zs, far) == Some{C.Tail{fr2, item, n2, r, h, j, side}} : Maybe<&2, C.Spot>}, +un: Sp.Under(a, item, h), +low: T.Le(Nat.add(h, Nat.mul(r, owed)), Nat.mul(5n, q)), +d: T.Le(Lg.lag_of(Nat.is_lt(n, 10n), Lg.lag(fr, had, odd, Lg.is_full(n2), fr2)), r)) -> Even(zs, j, item, C.Thru{far}, owed, q, a):
  (h, (un, (n, (odd, (had, (n2, (r, (side, ((%e1 : {List.get(&2, C.Spot, zs, j) == Some{C.Link{_, item, n, odd, had, far}} : Maybe<&2, C.Spot>}
    gl), ((%e2 : {List.get(&2, C.Spot, zs, far) == Some{C.Tail{_, item, n2, r, h, j, side}} : Maybe<&2, C.Spot>}
      gt), ((%e2 : T.Le(Lg.lag_of(Nat.is_lt(n, 10n), Lg.lag(False{}, had, odd, Lg.is_full(n2), _)), r)
        %e1 : T.Le(Lg.lag_of(Nat.is_lt(n, 10n), Lg.lag(_, had, odd, Lg.is_full(n2), fr2)), r)
        d), low)))))))))))

def drawn_le(+j: Nat, +fr: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +fr2: Bool, +it2: Nat, +n2: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, d: Sp.Drawn(j, fr, item, n, odd, had, Some{C.Tail{fr2, it2, n2, r, h, from, side}})) -> T.Le(Lg.lag_of(Nat.is_lt(n, 10n), Lg.lag(fr, had, odd, Lg.is_full(n2), fr2)), r):
  (a, b) = d
  (c, le) = b
  le

def fresh_none(+x: C.Spot, +c: G.Cell, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nil: {todo == Nil{} : +List<Nat>}, q: Sp.Queue(j, x, c, todo, done)) -> {Sp.fresh_of(x) == False{} : Bool}:
  (qa, qb) = q
  Lg.none_due(Sp.fresh_of(x), (%nil : {L.count(_, j) == M.ones(Sp.fresh_of(x)) : Nat}
    qa))

def found_fresh(+r: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +j: Nat, +x: C.Spot, +ps: +List<G.Part>, +cs: +List<G.Cell>, +os: +List<G.Cell>, +nil: {todo == Nil{} : +List<Nat>}, fo: Rd.Found(r, todo, done, j, j, x, ps, cs, os)) -> {Sp.fresh_of(x) == False{} : Bool}:
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (fit, q) = r4
  fresh_none(x, c, j, todo, done, nil, q)

def found_tail(+r0: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +far: Nat, +fr2: Bool, +item: Nat, +n2: Nat, +r: Nat, +h: Nat, +j: Nat, +side: Game.Rot, +ps: +List<G.Part>, +cs: +List<G.Cell>, +os: +List<G.Cell>, fo: Rd.Found(r0, todo, done, far, far, C.Tail{fr2, item, n2, r, h, j, side}, ps, cs, os)) -> M.Both(Sp.Under(Sp.r_cap(r0), item, h), T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(r0, item))), Nat.mul(5n, Sp.item_worth(r0)))):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (fit, q) = r4
  (a, f1) = fit
  (nm, un) = a
  (pc, f2) = f1
  (ten, low) = f2
  (un, low)

def even_two(+e: S.Hall, +zs: +List<C.Spot>, +w: G.Work, +j: Nat, +item: Nat, +far: Nat, +fr: Bool, +n: Nat, +odd: Bool, +had: Bool, +fr2: Bool, +n2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +gl: {List.get(&2, C.Spot, zs, j) == Some{C.Link{fr, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, +gt: {List.get(&2, C.Spot, zs, far) == Some{C.Tail{fr2, item, n2, r, h, j, side}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, None{}, zs, w), +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}, +tie: Sp.Ties(zs, zs, 0n),
  u: M.Both(Sp.Under(Sp.r_cap(S.h_r(e)), item, h), T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))))) -> Even(zs, j, item, C.Thru{far}, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), Sp.r_cap(S.h_r(e))):
  (un, low) = u
  even_thru(e, zs, j, item, far, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), Sp.r_cap(S.h_r(e)), fr, n, odd, had, fr2, n2, r, h, side,
    found_fresh(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, C.Link{fr, item, n, odd, had, far}, S.h_parts(e), G.cells_of(w), S.h_olds(e), nil, Fi.found(e, None{}, zs, w, j, C.Link{fr, item, n, odd, had, far}, gl, st)),
    found_fresh(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), far, C.Tail{fr2, item, n2, r, h, j, side}, S.h_parts(e), G.cells_of(w), S.h_olds(e), nil, Fi.found(e, None{}, zs, w, far, C.Tail{fr2, item, n2, r, h, j, side}, gt, st)),
    gl, gt, un, low, drawn_le(j, fr, item, n, odd, had, fr2, item, n2, r, h, j, side, (%gt : Sp.Drawn(j, fr, item, n, odd, had, _)
      Tz.tie_at(zs, j, C.Link{fr, item, n, odd, had, far}, gl, tie))))

def even_link(+e: S.Hall, +zs: +List<C.Spot>, +w: G.Work, +j: Nat, +item: Nat, +far: Nat, +st: Pu.Stand(e, None{}, zs, w), +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}, +tie: Sp.Ties(zs, zs, 0n), +side: Game.Rot, a: Ti.Linked(zs, j, item, far), b: Ti.Tailed(zs, far, item, j, side)) -> Even(zs, j, item, C.Thru{far}, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), Sp.r_cap(S.h_r(e))):
  (+fr, a1) = a
  (+n, a2) = a1
  (+odd, a3) = a2
  (+had, gl) = a3
  (+fr2, b1) = b
  (+n2, b2) = b1
  (+r, b3) = b2
  (+h, +gt) = b3
  even_two(e, zs, w, j, item, far, fr, n, odd, had, fr2, n2, r, h, side, gl, gt, st, nil, tie,
    found_tail(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), far, fr2, item, n2, r, h, j, side, S.h_parts(e), G.cells_of(w), S.h_olds(e), Fi.found(e, None{}, zs, w, far, C.Tail{fr2, item, n2, r, h, j, side}, gt, st)))

law even_is:
  for lip: C.Lip
  for +e: S.Hall
  for +zs: +List<C.Spot>
  for +w: G.Work
  for +j: Nat
  for +item: Nat
  for +kj: Ti.Stem(S.p_kinds(S.h_p(e)), j, item, lip)
  for +st: Pu.Stand(e, None{}, zs, w)
  for +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}
  for +tie: Sp.Ties(zs, zs, 0n)
  Even(zs, j, item, lip, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), Sp.r_cap(S.h_r(e)))

def even_is(lip, e, zs, w, j, item, kj, st, nil, tie):
  match lip:
    case C.Onto{+quick}:
      even_on_is(e, zs, w, j, item, quick, kj, st, nil)
    case C.Thru{+far}:
      (k1, kt) = kj
      (+side, k2) = kt
      even_link(e, zs, w, j, item, far, st, nil, tie, side, Ti.linked_is(e, None{}, zs, w, j, item, far, k1, st), Ti.tailed_is(e, None{}, zs, w, far, item, j, side, k2, st))

def wake_link(zs: +List<C.Spot>, cs: +List<G.Cell>, j: Nat, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +get: {List.get(&2, C.Spot, zs, j) == Some{C.Link{False{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}) -> {List.get(&2, C.Spot, Wa.wake_all(zs, cs), j) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}:
  match zs j:
    case Nil{} i:
      Empty.absurd({List.get(&2, C.Spot, Wa.wake_all(Nil{}, cs), i) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, Su.none_no(~C.Spot, C.Link{False{}, item, n, odd, had, far}, get))
    case Con{+y, +yr} 0n:
      %Equal.sym(C.Spot, y, C.Link{False{}, item, n, odd, had, far}, Su.some_is(~C.Spot, y, C.Link{False{}, item, n, odd, had, far}, get)) : {Some{Wa.wake_spot(_, Wa.nap_head(cs))} == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}
      {==}
    case Con{+y, +yr} 1n++i:
      wake_link(yr, Wa.after_head(cs), i, item, n, odd, had, far, get)

def wake_tail(zs: +List<C.Spot>, cs: +List<G.Cell>, far: Nat, +item: Nat, +n2: Nat, +r: Nat, +g: Nat, +j: Nat, +side: Game.Rot, +get: {List.get(&2, C.Spot, zs, far) == Some{C.Tail{False{}, item, n2, r, g, j, side}} : Maybe<&2, C.Spot>}) -> {List.get(&2, C.Spot, Wa.wake_all(zs, cs), far) == Some{C.Tail{True{}, item, n2, r, g, j, side}} : Maybe<&2, C.Spot>}:
  match zs far:
    case Nil{} i:
      Empty.absurd({List.get(&2, C.Spot, Wa.wake_all(Nil{}, cs), i) == Some{C.Tail{True{}, item, n2, r, g, j, side}} : Maybe<&2, C.Spot>}, Su.none_no(~C.Spot, C.Tail{False{}, item, n2, r, g, j, side}, get))
    case Con{+y, +yr} 0n:
      %Equal.sym(C.Spot, y, C.Tail{False{}, item, n2, r, g, j, side}, Su.some_is(~C.Spot, y, C.Tail{False{}, item, n2, r, g, j, side}, get)) : {Some{Wa.wake_spot(_, Wa.nap_head(cs))} == Some{C.Tail{True{}, item, n2, r, g, j, side}} : Maybe<&2, C.Spot>}
      {==}
    case Con{+y, +yr} 1n++i:
      wake_tail(yr, Wa.after_head(cs), i, item, n2, r, g, j, side, get)

def dawn_thru(+zs: +List<C.Spot>, +cs: +List<G.Cell>, +j: Nat, +item: Nat, +far: Nat, +owed: Nat, +q: Nat, +a: Sp.Caps, +h: Nat, +un: Sp.Under(a, item, h), +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +r: Nat, +side: Game.Rot, +gl: {List.get(&2, C.Spot, zs, j) == Some{C.Link{False{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, +gt: {List.get(&2, C.Spot, zs, far) == Some{C.Tail{False{}, item, n2, r, h, j, side}} : Maybe<&2, C.Spot>}, +d: T.Le(Lg.lag_of(Nat.is_lt(n, 10n), Lg.lag(False{}, had, odd, Lg.is_full(n2), False{})), r), +low: T.Le(Nat.add(h, Nat.mul(r, owed)), Nat.mul(5n, q))) -> Dawn(Wa.wake_all(zs, cs), j, item, C.Thru{far}, owed, q, a, zs):
  (h, (un, (n, (odd, (had, (n2, (r, (side, (wake_link(zs, cs, j, item, n, odd, had, far, gl), (wake_tail(zs, cs, far, item, n2, r, h, j, side, gt),
    (Lg.lag_fall(Nat.is_lt(n, 10n), 1n+Lg.lag(True{}, had, odd, Lg.is_full(n2), True{}), Lg.lag(False{}, had, odd, Lg.is_full(n2), False{}), r, Lg.lag_night(had, odd, Lg.is_full(n2)), d), low)))))))))))

def dawn_is(+zs: +List<C.Spot>, +cs: +List<G.Cell>, +j: Nat, +item: Nat, lip: C.Lip, +owed: Nat, +q: Nat, +a: Sp.Caps, h: Even(zs, j, item, lip, owed, q, a)) -> Dawn(Wa.wake_all(zs, cs), j, item, lip, owed, q, a, zs):
  match lip:
    case C.Onto{+quick}:
      dawn_on_is(zs, cs, j, item, quick, owed, q, a, h)
    case C.Thru{+far}:
      (+g, h1) = h
      (un, h2) = h1
      (+n, h3) = h2
      (+odd, h4) = h3
      (+had, h5) = h4
      (+n2, h6) = h5
      (+r, hs) = h6
      (+side, h7) = hs
      (gl, h8) = h7
      (gt, h9) = h8
      (d, low) = h9
      dawn_thru(zs, cs, j, item, far, owed, q, a, g, un, n, odd, had, n2, r, side, gl, gt, d, low)

# ---- All lines ----

# The plan has the blocks at the start of a line. A longer line needs its own case here, as in GenAutoInv.Front.
def Root(+ks: +List<C.Spot>, x: C.Line) -> Data:
  match x:
    case C.Line{+item, Con{+j, Nil{}}, C.Onto{+quick}}:
      Ti.Stem(ks, j, item, C.Onto{quick})
    case C.Line{+item, Con{+j, Con{+f, Nil{}}}, C.Thru{+far}}:
      M.Both({f == far : Nat}, Ti.Stem(ks, j, item, C.Thru{far}))
    case o:
      Empty

def Roots(+ks: +List<C.Spot>, ls: +List<C.Line>) -> Data:
  match ls:
    case Nil{}:
      Unit
    case Con{+x, r}:
      M.Both(Root(ks, x), Roots(ks, r))

# The credit g of a line is at most its cap.
def Within(+a: Sp.Caps, x: C.Line, +g: Nat) -> Data:
  match x:
    case C.Line{+item, blocks, lip}:
      Sp.Under(a, item, g)

def Withins(+a: Sp.Caps, ls: +List<C.Line>, gs: +List<Nat>) -> Data:
  match ls gs:
    case Nil{} Nil{}:
      Unit
    case Con{+x, r} Con{+g, s}:
      M.Both(Within(a, x, g), Withins(a, r, s))
    case _ _:
      Empty

# The rule of the next tick has the same rates.
def Rates(+a: Sp.Rule, +b: Sp.Rule) -> Data:
  M.Both({Sp.r_mk(a) == Sp.r_mk(b) : G.Maker}, M.Both({Sp.r_m(a) == Sp.r_m(b) : Nat}, {Sp.r_owed(a) == Sp.r_owed(b) : Nat}))

def rates_owed(+a: Sp.Rule, +b: Sp.Rule, +item: Nat, h: Rates(a, b)) -> {Sp.item_owed(a, item) == Sp.item_owed(b, item) : Nat}:
  (e1, h2) = h
  (e2, e3) = h2
  %e3 : {Sp.item_owed(a, item) == Nat.mul(C.need(Sp.r_mk(b), item), _) : Nat}
  %e1 : {Sp.item_owed(a, item) == Nat.mul(C.need(_, item), Sp.r_owed(a)) : Nat}
  {==}

def rates_worth(+a: Sp.Rule, +b: Sp.Rule, h: Rates(a, b)) -> {Sp.item_worth(a) == Sp.item_worth(b) : Nat}:
  (e1, h2) = h
  (e2, e3) = h2
  %e2 : {Sp.item_worth(a) == Nat.mul(_, G.ticks_of(Sp.r_mk(b))) : Nat}
  %e1 : {Sp.item_worth(a) == Nat.mul(Sp.r_m(a), G.ticks_of(_)) : Nat}
  {==}

def Dawn_line(+ru: Sp.Rule, +a: Sp.Caps, +ys: +List<C.Spot>, +x: C.Line) -> Data:
  Sigma<&2, &2, Nat, +g => M.Both(Within(a, x, g), In.Front(ru, ys, x, g))>

def dawn_onto(+ru: Sp.Rule, +a: Sp.Caps, +ys: +List<C.Spot>, +zs: +List<C.Spot>, +j: Nat, +item: Nat, +quick: Bool, d: Dawn(ys, j, item, C.Onto{quick}, Sp.item_owed(ru, item), Sp.item_worth(ru), a, zs)) -> Dawn_line(ru, a, ys, C.Line{item, [j], C.Onto{quick}}):
  (+g, d1) = d
  (un, fr) = d1
  (g, (un, fr))

def dawn_two(+ru: Sp.Rule, +a: Sp.Caps, +ys: +List<C.Spot>, +zs: +List<C.Spot>, +j: Nat, +item: Nat, +f: Nat, +far: Nat, +ef: {f == far : Nat}, d: Dawn(ys, j, item, C.Thru{far}, Sp.item_owed(ru, item), Sp.item_worth(ru), a, zs)) -> Dawn_line(ru, a, ys, C.Line{item, [j, f], C.Thru{far}}):
  (+g, d1) = d
  (un, fr) = d1
  (g, (un, (ef, fr)))

def dawn_line(x: C.Line, +e: S.Hall, +ru: Sp.Rule, +zs: +List<C.Spot>, +cs: +List<G.Cell>, +w: G.Work, +sm: Rates(S.h_r(e), ru), +st: Pu.Stand(e, None{}, zs, w), +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}, +tie: Sp.Ties(zs, zs, 0n), ro: Root(S.p_kinds(S.h_p(e)), x)) -> Dawn_line(ru, Sp.r_cap(S.h_r(e)), Wa.wake_all(zs, cs), x):
  match x:
    case C.Line{+item, Nil{}, +lip}:
      Empty.absurd(Dawn_line(ru, Sp.r_cap(S.h_r(e)), Wa.wake_all(zs, cs), C.Line{item, Nil{}, lip}), ro)
    case C.Line{+item, Con{+j, Nil{}}, C.Onto{+quick}}:
      dawn_onto(ru, Sp.r_cap(S.h_r(e)), Wa.wake_all(zs, cs), zs, j, item, quick,
        (%rates_owed(S.h_r(e), ru, item, sm) : Dawn(Wa.wake_all(zs, cs), j, item, C.Onto{quick}, _, Sp.item_worth(ru), Sp.r_cap(S.h_r(e)), zs)
          %rates_worth(S.h_r(e), ru, sm) : Dawn(Wa.wake_all(zs, cs), j, item, C.Onto{quick}, Sp.item_owed(S.h_r(e), item), _, Sp.r_cap(S.h_r(e)), zs)
          dawn_is(zs, cs, j, item, C.Onto{quick}, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), Sp.r_cap(S.h_r(e)), even_is(C.Onto{quick}, e, zs, w, j, item, ro, st, nil, tie))))
    case C.Line{+item, Con{+j, Nil{}}, C.Thru{+far}}:
      Empty.absurd(Dawn_line(ru, Sp.r_cap(S.h_r(e)), Wa.wake_all(zs, cs), C.Line{item, [j], C.Thru{far}}), ro)
    case C.Line{+item, Con{+j, Con{+f, Nil{}}}, C.Onto{+quick}}:
      Empty.absurd(Dawn_line(ru, Sp.r_cap(S.h_r(e)), Wa.wake_all(zs, cs), C.Line{item, [j, f], C.Onto{quick}}), ro)
    case C.Line{+item, Con{+j, Con{+f, Nil{}}}, C.Thru{+far}}:
      (ef, rs) = ro
      dawn_two(ru, Sp.r_cap(S.h_r(e)), Wa.wake_all(zs, cs), zs, j, item, f, far, ef,
        (%rates_owed(S.h_r(e), ru, item, sm) : Dawn(Wa.wake_all(zs, cs), j, item, C.Thru{far}, _, Sp.item_worth(ru), Sp.r_cap(S.h_r(e)), zs)
          %rates_worth(S.h_r(e), ru, sm) : Dawn(Wa.wake_all(zs, cs), j, item, C.Thru{far}, Sp.item_owed(S.h_r(e), item), _, Sp.r_cap(S.h_r(e)), zs)
          dawn_is(zs, cs, j, item, C.Thru{far}, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), Sp.r_cap(S.h_r(e)), even_is(C.Thru{far}, e, zs, w, j, item, rs, st, nil, tie))))
    case C.Line{+item, Con{+j, Con{+f, Con{+g, +r}}}, +lip}:
      Empty.absurd(Dawn_line(ru, Sp.r_cap(S.h_r(e)), Wa.wake_all(zs, cs), C.Line{item, j <> (f <> (g <> r)), lip}), ro)

# gs: the credits of the next tick, one for each line.
def Dawns(+ru: Sp.Rule, +a: Sp.Caps, +ys: +List<C.Spot>, +ls: +List<C.Line>) -> Data:
  Sigma<&2, &2, +List<Nat>, +gs => M.Both(Withins(a, ls, gs), In.Fronts(ru, ys, ls, gs))>

def dawns_more(+ru: Sp.Rule, +a: Sp.Caps, +ys: +List<C.Spot>, +x: C.Line, +r: +List<C.Line>, d: Dawn_line(ru, a, ys, x), ds: Dawns(ru, a, ys, r)) -> Dawns(ru, a, ys, x <> r):
  (+g, d1) = d
  (un, fr) = d1
  (+gs, d2) = ds
  (us, fs) = d2
  (g <> gs, ((un, us), (fr, fs)))

# All lines from the evening to the next morning. The rule ru of the next tick has no caps and a new clock.
law dawns_are:
  for ls: +List<C.Line>
  for +e: S.Hall
  for +ru: Sp.Rule
  for +zs: +List<C.Spot>
  for +cs: +List<G.Cell>
  for +w: G.Work
  for +sm: Rates(S.h_r(e), ru)
  for +st: Pu.Stand(e, None{}, zs, w)
  for +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}
  for +tie: Sp.Ties(zs, zs, 0n)
  for ro: Roots(S.p_kinds(S.h_p(e)), ls)
  Dawns(ru, Sp.r_cap(S.h_r(e)), Wa.wake_all(zs, cs), ls)

def dawns_are(ls, e, ru, zs, cs, w, sm, st, nil, tie, ro):
  match ls:
    case Nil{}:
      (Nil{}, (Unit{}, Unit{}))
    case Con{+x, +r}:
      (r1, r2) = ro
      dawns_more(ru, Sp.r_cap(S.h_r(e)), Wa.wake_all(zs, cs), x, r, dawn_line(x, e, ru, zs, cs, w, sm, st, nil, tie, r1), dawns_are(r, e, ru, zs, cs, w, sm, st, nil, tie, r2))
