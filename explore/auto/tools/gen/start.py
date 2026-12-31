import sys; sys.path.insert(0,'/tmp/gen')
from sites import *
KIND={"smelts":["Smelter"],"belted":["Conveyor","Titanium","Armored"],"dull":["Driver","Void"],"quiet":["Node","Sorter","Inverted","Overflow","Underflow"]}
def bfun(n): return f"def {n}(b: B.Block) -> Bool:\n  match b:\n"+"".join(f"    case B.{x}{{}}:\n      {'True{}' if x in KIND[n] else 'False{}'}\n" for x in BL)+"\n"
FR="B.fresh({b}, rot, ws, us)"
FA="+rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>"
RU="Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}"
RA="+ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat"
RN="ts, o, g, vq, vs, m, owed"
EB="B.Belt{M.Empty{}, M.one(), 0n}"; ZM="B.Smelt{0n, 0n, 0n, 0, 0n}"
def bycase(name,kind,goal,hyp="h",ok="{==}"):
    o=f"def {name}(b: B.Block, {FA}, +h: M.Yes({kind}(b))) -> {goal('b')}:\n  match b:\n"
    for x in BL:
        k=f"B.{x}{{}}"
        if x in KIND[kind]:
            if kind=="quiet" and x!="Node":
                o+=f"    case {k}:\n      flips_quiet(rot)\n"
            else: o+=f"    case {k}:\n      {ok}\n"
        else: o+=f"    case {k}:\n      Empty.absurd({goal(k)}, M.clash(h))\n"
    return o+"\n"
