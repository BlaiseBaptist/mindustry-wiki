p='/home/user/mindustry-wiki/model/NetNums.bend'
o='''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./NetSeam.bend as N
import ./NetState.bend as S
import ./Timing.bend as T

# What the two halves see of a state (NetSeam.Nums): the smelters, the ends, what
# sends to them and the unloaders for coal and sand, each in the order of the list.

# ---- One sort of block ----

def cons_if(~X: Data, b: Bool, x: X, r: +List<X>) -> +List<X>:
  match b:
    case True{}:
      x <> r
    case False{}:
      r

# The blocks of the sort g, each as v shows it.
def pick(~X: Data, ~g: S.Role -> Bool, ~v: S.Spot -> X, zs: +List<S.Spot>) -> +List<X>:
  match zs:
    case Nil{}:
      Nil{}
    case Con{+s, r}:
      cons_if(~X, g(S.kind(s)), v(s), pick(~X, ~g, ~v, r))

def up_if(b: Bool, n: Nat) -> Nat:
  match b:
    case True{}:
      1n+n
    case False{}:
      n

# How many of the sort stand before place i.
def rank(~g: S.Role -> Bool, ks: +List<S.Role>, i: Nat) -> Nat:
  match ks i:
    case Con{k, r} 1n+j:
      up_if(g(k), rank(~g, r, j))
    case _ _:
      0n

def put_some(~X: Data, +b: Bool, +y: X, +r: +List<X>, +e: {b == True{} : Bool}) -> {cons_if(~X, b, y, r) == y <> r : +List<X>}:
  %Equal.sym(Bool, b, True{}, e) : {cons_if(~X, _, y, r) == y <> r : +List<X>}
  {==}

def later_set(~X: Data, b: Bool, +x: X, +n: Nat, +y: X, +r: +List<X>, +r2: +List<X>, +h: {r2 == List.set(&2, X, r, n, y) : +List<X>}) -> {cons_if(~X, b, x, r2) == List.set(&2, X, cons_if(~X, b, x, r), up_if(b, n), y) : +List<X>}:
  match b:
    case False{}:
      h
    case True{}:
      Equal.cong(+List<X>, +List<X>, u => x <> u, r2, List.set(&2, X, r, n, y), h)

# A block of the sort changes.
def pick_set(~X: Data, ~g: S.Role -> Bool, ~v: S.Spot -> X, zs: +List<S.Spot>, i: Nat, +s0: S.Spot, +s: S.Spot, +h: {S.get(zs, i) == Some{s0} : Maybe<&2, S.Spot>}, +e0: {g(S.kind(s0)) == True{} : Bool}, +e: {g(S.kind(s)) == True{} : Bool}) ->
    {pick(~X, ~g, ~v, S.set(i, s, zs)) == List.set(&2, X, pick(~X, ~g, ~v, zs), rank(~g, S.kinds(zs), i), v(s)) : +List<X>}:
  match zs i:
    case Nil{} 0n:
      Empty.absurd({pick(~X, ~g, ~v, S.set(0n, s, Nil{})) == List.set(&2, X, pick(~X, ~g, ~v, Nil{}), rank(~g, S.kinds(Nil{}), 0n), v(s)) : +List<X>}, S.none_some(~S.Spot, s0, h))
    case Nil{} 1n+j:
      Empty.absurd({pick(~X, ~g, ~v, S.set(1n+j, s, Nil{})) == List.set(&2, X, pick(~X, ~g, ~v, Nil{}), rank(~g, S.kinds(Nil{}), 1n+j), v(s)) : +List<X>}, S.none_some(~S.Spot, s0, h))
    case Con{+z, +r} 0n:
      %Equal.sym(+List<X>, cons_if(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r)), v(z) <> pick(~X, ~g, ~v, r), put_some(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r), (%Equal.sym(S.Spot, z, s0, S.spot_eq(z, s0, h)) : {g(S.kind(_)) == True{} : Bool}
          e0))) : {cons_if(~X, g(S.kind(s)), v(s), pick(~X, ~g, ~v, r)) == List.set(&2, X, _, 0n, v(s)) : +List<X>}
      put_some(~X, g(S.kind(s)), v(s), pick(~X, ~g, ~v, r), e)
    case Con{+z, +r} 1n++j:
      later_set(~X, g(S.kind(z)), v(z), rank(~g, S.kinds(r), j), v(s), pick(~X, ~g, ~v, r), pick(~X, ~g, ~v, S.set(j, s, r)), pick_set(~X, ~g, ~v, r, j, s0, s, h, e0, e))

def later_get(~X: Data, b: Bool, +x: X, +n: Nat, +y: X, +r: +List<X>, +h: {List.get(&2, X, r, n) == Some{y} : Maybe<&2, X>}) -> {List.get(&2, X, cons_if(~X, b, x, r), up_if(b, n)) == Some{y} : Maybe<&2, X>}:
  match b:
    case False{}:
      h
    case True{}:
      h

def pick_get(~X: Data, ~g: S.Role -> Bool, ~v: S.Spot -> X, zs: +List<S.Spot>, i: Nat, +s: S.Spot, +h: {S.get(zs, i) == Some{s} : Maybe<&2, S.Spot>}, +e: {g(S.kind(s)) == True{} : Bool}) ->
    {List.get(&2, X, pick(~X, ~g, ~v, zs), rank(~g, S.kinds(zs), i)) == Some{v(s)} : Maybe<&2, X>}:
  match zs i:
    case Nil{} 0n:
      Empty.absurd({List.get(&2, X, pick(~X, ~g, ~v, Nil{}), rank(~g, S.kinds(Nil{}), 0n)) == Some{v(s)} : Maybe<&2, X>}, S.none_some(~S.Spot, s, h))
    case Nil{} 1n+j:
      Empty.absurd({List.get(&2, X, pick(~X, ~g, ~v, Nil{}), rank(~g, S.kinds(Nil{}), 1n+j)) == Some{v(s)} : Maybe<&2, X>}, S.none_some(~S.Spot, s, h))
    case Con{+z, +r} 0n:
      %S.spot_eq(z, s, h) : {List.get(&2, X, cons_if(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r)), 0n) == Some{v(_)} : Maybe<&2, X>}
      %Equal.sym(+List<X>, cons_if(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r)), v(z) <> pick(~X, ~g, ~v, r), put_some(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r), (%Equal.sym(S.Spot, z, s, S.spot_eq(z, s, h)) : {g(S.kind(_)) == True{} : Bool}
          e))) : {List.get(&2, X, _, 0n) == Some{v(z)} : Maybe<&2, X>}
      {==}
    case Con{+z, +r} 1n++j:
      later_get(~X, g(S.kind(z)), v(z), rank(~g, S.kinds(r), j), v(s), pick(~X, ~g, ~v, r), pick_get(~X, ~g, ~v, r, j, s, h, e))

def none_if(~X: Data, +b: Bool, +x: X, +r: +List<X>, +e: {b == False{} : Bool}) -> {cons_if(~X, b, x, r) == r : +List<X>}:
  %Equal.sym(Bool, b, False{}, e) : {cons_if(~X, _, x, r) == r : +List<X>}
  {==}

# A block of another sort.
def pick_past(~X: Data, ~g: S.Role -> Bool, ~v: S.Spot -> X, zs: +List<S.Spot>, i: Nat, +s0: S.Spot, +s: S.Spot, +h: {S.get(zs, i) == Some{s0} : Maybe<&2, S.Spot>}, +e0: {g(S.kind(s0)) == False{} : Bool}, +e: {g(S.kind(s)) == False{} : Bool}) -> {pick(~X, ~g, ~v, S.set(i, s, zs)) == pick(~X, ~g, ~v, zs) : +List<X>}:
  match zs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{+z, +r} 0n:
      %Equal.sym(+List<X>, cons_if(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r)), pick(~X, ~g, ~v, r), none_if(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r), (%Equal.sym(S.Spot, z, s0, S.spot_eq(z, s0, h)) : {g(S.kind(_)) == False{} : Bool}
          e0))) : {cons_if(~X, g(S.kind(s)), v(s), pick(~X, ~g, ~v, r)) == _ : +List<X>}
      none_if(~X, g(S.kind(s)), v(s), pick(~X, ~g, ~v, r), e)
    case Con{+z, +r} 1n++j:
      Equal.cong(+List<X>, +List<X>, u => cons_if(~X, g(S.kind(z)), v(z), u), pick(~X, ~g, ~v, S.set(j, s, r)), pick(~X, ~g, ~v, r), pick_past(~X, ~g, ~v, r, j, s0, s, h, e0, e))

# ---- The four sorts ----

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

'''
SP=["OnStove{x}","OnEnd{x}","OnLink{x}","OnSlab{x}","OnClaw{x}","OnGate{f}","OnBare{nap}","OnStill{}"]
RO=["AStove{}","AnEnd{o}","ALink{o}","ASlab{}","AClaw{i}","AGate{}","ABare{}","AStill{}"]
D={"N.Dish":"N.Dish{0n, 0n, 0n, False{}}","N.Tank":"N.Tank{0n, False{}}","N.Crane":"N.Crane{0n, Nil{}, False{}}"}
KI=[("stoves","v_stove","N.Dish","OnStove","AStove","dish_of","S.Stove","dish","dish","set_dish"),("ends","v_end","N.Tank","OnEnd","AnEnd","tank_of","S.Vat","end","tank","set_end"),("links","v_link","N.Tank","OnLink","ALink","tank_of","S.Vat","link","tank","set_link"),("arms","v_arm","N.Crane","OnClaw","AClaw","crane_of","S.Claw","arm","crane","set_crane")]
def rol(name,hit,val="True{}",el="False{}"):
    r=f"def {name}(k: S.Role) -> Bool:\n  match k:\n"
    for c in RO: r+=f"    case S.{c}:\n      {val if c.startswith(hit) else el}\n"
    return r+"\n"
