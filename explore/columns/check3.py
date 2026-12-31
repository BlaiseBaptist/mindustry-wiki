"""Writes the parts of model/LastCheck.bend that say what a leaf shows (run once on the version before; kept for the record)."""
import re, sys
f = "model/LastCheck.bend"; s = open(f).read()
def r(a, b, n=1):
    global s
    assert s.count(a) >= 1, a; s = s.replace(a, b, n)
# --- a Bool of the masks that also holds for the one view: text and proof ---
class E:
    def text(self, ms): return self.t.replace("MS", ms)
class Leaf(E):
    def __init__(z, t, p="e", back=None): z.t = t; z.p = p; z.b = back or p
    def up(z, h): return z.p.replace("HH", h) if "HH" in z.p else h
    def down(z, h): return z.b.replace("HH", h) if "HH" in z.b else h
class Bin(E):
    def __init__(z, k, a, b): z.k = k; z.a = a; z.b = b; z.t = f"({a.t} {'&&' if k == 'and' else '||'} {b.t})"
    def go(z, h, way):
        x, y = ("ms", "single(vs)") if way == "up" else ("single(vs)", "ms")
        return f"{z.k}_map({z.a.text(x)}, {z.b.text(x)}, {z.a.text(y)}, {z.b.text(y)}, {h}, e => {getattr(z.a, way)('e')}, e => {getattr(z.b, way)('e')})"
    def up(z, h): return z.go(h, "up")
    def down(z, h): return z.go(h, "down")
class Not(E):
    def __init__(z, a): z.a = a; z.t = f"Bool.not({a.t})"
    def up(z, h): return f"not_more({z.a.text('single(vs)')}, {z.a.text('ms')}, e => {z.a.down('e')}, {h})"
def fold(k, xs):
    return xs[0] if len(xs) == 1 else Bin(k, xs[0], fold(k, xs[1:]))
And = lambda *x: fold("and", x); Or = lambda *x: fold("or", x)
R = ["Game.East{}", "Game.North{}", "Game.West{}", "Game.South{}"]
FIT = "+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms)"
def law(n, args, ex, call, way="up"):
    x, y = ("ms", "single(vs)") if way == "up" else ("single(vs)", "ms")
    return f"def {n}({FIT}{args}, h: M.Yes({call.replace('MS', x)})) -> M.Yes({call.replace('MS', y)}):\n  {getattr(ex, way)('h')}\n\n"
All = lambda q, j: Leaf(f"B.all({q}, B.kinds(MS, {j}))", f"all_at(vs, ms, {j}, {q}, fit, HH)")
Port = lambda q, j, x: Leaf(f"B.all_port({q}, B.ports(MS, {j}, {x}))", f"all_port_at(vs, ms, {j}, {x}, {q}, fit, HH)")
AnyDown = lambda q, j: Leaf(f"B.any({q}, B.kinds(MS, {j}))", None, f"any_down(vs, ms, {j}, {q}, fit, HH)")
rim = lambda x: Leaf(f"B.is_rim(B.side(f, j, {x}))")

# kinds
r("    case B.Tray{}:\n      {==}\n", "    case B.Tray{}:\n      {==}\n" + "".join(f"    case B.Load{{{x}}}:\n      {{==}}\n" for x in R))
r("    case B.Tray{}:\n      east_low(d, n, h)\n", "    case B.Tray{}:\n      east_low(d, n, h)\n    case B.Load{r}:\n      east_low(d, n, h)\n")
r("    case B.Tray{}:\n      Inr{Inr{h}}\n", "    case B.Tray{}:\n      Inr{Inr{h}}\n    case B.Load{r}:\n      Inr{Inr{h}}\n")
r("    case B.Code{10n+r, k, c, s, x}:\n      B.Link{k, rot_of(r)}\n", "".join(f"    case B.Code{{{10+i}n, k, c, s, x}}:\n      B.Link{{k, {x}}}\n" for i, x in enumerate(R)) + "    case B.Code{14n+r, k, c, s, x}:\n      B.Load{rot_of(k)}\n")
# stacks into smelters
i = s.index("def beyond_skip("); k = s.index("def beyond_near(")
s = s[:i] + s[i:k].replace("    case B.Fire{q}:\n      h\n", "    case B.Fire{+q}:\n      put_skip(B.east(d, n) && B.any(B.Packs{}, B.kinds(ms, j)), B.Oven{q}, rest, t, h)\n") + s[k:]
r("def after_side(", """def beyond_oven(+ms: +List<B.Mask>, +j: Nat, +d: Game.Rot, +n: Nat, +b: Game.Rot, +rest: +List<B.Stop>, +q: Nat, x: M.Yes(B.east(d, n)), y: M.Yes(B.any(B.Packs{}, B.kinds(ms, j)))) -> M.Yes(B.mem(B.beyond(B.Fire{q}, ms, j, d, n, b, rest), B.Oven{q})):
  put_here(B.east(d, n) && B.any(B.Packs{}, B.kinds(ms, j)), B.Oven{q}, rest, M.joined(B.east(d, n), B.any(B.Packs{}, B.kinds(ms, j)), x, y))

def after_side(""")
r("# Coal or sand comes to `to` from `from`.", """# A plastanium conveyor that does not load gives its stack to smelter q.
def Push(+f: +List<B.Sides>, +vs: +List<View>, +j: Nat, +d: Game.Rot, +n: Nat, +q: Nat) -> Type:
  &x:Game.Rot -> ({B.side(f, j, x) == B.Fire{q} : B.Side} & (M.Yes(B.east(d, n)) & M.Yes(tile(vs, j, B.Packs{}))))

# Coal or sand comes to `to` from `from`.""")
r("""    case a B.Oven{q}:
      Empty

def Next""", """    case B.At{+j, +d, +n} B.Oven{+q}:
      Push(f, vs, j, d, n, q)
    case B.Oven{p} B.Oven{q}:
      Empty

def Next""")
r("""    case B.At{+j, +d, +n} B.Oven{+q}:
      Empty.absurd(M.Yes(B.mem(B.after(f, ms, B.At{j, d, n}), B.Oven{q})), h)""", """    case B.At{+j, +d, +n} B.Oven{+q}:
      (+x, (+e, (+u, t))) = h
      after_side(f, ms, j, d, n, x, B.Oven{q}, rest => (%Equal.sym(B.Side, B.side(f, j, x), B.Fire{q}, e) : M.Yes(B.mem(B.beyond(_, ms, j, d, n, x, rest), B.Oven{q}))
        beyond_oven(ms, j, d, n, x, rest, q, u, any_at(vs, ms, j, B.Packs{}, fit, t))))""")
