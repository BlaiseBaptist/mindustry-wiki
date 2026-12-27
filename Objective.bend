import Base
import ./model/Arith.bend as A

# A candidate is a serialized Mindustry schematic (one U32 per byte) and
# the number of identical copies deployed. Quantify over raw encodings,
# not a generator-defined type or a shortlist of layouts.
#
# Bind these rules once, independently of the generator:
# - legal checks decoding, placement, connections and game restrictions.
# - serves checks sustained production across ALL copies under the same
#   request, including input budgets, power, allowed blocks and waste rules.
# - width and height measure the tight occupied rectangle, including full
#   block footprints. items sums construction requirements for every block.
#   All three are per copy, derived from the schematic, never reported scores.
def is_minimal(
  -Request: Data,
  request: Request,
  legal: +List<U32> -> Type,
  serves: Request -> +List<U32> -> Nat -> Type,
  width: +List<U32> -> Nat,
  height: +List<U32> -> Nat,
  items: +List<U32> -> Nat,
  made: +List<U32>,
  copies: Nat
) -> Type:
  {Nat.is_lt(0n, copies) == True{} : Bool} &
  legal(made) &
  serves(request, made, copies) &
  {Nat.is_lt(0n, Nat.mul(width(made), height(made))) == True{} : Bool} &
  (@other:+List<U32> -> @count:Nat ->
    {Nat.is_lt(0n, count) == True{} : Bool} ->
    legal(other) ->
    serves(request, other, count) ->
    no_worse(
      Nat.mul(width(made), height(made)), copies, Nat.mul(copies, items(made)),
      Nat.mul(width(other), height(other)), count, Nat.mul(count, items(other))))

# The placement score of n copies of a print with a = width * height tiles
# (tests/port/PORT.md) is a * n * 1.2^(n-1), lower is better. With 1.2 = 6/5
# it is the fraction num(a, n) / den(n), never a float:
#   num(a, n) = a * (n * 6^(n-1))        den(n) = 5^(n-1)
def lead(+n: Nat) -> Nat:
  Nat.mul(n, Nat.pow(6n, A.pred(n)))

def num(a: Nat, +n: Nat) -> Nat:
  Nat.mul(a, lead(n))

def den(n: Nat) -> Nat:
  Nat.pow(5n, A.pred(n))

# Cross-multiplied, score(a, n) <= score(b, m) is weight(a, n, m) <= weight(b, m, n),
# that is a*n*6^(n-1)*5^(m-1) <= b*m*6^(m-1)*5^(n-1) (law weight_spec).
def weight(a: Nat, +n: Nat, m: Nat) -> Nat:
  Nat.mul(num(a, n), den(m))

# Ties go to fewer copies, then to lower total construction cost.
def fewer(n: Nat, c: Nat, m: Nat, d: Nat) -> Type:
  {Nat.is_lt(n, m) == True{} : Bool} |
  ({n == m : Nat} & {Nat.is_le(c, d) == True{} : Bool})

# n copies of a tiles costing c items in all are no worse than m copies of
# b tiles costing d in all. a and b are per copy; c and d are totals.
def no_worse(a: Nat, n: Nat, c: Nat, b: Nat, m: Nat, d: Nat) -> Type:
  {Nat.is_lt(weight(a, n, m), weight(b, m, n)) == True{} : Bool} |
  ({weight(a, n, m) == weight(b, m, n) : Nat} & fewer(n, c, m, d))

def better(a: Nat, n: Nat, c: Nat, b: Nat, m: Nat, d: Nat) -> Type:
  no_worse(a, n, c, b, m, d) & (no_worse(b, m, d, a, n, c) -> Empty)

# Every deployment no worse than one with a tiles in n copies has at most
# span(a, n) tiles in all: span is the score rounded down.
def span(a: Nat, +n: Nat) -> Nat:
  Nat.div(num(a, n), den(n))

# Proofs about the order
# ----------------------

def pow_pos(+b: Nat, +k: Nat) -> {Nat.is_lt(0n, Nat.pow(1n+b, k)) == True{} : Bool}:
  match k:
    case 0n:
      {==}
    case 1n++j:
      A.mul_pos(1n+b, Nat.pow(1n+b, j), {==}, pow_pos(b, j))

def den_pos(+n: Nat) -> {Nat.is_lt(0n, den(n)) == True{} : Bool}:
  pow_pos(4n, A.pred(n))

