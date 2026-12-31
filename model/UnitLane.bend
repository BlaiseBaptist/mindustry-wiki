import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T
import ./UnitMachine.bend as U

# One inlet of a unit factory (UnitMachine) keeps up with what is asked of it.
#
# What is counted for one inlet, in 1/d of an item, d the denominator of the request:
#   x    what has been asked for: gg a tick
#   q    the items that came past the inlet: used, in stock and on the belt
#   g    what the inlet owes (AnySupply.owed): less than one item
#   a    what one unit takes
# Two facts hold after every tick, and one of them always gives the next:
#   Come    x + 4 d <= d (q + waiting) + d a + g        counts what the outside brings
#   Serve   7 x + gg wait + 14 d <= 7 d q + 7 d a       counts what the belt takes, 7 steps a tick
# wait: the steps until the belt has a gap again. If five items wait the outside owes nothing
# and Serve gives Come; if none waits Come gives Serve.

def Le(a: Nat, b: Nat) -> Data:
  {Nat.is_le(a, b) == True{} : Bool}

# ---- Subtraction ----

def sub_ge(+a: Nat, +k: Nat) -> Le(a, Nat.add(k, Nat.sub(a, k))):
  match a k:
    case 0n _:
      A.zero_le(Nat.add(k, Nat.sub(0n, k)))
    case 1n+b 0n:
      A.le_refl(1n+b)
    case 1n+b 1n+j:
      sub_ge(b, j)

def sub_le(+a: Nat, +k: Nat, +b: Nat, h: Le(a, Nat.add(k, b))) -> Le(Nat.sub(a, k), b):
  match a k:
    case 0n 0n:
      h
    case 0n 1n+j:
      A.zero_le(b)
    case 1n+c 0n:
      h
    case 1n+c 1n+j:
      sub_le(c, j, b, h)

def sub_back(+a: Nat, +k: Nat, +h: Le(k, a)) -> Le(Nat.add(k, Nat.sub(a, k)), a):
  match a k:
    case 0n 0n:
      {==}
    case 0n 1n+j:
      h
    case 1n+b 0n:
      A.le_refl(1n+b)
    case 1n+b 1n+j:
      sub_back(b, j, h)

def max_le(+a: Nat, +b: Nat, +c: Nat, +x: Le(a, c), +y: Le(b, c)) -> Le(Nat.max(a, b), c):
  match a b c:
    case 0n _ _:
      y
    case 1n+i 0n _:
      x
    case 1n+i 1n+j 0n:
      x
    case 1n+i 1n+j 1n+k:
      max_le(i, j, k, x, y)

def max_ge(+a: Nat, +b: Nat) -> Le(b, Nat.max(a, b)):
  match a b:
    case 0n _:
      A.le_refl(b)
    case 1n+i 0n:
      {==}
    case 1n+i 1n+j:
      max_ge(i, j)

# ---- The belt ----

# The last item's way to the end; a free belt counts as 0.
def last(b: U.Belt) -> Nat:
  match b:
    case U.B0{}:
      0n
    case U.B1{p}:
      p
    case U.B2{p, q}:
      q
    case U.B3{p, q, r}:
      r

def wait(b: U.Belt) -> Nat:
  Nat.sub(last(b), 113n)

def Spaced(b: U.Belt) -> Data:
  match b:
    case U.B0{}:
      Unit
    case U.B1{p}:
      Unit
    case U.B2{p, q}:
      Le(Nat.add(80n, p), q)
    case U.B3{p, +q, r}:
      M.Both(Le(Nat.add(80n, p), q), Le(Nat.add(80n, q), r))

# A move takes an item 7 further or to the end.
def on_le(+p: Nat) -> Le(U.on(p), p):
  sub_le(p, 7n, p, T.lin(T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.V{0n}}}, [], [p], Unit{}, {==}))

def on_far(+p: Nat, +h: Le(7n, p)) -> Le(Nat.add(7n, U.on(p)), p):
  sub_back(p, 7n, h)

# An item keeps 80 behind the one before it.
def behind(+q: Nat, +u: Nat) -> Le(Nat.add(80n, u), U.after(q, u)):
  max_ge(Nat.sub(q, 7n), Nat.add(80n, u))

def behind_le(+p: Nat, +q: Nat, +h: Le(Nat.add(80n, p), q)) -> Le(U.after(q, U.on(p)), q):
  max_le(Nat.sub(q, 7n), Nat.add(80n, U.on(p)), q, on_le(q),
    T.lin(T.Claim{T.Plus{T.K{80n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{80n}, T.V{2n}}, T.V{1n}}], [U.on(p), q, p], (on_le(p), (h, Unit{})), {==}))

def up_far_go(+q: Nat, +m: Nat, +le: Le(m, Nat.sub(q, 7n)), +far: Le(87n, q)) -> Le(Nat.add(7n, m), q):
  T.lin(T.Claim{T.Plus{T.K{7n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{7n}, T.V{2n}}, T.V{1n}}], [m, q, U.on(q)], (le, (on_far(q, T.lin(T.Claim{T.K{7n}, T.V{0n}}, [T.Claim{T.K{87n}, T.V{0n}}], [q], (far, Unit{}), {==})), Unit{})), {==})

def up_far(+q: Nat, +u: Nat, +h: Le(Nat.add(87n, u), q), +far: Le(87n, q)) -> Le(Nat.add(7n, U.after(q, u)), q):
  +g = {sub_ge(q, 7n) : Le(q, Nat.add(7n, U.on(q)))}
  up_far_go(q, U.after(q, u), max_le(Nat.sub(q, 7n), Nat.add(80n, u), Nat.sub(q, 7n), A.le_refl(Nat.sub(q, 7n)),
    T.lin(T.Claim{T.Plus{T.K{80n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{2n}, T.Plus{T.K{7n}, T.V{1n}}}, T.Claim{T.Plus{T.K{87n}, T.V{0n}}, T.V{2n}}], [u, U.on(q), q], (g, (h, Unit{})), {==})), far)

def third_far(+q: Nat, +r: Nat, +u: Nat, +h: Le(Nat.add(80n, q), r), +on: Le(Nat.add(7n, u), q), +far: Le(87n, r)) -> Le(Nat.add(7n, U.after(r, u)), r):
  up_far(r, u, T.lin(T.Claim{T.Plus{T.K{87n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.K{80n}, T.V{2n}}, T.V{1n}}, T.Claim{T.Plus{T.K{7n}, T.V{0n}}, T.V{2n}}], [u, r, q], (h, (on, Unit{})), {==}), far)

def behind_far_go(+p: Nat, +q: Nat, +h: Le(Nat.add(80n, p), q), +far: Le(87n, q), o: Le(7n, p) | {Nat.is_lt(p, 7n) == True{} : Bool}) ->
    Le(Nat.add(7n, U.after(q, U.on(p))), q):
  match o:
    case Inl{+on}:
      third_far(p, q, U.on(p), h, on_far(p, on), far)
    case Inr{+at}:
      +z = {sub_le(p, 7n, 0n, T.lin(T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.K{0n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.K{7n}}], [p], (A.succ_le_of_lt(p, 7n, at), Unit{}), {==})) : Le(U.on(p), 0n)}
      up_far(q, U.on(p), T.lin(T.Claim{T.Plus{T.K{87n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.K{87n}, T.V{1n}}], [U.on(p), q], (z, (far, Unit{})), {==}), far)

# An item that keeps its distance moves 7 too, if it isn't near the end.
def behind_far(+p: Nat, +q: Nat, +h: Le(Nat.add(80n, p), q), +far: Le(87n, q)) -> Le(Nat.add(7n, U.after(q, U.on(p))), q):
  behind_far_go(p, q, h, far, A.le_or_gt(7n, p))

# The wait goes down with the way.
def wait_low(+m: Nat, +l: Nat, +h: Le(m, l)) -> Le(Nat.sub(m, 113n), Nat.sub(l, 113n)):
  sub_le(m, 113n, Nat.sub(l, 113n), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{113n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.K{113n}, T.V{1n}}}], [m, Nat.sub(l, 113n), l], (h, (sub_ge(l, 113n), Unit{})), {==}))