# trails
i = s.index("def in_side_at("); k = s.index("\n\n", i) + 2
s = s[:i] + law("in_side_at", ", +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +x: Game.Rot", And(rim("x"), Port("B.Of{i}", "j", "x"), All("B.Enter{B.back(x), d, n}", "j")), "B.in_side(f, MS, i, j, d, n, x)") + s[k:]
i = s.index("def leak_at("); k = s.index("# ---- Cuts and boxes")
mild = """def mild_at(xs: +List<B.Stop>, """ + FIT + """, h: M.Yes(B.mild(xs, ms))) -> M.Yes(B.mild(xs, single(vs))):
  match xs:
    case Nil{}:
      h
    case Con{B.At{+j, d, n}, +r}:
      and_map(B.all(B.Milds{}, B.kinds(ms, j)), B.mild(r, ms), B.all(B.Milds{}, B.kinds(single(vs), j)), B.mild(r, single(vs)), h, e => all_at(vs, ms, j, B.Milds{}, fit, e), e => mild_at(r, f, ms, vs, fit, e))
    case Con{B.Oven{q}, r}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

"""
leak = And(Leaf("B.raw(i)"), Bin("and", And(Leaf("B.comes_in(f, MS, i, a)", "comes_in_at(f, ms, vs, fit, i, a, HH)"), Leaf("B.along(r, a, f, MS, i)", "along_at(r, a, f, ms, vs, fit, i, HH)")), Leaf("B.mild(a <> r, MS)", "mild_at(a <> r, f, ms, vs, fit, HH)")))
s = s[:i] + mild + f"def leak_at(xs: +List<B.Stop>, {FIT}, +i: B.Item, h: M.Yes(B.leak(xs, f, ms, i))) -> M.Yes(B.leak(xs, f, single(vs), i)):\n  match xs:\n    case Nil{{}}:\n      h\n    case Con{{+a, +r}}:\n      {leak.up('h')}\n\n" + s[k:]
# ---- leaves ----
o = """# ---- The other leaves hold for the view too ----

def any_down(vs: +List<View>, ms: +List<B.Mask>, j: Nat, +q: B.Q, +fit: Fits(vs, ms), a: M.Yes(B.any(q, B.kinds(single(vs), j)))) -> M.Yes(B.any(q, B.kinds(ms, j))):
  match vs ms j:
    case Nil{} ms j:
      Empty.absurd(M.Yes(B.any(q, B.kinds(ms, j))), M.clash(a))
    case Con{View{k, e, n, w, s}, r} Nil{} j:
      Empty.absurd(M.Yes(B.any(q, B.kinds(Nil{}, j))), fit)
    case Con{View{+k, e, n, w, s}, r} Con{B.Mask{+ks, x, y, z, u}, t} 0n:
      (h, rest) = fit
      one_any(ks, k, q, h, a)
    case Con{View{k, e, n, w, s}, r} Con{B.Mask{ks, x, y, z, u}, t} 1n+i:
      (h, (h1, (h2, (h3, (h4, more))))) = fit
      any_down(r, t, i, q, more, a)

def met_down(s: B.Side, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +r: Game.Rot, h: M.Yes(B.met(s, single(vs), r))) -> M.Yes(B.met(s, ms, r)):
  match s:
    case B.Rim{}:
      h
    case B.Fire{q}:
      h
    case B.By{+k}:
      any_down(vs, ms, k, B.Meets{B.back(r)}, fit, h)

"""
led = lambda r_: Bin("and", AnyDown(f"B.Faces{{{r_}}}", "j"), Leaf(f"B.met(B.side(f, j, {r_}), MS, {r_})", None, f"met_down(B.side(f, j, {r_}), ms, vs, fit, {r_}, HH)"))
o += law("led_down", ", +j: Nat, +r: Game.Rot", led("r"), "B.led_by(f, MS, j, r)", "down")
L = lambda x: Leaf(f"B.led_by(f, MS, j, {x})", None, f"led_down(f, ms, vs, fit, j, {x}, HH)")
o += law("lone_at", ", +j: Nat", And(Leaf("Nat.is_lt(j, 6n)"), All("B.Loads{}", "j"), Not(Or(*map(L, R)))), "B.lone(f, MS, j)")
o += """def bit_down(a: Bool, b: Bool, f: M.Yes(a) -> M.Yes(b)) -> M.Yes(Nat.is_le(B.bit(a), B.bit(b))):
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      f({==})

def drains_down(f: +List<B.Sides>, ms: +List<B.Mask>, vs: +List<View>, +fit: Fits(vs, ms), +q: Nat) -> M.Yes(Nat.is_le(B.drains(f, single(vs), q), B.drains(f, ms, q))):
  match f ms vs:
    case Nil{} ms vs:
      {==}
    case Con{+s, +r} +ms Nil{}:
      A.zero_le(B.drains(s <> r, ms, q))
    case Con{s, r} Nil{} Con{v, u}:
      lost(v, u, M.Yes(Nat.is_le(B.drains(s <> r, single(v <> u), q), 0n)), fit)
    case Con{+s, +r} Con{B.Mask{+ks, a, b, c, d}, +t} Con{View{+k, e, n, w, o}, +u}:
      (+h, (h1, (h2, (h3, (h4, more))))) = fit
      A.add_le_add(B.bit(B.by_fire(s, q) && B.any(B.Unls{}, [k])), B.bit(B.by_fire(s, q) && B.any(B.Unls{}, ks)), B.drains(r, single(u), q), B.drains(r, t, q),
        bit_down(B.by_fire(s, q) && B.any(B.Unls{}, [k]), B.by_fire(s, q) && B.any(B.Unls{}, ks), z => and_map(B.by_fire(s, q), B.any(B.Unls{}, [k]), B.by_fire(s, q), B.any(B.Unls{}, ks), z, y => y, y => one_any(ks, k, B.Unls{}, h, y))), drains_down(r, t, u, more, q))

def tap_calm_at(s: B.Side, """ + FIT + """, h: M.Yes(B.tap_calm(s, f, ms))) -> M.Yes(B.tap_calm(s, f, single(vs))):
  match s:
    case B.Rim{}:
      h
    case B.By{+k}:
      not_more(B.any(B.Trays{}, B.kinds(single(vs), k)), B.any(B.Trays{}, B.kinds(ms, k)), e => any_down(vs, ms, k, B.Trays{}, fit, e), h)
    case B.Fire{+q}:
      A.le_trans(B.drains(f, single(vs), q), B.drains(f, ms, q), 3n, drains_down(f, ms, vs, fit, q), h)

"""
o += law("tap_out_at", ", +j: Nat, +x: Game.Rot", And(rim("x"), Port("B.Outs{}", "j", "x")), "B.tap_out(f, MS, j, x)")
calm = lambda x: Leaf(f"B.calm(f, MS, j, {x})", f"tap_calm_at(B.side(f, j, {x}), f, ms, vs, fit, HH)")
out = lambda x: Leaf(f"B.tap_out(f, MS, j, {x})", f"tap_out_at(f, ms, vs, fit, j, {x}, HH)")
tap = Bin("and", All("B.Frees{}", "j"), Bin("and", Bin("and", Or(*map(out, R)), Or(*[Leaf(f"B.some_fire(B.side(f, j, {x}))") for x in R])), Bin("and", Bin("and", calm(R[0]), calm(R[1])), Bin("and", calm(R[2]), calm(R[3])))))
o += law("tapped_at", ", +j: Nat", tap, "B.tapped(f, MS, j)")
o += """def dark_at(js: +List<Nat>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), h: M.Yes(B.dark(js, ms))) -> M.Yes(B.dark(js, single(vs))):
  match js:
    case Nil{}:
      h
    case Con{+j, +r}:
      and_map(Bool.not(B.any(B.Dead{}, B.kinds(ms, j))), B.dark(r, ms), Bool.not(B.any(B.Dead{}, B.kinds(single(vs), j))), B.dark(r, single(vs)), h, e => not_more(B.any(B.Dead{}, B.kinds(single(vs), j)), B.any(B.Dead{}, B.kinds(ms, j)), y => any_down(vs, ms, j, B.Dead{}, fit, y), e), e => dark_at(r, ms, vs, fit, e))

# ---- One inlet for coal and one for sand ----

def ins(v: View, +i: B.Item, t: Nat) -> Nat:
  match v:
    case View{k, e, n, w, s}:
      Nat.add(B.bit(B.ask_port(B.Of{i}, e)), Nat.add(B.bit(B.ask_port(B.Of{i}, n)), Nat.add(B.bit(B.ask_port(B.Of{i}, w)), Nat.add(B.bit(B.ask_port(B.Of{i}, s)), t))))

# How many sides of the tiles have an inlet for i.
def inlets(vs: +List<View>, +i: B.Item) -> Nat:
  match vs:
    case Nil{}:
      0n
    case Con{v, r}:
      ins(v, i, inlets(r, i))

def pick4(x: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool) -> Bool:
  match x:
    case Game.East{}:
      e
    case Game.North{}:
      n
    case Game.West{}:
      w
    case Game.South{}:
      s

def Four(e: Bool, n: Bool, w: Bool, s: Bool, a: Bool, b: Bool, c: Bool, d: Bool) -> Data:
  M.Both({e == a : Bool}, M.Both({n == b : Bool}, M.Both({w == c : Bool}, {s == d : Bool})))

def none4(e: Bool, n: Bool, w: Bool, s: Bool, -t: Nat, h: M.Yes(Nat.is_le(Nat.add(B.bit(e), Nat.add(B.bit(n), Nat.add(B.bit(w), Nat.add(B.bit(s), t)))), 0n))) -> M.Both(Four(e, n, w, s, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))):
  match e n w s:
"""
B = ["False{}", "True{}"]
import itertools
def four(a, b): return "Four(" + ", ".join(a) + ", " + ", ".join(b) + ")"
for v in itertools.product(range(2), repeat=4):
    a = [B[i] for i in v]; o += f"    case {' '.join(a)}:\n      " + ("(({==}, ({==}, ({==}, {==}))), h)" if not any(v) else f"Empty.absurd(M.Both({four(a, ['False{}'] * 4)}, M.Yes(Nat.is_le(t, 0n))), M.clash(h))") + "\n"
