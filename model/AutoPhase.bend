import Base
import ./Arith.bend as A
import ./AutoCount.bend as Co
import ./AutoEnd.bend as Ed
import ./AutoFire.bend as Fi
import ./AutoGoes.bend as Go
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSell.bend as Sl
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./AutoTies.bend as Tz
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./PhaseEnd.bend as En
import ./Timing.bend as T

# An item comes into a phase conveyor or its end.

# ---- The cell ----

def own_stock(item: M.Item, +n: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +had: Bool) -> {En.stock(Sp.ore(item), n, tk, tu, count, had) == Sp.stock_cell(item, n, count, had, En.stock(Sp.ore(item), n, tk, tu, count, had)) : B.Cell}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def own_count(item: M.Item, +n: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +had: Bool) -> {count == Sp.count_of(En.stock(Sp.ore(item), n, tk, tu, count, had)) : Nat}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def own_had(item: M.Item, +n: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +had: Bool) -> {had == Sp.had_of(En.stock(Sp.ore(item), n, tk, tu, count, had)) : Bool}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

# With its count and its last sign read off itself.
def own_cell(+item: M.Item, +n: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +had: Bool) -> {En.stock(Sp.ore(item), n, tk, tu, count, had) == Sp.stock_cell(item, n, Sp.count_of(En.stock(Sp.ore(item), n, tk, tu, count, had)), Sp.had_of(En.stock(Sp.ore(item), n, tk, tu, count, had)), En.stock(Sp.ore(item), n, tk, tu, count, had)) : B.Cell}:
  %own_count(item, n, tk, tu, count, had) : {En.stock(Sp.ore(item), n, tk, tu, count, had) == Sp.stock_cell(item, n, _, Sp.had_of(En.stock(Sp.ore(item), n, tk, tu, count, had)), En.stock(Sp.ore(item), n, tk, tu, count, had)) : B.Cell}
  %own_had(item, n, tk, tu, count, had) : {En.stock(Sp.ore(item), n, tk, tu, count, had) == Sp.stock_cell(item, n, count, _, En.stock(Sp.ore(item), n, tk, tu, count, had)) : B.Cell}
  own_stock(item, n, tk, tu, count, had)

def stock_wakes(o: En.Ore, +n: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +had: Bool) -> {B.cell_asleep(En.stock(o, n, tk, tu, count, had)) == False{} : Bool}:
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

def as_stock(+c: B.Cell, +d: B.Cell, +e: {c == d : B.Cell}, +h: {B.cell_asleep(d) == False{} : Bool}) -> {B.cell_asleep(c) == False{} : Bool}:
  %Equal.sym(B.Cell, c, d, e) : {B.cell_asleep(_) == False{} : Bool}
  h

# ---- One more item ----

def span_of(+to: Maybe<&2, B.Way>, +pw: Bool, +open: B.Sides, +near: +List<B.Way>) -> B.Part:
  B.Span{True{}, pw, to, open, near}

def takes_one(item: M.Item, +to: Maybe<&2, B.Way>, +pw: Bool, +open: B.Sides, +near: +List<B.Way>, +n: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From, +tock: Bool, +so: M.Yes(Co.solid(item))) ->
    {B.take(Some{span_of(to, pw, open, near)}, Some{En.stock(Sp.ore(item), n, tk, tu, count, had)}, dir, f, item, tock) == B.guard(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), En.stock(Sp.ore(item), 1n+n, tk, tu, count, had)) : Maybe<&2, B.Cell>}:
  match item:
    case M.Coal{}:
      %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : {B.guard(Nat.is_lt(_, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), En.stock(En.Coal{}, 1n+n, tk, tu, count, had)) == B.guard(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), En.stock(En.Coal{}, 1n+n, tk, tu, count, had)) : Maybe<&2, B.Cell>}
      {==}
    case M.Sand{}:
      %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : {B.guard(Nat.is_lt(_, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), En.stock(En.Sand{}, 1n+n, tk, tu, count, had)) == B.guard(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), En.stock(En.Sand{}, 1n+n, tk, tu, count, had)) : Maybe<&2, B.Cell>}
      {==}
    case M.Silicon{}:
      Empty.absurd({B.take(Some{span_of(to, pw, open, near)}, Some{En.stock(Sp.ore(M.Silicon{}), n, tk, tu, count, had)}, dir, f, M.Silicon{}, tock) == B.guard(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), En.stock(Sp.ore(M.Silicon{}), 1n+n, tk, tu, count, had)) : Maybe<&2, B.Cell>}, M.clash(so))

def guard_taken(b: Bool, +c: B.Cell) -> {B.taken(B.guard(b, c)) == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# Whether its door takes the item.
law door_asks:
  for +item: M.Item
  for +to: Maybe<&2, B.Way>
  for +pw: Bool
  for +open: B.Sides
  for +near: +List<B.Way>
  for +n: Nat
  for +tk: M.Item
  for +tu: Nat
  for +count: Nat
  for +had: Bool
  for +dir: Game.Rot
  for +f: B.From
  for +so: M.Yes(Co.solid(item))
  {Mo.taker(Some{span_of(to, pw, open, near)}, Some{En.stock(Sp.ore(item), n, tk, tu, count, had)}, dir, f, item) == (Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir))) : Bool}

