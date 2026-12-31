import Base
import ./Arith.bend as A
import ./AutoCaps.bend as Ca
import ./AutoCount.bend as Co
import ./AutoFlow.bend as Fw
import ./AutoGauge.bend as Ga
import ./AutoGoes.bend as Go
import ./AutoMeal.bend as Ml
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoRun.bend as Ru
import ./AutoScene.bend as Sc
import ./AutoSell.bend as Sl
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoTall.bend as Tl
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# What the update of a block does to the numbers of the tick.

# ---- A smelter: the numbers ----

def why_not(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +warm: Bool, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +did: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +d: Bool, +ready: Bool, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Melt{True{}, did, o, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>},
  hr: {ready == False{} : Bool} -> {warm == False{} : Bool}, h: St.OneOf({d == True{} : Bool}, St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n))))) -> St.OneOf({d == True{} : Bool}, St.OneOf({warm == False{} : Bool}, St.OneOf(T.Le(1n+Sc.coal_of(e, xs), Nat.mul(Sp.r_m(S.h_r(e)), Sc.brim_of(e, M.Coal{}))), T.Le(1n+Sc.sand_of(e, xs), Nat.mul(Sp.r_m(S.h_r(e)), Sc.brim_of(e, M.Sand{})))))):
  match h:
    case Inl{x}:
      Inl{x}
    case Inr{Inl{x}}:
      Inr{Inl{hr(x)}}
    case Inr{Inr{Inl{x}}}:
      Inr{Inr{Inl{Ga.starve_is(e, Some{i}, xs, w, i, M.Coal{}, True{}, did, o, g, coal, sand, made, steps, rest, st, get, x, Sc.firm_some(e, t, z, fi), Sc.firm_coal(e, t, z, fi))}}}
    case Inr{Inr{Inr{x}}}:
      Inr{Inr{Inr{Ga.starve_is(e, Some{i}, xs, w, i, M.Sand{}, True{}, did, o, g, coal, sand, made, steps, rest, st, get, x, Sc.firm_some(e, t, z, fi), Sc.firm_sand(e, t, z, fi))}}}

def level_melt(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +warm: Bool, v: Sc.Eve, +xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +w: B.Work, +out: B.Work, +i: Nat, +did: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +d: Bool, +ready: Bool, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Melt{True{}, did, o, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>},
  hr: {ready == False{} : Bool} -> {warm == False{} : Bool}, +so: T.Le(Sl.sold_of(w), Sl.sold_of(out)), ea: Ml.Eaten(Sp.r_t(S.h_r(e)), Sp.r_m(S.h_r(e)), ready, coal, sand, xs, zs, d), h: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, zs, out):
  match v:
    case Sc.Eve{+c0, +s0, +w0}:
      (e1, e2) = ea
      (lc, ls) = e1
      (+uc, dc) = lc
      (+us, ds) = ls
      (e3, e4) = e2
      (+ey, ed) = e3
      (+hw, stall) = e4
      Tl.tall_melt(Sp.r_t(S.h_r(e)), Sp.r_m(S.h_r(e)), Pl.p_k(S.h_p(e)), warm, Sc.brim_of(e, M.Coal{}), Sc.brim_of(e, M.Sand{}), c0, s0, w0, Sc.coal_of(e, xs), Sc.sand_of(e, xs), Ta.sum(xs, Ta.Yet{}), Ta.sum(xs, Ta.Did{}), Ta.sum(xs, Ta.Worth{}), Sl.sold_of(w), Sc.coal_of(e, zs), Sc.sand_of(e, zs), Ta.sum(zs, Ta.Yet{}), Ta.sum(zs, Ta.Did{}), Ta.sum(zs, Ta.Worth{}), Sl.sold_of(out), d,
        uc, dc, us, ds, ey, ed, hw, so, why_not(e, t, z, warm, xs, w, i, did, o, g, coal, sand, made, steps, rest, d, ready, fi, st, get, hr, stall), h)

# ---- One spot changes and nothing else ----

def line_none(+m: Nat, +b: Nat, +s: Nat, +s2: Nat, +y: Nat, +e: {s2 == s : Nat}) -> Tl.Line(m, b, s, s2, y):
  (A.le_of_eq(s2, s, e), Inl{e})

def worth_num(+a: Nat, +b: Nat, +x: Nat, +y: Nat, +s: Nat, +s2: Nat, +e: {Nat.add(b, x) == Nat.add(a, y) : Nat}, +h: T.Le(Nat.add(x, s), Nat.add(y, s2))) -> T.Le(Nat.add(a, s), Nat.add(b, s2)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{1n}, T.V{5n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.Plus{T.V{3n}, T.V{5n}}}], [a, b, x, y, s, s2], (A.le_of_eq(Nat.add(a, y), Nat.add(b, x), Equal.sym(Nat, Nat.add(b, x), Nat.add(a, y), e)), (h, Unit{})), {==})

