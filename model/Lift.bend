import Base
import ../Inventory.bend as I
import ../Optimize.bend as Opt
import ../Generate.bend as G
import ../Ceiling.bend as Ceiling
import ../PROOF.bend as Proof
import ../LAWS.bend as Laws
import ./Arith.bend as A

# Laws.generate judges byte strings; a search works on decoded layouts.
# This file translates between the two for any layout type L and codec.

# The byte-level model
# --------------------

def holds(-L: Data, P: L -> Type, m: Maybe<&2, L>) -> Type:
  match m:
    case None{}:
      Empty
    case Some{l}:
      P(l)

def measure(-L: Data, f: L -> Nat, junk: Nat, m: Maybe<&2, L>) -> Nat:
  match m:
    case None{}:
      junk
    case Some{l}:
      f(l)

def placed(-L: Data, decode: +List<U32> -> Maybe<&2, L>, -valid: L -> Bool, x: +List<U32>) -> Type:
  holds(L, l => {valid(l) == True{} : Bool}, decode(x))

def serves(-L: Data, -R: Data, decode: +List<U32> -> Maybe<&2, L>, runs: R -> L -> Nat -> Type,
  r: R, x: +List<U32>, n: Nat) -> Type:
  holds(L, l => runs(r, l, n), decode(x))

# Width, height or items of the decoded layout; `junk` if there is none.
def tally(-L: Data, decode: +List<U32> -> Maybe<&2, L>, f: L -> Nat, junk: Nat, x: +List<U32>) -> Nat:
  measure(L, f, junk, decode(x))

def model(-L: Data, -R: Data, -decode: +List<U32> -> Maybe<&2, L>, -valid: L -> Bool,
  -runs: R -> L -> Nat -> Type, -w: L -> Nat, -h: L -> Nat, -items: L -> Nat, -junk: Nat,
  -r: R, -a: Nat, -n: Nat, -c: Nat) -> Type:
  Opt.feasible(R, r, x => placed(L, decode, valid, x),
    r => x => n => serves(L, R, decode, runs, r, x, n),
    x => tally(L, decode, w, junk, x), x => tally(L, decode, h, junk, x),
    x => tally(L, decode, items, junk, x), a, n, c)

# The score that Laws.generate minimizes. Undecodable bytes measure zero.
def bytes(-L: Data, -R: Data, -decode: +List<U32> -> Maybe<&2, L>, -valid: L -> Bool,
  -runs: R -> L -> Nat -> Type, -w: L -> Nat, -h: L -> Nat, -items: L -> Nat,
  -r: R, -a: Nat, -n: Nat, -c: Nat) -> Type:
  model(L, R, decode, valid, runs, w, h, items, 0n, r, a, n, c)

# What model says about one byte string, given its decoding.
def facts(-L: Data, -R: Data, -valid: L -> Bool, -runs: R -> L -> Nat -> Type,
  -w: L -> Nat, -h: L -> Nat, -items: L -> Nat, -junk: Nat, -r: R,
  -m: Maybe<&2, L>, -n: Nat, -a: Nat, -c: Nat) -> Type:
  {Nat.is_lt(0n, n) == True{} : Bool} &
  (holds(L, l => {valid(l) == True{} : Bool}, m) &
    {Nat.is_lt(0n, Nat.mul(measure(L, w, junk, m), measure(L, h, junk, m))) == True{} : Bool}) &
  holds(L, l => runs(r, l, n), m) &
  {a == Nat.mul(measure(L, w, junk, m), measure(L, h, junk, m)) : Nat} &
  {c == Nat.mul(n, measure(L, items, junk, m)) : Nat}

# The layout-level statements
# ---------------------------

# n > 0 copies of the valid layout l, of a tiles each and costing c in all,
# meet the request.
def made(-L: Data, -R: Data, -valid: L -> Bool, -runs: R -> L -> Nat -> Type,
  -w: L -> Nat, -h: L -> Nat, -items: L -> Nat, -r: R, -l: L, -a: Nat, -n: Nat, -c: Nat) -> Type:
  {Nat.is_lt(0n, n) == True{} : Bool} & {valid(l) == True{} : Bool} & runs(r, l, n) &
  {a == Nat.mul(w(l), h(l)) : Nat} & {c == Nat.mul(n, items(l)) : Nat}

def possible(-L: Data, -R: Data, -valid: L -> Bool, -runs: R -> L -> Nat -> Type,
  -w: L -> Nat, -h: L -> Nat, -items: L -> Nat, -r: R, -a: Nat, -n: Nat, -c: Nat) -> Type:
  &l:L -> made(L, R, valid, runs, w, h, items, r, l, a, n, c)

