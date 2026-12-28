import Base

# Byte fields of the .msch format. Input is one U32 per byte; a reader answers
# None on a value >= 256 or on short input, else the value and the rest.
# Each field has two laws: `*_sound` (reading what was written) and `*_exact`
# (what was read is in range, and the input is its encoding ++ the rest).

# Results
# -------

def Read(-A: Data) -> Data:
  Maybe<&2, Sigma<&2, &2, A, _ => List<&2, U32>>>

def cat(xs: +List<U32>, ys: +List<U32>) -> +List<U32>:
  List.append(&2, U32, xs, ys)

# What a result says about its input.
def exact(-A: Data, ok: A -> Type, write: A -> +List<U32>, input: +List<U32>, r: Read(A)) -> Type:
  match r:
    case None{}:
      Unit
    case Some{(+v, rest)}:
      ok(v) & {input == cat(write(v), rest) : +List<U32>}

# The law about any result, applied to a known success.
def success(-A: Data, -ok: A -> Type, -write: A -> +List<U32>, -input: +List<U32>,
  -r: Read(A), -v: A, -rest: +List<U32>, x: exact(A, ok, write, input, r),
  e: {r == Some{(v, rest)} : Read(A)}) ->
    ok(v) & {input == cat(write(v), rest) : +List<U32>}:
  %e : exact(A, ok, write, input, _)
  x

def cat_assoc(a: +List<U32>, -b: +List<U32>, -c: +List<U32>) ->
    {cat(a, cat(b, c)) == cat(cat(a, b), c) : +List<U32>}:
  match a:
    case Nil{}:
      {==}
    case h <> t:
      %cat_assoc(t, b, c) : {h <> cat(t, cat(b, c)) == h <> _ : +List<U32>}
      {==}

# Nat bits
# --------

