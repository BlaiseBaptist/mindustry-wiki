import Base

# A total zlib (RFC 1950/1951) decoder and a stored-block encoder.
# A list holds one U32 per byte. The decoder is a state machine that eats one
# input byte per step and recurses on the input itself, so there is no fuel:
# None always means malformed, truncated, or a value that is not a byte.
#
# Checks follow zlib's inflate, which java.util.zip.Inflater wraps.
# - Bytes after the Adler-32 trailer are ignored: Schematics.read never looks
#   past the data it needs. They must still be bytes (< 256).
# - FDICT is rejected. Java reports end of stream there, so the read fails too.
# - As in zlib, a distance may exceed the window size the header declares.
# Stricter than Java: the reader stops after its last tile, so Java also takes
# a stream cut after the last byte read (a missing trailer, say), or damaged
# past data that is never read. Here the whole stream must be sound. A wrong
# checksum right after the last byte read fails in Java too.

# Huffman trees
# -------------

# Hole is an unassigned code.
type Tree is Data:
  Hole{}
  Leaf{symbol: U32}
  Fork{zero: Tree, one: Tree}

def leaf(hit: Bool, symbol: U32, rest: +List<Tree>) -> +List<Tree>:
  match hit:
    case False{}:
      rest
    case True{}:
      Leaf{symbol} <> rest

def leaves(lens: +List<Nat>, +depth: Nat, +symbol: U32, rest: +List<Tree>) -> +List<Tree>:
  match lens:
    case Nil{}:
      rest
    case n <> t:
      leaf(Nat.is_eq(n, depth), symbol, leaves(t, depth, (symbol + 1 : U32), rest))

def pairs(nodes: +List<Tree>) -> +List<Tree>:
  match nodes:
    case Nil{}:
      Nil{}
    case a <> Nil{}:
      [Fork{a, Hole{}}]
    case a <> b <> t:
      Fork{a, b} <> pairs(t)

# Canonical codes: at each depth the leaves come first, then the parents of
# the next depth. Returns the nodes at depth 0.
def levels(depth: Nat, +lens: +List<Nat>, below: +List<Tree>) -> +List<Tree>:
  match depth:
    case 0n:
      below
    case 1n++p:
      levels(p, lens, pairs(leaves(lens, 1n+p, 0, below)))

def full(t: Tree) -> Bool:
  match t:
    case Hole{}:
      False{}
    case Leaf{s}:
      True{}
    case Fork{a, b}:
      Bool.and(full(a), full(b))

def keep(ok: Bool, t: Tree) -> Maybe<&2, Tree>:
  match ok:
    case False{}:
      None{}
    case True{}:
      Some{t}

# Two roots mean over-subscribed lengths, a hole means incomplete ones.
def complete(roots: +List<Tree>) -> Maybe<&2, Tree>:
  match roots:
    case +t <> Nil{}:
      keep(full(t), t)
    case other:
      None{}

# zlib also takes a single one-bit code or no code at all.
def loose(roots: +List<Tree>) -> Maybe<&2, Tree>:
  match roots:
    case Nil{}:
      Some{Hole{}}
    case Fork{Leaf{s}, Hole{}} <> Nil{}:
      Some{Fork{Leaf{s}, Hole{}}}
    case other:
      complete(other)

def roots(lens: +List<Nat>) -> +List<Tree>:
  levels(15n, lens, Nil{})

# Tables
# ------

type Span is Data:
  Span{base: U32, extra: Nat}

def lengths() -> +List<Span>:
  [Span{3, 0n}, Span{4, 0n}, Span{5, 0n}, Span{6, 0n}, Span{7, 0n}, Span{8, 0n},
    Span{9, 0n}, Span{10, 0n}, Span{11, 1n}, Span{13, 1n}, Span{15, 1n}, Span{17, 1n},
    Span{19, 2n}, Span{23, 2n}, Span{27, 2n}, Span{31, 2n}, Span{35, 3n}, Span{43, 3n},
    Span{51, 3n}, Span{59, 3n}, Span{67, 4n}, Span{83, 4n}, Span{99, 4n}, Span{115, 4n},
    Span{131, 5n}, Span{163, 5n}, Span{195, 5n}, Span{227, 5n}, Span{258, 0n}]

def distances() -> +List<Span>:
  [Span{1, 0n}, Span{2, 0n}, Span{3, 0n}, Span{4, 0n}, Span{5, 1n}, Span{7, 1n},
    Span{9, 2n}, Span{13, 2n}, Span{17, 3n}, Span{25, 3n}, Span{33, 4n}, Span{49, 4n},
    Span{65, 5n}, Span{97, 5n}, Span{129, 6n}, Span{193, 6n}, Span{257, 7n}, Span{385, 7n},
    Span{513, 8n}, Span{769, 8n}, Span{1025, 9n}, Span{1537, 9n}, Span{2049, 10n},
    Span{3073, 10n}, Span{4097, 11n}, Span{6145, 11n}, Span{8193, 12n}, Span{12289, 12n},
    Span{16385, 13n}, Span{24577, 13n}]

# Where the length of each code-length symbol sits in the transmitted order.
def places() -> +List<Nat>:
  [3n, 17n, 15n, 13n, 11n, 9n, 7n, 5n, 4n, 6n, 8n, 10n, 12n, 14n, 16n, 18n, 0n, 1n, 2n]

def arrange(places: +List<Nat>, +sent: +List<Nat>) -> +List<Nat>:
  match places:
    case Nil{}:
      Nil{}
    case p <> t:
      Maybe.default(&2, Nat, List.get(&2, Nat, sent, p), 0n) <> arrange(t, sent)

def fixed_lengths() -> +List<Nat>:
  List.append(&2, Nat, List.replicate(Nat, 144n, 8n),
    List.append(&2, Nat, List.replicate(Nat, 112n, 9n),
      List.append(&2, Nat, List.replicate(Nat, 24n, 7n), List.replicate(Nat, 8n, 8n))))

# Bit machine
# -----------

