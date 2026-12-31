import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoInv.bend as In
import ./GenAutoEnd.bend as Ed
import ./GenAutoFire.bend as Fi
import ./GenAutoGoes.bend as Go
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenPhaseDoor.bend as Dn
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenAutoSell.bend as Sl
import ./GenAutoTally.bend as Ta
import ./GenAutoTies.bend as Tz
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./GenPhaseEnd.bend as En
import ./Timing.bend as T

# An item comes into a phase conveyor or its end.

# The laws about one block alone are in GenPhaseDoor.

def as_stock(+c: G.Cell, +d: G.Cell, +e: {c == d : G.Cell}, +h: {G.cell_asleep(d) == False{} : Bool}) -> {G.cell_asleep(c) == False{} : Bool}:
  %Equal.sym(G.Cell, c, d, e) : {G.cell_asleep(_) == False{} : Bool}
  h

# ---- The print with one more ----

def More(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +j: Nat, +y: C.Spot, +n: Nat, +a: Nat, +top: Nat, +w: G.Work) -> Data:
  M.Both(T.Le(1n+n, 10n), M.Both(Pu.Stand(e, v, List.set(&2, C.Spot, xs, j, y), w), Pu.Fuel(a, top, w)))

def and_left(a: Bool, b: Bool, h: M.Yes(a && b)) -> M.Yes(a):
  M.left(a, b, h)

def plain_as(+p: G.Part, +to: Maybe<&2, B.Way>, +pw: Bool, +open: B.Sides, +near: +List<B.Way>, +ep: {p == Dn.span_of(to, pw, open, near) : G.Part}) -> M.Yes(Mo.plain(Some{p})):
  %Equal.sym(G.Part, p, Dn.span_of(to, pw, open, near), ep) : M.Yes(Mo.plain(Some{_}))
  {==}

def fresh_as(+x: Bool, +y: Bool, +c: G.Cell, +e: {G.cell_asleep(c) == False{} : Bool}, +fr: {y == x : Bool}) -> {y == (x || G.cell_asleep(c)) : Bool}:
  Equal.trans(Bool, y, x, x || G.cell_asleep(c), fr, Fi.fresh_same(x, c, e))

law more_put:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +j: Nat
  for +p: G.Part
  for +c: G.Cell
  for +c0: G.Cell
  for +x: C.Spot
  for +y: C.Spot
  for +item: Nat
  for +to: Maybe<&2, B.Way>
  for +pw: Bool
  for +open: B.Sides
  for +near: +List<B.Way>
  for +n: Nat
  for +tk: Nat
  for +tu: Nat
  for +count: Nat
  for +had: Bool
  for +dir: Game.Rot
  for +f: B.From
  for +t: B.Tick
  for +a: Nat
  for +top: Nat
  for +ep: {p == Dn.span_of(to, pw, open, near) : G.Part}
  for +ec: {c == En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, had) : G.Cell}
  for +get: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}
  for +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}
  for +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}
  for +g0: {List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>}
  for +same: {In.kind(x) == In.kind(y) : C.Spot}
  for +lx: M.Yes(Sp.live(x))
  for +ly: M.Yes(Sp.live(y))
  for +fr: {Sp.fresh_of(y) == Sp.fresh_of(x) : Bool}
  for fit: T.Le(1n+n, 10n) -> Sp.Fit(S.h_r(e), p, y, En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), 1n+n, tk, tu, count, had), c0)
  for +q: Sp.Queue(j, x, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))
  for +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))
  for +all: Pu.Stand(e, v, xs, w)
  for +fu: Pu.Fuel(a, top, w)
  More(e, v, xs, j, y, n, a, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w))

