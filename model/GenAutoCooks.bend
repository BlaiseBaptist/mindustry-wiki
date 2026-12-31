import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenAutoCert.bend as C
import ./GenAutoClock.bend as Ck
import ./GenAutoCount.bend as Co
import ./GenAutoCraft.bend as Cr
import ./GenAutoDoor.bend as D
import ./GenAutoEnd.bend as Ed
import ./GenAutoFire.bend as Fi
import ./GenAutoGives.bend as Gv
import ./GenAutoGoes.bend as Go
import ./GenAutoInv.bend as In
import ./GenAutoMeal.bend as Ml
import ./GenAutoMelt.bend as Me
import ./GenAutoOpen.bend as Op
import ./GenAutoOutlet.bend as Ou
import ./GenAutoOven.bend as Ov
import ./GenAutoPay.bend as Pa
import ./GenAutoPut.bend as Pu
import ./GenAutoRead.bend as Rd
import ./GenAutoSell.bend as Sl
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenAutoStow.bend as Sw
import ./GenAutoTally.bend as Ta
import ./GenBlocks.bend as G
import ./GenMoves.bend as Mo
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The whole turn of a maker of any recipe: its clock and what it hands over.

# ---- What is known of it, and what is left ----

def Site(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<C.Spot>, +did0: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: G.Part, +c0: G.Cell, +clock: U32, +fire: Bool, +ready: Bool) -> Data:
  +mk = {Sp.r_mk(S.h_r(e)) : G.Maker}
  M.Both(M.Both(M.Both(Gv.Fixed(Gv.Owner{e, t, i, near, xs, C.Make{True{}, did0, o, g, held, steps, rest}, G.makes_of(Sp.r_mk(S.h_r(e))), Sp.r_m(S.h_r(e)), o, g, quick, side, z, n0, top, had}), Cr.Keen(S.h_r(e))), M.Both(M.Yes(D.some_way(near, D.Opens{o, side}, S.h_parts(e), i, G.makes_of(mk))), M.Yes(B.has_nat(S.p_outs(S.h_p(e)), o)))),
    M.Both(M.Both({List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, M.Both({p == Sp.oven_part(Sp.r_t(S.h_r(e)), mk, p) : G.Part}, {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>})),
      M.Both(M.Both(M.Yes(Sp.is_craft(c0)), {clock == Sp.clock_of(c0) : U32}), M.Both(M.Both(Sp.Room(held, G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk)), Sp.Timed(Sp.r_t(S.h_r(e)), mk, Sp.r_late(S.h_r(e)), steps, clock)),
        M.Both(M.Both({Nat.add(steps, rest) == G.ticks_of(mk) : Nat}, {did0 == False{} : Bool}), {fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool})))))

# d: it worked, w2: how much.
def Fed(+e: S.Hall, +ready: Bool, +xs: +List<C.Spot>, +n0: Nat, +top: Nat, +had: Nat, +out: G.Work) -> Data:
  Sigma<&2, &2, +List<C.Spot>, +zs => M.Both(Pu.Stand(e, None{}, zs, out), M.Both(Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), zs, 0n, 0n), M.Both(M.Both(Pu.Fuel(2n+n0, 1n+top, out), T.Le(had, Sl.sold_of(out))),
    Sigma<&2, &2, Bool, +d => Sigma<&2, &2, Nat, +w2 => Ml.Eaten(S.h_r(e), ready, xs, zs, d, w2)>>)))>

# ---- Its outlet at the end ----

def op_some(n: Nat, +s: Nat, +le: T.Le(1n, n), h: St.OneOf({n == 0n : Nat}, T.Le(1n, s))) -> T.Le(1n, s):
  match n h:
    case n Inr{x}:
      x
    case 0n Inl{x}:
      Empty.absurd(T.Le(1n, s), A.false_true(le))
    case 1n++j Inl{x}:
      Empty.absurd(T.Le(1n, s), A.false_true(A.le_of_eq(1n+j, 0n, x)))

def why_of(fire: Bool, +x: Ov.Oven, +n: Nat, +h: +List<Nat>, +w: G.Work, r: Ov.Rests(fire, x, n, h, w)) -> St.OneOf({fire == False{} : Bool}, Ov.Over(x, n, h, w)):
  match fire:
    case True{}:
      Inr{r}
    case False{}:
      Inl{{==}}