# (p * q) * r = (p * r) * q
def swap(+p: Nat, +q: Nat, +r: Nat) ->
    {Nat.mul(Nat.mul(p, q), r) == Nat.mul(Nat.mul(p, r), q) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.mul(p, q), r), Nat.mul(p, Nat.mul(q, r)), A.mul_assoc(p, q, r)) :
    {_ == Nat.mul(Nat.mul(p, r), q) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(p, r), q), Nat.mul(p, Nat.mul(r, q)), A.mul_assoc(p, r, q)) :
    {Nat.mul(p, Nat.mul(q, r)) == _ : Nat}
  Equal.cong(Nat, Nat, x => Nat.mul(p, x), Nat.mul(q, r), Nat.mul(r, q), A.mul_comm(q, r))

def lt_mul_r(+c: Nat, +a: Nat, +b: Nat, pc: {Nat.is_lt(0n, c) == True{} : Bool},
    e: {Nat.is_lt(a, b) == True{} : Bool}) ->
    {Nat.is_lt(Nat.mul(a, c), Nat.mul(b, c)) == True{} : Bool}:
  match c:
    case 0n:
      Empty.absurd({Nat.is_lt(Nat.mul(a, 0n), Nat.mul(b, 0n)) == True{} : Bool}, A.false_true(pc))
    case 1n++k:
      %A.mul_comm(1n+k, a) : {Nat.is_lt(_, Nat.mul(b, 1n+k)) == True{} : Bool}
      %A.mul_comm(1n+k, b) : {Nat.is_lt(Nat.mul(1n+k, a), _) == True{} : Bool}
      A.mul_lt_mul_l(k, a, b, e)

def cancel_le_or(+p: Nat, +q: Nat, +c: Nat, pc: {Nat.is_lt(0n, c) == True{} : Bool},
    h: {Nat.is_le(Nat.mul(p, c), Nat.mul(q, c)) == True{} : Bool},
    o: {Nat.is_le(p, q) == True{} : Bool} | {Nat.is_lt(q, p) == True{} : Bool}) ->
    {Nat.is_le(p, q) == True{} : Bool}:
  match o:
    case Inl{ok}:
      ok
    case Inr{gt}:
      Empty.absurd({Nat.is_le(p, q) == True{} : Bool},
        A.lt_not_le(Nat.mul(q, c), Nat.mul(p, c), lt_mul_r(c, q, p, pc, gt), h))

# p * c <= q * c with c positive gives p <= q.
def cancel_le(+p: Nat, +q: Nat, +c: Nat, pc: {Nat.is_lt(0n, c) == True{} : Bool},
    h: {Nat.is_le(Nat.mul(p, c), Nat.mul(q, c)) == True{} : Bool}) ->
    {Nat.is_le(p, q) == True{} : Bool}:
  cancel_le_or(p, q, c, pc, h, A.le_or_gt(p, q))

def cancel_lt_or(+p: Nat, +q: Nat, +c: Nat,
    h: {Nat.is_lt(Nat.mul(p, c), Nat.mul(q, c)) == True{} : Bool},
    o: {Nat.is_lt(p, q) == True{} : Bool} | {Nat.is_le(q, p) == True{} : Bool}) ->
    {Nat.is_lt(p, q) == True{} : Bool}:
  match o:
    case Inl{ok}:
      ok
    case Inr{ge}:
      Empty.absurd({Nat.is_lt(p, q) == True{} : Bool},
        A.lt_not_le(Nat.mul(p, c), Nat.mul(q, c), h, A.mul_le_mul_r(q, p, c, ge)))

# p * c < q * c gives p < q.
def cancel_lt(+p: Nat, +q: Nat, +c: Nat,
    h: {Nat.is_lt(Nat.mul(p, c), Nat.mul(q, c)) == True{} : Bool}) ->
    {Nat.is_lt(p, q) == True{} : Bool}:
  cancel_lt_or(p, q, c, h, A.lt_or_ge(p, q))

