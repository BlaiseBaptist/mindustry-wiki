import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./Last.bend as Last
import ./LastFrame.bend as W
import ./LastLead.bend as V
import ./LastQuiet.bend as Q
import ./LastSplit.bend as S
import ./LastTrail.bend as X
import ./LastWay.bend as Y
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# The last case of four needed smelters, part 5: the inlets, and one tick after the other. The inlet of the
# trail puts its first item on the trail as soon as its backlog reaches one, and that is early enough.

# ---- Backlogs ----

def nth0(k: Nat, xs: +List<Nat>) -> Nat:
  match k:
    case 0n:
      P.head0(xs)
    case 1n+j:
      nth0(j, P.tail0(xs))

def levels_of(p: B.Pour) -> +List<Nat>:
  match p:
    case B.Pour{levels, coal, sand, work}:
      levels

def level_of(f: B.Fill) -> Nat:
  match f:
    case B.Fill{level, count, w}:
      level

def fill_work(f: B.Fill) -> B.Work:
  match f:
    case B.Fill{level, count, w}:
      w

def append_len(xs: +List<Nat>, +x: Nat) -> {List.length(&2, Nat, List.append(&2, Nat, xs, [x])) == 1n+List.length(&2, Nat, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      Equal.cong(Nat, Nat, z => 1n+z, List.length(&2, Nat, List.append(&2, Nat, r, [x])), 1n+List.length(&2, Nat, r), append_len(r, x))

def append_new(xs: +List<Nat>, +x: Nat) -> {nth0(List.length(&2, Nat, xs), List.append(&2, Nat, xs, [x])) == x : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      append_new(r, x)

def append_old(j: Nat, xs: +List<Nat>, +x: Nat, +h: M.Yes(Nat.is_lt(j, List.length(&2, Nat, xs)))) -> {nth0(j, List.append(&2, Nat, xs, [x])) == nth0(j, xs) : Nat}:
  match j xs:
    case 0n Nil{}:
      H.no_yes({nth0(0n, [x]) == nth0(0n, Nil{}) : Nat}, h)
    case 1n+j Nil{}:
      H.no_yes({nth0(1n+j, [x]) == nth0(1n+j, Nil{}) : Nat}, h)
    case 0n Con{+y, +r}:
      {==}
    case 1n+j Con{+y, +r}:
      append_old(j, r, x, h)

def absorb_levels(f: B.Fill, acc: B.Pour, it: M.Item) -> {levels_of(B.absorb(f, acc, it)) == List.append(&2, Nat, levels_of(acc), [level_of(f)]) : +List<Nat>}:
  match f acc it:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      {==}
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      {==}
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      {==}

def absorb_work(f: B.Fill, acc: B.Pour, it: M.Item, +unit: Nat) -> {fill_work(f) == B.work_of(B.absorb(B.capped(unit, f), acc, it)) : B.Work}:
  match f acc it:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      {==}
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      {==}
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      {==}

def longer(+f: B.Fill, +acc: B.Pour, +it: M.Item) -> {List.length(&2, Nat, levels_of(B.absorb(f, acc, it))) == 1n+List.length(&2, Nat, levels_of(acc)) : Nat}:
  %Equal.sym(+List<Nat>, levels_of(B.absorb(f, acc, it)), List.append(&2, Nat, levels_of(acc), [level_of(f)]), absorb_levels(f, acc, it)) : {List.length(&2, Nat, _) == 1n+List.length(&2, Nat, levels_of(acc)) : Nat}
  append_len(levels_of(acc), level_of(f))

# The feeds after it leave the backlog of an earlier one alone.
def levels_kept(fs: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +j: Nat, +h: M.Yes(Nat.is_lt(j, List.length(&2, Nat, levels_of(acc))))) ->
    {nth0(j, levels_of(B.pour(fs, parts, t, levels, acc))) == nth0(j, levels_of(acc)) : Nat}:
  match fs:
    case Nil{}:
      {==}
    case Con{+f, +rest}:
      +a = B.fill(f, parts, t, P.head0(levels), B.work_of(acc))
      +n = List.length(&2, Nat, levels_of(acc))
      +nx = {B.absorb(a, acc, B.item_of(f)) : B.Pour}
      Equal.trans(Nat, nth0(j, levels_of(B.pour(rest, parts, t, P.tail0(levels), nx))), nth0(j, levels_of(nx)), nth0(j, levels_of(acc)),
        levels_kept(rest, parts, t, P.tail0(levels), nx, j, (%Equal.sym(Nat, List.length(&2, Nat, levels_of(nx)), 1n+n, longer(a, acc, B.item_of(f))) : M.Yes(Nat.is_lt(j, _))
          A.lt_trans(j, n, 1n+n, h, A.lt_succ(n)))),
        (%Equal.sym(+List<Nat>, levels_of(nx), List.append(&2, Nat, levels_of(acc), [level_of(a)]), absorb_levels(a, acc, B.item_of(f))) : {nth0(j, _) == nth0(j, levels_of(acc)) : Nat}
          append_old(j, levels_of(acc), level_of(a), h)))

# ---- What feeding leaves alone ----

type Act is Data:
  Fills{n: Nat, entry: Maybe<&2, Nat>, dir: Game.Rot, back: Nat, unit: Nat, item: M.Item, f: B.Fill}
  Pours{fs: +List<B.Feed>, levels: +List<Nat>, acc: B.Pour}

def before(a: Act) -> B.Work:
  match a:
    case Fills{n, entry, dir, back, unit, item, f}:
      fill_work(f)
    case Pours{fs, levels, acc}:
      B.work_of(acc)

def behind(a: Act, +parts: +List<B.Part>, +t: B.Tick) -> B.Work:
  match a:
    case Fills{+n, +entry, +dir, +back, +unit, +item, +f}:
      fill_work(B.fill.go(n, parts, t, entry, dir, back, unit, item, f))
    case Pours{+fs, +levels, +acc}:
      B.work_of(B.pour(fs, parts, t, levels, acc))

def filled_in(f: B.Fill, +now: V.Mode, +y: V.Eye, +j: Nat, +h: M.Yes(V.seen(now, y, j, fill_work(f)))) -> V.Filled_seen(f, now, y, j):
  match f:
    case B.Fill{level, count, w}:
      h

def filled_out(f: B.Fill, +now: V.Mode, +y: V.Eye, +j: Nat, h: V.Filled_seen(f, now, y, j)) -> M.Yes(V.seen(now, y, j, fill_work(f))):
  match f:
    case B.Fill{level, count, w}:
      h

def act_seen(a: Act, +parts: +List<B.Part>, +t: B.Tick, +now: V.Mode, +y: V.Eye, +j: Nat, +np: M.Yes(V.clear(parts, y)), +h: M.Yes(V.seen(now, y, j, before(a)))) -> M.Yes(V.seen(now, y, j, behind(a, parts, t))):
  match a:
    case Fills{+n, +entry, +dir, +back, +unit, +item, +f}:
      filled_out(B.fill.go(n, parts, t, entry, dir, back, unit, item, f), now, y, j, V.fill_seen(n, f, parts, t, entry, dir, back, unit, item, now, y, j, np, filled_in(f, now, y, j, h)))
    case Pours{+fs, +levels, +acc}:
      V.pour_seen(fs, parts, t, levels, acc, now, y, j, np, h)

def later_act(path: +List<Nat>, +far: Nat, +parts: +List<B.Part>, +t: B.Tick, +a: Act, +h: M.Yes(Y.later(path, far, parts, before(a))), +g: M.Yes(Y.good(path, far, parts))) -> M.Yes(Y.later(path, far, parts, behind(a, parts, t))):
  match path:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +w = before(a)
      +v = behind(a, parts, t)
      +l = Y.pace(r, far)
      +p = Y.part_of(parts, j)
      +y = X.ready(parts, l, p, j)
      +sk = S.is_sink(p)
      +o = V.placed(V.Somewhere{}, y, j, v)
      M.joined(Y.open_one(parts, l, p, j, v), Y.later(r, far, parts, v),
        W.or_else(sk, V.placed(V.Somewhere{}, y, j, w), M.Yes(sk || o), M.left(Y.open_one(parts, l, p, j, w), Y.later(r, far, parts, w), h), x => W.or_left(sk, o, x),
          +x => W.or_right(sk, o, act_seen(a, parts, t, V.Sits{V.Somewhere{}}, y, j, Y.next_clear(parts, l, j, M.left(Y.good_one(parts, l, p, j), Y.good(r, far, parts), g)), x))),
        later_act(r, far, parts, t, a, M.right(Y.open_one(parts, l, p, j, w), Y.later(r, far, parts, w), h), M.right(Y.good_one(parts, l, p, j), Y.good(r, far, parts), g)))

def gated_act(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +a: Act, +h: M.Yes(X.gated(n, parts, before(a)))) -> M.Yes(X.gated(n, parts, behind(a, parts, t))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = before(a)
      +v = behind(a, parts, t)
      +g = Bool.not(X.is_gate(Y.part_of(parts, j)))
      +p = V.placed(V.Midway{}, V.Turns{}, j, v)
      M.joined(Y.gate_one(parts, j, v), X.gated(j, parts, v), W.or_else(g, V.placed(V.Midway{}, V.Turns{}, j, w), M.Yes(g || p), M.left(Y.gate_one(parts, j, w), X.gated(j, parts, w), h), x => W.or_left(g, p, x),
        +x => W.or_right(g, p, act_seen(a, parts, t, V.Sits{V.Midway{}}, V.Turns{}, j, {==}, x))), gated_act(j, parts, t, a, M.right(Y.gate_one(parts, j, w), X.gated(j, parts, w), h)))

def stage_act(s: Y.Spot, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +t: B.Tick, +a: Act, +st: Y.Stage(s, path, far, d, hope, warm, parts, before(a))) -> Y.Stage(s, path, far, d, hope, warm, parts, behind(a, parts, t)):
  match s:
    case Y.Gone{}:
      act_seen(a, parts, t, V.Fault{}, V.Turns{}, 0n, {==}, st)
    case Y.Hopes{}:
      (+la, s1) = st
      (+le, s2) = s1
      (later_act(path, far, parts, t, a, la, Y.leads_good(path, far, parts, le)), (le, s2))
    case Y.Leads{+aw, +i, +k, +more}:
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      (act_seen(a, parts, t, V.Sits{Y.line_of(aw)}, X.full(parts, Y.part_of(parts, i), i, k), i, Y.lead_clear(parts, i, k, more, far, le), pl),
        (later_act(more, far, parts, t, a, la, Y.leads_more(more, i, far, parts, le)), (le, s3)))

# ---- The inlet of the trail ----

def rate_at(f: Maybe<&2, B.Feed>) -> Rate.Rate:
  match f:
    case Some{B.Feed{entry, dir, back, item, rate}}:
      rate
    case None{}:
      Rate.Rate{0n, 0n}

# After n ticks the inlet has not given anything, and its backlog is still below one item.
def early(+n: Nat, +r: Rate.Rate, +ix: Nat, +levels: +List<Nat>) -> Bool:
  Nat.is_eq(nth0(ix, levels), Nat.mul(n, Rate.num(r))) && Nat.is_lt(Nat.mul(n, Rate.num(r)), Rate.den(r))

def Fed(+path: +List<Nat>, +far: Nat, +d: Nat, +n: Nat, +r: Rate.Rate, +ix: Nat, +warm: Bool, +parts: +List<B.Part>, +p: B.Pour) -> Type:
  Y.Somehow(path, far, d, early(1n+n, r, ix, levels_of(p)), warm, parts, B.work_of(p))

def fill_none(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +level: Nat, +count: Nat, +w: B.Work, +e: {False{} == Nat.is_le(unit, level) : Bool}) ->
    {B.Fill{level, count, w} == B.fill.go(n, parts, t, entry, dir, back, unit, item, B.Fill{level, count, w}) : B.Fill}:
  match n:
    case 0n:
      {==}
    case 1n+n:
      %e : {B.Fill{level, count, w} == B.fill.go(n, parts, t, entry, dir, back, unit, item, B.fed(B.ripe_give(_, parts, t, entry, dir, B.supply(back), item, w), level, unit, count, w)) : B.Fill}
      fill_none(n, parts, t, entry, dir, back, unit, item, level, count, w, e)

def min_left(+a: Nat, +b: Nat, +h: M.Yes(Nat.is_le(a, b))) -> {a == Nat.min(a, b) : Nat}:
  match a b:
    case 0n b:
      {==}
    case 1n+a 0n:
      H.no_yes({1n+a == 0n : Nat}, h)
    case 1n+a 1n+b:
      Equal.cong(Nat, Nat, z => 1n+z, a, Nat.min(a, b), min_left(a, b, h))

def fed_lit(got: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, g: X.Got(got, parts, last, j)) -> M.Yes(X.lit(parts, last, Y.part_of(parts, j), j, fill_work(B.fed(got, level, unit, count, w)))):
  match got:
    case None{}:
      Empty.absurd(M.Yes(X.lit(parts, last, Y.part_of(parts, j), j, w)), g)
    case Some{+v}:
      g

def free_now(+parts: +List<B.Part>, +last: S.Pace, +j: Nat, +w: B.Work, +h: M.Yes(Y.open_one(parts, last, Y.part_of(parts, j), j, w)), +b: M.Yes(Y.bare_one(Y.part_of(parts, j), Y.cell_of(w, j)))) -> M.Yes(X.free(parts, last, Y.part_of(parts, j), j, w)):
  +p = Y.part_of(parts, j)
  +sk = S.is_sink(p)
  +va = X.vacant(Y.cell_of(w, j))
  +o = V.placed(V.Somewhere{}, X.ready(parts, last, p, j), j, w)
  W.or_else(sk, o, M.Yes(sk || (o && va)), h, a => W.or_left(sk, o && va, a),
    +q => W.or_else(sk, va, M.Yes(sk || (o && va)), b, a => W.or_left(sk, o && va, a), +z => W.or_right(sk, o && va, M.joined(o, va, q, z))))

# The first block has the item.
def head_leads(+i: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +v: B.Work, +li: M.Yes(X.lit(parts, Y.pace(r, far), Y.part_of(parts, i), i, v)), +la: M.Yes(Y.later(r, far, parts, v)),
  +le: M.Yes(S.leads(i <> r, far, parts)), +di: M.Yes(S.distinct(i <> r)), +ti: M.Yes(Nat.is_le(1n+S.waits(i <> r, far, parts), d))) -> Y.Somehow(path, far, d, hope, warm, parts, v):
  +p = Y.part_of(parts, i)
  +n = X.count(parts, Y.pace(r, far), p)
  Y.or_type(W.broken(v), V.placed(V.Somewhere{}, X.full(parts, p, i, n), i, v), Y.Somehow(path, far, d, hope, warm, parts, v), li, +z => (Y.Gone{}, z),
    +z => (Y.Leads{False{}, i, n, r}, (z, (la, (le, (di, ((%Y.cost_waits(r, i, far, parts) : M.Yes(Nat.is_le(1n+_, d))
      ti), (Y.count_kept(r, n), {==}))))))))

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

def below_by(x: Bool, +a: Nat, +b: Nat, +c: Nat, +e: {Nat.is_lt(a, b) == x : Bool}, +h: M.Yes(Nat.is_lt(Nat.mul(a, c), Nat.mul(b, c)))) -> M.Yes(x):
  match x:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), A.lt_not_le(Nat.mul(a, c), Nat.mul(b, c), h, A.mul_le_mul_r(b, a, c, A.le_of_lt_false(a, b, e))))

def below(+a: Nat, +b: Nat, +c: Nat, +h: M.Yes(Nat.is_lt(Nat.mul(a, c), Nat.mul(b, c)))) -> M.Yes(Nat.is_lt(a, b)):
  below_by(Nat.is_lt(a, b), a, b, c, {==}, h)

def lt_none(a: Nat, +h: M.Yes(Nat.is_lt(a, 0n))) -> M.Yes(False{}):
  match a:
    case 0n:
      h
    case 1n+a:
      h

def lt_up(+a: Nat, +c: Nat, +h: M.Yes(Nat.is_lt(a, c))) -> M.Yes(Nat.is_le(1n+a, c)):
  %A.lt_succ_le(a, c) : M.Yes(_)
  h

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

def cancel_le(c: Nat, +a: Nat, +b: Nat, +h: M.Yes(Nat.is_le(Nat.add(c, a), Nat.add(c, b)))) -> M.Yes(Nat.is_le(a, b)):
  match c:
    case 0n:
      h
    case 1n+c:
      cancel_le(c, a, b, h)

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
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(M.Yes(False{}), h)
    case Some{B.Still{}}:
      H.no_yes(M.Yes(False{}), h)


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
    case None{}:
      H.no_yes({None{} == Some{B.Sink{}} : Maybe<&2, B.Part>}, h)
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes({Some{B.Track{z0, z1, z2, z3, z4}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, h)
    case Some{B.Oven{+z0, +z1, +z2, +z3}}:
      H.no_yes({Some{B.Oven{z0, z1, z2, z3}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, h)
    case Some{B.Hub{+z0}}:
      H.no_yes({Some{B.Hub{z0}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, h)
    case Some{B.Cross{+z0}}:
      H.no_yes({Some{B.Cross{z0}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, h)
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes({Some{B.Span{z0, z1, z2, z3, z4}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, h)
    case Some{B.Gate{+z0, +z1, +z2}}:
      H.no_yes({Some{B.Gate{z0, z1, z2}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, h)
    case Some{B.Lifter{+z0, +z1, +z2}}:
      H.no_yes({Some{B.Lifter{z0, z1, z2}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, h)
    case Some{B.Stack{+z0, +z1, +z2}}:
      H.no_yes({Some{B.Stack{z0, z1, z2}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, h)
    case Some{B.Fixed{}}:
      H.no_yes({Some{B.Fixed{}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, h)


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
    case None{}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(le))
    case Some{B.Track{+speed, +arm, +rot, None{}, +al}}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(le))
    case Some{B.Track{+speed, +arm, +rot, Some{+to}, True{}}}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(le))
    case Some{B.Oven{+z0, +z1, +z2, +z3}}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(le))
    case Some{B.Hub{+z0}}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(le))
    case Some{B.Cross{+z0}}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(le))
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(le))
    case Some{B.Gate{+z0, +z1, +z2}}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(le))
    case Some{B.Lifter{+z0, +z1, +z2}}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(le))
    case Some{B.Stack{+z0, +z1, +z2}}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(le))
    case Some{B.Fixed{}}:
      Empty.absurd(Broke(1n+far, parts, feeds, B.State{cells, order, levels, clock, warm, fault}), M.clash(le))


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

def dusks(+p: B.Pour, +path: +List<Nat>, +far: Nat, +q: Nat, +n: Nat, +r: Rate.Rate, +k: Nat, +parts: +List<B.Part>, +warm: Bool, +clock: Nat, +fault: Bool,
  +en: {Nat.add(q, 2n+n) == 40n : Nat}, +du: M.Yes(S.due_by(Nat.sub(39n, S.waits(path, far, parts)), r)),
  g: Y.Ran(path, far, 1n+q, early(1n+n, r, k, levels_of(p)), warm, n, parts, B.work_of(p))) -> Dawns(path, far, q, 1n+n, r, k, parts, state_of(B.close(p, clock, fault))):
  (+s, x) = g
  dusk(s, p, path, far, q, n, r, k, parts, warm, clock, fault, en, du, x)

def now_run(p: B.Pour, +path: +List<Nat>, +far: Nat, +q: Nat, +n: Nat, +r: Rate.Rate, +k: Nat, +parts: +List<B.Part>, +t: B.Tick, +clock: Nat, +fault: Bool,
  +en: {Nat.add(q, 2n+n) == 40n : Nat}, +sn: M.Yes(Q.steps(1n+n)), +ev: M.Yes(Q.evens(parts)), +du: M.Yes(S.due_by(Nat.sub(39n, S.waits(path, far, parts)), r)),
  +hq: M.Yes(Q.quiet(n, parts, B.work_of(p))), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.work_of(p))), g: Fed(path, far, 1n+q, n, r, k, B.warm_of(t), parts, p)) ->
    Dawns(path, far, q, 1n+n, r, k, parts, state_of(B.close(B.ran(parts, t, p), clock, fault))):
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      +fuel = Nat.mul(4n, List.length(&2, B.Part, parts))
      dusks({B.Pour{levels, coal, sand, B.run(fuel, parts, t, w)} : B.Pour}, path, far, q, n, r, k, parts, B.warm_of(t), clock, fault, en, du, Y.run_spot(fuel, w, path, far, q, early(1n+n, r, k, levels), n, parts, t, en, sn, ev, hq, ga, g))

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
