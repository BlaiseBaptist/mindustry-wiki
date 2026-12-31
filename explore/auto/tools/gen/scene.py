SP={"Melt":"fresh did o g coal sand made steps rest","Head":"fresh item quick due hh","Drain":"fresh quick side due s","Idle":"fresh","Rest":""}
def pat(c): return f"Sp.{c}{{"+", ".join("+"+x for x in SP[c].split())+"}"
IMP='''import Base
import ../Game.bend as Game
import ./Arith.bend as A
import ./AutoBoard.bend as Bo
import ./AutoBooks.bend as Bk
import ./AutoCaps.bend as Ca
import ./AutoCooks.bend as Ck
import ./AutoCount.bend as Co
import ./AutoDoor.bend as D
import ./AutoDoze.bend as Dz
import ./AutoFire.bend as Fi
import ./AutoFlow.bend as Fw
import ./AutoGauge.bend as Ga
import ./AutoGoes.bend as Go
import ./AutoHead.bend as He
import ./AutoLine.bend as Li
import ./AutoMeal.bend as Ml
import ./AutoMelt.bend as Me
import ./AutoOutlet.bend as Ou
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoRolls.bend as Rs
import ./AutoRun.bend as Ru
import ./AutoSell.bend as Sl
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoStow.bend as Sw
import ./AutoSums.bend as Su
import ./AutoTall.bend as Tl
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Stock.bend as St
import ./Timing.bend as T
'''
import re
def imports(body):
    out=[]
    for l in IMP.strip().split("\n"):
        m=re.search(r" as (\w+)$",l)
        if not m or re.search(r"(?<![\w.])"+m.group(1)+r"\.",body): out.append(l)
    return "\n".join(out)+"\n\n"
