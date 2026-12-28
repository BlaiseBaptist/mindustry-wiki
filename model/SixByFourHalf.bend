import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T

# Half of the 6x4 print: a smelter beside a silicon belt and one behind it. Why
# the one behind can always give its silicon away at once, and the one beside
# keeps at most one, and not for long.
#
# a, b: at least that many more steps before the one that ends the craft of the
# side smelter and of the back one. r: the deadline of the last item on the belt
# (visits to its end, 0: none), and who it is from. u, v, z: 1 as long as the
# side smelter, the back one and the belt are still to be updated in this tick.
# k: ticks after this one until the 5-tick timer lets the side smelter offer
# what it keeps. p: 1 as long as it may still do so in this tick.

type From is Data:
  Side{}
  Back{}

def OneOf(-A: Data, -B: Data) -> Data:
  Either<&2, &2, A, B>

def Rear(w: From, +r: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +z: Nat) -> Data:
  match w:
    case Back{}:
      M.Both(T.Le(r, 29n), T.Le(Nat.add(r, Nat.add(10n, v)), Nat.add(b, z)))
    case Side{}:
      M.Both(T.Le(r, 41n), M.Both(T.Le(Nat.add(r, u), Nat.add(a, Nat.add(2n, z))), OneOf(T.Le(r, 15n), T.Le(Nat.add(r, v), Nat.add(b, Nat.add(2n, z))))))

def Late(w: From, +r: Nat) -> Data:
  match w:
    case Back{}:
      Unit
    case Side{}:
      T.Le(r, 0n)

# now: the number of this tick.
def Waits(+w: From, +r: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +z: Nat, +p: Nat, +now: Nat, +k: Nat) -> Data:
  M.Both(M.Both(Late(w, r), T.Le(1n, Nat.add(k, p))), M.Both(M.Both(T.Le(Nat.add(r, Nat.add(10n, u)), Nat.add(a, z)), T.Le(r, Nat.add(k, Nat.add(7n, z)))),
    M.Both(M.Both(T.Le(Nat.add(13n, Nat.add(k, u)), a), T.Le(Nat.add(k, v), b)), {B.rem5(Nat.add(k, now)) == 0n : Nat})))

# made: what the side smelter keeps.
def Keeps(made: Nat, +w: From, +r: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +z: Nat, +p: Nat, +now: Nat) -> Data:
  match made:
    case 0n:
      Unit
    case 1n:
      Sigma<&2, &2, Nat, +k => Waits(w, r, a, b, u, v, z, p, now, k)>
    case 2n+m:
      Empty

def Half(+made: Nat, +w: From, +r: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +z: Nat, +p: Nat, +now: Nat) -> Data:
  M.Both(Rear(w, r, a, b, u, v, z), Keeps(made, w, r, a, b, u, v, z, p, now))

# ---- The side smelter is updated ----

def side_rear(w: From, +r: Nat, +a: Nat, +a2: Nat, +b: Nat, +v: Nat, +z: Nat, +le: T.Le(a, 1n+a2), h: Rear(w, r, a, b, 1n, v, z)) -> Rear(w, r, a2, b, 0n, v, z):
  match w:
    case Back{}:
      h
    case Side{}:
      (c, h2) = h
      (d, e) = h2
      (c, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{3n}, T.Plus{T.K{2n}, T.V{2n}}}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}],
        [r, a2, z, a], (d, (le, Unit{})), {==}), e))

