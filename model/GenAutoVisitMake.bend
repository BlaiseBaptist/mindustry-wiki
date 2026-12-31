import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenAutoCert.bend as C
import ./GenAutoCooks.bend as Ck
import ./GenAutoCraft.bend as Cr
import ./GenAutoDoor.bend as D
import ./GenAutoFirm.bend as Fm
import ./GenAutoClock.bend as Cl
import ./GenAutoGoes.bend as Go
import ./GenAutoLevel.bend as Le
import ./GenAutoMeal.bend as Ml
import ./GenAutoMelt.bend as Me
import ./GenAutoPut.bend as Pu
import ./GenAutoScene.bend as Sc
import ./GenAutoSell.bend as Sl
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStow.bend as Sw
import ./GenAutoTally.bend as Ta
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# A maker of the print is updated: the print stands as before, and its numbers are what a tick may do. lack: a maker that has
# not enough for a craft is one of a line that is short (GenAutoGauge).

# What is checked of the recipe.
def Sane(+r: Sp.Rule) -> Data:
  M.Both(Cr.Keen(r), T.Le(2n, G.ticks_of(Sp.r_mk(r))))

def sane_keen(+r: Sp.Rule, h: Sane(r)) -> Cr.Keen(r):
  (a, b) = h
  a

def need_in(+r: Sp.Rule, h: Cr.Keen(r)) -> {C.need(Sp.r_mk(r), G.makes_of(Sp.r_mk(r))) == 0n : Nat}:
  (a, b) = h
  (c, d) = b
  c

def pace_num(+t: Nat, +k: Nat, +s: Nat, +l: Nat, +h: T.Le(2n, t), +u: T.Le(t, Nat.add(s, k)), +o: T.Le(Nat.add(s, l), 1n)) -> T.Le(1n, k):
  T.lin(T.Claim{T.K{1n}, T.V{1n}}, [T.Claim{T.K{2n}, T.V{0n}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{2n}, T.K{1n}}], [t, k, s], (h, (u, (A.le_trans(s, Nat.add(s, l), 1n, (%A.add_zero(s) : T.Le(_, Nat.add(s, l))
    A.add_le_add(s, s, 0n, l, A.le_refl(s), A.zero_le(l))), o), Unit{}))), {==})

def one_of(+k: Nat, +h: T.Le(1n, k)) -> T.Le(1n, k):
  h

def pace_some(+r: Sp.Rule, h: Sane(r)) -> T.Le(1n, C.pace(Sp.r_mk(r), Sp.r_short(r))):
  (+a, b) = h
  one_of(C.pace(Sp.r_mk(r), Sp.r_short(r)), pace_num(G.ticks_of(Sp.r_mk(r)), C.pace(Sp.r_mk(r), Sp.r_short(r)), Sp.r_short(r), Sp.r_late(r), b, Cr.sub_up(G.ticks_of(Sp.r_mk(r)), Sp.r_short(r)), Cl.one_way(Sp.r_t(r), Sp.r_mk(r), Sp.r_short(r), Sp.r_late(r), Cr.clock_in(r, a))))

# ---- Why it may stand still ----

def room_is(mk: G.Maker, +n: Nat) -> {G.has_room(mk, n) == Nat.is_lt(n, Nat.sub(1n+G.cap_of(mk), G.count_of(mk))) : Bool}:
  match mk:
    case G.Maker{+name, +size, +cost, +power, +ticks, +gain, +whole, +cap, +fill, +needs, +makes, +count}:
      {==}

def enough(x: Bool, b: Bool) -> M.Yes(Bool.or(Bool.not(x && b), b)):
  match x b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def why_idle(pw: Bool, warm: Bool, room: Bool, b: Bool, -L: Data, +yes: {room == True{} : Bool}, lack: {b == False{} : Bool} -> L, +no: {((True{} && ((Bool.not(pw) || warm) && room)) && b) == False{} : Bool}) -> St.OneOf({warm == False{} : Bool}, L):
  match pw warm room b:
    case pw False{} room b:
      Inl{{==}}
    case pw True{} False{} b:
      Empty.absurd(St.OneOf({True{} == False{} : Bool}, L), A.false_true(yes))
    case pw True{} True{} False{}:
      Inr{lack({==})}
    case True{} True{} True{} True{}:
      Empty.absurd(St.OneOf({True{} == False{} : Bool}, L), A.true_false(no))
    case False{} True{} True{} True{}:
      Empty.absurd(St.OneOf({True{} == False{} : Bool}, L), A.true_false(no))

