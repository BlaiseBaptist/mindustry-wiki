
# ---- The last belt ----

def raw_of(a: M.Item, +h: M.Yes(H.allow(Q.rawk(), a))) -> M.Yes(H.raw(a)):
  match a:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      h

def heads_on(l: M.Load, +k: Nat, +speed: U32, +r: M.Yes(H.load_ok(Q.rawk(), l)), +h: M.Yes(V.nears(l, k, speed))) -> M.Yes(W.heads(l, k, speed)):
  match l:
    case M.Empty{}:
      h
    case M.One{+a, +p}:
      M.joined(H.raw(a), W.soon(k, speed, p), raw_of(a, r), h)
    case M.Two{+a, +p, +b, +q}:
      M.joined(H.raw(a), W.soon(k, speed, p), raw_of(a, M.left(H.allow(Q.rawk(), a), H.allow(Q.rawk(), b), r)), h)
    case M.Three{+a, +p, +b, +q, +c, +s}:
      M.joined(H.raw(a), W.soon(k, speed, p), raw_of(a, M.left(H.allow(Q.rawk(), a), H.allow(Q.rawk(), b) && H.allow(Q.rawk(), c), r)), h)

def lead_eye(c: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +k: Nat, +h: M.Yes(V.eye(X.full(parts, X.belt_part(speed, arm, rot, to), i, k), c)),
  +f: M.Yes(H.fits(X.belt_part(speed, arm, rot, to), Some{Q.rawm()}, c, i, parts, Q.raws(parts)))) -> M.Yes(W.eye(W.Lead{k, speed}, c)):
  match c:
    case None{}:
      H.no_yes(M.Yes(False{}), f)
    case Some{B.Belt{+load, +low, +nap}}:
      +z = Nat.is_eq(nap, 0n)
      M.joined(z, W.heads(load, k, speed), M.left(z, V.nears(load, k, speed), h), heads_on(load, k, speed, f, M.right(z, V.nears(load, k, speed), h)))
LEADEYE

def tally_one(b: Bool, +c: Bool, +n: Nat, +h: M.Yes(Nat.is_eq(Nat.add(M.ones(b), n), 1n)), f: M.Yes(Nat.is_eq(n, 1n)) -> M.Yes(c)) -> M.Yes(b || c):
  match b:
    case True{}:
      {==}
    case False{}:
      f(h)

def tally_has(xs: +List<Nat>, +j: Nat, +h: M.Yes(Nat.is_eq(V.tally(xs, j), 1n))) -> M.Yes(B.has_nat(xs, j)):
  match xs:
    case Nil{}:
      h
    case Con{+x, +r}:
      tally_one(Nat.is_eq(x, j), B.has_nat(r, j), V.tally(r, j), h, +z => tally_has(r, j, z))

def sink_is(p: Maybe<&2, B.Part>, +h: M.Yes(S.is_sink(p))) -> {p == Some{B.Sink{}} : Maybe<&2, B.Part>}:
  match p:
    case Some{B.Sink{}}:
      {==}
SINKIS

def Broke(+k: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +x: B.State) -> Data:
  M.Yes(Last.faulted(C.run(~B.Live, ~B.step, k, B.Live{B.Plant{parts, feeds}, x})))

def stay_run(k: Nat, +x: B.Live, +h: M.Yes(Last.faulted(x))) -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, k, x))):
  match k:
    case 0n:
      h
    case 1n+n:
      stay_run(n, B.step(x), Last.still_faulted(x, h))