def door_asks(item, to, pw, open, near, n, tk, tu, count, had, dir, f, so):
  +d = {En.stock(Sp.ore(item), 1n+n, tk, tu, count, had) : B.Cell}
  +b = {Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)) : Bool}
  Equal.trans(Bool, B.taken(B.take(Some{span_of(to, pw, open, near)}, Some{En.stock(Sp.ore(item), n, tk, tu, count, had)}, dir, f, item, False{})), B.taken(B.guard(b, d)), b,
    Equal.cong(Maybe<&2, B.Cell>, Bool, z => B.taken(z), B.take(Some{span_of(to, pw, open, near)}, Some{En.stock(Sp.ore(item), n, tk, tu, count, had)}, dir, f, item, False{}), B.guard(b, d), takes_one(item, to, pw, open, near, n, tk, tu, count, had, dir, f, False{}, so)), guard_taken(b, d))

def stock_naps(item: M.Item, +n: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +had: Bool) -> {B.asleep(Some{En.stock(Sp.ore(item), n, tk, tu, count, had)}) == False{} : Bool}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def land_by(b: Bool, +got: Maybe<&2, B.Cell>, +woke: Bool, +j: Nat, +d: B.Cell, +w: B.Work, +eg: {got == B.guard(b, d) : Maybe<&2, B.Cell>}, +ew: {woke == False{} : Bool}, +y: M.Yes(b)) -> {B.stored(got, woke, Some{j}, w) == B.put(j, d, False{}, w) : B.Work}:
  %Equal.sym(Maybe<&2, B.Cell>, got, B.guard(b, d), eg) : {B.stored(_, woke, Some{j}, w) == B.put(j, d, False{}, w) : B.Work}
  %Equal.sym(Bool, woke, False{}, ew) : {B.stored(B.guard(b, d), _, Some{j}, w) == B.put(j, d, False{}, w) : B.Work}
  %Equal.sym(Bool, b, True{}, y) : {B.stored(B.guard(_, d), False{}, Some{j}, w) == B.put(j, d, False{}, w) : B.Work}
  {==}

# What a landing there leaves.
law span_lands:
  for +item: M.Item
  for +to: Maybe<&2, B.Way>
  for +pw: Bool
  for +open: B.Sides
  for +near: +List<B.Way>
  for +n: Nat
  for +tk: M.Item
  for +tu: Nat
  for +count: Nat
  for +had: Bool
  for +dir: Game.Rot
  for +f: B.From
  for +t: B.Tick
  for +w: B.Work
  for +j: Nat
  for +so: M.Yes(Co.solid(item))
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{En.stock(Sp.ore(item), n, tk, tu, count, had)} : Maybe<&2, B.Cell>}
  for +go: M.Yes(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)))
  {Mo.land(Mo.Door{Some{j}, dir, f, Some{span_of(to, pw, open, near)}}, item, t, w) == B.put(j, En.stock(Sp.ore(item), 1n+n, tk, tu, count, had), False{}, w) : B.Work}

def span_lands(item, to, pw, open, near, n, tk, tu, count, had, dir, f, t, w, j, so, gc, go):
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), j), Some{En.stock(Sp.ore(item), n, tk, tu, count, had)}, gc) :
    {Mo.arrive(Some{span_of(to, pw, open, near)}, Some{j}, _, dir, f, item, t, w) == B.put(j, En.stock(Sp.ore(item), 1n+n, tk, tu, count, had), False{}, w) : B.Work}
  land_by(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), B.take(Some{span_of(to, pw, open, near)}, Some{En.stock(Sp.ore(item), n, tk, tu, count, had)}, dir, f, item, B.tock_of(t)), B.asleep(Some{En.stock(Sp.ore(item), n, tk, tu, count, had)}), j,
    En.stock(Sp.ore(item), 1n+n, tk, tu, count, had), w, takes_one(item, to, pw, open, near, n, tk, tu, count, had, dir, f, B.tock_of(t), so), stock_naps(item, n, tk, tu, count, had), go)

# ---- The print with one more ----

def More(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +j: Nat, +y: Sp.Spot, +n: Nat, +a: Nat, +top: Nat, +w: B.Work) -> Data:
  M.Both(T.Le(1n+n, 10n), M.Both(Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, y), w), Pu.Fuel(a, top, w)))

def and_left(a: Bool, b: Bool, h: M.Yes(a && b)) -> M.Yes(a):
  M.left(a, b, h)

def plain_as(+p: B.Part, +to: Maybe<&2, B.Way>, +pw: Bool, +open: B.Sides, +near: +List<B.Way>, +ep: {p == span_of(to, pw, open, near) : B.Part}) -> M.Yes(Mo.plain(Some{p})):
  %Equal.sym(B.Part, p, span_of(to, pw, open, near), ep) : M.Yes(Mo.plain(Some{_}))
  {==}

def fresh_as(+x: Bool, +y: Bool, +c: B.Cell, +e: {B.cell_asleep(c) == False{} : Bool}, +fr: {y == x : Bool}) -> {y == (x || B.cell_asleep(c)) : Bool}:
  Equal.trans(Bool, y, x, x || B.cell_asleep(c), fr, Fi.fresh_same(x, c, e))

