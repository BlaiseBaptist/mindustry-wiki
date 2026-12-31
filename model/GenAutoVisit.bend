import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./GenAutoCert.bend as C
import ./GenAutoCount.bend as Co
import ./GenAutoDoor.bend as D
import ./GenAutoDoze.bend as Dz
import ./GenAutoFirm.bend as Fm
import ./GenAutoLevel.bend as Le
import ./GenAutoOk.bend as Ok
import ./GenAutoPut.bend as Pu
import ./GenAutoScene.bend as Sc
import ./GenAutoSell.bend as Sl
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoTally.bend as Ta
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# A belt or a sleeping block of the print is updated: the print stands as before, and its numbers are what a tick may do.
# The heads that carry something, the makers and the phase conveyors are in GenAutoCall.

def fuel_more(+n: Nat, +top: Nat, +w: G.Work, +h: Pu.Fuel(n, top, w)) -> Pu.Fuel(2n+n, top, w):
  Dz.fuel_two(False{}, n, top, w, h)

# ---- What a spot counts when only its state changes ----

def head_ones(+q: Ta.Of, +item: Nat, +quick: Bool, +due: Dr.Due, +g: Nat, +it: Nat, +m: Nat, n: Nat, +i: Nat) -> {Co.ones_of(q, C.Head{True{}, item, quick, due, g}, it, m, n, i) == Co.ones_of(q, C.Head{False{}, item, quick, due, g}, it, m, n, i) : +List<Nat>}:
  match q n:
    case Ta.Of{+mk, +short} 0n:
      {==}
    case Ta.Of{+mk, +short} 1n++r:
      Co.cons_is(C.when(Bool.not(Nat.is_eq(i, it)), Ta.val(Ta.Of{mk, short}, Ta.InLine{i, m}, C.Head{True{}, item, quick, due, g})), C.when(Bool.not(Nat.is_eq(i, it)), Ta.val(Ta.Of{mk, short}, Ta.InLine{i, m}, C.Head{False{}, item, quick, due, g})), Co.ones_of(Ta.Of{mk, short}, C.Head{True{}, item, quick, due, g}, it, m, r, 1n+i), Co.ones_of(Ta.Of{mk, short}, C.Head{False{}, item, quick, due, g}, it, m, r, 1n+i), {==}, head_ones(Ta.Of{mk, short}, item, quick, due, g, it, m, r, 1n+i))

def drain_ones(+q: Ta.Of, +quick: Bool, +side: Bool, +due: Dr.Due, +d: Dr.Due, +s: Nat, +it: Nat, +m: Nat, n: Nat, +i: Nat) -> {Co.ones_of(q, C.Drain{True{}, quick, side, due, s}, it, m, n, i) == Co.ones_of(q, C.Drain{False{}, quick, side, d, s}, it, m, n, i) : +List<Nat>}:
  match q n:
    case Ta.Of{+mk, +short} 0n:
      {==}
    case Ta.Of{+mk, +short} 1n++r:
      Co.cons_is(C.when(Bool.not(Nat.is_eq(i, it)), Ta.val(Ta.Of{mk, short}, Ta.InLine{i, m}, C.Drain{True{}, quick, side, due, s})), C.when(Bool.not(Nat.is_eq(i, it)), Ta.val(Ta.Of{mk, short}, Ta.InLine{i, m}, C.Drain{False{}, quick, side, d, s})), Co.ones_of(Ta.Of{mk, short}, C.Drain{True{}, quick, side, due, s}, it, m, r, 1n+i), Co.ones_of(Ta.Of{mk, short}, C.Drain{False{}, quick, side, d, s}, it, m, r, 1n+i), {==}, drain_ones(Ta.Of{mk, short}, quick, side, due, d, s, it, m, r, 1n+i))

