import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandBlocks.bend as X
import ./RandLaw.bend as L
import ./Rate.bend as R
import ./Timing.bend as T

# Towards the law: how the counts of a run add up when it is cut into rounds. RandTable.bend
# puts the rounds together.

# ---- Sums of tallies ----

def plus_nil(xs: +List<Nat>) -> {L.plus(xs, Nil{}) == xs : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, r}:
      {==}

def plus_assoc(xs: +List<Nat>, ys: +List<Nat>, zs: +List<Nat>) -> {L.plus(xs, L.plus(ys, zs)) == L.plus(L.plus(xs, ys), zs) : +List<Nat>}:
  match xs ys zs:
    case Nil{} ys zs:
      {==}
    case Con{x, r} Nil{} zs:
      {==}
    case Con{x, r} Con{y, s} Nil{}:
      {==}
    case Con{+x, +r} Con{+y, +s} Con{+z, +t}:
      %plus_assoc(r, s, t) : {Nat.add(x, Nat.add(y, z)) <> L.plus(r, L.plus(s, t)) == Nat.add(Nat.add(x, y), z) <> _ : +List<Nat>}
      %Equal.sym(Nat, Nat.add(Nat.add(x, y), z), Nat.add(x, Nat.add(y, z)), A.add_assoc(x, y, z)) : {Nat.add(x, Nat.add(y, z)) <> L.plus(r, L.plus(s, t)) == _ <> L.plus(r, L.plus(s, t)) : +List<Nat>}
      {==}

def nth_plus(xs: +List<Nat>, ys: +List<Nat>, i: Nat) -> {G.nth0(L.plus(xs, ys), i) == Nat.add(G.nth0(xs, i), G.nth0(ys, i)) : Nat}:
  match xs ys i:
    case Nil{} ys i:
      {==}
    case Con{+x, r} Nil{} 0n:
      Equal.sym(Nat, Nat.add(x, 0n), x, A.add_zero(x))
    case Con{x, +r} Nil{} 1n++i:
      Equal.sym(Nat, Nat.add(G.nth0(r, i), 0n), G.nth0(r, i), A.add_zero(G.nth0(r, i)))
    case Con{x, r} Con{y, s} 0n:
      {==}
    case Con{x, r} Con{y, s} 1n+i:
      nth_plus(r, s, i)

def and_assoc(a: Bool, -b: Bool, -c: Bool) -> {(a && (b && c)) == ((a && b) && c) : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def tally_eq(+w: Nat, -w2: Nat, +m: +List<Nat>, -m2: +List<Nat>, +g: +List<Nat>, -g2: +List<Nat>, +c: Bool, -c2: Bool, e1: {w == w2 : Nat}, e2: {m == m2 : +List<Nat>},
  e3: {g == g2 : +List<Nat>}, e4: {c == c2 : Bool}) -> {L.Tally{w, m, g, c} == L.Tally{w2, m2, g2, c2} : L.Tally}:
  %e1 : {L.Tally{w, m, g, c} == L.Tally{_, m2, g2, c2} : L.Tally}
  %e2 : {L.Tally{w, m, g, c} == L.Tally{w, _, g2, c2} : L.Tally}
  %e3 : {L.Tally{w, m, g, c} == L.Tally{w, m, _, c2} : L.Tally}
  %e4 : {L.Tally{w, m, g, c} == L.Tally{w, m, g, _} : L.Tally}
  {==}

def add_assoc(a: L.Tally, b: L.Tally, c: L.Tally) -> {L.add(a, L.add(b, c)) == L.add(L.add(a, b), c) : L.Tally}:
  match a b c:
    case L.Tally{+w1, +m1, +g1, +c1} L.Tally{+w2, +m2, +g2, +c2} L.Tally{+w3, +m3, +g3, +c3}:
      tally_eq(Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(w1, w2), w3), L.plus(m1, L.plus(m2, m3)), L.plus(L.plus(m1, m2), m3), L.plus(g1, L.plus(g2, g3)), L.plus(L.plus(g1, g2), g3),
        c1 && (c2 && c3), (c1 && c2) && c3, Equal.sym(Nat, Nat.add(Nat.add(w1, w2), w3), Nat.add(w1, Nat.add(w2, w3)), A.add_assoc(w1, w2, w3)), plus_assoc(m1, m2, m3), plus_assoc(g1, g2, g3), and_assoc(c1, c2, c3))