def more_go(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +j: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +x: C.Spot, +y: C.Spot, +item: Nat, +to: Maybe<&2, B.Way>, +pw: Bool, +open: B.Sides, +near: +List<B.Way>, +n: Nat, +tk: Nat, +tu: Nat, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From, +t: B.Tick, +a: Nat, +top: Nat,
  +ep: {p == Dn.span_of(to, pw, open, near) : G.Part}, +ec: {c == En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, had) : G.Cell}, +get: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +g0: {List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>},
  +same: {In.kind(x) == In.kind(y) : C.Spot}, +lx: M.Yes(Sp.live(x)), +ly: M.Yes(Sp.live(y)), +fr: {Sp.fresh_of(y) == Sp.fresh_of(x) : Bool}, +le: T.Le(1n+n, 10n), +fit: Sp.Fit(S.h_r(e), p, y, En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), 1n+n, tk, tu, count, had), c0),
  +q: Sp.Queue(j, x, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w)), +ok: M.Yes(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir))), +all: Pu.Stand(e, v, xs, w), +fu: Pu.Fuel(a, top, w)) -> More(e, v, xs, j, y, n, a, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)):
  +d = {En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), 1n+n, tk, tu, count, had) : G.Cell}
  +aw = {as_stock(c, En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, had), ec, Dn.stock_wakes(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, had)) : {G.cell_asleep(c) == False{} : Bool}}
  +ad = {Dn.stock_wakes(Sp.ore(Sp.r_mk(S.h_r(e)), item), 1n+n, tk, tu, count, had) : {G.cell_asleep(d) == False{} : Bool}}
  %Equal.sym(G.Part, p, Dn.span_of(to, pw, open, near), ep) : More(e, v, xs, j, y, n, a, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{_}}, item, t, w))
  %Equal.sym(G.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{Dn.span_of(to, pw, open, near)}}, item, t, w), G.put(j, d, False{}, w), Dn.span_lands(Sp.ore(Sp.r_mk(S.h_r(e)), item), to, pw, open, near, n, tk, tu, count, had, dir, f, t, w, j, 
      Equal.trans(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells_of(w), j), Some{c}, Some{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, had)}, gc, Equal.cong(G.Cell, Maybe<&2, G.Cell>, z => Some{z}, c, En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, had), ec)), ok)) : More(e, v, xs, j, y, n, a, top, _)
  (le, ((%aw : Pu.Stand(e, v, List.set(&2, C.Spot, xs, j, y), G.put(j, d, _, w))
      Se.stand_put(e, v, xs, w, j, p, c, c0, x, y, d, get, gp, g0, plain_as(p, to, pw, open, near, ep), same, lx, ly, ad, fresh_as(Sp.fresh_of(x), Sp.fresh_of(y), c, aw, fr), fit, q, all)),
    Go.fuel_awake(a, top, w, j, c, d, gc, aw, ad, fu)))

def more_put(e, v, xs, w, j, p, c, c0, x, y, item, to, pw, open, near, n, tk, tu, count, had, dir, f, t, a, top, ep, ec, get, gp, gc, g0, same, lx, ly, fr, fit, q, go, all, fu):
  +ok = {(%Dn.door_asks(Sp.ore(Sp.r_mk(S.h_r(e)), item), to, pw, open, near, n, tk, tu, count, had, dir, f) : M.Yes(_)
    %ec : M.Yes(Mo.taker(Some{Dn.span_of(to, pw, open, near)}, Some{_}, dir, f, item))
    %ep : M.Yes(Mo.taker(Some{_}, Some{c}, dir, f, item))
    go) : M.Yes(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)))}
  +le = {A.succ_le_of_lt(n, 10n, M.left(Nat.is_lt(n, 10n), B.link_of(f) || B.not_ahead(to, dir), ok)) : T.Le(1n+n, 10n)}
  more_go(e, v, xs, w, j, p, c, c0, x, y, item, to, pw, open, near, n, tk, tu, count, had, dir, f, t, a, top, ep, ec, get, gp, gc, g0, same, lx, ly, fr, le, fit(le), q, ok, all, fu)

# What fits, one thing at a time.
def tail_low(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +k: Nat, +h: Nat, +from: Nat, +side: Game.Rot, f: Sp.Fit(r, p, C.Tail{fresh, item, n, k, h, from, side}, c, c0)) -> M.Both(M.No(Sp.is_craft(c0)), Sp.Under(Sp.r_cap(r), item, h)):
  (a, b) = f
  a

def tail_part(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +k: Nat, +h: Nat, +from: Nat, +side: Game.Rot, f: Sp.Fit(r, p, C.Tail{fresh, item, n, k, h, from, side}, c, c0)) -> {p == Sp.exit_part(side, p) : G.Part}:
  (a, b) = f
  (x, y) = b
  (u, v) = x
  u

