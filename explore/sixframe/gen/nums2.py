p='/home/user/mindustry-wiki/model/NetNums.bend'
s=open(p).read().split("# ---- The four sorts ----")[0].rstrip()+"\n\n"
SP=["OnStove{x}","OnEnd{x}","OnLink{x}","OnSlab{x}","OnClaw{x}","OnGate{f}","OnBare{nap}","OnStill{}"]
o="""# ---- The four sorts ----

def dish_of(x: S.Stove) -> N.Dish:
  match x:
    case S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      N.Dish{coal, sand, left, seen}

def tank_of(x: S.Vat) -> N.Tank:
  match x:
    case S.Vat{ore, n, take, turn, seen}:
      N.Tank{n, seen}

def crane_of(x: S.Claw) -> N.Crane:
  match x:
    case S.Claw{item, time, last, ps, k, us, seen}:
      N.Crane{k, us, seen}

def is_ore(i: M.Item) -> Bool:
  match i:
    case M.Silicon{}:
      False{}
    case M.Coal{}:
      True{}
    case M.Sand{}:
      True{}

def if_ore(b: Bool, c: N.Crane) -> Maybe<&2, N.Crane>:
  match b:
    case True{}:
      Some{c}
    case False{}:
      None{}

"""
def cls(name,X,hit,val):
    r=f"def {name}(s: S.Spot) -> Maybe<&2, {X}>:\n  match s:\n"
    for c in SP:
        r+=f"    case S.{c.replace('{x}','{+x}') if c.startswith(hit) else c}:\n      {val if c.startswith(hit) else 'None{}'}\n"
    return r+"\n"
o+=cls("a_dish","N.Dish","OnStove","Some{dish_of(x)}")+cls("an_end","N.Tank","OnEnd","Some{tank_of(x)}")+cls("a_link","N.Tank","OnLink","Some{tank_of(x)}")+cls("an_arm","N.Crane","OnClaw","if_ore(is_ore(S.c_item(x)), crane_of(x))")
RO=["AStove{}","AnEnd{o}","ALink{o}","ASlab{}","AClaw{i}","AGate{}","ABare{}","AStill{}"]
def rol(name,hit,val="True{}"):
    r=f"def {name}(k: S.Role) -> Bool:\n  match k:\n"
    for c in RO: r+=f"    case S.{c}:\n      {val if c.startswith(hit) else 'False{}'}\n"
    return r+"\n"
o+=rol("stoves","AStove")+rol("ends","AnEnd")+rol("links","ALink")+rol("arms","AClaw","is_ore(i)")
o+="""def ore_some(b: Bool, c: N.Crane) -> {is_some(~N.Crane, if_ore(b, c)) == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

"""
KI={"a_dish":("N.Dish","stoves"),"an_end":("N.Tank","ends"),"a_link":("N.Tank","links"),"an_arm":("N.Crane","arms")}
for f,(X,g) in KI.items():
    o+=f"def ag_{g}(+s: S.Spot) -> {{is_some(~{X}, {f}(s)) == {g}(S.kind(s)) : Bool}}:\n  match s:\n"
    for c in SP:
        o+=f"    case S.{c.replace('{x}','{+x}')}:\n      "+("ore_some(is_ore(S.c_item(x)), crane_of(x))" if f=="an_arm" and c.startswith("OnClaw") else "{==}")+"\n"
    o+="\n"
for g,(f,X) in {g:(f,X) for f,(X,g) in KI.items()}.items():
    o+=f"def n_{g}(+zs: +List<S.Spot>) -> +List<{X}>:\n  pick(~{X}, ~{f}, zs)\n\n"
o+="""def nums(+zs: +List<S.Spot>) -> N.Nums:
  N.Nums{n_stoves(zs), n_ends(zs), n_links(zs), n_arms(zs)}

# A block of which neither half knows.
def quiet(s: S.Spot) -> Bool:
  match s:
"""
for c in SP:
    o+=f"    case S.{c}:\n      "+("Bool.not(is_ore(S.c_item(x)))" if "Claw" in c else "False{}" if "{x}" in c and "Slab" not in c else "True{}")+"\n"