# The trees of a compressed block, and whether it is the last block.
type Env is Data:
  Env{last: Bool, lit: Tree, dist: Tree}

# A dynamic header: literal count and the code-length tree.
type Plan is Data:
  Plan{last: Bool, lits: Nat, root: Tree}

# What a little-endian number being read is for.
type Field is Data:
  Hlit{last: Bool}
  Hdist{last: Bool, lits: Nat}
  Hclen{last: Bool, lits: Nat, dists: Nat}
  Clen{last: Bool, lits: Nat, dists: Nat, left: Nat, sent: +List<Nat>}
  Again{plan: Plan, left: Nat, lens: +List<Nat>, value: Nat, base: Nat}
  Extra{env: Env, base: U32}
  Far{env: Env, len: Nat, base: U32}

type Mode is Data:
  Final{}
  Type0{last: Bool}
  Type1{last: Bool, low: Bool}
  # need more bits after the next one
  Count{need: Nat, weight: U32, sum: U32, field: Field}
  Meta{node: Tree, plan: Plan, left: Nat, lens: +List<Nat>}
  Lit{node: Tree, env: Env}
  Dist{node: Tree, env: Env, len: Nat}
  # skip to the byte boundary, then a stored block or the trailer
  Align{last: Bool}
  Trail{}
  Broken{}

# out is the output so far, newest byte first.
type Run is Data:
  Run{mode: Mode, out: +List<U32>}

def next(last: Bool) -> Mode:
  match last:
    case False{}:
      Final{}
    case True{}:
      Trail{}

def start(env: Env) -> Mode:
  Env{last, +lit, dist} = env
  Lit{lit, Env{last, lit, dist}}

def dist_mode(env: Env, len: U32) -> Mode:
  Env{last, lit, +dist} = env
  Dist{dist, Env{last, lit, dist}, U32.to_nat(len)}

def block(last: Bool, lit: Maybe<&2, Tree>, dist: Maybe<&2, Tree>) -> Mode:
  match lit dist:
    case Some{l} Some{d}:
      start(Env{last, l, d})
    case _ _:
      Broken{}

def fixed(last: Bool) -> Mode:
  block(last, complete(roots(fixed_lengths())), complete(roots(List.replicate(Nat, 32n, 5n))))

def kind(last: Bool, low: Bool, high: Bool) -> Mode:
  match low high:
    case False{} False{}:
      Align{last}
    case True{} False{}:
      fixed(last)
    case False{} True{}:
      Count{4n, 1, 0, Hlit{last}}
    case True{} True{}:
      Broken{}

# A dynamic block needs an end-of-block code.
def dynamic.if(last: Bool, +lits: Nat, +lens: +List<Nat>, eob: Maybe<&2, Nat>) -> Mode:
  match eob:
    case Some{1n+p}:
      block(last, loose(roots(List.take(&2, Nat, lens, lits))),
        loose(roots(List.drop(&2, Nat, lens, lits))))
    case other:
      Broken{}

def dynamic(plan: Plan, +lens: +List<Nat>) -> Mode:
  Plan{last, lits, root} = plan
  dynamic.if(last, lits, lens, List.get(&2, Nat, lens, 256n))

def meta(plan: Plan, left: Nat, lens: +List<Nat>) -> Mode:
  Plan{last, lits, +root} = plan
  Meta{root, Plan{last, lits, root}, left, lens}

# Append n copies of value to the code lengths, of which left are missing.
def push(n: Nat, left: Nat, +value: Nat, lens: +List<Nat>, plan: Plan) -> Mode:
  match n left:
    case 0n 0n:
      dynamic(plan, List.reverse(&2, Nat, lens))
    case 0n 1n+l:
      meta(plan, 1n+l, lens)
    case 1n+p 0n:
      Broken{}
    case 1n+p 1n+l:
      push(p, l, value, value <> lens, plan)

def again(lens: +List<Nat>, plan: Plan, left: Nat) -> Mode:
  match lens:
    case Nil{}:
      Broken{}
    case +h <> t:
      Count{1n, 1, 0, Again{plan, left, h <> t, h, 3n}}

def meta_symbol(symbol: Nat, plan: Plan, left: Nat, lens: +List<Nat>) -> Mode:
  match symbol:
    case 16n:
      again(lens, plan, left)
    case 17n:
      Count{2n, 1, 0, Again{plan, left, lens, 0n, 3n}}
    case 18n:
      Count{6n, 1, 0, Again{plan, left, lens, 0n, 11n}}
    case n:
      push(1n, left, n, lens, plan)

def meta_root(last: Bool, lits: Nat, left: Nat, root: Maybe<&2, Tree>) -> Mode:
  match root:
    case None{}:
      Broken{}
    case Some{t}:
      meta(Plan{last, lits, t}, left, Nil{})

def clen(left: Nat, last: Bool, +lits: Nat, dists: Nat, sent: +List<Nat>) -> Mode:
  match left:
    case 0n:
      meta_root(last, lits, Nat.add(lits, dists),
        complete(roots(arrange(places(), List.reverse(&2, Nat, sent)))))
    case 1n+p:
      Count{2n, 1, 0, Clen{last, lits, dists, p, sent}}

def sized(ok: Bool, last: Bool, +lits: Nat, dists: Nat, left: Nat) -> Mode:
  match ok:
    case False{}:
      Broken{}
    case True{}:
      clen(left, last, lits, dists, Nil{})

# The last n bytes, oldest first; None if the distance is too far back.
def recent(n: Nat, out: +List<U32>, found: +List<U32>) -> Maybe<&2, +List<U32>>:
  match n out:
    case 0n _:
      Some{found}
    case 1n+p Nil{}:
      None{}
    case 1n+p h <> t:
      recent(p, t, h <> found)

# Overlapping copies repeat the period all.
def copy(n: Nat, rest: +List<U32>, +all: +List<U32>, out: +List<U32>) -> +List<U32>:
  match n:
    case 0n:
      out
    case 1n+p:
      match rest all:
        case h <> t _:
          copy(p, t, all, h <> out)
        case Nil{} Nil{}:
          out
        case Nil{} +h <> +t:
          copy(p, t, h <> t, h <> out)