def quiet_is(+e: S.Hall, +i: Nat, +ys: +List<C.Spot>, +w: G.Work, +near: +List<B.Way>, +o: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +t: B.Tick, +fire: Bool, +h: +List<Nat>, +n: Nat, +so: M.Yes(Sw.sort_of(List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), o), quick, side)),
  +som: M.Yes(D.some_way(near, D.Opens{o, side}, S.h_parts(e), i, G.makes_of(Sp.r_mk(S.h_r(e))))), +hf: {fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}, +st: Pu.Stand(e, Some{i}, ys, w), +op: St.OneOf({n == 0n : Nat}, T.Le(1n, Ta.open_in(ys, o))),
  why: St.OneOf({fire == False{} : Bool}, Ov.Over(Ov.Oven{S.h_parts(e), t, i, near, Sp.r_mk(S.h_r(e))}, n, h, w))) -> Ou.Quiet(Ta.made(Sp.r_mk(S.h_r(e)), h), Ta.open_in(ys, o)):
  match why:
    case Inl{+no}:
      Inr{Me.idle_open(e, Some{i}, ys, w, o, quick, side, fire, hf, no, st, Sw.drained(ys, o, quick, side, (%Equal.sym(+List<C.Spot>, In.kinds_of(ys), S.p_kinds(S.h_p(e)), Go.stand_kinds(e, Some{i}, ys, w, st)) : M.Yes(Sw.sort_of(List.get(&2, C.Spot, _, o), quick, side))
        so)))}
    case Inr{Inl{+le}}:
      Inr{op_some(n, Ta.open_in(ys, o), le, op)}
    case Inr{Inr{Inl{+x}}}:
      Inl{x}
    case Inr{Inr{Inr{+dry}}}:
      Inr{Op.open_is(e, Some{i}, ys, w, i, o, quick, side, z, gears, near, st, so, som, dry)}

# ---- The numbers ----

# m2: the goal's items left, n: those handed over.
def made_num(+m2: Nat, +n: Nat, +b: Nat, +more: Nat, +made: Nat, +e: {Nat.add(m2, n) == Nat.add(b, more) : Nat}, +f: {b == made : Nat}) -> {Nat.add(m2, n) == Nat.add(made, more) : Nat}:
  %f : {Nat.add(m2, n) == Nat.add(_, more) : Nat}
  e

def times(+k: Nat, +m2: Nat, +n: Nat, +made: Nat, +more: Nat, +e: {Nat.add(m2, n) == Nat.add(made, more) : Nat}) -> {Nat.add(Nat.mul(k, m2), Nat.mul(k, n)) == Nat.add(Nat.mul(k, made), Nat.mul(k, more)) : Nat}:
  %A.mul_add(k, m2, n) : {_ == Nat.add(Nat.mul(k, made), Nat.mul(k, more)) : Nat}
  %A.mul_add(k, made, more) : {Nat.mul(k, Nat.add(m2, n)) == _ : Nat}
  Equal.cong(Nat, Nat, z => Nat.mul(k, z), Nat.add(m2, n), Nat.add(made, more), e)

def pay_num(+k: Nat, +c: Nat, +m2: Nat, +n: Nat, +made: Nat, +more: Nat, +cs: Nat, +cs2: Nat, +e: {Nat.add(m2, n) == Nat.add(made, more) : Nat}, +h: T.Le(Nat.add(Nat.mul(k, more), cs2), Nat.add(c, cs))) -> T.Le(Nat.add(Nat.add(Nat.mul(k, m2), cs2), Nat.mul(k, n)), Nat.add(c, Nat.add(Nat.mul(k, made), cs))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{1n}}, T.Plus{T.V{6n}, T.Plus{T.V{2n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{3n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{4n}}}],
    [Nat.mul(k, m2), Nat.mul(k, n), Nat.mul(k, made), Nat.mul(k, more), cs, cs2, c], (A.le_of_eq(Nat.add(Nat.mul(k, m2), Nat.mul(k, n)), Nat.add(Nat.mul(k, made), Nat.mul(k, more)), times(k, m2, n, made, more, e)), (h, Unit{})), {==})

def honest_num(late: Nat, +t: Nat, +m2: Nat, +n: Nat, +made: Nat, +more: Nat, +cs: Nat, +cw: Nat, +cs2: Nat, +e: {Nat.add(m2, n) == Nat.add(made, more) : Nat}, +h: Ml.Honest(late, Nat.add(cs, cw), Nat.add(Nat.mul(t, more), cs2))) -> Ml.Honest(late, Nat.add(Nat.add(Nat.mul(t, made), cs), cw), Nat.add(Nat.add(Nat.mul(t, m2), cs2), Nat.mul(t, n))):
  match late:
    case 1n++l:
      Unit{}
    case 0n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{4n}}, T.V{6n}}, T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{1n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}, T.Claim{T.Plus{T.V{4n}, T.V{6n}}, T.Plus{T.V{3n}, T.V{5n}}}],
        [Nat.mul(t, m2), Nat.mul(t, n), Nat.mul(t, made), Nat.mul(t, more), cs, cs2, cw], (A.le_of_eq(Nat.add(Nat.mul(t, made), Nat.mul(t, more)), Nat.add(Nat.mul(t, m2), Nat.mul(t, n)), Equal.sym(Nat, Nat.add(Nat.mul(t, m2), Nat.mul(t, n)), Nat.add(Nat.mul(t, made), Nat.mul(t, more)), times(t, m2, n, made, more, e))), (h, Unit{})), {==})

