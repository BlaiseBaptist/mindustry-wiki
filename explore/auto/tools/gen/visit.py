import sys; sys.path.insert(0,'/tmp/gen')
import scene
from scene import SP,pat
MELT="Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}"
MF="+o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat"
MA="o, g, coal, sand, made, steps, rest"
X=f"Sp.Melt{{True{{}}, did, {MA}}}"
R="S.h_r(e)"
SITE="B.Lane{i, Sp.front_of(p), Sp.rot_of(p)}"
SUMS=lambda zs,w:f"coal_of(e, {zs}), sand_of(e, {zs}), Ta.sum({zs}, Ta.Yet{{}}), Ta.sum({zs}, Ta.Did{{}}), "
def tall_args(w="warm"): return f"Sp.r_t({R}), Sp.r_m({R}), Pl.p_k(S.h_p(e)), {w}, Sc.brim_of(e, M.Coal{{}}), Sc.brim_of(e, M.Sand{{}}), c0, s0, w0"
C=lambda z:f"Sc.coal_of(e, {z})"
D_=lambda z:f"Sc.sand_of(e, {z})"
Q=lambda z,k:f"Ta.sum({z}, Ta.{k}{{}})"
STALL="St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n)))"
WHY=f"St.OneOf({{warm == False{{}} : Bool}}, St.OneOf(T.Le(1n+{C('xs')}, Nat.mul(Sp.r_m({R}), Sc.brim_of(e, M.Coal{{}}))), T.Le(1n+{D_('xs')}, Nat.mul(Sp.r_m({R}), Sc.brim_of(e, M.Sand{{}})))))"
H=f'''# Any block of the print is updated, whatever it is there for: the print stands as before,
# and its numbers are what a tick may do.

# ---- A smelter: the numbers ----

def why_not(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +warm: Bool, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +did: Bool, {MF}, +d: Bool, +ready: Bool, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{{i}}, xs, w), +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{X}}} : Maybe<&2, Sp.Spot>}},
  hr: {{ready == False{{}} : Bool}} -> {{warm == False{{}} : Bool}}, h: St.OneOf({{d == True{{}} : Bool}}, {STALL})) -> St.OneOf({{d == True{{}} : Bool}}, {WHY}):
  match h:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{Inl{{x}}}}:
      Inr{{Inl{{hr(x)}}}}
    case Inr{{Inr{{Inl{{x}}}}}}:
      Inr{{Inr{{Inl{{Ga.starve_is(e, Some{{i}}, xs, w, i, M.Coal{{}}, True{{}}, did, {MA}, st, get, x, Sc.firm_some(e, t, z, fi), Sc.firm_coal(e, t, z, fi))}}}}}}
    case Inr{{Inr{{Inr{{x}}}}}}:
      Inr{{Inr{{Inr{{Ga.starve_is(e, Some{{i}}, xs, w, i, M.Sand{{}}, True{{}}, did, {MA}, st, get, x, Sc.firm_some(e, t, z, fi), Sc.firm_sand(e, t, z, fi))}}}}}}

def level_melt(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +warm: Bool, v: Sc.Eve, +xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +w: B.Work, +out: B.Work, +i: Nat, +did: Bool, {MF}, +d: Bool, +ready: Bool, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{{i}}, xs, w), +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{X}}} : Maybe<&2, Sp.Spot>}},
  hr: {{ready == False{{}} : Bool}} -> {{warm == False{{}} : Bool}}, +so: T.Le(Sl.sold_of(w), Sl.sold_of(out)), ea: Ml.Eaten(Sp.r_t({R}), Sp.r_m({R}), ready, coal, sand, xs, zs, d), h: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, zs, out):
  match v:
    case Sc.Eve{{+c0, +s0, +w0}}:
      (e1, e2) = ea
      (lc, ls) = e1
      (+uc, dc) = lc
      (+us, ds) = ls
      (e3, e4) = e2
      (+ey, ed) = e3
      (+hw, stall) = e4
      Tl.tall_melt({tall_args()}, {C('xs')}, {D_('xs')}, {Q('xs','Yet')}, {Q('xs','Did')}, {Q('xs','Worth')}, Sl.sold_of(w), {C('zs')}, {D_('zs')}, {Q('zs','Yet')}, {Q('zs','Did')}, {Q('zs','Worth')}, Sl.sold_of(out), d,
        uc, dc, us, ds, ey, ed, hw, so, why_not(e, t, z, warm, xs, w, i, did, {MA}, d, ready, fi, st, get, hr, stall), h)

# ---- One spot changes and nothing else ----

def line_none(+m: Nat, +b: Nat, +s: Nat, +s2: Nat, +y: Nat, +e: {{s2 == s : Nat}}) -> Tl.Line(m, b, s, s2, y):
  (A.le_of_eq(s2, s, e), Inl{{e}})

def worth_num(+a: Nat, +b: Nat, +x: Nat, +y: Nat, +s: Nat, +s2: Nat, +e: {{Nat.add(b, x) == Nat.add(a, y) : Nat}}, +h: T.Le(Nat.add(x, s), Nat.add(y, s2))) -> T.Le(Nat.add(a, s), Nat.add(b, s2)):
  T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.V{{4n}}}}, T.Plus{{T.V{{1n}}, T.V{{5n}}}}}}, [T.Claim{{T.Plus{{T.V{{0n}}, T.V{{3n}}}}, T.Plus{{T.V{{1n}}, T.V{{2n}}}}}}, T.Claim{{T.Plus{{T.V{{2n}}, T.V{{4n}}}}, T.Plus{{T.V{{3n}}, T.V{{5n}}}}}}], [a, b, x, y, s, s2], (A.le_of_eq(Nat.add(a, y), Nat.add(b, x), Equal.sym(Nat, Nat.add(b, x), Nat.add(a, y), e)), (h, Unit{{}})), {{==}})

def level_set(+e: S.Hall, +warm: Bool, v: Sc.Eve, +xs: +List<Sp.Spot>, +w: B.Work, +out: B.Work, +i: Nat, +x: Sp.Spot, +y: Sp.Spot, +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{x}} : Maybe<&2, Sp.Spot>}},
  +ec: {{Ta.val(Ta.InLine{{M.Coal{{}}, Sp.r_m({R})}}, x) == Ta.val(Ta.InLine{{M.Coal{{}}, Sp.r_m({R})}}, y) : Nat}}, +es: {{Ta.val(Ta.InLine{{M.Sand{{}}, Sp.r_m({R})}}, x) == Ta.val(Ta.InLine{{M.Sand{{}}, Sp.r_m({R})}}, y) : Nat}}, +ey: {{Ta.val(Ta.Yet{{}}, x) == Ta.val(Ta.Yet{{}}, y) : Nat}}, +ed: {{Ta.val(Ta.Did{{}}, x) == Ta.val(Ta.Did{{}}, y) : Nat}},
  +hw: T.Le(Nat.add(Ta.val(Ta.Worth{{}}, x), Nat.mul(40n, Sl.sold_of(w))), Nat.add(Ta.val(Ta.Worth{{}}, y), Nat.mul(40n, Sl.sold_of(out)))), h: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, List.set(&2, Sp.Spot, xs, i, y), out):
  match v:
    case Sc.Eve{{+c0, +s0, +w0}}:
      +zs = {{List.set(&2, Sp.Spot, xs, i, y) : +List<Sp.Spot>}}
      Tl.tall_on({tall_args()}, {C('xs')}, {D_('xs')}, {Q('xs','Yet')}, {Q('xs','Did')}, Nat.add({Q('xs','Worth')}, Nat.mul(40n, Sl.sold_of(w))), {C('zs')}, {D_('zs')}, {Q('zs','Yet')}, {Q('zs','Did')}, Nat.add({Q('zs','Worth')}, Nat.mul(40n, Sl.sold_of(out))),
        line_none(Sp.r_m({R}), Sc.brim_of(e, M.Coal{{}}), {C('xs')}, {C('zs')}, {Q('xs','Yet')}, Ta.sum_same(xs, i, Ta.InLine{{M.Coal{{}}, Sp.r_m({R})}}, x, y, get, ec)),
        line_none(Sp.r_m({R}), Sc.brim_of(e, M.Sand{{}}), {D_('xs')}, {D_('zs')}, {Q('xs','Yet')}, Ta.sum_same(xs, i, Ta.InLine{{M.Sand{{}}, Sp.r_m({R})}}, x, y, get, es)),
        Ta.sum_same(xs, i, Ta.Yet{{}}, x, y, get, ey), Ta.sum_same(xs, i, Ta.Did{{}}, x, y, get, ed),
        worth_num({Q('xs','Worth')}, {Q('zs','Worth')}, Ta.val(Ta.Worth{{}}, x), Ta.val(Ta.Worth{{}}, y), Nat.mul(40n, Sl.sold_of(w)), Nat.mul(40n, Sl.sold_of(out)), Ta.sum_set(xs, i, Ta.Worth{{}}, x, y, get), hw), h)

# ---- The head of a line ----

def swap_eq(+g: Nat, +g2: Nat, +a: Nat, +b: Nat, +e: {{Nat.add(b, g) == Nat.add(a, g2) : Nat}}) -> {{Nat.add(g, b) == Nat.add(g2, a) : Nat}}:
  Equal.trans(Nat, Nat.add(g, b), Nat.add(b, g), Nat.add(g2, a), A.add_comm(g, b), Equal.trans(Nat, Nat.add(b, g), Nat.add(a, g2), Nat.add(g2, a), e, A.add_comm(a, g2)))

def line_yet(+m: Nat, +b: Nat, +s: Nat, +s2: Nat, +y: Nat, +y2: Nat, +e: {{y2 == y : Nat}}, h: Tl.Line(m, b, s, s2, y2)) -> Tl.Line(m, b, s, s2, y):
  %e : Tl.Line(m, b, s, s2, _)
  h

def level_head(item: M.Item, +e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +warm: Bool, v: Sc.Eve, +xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +w: B.Work, +out: B.Work, +i: Nat, +quick: Bool, +g: Nat, +g2: Nat, +d: Dr.Due, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +lo: M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick)), +st: Pu.Stand(e, None{{}}, zs, out),
  +five: {{Co.more_here(g, Co.five(zs, item, Sp.r_m({R}))) == Co.more_here(g2, Co.five(xs, item, Sp.r_m({R}))) : Co.Five}}, +get: {{List.get(&2, Sp.Spot, zs, i) == Some{{Sp.Head{{False{{}}, item, quick, d, g2}}}} : Maybe<&2, Sp.Spot>}}, +credit: Ru.Credit({R}, item, quick, g, g2, d, zs), +cap: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m({R}), Sp.worth(item)))),
  +hs: T.Le(Sl.sold_of(w), Sl.sold_of(out)), h: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, zs, out):
  match item v:
    case M.Silicon{{}} v:
      Empty.absurd(Sc.Level(e, warm, v, zs, out), M.clash(so))
'''
for it,oth in (("Coal","Sand"),("Sand","Coal")):
    f=lambda sel:f"Equal.cong(Co.Five, Nat, q => Fw.{sel}(q), Co.more_here(g, Co.five(zs, M.{it}{{}}, Sp.r_m({R}))), Co.more_here(g2, Co.five(xs, M.{it}{{}}, Sp.r_m({R}))), five)"
    S1={"Coal":C,"Sand":D_}
    yy=f"line_yet(Sp.r_m({R}), Sc.brim_of(e, M.{it}{{}}), {S1[it]('xs')}, {S1[it]('zs')}, {Q('xs','Yet')}, {Q('zs','Yet')}, {f('c_yet')}, Ga.stuck_is({R}, zs, i, M.{it}{{}}, quick, Pl.p_k(S.h_p(e)), g, g2, d, {S1[it]('xs')}, get, melts_are(e, t, z, None{{}}, zs, out, st, fi), Sc.firm_owed(e, t, z, fi), cap, lo, swap_eq(g, g2, {S1[it]('xs')}, {S1[it]('zs')}, {f('c_here')}), credit))"
    nn=f"line_none(Sp.r_m({R}), Sc.brim_of(e, M.{oth}{{}}), {S1[oth]('xs')}, {S1[oth]('zs')}, {Q('xs','Yet')}, {f('c_other')})"
    a,b=(yy,nn) if it=="Coal" else (nn,yy)
    H+=f'''    case M.{it}{{}} Sc.Eve{{+c0, +s0, +w0}}:
      Tl.tall_on({tall_args()}, {C('xs')}, {D_('xs')}, {Q('xs','Yet')}, {Q('xs','Did')}, Nat.add({Q('xs','Worth')}, Nat.mul(40n, Sl.sold_of(w))), {C('zs')}, {D_('zs')}, {Q('zs','Yet')}, {Q('zs','Did')}, Nat.add({Q('zs','Worth')}, Nat.mul(40n, Sl.sold_of(out))),
        {a},
        {b},
        {f('c_yet')}, {f('c_did')},
        A.add_le_add({Q('xs','Worth')}, {Q('zs','Worth')}, Nat.mul(40n, Sl.sold_of(w)), Nat.mul(40n, Sl.sold_of(out)), A.le_of_eq({Q('xs','Worth')}, {Q('zs','Worth')}, Equal.sym(Nat, {Q('zs','Worth')}, {Q('xs','Worth')}, {f('c_worth')})), A.mul_le_mul_l(40n, Sl.sold_of(w), Sl.sold_of(out), hs)), h)
'''
H=H.replace("def level_head(",f'''def melts_are(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Maybe<&2, Nat>, +zs: +List<Sp.Spot>, +w: B.Work, +st: Pu.Stand(e, v, zs, w), +fi: Sc.Firm(e, t, z)) -> {{Ca.melts(Pl.kinds_of(zs)) == Pl.p_k(S.h_p(e)) : Nat}}:
  %Equal.sym(+List<Sp.Spot>, Pl.kinds_of(zs), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, zs, w, st)) : {{Ca.melts(_) == Pl.p_k(S.h_p(e)) : Nat}}
  Sc.firm_melts(e, t, z, fi)

def level_head(''',1)
def write(H):
    open('/home/user/mindustry-wiki/model/AutoLevel.bend','w').write(scene.imports(H).rstrip("\n").replace("import ./AutoSell.bend","import ./AutoScene.bend as Sc\nimport ./AutoSell.bend")+"\n\n"+H)
H=H.replace("# Any block of the print is updated, whatever it is there for: the print stands as before,\n# and its numbers are what a tick may do.","# What the update of a block does to the numbers of the tick.")
if __name__=="__main__": write(H)