# Only layouts accepted by `within`, such as fits or a normal form.
def found(-L: Data, -R: Data, -within: L -> Bool, -valid: L -> Bool, -runs: R -> L -> Nat -> Type,
  -w: L -> Nat, -h: L -> Nat, -items: L -> Nat, -r: R, -a: Nat, -n: Nat, -c: Nat) -> Type:
  &l:L -> {within(l) == True{} : Bool} & made(L, R, valid, runs, w, h, items, r, l, a, n, c)

# Undecodable bytes
# -----------------

def no_layout(-L: Data, -P: L -> Type, -m: Maybe<&2, L>, none: {m == None{} : Maybe<&2, L>},
  p: holds(L, P, m)) -> Empty:
  %none : holds(L, P, _)
  p

# They are never legal, whatever they measure.
law undecodable:
  for -L: Data
  for -decode: +List<U32> -> Maybe<&2, L>
  for -valid: L -> Bool
  for -w: +List<U32> -> Nat
  for -h: +List<U32> -> Nat
  for -x: +List<U32>
  for none: {decode(x) == None{} : Maybe<&2, L>}
  for legal: Opt.legal(y => placed(L, decode, valid, y), w, h, x)
  Empty

def undecodable(L, decode, valid, w, h, x, none, legal):
  (ok, nonempty) = legal
  no_layout(L, l => {valid(l) == True{} : Bool}, decode(x), none, ok)

def rejunk(-L: Data, -R: Data, -valid: L -> Bool, -runs: R -> L -> Nat -> Type,
  -w: L -> Nat, -h: L -> Nat, -items: L -> Nat, -j: Nat, -k: Nat, -r: R,
  m: Maybe<&2, L>, -n: Nat, -a: Nat, -c: Nat,
  e: facts(L, R, valid, runs, w, h, items, j, r, m, n, a, c)) ->
    facts(L, R, valid, runs, w, h, items, k, r, m, n, a, c):
  match m:
    case None{}:
      (pos, (ok, nonempty), works, area, cost) = e
      Empty.absurd(facts(L, R, valid, runs, w, h, items, k, r, None{}, n, a, c), ok)
    case Some{l}:
      e

# So the value chosen for them never changes which scores are feasible.
law junk:
  for -L: Data
  for -R: Data
  for decode: +List<U32> -> Maybe<&2, L>
  for -valid: L -> Bool
  for -runs: R -> L -> Nat -> Type
  for -w: L -> Nat
  for -h: L -> Nat
  for -items: L -> Nat
  for -j: Nat
  for -k: Nat
  for -r: R
  for -a: Nat
  for -n: Nat
  for -c: Nat
  for e: model(L, R, decode, valid, runs, w, h, items, j, r, a, n, c)
  model(L, R, decode, valid, runs, w, h, items, k, r, a, n, c)

def junk(L, R, decode, valid, runs, w, h, items, j, k, r, a, n, c, e):
  (+x, rest) = e
  (x, rejunk(L, R, valid, runs, w, h, items, j, k, r, decode(x), n, a, c, rest))

# Between bytes and layouts
# -------------------------

def reading(-L: Data, -R: Data, -valid: L -> Bool, -runs: R -> L -> Nat -> Type,
  -w: L -> Nat, -h: L -> Nat, -items: L -> Nat, -r: R,
  m: Maybe<&2, L>, -n: Nat, -a: Nat, -c: Nat,
  e: facts(L, R, valid, runs, w, h, items, 0n, r, m, n, a, c)) ->
    possible(L, R, valid, runs, w, h, items, r, a, n, c):
  match m:
    case None{}:
      (pos, (ok, nonempty), works, area, cost) = e
      Empty.absurd(possible(L, R, valid, runs, w, h, items, r, a, n, c), ok)
    case Some{l}:
      (pos, (ok, nonempty), works, area, cost) = e
      (l, pos, ok, works, area, cost)

# Needs nothing about encode: any byte string that works decodes to a layout.
law from_bytes:
  for -L: Data
  for -R: Data
  for decode: +List<U32> -> Maybe<&2, L>
  for -valid: L -> Bool
  for -runs: R -> L -> Nat -> Type
  for -w: L -> Nat
  for -h: L -> Nat
  for -items: L -> Nat
  for -r: R
  for -a: Nat
  for -n: Nat
  for -c: Nat
  for e: bytes(L, R, decode, valid, runs, w, h, items, r, a, n, c)
  possible(L, R, valid, runs, w, h, items, r, a, n, c)

def from_bytes(L, R, decode, valid, runs, w, h, items, r, a, n, c, e):
  (+x, rest) = e
  reading(L, R, valid, runs, w, h, items, r, decode(x), n, a, c, rest)

def nonempty(-a: Nat, +t: Nat, positive: {Nat.is_lt(0n, a) == True{} : Bool},
  area: {a == t : Nat}) -> {Nat.is_lt(0n, t) == True{} : Bool}:
  %area : {Nat.is_lt(0n, _) == True{} : Bool}
  positive

