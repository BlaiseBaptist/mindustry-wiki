import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoDoor.bend as D
import ./GenAutoInv.bend as In
import ./GenAutoRead.bend as Rd
import ./GenAutoCount.bend as Co
import ./GenAutoDrop.bend as De
import ./GenAutoFire.bend as Fi
import ./GenAutoFuel.bend as Fu
import ./GenAutoLand.bend as La
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenAutoShut.bend as Sh
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./AutoSums.bend as Su
import ./GenAutoTally.bend as Ta
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Timing.bend as T

# An item that leaves a belt lands in a maker, whatever door it takes.

# ---- A maker's spot ----

def Melted(+xs: +List<C.Spot>, +k: Nat) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Bool, +did => Sigma<&2, &2, Nat, +out => Sigma<&2, &2, Nat, +g => Sigma<&2, &2, +List<Nat>, +held => Sigma<&2, &2, Nat, +steps => Sigma<&2, &2, Nat, +rest =>
    {List.get(&2, C.Spot, xs, k) == Some{C.Make{fresh, did, out, g, held, steps, rest}} : Maybe<&2, C.Spot>}>>>>>>>

def melted_head(x: C.Spot, +r: +List<C.Spot>, +h: M.Yes(D.is_make(Some{In.kind(x)}))) -> Melted(x <> r, 0n):
  match x:
    case C.Make{+fresh, +did, +out, +g, +held, +steps, +rest}:
      (fresh, (did, (out, (g, (held, (steps, (rest, {==})))))))
    case C.Head{+fresh, +item, +quick, +due, +h0}:
      Empty.absurd(Melted(C.Head{fresh, item, quick, due, h0} <> r, 0n), M.clash(h))
    case C.Drain{+fresh, +quick, +side, +due, +s}:
      Empty.absurd(Melted(C.Drain{fresh, quick, side, due, s} <> r, 0n), M.clash(h))
    case C.Idle{+fresh}:
      Empty.absurd(Melted(C.Idle{fresh} <> r, 0n), M.clash(h))
    case C.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Empty.absurd(Melted(C.Link{fresh, lit, lk, odd, had, far} <> r, 0n), M.clash(h))
    case C.Tail{+fresh, +lit, +lk, +lr, +lh, +from, +froms}:
      Empty.absurd(Melted(C.Tail{fresh, lit, lk, lr, lh, from, froms} <> r, 0n), M.clash(h))
    case C.Rest{}:
      Empty.absurd(Melted(C.Rest{} <> r, 0n), M.clash(h))

def melted(xs: +List<C.Spot>, k: Nat, +h: M.Yes(D.is_make(List.get(&2, C.Spot, In.kinds_of(xs), k)))) -> Melted(xs, k):
  match xs k:
    case Nil{} +k:
      Empty.absurd(Melted(Nil{}, k), M.clash(h))
    case Con{+x, +r} 0n:
      melted_head(x, r, h)
    case Con{+x, +r} 1n++j:
      melted(r, j, h)

# ---- A maker never slept ----

law fuel_awake:
  for +n: Nat
  for +top: Nat
  for w: G.Work
  for +j: Nat
  for +c: G.Cell
  for +d: G.Cell
  for +get: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}
  for +ac: {G.cell_asleep(c) == False{} : Bool}
  for +aw: {G.cell_asleep(d) == False{} : Bool}
  for +h: Pu.Fuel(n, top, w)
  Pu.Fuel(n, top, G.put(j, d, False{}, w))

def naps_same(+cells: +List<G.Cell>, +j: Nat, +c: G.Cell, +d: G.Cell, +e: {List.get(&2, G.Cell, cells, j) == Some{c} : Maybe<&2, G.Cell>}, +ac: {G.cell_asleep(c) == False{} : Bool}, +aw: {G.cell_asleep(d) == False{} : Bool}) -> {In.naps(List.set(&2, G.Cell, cells, j, d)) == In.naps(cells) : Nat}:
  Ta.drop_same(In.naps(List.set(&2, G.Cell, cells, j, d)), In.naps(cells), In.nap(c),
    Equal.trans(Nat, Nat.add(In.naps(List.set(&2, G.Cell, cells, j, d)), In.nap(c)), Nat.add(In.naps(cells), In.nap(d)), Nat.add(In.naps(cells), In.nap(c)), Su.tot_set(~G.Cell, ~(z => In.nap(z)), cells, j, c, d, e),
      Equal.cong(Bool, Nat, z => Nat.add(In.naps(cells), M.ones(z)), G.cell_asleep(d), G.cell_asleep(c), Equal.trans(Bool, G.cell_asleep(d), False{}, G.cell_asleep(c), aw, Equal.sym(Bool, G.cell_asleep(c), False{}, ac)))))

