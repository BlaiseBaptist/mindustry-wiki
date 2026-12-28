import Base
import ../../model/BlockFile.bend as File
import ../../model/BlockPlace.bend as Pl
import ../../model/Blocks.bend as B
import ../../model/Final.bend as F
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Supply.bend as Supply
import ../../model/Table.bend as X
import ../../model/Yield.bend as Y
import ./law.bend as Filed

# A second print for two smelters: k2_6x2, for 129. The table has the 2x6 for
# 127. If this one is proved to run first, `serves` below takes it.

def two() -> X.Print:
  X.Print{12n, 129n, Filed.p_k2_6x2()}

# The row checks: the terms of tiles_2, lit_2, sound_2 and apart_2 in Table.bend.
def tiles() -> X.Tiles(2n, two()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> X.Lit(2n, two()):
  coal => sand => ({==}, {==})

def sound() -> X.Sound(two()):
  w => c => s => e => e

def apart() -> X.Apart(two()):
  coal => sand => {==}

def good() -> X.Good(2n, two()):
  (tiles(), (lit(), (sound(), apart())))

# What follows from them.
def legal(+q: R.Request, +n: Nat, +want: Y.Wants(q), fit: Supply.Fits(q), +enough: Y.Enough(q, Nat.mul(n, 2n))) ->
    X.Yes(L.legal(X.design_of(two(), q, n), M.split(q, Nat.sub(n, 1n)))):
  X.legal_good(2n, two(), good(), q, n, want, fit, enough)

def area(+coal: R.Rate, +sand: R.Rate) -> {F.area(X.made(two(), coal, sand)) == 12n : Nat}:
  X.area_good(2n, two(), good(), coal, sand)

def cost(+coal: R.Rate, +sand: R.Rate) -> {F.cost(X.made(two(), coal, sand)) == 129n : Nat}:
  X.cost_good(2n, two(), good(), coal, sand)

def powered(+coal: R.Rate, +sand: R.Rate) -> {Y.powered(X.made(two(), coal, sand)) == 2n : Nat}:
  X.powered_good(2n, two(), good(), coal, sand)

def file() -> {File.decode(File.encode(X.layout_in(two()))) == Some{X.layout_in(two())} : File.Print()}:
  File.round(X.layout_in(two()), X.in_range_good(2n, two(), good()))

def built() -> {Pl.built(X.layout_in(two())) == X.layout_in(two()) : B.Layout}:
  Pl.built_same(X.layout_in(two()), X.clean_good(2n, two(), good()))

# Final.Serves for the same table with this print for two smelters.
def Rest(+k: Nat, +q: R.Request) -> Type:
  X.Yes(X.listed(k)) -> X.Yes(Bool.not(Nat.is_eq(k, 2n))) -> X.Runs(k, q)

def row(+k: Nat, +q: R.Request, +ok: X.Yes(X.listed(k)), +want: Y.Wants(q), fit: Supply.Fits(q), mine: X.RunsOf(2n, two(), q),
  rest: @k:Nat -> Rest(k, q)) -> F.Served(F.loose, q, F.row(k, X.area_at(k))):
  match k:
    case 0n:
      X.served(F.loose, X.loose_milder(), 0n, q, ok, want, fit, rest(0n)(ok)({==}))
    case 1n:
      X.served(F.loose, X.loose_milder(), 1n, q, ok, want, fit, rest(1n)(ok)({==}))
    case 2n:
      X.served_good(F.loose, X.loose_milder(), 2n, two(), good(), q, ok, want, fit, mine)
    case 3n++r:
      X.served(F.loose, X.loose_milder(), 3n+r, q, ok, want, fit, rest(3n+r)(ok)({==}))

law serves:
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for mine: X.RunsOf(2n, two(), q)
  for rest: @k:Nat -> Rest(k, q)
  F.Serves(F.loose, q, F.prints())

def serves(q, want, fit, mine, rest):
  X.serves_each(F.loose, q, k => ok => row(k, q, ok, want, fit, mine, rest))

# The earlier print for three smelters, for 192. If it is proved to run first,
# X.served_good takes it with three_good.
def three() -> X.Print:
  X.Print{18n, 192n, Filed.p_k3_6x3()}

def three_tiles() -> X.Tiles(3n, three()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def three_lit() -> X.Lit(3n, three()):
  coal => sand => ({==}, {==})

def three_sound() -> X.Sound(three()):
  w => c => s => e => e

def three_apart() -> X.Apart(three()):
  coal => sand => {==}

def three_good() -> X.Good(3n, three()):
  (three_tiles(), (three_lit(), (three_sound(), three_apart())))

# The earlier print for four smelters, for 335. If it is proved to run first,
# X.served_good takes it with four_good.
def four() -> X.Print:
  X.Print{24n, 335n, Filed.p_k4_6x4()}

def four_tiles() -> X.Tiles(4n, four()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def four_lit() -> X.Lit(4n, four()):
  coal => sand => ({==}, {==})

def four_sound() -> X.Sound(four()):
  w => c => s => e => e

def four_apart() -> X.Apart(four()):
  coal => sand => {==}

def four_good() -> X.Good(4n, four()):
  (four_tiles(), (four_lit(), (four_sound(), four_apart())))