def back(found: Maybe<&2, +List<U32>>, env: Env, len: Nat, out: +List<U32>) -> Run:
  match found:
    case None{}:
      Run{Broken{}, out}
    case Some{+all}:
      Run{start(env), copy(len, all, all, out)}

def number(field: Field, v: U32, +out: +List<U32>) -> Run:
  match field:
    case Hlit{last}:
      Run{Count{4n, 1, 0, Hdist{last, U32.to_nat((v + 257 : U32))}}, out}
    case Hdist{last, lits}:
      Run{Count{3n, 1, 0, Hclen{last, lits, U32.to_nat((v + 1 : U32))}}, out}
    case Hclen{last, +lits, +dists}:
      Run{sized(Nat.is_le(lits, U32.to_nat(286)) && Nat.is_le(dists, 30n), last, lits, dists,
        U32.to_nat((v + 4 : U32))), out}
    case Clen{last, lits, dists, left, sent}:
      Run{clen(left, last, lits, dists, U32.to_nat(v) <> sent), out}
    case Again{plan, left, lens, value, base}:
      Run{push(Nat.add(base, U32.to_nat(v)), left, value, lens, plan), out}
    case Extra{env, base}:
      Run{dist_mode(env, (base + v : U32)), out}
    case Far{env, len, base}:
      back(recent(U32.to_nat((base + v : U32)), out, Nil{}), env, len, out)

def count(need: Nat, weight: U32, sum: U32, field: Field, out: +List<U32>) -> Run:
  match need:
    case 0n:
      number(field, sum, out)
    case 1n+p:
      Run{Count{p, weight, sum, field}, out}

# A base value followed by its extra bits, if any.
def ranged(extra: Nat, field: Field, out: +List<U32>) -> Run:
  match extra:
    case 0n:
      number(field, 0, out)
    case 1n+p:
      Run{Count{p, 1, 0, field}, out}

def length(span: Maybe<&2, Span>, env: Env, out: +List<U32>) -> Run:
  match span:
    case None{}:
      Run{Broken{}, out}
    case Some{Span{base, extra}}:
      ranged(extra, Extra{env, base}, out)

def distance(span: Maybe<&2, Span>, env: Env, len: Nat, out: +List<U32>) -> Run:
  match span:
    case None{}:
      Run{Broken{}, out}
    case Some{Span{base, extra}}:
      ranged(extra, Far{env, len, base}, out)

def ended(env: Env) -> Mode:
  Env{last, lit, dist} = env
  next(last)

def literal(order: Cmp, symbol: U32, env: Env, out: +List<U32>) -> Run:
  match order:
    case LT{}:
      Run{start(env), symbol <> out}
    case EQ{}:
      Run{ended(env), out}
    case GT{}:
      length(List.get(&2, Span, lengths(), U32.to_nat((symbol - 257 : U32))), env, out)

def branch(node: Tree, bit: Bool) -> Tree:
  match node bit:
    case Fork{a, b} False{}:
      a
    case Fork{a, b} True{}:
      b
    case _ _:
      Hole{}

def meta_node(node: Tree, plan: Plan, left: Nat, lens: +List<Nat>) -> Mode:
  match node:
    case Hole{}:
      Broken{}
    case Leaf{s}:
      meta_symbol(U32.to_nat(s), plan, left, lens)
    case Fork{a, b}:
      Meta{Fork{a, b}, plan, left, lens}

def lit_node(node: Tree, env: Env, out: +List<U32>) -> Run:
  match node:
    case Hole{}:
      Run{Broken{}, out}
    case Leaf{+s}:
      literal(U32.cmp(s, 256), s, env, out)
    case Fork{a, b}:
      Run{Lit{Fork{a, b}, env}, out}

def dist_node(node: Tree, env: Env, len: Nat, out: +List<U32>) -> Run:
  match node:
    case Hole{}:
      Run{Broken{}, out}
    case Leaf{s}:
      distance(List.get(&2, Span, distances(), U32.to_nat(s)), env, len, out)
    case Fork{a, b}:
      Run{Dist{Fork{a, b}, env, len}, out}

def bit(run: Run, b: Bool) -> Run:
  match run:
    case Run{Final{}, out}:
      Run{Type0{b}, out}
    case Run{Type0{last}, out}:
      Run{Type1{last, b}, out}
    case Run{Type1{last, low}, out}:
      Run{kind(last, low, b), out}
    case Run{Count{need, +weight, sum, field}, out}:
      count(need, (weight + weight : U32), (sum + Bool.pick(U32, b, weight, 0) : U32), field, out)
    case Run{Meta{node, plan, left, lens}, out}:
      Run{meta_node(branch(node, b), plan, left, lens), out}
    case Run{Lit{node, env}, out}:
      lit_node(branch(node, b), env, out)
    case Run{Dist{node, env, len}, out}:
      dist_node(branch(node, b), env, len, out)
    case Run{Align{last}, out}:
      Run{Align{last}, out}
    case Run{Trail{}, out}:
      Run{Trail{}, out}
    case Run{Broken{}, out}:
      Run{Broken{}, out}

# Byte machine
# ------------

type State is Data:
  Cmf{}
  Flg{cmf: U32}
  Bits{run: Run}
  Len0{last: Bool, out: +List<U32>}
  Len1{last: Bool, out: +List<U32>, lo: U32}
  Len2{last: Bool, out: +List<U32>, lo: U32, hi: U32}
  Len3{last: Bool, out: +List<U32>, lo: U32, hi: U32, nlo: U32}
  # more bytes after the next one
  Copy{more: Nat, last: Bool, out: +List<U32>}
  Sum0{out: +List<U32>}
  Sum1{out: +List<U32>, a: U32}
  Sum2{out: +List<U32>, a: U32, b: U32}
  Sum3{out: +List<U32>, a: U32, b: U32, c: U32}
  End{bytes: +List<U32>}
  Bad{}