def wait_fast_go(+m: Nat, +l: Nat, +w: Nat, +h: Le(Nat.add(7n, m), l), +g: Le(l, Nat.add(113n, w)), d: &k:Nat -> {Nat.add(7n, k) == w : Nat}) ->
    Le(Nat.add(7n, Nat.sub(m, 113n)), w):
  (+k, e0) = d
  +e = {e0 : {Nat.add(7n, k) == w : Nat}}
  +f = {(%Equal.sym(Nat, Nat.add(7n, k), w, e) : Le(l, Nat.add(113n, _)); g) : Le(l, Nat.add(113n, Nat.add(7n, k)))}
  %e : Le(Nat.add(7n, Nat.sub(m, 113n)), _)
  +c = {sub_le(m, 113n, k, T.lin(T.Claim{T.V{0n}, T.Plus{T.K{113n}, T.V{1n}}}, [T.Claim{T.Plus{T.K{7n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.K{113n}, T.Plus{T.K{7n}, T.V{1n}}}}], [m, k, l], (h, (f, Unit{})), {==})) : Le(Nat.sub(m, 113n), k)}
  T.lin(T.Claim{T.Plus{T.K{7n}, T.V{0n}}, T.Plus{T.K{7n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [Nat.sub(m, 113n), k], (c, Unit{}), {==})

def wait_fast(+m: Nat, +l: Nat, +tall: Le(121n, l), +h: Le(Nat.add(7n, m), l)) -> Le(Nat.add(7n, Nat.sub(m, 113n)), Nat.sub(l, 113n)):
  +g = {sub_ge(l, 113n) : Le(l, Nat.add(113n, Nat.sub(l, 113n)))}
  wait_fast_go(m, l, Nat.sub(l, 113n), h, g, A.le_diff(7n, Nat.sub(l, 113n),
    T.lin(T.Claim{T.K{7n}, T.V{0n}}, [T.Claim{T.V{1n}, T.Plus{T.K{113n}, T.V{0n}}}, T.Claim{T.K{121n}, T.V{1n}}], [Nat.sub(l, 113n), l], (g, (tall, Unit{})), {==})))

# ---- One move ----

def held(+used: Nat, s: U.Side) -> Nat:
  match s:
    case U.Side{stock, b}:
      Nat.add(used, Nat.add(stock, U.count(b)))

# Nothing is lost on the way.
def moved_held(g: Bool, +used: Nat, +stock: Nat, b: U.Belt) -> {held(used, U.moved(g, stock, b)) == Nat.add(used, Nat.add(stock, U.count(b))) : Nat}:
  match g b:
    case True{} U.B0{}:
      {==}
    case True{} U.B1{p}:
      Equal.cong(Nat, Nat, z => Nat.add(used, z), 1n+Nat.add(stock, 0n), Nat.add(stock, 1n), Equal.sym(Nat, Nat.add(stock, 1n), 1n+Nat.add(stock, 0n), A.add_succ(stock, 0n)))
    case True{} U.B2{p, q}:
      Equal.cong(Nat, Nat, z => Nat.add(used, z), 1n+Nat.add(stock, 1n), Nat.add(stock, 2n), Equal.sym(Nat, Nat.add(stock, 2n), 1n+Nat.add(stock, 1n), A.add_succ(stock, 1n)))
    case True{} U.B3{p, q, r}:
      Equal.cong(Nat, Nat, z => Nat.add(used, z), 1n+Nat.add(stock, 2n), Nat.add(stock, 3n), Equal.sym(Nat, Nat.add(stock, 3n), 1n+Nat.add(stock, 2n), A.add_succ(stock, 2n)))
    case False{} U.B0{}:
      {==}
    case False{} U.B1{p}:
      {==}
    case False{} U.B2{p, q}:
      {==}
    case False{} U.B3{p, q, r}:
      {==}

def moved_spaced(g: Bool, stock: Nat, b: U.Belt, +s: Spaced(b)) -> Spaced(U.belt_of(U.moved(g, stock, b))):
  match g b:
    case True{} U.B0{}:
      Unit{}
    case True{} U.B1{p}:
      Unit{}
    case True{} U.B2{p, q}:
      Unit{}
    case True{} U.B3{p, +q, +r}:
      behind(r, U.on(q))
    case False{} U.B0{}:
      Unit{}
    case False{} U.B1{p}:
      Unit{}
    case False{} U.B2{+p, +q}:
      behind(q, U.on(p))
    case False{} U.B3{+p, +q, +r}:
      (behind(q, U.on(p)), behind(r, U.after(q, U.on(p))))

def behind_low(+r: Nat, +u: Nat, +q: Nat, +h: Le(Nat.add(80n, q), r), +le: Le(u, q)) -> Le(U.after(r, u), r):
  max_le(Nat.sub(r, 7n), Nat.add(80n, u), r, on_le(r), T.lin(T.Claim{T.Plus{T.K{80n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{80n}, T.V{2n}}, T.V{1n}}], [u, r, q], (le, (h, Unit{})), {==}))

def moved_low(g: Bool, stock: Nat, b: U.Belt, +s: Spaced(b)) -> Le(last(U.belt_of(U.moved(g, stock, b))), last(b)):
  match g b:
    case True{} U.B0{}:
      {==}
    case True{} U.B1{+p}:
      A.zero_le(p)
    case True{} U.B2{p, +q}:
      on_le(q)
    case True{} U.B3{+p, +q, +r}:
      (s1, +s2) = s
      behind_low(r, U.on(q), q, s2, on_le(q))
    case False{} U.B0{}:
      {==}
    case False{} U.B1{+p}:
      on_le(p)
    case False{} U.B2{+p, +q}:
      behind_low(q, U.on(p), p, s, on_le(p))
    case False{} U.B3{+p, +q, +r}:
      (+s1, +s2) = s
      behind_low(r, U.after(q, U.on(p)), q, s2, behind_low(q, U.on(p), p, s1, on_le(p)))

# The belt can't move: three items on it and the factory full.
def Stuck(room: Nat, stock: Nat, b: U.Belt) -> Data:
  M.Both(Le(room, stock), {U.count(b) == 3n : Nat})

def near_end(+p: Nat, +q: Nat, +r: Nat, +room: Nat, +stock: Nat, +s1: Le(Nat.add(80n, p), q), +s2: Le(Nat.add(80n, q), r), +tall: Le(121n, r),
  +e: {(Nat.is_le(p, 7n) && Nat.is_lt(stock, room)) == False{} : Bool}, o: Le(p, 7n) | {Nat.is_lt(7n, p) == True{} : Bool}) ->
    Le(Nat.add(7n, U.after(r, U.after(q, U.on(p)))), r) | Stuck(room, stock, U.B3{p, q, r}):
  match o:
    case Inl{+low}:
      Inr{(A.le_of_lt_false(stock, room, (%low : {(_ && Nat.is_lt(stock, room)) == False{} : Bool}; e)), {==})}
    case Inr{+far}:
      +f = {A.succ_le_of_lt(7n, p, far) : Le(8n, p)}
      +q1 = {behind_far(p, q, s1, T.lin(T.Claim{T.K{87n}, T.V{0n}}, [T.Claim{T.K{8n}, T.V{1n}}, T.Claim{T.Plus{T.K{80n}, T.V{1n}}, T.V{0n}}], [q, p], (f, (s1, Unit{})), {==})) : Le(Nat.add(7n, U.after(q, U.on(p))), q)}
      Inl{third_far(q, r, U.after(q, U.on(p)), s2, q1, T.lin(T.Claim{T.K{87n}, T.V{0n}}, [T.Claim{T.K{121n}, T.V{0n}}], [r], (tall, Unit{}), {==}))}

def moved_fast(g: Bool, +room: Nat, +stock: Nat, b: U.Belt, +s: Spaced(b), +tall: Le(121n, last(b)), +e: {U.goes(room, stock, b) == g : Bool}) ->
    Le(Nat.add(7n, last(U.belt_of(U.moved(g, stock, b)))), last(b)) | Stuck(room, stock, b):
  match g b:
    case True{} U.B0{}:
      Empty.absurd(Le(7n, 0n) | Stuck(room, stock, U.B0{}), A.false_true(tall))
    case True{} U.B1{+p}:
      Inl{T.lin(T.Claim{T.K{7n}, T.V{0n}}, [T.Claim{T.K{121n}, T.V{0n}}], [p], (tall, Unit{}), {==})}
    case True{} U.B2{p, +q}:
      Inl{on_far(q, T.lin(T.Claim{T.K{7n}, T.V{0n}}, [T.Claim{T.K{121n}, T.V{0n}}], [q], (tall, Unit{}), {==}))}
    case True{} U.B3{p, +q, +r}:
      (s1, +s2) = s
      Inl{behind_far(q, r, s2, T.lin(T.Claim{T.K{87n}, T.V{0n}}, [T.Claim{T.K{121n}, T.V{0n}}], [r], (tall, Unit{}), {==}))}
    case False{} U.B0{}:
      Empty.absurd(Le(7n, 0n) | Stuck(room, stock, U.B0{}), A.false_true(tall))
    case False{} U.B1{+p}:
      Inl{on_far(p, T.lin(T.Claim{T.K{7n}, T.V{0n}}, [T.Claim{T.K{121n}, T.V{0n}}], [p], (tall, Unit{}), {==}))}
    case False{} U.B2{+p, +q}:
      Inl{behind_far(p, q, s, T.lin(T.Claim{T.K{87n}, T.V{0n}}, [T.Claim{T.K{121n}, T.V{0n}}], [q], (tall, Unit{}), {==}))}
    case False{} U.B3{+p, +q, +r}:
      (+s1, +s2) = s
      near_end(p, q, r, room, stock, s1, s2, tall, e, A.le_or_gt(p, 7n))

# ---- The two facts ----

# x + 4 d <= d (q + waiting) + d a + g
def Come(+d: Nat, +a: Nat, +x: Nat, +g: Nat, +all: Nat) -> Data:
  Le(Nat.add(x, Nat.mul(4n, d)), Nat.add(Nat.add(Nat.mul(d, all), Nat.mul(d, a)), g))

# 7 x + gg wait + more + 14 d <= 7 d q + 7 d a
def Serve(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +more: Nat, +w: Nat, +q: Nat) -> Data:
  Le(Nat.add(Nat.add(Nat.add(Nat.mul(7n, x), Nat.mul(gg, w)), more), Nat.mul(14n, d)), Nat.add(Nat.mul(7n, Nat.mul(d, q)), Nat.mul(7n, Nat.mul(d, a))))

def cut_go(+k: Nat, +a: Nat, +b: Nat, +h: Le(Nat.mul(1n+k, a), Nat.mul(1n+k, b)), o: Le(a, b) | {Nat.is_lt(b, a) == True{} : Bool}) -> Le(a, b):
  match o:
    case Inl{y}:
      y
    case Inr{+gt}:
      Empty.absurd(Le(a, b), A.lt_not_le(Nat.mul(1n+k, b), Nat.mul(1n+k, a), A.mul_lt_mul_l(k, b, a, gt), h))

# Cancel a factor.
def cut(+k: Nat, +a: Nat, +b: Nat, +h: Le(Nat.mul(1n+k, a), Nat.mul(1n+k, b))) -> Le(a, b):
  cut_go(k, a, b, h, A.le_or_gt(a, b))

def come_none(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +g: Nat, +all: Nat, +h: Come(d, a, x, g, all)) -> Come(d, a, Nat.add(gg, x), Nat.add(gg, g), all):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{0n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{1n}, T.Times{4n, T.V{2n}}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}], [gg, x, d, Nat.mul(d, all), Nat.mul(d, a), g], (h, Unit{}), {==})

def come_one(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +g: Nat, +all: Nat, +h: Come(d, a, x, g, all)) ->
    Come(d, a, Nat.add(gg, x), Nat.sub(Nat.add(gg, g), d), 1n+all):
  %Equal.sym(Nat, Nat.mul(d, 1n+all), Nat.add(d, Nat.mul(d, all)), A.mul_succ(d, all)) :
    Le(Nat.add(Nat.add(gg, x), Nat.mul(4n, d)), Nat.add(Nat.add(_, Nat.mul(d, a)), Nat.sub(Nat.add(gg, g), d)))
  +o = {sub_ge(Nat.add(gg, g), d) : Le(Nat.add(gg, g), Nat.add(d, Nat.sub(Nat.add(gg, g), d)))}
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{1n}, T.Times{4n, T.V{2n}}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{6n}}}, T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.Plus{T.V{2n}, T.V{5n}}}], [gg, x, d, Nat.mul(d, all), Nat.mul(d, a), Nat.sub(Nat.add(gg, g), d), g], (h, (o, Unit{})), {==})

