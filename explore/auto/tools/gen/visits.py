import sys; sys.path.insert(0,'/tmp/gen')
import scene
from scene import SP,pat
R="S.h_r(e)"
MF="+o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat"
MA="o, g, coal, sand, made, steps, rest"
CTX="+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell"
CA="e, t, z, v, top, n, xs, w, i, p, c, c0"
def HY(x): return f"""+fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{{i}}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{x}}} : Maybe<&2, Sp.Spot>}}, +gp: {{List.get(&2, B.Part, S.h_parts(e), i) == Some{{p}} : Maybe<&2, B.Part>}}, +go: {{List.get(&2, B.Cell, S.h_olds(e), i) == Some{{c0}} : Maybe<&2, B.Cell>}}, +si: Sc.Site(e, i, p, {x})"""
HA="fi, st, ou, fu, le, get, gp, go, si"
def FIT(x): return f"Sp.Fit({R}, p, {x}, c, c0)"
UP=lambda P,C:f"B.settle(i, B.update({P}, {C}, S.h_parts(e), t, i, w))"
GO=lambda P,C:f"Sc.After(e, B.warm_of(t), v, 2n+n, top, {UP(P,C)})"
AF=lambda out:f"Sc.After(e, B.warm_of(t), v, 2n+n, top, {out})"
X=f"Sp.Melt{{True{{}}, did, {MA}}}"
OV=f"B.Oven{{True{{}}, Cr.gain(Sp.r_t({R})), Cr.full(Sp.r_t({R})), Sp.near_of(p)}}"
SM="B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}"
READY="B.warm_of(t) && Nat.is_lt(made, 10n)"
H=f'''# Any block of the print is updated, whatever it is there for: the print stands as before,
# and its numbers are what a tick may do.

def fuel_more(+n: Nat, +top: Nat, +w: B.Work, +h: Pu.Fuel(n, top, w)) -> Pu.Fuel(2n+n, top, w):
  Dz.fuel_two(False{{}}, n, top, w, h)

# ---- A smelter ----

def warm_no(warm: Bool, +b: Bool, +yes: {{b == True{{}} : Bool}}, +h: {{(warm && b) == False{{}} : Bool}}) -> {{warm == False{{}} : Bool}}:
  match warm:
    case False{{}}:
      {{==}}
    case True{{}}:
      %yes : {{_ == False{{}} : Bool}}
      h

def melt_fed(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +did: Bool, {MF}, +out: B.Work, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{{i}}, xs, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{X}}} : Maybe<&2, Sp.Spot>}}, +few: M.Yes(Nat.is_lt(made, 10n)), h: Ck.Fed(e, i, Sp.r_m({R}), {READY}, coal, sand, xs, n, top, Sl.sold_of(w), out)) -> {AF("out")}:
  (+zs, h1) = h
  (s2, h2) = h1
  (o2, h3) = h2
  (h4, h5) = h3
  (f2, hv) = h4
  (+d, ea) = h5
  (zs, (s2, (o2, (f2, Le.level_melt(e, t, z, B.warm_of(t), v, xs, zs, w, out, i, did, {MA}, d, {READY}, fi, st, get, q => warm_no(B.warm_of(t), Nat.is_lt(made, 10n), few, q), hv, ea, le)))))

def site_in(+e: S.Hall, +i: Nat, +near: +List<B.Way>, +o: Nat, +g: Nat, h: Sc.SiteMelt(e, i, near, o, g)) -> M.Both(M.Yes(B.has_nat(Pl.p_outs(S.h_p(e)), o)), T.Le(1n, g)):
  (quick, h1) = h
  (side, h2) = h1
  (h3, h4) = h2
  (a, b) = h3
  b

def visit_melt({CTX}, +did: Bool, {MF}, {HY(X)}, +fit: {FIT(X)}) -> {GO("Some{p}","c")}:
  (+ep, x1) = fit
  (+ec, x2) = x1
  (tens, x3) = x2
  (cr, x4) = x3
  (e1, x5) = x4
  (x6, +old) = x5
  (mc, ck) = x6
  %Equal.sym(B.Part, p, {OV}, ep) : {GO("Some{_}","c")}
  %Equal.sym(B.Cell, c, {SM}, ec) : {GO("Some{"+OV+"}","_")}
  melt_site({CA}, did, {MA}, {HA}, ep, tens, cr, e1, old, mc,
    (%old : {{Sp.clock_of(c) == Sp.moved(_, Sp.r_t({R}), Sp.clock_of(c0)) : U32}}
      ck), si)
'''
MS=f'''def melt_site({CTX}, +did: Bool, {MF}, {HY(X)}, +ep: {{p == {OV} : B.Part}}, +tens: M.Both(T.Le(coal, 10n), T.Le(sand, 10n)), +cr: Cr.Craft(Sp.r_t({R}), rest, Sp.clock_of(c)), +e1: {{Nat.add(steps, rest) == 39n : Nat}}, +old: M.No(did), +mc: M.Yes(Sp.is_melt(c0)), +ck: {{Sp.clock_of(c) == Sp.clock_of(c0) : U32}}, h: Sc.SiteMelt(e, i, Sp.near_of(p), o, g)) -> {GO("Some{"+OV+"}",SM)}:
  (+quick, h1) = h
  (+side, h2) = h1
  (h3, h4) = h2
  (so, +h5) = h3
  (ev, som) = h4
  +few = {{Me.few_made(Pl.p_outs(S.h_p(e)), xs, i, did, True{{}}, {MA}, get, INN, GS, ou) : M.Yes(Nat.is_lt(made, 10n))}}
  melt_fed(e, t, z, v, top, n, xs, w, i, did, {MA}, {UP("Some{"+OV+"}",SM)}, fi, st, le, get, few,
    Ck.cooks_is(e, t, i, Sp.near_of(p), xs, did, {MA}, Sp.r_m({R}), quick, side, z, n, top, Sl.sold_of(w), p, c0, Sp.clock_of(c), Sp.turn_of(c), B.fire_of(t), {READY}, w,
      ((((({{==}}, GS), ((so, Sc.firm_gears(e, t, z, fi)), ev))), (som, INN)), ((gp, (ep, go)), ((mc, ck), ((tens, cr), ((e1, old), Sc.firm_fire(e, t, z, fi)))))), get, st, ou, fu, A.le_refl(Sl.sold_of(w))))

'''
for a,b in (('INN','M.fst'),('GS','M.snd')): MS=MS.replace(a+',' if a=='INN' else a,b+'(M.Yes(B.has_nat(Pl.p_outs(S.h_p(e)), o)), T.Le(1n, g), h5)'+(',' if a=='INN' else '')).replace('(som, INN)','(som, M.fst(M.Yes(B.has_nat(Pl.p_outs(S.h_p(e)), o)), T.Le(1n, g), h5))')
i=H.index("def site_in("); j=H.index("def visit_melt("); H=H[:i]+MS+H[j:]
# ---- belts
HD="Sp.Head{True{}, item, quick, due, g}"
def BP(q): return f"B.Track{{Sp.speed({q}), Sp.armored_of(p), Sp.rot_of(p), Sp.front_of(p), False{{}}}}"
BC="B.Belt{Sp.load_of(c), Sp.low_of(c), Sp.nap_of(c)}"
LN="B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}"
ROLL=lambda l,q="quick":f"B.settle(i, B.roll({l}, Sp.nap_of(c), Sp.speed({q}), M.one(), S.h_parts(e), t, {LN}, w))"
def dozed(name,pars,args,x,y,vals):
    return f'''def {name}({CTX}, {pars}+out: B.Work, +st0: Pu.Stand(e, Some{{i}}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{x}}} : Maybe<&2, Sp.Spot>}}, h: Dz.Dozed(e, i, {y}, xs, n, top, Sl.sold_of(w), out)) -> {AF("out")}:
  (s1, h1) = h
  (f1, +so) = h1
  (List.set(&2, Sp.Spot, xs, i, {y}), (s1, (outs_keep(Pl.p_outs(S.h_p(e)), xs, i, {x}, {y}, get, {vals[0]}, ou), (f1, Le.level_set(e, B.warm_of(t), v, xs, w, out, i, {x}, {y}, get, {{==}}, {{==}}, {{==}}, {{==}},
    (%Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), so) : T.Le(Nat.add(Ta.val(Ta.Worth{{}}, {x}), Nat.mul(40n, Sl.sold_of(w))), Nat.add(Ta.val(Ta.Worth{{}}, {y}), Nat.mul(40n, _)))
      A.le_refl(Nat.add(Ta.val(Ta.Worth{{}}, {x}), Nat.mul(40n, Sl.sold_of(w))))), le)))))

'''
open('/tmp/gen/visits_dbg.txt','w').write('')
def write(H):
    t=scene.imports(H).replace("import ./AutoPlan.bend","import ./AutoLevel.bend as Le\nimport ./AutoPlan.bend").replace("import ./AutoSell.bend","import ./AutoScene.bend as Sc\nimport ./AutoSell.bend")
    open('/home/user/mindustry-wiki/model/AutoVisit.bend','w').write(t.rstrip("\n")+"\n\n"+H)