law more_put:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +x: Sp.Spot
  for +y: Sp.Spot
  for +item: M.Item
  for +to: Maybe<&2, B.Way>
  for +pw: Bool
  for +open: B.Sides
  for +near: +List<B.Way>
  for +n: Nat
  for +tk: M.Item
  for +tu: Nat
  for +count: Nat
  for +had: Bool
  for +dir: Game.Rot
  for +f: B.From
  for +t: B.Tick
  for +a: Nat
  for +top: Nat
  for +so: M.Yes(Co.solid(item))
  for +ep: {p == span_of(to, pw, open, near) : B.Part}
  for +ec: {c == En.stock(Sp.ore(item), n, tk, tu, count, had) : B.Cell}
  for +get: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}
  for +g0: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>}
  for +same: {Pl.kind(x) == Pl.kind(y) : Sp.Spot}
  for +lx: M.Yes(Sp.live(x))
  for +ly: M.Yes(Sp.live(y))
  for +fr: {Sp.fresh_of(y) == Sp.fresh_of(x) : Bool}
  for fit: T.Le(1n+n, 10n) -> Sp.Fit(S.h_r(e), p, y, En.stock(Sp.ore(item), 1n+n, tk, tu, count, had), c0)
  for +q: Sp.Queue(j, x, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))
  for +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))
  for +all: Pu.Stand(e, v, xs, w)
  for +fu: Pu.Fuel(a, top, w)
  More(e, v, xs, j, y, n, a, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w))

def more_go(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +x: Sp.Spot, +y: Sp.Spot, +item: M.Item, +to: Maybe<&2, B.Way>, +pw: Bool, +open: B.Sides, +near: +List<B.Way>, +n: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From, +t: B.Tick, +a: Nat, +top: Nat,
  +so: M.Yes(Co.solid(item)), +ep: {p == span_of(to, pw, open, near) : B.Part}, +ec: {c == En.stock(Sp.ore(item), n, tk, tu, count, had) : B.Cell}, +get: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +g0: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>},
  +same: {Pl.kind(x) == Pl.kind(y) : Sp.Spot}, +lx: M.Yes(Sp.live(x)), +ly: M.Yes(Sp.live(y)), +fr: {Sp.fresh_of(y) == Sp.fresh_of(x) : Bool}, +le: T.Le(1n+n, 10n), +fit: Sp.Fit(S.h_r(e), p, y, En.stock(Sp.ore(item), 1n+n, tk, tu, count, had), c0),
  +q: Sp.Queue(j, x, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w)), +ok: M.Yes(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir))), +all: Pu.Stand(e, v, xs, w), +fu: Pu.Fuel(a, top, w)) -> More(e, v, xs, j, y, n, a, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)):
  +d = {En.stock(Sp.ore(item), 1n+n, tk, tu, count, had) : B.Cell}
  +aw = {as_stock(c, En.stock(Sp.ore(item), n, tk, tu, count, had), ec, stock_wakes(Sp.ore(item), n, tk, tu, count, had)) : {B.cell_asleep(c) == False{} : Bool}}
  +ad = {stock_wakes(Sp.ore(item), 1n+n, tk, tu, count, had) : {B.cell_asleep(d) == False{} : Bool}}
  %Equal.sym(B.Part, p, span_of(to, pw, open, near), ep) : More(e, v, xs, j, y, n, a, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{_}}, item, t, w))
  %Equal.sym(B.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{span_of(to, pw, open, near)}}, item, t, w), B.put(j, d, False{}, w), span_lands(item, to, pw, open, near, n, tk, tu, count, had, dir, f, t, w, j, so,
      Equal.trans(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), j), Some{c}, Some{En.stock(Sp.ore(item), n, tk, tu, count, had)}, gc, Equal.cong(B.Cell, Maybe<&2, B.Cell>, z => Some{z}, c, En.stock(Sp.ore(item), n, tk, tu, count, had), ec)), ok)) : More(e, v, xs, j, y, n, a, top, _)
  (le, ((%aw : Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, y), B.put(j, d, _, w))
      Se.stand_put(e, v, xs, w, j, p, c, c0, x, y, d, get, gp, g0, plain_as(p, to, pw, open, near, ep), same, lx, ly, ad, fresh_as(Sp.fresh_of(x), Sp.fresh_of(y), c, aw, fr), fit, q, all)),
    Go.fuel_awake(a, top, w, j, c, d, gc, aw, ad, fu)))

def more_put(e, v, xs, w, j, p, c, c0, x, y, item, to, pw, open, near, n, tk, tu, count, had, dir, f, t, a, top, so, ep, ec, get, gp, gc, g0, same, lx, ly, fr, fit, q, go, all, fu):
  +ok = {(%door_asks(item, to, pw, open, near, n, tk, tu, count, had, dir, f, so) : M.Yes(_)
    %ec : M.Yes(Mo.taker(Some{span_of(to, pw, open, near)}, Some{_}, dir, f, item))
    %ep : M.Yes(Mo.taker(Some{_}, Some{c}, dir, f, item))
    go) : M.Yes(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)))}
  +le = {A.succ_le_of_lt(n, 10n, M.left(Nat.is_lt(n, 10n), B.link_of(f) || B.not_ahead(to, dir), ok)) : T.Le(1n+n, 10n)}
  more_go(e, v, xs, w, j, p, c, c0, x, y, item, to, pw, open, near, n, tk, tu, count, had, dir, f, t, a, top, so, ep, ec, get, gp, gc, g0, same, lx, ly, fr, le, fit(le), q, ok, all, fu)

