
# The inlet of the trail is due and no block of the trail holds anything: it gives its item now.
def gives_now(path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +level: Nat, +w: B.Work,
  +e: {True{} == Nat.is_le(unit, level) : Bool}, +r: M.Yes(H.raw(item)), +l: M.Yes(S.lands(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), S.head_of(path))),
  +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), +sp: M.Yes(Y.spare(path, parts, w)),
  +la: M.Yes(Y.later(path, far, parts, w)), +le: M.Yes(S.leads(path, far, parts)), +di: M.Yes(S.distinct(path)), +ti: M.Yes(Nat.is_le(1n+S.waits(path, far, parts), d))) ->
    Y.Somehow(path, far, d, hope, B.warm_of(t), parts, fill_work(B.fill.go(1n, parts, t, entry, dir, back, unit, item, B.Fill{level, 0n, w}))):
  match path:
    case Nil{}:
      (Y.Gone{}, Empty.absurd(M.Yes(W.broken(fill_work(B.fill.go(1n, parts, t, entry, dir, back, unit, item, B.Fill{level, 0n, w})))), M.clash(le)))
    case Con{+i, +rs}:
      +p = Y.part_of(parts, i)
      +last = Y.pace(rs, far)
      +y = X.ready(parts, last, p, i)
      +a = {Fills{1n, entry, dir, back, unit, item, B.Fill{level, 0n, w}} : Act}
      +go = {Y.leads_good(i <> rs, far, parts, le) : M.Yes(Y.good(i <> rs, far, parts))}
      head_leads(i, rs, i <> rs, far, d, hope, B.warm_of(t), parts, behind(a, parts, t),
        (%e : M.Yes(X.lit(parts, last, p, i, fill_work(B.fed(B.ripe_give(_, parts, t, entry, dir, B.supply(back), item, w), level, unit, 0n, w))))
          fed_lit(B.give(parts, t, entry, dir, B.supply(back), item, w), level, unit, 0n, w, parts, last, i,
            X.give_got(parts, last, t, entry, dir, B.supply(back), item, i, w, X.give_on(parts, last, t, entry, dir, B.supply(back), item, i, w, l, ga, r,
              Y.next_clear(parts, last, i, M.left(Y.good_one(parts, last, p, i), Y.good(rs, far, parts), go)), {==},
              free_now(parts, last, i, w, M.left(Y.open_one(parts, last, p, i, w), Y.later(rs, far, parts, w), la), M.left(Y.bare_one(p, Y.cell_of(w, i)), Y.spare(rs, parts, w), sp)))))),
        later_act(rs, far, parts, t, a, M.right(Y.open_one(parts, last, p, i, w), Y.later(rs, far, parts, w), la), M.right(Y.good_one(parts, last, p, i), Y.good(rs, far, parts), go)),
        le, di, ti)

def stage_some(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +t: B.Tick, +a: Act, g: Y.Somehow(path, far, d, hope, warm, parts, before(a))) -> Y.Somehow(path, far, d, hope, warm, parts, behind(a, parts, t)):
  (+s, st) = g
  (s, stage_act(s, path, far, d, hope, warm, parts, t, a, st))

def due_spot(s: Y.Spot, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +level: Nat, +w: B.Work,
  +e: {True{} == Nat.is_le(unit, level) : Bool}, +r: M.Yes(H.raw(item)), +l: M.Yes(S.lands(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), S.head_of(path))),
  +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), +x: Y.Tight(s, path, far, d, True{}, B.warm_of(t), parts, w)) ->
    Y.Somehow(path, far, d, hope, B.warm_of(t), parts, fill_work(B.fill.go(1n, parts, t, entry, dir, back, unit, item, B.Fill{level, 0n, w}))):
  match s:
    case Y.Gone{}:
      (+st, +sp) = x
      (Y.Gone{}, stage_act(Y.Gone{}, path, far, d, hope, B.warm_of(t), parts, t, Fills{1n, entry, dir, back, unit, item, B.Fill{level, 0n, w}}, st))
    case Y.Leads{+aw, +i, +k, +more}:
      (+st, +sp) = x
      (Y.Leads{aw, i, k, more}, stage_act(Y.Leads{aw, i, k, more}, path, far, d, hope, B.warm_of(t), parts, t, Fills{1n, entry, dir, back, unit, item, B.Fill{level, 0n, w}}, st))
    case Y.Hopes{}:
      (+st, +sp) = x
      (+la, s1) = st
      (+le, s2) = s1
      (+di, s3) = s2
      (+ti, +ho) = s3
      gives_now(path, far, d, hope, parts, t, entry, dir, back, unit, item, level, w, e, r, l, ga, sp, la, le, di, ti)