def side_keeps(made: Nat, +w: From, +r: Nat, +a: Nat, +a2: Nat, +b: Nat, +v: Nat, +z: Nat, +now: Nat, +le: T.Le(a, 1n+a2), h: Keeps(made, w, r, a, b, 1n, v, z, 1n, now)) -> Keeps(made, w, r, a2, b, 0n, v, z, 1n, now):
  match made:
    case 0n:
      Unit{}
    case 1n:
      (+k, h1) = h
      (x, h2) = h1
      (y, h3) = h2
      (c, d) = y
      (s, t) = h3
      (e, f) = s
      (k, (x, ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{10n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{10n}, T.K{1n}}}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}],
          [r, a2, z, a], (c, (le, Unit{})), {==}), d),
        ((T.lin(T.Claim{T.Plus{T.K{13n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, [T.Claim{T.Plus{T.K{13n}, T.Plus{T.V{0n}, T.K{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{1n}}}],
          [k, a2, a], (e, (le, Unit{})), {==}), f), t))))
    case 2n+m:
      h

# It worked a step, or stood still. The timer comes after it.
def side_works(+made: Nat, +w: From, +r: Nat, +a: Nat, +a2: Nat, +b: Nat, +v: Nat, +z: Nat, +now: Nat, +le: T.Le(a, 1n+a2), h: Half(made, w, r, a, b, 1n, v, z, 1n, now)) -> Half(made, w, r, a2, b, 0n, v, z, 1n, now):
  (x, y) = h
  (side_rear(w, r, a, a2, b, v, z, le, x), side_keeps(made, w, r, a, a2, b, v, z, now, le, y))

# When it ends a craft it keeps nothing.
def side_free(made: Nat, +w: From, +r: Nat, +b: Nat, +v: Nat, +z: Nat, +now: Nat, h: Keeps(made, w, r, 0n, b, 1n, v, z, 1n, now)) -> {made == 0n : Nat}:
  match made:
    case 0n:
      {==}
    case 1n:
      (+k, h1) = h
      (x, h2) = h1
      (y, h3) = h2
      (s, t) = h3
      (e, f) = s
      Empty.absurd({1n == 0n : Nat}, A.false_true(e))
    case 2n+m:
      Empty.absurd({2n+m == 0n : Nat}, h)

# Its silicon goes onto the belt, 15 visits from the end or 12 behind the one before.
def New(+r: Nat, +s: Nat) -> Data:
  OneOf(T.Le(s, 15n), T.Le(s, Nat.add(r, 12n)))

def gives_rear(w: From, +r: Nat, +s: Nat, +b: Nat, +v: Nat, +z: Nat, +z2: Nat, +z1: T.Le(z, 1n), +zz: T.Le(z, z2), new: New(r, s), h: Rear(w, r, 0n, b, 1n, v, z)) -> Rear(Side{}, s, 39n, b, 0n, v, z2):
  match w new:
    case w Inl{+u}:
      (A.le_trans(s, 15n, 41n, u, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{39n}, T.Plus{T.K{2n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{15n}}], [s, z2], (u, Unit{}), {==}), Inl{u}))
    case Back{} Inr{+u}:
      (+c, d) = h
      (T.lin(T.Claim{T.V{0n}, T.K{41n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}, T.Claim{T.V{1n}, T.K{29n}}], [s, r], (u, (c, Unit{})), {==}),
        (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{39n}, T.Plus{T.K{2n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}, T.Claim{T.V{1n}, T.K{29n}}], [s, r, z2], (u, (c, Unit{})), {==}),
          Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.K{2n}, T.V{5n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.K{10n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{5n}}],
            [s, r, v, b, z, z2], (u, (d, (zz, Unit{}))), {==})}))
    case Side{} Inr{+u}:
      (c, h2) = h
      (+d, e) = h2
      +q = {T.lin(T.Claim{T.V{0n}, T.K{15n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}, T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.Plus{T.K{2n}, T.V{2n}}}, T.Claim{T.V{2n}, T.K{1n}}], [s, r, z], (u, (d, (z1, Unit{}))), {==}) : T.Le(s, 15n)}
      (A.le_trans(s, 15n, 41n, q, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{39n}, T.Plus{T.K{2n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{15n}}], [s, z2], (q, Unit{}), {==}), Inl{q}))

def side_gives(+made: Nat, +w: From, +r: Nat, +s: Nat, +b: Nat, +v: Nat, +z: Nat, +z2: Nat, +now: Nat, +z1: T.Le(z, 1n), +zz: T.Le(z, z2), +new: New(r, s), h: Half(made, w, r, 0n, b, 1n, v, z, 1n, now)) ->
    Half(0n, Side{}, s, 39n, b, 0n, v, z2, 1n, now):
  (x, y) = h
  (gives_rear(w, r, s, b, v, z, z2, z1, zz, new, x), Unit{})

# ---- The next tick of the timer that is late enough ----

def Tick(+n: Nat, +i: Nat) -> Data:
  M.Both(T.Le(i, 4n), {B.rem5(Nat.add(i, n)) == 0n : Nat})

def add_five(i: Nat, +m: Nat) -> {Nat.add(i, 5n+m) == 5n+Nat.add(i, m) : Nat}:
  match i:
    case 0n:
      {==}
    case 1n++j:
      A.succ_cong(Nat.add(j, 5n+m), 5n+Nat.add(j, m), add_five(j, m))

def five_on(+m: Nat, t: Sigma<&2, &2, Nat, +i => Tick(m, i)>) -> Sigma<&2, &2, Nat, +i => Tick(5n+m, i)>:
  (+i, h) = t
  (a, b) = h
  (i, (a, (%Equal.sym(Nat, Nat.add(i, 5n+m), 5n+Nat.add(i, m), add_five(i, m)) : {B.rem5(_) == 0n : Nat}
    b)))

# i ticks after tick n the timer fires.
def fires(n: Nat) -> Sigma<&2, &2, Nat, +i => Tick(n, i)>:
  match n:
    case 0n:
      (0n, ({==}, {==}))
    case 1n:
      (4n, ({==}, {==}))
    case 2n:
      (3n, ({==}, {==}))
    case 3n:
      (2n, ({==}, {==}))
    case 4n:
      (1n, ({==}, {==}))
    case 5n++m:
      five_on(m, fires(m))

