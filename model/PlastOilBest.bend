import Base
import ./Arith.bend as A
import ./ChainWays.bend as Wy
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenGiftRecipes.bend as Rs
import ./GenGifts.bend as Gf
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenSprings.bend as Sp
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PlastOilBoth.bend as Bo
import ./PlastOilSize.bend as Z
import ./Ports.bend as P
import ./Rate.bend as R

# Plastanium with its own oil, from titanium and spore pods: no answer in any number of
# copies scores less than one copy of 12 tiles (oil_floor), and no copy has fewer
# (oil_twelve), whatever pipes, springs and nodes it has. Nothing is open in these. The
# 4x3 below (tests/fixtures/banks/plastoil/k1-4x3.json) has 12 tiles; it is the best
# answer (own_oil) with TWO ARGUMENTS: Runs, that it keeps up at every rate up to 1 a
# second, and Presses, that its spore press finishes the crafts for that.
# PlastOilFirst proves both and gives the law without them (PlastOilFirst.best).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# w plastanium a second; bs: what there is of titanium, plastanium and pods a second;
# there: liquids from outside.
def deal(+w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>) -> Gf.Deal:
  Gf.Deal{W.Order{Bo.ask(w, bs), Rs.plastanium_from_spores_drinks(), there}, Rs.plastanium_from_spores_full(), [], Rs.plastanium_from_spores_gifts()}

def four_three() -> G.Design:
  G.Design{G.Layout{4n, 3n, [
      G.Tile{G.Factory{Rs.plastanium_compressor_in_plastanium_from_spores()}, 2n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 2n, 2n, Game.South{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 1n, 2n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 0n}]},
      G.Tile{G.Factory{Rs.spore_press_in_plastanium_from_spores()}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 0n, 2n, Game.South{}, None{}, None{}, []}]},
    [G.Inlet{2n, 2n, Game.North{}, 0n, R.Rate{2n, 0n}},
     G.Inlet{0n, 2n, Game.North{}, 2n, R.Rate{5n, 1n}}],
    [P.Outlet{3n, 2n, Game.East{}}],
    [Game.Link{1n, 2n}]}

def items() -> U.Print:
  U.Print{12n, 411n, four_three()}

def own() -> Sp.Print:
  Sp.Print{items(), [], [], [], None{}}

def one() -> R.Rate:
  R.Rate{1n, 0n}

# ---- The limit ----

def twelve(m: Nat) -> Nat:
  12n

def least(m: Nat) -> Yes(Nat.is_le(twelve(1n), twelve(1n+m))):
  {==}

def from_legal(w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +e: Nat, +want: U.positive(w), +two: Yes(Z.both_kinds(d)), +h: Yes(L.legal(d, L.split(Bo.ask(w, bs), e)))) -> Yes(Nat.is_le(12n, X.area(d))):
  match w:
    case R.Rate{+a, +p}:
      Z.twelve(d, L.wanted_of(L.split(Bo.ask(R.Rate{a, p}, bs), e)), L.shares(bs, e), want, two, h)

def dry_twelve(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), h: L.works(Bo.ask(w, bs), d, n), g: Gf.keeps_giving(Rs.plastanium_from_spores_gifts(), Bo.ask(w, bs), d, n)) -> Yes(Nat.is_le(12n, X.area(d))):
  (+le, k) = h
  from_legal(w, bs, d, Nat.sub(n, 1n), want, Bo.both(w, bs, d, n, want, le, (le, k), g), le)

# EVERY COPY OF EVERY ANSWER HAS 12 TILES OR MORE. w: any rate that is asked for, not zero; e: a
# print with any pipes, sources and springs that serves it in n copies.
law oil_twelve:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +e: Sp.Own
  for +n: Nat
  for +want: U.positive(w)
  for h: Gf.works(deal(w, bs, there), e, n)
  Yes(Nat.is_le(12n, Sp.area(e)))

def oil_twelve(w, bs, there, e, n, want, h):
  (pipes, rest) = h
  (work, gives) = rest
  A.le_trans(12n, X.area(Sp.dry_of(e)), Sp.area(e), dry_twelve(w, bs, Sp.dry_of(e), n, want, work, gives), Sp.dry_area(e))

def lowest_one() -> {F.lowest(~twelve, 1n) == F.Plan{12n, 1n} : F.Plan}:
  {==}

def rival(+w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +e: Sp.Own, c: Nat, +want: U.positive(w), pc: Yes(Nat.is_lt(0n, c)), h: Gf.works(deal(w, bs, there), e, c)) -> F.Beats(F.Plan{12n, 1n}, F.Plan{Sp.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{12n, 1n}, F.Plan{Sp.area(e), 0n}), A.false_true(pc))
    case 1n++k:
      F.beats_trans(F.Plan{12n, 1n}, F.Plan{12n, 1n+k}, F.Plan{Sp.area(e), 1n+k},
        (%lowest_one() : F.Beats(_, F.Plan{12n, 1n+k}); F.lowest_holds(~twelve, ~least, 1n, k, {==})),
        F.bigger(12n, Sp.area(e), 1n+k, oil_twelve(w, bs, there, e, 1n+k, want, h)))

# NO ANSWER SCORES LESS than one copy of 12 tiles, whatever rate is asked for.
law oil_floor:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +want: U.positive(w)
  Gf.Floor(deal(w, bs, there), F.Plan{12n, 1n})

def oil_floor(w, bs, there, want):
  e => c => pc => h => rival(w, bs, there, e, c, want, pc, h)

# NO RIVAL IS FORGOTTEN: with titanium and spore pods from outside, the machines that can
# take part, those with liquids too, are just the two of the recipe. (Oil from outside
# would do without a press: that is another request, PlastBest of claude/bend2-plast.)
law listed:
  Yes(Wy.same(Wy.names(Wy.ways(Wy.all(), [6n, 13n], 10n)), Wy.called(G.makers_of(Rs.plastanium_from_spores()))))

def listed():
  {==}

# ---- The 4x3 ----

# The two arguments: the 4x3 keeps up at every rate up to 1 a second, and its press does
# the crafts for it.
def Runs() -> Type:
  U.AnyUp(Rs.plastanium_from_spores(), items(), one())

def Presses() -> Type:
  Gf.AnyGive(Rs.plastanium_from_spores_gifts(), Rs.plastanium_from_spores(), items(), one())

def core() -> C.Core(Rs.plastanium_from_spores(), items(), one()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.plastanium_from_spores(), items()):
  r => {==}

def laid(+w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>) -> Gf.Laid(deal(w, bs, there), own(), one()):
  r => {==}

# THE BEST ANSWER FOR ONE COMPRESSOR WITH ITS OWN SPORE PRESS, given Runs and Presses. w: the
# rate that is asked for, up to 1 a second. fit: enough titanium and pods for it.
law own_oil:
  for runs: Runs()
  for presses: Presses()
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(Bo.ask(w, bs))
  for +water: Gf.Water(deal(w, bs, there), own(), 1n)
  for +le: R.Le(w, R.scale(1n, one()))
  Gf.Best(deal(w, bs, there), Gf.design_of(deal(w, bs, there), own(), 1n), 1n)

def own_oil(runs, presses, w, bs, there, want, fit, water, le):
  Gf.best_print(own(), one(), deal(w, bs, there), 1n, want, le,
    Gf.copies_work(own(), one(), deal(w, bs, there), core(), still(), laid(w, bs, there), runs, presses, 1n, want, fit, water, le),
    F.Plan{12n, 1n}, {==}, oil_floor(w, bs, there, want))

def its_area() -> {Sp.print_area(own()) == 12n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(items())) == 411n : Nat}:
  {==}
