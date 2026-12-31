import sys; sys.path.insert(0,'/tmp/gen')
from dress import *
def bs_(c): return " && ".join(c) if len(c)==1 else c[0]+" && ("+bs_(c[1:])+")"
PL="+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +olds: +List<B.Cell>, +now: Nat, +cap: Sp.Caps"
HL="S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}"
PN="p, parts, ts, o, g, vq, vs, m, owed, olds, now, cap"
Dd="List.get(&2, Sp.Spot, Pl.p_kinds(p), out)"
MC=[f"Pl.is_run(b)",f"Pl.is_drain({Dd})","B.has_nat(Pl.p_outs(p), out)","Nat.is_le(1n, gg)",
    f"Pl.all_ways(ways_in(w), Pl.Drops{{out, gg, Pl.quick_at({Dd}), Pl.side_at({Dd})}}, Pl.p_bare(p), i)",f"Pl.some_way(ways_in(w), Pl.Opens{{out, Pl.side_at({Dd})}}, Pl.p_bare(p), i)"]
ENB=lambda it,ps="Pl.p_bare(p)",q="b":f"D.ends({ps}, Sp.front_of({q}), Sp.rot_of({q}), Pl.on_belt(i), {it})"
HC=["Pl.is_belt(b, quick)","Co.solid(item)","Pl.line_ok(Pl.p_k(p), item, quick)",f"Pl.every(Pl.Melts{{Pl.p_kinds(p), item}}, {ENB('item')})",f"Pl.reaches(Pl.p_kinds(p), 0n, {ENB('item')})"]
DC=["Pl.is_belt(b, quick)",f"Pl.is_con({ENB('M.Silicon{}')})",f"Pl.every(Pl.Sells{{}}, {ENB('M.Silicon{}')})"]
def pick(cs,h):   # proofs of each conjunct of c0 && (c1 && ...)
    r=[]
    for j,c in enumerate(cs):
        if j==len(cs)-1: r.append(h)
        else:
            rest=bs_(cs[j+1:]); r.append(f"M.left({c}, {rest}, {h})"); h=f"M.right({c}, {rest}, {h})"
    return r
def spt(k,f): return sp(k,f)
def clean(k,f):
    return sp(k,f)
SPX=[("Melt","fresh did out gg coal sand made steps rest"),("Head","fresh item quick due hh"),("Drain","fresh quick side due s"),("Idle","fresh"),("Rest","")]
def spp(k,f): return f"Sp.{k}{{"+", ".join("+"+x for x in f.split())+"}"
CH={"Melt":bs_(MC),"Head":bs_(HC),"Drain":bs_(DC),"Idle":"True{}","Rest":"True{}"}
mc=pick(MC,"h"); hc=pick(HC,"h"); dc=pick(DC,"h")
def ends_go(law,extra,it,pf,pred):
    # pred(E): the claim over the ends
    e1=f"D.ends(parts, {{f}}, {{r}}, Pl.on_belt(i), {it})"
    return f'''    %front_bare(q, b, hb) : {pred(e1.format(f="_",r="Sp.rot_of(q)"))}
    %rot_bare(q, b, hb) : {pred(e1.format(f="Sp.front_of(b)",r="_"))}
    {law}({extra}parts, Pl.p_bare(p), eb, Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), {it}, {pf})'''
def en_law(nm,args,law,extra,pred,hyp):
    it="item"
    return f'''def {nm}({args}+p: Pl.Plan, +parts: +List<B.Part>, +i: Nat, +q: B.Part, +b: B.Part, +item: M.Item, +hb: {{D.bare(q) == b : B.Part}}, +eb: {{D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}}, +h: {hyp}) -> {pred(ENB("item","parts","q"))}:
'''+ends_go(law,extra,"item","h",pred).replace("    %","  %").replace("    "+law,"  "+law)+"\n\n"
H=f'''# What is checked of the bare print holds of the run's blocks, for every
# neighbour order and both timings.

# What is checked of the block i: b is its bare part, w its neighbours, x what
# it is there for.
def fit_at(+p: Pl.Plan, +i: Nat, +b: B.Part, +w: Pl.Ways, x: Sp.Spot) -> Bool:
  match x:
{"".join(f"    case {spp(k,f)}:{chr(10)}      {CH[k]}{chr(10)}" for k,f in SPX)}
def fits(+p: Pl.Plan, bs: +List<B.Part>, ns: +List<Pl.Ways>, ks: +List<Sp.Spot>, +i: Nat) -> Bool:
  match bs ns ks:
    case Con{{+b, +br}} Con{{+w, +nr}} Con{{+k, +kr}}:
      fit_at(p, i, b, w, k) && fits(p, br, nr, kr, 1n+i)
    case Nil{{}} Nil{{}} Nil{{}}:
      True{{}}
    case _ _ _:
      False{{}}

def drain_sort(x: Maybe<&2, Sp.Spot>, +h: M.Yes(Pl.is_drain(x))) -> M.Yes(Sw.sort_of(x, Pl.quick_at(x), Pl.side_at(x))):
  match x:
    case None{{}}:
      Empty.absurd(M.Yes(False{{}}), M.clash(h))
'''
for k,f in SPX:
    if k=="Drain":
        for a in ("True{}","False{}"):
            for c in ("True{}","False{}"): H+=f"    case Some{{Sp.Drain{{+fresh, {a}, {c}, +due, +s}}}}:\n      {{==}}\n"
    else: H+=f"    case Some{{{spp(k,f)}}}:\n      Empty.absurd(M.Yes(False{{}}), M.clash(h))\n"
