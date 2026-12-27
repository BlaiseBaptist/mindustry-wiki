import Base
import ./Arith.bend as A
import ../Generate.bend as G

# n identical copies of a w by h rectangle costing c0 each score exactly
# (a, c). The equations match feasible in Optimize.bend term for term.
def Score(Q: Nat -> Nat -> Nat -> Nat -> Type, -a: Nat, -c: Nat) -> Type:
  &n:Nat -> &w:Nat -> &h:Nat -> &c0:Nat ->
    {Nat.is_lt(0n, n) == True{} : Bool} &
    {Nat.is_lt(0n, Nat.mul(w, h)) == True{} : Bool} &
    {a == Nat.mul(n, Nat.mul(w, h)) : Nat} &
    {c == Nat.mul(n, c0) : Nat} & Q(n, w, h, c0)

# Exact division

def cancel(+k: Nat, +x: Nat, +y: Nat,
  +e: {Nat.mul(1n+k, x) == Nat.mul(1n+k, y) : Nat},
  t: {Nat.is_lt(x, y) == True{} : Bool} |
    ({x == y : Nat} | {Nat.is_lt(y, x) == True{} : Bool})) -> {x == y : Nat}:
  match t:
    case Inl{lt}:
      Empty.absurd({x == y : Nat},
        A.lt_not_le(Nat.mul(1n+k, x), Nat.mul(1n+k, y), A.mul_lt_mul_l(k, x, y, lt),
          A.le_of_eq(Nat.mul(1n+k, y), Nat.mul(1n+k, x),
            Equal.sym(Nat, Nat.mul(1n+k, x), Nat.mul(1n+k, y), e))))
    case Inr{Inl{eq}}:
      eq
    case Inr{Inr{gt}}:
      Empty.absurd({x == y : Nat},
        A.lt_not_le(Nat.mul(1n+k, y), Nat.mul(1n+k, x), A.mul_lt_mul_l(k, y, x, gt),
          A.le_of_eq(Nat.mul(1n+k, x), Nat.mul(1n+k, y), e)))

# Two exact quotients of the same number agree.
def same_quotient(-a: Nat, +k: Nat, +x: Nat, +y: Nat,
  ex: {a == Nat.mul(1n+k, x) : Nat}, ey: {a == Nat.mul(1n+k, y) : Nat}) -> {x == y : Nat}:
  cancel(k, x, y,
    Equal.trans(Nat, Nat.mul(1n+k, x), a, Nat.mul(1n+k, y),
      Equal.sym(Nat, a, Nat.mul(1n+k, x), ex), ey),
    A.trichotomy(x, y))

def Quotient(-a: Nat, -k: Nat) -> Type:
  &q:Nat -> {a == Nat.mul(1n+k, q) : Nat}

# A multiple (1+k)*m cannot sit strictly between (1+k)*q and (1+k)*(1+q).
def between(+k: Nat, +q: Nat, +s: Nat, +m: Nat,
  small: {Nat.is_lt(1n+s, 1n+k) == True{} : Bool},
  +e: {Nat.add(Nat.mul(1n+k, q), 1n+s) == Nat.mul(1n+k, m) : Nat},
  side: {Nat.is_le(m, q) == True{} : Bool} | {Nat.is_lt(q, m) == True{} : Bool}) -> Empty:
  match side:
    case Inl{le}:
      A.lt_not_le(Nat.mul(1n+k, q), Nat.mul(1n+k, m),
        (%e : {Nat.is_lt(Nat.mul(1n+k, q), _) == True{} : Bool}
         %A.add_zero(Nat.mul(1n+k, q)) :
           {Nat.is_lt(_, Nat.add(Nat.mul(1n+k, q), 1n+s)) == True{} : Bool}
         A.add_lt_add_l(Nat.mul(1n+k, q), 0n, 1n+s, {==})),
        A.mul_le_mul_l(1n+k, m, q, le))
    case Inr{gt}:
      A.lt_not_le(Nat.mul(1n+k, m), Nat.mul(1n+k, 1n+q),
        (%e : {Nat.is_lt(_, Nat.mul(1n+k, 1n+q)) == True{} : Bool}
         %Equal.trans(Nat, Nat.add(Nat.mul(1n+k, q), 1n+k), Nat.add(1n+k, Nat.mul(1n+k, q)),
             Nat.mul(1n+k, 1n+q), A.add_comm(Nat.mul(1n+k, q), 1n+k),
             Equal.sym(Nat, Nat.mul(1n+k, 1n+q), Nat.add(1n+k, Nat.mul(1n+k, q)),
               A.mul_succ(1n+k, q))) :
           {Nat.is_lt(Nat.add(Nat.mul(1n+k, q), 1n+s), _) == True{} : Bool}
         A.add_lt_add_l(Nat.mul(1n+k, q), 1n+s, 1n+k, small)),
        A.mul_le_mul_l(1n+k, 1n+q, m, A.succ_le_of_lt(q, m, gt)))