# Five wait: the outside owes nothing any more.
def come_full(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +m: Nat, +w: Nat, +p: Nat, +q: Nat, +h: Serve(gg, d, a, x, m, w, p), +le: Le(p, q), +low: Le(gg, d)) ->
    Come(d, a, Nat.add(gg, x), 0n, Nat.add(q, 5n)):
  %Equal.sym(Nat, Nat.mul(d, Nat.add(q, 5n)), Nat.add(Nat.mul(d, q), Nat.mul(d, 5n)), A.mul_add(d, q, 5n)) :
    Le(Nat.add(Nat.add(gg, x), Nat.mul(4n, d)), Nat.add(Nat.add(_, Nat.mul(d, a)), 0n))
  %Equal.sym(Nat, Nat.mul(d, 5n), Nat.mul(5n, d), A.mul_comm(d, 5n)) :
    Le(Nat.add(Nat.add(gg, x), Nat.mul(4n, d)), Nat.add(Nat.add(Nat.add(Nat.mul(d, q), _), Nat.mul(d, a)), 0n))
  +mono = {A.mul_le_mul_l(d, p, q, le) : Le(Nat.mul(d, p), Nat.mul(d, q))}
  cut(6n, Nat.add(Nat.add(gg, x), Nat.mul(4n, d)), Nat.add(Nat.add(Nat.add(Nat.mul(d, q), Nat.mul(5n, d)), Nat.mul(d, a)), 0n),
    T.lin(T.Claim{T.Times{7n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{4n, T.V{2n}}}}, T.Times{7n, T.Plus{T.Plus{T.Plus{T.V{3n}, T.Times{5n, T.V{2n}}}, T.V{4n}}, T.K{0n}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{7n, T.V{1n}}, T.V{5n}}, T.V{6n}}, T.Times{14n, T.V{2n}}}, T.Plus{T.Times{7n, T.V{7n}}, T.Times{7n, T.V{4n}}}}, T.Claim{T.V{7n}, T.V{3n}}, T.Claim{T.V{7n}, T.V{3n}}, T.Claim{T.V{7n}, T.V{3n}}, T.Claim{T.V{7n}, T.V{3n}}, T.Claim{T.V{7n}, T.V{3n}}, T.Claim{T.V{7n}, T.V{3n}}, T.Claim{T.V{7n}, T.V{3n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}], [gg, x, d, Nat.mul(d, q), Nat.mul(d, a), Nat.mul(gg, w), m, Nat.mul(d, p)], (h, (mono, (mono, (mono, (mono, (mono, (mono, (mono, (low, (low, (low, (low, (low, (low, (low, Unit{}))))))))))))))), {==}))

