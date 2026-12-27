import Base
import ./Objective.bend as Laws
import ./model/Arith.bend as A

# P(a, n, c) holds when n copies of a print with a tiles per copy cost c
# items in all. Within one cell (a, n), a search can stop at a witness or
# advance one cost with a refutation. Fuel limits only the producer's work,
# never the rivals in the conclusion.
def costs(P: Nat -> Type, fuel: Nat) -> Type:
  match fuel:
    case 0n:
      P(0n)
    case 1n+f:
      P(0n) | ((P(0n) -> Empty) & costs(c => P(1n+c), f))

def least_cost(P: Nat -> Type) -> Type:
  &c:Nat -> P(c) & (@d:Nat -> P(d) -> {Nat.is_le(c, d) == True{} : Bool})

def zero_le(d: Nat) -> {Nat.is_le(0n, d) == True{} : Bool}:
  match d:
    case 0n:
      {==}
    case 1n+p:
      {==}

def skip_cost(-P: Nat -> Type, -c: Nat, no: P(0n) -> Empty,
  best: @d:Nat -> P(1n+d) -> {Nat.is_le(c, d) == True{} : Bool},
  d: Nat, rival: P(d)) -> {Nat.is_le(1n+c, d) == True{} : Bool}:
  match d:
    case 0n:
      Empty.absurd({Nat.is_le(1n+c, 0n) == True{} : Bool}, no(rival))
    case 1n+p:
      best(p, rival)

def next_cost(-P: Nat -> Type, no: P(0n) -> Empty, rest: least_cost(c => P(1n+c))) ->
    least_cost(P):
  (c, witness, best) = rest
  (1n+c, witness, d => rival => skip_cost(P, c, no, best, d, rival))

def minimize_cost(-P: Nat -> Type, fuel: Nat, evidence: costs(P, fuel)) -> least_cost(P):
  match fuel:
    case 0n:
      (0n, evidence, d => rival => zero_le(d))
    case 1n+f:
      match evidence:
        case Inl{witness}:
          (0n, witness, d => rival => zero_le(d))
        case Inr{step}:
          (no, rest) = step
          next_cost(P, no, minimize_cost(c => P(1n+c), f, rest))

# A cost trace of any length that ends in a witness.
def row(P: Nat -> Type) -> Type:
  &fuel:Nat -> costs(P, fuel)

# The answer: a deployment no worse than every rival. Rivals have at least one
# copy and at least one tile, as every legal deployment does.
def minimum(P: Nat -> Nat -> Nat -> Type) -> Type:
  &a:Nat -> &n:Nat -> &c:Nat -> P(a, n, c) &
    (@b:Nat -> @m:Nat -> @d:Nat -> {Nat.is_lt(0n, b) == True{} : Bool} ->
      {Nat.is_lt(0n, m) == True{} : Bool} -> P(b, m, d) -> Laws.no_worse(a, n, c, b, m, d))

# Evidence about one cell (b, m): its least cost, or that it is empty at
# EVERY cost, not just costs below some incumbent.
def cell(P: Nat -> Nat -> Nat -> Type, b: Nat, m: Nat) -> Type:
  least_cost(c => P(b, m, c)) | (@d:Nat -> P(b, m, d) -> Empty)

# Evidence for the cells (b, 0..k), then for the box (0..kb, 0..km).
def cells(k: Nat, P: Nat -> Nat -> Nat -> Type, b: Nat) -> Type:
  match k:
    case 0n:
      cell(P, b, 0n)
    case 1n+j:
      cell(P, b, 1n+j) & cells(j, P, b)

def grid(kb: Nat, km: Nat, P: Nat -> Nat -> Nat -> Type) -> Type:
  match kb:
    case 0n:
      cells(km, P, 0n)
    case 1n+i:
      cells(km, P, 1n+i) & grid(i, km, P)

# The same regions as predicates on cells.
def at(b: Nat, m: Nat, b2: Nat, m2: Nat) -> Type:
  {b == b2 : Nat} & {m == m2 : Nat}

def column(k: Nat, b: Nat, b2: Nat, m2: Nat) -> Type:
  {b == b2 : Nat} & {Nat.is_le(m2, k) == True{} : Bool}