EV="+e: S.Hall, +warm: Bool, +v: Eve"
B_='''# What stays the same while a print is updated, block by block, and what is checked of every block.

# The numbers when the updates start: coal and sand with the credit, and silicon, in steps.
type Eve is Data:
  Eve{c: Nat, s: Nat, w: Nat}

def coal_of(+e: S.Hall, +zs: +List<Sp.Spot>) -> Nat:
  Ta.sum(zs, Ta.InLine{M.Coal{}, Sp.r_m(S.h_r(e))})

def sand_of(+e: S.Hall, +zs: +List<Sp.Spot>) -> Nat:
  Ta.sum(zs, Ta.InLine{M.Sand{}, Sp.r_m(S.h_r(e))})

def brim_of(+e: S.Hall, +item: M.Item) -> Nat:
  Pl.brim(Pl.p_k(S.h_p(e)), item)

def Level(+e: S.Hall, +warm: Bool, v: Eve, +zs: +List<Sp.Spot>, +w: B.Work) -> Data:
  match v:
    case Eve{+c0, +s0, +w0}:
      Tl.Tall(Sp.r_t(S.h_r(e)), Sp.r_m(S.h_r(e)), Pl.p_k(S.h_p(e)), warm, brim_of(e, M.Coal{}), brim_of(e, M.Sand{}), c0, s0, w0,
        coal_of(e, zs), sand_of(e, zs), Ta.sum(zs, Ta.Yet{}), Ta.sum(zs, Ta.Did{}), Nat.add(Ta.sum(zs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w))))

def After(+e: S.Hall, +warm: Bool, +v: Eve, +n: Nat, +top: Nat, +out: B.Work) -> Data:
  Sigma<&2, &2, +List<Sp.Spot>, +zs => M.Both(Pu.Stand(e, None{}, zs, out), M.Both(Ta.Outlets(Pl.p_outs(S.h_p(e)), zs, 0n, 0n), M.Both(Pu.Fuel(n, 1n+top, out), Level(e, warm, v, zs, out))))>

# ---- What is checked ----

# Where a belt gives its items.
def ends(+e: S.Hall, +i: Nat, +p: B.Part, +item: M.Item) -> +List<Mo.Door>:
  D.ends(S.h_parts(e), Sp.front_of(p), Sp.rot_of(p), Pl.on_belt(i), item)

def SiteMelt(+e: S.Hall, +i: Nat, +near: +List<B.Way>, +o: Nat, +g: Nat) -> Data:
  Sigma<&2, &2, Bool, +quick => Sigma<&2, &2, Bool, +side =>
    M.Both(M.Both(M.Yes(Sw.sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side)), M.Both(M.Yes(B.has_nat(Pl.p_outs(S.h_p(e)), o)), T.Le(1n, g))),
      M.Both(M.Yes(Pl.all_ways(near, Pl.Drops{o, g, quick, side}, S.h_parts(e), i)), M.Yes(Pl.some_way(near, Pl.Opens{o, side}, S.h_parts(e), i))))>>

def Site(+e: S.Hall, +i: Nat, +p: B.Part, x: Sp.Spot) -> Data:
  match x:
    case MELT:
      SiteMelt(e, i, Sp.near_of(p), o, g)
    case HEAD:
      M.Both(M.Both(M.Yes(Co.solid(item)), M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick))),
        M.Both(M.Yes(Pl.every(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, ends(e, i, p, item))), M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, ends(e, i, p, item)))))
    case DRAIN:
      M.Both(M.Yes(Pl.is_con(ends(e, i, p, M.Silicon{}))), M.Yes(Pl.every(Pl.Sells{}, ends(e, i, p, M.Silicon{}))))
    case IDLE:
      Unit
    case REST:
      Unit

def Sites(+e: S.Hall, ps: +List<B.Part>, ks: +List<Sp.Spot>, +i: Nat) -> Data:
  match ps ks:
    case Con{+p, pr} Con{+k, kr}:
      M.Both(Site(e, i, p, k), Sites(e, pr, kr, 1n+i))
    case _ _:
      Unit

def site_at(+e: S.Hall, ps: +List<B.Part>, ks: +List<Sp.Spot>, j: Nat, +i: Nat, +n: Nat, +p: B.Part, +k: Sp.Spot, +en: {Nat.add(j, i) == n : Nat}, +gp: {List.get(&2, B.Part, ps, j) == Some{p} : Maybe<&2, B.Part>}, +gk: {List.get(&2, Sp.Spot, ks, j) == Some{k} : Maybe<&2, Sp.Spot>}, h: Sites(e, ps, ks, i)) -> Site(e, n, p, k):
  match ps ks j:
    case Nil{} +ks +j:
      Empty.absurd(Site(e, n, p, k), Su.none_no(~B.Part, p, gp))
    case Con{+a, +pr} Nil{} +j:
      Empty.absurd(Site(e, n, p, k), Su.none_no(~Sp.Spot, k, gk))
    case Con{+a, +pr} Con{+b, +kr} 0n:
      (x, y) = h
      %en : Site(e, _, p, k)
      %Su.some_is(~B.Part, a, p, gp) : Site(e, i, _, k)
      %Su.some_is(~Sp.Spot, b, k, gk) : Site(e, i, a, _)
      x
    case Con{+a, +pr} Con{+b, +kr} 1n++m:
      (x, y) = h
      site_at(e, pr, kr, m, 1n+i, n, p, k, Equal.trans(Nat, Nat.add(m, 1n+i), 1n+Nat.add(m, i), n, A.add_succ(m, i), en), gp, gk, y)

def site_kind(+e: S.Hall, +i: Nat, +p: B.Part, x: Sp.Spot, +h: Site(e, i, p, Pl.kind(x))) -> Site(e, i, p, x):
  match x:
    case MELT:
      h
    case HEAD:
      h
    case DRAIN:
      h
    case IDLE:
      Unit{}
    case REST:
      Unit{}

# The numbers of the print.
def Numbers(+e: S.Hall) -> Data:
  M.Both(M.Both(T.Le(1n, Sp.r_m(S.h_r(e))), T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Pl.p_k(S.h_p(e))))),
    M.Both({Ca.melts(Pl.p_kinds(S.h_p(e))) == Pl.p_k(S.h_p(e)) : Nat}, M.Both(M.Yes(Ga.room_ok(S.h_p(e), M.Coal{})), M.Yes(Ga.room_ok(S.h_p(e), M.Sand{})))))

# z: the sizes of belts.
def Firm(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes) -> Data:
  M.Both(M.Both(Pu.Gears(S.h_r(e), z), {B.fire_of(t) == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}), M.Both(Numbers(e), Sites(e, S.h_parts(e), Pl.p_kinds(S.h_p(e)), 0n)))

def firm_site(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +x: Sp.Spot, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gx: {List.get(&2, Sp.Spot, xs, i) == Some{x} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, v, xs, w), h: Firm(e, t, z)) -> Site(e, i, p, x):
  (a, b) = h
  (n, si) = b
  site_kind(e, i, p, x, site_at(e, S.h_parts(e), Pl.p_kinds(S.h_p(e)), i, 0n, i, p, Pl.kind(x), A.add_zero(i), gp,
    (%Go.stand_kinds(e, v, xs, w, st) : {List.get(&2, Sp.Spot, _, i) == Some{Pl.kind(x)} : Maybe<&2, Sp.Spot>}
      S.kinds_get(xs, i, x, gx)), si))

# From the numbers of a line whose head is a belt: what its credit may be.
def long_num(+owed: Nat, +m: Nat, +k: Nat, +w: Nat, +l: Nat, +hw: T.Le(owed, Nat.mul(m, k)), +h: T.Le(Nat.mul(l, k), Nat.mul(4n, w))) -> T.Le(Nat.mul(l, owed), Nat.mul(4n, Nat.mul(m, w))):
  +a = {(%Ca.eight(l, m, k) : T.Le(Nat.mul(l, owed), _)
    A.mul_le_mul_l(l, owed, Nat.mul(m, k), hw)) : T.Le(Nat.mul(l, owed), Nat.mul(m, Nat.mul(l, k)))}
  +b = {(%Equal.sym(Nat, Nat.mul(4n, Nat.mul(m, w)), Nat.mul(m, Nat.mul(4n, w)), Ca.eight(4n, m, w)) : T.Le(Nat.mul(m, Nat.mul(l, k)), _)
    A.mul_le_mul_l(m, Nat.mul(l, k), Nat.mul(4n, w), h)) : T.Le(Nat.mul(m, Nat.mul(l, k)), Nat.mul(4n, Nat.mul(m, w)))}
  A.le_trans(Nat.mul(l, owed), Nat.mul(m, Nat.mul(l, k)), Nat.mul(4n, Nat.mul(m, w)), a, b)

def line_far(+k: Nat, +item: M.Item, +quick: Bool, +h: M.Yes(Pl.line_ok(k, item, quick))) -> T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), k), Nat.mul(4n, Sp.worth(item))):
  M.left(L3, L45, M.right(L12, L3 && L45, h))

def far_is(+r: Sp.Rule, +item: M.Item, +quick: Bool, +k: Nat, +hw: T.Le(Sp.r_owed(r), Nat.mul(Sp.r_m(r), k)), +h: M.Yes(Pl.line_ok(k, item, quick))) -> T.Le(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(r)), Nat.mul(4n, Nat.mul(Sp.r_m(r), Sp.worth(item)))):
  long_num(Sp.r_owed(r), Sp.r_m(r), k, Sp.worth(item), Li.wait(Bo.top(quick), Sp.room(quick, False{})), hw, line_far(k, item, quick, h))

def long_is(+r: Sp.Rule, +item: M.Item, +quick: Bool, +k: Nat, +hw: T.Le(Sp.r_owed(r), Nat.mul(Sp.r_m(r), k)), +h: M.Yes(Pl.line_ok(k, item, quick))) -> Bo.Long(r, item, quick):
  A.le_trans(Nat.mul(Li.wait(Bo.top(quick), Sp.room(quick, False{})), Sp.r_owed(r)), Nat.mul(4n, Nat.mul(Sp.r_m(r), Sp.worth(item))), Nat.mul(5n, Nat.mul(Sp.r_m(r), Sp.worth(item))), far_is(r, item, quick, k, hw, h),
    A.mul_le_mul_r(4n, 5n, Nat.mul(Sp.r_m(r), Sp.worth(item)), {==}))

# ---- One number at a time ----

def firm_gears(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> Pu.Gears(S.h_r(e), z):
  (a, b) = h
  (c, d) = a
  c

def firm_fire(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> {B.fire_of(t) == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}:
  (a, b) = h
  (c, d) = a
  d

def firm_some(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> T.Le(1n, Sp.r_m(S.h_r(e))):
  (a, b) = h
  (n, s) = b
  (n1, n2) = n
  (c, d) = n1
  c

def firm_owed(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Pl.p_k(S.h_p(e)))):
  (a, b) = h
  (n, s) = b
  (n1, n2) = n
  (c, d) = n1
  d

def firm_melts(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> {Ca.melts(Pl.p_kinds(S.h_p(e))) == Pl.p_k(S.h_p(e)) : Nat}:
  (a, b) = h
  (n, s) = b
  (n1, n2) = n
  (c, d) = n2
  c

def firm_coal(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> M.Yes(Ga.room_ok(S.h_p(e), M.Coal{})):
  (a, b) = h
  (n, s) = b
  (n1, n2) = n
  (c, d) = n2
  (f, g) = d
  f

def firm_sand(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> M.Yes(Ga.room_ok(S.h_p(e), M.Sand{})):
  (a, b) = h
  (n, s) = b
  (n1, n2) = n
  (c, d) = n2
  (f, g) = d
  g
'''
Wt="Sp.worth(item)"
L1=f"Nat.is_le(Nat.mul(Sp.apart(quick), k), Nat.mul(1n, {Wt}))"
L2=f"Nat.is_le(Nat.mul(Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{{}})), k), Nat.mul(1n, {Wt}))"
L3=f"Nat.is_le(Nat.mul(Nat.sub(1n+Nat.add(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.apart(quick)), Sp.room(quick, False{{}})), k), Nat.mul(4n, {Wt}))"
L4=f"Nat.is_le(Nat.add(Pl.brim(k, item), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{{}})), k)), Nat.add(Nat.mul(Nat.mul(10n, {Wt}), k), Nat.mul(7n, {Wt})))"
L5=f"Nat.is_le(Nat.add(Pl.brim(k, item), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{{}})), k)), Nat.add(Nat.mul(Nat.mul(10n, {Wt}), k), Nat.mul(8n, {Wt})))"
B_=B_.replace("L45",f"({L4} && {L5})").replace("L12",f"({L1} && {L2})").replace("L3",L3)
for c in SP: B_=B_.replace("    case "+c.upper()+":","    case "+pat(c)+":")
if __name__=="__main__": open('/home/user/mindustry-wiki/model/AutoScene.bend','w').write(imports(B_)+B_)