H+=f'''
def front_go(q: B.Part) -> {{Sp.front_of(D.bare(q)) == Sp.front_of(q) : Maybe<&2, Nat>}}:
  match q:
{cases(PT,lambda n,k:"{==}")}
def rot_go(q: B.Part) -> {{Sp.rot_of(D.bare(q)) == Sp.rot_of(q) : Game.Rot}}:
  match q:
{cases(PT,lambda n,k:"{==}")}
def front_bare(+q: B.Part, +b: B.Part, +e: {{D.bare(q) == b : B.Part}}) -> {{Sp.front_of(b) == Sp.front_of(q) : Maybe<&2, Nat>}}:
  %e : {{Sp.front_of(_) == Sp.front_of(q) : Maybe<&2, Nat>}}
  front_go(q)

def rot_bare(+q: B.Part, +b: B.Part, +e: {{D.bare(q) == b : B.Part}}) -> {{Sp.rot_of(b) == Sp.rot_of(q) : Game.Rot}}:
  %e : {{Sp.rot_of(_) == Sp.rot_of(q) : Game.Rot}}
  rot_go(q)

def near_dress(b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +h: M.Yes(Pl.is_run(b))) -> {{Sp.near_of(dress(b, t, zs)) == zs : +List<B.Way>}}:
  match b t:
'''
for n,k in PT:
    for q in ("Float","Nominal"):
        P=pc(n,k,"")
        H+=f"    case {pc(n,k)} M.{q}{{}}:\n      "+("{==}" if n=="Oven" else f"Empty.absurd({{Sp.near_of(dress({P}, M.{q}{{}}, zs)) == zs : +List<B.Way>}}, M.clash(h))")+"\n"