# ---- The list at the end ----

def woken(+i: Nat, +x: C.Spot, +c: G.Cell, +todo: +List<Nat>, +done: +List<Nat>, +fx: {Sp.fresh_of(x) == True{} : Bool}, h: Sp.Queue(i, x, c, todo, done)) -> {G.cell_asleep(c) == False{} : Bool}:
  (a, r) = h
  (b, d) = r
  %fx : {Bool.and(_, G.cell_asleep(c)) == False{} : Bool}
  d

def fuel_up(+k: Nat, +n: Nat, +top: Nat, w: G.Work, +le: T.Le(k, n), h: Pu.Fuel(k, top, w)) -> Pu.Fuel(n, top, w):
  match w:
    case G.Work{+cells, +done, +todo, sold, wrong, lost}:
      (a, c) = h
      (A.le_trans(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, In.naps(cells))), k, n, a, le), c)

def fuel_two(+n: Nat, +top: Nat, x: Maybe<&2, C.Spot>, +w: G.Work, h: Sw.Room(n, top, x, w)) -> Pu.Fuel(2n+n, top, w):
  match h:
    case Inl{a}:
      fuel_up(n, 2n+n, top, w, A.le_add_l(2n, n), a)
    case Inr{a}:
      (b, c) = a
      fuel_up(1n+n, 2n+n, top, w, A.le_add_l(1n, 1n+n), c)

# The old cell at i was awake.
law stands_go:
  for +e: S.Hall
  for +i: Nat
  for +ys: +List<C.Spot>
  for +w: G.Work
  for +x: C.Spot
  for +y: C.Spot
  for +p: G.Part
  for +c0: G.Cell
  for +mk: G.Maker
  for +h: +List<Nat>
  for +q: U32
  for +turn2: Nat
  for +n0: Nat
  for +top: Nat
  for +had: Nat
  for +get: {List.get(&2, C.Spot, ys, i) == Some{x} : Maybe<&2, C.Spot>}
  for +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}
  for +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}
  for +pl: M.Yes(Mo.plain(Some{p}))
  for +same: {In.kind(x) == In.kind(y) : C.Spot}
  for +lx: M.Yes(Sp.live(x))
  for +ly: M.Yes(Sp.live(y))
  for +fx: {Sp.fresh_of(x) == True{} : Bool}
  for +fy: {Sp.fresh_of(y) == False{} : Bool}
  for +fit: Sp.Fit(S.h_r(e), p, y, G.Craft{mk, h, q, turn2}, c0)
  for +st: Pu.Stand(e, Some{i}, ys, w)
  for +fu: Pu.Fuel(2n+n0, top, w)
  for +hv: T.Le(had, Sl.sold_of(w))
  for +c: G.Cell
  for +g2: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}
  for +q1: Sp.Queue(i, x, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))
  M.Both(Pu.Stand(e, None{}, List.set(&2, C.Spot, ys, i, y), G.settle(i, G.Moved{G.Craft{mk, h, q, turn2}, w})), M.Both(Pu.Fuel(2n+n0, 1n+top, G.settle(i, G.Moved{G.Craft{mk, h, q, turn2}, w})), T.Le(had, Sl.sold_of(G.settle(i, G.Moved{G.Craft{mk, h, q, turn2}, w})))))

def stands_go(e, i, ys, w, x, y, p, c0, mk, h, q, turn2, n0, top, had, get, gp, go, pl, same, lx, ly, fx, fy, fit, st, fu, hv, c, g2, q1):
  (Ed.stand_end(e, ys, w, i, p, c, c0, x, y, G.Craft{mk, h, q, turn2}, get, gp, go, pl, same, lx, ly, fy, fit, q1, st),
    (Ed.fuel_end(2n+n0, top, w, i, c, G.Craft{mk, h, q, turn2}, g2, woken(i, x, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), fx, q1), fu),
      (%Equal.sym(Nat, Sl.sold_of(G.settle(i, G.Moved{G.Craft{mk, h, q, turn2}, w})), Sl.sold_of(w), Sl.sold_settle(False{}, G.Craft{mk, h, q, turn2}, i, w)) : T.Le(had, _)
        hv)))

