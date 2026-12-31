import Base
import ./Arith.bend as A
import ./AutoCaps.bend as Ca
import ./AutoCooks.bend as Ck
import ./AutoCount.bend as Co
import ./AutoDoze.bend as Dz
import ./AutoLine.bend as Li
import ./AutoMelt.bend as Me
import ./AutoExit.bend as Ex
import ./AutoHop.bend as Ho
import ./AutoLevel.bend as Le
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoRolls.bend as Rs
import ./AutoRun.bend as Ru
import ./AutoScene.bend as Sc
import ./AutoSell.bend as Sl
import ./AutoSpot.bend as Sp
import ./AutoStep.bend as Se
import ./AutoState.bend as S
import ./AutoStow.bend as Sw
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Timing.bend as T

# Any block of the print is updated, whatever it is there for: the print stands as before,
# and its numbers are what a tick may do.

def fuel_more(+n: Nat, +top: Nat, +w: B.Work, +h: Pu.Fuel(n, top, w)) -> Pu.Fuel(2n+n, top, w):
  Dz.fuel_two(False{}, n, top, w, h)

# ---- A smelter ----

def warm_no(warm: Bool, +b: Bool, +yes: {b == True{} : Bool}, +h: {(warm && b) == False{} : Bool}) -> {warm == False{} : Bool}:
  match warm:
    case False{}:
      {==}
    case True{}:
      %yes : {_ == False{} : Bool}
      h

def melt_fed(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +did: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +out: B.Work, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Melt{True{}, did, o, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}, +few: M.Yes(Nat.is_lt(made, 10n)), h: Ck.Fed(e, i, Sp.r_m(S.h_r(e)), B.warm_of(t) && Nat.is_lt(made, 10n), coal, sand, xs, n, top, Sl.sold_of(w), out)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, out):
  (+zs, h1) = h
  (s2, h2) = h1
  (o2, h3) = h2
  (h4, h5) = h3
  (f2, hv) = h4
  (+d, ea) = h5
  (zs, (s2, (o2, (f2, Le.level_melt(e, t, z, B.warm_of(t), v, xs, zs, w, out, i, did, o, g, coal, sand, made, steps, rest, d, B.warm_of(t) && Nat.is_lt(made, 10n), fi, st, get, q => warm_no(B.warm_of(t), Nat.is_lt(made, 10n), few, q), hv, ea, le)))))

def melt_by(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +did: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Melt{True{}, did, o, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +si: Sc.Site(e, i, p, Sp.Melt{True{}, did, o, g, coal, sand, made, steps, rest}), +ep: {p == B.Oven{True{}, Cr.gain(Sp.r_t(S.h_r(e))), Cr.full(Sp.r_t(S.h_r(e))), Sp.near_of(p)} : B.Part}, +tens: M.Both(T.Le(coal, 10n), T.Le(sand, 10n)), +cr: Cr.Craft(Sp.r_t(S.h_r(e)), rest, Sp.clock_of(c)), +e1: {Nat.add(steps, rest) == 39n : Nat}, +old: M.No(did), +mc: M.Yes(Sp.is_melt(c0)), +ck: {Sp.clock_of(c) == Sp.clock_of(c0) : U32}, +quick: Bool, +side: Bool, +so: M.Yes(Sw.sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side)), +inn: M.Yes(B.has_nat(Pl.p_outs(S.h_p(e)), o)), +gs: T.Le(1n, g), +ev: M.Yes(Pl.all_ways(Sp.near_of(p), Pl.Drops{o, g, quick, side}, S.h_parts(e), i)), +som: M.Yes(Pl.some_way(Sp.near_of(p), Pl.Opens{o, side}, S.h_parts(e), i))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Oven{True{}, Cr.gain(Sp.r_t(S.h_r(e))), Cr.full(Sp.r_t(S.h_r(e))), Sp.near_of(p)}}, B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}, S.h_parts(e), t, i, w))):
  +few = {Me.few_made(Pl.p_outs(S.h_p(e)), xs, i, did, True{}, o, g, coal, sand, made, steps, rest, get, inn, gs, ou) : M.Yes(Nat.is_lt(made, 10n))}
  melt_fed(e, t, z, v, top, n, xs, w, i, did, o, g, coal, sand, made, steps, rest, B.settle(i, B.update(Some{B.Oven{True{}, Cr.gain(Sp.r_t(S.h_r(e))), Cr.full(Sp.r_t(S.h_r(e))), Sp.near_of(p)}}, B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}, S.h_parts(e), t, i, w)), fi, st, le, get, few,
    Ck.cooks_is(e, t, i, Sp.near_of(p), xs, did, o, g, coal, sand, made, steps, rest, Sp.r_m(S.h_r(e)), quick, side, z, n, top, Sl.sold_of(w), p, c0, Sp.clock_of(c), Sp.turn_of(c), B.fire_of(t), B.warm_of(t) && Nat.is_lt(made, 10n), w,
      ((((({==}, gs), ((so, Sc.firm_gears(e, t, z, fi)), ev))), (som, inn)), ((gp, (ep, go)), ((mc, ck), ((tens, cr), ((e1, old), Sc.firm_fire(e, t, z, fi)))))), get, st, ou, fu, A.le_refl(Sl.sold_of(w))))