def why_not(+warm: Bool, +ready: Bool, +d: Bool, -L: Data, why: {ready == False{} : Bool} -> St.OneOf({warm == False{} : Bool}, L), h: St.OneOf({d == True{} : Bool}, {ready == False{} : Bool})) -> St.OneOf({d == True{} : Bool}, St.OneOf({warm == False{} : Bool}, L)):
  match h:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{why(x)}

def work_in(+r: Sp.Rule, +ready: Bool, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +d: Bool, +w: Nat, h: Ml.Eaten(r, ready, xs, zs, d, w)) -> M.Both(T.Le(w, 1n+Sp.r_short(r)), St.OneOf({d == True{} : Bool}, {ready == False{} : Bool})):
  (a, b) = h
  (c, x) = b
  (k, y) = x
  (k1, k2) = k
  (y1, y2) = y
  (k2, y2)

# ---- After its turn ----

def make_put(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +out: G.Work, +ready: Bool, +sa: Sane(S.h_r(e)), +le: Sc.Level(e, warm, v, xs, w), why: {ready == False{} : Bool} -> St.OneOf({warm == False{} : Bool}, Sc.Lack(e, xs)), +zs: +List<C.Spot>, +d: Bool, +w2: Nat, +s2: Pu.Stand(e, None{}, zs, out), +o2: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), zs, 0n, 0n), +f2: Pu.Fuel(2n+n, 1n+top, out), +hv: T.Le(Sl.sold_of(w), Sl.sold_of(out)), +ea: Ml.Eaten(S.h_r(e), ready, xs, zs, d, w2), lw: M.Both(T.Le(w2, 1n+Sp.r_short(S.h_r(e))), St.OneOf({d == True{} : Bool}, {ready == False{} : Bool}))) -> Sc.After(e, warm, v, 2n+n, top, out):
  (lo, sl) = lw
  (zs, (s2, (o2, (f2, Le.level_melt(e, warm, v, xs, zs, w, out, ready, d, w2, need_in(S.h_r(e), sane_keen(S.h_r(e), sa)), lo, ea, hv, why_not(warm, ready, d, Sc.Lack(e, xs), why, sl), le)))))