def tail_cell(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +k: Nat, +h: Nat, +from: Nat, +side: Game.Rot, f: Sp.Fit(r, p, C.Tail{fresh, item, n, k, h, from, side}, c, c0)) -> {c == Sp.stock_cell(Sp.r_mk(r), item, n, Sp.count_of(c), Sp.had_of(c), c) : G.Cell}:
  (a, b) = f
  (x, y) = b
  (u, v) = x
  v

def tail_ten(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +k: Nat, +h: Nat, +from: Nat, +side: Game.Rot, f: Sp.Fit(r, p, C.Tail{fresh, item, n, k, h, from, side}, c, c0)) -> T.Le(n, 10n):
  (a, b) = f
  (x, y) = b
  (u, v) = y
  u

def tail_deep(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +k: Nat, +h: Nat, +from: Nat, +side: Game.Rot, f: Sp.Fit(r, p, C.Tail{fresh, item, n, k, h, from, side}, c, c0)) -> T.Le(Nat.add(h, Nat.mul(k, Sp.item_owed(r, item))), Nat.mul(5n, Sp.item_worth(r))):
  (a, b) = f
  (x, y) = b
  (u, v) = y
  v

def link_low(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, f: Sp.Fit(r, p, C.Link{fresh, item, n, odd, had, far}, c, c0)) -> M.No(Sp.is_craft(c0)):
  (a, b) = f
  a

def link_part(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, f: Sp.Fit(r, p, C.Link{fresh, item, n, odd, had, far}, c, c0)) -> {p == Sp.span_part(far, p) : G.Part}:
  (a, b) = f
  (x, y) = b
  (u, v) = x
  u

def link_cell(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, f: Sp.Fit(r, p, C.Link{fresh, item, n, odd, had, far}, c, c0)) -> {c == Sp.stock_cell(Sp.r_mk(r), item, n, M.ones(odd), had, c) : G.Cell}:
  (a, b) = f
  (x, y) = b
  (u, v) = x
  v

def link_ten(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, f: Sp.Fit(r, p, C.Link{fresh, item, n, odd, had, far}, c, c0)) -> T.Le(n, 10n):
  (a, b) = f
  (x, y) = b
  (u, v) = y
  u

def link_kept(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, f: Sp.Fit(r, p, C.Link{fresh, item, n, odd, had, far}, c, c0)) -> Sp.Kept(fresh, had, c0):
  (a, b) = f
  (x, y) = b
  (u, v) = y
  v

# Into the end.
law tail_more:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +j: Nat
  for +p: G.Part
  for +c: G.Cell
  for +c0: G.Cell
  for +fresh: Bool
  for +item: Nat
  for +n: Nat
  for +r: Nat
  for +h: Nat
  for +from: Nat
  for +side: Game.Rot
  for +dir: Game.Rot
  for +f: B.From
  for +t: B.Tick
  for +a: Nat
  for +top: Nat
  for +get: {List.get(&2, C.Spot, xs, j) == Some{C.Tail{fresh, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}
  for +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}
  for +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}
  for +g0: {List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>}
  for +fit: Sp.Fit(S.h_r(e), p, C.Tail{fresh, item, n, r, h, from, side}, c, c0)
  for +q: Sp.Queue(j, C.Tail{fresh, item, n, r, h, from, side}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))
  for +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))
  for +all: Pu.Stand(e, v, xs, w)
  for +fu: Pu.Fuel(a, top, w)
  More(e, v, xs, j, C.Tail{fresh, item, 1n+n, r, h, from, side}, n, a, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w))