H+="\n"
H+=en_law("every_end","+u: Pl.Test, ","every_to","u, ",lambda E:f"M.Yes(Pl.every(u, {E}))",f"M.Yes(Pl.every(u, {ENB('item')}))")
H+=en_law("reach_end","","reaches_to","Pl.p_kinds(p), ",lambda E:f"M.Yes(Pl.reaches(Pl.p_kinds(p), 0n, {E}))",f"M.Yes(Pl.reaches(Pl.p_kinds(p), 0n, {ENB('item')}))")
H+=en_law("con_end","","con_to","",lambda E:f"M.Yes(Pl.is_con({E}))",f"M.Yes(Pl.is_con({ENB('item')}))")
DR=f"Pl.Drops{{out, gg, Pl.quick_at({Dd}), Pl.side_at({Dd})}}"; OP=f"Pl.Opens{{out, Pl.side_at({Dd})}}"
H+=f'''def site_new(x: Sp.Spot, {PL}, +i: Nat, +q: B.Part, +b: B.Part, +w: Pl.Ways, +cs: +List<Nat>, +hq: {{q == dress(b, ts, B.permute(cs, ways_in(w))) : B.Part}}, +hb: {{D.bare(q) == b : B.Part}}, +eb: {{D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}}, +h: M.Yes(fit_at(p, i, b, w, x))) -> Sc.Site({HL}, i, q, x):
  match x:
    case {spp(*SPX[0])}:
      %Equal.sym(B.Part, q, dress(b, ts, B.permute(cs, ways_in(w))), hq) : Sc.SiteMelt({HL}, i, Sp.near_of(_), out, gg)
      %Equal.sym(+List<B.Way>, Sp.near_of(dress(b, ts, B.permute(cs, ways_in(w)))), B.permute(cs, ways_in(w)), near_dress(b, ts, B.permute(cs, ways_in(w)), {mc[0]})) : Sc.SiteMelt({HL}, i, _, out, gg)
      (Pl.quick_at({Dd}), (Pl.side_at({Dd}), ((drain_sort({Dd}, {mc[1]}), ({mc[2]}, {mc[3]})),
        (all_perm(cs, ways_in(w), {DR}, parts, i, all_to(ways_in(w), {DR}, parts, Pl.p_bare(p), eb, i, {mc[4]})),
          some_perm(cs, ways_in(w), {OP}, parts, i, (%some_way_bare(ways_in(w), {OP}, parts, Pl.p_bare(p), eb, i) : M.Yes(_)
            {mc[5]}))))))
    case {spp(*SPX[1])}:
      (({hc[1]}, {hc[2]}), (every_end(Pl.Melts{{Pl.p_kinds(p), item}}, p, parts, i, q, b, item, hb, eb, {hc[3]}), reach_end(p, parts, i, q, b, item, hb, eb, {hc[4]})))
    case {spp(*SPX[2])}:
      (con_end(p, parts, i, q, b, M.Silicon{{}}, hb, eb, {dc[1]}), every_end(Pl.Sells{{}}, p, parts, i, q, b, M.Silicon{{}}, hb, eb, {dc[2]}))
    case {spp(*SPX[3])}:
      Unit{{}}
    case Sp.Rest{{}}:
      Unit{{}}

def site_worn(+x: Sp.Spot, {PL}, +i: Nat, +q: B.Part, +b: B.Part, +w: Pl.Ways, +hb: {{D.bare(q) == b : B.Part}}, +eb: {{D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}}, +h: M.Yes(fit_at(p, i, b, w, x)), hc: Ds.Worn(ts, q, b, w)) -> Sc.Site({HL}, i, q, x):
  (+cs, +hq) = hc
  site_new(x, {PN}, i, q, b, w, cs, hq, hb, eb, h)

def site_hyp(+x: Sp.Spot, {PL}, +i: Nat, +q: B.Part, +b: B.Part, +w: Pl.Ways, +eb: {{D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}}, +h: M.Yes(fit_at(p, i, b, w, x)), hx: M.Both(Ds.Worn(ts, q, b, w), {{D.bare(q) == b : B.Part}})) -> Sc.Site({HL}, i, q, x):
  (hc, hb) = hx
  site_worn(x, {PN}, i, q, b, w, hb, eb, h, hc)

law sites_new:
  for ps: +List<B.Part>
  for bs: +List<B.Part>
  for ns: +List<Pl.Ways>
  for ks: +List<Sp.Spot>
'''+"".join(f"  for {a}\n" for a in [x.strip() for x in __import__('re').split(r", (?=\+)",PL)])+f'''  for +i: Nat
  for +eb: {{D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>}}
  for hd: Dressed(ts, ps, bs, ns)
  for +h: M.Yes(fits(p, bs, ns, ks, i))
  Sc.Sites({HL}, ps, ks, i)

def sites_new(ps, bs, ns, ks, {PN}, i, eb, hd, h):
  match ps bs ns ks:
'''
import itertools
def four(full,nil,goal,hyps,heads=("q","b","w","k")):
    o=""
    for t in itertools.product([1,0],repeat=4):
        pat=" ".join(f"Con{{+{a}, +{a}r}}" if z else "Nil{}" for z,a in zip(t,heads))
        v=[f"{a} <> {a}r" if z else "Nil{}" for z,a in zip(t,heads)]
        o+=f"    case {pat}:\n"
        if all(t): o+=full
        elif not any(t): o+=f"      {nil}\n"
        else:
            o+=f"      Empty.absurd({goal(*v)}, {'hd' if len(set(t[:3]))>1 else 'M.clash(h)'})\n"
    return o
def ff(i="i"): return f"fit_at(p, {i}, b, w, k)", f"fits(p, br, wr, kr, 1n+{i})"
A1,A2=ff()
H+=four(f'''      (hx, hy) = hd
      (site_hyp(k, {PN}, i, q, b, w, eb, M.left({A1}, {A2}, h), hx), sites_new(qr, br, wr, kr, {PN}, 1n+i, eb, hy, M.right({A1}, {A2}, h)))
''',"Unit{}",lambda a,b,c,d:f"Sc.Sites({HL}, {a}, {d}, i)","")
EX5=EX4+["import ./AutoDress.bend as DR"]
import re
def lift(H):
    for f in "dress ways_in every_to some_to reaches_to con_to all_perm all_to some_perm some_way_bare Dressed".split(): H=re.sub(rf"(?<![\w.]){f}\(",f"Ds.{f}(",H)
    return H
if __name__=="__main__":
    H=lift(H); EX6=EX4+["import ./AutoDress.bend as Ds"]
    open('/home/user/mindustry-wiki/model/AutoSites.bend','w').write(imports(H,EX6)+H)