def level_set(+e: S.Hall, +warm: Bool, v: Sc.Eve, +xs: +List<Sp.Spot>, +w: B.Work, +out: B.Work, +i: Nat, +x: Sp.Spot, +y: Sp.Spot, +get: {List.get(&2, Sp.Spot, xs, i) == Some{x} : Maybe<&2, Sp.Spot>},
  +ec: {Ta.val(Ta.InLine{M.Coal{}, Sp.r_m(S.h_r(e))}, x) == Ta.val(Ta.InLine{M.Coal{}, Sp.r_m(S.h_r(e))}, y) : Nat}, +es: {Ta.val(Ta.InLine{M.Sand{}, Sp.r_m(S.h_r(e))}, x) == Ta.val(Ta.InLine{M.Sand{}, Sp.r_m(S.h_r(e))}, y) : Nat}, +ey: {Ta.val(Ta.Yet{}, x) == Ta.val(Ta.Yet{}, y) : Nat}, +ed: {Ta.val(Ta.Did{}, x) == Ta.val(Ta.Did{}, y) : Nat},
  +hw: T.Le(Nat.add(Ta.val(Ta.Worth{}, x), Nat.mul(40n, Sl.sold_of(w))), Nat.add(Ta.val(Ta.Worth{}, y), Nat.mul(40n, Sl.sold_of(out)))), h: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, List.set(&2, Sp.Spot, xs, i, y), out):
  match v:
    case Sc.Eve{+c0, +s0, +w0}:
      +zs = {List.set(&2, Sp.Spot, xs, i, y) : +List<Sp.Spot>}
      Tl.tall_on(Sp.r_t(S.h_r(e)), Sp.r_m(S.h_r(e)), Pl.p_k(S.h_p(e)), warm, Sc.brim_of(e, M.Coal{}), Sc.brim_of(e, M.Sand{}), c0, s0, w0, Sc.coal_of(e, xs), Sc.sand_of(e, xs), Ta.sum(xs, Ta.Yet{}), Ta.sum(xs, Ta.Did{}), Nat.add(Ta.sum(xs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w))), Sc.coal_of(e, zs), Sc.sand_of(e, zs), Ta.sum(zs, Ta.Yet{}), Ta.sum(zs, Ta.Did{}), Nat.add(Ta.sum(zs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(out))),
        line_none(Sp.r_m(S.h_r(e)), Sc.brim_of(e, M.Coal{}), Sc.coal_of(e, xs), Sc.coal_of(e, zs), Ta.sum(xs, Ta.Yet{}), Ta.sum_same(xs, i, Ta.InLine{M.Coal{}, Sp.r_m(S.h_r(e))}, x, y, get, ec)),
        line_none(Sp.r_m(S.h_r(e)), Sc.brim_of(e, M.Sand{}), Sc.sand_of(e, xs), Sc.sand_of(e, zs), Ta.sum(xs, Ta.Yet{}), Ta.sum_same(xs, i, Ta.InLine{M.Sand{}, Sp.r_m(S.h_r(e))}, x, y, get, es)),
        Ta.sum_same(xs, i, Ta.Yet{}, x, y, get, ey), Ta.sum_same(xs, i, Ta.Did{}, x, y, get, ed),
        worth_num(Ta.sum(xs, Ta.Worth{}), Ta.sum(zs, Ta.Worth{}), Ta.val(Ta.Worth{}, x), Ta.val(Ta.Worth{}, y), Nat.mul(40n, Sl.sold_of(w)), Nat.mul(40n, Sl.sold_of(out)), Ta.sum_set(xs, i, Ta.Worth{}, x, y, get), hw), h)

# ---- The head of a line ----

def swap_eq(+g: Nat, +g2: Nat, +a: Nat, +b: Nat, +e: {Nat.add(b, g) == Nat.add(a, g2) : Nat}) -> {Nat.add(g, b) == Nat.add(g2, a) : Nat}:
  Equal.trans(Nat, Nat.add(g, b), Nat.add(b, g), Nat.add(g2, a), A.add_comm(g, b), Equal.trans(Nat, Nat.add(b, g), Nat.add(a, g2), Nat.add(g2, a), e, A.add_comm(a, g2)))

