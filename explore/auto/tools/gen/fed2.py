import sys; sys.path.insert(0,'/tmp/gen')
from feed import imports, EX
from tie import GET, MB
from morn import EF,ET,EV,EN,EFOR,HALL,FREE,QC,QS,W0,GT,GN,HK,C,SA
# gates: entry, dir, back of each inlet
GA="+enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat"; GAN="enc, dic, bac, ens, dis, bas"
Z="+z: Pu.Sizes, +top: Nat"; ZN="z, top"
ST=f"{EV}, {GT}, {GA}, {Z}"; SN=f"{EN}, {GN}, {GAN}, {ZN}"
OUT=lambda en,di,ba,it: f"Mo.outs(3n, parts, {en}, B.part_at(parts, {en}), {di}, B.supply({ba}), {it})"
FI=lambda en,di,ba,it,ca,l,w: f"B.fill.go(6n, parts, B.tick_of(now, warm), {en}, {di}, {ba}, 1n, {it}, B.Fill{{Nat.add(M.ones({ca}), {l}), 0n, {w}}})"
CK=[("fix",f"Mr.Fixed({EN}, z)"),
 ("kc",GET("Pl.p_kinds(p)","jc",HK(C,"qc"))),("ks",GET("Pl.p_kinds(p)","js",HK(SA,"qs"))),
 ("lc",f"M.Yes(Ti.solo(Pl.p_kinds(p), jc, {C}))"),("ls",f"M.Yes(Ti.solo(Pl.p_kinds(p), js, {SA}))"),
 ("oc",f"M.Yes(Pl.line_ok(Pl.p_k(p), {C}, qc))"),("os",f"M.Yes(Pl.line_ok(Pl.p_k(p), {SA}, qs))"),
 ("vc",f"M.Yes(Pl.every(Pl.Feeds{{jc, {C}}}, {OUT('enc','dic','bac',C)}))"),("vs2",f"M.Yes(Pl.every(Pl.Feeds{{js, {SA}}}, {OUT('ens','dis','bas',SA)}))"),
 ("wc",f"M.Yes(Pl.some(Pl.Opens{{jc, False{{}}}}, {OUT('enc','dic','bac',C)}))"),("ws",f"M.Yes(Pl.some(Pl.Opens{{js, False{{}}}}, {OUT('ens','dis','bas',SA)}))"),
 ("few","Ni.Few(Pl.p_outs(p), Pl.p_kinds(p))"),("big","T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts)))"),
 ("mk","{Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}"),("some","T.Le(1n, m)"),("hw","T.Le(owed, Nat.mul(m, Pl.p_k(p)))"),
 ("gears",f"Pu.Gears(Sp.Rule{{ts, o, g, vq, vs, m, owed, 0n, {FREE}}}, z)")]
def both(L): return L[0] if len(L)==1 else f"M.Both({L[0]}, {both(L[1:])})"
CKT=", ".join(f"+{a}: {b}" for a,b in CK); CKN=", ".join(a for a,b in CK)
DAY=[("now","Nat"),("warm","Bool"),("cells","+List<B.Cell>"),("order","+List<Nat>"),("xs","+List<Sp.Spot>"),("gc","Nat"),("gs","Nat")]
DT=", ".join(f"+{a}: {b}" for a,b in DAY); DN=", ".join(a for a,b in DAY)
SU=[("ca","Bool"),("n1","Nat"),("p1","Nat"),("l1","Nat"),("d1","Nat"),("sa","Bool"),("n2","Nat"),("p2","Nat"),("l2","Nat"),("d2","Nat")]
SUT=", ".join(f"+{a}: {b}" for a,b in SU); SUN=", ".join(a for a,b in SU)
W=W0("cells","order")
F1=FI("enc","dic","bac",C,"ca","l1",W)
F2=lambda w:FI("ens","dis","bas",SA,"sa","l2",w)
SI=[("v1",f"Arr.Covered(gc, {QC}, 1n+p1, Nat.add(Nat.mul(l1, 1n+p1), d1))"),("u1",f"T.Le(Nat.mul(owed, 1n+p1), Nat.mul({QC}, n1))"),("w1","T.Le(d1, p1)"),
    ("v2",f"Arr.Covered(gs, {QS}, 1n+p2, Nat.add(Nat.mul(l2, 1n+p2), d2))"),("u2",f"T.Le(Nat.mul(owed, 1n+p2), Nat.mul({QS}, n2))"),("w2","T.Le(d2, p2)")]
