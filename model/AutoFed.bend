import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./AutoCaps.bend as Ca
import ./AutoInlet.bend as In
import ./AutoIntake.bend as Ik
import ./AutoKin.bend as Ki
import ./AutoLine.bend as Li
import ./AutoMorn.bend as Mr
import ./AutoNight.bend as Ni
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoScene.bend as Sc
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTally.bend as Ta
import ./AutoTie.bend as Ti
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./ThreeDebt.bend as Dt
import ./Timing.bend as T

# Both inlets, coal first: what the print is like before its blocks are updated.

def work_of(f: B.Fill) -> B.Work:
  match f:
    case B.Fill{rest, k, w}:
      w

# r1, r2: the items that are left at the inlets. h1, h2: the credits. ys: the
# spots. w: the work.
def Pour2(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +r1: Nat, +r2: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +h1 => Sigma<&2, &2, Nat, +h2 => Sigma<&2, &2, +List<Sp.Spot>, +ys => M.Both(Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Tied{h1, h2}}}, None{}, ys, w), M.Both(Ta.Outlets(Pl.p_outs(p), ys, 0n, 0n), M.Both(Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, w), M.Both({Ta.sum(ys, Ta.Yet{}) == Pl.p_k(p) : Nat}, M.Both({Ta.sum(ys, Ta.Did{}) == 0n : Nat}, M.Both({Ta.sum(ys, Ta.Worth{}) == Ta.sum(xs, Ta.Worth{}) : Nat}, M.Both(T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Coal{}, m}), owed), Ta.sum(ys, Ta.InLine{M.Coal{}, m})), M.Both(T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Sand{}, m}), owed), Ta.sum(ys, Ta.InLine{M.Sand{}, m})), M.Both(Arr.Covered(h1, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(Nat.min(r1, 5n), 1n+p1), Dt.debt(r1, n1, p1, ca, d1))), Arr.Covered(h2, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(Nat.min(r2, 5n), 1n+p2), Dt.debt(r2, n2, p2, sa, d2))))))))))))>>>

# ---- The books of a feed ----

def gears_at(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +z: Pu.Sizes, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +h: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z)) -> Pu.Gears(S.h_r(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}), z):
  h

# ---- After both ----