def settle(run: Run) -> State:
  match run:
    case Run{Align{last}, out}:
      Len0{last, out}
    case Run{Trail{}, out}:
      Sum0{out}
    case Run{Broken{}, out}:
      Bad{}
    case Run{mode, out}:
      Bits{Run{mode, out}}

def eat(run: Run, byte: U32) -> State:
  match byte:
    case U32{WCon{a, WCon{b, WCon{c, WCon{d, WCon{e, WCon{f, WCon{g, WCon{h, _}}}}}}}}}:
      settle(bit(bit(bit(bit(bit(bit(bit(bit(run, a), b), c), d), e), f), g), h))

def begin(ok: Bool) -> State:
  match ok:
    case False{}:
      Bad{}
    case True{}:
      Bits{Run{Final{}, Nil{}}}

# Deflate, a window of at most 32K, a header checksum, no preset dictionary.
def header(+cmf: U32, +flg: U32) -> Bool:
  U32.is_eq(U32.and(cmf, 15), 8) && U32.is_lt(cmf, 128)
    && U32.is_zero(((cmf * 256 + flg) % 31 : U32)) && U32.is_zero(U32.and(flg, 32))

def stored_next(last: Bool, out: +List<U32>) -> State:
  match last:
    case False{}:
      Bits{Run{Final{}, out}}
    case True{}:
      Sum0{out}

def raw(n: Nat, last: Bool, out: +List<U32>) -> State:
  match n:
    case 0n:
      stored_next(last, out)
    case 1n+p:
      Copy{p, last, out}

# The lowest eight bits of a word, and the rest.
def byte(-p: Nat, w: Word(8n+p)) -> U32:
  match w:
    case WCon{a, WCon{b, WCon{c, WCon{d, WCon{e, WCon{f, WCon{g, WCon{h, _}}}}}}}}:
      U32{WCon{a, WCon{b, WCon{c, WCon{d, WCon{e, WCon{f, WCon{g, WCon{h, Word.zero(24n)}}}}}}}}}

def upper(-p: Nat, w: Word(8n+p)) -> Word(p):
  match w:
    case WCon{_, WCon{_, WCon{_, WCon{_, WCon{_, WCon{_, WCon{_, WCon{_, t}}}}}}}}:
      t

# The low bytes of lo and hi as one 16-bit word.
def join(lo: U32, hi: U32) -> Word(16n):
  match lo hi:
    case U32{WCon{a, WCon{b, WCon{c, WCon{d, WCon{e, WCon{f, WCon{g, WCon{h, _}}}}}}}}}
         U32{WCon{i, WCon{j, WCon{k, WCon{l, WCon{m, WCon{n, WCon{o, WCon{p, _}}}}}}}}}:
      WCon{a, WCon{b, WCon{c, WCon{d, WCon{e, WCon{f, WCon{g, WCon{h,
        WCon{i, WCon{j, WCon{k, WCon{l, WCon{m, WCon{n, WCon{o, WCon{p, WNil{}}}}}}}}}}}}}}}}}

def sized_raw(ok: Bool, lo: U32, hi: U32, last: Bool, out: +List<U32>) -> State:
  match ok:
    case False{}:
      Bad{}
    case True{}:
      raw(Word.to_nat(16n, join(lo, hi)), last, out)

# Adler-32
# --------

# a and b are the two running sums.
def adler(xs: +List<U32>, a: U32, b: U32) -> U32 & U32:
  match xs:
    case Nil{}:
      (a, b)
    case h <> t:
      +c = ((a + h) % 65521 : U32)
      adler(t, c, ((b + c) % 65521 : U32))

def low(x: U32) -> U32:
  match x:
    case U32{w}:
      byte(24n, w)

def high(x: U32) -> U32:
  match x:
    case U32{w}:
      byte(16n, upper(24n, w))

def split(sums: U32 & U32) -> +List<U32>:
  (+a, +b) = sums
  [high(b), low(b), high(a), low(a)]

# The trailer, compared byte by byte and never reassembled.
def trailer(xs: +List<U32>) -> +List<U32>:
  split(adler(xs, 1, 0))

def same(xs: +List<U32>, ys: +List<U32>) -> Bool:
  match xs ys:
    case Nil{} Nil{}:
      True{}
    case x <> xt y <> yt:
      Bool.and(U32.is_eq(x, y), same(xt, yt))
    case _ _:
      False{}

def verified(ok: Bool, xs: +List<U32>) -> State:
  match ok:
    case False{}:
      Bad{}
    case True{}:
      End{xs}

def finish(+xs: +List<U32>, sum: +List<U32>) -> State:
  verified(same(sum, trailer(xs)), xs)

# Decoder
# -------

def step(s: State, +x: U32) -> State:
  match s:
    case Cmf{}:
      Flg{x}
    case Flg{cmf}:
      begin(header(cmf, x))
    case Bits{run}:
      eat(run, x)
    case Len0{last, out}:
      Len1{last, out, x}
    case Len1{last, out, lo}:
      Len2{last, out, lo, x}
    case Len2{last, out, lo, hi}:
      Len3{last, out, lo, hi, x}
    case Len3{last, out, +lo, +hi, nlo}:
      sized_raw(Bool.and(U32.is_eq(nlo, U32.xor(255, lo)), U32.is_eq(x, U32.xor(255, hi))),
        lo, hi, last, out)
    case Copy{more, last, out}:
      raw(more, last, x <> out)
    case Sum0{out}:
      Sum1{out, x}
    case Sum1{out, a}:
      Sum2{out, a, x}
    case Sum2{out, a, b}:
      Sum3{out, a, b, x}
    case Sum3{out, a, b, c}:
      finish(List.reverse(&2, U32, out), [a, b, c, x])
    case End{bytes}:
      End{bytes}
    case Bad{}:
      Bad{}

def result(s: State) -> Maybe<&2, +List<U32>>:
  match s:
    case End{bytes}:
      Some{bytes}
    case other:
      None{}

def run(xs: +List<U32>, s: State) -> Maybe<&2, +List<U32>>:
  match xs:
    case Nil{}:
      result(s)
    case x <> t:
      run(t, step(s, x))