# Helpers that reuse a layout take it as a + parameter: the BendTT kernel
# rejects a + on the pattern variable when later types mention it.
def write(-L: Data, -R: Data, -decode: +List<U32> -> Maybe<&2, L>, encode: L -> +List<U32>,
  -fits: L -> Bool,
  round: @l:L -> {fits(l) == True{} : Bool} -> {decode(encode(l)) == Some{l} : Maybe<&2, L>},
  -valid: L -> Bool, -runs: R -> L -> Nat -> Type, w: L -> Nat, h: L -> Nat, -items: L -> Nat,
  -r: R, -a: Nat, -n: Nat, -c: Nat, positive: {Nat.is_lt(0n, a) == True{} : Bool}, +l: L,
  fit: {fits(l) == True{} : Bool},
  e: made(L, R, valid, runs, w, h, items, r, l, a, n, c)) ->
    bytes(L, R, decode, valid, runs, w, h, items, r, a, n, c):
  (pos, ok, works, +area, cost) = e
  (encode(l),
    %Equal.sym(Maybe<&2, L>, decode(encode(l)), Some{l}, round(l, fit)) :
      facts(L, R, valid, runs, w, h, items, 0n, r, _, n, a, c)
    (pos, (ok, nonempty(a, Nat.mul(w(l), h(l)), positive, area)), works, area, cost))

# Needs the round trip, and a positive area because empty rectangles are
# not legal schematics.
law to_bytes:
  for -L: Data
  for -R: Data
  for -decode: +List<U32> -> Maybe<&2, L>
  for encode: L -> +List<U32>
  for -fits: L -> Bool
  for round: @l:L -> {fits(l) == True{} : Bool} -> {decode(encode(l)) == Some{l} : Maybe<&2, L>}
  for -valid: L -> Bool
  for -runs: R -> L -> Nat -> Type
  for w: L -> Nat
  for h: L -> Nat
  for -items: L -> Nat
  for -r: R
  for -a: Nat
  for -n: Nat
  for -c: Nat
  for positive: {Nat.is_lt(0n, a) == True{} : Bool}
  for e: found(L, R, fits, valid, runs, w, h, items, r, a, n, c)
  bytes(L, R, decode, valid, runs, w, h, items, r, a, n, c)

def to_bytes(L, R, decode, encode, fits, round, valid, runs, w, h, items, r, a, n, c, positive, e):
  (l, fit, rest) = e
  write(L, R, decode, encode, fits, round, valid, runs, w, h, items, r, a, n, c, positive, l, fit, rest)

def flat(+t: Nat, some: {Nat.is_lt(0n, t) == True{} : Bool}, area: {0n == t : Nat}) -> Empty:
  A.false_true(
    %Equal.sym(Nat, 0n, t, area) : {Nat.is_lt(0n, _) == True{} : Bool}
    some)

def flat_one(-L: Data, w: L -> Nat, h: L -> Nat, +l: L,
  some: {Nat.is_lt(0n, Nat.mul(w(l), h(l))) == True{} : Bool},
  area: {0n == Nat.mul(w(l), h(l)) : Nat}) -> Empty:
  flat(Nat.mul(w(l), h(l)), some, area)

def flat_layout(-c: Nat, -L: Data, -R: Data, -valid: L -> Bool, -runs: R -> L -> Nat -> Type,
  w: L -> Nat, h: L -> Nat, -items: L -> Nat, -r: R, m: Maybe<&2, L>, -n: Nat,
  e: facts(L, R, valid, runs, w, h, items, 0n, r, m, n, 0n, c)) -> Empty:
  match m:
    case None{}:
      (pos, (ok, some), works, area, cost) = e
      ok
    case Some{l}:
      (pos, (ok, some), works, area, cost) = e
      flat_one(L, w, h, l, some, area)

def no_space(-n: Nat, -c: Nat, -L: Data, -R: Data, decode: +List<U32> -> Maybe<&2, L>, -valid: L -> Bool,
  -runs: R -> L -> Nat -> Type, w: L -> Nat, h: L -> Nat, -items: L -> Nat, -r: R,
  e: bytes(L, R, decode, valid, runs, w, h, items, r, 0n, n, c)) -> Empty:
  (+x, rest) = e
  flat_layout(c, L, R, valid, runs, w, h, items, r, decode(x), n, rest)