# What fits, one thing at a time.
def tail_low(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +k: Nat, +h: Nat, +from: Nat, f: Sp.Fit(r, p, Sp.Tail{fresh, item, n, k, h, from}, c, c0)) -> M.Both(M.No(Sp.is_melt(c0)), Sp.Under(Sp.r_cap(r), item, h)):
  (a, b) = f
  a

def tail_part(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +k: Nat, +h: Nat, +from: Nat, f: Sp.Fit(r, p, Sp.Tail{fresh, item, n, k, h, from}, c, c0)) -> {p == Sp.exit_part(p) : B.Part}:
  (a, b) = f
  (x, y) = b
  (u, v) = x
  u

def tail_cell(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +k: Nat, +h: Nat, +from: Nat, f: Sp.Fit(r, p, Sp.Tail{fresh, item, n, k, h, from}, c, c0)) -> {c == Sp.stock_cell(item, n, Sp.count_of(c), Sp.had_of(c), c) : B.Cell}:
  (a, b) = f
  (x, y) = b
  (u, v) = x
  v

def tail_ten(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +k: Nat, +h: Nat, +from: Nat, f: Sp.Fit(r, p, Sp.Tail{fresh, item, n, k, h, from}, c, c0)) -> T.Le(n, 10n):
  (a, b) = f
  (x, y) = b
  (u, v) = y
  u

def tail_deep(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +k: Nat, +h: Nat, +from: Nat, f: Sp.Fit(r, p, Sp.Tail{fresh, item, n, k, h, from}, c, c0)) -> T.Le(Nat.add(h, Nat.mul(k, Sp.r_owed(r))), Nat.mul(5n, Nat.mul(Sp.r_m(r), Sp.worth(item)))):
  (a, b) = f
  (x, y) = b
  (u, v) = y
  v

def link_low(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, f: Sp.Fit(r, p, Sp.Link{fresh, item, n, odd, had, far}, c, c0)) -> M.No(Sp.is_melt(c0)):
  (a, b) = f
  a

def link_part(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, f: Sp.Fit(r, p, Sp.Link{fresh, item, n, odd, had, far}, c, c0)) -> {p == Sp.span_part(far, p) : B.Part}:
  (a, b) = f
  (x, y) = b
  (u, v) = x
  u

def link_cell(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, f: Sp.Fit(r, p, Sp.Link{fresh, item, n, odd, had, far}, c, c0)) -> {c == Sp.stock_cell(item, n, M.ones(odd), had, c) : B.Cell}:
  (a, b) = f
  (x, y) = b
  (u, v) = x
  v

def link_ten(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, f: Sp.Fit(r, p, Sp.Link{fresh, item, n, odd, had, far}, c, c0)) -> T.Le(n, 10n):
  (a, b) = f
  (x, y) = b
  (u, v) = y
  u

def link_kept(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, f: Sp.Fit(r, p, Sp.Link{fresh, item, n, odd, had, far}, c, c0)) -> Sp.Kept(fresh, had, c0):
  (a, b) = f
  (x, y) = b
  (u, v) = y
  v

# Into the end.
law tail_more:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +fresh: Bool
  for +item: M.Item
  for +n: Nat
  for +r: Nat
  for +h: Nat
  for +from: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +t: B.Tick
  for +a: Nat
  for +top: Nat
  for +so: M.Yes(Co.solid(item))
  for +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Tail{fresh, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}
  for +g0: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>}
  for +fit: Sp.Fit(S.h_r(e), p, Sp.Tail{fresh, item, n, r, h, from}, c, c0)
  for +q: Sp.Queue(j, Sp.Tail{fresh, item, n, r, h, from}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))
  for +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))
  for +all: Pu.Stand(e, v, xs, w)
  for +fu: Pu.Fuel(a, top, w)
  More(e, v, xs, j, Sp.Tail{fresh, item, 1n+n, r, h, from}, n, a, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w))

def tail_more(e, v, xs, w, j, p, c, c0, fresh, item, n, r, h, from, dir, f, t, a, top, so, get, gp, gc, g0, fit, q, go, all, fu):
  +low = {tail_low(S.h_r(e), p, c, c0, fresh, item, n, r, h, from, fit) : M.Both(M.No(Sp.is_melt(c0)), Sp.Under(Sp.r_cap(S.h_r(e)), item, h))}
  +ep = {tail_part(S.h_r(e), p, c, c0, fresh, item, n, r, h, from, fit) : {p == Sp.exit_part(p) : B.Part}}
  +ec = {tail_cell(S.h_r(e), p, c, c0, fresh, item, n, r, h, from, fit) : {c == Sp.stock_cell(item, n, Sp.count_of(c), Sp.had_of(c), c) : B.Cell}}
  more_put(e, v, xs, w, j, p, c, c0, Sp.Tail{fresh, item, n, r, h, from}, Sp.Tail{fresh, item, 1n+n, r, h, from}, item, None{}, Sp.power_of(p), En.open3(), Sp.near_of(p), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), Sp.had_of(c), dir, f, t, a, top,
    so, ep, ec, get, gp, gc, g0, {==}, {==}, {==}, {==}, le => (low, ((ep, own_cell(item, 1n+n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), Sp.had_of(c))), (le, tail_deep(S.h_r(e), p, c, c0, fresh, item, n, r, h, from, fit)))), q, go, all, fu)

