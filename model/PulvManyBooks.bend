import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PulvManyCook.bend as Co
import ./PulvManySums.bend as S
import ./Timing.bend as T

# The sums of PulvManySums for four pulverizers, one turn at a time: what a
# pulverizer's turn (PulvManyCook) and the belt's turn (PulvManyRoll) do to them.
# Written by explore/pulver/many/proof/pre.py from ManyBooks.src.
#
# k, g, l, d, n, e, f as in PulvManySums. a: scrap in all four, w: their waits, u: their turns left,
# got: their ticks of work since the start.


def Books(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +u: Nat, +f: Nat, +base: Nat, +got: Nat) -> Data:
  M.Both(S.Many(k, 4n, g, l, a, w, d, n, e, u, f), S.Done(k, base, got, d))

def Wet(e: Nat, +l: Nat) -> Data:
  match e:
    case 0n:
      {l == 0n : Nat}
    case 1n+c:
      Unit

# While the belt has its turn: if its entry has room, nothing waits at the inlet.
def Dry(f: Nat, +e: Nat, +l: Nat) -> Data:
  match f:
    case 0n:
      Unit
    case 1n+c:
      Wet(e, l)

# In the first tick there is no power yet, but then the work isn't far behind.
def Cold(warm: Bool, +k: Nat, +d: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      T.Le(d, Nat.mul(4n, k))

def Limits(+k: Nat, +g: Nat, +l: Nat, +n: Nat, +e: Nat) -> Data:
  M.Both(T.Le(g, Nat.mul(40n, k)), M.Both(T.Le(l, 5n), M.Both(T.Le(n, 3n), T.Le(e, 15n))))

# ---- From one scrap to k ----

def split_up(+k: Nat, +a: Nat, +w: Nat) -> {Nat.mul(Nat.add(Nat.mul(40n, a), w), k) == Nat.add(Nat.mul(40n, Nat.mul(a, k)), Nat.mul(w, k)) : Nat}:
  %A.mul_assoc(40n, a, k) : {Nat.mul(Nat.add(Nat.mul(40n, a), w), k) == Nat.add(_, Nat.mul(w, k)) : Nat}
  A.add_mul(Nat.mul(40n, a), w, k)

def step_up(+k: Nat, +a: Nat, +w: Nat, +b: Nat, +z: Nat, +h: T.Le(Nat.add(Nat.mul(40n, a), w), Nat.add(Nat.add(Nat.mul(40n, b), z), 1n))) -> T.Le(Nat.add(Nat.mul(40n, Nat.mul(a, k)), Nat.mul(w, k)), Nat.add(Nat.add(Nat.mul(40n, Nat.mul(b, k)), Nat.mul(z, k)), Nat.mul(1n, k))):
  +one = {split_up(k, a, w) : {Nat.mul(Nat.add(Nat.mul(40n, a), w), k) == Nat.add(Nat.mul(40n, Nat.mul(a, k)), Nat.mul(w, k)) : Nat}}
  +two = {split_up(k, b, z) : {Nat.mul(Nat.add(Nat.mul(40n, b), z), k) == Nat.add(Nat.mul(40n, Nat.mul(b, k)), Nat.mul(z, k)) : Nat}}
  %one : T.Le(_, Nat.add(Nat.add(Nat.mul(40n, Nat.mul(b, k)), Nat.mul(z, k)), Nat.mul(1n, k)))
  %two : T.Le(Nat.mul(Nat.add(Nat.mul(40n, a), w), k), Nat.add(_, Nat.mul(1n, k)))
  %A.add_mul(Nat.add(Nat.mul(40n, b), z), 1n, k) : T.Le(Nat.mul(Nat.add(Nat.mul(40n, a), w), k), _)
  A.mul_le_mul_r(Nat.add(Nat.mul(40n, a), w), Nat.add(Nat.add(Nat.mul(40n, b), z), 1n), k, h)

def some_up(+k: Nat, +b: Nat, +z: Nat, +h: T.Le(156n, Nat.add(Nat.mul(40n, b), z))) -> S.Stocked(k, 4n, b, z):
  +h2 = {(%split_up(k, b, z) : T.Le(Nat.mul(156n, k), _); A.mul_le_mul_r(156n, Nat.add(Nat.mul(40n, b), z), k, h)) : T.Le(Nat.mul(156n, k), Nat.add(Nat.mul(40n, Nat.mul(b, k)), Nat.mul(z, k)))}
  T.lin(T.Claim{T.Times{39n, T.Times{4n, T.V{0n}}}, T.Plus{T.Times{40n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Times{156n, T.V{0n}}, T.Plus{T.Times{40n, T.V{1n}}, T.V{2n}}}], [k, Nat.mul(b, k), Nat.mul(z, k)], (h2, Unit{}), {==})

def times(+a: Nat, +c: Nat, +k: Nat, +h: T.Le(a, c)) -> T.Le(Nat.mul(a, k), Nat.mul(c, k)):
  A.mul_le_mul_r(a, c, k, h)

# ---- A pulverizer's turn ----

# Of one: a scrap, w ticks in which its craft surely doesn't end, got its ticks of work.
# ra, rw, ru, rg: the same for the other three together.
def Others(+ra: Nat, +rw: Nat) -> Data:
  M.Both(T.Le(ra, 30n), M.Both(T.Le(rw, 117n), T.Le(117n, Nat.add(Nat.mul(40n, ra), rw))))

def Turn(+warm: Bool, +k: Nat, +g: Nat, +l: Nat, +n: Nat, +e: Nat, +f: Nat, +base: Nat, +ra: Nat, +rw: Nat, +ru: Nat, +rg: Nat, +a2: Nat, +w2: Nat, +y: Nat, +had: Nat) -> Type:
  &d2:Nat -> M.Both(Books(k, g, l, Nat.add(a2, ra), Nat.add(w2, rw), d2, n, e, ru, f, base, Nat.add(Nat.add(y, had), rg)), Cold(warm, k, d2))

def cold_low(+k: Nat, +d: Nat, +h: T.Le(d, Nat.mul(4n, k))) -> T.Le(d, Nat.mul(40n, Nat.mul(10n, Nat.mul(4n, k)))):
  T.lin(T.Claim{T.V{0n}, T.Times{40n, T.Times{10n, T.Times{4n, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}], [d, k], (h, Unit{}), {==})

def rests_low(+k: Nat, +g: Nat, +l: Nat, +d: Nat, +n: Nat, +e: Nat, +ra: Nat, +w: Nat, +rw: Nat, +lim: Limits(k, g, l, n, e), +oth: Others(ra, rw), +w39: T.Le(w, 39n), line: S.Line(k, 4n, g, l, ra, Nat.add(w, rw), d, n)) -> T.Le(d, Nat.mul(40n, Nat.mul(10n, Nat.mul(4n, k)))):
  (+g4, (+l5, (+n3, +e15))) = lim
  (+ra3, (+rw3, +st)) = oth
  +i = {times(ra, 30n, k, ra3) : T.Le(Nat.mul(ra, k), Nat.mul(30n, k))}
  +j = {times(Nat.add(w, rw), 156n, k, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{156n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{117n}}], [w, rw], (w39, (rw3, Unit{})), {==})) : T.Le(Nat.mul(Nat.add(w, rw), k), Nat.mul(156n, k))}
  S.idle_low(k, 4n, g, l, ra, Nat.add(w, rw), d, n, e, g4, times(n, 3n, k, n3), times(l, 5n, k, l5), T.lin(T.Claim{T.V{0n}, T.Times{39n, T.Times{4n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Times{156n, T.V{1n}}}], [Nat.mul(Nat.add(w, rw), k), k], (j, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.V{1n}}, T.Times{10n, T.Times{4n, T.V{0n}}}}, [T.Claim{T.V{1n}, T.Times{30n, T.V{0n}}}], [k, Nat.mul(ra, k)], (i, Unit{}), {==}), line)

def waits(+warm: Bool, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +f: Nat, +base: Nat, +had: Nat, +ra: Nat, +rw: Nat, +ru: Nat, +rg: Nat, +w39: T.Le(w, 39n), +lim: Limits(k, g, l, n, e), +oth: Others(ra, rw), +low: T.Le(d, Nat.mul(40n, Nat.mul(10n, Nat.mul(4n, k)))), +cold: Cold(warm, k, d), h: Books(k, g, l, Nat.add(a, ra), Nat.add(w, rw), d, n, e, 1n+ru, f, base, Nat.add(had, rg))) -> Turn(warm, k, g, l, n, e, f, base, ra, rw, ru, rg, a, w, 0n, had):
  (s, dn) = h
  (d, ((S.many_wait(k, 4n, g, l, Nat.add(a, ra), Nat.add(w, rw), d, n, e, ru, f, low, s), dn), cold))

def line_of(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +u: Nat, +f: Nat, +base: Nat, +got: Nat, h: Books(k, g, l, a, w, d, n, e, u, f, base, got)) -> S.Line(k, 4n, g, l, a, w, d, n):
  ((line, more), dn) = h
  line

def low_now(warm: Bool, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +f: Nat, +base: Nat, +had: Nat, +ra: Nat, +rw: Nat, +ru: Nat, +rg: Nat, +w39: T.Le(w, 39n), +lim: Limits(k, g, l, n, e), +oth: Others(ra, rw), +rested: Co.Rested(warm, a), +cold: Cold(warm, k, d), +h: Books(k, g, l, Nat.add(a, ra), Nat.add(w, rw), d, n, e, 1n+ru, f, base, Nat.add(had, rg))) -> T.Le(d, Nat.mul(40n, Nat.mul(10n, Nat.mul(4n, k)))):
  match warm:
    case True{}:
      rests_low(k, g, l, d, n, e, ra, w, rw, lim, oth, w39, (%rested : S.Line(k, 4n, g, l, Nat.add(_, ra), Nat.add(w, rw), d, n);
        line_of(k, g, l, Nat.add(a, ra), Nat.add(w, rw), d, n, e, 1n+ru, f, base, Nat.add(had, rg), h)))
    case False{}:
      cold_low(k, d, cold)

def warm_cold(warm: Bool, +k: Nat, +d: Nat, +on: M.Yes(warm)) -> Cold(warm, k, d):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      Empty.absurd(Cold(False{}, k, d), M.clash(on))

def few(+k: Nat, +e: Nat, +h: T.Le(e, 15n)) -> T.Le(Nat.mul(e, Nat.mul(4n, k)), Nat.mul(200n, k)):
  T.lin(T.Claim{T.V{0n}, T.Times{200n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{15n, T.Times{4n, T.V{1n}}}}], [Nat.mul(e, Nat.mul(4n, k)), k], (A.mul_le_mul_r(e, 15n, Nat.mul(4n, k), h), Unit{}), {==})

def worked(+warm: Bool, +k: Nat, +g: Nat, +l: Nat, +n: Nat, +e: Nat, +f: Nat, +base: Nat, +d: Nat, +had: Nat, +ra: Nat, +rw: Nat, +ru: Nat, +rg: Nat, +a2: Nat, +w2: Nat, +on: M.Yes(warm), +dn: S.Done(k, base, Nat.add(had, rg), d), x: S.Worked(k, 4n, g, l, Nat.add(a2, ra), Nat.add(w2, rw), d, n, e, ru, f)) -> Turn(warm, k, g, l, n, e, f, base, ra, rw, ru, rg, a2, w2, 1n, had):
  (+v, both) = x
  (+le, s) = both
  (v, ((s, S.done_work(k, base, Nat.add(had, rg), d, v, le, dn)), warm_cold(warm, k, v, on)))

law mill_turn:
  for y: Nat
  for +mk: Nat
  for +warm: Bool
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f: Nat
  for +base: Nat
  for +had: Nat
  for +ra: Nat
  for +rw: Nat
  for +ru: Nat
  for +rg: Nat
  for +a2: Nat
  for +w2: Nat
  for +w39: T.Le(w, 39n)
  for +lim: Limits(k, g, l, n, e)
  for +oth: Others(ra, rw)
  for +cold: Cold(warm, k, d)
  for did: Co.Did(y, mk, warm, a, w, a2, w2)
  for +h: Books(k, g, l, Nat.add(a, ra), Nat.add(w, rw), d, n, e, 1n+ru, f, base, Nat.add(had, rg))
  Turn(warm, k, g, l, n, e, f, base, ra, rw, ru, rg, a2, w2, y, had)

def mill_turn(y, mk, warm, k, g, l, a, w, d, n, e, f, base, had, ra, rw, ru, rg, a2, w2, w39, lim, oth, cold, did, h):
  match y:
    case 0n:
      (+ea, (+ew, rested)) = did
      %Equal.sym(Nat, a2, a, ea) : Turn(warm, k, g, l, n, e, f, base, ra, rw, ru, rg, _, w2, 0n, had)
      %Equal.sym(Nat, w2, w, ew) : Turn(warm, k, g, l, n, e, f, base, ra, rw, ru, rg, a, _, 0n, had)
      waits(warm, k, g, l, a, w, d, n, e, f, base, had, ra, rw, ru, rg, w39, lim, oth, low_now(warm, k, g, l, a, w, d, n, e, f, base, had, ra, rw, ru, rg, w39, lim, oth, rested, cold, h), cold, h)
    case 1n:
      (g4, (l5, (n3, +e15))) = lim
      (ra3, (rw3, +st)) = oth
      (+on, (+step, (+full, more))) = did
      (s, +dn) = h
      worked(warm, k, g, l, n, e, f, base, d, had, ra, rw, ru, rg, a2, w2, on, dn,
        S.many_work(k, 4n, g, l, Nat.add(a, ra), Nat.add(w, rw), d, n, e, Nat.add(a2, ra), Nat.add(w2, rw), ru, f, few(k, e, e15),
          step_up(k, Nat.add(a, ra), Nat.add(w, rw), Nat.add(a2, ra), Nat.add(w2, rw), T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{4n}, T.V{1n}}}, T.Plus{T.V{5n}, T.V{3n}}}, T.K{1n}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{40n, T.V{4n}}, T.V{5n}}, T.K{1n}}}], [a, ra, w, rw, a2, w2], (step, Unit{}), {==})),
          some_up(k, Nat.add(a2, ra), Nat.add(w2, rw), T.lin(T.Claim{T.K{156n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.K{39n}, T.Plus{T.Times{40n, T.V{0n}}, T.V{2n}}}, T.Claim{T.K{117n}, T.Plus{T.Times{40n, T.V{1n}}, T.V{3n}}}], [a2, ra, w2, rw], (full, (st, Unit{})), {==})), s))
    case 2n+c:
      Empty.absurd(Turn(warm, k, g, l, n, e, f, base, ra, rw, ru, rg, a2, w2, 2n+c, had), M.clash(did))