def last_ends(part: Maybe<&2, B.Part>, +i: Nat, +k: Nat, +far: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool,
  +ep: {part == Y.part_of(parts, i) : Maybe<&2, B.Part>}, +pl: M.Yes(V.placed(V.Awaits{}, X.full(parts, part, i, k), i, B.Work{cells, Nil{}, order, 0n, False{}, False{}})), +le: M.Yes(S.way_out(far, parts, part)), +lc: M.Yes(Nat.is_eq(k, X.furthest(part, far))),
  +fi: M.Yes(H.fits(part, Q.some_part(part), List.get(&2, B.Cell, cells, i), i, parts, Q.raws(parts)))) -> Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}):
  match part:
    case Some{B.Track{+speed, +arm, +rot, Some{+v}, False{}}}:
      +p = X.belt_part(speed, arm, rot, v)
      +c = List.get(&2, B.Cell, cells, i)
      +w = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      +y = X.full(parts, p, i, far)
      +pf = {(%M.nat_sound(k, far, lc) : M.Yes(V.placed(V.Awaits{}, X.full(parts, p, i, _), i, w))
        pl) : M.Yes(V.placed(V.Awaits{}, y, i, w))}
      +li = V.lined(V.Awaits{}, B.asleep(c), 0n, V.tally(order, i))
      Last.bad_faults(0n, far, parts, i, v, speed, arm, rot, Equal.sym(Maybe<&2, B.Part>, p, Y.part_of(parts, i), ep), sink_is(Y.part_of(parts, v), M.right(S.quick(far, speed), S.is_sink(Y.part_of(parts, v)), le)), feeds,
        B.State{cells, order, levels, clock, warm, fault}, W.or_right(fault, W.placed(False{}, W.Lead{far, speed}, i, w), M.joined(W.eye(W.Lead{far, speed}, c), W.lined(False{}, i, c, Nil{}, order), lead_eye(c, parts, speed, arm, rot, v, i, far, M.left(V.eye(y, c), li, pf), fi),
          W.or_left(B.has_nat(order, i), Bool.not(False{}) && (B.asleep(c) || False{}), tally_has(order, i, M.left(Nat.is_eq(V.tally(order, i), 1n), Nat.is_eq(Nat.add(M.ones(B.asleep(c)), 0n), 0n), M.right(V.eye(y, c), li, pf)))))))
    case Some{B.Sink{}}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), Y.none_sunk(List.get(&2, B.Cell, cells, i), 7n, M.one(), i, V.placed_eye(B.Work{cells, Nil{}, order, 0n, False{}, False{}}, V.Awaits{}, X.full(parts, Some{B.Sink{}}, i, k), i, pl)))
LASTENDS

# The time is up: the last belt has an item, and it goes out.
def time_up(s: Y.Spot, x: B.State, +path: +List<Nat>, +far: Nat, +n: Nat, +r: Rate.Rate, +k: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +h: Dawn(s, path, far, 0n, n, r, k, parts, x)) -> Broke(1n+far, parts, feeds, x):
  match s x:
    case Y.Gone{} B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      stay_run(1n+far, B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}, h)
    case Y.Hopes{} B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      (st, u) = h
      (+la, s1) = st
      (+le, s2) = s1
      (+di, s3) = s2
      (+ti, +ho) = s3
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(ti))
    case Y.Leads{False{}, +i, +m, +more} B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      (st, u) = h
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      (+di, s4) = s3
      (+ti, +s5) = s4
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(ti))
    case Y.Leads{True{}, +i, +m, Con{+j, +more}} B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      (st, u) = h
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      (+di, s4) = s3
      (+ti, +s5) = s4
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(ti))
    case Y.Leads{True{}, +i, +m, Nil{}} B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      (st, u) = h
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      (+di, s4) = s3
      (+ti, s5) = s4
      (+lc, +cw) = s5
      (+hq, +ga) = u
      +w = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      last_ends(Y.part_of(parts, i), i, m, far, parts, feeds, cells, order, levels, clock, warm, fault, {==}, pl, le, lc,
        Q.fits_at(parts, i, Y.part_of(parts, i), w, {==}, M.left(H.sane(parts, Q.raws(parts), w), Q.calms(List.length(&2, B.Part, parts), n, parts, w), hq)))

# ---- One tick, and all of them ----

def now_run(p: B.Pour, +path: +List<Nat>, +far: Nat, +q: Nat, +n: Nat, +r: Rate.Rate, +k: Nat, +parts: +List<B.Part>, +t: B.Tick, +clock: Nat, +fault: Bool,
  +en: {Nat.add(q, 2n+n) == 40n : Nat}, +sn: M.Yes(Q.steps(1n+n)), +ev: M.Yes(Q.evens(parts)), +du: M.Yes(S.due_by(Nat.sub(39n, S.waits(path, far, parts)), r)),
  +hq: M.Yes(Q.quiet(n, parts, B.work_of(p))), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.work_of(p))), g: Fed(path, far, 1n+q, n, r, k, B.warm_of(t), parts, p)) ->
    Dawns(path, far, q, 1n+n, r, k, parts, state_of(B.close(B.ran(parts, t, p), clock, fault))):
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      +fuel = Nat.mul(4n, List.length(&2, B.Part, parts))
      dusks({B.Pour{levels, coal, sand, B.run(fuel, parts, t, w)} : B.Pour}, path, far, q, n, r, k, parts, B.warm_of(t), clock, fault, en, du, Y.run_spot(fuel, w, path, far, q, early(1n+n, r, k, levels), n, parts, t, en, sn, ev, hq, ga, g))