def tail_more(e, v, xs, w, j, p, c, c0, fresh, item, n, r, h, from, side, dir, f, t, a, top, get, gp, gc, g0, fit, q, go, all, fu):
  +low = {tail_low(S.h_r(e), p, c, c0, fresh, item, n, r, h, from, side, fit) : M.Both(M.No(Sp.is_craft(c0)), Sp.Under(Sp.r_cap(S.h_r(e)), item, h))}
  +ep = {tail_part(S.h_r(e), p, c, c0, fresh, item, n, r, h, from, side, fit) : {p == Sp.exit_part(side, p) : G.Part}}
  +ec = {tail_cell(S.h_r(e), p, c, c0, fresh, item, n, r, h, from, side, fit) : {c == Sp.stock_cell(Sp.r_mk(S.h_r(e)), item, n, Sp.count_of(c), Sp.had_of(c), c) : G.Cell}}
  more_put(e, v, xs, w, j, p, c, c0, C.Tail{fresh, item, n, r, h, from, side}, C.Tail{fresh, item, 1n+n, r, h, from, side}, item, None{}, Sp.power_of(p), En.open_but(side), Sp.near_of(p), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), Sp.had_of(c), dir, f, t, a, top,
    ep, ec, get, gp, gc, g0, {==}, {==}, {==}, {==}, le => (low, ((ep, {==}), (le, tail_deep(S.h_r(e), p, c, c0, fresh, item, n, r, h, from, side, fit)))), q, go, all, fu)

# Into the conveyor.
law link_more:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +j: Nat
  for +p: G.Part
  for +c: G.Cell
  for +c0: G.Cell
  for +fresh: Bool
  for +item: Nat
  for +n: Nat
  for +odd: Bool
  for +had: Bool
  for +far: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +t: B.Tick
  for +a: Nat
  for +top: Nat
  for +get: {List.get(&2, C.Spot, xs, j) == Some{C.Link{fresh, item, n, odd, had, far}} : Maybe<&2, C.Spot>}
  for +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}
  for +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}
  for +g0: {List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>}
  for +fit: Sp.Fit(S.h_r(e), p, C.Link{fresh, item, n, odd, had, far}, c, c0)
  for +q: Sp.Queue(j, C.Link{fresh, item, n, odd, had, far}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))
  for +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))
  for +all: Pu.Stand(e, v, xs, w)
  for +fu: Pu.Fuel(a, top, w)
  More(e, v, xs, j, C.Link{fresh, item, 1n+n, odd, had, far}, n, a, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w))

def link_more(e, v, xs, w, j, p, c, c0, fresh, item, n, odd, had, far, dir, f, t, a, top, get, gp, gc, g0, fit, q, go, all, fu):
  +low = {link_low(S.h_r(e), p, c, c0, fresh, item, n, odd, had, far, fit) : M.No(Sp.is_craft(c0))}
  +ep = {link_part(S.h_r(e), p, c, c0, fresh, item, n, odd, had, far, fit) : {p == Sp.span_part(far, p) : G.Part}}
  +ec = {link_cell(S.h_r(e), p, c, c0, fresh, item, n, odd, had, far, fit) : {c == Sp.stock_cell(Sp.r_mk(S.h_r(e)), item, n, M.ones(odd), had, c) : G.Cell}}
  more_put(e, v, xs, w, j, p, c, c0, C.Link{fresh, item, n, odd, had, far}, C.Link{fresh, item, 1n+n, odd, had, far}, item, Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), n, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, dir, f, t, a, top,
    ep, ec, get, gp, gc, g0, {==}, {==}, {==}, {==}, le => (low, ((ep, {==}), (le, link_kept(S.h_r(e), p, c, c0, fresh, item, n, odd, had, far, fit)))), q, go, all, fu)

# ---- The outlets don't see them ----

def is_phase(x: C.Spot) -> Bool:
  match x:
    case C.Link{fresh, item, n, odd, had, far}:
      True{}
    case C.Tail{fresh, item, n, r, h, from, side}:
      True{}
    case o:
      False{}