def line_yet(+m: Nat, +b: Nat, +s: Nat, +s2: Nat, +y: Nat, +y2: Nat, +e: {y2 == y : Nat}, h: Tl.Line(m, b, s, s2, y2)) -> Tl.Line(m, b, s, s2, y):
  %e : Tl.Line(m, b, s, s2, _)
  h

def melts_are(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Maybe<&2, Nat>, +zs: +List<Sp.Spot>, +w: B.Work, +st: Pu.Stand(e, v, zs, w), +fi: Sc.Firm(e, t, z)) -> {Ca.melts(Pl.kinds_of(zs)) == Pl.p_k(S.h_p(e)) : Nat}:
  %Equal.sym(+List<Sp.Spot>, Pl.kinds_of(zs), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, zs, w, st)) : {Ca.melts(_) == Pl.p_k(S.h_p(e)) : Nat}
  Sc.firm_melts(e, t, z, fi)

def level_five(item: M.Item, +e: S.Hall, +warm: Bool, v: Sc.Eve, +xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +w: B.Work, +out: B.Work, +g: Nat, +g2: Nat, +so: M.Yes(Co.solid(item)),
  +five: {Co.more_here(g, Co.five(zs, item, Sp.r_m(S.h_r(e)))) == Co.more_here(g2, Co.five(xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}, +line: Tl.Line(Sp.r_m(S.h_r(e)), Sc.brim_of(e, item), Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.Yet{})),
  +hs: T.Le(Sl.sold_of(w), Sl.sold_of(out)), h: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, zs, out):
  match item v:
    case M.Silicon{} v:
      Empty.absurd(Sc.Level(e, warm, v, zs, out), M.clash(so))
    case M.Coal{} Sc.Eve{+c0, +s0, +w0}:
      Tl.tall_on(Sp.r_t(S.h_r(e)), Sp.r_m(S.h_r(e)), Pl.p_k(S.h_p(e)), warm, Sc.brim_of(e, M.Coal{}), Sc.brim_of(e, M.Sand{}), c0, s0, w0, Sc.coal_of(e, xs), Sc.sand_of(e, xs), Ta.sum(xs, Ta.Yet{}), Ta.sum(xs, Ta.Did{}), Nat.add(Ta.sum(xs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w))), Sc.coal_of(e, zs), Sc.sand_of(e, zs), Ta.sum(zs, Ta.Yet{}), Ta.sum(zs, Ta.Did{}), Nat.add(Ta.sum(zs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(out))),
        line_yet(Sp.r_m(S.h_r(e)), Sc.brim_of(e, M.Coal{}), Sc.coal_of(e, xs), Sc.coal_of(e, zs), Ta.sum(xs, Ta.Yet{}), Ta.sum(zs, Ta.Yet{}), Equal.cong(Co.Five, Nat, q => Fw.c_yet(q), Co.more_here(g, Co.five(zs, M.Coal{}, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, M.Coal{}, Sp.r_m(S.h_r(e)))), five), line),
        line_none(Sp.r_m(S.h_r(e)), Sc.brim_of(e, M.Sand{}), Sc.sand_of(e, xs), Sc.sand_of(e, zs), Ta.sum(xs, Ta.Yet{}), Equal.cong(Co.Five, Nat, q => Fw.c_other(q), Co.more_here(g, Co.five(zs, M.Coal{}, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, M.Coal{}, Sp.r_m(S.h_r(e)))), five)),
        Equal.cong(Co.Five, Nat, q => Fw.c_yet(q), Co.more_here(g, Co.five(zs, M.Coal{}, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, M.Coal{}, Sp.r_m(S.h_r(e)))), five), Equal.cong(Co.Five, Nat, q => Fw.c_did(q), Co.more_here(g, Co.five(zs, M.Coal{}, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, M.Coal{}, Sp.r_m(S.h_r(e)))), five),
        A.add_le_add(Ta.sum(xs, Ta.Worth{}), Ta.sum(zs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w)), Nat.mul(40n, Sl.sold_of(out)), A.le_of_eq(Ta.sum(xs, Ta.Worth{}), Ta.sum(zs, Ta.Worth{}), Equal.sym(Nat, Ta.sum(zs, Ta.Worth{}), Ta.sum(xs, Ta.Worth{}), Equal.cong(Co.Five, Nat, q => Fw.c_worth(q), Co.more_here(g, Co.five(zs, M.Coal{}, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, M.Coal{}, Sp.r_m(S.h_r(e)))), five))), A.mul_le_mul_l(40n, Sl.sold_of(w), Sl.sold_of(out), hs)), h)
    case M.Sand{} Sc.Eve{+c0, +s0, +w0}:
      Tl.tall_on(Sp.r_t(S.h_r(e)), Sp.r_m(S.h_r(e)), Pl.p_k(S.h_p(e)), warm, Sc.brim_of(e, M.Coal{}), Sc.brim_of(e, M.Sand{}), c0, s0, w0, Sc.coal_of(e, xs), Sc.sand_of(e, xs), Ta.sum(xs, Ta.Yet{}), Ta.sum(xs, Ta.Did{}), Nat.add(Ta.sum(xs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w))), Sc.coal_of(e, zs), Sc.sand_of(e, zs), Ta.sum(zs, Ta.Yet{}), Ta.sum(zs, Ta.Did{}), Nat.add(Ta.sum(zs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(out))),
        line_none(Sp.r_m(S.h_r(e)), Sc.brim_of(e, M.Coal{}), Sc.coal_of(e, xs), Sc.coal_of(e, zs), Ta.sum(xs, Ta.Yet{}), Equal.cong(Co.Five, Nat, q => Fw.c_other(q), Co.more_here(g, Co.five(zs, M.Sand{}, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, M.Sand{}, Sp.r_m(S.h_r(e)))), five)),
        line_yet(Sp.r_m(S.h_r(e)), Sc.brim_of(e, M.Sand{}), Sc.sand_of(e, xs), Sc.sand_of(e, zs), Ta.sum(xs, Ta.Yet{}), Ta.sum(zs, Ta.Yet{}), Equal.cong(Co.Five, Nat, q => Fw.c_yet(q), Co.more_here(g, Co.five(zs, M.Sand{}, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, M.Sand{}, Sp.r_m(S.h_r(e)))), five), line),
        Equal.cong(Co.Five, Nat, q => Fw.c_yet(q), Co.more_here(g, Co.five(zs, M.Sand{}, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, M.Sand{}, Sp.r_m(S.h_r(e)))), five), Equal.cong(Co.Five, Nat, q => Fw.c_did(q), Co.more_here(g, Co.five(zs, M.Sand{}, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, M.Sand{}, Sp.r_m(S.h_r(e)))), five),
        A.add_le_add(Ta.sum(xs, Ta.Worth{}), Ta.sum(zs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w)), Nat.mul(40n, Sl.sold_of(out)), A.le_of_eq(Ta.sum(xs, Ta.Worth{}), Ta.sum(zs, Ta.Worth{}), Equal.sym(Nat, Ta.sum(zs, Ta.Worth{}), Ta.sum(xs, Ta.Worth{}), Equal.cong(Co.Five, Nat, q => Fw.c_worth(q), Co.more_here(g, Co.five(zs, M.Sand{}, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, M.Sand{}, Sp.r_m(S.h_r(e)))), five))), A.mul_le_mul_l(40n, Sl.sold_of(w), Sl.sold_of(out), hs)), h)