# The belt takes nothing from the side: its last item is 9 or more visits from
# the end and from the back smelter. The silicon is kept.
def keep_from(w: From, +j: Nat, +b: Nat, +v: Nat, +z: Nat, +now: Nat, +v1: T.Le(v, 1n), +z1: T.Le(z, 1n), h: Rear(w, Nat.add(9n, j), 0n, b, 1n, v, z), +i: Nat, +i4: T.Le(i, 4n), +fire: {B.rem5(Nat.add(i, Nat.add(2n+j, now))) == 0n : Nat}) ->
    Half(1n, w, Nat.add(9n, j), 39n, b, 0n, v, z, 1n, now):
  match w:
    case Side{}:
      (c, h2) = h
      (d, e) = h2
      Empty.absurd(Half(1n, Side{}, Nat.add(9n, j), 39n, b, 0n, v, z, 1n, now), T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{9n}, T.V{0n}}, T.K{1n}}, T.Plus{T.K{2n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}],
        [j, z], (d, (z1, Unit{})), {==})))
    case Back{}:
      (+c, +d) = h
      ((c, d), (Nat.add(i, 2n+j), ((Unit{}, T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{2n}, T.V{1n}}}, T.K{1n}}}, [], [i, j], Unit{}, {==})),
        ((T.lin(T.Claim{T.Plus{T.Plus{T.K{9n}, T.V{0n}}, T.K{10n}}, T.Plus{T.K{39n}, T.V{1n}}}, [T.Claim{T.Plus{T.K{9n}, T.V{0n}}, T.K{29n}}], [j, z], (c, Unit{}), {==}),
            T.lin(T.Claim{T.Plus{T.K{9n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.K{2n}, T.V{0n}}}, T.Plus{T.K{7n}, T.V{2n}}}}, [], [j, i, z], Unit{}, {==})),
          ((T.lin(T.Claim{T.Plus{T.K{13n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.K{2n}, T.V{0n}}}, T.K{0n}}}, T.K{39n}}, [T.Claim{T.Plus{T.K{9n}, T.V{0n}}, T.K{29n}}, T.Claim{T.V{1n}, T.K{4n}}], [j, i], (c, (i4, Unit{})), {==}),
              T.lin(T.Claim{T.Plus{T.Plus{T.V{1n}, T.Plus{T.K{2n}, T.V{0n}}}, T.V{2n}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{9n}, T.V{0n}}, T.Plus{T.K{10n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{1n}, T.K{4n}}, T.Claim{T.V{4n}, T.K{1n}}],
                [j, i, v, b, z], (d, (i4, (z1, Unit{}))), {==})),
            (%Equal.sym(Nat, Nat.add(Nat.add(i, 2n+j), now), Nat.add(i, Nat.add(2n+j, now)), A.add_assoc(i, 2n+j, now)) : {B.rem5(_) == 0n : Nat}
              fire))))))

def keep_go(+w: From, +j: Nat, +b: Nat, +v: Nat, +z: Nat, +now: Nat, +v1: T.Le(v, 1n), +z1: T.Le(z, 1n), +h: Rear(w, Nat.add(9n, j), 0n, b, 1n, v, z), t: Sigma<&2, &2, Nat, +i => Tick(Nat.add(2n+j, now), i)>) ->
    Half(1n, w, Nat.add(9n, j), 39n, b, 0n, v, z, 1n, now):
  (+i, h2) = t
  (i4, fire) = h2
  keep_from(w, j, b, v, z, now, v1, z1, h, i, i4, fire)

def side_stuck(+made: Nat, +w: From, +r: Nat, +b: Nat, +v: Nat, +z: Nat, +now: Nat, +v1: T.Le(v, 1n), +z1: T.Le(z, 1n), +far: T.Le(9n, r), h: Half(made, w, r, 0n, b, 1n, v, z, 1n, now)) -> Half(1n, w, r, 39n, b, 0n, v, z, 1n, now):
  (+x, y) = h
  +e = {A.add_sub_of_le(9n, r, far) : {Nat.add(9n, Nat.sub(r, 9n)) == r : Nat}}
  %e : Half(1n, w, _, 39n, b, 0n, v, z, 1n, now)
  keep_go(w, Nat.sub(r, 9n), b, v, z, now, v1, z1, (%Equal.sym(Nat, Nat.add(9n, Nat.sub(r, 9n)), r, e) : Rear(w, _, 0n, b, 1n, v, z)
    x), fires(Nat.add(2n+Nat.sub(r, 9n), now)))

# ---- The timer lets the side smelter offer what it keeps ----

def offer_rear(w: From, +r: Nat, +s: Nat, +a: Nat, +b: Nat, +v: Nat, +z: Nat, +z2: Nat, +k: Nat, +zz: T.Le(z, z2), new: New(r, s), l: Late(w, r), h: Rear(w, r, a, b, 0n, v, z), +c: T.Le(Nat.add(r, Nat.add(10n, 0n)), Nat.add(a, z)), +d: T.Le(Nat.add(13n, Nat.add(k, 0n)), a)) ->
    Rear(Side{}, s, a, b, 0n, v, z2):
  match w new l:
    case w Inl{+u} l:
      (A.le_trans(s, 15n, 41n, u, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.K{15n}}, T.Claim{T.Plus{T.K{13n}, T.Plus{T.V{3n}, T.K{0n}}}, T.V{1n}}], [s, a, z2, k], (u, (d, Unit{})), {==}), Inl{u}))
    case Side{} Inr{+u} +l:
      +q = {T.lin(T.Claim{T.V{0n}, T.K{15n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}, T.Claim{T.V{1n}, T.K{0n}}], [s, r], (u, (l, Unit{})), {==}) : T.Le(s, 15n)}
      (A.le_trans(s, 15n, 41n, q, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.K{15n}}, T.Claim{T.Plus{T.K{13n}, T.Plus{T.V{3n}, T.K{0n}}}, T.V{1n}}], [s, a, z2, k], (q, (d, Unit{})), {==}), Inl{q}))
    case Back{} Inr{+u} l:
      (+e, f) = h
      (T.lin(T.Claim{T.V{0n}, T.K{41n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}, T.Claim{T.V{1n}, T.K{29n}}], [s, r], (u, (e, Unit{})), {==}),
        (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{2n}, T.Plus{T.K{2n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.K{10n}, T.K{0n}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{4n}}], [s, r, a, z, z2], (u, (c, (zz, Unit{}))), {==}),
          Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.K{2n}, T.V{5n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.K{10n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{5n}}],
            [s, r, v, b, z, z2], (u, (f, (zz, Unit{}))), {==})}))