# Fractions x / y with positive y. Each lemma multiplies through by the
# middle denominator y2, then cancels it.
def frac_le(+x1: Nat, +y1: Nat, +x2: Nat, +y2: Nat, +x3: Nat, +y3: Nat,
    py2: {Nat.is_lt(0n, y2) == True{} : Bool},
    h12: {Nat.is_le(Nat.mul(x1, y2), Nat.mul(x2, y1)) == True{} : Bool},
    h23: {Nat.is_le(Nat.mul(x2, y3), Nat.mul(x3, y2)) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(x1, y3), Nat.mul(x3, y1)) == True{} : Bool}:
  cancel_le(Nat.mul(x1, y3), Nat.mul(x3, y1), y2, py2,
    (%swap(x1, y2, y3) : {Nat.is_le(_, Nat.mul(Nat.mul(x3, y1), y2)) == True{} : Bool}
     %swap(x3, y2, y1) : {Nat.is_le(Nat.mul(Nat.mul(x1, y2), y3), _) == True{} : Bool}
     A.le_trans(Nat.mul(Nat.mul(x1, y2), y3), Nat.mul(Nat.mul(x2, y1), y3), Nat.mul(Nat.mul(x3, y2), y1),
       A.mul_le_mul_r(Nat.mul(x1, y2), Nat.mul(x2, y1), y3, h12),
       (%swap(x2, y3, y1) : {Nat.is_le(_, Nat.mul(Nat.mul(x3, y2), y1)) == True{} : Bool}
        A.mul_le_mul_r(Nat.mul(x2, y3), Nat.mul(x3, y2), y1, h23)))))

def frac_lt_le(+x1: Nat, +y1: Nat, +x2: Nat, +y2: Nat, +x3: Nat, +y3: Nat,
    py3: {Nat.is_lt(0n, y3) == True{} : Bool},
    h12: {Nat.is_lt(Nat.mul(x1, y2), Nat.mul(x2, y1)) == True{} : Bool},
    h23: {Nat.is_le(Nat.mul(x2, y3), Nat.mul(x3, y2)) == True{} : Bool}) ->
    {Nat.is_lt(Nat.mul(x1, y3), Nat.mul(x3, y1)) == True{} : Bool}:
  cancel_lt(Nat.mul(x1, y3), Nat.mul(x3, y1), y2,
    (%swap(x1, y2, y3) : {Nat.is_lt(_, Nat.mul(Nat.mul(x3, y1), y2)) == True{} : Bool}
     %swap(x3, y2, y1) : {Nat.is_lt(Nat.mul(Nat.mul(x1, y2), y3), _) == True{} : Bool}
     A.lt_le_trans(Nat.mul(Nat.mul(x1, y2), y3), Nat.mul(Nat.mul(x2, y1), y3), Nat.mul(Nat.mul(x3, y2), y1),
       lt_mul_r(y3, Nat.mul(x1, y2), Nat.mul(x2, y1), py3, h12),
       (%swap(x2, y3, y1) : {Nat.is_le(_, Nat.mul(Nat.mul(x3, y2), y1)) == True{} : Bool}
        A.mul_le_mul_r(Nat.mul(x2, y3), Nat.mul(x3, y2), y1, h23)))))

def frac_le_lt(+x1: Nat, +y1: Nat, +x2: Nat, +y2: Nat, +x3: Nat, +y3: Nat,
    py1: {Nat.is_lt(0n, y1) == True{} : Bool},
    h12: {Nat.is_le(Nat.mul(x1, y2), Nat.mul(x2, y1)) == True{} : Bool},
    h23: {Nat.is_lt(Nat.mul(x2, y3), Nat.mul(x3, y2)) == True{} : Bool}) ->
    {Nat.is_lt(Nat.mul(x1, y3), Nat.mul(x3, y1)) == True{} : Bool}:
  cancel_lt(Nat.mul(x1, y3), Nat.mul(x3, y1), y2,
    (%swap(x1, y2, y3) : {Nat.is_lt(_, Nat.mul(Nat.mul(x3, y1), y2)) == True{} : Bool}
     %swap(x3, y2, y1) : {Nat.is_lt(Nat.mul(Nat.mul(x1, y2), y3), _) == True{} : Bool}
     A.le_lt_trans(Nat.mul(Nat.mul(x1, y2), y3), Nat.mul(Nat.mul(x2, y1), y3), Nat.mul(Nat.mul(x3, y2), y1),
       A.mul_le_mul_r(Nat.mul(x1, y2), Nat.mul(x2, y1), y3, h12),
       (%swap(x2, y3, y1) : {Nat.is_lt(_, Nat.mul(Nat.mul(x3, y2), y1)) == True{} : Bool}
        lt_mul_r(y1, Nat.mul(x2, y3), Nat.mul(x3, y2), py1, h23)))))

def le_of_eq_sym(+a: Nat, +b: Nat, e: {a == b : Nat}) -> {Nat.is_le(b, a) == True{} : Bool}:
  A.le_of_eq(b, a, Equal.sym(Nat, a, b, e))

