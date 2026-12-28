import Base
import ../Generate.bend as G
import ../Probe.bend as Probe

# Exact search over finite enumerations.
#
# Closures are affine, so a predicate tested more than once is a closed `~`
# template. Request data reaches it through an explicit parameter instead:
# write a top-level `def ok(q: Q, x: A) -> Bool` and pass `~ok` with `q`. If
# ok marks a parameter `+`, pass `~(q => x => ok(q, x))`.
# Q is any Data (use a tuple for several values, Unit for none). The property
# P and its reflection proofs are each used once, so they may be ordinary
# closures over q, such as `x => m => e => ok_sound(q, x, m, e)`.

# Booleans
# --------

def truth(b: Bool) -> Type:
  match b:
    case False{}:
      Empty
    case True{}:
      Unit

def cases(b: Bool) -> {b == True{} : Bool} | {b == False{} : Bool}:
  match b:
    case False{}:
      Inr{{==}}
    case True{}:
      Inl{{==}}

def clash(-b: Bool, no: {b == False{} : Bool}, yes: {b == True{} : Bool}) -> Empty:
  %Equal.trans(Bool, True{}, b, False{}, Equal.sym(Bool, b, True{}, yes), no) : truth(_)
  Unit{}

def refuted(b: Bool, no: {b == True{} : Bool} -> Empty) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, no({==}))

def and_intro(-a: Bool, -b: Bool, x: {a == True{} : Bool}, y: {b == True{} : Bool}) ->
    {Bool.and(a, b) == True{} : Bool}:
  %Equal.sym(Bool, a, True{}, x) : {Bool.and(_, b) == True{} : Bool}
  y

def and_elim(a: Bool, -b: Bool, e: {Bool.and(a, b) == True{} : Bool}) ->
    {a == True{} : Bool} & {b == True{} : Bool}:
  match a:
    case False{}:
      Empty.absurd({False{} == True{} : Bool} & {b == True{} : Bool}, clash(False{}, {==}, e))
    case True{}:
      ({==}, e)

def and_false(a: Bool, -b: Bool, e: {Bool.and(a, b) == False{} : Bool}) ->
    {a == False{} : Bool} | {b == False{} : Bool}:
  match a:
    case False{}:
      Inl{{==}}
    case True{}:
      Inr{e}