def idle_ones(+q: Ta.Of, +it: Nat, +m: Nat, n: Nat, +i: Nat) -> {Co.ones_of(q, C.Idle{True{}}, it, m, n, i) == Co.ones_of(q, C.Idle{False{}}, it, m, n, i) : +List<Nat>}:
  match q n:
    case Ta.Of{+mk, +short} 0n:
      {==}
    case Ta.Of{+mk, +short} 1n++r:
      Co.cons_is(C.when(Bool.not(Nat.is_eq(i, it)), 0n), C.when(Bool.not(Nat.is_eq(i, it)), 0n), Co.ones_of(Ta.Of{mk, short}, C.Idle{True{}}, it, m, r, 1n+i), Co.ones_of(Ta.Of{mk, short}, C.Idle{False{}}, it, m, r, 1n+i), {==}, idle_ones(Ta.Of{mk, short}, it, m, r, 1n+i))

# ---- A belt ----

def belt_as(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +quick: Bool, +ep: {p == Sp.belt_part(quick, p) : G.Part}, +ec: {c == Sp.belt_cell(c) : G.Cell},
  h: Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.roll(Sp.load_of(c), Sp.nap_of(c), C.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w)))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w))):
  %Equal.sym(G.Part, p, Sp.belt_part(quick, p), ep) : Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{_}, c, S.h_parts(e), t, i, w)))
  %Equal.sym(G.Cell, c, Sp.belt_cell(c), ec) : Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Track{C.speed(quick), Sp.armored_of(p), Sp.rot_of(p), Sp.front_of(p), False{}}}, _, S.h_parts(e), t, i, w)))
  h

def empty_row(+o: U32, +v: Nat, +c: Nat, +it: Nat, load: G.Load, +h: Sp.Row(o, v, c, it, Dr.D0{}, load)) -> {load == G.Empty{} : G.Load}:
  match load:
    case G.Empty{}:
      {==}
    case G.One{+a, +p}:
      Empty.absurd({G.One{a, p} == G.Empty{} : G.Load}, h)
    case G.Two{+a, +p, +b, +q}:
      Empty.absurd({G.Two{a, p, b, q} == G.Empty{} : G.Load}, h)
    case G.Three{+a, +p, +b, +q, +k, +r}:
      Empty.absurd({G.Three{a, p, b, q, k, r} == G.Empty{} : G.Load}, h)

def head_dozed(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +quick: Bool, +gg: Nat, +out: G.Work, +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Head{True{}, item, quick, Dr.D0{}, gg}} : Maybe<&2, C.Spot>}, h: Dz.Dozed(e, i, C.Head{False{}, item, quick, Dr.D0{}, gg}, xs, n, top, Sl.sold_of(w), out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (s1, h1) = h
  (f1, so) = h1
  (List.set(&2, C.Spot, xs, i, C.Head{False{}, item, quick, Dr.D0{}, gg}), (s1, (Ta.outlets_same(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n, i, C.Head{True{}, item, quick, Dr.D0{}, gg}, C.Head{False{}, item, quick, Dr.D0{}, gg}, get, {==}, ou), (f1, Le.level_set(e, warm, v, xs, w, out, i, C.Head{True{}, item, quick, Dr.D0{}, gg}, C.Head{False{}, item, quick, Dr.D0{}, gg}, item, get, {==}, head_ones(S.h_q(e), item, quick, Dr.D0{}, gg, item, Sp.r_m(S.h_r(e)), Sc.items(e), 0n), {==}, {==},
    (%Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), so) : T.Le(Nat.add(Ta.val(S.h_q(e), Ta.Worth{}, C.Head{True{}, item, quick, Dr.D0{}, gg}), Nat.mul(G.ticks_of(Fm.mk_of(e)), Sl.sold_of(w))), Nat.add(Ta.val(S.h_q(e), Ta.Worth{}, C.Head{False{}, item, quick, Dr.D0{}, gg}), Nat.mul(G.ticks_of(Fm.mk_of(e)), _)))
      A.le_refl(Nat.add(Ta.val(S.h_q(e), Ta.Worth{}, C.Head{True{}, item, quick, Dr.D0{}, gg}), Nat.mul(G.ticks_of(Fm.mk_of(e)), Sl.sold_of(w))))), le)))))