ROTS=["East","North","West","South"]
BT=lambda x:{"Melt":"smelts(bl)","Head":"belted(bl)","Drain":"belted(bl)","Idle":"((belted(bl) && Sp.is_track(b)) || (dull(bl) && Sp.is_end(b)))","Rest":"quiet(bl)"}[x]
NN=lambda x:"0n" if x=="Rest" else "1n"
def brn(x): return f"{BT(x)} && Nat.is_eq(L.count(order, i), {NN(x)})"
STIR={"Melt":"Sp.Melt{True{}, False{}, out, gg, 0n, 0n, 0n, 0n, 39n}","Head":"Sp.Head{True{}, item, quick, Dr.D0{}, 0n}","Drain":"Sp.Drain{True{}, quick, side, Dr.D0{}, 4n}","Idle":"Sp.Idle{True{}}","Rest":"Sp.Rest{}"}
def dress_(z): return "Ds.dress(b, ts, zs)"
QH="+hq: {q == Ds.dress(b, ts, zs) : B.Part}"
H=f'''# The machine when it starts: no item in it, every block that updates is in
# the order once. What is checked of a print puts every block at its place.

# ---- The blocks and what is in them ----

'''+"".join(bfun(n) for n in KIND)
H+=bycase("belt_new","belted",lambda b:f"{{{FR.format(b=b)} == {EB} : B.Cell}}")
H+=bycase("melt_new","smelts",lambda b:f"{{{FR.format(b=b)} == {ZM} : B.Cell}}")
H+=bycase("dull_new","dull",lambda b:f"{{{FR.format(b=b)} == B.Still{{}} : B.Cell}}")
QG=lambda c:f"M.Both(M.No(Sp.is_melt({c})), M.No(B.cell_asleep({c})))"
H+=f"def flips_quiet(rot: Game.Rot) -> {QG('B.flips_of(rot)')}:\n  match rot:\n"+"".join(f"    case Game.{r}{{}}:\n      ({{==}}, {{==}})\n" for r in ROTS)+"\n"
H+=bycase("quiet_new","quiet",lambda b:QG(FR.format(b=b)),ok="({==}, {==})")
H+=f'''# ---- The spots ----

def stir(x: Sp.Spot) -> Sp.Spot:
  match x:
{"".join(f"    case {spp(k,f).replace('+','')}:{chr(10)}      {STIR[k]}{chr(10)}" for k,f in SPX)}
def starts(ks: +List<Sp.Spot>) -> +List<Sp.Spot>:
  match ks:
    case Nil{{}}:
      Nil{{}}
    case Con{{x, r}}:
      stir(x) <> starts(r)

def stir_kind(x: Sp.Spot) -> {{Pl.kind(stir(x)) == Pl.kind(x) : Sp.Spot}}:
  match x:
{"".join(f"    case {spp(k,f)}:{chr(10)}      {{==}}{chr(10)}" for k,f in SPX)}
def starts_kinds(ks: +List<Sp.Spot>) -> {{Pl.kinds_of(starts(ks)) == Pl.kinds_of(ks) : +List<Sp.Spot>}}:
  match ks:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +r}}:
      %starts_kinds(r) : {{Pl.kind(stir(x)) <> Pl.kinds_of(starts(r)) == Pl.kind(x) <> _ : +List<Sp.Spot>}}
      %stir_kind(x) : {{Pl.kind(stir(x)) <> Pl.kinds_of(starts(r)) == _ <> Pl.kinds_of(starts(r)) : +List<Sp.Spot>}}
      {{==}}

def kind_twice(x: Sp.Spot) -> {{Pl.kind(Pl.kind(x)) == Pl.kind(x) : Sp.Spot}}:
  match x:
{"".join(f"    case {spp(k,f)}:{chr(10)}      {{==}}{chr(10)}" for k,f in SPX)}
def kinds_twice(ks: +List<Sp.Spot>) -> {{Pl.kinds_of(Pl.kinds_of(ks)) == Pl.kinds_of(ks) : +List<Sp.Spot>}}:
  match ks:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +r}}:
      %kinds_twice(r) : {{Pl.kind(Pl.kind(x)) <> Pl.kinds_of(Pl.kinds_of(r)) == Pl.kind(x) <> _ : +List<Sp.Spot>}}
      %kind_twice(x) : {{Pl.kind(Pl.kind(x)) <> Pl.kinds_of(Pl.kinds_of(r)) == _ <> Pl.kinds_of(Pl.kinds_of(r)) : +List<Sp.Spot>}}
      {{==}}

def starts_get(ks: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +h: {{List.get(&2, Sp.Spot, ks, j) == Some{{x}} : Maybe<&2, Sp.Spot>}}) -> {{List.get(&2, Sp.Spot, starts(ks), j) == Some{{stir(x)}} : Maybe<&2, Sp.Spot>}}:
  match ks j:
    case Nil{{}} +i:
      Empty.absurd({{List.get(&2, Sp.Spot, starts(Nil{{}}), i) == Some{{stir(x)}} : Maybe<&2, Sp.Spot>}}, Su.none_no(~Sp.Spot, x, h))
    case Con{{+y, +r}} 0n:
      %Su.some_is(~Sp.Spot, y, x, h) : {{Some{{stir(y)}} == Some{{stir(_)}} : Maybe<&2, Sp.Spot>}}
      {{==}}
    case Con{{+y, +r}} 1n++i:
      starts_get(r, i, x, h)

# ---- What is checked of the block i at the start ----

# bl: the block of the print, b its bare part.
def born_at(+bl: B.Block, +b: B.Part, x: Sp.Spot, +order: +List<Nat>, +i: Nat) -> Bool:
  match x:
{"".join(f"    case {spp(k,f)}:{chr(10)}      {brn(k)}{chr(10)}" for k,f in SPX)}
def born(tl: +List<B.Tile>, bs: +List<B.Part>, ks: +List<Sp.Spot>, +order: +List<Nat>, +i: Nat) -> Bool:
  match tl bs ks:
    case Con{{+q, +qr}} Con{{+b, +br}} Con{{+k, +kr}}:
      born_at(B.block_of(q), b, k, order, i) && born(qr, br, kr, order, 1n+i)
    case Nil{{}} Nil{{}} Nil{{}}:
      True{{}}
    case _ _ _:
      False{{}}

# ---- One block ----

def oven_new(b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +h: M.Yes(Pl.is_run(b))) -> {{Ds.dress(b, t, zs) == Sp.oven_part(t, Ds.dress(b, t, zs)) : B.Part}}:
  match b t:
'''
for n,k in PT:
    for q in ("Float","Nominal"):
        if n=="Oven":
            for tf in ("True{}","False{}"):
                P=f"B.Oven{{{tf}, y1, y2, y3}}"
                H+=f"    case B.Oven{{{tf}, +y1, +y2, +y3}} M.{q}{{}}:\n      "+("{==}" if tf[0]=="T" else f"Empty.absurd({{Ds.dress({P}, M.{q}{{}}, zs) == Sp.oven_part(M.{q}{{}}, Ds.dress({P}, M.{q}{{}}, zs)) : B.Part}}, M.clash(h))")+"\n"
        else:
            P=pc(n,k,"")
            H+=f"    case {pc(n,k)} M.{q}{{}}:\n      Empty.absurd({{Ds.dress({P}, M.{q}{{}}, zs) == Sp.oven_part(M.{q}{{}}, Ds.dress({P}, M.{q}{{}}, zs)) : B.Part}}, M.clash(h))\n"
H+=f'''
def aligned_no(a: Bool, +s: U32, +v: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +quick: Bool, +hs: M.Yes(U32.is_eq(s, Sp.speed(quick))), +h: M.Yes(Bool.not(a))) -> {{B.Track{{s, v, rot, fr, a}} == B.Track{{Sp.speed(quick), v, rot, fr, False{{}}}} : B.Part}}:
  match a:
    case True{{}}:
      Empty.absurd({{B.Track{{s, v, rot, fr, True{{}}}} == B.Track{{Sp.speed(quick), v, rot, fr, False{{}}}} : B.Part}}, M.clash(h))
    case False{{}}:
      Equal.cong(U32, B.Part, z => B.Track{{z, v, rot, fr, False{{}}}}, s, Sp.speed(quick), M.u32_sound(s, Sp.speed(quick), hs))

def belt_dress(b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +quick: Bool, +h: M.Yes(Pl.is_belt(b, quick))) -> {{Ds.dress(b, t, zs) == Sp.belt_part(quick, Ds.dress(b, t, zs)) : B.Part}}:
  match b:
'''
for n,k in PT:
    P=pc(n,k,"")
    H+=f"    case {pc(n,k)}:\n      "+("aligned_no(y4, y0, y1, y2, y3, quick, M.left(U32.is_eq(y0, Sp.speed(quick)), Bool.not(y4), h), M.right(U32.is_eq(y0, Sp.speed(quick)), Bool.not(y4), h))" if n=="Track" else f"Empty.absurd({{Ds.dress({P}, t, zs) == Sp.belt_part(quick, Ds.dress({P}, t, zs)) : B.Part}}, M.clash(h))")+"\n"