def side_offers(+w: From, +r: Nat, +s: Nat, +a: Nat, +b: Nat, +v: Nat, +z: Nat, +z2: Nat, +now: Nat, +zz: T.Le(z, z2), +new: New(r, s), h: Half(1n, w, r, a, b, 0n, v, z, 1n, now)) ->
    Half(0n, Side{}, s, a, b, 0n, v, z2, 0n, now) & T.Le(13n, a):
  (x, y) = h
  (+k, h1) = y
  (c, h2) = h1
  (l, c2) = c
  (d, h3) = h2
  (e, f) = d
  (g, i) = h3
  (+j, m) = g
  ((offer_rear(w, r, s, a, b, v, z, z2, k, zz, new, l, x, e, j), Unit{}),
    T.lin(T.Claim{T.K{13n}, T.V{0n}}, [T.Claim{T.Plus{T.K{13n}, T.Plus{T.V{1n}, T.K{0n}}}, T.V{0n}}], [a, k], (j, Unit{}), {==}))

def seven_of(+r: Nat, +a: Nat, +z: Nat, +k: Nat, d: M.Both(T.Le(Nat.add(r, 10n), Nat.add(a, z)), T.Le(r, Nat.add(k, Nat.add(7n, z))))) -> T.Le(r, Nat.add(k, Nat.add(7n, z))):
  (e, f) = d
  f

def fire_of(+k: Nat, +a: Nat, +b: Nat, +v: Nat, +now: Nat, h: M.Both(M.Both(T.Le(Nat.add(13n, Nat.add(k, 0n)), a), T.Le(Nat.add(k, v), b)), {B.rem5(Nat.add(k, now)) == 0n : Nat})) -> {B.rem5(Nat.add(k, now)) == 0n : Nat}:
  (e, f) = h
  f

def late_enough(k: Nat, +r: Nat, +z: Nat, +z1: T.Le(z, 1n), +far: T.Le(9n, r), +c: T.Le(r, Nat.add(k, Nat.add(7n, z)))) -> T.Le(1n, Nat.add(k, 0n)):
  match k:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{9n}, T.V{0n}}, T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}], [r, z], (far, (c, (z1, Unit{}))), {==})))
    case 1n++j:
      A.zero_le(Nat.add(j, 0n))

# Nobody takes it: the belt's last item is 9 visits from the end, and the offer that must succeed is still to come.
def side_waits(+w: From, +r: Nat, +a: Nat, +b: Nat, +v: Nat, +z: Nat, +now: Nat, +z1: T.Le(z, 1n), +far: T.Le(9n, r), h: Half(1n, w, r, a, b, 0n, v, z, 1n, now)) -> Half(1n, w, r, a, b, 0n, v, z, 0n, now):
  (x, y) = h
  (+k, h1) = y
  (c, h2) = h1
  (l, c2) = c
  (+d, h3) = h2
  (x, (k, ((l, late_enough(k, r, z, z1, far, seven_of(r, a, z, k, d))), (d, h3))))

def not_now(k: Nat, +now: Nat, +fire: {Nat.is_eq(B.rem5(now), 0n) == False{} : Bool}, t: {B.rem5(Nat.add(k, now)) == 0n : Nat}) -> T.Le(1n, Nat.add(k, 0n)):
  match k:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), A.true_false((%t : {Nat.is_eq(_, 0n) == False{} : Bool}
        fire)))
    case 1n++j:
      A.zero_le(Nat.add(j, 0n))

def idle_waits(+w: From, +r: Nat, +a: Nat, +b: Nat, +v: Nat, +z: Nat, +now: Nat, +k: Nat, l: Late(w, r), +fire: {Nat.is_eq(B.rem5(now), 0n) == False{} : Bool}, d: M.Both(T.Le(Nat.add(r, 10n), Nat.add(a, z)), T.Le(r, Nat.add(k, Nat.add(7n, z)))),
  +h3: M.Both(M.Both(T.Le(Nat.add(13n, Nat.add(k, 0n)), a), T.Le(Nat.add(k, v), b)), {B.rem5(Nat.add(k, now)) == 0n : Nat})) -> Waits(w, r, a, b, 0n, v, z, 0n, now, k):
  ((l, not_now(k, now, fire, fire_of(k, a, b, v, now, h3))), (d, h3))

# The timer doesn't fire.
def side_idle(made: Nat, +w: From, +r: Nat, +a: Nat, +b: Nat, +v: Nat, +z: Nat, +now: Nat, +fire: {Nat.is_eq(B.rem5(now), 0n) == False{} : Bool}, h: Half(made, w, r, a, b, 0n, v, z, 1n, now)) -> Half(made, w, r, a, b, 0n, v, z, 0n, now):
  match made:
    case 0n:
      h
    case 1n:
      (x, y) = h
      (+k, h1) = y
      (c, h2) = h1
      (l, c2) = c
      (d, h3) = h2
      (x, (k, idle_waits(w, r, a, b, v, z, now, k, l, fire, d, h3)))
    case 2n+m:
      (x, y) = h
      (x, y)

# It keeps nothing.
def side_done(+w: From, +r: Nat, +a: Nat, +b: Nat, +v: Nat, +z: Nat, +now: Nat, h: Half(0n, w, r, a, b, 0n, v, z, 1n, now)) -> Half(0n, w, r, a, b, 0n, v, z, 0n, now):
  h

# ---- The back smelter is updated ----