def melt_site(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +did: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Melt{True{}, did, o, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +si: Sc.Site(e, i, p, Sp.Melt{True{}, did, o, g, coal, sand, made, steps, rest}), +ep: {p == B.Oven{True{}, Cr.gain(Sp.r_t(S.h_r(e))), Cr.full(Sp.r_t(S.h_r(e))), Sp.near_of(p)} : B.Part}, +tens: M.Both(T.Le(coal, 10n), T.Le(sand, 10n)), +cr: Cr.Craft(Sp.r_t(S.h_r(e)), rest, Sp.clock_of(c)), +e1: {Nat.add(steps, rest) == 39n : Nat}, +old: M.No(did), +mc: M.Yes(Sp.is_melt(c0)), +ck: {Sp.clock_of(c) == Sp.clock_of(c0) : U32}, h: Sc.SiteMelt(e, i, Sp.near_of(p), o, g)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Oven{True{}, Cr.gain(Sp.r_t(S.h_r(e))), Cr.full(Sp.r_t(S.h_r(e))), Sp.near_of(p)}}, B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}, S.h_parts(e), t, i, w))):
  (+quick, h1) = h
  (+side, h2) = h1
  (h3, h4) = h2
  (so, h5) = h3
  (inn, gs) = h5
  (ev, som) = h4
  melt_by(e, t, z, v, top, n, xs, w, i, p, c, c0, did, o, g, coal, sand, made, steps, rest, fi, st, ou, fu, le, get, gp, go, si, ep, tens, cr, e1, old, mc, ck, quick, side, so, inn, gs, ev, som)

def visit_melt(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +did: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Melt{True{}, did, o, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +si: Sc.Site(e, i, p, Sp.Melt{True{}, did, o, g, coal, sand, made, steps, rest}), +fit: Sp.Fit(S.h_r(e), p, Sp.Melt{True{}, did, o, g, coal, sand, made, steps, rest}, c, c0)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))):
  (+ep, x1) = fit
  (+ec, x2) = x1
  (tens, x3) = x2
  (cr, x4) = x3
  (e1, x5) = x4
  (x6, +old) = x5
  (mc, ck) = x6
  %Equal.sym(B.Part, p, B.Oven{True{}, Cr.gain(Sp.r_t(S.h_r(e))), Cr.full(Sp.r_t(S.h_r(e))), Sp.near_of(p)}, ep) : Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{_}, c, S.h_parts(e), t, i, w)))
  %Equal.sym(B.Cell, c, B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}, ec) : Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Oven{True{}, Cr.gain(Sp.r_t(S.h_r(e))), Cr.full(Sp.r_t(S.h_r(e))), Sp.near_of(p)}}, _, S.h_parts(e), t, i, w)))
  melt_site(e, t, z, v, top, n, xs, w, i, p, c, c0, did, o, g, coal, sand, made, steps, rest, fi, st, ou, fu, le, get, gp, go, si, ep, tens, cr, e1, old, mc,
    (%old : {Sp.clock_of(c) == Sp.moved(_, Sp.r_t(S.h_r(e)), Sp.clock_of(c0)) : U32}
      ck), si)