H+=f'''
def dress_track(b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +h: M.Yes(Sp.is_track(b))) -> M.Yes(Sp.is_track(Ds.dress(b, t, zs))):
  match b:
{cases(PT,lambda n,k:"{==}" if n=="Track" else f"Empty.absurd(M.Yes(Sp.is_track(Ds.dress({pc(n,k,'')}, t, zs))), M.clash(h))")}
def dress_end(b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +h: M.Yes(Sp.is_end(b))) -> M.Yes(Sp.is_end(Ds.dress(b, t, zs))):
  match b:
{cases(PT,lambda n,k:"{==}" if n in("Sink","Fixed") else f"Empty.absurd(M.Yes(Sp.is_end(Ds.dress({pc(n,k,'')}, t, zs))), M.clash(h))")}
def craft_new(t: M.Timing) -> Cr.Craft(t, 39n, 0):
  match t:
    case M.Float{{}}:
      ({{==}}, {{==}})
    case M.Nominal{{}}:
      ({{==}}, {{==}})

def split_or(a: Bool, b: Bool, h: M.Yes(a || b)) -> M.Yes(a) | M.Yes(b):
  match a:
    case True{{}}:
      Inl{{{{==}}}}
    case False{{}}:
      Inr{{h}}

def calm_new(+owed: Nat, +q: Nat, +z: Nat) -> Li.Calm(0n, owed, q, z, 0n, 0n):
  A.zero_le(Nat.add(Nat.mul(5n, q), 0n))

def due_once(+order: +List<Nat>, +i: Nat, +n: Nat, +h: M.Yes(Nat.is_eq(L.count(order, i), n))) -> {{L.count(order, i) == n : Nat}}:
  A.eq_of_is_eq(L.count(order, i), n, h)

def lazy_new(+bl: B.Block, +b: B.Part, {FA}, +t: M.Timing, +zs: +List<B.Way>, h: M.Yes(belted(bl) && Sp.is_track(b)) | M.Yes(dull(bl) && Sp.is_end(b))) -> Sp.Lazy(Ds.dress(b, t, zs), B.fresh(bl, rot, ws, us)):
  match h:
    case Inl{{+x}}:
      %Equal.sym(B.Cell, B.fresh(bl, rot, ws, us), {EB}, belt_new(bl, rot, ws, us, M.left(belted(bl), Sp.is_track(b), x))) : Sp.Lazy(Ds.dress(b, t, zs), _)
      Inl{{(dress_track(b, t, zs, M.right(belted(bl), Sp.is_track(b), x)), {{==}})}}
    case Inr{{+x}}:
      %Equal.sym(B.Cell, B.fresh(bl, rot, ws, us), B.Still{{}}, dull_new(bl, rot, ws, us, M.left(dull(bl), Sp.is_end(b), x))) : Sp.Lazy(Ds.dress(b, t, zs), _)
      Inr{{(dress_end(b, t, zs, M.right(dull(bl), Sp.is_end(b), x)), {{==}})}}

def lazy_calm(+p: B.Part, +c: B.Cell, h: Sp.Lazy(p, c)) -> M.Both(M.No(Sp.is_melt(c)), M.No(B.cell_asleep(c))):
  ?z
'''
FC=FR.format(b="bl")
def G(x,c): return f"M.Both(Sp.Fit({RU}, q, {STIR[x]}, {c}, {c}), Sp.Queue(i, {STIR[x]}, {c}, order, Nil{{}}))"
def Hs(x): return brn(x)
def lr(x): 
    a,b=BT(x),f"Nat.is_eq(L.count(order, i), {NN(x)})"
    return f"M.left({a}, {b}, hb)",f"due_once(order, i, {NN(x)}, M.right({a}, {b}, hb))"
H=H[:H.index("def lazy_calm(")]
RUNS=lambda it:"Dz.empty_runs("+RU+", "+it+", quick, q, M.Empty{}, M.one(), 0n, belt_q(q, b, ts, zs, quick, hq, {pf}), {==}, Unit{})"
def cellto(x,lem,val):
    return f"      %Equal.sym(B.Cell, {FC}, {val}, {lem}(bl, rot, ws, us, {lr(x)[0]})) : {G(x,'_')}\n"