def back_side(+r: Nat, +b: Nat, +b2: Nat, +z: Nat, +le: T.Le(b, 1n+b2), e: OneOf(T.Le(r, 15n), T.Le(Nat.add(r, 1n), Nat.add(b, Nat.add(2n, z))))) -> OneOf(T.Le(r, 15n), T.Le(Nat.add(r, 0n), Nat.add(b2, Nat.add(2n, z)))):
  match e:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{3n}, T.Plus{T.K{2n}, T.V{2n}}}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}],
        [r, b2, z, b], (x, (le, Unit{})), {==})}

def back_rear(w: From, +r: Nat, +a: Nat, +b: Nat, +b2: Nat, +u: Nat, +z: Nat, +le: T.Le(b, 1n+b2), h: Rear(w, r, a, b, u, 1n, z)) -> Rear(w, r, a, b2, u, 0n, z):
  match w:
    case Back{}:
      (c, d) = h
      (c, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{10n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{10n}, T.K{1n}}}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}],
        [r, b2, z, b], (d, (le, Unit{})), {==}))
    case Side{}:
      (c, h2) = h
      (d, e) = h2
      (c, (d, back_side(r, b, b2, z, le, e)))

def back_keeps(made: Nat, +w: From, +r: Nat, +a: Nat, +b: Nat, +b2: Nat, +u: Nat, +z: Nat, +p: Nat, +now: Nat, +le: T.Le(b, 1n+b2), h: Keeps(made, w, r, a, b, u, 1n, z, p, now)) -> Keeps(made, w, r, a, b2, u, 0n, z, p, now):
  match made:
    case 0n:
      Unit{}
    case 1n:
      (+k, h1) = h
      (x, h2) = h1
      (y, h3) = h2
      (s, t) = h3
      (e, f) = s
      (k, (x, (y, ((e, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{1n}}}], [k, b2, b], (f, (le, Unit{})), {==})), t))))
    case 2n+m:
      h

def back_works(+made: Nat, +w: From, +r: Nat, +a: Nat, +b: Nat, +b2: Nat, +u: Nat, +z: Nat, +p: Nat, +now: Nat, +le: T.Le(b, 1n+b2), h: Half(made, w, r, a, b, u, 1n, z, p, now)) -> Half(made, w, r, a, b2, u, 0n, z, p, now):
  (x, y) = h
  (back_rear(w, r, a, b, b2, u, z, le, x), back_keeps(made, w, r, a, b, b2, u, z, p, now, le, y))

def near_side(+r: Nat, +z: Nat, +z1: T.Le(z, 1n), e: OneOf(T.Le(r, 15n), T.Le(Nat.add(r, 1n), Nat.add(0n, Nat.add(2n, z))))) -> T.Le(r, 15n):
  match e:
    case Inl{x}:
      x
    case Inr{x}:
      T.lin(T.Claim{T.V{0n}, T.K{15n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{2n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}], [r, z], (x, (z1, Unit{})), {==})

# When it ends a craft, the last item is at most 15 visits from the end.
def near_end(w: From, +r: Nat, +a: Nat, +u: Nat, +z: Nat, +z1: T.Le(z, 1n), h: Rear(w, r, a, 0n, u, 1n, z)) -> T.Le(r, 15n):
  match w:
    case Back{}:
      (c, d) = h
      T.lin(T.Claim{T.V{0n}, T.K{15n}}, [T.Claim{T.Plus{T.V{0n}, T.K{11n}}, T.V{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [r, z], (d, (z1, Unit{})), {==})
    case Side{}:
      (c, h2) = h
      (d, e) = h2
      near_side(r, z, z1, e)

def back_free(made: Nat, +w: From, +r: Nat, +a: Nat, +u: Nat, +z: Nat, +p: Nat, +now: Nat, h: Keeps(made, w, r, a, 0n, u, 1n, z, p, now)) -> {made == 0n : Nat}:
  match made:
    case 0n:
      {==}
    case 1n:
      (+k, h1) = h
      (x, h2) = h1
      (y, h3) = h2
      (s, t) = h3
      (e, f) = s
      Empty.absurd({1n == 0n : Nat}, T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{0n}}], [k], (f, Unit{}), {==})))
    case 2n+m:
      Empty.absurd({2n+m == 0n : Nat}, h)

# Its silicon goes onto the start of the belt, which is open for it.
def back_gives(+made: Nat, +w: From, +r: Nat, +s: Nat, +a: Nat, +u: Nat, +z: Nat, +z2: Nat, +p: Nat, +now: Nat, +z1: T.Le(z, 1n), +top: T.Le(s, 29n), h: Half(made, w, r, a, 0n, u, 1n, z, p, now)) -> Half(made, Back{}, s, a, 39n, u, 0n, z2, p, now):
  (x, y) = h
  %Equal.sym(Nat, made, 0n, back_free(made, w, r, a, u, z, p, now, y)) : Half(_, Back{}, s, a, 39n, u, 0n, z2, p, now)
  ((top, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{10n}, T.K{0n}}}, T.Plus{T.K{39n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.K{29n}}], [s, z2], (top, Unit{}), {==})), Unit{})

def back_opens(+made: Nat, +w: From, +r: Nat, +a: Nat, +u: Nat, +z: Nat, +p: Nat, +now: Nat, +z1: T.Le(z, 1n), h: Half(made, w, r, a, 0n, u, 1n, z, p, now)) -> T.Le(r, 15n):
  (x, y) = h
  near_end(w, r, a, u, z, z1, x)

# ---- The belt is updated ----

def whose(w: From, r: Nat) -> From:
  match r:
    case 0n:
      Side{}
    case 1n++s:
      w