o += """
def one4(x: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool, -t: Nat, y: M.Yes(pick4(x, e, n, w, s)), h: M.Yes(Nat.is_le(Nat.add(B.bit(e), Nat.add(B.bit(n), Nat.add(B.bit(w), Nat.add(B.bit(s), t)))), 1n))) ->
    M.Both(Four(e, n, w, s, B.rot(x, Game.East{}), B.rot(x, Game.North{}), B.rot(x, Game.West{}), B.rot(x, Game.South{})), M.Yes(Nat.is_le(t, 0n))):
  match x e n w s:
"""
for xi, x in enumerate(R):
    want = [B[int(i == xi)] for i in range(4)]
    for v in itertools.product(range(2), repeat=4):
        a = [B[i] for i in v]; o += f"    case {x} {' '.join(a)}:\n      "
        if a == want: o += "(({==}, ({==}, ({==}, {==}))), h)\n"
        else: o += f"Empty.absurd(M.Both({four(a, want)}, M.Yes(Nat.is_le(t, 0n))), M.clash({'h' if v[xi] else 'y'}))\n"
o += """
def slit_by(b: Bool, +ps: +List<B.Port>, +p: B.Port, +i: B.Item, e: {B.ask_port(B.Of{i}, p) == b : Bool}, h: M.Yes(B.has_port(ps, p))) -> M.Yes(B.has_port(B.slit(ps, B.Of{i}, b), p)):
  %e : M.Yes(B.has_port(B.slit(ps, B.Of{i}, _), p))
  slitted(ps, p, B.Of{i}, h)

def split4(-v: View, -m: B.Mask, -r: +List<View>, -t: +List<B.Mask>, fit: Fits(v <> r, m <> t)) -> Fits(v <> r, m <> t):
  fit

def slits(v: View, m: B.Mask, +i: B.Item, a: Bool, b: Bool, c: Bool, d: Bool, -r: +List<View>, -t: +List<B.Mask>, -u: +List<B.Mask>, fit: Fits(v <> r, m <> t), h: Fourth(v, i, a, b, c, d), more: Fits(r, u)) -> Fits(v <> r, B.slit4(m, i, a, b, c, d) <> u):
  match v m:
    case View{k, +e, +n, +w, +s} B.Mask{ks, +p, +q, +x, +y}:
      (g, (g1, (g2, (g3, (g4, old))))) = fit
      (h1, (h2, (h3, h4))) = h
      (g, (slit_by(a, p, e, i, h1, g1), (slit_by(b, q, n, i, h2, g2), (slit_by(c, x, w, i, h3, g3), (slit_by(d, y, s, i, h4, g4), more)))))

def clean_4(v: View, +i: B.Item, -t: Nat, h: M.Yes(Nat.is_le(ins(v, i, t), 0n))) -> M.Both(Fourth(v, i, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))):
  match v:
    case View{k, e, n, w, s}:
      none4(B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s), t, h)

def fst(-A: Data, -B: Data, h: M.Both(A, B)) -> A:
  match h:
    case (a, b):
      a

def snd(-A: Data, -B: Data, h: M.Both(A, B)) -> B:
  match h:
    case (a, b):
      b

def cleans_fit(vs: +List<View>, ms: +List<B.Mask>, +i: B.Item, +fit: Fits(vs, ms), +h: M.Yes(Nat.is_le(inlets(vs, i), 0n))) -> Fits(vs, B.cleans(ms, i)):
  match vs ms:
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{m, t}:
      lost_mask(m, t, Fits(Nil{}, B.cleans(m <> t, i)), fit)
    case Con{+v, +r} Nil{}:
      lost(v, r, Fits(v <> r, Nil{}), fit)
    case Con{+v, +r} Con{+m, +t}:
      slits(v, m, i, False{}, False{}, False{}, False{}, r, t, B.cleans(t, i), fit, fst(Fourth(v, i, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(inlets(r, i), 0n)), clean_4(v, i, inlets(r, i), h)), cleans_fit(r, t, i, fits_tail(v, r, m, t, fit), snd(Fourth(v, i, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(inlets(r, i), 0n)), clean_4(v, i, inlets(r, i), h))))

def picked(v: View, x: Game.Rot, +i: B.Item, h: M.Yes(B.ask_port(B.Of{i}, port_in(v, x)))) -> M.Yes(picks(v, x, i)):
  match v x:
""" + "".join(f"    case View{{k, e, n, w, s}} {x}:\n      h\n" for x in R) + """
def only_4(v: View, +x: Game.Rot, +i: B.Item, -t: Nat, y: M.Yes(picks(v, x, i)), h: M.Yes(Nat.is_le(ins(v, i, t), 1n))) -> M.Both(Fourth(v, i, B.rot(x, Game.East{}), B.rot(x, Game.North{}), B.rot(x, Game.West{}), B.rot(x, Game.South{})), M.Yes(Nat.is_le(t, 0n))):
  match v:
    case View{k, e, n, w, s}:
      one4(x, B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s), t, y, h)

# The rest has one, so this tile has none.
def head_none(a: Nat, +t: Nat, one: M.Yes(Nat.is_le(1n, t)), h: M.Yes(Nat.is_le(Nat.add(a, t), 1n))) -> M.Yes(Nat.is_le(a, 0n)):
  match a:
    case 0n:
      {==}
    case 1n+(+k):
      Empty.absurd(M.Yes(Nat.is_le(1n+k, 0n)), A.false_true(A.le_trans(2n, 1n+Nat.add(k, t), 1n, A.le_trans(1n, t, Nat.add(k, t), one, A.le_add_l(k, t)), h)))

def ins_add(v: View, +i: B.Item, +t: Nat) -> {ins(v, i, t) == Nat.add(ins(v, i, 0n), t) : Nat}:
  match v:
    case View{k, +e, +n, +w, +s}:
      bits_add(B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s), t)

def bit_in(v: View, +x: Game.Rot, +i: B.Item, +t: Nat, h: M.Yes(B.ask_port(B.Of{i}, port_in(v, x)))) -> M.Yes(Nat.is_le(1n, ins(v, i, t))):
  match v:
    case View{k, +e, +n, +w, +s}:
      bits_one(x, B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s), t, picked(View{k, e, n, w, s}, x, i, h))

def some_in(vs: +List<View>, j: Nat, +x: Game.Rot, +i: B.Item, h: M.Yes(rim(vs, j, x, B.Of{i}))) -> M.Yes(Nat.is_le(1n, inlets(vs, i))):
  match vs j:
    case Nil{} j:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{+v, +r} 0n:
      bit_in(v, x, i, inlets(r, i), h)
    case Con{+v, +r} 1n+k:
      %Equal.sym(Nat, ins(v, i, inlets(r, i)), Nat.add(ins(v, i, 0n), inlets(r, i)), ins_add(v, i, inlets(r, i))) : M.Yes(Nat.is_le(1n, _))
      A.le_trans(1n, inlets(r, i), Nat.add(ins(v, i, 0n), inlets(r, i)), some_in(r, k, x, i, h), A.le_add_l(ins(v, i, 0n), inlets(r, i)))

def rest_one(+v: View, +i: B.Item, +t: Nat, h: M.Yes(Nat.is_le(ins(v, i, t), 1n))) -> M.Yes(Nat.is_le(Nat.add(ins(v, i, 0n), t), 1n)):
  %ins_add(v, i, t) : M.Yes(Nat.is_le(_, 1n))
  h

def sole_fits(vs: +List<View>, ms: +List<B.Mask>, j: Nat, +x: Game.Rot, +i: B.Item, +fit: Fits(vs, ms), +y: M.Yes(rim(vs, j, x, B.Of{i})), +h: M.Yes(Nat.is_le(inlets(vs, i), 1n))) -> Fits(vs, B.sole(ms, j, x, i)):
  match vs ms j:
    case Nil{} Nil{} j:
      Unit{}
    case Nil{} Con{m, t} j:
      lost_mask(m, t, Fits(Nil{}, B.sole(m <> t, j, x, i)), fit)
    case Con{+v, +r} Nil{} j:
      lost(v, r, Fits(v <> r, B.sole(Nil{}, j, x, i)), fit)
    case Con{+v, +r} Con{+m, +t} 0n:
      slits(v, m, i, B.rot(x, Game.East{}), B.rot(x, Game.North{}), B.rot(x, Game.West{}), B.rot(x, Game.South{}), r, t, B.cleans(t, i), fit, fst(Fourth(v, i, B.rot(x, Game.East{}), B.rot(x, Game.North{}), B.rot(x, Game.West{}), B.rot(x, Game.South{})), M.Yes(Nat.is_le(inlets(r, i), 0n)), only_4(v, x, i, inlets(r, i), picked(v, x, i, y), h)), cleans_fit(r, t, i, fits_tail(v, r, m, t, fit), snd(Fourth(v, i, B.rot(x, Game.East{}), B.rot(x, Game.North{}), B.rot(x, Game.West{}), B.rot(x, Game.South{})), M.Yes(Nat.is_le(inlets(r, i), 0n)), only_4(v, x, i, inlets(r, i), picked(v, x, i, y), h))))
    case Con{+v, +r} Con{+m, +t} 1n++k:
      +u = rest_one(v, i, inlets(r, i), h)
      slits(v, m, i, False{}, False{}, False{}, False{}, r, t, B.sole(t, k, x, i), fit, fst(Fourth(v, i, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(0n, 0n)), clean_4(v, i, 0n, head_none(ins(v, i, 0n), inlets(r, i), some_in(r, k, x, i, y), u))), sole_fits(r, t, k, x, i, fits_tail(v, r, m, t, fit), y, A.le_trans(inlets(r, i), Nat.add(ins(v, i, 0n), inlets(r, i)), 1n, A.le_add_l(ins(v, i, 0n), inlets(r, i)), u)))

# ---- What is known of a view ----

# None of the first n tiles taps or loads towards nothing.
def tame(+f: +List<B.Sides>, +ms: +List<B.Mask>, n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++k:
      (Bool.not(B.tapped(f, ms, k)) && Bool.not(B.lone(f, ms, k))) && tame(f, ms, k)

def bright(+ls: +List<+List<Nat>>, +ms: +List<B.Mask>, n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++k:
      Bool.not(B.dark(B.lamps(ls, k), ms)) && bright(ls, ms, k)

def some(vs: +List<View>) -> Bool:
  match vs:
    case Nil{}:
      False{}
    case Con{v, r}:
      True{}

# ls: for each smelter, the tiles from which a node lights it.
def good(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +vs: +List<View>) -> Bool:
  some(vs) && ((tame(f, single(vs), 6n) && bright(ls, single(vs), 4n)) && (Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n)))

def below(j: Nat, k: Nat, h: M.Yes(Nat.is_lt(j, 1n+k))) -> M.Yes(Nat.is_eq(j, k)) | M.Yes(Nat.is_lt(j, k)):
  match j k:
    case 0n 0n:
      Inl{{==}}
    case 0n 1n+k:
      Inr{{==}}
    case 1n+j 0n:
      Empty.absurd(M.Yes(False{}) | M.Yes(False{}), none_below(j, h))
    case 1n+j 1n+k:
      below(j, k, h)

def or_near(+j: Nat, +k: Nat, -P: @z:Nat -> Type, h: M.Yes(Nat.is_eq(j, k)) | M.Yes(Nat.is_lt(j, k)), a: P(k), f: M.Yes(Nat.is_lt(j, k)) -> P(j)) -> P(j):
  match h:
    case Inl{e}:
      %Equal.sym(Nat, j, k, nat_true(j, k, e)) : P(_)
      a
    case Inr{l}:
      f(l)

def tame_at(n: Nat, +j: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, h: M.Yes(Nat.is_lt(j, n)), +a: M.Yes(tame(f, ms, n))) -> M.Yes(Bool.not(B.tapped(f, ms, j)) && Bool.not(B.lone(f, ms, j))):
  match n:
    case 0n:
      Empty.absurd(M.Yes(Bool.not(B.tapped(f, ms, j)) && Bool.not(B.lone(f, ms, j))), none_below(j, h))
    case 1n++k:
      or_near(j, k, z => M.Yes((Bool.not(B.tapped(f, ms, z)) && Bool.not(B.lone(f, ms, z)))), below(j, k, h), M.left((Bool.not(B.tapped(f, ms, k)) && Bool.not(B.lone(f, ms, k))), tame(f, ms, k), a), l => tame_at(k, j, f, ms, l, M.right((Bool.not(B.tapped(f, ms, k)) && Bool.not(B.lone(f, ms, k))), tame(f, ms, k), a)))

def bright_at(n: Nat, +q: Nat, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, h: M.Yes(Nat.is_lt(q, n)), +a: M.Yes(bright(ls, ms, n))) -> M.Yes(Bool.not(B.dark(B.lamps(ls, q), ms))):
  match n:
    case 0n:
      Empty.absurd(M.Yes(Bool.not(B.dark(B.lamps(ls, q), ms))), none_below(q, h))
    case 1n++k:
      or_near(q, k, z => M.Yes(Bool.not(B.dark(B.lamps(ls, z), ms))), below(q, k, h), M.left(Bool.not(B.dark(B.lamps(ls, k), ms)), bright(ls, ms, k), a), l => bright_at(k, q, ls, ms, l, M.right(Bool.not(B.dark(B.lamps(ls, k), ms)), bright(ls, ms, k), a)))

def good_some(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +vs: +List<View>, h: M.Yes(good(f, ls, vs))) -> M.Yes(some(vs)):
  M.left(some(vs), (tame(f, single(vs), 6n) && bright(ls, single(vs), 4n)) && (Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n)), h)

def good_two(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +vs: +List<View>, h: M.Yes(good(f, ls, vs))) -> M.Yes(tame(f, single(vs), 6n) && bright(ls, single(vs), 4n)):
  M.left(tame(f, single(vs), 6n) && bright(ls, single(vs), 4n), Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n), M.right(some(vs), (tame(f, single(vs), 6n) && bright(ls, single(vs), 4n)) && (Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n)), h))

def good_one(i: B.Item, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +vs: +List<View>, w: M.Yes(B.raw(i)), h: M.Yes(good(f, ls, vs))) -> M.Yes(Nat.is_le(inlets(vs, i), 1n)):
  match i:
    case B.Coal{}:
      M.left(Nat.is_le(inlets(vs, B.Coal{}), 1n), Nat.is_le(inlets(vs, B.Sand{}), 1n), good_ends(f, ls, vs, h))
    case B.Sand{}:
      M.right(Nat.is_le(inlets(vs, B.Coal{}), 1n), Nat.is_le(inlets(vs, B.Sand{}), 1n), good_ends(f, ls, vs, h))
    case B.Sil{}:
      Empty.absurd(M.Yes(Nat.is_le(inlets(vs, B.Sil{}), 1n)), M.clash(w))

def no_tap(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +j: Nat, +h: M.Yes(Nat.is_lt(j, 6n) && B.tapped(f, ms, j)), +g: M.Yes(good(f, ls, vs))) -> Empty:
  not_both(B.tapped(f, single(vs), j), tapped_at(f, ms, vs, fit, j, M.right(Nat.is_lt(j, 6n), B.tapped(f, ms, j), h)), M.left(Bool.not(B.tapped(f, single(vs), j)), Bool.not(B.lone(f, single(vs), j)),
    tame_at(6n, j, f, single(vs), M.left(Nat.is_lt(j, 6n), B.tapped(f, ms, j), h), M.left(tame(f, single(vs), 6n), bright(ls, single(vs), 4n), good_two(f, ls, vs, g)))))

def no_lone(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +j: Nat, +h: M.Yes(B.lone(f, ms, j)), +g: M.Yes(good(f, ls, vs))) -> Empty:
  not_both(B.lone(f, single(vs), j), lone_at(f, ms, vs, fit, j, h), M.right(Bool.not(B.tapped(f, single(vs), j)), Bool.not(B.lone(f, single(vs), j)),
    tame_at(6n, j, f, single(vs), lone_low(f, ms, j, h), M.left(tame(f, single(vs), 6n), bright(ls, single(vs), 4n), good_two(f, ls, vs, g)))))

def no_dark(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +q: Nat, +h: M.Yes(Nat.is_lt(q, 4n) && B.dark(B.lamps(ls, q), ms)), +g: M.Yes(good(f, ls, vs))) -> Empty:
  not_both(B.dark(B.lamps(ls, q), single(vs)), dark_at(B.lamps(ls, q), ms, vs, fit, M.right(Nat.is_lt(q, 4n), B.dark(B.lamps(ls, q), ms), h)),
    bright_at(4n, q, ls, single(vs), M.left(Nat.is_lt(q, 4n), B.dark(B.lamps(ls, q), ms), h), M.right(tame(f, single(vs), 6n), bright(ls, single(vs), 4n), good_two(f, ls, vs, g))))

"""
# defs that must stand before their use
o = o.replace("def split4(-v: View, -m: B.Mask, -r: +List<View>, -t: +List<B.Mask>, fit: Fits(v <> r, m <> t)) -> Fits(v <> r, m <> t):\n  fit\n", """def Fourth(v: View, +i: B.Item, a: Bool, b: Bool, c: Bool, d: Bool) -> Data:
  match v:
    case View{k, e, n, w, s}:
      Four(B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s), a, b, c, d)

def picks(v: View, x: Game.Rot, +i: B.Item) -> Bool:
  match v:
    case View{k, e, n, w, s}:
      pick4(x, B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s))
""")
bits = "def bits_add(e: Bool, n: Bool, w: Bool, s: Bool, -t: Nat) -> {" + "NN(t) == Nat.add(NN(0n), t) : Nat}:\n".replace("NN(t)", "Nat.add(B.bit(e), Nat.add(B.bit(n), Nat.add(B.bit(w), Nat.add(B.bit(s), t))))").replace("NN(0n)", "Nat.add(B.bit(e), Nat.add(B.bit(n), Nat.add(B.bit(w), Nat.add(B.bit(s), 0n))))") + "  match e n w s:\n" + "".join(f"    case {' '.join(B[i] for i in v)}:\n      {{==}}\n" for v in itertools.product(range(2), repeat=4))
bits += "\ndef bits_one(x: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool, +t: Nat, y: M.Yes(pick4(x, e, n, w, s))) -> M.Yes(Nat.is_le(1n, Nat.add(B.bit(e), Nat.add(B.bit(n), Nat.add(B.bit(w), Nat.add(B.bit(s), t)))))):\n  match x e n w s:\n"
for xi, x in enumerate(R):
    for v in itertools.product(range(2), repeat=4):
        bits += f"    case {x} {' '.join(B[i] for i in v)}:\n      " + (f"A.zero_le({str(sum(v) - 1) + 'n+t' if sum(v) > 1 else 't'})\n" if v[xi] else "Empty.absurd(M.Yes(Nat.is_le(1n, t)), M.clash(y))\n").replace("Nat.is_le(1n, t)", f"Nat.is_le(1n, {str(sum(v)) + 'n+t' if sum(v) else 't'})")