# The belt took one.
def serve_took(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +w: Nat, +w2: Nat, +m: Nat, +q: Nat, +h: Serve(gg, d, a, x, m, w, q), +le: Le(w2, 87n), +rate: Le(Nat.mul(101n, gg), Nat.mul(7n, d))) ->
    Serve(gg, d, a, x, 0n, w2, 1n+q):
  %Equal.sym(Nat, Nat.mul(d, 1n+q), Nat.add(d, Nat.mul(d, q)), A.mul_succ(d, q)) :
    Le(Nat.add(Nat.add(Nat.add(Nat.mul(7n, x), Nat.mul(gg, w2)), 0n), Nat.mul(14n, d)), Nat.add(Nat.mul(7n, _), Nat.mul(7n, Nat.mul(d, a))))
  +t = {(%A.mul_comm(gg, 87n) : Le(Nat.mul(gg, w2), _); A.mul_le_mul_l(gg, w2, 87n, le)) : Le(Nat.mul(gg, w2), Nat.mul(87n, gg))}
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{7n, T.V{0n}}, T.V{1n}}, T.K{0n}}, T.Times{14n, T.V{2n}}}, T.Plus{T.Times{7n, T.Plus{T.V{2n}, T.V{3n}}}, T.Times{7n, T.V{4n}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{7n, T.V{0n}}, T.V{5n}}, T.V{6n}}, T.Times{14n, T.V{2n}}}, T.Plus{T.Times{7n, T.V{3n}}, T.Times{7n, T.V{4n}}}}, T.Claim{T.V{1n}, T.Times{87n, T.V{7n}}}, T.Claim{T.Times{101n, T.V{7n}}, T.Times{7n, T.V{2n}}}], [x, Nat.mul(gg, w2), d, Nat.mul(d, q), Nat.mul(d, a), Nat.mul(gg, w), m, gg], (h, (t, (rate, Unit{}))), {==})