law stands_end:
  for +e: S.Hall
  for +i: Nat
  for +ys: +List<C.Spot>
  for +w: G.Work
  for +x: C.Spot
  for +y: C.Spot
  for +p: G.Part
  for +c0: G.Cell
  for +mk: G.Maker
  for +h: +List<Nat>
  for +q: U32
  for +turn2: Nat
  for +n0: Nat
  for +top: Nat
  for +had: Nat
  for +get: {List.get(&2, C.Spot, ys, i) == Some{x} : Maybe<&2, C.Spot>}
  for +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}
  for +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}
  for +pl: M.Yes(Mo.plain(Some{p}))
  for +same: {In.kind(x) == In.kind(y) : C.Spot}
  for +lx: M.Yes(Sp.live(x))
  for +ly: M.Yes(Sp.live(y))
  for +fx: {Sp.fresh_of(x) == True{} : Bool}
  for +fy: {Sp.fresh_of(y) == False{} : Bool}
  for +fit: Sp.Fit(S.h_r(e), p, y, G.Craft{mk, h, q, turn2}, c0)
  for +st: Pu.Stand(e, Some{i}, ys, w)
  for +fu: Pu.Fuel(2n+n0, top, w)
  for +hv: T.Le(had, Sl.sold_of(w))
  for fo: Rd.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, x, S.h_parts(e), G.cells_of(w), S.h_olds(e))
  M.Both(Pu.Stand(e, None{}, List.set(&2, C.Spot, ys, i, y), G.settle(i, G.Moved{G.Craft{mk, h, q, turn2}, w})), M.Both(Pu.Fuel(2n+n0, 1n+top, G.settle(i, G.Moved{G.Craft{mk, h, q, turn2}, w})), T.Le(had, Sl.sold_of(G.settle(i, G.Moved{G.Craft{mk, h, q, turn2}, w})))))

def stands_end(e, i, ys, w, x, y, p, c0, mk, h, q, turn2, n0, top, had, get, gp, go, pl, same, lx, ly, fx, fy, fit, st, fu, hv, fo):
  (+p1, r1) = fo
  (+c, r2) = r1
  (+c1, r3) = r2
  (gl, r4) = r3
  (g1, g23) = gl
  (g2, g3) = g23
  (fit1, q1) = r4
  stands_go(e, i, ys, w, x, y, p, c0, mk, h, q, turn2, n0, top, had, get, gp, go, pl, same, lx, ly, fx, fy, fit, st, fu, hv, c, g2, q1)

# ---- After its clock and its offers ----

def fed_put(+e: S.Hall, +ready: Bool, +xs: +List<C.Spot>, +n0: Nat, +top: Nat, +had: Nat, +out: G.Work, +zs: +List<C.Spot>, +d: Bool, +w2: Nat, h: M.Both(Pu.Stand(e, None{}, zs, out), M.Both(Pu.Fuel(2n+n0, 1n+top, out), T.Le(had, Sl.sold_of(out)))), ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), zs, 0n, 0n), ea: Ml.Eaten(S.h_r(e), ready, xs, zs, d, w2)) -> Fed(e, ready, xs, n0, top, had, out):
  (st, fh) = h
  (zs, (st, (ou, (fh, (d, (w2, ea))))))

def room_base(+mk: G.Maker, +held: +List<Nat>, +base: +List<Nat>, +rest: Nat, +rest2: Nat, +w2: Nat, +h: Sp.Room(held, G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk)), f: Ml.Fare(mk, held, base, rest, rest2, w2)) -> Sp.Room(base, G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk)):
  match f:
    case Inl{x}:
      (a, b) = x
      %Equal.sym(+List<Nat>, base, held, a) : Sp.Room(_, G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk))
      h
    case Inr{x}:
      (a, b) = x
      (+a1, a2) = a
      %Equal.sym(+List<Nat>, base, G.paid(held, G.needs_of(mk)), a1) : Sp.Room(_, G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk))
      Ml.room_paid(held, G.needs_of(mk), G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk), h)

law cooks_did:
  for +e: S.Hall
  for +t: B.Tick
  for +i: Nat
  for +near: +List<B.Way>
  for +xs: +List<C.Spot>
  for +did0: Bool
  for +o: Nat
  for +g: Nat
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +quick: Bool
  for +side: Bool
  for +z: Pu.Sizes
  for +n0: Nat
  for +top: Nat
  for +had: Nat
  for +p: G.Part
  for +c0: G.Cell
  for +clock: U32
  for +fire: Bool
  for +ready: Bool
  for +w: G.Work
  for +n: Nat
  for +h: +List<Nat>
  for +turn2: Nat
  for +base: +List<Nat>
  for +more: Nat
  for +q: U32
  for +d: Bool
  for +steps2: Nat
  for +rest2: Nat
  for +w2: Nat
  for +site: Site(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready)
  for +be: Cr.Beaten(S.h_r(e), ready, held, steps, rest, clock, base, more, q, d, steps2, rest2, w2)
  for +hv: T.Le(had, Sl.sold_of(w))
  for +ys: +List<C.Spot>
  for +now: Gv.Now(Gv.Owner{e, t, i, near, xs, C.Make{True{}, did0, o, g, held, steps, rest}, G.makes_of(Sp.r_mk(S.h_r(e))), Sp.r_m(S.h_r(e)), o, g, quick, side, z, n0, top, had}, n, w, ys)
  for +gn: Ov.Gone(Ov.Oven{S.h_parts(e), t, i, near, Sp.r_mk(S.h_r(e))}, base, more, n, h)
  for why: St.OneOf({fire == False{} : Bool}, Ov.Over(Ov.Oven{S.h_parts(e), t, i, near, Sp.r_mk(S.h_r(e))}, n, h, w))
  Fed(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Craft{Sp.r_mk(S.h_r(e)), h, q, turn2}, w}))

