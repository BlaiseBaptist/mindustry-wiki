import Base
import ../../model/Bytes.bend as B

# Unsigned fields are big-endian and leave the rest alone.
def u8() -> {B.read_nat(1n, [255, 7]) == Some{(255n, [7])} : B.Read(Nat)}:
  {==}

def u16() -> {B.read_nat(2n, [1, 2, 9]) == Some{(258n, [9])} : B.Read(Nat)}:
  {==}

def u32() -> {B.read_nat(4n, [0, 0, 1, 0]) == Some{(256n, Nil{})} : B.Read(Nat)}:
  {==}

def write() -> {B.write_nat(4n, 258n) == [0, 0, 1, 2] : +List<U32>}:
  {==}

# Illegal bytes are rejected, never masked, and so is short input.
def illegal() -> {B.read_nat(1n, [256]) == None{} : B.Read(Nat)}:
  {==}

def illegal_low() -> {B.read_nat(2n, [0, 4294967295]) == None{} : B.Read(Nat)}:
  {==}

def short_input() -> {B.read_nat(2n, [1]) == None{} : B.Read(Nat)}:
  {==}

# The range condition is needed: 256 does not fit one byte.
def too_big() -> {B.fit(8n, 256n) == False{} : Bool}:
  {==}

def wraps() -> {B.read_nat(1n, B.write_nat(1n, 256n)) == Some{(0n, Nil{})} : B.Read(Nat)}:
  {==}

def side_fits(+n: Nat, le: {Nat.is_le(n, 128n) == True{} : Bool}) -> B.fits(16n, n):
  B.fits_le(16n, n, 128n, le, {==})

# Shorts: 5, -1 and -2, then the signs of -32768 and 32767. Their magnitudes
# are too large to compare as unary literals; the laws cover them.
def plus() -> {B.read_short([0, 5]) == Some{(B.Plus{5n}, Nil{})} : B.Read(B.Signed)}:
  {==}

def minus_one() -> {B.read_short([255, 255]) == Some{(B.Minus{0n}, Nil{})} : B.Read(B.Signed)}:
  {==}

def minus_two() -> {B.write_short(B.Minus{1n}) == [255, 254] : +List<U32>}:
  {==}

def negative(r: B.Read(B.Signed)) -> Bool:
  match r:
    case Some{(B.Minus{n}, rest)}:
      True{}
    case o:
      False{}

def smallest() -> {negative(B.read_short([128, 0])) == True{} : Bool}:
  {==}

def largest() -> {negative(B.read_short([127, 255])) == False{} : Bool}:
  {==}

# Point (-1, 2), and the same four bytes as halves.
def point() -> {B.read_point([255, 255, 0, 2, 3]) ==
    Some{(B.Two{B.Minus{0n}, B.Plus{2n}}, [3])} : B.Read(B.Two<B.Signed>)}:
  {==}

def halves() -> {B.read_halves([0, 1, 0, 2, 3]) ==
    Some{(B.Two{1n, 2n}, [3])} : B.Read(B.Two<Nat>)}:
  {==}

# "msch" then version 1.
def header() -> {B.read_literal([109, 115, 99, 104], [109, 115, 99, 104, 1]) ==
    Some{(Unit{}, [1])} : B.Read(Unit)}:
  {==}

def wrong_header() -> {B.read_literal([109, 115, 99, 104], [109, 115, 99, 105, 1]) ==
    None{} : B.Read(Unit)}:
  {==}

def block() -> {B.read_block(2n, [7, 8, 9]) == Some{([7, 8], [9])} : B.Read(+List<U32>)}:
  {==}

def illegal_block() -> {B.read_block(2n, [7, 256, 9]) == None{} : B.Read(+List<U32>)}:
  {==}

def utf() -> {B.read_utf([0, 4, 110, 97, 109, 101, 0]) ==
    Some{([110, 97, 109, 101], [0])} : B.Read(+List<U32>)}:
  {==}

def cut_utf() -> {B.read_utf([0, 4, 110, 97, 109]) == None{} : B.Read(+List<U32>)}:
  {==}

# The laws at open rests and inputs.
def utf_law(+rest: +List<U32>) ->
    {B.read_utf(B.cat(B.write_utf([110, 97]), rest)) == Some{([110, 97], rest)} : B.Read(+List<U32>)}:
  B.utf_sound([110, 97], rest, ({==}, {==}))

def prefix(+input: +List<U32>, +n: Nat, +rest: +List<U32>,
  e: {B.read_nat(2n, input) == Some{(n, rest)} : B.Read(Nat)}) ->
    B.fits(16n, n) & {input == B.cat(B.write_nat(2n, n), rest) : +List<U32>}:
  B.success(Nat, B.nat_ok(2n), k => B.write_nat(2n, k), input, B.read_nat(2n, input), n, rest,
    B.nat_exact(2n, input), e)