SIT=", ".join(f"+{a}: {b}" for a,b in SI); SIN=", ".join(a for a,b in SI)
LO1=f"T.Le(Dt.debt(In.rest_of({F1}), n1, p1, ca, d1), p1)"
LO2=lambda f1:f"T.Le(Dt.debt(In.rest_of({F2(f'work_of({f1})')}), n2, p2, sa, d2), p2)"
E0=HALL("cells","now",FREE)
ET_=lambda a,b:HALL("cells","now",f"Sp.Tied{{{a}, {b}}}")
SEL=lambda it:f"Ta.InLine{{{it}, m}}"
HD=lambda fr,it,q,du,h:f"Sp.Head{{{fr}, {it}, {q}, {du}, {h}}}"
SET=lambda l,j,v:f"List.set(&2, Sp.Spot, {l}, {j}, {v})"
# what the two feeds leave: f1, f2 the fills
FACT=[("st",f"Pu.Stand({ET_('h1','h2')}, None{{}}, ys, w)"),("ou","Ta.Outlets(Pl.p_outs(p), ys, 0n, 0n)"),("fu","Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, w)"),
 ("ye","{Ta.sum(ys, Ta.Yet{}) == Pl.p_k(p) : Nat}"),("di","{Ta.sum(ys, Ta.Did{}) == 0n : Nat}"),("wo","{Ta.sum(ys, Ta.Worth{}) == Ta.sum(xs, Ta.Worth{}) : Nat}"),
 ("s1",f"T.Le(Nat.add(Ta.sum(xs, {SEL(C)}), owed), Ta.sum(ys, {SEL(C)}))"),("s2",f"T.Le(Nat.add(Ta.sum(xs, {SEL(SA)}), owed), Ta.sum(ys, {SEL(SA)}))"),
 ("c1",f"Arr.Covered(h1, {QC}, 1n+p1, Nat.add(Nat.mul(Nat.min(r1, 5n), 1n+p1), Dt.debt(r1, n1, p1, ca, d1)))"),
 ("c2",f"Arr.Covered(h2, {QS}, 1n+p2, Nat.add(Nat.mul(Nat.min(r2, 5n), 1n+p2), Dt.debt(r2, n2, p2, sa, d2)))")]
FEDT=f"Pour2({EN}, top, {DN}, {SUN}, "
MO=[("st0",f"Pu.Stand({E0}, None{{}}, xs, {W})"),("ou0","Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n)"),("fu0",f"Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, {W})"),("ye0","{Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}"),("di0","{Ta.sum(xs, Ta.Did{}) == 0n : Nat}"),
 ("frc","Bool"),("duc","Dr.Due"),("getc",GET("xs","jc",HD("frc",C,"qc","duc","gc"))),("cac",f"Li.Calm(gc, owed, {QC}, Sp.room(qc, False{{}}), 0n, Dr.rear(duc))"),
 ("frs","Bool"),("dus","Dr.Due"),("gets",GET("xs","js",HD("frs",SA,"qs","dus","gs"))),("cas",f"Li.Calm(gs, owed, {QS}, Sp.room(qs, False{{}}), 0n, Dr.rear(dus))")]