def or_intro(a: Bool, -b: Bool, e: {a == True{} : Bool} | {b == True{} : Bool}) ->
    {Bool.or(a, b) == True{} : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      match e:
        case Inl{x}:
          Empty.absurd({b == True{} : Bool}, clash(False{}, {==}, x))
        case Inr{y}:
          y

def or_elim(a: Bool, -b: Bool, e: {Bool.or(a, b) == True{} : Bool}) ->
    {a == True{} : Bool} | {b == True{} : Bool}:
  match a:
    case False{}:
      Inr{e}
    case True{}:
      Inl{{==}}

def or_false(a: Bool, -b: Bool, e: {Bool.or(a, b) == False{} : Bool}) ->
    {a == False{} : Bool} & {b == False{} : Bool}:
  match a:
    case False{}:
      ({==}, e)
    case True{}:
      Empty.absurd({True{} == False{} : Bool} & {b == False{} : Bool}, clash(True{}, e, {==}))

def not_intro(-a: Bool, e: {a == False{} : Bool}) -> {Bool.not(a) == True{} : Bool}:
  %Equal.sym(Bool, a, False{}, e) : {Bool.not(_) == True{} : Bool}
  {==}

def not_elim(a: Bool, e: {Bool.not(a) == True{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, clash(False{}, {==}, e))

# Membership
# ----------

def In(A: Data, x: A, xs: +List<A>) -> Type:
  match xs:
    case Nil{}:
      Empty
    case Con{h, t}:
      {h == x : A} | In(A, x, t)

def in_left(-A: Data, -x: A, xs: +List<A>, -ys: +List<A>, m: In(A, x, xs)) ->
    In(A, x, List.append(&2, A, xs, ys)):
  match xs:
    case Nil{}:
      match m:
    case Con{h, t}:
      match m:
        case Inl{e}:
          Inl{e}
        case Inr{r}:
          Inr{in_left(A, x, t, ys, r)}

def in_right(-A: Data, -x: A, xs: +List<A>, -ys: +List<A>, m: In(A, x, ys)) ->
    In(A, x, List.append(&2, A, xs, ys)):
  match xs:
    case Nil{}:
      m
    case Con{h, t}:
      Inr{in_right(A, x, t, ys, m)}

def later(-H: Type, -L: Type, -R: Type, m: L | R) -> (H | L) | R:
  match m:
    case Inl{l}:
      Inl{Inr{l}}
    case Inr{r}:
      Inr{r}

def in_append(-A: Data, -x: A, xs: +List<A>, -ys: +List<A>,
  m: In(A, x, List.append(&2, A, xs, ys))) -> In(A, x, xs) | In(A, x, ys):
  match xs:
    case Nil{}:
      Inr{m}
    case Con{h, t}:
      match m:
        case Inl{e}:
          Inl{Inl{e}}
        case Inr{r}:
          later({h == x : A}, In(A, x, t), In(A, x, ys), in_append(A, x, t, ys, r))

# List.map with request data. The mapped function is closed.
def map(~Q: Data, ~A: Data, ~B: Data, ~f: Q -> A -> B, +q: Q, xs: +List<A>) -> +List<B>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      f(q, h) <> map(~Q, ~A, ~B, ~f, q, t)

def in_map(~Q: Data, ~A: Data, ~B: Data, ~f: Q -> A -> B, -q: Q, -x: A, xs: +List<A>,
  m: In(A, x, xs)) -> In(B, f(q, x), map(~Q, ~A, ~B, ~f, q, xs)):
  match xs:
    case Nil{}:
      match m:
    case Con{h, t}:
      match m:
        case Inl{e}:
          Inl{Equal.cong(A, B, z => f(q, z), h, x, e)}
        case Inr{r}:
          Inr{in_map(~Q, ~A, ~B, ~f, q, x, t, r)}

# A source of y: some member of xs related to it.
def source(A: Data, R: A -> Type, xs: +List<A>) -> Type:
  &x:A -> In(A, x, xs) & R(x)

def deeper(-A: Data, -R: A -> Type, -h: A, -t: +List<A>, s: source(A, R, t)) ->
    source(A, R, h <> t):
  (x, m, r) = s
  (x, Inr{m}, r)

def map_in(~Q: Data, ~A: Data, ~B: Data, ~f: Q -> A -> B, -q: Q, -y: B, xs: +List<A>,
  m: In(B, y, map(~Q, ~A, ~B, ~f, q, xs))) -> source(A, x => {f(q, x) == y : B}, xs):
  match xs:
    case Nil{}:
      match m:
    case Con{h, t}:
      match m:
        case Inl{e}:
          (h, Inl{{==}}, e)
        case Inr{r}:
          deeper(A, x => {f(q, x) == y : B}, h, t, map_in(~Q, ~A, ~B, ~f, q, y, t, r))

def in_concat(-A: Data, -x: A, -xs: +List<A>, xss: +List<+List<A>>,
  outer: In(+List<A>, xs, xss), inner: In(A, x, xs)) -> In(A, x, List.concat(&2, A, xss)):
  match xss:
    case Nil{}:
      match outer:
    case Con{h, t}:
      match outer:
        case Inl{e}:
          in_left(A, x, h, List.concat(&2, A, t),
            %Equal.sym(+List<A>, h, xs, e) : In(A, x, _); inner)
        case Inr{r}:
          in_right(A, x, h, List.concat(&2, A, t), in_concat(A, x, xs, t, r, inner))

def concat_step(-A: Data, -x: A, h: +List<A>, -t: +List<+List<A>>,
  m: In(A, x, h) | In(A, x, List.concat(&2, A, t)),
  rest: In(A, x, List.concat(&2, A, t)) -> source(+List<A>, xs => In(A, x, xs), t)) ->
    source(+List<A>, xs => In(A, x, xs), h <> t):
  match m:
    case Inl{l}:
      (h, Inl{{==}}, l)
    case Inr{r}:
      deeper(+List<A>, xs => In(A, x, xs), h, t, rest(r))

def concat_in(-A: Data, -x: A, xss: +List<+List<A>>, m: In(A, x, List.concat(&2, A, xss))) ->
    source(+List<A>, xs => In(A, x, xs), xss):
  match xss:
    case Nil{}:
      match m:
    case Con{+h, t}:
      concat_step(A, x, h, t, in_append(A, x, h, List.concat(&2, A, t), m),
        r => concat_in(A, x, t, r))

def flat_map(~Q: Data, ~A: Data, ~B: Data, ~f: Q -> A -> +List<B>, +q: Q, xs: +List<A>) ->
    +List<B>:
  List.concat(&2, B, map(~Q, ~A, ~(+List<B>), ~f, q, xs))

def in_flat_map(~Q: Data, ~A: Data, ~B: Data, ~f: Q -> A -> +List<B>, +q: Q, -x: A, -y: B,
  +xs: +List<A>, outer: In(A, x, xs), inner: In(B, y, f(q, x))) ->
    In(B, y, flat_map(~Q, ~A, ~B, ~f, q, xs)):
  in_concat(B, y, f(q, x), map(~Q, ~A, ~(+List<B>), ~f, q, xs),
    in_map(~Q, ~A, ~(+List<B>), ~f, q, x, xs, outer), inner)

def flat_back(~Q: Data, ~A: Data, ~B: Data, ~f: Q -> A -> +List<B>, -q: Q, -y: B, -ys: +List<B>,
  -xs: +List<A>, inner: In(B, y, ys), s: source(A, x => {f(q, x) == ys : +List<B>}, xs)) ->
    source(A, x => In(B, y, f(q, x)), xs):
  (x, m, e) = s
  (x, m, %Equal.sym(+List<B>, f(q, x), ys, e) : In(B, y, _); inner)

def flat_row(~Q: Data, ~A: Data, ~B: Data, ~f: Q -> A -> +List<B>, +q: Q, -y: B, xs: +List<A>,
  s: source(+List<B>, ys => In(B, y, ys), map(~Q, ~A, ~(+List<B>), ~f, q, xs))) ->
    source(A, x => In(B, y, f(q, x)), xs):
  (ys, outer, inner) = s
  flat_back(~Q, ~A, ~B, ~f, q, y, ys, xs, inner,
    map_in(~Q, ~A, ~(+List<B>), ~f, q, ys, xs, outer))

def flat_map_in(~Q: Data, ~A: Data, ~B: Data, ~f: Q -> A -> +List<B>, +q: Q, -y: B,
  +xs: +List<A>, m: In(B, y, flat_map(~Q, ~A, ~B, ~f, q, xs))) ->
    source(A, x => In(B, y, f(q, x)), xs):
  flat_row(~Q, ~A, ~B, ~f, q, y, xs,
    concat_in(B, y, map(~Q, ~A, ~(+List<B>), ~f, q, xs), m))

# Pairs
# -----

def Both(A: Data, B: Data) -> Data:
  Sigma<&2, &2, A, _ => B>

def beside(-A: Data, -B: Data, +x: A, ys: +List<B>) -> +List<Both(A, B)>:
  match ys:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      (x, h) <> beside(A, B, x, t)

def pairs(-A: Data, -B: Data, xs: +List<A>, +ys: +List<B>) -> +List<Both(A, B)>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      List.append(&2, Both(A, B), beside(A, B, h, ys), pairs(A, B, t, ys))

def in_beside(-A: Data, -B: Data, -x: A, -y: B, ys: +List<B>, m: In(B, y, ys)) ->
    In(Both(A, B), (x, y), beside(A, B, x, ys)):
  match ys:
    case Nil{}:
      match m:
    case Con{h, t}:
      match m:
        case Inl{e}:
          Inl{Equal.cong(B, Both(A, B), z => (x, z), h, y, e)}
        case Inr{r}:
          Inr{in_beside(A, B, x, y, t, r)}

def first(-A: Data, -B: Data, p: Both(A, B)) -> A:
  (a, b) = p
  a

def second(-A: Data, -B: Data, p: Both(A, B)) -> B:
  (a, b) = p
  b

def beside_step(-A: Data, -B: Data, -h: B, -t: +List<B>, -E: Type, -y: B,
  s: E & In(B, y, t)) -> E & In(B, y, h <> t):
  (e, m) = s
  (e, Inr{m})

def beside_in(-A: Data, -B: Data, -h: A, -x: A, -y: B, ys: +List<B>,
  m: In(Both(A, B), (x, y), beside(A, B, h, ys))) -> {h == x : A} & In(B, y, ys):
  match ys:
    case Nil{}:
      match m:
    case Con{+b, t}:
      match m:
        case Inl{+e}:
          (Equal.cong(Both(A, B), A, p => first(A, B, p), (h, b), (x, y), e),
           Inl{Equal.cong(Both(A, B), B, p => second(A, B, p), (h, b), (x, y), e)})
        case Inr{r}:
          beside_step(A, B, b, t, {h == x : A}, y, beside_in(A, B, h, x, y, t, r))

def in_pairs(-A: Data, -B: Data, -x: A, -y: B, +xs: +List<A>, +ys: +List<B>,
  m: In(A, x, xs), n: In(B, y, ys)) -> In(Both(A, B), (x, y), pairs(A, B, xs, ys)):
  match xs:
    case Nil{}:
      match m:
    case Con{h, t}:
      match m:
        case Inl{e}:
          in_left(Both(A, B), (x, y), beside(A, B, h, ys), pairs(A, B, t, ys),
            %Equal.sym(A, h, x, e) : In(Both(A, B), (x, y), beside(A, B, _, ys))
            in_beside(A, B, x, y, ys, n))
        case Inr{r}:
          in_right(Both(A, B), (x, y), beside(A, B, h, ys), pairs(A, B, t, ys),
            in_pairs(A, B, x, y, t, ys, r, n))

def pairs_head(-A: Data, -B: Data, -h: A, -t: +List<A>, -x: A, -y: B, -ys: +List<B>,
  s: {h == x : A} & In(B, y, ys)) -> In(A, x, h <> t) & In(B, y, ys):
  (e, n) = s
  (Inl{e}, n)

def pairs_tail(-A: Data, -B: Data, -h: A, -t: +List<A>, -x: A, -y: B, -ys: +List<B>,
  s: In(A, x, t) & In(B, y, ys)) -> In(A, x, h <> t) & In(B, y, ys):
  (m, n) = s
  (Inr{m}, n)

def pairs_step(-A: Data, -B: Data, -h: A, -t: +List<A>, -x: A, -y: B, ys: +List<B>,
  m: In(Both(A, B), (x, y), beside(A, B, h, ys)) | In(Both(A, B), (x, y), pairs(A, B, t, ys)),
  rest: In(Both(A, B), (x, y), pairs(A, B, t, ys)) -> In(A, x, t) & In(B, y, ys)) ->
    In(A, x, h <> t) & In(B, y, ys):
  match m:
    case Inl{l}:
      pairs_head(A, B, h, t, x, y, ys, beside_in(A, B, h, x, y, ys, l))
    case Inr{r}:
      pairs_tail(A, B, h, t, x, y, ys, rest(r))

def pairs_in(-A: Data, -B: Data, -x: A, -y: B, xs: +List<A>, +ys: +List<B>,
  m: In(Both(A, B), (x, y), pairs(A, B, xs, ys))) -> In(A, x, xs) & In(B, y, ys):
  match xs:
    case Nil{}:
      match m:
    case Con{+h, t}:
      pairs_step(A, B, h, t, x, y, ys,
        in_append(Both(A, B), (x, y), beside(A, B, h, ys), pairs(A, B, t, ys), m),
        r => pairs_in(A, B, x, y, t, ys, r))

# Nats below n, ascending
# -----------------------

def count(n: Nat, +start: Nat) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+k:
      start <> count(k, 1n+start)

def below(n: Nat) -> +List<Nat>:
  count(n, 0n)

def in_count(n: Nat, x: Nat, -start: Nat, lt: {Nat.is_lt(x, n) == True{} : Bool}) ->
    In(Nat, Probe.index(x, start), count(n, start)):
  match n:
    case 0n:
      match x:
        case 0n:
          clash(False{}, {==}, lt)
        case 1n+p:
          clash(False{}, {==}, lt)
    case 1n+k:
      match x:
        case 0n:
          Inl{{==}}
        case 1n+p:
          Inr{in_count(k, p, 1n+start, lt)}

def counted(n: Nat, start: Nat, y: Nat) -> Type:
  &x:Nat -> {Nat.is_lt(x, n) == True{} : Bool} & {Probe.index(x, start) == y : Nat}

def count_next(-n: Nat, -start: Nat, -y: Nat, s: counted(n, 1n+start, y)) ->
    counted(1n+n, start, y):
  (x, lt, e) = s
  (1n+x, lt, e)

def count_in(n: Nat, -start: Nat, -y: Nat, m: In(Nat, y, count(n, start))) ->
    counted(n, start, y):
  match n:
    case 0n:
      match m:
    case 1n+k:
      match m:
        case Inl{e}:
          (0n, {==}, e)
        case Inr{r}:
          count_next(k, start, y, count_in(k, 1n+start, y, r))

def in_below(n: Nat, +x: Nat, lt: {Nat.is_lt(x, n) == True{} : Bool}) -> In(Nat, x, below(n)):
  %Probe.identity(x) : In(Nat, _, below(n))
  in_count(n, x, 0n, lt)

def uncount(-n: Nat, -y: Nat, s: counted(n, 0n, y)) -> {Nat.is_lt(y, n) == True{} : Bool}:
  (+x, lt, e) = s
  %e : {Nat.is_lt(_, n) == True{} : Bool}
  %Equal.sym(Nat, Probe.index(x, 0n), x, Probe.identity(x)) : {Nat.is_lt(_, n) == True{} : Bool}
  lt

def below_in(n: Nat, -x: Nat, m: In(Nat, x, below(n))) -> {Nat.is_lt(x, n) == True{} : Bool}:
  uncount(n, x, count_in(n, 0n, x, m))

# Lists of length <= n over a universe
# ------------------------------------

def Within(A: Data, xs: +List<A>, n: Nat, us: +List<A>) -> Type:
  match xs:
    case Nil{}:
      Unit
    case Con{h, t}:
      match n:
        case 0n:
          Empty
        case 1n+k:
          In(A, h, us) & Within(A, t, k, us)

def All(A: Data, us: +List<A>, xs: +List<A>) -> Type:
  match xs:
    case Nil{}:
      Unit
    case Con{h, t}:
      In(A, h, us) & All(A, us, t)

# The usual form of the bound: a length and a membership proof per element.
def within(-A: Data, xs: +List<A>, n: Nat, -us: +List<A>,
  short: {Nat.is_le(List.length(&2, A, xs), n) == True{} : Bool}, all: All(A, us, xs)) ->
    Within(A, xs, n, us):
  match xs:
    case Nil{}:
      Unit{}
    case Con{h, t}:
      match n:
        case 0n:
          clash(False{}, {==}, short)
        case 1n+k:
          (m, rest) = all
          (m, within(A, t, k, us, short, rest))

def within_length(-A: Data, xs: +List<A>, n: Nat, -us: +List<A>, w: Within(A, xs, n, us)) ->
    {Nat.is_le(List.length(&2, A, xs), n) == True{} : Bool}:
  match xs:
    case Nil{}:
      match n:
        case 0n:
          {==}
        case 1n+k:
          {==}
    case Con{h, t}:
      match n:
        case 0n:
          match w:
        case 1n+k:
          (m, rest) = w
          within_length(A, t, k, us, rest)

def within_all(-A: Data, xs: +List<A>, n: Nat, -us: +List<A>, w: Within(A, xs, n, us)) ->
    All(A, us, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{h, t}:
      match n:
        case 0n:
          match w:
        case 1n+k:
          (m, rest) = w
          (m, within_all(A, t, k, us, rest))

def cons(~A: Data, u: Unit, p: Both(A, +List<A>)) -> +List<A>:
  (h, t) = p
  h <> t

# Materialized, so only for small n and us: use decide_lists to search.
def lists(~A: Data, n: Nat, +us: +List<A>) -> +List<+List<A>>:
  match n:
    case 0n:
      [Nil{}]
    case 1n+k:
      Nil{} <> map(~Unit, ~Both(A, +List<A>), ~(+List<A>), ~cons(~A), Unit{},
        pairs(A, +List<A>, us, lists(~A, k, us)))

def in_lists(~A: Data, xs: +List<A>, n: Nat, +us: +List<A>, w: Within(A, xs, n, us)) ->
    In(+List<A>, xs, lists(~A, n, us)):
  match xs:
    case Nil{}:
      match n:
        case 0n:
          Inl{{==}}
        case 1n+k:
          Inl{{==}}
    case Con{h, t}:
      match n:
        case 0n:
          match w:
        case 1n++k:
          (m, rest) = w
          Inr{in_map(~Unit, ~Both(A, +List<A>), ~(+List<A>), ~cons(~A), Unit{}, (h, t),
            pairs(A, +List<A>, us, lists(~A, k, us)),
            in_pairs(A, +List<A>, h, t, us, lists(~A, k, us), m, in_lists(~A, t, k, us, rest)))}

def lists_back(~A: Data, -k: Nat, -us: +List<A>, -xs: +List<A>, -ls: +List<+List<A>>,
  split: @-x:A -> @-y:+List<A> -> In(Both(A, +List<A>), (x, y), pairs(A, +List<A>, us, ls)) ->
    In(A, x, us) & Within(A, y, k, us),
  s: source(Both(A, +List<A>), p => {cons(~A, Unit{}, p) == xs : +List<A>},
    pairs(A, +List<A>, us, ls))) -> Within(A, xs, 1n+k, us):
  ((h, t), m, e) = s
  %e : Within(A, _, 1n+k, us)
  split(h, t, m)

def lists_tail(-A: Data, -k: Nat, -us: +List<A>, -x: A, -y: +List<A>, -ls: +List<+List<A>>,
  s: In(A, x, us) & In(+List<A>, y, ls), rest: In(+List<A>, y, ls) -> Within(A, y, k, us)) ->
    In(A, x, us) & Within(A, y, k, us):
  (m, r) = s
  (m, rest(r))

def lists_in(~A: Data, n: Nat, +us: +List<A>, -xs: +List<A>,
  m: In(+List<A>, xs, lists(~A, n, us))) -> Within(A, xs, n, us):
  match n:
    case 0n:
      match m:
        case Inl{e}:
          %e : Within(A, _, 0n, us)
          Unit{}
        case Inr{r}:
          match r:
    case 1n++k:
      match m:
        case Inl{e}:
          %e : Within(A, _, 1n+k, us)
          Unit{}
        case Inr{r}:
          lists_back(~A, k, us, xs, lists(~A, k, us),
            x => y => i => lists_tail(A, k, us, x, y, lists(~A, k, us),
              pairs_in(A, +List<A>, x, y, us, lists(~A, k, us), i),
              j => lists_in(~A, k, us, y, j)),
            map_in(~Unit, ~Both(A, +List<A>), ~(+List<A>), ~cons(~A), Unit{}, xs,
              pairs(A, +List<A>, us, lists(~A, k, us)), r))

# Exact search
# ------------

# A hit inside the domain D, or a refutation of all of D.
def answer(A: Data, D: A -> Type, f: A -> Bool) -> Type:
  (&x:A -> D(x) & {f(x) == True{} : Bool}) |
    (@x:A -> D(x) -> {f(x) == True{} : Bool} -> Empty)

def find_skip(-A: Data, -f: A -> Bool, -h: A, -t: +List<A>, no: {f(h) == False{} : Bool},
  rest: @x:A -> In(A, x, t) -> {f(x) == True{} : Bool} -> Empty,
  x: A, m: In(A, x, h <> t), yes: {f(x) == True{} : Bool}) -> Empty:
  match m:
    case Inl{e}:
      clash(f(x), %e : {f(_) == False{} : Bool}; no, yes)
    case Inr{r}:
      rest(x, r, yes)

def find_tail(-A: Data, -f: A -> Bool, -h: A, -t: +List<A>, no: {f(h) == False{} : Bool},
  rest: answer(A, x => In(A, x, t), f)) -> answer(A, x => In(A, x, h <> t), f):
  match rest:
    case Inl{hit}:
      (x, m, yes) = hit
      Inl{(x, Inr{m}, yes)}
    case Inr{none}:
      Inr{x => m => yes => find_skip(A, f, h, t, no, none, x, m, yes)}

# `more` runs only on a miss, so nothing after the first hit is tested.
def find_step(-A: Data, -f: A -> Bool, h: A, -t: +List<A>,
  test: {f(h) == True{} : Bool} | {f(h) == False{} : Bool},
  more: Unit -> answer(A, x => In(A, x, t), f)) -> answer(A, x => In(A, x, h <> t), f):
  match test:
    case Inl{yes}:
      Inl{(h, Inl{{==}}, yes)}
    case Inr{no}:
      find_tail(A, f, h, t, no, more(Unit{}))

law find:
  for ~Q: Data
  for ~A: Data
  for ~f: Q -> A -> Bool
  for +q: Q
  for xs: +List<A>
  answer(A, x => In(A, x, xs), x => f(q, x))

def find(Q, A, f, q, xs):
  match xs:
    case Nil{}:
      Inr{x => m => yes => m}
    case Con{+h, t}:
      find_step(A, x => f(q, x), h, t, cases(f(q, h)), u => find(~Q, ~A, ~f, q, t))

def join_none(-A: Data, -f: A -> Bool, xs: +List<A>, -ys: +List<A>,
  left: @x:A -> In(A, x, xs) -> {f(x) == True{} : Bool} -> Empty,
  right: @x:A -> In(A, x, ys) -> {f(x) == True{} : Bool} -> Empty,
  +x: A, m: In(A, x, xs) | In(A, x, ys), yes: {f(x) == True{} : Bool}) -> Empty:
  match m:
    case Inl{l}:
      left(x, l, yes)
    case Inr{r}:
      right(x, r, yes)

def join_right(-A: Data, -f: A -> Bool, +xs: +List<A>, -ys: +List<A>,
  left: @x:A -> In(A, x, xs) -> {f(x) == True{} : Bool} -> Empty,
  right: answer(A, x => In(A, x, ys), f)) ->
    answer(A, x => In(A, x, List.append(&2, A, xs, ys)), f):
  match right:
    case Inl{hit}:
      (x, m, yes) = hit
      Inl{(x, in_right(A, x, xs, ys, m), yes)}
    case Inr{none}:
      Inr{x => m => yes => join_none(A, f, xs, ys, left, none, x, in_append(A, x, xs, ys, m), yes)}

# Search xs, then ys only on a miss.
def join(-A: Data, -f: A -> Bool, +xs: +List<A>, -ys: +List<A>,
  left: answer(A, x => In(A, x, xs), f), more: Unit -> answer(A, x => In(A, x, ys), f)) ->
    answer(A, x => In(A, x, List.append(&2, A, xs, ys)), f):
  match left:
    case Inl{hit}:
      (x, m, yes) = hit
      Inl{(x, in_left(A, x, xs, ys, m), yes)}
    case Inr{none}:
      join_right(A, f, xs, ys, none, more(Unit{}))

def find_beside(~Q: Data, ~A: Data, ~B: Data, ~f: Q -> Both(A, B) -> Bool, +q: Q, +x: A,
  ys: +List<B>) -> answer(Both(A, B), p => In(Both(A, B), p, beside(A, B, x, ys)), p => f(q, p)):
  match ys:
    case Nil{}:
      Inr{p => m => yes => m}
    case Con{+h, t}:
      find_step(Both(A, B), p => f(q, p), (x, h), beside(A, B, x, t), cases(f(q, (x, h))),
        u => find_beside(~Q, ~A, ~B, ~f, q, x, t))

# Same domain as find over pairs(xs, ys), one row at a time.
law find_pairs:
  for ~Q: Data
  for ~A: Data
  for ~B: Data
  for ~f: Q -> Both(A, B) -> Bool
  for +q: Q
  for xs: +List<A>
  for +ys: +List<B>
  answer(Both(A, B), p => In(Both(A, B), p, pairs(A, B, xs, ys)), p => f(q, p))

def find_pairs(Q, A, B, f, q, xs, ys):
  match xs:
    case Nil{}:
      Inr{p => m => yes => m}
    case Con{+h, t}:
      join(Both(A, B), p => f(q, p), beside(A, B, h, ys), pairs(A, B, t, ys),
        find_beside(~Q, ~A, ~B, ~f, q, h, ys),
        u => find_pairs(~Q, ~A, ~B, ~f, q, t, ys))

# Search over bounded lists
# -------------------------

# Depth first over prefixes, held reversed. By definition
# rejoin(w <> rev, xs) = rejoin(rev, w <> xs), so no append lemma is needed.
def rejoin(-A: Data, rev: +List<A>, xs: +List<A>) -> +List<A>:
  match rev:
    case Nil{}:
      xs
    case Con{h, t}:
      rejoin(A, t, h <> xs)

# Nonempty lists of length <= n over us whose head is in ws.
def Branch(A: Data, xs: +List<A>, n: Nat, us: +List<A>, ws: +List<A>) -> Type:
  match xs:
    case Nil{}:
      Empty
    case Con{h, t}:
      match n:
        case 0n:
          Empty
        case 1n+k:
          In(A, h, ws) & Within(A, t, k, us)

def branch_within(-A: Data, xs: +List<A>, n: Nat, -us: +List<A>, b: Branch(A, xs, n, us, us)) ->
    Within(A, xs, n, us):
  match xs:
    case Nil{}:
      Unit{}
    case Con{h, t}:
      match n:
        case 0n:
          b
        case 1n+k:
          b

def within_branch(-A: Data, -h: A, -t: +List<A>, n: Nat, -us: +List<A>,
  w: Within(A, h <> t, n, us)) -> Branch(A, h <> t, n, us, us):
  match n:
    case 0n:
      w
    case 1n+k:
      w

def widen(-A: Data, xs: +List<A>, -k: Nat, -us: +List<A>, -w: A, -ws: +List<A>,
  b: Branch(A, xs, 1n+k, us, ws)) -> Branch(A, xs, 1n+k, us, w <> ws):
  match xs:
    case Nil{}:
      b
    case Con{h, t}:
      (m, r) = b
      (Inr{m}, r)

# The refuted head w: either w alone or a longer list.
def deep_none(-A: Data, ys: +List<A>, k: Nat, -us: +List<A>, -w: A, -g: +List<A> -> Bool,
  no: {g([w]) == False{} : Bool},
  deep: @ys:+List<A> -> Branch(A, ys, k, us, us) -> {g(w <> ys) == True{} : Bool} -> Empty,
  r: Within(A, ys, k, us), yes: {g(w <> ys) == True{} : Bool}) -> Empty:
  match ys:
    case Nil{}:
      clash(g([w]), no, yes)
    case Con{+h, +t}:
      deep(h <> t, within_branch(A, h, t, k, us, r), yes)

def head_none(-A: Data, -h: A, t: +List<A>, k: Nat, -us: +List<A>, -w: A, -ws: +List<A>,
  -g: +List<A> -> Bool, no: {g([w]) == False{} : Bool},
  deep: @ys:+List<A> -> Branch(A, ys, k, us, us) -> {g(w <> ys) == True{} : Bool} -> Empty,
  wide: Branch(A, h <> t, 1n+k, us, ws) -> {g(h <> t) == True{} : Bool} -> Empty,
  m: In(A, h, w <> ws), r: Within(A, t, k, us), yes: {g(h <> t) == True{} : Bool}) -> Empty:
  match m:
    case Inl{e}:
      deep_none(A, t, k, us, w, g, no, deep, r,
        %Equal.sym(A, w, h, e) : {g(_ <> t) == True{} : Bool}; yes)
    case Inr{l}:
      wide((l, r), yes)

def grow_none(-A: Data, xs: +List<A>, k: Nat, -us: +List<A>, -w: A, -ws: +List<A>,
  -g: +List<A> -> Bool, no: {g([w]) == False{} : Bool},
  deep: @ys:+List<A> -> Branch(A, ys, k, us, us) -> {g(w <> ys) == True{} : Bool} -> Empty,
  wide: @xs:+List<A> -> Branch(A, xs, 1n+k, us, ws) -> {g(xs) == True{} : Bool} -> Empty,
  b: Branch(A, xs, 1n+k, us, w <> ws), yes: {g(xs) == True{} : Bool}) -> Empty:
  match xs:
    case Nil{}:
      b
    case Con{+h, +t}:
      (m, r) = b
      head_none(A, h, t, k, us, w, ws, g, no, deep, wide(h <> t), m, r, yes)

def grow_wide(-A: Data, k: Nat, -us: +List<A>, -w: A, -ws: +List<A>, -g: +List<A> -> Bool,
  no: {g([w]) == False{} : Bool},
  deep: @ys:+List<A> -> Branch(A, ys, k, us, us) -> {g(w <> ys) == True{} : Bool} -> Empty,
  wide: answer(+List<A>, xs => Branch(A, xs, 1n+k, us, ws), g)) ->
    answer(+List<A>, xs => Branch(A, xs, 1n+k, us, w <> ws), g):
  match wide:
    case Inl{hit}:
      (+xs, b, yes) = hit
      Inl{(xs, widen(A, xs, k, us, w, ws, b), yes)}
    case Inr{none}:
      Inr{xs => b => yes => grow_none(A, xs, k, us, w, ws, g, no, deep, none, b, yes)}

def grow_deep(-A: Data, +k: Nat, -us: +List<A>, +w: A, -ws: +List<A>, -g: +List<A> -> Bool,
  no: {g([w]) == False{} : Bool},
  deep: answer(+List<A>, ys => Branch(A, ys, k, us, us), ys => g(w <> ys)),
  wide: Unit -> answer(+List<A>, xs => Branch(A, xs, 1n+k, us, ws), g)) ->
    answer(+List<A>, xs => Branch(A, xs, 1n+k, us, w <> ws), g):
  match deep:
    case Inl{hit}:
      (+ys, b, yes) = hit
      Inl{(w <> ys, (Inl{{==}}, branch_within(A, ys, k, us, b)), yes)}
    case Inr{none}:
      grow_wide(A, k, us, w, ws, g, no, none, wide(Unit{}))

def grow_step(-A: Data, +k: Nat, -us: +List<A>, +w: A, -ws: +List<A>, -g: +List<A> -> Bool,
  test: {g([w]) == True{} : Bool} | {g([w]) == False{} : Bool},
  deep: Unit -> answer(+List<A>, ys => Branch(A, ys, k, us, us), ys => g(w <> ys)),
  wide: Unit -> answer(+List<A>, xs => Branch(A, xs, 1n+k, us, ws), g)) ->
    answer(+List<A>, xs => Branch(A, xs, 1n+k, us, w <> ws), g):
  match test:
    case Inl{yes}:
      Inl{([w], (Inl{{==}}, Unit{}), yes)}
    case Inr{no}:
      grow_deep(A, k, us, w, ws, g, no, deep(Unit{}), wide)

def no_branch(-A: Data, xs: +List<A>, -us: +List<A>, -ws: +List<A>,
  b: Branch(A, xs, 0n, us, ws)) -> Empty:
  match xs:
    case Nil{}:
      b
    case Con{h, t}:
      b

def no_head(-A: Data, xs: +List<A>, -k: Nat, -us: +List<A>,
  b: Branch(A, xs, 1n+k, us, Nil{})) -> Empty:
  match xs:
    case Nil{}:
      b
    case Con{h, t}:
      (m, r) = b
      m

def grow(~Q: Data, ~A: Data, ~f: Q -> +List<A> -> Bool, n: Nat, ws: +List<A>, +q: Q,
  +us: +List<A>, +rev: +List<A>) ->
    answer(+List<A>, xs => Branch(A, xs, n, us, ws), xs => f(q, rejoin(A, rev, xs))):
  match n:
    case 0n:
      Inr{xs => b => yes => no_branch(A, xs, us, ws, b)}
    case 1n++k:
      match ws:
        case Nil{}:
          Inr{xs => b => yes => no_head(A, xs, k, us, b)}
        case Con{+w, t}:
          grow_step(A, k, us, w, t, xs => f(q, rejoin(A, rev, xs)),
            cases(f(q, rejoin(A, rev, [w]))),
            u => grow(~Q, ~A, ~f, k, us, q, us, w <> rev),
            u => grow(~Q, ~A, ~f, 1n+k, t, q, us, rev))

def root_none(-A: Data, xs: +List<A>, n: Nat, -us: +List<A>, -g: +List<A> -> Bool,
  no: {g(Nil{}) == False{} : Bool},
  rest: @xs:+List<A> -> Branch(A, xs, n, us, us) -> {g(xs) == True{} : Bool} -> Empty,
  w: Within(A, xs, n, us), yes: {g(xs) == True{} : Bool}) -> Empty:
  match xs:
    case Nil{}:
      clash(g(Nil{}), no, yes)
    case Con{+h, +t}:
      rest(h <> t, within_branch(A, h, t, n, us, w), yes)

def root_rest(-A: Data, +n: Nat, -us: +List<A>, -g: +List<A> -> Bool,
  no: {g(Nil{}) == False{} : Bool},
  rest: answer(+List<A>, xs => Branch(A, xs, n, us, us), g)) ->
    answer(+List<A>, xs => Within(A, xs, n, us), g):
  match rest:
    case Inl{hit}:
      (+xs, b, yes) = hit
      Inl{(xs, branch_within(A, xs, n, us, b), yes)}
    case Inr{none}:
      Inr{xs => w => yes => root_none(A, xs, n, us, g, no, none, w, yes)}

def root(-A: Data, +n: Nat, -us: +List<A>, -g: +List<A> -> Bool,
  test: {g(Nil{}) == True{} : Bool} | {g(Nil{}) == False{} : Bool},
  more: Unit -> answer(+List<A>, xs => Branch(A, xs, n, us, us), g)) ->
    answer(+List<A>, xs => Within(A, xs, n, us), g):
  match test:
    case Inl{yes}:
      Inl{(Nil{}, Unit{}, yes)}
    case Inr{no}:
      root_rest(A, n, us, g, no, more(Unit{}))

# Every list of length <= n over us, without building the enumeration.
law find_lists:
  for ~Q: Data
  for ~A: Data
  for ~f: Q -> +List<A> -> Bool
  for +q: Q
  for +n: Nat
  for +us: +List<A>
  answer(+List<A>, xs => Within(A, xs, n, us), xs => f(q, xs))

def find_lists(Q, A, f, q, n, us):
  root(A, n, us, xs => f(q, xs), cases(f(q, Nil{})),
    u => grow(~Q, ~A, ~f, n, us, q, us, Nil{}))

# Decisions
# ---------

def miss(-A: Data, -D: A -> Type, -f: A -> Bool, x: A,
  none: @x:A -> D(x) -> {f(x) == True{} : Bool} -> Empty,
  ok: D(x) & {f(x) == True{} : Bool}) -> Empty:
  (d, yes) = ok
  none(x, d, yes)

def rival(-A: Data, -D: A -> Type, -f: A -> Bool, -P: A -> Type,
  complete: @x:A -> P(x) -> D(x) & {f(x) == True{} : Bool},
  none: @x:A -> D(x) -> {f(x) == True{} : Bool} -> Empty, +x: A, p: P(x)) -> Empty:
  miss(A, D, f, x, none, complete(x, p))

def refute(-A: Data, -D: A -> Type, -f: A -> Bool, -P: A -> Type,
  complete: @x:A -> P(x) -> D(x) & {f(x) == True{} : Bool},
  none: @x:A -> D(x) -> {f(x) == True{} : Bool} -> Empty, solution: &x:A -> P(x)) -> Empty:
  (x, p) = solution
  rival(A, D, f, P, complete, none, x, p)

def accept(-A: Data, -f: A -> Bool, -P: A -> Type,
  -D: A -> Type, sound: @x:A -> D(x) -> {f(x) == True{} : Bool} -> P(x),
  +x: A, m: D(x), yes: {f(x) == True{} : Bool}) -> &x:A -> P(x):
  (x, sound(x, m, yes))

# From a Bool answer to a decision of P. The domain contains every solution,
# so a miss there refutes P everywhere. P(x) may be affine, so `complete`
# gives both facts at once; `both` builds it from two when P(x) is Data.
def lift(-A: Data, -D: A -> Type, -f: A -> Bool, -P: A -> Type,
  sound: @x:A -> D(x) -> {f(x) == True{} : Bool} -> P(x),
  complete: @x:A -> P(x) -> D(x) & {f(x) == True{} : Bool},
  found: answer(A, D, f)) -> G.decide(&x:A -> P(x)):
  match found:
    case Inl{hit}:
      (x, m, yes) = hit
      Inl{accept(A, f, P, D, sound, x, m, yes)}
    case Inr{none}:
      Inr{s => refute(A, D, f, P, complete, none, s)}

def both(-A: Data, -D: A -> Type, -f: A -> Bool, -P: A -> Data,
  inside: @x:A -> P(x) -> D(x), exact: @x:A -> P(x) -> {f(x) == True{} : Bool},
  +x: A, +p: P(x)) -> D(x) & {f(x) == True{} : Bool}:
  (inside(x, p), exact(x, p))

law decide:
  for ~Q: Data
  for ~A: Data
  for ~f: Q -> A -> Bool
  for -P: A -> Type
  for +q: Q
  for xs: +List<A>
  for sound: @x:A -> In(A, x, xs) -> {f(q, x) == True{} : Bool} -> P(x)
  for complete: @x:A -> P(x) -> In(A, x, xs) & {f(q, x) == True{} : Bool}
  G.decide(&x:A -> P(x))

def decide(Q, A, f, P, q, xs, sound, complete):
  lift(A, x => In(A, x, xs), x => f(q, x), P, sound, complete, find(~Q, ~A, ~f, q, xs))

law decide_lists:
  for ~Q: Data
  for ~A: Data
  for ~f: Q -> +List<A> -> Bool
  for -P: +List<A> -> Type
  for +q: Q
  for +n: Nat
  for +us: +List<A>
  for sound: @xs:+List<A> -> Within(A, xs, n, us) -> {f(q, xs) == True{} : Bool} -> P(xs)
  for complete: @xs:+List<A> -> P(xs) -> Within(A, xs, n, us) & {f(q, xs) == True{} : Bool}
  G.decide(&xs:+List<A> -> P(xs))

def decide_lists(Q, A, f, P, q, n, us, sound, complete):
  lift(+List<A>, xs => Within(A, xs, n, us), xs => f(q, xs), P, sound, complete,
    find_lists(~Q, ~A, ~f, q, n, us))
