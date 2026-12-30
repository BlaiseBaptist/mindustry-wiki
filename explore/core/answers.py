# Writes model/RuleCertain3.bend, RuleCertain4.bend and RuleCertain5.bend. Run it from the top of the
# repo: python3 explore/core/answers.py. The prints are read from ThreeGood, FourPrint and FiveBelt.
import re
W=['zero','one','two','three','four','five']
def layout(src,fn):
    t=open(f'model/{src}.bend').read(); i=t.index(f"def {fn}()"); j=t.index("\n\n",i); t=t[i:j]
    cost=re.search(r"Tb.Print\{(\d+)n, (\d+)n, ",t); body=t[cost.end():].rstrip()[:-1]
    n=[0]
    def rr(m): n[0]+=1; return ["w","R.scale(2n, w)"][n[0]-1]
    body=re.sub(r"R\.Rate\{0n, 0n\}",rr,body); assert n[0]==2
    # coal first
    assert body.index("M.Coal{}, w")<body.index("M.Sand{}, R.scale")
    return cost.group(2),"\n".join(l for l in body.split("\n"))
def rows(k):
    w=W[k]; lo=(k-1)*30; hi=k*30; o=[f"# ---- The table's row for {lo+1} to {hi} units ----\n"]
    for u in range(lo+1,hi+1): o.append(f"def best_{u}() -> C.Best({k}n, {u}n):\n  {{==}}\n")
    for m in range(k): o.append(f"def {W[m]}_{w}(e: {{{m}n == {k}n : Nat}}) -> {{False{{}} == True{{}} : Bool}}:\n  Equal.cong(Nat, Bool, x => Nat.is_eq(x, {m}n), {k}n, {m}n, Equal.sym(Nat, {m}n, {k}n, e))\n")
    o.append(f"def row_{w}(u: Nat, +e: {{F.ceil(u, 29n) == {k}n : Nat}}, le: X.Yes(Nat.is_le(u, {hi}n))) -> C.Best({k}n, u):\n  match u:")
    for u in range(hi+1):
        o.append(f"    case {u}n:\n      "+(f"best_{u}()" if u>lo else f"Empty.absurd(C.Best({k}n, {u}n), A.false_true({W[(u+29)//30]}_{w}(e)))"))
    o.append(f"    case {hi+1}n+r:\n      Empty.absurd(C.Best({k}n, {hi+1}n+r), A.false_true(le))\n")
    return "\n".join(o)