def no_quotient(-a: Nat, +k: Nat, +q: Nat, +s: Nat,
  small: {Nat.is_lt(1n+s, 1n+k) == True{} : Bool},
  e: {a == Nat.add(Nat.mul(1n+k, q), 1n+s) : Nat}, x: Quotient(a, k)) -> Empty:
  (+m, em) = x
  between(k, q, s, m, small,
    Equal.trans(Nat, Nat.add(Nat.mul(1n+k, q), 1n+s), a, Nat.mul(1n+k, m),
      Equal.sym(Nat, a, Nat.add(Nat.mul(1n+k, q), 1n+s), e), em),
    A.le_or_gt(m, q))

def by_remainder(-a: Nat, +k: Nat, +q: Nat, r: Nat,
  e: {a == Nat.add(Nat.mul(1n+k, q), r) : Nat},
  small: {Nat.is_lt(r, 1n+k) == True{} : Bool}) -> G.decide(Quotient(a, k)):
  match r:
    case 0n:
      Inl{(q, Equal.trans(Nat, a, Nat.add(Nat.mul(1n+k, q), 0n), Nat.mul(1n+k, q), e,
        A.add_zero(Nat.mul(1n+k, q))))}
    case 1n++s:
      Inr{x => no_quotient(a, k, q, s, small, e, x)}

def divided(-a: Nat, +k: Nat, x: A.DivSpec(a, k)) -> G.decide(Quotient(a, k)):
  (+q, (r, (run, (e, small)))) = x
  by_remainder(a, k, q, r,
    (%A.mul_comm(q, 1n+k) : {a == Nat.add(_, r) : Nat}
     e), small)

def divide(+a: Nat, +k: Nat) -> G.decide(Quotient(a, k)):
  divided(a, k, A.divmod_spec(a, k))

# Bounded search. Smaller values are tried first, and a success skips the rest.

def Below(P: Nat -> Type, -k: Nat) -> Type:
  &x:Nat -> {Nat.is_le(x, k) == True{} : Bool} & P(x)

def none_below(-P: Nat -> Type, no: P(0n) -> Empty, b: Below(P, 0n)) -> Empty:
  (+x, (le, p)) = b
  no((%A.le_zero(x, le) : P(_)
      p))

def not_next(-P: Nat -> Type, +k: Nat, below: Below(P, k) -> Empty, next: P(1n+k) -> Empty,
  +x: Nat, +le: {Nat.is_le(x, 1n+k) == True{} : Bool}, p: P(x),
  side: {Nat.is_le(x, k) == True{} : Bool} | {Nat.is_lt(k, x) == True{} : Bool}) -> Empty:
  match side:
    case Inl{small}:
      below((x, (small, p)))
    case Inr{gt}:
      next((%A.le_antisym(x, 1n+k, le, A.succ_le_of_lt(k, x, gt)) : P(_)
            p))