# Carry a decision of any layout-level claim Q over to bytes. Area zero is
# always refuted, so Q itself may ignore empty rectangles.
def settle(a: Nat, -n: Nat, -c: Nat, -L: Data, -R: Data, decode: +List<U32> -> Maybe<&2, L>,
  encode: L -> +List<U32>, -fits: L -> Bool,
  round: @l:L -> {fits(l) == True{} : Bool} -> {decode(encode(l)) == Some{l} : Maybe<&2, L>},
  -valid: L -> Bool, -runs: R -> L -> Nat -> Type, w: L -> Nat, h: L -> Nat, -items: L -> Nat,
  -r: R, -Q: Type,
  up: Q -> found(L, R, fits, valid, runs, w, h, items, r, a, n, c),
  down: possible(L, R, valid, runs, w, h, items, r, a, n, c) -> Q,
  answer: G.decide(Q)) -> G.decide(bytes(L, R, decode, valid, runs, w, h, items, r, a, n, c)):
  match a:
    case 0n:
      Inr{e => no_space(n, c, L, R, decode, valid, runs, w, h, items, r, e)}
    case 1n+k:
      match answer:
        case Inl{q}:
          Inl{to_bytes(L, R, decode, encode, fits, round, valid, runs, w, h, items, r, 1n+k, n, c, {==},
            up(q))}
        case Inr{no}:
          Inr{e => no(down(from_bytes(L, R, decode, valid, runs, w, h, items, r, 1n+k, n, c, e)))}

def fit_one(-L: Data, -R: Data, -fits: L -> Bool, -valid: L -> Bool, -runs: R -> L -> Nat -> Type,
  -w: L -> Nat, -h: L -> Nat, -items: L -> Nat, -r: R, -a: Nat, -n: Nat, -c: Nat,
  fit: @l:L -> {valid(l) == True{} : Bool} -> {fits(l) == True{} : Bool}, +l: L,
  e: made(L, R, valid, runs, w, h, items, r, l, a, n, c)) ->
    found(L, R, fits, valid, runs, w, h, items, r, a, n, c):
  (pos, +ok, works, area, cost) = e
  (l, fit(l, ok), pos, ok, works, area, cost)

def fitted(-L: Data, -R: Data, -fits: L -> Bool, -valid: L -> Bool, -runs: R -> L -> Nat -> Type,
  -w: L -> Nat, -h: L -> Nat, -items: L -> Nat, -r: R, -a: Nat, -n: Nat, -c: Nat,
  fit: @l:L -> {valid(l) == True{} : Bool} -> {fits(l) == True{} : Bool},
  e: possible(L, R, valid, runs, w, h, items, r, a, n, c)) ->
    found(L, R, fits, valid, runs, w, h, items, r, a, n, c):
  (l, rest) = e
  fit_one(L, R, fits, valid, runs, w, h, items, r, a, n, c, fit, l, rest)

# A decision over all valid layouts, when every valid layout fits the format.
law decide:
  for a: Nat
  for -n: Nat
  for -c: Nat
  for -L: Data
  for -R: Data
  for decode: +List<U32> -> Maybe<&2, L>
  for encode: L -> +List<U32>
  for -fits: L -> Bool
  for round: @l:L -> {fits(l) == True{} : Bool} -> {decode(encode(l)) == Some{l} : Maybe<&2, L>}
  for -valid: L -> Bool
  for fit: @l:L -> {valid(l) == True{} : Bool} -> {fits(l) == True{} : Bool}
  for -runs: R -> L -> Nat -> Type
  for w: L -> Nat
  for h: L -> Nat
  for -items: L -> Nat
  for -r: R
  for answer: G.decide(possible(L, R, valid, runs, w, h, items, r, a, n, c))
  G.decide(bytes(L, R, decode, valid, runs, w, h, items, r, a, n, c))

def decide(a, n, c, L, R, decode, encode, fits, round, valid, fit, runs, w, h, items, r, answer):
  settle(a, n, c, L, R, decode, encode, fits, round, valid, runs, w, h, items, r,
    possible(L, R, valid, runs, w, h, items, r, a, n, c),
    q => fitted(L, R, fits, valid, runs, w, h, items, r, a, n, c, fit, q), q => q, answer)

# Normalized layouts
# ------------------

def norm_one(
  -L: Data,
  -R: Data,
  -within: L -> Bool,
  -valid: L -> Bool,
  -runs: R -> L -> Nat -> Type,
  -w: L -> Nat,
  -h: L -> Nat,
  -items: L -> Nat,
  -r: R,
  norm: L -> L,
  inside: @l:L -> {valid(l) == True{} : Bool} -> {within(norm(l)) == True{} : Bool},
  keep_valid: @l:L -> {valid(l) == True{} : Bool} -> {valid(norm(l)) == True{} : Bool},
  keep_runs: @l:L -> @n:Nat -> {valid(l) == True{} : Bool} -> runs(r, l, n) -> runs(r, norm(l), n),
  keep_w: @l:L -> {valid(l) == True{} : Bool} -> {w(norm(l)) == w(l) : Nat},
  keep_h: @l:L -> {valid(l) == True{} : Bool} -> {h(norm(l)) == h(l) : Nat},
  keep_items: @l:L -> {valid(l) == True{} : Bool} -> {items(norm(l)) == items(l) : Nat},
  -a: Nat,
  +n: Nat,
  -c: Nat,
  +l: L, e: made(L, R, valid, runs, w, h, items, r, l, a, n, c)
) -> found(L, R, within, valid, runs, w, h, items, r, a, n, c):
  (pos, +ok, works, area, cost) = e
  (norm(l), inside(l, ok), pos, keep_valid(l, ok), keep_runs(l, n, ok, works),
    (%Equal.sym(Nat, w(norm(l)), w(l), keep_w(l, ok)) :
       {a == Nat.mul(_, h(norm(l))) : Nat}
     %Equal.sym(Nat, h(norm(l)), h(l), keep_h(l, ok)) : {a == Nat.mul(w(l), _) : Nat}
     area),
    (%Equal.sym(Nat, items(norm(l)), items(l), keep_items(l, ok)) : {c == Nat.mul(n, _) : Nat}
     cost))

