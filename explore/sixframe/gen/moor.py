import sys; sys.path.insert(0,'/tmp/claude-0/s/432977924524/scratchpad')
from lia import li
GR="+ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>"
gr="ms, belt, arm"
G=lambda k,s,z="zs":f"{{S.get({z}, {k}) == Some{{{s}}} : Maybe<&2, S.Spot>}}"
SG=lambda k,x,v="vs":f"{{List.get(&2, Su.Small, {v}, {k}) == Some{{{x}}} : Maybe<&2, Su.Small>}}"
FLO=lambda v,a="arm":f"Su.Flows({v}, ph, Su.Group{{ms, belt, {a}}})"
VS="Ti.smalls(zs)"
FALL=lambda n,a,b,c,d:f"Su.Falls({n}, {a}, {b}, {c}, {d})"
AR="Some{i}"
CL="S.OnClaw{Ar.claw(x, time, last, qs, k1, us)}"
SM="Su.Arm{k1, True{}}"
OLD="Su.Arm{S.c_k(x), S.c_seen(x)}"
PS="Su.Pot{Nat.sub(S.v_made(y), 1n), S.v_left(y), S.v_seen(y)}"
LD="S.OnSlab{Pu.loaded(z, load)}"
V1=f"Su.put(belt, Ti.small({LD}), {VS})"
V2=f"Su.put(c, Ti.small(S.OnStove{{Li.spent(y)}}), {V1})"
src=f'''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveLanes.bend as Fl
import ./FiveSilica.bend as Fsi
import ./FourUp.bend as U
import ./Machine.bend as M
import ./NetArm.bend as Ar
import ./NetBake.bend as Bk
import ./NetFlows.bend as Fw
import ./NetLand.bend as L
import ./NetLift.bend as Li
import ./NetPut.bend as Pu
import ./NetShip.bend as Shp
import ./NetSlab.bend as Sl
import ./NetState.bend as S
import ./NetSums.bend as Su
import ./NetTie.bend as Ti
import ./Stock.bend as St
import ./Timing.bend as T

# What the visits of an outlet belt and of an unloader for silicon do to the
# silicon numbers of each group.

# ---- An outlet belt ----

def pred_of(a: Nat, b: Nat, h: St.OneOf(T.Le(1n+a, b), {{a == 0n : Nat}})) -> T.Le(a, A.pred(b)):
  match b h:
    case +b Inr{{+e}}:
      %Equal.sym(Nat, a, 0n, e) : T.Le(_, A.pred(b))
      A.zero_le(A.pred(b))
    case 0n Inl{{+e}}:
      Empty.absurd(T.Le(a, 0n), A.false_true(e))
    case 1n+c Inl{{+e}}:
      e

def rolled(+vs: +List<Su.Small>, {GR}, +own: Bk.Own({gr}), +old: Su.Small, +new: Su.Small, +g: {SG("belt","old")}, +hs: T.Le(Su.s_of(new), A.pred(Su.s_of(old))), +hv: {{Su.v_of(new) == True{{}} : Bool}}) -> Fw.Rolled(vs, Su.put(belt, new, vs), {gr}):
  (Su.owed_past(vs, ms, belt, new, Bk.own_belt({gr}, own)), (Su.lefts_past(vs, ms, belt, new, Bk.own_belt({gr}, own)), (Su.idle_past(vs, ms, belt, new, Bk.own_belt({gr}, own)), (Ti.arm_past(vs, belt, new, arm, Bk.own_arm({gr}, own)),
    (%Equal.sym(Su.Small, Su.at(Su.put(belt, new, vs), belt), new, Su.at_put(vs, belt, new, old, g)) : M.Both(T.Le(Su.s_of(_), A.pred(Su.s_of(Su.at(vs, belt)))), {{Su.v_of(_) == True{{}} : Bool}})
      %Equal.sym(Su.Small, Su.at(vs, belt), old, Su.at_get(vs, belt, old, g)) : M.Both(T.Le(Su.s_of(new), A.pred(Su.s_of(_))), {{Su.v_of(new) == True{{}} : Bool}})
      (hs, hv))))))

def rolled_at(+i: Nat, +belt: Nat, +e: {{i == belt : Nat}}, +vs: +List<Su.Small>, +ph: Nat, +ms: +List<Nat>, +arm: Maybe<&2, Nat>, +own: Bk.Own({gr}), +old: Su.Small, +new: Su.Small, +g: {SG("i","old")}, +hs: T.Le(Su.s_of(new), A.pred(Su.s_of(old))), +hv: {{Su.v_of(new) == True{{}} : Bool}}, h: {FLO("vs")}) -> {FLO("Su.put(i, new, vs)")}:
  %Equal.sym(Nat, i, belt, e) : {FLO("Su.put(_, new, vs)")}
  Fw.rolls(vs, Su.put(belt, new, vs), ph, {gr}, rolled(vs, {gr}, own, old, new, (%e : {SG("_","old")}
    g), hs, hv), h)

# The belt is the group's, or it has nothing to do with it.
def belt_as(b: Bool, +i: Nat, {GR}) -> Bool:
  match b:
    case True{{}}:
      True{{}}
    case False{{}}:
      Ti.out(i, {gr})

def ship_as(b: Bool, +zs: +List<S.Spot>, +i: Nat, +x: S.Slab, +y: S.Slab, +ph: Nat, {GR}, +own: Bk.Own({gr}), +g: {G("i","S.OnSlab{x}")}, +hs: T.Le(Sl.wait(y), A.pred(Sl.wait(x))), +hv: {{S.s_seen(y) == True{{}} : Bool}}, +e: {{Nat.is_eq(i, belt) == b : Bool}}, +ti: M.Yes(belt_as(b, i, {gr})), h: {FLO(VS)}) -> {FLO("Su.put(i, Ti.small(S.OnSlab{y}), "+VS+")")}:
  match b:
    case True{{}}:
      rolled_at(i, belt, A.eq_of_is_eq(i, belt, e), {VS}, ph, ms, arm, own, Ti.small(S.OnSlab{{x}}), Ti.small(S.OnSlab{{y}}), Ti.get_small(zs, i, S.OnSlab{{x}}, g), hs, hv, h)
    case False{{}}:
      Ti.same_flows({VS}, Su.put(i, Ti.small(S.OnSlab{{y}}), {VS}), ph, {gr}, Ti.put_out({VS}, i, Ti.small(S.OnSlab{{y}}), {gr}, ti), h)

def less(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Shp.Moves(q, x, y)) -> T.Le(Sl.wait(y), A.pred(Sl.wait(x))):
  (a, (b, (c, d))) = h
  pred_of(Sl.wait(y), Sl.wait(x), Fsi.over_less(17n, Dr.rear(S.s_due(y)), Dr.rear(S.s_due(x)), b))

def seen_now(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Shp.Moves(q, x, y)) -> {{S.s_seen(y) == True{{}} : Bool}}:
  (a, (b, (c, d))) = h
  c

def belted(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Shp.Moves(q, x, y)) -> Ti.Belted(q, S.OnSlab{{y}}):
  (a, (b, (c, d))) = h
  (a, awake(y, M.doze(Nat.is_lt(S.s_nap(x), 60n), S.s_nap(x)), d))

law ship_flows:
  for +q: Fl.Gear
  for +zs: +List<S.Spot>
  for +i: Nat
  for +x: S.Slab
  for +y: S.Slab
  for +ph: Nat
  for +ms: +List<Nat>
  for +belt: Nat
  for +arm: Maybe<&2, Nat>
  for +own: Bk.Own({gr})
  for +ti: M.Yes(belt_as(Nat.is_eq(i, belt), i, {gr}))
  for +g: {G("i","S.OnSlab{x}")}
  for +mo: Shp.Moves(q, x, y)
  for h: {FLO(VS)}
  {FLO("Ti.smalls(S.set(i, S.OnSlab{y}, zs))")}

def ship_flows(q, zs, i, x, y, ph, ms, belt, arm, own, ti, g, mo, h):
  %Equal.sym(+List<Su.Small>, Ti.smalls(S.set(i, S.OnSlab{{y}}, zs)), Su.put(i, Ti.small(S.OnSlab{{y}}), {VS}), Ti.set_small(zs, i, S.OnSlab{{y}})) : {FLO("_")}
  ship_as(Nat.is_eq(i, belt), zs, i, x, y, ph, {gr}, own, g, less(q, x, y, mo), seen_now(q, x, y, mo), {{==}}, ti, h)

def ship_lanes(+q: Fl.Gear, +zs: +List<S.Spot>, +i: Nat, +x: S.Slab, +y: S.Slab, +la: Ti.Lanes(q, zs), +mo: Shp.Moves(q, x, y)) -> Ti.Lanes(q, S.set(i, S.OnSlab{{y}}, zs)):
  Ti.lanes_set(q, zs, i, S.OnSlab{{y}}, la, belted(q, x, y, mo))

# ---- An unloader ----

# v2: the smelters and the belt after it; then its own timer.
def lifted(+vs: +List<Su.Small>, +v2: +List<Su.Small>, +i: Nat, +ms: +List<Nat>, +belt: Nat, +n: Nat, +k1: Nat, +old: Su.Small, +own: Bk.Own(ms, belt, {AR}), +go: {SG("i","old","v2")}, +wi: Fw.Winds(n, Su.k_of(Su.at(vs, i)), k1), +re: Fw.Rests(n, Su.k_of(Su.at(vs, i)), Su.s_of(Su.at(vs, belt)), Su.owed(v2, ms)), h: Fw.Baked(vs, v2, ms, belt, {AR}, n)) ->
    Fw.Lifted(vs, Su.put(i, {SM}, v2), ms, belt, i, n):
  (+f, (+ea, (+hs, hv))) = h
  +no = {{Su.not_no(L.among(i, ms), Bk.own_free(ms, belt, {AR}, own)) : M.No(L.among(i, ms))}}
  ((%Equal.sym(Nat, Su.owed(Su.put(i, {SM}, v2), ms), Su.owed(v2, ms), Su.owed_past(v2, ms, i, {SM}, no)) : {FALL("n","_","Su.owed(vs, ms)",f"Su.lefts(Su.put(i, {SM}, v2), ms)","Su.lefts(vs, ms)")}
      %Equal.sym(Nat, Su.lefts(Su.put(i, {SM}, v2), ms), Su.lefts(v2, ms), Su.lefts_past(v2, ms, i, {SM}, no)) : {FALL("n","Su.owed(v2, ms)","Su.owed(vs, ms)","_","Su.lefts(vs, ms)")}
      f),
    ((%Equal.sym(Su.Small, Su.at(Su.put(i, {SM}, v2), i), {SM}, Su.at_put(v2, i, {SM}, old, go)) : {{Su.v_of(_) == True{{}} : Bool}}
        {{==}}),
      ((%Equal.sym(Su.Small, Su.at(Su.put(i, {SM}, v2), belt), Su.at(v2, belt), Su.at_past(v2, i, belt, {SM}, Su.neq(i, belt, Su.not_no(Nat.is_eq(i, belt), Bk.own_arm(ms, belt, {AR}, own))))) : T.Le(Su.s_of(_), Nat.add(Su.s_of(Su.at(vs, belt)), Nat.mul(12n, n)))
          hs),
        ((%Equal.sym(Su.Small, Su.at(Su.put(i, {SM}, v2), belt), Su.at(v2, belt), Su.at_past(v2, i, belt, {SM}, Su.neq(i, belt, Su.not_no(Nat.is_eq(i, belt), Bk.own_arm(ms, belt, {AR}, own))))) : {{Su.v_of(_) == Su.v_of(Su.at(vs, belt)) : Bool}}
            hv),
          ((%Equal.sym(Su.Small, Su.at(Su.put(i, {SM}, v2), i), {SM}, Su.at_put(v2, i, {SM}, old, go)) : Fw.Winds(n, Su.k_of(Su.at(vs, i)), Su.k_of(_))
              wi),
            (%Equal.sym(Nat, Su.owed(Su.put(i, {SM}, v2), ms), Su.owed(v2, ms), Su.owed_past(v2, ms, i, {SM}, no)) : Fw.Rests(n, Su.k_of(Su.at(vs, i)), Su.s_of(Su.at(vs, belt)), _)
              re))))))

def bit_top(b: Bool, +l: Nat) -> T.Le(Su.owes(Su.Pot{{0n, l, b}}), 15n):
  match b:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def bit_up(+m: Nat, +b: Bool, +e: {{m == 0n : Nat}}, +l: Nat) -> T.Le(Su.owes(Su.Pot{{m, l, b}}), 15n):
  %Equal.sym(Nat, m, 0n, e) : T.Le(Su.owes(Su.Pot{{_, l, b}}), 15n)
  bit_top(b, l)

# Empty smelters owe a visit each.
def dry_owes(+zs: +List<S.Spot>, ms: +List<Nat>, h: Li.Dries(zs, ms)) -> T.Le(Su.owed({VS}, ms), Nat.mul(15n, M.len(ms))):
  match ms:
    case Nil{{}}:
      {{==}}
    case Con{{+c, +r}}:
      ((+y, (+g, e)), more) = h
      dry_add(Su.at({VS}, c), Su.owed({VS}, r), M.len(r), (%Equal.sym(Su.Small, Su.at({VS}, c), Ti.small(S.OnStove{{y}}), Su.at_get({VS}, c, Ti.small(S.OnStove{{y}}), Ti.get_small(zs, c, S.OnStove{{y}}, g))) : T.Le(Su.owes(_), 15n)
        bit_up(S.v_made(y), S.v_seen(y), e, S.v_left(y))), dry_owes(zs, r, more))

def dry_all(+zs: +List<S.Spot>, +ms: +List<Nat>, +two: T.Le(M.len(ms), 2n), +h: T.Le(Su.owed({VS}, ms), Nat.mul(15n, M.len(ms)))) -> T.Le(Su.owed({VS}, ms), 160n):
  {li("a <= 160",[("a <= 15*k","h"),("15*k <= 30","A.mul_le_mul_l(15n, M.len(ms), 2n, two)")],"a k",{"a":"Su.owed("+VS+", ms)","k":"M.len(ms)"})}
'''
src=src.replace("def belted(",f'''def awake(+y: S.Slab, +z: Nat, h: St.OneOf(M.Both({{Dr.many(S.s_due(y)) == 0n : Nat}}, {{S.s_nap(y) == z : Nat}}), {{S.s_nap(y) == 0n : Nat}})) -> St.OneOf({{Dr.many(S.s_due(y)) == 0n : Nat}}, {{S.s_nap(y) == 0n : Nat}}):
  match h:
    case Inl{{h}}:
      (a, b) = h
      Inl{{a}}
    case Inr{{h}}:
      Inr{{h}}

def belted(''')
src=src.replace("# Empty smelters owe",f'''def dry_add(+x: Su.Small, +o: Nat, +k: Nat, +h1: T.Le(Su.owes(x), 15n), +h2: T.Le(o, Nat.mul(15n, k))) -> T.Le(Nat.add(Su.owes(x), o), Nat.mul(15n, 1n+k)):
  {li("p+o <= 15*(1+k)",[("p <= 15","h1"),("o <= 15*k","h2")],"p o k",{"p":"Su.owes(x)"})}

# Empty smelters owe''')
src+=f'''
def k_at(+zs: +List<S.Spot>, +i: Nat, +x: S.Claw, +g: {G("i","S.OnClaw{x}")}, +si: {{S.c_item(x) == M.Silicon{{}} : M.Item}}) -> {{Su.k_of(Su.at({VS}, i)) == S.c_k(x) : Nat}}:
  %Equal.sym(Su.Small, Su.at({VS}, i), Ti.small(S.OnClaw{{x}}), Su.at_get({VS}, i, Ti.small(S.OnClaw{{x}}), Ti.get_small(zs, i, S.OnClaw{{x}}, g))) : {{Su.k_of(_) == S.c_k(x) : Nat}}
  %Equal.sym(M.Item, S.c_item(x), M.Silicon{{}}, si) : {{Su.k_of(Ti.claw_small(_, S.c_k(x), S.c_seen(x))) == S.c_k(x) : Nat}}
  {{==}}

def arm_small(x: S.Claw, +time: U32, +last: M.Item, +qs: +List<B.Partner>, +k1: Nat, +us: +List<Nat>, +si: {{S.c_item(x) == M.Silicon{{}} : M.Item}}) -> {{Ti.small({CL}) == {SM} : Su.Small}}:
  match x:
    case S.Claw{{+item, time0, last0, ps0, k0, us0, seen}}:
      %Equal.sym(M.Item, item, M.Silicon{{}}, si) : {{Ti.claw_small(_, k1, True{{}}) == {SM} : Su.Small}}
      {{==}}

# Nothing moved.
def still(+vs: +List<Su.Small>, {GR}) -> Fw.Baked(vs, vs, {gr}, 0n):
  ({li("600*0+(a+15*l) <= a+15*l",[],"a l",{"a":"Su.owed(vs, ms)","l":"Su.lefts(vs, ms)"})}, ({{==}}, ({li("s <= s+0",[],"s",{"s":"Su.s_of(Su.at(vs, belt))"})}, {{==}})))

def wait_winds(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +ms: +List<Nat>, +belt: Nat, +k: Nat, +k1: Nat, +la: Ti.Lanes(q, zs), +two: T.Le(M.len(ms), 2n), h: Li.Waits(zs, ms, belt, k, k1)) -> M.Both(Fw.Winds(0n, k, k1), Fw.Rests(0n, k, Su.s_of(Su.at({VS}, belt)), Su.owed({VS}, ms))):
  match h:
    case Inl{{h}}:
      (+a, b) = h
      wind_yes(k, k1, Su.s_of(Su.at({VS}, belt)), Su.owed({VS}, ms), a, b)
    case Inr{{h}}:
      ((+a, b), c) = h
      (Inl{{A.le_of_eq(k1, 1n, b)}}, Inr{{why(q, fit, zs, ms, belt, la, two, c)}})

def lift_wait(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +i: Nat, +x: S.Claw, +k1: Nat, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +own: Bk.Own(ms, belt, {AR}), +two: T.Le(M.len(ms), 2n), +la: Ti.Lanes(q, zs), +g: {G("i","S.OnClaw{x}")}, +si: {{S.c_item(x) == M.Silicon{{}} : M.Item}}, h: M.Both(Fw.Winds(0n, S.c_k(x), k1), Fw.Rests(0n, S.c_k(x), Su.s_of(Su.at({VS}, belt)), Su.owed({VS}, ms))), f: {FLO(VS,AR)}) -> {FLO("Su.put(i, "+SM+", "+VS+")",AR)}:
  (+wi, +re) = h
  Fw.lifts({VS}, Su.put(i, {SM}, {VS}), ph, ms, belt, i, 0n, lifted({VS}, {VS}, i, ms, belt, 0n, k1, Ti.small(S.OnClaw{{x}}), own, Ti.get_small(zs, i, S.OnClaw{{x}}, g),
    (%Equal.sym(Nat, Su.k_of(Su.at({VS}, i)), S.c_k(x), k_at(zs, i, x, g, si)) : Fw.Winds(0n, _, k1)
      wi), (%Equal.sym(Nat, Su.k_of(Su.at({VS}, i)), S.c_k(x), k_at(zs, i, x, g, si)) : Fw.Rests(0n, _, Su.s_of(Su.at({VS}, belt)), Su.owed({VS}, ms))
      re), still({VS}, ms, belt, {AR})), f)
'''
src=src.replace("def wait_winds(",f'''def wind_yes(+k: Nat, +k1: Nat, +s: Nat, +o: Nat, +a: T.Le(1n, k1), +b: {{k == 1n+k1 : Nat}}) -> M.Both(Fw.Winds(0n, k, k1), Fw.Rests(0n, k, s, o)):
  %Equal.sym(Nat, k, 1n+k1, b) : M.Both(Fw.Winds(0n, _, k1), Fw.Rests(0n, _, s, o))
  (Inr{{A.le_refl(1n+k1)}}, Inl{{a}})

def why(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +ms: +List<Nat>, +belt: Nat, +la: Ti.Lanes(q, zs), +two: T.Le(M.len(ms), 2n), h: Either<&2, &2, Sh.Jam(zs, belt), Li.Dries(zs, ms)>) -> St.OneOf(T.Le(1n, Su.s_of(Su.at({VS}, belt))), T.Le(Su.owed({VS}, ms), 160n)):
  match h:
    case Inl{{h}}:
      Inl{{Bk.jam_belt(q, fit, zs, belt, la, h)}}
    case Inr{{h}}:
      Inr{{dry_all(zs, ms, two, dry_owes(zs, ms, h))}}

def wait_winds(''').replace("import ./NetShip.bend as Shp","import ./NetShip.bend as Shp\nimport ./NetShut.bend as Sh")