MOT=", ".join(f"+{a}: {b}" for a,b in MO); MON=", ".join(a for a,b in MO)
TK=lambda xs,j,it,q,en,di,ba,fr,du,g,n,pp,came,dd,f:f"In.Taken({E0}, B.tick_of(now, warm), z, {xs}, {j}, {it}, {q}, {en}, {di}, {ba}, {fr}, {du}, {g}, 1n+top, {n}, {pp}, {came}, {dd}, {f})"
TK1=lambda f:TK("xs","jc",C,"qc","enc","dic","bac","frc","duc","gc","n1","p1","ca","d1",f)
X1=SET("xs","jc",HD("fr1",C,"qc","du1","h1"))
TK2=lambda f:TK("ws1","js",SA,"qs","ens","dis","bas","frs","dus","gs","n2","p2","sa","d2",f)
GOAL=f"{FEDT}In.rest_of(fl1), In.rest_of(fl2), work_of(fl2))"
H=f'''# Both inlets, coal first: what the print is like before its blocks are updated.

def work_of(f: B.Fill) -> B.Work:
  match f:
    case B.Fill{{rest, k, w}}:
      w

# r1, r2: the items that are left at the inlets. h1, h2: the credits. ys: the
# spots. w: the work.
def Pour2({EV}, +top: Nat, {DT}, {SUT}, +r1: Nat, +r2: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +h1 => Sigma<&2, &2, Nat, +h2 => Sigma<&2, &2, +List<Sp.Spot>, +ys => {both([b for a,b in FACT])}>>>

# ---- The books of a feed ----

def grew(+m: Nat, +w: Nat, +g: Nat, +h: Nat, +k: Nat, +owed: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat,
  +e: {{Nat.add(b, Nat.add(Nat.mul(Nat.mul(m, w), u), g)) == Nat.add(a, Nat.add(Nat.mul(Nat.mul(m, w), v), h)) : Nat}}, +mn: {{v == Nat.add(k, u) : Nat}}, +wn: T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, Nat.mul(m, w))))) -> T.Le(Nat.add(a, owed), b):
  +q = {{Nat.mul(m, w) : Nat}}
  +e2 = {{Equal.trans(Nat, Nat.add(b, Nat.add(Nat.mul(q, u), g)), Nat.add(a, Nat.add(Nat.mul(q, v), h)), Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), e,
    Equal.cong(Nat, Nat, y => Nat.add(a, Nat.add(y, h)), Nat.mul(q, v), Nat.add(Nat.mul(k, q), Nat.mul(q, u)),
      Equal.trans(Nat, Nat.mul(q, v), Nat.mul(q, Nat.add(k, u)), Nat.add(Nat.mul(k, q), Nat.mul(q, u)), Equal.cong(Nat, Nat, y => Nat.mul(q, y), v, Nat.add(k, u), mn),
        Equal.trans(Nat, Nat.mul(q, Nat.add(k, u)), Nat.add(Nat.mul(q, k), Nat.mul(q, u)), Nat.add(Nat.mul(k, q), Nat.mul(q, u)), A.mul_add(q, k, u), Equal.cong(Nat, Nat, y => Nat.add(y, Nat.mul(q, u)), Nat.mul(q, k), Nat.mul(k, q), A.mul_comm(q, k))))))
    : {{Nat.add(b, Nat.add(Nat.mul(q, u), g)) == Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)) : Nat}}}}
  T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.V{{2n}}}}, [T.Claim{{T.Plus{{T.V{{0n}}, T.Plus{{T.Plus{{T.V{{6n}}, T.V{{5n}}}}, T.V{{4n}}}}}}, T.Plus{{T.V{{2n}}, T.Plus{{T.V{{5n}}, T.V{{3n}}}}}}}}, T.Claim{{T.Plus{{T.V{{3n}}, T.V{{1n}}}}, T.Plus{{T.V{{4n}}, T.V{{6n}}}}}}], [a, owed, b, g, h, Nat.mul(q, u), Nat.mul(k, q)],
    (A.le_of_eq(Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), Nat.add(b, Nat.add(Nat.mul(q, u), g)), Equal.sym(Nat, Nat.add(b, Nat.add(Nat.mul(q, u), g)), Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), e2)), (wn, Unit{{}})), {{==}})

def went_grew(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, w: Li.Went(g, owed, q, k, h)) -> T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))):
  (a, b) = w
  (c, d) = b
  c

# ---- After the second feed ----

def gears_at({EV}, +z: Pu.Sizes, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +h: Pu.Gears(Sp.Rule{{ts, o, g, vq, vs, m, owed, 0n, {FREE}}}, z)) -> Pu.Gears(S.h_r({HALL("olds","now","cap")}), z):
  h

'''
CTX=f"{ST}, {DT}, {SUT}, {CKT}, {MOT}"
CTXN=f"{SN}, {DN}, {SUN}, {CKN}, {MON}"
A1=[("fr1","Bool"),("du1","Dr.Due"),("h1","Nat"),("k1","Nat"),("r1","Nat")]
A1F=lambda x1:[("a1",f"Li.Went(gc, owed, {QC}, k1, h1)"),("a2",f"Arr.Covered(h1, {QC}, 1n+p1, Nat.add(Nat.mul(Nat.min(r1, 5n), 1n+p1), Dt.debt(r1, n1, p1, ca, d1)))"),("a3","{Dr.many(du1) == Nat.add(k1, Dr.many(duc)) : Nat}")]
A1T=", ".join(f"+{a}: {b}" for a,b in A1+A1F(0)); A1N=", ".join(a for a,b in A1+A1F(0))
X2=SET(X1,"js",HD("fr2",SA,"qs","du2","h2"))
A2=[("fr2","Bool"),("du2","Dr.Due"),("h2","Nat"),("k2","Nat"),("r2","Nat")]
A2F=[("b1",f"Li.Went(gs, owed, {QS}, k2, h2)"),("b2",f"Arr.Covered(h2, {QS}, 1n+p2, Nat.add(Nat.mul(Nat.min(r2, 5n), 1n+p2), Dt.debt(r2, n2, p2, sa, d2)))"),("b3","{Dr.many(du2) == Nat.add(k2, Dr.many(dus)) : Nat}")]
A2T=", ".join(f"+{a}: {b}" for a,b in A2+A2F); A2N=", ".join(a for a,b in A2+A2F)
O1=HD("frc",C,"qc","duc","gc"); N1=HD("fr1",C,"qc","du1","h1"); O2=HD("frs",SA,"qs","dus","gs"); N2_=HD("fr2",SA,"qs","du2","h2")
def same(sel): # sum over X2 == sum over xs
    return f"Equal.trans(Nat, Ta.sum({X2}, {sel}), Ta.sum({X1}, {sel}), Ta.sum(xs, {sel}), Ta.sum_same({X1}, js, {sel}, {O2}, {N2_}, gets1, {{==}}), Ta.sum_same(xs, jc, {sel}, {O1}, {N1}, getc, {{==}}))"