def drain_dozed(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +quick: Bool, +side: Bool, +s: Nat, +out: G.Work, +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Drain{True{}, quick, side, Dr.D0{}, s}} : Maybe<&2, C.Spot>}, h: Dz.Dozed(e, i, C.Drain{False{}, quick, side, Dr.D0{}, s}, xs, n, top, Sl.sold_of(w), out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (s1, h1) = h
  (f1, so) = h1
  (List.set(&2, C.Spot, xs, i, C.Drain{False{}, quick, side, Dr.D0{}, s}), (s1, (Ta.outlets_same(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n, i, C.Drain{True{}, quick, side, Dr.D0{}, s}, C.Drain{False{}, quick, side, Dr.D0{}, s}, get, {==}, ou), (f1, Le.level_set(e, warm, v, xs, w, out, i, C.Drain{True{}, quick, side, Dr.D0{}, s}, C.Drain{False{}, quick, side, Dr.D0{}, s}, G.makes_of(Sp.r_mk(S.h_r(e))), get, {==}, drain_ones(S.h_q(e), quick, side, Dr.D0{}, Dr.D0{}, s, G.makes_of(Sp.r_mk(S.h_r(e))), Sp.r_m(S.h_r(e)), Sc.items(e), 0n), {==}, {==},
    (%Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), so) : T.Le(Nat.add(Ta.val(S.h_q(e), Ta.Worth{}, C.Drain{True{}, quick, side, Dr.D0{}, s}), Nat.mul(G.ticks_of(Fm.mk_of(e)), Sl.sold_of(w))), Nat.add(Ta.val(S.h_q(e), Ta.Worth{}, C.Drain{False{}, quick, side, Dr.D0{}, s}), Nat.mul(G.ticks_of(Fm.mk_of(e)), _)))
      A.le_refl(Nat.add(Ta.val(S.h_q(e), Ta.Worth{}, C.Drain{True{}, quick, side, Dr.D0{}, s}), Nat.mul(G.ticks_of(Fm.mk_of(e)), Sl.sold_of(w))))), le)))))

def idle_dozed(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +out: G.Work, +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Idle{True{}}} : Maybe<&2, C.Spot>}, h: Dz.Dozed(e, i, C.Idle{False{}}, xs, n, top, Sl.sold_of(w), out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (s1, h1) = h
  (f1, so) = h1
  (List.set(&2, C.Spot, xs, i, C.Idle{False{}}), (s1, (Ta.outlets_same(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n, i, C.Idle{True{}}, C.Idle{False{}}, get, {==}, ou), (f1, Le.level_set(e, warm, v, xs, w, out, i, C.Idle{True{}}, C.Idle{False{}}, G.makes_of(Sp.r_mk(S.h_r(e))), get, {==}, idle_ones(S.h_q(e), G.makes_of(Sp.r_mk(S.h_r(e))), Sp.r_m(S.h_r(e)), Sc.items(e), 0n), {==}, {==},
    (%Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), so) : T.Le(Nat.add(Ta.val(S.h_q(e), Ta.Worth{}, C.Idle{True{}}), Nat.mul(G.ticks_of(Fm.mk_of(e)), Sl.sold_of(w))), Nat.add(Ta.val(S.h_q(e), Ta.Worth{}, C.Idle{False{}}), Nat.mul(G.ticks_of(Fm.mk_of(e)), _)))
      A.le_refl(Nat.add(Ta.val(S.h_q(e), Ta.Worth{}, C.Idle{True{}}), Nat.mul(G.ticks_of(Fm.mk_of(e)), Sl.sold_of(w))))), le)))))