def box(kb: Nat, km: Nat, b2: Nat, m2: Nat) -> Type:
  {Nat.is_le(b2, kb) == True{} : Bool} & {Nat.is_le(m2, km) == True{} : Bool}

# What a region holds: a deployment no worse than everything in it, or nothing.
def found(P: Nat -> Nat -> Nat -> Type, R: Nat -> Nat -> Type) -> Type:
  &a:Nat -> &n:Nat -> &c:Nat -> P(a, n, c) &
    (@b:Nat -> @m:Nat -> @d:Nat -> R(b, m) -> P(b, m, d) -> Laws.no_worse(a, n, c, b, m, d))

def vacant(P: Nat -> Nat -> Nat -> Type, R: Nat -> Nat -> Type) -> Type:
  @b:Nat -> @m:Nat -> @d:Nat -> R(b, m) -> P(b, m, d) -> Empty

def summary(P: Nat -> Nat -> Nat -> Type, R: Nat -> Nat -> Type) -> Type:
  found(P, R) | vacant(P, R)

def same_cell(-P: Nat -> Nat -> Nat -> Type, -b: Nat, -m: Nat, -c: Nat,
  low: @d:Nat -> P(b, m, d) -> {Nat.is_le(c, d) == True{} : Bool},
  -b2: Nat, -m2: Nat, d: Nat, here: at(b, m, b2, m2)) ->
    P(b2, m2, d) -> Laws.no_worse(b, m, c, b2, m2, d):
  (eb, em) = here
  %eb : P(_, m2, d) -> Laws.no_worse(b, m, c, _, m2, d)
  %em : P(b, _, d) -> Laws.no_worse(b, m, c, b, _, d)
  p => Inr{({==}, Inr{({==}, low(d, p))})}

def empty_cell(-P: Nat -> Nat -> Nat -> Type, -b: Nat, -m: Nat,
  none: @d:Nat -> P(b, m, d) -> Empty,
  -b2: Nat, -m2: Nat, d: Nat, here: at(b, m, b2, m2)) -> P(b2, m2, d) -> Empty:
  (eb, em) = here
  %eb : P(_, m2, d) -> Empty
  %em : P(b, _, d) -> Empty
  p => none(d, p)

def single(-P: Nat -> Nat -> Nat -> Type, +b: Nat, +m: Nat, evidence: cell(P, b, m)) ->
    summary(P, b2 => m2 => at(b, m, b2, m2)):
  match evidence:
    case Inl{least}:
      (+c, witness, low) = least
      Inl{(b, m, c, witness, b2 => m2 => d => here => same_cell(P, b, m, c, low, b2, m2, d, here))}
    case Inr{none}:
      Inr{b2 => m2 => d => here => empty_cell(P, b, m, none, b2, m2, d, here)}

def neither(-P: Nat -> Nat -> Nat -> Type, -R1: Nat -> Nat -> Type, -R2: Nat -> Nat -> Type,
  v1: vacant(P, R1), v2: vacant(P, R2), b: Nat, m: Nat, d: Nat,
  spot: R1(b, m) | R2(b, m), p: P(b, m, d)) -> Empty:
  match spot:
    case Inl{r1}:
      v1(b, m, d, r1, p)
    case Inr{r2}:
      v2(b, m, d, r2, p)

def first(-P: Nat -> Nat -> Nat -> Type, -R1: Nat -> Nat -> Type, -R2: Nat -> Nat -> Type,
  -a: Nat, -n: Nat, -c: Nat,
  cover: @b:Nat -> @m:Nat -> @d:Nat -> R1(b, m) -> P(b, m, d) -> Laws.no_worse(a, n, c, b, m, d),
  v2: vacant(P, R2), b: Nat, m: Nat, d: Nat,
  spot: R1(b, m) | R2(b, m), p: P(b, m, d)) -> Laws.no_worse(a, n, c, b, m, d):
  match spot:
    case Inl{r1}:
      cover(b, m, d, r1, p)
    case Inr{r2}:
      Empty.absurd(Laws.no_worse(a, n, c, b, m, d), v2(b, m, d, r2, p))