def frac_eq(+x1: Nat, +y1: Nat, +x2: Nat, +y2: Nat, +x3: Nat, +y3: Nat,
    +py2: {Nat.is_lt(0n, y2) == True{} : Bool},
    +h12: {Nat.mul(x1, y2) == Nat.mul(x2, y1) : Nat},
    +h23: {Nat.mul(x2, y3) == Nat.mul(x3, y2) : Nat}) ->
    {Nat.mul(x1, y3) == Nat.mul(x3, y1) : Nat}:
  A.le_antisym(Nat.mul(x1, y3), Nat.mul(x3, y1),
    frac_le(x1, y1, x2, y2, x3, y3, py2,
      A.le_of_eq(Nat.mul(x1, y2), Nat.mul(x2, y1), h12),
      A.le_of_eq(Nat.mul(x2, y3), Nat.mul(x3, y2), h23)),
    frac_le(x3, y3, x2, y2, x1, y1, py2,
      le_of_eq_sym(Nat.mul(x2, y3), Nat.mul(x3, y2), h23),
      le_of_eq_sym(Nat.mul(x1, y2), Nat.mul(x2, y1), h12)))

# Transitivity of the tie-break.
def fewer_trans(+n1: Nat, +c1: Nat, +n2: Nat, +c2: Nat, +n3: Nat, +c3: Nat,
    f: fewer(n1, c1, n2, c2), g: fewer(n2, c2, n3, c3)) -> fewer(n1, c1, n3, c3):
  match f g:
    case Inl{l12} Inl{l23}:
      Inl{A.lt_trans(n1, n2, n3, l12, l23)}
    case Inl{l12} Inr{(e23, k23)}:
      Inl{(%e23 : {Nat.is_lt(n1, _) == True{} : Bool}; l12)}
    case Inr{(e12, k12)} Inl{l23}:
      Inl{(%Equal.sym(Nat, n1, n2, e12) : {Nat.is_lt(_, n3) == True{} : Bool}; l23)}
    case Inr{(e12, k12)} Inr{(e23, k23)}:
      Inr{(Equal.trans(Nat, n1, n2, n3, e12, e23), A.le_trans(c1, c2, c3, k12, k23))}

law trans:
  for +a1: Nat
  for +n1: Nat
  for +c1: Nat
  for +a2: Nat
  for +n2: Nat
  for +c2: Nat
  for +a3: Nat
  for +n3: Nat
  for +c3: Nat
  for x: no_worse(a1, n1, c1, a2, n2, c2)
  for y: no_worse(a2, n2, c2, a3, n3, c3)
  no_worse(a1, n1, c1, a3, n3, c3)

def trans(a1, n1, c1, a2, n2, c2, a3, n3, c3, x, y):
  match x y:
    case Inl{l12} Inl{l23}:
      Inl{frac_lt_le(num(a1, n1), den(n1), num(a2, n2), den(n2), num(a3, n3), den(n3),
        den_pos(n3), l12, A.lt_le(weight(a2, n2, n3), weight(a3, n3, n2), l23))}
    case Inl{l12} Inr{(e23, f23)}:
      Inl{frac_lt_le(num(a1, n1), den(n1), num(a2, n2), den(n2), num(a3, n3), den(n3),
        den_pos(n3), l12, A.le_of_eq(weight(a2, n2, n3), weight(a3, n3, n2), e23))}
    case Inr{(e12, f12)} Inl{l23}:
      Inl{frac_le_lt(num(a1, n1), den(n1), num(a2, n2), den(n2), num(a3, n3), den(n3),
        den_pos(n1), A.le_of_eq(weight(a1, n1, n2), weight(a2, n2, n1), e12), l23)}
    case Inr{(+e12, f12)} Inr{(+e23, f23)}:
      Inr{(frac_eq(num(a1, n1), den(n1), num(a2, n2), den(n2), num(a3, n3), den(n3),
          den_pos(n2), e12, e23),
        fewer_trans(n1, c1, n2, c2, n3, c3, f12, f23))}

law refl:
  for +a: Nat
  for +n: Nat
  for +c: Nat
  no_worse(a, n, c, a, n, c)

def refl(a, n, c):
  Inr{({==}, Inr{({==}, A.le_refl(c))})}

