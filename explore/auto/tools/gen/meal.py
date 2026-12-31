src=open('/tmp/gen/melt.py').read()
imp=src[src.index("import Base"):src.index("# The whole update of a smelter")].replace("import ./AutoMoves","").replace("import ./AutoOpen.bend as Op\n","import ./AutoMelt.bend as Me\nimport ./AutoOpen.bend as Op\n")
H=imp+'''# What the update of a smelter does to the counts, and all of it together.

# ---- One line ----

# d: a step was done.
def Line(+xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +item: M.Item, +m: Nat, +d: Bool) -> Data:
  M.Both(T.Le(Ta.sum(xs, Ta.InLine{item, m}), Nat.add(Ta.sum(zs, Ta.InLine{item, m}), Nat.mul(m, M.ones(d)))), T.Le(Ta.sum(zs, Ta.InLine{item, m}), Ta.sum(xs, Ta.InLine{item, m})))

def line_num(+a: Nat, +b: Nat, +c: Nat, +m: Nat, +v: Nat, +v2: Nat, +d: Nat, +e: {b == a : Nat}, +f: {Nat.add(c, Nat.mul(m, v)) == Nat.add(b, Nat.mul(m, v2)) : Nat}, +up: T.Le(v, Nat.add(v2, d)), +dn: T.Le(v2, v)) -> M.Both(T.Le(a, Nat.add(c, Nat.mul(m, d))), T.Le(c, a)):
  +u = {(%A.mul_add(m, v2, d) : T.Le(Nat.mul(m, v), _)
    A.mul_le_mul_l(m, v, Nat.add(v2, d), up)) : T.Le(Nat.mul(m, v), Nat.add(Nat.mul(m, v2), Nat.mul(m, d)))}
  +l = {A.mul_le_mul_l(m, v2, v, dn) : T.Le(Nat.mul(m, v2), Nat.mul(m, v))}
  +g1 = {A.le_of_eq(Nat.add(c, Nat.mul(m, v)), Nat.add(b, Nat.mul(m, v2)), f) : T.Le(Nat.add(c, Nat.mul(m, v)), Nat.add(b, Nat.mul(m, v2)))}
  +g2 = {A.le_of_eq(Nat.add(b, Nat.mul(m, v2)), Nat.add(c, Nat.mul(m, v)), Equal.sym(Nat, Nat.add(c, Nat.mul(m, v)), Nat.add(b, Nat.mul(m, v2)), f)) : T.Le(Nat.add(b, Nat.mul(m, v2)), Nat.add(c, Nat.mul(m, v)))}
  +ea = {A.le_of_eq(b, a, e) : T.Le(b, a)}
  +eb = {A.le_of_eq(a, b, Equal.sym(Nat, b, a, e)) : T.Le(a, b)}
  (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{5n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{0n}, T.V{1n}}], [a, b, c, Nat.mul(m, v), Nat.mul(m, v2), Nat.mul(m, d)], (u, (g2, (eb, Unit{}))), {==}),
    T.lin(T.Claim{T.V{2n}, T.V{0n}}, [T.Claim{T.V{4n}, T.V{3n}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{1n}, T.V{0n}}], [a, b, c, Nat.mul(m, v), Nat.mul(m, v2), Nat.mul(m, d)], (l, (g1, (ea, Unit{}))), {==}))

# ---- All counts ----

def Eaten(+t: M.Timing, +m: Nat, +ready: Bool, +coal: Nat, +sand: Nat, +xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +d: Bool) -> Data:
  M.Both(M.Both(Line(xs, zs, M.Coal{}, m, d), Line(xs, zs, M.Sand{}, m, d)), M.Both(M.Both({Ta.sum(xs, Ta.Yet{}) == 1n+Ta.sum(zs, Ta.Yet{}) : Nat}, {Ta.sum(zs, Ta.Did{}) == Nat.add(Ta.sum(xs, Ta.Did{}), M.ones(d)) : Nat}),
    M.Both(Bk.Honest(t, Nat.add(Ta.sum(xs, Ta.Worth{}), M.ones(d)), Ta.sum(zs, Ta.Worth{})), St.OneOf({d == True{} : Bool}, St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n)))))))

def yet_num(+a: Nat, +b: Nat, +c: Nat, +e: {b == a : Nat}, +f: {Nat.add(c, 1n) == Nat.add(b, 0n) : Nat}) -> {a == 1n+c : Nat}:
  Equal.trans(Nat, a, b, 1n+c, Equal.sym(Nat, b, a, e), Equal.trans(Nat, b, Nat.add(b, 0n), 1n+c, Equal.sym(Nat, Nat.add(b, 0n), b, A.add_zero(b)),
    Equal.trans(Nat, Nat.add(b, 0n), Nat.add(c, 1n), 1n+c, Equal.sym(Nat, Nat.add(c, 1n), Nat.add(b, 0n), f), A.add_comm(c, 1n))))

def did_num(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {b == a : Nat}, +f: {Nat.add(c, 0n) == Nat.add(b, d) : Nat}) -> {c == Nat.add(a, d) : Nat}:
  %e : {c == Nat.add(_, d) : Nat}
  Equal.trans(Nat, c, Nat.add(c, 0n), Nat.add(b, d), Equal.sym(Nat, Nat.add(c, 0n), c, A.add_zero(c)), f)

def worth_num(t: M.Timing, +a: Nat, +b: Nat, +c: Nat, +k: Nat, +v: Nat, +v2: Nat, +d: Nat, +e: {b == Nat.add(a, k) : Nat}, +f: {Nat.add(c, v) == Nat.add(b, v2) : Nat}, +h: Bk.Honest(t, Nat.add(d, v), Nat.add(v2, k))) -> Bk.Honest(t, Nat.add(a, d), c):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.Plus{T.V{6n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{3n}}}], [a, b, c, k, v, v2, d],
        (A.le_of_eq(Nat.add(a, k), b, Equal.sym(Nat, b, Nat.add(a, k), e)), (A.le_of_eq(Nat.add(b, v2), Nat.add(c, v), Equal.sym(Nat, Nat.add(c, v), Nat.add(b, v2), f)), (h, Unit{}))), {==})

def Fine(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +a: Nat, +s: Nat, +m2: Nat, +steps2: Nat, +rest2: Nat, +n: Nat, +d: Bool) -> Data:
  M.Both(M.Both(T.Le(Ta.held(M.Coal{}, coal, sand, rest), Nat.add(Ta.held(M.Coal{}, a, s, rest2), M.ones(d))), T.Le(Ta.held(M.Coal{}, a, s, rest2), Ta.held(M.Coal{}, coal, sand, rest))),
    M.Both(M.Both(T.Le(Ta.held(M.Sand{}, coal, sand, rest), Nat.add(Ta.held(M.Sand{}, a, s, rest2), M.ones(d))), T.Le(Ta.held(M.Sand{}, a, s, rest2), Ta.held(M.Sand{}, coal, sand, rest))),
      Bk.Honest(t, Nat.add(M.ones(d), Nat.add(Nat.mul(40n, made), steps)), Nat.add(Nat.add(Nat.mul(40n, m2), steps2), Nat.mul(40n, n)))))

law eaten_is:
  for +t: M.Timing
  for +m: Nat
  for +ready: Bool
  for +i: Nat
  for +did0: Bool
  for +o: Nat
  for +g: Nat
  for +coal: Nat
  for +sand: Nat
  for +made: Nat
  for +steps: Nat
  for +rest: Nat
  for +a: Nat
  for +s: Nat
  for +m2: Nat
  for +steps2: Nat
  for +rest2: Nat
  for +n: Nat
  for +d: Bool
  for +xs: +List<Sp.Spot>
  for +ys: +List<Sp.Spot>
  for +get: {List.get(&2, Sp.Spot, ys, i) == Some{X0} : Maybe<&2, Sp.Spot>}
  for +old: {did0 == False{} : Bool}
  for +sum: {Co.five(ys, M.Coal{}, m) == Co.more_worth(Nat.mul(40n, n), Co.five(xs, M.Coal{}, m)) : Co.Five}
  for fine: Fine(t, coal, sand, made, steps, rest, a, s, m2, steps2, rest2, n, d)
  for stall: St.OneOf({d == True{} : Bool}, St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n))))
  Eaten(t, m, ready, coal, sand, xs, List.set(&2, Sp.Spot, ys, i, Y0), d)

def eaten_is(t, m, ready, i, did0, o, g, coal, sand, made, steps, rest, a, s, m2, steps2, rest2, n, d, xs, ys, get, old, sum, fine, stall):
  +x = {X0 : Sp.Spot}
  +y = {Y0 : Sp.Spot}
  +get2 = {get : {List.get(&2, Sp.Spot, ys, i) == Some{x} : Maybe<&2, Sp.Spot>}}
  +zs = {List.set(&2, Sp.Spot, ys, i, y) : +List<Sp.Spot>}
  +q = {Co.five(ys, M.Coal{}, m) : Co.Five}
  +r = {Co.more_worth(Nat.mul(40n, n), Co.five(xs, M.Coal{}, m)) : Co.Five}
  eaten_go(t, m, ready, coal, sand, xs, zs, d, stall,
    lines_of(m, i, coal, sand, rest, a, s, rest2, x, y, d, xs, ys, Ta.sum_set(ys, i, Ta.InLine{M.Coal{}, m}, x, y, get2), Ta.sum_set(ys, i, Ta.InLine{M.Sand{}, m}, x, y, get2),
      Equal.cong(Co.Five, Nat, k => Fw.c_here(k), q, r, sum), Equal.cong(Co.Five, Nat, k => Fw.c_other(k), q, r, sum), LINES),
    yet_num(Ta.sum(xs, Ta.Yet{}), Ta.sum(ys, Ta.Yet{}), Ta.sum(zs, Ta.Yet{}), Equal.cong(Co.Five, Nat, k => Fw.c_yet(k), q, r, sum), Ta.sum_set(ys, i, Ta.Yet{}, x, y, get2)),
    did_num(Ta.sum(xs, Ta.Did{}), Ta.sum(ys, Ta.Did{}), Ta.sum(zs, Ta.Did{}), M.ones(d), Equal.cong(Co.Five, Nat, k => Fw.c_did(k), q, r, sum),
      (%old : {Nat.add(Ta.sum(zs, Ta.Did{}), M.ones(_)) == Nat.add(Ta.sum(ys, Ta.Did{}), M.ones(d)) : Nat}
        Ta.sum_set(ys, i, Ta.Did{}, x, y, get2))),
    worth_num(t, Ta.sum(xs, Ta.Worth{}), Ta.sum(ys, Ta.Worth{}), Ta.sum(zs, Ta.Worth{}), Nat.mul(40n, n), Nat.add(Nat.mul(40n, made), steps), Nat.add(Nat.mul(40n, m2), steps2), M.ones(d), Equal.cong(Co.Five, Nat, k => Fw.c_worth(k), q, r, sum), Ta.sum_set(ys, i, Ta.Worth{}, x, y, get2), HON))
'''
F="Fine(t, coal, sand, made, steps, rest, a, s, m2, steps2, rest2, n, d)"
H=H.replace("law eaten_is:",'''def fine_coal(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +a: Nat, +s: Nat, +m2: Nat, +steps2: Nat, +rest2: Nat, +n: Nat, +d: Bool, h: F) ->
    M.Both(T.Le(Ta.held(M.Coal{}, coal, sand, rest), Nat.add(Ta.held(M.Coal{}, a, s, rest2), M.ones(d))), T.Le(Ta.held(M.Coal{}, a, s, rest2), Ta.held(M.Coal{}, coal, sand, rest))):
  (c, r) = h
  c

def fine_sand(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +a: Nat, +s: Nat, +m2: Nat, +steps2: Nat, +rest2: Nat, +n: Nat, +d: Bool, h: F) ->
    M.Both(T.Le(Ta.held(M.Sand{}, coal, sand, rest), Nat.add(Ta.held(M.Sand{}, a, s, rest2), M.ones(d))), T.Le(Ta.held(M.Sand{}, a, s, rest2), Ta.held(M.Sand{}, coal, sand, rest))):
  (c, r) = h
  (b, e) = r
  b

def fine_worth(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +a: Nat, +s: Nat, +m2: Nat, +steps2: Nat, +rest2: Nat, +n: Nat, +d: Bool, h: F) ->
    Bk.Honest(t, Nat.add(M.ones(d), Nat.add(Nat.mul(40n, made), steps)), Nat.add(Nat.add(Nat.mul(40n, m2), steps2), Nat.mul(40n, n))):
  (c, r) = h
  (b, e) = r
  e

def line_of(+a: Nat, +b: Nat, +c: Nat, +m: Nat, +v: Nat, +v2: Nat, +d: Nat, +e: {b == a : Nat}, +f: {Nat.add(c, Nat.mul(m, v)) == Nat.add(b, Nat.mul(m, v2)) : Nat}, h: M.Both(T.Le(v, Nat.add(v2, d)), T.Le(v2, v))) -> M.Both(T.Le(a, Nat.add(c, Nat.mul(m, d))), T.Le(c, a)):
  (+u, l) = h
  line_num(a, b, c, m, v, v2, d, e, f, u, l)

law eaten_is:'''.replace("h: F)","h: "+F+")"))
HP="t, coal, sand, made, steps, rest, a, s, m2, steps2, rest2, n, d, fine"
i=H.index("  eaten_go(t, m"); j=H.index("    yet_num(Ta.sum(xs, Ta.Yet{}), Ta")
def ln(it,sel,f): return f"line_of(Ta.sum(xs, Ta.InLine{{{it}, m}}), Ta.sum(ys, Ta.InLine{{{it}, m}}), Ta.sum(zs, Ta.InLine{{{it}, m}}), m, Ta.held({it}, coal, sand, rest), Ta.held({it}, a, s, rest2), M.ones(d), Equal.cong(Co.Five, Nat, k => Fw.{sel}(k), q, r, sum), Ta.sum_set(ys, i, Ta.InLine{{{it}, m}}, x, y, get2), {f}({HP}))"
H=H[:i]+f"  (({ln('M.Coal{}','c_here','fine_coal')},\n      {ln('M.Sand{}','c_other','fine_sand')}), ((\n"+H[j:]
H=H.replace("Ta.sum_set(ys, i, Ta.Yet{}, x, y, get2)),\n    did_num","Ta.sum_set(ys, i, Ta.Yet{}, x, y, get2)),\n    did_num").replace("        Ta.sum_set(ys, i, Ta.Did{}, x, y, get2))),\n    worth_num","        Ta.sum_set(ys, i, Ta.Did{}, x, y, get2)))), (\n    worth_num")
H=H.replace("get2), HON))",f"get2), fine_worth({HP})), stall)))").replace("for fine:","for +fine:")
H=H.replace("X0","Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}").replace("Y0","Sp.Melt{False{}, d, o, g, a, s, m2, steps2, rest2}")
open('/home/user/mindustry-wiki/model/AutoMeal.bend','w').write(H)
