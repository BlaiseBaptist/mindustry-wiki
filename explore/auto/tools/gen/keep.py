import sys,re; sys.path.insert(0,'/tmp/gen')
from start import *
PLN="Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}"
SA="+places: +List<B.Tile>, +bs: +List<B.Part>, +ns: +List<Pl.Ways>, +ks: +List<Sp.Spot>, +order: +List<Nat>, +outs: +List<Nat>, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +k: Nat, +top: Nat"
SN=re.sub(r"\+(\w+): .*?(?=, \+|$)",r"\1",SA)
def EN(e,d,b,it,ps="bs"): return f"D.ends({ps}, {e}, {d}, B.supply({b}), {it})"
CO,SD="M.Coal{}","M.Sand{}"
G1=("enc","dic","bac",CO); G2=("ens","dis","bas",SD)
CC=[("plain","Ds.plain_all(places, places)"),("fits",f"Si.fits({PLN}, bs, ns, ks, 0n)"),("born","Sa.born(places, bs, ks, order, 0n)"),("ready",f"Sa.ready({PLN}, order, 1n+top)"),
 ("kc","lead_ok(List.get(&2, Sp.Spot, ks, jc), M.Coal{}, qc)"),("ks_","lead_ok(List.get(&2, Sp.Spot, ks, js), M.Sand{}, qs)"),
 ("lc","Ti.solo(ks, jc, M.Coal{})"),("ls","Ti.solo(ks, js, M.Sand{})"),("oc","Pl.line_ok(k, M.Coal{}, qc)"),("os","Pl.line_ok(k, M.Sand{}, qs)"),
 ("vc",f"Pl.every(Pl.Feeds{{jc, M.Coal{{}}}}, {EN(*G1)})"),("vs2",f"Pl.every(Pl.Feeds{{js, M.Sand{{}}}}, {EN(*G2)})"),("wc",f"Pl.some(Pl.Opens{{jc, False{{}}}}, {EN(*G1)})"),("ws",f"Pl.some(Pl.Opens{{js, False{{}}}}, {EN(*G2)})"),
 ("few","few_ok(outs, ks)"),("big","Nat.is_le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, bs)))"),("mk","Nat.is_eq(Ca.melts(ks), k)"),
 ("bc","Nat.is_le(1n+k, Pl.brim(k, M.Coal{}))"),("bs_","Nat.is_le(1n+k, Pl.brim(k, M.Sand{}))"),("rc",f"Ga.room_ok({PLN}, M.Coal{{}})"),("rs",f"Ga.room_ok({PLN}, M.Sand{{}})"),("good","An.outs_ok(outs, ks)")]
