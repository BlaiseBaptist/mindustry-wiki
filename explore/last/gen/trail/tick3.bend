
# The feeds before it, the feed of the trail's inlet, and the ones after it.
def pour_due(k: Nat, fs: +List<B.Feed>, +path: +List<Nat>, +far: Nat, +d: Nat, +n: Nat, +end: Nat, +ix: Nat, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour,
  +raw: M.Yes(Q.all_raw(fs)), +ff: M.Yes(S.fed_first(List.get(&2, B.Feed, fs, k), parts, end, S.head_of(path))), +ei: {Nat.add(List.length(&2, Nat, levels_of(acc)), k) == ix : Nat}, +lv: {nth0(k, levels) == Nat.mul(n, Rate.num(rate_at(List.get(&2, B.Feed, fs, k)))) : Nat},
  +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.work_of(acc))), +hq: M.Yes(Q.quiet(n, parts, B.work_of(acc))), +st: Y.Stage(Y.Hopes{}, path, far, d, True{}, B.warm_of(t), parts, B.work_of(acc))) ->
    Fed(path, far, d, n, rate_at(List.get(&2, B.Feed, fs, k)), ix, B.warm_of(t), parts, B.pour(fs, parts, t, levels, acc)):
  match k fs:
    case 0n Nil{}:
      Empty.absurd(Fed(path, far, d, n, rate_at(None{}), ix, B.warm_of(t), parts, acc), M.clash(ff))
    case 1n+k Nil{}:
      Empty.absurd(Fed(path, far, d, n, rate_at(None{}), ix, B.warm_of(t), parts, acc), M.clash(ff))
    case 0n Con{B.Feed{+entry, +dir, +back, +item, +rate}, +rest}:
      +due = S.due_by(end, rate)
      +la = S.lands(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), S.head_of(path))
      +w = B.work_of(acc)
      fed_due(Nat.is_le(Rate.den(rate), Nat.add(Rate.num(rate), P.head0(levels))), rest, path, far, d, n, ix, parts, t, levels, acc, entry, dir, back, item, rate, {==},
        M.left(H.raw(item), due && la, ff), M.right(due, la, M.right(H.raw(item), due && la, ff)),
        Equal.trans(Nat, List.length(&2, Nat, levels_of(acc)), Nat.add(List.length(&2, Nat, levels_of(acc)), 0n), ix, Equal.sym(Nat, Nat.add(List.length(&2, Nat, levels_of(acc)), 0n), List.length(&2, Nat, levels_of(acc)), A.add_zero(List.length(&2, Nat, levels_of(acc)))), ei),
        lv, ga, M.left(H.sane(parts, Q.raws(parts), w), Q.calms(List.length(&2, B.Part, parts), n, parts, w), hq), st)
    case 1n++j Con{+f, +rest}:
      +a = B.fill(f, parts, t, P.head0(levels), B.work_of(acc))
      +nx = {B.absorb(a, acc, B.item_of(f)) : B.Pour}
      +r1 = H.raw(B.item_of(f))
      +act = {Pours{[f], levels, acc} : Act}
      +len = List.length(&2, Nat, levels_of(acc))
      pour_due(j, rest, path, far, d, n, end, ix, parts, t, P.tail0(levels), nx, M.right(r1, Q.all_raw(rest), raw), ff,
        (%Equal.sym(Nat, List.length(&2, Nat, levels_of(nx)), 1n+len, longer(a, acc, B.item_of(f))) : {Nat.add(_, j) == ix : Nat}
          Equal.trans(Nat, 1n+Nat.add(len, j), Nat.add(len, 1n+j), ix, Equal.sym(Nat, Nat.add(len, 1n+j), 1n+Nat.add(len, j), A.add_succ(len, j)), ei)), lv,
        gated_act(List.length(&2, B.Part, parts), parts, t, act, ga), Q.quiet_pour(n, parts, [f], t, levels, acc, M.joined(r1, True{}, M.left(r1, Q.all_raw(rest), raw), {==}), hq),
        stage_act(Y.Hopes{}, path, far, d, True{}, B.warm_of(t), parts, t, act, st))

# ---- A tick ----

def work_at(s: B.State) -> B.Work:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      B.Work{cells, Nil{}, order, 0n, False{}, False{}}

def levels_at(s: B.State) -> +List<Nat>:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      levels

def warm_at(s: B.State) -> Bool:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      warm

def fault_at(s: B.State) -> Bool:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      fault

# The state between two ticks, d ticks before the time is up, after n of them.
def Dawn(s: Y.Spot, +path: +List<Nat>, +far: Nat, +d: Nat, +n: Nat, +r: Rate.Rate, +k: Nat, +parts: +List<B.Part>, +x: B.State) -> Data:
  match s:
    case Y.Gone{}:
      M.Yes(fault_at(x))
    case o:
      M.Both(Y.Stage(s, path, far, d, early(n, r, k, levels_at(x)), warm_at(x), parts, work_at(x)), M.Both(M.Yes(Q.quiet(n, parts, work_at(x))), M.Yes(X.gated(List.length(&2, B.Part, parts), parts, work_at(x)))))