def fuel_awake(n, top, w, j, c, d, get, ac, aw, h):
  match w:
    case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      %Equal.sym(Nat, In.naps(List.set(&2, G.Cell, cells, j, d)), In.naps(cells), naps_same(cells, j, c, d, get, ac, aw)) : M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, _)), n), T.Le(Nat.add(Nat.add(M.len(todo), M.len(done)), _), top))
      h

def fire_fuel_go(+n: Nat, +top: Nat, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, +ts: M.Timing, +mk: G.Maker, +p: G.Part, +c: G.Cell, +held: +List<Nat>, +ep: {p == Sp.oven_part(ts, mk, p) : G.Part}, +ec: {c == Sp.make_cell(mk, held, c) : G.Cell},
  +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +h: Pu.Fuel(n, top, w), b: La.Burns(j, dir, f, Sp.oven_part(ts, mk, p), item, mk, held, Sp.clock_of(c), Sp.turn_of(c), t, w)) -> Pu.Fuel(n, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)):
  (ten, +land) = b
  +d = {G.Craft{mk, G.more_at(held, item), Sp.clock_of(c), Sp.turn_of(c)} : G.Cell}
  %Equal.sym(G.Part, p, Sp.oven_part(ts, mk, p), ep) : Pu.Fuel(n, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{_}}, item, t, w))
  %Equal.sym(G.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{Sp.oven_part(ts, mk, p)}}, item, t, w), G.put(j, d, False{}, w), land) : Pu.Fuel(n, top, _)
  fuel_awake(n, top, w, j, c, d, gc, Fi.awake(mk, held, Sp.clock_of(c), Sp.turn_of(c), c, ec), {==}, h)

# No maker needs what it makes.
def Free(+mk: G.Maker) -> Data:
  {C.need(mk, G.makes_of(mk)) == 0n : Nat}

# One more of the item is one more in the list, and it isn't what the maker makes.
def Grows(+mk: G.Maker, +held: +List<Nat>, +item: Nat) -> Data:
  M.Both({G.nth0(G.more_at(held, item), item) == 1n+G.nth0(held, item) : Nat}, M.No(Nat.is_eq(item, G.makes_of(mk))))

def grows_go(+mk: G.Maker, +held: +List<Nat>, +item: Nat, +fr: Free(mk), +room: Sp.Room(held, G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk)), wants: Fi.Wants(mk, held, item)) -> Grows(mk, held, item):
  (+u, l) = wants
  (Co.more_there(held, G.needs_of(mk), item, 0n, G.makes_of(mk), G.cap_of(mk), room, u), Co.not_goal(Nat.is_eq(item, G.makes_of(mk)), G.needs_of(mk), item, G.makes_of(mk), {==}, fr, u))

def burns_wants(+j: Nat, +dir: Game.Rot, +f: B.From, +p: G.Part, +item: Nat, +mk: G.Maker, +held: +List<Nat>, +q: U32, +turn: Nat, +t: B.Tick, +w: G.Work, b: La.Burns(j, dir, f, p, item, mk, held, q, turn, t, w)) -> Fi.Wants(mk, held, item):
  (ten, land) = b
  ten

def makes_room(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +did: Bool, +held: +List<Nat>, +steps: Nat, +rest: Nat, h: Sp.Makes(r, p, c, c0, fresh, did, held, steps, rest)) ->
    Sp.Room(held, G.needs_of(Sp.r_mk(r)), 0n, G.makes_of(Sp.r_mk(r)), G.cap_of(Sp.r_mk(r))):
  (a, x1) = h
  (b, x2) = x1
  (d, x3) = x2
  d