def none_next(-P: Nat -> Type, +k: Nat, below: Below(P, k) -> Empty, next: P(1n+k) -> Empty,
  b: Below(P, 1n+k)) -> Empty:
  (+x, (+le, p)) = b
  not_next(P, k, below, next, x, le, p, A.le_or_gt(x, k))

def widen(-P: Nat -> Type, +k: Nat, b: Below(P, k)) -> Below(P, 1n+k):
  (+x, (le, p)) = b
  (x, (A.le_trans(x, k, 1n+k, le, A.le_succ(k)), p))

def try_next(-P: Nat -> Type, +k: Nat, below: Below(P, k) -> Empty,
  next: G.decide(P(1n+k))) -> G.decide(Below(P, 1n+k)):
  match next:
    case Inl{p}:
      Inl{(1n+k, (A.le_refl(1n+k), p))}
    case Inr{no}:
      Inr{b => none_next(P, k, below, no, b)}

def extend(-P: Nat -> Type, +k: Nat, below: G.decide(Below(P, k)),
  next: Unit -> G.decide(P(1n+k))) -> G.decide(Below(P, 1n+k)):
  match below:
    case Inl{b}:
      Inl{widen(P, k, b)}
    case Inr{no}:
      try_next(P, k, no, next(Unit{}))

# Widths at a fixed copy count, per-copy area q and per-copy cost c0.
# The height is the exact quotient, so it needs no loop of its own.

def Width(Q: Nat -> Nat -> Nat -> Nat -> Type, -n: Nat, -q: Nat, -c0: Nat, -w: Nat) -> Type:
  &h:Nat -> {Nat.is_lt(0n, Nat.mul(w, h)) == True{} : Bool} &
    {q == Nat.mul(w, h) : Nat} & Q(n, w, h, c0)

def no_width_zero(-Q: Nat -> Nat -> Nat -> Nat -> Type, -n: Nat, -q: Nat, -c0: Nat,
  x: Width(Q, n, q, c0, 0n)) -> Empty:
  (h, (pos, rest)) = x
  A.false_true(pos)

def not_divisor(-Q: Nat -> Nat -> Nat -> Nat -> Type, -n: Nat, -q: Nat, -c0: Nat, -k: Nat,
  no: Quotient(q, k) -> Empty, x: Width(Q, n, q, c0, 1n+k)) -> Empty:
  (h, (pos, (e, yes))) = x
  no((h, e))

def flat(-Q: Nat -> Nat -> Nat -> Nat -> Type, -n: Nat, -q: Nat, -c0: Nat, +k: Nat,
  e: {q == Nat.mul(1n+k, 0n) : Nat}, x: Width(Q, n, q, c0, 1n+k)) -> Empty:
  (+h, (pos, (eh, yes))) = x
  A.false_true(
    (%A.mul_zero(1n+k) : {Nat.is_lt(0n, _) == True{} : Bool}
     %same_quotient(q, k, h, 0n, eh, e) : {Nat.is_lt(0n, Nat.mul(1n+k, _)) == True{} : Bool}
     pos))

def refused(-Q: Nat -> Nat -> Nat -> Nat -> Type, -n: Nat, -q: Nat, -c0: Nat, +k: Nat, +h: Nat,
  e: {q == Nat.mul(1n+k, h) : Nat}, no: Q(n, 1n+k, h, c0) -> Empty,
  x: Width(Q, n, q, c0, 1n+k)) -> Empty:
  (+g, (pos, (eg, yes))) = x
  no((%same_quotient(q, k, g, h, eg, e) : Q(n, 1n+k, _, c0)
      yes))

def answered(-Q: Nat -> Nat -> Nat -> Nat -> Type, -n: Nat, -q: Nat, -c0: Nat, +k: Nat, +j: Nat,
  e: {q == Nat.mul(1n+k, 1n+j) : Nat}, answer: G.decide(Q(n, 1n+k, 1n+j, c0))) ->
    G.decide(Width(Q, n, q, c0, 1n+k)):
  match answer:
    case Inl{yes}:
      Inl{(1n+j, ({==}, (e, yes)))}
    case Inr{no}:
      Inr{x => refused(Q, n, q, c0, k, 1n+j, e, no, x)}