def Dawns(+path: +List<Nat>, +far: Nat, +d: Nat, +n: Nat, +r: Rate.Rate, +k: Nat, +parts: +List<B.Part>, +x: B.State) -> Type:
  &s:Y.Spot -> Dawn(s, path, far, d, n, r, k, parts, x)

def state_of(r: B.After) -> B.State:
  match r:
    case B.After{s, report}:
      s

# There is time left: before the inlet is due, one tick more.
def time_left(+q: Nat, +n: Nat, +ws: Nat, +r: Rate.Rate, +en: {Nat.add(q, 2n+n) == 40n : Nat}, +du: M.Yes(S.due_by(Nat.sub(39n, ws), r)), +lt: M.Yes(Nat.is_lt(Nat.mul(1n+n, Rate.num(r)), Rate.den(r)))) -> M.Yes(Nat.is_le(1n+ws, q)):
  +e = Nat.sub(39n, ws)
  +u = Rate.den(r)
  +nn = Rate.num(r)
  +dl = {M.right(Nat.is_lt(0n, u), Nat.is_le(u, Nat.mul(e, nn)), du) : M.Yes(Nat.is_le(u, Nat.mul(e, nn)))}
  +c1 = {below(1n+n, e, nn, A.lt_le_trans(Nat.mul(1n+n, nn), u, Nat.mul(e, nn), lt, dl)) : M.Yes(Nat.is_lt(1n+n, e))}
  +c2 = {sub_left(39n, ws, 1n+n, c1) : M.Yes(Nat.is_le(2n+Nat.add(n, ws), 39n))}
  cancel_le(2n+n, 1n+ws, q, (%A.add_comm(q, 2n+n) : M.Yes(Nat.is_le(Nat.add(2n+n, 1n+ws), _))
    %Equal.sym(Nat, Nat.add(q, 2n+n), 40n, en) : M.Yes(Nat.is_le(Nat.add(2n+n, 1n+ws), _))
    %Equal.sym(Nat, Nat.add(2n+n, 1n+ws), 1n+Nat.add(2n+n, ws), A.add_succ(2n+n, ws)) : M.Yes(Nat.is_le(_, 40n))
    c2))

def below(+a: Nat, +b: Nat, +c: Nat, +h: M.Yes(Nat.is_lt(Nat.mul(a, c), Nat.mul(b, c)))) -> M.Yes(Nat.is_lt(a, b)):
  below_by(Nat.is_lt(a, b), a, b, c, {==}, h)

def below_by(x: Bool, +a: Nat, +b: Nat, +c: Nat, +e: {Nat.is_lt(a, b) == x : Bool}, +h: M.Yes(Nat.is_lt(Nat.mul(a, c), Nat.mul(b, c)))) -> M.Yes(x):
  match x:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), A.lt_not_le(Nat.mul(a, c), Nat.mul(b, c), h, A.mul_le_mul_r(b, a, c, A.le_of_lt_false(a, b, e))))

def sub_left(c: Nat, w: Nat, +a: Nat, +h: M.Yes(Nat.is_lt(a, Nat.sub(c, w)))) -> M.Yes(Nat.is_le(1n+Nat.add(a, w), c)):
  match c w:
    case 0n +w:
      H.no_yes(M.Yes(Nat.is_le(1n+Nat.add(a, w), 0n)), lt_none(a, h))
    case 1n++c 0n:
      %Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a)) : M.Yes(Nat.is_le(1n+_, 1n+c))
      lt_up(a, 1n+c, h)
    case 1n++c 1n++w:
      %Equal.sym(Nat, Nat.add(a, 1n+w), 1n+Nat.add(a, w), A.add_succ(a, w)) : M.Yes(Nat.is_le(1n+_, 1n+c))
      sub_left(c, w, a, h)

def lt_none(a: Nat, +h: M.Yes(Nat.is_lt(a, 0n))) -> M.Yes(False{}):
  match a:
    case 0n:
      h
    case 1n+a:
      h

def lt_up(+a: Nat, +c: Nat, +h: M.Yes(Nat.is_lt(a, c))) -> M.Yes(Nat.is_le(1n+a, c)):
  %A.lt_succ_le(a, c) : M.Yes(_)
  h

def cancel_le(c: Nat, +a: Nat, +b: Nat, +h: M.Yes(Nat.is_le(Nat.add(c, a), Nat.add(c, b)))) -> M.Yes(Nat.is_le(a, b)):
  match c:
    case 0n:
      h
    case 1n+c:
      cancel_le(c, a, b, h)