o = o.replace("def ins_add(", bits + "\ndef ins_add(")
o = o.replace("def good_one(", """def good_ends(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +vs: +List<View>, h: M.Yes(good(f, ls, vs))) -> M.Yes(Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n)):
  M.right(tame(f, single(vs), 6n) && bright(ls, single(vs), 4n), Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n), M.right(some(vs), (tame(f, single(vs), 6n) && bright(ls, single(vs), 4n)) && (Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n)), h))

def good_one(""")
lone = "B.lone(f, ms, j)"
o = o.replace("def no_lone(", """def lone_low(+f: +List<B.Sides>, +ms: +List<B.Mask>, +j: Nat, h: M.Yes(B.lone(f, ms, j))) -> M.Yes(Nat.is_lt(j, 6n)):
  M.left(Nat.is_lt(j, 6n), B.all(B.Loads{}, B.kinds(ms, j)) && Bool.not(B.led_by(f, ms, j, Game.East{}) || (B.led_by(f, ms, j, Game.North{}) || (B.led_by(f, ms, j, Game.West{}) || B.led_by(f, ms, j, Game.South{})))), h)

def no_lone(""")
# ---- the tree ----
i = s.index("# Some tile does nothing."); k = s.index("# Smelter q is served with item i, or gets"); tail = s[k:]; s = s[:i]
LS = "+ls: +List<+List<Nat>>"
tail = tail.replace("# Coal or sand goes from an inlet, or from an unloader at a smelter, to an outlet: over the stops xs, each step sure.", "# Coal or sand goes from an inlet to an outlet: over the stops xs, each step sure, and only over belts, routers, gates,\n# sorters with no item set (or none of the three), linked bridges and bridges without a link.")
tail = tail.replace("M.Yes(idle(vs))", "M.Yes(good(f, ls, vs))").replace("+f: +List<B.Sides>,", "+f: +List<B.Sides>, " + LS + ",")
for g in ("def Served", "def Works", "def Leaky", "def unserved"):
    a = tail.index(g); b = tail.index("\n", a); tail = tail[:a] + tail[a:b].replace(" " + LS + ",", "") + tail[b:]