for g,v,X,con,R,val,ty,nm,rd,st in KI:
    o+=rol(g,R,"is_ore(i)" if g=="arms" else "True{}")
    o+=f"def {v}(s: S.Spot) -> {X}:\n  match s:\n    case S.{con}{{x}}:\n      {val}(x)\n    case o:\n      {D[X]}\n\n"
    o+=f"def n_{g}(+zs: +List<S.Spot>) -> +List<{X}>:\n  pick(~{X}, ~{g}, ~{v}, zs)\n\n"
o+="""def nums(+zs: +List<S.Spot>) -> N.Nums:
  N.Nums{n_stoves(zs), n_ends(zs), n_links(zs), n_arms(zs)}

# A block of which neither half knows.
def quiet(k: S.Role) -> Bool:
  match k:
    case S.AStove{}:
      False{}
    case S.AnEnd{o}:
      False{}
    case S.ALink{o}:
      False{}
    case S.ASlab{}:
      True{}
    case S.AClaw{i}:
      Bool.not(is_ore(i))
    case S.AGate{}:
      True{}
    case S.ABare{}:
      True{}
    case S.AStill{}:
      True{}

def not_ore(b: Bool, +h: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(h))
    case False{}:
      {==}

"""
for g,v,X,con,R,val,ty,nm,rd,st in KI:
    o+=f"def no_{g}(k: S.Role, +h: M.Yes(quiet(k))) -> {{{g}(k) == False{{}} : Bool}}:\n  match k:\n"
    for c in RO:
        if c.startswith("AClaw"): v_="not_ore(is_ore(i), h)" if g=="arms" else "{==}"
        elif c.startswith(R): v_=f"Empty.absurd({{True{{}} == False{{}} : Bool}}, A.false_true(h))"
        else: v_="{==}"
        o+=f"    case S.{c}:\n      {v_}\n"
    o+="\n"