def head_put(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +zs: +List<C.Spot>, +out: G.Work, +s2: Pu.Stand(e, None{}, zs, out), +o2: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), zs, 0n, 0n), +f2: Pu.Fuel(n, 1n+top, out), +l2: Sc.Level(e, warm, v, zs, out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (zs, (s2, (o2, (fuel_more(n, 1n+top, out, f2), l2))))

# ---- An outlet ----

def sold_num(+t: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {Nat.add(c, d) == Nat.add(a, b) : Nat}) -> T.Le(Nat.add(Nat.mul(t, b), Nat.mul(t, a)), Nat.add(Nat.mul(t, d), Nat.mul(t, c))):
  %A.mul_add(t, b, a) : T.Le(_, Nat.add(Nat.mul(t, d), Nat.mul(t, c)))
  %A.mul_add(t, d, c) : T.Le(Nat.mul(t, Nat.add(b, a)), _)
  %A.add_comm(a, b) : T.Le(Nat.mul(t, _), Nat.mul(t, Nat.add(d, c)))
  %A.add_comm(c, d) : T.Le(Nat.mul(t, Nat.add(a, b)), Nat.mul(t, _))
  A.mul_le_mul_l(t, Nat.add(a, b), Nat.add(c, d), A.le_of_eq(Nat.add(a, b), Nat.add(c, d), Equal.sym(Nat, Nat.add(c, d), Nat.add(a, b), e)))

def drain_done(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +out: G.Work, +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Drain{True{}, quick, side, due, s}} : Maybe<&2, C.Spot>},
  h: Sl.Sold(e, i, quick, side, s, xs, n, top, Nat.add(Sl.sold_of(w), Dr.many(due)), out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (+d, h1) = h
  (s1, h2) = h1
  (f1, so) = h2
  (List.set(&2, C.Spot, xs, i, C.Drain{False{}, quick, side, d, s}), (s1, (Ta.outlets_same(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n, i, C.Drain{True{}, quick, side, due, s}, C.Drain{False{}, quick, side, d, s}, get, {==}, ou), (fuel_more(n, 1n+top, out, f1),
    Le.level_set(e, warm, v, xs, w, out, i, C.Drain{True{}, quick, side, due, s}, C.Drain{False{}, quick, side, d, s}, G.makes_of(Sp.r_mk(S.h_r(e))), get, {==}, drain_ones(S.h_q(e), quick, side, due, d, s, G.makes_of(Sp.r_mk(S.h_r(e))), Sp.r_m(S.h_r(e)), Sc.items(e), 0n), {==}, {==}, sold_num(G.ticks_of(Fm.mk_of(e)), Sl.sold_of(w), Dr.many(due), Sl.sold_of(out), Dr.many(d), so), le)))))

def drain_goes(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +fi: Fm.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Drain{True{}, quick, side, due, s}} : Maybe<&2, C.Spot>}, +some: T.Le(1n, Dr.many(due)), +row: Sp.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), G.makes_of(Sp.r_mk(S.h_r(e))), due, Sp.load_of(c)), +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), C.whole(quick), C.apart(quick))), h: M.Both(M.Yes(Ok.is_con(Fm.ends(e, i, p, G.makes_of(Sp.r_mk(S.h_r(e)))))), M.Yes(D.every(D.Sells{G.makes_of(Sp.r_mk(S.h_r(e)))}, Fm.ends(e, i, p, G.makes_of(Sp.r_mk(S.h_r(e)))))))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.roll(Sp.load_of(c), Sp.nap_of(c), C.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w))):
  (con, ev) = h
  drain_done(e, B.warm_of(t), v, top, n, xs, w, i, quick, side, due, s, G.settle(i, G.roll(Sp.load_of(c), Sp.nap_of(c), C.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w)), ou, le, get,
    Sl.sell_rolls(e, t, i, Sp.front_of(p), Sp.rot_of(p), quick, side, due, s, xs, n, top, w, Sp.load_of(c), Sp.nap_of(c), z, Fm.firm_gears(e, t, z, fi), some, con, ev, row, tall, get, st, fu))