def due_tight(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +level: Nat, +w: B.Work,
  +e: {True{} == Nat.is_le(unit, level) : Bool}, +r: M.Yes(H.raw(item)), +l: M.Yes(S.lands(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), S.head_of(path))),
  +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), g: Y.Tightly(path, far, d, True{}, B.warm_of(t), parts, w)) ->
    Y.Somehow(path, far, d, hope, B.warm_of(t), parts, fill_work(B.fill.go(1n, parts, t, entry, dir, back, unit, item, B.Fill{level, 0n, w}))):
  (+s, x) = g
  due_spot(s, path, far, d, hope, parts, t, entry, dir, back, unit, item, level, w, e, r, l, ga, x)

def plain_work(f: B.Fill, acc: B.Pour, it: M.Item) -> {fill_work(f) == B.work_of(B.absorb(f, acc, it)) : B.Work}:
  match f acc it:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      {==}
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      {==}
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      {==}

def lt_mul5(+a: Nat, +u: Nat, +h: M.Yes(Nat.is_lt(a, u))) -> M.Yes(Nat.is_le(a, Nat.mul(5n, u))):
  A.le_trans(a, u, Nat.mul(5n, u), A.lt_le(a, u, h), A.le_mul_l(5n, u, {==}))

def with_hope(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +ho: M.Yes(hope), +st: Y.Stage(Y.Hopes{}, path, far, d, True{}, warm, parts, w)) -> Y.Somehow(path, far, d, hope, warm, parts, w):
  (+la, s1) = st
  (+le, s2) = s1
  (+di, s3) = s2
  (+ti, +old) = s3
  (Y.Hopes{}, (la, (le, (di, (ti, ho)))))