# Nothing waits: all that was asked for has come, up to one item.
def serve_dry(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +g: Nat, +w: Nat, +q: Nat, +h: Come(d, a, Nat.add(gg, x), g, Nat.add(q, 0n)), +owe: Le(Nat.add(1n, g), d),
  +le: Le(w, 7n), +low: Le(gg, d)) -> Serve(gg, d, a, x, Nat.mul(7n, gg), w, q):
  +h2 = {(%A.add_zero(q) : Come(d, a, Nat.add(gg, x), g, _); h) : Come(d, a, Nat.add(gg, x), g, q)}
  +t = {(%A.mul_comm(gg, 7n) : Le(Nat.mul(gg, w), _); A.mul_le_mul_l(gg, w, 7n, le)) : Le(Nat.mul(gg, w), Nat.mul(7n, gg))}
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{7n, T.V{0n}}, T.V{1n}}, T.Times{7n, T.V{2n}}}, T.Times{14n, T.V{3n}}}, T.Plus{T.Times{7n, T.V{4n}}, T.Times{7n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.Times{4n, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.Times{4n, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.Times{4n, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.Times{4n, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.Times{4n, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.Times{4n, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.Times{4n, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Claim{T.Plus{T.K{1n}, T.V{6n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{6n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{6n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{6n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{6n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{6n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{6n}}, T.V{3n}}, T.Claim{T.V{1n}, T.Times{7n, T.V{2n}}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}], [x, Nat.mul(gg, w), gg, d, Nat.mul(d, q), Nat.mul(d, a), g], (h2, (h2, (h2, (h2, (h2, (h2, (h2, (owe, (owe, (owe, (owe, (owe, (owe, (owe, (t, (low, (low, (low, (low, (low, (low, (low, Unit{})))))))))))))))))))))), {==})

# ---- After the move ----

# The belt was due no move, or it made one.
def serve_calm(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +w: Nat, +w2: Nat, +q: Nat, +h: Serve(gg, d, a, x, Nat.mul(7n, gg), w, q), +le: Le(w2, w)) ->
    Serve(gg, d, a, Nat.add(gg, x), 0n, w2, q):
  +t = {A.mul_le_mul_l(gg, w2, w, le) : Le(Nat.mul(gg, w2), Nat.mul(gg, w))}
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{7n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.K{0n}}, T.Times{14n, T.V{3n}}}, T.Plus{T.Times{7n, T.V{4n}}, T.Times{7n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{7n, T.V{1n}}, T.V{6n}}, T.Times{7n, T.V{0n}}}, T.Times{14n, T.V{3n}}}, T.Plus{T.Times{7n, T.V{4n}}, T.Times{7n, T.V{5n}}}}, T.Claim{T.V{2n}, T.V{6n}}], [gg, x, Nat.mul(gg, w2), d, Nat.mul(d, q), Nat.mul(d, a), Nat.mul(gg, w)], (h, (t, Unit{})), {==})

def serve_fast(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +w: Nat, +w2: Nat, +q: Nat, +h: Serve(gg, d, a, x, 0n, w, q), +le: Le(Nat.add(7n, w2), w)) ->
    Serve(gg, d, a, Nat.add(gg, x), 0n, w2, q):
  +t = {(%A.mul_comm(gg, 7n) : Le(Nat.add(_, Nat.mul(gg, w2)), Nat.mul(gg, w))
      %A.mul_add(gg, 7n, w2) : Le(_, Nat.mul(gg, w))
      A.mul_le_mul_l(gg, Nat.add(7n, w2), w, le)) : Le(Nat.add(Nat.mul(7n, gg), Nat.mul(gg, w2)), Nat.mul(gg, w))}
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{7n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.K{0n}}, T.Times{14n, T.V{3n}}}, T.Plus{T.Times{7n, T.V{4n}}, T.Times{7n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{7n, T.V{1n}}, T.V{6n}}, T.K{0n}}, T.Times{14n, T.V{3n}}}, T.Plus{T.Times{7n, T.V{4n}}, T.Times{7n, T.V{5n}}}}, T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.V{2n}}, T.V{6n}}], [gg, x, Nat.mul(gg, w2), d, Nat.mul(d, q), Nat.mul(d, a), Nat.mul(gg, w)], (h, (t, Unit{})), {==})

# How far the factory can be behind when it is full: near is what Lag says of one item.
def Near(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +used: Nat) -> Data:
  Le(x, Nat.add(Nat.add(Nat.mul(d, used), Nat.mul(3n, Nat.mul(d, a))), gg))

def serve_stuck(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +w2: Nat, +used: Nat, +stock: Nat, +near: Near(gg, d, a, x, used), +two: Le(Nat.add(a, a), stock), +le: Le(w2, 87n),
  +rate: Le(Nat.mul(101n, gg), Nat.mul(7n, d))) -> Serve(gg, d, a, Nat.add(gg, x), 0n, w2, Nat.add(used, Nat.add(stock, 3n))):
  +t = {(%A.mul_comm(gg, 87n) : Le(Nat.mul(gg, w2), _); A.mul_le_mul_l(gg, w2, 87n, le)) : Le(Nat.mul(gg, w2), Nat.mul(87n, gg))}
  +s = {(%A.mul_add(d, a, a) : Le(_, Nat.mul(d, stock)); A.mul_le_mul_l(d, Nat.add(a, a), stock, two)) : Le(Nat.add(Nat.mul(d, a), Nat.mul(d, a)), Nat.mul(d, stock))}
  %Equal.sym(Nat, Nat.mul(d, Nat.add(used, Nat.add(stock, 3n))), Nat.add(Nat.mul(d, used), Nat.mul(d, Nat.add(stock, 3n))), A.mul_add(d, used, Nat.add(stock, 3n))) :
    Le(Nat.add(Nat.add(Nat.add(Nat.mul(7n, Nat.add(gg, x)), Nat.mul(gg, w2)), 0n), Nat.mul(14n, d)), Nat.add(Nat.mul(7n, _), Nat.mul(7n, Nat.mul(d, a))))
  %Equal.sym(Nat, Nat.mul(d, Nat.add(stock, 3n)), Nat.add(Nat.mul(d, stock), Nat.mul(d, 3n)), A.mul_add(d, stock, 3n)) :
    Le(Nat.add(Nat.add(Nat.add(Nat.mul(7n, Nat.add(gg, x)), Nat.mul(gg, w2)), 0n), Nat.mul(14n, d)), Nat.add(Nat.mul(7n, Nat.add(Nat.mul(d, used), _)), Nat.mul(7n, Nat.mul(d, a))))
  %Equal.sym(Nat, Nat.mul(d, 3n), Nat.mul(3n, d), A.mul_comm(d, 3n)) :
    Le(Nat.add(Nat.add(Nat.add(Nat.mul(7n, Nat.add(gg, x)), Nat.mul(gg, w2)), 0n), Nat.mul(14n, d)), Nat.add(Nat.mul(7n, Nat.add(Nat.mul(d, used), Nat.add(Nat.mul(d, stock), _))), Nat.mul(7n, Nat.mul(d, a))))
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{7n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.K{0n}}, T.Times{14n, T.V{3n}}}, T.Plus{T.Times{7n, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Times{3n, T.V{3n}}}}}, T.Times{7n, T.V{6n}}}}, [T.Claim{T.V{1n}, T.Plus{T.Plus{T.V{4n}, T.Times{3n, T.V{6n}}}, T.V{0n}}}, T.Claim{T.V{1n}, T.Plus{T.Plus{T.V{4n}, T.Times{3n, T.V{6n}}}, T.V{0n}}}, T.Claim{T.V{1n}, T.Plus{T.Plus{T.V{4n}, T.Times{3n, T.V{6n}}}, T.V{0n}}}, T.Claim{T.V{1n}, T.Plus{T.Plus{T.V{4n}, T.Times{3n, T.V{6n}}}, T.V{0n}}}, T.Claim{T.V{1n}, T.Plus{T.Plus{T.V{4n}, T.Times{3n, T.V{6n}}}, T.V{0n}}}, T.Claim{T.V{1n}, T.Plus{T.Plus{T.V{4n}, T.Times{3n, T.V{6n}}}, T.V{0n}}}, T.Claim{T.V{1n}, T.Plus{T.Plus{T.V{4n}, T.Times{3n, T.V{6n}}}, T.V{0n}}}, T.Claim{T.Plus{T.V{6n}, T.V{6n}}, T.V{5n}}, T.Claim{T.Plus{T.V{6n}, T.V{6n}}, T.V{5n}}, T.Claim{T.Plus{T.V{6n}, T.V{6n}}, T.V{5n}}, T.Claim{T.Plus{T.V{6n}, T.V{6n}}, T.V{5n}}, T.Claim{T.Plus{T.V{6n}, T.V{6n}}, T.V{5n}}, T.Claim{T.Plus{T.V{6n}, T.V{6n}}, T.V{5n}}, T.Claim{T.Plus{T.V{6n}, T.V{6n}}, T.V{5n}}, T.Claim{T.V{2n}, T.Times{87n, T.V{0n}}}, T.Claim{T.Times{101n, T.V{0n}}, T.Times{7n, T.V{3n}}}], [gg, x, Nat.mul(gg, w2), d, Nat.mul(d, used), Nat.mul(d, stock), Nat.mul(d, a)], (near, (near, (near, (near, (near, (near, (near, (s, (s, (s, (s, (s, (s, (s, (t, (rate, Unit{})))))))))))))))), {==})

# ---- What a starved factory shows ----