def with_height(~Q: Nat -> Nat -> Nat -> Nat -> Type,
  ~query: @n:Nat -> @w:Nat -> @h:Nat -> @c0:Nat -> G.decide(Q(n, w, h, c0)),
  h: Nat, +n: Nat, -q: Nat, +c0: Nat, +k: Nat, e: {q == Nat.mul(1n+k, h) : Nat}) ->
    G.decide(Width(Q, n, q, c0, 1n+k)):
  match h:
    case 0n:
      Inr{x => flat(Q, n, q, c0, k, e, x)}
    case 1n++j:
      answered(Q, n, q, c0, k, j, e, query(n, 1n+k, 1n+j, c0))

def at_width(~Q: Nat -> Nat -> Nat -> Nat -> Type,
  ~query: @n:Nat -> @w:Nat -> @h:Nat -> @c0:Nat -> G.decide(Q(n, w, h, c0)),
  +n: Nat, -q: Nat, +c0: Nat, +k: Nat, d: G.decide(Quotient(q, k))) ->
    G.decide(Width(Q, n, q, c0, 1n+k)):
  match d:
    case Inl{(h, e)}:
      with_height(~Q, ~query, h, n, q, c0, k, e)
    case Inr{no}:
      Inr{x => not_divisor(Q, n, q, c0, k, no, x)}

def widths(~Q: Nat -> Nat -> Nat -> Nat -> Type,
  ~query: @n:Nat -> @w:Nat -> @h:Nat -> @c0:Nat -> G.decide(Q(n, w, h, c0)),
  limit: Nat, +n: Nat, +q: Nat, +c0: Nat) -> G.decide(Below(w => Width(Q, n, q, c0, w), limit)):
  match limit:
    case 0n:
      Inr{b => none_below(w => Width(Q, n, q, c0, w), x => no_width_zero(Q, n, q, c0, x), b)}
    case 1n++k:
      extend(w => Width(Q, n, q, c0, w), k, widths(~Q, ~query, k, n, q, c0),
        u => at_width(~Q, ~query, n, q, c0, k, divide(q, k)))

# Copy counts. The per-copy cost is the exact quotient of c.

def Copies(Q: Nat -> Nat -> Nat -> Nat -> Type, -a: Nat, -c: Nat, -n: Nat) -> Type:
  &w:Nat -> &h:Nat -> &c0:Nat ->
    {Nat.is_lt(0n, n) == True{} : Bool} &
    {Nat.is_lt(0n, Nat.mul(w, h)) == True{} : Bool} &
    {a == Nat.mul(n, Nat.mul(w, h)) : Nat} &
    {c == Nat.mul(n, c0) : Nat} & Q(n, w, h, c0)

def no_copies(-Q: Nat -> Nat -> Nat -> Nat -> Type, -a: Nat, -c: Nat,
  x: Copies(Q, a, c, 0n)) -> Empty:
  (w, (h, (c0, (pos, rest)))) = x
  A.false_true(pos)

def area_indivisible(-Q: Nat -> Nat -> Nat -> Nat -> Type, -a: Nat, -c: Nat, -k: Nat,
  no: Quotient(a, k) -> Empty, x: Copies(Q, a, c, 1n+k)) -> Empty:
  (+w, (h, (c0, (pn, (pos, (ea, rest)))))) = x
  no((Nat.mul(w, h), ea))

def cost_indivisible(-Q: Nat -> Nat -> Nat -> Nat -> Type, -a: Nat, -c: Nat, -k: Nat,
  no: Quotient(c, k) -> Empty, x: Copies(Q, a, c, 1n+k)) -> Empty:
  (w, (h, (c0, (pn, (pos, (ea, (ec, yes))))))) = x
  no((c0, ec))

