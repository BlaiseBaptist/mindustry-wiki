import Base
import ./Arith.bend as A
import ./AutoCaps.bend as Ca
import ./AutoFire.bend as Fi
import ./AutoGoes.bend as Go
import ./AutoLine.bend as Li
import ./AutoNight.bend as Ni
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoScene.bend as Sc
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./AutoTie.bend as Ti
import ./AutoTies.bend as Tz
import ./AutoWake.bend as Wa
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Law.bend as L
import ./Machine.bend as M
import ./Timing.bend as T

# The print between two ticks, and how the evening becomes the next morning.

# ---- What never changes ----

def Fixed(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +z: Pu.Sizes) -> Data:
  Sc.Firm(S.Hall{p, parts, Nil{}, Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}}, B.tick_of(0n, True{}), z)

def site_hall(x: Sp.Spot, +p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +o1: +List<B.Cell>, +o2: +List<B.Cell>, +n1: Nat, +n2: Nat, +c1: Sp.Caps, +c2: Sp.Caps, +i: Nat, +b: B.Part, h: Sc.Site(S.Hall{p, parts, o1, Sp.Rule{ts, o, g, vq, vs, m, owed, n1, c1}}, i, b, x)) -> Sc.Site(S.Hall{p, parts, o2, Sp.Rule{ts, o, g, vq, vs, m, owed, n2, c2}}, i, b, x):
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      h
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      h
    case Sp.Drain{+fresh, +quick, +side, +due, +s9}:
      h
    case Sp.Idle{+fresh}:
      Unit{}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      h
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      h
    case Sp.Rest{}:
      Unit{}

def sites_hall(ps: +List<B.Part>, ks: +List<Sp.Spot>, +p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +o1: +List<B.Cell>, +o2: +List<B.Cell>, +n1: Nat, +n2: Nat, +c1: Sp.Caps, +c2: Sp.Caps, +i: Nat, h: Sc.Sites(S.Hall{p, parts, o1, Sp.Rule{ts, o, g, vq, vs, m, owed, n1, c1}}, ps, ks, i)) -> Sc.Sites(S.Hall{p, parts, o2, Sp.Rule{ts, o, g, vq, vs, m, owed, n2, c2}}, ps, ks, i):
  match ps ks:
    case Con{+b, +pr} Con{+k, +kr}:
      (x, y) = h
      (site_hall(k, p, parts, ts, o, g, vq, vs, m, owed, o1, o2, n1, n2, c1, c2, i, b, x), sites_hall(pr, kr, p, parts, ts, o, g, vq, vs, m, owed, o1, o2, n1, n2, c1, c2, 1n+i, y))
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{+k, +kr}:
      Unit{}
    case Con{+b, +pr} Nil{}:
      Unit{}

law firm_now:
  for +p: Pl.Plan
  for +parts: +List<B.Part>
  for +ts: M.Timing
  for +o: U32
  for +g: U32
  for +vq: Nat
  for +vs: Nat
  for +m: Nat
  for +owed: Nat
  for +z: Pu.Sizes
  for +olds: +List<B.Cell>
  for +now: Nat
  for +cap: Sp.Caps
  for +warm: Bool
  for +lit: Sc.Lit(warm, olds)
  for h: Fixed(p, parts, ts, o, g, vq, vs, m, owed, z)
  Sc.Firm(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, B.tick_of(now, warm), z)

def firm_now(p, parts, ts, o, g, vq, vs, m, owed, z, olds, now, cap, warm, lit, h):
  (a, b) = h
  (ge, fi) = a
  (nu, si) = b
  ((ge, ({==}, lit)), (nu, sites_hall(parts, Pl.p_kinds(p), p, parts, ts, o, g, vq, vs, m, owed, Nil{}, olds, 0n, now, Sp.Free{}, cap, 0n, si)))

# ---- The head of a line, between two ticks ----

# g: the credit.
def Front(+xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, lip: Pl.Lip, +owed: Nat, +q: Nat, +g: Nat) -> Data:
  match lip:
    case Pl.Onto{+quick}:
      Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Dr.Due, +due => M.Both({List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}, Li.Calm(g, owed, q, Sp.room(quick, False{}), 0n, Dr.rear(due)))>>
    case Pl.Thru{+far}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => Sigma<&2, &2, Nat, +n2 => Sigma<&2, &2, Nat, +r => M.Both({List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, M.Both({List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{True{}, item, n2, r, g, j}} : Maybe<&2, Sp.Spot>}, M.Both(T.Le(Sp.lag_of(Nat.is_lt(n, 10n), 1n+Sp.lag(True{}, had, odd, Sp.is_full(n2), True{})), r), T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)))))>>>>>