# Any layout that works still works, at the same score, once normalized.
# `within` is whatever is known of every normalized layout.
law normalize:
  for -L: Data
  for -R: Data
  for -within: L -> Bool
  for -valid: L -> Bool
  for -runs: R -> L -> Nat -> Type
  for -w: L -> Nat
  for -h: L -> Nat
  for -items: L -> Nat
  for -r: R
  for norm: L -> L
  for inside: @l:L -> {valid(l) == True{} : Bool} -> {within(norm(l)) == True{} : Bool}
  for keep_valid: @l:L -> {valid(l) == True{} : Bool} -> {valid(norm(l)) == True{} : Bool}
  for keep_runs: @l:L -> @n:Nat -> {valid(l) == True{} : Bool} -> runs(r, l, n) -> runs(r, norm(l), n)
  for keep_w: @l:L -> {valid(l) == True{} : Bool} -> {w(norm(l)) == w(l) : Nat}
  for keep_h: @l:L -> {valid(l) == True{} : Bool} -> {h(norm(l)) == h(l) : Nat}
  for keep_items: @l:L -> {valid(l) == True{} : Bool} -> {items(norm(l)) == items(l) : Nat}
  for -a: Nat
  for n: Nat
  for -c: Nat
  for e: possible(L, R, valid, runs, w, h, items, r, a, n, c)
  found(L, R, within, valid, runs, w, h, items, r, a, n, c)

def normalize(L, R, within, valid, runs, w, h, items, r, norm, inside, keep_valid, keep_runs,
  keep_w, keep_h, keep_items, a, n, c, e):
  (l, rest) = e
  norm_one(L, R, within, valid, runs, w, h, items, r, norm, inside, keep_valid, keep_runs,
    keep_w, keep_h, keep_items, a, n, c, l, rest)

# Refuting the normalized layouts refutes all of them.
law only_normal:
  for -L: Data
  for -R: Data
  for -normal: L -> Bool
  for -valid: L -> Bool
  for -runs: R -> L -> Nat -> Type
  for -w: L -> Nat
  for -h: L -> Nat
  for -items: L -> Nat
  for -r: R
  for norm: L -> L
  for inside: @l:L -> {valid(l) == True{} : Bool} -> {normal(norm(l)) == True{} : Bool}
  for keep_valid: @l:L -> {valid(l) == True{} : Bool} -> {valid(norm(l)) == True{} : Bool}
  for keep_runs: @l:L -> @n:Nat -> {valid(l) == True{} : Bool} -> runs(r, l, n) -> runs(r, norm(l), n)
  for keep_w: @l:L -> {valid(l) == True{} : Bool} -> {w(norm(l)) == w(l) : Nat}
  for keep_h: @l:L -> {valid(l) == True{} : Bool} -> {h(norm(l)) == h(l) : Nat}
  for keep_items: @l:L -> {valid(l) == True{} : Bool} -> {items(norm(l)) == items(l) : Nat}
  for -a: Nat
  for n: Nat
  for -c: Nat
  for no: found(L, R, normal, valid, runs, w, h, items, r, a, n, c) -> Empty
  for e: possible(L, R, valid, runs, w, h, items, r, a, n, c)
  Empty

def only_normal(L, R, normal, valid, runs, w, h, items, r, norm, inside, keep_valid, keep_runs,
  keep_w, keep_h, keep_items, a, n, c, no, e):
  no(normalize(L, R, normal, valid, runs, w, h, items, r, norm, inside, keep_valid, keep_runs,
    keep_w, keep_h, keep_items, a, n, c, e))

def forget(-L: Data, -R: Data, -within: L -> Bool, -valid: L -> Bool, -runs: R -> L -> Nat -> Type,
  -w: L -> Nat, -h: L -> Nat, -items: L -> Nat, -r: R, -a: Nat, -n: Nat, -c: Nat,
  e: found(L, R, within, valid, runs, w, h, items, r, a, n, c)) ->
    possible(L, R, valid, runs, w, h, items, r, a, n, c):
  (l, in, rest) = e
  (l, rest)

# Price and seed
# --------------

