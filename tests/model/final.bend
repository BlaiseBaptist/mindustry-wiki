import Base
import ../../model/Blocks.bend as B
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Supply.bend as Supply

# Checked by --verdict.

# The order
# ---------

# 12 tiles once and 5 tiles twice both score 12: fewer copies win.
def tie() -> {F.wins(F.Plan{12n, 1n}, F.Plan{5n, 2n}) == True{} : Bool}:
  {==}

def tie_back() -> {F.wins(F.Plan{5n, 2n}, F.Plan{12n, 1n}) == False{} : Bool}:
  {==}

# 40 tiles twice score 96: better than 97 once, worse than 96 once.
def two_beat_one() -> {F.wins(F.Plan{40n, 2n}, F.Plan{97n, 1n}) == True{} : Bool}:
  {==}

def one_beats_two() -> {F.wins(F.Plan{40n, 2n}, F.Plan{96n, 1n}) == False{} : Bool}:
  {==}

# Weights near 10^20, in digits.
def far_apart() -> {F.wins(F.Plan{60n, 10n}, F.Plan{59n, 11n}) == True{} : Bool}:
  {==}

# Requests
# --------

# Silicon for exactly k smelters, 3k / 2 a second, from just enough coal and sand.
def fed(+k: Nat) -> R.Request:
  R.Request{R.Rate{Nat.mul(3n, k), 1n}, R.Rate{Nat.mul(3n, k), 1n}, R.Rate{Nat.mul(6n, k), 1n}}

def needs_one() -> {F.needed(fed(1n)) == 1n : Nat}:
  {==}

def needs_seven() -> {F.needed(fed(7n)) == 7n : Nat}:
  {==}

# 2 silicon a second is more than one smelter makes.
def needs_two() -> {F.needed(R.Request{R.Rate{2n, 0n}, R.Rate{2n, 0n}, R.Rate{4n, 0n}}) == 2n : Nat}:
  {==}

# The limits
# ----------

def not_rising() -> {Nat.is_le(F.searched(8n), F.searched(9n)) == False{} : Bool}:
  {==}

# The best prints measured by the box of their tiles
# --------------------------------------------------

def smelter_alone() -> B.Design:
  B.Design{B.Layout{9n, 9n, [B.Tile{B.Smelter{}, 3n, 4n, Game.East{}, None{}, None{}, []}]}, [], [], []}

# The layout's own 9 by 9 plays no part.
def measured() -> {F.area(smelter_alone()) == 4n : Nat}:
  {==}

def priced() -> {F.cost(smelter_alone()) == 55n : Nat}:
  {==}

def dark() -> {F.powered(smelter_alone()) == 0n : Nat}:
  {==}

# One sorter that takes coal and sand: Law.works does not forbid it, spread does.
def one_port() -> B.Design:
  B.Design{B.Layout{1n, 1n, [B.Tile{B.Sorter{}, 0n, 0n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{1n, 0n}}, P.Inlet{0n, 0n, Game.South{}, M.Sand{}, R.Rate{2n, 0n}}],
    [P.Outlet{0n, 1n, Game.North{}}], []}

def one_port_out() -> {F.ports_apart(one_port()) == False{} : Bool}:
  {==}

def two_ports() -> B.Design:
  B.Design{B.Layout{1n, 1n, []},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{1n, 0n}}, P.Inlet{1n, 0n, Game.South{}, M.Sand{}, R.Rate{2n, 0n}}],
    [P.Outlet{0n, 1n, Game.North{}}], []}

def two_ports_in() -> {F.ports_apart(two_ports()) == True{} : Bool}:
  {==}

# What kind of answer
# -------------------

type Shape is Data:
  Sure{}
  Between{}
  Limit{}
  Never{}
  Lacking{}
  Nothing{}

def kind(-q: R.Request, v: F.Verdict(F.spread, q)) -> Shape:
  match v:
    case Inl{x}:
      Sure{}
    case Inr{Inl{x}}:
      Between{}
    case Inr{Inr{Inl{x}}}:
      Limit{}
    case Inr{Inr{Inr{Inl{x}}}}:
      Never{}
    case Inr{Inr{Inr{Inr{Inl{x}}}}}:
      Lacking{}
    case Inr{Inr{Inr{Inr{Inr{x}}}}}:
      Nothing{}