def level_head(+item: M.Item, +e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +warm: Bool, +v: Sc.Eve, +xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +w: B.Work, +out: B.Work, +i: Nat, +quick: Bool, +g: Nat, +g2: Nat, +d: Dr.Due, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +nl: M.No(Pl.by_link(S.h_p(e), item)), +lo: M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick)), +st: Pu.Stand(e, None{}, zs, out),
  +five: {Co.more_here(g, Co.five(zs, item, Sp.r_m(S.h_r(e)))) == Co.more_here(g2, Co.five(xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}, +get: {List.get(&2, Sp.Spot, zs, i) == Some{Sp.Head{False{}, item, quick, d, g2}} : Maybe<&2, Sp.Spot>}, +credit: Ru.Credit(S.h_r(e), item, quick, g, g2, d, zs), +cap: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +hs: T.Le(Sl.sold_of(w), Sl.sold_of(out)), h: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, zs, out):
  level_five(item, e, warm, v, xs, zs, w, out, g, g2, so, five,
    (%Equal.sym(Bool, Pl.by_link(S.h_p(e), item), False{}, nl) : Tl.Line(Sp.r_m(S.h_r(e)), Pl.brim(Pl.p_k(S.h_p(e)), item, _), Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.Yet{}))
      Ga.stuck_is(S.h_r(e), zs, i, item, quick, Pl.p_k(S.h_p(e)), g, g2, d, Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), get, melts_are(e, t, z, None{}, zs, out, st, fi), Sc.firm_owed(e, t, z, fi), cap, lo,
        swap_eq(g, g2, Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Equal.cong(Co.Five, Nat, q => Fw.c_here(q), Co.more_here(g, Co.five(zs, item, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, item, Sp.r_m(S.h_r(e)))), five)), credit)),
    hs, h)
