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
import ../../model/Home.bend as H

def at(b: B.Block, x: Nat, y: Nat, rot: Game.Rot) -> B.Tile:
  B.Tile{b, x, y, rot, None{}, None{}, Nil{}}

def link(x: Nat, y: Nat) -> Game.Link:
  Game.Link{x, y}

def per_second(n: Nat) -> R.Rate:
  R.Rate{n, 0n}

# Two smelters: 3 silicon a second, with coal and sand to spare.
def two() -> R.Request:
  R.Request{per_second(3n), per_second(4n), per_second(9n)}

# tests/fixtures/banks/tricks/k2-4x3.json, with the given rates.
def k2(coal: R.Rate, sand: R.Rate) -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      at(B.Smelter{}, 0n, 0n, Game.East{}),
      at(B.Smelter{}, 2n, 1n, Game.East{}),
      at(B.Armored{}, 0n, 2n, Game.East{}),
      at(B.Overflow{}, 1n, 2n, Game.East{}),
      at(B.Titanium{}, 2n, 0n, Game.South{}),
      B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [link(0n, 0n)]}]},
    [P.Inlet{1n, 2n, Game.North{}, M.Coal{}, coal},
     P.Inlet{0n, 2n, Game.West{}, M.Sand{}, sand}],
    [P.Outlet{2n, 0n, Game.South{}}],
    [link(3n, 0n)]}

# ---- Settled rates ----

# One copy uses 3 coal and 6 sand: lower the rates to that.
def k2_settles() -> {H.with_rates(k2(per_second(4n), per_second(9n)), H.share_of(two(), 1n)) == k2(per_second(3n), per_second(6n)) : B.Design}:
  {==}

def k2_settled() -> M.Yes(H.settled(two(), k2(per_second(3n), per_second(6n)), 1n)):
  {==}

def k2_not_settled() -> {H.settled(two(), k2(per_second(4n), per_second(9n)), 1n) == False{} : Bool}:
  {==}

# More than 15 silicon a second. 40 silicon use 40 coal and 80 sand: two inlets
# for coal and three for sand. Each full inlet gets 30, the other one the rest.
def forty() -> R.Request:
  R.Request{per_second(40n), per_second(50n), per_second(90n)}

def inlet(x: Nat, item: M.Item, n: Nat) -> P.Inlet:
  P.Inlet{x, 0n, Game.South{}, item, per_second(n)}

def five_inlets() -> {H.settle([inlet(0n, M.Coal{}, 33n), inlet(1n, M.Coal{}, 12n), inlet(2n, M.Sand{}, 30n), inlet(3n, M.Sand{}, 25n), inlet(4n, M.Sand{}, 31n)], forty())
    == [inlet(0n, M.Coal{}, 30n), inlet(1n, M.Coal{}, 10n), inlet(2n, M.Sand{}, 30n), inlet(3n, M.Sand{}, 20n), inlet(4n, M.Sand{}, 30n)] : +List<P.Inlet>}:
  {==}

# ---- Moving and dead settings ----

# A far target comes back to the edge of the window, a near one stays.
def far_link() -> {H.pull_tiles(B.Bounds{4n, 4n, 12n, 11n}, [B.Tile{B.Node{}, 7n, 4n, Game.East{}, None{}, Some{link(90n, 0n)}, [link(5n, 6n), link(2n, 70n)]}])
    == [B.Tile{B.Node{}, 7n, 4n, Game.East{}, None{}, Some{link(12n, 4n)}, [link(5n, 6n), link(4n, 11n)]}] : +List<B.Tile>}:
  {==}

# A print anywhere has a twin in the class of its own area: same area, same
# cost, and every run is the same.
def k2_tidy(+limit: Nat, +room: M.Yes(Nat.is_le(E.area(k2(per_second(4n), per_second(9n))), limit))) -> H.Tidy_of(H.home_class(two(), limit), k2(per_second(4n), per_second(9n))):
  H.tidy(two(), k2(per_second(4n), per_second(9n)), 0n, limit, H.rate_table(two(), limit), {==}, room)

# ---- The theorem, used ----