wf="w"
H+=f'''def belt_q(+q: B.Part, +b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +quick: Bool, +hq: {{q == Ds.dress(b, t, zs) : B.Part}}, +h: M.Yes(Pl.is_belt(b, quick))) -> {{q == Sp.belt_part(quick, q) : B.Part}}:
  %Equal.sym(B.Part, q, Ds.dress(b, t, zs), hq) : {{_ == Sp.belt_part(quick, _) : B.Part}}
  belt_dress(b, t, zs, quick, h)

def oven_q(+q: B.Part, +b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +hq: {{q == Ds.dress(b, t, zs) : B.Part}}, +h: M.Yes(Pl.is_run(b))) -> {{q == Sp.oven_part(t, q) : B.Part}}:
  %Equal.sym(B.Part, q, Ds.dress(b, t, zs), hq) : {{_ == Sp.oven_part(t, _) : B.Part}}
  oven_new(b, t, zs, h)

def lazy_calm(+p: B.Part, +c: B.Cell, +hn: {{Sp.nap_of(c) == 0n : Nat}}, h: Sp.Lazy(p, c)) -> M.Both(M.No(Sp.is_melt(c)), M.No(B.cell_asleep(c))):
  match h:
    case Inl{{x}}:
      (a, e) = x
      %Equal.sym(B.Cell, c, B.Belt{{M.Empty{{}}, M.one(), Sp.nap_of(c)}}, e) : M.Both(M.No(Sp.is_melt(_)), M.No(B.cell_asleep(_)))
      %Equal.sym(Nat, Sp.nap_of(c), 0n, hn) : M.Both(M.No(Sp.is_melt(B.Belt{{M.Empty{{}}, M.one(), _}})), M.No(B.cell_asleep(B.Belt{{M.Empty{{}}, M.one(), _}})))
      ({{==}}, {{==}})
    case Inr{{x}}:
      (a, e) = x
      %Equal.sym(B.Cell, c, B.Still{{}}, e) : M.Both(M.No(Sp.is_melt(_)), M.No(B.cell_asleep(_)))
      ({{==}}, {{==}})

def flips_nap(rot: Game.Rot) -> {{Sp.nap_of(B.flips_of(rot)) == 0n : Nat}}:
  match rot:
{"".join(f"    case Game.{r}{{}}:{chr(10)}      {{==}}{chr(10)}" for r in ROTS)}
def fresh_nap(b: B.Block, {FA}) -> {{Sp.nap_of({FR.format(b="b")}) == 0n : Nat}}:
  match b:
{"".join(f"    case B.{x}{{}}:{chr(10)}      {'flips_nap(rot)' if x in KIND['quiet'][1:] else '{==}'}{chr(10)}" for x in BL)}
def count_none(+order: +List<Nat>, +i: Nat, +n: Nat, +e: {{L.count(order, i) == n : Nat}}) -> {{L.count(order, i) == n : Nat}}:
  e

def idle_new(+q: B.Part, +c: B.Cell, +i: Nat, +order: +List<Nat>, {RA}, +lz: Sp.Lazy(q, c), +e: {{L.count(order, i) == 1n : Nat}}, h: M.Both(M.No(Sp.is_melt(c)), M.No(B.cell_asleep(c)))) -> {G("Idle","c")}:
  (a, b) = h
  ((a, lz), (e, ({{==}}, b)))

def rest_new(+q: B.Part, +c: B.Cell, +i: Nat, +order: +List<Nat>, {RA}, +e: {{L.count(order, i) == 0n : Nat}}, h: M.Both(M.No(Sp.is_melt(c)), M.No(B.cell_asleep(c)))) -> {G("Rest","c")}:
  (+a, b) = h
  ((a, (a, b)), (e, ({{==}}, {{==}})))

# The block i, awake at the start, fits its spot and is due once.
def one_new(x: Sp.Spot, +p: Pl.Plan, {RA}, +i: Nat, +bl: B.Block, {FA}, +q: B.Part, +b: B.Part, +w: Pl.Ways, +zs: +List<B.Way>, +order: +List<Nat>, {QH}, +hf: M.Yes(Fit.fit_at(p, i, b, w, x)), +hb: M.Yes(born_at(bl, b, x, order, i))) -> {G("Idle",FC).replace("Sp.Idle{True{}}","stir(x)")}:
  match x:
'''.replace("def count_none(+order: +List<Nat>, +i: Nat, +n: Nat, +e: {L.count(order, i) == n : Nat}) -> {L.count(order, i) == n : Nat}:\n  e\n\n","")
def pf(cs): 
    a,b=cs[0],bs_(cs[1:]).replace("(ways_in","(Ds.ways_in"); return f"M.left({a}, {b}, hf)"