# ---- The belt's turn ----

# It moved, or it had no items: then its entry has room one turn earlier, or it has it already.
def opened(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +u: Nat, +base: Nat, +got: Nat, +g4: T.Le(g, Nat.mul(40n, k)), +dry: {l == 0n : Nat}, +h: Books(k, g, l, a, w, d, n, 0n, u, 1n, base, got)) -> Books(k, g, l, a, w, d, n, 0n, u, 0n, base, got):
  (s, dn) = h
  +line = {(%dry : S.Line(k, 4n, g, _, a, w, d, n); line_of(k, g, l, a, w, d, n, 0n, u, 1n, base, got, h)) : T.Le(Nat.add(d, Nat.mul(39n, Nat.mul(4n, k))), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), Nat.add(Nat.mul(n, k), Nat.mul(0n, k)))), Nat.add(g, Nat.mul(w, k))))}
  (S.many_open(k, 4n, g, l, a, w, d, n, 0n, u, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.Times{4n, T.V{1n}}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{5n, T.V{1n}}}}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.Times{4n, T.V{1n}}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{0n, T.V{1n}}}}}, T.Plus{T.V{5n}, T.V{4n}}}}, T.Claim{T.V{5n}, T.Times{40n, T.V{1n}}}], [d, k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(w, k), g], (line, (g4, Unit{})), {==}), s), dn)