# Totality, by deciding each component in turn.
def total_cost(-a: Nat, -n: Nat, +c: Nat, -b: Nat, +d: Nat,
    +e: {weight(a, n, n) == weight(b, n, n) : Nat},
    o: {Nat.is_le(c, d) == True{} : Bool} | {Nat.is_lt(d, c) == True{} : Bool}) ->
    no_worse(a, n, c, b, n, d) | no_worse(b, n, d, a, n, c):
  match o:
    case Inl{le}:
      Inl{Inr{(e, Inr{({==}, le)})}}
    case Inr{gt}:
      Inr{Inr{(Equal.sym(Nat, weight(a, n, n), weight(b, n, n), e), Inr{({==}, A.lt_le(d, c, gt))})}}

def total_copies(-a: Nat, +n: Nat, +c: Nat, -b: Nat, +m: Nat, +d: Nat,
    +e: {weight(a, n, m) == weight(b, m, n) : Nat},
    o: {Nat.is_lt(n, m) == True{} : Bool} | ({n == m : Nat} | {Nat.is_lt(m, n) == True{} : Bool})) ->
    no_worse(a, n, c, b, m, d) | no_worse(b, m, d, a, n, c):
  match o:
    case Inl{lt}:
      Inl{Inr{(e, Inl{lt})}}
    case Inr{rest}:
      match rest:
        case Inl{+same}:
          %same : no_worse(a, n, c, b, _, d) | no_worse(b, _, d, a, n, c)
          total_cost(a, n, c, b, d,
            (%Equal.sym(Nat, n, m, same) : {weight(a, n, _) == weight(b, _, n) : Nat}; e),
            A.le_or_gt(c, d))
        case Inr{gt}:
          Inr{Inr{(Equal.sym(Nat, weight(a, n, m), weight(b, m, n), e), Inl{gt})}}

def total_weight(+a: Nat, +n: Nat, +c: Nat, +b: Nat, +m: Nat, +d: Nat,
    o: {Nat.is_lt(weight(a, n, m), weight(b, m, n)) == True{} : Bool} |
      ({weight(a, n, m) == weight(b, m, n) : Nat} |
       {Nat.is_lt(weight(b, m, n), weight(a, n, m)) == True{} : Bool})) ->
    no_worse(a, n, c, b, m, d) | no_worse(b, m, d, a, n, c):
  match o:
    case Inl{lt}:
      Inl{Inl{lt}}
    case Inr{rest}:
      match rest:
        case Inl{e}:
          total_copies(a, n, c, b, m, d, e, A.trichotomy(n, m))
        case Inr{gt}:
          Inr{Inl{gt}}

law total:
  for +a: Nat
  for +n: Nat
  for +c: Nat
  for +b: Nat
  for +m: Nat
  for +d: Nat
  no_worse(a, n, c, b, m, d) | no_worse(b, m, d, a, n, c)

def total(a, n, c, b, m, d):
  total_weight(a, n, c, b, m, d, A.trichotomy(weight(a, n, m), weight(b, m, n)))