def second(-P: Nat -> Nat -> Nat -> Type, -R1: Nat -> Nat -> Type, -R2: Nat -> Nat -> Type,
  -a: Nat, -n: Nat, -c: Nat, v1: vacant(P, R1),
  cover: @b:Nat -> @m:Nat -> @d:Nat -> R2(b, m) -> P(b, m, d) -> Laws.no_worse(a, n, c, b, m, d),
  b: Nat, m: Nat, d: Nat,
  spot: R1(b, m) | R2(b, m), p: P(b, m, d)) -> Laws.no_worse(a, n, c, b, m, d):
  match spot:
    case Inl{r1}:
      Empty.absurd(Laws.no_worse(a, n, c, b, m, d), v1(b, m, d, r1, p))
    case Inr{r2}:
      cover(b, m, d, r2, p)

# The winner (a1, n1, c1) covers R1 itself and R2 through (a2, n2, c2).
def keep(-P: Nat -> Nat -> Nat -> Type, -R1: Nat -> Nat -> Type, -R2: Nat -> Nat -> Type,
  +a1: Nat, +n1: Nat, +c1: Nat, +a2: Nat, +n2: Nat, +c2: Nat,
  win: Laws.no_worse(a1, n1, c1, a2, n2, c2),
  cover1: @b:Nat -> @m:Nat -> @d:Nat -> R1(b, m) -> P(b, m, d) -> Laws.no_worse(a1, n1, c1, b, m, d),
  cover2: @b:Nat -> @m:Nat -> @d:Nat -> R2(b, m) -> P(b, m, d) -> Laws.no_worse(a2, n2, c2, b, m, d),
  +b: Nat, +m: Nat, +d: Nat,
  spot: R1(b, m) | R2(b, m), p: P(b, m, d)) -> Laws.no_worse(a1, n1, c1, b, m, d):
  match spot:
    case Inl{r1}:
      cover1(b, m, d, r1, p)
    case Inr{r2}:
      Laws.trans(a1, n1, c1, a2, n2, c2, b, m, d, win, cover2(b, m, d, r2, p))

def swap_where(-A: Type, -B: Type, x: A | B) -> B | A:
  match x:
    case Inl{a}:
      Inr{a}
    case Inr{b}:
      Inl{b}

def pick(-P: Nat -> Nat -> Nat -> Type, -R1: Nat -> Nat -> Type, -R2: Nat -> Nat -> Type,
  +a1: Nat, +n1: Nat, +c1: Nat, w1: P(a1, n1, c1),
  cover1: @b:Nat -> @m:Nat -> @d:Nat -> R1(b, m) -> P(b, m, d) -> Laws.no_worse(a1, n1, c1, b, m, d),
  +a2: Nat, +n2: Nat, +c2: Nat, w2: P(a2, n2, c2),
  cover2: @b:Nat -> @m:Nat -> @d:Nat -> R2(b, m) -> P(b, m, d) -> Laws.no_worse(a2, n2, c2, b, m, d),
  order: Laws.no_worse(a1, n1, c1, a2, n2, c2) | Laws.no_worse(a2, n2, c2, a1, n1, c1)) ->
    summary(P, b => m => R1(b, m) | R2(b, m)):
  match order:
    case Inl{win}:
      Inl{(a1, n1, c1, w1, +b => +m => +d => spot => p =>
        keep(P, R1, R2, a1, n1, c1, a2, n2, c2, win, cover1, cover2, b, m, d, spot, p))}
    case Inr{win}:
      Inl{(a2, n2, c2, w2, +b => +m => +d => spot => p =>
        keep(P, R2, R1, a2, n2, c2, a1, n1, c1, win, cover2, cover1, b, m, d,
          swap_where(R1(b, m), R2(b, m), spot), p))}