def Fronts(+xs: +List<Sp.Spot>, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +m: Nat, +owed: Nat, +gc: Nat, +gs: Nat) -> Data:
  M.Both(Front(xs, jc, M.Coal{}, qc, owed, Nat.mul(m, 40n), gc), Front(xs, js, M.Sand{}, qs, owed, Nat.mul(m, 20n), gs))

# top: a bound on the blocks that are due, done or asleep.
def Morn(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +top: Nat, +now: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat) -> Data:
  M.Both(Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), M.Both(Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n), M.Both(Pu.Fuel(Nat.mul(3n, top), top, B.Work{cells, Nil{}, order, 0n, False{}, False{}}),
    M.Both(M.Both({Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}, {Ta.sum(xs, Ta.Did{}) == 0n : Nat}), Fronts(xs, jc, qc, js, qs, m, owed, gc, gs)))))

# ---- A head in the evening ----

def none_due(b: Bool, +h: {0n == M.ones(b) : Nat}) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(A.le_of_eq(1n, 0n, Equal.sym(Nat, 0n, 1n, h))))
    case False{}:
      {==}

def wake_get(xs: +List<Sp.Spot>, j: Nat, +cs: +List<B.Cell>, +x: Sp.Spot, +h: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}) -> Sigma<&2, &2, Bool, +n => {List.get(&2, Sp.Spot, Wa.wake_all(xs, cs), j) == Some{Wa.wake_spot(x, n)} : Maybe<&2, Sp.Spot>}>:
  match xs j:
    case Nil{} i:
      Empty.absurd(Sigma<&2, &2, Bool, +n => {List.get(&2, Sp.Spot, Wa.wake_all(Nil{}, cs), i) == Some{Wa.wake_spot(x, n)} : Maybe<&2, Sp.Spot>}>, Su.none_no(~Sp.Spot, x, h))
    case Con{+y, +r} 0n:
      (Wa.nap_head(cs), (%Su.some_is(~Sp.Spot, y, x, h) : {Some{Wa.wake_spot(y, Wa.nap_head(cs))} == Some{Wa.wake_spot(_, Wa.nap_head(cs))} : Maybe<&2, Sp.Spot>}
        {==}))
    case Con{+y, +r} 1n++i:
      wake_get(r, i, Wa.after_head(cs), x, h)

# The credit is at most its cap, and what the head's spot says of it.
def Even_on(+zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +owed: Nat, +q: Nat, +a: Sp.Caps) -> Data:
  Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(a, item, h), Sigma<&2, &2, Dr.Due, +due => M.Both({List.get(&2, Sp.Spot, zs, j) == Some{Sp.Head{False{}, item, quick, due, h}} : Maybe<&2, Sp.Spot>}, Li.Calm(h, owed, q, Sp.room(quick, False{}), 0n, Dr.rear(due)))>)>

def even_go(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +quick: Bool, fresh: Bool, +due: Dr.Due, +h: Nat, +fr: {fresh == False{} : Bool}, +get: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Head{fresh, item, quick, due, h}} : Maybe<&2, Sp.Spot>}, +un: Sp.Under(Sp.r_cap(S.h_r(e)), item, h), +ca: Li.Calm(h, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, Sp.togo(fresh, Dr.rear(due)))) -> Even_on(zs, j, item, quick, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e))):
  match fresh:
    case True{}:
      Empty.absurd(Even_on(zs, j, item, quick, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e))), A.true_false(fr))
    case False{}:
      (h, (un, (due, (get, ca))))

def even_found(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +quick: Bool, +fresh: Bool, +due: Dr.Due, +h: Nat, +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}, +get: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Head{fresh, item, quick, due, h}} : Maybe<&2, Sp.Spot>},
  fo: Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Head{fresh, item, quick, due, h}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Even_on(zs, j, item, quick, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e))):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (fit, q) = r4
  (a, f1) = fit
  (nm, un) = a
  (ru, ca) = f1
  (qa, qb) = q
  even_go(e, zs, w, j, item, quick, fresh, due, h, none_due(fresh, (%nil : {L.count(_, j) == M.ones(fresh) : Nat}
    qa)), get, un, ca)