def rolled(e: Nat, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +u: Nat, +base: Nat, +got: Nat, +g4: T.Le(g, Nat.mul(40n, k)), +dry: Dry(1n, e, l), +h: Books(k, g, l, a, w, d, n, e, u, 1n, base, got)) -> Books(k, g, l, a, w, d, n, A.pred(e), u, 0n, base, got):
  match e:
    case 0n:
      opened(k, g, l, a, w, d, n, u, base, got, g4, dry, h)
    case 1n+c:
      (s, dn) = h
      (S.many_slide(k, 4n, g, l, a, w, d, n, c, u, s), dn)

def forty(+k: Nat) -> {Nat.mul(40n, k) == Nat.mul(10n, Nat.mul(4n, k)) : Nat}:
  A.le_antisym(Nat.mul(40n, k), Nat.mul(10n, Nat.mul(4n, k)), T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Times{10n, T.Times{4n, T.V{0n}}}}, [], [k], Unit{}, {==}), T.lin(T.Claim{T.Times{10n, T.Times{4n, T.V{0n}}}, T.Times{40n, T.V{0n}}}, [], [k], Unit{}, {==}))

# A pulverizer took the front item.
def handed(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +u: Nat, +f: Nat, +base: Nat, +got: Nat, h: Books(k, g, l, a, w, d, 1n+n, e, u, f, base, got)) -> Books(k, g, l, 1n+a, w, d, n, e, u, f, base, got):
  (s, dn) = h
  (S.many_give(k, 4n, g, l, a, w, d, n, e, u, f, s), dn)

# All four are full, so it stays.
def refused(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +u: Nat, +base: Nat, +got: Nat, +u4: T.Le(u, 4n), +full: T.Le(40n, a), h: Books(k, g, l, a, w, d, 1n+n, e, u, 1n, base, got)) -> Books(k, g, l, a, w, d, 1n+n, 15n, u, 0n, base, got):
  (s, dn) = h
  (S.many_stuck(k, 4n, g, l, a, w, d, n, e, u, 1n, 15n, T.lin(T.Claim{T.Plus{T.Times{15n, T.Times{4n, T.V{0n}}}, T.Times{40n, T.Times{4n, T.V{0n}}}}, T.Times{240n, T.V{0n}}}, [], [k], Unit{}, {==}), times(u, 4n, k, u4), (%forty(k) : T.Le(_, Nat.mul(a, k)); times(40n, a, k, full)), s), dn)