PN="Ti.small(S.OnStove{Li.spent(y)})"; PO="Ti.small(S.OnStove{y})"
YS="S.set(c, S.OnStove{Li.spent(y)}, S.set(belt, "+LD+", zs))"
FL1=FALL("1n","Su.owes("+PN+")","Su.owes("+PO+")","Su.l_of("+PN+")","Su.l_of("+PO+")")
SENT="Sent(zs, ms, belt, c, y, z, load)"
src+=f"""
# ---- One silicon goes ----

def sub_none(p: Nat) -> {{Nat.sub(p, 0n) == p : Nat}}:
  match p:
    case 0n:
      {{==}}
    case 1n+q:
      {{==}}

def drop_fall(m: Nat, +o: Nat, +l: Nat, +h: T.Le(1n, m)) -> {FALL("1n","Nat.add(Nat.mul(600n, Nat.sub(m, 1n)), o)","Nat.add(Nat.mul(600n, m), o)","l","l")}:
  match m:
    case 0n:
      Empty.absurd({FALL("1n","Nat.add(Nat.mul(600n, Nat.sub(0n, 1n)), o)","Nat.add(Nat.mul(600n, 0n), o)","l","l")}, A.false_true(h))
    case 1n++p:
      %Equal.sym(Nat, Nat.sub(p, 0n), p, sub_none(p)) : {FALL("1n","Nat.add(Nat.mul(600n, _), o)","Nat.add(Nat.mul(600n, 1n+p), o)","l","l")}
      {li("600*1+((600*p+o)+15*l) <= (600*(1+p)+o)+15*l",[],"p o l")}

def drop_as(+m: Nat, +l: Nat, b: Bool, +h: T.Le(1n, m)) -> {FALL("1n","Su.owes(Su.Pot{Nat.sub(m, 1n), l, b})","Su.owes(Su.Pot{m, l, b})","l","l")}:
  match b:
    case True{{}}:
      drop_fall(m, 0n, l, h)
    case False{{}}:
      drop_fall(m, 15n, l, h)

def drop(y: S.Stove, +h: T.Le(1n, S.v_made(y))) -> {FL1}:
  match y:
    case S.Stove{{coal, sand, +made, prog, turn, +left, +seen, did, from}}:
      drop_as(made, left, seen, h)

def Sent(+zs: +List<S.Spot>, +ms: +List<Nat>, +belt: Nat, +c: Nat, +y: S.Stove, +z: S.Slab, +load: M.Load) -> Data:
  M.Both(M.Yes(L.among(c, ms)), M.Both({G("c","S.OnStove{y}")}, M.Both(T.Le(1n, S.v_made(y)), M.Both({G("belt","S.OnSlab{z}")}, M.Both(M.Yes(M.open(S.s_low(z), False{{}})), {{M.push(S.s_load(z), M.Silicon{{}}, M.entry(False{{}})) == Some{{load}} : Maybe<&2, M.Load>}})))))

def sent_small(+zs: +List<S.Spot>, +belt: Nat, +c: Nat, +y: S.Stove, +z: S.Slab, +load: M.Load) -> {{Ti.smalls({YS}) == {V2} : +List<Su.Small>}}:
  Equal.trans(+List<Su.Small>, Ti.smalls({YS}), Su.put(c, {PN}, Ti.smalls(S.set(belt, {LD}, zs))), {V2}, Ti.set_small(S.set(belt, {LD}, zs), c, S.OnStove{{Li.spent(y)}}),
    Equal.cong(+List<Su.Small>, +List<Su.Small>, u => Su.put(c, {PN}, u), Ti.smalls(S.set(belt, {LD}, zs)), {V1}, Ti.set_small(zs, belt, {LD})))

# Another place than the belt and the smelter.
def past(+zs: +List<S.Spot>, +belt: Nat, +c: Nat, +y: S.Stove, +z: S.Slab, +load: M.Load, +i: Nat, +s: S.Spot, +nc: M.No(Nat.is_eq(c, i)), +nb: M.No(Nat.is_eq(belt, i)), +g: {G("i","s")}) -> {{S.get({YS}, i) == Some{{s}} : Maybe<&2, S.Spot>}}:
  Equal.trans(Maybe<&2, S.Spot>, S.get({YS}, i), S.get(S.set(belt, {LD}, zs), i), Some{{s}}, S.get_past(S.set(belt, {LD}, zs), c, i, S.OnStove{{Li.spent(y)}}, nc),
    Equal.trans(Maybe<&2, S.Spot>, S.get(S.set(belt, {LD}, zs), i), S.get(zs, i), Some{{s}}, S.get_past(zs, belt, i, {LD}, nb), g))

def sent_go(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +i: Nat, +x: S.Claw, +k1: Nat, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +c: Nat, +y: S.Stove, +z: S.Slab, +load: M.Load, +own: Bk.Own(ms, belt, {AR}), +la: Ti.Lanes(q, zs), +g: {G("i","S.OnClaw{x}")}, +hk: T.Le(k1, 6n), h: {SENT}, f: {FLO(VS,AR)}) -> {FLO("Su.put(i, "+SM+", "+V2+")",AR)}:
  (+am, (+gc, (+hm, (+gb, (+op, pu))))) = h
  +mo = {{Sl.one_more(z, q, fit, load, Bk.slat_of(q, z, Ti.lanes_at(q, zs, belt, S.OnSlab{{z}}, la, gb)), op, pu) : Sl.More(q, z, Pu.loaded(z, load))}}
  +ci = {{Su.neq(i, c, Bk.apart(Nat.is_eq(i, c), c, i, ms, am, Su.not_no(L.among(i, ms), Bk.own_free(ms, belt, {AR}, own)), {{==}})) : M.No(Nat.is_eq(c, i))}}
  +bi = {{Su.neq(i, belt, Su.not_no(Nat.is_eq(i, belt), Bk.own_arm(ms, belt, {AR}, own))) : M.No(Nat.is_eq(belt, i))}}
  +bc = {{Bk.apart(Nat.is_eq(belt, c), c, belt, ms, am, Bk.own_belt(ms, belt, {AR}, own), {{==}}) : M.No(Nat.is_eq(belt, c))}}
  Fw.lifts({VS}, Su.put(i, {SM}, {V2}), ph, ms, belt, i, 1n, lifted({VS}, {V2}, i, ms, belt, 1n, k1, Ti.small(S.OnClaw{{x}}), own,
      (%sent_small(zs, belt, c, y, z, load) : {SG("i","Ti.small(S.OnClaw{x})","_")}
        Ti.get_small({YS}, i, S.OnClaw{{x}}, past(zs, belt, c, y, z, load, i, S.OnClaw{{x}}, ci, bi, g))),
      hk, Unit{{}},
      Bk.baked({VS}, {V1}, c, ms, belt, {AR}, 1n, {PO}, {PN}, own, am,
        (%Ti.set_small(zs, belt, {LD}) : {SG("c",PO,"_")}
          Ti.get_small(S.set(belt, {LD}, zs), c, S.OnStove{{y}}, Equal.trans(Maybe<&2, S.Spot>, S.get(S.set(belt, {LD}, zs), c), S.get(zs, c), Some{{S.OnStove{{y}}}}, S.get_past(zs, belt, c, {LD}, bc), gc))),
        drop(y, hm),
        Bk.one_grew({VS}, ms, belt, {AR}, own, Ti.small(S.OnSlab{{z}}), Ti.small({LD}), Ti.get_small(zs, belt, S.OnSlab{{z}}, gb), Bk.more_wait(q, z, Pu.loaded(z, load), mo), Bk.more_seen(q, z, Pu.loaded(z, load), mo)))), f)

# ---- The unloader's group, or another ----

def equal_lists(xs: +List<Nat>, ys: +List<Nat>) -> Bool:
  match xs ys:
    case Nil{{}} Nil{{}}:
      True{{}}
    case Nil{{}} Con{{y, r}}:
      False{{}}
    case Con{{x, r}} Nil{{}}:
      False{{}}
    case Con{{x, r}} Con{{y, w}}:
      Nat.is_eq(x, y) && equal_lists(r, w)

def lists_are(xs: +List<Nat>, ys: +List<Nat>, +h: M.Yes(equal_lists(xs, ys))) -> {{xs == ys : +List<Nat>}}:
  match xs ys:
    case Nil{{}} Nil{{}}:
      {{==}}
    case Nil{{}} Con{{+y, +r}}:
      Empty.absurd({{Nil{{}} == Con{{y, r}} : +List<Nat>}}, A.false_true(h))
    case Con{{+x, +r}} Nil{{}}:
      Empty.absurd({{Con{{x, r}} == Nil{{}} : +List<Nat>}}, A.false_true(h))
    case Con{{+x, +r}} Con{{+y, +w}}:
      %A.eq_of_is_eq(x, y, L.and_l(Nat.is_eq(x, y), equal_lists(r, w), h)) : {{Con{{x, r}} == Con{{_, w}} : +List<Nat>}}
      Equal.cong(+List<Nat>, +List<Nat>, u => Con{{x, u}}, r, w, lists_are(r, w, L.and_r(Nat.is_eq(x, y), equal_lists(r, w), h)))

# Unloader i takes from pots and gives to belt j.
def mine(+i: Nat, +pots: +List<Nat>, +j: Nat, +ms: +List<Nat>, +belt: Nat, arm: Maybe<&2, Nat>) -> Bool:
  match arm:
    case None{{}}:
      False{{}}
    case Some{{a}}:
      Nat.is_eq(i, a) && (equal_lists(pots, ms) && (Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n)))

def apart_of(+i: Nat, +pots: +List<Nat>, +j: Nat, {GR}) -> Bool:
  Ti.out(i, {gr}) && (Bk.outs(pots, {gr}) && Ti.out(j, {gr}))

def armed_as(b: Bool, +i: Nat, +pots: +List<Nat>, +j: Nat, {GR}) -> Bool:
  match b:
    case True{{}}:
      True{{}}
    case False{{}}:
      apart_of(i, pots, j, {gr})

def armed(+i: Nat, +pots: +List<Nat>, +j: Nat, {GR}) -> Bool:
  armed_as(mine(i, pots, j, {gr}), i, pots, j, {gr})

"""