def pred_up(r: Nat, +q: Nat, h: T.Le(1n+q, A.pred(r))) -> T.Le(2n+q, r):
  match r:
    case 0n:
      h
    case 1n++s:
      h

def belt_side(+r: Nat, +q: Nat, +b: Nat, +v: Nat, +z: Nat, +z1: T.Le(z, 1n), +l: T.Le(2n+q, r), e: OneOf(T.Le(r, 15n), T.Le(Nat.add(r, v), Nat.add(b, Nat.add(2n, z))))) -> OneOf(T.Le(1n+q, 15n), T.Le(Nat.add(1n+q, v), Nat.add(b, Nat.add(2n, 0n)))):
  match e:
    case Inl{x}:
      Inl{T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.K{15n}}, [T.Claim{T.Plus{T.K{2n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.K{15n}}], [q, r], (l, (x, Unit{})), {==})}
    case Inr{x}:
      Inr{T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.K{2n}, T.K{0n}}}}, [T.Claim{T.Plus{T.K{2n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.K{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.K{1n}}], [q, r, v, b, z], (l, (x, (z1, Unit{}))), {==})}

def belt_rear(w: From, +r: Nat, s: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +z: Nat, +z1: T.Le(z, 1n), +u1: T.Le(u, 1n), +le: T.Le(s, A.pred(r)), h: Rear(w, r, a, b, u, v, z)) -> Rear(whose(w, s), s, a, b, u, v, 0n):
  match w s:
    case w 0n:
      ({==}, (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{2n}}}, [T.Claim{T.V{0n}, T.K{1n}}], [u, a], (u1, Unit{}), {==}), Inl{{==}}))
    case Back{} 1n++q:
      (c, d) = h
      +l = {pred_up(r, q, le) : T.Le(2n+q, r)}
      (T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.K{29n}}, [T.Claim{T.Plus{T.K{2n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.K{29n}}], [q, r], (l, (c, Unit{})), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.V{2n}}}, T.Plus{T.V{3n}, T.K{0n}}}, [T.Claim{T.Plus{T.K{2n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.K{10n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{1n}}], [q, r, v, b, z], (l, (d, (z1, Unit{}))), {==}))
    case Side{} 1n++q:
      (c, h2) = h
      (d, e) = h2
      +l = {pred_up(r, q, le) : T.Le(2n+q, r)}
      (T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.K{41n}}, [T.Claim{T.Plus{T.K{2n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.K{41n}}], [q, r], (l, (c, Unit{})), {==}),
        (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.K{2n}, T.K{0n}}}}, [T.Claim{T.Plus{T.K{2n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.K{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.K{1n}}], [q, r, u, a, z], (l, (d, (z1, Unit{}))), {==}),
          belt_side(r, q, b, v, z, z1, l, e)))

def pred_less(r: Nat) -> T.Le(r, 1n+A.pred(r)):
  match r:
    case 0n:
      {==}
    case 1n++s:
      A.le_refl(1n+s)

def belt_late(w: From, +r: Nat, s: Nat, +le: T.Le(s, A.pred(r)), h: Late(w, r)) -> Late(whose(w, s), s):
  match w s:
    case w 0n:
      {==}
    case Back{} 1n++q:
      Unit{}
    case Side{} 1n++q:
      A.le_trans(1n+q, r, 0n, A.le_trans(1n+q, 2n+q, r, A.le_succ(1n+q), pred_up(r, q, le)), h)

def belt_waits(+w: From, r: Nat, +s: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +z: Nat, +p: Nat, +now: Nat, +k: Nat, +z1: T.Le(z, 1n), +le: T.Le(s, A.pred(r)), h: Waits(w, r, a, b, u, v, z, p, now, k)) -> Waits(whose(w, s), s, a, b, u, v, 0n, p, now, k):
  match r:
    case 0n:
      (x, h2) = h
      (l, i) = x
      (y, h3) = h2
      (c, d) = y
      (g, t) = h3
      (+e, f) = g
      +s0 = {le : T.Le(s, 0n)}
      ((belt_late(w, 0n, s, le, l), i), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{10n}, T.V{1n}}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.Plus{T.K{13n}, T.Plus{T.V{3n}, T.V{1n}}}, T.V{2n}}], [s, u, a, k], (s0, (e, Unit{})), {==}),
        A.le_trans(s, 0n, Nat.add(k, Nat.add(7n, 0n)), s0, A.zero_le(Nat.add(k, Nat.add(7n, 0n))))), ((e, f), t)))
    case 1n++q:
      (x, h2) = h
      (l, i) = x
      (y, h3) = h2
      (c, d) = y
      ((belt_late(w, 1n+q, s, le, l), i), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{10n}, T.V{1n}}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.Plus{T.K{10n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{1n}}], [s, u, a, q, z], (le, (c, (z1, Unit{}))), {==}),
        T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{7n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.V{1n}, T.Plus{T.K{7n}, T.V{3n}}}}, T.Claim{T.V{3n}, T.K{1n}}], [s, k, q, z], (le, (d, (z1, Unit{}))), {==})), h3))

def belt_keeps(made: Nat, +w: From, +r: Nat, +s: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +z: Nat, +p: Nat, +now: Nat, +z1: T.Le(z, 1n), +le: T.Le(s, A.pred(r)), h: Keeps(made, w, r, a, b, u, v, z, p, now)) -> Keeps(made, whose(w, s), s, a, b, u, v, 0n, p, now):
  match made:
    case 0n:
      Unit{}
    case 1n:
      (+k, h1) = h
      (k, belt_waits(w, r, s, a, b, u, v, z, p, now, k, z1, le, h1))
    case 2n+m:
      h

