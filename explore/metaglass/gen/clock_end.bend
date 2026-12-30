# ---- One step of the clock ----

# Where the rounding above ends: hi, but for the last step, which can end the craft early.
def top(cc: Nat) -> U32:
  match cc:
    case 0n:
      536871104
    case 1n+k:
      hi(1n+k)

# One step from cc + 1 to cc, all closed computations.
def Edge(+cc: Nat) -> Data:
  M.Both(M.Yes(footed((lo(1n+cc) + 17895698 : U32), lo(cc))), M.Both(M.Yes(T.capped((hi(1n+cc) + 17895698 : U32), top(cc))),
    M.Both(M.Yes(Bool.not(T.tall32(hi(1n+cc)))), M.Both(M.Yes(U32.is_lt((hi(1n+cc) + 17895698 : U32), 1073741824)), T.Below(lo(cc), M.one())))))

def edges(cc: Nat, +le: Le(1n+cc, 29n)) -> Edge(cc):
  match cc:
@EDGES
    case 29n+j:
      Empty.absurd(Edge(29n+j), M.clash(le))

def add_mono(+a: U32, +b: U32, +c: U32, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +tc: M.No(T.tall32(c)), +h: T.Below(a, b)) -> T.Below((a + c : U32), (b + c : U32)):
  T.val_le((a + c : U32), (b + c : U32), A.le_trans(T.val((a + c : U32)), Nat.add(T.val(b), T.val(c)), T.val((b + c : U32)),
    A.le_trans(T.val((a + c : U32)), Nat.add(T.val(a), T.val(c)), Nat.add(T.val(b), T.val(c)), T.add_most(a, c, ta, tc),
      A.add_le_add_r(T.val(a), T.val(b), T.val(c), T.le_val(a, b, h))), T.add_least(b, c, tb, tc)))

def under_of(+a: U32, +b: U32, +c: U32, +h: T.Below(a, b), +u: T.Under(b, c)) -> T.Under(a, c):
  T.val_lt(a, c, A.le_trans(1n+T.val(a), 1n+T.val(b), T.val(c), T.le_val(a, b, h), T.lt_val(b, c, u)))

# The bounds after a step, before anything is cut off.
def Step(+cc: Nat, +pr: U32) -> Data:
  M.Both(T.Below(lo(cc), M.rounded((pr + 17895698 : U32))), T.Below(M.rounded((pr + 17895698 : U32)), top(cc)))

def gain_short() -> M.No(T.tall32(17895698)):
  {==}

# From between a and b one step leads between A_ and B_, given the closed checks.
def moves(+a: U32, +b: U32, +A_: U32, +B_: U32, +pr: U32, +l: T.Below(a, pr), +h: T.Below(pr, b), +e1: M.Yes(footed((a + 17895698 : U32), A_)),
  +e2: M.Yes(T.capped((b + 17895698 : U32), B_)), +e3: M.Yes(Bool.not(T.tall32(b))), +e4: M.Yes(U32.is_lt((b + 17895698 : U32), 1073741824))) ->
    M.Both(T.Below(A_, M.rounded((pr + 17895698 : U32))), T.Below(M.rounded((pr + 17895698 : U32)), B_)):
  +th = {T.not_no(T.tall32(b), e3) : M.No(T.tall32(b))}
  +tp = {T.small(pr, b, h, th) : M.No(T.tall32(pr))}
  +tl = {T.small(a, pr, l, tp) : M.No(T.tall32(a))}
  +up = {add_mono(pr, b, 17895698, tp, th, gain_short(), h) : T.Below((pr + 17895698 : U32), (b + 17895698 : U32))}
  +un = {under_of((pr + 17895698 : U32), (b + 17895698 : U32), 1073741824, up, e4) : T.Under((pr + 17895698 : U32), 1073741824)}
  +rr = {T.rounds((pr + 17895698 : U32), (b + 17895698 : U32), B_, up, un, e2) : T.Rounds((pr + 17895698 : U32), M.rounded((pr + 17895698 : U32)), B_)}
  (lifts((pr + 17895698 : U32), (a + 17895698 : U32), A_, add_mono(a, pr, 17895698, tl, tp, gain_short(), l), un, e1),
    T.val_le(M.rounded((pr + 17895698 : U32)), B_, T.second(Le(T.val((pr + 17895698 : U32)), Nat.add(T.val(M.rounded((pr + 17895698 : U32))), T.val(32))),
      Le(T.val(M.rounded((pr + 17895698 : U32))), T.val(B_)), rr)))