# ok, and every element is a byte.
def bytes(xs: +List<U32>, ok: Bool) -> Bool:
  match xs:
    case Nil{}:
      ok
    case h <> t:
      bytes(t, Bool.and(ok, U32.is_lt(h, 256)))

def inflate.if(ok: Bool, xs: +List<U32>) -> Maybe<&2, +List<U32>>:
  match ok:
    case False{}:
      None{}
    case True{}:
      run(xs, Cmf{})

def inflate(+xs: +List<U32>) -> Maybe<&2, +List<U32>>:
  inflate.if(bytes(xs, True{}), xs)

# Encoder
# -------

def flag(last: Bool) -> U32:
  U32{WCon{last, Word.zero(31n)}}

# The header of a stored block of w bytes.
def frame(last: Bool, +w: Word(16n), rest: +List<U32>) -> +List<U32>:
  +lo = byte(8n, w)
  +hi = byte(0n, upper(8n, w))
  flag(last) <> lo <> hi <> U32.xor(255, lo) <> U32.xor(255, hi) <> rest

# All ones: 65535 at 16 bits.
def maxed(n: Nat, w: Word(n)) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+p:
      match w:
        case WCon{b, t}:
          Bool.and(b, maxed(p, t))

# block is the open block, newest byte first, w its length and full whether w
# is all ones. Tail calls within a block keep the stack one frame per block.
def blocks(xs: +List<U32>, +w: Word(16n), full: Bool, block: +List<U32>, end: +List<U32>) ->
    +List<U32>:
  match xs:
    case Nil{}:
      frame(True{}, w, List.reverse.go(&2, U32, block, end))
    case x <> t:
      match full:
        case False{}:
          +v = Word.inc(16n, w)
          blocks(t, v, maxed(16n, v), x <> block, end)
        case True{}:
          frame(False{}, w, List.reverse.go(&2, U32, block,
            blocks(t, Word.inc(16n, Word.zero(16n)), False{}, [x], end)))

# Stored blocks of 65535 bytes, the last one shorter.
def stored(+xs: +List<U32>) -> +List<U32>:
  120 <> 1 <> blocks(xs, Word.zero(16n), False{}, Nil{}, trailer(xs))

# Proofs
# ------

law cmp_refl:
  for n: Nat
  for +w: Word(n)
  {EQ{} == Word.cmp(n, w, w) : Cmp}

def cmp_refl(n, w):
  match n:
    case 0n:
      {==}
    case 1n+p:
      match w:
        case WCon{False{}, +t}:
          %cmp_refl(p, t) : {EQ{} == Word.cmp.fin(False{}, False{}, _) : Cmp}
          {==}
        case WCon{True{}, +t}:
          %cmp_refl(p, t) : {EQ{} == Word.cmp.fin(True{}, True{}, _) : Cmp}
          {==}

law eq_refl:
  for +x: U32
  {True{} == U32.is_eq(x, x) : Bool}

def eq_refl(x):
  match x:
    case U32{+w}:
      Equal.cong(Cmp, Bool, c => Cmp.is_eq(c), EQ{}, Word.cmp(32n, w, w), cmp_refl(32n, w))

law same_refl:
  for +xs: +List<U32>
  {True{} == same(xs, xs) : Bool}

def same_refl(xs):
  match xs:
    case Nil{}:
      {==}
    case x <> t:
      %eq_refl(x) : {True{} == Bool.and(_, same(t, t)) : Bool}
      same_refl(t)

# Block lengths

def truth(b: Bool) -> Type:
  match b:
    case False{}:
      Empty
    case True{}:
      Unit

def absurd(e: {False{} == True{} : Bool}) -> Empty:
  %Equal.sym(Bool, False{}, True{}, e) : truth(_)
  Unit{}

# Incrementing adds one, unless the word is all ones.
law inc_nat:
  for n: Nat
  for w: Word(n)
  for e: {maxed(n, w) == False{} : Bool}
  {Word.to_nat(n, Word.inc(n, w)) == 1n+Word.to_nat(n, w) : Nat}

def inc_nat(n, w, e):
  match n:
    case 0n:
      Empty.absurd({Word.to_nat(0n, Word.inc(0n, w)) == 1n+Word.to_nat(0n, w) : Nat},
        absurd(Equal.sym(Bool, True{}, False{}, e)))
    case 1n+p:
      match w:
        case WCon{False{}, t}:
          {==}
        case WCon{True{}, t}:
          Equal.cong(Nat, Nat, k => Nat.double(k), Word.to_nat(p, Word.inc(p, t)),
            1n+Word.to_nat(p, t), inc_nat(p, t, e))

# Length plus n.
def tally(xs: +List<U32>, n: Nat) -> Nat:
  match xs:
    case Nil{}:
      n
    case x <> t:
      tally(t, 1n+n)

law tally_succ:
  for xs: +List<U32>
  for n: Nat
  {1n+tally(xs, n) == tally(xs, 1n+n) : Nat}

def tally_succ(xs, n):
  match xs:
    case Nil{}:
      {==}
    case x <> t:
      tally_succ(t, 1n+n)

# Reading a stored stream

law framed:
  for +last: Bool
  for +w: Word(16n)
  for +rest: +List<U32>
  for +out: +List<U32>
  {run(frame(last, w, rest), Bits{Run{Final{}, out}})
    == run(rest, raw(Word.to_nat(16n, w), last, out)) : Maybe<&2, +List<U32>>}