def cooks_did(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, w, n, h, turn2, base, more, q, d, steps2, rest2, w2, site, be, hv, ys, now, gn, why):
  (s1, s2) = site
  (s3, s4) = s1
  (fx, ke) = s3
  (f1, f2) = fx
  (me, gs) = f1
  (f3, f4) = f2
  (+so, gears) = f3
  (som, inn) = s4
  (s5, s6) = s2
  (+gp, s7) = s5
  (+ep, go) = s7
  (s8, s9) = s6
  (ic, ck) = s8
  (s10, s11) = s9
  (+room, ti0) = s10
  (s12, hf) = s11
  (su0, old) = s12
  (b1, b2) = be
  (+fa, bm) = b1
  (b3, b4) = b2
  (ti, mv) = b3
  (su, b5) = b4
  (+pay, b6) = b5
  (+ho, b7) = b6
  (dw, stall) = b7
  (+st, n1) = now
  (+sum, n2) = n1
  (+get, n3) = n2
  (+op, n4) = n3
  (+ou, ro) = n4
  (+sm, cn) = gn
  +mk = {Sp.r_mk(S.h_r(e)) : G.Maker}
  +en = {made_num(Ta.made(mk, h), n, Ta.made(mk, base), more, Ta.made(mk, held), cn, bm) : {Nat.add(Ta.made(mk, h), n) == Nat.add(Ta.made(mk, held), more) : Nat}}
  +x = {C.Make{True{}, did0, o, g, held, steps, rest} : C.Spot}
  +y = {C.Make{False{}, d, o, g, h, steps2, rest2} : C.Spot}
  +t2 = {G.ticks_of(mk) : Nat}
  +c = {G.count_of(mk) : Nat}
  +goal = {G.makes_of(mk) : Nat}
  fed_put(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Craft{Sp.r_mk(S.h_r(e)), h, q, turn2}, w}), List.set(&2, C.Spot, ys, i, y), d, w2,
    stands_end(e, i, ys, w, x, y, p, c0, mk, h, q, turn2, n0, top, had, get, gp, go, Fi.oven_plain(Sp.r_t(S.h_r(e)), mk, p, ep), {==}, {==}, {==}, {==}, {==},
      (ep, ({==}, (Ml.room_same(base, h, G.needs_of(mk), goal, 0n, goal, G.cap_of(mk), A.add_zero(goal), sm, room_base(mk, held, base, rest, rest2, w2, room, fa)), (ti, (su, ((ic, (%ck : {q == Sp.moved(d, Sp.r_t(S.h_r(e)), mk, _) : U32}
        mv)), {==})))))),
      st, fuel_two(n0, top, List.get(&2, C.Spot, ys, o), w, ro), hv, Fi.found(e, Some{i}, ys, w, i, x, get, st)),
    Ou.outlets_end(mk, Sp.r_short(S.h_r(e)), S.p_outs(S.h_p(e)), ys, i, n, did0, d, o, g, held, steps, rest, h, steps2, rest2, get,
      pay_num(C.pace(Sp.r_mk(S.h_r(e)), Sp.r_short(S.h_r(e))), c, Ta.made(mk, h), n, Ta.made(mk, held), more, Nat.mul(c, steps), Nat.mul(c, steps2), en, pay),
      quiet_is(e, i, ys, w, near, o, quick, side, z, gears, t, fire, h, n, so, som, hf, st, op, why), ou),
    Ml.eaten_is(S.h_r(e), ready, xs, ys, i, did0, d, o, g, held, steps, rest, base, h, steps2, rest2, w2, n, get, old, room, sm, fa, sum,
      honest_num(Sp.r_late(S.h_r(e)), t2, Ta.made(mk, h), n, Ta.made(mk, held), more, Nat.mul(c, steps), Nat.mul(c, w2), Nat.mul(c, steps2), en, ho), dw, stall))

# ---- From the update to the facts ----

def Keeps(u: Gv.Owner, n: Nat, w: G.Work) -> Data:
  Gv.Gives(u, n, w)

def pass_is(+u: Gv.Owner, +n: Nat, +w: G.Work, +v: G.Work, +h: Gv.Gives(u, n, w), l: Ov.Sends(Gv.oven(u), w, v)) -> Gv.Gives(u, 1n+n, v):
  Gv.gives_pass(u, n, w, v, h, l)

