import Base
import ../../model/Rate.bend as R

def one_and_half() -> {R.parse("1.5") == Some{R.Rate{15n, 9n}} : Maybe<&2, R.Rate>}:
  {==}

def three() -> {R.parse("3") == Some{R.Rate{3n, 0n}} : Maybe<&2, R.Rate>}:
  {==}

def three_quarters() -> {R.parse("0.75") == Some{R.Rate{75n, 99n}} : Maybe<&2, R.Rate>}:
  {==}

def trailing_zero() -> {R.parse("1.50") == Some{R.Rate{150n, 99n}} : Maybe<&2, R.Rate>}:
  {==}

def trailing_zero_equal() -> {R.is_eq(R.Rate{150n, 99n}, R.Rate{15n, 9n}) == True{} : Bool}:
  {==}

def not_equal() -> {R.is_eq(R.Rate{15n, 9n}, R.Rate{3n, 0n}) == False{} : Bool}:
  {==}

def not_le() -> {R.is_le(R.Rate{3n, 0n}, R.Rate{15n, 9n}) == False{} : Bool}:
  {==}

def sum() -> {R.is_eq(R.add(R.Rate{15n, 9n}, R.Rate{75n, 99n}), R.Rate{9n, 3n}) == True{} : Bool}:
  {==}

def tripled() -> {R.is_eq(R.scale(3n, R.Rate{75n, 99n}), R.Rate{9n, 3n}) == True{} : Bool}:
  {==}

# 3 per second is one item every 20 ticks.
def per_tick() -> {R.is_eq(R.per_tick(R.Rate{3n, 0n}), R.Rate{1n, 19n}) == True{} : Bool}:
  {==}

def request() -> R.Request:
  R.Request{R.Rate{15n, 9n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def no_empty() -> {R.parse("") == None{} : Maybe<&2, R.Rate>}:
  {==}

def no_minus() -> {R.parse("-1") == None{} : Maybe<&2, R.Rate>}:
  {==}

def no_plus() -> {R.parse("+1") == None{} : Maybe<&2, R.Rate>}:
  {==}

def no_exponent() -> {R.parse("1e3") == None{} : Maybe<&2, R.Rate>}:
  {==}

def no_point() -> {R.parse(".") == None{} : Maybe<&2, R.Rate>}:
  {==}

def no_leading_point() -> {R.parse(".5") == None{} : Maybe<&2, R.Rate>}:
  {==}

def no_trailing_point() -> {R.parse("5.") == None{} : Maybe<&2, R.Rate>}:
  {==}

def no_two_points() -> {R.parse("1.2.3") == None{} : Maybe<&2, R.Rate>}:
  {==}

def no_garbage() -> {R.parse("1.5x") == None{} : Maybe<&2, R.Rate>}:
  {==}

def no_space() -> {R.parse("1.5 ") == None{} : Maybe<&2, R.Rate>}:
  {==}

def no_hex() -> {R.parse("0x10") == None{} : Maybe<&2, R.Rate>}:
  {==}

# Same low byte as '1', a different character.
def no_wide_digit() -> {R.parse("\u{131}") == None{} : Maybe<&2, R.Rate>}:
  {==}