def dusks(+p: B.Pour, +path: +List<Nat>, +far: Nat, +q: Nat, +n: Nat, +r: Rate.Rate, +k: Nat, +parts: +List<B.Part>, +warm: Bool, +clock: Nat, +fault: Bool,
  +en: {Nat.add(q, 2n+n) == 40n : Nat}, +du: M.Yes(S.due_by(Nat.sub(39n, S.waits(path, far, parts)), r)),
  g: Y.Ran(path, far, 1n+q, early(1n+n, r, k, levels_of(p)), warm, n, parts, B.work_of(p))) -> Dawns(path, far, q, 1n+n, r, k, parts, state_of(B.close(p, clock, fault))):
  (+s, x) = g
  dusk(s, p, path, far, q, n, r, k, parts, warm, clock, fault, en, du, x)

def closed_bad(p: B.Pour, +clock: Nat) -> M.Yes(fault_at(state_of(B.close(p, clock, True{})))):
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}:
      {==}

def one_tick(s: Y.Spot, x: B.State, +path: +List<Nat>, +far: Nat, +q: Nat, +n: Nat, +k: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>,
  +en: {Nat.add(q, 2n+n) == 40n : Nat}, +sn: M.Yes(Q.steps(1n+n)), +ev: M.Yes(Q.evens(parts)), +raw: M.Yes(Q.all_raw(feeds)), +ff: M.Yes(S.fed_first(List.get(&2, B.Feed, feeds, k), parts, Nat.sub(39n, S.waits(path, far, parts)), S.head_of(path))),
  +du: M.Yes(S.due_by(Nat.sub(39n, S.waits(path, far, parts)), rate_at(List.get(&2, B.Feed, feeds, k)))), +h: Dawn(s, path, far, 1n+q, n, rate_at(List.get(&2, B.Feed, feeds, k)), k, parts, x)) ->
    Dawns(path, far, q, 1n+n, rate_at(List.get(&2, B.Feed, feeds, k)), k, parts, state_of(B.tick(B.Plant{parts, feeds}, x))):
  match s x:
    case Y.Gone{} B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +w = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      +p = B.ran(parts, t, B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, w}))
      (Y.Gone{}, (%Equal.sym(Bool, fault, True{}, h) : M.Yes(fault_at(state_of(B.close(p, now, _))))
        closed_bad(p, now)))
    case Y.Hopes{} B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      (st, u) = h
      (+la, s1) = st
      (+le, s2) = s1
      (+di, s3) = s2
      (+ti, +ho) = s3
      (+hq, +ga) = u
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +w = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      +p0 = {B.Pour{Nil{}, 0n, 0n, w} : B.Pour}
      +r = rate_at(List.get(&2, B.Feed, feeds, k))
      +a = {Pours{feeds, levels, p0} : Act}
      +nn = Nat.mul(n, Rate.num(r))
      now_run(B.pour(feeds, parts, t, levels, p0), path, far, q, n, r, k, parts, t, now, fault, en, sn, ev, du,
        Q.quiet_pour(n, parts, feeds, t, levels, p0, raw, hq), gated_act(List.length(&2, B.Part, parts), parts, t, a, ga),
        pour_due(k, feeds, path, far, 1n+q, n, Nat.sub(39n, S.waits(path, far, parts)), k, parts, t, levels, p0, raw, ff, {==}, M.nat_sound(nth0(k, levels), nn, M.left(Nat.is_eq(nth0(k, levels), nn), Nat.is_lt(nn, Rate.den(r)), ho)), ga, hq,
          (la, (le, (di, (ti, {==}))))))
    case Y.Leads{+aw, +i, +m, +more} B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      (+st, u) = h
      (+hq, +ga) = u
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +w = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      +p0 = {B.Pour{Nil{}, 0n, 0n, w} : B.Pour}
      +r = rate_at(List.get(&2, B.Feed, feeds, k))
      +a = {Pours{feeds, levels, p0} : Act}
      +p = B.pour(feeds, parts, t, levels, p0)
      now_run(p, path, far, q, n, r, k, parts, t, now, fault, en, sn, ev, du,
        Q.quiet_pour(n, parts, feeds, t, levels, p0, raw, hq), gated_act(List.length(&2, B.Part, parts), parts, t, a, ga),
        (Y.Leads{aw, i, m, more}, stage_act(Y.Leads{aw, i, m, more}, path, far, 1n+q, early(1n+n, r, k, levels_of(p)), warm, parts, t, a, st)))