def cooks_done(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<C.Spot>, +did0: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: G.Part, +c0: G.Cell, +clock: U32, +fire: Bool, +ready: Bool, +base: +List<Nat>, +more: Nat, +q: U32, +d: Bool, +steps2: Nat, +rest2: Nat, +w2: Nat, +site: Site(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready), +be: Cr.Beaten(S.h_r(e), ready, held, steps, rest, clock, base, more, q, d, steps2, rest2, w2), r: G.Moved, x: Ov.Done(~Gv.Owner, ~Keeps, ~Gv.oven, Gv.Owner{e, t, i, near, xs, C.Make{True{}, did0, o, g, held, steps, rest}, G.makes_of(Sp.r_mk(S.h_r(e))), Sp.r_m(S.h_r(e)), o, g, quick, side, z, n0, top, had}, fire, base, more, q, r)) -> Fed(e, ready, xs, n0, top, had, G.settle(i, r)):
  match r x:
    case G.Moved{G.Craft{+k, +h, +p2, +turn2}, +w} y:
      (+ek, x1) = y
      (+ep, x2) = x1
      (+n, x3) = x2
      (gi, x4) = x3
      (fh, gr) = gi
      (fx, hv) = fh
      (+ys, now) = gr
      (gn, re) = x4
      %Equal.sym(G.Maker, k, Sp.r_mk(S.h_r(e)), ek) : Fed(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Craft{_, h, p2, turn2}, w}))
      %Equal.sym(U32, p2, q, ep) : Fed(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Craft{Sp.r_mk(S.h_r(e)), h, _, turn2}, w}))
      cooks_did(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, w, n, h, turn2, base, more, q, d, steps2, rest2, w2, site, be, hv, ys, now, gn, why_of(fire, Ov.Oven{S.h_parts(e), t, i, near, Sp.r_mk(S.h_r(e))}, n, h, w, re))
    case G.Moved{G.Belt{+y0, +y1, +y2}, +w} y:
      Empty.absurd(Fed(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Belt{y0, y1, y2}, w})), y)
    case G.Moved{G.Held{+y0, +y1, +y2, +y3, +y4}, +w} y:
      Empty.absurd(Fed(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Held{y0, y1, y2, y3, y4}, w})), y)
    case G.Moved{G.Lanes{+y0, +y1, +y2, +y3, +y4}, +w} y:
      Empty.absurd(Fed(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Lanes{y0, y1, y2, y3, y4}, w})), y)
    case G.Moved{G.Stock{+y0, +y1, +y2, +y3, +y4, +y5}, +w} y:
      Empty.absurd(Fed(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Stock{y0, y1, y2, y3, y4, y5}, w})), y)
    case G.Moved{G.Flips{+y0, +y1, +y2, +y3}, +w} y:
      Empty.absurd(Fed(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Flips{y0, y1, y2, y3}, w})), y)
    case G.Moved{G.Lift{+y0, +y1, +y2}, +w} y:
      Empty.absurd(Fed(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Lift{y0, y1, y2}, w})), y)
    case G.Moved{G.Tray{+y0, +y1, +y2, +y3, +y4, +y5}, +w} y:
      Empty.absurd(Fed(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Tray{y0, y1, y2, y3, y4, y5}, w})), y)
    case G.Moved{G.Still{}, +w} y:
      Empty.absurd(Fed(e, ready, xs, n0, top, had, G.settle(i, G.Moved{G.Still{}, w})), y)

# ---- The update ----

def keen_in(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<C.Spot>, +did0: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: G.Part, +c0: G.Cell, +clock: U32, +fire: Bool, +ready: Bool, h: Site(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready)) -> Cr.Keen(S.h_r(e)):
  (a, b) = h
  (c, d) = a
  (f, k) = c
  k

def fixed_in(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<C.Spot>, +did0: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: G.Part, +c0: G.Cell, +clock: U32, +fire: Bool, +ready: Bool, h: Site(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready)) -> Gv.Fixed(Gv.Owner{e, t, i, near, xs, C.Make{True{}, did0, o, g, held, steps, rest}, G.makes_of(Sp.r_mk(S.h_r(e))), Sp.r_m(S.h_r(e)), o, g, quick, side, z, n0, top, had}):
  (a, b) = h
  (c, d) = a
  (f, k) = c
  f

def room_in(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<C.Spot>, +did0: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: G.Part, +c0: G.Cell, +clock: U32, +fire: Bool, +ready: Bool, h: Site(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready)) -> Sp.Room(held, G.needs_of(Sp.r_mk(S.h_r(e))), 0n, G.makes_of(Sp.r_mk(S.h_r(e))), G.cap_of(Sp.r_mk(S.h_r(e)))):
  (a, b) = h
  (c, d) = b
  (f, k) = d
  (l, m) = k
  (u, v) = l
  u