# Into the conveyor.
law link_more:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +fresh: Bool
  for +item: M.Item
  for +n: Nat
  for +odd: Bool
  for +had: Bool
  for +far: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +t: B.Tick
  for +a: Nat
  for +top: Nat
  for +so: M.Yes(Co.solid(item))
  for +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{fresh, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}
  for +g0: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>}
  for +fit: Sp.Fit(S.h_r(e), p, Sp.Link{fresh, item, n, odd, had, far}, c, c0)
  for +q: Sp.Queue(j, Sp.Link{fresh, item, n, odd, had, far}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))
  for +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))
  for +all: Pu.Stand(e, v, xs, w)
  for +fu: Pu.Fuel(a, top, w)
  More(e, v, xs, j, Sp.Link{fresh, item, 1n+n, odd, had, far}, n, a, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w))

def link_more(e, v, xs, w, j, p, c, c0, fresh, item, n, odd, had, far, dir, f, t, a, top, so, get, gp, gc, g0, fit, q, go, all, fu):
  +low = {link_low(S.h_r(e), p, c, c0, fresh, item, n, odd, had, far, fit) : M.No(Sp.is_melt(c0))}
  +ep = {link_part(S.h_r(e), p, c, c0, fresh, item, n, odd, had, far, fit) : {p == Sp.span_part(far, p) : B.Part}}
  +ec = {link_cell(S.h_r(e), p, c, c0, fresh, item, n, odd, had, far, fit) : {c == Sp.stock_cell(item, n, M.ones(odd), had, c) : B.Cell}}
  more_put(e, v, xs, w, j, p, c, c0, Sp.Link{fresh, item, n, odd, had, far}, Sp.Link{fresh, item, 1n+n, odd, had, far}, item, Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), n, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, dir, f, t, a, top,
    so, ep, ec, get, gp, gc, g0, {==}, {==}, {==}, {==}, le => (low, ((ep, own_stock(item, 1n+n, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had)), (le, link_kept(S.h_r(e), p, c, c0, fresh, item, n, odd, had, far, fit)))), q, go, all, fu)

# ---- The outlets don't see them ----

def is_phase(x: Sp.Spot) -> Bool:
  match x:
    case Sp.Link{fresh, item, n, odd, had, far}:
      True{}
    case Sp.Tail{fresh, item, n, r, h, from}:
      True{}
    case o:
      False{}