def price_tiles(+i: Nat, +t: Nat, +price: Nat,
  e: {Nat.is_le(i, Nat.mul(price, t)) == True{} : Bool}) -> I.covers(i, Nat.mul(t, price)):
  A.covers_of_le(i, Nat.mul(t, price),
    %A.mul_comm(price, t) : {Nat.is_le(i, _) == True{} : Bool}
    e)

def price_one(-L: Data, -valid: L -> Bool, w: L -> Nat, h: L -> Nat, items: L -> Nat, price: Nat,
  per_tile: @l:L -> {valid(l) == True{} : Bool} ->
    {Nat.is_le(items(l), Nat.mul(price, Nat.mul(w(l), h(l)))) == True{} : Bool},
  +l: L, ok: {valid(l) == True{} : Bool}) ->
    I.covers(items(l), Nat.mul(Nat.mul(w(l), h(l)), price)):
  price_tiles(items(l), Nat.mul(w(l), h(l)), price, per_tile(l, ok))

def price_of(-L: Data, -valid: L -> Bool, w: L -> Nat, h: L -> Nat, items: L -> Nat, price: Nat,
  per_tile: @l:L -> {valid(l) == True{} : Bool} ->
    {Nat.is_le(items(l), Nat.mul(price, Nat.mul(w(l), h(l)))) == True{} : Bool},
  m: Maybe<&2, L>,
  legal: holds(L, l => {valid(l) == True{} : Bool}, m) &
    {Nat.is_lt(0n, Nat.mul(measure(L, w, 0n, m), measure(L, h, 0n, m))) == True{} : Bool}) ->
    I.covers(measure(L, items, 0n, m),
      Nat.mul(Nat.mul(measure(L, w, 0n, m), measure(L, h, 0n, m)), price)):
  match m:
    case None{}:
      Unit{}
    case Some{l}:
      (ok, some) = legal
      price_one(L, valid, w, h, items, price, per_tile, l, ok)

law priced:
  for -L: Data
  for decode: +List<U32> -> Maybe<&2, L>
  for -valid: L -> Bool
  for w: L -> Nat
  for h: L -> Nat
  for items: L -> Nat
  for price: Nat
  for per_tile: @l:L -> {valid(l) == True{} : Bool} ->
    {Nat.is_le(items(l), Nat.mul(price, Nat.mul(w(l), h(l)))) == True{} : Bool}
  Ceiling.priced(x => placed(L, decode, valid, x), x => tally(L, decode, w, 0n, x),
    x => tally(L, decode, h, 0n, x), x => tally(L, decode, items, 0n, x), price)

def priced(L, decode, valid, w, h, items, price, per_tile):
  x => legal => price_of(L, valid, w, h, items, price, per_tile, decode(x), legal)

# From here on the layout-level model is a template: fixed at compile time.
# A decision over normalized layouts is a decision over byte strings.
law decide_normal:
  for ~L: Data
  for ~R: Data
  for ~decode: +List<U32> -> Maybe<&2, L>
  for ~encode: L -> +List<U32>
  for ~fits: L -> Bool
  for ~round: @l:L -> {fits(l) == True{} : Bool} -> {decode(encode(l)) == Some{l} : Maybe<&2, L>}
  for ~valid: L -> Bool
  for ~runs: R -> L -> Nat -> Type
  for ~w: L -> Nat
  for ~h: L -> Nat
  for ~items: L -> Nat
  for ~norm: L -> L
  for ~normal: L -> Bool
  for ~is_normal: @l:L -> {valid(l) == True{} : Bool} -> {normal(norm(l)) == True{} : Bool}
  for ~norm_fits: @l:L -> {valid(l) == True{} : Bool} -> {fits(norm(l)) == True{} : Bool}
  for ~keep_valid: @l:L -> {valid(l) == True{} : Bool} -> {valid(norm(l)) == True{} : Bool}
  for ~keep_runs: @r:R -> @l:L -> @n:Nat -> {valid(l) == True{} : Bool} ->
    runs(r, l, n) -> runs(r, norm(l), n)
  for ~keep_w: @l:L -> {valid(l) == True{} : Bool} -> {w(norm(l)) == w(l) : Nat}
  for ~keep_h: @l:L -> {valid(l) == True{} : Bool} -> {h(norm(l)) == h(l) : Nat}
  for ~keep_items: @l:L -> {valid(l) == True{} : Bool} -> {items(norm(l)) == items(l) : Nat}
  for +r: R
  for a: Nat
  for +n: Nat
  for -c: Nat
  for answer: G.decide(found(L, R, normal, valid, runs, w, h, items, r, a, n, c))
  G.decide(bytes(L, R, decode, valid, runs, w, h, items, r, a, n, c))