# ---- A belt ----

def belt_as(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +quick: Bool, +ep: {p == Sp.belt_part(quick, p) : B.Part}, +ec: {c == Sp.belt_cell(c) : B.Cell},
  h: Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.roll(Sp.load_of(c), Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w)))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))):
  %Equal.sym(B.Part, p, Sp.belt_part(quick, p), ep) : Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{_}, c, S.h_parts(e), t, i, w)))
  %Equal.sym(B.Cell, c, Sp.belt_cell(c), ec) : Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Track{Sp.speed(quick), Sp.armored_of(p), Sp.rot_of(p), Sp.front_of(p), False{}}}, _, S.h_parts(e), t, i, w)))
  h

def empty_row(+o: U32, +v: Nat, +c: Nat, +it: M.Item, load: M.Load, +h: Dr.Row(o, v, c, it, Dr.D0{}, load)) -> {load == M.Empty{} : M.Load}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a, +p}:
      Empty.absurd({M.One{a, p} == M.Empty{} : M.Load}, h)
    case M.Two{+a, +p, +b, +q}:
      Empty.absurd({M.Two{a, p, b, q} == M.Empty{} : M.Load}, h)
    case M.Three{+a, +p, +b, +q, +k, +r}:
      Empty.absurd({M.Three{a, p, b, q, k, r} == M.Empty{} : M.Load}, h)

def head_dozed(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +quick: Bool, +gg: Nat, +out: B.Work, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Head{True{}, item, quick, Dr.D0{}, gg}} : Maybe<&2, Sp.Spot>}, h: Dz.Dozed(e, i, Sp.Head{False{}, item, quick, Dr.D0{}, gg}, xs, n, top, Sl.sold_of(w), out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (s1, h1) = h
  (f1, so) = h1
  (List.set(&2, Sp.Spot, xs, i, Sp.Head{False{}, item, quick, Dr.D0{}, gg}), (s1, (Ta.outlets_same(Pl.p_outs(S.h_p(e)), xs, 0n, 0n, i, Sp.Head{True{}, item, quick, Dr.D0{}, gg}, Sp.Head{False{}, item, quick, Dr.D0{}, gg}, get, {==}, ou), (f1, Le.level_set(e, warm, v, xs, w, out, i, Sp.Head{True{}, item, quick, Dr.D0{}, gg}, Sp.Head{False{}, item, quick, Dr.D0{}, gg}, get, {==}, {==}, {==}, {==},
    (%Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), so) : T.Le(Nat.add(Ta.val(Ta.Worth{}, Sp.Head{True{}, item, quick, Dr.D0{}, gg}), Nat.mul(40n, Sl.sold_of(w))), Nat.add(Ta.val(Ta.Worth{}, Sp.Head{False{}, item, quick, Dr.D0{}, gg}), Nat.mul(40n, _)))
      A.le_refl(Nat.add(Ta.val(Ta.Worth{}, Sp.Head{True{}, item, quick, Dr.D0{}, gg}), Nat.mul(40n, Sl.sold_of(w))))), le)))))