def even_lead(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +quick: Bool, +st: Pu.Stand(e, None{}, zs, w), +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}, l: Ti.Lead(zs, j, item, quick)) -> Even_on(zs, j, item, quick, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e))):
  (+fresh, l1) = l
  (+due, l2) = l1
  (+h, +get) = l2
  even_found(e, zs, w, j, item, quick, fresh, due, h, nil, get, Fi.found(e, None{}, zs, w, j, Sp.Head{fresh, item, quick, due, h}, get, st))

law even_on_is:
  for +e: S.Hall
  for +zs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +item: M.Item
  for +quick: Bool
  for +kj: {List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), j) == Some{Sp.Head{False{}, item, quick, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}
  for +st: Pu.Stand(e, None{}, zs, w)
  for +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}
  Even_on(zs, j, item, quick, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e)))

def even_on_is(e, zs, w, j, item, quick, kj, st, nil):
  even_lead(e, zs, w, j, item, quick, st, nil, Ti.lead_is(e, None{}, zs, w, j, item, quick, kj, st))

def front_woken(+zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, +item: M.Item, +quick: Bool, +owed: Nat, +q: Nat, +h: Nat, +due: Dr.Due, +ca: Li.Calm(h, owed, q, Sp.room(quick, False{}), 0n, Dr.rear(due)), g: Sigma<&2, &2, Bool, +n => {List.get(&2, Sp.Spot, Wa.wake_all(zs, cs), j) == Some{Wa.wake_spot(Sp.Head{False{}, item, quick, due, h}, n)} : Maybe<&2, Sp.Spot>}>) -> Front(Wa.wake_all(zs, cs), j, item, Pl.Onto{quick}, owed, q, h):
  (+n, gn) = g
  (Bool.not(n), (due, (gn, ca)))

# The credit in the morning.
def Dawn_on(+ys: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +owed: Nat, +q: Nat, +a: Sp.Caps, +zs: +List<Sp.Spot>) -> Data:
  Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(a, item, h), Front(ys, j, item, Pl.Onto{quick}, owed, q, h))>

def dawn_on_is(+zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, +item: M.Item, +quick: Bool, +owed: Nat, +q: Nat, +a: Sp.Caps, h: Even_on(zs, j, item, quick, owed, q, a)) -> Dawn_on(Wa.wake_all(zs, cs), j, item, quick, owed, q, a, zs):
  (+g, h1) = h
  (un, h2) = h1
  (+due, h3) = h2
  (+get, ca) = h3
  (g, (un, front_woken(zs, cs, j, item, quick, owed, q, g, due, ca, wake_get(zs, j, cs, Sp.Head{False{}, item, quick, due, g}, get))))

# ---- A phase conveyor in the evening ----

# The same for both kinds of line.
def Even(+zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, lip: Pl.Lip, +owed: Nat, +q: Nat, +a: Sp.Caps) -> Data:
  match lip:
    case Pl.Onto{+quick}:
      Even_on(zs, j, item, quick, owed, q, a)
    case Pl.Thru{+far}:
      Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(a, item, h), Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => Sigma<&2, &2, Nat, +n2 => Sigma<&2, &2, Nat, +r => M.Both({List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{False{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, M.Both({List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{False{}, item, n2, r, h, j}} : Maybe<&2, Sp.Spot>}, M.Both(T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(False{}, had, odd, Sp.is_full(n2), False{})), r), T.Le(Nat.add(h, Nat.mul(r, owed)), Nat.mul(5n, q)))))>>>>>)>

# The credit in the morning.
def Dawn(+ys: +List<Sp.Spot>, +j: Nat, +item: M.Item, +lip: Pl.Lip, +owed: Nat, +q: Nat, +a: Sp.Caps, +zs: +List<Sp.Spot>) -> Data:
  Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(a, item, h), Front(ys, j, item, lip, owed, q, h))>