def belt_moves(+made: Nat, +w: From, +r: Nat, +s: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +z: Nat, +p: Nat, +now: Nat, +z1: T.Le(z, 1n), +u1: T.Le(u, 1n), +le: T.Le(s, A.pred(r)), h: Half(made, w, r, a, b, u, v, z, p, now)) -> Half(made, whose(w, s), s, a, b, u, v, 0n, p, now):
  (x, y) = h
  (belt_rear(w, r, s, a, b, u, v, z, z1, u1, le, x), belt_keeps(made, w, r, s, a, b, u, v, z, p, now, z1, le, y))

# ---- The next tick begins ----

# The belt is updated in it, or it sleeps and is empty.
def Awake(+r: Nat, +z: Nat) -> Data:
  OneOf({z == 1n : Nat}, M.Both({z == 0n : Nat}, {r == 0n : Nat}))

def start_side(+q: Nat, +b: Nat, e: OneOf(T.Le(1n+q, 15n), T.Le(Nat.add(1n+q, 0n), Nat.add(b, 2n)))) -> OneOf(T.Le(1n+q, 15n), T.Le(Nat.add(1n+q, 1n), Nat.add(b, 3n))):
  match e:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.K{3n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.Plus{T.V{1n}, T.K{2n}}}], [q, b], (x, Unit{}), {==})}

def start_rear(w: From, r: Nat, +a: Nat, +b: Nat, +z: Nat, aw: Awake(r, z), h: Rear(w, r, a, b, 0n, 0n, 0n)) -> Rear(whose(w, r), r, a, b, 1n, 1n, z):
  match w r aw:
    case w 0n aw:
      ({==}, (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.K{2n}, T.V{1n}}}}, [], [a, z], Unit{}, {==}), Inl{{==}}))
    case Back{} 1n++q Inl{e}:
      (c, d) = h
      %Equal.sym(Nat, z, 1n, e) : Rear(Back{}, 1n+q, a, b, 1n, 1n, _)
      (c, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{11n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{10n}}, T.Plus{T.V{1n}, T.K{0n}}}], [q, b], (d, Unit{}), {==}))
    case Side{} 1n++q Inl{e}:
      (c, h2) = h
      (d, f) = h2
      %Equal.sym(Nat, z, 1n, e) : Rear(Side{}, 1n+q, a, b, 1n, 1n, _)
      (c, (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.K{3n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.Plus{T.V{1n}, T.K{2n}}}], [q, a], (d, Unit{}), {==}), start_side(q, b, f)))
    case w 1n++q Inr{e}:
      (f, g) = e
      Empty.absurd(Rear(w, 1n+q, a, b, 1n, 1n, z), A.succ_zero(q, g))

def start_late(w: From, r: Nat, h: Late(w, r)) -> Late(whose(w, r), r):
  match w r:
    case w 0n:
      {==}
    case Back{} 1n++q:
      Unit{}
    case Side{} 1n++q:
      h

# The number of the next tick (B.later): the timers start again after 20.
def twenty(+k: Nat) -> {B.rem5(Nat.add(k, 0n)) == B.rem5(1n+Nat.add(k, 19n)) : Nat}:
  %Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : {B.rem5(_) == B.rem5(1n+Nat.add(k, 19n)) : Nat}
  %A.add_comm(19n, k) : {B.rem5(k) == B.rem5(1n+_) : Nat}
  {==}

def later_same(+k: Nat, c: Nat, +le: T.Le(c, 19n)) -> {B.rem5(Nat.add(k, B.later(c))) == B.rem5(1n+Nat.add(k, c)) : Nat}:
  match c:
    case 0n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 1n), 1n+Nat.add(k, 0n), A.add_succ(k, 0n))
    case 1n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 2n), 1n+Nat.add(k, 1n), A.add_succ(k, 1n))
    case 2n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 3n), 1n+Nat.add(k, 2n), A.add_succ(k, 2n))
    case 3n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 4n), 1n+Nat.add(k, 3n), A.add_succ(k, 3n))
    case 4n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 5n), 1n+Nat.add(k, 4n), A.add_succ(k, 4n))
    case 5n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 6n), 1n+Nat.add(k, 5n), A.add_succ(k, 5n))
    case 6n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 7n), 1n+Nat.add(k, 6n), A.add_succ(k, 6n))
    case 7n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 8n), 1n+Nat.add(k, 7n), A.add_succ(k, 7n))
    case 8n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 9n), 1n+Nat.add(k, 8n), A.add_succ(k, 8n))
    case 9n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 10n), 1n+Nat.add(k, 9n), A.add_succ(k, 9n))
    case 10n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 11n), 1n+Nat.add(k, 10n), A.add_succ(k, 10n))
    case 11n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 12n), 1n+Nat.add(k, 11n), A.add_succ(k, 11n))
    case 12n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 13n), 1n+Nat.add(k, 12n), A.add_succ(k, 12n))
    case 13n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 14n), 1n+Nat.add(k, 13n), A.add_succ(k, 13n))
    case 14n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 15n), 1n+Nat.add(k, 14n), A.add_succ(k, 14n))
    case 15n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 16n), 1n+Nat.add(k, 15n), A.add_succ(k, 15n))
    case 16n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 17n), 1n+Nat.add(k, 16n), A.add_succ(k, 16n))
    case 17n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 18n), 1n+Nat.add(k, 17n), A.add_succ(k, 17n))
    case 18n:
      Equal.cong(Nat, Nat, x => B.rem5(x), Nat.add(k, 19n), 1n+Nat.add(k, 18n), A.add_succ(k, 18n))
    case 19n:
      twenty(k)
    case 20n+d:
      Empty.absurd({B.rem5(Nat.add(k, 0n)) == B.rem5(1n+Nat.add(k, 20n+d)) : Nat}, A.false_true(le))

