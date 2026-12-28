import Base
import ./Arith.bend as A

# How many copies can be best, under the score
#   width * height * copies * 1.2^(copies - 1)   (lowest wins, ties to fewer copies).
#
# Nothing here looks at a layout. The only fact about prints that is used is the
# hypothesis `floor`: a print in which k smelters run covers at least 6k tiles
# (4 for the smelter, 2 for its own coal and sand inlet belts). Everything else
# is arithmetic, so the result holds for any stronger floor too.
#
# 1.2 = 6 / 5, so scores are compared after clearing the powers of 5.

def pow5(n: Nat) -> Nat:
  match n:
    case 0n:
      1n
    case 1n+p:
      Nat.mul(5n, pow5(p))

def pow6(n: Nat) -> Nat:
  match n:
    case 0n:
      1n
    case 1n+p:
      Nat.mul(6n, pow6(p))

def pow_le(+n: Nat) -> {Nat.is_le(pow5(n), pow6(n)) == True{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n++p:
      A.mul_le_mul(5n, 6n, pow5(p), pow6(p), {==}, pow_le(p))

# (a * b) * c = b * (a * c)
def left_swap(+a: Nat, +b: Nat, +c: Nat) ->
    {Nat.mul(Nat.mul(a, b), c) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(Nat.mul(b, a), c), Nat.mul(b, Nat.mul(a, c)),
    Equal.cong(Nat, Nat, z => Nat.mul(z, c), Nat.mul(a, b), Nat.mul(b, a), A.mul_comm(a, b)),
    A.mul_assoc(b, a, c))

# a * (b * c) = b * (a * c)
def mul_left_comm(+a: Nat, +b: Nat, +c: Nat) ->
    {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c), Nat.mul(b, Nat.mul(a, c)),
    Equal.sym(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), A.mul_assoc(a, b, c)),
    left_swap(a, b, c))

# (a * b) * c = (a * c) * b
def right_comm(+a: Nat, +b: Nat, +c: Nat) ->
    {Nat.mul(Nat.mul(a, b), c) == Nat.mul(Nat.mul(a, c), b) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, c), b),
    A.mul_assoc(a, b, c),
    Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(a, Nat.mul(c, b)), Nat.mul(Nat.mul(a, c), b),
      Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(b, c), Nat.mul(c, b), A.mul_comm(b, c)),
      Equal.sym(Nat, Nat.mul(Nat.mul(a, c), b), Nat.mul(a, Nat.mul(c, b)), A.mul_assoc(a, c, b))))

# 36 K <= 6 y when 6 K <= y.
def six_times(+K: Nat, +y: Nat, +big: {Nat.is_le(Nat.mul(6n, K), y) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(36n, K), Nat.mul(6n, y)) == True{} : Bool}:
  %Equal.sym(Nat, Nat.mul(Nat.mul(6n, 6n), K), Nat.mul(6n, Nat.mul(6n, K)), A.mul_assoc(6n, 6n, K)) :
    {Nat.is_le(_, Nat.mul(6n, y)) == True{} : Bool}
  A.mul_le_mul_l(6n, Nat.mul(6n, K), y, big)

# x and y are total areas: x of the answer with fewer copies, y of the rival
# with 1 + t more. If 5x <= 36K and 6K <= y then x * 5^(1+t) <= y * 6^(1+t).
def core(+x: Nat, +y: Nat, +K: Nat, +t: Nat,
    small: {Nat.is_le(Nat.mul(5n, x), Nat.mul(36n, K)) == True{} : Bool},
    +big: {Nat.is_le(Nat.mul(6n, K), y) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(x, pow5(1n+t)), Nat.mul(y, pow6(1n+t))) == True{} : Bool}:
  %left_swap(5n, x, pow5(t)) : {Nat.is_le(_, Nat.mul(y, pow6(1n+t))) == True{} : Bool}
  %left_swap(6n, y, pow6(t)) : {Nat.is_le(Nat.mul(Nat.mul(5n, x), pow5(t)), _) == True{} : Bool}
  A.le_trans(Nat.mul(Nat.mul(5n, x), pow5(t)), Nat.mul(Nat.mul(36n, K), pow6(t)),
    Nat.mul(Nat.mul(6n, y), pow6(t)),
    A.mul_le_mul(Nat.mul(5n, x), Nat.mul(36n, K), pow5(t), pow6(t), small, pow_le(t)),
    A.mul_le_mul_r(Nat.mul(36n, K), Nat.mul(6n, y), pow6(t), six_times(K, y, big)))

def rival_area.swap(+d: Nat, +k: Nat, +b: Nat,
    +floor: {Nat.is_le(Nat.mul(6n, k), b) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(6n, Nat.mul(d, k)), Nat.mul(d, b)) == True{} : Bool}:
  %mul_left_comm(d, 6n, k) : {Nat.is_le(_, Nat.mul(d, b)) == True{} : Bool}
  A.mul_le_mul_l(d, Nat.mul(6n, k), b, floor)

# d copies of a print with k smelters and area b cover at least 6K tiles when
# they hold K smelters between them.
def rival_area(+K: Nat, +d: Nat, +k: Nat, +b: Nat,
    +floor: {Nat.is_le(Nat.mul(6n, k), b) == True{} : Bool},
    +enough: {Nat.is_le(K, Nat.mul(d, k)) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(6n, K), Nat.mul(d, b)) == True{} : Bool}:
  A.le_trans(Nat.mul(6n, K), Nat.mul(6n, Nat.mul(d, k)), Nat.mul(d, b),
    A.mul_le_mul_l(6n, K, Nat.mul(d, k), enough),
    rival_area.swap(d, k, b, floor))

