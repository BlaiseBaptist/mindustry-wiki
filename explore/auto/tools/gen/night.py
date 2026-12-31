import sys; sys.path.insert(0,'/tmp/gen')
from feed import imports, EX
from wake import RL, PR, RN
import itertools
SEL=[("InLine{+it, +mm}","Ta.InLine{it, mm}"),("Worth{}","Ta.Worth{}"),("Pot{+b}","Ta.Pot{b}"),("Own{+b}","Ta.Own{b}"),("Yet{}","Ta.Yet{}"),("Did{}","Ta.Did{}"),("Adds{+b}","Ta.Adds{b}"),("Waits{+b}","Ta.Waits{b}")]
SP5=[("Melt","fresh did out g coal sand made steps rest"),("Head","fresh item quick due h"),("Drain","fresh quick side due s"),("Idle","fresh"),("Rest","")]
def sp(k,f,plus): return f"Sp.{k}{{"+", ".join(("+" if plus else "")+x for x in f.split())+"}"
def cases(lhs,rhs,proof=lambda k:"{==}",extra=""):
    out=""
    for k,f in SP5: out+=f"    case {sp(k,f,1)}{extra}:\n      {proof(k)}\n"
    return out
KEEP=["Ta.InLine{it, mm}","Ta.Worth{}","Ta.Pot{b}","Ta.Own{b}"]
def val_law(name,args,a,b):
    return f'''def {name}_one(x: Sp.Spot, +n: Bool{args}) -> {{Ta.val({a}, Wa.wake_spot(x, n)) == {b("x")} : Nat}}:
  match x:
{cases(0,0)}
def {name}(xs: +List<Sp.Spot>, +cs: +List<B.Cell>{args}) -> {{Ta.sum(Wa.wake_all(xs, cs), {a}) == {b("xs").replace("Ta.val","Ta.sum").replace("(xs, ","(") if False else ""}@@ : Nat}}:
'''
def law(name,args,call,a,vb,sb,nil="{==}"):
    return f'''def {name}_one(x: Sp.Spot, +n: Bool{args}) -> {{Ta.val({a}, Wa.wake_spot(x, n)) == {vb} : Nat}}:
  match x:
{cases(0,0)}
def {name}(xs: +List<Sp.Spot>, +cs: +List<B.Cell>{args}) -> {{Ta.sum(Wa.wake_all(xs, cs), {a}) == {sb("xs")} : Nat}}:
  match xs:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +r}}:
      two(Ta.val({a}, Wa.wake_spot(x, Wa.nap_head(cs))), {vb}, Ta.sum(Wa.wake_all(r, Wa.after_head(cs)), {a}), {sb("r")}, {name}_one(x, Wa.nap_head(cs){call}), {name}(r, Wa.after_head(cs){call}))

'''
K="+it: M.Item, +mm: Nat"
H='''# From one tick to the next: what the print holds stays, no smelter has worked
# yet, and the outlets' debts stay bounded.

def two(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: {a == b : Nat}, +y: {c == d : Nat}) -> {Nat.add(a, c) == Nat.add(b, d) : Nat}:
  Equal.trans(Nat, Nat.add(a, c), Nat.add(b, c), Nat.add(b, d), Equal.cong(Nat, Nat, z => Nat.add(z, c), a, b, x), Equal.cong(Nat, Nat, z => Nat.add(b, z), c, d, y))

# ---- What the print holds ----

'''
H+=law("line_wake",", +it: M.Item, +mm: Nat",", it, mm","Ta.InLine{it, mm}","Ta.val(Ta.InLine{it, mm}, x)",lambda l:f"Ta.sum({l}, Ta.InLine{{it, mm}})")
H+=law("worth_wake","","","Ta.Worth{}","Ta.val(Ta.Worth{}, x)",lambda l:f"Ta.sum({l}, Ta.Worth{{}})")
H+=law("pot_wake",", +b: Nat",", b","Ta.Pot{b}","Ta.val(Ta.Pot{b}, x)",lambda l:f"Ta.sum({l}, Ta.Pot{{b}})")
H+=law("adds_wake",", +b: Nat",", b","Ta.Adds{b}","Ta.val(Ta.Own{b}, x)",lambda l:f"Ta.sum({l}, Ta.Own{{b}})")
H+=law("yet_wake","","","Ta.Yet{}","M.ones(Pl.is_melt(Some{Pl.kind(x)}))",lambda l:f"Ca.melts(Pl.kinds_of({l}))")
H+=law("did_wake","","","Ta.Did{}","0n",lambda l:"0n")
H+='''def when_nil(q: Bool) -> {Ta.when(q, 0n) == 0n : Nat}:
  match q:
    case True{}:
      {==}
    case False{}:
      {==}

'''
w=law("waits_wake",", +b: Nat",", b","Ta.Waits{b}","0n",lambda l:"0n")
w=w.replace("made, +steps, +rest}:\n      {==}","made, +steps, +rest}:\n      when_nil(Nat.is_eq(out, b))")
H+=w
H+=f'''def own_one(x: Sp.Spot, +b: Nat) -> {{Ta.val(Ta.Own{{b}}, Pl.kind(x)) == Ta.val(Ta.Own{{b}}, x) : Nat}}:
  match x:
{cases(0,0)}
def own_kinds(xs: +List<Sp.Spot>, +b: Nat) -> {{Ta.sum(Pl.kinds_of(xs), Ta.Own{{b}}) == Ta.sum(xs, Ta.Own{{b}}) : Nat}}:
  match xs:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +r}}:
      two(Ta.val(Ta.Own{{b}}, Pl.kind(x)), Ta.val(Ta.Own{{b}}, x), Ta.sum(Pl.kinds_of(r), Ta.Own{{b}}), Ta.sum(r, Ta.Own{{b}}), own_one(x, b), own_kinds(r, b))

def kind_wake(x: Sp.Spot, +n: Bool) -> {{Pl.kind(Wa.wake_spot(x, n)) == Pl.kind(x) : Sp.Spot}}:
  match x:
{cases(0,0)}
def kinds_wake(xs: +List<Sp.Spot>, +cs: +List<B.Cell>) -> {{Pl.kinds_of(Wa.wake_all(xs, cs)) == Pl.kinds_of(xs) : +List<Sp.Spot>}}:
  match xs:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +r}}:
      Equal.trans(+List<Sp.Spot>, Pl.kind(Wa.wake_spot(x, Wa.nap_head(cs))) <> Pl.kinds_of(Wa.wake_all(r, Wa.after_head(cs))), Pl.kind(x) <> Pl.kinds_of(Wa.wake_all(r, Wa.after_head(cs))), Pl.kind(x) <> Pl.kinds_of(r),
        Equal.cong(Sp.Spot, +List<Sp.Spot>, y => y <> Pl.kinds_of(Wa.wake_all(r, Wa.after_head(cs))), Pl.kind(Wa.wake_spot(x, Wa.nap_head(cs))), Pl.kind(x), kind_wake(x, Wa.nap_head(cs))),
        Equal.cong(+List<Sp.Spot>, +List<Sp.Spot>, y => Pl.kind(x) <> y, Pl.kinds_of(Wa.wake_all(r, Wa.after_head(cs))), Pl.kinds_of(r), kinds_wake(r, Wa.after_head(cs))))

# ---- An outlet's clock ----

# s ran on: down by one, or from none to at most four.
def Lagged(+s: Nat, +s2: Nat) -> Data:
  St.OneOf({{s == 1n+s2 : Nat}}, M.Both({{s == 0n : Nat}}, T.Le(s2, 4n)))

def lag_is(s: Nat) -> Lagged(s, Wa.lag(s)):
  match s:
    case 0n:
      Inr{{({{==}}, {{==}})}}
    case 1n++k:
      Inl{{{{==}}}}

def lag_one(x: Sp.Spot, +n: Bool) -> Lagged(Ta.s_of(Some{{x}}), Ta.s_of(Some{{Wa.wake_spot(x, n)}})):
  match x:
{cases(0,0,lambda k:"lag_is(s)" if k=="Drain" else "Inr{({==}, {==})}")}
def lag_at(xs: +List<Sp.Spot>, +cs: +List<B.Cell>, b: Nat) -> Lagged(Ta.open_in(xs, b), Ta.open_in(Wa.wake_all(xs, cs), b)):
  match xs b:
    case Nil{{}} j:
      Inr{{({{==}}, {{==}})}}
    case Con{{+x, +r}} 0n:
      lag_one(x, Wa.nap_head(cs))
    case Con{{+x, +r}} 1n++j:
      lag_at(r, Wa.after_head(cs), j)

# ---- Smelters without silicon that waits hold less than one each ----

def no_left(a: Nat, +b: Nat, h: {{Nat.add(a, b) == 0n : Nat}}) -> {{a == 0n : Nat}}:
  match a:
    case 0n:
      {{==}}
    case 1n++x:
      Empty.absurd({{1n+x == 0n : Nat}}, A.false_true(A.le_of_eq(1n+Nat.add(x, b), 0n, h)))

def no_right(a: Nat, +b: Nat, h: {{Nat.add(a, b) == 0n : Nat}}) -> {{b == 0n : Nat}}:
  match a:
    case 0n:
      h
    case 1n++x:
      Empty.absurd({{b == 0n : Nat}}, A.false_true(A.le_of_eq(1n+Nat.add(x, b), 0n, h)))

def pot_go(q: Bool, +g: Nat, +made: Nat, +steps: Nat, +rest: Nat, +su: {{Nat.add(steps, rest) == 39n : Nat}}, +no: {{Ta.when(q, made) == 0n : Nat}}) -> T.Le(Ta.when(q, Ta.pot(g, made, steps)), Nat.mul(Ta.when(q, Nat.mul(5n, g)), 39n)):
  match q:
    case True{{}}:
      A.mul_le_mul_l(Nat.mul(5n, g), Nat.add(Nat.mul(40n, made), steps), 39n, (%Equal.sym(Nat, made, 0n, no) : T.Le(Nat.add(Nat.mul(40n, _), steps), 39n)
        %su : T.Le(steps, _)
        A.le_add_r(steps, rest)))
    case False{{}}:
      {{==}}

def zero_low(+n: Nat) -> T.Le(0n, n):
  A.zero_le(n)

def pot_melt(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +did: Bool, +out: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +b: Nat, +no: {{Ta.when(Nat.is_eq(out, b), made) == 0n : Nat}}, h: Sp.Melts(r, p, c, c0, False{{}}, did, coal, sand, made, steps, rest)) ->
    T.Le(Ta.when(Nat.is_eq(out, b), Ta.pot(g, made, steps)), Nat.mul(Ta.when(Nat.is_eq(out, b), Nat.mul(5n, g)), 39n)):
  (a, h1) = h
  (d, h2) = h1
  (f, h3) = h2
  (i, h4) = h3
  (su, j) = h4
  pot_go(Nat.is_eq(out, b), g, made, steps, rest, su, no)

def pot_one(x: Sp.Spot, +r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +b: Nat, +fr: {{Sp.fresh_of(x) == False{{}} : Bool}}, +fit: Sp.Fit(r, p, x, c, c0), +no: {{Ta.val(Ta.Waits{{b}}, x) == 0n : Nat}}) -> T.Le(Ta.val(Ta.Pot{{b}}, x), Nat.mul(Ta.val(Ta.Own{{b}}, x), 39n)):
  match x:
    case Sp.Melt{{True{{}}, +did, +out, +g, +coal, +sand, +made, +steps, +rest}}:
      Empty.absurd(T.Le(Ta.when(Nat.is_eq(out, b), Ta.pot(g, made, steps)), Nat.mul(Ta.when(Nat.is_eq(out, b), Nat.mul(5n, g)), 39n)), A.true_false(fr))
    case Sp.Melt{{False{{}}, +did, +out, +g, +coal, +sand, +made, +steps, +rest}}:
      pot_melt(r, p, c, c0, did, out, g, coal, sand, made, steps, rest, b, no, fit)
{cases(0,0).split("    case Sp.Head")[1].join(["    case Sp.Head",""])}
def spot_ready(+k: Nat, +x: Sp.Spot, +c: B.Cell, +done: +List<Nat>, q: Sp.Queue(k, x, c, Nil{{}}, done)) -> {{Sp.fresh_of(x) == False{{}} : Bool}}:
  (a, q1) = q
  Wa.not_fresh(Sp.fresh_of(x), a)

def add_low(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: T.Le(a, Nat.mul(c, 39n)), +y: T.Le(b, Nat.mul(d, 39n))) -> T.Le(Nat.add(a, b), Nat.mul(Nat.add(c, d), 39n)):
  %Equal.sym(Nat, Nat.mul(Nat.add(c, d), 39n), Nat.add(Nat.mul(c, 39n), Nat.mul(d, 39n)), A.add_mul(c, d, 39n)) : T.Le(Nat.add(a, b), _)
  A.add_le_add(a, Nat.mul(c, 39n), b, Nat.mul(d, 39n), x, y)

def pot_low(parts: +List<B.Part>, xs: +List<Sp.Spot>, cells: +List<B.Cell>, olds: +List<B.Cell>, +r: Sp.Rule, +done: +List<Nat>, +k: Nat, +b: Nat, +h: Sp.Good(parts, xs, cells, olds, r, Nil{{}}, done, k), +no: {{Ta.sum(xs, Ta.Waits{{b}}) == 0n : Nat}}) ->
    T.Le(Ta.sum(xs, Ta.Pot{{b}}), Nat.mul(Ta.sum(xs, Ta.Own{{b}}), 39n)):
  match parts xs cells olds:
    case Nil{{}} Nil{{}} Nil{{}} Nil{{}}:
      {{==}}
    case Con{{+p, +ps}} Con{{+x, +xr}} Con{{+c, +cs}} Con{{+c0, +os}}:
      (hd, tl) = h
      (fit, q) = hd
      add_low(Ta.val(Ta.Pot{{b}}, x), Ta.sum(xr, Ta.Pot{{b}}), Ta.val(Ta.Own{{b}}, x), Ta.sum(xr, Ta.Own{{b}}), pot_one(x, r, p, c, c0, b, spot_ready(k, x, c, done, q), fit, no_left(Ta.val(Ta.Waits{{b}}, x), Ta.sum(xr, Ta.Waits{{b}}), no)),
        pot_low(ps, xr, cs, os, r, done, 1n+k, b, tl, no_right(Ta.val(Ta.Waits{{b}}, x), Ta.sum(xr, Ta.Waits{{b}}), no)))
@@MIX@@
# ---- The outlets ----

# What is checked of a plan: the smelters of each outlet give at most 40 a craft.
def Few(bs: +List<Nat>, +xs: +List<Sp.Spot>) -> Data:
  match bs:
    case Nil{{}}:
      Unit
    case Con{{+b, r}}:
      M.Both(T.Le(Ta.sum(xs, Ta.Own{{b}}), 40n), Few(r, xs))

def debt_new(+pot: Nat, +own: Nat, +adds: Nat, +s: Nat, +s2: Nat, +waits: Nat, +few: T.Le(own, 40n), +old: T.Le(Nat.add(Nat.add(pot, adds), Nat.mul(40n, s)), Nat.add(1760n, 0n)), +low: M.Low(pot, own, waits), lg: Lagged(s, s2), wa: St.OneOf(T.Le(1n, s), {{waits == 0n : Nat}})) ->
    T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)):
  match lg wa:
    case Inl{{+x}} z:
      T.lin(T.Claim{{T.Plus{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.Times{{40n, T.V{{3n}}}}}}, T.K{{1760n}}}}, [T.Claim{{T.Plus{{T.Plus{{T.V{{0n}}, T.V{{2n}}}}, T.Times{{40n, T.Plus{{T.K{{1n}}, T.V{{3n}}}}}}}}, T.K{{1760n}}}}, T.Claim{{T.V{{1n}}, T.K{{40n}}}}], [pot, own, adds, s2], ((%x : T.Le(Nat.add(Nat.add(pot, adds), Nat.mul(40n, _)), 1760n)
        old), (few, Unit{{}})), {{==}})
    case Inr{{x}} z:
      debt_rest(pot, own, adds, s, s2, waits, few, x, z, low)
'''
H=H.replace(", +low: M.Low(pot, own, waits)","").replace("lg: Lagged(s, s2), wa: St.OneOf(T.Le(1n, s), {waits == 0n : Nat}))","lg: Lagged(s, s2), wa: St.OneOf(T.Le(1n, s), {waits == 0n : Nat}), low: @+z:{waits == 0n : Nat} -> T.Le(pot, Nat.mul(own, 39n)))")
i=H.index("def debt_new("); 
H=H[:i]+'''def debt_zero(+pot: Nat, +own: Nat, +s2: Nat, +few: T.Le(own, 40n), +low: T.Le(pot, Nat.mul(own, 39n)), +u: T.Le(s2, 4n)) -> T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)):
  +m = {A.mul_le_mul_r(own, 40n, 39n, few) : T.Le(Nat.mul(own, 39n), 1560n)}
  +n = {A.mul_le_mul_l(40n, s2, 4n, u) : T.Le(Nat.mul(40n, s2), 160n)}
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.K{1760n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.K{1560n}}, T.Claim{T.V{1n}, T.K{40n}}, T.Claim{T.V{3n}, T.K{160n}}], [pot, own, Nat.mul(own, 39n), Nat.mul(40n, s2)], (low, (m, (few, (n, Unit{})))), {==})

def debt_rest(+pot: Nat, +own: Nat, +adds: Nat, +s: Nat, +s2: Nat, +waits: Nat, +few: T.Le(own, 40n), x: M.Both({s == 0n : Nat}, T.Le(s2, 4n)), wa: St.OneOf(T.Le(1n, s), {waits == 0n : Nat}), low: @+z:{waits == 0n : Nat} -> T.Le(pot, Nat.mul(own, 39n))) -> T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)):
  (+e, u) = x
  match wa:
    case Inl{z}:
      Empty.absurd(T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)), A.false_true((%e : T.Le(1n, _)
        z)))
    case Inr{+z}:
      debt_zero(pot, own, s2, few, low(z), u)

'''+H[i:]
H+='''
def outlet_wake(+parts: +List<B.Part>, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +olds: +List<B.Cell>, +r: Sp.Rule, +done: +List<Nat>, +k: Nat, +b: Nat, +good: Sp.Good(parts, xs, cells, olds, r, Nil{}, done, k), +few: T.Le(Ta.sum(xs, Ta.Own{b}), 40n), h: Ta.Outlet(xs, b, 0n)) -> Ta.Outlet(Wa.wake_all(xs, cells), b, 0n):
  (old, wa) = h
  +ys = {Wa.wake_all(xs, cells) : +List<Sp.Spot>}
  ((%Equal.sym(Nat, Ta.sum(ys, Ta.Pot{b}), Ta.sum(xs, Ta.Pot{b}), pot_wake(xs, cells, b)) : T.Le(Nat.add(Nat.add(_, Ta.sum(ys, Ta.Adds{b})), Nat.mul(40n, Ta.open_in(ys, b))), Nat.add(1760n, 0n))
    %Equal.sym(Nat, Ta.sum(ys, Ta.Adds{b}), Ta.sum(xs, Ta.Own{b}), adds_wake(xs, cells, b)) : T.Le(Nat.add(Nat.add(Ta.sum(xs, Ta.Pot{b}), _), Nat.mul(40n, Ta.open_in(ys, b))), Nat.add(1760n, 0n))
    debt_new(Ta.sum(xs, Ta.Pot{b}), Ta.sum(xs, Ta.Own{b}), Ta.sum(xs, Ta.Adds{b}), Ta.open_in(xs, b), Ta.open_in(ys, b), Ta.sum(xs, Ta.Waits{b}), few, old, lag_at(xs, cells, b), wa, +z => pot_low(parts, xs, cells, olds, r, done, k, b, good, z))), Inr{waits_wake(xs, cells, b)})

def none_when(q: Bool, +xs: +List<Sp.Spot>, +b: Nat, +h: Ta.Outlet(xs, b, Ta.when(q, 0n))) -> Ta.Outlet(xs, b, 0n):
  match q:
    case True{}:
      h
    case False{}:
      h

def when_none(q: Bool, +xs: +List<Sp.Spot>, +b: Nat, +h: Ta.Outlet(xs, b, 0n)) -> Ta.Outlet(xs, b, Ta.when(q, 0n)):
  match q:
    case True{}:
      h
    case False{}:
      h

law outlets_wake:
  for bs: +List<Nat>
  for +parts: +List<B.Part>
  for +xs: +List<Sp.Spot>
  for +cells: +List<B.Cell>
  for +olds: +List<B.Cell>
  for +r: Sp.Rule
  for +done: +List<Nat>
  for +k: Nat
  for +good: Sp.Good(parts, xs, cells, olds, r, Nil{}, done, k)
  for +few: Few(bs, xs)
  for +h: Ta.Outlets(bs, xs, 0n, 0n)
  Ta.Outlets(bs, Wa.wake_all(xs, cells), 0n, 0n)

def outlets_wake(bs, parts, xs, cells, olds, r, done, k, good, few, h):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +br}:
      (f1, f2) = few
      (h1, h2) = h
      (when_none(Nat.is_eq(0n, b), Wa.wake_all(xs, cells), b, outlet_wake(parts, xs, cells, olds, r, done, k, b, good, f1, none_when(Nat.is_eq(0n, b), xs, b, h1))), outlets_wake(br, parts, xs, cells, olds, r, done, k, good, f2, h2))
'''
MIX=""
for t in itertools.product([0,1],repeat=4):
    if len(set(t))==1: continue
    hd=["p","x","c","c0"]; tl=["ps","xr","cs","os"]
    pat=" ".join("Nil{}" if not b else "Con{+%s, +%s}"%(hd[i],tl[i]) for i,b in enumerate(t))
    v="Nil{}" if not t[1] else "x <> xr"
    MIX+=f"    case {pat}:\n      Empty.absurd(T.Le(Ta.sum({v}, Ta.Pot{{b}}), Nat.mul(Ta.sum({v}, Ta.Own{{b}}), 39n)), h)\n"
H=H.replace("@@MIX@@\n",MIX+"\n")
EX3=EX+[f"import ./{f}.bend as {n}" for f,n in [("AutoWake","Wa"),("AutoTally","Ta"),("AutoCaps","Ca")]]
if __name__=="__main__":
    open('/home/user/mindustry-wiki/model/AutoNight.bend','w').write(imports(H,EX3)+H)