def make_fed(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +out: G.Work, +ready: Bool, +sa: Sane(S.h_r(e)), +le: Sc.Level(e, warm, v, xs, w), why: {ready == False{} : Bool} -> St.OneOf({warm == False{} : Bool}, Sc.Lack(e, xs)), h: Ck.Fed(e, ready, xs, n, top, Sl.sold_of(w), out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (+zs, h1) = h
  (s2, h2) = h1
  (o2, h3) = h2
  (h4, h5) = h3
  (f2, hv) = h4
  (+d, h6) = h5
  (+w2, +ea) = h6
  make_put(e, warm, v, top, n, xs, w, out, ready, sa, le, why, zs, d, w2, s2, o2, f2, hv, ea, work_in(S.h_r(e), ready, xs, zs, d, w2, ea))

# ---- What is known of it ----

def make_by(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +did: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +quick: Bool, +side: Bool, +sa: Sane(S.h_r(e)), +fi: Fm.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Make{True{}, did, o, g, held, steps, rest}} : Maybe<&2, C.Spot>}, lack: {G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))) == False{} : Bool} -> Sc.Lack(e, xs),
  +few: {G.has_room(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held)) == True{} : Bool}, +site: Ck.Site(e, t, i, Sp.near_of(p), xs, did, o, g, held, steps, rest, quick, side, z, n, top, Sl.sold_of(w), p, c0, Sp.clock_of(c), B.fire_of(t), (True{} && ((Bool.not(G.power_of(Sp.r_mk(S.h_r(e)))) || B.warm_of(t)) && G.has_room(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held)))) && G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.dump(B.fire_of(t), S.h_parts(e), t, i, Sp.near_of(p), G.cook((True{} && ((Bool.not(G.power_of(Sp.r_mk(S.h_r(e)))) || B.warm_of(t)) && G.has_room(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held)))) && G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))), Sp.r_mk(S.h_r(e)), held, Sp.clock_of(c), Sp.turn_of(c), Sp.gain(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), Sp.full(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), S.h_parts(e), t, i, Sp.near_of(p), w)))):
  make_fed(e, B.warm_of(t), v, top, n, xs, w, G.settle(i, G.dump(B.fire_of(t), S.h_parts(e), t, i, Sp.near_of(p), G.cook((True{} && ((Bool.not(G.power_of(Sp.r_mk(S.h_r(e)))) || B.warm_of(t)) && G.has_room(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held)))) && G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))), Sp.r_mk(S.h_r(e)), held, Sp.clock_of(c), Sp.turn_of(c), Sp.gain(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), Sp.full(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), S.h_parts(e), t, i, Sp.near_of(p), w))), (True{} && ((Bool.not(G.power_of(Sp.r_mk(S.h_r(e)))) || B.warm_of(t)) && G.has_room(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held)))) && G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))), sa, le,
    q => why_idle(G.power_of(Sp.r_mk(S.h_r(e))), B.warm_of(t), G.has_room(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held)), G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))), Sc.Lack(e, xs), few, lack, q),
    Ck.cooks_is(e, t, i, Sp.near_of(p), xs, did, o, g, held, steps, rest, quick, side, z, n, top, Sl.sold_of(w), p, c0, Sp.clock_of(c), B.fire_of(t), (True{} && ((Bool.not(G.power_of(Sp.r_mk(S.h_r(e)))) || B.warm_of(t)) && G.has_room(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held)))) && G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))), Sp.turn_of(c), w, site,
      enough(True{} && ((Bool.not(G.power_of(Sp.r_mk(S.h_r(e)))) || B.warm_of(t)) && G.has_room(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held))), G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e))))), get, st, ou, fu, A.le_refl(Sl.sold_of(w))))