# FEWER COPIES WIN BELOW 7.2 TILES A SMELTER.
# The answer: c copies of a print of area a. The request needs K smelters.
# The rival: c + 1 + t copies of a print of area b in which k smelters run.
#   floor   the rival print covers at least 6k tiles
#   enough  the rival's copies hold the K smelters
#   small   the answer's total area is at most 7.2 K   (5 * c * a <= 36 * K)
# Then c*a * 1.2^(c-1) <= (c+1+t)*b * 1.2^(c+t), written without fractions:
#   c*a * 5^(1+t) <= (c+1+t)*b * 6^(1+t).
def fewer_copies_win(+c: Nat, +a: Nat, +t: Nat, +K: Nat, +k: Nat, +b: Nat,
    +floor: {Nat.is_le(Nat.mul(6n, k), b) == True{} : Bool},
    +enough: {Nat.is_le(K, Nat.mul(Nat.add(c, 1n+t), k)) == True{} : Bool},
    small: {Nat.is_le(Nat.mul(5n, Nat.mul(c, a)), Nat.mul(36n, K)) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(Nat.mul(c, a), pow5(1n+t)),
      Nat.mul(Nat.mul(Nat.add(c, 1n+t), b), pow6(1n+t))) == True{} : Bool}:
  core(Nat.mul(c, a), Nat.mul(Nat.add(c, 1n+t), b), K, t, small,
    rival_area(K, Nat.add(c, 1n+t), k, b, floor, enough))

# THE SAME FOR ANY FLOOR. `f` is the number of tiles every running smelter is
# known to cost: 6 for prints of smelters, belts and nodes (above), 4 when
# every Distribution block is allowed (a smelter covers 4 tiles), or whatever
# a stronger counting bound gives after scaling.

def rival_area_f.swap(+f: Nat, +d: Nat, +k: Nat, +b: Nat,
    +floor: {Nat.is_le(Nat.mul(f, k), b) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(f, Nat.mul(d, k)), Nat.mul(d, b)) == True{} : Bool}:
  %mul_left_comm(d, f, k) : {Nat.is_le(_, Nat.mul(d, b)) == True{} : Bool}
  A.mul_le_mul_l(d, Nat.mul(f, k), b, floor)

# d copies of a print with k smelters and area b cover at least f*K tiles.
def rival_area_f(+f: Nat, +K: Nat, +d: Nat, +k: Nat, +b: Nat,
    +floor: {Nat.is_le(Nat.mul(f, k), b) == True{} : Bool},
    +enough: {Nat.is_le(K, Nat.mul(d, k)) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(f, K), Nat.mul(d, b)) == True{} : Bool}:
  A.le_trans(Nat.mul(f, K), Nat.mul(f, Nat.mul(d, k)), Nat.mul(d, b),
    A.mul_le_mul_l(f, K, Nat.mul(d, k), enough),
    rival_area_f.swap(f, d, k, b, floor))

# If 5x <= 6m and m <= y then x * 5^(1+t) <= y * 6^(1+t).
def core_f(+x: Nat, +y: Nat, +m: Nat, +t: Nat,
    small: {Nat.is_le(Nat.mul(5n, x), Nat.mul(6n, m)) == True{} : Bool},
    +big: {Nat.is_le(m, y) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(x, pow5(1n+t)), Nat.mul(y, pow6(1n+t))) == True{} : Bool}:
  %left_swap(5n, x, pow5(t)) : {Nat.is_le(_, Nat.mul(y, pow6(1n+t))) == True{} : Bool}
  %left_swap(6n, y, pow6(t)) : {Nat.is_le(Nat.mul(Nat.mul(5n, x), pow5(t)), _) == True{} : Bool}
  A.le_trans(Nat.mul(Nat.mul(5n, x), pow5(t)), Nat.mul(Nat.mul(6n, m), pow6(t)),
    Nat.mul(Nat.mul(6n, y), pow6(t)),
    A.mul_le_mul(Nat.mul(5n, x), Nat.mul(6n, m), pow5(t), pow6(t), small, pow_le(t)),
    A.mul_le_mul_r(Nat.mul(6n, m), Nat.mul(6n, y), pow6(t), A.mul_le_mul_l(6n, m, y, big)))

# FEWER COPIES WIN BELOW 1.2 * f TILES A SMELTER.
#   floor   a rival print in which k smelters run covers at least f*k tiles
#   enough  the rival's c + 1 + t copies hold the K smelters
#   small   the answer's total area c*a is at most 1.2 * f * K
# Then c*a * 5^(1+t) <= (c+1+t)*b * 6^(1+t): the rival does not score lower.
def fewer_copies_win_f(+f: Nat, +c: Nat, +a: Nat, +t: Nat, +K: Nat, +k: Nat, +b: Nat,
    +floor: {Nat.is_le(Nat.mul(f, k), b) == True{} : Bool},
    +enough: {Nat.is_le(K, Nat.mul(Nat.add(c, 1n+t), k)) == True{} : Bool},
    small: {Nat.is_le(Nat.mul(5n, Nat.mul(c, a)), Nat.mul(6n, Nat.mul(f, K))) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(Nat.mul(c, a), pow5(1n+t)),
      Nat.mul(Nat.mul(Nat.add(c, 1n+t), b), pow6(1n+t))) == True{} : Bool}:
  core_f(Nat.mul(c, a), Nat.mul(Nat.add(c, 1n+t), b), Nat.mul(f, K), t, small,
    rival_area_f(f, K, Nat.add(c, 1n+t), k, b, floor, enough))