def decide_normal(L, R, decode, encode, fits, round, valid, runs, w, h, items, norm, normal,
  is_normal, norm_fits, keep_valid, keep_runs, keep_w, keep_h, keep_items, r, a, n, c, answer):
  settle(a, n, c, L, R, decode, encode, fits, round, valid, runs, w, h, items, r,
    found(L, R, normal, valid, runs, w, h, items, r, a, n, c),
    q => normalize(L, R, fits, valid, runs, w, h, items, r, norm, norm_fits, keep_valid,
      +l => +m => ok => x => keep_runs(r, l, m, ok, x), keep_w, keep_h, keep_items, a, n, c,
      forget(L, R, normal, valid, runs, w, h, items, r, a, n, c, q)),
    q => normalize(L, R, normal, valid, runs, w, h, items, r, norm, is_normal, keep_valid,
      +l => +m => ok => x => keep_runs(r, l, m, ok, x), keep_w, keep_h, keep_items, a, n, c, q),
    answer)

# Any valid layout with a positive area is a seed, normalized or not.
law seed:
  for -L: Data
  for -R: Data
  for -r: R
  for -decode: +List<U32> -> Maybe<&2, L>
  for encode: L -> +List<U32>
  for -fits: L -> Bool
  for round: @l:L -> {fits(l) == True{} : Bool} -> {decode(encode(l)) == Some{l} : Maybe<&2, L>}
  for -valid: L -> Bool
  for -runs: R -> L -> Nat -> Type
  for w: L -> Nat
  for h: L -> Nat
  for -items: L -> Nat
  for norm: L -> L
  for norm_fits: @l:L -> {valid(l) == True{} : Bool} -> {fits(norm(l)) == True{} : Bool}
  for keep_valid: @l:L -> {valid(l) == True{} : Bool} -> {valid(norm(l)) == True{} : Bool}
  for keep_runs: @l:L -> @n:Nat -> {valid(l) == True{} : Bool} -> runs(r, l, n) -> runs(r, norm(l), n)
  for keep_w: @l:L -> {valid(l) == True{} : Bool} -> {w(norm(l)) == w(l) : Nat}
  for keep_h: @l:L -> {valid(l) == True{} : Bool} -> {h(norm(l)) == h(l) : Nat}
  for keep_items: @l:L -> {valid(l) == True{} : Bool} -> {items(norm(l)) == items(l) : Nat}
  for -area: Nat
  for count: Nat
  for -cost: Nat
  for positive: {Nat.is_lt(0n, area) == True{} : Bool}
  for start: possible(L, R, valid, runs, w, h, items, r, area, count, cost)
  bytes(L, R, decode, valid, runs, w, h, items, r, area, count, cost)

def seed(L, R, r, decode, encode, fits, round, valid, runs, w, h, items, norm, norm_fits,
  keep_valid, keep_runs, keep_w, keep_h, keep_items, area, count, cost, positive, start):
  to_bytes(L, R, decode, encode, fits, round, valid, runs, w, h, items, r, area, count, cost, positive,
    normalize(L, R, fits, valid, runs, w, h, items, r, norm, norm_fits, keep_valid, keep_runs,
      keep_w, keep_h, keep_items, area, count, cost, start))

# Assembly
# --------

# Laws.generate from layout-level facts alone. The request r is a
# runtime input; the model and its search are fixed at compile time.
law generate:
  for ~L: Data
  for ~R: Data
  for ~decode: +List<U32> -> Maybe<&2, L>
  for ~encode: L -> +List<U32>
  for ~fits: L -> Bool
  for ~round: @l:L -> {fits(l) == True{} : Bool} -> {decode(encode(l)) == Some{l} : Maybe<&2, L>}
  for ~valid: L -> Bool
  for ~runs: R -> L -> Nat -> Type
  for ~w: L -> Nat
  for ~h: L -> Nat
  for ~items: L -> Nat
  for ~norm: L -> L
  for ~normal: L -> Bool
  for ~is_normal: @l:L -> {valid(l) == True{} : Bool} -> {normal(norm(l)) == True{} : Bool}
  for ~norm_fits: @l:L -> {valid(l) == True{} : Bool} -> {fits(norm(l)) == True{} : Bool}
  for ~keep_valid: @l:L -> {valid(l) == True{} : Bool} -> {valid(norm(l)) == True{} : Bool}
  for ~keep_runs: @r:R -> @l:L -> @n:Nat -> {valid(l) == True{} : Bool} ->
    runs(r, l, n) -> runs(r, norm(l), n)
  for ~keep_w: @l:L -> {valid(l) == True{} : Bool} -> {w(norm(l)) == w(l) : Nat}
  for ~keep_h: @l:L -> {valid(l) == True{} : Bool} -> {h(norm(l)) == h(l) : Nat}
  for ~keep_items: @l:L -> {valid(l) == True{} : Bool} -> {items(norm(l)) == items(l) : Nat}
  for ~price: Nat
  for ~per_tile: @l:L -> {valid(l) == True{} : Bool} ->
    {Nat.is_le(items(l), Nat.mul(price, Nat.mul(w(l), h(l)))) == True{} : Bool}
  for ~search: @r:R -> @a:Nat -> @n:Nat -> @c:Nat ->
    G.decide(found(L, R, normal, valid, runs, w, h, items, r, a, n, c))
  for +r: R
  for +area: Nat
  for +count: Nat
  for +cost: Nat
  for positive: {Nat.is_lt(0n, area) == True{} : Bool}
  for start: possible(L, R, valid, runs, w, h, items, r, area, count, cost)
  Opt.result(R, r, x => placed(L, decode, valid, x),
    r => x => n => serves(L, R, decode, runs, r, x, n),
    x => tally(L, decode, w, 0n, x), x => tally(L, decode, h, 0n, x),
    x => tally(L, decode, items, 0n, x))