def even_thru(+e: S.Hall, +zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +far: Nat, +owed: Nat, +q: Nat, +a: Sp.Caps, +fr: Bool, +n: Nat, +odd: Bool, +had: Bool, +fr2: Bool, +n2: Nat, +r: Nat, +h: Nat, +e1: {fr == False{} : Bool}, +e2: {fr2 == False{} : Bool},
  +gl: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{fr, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gt: {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{fr2, item, n2, r, h, j}} : Maybe<&2, Sp.Spot>}, +un: Sp.Under(a, item, h), +low: T.Le(Nat.add(h, Nat.mul(r, owed)), Nat.mul(5n, q)), +d: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(fr, had, odd, Sp.is_full(n2), fr2)), r)) -> Even(zs, j, item, Pl.Thru{far}, owed, q, a):
  (h, (un, (n, (odd, (had, (n2, (r, ((%e1 : {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{_, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}
    gl), ((%e2 : {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{_, item, n2, r, h, j}} : Maybe<&2, Sp.Spot>}
      gt), ((%e2 : T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(False{}, had, odd, Sp.is_full(n2), _)), r)
        %e1 : T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(_, had, odd, Sp.is_full(n2), fr2)), r)
        d), low))))))))))

def drawn_le(+j: Nat, +fr: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +fr2: Bool, +it2: M.Item, +n2: Nat, +r: Nat, +h: Nat, +from: Nat, d: Sp.Drawn(j, fr, item, n, odd, had, Some{Sp.Tail{fr2, it2, n2, r, h, from}})) -> T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(fr, had, odd, Sp.is_full(n2), fr2)), r):
  (a, b) = d
  (c, le) = b
  le

def fresh_none(+x: Sp.Spot, +c: B.Cell, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nil: {todo == Nil{} : +List<Nat>}, q: Sp.Queue(j, x, c, todo, done)) -> {Sp.fresh_of(x) == False{} : Bool}:
  (qa, qb) = q
  none_due(Sp.fresh_of(x), (%nil : {L.count(_, j) == M.ones(Sp.fresh_of(x)) : Nat}
    qa))

def found_fresh(+r: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +j: Nat, +x: Sp.Spot, +ps: +List<B.Part>, +cs: +List<B.Cell>, +os: +List<B.Cell>, +nil: {todo == Nil{} : +List<Nat>}, fo: Sp.Found(r, todo, done, j, j, x, ps, cs, os)) -> {Sp.fresh_of(x) == False{} : Bool}:
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (fit, q) = r4
  fresh_none(x, c, j, todo, done, nil, q)

def found_tail(+r0: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +far: Nat, +fr2: Bool, +item: M.Item, +n2: Nat, +r: Nat, +h: Nat, +j: Nat, +ps: +List<B.Part>, +cs: +List<B.Cell>, +os: +List<B.Cell>, fo: Sp.Found(r0, todo, done, far, far, Sp.Tail{fr2, item, n2, r, h, j}, ps, cs, os)) -> M.Both(Sp.Under(Sp.r_cap(r0), item, h), T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(r0))), Nat.mul(5n, Nat.mul(Sp.r_m(r0), Sp.worth(item))))):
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

def even_two(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +far: Nat, +fr: Bool, +n: Nat, +odd: Bool, +had: Bool, +fr2: Bool, +n2: Nat, +r: Nat, +h: Nat, +gl: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{fr, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gt: {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{fr2, item, n2, r, h, j}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, None{}, zs, w), +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}, +tie: Sp.Ties(zs, zs, 0n),
  u: M.Both(Sp.Under(Sp.r_cap(S.h_r(e)), item, h), T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))))) -> Even(zs, j, item, Pl.Thru{far}, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e))):
  (un, low) = u
  even_thru(e, zs, j, item, far, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e)), fr, n, odd, had, fr2, n2, r, h,
    found_fresh(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, Sp.Link{fr, item, n, odd, had, far}, S.h_parts(e), B.cells_of(w), S.h_olds(e), nil, Fi.found(e, None{}, zs, w, j, Sp.Link{fr, item, n, odd, had, far}, gl, st)),
    found_fresh(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), far, Sp.Tail{fr2, item, n2, r, h, j}, S.h_parts(e), B.cells_of(w), S.h_olds(e), nil, Fi.found(e, None{}, zs, w, far, Sp.Tail{fr2, item, n2, r, h, j}, gt, st)),
    gl, gt, un, low, drawn_le(j, fr, item, n, odd, had, fr2, item, n2, r, h, j, (%gt : Sp.Drawn(j, fr, item, n, odd, had, _)
      Tz.tie_at(zs, j, Sp.Link{fr, item, n, odd, had, far}, gl, tie))))