HOW=lambda a,c:f"Li.How(zs, todo, {a}, {c}, S.c_k(x), k1, ys, td)"
CTX="+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +todo: +List<Nat>, +i: Nat, +x: S.Claw, +k1: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +ph: Nat"
ctx="q, fit, zs, todo, i, x, k1, ys, td, ph"
YV="Ti.smalls(ys)"
PUTI=lambda v:f"Su.put(i, {SM}, {v})"
SAME=lambda a,b_:f"Ti.Same({a}, {b_}, {gr})"
SDS="Li.Sends(zs, todo, pots, j, ys, td)"
YSJ=YS.replace("belt","j")
V1J=V1.replace("belt","j"); V2J=V2.replace("belt","j")
src+=f"""
def sent_own({CTX}, +ms: +List<Nat>, +belt: Nat, +own: Bk.Own(ms, belt, {AR}), +la: Ti.Lanes(q, zs), +g: {G("i","S.OnClaw{x}")}, +hk: T.Le(k1, 6n), h: Li.Sends(zs, todo, ms, belt, ys, td), f: {FLO(VS,AR)}) -> {FLO(PUTI(YV),AR)}:
  (+c, (+y, (+z, (+load, (+am, (+ne, (+gc, (+hm, (+gb, (+op, (+pu, (+e, et)))))))))))) = h
  %Equal.sym(+List<S.Spot>, ys, {YS}, e) : {FLO(PUTI("Ti.smalls(_)"),AR)}
  %Equal.sym(+List<Su.Small>, Ti.smalls({YS}), {V2}, sent_small(zs, belt, c, y, z, load)) : {FLO(PUTI("_"),AR)}
  sent_go(q, fit, zs, i, x, k1, ph, ms, belt, c, y, z, load, own, la, g, hk, (am, (gc, (hm, (gb, (op, pu))))), f)

def lift_own({CTX}, +ms: +List<Nat>, +belt: Nat, +own: Bk.Own(ms, belt, {AR}), +two: T.Le(M.len(ms), 2n), +la: Ti.Lanes(q, zs), +g: {G("i","S.OnClaw{x}")}, +si: {{S.c_item(x) == M.Silicon{{}} : M.Item}}, h: {HOW("ms","belt")}, f: {FLO(VS,AR)}) -> {FLO(PUTI(YV),AR)}:
  match h:
    case Inl{{h}}:
      (+e, (et, w)) = h
      %Equal.sym(+List<S.Spot>, ys, zs, e) : {FLO(PUTI("Ti.smalls(_)"),AR)}
      lift_wait(q, fit, zs, i, x, k1, ph, ms, belt, own, two, la, g, si, wait_winds(q, fit, zs, ms, belt, S.c_k(x), k1, la, two, w), f)
    case Inr{{h}}:
      (k0, ((lo, hi), se)) = h
      sent_own({ctx}, ms, belt, own, la, g, hi, se, f)

def sent_past({CTX}, +pots: +List<Nat>, +j: Nat, {GR}, +op: M.Yes(Bk.outs(pots, {gr})), +oj: M.Yes(Ti.out(j, {gr})), h: {SDS}) -> {SAME(VS,YV)}:
  (+c, (+y, (+z, (+load, (+am, (+ne, (+gc, (+hm, (+gb, (+o, (+pu, (+e, et)))))))))))) = h
  %Equal.sym(+List<S.Spot>, ys, {YSJ}, e) : {SAME(VS,"Ti.smalls(_)")}
  %Equal.sym(+List<Su.Small>, Ti.smalls({YSJ}), {V2J}, sent_small(zs, j, c, y, z, load)) : {SAME(VS,"_")}
  Ti.same_then({VS}, {V1J}, {V2J}, {gr}, Ti.put_out({VS}, j, Ti.small({LD}), {gr}, oj), Ti.put_out({V1J}, c, {PN}, {gr}, Bk.out_is(pots, {gr}, c, op, am)))

def how_past({CTX}, +pots: +List<Nat>, +j: Nat, {GR}, +op: M.Yes(Bk.outs(pots, {gr})), +oj: M.Yes(Ti.out(j, {gr})), h: {HOW("pots","j")}) -> {SAME(VS,YV)}:
  match h:
    case Inl{{h}}:
      (+e, r) = h
      %Equal.sym(+List<S.Spot>, ys, zs, e) : {SAME(VS,"Ti.smalls(_)")}
      Ti.same_refl({VS}, {gr})
    case Inr{{h}}:
      (k0, (hk, se)) = h
      sent_past({ctx}, pots, j, {gr}, op, oj, se)

def mine_is(+i: Nat, +pots: +List<Nat>, +j: Nat, {GR}, +h: M.Yes(mine(i, pots, j, {gr}))) -> M.Both({{arm == {AR} : Maybe<&2, Nat>}}, M.Both({{pots == ms : +List<Nat>}}, M.Both({{j == belt : Nat}}, T.Le(M.len(ms), 2n)))):
  match arm:
    case None{{}}:
      Empty.absurd(M.Both({{None{{}} == {AR} : Maybe<&2, Nat>}}, M.Both({{pots == ms : +List<Nat>}}, M.Both({{j == belt : Nat}}, T.Le(M.len(ms), 2n)))), A.false_true(h))
    case Some{{+a}}:
      +r = {{L.and_r(Nat.is_eq(i, a), equal_lists(pots, ms) && (Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n)), h) : M.Yes(equal_lists(pots, ms) && (Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n)))}}
      +s = {{L.and_r(equal_lists(pots, ms), Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n), r) : M.Yes(Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n))}}
      (Equal.cong(Nat, Maybe<&2, Nat>, u => Some{{u}}, a, i, Equal.sym(Nat, i, a, A.eq_of_is_eq(i, a, L.and_l(Nat.is_eq(i, a), equal_lists(pots, ms) && (Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n)), h)))),
        (lists_are(pots, ms, L.and_l(equal_lists(pots, ms), Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n), r)), (A.eq_of_is_eq(j, belt, L.and_l(Nat.is_eq(j, belt), Nat.is_le(M.len(ms), 2n), s)), L.and_r(Nat.is_eq(j, belt), Nat.is_le(M.len(ms), 2n), s))))

def lift_mine({CTX}, +pots: +List<Nat>, +j: Nat, {GR}, +own: Bk.Own({gr}), +la: Ti.Lanes(q, zs), +g: {G("i","S.OnClaw{x}")}, +si: {{S.c_item(x) == M.Silicon{{}} : M.Item}}, +h: {HOW("pots","j")}, +f: {FLO(VS)}, m: M.Both({{arm == {AR} : Maybe<&2, Nat>}}, M.Both({{pots == ms : +List<Nat>}}, M.Both({{j == belt : Nat}}, T.Le(M.len(ms), 2n))))) -> {FLO(PUTI(YV))}:
  (+ea, (+ep, (+ej, two))) = m
  %Equal.sym(Maybe<&2, Nat>, arm, {AR}, ea) : {FLO(PUTI(YV),"_")}
  lift_own({ctx}, ms, belt, (%ea : Bk.Own(ms, belt, _)
    own), two, la, g, si, (%ep : {HOW("_","belt")}
      %ej : {HOW("pots","_")}
      h), (%ea : {FLO(VS,"_")}
    f))

def lift_as(b: Bool, {CTX}, +pots: +List<Nat>, +j: Nat, {GR}, +own: Bk.Own({gr}), +la: Ti.Lanes(q, zs), +g: {G("i","S.OnClaw{x}")}, +si: {{S.c_item(x) == M.Silicon{{}} : M.Item}}, +h: {HOW("pots","j")}, +f: {FLO(VS)}, +e: {{mine(i, pots, j, {gr}) == b : Bool}}, +ar: M.Yes(armed_as(b, i, pots, j, {gr}))) -> {FLO(PUTI(YV))}:
  match b:
    case True{{}}:
      lift_mine({ctx}, pots, j, {gr}, own, la, g, si, h, f, mine_is(i, pots, j, {gr}, e))
    case False{{}}:
      +r = {{L.and_r(Ti.out(i, {gr}), Bk.outs(pots, {gr}) && Ti.out(j, {gr}), ar) : M.Yes(Bk.outs(pots, {gr}) && Ti.out(j, {gr}))}}
      Ti.same_flows({VS}, {PUTI(YV)}, ph, {gr}, Ti.same_then({VS}, {YV}, {PUTI(YV)}, {gr}, how_past({ctx}, pots, j, {gr}, L.and_l(Bk.outs(pots, {gr}), Ti.out(j, {gr}), r), L.and_r(Bk.outs(pots, {gr}), Ti.out(j, {gr}), r), h),
        Ti.put_out({YV}, i, {SM}, {gr}, L.and_l(Ti.out(i, {gr}), Bk.outs(pots, {gr}) && Ti.out(j, {gr}), ar))), f)

law lift_flows:
{"".join("  for "+a+chr(10) for a in CTX.split(", "))}  for +pots: +List<Nat>
  for +j: Nat
  for +ms: +List<Nat>
  for +belt: Nat
  for +arm: Maybe<&2, Nat>
  for +time: U32
  for +last: M.Item
  for +qs: +List<B.Partner>
  for +us: +List<Nat>
  for +own: Bk.Own({gr})
  for +ar: M.Yes(armed(i, pots, j, {gr}))
  for +la: Ti.Lanes(q, zs)
  for +g: {G("i","S.OnClaw{x}")}
  for +si: {{S.c_item(x) == M.Silicon{{}} : M.Item}}
  for +h: {HOW("pots","j")}
  for +f: {FLO(VS)}
  {FLO("Ti.smalls(S.set(i, "+CL+", ys))")}

def lift_flows({ctx}, pots, j, {gr}, time, last, qs, us, own, ar, la, g, si, h, f):
  %Equal.sym(+List<Su.Small>, Ti.smalls(S.set(i, {CL}, ys)), Su.put(i, Ti.small({CL}), {YV}), Ti.set_small(ys, i, {CL})) : {FLO("_")}
  %Equal.sym(Su.Small, Ti.small({CL}), {SM}, arm_small(x, time, last, qs, k1, us, si)) : {FLO("Su.put(i, _, "+YV+")")}
  lift_as(mine(i, pots, j, {gr}), {ctx}, pots, j, {gr}, own, la, g, si, h, f, {{==}}, ar)

def sent_lanes(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +todo: +List<Nat>, +pots: +List<Nat>, +j: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +la: Ti.Lanes(q, zs), h: {SDS}) -> Ti.Lanes(q, ys):
  (+c, (+y, (+z, (+load, (+am, (+ne, (+gc, (+hm, (+gb, (+op, (+pu, (+e, et)))))))))))) = h
  +mo = {{Sl.one_more(z, q, fit, load, Bk.slat_of(q, z, Ti.lanes_at(q, zs, j, S.OnSlab{{z}}, la, gb)), op, pu) : Sl.More(q, z, Pu.loaded(z, load))}}
  %Equal.sym(+List<S.Spot>, ys, {YSJ}, e) : Ti.Lanes(q, _)
  Ti.lanes_set(q, S.set(j, {LD}, zs), c, S.OnStove{{Li.spent(y)}}, Ti.lanes_set(q, zs, j, {LD}, la, Bk.more_belted(q, z, Pu.loaded(z, load), mo)), Unit{{}})

def how_lanes({CTX}, +pots: +List<Nat>, +j: Nat, +la: Ti.Lanes(q, zs), h: {HOW("pots","j")}) -> Ti.Lanes(q, ys):
  match h:
    case Inl{{h}}:
      (+e, r) = h
      %Equal.sym(+List<S.Spot>, ys, zs, e) : Ti.Lanes(q, _)
      la
    case Inr{{h}}:
      (k0, (hk, se)) = h
      sent_lanes(q, fit, zs, todo, pots, j, ys, td, la, se)

def lift_lanes({CTX}, +pots: +List<Nat>, +j: Nat, +y: S.Claw, +la: Ti.Lanes(q, zs), +h: {HOW("pots","j")}) -> Ti.Lanes(q, S.set(i, S.OnClaw{{y}}, ys)):
  Ti.lanes_set(q, ys, i, S.OnClaw{{y}}, how_lanes({ctx}, pots, j, la, h), Unit{{}})
"""
open('/home/user/mindustry-wiki/model/NetMoor.bend','w').write(src)
