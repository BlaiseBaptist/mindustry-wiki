import Base
import ./Game.bend as Game
import ./Arith.bend as A

# Placement of a Game.Layout: footprints, the tight box around them, the
# packing bound and the move of the box to the origin.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# Both directions obey the same lemmas, so each is proved once per axis.
type Axis is Data:
  X{}
  Y{}

def pick(a: Axis, x: Nat, y: Nat) -> Nat:
  match a:
    case X{}:
      x
    case Y{}:
      y

def pos(a: Axis, t: Game.Tile) -> Nat:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      pick(a, x, y)

def extent(t: Game.Tile) -> Nat:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      Game.size(b)

def price(t: Game.Tile) -> Nat:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      Game.cost(b)

# One past the last covered coordinate.
def edge(a: Axis, +t: Game.Tile) -> Nat:
  Nat.add(pos(a, t), extent(t))

def header(a: Axis, l: Game.Layout) -> Nat:
  match l:
    case Game.Layout{w, h, ts}:
      pick(a, w, h)

def tiles(l: Game.Layout) -> +List<Game.Tile>:
  match l:
    case Game.Layout{w, h, ts}:
      ts

# x <= i < x + s
def within(x: Nat, i: Nat, s: Nat) -> Bool:
  match x i:
    case 0n _:
      Nat.is_lt(i, s)
    case 1n+p 0n:
      False{}
    case 1n+p 1n+q:
      within(p, q, s)

# Whether the footprint of t contains the cell (i, j).
def cell(+t: Game.Tile, i: Nat, j: Nat) -> Bool:
  Bool.and(within(pos(X{}, t), i, extent(t)), within(pos(Y{}, t), j, extent(t)))

# Whether [p, p + s) and [q, q + r) share a coordinate, for positive s and r.
def crosses(+p: Nat, s: Nat, +q: Nat, r: Nat) -> Bool:
  Bool.and(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)))

def cross(+a: Axis, +t: Game.Tile, +u: Game.Tile) -> Bool:
  crosses(pos(a, t), extent(t), pos(a, u), extent(u))

def overlap(+t: Game.Tile, +u: Game.Tile) -> Bool:
  Bool.and(cross(X{}, t, u), cross(Y{}, t, u))

def apart(us: +List<Game.Tile>, +t: Game.Tile) -> Bool:
  match us:
    case Nil{}:
      True{}
    case +u <> r:
      Bool.and(Bool.not(overlap(t, u)), apart(r, t))

