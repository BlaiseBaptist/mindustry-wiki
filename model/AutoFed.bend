import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./AutoCaps.bend as Ca
import ./AutoInlet.bend as In
import ./AutoLine.bend as Li
import ./AutoMorn.bend as Mr
import ./AutoNight.bend as Ni
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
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

def grew(+m: Nat, +w: Nat, +g: Nat, +h: Nat, +k: Nat, +owed: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat,
  +e: {Nat.add(b, Nat.add(Nat.mul(Nat.mul(m, w), u), g)) == Nat.add(a, Nat.add(Nat.mul(Nat.mul(m, w), v), h)) : Nat}, +mn: {v == Nat.add(k, u) : Nat}, +wn: T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, Nat.mul(m, w))))) -> T.Le(Nat.add(a, owed), b):
  +q = {Nat.mul(m, w) : Nat}
  +e2 = {Equal.trans(Nat, Nat.add(b, Nat.add(Nat.mul(q, u), g)), Nat.add(a, Nat.add(Nat.mul(q, v), h)), Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), e,
    Equal.cong(Nat, Nat, y => Nat.add(a, Nat.add(y, h)), Nat.mul(q, v), Nat.add(Nat.mul(k, q), Nat.mul(q, u)),
      Equal.trans(Nat, Nat.mul(q, v), Nat.mul(q, Nat.add(k, u)), Nat.add(Nat.mul(k, q), Nat.mul(q, u)), Equal.cong(Nat, Nat, y => Nat.mul(q, y), v, Nat.add(k, u), mn),
        Equal.trans(Nat, Nat.mul(q, Nat.add(k, u)), Nat.add(Nat.mul(q, k), Nat.mul(q, u)), Nat.add(Nat.mul(k, q), Nat.mul(q, u)), A.mul_add(q, k, u), Equal.cong(Nat, Nat, y => Nat.add(y, Nat.mul(q, u)), Nat.mul(q, k), Nat.mul(k, q), A.mul_comm(q, k))))))
    : {Nat.add(b, Nat.add(Nat.mul(q, u), g)) == Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)) : Nat}}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{6n}, T.V{5n}}, T.V{4n}}}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{3n}}}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{6n}}}], [a, owed, b, g, h, Nat.mul(q, u), Nat.mul(k, q)],
    (A.le_of_eq(Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), Nat.add(b, Nat.add(Nat.mul(q, u), g)), Equal.sym(Nat, Nat.add(b, Nat.add(Nat.mul(q, u), g)), Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), e2)), (wn, Unit{})), {==})

def went_grew(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, w: Li.Went(g, owed, q, k, h)) -> T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))):
  (a, b) = w
  (c, d) = b
  c

# ---- After the second feed ----

def gears_at(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +z: Pu.Sizes, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +h: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z)) -> Pu.Gears(S.h_r(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}), z):
  h