def later_top(c: Nat) -> T.Le(B.later(c), 19n):
  match c:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}
    case 19n+d:
      {==}

def later_fires(+k: Nat, +c: Nat, +le: T.Le(c, 19n), +h: {B.rem5(Nat.add(1n+k, c)) == 0n : Nat}) -> {B.rem5(Nat.add(k, B.later(c))) == 0n : Nat}:
  %Equal.sym(Nat, B.rem5(Nat.add(k, B.later(c))), B.rem5(1n+Nat.add(k, c)), later_same(k, c, le)) : {_ == 0n : Nat}
  h

def start_ten(r: Nat, +a: Nat, +z: Nat, +k: Nat, +c: T.Le(Nat.add(r, 10n), Nat.add(a, 0n)), +e: T.Le(Nat.add(14n, Nat.add(k, 0n)), a), aw: Awake(r, z)) -> T.Le(Nat.add(r, 11n), Nat.add(a, z)):
  match r aw:
    case 0n aw:
      T.lin(T.Claim{T.K{11n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.Plus{T.K{14n}, T.Plus{T.V{2n}, T.K{0n}}}, T.V{0n}}], [a, z, k], (e, Unit{}), {==})
    case 1n++q Inl{g}:
      %Equal.sym(Nat, z, 1n, g) : T.Le(Nat.add(1n+q, 11n), Nat.add(a, _))
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{11n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{10n}}, T.Plus{T.V{1n}, T.K{0n}}}], [q, a], (c, Unit{}), {==})
    case 1n++q Inr{g}:
      (f, h) = g
      Empty.absurd(T.Le(Nat.add(1n+q, 11n), Nat.add(a, z)), A.succ_zero(q, h))

def start_seven(r: Nat, +z: Nat, +k: Nat, +d: T.Le(r, Nat.add(1n+k, 7n)), aw: Awake(r, z)) -> T.Le(r, Nat.add(k, Nat.add(7n, z))):
  match r aw:
    case 0n aw:
      A.zero_le(Nat.add(k, Nat.add(7n, z)))
    case 1n++q Inl{g}:
      %Equal.sym(Nat, z, 1n, g) : T.Le(1n+q, Nat.add(k, Nat.add(7n, _)))
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{8n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.K{7n}}}], [q, k], (d, Unit{}), {==})
    case 1n++q Inr{g}:
      (f, h) = g
      Empty.absurd(T.Le(1n+q, Nat.add(k, Nat.add(7n, z))), A.succ_zero(q, h))

def start_waits(+w: From, +r: Nat, +a: Nat, +b: Nat, +z: Nat, +c: Nat, k: Nat, +c19: T.Le(c, 19n), +aw: Awake(r, z), h: Waits(w, r, a, b, 0n, 0n, 0n, 0n, c, k)) ->
    Sigma<&2, &2, Nat, +j => Waits(whose(w, r), r, a, b, 1n, 1n, z, 1n, B.later(c), j)>:
  match k:
    case 0n:
      (x, h2) = h
      (l, i) = x
      Empty.absurd(Sigma<&2, &2, Nat, +j => Waits(whose(w, r), r, a, b, 1n, 1n, z, 1n, B.later(c), j)>, A.false_true(i))
    case 1n++j:
      (x, h2) = h
      (l, i) = x
      (y, h3) = h2
      (d, e) = y
      (g, t) = h3
      (+m, n) = g
      (j, ((start_late(w, r, l), T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{1n}}}, [], [j], Unit{}, {==})), ((start_ten(r, a, z, j, d, m, aw), start_seven(r, z, j, e, aw)),
        ((T.lin(T.Claim{T.Plus{T.K{13n}, T.Plus{T.V{0n}, T.K{1n}}}, T.V{1n}}, [T.Claim{T.Plus{T.K{14n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}], [j, a], (m, Unit{}), {==}),
            T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.V{1n}}], [j, b], (n, Unit{}), {==})), later_fires(j, c, c19, t)))))

def start_keeps(made: Nat, +w: From, +r: Nat, +a: Nat, +b: Nat, +z: Nat, +c: Nat, +c19: T.Le(c, 19n), +aw: Awake(r, z), h: Keeps(made, w, r, a, b, 0n, 0n, 0n, 0n, c)) -> Keeps(made, whose(w, r), r, a, b, 1n, 1n, z, 1n, B.later(c)):
  match made:
    case 0n:
      Unit{}
    case 1n:
      (+k, h1) = h
      start_waits(w, r, a, b, z, c, k, c19, aw, h1)
    case 2n+m:
      h

def half_starts(+made: Nat, +w: From, +r: Nat, +a: Nat, +b: Nat, +z: Nat, +c: Nat, +c19: T.Le(c, 19n), +aw: Awake(r, z), h: Half(made, w, r, a, b, 0n, 0n, 0n, 0n, c)) -> Half(made, whose(w, r), r, a, b, 1n, 1n, z, 1n, B.later(c)):
  (x, y) = h
  (start_rear(w, r, a, b, z, aw, x), start_keeps(made, w, r, a, b, z, c, c19, aw, y))
