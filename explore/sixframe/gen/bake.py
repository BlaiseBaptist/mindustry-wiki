import sys; sys.path.insert(0,'/tmp/claude-0/s/432977924524/scratchpad')
from lia import li
GR="+ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>"
gr="ms, belt, arm"
G=lambda k,s,z="zs":f"{{S.get({z}, {k}) == Some{{{s}}} : Maybe<&2, S.Spot>}}"
SG=lambda k,x,v="vs":f"{{List.get(&2, Su.Small, {v}, {k}) == Some{{{x}}} : Maybe<&2, Su.Small>}}"
AT=lambda v,k:f"Su.at({v}, {k})"
LAY="+rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>"
lay="rope, zs, todo, ys, td"
NEW="S.OnSlab{Pu.loaded(x, load)}"
FALL=lambda n,a,b,c,d:f"Su.Falls({n}, {a}, {b}, {c}, {d})"
OLDP="Su.Pot{made, left, False{}}"; NEWP="Su.Pot{m, l, True{}}"
fall_goal='600*n+((600*m+0)+15*left) <= (600*made+15)+15*l'
F1=li(fall_goal,[('600*(m+n) <= 600*made','h1'),('left <= 1+l','D1')],'m n made left l')
# scale: 15*left <= 15*(1+l)
F1=li(fall_goal,[('600*(m+n) <= 600*made','A.mul_le_mul_l(600n, Nat.add(m, n), made, h1)'),('15*left <= 15*(1+l)','A.mul_le_mul_l(15n, left, 1n+l, h2)')],'m n made left l')
F2=li('600*n+((600*m+0)+15*0) <= (600*made+15)+15*39',[('600*(m+n) <= 600*(1+made)','A.mul_le_mul_l(600n, Nat.add(m, n), 1n+made, h1)')],'m n made')
src=f'''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveLanes.bend as Fl
import ./FourUp.bend as U
import ./Machine.bend as M
import ./NetCook.bend as Co
import ./NetFlows.bend as Fw
import ./NetLand.bend as L
import ./NetOven.bend as Ov
import ./NetPan.bend as Pa
import ./NetPut.bend as Pu
import ./NetShut.bend as Sh
import ./NetSlab.bend as Sl
import ./NetState.bend as S
import ./NetSums.bend as Su
import ./NetTie.bend as Ti
import ./Stock.bend as St
import ./Timing.bend as T

# What the visit of a smelter does to the silicon numbers of each group: to its
# own, by NetFlows.bakes, and nothing to another.

# ---- The plan of the groups ----

def onlys(rope: +List<Nat>, +belt: Nat) -> Bool:
  match rope:
    case Nil{{}}:
      True{{}}
    case Con{{k, r}}:
      Nat.is_eq(k, belt) && onlys(r, belt)

def outs(rope: +List<Nat>, {GR}) -> Bool:
  match rope:
    case Nil{{}}:
      True{{}}
    case Con{{+k, r}}:
      Ti.out(k, {gr}) && outs(r, {gr})

def some(rope: +List<Nat>) -> Bool:
  match rope:
    case Nil{{}}:
      False{{}}
    case Con{{k, r}}:
      True{{}}

# The belts that a smelter of the group hands to: its belt, or none if an unloader does it.
def hands(arm: Maybe<&2, Nat>, +rope: +List<Nat>, +belt: Nat) -> Bool:
  match arm:
    case None{{}}:
      some(rope) && onlys(rope, belt)
    case Some{{a}}:
      Bool.not(some(rope))

# Smelter i, which hands to rope, is in the group, or it has nothing to do with it.
def tied_as(b: Bool, +i: Nat, +rope: +List<Nat>, {GR}) -> Bool:
  match b:
    case True{{}}:
      hands(arm, rope, belt)
    case False{{}}:
      Ti.out(i, {gr}) && outs(rope, {gr})

def tied(+i: Nat, +rope: +List<Nat>, {GR}) -> Bool:
  tied_as(L.among(i, ms), i, rope, {gr})

def arm_free(arm: Maybe<&2, Nat>, +ms: +List<Nat>) -> Bool:
  match arm:
    case None{{}}:
      True{{}}
    case Some{{a}}:
      Bool.not(L.among(a, ms))

# Its blocks are different ones.
def Own({GR}) -> Data:
  M.Both(M.Yes(Su.single(ms)), M.Both(M.No(L.among(belt, ms)), M.Both(M.Yes(Ti.not_arm(arm, belt)), M.Yes(arm_free(arm, ms)))))

def only_is(rope: +List<Nat>, +belt: Nat, +k: Nat, +o: M.Yes(onlys(rope, belt)), +a: M.Yes(L.among(k, rope))) -> {{k == belt : Nat}}:
  match rope:
    case Nil{{}}:
      Empty.absurd({{k == belt : Nat}}, A.false_true(a))
    case Con{{+h, +r}}:
      only_go(Nat.is_eq(k, h), belt, k, h, r, o, a, {{==}}, z => only_is(r, belt, k, L.and_r(Nat.is_eq(h, belt), onlys(r, belt), o), z))

def out_is(rope: +List<Nat>, {GR}, +k: Nat, +o: M.Yes(outs(rope, {gr})), +a: M.Yes(L.among(k, rope))) -> M.Yes(Ti.out(k, {gr})):
  match rope:
    case Nil{{}}:
      Empty.absurd(M.Yes(Ti.out(k, {gr})), A.false_true(a))
    case Con{{+h, +r}}:
      out_go(Nat.is_eq(k, h), {gr}, k, h, r, o, a, {{==}}, z => out_is(r, {gr}, k, L.and_r(Ti.out(h, {gr}), outs(r, {gr}), o), z))

# ---- Silicon falls on the belt ----

# n more on the belt, and nothing else.
def Grew(+n: Nat, +vs: +List<Su.Small>, +ws: +List<Su.Small>, {GR}) -> Data:
  M.Both({{Su.owed(ws, ms) == Su.owed(vs, ms) : Nat}}, M.Both({{Su.lefts(ws, ms) == Su.lefts(vs, ms) : Nat}}, M.Both({{Su.idle(ws, ms) == Su.idle(vs, ms) : Bool}}, M.Both({{Fw.arm_at(ws, arm) == Fw.arm_at(vs, arm) : Su.Small}},
    M.Both(T.Le(Su.s_of({AT("ws","belt")}), Nat.add(Su.s_of({AT("vs","belt")}), Nat.mul(12n, n))), {{Su.v_of({AT("ws","belt")}) == Su.v_of({AT("vs","belt")}) : Bool}})))))

def grew_none(+vs: +List<Su.Small>, {GR}) -> Grew(0n, vs, vs, {gr}):
  ({{==}}, ({{==}}, ({{==}}, ({{==}}, ({li("s <= s+0",[],"s",{"s":"Su.s_of("+AT("vs","belt")+")"})}, {{==}})))))

def grew_more(+n: Nat, +vs: +List<Su.Small>, +ws: +List<Su.Small>, +us: +List<Su.Small>, {GR}, a: Grew(n, vs, ws, {gr}), b: Grew(1n, ws, us, {gr})) -> Grew(1n+n, vs, us, {gr}):
  (a1, (a2, (a3, (a4, (+a5, a6))))) = a
  (b1, (b2, (b3, (b4, (+b5, b6))))) = b
  (Equal.trans(Nat, Su.owed(us, ms), Su.owed(ws, ms), Su.owed(vs, ms), b1, a1), (Equal.trans(Nat, Su.lefts(us, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), b2, a2), (Equal.trans(Bool, Su.idle(us, ms), Su.idle(ws, ms), Su.idle(vs, ms), b3, a3),
    (Equal.trans(Su.Small, Fw.arm_at(us, arm), Fw.arm_at(ws, arm), Fw.arm_at(vs, arm), b4, a4),
      ({li("s2 <= s0+12*(1+n)",[("s1 <= s0+12*n","a5"),("s2 <= s1+12","b5")],"s0 s1 s2 n",{"s0":"Su.s_of("+AT("vs","belt")+")","s1":"Su.s_of("+AT("ws","belt")+")","s2":"Su.s_of("+AT("us","belt")+")"})},
        Equal.trans(Bool, Su.v_of({AT("us","belt")}), Su.v_of({AT("ws","belt")}), Su.v_of({AT("vs","belt")}), b6, a6))))))

# What one more on belt k is in numbers.
def laid(+q: Fl.Gear, +zs: +List<S.Spot>, +ys: +List<S.Spot>, +fs: +List<S.Spot>, +k: Nat, +x: S.Slab, +load: M.Load, +flat: S.Flat(zs, fs), +e: {{ys == S.set(k, {NEW}, fs) : +List<S.Spot>}}) -> {{Ti.smalls(ys) == Su.put(k, Ti.small({NEW}), Ti.smalls(zs)) : +List<Su.Small>}}:
  %Equal.sym(+List<S.Spot>, ys, S.set(k, {NEW}, fs), e) : {{Ti.smalls(_) == Su.put(k, Ti.small({NEW}), Ti.smalls(zs)) : +List<Su.Small>}}
  %Equal.sym(+List<Su.Small>, Ti.smalls(zs), Ti.smalls(fs), Ti.flat_small(zs, fs, flat)) : {{Ti.smalls(S.set(k, {NEW}, fs)) == Su.put(k, Ti.small({NEW}), _) : +List<Su.Small>}}
  Ti.set_small(fs, k, {NEW})

def one_grew(+vs: +List<Su.Small>, {GR}, +own: Own({gr}), +old: Su.Small, +new: Su.Small, +g: {SG("belt","old")}, +hs: T.Le(Su.s_of(new), Nat.add(Su.s_of(old), 12n)), +hv: {{Su.v_of(new) == Su.v_of(old) : Bool}}) -> Grew(1n, vs, Su.put(belt, new, vs), {gr}):
  (Su.owed_past(vs, ms, belt, new, own_belt({gr}, own)), (Su.lefts_past(vs, ms, belt, new, own_belt({gr}, own)), (Su.idle_past(vs, ms, belt, new, own_belt({gr}, own)), (Ti.arm_past(vs, belt, new, arm, own_arm({gr}, own)),
    (%Equal.sym(Su.Small, {AT("Su.put(belt, new, vs)","belt")}, new, Su.at_put(vs, belt, new, old, g)) : M.Both(T.Le(Su.s_of(_), Nat.add(Su.s_of({AT("vs","belt")}), Nat.mul(12n, 1n))), {{Su.v_of(_) == Su.v_of({AT("vs","belt")}) : Bool}})
      %Equal.sym(Su.Small, {AT("vs","belt")}, old, Su.at_get(vs, belt, old, g)) : M.Both(T.Le(Su.s_of(new), Nat.add(Su.s_of(_), Nat.mul(12n, 1n))), {{Su.v_of(new) == Su.v_of(_) : Bool}})
      (hs, hv))))))

def put_at(+k: Nat, +belt: Nat, +e: {{k == belt : Nat}}, +vs: +List<Su.Small>, {GR.replace("+belt: Nat, ","")}, +own: Own({gr}), +old: Su.Small, +new: Su.Small, +g: {SG("k","old")}, +hs: T.Le(Su.s_of(new), Nat.add(Su.s_of(old), 12n)), +hv: {{Su.v_of(new) == Su.v_of(old) : Bool}}) -> Grew(1n, vs, Su.put(k, new, vs), {gr}):
  %Equal.sym(Nat, k, belt, e) : Grew(1n, vs, Su.put(_, new, vs), {gr})
  one_grew(vs, {gr}, own, old, new, (%e : {SG("_","old")}
    g), hs, hv)

def more_s(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, +h: Sl.More(q, x, y)) -> M.Both(T.Le(Sl.wait(y), Nat.add(Sl.wait(x), 12n)), {{S.s_seen(y) == S.s_seen(x) : Bool}}):
  M.snd_first(h)

def lay_grew(+q: Fl.Gear, +fit: Fl.Fit(q), {LAY}, {GR}, +own: Own({gr}), +o: M.Yes(onlys(rope, belt)), +la: Ti.Lanes(q, zs), h: Pa.Laying({lay})) -> Grew(1n, Ti.smalls(zs), Ti.smalls(ys), {gr}):
  (+k, (+x, (+load, (+fs, (+am, (+g, (+op, (+pu, (+flat, (+e, et)))))))))) = h
  %Equal.sym(+List<Su.Small>, Ti.smalls(ys), Su.put(k, Ti.small({NEW}), Ti.smalls(zs)), laid(q, zs, ys, fs, k, x, load, flat, e)) : Grew(1n, Ti.smalls(zs), _, {gr})
  +mo = {{Sl.one_more(x, q, fit, load, slat_of(q, x, Ti.lanes_at(q, zs, k, S.OnSlab{{x}}, la, g)), op, pu) : Sl.More(q, x, Pu.loaded(x, load))}}
  put_at(k, belt, only_is(rope, belt, k, o, am), Ti.smalls(zs), ms, arm, own, Ti.small(S.OnSlab{{x}}), Ti.small({NEW}), Ti.get_small(zs, k, S.OnSlab{{x}}, g), more_wait(q, x, Pu.loaded(x, load), mo), more_seen(q, x, Pu.loaded(x, load), mo))

def lay_same(+q: Fl.Gear, {LAY}, {GR}, +o: M.Yes(outs(rope, {gr})), h: Pa.Laying({lay})) -> Ti.Same(Ti.smalls(zs), Ti.smalls(ys), {gr}):
  (+k, (+x, (+load, (+fs, (+am, (+g, (+op, (+pu, (+flat, (+e, et)))))))))) = h
  %Equal.sym(+List<Su.Small>, Ti.smalls(ys), Su.put(k, Ti.small({NEW}), Ti.smalls(zs)), laid(q, zs, ys, fs, k, x, load, flat, e)) : Ti.Same(Ti.smalls(zs), _, {gr})
  Ti.put_out(Ti.smalls(zs), k, Ti.small({NEW}), {gr}, out_is(rope, {gr}, k, o, am))

def lay_lanes(+q: Fl.Gear, +fit: Fl.Fit(q), {LAY}, +la: Ti.Lanes(q, zs), h: Pa.Laying({lay})) -> Ti.Lanes(q, ys):
  (+k, (+x, (+load, (+fs, (+am, (+g, (+op, (+pu, (+flat, (+e, et)))))))))) = h
  +mo = {{Sl.one_more(x, q, fit, load, slat_of(q, x, Ti.lanes_at(q, zs, k, S.OnSlab{{x}}, la, g)), op, pu) : Sl.More(q, x, Pu.loaded(x, load))}}
  %Equal.sym(+List<S.Spot>, ys, S.set(k, {NEW}, fs), e) : Ti.Lanes(q, _)
  Ti.lanes_set(q, fs, k, {NEW}, Ti.lanes_flat(q, zs, fs, flat, la), more_belted(q, x, Pu.loaded(x, load), mo))

# A smelter stays as it is.
def lay_keeps({LAY}, +i: Nat, +y: S.Stove, +gy: {G("i","S.OnStove{y}")}, h: Pa.Laying({lay})) -> {G("i","S.OnStove{y}","ys")}:
  (+k, (+x, (+load, (+fs, (+am, (+g, (+op, (+pu, (+flat, (+e, et)))))))))) = h
  %Equal.sym(+List<S.Spot>, ys, S.set(k, {NEW}, fs), e) : {G("i","S.OnStove{y}","_")}
  Equal.trans(Maybe<&2, S.Spot>, S.get(S.set(k, {NEW}, fs), i), S.get(fs, i), Some{{S.OnStove{{y}}}}, S.get_past(fs, k, i, {NEW}, two(Nat.is_eq(k, i), zs, k, i, x, y, g, gy, {{==}})), S.flat_get(zs, fs, i, S.OnStove{{y}}, flat, gy, {{==}}))

# ---- n of them ----

def pour_grew(n: Nat, +q: Fl.Gear, +fit: Fl.Fit(q), {LAY}, {GR}, +own: Own({gr}), +o: M.Yes(onlys(rope, belt)), +la: Ti.Lanes(q, zs), h: Pa.Poured(n, {lay})) -> M.Both(Grew(n, Ti.smalls(zs), Ti.smalls(ys), {gr}), Ti.Lanes(q, ys)):
  match n h:
    case 0n h:
      (+flat, et) = h
      (%Ti.flat_small(zs, ys, flat) : Grew(0n, Ti.smalls(zs), _, {gr})
        grew_none(Ti.smalls(zs), {gr}), Ti.lanes_flat(q, zs, ys, flat, la))
    case 1n++m h:
      (+ns, (+mt, (+p, l))) = h
      pour_next(m, q, fit, {lay}, {gr}, own, o, ns, mt, l, pour_grew(m, q, fit, rope, zs, todo, ns, mt, {gr}, own, o, la, p))

def pour_same(n: Nat, +q: Fl.Gear, {LAY}, {GR}, +o: M.Yes(outs(rope, {gr})), h: Pa.Poured(n, {lay})) -> Ti.Same(Ti.smalls(zs), Ti.smalls(ys), {gr}):
  match n h:
    case 0n h:
      (+flat, et) = h
      %Ti.flat_small(zs, ys, flat) : Ti.Same(Ti.smalls(zs), _, {gr})
      Ti.same_refl(Ti.smalls(zs), {gr})
    case 1n++m h:
      (+ns, (+mt, (+p, l))) = h
      Ti.same_then(Ti.smalls(zs), Ti.smalls(ns), Ti.smalls(ys), {gr}, pour_same(m, q, rope, zs, todo, ns, mt, {gr}, o, p), lay_same(q, rope, ns, mt, ys, td, {gr}, o, l))

def pour_lanes(n: Nat, +q: Fl.Gear, +fit: Fl.Fit(q), {LAY}, +la: Ti.Lanes(q, zs), h: Pa.Poured(n, {lay})) -> Ti.Lanes(q, ys):
  match n h:
    case 0n h:
      (+flat, et) = h
      Ti.lanes_flat(q, zs, ys, flat, la)
    case 1n++m h:
      (+ns, (+mt, (+p, l))) = h
      lay_lanes(q, fit, rope, ns, mt, ys, td, pour_lanes(m, q, fit, rope, zs, todo, ns, mt, la, p), l)

def pour_keeps(n: Nat, {LAY}, +i: Nat, +y: S.Stove, +gy: {G("i","S.OnStove{y}")}, h: Pa.Poured(n, {lay})) -> {G("i","S.OnStove{y}","ys")}:
  match n h:
    case 0n h:
      (+flat, et) = h
      S.flat_get(zs, ys, i, S.OnStove{{y}}, flat, gy, {{==}})
    case 1n++m h:
      (+ns, (+mt, (+p, l))) = h
      lay_keeps(rope, ns, mt, ys, td, i, y, pour_keeps(m, rope, zs, todo, ns, mt, i, y, gy, p), l)

# With no belt nothing goes.
def pour_none(n: Nat, {LAY}, +no: M.No(some(rope)), h: Pa.Poured(n, {lay})) -> {{n == 0n : Nat}}:
  match n h:
    case 0n h:
      {{==}}
    case 1n++m h:
      (+ns, (+mt, (+p, l))) = h
      lay_none(1n+m, rope, ns, mt, ys, td, no, l)
'''
# helper defs placed before use
H1=f'''def only_go(b: Bool, +belt: Nat, +k: Nat, +h: Nat, +r: +List<Nat>, +o: M.Yes(onlys(Con{{h, r}}, belt)), +a: M.Yes(b || L.among(k, r)), +q: {{Nat.is_eq(k, h) == b : Bool}}, more: @z:M.Yes(L.among(k, r)) -> {{k == belt : Nat}}) -> {{k == belt : Nat}}:
  match b:
    case True{{}}:
      Equal.trans(Nat, k, h, belt, A.eq_of_is_eq(k, h, q), A.eq_of_is_eq(h, belt, L.and_l(Nat.is_eq(h, belt), onlys(r, belt), o)))
    case False{{}}:
      more(a)

def out_go(b: Bool, {GR}, +k: Nat, +h: Nat, +r: +List<Nat>, +o: M.Yes(outs(Con{{h, r}}, {gr})), +a: M.Yes(b || L.among(k, r)), +q: {{Nat.is_eq(k, h) == b : Bool}}, more: @z:M.Yes(L.among(k, r)) -> M.Yes(Ti.out(k, {gr}))) -> M.Yes(Ti.out(k, {gr})):
  match b:
    case True{{}}:
      %Equal.sym(Nat, k, h, A.eq_of_is_eq(k, h, q)) : M.Yes(Ti.out(_, {gr}))
      L.and_l(Ti.out(h, {gr}), outs(r, {gr}), o)
    case False{{}}:
      more(a)

'''
src=src.replace("def only_is(",H1+"def only_is(")
H2=f'''def own_one({GR}, h: Own({gr})) -> M.Yes(Su.single(ms)):
  (a, (b, (c, d))) = h
  a

def own_belt({GR}, h: Own({gr})) -> M.No(L.among(belt, ms)):
  (a, (b, (c, d))) = h
  b

def own_arm({GR}, h: Own({gr})) -> M.Yes(Ti.not_arm(arm, belt)):
  (a, (b, (c, d))) = h
  c

def own_free({GR}, h: Own({gr})) -> M.Yes(arm_free(arm, ms)):
  (a, (b, (c, d))) = h
  d

'''
src=src.replace("# ---- Silicon falls",H2+"# ---- Silicon falls")
i=src.index("def more_s("); j=src.index("def lay_grew(")
H3=f'''def more_wait(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Sl.More(q, x, y)) -> T.Le(Sl.wait(y), Nat.add(Sl.wait(x), 12n)):
  (a, (b, (c, (d, e)))) = h
  b

def more_seen(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Sl.More(q, x, y)) -> {{S.s_seen(y) == S.s_seen(x) : Bool}}:
  (a, (b, (c, (d, e)))) = h
  e

def more_belted(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Sl.More(q, x, y)) -> Ti.Belted(q, S.OnSlab{{y}}):
  (a, (b, (c, (d, e)))) = h
  (a, Inr{{d}})

def slat_of(+q: Fl.Gear, +x: S.Slab, h: Ti.Belted(q, S.OnSlab{{x}})) -> Sl.Slat(q, x):
  (a, b) = h
  a

'''
src=src[:i]+H3+src[j:]
H4=f'''def is_stove(s: S.Spot) -> Bool:
  match s:
    case S.OnStove{{x}}:
      True{{}}
    case o:
      False{{}}

def two(b: Bool, +zs: +List<S.Spot>, +k: Nat, +i: Nat, +x: S.Slab, +y: S.Stove, +g: {G("k","S.OnSlab{x}")}, +gy: {G("i","S.OnStove{y}")}, +e: {{Nat.is_eq(k, i) == b : Bool}}) -> M.No(Nat.is_eq(k, i)):
  match b:
    case False{{}}:
      e
    case True{{}}:
      Empty.absurd(M.No(Nat.is_eq(k, i)), A.false_true(Equal.cong(S.Spot, Bool, z => is_stove(z), S.OnSlab{{x}}, S.OnStove{{y}}, S.spot_eq(S.OnSlab{{x}}, S.OnStove{{y}}, Equal.trans(Maybe<&2, S.Spot>, Some{{S.OnSlab{{x}}}}, S.get(zs, k), Some{{S.OnStove{{y}}}}, Equal.sym(Maybe<&2, S.Spot>, S.get(zs, k), Some{{S.OnSlab{{x}}}}, g),
        (%Equal.sym(Nat, k, i, A.eq_of_is_eq(k, i, e)) : {G("_","S.OnStove{y}")}
          gy))))))

'''
src=src.replace("# A smelter stays as it is.",H4+"# A smelter stays as it is.")
H5=f'''def pour_next(+m: Nat, +q: Fl.Gear, +fit: Fl.Fit(q), {LAY}, {GR}, +own: Own({gr}), +o: M.Yes(onlys(rope, belt)), +ns: +List<S.Spot>, +mt: +List<Nat>, +l: Pa.Laying(rope, ns, mt, ys, td), h: M.Both(Grew(m, Ti.smalls(zs), Ti.smalls(ns), {gr}), Ti.Lanes(q, ns))) -> M.Both(Grew(1n+m, Ti.smalls(zs), Ti.smalls(ys), {gr}), Ti.Lanes(q, ys)):
  (+a, +la) = h
  (grew_more(m, Ti.smalls(zs), Ti.smalls(ns), Ti.smalls(ys), {gr}, a, lay_grew(q, fit, rope, ns, mt, ys, td, {gr}, own, o, la, l)), lay_lanes(q, fit, rope, ns, mt, ys, td, la, l))

def lay_none(+n: Nat, {LAY}, +no: M.No(some(rope)), h: Pa.Laying({lay})) -> {{n == 0n : Nat}}:
  (+k, (+x, (+load, (+fs, (+am, r))))) = h
  Empty.absurd({{n == 0n : Nat}}, not_in(rope, k, no, am))

'''
src=src.replace("# ---- n of them ----\n",'''# ---- n of them ----

def not_in(rope: +List<Nat>, +k: Nat, +no: M.No(some(rope)), +a: M.Yes(L.among(k, rope))) -> Empty:
  match rope:
    case Nil{}:
      A.false_true(a)
    case Con{+x, +r}:
      A.true_false(no)

'''+H5.rstrip()+"\n")