# w: the work after both.
def both_in(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +st0: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ou0: Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n), +fu0: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ye0: {Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}, +di0: {Ta.sum(xs, Ta.Did{}) == 0n : Nat}, +frc: Bool, +duc: Dr.Due, +getc: {List.get(&2, Sp.Spot, xs, jc) == Some{Sp.Head{frc, M.Coal{}, qc, duc, gc}} : Maybe<&2, Sp.Spot>}, +cac: Li.Calm(gc, owed, Nat.mul(m, 40n), Sp.room(qc, False{}), 0n, Dr.rear(duc)), +frs: Bool, +dus: Dr.Due, +gets: {List.get(&2, Sp.Spot, xs, js) == Some{Sp.Head{frs, M.Sand{}, qs, dus, gs}} : Maybe<&2, Sp.Spot>}, +cas: Li.Calm(gs, owed, Nat.mul(m, 20n), Sp.room(qs, False{}), 0n, Dr.rear(dus)), +w: B.Work, +fr1: Bool, +du1: Dr.Due, +h1: Nat, +k1: Nat, +r1: Nat, +a1: Li.Went(gc, owed, Nat.mul(m, 40n), k1, h1), +a2: Arr.Covered(h1, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(Nat.min(r1, 5n), 1n+p1), Dt.debt(r1, n1, p1, ca, d1))), +a3: {Dr.many(du1) == Nat.add(k1, Dr.many(duc)) : Nat}, +fr2: Bool, +du2: Dr.Due, +h2: Nat, +k2: Nat, +r2: Nat, +b1: Li.Went(gs, owed, Nat.mul(m, 20n), k2, h2), +b2: Arr.Covered(h2, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(Nat.min(r2, 5n), 1n+p2), Dt.debt(r2, n2, p2, sa, d2))), +b3: {Dr.many(du2) == Nat.add(k2, Dr.many(dus)) : Nat},
  +gets1: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js) == Some{Sp.Head{frs, M.Sand{}, qs, dus, gs}} : Maybe<&2, Sp.Spot>}, +st2: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Sp.Head{fr2, M.Sand{}, qs, du2, h2}), w), +fu2: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, w)) -> Pour2(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, r1, r2, w):
  +ys = {List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Sp.Head{fr2, M.Sand{}, qs, du2, h2}) : +List<Sp.Spot>}
  +ki = {Mr.kinds_in(p, parts, ts, o, g, vq, vs, m, owed, cells, now, Sp.Free{}, ys, w, st2) : {Pl.kinds_of(ys) == Pl.p_kinds(p) : +List<Sp.Spot>}}
  +g1 = {Ti.get_other(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, jc, Sp.Head{frs, M.Sand{}, qs, dus, gs}, Sp.Head{fr1, M.Coal{}, qc, du1, h1}, Sp.Head{fr2, M.Sand{}, qs, du2, h2}, gets1, Ta.get_set(xs, jc, Sp.Head{frc, M.Coal{}, qc, duc, gc}, Sp.Head{fr1, M.Coal{}, qc, du1, h1}, getc), {==}, {==}) : {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Sp.Head{fr2, M.Sand{}, qs, du2, h2}), jc) == Some{Sp.Head{fr1, M.Coal{}, qc, du1, h1}} : Maybe<&2, Sp.Spot>}}
  +g2 = {Ta.get_set(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Sp.Head{frs, M.Sand{}, qs, dus, gs}, Sp.Head{fr2, M.Sand{}, qs, du2, h2}, gets1) : {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Sp.Head{fr2, M.Sand{}, qs, du2, h2}), js) == Some{Sp.Head{fr2, M.Sand{}, qs, du2, h2}} : Maybe<&2, Sp.Spot>}}
  (h1, (h2, (ys, (Ti.stand_cap(p, parts, cells, ts, o, g, vq, vs, m, owed, now, Sp.Free{}, Sp.Tied{h1, h2}, ys, w,
      Ti.unders_two(ys, h1, h2,
        Ti.limits_solo(ys, jc, M.Coal{}, h1, fr1, qc, du1, h1, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(ys), Pl.p_kinds(p), ki) : M.Yes(Ti.solo(_, jc, M.Coal{}))
          lc), g1, A.le_refl(h1)),
        Ti.limits_solo(ys, js, M.Sand{}, h2, fr2, qs, du2, h2, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(ys), Pl.p_kinds(p), ki) : M.Yes(Ti.solo(_, js, M.Sand{}))
          ls), g2, A.le_refl(h2))), st2),
    (Ta.outlets_same(Pl.p_outs(p), List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), 0n, 0n, js, Sp.Head{frs, M.Sand{}, qs, dus, gs}, Sp.Head{fr2, M.Sand{}, qs, du2, h2}, gets1, {==}, Ta.outlets_same(Pl.p_outs(p), xs, 0n, 0n, jc, Sp.Head{frc, M.Coal{}, qc, duc, gc}, Sp.Head{fr1, M.Coal{}, qc, du1, h1}, getc, {==}, ou0)), (fu2,
      (Equal.trans(Nat, Ta.sum(ys, Ta.Yet{}), Ta.sum(xs, Ta.Yet{}), Pl.p_k(p), Equal.trans(Nat, Ta.sum(List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Sp.Head{fr2, M.Sand{}, qs, du2, h2}), Ta.Yet{}), Ta.sum(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), Ta.Yet{}), Ta.sum(xs, Ta.Yet{}), Ta.sum_same(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Ta.Yet{}, Sp.Head{frs, M.Sand{}, qs, dus, gs}, Sp.Head{fr2, M.Sand{}, qs, du2, h2}, gets1, {==}), Ta.sum_same(xs, jc, Ta.Yet{}, Sp.Head{frc, M.Coal{}, qc, duc, gc}, Sp.Head{fr1, M.Coal{}, qc, du1, h1}, getc, {==})), ye0), (Equal.trans(Nat, Ta.sum(ys, Ta.Did{}), Ta.sum(xs, Ta.Did{}), 0n, Equal.trans(Nat, Ta.sum(List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Sp.Head{fr2, M.Sand{}, qs, du2, h2}), Ta.Did{}), Ta.sum(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), Ta.Did{}), Ta.sum(xs, Ta.Did{}), Ta.sum_same(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Ta.Did{}, Sp.Head{frs, M.Sand{}, qs, dus, gs}, Sp.Head{fr2, M.Sand{}, qs, du2, h2}, gets1, {==}), Ta.sum_same(xs, jc, Ta.Did{}, Sp.Head{frc, M.Coal{}, qc, duc, gc}, Sp.Head{fr1, M.Coal{}, qc, du1, h1}, getc, {==})), di0), (Equal.trans(Nat, Ta.sum(List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Sp.Head{fr2, M.Sand{}, qs, du2, h2}), Ta.Worth{}), Ta.sum(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), Ta.Worth{}), Ta.sum(xs, Ta.Worth{}), Ta.sum_same(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Ta.Worth{}, Sp.Head{frs, M.Sand{}, qs, dus, gs}, Sp.Head{fr2, M.Sand{}, qs, du2, h2}, gets1, {==}), Ta.sum_same(xs, jc, Ta.Worth{}, Sp.Head{frc, M.Coal{}, qc, duc, gc}, Sp.Head{fr1, M.Coal{}, qc, du1, h1}, getc, {==})),
        ((%Equal.sym(Nat, Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Ta.sum(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), Ta.InLine{M.Coal{}, m}), Ta.sum_same(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Ta.InLine{M.Coal{}, m}, Sp.Head{frs, M.Sand{}, qs, dus, gs}, Sp.Head{fr2, M.Sand{}, qs, du2, h2}, gets1, {==})) : T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Coal{}, m}), owed), _)
            grew(m, 40n, gc, h1, k1, owed, Ta.sum(xs, Ta.InLine{M.Coal{}, m}), Ta.sum(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), Ta.InLine{M.Coal{}, m}), Dr.many(duc), Dr.many(du1), Ta.sum_set(xs, jc, Ta.InLine{M.Coal{}, m}, Sp.Head{frc, M.Coal{}, qc, duc, gc}, Sp.Head{fr1, M.Coal{}, qc, du1, h1}, getc), a3, went_grew(gc, owed, Nat.mul(m, 40n), k1, h1, a1))),
          ((%Ta.sum_same(xs, jc, Ta.InLine{M.Sand{}, m}, Sp.Head{frc, M.Coal{}, qc, duc, gc}, Sp.Head{fr1, M.Coal{}, qc, du1, h1}, getc, {==}) : T.Le(Nat.add(_, owed), Ta.sum(ys, Ta.InLine{M.Sand{}, m}))
              grew(m, 20n, gs, h2, k2, owed, Ta.sum(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), Ta.InLine{M.Sand{}, m}), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Dr.many(dus), Dr.many(du2), Ta.sum_set(List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, Ta.InLine{M.Sand{}, m}, Sp.Head{frs, M.Sand{}, qs, dus, gs}, Sp.Head{fr2, M.Sand{}, qs, du2, h2}, gets1), b3, went_grew(gs, owed, Nat.mul(m, 20n), k2, h2, b1))),
            (a2, b2))))))))))))