# What a landing in a maker keeps and shows.
def fire_fuel(+e: S.Hall, +v: Maybe<&2, Nat>, +n: Nat, +top: Nat, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, +p: G.Part, +c: G.Cell, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +fr: Free(Sp.r_mk(S.h_r(e))),
  +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item)), +h: Pu.Fuel(n, top, w), s: De.Seen(e, v, w, j, C.Make{fresh, did, out, g, held, steps, rest}, p, c)) ->
    M.Both(Pu.Fuel(n, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)), Grows(Sp.r_mk(S.h_r(e)), held, item)):
  (+c0, s1) = s
  (go0, s2) = s1
  (+fit, q) = s2
  +ep = {Fi.melt_part(S.h_r(e), p, c, c0, fresh, did, held, steps, rest, fit) : {p == Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p) : G.Part}}
  +ec = {Fi.melt_cell(S.h_r(e), p, c, c0, fresh, did, held, steps, rest, fit) : {c == Sp.make_cell(Sp.r_mk(S.h_r(e)), held, c) : G.Cell}}
  +b = {Fi.burn_at(w, j, dir, f, item, t, Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p, c, held, ep, ec, gc, go) : La.Burns(j, dir, f, Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p), item, Sp.r_mk(S.h_r(e)), held, Sp.clock_of(c), Sp.turn_of(c), t, w)}
  (fire_fuel_go(n, top, w, j, dir, f, item, t, Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p, c, held, ep, ec, gc, h, b),
    grows_go(Sp.r_mk(S.h_r(e)), held, item, fr, makes_room(S.h_r(e), p, c, c0, fresh, did, held, steps, rest, fit), burns_wants(j, dir, f, Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p), item, Sp.r_mk(S.h_r(e)), held, Sp.clock_of(c), Sp.turn_of(c), t, w, b)))

def seen_fire(+qq: Ta.Of, +item: Nat, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +ne: M.No(Nat.is_eq(item, G.makes_of(Ta.mk_of(qq))))) ->
    {Ta.seen(qq, C.Make{fresh, did, out, g, held, steps, rest}) == Ta.seen(qq, Fi.more(item, fresh, did, out, g, held, steps, rest)) : C.Spot}:
  Equal.cong(Nat, C.Spot, z => C.Make{fresh, False{}, out, g, [z], steps, 0n}, Ta.made(Ta.mk_of(qq), held), Ta.made(Ta.mk_of(qq), G.more_at(held, item)),
    Equal.sym(Nat, Ta.made(Ta.mk_of(qq), G.more_at(held, item)), Ta.made(Ta.mk_of(qq), held), Co.more_else(held, item, G.makes_of(Ta.mk_of(qq)), ne)))

# ---- One landing ----

# The spots after it: the line has as much more as the item is worth. x0 is the
# spot of the block i, that had its turn.
def Fires(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +out: G.Work) -> Data:
  Sigma<&2, &2, +List<C.Spot>, +ys => M.Both(Pu.Stand(e, v, ys, out), M.Both({Co.five(S.h_q(e), ys, item, m) == Co.more_here(Nat.mul(m, G.ticks_of(Sp.r_mk(S.h_r(e)))), Co.five(S.h_q(e), xs, item, m)) : Co.Five},
    M.Both({List.get(&2, C.Spot, ys, i) == Some{x0} : Maybe<&2, C.Spot>}, M.Both(Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), ys, own, extra), Pu.Fuel(n, top, out)))))>

def spot_kept(q: Bool, +xs: +List<C.Spot>, +k: Nat, +i: Nat, +x: C.Spot, +x0: C.Spot, +y: C.Spot, +is0: {Nat.is_eq(k, i) == q : Bool}, +mx: M.Yes(D.is_make(Some{x})), +no: M.No(D.is_make(Some{x0})),
  +gx: {List.get(&2, C.Spot, xs, k) == Some{x} : Maybe<&2, C.Spot>}, +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}) -> {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, k, y), i) == Some{x0} : Maybe<&2, C.Spot>}:
  match q:
    case False{}:
      Equal.trans(Maybe<&2, C.Spot>, List.get(&2, C.Spot, List.set(&2, C.Spot, xs, k, y), i), List.get(&2, C.Spot, xs, i), Some{x0}, Ta.get_other(xs, k, i, y, is0), g0)
    case True{}:
      Empty.absurd({List.get(&2, C.Spot, List.set(&2, C.Spot, xs, k, y), i) == Some{x0} : Maybe<&2, C.Spot>}, A.true_false((%mx : {_ == False{} : Bool}
        %gx : {D.is_make(_) == False{} : Bool}
        %Equal.sym(Nat, k, i, A.eq_of_is_eq(k, i, is0)) : {D.is_make(List.get(&2, C.Spot, xs, _)) == False{} : Bool}
        %Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, xs, i), Some{x0}, g0) : {D.is_make(_) == False{} : Bool}
        no)))