def mute(k: Ta.Sel, x: Sp.Spot, +o: M.Yes(Ta.for_outlets(k)), +p: M.Yes(is_phase(x))) -> {Ta.val(k, x) == 0n : Nat}:
  match k x:
    case Ta.InLine{i, m} +x:
      Empty.absurd({Ta.val(Ta.InLine{i, m}, x) == 0n : Nat}, M.clash(o))
    case Ta.Yet{} +x:
      Empty.absurd({Ta.val(Ta.Yet{}, x) == 0n : Nat}, M.clash(o))
    case Ta.Did{} +x:
      Empty.absurd({Ta.val(Ta.Did{}, x) == 0n : Nat}, M.clash(o))
    case Ta.Worth{} +x:
      Empty.absurd({Ta.val(Ta.Worth{}, x) == 0n : Nat}, M.clash(o))
    case Ta.Pot{+b} Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      Empty.absurd({Ta.val(Ta.Pot{b}, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}) == 0n : Nat}, M.clash(p))
    case Ta.Pot{+b} Sp.Head{+fresh, +it, +quick, +due, +h}:
      Empty.absurd({Ta.val(Ta.Pot{b}, Sp.Head{fresh, it, quick, due, h}) == 0n : Nat}, M.clash(p))
    case Ta.Pot{+b} Sp.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd({Ta.val(Ta.Pot{b}, Sp.Drain{fresh, quick, side, due, s}) == 0n : Nat}, M.clash(p))
    case Ta.Pot{+b} Sp.Idle{+fresh}:
      Empty.absurd({Ta.val(Ta.Pot{b}, Sp.Idle{fresh}) == 0n : Nat}, M.clash(p))
    case Ta.Pot{b} Sp.Link{fresh, it, n, odd, had, far}:
      {==}
    case Ta.Pot{b} Sp.Tail{fresh, it, n, r, h, from}:
      {==}
    case Ta.Pot{+b} Sp.Rest{}:
      Empty.absurd({Ta.val(Ta.Pot{b}, Sp.Rest{}) == 0n : Nat}, M.clash(p))
    case Ta.Adds{+b} Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      Empty.absurd({Ta.val(Ta.Adds{b}, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}) == 0n : Nat}, M.clash(p))
    case Ta.Adds{+b} Sp.Head{+fresh, +it, +quick, +due, +h}:
      Empty.absurd({Ta.val(Ta.Adds{b}, Sp.Head{fresh, it, quick, due, h}) == 0n : Nat}, M.clash(p))
    case Ta.Adds{+b} Sp.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd({Ta.val(Ta.Adds{b}, Sp.Drain{fresh, quick, side, due, s}) == 0n : Nat}, M.clash(p))
    case Ta.Adds{+b} Sp.Idle{+fresh}:
      Empty.absurd({Ta.val(Ta.Adds{b}, Sp.Idle{fresh}) == 0n : Nat}, M.clash(p))
    case Ta.Adds{b} Sp.Link{fresh, it, n, odd, had, far}:
      {==}
    case Ta.Adds{b} Sp.Tail{fresh, it, n, r, h, from}:
      {==}
    case Ta.Adds{+b} Sp.Rest{}:
      Empty.absurd({Ta.val(Ta.Adds{b}, Sp.Rest{}) == 0n : Nat}, M.clash(p))
    case Ta.Own{+b} Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      Empty.absurd({Ta.val(Ta.Own{b}, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}) == 0n : Nat}, M.clash(p))
    case Ta.Own{+b} Sp.Head{+fresh, +it, +quick, +due, +h}:
      Empty.absurd({Ta.val(Ta.Own{b}, Sp.Head{fresh, it, quick, due, h}) == 0n : Nat}, M.clash(p))
    case Ta.Own{+b} Sp.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd({Ta.val(Ta.Own{b}, Sp.Drain{fresh, quick, side, due, s}) == 0n : Nat}, M.clash(p))
    case Ta.Own{+b} Sp.Idle{+fresh}:
      Empty.absurd({Ta.val(Ta.Own{b}, Sp.Idle{fresh}) == 0n : Nat}, M.clash(p))
    case Ta.Own{b} Sp.Link{fresh, it, n, odd, had, far}:
      {==}
    case Ta.Own{b} Sp.Tail{fresh, it, n, r, h, from}:
      {==}
    case Ta.Own{+b} Sp.Rest{}:
      Empty.absurd({Ta.val(Ta.Own{b}, Sp.Rest{}) == 0n : Nat}, M.clash(p))
    case Ta.Waits{+b} Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      Empty.absurd({Ta.val(Ta.Waits{b}, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}) == 0n : Nat}, M.clash(p))
    case Ta.Waits{+b} Sp.Head{+fresh, +it, +quick, +due, +h}:
      Empty.absurd({Ta.val(Ta.Waits{b}, Sp.Head{fresh, it, quick, due, h}) == 0n : Nat}, M.clash(p))
    case Ta.Waits{+b} Sp.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd({Ta.val(Ta.Waits{b}, Sp.Drain{fresh, quick, side, due, s}) == 0n : Nat}, M.clash(p))
    case Ta.Waits{+b} Sp.Idle{+fresh}:
      Empty.absurd({Ta.val(Ta.Waits{b}, Sp.Idle{fresh}) == 0n : Nat}, M.clash(p))
    case Ta.Waits{b} Sp.Link{fresh, it, n, odd, had, far}:
      {==}
    case Ta.Waits{b} Sp.Tail{fresh, it, n, r, h, from}:
      {==}
    case Ta.Waits{+b} Sp.Rest{}:
      Empty.absurd({Ta.val(Ta.Waits{b}, Sp.Rest{}) == 0n : Nat}, M.clash(p))

def shut_s(x: Sp.Spot, +p: M.Yes(is_phase(x))) -> {Ta.s_of(Some{x}) == 0n : Nat}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      Empty.absurd({Ta.s_of(Some{Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}}) == 0n : Nat}, M.clash(p))
    case Sp.Head{+fresh, +it, +quick, +due, +h}:
      Empty.absurd({Ta.s_of(Some{Sp.Head{fresh, it, quick, due, h}}) == 0n : Nat}, M.clash(p))
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd({Ta.s_of(Some{Sp.Drain{fresh, quick, side, due, s}}) == 0n : Nat}, M.clash(p))
    case Sp.Idle{+fresh}:
      Empty.absurd({Ta.s_of(Some{Sp.Idle{fresh}}) == 0n : Nat}, M.clash(p))
    case Sp.Link{fresh, it, n, odd, had, far}:
      {==}
    case Sp.Tail{fresh, it, n, r, h, from}:
      {==}
    case Sp.Rest{}:
      Empty.absurd({Ta.s_of(Some{Sp.Rest{}}) == 0n : Nat}, M.clash(p))

def mute_two(+k: Ta.Sel, +x: Sp.Spot, +y: Sp.Spot, +o: M.Yes(Ta.for_outlets(k)), +px: M.Yes(is_phase(x)), +py: M.Yes(is_phase(y))) -> {Ta.val(k, x) == Ta.val(k, y) : Nat}:
  Equal.trans(Nat, Ta.val(k, x), 0n, Ta.val(k, y), mute(k, x, o, px), Equal.sym(Nat, Ta.val(k, y), 0n, mute(k, y, o, py)))