def SUMS(it,xs,j,old,new,get): return f"Ta.sum_set({xs}, {j}, {SEL(it)}, {old}, {new}, {get})"
H+=f'''# w: the work after both.
def both_in({CTX}, +w: B.Work, {A1T}, {A2T},
  +gets1: {GET(X1,"js",O2)}, +st2: Pu.Stand({E0}, None{{}}, {X2}, w), +fu2: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, w)) -> {FEDT}r1, r2, w):
  +ys = {{{X2} : +List<Sp.Spot>}}
  +ki = {{Mr.kinds_in({EN}, cells, now, {FREE}, ys, w, st2) : {{Pl.kinds_of(ys) == Pl.p_kinds(p) : +List<Sp.Spot>}}}}
  +g1 = {{Ti.get_other({X1}, js, jc, {O2}, {N1}, {N2_}, gets1, Ta.get_set(xs, jc, {O1}, {N1}, getc), {{==}}, {{==}}) : {GET(X2,"jc",N1)}}}
  +g2 = {{Ta.get_set({X1}, js, {O2}, {N2_}, gets1) : {GET(X2,"js",N2_)}}}
  (h1, (h2, (ys, (Ti.stand_cap(p, parts, cells, ts, o, g, vq, vs, m, owed, now, {FREE}, Sp.Tied{{h1, h2}}, ys, w,
      Ti.unders_two(ys, h1, h2,
        Ti.limits_solo(ys, jc, {C}, h1, fr1, qc, du1, h1, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(ys), Pl.p_kinds(p), ki) : M.Yes(Ti.solo(_, jc, {C}))
          lc), g1, A.le_refl(h1)),
        Ti.limits_solo(ys, js, {SA}, h2, fr2, qs, du2, h2, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(ys), Pl.p_kinds(p), ki) : M.Yes(Ti.solo(_, js, {SA}))
          ls), g2, A.le_refl(h2))), st2),
    (Ta.outlets_same(Pl.p_outs(p), {X1}, 0n, 0n, js, {O2}, {N2_}, gets1, {{==}}, Ta.outlets_same(Pl.p_outs(p), xs, 0n, 0n, jc, {O1}, {N1}, getc, {{==}}, ou0)), (fu2,
      (Equal.trans(Nat, Ta.sum(ys, Ta.Yet{{}}), Ta.sum(xs, Ta.Yet{{}}), Pl.p_k(p), {same("Ta.Yet{}")}, ye0), (Equal.trans(Nat, Ta.sum(ys, Ta.Did{{}}), Ta.sum(xs, Ta.Did{{}}), 0n, {same("Ta.Did{}")}, di0), ({same("Ta.Worth{}")},
        ((%Equal.sym(Nat, Ta.sum(ys, {SEL(C)}), Ta.sum({X1}, {SEL(C)}), Ta.sum_same({X1}, js, {SEL(C)}, {O2}, {N2_}, gets1, {{==}})) : T.Le(Nat.add(Ta.sum(xs, {SEL(C)}), owed), _)
            grew(m, 40n, gc, h1, k1, owed, Ta.sum(xs, {SEL(C)}), Ta.sum({X1}, {SEL(C)}), Dr.many(duc), Dr.many(du1), {SUMS(C,"xs","jc",O1,N1,"getc")}, a3, went_grew(gc, owed, {QC}, k1, h1, a1))),
          ((%Ta.sum_same(xs, jc, {SEL(SA)}, {O1}, {N1}, getc, {{==}}) : T.Le(Nat.add(_, owed), Ta.sum(ys, {SEL(SA)}))
              grew(m, 20n, gs, h2, k2, owed, Ta.sum({X1}, {SEL(SA)}), Ta.sum(ys, {SEL(SA)}), Dr.many(dus), Dr.many(du2), {SUMS(SA,X1,"js",O2,N2_,"gets1")}, b3, went_grew(gs, owed, {QS}, k2, h2, b1))),
            (a2, b2))))))))))))

# ---- The second feed ----

def sand_in({CTX}, {A1T}, +gets1: {GET(X1,"js",O2)}, f: B.Fill, t2: {TK2("f").replace("ws1",X1)}) -> {FEDT}r1, In.rest_of(f), work_of(f)):
  match f:
    case B.Fill{{+r2, +k2, +w2}}:
      (+h2, x1) = t2
      (+du2, x2) = x1
      (+fr2, x3) = x2
      (st2, x4) = x3
      (hm, x5) = x4
      (b1, x6) = x5
      (b2, x7) = x6
      (b3, x8) = x7
      (dn, fu2) = x8
      both_in({CTXN}, w2, {A1N}, {A2N}, gets1, st2, fu2)

def sand_go({CTX}, {A1T}, +w1x: B.Work, {SIT}, +low2: T.Le(Dt.debt(In.rest_of({F2("w1x")}), n2, p2, sa, d2), p2),
  +st1: Pu.Stand({E0}, None{{}}, {X1}, w1x), +dn1: {{Se.done_of(w1x) == Nil{{}} : +List<Nat>}}, +fu1: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, w1x)) -> {FEDT}r1, In.rest_of({F2("w1x")}), work_of({F2("w1x")})):
  +gets1 = {{Ti.get_other(xs, jc, js, {O1}, {O2}, {N1}, getc, gets, {{==}}, {{==}}) : {GET(X1,"js",O2)}}}
  sand_in({CTXN}, {A1N}, gets1, {F2("w1x")},
    In.inlet_is({E0}, B.tick_of(now, warm), z, {X1}, js, {SA}, qs, ens, dis, bas, frs, dus, gs, 1n+top, sa, n2, p2, l2, d2, Pl.p_k(p), w1x, {{==}}, gears_at({EN}, z, cells, now, {FREE}, gears), some, hw, {{==}}, os, vs2, ws, gets1, cas, st1, dn1, fu1, v2, u2, w2, low2))

def coal_in({CTX}, {SIT}, f: B.Fill, +low2: T.Le(Dt.debt(In.rest_of({F2("work_of(f)")}), n2, p2, sa, d2), p2), t1: {TK1("f")}) -> {FEDT}In.rest_of(f), In.rest_of({F2("work_of(f)")}), work_of({F2("work_of(f)")})):
  match f:
    case B.Fill{{+r1, +k1, +wx}}:
      (+h1, x1) = t1
      (+du1, x2) = x1
      (+fr1, x3) = x2
      (st1, x4) = x3
      (hm, x5) = x4
      (a1, x6) = x5
      (a2, x7) = x6
      (a3, x8) = x7
      (dn, fu1) = x8
      sand_go({CTXN}, {A1N}, wx, {SIN}, low2, st1, dn, fu1)

law pour_is:
  @@FORS@@
  for +low1: {LO1}
  for +low2: {LO2(F1)}
  {FEDT}In.rest_of({F1}), In.rest_of({F2(f"work_of({F1})")}), work_of({F2(f"work_of({F1})")}))

def pour_is({CTXN}, {SIN}, low1, low2):
  coal_in({CTXN}, {SIN}, {F1}, low2,
    In.inlet_is({E0}, B.tick_of(now, warm), z, xs, jc, {C}, qc, enc, dic, bac, frc, duc, gc, 1n+top, ca, n1, p1, l1, d1, Pl.p_k(p), {W}, {{==}}, gears_at({EN}, z, cells, now, {FREE}, gears), some, hw, {{==}}, oc, vc, wc, getc, cac, st0, {{==}}, fu0, v1, u1, w1, low1))
'''
def fors(t):
    import re
    return "\n  ".join("for "+x for x in re.split(r", (?=\+\w+: )",t))
H=H.replace("@@FORS@@",fors(CTX+", "+SIT))
EX3=EX+[f"import ./{f}.bend as {n}" for f,n in [("AutoTally","Ta"),("AutoGoes","Go"),("AutoTie","Ti"),("AutoNight","Ni"),("AutoMorn","Mr"),("AutoInlet","In"),("AutoCaps","Ca"),("AutoScene","Sc"),("AutoState","S"),("ThreeDebt","Dt")]]
if __name__=="__main__":
    open('/home/user/mindustry-wiki/model/AutoFed.bend','w').write(imports(H,EX3)+H)