def drain_dozed(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +quick: Bool, +side: Bool, +s: Nat, +out: B.Work, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Drain{True{}, quick, side, Dr.D0{}, s}} : Maybe<&2, Sp.Spot>}, h: Dz.Dozed(e, i, Sp.Drain{False{}, quick, side, Dr.D0{}, s}, xs, n, top, Sl.sold_of(w), out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (s1, h1) = h
  (f1, so) = h1
  (List.set(&2, Sp.Spot, xs, i, Sp.Drain{False{}, quick, side, Dr.D0{}, s}), (s1, (Ta.outlets_same(Pl.p_outs(S.h_p(e)), xs, 0n, 0n, i, Sp.Drain{True{}, quick, side, Dr.D0{}, s}, Sp.Drain{False{}, quick, side, Dr.D0{}, s}, get, {==}, ou), (f1, Le.level_set(e, warm, v, xs, w, out, i, Sp.Drain{True{}, quick, side, Dr.D0{}, s}, Sp.Drain{False{}, quick, side, Dr.D0{}, s}, get, {==}, {==}, {==}, {==},
    (%Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), so) : T.Le(Nat.add(Ta.val(Ta.Worth{}, Sp.Drain{True{}, quick, side, Dr.D0{}, s}), Nat.mul(40n, Sl.sold_of(w))), Nat.add(Ta.val(Ta.Worth{}, Sp.Drain{False{}, quick, side, Dr.D0{}, s}), Nat.mul(40n, _)))
      A.le_refl(Nat.add(Ta.val(Ta.Worth{}, Sp.Drain{True{}, quick, side, Dr.D0{}, s}), Nat.mul(40n, Sl.sold_of(w))))), le)))))

def idle_dozed(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +out: B.Work, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>}, h: Dz.Dozed(e, i, Sp.Idle{False{}}, xs, n, top, Sl.sold_of(w), out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (s1, h1) = h
  (f1, so) = h1
  (List.set(&2, Sp.Spot, xs, i, Sp.Idle{False{}}), (s1, (Ta.outlets_same(Pl.p_outs(S.h_p(e)), xs, 0n, 0n, i, Sp.Idle{True{}}, Sp.Idle{False{}}, get, {==}, ou), (f1, Le.level_set(e, warm, v, xs, w, out, i, Sp.Idle{True{}}, Sp.Idle{False{}}, get, {==}, {==}, {==}, {==},
    (%Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), so) : T.Le(Nat.add(Ta.val(Ta.Worth{}, Sp.Idle{True{}}), Nat.mul(40n, Sl.sold_of(w))), Nat.add(Ta.val(Ta.Worth{}, Sp.Idle{False{}}), Nat.mul(40n, _)))
      A.le_refl(Nat.add(Ta.val(Ta.Worth{}, Sp.Idle{True{}}), Nat.mul(40n, Sl.sold_of(w))))), le)))))

def head_put(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +zs: +List<Sp.Spot>, +out: B.Work, +s2: Pu.Stand(e, None{}, zs, out), +o2: Ta.Outlets(Pl.p_outs(S.h_p(e)), zs, 0n, 0n), +f2: Pu.Fuel(n, 1n+top, out), +l2: Sc.Level(e, warm, v, zs, out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (zs, (s2, (o2, (fuel_more(n, 1n+top, out, f2), l2))))

def head_done(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +item: M.Item, +quick: Bool, +due: Dr.Due, +gg: Nat, +out: B.Work, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Head{True{}, item, quick, due, gg}} : Maybe<&2, Sp.Spot>}, +so: M.Yes(Co.solid(item)), +nl: M.No(Pl.by_link(S.h_p(e), item)), +lo: M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick)), +calm: Li.Calm(gg, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, A.pred(Dr.rear(due))),
  h: M.Both(Ru.Headed(e, i, item, quick, gg, xs, n, top, out), T.Le(Sl.sold_of(w), Sl.sold_of(out)))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, out):
  (h0, hs) = h
  (+zs, h1) = h0
  (+d, h2) = h1
  (+g2, h3) = h2
  (+s2, h4) = h3
  (+five, h5) = h4
  (+get2, h6) = h5
  (o2, h7) = h6
  (f2, credit) = h7
  head_put(e, B.warm_of(t), v, top, n, zs, out, s2, o2, f2, Le.level_head(item, e, t, z, B.warm_of(t), v, xs, zs, w, out, i, quick, gg, g2, d, fi, so, nl, lo, s2, five, get2, credit, Ca.calm_five(gg, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), A.pred(Dr.rear(due)), calm), hs, le))