def even_link(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +far: Nat, +st: Pu.Stand(e, None{}, zs, w), +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}, +tie: Sp.Ties(zs, zs, 0n), a: Ti.Linked(zs, j, item, far), b: Ti.Tailed(zs, far, item, j)) -> Even(zs, j, item, Pl.Thru{far}, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e))):
  (+fr, a1) = a
  (+n, a2) = a1
  (+odd, a3) = a2
  (+had, gl) = a3
  (+fr2, b1) = b
  (+n2, b2) = b1
  (+r, b3) = b2
  (+h, +gt) = b3
  even_two(e, zs, w, j, item, far, fr, n, odd, had, fr2, n2, r, h, gl, gt, st, nil, tie,
    found_tail(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), far, fr2, item, n2, r, h, j, S.h_parts(e), B.cells_of(w), S.h_olds(e), Fi.found(e, None{}, zs, w, far, Sp.Tail{fr2, item, n2, r, h, j}, gt, st)))

law even_is:
  for lip: Pl.Lip
  for +e: S.Hall
  for +zs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +item: M.Item
  for +kj: Ti.Stem(Pl.p_kinds(S.h_p(e)), j, item, lip)
  for +st: Pu.Stand(e, None{}, zs, w)
  for +nil: {Se.todo_of(w) == Nil{} : +List<Nat>}
  for +tie: Sp.Ties(zs, zs, 0n)
  Even(zs, j, item, lip, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.r_cap(S.h_r(e)))

def even_is(lip, e, zs, w, j, item, kj, st, nil, tie):
  match lip:
    case Pl.Onto{+quick}:
      even_on_is(e, zs, w, j, item, quick, kj, st, nil)
    case Pl.Thru{+far}:
      (k1, k2) = kj
      even_link(e, zs, w, j, item, far, st, nil, tie, Ti.linked_is(e, None{}, zs, w, j, item, far, k1, st), Ti.tailed_is(e, None{}, zs, w, far, item, j, k2, st))