# ---- Runs one after the other ----

def after(w: +List<L.Day>, x: X.Live) -> X.Live:
  match w:
    case Nil{}:
      x
    case Con{d, r}:
      after(r, L.next(d, x))

def app(a: +List<L.Day>, b: +List<L.Day>) -> +List<L.Day>:
  match a:
    case Nil{}:
      b
    case Con{d, r}:
      d <> app(r, b)

def zero_add(t: L.Tally) -> {t == L.add(L.zero(), t) : L.Tally}:
  match t:
    case L.Tally{w, m, g, c}:
      {==}

def total_app(a: +List<L.Day>, +b: +List<L.Day>, +x: X.Live, +ss: +List<L.Sort>) ->
    {L.total(app(a, b), x, ss) == L.add(L.total(a, x, ss), L.total(b, after(a, x), ss)) : L.Tally}:
  match a:
    case Nil{}:
      zero_add(L.total(b, x, ss))
    case Con{+d, +r}:
      %Equal.sym(L.Tally, L.total(app(r, b), L.next(d, x), ss), L.add(L.total(r, L.next(d, x), ss), L.total(b, after(r, L.next(d, x)), ss)), total_app(r, b, L.next(d, x), ss)) :
        {L.add(L.day(d, x, ss), _) == L.add(L.add(L.day(d, x, ss), L.total(r, L.next(d, x), ss)), L.total(b, after(r, L.next(d, x)), ss)) : L.Tally}
      add_assoc(L.day(d, x, ss), L.total(r, L.next(d, x), ss), L.total(b, after(r, L.next(d, x)), ss))

def days_app(a: +List<L.Day>, +b: +List<L.Day>) -> {L.days(app(a, b)) == Nat.add(L.days(a), L.days(b)) : Nat}:
  match a:
    case Nil{}:
      {==}
    case Con{d, +r}:
      %Equal.sym(Nat, L.days(app(r, b)), Nat.add(L.days(r), L.days(b)), days_app(r, b)) : {1n+_ == 1n+Nat.add(L.days(r), L.days(b)) : Nat}
      {==}

# n days.
def Days(n: Nat) -> Data:
  match n:
    case 0n:
      Unit
    case 1n+k:
      M.Both(L.Day, Days(k))

def first(-k: Nat, v: Days(1n+k)) -> L.Day:
  (d, r) = v
  d

def others(-k: Nat, v: Days(1n+k)) -> Days(k):
  (d, r) = v
  r

def list(n: Nat, v: Days(n)) -> +List<L.Day>:
  match n:
    case 0n:
      Nil{}
    case 1n++k:
      +u = v
      first(k, u) <> list(k, others(k, u))

# Days in which nothing comes, to fill up.
def idle(n: Nat) -> Days(n):
  match n:
    case 0n:
      Unit{}
    case 1n+k:
      (L.Day{S.Haul{Nil{}}, Nil{}}, idle(k))

# w is shorter than n days: with some more it is n days. Or it starts with n days.
def Cut(+n: Nat, +w: +List<L.Day>) -> Type:
  Sigma<&2, &2, Days(n), v => Sigma<&2, &2, +List<L.Day>, z => M.Both(T.Le(L.days(w), n), {list(n, v) == app(w, z) : +List<L.Day>})>> |
  Sigma<&2, &2, Days(n), v => Sigma<&2, &2, +List<L.Day>, z => {w == app(list(n, v), z) : +List<L.Day>}>>