GET="{S.get(zs, i) == Some{%s} : Maybe<&2, S.Spot>}"
o+="""# ---- What a change of one block does ----

def four(+a: +List<N.Dish>, +b: +List<N.Tank>, +c: +List<N.Tank>, +d: +List<N.Crane>, +a2: +List<N.Dish>, +b2: +List<N.Tank>, +c2: +List<N.Tank>, +d2: +List<N.Crane>, +e1: {a == a2 : +List<N.Dish>}, +e2: {b == b2 : +List<N.Tank>}, +e3: {c == c2 : +List<N.Tank>}, +e4: {d == d2 : +List<N.Crane>}) ->
    {N.Nums{a, b, c, d} == N.Nums{a2, b2, c2, d2} : N.Nums}:
  %e1 : {N.Nums{a, b, c, d} == N.Nums{_, b2, c2, d2} : N.Nums}
  %e2 : {N.Nums{a, b, c, d} == N.Nums{a, _, c2, d2} : N.Nums}
  %e3 : {N.Nums{a, b, c, d} == N.Nums{a, b, _, d2} : N.Nums}
  %e4 : {N.Nums{a, b, c, d} == N.Nums{a, b, c, _} : N.Nums}
  {==}

"""
for g,v,X,con,R,val,ty,nm,rd,st in KI:
    s0=f"S.{con}{{x}}"; s1=f"S.{con}{{y}}"; W=f"S.set(i, {s1}, zs)"
    ex=", +ox: {is_ore(S.c_item(x)) == True{} : Bool}, +oy: {is_ore(S.c_item(y)) == True{} : Bool}" if g=="arms" else ""
    pf=("ox","oy") if g=="arms" else ("{==}","{==}")
    parts=[f"pick_set(~{X}, ~{g}, ~{v}, zs, i, {s0}, {s1}, h, {pf[0]}, {pf[1]})" if g2==g else f"pick_past(~{X2}, ~{g2}, ~{v2}, zs, i, {s0}, {s1}, h, {{==}}, {{==}})" for g2,v2,X2,*_ in KI]
    tgt=[f"List.set(&2, {X}, n_{g}(zs), rank(~{g}, S.kinds(zs), i), {val}(y))" if g2==g else f"n_{g2}(zs)" for g2,*_ in KI]
    o+=f"def nums_{nm}(+zs: +List<S.Spot>, +i: Nat, +x: {ty}, +y: {ty}, +h: {GET%s0}{ex}) -> {{nums({W}) == N.{st}(rank(~{g}, S.kinds(zs), i), {val}(y), nums(zs)) : N.Nums}}:\n"
    o+=f"  four(n_stoves({W}), n_ends({W}), n_links({W}), n_arms({W}), {', '.join(tgt)},\n    "+",\n    ".join(parts)+")\n\n"