def owes_phase(bs: +List<Nat>, +xs: +List<Sp.Spot>, +own: Nat, +extra: Nat, +j: Nat, +x: Sp.Spot, +y: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +px: M.Yes(is_phase(x)), +py: M.Yes(is_phase(y)), h: Ta.Owes(bs, xs, own, extra)) -> Ta.Owes(bs, List.set(&2, Sp.Spot, xs, j, y), own, extra):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (a, c) = h
      (Ta.outlet_as(xs, List.set(&2, Sp.Spot, xs, j, y), b, Ta.when(Nat.is_eq(own, b), extra),
          Ta.sum_same(xs, j, Ta.Pot{b}, x, y, e, mute_two(Ta.Pot{b}, x, y, {==}, px, py)), Ta.sum_same(xs, j, Ta.Adds{b}, x, y, e, mute_two(Ta.Adds{b}, x, y, {==}, px, py)), Ta.sum_same(xs, j, Ta.Waits{b}, x, y, e, mute_two(Ta.Waits{b}, x, y, {==}, px, py)),
          Ta.open_same(Nat.is_eq(j, b), xs, j, b, x, y, e, Equal.trans(Nat, Ta.s_of(Some{x}), 0n, Ta.s_of(Some{y}), shut_s(x, px), Equal.sym(Nat, Ta.s_of(Some{y}), 0n, shut_s(y, py))), {==}), a),
        owes_phase(r, xs, own, extra, j, x, y, e, px, py, c))

# One of them changes, and they stay in step.
def outlets_phase(+bs: +List<Nat>, +xs: +List<Sp.Spot>, +own: Nat, +extra: Nat, +j: Nat, +x: Sp.Spot, +y: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +px: M.Yes(is_phase(x)), +py: M.Yes(is_phase(y)),
  +t: Tz.Turns(xs, x, y), +tie: Sp.Tie(List.set(&2, Sp.Spot, xs, j, y), j, y), h: Ta.Outlets(bs, xs, own, extra)) -> Ta.Outlets(bs, List.set(&2, Sp.Spot, xs, j, y), own, extra):
  (a, c) = h
  (owes_phase(bs, xs, own, extra, j, x, y, e, px, py, a), Tz.ties_turn(xs, j, x, y, e, t, tie, c))

# ---- Two spots of a list ----

def set_swap(xs: +List<Sp.Spot>, i: Nat, j: Nat, +a: Sp.Spot, +b: Sp.Spot, +ne: M.No(Nat.is_eq(i, j))) -> {List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, i, a), j, b) == List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, b), i, a) : +List<Sp.Spot>}:
  match xs i j:
    case Nil{} i j:
      {==}
    case Con{+x, +r} 0n 0n:
      Empty.absurd({List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, x <> r, 0n, a), 0n, b) == List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, x <> r, 0n, b), 0n, a) : +List<Sp.Spot>}, A.true_false(ne))
    case Con{+x, +r} 0n 1n+j:
      {==}
    case Con{+x, +r} 1n+i 0n:
      {==}
    case Con{+x, +r} 1n++i 1n++j:
      Equal.cong(+List<Sp.Spot>, +List<Sp.Spot>, z => x <> z, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, r, i, a), j, b), List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, r, j, b), i, a), set_swap(r, i, j, a, b, ne))

# What one has less the other has more.
def two_num(+s0: Nat, +s1: Nat, +s2: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {Nat.add(s1, a) == Nat.add(s0, b) : Nat}, +f: {Nat.add(s2, c) == Nat.add(s1, d) : Nat}, +v: {Nat.add(a, c) == Nat.add(b, d) : Nat}) -> {s2 == s0 : Nat}:
  +env = {[s0, s1, s2, a, b, c, d] : +List<Nat>}
  A.le_antisym(s2, s0,
    T.lin(T.Claim{T.V{2n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{4n}}}, T.Claim{T.Plus{T.V{2n}, T.V{5n}}, T.Plus{T.V{1n}, T.V{6n}}}, T.Claim{T.Plus{T.V{4n}, T.V{6n}}, T.Plus{T.V{3n}, T.V{5n}}}], env,
      (A.le_of_eq(Nat.add(s1, a), Nat.add(s0, b), e), (A.le_of_eq(Nat.add(s2, c), Nat.add(s1, d), f), (A.le_of_eq(Nat.add(b, d), Nat.add(a, c), Equal.sym(Nat, Nat.add(a, c), Nat.add(b, d), v)), Unit{}))), {==}),
    T.lin(T.Claim{T.V{0n}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.Plus{T.V{3n}, T.V{5n}}, T.Plus{T.V{4n}, T.V{6n}}}], env,
      (A.le_of_eq(Nat.add(s0, b), Nat.add(s1, a), Equal.sym(Nat, Nat.add(s1, a), Nat.add(s0, b), e)), (A.le_of_eq(Nat.add(s1, d), Nat.add(s2, c), Equal.sym(Nat, Nat.add(s2, c), Nat.add(s1, d), f)), (A.le_of_eq(Nat.add(a, c), Nat.add(b, d), v), Unit{}))), {==}))