DID="Co.Did(t, rd, coal, sand, made, left, pr, a, s, Nat.add(m, n), l, pq, d)"
OW=lambda x:f"Su.owes({x})"
SM1=FALL("n",OW(NEWP),OW(OLDP),"l","left")
VS="Ti.smalls(zs)"; V1="Ti.smalls(ys)"
PN="Su.Pot{m, l, True{}}"; PO="Su.Pot{S.v_made(x), S.v_left(x), False{}}"
W="Su.put(i, %s, %s)"%(PN,V1)
HAND="Pa.Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}"
C="+q: Fl.Gear, +fit: Fl.Fit(q), +t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +k: B.Tick, +i: Nat, +near: +List<B.Way>, +ws: +List<B.Way>, +rope: +List<Nat>, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +x: S.Stove, +m: Nat, +l: Nat, +n: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +ph: Nat, "+GR
c="q, fit, t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, m, l, n, ys, td, ph, "+gr
FLO=lambda v:f"Su.Flows({v}, ph, Su.Group{{ms, belt, arm}})"
src+=f"""
# ---- The smelter itself ----

def near_l(t: M.Timing, +left: Nat, +l: Nat, h: Co.Down(t, left, l)) -> T.Le(left, 1n+l):
  match t h:
    case M.Nominal{{}} h:
      A.le_of_eq(left, 1n+l, h)
    case M.Float{{}} Inl{{h}}:
      A.le_of_eq(left, 1n+l, h)
    case M.Float{{}} Inr{{h}}:
      (+e, f) = h
      %Equal.sym(Nat, left, 0n, e) : T.Le(_, 1n+l)
      A.zero_le(1n+l)

def fall_step(+m: Nat, +n: Nat, +made: Nat, +left: Nat, +l: Nat, +h1: T.Le(Nat.add(m, n), made), +h2: T.Le(left, 1n+l)) -> {SM1}:
  {F1}

def fall_end(+m: Nat, +n: Nat, +made: Nat, +left: Nat, +l: Nat, +h1: T.Le(Nat.add(m, n), 1n+made), +e0: {{left == 0n : Nat}}, +e1: {{l == 39n : Nat}}) -> {SM1}:
  %Equal.sym(Nat, left, 0n, e0) : {FALL("n",OW(NEWP),OW("Su.Pot{made, _, False{}}"),"l","_")}
  %Equal.sym(Nat, l, 39n, e1) : {FALL("n",OW("Su.Pot{m, _, True{}}"),OW("Su.Pot{made, 0n, False{}}"),"_","0n")}
  {F2}

# A craft's 40 steps are worth 15 each, and 600 the silicon that it makes.
def falls(+t: M.Timing, +rd: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +pr: U32, +a: Nat, +s: Nat, +m: Nat, +n: Nat, +l: Nat, +pq: U32, +d: Nat, h: {DID}) -> {SM1}:
  match h:
    case Inl{{h}}:
      (e1, (e2, (e3, (+e4, (+e5, r))))) = h
      fall_step(m, n, made, left, l, A.le_of_eq(Nat.add(m, n), made, e5), (%Equal.sym(Nat, l, left, e4) : T.Le(left, 1n+_)
        A.le_succ(left)))
    case Inr{{Inl{{h}}}}:
      (e1, (e2, (e3, (e4, (+e5, r))))) = h
      fall_step(m, n, made, left, l, A.le_of_eq(Nat.add(m, n), made, e5), near_l(t, left, l, e4))
    case Inr{{Inr{{h}}}}:
      (e1, (e2, (e3, ((+z0, z1), (+e5, r))))) = h
      fall_end(m, n, made, left, l, A.le_of_eq(Nat.add(m, n), 1n+made, e5), z0, z1)

def pot_small(x: S.Stove, +a: Nat, +s: Nat, +m: Nat, +pq: U32, +turn: Nat, +l: Nat, +d: Nat) -> {{Ti.small(S.OnStove{{Ov.pot(x, a, s, m, pq, turn, l, d)}}) == {PN} : Su.Small}}:
  match x:
    case S.Stove{{coal, sand, made, prog, turn0, left, seen, did, from}}:
      {{==}}

def apart(b: Bool, +i: Nat, +j: Nat, +ms: +List<Nat>, +a: M.Yes(L.among(i, ms)), +o: M.No(L.among(j, ms)), +e: {{Nat.is_eq(j, i) == b : Bool}}) -> M.No(Nat.is_eq(j, i)):
  match b:
    case False{{}}:
      e
    case True{{}}:
      Empty.absurd(M.No(Nat.is_eq(j, i)), U.yes_no(L.among(i, ms), a, (%A.eq_of_is_eq(j, i, e) : M.No(L.among(_, ms))
        o)))

def not_yes(b: Bool, +h: M.No(b)) -> M.Yes(Bool.not(b)):
  match b:
    case False{{}}:
      {{==}}
    case True{{}}:
      Empty.absurd(M.Yes(Bool.not(True{{}})), A.true_false(h))

def arm_off(arm: Maybe<&2, Nat>, +i: Nat, +ms: +List<Nat>, +a: M.Yes(L.among(i, ms)), +o: M.Yes(arm_free(arm, ms))) -> M.Yes(Ti.not_arm(arm, i)):
  match arm:
    case None{{}}:
      {{==}}
    case Some{{+j}}:
      not_yes(Nat.is_eq(j, i), apart(Nat.is_eq(j, i), i, j, ms, a, Su.not_no(L.among(j, ms), o), {{==}}))

def baked(+vs: +List<Su.Small>, +v1: +List<Su.Small>, +i: Nat, {GR}, +n: Nat, +old: Su.Small, +new: Su.Small, +own: Own({gr}), +am: M.Yes(L.among(i, ms)), +g: {SG("i","old","v1")}, +f: {FALL("n","Su.owes(new)","Su.owes(old)","Su.l_of(new)","Su.l_of(old)")}, h: Grew(n, vs, v1, {gr})) -> Fw.Baked(vs, Su.put(i, new, v1), ms, belt, arm, n):
  (+eo, (+el, (+ei, (+ea, (+hs, hv))))) = h
  ((%eo : {FALL("n","Su.owed(Su.put(i, new, v1), ms)","_","Su.lefts(Su.put(i, new, v1), ms)","Su.lefts(vs, ms)")}
      %el : {FALL("n","Su.owed(Su.put(i, new, v1), ms)","Su.owed(v1, ms)","Su.lefts(Su.put(i, new, v1), ms)","_")}
      Su.sums(n, v1, i, ms, old, new, g, f, am, own_one({gr}, own))),
    (Equal.trans(Su.Small, Fw.arm_at(Su.put(i, new, v1), arm), Fw.arm_at(v1, arm), Fw.arm_at(vs, arm), Ti.arm_past(v1, i, new, arm, arm_off(arm, i, ms, am, own_free({gr}, own))), ea),
      (%Equal.sym(Su.Small, Su.at(Su.put(i, new, v1), belt), Su.at(v1, belt), Su.at_past(v1, i, belt, new, apart(Nat.is_eq(belt, i), i, belt, ms, am, own_belt({gr}, own), {{==}}))) :
          M.Both(T.Le(Su.s_of(_), Nat.add(Su.s_of(Su.at(vs, belt)), Nat.mul(12n, n))), {{Su.v_of(_) == Su.v_of(Su.at(vs, belt)) : Bool}})
        (hs, hv))))

# With an unloader nothing goes by hand; without one there is a belt.
def hand_none(arm: Maybe<&2, Nat>, +n: Nat, {LAY}, +belt: Nat, +ha: M.Yes(hands(arm, rope, belt)), +po: Pa.Poured(n, {lay})) -> St.OneOf({{n == 0n : Nat}}, {{Fw.is_arm(arm) == False{{}} : Bool}}):
  match arm:
    case None{{}}:
      Inr{{{{==}}}}
    case Some{{a}}:
      Inl{{pour_none(n, {lay}, Su.not_no(some(rope), ha), po)}}

def hands_only(arm: Maybe<&2, Nat>, rope: +List<Nat>, +belt: Nat, +ha: M.Yes(hands(arm, rope, belt))) -> M.Yes(onlys(rope, belt)):
  match arm rope:
    case None{{}} +rope:
      L.and_r(some(rope), onlys(rope, belt), ha)
    case Some{{a}} Nil{{}}:
      {{==}}
    case Some{{a}} Con{{+x, +r}}:
      Empty.absurd(M.Yes(onlys(Con{{x, r}}, belt)), A.false_true(ha))

def hands_some(arm: Maybe<&2, Nat>, +rope: +List<Nat>, +belt: Nat, +ha: M.Yes(hands(arm, rope, belt)), +o: {{Fw.is_arm(arm) == False{{}} : Bool}}) -> M.Yes(some(rope)):
  match arm:
    case None{{}}:
      L.and_l(some(rope), onlys(rope, belt), ha)
    case Some{{a}}:
      Empty.absurd(M.Yes(some(rope)), A.true_false(o))

# The belt is shut.
def jam_belt(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +belt: Nat, +la: Ti.Lanes(q, zs), h: Sh.Jam(zs, belt)) -> T.Le(1n, Su.s_of(Su.at({VS}, belt))):
  (+x, (+g, sh)) = h
  %Equal.sym(Su.Small, Su.at({VS}, belt), Ti.small(S.OnSlab{{x}}), Su.at_get({VS}, belt, Ti.small(S.OnSlab{{x}}), Ti.get_small(zs, belt, S.OnSlab{{x}}, g))) : T.Le(1n, Su.s_of(_))
  Sl.jam_waits(x, q, fit, slat_of(q, x, Ti.lanes_at(q, zs, belt, S.OnSlab{{x}}, la, g)), sh)

def jams_belt(rope: +List<Nat>, +q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +belt: Nat, +la: Ti.Lanes(q, zs), +so: M.Yes(some(rope)), +on: M.Yes(onlys(rope, belt)), h: Sh.Jams(zs, rope)) -> T.Le(1n, Su.s_of(Su.at({VS}, belt))):
  match rope:
    case Nil{{}}:
      Empty.absurd(T.Le(1n, Su.s_of(Su.at({VS}, belt))), A.false_true(so))
    case Con{{+k, +r}}:
      (+j, r1) = h
      jam_belt(q, fit, zs, belt, la, (%A.eq_of_is_eq(k, belt, L.and_l(Nat.is_eq(k, belt), onlys(r, belt), on)) : Sh.Jam(zs, _)
        j))

# On an offer tick with an open belt nothing stays.
def clean(+q: Fl.Gear, +fit: Fl.Fit(q), +fire: Bool, +rope: +List<Nat>, +zs: +List<S.Spot>, +belt: Nat, +m: Nat, +n: Nat, +la: Ti.Lanes(q, zs), +so: M.Yes(some(rope)), +on: M.Yes(onlys(rope, belt)), +fi: M.Yes(fire), +s0: {{Su.s_of(Su.at({VS}, belt)) == 0n : Nat}}, +n0: {{n == 0n : Nat}},
  h: St.OneOf({{fire == False{{}} : Bool}}, St.OneOf({{m == 0n : Nat}}, St.OneOf(T.Le(1n, n), Sh.Jams(zs, rope))))) -> M.Yes(Nat.is_eq(m, 0n)):
  match h:
    case Inl{{e}}:
      Empty.absurd(M.Yes(Nat.is_eq(m, 0n)), U.yes_no(fire, fi, e))
    case Inr{{Inl{{+e}}}}:
      %Equal.sym(Nat, m, 0n, e) : M.Yes(Nat.is_eq(_, 0n))
      {{==}}
    case Inr{{Inr{{Inl{{+e}}}}}}:
      Empty.absurd(M.Yes(Nat.is_eq(m, 0n)), A.false_true((%n0 : T.Le(1n, _)
        e)))
    case Inr{{Inr{{Inr{{e}}}}}}:
      Empty.absurd(M.Yes(Nat.is_eq(m, 0n)), A.false_true((%s0 : T.Le(1n, _)
        jams_belt(rope, q, fit, zs, belt, la, so, on, e))))

def old_small(x: S.Stove, +sn: M.No(S.v_seen(x))) -> {{Ti.small(S.OnStove{{x}}) == {PO} : Su.Small}}:
  match x:
    case S.Stove{{+coal, +sand, +made, +prog, +turn, +left, +seen, +did, +from}}:
      %Equal.sym(Bool, seen, False{{}}, sn) : {{Su.Pot{{made, left, _}} == Su.Pot{{made, left, False{{}}}} : Su.Small}}
      {{==}}

def fired_as(+fire: Bool, +m: Nat, +n: Nat, +t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +k: B.Tick, +i: Nat, +near: +List<B.Way>, +ws: +List<B.Way>, +rope: +List<Nat>, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, h: Co.Fired(fire, m, n, {HAND})) -> St.OneOf({{fire == False{{}} : Bool}}, St.OneOf({{m == 0n : Nat}}, St.OneOf(T.Le(1n, n), Sh.Jams(zs, rope)))):
  h

def tied_go(a: Bool, {C}, +own: Own({gr}), +la: Ti.Lanes(q, zs), +g: {G("i","S.OnStove{x}")}, +sn: M.No(S.v_seen(x)), +f: {FALL("n",OW(PN),OW(PO),"l","S.v_left(x)")},
  +po: Pa.Poured(n, {lay}), +fr: Co.Fired(B.fire_of(k), m, n, {HAND}), fi: @+e:{{ph == 0n : Nat}} -> M.Yes(B.fire_of(k)), +q1: {{L.among(i, ms) == a : Bool}}, +ti: M.Yes(tied_as(a, i, rope, {gr})), h: {FLO(VS)}) -> {FLO(W)}:
  match a:
    case False{{}}:
      +ou = {{L.and_l(Ti.out(i, {gr}), outs(rope, {gr}), ti) : M.Yes(Ti.out(i, {gr}))}}
      Ti.same_flows({VS}, {W}, ph, {gr}, Ti.same_then({VS}, {V1}, {W}, {gr}, pour_same(n, q, {lay}, {gr}, L.and_r(Ti.out(i, {gr}), outs(rope, {gr}), ti), po), Ti.put_out({V1}, i, {PN}, {gr}, ou)), h)
    case True{{}}:
      +gy = {{(%old_small(x, sn) : {SG("i","_",V1)}
        Ti.get_small(ys, i, S.OnStove{{x}}, pour_keeps(n, {lay}, i, x, g, po))) : {SG("i",PO,V1)}}}
      +on = {{hands_only(arm, rope, belt, ti) : M.Yes(onlys(rope, belt))}}
      +gw = {{M.fst(Grew(n, {VS}, {V1}, {gr}), Ti.Lanes(q, ys), pour_grew(n, q, fit, {lay}, {gr}, own, on, la, po)) : Grew(n, {VS}, {V1}, {gr})}}
      Fw.bakes({VS}, {W}, ph, {gr}, n, hand_none(arm, n, {lay}, belt, ti, po),
        e0 => s0 => +id => n0 => ar => Su.idle_put({V1}, ms, i, {PO}, {PN}, gy, clean(q, fit, B.fire_of(k), rope, zs, belt, m, n, la, hands_some(arm, rope, belt, ti, ar), on, fi(e0), s0, n0, fired_as(B.fire_of(k), m, n, t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, fr)), idle_on(n, {VS}, {V1}, {gr}, gw, id)),
        baked({VS}, {V1}, i, {gr}, n, {PO}, {PN}, own, q1, gy, f, gw), h)
"""
src=src.replace("def tied_go(",f"""def idle_on(+n: Nat, +vs: +List<Su.Small>, +v1: +List<Su.Small>, {GR}, h: Grew(n, vs, v1, {gr}), +id: M.Yes(Su.idle(vs, ms))) -> M.Yes(Su.idle(v1, ms)):
  (eo, (el, (+ei, r))) = h
  %Equal.sym(Bool, Su.idle(v1, ms), Su.idle(vs, ms), ei) : M.Yes(_)
  id

def tied_go(""").replace("import ./NetTie.bend as Ti\n","import ./NetTie.bend as Ti\nimport ./NetSeam.bend as N\n")
POT="Ov.pot(x, a, s, m, pq, turn, l, d)"
src+=f"""
law oven_flows:
{"".join("  for "+a+chr(10) for a in __import__("re").split(r", (?=[+])",C))}  for +a: Nat
  for +s: Nat
  for +pq: U32
  for +turn: Nat
  for +d: Nat
  for +own: Own({gr})
  for +ti: M.Yes(tied(i, rope, {gr}))
  for +la: Ti.Lanes(q, zs)
  for +g: {G("i","S.OnStove{x}")}
  for +sn: M.No(S.v_seen(x))
  for did: Co.Did(t, Ov.ready(k, x), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_left(x), S.v_prog(x), a, s, Nat.add(m, n), l, pq, d)
  for +fr: Co.Fired(B.fire_of(k), m, n, {HAND})
  for +po: Pa.Poured(n, {lay})
  for fi: @+e:{{ph == 0n : Nat}} -> M.Yes(B.fire_of(k))
  for h: {FLO(VS)}
  {FLO("Ti.smalls(S.set(i, S.OnStove{"+POT+"}, ys))")}

def oven_flows({c}, a, s, pq, turn, d, own, ti, la, g, sn, did, fr, po, fi, h):
  %Equal.sym(+List<Su.Small>, Ti.smalls(S.set(i, S.OnStove{{{POT}}}, ys)), Su.put(i, Ti.small(S.OnStove{{{POT}}}), {V1}), Ti.set_small(ys, i, S.OnStove{{{POT}}})) : {FLO("_")}
  %Equal.sym(Su.Small, Ti.small(S.OnStove{{{POT}}}), {PN}, pot_small(x, a, s, m, pq, turn, l, d)) : {FLO("Su.put(i, _, "+V1+")")}
  tied_go(L.among(i, ms), {c}, own, la, g, sn, falls(t, Ov.ready(k, x), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_left(x), S.v_prog(x), a, s, m, n, l, pq, d, did), po, fr, fi, {{==}}, ti, h)

# The belts stay in order.
def oven_lanes(n: Nat, +q: Fl.Gear, +fit: Fl.Fit(q), {LAY}, +i: Nat, +y: S.Stove, +la: Ti.Lanes(q, zs), h: Pa.Poured(n, {lay})) -> Ti.Lanes(q, S.set(i, S.OnStove{{y}}, ys)):
  Ti.lanes_set(q, ys, i, S.OnStove{{y}}, pour_lanes(n, q, fit, {lay}, la, h), Unit{{}})
"""
open('/home/user/mindustry-wiki/model/NetBake.bend','w').write(src)