# The feed of the trail's inlet, and those after it.
def fed_due(b: Bool, +rest: +List<B.Feed>, +path: +List<Nat>, +far: Nat, +d: Nat, +n: Nat, +ix: Nat, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +rate: Rate.Rate,
  +e: {b == Nat.is_le(Rate.den(rate), Nat.add(Rate.num(rate), P.head0(levels))) : Bool}, +r: M.Yes(H.raw(item)), +l: M.Yes(S.lands(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), S.head_of(path))),
  +ei: {List.length(&2, Nat, levels_of(acc)) == ix : Nat}, +lv: {P.head0(levels) == Nat.mul(n, Rate.num(rate)) : Nat},
  +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.work_of(acc))), +hw: M.Yes(H.sane(parts, Q.raws(parts), B.work_of(acc))), +st: Y.Stage(Y.Hopes{}, path, far, d, True{}, B.warm_of(t), parts, B.work_of(acc))) ->
    Fed(path, far, d, n, rate, ix, B.warm_of(t), parts, B.pour(B.Feed{entry, dir, back, item, rate} <> rest, parts, t, levels, acc)):
  match b:
    case True{}:
      +w = B.work_of(acc)
      +unit = Rate.den(rate)
      +level = Nat.add(Rate.num(rate), P.head0(levels))
      +f0 = {B.Fill{level, 0n, w} : B.Fill}
      +f1 = B.fill.go(1n, parts, t, entry, dir, back, unit, item, f0)
      +f6 = B.fill.go(6n, parts, t, entry, dir, back, unit, item, f0)
      +nx = B.absorb(B.capped(unit, f6), acc, item)
      +hope = early(1n+n, rate, ix, levels_of(B.pour(B.Feed{entry, dir, back, item, rate} <> rest, parts, t, levels, acc)))
      stage_some(path, far, d, hope, B.warm_of(t), parts, t, Pours{rest, P.tail0(levels), nx},
        (%absorb_work(f6, acc, item, unit) : Y.Somehow(path, far, d, hope, B.warm_of(t), parts, _)
          stage_some(path, far, d, hope, B.warm_of(t), parts, t, Fills{5n, entry, dir, back, unit, item, f1},
            due_tight(path, far, d, hope, parts, t, entry, dir, back, unit, item, level, w, e, r, l, ga, Y.tight_spot(Y.Hopes{}, path, far, d, True{}, B.warm_of(t), parts, w, st, hw)))))
    case False{}:
      +w = B.work_of(acc)
      +unit = Rate.den(rate)
      +level = Nat.add(Rate.num(rate), P.head0(levels))
      +nn = Nat.mul(1n+n, Rate.num(rate))
      +lt = {A.lt_of_le_false(unit, level, Equal.sym(Bool, False{}, Nat.is_le(unit, level), e)) : M.Yes(Nat.is_lt(level, unit))}
      +f = {B.Fill{level, 0n, w} : B.Fill}
      +nx = B.absorb(f, acc, item)
      +el = {Equal.cong(Nat, Nat, z => Nat.add(Rate.num(rate), z), P.head0(levels), Nat.mul(n, Rate.num(rate)), lv) : {level == nn : Nat}}
      +len = List.length(&2, Nat, levels_of(acc))
      +out = levels_of(B.pour(rest, parts, t, P.tail0(levels), nx))
      %fill_none(6n, parts, t, entry, dir, back, unit, item, level, 0n, w, e) : Fed(path, far, d, n, rate, ix, B.warm_of(t), parts, B.pour(rest, parts, t, P.tail0(levels), B.absorb(B.capped(unit, _), acc, item)))
      %min_left(level, Nat.mul(5n, unit), lt_mul5(level, unit, lt)) : Fed(path, far, d, n, rate, ix, B.warm_of(t), parts, B.pour(rest, parts, t, P.tail0(levels), B.absorb(B.Fill{_, 0n, w}, acc, item)))
      with_hope(path, far, d, early(1n+n, rate, ix, out), B.warm_of(t), parts, B.work_of(B.pour(rest, parts, t, P.tail0(levels), nx)),
        M.joined(Nat.is_eq(nth0(ix, out), nn), Nat.is_lt(nn, unit), (%ei : M.Yes(Nat.is_eq(nth0(_, out), nn))
          %Equal.sym(Nat, nth0(len, out), nth0(len, levels_of(nx)), levels_kept(rest, parts, t, P.tail0(levels), nx, len, (%Equal.sym(Nat, List.length(&2, Nat, levels_of(nx)), 1n+len, longer(f, acc, item)) : M.Yes(Nat.is_lt(len, _))
            A.lt_succ(len)))) : M.Yes(Nat.is_eq(_, nn))
          %Equal.sym(+List<Nat>, levels_of(nx), List.append(&2, Nat, levels_of(acc), [level]), absorb_levels(f, acc, item)) : M.Yes(Nat.is_eq(nth0(len, _), nn))
          %Equal.sym(Nat, nth0(len, List.append(&2, Nat, levels_of(acc), [level])), level, append_new(levels_of(acc), level)) : M.Yes(Nat.is_eq(_, nn))
          %el : M.Yes(Nat.is_eq(level, _))
          A.is_eq_refl(level)), (%el : M.Yes(Nat.is_lt(_, unit))
          lt)),
        stage_act(Y.Hopes{}, path, far, d, True{}, B.warm_of(t), parts, t, Pours{rest, P.tail0(levels), nx}, (%plain_work(f, acc, item) : Y.Stage(Y.Hopes{}, path, far, d, True{}, B.warm_of(t), parts, _)
          st)))
