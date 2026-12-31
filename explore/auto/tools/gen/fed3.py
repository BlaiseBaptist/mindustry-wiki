import re,subprocess
D='/home/user/mindustry-wiki/model/'
def old(f): return subprocess.run(['git','-C',D,'show','eae656a5:model/%s.bend'%f],capture_output=True,text=True).stdout
MS="Maybe<&2, Sp.Spot>"
def patch(s):
    for c,q,j,I in (("c","qc","jc","Coal"),("s","qs","js","Sand")):
        s=s.replace(f"+{q}: Bool",f"+{q}: Pl.Lip")
        s=s.replace("{List.get(&2, Sp.Spot, Pl.p_kinds(p), %s) == Some{Sp.Head{False{}, M.%s{}, %s, Dr.D0{}, 0n}} : %s}"%(j,I,q,MS),"Ti.Stem(Pl.p_kinds(p), %s, M.%s{}, %s)"%(j,I,q))
        s=s.replace("Ti.solo(Pl.p_kinds(p), %s, M.%s{})"%(j,I),"Ti.solo(Pl.p_kinds(p), Pl.holder(%s, %s), M.%s{})"%(j,q,I))
        s=s.replace("Pl.line_ok(Pl.p_k(p), M.%s{}, %s)"%(I,q),"Pl.lip_ok(Pl.p_k(p), M.%s{}, %s)"%(I,q))
        en,di,ba=("enc","dic","bac") if c=="c" else ("ens","dis","bas")
        O=f"Mo.outs(3n, parts, {en}, B.part_at(parts, {en}), {di}, B.supply({ba}), M.{I}{{}})"
        s=s.replace("M.Yes(Pl.every(Pl.Feeds{%s, M.%s{}}, %s))"%(j,I,O),f"Pl.Gives(parts, {en}, {j}, M.{I}{{}}, {q}, {di}, {ba})")
        op="M.Yes(Pl.some(Pl.Opens{%s, False{}}, %s))"%(j,O)
        w="wc" if c=="c" else "ws"
        s=s.replace(f", +{w}: {op}","").replace(f"  for +{w}: {op}\n","")
        g="gc" if c=="c" else "gs"
        get="{List.get(&2, Sp.Spot, xs, %s) == Some{Sp.Head{fr%s, M.%s{}, %s, du%s, %s}} : %s}"%(j,c,I,q,c,g,MS)
        ca="Li.Calm(%s, owed, Nat.mul(m, %s), Sp.room(%s, False{}), 0n, Dr.rear(du%s))"%(g,"40n" if c=="c" else "20n",q,c)
        F="Mr.Front(xs, %s, M.%s{}, %s, owed, Nat.mul(m, %s), %s)"%(j,I,q,"40n" if c=="c" else "20n",g)
        s=s.replace(f", +fr{c}: Bool, +du{c}: Dr.Due, +get{c}: {get}, +ca{c}: {ca}",f", +fr{c}: {F}")
        s=s.replace(f"  for +fr{c}: Bool\n  for +du{c}: Dr.Due\n  for +get{c}: {get}\n  for +ca{c}: {ca}\n",f"  for +fr{c}: {F}\n")
    s=s.replace("vc, vs2, wc, ws","vc, vs2").replace("frc, duc, getc, cac, frs, dus, gets, cas","frc, frs")
    s=s.replace("hw, gears","hw, gears, lit")
    G="Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z)"
    s=s.replace(f"+gears: {G},",f"+gears: {G}, +lit: Sc.Lit(warm, cells),").replace(f"  for +gears: {G}\n",f"  for +gears: {G}\n  for +lit: Sc.Lit(warm, cells)\n")
    return s