def mute(qq: Ta.Of, k: Ta.Sel, x: C.Spot, +o: M.Yes(Ta.for_outlets(k)), +p: M.Yes(is_phase(x))) -> {Ta.val(qq, k, x) == 0n : Nat}:
  match qq k x:
    case Ta.Of{+mk, +short} Ta.InLine{i, m} +x:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.InLine{i, m}, x) == 0n : Nat}, M.clash(o))
    case Ta.Of{+mk, +short} Ta.Yet{} +x:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Yet{}, x) == 0n : Nat}, M.clash(o))
    case Ta.Of{+mk, +short} Ta.Did{} +x:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Did{}, x) == 0n : Nat}, M.clash(o))
    case Ta.Of{+mk, +short} Ta.Worth{} +x:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Worth{}, x) == 0n : Nat}, M.clash(o))
    case Ta.Of{+mk, +short} Ta.Pot{+b} C.Make{+fresh, +did, +out, +g, +held, +steps, +rest}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Pot{b}, C.Make{fresh, did, out, g, held, steps, rest}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Pot{+b} C.Head{+fresh, +it, +quick, +due, +h}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Pot{b}, C.Head{fresh, it, quick, due, h}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Pot{+b} C.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Pot{b}, C.Drain{fresh, quick, side, due, s}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Pot{+b} C.Idle{+fresh}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Pot{b}, C.Idle{fresh}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Pot{b} C.Link{fresh, it, n, odd, had, far}:
      {==}
    case Ta.Of{+mk, +short} Ta.Pot{b} C.Tail{fresh, it, n, r, h, from, side}:
      {==}
    case Ta.Of{+mk, +short} Ta.Pot{+b} C.Rest{}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Pot{b}, C.Rest{}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Adds{+b} C.Make{+fresh, +did, +out, +g, +held, +steps, +rest}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Adds{b}, C.Make{fresh, did, out, g, held, steps, rest}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Adds{+b} C.Head{+fresh, +it, +quick, +due, +h}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Adds{b}, C.Head{fresh, it, quick, due, h}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Adds{+b} C.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Adds{b}, C.Drain{fresh, quick, side, due, s}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Adds{+b} C.Idle{+fresh}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Adds{b}, C.Idle{fresh}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Adds{b} C.Link{fresh, it, n, odd, had, far}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{b} C.Tail{fresh, it, n, r, h, from, side}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{+b} C.Rest{}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Adds{b}, C.Rest{}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Own{+b} C.Make{+fresh, +did, +out, +g, +held, +steps, +rest}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Own{b}, C.Make{fresh, did, out, g, held, steps, rest}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Own{+b} C.Head{+fresh, +it, +quick, +due, +h}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Own{b}, C.Head{fresh, it, quick, due, h}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Own{+b} C.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Own{b}, C.Drain{fresh, quick, side, due, s}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Own{+b} C.Idle{+fresh}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Own{b}, C.Idle{fresh}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Own{b} C.Link{fresh, it, n, odd, had, far}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{b} C.Tail{fresh, it, n, r, h, from, side}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{+b} C.Rest{}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Own{b}, C.Rest{}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Waits{+b} C.Make{+fresh, +did, +out, +g, +held, +steps, +rest}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Waits{b}, C.Make{fresh, did, out, g, held, steps, rest}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Waits{+b} C.Head{+fresh, +it, +quick, +due, +h}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Waits{b}, C.Head{fresh, it, quick, due, h}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Waits{+b} C.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Waits{b}, C.Drain{fresh, quick, side, due, s}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Waits{+b} C.Idle{+fresh}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Waits{b}, C.Idle{fresh}) == 0n : Nat}, M.clash(p))
    case Ta.Of{+mk, +short} Ta.Waits{b} C.Link{fresh, it, n, odd, had, far}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{b} C.Tail{fresh, it, n, r, h, from, side}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{+b} C.Rest{}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Waits{b}, C.Rest{}) == 0n : Nat}, M.clash(p))

def shut_s(x: C.Spot, +p: M.Yes(is_phase(x))) -> {Ta.s_of(Some{x}) == 0n : Nat}:
  match x:
    case C.Make{+fresh, +did, +out, +g, +held, +steps, +rest}:
      Empty.absurd({Ta.s_of(Some{C.Make{fresh, did, out, g, held, steps, rest}}) == 0n : Nat}, M.clash(p))
    case C.Head{+fresh, +it, +quick, +due, +h}:
      Empty.absurd({Ta.s_of(Some{C.Head{fresh, it, quick, due, h}}) == 0n : Nat}, M.clash(p))
    case C.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd({Ta.s_of(Some{C.Drain{fresh, quick, side, due, s}}) == 0n : Nat}, M.clash(p))
    case C.Idle{+fresh}:
      Empty.absurd({Ta.s_of(Some{C.Idle{fresh}}) == 0n : Nat}, M.clash(p))
    case C.Link{fresh, it, n, odd, had, far}:
      {==}
    case C.Tail{fresh, it, n, r, h, from, side}:
      {==}
    case C.Rest{}:
      Empty.absurd({Ta.s_of(Some{C.Rest{}}) == 0n : Nat}, M.clash(p))