def drain_any(due: Dr.Due, +e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +quick: Bool, +side: Bool, +s: Nat, +fi: Fm.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Drain{True{}, quick, side, due, s}} : Maybe<&2, C.Spot>}, +row: Sp.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), G.makes_of(Sp.r_mk(S.h_r(e))), due, Sp.load_of(c)), +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), C.whole(quick), C.apart(quick))), +si: M.Both(M.Yes(Ok.is_con(Fm.ends(e, i, p, G.makes_of(Sp.r_mk(S.h_r(e)))))), M.Yes(D.every(D.Sells{G.makes_of(Sp.r_mk(S.h_r(e)))}, Fm.ends(e, i, p, G.makes_of(Sp.r_mk(S.h_r(e)))))))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.roll(Sp.load_of(c), Sp.nap_of(c), C.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w))):
  match due:
    case Dr.D0{}:
      (%Equal.sym(G.Load, Sp.load_of(c), G.Empty{}, empty_row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), G.makes_of(Sp.r_mk(S.h_r(e))), Sp.load_of(c), row)) : Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.roll(_, Sp.nap_of(c), C.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w)))
        drain_dozed(e, B.warm_of(t), v, top, n, xs, w, i, quick, side, s, G.settle(i, G.roll(G.Empty{}, Sp.nap_of(c), C.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, w)), ou, le, get, Dz.drain_dozes(e, t, i, C.speed(quick), M.one(), B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}, quick, side, s, xs, w, n, top, Sp.nap_of(c), get, st, fu)))
    case Dr.D1{+a}:
      drain_goes(e, t, z, v, top, n, xs, w, i, p, c, quick, side, Dr.D1{a}, s, fi, st, ou, fu, le, get, {==}, row, tall, si)
    case Dr.D2{+a, +b}:
      drain_goes(e, t, z, v, top, n, xs, w, i, p, c, quick, side, Dr.D2{a, b}, s, fi, st, ou, fu, le, get, {==}, row, tall, si)
    case Dr.D3{+a, +b, +d}:
      drain_goes(e, t, z, v, top, n, xs, w, i, p, c, quick, side, Dr.D3{a, b, d}, s, fi, st, ou, fu, le, get, {==}, row, tall, si)

def visit_drain(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +fi: Fm.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Drain{True{}, quick, side, due, s}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}, +si: Fm.Site(e, i, p, C.Drain{True{}, quick, side, due, s}), fit: Sp.Fit(S.h_r(e), p, C.Drain{True{}, quick, side, due, s}, c, c0)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w))):
  (a, x1) = fit
  (runs, x2) = x1
  (ep, y1) = runs
  (ec, y2) = y1
  (row, y3) = y2
  (tall, y4) = y3
  belt_as(e, t, z, v, top, n, w, i, p, c, quick, ep, ec, drain_any(due, e, t, z, v, top, n, xs, w, i, p, c, quick, side, s, fi, st, ou, fu, le, get, row, tall, si))

# ---- A belt nobody uses ----

def idle_goes(p: G.Part, +e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +nap: Nat, +tr: M.Yes(Sp.is_track(p)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Idle{True{}}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, G.Belt{G.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))):
  match p:
    case G.Track{+speed, +armored, +rot, +front, +aligned}:
      idle_dozed(e, B.warm_of(t), v, top, n, xs, w, i, G.settle(i, G.roll(G.Empty{}, nap, speed, G.limit(aligned, front, G.cells_of(w)), S.h_parts(e), t, B.Lane{i, front, rot}, w)), ou, le, get,
        Dz.idle_dozes(e, t, i, speed, G.limit(aligned, front, G.cells_of(w)), B.Lane{i, front, rot}, xs, w, n, top, nap, G.Track{speed, armored, rot, front, aligned}, gp, tr, get, st, fu))
    case G.Oven{+u0, +u1l, +u1, +u2, +u3}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Oven{u0, u1l, u1, u2, u3}}, G.Belt{G.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Hub{+u0}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Hub{u0}}, G.Belt{G.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Cross{+u0}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Cross{u0}}, G.Belt{G.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Span{+u0, +u1, +u2, +u3, +u4}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Span{u0, u1, u2, u3, u4}}, G.Belt{G.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Gate{+u0, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Gate{u0, u1, u2}}, G.Belt{G.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Lifter{+u0, +u1k, +u1g, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Lifter{u0, u1k, u1g, u1, u2}}, G.Belt{G.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Stack{+u0, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Stack{u0, u1, u2}}, G.Belt{G.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Sink{+goal}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Sink{goal}}, G.Belt{G.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Fixed{}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Fixed{}}, G.Belt{G.Empty{}, M.one(), nap}, S.h_parts(e), t, i, w))), M.clash(tr))

