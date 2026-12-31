import re
f='AutoTie.bend'; s=open(f).read()
s=s.replace("""      Sp.Under(a, item, h)
    case o:""","""      Sp.Under(a, item, h)
    case Sp.Tail{fresh, +item, n, r, +h, from}:
      Sp.Under(a, item, h)
    case o:""",1)
a,b=s.split("def good_cap(",1)
i=a.rindex("+lh, +from}:\n      h\n")
a=a[:i]+"+lh, +from}:\n      (a, h1) = h\n      (nm, w) = a\n      ((nm, u), h1)\n"+a[i+len("+lh, +from}:\n      h\n"):]
open(f,'w').write(a+"def good_cap("+b)
f='AutoLevel.bend'; s=open(f).read()
k=s.index("def level_head(")
pre,t=s[:k],s[k:]
t=t.replace("def level_head(item: M.Item, +e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +warm","def level_five(item: M.Item, +e: S.Hall, +warm")
h,body=t.split(") -> Sc.Level(e, warm, v, zs, out):",1)
h=re.sub(r"\+i: Nat, \+quick: Bool, \+g: Nat, \+g2: Nat, \+d: Dr.Due, \+fi:.*?\n",
 "+g: Nat, +g2: Nat, +so: M.Yes(Co.solid(item)),\n",h,flags=re.S)
h=re.sub(r"\+get: .*?\n","+line: Tl.Line(Sp.r_m(S.h_r(e)), Sc.brim_of(e, item), Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.Yet{})),\n",h,flags=re.S)
def cut(b):
    while True:
        i=b.find("Ga.stuck_is(")
        if i<0: return b
        j=i+len("Ga.stuck_is("); d=1
        while d: 
            d+= {'(':1,')':-1}.get(b[j],0); j+=1
        b=b[:i]+"line"+b[j:]
body=cut(body)
new=h+") -> Sc.Level(e, warm, v, zs, out):"+body
new=new.rstrip()+"""

def level_head(+item: M.Item, +e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +warm: Bool, +v: Sc.Eve, +xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +w: B.Work, +out: B.Work, +i: Nat, +quick: Bool, +g: Nat, +g2: Nat, +d: Dr.Due, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +nl: M.No(Pl.by_link(S.h_p(e), item)), +lo: M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick)), +st: Pu.Stand(e, None{}, zs, out),
  +five: {Co.more_here(g, Co.five(zs, item, Sp.r_m(S.h_r(e)))) == Co.more_here(g2, Co.five(xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}, +get: {List.get(&2, Sp.Spot, zs, i) == Some{Sp.Head{False{}, item, quick, d, g2}} : Maybe<&2, Sp.Spot>}, +credit: Ru.Credit(S.h_r(e), item, quick, g, g2, d, zs), +cap: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +hs: T.Le(Sl.sold_of(w), Sl.sold_of(out)), h: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, zs, out):
  level_five(item, e, warm, v, xs, zs, w, out, g, g2, so, five,
    (%Equal.sym(Bool, Pl.by_link(S.h_p(e), item), False{}, nl) : Tl.Line(Sp.r_m(S.h_r(e)), Pl.brim(Pl.p_k(S.h_p(e)), item, _), Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.Yet{}))
      Ga.stuck_is(S.h_r(e), zs, i, item, quick, Pl.p_k(S.h_p(e)), g, g2, d, Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), get, melts_are(e, t, z, None{}, zs, out, st, fi), Sc.firm_owed(e, t, z, fi), cap, lo,
        swap_eq(g, g2, Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Equal.cong(Co.Five, Nat, q => Fw.c_here(q), Co.more_here(g, Co.five(zs, item, Sp.r_m(S.h_r(e)))), Co.more_here(g2, Co.five(xs, item, Sp.r_m(S.h_r(e)))), five)), credit)),
    hs, h)
"""
open(f,'w').write(pre+new)