def make_known(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +did: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +sa: Sane(S.h_r(e)), +fi: Fm.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Make{True{}, did, o, g, held, steps, rest}} : Maybe<&2, C.Spot>}, lack: {G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))) == False{} : Bool} -> Sc.Lack(e, xs),
  +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}, +ep: {p == Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p) : G.Part}, +room: Sp.Room(held, G.needs_of(Sp.r_mk(S.h_r(e))), 0n, G.makes_of(Sp.r_mk(S.h_r(e))), G.cap_of(Sp.r_mk(S.h_r(e)))), +ti: Sp.Timed(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), Sp.r_late(S.h_r(e)), steps, Sp.clock_of(c)),
  +su: {Nat.add(steps, rest) == G.ticks_of(Sp.r_mk(S.h_r(e))) : Nat}, +old: {did == False{} : Bool}, +ic: M.Yes(Sp.is_craft(c0)), +ck: {Sp.clock_of(c) == Sp.clock_of(c0) : U32},
  +quick: Bool, +side: Bool, +so: M.Yes(Sw.sort_of(List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), o), quick, side)), +inn: M.Yes(B.has_nat(S.p_outs(S.h_p(e)), o)), +sm: M.Yes(C.small(Fm.mk_of(e), Sp.r_short(S.h_r(e)), g)),
  +ev: M.Yes(D.all_ways(Sp.near_of(p), D.Drops{o, g, quick, side}, S.h_parts(e), i, G.makes_of(Fm.mk_of(e)))), +som: M.Yes(D.some_way(Sp.near_of(p), D.Opens{o, side}, S.h_parts(e), i, G.makes_of(Fm.mk_of(e))))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.dump(B.fire_of(t), S.h_parts(e), t, i, Sp.near_of(p), G.cook((True{} && ((Bool.not(G.power_of(Sp.r_mk(S.h_r(e)))) || B.warm_of(t)) && G.has_room(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held)))) && G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))), Sp.r_mk(S.h_r(e)), held, Sp.clock_of(c), Sp.turn_of(c), Sp.gain(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), Sp.full(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), S.h_parts(e), t, i, Sp.near_of(p), w)))):
  make_by(e, t, z, v, top, n, xs, w, i, did, o, g, held, steps, rest, p, c, c0, quick, side, sa, fi, st, ou, fu, le, get, lack,
    Equal.trans(Bool, G.has_room(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held)), Nat.is_lt(Ta.made(Sp.r_mk(S.h_r(e)), held), Nat.sub(1n+G.cap_of(Sp.r_mk(S.h_r(e))), G.count_of(Sp.r_mk(S.h_r(e))))), True{}, room_is(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held)),
      Me.few_made(Sp.r_mk(S.h_r(e)), Sp.r_short(S.h_r(e)), S.p_outs(S.h_p(e)), xs, i, did, True{}, o, g, held, steps, rest, get, inn, pace_some(S.h_r(e), sa), sm, ou)),
    (((((({==}, M.left(Nat.is_le(1n, g), Nat.is_lt(Nat.add(C.pace(Sp.r_mk(S.h_r(e)), Sp.r_short(S.h_r(e))), 4n), Nat.mul(Nat.mul(5n, g), Nat.sub(1n+G.cap_of(Sp.r_mk(S.h_r(e))), G.count_of(Sp.r_mk(S.h_r(e)))))), sm)), ((so, Fm.firm_gears(e, t, z, fi)), (ev, need_in(S.h_r(e), sane_keen(S.h_r(e), sa))))), sane_keen(S.h_r(e), sa)), (som, inn))), ((gp, (ep, go)), ((ic, ck), ((room, ti), ((su, old), Fm.firm_fire(e, t, z, fi)))))))

def make_site(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +did: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +sa: Sane(S.h_r(e)), +fi: Fm.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Make{True{}, did, o, g, held, steps, rest}} : Maybe<&2, C.Spot>}, lack: {G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))) == False{} : Bool} -> Sc.Lack(e, xs),
  +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}, +ep: {p == Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p) : G.Part}, +room: Sp.Room(held, G.needs_of(Sp.r_mk(S.h_r(e))), 0n, G.makes_of(Sp.r_mk(S.h_r(e))), G.cap_of(Sp.r_mk(S.h_r(e)))), +ti: Sp.Timed(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), Sp.r_late(S.h_r(e)), steps, Sp.clock_of(c)),
  +su: {Nat.add(steps, rest) == G.ticks_of(Sp.r_mk(S.h_r(e))) : Nat}, +old: {did == False{} : Bool}, +ic: M.Yes(Sp.is_craft(c0)), +ck: {Sp.clock_of(c) == Sp.clock_of(c0) : U32}, si: Fm.SiteMake(e, i, Sp.near_of(p), o, g)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.dump(B.fire_of(t), S.h_parts(e), t, i, Sp.near_of(p), G.cook((True{} && ((Bool.not(G.power_of(Sp.r_mk(S.h_r(e)))) || B.warm_of(t)) && G.has_room(Sp.r_mk(S.h_r(e)), Ta.made(Sp.r_mk(S.h_r(e)), held)))) && G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))), Sp.r_mk(S.h_r(e)), held, Sp.clock_of(c), Sp.turn_of(c), Sp.gain(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), Sp.full(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e))), S.h_parts(e), t, i, Sp.near_of(p), w)))):
  (+quick, h1) = si
  (+side, h2) = h1
  (h3, h4) = h2
  (so, h5) = h3
  (inn, sm) = h5
  (ev, som) = h4
  make_known(e, t, z, v, top, n, xs, w, i, did, o, g, held, steps, rest, p, c, c0, sa, fi, st, ou, fu, le, get, lack, gp, go, ep, room, ti, su, old, ic, ck, quick, side, so, inn, sm, ev, som)

