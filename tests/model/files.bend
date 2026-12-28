import Base
import ../../model/BlockFile.bend as Msch
import ../../model/BlockPlace.bend as S
import ../../model/Blocks.bend as B
import ../../model/Files.bend as W
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/Rate.bend as R
import ../../model/Supply.bend as Supply
import ./law.bend as D

# Checked by --verdict.

# The filed prints can be handed over
# -----------------------------------
#
# The file format can say each of them and a paste builds it as it is.

def fit(d: B.Design) -> Data:
  W.Yes(W.ready(S.layout(d)))

def fit_4x2() -> fit(D.p_4x2()):
  {==}

def fit_k2_4x3() -> fit(D.p_k2_4x3()):
  {==}

def fit_k2_6x2() -> fit(D.p_k2_6x2()):
  {==}

def fit_k3_9x2() -> fit(D.p_k3_9x2()):
  {==}

def fit_k3_6x3() -> fit(D.p_k3_6x3()):
  {==}

def fit_k4_6x4() -> fit(D.p_k4_6x4()):
  {==}

def fit_k5_7x4() -> fit(D.p_k5_7x4()):
  {==}

def fit_k6_7x5() -> fit(D.p_k6_7x5()):
  {==}

def fit_k7_8x5() -> fit(D.p_k7_8x5()):
  {==}

def fit_k8_9x5() -> fit(D.p_k8_9x5()):
  {==}

def fit_k9_9x6() -> fit(D.p_k9_9x6()):
  {==}

def fit_k10_10x6() -> fit(D.p_k10_10x6()):
  {==}

def fit_k2_cost126() -> fit(D.p_k2_cost126()):
  {==}

def fit_k2_cost127() -> fit(D.p_k2_cost127()):
  {==}

def fit_bridge_end() -> fit(D.p_bridge_end()):
  {==}

# The one print there that is not legal is refused, and rightly: a paste links
# its two open phase conveyors and turns one of them.
def joined_not_ready() -> {W.ready(S.layout(D.p_joined())) == False{} : Bool}:
  {==}

# The bytes of the 4 x 2 print, through the law.
def bytes_4x2() -> {Msch.decode(Msch.encode(S.layout(D.p_4x2()))) == Some{S.layout(D.p_4x2())} : Msch.Print()} &
    {S.built(S.layout(D.p_4x2())) == S.layout(D.p_4x2()) : B.Layout}:
  W.bytes_back(S.layout(D.p_4x2()), {==})

# What does not pass
# ------------------

def at(b: B.Block, x: Nat, y: Nat) -> B.Tile:
  B.Tile{b, x, y, Game.East{}, None{}, None{}, []}

# A smelter, with a conveyor and a second smelter over its tiles.
def heap() -> B.Layout:
  B.Layout{4n, 4n, [at(B.Smelter{}, 0n, 0n), at(B.Conveyor{}, 1n, 1n), at(B.Smelter{}, 1n, 1n)]}

def heap_not_ready() -> {W.ready(heap()) == False{} : Bool}:
  {==}

# The file spans 3 x 3 tiles and costs three blocks. The paste builds the first
# smelter alone, so measured by what it builds the file is worth more.
def heap_own() -> {W.area(W.Own{}, heap()) == 9n : Nat}:
  {==}

def heap_built() -> {W.area(W.Built{}, heap()) == 4n : Nat}:
  {==}

def heap_dearer() -> {Nat.is_lt(W.cost(W.Built{}, heap()), W.cost(W.Own{}, heap())) == True{} : Bool}:
  {==}

# A block no file can hold.
def edge() -> {W.ready(B.Layout{1n, 1n, [at(B.Void{}, 0n, 0n)]}) == False{} : Bool}:
  {==}

# The same kind of verdict
# ------------------------

type Shape is Data:
  Sure{}
  Between{}
  Limit{}
  Never{}
  Lacking{}
  Nothing{}

def kind(-m: W.Measure, -Works: F.Rule(), -q: R.Request, v: W.Verdict(m, Works, q)) -> Shape:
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

# A certain winner that passes the check stays certain, for every rule.
def sure_stays(+m: W.Measure, -Works: F.Rule(), +q: R.Request, w: Works(q, D.p_4x2(), 1n),
    floor: F.Floor(Works, q, F.Plan{F.area(D.p_4x2()), 1n})) ->
    {kind(m, Works, q, W.from_final(m, Works, q, Inl{(D.p_4x2(), (1n, ({==}, (w, floor))))})) == Sure{} : Shape}:
  {==}