# From k2 to the best answer for two smelters, with only the decision open.
def best_for_two(+g: Empty, one: L.works(two(), k2(per_second(3n), per_second(6n)), 1n)) -> H.Best_answer(two()):
  H.best_undecided(g, two(), L.Print{k2(per_second(3n), per_second(6n)), 1n}, ({==}, one))

# Nothing wanted: the search doesn't run and the answer is Blank.
def nothing() -> R.Request:
  R.Request{per_second(0n), per_second(5n), per_second(5n)}

def is_blank(a: L.Answer) -> Bool:
  match a:
    case L.Blank{}:
      True{}
    case L.Print{d, n}:
      False{}

def chosen(-q: R.Request, b: H.Best_answer(q)) -> L.Answer:
  (+a, ok, top) = b
  a

def blank_best(+g: Empty) -> {is_blank(chosen(nothing(), H.best_undecided(g, nothing(), L.Blank{}, {==}))) == True{} : Bool}:
  {==}

# ---- A second, stricter rule ----
# As an example: the law's rule, in at most three copies. All four properties
# hold, so the same search gives the best of the designs that keep this rule.

def Three(+q: R.Request, +d: B.Design, +n: Nat) -> Type:
  H.Lawful(q, d, n) & M.Yes(Nat.is_le(n, 3n))

def three_strict(+q: R.Request, +d: B.Design, +n: Nat, k: Three(q, d, n)) -> H.Lawful(q, d, n):
  (keeps, few) = k
  keeps

def three_settles(+q: R.Request, +d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, H.share_of(q, n))), k: Three(q, d, n)) -> Three(q, H.rates_settled(q, d, n), n):
  (keeps, few) = k
  (H.lawful_settled(q, d, n, ok, keeps), few)

def three_same(+q: R.Request, +d: B.Design, +e: B.Design, +n: Nat, s: H.Same(d, e), k: Three(q, d, n)) -> Three(q, e, n):
  (keeps, few) = k
  (H.lawful_same(q, d, e, n, s, keeps), few)

def three_undecided(g: Empty, +q: R.Request, +limit: Nat, +d: B.Design, +n: Nat) -> H.Rule_test(Three, q, limit, d, n):
  Empty.absurd(H.Rule_test(Three, q, limit, d, n), g)

def best_three(+g: Empty, +q: R.Request, start: L.Answer, ok: H.Start_by(Three, q, start)) -> H.Best_by(Three, q):
  H.best_by_rule(~Three, ~three_strict, ~three_settles, ~three_same, ~Empty, ~(g => +q => +limit => +d => +n => three_undecided(g, q, limit, d, n)), g, q, start, ok)

# With a rule that no design keeps the decision is known, so the search is
# checked with a decision that can be called (Unit).

def Never(+q: R.Request, +d: B.Design, +n: Nat) -> Type:
  H.Lawful(q, d, n) & Empty

def never(-A: Type, k: A & Empty) -> Empty:
  (a, e) = k
  e

def never_strict(+q: R.Request, +d: B.Design, +n: Nat, k: Never(q, d, n)) -> H.Lawful(q, d, n):
  (keeps, e) = k
  keeps

def never_settles(+q: R.Request, +d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, H.share_of(q, n))), k: Never(q, d, n)) -> Never(q, H.rates_settled(q, d, n), n):
  (keeps, e) = k
  (H.lawful_settled(q, d, n, ok, keeps), e)

def never_same(+q: R.Request, +d: B.Design, +e: B.Design, +n: Nat, s: H.Same(d, e), k: Never(q, d, n)) -> Never(q, e, n):
  (keeps, no) = k
  (H.lawful_same(q, d, e, n, s, keeps), no)

def decide_never(g: Unit, +q: R.Request, +limit: Nat, +d: B.Design, +n: Nat) -> H.Rule_test(Never, q, limit, d, n):
  +a => +b => +c => Inr{k => never(H.Lawful(q, d, n), k)}

def best_never(+q: R.Request, start: L.Answer, ok: H.Start_by(Never, q, start)) -> H.Best_by(Never, q):
  H.best_by_rule(~Never, ~never_strict, ~never_settles, ~never_same, ~Unit, ~(g => +q => +limit => +d => +n => decide_never(g, q, limit, d, n)), Unit{}, q, start, ok)