def framed(last, w, rest, out):
  match w:
    case WCon{+a, WCon{+b, WCon{+c, WCon{+d, WCon{+e, WCon{+f, WCon{+g, WCon{+h,
        WCon{+i, WCon{+j, WCon{+k, WCon{+l, WCon{+m, WCon{+n, WCon{+o, WCon{+p, WNil{}}}}}}}}}}}}}}}}}:
      +v = {WCon{a, WCon{b, WCon{c, WCon{d, WCon{e, WCon{f, WCon{g, WCon{h,
        WCon{i, WCon{j, WCon{k, WCon{l, WCon{m, WCon{n, WCon{o, WCon{p, WNil{}}}}}}}}}}}}}}}}} : Word(16n)}
      +lo = byte(8n, v)
      +hi = byte(0n, upper(8n, v))
      %eq_refl(U32.xor(255, lo)) :
        {run(rest, sized_raw(Bool.and(_, U32.is_eq(U32.xor(255, hi), U32.xor(255, hi))),
          lo, hi, last, out)) == run(rest, raw(Word.to_nat(16n, v), last, out))
          : Maybe<&2, +List<U32>>}
      %eq_refl(U32.xor(255, hi)) :
        {run(rest, sized_raw(_, lo, hi, last, out))
          == run(rest, raw(Word.to_nat(16n, v), last, out)) : Maybe<&2, +List<U32>>}
      {==}

law copied:
  for +block: +List<U32>
  for +rest: +List<U32>
  for +n: Nat
  for +last: Bool
  for +out: +List<U32>
  {run(List.reverse.go(&2, U32, block, rest), raw(tally(block, n), last, out))
    == run(rest, raw(n, last, List.append(&2, U32, block, out))) : Maybe<&2, +List<U32>>}

def copied(block, rest, n, last, out):
  match block:
    case Nil{}:
      {==}
    case x <> t:
      copied(t, x <> rest, 1n+n, last, out)

# One whole stored block.
law framed_copy:
  for +last: Bool
  for +w: Word(16n)
  for +block: +List<U32>
  for +rest: +List<U32>
  for +out: +List<U32>
  for size: {Word.to_nat(16n, w) == tally(block, 0n) : Nat}
  {run(frame(last, w, List.reverse.go(&2, U32, block, rest)), Bits{Run{Final{}, out}})
    == run(rest, stored_next(last, List.append(&2, U32, block, out))) : Maybe<&2, +List<U32>>}

def framed_copy(last, w, block, rest, out, size):
  +body = List.reverse.go(&2, U32, block, rest)
  %Equal.sym(Maybe<&2, +List<U32>>, run(frame(last, w, body), Bits{Run{Final{}, out}}),
    run(body, raw(Word.to_nat(16n, w), last, out)), framed(last, w, body, out)) :
      {_ == run(rest, stored_next(last, List.append(&2, U32, block, out)))
        : Maybe<&2, +List<U32>>}
  %Equal.sym(Nat, Word.to_nat(16n, w), tally(block, 0n), size) :
    {run(body, raw(_, last, out))
      == run(rest, stored_next(last, List.append(&2, U32, block, out))) : Maybe<&2, +List<U32>>}
  copied(block, rest, 0n, last, out)

# All blocks: the machine reaches the trailer holding every byte.
law walked:
  for +xs: +List<U32>
  for +w: Word(16n)
  for +full: Bool
  for +block: +List<U32>
  for +end: +List<U32>
  for +out: +List<U32>
  for +top: {maxed(16n, w) == full : Bool}
  for +size: {Word.to_nat(16n, w) == tally(block, 0n) : Nat}
  {run(blocks(xs, w, full, block, end), Bits{Run{Final{}, out}})
    == run(end, Sum0{List.reverse.go(&2, U32, xs, List.append(&2, U32, block, out))})
      : Maybe<&2, +List<U32>>}

def walked(xs, w, full, block, end, out, top, size):
  match xs:
    case Nil{}:
      framed_copy(True{}, w, block, end, out, size)
    case x <> t:
      match full:
        case False{}:
          +v = Word.inc(16n, w)
          walked(t, v, maxed(16n, v), x <> block, end, out, {==},
            Equal.trans(Nat, Word.to_nat(16n, v), 1n+Word.to_nat(16n, w), tally(block, 1n),
              inc_nat(16n, w, top),
              Equal.trans(Nat, 1n+Word.to_nat(16n, w), 1n+tally(block, 0n), tally(block, 1n),
                Equal.cong(Nat, Nat, k => 1n+k, Word.to_nat(16n, w), tally(block, 0n), size),
                tally_succ(block, 0n))))
        case True{}:
          +one = {Word.inc(16n, Word.zero(16n)) : Word(16n)}
          +more = blocks(t, one, False{}, [x], end)
          +seen = List.append(&2, U32, block, out)
          Equal.trans(Maybe<&2, +List<U32>>,
            run(frame(False{}, w, List.reverse.go(&2, U32, block, more)), Bits{Run{Final{}, out}}),
            run(more, Bits{Run{Final{}, seen}}),
            run(end, Sum0{List.reverse.go(&2, U32, t, x <> seen)}),
            framed_copy(False{}, w, block, more, out, size),
            walked(t, one, False{}, [x], end, seen, {==}, {==}))

law reversed:
  for +xs: +List<U32>
  for +out: +List<U32>
  {List.reverse(&2, U32, List.reverse.go(&2, U32, xs, out))
    == List.reverse.go(&2, U32, out, xs) : +List<U32>}

def reversed(xs, out):
  match xs:
    case Nil{}:
      {==}
    case x <> t:
      reversed(t, x <> out)

law summed:
  for sums: U32 & U32
  for +out: +List<U32>
  {run(split(sums), Sum0{out})
    == result(finish(List.reverse(&2, U32, out), split(sums))) : Maybe<&2, +List<U32>>}

def summed(sums, out):
  match sums:
    case (a, b):
      {==}

law closed:
  for +xs: +List<U32>
  {run(trailer(xs), Sum0{List.reverse.go(&2, U32, xs, Nil{})}) == Some{xs}
    : Maybe<&2, +List<U32>>}

def closed(xs):
  %Equal.sym(Maybe<&2, +List<U32>>, run(trailer(xs), Sum0{List.reverse.go(&2, U32, xs, Nil{})}),
    result(finish(List.reverse(&2, U32, List.reverse.go(&2, U32, xs, Nil{})), trailer(xs))),
    summed(adler(xs, 1, 0), List.reverse.go(&2, U32, xs, Nil{}))) :
      {_ == Some{xs} : Maybe<&2, +List<U32>>}
  %Equal.sym(+List<U32>, List.reverse(&2, U32, List.reverse.go(&2, U32, xs, Nil{})), xs,
    reversed(xs, Nil{})) :
      {result(finish(_, trailer(xs))) == Some{xs} : Maybe<&2, +List<U32>>}
  %same_refl(trailer(xs)) : {result(verified(_, xs)) == Some{xs} : Maybe<&2, +List<U32>>}
  {==}