def timed_in(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<C.Spot>, +did0: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: G.Part, +c0: G.Cell, +clock: U32, +fire: Bool, +ready: Bool, h: Site(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready)) -> Sp.Timed(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), Sp.r_late(S.h_r(e)), steps, clock):
  (a, b) = h
  (c, d) = b
  (f, k) = d
  (l, m) = k
  (u, v) = l
  v

def sum_in(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<C.Spot>, +did0: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: G.Part, +c0: G.Cell, +clock: U32, +fire: Bool, +ready: Bool, h: Site(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready)) -> {Nat.add(steps, rest) == G.ticks_of(Sp.r_mk(S.h_r(e))) : Nat}:
  (a, b) = h
  (c, d) = b
  (f, k) = d
  (l, m) = k
  (u, v) = m
  (u1, u2) = u
  u1

def given_zero(+t: Nat, +g: Nat) -> {Pa.given(t, g, 0n) == 0n : Nat}:
  %Equal.sym(Nat, Nat.mul(t, 0n), 0n, A.mul_zero(t)) : {Nat.mul(Nat.mul(5n, g), _) == 0n : Nat}
  A.mul_zero(Nat.mul(5n, g))

def own_of(+e: S.Hall, +xs: +List<C.Spot>, +o: Nat, +g: Nat, +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n)) -> Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, Pa.given(Ta.pace_of(S.h_q(e)), g, 0n)):
  %Equal.sym(Nat, Pa.given(Ta.pace_of(S.h_q(e)), g, 0n), 0n, given_zero(Ta.pace_of(S.h_q(e)), g)) : Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, _)
  Me.own_zero(S.h_q(e), S.p_outs(S.h_p(e)), xs, o, ou)

def no_worth(+t: Nat, a: Co.Five) -> {a == Co.more_worth(Nat.mul(t, 0n), a) : Co.Five}:
  match a:
    case Co.Five{+h, +o, +y, +d, +w}:
      %Equal.sym(Nat, Nat.mul(t, 0n), 0n, A.mul_zero(t)) : {Co.Five{h, o, y, d, w} == Co.Five{h, o, y, d, Nat.add(w, _)} : Co.Five}
      %Equal.sym(Nat, Nat.add(w, 0n), w, A.add_zero(w)) : {Co.Five{h, o, y, d, w} == Co.Five{h, o, y, d, _} : Co.Five}
      {==}

# af: ready says it has what a craft needs.
def cooks_ran(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<C.Spot>, +did0: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: G.Part, +c0: G.Cell, +clock: U32, +fire: Bool, +ready: Bool, +site: Site(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready), +af: M.Yes(Bool.or(Bool.not(ready), G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))))), r: G.Moved, x: Ov.Ran(~Gv.Owner, ~Keeps, ~Gv.oven, Gv.Owner{e, t, i, near, xs, C.Make{True{}, did0, o, g, held, steps, rest}, G.makes_of(Sp.r_mk(S.h_r(e))), Sp.r_m(S.h_r(e)), o, g, quick, side, z, n0, top, had}, fire, ready, held, clock, Sp.gain(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), Sp.full(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), r)) -> Fed(e, ready, xs, n0, top, had, G.settle(i, r)):
  match x:
    case Inl{y}:
      (+no, dn) = y
      cooks_done(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, held, 0n, clock, False{}, steps, rest, 0n, site, Cr.stands(S.h_r(e), ready, held, steps, rest, clock, no, timed_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site), sum_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site)), r, dn)
    case Inr{Inl{y}}:
      (re, y1) = y
      (+lt, dn) = y1
      cooks_done(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, held, 0n, M.lower(Ck.next(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), clock), G.whole_of(Sp.r_mk(S.h_r(e)))), True{}, 1n+steps, Nat.sub(rest, 1n), 1n, site,
        Cr.went(S.h_r(e), ready, held, steps, rest, clock, Cr.clock_in(S.h_r(e), keen_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site)), sum_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site), Ck.goes(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), Sp.r_short(S.h_r(e)), Sp.r_late(S.h_r(e)), steps, clock, Cr.clock_in(S.h_r(e), keen_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site)), timed_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site), lt)), r, dn)
    case Inr{Inr{y}}:
      (+re, y1) = y
      (+no, dn) = y1
      cooks_done(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, G.paid(held, G.needs_of(Sp.r_mk(S.h_r(e)))), G.count_of(Sp.r_mk(S.h_r(e))), M.lower((Ck.next(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), clock) - Sp.full(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))) : U32), G.whole_of(Sp.r_mk(S.h_r(e)))), True{}, 0n, G.ticks_of(Sp.r_mk(S.h_r(e))), Cr.ends_work(Sp.r_late(S.h_r(e)), rest), site,
        Cr.ended(S.h_r(e), ready, held, steps, rest, clock, keen_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site), (%re : M.Yes(Bool.or(Bool.not(_), G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e))))))
            af), timed_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site), sum_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site), Ck.ends(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), Sp.r_short(S.h_r(e)), Sp.r_late(S.h_r(e)), steps, clock, Cr.clock_in(S.h_r(e), keen_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site)), timed_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site), no)), r, dn)