def head_goes(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +item: M.Item, +quick: Bool, +due: Dr.Due, +gg: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Head{True{}, item, quick, due, gg}} : Maybe<&2, Sp.Spot>}, +some: T.Le(1n, Dr.many(due)), +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), item, due, Sp.load_of(c)), +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick))), +calm: Li.Calm(gg, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, A.pred(Dr.rear(due))), +so: M.Yes(Co.solid(item)), +nl: M.No(Pl.by_link(S.h_p(e), item)), +lo: M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick)), +ev: M.Yes(Pl.every(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, Sc.ends(e, i, p, item))), +re: M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, Sc.ends(e, i, p, item)))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.roll(Sp.load_of(c), Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w))):
  head_done(e, t, z, v, top, n, xs, w, i, p, c, item, quick, due, gg, B.settle(i, B.roll(Sp.load_of(c), Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w)), fi, st, ou, fu, le, get, so, nl, lo, calm,
    Rs.head_rolls(e, t, i, Sp.front_of(p), Sp.rot_of(p), item, quick, due, gg, xs, n, top, Sl.sold_of(w), w, Sp.load_of(c), Sp.nap_of(c), z, Sc.firm_gears(e, t, z, fi), some, Sc.long_is(S.h_r(e), item, quick, Pl.p_k(S.h_p(e)), Sc.firm_owed(e, t, z, fi), lo), calm, (so, ev), re, row, tall, get, st, ou, fu, A.le_refl(Sl.sold_of(w))))

def head_site(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +item: M.Item, +quick: Bool, +due: Dr.Due, +gg: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Head{True{}, item, quick, due, gg}} : Maybe<&2, Sp.Spot>}, +some: T.Le(1n, Dr.many(due)), +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), item, due, Sp.load_of(c)), +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick))), +calm: Li.Calm(gg, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, A.pred(Dr.rear(due))), h: M.Both(M.Both(M.Yes(Co.solid(item)), M.Both(M.No(Pl.by_link(S.h_p(e), item)), M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick)))), M.Both(M.Yes(Pl.every(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, Sc.ends(e, i, p, item))), M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, Sc.ends(e, i, p, item)))))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.roll(Sp.load_of(c), Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w))):
  (h1, h2) = h
  (so, h3) = h1
  (nl, lo) = h3
  (ev, re) = h2
  head_goes(e, t, z, v, top, n, xs, w, i, p, c, item, quick, due, gg, fi, st, ou, fu, le, get, some, row, tall, calm, so, nl, lo, ev, re)

def head_any(due: Dr.Due, +e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +item: M.Item, +quick: Bool, +gg: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Head{True{}, item, quick, due, gg}} : Maybe<&2, Sp.Spot>}, +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), item, due, Sp.load_of(c)), +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick))), +calm: Li.Calm(gg, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, A.pred(Dr.rear(due))), +si: M.Both(M.Both(M.Yes(Co.solid(item)), M.Both(M.No(Pl.by_link(S.h_p(e), item)), M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick)))), M.Both(M.Yes(Pl.every(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, Sc.ends(e, i, p, item))), M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, Sc.ends(e, i, p, item)))))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.roll(Sp.load_of(c), Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w))):
  match due:
    case Dr.D0{}:
      (%Equal.sym(M.Load, Sp.load_of(c), M.Empty{}, empty_row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), item, Sp.load_of(c), row)) : Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.roll(_, Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w)))
        head_dozed(e, B.warm_of(t), v, top, n, xs, w, i, item, quick, gg, B.settle(i, B.roll(M.Empty{}, Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w)), ou, le, get, Dz.head_dozes(e, t, i, Sp.speed(quick), M.one(), B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, item, quick, gg, xs, w, n, top, Sp.nap_of(c), get, st, fu)))
    case Dr.D1{+a}:
      head_site(e, t, z, v, top, n, xs, w, i, p, c, item, quick, Dr.D1{a}, gg, fi, st, ou, fu, le, get, {==}, row, tall, calm, si)
    case Dr.D2{+a, +b}:
      head_site(e, t, z, v, top, n, xs, w, i, p, c, item, quick, Dr.D2{a, b}, gg, fi, st, ou, fu, le, get, {==}, row, tall, calm, si)
    case Dr.D3{+a, +b, +d}:
      head_site(e, t, z, v, top, n, xs, w, i, p, c, item, quick, Dr.D3{a, b, d}, gg, fi, st, ou, fu, le, get, {==}, row, tall, calm, si)