def still_goes(p: G.Part, +e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +tr: M.Yes(Sp.is_end(p)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Idle{True{}}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, G.Still{}, S.h_parts(e), t, i, w))):
  match p:
    case G.Track{+speed, +armored, +rot, +front, +aligned}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Track{speed, armored, rot, front, aligned}}, G.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Oven{+u0, +u1l, +u1, +u2, +u3}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Oven{u0, u1l, u1, u2, u3}}, G.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Hub{+u0}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Hub{u0}}, G.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Cross{+u0}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Cross{u0}}, G.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Span{+u0, +u1, +u2, +u3, +u4}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Span{u0, u1, u2, u3, u4}}, G.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Gate{+u0, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Gate{u0, u1, u2}}, G.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Lifter{+u0, +u1k, +u1g, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Lifter{u0, u1k, u1g, u1, u2}}, G.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Stack{+u0, +u1, +u2}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{G.Stack{u0, u1, u2}}, G.Still{}, S.h_parts(e), t, i, w))), M.clash(tr))
    case G.Sink{+goal}:
      idle_dozed(e, B.warm_of(t), v, top, n, xs, w, i, G.settle(i, G.Moved{G.Still{}, w}), ou, le, get, Dz.idle_ends(e, i, xs, w, n, top, G.Sink{goal}, G.Still{}, gp, Inr{({==}, {==})}, get, st, fu))
    case G.Fixed{}:
      idle_dozed(e, B.warm_of(t), v, top, n, xs, w, i, G.settle(i, G.Moved{G.Still{}, w}), ou, le, get, Dz.idle_ends(e, i, xs, w, n, top, G.Fixed{}, G.Still{}, gp, Inr{({==}, {==})}, get, st, fu))

def visit_lazy(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fi: Fm.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Idle{True{}}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}, +si: Fm.Site(e, i, p, C.Idle{True{}}), fit: Sp.Lazy(p, c)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w))):
  match fit:
    case Inl{x}:
      (tr, ec) = x
      %Equal.sym(G.Cell, c, G.Belt{G.Empty{}, M.one(), Sp.nap_of(c)}, ec) : Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, _, S.h_parts(e), t, i, w)))
      idle_goes(p, e, t, v, top, n, xs, w, i, Sp.nap_of(c), tr, st, ou, fu, le, get, gp)
    case Inr{x}:
      (tr, ec) = x
      %Equal.sym(G.Cell, c, G.Still{}, ec) : Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, _, S.h_parts(e), t, i, w)))
      still_goes(p, e, t, v, top, n, xs, w, i, tr, st, ou, fu, le, get, gp)

def visit_idle(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fi: Fm.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Idle{True{}}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}, +si: Fm.Site(e, i, p, C.Idle{True{}}), fit: Sp.Fit(S.h_r(e), p, C.Idle{True{}}, c, c0)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w))):
  (a, x1) = fit
  visit_lazy(e, t, z, v, top, n, xs, w, i, p, c, c0, fi, st, ou, fu, le, get, gp, go, si, x1)

def after_more(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +out: G.Work, h: Sc.After(e, warm, v, n, top, out)) -> Sc.After(e, warm, v, 2n+n, top, out):
  (zs, h1) = h
  (s2, h2) = h1
  (o2, h3) = h2
  (f2, l2) = h3
  head_put(e, warm, v, top, n, zs, out, s2, o2, f2, l2)