# Combine two regions. Where both hold a deployment, keep the better one.
def merge(-P: Nat -> Nat -> Nat -> Type, -R1: Nat -> Nat -> Type, -R2: Nat -> Nat -> Type,
  s1: summary(P, R1), s2: summary(P, R2)) -> summary(P, b => m => R1(b, m) | R2(b, m)):
  match s1 s2:
    case Inl{(+a1, +n1, +c1, w1, cover1)} Inl{(+a2, +n2, +c2, w2, cover2)}:
      pick(P, R1, R2, a1, n1, c1, w1, cover1, a2, n2, c2, w2, cover2,
        Laws.total(a1, n1, c1, a2, n2, c2))
    case Inl{(a1, n1, c1, w1, cover1)} Inr{v2}:
      Inl{(a1, n1, c1, w1, b => m => d => spot => p => first(P, R1, R2, a1, n1, c1, cover1, v2, b, m, d, spot, p))}
    case Inr{v1} Inl{(a2, n2, c2, w2, cover2)}:
      Inl{(a2, n2, c2, w2, b => m => d => spot => p => second(P, R1, R2, a2, n2, c2, v1, cover2, b, m, d, spot, p))}
    case Inr{v1} Inr{v2}:
      Inr{b => m => d => spot => p => neither(P, R1, R2, v1, v2, b, m, d, spot, p)}

# A summary of a region is one of every smaller region.
def widen(-P: Nat -> Nat -> Nat -> Type, -R1: Nat -> Nat -> Type, -R2: Nat -> Nat -> Type,
  inside: @b:Nat -> @m:Nat -> R2(b, m) -> R1(b, m), s: summary(P, R1)) -> summary(P, R2):
  match s:
    case Inl{(a, n, c, w, cover)}:
      Inl{(a, n, c, w, +b => +m => d => r => p => cover(b, m, d, inside(b, m, r), p))}
    case Inr{v}:
      Inr{+b => +m => d => r => p => v(b, m, d, inside(b, m, r), p)}

def split_or(+x: Nat, +j: Nat, le: {Nat.is_le(x, 1n+j) == True{} : Bool},
  o: {Nat.is_le(x, j) == True{} : Bool} | {Nat.is_lt(j, x) == True{} : Bool}) ->
    {1n+j == x : Nat} | {Nat.is_le(x, j) == True{} : Bool}:
  match o:
    case Inl{below}:
      Inr{below}
    case Inr{above}:
      Inl{A.le_antisym(1n+j, x, A.succ_le_of_lt(j, x, above), le)}

def split(+x: Nat, +j: Nat, le: {Nat.is_le(x, 1n+j) == True{} : Bool}) ->
    {1n+j == x : Nat} | {Nat.is_le(x, j) == True{} : Bool}:
  split_or(x, j, le, A.le_or_gt(x, j))

def bottom(+x: Nat, le: {Nat.is_le(x, 0n) == True{} : Bool}) -> {0n == x : Nat}:
  Equal.sym(Nat, x, 0n, A.le_zero(x, le))

def first_row(-b: Nat, -b2: Nat, +m2: Nat, here: column(0n, b, b2, m2)) -> at(b, 0n, b2, m2):
  (eb, hm) = here
  (eb, bottom(m2, hm))

def next_row_or(-b: Nat, -j: Nat, -b2: Nat, -m2: Nat, eb: {b == b2 : Nat},
  s: {1n+j == m2 : Nat} | {Nat.is_le(m2, j) == True{} : Bool}) ->
    at(b, 1n+j, b2, m2) | column(j, b, b2, m2):
  match s:
    case Inl{e}:
      Inl{(eb, e)}
    case Inr{le}:
      Inr{(eb, le)}

def next_row(-b: Nat, +j: Nat, -b2: Nat, +m2: Nat, here: column(1n+j, b, b2, m2)) ->
    at(b, 1n+j, b2, m2) | column(j, b, b2, m2):
  (eb, hm) = here
  next_row_or(b, j, b2, m2, eb, split(m2, j, hm))

def first_column(-km: Nat, +b2: Nat, -m2: Nat, here: box(0n, km, b2, m2)) -> column(km, 0n, b2, m2):
  (hb, hm) = here
  (bottom(b2, hb), hm)

def next_column_or(-i: Nat, -km: Nat, -b2: Nat, -m2: Nat, hm: {Nat.is_le(m2, km) == True{} : Bool},
  s: {1n+i == b2 : Nat} | {Nat.is_le(b2, i) == True{} : Bool}) ->
    column(km, 1n+i, b2, m2) | box(i, km, b2, m2):
  match s:
    case Inl{e}:
      Inl{(e, hm)}
    case Inr{le}:
      Inr{(le, hm)}