# ---- The second feed ----

def sand_in(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +st0: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ou0: Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n), +fu0: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ye0: {Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}, +di0: {Ta.sum(xs, Ta.Did{}) == 0n : Nat}, +frc: Bool, +duc: Dr.Due, +getc: {List.get(&2, Sp.Spot, xs, jc) == Some{Sp.Head{frc, M.Coal{}, qc, duc, gc}} : Maybe<&2, Sp.Spot>}, +cac: Li.Calm(gc, owed, Nat.mul(m, 40n), Sp.room(qc, False{}), 0n, Dr.rear(duc)), +frs: Bool, +dus: Dr.Due, +gets: {List.get(&2, Sp.Spot, xs, js) == Some{Sp.Head{frs, M.Sand{}, qs, dus, gs}} : Maybe<&2, Sp.Spot>}, +cas: Li.Calm(gs, owed, Nat.mul(m, 20n), Sp.room(qs, False{}), 0n, Dr.rear(dus)), +fr1: Bool, +du1: Dr.Due, +h1: Nat, +k1: Nat, +r1: Nat, +a1: Li.Went(gc, owed, Nat.mul(m, 40n), k1, h1), +a2: Arr.Covered(h1, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(Nat.min(r1, 5n), 1n+p1), Dt.debt(r1, n1, p1, ca, d1))), +a3: {Dr.many(du1) == Nat.add(k1, Dr.many(duc)) : Nat}, +gets1: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js) == Some{Sp.Head{frs, M.Sand{}, qs, dus, gs}} : Maybe<&2, Sp.Spot>}, f: B.Fill, t2: In.Taken(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, B.tick_of(now, warm), z, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, M.Sand{}, qs, ens, dis, bas, frs, dus, gs, 1n+top, n2, p2, sa, d2, f)) -> Pour2(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, r1, In.rest_of(f), work_of(f)):
  match f:
    case B.Fill{+r2, +k2, +w2}:
      (+h2, x1) = t2
      (+du2, x2) = x1
      (+fr2, x3) = x2
      (st2, x4) = x3
      (hm, x5) = x4
      (b1, x6) = x5
      (b2, x7) = x6
      (b3, x8) = x7
      (dn, fu2) = x8
      both_in(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, st0, ou0, fu0, ye0, di0, frc, duc, getc, cac, frs, dus, gets, cas, w2, fr1, du1, h1, k1, r1, a1, a2, a3, fr2, du2, h2, k2, r2, b1, b2, b3, gets1, st2, fu2)