def visit_head(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +quick: Bool, +due: Dr.Due, +gg: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Head{True{}, item, quick, due, gg}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +si: Sc.Site(e, i, p, Sp.Head{True{}, item, quick, due, gg}), fit: Sp.Fit(S.h_r(e), p, Sp.Head{True{}, item, quick, due, gg}, c, c0)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))):
  (a, x1) = fit
  (runs, calm) = x1
  (ep, y1) = runs
  (ec, y2) = y1
  (row, y3) = y2
  (tall, y4) = y3
  belt_as(e, t, z, v, top, n, w, i, p, c, quick, ep, ec, head_any(due, e, t, z, v, top, n, xs, w, i, p, c, item, quick, gg, fi, st, ou, fu, le, get, row, tall, calm, si))

# ---- An outlet ----

def sold_num(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {Nat.add(c, d) == Nat.add(a, b) : Nat}) -> T.Le(Nat.add(Nat.mul(40n, b), Nat.mul(40n, a)), Nat.add(Nat.mul(40n, d), Nat.mul(40n, c))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.Times{40n, T.V{0n}}}, T.Plus{T.Times{40n, T.V{3n}}, T.Times{40n, T.V{2n}}}}, [T.Claim{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{40n, T.Plus{T.V{2n}, T.V{3n}}}}], [a, b, c, d], (A.mul_le_mul_l(40n, Nat.add(a, b), Nat.add(c, d), A.le_of_eq(Nat.add(a, b), Nat.add(c, d), Equal.sym(Nat, Nat.add(c, d), Nat.add(a, b), e))), Unit{}), {==})

def drain_done(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +out: B.Work, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Drain{True{}, quick, side, due, s}} : Maybe<&2, Sp.Spot>},
  h: Sl.Sold(e, i, quick, side, s, xs, n, top, Nat.add(Sl.sold_of(w), Dr.many(due)), out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (+d, h1) = h
  (s1, h2) = h1
  (f1, so) = h2
  (List.set(&2, Sp.Spot, xs, i, Sp.Drain{False{}, quick, side, d, s}), (s1, (Ta.outlets_same(Pl.p_outs(S.h_p(e)), xs, 0n, 0n, i, Sp.Drain{True{}, quick, side, due, s}, Sp.Drain{False{}, quick, side, d, s}, get, {==}, ou), (fuel_more(n, 1n+top, out, f1),
    Le.level_set(e, warm, v, xs, w, out, i, Sp.Drain{True{}, quick, side, due, s}, Sp.Drain{False{}, quick, side, d, s}, get, {==}, {==}, {==}, {==}, sold_num(Sl.sold_of(w), Dr.many(due), Sl.sold_of(out), Dr.many(d), so), le)))))

def drain_goes(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Drain{True{}, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +some: T.Le(1n, Dr.many(due)), +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), M.Silicon{}, due, Sp.load_of(c)), +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick))), h: M.Both(M.Yes(Pl.is_con(Sc.ends(e, i, p, M.Silicon{}))), M.Yes(Pl.every(Pl.Sells{}, Sc.ends(e, i, p, M.Silicon{}))))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.roll(Sp.load_of(c), Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w))):
  (con, ev) = h
  drain_done(e, B.warm_of(t), v, top, n, xs, w, i, quick, side, due, s, B.settle(i, B.roll(Sp.load_of(c), Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w)), ou, le, get,
    Sl.sell_rolls(e, t, i, Sp.front_of(p), Sp.rot_of(p), quick, side, due, s, xs, n, top, w, Sp.load_of(c), Sp.nap_of(c), z, Sc.firm_gears(e, t, z, fi), some, con, ev, row, tall, get, st, fu))