def wake_link(zs: +List<Sp.Spot>, cs: +List<B.Cell>, j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +get: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{False{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}) -> {List.get(&2, Sp.Spot, Wa.wake_all(zs, cs), j) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}:
  match zs j:
    case Nil{} i:
      Empty.absurd({List.get(&2, Sp.Spot, Wa.wake_all(Nil{}, cs), i) == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, Su.none_no(~Sp.Spot, Sp.Link{False{}, item, n, odd, had, far}, get))
    case Con{+y, +yr} 0n:
      %Equal.sym(Sp.Spot, y, Sp.Link{False{}, item, n, odd, had, far}, Su.some_is(~Sp.Spot, y, Sp.Link{False{}, item, n, odd, had, far}, get)) : {Some{Wa.wake_spot(_, Wa.nap_head(cs))} == Some{Sp.Link{True{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}
      {==}
    case Con{+y, +yr} 1n++i:
      wake_link(yr, Wa.after_head(cs), i, item, n, odd, had, far, get)

def wake_tail(zs: +List<Sp.Spot>, cs: +List<B.Cell>, far: Nat, +item: M.Item, +n2: Nat, +r: Nat, +g: Nat, +j: Nat, +get: {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{False{}, item, n2, r, g, j}} : Maybe<&2, Sp.Spot>}) -> {List.get(&2, Sp.Spot, Wa.wake_all(zs, cs), far) == Some{Sp.Tail{True{}, item, n2, r, g, j}} : Maybe<&2, Sp.Spot>}:
  match zs far:
    case Nil{} i:
      Empty.absurd({List.get(&2, Sp.Spot, Wa.wake_all(Nil{}, cs), i) == Some{Sp.Tail{True{}, item, n2, r, g, j}} : Maybe<&2, Sp.Spot>}, Su.none_no(~Sp.Spot, Sp.Tail{False{}, item, n2, r, g, j}, get))
    case Con{+y, +yr} 0n:
      %Equal.sym(Sp.Spot, y, Sp.Tail{False{}, item, n2, r, g, j}, Su.some_is(~Sp.Spot, y, Sp.Tail{False{}, item, n2, r, g, j}, get)) : {Some{Wa.wake_spot(_, Wa.nap_head(cs))} == Some{Sp.Tail{True{}, item, n2, r, g, j}} : Maybe<&2, Sp.Spot>}
      {==}
    case Con{+y, +yr} 1n++i:
      wake_tail(yr, Wa.after_head(cs), i, item, n2, r, g, j, get)

# A night takes one tick off the wait.
def lag_night(had: Bool, odd: Bool, full: Bool) -> T.Le(1n+Sp.lag(True{}, had, odd, full, True{}), Sp.lag(False{}, had, odd, full, False{})):
  match had odd full:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

def dawn_thru(+zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, +item: M.Item, +far: Nat, +owed: Nat, +q: Nat, +a: Sp.Caps, +h: Nat, +un: Sp.Under(a, item, h), +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +r: Nat, +gl: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{False{}, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gt: {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{False{}, item, n2, r, h, j}} : Maybe<&2, Sp.Spot>}, +d: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(False{}, had, odd, Sp.is_full(n2), False{})), r), +low: T.Le(Nat.add(h, Nat.mul(r, owed)), Nat.mul(5n, q))) -> Dawn(Wa.wake_all(zs, cs), j, item, Pl.Thru{far}, owed, q, a, zs):
  (h, (un, (n, (odd, (had, (n2, (r, (wake_link(zs, cs, j, item, n, odd, had, far, gl), (wake_tail(zs, cs, far, item, n2, r, h, j, gt),
    (Ni.lag_fall(Nat.is_lt(n, 10n), 1n+Sp.lag(True{}, had, odd, Sp.is_full(n2), True{}), Sp.lag(False{}, had, odd, Sp.is_full(n2), False{}), r, lag_night(had, odd, Sp.is_full(n2)), d), low))))))))))

def dawn_is(+zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, +item: M.Item, lip: Pl.Lip, +owed: Nat, +q: Nat, +a: Sp.Caps, h: Even(zs, j, item, lip, owed, q, a)) -> Dawn(Wa.wake_all(zs, cs), j, item, lip, owed, q, a, zs):
  match lip:
    case Pl.Onto{+quick}:
      dawn_on_is(zs, cs, j, item, quick, owed, q, a, h)
    case Pl.Thru{+far}:
      (+g, h1) = h
      (un, h2) = h1
      (+n, h3) = h2
      (+odd, h4) = h3
      (+had, h5) = h4
      (+n2, h6) = h5
      (+r, h7) = h6
      (gl, h8) = h7
      (gt, h9) = h8
      (d, low) = h9
      dawn_thru(zs, cs, j, item, far, owed, q, a, g, un, n, odd, had, n2, r, gl, gt, d, low)

# ---- The whole print ----

def stand_wake(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +zs: +List<Sp.Spot>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +top: T.Le(now, 19n), h: Pu.Stand(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, None{}, zs, B.Work{cells, done, Nil{}, sold, wrong, lost})) ->
    Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, B.later(now), Sp.Free{}}}, None{}, Wa.wake_all(zs, cells), B.Work{cells, Nil{}, Wa.rev(done), 0n, False{}, False{}}):
  (bl, ok) = h
  (go, b1) = bl
  (ki, b2) = b1
  (va, b3) = b2
  (a1, a2) = b3
  ((Ti.good_cap(parts, Wa.wake_all(zs, cells), cells, cells, ts, o, g, vq, vs, m, owed, B.later(now), cap, Sp.Free{}, Wa.rev(done), Nil{}, 0n, Ti.unders_free(Wa.wake_all(zs, cells)),
      Wa.good_wake(parts, zs, cells, olds, ts, o, g, vq, vs, m, owed, now, cap, top, done, 0n, go)),
    (Equal.trans(+List<Sp.Spot>, Pl.kinds_of(Wa.wake_all(zs, cells)), Pl.kinds_of(zs), Pl.p_kinds(p), Ni.kinds_wake(zs, cells), ki),
      (va, (S.all_reverse(done, Nil{}, Pl.p_kinds(p), a2, Unit{}), Unit{})))), ({==}, {==}))