tail = re.sub(r"(B\.check|B\.row|B\.rows|check_sound)\((\w+), f, ", r"\1(\2, f, ls, ", tail)
tail = re.sub(r"\b(row_sound|rows_sound)\((\w+), f, ", r"\1(\2, f, ls, ", tail)
tail = re.sub(r"\b(last_round|next_round|leaks)\(f, ", r"\1(f, ls, ", tail)
tail = re.sub(r"(cut_ok|gap_ok|row_ok|rows_ok)\(f", r"\1(f", tail)
tail = tail.replace("B.check(B.Cut{j, q, a, b}, f, ", "B.check(B.Cut{j, q, a, b}, f, ls, ").replace("B.check(B.Gap{j, r, q, a, b}, f, ", "B.check(B.Gap{j, r, q, a, b}, f, ls, ").replace("B.row(t <> ts, f, ", "B.row(t <> ts, f, ls, ").replace("B.rows(ts <> tss, f, ", "B.rows(ts <> tss, f, ls, ")
tail = tail.replace("""    case B.Full{}:
      Empty.absurd(Leaky(f, vs) | Boxed(vs, bs), not_crowded(vs, ms, fit, e, node))
""", """    case B.Tap{+j}:
      Empty.absurd(Leaky(f, vs) | Boxed(vs, bs), no_tap(f, ls, ms, vs, fit, j, e, node))
    case B.Lone{+j}:
      Empty.absurd(Leaky(f, vs) | Boxed(vs, bs), no_lone(f, ls, ms, vs, fit, j, e, node))
    case B.Dark{+q}:
      Empty.absurd(Leaky(f, vs) | Boxed(vs, bs), no_dark(f, ls, ms, vs, fit, q, e, node))
""")
tail = tail.replace("""def no_box(vs: +List<View>, -A: Type, node: M.Yes(good(f, ls, vs)), fit""", """def no_box(vs: +List<View>, -A: Type, node: M.Yes(some(vs)), fit""")
tail = re.sub(r"no_box\(vs, Leaky\(f, vs\), node, ", "no_box(vs, Leaky(f, vs), good_some(f, ls, vs, node), ", tail)
# Sole
a = tail.index("    case B.Gap{+j, +x, +q, +a, +b}:"); b = tail.index("# ---- Three rounds of trees"); gap = tail[a:b].rstrip("\n")
T1, F1 = "B.sole(ms, j, x, i)", "B.gap(ms, j, x, B.Of{i}, False{})"
C1 = f"B.check(a, f, ls, {T1}, bs)"; C2 = f"B.check(b, f, ls, {F1}, bs)"
sole = f"""
    case B.Sole{{+j, +x, +i, +a, +b}}:
      split_with(Fits(vs, {T1}), Fits(vs, {F1}), Leaky(f, vs) | Boxed(vs, bs), Works(f, vs), sole_or(rim(vs, j, x, B.Of{{i}}), vs, ms, j, x, i, fit, {{==}}, good_one(i, f, ls, vs, M.left(B.raw(i), {C1} && {C2}, e), node), gap_fits(vs, ms, j, x, B.Of{{i}}, fit)), works,
        g => r => check_sound(a, f, ls, {T1}, bs, vs, g, M.left({C1}, {C2}, M.right(B.raw(i), {C1} && {C2}, e)), r, node),
        g => r => check_sound(b, f, ls, {F1}, bs, vs, g, M.right({C1}, {C2}, M.right(B.raw(i), {C1} && {C2}, e)), r, node))

"""
tail = tail[:a] + gap + sole + tail[b:]
tail = tail.replace("def check_sound(", """def sole_or(b: Bool, +vs: +List<View>, +ms: +List<B.Mask>, +j: Nat, +x: Game.Rot, +i: B.Item, +fit: Fits(vs, ms), +e: {rim(vs, j, x, B.Of{i}) == b : Bool}, +one: M.Yes(Nat.is_le(inlets(vs, i), 1n)), g: Fits(vs, B.gap(ms, j, x, B.Of{i}, b))) -> Fits(vs, B.sole(ms, j, x, i)) | Fits(vs, B.gap(ms, j, x, B.Of{i}, False{})):
  match b:
    case True{}:
      Inl{sole_fits(vs, ms, j, x, i, fit, e, one)}
    case False{}:
      Inr{g}

def check_sound(""", 1)
tail = tail.replace("# A view that serves all four smelters and has a node lets coal or sand out.", "# A view that serves all four smelters, with a node in reach of each, no tap, no loading conveyor that faces nothing and one\n# inlet each for coal and sand, lets coal or sand out.")
# Plan
a = tail.index("# A drawing with its trees"); b = tail.index("def last_round("); c = tail.index("# A view that serves all four"); d = tail.index("def three_sound("); e = tail.index("# ---- A large tree in parts")
tail = tail[:a] + tail[b:c] + tail[c:d] [:tail[c:d].index("def plan_sound(")] + tail[d:e] + tail[e:]
a = tail.index("def row_ok(")
sok = f"""def sole_ok(+j: Nat, +r: Game.Rot, +i: B.Item, +a: B.Tree, +b: B.Tree, +f: +List<B.Sides>, {LS}, +ms: +List<B.Mask>, +bs: +List<+List<B.Mask>>, +x: +List<B.Mask>, +y: +List<B.Mask>, w: M.Yes(B.raw(i)), ex: {{x == B.sole(ms, j, r, i) : +List<B.Mask>}}, ey: {{y == B.gap(ms, j, r, B.Of{{i}}, False{{}}) : +List<B.Mask>}},
    ha: M.Yes(B.check(a, f, ls, x, bs)), hb: M.Yes(B.check(b, f, ls, y, bs))) -> M.Yes(B.check(B.Sole{{j, r, i, a, b}}, f, ls, ms, bs)):
  +c1 = {{B.check(a, f, ls, B.sole(ms, j, r, i), bs) : Bool}}
  +c2 = {{B.check(b, f, ls, B.gap(ms, j, r, B.Of{{i}}, False{{}}), bs) : Bool}}
  M.joined(B.raw(i), c1 && c2, w, M.joined(c1, c2, (%ex : M.Yes(B.check(a, f, ls, _, bs))
    ha), (%ey : M.Yes(B.check(b, f, ls, _, bs))
    hb)))

"""
tail = tail[:a] + sok + tail[a:]
s += o + tail
open(f, "w").write(s)
# the board: masks with all four sides cut at once
f = "model/LastBoard.bend"; s = open(f).read()
i = s.index("# No side has an inlet for i."); k = s.index("def cleans("); s = s[:i] + """def slit4(m: Mask, +i: Item, a: Bool, b: Bool, c: Bool, d: Bool) -> Mask:
  match m:
    case Mask{ks, e, n, w, s}:
      Mask{ks, slit(e, Of{i}, a), slit(n, Of{i}, b), slit(w, Of{i}, c), slit(s, Of{i}, d)}

# No side has an inlet for i.
def clean(m: Mask, +i: Item) -> Mask:
  slit4(m, i, False{}, False{}, False{}, False{})

""" + s[k:]
i = s.index("# Only side x has one."); k = s.index("# The one inlet for i stands"); s = s[:i] + """# Only side x has one.
def only(m: Mask, +x: Game.Rot, +i: Item) -> Mask:
  slit4(m, i, rot(x, Game.East{}), rot(x, Game.North{}), rot(x, Game.West{}), rot(x, Game.South{}))

""" + s[k:]
r("def slit(ps: +List<Port>, +q: R, +yes: Bool)", "def slit(ps: +List<Port>, +q: R, +yes: Bool)")
r("      check(a, f, ls, sole(ms, j, x, i), bs) && check(b, f, ls, gap(ms, j, x, Of{i}, False{}), bs)", "      raw(i) && (check(a, f, ls, sole(ms, j, x, i), bs) && check(b, f, ls, gap(ms, j, x, Of{i}, False{}), bs))")
open(f, "w").write(s)