def gen(k,area,name,shape,pr,alias,runimp,runproof,good,ports,opens,rooms,words,pic,hi,lo,lead):
    w=W[k]; u=k*30
    ol="".join(f"  for {n}: {t}\n" for n,t in opens); on="".join(n+", " for n,_ in opens)
    cost,body=layout(pr[0],pr[1])
    runs = runproof is not None
    cl="" if runs else f"  for claim: Up.AnyUp({alias}.{pr[1]}(), X.rate({u}n))\n"; cn="" if runs else "claim, "
    lowr=f"R.Rate{{{lo[0]}n, {lo[1]}n}}"; hir=f"R.Rate{{{hi[0]}n, {hi[1]}n}}"
    red=f"R.Rate{{{3*(k-1)}n, 1n}}"
    more = "more" if lowr==red else f"S.more_than(v, {lowr}, {red}, {{==}}, more)"
    top=f"R.Rate{{{3*k}n, 1n}}"
    le = "le" if hir==top else f"R.trans(v, {hir}, {top}, le, {{==}})"
    imps=["Arith.bend as A","AnyUp.bend as Up","Blocks.bend as B","Certain.bend as C","Final.bend as F","Flow.bend as Flow","Game.bend as Game","KeepUp.bend as K","Machine.bend as M","Ports.bend as P","Rate.bend as R","Rooms3.bend as Rooms","RuleNamed.bend as N","RuleStep.bend as S","RuleTop.bend as Top","Supply.bend as Supply","Table.bend as X","Tight.bend as Tight",f"{pr[0]}.bend as {alias}"]
    if runs: imps.append(runimp)
    if not any('Flow.' in t for _,t in opens): imps.remove("Flow.bend as Flow")
    return "import Base\n"+"".join(f"import ./{i}\n" for i in sorted(imps))+f'''
{lead}
{rows(k)}
# ---- Nothing beats {area} tiles in one copy ----

law floor_{w}:
{ol}  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {{F.needed(F.ask(a, p, c, s)) == {k}n : Nat}}
  F.Floor(Top.official, F.ask(a, p, c, s), F.Plan{{{area}n, 1n}})

def floor_{w}({on}a, p, c, s, need):
  +q = {{F.ask(a, p, c, s) : R.Request}}
  +u = {{F.units(q) : Nat}}
  +e = {{C.units_are(a, p, c, s, {k}n, need) : {{F.ceil(F.units(F.ask(a, p, c, s)), 29n) == {k}n : Nat}}}}
  S.floor_step(q, {{==}}, {k}n, row_{w}(u, e, C.upto({k}n, u, e)), N.one_enough(u, {u-1}n, F.units_pos(q, {{==}}), C.upto({k}n, u, e)),
    Top.rooms_over(q, {rooms}))

# ---- Any print of {area} tiles ----

law named_{w}:
  for +t: X.Print
  for +tiles: {{X.area_in(t) == {area}n : Nat}}
  for good: X.Good({k}n, t)
  for two: K.TwoPorts(t)
  for claim: Up.AnyUp(t, X.rate({u}n))
{ol}  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {{F.needed(F.ask(a, p, c, s)) == {k}n : Nat}}
  N.Best(F.ask(a, p, c, s), X.design_of(t, F.ask(a, p, c, s), 1n), {area}n, 1n)

def named_{w}(t, tiles, good, two, claim, {on}a, p, c, s, fit, need):
  +q = {{F.ask(a, p, c, s) : R.Request}}
  +u = {{F.units(q) : Nat}}
  +e = {{C.units_are(a, p, c, s, {k}n, need) : {{F.ceil(F.units(F.ask(a, p, c, s)), 29n) == {k}n : Nat}}}}
  S.step({k}n, t, {area}n, tiles, good, two, claim, q, {{==}}, fit, {{==}}, N.one_enough(u, {u-1}n, F.units_pos(q, {{==}}), C.upto({k}n, u, e)),
    floor_{w}({on}a, p, c, s, need))

# ---- In plain numbers ----

# A request wants w silicon a second, {words}, and has c coal and s sand a
# second, which are enough. The print is connected for w coal and 2 w sand.
law best_{w}:
  for +t: X.Print
  for +tiles: {{X.area_in(t) == {area}n : Nat}}
  for good: X.Good({k}n, t)
  for two: K.TwoPorts(t)
  for claim: Up.AnyUp(t, X.rate({u}n))
{ol}  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, {lowr})
  for +le: R.Le(w, {hir})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{{w, c, s}}, X.made(t, w, R.scale(2n, w)), {area}n, 1n)

def best_{w}(t, tiles, good, two, claim, {on}w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{{0n, p}}:
      Empty.absurd(N.Best(R.Request{{R.Rate{{0n, p}}, c, s}}, X.made(t, R.Rate{{0n, p}}, R.scale(2n, R.Rate{{0n, p}})), {area}n, 1n), A.true_false(more))
    case R.Rate{{1n++a, +p}}:
      +v = {{R.Rate{{1n+a, p}} : R.Rate}}
      N.best_as(X.made(t, v, R.scale(2n, v)), X.design_of(t, F.ask(a, p, c, s), 1n), F.ask(a, p, c, s), {area}n, 1n, N.one_copy(t, v, c, s),
        named_{w}(t, tiles, good, two, claim, {on}a, p, c, s, (coal, sand), N.smelters(a, p, c, s, {k-1}n, {more}, {le})))

# ---- The {shape} of cost {cost} ----

{pic}
def {name}(+w: R.Rate) -> B.Design:
  {body}

def design_{w}(+w: R.Rate) -> {{{name}(w) == X.made({alias}.{pr[1]}(), w, R.scale(2n, w)) : B.Design}}:
  {{==}}

law best_{shape}:
{cl}{ol}  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, {lowr})
  for +le: R.Le(w, {hir})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{{w, c, s}}, {name}(w), {area}n, 1n)

def best_{shape}({cn}{on}w, c, s, more, le, coal, sand):
  N.best_as({name}(w), X.made({alias}.{pr[1]}(), w, R.scale(2n, w)), R.Request{{w, c, s}}, {area}n, 1n, design_{w}(w),
    best_{w}({alias}.{pr[1]}(), {{==}}, {alias}.{good}(), {alias}.{ports}(), {runproof or 'claim'}, {on}w, c, s, more, le, coal, sand))
'''
T=("tight","Tight.NoTight()")
def lead(words,area,k,shape,cost,proved,last,row):
    w=W[k]
    return f'''# {words} silicon a second: one copy of a print of {area} tiles.
#
# best_{w} is about any print p of {area} tiles for {w} smelters; best_{shape} about
# the {shape} of cost {cost}, written out. Of the table's row {k} only the area is used,
# which the size limit is measured against.
#
# What is still open stands in the arguments:
#   claim   {proved}
#   tight   Tight.NoTight, a fact about small rivals that need all their smelters.
''' + (f'''#   last    Flow.Last, that none of ten drawings of four smelters in a strip of
#           two rows works. With both, 24 tiles are the least (Tight.from_four).
''' if last else f'''#           With it, {area} tiles are the least (Tight.from_{w}).
''')
pic3="""#   N O . . I .     O conveyor and I inverted sorter let silicon out above,
#   A A B B C C     two underflow gates (1, 2) take coal and sand from below
#   A A 1 2 C C"""
g=gen(3,18,"six_by_three","6x3",("ThreeGood","three"),"Three","ThreeAny.bend as Run","Run.three_any()","good","ports",[T],
 "Rooms.three_from(Tight.from_three(tight), a, p, c, s, need)","3 < w <= 9/2",pic3.rstrip("\n"),(9,1),(3,0),
 lead("More than 3 and up to 4.5",18,3,"6x3",192,"(best_three only) AnyUp(p, 4.5 a second). For the 6x3 it is proved:\n#           ThreeAny.three_any.",False,3))