# Every byte written is a byte

law bytes_append:
  for xs: +List<U32>
  for ys: +List<U32>
  for ok: Bool
  for h: {bytes(xs, ok) == True{} : Bool}
  for g: {bytes(ys, True{}) == True{} : Bool}
  {bytes(List.append(&2, U32, xs, ys), ok) == True{} : Bool}

def bytes_append(xs, ys, ok, h, g):
  match xs:
    case Nil{}:
      %Equal.sym(Bool, ok, True{}, h) : {bytes(ys, _) == True{} : Bool}
      g
    case x <> t:
      bytes_append(t, ys, Bool.and(ok, U32.is_lt(x, 256)), h, g)

law bytes_split:
  for sums: U32 & U32
  {bytes(split(sums), True{}) == True{} : Bool}

def bytes_split(sums):
  match sums:
    case (U32{WCon{a, WCon{b, WCon{c, WCon{d, WCon{e, WCon{f, WCon{g, WCon{h,
        WCon{i, WCon{j, WCon{k, WCon{l, WCon{m, WCon{n, WCon{o, WCon{p, _}}}}}}}}}}}}}}}}},
      U32{WCon{a2, WCon{b2, WCon{c2, WCon{d2, WCon{e2, WCon{f2, WCon{g2, WCon{h2,
        WCon{i2, WCon{j2, WCon{k2, WCon{l2, WCon{m2, WCon{n2, WCon{o2, WCon{p2, _}}}}}}}}}}}}}}}}}):
      {==}

law bytes_false:
  for xs: +List<U32>
  {bytes(xs, False{}) == False{} : Bool}

def bytes_false(xs):
  match xs:
    case Nil{}:
      {==}
    case x <> t:
      bytes_false(t)

def unsound(+xs: +List<U32>, h: {bytes(xs, False{}) == True{} : Bool}) -> Empty:
  absurd(Equal.trans(Bool, False{}, bytes(xs, False{}), True{},
    Equal.sym(Bool, bytes(xs, False{}), False{}, bytes_false(xs)), h))

# The flag and the list are both sound.
law bytes_ok:
  for +xs: +List<U32>
  for ok: Bool
  for h: {bytes(xs, ok) == True{} : Bool}
  {ok == True{} : Bool}

def bytes_ok(xs, ok, h):
  match ok:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, unsound(xs, h))

law bytes_rest:
  for +xs: +List<U32>
  for ok: Bool
  for h: {bytes(xs, ok) == True{} : Bool}
  {bytes(xs, True{}) == True{} : Bool}

def bytes_rest(xs, ok, h):
  match ok:
    case True{}:
      h
    case False{}:
      Empty.absurd({bytes(xs, True{}) == True{} : Bool}, unsound(xs, h))

# Move a sound head x from one list to another.
def bytes_cons(-x: U32, -ys: +List<U32>, ok: {U32.is_lt(x, 256) == True{} : Bool},
  g: {bytes(ys, True{}) == True{} : Bool}) -> {bytes(x <> ys, True{}) == True{} : Bool}:
  %Equal.sym(Bool, U32.is_lt(x, 256), True{}, ok) : {bytes(ys, _) == True{} : Bool}
  g

law bytes_reverse:
  for +xs: +List<U32>
  for +ys: +List<U32>
  for +h: {bytes(xs, True{}) == True{} : Bool}
  for g: {bytes(ys, True{}) == True{} : Bool}
  {bytes(List.reverse.go(&2, U32, xs, ys), True{}) == True{} : Bool}

def bytes_reverse(xs, ys, h, g):
  match xs:
    case Nil{}:
      g
    case +x <> +t:
      bytes_reverse(t, x <> ys, bytes_rest(t, U32.is_lt(x, 256), h),
        bytes_cons(x, ys, bytes_ok(t, U32.is_lt(x, 256), h), g))

law bytes_frame:
  for last: Bool
  for w: Word(16n)
  for rest: +List<U32>
  for ok: {bytes(rest, True{}) == True{} : Bool}
  {bytes(frame(last, w, rest), True{}) == True{} : Bool}

def bytes_frame(last, w, rest, ok):
  match w:
    case WCon{a, WCon{b, WCon{c, WCon{d, WCon{e, WCon{f, WCon{g, WCon{h,
        WCon{i, WCon{j, WCon{k, WCon{l, WCon{m, WCon{n, WCon{o, WCon{p, WNil{}}}}}}}}}}}}}}}}}:
      ok

law bytes_blocks:
  for +xs: +List<U32>
  for +w: Word(16n)
  for full: Bool
  for +block: +List<U32>
  for +end: +List<U32>
  for +h: {bytes(xs, True{}) == True{} : Bool}
  for +b: {bytes(block, True{}) == True{} : Bool}
  for +e: {bytes(end, True{}) == True{} : Bool}
  {bytes(blocks(xs, w, full, block, end), True{}) == True{} : Bool}

def bytes_blocks(xs, w, full, block, end, h, b, e):
  match xs:
    case Nil{}:
      bytes_frame(True{}, w, List.reverse.go(&2, U32, block, end), bytes_reverse(block, end, b, e))
    case +x <> +t:
      match full:
        case False{}:
          +v = Word.inc(16n, w)
          bytes_blocks(t, v, maxed(16n, v), x <> block, end,
            bytes_rest(t, U32.is_lt(x, 256), h), bytes_cons(x, block, bytes_ok(t, U32.is_lt(x, 256), h), b), e)
        case True{}:
          +one = {Word.inc(16n, Word.zero(16n)) : Word(16n)}
          +more = blocks(t, one, False{}, [x], end)
          bytes_frame(False{}, w, List.reverse.go(&2, U32, block, more),
            bytes_reverse(block, more, b,
              bytes_blocks(t, one, False{}, [x], end, bytes_rest(t, U32.is_lt(x, 256), h),
                bytes_cons(x, Nil{}, bytes_ok(t, U32.is_lt(x, 256), h), {==}), e)))