def goal_in(+r: Sp.Rule, h: Cr.Keen(r)) -> M.Both(M.Yes(Nat.is_lt(G.makes_of(Sp.r_mk(r)), M.len(G.needs_of(Sp.r_mk(r))))), T.Le(1n, G.count_of(Sp.r_mk(r)))):
  (a, b) = h
  (c, d) = b
  d

law cooks_is:
  for +e: S.Hall
  for +t: B.Tick
  for +i: Nat
  for +near: +List<B.Way>
  for +xs: +List<C.Spot>
  for +did0: Bool
  for +o: Nat
  for +g: Nat
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +quick: Bool
  for +side: Bool
  for +z: Pu.Sizes
  for +n0: Nat
  for +top: Nat
  for +had: Nat
  for +p: G.Part
  for +c0: G.Cell
  for +clock: U32
  for +fire: Bool
  for +ready: Bool
  for +turn: Nat
  for +w: G.Work
  for +site: Site(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready)
  for +af: M.Yes(Bool.or(Bool.not(ready), G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e))))))
  for +get: {List.get(&2, C.Spot, xs, i) == Some{C.Make{True{}, did0, o, g, held, steps, rest}} : Maybe<&2, C.Spot>}
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n0, top, w)
  for +hv: T.Le(had, Sl.sold_of(w))
  Fed(e, ready, xs, n0, top, had, G.settle(i, G.dump(fire, S.h_parts(e), t, i, near, G.cook(ready, Sp.r_mk(S.h_r(e)), held, clock, turn, Sp.gain(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), Sp.full(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), S.h_parts(e), t, i, near, w))))

def cooks_is(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, turn, w, site, af, get, st, ou, fu, hv):
  +mk = {Sp.r_mk(S.h_r(e)) : G.Maker}
  +kn = {goal_in(S.h_r(e), keen_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site)) : M.Both(M.Yes(Nat.is_lt(G.makes_of(mk), M.len(G.needs_of(mk)))), T.Le(1n, G.count_of(mk)))}
  +gl = {M.fst(M.Yes(Nat.is_lt(G.makes_of(mk), M.len(G.needs_of(mk)))), T.Le(1n, G.count_of(mk)), kn) : M.Yes(Nat.is_lt(G.makes_of(mk), M.len(G.needs_of(mk))))}
  +one = {M.snd(M.Yes(Nat.is_lt(G.makes_of(mk), M.len(G.needs_of(mk)))), T.Le(1n, G.count_of(mk)), kn) : T.Le(1n, G.count_of(mk))}
  +room = {room_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site) : Sp.Room(held, G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk))}
  cooks_ran(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site, af, G.dump(fire, S.h_parts(e), t, i, near, G.cook(ready, Sp.r_mk(S.h_r(e)), held, clock, turn, Sp.gain(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), Sp.full(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), S.h_parts(e), t, i, near, w)),
    Ov.update_is(~Gv.Owner, ~Keeps, ~Gv.oven, ~gv => gn => gw => gh => Gv.gives_valves(gv, gn, gw, gh), ~gv => gn => gw => gu => gh => gl2 => pass_is(gv, gn, gw, gu, gh, gl2), ready, Gv.Owner{e, t, i, near, xs, C.Make{True{}, did0, o, g, held, steps, rest}, G.makes_of(Sp.r_mk(S.h_r(e))), Sp.r_m(S.h_r(e)), o, g, quick, side, z, n0, top, had}, fire, Nat.sub(G.count_of(mk), 1n), Equal.sym(Nat, 1n+Nat.sub(G.count_of(mk), 1n), G.count_of(mk), A.add_sub_of_le(1n, G.count_of(mk), one)), held, clock, Sp.gain(Sp.r_t(S.h_r(e)), mk), Sp.full(Sp.r_t(S.h_r(e)), mk), turn, w,
      Ml.room_has(held, G.needs_of(mk), G.makes_of(mk), 0n, G.makes_of(mk), G.cap_of(mk), room, gl), Ml.room_has(G.paid(held, G.needs_of(mk)), G.needs_of(mk), G.makes_of(mk), 0n, G.makes_of(mk), G.cap_of(mk), Ml.room_paid(held, G.needs_of(mk), G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk), room), gl),
      ((fixed_in(e, t, i, near, xs, did0, o, g, held, steps, rest, quick, side, z, n0, top, had, p, c0, clock, fire, ready, site), hv), (xs, (st, (no_worth(G.ticks_of(mk), Co.five(S.h_q(e), xs, G.makes_of(mk), Sp.r_m(S.h_r(e)))), (get, (Inl{{==}}, (own_of(e, xs, o, g, ou), Inl{fu})))))))))
