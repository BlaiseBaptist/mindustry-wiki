import Base
import ../../model/Game.bend as Game
import ../../Objective.bend as O
import ../../model/Arith.bend as A
import ../../model/Finite.bend as F
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Blocks.bend as B
import ../../model/Law.bend as L
import ../../model/Every.bend as E

# ---- Real prints are in the list ----

def at(b: B.Block, x: Nat, y: Nat, rot: Game.Rot) -> B.Tile:
  B.Tile{b, x, y, rot, None{}, None{}, Nil{}}

def link(x: Nat, y: Nat) -> Game.Link:
  Game.Link{x, y}

def per_second(n: Nat) -> R.Rate:
  R.Rate{n, 0n}

# Two smelters: 3 silicon, 3 coal and 6 sand a second.
def two() -> R.Request:
  R.Request{per_second(3n), per_second(3n), per_second(6n)}

# tests/fixtures/banks/tricks/k2-4x3.json, as in tests/model/blocks.bend.
def k2_4x3() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      at(B.Smelter{}, 0n, 0n, Game.East{}),
      at(B.Smelter{}, 2n, 1n, Game.East{}),
      at(B.Armored{}, 0n, 2n, Game.East{}),
      at(B.Overflow{}, 1n, 2n, Game.East{}),
      at(B.Titanium{}, 2n, 0n, Game.South{}),
      B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [link(0n, 0n)]}]},
    [P.Inlet{1n, 2n, Game.North{}, M.Coal{}, per_second(3n)},
     P.Inlet{0n, 2n, Game.West{}, M.Sand{}, per_second(6n)}],
    [P.Outlet{2n, 0n, Game.South{}}],
    [link(3n, 0n)]}

def twelve() -> E.Class:
  E.Class{0n, 12n, 0n, 1n, [per_second(3n), per_second(6n)]}

def k2_listed() -> F.In(B.Design, k2_4x3(), E.designs(two(), twelve())):
  E.in_designs(two(), twelve(), k2_4x3(), 0n, {==}, {==})

# One block may be several ports at once: this distributor is the coal inlet,
# the sand inlet and the outlet. Legal, whether or not it would run.
def one_port() -> B.Design:
  B.Design{B.Layout{5n, 2n, [
      at(B.Smelter{}, 0n, 0n, Game.East{}),
      at(B.Distributor{}, 2n, 0n, Game.East{}),
      at(B.Node{}, 4n, 0n, Game.East{})]},
    [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, per_second(3n)},
     P.Inlet{3n, 1n, Game.North{}, M.Sand{}, per_second(6n)}],
    [P.Outlet{2n, 0n, Game.South{}}],
    [link(4n, 0n)]}

def one_port_listed() -> F.In(B.Design, one_port(), E.designs(two(), twelve())):
  E.in_designs(two(), twelve(), one_port(), 0n, {==}, {==})

# Half the supply feeds these inlets no longer: at most one copy is legal.
def k2_copies() -> {E.most_copies(two(), k2_4x3()) == 1n : Nat}:
  {==}

# ---- Law.works fits the search ----
# With a claim added that is never true the decision is known, so the kernel
# can check best with Law.works inside.

def Never(q: R.Request, d: B.Design, n: Nat) -> Type:
  L.works(q, d, n) & Empty

def snd_empty(-A: Type, p: A & Empty) -> Empty:
  (a, e) = p
  e

def decide_never(q: R.Request, d: B.Design, n: Nat) -> Never(q, d, n) | (Never(q, d, n) -> Empty):
  Inr{w => snd_empty(L.works(q, d, n), w)}

def rejoin(-X: Type, -W: Type, -N: Type, p: X & W, n: N) -> X & (W & N):
  (x, w) = p
  (x, (w, n))

def never_legal(+q: R.Request, +d: B.Design, +n: Nat, w: Never(q, d, n)) ->
    M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) & Never(q, d, n):
  (v, e) = w
  rejoin(M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), L.works(q, d, n), Empty, E.works_legal(q, d, n, v), e)

def best_never(+q: R.Request, +c: E.Class) -> E.Answer(q => d => n => Never(q, d, n), q, c):
  E.best(~(q => d => n => Never(q, d, n)), ~(q => d => n => decide_never(q, d, n)),
    ~(+q => +d => +n => w => never_legal(q, d, n, w)), q, c)

# ---- The budget doesn't make the rates finite ----
# One layout, one request, and a legal design for every k: coal at 1/(1+k) a second.

def slower(k: Nat) -> B.Design:
  B.Design{B.Layout{5n, 2n, [
      at(B.Smelter{}, 0n, 0n, Game.East{}),
      at(B.Distributor{}, 2n, 0n, Game.East{}),
      at(B.Node{}, 4n, 0n, Game.East{})]},
    [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, R.Rate{1n, k}},
     P.Inlet{3n, 1n, Game.North{}, M.Sand{}, per_second(6n)}],
    [P.Outlet{2n, 0n, Game.South{}}],
    [link(4n, 0n)]}

law endless_rates:
  for +k: Nat
  M.Yes(B.legal(slower(k), two()))