def both_in(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +ye0: {Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}, +di0: {Ta.sum(xs, Ta.Did{}) == 0n : Nat}, +r1: Nat, +h1: Nat, +ys1: +List<Sp.Spot>, +kin1: Ki.Kin(M.Coal{}, xs, ys1), +gr1: T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Coal{}, m}), owed), Ta.sum(ys1, Ta.InLine{M.Coal{}, m})), +cv1: Arr.Covered(h1, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(Nat.min(r1, 5n), 1n+p1), Dt.debt(r1, n1, p1, ca, d1))), +lm1: Ti.Limits(M.Coal{}, h1, ys1), +r2: Nat, +w: B.Work, +h2: Nat, +ys: +List<Sp.Spot>, +st: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, ys, w), +ou: Ta.Outlets(Pl.p_outs(p), ys, 0n, 0n), +fu: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, w), +kin2: Ki.Kin(M.Sand{}, ys1, ys), +gr2: T.Le(Nat.add(Ta.sum(ys1, Ta.InLine{M.Sand{}, m}), owed), Ta.sum(ys, Ta.InLine{M.Sand{}, m})), +cv2: Arr.Covered(h2, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(Nat.min(r2, 5n), 1n+p2), Dt.debt(r2, n2, p2, sa, d2))), +lm2: Ti.Limits(M.Sand{}, h2, ys)) -> Pour2(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, r1, r2, w):
  (h1, (h2, (ys, (Ti.stand_cap(p, parts, cells, ts, o, g, vq, vs, m, owed, now, Sp.Free{}, Sp.Tied{h1, h2}, ys, w,
      Ti.unders_two(ys, h1, h2, Ki.limits_kin(M.Sand{}, M.Coal{}, h1, ys1, ys, {==}, kin2, lm1), lm2), st),
    (ou, (fu,
      (Equal.trans(Nat, Ta.sum(ys, Ta.Yet{}), Ta.sum(xs, Ta.Yet{}), Pl.p_k(p), Equal.sym(Nat, Ta.sum(xs, Ta.Yet{}), Ta.sum(ys, Ta.Yet{}), Equal.trans(Nat, Ta.sum(xs, Ta.Yet{}), Ta.sum(ys1, Ta.Yet{}), Ta.sum(ys, Ta.Yet{}), Ki.kin_sum(Ta.Yet{}, M.Coal{}, xs, ys1, {==}, kin1), Ki.kin_sum(Ta.Yet{}, M.Sand{}, ys1, ys, {==}, kin2))), ye0),
      (Equal.trans(Nat, Ta.sum(ys, Ta.Did{}), Ta.sum(xs, Ta.Did{}), 0n, Equal.sym(Nat, Ta.sum(xs, Ta.Did{}), Ta.sum(ys, Ta.Did{}), Equal.trans(Nat, Ta.sum(xs, Ta.Did{}), Ta.sum(ys1, Ta.Did{}), Ta.sum(ys, Ta.Did{}), Ki.kin_sum(Ta.Did{}, M.Coal{}, xs, ys1, {==}, kin1), Ki.kin_sum(Ta.Did{}, M.Sand{}, ys1, ys, {==}, kin2))), di0),
      (Equal.sym(Nat, Ta.sum(xs, Ta.Worth{}), Ta.sum(ys, Ta.Worth{}), Equal.trans(Nat, Ta.sum(xs, Ta.Worth{}), Ta.sum(ys1, Ta.Worth{}), Ta.sum(ys, Ta.Worth{}), Ki.kin_sum(Ta.Worth{}, M.Coal{}, xs, ys1, {==}, kin1), Ki.kin_sum(Ta.Worth{}, M.Sand{}, ys1, ys, {==}, kin2))),
        ((%Ki.kin_sum(Ta.InLine{M.Coal{}, m}, M.Sand{}, ys1, ys, {==}, kin2) : T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Coal{}, m}), owed), _)
            gr1),
          ((%Equal.sym(Nat, Ta.sum(xs, Ta.InLine{M.Sand{}, m}), Ta.sum(ys1, Ta.InLine{M.Sand{}, m}), Ki.kin_sum(Ta.InLine{M.Sand{}, m}, M.Coal{}, xs, ys1, {==}, kin1)) : T.Le(Nat.add(_, owed), Ta.sum(ys, Ta.InLine{M.Sand{}, m}))
              gr2),
            (cv1, cv2))))))))))))

def sand_in(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +js: Nat, +ye0: {Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}, +di0: {Ta.sum(xs, Ta.Did{}) == 0n : Nat}, +r1: Nat, +h1: Nat, +ys1: +List<Sp.Spot>, +kin1: Ki.Kin(M.Coal{}, xs, ys1), +gr1: T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Coal{}, m}), owed), Ta.sum(ys1, Ta.InLine{M.Coal{}, m})), +cv1: Arr.Covered(h1, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(Nat.min(r1, 5n), 1n+p1), Dt.debt(r1, n1, p1, ca, d1))), +lm1: Ti.Limits(M.Coal{}, h1, ys1), f: B.Fill, x: Ik.Intake(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, ys1, js, M.Sand{}, gs, 1n+top, n2, p2, sa, d2, f)) -> Pour2(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, r1, In.rest_of(f), work_of(f)):
  match f:
    case B.Fill{+r2, +k2, +w}:
      (+h2, x1) = x
      (+ys, x2) = x1
      (st, x3) = x2
      (ou, x4) = x3
      (fu, x5) = x4
      (dn, x6) = x5
      (kin2, x7) = x6
      (gr2, x8) = x7
      (cv2, lm2) = x8
      both_in(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, ye0, di0, r1, h1, ys1, kin1, gr1, cv1, lm1, r2, w, h2, ys, st, ou, fu, kin2, gr2, cv2, lm2)