o+="\n"
o+="""def not_ore(b: Bool, c: N.Crane, +h: M.Yes(Bool.not(b))) -> {if_ore(b, c) == None{} : Maybe<&2, N.Crane>}:
  match b:
    case True{}:
      Empty.absurd({if_ore(True{}, c) == None{} : Maybe<&2, N.Crane>}, A.false_true(h))
    case False{}:
      {==}

"""
for f,(X,g) in KI.items():
    o+=f"def no_{g}(s: S.Spot, +h: M.Yes(quiet(s))) -> {{{f}(s) == None{{}} : Maybe<&2, {X}>}}:\n  match s:\n"
    for c in SP:
        cc=c.replace('{x}','{+x}')
        if "Claw" in c: v="not_ore(is_ore(S.c_item(x)), crane_of(x), h)" if f=="an_arm" else "{==}"
        elif "{x}" in c and "Slab" not in c: v=f"Empty.absurd({{{f}(S.{c}) == None{{}} : Maybe<&2, {X}>}}, A.false_true(h))"
        else: v="{==}"
        o+=f"    case S.{cc}:\n      {v}\n"
    o+="\n"
GET="{S.get(zs, i) == Some{%s} : Maybe<&2, S.Spot>}"
def Q(f,X,s,s0="s0"): return f"pick_same(~{X}, ~{f}, zs, i, {s0}, {s}, h, {{==}})"
o+="""# ---- What a change of one block does ----

def four(+a: +List<N.Dish>, +b: +List<N.Tank>, +c: +List<N.Tank>, +d: +List<N.Crane>, +a2: +List<N.Dish>, +b2: +List<N.Tank>, +c2: +List<N.Tank>, +d2: +List<N.Crane>, +e1: {a == a2 : +List<N.Dish>}, +e2: {b == b2 : +List<N.Tank>}, +e3: {c == c2 : +List<N.Tank>}, +e4: {d == d2 : +List<N.Crane>}) ->
    {N.Nums{a, b, c, d} == N.Nums{a2, b2, c2, d2} : N.Nums}:
  %e1 : {N.Nums{a, b, c, d} == N.Nums{_, b2, c2, d2} : N.Nums}
  %e2 : {N.Nums{a, b, c, d} == N.Nums{a, _, c2, d2} : N.Nums}
  %e3 : {N.Nums{a, b, c, d} == N.Nums{a, b, _, d2} : N.Nums}
  %e4 : {N.Nums{a, b, c, d} == N.Nums{a, b, c, _} : N.Nums}
  {==}

"""
def change(name,con,ty,val,f,setter):
    X,g=KI[f]; global o
    s0=f"S.{con}{{x}}"; s1=f"S.{con}{{y}}"
    extra=""
    if f=="an_arm": extra=", +ox: {is_ore(S.c_item(x)) == True{} : Bool}, +oy: {is_ore(S.c_item(y)) == True{} : Bool}"
    def pr(v,q): 
        if f!="an_arm": return "{==}"
        return f"(%Equal.sym(Bool, is_ore(S.c_item({v})), True{{}}, {q}) : {{if_ore(_, crane_of({v})) == Some{{crane_of({v})}} : Maybe<&2, N.Crane>}}\n      {{==}})"
    parts=[]
    for ff,(XX,gg) in KI.items():
        if ff==f: parts.append(f"pick_set(~{X}, ~{f}, ~{g}, ~ag_{g}, zs, i, {s0}, {val}(x), {s1}, {val}(y), h, {pr('x','ox')}, {pr('y','oy')})")
        else: parts.append(f"pick_same(~{XX}, ~{ff}, zs, i, {s0}, {s1}, h, {{==}})")
    W=f"S.set(i, {s1}, zs)"
    tgt=[]
    for ff,(XX,gg) in KI.items():
        tgt.append(f"List.set(&2, {X}, n_{g}(zs), rank(~{g}, S.kinds(zs), i), {val}(y))" if ff==f else f"n_{gg}(zs)")
    o+=f"def {name}(+zs: +List<S.Spot>, +i: Nat, +x: {ty}, +y: {ty}, +h: {GET%s0}{extra}) -> {{nums({W}) == N.{setter}(rank(~{g}, S.kinds(zs), i), {val}(y), nums(zs)) : N.Nums}}:\n"
    o+=f"  four(n_stoves({W}), n_ends({W}), n_links({W}), n_arms({W}), {', '.join(tgt)},\n    "+",\n    ".join(parts)+")\n\n"