def fitc(cs): return [c.replace("Ds.ways_in","Ds.ways_in") for c in cs]
for k,f in SPX:
    H+=f"    case {spp(k,f)}:\n"
    if k=="Melt":
        H+=cellto(k,"melt_new",ZM)
        H+=f"      ((oven_q(q, b, ts, zs, hq, {pf(MC)}), ({{==}}, (({{==}}, {{==}}), (craft_new(ts), ({{==}}, (({{==}}, {{==}}), {{==}})))))), ({lr(k)[1]}, ({{==}}, {{==}})))\n"
    elif k=="Head":
        H+=cellto(k,"belt_new",EB)
        H+=f"      ((({{==}}, Unit{{}}), ({RUNS('item').replace('{pf}',pf(HC))}, calm_new(owed, Nat.mul(m, Sp.worth(item)), Sp.room(quick, False{{}})))), ({lr(k)[1]}, ({{==}}, {{==}})))\n"
    elif k=="Drain":
        H+=cellto(k,"belt_new",EB)
        H+=f"      (({{==}}, ({RUNS('M.Silicon{}').replace('{pf}',pf(DC))}, (A.le_add_l(Nat.add(Sp.room(quick, side), 4n), 1n), {{==}}))), ({lr(k)[1]}, ({{==}}, {{==}})))\n"
    elif k=="Idle":
        A1,A2="(belted(bl) && Sp.is_track(b))","(dull(bl) && Sp.is_end(b))"
        H+=f'''      +lz = {{(%Equal.sym(B.Part, q, Ds.dress(b, ts, zs), hq) : Sp.Lazy(_, {FC})
        lazy_new(bl, b, rot, ws, us, ts, zs, split_or({A1}, {A2}, {lr(k)[0]}))) : Sp.Lazy(q, {FC})}}
      idle_new(q, {FC}, i, order, {RN}, lz, {lr(k)[1]}, lazy_calm(q, {FC}, fresh_nap(bl, rot, ws, us), lz))
'''
    else:
        H+=f"      rest_new(q, {FC}, i, order, {RN}, {lr(k)[1]}, quiet_new(bl, rot, ws, us, {lr(k)[0]}))\n"

CE=lambda tl:f"B.cells({tl}, i, places, orders, used)"
FCQ="B.fresh(B.block_of(a), B.rot_of(a), B.permute(B.row_at(orders, i), B.near(places, 0n, a)), B.row_at(used, i))"
H+=f"""
def one_worn(+x: Sp.Spot, +p: Pl.Plan, {RA}, +i: Nat, +bl: B.Block, {FA}, +q: B.Part, +b: B.Part, +w: Pl.Ways, +order: +List<Nat>, +hf: M.Yes(Fit.fit_at(p, i, b, w, x)), +hb: M.Yes(born_at(bl, b, x, order, i)), hq: Ds.Worn(ts, q, b, w)) -> {G("Idle",FC).replace("Sp.Idle{True{}}","stir(x)")}:
  (+cs, +e) = hq
  one_new(x, p, {RN}, i, bl, rot, ws, us, q, b, w, B.permute(cs, Ds.ways_in(w)), order, e, hf, hb)

def one_hyp(+x: Sp.Spot, +p: Pl.Plan, {RA}, +i: Nat, +bl: B.Block, {FA}, +q: B.Part, +b: B.Part, +w: Pl.Ways, +order: +List<Nat>, +hf: M.Yes(Fit.fit_at(p, i, b, w, x)), +hb: M.Yes(born_at(bl, b, x, order, i)), hx: M.Both(Ds.Worn(ts, q, b, w), {{D.bare(q) == b : B.Part}})) -> {G("Idle",FC).replace("Sp.Idle{True{}}","stir(x)")}:
  (hq, e) = hx
  one_worn(x, p, {RN}, i, bl, rot, ws, us, q, b, w, order, hf, hb, hq)

law good_new:
  for tl: +List<B.Tile>
  for ps: +List<B.Part>
  for bs: +List<B.Part>
  for ns: +List<Pl.Ways>
  for ks: +List<Sp.Spot>
  for +p: Pl.Plan
"""+"".join(f"  for {z.strip()}\n" for z in RA.split(", "))+f"""  for +i: Nat
  for +places: +List<B.Tile>
  for +orders: +List<B.Row>
  for +used: +List<B.Row>
  for +order: +List<Nat>
  for hd: Ds.Dressed(ts, ps, bs, ns)
  for +hf: M.Yes(Fit.fits(p, bs, ns, ks, i))
  for +hb: M.Yes(born(tl, bs, ks, order, i))
  Sp.Good(ps, starts(ks), {CE("tl")}, {CE("tl")}, {RU}, order, Nil{{}}, i)

def good_new(tl, ps, bs, ns, ks, p, {RN}, i, places, orders, used, order, hd, hf, hb):
  match tl ps bs ns ks:
"""
hds=("a","q","b","w","k")
for t in itertools.product([1,0],repeat=5):
    pat=" ".join(f"Con{{+{a}, +{a}r}}" if z else "Nil{}" for z,a in zip(t,hds))
    v=[f"{a} <> {a}r" if z else "Nil{}" for z,a in zip(t,hds)]
    H+=f"    case {pat}:\n"
    if all(t):
        F1,F2="Fit.fit_at(p, i, b, w, k)","Fit.fits(p, br, wr, kr, 1n+i)"
        B1,B2="born_at(B.block_of(a), b, k, order, i)","born(ar, br, kr, order, 1n+i)"
        H+=f"""      (hx, hy) = hd
      (one_hyp(k, p, {RN}, i, B.block_of(a), B.rot_of(a), B.permute(B.row_at(orders, i), B.near(places, 0n, a)), B.row_at(used, i), q, b, w, order, M.left({F1}, {F2}, hf), M.left({B1}, {B2}, hb), hx),
        good_new(ar, qr, br, wr, kr, p, {RN}, 1n+i, places, orders, used, order, hy, M.right({F1}, {F2}, hf), M.right({B1}, {B2}, hb)))
"""
    elif not any(t): H+="      Unit{}\n"
    else:
        goal=f"Sp.Good({v[1]}, starts({v[4]}), {CE(v[0])}, {CE(v[0])}, {RU}, order, Nil{{}}, i)"
        why="hd" if len(set(t[1:4]))>1 else ("M.clash(hf)" if t[2]!=t[4] else "M.clash(hb)")
        H+=f"      Empty.absurd({goal}, {why})\n"