W="S.set(i, s, zs)"
o+=f"def nums_quiet(+zs: +List<S.Spot>, +i: Nat, +s0: S.Spot, +s: S.Spot, +h: {GET%'s0'}, +q0: M.Yes(quiet(S.kind(s0))), +q: M.Yes(quiet(S.kind(s)))) -> {{nums({W}) == nums(zs) : N.Nums}}:\n"
o+=f"  four(n_stoves({W}), n_ends({W}), n_links({W}), n_arms({W}), n_stoves(zs), n_ends(zs), n_links(zs), n_arms(zs),\n    "
o+=",\n    ".join(f"pick_past(~{X}, ~{g}, ~{v}, zs, i, s0, s, h, no_{g}(S.kind(s0), q0), no_{g}(S.kind(s), q))" for g,v,X,*_ in KI)+")\n\n"
o+="# Flips of the gates don't show.\n"
for g,v,X,con,R,val,ty,nm,rd,st in KI:
    C=lambda s,r:f"cons_if(~{X}, {g}(S.kind({s})), {v}({s}), {r})"
    o+=f"def flip_{g}(x: S.Spot, y: S.Spot, +r: +List<{X}>, +h: S.Same(x, y)) -> {{{C('x','r')} == {C('y','r')} : +List<{X}>}}:\n  match x:\n"
    for c in SP:
        cc=c.replace('{x}','{+x}').replace('{f}','{+f}').replace('{nap}','{+nap}')
        if "Gate" in c:
            o+=f"    case S.{cc}:\n      flip2_{g}(y, r, h)\n"
        else:
            o+=f"    case S.{cc}:\n      Equal.cong(S.Spot, +List<{X}>, u => {C('u','r')}, S.{c}, y, h)\n"
    o=o.replace(f"def flip_{g}(",f"def flip2_{g}(+y: S.Spot, +r: +List<{X}>, +h: {{S.AGate{{}} == S.kind(y) : S.Role}}) -> {{r == {C('y','r')} : +List<{X}>}}:\n  %h : {{r == cons_if(~{X}, {g}(_), {v}(y), r) : +List<{X}>}}\n  {{==}}\n\ndef flip_{g}(",1)
    o+=f"""
def flat2_{g}(+x: S.Spot, +y: S.Spot, +r: +List<S.Spot>, +q: +List<S.Spot>, h: M.Both(S.Same(x, y), S.Flat(r, q)), more: @u:S.Flat(r, q) -> {{n_{g}(r) == n_{g}(q) : +List<{X}>}}) -> {{n_{g}(Con{{x, r}}) == n_{g}(Con{{y, q}}) : +List<{X}>}}:
  (a, b) = h
  Equal.trans(+List<{X}>, {C('x',f'n_{g}(r)')}, {C('y',f'n_{g}(r)')}, {C('y',f'n_{g}(q)')}, flip_{g}(x, y, n_{g}(r), a),
    Equal.cong(+List<{X}>, +List<{X}>, u => {C('y','u')}, n_{g}(r), n_{g}(q), more(b)))

def flat_{g}(zs: +List<S.Spot>, ys: +List<S.Spot>, h: S.Flat(zs, ys)) -> {{n_{g}(zs) == n_{g}(ys) : +List<{X}>}}:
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
o+="""def nums_flat(+zs: +List<S.Spot>, +ys: +List<S.Spot>, +h: S.Flat(zs, ys)) -> {nums(zs) == nums(ys) : N.Nums}:
  four(n_stoves(zs), n_ends(zs), n_links(zs), n_arms(zs), n_stoves(ys), n_ends(ys), n_links(ys), n_arms(ys), flat_stoves(zs, ys, h), flat_ends(zs, ys, h), flat_links(zs, ys, h), flat_arms(zs, ys, h))