def sum_two(+xs: +List<Sp.Spot>, +i: Nat, +j: Nat, +k: Ta.Sel, +x: Sp.Spot, +y: Sp.Spot, +u: Sp.Spot, +v: Sp.Spot, +ex: {List.get(&2, Sp.Spot, xs, i) == Some{x} : Maybe<&2, Sp.Spot>}, +eu: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, i, y), j) == Some{u} : Maybe<&2, Sp.Spot>},
  +w: {Nat.add(Ta.val(k, x), Ta.val(k, u)) == Nat.add(Ta.val(k, y), Ta.val(k, v)) : Nat}) -> {Ta.sum(List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, i, y), j, v), k) == Ta.sum(xs, k) : Nat}:
  two_num(Ta.sum(xs, k), Ta.sum(List.set(&2, Sp.Spot, xs, i, y), k), Ta.sum(List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, i, y), j, v), k), Ta.val(k, x), Ta.val(k, y), Ta.val(k, u), Ta.val(k, v), Ta.sum_set(xs, i, k, x, y, ex), Ta.sum_set(List.set(&2, Sp.Spot, xs, i, y), j, k, u, v, eu), w)

# ---- The end of its own turn ----

def Closed(+e: S.Hall, +xs: +List<Sp.Spot>, +i: Nat, +y: Sp.Spot, +n: Nat, +top: Nat, +w: B.Work, +out: B.Work) -> Data:
  M.Both(Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, i, y), out), M.Both(Pu.Fuel(n, 1n+top, out), {Sl.sold_of(out) == Sl.sold_of(w) : Nat}))

def fuel_awake_end(+b: Bool, +n: Nat, +top: Nat, +w: B.Work, +e: {b == False{} : Bool}, +h: Pu.Fuel(Nat.add(Nat.mul(2n, M.ones(b)), n), 1n+top, w)) -> Pu.Fuel(n, 1n+top, w):
  %e : Pu.Fuel(Nat.add(Nat.mul(2n, M.ones(_)), n), 1n+top, w)
  h

law stock_close:
  for +e: S.Hall
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +i: Nat
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +x: Sp.Spot
  for +y: Sp.Spot
  for +item: M.Item
  for +k: Nat
  for +tk: M.Item
  for +tu: Nat
  for +count: Nat
  for +had: Bool
  for +n: Nat
  for +top: Nat
  for +get: {List.get(&2, Sp.Spot, xs, i) == Some{x} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}
  for +g0: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}
  for +pl: M.Yes(Mo.plain(Some{p}))
  for +same: {Pl.kind(x) == Pl.kind(y) : Sp.Spot}
  for +lx: M.Yes(Sp.live(x))
  for +ly: M.Yes(Sp.live(y))
  for +fy: {Sp.fresh_of(y) == False{} : Bool}
  for +ac: {B.cell_asleep(c) == False{} : Bool}
  for +fit: Sp.Fit(S.h_r(e), p, y, En.stock(Sp.ore(item), k, tk, tu, count, had), c0)
  for +q: Sp.Queue(i, x, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))
  for +all: Pu.Stand(e, Some{i}, xs, w)
  for +fu: Pu.Fuel(n, top, w)
  Closed(e, xs, i, y, n, top, w, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, count, had), w}))

def stock_close(e, xs, w, i, p, c, c0, x, y, item, k, tk, tu, count, had, n, top, get, gp, gc, g0, pl, same, lx, ly, fy, ac, fit, q, all, fu):
  +d = {En.stock(Sp.ore(item), k, tk, tu, count, had) : B.Cell}
  (Ed.stand_end(e, xs, w, i, p, c, c0, x, y, d, get, gp, g0, pl, same, lx, ly, fy, fit, q, all),
    (fuel_awake_end(B.cell_asleep(d), n, top, B.settle(i, B.Moved{d, w}), stock_wakes(Sp.ore(item), k, tk, tu, count, had), Ed.fuel_end(n, top, w, i, c, d, gc, ac, fu)), Sl.sold_settle(B.cell_asleep(d), d, i, w)))

def closed_stand(+e: S.Hall, +xs: +List<Sp.Spot>, +i: Nat, +y: Sp.Spot, +n: Nat, +top: Nat, +w: B.Work, +out: B.Work, h: Closed(e, xs, i, y, n, top, w, out)) -> Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, i, y), out):
  (a, b) = h
  a

def closed_fuel(+e: S.Hall, +xs: +List<Sp.Spot>, +i: Nat, +y: Sp.Spot, +n: Nat, +top: Nat, +w: B.Work, +out: B.Work, h: Closed(e, xs, i, y, n, top, w, out)) -> Pu.Fuel(n, 1n+top, out):
  (a, b) = h
  (c, d) = b
  c

def closed_sold(+e: S.Hall, +xs: +List<Sp.Spot>, +i: Nat, +y: Sp.Spot, +n: Nat, +top: Nat, +w: B.Work, +out: B.Work, h: Closed(e, xs, i, y, n, top, w, out)) -> {Sl.sold_of(out) == Sl.sold_of(w) : Nat}:
  (a, b) = h
  (c, d) = b
  d

def more_stand(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +j: Nat, +y: Sp.Spot, +n: Nat, +a: Nat, +top: Nat, +w: B.Work, h: More(e, v, xs, j, y, n, a, top, w)) -> Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, y), w):
  (x, r) = h
  (s, f) = r
  s

def more_fuel(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +j: Nat, +y: Sp.Spot, +n: Nat, +a: Nat, +top: Nat, +w: B.Work, h: More(e, v, xs, j, y, n, a, top, w)) -> Pu.Fuel(a, top, w):
  (x, r) = h
  (s, f) = r
  f