def endless_rates(k):
  +a = R.is_le(R.Rate{1n, k}, per_second(11n))
  +b = R.is_le(R.Rate{1n, Nat.mul(k, 1n)}, per_second(3n))
  M.joined(a && True{}, b && True{},
    M.joined(a, True{}, A.zero_le(Nat.add(k, Nat.mul(10n, 1n+k))), {==}),
    M.joined(b, True{}, A.zero_le(Nat.add(Nat.mul(k, 1n), Nat.mul(2n, 1n+Nat.mul(k, 1n)))), {==}))

# ---- The finite table of rates ----

# For one copy: its use of coal and sand, its share of both, and 30. A new
# rate is the use itself, or the supply (30 at most) where more than 11 came.
def table_one() -> {E.rate_table(two(), 1n) == [per_second(3n), per_second(6n), per_second(3n), per_second(6n), per_second(30n)] : +List<R.Rate>}:
  {==}

def slow_inlet() -> {E.new_rate(R.is_le(per_second(12n), per_second(9n)), per_second(6n), per_second(40n)) == per_second(6n) : R.Rate}:
  {==}

def fast_inlet() -> {E.new_rate(B.fast(per_second(12n)), per_second(6n), per_second(40n)) == per_second(30n) : R.Rate}:
  {==}

# Whatever its rates, k2_4x3 loses to the best of the class with the table.
def k2_loses(+d: B.Design, +n: Nat,
  all: E.Unbeaten(q => x => k => L.works(q, x, k), two(), E.Class{0n, 12n, 0n, 1n, E.rate_table(two(), 12n)}, d, n),
  +room: M.Yes(Nat.is_le(O.span(E.area(d), n), 12n)), one: L.works(two(), k2_4x3(), 1n), two_: L.works(two(), k2_4x3(), 1n)) ->
    E.no_worse(d, n, k2_4x3(), 1n):
  E.any_rates(two(), 0n, 12n, 0n, 1n, d, n, all, room, {==}, {==}, k2_4x3(), 1n, {==}, {==}, one, two_)

# A target on a conveyor and a link on a smelter do nothing, but Blocks.legal
# allows them, so the list has them.
def odd() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, [link(3n, 0n)]},
      at(B.Smelter{}, 2n, 1n, Game.East{}),
      at(B.Armored{}, 0n, 2n, Game.East{}),
      at(B.Overflow{}, 1n, 2n, Game.East{}),
      B.Tile{B.Titanium{}, 2n, 0n, Game.South{}, None{}, Some{link(0n, 0n)}, Nil{}},
      B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [link(0n, 0n)]}]},
    [P.Inlet{1n, 2n, Game.North{}, M.Coal{}, per_second(3n)},
     P.Inlet{0n, 2n, Game.West{}, M.Sand{}, per_second(6n)}],
    [P.Outlet{2n, 0n, Game.South{}}],
    [link(3n, 0n)]}

def odd_listed() -> F.In(B.Design, odd(), E.designs(two(), twelve())):
  E.in_designs(two(), twelve(), odd(), 0n, {==}, {==})

# ---- The search, run ----

# A stand-in for the decision that is quick to compute: a design works in
# exactly r copies.
def Asks(r: Nat, d: B.Design, n: Nat) -> Type:
  M.Yes(Nat.is_eq(n, r))

def asks_go(-b: Bool, t: M.Yes(b) | {b == False{} : Bool}) -> M.Yes(b) | (M.Yes(b) -> Empty):
  match t:
    case Inl{y}:
      Inl{y}
    case Inr{+n}:
      Inr{y => F.clash(b, n, y)}

def asks(+r: Nat, d: B.Design, +n: Nat) -> Asks(r, d, n) | (Asks(r, d, n) -> Empty):
  asks_go(Nat.is_eq(n, r), F.cases(Nat.is_eq(n, r)))

def any_design(r: Nat, d: B.Design) -> Bool:
  Nat.is_lt(0n, E.area(d))

def asks_most(r: Nat, d: B.Design) -> Nat:
  r

def asks_capped(+r: Nat, d: B.Design, +n: Nat, y: M.Yes(any_design(r, d)), w: Asks(r, d, n)) -> M.Yes(Nat.is_le(n, asks_most(r, d))):
  A.le_of_eq(n, r, A.eq_of_is_eq(n, r, w))

def Found(r: Nat, xs: +List<B.Design>) -> Type:
  E.Best(Nat, k => d => n => Asks(k, d, n), k => d => any_design(k, d), r, xs)

def found(xs: +List<B.Design>, +r: Nat) -> Found(r, xs):
  E.search(~Nat, ~(k => d => n => Asks(k, d, n)), ~(k => d => any_design(k, d)), ~(k => d => asks_most(k, d)),
    ~(+k => d => +n => asks(k, d, n)), ~(+k => d => +n => y => w => asks_capped(k, d, n, y, w)), xs, r)

type Shown is Data:
  Nothing{}
  Shown{tiles: Nat, copies: Nat}

def shown(-r: Nat, -xs: +List<B.Design>, b: Found(r, xs)) -> Shown:
  match b:
    case Inl{hit}:
      (d, n, i, y, pos, w, all) = hit
      Shown{E.area(d), n}
    case Inr{none}:
      Nothing{}

def picks() -> {shown(2n, [one_port(), k2_4x3(), odd()], found([one_port(), k2_4x3(), odd()], 2n)) == Shown{10n, 2n} : Shown}:
  {==}

def picks_none() -> {shown(0n, [one_port(), k2_4x3()], found([one_port(), k2_4x3()], 0n)) == Nothing{} : Shown}:
  {==}