def next_column(+i: Nat, -km: Nat, +b2: Nat, -m2: Nat, here: box(1n+i, km, b2, m2)) ->
    column(km, 1n+i, b2, m2) | box(i, km, b2, m2):
  (hb, hm) = here
  next_column_or(i, km, b2, m2, hm, split(b2, i, hb))

def sweep_cells(k: Nat, -P: Nat -> Nat -> Nat -> Type, +b: Nat, evidence: cells(k, P, b)) ->
    summary(P, b2 => m2 => column(k, b, b2, m2)):
  match k:
    case 0n:
      widen(P, b2 => m2 => at(b, 0n, b2, m2), b2 => m2 => column(0n, b, b2, m2),
        b2 => +m2 => here => first_row(b, b2, m2, here), single(P, b, 0n, evidence))
    case 1n++j:
      (head, tail) = evidence
      widen(P, b2 => m2 => at(b, 1n+j, b2, m2) | column(j, b, b2, m2),
        b2 => m2 => column(1n+j, b, b2, m2),
        b2 => +m2 => here => next_row(b, j, b2, m2, here),
        merge(P, b2 => m2 => at(b, 1n+j, b2, m2), b2 => m2 => column(j, b, b2, m2),
          single(P, b, 1n+j, head), sweep_cells(j, P, b, tail)))

def sweep(kb: Nat, +km: Nat, -P: Nat -> Nat -> Nat -> Type, evidence: grid(kb, km, P)) ->
    summary(P, b2 => m2 => box(kb, km, b2, m2)):
  match kb:
    case 0n:
      widen(P, b2 => m2 => column(km, 0n, b2, m2), b2 => m2 => box(0n, km, b2, m2),
        +b2 => m2 => here => first_column(km, b2, m2, here), sweep_cells(km, P, 0n, evidence))
    case 1n++i:
      (head, tail) = evidence
      widen(P, b2 => m2 => column(km, 1n+i, b2, m2) | box(i, km, b2, m2),
        b2 => m2 => box(1n+i, km, b2, m2),
        +b2 => m2 => here => next_column(i, km, b2, m2, here),
        merge(P, b2 => m2 => column(km, 1n+i, b2, m2), b2 => m2 => box(i, km, b2, m2),
          sweep_cells(km, P, 1n+i, head), sweep(i, km, P, tail)))

# Where a cell lies: inside the box (0..k, 0..k), or past it on one side.
def place_or(-k: Nat, -b: Nat, -m: Nat,
  ob: {Nat.is_le(b, k) == True{} : Bool} | {Nat.is_lt(k, b) == True{} : Bool},
  om: {Nat.is_le(m, k) == True{} : Bool} | {Nat.is_lt(k, m) == True{} : Bool}) ->
    box(k, k, b, m) | ({Nat.is_lt(k, b) == True{} : Bool} | {Nat.is_lt(k, m) == True{} : Bool}):
  match ob om:
    case Inl{hb} Inl{hm}:
      Inl{(hb, hm)}
    case Inl{hb} Inr{gm}:
      Inr{Inr{gm}}
    case Inr{gb} _:
      Inr{Inl{gb}}

def place(+k: Nat, +b: Nat, +m: Nat) ->
    box(k, k, b, m) | ({Nat.is_lt(k, b) == True{} : Bool} | {Nat.is_lt(k, m) == True{} : Bool}):
  place_or(k, b, m, A.le_or_gt(b, k), A.le_or_gt(m, k))