def cut_more(+k: Nat, +d: L.Day, +r: +List<L.Day>, c: Cut(k, r)) -> Cut(1n+k, d <> r):
  match c:
    case Inl{x}:
      (+v, y) = x
      (+z, u) = y
      (+le, +e) = u
      Inl{((d, v), (z, (le, (%e : {d <> list(k, v) == d <> _ : +List<L.Day>} {==}))))}
    case Inr{x}:
      (+v, y) = x
      (+z, +e) = y
      Inr{((d, v), (z, (%Equal.sym(+List<L.Day>, r, app(list(k, v), z), e) : {d <> _ == d <> app(list(k, v), z) : +List<L.Day>} {==})))}

def cut(n: Nat, w: +List<L.Day>) -> Cut(n, w):
  match n w:
    case 0n +w:
      Inr{(Unit{}, (w, {==}))}
    case 1n++k Nil{}:
      Inl{(idle(1n+k), (list(1n+k, idle(1n+k)), ({==}, {==})))}
    case 1n++k Con{+d, +r}:
      cut_more(k, d, r, cut(k, r))

# ---- Bounds ----

def low(xs: +List<Nat>, +b: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      Nat.is_le(x, b) && low(r, b)

def low_at(xs: +List<Nat>, i: Nat, +b: Nat, +h: M.Yes(low(xs, b))) -> T.Le(G.nth0(xs, i), b):
  match xs i:
    case Nil{} i:
      A.zero_le(b)
    case Con{+x, +r} 0n:
      M.left(Nat.is_le(x, b), low(r, b), h)
    case Con{+x, +r} 1n+i:
      low_at(r, i, b, M.right(Nat.is_le(x, b), low(r, b), h))

# ---- A round ----

# What a print does in p days from the state k of the table: it gets to a state of the table, its
# makers do work ticks of work, no outlet gives a wrong item, and what was drawn and hasn't come
# out by now is on its way (pend).
def Went(st: Nat -> X.Live, pend: Nat -> +List<Nat>, +size: Nat, +p: Nat, +work: Nat, +b: Nat, +ss: +List<L.Sort>, k: Nat, +v: Days(p)) -> Type:
  Sigma<&2, &2, Nat, j => Sigma<&2, &2, +List<Nat>, made => Sigma<&2, &2, +List<Nat>, gave =>
    M.Both(M.Yes(Nat.is_lt(j, size)), M.Both({after(list(p, v), st(k)) == st(j) : X.Live},
      M.Both({L.total(list(p, v), st(k), ss) == L.Tally{work, made, gave, True{}} : L.Tally},
        M.Both({L.plus(made, pend(k)) == L.plus(gave, pend(j)) : +List<Nat>}, M.Yes(low(made, b))))))>>>

def Round(st: Nat -> X.Live, pend: Nat -> +List<Nat>, +size: Nat, +p: Nat, +work: Nat, +b: Nat, +ss: +List<L.Sort>, k: Nat) -> Type:
  @+v:Days(p) -> Went(st, pend, size, p, work, b, ss, k, v)

# How far a run may be behind, with r = a / d, n copies and what was on its way.
def Fine(+a: Nat, +d: Nat, +n: Nat, +p: Nat, +b: Nat, +k: +List<Nat>, +w: Nat, +t: L.Tally) -> Type:
  T.Le(Nat.mul(a, w), Nat.add(Nat.mul(d, Nat.mul(n, L.work_of(t))), Nat.mul(a, p))) &
    ((@+i:Nat -> T.Le(Nat.add(G.nth0(L.made_of(t), i), G.nth0(k, i)), Nat.add(G.nth0(L.gave_of(t), i), Nat.add(b, b)))) & M.Yes(L.clean_of(t)))

def fine_short(+a: Nat, +d: Nat, +n: Nat, +p: Nat, +b: Nat, +k: +List<Nat>, +w: Nat, +le: T.Le(w, p), +lk: M.Yes(low(k, b)), t: L.Tally, u: L.Tally, +work: Nat, +made: +List<Nat>, +gave: +List<Nat>,
  +lm: M.Yes(low(made, b)), +e: {L.add(t, u) == L.Tally{work, made, gave, True{}} : L.Tally}) -> Fine(a, d, n, p, b, k, w, t):
  match t u:
    case L.Tally{+w1, +m1, +g1, +c1} L.Tally{+w2, +m2, +g2, +c2}:
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [Nat.mul(a, w), Nat.mul(d, Nat.mul(n, w1)), Nat.mul(a, p)],
          (A.mul_le_mul_l(a, w, p, le), Unit{}), {==}),
        (+i =>
            +em = {(%e : {L.plus(m1, m2) == L.made_of(_) : +List<Nat>} {==}) : {L.plus(m1, m2) == made : +List<Nat>}}
            +le1 = {(%nth_plus(m1, m2, i) : T.Le(_, b)
              %Equal.sym(+List<Nat>, L.plus(m1, m2), made, em) : T.Le(G.nth0(_, i), b)
              low_at(made, i, b, lm)) : T.Le(Nat.add(G.nth0(m1, i), G.nth0(m2, i)), b)}
            T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{3n}}, T.Claim{T.V{1n}, T.V{3n}}],
              [G.nth0(m1, i), G.nth0(k, i), G.nth0(g1, i), b, G.nth0(m2, i)], (le1, (low_at(k, i, b, lk), Unit{})), {==}),
          M.left(c1, c2, (%e : {L.clean_of(L.add(L.Tally{w1, m1, g1, c1}, L.Tally{w2, m2, g2, c2})) == L.clean_of(_) : Bool} {==}))))