def fires_all(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: G.Work, +t: B.Tick, +k: Nat, +dir: Game.Rot, +f: B.From, +p: G.Part, +c: G.Cell,
  +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat,
  +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +no: M.No(D.is_make(Some{x0})), +gx: {List.get(&2, C.Spot, xs, k) == Some{C.Make{fresh, did, out, g, held, steps, rest}} : Maybe<&2, C.Spot>},
  +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, own, extra), +gp: {List.get(&2, G.Part, S.h_parts(e), k) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), k) == Some{c} : Maybe<&2, G.Cell>},
  +tk: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item)), +h: M.Both(Pu.Fuel(n, top, Mo.land(Mo.Door{Some{k}, dir, f, Some{p}}, item, t, w)), Grows(Sp.r_mk(S.h_r(e)), held, item))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{Some{k}, dir, f, Some{p}}, item, t, w)):
  +fu = {M.fst(Pu.Fuel(n, top, Mo.land(Mo.Door{Some{k}, dir, f, Some{p}}, item, t, w)), Grows(Sp.r_mk(S.h_r(e)), held, item), h) : Pu.Fuel(n, top, Mo.land(Mo.Door{Some{k}, dir, f, Some{p}}, item, t, w))}
  +gr = {M.snd(Pu.Fuel(n, top, Mo.land(Mo.Door{Some{k}, dir, f, Some{p}}, item, t, w)), Grows(Sp.r_mk(S.h_r(e)), held, item), h) : Grows(Sp.r_mk(S.h_r(e)), held, item)}
  +has = {M.fst({G.nth0(G.more_at(held, item), item) == 1n+G.nth0(held, item) : Nat}, M.No(Nat.is_eq(item, G.makes_of(Sp.r_mk(S.h_r(e))))), gr) : {G.nth0(G.more_at(held, item), item) == 1n+G.nth0(held, item) : Nat}}
  +ne = {M.snd({G.nth0(G.more_at(held, item), item) == 1n+G.nth0(held, item) : Nat}, M.No(Nat.is_eq(item, G.makes_of(Sp.r_mk(S.h_r(e))))), gr) : M.No(Nat.is_eq(item, G.makes_of(Sp.r_mk(S.h_r(e)))))}
  +x = {C.Make{fresh, did, out, g, held, steps, rest} : C.Spot}
  +y = {Fi.more(item, fresh, did, out, g, held, steps, rest) : C.Spot}
  (List.set(&2, C.Spot, xs, k, y), (Fi.fire_is(e, v, xs, w, k, dir, f, item, t, p, c, fresh, did, out, g, held, steps, rest, gx, gp, gc, tk, st),
    (Co.five_fire(S.h_q(e), xs, k, item, m, fresh, did, out, g, held, steps, rest, has, ne, gx),
      (spot_kept(Nat.is_eq(k, i), xs, k, i, x, x0, y, {==}, {==}, no, gx, g0),
        (Ta.outlets_same(S.h_q(e), S.p_outs(S.h_p(e)), xs, own, extra, k, x, y, gx, seen_fire(S.h_q(e), item, fresh, did, out, g, held, steps, rest, ne), ou), fu)))))