def mute_two(+qq: Ta.Of, +k: Ta.Sel, +x: C.Spot, +y: C.Spot, +o: M.Yes(Ta.for_outlets(k)), +px: M.Yes(is_phase(x)), +py: M.Yes(is_phase(y))) -> {Ta.val(qq, k, x) == Ta.val(qq, k, y) : Nat}:
  Equal.trans(Nat, Ta.val(qq, k, x), 0n, Ta.val(qq, k, y), mute(qq, k, x, o, px), Equal.sym(Nat, Ta.val(qq, k, y), 0n, mute(qq, k, y, o, py)))

def owes_phase(+qq: Ta.Of, bs: +List<Nat>, +xs: +List<C.Spot>, +own: Nat, +extra: Nat, +j: Nat, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +px: M.Yes(is_phase(x)), +py: M.Yes(is_phase(y)), h: Ta.Owes(qq, bs, xs, own, extra)) -> Ta.Owes(qq, bs, List.set(&2, C.Spot, xs, j, y), own, extra):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (a, c) = h
      (Ta.outlet_as(qq, xs, List.set(&2, C.Spot, xs, j, y), b, C.when(Nat.is_eq(own, b), extra),
          Ta.sum_same(qq, xs, j, Ta.Pot{b}, x, y, e, mute_two(qq, Ta.Pot{b}, x, y, {==}, px, py)), Ta.sum_same(qq, xs, j, Ta.Adds{b}, x, y, e, mute_two(qq, Ta.Adds{b}, x, y, {==}, px, py)), Ta.sum_same(qq, xs, j, Ta.Waits{b}, x, y, e, mute_two(qq, Ta.Waits{b}, x, y, {==}, px, py)),
          Ta.open_same(Nat.is_eq(j, b), xs, j, b, x, y, e, Equal.trans(Nat, Ta.s_of(Some{x}), 0n, Ta.s_of(Some{y}), shut_s(x, px), Equal.sym(Nat, Ta.s_of(Some{y}), 0n, shut_s(y, py))), {==}), a),
        owes_phase(qq, r, xs, own, extra, j, x, y, e, px, py, c))

# One of them changes, and they stay in step.
def outlets_phase(+qq: Ta.Of, +bs: +List<Nat>, +xs: +List<C.Spot>, +own: Nat, +extra: Nat, +j: Nat, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +px: M.Yes(is_phase(x)), +py: M.Yes(is_phase(y)),
  +t: Tz.Turns(xs, x, y), +tie: Sp.Tie(List.set(&2, C.Spot, xs, j, y), j, y), h: Ta.Outlets(qq, bs, xs, own, extra)) -> Ta.Outlets(qq, bs, List.set(&2, C.Spot, xs, j, y), own, extra):
  (a, c) = h
  (owes_phase(qq, bs, xs, own, extra, j, x, y, e, px, py, a), Tz.ties_turn(xs, j, x, y, e, t, tie, c))

# ---- Two spots of a list ----

def set_swap(xs: +List<C.Spot>, i: Nat, j: Nat, +a: C.Spot, +b: C.Spot, +ne: M.No(Nat.is_eq(i, j))) -> {List.set(&2, C.Spot, List.set(&2, C.Spot, xs, i, a), j, b) == List.set(&2, C.Spot, List.set(&2, C.Spot, xs, j, b), i, a) : +List<C.Spot>}:
  match xs i j:
    case Nil{} i j:
      {==}
    case Con{+x, +r} 0n 0n:
      Empty.absurd({List.set(&2, C.Spot, List.set(&2, C.Spot, x <> r, 0n, a), 0n, b) == List.set(&2, C.Spot, List.set(&2, C.Spot, x <> r, 0n, b), 0n, a) : +List<C.Spot>}, A.true_false(ne))
    case Con{+x, +r} 0n 1n+j:
      {==}
    case Con{+x, +r} 1n+i 0n:
      {==}
    case Con{+x, +r} 1n++i 1n++j:
      Equal.cong(+List<C.Spot>, +List<C.Spot>, z => x <> z, List.set(&2, C.Spot, List.set(&2, C.Spot, r, i, a), j, b), List.set(&2, C.Spot, List.set(&2, C.Spot, r, j, b), i, a), set_swap(r, i, j, a, b, ne))