def half(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      match p:
        case 0n:
          0n
        case 1n+q:
          1n+half(q)

def odd(n: Nat) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n+p:
      match p:
        case 0n:
          True{}
        case 1n+q:
          odd(q)

def is_zero(n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+p:
      False{}

# n < 2^k, by halving, so no power of two is ever built.
def fit(k: Nat, n: Nat) -> Bool:
  match k:
    case 0n:
      is_zero(n)
    case 1n+p:
      fit(p, half(n))

def fits(k: Nat, n: Nat) -> Data:
  {fit(k, n) == True{} : Bool}

def pow2(k: Nat) -> Nat:
  match k:
    case 0n:
      1n
    case 1n+p:
      Nat.double(pow2(p))

def lt_half(n: Nat, m: Nat) -> {Nat.is_lt(half(n), m) == Nat.is_lt(n, Nat.double(m)) : Bool}:
  match n:
    case 0n:
      match m:
        case 0n:
          {==}
        case 1n+q:
          {==}
    case 1n+p:
      match p:
        case 0n:
          match m:
            case 0n:
              {==}
            case 1n+q:
              {==}
        case 1n+r:
          match m:
            case 0n:
              {==}
            case 1n+q:
              lt_half(r, q)

law fit_lt:
  for k: Nat
  for +n: Nat
  {fit(k, n) == Nat.is_lt(n, pow2(k)) : Bool}

def fit_lt(k, n):
  match k:
    case 0n:
      match n:
        case 0n:
          {==}
        case 1n+p:
          match p:
            case 0n:
              {==}
            case 1n+q:
              {==}
    case 1n++p:
      %lt_half(n, pow2(p)) : {fit(p, half(n)) == _ : Bool}
      fit_lt(p, half(n))

def half_le(n: Nat, m: Nat, le: {Nat.is_le(n, m) == True{} : Bool}) ->
    {Nat.is_le(half(n), half(m)) == True{} : Bool}:
  match n:
    case 0n:
      match m:
        case 0n:
          {==}
        case 1n+q:
          match q:
            case 0n:
              {==}
            case 1n+s:
              {==}
    case 1n+p:
      match p:
        case 0n:
          match m:
            case 0n:
              {==}
            case 1n+q:
              match q:
                case 0n:
                  {==}
                case 1n+s:
                  {==}
        case 1n+r:
          match m:
            case 0n:
              le
            case 1n+q:
              match q:
                case 0n:
                  le
                case 1n+s:
                  half_le(r, s, le)

# A field that holds m holds every smaller value.
law fits_le:
  for k: Nat
  for +n: Nat
  for +m: Nat
  for le: {Nat.is_le(n, m) == True{} : Bool}
  for ok: fits(k, m)
  fits(k, n)

def fits_le(k, n, m, le, ok):
  match k:
    case 0n:
      match n:
        case 0n:
          {==}
        case 1n+p:
          match m:
            case 0n:
              le
            case 1n+q:
              ok
    case 1n+p:
      fits_le(p, half(n), half(m), half_le(n, m, le), ok)

# Words
# -----

def word(k: Nat, +n: Nat) -> Word(k):
  match k:
    case 0n:
      WNil{}
    case 1n+p:
      WCon{odd(n), word(p, half(n))}

def bit(b: Bool, m: Nat) -> Nat:
  match b:
    case False{}:
      Nat.double(m)
    case True{}:
      1n+Nat.double(m)

def to_nat_bit(-p: Nat, b: Bool, -t: Word(p)) ->
    {bit(b, Word.to_nat(p, t)) == Word.to_nat(1n+p, WCon{b, t}) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      {==}

def half_bit(m: Nat, b: Bool) -> {m == half(bit(b, m)) : Nat}:
  match m:
    case 0n:
      match b:
        case False{}:
          {==}
        case True{}:
          {==}
    case 1n+p:
      match b:
        case False{}:
          %half_bit(p, False{}) : {1n+p == 1n+_ : Nat}
          {==}
        case True{}:
          %half_bit(p, True{}) : {1n+p == 1n+_ : Nat}
          {==}

def odd_bit(m: Nat, b: Bool) -> {b == odd(bit(b, m)) : Bool}:
  match m:
    case 0n:
      match b:
        case False{}:
          {==}
        case True{}:
          {==}
    case 1n+p:
      match b:
        case False{}:
          odd_bit(p, False{})
        case True{}:
          odd_bit(p, True{})

def bit_succ(b: Bool, -m: Nat) -> {2n+bit(b, m) == bit(b, 1n+m) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      {==}

def bit_half(n: Nat) -> {n == bit(odd(n), half(n)) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match p:
        case 0n:
          {==}
        case 1n++q:
          %bit_succ(odd(q), half(q)) : {2n+q == _ : Nat}
          %bit_half(q) : {2n+q == 2n+_ : Nat}
          {==}

def word_nat(k: Nat, w: Word(k)) -> {w == word(k, Word.to_nat(k, w)) : Word(k)}:
  match k:
    case 0n:
      match w:
        case WNil{}:
          {==}
    case 1n++p:
      match w:
        case WCon{+b, +t}:
          %to_nat_bit(p, b, t) : {WCon{b, t} == WCon{odd(_), word(p, half(_))} : Word.Con<p>}
          %odd_bit(Word.to_nat(p, t), b) :
            {WCon{b, t} == WCon{_, word(p, half(bit(b, Word.to_nat(p, t))))} : Word.Con<p>}
          %half_bit(Word.to_nat(p, t), b) : {WCon{b, t} == WCon{b, word(p, _)} : Word.Con<p>}
          %word_nat(p, t) : {WCon{b, t} == WCon{b, _} : Word.Con<p>}
          {==}

def no(b: Bool) -> Type:
  match b:
    case False{}:
      Unit
    case True{}:
      Empty

def clash(e: {False{} == True{} : Bool}) -> Empty:
  %e : no(_)
  Unit{}

def zero_only(n: Nat, ok: {is_zero(n) == True{} : Bool}) -> {n == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      Empty.absurd({1n+p == 0n : Nat}, clash(ok))

def nat_word(k: Nat, +n: Nat, ok: fits(k, n)) -> {n == Word.to_nat(k, word(k, n)) : Nat}:
  match k:
    case 0n:
      zero_only(n, ok)
    case 1n++p:
      %to_nat_bit(p, odd(n), word(p, half(n))) : {n == _ : Nat}
      %nat_word(p, half(n), ok) : {n == bit(odd(n), _) : Nat}
      bit_half(n)

def word_fits(k: Nat, w: Word(k)) -> fits(k, Word.to_nat(k, w)):
  match k:
    case 0n:
      {==}
    case 1n++p:
      match w:
        case WCon{+b, +t}:
          %to_nat_bit(p, b, t) : {fit(p, half(_)) == True{} : Bool}
          %half_bit(Word.to_nat(p, t), b) : {fit(p, _) == True{} : Bool}
          word_fits(p, t)

# Low bits come first in a Word.
def glue(k: Nat, -m: Nat, lo: Word(k), hi: Word(m)) -> Word(Nat.add(k, m)):
  match k:
    case 0n:
      hi
    case 1n+p:
      match lo:
        case WCon{b, t}:
          WCon{b, glue(p, m, t, hi)}

def low(k: Nat, -m: Nat, w: Word(Nat.add(k, m))) -> Word(k):
  match k:
    case 0n:
      WNil{}
    case 1n+p:
      match w:
        case WCon{b, t}:
          WCon{b, low(p, m, t)}

def high(k: Nat, -m: Nat, w: Word(Nat.add(k, m))) -> Word(m):
  match k:
    case 0n:
      w
    case 1n+p:
      match w:
        case WCon{b, t}:
          high(p, m, t)

def glue_parts(k: Nat, -m: Nat, w: Word(Nat.add(k, m))) ->
    {w == glue(k, m, low(k, m, w), high(k, m, w)) : Word(Nat.add(k, m))}:
  match k:
    case 0n:
      {==}
    case 1n++p:
      match w:
        case WCon{b, t}:
          %glue_parts(p, m, t) : {WCon{b, t} == WCon{b, _} : Word.Con<Nat.add(p, m)>}
          {==}

def low_glue(k: Nat, -m: Nat, lo: Word(k), -hi: Word(m)) ->
    {lo == low(k, m, glue(k, m, lo, hi)) : Word(k)}:
  match k:
    case 0n:
      match lo:
        case WNil{}:
          {==}
    case 1n++p:
      match lo:
        case WCon{b, t}:
          %low_glue(p, m, t, hi) : {WCon{b, t} == WCon{b, _} : Word.Con<p>}
          {==}

def high_glue(k: Nat, -m: Nat, lo: Word(k), -hi: Word(m)) ->
    {hi == high(k, m, glue(k, m, lo, hi)) : Word(m)}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      match lo:
        case WCon{b, t}:
          high_glue(p, m, t, hi)

def zeros(k: Nat, w: Word(k)) -> Bool:
  match k:
    case 0n:
      True{}
    case 1n+p:
      match w:
        case WCon{b, t}:
          Bool.and(Bool.not(b), zeros(p, t))

def zeros_only(k: Nat, w: Word(k), ok: {zeros(k, w) == True{} : Bool}) ->
    {Word.zero(k) == w : Word(k)}:
  match k:
    case 0n:
      match w:
        case WNil{}:
          {==}
    case 1n++p:
      match w:
        case WCon{b, t}:
          match b:
            case False{}:
              %zeros_only(p, t, ok) : {WCon{False{}, Word.zero(p)} == WCon{False{}, _} : Word.Con<p>}
              {==}
            case True{}:
              Empty.absurd({Word.zero(1n+p) == WCon{True{}, t} : Word.Con<p>}, clash(ok))

# Bytes
# -----

def is_byte(b: U32) -> Bool:
  match b:
    case U32{w}:
      zeros(24n, high(8n, 24n, w))

def byte_word(b: U32) -> Word(8n):
  match b:
    case U32{w}:
      low(8n, 24n, w)

def word_byte(w: Word(8n)) -> U32:
  U32{glue(8n, 24n, w, Word.zero(24n))}

def byte_valid(w: Word(8n)) -> {True{} == is_byte(word_byte(w)) : Bool}:
  %high_glue(8n, 24n, w, Word.zero(24n)) : {True{} == zeros(24n, _) : Bool}
  {==}

def byte_exact(b: U32, ok: {is_byte(b) == True{} : Bool}) -> {b == word_byte(byte_word(b)) : U32}:
  match b:
    case U32{+w}:
      %Equal.sym(Word(24n), Word.zero(24n), high(8n, 24n, w), zeros_only(24n, high(8n, 24n, w), ok)) :
        {U32{w} == U32{glue(8n, 24n, low(8n, 24n, w), _)} : U32}
      %glue_parts(8n, 24n, w) : {U32{w} == U32{_} : U32}
      {==}

def byte_low(w: Word(8n)) -> {w == byte_word(word_byte(w)) : Word(8n)}:
  low_glue(8n, 24n, w, Word.zero(24n))

# The bit test above is the comparison with 256.
def lt_even(b: Bool, c: Cmp) ->
    {Cmp.is_lt(c) == Cmp.is_lt(Word.cmp.fin(b, False{}, c)) : Bool}:
  match b c:
    case False{} LT{}:
      {==}
    case False{} EQ{}:
      {==}
    case False{} GT{}:
      {==}
    case True{} LT{}:
      {==}
    case True{} EQ{}:
      {==}
    case True{} GT{}:
      {==}

def lt_high(k: Nat, +m: Nat, w: Word(Nat.add(k, m)), +v: Word(m)) ->
    {Cmp.is_lt(Word.cmp(m, high(k, m, w), v)) ==
      Cmp.is_lt(Word.cmp(Nat.add(k, m), w, glue(k, m, Word.zero(k), v))) : Bool}:
  match k:
    case 0n:
      {==}
    case 1n++p:
      match w:
        case WCon{b, +t}:
          %lt_even(b, Word.cmp(Nat.add(p, m), t, glue(p, m, Word.zero(p), v))) :
            {Cmp.is_lt(Word.cmp(m, high(p, m, t), v)) == _ : Bool}
          lt_high(p, m, t, v)

def zero_cmp(z: Bool, c: Cmp) -> Type:
  match c:
    case LT{}:
      Empty
    case EQ{}:
      {z == True{} : Bool}
    case GT{}:
      {z == False{} : Bool}

def zero_step(b: Bool, -z: Bool, c: Cmp, x: zero_cmp(z, c)) ->
    zero_cmp(Bool.and(Bool.not(b), z), Word.cmp.fin(b, False{}, c)):
  match b c:
    case _ LT{}:
      Empty.absurd(zero_cmp(Bool.and(Bool.not(b), z), LT{}), x)
    case False{} EQ{}:
      x
    case False{} GT{}:
      x
    case True{} EQ{}:
      {==}
    case True{} GT{}:
      {==}

def cmp_zero(k: Nat, w: Word(k)) -> zero_cmp(zeros(k, w), Word.cmp(k, w, Word.zero(k))):
  match k:
    case 0n:
      {==}
    case 1n++p:
      match w:
        case WCon{b, +t}:
          zero_step(b, zeros(p, t), Word.cmp(p, t, Word.zero(p)), cmp_zero(p, t))

def lt_one(b: Bool, -z: Bool, c: Cmp, x: zero_cmp(z, c)) ->
    {Bool.and(Bool.not(b), z) == Cmp.is_lt(Word.cmp.fin(b, True{}, c)) : Bool}:
  match b c:
    case _ LT{}:
      Empty.absurd({Bool.and(Bool.not(b), z) == True{} : Bool}, x)
    case False{} EQ{}:
      x
    case False{} GT{}:
      x
    case True{} EQ{}:
      {==}
    case True{} GT{}:
      {==}

def byte_top(w: Word(24n)) ->
    {zeros(24n, w) == Cmp.is_lt(Word.cmp(24n, w, WCon{True{}, Word.zero(23n)})) : Bool}:
  match w:
    case WCon{b, +t}:
      lt_one(b, zeros(23n, t), Word.cmp(23n, t, Word.zero(23n)), cmp_zero(23n, t))

law byte_lt:
  for b: U32
  {is_byte(b) == U32.is_lt(b, 256) : Bool}

def byte_lt(b):
  match b:
    case U32{+w}:
      %lt_high(8n, 24n, w, WCon{True{}, Word.zero(23n)}) : {zeros(24n, high(8n, 24n, w)) == _ : Bool}
      byte_top(high(8n, 24n, w))

def and_left(a: Bool, -b: Bool, e: {Bool.and(a, b) == True{} : Bool}) -> {a == True{} : Bool}:
  match a:
    case False{}:
      e
    case True{}:
      {==}

def and_right(a: Bool, -b: Bool, e: {Bool.and(a, b) == True{} : Bool}) -> {b == True{} : Bool}:
  match a:
    case False{}:
      Empty.absurd({b == True{} : Bool}, clash(e))
    case True{}:
      e

def both(-a: Bool, -b: Bool, x: {a == True{} : Bool}, y: {b == True{} : Bool}) ->
    {Bool.and(a, b) == True{} : Bool}:
  %Equal.sym(Bool, a, True{}, x) : {Bool.and(_, b) == True{} : Bool}
  y

def all_bytes(xs: +List<U32>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case h <> t:
      Bool.and(is_byte(h), all_bytes(t))

# Every element is a legal byte.
def raw(xs: +List<U32>) -> Data:
  {all_bytes(xs) == True{} : Bool}

law raw_cat:
  for xs: +List<U32>
  for -ys: +List<U32>
  for +x: raw(xs)
  for y: raw(ys)
  raw(cat(xs, ys))

def raw_cat(xs, ys, x, y):
  match xs:
    case Nil{}:
      y
    case +h <> +t:
      both(is_byte(h), all_bytes(cat(t, ys)), and_left(is_byte(h), all_bytes(t), x),
        raw_cat(t, ys, and_right(is_byte(h), all_bytes(t), x), y))

# Big-endian words of m bytes
# ---------------------------

def bits(m: Nat) -> Nat:
  match m:
    case 0n:
      0n
    case 1n+p:
      Nat.add(bits(p), 8n)

def bytes(m: Nat, w: Word(bits(m))) -> +List<U32>:
  match m:
    case 0n:
      Nil{}
    case 1n++p:
      +v = w
      word_byte(high(bits(p), 8n, v)) <> bytes(p, low(bits(p), 8n, v))

def push(+p: Nat, w: Word(8n), ok: Bool, r: Read(Word(bits(p)))) -> Read(Word(bits(1n+p))):
  match ok:
    case False{}:
      None{}
    case True{}:
      match r:
        case None{}:
          None{}
        case Some{(lo, rest)}:
          Some{(glue(bits(p), 8n, lo, w), rest)}

def read_word(m: Nat, input: +List<U32>) -> Read(Word(bits(m))):
  match m:
    case 0n:
      Some{(WNil{}, input)}
    case 1n++p:
      match input:
        case Nil{}:
          None{}
        case +h <> t:
          push(p, byte_word(h), is_byte(h), read_word(p, t))

def word_sound(m: Nat, w: Word(bits(m)), +rest: +List<U32>) ->
    {Some{(w, rest)} == read_word(m, cat(bytes(m, w), rest)) : Read(Word(bits(m)))}:
  match m:
    case 0n:
      match w:
        case WNil{}:
          {==}
    case 1n++p:
      +v = w
      +lo = low(bits(p), 8n, v)
      +hi = high(bits(p), 8n, v)
      %word_sound(p, lo, rest) :
        {Some{(v, rest)} == push(p, byte_word(word_byte(hi)), is_byte(word_byte(hi)), _) : Read(Word(bits(1n+p)))}
      %byte_valid(hi) :
        {Some{(v, rest)} == push(p, byte_word(word_byte(hi)), _, Some{(lo, rest)}) : Read(Word(bits(1n+p)))}
      %byte_low(hi) :
        {Some{(v, rest)} == Some{(glue(bits(p), 8n, lo, _), rest)} : Read(Word(bits(1n+p)))}
      %glue_parts(bits(p), 8n, v) : {Some{(v, rest)} == Some{(_, rest)} : Read(Word(bits(1n+p)))}
      {==}

def any_word(-m: Nat) -> Word(bits(m)) -> Type:
  w => Unit

def word_push(+p: Nat, +h: U32, +t: +List<U32>, ok: Bool, e: {is_byte(h) == ok : Bool},
  r: Read(Word(bits(p))), x: exact(Word(bits(p)), any_word(p), w => bytes(p, w), t, r)) ->
    exact(Word(bits(1n+p)), any_word(1n+p), w => bytes(1n+p, w), h <> t,
      push(p, byte_word(h), ok, r)):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      match r:
        case None{}:
          Unit{}
        case Some{(+lo, +rest)}:
          (u, eq) = x
          (Unit{},
            %high_glue(bits(p), 8n, lo, byte_word(h)) :
              {h <> t == word_byte(_) <>
                cat(bytes(p, low(bits(p), 8n, glue(bits(p), 8n, lo, byte_word(h)))), rest) : +List<U32>}
            %low_glue(bits(p), 8n, lo, byte_word(h)) :
              {h <> t == word_byte(byte_word(h)) <> cat(bytes(p, _), rest) : +List<U32>}
            %byte_exact(h, e) : {h <> t == _ <> cat(bytes(p, lo), rest) : +List<U32>}
            %eq : {h <> t == h <> _ : +List<U32>}
            {==})

def word_exact(m: Nat, input: +List<U32>) ->
    exact(Word(bits(m)), any_word(m), w => bytes(m, w), input, read_word(m, input)):
  match m:
    case 0n:
      (Unit{}, {==})
    case 1n++p:
      match input:
        case Nil{}:
          Unit{}
        case +h <> +t:
          word_push(p, h, t, is_byte(h), {==}, read_word(p, t), word_exact(p, t))

def bytes_raw(m: Nat, w: Word(bits(m))) -> raw(bytes(m, w)):
  match m:
    case 0n:
      {==}
    case 1n++p:
      +v = w
      both(is_byte(word_byte(high(bits(p), 8n, v))), all_bytes(bytes(p, low(bits(p), 8n, v))),
        Equal.sym(Bool, True{}, is_byte(word_byte(high(bits(p), 8n, v))), byte_valid(high(bits(p), 8n, v))),
        bytes_raw(p, low(bits(p), 8n, v)))

# Unsigned fields: 1n bytes for u8, 2n for u16, 4n for u32
# --------------------------------------------------------

def nat_ok(m: Nat) -> Nat -> Type:
  n => fits(bits(m), n)

def write_nat(+m: Nat, n: Nat) -> +List<U32>:
  bytes(m, word(bits(m), n))

def nat_of(+m: Nat, r: Read(Word(bits(m)))) -> Read(Nat):
  match r:
    case None{}:
      None{}
    case Some{(w, rest)}:
      Some{(Word.to_nat(bits(m), w), rest)}

def read_nat(+m: Nat, input: +List<U32>) -> Read(Nat):
  nat_of(m, read_word(m, input))

law nat_sound:
  for +m: Nat
  for +n: Nat
  for +rest: +List<U32>
  for ok: fits(bits(m), n)
  {read_nat(m, cat(write_nat(m, n), rest)) == Some{(n, rest)} : Read(Nat)}

def nat_sound(m, n, rest, ok):
  %word_sound(m, word(bits(m), n), rest) : {nat_of(m, _) == Some{(n, rest)} : Read(Nat)}
  %nat_word(bits(m), n, ok) : {Some{(_, rest)} == Some{(n, rest)} : Read(Nat)}
  {==}

def nat_from(+m: Nat, -input: +List<U32>, r: Read(Word(bits(m))),
  x: exact(Word(bits(m)), any_word(m), w => bytes(m, w), input, r)) ->
    exact(Nat, nat_ok(m), n => write_nat(m, n), input, nat_of(m, r)):
  match r:
    case None{}:
      Unit{}
    case Some{(+w, +rest)}:
      (u, eq) = x
      (word_fits(bits(m), w),
        %word_nat(bits(m), w) : {input == cat(bytes(m, _), rest) : +List<U32>}
        eq)

law nat_exact:
  for +m: Nat
  for +input: +List<U32>
  exact(Nat, nat_ok(m), n => write_nat(m, n), input, read_nat(m, input))

def nat_exact(m, input):
  nat_from(m, input, read_word(m, input), word_exact(m, input))

law nat_raw:
  for +m: Nat
  for +n: Nat
  raw(write_nat(m, n))

def nat_raw(m, n):
  bytes_raw(m, word(bits(m), n))

# Signed 16-bit fields
# --------------------

# Plus{n} is n and Minus{n} is -(n + 1), so every short has one form.
type Signed is Data:
  Plus{n: Nat}
  Minus{n: Nat}

def short_ok(s: Signed) -> Type:
  match s:
    case Plus{n}:
      fits(15n, n)
    case Minus{n}:
      fits(15n, n)

# The top bit is the sign; two's complement makes -(n + 1) the inverse of n.
def signed(+w: Word(15n), top: Word(1n)) -> Signed:
  match top:
    case WCon{b, t}:
      match b:
        case False{}:
          Plus{Word.to_nat(15n, w)}
        case True{}:
          Minus{Word.to_nat(15n, Word.not(15n, w))}

def short_word(s: Signed) -> Word(16n):
  match s:
    case Plus{n}:
      glue(15n, 1n, word(15n, n), WCon{False{}, WNil{}})
    case Minus{n}:
      glue(15n, 1n, Word.not(15n, word(15n, n)), WCon{True{}, WNil{}})

def write_short(s: Signed) -> +List<U32>:
  bytes(2n, short_word(s))

def short_of(r: Read(Word(16n))) -> Read(Signed):
  match r:
    case None{}:
      None{}
    case Some{(+w, rest)}:
      Some{(signed(low(15n, 1n, w), high(15n, 1n, w)), rest)}

def read_short(input: +List<U32>) -> Read(Signed):
  short_of(read_word(2n, input))

def not_not(k: Nat, w: Word(k)) -> {w == Word.not(k, Word.not(k, w)) : Word(k)}:
  match k:
    case 0n:
      match w:
        case WNil{}:
          {==}
    case 1n++p:
      match w:
        case WCon{b, t}:
          match b:
            case False{}:
              %not_not(p, t) : {WCon{False{}, t} == WCon{False{}, _} : Word.Con<p>}
              {==}
            case True{}:
              %not_not(p, t) : {WCon{True{}, t} == WCon{True{}, _} : Word.Con<p>}
              {==}

def short_back(s: Signed, ok: short_ok(s)) ->
    {s == signed(low(15n, 1n, short_word(s)), high(15n, 1n, short_word(s))) : Signed}:
  match s:
    case Plus{+n}:
      %low_glue(15n, 1n, word(15n, n), WCon{False{}, WNil{}}) :
        {Plus{n} == signed(_, high(15n, 1n, short_word(Plus{n}))) : Signed}
      %high_glue(15n, 1n, word(15n, n), WCon{False{}, WNil{}}) :
        {Plus{n} == signed(word(15n, n), _) : Signed}
      %nat_word(15n, n, ok) : {Plus{n} == Plus{_} : Signed}
      {==}
    case Minus{+n}:
      %low_glue(15n, 1n, Word.not(15n, word(15n, n)), WCon{True{}, WNil{}}) :
        {Minus{n} == signed(_, high(15n, 1n, short_word(Minus{n}))) : Signed}
      %high_glue(15n, 1n, Word.not(15n, word(15n, n)), WCon{True{}, WNil{}}) :
        {Minus{n} == signed(Word.not(15n, word(15n, n)), _) : Signed}
      %not_not(15n, word(15n, n)) : {Minus{n} == Minus{Word.to_nat(15n, _)} : Signed}
      %nat_word(15n, n, ok) : {Minus{n} == Minus{_} : Signed}
      {==}

def signed_fits(+w: Word(15n), top: Word(1n)) -> short_ok(signed(w, top)):
  match top:
    case WCon{b, t}:
      match b:
        case False{}:
          word_fits(15n, w)
        case True{}:
          word_fits(15n, Word.not(15n, w))

def signed_word(+w: Word(15n), top: Word(1n)) ->
    {glue(15n, 1n, w, top) == short_word(signed(w, top)) : Word(16n)}:
  match top:
    case WCon{b, t}:
      match b t:
        case False{} WNil{}:
          %word_nat(15n, w) :
            {glue(15n, 1n, w, WCon{False{}, WNil{}}) == glue(15n, 1n, _, WCon{False{}, WNil{}}) : Word(16n)}
          {==}
        case True{} WNil{}:
          %word_nat(15n, Word.not(15n, w)) :
            {glue(15n, 1n, w, WCon{True{}, WNil{}}) ==
              glue(15n, 1n, Word.not(15n, _), WCon{True{}, WNil{}}) : Word(16n)}
          %not_not(15n, w) :
            {glue(15n, 1n, w, WCon{True{}, WNil{}}) == glue(15n, 1n, _, WCon{True{}, WNil{}}) : Word(16n)}
          {==}

law short_sound:
  for +s: Signed
  for +rest: +List<U32>
  for ok: short_ok(s)
  {read_short(cat(write_short(s), rest)) == Some{(s, rest)} : Read(Signed)}

def short_sound(s, rest, ok):
  %word_sound(2n, short_word(s), rest) : {short_of(_) == Some{(s, rest)} : Read(Signed)}
  %short_back(s, ok) : {Some{(_, rest)} == Some{(s, rest)} : Read(Signed)}
  {==}

def short_from(-input: +List<U32>, r: Read(Word(16n)),
  x: exact(Word(16n), any_word(2n), w => bytes(2n, w), input, r)) ->
    exact(Signed, short_ok, write_short, input, short_of(r)):
  match r:
    case None{}:
      Unit{}
    case Some{(+w, +rest)}:
      (u, eq) = x
      (signed_fits(low(15n, 1n, w), high(15n, 1n, w)),
        %signed_word(low(15n, 1n, w), high(15n, 1n, w)) : {input == cat(bytes(2n, _), rest) : +List<U32>}
        %glue_parts(15n, 1n, w) : {input == cat(bytes(2n, _), rest) : +List<U32>}
        eq)

law short_exact:
  for +input: +List<U32>
  exact(Signed, short_ok, write_short, input, read_short(input))

def short_exact(input):
  short_from(input, read_word(2n, input), word_exact(2n, input))

law short_raw:
  for s: Signed
  raw(write_short(s))

def short_raw(s):
  bytes_raw(2n, short_word(s))

# Two fields of one kind, first the high half
# -------------------------------------------

type Two<-A: Data> is Data:
  Two{hi: A, lo: A}

def two_ok(-A: Data, ok: A -> Type, t: Two<A>) -> Type:
  match t:
    case Two{a, b}:
      ok(a) & ok(b)

def two_write(~A: Data, ~write: A -> +List<U32>, t: Two<A>) -> +List<U32>:
  match t:
    case Two{a, b}:
      cat(write(a), write(b))

def two_put(-A: Data, a: A, r: Read(A)) -> Read(Two<A>):
  match r:
    case None{}:
      None{}
    case Some{(b, rest)}:
      Some{(Two{a, b}, rest)}

def two_then(~A: Data, ~read: +List<U32> -> Read(A), r: Read(A)) -> Read(Two<A>):
  match r:
    case None{}:
      None{}
    case Some{(a, rest)}:
      two_put(A, a, read(rest))

def two_read(~A: Data, ~read: +List<U32> -> Read(A), input: +List<U32>) -> Read(Two<A>):
  two_then(~A, ~read, read(input))

def two_sound(~A: Data, ~read: +List<U32> -> Read(A), ~write: A -> +List<U32>, ~ok: A -> Type,
  ~sound: @+v:A -> @+rest:+List<U32> -> ok(v) ->
    {read(cat(write(v), rest)) == Some{(v, rest)} : Read(A)},
  t: Two<A>, +rest: +List<U32>, good: two_ok(A, ok, t)) ->
    {two_read(~A, ~read, cat(two_write(~A, ~write, t), rest)) == Some{(t, rest)} : Read(Two<A>)}:
  match t:
    case Two{+a, +b}:
      (x, y) = good
      %cat_assoc(write(a), write(b), rest) :
        {two_then(~A, ~read, read(_)) == Some{(Two{a, b}, rest)} : Read(Two<A>)}
      %Equal.sym(Read(A), read(cat(write(a), cat(write(b), rest))), Some{(a, cat(write(b), rest))},
        sound(a, cat(write(b), rest), x)) :
        {two_then(~A, ~read, _) == Some{(Two{a, b}, rest)} : Read(Two<A>)}
      %Equal.sym(Read(A), read(cat(write(b), rest)), Some{(b, rest)}, sound(b, rest, y)) :
        {two_put(A, a, _) == Some{(Two{a, b}, rest)} : Read(Two<A>)}
      {==}

def two_last(~A: Data, ~write: A -> +List<U32>, ~ok: A -> Type,
  -input: +List<U32>, +a: A, -mid: +List<U32>, x: ok(a),
  e: {input == cat(write(a), mid) : +List<U32>}, r: Read(A), y: exact(A, ok, write, mid, r)) ->
    exact(Two<A>, t => two_ok(A, ok, t), t => two_write(~A, ~write, t), input, two_put(A, a, r)):
  match r:
    case None{}:
      Unit{}
    case Some{(+b, +rest)}:
      (z, f) = y
      ((x, z),
        %cat_assoc(write(a), write(b), rest) : {input == _ : +List<U32>}
        %f : {input == cat(write(a), _) : +List<U32>}
        e)

def two_first(~A: Data, ~read: +List<U32> -> Read(A), ~write: A -> +List<U32>, ~ok: A -> Type,
  ~holds: @+input:+List<U32> -> exact(A, ok, write, input, read(input)),
  -input: +List<U32>, r: Read(A), x: exact(A, ok, write, input, r)) ->
    exact(Two<A>, t => two_ok(A, ok, t), t => two_write(~A, ~write, t), input,
      two_then(~A, ~read, r)):
  match r:
    case None{}:
      Unit{}
    case Some{(+a, +rest)}:
      (y, e) = x
      two_last(~A, ~write, ~ok, input, a, rest, y, e, read(rest), holds(rest))

def two_exact(~A: Data, ~read: +List<U32> -> Read(A), ~write: A -> +List<U32>, ~ok: A -> Type,
  ~holds: @+input:+List<U32> -> exact(A, ok, write, input, read(input)), +input: +List<U32>) ->
    exact(Two<A>, t => two_ok(A, ok, t), t => two_write(~A, ~write, t), input,
      two_read(~A, ~read, input)):
  two_first(~A, ~read, ~write, ~ok, ~holds, input, read(input), holds(input))

# A u32 as two u16 halves: no Nat above 65535.
def halves_ok(t: Two<Nat>) -> Type:
  two_ok(Nat, nat_ok(2n), t)

def write_halves(t: Two<Nat>) -> +List<U32>:
  two_write(~Nat, ~(n => write_nat(2n, n)), t)

def read_halves(input: +List<U32>) -> Read(Two<Nat>):
  two_read(~Nat, ~(i => read_nat(2n, i)), input)

def u16_sound(+n: Nat, +rest: +List<U32>, ok: fits(16n, n)) ->
    {read_nat(2n, cat(write_nat(2n, n), rest)) == Some{(n, rest)} : Read(Nat)}:
  nat_sound(2n, n, rest, ok)

law halves_sound:
  for t: Two<Nat>
  for +rest: +List<U32>
  for ok: halves_ok(t)
  {read_halves(cat(write_halves(t), rest)) == Some{(t, rest)} : Read(Two<Nat>)}

def halves_sound(t, rest, ok):
  two_sound(~Nat, ~(i => read_nat(2n, i)), ~(n => write_nat(2n, n)), ~nat_ok(2n),
    ~u16_sound, t, rest, ok)

law halves_exact:
  for +input: +List<U32>
  exact(Two<Nat>, halves_ok, write_halves, input, read_halves(input))

def halves_exact(input):
  two_exact(~Nat, ~(i => read_nat(2n, i)), ~(n => write_nat(2n, n)), ~nat_ok(2n),
    ~(+i => nat_exact(2n, i)), input)

# A packed point: x is the high short and y the low one.
def point_ok(t: Two<Signed>) -> Type:
  two_ok(Signed, short_ok, t)

def write_point(t: Two<Signed>) -> +List<U32>:
  two_write(~Signed, ~write_short, t)

def read_point(input: +List<U32>) -> Read(Two<Signed>):
  two_read(~Signed, ~read_short, input)

law point_sound:
  for t: Two<Signed>
  for +rest: +List<U32>
  for ok: point_ok(t)
  {read_point(cat(write_point(t), rest)) == Some{(t, rest)} : Read(Two<Signed>)}

def point_sound(t, rest, ok):
  two_sound(~Signed, ~read_short, ~write_short, ~short_ok,
    ~short_sound, t, rest, ok)

law point_exact:
  for +input: +List<U32>
  exact(Two<Signed>, point_ok, write_point, input, read_point(input))

def point_exact(input):
  two_exact(~Signed, ~read_short, ~write_short, ~short_ok, ~short_exact, input)

law halves_raw:
  for t: Two<Nat>
  raw(write_halves(t))

def halves_raw(t):
  match t:
    case Two{+a, +b}:
      raw_cat(write_nat(2n, a), write_nat(2n, b), nat_raw(2n, a), nat_raw(2n, b))

law point_raw:
  for t: Two<Signed>
  raw(write_point(t))

def point_raw(t):
  match t:
    case Two{+a, +b}:
      raw_cat(write_short(a), write_short(b), short_raw(a), short_raw(b))

# Exactly n raw bytes
# -------------------

def count(xs: +List<U32>) -> Nat:
  List.length(&2, U32, xs)

def block_ok(n: Nat) -> +List<U32> -> Type:
  +xs => raw(xs) & {count(xs) == n : Nat}

def same_list(xs: +List<U32>) -> +List<U32>:
  xs

def block_put(h: U32, ok: Bool, r: Read(+List<U32>)) -> Read(+List<U32>):
  match ok:
    case False{}:
      None{}
    case True{}:
      match r:
        case None{}:
          None{}
        case Some{(xs, rest)}:
          Some{(h <> xs, rest)}

def read_block(n: Nat, input: +List<U32>) -> Read(+List<U32>):
  match n:
    case 0n:
      Some{(Nil{}, input)}
    case 1n+p:
      match input:
        case Nil{}:
          None{}
        case +h <> t:
          block_put(h, is_byte(h), read_block(p, t))

law block_sound:
  for xs: +List<U32>
  for +rest: +List<U32>
  for +ok: raw(xs)
  {read_block(count(xs), cat(xs, rest)) == Some{(xs, rest)} : Read(+List<U32>)}

def block_sound(xs, rest, ok):
  match xs:
    case Nil{}:
      {==}
    case +h <> +t:
      %Equal.sym(Bool, is_byte(h), True{}, and_left(is_byte(h), all_bytes(t), ok)) :
        {block_put(h, _, read_block(count(t), cat(t, rest))) == Some{(h <> t, rest)} : Read(+List<U32>)}
      %Equal.sym(Read(+List<U32>), read_block(count(t), cat(t, rest)), Some{(t, rest)},
        block_sound(t, rest, and_right(is_byte(h), all_bytes(t), ok))) :
        {block_put(h, True{}, _) == Some{(h <> t, rest)} : Read(+List<U32>)}
      {==}

def block_step(-p: Nat, +h: U32, -t: +List<U32>, ok: Bool, e: {is_byte(h) == ok : Bool},
  r: Read(+List<U32>), x: exact(+List<U32>, block_ok(p), same_list, t, r)) ->
    exact(+List<U32>, block_ok(1n+p), same_list, h <> t, block_put(h, ok, r)):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      match r:
        case None{}:
          Unit{}
        case Some{(+xs, +rest)}:
          (good, eq) = x
          (legal, len) = good
          ((both(is_byte(h), all_bytes(xs), e, legal),
            Equal.cong(Nat, Nat, n => 1n+n, count(xs), p, len)),
            Equal.cong(+List<U32>, +List<U32>, l => h <> l, t, cat(xs, rest), eq))

law block_exact:
  for n: Nat
  for +input: +List<U32>
  exact(+List<U32>, block_ok(n), same_list, input, read_block(n, input))

def block_exact(n, input):
  match n:
    case 0n:
      (({==}, {==}), {==})
    case 1n++p:
      match input:
        case Nil{}:
          Unit{}
        case +h <> +t:
          block_step(p, h, t, is_byte(h), {==}, read_block(p, t), block_exact(p, t))

# A fixed prefix, such as the "msch" header
# -----------------------------------------

def bit_eq(a: Bool, b: Bool) -> Bool:
  match a:
    case False{}:
      Bool.not(b)
    case True{}:
      b

def word_eq(k: Nat, a: Word(k), b: Word(k)) -> Bool:
  match k:
    case 0n:
      True{}
    case 1n+p:
      match a b:
        case WCon{x, s} WCon{y, t}:
          Bool.and(bit_eq(x, y), word_eq(p, s, t))

def word_refl(k: Nat, w: Word(k)) -> {word_eq(k, w, w) == True{} : Bool}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      match w:
        case WCon{b, t}:
          match b:
            case False{}:
              word_refl(p, t)
            case True{}:
              word_refl(p, t)

def word_same(k: Nat, a: Word(k), b: Word(k), e: {word_eq(k, a, b) == True{} : Bool}) ->
    {a == b : Word(k)}:
  match k:
    case 0n:
      match a b:
        case WNil{} WNil{}:
          {==}
    case 1n++p:
      match a b:
        case WCon{False{}, s} WCon{False{}, t}:
          Equal.cong(Word(p), Word(1n+p), w => WCon{False{}, w}, s, t, word_same(p, s, t, e))
        case WCon{True{}, s} WCon{True{}, t}:
          Equal.cong(Word(p), Word(1n+p), w => WCon{True{}, w}, s, t, word_same(p, s, t, e))
        case WCon{False{}, s} WCon{True{}, t}:
          Empty.absurd({WCon{False{}, s} == WCon{True{}, t} : Word.Con<p>}, clash(e))
        case WCon{True{}, s} WCon{False{}, t}:
          Empty.absurd({WCon{True{}, s} == WCon{False{}, t} : Word.Con<p>}, clash(e))

def same(a: U32, b: U32) -> Bool:
  match a b:
    case U32{x} U32{y}:
      word_eq(32n, x, y)

def same_refl(a: U32) -> {same(a, a) == True{} : Bool}:
  match a:
    case U32{x}:
      word_refl(32n, x)

def same_eq(a: U32, b: U32, e: {same(a, b) == True{} : Bool}) -> {a == b : U32}:
  match a b:
    case U32{x} U32{y}:
      Equal.cong(Word(32n), U32, w => U32{w}, x, y, word_same(32n, x, y, e))

def literal_ok(want: +List<U32>) -> Unit -> Type:
  u => raw(want)

def gate(ok: Bool, r: Read(Unit)) -> Read(Unit):
  match ok:
    case False{}:
      None{}
    case True{}:
      r

def read_literal(want: +List<U32>, input: +List<U32>) -> Read(Unit):
  match want:
    case Nil{}:
      Some{(Unit{}, input)}
    case w <> ws:
      match input:
        case Nil{}:
          None{}
        case +h <> t:
          gate(Bool.and(is_byte(h), same(w, h)), read_literal(ws, t))

law literal_sound:
  for want: +List<U32>
  for +rest: +List<U32>
  for +ok: raw(want)
  {read_literal(want, cat(want, rest)) == Some{(Unit{}, rest)} : Read(Unit)}

def literal_sound(want, rest, ok):
  match want:
    case Nil{}:
      {==}
    case +h <> +t:
      %Equal.sym(Bool, Bool.and(is_byte(h), same(h, h)), True{},
        both(is_byte(h), same(h, h), and_left(is_byte(h), all_bytes(t), ok), same_refl(h))) :
        {gate(_, read_literal(t, cat(t, rest))) == Some{(Unit{}, rest)} : Read(Unit)}
      literal_sound(t, rest, and_right(is_byte(h), all_bytes(t), ok))

def literal_step(+w: U32, +ws: +List<U32>, +h: U32, -t: +List<U32>, ok: Bool,
  +e: {Bool.and(is_byte(h), same(w, h)) == ok : Bool},
  r: Read(Unit), x: exact(Unit, literal_ok(ws), u => ws, t, r)) ->
    exact(Unit, literal_ok(w <> ws), u => w <> ws, h <> t, gate(ok, r)):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      match r:
        case None{}:
          Unit{}
        case Some{(u, +rest)}:
          (legal, eq) = x
          +wh = same_eq(w, h, and_right(is_byte(h), same(w, h), e))
          (both(is_byte(w), all_bytes(ws),
            %Equal.sym(U32, w, h, wh) : {is_byte(_) == True{} : Bool}
            and_left(is_byte(h), same(w, h), e), legal),
            %eq : {h <> t == w <> _ : +List<U32>}
            %wh : {_ <> t == w <> t : +List<U32>}
            {==})

law literal_exact:
  for +want: +List<U32>
  for +input: +List<U32>
  exact(Unit, literal_ok(want), u => want, input, read_literal(want, input))

def literal_exact(want, input):
  match want:
    case Nil{}:
      ({==}, {==})
    case +w <> +ws:
      match input:
        case Nil{}:
          Unit{}
        case +h <> +t:
          literal_step(w, ws, h, t, Bool.and(is_byte(h), same(w, h)), {==},
            read_literal(ws, t), literal_exact(ws, t))

# Java strings: a u16 byte length, then the raw bytes. The bytes are not
# checked to be valid modified UTF-8, which DataInput.readUTF would do.
# ----------------------------------------------------------------------

def utf_ok(xs: +List<U32>) -> Type:
  raw(xs) & fits(16n, count(xs))

def write_utf(xs: +List<U32>) -> +List<U32>:
  +ys = xs
  cat(write_nat(2n, count(ys)), ys)

def utf_body(r: Read(Nat)) -> Read(+List<U32>):
  match r:
    case None{}:
      None{}
    case Some{(n, rest)}:
      read_block(n, rest)

def read_utf(input: +List<U32>) -> Read(+List<U32>):
  utf_body(read_nat(2n, input))

law utf_sound:
  for +xs: +List<U32>
  for +rest: +List<U32>
  for ok: utf_ok(xs)
  {read_utf(cat(write_utf(xs), rest)) == Some{(xs, rest)} : Read(+List<U32>)}

def utf_sound(xs, rest, ok):
  (legal, len) = ok
  %cat_assoc(write_nat(2n, count(xs)), xs, rest) :
    {utf_body(read_nat(2n, _)) == Some{(xs, rest)} : Read(+List<U32>)}
  %Equal.sym(Read(Nat), read_nat(2n, cat(write_nat(2n, count(xs)), cat(xs, rest))),
    Some{(count(xs), cat(xs, rest))}, nat_sound(2n, count(xs), cat(xs, rest), len)) :
    {utf_body(_) == Some{(xs, rest)} : Read(+List<U32>)}
  block_sound(xs, rest, legal)

def utf_last(-input: +List<U32>, -n: Nat, -mid: +List<U32>, fit_n: fits(16n, n),
  e: {input == cat(write_nat(2n, n), mid) : +List<U32>}, r: Read(+List<U32>),
  x: exact(+List<U32>, block_ok(n), same_list, mid, r)) ->
    exact(+List<U32>, utf_ok, write_utf, input, r):
  match r:
    case None{}:
      Unit{}
    case Some{(+xs, +rest)}:
      (good, f) = x
      (legal, l) = good
      +len = {l : {count(xs) == n : Nat}}
      ((legal,
        %Equal.sym(Nat, count(xs), n, len) : fits(16n, _)
        fit_n),
        %cat_assoc(write_nat(2n, count(xs)), xs, rest) : {input == _ : +List<U32>}
        %f : {input == cat(write_nat(2n, count(xs)), _) : +List<U32>}
        %Equal.sym(Nat, count(xs), n, len) : {input == cat(write_nat(2n, _), mid) : +List<U32>}
        e)

def utf_from(-input: +List<U32>, r: Read(Nat),
  x: exact(Nat, nat_ok(2n), n => write_nat(2n, n), input, r)) ->
    exact(+List<U32>, utf_ok, write_utf, input, utf_body(r)):
  match r:
    case None{}:
      Unit{}
    case Some{(+n, +rest)}:
      (len, e) = x
      utf_last(input, n, rest, len, e, read_block(n, rest), block_exact(n, rest))

law utf_exact:
  for +input: +List<U32>
  exact(+List<U32>, utf_ok, write_utf, input, read_utf(input))

def utf_exact(input):
  utf_from(input, read_nat(2n, input), nat_exact(2n, input))

law utf_raw:
  for +xs: +List<U32>
  for ok: raw(xs)
  raw(write_utf(xs))

def utf_raw(xs, ok):
  raw_cat(write_nat(2n, count(xs)), xs, nat_raw(2n, count(xs)), ok)
