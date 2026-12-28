import Base
import ../../Generate.bend as G
import ../../Optimize.bend as Opt
import ../../model/Arith.bend as A
import ../../model/Finite.bend as F
import ../../model/Lift.bend as Lift

# A toy format: one byte, one strip. Mirror decodes but encode cannot write
# it, so only its normal form Big reaches the output. Loose is never valid.
type Strip is Data:
  Small{}
  Big{}
  Mirror{}
  Loose{}

def code(b: Nat) -> Maybe<&2, Strip>:
  match b:
    case 0n:
      Some{Small{}}
    case 1n+c:
      match c:
        case 0n:
          Some{Big{}}
        case 1n+d:
          match d:
            case 0n:
              Some{Mirror{}}
            case 1n+e:
              match e:
                case 0n:
                  Some{Loose{}}
                case 1n+f:
                  None{}

def decode(x: +List<U32>) -> Maybe<&2, Strip>:
  match x:
    case Nil{}:
      None{}
    case Con{b, t}:
      match t:
        case Nil{}:
          code(U32.to_nat(b))
        case Con{c, u}:
          None{}

def encode(l: Strip) -> +List<U32>:
  match l:
    case Small{}:
      [0]
    case Big{}:
      [1]
    case Mirror{}:
      []
    case Loose{}:
      [3]

def fits(l: Strip) -> Bool:
  match l:
    case Small{}:
      True{}
    case Big{}:
      True{}
    case Mirror{}:
      False{}
    case Loose{}:
      True{}

def round(l: Strip, fit: {fits(l) == True{} : Bool}) ->
    {decode(encode(l)) == Some{l} : Maybe<&2, Strip>}:
  match l:
    case Small{}:
      {==}
    case Big{}:
      {==}
    case Mirror{}:
      Empty.absurd({None{} == Some{Mirror{}} : Maybe<&2, Strip>}, A.false_true(fit))
    case Loose{}:
      {==}

def valid(l: Strip) -> Bool:
  match l:
    case Small{}:
      True{}
    case Big{}:
      True{}
    case Mirror{}:
      True{}
    case Loose{}:
      False{}

def rate(l: Strip) -> Nat:
  match l:
    case Small{}:
      1n
    case Big{}:
      3n
    case Mirror{}:
      3n
    case Loose{}:
      9n

def width(l: Strip) -> Nat:
  match l:
    case Small{}:
      1n
    case Big{}:
      2n
    case Mirror{}:
      2n
    case Loose{}:
      1n

def height(l: Strip) -> Nat:
  1n

def items(l: Strip) -> Nat:
  match l:
    case Small{}:
      5n
    case Big{}:
      3n
    case Mirror{}:
      3n
    case Loose{}:
      0n

# n copies together make at least r.
def runs(r: Nat, l: Strip, n: Nat) -> Type:
  {Nat.is_le(r, Nat.mul(n, rate(l))) == True{} : Bool}

def norm(l: Strip) -> Strip:
  match l:
    case Small{}:
      Small{}
    case Big{}:
      Big{}
    case Mirror{}:
      Big{}
    case Loose{}:
      Loose{}

def normal(l: Strip) -> Bool:
  match l:
    case Small{}:
      True{}
    case Big{}:
      True{}
    case Mirror{}:
      False{}
    case Loose{}:
      False{}

def is_normal(l: Strip, ok: {valid(l) == True{} : Bool}) -> {normal(norm(l)) == True{} : Bool}:
  match l:
    case Small{}:
      {==}
    case Big{}:
      {==}
    case Mirror{}:
      {==}
    case Loose{}:
      ok

def norm_fits(l: Strip, ok: {valid(l) == True{} : Bool}) -> {fits(norm(l)) == True{} : Bool}:
  match l:
    case Small{}:
      {==}
    case Big{}:
      {==}
    case Mirror{}:
      {==}
    case Loose{}:
      {==}

def keep_valid(l: Strip, ok: {valid(l) == True{} : Bool}) -> {valid(norm(l)) == True{} : Bool}:
  match l:
    case Small{}:
      {==}
    case Big{}:
      {==}
    case Mirror{}:
      {==}
    case Loose{}:
      ok