def generate(L, R, decode, encode, fits, round, valid, runs, w, h, items, norm, normal,
  is_normal, norm_fits, keep_valid, keep_runs, keep_w, keep_h, keep_items, price, per_tile, search,
  r, area, count, cost, positive, start):
  Laws.generate(~R, ~(r => a => n => c => bytes(L, R, decode, valid, runs, w, h, items, r, a, n, c)),
    ~(+r => +a => +n => +c => decide_normal(~L, ~R, ~decode, ~encode, ~fits, ~round, ~valid, ~runs,
      ~w, ~h, ~items, ~norm, ~normal, ~is_normal, ~norm_fits, ~keep_valid, ~keep_runs, ~keep_w,
      ~keep_h, ~keep_items, r, a, n, c, search(r, a, n, c))),
    r, x => placed(L, decode, valid, x), r => x => n => serves(L, R, decode, runs, r, x, n),
    x => tally(L, decode, w, 0n, x), x => tally(L, decode, h, 0n, x),
    x => tally(L, decode, items, 0n, x), {==}, area, count, cost,
    seed(L, R, r, decode, encode, fits, round, valid, runs, w, h, items, norm, norm_fits,
      keep_valid, +l => +n => ok => x => keep_runs(r, l, n, ok, x), keep_w, keep_h, keep_items,
      area, count, cost, positive, start),
    Ceiling.caps(~(x => placed(L, decode, valid, x)), ~(x => tally(L, decode, w, 0n, x)),
      ~(x => tally(L, decode, h, 0n, x)), ~(x => tally(L, decode, items, 0n, x)), ~price,
      ~priced(L, decode, valid, w, h, items, price, per_tile),
      R, r, r => x => n => serves(L, R, decode, runs, r, x, n), area, count))

# The BendTT kernel only rechecks a template with hypotheses like `round`
# once something instantiates it. This is the smallest instance: no layout
# is valid, so there is nothing to search and no seed to start from.
def none_decode(x: +List<U32>) -> Maybe<&2, Unit>:
  Some{Unit{}}

def none_encode(l: Unit) -> +List<U32>:
  Nil{}

def none_yes(l: Unit) -> Bool:
  True{}

def none_valid(l: Unit) -> Bool:
  False{}

def none_runs(r: Unit, l: Unit, n: Nat) -> Type:
  Unit

def none_size(l: Unit) -> Nat:
  0n

def none_norm(l: Unit) -> Unit:
  l

def none_round(l: Unit, fit: {True{} == True{} : Bool}) ->
    {none_decode(none_encode(l)) == Some{l} : Maybe<&2, Unit>}:
  match l:
    case Unit{}:
      {==}

def none_search(-r: Unit, -a: Nat, -n: Nat, -c: Nat, e: found(Unit, Unit, none_yes, none_valid,
  none_runs, none_size, none_size, none_size, r, a, n, c)) -> Empty:
  (l, in, pos, ok, rest) = e
  A.false_true(ok)

def none(+area: Nat, +count: Nat, +cost: Nat, positive: {Nat.is_lt(0n, area) == True{} : Bool},
  start: possible(Unit, Unit, none_valid, none_runs, none_size, none_size, none_size, Unit{},
    area, count, cost)) ->
    Opt.result(Unit, Unit{}, x => placed(Unit, none_decode, none_valid, x),
      r => x => n => serves(Unit, Unit, none_decode, none_runs, r, x, n),
      x => tally(Unit, none_decode, none_size, 0n, x), x => tally(Unit, none_decode, none_size, 0n, x),
      x => tally(Unit, none_decode, none_size, 0n, x)):
  generate(~Unit, ~Unit, ~none_decode, ~none_encode, ~none_yes, ~none_round, ~none_valid,
    ~none_runs, ~none_size, ~none_size, ~none_size, ~none_norm, ~none_yes, ~(l => ok => {==}),
    ~(l => ok => {==}), ~(l => ok => ok), ~(r => l => n => ok => works => works), ~(l => ok => {==}),
    ~(l => ok => {==}), ~(l => ok => {==}), ~0n, ~(l => ok => {==}),
    ~(r => a => n => c => Inr{e => none_search(r, a, n, c, e)}), Unit{}, area, count, cost,
    positive, start)