change("nums_stove","OnStove","S.Stove","dish_of","a_dish","set_dish")
change("nums_end","OnEnd","S.Vat","tank_of","an_end","set_end")
change("nums_link","OnLink","S.Vat","tank_of","a_link","set_link")
change("nums_arm","OnClaw","S.Claw","crane_of","an_arm","set_crane")
W="S.set(i, s, zs)"
o+=f"def nums_quiet(+zs: +List<S.Spot>, +i: Nat, +s0: S.Spot, +s: S.Spot, +h: {GET%'s0'}, +q0: M.Yes(quiet(s0)), +q: M.Yes(quiet(s))) -> {{nums({W}) == nums(zs) : N.Nums}}:\n"
o+=f"  four(n_stoves({W}), n_ends({W}), n_links({W}), n_arms({W}), n_stoves(zs), n_ends(zs), n_links(zs), n_arms(zs),\n    "
o+=",\n    ".join(f"pick_same(~{X}, ~{f}, zs, i, s0, s, h, Equal.trans(Maybe<&2, {X}>, {f}(s), None{{}}, {f}(s0), no_{g}(s, q), Equal.sym(Maybe<&2, {X}>, {f}(s0), None{{}}, no_{g}(s0, q0))))" for f,(X,g) in KI.items())+")\n\n"
# flips
o+=rol("gate_role","AGate")+"# Flips of the gates don't show.\n"
for f,(X,g) in KI.items():
    o+=f"def flip_{g}(x: S.Spot, y: S.Spot, +h: S.Same(x, y)) -> {{{f}(x) == {f}(y) : Maybe<&2, {X}>}}:\n  match x:\n"
    for c in SP:
        cc=c.replace('{x}','{+x}').replace('{f}','{+f}').replace('{nap}','{+nap}')
        if "Gate" in c:
            o+=f"    case S.{cc}:\n      match y:\n"
            for d in SP:
                dd=d.replace('x','+z').replace('{f}','{fz}').replace('{nap}','{nz}')
                e=d.replace('x','z')
                o+=f"        case S.{dd}:\n          "+("{==}" if not ("{x}" in d) or "Slab" in d or not d.startswith({"a_dish":"OnStove","an_end":"OnEnd","a_link":"OnLink","an_arm":"OnClaw"}[f]) else f"Empty.absurd({{{f}(S.{c}) == {f}(S.{e}) : Maybe<&2, {X}>}}, A.false_true(Equal.cong(S.Role, Bool, u => gate_role(u), S.kind(S.{e}), S.AGate{{}}, Equal.sym(S.Role, S.AGate{{}}, S.kind(S.{e}), h))))")+"\n"
        else:
            o+=f"    case S.{cc}:\n      Equal.cong(S.Spot, Maybe<&2, {X}>, u => {f}(u), S.{c}, y, h)\n"
    o+="\n"
    o+=f"""def flat_{g}(zs: +List<S.Spot>, ys: +List<S.Spot>, h: S.Flat(zs, ys)) -> {{n_{g}(zs) == n_{g}(ys) : +List<{X}>}}:
  match zs ys:
    case Nil{{}} Nil{{}}:
      {{==}}
    case Nil{{}} Con{{+y, +q}}:
      Empty.absurd({{n_{g}(Nil{{}}) == n_{g}(Con{{y, q}}) : +List<{X}>}}, h)
    case Con{{+x, +r}} Nil{{}}:
      Empty.absurd({{n_{g}(Con{{x, r}}) == n_{g}(Nil{{}}) : +List<{X}>}}, h)
    case Con{{+x, +r}} Con{{+y, +q}}:
      flat2_{g}(x, y, r, q, h, u => flat_{g}(r, q, u))

"""
    o=o.replace(f"def flat_{g}(",f"""def flat2_{g}(+x: S.Spot, +y: S.Spot, +r: +List<S.Spot>, +q: +List<S.Spot>, h: M.Both(S.Same(x, y), S.Flat(r, q)), more: @u:S.Flat(r, q) -> {{n_{g}(r) == n_{g}(q) : +List<{X}>}}) -> {{n_{g}(Con{{x, r}}) == n_{g}(Con{{y, q}}) : +List<{X}>}}:
  (a, b) = h
  Equal.trans(+List<{X}>, cons_if(~{X}, {f}(x), n_{g}(r)), cons_if(~{X}, {f}(y), n_{g}(r)), cons_if(~{X}, {f}(y), n_{g}(q)), Equal.cong(Maybe<&2, {X}>, +List<{X}>, u => cons_if(~{X}, u, n_{g}(r)), {f}(x), {f}(y), flip_{g}(x, y, a)),
    Equal.cong(+List<{X}>, +List<{X}>, u => cons_if(~{X}, {f}(y), u), n_{g}(r), n_{g}(q), more(b)))

def flat_{g}(""",1)
o+="""def nums_flat(+zs: +List<S.Spot>, +ys: +List<S.Spot>, +h: S.Flat(zs, ys)) -> {nums(zs) == nums(ys) : N.Nums}:
  four(n_stoves(zs), n_ends(zs), n_links(zs), n_arms(zs), n_stoves(ys), n_ends(ys), n_links(ys), n_arms(ys), flat_stoves(zs, ys, h), flat_ends(zs, ys, h), flat_links(zs, ys, h), flat_arms(zs, ys, h))

# ---- Read off ----

"""
for nm,X in (("dish","Dish"),("tank","Tank"),("crane","Crane")):
    o+=f"""def nth_{nm}(xs: +List<N.{X}>, i: Nat, +y: N.{X}, +h: {{List.get(&2, N.{X}, xs, i) == Some{{y}} : Maybe<&2, N.{X}>}}) -> {{N.{nm}(xs, i) == y : N.{X}}}:
  match xs i:
    case Nil{{}} 0n:
      Empty.absurd({{N.{nm}(Nil{{}}, 0n) == y : N.{X}}}, S.none_some(~N.{X}, y, h))
    case Nil{{}} 1n+j:
      Empty.absurd({{N.{nm}(Nil{{}}, 1n+j) == y : N.{X}}}, S.none_some(~N.{X}, y, h))
    case Con{{+x, +r}} 0n:
      Equal.cong(Maybe<&2, N.{X}>, N.{X}, m => or_{nm}(m), Some{{x}}, Some{{y}}, h)
    case Con{{+x, +r}} 1n+j:
      nth_{nm}(r, j, y, h)

"""
    d={"dish":"N.Dish{0n, 0n, 0n, False{}}","tank":"N.Tank{0n, False{}}","crane":"N.Crane{0n, Nil{}, False{}}"}[nm]
    o=o.replace(f"def nth_{nm}(",f"""def or_{nm}(m: Maybe<&2, N.{X}>) -> N.{X}:
  match m:
    case Some{{x}}:
      x
    case None{{}}:
      {d}

def nth_{nm}(""",1)
for nm,con,ty,val,f in (("dish","OnStove","S.Stove","dish_of","a_dish"),("end","OnEnd","S.Vat","tank_of","an_end"),("link","OnLink","S.Vat","tank_of","a_link"),("arm","OnClaw","S.Claw","crane_of","an_arm")):
    X,g=KI[f]; rd={"dish":"dish","end":"tank","link":"tank","arm":"crane"}[nm]
    ex=", +ox: {is_ore(S.c_item(x)) == True{} : Bool}" if nm=="arm" else ""
    pf="{==}" if nm!="arm" else "(%Equal.sym(Bool, is_ore(S.c_item(x)), True{}, ox) : {if_ore(_, crane_of(x)) == Some{crane_of(x)} : Maybe<&2, N.Crane>}\n    {==})"
    o+=f"def see_{nm}(+zs: +List<S.Spot>, +i: Nat, +x: {ty}, +h: {GET%('S.'+con+'{x}')}{ex}) -> {{N.{rd}(n_{g}(zs), rank(~{g}, S.kinds(zs), i)) == {val}(x) : {X}}}:\n  nth_{rd}(n_{g}(zs), rank(~{g}, S.kinds(zs), i), {val}(x), pick_get(~{X}, ~{f}, ~{g}, ~ag_{g}, zs, i, S.{con}{{x}}, {val}(x), h, {pf}))\n\n"
open(p,'w').write(s+o.rstrip()+"\n")