# Not enough for a unit in stock: no more than two units behind.
def starved(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +m: Nat, +w: Nat, +used: Nat, +stock: Nat, +n: Nat, +h: Serve(gg, d, a, x, m, w, Nat.add(used, Nat.add(stock, n))),
  +low: Le(Nat.add(1n, stock), a), +three: Le(n, 3n)) -> Le(x, Nat.add(Nat.mul(d, used), Nat.mul(2n, Nat.mul(d, a)))):
  +h2 = {(%A.mul_add(d, stock, n) : Le(Nat.add(Nat.add(Nat.add(Nat.mul(7n, x), Nat.mul(gg, w)), m), Nat.mul(14n, d)), Nat.add(Nat.mul(7n, Nat.add(Nat.mul(d, used), _)), Nat.mul(7n, Nat.mul(d, a))))
      %A.mul_add(d, used, Nat.add(stock, n)) : Le(Nat.add(Nat.add(Nat.add(Nat.mul(7n, x), Nat.mul(gg, w)), m), Nat.mul(14n, d)), Nat.add(Nat.mul(7n, _), Nat.mul(7n, Nat.mul(d, a))))
      h) : Le(Nat.add(Nat.add(Nat.add(Nat.mul(7n, x), Nat.mul(gg, w)), m), Nat.mul(14n, d)), Nat.add(Nat.mul(7n, Nat.add(Nat.mul(d, used), Nat.add(Nat.mul(d, stock), Nat.mul(d, n)))), Nat.mul(7n, Nat.mul(d, a))))}
  +s = {(%A.mul_succ(d, stock) : Le(_, Nat.mul(d, a)); A.mul_le_mul_l(d, 1n+stock, a, low)) : Le(Nat.add(d, Nat.mul(d, stock)), Nat.mul(d, a))}
  +t = {(%A.mul_comm(d, 3n) : Le(Nat.mul(d, n), _); A.mul_le_mul_l(d, n, 3n, three)) : Le(Nat.mul(d, n), Nat.mul(3n, d))}
  cut(6n, x, Nat.add(Nat.mul(d, used), Nat.mul(2n, Nat.mul(d, a))),
    T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Times{7n, T.Plus{T.V{1n}, T.Times{2n, T.V{2n}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{7n, T.V{0n}}, T.V{3n}}, T.V{4n}}, T.Times{14n, T.V{5n}}}, T.Plus{T.Times{7n, T.Plus{T.V{1n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Times{7n, T.V{2n}}}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.V{2n}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.V{2n}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.V{2n}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.V{2n}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.V{2n}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.V{2n}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.V{2n}}, T.Claim{T.V{7n}, T.Times{3n, T.V{5n}}}, T.Claim{T.V{7n}, T.Times{3n, T.V{5n}}}, T.Claim{T.V{7n}, T.Times{3n, T.V{5n}}}, T.Claim{T.V{7n}, T.Times{3n, T.V{5n}}}, T.Claim{T.V{7n}, T.Times{3n, T.V{5n}}}, T.Claim{T.V{7n}, T.Times{3n, T.V{5n}}}, T.Claim{T.V{7n}, T.Times{3n, T.V{5n}}}], [x, Nat.mul(d, used), Nat.mul(d, a), Nat.mul(gg, w), m, d, Nat.mul(d, stock), Nat.mul(d, n)], (h2, (s, (s, (s, (s, (s, (s, (s, (t, (t, (t, (t, (t, (t, (t, Unit{}))))))))))))))), {==}))

# ---- One inlet, one tick ----

# The numbers fit: the belt is quick enough, and the factory holds two units' worth.
def Fit(+gg: Nat, +d: Nat, +a: Nat, +room: Nat) -> Data:
  M.Both(Le(Nat.mul(101n, gg), Nat.mul(7n, d)), M.Both(Le(4n, a), Le(Nat.add(a, a), room)))

def fit_low(+gg: Nat, +d: Nat, +rate: Le(Nat.mul(101n, gg), Nat.mul(7n, d))) -> Le(gg, d):
  cut(6n, gg, d, T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, [T.Claim{T.Times{101n, T.V{0n}}, T.Times{7n, T.V{1n}}}], [gg, d], (rate, Unit{}), {==}))

def more(gap: Bool, gg: Nat) -> Nat:
  match gap:
    case True{}:
      Nat.mul(7n, gg)
    case False{}:
      0n

# Between two ticks. h: the items that came past the inlet.
def Safe(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +g: Nat, +h: Nat, +level: Nat, +b: U.Belt) -> Data:
  M.Both(Spaced(b), M.Both(Le(wait(b), 87n), M.Both(Come(d, a, x, g, Nat.add(h, level)), Serve(gg, d, a, x, 0n, wait(b), h))))

# After the inlet's part of a tick, before the belt has moved.
def Open(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +g: Nat, +h: Nat, +level: Nat, +b: U.Belt) -> Data:
  M.Both(Spaced(b), M.Both(Le(wait(b), 87n),
    M.Both(Come(d, a, Nat.add(gg, x), g, Nat.add(h, level)), Serve(gg, d, a, x, more(U.gap(b), gg), wait(b), h))))

def gap_wait(b: U.Belt, +e: M.Yes(U.gap(b))) -> Le(wait(b), 7n):
  match b:
    case U.B0{}:
      {==}
    case U.B1{+p}:
      sub_le(p, 113n, 7n, e)
    case U.B2{p, +q}:
      sub_le(q, 113n, 7n, e)
    case U.B3{p, q, r}:
      Empty.absurd(Le(wait(U.B3{p, q, r}), 7n), A.false_true(e))

def tall_nat(+p: Nat, +e: {Nat.is_le(p, 120n) == False{} : Bool}) -> Le(121n, p):
  A.succ_le_of_lt(120n, p, A.lt_of_le_false(p, 120n, e))