def shows(+q: R.Request, yield: F.Yield(F.powered), size: F.Size(F.spread, F.powered, F.counted),
    serve: Supply.Fits(q) -> F.Serves(F.spread, q, F.prints())) -> Shape:
  kind(q, F.best_counted(yield, size, q, serve))

# No coal at all: proved that nothing serves it, though nothing is wanted.
def no_coal() -> R.Request:
  R.Request{R.Rate{0n, 0n}, R.Rate{0n, 0n}, R.Rate{4n, 0n}}

def never(y: F.Yield(F.powered), z: F.Size(F.spread, F.powered, F.counted), s: Supply.Fits(no_coal()) -> F.Serves(F.spread, no_coal(), F.prints())) ->
    {shows(no_coal(), y, z, s) == Never{} : Shape}:
  {==}

def short() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{1n, 0n}, R.Rate{3n, 0n}}

def lacking(y: F.Yield(F.powered), z: F.Size(F.spread, F.powered, F.counted), s: Supply.Fits(short()) -> F.Serves(F.spread, short(), F.prints())) ->
    {shows(short(), y, z, s) == Lacking{} : Shape}:
  {==}

def idle() -> R.Request:
  R.Request{R.Rate{0n, 0n}, R.Rate{1n, 0n}, R.Rate{2n, 0n}}

def nothing(y: F.Yield(F.powered), z: F.Size(F.spread, F.powered, F.counted), s: Supply.Fits(idle()) -> F.Serves(F.spread, idle(), F.prints())) ->
    {shows(idle(), y, z, s) == Nothing{} : Shape}:
  {==}

# Without a table only the limit is left.
def unknown(y: F.Yield(F.powered), z: F.Size(F.spread, F.powered, F.counted), s: Supply.Fits(fed(3n)) -> F.Serves(F.spread, fed(3n), [])) ->
    {kind(fed(3n), F.answer(~F.powered, ~F.counted, ~F.counted_rises, F.spread, F.spread_strict(), y, z, fed(3n), [], s)) == Limit{} : Shape}:
  {==}

# From numbers to the answer: any request that needs two smelters, with the
# counting law alone. It is stated for any request: with a concrete one the
# kernel would unfold the whole tick model to compare its two spellings.
def two_certain(y: F.Yield(F.powered), z: F.Size(F.spread, F.powered, F.counted), +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate,
    +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat},
    serve: F.Served(F.spread, F.ask(a, p, c, s), F.choose([F.row(2n, 12n), F.row(3n, 18n)], 2n, F.row(1n, 8n)))) ->
    F.Certain(F.spread, F.ask(a, p, c, s)):
  F.certain_for(~F.powered, ~F.counted, ~F.counted_rises, F.spread, F.spread_strict(), y, z, a, p, c, s, F.row(1n, 8n),
    [F.row(2n, 12n), F.row(3n, 18n)], 2n, need, {==}, serve)

def two_needs() -> {F.needed(F.ask(5n, 1n, R.Rate{6n, 1n}, R.Rate{12n, 1n})) == 2n : Nat}:
  {==}

# Every K up to 10
# ----------------
#
# Grade{certain, smelters of the chosen print, its area and copies, the lowest
# possible area and copies}. The kernel has no fuel for K = 30, so the rest of
# the table in REPORT.md comes from running F.grade.

def searched_1() -> {F.grade(~F.rising, F.prints(), 1n) ==
    F.Grade{True{}, 1n, F.Plan{8n, 1n}, F.Plan{8n, 1n}} : F.Grade}:
  {==}

def counted_1() -> {F.grade(~F.counted, F.prints(), 1n) ==
    F.Grade{True{}, 1n, F.Plan{8n, 1n}, F.Plan{8n, 1n}} : F.Grade}:
  {==}

def searched_2() -> {F.grade(~F.rising, F.prints(), 2n) ==
    F.Grade{True{}, 2n, F.Plan{12n, 1n}, F.Plan{12n, 1n}} : F.Grade}:
  {==}

def counted_2() -> {F.grade(~F.counted, F.prints(), 2n) ==
    F.Grade{True{}, 2n, F.Plan{12n, 1n}, F.Plan{12n, 1n}} : F.Grade}:
  {==}

def searched_3() -> {F.grade(~F.rising, F.prints(), 3n) ==
    F.Grade{True{}, 3n, F.Plan{18n, 1n}, F.Plan{18n, 1n}} : F.Grade}:
  {==}

