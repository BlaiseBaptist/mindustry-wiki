import Base
import ../../model/BlockFile.bend as File
import ../../model/BlockPlace.bend as Pl
import ../../model/Blocks.bend as B
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Supply.bend as Supply
import ../../model/Table.bend as X
import ../../model/Yield.bend as Y
import ./law.bend as Filed

# The designs are the filed ones of law.bend with the request's rates: q is any
# request and n any number of copies.
def rated(d: B.Design, +q: R.Request, +n: Nat) -> B.Design:
  L.supplied(d, [L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}), L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{})])

def filed_1(+q: R.Request, +n: Nat) -> {X.design(1n, q, n) == rated(Filed.p_4x2(), q, n) : B.Design}:
  {==}

def filed_2(+q: R.Request, +n: Nat) -> {X.design(2n, q, n) == rated(Filed.p_k2_cost127(), q, n) : B.Design}:
  {==}

def filed_3(+q: R.Request, +n: Nat) -> {X.design(3n, q, n) == rated(Filed.p_k3_cost185(), q, n) : B.Design}:
  {==}

def filed_4(+q: R.Request, +n: Nat) -> {X.design(4n, q, n) == rated(Filed.p_k4_cost277(), q, n) : B.Design}:
  {==}

def filed_5(+q: R.Request, +n: Nat) -> {X.design(5n, q, n) == rated(Filed.p_k5_7x4(), q, n) : B.Design}:
  {==}

def filed_6(+q: R.Request, +n: Nat) -> {X.design(6n, q, n) == rated(Filed.p_k6_7x5(), q, n) : B.Design}:
  {==}

def filed_7(+q: R.Request, +n: Nat) -> {X.design(7n, q, n) == rated(Filed.p_k7_8x5(), q, n) : B.Design}:
  {==}

def filed_8(+q: R.Request, +n: Nat) -> {X.design(8n, q, n) == rated(Filed.p_k8_9x5(), q, n) : B.Design}:
  {==}

def filed_9(+q: R.Request, +n: Nat) -> {X.design(9n, q, n) == rated(Filed.p_k9_10x5(), q, n) : B.Design}:
  {==}

# 7 silicon a second with 8 coal and 14 sand: two copies of the print for 3.
def seven() -> R.Request:
  R.Request{R.Rate{7n, 0n}, R.Rate{8n, 0n}, R.Rate{14n, 0n}}

def two_copies() -> {X.copies(3n, seven()) == 2n : Nat}:
  {==}

# Computed, not through the law.
def seven_legal() -> X.Yes(L.legal(X.design(3n, seven(), 2n), M.split(seven(), 1n))):
  {==}

def seven_law() -> X.Yes(L.legal(X.design(3n, seven(), 2n), M.split(seven(), 1n))):
  X.legal(3n, seven(), 2n, {==}, {==}, ({==}, {==}), {==})

# One copy is too few: its sand would be 14 a second on a block that carries 11.
def one_copy_not() -> {L.legal(X.design(3n, seven(), 1n), M.split(seven(), 0n)) == False{} : Bool}:
  {==}

# 13 sand is less than the use.
def dry_not() -> {L.legal(X.design(3n, seven(), 2n),
    M.split(R.Request{R.Rate{7n, 0n}, R.Rate{8n, 0n}, R.Rate{13n, 0n}}, 1n)) == False{} : Bool}:
  {==}

def filed_11(+q: R.Request, +n: Nat) -> {X.design(11n, q, n) == rated(Filed.p_k6_8x4_eight(), q, n) : B.Design}:
  {==}

# 15 a second, ten smelters' worth: no print of its own, so two of the 7x4.
def ten_full() -> X.Yes(L.legal(X.design(5n, R.Request{R.Rate{15n, 0n}, R.Rate{15n, 0n}, R.Rate{30n, 0n}}, 2n),
    M.split(R.Request{R.Rate{15n, 0n}, R.Rate{15n, 0n}, R.Rate{30n, 0n}}, 1n))):
  {==}

def none_for_ten() -> {X.listed(10n) == False{} : Bool}:
  {==}

# Nothing wanted: this design, like any other, is not legal.
def idle_not() -> {L.legal(X.design(1n, R.Request{R.Rate{0n, 0n}, R.Rate{1n, 0n}, R.Rate{2n, 0n}}, 1n),
    R.Request{R.Rate{0n, 0n}, R.Rate{1n, 0n}, R.Rate{2n, 0n}}) == False{} : Bool}:
  {==}

# A sorter that is stored turned is built at East, so its file is not clean.
def turned() -> B.Layout:
  B.Layout{1n, 1n, [B.Tile{B.Sorter{}, 0n, 0n, Game.North{}, None{}, None{}, []}]}

def turned_not() -> {Pl.clean(turned()) == False{} : Bool}:
  {==}

# In the shape Final's theorems take.
def for_loose(+q: R.Request, runs: @k:Nat -> X.Yes(X.listed(k)) -> X.Runs(k, q)) ->
    Y.Wants(q) -> Supply.Fits(q) -> F.Serves(F.loose, q, X.prints()):
  +want => fit => X.serves(q, want, fit, runs)

# The 8x4 at place 11, for its largest rate in one copy and in two.
def low() -> R.Request:
  R.Request{R.Rate{159n, 19n}, R.Rate{8n, 0n}, R.Rate{16n, 0n}}

def low_law() -> X.Yes(L.legal(X.design(11n, low(), 1n), M.split(low(), 0n))):
  X.legal(11n, low(), 1n, {==}, {==}, ({==}, {==}), {==})

def low_copies() -> {X.copies(11n, low()) == 1n : Nat}:
  {==}

def twice_low() -> R.Request:
  R.Request{R.Rate{159n, 9n}, R.Rate{16n, 0n}, R.Rate{32n, 0n}}

def twice_copies() -> {X.copies(11n, twice_low()) == 2n : Nat}:
  {==}

# Its ports are on different blocks.
def low_shares() -> {X.ports_apart(X.base_of(X.chosen(11n))) == True{} : Bool}:
  {==}