# The fraction form is the score of tests/port/PORT.md, multiplied out.
def sub_one(+n: Nat) -> {A.pred(n) == Nat.sub(n, 1n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match p:
        case 0n:
          {==}
        case 1n+q:
          {==}

law weight_spec:
  for +a: Nat
  for +n: Nat
  for +m: Nat
  {weight(a, n, m) ==
    Nat.mul(Nat.mul(Nat.mul(a, n), Nat.pow(6n, Nat.sub(n, 1n))), Nat.pow(5n, Nat.sub(m, 1n))) : Nat}

def weight_spec(a, n, m):
  %sub_one(n) : {weight(a, n, m) ==
    Nat.mul(Nat.mul(Nat.mul(a, n), Nat.pow(6n, _)), Nat.pow(5n, Nat.sub(m, 1n))) : Nat}
  %sub_one(m) : {weight(a, n, m) ==
    Nat.mul(Nat.mul(Nat.mul(a, n), Nat.pow(6n, A.pred(n))), Nat.pow(5n, _)) : Nat}
  Equal.cong(Nat, Nat, x => Nat.mul(x, den(m)), num(a, n),
    Nat.mul(Nat.mul(a, n), Nat.pow(6n, A.pred(n))),
    Equal.sym(Nat, Nat.mul(Nat.mul(a, n), Nat.pow(6n, A.pred(n))), num(a, n),
      A.mul_assoc(a, n, Nat.pow(6n, A.pred(n)))))

# A strictly smaller score is strictly better, whatever the copies and costs.
def refute(+a: Nat, +n: Nat, -c: Nat, +b: Nat, +m: Nat, -d: Nat,
    +lt: {Nat.is_lt(weight(a, n, m), weight(b, m, n)) == True{} : Bool},
    back: no_worse(b, m, d, a, n, c)) -> Empty:
  match back:
    case Inl{gt}:
      A.lt_not_le(weight(a, n, m), weight(b, m, n), lt, A.lt_le(weight(b, m, n), weight(a, n, m), gt))
    case Inr{(e, f)}:
      A.lt_not_le(weight(a, n, m), weight(b, m, n), lt, A.le_of_eq(weight(b, m, n), weight(a, n, m), e))

def strict(+a: Nat, +n: Nat, -c: Nat, +b: Nat, +m: Nat, -d: Nat,
    +lt: {Nat.is_lt(weight(a, n, m), weight(b, m, n)) == True{} : Bool}) -> better(a, n, c, b, m, d):
  (Inl{lt}, back => refute(a, n, c, b, m, d, lt, back))

# PORT.md: two copies of 40 tiles score 96 and beat one print of 100 tiles;
# two copies of 50 tiles score 120 and lose to it. Costs play no part.
law two_small_beat_one:
  for c: Nat
  for d: Nat
  better(40n, 2n, c, 100n, 1n, d)

def two_small_beat_one(c, d):
  strict(40n, 2n, c, 100n, 1n, d, {==})

law one_beats_two_large:
  for c: Nat
  for d: Nat
  better(100n, 1n, c, 50n, 2n, d)

def one_beats_two_large(c, d):
  strict(100n, 1n, c, 50n, 2n, d, {==})

# One more copy of the same print is strictly worse, whatever the costs.
def lt_add_pos(+x: Nat, +y: Nat, px: {Nat.is_lt(0n, x) == True{} : Bool}) ->
    {Nat.is_lt(y, Nat.add(x, y)) == True{} : Bool}:
  match x:
    case 0n:
      Empty.absurd({Nat.is_lt(y, y) == True{} : Bool}, A.false_true(px))
    case 1n++p:
      A.lt_of_succ_le(y, 1n+Nat.add(p, y), A.le_add_l(p, y))

# (1+k) * 6^k * 5 < (2+k) * 6^(1+k)
def copy_step(+k: Nat) ->
    {Nat.is_lt(Nat.mul(Nat.mul(1n+k, Nat.pow(6n, k)), 5n), Nat.mul(2n+k, Nat.mul(6n, Nat.pow(6n, k)))) == True{} : Bool}:
  %Equal.sym(Nat, Nat.mul(Nat.mul(1n+k, Nat.pow(6n, k)), 5n), Nat.mul(1n+k, Nat.mul(Nat.pow(6n, k), 5n)),
    A.mul_assoc(1n+k, Nat.pow(6n, k), 5n)) :
    {Nat.is_lt(_, Nat.mul(2n+k, Nat.mul(6n, Nat.pow(6n, k)))) == True{} : Bool}
  A.le_lt_trans(Nat.mul(1n+k, Nat.mul(Nat.pow(6n, k), 5n)), Nat.mul(1n+k, Nat.mul(6n, Nat.pow(6n, k))),
    Nat.mul(2n+k, Nat.mul(6n, Nat.pow(6n, k))),
    A.mul_le_mul_l(1n+k, Nat.mul(Nat.pow(6n, k), 5n), Nat.mul(6n, Nat.pow(6n, k)),
      (%A.mul_comm(5n, Nat.pow(6n, k)) : {Nat.is_le(_, Nat.mul(6n, Nat.pow(6n, k))) == True{} : Bool}
       A.le_add_l(Nat.pow(6n, k), Nat.mul(5n, Nat.pow(6n, k))))),
    lt_add_pos(Nat.mul(6n, Nat.pow(6n, k)), Nat.mul(1n+k, Nat.mul(6n, Nat.pow(6n, k))),
      A.mul_pos(6n, Nat.pow(6n, k), {==}, pow_pos(5n, k))))

# lead(n) / den(n) grows strictly with n.
def copy_cost(+n: Nat) ->
    {Nat.is_lt(Nat.mul(lead(n), den(1n+n)), Nat.mul(lead(1n+n), den(n))) == True{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n++k:
      %A.mul_assoc(lead(1n+k), 5n, Nat.pow(5n, k)) :
        {Nat.is_lt(_, Nat.mul(lead(2n+k), den(1n+k))) == True{} : Bool}
      lt_mul_r(Nat.pow(5n, k), Nat.mul(lead(1n+k), 5n), lead(2n+k), pow_pos(4n, k), copy_step(k))

def succ_ne(+n: Nat, e: {1n+n == n : Nat}) -> Empty:
  match n:
    case 0n:
      A.succ_zero(0n, e)
    case 1n++p:
      succ_ne(p, A.succ_inj(1n+p, p, e))

def empty_tie(+n: Nat, -c: Nat, -d: Nat, back: no_worse(0n, 1n+n, d, 0n, n, c)) -> Empty:
  match back:
    case Inl{gt}:
      A.false_true(gt)
    case Inr{(e, f)}:
      match f:
        case Inl{lt}:
          A.lt_not_le(1n+n, n, lt, A.le_succ(n))
        case Inr{(same, le)}:
          succ_ne(n, same)

law extra_copy:
  for +a: Nat
  for +n: Nat
  for c: Nat
  for d: Nat
  better(a, n, c, a, 1n+n, d)

def extra_copy(a, n, c, d):
  match a:
    case 0n:
      (Inr{({==}, Inl{A.lt_succ(n)})}, back => empty_tie(n, c, d, back))
    case 1n++p:
      strict(1n+p, n, c, 1n+p, 1n+n, d,
        (%Equal.sym(Nat, weight(1n+p, n, 1n+n), Nat.mul(1n+p, Nat.mul(lead(n), den(1n+n))),
            A.mul_assoc(1n+p, lead(n), den(1n+n))) :
          {Nat.is_lt(_, weight(1n+p, 1n+n, n)) == True{} : Bool}
         %Equal.sym(Nat, weight(1n+p, 1n+n, n), Nat.mul(1n+p, Nat.mul(lead(1n+n), den(n))),
            A.mul_assoc(1n+p, lead(1n+n), den(n))) :
          {Nat.is_lt(Nat.mul(1n+p, Nat.mul(lead(n), den(1n+n))), _) == True{} : Bool}
         A.mul_lt_mul_l(p, Nat.mul(lead(n), den(1n+n)), Nat.mul(lead(1n+n), den(n)), copy_cost(n))))

# Finiteness: a rival no worse than (a, n) has copies * area <= span(a, n).
def pow_le(+k: Nat) -> {Nat.is_le(Nat.pow(5n, k), Nat.pow(6n, k)) == True{} : Bool}:
  match k:
    case 0n:
      {==}
    case 1n++j:
      A.mul_le_mul(5n, 6n, Nat.pow(5n, j), Nat.pow(6n, j), {==}, pow_le(j))

def weight_le(+a: Nat, +n: Nat, -c: Nat, +b: Nat, +m: Nat, -d: Nat, x: no_worse(b, m, d, a, n, c)) ->
    {Nat.is_le(weight(b, m, n), weight(a, n, m)) == True{} : Bool}:
  match x:
    case Inl{lt}:
      A.lt_le(weight(b, m, n), weight(a, n, m), lt)
    case Inr{(e, f)}:
      A.le_of_eq(weight(b, m, n), weight(a, n, m), e)

def div_or(+x: Nat, +y: Nat, +q: Nat, +r: Nat, -N: Nat,
    h: {Nat.is_le(Nat.mul(x, y), N) == True{} : Bool},
    o: {Nat.is_le(x, q) == True{} : Bool} | {Nat.is_lt(q, x) == True{} : Bool},
    dm: {N == Nat.add(Nat.mul(q, y), r) : Nat} & {Nat.is_lt(r, y) == True{} : Bool}) ->
    {Nat.is_le(x, q) == True{} : Bool}:
  match o:
    case Inl{ok}:
      ok
    case Inr{gt}:
      (split, low) = dm
      Empty.absurd({Nat.is_le(x, q) == True{} : Bool},
        A.lt_not_le(Nat.add(Nat.mul(q, y), r), Nat.mul(1n+q, y),
          (%A.add_comm(Nat.mul(q, y), y) :
            {Nat.is_lt(Nat.add(Nat.mul(q, y), r), _) == True{} : Bool}
           A.add_lt_add_l(Nat.mul(q, y), r, y, low)),
          A.le_trans(Nat.mul(1n+q, y), Nat.mul(x, y), Nat.add(Nat.mul(q, y), r),
            A.mul_le_mul_r(1n+q, x, y, A.succ_le_of_lt(q, x, gt)),
            (%split : {Nat.is_le(Nat.mul(x, y), _) == True{} : Bool}; h))))

# x * y <= N with y positive gives x <= N / y.
def le_div(+x: Nat, +y: Nat, +N: Nat, py: {Nat.is_lt(0n, y) == True{} : Bool},
    h: {Nat.is_le(Nat.mul(x, y), N) == True{} : Bool}) ->
    {Nat.is_le(x, Nat.div(N, y)) == True{} : Bool}:
  div_or(x, y, Nat.div(N, y), Nat.mod(N, y), N, h, A.le_or_gt(x, Nat.div(N, y)), A.div_mod(N, y, py))

law bound:
  for +a: Nat
  for +n: Nat
  for c: Nat
  for +b: Nat
  for +m: Nat
  for d: Nat
  for x: no_worse(b, m, d, a, n, c)
  {Nat.is_le(Nat.mul(b, m), span(a, n)) == True{} : Bool}

def bound(a, n, c, b, m, d, x):
  le_div(Nat.mul(b, m), den(n), num(a, n), den_pos(n),
    cancel_le(Nat.mul(Nat.mul(b, m), den(n)), num(a, n), den(m), den_pos(m),
      (%swap(Nat.mul(b, m), den(m), den(n)) : {Nat.is_le(_, weight(a, n, m)) == True{} : Bool}
       A.le_trans(Nat.mul(Nat.mul(Nat.mul(b, m), den(m)), den(n)), weight(b, m, n), weight(a, n, m),
         A.mul_le_mul_r(Nat.mul(Nat.mul(b, m), den(m)), num(b, m), den(n),
           (%Equal.sym(Nat, Nat.mul(Nat.mul(b, m), den(m)), Nat.mul(b, Nat.mul(m, den(m))), A.mul_assoc(b, m, den(m))) : {Nat.is_le(_, num(b, m)) == True{} : Bool}
            A.mul_le_mul_l(b, Nat.mul(m, den(m)), lead(m),
              A.mul_le_mul_l(m, den(m), Nat.pow(6n, A.pred(m)), pow_le(A.pred(m)))))),
         weight_le(a, n, c, b, m, d, x)))))

def outside(+k: Nat, +b: Nat, +m: Nat, pb: {Nat.is_lt(0n, b) == True{} : Bool},
    pm: {Nat.is_lt(0n, m) == True{} : Bool}, inside: {Nat.is_le(Nat.mul(b, m), k) == True{} : Bool},
    out: {Nat.is_lt(k, b) == True{} : Bool} | {Nat.is_lt(k, m) == True{} : Bool}) -> Empty:
  match out:
    case Inl{lb}:
      A.lt_not_le(k, b, lb, A.le_trans(b, Nat.mul(b, m), k, A.le_mul_r(b, m, pm), inside))
    case Inr{lm}:
      A.lt_not_le(k, m, lm, A.le_trans(m, Nat.mul(b, m), k, A.le_mul_l(b, m, pb), inside))

def escape_or(+a: Nat, +n: Nat, +c: Nat, +b: Nat, +m: Nat, +d: Nat, +k: Nat,
    pb: {Nat.is_lt(0n, b) == True{} : Bool}, pm: {Nat.is_lt(0n, m) == True{} : Bool},
    hk: {Nat.is_le(span(a, n), k) == True{} : Bool},
    out: {Nat.is_lt(k, b) == True{} : Bool} | {Nat.is_lt(k, m) == True{} : Bool},
    o: no_worse(a, n, c, b, m, d) | no_worse(b, m, d, a, n, c)) -> no_worse(a, n, c, b, m, d):
  match o:
    case Inl{ok}:
      ok
    case Inr{back}:
      Empty.absurd(no_worse(a, n, c, b, m, d),
        outside(k, b, m, pb, pm,
          A.le_trans(Nat.mul(b, m), span(a, n), k, bound(a, n, c, b, m, d, back), hk), out))

# A positive rival with more than k tiles per copy or more than k copies,
# where k >= span(a, n), is beaten by (a, n).
law escape:
  for +a: Nat
  for +n: Nat
  for +c: Nat
  for +b: Nat
  for +m: Nat
  for +d: Nat
  for +k: Nat
  for pb: {Nat.is_lt(0n, b) == True{} : Bool}
  for pm: {Nat.is_lt(0n, m) == True{} : Bool}
  for hk: {Nat.is_le(span(a, n), k) == True{} : Bool}
  for out: {Nat.is_lt(k, b) == True{} : Bool} | {Nat.is_lt(k, m) == True{} : Bool}
  no_worse(a, n, c, b, m, d)

def escape(a, n, c, b, m, d, k, pb, pm, hk, out):
  escape_or(a, n, c, b, m, d, k, pb, pm, hk, out, total(a, n, c, b, m, d))