# The block k there is in the way of the door.
def fires_at(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: G.Work, +t: B.Tick, +k: Nat, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, G.Part>, +p: G.Part, +c: G.Cell,
  +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat,
  +fr: Free(Sp.r_mk(S.h_r(e))), +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +no: M.No(D.is_make(Some{x0})), +gx: {List.get(&2, C.Spot, xs, k) == Some{C.Make{fresh, did, out, g, held, steps, rest}} : Maybe<&2, C.Spot>},
  +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, w), +gp: {List.get(&2, G.Part, S.h_parts(e), k) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), k) == Some{c} : Maybe<&2, G.Cell>},
  +hp: {part == Some{p} : Maybe<&2, G.Part>}, +go: M.Yes(Mo.taker(part, List.get(&2, G.Cell, G.cells_of(w), k), dir, f, item))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{Some{k}, dir, f, part}, item, t, w)):
  %Equal.sym(Maybe<&2, G.Part>, part, Some{p}, hp) : Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{Some{k}, dir, f, _}, item, t, w))
  +tk = {(%gc : M.Yes(Mo.taker(Some{p}, _, dir, f, item))
    %hp : M.Yes(Mo.taker(_, List.get(&2, G.Cell, G.cells_of(w), k), dir, f, item))
    go) : M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))}
  +x = {C.Make{fresh, did, out, g, held, steps, rest} : C.Spot}
  +y = {Fi.more(item, fresh, did, out, g, held, steps, rest) : C.Spot}
  fires_all(e, v, xs, i, x0, item, m, n, top, own, extra, w, t, k, dir, f, p, c, fresh, did, out, g, held, steps, rest, g0, no, gx, st, ou, gp, gc, tk,
    fire_fuel(e, v, n, top, w, k, dir, f, item, t, p, c, fresh, did, out, g, held, steps, rest, fr, gc, tk, fu, De.seen_is(e, v, w, k, x, p, c, gp, gc, Fi.found(e, v, xs, w, k, x, gx, st))))

# The maker there and its block.
def fires_found(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: G.Work, +t: B.Tick, +k: Nat, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, G.Part>,
  +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat,
  +fr: Free(Sp.r_mk(S.h_r(e))), +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +no: M.No(D.is_make(Some{x0})), +gx: {List.get(&2, C.Spot, xs, k) == Some{C.Make{fresh, did, out, g, held, steps, rest}} : Maybe<&2, C.Spot>},
  +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, w), +he: {List.get(&2, G.Part, S.h_parts(e), k) == part : Maybe<&2, G.Part>}, +go: M.Yes(Mo.taker(part, List.get(&2, G.Cell, G.cells_of(w), k), dir, f, item)),
  fo: Rd.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), k, k, C.Make{fresh, did, out, g, held, steps, rest}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{Some{k}, dir, f, part}, item, t, w)):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, g3) = g23
  fires_at(e, v, xs, i, x0, item, m, n, top, own, extra, w, t, k, dir, f, part, p, c, fresh, did, out, g, held, steps, rest, fr, g0, no, gx, st, ou, fu, g1, g2,
    Equal.trans(Maybe<&2, G.Part>, part, List.get(&2, G.Part, S.h_parts(e), k), Some{p}, Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, S.h_parts(e), k), part, he), g1), go)

def fires_melted(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: G.Work, +t: B.Tick, +k: Nat, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, G.Part>,
  +fr: Free(Sp.r_mk(S.h_r(e))), +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +no: M.No(D.is_make(Some{x0})), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, w),
  +he: {List.get(&2, G.Part, S.h_parts(e), k) == part : Maybe<&2, G.Part>}, +go: M.Yes(Mo.taker(part, List.get(&2, G.Cell, G.cells_of(w), k), dir, f, item)), h: Melted(xs, k)) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{Some{k}, dir, f, part}, item, t, w)):
  (+fresh, h1) = h
  (+did, h2) = h1
  (+out, h3) = h2
  (+g, h4) = h3
  (+held, h5) = h4
  (+steps, h6) = h5
  (+rest, +gx) = h6
  fires_found(e, v, xs, i, x0, item, m, n, top, own, extra, w, t, k, dir, f, part, fresh, did, out, g, held, steps, rest, fr, g0, no, gx, st, ou, fu, he, go,
    Fi.found(e, v, xs, w, k, C.Make{fresh, did, out, g, held, steps, rest}, gx, st))

def stand_kinds(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +st: Pu.Stand(e, v, xs, w)) -> S.Kinds(e, xs):
  S.b_kinds(e, xs, G.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st))

