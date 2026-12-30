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