def drain_any(due: Dr.Due, +e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +quick: Bool, +side: Bool, +s: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Drain{True{}, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), M.Silicon{}, due, Sp.load_of(c)), +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick))), +si: M.Both(M.Yes(Pl.is_con(Sc.ends(e, i, p, M.Silicon{}))), M.Yes(Pl.every(Pl.Sells{}, Sc.ends(e, i, p, M.Silicon{}))))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.roll(Sp.load_of(c), Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w))):
  match due:
    case Dr.D0{}:
      (%Equal.sym(M.Load, Sp.load_of(c), M.Empty{}, empty_row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), M.Silicon{}, Sp.load_of(c), row)) : Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.roll(_, Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w)))
        drain_dozed(e, B.warm_of(t), v, top, n, xs, w, i, quick, side, s, B.settle(i, B.roll(M.Empty{}, Sp.nap_of(c), Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w)), ou, le, get, Dz.drain_dozes(e, t, i, Sp.speed(quick), M.one(), B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, quick, side, s, xs, w, n, top, Sp.nap_of(c), get, st, fu)))
    case Dr.D1{+a}:
      drain_goes(e, t, z, v, top, n, xs, w, i, p, c, quick, side, Dr.D1{a}, s, fi, st, ou, fu, le, get, {==}, row, tall, si)
    case Dr.D2{+a, +b}:
      drain_goes(e, t, z, v, top, n, xs, w, i, p, c, quick, side, Dr.D2{a, b}, s, fi, st, ou, fu, le, get, {==}, row, tall, si)
    case Dr.D3{+a, +b, +d}:
      drain_goes(e, t, z, v, top, n, xs, w, i, p, c, quick, side, Dr.D3{a, b, d}, s, fi, st, ou, fu, le, get, {==}, row, tall, si)

def visit_drain(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Drain{True{}, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +si: Sc.Site(e, i, p, Sp.Drain{True{}, quick, side, due, s}), fit: Sp.Fit(S.h_r(e), p, Sp.Drain{True{}, quick, side, due, s}, c, c0)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))):
  (a, x1) = fit
  (runs, x2) = x1
  (ep, y1) = runs
  (ec, y2) = y1
  (row, y3) = y2
  (tall, y4) = y3
  belt_as(e, t, z, v, top, n, w, i, p, c, quick, ep, ec, drain_any(due, e, t, z, v, top, n, xs, w, i, p, c, quick, side, s, fi, st, ou, fu, le, get, row, tall, si))

# ---- A belt nobody uses ----