def fires_door(to: Maybe<&2, Nat>, +e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: G.Work, +t: B.Tick, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, G.Part>,
  +fr: Free(Sp.r_mk(S.h_r(e))), +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +no: M.No(D.is_make(Some{x0})), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, w),
  +he: {G.part_at(S.h_parts(e), to) == part : Maybe<&2, G.Part>}, +go: M.Yes(Mo.taker(part, G.cell_at(G.cells_of(w), to), dir, f, item)), +me: M.Yes(D.make_at(S.p_kinds(S.h_p(e)), to))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{to, dir, f, part}, item, t, w)):
  match to:
    case None{}:
      Empty.absurd(Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{None{}, dir, f, part}, item, t, w)), M.clash(me))
    case Some{+k}:
      fires_melted(e, v, xs, i, x0, item, m, n, top, own, extra, w, t, k, dir, f, part, fr, g0, no, st, ou, fu, he, go,
        melted(xs, k, (%Equal.sym(+List<C.Spot>, In.kinds_of(xs), S.p_kinds(S.h_p(e)), stand_kinds(e, v, xs, w, st)) : M.Yes(D.is_make(List.get(&2, C.Spot, _, k)))
          me)))

# A door that takes is not dead.
def not_dead(d: Bool, +o: Bool, +h: M.Yes(d || o), no: {d == True{} : Bool} -> Empty) -> M.Yes(o):
  match d:
    case True{}:
      Empty.absurd(M.Yes(o), no({==}))
    case False{}:
      h

def door_in(+e: Mo.Door, +parts: +List<G.Part>, +cells: +List<G.Cell>, +ds: +List<G.Cell>, +item: Nat, +fl: Mo.Flipped(parts, cells, ds), +re: Mo.Real(parts, [e]), +tk: M.Yes(Mo.takes(cells, item, e))) -> M.Yes(Mo.takes(ds, item, e)):
  %Mo.takes_same(e, parts, cells, ds, item, fl, re) : M.Yes(_)
  tk

def fires_new(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: G.Work, +ds: +List<G.Cell>, +t: B.Tick, d: Mo.Door,
  +fr: Free(Sp.r_mk(S.h_r(e))), +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +no: M.No(D.is_make(Some{x0})), +st: Pu.Stand(e, v, xs, Mo.recell(w, ds)), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, Mo.recell(w, ds)),
  +re: Mo.Real(S.h_parts(e), [d]), +tk: M.Yes(Mo.takes(G.cells_of(Mo.recell(w, ds)), item, d)), +pa: M.Yes(D.passes(D.Makes{S.p_kinds(S.h_p(e)), True{}}, d))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(d, item, t, Mo.recell(w, ds))):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      +o = {M.fst(Mo.Here(S.h_parts(e), to, part), Unit, re) : Mo.Here(S.h_parts(e), to, part)}
      +he = {M.fst({G.part_at(S.h_parts(e), to) == part : Maybe<&2, G.Part>}, M.Yes(Mo.plain(part)), o) : {G.part_at(S.h_parts(e), to) == part : Maybe<&2, G.Part>}}
      fires_door(to, e, v, xs, i, x0, item, m, n, top, own, extra, Mo.recell(w, ds), t, dir, f, part, fr, g0, no, st, ou, fu, he, tk,
        M.right(D.is_oven(part), D.make_at(S.p_kinds(S.h_p(e)), to),
          not_dead(D.dead_part(part, dir, f, True{}), D.is_oven(part) && D.make_at(S.p_kinds(S.h_p(e)), to), pa,
            q => A.true_false(Equal.trans(Bool, True{}, Mo.taker(part, G.cell_at(G.cells_of(Mo.recell(w, ds)), to), dir, f, item), False{}, Equal.sym(Bool, Mo.taker(part, G.cell_at(G.cells_of(Mo.recell(w, ds)), to), dir, f, item), True{}, tk), Sh.dead_used(part, G.cell_at(G.cells_of(Mo.recell(w, ds)), to), dir, f, item, q))))))