# What one has less the other has more.
def two_num(+s0: Nat, +s1: Nat, +s2: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {Nat.add(s1, a) == Nat.add(s0, b) : Nat}, +f: {Nat.add(s2, c) == Nat.add(s1, d) : Nat}, +v: {Nat.add(a, c) == Nat.add(b, d) : Nat}) -> {s2 == s0 : Nat}:
  +env = {[s0, s1, s2, a, b, c, d] : +List<Nat>}
  A.le_antisym(s2, s0,
    T.lin(T.Claim{T.V{2n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{4n}}}, T.Claim{T.Plus{T.V{2n}, T.V{5n}}, T.Plus{T.V{1n}, T.V{6n}}}, T.Claim{T.Plus{T.V{4n}, T.V{6n}}, T.Plus{T.V{3n}, T.V{5n}}}], env,
      (A.le_of_eq(Nat.add(s1, a), Nat.add(s0, b), e), (A.le_of_eq(Nat.add(s2, c), Nat.add(s1, d), f), (A.le_of_eq(Nat.add(b, d), Nat.add(a, c), Equal.sym(Nat, Nat.add(a, c), Nat.add(b, d), v)), Unit{}))), {==}),
    T.lin(T.Claim{T.V{0n}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.Plus{T.V{3n}, T.V{5n}}, T.Plus{T.V{4n}, T.V{6n}}}], env,
      (A.le_of_eq(Nat.add(s0, b), Nat.add(s1, a), Equal.sym(Nat, Nat.add(s1, a), Nat.add(s0, b), e)), (A.le_of_eq(Nat.add(s1, d), Nat.add(s2, c), Equal.sym(Nat, Nat.add(s2, c), Nat.add(s1, d), f)), (A.le_of_eq(Nat.add(a, c), Nat.add(b, d), v), Unit{}))), {==}))

def sum_two(+qq: Ta.Of, +xs: +List<C.Spot>, +i: Nat, +j: Nat, +k: Ta.Sel, +x: C.Spot, +y: C.Spot, +u: C.Spot, +v: C.Spot, +ex: {List.get(&2, C.Spot, xs, i) == Some{x} : Maybe<&2, C.Spot>}, +eu: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, i, y), j) == Some{u} : Maybe<&2, C.Spot>},
  +w: {Nat.add(Ta.val(qq, k, x), Ta.val(qq, k, u)) == Nat.add(Ta.val(qq, k, y), Ta.val(qq, k, v)) : Nat}) -> {Ta.sum(qq, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, i, y), j, v), k) == Ta.sum(qq, xs, k) : Nat}:
  two_num(Ta.sum(qq, xs, k), Ta.sum(qq, List.set(&2, C.Spot, xs, i, y), k), Ta.sum(qq, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, i, y), j, v), k), Ta.val(qq, k, x), Ta.val(qq, k, y), Ta.val(qq, k, u), Ta.val(qq, k, v), Ta.sum_set(qq, xs, i, k, x, y, ex), Ta.sum_set(qq, List.set(&2, C.Spot, xs, i, y), j, k, u, v, eu), w)

# ---- The end of its own turn ----

def Closed(+e: S.Hall, +xs: +List<C.Spot>, +i: Nat, +y: C.Spot, +n: Nat, +top: Nat, +w: G.Work, +out: G.Work) -> Data:
  M.Both(Pu.Stand(e, None{}, List.set(&2, C.Spot, xs, i, y), out), M.Both(Pu.Fuel(n, 1n+top, out), {Sl.sold_of(out) == Sl.sold_of(w) : Nat}))