def goes(+cc: Nat, +pr: U32, +l: T.Below(lo(1n+cc), pr), +h: T.Below(pr, hi(1n+cc)), +ed: Edge(cc)) -> Step(cc, pr):
  (+e1, +w1) = ed
  (+e2, +w2) = w1
  (+e3, +w3) = w2
  (+e4, +e5) = w3
  moves(lo(1n+cc), hi(1n+cc), lo(cc), top(cc), pr, l, h, e1, e2, e3, e4)

# The last step always ends the craft, and what is left over is less than a step.
def Last(+pr: U32) -> Data:
  M.Both(T.Below(M.one(), M.rounded((pr + 17895698 : U32))), T.Below(M.rounded((pr + 17895698 : U32)), 554766610))

def last_step(+pr: U32, +l: T.Below(lo(0n), pr), +h: T.Below(pr, hi(0n))) -> Last(pr):
  moves(lo(0n), hi(0n), M.one(), 554766610, pr, l, h, {==}, {==}, {==}, {==})

# A step that doesn't end the craft, and one that does.
def On(+t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  M.Both(Clk(t, A.pred(cc), M.within(step_of(t, pr))), Le(1n, cc))

def Over(+t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  M.Both(Clk(t, 29n, M.within((step_of(t, pr) - full_of(t) : U32))), Le(cc, 1n))

def not_both(+a: U32, +b: U32, +x: T.Under(a, b), +y: T.Below(b, a)) -> Empty:
  T.apart(T.val(b), T.val(a), T.lt_val(a, b, x), T.le_val(b, a, y))

def within_ge(+x: U32, +l: U32, +h1: T.Below(l, x), +h2: T.Below(l, M.one())) -> T.Below(l, M.within(x)):
  T.pick_le(U32.is_lt(M.one(), x), l, M.one(), x, h2, h1)

def under_pred(+x: U32, +m: U32, +u: T.Under(x, m)) -> T.Below(x, (m - 1 : U32)):
  T.val_le(x, (m - 1 : U32), T.pred_le(T.val(x), T.val(m), T.val((m - 1 : U32)), T.val(1), T.lt_val(x, m, u), T.sub_one(m), T.one_least()))

def within_top(cc: Nat, +x: U32, +h: T.Below(x, top(cc)), +u: T.Under(x, M.one())) -> T.Below(M.within(x), hi(cc)):
  match cc:
    case 0n:
      T.below_trans(M.within(x), x, 536870911, T.within_le(x), under_pred(x, M.one(), u))
    case 1n+(+k):
      T.below_trans(M.within(x), x, hi(1n+k), T.within_le(x), h)

def on_at(+k: Nat, +pr: U32, +le: Le(1n+k, 29n), +ed: Edge(k), +st: Step(k, pr), +e: M.Yes(U32.is_lt(step_of(M.Float{}, pr), M.one()))) -> On(M.Float{}, 1n+k, pr):
  (+e1, +w1) = ed
  (+e2, +w2) = w1
  (+e3, +w3) = w2
  (+e4, +e5) = w3
  (+s1, +s2) = st
  ((A.le_trans(k, 1n+k, 29n, A.le_succ(k), le), (within_ge(step_of(M.Float{}, pr), lo(k), s1, e5), within_top(k, step_of(M.Float{}, pr), s2, e))), A.zero_le(k))

def float_on(cc: Nat, +pr: U32, +clk: Clk(M.Float{}, cc, pr), +e: M.Yes(U32.is_lt(step_of(M.Float{}, pr), M.one()))) -> On(M.Float{}, cc, pr):
  match cc:
    case 0n:
      (+le, +w) = clk
      (+l, +h) = w
      Empty.absurd(On(M.Float{}, 0n, pr), not_both(step_of(M.Float{}, pr), M.one(), e,
        T.first(T.Below(M.one(), M.rounded((pr + 17895698 : U32))), T.Below(M.rounded((pr + 17895698 : U32)), 554766610), last_step(pr, l, h))))
    case 1n+(+k):
      (+le, +w) = clk
      (+l, +h) = w
      on_at(k, pr, le, edges(k, le), goes(k, pr, l, h, edges(k, le)), e)

# What is left of x after taking off m is at most w, when x is at most w + m.
def rest_small(+x: U32, +m: U32, +w: U32, +T_: U32, +ge: T.Below(m, x), +le: T.Below(x, T_), +tm: M.No(T.tall32(m)), +tw: M.No(T.tall32(w)), +ok: T.Below(T_, (w + m : U32))) ->
    T.Below((x - m : U32), w):
  T.val_le((x - m : U32), w,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.V{5n}}, T.Claim{T.V{5n}, T.Plus{T.V{1n}, T.V{2n}}}],
      [T.val((x - m : U32)), T.val(w), T.val(m), T.val(x), T.val(T_), T.val((w + m : U32))],
      (T.sub_val(x, m, T.le_val(m, x, ge)), (T.le_val(x, T_, le), (T.le_val(T_, (w + m : U32), ok), (T.add_most(w, m, tw, tm), Unit{})))), {==}))