# A whole round and then the days of a run from its end.
def fine_long(+a: Nat, +d: Nat, +n: Nat, +p: Nat, +b: Nat, +k: +List<Nat>, +j: +List<Nat>, +w: Nat, +work: Nat, +made: +List<Nat>, +gave: +List<Nat>, u: L.Tally,
  +rate: T.Le(Nat.mul(a, p), Nat.mul(d, Nat.mul(n, work))), +even: {L.plus(made, k) == L.plus(gave, j) : +List<Nat>}, f: Fine(a, d, n, p, b, j, w, u)) ->
    Fine(a, d, n, p, b, k, Nat.add(p, w), L.add(L.Tally{work, made, gave, True{}}, u)):
  match u:
    case L.Tally{+w2, +m2, +g2, +c2}:
      (+f1, f23) = f
      (f2, f3) = f23
      (%Equal.sym(Nat, Nat.mul(a, Nat.add(p, w)), Nat.add(Nat.mul(a, p), Nat.mul(a, w)), A.mul_add(a, p, w)) :
          T.Le(_, Nat.add(Nat.mul(d, Nat.mul(n, Nat.add(work, w2))), Nat.mul(a, p)))
        %Equal.sym(Nat, Nat.mul(n, Nat.add(work, w2)), Nat.add(Nat.mul(n, work), Nat.mul(n, w2)), A.mul_add(n, work, w2)) :
          T.Le(Nat.add(Nat.mul(a, p), Nat.mul(a, w)), Nat.add(Nat.mul(d, _), Nat.mul(a, p)))
        %Equal.sym(Nat, Nat.mul(d, Nat.add(Nat.mul(n, work), Nat.mul(n, w2))), Nat.add(Nat.mul(d, Nat.mul(n, work)), Nat.mul(d, Nat.mul(n, w2))), A.mul_add(d, Nat.mul(n, work), Nat.mul(n, w2))) :
          T.Le(Nat.add(Nat.mul(a, p), Nat.mul(a, w)), Nat.add(_, Nat.mul(a, p)))
        T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{0n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{0n}}}],
          [Nat.mul(a, p), Nat.mul(a, w), Nat.mul(d, Nat.mul(n, work)), Nat.mul(d, Nat.mul(n, w2))], (rate, (f1, Unit{})), {==}),
        (+i =>
            +e = {(%nth_plus(made, k, i) : {_ == Nat.add(G.nth0(gave, i), G.nth0(j, i)) : Nat}
              %nth_plus(gave, j, i) : {G.nth0(L.plus(made, k), i) == _ : Nat}
              %even : {G.nth0(L.plus(made, k), i) == G.nth0(_, i) : Nat}
              {==}) : {Nat.add(G.nth0(made, i), G.nth0(k, i)) == Nat.add(G.nth0(gave, i), G.nth0(j, i)) : Nat}}
            %Equal.sym(Nat, G.nth0(L.plus(made, m2), i), Nat.add(G.nth0(made, i), G.nth0(m2, i)), nth_plus(made, m2, i)) :
              T.Le(Nat.add(_, G.nth0(k, i)), Nat.add(G.nth0(L.plus(gave, g2), i), Nat.add(b, b)))
            %Equal.sym(Nat, G.nth0(L.plus(gave, g2), i), Nat.add(G.nth0(gave, i), G.nth0(g2, i)), nth_plus(gave, g2, i)) :
              T.Le(Nat.add(Nat.add(G.nth0(made, i), G.nth0(m2, i)), G.nth0(k, i)), Nat.add(_, Nat.add(b, b)))
            T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{6n}}},
              [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{5n}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.Plus{T.V{4n}, T.V{6n}}}],
              [G.nth0(made, i), G.nth0(m2, i), G.nth0(k, i), G.nth0(gave, i), G.nth0(g2, i), G.nth0(j, i), Nat.add(b, b)],
              (A.le_of_eq(Nat.add(G.nth0(made, i), G.nth0(k, i)), Nat.add(G.nth0(gave, i), G.nth0(j, i)), e), (f2(i), Unit{})), {==}),
          f3))