def keep_runs(l: Strip, -r: Nat, -n: Nat, works: runs(r, l, n)) -> runs(r, norm(l), n):
  match l:
    case Small{}:
      works
    case Big{}:
      works
    case Mirror{}:
      works
    case Loose{}:
      works

def keep_w(l: Strip) -> {width(norm(l)) == width(l) : Nat}:
  match l:
    case Small{}:
      {==}
    case Big{}:
      {==}
    case Mirror{}:
      {==}
    case Loose{}:
      {==}

def keep_items(l: Strip) -> {items(norm(l)) == items(l) : Nat}:
  match l:
    case Small{}:
      {==}
    case Big{}:
      {==}
    case Mirror{}:
      {==}
    case Loose{}:
      {==}

def per_tile(l: Strip, ok: {valid(l) == True{} : Bool}) ->
    {Nat.is_le(items(l), Nat.mul(5n, Nat.mul(width(l), height(l)))) == True{} : Bool}:
  match l:
    case Small{}:
      {==}
    case Big{}:
      {==}
    case Mirror{}:
      {==}
    case Loose{}:
      {==}

def tile(l: Strip) -> {Nat.is_lt(0n, Nat.mul(width(l), height(l))) == True{} : Bool}:
  match l:
    case Small{}:
      {==}
    case Big{}:
      {==}
    case Mirror{}:
      {==}
    case Loose{}:
      {==}

# The search: the strips Small and Big, at the cell's area and copy count.
# -----------------------------------------------------------------------

def Score() -> Data:
  F.Both(Nat, F.Both(Nat, F.Both(Nat, Nat)))

def sizes(+a: Nat, +n: Nat, +c: Nat, +l: Strip) -> Bool:
  Bool.and(Nat.is_eq(a, Nat.mul(width(l), height(l))), Nat.is_eq(c, Nat.mul(n, items(l))))

def works(+r: Nat, +a: Nat, +n: Nat, +c: Nat, +l: Strip) -> Bool:
  Bool.and(Nat.is_lt(0n, n), Bool.and(normal(l), Bool.and(valid(l),
    Bool.and(Nat.is_le(r, Nat.mul(n, rate(l))), sizes(a, n, c, l)))))

def test(q: Score, l: Strip) -> Bool:
  (r, s) = q
  (a, t) = s
  (n, c) = t
  works(r, a, n, c, l)

def Wanted(-r: Nat, -a: Nat, -n: Nat, -c: Nat) -> Type:
  Lift.found(Strip, Nat, normal, valid, runs, width, height, items, r, a, n, c)

def use(-P: Type, -Q: Type, -C: Type, both: P & Q, then: P -> Q -> C) -> C:
  (p, q) = both
  then(p, q)

def split(a: Bool, -b: Bool, -C: Type, e: {Bool.and(a, b) == True{} : Bool},
  then: {a == True{} : Bool} -> {b == True{} : Bool} -> C) -> C:
  use({a == True{} : Bool}, {b == True{} : Bool}, C, F.and_elim(a, b, e), then)

def read_sizes(+a: Nat, +n: Nat, +c: Nat, +l: Strip, e: {sizes(a, n, c, l) == True{} : Bool}) ->
    {a == Nat.mul(width(l), height(l)) : Nat} & {c == Nat.mul(n, items(l)) : Nat}:
  split(Nat.is_eq(a, Nat.mul(width(l), height(l))), Nat.is_eq(c, Nat.mul(n, items(l))),
    {a == Nat.mul(width(l), height(l)) : Nat} & {c == Nat.mul(n, items(l)) : Nat}, e,
    x => y => (A.eq_of_is_eq(a, Nat.mul(width(l), height(l)), x),
      A.eq_of_is_eq(c, Nat.mul(n, items(l)), y)))

def sound(+r: Nat, +a: Nat, +n: Nat, +c: Nat, +l: Strip,
  e: {works(r, a, n, c, l) == True{} : Bool}) -> Wanted(r, a, n, c):
  split(Nat.is_lt(0n, n), Bool.and(normal(l), Bool.and(valid(l),
    Bool.and(Nat.is_le(r, Nat.mul(n, rate(l))), sizes(a, n, c, l)))), Wanted(r, a, n, c), e, pos => e1 =>
  split(normal(l), Bool.and(valid(l),
    Bool.and(Nat.is_le(r, Nat.mul(n, rate(l))), sizes(a, n, c, l))), Wanted(r, a, n, c), e1, in => e2 =>
  split(valid(l), Bool.and(Nat.is_le(r, Nat.mul(n, rate(l))), sizes(a, n, c, l)),
    Wanted(r, a, n, c), e2, ok => e3 =>
  split(Nat.is_le(r, Nat.mul(n, rate(l))), sizes(a, n, c, l), Wanted(r, a, n, c), e3, enough => e4 =>
    (l, in, pos, ok, enough, read_sizes(a, n, c, l, e4))))))