def dawn_ends(+path: +List<Nat>, +far: Nat, +n: Nat, +r: Rate.Rate, +k: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +x: B.State, g: Dawns(path, far, 0n, n, r, k, parts, x)) -> Broke(1n+far, parts, feeds, x):
  (+s, h) = g
  time_up(s, x, path, far, n, r, k, parts, feeds, h)

def next_dawn(+x: B.State, +path: +List<Nat>, +far: Nat, +q: Nat, +n: Nat, +k: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>,
  +en: {Nat.add(q, 2n+n) == 40n : Nat}, +sn: M.Yes(Q.steps(1n+n)), +ev: M.Yes(Q.evens(parts)), +raw: M.Yes(Q.all_raw(feeds)), +ff: M.Yes(S.fed_first(List.get(&2, B.Feed, feeds, k), parts, Nat.sub(39n, S.waits(path, far, parts)), S.head_of(path))),
  +du: M.Yes(S.due_by(Nat.sub(39n, S.waits(path, far, parts)), rate_at(List.get(&2, B.Feed, feeds, k)))), g: Dawns(path, far, 1n+q, n, rate_at(List.get(&2, B.Feed, feeds, k)), k, parts, x)) ->
    Dawns(path, far, q, 1n+n, rate_at(List.get(&2, B.Feed, feeds, k)), k, parts, state_of(B.tick(B.Plant{parts, feeds}, x))):
  (+s, h) = g
  one_tick(s, x, path, far, q, n, k, parts, feeds, en, sn, ev, raw, ff, du, h)

def after_in(r: B.After, +k: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +h: Broke(k, parts, feeds, state_of(r))) -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, k, B.after(B.Plant{parts, feeds}, r)))):
  match r:
    case B.After{+s, rep}:
      h

def pred_eq(+a: Nat, +b: Nat, +e: {1n+a == 1n+b : Nat}) -> {a == b : Nat}:
  Equal.cong(Nat, Nat, z => A.pred(z), 1n+a, 1n+b, e)

# n ticks are over and d are left: after them and as many more as the last belt needs, the print is at fault.
def days(d: Nat, x: B.State, +path: +List<Nat>, +far: Nat, +n: Nat, +k: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>,
  +en: {Nat.add(d, 1n+n) == 40n : Nat}, +ev: M.Yes(Q.evens(parts)), +raw: M.Yes(Q.all_raw(feeds)), +ff: M.Yes(S.fed_first(List.get(&2, B.Feed, feeds, k), parts, Nat.sub(39n, S.waits(path, far, parts)), S.head_of(path))),
  +du: M.Yes(S.due_by(Nat.sub(39n, S.waits(path, far, parts)), rate_at(List.get(&2, B.Feed, feeds, k)))), g: Dawns(path, far, d, n, rate_at(List.get(&2, B.Feed, feeds, k)), k, parts, x)) -> Broke(Nat.add(d, 1n+far), parts, feeds, x):
  match d x:
    case 0n +x:
      dawn_ends(path, far, n, rate_at(List.get(&2, B.Feed, feeds, k)), k, parts, feeds, x, g)
    case 1n++q +x:
      +e2 = {Equal.trans(Nat, Nat.add(q, 2n+n), 1n+Nat.add(q, 1n+n), 40n, A.add_succ(q, 1n+n), en) : {Nat.add(q, 2n+n) == 40n : Nat}}
      after_in(B.tick(B.Plant{parts, feeds}, x), Nat.add(q, 1n+far), parts, feeds,
        days(q, state_of(B.tick(B.Plant{parts, feeds}, x)), path, far, 1n+n, k, parts, feeds, e2, ev, raw, ff, du,
          next_dawn(x, path, far, q, n, k, parts, feeds, e2, Q.steps_less(q, 1n+n, (%Equal.sym(Nat, Nat.add(q, 1n+n), 39n, pred_eq(Nat.add(q, 1n+n), 39n, en)) : M.Yes(Q.steps(_))
            Q.all_steps())), ev, raw, ff, du, g)))