# The box holds nothing: past it, the seed beats every rival.
def seed_only(-P: Nat -> Nat -> Nat -> Type, +a: Nat, +n: Nat, +c: Nat,
  none: vacant(P, b2 => m2 => box(Laws.span(a, n), Laws.span(a, n), b2, m2)),
  +b: Nat, +m: Nat, +d: Nat, pb: {Nat.is_lt(0n, b) == True{} : Bool},
  pm: {Nat.is_lt(0n, m) == True{} : Bool}, rival: P(b, m, d),
  spot: box(Laws.span(a, n), Laws.span(a, n), b, m) |
    ({Nat.is_lt(Laws.span(a, n), b) == True{} : Bool} | {Nat.is_lt(Laws.span(a, n), m) == True{} : Bool})) ->
    Laws.no_worse(a, n, c, b, m, d):
  match spot:
    case Inl{inside}:
      Empty.absurd(Laws.no_worse(a, n, c, b, m, d), none(b, m, d, inside, rival))
    case Inr{out}:
      Laws.escape(a, n, c, b, m, d, Laws.span(a, n), pb, pm, A.le_refl(Laws.span(a, n)), out)

# The box's best (a, n, c) is no worse than the seed (s, t, u).
def best_first(-P: Nat -> Nat -> Nat -> Type, +a: Nat, +n: Nat, +c: Nat, +s: Nat, +t: Nat, +u: Nat,
  win: Laws.no_worse(a, n, c, s, t, u),
  cover: @b:Nat -> @m:Nat -> @d:Nat -> box(Laws.span(s, t), Laws.span(s, t), b, m) -> P(b, m, d) ->
    Laws.no_worse(a, n, c, b, m, d),
  +b: Nat, +m: Nat, +d: Nat, pb: {Nat.is_lt(0n, b) == True{} : Bool},
  pm: {Nat.is_lt(0n, m) == True{} : Bool}, rival: P(b, m, d),
  spot: box(Laws.span(s, t), Laws.span(s, t), b, m) |
    ({Nat.is_lt(Laws.span(s, t), b) == True{} : Bool} | {Nat.is_lt(Laws.span(s, t), m) == True{} : Bool})) ->
    Laws.no_worse(a, n, c, b, m, d):
  match spot:
    case Inl{inside}:
      cover(b, m, d, inside, rival)
    case Inr{out}:
      Laws.trans(a, n, c, s, t, u, b, m, d, win,
        Laws.escape(s, t, u, b, m, d, Laws.span(s, t), pb, pm, A.le_refl(Laws.span(s, t)), out))

# The seed (a, n, c) is no worse than the box's best (s, t, u).
def seed_first(-P: Nat -> Nat -> Nat -> Type, +a: Nat, +n: Nat, +c: Nat, +s: Nat, +t: Nat, +u: Nat,
  win: Laws.no_worse(a, n, c, s, t, u),
  cover: @b:Nat -> @m:Nat -> @d:Nat -> box(Laws.span(a, n), Laws.span(a, n), b, m) -> P(b, m, d) ->
    Laws.no_worse(s, t, u, b, m, d),
  +b: Nat, +m: Nat, +d: Nat, pb: {Nat.is_lt(0n, b) == True{} : Bool},
  pm: {Nat.is_lt(0n, m) == True{} : Bool}, rival: P(b, m, d),
  spot: box(Laws.span(a, n), Laws.span(a, n), b, m) |
    ({Nat.is_lt(Laws.span(a, n), b) == True{} : Bool} | {Nat.is_lt(Laws.span(a, n), m) == True{} : Bool})) ->
    Laws.no_worse(a, n, c, b, m, d):
  match spot:
    case Inl{inside}:
      Laws.trans(a, n, c, s, t, u, b, m, d, win, cover(b, m, d, inside, rival))
    case Inr{out}:
      Laws.escape(a, n, c, b, m, d, Laws.span(a, n), pb, pm, A.le_refl(Laws.span(a, n)), out)

def settle(-P: Nat -> Nat -> Nat -> Type, +a: Nat, +n: Nat, +c: Nat, seed: P(a, n, c),
  +s: Nat, +t: Nat, +u: Nat, best: P(s, t, u),
  cover: @b:Nat -> @m:Nat -> @d:Nat -> box(Laws.span(a, n), Laws.span(a, n), b, m) -> P(b, m, d) ->
    Laws.no_worse(s, t, u, b, m, d),
  order: Laws.no_worse(s, t, u, a, n, c) | Laws.no_worse(a, n, c, s, t, u)) -> minimum(P):
  match order:
    case Inl{win}:
      (s, t, u, best, +b => +m => +d => pb => pm => rival =>
        best_first(P, s, t, u, a, n, c, win, cover, b, m, d, pb, pm, rival, place(Laws.span(a, n), b, m)))
    case Inr{win}:
      (a, n, c, seed, +b => +m => +d => pb => pm => rival =>
        seed_first(P, a, n, c, s, t, u, win, cover, b, m, d, pb, pm, rival, place(Laws.span(a, n), b, m)))