# ---- Read off ----

"""
for nm,X in (("dish","Dish"),("tank","Tank"),("crane","Crane")):
    o+=f"""def or_{nm}(m: Maybe<&2, N.{X}>) -> N.{X}:
  match m:
    case Some{{x}}:
      x
    case None{{}}:
      {D['N.'+X]}

def nth_{nm}(xs: +List<N.{X}>, i: Nat, +y: N.{X}, +h: {{List.get(&2, N.{X}, xs, i) == Some{{y}} : Maybe<&2, N.{X}>}}) -> {{N.{nm}(xs, i) == y : N.{X}}}:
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
for g,v,X,con,R,val,ty,nm,rd,st in KI:
    ex=", +ox: {is_ore(S.c_item(x)) == True{} : Bool}" if nm=="arm" else ""
    o+=f"def see_{nm}(+zs: +List<S.Spot>, +i: Nat, +x: {ty}, +h: {GET%('S.'+con+'{x}')}{ex}) -> {{N.{rd}(n_{g}(zs), rank(~{g}, S.kinds(zs), i)) == {val}(x) : {X}}}:\n  nth_{rd}(n_{g}(zs), rank(~{g}, S.kinds(zs), i), {val}(x), pick_get(~{X}, ~{g}, ~{v}, zs, i, S.{con}{{x}}, h, {'ox' if nm=='arm' else '{==}'}))\n\n"
open(p,'w').write(o.rstrip()+"\n")