def nought() -> {T.val(0) == 0n : Nat}:
  {==}

def least(+z: U32, +x: U32, e: {T.val(z) == 0n : Nat}) -> T.Below(z, x):
  T.val_le(z, x, (%Equal.sym(Nat, T.val(z), 0n, e) : Le(_, T.val(x))
    A.zero_le(T.val(x))))

def zero_below(+x: U32) -> T.Below(0, x):
  least(0, x, nought())

def fresh_clock(+x: U32, +T_: U32, +ge: T.Below(M.one(), x), +le: T.Below(x, T_), +ok: T.Below(T_, (17895698 + M.one() : U32))) ->
    Clk(M.Float{}, 29n, M.within((x - M.one() : U32))):
  ({==}, (zero_below(M.within((x - M.one() : U32))),
    T.below_trans(M.within((x - M.one() : U32)), (x - M.one() : U32), 17895698, T.within_le((x - M.one() : U32)), rest_small(x, M.one(), 17895698, T_, ge, le, {==}, {==}, ok))))

# With two steps or more to go one step doesn't end the craft.
def mid(k: Nat, +le: Le(2n+k, 29n)) -> T.Under(top(1n+k), M.one()):
  match k:
@MID
    case 28n+j:
      Empty.absurd(T.Under(top(29n+j), M.one()), M.clash(le))

def over0(+pr: U32, +st: Last(pr)) -> Over(M.Float{}, 0n, pr):
  (+s1, +s2) = st
  (fresh_clock(step_of(M.Float{}, pr), 554766610, s1, s2, {==}), {==})

def over1(+pr: U32, +st: Step(0n, pr), +e: M.No(U32.is_lt(step_of(M.Float{}, pr), M.one()))) -> Over(M.Float{}, 1n, pr):
  (+s1, +s2) = st
  (fresh_clock(step_of(M.Float{}, pr), 536871104, T.val_le(M.one(), step_of(M.Float{}, pr), T.nlt_val(step_of(M.Float{}, pr), M.one(), e)), s2, {==}), {==})

def over2(+k: Nat, +pr: U32, +le: Le(2n+k, 29n), +st: Step(1n+k, pr), +e: M.No(U32.is_lt(step_of(M.Float{}, pr), M.one()))) -> Over(M.Float{}, 2n+k, pr):
  (+s1, +s2) = st
  Empty.absurd(Over(M.Float{}, 2n+k, pr), not_both(step_of(M.Float{}, pr), M.one(), under_of(step_of(M.Float{}, pr), top(1n+k), M.one(), s2, mid(k, le)),
    T.val_le(M.one(), step_of(M.Float{}, pr), T.nlt_val(step_of(M.Float{}, pr), M.one(), e))))

