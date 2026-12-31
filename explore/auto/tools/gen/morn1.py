D='/home/user/mindustry-wiki/model/'
P=D+'AutoMorn.bend'
import subprocess
s=subprocess.run(['git','-C',D,'show','HEAD:model/AutoMorn.bend'],capture_output=True,text=True).stdout
import re
MS="Maybe<&2, Sp.Spot>"
def GET(xs,j,x): return "{List.get(&2, Sp.Spot, %s, %s) == Some{%s} : %s}"%(xs,j,x,MS)
def L(fr,n="n"): return "Sp.Link{%s, item, %s, odd, had, far}"%(fr,n)
def TL(fr,h="g"): return "Sp.Tail{%s, item, n2, r, %s, j}"%(fr,h)
LG=lambda a,b: "Sp.lag(%s, had, odd, Sp.is_full(n2), %s)"%(a,b)
LO=lambda x: "Sp.lag_of(Nat.is_lt(n, 10n), %s)"%x
THRU=lambda xs,fr,g,lg: "Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => Sigma<&2, &2, Nat, +n2 => Sigma<&2, &2, Nat, +r => M.Both(%s, M.Both(%s, M.Both(T.Le(%s, r), T.Le(Nat.add(%s, Nat.mul(r, owed)), Nat.mul(5n, q)))))>>>>>"%(GET(xs,"j",L(fr)),GET(xs,"far",TL(fr,g)),lg,g)
STRONG=LO("1n+"+LG("True{}","True{}")); EVE=LO(LG("False{}","False{}"))
# Front
i=s.index("def Front("); j=s.index("def Fronts(")
s=s[:i]+f'''def Front(+xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, lip: Pl.Lip, +owed: Nat, +q: Nat, +g: Nat) -> Data:
  match lip:
    case Pl.Onto{{+quick}}:
      Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Dr.Due, +due => M.Both({GET("xs","j","Sp.Head{fresh, item, quick, due, g}")}, Li.Calm(g, owed, q, Sp.room(quick, False{{}}), 0n, Dr.rear(due)))>>
    case Pl.Thru{{+far}}:
      {THRU("xs","True{}","g",STRONG)}

'''+s[j:]
s=s.replace("+qc: Bool","+qc: Pl.Lip").replace("+qs: Bool","+qs: Pl.Lip")
HK=lambda it,q: "Some{Sp.Head{False{}, M.%s{}, %s, Dr.D0{}, 0n}}"%(it,q)
s=s.replace("{List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == %s : Maybe<&2, Sp.Spot>}"%HK("Coal","qc"),"Ti.Stem(Pl.p_kinds(p), jc, M.Coal{}, qc)").replace("{List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == %s : Maybe<&2, Sp.Spot>}"%HK("Sand","qs"),"Ti.Stem(Pl.p_kinds(p), js, M.Sand{}, qs)")
# Even: belt version renamed
i=s.index("# The credit is at most its cap"); j=s.index("# ---- The whole print ----")
mid=s[i:j]
mid=mid.replace("Even(","Even_on(").replace("Dawn(","Dawn_on(").replace("law even_is:","law even_on_is:").replace("def even_is(","def even_on_is(")
mid=mid.replace("Front(Wa.wake_all(zs, cs), j, item, quick, owed, q, h)","Front(Wa.wake_all(zs, cs), j, item, Pl.Onto{quick}, owed, q, h)").replace("Front(ys, j, item, quick, owed, q, h)","Front(ys, j, item, Pl.Onto{quick}, owed, q, h)").replace("def dawn_is(","def dawn_on_is(")
OWE="Sp.r_owed(S.h_r(e))"; Q="Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))"
ETH=lambda xs,a: "Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(%s, item, h), %s)>"%(a,THRU(xs,"False{}","h",EVE))
mid+=f'''# ---- A phase conveyor in the evening ----

def even_thru(+e: S.Hall, +zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +far: Nat, +owed: Nat, +q: Nat, +a: Sp.Caps, +fr: Bool, +n: Nat, +odd: Bool, +had: Bool, +fr2: Bool, +n2: Nat, +r: Nat, +h: Nat, +e1: {{fr == False{{}} : Bool}}, +e2: {{fr2 == False{{}} : Bool}},
  +gl: {GET("zs","j",L("fr"))}, +gt: {GET("zs","far",TL("fr2","h"))}, +un: Sp.Under(a, item, h), +low: T.Le(Nat.add(h, Nat.mul(r, owed)), Nat.mul(5n, q)), +d: T.Le({LO(LG("fr","fr2"))}, r)) -> Even(zs, j, item, Pl.Thru{{far}}, owed, q, a):
  (h, (un, (n, (odd, (had, (n2, (r, ((%e1 : {GET("zs","j",L("_"))}
    gl), ((%e2 : {GET("zs","far",TL("_","h"))}
      gt), ((%e2 : T.Le({LO(LG("False{}","_"))}, r)
        %e1 : T.Le({LO(LG("_","fr2"))}, r)
        d), low))))))))))

def drawn_le(+j: Nat, +fr: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +fr2: Bool, +it2: M.Item, +n2: Nat, +r: Nat, +h: Nat, +from: Nat, d: Sp.Drawn(j, fr, item, n, odd, had, Some{{Sp.Tail{{fr2, it2, n2, r, h, from}}}})) -> T.Le({LO(LG("fr","fr2"))}, r):
  (a, b) = d
  (c, le) = b
  le

def fresh_none(+x: Sp.Spot, +c: B.Cell, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nil: {{todo == Nil{{}} : +List<Nat>}}, q: Sp.Queue(j, x, c, todo, done)) -> {{Sp.fresh_of(x) == False{{}} : Bool}}:
  (qa, qb) = q
  none_due(Sp.fresh_of(x), (%nil : {{L.count(_, j) == M.ones(Sp.fresh_of(x)) : Nat}}
    qa))

def found_fresh(+r: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +j: Nat, +x: Sp.Spot, +ps: +List<B.Part>, +cs: +List<B.Cell>, +os: +List<B.Cell>, +nil: {{todo == Nil{{}} : +List<Nat>}}, fo: Sp.Found(r, todo, done, j, j, x, ps, cs, os)) -> {{Sp.fresh_of(x) == False{{}} : Bool}}:
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (fit, q) = r4
  fresh_none(x, c, j, todo, done, nil, q)

def found_tail(+r0: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +far: Nat, +fr2: Bool, +item: M.Item, +n2: Nat, +r: Nat, +h: Nat, +j: Nat, +ps: +List<B.Part>, +cs: +List<B.Cell>, +os: +List<B.Cell>, fo: Sp.Found(r0, todo, done, far, far, {TL("fr2","h")}, ps, cs, os)) -> M.Both(Sp.Under(Sp.r_cap(r0), item, h), T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(r0))), Nat.mul(5n, Nat.mul(Sp.r_m(r0), Sp.worth(item))))):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (fit, q) = r4
  (a, f1) = fit
  (nm, un) = a
  (pc, f2) = f1
  (ten, low) = f2
  (un, low)

def even_two(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +far: Nat, +fr: Bool, +n: Nat, +odd: Bool, +had: Bool, +fr2: Bool, +n2: Nat, +r: Nat, +h: Nat, +gl: {GET("zs","j",L("fr"))}, +gt: {GET("zs","far",TL("fr2","h"))}, +st: Pu.Stand(e, None{{}}, zs, w), +nil: {{Se.todo_of(w) == Nil{{}} : +List<Nat>}}, +tie: Sp.Ties(zs, zs, 0n),
  u: M.Both(Sp.Under(Sp.r_cap(S.h_r(e)), item, h), T.Le(Nat.add(h, Nat.mul(r, {OWE})), Nat.mul(5n, {Q})))) -> Even(zs, j, item, Pl.Thru{{far}}, {OWE}, {Q}, Sp.r_cap(S.h_r(e))):
  (un, low) = u
  even_thru(e, zs, j, item, far, {OWE}, {Q}, Sp.r_cap(S.h_r(e)), fr, n, odd, had, fr2, n2, r, h,
    found_fresh(S.h_r(e), Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w), j, {L("fr")}, S.h_parts(e), B.cells_of(w), S.h_olds(e), nil, Fi.found(e, None{{}}, zs, w, j, {L("fr")}, gl, st)),
    found_fresh(S.h_r(e), Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w), far, {TL("fr2","h")}, S.h_parts(e), B.cells_of(w), S.h_olds(e), nil, Fi.found(e, None{{}}, zs, w, far, {TL("fr2","h")}, gt, st)),
    gl, gt, un, low, drawn_le(j, fr, item, n, odd, had, fr2, item, n2, r, h, j, (%gt : Sp.Drawn(j, fr, item, n, odd, had, _)
      Tz.tie_at(zs, j, {L("fr")}, gl, tie))))

def even_link(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +far: Nat, +st: Pu.Stand(e, None{{}}, zs, w), +nil: {{Se.todo_of(w) == Nil{{}} : +List<Nat>}}, +tie: Sp.Ties(zs, zs, 0n), a: Ti.Linked(zs, j, item, far), b: Ti.Tailed(zs, far, item, j)) -> Even(zs, j, item, Pl.Thru{{far}}, {OWE}, {Q}, Sp.r_cap(S.h_r(e))):
  (+fr, a1) = a
  (+n, a2) = a1
  (+odd, a3) = a2
  (+had, gl) = a3
  (+fr2, b1) = b
  (+n2, b2) = b1
  (+r, b3) = b2
  (+h, +gt) = b3
  even_two(e, zs, w, j, item, far, fr, n, odd, had, fr2, n2, r, h, gl, gt, st, nil, tie,
    found_tail(S.h_r(e), Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w), far, fr2, item, n2, r, h, j, S.h_parts(e), B.cells_of(w), S.h_olds(e), Fi.found(e, None{{}}, zs, w, far, {TL("fr2","h")}, gt, st)))

law even_is:
  for lip: Pl.Lip
  for +e: S.Hall
  for +zs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +item: M.Item
  for +kj: Ti.Stem(Pl.p_kinds(S.h_p(e)), j, item, lip)
  for +st: Pu.Stand(e, None{{}}, zs, w)
  for +nil: {{Se.todo_of(w) == Nil{{}} : +List<Nat>}}
  for +tie: Sp.Ties(zs, zs, 0n)
  Even(zs, j, item, lip, {OWE}, {Q}, Sp.r_cap(S.h_r(e)))

def even_is(lip, e, zs, w, j, item, kj, st, nil, tie):
  match lip:
    case Pl.Onto{{+quick}}:
      even_on_is(e, zs, w, j, item, quick, kj, st, nil)
    case Pl.Thru{{+far}}:
      (k1, k2) = kj
      even_link(e, zs, w, j, item, far, st, nil, tie, Ti.linked_is(e, None{{}}, zs, w, j, item, far, k1, st), Ti.tailed_is(e, None{{}}, zs, w, far, item, j, k2, st))

def wake_link(zs: +List<Sp.Spot>, cs: +List<B.Cell>, j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +get: {GET("zs","j",L("False{}"))}) -> {GET("Wa.wake_all(zs, cs)","j",L("True{}"))}:
  match zs j:
    case Nil{{}} i:
      Empty.absurd({GET("Wa.wake_all(Nil{}, cs)","i",L("True{}"))}, Su.none_no(~Sp.Spot, {L("False{}")}, get))
    case Con{{+y, +yr}} 0n:
      %Equal.sym(Sp.Spot, y, {L("False{}")}, Su.some_is(~Sp.Spot, y, {L("False{}")}, get)) : {{Some{{Wa.wake_spot(_, Wa.nap_head(cs))}} == Some{{{L("True{}")}}} : Maybe<&2, Sp.Spot>}}
      {{==}}
    case Con{{+y, +yr}} 1n++i:
      wake_link(yr, Wa.after_head(cs), i, item, n, odd, had, far, get)

def wake_tail(zs: +List<Sp.Spot>, cs: +List<B.Cell>, far: Nat, +item: M.Item, +n2: Nat, +r: Nat, +g: Nat, +j: Nat, +get: {GET("zs","far",TL("False{}"))}) -> {GET("Wa.wake_all(zs, cs)","far",TL("True{}"))}:
  match zs far:
    case Nil{{}} i:
      Empty.absurd({GET("Wa.wake_all(Nil{}, cs)","i",TL("True{}"))}, Su.none_no(~Sp.Spot, {TL("False{}")}, get))
    case Con{{+y, +yr}} 0n:
      %Equal.sym(Sp.Spot, y, {TL("False{}")}, Su.some_is(~Sp.Spot, y, {TL("False{}")}, get)) : {{Some{{Wa.wake_spot(_, Wa.nap_head(cs))}} == Some{{{TL("True{}")}}} : Maybe<&2, Sp.Spot>}}
      {{==}}
    case Con{{+y, +yr}} 1n++i:
      wake_tail(yr, Wa.after_head(cs), i, item, n2, r, g, j, get)

# A night takes one tick off the wait.
def lag_night(had: Bool, odd: Bool, full: Bool) -> T.Le(1n+Sp.lag(True{{}}, had, odd, full, True{{}}), Sp.lag(False{{}}, had, odd, full, False{{}})):
  match had odd full:
'''
for h in ("True{}","False{}"):
    for od in ("True{}","False{}"):
        for fu in ("True{}","False{}"):
            mid+=f"    case {h} {od} {fu}:\n      {{==}}\n"