def conclude(-P: Nat -> Nat -> Nat -> Type, +a: Nat, +n: Nat, +c: Nat, seed: P(a, n, c),
  result: summary(P, b2 => m2 => box(Laws.span(a, n), Laws.span(a, n), b2, m2))) -> minimum(P):
  match result:
    case Inl{(+s, +t, +u, best, cover)}:
      settle(P, a, n, c, seed, s, t, u, best, cover, Laws.total(s, t, u, a, n, c))
    case Inr{none}:
      (a, n, c, seed, +b => +m => +d => pb => pm => rival =>
        seed_only(P, a, n, c, none, b, m, d, pb, pm, rival, place(Laws.span(a, n), b, m)))

# A deployment (a, n, c) and every cell of the box its score allows decide
# the minimum. The box is finite: span(a, n) bounds both sides.
law minimize:
  for -P: Nat -> Nat -> Nat -> Type
  for +a: Nat
  for +n: Nat
  for +c: Nat
  for seed: P(a, n, c)
  for evidence: grid(Laws.span(a, n), Laws.span(a, n), P)
  minimum(P)

def minimize(P, a, n, c, seed, evidence):
  conclude(P, a, n, c, seed, sweep(Laws.span(a, n), Laws.span(a, n), P, evidence))

# Without a seed: the box (0..k, 0..k) decides the minimum only when its
# best deployment's span fits inside it. Otherwise give no answer.
def fits(-P: Nat -> Nat -> Nat -> Type, +k: Nat, +a: Nat, +n: Nat, +c: Nat,
  cover: @b:Nat -> @m:Nat -> @d:Nat -> box(k, k, b, m) -> P(b, m, d) -> Laws.no_worse(a, n, c, b, m, d),
  hk: {Nat.is_le(Laws.span(a, n), k) == True{} : Bool},
  +b: Nat, +m: Nat, +d: Nat, pb: {Nat.is_lt(0n, b) == True{} : Bool},
  pm: {Nat.is_lt(0n, m) == True{} : Bool}, rival: P(b, m, d),
  spot: box(k, k, b, m) | ({Nat.is_lt(k, b) == True{} : Bool} | {Nat.is_lt(k, m) == True{} : Bool})) ->
    Laws.no_worse(a, n, c, b, m, d):
  match spot:
    case Inl{inside}:
      cover(b, m, d, inside, rival)
    case Inr{out}:
      Laws.escape(a, n, c, b, m, d, k, pb, pm, hk, out)

def checked_or(-P: Nat -> Nat -> Nat -> Type, +k: Nat, +a: Nat, +n: Nat, +c: Nat, best: P(a, n, c),
  cover: @b:Nat -> @m:Nat -> @d:Nat -> box(k, k, b, m) -> P(b, m, d) -> Laws.no_worse(a, n, c, b, m, d),
  o: {Nat.is_le(Laws.span(a, n), k) == True{} : Bool} | {Nat.is_lt(k, Laws.span(a, n)) == True{} : Bool}) ->
    Maybe<minimum(P)>:
  match o:
    case Inl{+hk}:
      Some{(a, n, c, best, +b => +m => +d => pb => pm => rival =>
        fits(P, k, a, n, c, cover, hk, b, m, d, pb, pm, rival, place(k, b, m)))}
    case Inr{too_big}:
      None{}

def checked(-P: Nat -> Nat -> Nat -> Type, +k: Nat,
  result: summary(P, b2 => m2 => box(k, k, b2, m2))) -> Maybe<minimum(P)>:
  match result:
    case Inl{(+a, +n, +c, best, cover)}:
      checked_or(P, k, a, n, c, best, cover, A.le_or_gt(Laws.span(a, n), k))
    case Inr{none}:
      None{}