if __name__=="__main__": write(H)
import re
a=H.index("def melt_site("); b=H.index("def visit_melt(")
S=H[a:b]
i=S.index("h: Sc.SiteMelt("); i2=S.index(":\n  (+quick")
sig=S[:i]; ret=S[i:i2]; ret=ret[ret.index(" -> "):]
k=S.index("  +few")
body=S[k:]
body=re.sub(r"M\.fst\(M\.Yes\(B\.has_nat.*?h5\)","inn",body); body=re.sub(r"M\.snd\(M\.Yes\(B\.has_nat.*?h5\)","gs",body)
by=sig.replace("melt_site","melt_by")+"+quick: Bool, +side: Bool, +so: M.Yes(Sw.sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side)), +inn: M.Yes(B.has_nat(Pl.p_outs(S.h_p(e)), o)), +gs: T.Le(1n, g), +ev: M.Yes(Pl.all_ways(Sp.near_of(p), Pl.Drops{o, g, quick, side}, S.h_parts(e), i)), +som: M.Yes(Pl.some_way(Sp.near_of(p), Pl.Opens{o, side}, S.h_parts(e), i)))"+ret+":\n"+body
st=S[:k].replace("(so, +h5) = h3\n","(so, h5) = h3\n  (inn, gs) = h5\n")+f"  melt_by({CA}, did, {MA}, {HA}, ep, tens, cr, e1, old, mc, ck, quick, side, so, inn, gs, ev, som)\n\n"
H=H[:a]+by+st+H[b:]
if __name__=="__main__": write(H)