mid+=f'''
def dawn_thru(+zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, +item: M.Item, +far: Nat, +owed: Nat, +q: Nat, +a: Sp.Caps, +h: Nat, +un: Sp.Under(a, item, h), +n: Nat, +odd: Bool, +had: Bool, +n2: Nat, +r: Nat, +gl: {GET("zs","j",L("False{}"))}, +gt: {GET("zs","far",TL("False{}","h"))}, +d: T.Le({EVE}, r), +low: T.Le(Nat.add(h, Nat.mul(r, owed)), Nat.mul(5n, q))) -> Dawn(Wa.wake_all(zs, cs), j, item, Pl.Thru{{far}}, owed, q, a, zs):
  (h, (un, (n, (odd, (had, (n2, (r, (wake_link(zs, cs, j, item, n, odd, had, far, gl), (wake_tail(zs, cs, far, item, n2, r, h, j, gt),
    (Ni.lag_fall(Nat.is_lt(n, 10n), 1n+{LG("True{}","True{}")}, {LG("False{}","False{}")}, r, lag_night(had, odd, Sp.is_full(n2)), d), low))))))))))

def dawn_is(+zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, +item: M.Item, lip: Pl.Lip, +owed: Nat, +q: Nat, +a: Sp.Caps, h: Even(zs, j, item, lip, owed, q, a)) -> Dawn(Wa.wake_all(zs, cs), j, item, lip, owed, q, a, zs):
  match lip:
    case Pl.Onto{{+quick}}:
      dawn_on_is(zs, cs, j, item, quick, owed, q, a, h)
    case Pl.Thru{{+far}}:
      (+g, h1) = h
      (un, h2) = h1
      (+n, h3) = h2
      (+odd, h4) = h3
      (+had, h5) = h4
      (+n2, h6) = h5
      (+r, h7) = h6
      (gl, h8) = h7
      (gt, h9) = h8
      (d, low) = h9
      dawn_thru(zs, cs, j, item, far, owed, q, a, g, un, n, odd, had, n2, r, gl, gt, d, low)

'''
defs=f'''# The same for both kinds of line.
def Even(+zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, lip: Pl.Lip, +owed: Nat, +q: Nat, +a: Sp.Caps) -> Data:
  match lip:
    case Pl.Onto{{+quick}}:
      Even_on(zs, j, item, quick, owed, q, a)
    case Pl.Thru{{+far}}:
      {ETH("zs","a")}

# The credit in the morning.
def Dawn(+ys: +List<Sp.Spot>, +j: Nat, +item: M.Item, +lip: Pl.Lip, +owed: Nat, +q: Nat, +a: Sp.Caps, +zs: +List<Sp.Spot>) -> Data:
  Sigma<&2, &2, Nat, +h => M.Both(Sp.Under(a, item, h), Front(ys, j, item, lip, owed, q, h))>

'''
mid=mid.replace("# ---- A phase conveyor in the evening ----\n","# ---- A phase conveyor in the evening ----\n\n"+defs.rstrip("\n")+"\n",1)
s=s[:i]+mid+s[j:]
s=s.replace("even_is(e, zs, w, jc, M.Coal{}, qc, kc, st, {==})","even_is(qc, e, zs, w, jc, M.Coal{}, kc, st, {==}, M.snd(Ta.Owes(Pl.p_outs(p), zs, 0n, 0n), Sp.Ties(zs, zs, 0n), ou))").replace("even_is(e, zs, w, js, M.Sand{}, qs, ks, st, {==})","even_is(qs, e, zs, w, js, M.Sand{}, ks, st, {==}, M.snd(Ta.Owes(Pl.p_outs(p), zs, 0n, 0n), Sp.Ties(zs, zs, 0n), ou))")
s=s.replace("import ./AutoTie.bend as Ti\n","import ./AutoTie.bend as Ti\nimport ./AutoTies.bend as Tz\n",1)
open(P,'w').write(s)
# --- AutoTie additions
P=D+'AutoTie.bend'; s=open(P).read()
if "def Stem(" not in s:
    SPs={'Melt':"+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest",'Head':"+fresh, +it, +quick, +due, +hh",'Drain':"+fresh, +quick, +side, +due, +s9",'Idle':"+fresh",'Link':"+fresh, +it, +k2, +odd, +had, +fa",'Tail':"+fresh, +it, +k2, +r2, +h2, +fa",'Rest':""}
    LK="Sp.Link{False{}, item, 0n, False{}, False{}, far}"; TK="Sp.Tail{False{}, item, 0n, 0n, 0n, from}"
    s=s.rstrip("\n")+f'''

# ---- A phase conveyor by its kind ----

# The first block of a line, as the plan has it.
def Stem(+ks: +List<Sp.Spot>, +j: Nat, +item: M.Item, lip: Pl.Lip) -> Data:
  match lip:
    case Pl.Onto{{+quick}}:
      {GET("ks","j","Sp.Head{False{}, item, quick, Dr.D0{}, 0n}")}
    case Pl.Thru{{+far}}:
      M.Both({GET("ks","j",LK)}, {GET("ks","far",TK.replace("from","j"))})

def Linked(+xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +far: Nat) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => {GET("xs","j","Sp.Link{fresh, item, n, odd, had, far}")}>>>>

def Tailed(+xs: +List<Sp.Spot>, +far: Nat, +item: M.Item, +from: Nat) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Nat, +h => {GET("xs","far","Sp.Tail{fresh, item, n, r, h, from}")}>>>>

def far_of(x: Sp.Spot) -> Nat:
  match x:
    case Sp.Link{{fresh, item, n, odd, had, far}}:
      far
    case Sp.Tail{{fresh, item, n, r, h, from}}:
      from
    case o:
      0n

def link_like(x: Sp.Spot) -> Bool:
  match x:
    case Sp.Link{{fresh, item, n, odd, had, far}}:
      True{{}}
    case o:
      False{{}}

def tail_like(x: Sp.Spot) -> Bool:
  match x:
    case Sp.Tail{{fresh, item, n, r, h, from}}:
      True{{}}
    case o:
      False{{}}

'''
    for (nm,own,K,T,arg,ty) in (("linked","Link",LK,"Linked(xs, j, item, far)","far","link_like"),("tailed","Tail",TK,"Tailed(xs, j, item, from)","from","tail_like")):
        s+=f'''def {nm}_kind(x: Sp.Spot, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +{arg}: Nat, +gx: {GET("xs","j","x")}, +e: {{Pl.kind(x) == {K} : Sp.Spot}}) -> {T}:
  match x:
'''
        for n,v in SPs.items():
            vv=v.replace("+","")
            s+=f"    case Sp.{n}{{{v}}}:\n"
            if n==own:
                rest={"Link":"k2, odd, had","Tail":"k2, r2, h2"}[n]
                KX={"Link":"Sp.Link{False{}, it, 0n, False{}, False{}, fa}","Tail":"Sp.Tail{False{}, it, 0n, 0n, 0n, fa}"}[n]
                a,b,c=rest.split(", ")
                s+=f'''      (fresh, ({a}, ({b}, ({c}, (%Equal.cong(Sp.Spot, M.Item, y => item_of(y), {KX}, {K}, e) : {GET("xs","j",f"Sp.{n}{{fresh, _, {rest}, {arg}}}")}
        %Equal.cong(Sp.Spot, Nat, y => far_of(y), {KX}, {K}, e) : {GET("xs","j",f"Sp.{n}{{fresh, it, {rest}, _}}")}
        gx)))))
'''
            else:
                s+=f"      Empty.absurd({T}, M.clash(Equal.cong(Sp.Spot, Bool, y => {ty}(y), Pl.kind(Sp.{n}{{{vv}}}), {K}, e)))\n"
        s+=f'''
def {nm}_at(xs: +List<Sp.Spot>, j: Nat, +ys: +List<Sp.Spot>, +n: Nat, +item: M.Item, +{arg}: Nat, +same: {{List.get(&2, Sp.Spot, ys, n) == List.get(&2, Sp.Spot, xs, j) : Maybe<&2, Sp.Spot>}}, +h: {GET("Pl.kinds_of(xs)","j",K)}) -> {T.replace("(xs, j,","(ys, n,")}:
  match xs j:
    case Nil{{}} i:
      Empty.absurd({T.replace("(xs, j,","(ys, n,")}, Su.none_no(~Sp.Spot, {K}, h))
    case Con{{+x, +r}} 0n:
      {nm}_kind(x, ys, n, item, {arg}, same, Su.some_is(~Sp.Spot, Pl.kind(x), {K}, h))
    case Con{{+x, +r}} 1n++i:
      {nm}_at(r, i, ys, n, item, {arg}, same, h)

def {nm}_is(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +{arg}: Nat, +kj: {GET("Pl.p_kinds(S.h_p(e))","j",K)}, +st: Pu.Stand(e, v, xs, w)) -> {T}:
  {nm}_at(xs, j, xs, j, item, {arg}, {{==}}, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : {GET("_","j",K)}
    kj))

'''
    open(P,'w').write(s)