def float_over(cc: Nat, +pr: U32, +clk: Clk(M.Float{}, cc, pr), +e: M.No(U32.is_lt(step_of(M.Float{}, pr), M.one()))) -> Over(M.Float{}, cc, pr):
  match cc:
    case 0n:
      (+le, +w) = clk
      (+l, +h) = w
      over0(pr, last_step(pr, l, h))
    case 1n:
      (+le, +w) = clk
      (+l, +h) = w
      over1(pr, goes(0n, pr, l, h, edges(0n, le)), e)
    case 2n+(+k):
      (+le, +w) = clk
      (+l, +h) = w
      over2(k, pr, le, goes(1n+k, pr, l, h, edges(1n+k, le)), e)

def nom_on(cc: Nat, +le: Le(cc, 29n), +e: M.Yes(U32.is_lt(step_of(M.Nominal{}, nom(cc)), 30))) -> On(M.Nominal{}, cc, nom(cc)):
  match cc:
    case 0n:
      Empty.absurd(On(M.Nominal{}, 0n, nom(0n)), M.clash(e))
@NOM
    case 30n+j:
      Empty.absurd(On(M.Nominal{}, 30n+j, nom(30n+j)), M.clash(le))

def nom_over(cc: Nat, +le: Le(cc, 29n), +e: M.No(U32.is_lt(step_of(M.Nominal{}, nom(cc)), 30))) -> Over(M.Nominal{}, cc, nom(cc)):
  match cc:
    case 0n:
      (({==}, {==}), {==})
@OVER
    case 30n+j:
      Empty.absurd(Over(M.Nominal{}, 30n+j, nom(30n+j)), M.clash(le))

def yes_at(-a: U32, -b: U32, eq: {a == b : U32}, e: M.Yes(U32.is_lt(step_of(M.Nominal{}, a), 30))) -> M.Yes(U32.is_lt(step_of(M.Nominal{}, b), 30)):
  %eq : M.Yes(U32.is_lt(step_of(M.Nominal{}, _), 30))
  e

def no_at(-a: U32, -b: U32, eq: {a == b : U32}, e: M.No(U32.is_lt(step_of(M.Nominal{}, a), 30))) -> M.No(U32.is_lt(step_of(M.Nominal{}, b), 30)):
  %eq : M.No(U32.is_lt(step_of(M.Nominal{}, _), 30))
  e

# A step of work that doesn't end the craft takes one off cc.
def clk_on(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr), +e: M.Yes(U32.is_lt(step_of(t, pr), full_of(t)))) -> On(t, cc, pr):
  match t:
    case M.Float{}:
      float_on(cc, pr, clk, e)
    case M.Nominal{}:
      (+le, +eq) = clk
      %Equal.sym(U32, pr, nom(cc), eq) : On(M.Nominal{}, cc, _)
      nom_on(cc, le, yes_at(pr, nom(cc), eq, e))

# A craft ends when cc is 0 or 1, and the next one starts at 29.
def clk_over(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr), +e: M.No(U32.is_lt(step_of(t, pr), full_of(t)))) -> Over(t, cc, pr):
  match t:
    case M.Float{}:
      float_over(cc, pr, clk, e)
    case M.Nominal{}:
      (+le, +eq) = clk
      %Equal.sym(U32, pr, nom(cc), eq) : Over(M.Nominal{}, cc, _)
      nom_over(cc, le, no_at(pr, nom(cc), eq, e))

def clk_le(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr)) -> Le(cc, 29n):
  match t:
    case M.Float{}:
      T.first(Le(cc, 29n), M.Both(T.Below(lo(cc), pr), T.Below(pr, hi(cc))), clk)
    case M.Nominal{}:
      T.first(Le(cc, 29n), {pr == nom(cc) : U32}, clk)

def clk0(t: M.Timing) -> Clk(t, 29n, 0):
  match t:
    case M.Float{}:
      ({==}, ({==}, {==}))
    case M.Nominal{}:
      ({==}, {==})