def sand_go(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +st0: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ou0: Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n), +fu0: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ye0: {Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}, +di0: {Ta.sum(xs, Ta.Did{}) == 0n : Nat}, +frc: Bool, +duc: Dr.Due, +getc: {List.get(&2, Sp.Spot, xs, jc) == Some{Sp.Head{frc, M.Coal{}, qc, duc, gc}} : Maybe<&2, Sp.Spot>}, +cac: Li.Calm(gc, owed, Nat.mul(m, 40n), Sp.room(qc, False{}), 0n, Dr.rear(duc)), +frs: Bool, +dus: Dr.Due, +gets: {List.get(&2, Sp.Spot, xs, js) == Some{Sp.Head{frs, M.Sand{}, qs, dus, gs}} : Maybe<&2, Sp.Spot>}, +cas: Li.Calm(gs, owed, Nat.mul(m, 20n), Sp.room(qs, False{}), 0n, Dr.rear(dus)), +fr1: Bool, +du1: Dr.Due, +h1: Nat, +k1: Nat, +r1: Nat, +a1: Li.Went(gc, owed, Nat.mul(m, 40n), k1, h1), +a2: Arr.Covered(h1, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(Nat.min(r1, 5n), 1n+p1), Dt.debt(r1, n1, p1, ca, d1))), +a3: {Dr.many(du1) == Nat.add(k1, Dr.many(duc)) : Nat}, +w1x: B.Work, +v1: Arr.Covered(gc, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(l1, 1n+p1), d1)), +u1: T.Le(Nat.mul(owed, 1n+p1), Nat.mul(Nat.mul(m, 40n), n1)), +w1: T.Le(d1, p1), +v2: Arr.Covered(gs, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(l2, 1n+p2), d2)), +u2: T.Le(Nat.mul(owed, 1n+p2), Nat.mul(Nat.mul(m, 20n), n2)), +w2: T.Le(d2, p2), +low2: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, w1x})), n2, p2, sa, d2), p2),
  +st1: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), w1x), +dn1: {Se.done_of(w1x) == Nil{} : +List<Nat>}, +fu1: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, w1x)) -> Pour2(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, r1, In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, w1x})), work_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, w1x}))):
  +gets1 = {Ti.get_other(xs, jc, js, Sp.Head{frc, M.Coal{}, qc, duc, gc}, Sp.Head{frs, M.Sand{}, qs, dus, gs}, Sp.Head{fr1, M.Coal{}, qc, du1, h1}, getc, gets, {==}, {==}) : {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js) == Some{Sp.Head{frs, M.Sand{}, qs, dus, gs}} : Maybe<&2, Sp.Spot>}}
  sand_in(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, st0, ou0, fu0, ye0, di0, frc, duc, getc, cac, frs, dus, gets, cas, fr1, du1, h1, k1, r1, a1, a2, a3, gets1, B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, w1x}),
    In.inlet_is(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, B.tick_of(now, warm), z, List.set(&2, Sp.Spot, xs, jc, Sp.Head{fr1, M.Coal{}, qc, du1, h1}), js, M.Sand{}, qs, ens, dis, bas, frs, dus, gs, 1n+top, sa, n2, p2, l2, d2, Pl.p_k(p), w1x, {==}, gears_at(p, parts, ts, o, g, vq, vs, m, owed, z, cells, now, Sp.Free{}, gears), some, hw, {==}, os, vs2, ws, gets1, cas, st1, dn1, fu1, v2, u2, w2, low2))