PT_="B.part_of({b}, r2, it, tl, t, places, i, on, w2)"
H+=f"""
# ---- Gates and what is in them, sleepers, and who is due ----

def flips_sound(rot: Game.Rot, +v: B.Valve, +it: Maybe<&2, M.Item>, +f: B.Four) -> Mo.Sound(Some{{B.Gate{{v, it, f}}}}, Some{{B.flips_of(rot)}}):
  match rot:
"""+"".join(f"    case Game.{r}{{}}:\n      Unit{{}}\n" for r in ROTS)+f"""
def oven_sound(t: M.Timing, +on: Bool, +ws: +List<B.Way>, +c: B.Cell) -> Mo.Sound(Some{{B.oven(t, on, ws)}}, Some{{c}}):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      Unit{{}}

def one_sound(b: B.Block, {FA}, +r2: Game.Rot, +it: Maybe<&2, M.Item>, +tl: B.Tile, +t: M.Timing, +places: +List<B.Tile>, +i: Nat, +on: Bool, +w2: +List<B.Way>, +kn: M.Yes(Ds.known(b))) -> Mo.Sound(Some{{{PT_.replace("{b}","b")}}}, Some{{{FR.replace("{b}","b")}}}):
  match b:
"""
for x in BL:
    H+=f"    case B.{x}{{}}:\n      "
    if x not in KN: H+=f"Empty.absurd(Mo.Sound(Some{{{PT_.replace('{b}','B.'+x+'{}')}}}, Some{{{FR.replace('{b}','B.'+x+'{}')}}}), M.clash(kn))\n"
    elif x in KIND["quiet"][1:]: H+="flips_sound(rot, "+{"Sorter":"B.Sort{}","Inverted":"B.Invert{}","Overflow":"B.Over{}","Underflow":"B.Under{}"}[x]+", it, B.four(w2))\n"
    elif x=="Smelter": H+="oven_sound(t, on, w2, B.Smelt{0n, 0n, 0n, 0, 0n})\n"
    else: H+="Unit{}\n"