def in_both(+q: D.Test, +parts: +List<G.Part>, es: +List<Mo.Door>, +d: Mo.Door, +re: Mo.Real(parts, es), +ev: M.Yes(D.every(q, es)), in: Mo.In(d, es)) -> M.Both(Mo.Real(parts, [d]), M.Yes(D.passes(q, d))):
  match es:
    case Nil{}:
      Empty.absurd(M.Both(Mo.Real(parts, [d]), M.Yes(D.passes(q, d))), in)
    case Con{+x, +r}:
      match in:
        case Inl{y}:
          %y : M.Both(Mo.Real(parts, [_]), M.Yes(D.passes(q, _)))
          (Mo.real_head(parts, x, r, re), M.left(D.passes(q, x), D.every(q, r), ev))
        case Inr{j}:
          in_both(q, parts, r, d, Mo.real_tail(parts, x, r, re), M.right(D.passes(q, x), D.every(q, r), ev), j)

def goes_go(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: G.Work, +ds: +List<G.Cell>, +t: B.Tick, +es: +List<Mo.Door>, +out: G.Work, +d: Mo.Door,
  +fr: Free(Sp.r_mk(S.h_r(e))), +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +no: M.No(D.is_make(Some{x0})), +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, own, extra), +fu: Pu.Fuel(n, top, w),
  +re: Mo.Real(S.h_parts(e), es), +ev: M.Yes(D.every(D.Makes{S.p_kinds(S.h_p(e)), True{}}, es)), +fl: Mo.Flipped(S.h_parts(e), G.cells_of(w), ds), +tk: M.Yes(Mo.takes(G.cells_of(w), item, d)), +eq: {out == Mo.land(d, item, t, Mo.recell(w, ds)) : G.Work},
  both: M.Both(Mo.Real(S.h_parts(e), [d]), M.Yes(D.passes(D.Makes{S.p_kinds(S.h_p(e)), True{}}, d)))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, out):
  (+r1, +pa) = both
  %Equal.sym(G.Work, out, Mo.land(d, item, t, Mo.recell(w, ds)), eq) : Fires(e, v, xs, i, x0, item, m, n, top, own, extra, _)
  fires_new(e, v, xs, i, x0, item, m, n, top, own, extra, w, ds, t, d, fr, g0, no, Fu.stand_flip(e, v, xs, w, ds, fl, st), ou, Fu.fuel_flip(n, top, S.h_parts(e), w, ds, fl, fu), r1,
    (%Equal.sym(+List<G.Cell>, G.cells_of(Mo.recell(w, ds)), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, item, d))
      door_in(d, S.h_parts(e), G.cells_of(w), ds, item, fl, r1, tk)), pa)

# Whatever door the item takes.
law goes_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<C.Spot>
  for +i: Nat
  for +x0: C.Spot
  for +item: Nat
  for +m: Nat
  for +n: Nat
  for +top: Nat
  for +own: Nat
  for +extra: Nat
  for +w: G.Work
  for +t: B.Tick
  for +es: +List<Mo.Door>
  for +out: G.Work
  for +fr: Free(Sp.r_mk(S.h_r(e)))
  for +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}
  for +no: M.No(D.is_make(Some{x0}))
  for +st: Pu.Stand(e, v, xs, w)
  for +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, own, extra)
  for +fu: Pu.Fuel(n, top, w)
  for +re: Mo.Real(S.h_parts(e), es)
  for +ev: M.Yes(D.every(D.Makes{S.p_kinds(S.h_p(e)), True{}}, es))
  for l: Mo.Landing(S.h_parts(e), t, item, es, w, out)
  Fires(e, v, xs, i, x0, item, m, n, top, own, extra, out)

def goes_is(e, v, xs, i, x0, item, m, n, top, own, extra, w, t, es, out, fr, g0, no, st, ou, fu, re, ev, l):
  (+ds, l1) = l
  (+d, l2) = l1
  (+fl, l3) = l2
  (in, l4) = l3
  (tk, eq) = l4
  goes_go(e, v, xs, i, x0, item, m, n, top, own, extra, w, ds, t, es, out, d, fr, g0, no, st, ou, fu, re, ev, fl, tk, eq,
    in_both(D.Makes{S.p_kinds(S.h_p(e)), True{}}, S.h_parts(e), es, d, re, ev, in))