# The sand's line is what it was before the coal came.
def front_kin(+xs: +List<Sp.Spot>, +ys: +List<Sp.Spot>, +js: Nat, lip: Pl.Lip, +owed: Nat, +q: Nat, +g: Nat, +kin: Ki.Kin(M.Coal{}, xs, ys), h: Mr.Front(xs, js, M.Sand{}, lip, owed, q, g)) -> Mr.Front(ys, js, M.Sand{}, lip, owed, q, g):
  match lip:
    case Pl.Onto{+quick}:
      (+fresh, h1) = h
      (+due, h2) = h1
      (gl, ca) = h2
      (fresh, (due, (Ki.kin_get(M.Coal{}, xs, ys, js, M.Sand{}, Sp.Head{fresh, M.Sand{}, quick, due, g}, gl, {==}, {==}, {==}, kin), ca)))
    case Pl.Thru{+far}:
      (+n, h1) = h
      (+odd, h2) = h1
      (+had, h3) = h2
      (+n2, h4) = h3
      (+r, h5) = h4
      (gl, h6) = h5
      (gt, h7) = h6
      (n, (odd, (had, (n2, (r, (Ki.kin_get(M.Coal{}, xs, ys, js, M.Sand{}, Sp.Link{True{}, M.Sand{}, n, odd, had, far}, gl, {==}, {==}, {==}, kin),
        (Ki.kin_get(M.Coal{}, xs, ys, far, M.Sand{}, Sp.Tail{True{}, M.Sand{}, n2, r, g, js}, gt, {==}, {==}, {==}, kin), h7)))))))

def coal_in(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: Ti.Stem(Pl.p_kinds(p), jc, M.Coal{}, qc), +ks: Ti.Stem(Pl.p_kinds(p), js, M.Sand{}, qs), +lc: M.Yes(Ti.solo(Pl.p_kinds(p), Pl.holder(jc, qc), M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), Pl.holder(js, qs), M.Sand{})), +oc: M.Yes(Pl.lip_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.lip_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: Pl.Gives(parts, enc, jc, M.Coal{}, qc, dic, bac), +vs2: Pl.Gives(parts, ens, js, M.Sand{}, qs, dis, bas), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +lit: Sc.Lit(warm, cells), +st0: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ou0: Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n), +fu0: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ye0: {Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}, +di0: {Ta.sum(xs, Ta.Did{}) == 0n : Nat}, +frc: Mr.Front(xs, jc, M.Coal{}, qc, owed, Nat.mul(m, 40n), gc), +frs: Mr.Front(xs, js, M.Sand{}, qs, owed, Nat.mul(m, 20n), gs), +v1: Arr.Covered(gc, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(l1, 1n+p1), d1)), +u1: T.Le(Nat.mul(owed, 1n+p1), Nat.mul(Nat.mul(m, 40n), n1)), +w1: T.Le(d1, p1), +v2: Arr.Covered(gs, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(l2, 1n+p2), d2)), +u2: T.Le(Nat.mul(owed, 1n+p2), Nat.mul(Nat.mul(m, 20n), n2)), +w2: T.Le(d2, p2), f: B.Fill, +low2: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(f)})), n2, p2, sa, d2), p2), x: Ik.Intake(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, xs, jc, M.Coal{}, gc, 1n+top, n1, p1, ca, d1, f)) -> Pour2(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, In.rest_of(f), In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(f)})), work_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(f)}))):
  match f:
    case B.Fill{+r1, +k1, +w}:
      (+h1, x1) = x
      (+ys1, x2) = x1
      (st, x3) = x2
      (ou, x4) = x3
      (fu, x5) = x4
      (dn, x6) = x5
      (+kin1, x7) = x6
      (+gr1, x8) = x7
      (cv1, lm1) = x8
      sand_in(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, js, ye0, di0, r1, h1, ys1, kin1, gr1, cv1, lm1, B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, w}), Ik.intake_is(qs, S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, B.tick_of(now, warm), ys1, js, M.Sand{}, dis, bas, gs, 1n+top, sa, n2, p2, l2, d2, Pl.p_k(p), w, z, ens, {==}, gears_at(p, parts, ts, o, g, vq, vs, m, owed, z, cells, now, Sp.Free{}, gears), some, hw, {==}, os, vs2, ls, front_kin(xs, ys1, js, qs, owed, Nat.mul(m, 20n), gs, kin1, frs), ou, st, dn, fu, v2, u2, w2, low2))