def fine_nil(+a: Nat, +d: Nat, +n: Nat, +p: Nat, +b: Nat, +k: +List<Nat>, +lk: M.Yes(low(k, b))) -> Fine(a, d, n, p, b, k, 0n, L.zero()):
  (%Equal.sym(Nat, Nat.mul(a, 0n), 0n, A.mul_zero(a)) : T.Le(_, Nat.add(Nat.mul(d, Nat.mul(n, 0n)), Nat.mul(a, p))); A.zero_le(Nat.add(Nat.mul(d, Nat.mul(n, 0n)), Nat.mul(a, p))),
    (+i => T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [G.nth0(k, i), b], (low_at(k, i, b, lk), Unit{}), {==}), {==}))

def days_list(n: Nat, v: Days(n)) -> {L.days(list(n, v)) == n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++k:
      (d, +r) = v
      %Equal.sym(Nat, L.days(list(k, r)), k, days_list(k, r)) : {1n+_ == 1n+k : Nat}
      {==}

def shorter(+q: Nat, +z: Nat, +f: Nat, +h: T.Le(Nat.add(1n+q, z), 1n+f)) -> T.Le(z, f):
  A.le_trans(z, Nat.add(q, z), f, A.le_add_l(q, z), h)

# ---- From the start ----

# The first h days, after which the print is in the table. They may cost work. zs: zeros, as a
# list of what was drawn is as long as it needs to be.
def Dawn(st: Nat -> X.Live, pend: Nat -> +List<Nat>, +size: Nat, +h: Nat, +b: Nat, +ss: +List<L.Sort>, +x: X.Live, +v: Days(h)) -> Type:
  Sigma<&2, &2, Nat, j => Sigma<&2, &2, Nat, work => Sigma<&2, &2, +List<Nat>, made => Sigma<&2, &2, +List<Nat>, gave => Sigma<&2, &2, +List<Nat>, zs =>
    M.Both(M.Yes(Nat.is_lt(j, size)), M.Both({after(list(h, v), x) == st(j) : X.Live},
      M.Both({L.total(list(h, v), x, ss) == L.Tally{work, made, gave, True{}} : L.Tally},
        M.Both(M.Both(M.Yes(L.none(zs)), {L.plus(made, zs) == L.plus(gave, pend(j)) : +List<Nat>}), M.Yes(low(made, b))))))>>>>>

# Fine, with a constant of its own and nothing on its way.
def Late(+a: Nat, +d: Nat, +n: Nat, +c: Nat, +w: Nat, +t: L.Tally) -> Type:
  T.Le(Nat.mul(a, w), Nat.add(Nat.mul(d, Nat.mul(n, L.work_of(t))), c)) &
    ((@+i:Nat -> T.Le(G.nth0(L.made_of(t), i), Nat.add(G.nth0(L.gave_of(t), i), c))) & M.Yes(L.clean_of(t)))

def lag(+a: Nat, +p: Nat, +h: Nat, +b: Nat) -> Nat:
  Nat.add(Nat.add(Nat.mul(a, p), Nat.mul(a, h)), Nat.add(b, b))

def late_short(+a: Nat, +d: Nat, +n: Nat, +p: Nat, +h: Nat, +b: Nat, +w: Nat, t: L.Tally, f: Fine(a, d, n, h, b, Nil{}, w, t)) -> Late(a, d, n, lag(a, p, h, b), w, t):
  match t:
    case L.Tally{+w1, +m1, +g1, +c1}:
      (f1, f23) = f
      (f2, f3) = f23
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{4n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}],
          [Nat.mul(a, w), Nat.mul(d, Nat.mul(n, w1)), Nat.mul(a, p), Nat.mul(a, h), b], (f1, Unit{}), {==}),
        (+i => T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{4n}}}}],
          [G.nth0(m1, i), G.nth0(g1, i), Nat.mul(a, p), Nat.mul(a, h), b], (f2(i), Unit{}), {==}), f3))