def found(-Q: Nat -> Nat -> Nat -> Nat -> Type, -a: Nat, -c: Nat, +k: Nat, -q: Nat, +c0: Nat,
  ea: {a == Nat.mul(1n+k, q) : Nat}, ec: {c == Nat.mul(1n+k, c0) : Nat},
  b: Below(w => Width(Q, 1n+k, q, c0, w), q)) -> Copies(Q, a, c, 1n+k):
  (w, (le, (h, (pos, (e, yes))))) = b
  (w, (h, (c0, ({==}, (pos, (
    (%e : {a == Nat.mul(1n+k, _) : Nat}
     ea), (ec, yes)))))))

def exhausted(-Q: Nat -> Nat -> Nat -> Nat -> Type, -a: Nat, -c: Nat, +k: Nat, +q: Nat, +c0: Nat,
  ea: {a == Nat.mul(1n+k, q) : Nat}, ec: {c == Nat.mul(1n+k, c0) : Nat},
  no: Below(w => Width(Q, 1n+k, q, c0, w), q) -> Empty, x: Copies(Q, a, c, 1n+k)) -> Empty:
  (+w, (+h, (+d, (pn, (+pos, (fa, (fc, yes))))))) = x
  +e = {same_quotient(a, k, q, Nat.mul(w, h), ea, fa) : {q == Nat.mul(w, h) : Nat}}
  no((w, (
    (%Equal.sym(Nat, q, Nat.mul(w, h), e) : {Nat.is_le(w, _) == True{} : Bool}
     A.factor_le_l(w, h, pos)),
    (h, (pos, (e,
      (%same_quotient(c, k, d, c0, fc, ec) : Q(1n+k, w, h, _)
       yes)))))))

def settled(-Q: Nat -> Nat -> Nat -> Nat -> Type, -a: Nat, -c: Nat, +k: Nat, +q: Nat, +c0: Nat,
  ea: {a == Nat.mul(1n+k, q) : Nat}, ec: {c == Nat.mul(1n+k, c0) : Nat},
  result: G.decide(Below(w => Width(Q, 1n+k, q, c0, w), q))) -> G.decide(Copies(Q, a, c, 1n+k)):
  match result:
    case Inl{b}:
      Inl{found(Q, a, c, k, q, c0, ea, ec, b)}
    case Inr{no}:
      Inr{x => exhausted(Q, a, c, k, q, c0, ea, ec, no, x)}

def with_cost(~Q: Nat -> Nat -> Nat -> Nat -> Type,
  ~query: @n:Nat -> @w:Nat -> @h:Nat -> @c0:Nat -> G.decide(Q(n, w, h, c0)),
  -a: Nat, -c: Nat, +k: Nat, +q: Nat, ea: {a == Nat.mul(1n+k, q) : Nat},
  d: G.decide(Quotient(c, k))) -> G.decide(Copies(Q, a, c, 1n+k)):
  match d:
    case Inl{(+c0, ec)}:
      settled(Q, a, c, k, q, c0, ea, ec, widths(~Q, ~query, q, 1n+k, q, c0))
    case Inr{no}:
      Inr{x => cost_indivisible(Q, a, c, k, no, x)}

# c is divided only once n is known to divide a.
def at_count(~Q: Nat -> Nat -> Nat -> Nat -> Type,
  ~query: @n:Nat -> @w:Nat -> @h:Nat -> @c0:Nat -> G.decide(Q(n, w, h, c0)),
  -a: Nat, +c: Nat, +k: Nat, d: G.decide(Quotient(a, k))) -> G.decide(Copies(Q, a, c, 1n+k)):
  match d:
    case Inl{(+q, ea)}:
      with_cost(~Q, ~query, a, c, k, q, ea, divide(c, k))
    case Inr{no}:
      Inr{x => area_indivisible(Q, a, c, k, no, x)}