def coal_in(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +st0: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ou0: Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n), +fu0: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), +ye0: {Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}, +di0: {Ta.sum(xs, Ta.Did{}) == 0n : Nat}, +frc: Bool, +duc: Dr.Due, +getc: {List.get(&2, Sp.Spot, xs, jc) == Some{Sp.Head{frc, M.Coal{}, qc, duc, gc}} : Maybe<&2, Sp.Spot>}, +cac: Li.Calm(gc, owed, Nat.mul(m, 40n), Sp.room(qc, False{}), 0n, Dr.rear(duc)), +frs: Bool, +dus: Dr.Due, +gets: {List.get(&2, Sp.Spot, xs, js) == Some{Sp.Head{frs, M.Sand{}, qs, dus, gs}} : Maybe<&2, Sp.Spot>}, +cas: Li.Calm(gs, owed, Nat.mul(m, 20n), Sp.room(qs, False{}), 0n, Dr.rear(dus)), +v1: Arr.Covered(gc, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(l1, 1n+p1), d1)), +u1: T.Le(Nat.mul(owed, 1n+p1), Nat.mul(Nat.mul(m, 40n), n1)), +w1: T.Le(d1, p1), +v2: Arr.Covered(gs, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(l2, 1n+p2), d2)), +u2: T.Le(Nat.mul(owed, 1n+p2), Nat.mul(Nat.mul(m, 20n), n2)), +w2: T.Le(d2, p2), f: B.Fill, +low2: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(f)})), n2, p2, sa, d2), p2), t1: In.Taken(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, B.tick_of(now, warm), z, xs, jc, M.Coal{}, qc, enc, dic, bac, frc, duc, gc, 1n+top, n1, p1, ca, d1, f)) -> Pour2(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, In.rest_of(f), In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(f)})), work_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(f)}))):
  match f:
    case B.Fill{+r1, +k1, +wx}:
      (+h1, x1) = t1
      (+du1, x2) = x1
      (+fr1, x3) = x2
      (st1, x4) = x3
      (hm, x5) = x4
      (a1, x6) = x5
      (a2, x7) = x6
      (a3, x8) = x7
      (dn, fu1) = x8
      sand_go(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, st0, ou0, fu0, ye0, di0, frc, duc, getc, cac, frs, dus, gets, cas, fr1, du1, h1, k1, r1, a1, a2, a3, wx, v1, u1, w1, v2, u2, w2, low2, st1, dn, fu1)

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
  for +qc: Bool
  for +js: Nat
  for +qs: Bool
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
  for +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}
  for +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}
  for +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{}))
  for +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{}))
  for +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc))
  for +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs))
  for +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{})))
  for +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{})))
  for +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{})))
  for +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{})))
  for +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p))
  for +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts)))
  for +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}
  for +some: T.Le(1n, m)
  for +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p)))
  for +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z)
  for +st0: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}})
  for +ou0: Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n)
  for +fu0: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, B.Work{cells, Nil{}, order, 0n, False{}, False{}})
  for +ye0: {Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}
  for +di0: {Ta.sum(xs, Ta.Did{}) == 0n : Nat}
  for +frc: Bool
  for +duc: Dr.Due
  for +getc: {List.get(&2, Sp.Spot, xs, jc) == Some{Sp.Head{frc, M.Coal{}, qc, duc, gc}} : Maybe<&2, Sp.Spot>}
  for +cac: Li.Calm(gc, owed, Nat.mul(m, 40n), Sp.room(qc, False{}), 0n, Dr.rear(duc))
  for +frs: Bool
  for +dus: Dr.Due
  for +gets: {List.get(&2, Sp.Spot, xs, js) == Some{Sp.Head{frs, M.Sand{}, qs, dus, gs}} : Maybe<&2, Sp.Spot>}
  for +cas: Li.Calm(gs, owed, Nat.mul(m, 20n), Sp.room(qs, False{}), 0n, Dr.rear(dus))
  for +v1: Arr.Covered(gc, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(l1, 1n+p1), d1))
  for +u1: T.Le(Nat.mul(owed, 1n+p1), Nat.mul(Nat.mul(m, 40n), n1))
  for +w1: T.Le(d1, p1)
  for +v2: Arr.Covered(gs, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(l2, 1n+p2), d2))
  for +u2: T.Le(Nat.mul(owed, 1n+p2), Nat.mul(Nat.mul(m, 20n), n2))
  for +w2: T.Le(d2, p2)
  for +low1: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), n1, p1, ca, d1), p1)
  for +low2: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), n2, p2, sa, d2), p2)
  Pour2(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), work_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})))

def pour_is(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, st0, ou0, fu0, ye0, di0, frc, duc, getc, cac, frs, dus, gets, cas, v1, u1, w1, v2, u2, w2, low1, low2):
  coal_in(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, st0, ou0, fu0, ye0, di0, frc, duc, getc, cac, frs, dus, gets, cas, v1, u1, w1, v2, u2, w2, B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}), low2,
    In.inlet_is(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, B.tick_of(now, warm), z, xs, jc, M.Coal{}, qc, enc, dic, bac, frc, duc, gc, 1n+top, ca, n1, p1, l1, d1, Pl.p_k(p), B.Work{cells, Nil{}, order, 0n, False{}, False{}}, {==}, gears_at(p, parts, ts, o, g, vq, vs, m, owed, z, cells, now, Sp.Free{}, gears), some, hw, {==}, oc, vc, wc, getc, cac, st0, {==}, fu0, v1, u1, w1, low1))