# What the end of the tick makes of it.
def dusk_lead(aw: Bool, +i: Nat, +k: Nat, +more: +List<Nat>, +path: +List<Nat>, +far: Nat, +q: Nat, +n: Nat, +hope: Bool, +hope2: Bool, +warm: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +st: Y.Stage(Y.Leads{aw, i, k, more}, path, far, 1n+q, hope, warm, parts, B.Work{cells, done, Nil{}, sold, wrong, lost})) ->
    Y.Stage(Y.Leads{True{}, i, k, more}, path, far, q, hope2, True{}, parts, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost})):
  match aw:
    case True{}:
      (+pl, s1) = st
      Empty.absurd(Y.Stage(Y.Leads{True{}, i, k, more}, path, far, q, hope2, True{}, parts, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost})),
        M.clash(M.right(V.eye(X.full(parts, Y.part_of(parts, i), i, k), List.get(&2, B.Cell, cells, i)), False{}, pl)))
    case False{}:
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      (+di, s4) = s3
      (+ti, s5) = s4
      (+lc, +cw) = s5
      +p = Y.part_of(parts, i)
      +y = X.full(parts, p, i, k)
      (Y.lead_next(y, i, cells, done, sold, wrong, lost, Y.bear_awake(List.get(&2, B.Cell, cells, i), X.kind_part(p), X.width(parts, p, k), X.speed_part(p), X.skip_part(p, i), V.placed_eye(B.Work{cells, done, Nil{}, sold, wrong, lost}, V.Somewhere{}, y, i, pl)), pl),
        (Y.later_next(more, far, parts, cells, done, sold, wrong, lost, la), (le, (di, (ti, (lc, {==}))))))

def dusk(s: Y.Spot, p: B.Pour, +path: +List<Nat>, +far: Nat, +q: Nat, +n: Nat, +r: Rate.Rate, +k: Nat, +parts: +List<B.Part>, +warm: Bool, +clock: Nat, +fault: Bool,
  +en: {Nat.add(q, 2n+n) == 40n : Nat}, +du: M.Yes(S.due_by(Nat.sub(39n, S.waits(path, far, parts)), r)),
  +x: M.Both(Y.Stage(s, path, far, 1n+q, early(1n+n, r, k, levels_of(p)), warm, parts, B.work_of(p)), Y.Calm(s, n, parts, B.work_of(p)))) -> Dawns(path, far, q, 1n+n, r, k, parts, state_of(B.close(p, clock, fault))):
  match s p:
    case Y.Gone{} B.Pour{+levels, coal, sand, B.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      (+st, +u) = x
      (Y.Gone{}, W.or_right(fault, lost || wrong, st))
    case Y.Hopes{} B.Pour{+levels, coal, sand, B.Work{+cells, +done, Con{+a, +b}, +sold, +wrong, +lost}}:
      (+st, c) = x
      (+a1, c1) = c
      (+a2, +a3) = c1
      Empty.absurd(Dawns(path, far, q, 1n+n, r, k, parts, B.State{cells, List.reverse.go(&2, Nat, done, a <> b), levels, clock, True{}, fault || (lost || wrong)}), M.clash(a3))
    case Y.Leads{+aw, +i, +m, +more} B.Pour{+levels, coal, sand, B.Work{+cells, +done, Con{+a, +b}, +sold, +wrong, +lost}}:
      (+st, c) = x
      (+a1, c1) = c
      (+a2, +a3) = c1
      Empty.absurd(Dawns(path, far, q, 1n+n, r, k, parts, B.State{cells, List.reverse.go(&2, Nat, done, a <> b), levels, clock, True{}, fault || (lost || wrong)}), M.clash(a3))
    case Y.Hopes{} B.Pour{+levels, coal, sand, B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}}:
      (+st, c) = x
      (+la, s1) = st
      (+le, s2) = s1
      (+di, s3) = s2
      (+ti, +ho) = s3
      (+a1, c1) = c
      (+a2, +a3) = c1
      +nn = Nat.mul(1n+n, Rate.num(r))
      (Y.Hopes{}, ((Y.later_next(path, far, parts, cells, done, sold, wrong, lost, la), (le, (di, (time_left(q, n, S.waits(path, far, parts), r, en, du, M.right(Nat.is_eq(nth0(k, levels), nn), Nat.is_lt(nn, Rate.den(r)), ho)), ho)))),
        (Q.quiet_next(n, parts, cells, done, sold, wrong, lost, a1), Y.gated_next(List.length(&2, B.Part, parts), parts, cells, done, sold, wrong, lost, a2))))
    case Y.Leads{+aw, +i, +m, +more} B.Pour{+levels, coal, sand, B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}}:
      (+st, c) = x
      (+a1, c1) = c
      (+a2, +a3) = c1
      (Y.Leads{True{}, i, m, more}, (dusk_lead(aw, i, m, more, path, far, q, n, early(1n+n, r, k, levels), early(1n+n, r, k, levels), warm, parts, cells, done, sold, wrong, lost, st),
        (Q.quiet_next(n, parts, cells, done, sold, wrong, lost, a1), Y.gated_next(List.length(&2, B.Part, parts), parts, cells, done, sold, wrong, lost, a2))))