def exact(+r: Nat, +a: Nat, +n: Nat, +c: Nat, +l: Strip, in: {normal(l) == True{} : Bool},
  pos: {Nat.is_lt(0n, n) == True{} : Bool}, ok: {valid(l) == True{} : Bool}, enough: runs(r, l, n),
  area: {a == Nat.mul(width(l), height(l)) : Nat}, cost: {c == Nat.mul(n, items(l)) : Nat}) ->
    {works(r, a, n, c, l) == True{} : Bool}:
  F.and_intro(Nat.is_lt(0n, n), Bool.and(normal(l), Bool.and(valid(l),
    Bool.and(Nat.is_le(r, Nat.mul(n, rate(l))), sizes(a, n, c, l)))), pos,
  F.and_intro(normal(l), Bool.and(valid(l),
    Bool.and(Nat.is_le(r, Nat.mul(n, rate(l))), sizes(a, n, c, l))), in,
  F.and_intro(valid(l), Bool.and(Nat.is_le(r, Nat.mul(n, rate(l))), sizes(a, n, c, l)), ok,
  F.and_intro(Nat.is_le(r, Nat.mul(n, rate(l))), sizes(a, n, c, l), enough,
  F.and_intro(Nat.is_eq(a, Nat.mul(width(l), height(l))), Nat.is_eq(c, Nat.mul(n, items(l))),
    A.is_eq_of_eq(a, Nat.mul(width(l), height(l)), area),
    A.is_eq_of_eq(c, Nat.mul(n, items(l)), cost))))))

def listed(l: Strip, in: {normal(l) == True{} : Bool}) -> F.In(Strip, l, [Small{}, Big{}]):
  match l:
    case Small{}:
      Inl{{==}}
    case Big{}:
      Inr{Inl{{==}}}
    case Mirror{}:
      Empty.absurd(F.In(Strip, Mirror{}, [Small{}, Big{}]), A.false_true(in))
    case Loose{}:
      Empty.absurd(F.In(Strip, Loose{}, [Small{}, Big{}]), A.false_true(in))

def Answer(+r: Nat, +a: Nat, +n: Nat, +c: Nat) -> Type:
  F.answer(Strip, l => F.In(Strip, l, [Small{}, Big{}]), l => test((r, (a, (n, c))), l))

def miss_one(+r: Nat, +a: Nat, +n: Nat, +c: Nat,
  none: @l:Strip -> F.In(Strip, l, [Small{}, Big{}]) ->
    {test((r, (a, (n, c))), l) == True{} : Bool} -> Empty,
  +l: Strip, +in: {normal(l) == True{} : Bool}, pos: {Nat.is_lt(0n, n) == True{} : Bool},
  ok: {valid(l) == True{} : Bool}, enough: runs(r, l, n),
  area: {a == Nat.mul(width(l), height(l)) : Nat},
  cost: {c == Nat.mul(n, items(l)) : Nat}) -> Empty:
  none(l, listed(l, in), exact(r, a, n, c, l, in, pos, ok, enough, area, cost))

def miss(+r: Nat, +a: Nat, +n: Nat, +c: Nat,
  none: @l:Strip -> F.In(Strip, l, [Small{}, Big{}]) ->
    {test((r, (a, (n, c))), l) == True{} : Bool} -> Empty,
  e: Wanted(r, a, n, c)) -> Empty:
  (l, in, pos, ok, enough, area, cost) = e
  miss_one(r, a, n, c, none, l, in, pos, ok, enough, area, cost)