def separate(ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> +us:
      Bool.and(apart(us, t), separate(us))

def filled(ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case t <> us:
      True{}

# Every tile starts at d or later.
def floor(ts: +List<Game.Tile>, +a: Axis, +d: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case t <> us:
      Bool.and(Nat.is_le(d, pos(a, t)), floor(us, a, d))

# Every tile ends at r or earlier.
def roof(ts: +List<Game.Tile>, +a: Axis, +r: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> us:
      Bool.and(Nat.is_le(edge(a, t), r), roof(us, a, r))

# The game itself checks only the 128 limits on the header. It places tiles
# outside the header too, and skips a tile that overlaps an earlier one.
def valid(+l: Game.Layout) -> Bool:
  Bool.and(Nat.is_le(1n, header(X{}, l)),
    Bool.and(Nat.is_le(header(X{}, l), Game.max_side()),
    Bool.and(Nat.is_le(1n, header(Y{}, l)),
    Bool.and(Nat.is_le(header(Y{}, l), Game.max_side()),
    Bool.and(filled(tiles(l)),
    Bool.and(roof(tiles(l), X{}, header(X{}, l)),
    Bool.and(roof(tiles(l), Y{}, header(Y{}, l)),
      separate(tiles(l)))))))))

# The tight box

def lowest(us: +List<Game.Tile>, +a: Axis, b: Nat) -> Nat:
  match us:
    case Nil{}:
      b
    case u <> r:
      Nat.min(pos(a, u), lowest(r, a, b))

def low(ts: +List<Game.Tile>, +a: Axis) -> Nat:
  match ts:
    case Nil{}:
      0n
    case t <> us:
      lowest(us, a, pos(a, t))

def high(ts: +List<Game.Tile>, +a: Axis) -> Nat:
  match ts:
    case Nil{}:
      0n
    case +t <> us:
      Nat.max(edge(a, t), high(us, a))

def span(+ts: +List<Game.Tile>, +a: Axis) -> Nat:
  Nat.sub(high(ts, a), low(ts, a))

def w(l: Game.Layout) -> Nat:
  span(tiles(l), X{})

def h(l: Game.Layout) -> Nat:
  span(tiles(l), Y{})

def cost_sum(ts: +List<Game.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case t <> us:
      Nat.add(price(t), cost_sum(us))

def items(l: Game.Layout) -> Nat:
  cost_sum(tiles(l))

def area_sum(ts: +List<Game.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case +t <> us:
      Nat.add(Nat.mul(extent(t), extent(t)), area_sum(us))

def footprint(l: Game.Layout) -> Nat:
  area_sum(tiles(l))

# Like valid, but blind to the header: only the tight box is limited.
def placeable(+l: Game.Layout) -> Bool:
  Bool.and(filled(tiles(l)),
    Bool.and(Nat.is_le(w(l), Game.max_side()),
    Bool.and(Nat.is_le(h(l), Game.max_side()),
      separate(tiles(l)))))

# Normalization

def link_kept(dx: Nat, dy: Nat, k: Game.Link) -> Bool:
  match k:
    case Game.Link{x, y}:
      Bool.and(Nat.is_le(dx, x), Nat.is_le(dy, y))

def shift_link(k: Game.Link, dx: Nat, dy: Nat) -> Game.Link:
  match k:
    case Game.Link{x, y}:
      Game.Link{Nat.sub(x, dx), Nat.sub(y, dy)}

def keep_link(keep: Bool, k: Game.Link, rest: +List<Game.Link>) -> +List<Game.Link>:
  match keep:
    case False{}:
      rest
    case True{}:
      k <> rest

# A link left of or below the box has no position in the moved layout, and
# truncating it could aim it at a real tile. It hits nothing (dropped_link),
# and the game ignores such links, so it is removed.
def shift_links(ks: +List<Game.Link>, +dx: Nat, +dy: Nat) -> +List<Game.Link>:
  match ks:
    case Nil{}:
      Nil{}
    case +k <> r:
      keep_link(link_kept(dx, dy, k), shift_link(k, dx, dy), shift_links(r, dx, dy))

def shift(t: Game.Tile, +dx: Nat, +dy: Nat) -> Game.Tile:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      Game.Tile{b, Nat.sub(x, dx), Nat.sub(y, dy), r, shift_links(ls, dx, dy)}

def shift_all(ts: +List<Game.Tile>, +dx: Nat, +dy: Nat) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case t <> us:
      shift(t, dx, dy) <> shift_all(us, dx, dy)

def normal(+l: Game.Layout) -> Game.Layout:
  Game.Layout{w(l), h(l), shift_all(tiles(l), low(tiles(l), X{}), low(tiles(l), Y{}))}

# Booleans

def and_l(a: Bool, -b: Bool, e: Yes(Bool.and(a, b))) -> Yes(a):
  match a:
    case False{}:
      e
    case True{}:
      {==}

def and_r(a: Bool, -b: Bool, e: Yes(Bool.and(a, b))) -> Yes(b):
  match a:
    case False{}:
      Empty.absurd(Yes(b), A.false_true(e))
    case True{}:
      e

def and_i(a: Bool, -b: Bool, x: Yes(a), y: Yes(b)) -> Yes(Bool.and(a, b)):
  match a:
    case False{}:
      x
    case True{}:
      y

def refute(b: Bool, no: Yes(b) -> Empty) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, no({==}))

def not_yes(b: Bool, n: Yes(Bool.not(b)), y: Yes(b)) -> Empty:
  match b:
    case False{}:
      A.false_true(y)
    case True{}:
      A.false_true(n)

def not_i(b: Bool, no: Yes(b) -> Empty) -> Yes(Bool.not(b)):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(Yes(False{}), no({==}))

def bit(b: Bool) -> Nat:
  match b:
    case False{}:
      0n
    case True{}:
      1n

def bit_and(a: Bool, b: Bool) -> {bit(Bool.and(a, b)) == Nat.mul(bit(b), bit(a)) : Nat}:
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      {==}
    case True{} False{}:
      {==}
    case True{} True{}:
      {==}

# Nat lemmas about min, max and truncated subtraction

def min_le_l(+a: Nat, +b: Nat) -> Yes(Nat.is_le(Nat.min(a, b), a)):
  match a b:
    case 0n _:
      {==}
    case 1n++p 0n:
      {==}
    case 1n++p 1n++q:
      min_le_l(p, q)

def min_le_r(+a: Nat, +b: Nat) -> Yes(Nat.is_le(Nat.min(a, b), b)):
  match a b:
    case 0n _:
      A.zero_le(b)
    case 1n++p 0n:
      {==}
    case 1n++p 1n++q:
      min_le_r(p, q)

def max_ge_l(+a: Nat, +b: Nat) -> Yes(Nat.is_le(a, Nat.max(a, b))):
  match a b:
    case 0n _:
      A.zero_le(b)
    case 1n++p 0n:
      A.le_refl(p)
    case 1n++p 1n++q:
      max_ge_l(p, q)

def max_ge_r(+a: Nat, +b: Nat) -> Yes(Nat.is_le(b, Nat.max(a, b))):
  match a b:
    case 0n _:
      A.le_refl(b)
    case 1n++p 0n:
      {==}
    case 1n++p 1n++q:
      max_ge_r(p, q)

def or_succ(-m: Nat, -a: Nat, -b: Nat, e: {m == a : Nat} | {m == b : Nat}) ->
    {1n+m == 1n+a : Nat} | {1n+m == 1n+b : Nat}:
  match e:
    case Inl{x}:
      Inl{A.succ_cong(m, a, x)}
    case Inr{x}:
      Inr{A.succ_cong(m, b, x)}

def min_is(+a: Nat, +b: Nat) -> {Nat.min(a, b) == a : Nat} | {Nat.min(a, b) == b : Nat}:
  match a b:
    case 0n _:
      Inl{{==}}
    case 1n++p 0n:
      Inr{{==}}
    case 1n++p 1n++q:
      or_succ(Nat.min(p, q), p, q, min_is(p, q))

def max_is(+a: Nat, +b: Nat) -> {Nat.max(a, b) == a : Nat} | {Nat.max(a, b) == b : Nat}:
  match a b:
    case 0n _:
      Inr{{==}}
    case 1n++p 0n:
      Inl{{==}}
    case 1n++p 1n++q:
      or_succ(Nat.max(p, q), p, q, max_is(p, q))

def le_either(-m: Nat, -a: Nat, -b: Nat, -c: Nat, e: {m == a : Nat} | {m == b : Nat},
    x: Yes(Nat.is_le(a, c)), y: Yes(Nat.is_le(b, c))) -> Yes(Nat.is_le(m, c)):
  match e:
    case Inl{i}:
      %Equal.sym(Nat, m, a, i) : {Nat.is_le(_, c) == True{} : Bool}
      x
    case Inr{i}:
      %Equal.sym(Nat, m, b, i) : {Nat.is_le(_, c) == True{} : Bool}
      y

def max_le(+a: Nat, +b: Nat, -c: Nat, x: Yes(Nat.is_le(a, c)), y: Yes(Nat.is_le(b, c))) ->
    Yes(Nat.is_le(Nat.max(a, b), c)):
  le_either(Nat.max(a, b), a, b, c, max_is(a, b), x, y)

def sub_zero(+a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def sub_self(+a: Nat) -> {Nat.sub(a, a) == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      sub_self(p)

def min_zero(+a: Nat) -> {Nat.min(a, 0n) == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def max_zero(+a: Nat) -> {Nat.max(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def sub_le(+a: Nat, +d: Nat) -> Yes(Nat.is_le(Nat.sub(a, d), a)):
  match a d:
    case 0n _:
      {==}
    case 1n++p 0n:
      A.le_refl(p)
    case 1n++p 1n++q:
      A.le_trans(Nat.sub(p, q), p, 1n+p, sub_le(p, q), A.le_succ(p))

def sub_pos(+a: Nat, +d: Nat, e: Yes(Nat.is_lt(d, a))) -> Yes(Nat.is_le(1n, Nat.sub(a, d))):
  match a d:
    case 0n _:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.not_lt_zero(d, e))
    case 1n++p 0n:
      A.zero_le(p)
    case 1n++p 1n++q:
      sub_pos(p, q, e)

def min_sub(+a: Nat, +b: Nat, +d: Nat) ->
    {Nat.min(Nat.sub(a, d), Nat.sub(b, d)) == Nat.sub(Nat.min(a, b), d) : Nat}:
  match a b d:
    case 0n _ _:
      {==}
    case 1n++p 0n _:
      min_zero(Nat.sub(1n+p, d))
    case 1n++p 1n++q 0n:
      {==}
    case 1n++p 1n++q 1n++e:
      min_sub(p, q, e)

def max_sub(+a: Nat, +b: Nat, +d: Nat) ->
    {Nat.max(Nat.sub(a, d), Nat.sub(b, d)) == Nat.sub(Nat.max(a, b), d) : Nat}:
  match a b d:
    case 0n _ _:
      {==}
    case 1n++p 0n _:
      max_zero(Nat.sub(1n+p, d))
    case 1n++p 1n++q 0n:
      {==}
    case 1n++p 1n++q 1n++e:
      max_sub(p, q, e)

def sub_add(+d: Nat, +p: Nat, +s: Nat, e: Yes(Nat.is_le(d, p))) ->
    {Nat.add(Nat.sub(p, d), s) == Nat.sub(Nat.add(p, s), d) : Nat}:
  match d p:
    case 0n 0n:
      Equal.sym(Nat, Nat.sub(s, 0n), s, sub_zero(s))
    case 0n 1n++q:
      {==}
    case 1n++c 0n:
      Empty.absurd({s == Nat.sub(s, 1n+c) : Nat}, A.false_true(e))
    case 1n++c 1n++q:
      sub_add(c, q, s, e)

def swap4(+a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {Nat.add(Nat.add(a, b), Nat.add(c, d)) == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}:
  Equal.trans(Nat, Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(a, Nat.add(b, Nat.add(c, d))),
    Nat.add(Nat.add(a, c), Nat.add(b, d)),
    A.add_assoc(a, b, Nat.add(c, d)),
    Equal.trans(Nat, Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.add(a, Nat.add(c, Nat.add(b, d))),
      Nat.add(Nat.add(a, c), Nat.add(b, d)),
      Equal.cong(Nat, Nat, n => Nat.add(a, n), Nat.add(b, Nat.add(c, d)),
        Nat.add(c, Nat.add(b, d)), A.add_left_comm(b, c, d)),
      Equal.sym(Nat, Nat.add(Nat.add(a, c), Nat.add(b, d)), Nat.add(a, Nat.add(c, Nat.add(b, d))),
        A.add_assoc(a, c, Nat.add(b, d)))))

# Tiles

def size_pos(b: Game.Block) -> Yes(Nat.is_lt(0n, Game.size(b))):
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      {==}

def extent_pos(t: Game.Tile) -> Yes(Nat.is_lt(0n, extent(t))):
  match t:
    case Game.Tile{b, x, y, r, ls}:
      size_pos(b)

def Has(-t: Game.Tile, ts: +List<Game.Tile>) -> Type:
  match ts:
    case Nil{}:
      Empty
    case u <> us:
      {t == u : Game.Tile} | Has(t, us)

# From the Bool checks to facts about each tile, and back.

def floor_at(ts: +List<Game.Tile>, +a: Axis, +d: Nat, -t: Game.Tile, e: Yes(floor(ts, a, d)),
    m: Has(t, ts)) -> Yes(Nat.is_le(d, pos(a, t))):
  match ts:
    case Nil{}:
      match m:
    case +u <> +us:
      match m:
        case Inl{i}:
          %Equal.sym(Game.Tile, t, u, i) : {Nat.is_le(d, pos(a, _)) == True{} : Bool}
          and_l(Nat.is_le(d, pos(a, u)), floor(us, a, d), e)
        case Inr{n}:
          floor_at(us, a, d, t, and_r(Nat.is_le(d, pos(a, u)), floor(us, a, d), e), n)

def roof_at(ts: +List<Game.Tile>, +a: Axis, +r: Nat, -t: Game.Tile, e: Yes(roof(ts, a, r)),
    m: Has(t, ts)) -> Yes(Nat.is_le(edge(a, t), r)):
  match ts:
    case Nil{}:
      match m:
    case +u <> +us:
      match m:
        case Inl{i}:
          %Equal.sym(Game.Tile, t, u, i) : {Nat.is_le(edge(a, _), r) == True{} : Bool}
          and_l(Nat.is_le(edge(a, u), r), roof(us, a, r), e)
        case Inr{n}:
          roof_at(us, a, r, t, and_r(Nat.is_le(edge(a, u), r), roof(us, a, r), e), n)

def apart_at(us: +List<Game.Tile>, +t: Game.Tile, -u: Game.Tile, e: Yes(apart(us, t)),
    m: Has(u, us)) -> Yes(Bool.not(overlap(t, u))):
  match us:
    case Nil{}:
      match m:
    case +v <> +r:
      match m:
        case Inl{i}:
          %Equal.sym(Game.Tile, u, v, i) : {Bool.not(overlap(t, _)) == True{} : Bool}
          and_l(Bool.not(overlap(t, v)), apart(r, t), e)
        case Inr{n}:
          apart_at(r, t, u, and_r(Bool.not(overlap(t, v)), apart(r, t), e), n)

# t comes before u in the list, so a tile listed twice is a pair with itself.
def Before(-t: Game.Tile, -u: Game.Tile, ts: +List<Game.Tile>) -> Type:
  match ts:
    case Nil{}:
      Empty
    case v <> +us:
      ({t == v : Game.Tile} & Has(u, us)) | Before(t, u, us)

def separate_at(ts: +List<Game.Tile>, -t: Game.Tile, -u: Game.Tile, e: Yes(separate(ts)),
    m: Before(t, u, ts)) -> Yes(Bool.not(overlap(t, u))):
  match ts:
    case Nil{}:
      match m:
    case +v <> +us:
      match m:
        case Inl{i}:
          (same, n) = i
          %Equal.sym(Game.Tile, t, v, same) : {Bool.not(overlap(_, u)) == True{} : Bool}
          apart_at(us, v, u, and_l(apart(us, v), separate(us), e), n)
        case Inr{n}:
          separate_at(us, t, u, and_r(apart(us, v), separate(us), e), n)

# A failed check names its culprit.

def clash(b: Bool, y: Yes(b), n: Yes(Bool.not(b))) -> Empty:
  not_yes(b, n, y)

def decide(b: Bool) -> Yes(b) | Yes(Bool.not(b)):
  match b:
    case False{}:
      Inr{{==}}
    case True{}:
      Inl{{==}}

def Sticks(-ts: +List<Game.Tile>, -a: Axis, -r: Nat) -> Type:
  &t: Game.Tile -> (Has(t, ts) & Yes(Bool.not(Nat.is_le(edge(a, t), r))))

def roof_step(+u: Game.Tile, +us: +List<Game.Tile>, +a: Axis, +r: Nat,
    here: Yes(Nat.is_le(edge(a, u), r)) | Yes(Bool.not(Nat.is_le(edge(a, u), r))),
    rest: Yes(roof(us, a, r)) | Sticks(us, a, r)) ->
    Yes(roof(u <> us, a, r)) | Sticks(u <> us, a, r):
  match here:
    case Inr{no}:
      Inr{(u, (Inl{{==}}, no))}
    case Inl{x}:
      match rest:
        case Inl{y}:
          Inl{and_i(Nat.is_le(edge(a, u), r), roof(us, a, r), x, y)}
        case Inr{s}:
          (t, p) = s
          (m, no) = p
          Inr{(t, (Inr{m}, no))}

def roof_scan(ts: +List<Game.Tile>, +a: Axis, +r: Nat) -> Yes(roof(ts, a, r)) | Sticks(ts, a, r):
  match ts:
    case Nil{}:
      Inl{{==}}
    case +u <> +us:
      roof_step(u, us, a, r, decide(Nat.is_le(edge(a, u), r)), roof_scan(us, a, r))

def roof_done(-ts: +List<Game.Tile>, +a: Axis, +r: Nat,
    all: @t:Game.Tile -> Has(t, ts) -> Yes(Nat.is_le(edge(a, t), r)),
    s: Yes(roof(ts, a, r)) | Sticks(ts, a, r)) -> Yes(roof(ts, a, r)):
  match s:
    case Inl{y}:
      y
    case Inr{x}:
      (+t, p) = x
      (m, no) = p
      Empty.absurd(Yes(roof(ts, a, r)), clash(Nat.is_le(edge(a, t), r), all(t, m), no))

def roof_all(+ts: +List<Game.Tile>, +a: Axis, +r: Nat,
    all: @t:Game.Tile -> Has(t, ts) -> Yes(Nat.is_le(edge(a, t), r))) -> Yes(roof(ts, a, r)):
  roof_done(ts, a, r, all, roof_scan(ts, a, r))

def Hits(-us: +List<Game.Tile>, -t: Game.Tile) -> Type:
  &u: Game.Tile -> (Has(u, us) & Yes(overlap(t, u)))

def apart_step(+t: Game.Tile, +u: Game.Tile, +us: +List<Game.Tile>,
    here: Yes(overlap(t, u)) | Yes(Bool.not(overlap(t, u))),
    rest: Yes(apart(us, t)) | Hits(us, t)) -> Yes(apart(u <> us, t)) | Hits(u <> us, t):
  match here:
    case Inl{x}:
      Inr{(u, (Inl{{==}}, x))}
    case Inr{no}:
      match rest:
        case Inl{y}:
          Inl{and_i(Bool.not(overlap(t, u)), apart(us, t), no, y)}
        case Inr{s}:
          (v, p) = s
          (m, x) = p
          Inr{(v, (Inr{m}, x))}

def apart_scan(us: +List<Game.Tile>, +t: Game.Tile) -> Yes(apart(us, t)) | Hits(us, t):
  match us:
    case Nil{}:
      Inl{{==}}
    case +u <> +r:
      apart_step(t, u, r, decide(overlap(t, u)), apart_scan(r, t))

def Clash(-ts: +List<Game.Tile>) -> Type:
  &t: Game.Tile -> &u: Game.Tile -> (Before(t, u, ts) & Yes(overlap(t, u)))

def separate_step(+t: Game.Tile, +us: +List<Game.Tile>, here: Yes(apart(us, t)) | Hits(us, t),
    rest: Yes(separate(us)) | Clash(us)) -> Yes(separate(t <> us)) | Clash(t <> us):
  match here:
    case Inr{s}:
      (u, p) = s
      (m, x) = p
      Inr{(t, (u, (Inl{({==}, m)}, x)))}
    case Inl{y}:
      match rest:
        case Inl{z}:
          Inl{and_i(apart(us, t), separate(us), y, z)}
        case Inr{s}:
          (v, q) = s
          (u, p) = q
          (m, x) = p
          Inr{(v, (u, (Inr{m}, x)))}

def separate_scan(ts: +List<Game.Tile>) -> Yes(separate(ts)) | Clash(ts):
  match ts:
    case Nil{}:
      Inl{{==}}
    case +t <> +us:
      separate_step(t, us, apart_scan(us, t), separate_scan(us))

def separate_done(-ts: +List<Game.Tile>,
    all: @t:Game.Tile -> @u:Game.Tile -> Before(t, u, ts) -> Yes(Bool.not(overlap(t, u))),
    s: Yes(separate(ts)) | Clash(ts)) -> Yes(separate(ts)):
  match s:
    case Inl{y}:
      y
    case Inr{x}:
      (+t, q) = x
      (+u, p) = q
      (m, y) = p
      Empty.absurd(Yes(separate(ts)), clash(overlap(t, u), y, all(t, u, m)))

def separate_all(+ts: +List<Game.Tile>,
    all: @t:Game.Tile -> @u:Game.Tile -> Before(t, u, ts) -> Yes(Bool.not(overlap(t, u)))) ->
    Yes(separate(ts)):
  separate_done(ts, all, separate_scan(ts))

# Overlap means a shared cell.

# Offsets into an interval: i = x + d with d < s.
def within_lo(+x: Nat, +i: Nat, +s: Nat, e: Yes(within(x, i, s))) -> Yes(Nat.is_le(x, i)):
  match x i:
    case 0n _:
      A.zero_le(i)
    case 1n++p 0n:
      e
    case 1n++p 1n++q:
      within_lo(p, q, s, e)

def within_hi(+x: Nat, +i: Nat, +s: Nat, e: Yes(within(x, i, s))) ->
    Yes(Nat.is_lt(i, Nat.add(x, s))):
  match x i:
    case 0n _:
      e
    case 1n++p 0n:
      {==}
    case 1n++p 1n++q:
      within_hi(p, q, s, e)

def within_i(+x: Nat, +i: Nat, +s: Nat, lo: Yes(Nat.is_le(x, i)),
    hi: Yes(Nat.is_lt(i, Nat.add(x, s)))) -> Yes(within(x, i, s)):
  match x i:
    case 0n _:
      hi
    case 1n++p 0n:
      lo
    case 1n++p 1n++q:
      within_i(p, q, s, lo, hi)

def crosses_shared(+p: Nat, +s: Nat, +q: Nat, +r: Nat, +i: Nat, +x: Yes(within(p, i, s)),
    +y: Yes(within(q, i, r))) -> Yes(crosses(p, s, q, r)):
  and_i(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)),
    A.le_lt_trans(p, i, Nat.add(q, r), within_lo(p, i, s, x), within_hi(q, i, r, y)),
    A.le_lt_trans(q, i, Nat.add(p, s), within_lo(q, i, r, y), within_hi(p, i, s, x)))

law shared_overlap:
  for +t: Game.Tile
  for +u: Game.Tile
  for +i: Nat
  for +j: Nat
  for +x: Yes(cell(t, i, j))
  for +y: Yes(cell(u, i, j))
  Yes(overlap(t, u))

def shared_overlap(t, u, i, j, x, y):
  and_i(cross(X{}, t, u), cross(Y{}, t, u),
    crosses_shared(pos(X{}, t), extent(t), pos(X{}, u), extent(u), i,
      and_l(within(pos(X{}, t), i, extent(t)), within(pos(Y{}, t), j, extent(t)), x),
      and_l(within(pos(X{}, u), i, extent(u)), within(pos(Y{}, u), j, extent(u)), y)),
    crosses_shared(pos(Y{}, t), extent(t), pos(Y{}, u), extent(u), j,
      and_r(within(pos(X{}, t), i, extent(t)), within(pos(Y{}, t), j, extent(t)), x),
      and_r(within(pos(X{}, u), i, extent(u)), within(pos(Y{}, u), j, extent(u)), y)))

def Shared(-p: Nat, -s: Nat, -q: Nat, -r: Nat) -> Type:
  &i: Nat -> (Yes(within(p, i, s)) & Yes(within(q, i, r)))

def add_pos(+p: Nat, +s: Nat, e: Yes(Nat.is_lt(0n, s))) -> Yes(Nat.is_lt(p, Nat.add(p, s))):
  match p:
    case 0n:
      e
    case 1n++n:
      add_pos(n, s, e)

# The later start lies in both intervals.
def crosses_at(+p: Nat, +s: Nat, +q: Nat, +r: Nat, ps: Yes(Nat.is_lt(0n, s)),
    pr: Yes(Nat.is_lt(0n, r)), +e: Yes(crosses(p, s, q, r)),
    c: Yes(Nat.is_le(p, q)) | Yes(Nat.is_lt(q, p))) -> Shared(p, s, q, r):
  match c:
    case Inl{x}:
      (q, (within_i(p, q, s, x,
          and_r(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)), e)),
        within_i(q, q, r, A.le_refl(q), add_pos(q, r, pr))))
    case Inr{x}:
      (p, (within_i(p, p, s, A.le_refl(p), add_pos(p, s, ps)),
        within_i(q, p, r, A.lt_le(q, p, x),
          and_l(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)), e))))

def cross_at(+a: Axis, +t: Game.Tile, +u: Game.Tile, +e: Yes(cross(a, t, u))) ->
    Shared(pos(a, t), extent(t), pos(a, u), extent(u)):
  crosses_at(pos(a, t), extent(t), pos(a, u), extent(u), extent_pos(t), extent_pos(u), e,
    A.le_or_gt(pos(a, t), pos(a, u)))

def SharedCell(-t: Game.Tile, -u: Game.Tile) -> Type:
  &i: Nat -> &j: Nat -> (Yes(cell(t, i, j)) & Yes(cell(u, i, j)))

def shared_join(+t: Game.Tile, +u: Game.Tile,
    x: Shared(pos(X{}, t), extent(t), pos(X{}, u), extent(u)),
    y: Shared(pos(Y{}, t), extent(t), pos(Y{}, u), extent(u))) -> SharedCell(t, u):
  (+i, tx, ux) = x
  (+j, ty, uy) = y
  (i, (j, (
    and_i(within(pos(X{}, t), i, extent(t)), within(pos(Y{}, t), j, extent(t)), tx, ty),
    and_i(within(pos(X{}, u), i, extent(u)), within(pos(Y{}, u), j, extent(u)), ux, uy))))

law overlap_shared:
  for +t: Game.Tile
  for +u: Game.Tile
  for +e: Yes(overlap(t, u))
  SharedCell(t, u)

def overlap_shared(t, u, e):
  shared_join(t, u, cross_at(X{}, t, u, and_l(cross(X{}, t, u), cross(Y{}, t, u), e)),
    cross_at(Y{}, t, u, and_r(cross(X{}, t, u), cross(Y{}, t, u), e)))

# Validity as separate facts, both ways.

def Facts(-l: Game.Layout) -> Type:
  Yes(Nat.is_le(1n, header(X{}, l))) &
    (Yes(Nat.is_le(header(X{}, l), 128n)) &
    (Yes(Nat.is_le(1n, header(Y{}, l))) &
    (Yes(Nat.is_le(header(Y{}, l), 128n)) &
    (Yes(filled(tiles(l))) &
    (Yes(roof(tiles(l), X{}, header(X{}, l))) &
    (Yes(roof(tiles(l), Y{}, header(Y{}, l))) &
    Yes(separate(tiles(l)))))))))

def conj(+a: Bool, -b: Bool, -R: Type, +e: Yes(Bool.and(a, b)), rest: Yes(b) -> R) -> Yes(a) & R:
  (and_l(a, b, e), rest(and_r(a, b, e)))

def unpack(+a: Bool, +b: Bool, +c: Bool, +d: Bool, +f: Bool, +x: Bool, +y: Bool, -s: Bool,
    +e: Yes(Bool.and(a, Bool.and(b, Bool.and(c, Bool.and(d, Bool.and(f, Bool.and(x,
      Bool.and(y, s))))))))) ->
    Yes(a) & (Yes(b) & (Yes(c) & (Yes(d) & (Yes(f) & (Yes(x) & (Yes(y) & Yes(s))))))):
  conj(a, Bool.and(b, Bool.and(c, Bool.and(d, Bool.and(f, Bool.and(x, Bool.and(y, s)))))),
    Yes(b) & (Yes(c) & (Yes(d) & (Yes(f) & (Yes(x) & (Yes(y) & Yes(s)))))), e, +e1 =>
  conj(b, Bool.and(c, Bool.and(d, Bool.and(f, Bool.and(x, Bool.and(y, s))))),
    Yes(c) & (Yes(d) & (Yes(f) & (Yes(x) & (Yes(y) & Yes(s))))), e1, +e2 =>
  conj(c, Bool.and(d, Bool.and(f, Bool.and(x, Bool.and(y, s)))),
    Yes(d) & (Yes(f) & (Yes(x) & (Yes(y) & Yes(s)))), e2, +e3 =>
  conj(d, Bool.and(f, Bool.and(x, Bool.and(y, s))),
    Yes(f) & (Yes(x) & (Yes(y) & Yes(s))), e3, +e4 =>
  conj(f, Bool.and(x, Bool.and(y, s)), Yes(x) & (Yes(y) & Yes(s)), e4, +e5 =>
  conj(x, Bool.and(y, s), Yes(y) & Yes(s), e5, +e6 =>
  conj(y, s, Yes(s), e6, e7 => e7)))))))

def pack(a: Bool, b: Bool, c: Bool, d: Bool, f: Bool, x: Bool, y: Bool, -s: Bool,
    e: Yes(a) & (Yes(b) & (Yes(c) & (Yes(d) & (Yes(f) & (Yes(x) & (Yes(y) & Yes(s)))))))) ->
    Yes(Bool.and(a, Bool.and(b, Bool.and(c, Bool.and(d, Bool.and(f, Bool.and(x,
      Bool.and(y, s)))))))):
  (ea, eb, ec, ed, ef, ex, ey, es) = e
  and_i(a, Bool.and(b, Bool.and(c, Bool.and(d, Bool.and(f, Bool.and(x, Bool.and(y, s)))))), ea,
    and_i(b, Bool.and(c, Bool.and(d, Bool.and(f, Bool.and(x, Bool.and(y, s))))), eb,
    and_i(c, Bool.and(d, Bool.and(f, Bool.and(x, Bool.and(y, s)))), ec,
    and_i(d, Bool.and(f, Bool.and(x, Bool.and(y, s))), ed,
    and_i(f, Bool.and(x, Bool.and(y, s)), ef,
    and_i(x, Bool.and(y, s), ex, and_i(y, s, ey, es)))))))

law valid_facts:
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Facts(l)

def valid_facts(l, e):
  unpack(Nat.is_le(1n, header(X{}, l)), Nat.is_le(header(X{}, l), 128n),
    Nat.is_le(1n, header(Y{}, l)), Nat.is_le(header(Y{}, l), 128n), filled(tiles(l)),
    roof(tiles(l), X{}, header(X{}, l)), roof(tiles(l), Y{}, header(Y{}, l)),
    separate(tiles(l)), e)

law facts_valid:
  for +l: Game.Layout
  for f: Facts(l)
  Yes(valid(l))

def facts_valid(l, f):
  pack(Nat.is_le(1n, header(X{}, l)), Nat.is_le(header(X{}, l), 128n),
    Nat.is_le(1n, header(Y{}, l)), Nat.is_le(header(Y{}, l), 128n), filled(tiles(l)),
    roof(tiles(l), X{}, header(X{}, l)), roof(tiles(l), Y{}, header(Y{}, l)),
    separate(tiles(l)), f)

def pick_roof(a: Axis, +l: Game.Layout, f: Facts(l)) -> Yes(roof(tiles(l), a, header(a, l))):
  match a:
    case X{}:
      (p, q, c, d, g, x, y, s) = f
      x
    case Y{}:
      (p, q, c, d, g, x, y, s) = f
      y

def facts_filled(-l: Game.Layout, f: Facts(l)) -> Yes(filled(tiles(l))):
  (p, q, c, d, g, x, y, s) = f
  g

def facts_separate(-l: Game.Layout, f: Facts(l)) -> Yes(separate(tiles(l))):
  (p, q, c, d, g, x, y, s) = f
  s

def valid_filled(+l: Game.Layout, +e: Yes(valid(l))) -> Yes(filled(tiles(l))):
  facts_filled(l, valid_facts(l, e))

def valid_roof(+a: Axis, +l: Game.Layout, +e: Yes(valid(l))) ->
    Yes(roof(tiles(l), a, header(a, l))):
  pick_roof(a, l, valid_facts(l, e))

def valid_separate(+l: Game.Layout, +e: Yes(valid(l))) -> Yes(separate(tiles(l))):
  facts_separate(l, valid_facts(l, e))

# Lower and upper sides of the box

def floor_down(ts: +List<Game.Tile>, +a: Axis, +d: Nat, +e: Nat, +le: Yes(Nat.is_le(d, e)),
    +f: Yes(floor(ts, a, e))) -> Yes(floor(ts, a, d)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      and_i(Nat.is_le(d, pos(a, t)), floor(us, a, d),
        A.le_trans(d, e, pos(a, t), le, and_l(Nat.is_le(e, pos(a, t)), floor(us, a, e), f)),
        floor_down(us, a, d, e, le, and_r(Nat.is_le(e, pos(a, t)), floor(us, a, e), f)))

def roof_up(ts: +List<Game.Tile>, +a: Axis, +r: Nat, +q: Nat, +le: Yes(Nat.is_le(r, q)),
    +f: Yes(roof(ts, a, r))) -> Yes(roof(ts, a, q)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      and_i(Nat.is_le(edge(a, t), q), roof(us, a, q),
        A.le_trans(edge(a, t), r, q, and_l(Nat.is_le(edge(a, t), r), roof(us, a, r), f), le),
        roof_up(us, a, r, q, le, and_r(Nat.is_le(edge(a, t), r), roof(us, a, r), f)))

def lowest_base(us: +List<Game.Tile>, +a: Axis, +b: Nat) -> Yes(Nat.is_le(lowest(us, a, b), b)):
  match us:
    case Nil{}:
      A.le_refl(b)
    case +u <> +r:
      A.le_trans(Nat.min(pos(a, u), lowest(r, a, b)), lowest(r, a, b), b,
        min_le_r(pos(a, u), lowest(r, a, b)), lowest_base(r, a, b))

def lowest_floor(us: +List<Game.Tile>, +a: Axis, +b: Nat) -> Yes(floor(us, a, lowest(us, a, b))):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      and_i(Nat.is_le(Nat.min(pos(a, u), lowest(r, a, b)), pos(a, u)),
        floor(r, a, Nat.min(pos(a, u), lowest(r, a, b))),
        min_le_l(pos(a, u), lowest(r, a, b)),
        floor_down(r, a, Nat.min(pos(a, u), lowest(r, a, b)), lowest(r, a, b),
          min_le_r(pos(a, u), lowest(r, a, b)), lowest_floor(r, a, b)))

def low_floor(ts: +List<Game.Tile>, +a: Axis) -> Yes(floor(ts, a, low(ts, a))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      and_i(Nat.is_le(lowest(us, a, pos(a, t)), pos(a, t)), floor(us, a, lowest(us, a, pos(a, t))),
        lowest_base(us, a, pos(a, t)), lowest_floor(us, a, pos(a, t)))

def high_roof(ts: +List<Game.Tile>, +a: Axis) -> Yes(roof(ts, a, high(ts, a))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      and_i(Nat.is_le(edge(a, t), Nat.max(edge(a, t), high(us, a))),
        roof(us, a, Nat.max(edge(a, t), high(us, a))),
        max_ge_l(edge(a, t), high(us, a)),
        roof_up(us, a, high(us, a), Nat.max(edge(a, t), high(us, a)),
          max_ge_r(edge(a, t), high(us, a)), high_roof(us, a)))

def high_least(ts: +List<Game.Tile>, +a: Axis, +r: Nat, +f: Yes(roof(ts, a, r))) ->
    Yes(Nat.is_le(high(ts, a), r)):
  match ts:
    case Nil{}:
      A.zero_le(r)
    case +t <> +us:
      max_le(edge(a, t), high(us, a), r, and_l(Nat.is_le(edge(a, t), r), roof(us, a, r), f),
        high_least(us, a, r, and_r(Nat.is_le(edge(a, t), r), roof(us, a, r), f)))

def low_lt_high(ts: +List<Game.Tile>, +a: Axis, f: Yes(filled(ts))) ->
    Yes(Nat.is_lt(low(ts, a), high(ts, a))):
  match ts:
    case Nil{}:
      f
    case +t <> +us:
      A.le_lt_trans(lowest(us, a, pos(a, t)), pos(a, t), Nat.max(edge(a, t), high(us, a)),
        lowest_base(us, a, pos(a, t)),
        A.lt_le_trans(pos(a, t), edge(a, t), Nat.max(edge(a, t), high(us, a)),
          add_pos(pos(a, t), extent(t), extent_pos(t)), max_ge_l(edge(a, t), high(us, a))))

def low_le_high(ts: +List<Game.Tile>, +a: Axis) -> Yes(Nat.is_le(low(ts, a), high(ts, a))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      A.lt_le(low(t <> us, a), high(t <> us, a), low_lt_high(t <> us, a, {==}))

# The far side of the box, counted from its near side.
def box_end(+ts: +List<Game.Tile>, +a: Axis) ->
    {Nat.add(low(ts, a), span(ts, a)) == high(ts, a) : Nat}:
  A.add_sub_of_le(low(ts, a), high(ts, a), low_le_high(ts, a))

def box_roof(+ts: +List<Game.Tile>, +a: Axis) ->
    Yes(roof(ts, a, Nat.add(low(ts, a), span(ts, a)))):
  %Equal.sym(Nat, Nat.add(low(ts, a), span(ts, a)), high(ts, a), box_end(ts, a)) :
    {roof(ts, a, _) == True{} : Bool}
  high_roof(ts, a)

law span_positive:
  for +a: Axis
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Yes(Nat.is_le(1n, span(tiles(l), a)))

def span_positive(a, l, e):
  sub_pos(high(tiles(l), a), low(tiles(l), a), low_lt_high(tiles(l), a, valid_filled(l, e)))

law span_le_header:
  for +a: Axis
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Yes(Nat.is_le(span(tiles(l), a), header(a, l)))

def span_le_header(a, l, e):
  A.le_trans(span(tiles(l), a), high(tiles(l), a), header(a, l),
    sub_le(high(tiles(l), a), low(tiles(l), a)),
    high_least(tiles(l), a, header(a, l), valid_roof(a, l, e)))

# Every footprint lies in the box.
law in_box_low:
  for +a: Axis
  for +l: Game.Layout
  for -t: Game.Tile
  for m: Has(t, tiles(l))
  Yes(Nat.is_le(low(tiles(l), a), pos(a, t)))

def in_box_low(a, l, t, m):
  floor_at(tiles(l), a, low(tiles(l), a), t, low_floor(tiles(l), a), m)

law in_box_high:
  for +a: Axis
  for +l: Game.Layout
  for -t: Game.Tile
  for m: Has(t, tiles(l))
  Yes(Nat.is_le(edge(a, t), Nat.add(low(tiles(l), a), span(tiles(l), a))))

def in_box_high(a, l, t, m):
  roof_at(tiles(l), a, Nat.add(low(tiles(l), a), span(tiles(l), a)), t, box_roof(tiles(l), a), m)

# Some tile touches each side of the box.

def LowTouch(-ts: +List<Game.Tile>, -a: Axis, -d: Nat) -> Type:
  &t: Game.Tile -> (Has(t, ts) & {pos(a, t) == d : Nat})

def HighTouch(-ts: +List<Game.Tile>, -a: Axis, -r: Nat) -> Type:
  &t: Game.Tile -> (Has(t, ts) & {edge(a, t) == r : Nat})

def has_skip(-v: Game.Tile, -t: Game.Tile, -u: Game.Tile, -r: +List<Game.Tile>,
    m: Has(v, t <> r)) -> Has(v, t <> (u <> r)):
  match m:
    case Inl{e}:
      Inl{e}
    case Inr{n}:
      Inr{Inr{n}}

def low_choice(-t: Game.Tile, +u: Game.Tile, -r: +List<Game.Tile>, -a: Axis, -d: Nat,
    c: {Nat.min(pos(a, u), d) == pos(a, u) : Nat} | {Nat.min(pos(a, u), d) == d : Nat},
    x: LowTouch(t <> r, a, d)) -> LowTouch(t <> (u <> r), a, Nat.min(pos(a, u), d)):
  match c:
    case Inl{e}:
      (u, (Inr{Inl{{==}}}, Equal.sym(Nat, Nat.min(pos(a, u), d), pos(a, u), e)))
    case Inr{e}:
      (v, m, i) = x
      (v, (has_skip(v, t, u, r, m), Equal.trans(Nat, pos(a, v), d, Nat.min(pos(a, u), d), i,
        Equal.sym(Nat, Nat.min(pos(a, u), d), d, e))))

def lowest_touch(us: +List<Game.Tile>, +a: Axis, +t: Game.Tile) ->
    LowTouch(t <> us, a, lowest(us, a, pos(a, t))):
  match us:
    case Nil{}:
      (t, (Inl{{==}}, {==}))
    case +u <> +r:
      low_choice(t, u, r, a, lowest(r, a, pos(a, t)),
        min_is(pos(a, u), lowest(r, a, pos(a, t))), lowest_touch(r, a, t))

def low_touch(ts: +List<Game.Tile>, +a: Axis, f: Yes(filled(ts))) -> LowTouch(ts, a, low(ts, a)):
  match ts:
    case Nil{}:
      Empty.absurd(LowTouch(Nil{}, a, 0n), A.false_true(f))
    case +t <> +us:
      lowest_touch(us, a, t)

def high_choice(+t: Game.Tile, -us: +List<Game.Tile>, +a: Axis, -r: Nat,
    c: {Nat.max(edge(a, t), r) == edge(a, t) : Nat} | {Nat.max(edge(a, t), r) == r : Nat},
    x: HighTouch(us, a, r)) -> HighTouch(t <> us, a, Nat.max(edge(a, t), r)):
  match c:
    case Inl{e}:
      (t, (Inl{{==}}, Equal.sym(Nat, Nat.max(edge(a, t), r), edge(a, t), e)))
    case Inr{e}:
      (v, m, i) = x
      (v, (Inr{m}, Equal.trans(Nat, edge(a, v), r, Nat.max(edge(a, t), r), i,
        Equal.sym(Nat, Nat.max(edge(a, t), r), r, e))))

def highest_touch(us: +List<Game.Tile>, +a: Axis, +t: Game.Tile) ->
    HighTouch(t <> us, a, high(t <> us, a)):
  match us:
    case Nil{}:
      (t, (Inl{{==}}, Equal.sym(Nat, Nat.max(edge(a, t), 0n), edge(a, t), max_zero(edge(a, t)))))
    case +u <> +r:
      high_choice(t, u <> r, a, high(u <> r, a), max_is(edge(a, t), high(u <> r, a)),
        highest_touch(r, a, u))

def high_touch(ts: +List<Game.Tile>, +a: Axis, f: Yes(filled(ts))) ->
    HighTouch(ts, a, high(ts, a)):
  match ts:
    case Nil{}:
      Empty.absurd(HighTouch(Nil{}, a, 0n), A.false_true(f))
    case +t <> +us:
      highest_touch(us, a, t)

law tight_low:
  for +a: Axis
  for +l: Game.Layout
  for +e: Yes(valid(l))
  LowTouch(tiles(l), a, low(tiles(l), a))

def tight_low(a, l, e):
  low_touch(tiles(l), a, valid_filled(l, e))

law tight_high:
  for +a: Axis
  for +l: Game.Layout
  for +e: Yes(valid(l))
  HighTouch(tiles(l), a, Nat.add(low(tiles(l), a), span(tiles(l), a)))

def tight_high(a, l, e):
  %Equal.sym(Nat, Nat.add(low(tiles(l), a), span(tiles(l), a)), high(tiles(l), a),
    box_end(tiles(l), a)) : HighTouch(tiles(l), a, _)
  high_touch(tiles(l), a, valid_filled(l, e))

# Packing: count the covered cells of the box in two orders.

# How many tiles cover the cell (i, j).
def cover(ts: +List<Game.Tile>, +i: Nat, +j: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case +t <> us:
      Nat.add(bit(cell(t, i, j)), cover(us, i, j))

# n cells rightwards from (i, j).
def row(n: Nat, +ts: +List<Game.Tile>, +i: Nat, +j: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      Nat.add(cover(ts, i, j), row(p, ts, 1n+i, j))

# m rows upwards from (i, j).
def grid(m: Nat, +n: Nat, +ts: +List<Game.Tile>, +i: Nat, +j: Nat) -> Nat:
  match m:
    case 0n:
      0n
    case 1n+p:
      Nat.add(row(n, ts, i, j), grid(p, n, ts, i, 1n+j))

# How many of the n coordinates from i lie in [x, x + s).
def count(n: Nat, +x: Nat, +i: Nat, +s: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      Nat.add(bit(within(x, i, s)), count(p, x, 1n+i, s))

def count_shift(n: Nat, +x: Nat, +i: Nat, +s: Nat) ->
    {count(n, 1n+x, 1n+i, s) == count(n, x, i, s) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, c => Nat.add(bit(within(x, i, s)), c), count(p, 1n+x, 2n+i, s),
        count(p, x, 1n+i, s), count_shift(p, x, 1n+i, s))

def count_none(n: Nat, +i: Nat) -> {count(n, 0n, i, 0n) == 0n : Nat}:
  match n i:
    case 0n _:
      {==}
    case 1n+p 0n:
      count_none(p, 1n)
    case 1n+p 1n++q:
      count_none(p, 2n+q)

def count_less(n: Nat, +i: Nat, +s: Nat) -> {count(n, 0n, 1n+i, 1n+s) == count(n, 0n, i, s) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, c => Nat.add(bit(Nat.is_lt(i, s)), c), count(p, 0n, 2n+i, 1n+s),
        count(p, 0n, 1n+i, s), count_less(p, 1n+i, s))

def count_start(n: Nat, +x: Nat, +s: Nat, e: Yes(Nat.is_le(Nat.add(x, s), n))) ->
    {count(n, x, 0n, s) == s : Nat}:
  match n x s:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n++r:
      Empty.absurd({0n == 1n+r : Nat}, A.false_true(e))
    case 0n 1n++q _:
      Empty.absurd({0n == s : Nat}, A.false_true(e))
    case 1n+p 0n 0n:
      count_none(p, 1n)
    case 1n++p 0n 1n++r:
      A.succ_cong(count(p, 0n, 1n, 1n+r), r,
        Equal.trans(Nat, count(p, 0n, 1n, 1n+r), count(p, 0n, 0n, r), r,
          count_less(p, 0n, r), count_start(p, 0n, r, e)))
    case 1n++p 1n++q _:
      Equal.trans(Nat, count(p, 1n+q, 1n, s), count(p, q, 0n, s), s,
        count_shift(p, q, 0n, s), count_start(p, q, s, e))

def count_full(i: Nat, +x: Nat, +n: Nat, +s: Nat, lo: Yes(Nat.is_le(i, x)),
    hi: Yes(Nat.is_le(Nat.add(x, s), Nat.add(i, n)))) -> {count(n, x, i, s) == s : Nat}:
  match i x:
    case 0n _:
      count_start(n, x, s, hi)
    case 1n+k 0n:
      Empty.absurd({count(n, 0n, 1n+k, s) == s : Nat}, A.false_true(lo))
    case 1n++k 1n++q:
      Equal.trans(Nat, count(n, 1n+q, 1n+k, s), count(n, q, k, s), s,
        count_shift(n, q, k, s), count_full(k, q, n, s, lo, hi))

# One tile's share of a row, and of the grid.
def strip(+n: Nat, +t: Game.Tile, +i: Nat, +j: Nat) -> Nat:
  Nat.mul(bit(within(pos(Y{}, t), j, extent(t))), count(n, pos(X{}, t), i, extent(t)))

def block(+m: Nat, +n: Nat, +t: Game.Tile, +i: Nat, +j: Nat) -> Nat:
  Nat.mul(count(m, pos(Y{}, t), j, extent(t)), count(n, pos(X{}, t), i, extent(t)))

def strip_step(+x: Bool, +y: Bool, +c: Nat) ->
    {Nat.add(bit(Bool.and(x, y)), Nat.mul(bit(y), c)) == Nat.mul(bit(y), Nat.add(bit(x), c)) : Nat}:
  %Equal.sym(Nat, bit(Bool.and(x, y)), Nat.mul(bit(y), bit(x)), bit_and(x, y)) :
    {Nat.add(_, Nat.mul(bit(y), c)) == Nat.mul(bit(y), Nat.add(bit(x), c)) : Nat}
  Equal.sym(Nat, Nat.mul(bit(y), Nat.add(bit(x), c)),
    Nat.add(Nat.mul(bit(y), bit(x)), Nat.mul(bit(y), c)), A.mul_add(bit(y), bit(x), c))

def row_cons(n: Nat, +t: Game.Tile, +us: +List<Game.Tile>, +i: Nat, +j: Nat) ->
    {row(n, t <> us, i, j) == Nat.add(strip(n, t, i, j), row(n, us, i, j)) : Nat}:
  match n:
    case 0n:
      %Equal.sym(Nat, Nat.mul(bit(within(pos(Y{}, t), j, extent(t))), 0n), 0n,
        A.mul_zero(bit(within(pos(Y{}, t), j, extent(t))))) : {0n == Nat.add(_, 0n) : Nat}
      {==}
    case 1n++p:
      %Equal.sym(Nat, row(p, t <> us, 1n+i, j),
        Nat.add(strip(p, t, 1n+i, j), row(p, us, 1n+i, j)), row_cons(p, t, us, 1n+i, j)) :
        {Nat.add(Nat.add(bit(cell(t, i, j)), cover(us, i, j)), _) ==
          Nat.add(strip(1n+p, t, i, j), row(1n+p, us, i, j)) : Nat}
      %strip_step(within(pos(X{}, t), i, extent(t)), within(pos(Y{}, t), j, extent(t)),
        count(p, pos(X{}, t), 1n+i, extent(t))) :
        {Nat.add(Nat.add(bit(cell(t, i, j)), cover(us, i, j)),
          Nat.add(strip(p, t, 1n+i, j), row(p, us, 1n+i, j))) ==
          Nat.add(_, row(1n+p, us, i, j)) : Nat}
      swap4(bit(cell(t, i, j)), cover(us, i, j), strip(p, t, 1n+i, j), row(p, us, 1n+i, j))

def grid_cons(m: Nat, +n: Nat, +t: Game.Tile, +us: +List<Game.Tile>, +i: Nat, +j: Nat) ->
    {grid(m, n, t <> us, i, j) == Nat.add(block(m, n, t, i, j), grid(m, n, us, i, j)) : Nat}:
  match m:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, grid(p, n, t <> us, i, 1n+j),
        Nat.add(block(p, n, t, i, 1n+j), grid(p, n, us, i, 1n+j)),
        grid_cons(p, n, t, us, i, 1n+j)) :
        {Nat.add(row(n, t <> us, i, j), _) ==
          Nat.add(block(1n+p, n, t, i, j), grid(1n+p, n, us, i, j)) : Nat}
      %Equal.sym(Nat, row(n, t <> us, i, j), Nat.add(strip(n, t, i, j), row(n, us, i, j)),
        row_cons(n, t, us, i, j)) :
        {Nat.add(_, Nat.add(block(p, n, t, i, 1n+j), grid(p, n, us, i, 1n+j))) ==
          Nat.add(block(1n+p, n, t, i, j), grid(1n+p, n, us, i, j)) : Nat}
      %Equal.sym(Nat, block(1n+p, n, t, i, j), Nat.add(strip(n, t, i, j), block(p, n, t, i, 1n+j)),
        A.add_mul(bit(within(pos(Y{}, t), j, extent(t))),
          count(p, pos(Y{}, t), 1n+j, extent(t)), count(n, pos(X{}, t), i, extent(t)))) :
        {Nat.add(Nat.add(strip(n, t, i, j), row(n, us, i, j)),
          Nat.add(block(p, n, t, i, 1n+j), grid(p, n, us, i, 1n+j))) ==
          Nat.add(_, grid(1n+p, n, us, i, j)) : Nat}
      swap4(strip(n, t, i, j), row(n, us, i, j), block(p, n, t, i, 1n+j), grid(p, n, us, i, 1n+j))

def row_nil(n: Nat, +i: Nat, +j: Nat) -> {row(n, Nil{}, i, j) == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      row_nil(p, 1n+i, j)

def grid_nil(m: Nat, +n: Nat, +i: Nat, +j: Nat) -> {grid(m, n, Nil{}, i, j) == 0n : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat, row(n, Nil{}, i, j), 0n, row_nil(n, i, j)) :
        {Nat.add(_, grid(p, n, Nil{}, i, 1n+j)) == 0n : Nat}
      grid_nil(p, n, i, 1n+j)

# A grid that contains every footprint counts each one in full.
def grid_area(ts: +List<Game.Tile>, +m: Nat, +n: Nat, +i: Nat, +j: Nat,
    +xl: Yes(floor(ts, X{}, i)), +xh: Yes(roof(ts, X{}, Nat.add(i, n))),
    +yl: Yes(floor(ts, Y{}, j)), +yh: Yes(roof(ts, Y{}, Nat.add(j, m)))) ->
    {grid(m, n, ts, i, j) == area_sum(ts) : Nat}:
  match ts:
    case Nil{}:
      grid_nil(m, n, i, j)
    case +t <> +us:
      %Equal.sym(Nat, grid(m, n, t <> us, i, j),
        Nat.add(block(m, n, t, i, j), grid(m, n, us, i, j)), grid_cons(m, n, t, us, i, j)) :
        {_ == area_sum(t <> us) : Nat}
      %Equal.sym(Nat, grid(m, n, us, i, j), area_sum(us),
        grid_area(us, m, n, i, j,
          and_r(Nat.is_le(i, pos(X{}, t)), floor(us, X{}, i), xl),
          and_r(Nat.is_le(edge(X{}, t), Nat.add(i, n)), roof(us, X{}, Nat.add(i, n)), xh),
          and_r(Nat.is_le(j, pos(Y{}, t)), floor(us, Y{}, j), yl),
          and_r(Nat.is_le(edge(Y{}, t), Nat.add(j, m)), roof(us, Y{}, Nat.add(j, m)), yh))) :
        {Nat.add(block(m, n, t, i, j), _) == area_sum(t <> us) : Nat}
      %Equal.sym(Nat, count(m, pos(Y{}, t), j, extent(t)), extent(t),
        count_full(j, pos(Y{}, t), m, extent(t),
          and_l(Nat.is_le(j, pos(Y{}, t)), floor(us, Y{}, j), yl),
          and_l(Nat.is_le(edge(Y{}, t), Nat.add(j, m)), roof(us, Y{}, Nat.add(j, m)), yh))) :
        {Nat.add(Nat.mul(_, count(n, pos(X{}, t), i, extent(t))), area_sum(us)) ==
          area_sum(t <> us) : Nat}
      %Equal.sym(Nat, count(n, pos(X{}, t), i, extent(t)), extent(t),
        count_full(i, pos(X{}, t), n, extent(t),
          and_l(Nat.is_le(i, pos(X{}, t)), floor(us, X{}, i), xl),
          and_l(Nat.is_le(edge(X{}, t), Nat.add(i, n)), roof(us, X{}, Nat.add(i, n)), xh))) :
        {Nat.add(Nat.mul(extent(t), _), area_sum(us)) == area_sum(t <> us) : Nat}
      {==}

# No cell is covered twice.

def cover_none(us: +List<Game.Tile>, +t: Game.Tile, +i: Nat, +j: Nat, +e: Yes(apart(us, t)),
    +x: Yes(cell(t, i, j))) -> {cover(us, i, j) == 0n : Nat}:
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      %Equal.sym(Bool, cell(u, i, j), False{}, refute(cell(u, i, j), y =>
        not_yes(overlap(t, u), and_l(Bool.not(overlap(t, u)), apart(r, t), e),
          shared_overlap(t, u, i, j, x, y)))) :
        {Nat.add(bit(_), cover(r, i, j)) == 0n : Nat}
      cover_none(r, t, i, j, and_r(Bool.not(overlap(t, u)), apart(r, t), e), x)

def cover_step(b: Bool, -v: Nat, none: Yes(b) -> {v == 0n : Nat}, one: Yes(Nat.is_le(v, 1n))) ->
    Yes(Nat.is_le(Nat.add(bit(b), v), 1n)):
  match b:
    case False{}:
      one
    case True{}:
      %Equal.sym(Nat, v, 0n, none({==})) : {Nat.is_le(1n+_, 1n) == True{} : Bool}
      {==}

law cover_one:
  for ts: +List<Game.Tile>
  for +i: Nat
  for +j: Nat
  for +e: Yes(separate(ts))
  Yes(Nat.is_le(cover(ts, i, j), 1n))

def cover_one(ts, i, j, e):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      cover_step(cell(t, i, j), cover(us, i, j),
        +x => cover_none(us, t, i, j, and_l(apart(us, t), separate(us), e), x),
        cover_one(us, i, j, and_r(apart(us, t), separate(us), e)))

def row_le(n: Nat, +ts: +List<Game.Tile>, +i: Nat, +j: Nat, +e: Yes(separate(ts))) ->
    Yes(Nat.is_le(row(n, ts, i, j), n)):
  match n:
    case 0n:
      {==}
    case 1n++p:
      A.add_le_add(cover(ts, i, j), 1n, row(p, ts, 1n+i, j), p,
        cover_one(ts, i, j, e), row_le(p, ts, 1n+i, j, e))

def grid_le(m: Nat, +n: Nat, +ts: +List<Game.Tile>, +i: Nat, +j: Nat, +e: Yes(separate(ts))) ->
    Yes(Nat.is_le(grid(m, n, ts, i, j), Nat.mul(m, n))):
  match m:
    case 0n:
      {==}
    case 1n++p:
      A.add_le_add(row(n, ts, i, j), n, grid(p, n, ts, i, 1n+j), Nat.mul(p, n),
        row_le(n, ts, i, j, e), grid_le(p, n, ts, i, 1n+j, e))

def packed(+ts: +List<Game.Tile>, +e: Yes(separate(ts))) ->
    Yes(Nat.is_le(area_sum(ts), Nat.mul(span(ts, X{}), span(ts, Y{})))):
  %A.mul_comm(span(ts, Y{}), span(ts, X{})) : {Nat.is_le(area_sum(ts), _) == True{} : Bool}
  %grid_area(ts, span(ts, Y{}), span(ts, X{}), low(ts, X{}), low(ts, Y{}),
    low_floor(ts, X{}), box_roof(ts, X{}), low_floor(ts, Y{}), box_roof(ts, Y{})) :
    {Nat.is_le(_, Nat.mul(span(ts, Y{}), span(ts, X{}))) == True{} : Bool}
  grid_le(span(ts, Y{}), span(ts, X{}), ts, low(ts, X{}), low(ts, Y{}), e)

# Disjoint footprints fit in the area of their tight box.
law packing:
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Yes(Nat.is_le(footprint(l), Nat.mul(w(l), h(l))))

def packing(l, e):
  packed(tiles(l), valid_separate(l, e))

# The moved layout

def pos_shift(a: Axis, t: Game.Tile, -dx: Nat, -dy: Nat) ->
    {pos(a, shift(t, dx, dy)) == Nat.sub(pos(a, t), pick(a, dx, dy)) : Nat}:
  match a t:
    case X{} Game.Tile{b, x, y, r, ls}:
      {==}
    case Y{} Game.Tile{b, x, y, r, ls}:
      {==}

def extent_shift(t: Game.Tile, -dx: Nat, -dy: Nat) ->
    {extent(shift(t, dx, dy)) == extent(t) : Nat}:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      {==}

def edge_shift(+a: Axis, +t: Game.Tile, +dx: Nat, +dy: Nat,
    e: Yes(Nat.is_le(pick(a, dx, dy), pos(a, t)))) ->
    {edge(a, shift(t, dx, dy)) == Nat.sub(edge(a, t), pick(a, dx, dy)) : Nat}:
  %Equal.sym(Nat, pos(a, shift(t, dx, dy)), Nat.sub(pos(a, t), pick(a, dx, dy)),
    pos_shift(a, t, dx, dy)) :
    {Nat.add(_, extent(shift(t, dx, dy))) == Nat.sub(edge(a, t), pick(a, dx, dy)) : Nat}
  %Equal.sym(Nat, extent(shift(t, dx, dy)), extent(t), extent_shift(t, dx, dy)) :
    {Nat.add(Nat.sub(pos(a, t), pick(a, dx, dy)), _) ==
      Nat.sub(edge(a, t), pick(a, dx, dy)) : Nat}
  sub_add(pick(a, dx, dy), pos(a, t), extent(t), e)

def lowest_shift(us: +List<Game.Tile>, +a: Axis, +b: Nat, +dx: Nat, +dy: Nat) ->
    {lowest(shift_all(us, dx, dy), a, Nat.sub(b, pick(a, dx, dy))) ==
      Nat.sub(lowest(us, a, b), pick(a, dx, dy)) : Nat}:
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      %Equal.sym(Nat, pos(a, shift(u, dx, dy)), Nat.sub(pos(a, u), pick(a, dx, dy)),
        pos_shift(a, u, dx, dy)) :
        {Nat.min(_, lowest(shift_all(r, dx, dy), a, Nat.sub(b, pick(a, dx, dy)))) ==
          Nat.sub(Nat.min(pos(a, u), lowest(r, a, b)), pick(a, dx, dy)) : Nat}
      %Equal.sym(Nat, lowest(shift_all(r, dx, dy), a, Nat.sub(b, pick(a, dx, dy))),
        Nat.sub(lowest(r, a, b), pick(a, dx, dy)), lowest_shift(r, a, b, dx, dy)) :
        {Nat.min(Nat.sub(pos(a, u), pick(a, dx, dy)), _) ==
          Nat.sub(Nat.min(pos(a, u), lowest(r, a, b)), pick(a, dx, dy)) : Nat}
      min_sub(pos(a, u), lowest(r, a, b), pick(a, dx, dy))

def low_shift(ts: +List<Game.Tile>, +a: Axis, +dx: Nat, +dy: Nat) ->
    {low(shift_all(ts, dx, dy), a) == Nat.sub(low(ts, a), pick(a, dx, dy)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Nat, pos(a, shift(t, dx, dy)), Nat.sub(pos(a, t), pick(a, dx, dy)),
        pos_shift(a, t, dx, dy)) :
        {lowest(shift_all(us, dx, dy), a, _) ==
          Nat.sub(lowest(us, a, pos(a, t)), pick(a, dx, dy)) : Nat}
      lowest_shift(us, a, pos(a, t), dx, dy)

def high_shift(ts: +List<Game.Tile>, +a: Axis, +dx: Nat, +dy: Nat,
    +e: Yes(floor(ts, a, pick(a, dx, dy)))) ->
    {high(shift_all(ts, dx, dy), a) == Nat.sub(high(ts, a), pick(a, dx, dy)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Nat, edge(a, shift(t, dx, dy)), Nat.sub(edge(a, t), pick(a, dx, dy)),
        edge_shift(a, t, dx, dy,
          and_l(Nat.is_le(pick(a, dx, dy), pos(a, t)), floor(us, a, pick(a, dx, dy)), e))) :
        {Nat.max(_, high(shift_all(us, dx, dy), a)) ==
          Nat.sub(Nat.max(edge(a, t), high(us, a)), pick(a, dx, dy)) : Nat}
      %Equal.sym(Nat, high(shift_all(us, dx, dy), a), Nat.sub(high(us, a), pick(a, dx, dy)),
        high_shift(us, a, dx, dy,
          and_r(Nat.is_le(pick(a, dx, dy), pos(a, t)), floor(us, a, pick(a, dx, dy)), e))) :
        {Nat.max(Nat.sub(edge(a, t), pick(a, dx, dy)), _) ==
          Nat.sub(Nat.max(edge(a, t), high(us, a)), pick(a, dx, dy)) : Nat}
      max_sub(edge(a, t), high(us, a), pick(a, dx, dy))

def crosses_shift(+d: Nat, +p: Nat, +s: Nat, +q: Nat, +r: Nat, x: Yes(Nat.is_le(d, p)),
    y: Yes(Nat.is_le(d, q))) ->
    {crosses(Nat.sub(p, d), s, Nat.sub(q, d), r) == crosses(p, s, q, r) : Bool}:
  match d p q:
    case 0n _ _:
      %Equal.sym(Nat, Nat.sub(p, 0n), p, sub_zero(p)) :
        {crosses(_, s, Nat.sub(q, 0n), r) == crosses(p, s, q, r) : Bool}
      %Equal.sym(Nat, Nat.sub(q, 0n), q, sub_zero(q)) :
        {crosses(p, s, _, r) == crosses(p, s, q, r) : Bool}
      {==}
    case 1n++c 0n _:
      Empty.absurd({crosses(0n, s, Nat.sub(q, 1n+c), r) == crosses(0n, s, q, r) : Bool},
        A.false_true(x))
    case 1n++c 1n++m 0n:
      Empty.absurd({crosses(Nat.sub(m, c), s, 0n, r) == crosses(1n+m, s, 0n, r) : Bool},
        A.false_true(y))
    case 1n++c 1n++m 1n++n:
      crosses_shift(c, m, s, n, r, x, y)

def cross_shift(a: Axis, t: Game.Tile, u: Game.Tile, +dx: Nat, +dy: Nat,
    x: Yes(Nat.is_le(pick(a, dx, dy), pos(a, t))), y: Yes(Nat.is_le(pick(a, dx, dy), pos(a, u)))) ->
    {cross(a, shift(t, dx, dy), shift(u, dx, dy)) == cross(a, t, u) : Bool}:
  match a t u:
    case X{} Game.Tile{+b, +tx, +ty, tr, tl} Game.Tile{+c, +ux, +uy, ur, ul}:
      crosses_shift(dx, tx, Game.size(b), ux, Game.size(c), x, y)
    case Y{} Game.Tile{+b, +tx, +ty, tr, tl} Game.Tile{+c, +ux, +uy, ur, ul}:
      crosses_shift(dy, ty, Game.size(b), uy, Game.size(c), x, y)

def overlap_shift(+t: Game.Tile, +u: Game.Tile, +dx: Nat, +dy: Nat,
    tx: Yes(Nat.is_le(dx, pos(X{}, t))), ty: Yes(Nat.is_le(dy, pos(Y{}, t))),
    ux: Yes(Nat.is_le(dx, pos(X{}, u))), uy: Yes(Nat.is_le(dy, pos(Y{}, u)))) ->
    {overlap(shift(t, dx, dy), shift(u, dx, dy)) == overlap(t, u) : Bool}:
  %Equal.sym(Bool, cross(X{}, shift(t, dx, dy), shift(u, dx, dy)), cross(X{}, t, u),
    cross_shift(X{}, t, u, dx, dy, tx, ux)) :
    {Bool.and(_, cross(Y{}, shift(t, dx, dy), shift(u, dx, dy))) == overlap(t, u) : Bool}
  %Equal.sym(Bool, cross(Y{}, shift(t, dx, dy), shift(u, dx, dy)), cross(Y{}, t, u),
    cross_shift(Y{}, t, u, dx, dy, ty, uy)) :
    {Bool.and(cross(X{}, t, u), _) == overlap(t, u) : Bool}
  {==}

def apart_shift(us: +List<Game.Tile>, +t: Game.Tile, +dx: Nat, +dy: Nat,
    +tx: Yes(Nat.is_le(dx, pos(X{}, t))), +ty: Yes(Nat.is_le(dy, pos(Y{}, t))),
    +fx: Yes(floor(us, X{}, dx)), +fy: Yes(floor(us, Y{}, dy))) ->
    {apart(shift_all(us, dx, dy), shift(t, dx, dy)) == apart(us, t) : Bool}:
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      %Equal.sym(Bool, overlap(shift(t, dx, dy), shift(u, dx, dy)), overlap(t, u),
        overlap_shift(t, u, dx, dy, tx, ty,
          and_l(Nat.is_le(dx, pos(X{}, u)), floor(r, X{}, dx), fx),
          and_l(Nat.is_le(dy, pos(Y{}, u)), floor(r, Y{}, dy), fy))) :
        {Bool.and(Bool.not(_), apart(shift_all(r, dx, dy), shift(t, dx, dy))) ==
          apart(u <> r, t) : Bool}
      %Equal.sym(Bool, apart(shift_all(r, dx, dy), shift(t, dx, dy)), apart(r, t),
        apart_shift(r, t, dx, dy, tx, ty,
          and_r(Nat.is_le(dx, pos(X{}, u)), floor(r, X{}, dx), fx),
          and_r(Nat.is_le(dy, pos(Y{}, u)), floor(r, Y{}, dy), fy))) :
        {Bool.and(Bool.not(overlap(t, u)), _) == apart(u <> r, t) : Bool}
      {==}

def separate_shift(ts: +List<Game.Tile>, +dx: Nat, +dy: Nat, +fx: Yes(floor(ts, X{}, dx)),
    +fy: Yes(floor(ts, Y{}, dy))) ->
    {separate(shift_all(ts, dx, dy)) == separate(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Bool, apart(shift_all(us, dx, dy), shift(t, dx, dy)), apart(us, t),
        apart_shift(us, t, dx, dy,
          and_l(Nat.is_le(dx, pos(X{}, t)), floor(us, X{}, dx), fx),
          and_l(Nat.is_le(dy, pos(Y{}, t)), floor(us, Y{}, dy), fy),
          and_r(Nat.is_le(dx, pos(X{}, t)), floor(us, X{}, dx), fx),
          and_r(Nat.is_le(dy, pos(Y{}, t)), floor(us, Y{}, dy), fy))) :
        {Bool.and(_, separate(shift_all(us, dx, dy))) == separate(t <> us) : Bool}
      %Equal.sym(Bool, separate(shift_all(us, dx, dy)), separate(us),
        separate_shift(us, dx, dy,
          and_r(Nat.is_le(dx, pos(X{}, t)), floor(us, X{}, dx), fx),
          and_r(Nat.is_le(dy, pos(Y{}, t)), floor(us, Y{}, dy), fy))) :
        {Bool.and(apart(us, t), _) == separate(t <> us) : Bool}
      {==}

def filled_shift(ts: +List<Game.Tile>, -dx: Nat, -dy: Nat) ->
    {filled(shift_all(ts, dx, dy)) == filled(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case t <> us:
      {==}

def price_shift(t: Game.Tile, -dx: Nat, -dy: Nat) -> {price(shift(t, dx, dy)) == price(t) : Nat}:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      {==}

def cost_shift(ts: +List<Game.Tile>, +dx: Nat, +dy: Nat) ->
    {cost_sum(shift_all(ts, dx, dy)) == cost_sum(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(Nat, price(shift(t, dx, dy)), price(t), price_shift(t, dx, dy)) :
        {Nat.add(_, cost_sum(shift_all(us, dx, dy))) == cost_sum(t <> us) : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(price(t), n), cost_sum(shift_all(us, dx, dy)),
        cost_sum(us), cost_shift(us, dx, dy))

# Both corners at once: pick(a, low X, low Y) is low a.
def corner(+ts: +List<Game.Tile>, a: Axis) ->
    {pick(a, low(ts, X{}), low(ts, Y{})) == low(ts, a) : Nat}:
  match a:
    case X{}:
      {==}
    case Y{}:
      {==}

def corner_floor(+ts: +List<Game.Tile>, +a: Axis) ->
    Yes(floor(ts, a, pick(a, low(ts, X{}), low(ts, Y{})))):
  %Equal.sym(Nat, pick(a, low(ts, X{}), low(ts, Y{})), low(ts, a), corner(ts, a)) :
    {floor(ts, a, _) == True{} : Bool}
  low_floor(ts, a)

def moved(+ts: +List<Game.Tile>) -> +List<Game.Tile>:
  shift_all(ts, low(ts, X{}), low(ts, Y{}))

def moved_low(+ts: +List<Game.Tile>, +a: Axis) -> {low(moved(ts), a) == 0n : Nat}:
  %Equal.sym(Nat, low(moved(ts), a), Nat.sub(low(ts, a), pick(a, low(ts, X{}), low(ts, Y{}))),
    low_shift(ts, a, low(ts, X{}), low(ts, Y{}))) : {_ == 0n : Nat}
  %Equal.sym(Nat, pick(a, low(ts, X{}), low(ts, Y{})), low(ts, a), corner(ts, a)) :
    {Nat.sub(low(ts, a), _) == 0n : Nat}
  sub_self(low(ts, a))

def moved_high(+ts: +List<Game.Tile>, +a: Axis) -> {high(moved(ts), a) == span(ts, a) : Nat}:
  %Equal.sym(Nat, high(moved(ts), a), Nat.sub(high(ts, a), pick(a, low(ts, X{}), low(ts, Y{}))),
    high_shift(ts, a, low(ts, X{}), low(ts, Y{}), corner_floor(ts, a))) : {_ == span(ts, a) : Nat}
  %Equal.sym(Nat, pick(a, low(ts, X{}), low(ts, Y{})), low(ts, a), corner(ts, a)) :
    {Nat.sub(high(ts, a), _) == span(ts, a) : Nat}
  {==}

def moved_span(+ts: +List<Game.Tile>, +a: Axis) -> {span(moved(ts), a) == span(ts, a) : Nat}:
  %Equal.sym(Nat, low(moved(ts), a), 0n, moved_low(ts, a)) :
    {Nat.sub(high(moved(ts), a), _) == span(ts, a) : Nat}
  %Equal.sym(Nat, high(moved(ts), a), span(ts, a), moved_high(ts, a)) :
    {Nat.sub(_, 0n) == span(ts, a) : Nat}
  sub_zero(span(ts, a))

def moved_roof(+ts: +List<Game.Tile>, +a: Axis) -> Yes(roof(moved(ts), a, span(ts, a))):
  %moved_high(ts, a) : {roof(moved(ts), a, _) == True{} : Bool}
  high_roof(moved(ts), a)

# The box of the normal layout starts at 0 and equals its header.
law normal_low:
  for +a: Axis
  for +l: Game.Layout
  {low(tiles(normal(l)), a) == 0n : Nat}

def normal_low(a, l):
  moved_low(tiles(l), a)

law normal_header:
  for a: Axis
  for +l: Game.Layout
  {span(tiles(normal(l)), a) == header(a, normal(l)) : Nat}

def normal_header(a, l):
  match a:
    case X{}:
      moved_span(tiles(l), X{})
    case Y{}:
      moved_span(tiles(l), Y{})

law normal_w:
  for +l: Game.Layout
  {w(normal(l)) == w(l) : Nat}

def normal_w(l):
  moved_span(tiles(l), X{})

law normal_h:
  for +l: Game.Layout
  {h(normal(l)) == h(l) : Nat}

def normal_h(l):
  moved_span(tiles(l), Y{})

law normal_items:
  for +l: Game.Layout
  {items(normal(l)) == items(l) : Nat}

def normal_items(l):
  cost_shift(tiles(l), low(tiles(l), X{}), low(tiles(l), Y{}))

def placeable_facts(+f: Bool, +a: Bool, +b: Bool, -s: Bool,
    +e: Yes(Bool.and(f, Bool.and(a, Bool.and(b, s))))) -> Yes(f) & (Yes(a) & (Yes(b) & Yes(s))):
  conj(f, Bool.and(a, Bool.and(b, s)), Yes(a) & (Yes(b) & Yes(s)), e, +e1 =>
  conj(a, Bool.and(b, s), Yes(b) & Yes(s), e1, +e2 =>
  conj(b, s, Yes(s), e2, e3 => e3)))

def normal_facts(+l: Game.Layout,
    f: Yes(filled(tiles(l))) & (Yes(Nat.is_le(w(l), 128n)) & (Yes(Nat.is_le(h(l), 128n)) &
      Yes(separate(tiles(l)))))) -> Facts(normal(l)):
  (+g, a, b, s) = f
  (sub_pos(high(tiles(l), X{}), low(tiles(l), X{}), low_lt_high(tiles(l), X{}, g)), (a,
  (sub_pos(high(tiles(l), Y{}), low(tiles(l), Y{}), low_lt_high(tiles(l), Y{}, g)), (b,
  (Equal.trans(Bool, filled(moved(tiles(l))), filled(tiles(l)), True{},
    filled_shift(tiles(l), low(tiles(l), X{}), low(tiles(l), Y{})), g),
  (moved_roof(tiles(l), X{}), (moved_roof(tiles(l), Y{}),
  Equal.trans(Bool, separate(moved(tiles(l))), separate(tiles(l)), True{},
    separate_shift(tiles(l), low(tiles(l), X{}), low(tiles(l), Y{}),
      low_floor(tiles(l), X{}), low_floor(tiles(l), Y{})), s))))))))

# Whatever the header says, a layout of disjoint tiles whose tight box is
# within the limits has a valid normal form.
law placeable_normal:
  for +l: Game.Layout
  for +e: Yes(placeable(l))
  Yes(valid(normal(l)))

def placeable_normal(l, e):
  facts_valid(normal(l), normal_facts(l,
    placeable_facts(filled(tiles(l)), Nat.is_le(w(l), 128n), Nat.is_le(h(l), 128n),
      separate(tiles(l)), e)))

def header_max(a: Axis, +l: Game.Layout, f: Facts(l)) -> Yes(Nat.is_le(header(a, l), 128n)):
  match a:
    case X{}:
      (p, q, c, d, g, x, y, s) = f
      q
    case Y{}:
      (p, q, c, d, g, x, y, s) = f
      d

law valid_placeable:
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Yes(placeable(l))

def valid_placeable(l, e):
  and_i(filled(tiles(l)), Bool.and(Nat.is_le(w(l), 128n), Bool.and(Nat.is_le(h(l), 128n),
      separate(tiles(l)))), valid_filled(l, e),
    and_i(Nat.is_le(w(l), 128n), Bool.and(Nat.is_le(h(l), 128n), separate(tiles(l))),
      A.le_trans(w(l), header(X{}, l), 128n, span_le_header(X{}, l, e),
        header_max(X{}, l, valid_facts(l, e))),
      and_i(Nat.is_le(h(l), 128n), separate(tiles(l)),
        A.le_trans(h(l), header(Y{}, l), 128n, span_le_header(Y{}, l, e),
          header_max(Y{}, l, valid_facts(l, e))),
        valid_separate(l, e))))

law normal_valid:
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Yes(valid(normal(l)))

def normal_valid(l, e):
  placeable_normal(l, valid_placeable(l, e))

# Links under the move

def within_before(+x: Nat, +i: Nat, +s: Nat, +d: Nat, e: Yes(Nat.is_le(d, x)),
    no: {Nat.is_le(d, i) == False{} : Bool}) -> {within(x, i, s) == False{} : Bool}:
  refute(within(x, i, s), y => A.true_false(Equal.trans(Bool, True{}, Nat.is_le(d, i), False{},
    Equal.sym(Bool, Nat.is_le(d, i), True{}, A.le_trans(d, x, i, e, within_lo(x, i, s, y))), no)))

def within_shift(+d: Nat, +x: Nat, +i: Nat, +s: Nat, a: Yes(Nat.is_le(d, x)),
    b: Yes(Nat.is_le(d, i))) -> {within(Nat.sub(x, d), Nat.sub(i, d), s) == within(x, i, s) : Bool}:
  match d x i:
    case 0n _ _:
      %Equal.sym(Nat, Nat.sub(x, 0n), x, sub_zero(x)) :
        {within(_, Nat.sub(i, 0n), s) == within(x, i, s) : Bool}
      %Equal.sym(Nat, Nat.sub(i, 0n), i, sub_zero(i)) : {within(x, _, s) == within(x, i, s) : Bool}
      {==}
    case 1n++c 0n _:
      Empty.absurd({within(0n, Nat.sub(i, 1n+c), s) == within(0n, i, s) : Bool}, A.false_true(a))
    case 1n++c 1n++p 0n:
      Empty.absurd({within(Nat.sub(p, c), 0n, s) == within(1n+p, 0n, s) : Bool}, A.false_true(b))
    case 1n++c 1n++p 1n++q:
      within_shift(c, p, q, s, a, b)

def link_hits(+t: Game.Tile, k: Game.Link) -> Bool:
  match k:
    case Game.Link{x, y}:
      cell(t, x, y)

# One membership proof for both axes.
def corner_at(ts: +List<Game.Tile>, +dx: Nat, +dy: Nat, -t: Game.Tile, +fx: Yes(floor(ts, X{}, dx)),
    +fy: Yes(floor(ts, Y{}, dy)), m: Has(t, ts)) ->
    Yes(Nat.is_le(dx, pos(X{}, t))) & Yes(Nat.is_le(dy, pos(Y{}, t))):
  match ts:
    case Nil{}:
      match m:
    case +u <> +us:
      match m:
        case Inl{i}:
          %Equal.sym(Game.Tile, t, u, i) :
            Yes(Nat.is_le(dx, pos(X{}, _))) & Yes(Nat.is_le(dy, pos(Y{}, _)))
          (and_l(Nat.is_le(dx, pos(X{}, u)), floor(us, X{}, dx), fx),
           and_l(Nat.is_le(dy, pos(Y{}, u)), floor(us, Y{}, dy), fy))
        case Inr{n}:
          corner_at(us, dx, dy, t, and_r(Nat.is_le(dx, pos(X{}, u)), floor(us, X{}, dx), fx),
            and_r(Nat.is_le(dy, pos(Y{}, u)), floor(us, Y{}, dy), fy), n)

def dropped_at(+t: Game.Tile, k: Game.Link, +dx: Nat, +dy: Nat,
    at: Yes(Nat.is_le(dx, pos(X{}, t))) & Yes(Nat.is_le(dy, pos(Y{}, t))),
    +no: Yes(Bool.not(link_kept(dx, dy, k)))) -> {link_hits(t, k) == False{} : Bool}:
  match k:
    case Game.Link{+x, +y}:
      (tx, ty) = at
      refute(cell(t, x, y), +c => not_yes(Bool.and(Nat.is_le(dx, x), Nat.is_le(dy, y)), no,
        and_i(Nat.is_le(dx, x), Nat.is_le(dy, y),
          A.le_trans(dx, pos(X{}, t), x, tx, within_lo(pos(X{}, t), x, extent(t),
            and_l(within(pos(X{}, t), x, extent(t)), within(pos(Y{}, t), y, extent(t)), c))),
          A.le_trans(dy, pos(Y{}, t), y, ty, within_lo(pos(Y{}, t), y, extent(t),
            and_r(within(pos(X{}, t), x, extent(t)), within(pos(Y{}, t), y, extent(t)), c))))))

def kept_at(t: Game.Tile, k: Game.Link, +dx: Nat, +dy: Nat,
    at: Yes(Nat.is_le(dx, pos(X{}, t))) & Yes(Nat.is_le(dy, pos(Y{}, t))),
    +e: Yes(link_kept(dx, dy, k))) ->
    {link_hits(shift(t, dx, dy), shift_link(k, dx, dy)) == link_hits(t, k) : Bool}:
  match t k:
    case Game.Tile{+b, +x, +y, r, ls} Game.Link{+i, +j}:
      (tx, ty) = at
      %Equal.sym(Bool, within(Nat.sub(x, dx), Nat.sub(i, dx), Game.size(b)),
        within(x, i, Game.size(b)), within_shift(dx, x, i, Game.size(b), tx,
          and_l(Nat.is_le(dx, i), Nat.is_le(dy, j), e))) :
        {Bool.and(_, within(Nat.sub(y, dy), Nat.sub(j, dy), Game.size(b))) ==
          Bool.and(within(x, i, Game.size(b)), within(y, j, Game.size(b))) : Bool}
      %Equal.sym(Bool, within(Nat.sub(y, dy), Nat.sub(j, dy), Game.size(b)),
        within(y, j, Game.size(b)), within_shift(dy, y, j, Game.size(b), ty,
          and_r(Nat.is_le(dx, i), Nat.is_le(dy, j), e))) :
        {Bool.and(within(x, i, Game.size(b)), _) ==
          Bool.and(within(x, i, Game.size(b)), within(y, j, Game.size(b))) : Bool}
      {==}

# A link that normal removes hits no tile of the layout.
law dropped_link:
  for +l: Game.Layout
  for +t: Game.Tile
  for +k: Game.Link
  for m: Has(t, tiles(l))
  for +no: Yes(Bool.not(link_kept(low(tiles(l), X{}), low(tiles(l), Y{}), k)))
  {link_hits(t, k) == False{} : Bool}

def dropped_link(l, t, k, m, no):
  dropped_at(t, k, low(tiles(l), X{}), low(tiles(l), Y{}), corner_at(tiles(l),
    low(tiles(l), X{}), low(tiles(l), Y{}), t, low_floor(tiles(l), X{}), low_floor(tiles(l), Y{}),
    m), no)

# A link that normal keeps hits a moved tile exactly when it hit the original.
law kept_link:
  for +l: Game.Layout
  for +t: Game.Tile
  for +k: Game.Link
  for m: Has(t, tiles(l))
  for +e: Yes(link_kept(low(tiles(l), X{}), low(tiles(l), Y{}), k))
  {link_hits(shift(t, low(tiles(l), X{}), low(tiles(l), Y{})),
    shift_link(k, low(tiles(l), X{}), low(tiles(l), Y{}))) == link_hits(t, k) : Bool}

def kept_link(l, t, k, m, e):
  kept_at(t, k, low(tiles(l), X{}), low(tiles(l), Y{}), corner_at(tiles(l),
    low(tiles(l), X{}), low(tiles(l), Y{}), t, low_floor(tiles(l), X{}), low_floor(tiles(l), Y{}),
    m), e)