def no_gap(b: U.Belt, +s: Spaced(b), +e: {U.gap(b) == False{} : Bool}) -> Le(121n, last(b)):
  match b:
    case U.B0{}:
      Empty.absurd(Le(121n, 0n), A.true_false(e))
    case U.B1{+p}:
      tall_nat(p, e)
    case U.B2{p, +q}:
      tall_nat(q, e)
    case U.B3{+p, +q, +r}:
      (+s1, +s2) = s
      T.lin(T.Claim{T.K{121n}, T.V{0n}}, [T.Claim{T.Plus{T.K{80n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{80n}, T.V{2n}}, T.V{0n}}], [r, p, q], (s1, (s2, Unit{})), {==})

def push_spaced(b: U.Belt, +s: Spaced(b), +e: M.Yes(U.gap(b))) -> Spaced(U.push(b)):
  match b:
    case U.B0{}:
      Unit{}
    case U.B1{+p}:
      T.lin(T.Claim{T.Plus{T.K{80n}, T.V{0n}}, T.K{200n}}, [T.Claim{T.V{0n}, T.K{120n}}], [p], (e, Unit{}), {==})
    case U.B2{+p, +q}:
      (s, T.lin(T.Claim{T.Plus{T.K{80n}, T.V{0n}}, T.K{200n}}, [T.Claim{T.V{0n}, T.K{120n}}], [q], (e, Unit{}), {==}))
    case U.B3{p, q, r}:
      Empty.absurd(Spaced(U.push(U.B3{p, q, r})), A.false_true(e))

def push_wait(b: U.Belt, +e: M.Yes(U.gap(b))) -> Le(wait(U.push(b)), 87n):
  match b:
    case U.B0{}:
      {==}
    case U.B1{p}:
      {==}
    case U.B2{p, q}:
      {==}
    case U.B3{p, q, r}:
      Empty.absurd(Le(wait(U.push(U.B3{p, q, r})), 87n), A.false_true(e))

def push_gap(b: U.Belt, +e: M.Yes(U.gap(b))) -> {False{} == U.gap(U.push(b)) : Bool}:
  match b:
    case U.B0{}:
      {==}
    case U.B1{p}:
      {==}
    case U.B2{p, q}:
      {==}
    case U.B3{p, q, r}:
      {==}

def push_count(b: U.Belt, +e: M.Yes(U.gap(b))) -> {1n+U.count(b) == U.count(U.push(b)) : Nat}:
  match b:
    case U.B0{}:
      {==}
    case U.B1{p}:
      {==}
    case U.B2{p, q}:
      {==}
    case U.B3{p, q, r}:
      Empty.absurd({4n == 3n : Nat}, A.false_true(e))

def come_plain(came: Bool, +gg: Nat, +p: Nat, +a: Nat, +x: Nat, +g: Nat, +all: Nat, +old: Come(1n+p, a, x, g, all)) ->
    Come(1n+p, a, Nat.add(gg, x), S.owed(False{}, R.Rate{gg, p}, came, g), Nat.add(M.ones(came), all)):
  match came:
    case True{}:
      come_one(gg, 1n+p, a, x, g, all, old)
    case False{}:
      come_none(gg, 1n+p, a, x, g, all, old)

# What waits outside after the tick, and what is owed then.
def come_on(full: Bool, came: Bool, +gg: Nat, +p: Nat, +a: Nat, +x: Nat, +g: Nat, +m: Nat, +w: Nat, +h: Nat, +h2: Nat, +level: Nat, +rest: Nat,
  +e: {Nat.is_le(5n, rest) == full : Bool}, +all: {Nat.add(M.ones(came), Nat.add(h, level)) == Nat.add(h2, rest) : Nat}, +le: Le(h, h2), +low: Le(gg, 1n+p),
  +old: Come(1n+p, a, x, g, Nat.add(h, level)), +srv: Serve(gg, 1n+p, a, x, m, w, h)) ->
    Come(1n+p, a, Nat.add(gg, x), S.owed(Nat.is_le(5n, U.capped(full, rest)), R.Rate{gg, p}, came, g), Nat.add(h2, U.capped(full, rest))):
  match full:
    case True{}:
      come_full(gg, 1n+p, a, x, m, w, h, h2, srv, le, low)
    case False{}:
      %Equal.sym(Bool, Nat.is_le(5n, rest), False{}, e) : Come(1n+p, a, Nat.add(gg, x), S.owed(_, R.Rate{gg, p}, came, g), Nat.add(h2, rest))
      %all : Come(1n+p, a, Nat.add(gg, x), S.owed(False{}, R.Rate{gg, p}, came, g), _)
      come_plain(came, gg, p, a, x, g, Nat.add(h, level), old)

# The belt has no gap or nothing waits.
def not_taken(gp: Bool, +gg: Nat, +d: Nat, +a: Nat, +x: Nat, +g: Nat, +h: Nat, +all: Nat, +b: U.Belt, +eg: {U.gap(b) == gp : Bool},
  +no: {(gp && Nat.is_le(1n, all)) == False{} : Bool}, +owe: Le(Nat.add(1n, g), d), +low: Le(gg, d),
  +new: Come(d, a, Nat.add(gg, x), g, Nat.add(h, U.capped(Nat.is_le(5n, all), all))), +srv: Serve(gg, d, a, x, 0n, wait(b), h)) ->
    Serve(gg, d, a, x, more(gp, gg), wait(b), h):
  match gp:
    case False{}:
      srv
    case True{}:
      +z = {A.le_zero(all, A.le_of_lt_false(0n, all, (%Equal.sym(Bool, Nat.is_lt(0n, all), Nat.is_le(1n, all), A.lt_succ_le(0n, all)) : {_ == False{} : Bool}; no))) : {all == 0n : Nat}}
      serve_dry(gg, d, a, x, g, wait(b), h, (%z : Come(d, a, Nat.add(gg, x), g, Nat.add(h, U.capped(Nat.is_le(5n, _), _))); new), owe, gap_wait(b, eg), low)

# Loading: the inlet's item, the belt's take and the cap at five.
def load_side(take: Bool, b: U.Belt) -> U.Belt:
  match take:
    case True{}:
      U.push(b)
    case False{}:
      b

def load_rest(take: Bool, all: Nat) -> Nat:
  match take:
    case True{}:
      Nat.sub(all, 1n)
    case False{}:
      all

def load_level(+take: Bool, +all: Nat) -> Nat:
  U.capped(Nat.is_le(5n, load_rest(take, all)), load_rest(take, all))

def load_held(take: Bool, h: Nat) -> Nat:
  match take:
    case True{}:
      1n+h
    case False{}:
      h

def took_all(+h: Nat, all: Nat, +some: Le(1n, all)) -> {Nat.add(h, all) == Nat.add(1n+h, Nat.sub(all, 1n)) : Nat}:
  match all:
    case 0n:
      Empty.absurd({Nat.add(h, 0n) == 1n+Nat.add(h, 0n) : Nat}, A.false_true(some))
    case 1n+k:
      match k:
        case 0n:
          A.add_succ(h, 0n)
        case 1n+j:
          A.add_succ(h, 1n+j)

def open_go(take: Bool, +came: Bool, +gg: Nat, +p: Nat, +a: Nat, +x: Nat, +g: Nat, +h: Nat, +level: Nat, +b: U.Belt,
  +e: {(U.gap(b) && Nat.is_le(1n, Nat.add(M.ones(came), level))) == take : Bool}, +low: Le(gg, 1n+p), +rate: Le(Nat.mul(101n, gg), Nat.mul(7n, 1n+p)), +s: Safe(gg, 1n+p, a, x, g, h, level, b),
  +owe: Le(S.owed(Nat.is_le(5n, load_level(take, Nat.add(M.ones(came), level))), R.Rate{gg, p}, came, g), p)) ->
    Open(gg, 1n+p, a, x, S.owed(Nat.is_le(5n, load_level(take, Nat.add(M.ones(came), level))), R.Rate{gg, p}, came, g), load_held(take, h),
      load_level(take, Nat.add(M.ones(came), level)), load_side(take, b)):
  match take:
    case True{}:
      (+sp, r1) = s
      (+w87, r2) = r1
      (+come, +serve) = r2
      +gp = {M.left(U.gap(b), Nat.is_le(1n, Nat.add(M.ones(came), level)), e) : M.Yes(U.gap(b))}
      +some = {M.right(U.gap(b), Nat.is_le(1n, Nat.add(M.ones(came), level)), e) : Le(1n, Nat.add(M.ones(came), level))}
      (push_spaced(b, sp, gp), (push_wait(b, gp),
        (come_on(Nat.is_le(5n, Nat.sub(Nat.add(M.ones(came), level), 1n)), came, gg, p, a, x, g, 0n, wait(b), h, 1n+h, level, Nat.sub(Nat.add(M.ones(came), level), 1n), {==},
          Equal.trans(Nat, Nat.add(M.ones(came), Nat.add(h, level)), Nat.add(h, Nat.add(M.ones(came), level)), Nat.add(1n+h, Nat.sub(Nat.add(M.ones(came), level), 1n)),
            A.add_left_comm(M.ones(came), h, level), took_all(h, Nat.add(M.ones(came), level), some)), A.le_succ(h), low, come, serve),
          (%push_gap(b, gp) : Serve(gg, 1n+p, a, x, more(_, gg), wait(U.push(b)), 1n+h)
           serve_took(gg, 1n+p, a, x, wait(b), wait(U.push(b)), 0n, h, serve, push_wait(b, gp), rate)))))
    case False{}:
      (+sp, r1) = s
      (+w87, r2) = r1
      (+come, +serve) = r2
      +new = {come_on(Nat.is_le(5n, Nat.add(M.ones(came), level)), came, gg, p, a, x, g, 0n, wait(b), h, h, level, Nat.add(M.ones(came), level), {==},
        A.add_left_comm(M.ones(came), h, level), A.le_refl(h), low, come, serve) :
          Come(1n+p, a, Nat.add(gg, x), S.owed(Nat.is_le(5n, load_level(False{}, Nat.add(M.ones(came), level))), R.Rate{gg, p}, came, g), Nat.add(h, load_level(False{}, Nat.add(M.ones(came), level))))}
      (sp, (w87, (new, not_taken(U.gap(b), gg, 1n+p, a, x, S.owed(Nat.is_le(5n, load_level(False{}, Nat.add(M.ones(came), level))), R.Rate{gg, p}, came, g), h, Nat.add(M.ones(came), level), b, {==},
        e, owe, low, new, serve))))

def serve_tall(+gg: Nat, +d: Nat, +a: Nat, +x: Nat, +used: Nat, +room: Nat, +stock: Nat, +b: U.Belt, +g: Bool,
  +sp: Spaced(b), +w87: Le(wait(b), 87n), +serve: Serve(gg, d, a, x, 0n, wait(b), Nat.add(used, Nat.add(stock, U.count(b)))),
  +near: Near(gg, d, a, x, used), +two: Le(Nat.add(a, a), room), +rate: Le(Nat.mul(101n, gg), Nat.mul(7n, d)), +tall: Le(121n, last(b)),
  o: Le(Nat.add(7n, last(U.belt_of(U.moved(g, stock, b)))), last(b)) | Stuck(room, stock, b)) ->
    Serve(gg, d, a, Nat.add(gg, x), 0n, wait(U.belt_of(U.moved(g, stock, b))), Nat.add(used, Nat.add(stock, U.count(b)))):
  match o:
    case Inl{+fast}:
      serve_fast(gg, d, a, x, wait(b), wait(U.belt_of(U.moved(g, stock, b))), Nat.add(used, Nat.add(stock, U.count(b))), serve,
        wait_fast(last(U.belt_of(U.moved(g, stock, b))), last(b), tall, fast))
    case Inr{stuck}:
      (+top, c3) = stuck
      +three = {c3 : {U.count(b) == 3n : Nat}}
      %Equal.sym(Nat, U.count(b), 3n, three) : Serve(gg, d, a, Nat.add(gg, x), 0n, wait(U.belt_of(U.moved(g, stock, b))), Nat.add(used, Nat.add(stock, _)))
      serve_stuck(gg, d, a, x, wait(U.belt_of(U.moved(g, stock, b))), used, stock, near, A.le_trans(Nat.add(a, a), room, stock, two, top),
        A.le_trans(wait(U.belt_of(U.moved(g, stock, b))), wait(b), 87n, wait_low(last(U.belt_of(U.moved(g, stock, b))), last(b), moved_low(g, stock, b, sp)), w87), rate)

# The belt moves, or it is stuck with a full factory.
def serve_moved(gp: Bool, +gg: Nat, +d: Nat, +a: Nat, +x: Nat, +used: Nat, +room: Nat, +stock: Nat, +b: U.Belt, +g: Bool, +eg: {U.gap(b) == gp : Bool}, +e: {U.goes(room, stock, b) == g : Bool},
  +sp: Spaced(b), +w87: Le(wait(b), 87n), +serve: Serve(gg, d, a, x, more(gp, gg), wait(b), Nat.add(used, Nat.add(stock, U.count(b)))),
  +near: Near(gg, d, a, x, used), +two: Le(Nat.add(a, a), room), +rate: Le(Nat.mul(101n, gg), Nat.mul(7n, d))) ->
    Serve(gg, d, a, Nat.add(gg, x), 0n, wait(U.belt_of(U.moved(g, stock, b))), Nat.add(used, Nat.add(stock, U.count(b)))):
  match gp:
    case True{}:
      serve_calm(gg, d, a, x, wait(b), wait(U.belt_of(U.moved(g, stock, b))), Nat.add(used, Nat.add(stock, U.count(b))), serve,
        wait_low(last(U.belt_of(U.moved(g, stock, b))), last(b), moved_low(g, stock, b, sp)))
    case False{}:
      serve_tall(gg, d, a, x, used, room, stock, b, g, sp, w87, serve, near, two, rate, no_gap(b, sp, eg),
        moved_fast(g, room, stock, b, sp, no_gap(b, sp, eg), e))

def safe_moved(+g: Bool, +gg: Nat, +d: Nat, +a: Nat, +x: Nat, +o: Nat, +used: Nat, +room: Nat, +stock: Nat, +level: Nat, +b: U.Belt, +e: {U.goes(room, stock, b) == g : Bool},
  +s: Open(gg, d, a, x, o, Nat.add(used, Nat.add(stock, U.count(b))), level, b), +near: Near(gg, d, a, x, used), +fit: Fit(gg, d, a, room)) ->
    Safe(gg, d, a, Nat.add(gg, x), o, held(used, U.moved(g, stock, b)), level, U.belt_of(U.moved(g, stock, b))):
  (+sp, r1) = s
  (+w87, r2) = r1
  (+come, +serve) = r2
  (+rate, f1) = fit
  (+four, +two) = f1
  %Equal.sym(Nat, held(used, U.moved(g, stock, b)), Nat.add(used, Nat.add(stock, U.count(b))), moved_held(g, used, stock, b)) :
    Safe(gg, d, a, Nat.add(gg, x), o, _, level, U.belt_of(U.moved(g, stock, b)))
  (moved_spaced(g, stock, b, sp), (A.le_trans(wait(U.belt_of(U.moved(g, stock, b))), wait(b), 87n, wait_low(last(U.belt_of(U.moved(g, stock, b))), last(b), moved_low(g, stock, b, sp)), w87),
    (come, serve_moved(U.gap(b), gg, d, a, x, used, room, stock, b, g, {==}, e, sp, w87, serve, near, two, rate))))