def fuel_num(+d: Nat, +x: Nat, +top: Nat, +h: T.Le(Nat.add(Nat.add(0n, d), x), top)) -> M.Both(T.Le(Nat.add(Nat.mul(3n, d), Nat.mul(2n, x)), Nat.mul(3n, top)), T.Le(Nat.add(Nat.add(d, 0n), x), top)):
  (T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Times{3n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [d, x, top], (h, (h, (h, Unit{}))), {==}),
    (%Equal.sym(Nat, Nat.add(d, 0n), d, A.add_zero(d)) : T.Le(Nat.add(_, x), top)
      h))

def len_rev(xs: +List<Nat>, +ys: +List<Nat>) -> {M.len(List.reverse.go(&2, Nat, xs, ys)) == Nat.add(M.len(xs), M.len(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, r, x <> ys)), Nat.add(M.len(r), 1n+M.len(ys)), 1n+Nat.add(M.len(r), M.len(ys)), len_rev(r, x <> ys), A.add_succ(M.len(r), M.len(ys)))

def fuel_wake(+n: Nat, +top: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, h: Pu.Fuel(n, top, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> Pu.Fuel(Nat.mul(3n, top), top, B.Work{cells, Nil{}, Wa.rev(done), 0n, False{}, False{}}):
  (a, b) = h
  %Equal.sym(Nat, M.len(Wa.rev(done)), M.len(done), Equal.trans(Nat, M.len(Wa.rev(done)), Nat.add(M.len(done), 0n), M.len(done), len_rev(done, Nil{}), A.add_zero(M.len(done)))) :
    M.Both(T.Le(Nat.add(Nat.mul(3n, _), Nat.mul(2n, S.naps(cells))), Nat.mul(3n, top)), T.Le(Nat.add(Nat.add(_, 0n), S.naps(cells)), top))
  fuel_num(M.len(done), S.naps(cells), top, b)

def yet_wake(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +ki: {Pl.kinds_of(zs) == Pl.p_kinds(p) : +List<Sp.Spot>}, +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}) -> {Ta.sum(Wa.wake_all(zs, cs), Ta.Yet{}) == Pl.p_k(p) : Nat}:
  Equal.trans(Nat, Ta.sum(Wa.wake_all(zs, cs), Ta.Yet{}), Ca.melts(Pl.kinds_of(zs)), Pl.p_k(p), Ni.yet_wake(zs, cs), (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(zs), Pl.p_kinds(p), ki) : {Ca.melts(_) == Pl.p_k(p) : Nat}
    mk))

def few_kinds(bs: +List<Nat>, +xs: +List<Sp.Spot>, h: Ni.Few(bs, Pl.kinds_of(xs))) -> Ni.Few(bs, xs):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (a, t) = h
      ((%Ni.own_kinds(xs, b) : T.Le(_, 40n)
        a), few_kinds(r, xs, t))

# The morning after, with credits below their caps.
def Next(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +top: Nat, +now: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +ys: +List<Sp.Spot>, +hc: Nat, +hs: Nat) -> Data:
  Sigma<&2, &2, Nat, +gc => Sigma<&2, &2, Nat, +gs => M.Both(M.Both(T.Le(gc, hc), T.Le(gs, hs)), Morn(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, now, cells, order, ys, gc, gs))>>