K1="Ds.known(B.block_of(a)) && Ds.single(B.block_of(a), B.near(places, 0n, a))"
H+=f"""
law valves_new:
  for tl: +List<B.Tile>
  for +i: Nat
  for +places: +List<B.Tile>
  for +t: M.Timing
  for +on: +List<Bool>
  for +orders: +List<B.Row>
  for +used: +List<B.Row>
  for +ok: M.Yes(Ds.plain_all(tl, places))
  Mo.Valves(B.parts(tl, i, places, t, on, orders), {CE("tl")})

def valves_new(tl, i, places, t, on, orders, used, ok):
  match tl:
    case Nil{{}}:
      Unit{{}}
    case Con{{+a, +r}}:
      (one_sound(B.block_of(a), B.rot_of(a), B.permute(B.row_at(orders, i), B.near(places, 0n, a)), B.row_at(used, i), B.rot_of(a), B.set_of(a), a, t, places, i, B.bool_at(on, i), B.permute(B.row_at(orders, i), B.near(places, 0n, a)),
          M.left(Ds.known(B.block_of(a)), Ds.single(B.block_of(a), B.near(places, 0n, a)), M.left({K1}, Ds.plain_all(r, places), ok))),
        valves_new(r, 1n+i, places, t, on, orders, used, M.right({K1}, Ds.plain_all(r, places), ok)))

def flips_wake(rot: Game.Rot) -> {{S.nap(B.flips_of(rot)) == 0n : Nat}}:
  match rot:
"""+"".join(f"    case Game.{r}{{}}:\n      {{==}}\n" for r in ROTS)+f"""
def one_wake(b: B.Block, {FA}) -> {{S.nap({FR.replace("{b}","b")}) == 0n : Nat}}:
  match b:
"""+"".join(f"    case B.{x}{{}}:\n      {'flips_wake(rot)' if x in KIND['quiet'][1:] else '{==}'}\n" for x in BL)+f"""
# Nobody sleeps.
def naps_new(tl: +List<B.Tile>, +i: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> {{S.naps({CE("tl")}) == 0n : Nat}}:
  match tl:
    case Nil{{}}:
      {{==}}
    case Con{{+a, +r}}:
      %Equal.sym(Nat, S.nap({FCQ}), 0n, one_wake(B.block_of(a), B.rot_of(a), B.permute(B.row_at(orders, i), B.near(places, 0n, a)), B.row_at(used, i))) : {{Nat.add(_, S.naps(B.cells(r, 1n+i, places, orders, used))) == 0n : Nat}}
      naps_new(r, 1n+i, places, orders, used)

# Everybody that is due has a spot with updates.
def dues(order: +List<Nat>, +ks: +List<Sp.Spot>) -> Bool:
  match order:
    case Nil{{}}:
      True{{}}
    case Con{{+x, +r}}:
      S.known(ks, x) && dues(r, ks)

def all_new(order: +List<Nat>, +ks: +List<Sp.Spot>, +h: M.Yes(dues(order, ks))) -> S.All(order, ks):
  match order:
    case Nil{{}}:
      Unit{{}}
    case Con{{+x, +r}}:
      (M.left(S.known(ks, x), dues(r, ks), h), all_new(r, ks, M.right(S.known(ks, x), dues(r, ks), h)))

# ---- The outlets and the heads ----

# Before the first tick an outlet is open, or nobody waits for it.
def outs_new(bs: +List<Nat>, +xs: +List<Sp.Spot>) -> Bool:
  match bs:
    case Nil{{}}:
      True{{}}
    case Con{{+b, +r}}:
      (Nat.is_le(Nat.add(Nat.add(Ta.sum(xs, Ta.Pot{{b}}), Ta.sum(xs, Ta.Adds{{b}})), Nat.mul(40n, Ta.open_in(xs, b))), 1760n) && Nat.is_eq(Ta.sum(xs, Ta.Waits{{b}}), 0n)) && outs_new(r, xs)

def outlets_new(bs: +List<Nat>, +xs: +List<Sp.Spot>, +h: M.Yes(outs_new(bs, xs))) -> Ta.Outlets(bs, xs, 0n, 0n):
  match bs:
    case Nil{{}}:
      Unit{{}}
    case Con{{+b, +r}}:
      +u = {{Nat.is_le(Nat.add(Nat.add(Ta.sum(xs, Ta.Pot{{b}}), Ta.sum(xs, Ta.Adds{{b}})), Nat.mul(40n, Ta.open_in(xs, b))), 1760n) : Bool}}
      +v = {{Nat.is_eq(Ta.sum(xs, Ta.Waits{{b}}), 0n) : Bool}}
      +k = {{M.left(u && v, outs_new(r, xs), h) : M.Yes(u && v)}}
      ((A.le_trans(Nat.add(Nat.add(Ta.sum(xs, Ta.Pot{{b}}), Ta.sum(xs, Ta.Adds{{b}})), Nat.mul(40n, Ta.open_in(xs, b))), 1760n, Nat.add(1760n, Ta.when(Nat.is_eq(0n, b), 0n)), M.left(u, v, k), A.le_add_r(1760n, Ta.when(Nat.is_eq(0n, b), 0n))),
          Inr{{A.eq_of_is_eq(Ta.sum(xs, Ta.Waits{{b}}), 0n, M.right(u, v, k))}}), outlets_new(r, xs, M.right(u && v, outs_new(r, xs), h)))

def front_new(+ks: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +owed: Nat, +q: Nat, +h: {{List.get(&2, Sp.Spot, ks, j) == Some{{Sp.Head{{False{{}}, item, quick, Dr.D0{{}}, 0n}}}} : Maybe<&2, Sp.Spot>}}) -> Mr.Front(starts(ks), j, item, quick, owed, q, 0n):
  (True{{}}, (Dr.D0{{}}, (starts_get(ks, j, Sp.Head{{False{{}}, item, quick, Dr.D0{{}}, 0n}}, h), calm_new(owed, q, Sp.room(quick, False{{}})))))

# ---- The first morning ----

# top: a bound on the blocks that are due.
def ready(+p: Pl.Plan, +order: +List<Nat>, +top: Nat) -> Bool:
  dues(order, Pl.p_kinds(p)) && (outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p))) && (Nat.is_le(M.len(order), top) &&
    (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{{}}), Pl.p_k(p)) && Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{{}}), 0n))))

def size_new(+n: Nat, +top: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +z: {{S.naps(cells) == 0n : Nat}}, +h: T.Le(M.len(order), top)) -> S.Size(Nat.mul(3n, top), top, cells, order, Nil{{}}):
  %Equal.sym(Nat, S.naps(cells), 0n, z) : M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(order)), Nat.mul(2n, _)), Nat.mul(3n, top)), T.Le(Nat.add(Nat.add(M.len(order), 0n), _), top))
  (T.lin(T.Claim{{T.Plus{{T.Times{{3n, T.V{{0n}}}}, T.K{{0n}}}}, T.Times{{3n, T.V{{1n}}}}}}, [T.Claim{{T.Times{{3n, T.V{{0n}}}}, T.Times{{3n, T.V{{1n}}}}}}], [M.len(order), top], (A.mul_le_mul_l(3n, M.len(order), top, h), Unit{{}}), {{==}}),
    T.lin(T.Claim{{T.Plus{{T.Plus{{T.V{{0n}}, T.K{{0n}}}}, T.K{{0n}}}}, T.V{{1n}}}}, [T.Claim{{T.V{{0n}}, T.V{{1n}}}}], [M.len(order), top], (h, Unit{{}}), {{==}}))
"""
LP="B.parts(places, 0n, places, ts, on, orders)"; LC="B.cells(places, 0n, places, orders, used)"
RC=["dues(order, Pl.p_kinds(p))","outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p)))","Nat.is_le(M.len(order), top)","Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p))","Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n)"]
rc=pick(RC,"hr")
HEAD=lambda j,it,q:f"{{List.get(&2, Sp.Spot, Pl.p_kinds(p), {j}) == Some{{Sp.Head{{False{{}}, {it}, {q}, Dr.D0{{}}, 0n}}}} : Maybe<&2, Sp.Spot>}}"
H+=f"""
law morn_new:
  for +p: Pl.Plan
"""+"".join(f"  for {z.strip()}\n" for z in RA.split(", "))+f"""  for +jc: Nat
  for +qc: Bool
  for +js: Nat
  for +qs: Bool
  for +top: Nat
  for +places: +List<B.Tile>
  for +on: +List<Bool>
  for +orders: +List<B.Row>
  for +used: +List<B.Row>
  for +order: +List<Nat>
  for +ek: {{Pl.kinds_of(Pl.p_kinds(p)) == Pl.p_kinds(p) : +List<Sp.Spot>}}
  for +hp: M.Yes(Ds.plain_all(places, places))
  for +hf: M.Yes(Fit.fits(p, Ds.bares(places, 0n, places, on), Ds.nears(places, places), Pl.p_kinds(p), 0n))
  for +hb: M.Yes(born(places, Ds.bares(places, 0n, places, on), Pl.p_kinds(p), order, 0n))
  for +hr: M.Yes(ready(p, order, top))
  for +kc: {HEAD("jc","M.Coal{}","qc")}
  for +ks: {HEAD("js","M.Sand{}","qs")}
  Mr.Morn(p, {LP}, {RN}, jc, qc, js, qs, top, 1n, {LC}, order, starts(Pl.p_kinds(p)), 0n, 0n)

def morn_new(p, {RN}, jc, qc, js, qs, top, places, on, orders, used, order, ek, hp, hf, hb, hr, kc, ks):
  (((good_new(places, {LP}, Ds.bares(places, 0n, places, on), Ds.nears(places, places), Pl.p_kinds(p), p, {RN}, 0n, places, orders, used, order, Ds.parts_dressed(places, 0n, places, ts, on, orders, hp), hf, hb),
      (Equal.trans(+List<Sp.Spot>, Pl.kinds_of(starts(Pl.p_kinds(p))), Pl.kinds_of(Pl.p_kinds(p)), Pl.p_kinds(p), starts_kinds(Pl.p_kinds(p)), ek), (valves_new(places, 0n, places, ts, on, orders, used, hp), (all_new(order, Pl.p_kinds(p), {rc[0]}), Unit{{}})))), ({{==}}, {{==}})),
    (outlets_new(Pl.p_outs(p), starts(Pl.p_kinds(p)), {rc[1]}), (size_new(0n, top, {LC}, order, naps_new(places, 0n, places, orders, used), {rc[2]}),
      ((A.eq_of_is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{{}}), Pl.p_k(p), {rc[3]}), A.eq_of_is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{{}}), 0n, {rc[4]})),
        (front_new(Pl.p_kinds(p), jc, M.Coal{{}}, qc, owed, Nat.mul(m, 40n), kc), front_new(Pl.p_kinds(p), js, M.Sand{{}}, qs, owed, Nat.mul(m, 20n), ks))))))
"""
H=H.replace("Fit.fit","Si.fit")
FX=[x for x in EX4]+[f"import ./{f}.bend as {n}" for f,n in [("AutoDress","Ds"),("AutoDoze","Dz"),("AutoSites","Si"),("AutoLine","Li"),("Craft","Cr"),("Law","L"),("AutoSums","Su"),("AutoMorn","Mr"),("AutoTally","Ta"),("Timing","T")]]
if __name__=="__main__":
    open('/home/user/mindustry-wiki/model/AutoStart.bend','w').write(imports(H,FX)+H)