def none_at(zs: +List<Nat>, i: Nat, h: M.Yes(L.none(zs))) -> {G.nth0(zs, i) == 0n : Nat}:
  match zs i:
    case Nil{} i:
      {==}
    case Con{+x, +r} 0n:
      A.eq_of_is_eq(x, 0n, M.left(Nat.is_eq(x, 0n), L.none(r), h))
    case Con{+x, +r} 1n+i:
      none_at(r, i, M.right(Nat.is_eq(x, 0n), L.none(r), h))

def late_long(+a: Nat, +d: Nat, +n: Nat, +p: Nat, +h: Nat, +b: Nat, +j: +List<Nat>, +w: Nat, +work: Nat, +made: +List<Nat>, +gave: +List<Nat>, u: L.Tally,
  +zs: +List<Nat>, +nz: M.Yes(L.none(zs)), +even: {L.plus(made, zs) == L.plus(gave, j) : +List<Nat>}, f: Fine(a, d, n, p, b, j, w, u)) -> Late(a, d, n, lag(a, p, h, b), Nat.add(h, w), L.add(L.Tally{work, made, gave, True{}}, u)):
  match u:
    case L.Tally{+w2, +m2, +g2, +c2}:
      (+f1, f23) = f
      (f2, f3) = f23
      (%Equal.sym(Nat, Nat.mul(a, Nat.add(h, w)), Nat.add(Nat.mul(a, h), Nat.mul(a, w)), A.mul_add(a, h, w)) :
          T.Le(_, Nat.add(Nat.mul(d, Nat.mul(n, Nat.add(work, w2))), lag(a, p, h, b)))
        %Equal.sym(Nat, Nat.mul(n, Nat.add(work, w2)), Nat.add(Nat.mul(n, work), Nat.mul(n, w2)), A.mul_add(n, work, w2)) :
          T.Le(Nat.add(Nat.mul(a, h), Nat.mul(a, w)), Nat.add(Nat.mul(d, _), lag(a, p, h, b)))
        %Equal.sym(Nat, Nat.mul(d, Nat.add(Nat.mul(n, work), Nat.mul(n, w2))), Nat.add(Nat.mul(d, Nat.mul(n, work)), Nat.mul(d, Nat.mul(n, w2))), A.mul_add(d, Nat.mul(n, work), Nat.mul(n, w2))) :
          T.Le(Nat.add(Nat.mul(a, h), Nat.mul(a, w)), Nat.add(_, lag(a, p, h, b)))
        T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{0n}}, T.Plus{T.V{5n}, T.V{5n}}}}}, [T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}],
          [Nat.mul(a, h), Nat.mul(a, w), Nat.mul(d, Nat.mul(n, work)), Nat.mul(d, Nat.mul(n, w2)), Nat.mul(a, p), b], (f1, Unit{}), {==}),
        (+i =>
            +e = {(%nth_plus(gave, j, i) : {G.nth0(made, i) == _ : Nat}
              %even : {G.nth0(made, i) == G.nth0(_, i) : Nat}
              %Equal.sym(Nat, G.nth0(L.plus(made, zs), i), Nat.add(G.nth0(made, i), G.nth0(zs, i)), nth_plus(made, zs, i)) : {G.nth0(made, i) == _ : Nat}
              %Equal.sym(Nat, G.nth0(zs, i), 0n, none_at(zs, i, nz)) : {G.nth0(made, i) == Nat.add(G.nth0(made, i), _) : Nat}
              Equal.sym(Nat, Nat.add(G.nth0(made, i), 0n), G.nth0(made, i), A.add_zero(G.nth0(made, i)))) : {G.nth0(made, i) == Nat.add(G.nth0(gave, i), G.nth0(j, i)) : Nat}}
            %Equal.sym(Nat, G.nth0(L.plus(made, m2), i), Nat.add(G.nth0(made, i), G.nth0(m2, i)), nth_plus(made, m2, i)) :
              T.Le(_, Nat.add(G.nth0(L.plus(gave, g2), i), lag(a, p, h, b)))
            %Equal.sym(Nat, G.nth0(L.plus(gave, g2), i), Nat.add(G.nth0(gave, i), G.nth0(g2, i)), nth_plus(gave, g2, i)) :
              T.Le(Nat.add(G.nth0(made, i), G.nth0(m2, i)), Nat.add(_, lag(a, p, h, b)))
            T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{7n}}}},
              [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.Plus{T.V{3n}, T.V{7n}}}],
              [G.nth0(made, i), G.nth0(m2, i), G.nth0(gave, i), G.nth0(g2, i), G.nth0(j, i), Nat.mul(a, p), Nat.mul(a, h), Nat.add(b, b)],
              (A.le_of_eq(G.nth0(made, i), Nat.add(G.nth0(gave, i), G.nth0(j, i)), e), (f2(i), Unit{})), {==}),
          f3))

def behind(+r: R.Rate, +n: Nat, +c: Nat, +w: +List<L.Day>, +t: L.Tally, l: Late(R.num(r), R.den(r), n, c, L.days(w), t)) -> L.Behind(r, n, c, w, t):
  (l1, l23) = l
  (l2, l3) = l23
  (A.covers_of_le(Nat.mul(R.num(r), L.days(w)), Nat.add(Nat.mul(R.den(r), Nat.mul(n, L.work_of(t))), c), l1),
    (+i => A.covers_of_le(G.nth0(L.made_of(t), i), Nat.add(G.nth0(L.gave_of(t), i), c), l2(i)), l3))

# ---- The smallest use ----

# A print of nothing: it does no work, and gives all of the nothing it draws. The files with
# templates need one use of them, or --verdict calls them out of scope.
def bare() -> X.Live:
  X.Live{[], G.Plant{[], [], 0n}, G.State{[], [], [], 0n, True{}, False{}}, []}

def bare_at(k: Nat) -> X.Live:
  bare()

def nothing(k: Nat) -> +List<Nat>:
  Nil{}

def no_sorts() -> +List<L.Sort>:
  Nil{}