law pour_is:
  for +p: Pl.Plan
  for +parts: +List<B.Part>
  for +ts: M.Timing
  for +o: U32
  for +g: U32
  for +vq: Nat
  for +vs: Nat
  for +m: Nat
  for +owed: Nat
  for +jc: Nat
  for +qc: Pl.Lip
  for +js: Nat
  for +qs: Pl.Lip
  for +enc: Maybe<&2, Nat>
  for +dic: Game.Rot
  for +bac: Nat
  for +ens: Maybe<&2, Nat>
  for +dis: Game.Rot
  for +bas: Nat
  for +z: Pu.Sizes
  for +top: Nat
  for +now: Nat
  for +warm: Bool
  for +cells: +List<B.Cell>
  for +order: +List<Nat>
  for +xs: +List<Sp.Spot>
  for +gc: Nat
  for +gs: Nat
  for +ca: Bool
  for +n1: Nat
  for +p1: Nat
  for +l1: Nat
  for +d1: Nat
  for +sa: Bool
  for +n2: Nat
  for +p2: Nat
  for +l2: Nat
  for +d2: Nat
  for +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z)
  for +kc: Ti.Stem(Pl.p_kinds(p), jc, M.Coal{}, qc)
  for +ks: Ti.Stem(Pl.p_kinds(p), js, M.Sand{}, qs)
  for +lc: M.Yes(Ti.solo(Pl.p_kinds(p), Pl.holder(jc, qc), M.Coal{}))
  for +ls: M.Yes(Ti.solo(Pl.p_kinds(p), Pl.holder(js, qs), M.Sand{}))
  for +oc: M.Yes(Pl.lip_ok(Pl.p_k(p), M.Coal{}, qc))
  for +os: M.Yes(Pl.lip_ok(Pl.p_k(p), M.Sand{}, qs))
  for +vc: Pl.Gives(parts, enc, jc, M.Coal{}, qc, dic, bac)
  for +vs2: Pl.Gives(parts, ens, js, M.Sand{}, qs, dis, bas)
  for +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p))
  for +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts)))
  for +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}
  for +some: T.Le(1n, m)
  for +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p)))
  for +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z)
  for +lit: Sc.Lit(warm, cells)
  for +st0: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}})
  for +ou0: Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n)
  for +fu0: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, B.Work{cells, Nil{}, order, 0n, False{}, False{}})
  for +ye0: {Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}
  for +di0: {Ta.sum(xs, Ta.Did{}) == 0n : Nat}
  for +frc: Mr.Front(xs, jc, M.Coal{}, qc, owed, Nat.mul(m, 40n), gc)
  for +frs: Mr.Front(xs, js, M.Sand{}, qs, owed, Nat.mul(m, 20n), gs)
  for +v1: Arr.Covered(gc, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(l1, 1n+p1), d1))
  for +u1: T.Le(Nat.mul(owed, 1n+p1), Nat.mul(Nat.mul(m, 40n), n1))
  for +w1: T.Le(d1, p1)
  for +v2: Arr.Covered(gs, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(l2, 1n+p2), d2))
  for +u2: T.Le(Nat.mul(owed, 1n+p2), Nat.mul(Nat.mul(m, 20n), n2))
  for +w2: T.Le(d2, p2)
  for +low1: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), n1, p1, ca, d1), p1)
  for +low2: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), n2, p2, sa, d2), p2)
  Pour2(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), work_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})))

def pour_is(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, few, big, mk, some, hw, gears, lit, st0, ou0, fu0, ye0, di0, frc, frs, v1, u1, w1, v2, u2, w2, low1, low2):
  coal_in(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, few, big, mk, some, hw, gears, lit, st0, ou0, fu0, ye0, di0, frc, frs, v1, u1, w1, v2, u2, w2, B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}), low2,
    Ik.intake_is(qc, S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, B.tick_of(now, warm), xs, jc, M.Coal{}, dic, bac, gc, 1n+top, ca, n1, p1, l1, d1, Pl.p_k(p), B.Work{cells, Nil{}, order, 0n, False{}, False{}}, z, enc, {==}, gears_at(p, parts, ts, o, g, vq, vs, m, owed, z, cells, now, Sp.Free{}, gears), some, hw, {==}, oc, vc, lc, frc, ou0, st0, {==}, fu0, v1, u1, w1, low1))