def counted_3() -> {F.grade(~F.counted, F.prints(), 3n) ==
    F.Grade{False{}, 3n, F.Plan{18n, 1n}, F.Plan{16n, 1n}} : F.Grade}:
  {==}

def searched_4() -> {F.grade(~F.rising, F.prints(), 4n) ==
    F.Grade{True{}, 4n, F.Plan{24n, 1n}, F.Plan{24n, 1n}} : F.Grade}:
  {==}

def counted_4() -> {F.grade(~F.counted, F.prints(), 4n) ==
    F.Grade{False{}, 4n, F.Plan{24n, 1n}, F.Plan{20n, 1n}} : F.Grade}:
  {==}

def searched_5() -> {F.grade(~F.rising, F.prints(), 5n) ==
    F.Grade{True{}, 5n, F.Plan{28n, 1n}, F.Plan{28n, 1n}} : F.Grade}:
  {==}

def counted_5() -> {F.grade(~F.counted, F.prints(), 5n) ==
    F.Grade{False{}, 5n, F.Plan{28n, 1n}, F.Plan{24n, 1n}} : F.Grade}:
  {==}

def searched_6() -> {F.grade(~F.rising, F.prints(), 6n) ==
    F.Grade{False{}, 6n, F.Plan{35n, 1n}, F.Plan{32n, 1n}} : F.Grade}:
  {==}

def counted_6() -> {F.grade(~F.counted, F.prints(), 6n) ==
    F.Grade{False{}, 6n, F.Plan{35n, 1n}, F.Plan{28n, 1n}} : F.Grade}:
  {==}

def searched_7() -> {F.grade(~F.rising, F.prints(), 7n) ==
    F.Grade{True{}, 7n, F.Plan{40n, 1n}, F.Plan{40n, 1n}} : F.Grade}:
  {==}

def counted_7() -> {F.grade(~F.counted, F.prints(), 7n) ==
    F.Grade{False{}, 7n, F.Plan{40n, 1n}, F.Plan{32n, 1n}} : F.Grade}:
  {==}

def searched_8() -> {F.grade(~F.rising, F.prints(), 8n) ==
    F.Grade{False{}, 8n, F.Plan{45n, 1n}, F.Plan{40n, 1n}} : F.Grade}:
  {==}

def stretched_8() -> {F.grade(~F.stretched, F.prints(), 8n) ==
    F.Grade{False{}, 8n, F.Plan{45n, 1n}, F.Plan{42n, 1n}} : F.Grade}:
  {==}

def counted_8() -> {F.grade(~F.counted, F.prints(), 8n) ==
    F.Grade{False{}, 8n, F.Plan{45n, 1n}, F.Plan{36n, 1n}} : F.Grade}:
  {==}

def searched_9() -> {F.grade(~F.rising, F.prints(), 9n) ==
    F.Grade{False{}, 9n, F.Plan{54n, 1n}, F.Plan{40n, 1n}} : F.Grade}:
  {==}

def stretched_9() -> {F.grade(~F.stretched, F.prints(), 9n) ==
    F.Grade{False{}, 9n, F.Plan{54n, 1n}, F.Plan{42n, 1n}} : F.Grade}:
  {==}

def counted_9() -> {F.grade(~F.counted, F.prints(), 9n) ==
    F.Grade{False{}, 9n, F.Plan{54n, 1n}, F.Plan{40n, 1n}} : F.Grade}:
  {==}

def searched_10() -> {F.grade(~F.rising, F.prints(), 10n) ==
    F.Grade{False{}, 10n, F.Plan{60n, 1n}, F.Plan{44n, 1n}} : F.Grade}:
  {==}

def counted_10() -> {F.grade(~F.counted, F.prints(), 10n) ==
    F.Grade{False{}, 10n, F.Plan{60n, 1n}, F.Plan{44n, 1n}} : F.Grade}:
  {==}

# Law.works as it stands, with two inlets an item allowed.
def loose_1() -> {F.grade(~F.bare, F.wide_prints(), 1n) == F.Grade{False{}, 1n, F.Plan{8n, 1n}, F.Plan{6n, 1n}} : F.Grade}:
  {==}

def loose_10() -> {F.grade(~F.bare, F.wide_prints(), 10n) == F.Grade{False{}, 10n, F.Plan{56n, 1n}, F.Plan{42n, 1n}} : F.Grade}:
  {==}