# Laws
# ----

# The encoder writes bytes only.
law stored_bytes:
  for +xs: +List<U32>
  for +legal: {bytes(xs, True{}) == True{} : Bool}
  {bytes(stored(xs), True{}) == True{} : Bool}

def stored_bytes(xs, legal):
  bytes_blocks(xs, Word.zero(16n), False{}, Nil{}, trailer(xs), legal, {==},
    bytes_split(adler(xs, 1, 0)))

# Decoding inverts encoding.
law round_trip:
  for +xs: +List<U32>
  for +legal: {bytes(xs, True{}) == True{} : Bool}
  {inflate(stored(xs)) == Some{xs} : Maybe<&2, +List<U32>>}

def round_trip(xs, legal):
  %Equal.sym(Bool, bytes(stored(xs), True{}), True{}, stored_bytes(xs, legal)) :
    {inflate.if(_, stored(xs)) == Some{xs} : Maybe<&2, +List<U32>>}
  Equal.trans(Maybe<&2, +List<U32>>, run(stored(xs), Cmf{}),
    run(trailer(xs), Sum0{List.reverse.go(&2, U32, xs, Nil{})}), Some{xs},
    walked(xs, Word.zero(16n), False{}, Nil{}, trailer(xs), Nil{}, {==}, {==}), closed(xs))

# A value of 256 or more is never masked.
law not_bytes:
  for +xs: +List<U32>
  for bad: {bytes(xs, True{}) == False{} : Bool}
  {inflate(xs) == None{} : Maybe<&2, +List<U32>>}

def not_bytes(xs, bad):
  %Equal.sym(Bool, bytes(xs, True{}), False{}, bad) :
    {inflate.if(_, xs) == None{} : Maybe<&2, +List<U32>>}
  {==}

law ended_run:
  for ys: +List<U32>
  for +r: +List<U32>
  {run(ys, End{r}) == Some{r} : Maybe<&2, +List<U32>>}

def ended_run(ys, r):
  match ys:
    case Nil{}:
      {==}
    case y <> t:
      ended_run(t, r)

def some(m: Maybe<&2, +List<U32>>) -> Type:
  match m:
    case None{}:
      Empty
    case Some{x}:
      Unit

def none(-A: Type, -r: +List<U32>, e: {None{} == Some{r} : Maybe<&2, +List<U32>>}) -> A:
  Empty.absurd(A, (%Equal.sym(Maybe<&2, +List<U32>>, None{}, Some{r}, e) : some(_)
    Unit{}))

law run_append:
  for xs: +List<U32>
  for ys: +List<U32>
  for s: State
  for +r: +List<U32>
  for e: {run(xs, s) == Some{r} : Maybe<&2, +List<U32>>}
  {run(List.append(&2, U32, xs, ys), s) == Some{r} : Maybe<&2, +List<U32>>}

def run_append(xs, ys, s, r, e):
  match xs:
    case x <> t:
      run_append(t, ys, step(s, x), r, e)
    case Nil{}:
      match s:
        case End{+b}:
          %e : {run(ys, End{b}) == _ : Maybe<&2, +List<U32>>}
          ended_run(ys, b)
        case Cmf{}:
          none({run(ys, Cmf{}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Flg{a}:
          none({run(ys, Flg{a}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Bits{a}:
          none({run(ys, Bits{a}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Len0{a, b}:
          none({run(ys, Len0{a, b}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Len1{a, b, c}:
          none({run(ys, Len1{a, b, c}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Len2{a, b, c, d}:
          none({run(ys, Len2{a, b, c, d}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Len3{a, b, c, d, f}:
          none({run(ys, Len3{a, b, c, d, f}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Copy{a, b, c}:
          none({run(ys, Copy{a, b, c}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Sum0{a}:
          none({run(ys, Sum0{a}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Sum1{a, b}:
          none({run(ys, Sum1{a, b}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Sum2{a, b, c}:
          none({run(ys, Sum2{a, b, c}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Sum3{a, b, c, d}:
          none({run(ys, Sum3{a, b, c, d}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
        case Bad{}:
          none({run(ys, Bad{}) == Some{r} : Maybe<&2, +List<U32>>}, r, e)

# Bytes after a whole stream change nothing.
law trailing:
  for +xs: +List<U32>
  for +ys: +List<U32>
  for +r: +List<U32>
  for legal: {bytes(ys, True{}) == True{} : Bool}
  for e: {inflate(xs) == Some{r} : Maybe<&2, +List<U32>>}
  {inflate(List.append(&2, U32, xs, ys)) == Some{r} : Maybe<&2, +List<U32>>}

def trailing.if(+ok: Bool, +xs: +List<U32>, +ys: +List<U32>, +r: +List<U32>,
  h: {bytes(xs, True{}) == ok : Bool}, legal: {bytes(ys, True{}) == True{} : Bool},
  e: {inflate.if(ok, xs) == Some{r} : Maybe<&2, +List<U32>>}) ->
    {inflate(List.append(&2, U32, xs, ys)) == Some{r} : Maybe<&2, +List<U32>>}:
  match ok:
    case False{}:
      none({inflate(List.append(&2, U32, xs, ys)) == Some{r} : Maybe<&2, +List<U32>>}, r, e)
    case True{}:
      %Equal.sym(Bool, bytes(List.append(&2, U32, xs, ys), True{}), True{},
        bytes_append(xs, ys, True{}, h, legal)) :
          {inflate.if(_, List.append(&2, U32, xs, ys)) == Some{r} : Maybe<&2, +List<U32>>}
      run_append(xs, ys, Cmf{}, r, e)

def trailing(xs, ys, r, legal, e):
  trailing.if(bytes(xs, True{}), xs, ys, r, {==}, legal, e)