def idle_goes(p: B.Part, +e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +nap: Nat, +tr: M.Yes(Sp.is_track(p)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, B.Belt{M.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))):
  match p:
    case B.Track{+speed, +armored, +rot, +front, +aligned}:
      idle_dozed(e, B.warm_of(t), v, top, n, xs, w, i, B.settle(i, B.roll(M.Empty{}, nap, speed, B.limit(aligned, front, B.cells_of(w)), S.h_parts(e), t, B.Lane{i, front, rot}, w)), ou, le, get,
        Dz.idle_dozes(e, t, i, speed, B.limit(aligned, front, B.cells_of(w)), B.Lane{i, front, rot}, xs, w, n, top, nap, B.Track{speed, armored, rot, front, aligned}, gp, tr, get, st, fu))
    case B.Oven{+u0, +u1, +u2, +u3}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Oven{u0, u1, u2, u3}}, B.Belt{M.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Hub{+u0}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Hub{u0}}, B.Belt{M.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Cross{+u0}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Cross{u0}}, B.Belt{M.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Span{+u0, +u1, +u2, +u3, +u4}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Span{u0, u1, u2, u3, u4}}, B.Belt{M.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Gate{+u0, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Gate{u0, u1, u2}}, B.Belt{M.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Lifter{+u0, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Lifter{u0, u1, u2}}, B.Belt{M.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Stack{+u0, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Stack{u0, u1, u2}}, B.Belt{M.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Sink{}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Sink{}}, B.Belt{M.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Fixed{}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Fixed{}}, B.Belt{M.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))

def still_goes(p: B.Part, +e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +tr: M.Yes(Sp.is_end(p)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, B.Still{}, S.h_parts(e), t, i, w))):
  match p:
    case B.Track{+speed, +armored, +rot, +front, +aligned}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Track{speed, armored, rot, front, aligned}}, B.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Oven{+u0, +u1, +u2, +u3}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Oven{u0, u1, u2, u3}}, B.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Hub{+u0}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Hub{u0}}, B.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Cross{+u0}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Cross{u0}}, B.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Span{+u0, +u1, +u2, +u3, +u4}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Span{u0, u1, u2, u3, u4}}, B.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Gate{+u0, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Gate{u0, u1, u2}}, B.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Lifter{+u0, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Lifter{u0, u1, u2}}, B.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Stack{+u0, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{B.Stack{u0, u1, u2}}, B.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case B.Sink{}:
      idle_dozed(e, B.warm_of(t), v, top, n, xs, w, i, B.settle(i, B.Moved{B.Still{}, w}), ou, le, get, Dz.idle_ends(e, i, xs, w, n, top, B.Sink{}, B.Still{}, gp, Inr{({==}, {==})}, get, st, fu))
    case B.Fixed{}:
      idle_dozed(e, B.warm_of(t), v, top, n, xs, w, i, B.settle(i, B.Moved{B.Still{}, w}), ou, le, get, Dz.idle_ends(e, i, xs, w, n, top, B.Fixed{}, B.Still{}, gp, Inr{({==}, {==})}, get, st, fu))

def visit_lazy(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +si: Sc.Site(e, i, p, Sp.Idle{True{}}), fit: Sp.Lazy(p, c)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))):
  match fit:
    case Inl{x}:
      (tr, ec) = x
      %Equal.sym(B.Cell, c, B.Belt{M.Empty{}, M.one(), Sp.nap_of(c)}, ec) : Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, _, S.h_parts(e), t, i, w)))
      idle_goes(p, e, t, v, top, n, xs, w, i, Sp.nap_of(c), tr, st, ou, fu, le, get, gp)
    case Inr{x}:
      (tr, ec) = x
      %Equal.sym(B.Cell, c, B.Still{}, ec) : Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, _, S.h_parts(e), t, i, w)))
      still_goes(p, e, t, v, top, n, xs, w, i, tr, st, ou, fu, le, get, gp)

def visit_idle(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +si: Sc.Site(e, i, p, Sp.Idle{True{}}), fit: Sp.Fit(S.h_r(e), p, Sp.Idle{True{}}, c, c0)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))):
  (a, x1) = fit
  visit_lazy(e, t, z, v, top, n, xs, w, i, p, c, c0, fi, st, ou, fu, le, get, gp, go, si, x1)

# ---- The two ends of a phase conveyor ----

def after_more(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +out: B.Work, h: Sc.After(e, warm, v, n, top, out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (zs, h1) = h
  (s2, h2) = h1
  (o2, h3) = h2
  (f2, l2) = h3
  head_put(e, warm, v, top, n, zs, out, s2, o2, f2, l2)

def visit_link(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +si: Sc.Site(e, i, p, Sp.Link{True{}, item, k, odd, had, far}), +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(i, Sp.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))):
  after_more(e, B.warm_of(t), v, top, n, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w)),
    Ho.hop_is(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, si, get, gp, gc, go, fit, q, st, ou, fu, le, Sc.firm_lit(e, t, z, fi)))

def visit_tail(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +k: Nat, +r: Nat, +h: Nat, +from: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, k, r, h, from}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +si: Sc.Site(e, i, p, Sp.Tail{True{}, item, k, r, h, from}), +fit: Sp.Fit(S.h_r(e), p, Sp.Tail{True{}, item, k, r, h, from}, c, c0), +q: Sp.Queue(i, Sp.Tail{True{}, item, k, r, h, from}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))):
  after_more(e, B.warm_of(t), v, top, n, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w)),
    Ex.exit_is(e, t, z, v, top, n, xs, w, i, p, c, c0, item, k, r, h, from, fi, get, si, fit, st, ou, fu, le))