def counts(~Q: Nat -> Nat -> Nat -> Nat -> Type,
  ~query: @n:Nat -> @w:Nat -> @h:Nat -> @c0:Nat -> G.decide(Q(n, w, h, c0)),
  limit: Nat, +a: Nat, +c: Nat) -> G.decide(Below(n => Copies(Q, a, c, n), limit)):
  match limit:
    case 0n:
      Inr{b => none_below(n => Copies(Q, a, c, n), x => no_copies(Q, a, c, x), b)}
    case 1n++k:
      extend(n => Copies(Q, a, c, n), k, counts(~Q, ~query, k, a, c),
        u => at_count(~Q, ~query, a, c, k, divide(a, k)))

# Every solution lies inside the loops.
law bounds:
  for +a: Nat
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for some: {Nat.is_lt(0n, n) == True{} : Bool}
  for +solid: {Nat.is_lt(0n, Nat.mul(w, h)) == True{} : Bool}
  for +area: {a == Nat.mul(n, Nat.mul(w, h)) : Nat}
  {Nat.is_le(n, a) == True{} : Bool} &
    {Nat.is_le(w, a) == True{} : Bool} & {Nat.is_le(h, a) == True{} : Bool}

def bounds(a, n, w, h, some, solid, area):
  +whole = {A.le_mul_l(n, Nat.mul(w, h), some) :
    {Nat.is_le(Nat.mul(w, h), Nat.mul(n, Nat.mul(w, h))) == True{} : Bool}}
  %Equal.sym(Nat, a, Nat.mul(n, Nat.mul(w, h)), area) :
    ({Nat.is_le(n, _) == True{} : Bool} &
      {Nat.is_le(w, _) == True{} : Bool} & {Nat.is_le(h, _) == True{} : Bool})
  (A.le_mul_r(n, Nat.mul(w, h), solid), (
    A.le_trans(w, Nat.mul(w, h), Nat.mul(n, Nat.mul(w, h)), A.factor_le_l(w, h, solid), whole),
    A.le_trans(h, Nat.mul(w, h), Nat.mul(n, Nat.mul(w, h)), A.factor_le_r(w, h, solid), whole)))

def unbound(-Q: Nat -> Nat -> Nat -> Nat -> Type, -a: Nat, -c: Nat,
  b: Below(n => Copies(Q, a, c, n), a)) -> Score(Q, a, c):
  (n, (le, x)) = b
  (n, x)

def bind(-Q: Nat -> Nat -> Nat -> Nat -> Type, +a: Nat, -c: Nat, s: Score(Q, a, c)) ->
    Below(n => Copies(Q, a, c, n), a):
  (+n, (+w, (+h, (c0, (+pn, (+pos, (+ea, rest))))))) = s
  (n, (Pair.fst({Nat.is_le(n, a) == True{} : Bool},
    {Nat.is_le(w, a) == True{} : Bool} & {Nat.is_le(h, a) == True{} : Bool},
    bounds(a, n, w, h, pn, pos, ea)), (w, (h, (c0, (pn, (pos, (ea, rest))))))))

def conclude(-Q: Nat -> Nat -> Nat -> Nat -> Type, +a: Nat, -c: Nat,
  result: G.decide(Below(n => Copies(Q, a, c, n), a))) -> G.decide(Score(Q, a, c)):
  match result:
    case Inl{b}:
      Inl{unbound(Q, a, c, b)}
    case Inr{no}:
      Inr{s => no(bind(Q, a, c, s))}

# Exact at every score, a = 0 and c = 0 included. The refutation covers all
# n, w, h and c0. query runs only when n divides a and c, and w divides a / n.
def decide(~Q: Nat -> Nat -> Nat -> Nat -> Type,
  ~query: @n:Nat -> @w:Nat -> @h:Nat -> @c0:Nat -> G.decide(Q(n, w, h, c0)),
  +a: Nat, +c: Nat) -> G.decide(Score(Q, a, c)):
  conclude(Q, a, c, counts(~Q, ~query, a, a, c))