cc=dict(zip([a for a,_ in CC],pick([b for _,b in CC],"h")))
LP="B.parts(places, 0n, places, ts, on, orders)"; LC="B.cells(places, 0n, places, orders, used)"
RN="ts, o, g, vq, vs, m, owed"; RA2="+ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat"
RU0="Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}"
HEADK=lambda j,it,q:f"{{List.get(&2, Sp.Spot, ks, {j}) == Some{{Sp.Head{{False{{}}, {it}, {q}, Dr.D0{{}}, 0n}}}} : Maybe<&2, Sp.Spot>}}"
def fors(A): return "".join(f"  for {z}\n" for z in re.split(r", (?=\+)",A))
AIM=f"Rd.Aim{{{PLN}, {LP}, {RN}, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2}}"
PLT=f"B.Plant{{{LP}, [B.Feed{{enc, dic, bac, M.Coal{{}}, c}}, B.Feed{{ens, dis, bas, M.Sand{{}}, d}}]}}"
STT=f"B.State{{{LC}, order, [0n, 0n], 0n, False{{}}, False{{}}}}"
MIND=f"Rd.Mind{{{LC}, order, 0n, False{{}}, 0n, 0n, 0n, 0n, Sa.starts(ks), 0n, 0n, 0n, 0n, c, d}}"
SIDE=lambda q,i,n,p:f"Ri.Side(owed, Nat.mul(m, {q}n), {n}, {p}, 0n, 0n, 0n, S9.seen(w, {i}n, {PLT}, {STT}))"
def toparts(law,q,g): return f"Ds.{law}({q}, {LP}, bs, eb, {g[0]}, {g[1]}, B.supply({g[2]}), {g[3]}, "
H=f'''# A checked print keeps what the ticks need from its first moment on.

# ---- What is checked, as yes or no ----

# The head of a line, as an empty belt.
def lead_ok(x: Maybe<&2, Sp.Spot>, +item: M.Item, +quick: Bool) -> Bool:
  match x:
    case Some{{Sp.Head{{False{{}}, it, q, Dr.D0{{}}, 0n}}}}:
      M.same_item(it, item) && Bool.not(Bool.xor(q, quick))
    case o:
      False{{}}

def lead_as(it: M.Item, item: M.Item, q: Bool, quick: Bool, +h: M.Yes(M.same_item(it, item) && Bool.not(Bool.xor(q, quick)))) -> {{Some{{Sp.Head{{False{{}}, it, q, Dr.D0{{}}, 0n}}}} == Some{{Sp.Head{{False{{}}, item, quick, Dr.D0{{}}, 0n}}}} : Maybe<&2, Sp.Spot>}}:
  match it item q quick:
'''
for a in ("Coal","Sand","Silicon"):
    for b in ("Coal","Sand","Silicon"):
        for q in ("True","False"):
            for r in ("True","False"):
                hd=lambda i,k_:f"Some{{Sp.Head{{False{{}}, M.{i}{{}}, {k_}{{}}, Dr.D0{{}}, 0n}}}}"
                H+=f"    case M.{a}{{}} M.{b}{{}} {q}{{}} {r}{{}}:\n      "+("{==}" if (a,q)==(b,r) else f"Empty.absurd({{{hd(a,q)} == {hd(b,r)} : Maybe<&2, Sp.Spot>}}, M.clash(h))")+"\n"
gl=lambda x:f"{{{x} == Some{{Sp.Head{{False{{}}, item, quick, Dr.D0{{}}, 0n}}}} : Maybe<&2, Sp.Spot>}}"
H+=f'''
def lead_sound(x: Maybe<&2, Sp.Spot>, +item: M.Item, +quick: Bool, +h: M.Yes(lead_ok(x, item, quick))) -> {gl("x")}:
  match x:
    case None{{}}:
      Empty.absurd({gl("None{}")}, M.clash(h))
'''
def no(p): return f"    case Some{{{p}}}:\n      Empty.absurd({gl('Some{'+p.replace('+','').replace('1nn','1n+n')+'}')}, M.clash(h))\n"
for kk,f in SPX:
    if kk!="Head": H+=no(spp(kk,f.replace("quick","q9")))
    else:
        H+=no("Sp.Head{True{}, +it, +q, +due, +hh}")
        for dd in ("Dr.D1{+e1}","Dr.D2{+e1, +e2}","Dr.D3{+e1, +e2, +e3}"): H+=no(f"Sp.Head{{False{{}}, +it, +q, {dd}, +hh}}")
        H+=f"    case Some{{Sp.Head{{False{{}}, +it, +q, Dr.D0{{}}, 0n}}}}:\n      lead_as(it, item, q, quick, h)\n"
        H+=f"    case Some{{Sp.Head{{False{{}}, +it, +q, Dr.D0{{}}, 1n++n}}}}:\n      Empty.absurd({gl('Some{Sp.Head{False{}, it, q, Dr.D0{}, 1n+n}}')}, M.clash(h))\n"
