import Base
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./BlockFile.bend as File
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

# The 3x4 of 12 tiles and cost 126 for two smelters, one less than the 2x6, as a
# print for the table: it is placed as it says, both smelters have power, and it
# has one coal inlet and then one sand inlet. It is Edges.print(B.Underflow{},
# M.Sand{}, M.Coal{}, ..) of claude/bend2-cost ca560b8 with the inlets in the order
# of KeepUp.TwoPorts.
#
#     N .      N  node, O  the outlet belt (west)
#     O S S    S  the smelters: S2 at (1,2), S1 at (0,0)
#     . S S    G  an underflow gate: coal comes in here from the east
#     S S G    C  a conveyor north to the gate: sand comes in here
#     S S C
#
# Its sand inlet is a plain conveyor. It carries the 4 a second that 2 silicon a
# second use, not the 6 of two smelters at full speed. So Table.Good(2n, _), which
# asks for the 6, is false (not_good), and what holds in its place is Table.Core for
# requests of up to 40 units of 1/20 silicon a second, 2 a second (core).
#
# AnyUp.AnyUp says that a print keeps up at every rate up to a top. That is false for
# this one: it fails up to 11/7 silicon a second (Edges.bend of the same commit).
# AnyFrom is the same claim with a lower end.

def two() -> Tb.Print:
  Tb.Print{12n, 126n, B.Design{B.Layout{3n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{2n, 1n, Game.East{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{2n, 0n, Game.South{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{0n, 2n, Game.West{}}],
    [Game.Link{0n, 3n}]}}

def ports() -> K.TwoPorts(two()):
  ({==}, c => s => {==})

# ---- Core ----
# The kernel's fuel is per def, so each check has its own.

def area() -> {F.area(Tb.base_of(two())) == Tb.area_in(two()) : Nat}:
  {==}

def cost() -> {F.cost(Tb.base_of(two())) == Tb.cost_in(two()) : Nat}:
  {==}

def in_range() -> M.Yes(File.in_range(Tb.layout_in(two()))):
  {==}

def clean() -> M.Yes(Pl.clean(Tb.layout_in(two()))):
  {==}

def carried() -> R.Le(Tb.rate(40n), Tb.first_cap(Tb.base_of(two()))) & R.Le(R.scale(2n, Tb.rate(40n)), Tb.second_cap(Tb.base_of(two()))):
  ({==}, {==})

def lit() -> Tb.Lit(2n, two()):
  coal => sand => ({==}, {==})

def sound() -> Tb.Sound(two()):
  w => c => s => e => e

def apart() -> Tb.Apart(two()):
  coal => sand => {==}

def core() -> Tb.Core(40n, 2n, two()):
  (area(), (cost(), (in_range(), (clean(), (carried(), (lit(), sound()))))))

# ---- Not Good ----

def not_good(g: Tb.Good(2n, two())) -> Empty:
  (t, r) = g
  (a, b) = t
  (c, d) = b
  (e, f) = d
  (h, i) = f
  (j, k) = i
  A.false_true(k)

# ---- The claim ----

# AnyUp.AnyUp from the rate low on.
def AnyFrom(+p: Tb.Print, +low: R.Rate, +top: R.Rate) -> Type:
  @+r:R.Rate -> @+some:Tb.positive(r) -> @+from:R.Le(low, r) -> @+le:R.Le(r, top) ->
    @+c:R.Rate -> @+s:R.Rate -> @+h:K.Enough(Tb.base_of(p), r, c, s) ->
    @+gc:R.Rate -> @+gd:R.Rate -> @+g:K.Enough(Tb.base_of(p), r, gc, gd) ->
    @+fit:M.Yes(S.suits(L.inlets(Tb.made(p, c, s)), L.inlets(Tb.made(p, gc, gd)))) -> @+l:B.Luck ->
      Up.SteadyAny(K.begin(p, c, s, M.Nominal{}, l), K.begin(p, c, s, M.Float{}, l), r, S.asked(Tb.made(p, gc, gd)))

# From 30/19 to 2 silicon a second.
def least() -> R.Rate:
  R.Rate{30n, 18n}

def most() -> R.Rate:
  R.Rate{2n, 0n}