if __name__=="__main__":
    s=old("AutoFed"); 
    head=s[:s.index("# ---- The books of a feed ----")]
    ga=s[s.index("def gears_at("):s.index("# w: the work after both.")]
    law=patch(s[s.index("law pour_is:"):])
    i=law.index("\ndef pour_is(")
    dfl=law[i+1:law.index("\n",i+1)+1]
    lawt=law[:i+1]
    P2=re.search(r"\n  (Pour2\(.*\))\n",lawt).group(1)
    head=head.replace("import ./AutoLine.bend as Li\n","import ./AutoIntake.bend as Ik\nimport ./AutoKin.bend as Ki\nimport ./AutoLine.bend as Li\n").replace("import ./AutoState.bend as S\n","import ./AutoScene.bend as Sc\nimport ./AutoState.bend as S\n")
    PL="+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat"
    cP="p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2"
    E="S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}"
    IC=lambda f:f"Ik.Intake({E}, xs, jc, M.Coal{{}}, gc, 1n+top, n1, p1, ca, d1, {f})"
    IS=lambda f:f"Ik.Intake({E}, ys1, js, M.Sand{{}}, gs, 1n+top, n2, p2, sa, d2, {f})"
    LEV=lambda r,n,p,c,d:f"Nat.add(Nat.mul(Nat.min({r}, 5n), 1n+{p}), Dt.debt({r}, {n}, {p}, {c}, {d}))"
    IL=lambda I:"Ta.InLine{M.%s{}, m}"%I
    C1=f"+ye0: {{Ta.sum(xs, Ta.Yet{{}}) == Pl.p_k(p) : Nat}}, +di0: {{Ta.sum(xs, Ta.Did{{}}) == 0n : Nat}}, +r1: Nat, +h1: Nat, +ys1: +List<Sp.Spot>, +kin1: Ki.Kin(M.Coal{{}}, xs, ys1), +gr1: T.Le(Nat.add(Ta.sum(xs, {IL('Coal')}), owed), Ta.sum(ys1, {IL('Coal')})), +cv1: Arr.Covered(h1, Nat.mul(m, 40n), 1n+p1, {LEV('r1','n1','p1','ca','d1')}), +lm1: Ti.Limits(M.Coal{{}}, h1, ys1)"
    cC1="ye0, di0, r1, h1, ys1, kin1, gr1, cv1, lm1"
    K1=lambda k:f"Ki.kin_sum({k}, M.Coal{{}}, xs, ys1, {{==}}, kin1)"
    K2=lambda k:f"Ki.kin_sum({k}, M.Sand{{}}, ys1, ys, {{==}}, kin2)"
    def back(k): # sum ys == sum xs
        return f"Equal.sym(Nat, Ta.sum(xs, {k}), Ta.sum(ys, {k}), Equal.trans(Nat, Ta.sum(xs, {k}), Ta.sum(ys1, {k}), Ta.sum(ys, {k}), {K1(k)}, {K2(k)}))"
    new=f'''# ---- After both ----

def both_in({PL}, {C1}, +r2: Nat, +w: B.Work, +h2: Nat, +ys: +List<Sp.Spot>, +st: Pu.Stand({E}, None{{}}, ys, w), +ou: Ta.Outlets(Pl.p_outs(p), ys, 0n, 0n), +fu: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, w), +kin2: Ki.Kin(M.Sand{{}}, ys1, ys), +gr2: T.Le(Nat.add(Ta.sum(ys1, {IL('Sand')}), owed), Ta.sum(ys, {IL('Sand')})), +cv2: Arr.Covered(h2, Nat.mul(m, 20n), 1n+p2, {LEV('r2','n2','p2','sa','d2')}), +lm2: Ti.Limits(M.Sand{{}}, h2, ys)) -> Pour2({cP}, r1, r2, w):
  (h1, (h2, (ys, (Ti.stand_cap(p, parts, cells, ts, o, g, vq, vs, m, owed, now, Sp.Free{{}}, Sp.Tied{{h1, h2}}, ys, w,
      Ti.unders_two(ys, h1, h2, Ki.limits_kin(M.Sand{{}}, M.Coal{{}}, h1, ys1, ys, {{==}}, kin2, lm1), lm2), st),
    (ou, (fu,
      (Equal.trans(Nat, Ta.sum(ys, Ta.Yet{{}}), Ta.sum(xs, Ta.Yet{{}}), Pl.p_k(p), {back('Ta.Yet{}')}, ye0),
      (Equal.trans(Nat, Ta.sum(ys, Ta.Did{{}}), Ta.sum(xs, Ta.Did{{}}), 0n, {back('Ta.Did{}')}, di0),
      ({back('Ta.Worth{}')},
        ((%{K2(IL('Coal'))} : T.Le(Nat.add(Ta.sum(xs, {IL('Coal')}), owed), _)
            gr1),
          ((%Equal.sym(Nat, Ta.sum(xs, {IL('Sand')}), Ta.sum(ys1, {IL('Sand')}), {K1(IL('Sand'))}) : T.Le(Nat.add(_, owed), Ta.sum(ys, {IL('Sand')}))
              gr2),
            (cv1, cv2))))))))))))

def sand_in({PL}, +js: Nat, {C1}, f: B.Fill, x: {IS('f')}) -> Pour2({cP}, r1, In.rest_of(f), work_of(f)):
  match f:
    case B.Fill{{+r2, +k2, +w}}:
      (+h2, x1) = x
      (+ys, x2) = x1
      (st, x3) = x2
      (ou, x4) = x3
      (fu, x5) = x4
      (dn, x6) = x5
      (kin2, x7) = x6
      (gr2, x8) = x7
      (cv2, lm2) = x8
      both_in({cP}, {cC1}, r2, w, h2, ys, st, ou, fu, kin2, gr2, cv2, lm2)

# The sand's line is what it was before the coal came.
def front_kin(+xs: +List<Sp.Spot>, +ys: +List<Sp.Spot>, +js: Nat, lip: Pl.Lip, +owed: Nat, +q: Nat, +g: Nat, +kin: Ki.Kin(M.Coal{{}}, xs, ys), h: Mr.Front(xs, js, M.Sand{{}}, lip, owed, q, g)) -> Mr.Front(ys, js, M.Sand{{}}, lip, owed, q, g):
  match lip:
    case Pl.Onto{{+quick}}:
      (+fresh, h1) = h
      (+due, h2) = h1
      (gl, ca) = h2
      (fresh, (due, (Ki.kin_get(M.Coal{{}}, xs, ys, js, M.Sand{{}}, Sp.Head{{fresh, M.Sand{{}}, quick, due, g}}, gl, {{==}}, {{==}}, {{==}}, kin), ca)))
    case Pl.Thru{{+far}}:
      (+n, h1) = h
      (+odd, h2) = h1
      (+had, h3) = h2
      (+n2, h4) = h3
      (+r, h5) = h4
      (gl, h6) = h5
      (gt, h7) = h6
      (n, (odd, (had, (n2, (r, (Ki.kin_get(M.Coal{{}}, xs, ys, js, M.Sand{{}}, Sp.Link{{True{{}}, M.Sand{{}}, n, odd, had, far}}, gl, {{==}}, {{==}}, {{==}}, kin),
        (Ki.kin_get(M.Coal{{}}, xs, ys, far, M.Sand{{}}, Sp.Tail{{True{{}}, M.Sand{{}}, n2, r, g, js}}, gt, {{==}}, {{==}}, {{==}}, kin), h7)))))))

'''
    BIG=law[law.index("  for +p"):]
    # coal_in: args of pour_is without low1, plus fill
    params=[l[6:] for l in lawt.split("\n") if l.startswith("  for ")]
    pn=[re.match(r"\+?(\w+):",x).group(1) for x in params]
    W0="B.Work{cells, Nil{}, order, 0n, False{}, False{}}"
    F1=f"B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{{}}, B.Fill{{Nat.add(M.ones(ca), l1), 0n, {W0}}})"
    assert F1 in lawt
    F2="B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, work_of(%s)})"%F1
    assert F2 in lawt
    keep=[x for x,n in zip(params,pn) if n not in ("low1","low2")]
    kn=[n for n in pn if n not in ("low1","low2")]
    low2=[x for x,n in zip(params,pn) if n=="low2"][0]
    F2f=F2.replace(F1,"f")
    sand=lambda w,ys,ou,st,dn,fu:f"Ik.intake_is(qs, {E}, B.tick_of(now, warm), {ys}, js, M.Sand{{}}, dis, bas, gs, 1n+top, sa, n2, p2, l2, d2, Pl.p_k(p), {w}, z, ens, {{==}}, gears_at(p, parts, ts, o, g, vq, vs, m, owed, z, cells, now, Sp.Free{{}}, gears), some, hw, {{==}}, os, vs2, ls, front_kin(xs, ys1, js, qs, owed, Nat.mul(m, 20n), gs, kin1, frs), {ou}, {st}, {dn}, {fu}, v2, u2, w2, low2)"
    new+=f'''def coal_in({", ".join(keep)}, f: B.Fill, {low2.replace(F1,"f")}, x: {IC('f')}) -> {P2.replace(F2,"@@").replace(F1,"f").replace("@@",F2f)}:
  match f:
    case B.Fill{{+r1, +k1, +w}}:
      (+h1, x1) = x
      (+ys1, x2) = x1
      (st, x3) = x2
      (ou, x4) = x3
      (fu, x5) = x4
      (dn, x6) = x5
      (+kin1, x7) = x6
      (+gr1, x8) = x7
      (cv1, lm1) = x8
      sand_in({cP}, js, {cC1}, {F2f.replace("work_of(f)","w")}, {sand("w","ys1","ou","st","dn","fu")})

'''
    pf=f'''  coal_in({", ".join(kn)}, {F1}, low2,
    Ik.intake_is(qc, {E}, B.tick_of(now, warm), xs, jc, M.Coal{{}}, dic, bac, gc, 1n+top, ca, n1, p1, l1, d1, Pl.p_k(p), {W0}, z, enc, {{==}}, gears_at(p, parts, ts, o, g, vq, vs, m, owed, z, cells, now, Sp.Free{{}}, gears), some, hw, {{==}}, oc, vc, lc, frc, ou0, st0, {{==}}, fu0, v1, u1, w1, low1))
'''
    open(D+'AutoFed.bend','w').write(head+"# ---- The books of a feed ----\n\n"+ga+new+lawt+dfl+pf)