# One that doesn't pass leaves its limit.
def heaped() -> B.Design:
  B.Design{heap(), [], [], []}

def sure_falls(+m: W.Measure, -Works: F.Rule(), +q: R.Request, w: Works(q, heaped(), 1n),
    floor: F.Floor(Works, q, F.Plan{F.area(heaped()), 1n})) ->
    {kind(m, Works, q, W.from_final(m, Works, q, Inl{(heaped(), (1n, ({==}, (w, floor))))})) == Limit{} : Shape}:
  {==}

def gap_stays(+m: W.Measure, -Works: F.Rule(), +q: R.Request, w: Works(q, D.p_4x2(), 1n), floor: F.Floor(Works, q, F.Plan{6n, 1n})) ->
    {kind(m, Works, q, W.from_final(m, Works, q, Inr{Inl{(D.p_4x2(), (1n, (F.Plan{6n, 1n}, ({==}, (w, (floor, {==}))))))}})) ==
      Between{} : Shape}:
  {==}

# The bytes of a certain answer are the encoded layout, its ports beside it.
def file_of(-m: W.Measure, -Works: F.Rule(), -q: R.Request, c: W.Certain(m, Works, q)) -> W.Entry:
  (e, rest) = c
  e

def hands_over(+m: W.Measure, -Works: F.Rule(), +q: R.Request, w: Works(q, D.p_4x2(), 1n),
    floor: F.Floor(Works, q, F.Plan{F.area(D.p_4x2()), 1n})) ->
    {file_of(m, Works, q, W.certain_files(m, Works, q, (D.p_4x2(), (1n, ({==}, (w, floor)))), {==})) ==
      W.entry(D.p_4x2(), 1n) : W.Entry}:
  {==}

# From the arguments of Final.answer, one request per other case.
def Tables(+q: R.Request) -> Type:
  Supply.Fits(q) -> F.Serves(W.Filing(F.spread), q, F.prints())

def shows(+m: W.Measure, +q: R.Request, yield: F.Yield(F.powered), size: F.Size(F.spread, F.powered, F.counted), serve: Tables(q)) ->
    Shape:
  kind(m, F.spread, q,
    W.answer(~F.powered, ~F.counted, ~F.counted_rises, m, F.spread, F.spread_strict(), yield, size, q, F.prints(), serve))

def no_coal() -> R.Request:
  R.Request{R.Rate{0n, 0n}, R.Rate{0n, 0n}, R.Rate{4n, 0n}}

def never(+m: W.Measure, y: F.Yield(F.powered), z: F.Size(F.spread, F.powered, F.counted), s: Tables(no_coal())) ->
    {shows(m, no_coal(), y, z, s) == Never{} : Shape}:
  {==}

def short() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{1n, 0n}, R.Rate{3n, 0n}}

def lacking(+m: W.Measure, y: F.Yield(F.powered), z: F.Size(F.spread, F.powered, F.counted), s: Tables(short())) ->
    {shows(m, short(), y, z, s) == Lacking{} : Shape}:
  {==}

def idle() -> R.Request:
  R.Request{R.Rate{0n, 0n}, R.Rate{1n, 0n}, R.Rate{2n, 0n}}

def nothing(+m: W.Measure, y: F.Yield(F.powered), z: F.Size(F.spread, F.powered, F.counted), s: Tables(idle())) ->
    {shows(m, idle(), y, z, s) == Nothing{} : Shape}:
  {==}

# Any request that needs two smelters, with the counting law alone: the file of
# the chosen print is best among all files, by what each of them builds.
def two_certain(y: F.Yield(F.powered), z: F.Size(F.spread, F.powered, F.counted), +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate,
    +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat},
    serve: F.Served(W.Filing(F.spread), F.ask(a, p, c, s), F.choose([F.row(2n, 12n), F.row(3n, 18n)], 2n, F.row(1n, 8n)))) ->
    W.Certain(W.Built{}, F.spread, F.ask(a, p, c, s)):
  W.certain_for(~F.powered, ~F.counted, ~F.counted_rises, W.Built{}, F.spread, F.spread_strict(), y, z, a, p, c, s, F.row(1n, 8n),
    [F.row(2n, 12n), F.row(3n, 18n)], 2n, need, {==}, serve)