def next_by(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +top: Nat, +now: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +ys: +List<Sp.Spot>, +hc: Nat, +hs: Nat, +zs: +List<Sp.Spot>,
  +st: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, ys, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ou: Ta.Outlets(Pl.p_outs(p), ys, 0n, 0n), +fu: Pu.Fuel(Nat.mul(3n, top), top, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ye: M.Both({Ta.sum(ys, Ta.Yet{}) == Pl.p_k(p) : Nat}, {Ta.sum(ys, Ta.Did{}) == 0n : Nat}),
  a: Dawn(ys, jc, M.Coal{}, qc, owed, Nat.mul(m, 40n), Sp.Tied{hc, hs}, zs), b: Dawn(ys, js, M.Sand{}, qs, owed, Nat.mul(m, 20n), Sp.Tied{hc, hs}, zs)) -> Next(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, now, cells, order, ys, hc, hs):
  (+gc, a1) = a
  (uc, fc) = a1
  (+gs, b1) = b
  (us, fs) = b1
  (gc, (gs, ((uc, us), (st, (ou, (fu, (ye, (fc, fs))))))))

def kinds_in(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +zs: +List<Sp.Spot>, +w: B.Work, +st: Pu.Stand(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, None{}, zs, w)) -> {Pl.kinds_of(zs) == Pl.p_kinds(p) : +List<Sp.Spot>}:
  Go.stand_kinds(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, None{}, zs, w, st)

def good_in(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +zs: +List<Sp.Spot>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, h: Pu.Stand(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, None{}, zs, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> Sp.Good(parts, zs, cells, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, Nil{}, done, 0n):
  (bl, ok) = h
  (go, b1) = bl
  go

law morn_next:
  for +p: Pl.Plan
  for +parts: +List<B.Part>
  for +ts: M.Timing
  for +o: U32
  for +g: U32
  for +vq: Nat
  for +vs: Nat
  for +m: Nat
  for +owed: Nat
  for +jc: Nat
  for +qc: Pl.Lip
  for +js: Nat
  for +qs: Pl.Lip
  for +n: Nat
  for +top: Nat
  for +olds: +List<B.Cell>
  for +now: Nat
  for +hc: Nat
  for +hs: Nat
  for +zs: +List<Sp.Spot>
  for +cells: +List<B.Cell>
  for +done: +List<Nat>
  for +sold: Nat
  for +wrong: Bool
  for +lost: Bool
  for +le: T.Le(now, 19n)
  for +kc: Ti.Stem(Pl.p_kinds(p), jc, M.Coal{}, qc)
  for +ks: Ti.Stem(Pl.p_kinds(p), js, M.Sand{}, qs)
  for +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}
  for +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p))
  for +st: Pu.Stand(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Tied{hc, hs}}}, None{}, zs, B.Work{cells, done, Nil{}, sold, wrong, lost})
  for +ou: Ta.Outlets(Pl.p_outs(p), zs, 0n, 0n)
  for +fu: Pu.Fuel(n, top, B.Work{cells, done, Nil{}, sold, wrong, lost})
  Next(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, B.later(now), cells, Wa.rev(done), Wa.wake_all(zs, cells), hc, hs)

def morn_next(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, n, top, olds, now, hc, hs, zs, cells, done, sold, wrong, lost, le, kc, ks, mk, few, st, ou, fu):
  +w = {B.Work{cells, done, Nil{}, sold, wrong, lost} : B.Work}
  +cap = {Sp.Tied{hc, hs} : Sp.Caps}
  +e = {S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Tied{hc, hs}}} : S.Hall}
  +ki = {kinds_in(p, parts, ts, o, g, vq, vs, m, owed, olds, now, cap, zs, w, st) : {Pl.kinds_of(zs) == Pl.p_kinds(p) : +List<Sp.Spot>}}
  next_by(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, B.later(now), cells, Wa.rev(done), Wa.wake_all(zs, cells), hc, hs, zs, stand_wake(p, parts, ts, o, g, vq, vs, m, owed, olds, now, cap, zs, cells, done, sold, wrong, lost, le, st),
    Ni.outlets_wake(Pl.p_outs(p), parts, zs, cells, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, done, 0n, good_in(p, parts, ts, o, g, vq, vs, m, owed, olds, now, cap, zs, cells, done, sold, wrong, lost, st),
      few_kinds(Pl.p_outs(p), zs, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(zs), Pl.p_kinds(p), ki) : Ni.Few(Pl.p_outs(p), _)
        few)), ou),
    fuel_wake(n, top, cells, done, sold, wrong, lost, fu), (yet_wake(p, parts, ts, o, g, vq, vs, m, owed, zs, cells, ki, mk), Ni.did_wake(zs, cells)),
    dawn_is(zs, cells, jc, M.Coal{}, qc, owed, Nat.mul(m, 40n), cap, even_is(qc, e, zs, w, jc, M.Coal{}, kc, st, {==}, M.snd(Ta.Owes(Pl.p_outs(p), zs, 0n, 0n), Sp.Ties(zs, zs, 0n), ou))),
    dawn_is(zs, cells, js, M.Sand{}, qs, owed, Nat.mul(m, 20n), cap, even_is(qs, e, zs, w, js, M.Sand{}, ks, st, {==}, M.snd(Ta.Owes(Pl.p_outs(p), zs, 0n, 0n), Sp.Ties(zs, zs, 0n), ou))))
