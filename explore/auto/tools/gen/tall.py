NUM="+t: M.Timing, +m: Nat, +k: Nat, +warm: Bool, +bc: Nat, +bs: Nat, +c0: Nat, +s0: Nat, +w0: Nat"
NA="t, m, k, warm, bc, bs, c0, s0, w0"
H=f'''import Base
import ./Arith.bend as A
import ./AutoBooks.bend as Bk
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# What the numbers of a tick say while the blocks are updated one after another.
# m: a step's price. b: what a line holds at least while no smelter lacks its item.
# At the start: c0, s0 the coal and the sand, w0 the silicon in steps. Now: c, s,
# y smelters to come, d steps done, w the silicon with what was sold.

# All that was used of an item went into steps, or the line has plenty.
def Shown(+m: Nat, +b: Nat, +s0: Nat, +s: Nat, +y: Nat, +d: Nat) -> Data:
  St.OneOf(T.Le(s0, Nat.add(s, Nat.mul(m, d))), T.Le(Nat.add(Nat.mul(m, b), Nat.mul(m, y)), s))

# Why a smelter stood still.
def Why(+m: Nat, +k: Nat, +warm: Bool, +bc: Nat, +bs: Nat, +c: Nat, +s: Nat, +y: Nat, +d: Nat) -> Data:
  St.OneOf({{Nat.add(d, y) == k : Nat}}, St.OneOf({{warm == False{{}} : Bool}}, St.OneOf(T.Le(1n+c, Nat.mul(m, bc)), T.Le(1n+s, Nat.mul(m, bs)))))

def Tall({NUM}, +c: Nat, +s: Nat, +y: Nat, +d: Nat, +w: Nat) -> Data:
  M.Both(M.Both(Shown(m, bc, c0, c, y, d), Shown(m, bs, s0, s, y, d)), M.Both(Why(m, k, warm, bc, bs, c, s, y, d), Bk.Honest(t, Nat.add(w0, d), w)))

# ---- At the start ----

def tall_new({NUM}, +ks: {{k == Nat.add(0n, k) : Nat}}) -> Tall({NA}, c0, s0, k, 0n, w0):
  ((Inl{{add_mul(m, c0)}}, Inl{{add_mul(m, s0)}}), (Inl{{{{==}}}}, honest_new(t, w0)))

# ---- A smelter's turn ----

def shown_melt(+m: Nat, +b: Nat, +s0: Nat, +s: Nat, +s2: Nat, +y: Nat, +y2: Nat, +d: Nat, +n: Nat, +ey: {{y == 1n+y2 : Nat}}, +le: T.Le(s, Nat.add(s2, Nat.mul(m, n))), +one: T.Le(n, 1n), h: Shown(m, b, s0, s, y, d)) -> Shown(m, b, s0, s2, y2, Nat.add(d, n)):
  match h:
    case Inl{{x}}:
      Inl{{(%Equal.sym(Nat, Nat.mul(m, Nat.add(d, n)), Nat.add(Nat.mul(m, d), Nat.mul(m, n)), A.mul_add(m, d, n)) : T.Le(s0, Nat.add(s2, _))
        T.lin(T.Claim{{T.V{{0n}}, T.Plus{{T.V{{2n}}, T.Plus{{T.V{{3n}}, T.V{{4n}}}}}}}}, [T.Claim{{T.V{{0n}}, T.Plus{{T.V{{1n}}, T.V{{3n}}}}}}, T.Claim{{T.V{{1n}}, T.Plus{{T.V{{2n}}, T.V{{4n}}}}}}], [s0, s, s2, Nat.mul(m, d), Nat.mul(m, n)], (x, (le, Unit{{}})), {{==}}))}}
    case Inr{{+x}}:
      Inr{{plenty(m, Nat.mul(m, b), s, s2, y2, n, le, one, (%ey : T.Le(Nat.add(Nat.mul(m, b), Nat.mul(m, _)), s)
        x))}}

def why_keep(+m: Nat, +bc: Nat, +bs: Nat, +c: Nat, +s: Nat, +c2: Nat, +s2: Nat, +warm: Bool, +lc: T.Le(c2, c), +ls: T.Le(s2, s), h: St.OneOf({{warm == False{{}} : Bool}}, St.OneOf(T.Le(1n+c, Nat.mul(m, bc)), T.Le(1n+s, Nat.mul(m, bs))))) ->
    St.OneOf({{warm == False{{}} : Bool}}, St.OneOf(T.Le(1n+c2, Nat.mul(m, bc)), T.Le(1n+s2, Nat.mul(m, bs)))):
  match h:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{Inl{{x}}}}:
      Inr{{Inl{{A.le_trans(1n+c2, 1n+c, Nat.mul(m, bc), lc, x)}}}}
    case Inr{{Inr{{x}}}}:
      Inr{{Inr{{A.le_trans(1n+s2, 1n+s, Nat.mul(m, bs), ls, x)}}}}

def why_melt(+m: Nat, +k: Nat, +warm: Bool, +bc: Nat, +bs: Nat, +c: Nat, +s: Nat, +c2: Nat, +s2: Nat, +y: Nat, +y2: Nat, +d: Nat, +b: Bool, +ey: {{y == 1n+y2 : Nat}}, +lc: T.Le(c2, c), +ls: T.Le(s2, s),
  did: St.OneOf({{b == True{{}} : Bool}}, St.OneOf({{warm == False{{}} : Bool}}, St.OneOf(T.Le(1n+c, Nat.mul(m, bc)), T.Le(1n+s, Nat.mul(m, bs))))), h: Why(m, k, warm, bc, bs, c, s, y, d)) -> Why(m, k, warm, bc, bs, c2, s2, y2, Nat.add(d, M.ones(b))):
  match did h:
    case Inl{{+x}} Inl{{+z}}:
      Inl{{(%Equal.sym(Bool, b, True{{}}, x) : {{Nat.add(Nat.add(d, M.ones(_)), y2) == k : Nat}}
        Equal.trans(Nat, Nat.add(Nat.add(d, 1n), y2), Nat.add(d, 1n+y2), k, A.add_assoc(d, 1n, y2), (%ey : {{Nat.add(d, _) == k : Nat}}
          z)))}}
    case Inr{{x}} Inl{{z}}:
      Inr{{why_keep(m, bc, bs, c, s, c2, s2, warm, lc, ls, x)}}
    case Inl{{x}} Inr{{z}}:
      Inr{{why_keep(m, bc, bs, c, s, c2, s2, warm, lc, ls, z)}}
    case Inr{{x}} Inr{{z}}:
      Inr{{why_keep(m, bc, bs, c, s, c2, s2, warm, lc, ls, z)}}

def honest_melt(t: M.Timing, +w0: Nat, +d: Nat, +n: Nat, +w: Nat, +v: Nat, +v2: Nat, +o: Nat, +o2: Nat, +more: Bk.Honest(t, Nat.add(v, n), v2), +so: T.Le(o, o2), +h: Bk.Honest(t, Nat.add(w0, d), Nat.add(v, Nat.mul(40n, o)))) -> Bk.Honest(t, Nat.add(w0, Nat.add(d, n)), Nat.add(v2, Nat.mul(40n, o2))):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.Plus{{T.V{{1n}}, T.V{{2n}}}}}}, T.Plus{{T.V{{4n}}, T.Times{{40n, T.V{{6n}}}}}}}}, [T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.Plus{{T.V{{3n}}, T.Times{{40n, T.V{{5n}}}}}}}}, T.Claim{{T.Plus{{T.V{{3n}}, T.V{{2n}}}}, T.V{{4n}}}}, T.Claim{{T.Times{{40n, T.V{{5n}}}}, T.Times{{40n, T.V{{6n}}}}}}], [w0, d, n, v, v2, o, o2], (h, (more, (A.mul_le_mul_l(40n, o, o2, so), Unit{{}}))), {{==}})

law tall_melt:
'''+"".join(f"  for {x}\n" for x in (NUM+", +c: Nat, +s: Nat, +y: Nat, +d: Nat, +v: Nat, +o: Nat, +c2: Nat, +s2: Nat, +y2: Nat, +d2: Nat, +v2: Nat, +o2: Nat, +b: Bool").split(", "))+f'''  for +uc: T.Le(c, Nat.add(c2, Nat.mul(m, M.ones(b))))
  for +lc: T.Le(c2, c)
  for +us: T.Le(s, Nat.add(s2, Nat.mul(m, M.ones(b))))
  for +ls: T.Le(s2, s)
  for +ey: {{y == 1n+y2 : Nat}}
  for +ed: {{d2 == Nat.add(d, M.ones(b)) : Nat}}
  for +hw: Bk.Honest(t, Nat.add(v, M.ones(b)), v2)
  for +so: T.Le(o, o2)
  for +did: St.OneOf({{b == True{{}} : Bool}}, St.OneOf({{warm == False{{}} : Bool}}, St.OneOf(T.Le(1n+c, Nat.mul(m, bc)), T.Le(1n+s, Nat.mul(m, bs)))))
  for h: Tall({NA}, c, s, y, d, Nat.add(v, Nat.mul(40n, o)))
  Tall({NA}, c2, s2, y2, d2, Nat.add(v2, Nat.mul(40n, o2)))

def tall_melt({NA}, c, s, y, d, v, o, c2, s2, y2, d2, v2, o2, b, uc, lc, us, ls, ey, ed, hw, so, did, h):
  (h1, h2) = h
  (hc, hs) = h1
  (hy, hh) = h2
  %Equal.sym(Nat, d2, Nat.add(d, M.ones(b)), ed) : Tall({NA}, c2, s2, y2, _, Nat.add(v2, Nat.mul(40n, o2)))
  ((shown_melt(m, bc, c0, c, c2, y, y2, d, M.ones(b), ey, uc, one_most(b), hc), shown_melt(m, bs, s0, s, s2, y, y2, d, M.ones(b), ey, us, one_most(b), hs)),
    (why_melt(m, k, warm, bc, bs, c, s, c2, s2, y, y2, d, b, ey, lc, ls, did, hy), honest_melt(t, w0, d, M.ones(b), 0n, v, v2, o, o2, hw, so, hh)))

# ---- Any other block's turn ----

# Nothing changes in the line, or it turns out to have plenty.
def Line(+m: Nat, +b: Nat, +s: Nat, +s2: Nat, +y: Nat) -> Data:
  M.Both(T.Le(s2, s), St.OneOf({{s2 == s : Nat}}, T.Le(Nat.add(Nat.mul(m, b), Nat.mul(m, y)), s2)))

def shown_on(+m: Nat, +b: Nat, +s0: Nat, +s: Nat, +s2: Nat, +y: Nat, +d: Nat, l: Line(m, b, s, s2, y), h: Shown(m, b, s0, s, y, d)) -> Shown(m, b, s0, s2, y, d):
  (le, ei) = l
  match ei:
    case Inl{{e}}:
      %Equal.sym(Nat, s2, s, e) : Shown(m, b, s0, _, y, d)
      h
    case Inr{{x}}:
      Inr{{x}}

def why_on(+m: Nat, +k: Nat, +warm: Bool, +bc: Nat, +bs: Nat, +c: Nat, +s: Nat, +c2: Nat, +s2: Nat, +y: Nat, +d: Nat, +lc: T.Le(c2, c), +ls: T.Le(s2, s), h: Why(m, k, warm, bc, bs, c, s, y, d)) -> Why(m, k, warm, bc, bs, c2, s2, y, d):
  match h:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{x}}:
      Inr{{why_keep(m, bc, bs, c, s, c2, s2, warm, lc, ls, x)}}

def honest_on(t: M.Timing, +a: Nat, +w: Nat, +w2: Nat, +le: T.Le(w, w2), +h: Bk.Honest(t, a, w)) -> Bk.Honest(t, a, w2):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      A.le_trans(a, w, w2, h, le)

law tall_on:
'''+"".join(f"  for {x}\n" for x in (NUM+", +c: Nat, +s: Nat, +y: Nat, +d: Nat, +w: Nat, +c2: Nat, +s2: Nat, +y2: Nat, +d2: Nat, +w2: Nat").split(", "))+f'''  for +lc: Line(m, bc, c, c2, y)
  for +ls: Line(m, bs, s, s2, y)
  for +ey: {{y2 == y : Nat}}
  for +ed: {{d2 == d : Nat}}
  for +hw: T.Le(w, w2)
  for h: Tall({NA}, c, s, y, d, w)
  Tall({NA}, c2, s2, y2, d2, w2)

def tall_on({NA}, c, s, y, d, w, c2, s2, y2, d2, w2, lc, ls, ey, ed, hw, h):
  (h1, h2) = h
  (hc, hs) = h1
  (hy, hh) = h2
  %Equal.sym(Nat, y2, y, ey) : Tall({NA}, c2, s2, _, d2, w2)
  %Equal.sym(Nat, d2, d, ed) : Tall({NA}, c2, s2, y, _, w2)
  ((shown_on(m, bc, c0, c, c2, y, d, lc, hc), shown_on(m, bs, s0, s, s2, y, d, ls, hs)),
    (why_on(m, k, warm, bc, bs, c, s, c2, s2, y, d, M.fst(T.Le(c2, c), St.OneOf({{c2 == c : Nat}}, T.Le(Nat.add(Nat.mul(m, bc), Nat.mul(m, y)), c2)), lc), M.fst(T.Le(s2, s), St.OneOf({{s2 == s : Nat}}, T.Le(Nat.add(Nat.mul(m, bs), Nat.mul(m, y)), s2)), ls), hy),
      honest_on(t, Nat.add(w0, d), w, w2, hw, hh)))
'''
H=H.replace(", +w: Nat, +v: Nat, +v2: Nat, +o",", +v: Nat, +v2: Nat, +o").replace("M.ones(b), 0n, v,","M.ones(b), v,").replace(", +ks: {k == Nat.add(0n, k) : Nat}","")
H=H.replace("def tall_new(",'''def add_mul(+m: Nat, +a: Nat) -> T.Le(a, Nat.add(a, Nat.mul(m, 0n))):
  A.le_add_r(a, Nat.mul(m, 0n))

def honest_new(t: M.Timing, +w: Nat) -> Bk.Honest(t, Nat.add(w, 0n), w):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      A.le_of_eq(Nat.add(w, 0n), w, A.add_zero(w))

def tall_new(''',1)
H=H.replace("def shown_melt(",'''def one_most(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def plenty(+m: Nat, +mb: Nat, +s: Nat, +s2: Nat, +y: Nat, +n: Nat, +le: T.Le(s, Nat.add(s2, Nat.mul(m, n))), +one: T.Le(n, 1n), +x: T.Le(Nat.add(mb, Nat.mul(m, 1n+y)), s)) -> T.Le(Nat.add(mb, Nat.mul(m, y)), s2):
  +u = {(%A.mul_one(m) : T.Le(Nat.mul(m, n), _)
    A.mul_le_mul_l(m, n, 1n, one)) : T.Le(Nat.mul(m, n), m)}
  +z = {(%A.mul_succ(m, y) : T.Le(Nat.add(mb, _), s)
    x) : T.Le(Nat.add(mb, MS), s)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{4n}}], [mb, Nat.mul(m, y), s, s2, m, Nat.mul(m, n)], (z, (le, (u, Unit{}))), {==})

def shown_melt(''',1)
open('/home/user/mindustry-wiki/model/AutoTall.bend','w').write(H.replace("MS)","Nat.add(m, Nat.mul(m, y)))"))