def turn(+r: Nat, +a: Nat, +n: Nat, +c: Nat, answer: Answer(r, a, n, c)) -> G.decide(Wanted(r, a, n, c)):
  match answer:
    case Inl{h}:
      (l, m, yes) = h
      Inl{sound(r, a, n, c, l, yes)}
    case Inr{none}:
      Inr{e => miss(r, a, n, c, none, e)}

def search(+r: Nat, +a: Nat, +n: Nat, +c: Nat) -> G.decide(Wanted(r, a, n, c)):
  turn(r, a, n, c, F.find(~Score, ~Strip, ~test, (r, (a, (n, c))), [Small{}, Big{}]))

# End to end
# ----------

def Best(+r: Nat) -> Type:
  Opt.result(Nat, r, x => Lift.placed(Strip, decode, valid, x),
    r => x => n => Lift.serves(Strip, Nat, decode, runs, r, x, n),
    x => Lift.tally(Strip, decode, width, 0n, x), x => Lift.tally(Strip, decode, height, 0n, x),
    x => Lift.tally(Strip, decode, items, 0n, x))

# r is a runtime input: every request below runs this one program. The seed is
# count copies of a strip of area tiles, costing cost in all.
def best(+r: Nat, +area: Nat, +count: Nat, +cost: Nat, positive: {Nat.is_lt(0n, area) == True{} : Bool},
  start: Lift.possible(Strip, Nat, valid, runs, width, height, items, r, area, count, cost)) -> Best(r):
  Lift.generate(~Strip, ~Nat, ~decode, ~encode, ~fits, ~round, ~valid, ~runs, ~width, ~height,
    ~items, ~norm, ~normal, ~is_normal, ~norm_fits, ~keep_valid,
    ~(r => l => n => ok => works => keep_runs(l, r, n, works)), ~(l => ok => keep_w(l)),
    ~(l => ok => {==}), ~(l => ok => keep_items(l)), ~5n, ~per_tile,
    ~(+r => +a => +n => +c => search(r, a, n, c)), r, area, count, cost, positive, start)

def output(-r: Nat, result: Best(r), x: +List<U32>, n: Nat) -> Type:
  (y, m, proof) = result
  {y == x : +List<U32>} & {m == n : Nat}

# One Big strip (score 2) beats three Small ones, and also two (score 2.4),
# though two Small ones cover the same two tiles.
def improves() -> output(2n, best(2n, 1n, 3n, 15n, {==}, (Small{}, {==}, {==}, {==}, {==}, {==})), [1], 1n):
  ({==}, {==})

# The seed may be a layout that encode cannot write.
def mirrored() -> output(2n, best(2n, 2n, 2n, 6n, {==}, (Mirror{}, {==}, {==}, {==}, {==}, {==})), [1], 1n):
  ({==}, {==})

# Another request, same program: here one Small strip is enough.
def smaller() -> output(1n, best(1n, 2n, 1n, 3n, {==}, (Big{}, {==}, {==}, {==}, {==}, {==})), [0], 1n):
  ({==}, {==})

# When one print cannot do it, the answer is two copies of the Big strip.
def copies() -> output(4n, best(4n, 2n, 2n, 6n, {==}, (Mirror{}, {==}, {==}, {==}, {==}, {==})), [1], 2n):
  ({==}, {==})

# Loose would win on every count but is not valid; [9] is not a layout.
def loose(legal: Opt.legal(x => Lift.placed(Strip, decode, valid, x), x => 1n, x => 1n, [3])) -> Empty:
  (ok, some) = legal
  A.false_true(ok)

def unreadable(legal: Opt.legal(x => Lift.placed(Strip, decode, valid, x), x => 1n, x => 1n, [9])) -> Empty:
  Lift.undecodable(Strip, decode, valid, x => 1n, x => 1n, [9], {==}, legal)

# A broken codec: it claims Mirror fits, but encode still drops it. No proof
# of the round trip exists, so Lift.generate cannot be given this codec.
def is_some(m: Maybe<&2, Strip>) -> Type:
  match m:
    case None{}:
      Empty
    case Some{l}:
      Unit

def broken(claim: @l:Strip -> {True{} == True{} : Bool} ->
    {decode(encode(l)) == Some{l} : Maybe<&2, Strip>}) -> Empty:
  %Equal.sym(Maybe<&2, Strip>, None{}, Some{Mirror{}}, claim(Mirror{}, {==})) : is_some(_)
  Unit{}