H+=f'''
# No outlet's smelters give more than its belt makes room for.
def few_ok(bs: +List<Nat>, +xs: +List<Sp.Spot>) -> Bool:
  match bs:
    case Nil{{}}:
      True{{}}
    case Con{{+b, +r}}:
      Nat.is_le(Ta.sum(xs, Ta.Own{{b}}), 40n) && few_ok(r, xs)

def few_is(bs: +List<Nat>, +xs: +List<Sp.Spot>, +h: M.Yes(few_ok(bs, xs))) -> Ni.Few(bs, xs):
  match bs:
    case Nil{{}}:
      Unit{{}}
    case Con{{+b, +r}}:
      (M.left(Nat.is_le(Ta.sum(xs, Ta.Own{{b}}), 40n), few_ok(r, xs), h), few_is(r, xs, M.right(Nat.is_le(Ta.sum(xs, Ta.Own{{b}}), 40n), few_ok(r, xs), h)))

# bs: the bare blocks, ns: their neighbours, ks: what each is for, k: the
# smelters. A feed gives to the entry at jc or js. top: the blocks that update,
# less one.
def checks({SA}) -> Bool:
  {bs_([b for _,b in CC])}

# ---- What the ticks need ----

law facts_new:
{fors(SA)}{fors(RA2)}  for +z: Pu.Sizes
  for +on: +List<Bool>
  for +orders: +List<B.Row>
  for +n1: Nat
  for +p1: Nat
  for +n2: Nat
  for +p2: Nat
  for +eb: {{Ds.bares(places, 0n, places, on) == bs : +List<B.Part>}}
  for +en: {{Ds.nears(places, places) == ns : +List<Pl.Ways>}}
  for +ge: Pu.Gears({RU0}, z)
  for +one: T.Le(1n, m)
  for +hw: T.Le(owed, Nat.mul(m, k))
  for +hd: Ds.Dressed(ts, {LP}, bs, ns)
  for +h: M.Yes(checks({SN}))
  Rd.Facts({PLN}, {LP}, {RN}, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2)

def long_enough(+ps: +List<B.Part>, +bs: +List<B.Part>, +top: Nat, +eb: {{D.bare_all(ps) == bs : +List<B.Part>}}, +h: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, bs)))) -> T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, ps))):
  %Ds.bare_long(ps) : T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, _))
  %Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, _)))
  h

def facts_new({SN}, {RN}, z, on, orders, n1, p1, n2, p2, eb0, en, ge, one, hw, hd, h):
  +eb = {{Ds.dressed_bare(ts, {LP}, bs, ns, hd) : {{D.bare_all({LP}) == bs : +List<B.Part>}}}}
  +mk = {{A.eq_of_is_eq(Ca.melts(ks), k, {cc["mk"]}) : {{Ca.melts(ks) == k : Nat}}}}
  (((ge, {{==}}), (((one, hw), (mk, ({cc["rc"]}, {cc["rs"]}))), Si.sites_new({LP}, bs, ns, ks, {PLN}, {LP}, {RN}, Nil{{}}, 0n, Sp.Free{{}}, 0n, eb, hd, {cc["fits"]}))),
    (lead_sound(List.get(&2, Sp.Spot, ks, jc), M.Coal{{}}, qc, {cc["kc"]}), (lead_sound(List.get(&2, Sp.Spot, ks, js), M.Sand{{}}, qs, {cc["ks_"]}), ({cc["lc"]}, ({cc["ls"]}, ({cc["oc"]}, ({cc["os"]},
      ({toparts("every_to","Pl.Feeds{jc, M.Coal{}}",G1)}{cc["vc"]}), ({toparts("every_to","Pl.Feeds{js, M.Sand{}}",G2)}{cc["vs2"]}), ({toparts("some_to","Pl.Opens{jc, False{}}",G1)}{cc["wc"]}), ({toparts("some_to","Pl.Opens{js, False{}}",G2)}{cc["ws"]}),
        (few_is(outs, ks, {cc["few"]}), (long_enough({LP}, bs, top, eb, {cc["big"]}), (mk, (one, (hw, (ge, ({cc["bc"]}, {cc["bs_"]}))))))))))))))))))

law keep_new:
{fors(SA)}{fors(RA2)}  for +z: Pu.Sizes
  for +on: +List<Bool>
  for +orders: +List<B.Row>
  for +used: +List<B.Row>
  for +n1: Nat
  for +p1: Nat
  for +n2: Nat
  for +p2: Nat
  for +c: R.Rate
  for +d: R.Rate
  for +w: +List<S9.Haul>
  for +eb: {{Ds.bares(places, 0n, places, on) == bs : +List<B.Part>}}
  for +en: {{Ds.nears(places, places) == ns : +List<Pl.Ways>}}
  for +ek: {{Pl.kinds_of(ks) == ks : +List<Sp.Spot>}}
  for +ge: Pu.Gears({RU0}, z)
  for +one: T.Le(1n, m)
  for +hw: T.Le(owed, Nat.mul(m, k))
  for +h: M.Yes(checks({SN}))
  for +s1: {SIDE(40,0,"n1","p1")}
  for +s2: {SIDE(20,1,"n2","p2")}
  An.Keep(ts, {AIM}, {MIND}, Ri.Ride{{w, {PLT}, {STT}}})

def keep_new({SN}, {RN}, z, on, orders, used, n1, p1, n2, p2, c, d, w, eb, en, ek, ge, one, hw, h, s1, s2):
  +hd = {{(%en : Ds.Dressed(ts, {LP}, bs, _)
    (%eb : Ds.Dressed(ts, {LP}, _, Ds.nears(places, places))
      Ds.parts_dressed(places, 0n, places, ts, on, orders, {cc["plain"]}))) : Ds.Dressed(ts, {LP}, bs, ns)}}
  +fi = {{(%Equal.sym(+List<Pl.Ways>, Ds.nears(places, places), ns, en) : M.Yes(Si.fits({PLN}, Ds.bares(places, 0n, places, on), _, ks, 0n))
    (%Equal.sym(+List<B.Part>, Ds.bares(places, 0n, places, on), bs, eb) : M.Yes(Si.fits({PLN}, _, ns, ks, 0n))
      {cc["fits"]})) : M.Yes(Si.fits({PLN}, Ds.bares(places, 0n, places, on), Ds.nears(places, places), ks, 0n))}}
  +bo = {{(%Equal.sym(+List<B.Part>, Ds.bares(places, 0n, places, on), bs, eb) : M.Yes(Sa.born(places, _, ks, order, 0n))
    {cc["born"]}) : M.Yes(Sa.born(places, Ds.bares(places, 0n, places, on), ks, order, 0n))}}
  (({{==}}, ({{==}}, ({{==}}, (facts_new({SN}, {RN}, z, on, orders, n1, p1, n2, p2, eb, en, ge, one, hw, hd, h), ({{==}},
    (Sa.morn_new({PLN}, {RN}, jc, qc, js, qs, 1n+top, places, on, orders, used, order, ek, {cc["plain"]}, fi, bo, {cc["ready"]}, lead_sound(List.get(&2, Sp.Spot, ks, jc), M.Coal{{}}, qc, {cc["kc"]}), lead_sound(List.get(&2, Sp.Spot, ks, js), M.Sand{{}}, qs, {cc["ks_"]})),
      ({{==}}, ({{==}}, (s1, s2))))))))), {cc["good"]})
'''
KX=EX4+[f"import ./{f}.bend as {n}" for f,n in [("AutoDress","Ds"),("AutoSites","Si"),("AutoStart","Sa"),("AutoTie","Ti"),("AutoNight","Ni"),("AutoCaps","Ca"),("AutoGauge","Ga"),("AutoAny","An"),("AutoRide","Rd"),("ThreeRide","Ri"),("AnySupply","S9"),("Rate","R"),("AutoTally","Ta"),("Timing","T")]]
if __name__=="__main__": open('/home/user/mindustry-wiki/model/AutoKeep.bend','w').write(imports(H,KX)+H)