def fuel_awake_end(+b: Bool, +n: Nat, +top: Nat, +w: G.Work, +e: {b == False{} : Bool}, +h: Pu.Fuel(Nat.add(Nat.mul(2n, M.ones(b)), n), 1n+top, w)) -> Pu.Fuel(n, 1n+top, w):
  %e : Pu.Fuel(Nat.add(Nat.mul(2n, M.ones(_)), n), 1n+top, w)
  h

law stock_close:
  for +e: S.Hall
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +i: Nat
  for +p: G.Part
  for +c: G.Cell
  for +c0: G.Cell
  for +x: C.Spot
  for +y: C.Spot
  for +item: Nat
  for +k: Nat
  for +tk: Nat
  for +tu: Nat
  for +count: Nat
  for +had: Bool
  for +n: Nat
  for +top: Nat
  for +get: {List.get(&2, C.Spot, xs, i) == Some{x} : Maybe<&2, C.Spot>}
  for +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}
  for +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}
  for +g0: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}
  for +pl: M.Yes(Mo.plain(Some{p}))
  for +same: {In.kind(x) == In.kind(y) : C.Spot}
  for +lx: M.Yes(Sp.live(x))
  for +ly: M.Yes(Sp.live(y))
  for +fy: {Sp.fresh_of(y) == False{} : Bool}
  for +ac: {G.cell_asleep(c) == False{} : Bool}
  for +fit: Sp.Fit(S.h_r(e), p, y, En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, had), c0)
  for +q: Sp.Queue(i, x, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))
  for +all: Pu.Stand(e, Some{i}, xs, w)
  for +fu: Pu.Fuel(n, top, w)
  Closed(e, xs, i, y, n, top, w, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, had), w}))

def stock_close(e, xs, w, i, p, c, c0, x, y, item, k, tk, tu, count, had, n, top, get, gp, gc, g0, pl, same, lx, ly, fy, ac, fit, q, all, fu):
  +d = {En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, had) : G.Cell}
  (Ed.stand_end(e, xs, w, i, p, c, c0, x, y, d, get, gp, g0, pl, same, lx, ly, fy, fit, q, all),
    (fuel_awake_end(G.cell_asleep(d), n, top, G.settle(i, G.Moved{d, w}), Dn.stock_wakes(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, had), Ed.fuel_end(n, top, w, i, c, d, gc, ac, fu)), Sl.sold_settle(G.cell_asleep(d), d, i, w)))

def closed_stand(+e: S.Hall, +xs: +List<C.Spot>, +i: Nat, +y: C.Spot, +n: Nat, +top: Nat, +w: G.Work, +out: G.Work, h: Closed(e, xs, i, y, n, top, w, out)) -> Pu.Stand(e, None{}, List.set(&2, C.Spot, xs, i, y), out):
  (a, b) = h
  a

def closed_fuel(+e: S.Hall, +xs: +List<C.Spot>, +i: Nat, +y: C.Spot, +n: Nat, +top: Nat, +w: G.Work, +out: G.Work, h: Closed(e, xs, i, y, n, top, w, out)) -> Pu.Fuel(n, 1n+top, out):
  (a, b) = h
  (c, d) = b
  c

def closed_sold(+e: S.Hall, +xs: +List<C.Spot>, +i: Nat, +y: C.Spot, +n: Nat, +top: Nat, +w: G.Work, +out: G.Work, h: Closed(e, xs, i, y, n, top, w, out)) -> {Sl.sold_of(out) == Sl.sold_of(w) : Nat}:
  (a, b) = h
  (c, d) = b
  d

def more_stand(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +j: Nat, +y: C.Spot, +n: Nat, +a: Nat, +top: Nat, +w: G.Work, h: More(e, v, xs, j, y, n, a, top, w)) -> Pu.Stand(e, v, List.set(&2, C.Spot, xs, j, y), w):
  (x, r) = h
  (s, f) = r
  s

def more_fuel(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +j: Nat, +y: C.Spot, +n: Nat, +a: Nat, +top: Nat, +w: G.Work, h: More(e, v, xs, j, y, n, a, top, w)) -> Pu.Fuel(a, top, w):
  (x, r) = h
  (s, f) = r
  f