def clock_as(did: Bool, +a: U32, +b: U32, +t: M.Timing, +mk: G.Maker, old: {did == False{} : Bool}, h: {a == Sp.moved(did, t, mk, b) : U32}) -> {a == b : U32}:
  match did:
    case False{}:
      h
    case True{}:
      Empty.absurd({a == b : U32}, A.true_false(old))

def make_split(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +did: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +sa: Sane(S.h_r(e)), +fi: Fm.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Make{True{}, did, o, g, held, steps, rest}} : Maybe<&2, C.Spot>}, lack: {G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))) == False{} : Bool} -> Sc.Lack(e, xs),
  +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}, +si: Fm.SiteMake(e, i, Sp.near_of(p), o, g), +ep: {p == Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p) : G.Part}, +ec: {c == Sp.make_cell(Sp.r_mk(S.h_r(e)), held, c) : G.Cell}, +room: Sp.Room(held, G.needs_of(Sp.r_mk(S.h_r(e))), 0n, G.makes_of(Sp.r_mk(S.h_r(e))), G.cap_of(Sp.r_mk(S.h_r(e)))), +ti: Sp.Timed(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), Sp.r_late(S.h_r(e)), steps, Sp.clock_of(c)),
  +su: {Nat.add(steps, rest) == G.ticks_of(Sp.r_mk(S.h_r(e))) : Nat}, +old: {did == False{} : Bool}, +ic: M.Yes(Sp.is_craft(c0)), +ck: {Sp.clock_of(c) == Sp.moved(did, Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), Sp.clock_of(c0)) : U32}) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w))):
  %Equal.sym(G.Part, p, Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p), ep) : Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{_}, c, S.h_parts(e), t, i, w)))
  %Equal.sym(G.Cell, c, Sp.make_cell(Sp.r_mk(S.h_r(e)), held, c), ec) : Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p)}, _, S.h_parts(e), t, i, w)))
  make_site(e, t, z, v, top, n, xs, w, i, did, o, g, held, steps, rest, p, c, c0, sa, fi, st, ou, fu, le, get, lack, gp, go, ep, room, ti, su, old, ic, clock_as(did, Sp.clock_of(c), Sp.clock_of(c0), Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), old, ck), si)

law visit_make:
  for +e: S.Hall
  for +t: B.Tick
  for +z: Pu.Sizes
  for +v: Sc.Eve
  for +top: Nat
  for +n: Nat
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +i: Nat
  for +did: Bool
  for +o: Nat
  for +g: Nat
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +p: G.Part
  for +c: G.Cell
  for +c0: G.Cell
  for +sa: Sane(S.h_r(e))
  for +fi: Fm.Firm(e, t, z)
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n, top, w)
  for +le: Sc.Level(e, B.warm_of(t), v, xs, w)
  for +get: {List.get(&2, C.Spot, xs, i) == Some{C.Make{True{}, did, o, g, held, steps, rest}} : Maybe<&2, C.Spot>}
  for lack: {G.affords(held, G.needs_of(Sp.r_mk(S.h_r(e)))) == False{} : Bool} -> Sc.Lack(e, xs)
  for +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}
  for +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}
  for +si: Fm.Site(e, i, p, C.Make{True{}, did, o, g, held, steps, rest})
  for fit: Sp.Fit(S.h_r(e), p, C.Make{True{}, did, o, g, held, steps, rest}, c, c0)
  Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w)))

def visit_make(e, t, z, v, top, n, xs, w, i, did, o, g, held, steps, rest, p, c, c0, sa, fi, st, ou, fu, le, get, lack, gp, go, si, fit):
  (ep, x1) = fit
  (ec, x2) = x1
  (room, x3) = x2
  (ti, x4) = x3
  (su, x5) = x4
  (x6, old) = x5
  (ic, ck) = x6
  make_split(e, t, z, v, top, n, xs, w, i, did, o, g, held, steps, rest, p, c, c0, sa, fi, st, ou, fu, le, get, lack, gp, go, si, ep, ec, room, ti, su, old, ic, ck)