open('model/RuleCertain3.bend','w').write(g)
g=gen(4,24,"six_by_four","6x4",("FourPrint","four"),"Four","FourSmelters.bend as Run","Run.four_any()","good","ports",[T,("last","Flow.Last()")],
 "Rooms.four_from(Tight.from_four(tight, last), a, p, c, s, need)","9/2 < w <= 6",
 '''#   N B B D D .     N power node, O titanium conveyors that let silicon out
#   O B B D D O     left and right, two phase conveyors (1, 2) take coal and
#   A A u v C C     sand from below, u and v are underflow gates
#   A A 1 2 C C''',(6,0),(9,1),
 lead("More than 4.5 and up to 6",24,4,"6x4",310,"(best_four only) AnyUp(p, 6 a second). For the 6x4 it is proved:\n#           FourSmelters.four_any.",True,4))
open('model/RuleCertain4.bend','w').write(g)
g=gen(5,28,"seven_by_four","7x4",("FiveBelt","five"),"Five",None,None,"good","ports",[T],
 "Rooms.five_from(Tight.from_five(tight), a, p, c, s, need)","6 < w <= 15/2",
 """#   L L i g P E E     g underflow gate for coal and P phase conveyor for sand,
#   L L H H 8 E E     both from above; 6 and 8 unloaders, N power node;
#   A A H H R R c     i and j inverted sorters and the conveyor c let silicon
#   A A j 6 R R N     out above, below and to the right""",(15,1),(6,0),
 lead("More than 6 and up to 7.5",28,5,"7x4",440,"AnyUp(p, 7.5 a second). It is open for the 7x4 too.",False,5))
open('model/RuleCertain5.bend','w').write(g)
