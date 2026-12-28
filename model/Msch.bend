import Base
import ./Game.bend as Game
import ./Arith.bend as A
import ./Bytes.bend as Y
import ./Place.bend as P
import ./Price.bend as Price
import ./Schematic.bend as S
import ./Zlib.bend as Z
import ./Lift.bend as Lift
import ./Overlap.bend as O
import ../Objective.bend as Laws
import ../Generate.bend as G
import ../Inventory.bend as I
import ../Optimize.bend as Opt

# The whole .msch file, and everything Lift.generate asks of a layout except
# the factory model and its search: see `generate_all` at the end.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Print() -> Data:
  Maybe<&2, Game.Layout>

# The file
# --------

def unpacked(old: Bool, m: Maybe<&2, +List<U32>>) -> Print():
  match old m:
    case _ None{}:
      None{}
    case True{} Some{xs}:
      S.body_v0(xs)
    case False{} Some{xs}:
      S.body(xs)

# Schematics.read refuses any version above 1.
def versioned(zero: Bool, one: Bool, +rest: +List<U32>) -> Print():
  match zero one:
    case True{} _:
      unpacked(True{}, Z.inflate(rest))
    case False{} True{}:
      unpacked(False{}, Z.inflate(rest))
    case False{} False{}:
      None{}

def opened(r: Y.Read(Unit)) -> Print():
  match r:
    case None{}:
      None{}
    case Some{(u, rest)}:
      match rest:
        case Nil{}:
          None{}
        case +v <> t:
          versioned(Y.same(v, 0), Y.same(v, 1), t)

# "msch"
def magic() -> +List<U32>:
  [109, 115, 99, 104]

def decode(input: +List<U32>) -> Print():
  opened(Y.read_literal(magic(), input))

def encode(l: Game.Layout) -> +List<U32>:
  Y.cat(magic(), 1 <> Z.stored(S.write(l)))

# Bytes.raw and Zlib.bytes are the same test.
def raw_bytes(xs: +List<U32>, +ok: Y.raw(xs)) -> Yes(Z.bytes(xs, True{})):
  match xs:
    case Nil{}:
      {==}
    case +x <> +t:
      %Equal.trans(Bool, True{}, Y.is_byte(x), U32.is_lt(x, 256),
        Equal.sym(Bool, Y.is_byte(x), True{}, Y.and_left(Y.is_byte(x), Y.all_bytes(t), ok)),
        Y.byte_lt(x)) : Yes(Z.bytes(t, _))
      raw_bytes(t, Y.and_right(Y.is_byte(x), Y.all_bytes(t), ok))

law round:
  for +l: Game.Layout
  for ok: Yes(S.in_range(l))
  {decode(encode(l)) == Some{l} : Print()}

def round(l, ok):
  %Equal.sym(Maybe<&2, +List<U32>>, Z.inflate(Z.stored(S.write(l))), Some{S.write(l)},
    Z.round_trip(S.write(l), raw_bytes(S.write(l), S.write_raw(l)))) :
      {unpacked(False{}, _) == Some{l} : Print()}
  S.body_write(l, ok)

# For every layout, even one out of range.
law encode_bytes:
  for +l: Game.Layout
  Yes(Z.bytes(encode(l), True{}))

def encode_bytes(l):
  Z.stored_bytes(S.write(l), raw_bytes(S.write(l), S.write_raw(l)))

# What the game builds from it
# ----------------------------

# A print may overlap itself, so every file is judged on what gets built.
def laid(m: Print()) -> Print():
  match m:
    case None{}:
      None{}
    case Some{l}:
      Some{O.built(l)}

def seen(input: +List<U32>) -> Print():
  laid(decode(input))

# The layouts `encode` writes back exactly.
def fits(+l: Game.Layout) -> Bool:
  Bool.and(S.in_range(l), P.separate(P.tiles(l)))

law seen_round:
  for +l: Game.Layout
  for +ok: Yes(fits(l))
  {seen(encode(l)) == Some{l} : Print()}

def seen_round(l, ok):
  %Equal.sym(Print(), decode(encode(l)), Some{l},
    round(l, P.and_l(S.in_range(l), P.separate(P.tiles(l)), ok))) : {laid(_) == Some{l} : Print()}
  Equal.cong(Game.Layout, Print(), x => Some{x}, O.built(l), l,
    O.built_same(l, P.and_r(S.in_range(l), P.separate(P.tiles(l)), ok)))

# Valid layouts
# -------------

def none(ls: +List<Game.Link>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case k <> r:
      False{}

# A Point2[] holds at most 255 links, and only a node keeps them.
def wired(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b:
        case Game.Node{}:
          Y.fit(8n, S.many(Game.Link, ls))
        case o:
          none(ls)

def all_wired(ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case t <> r:
      Bool.and(wired(t), all_wired(r))

# Place.placeable, for layouts a file can hold. By `placed_all` the second
# test excludes no file. Without it a node could have a million links, and no
# normal form that is faithful to the game would fit.
def valid(+l: Game.Layout) -> Bool:
  Bool.and(P.placeable(l), all_wired(P.tiles(l)))

def offsets_many(+x: Nat, +y: Nat, ls: +List<Game.Link>) ->
    {S.many(Y.Two<Y.Signed>, S.offsets(x, y, ls)) == S.many(Game.Link, ls) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case k <> +r:
      A.succ_cong(S.many(Y.Two<Y.Signed>, S.offsets(x, y, r)), S.many(Game.Link, r),
        offsets_many(x, y, r))

def none_offsets(-x: Nat, -y: Nat, ls: +List<Game.Link>, e: Yes(S.no_links(S.offsets(x, y, ls)))) ->
    Yes(none(ls)):
  match ls:
    case Nil{}:
      {==}
    case k <> r:
      e

def within_wired(+k: Nat, t: Game.Tile, +e: Yes(S.tile_within(k, t))) -> Yes(wired(t)):
  match t:
    case Game.Tile{b, +x, +y, r, +ls}:
      match b:
        case Game.Node{}:
          +out = S.offsets(x, y, ls)
          +n = S.many(Y.Two<Y.Signed>, out)
          %offsets_many(x, y, ls) : Yes(Y.fit(8n, _))
          Y.and_left(Y.fit(8n, n), S.points_fit(out),
            Y.and_right(Y.fit(k, y), Bool.and(Y.fit(8n, n), S.points_fit(out)),
              Y.and_right(Y.fit(k, x), Bool.and(Y.fit(k, y), Bool.and(Y.fit(8n, n), S.points_fit(out))), e)))
        case Game.Smelter{}:
          none_offsets(x, y, ls, Y.and_right(Y.fit(k, y), S.no_links(S.offsets(x, y, ls)),
            Y.and_right(Y.fit(k, x), Bool.and(Y.fit(k, y), S.no_links(S.offsets(x, y, ls))), e)))
        case Game.Conveyor{}:
          none_offsets(x, y, ls, Y.and_right(Y.fit(k, y), S.no_links(S.offsets(x, y, ls)),
            Y.and_right(Y.fit(k, x), Bool.and(Y.fit(k, y), S.no_links(S.offsets(x, y, ls))), e)))
        case Game.Titanium{}:
          none_offsets(x, y, ls, Y.and_right(Y.fit(k, y), S.no_links(S.offsets(x, y, ls)),
            Y.and_right(Y.fit(k, x), Bool.and(Y.fit(k, y), S.no_links(S.offsets(x, y, ls))), e)))

def all_within_wired(+k: Nat, ts: +List<Game.Tile>, +e: Yes(S.tiles_within(k, ts))) -> Yes(all_wired(ts)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      Y.both(wired(t), all_wired(r),
        within_wired(k, t, Y.and_left(S.tile_within(k, t), S.tiles_within(k, r), e)),
        all_within_wired(k, r, Y.and_right(S.tile_within(k, t), S.tiles_within(k, r), e)))

def fourth(-T: Type, -U: Type, -V: Type, -W: Type, x: T & (U & (V & W))) -> W:
  (a, b, c, d) = x
  d

def layout_wired(+k: Nat, l: Game.Layout, e: Yes(S.within(k, l))) -> Yes(all_wired(P.tiles(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      all_within_wired(k, ts, fourth(Yes(Nat.is_le(w, 128n)), Yes(Nat.is_le(h, 128n)),
        Yes(S.few(S.many(Game.Tile, ts))), Yes(S.tiles_within(k, ts)), S.range_parts(k, w, h, ts, e)))

def Wired(m: Print()) -> Type:
  match m:
    case None{}:
      Unit
    case Some{l}:
      Yes(all_wired(P.tiles(l)))

def body_wired(m: Print(), +xs: +List<U32>, e: {S.body(xs) == m : Print()}) -> Wired(m):
  match m:
    case None{}:
      Unit{}
    case Some{+l}:
      layout_wired(17n, l, S.body_range(xs, l, e))

def body_v0_wired(m: Print(), +xs: +List<U32>, e: {S.body_v0(xs) == m : Print()}) -> Wired(m):
  match m:
    case None{}:
      Unit{}
    case Some{+l}:
      layout_wired(17n, l, S.body_v0_range(xs, l, e))

def unpacked_wired(old: Bool, m: Maybe<&2, +List<U32>>) -> Wired(unpacked(old, m)):
  match old m:
    case True{} None{}:
      Unit{}
    case False{} None{}:
      Unit{}
    case True{} Some{+xs}:
      body_v0_wired(S.body_v0(xs), xs, {==})
    case False{} Some{+xs}:
      body_wired(S.body(xs), xs, {==})

def versioned_wired(zero: Bool, one: Bool, +rest: +List<U32>) -> Wired(versioned(zero, one, rest)):
  match zero one:
    case True{} _:
      unpacked_wired(True{}, Z.inflate(rest))
    case False{} True{}:
      unpacked_wired(False{}, Z.inflate(rest))
    case False{} False{}:
      Unit{}

def opened_wired(r: Y.Read(Unit)) -> Wired(opened(r)):
  match r:
    case None{}:
      Unit{}
    case Some{(u, rest)}:
      match rest:
        case Nil{}:
          Unit{}
        case +v <> +t:
          versioned_wired(Y.same(v, 0), Y.same(v, 1), t)

def part_wired(ts: +List<Game.Tile>, -us: +List<Game.Tile>, p: O.Part(ts, us), +f: Yes(all_wired(ts))) ->
    Yes(all_wired(us)):
  match ts:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, us, Nil{}, p) : Yes(all_wired(_))
      {==}
    case +t <> +r:
      match p:
        case Inl{q}:
          part_wired(r, us, q, P.and_r(wired(t), all_wired(r), f))
        case Inr{(vs, e, q)}:
          %Equal.sym(+List<Game.Tile>, us, t <> vs, e) : Yes(all_wired(_))
          P.and_i(wired(t), all_wired(vs), P.and_l(wired(t), all_wired(r), f),
            part_wired(r, vs, q, P.and_r(wired(t), all_wired(r), f)))

def built_wired(+l: Game.Layout, e: Yes(all_wired(P.tiles(l)))) -> Yes(all_wired(P.tiles(O.built(l)))):
  part_wired(P.tiles(l), P.tiles(O.built(l)), O.built_part(l), e)

def laid_wired(m: Print(), w: Wired(m)) -> Wired(laid(m)):
  match m:
    case None{}:
      w
    case Some{+l}:
      built_wired(l, w)

def held(m: Print(), w: Wired(m), e: Lift.holds(Game.Layout, l => Yes(P.placeable(l)), m)) ->
    Lift.holds(Game.Layout, l => Yes(valid(l)), m):
  match m:
    case None{}:
      e
    case Some{+l}:
      P.and_i(P.placeable(l), all_wired(P.tiles(l)), e, w)

# No file is lost: whatever builds a placeable layout builds a valid one.
law placed_all:
  for +x: +List<U32>
  for e: Lift.placed(Game.Layout, seen, l => P.placeable(l), x)
  Lift.placed(Game.Layout, seen, l => valid(l), x)

def placed_all(x, e):
  held(seen(x), laid_wired(decode(x), opened_wired(Y.read_literal(magic(), x))), e)

# Links
# -----

# Conveyors have no power module, so a link to one does nothing.
def draws(b: Game.Block) -> Bool:
  match b:
    case Game.Smelter{}:
      True{}
    case Game.Conveyor{}:
      False{}
    case Game.Titanium{}:
      False{}
    case Game.Node{}:
      True{}

def bare(b: Game.Block, x: Nat, y: Nat, r: Game.Rot) -> Game.Tile:
  Game.Tile{b, x, y, r, Nil{}}

def takes(t: Game.Tile, k: Game.Link) -> Bool:
  match t:
    case Game.Tile{+b, x, y, r, ls}:
      Bool.and(draws(b), P.link_hits(bare(b, x, y, r), k))

# Whether k names a cell of a smelter or node.
def hit(ts: +List<Game.Tile>, +k: Game.Link) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case t <> r:
      Bool.or(takes(t, k), hit(r, k))

def aimed(+ts: +List<Game.Tile>, ks: +List<Game.Link>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case k <> r:
      Bool.and(hit(ts, k), aimed(ts, r))

def picked(+ts: +List<Game.Tile>, ks: +List<Game.Link>) -> +List<Game.Link>:
  match ks:
    case Nil{}:
      Nil{}
    case +k <> r:
      P.keep_link(hit(ts, k), k, picked(ts, r))

# If no link is left but there were some, a link of the node to itself stands
# in. The game ignores it, but any Point2[] first clears the links that other
# nodes made, and the null written for an empty list does not.
def wire(ls: +List<Game.Link>, kept: +List<Game.Link>, self: Game.Link) -> +List<Game.Link>:
  match ls:
    case Nil{}:
      Nil{}
    case l <> r:
      match kept:
        case Nil{}:
          [self]
        case k <> more:
          k <> more

def socket(b: Game.Block, +ts: +List<Game.Tile>, self: Game.Link, +ls: +List<Game.Link>) ->
    +List<Game.Link>:
  match b:
    case Game.Node{}:
      wire(ls, picked(ts, ls), self)
    case o:
      Nil{}

def around(b: Game.Block, x: Nat, y: Nat, r: Game.Rot, ts: +List<Game.Tile>) -> +List<Game.Tile>:
  bare(b, x, y, r) <> ts

def trim(+ts: +List<Game.Tile>, t: Game.Tile) -> Game.Tile:
  match t:
    case Game.Tile{+b, +x, +y, +r, ls}:
      Game.Tile{b, x, y, r, socket(b, bare(b, x, y, r) <> ts, Game.Link{x, y}, ls)}

def trim_all(+ts: +List<Game.Tile>, us: +List<Game.Tile>) -> +List<Game.Tile>:
  match us:
    case Nil{}:
      Nil{}
    case t <> r:
      trim(ts, t) <> trim_all(ts, r)

# Drops the links that hit no smelter or node. Order, repeats and the rest stay:
# the game skips a link once a node is full, and a repeat can undo a link.
def cull(l: Game.Layout) -> Game.Layout:
  match l:
    case Game.Layout{w, h, +ts}:
      Game.Layout{w, h, trim_all(ts, ts)}

# Culling first means that the move drops no link.
def norm(l: Game.Layout) -> Game.Layout:
  P.normal(cull(l))

# All links of each tile hit a smelter or node. The tile itself, already in ts,
# is named again only to make the proofs shorter.
def neat(+ts: +List<Game.Tile>, us: +List<Game.Tile>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case Game.Tile{b, x, y, r, ls} <> more:
      Bool.and(aimed(bare(b, x, y, r) <> ts, ls), neat(ts, more))

# The header is the tight box and the box is at the origin.
def tight(+l: Game.Layout) -> Bool:
  Bool.and(Nat.is_eq(P.header(P.X{}, l), P.w(l)), Bool.and(Nat.is_eq(P.header(P.Y{}, l), P.h(l)),
    Bool.and(Nat.is_eq(P.low(P.tiles(l), P.X{}), 0n), Nat.is_eq(P.low(P.tiles(l), P.Y{}), 0n))))

# What a search may assume. Place.valid includes the 128 limits.
def normal(+l: Game.Layout) -> Bool:
  Bool.and(P.valid(l), Bool.and(tight(l),
    Bool.and(neat(P.tiles(l), P.tiles(l)), all_wired(P.tiles(l)))))

# Culling keeps the footprints
# ----------------------------

def lowest_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +a: P.Axis, +b: Nat) ->
    {P.lowest(trim_all(ts, us), a, b) == P.lowest(us, a, b) : Nat}:
  match us:
    case Nil{}:
      {==}
    case Game.Tile{c, +x, +y, r, ls} <> +more:
      Equal.cong(Nat, Nat, n => Nat.min(P.pick(a, x, y), n), P.lowest(trim_all(ts, more), a, b),
        P.lowest(more, a, b), lowest_trim(more, ts, a, b))

def low_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +a: P.Axis) ->
    {P.low(trim_all(ts, us), a) == P.low(us, a) : Nat}:
  match us:
    case Nil{}:
      {==}
    case Game.Tile{c, +x, +y, r, ls} <> +more:
      lowest_trim(more, ts, a, P.pick(a, x, y))

def high_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +a: P.Axis) ->
    {P.high(trim_all(ts, us), a) == P.high(us, a) : Nat}:
  match us:
    case Nil{}:
      {==}
    case Game.Tile{+c, +x, +y, r, ls} <> +more:
      Equal.cong(Nat, Nat, n => Nat.max(Nat.add(P.pick(a, x, y), Game.size(c)), n),
        P.high(trim_all(ts, more), a), P.high(more, a), high_trim(more, ts, a))

def span_trim(+ts: +List<Game.Tile>, +a: P.Axis) -> {P.span(trim_all(ts, ts), a) == P.span(ts, a) : Nat}:
  %Equal.sym(Nat, P.high(trim_all(ts, ts), a), P.high(ts, a), high_trim(ts, ts, a)) :
    {Nat.sub(_, P.low(trim_all(ts, ts), a)) == P.span(ts, a) : Nat}
  %Equal.sym(Nat, P.low(trim_all(ts, ts), a), P.low(ts, a), low_trim(ts, ts, a)) :
    {Nat.sub(P.high(ts, a), _) == P.span(ts, a) : Nat}
  {==}

def cost_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>) ->
    {P.cost_sum(trim_all(ts, us)) == P.cost_sum(us) : Nat}:
  match us:
    case Nil{}:
      {==}
    case Game.Tile{+c, x, y, r, ls} <> +more:
      Equal.cong(Nat, Nat, n => Nat.add(Game.cost(c), n), P.cost_sum(trim_all(ts, more)),
        P.cost_sum(more), cost_trim(more, ts))

def filled_trim(us: +List<Game.Tile>, -ts: +List<Game.Tile>) ->
    {P.filled(trim_all(ts, us)) == P.filled(us) : Bool}:
  match us:
    case Nil{}:
      {==}
    case t <> more:
      {==}

def overlap_trim(-ts: +List<Game.Tile>, t: Game.Tile, u: Game.Tile) ->
    {P.overlap(trim(ts, t), trim(ts, u)) == P.overlap(t, u) : Bool}:
  match t u:
    case Game.Tile{b, x, y, r, ls} Game.Tile{c, i, j, o, ms}:
      {==}

def apart_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +t: Game.Tile) ->
    {P.apart(trim_all(ts, us), trim(ts, t)) == P.apart(us, t) : Bool}:
  match us:
    case Nil{}:
      {==}
    case +u <> +more:
      %Equal.sym(Bool, P.overlap(trim(ts, t), trim(ts, u)), P.overlap(t, u), overlap_trim(ts, t, u)) :
        {Bool.and(Bool.not(_), P.apart(trim_all(ts, more), trim(ts, t))) == P.apart(u <> more, t) : Bool}
      Equal.cong(Bool, Bool, b => Bool.and(Bool.not(P.overlap(t, u)), b),
        P.apart(trim_all(ts, more), trim(ts, t)), P.apart(more, t), apart_trim(more, ts, t))

def separate_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>) ->
    {P.separate(trim_all(ts, us)) == P.separate(us) : Bool}:
  match us:
    case Nil{}:
      {==}
    case +t <> +more:
      %Equal.sym(Bool, P.apart(trim_all(ts, more), trim(ts, t)), P.apart(more, t), apart_trim(more, ts, t)) :
        {Bool.and(_, P.separate(trim_all(ts, more))) == P.separate(t <> more) : Bool}
      Equal.cong(Bool, Bool, b => Bool.and(P.apart(more, t), b), P.separate(trim_all(ts, more)),
        P.separate(more), separate_trim(more, ts))

def cull_w(l: Game.Layout) -> {P.w(cull(l)) == P.w(l) : Nat}:
  match l:
    case Game.Layout{w, h, +ts}:
      span_trim(ts, P.X{})

def cull_h(l: Game.Layout) -> {P.h(cull(l)) == P.h(l) : Nat}:
  match l:
    case Game.Layout{w, h, +ts}:
      span_trim(ts, P.Y{})

def cull_items(l: Game.Layout) -> {P.items(cull(l)) == P.items(l) : Nat}:
  match l:
    case Game.Layout{w, h, +ts}:
      cost_trim(ts, ts)

def box_ok(+n: Nat, -m: Nat, same: {n == m : Nat}, e: Yes(Nat.is_le(m, 128n))) -> Yes(Nat.is_le(n, 128n)):
  %Equal.sym(Nat, n, m, same) : Yes(Nat.is_le(_, 128n))
  e

def cull_facts(+ts: +List<Game.Tile>, f: Yes(P.filled(ts)) & (Yes(Nat.is_le(P.span(ts, P.X{}), 128n)) &
  (Yes(Nat.is_le(P.span(ts, P.Y{}), 128n)) & Yes(P.separate(ts))))) ->
    Yes(P.placeable(Game.Layout{0n, 0n, trim_all(ts, ts)})):
  (f, a, b, s) = f
  +us = trim_all(ts, ts)
  +x = Nat.is_le(P.span(us, P.X{}), 128n)
  +y = Nat.is_le(P.span(us, P.Y{}), 128n)
  P.and_i(P.filled(us), Bool.and(x, Bool.and(y, P.separate(us))),
    Equal.trans(Bool, P.filled(us), P.filled(ts), True{}, filled_trim(ts, ts), f),
    P.and_i(x, Bool.and(y, P.separate(us)),
      box_ok(P.span(us, P.X{}), P.span(ts, P.X{}), span_trim(ts, P.X{}), a),
      P.and_i(y, P.separate(us),
        box_ok(P.span(us, P.Y{}), P.span(ts, P.Y{}), span_trim(ts, P.Y{}), b),
        Equal.trans(Bool, P.separate(us), P.separate(ts), True{}, separate_trim(ts, ts), s))))

def cull_placeable(l: Game.Layout, e: Yes(P.placeable(l))) -> Yes(P.placeable(cull(l))):
  match l:
    case Game.Layout{w, h, +ts}:
      cull_facts(ts, P.placeable_facts(P.filled(ts), Nat.is_le(P.span(ts, P.X{}), 128n),
        Nat.is_le(P.span(ts, P.Y{}), 128n), P.separate(ts), e))

# No list gets longer
# -------------------

def Fewer(a: +List<Game.Link>, b: +List<Game.Link>) -> Data:
  Yes(Nat.is_le(S.many(Game.Link, a), S.many(Game.Link, b)))

def keep_fewer(b: Bool, -k: Game.Link, +rest: +List<Game.Link>, -l: Game.Link, +r: +List<Game.Link>,
  le: Fewer(rest, r)) -> Fewer(P.keep_link(b, k, rest), l <> r):
  match b:
    case True{}:
      le
    case False{}:
      A.le_trans(S.many(Game.Link, rest), S.many(Game.Link, r), 1n+S.many(Game.Link, r), le,
        A.le_succ(S.many(Game.Link, r)))

def picked_fewer(ks: +List<Game.Link>, +ts: +List<Game.Tile>) -> Fewer(picked(ts, ks), ks):
  match ks:
    case Nil{}:
      {==}
    case +k <> +r:
      keep_fewer(hit(ts, k), k, picked(ts, r), k, r, picked_fewer(r, ts))

def shift_fewer(ks: +List<Game.Link>, +dx: Nat, +dy: Nat) -> Fewer(P.shift_links(ks, dx, dy), ks):
  match ks:
    case Nil{}:
      {==}
    case +k <> +r:
      keep_fewer(P.link_kept(dx, dy, k), P.shift_link(k, dx, dy), P.shift_links(r, dx, dy), k, r,
        shift_fewer(r, dx, dy))

def wire_fewer(ls: +List<Game.Link>, kept: +List<Game.Link>, -self: Game.Link, le: Fewer(kept, ls)) ->
    Fewer(wire(ls, kept, self), ls):
  match ls:
    case Nil{}:
      {==}
    case l <> +r:
      match kept:
        case Nil{}:
          A.zero_le(S.many(Game.Link, r))
        case k <> more:
          le

def trim_wired(+ts: +List<Game.Tile>, t: Game.Tile, e: Yes(wired(t))) -> Yes(wired(trim(ts, t))):
  match t:
    case Game.Tile{b, +x, +y, +r, +ls}:
      match b:
        case Game.Node{}:
          +c = around(Game.Node{}, x, y, r, ts)
          Y.fits_le(8n, S.many(Game.Link, wire(ls, picked(c, ls), Game.Link{x, y})), S.many(Game.Link, ls),
            wire_fewer(ls, picked(c, ls), Game.Link{x, y}, picked_fewer(ls, c)), e)
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}

def trims_wired(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +e: Yes(all_wired(us))) ->
    Yes(all_wired(trim_all(ts, us))):
  match us:
    case Nil{}:
      {==}
    case +t <> +r:
      Y.both(wired(trim(ts, t)), all_wired(trim_all(ts, r)),
        trim_wired(ts, t, Y.and_left(wired(t), all_wired(r), e)),
        trims_wired(r, ts, Y.and_right(wired(t), all_wired(r), e)))

def none_shift(ls: +List<Game.Link>, -dx: Nat, -dy: Nat, e: Yes(none(ls))) ->
    Yes(none(P.shift_links(ls, dx, dy))):
  match ls:
    case Nil{}:
      {==}
    case k <> r:
      Empty.absurd(Yes(none(P.shift_links(k <> r, dx, dy))), A.false_true(e))

def shift_wired(t: Game.Tile, +dx: Nat, +dy: Nat, e: Yes(wired(t))) -> Yes(wired(P.shift(t, dx, dy))):
  match t:
    case Game.Tile{b, x, y, r, +ls}:
      match b:
        case Game.Node{}:
          Y.fits_le(8n, S.many(Game.Link, P.shift_links(ls, dx, dy)), S.many(Game.Link, ls),
            shift_fewer(ls, dx, dy), e)
        case Game.Smelter{}:
          none_shift(ls, dx, dy, e)
        case Game.Conveyor{}:
          none_shift(ls, dx, dy, e)
        case Game.Titanium{}:
          none_shift(ls, dx, dy, e)

def shifts_wired(us: +List<Game.Tile>, +dx: Nat, +dy: Nat, +e: Yes(all_wired(us))) ->
    Yes(all_wired(P.shift_all(us, dx, dy))):
  match us:
    case Nil{}:
      {==}
    case +t <> +r:
      Y.both(wired(P.shift(t, dx, dy)), all_wired(P.shift_all(r, dx, dy)),
        shift_wired(t, dx, dy, Y.and_left(wired(t), all_wired(r), e)),
        shifts_wired(r, dx, dy, Y.and_right(wired(t), all_wired(r), e)))

# Every link left hits something
# ------------------------------

def or_l(a: Bool, -b: Bool, e: Yes(a)) -> Yes(Bool.or(a, b)):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(Bool.or(False{}, b)), A.false_true(e))

def or_r(a: Bool, -b: Bool, e: Yes(b)) -> Yes(Bool.or(a, b)):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def or_e(a: Bool, -b: Bool, e: Yes(Bool.or(a, b))) -> Yes(a) | Yes(b):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{e}

def keep_aimed(b: Bool, +k: Game.Link, +rest: +List<Game.Link>, +ts: +List<Game.Tile>,
  e: {hit(ts, k) == b : Bool}, ok: Yes(aimed(ts, rest))) -> Yes(aimed(ts, P.keep_link(b, k, rest))):
  match b:
    case True{}:
      Y.both(hit(ts, k), aimed(ts, rest), e, ok)
    case False{}:
      ok

def picked_aimed(ks: +List<Game.Link>, +ts: +List<Game.Tile>) -> Yes(aimed(ts, picked(ts, ks))):
  match ks:
    case Nil{}:
      {==}
    case +k <> +r:
      keep_aimed(hit(ts, k), k, picked(ts, r), ts, {==}, picked_aimed(r, ts))

def wire_aimed(ls: +List<Game.Link>, kept: +List<Game.Link>, +self: Game.Link, +ts: +List<Game.Tile>,
  ok: Yes(aimed(ts, kept)), own: Yes(hit(ts, self))) -> Yes(aimed(ts, wire(ls, kept, self))):
  match ls:
    case Nil{}:
      {==}
    case l <> r:
      match kept:
        case Nil{}:
          Y.both(hit(ts, self), True{}, own, {==})
        case k <> more:
          ok

def within_self(x: Nat) -> Yes(P.within(x, x, 1n)):
  match x:
    case 0n:
      {==}
    case 1n+p:
      within_self(p)

def hit_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +k: Game.Link) ->
    {hit(trim_all(ts, us), k) == hit(us, k) : Bool}:
  match us:
    case Nil{}:
      {==}
    case Game.Tile{+b, +x, +y, +r, ls} <> +more:
      Equal.cong(Bool, Bool, z => Bool.or(takes(bare(b, x, y, r), k), z),
        hit(trim_all(ts, more), k), hit(more, k), hit_trim(more, ts, k))

def aimed_trim(ks: +List<Game.Link>, +t: Game.Tile, +ts: +List<Game.Tile>) ->
    {aimed(t <> trim_all(ts, ts), ks) == aimed(t <> ts, ks) : Bool}:
  match ks:
    case Nil{}:
      {==}
    case +k <> +r:
      %Equal.sym(Bool, hit(trim_all(ts, ts), k), hit(ts, k), hit_trim(ts, ts, k)) :
        {Bool.and(Bool.or(takes(t, k), _), aimed(t <> trim_all(ts, ts), r)) == aimed(t <> ts, k <> r) : Bool}
      Equal.cong(Bool, Bool, z => Bool.and(hit(t <> ts, k), z), aimed(t <> trim_all(ts, ts), r),
        aimed(t <> ts, r), aimed_trim(r, t, ts))

def socket_aimed(b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>, +ts: +List<Game.Tile>) ->
    Yes(aimed(bare(b, x, y, r) <> ts,
      socket(b, bare(b, x, y, r) <> ts, Game.Link{x, y}, ls))):
  match b:
    case Game.Node{}:
      +c = around(Game.Node{}, x, y, r, ts)
      wire_aimed(ls, picked(c, ls), Game.Link{x, y}, c, picked_aimed(ls, c),
        or_l(Bool.and(P.within(x, x, 1n), P.within(y, y, 1n)), hit(ts, Game.Link{x, y}),
          P.and_i(P.within(x, x, 1n), P.within(y, y, 1n), within_self(x), within_self(y))))
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}

def trims_neat(us: +List<Game.Tile>, +ts: +List<Game.Tile>) -> Yes(neat(trim_all(ts, ts), trim_all(ts, us))):
  match us:
    case Nil{}:
      {==}
    case Game.Tile{+b, +x, +y, +r, +ls} <> +more:
      +t = bare(b, x, y, r)
      +ks = socket(b, t <> ts, Game.Link{x, y}, ls)
      Y.both(aimed(t <> trim_all(ts, ts), ks), neat(trim_all(ts, ts), trim_all(ts, more)),
        Equal.trans(Bool, aimed(t <> trim_all(ts, ts), ks), aimed(t <> ts, ks), True{},
          aimed_trim(ks, t, ts), socket_aimed(b, x, y, r, ls, ts)),
        trims_neat(more, ts))

# So does each of them after the move, which keeps them all.
def takes_shift(t: Game.Tile, k: Game.Link, +dx: Nat, +dy: Nat, +px: Yes(Nat.is_le(dx, P.pos(P.X{}, t))),
  +py: Yes(Nat.is_le(dy, P.pos(P.Y{}, t))), +e: Yes(takes(t, k))) ->
    Yes(P.link_kept(dx, dy, k)) & Yes(takes(P.shift(t, dx, dy), P.shift_link(k, dx, dy))):
  match t k:
    case Game.Tile{+b, +x, +y, +r, ls} Game.Link{+i, +j}:
      +u = bare(b, x, y, r)
      +in = P.and_r(draws(b), P.cell(u, i, j), e)
      +kept = P.and_i(Nat.is_le(dx, i), Nat.is_le(dy, j),
        A.le_trans(dx, x, i, px, P.within_lo(x, i, Game.size(b),
          P.and_l(P.within(x, i, Game.size(b)), P.within(y, j, Game.size(b)), in))),
        A.le_trans(dy, y, j, py, P.within_lo(y, j, Game.size(b),
          P.and_r(P.within(x, i, Game.size(b)), P.within(y, j, Game.size(b)), in))))
      (kept, P.and_i(draws(b), P.link_hits(P.shift(u, dx, dy), Game.Link{Nat.sub(i, dx), Nat.sub(j, dy)}),
        P.and_l(draws(b), P.cell(u, i, j), e),
        Equal.trans(Bool, P.link_hits(P.shift(u, dx, dy), Game.Link{Nat.sub(i, dx), Nat.sub(j, dy)}),
          P.link_hits(u, Game.Link{i, j}), True{}, P.kept_at(u, Game.Link{i, j}, dx, dy, (px, py), kept), in)))

# The link hits t or a later tile.
def hit_either(-Q: Type, a: Bool, -b: Bool, x: (Q & Yes(a)) | (Q & Yes(b))) -> Q & Yes(Bool.or(a, b)):
  match x:
    case Inl{(q, here)}:
      (q, or_l(a, b, here))
    case Inr{(q, there)}:
      (q, or_r(a, b, there))

def hit_step(-Q: Type, -a: Bool, -b: Bool, +c: Bool, -d: Bool, e: Yes(a) | Yes(b),
  first: Yes(a) -> Q & Yes(c), later: Yes(b) -> Q & Yes(d)) -> Q & Yes(Bool.or(c, d)):
  match e:
    case Inl{x}:
      hit_either(Q, c, d, Inl{first(x)})
    case Inr{y}:
      hit_either(Q, c, d, Inr{later(y)})

def hit_shift(ts: +List<Game.Tile>, +k: Game.Link, +dx: Nat, +dy: Nat, +fx: Yes(P.floor(ts, P.X{}, dx)),
  +fy: Yes(P.floor(ts, P.Y{}, dy)), +e: Yes(hit(ts, k))) ->
    Yes(P.link_kept(dx, dy, k)) & Yes(hit(P.shift_all(ts, dx, dy), P.shift_link(k, dx, dy))):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(P.link_kept(dx, dy, k)) & Yes(False{}), A.false_true(e))
    case +t <> +r:
      +l = P.shift_link(k, dx, dy)
      hit_step(Yes(P.link_kept(dx, dy, k)), takes(t, k), hit(r, k), takes(P.shift(t, dx, dy), l),
        hit(P.shift_all(r, dx, dy), l), or_e(takes(t, k), hit(r, k), e),
        +here => takes_shift(t, k, dx, dy,
          P.and_l(Nat.is_le(dx, P.pos(P.X{}, t)), P.floor(r, P.X{}, dx), fx),
          P.and_l(Nat.is_le(dy, P.pos(P.Y{}, t)), P.floor(r, P.Y{}, dy), fy), here),
        +there => hit_shift(r, k, dx, dy,
          P.and_r(Nat.is_le(dx, P.pos(P.X{}, t)), P.floor(r, P.X{}, dx), fx),
          P.and_r(Nat.is_le(dy, P.pos(P.Y{}, t)), P.floor(r, P.Y{}, dy), fy), there))

def aimed_shift(ks: +List<Game.Link>, +ts: +List<Game.Tile>, +dx: Nat, +dy: Nat,
  +fx: Yes(P.floor(ts, P.X{}, dx)), +fy: Yes(P.floor(ts, P.Y{}, dy)), +e: Yes(aimed(ts, ks))) ->
    Yes(aimed(P.shift_all(ts, dx, dy), P.shift_links(ks, dx, dy))):
  match ks:
    case Nil{}:
      {==}
    case +k <> +r:
      +us = P.shift_all(ts, dx, dy)
      +l = P.shift_link(k, dx, dy)
      +h = Y.and_left(hit(ts, k), aimed(ts, r), e)
      %Equal.sym(Bool, P.link_kept(dx, dy, k), True{}, S.first(Yes(P.link_kept(dx, dy, k)), Yes(hit(us, l)),
        hit_shift(ts, k, dx, dy, fx, fy, h))) :
          Yes(aimed(us, P.keep_link(_, l, P.shift_links(r, dx, dy))))
      Y.both(hit(us, l), aimed(us, P.shift_links(r, dx, dy)),
        S.second(Yes(P.link_kept(dx, dy, k)), Yes(hit(us, l)), hit_shift(ts, k, dx, dy, fx, fy, h)),
        aimed_shift(r, ts, dx, dy, fx, fy, Y.and_right(hit(ts, k), aimed(ts, r), e)))

def shifts_neat(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +dx: Nat, +dy: Nat,
  +fx: Yes(P.floor(ts, P.X{}, dx)), +fy: Yes(P.floor(ts, P.Y{}, dy)),
  +gx: Yes(P.floor(us, P.X{}, dx)), +gy: Yes(P.floor(us, P.Y{}, dy)), +e: Yes(neat(ts, us))) ->
    Yes(neat(P.shift_all(ts, dx, dy), P.shift_all(us, dx, dy))):
  match us:
    case Nil{}:
      {==}
    case Game.Tile{+b, +x, +y, +r, +ls} <> +more:
      +c = around(b, x, y, r, ts)
      Y.both(aimed(P.shift_all(c, dx, dy), P.shift_links(ls, dx, dy)),
        neat(P.shift_all(ts, dx, dy), P.shift_all(more, dx, dy)),
        aimed_shift(ls, c, dx, dy,
          P.and_i(Nat.is_le(dx, x), P.floor(ts, P.X{}, dx), P.and_l(Nat.is_le(dx, x), P.floor(more, P.X{}, dx), gx), fx),
          P.and_i(Nat.is_le(dy, y), P.floor(ts, P.Y{}, dy), P.and_l(Nat.is_le(dy, y), P.floor(more, P.Y{}, dy), gy), fy),
          Y.and_left(aimed(c, ls), neat(ts, more), e)),
        shifts_neat(more, ts, dx, dy, fx, fy, P.and_r(Nat.is_le(dx, x), P.floor(more, P.X{}, dx), gx),
          P.and_r(Nat.is_le(dy, y), P.floor(more, P.Y{}, dy), gy), Y.and_right(aimed(c, ls), neat(ts, more), e)))

# Normal layouts
# --------------

law cull_neat:
  for l: Game.Layout
  Yes(neat(P.tiles(cull(l)), P.tiles(cull(l))))

def cull_neat(l):
  match l:
    case Game.Layout{w, h, +ts}:
      trims_neat(ts, ts)

def cull_wired(l: Game.Layout, e: Yes(all_wired(P.tiles(l)))) -> Yes(all_wired(P.tiles(cull(l)))):
  match l:
    case Game.Layout{w, h, +ts}:
      trims_wired(ts, ts, e)

law cull_valid:
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Yes(valid(cull(l)))

def cull_valid(l, e):
  P.and_i(P.placeable(cull(l)), all_wired(P.tiles(cull(l))),
    cull_placeable(l, P.and_l(P.placeable(l), all_wired(P.tiles(l)), e)),
    cull_wired(l, P.and_r(P.placeable(l), all_wired(P.tiles(l)), e)))

def normal_tight(+l: Game.Layout) -> Yes(tight(P.normal(l))):
  +m = P.normal(l)
  +a = Nat.is_eq(P.header(P.X{}, m), P.w(m))
  +b = Nat.is_eq(P.header(P.Y{}, m), P.h(m))
  +c = Nat.is_eq(P.low(P.tiles(m), P.X{}), 0n)
  +d = Nat.is_eq(P.low(P.tiles(m), P.Y{}), 0n)
  P.and_i(a, Bool.and(b, Bool.and(c, d)), A.is_eq_of_eq(P.header(P.X{}, m), P.w(m),
      Equal.sym(Nat, P.w(m), P.header(P.X{}, m), P.normal_header(P.X{}, l))),
    P.and_i(b, Bool.and(c, d), A.is_eq_of_eq(P.header(P.Y{}, m), P.h(m),
        Equal.sym(Nat, P.h(m), P.header(P.Y{}, m), P.normal_header(P.Y{}, l))),
      P.and_i(c, d, A.is_eq_of_eq(P.low(P.tiles(m), P.X{}), 0n, P.normal_low(P.X{}, l)),
        A.is_eq_of_eq(P.low(P.tiles(m), P.Y{}), 0n, P.normal_low(P.Y{}, l)))))

def normal_of(+l: Game.Layout, a: Yes(P.valid(l)), b: Yes(tight(l)), c: Yes(neat(P.tiles(l), P.tiles(l))),
  d: Yes(all_wired(P.tiles(l)))) -> Yes(normal(l)):
  P.and_i(P.valid(l), Bool.and(tight(l), Bool.and(neat(P.tiles(l), P.tiles(l)), all_wired(P.tiles(l)))), a,
    P.and_i(tight(l), Bool.and(neat(P.tiles(l), P.tiles(l)), all_wired(P.tiles(l))), b,
      P.and_i(neat(P.tiles(l), P.tiles(l)), all_wired(P.tiles(l)), c, d)))

# Moving a layout without dead links to the origin.
def moved_normal(+l: Game.Layout, +e: Yes(valid(l)), n: Yes(neat(P.tiles(l), P.tiles(l)))) -> Yes(normal(P.normal(l))):
  +ts = P.tiles(l)
  +dx = P.low(ts, P.X{})
  +dy = P.low(ts, P.Y{})
  normal_of(P.normal(l), P.placeable_normal(l, P.and_l(P.placeable(l), all_wired(ts), e)), normal_tight(l),
    shifts_neat(ts, ts, dx, dy, P.low_floor(ts, P.X{}), P.low_floor(ts, P.Y{}), P.low_floor(ts, P.X{}),
      P.low_floor(ts, P.Y{}), n),
    shifts_wired(ts, dx, dy, P.and_r(P.placeable(l), all_wired(ts), e)))

law is_normal:
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Yes(normal(norm(l)))

def is_normal(l, e):
  moved_normal(cull(l), cull_valid(l, e), cull_neat(l))

def normal_parts(-Q: Type, +l: Game.Layout, +e: Yes(normal(l)),
  use: Yes(P.valid(l)) -> Yes(neat(P.tiles(l), P.tiles(l))) -> Yes(all_wired(P.tiles(l))) -> Q) -> Q:
  +n = neat(P.tiles(l), P.tiles(l))
  +w = all_wired(P.tiles(l))
  +rest = P.and_r(tight(l), Bool.and(n, w), P.and_r(P.valid(l), Bool.and(tight(l), Bool.and(n, w)), e))
  use(P.and_l(P.valid(l), Bool.and(tight(l), Bool.and(n, w)), e), P.and_l(n, w, rest), P.and_r(n, w, rest))

law normal_valid:
  for +l: Game.Layout
  for +e: Yes(normal(l))
  Yes(valid(l))

def normal_valid(l, e):
  normal_parts(Yes(valid(l)), l, e, +v => n => w =>
    P.and_i(P.placeable(l), all_wired(P.tiles(l)), P.valid_placeable(l, v), w))

law keep_valid:
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Yes(valid(norm(l)))

def keep_valid(l, e):
  normal_valid(norm(l), is_normal(l, e))

law keep_w:
  for +l: Game.Layout
  {P.w(norm(l)) == P.w(l) : Nat}

def keep_w(l):
  Equal.trans(Nat, P.w(norm(l)), P.w(cull(l)), P.w(l), P.normal_w(cull(l)), cull_w(l))

law keep_h:
  for +l: Game.Layout
  {P.h(norm(l)) == P.h(l) : Nat}

def keep_h(l):
  Equal.trans(Nat, P.h(norm(l)), P.h(cull(l)), P.h(l), P.normal_h(cull(l)), cull_h(l))

law keep_items:
  for +l: Game.Layout
  {P.items(norm(l)) == P.items(l) : Nat}

def keep_items(l):
  Equal.trans(Nat, P.items(norm(l)), P.items(cull(l)), P.items(l), P.normal_items(cull(l)), cull_items(l))

# A normal layout fits the format
# -------------------------------

def link_at(a: P.Axis, k: Game.Link) -> Nat:
  match k:
    case Game.Link{x, y}:
      P.pick(a, x, y)

def Near(-k: Game.Link) -> Type:
  Yes(Nat.is_le(link_at(P.X{}, k), 128n)) & Yes(Nat.is_le(link_at(P.Y{}, k), 128n))

def inside(+x: Nat, +i: Nat, +s: Nat, e: Yes(P.within(x, i, s)), r: Yes(Nat.is_le(Nat.add(x, s), 128n))) ->
    Yes(Nat.is_le(i, 128n)):
  A.le_trans(i, Nat.add(x, s), 128n, A.lt_le(i, Nat.add(x, s), P.within_hi(x, i, s, e)), r)

def takes_near(t: Game.Tile, k: Game.Link, rx: Yes(Nat.is_le(P.edge(P.X{}, t), 128n)),
  ry: Yes(Nat.is_le(P.edge(P.Y{}, t), 128n)), +e: Yes(takes(t, k))) -> Near(k):
  match t k:
    case Game.Tile{+b, +x, +y, r, ls} Game.Link{+i, +j}:
      +s = Game.size(b)
      +in = P.and_r(draws(b), Bool.and(P.within(x, i, s), P.within(y, j, s)), e)
      (inside(x, i, s, P.and_l(P.within(x, i, s), P.within(y, j, s), in), rx),
        inside(y, j, s, P.and_r(P.within(x, i, s), P.within(y, j, s), in), ry))

def either(-Q: Type, -a: Bool, -b: Bool, e: Yes(a) | Yes(b), f: Yes(a) -> Q, g: Yes(b) -> Q) -> Q:
  match e:
    case Inl{x}:
      f(x)
    case Inr{y}:
      g(y)

def hit_near(ts: +List<Game.Tile>, +k: Game.Link, +rx: Yes(P.roof(ts, P.X{}, 128n)),
  +ry: Yes(P.roof(ts, P.Y{}, 128n)), e: Yes(hit(ts, k))) -> Near(k):
  match ts:
    case Nil{}:
      Empty.absurd(Near(k), A.false_true(e))
    case +t <> +r:
      either(Near(k), takes(t, k), hit(r, k), or_e(takes(t, k), hit(r, k), e),
        +here => takes_near(t, k, P.and_l(Nat.is_le(P.edge(P.X{}, t), 128n), P.roof(r, P.X{}, 128n), rx),
          P.and_l(Nat.is_le(P.edge(P.Y{}, t), 128n), P.roof(r, P.Y{}, 128n), ry), here),
        there => hit_near(r, k, P.and_r(Nat.is_le(P.edge(P.X{}, t), 128n), P.roof(r, P.X{}, 128n), rx),
          P.and_r(Nat.is_le(P.edge(P.Y{}, t), 128n), P.roof(r, P.Y{}, 128n), ry), there))

def le_pred(+p: Nat, +n: Nat, e: Yes(Nat.is_le(1n+p, n))) -> Yes(Nat.is_le(p, n)):
  A.le_trans(p, 1n+p, n, A.le_succ(p), e)

# Offsets between coordinates up to n.
def rel_fits(a: Nat, b: Nat, +n: Nat, +fit: Y.fits(15n, n), +la: Yes(Nat.is_le(a, n)), +lb: Yes(Nat.is_le(b, n))) ->
    Yes(S.short_fits(S.rel(a, b))):
  match a b:
    case 0n +q:
      Y.fits_le(15n, q, n, lb, fit)
    case 1n++p 0n:
      Y.fits_le(15n, p, n, le_pred(p, n, la), fit)
    case 1n++p 1n++q:
      rel_fits(p, q, n, fit, le_pred(p, n, la), le_pred(q, n, lb))

def offset_fits(+x: Nat, +y: Nat, k: Game.Link, lx: Yes(Nat.is_le(x, 128n)), ly: Yes(Nat.is_le(y, 128n)),
  near: Near(k)) -> Yes(S.point_fits(S.offset(x, y, k))):
  match k:
    case Game.Link{+i, +j}:
      (a, b) = near
      Y.both(S.short_fits(S.rel(x, i)), S.short_fits(S.rel(y, j)), rel_fits(x, i, 128n, {==}, lx, a),
        rel_fits(y, j, 128n, {==}, ly, b))

def offsets_fit(ks: +List<Game.Link>, +x: Nat, +y: Nat, +ts: +List<Game.Tile>, +lx: Yes(Nat.is_le(x, 128n)),
  +ly: Yes(Nat.is_le(y, 128n)), +rx: Yes(P.roof(ts, P.X{}, 128n)), +ry: Yes(P.roof(ts, P.Y{}, 128n)),
  +e: Yes(aimed(ts, ks))) -> Yes(S.points_fit(S.offsets(x, y, ks))):
  match ks:
    case Nil{}:
      {==}
    case +k <> +r:
      Y.both(S.point_fits(S.offset(x, y, k)), S.points_fit(S.offsets(x, y, r)),
        offset_fits(x, y, k, lx, ly, hit_near(ts, k, rx, ry, Y.and_left(hit(ts, k), aimed(ts, r), e))),
        offsets_fit(r, x, y, ts, lx, ly, rx, ry, Y.and_right(hit(ts, k), aimed(ts, r), e)))

def none_aims(-x: Nat, -y: Nat, ls: +List<Game.Link>, e: Yes(none(ls))) -> Yes(S.no_links(S.offsets(x, y, ls))):
  match ls:
    case Nil{}:
      {==}
    case k <> r:
      e

def aims_fit(b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>,
  fits: Yes(S.points_fit(S.offsets(x, y, ls))), e: Yes(wired(Game.Tile{b, x, y, r, ls}))) ->
    Yes(S.aims_ok(b, S.offsets(x, y, ls))):
  match b:
    case Game.Node{}:
      Y.both(Y.fit(8n, S.many(Y.Two<Y.Signed>, S.offsets(x, y, ls))), S.points_fit(S.offsets(x, y, ls)),
        %Equal.sym(Nat, S.many(Y.Two<Y.Signed>, S.offsets(x, y, ls)), S.many(Game.Link, ls), offsets_many(x, y, ls)) :
          Yes(Y.fit(8n, _))
        e, fits)
    case Game.Smelter{}:
      none_aims(x, y, ls, e)
    case Game.Conveyor{}:
      none_aims(x, y, ls, e)
    case Game.Titanium{}:
      none_aims(x, y, ls, e)

def corner_le(+x: Nat, +s: Nat, e: Yes(Nat.is_le(Nat.add(x, s), 128n))) -> Yes(Nat.is_le(x, 128n)):
  A.le_trans(x, Nat.add(x, s), 128n, A.le_add_r(x, s), e)

def tiles_fit(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +rx: Yes(P.roof(ts, P.X{}, 128n)),
  +ry: Yes(P.roof(ts, P.Y{}, 128n)), +qx: Yes(P.roof(us, P.X{}, 128n)), +qy: Yes(P.roof(us, P.Y{}, 128n)),
  +n: Yes(neat(ts, us)), +w: Yes(all_wired(us))) -> Yes(S.tiles_within(15n, us)):
  match us:
    case Nil{}:
      {==}
    case Game.Tile{+b, +x, +y, +r, +ls} <> +more:
      +s = Game.size(b)
      +ex = P.and_l(Nat.is_le(Nat.add(x, s), 128n), P.roof(more, P.X{}, 128n), qx)
      +ey = P.and_l(Nat.is_le(Nat.add(y, s), 128n), P.roof(more, P.Y{}, 128n), qy)
      +c = around(b, x, y, r, ts)
      +t = {Game.Tile{b, x, y, r, ls} : Game.Tile}
      +out = S.offsets(x, y, ls)
      Y.both(S.tile_within(15n, t), S.tiles_within(15n, more),
        Y.both(Y.fit(15n, x), Bool.and(Y.fit(15n, y), S.aims_ok(b, out)),
          Y.fits_le(15n, x, 128n, corner_le(x, s, ex), {==}),
          Y.both(Y.fit(15n, y), S.aims_ok(b, out), Y.fits_le(15n, y, 128n, corner_le(y, s, ey), {==}),
            aims_fit(b, x, y, r, ls, offsets_fit(ls, x, y, c, corner_le(x, s, ex), corner_le(y, s, ey),
              P.and_i(Nat.is_le(Nat.add(x, s), 128n), P.roof(ts, P.X{}, 128n), ex, rx),
              P.and_i(Nat.is_le(Nat.add(y, s), 128n), P.roof(ts, P.Y{}, 128n), ey, ry),
              Y.and_left(aimed(c, ls), neat(ts, more), n)), Y.and_left(wired(t), all_wired(more), w)))),
        tiles_fit(more, ts, rx, ry, P.and_r(Nat.is_le(Nat.add(x, s), 128n), P.roof(more, P.X{}, 128n), qx),
          P.and_r(Nat.is_le(Nat.add(y, s), 128n), P.roof(more, P.Y{}, 128n), qy),
          Y.and_right(aimed(c, ls), neat(ts, more), n), Y.and_right(wired(t), all_wired(more), w)))

def square_pos(b: Game.Block) -> Yes(Nat.is_le(1n, Nat.mul(Game.size(b), Game.size(b)))):
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      {==}

def many_area(ts: +List<Game.Tile>) -> Yes(Nat.is_le(S.many(Game.Tile, ts), P.area_sum(ts))):
  match ts:
    case Nil{}:
      {==}
    case Game.Tile{+b, x, y, r, ls} <> +more:
      A.add_le_add(1n, Nat.mul(Game.size(b), Game.size(b)), S.many(Game.Tile, more), P.area_sum(more),
        square_pos(b), many_area(more))

def pow2_add(j: Nat, +k: Nat) -> {Y.pow2(Nat.add(j, k)) == Nat.mul(Y.pow2(j), Y.pow2(k)) : Nat}:
  match j:
    case 0n:
      Equal.sym(Nat, Nat.mul(1n, Y.pow2(k)), Y.pow2(k), A.one_mul(Y.pow2(k)))
    case 1n++p:
      %S.double_add(Y.pow2(p)) : {Nat.double(Y.pow2(Nat.add(p, k))) == Nat.mul(_, Y.pow2(k)) : Nat}
      %Equal.sym(Nat, Y.pow2(Nat.add(p, k)), Nat.mul(Y.pow2(p), Y.pow2(k)), pow2_add(p, k)) :
        {Nat.double(_) == Nat.mul(Nat.add(Y.pow2(p), Y.pow2(p)), Y.pow2(k)) : Nat}
      %S.double_add(Nat.mul(Y.pow2(p), Y.pow2(k))) :
        {_ == Nat.mul(Nat.add(Y.pow2(p), Y.pow2(p)), Y.pow2(k)) : Nat}
      Equal.sym(Nat, Nat.mul(Nat.add(Y.pow2(p), Y.pow2(p)), Y.pow2(k)),
        Nat.add(Nat.mul(Y.pow2(p), Y.pow2(k)), Nat.mul(Y.pow2(p), Y.pow2(k))),
        A.add_mul(Y.pow2(p), Y.pow2(p), Y.pow2(k)))

def upto_pow(+k: Nat, n: Nat, le: Yes(Nat.is_le(n, Y.pow2(k)))) -> Yes(S.upto(k, n)):
  match n:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Bool, Y.fit(k, p), Nat.is_lt(p, Y.pow2(k)), Y.fit_lt(k, p)) : Yes(_)
      A.lt_of_succ_le(p, Y.pow2(k), le)

# The exponents stay variables here: 128 * 128 as a literal overflows the checker.
def upto_box(+j: Nat, +k: Nat, +n: Nat, +a: Nat, +b: Nat, le: Yes(Nat.is_le(n, Nat.mul(a, b))),
  la: Yes(Nat.is_le(a, Y.pow2(j))), lb: Yes(Nat.is_le(b, Y.pow2(k)))) -> Yes(S.upto(Nat.add(j, k), n)):
  upto_pow(Nat.add(j, k), n,
    %Equal.sym(Nat, Y.pow2(Nat.add(j, k)), Nat.mul(Y.pow2(j), Y.pow2(k)), pow2_add(j, k)) :
      Yes(Nat.is_le(n, _))
    A.le_trans(n, Nat.mul(a, b), Nat.mul(Y.pow2(j), Y.pow2(k)), le,
      A.mul_le_mul(a, Y.pow2(j), b, Y.pow2(k), la, lb)))

def few_tiles(+l: Game.Layout, +v: Yes(P.valid(l)), a: Yes(Nat.is_le(P.w(l), 128n)), b: Yes(Nat.is_le(P.h(l), 128n))) ->
    Yes(S.few(S.many(Game.Tile, P.tiles(l)))):
  +n = S.many(Game.Tile, P.tiles(l))
  upto_box(7n, 7n, n, P.w(l), P.h(l),
    A.le_trans(n, P.footprint(l), Nat.mul(P.w(l), P.h(l)), many_area(P.tiles(l)), P.packing(l, v)), a, b)

def side_le(+a: P.Axis, +l: Game.Layout, +v: Yes(P.valid(l))) -> Yes(Nat.is_le(P.header(a, l), 128n)):
  P.header_max(a, l, P.valid_facts(l, v))

def low_roof(+a: P.Axis, +l: Game.Layout, +v: Yes(P.valid(l))) -> Yes(P.roof(P.tiles(l), a, 128n)):
  P.roof_up(P.tiles(l), a, P.header(a, l), 128n, side_le(a, l, v), P.valid_roof(a, l, v))

def span_side(+a: P.Axis, +l: Game.Layout, +v: Yes(P.valid(l))) -> Yes(Nat.is_le(P.span(P.tiles(l), a), 128n)):
  A.le_trans(P.span(P.tiles(l), a), P.header(a, l), 128n, P.span_le_header(a, l, v), side_le(a, l, v))

def range_at(l: Game.Layout, a: Yes(Nat.is_le(P.header(P.X{}, l), 128n)), b: Yes(Nat.is_le(P.header(P.Y{}, l), 128n)),
  c: Yes(S.few(S.many(Game.Tile, P.tiles(l)))), d: Yes(S.tiles_within(15n, P.tiles(l)))) -> Yes(S.in_range(l)):
  match l:
    case Game.Layout{+w, +h, +ts}:
      S.range_of(15n, w, h, ts, a, b, c, d)

law normal_fits:
  for +l: Game.Layout
  for +e: Yes(normal(l))
  Yes(S.in_range(l))

def normal_fits(l, e):
  normal_parts(Yes(S.in_range(l)), l, e, +v => +n => +w =>
    range_at(l, side_le(P.X{}, l, v), side_le(P.Y{}, l, v),
      few_tiles(l, v, span_side(P.X{}, l, v), span_side(P.Y{}, l, v)),
      tiles_fit(P.tiles(l), P.tiles(l), low_roof(P.X{}, l, v), low_roof(P.Y{}, l, v),
        low_roof(P.X{}, l, v), low_roof(P.Y{}, l, v), n, w)))

def normal_separate(+l: Game.Layout, +e: Yes(normal(l))) -> Yes(P.separate(P.tiles(l))):
  normal_parts(Yes(P.separate(P.tiles(l))), l, e, +v => +n => +w => P.valid_separate(l, v))

law norm_fits:
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Yes(fits(norm(l)))

def norm_fits(l, e):
  P.and_i(S.in_range(norm(l)), P.separate(P.tiles(norm(l))),
    normal_fits(norm(l), is_normal(l, e)), normal_separate(norm(l), is_normal(l, e)))

# Price
# -----

def paid(+i: Nat, +w: Nat, +h: Nat, +p: Nat, e: I.covers(i, Nat.mul(Nat.mul(w, h), p))) ->
    Yes(Nat.is_le(i, Nat.mul(p, Nat.mul(w, h)))):
  %A.mul_comm(Nat.mul(w, h), p) : Yes(Nat.is_le(i, _))
  A.le_of_covers(i, Nat.mul(Nat.mul(w, h), p), e)

# Price.price speaks of Place.valid, so go through the normal form.
law per_tile:
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Yes(Nat.is_le(P.items(l), Nat.mul(14n, Nat.mul(P.w(l), P.h(l)))))

def per_tile(l, e):
  %P.normal_items(l) : Yes(Nat.is_le(_, Nat.mul(14n, Nat.mul(P.w(l), P.h(l)))))
  %P.normal_w(l) : Yes(Nat.is_le(P.items(P.normal(l)), Nat.mul(14n, Nat.mul(_, P.h(l)))))
  %P.normal_h(l) : Yes(Nat.is_le(P.items(P.normal(l)), Nat.mul(14n, Nat.mul(P.w(P.normal(l)), _))))
  paid(P.items(P.normal(l)), P.w(P.normal(l)), P.h(P.normal(l)), 14n,
    Price.price(P.normal(l), P.placeable_normal(l, P.and_l(P.placeable(l), all_wired(P.tiles(l)), e))))

# The factory model's part
# ------------------------

# What a model must prove for `norm`, in two halves. `dead`: a layout still runs
# without the links that hit no smelter or node. `moved`: a layout whose links
# all hit still runs with its tight box at the origin and as its header.
law keep_runs:
  for -R: Data
  for -runs: R -> Game.Layout -> Nat -> Type
  for dead: @r:R -> @l:Game.Layout -> @n:Nat -> Yes(valid(l)) -> runs(r, l, n) -> runs(r, cull(l), n)
  for moved: @r:R -> @l:Game.Layout -> @n:Nat -> Yes(valid(l)) -> Yes(neat(P.tiles(l), P.tiles(l))) ->
    runs(r, l, n) -> runs(r, P.normal(l), n)
  for +r: R
  for +l: Game.Layout
  for +n: Nat
  for +e: Yes(valid(l))
  for works: runs(r, l, n)
  runs(r, norm(l), n)

def keep_runs(R, runs, dead, moved, r, l, n, e, works):
  moved(r, cull(l), n, cull_valid(l, e), cull_neat(l), dead(r, l, n, e, works))

# A template's arguments are unfolded before the kernel checks them, and it
# cannot follow every rewrite unfolded in full. A match on the layout stops that.
def round_at(l: Game.Layout, +e: Yes(fits(l))) -> {seen(encode(l)) == Some{l} : Print()}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      seen_round(Game.Layout{w, h, ts}, e)

def is_normal_at(l: Game.Layout, +e: Yes(valid(l))) -> Yes(normal(norm(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      is_normal(Game.Layout{w, h, ts}, e)

def norm_fits_at(l: Game.Layout, +e: Yes(valid(l))) -> Yes(fits(norm(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      norm_fits(Game.Layout{w, h, ts}, e)

def keep_valid_at(l: Game.Layout, +e: Yes(valid(l))) -> Yes(valid(norm(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      keep_valid(Game.Layout{w, h, ts}, e)

def per_tile_at(l: Game.Layout, +e: Yes(valid(l))) -> Yes(Nat.is_le(P.items(l), Nat.mul(14n, Nat.mul(P.w(l), P.h(l))))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      per_tile(Game.Layout{w, h, ts}, e)

# Lift.generate for real files. Only the model, its invariance, the search
# and a first blueprint are left to supply. Rivals are the files that build
# within 128 by 128 tiles; `generate_all` drops that limit.

def keep_w_at(l: Game.Layout) -> {P.w(norm(l)) == P.w(l) : Nat}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      keep_w(Game.Layout{w, h, ts})

def keep_h_at(l: Game.Layout) -> {P.h(norm(l)) == P.h(l) : Nat}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      keep_h(Game.Layout{w, h, ts})

def keep_items_at(l: Game.Layout) -> {P.items(norm(l)) == P.items(l) : Nat}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      keep_items(Game.Layout{w, h, ts})

law generate:
  for ~R: Data
  for ~runs: R -> Game.Layout -> Nat -> Type
  for ~keep: @r:R -> @l:Game.Layout -> @n:Nat -> Yes(valid(l)) -> runs(r, l, n) -> runs(r, norm(l), n)
  for ~search: @r:R -> @a:Nat -> @n:Nat -> @c:Nat ->
    G.decide(Lift.found(Game.Layout, R, l => normal(l), l => valid(l), runs, P.w, P.h, P.items, r, a, n, c))
  for +r: R
  for +area: Nat
  for +count: Nat
  for +cost: Nat
  for positive: Yes(Nat.is_lt(0n, area))
  for start: Lift.possible(Game.Layout, R, l => valid(l), runs, P.w, P.h, P.items, r, area, count, cost)
  Opt.result(R, r, x => Lift.placed(Game.Layout, seen, l => valid(l), x),
    r => x => n => Lift.serves(Game.Layout, R, seen, runs, r, x, n),
    x => Lift.tally(Game.Layout, seen, P.w, 0n, x), x => Lift.tally(Game.Layout, seen, P.h, 0n, x),
    x => Lift.tally(Game.Layout, seen, P.items, 0n, x))

def generate(R, runs, keep, search, r, area, count, cost, positive, start):
  Lift.generate(~Game.Layout, ~R, ~seen, ~encode, ~(+l => fits(l)), ~(l => +ok => round_at(l, ok)),
    ~(+l => valid(l)), ~runs, ~P.w, ~P.h, ~P.items, ~norm, ~(+l => normal(l)),
    ~(l => +ok => is_normal_at(l, ok)), ~(l => +ok => norm_fits_at(l, ok)), ~(l => +ok => keep_valid_at(l, ok)),
    ~keep, ~(l => ok => keep_w_at(l)), ~(l => ok => keep_h_at(l)), ~(l => ok => keep_items_at(l)), ~14n,
    ~(l => +ok => per_tile_at(l, ok)), ~search, r, area, count, cost, positive, start)

# Every file
# ----------

# A print can build a box wider than 128 if its tiles leave the header, and
# Place says nothing of those. They lose to any answer whose span is at most
# 128, so search only the layouts whose span is at most 128 and let the score
# settle the rest. n copies of a print of b tiles span b * n * 1.2^(n-1) tiles.

def Small(n: Nat, l: Game.Layout) -> Data:
  Yes(Nat.is_le(Laws.span(O.area(l), n), 128n))

def small_norm(+n: Nat, +l: Game.Layout, s: Small(n, l)) -> Small(n, norm(l)):
  %Equal.sym(Nat, P.w(norm(l)), P.w(l), keep_w(l)) :
    Yes(Nat.is_le(Laws.span(Nat.mul(_, P.h(norm(l))), n), 128n))
  %Equal.sym(Nat, P.h(norm(l)), P.h(l), keep_h(l)) :
    Yes(Nat.is_le(Laws.span(Nat.mul(P.w(l), _), n), 128n))
  s

def capped(-R: Data, runs: R -> Game.Layout -> Nat -> Type, r: R, +l: Game.Layout, +n: Nat) -> Type:
  Small(n, l) & runs(r, l, n)

def capped_keep(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, +l: Game.Layout, +n: Nat,
    keep: runs(r, l, n) -> runs(r, norm(l), n), works: capped(R, runs, r, l, n)) ->
    capped(R, runs, r, norm(l), n):
  (s, w) = works
  (small_norm(n, l, s), keep(w))

def Made(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, -l: Game.Layout, -a: Nat, -n: Nat,
    -c: Nat) -> Type:
  Lift.made(Game.Layout, R, l => valid(l), runs, P.w, P.h, P.items, r, l, a, n, c)

def cap_made(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, -l: Game.Layout, -a: Nat, +n: Nat,
    -c: Nat, le: Yes(Nat.is_le(Laws.span(a, n), 128n)), m: Made(R, runs, r, l, a, n, c)) ->
    Made(R, r => l => n => capped(R, runs, r, l, n), r, l, a, n, c):
  (pos, ok, works, +same, cost) = m
  (pos, ok, ((%same : Yes(Nat.is_le(Laws.span(_, n), 128n))
    le), works), same, cost)

def uncap_made(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, -l: Game.Layout, -a: Nat, -n: Nat,
    -c: Nat, m: Made(R, r => l => n => capped(R, runs, r, l, n), r, l, a, n, c)) ->
    Made(R, runs, r, l, a, n, c):
  (pos, ok, (s, works), same, cost) = m
  (pos, ok, works, same, cost)

def too_big(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, -l: Game.Layout, +a: Nat, +n: Nat,
    -c: Nat, big: Yes(Nat.is_lt(128n, Laws.span(a, n))),
    m: Made(R, r => l => n => capped(R, runs, r, l, n), r, l, a, n, c)) -> Empty:
  (pos, ok, (s, works), same, cost) = m
  A.false_true(A.lt_le_trans(128n, Laws.span(a, n), 128n, big,
    (%Equal.sym(Nat, a, O.area(l), same) : Yes(Nat.is_le(Laws.span(_, n), 128n))
     s)))

def Found(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, -a: Nat, -n: Nat, -c: Nat) -> Type:
  Lift.found(Game.Layout, R, l => normal(l), l => valid(l), runs, P.w, P.h, P.items, r, a, n, c)

def Capped(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, -a: Nat, -n: Nat, -c: Nat) -> Type:
  Found(R, r => l => n => capped(R, runs, r, l, n), r, a, n, c)

def none_big(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, +a: Nat, +n: Nat, -c: Nat,
    big: Yes(Nat.is_lt(128n, Laws.span(a, n))), e: Capped(R, runs, r, a, n, c)) -> Empty:
  (l, in, m) = e
  too_big(R, runs, r, l, a, n, c, big, m)

def cap_found(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, -a: Nat, +n: Nat, -c: Nat,
    le: Yes(Nat.is_le(Laws.span(a, n), 128n)), e: Found(R, runs, r, a, n, c)) ->
    Capped(R, runs, r, a, n, c):
  (l, in, m) = e
  (l, in, cap_made(R, runs, r, l, a, n, c, le, m))

def uncap_found(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, -a: Nat, -n: Nat, -c: Nat,
    e: Capped(R, runs, r, a, n, c)) -> Found(R, runs, r, a, n, c):
  (l, in, m) = e
  (l, in, uncap_made(R, runs, r, l, a, n, c, m))

def capped_search(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, +a: Nat, +n: Nat, -c: Nat,
    side: Yes(Nat.is_le(Laws.span(a, n), 128n)) | Yes(Nat.is_lt(128n, Laws.span(a, n))),
    answer: G.decide(Found(R, runs, r, a, n, c))) -> G.decide(Capped(R, runs, r, a, n, c)):
  match side:
    case Inr{big}:
      Inr{e => none_big(R, runs, r, a, n, c, big, e)}
    case Inl{le}:
      match answer:
        case Inl{q}:
          Inl{cap_found(R, runs, r, a, n, c, le, q)}
        case Inr{no}:
          Inr{e => no(uncap_found(R, runs, r, a, n, c, e))}

def capped_start(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, -a: Nat, +n: Nat, -c: Nat,
    le: Yes(Nat.is_le(Laws.span(a, n), 128n)),
    e: Lift.possible(Game.Layout, R, l => valid(l), runs, P.w, P.h, P.items, r, a, n, c)) ->
    Lift.possible(Game.Layout, R, l => valid(l), r => l => n => capped(R, runs, r, l, n), P.w, P.h,
      P.items, r, a, n, c):
  (l, m) = e
  (l, cap_made(R, runs, r, l, a, n, c, le, m))

# Scores and spans
# ----------------

# (N / y) * y <= N
def floor_of(+x: Nat, +y: Nat, +q: Nat, +r: Nat,
    dm: {x == Nat.add(Nat.mul(q, y), r) : Nat} & {Nat.is_lt(r, y) == True{} : Bool}) ->
    Yes(Nat.is_le(Nat.mul(q, y), x)):
  (split, low) = dm
  %Equal.sym(Nat, x, Nat.add(Nat.mul(q, y), r), split) : Yes(Nat.is_le(Nat.mul(q, y), _))
  A.le_add_r(Nat.mul(q, y), r)

def floor(+x: Nat, +y: Nat, py: Yes(Nat.is_lt(0n, y))) -> Yes(Nat.is_le(Nat.mul(Nat.div(x, y), y), x)):
  floor_of(x, y, Nat.div(x, y), Nat.mod(x, y), A.div_mod(x, y, py))

# A deployment no worse than another spans at most as many tiles.
def span_le(+a: Nat, +n: Nat, -c: Nat, +b: Nat, +m: Nat, -d: Nat, x: Laws.no_worse(b, m, d, a, n, c)) ->
    Yes(Nat.is_le(Laws.span(b, m), Laws.span(a, n))):
  +q = Laws.span(b, m)
  Laws.le_div(q, Laws.den(n), Laws.num(a, n), Laws.den_pos(n),
    Laws.cancel_le(Nat.mul(q, Laws.den(n)), Laws.num(a, n), Laws.den(m), Laws.den_pos(m),
      (%Laws.swap(q, Laws.den(m), Laws.den(n)) :
        Yes(Nat.is_le(_, Laws.weight(a, n, m)))
       A.le_trans(Nat.mul(Nat.mul(q, Laws.den(m)), Laws.den(n)), Laws.weight(b, m, n),
         Laws.weight(a, n, m),
         A.mul_le_mul_r(Nat.mul(q, Laws.den(m)), Laws.num(b, m), Laws.den(n),
           floor(Laws.num(b, m), Laws.den(m), Laws.den_pos(m))),
         Laws.weight_le(a, n, c, b, m, d, x)))))

def beats_far_or(+a: Nat, +n: Nat, -c: Nat, +b: Nat, +m: Nat, -d: Nat,
    small: Yes(Nat.is_le(Laws.span(a, n), 128n)), far: Yes(Nat.is_lt(128n, Laws.span(b, m))),
    o: Laws.no_worse(a, n, c, b, m, d) | Laws.no_worse(b, m, d, a, n, c)) -> Laws.no_worse(a, n, c, b, m, d):
  match o:
    case Inl{ok}:
      ok
    case Inr{back}:
      Empty.absurd(Laws.no_worse(a, n, c, b, m, d),
        A.lt_not_le(128n, Laws.span(b, m), far,
          A.le_trans(Laws.span(b, m), Laws.span(a, n), 128n, span_le(a, n, c, b, m, d, back), small)))

# A span of at most 128 beats every span above 128, whatever the costs.
def beats_far(+a: Nat, +n: Nat, +c: Nat, +b: Nat, +m: Nat, +d: Nat,
    small: Yes(Nat.is_le(Laws.span(a, n), 128n)), far: Yes(Nat.is_lt(128n, Laws.span(b, m)))) ->
    Laws.no_worse(a, n, c, b, m, d):
  beats_far_or(a, n, c, b, m, d, small, far, Laws.total(a, n, c, b, m, d))

# The file holds at least one block.
def some_block(+l: Game.Layout) -> Bool:
  P.filled(P.tiles(l))

def holds_some(ts: +List<Game.Tile>, e: Yes(P.filled(O.survivors(ts)))) -> Yes(P.filled(ts)):
  match ts:
    case Nil{}:
      e
    case t <> r:
      {==}

def valid_some(l: Game.Layout, +e: Yes(valid(O.built(l)))) -> Yes(some_block(l)):
  match l:
    case Game.Layout{+w, +h, +ts}:
      holds_some(ts, P.and_l(P.filled(O.survivors(ts)),
        Bool.and(Nat.is_le(P.w(O.built(Game.Layout{w, h, ts})), 128n),
          Bool.and(Nat.is_le(P.h(O.built(Game.Layout{w, h, ts})), 128n), P.separate(O.survivors(ts)))),
        P.and_l(P.placeable(O.built(Game.Layout{w, h, ts})), all_wired(O.survivors(ts)), e)))

def legal_some(m: Print(), e: Lift.holds(Game.Layout, l => Yes(valid(l)), laid(m))) ->
    Lift.holds(Game.Layout, l => Yes(some_block(l)), m):
  match m:
    case None{}:
      e
    case Some{+l}:
      valid_some(l, e)

def wide(m: Print()) -> Nat:
  Lift.measure(Game.Layout, P.w, 0n, m)

def tall(m: Print()) -> Nat:
  Lift.measure(Game.Layout, P.h, 0n, m)

def dear(m: Print()) -> Nat:
  Lift.measure(Game.Layout, P.items, 0n, m)

def Full(+m: Print()) -> Data:
  Yes(Nat.is_lt(0n, Nat.mul(wide(m), tall(m))))

def uncap(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, -n: Nat, m: Print(),
    e: Lift.holds(Game.Layout, l => capped(R, runs, r, l, n), m)) ->
    Yes(Nat.is_le(Laws.span(Nat.mul(wide(m), tall(m)), n), 128n)) &
      Lift.holds(Game.Layout, l => runs(r, l, n), m):
  match m:
    case None{}:
      Empty.absurd(Yes(Nat.is_le(Laws.span(0n, n), 128n)) & Empty, e)
    case Some{l}:
      e

# (a, n, c) is the answer and k copies of l the rival, measured as built.
def rival(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, +a: Nat, +n: Nat, +c: Nat, +k: Nat,
    +l: Game.Layout, small: Yes(Nat.is_le(Laws.span(a, n), 128n)), copies: Yes(Nat.is_lt(0n, k)),
    +some: Yes(some_block(l)), links: Yes(all_wired(P.tiles(O.built(l)))), works: runs(r, O.built(l), k),
    best: Yes(valid(O.built(l))) -> capped(R, runs, r, O.built(l), k) ->
      Laws.no_worse(a, n, c, O.area(O.built(l)), k, Nat.mul(k, P.items(O.built(l)))),
    size: Yes(Nat.is_le(Laws.span(O.area(O.built(l)), k), 128n)) |
      Yes(Nat.is_lt(128n, Laws.span(O.area(O.built(l)), k))),
    shape: Yes(P.placeable(O.built(l))) | O.Long(O.built(l))) ->
    Laws.no_worse(a, n, c, O.area(O.built(l)), k, Nat.mul(k, P.items(O.built(l)))):
  match size:
    case Inr{far}:
      beats_far(a, n, c, O.area(O.built(l)), k, Nat.mul(k, P.items(O.built(l))), small, far)
    case Inl{le}:
      match shape:
        case Inl{p}:
          best(P.and_i(P.placeable(O.built(l)), all_wired(P.tiles(O.built(l))), p, links), (le, works))
        case Inr{long}:
          O.long_loses(a, n, c, k, Nat.mul(k, P.items(O.built(l))), O.built(l), small, copies,
            O.built_filled(l, some), long)

def rival_any(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, +a: Nat, +n: Nat, +c: Nat, +k: Nat,
    +l: Game.Layout, small: Yes(Nat.is_le(Laws.span(a, n), 128n)), copies: Yes(Nat.is_lt(0n, k)),
    +some: Yes(some_block(l)), links: Yes(all_wired(P.tiles(O.built(l)))), works: runs(r, O.built(l), k),
    best: Yes(valid(O.built(l))) -> capped(R, runs, r, O.built(l), k) ->
      Laws.no_worse(a, n, c, O.area(O.built(l)), k, Nat.mul(k, P.items(O.built(l))))) ->
    Laws.no_worse(a, n, c, O.area(O.built(l)), k, Nat.mul(k, P.items(O.built(l)))):
  rival(R, runs, r, a, n, c, k, l, small, copies, some, links, works, best,
    A.le_or_gt(Laws.span(O.area(O.built(l)), k), 128n), O.built_cases(l, some))

def judge(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, +a: Nat, +n: Nat, +c: Nat, +k: Nat,
    m: Print(), small: Yes(Nat.is_le(Laws.span(a, n), 128n)), copies: Yes(Nat.is_lt(0n, k)),
    links: Wired(m), legal: Lift.holds(Game.Layout, l => Yes(some_block(l)), m) & Full(laid(m)),
    works: Lift.holds(Game.Layout, l => runs(r, l, k), laid(m)),
    best: (Lift.holds(Game.Layout, l => Yes(valid(l)), laid(m)) & Full(laid(m))) ->
      Lift.holds(Game.Layout, l => capped(R, runs, r, l, k), laid(m)) ->
      Laws.no_worse(a, n, c, Nat.mul(wide(laid(m)), tall(laid(m))), k, Nat.mul(k, dear(laid(m))))) ->
    Laws.no_worse(a, n, c, Nat.mul(wide(laid(m)), tall(laid(m))), k, Nat.mul(k, dear(laid(m)))):
  match m:
    case None{}:
      (some, full) = legal
      Empty.absurd(Laws.no_worse(a, n, c, 0n, k, Nat.mul(k, 0n)), some)
    case Some{+l}:
      (some, full) = legal
      rival_any(R, runs, r, a, n, c, k, l, small, copies, some, built_wired(l, links), works,
        v => w => best((v, full), w))

# The best of the files that are `legal`, each measured as built.
def Best(-R: Data, -r: R, -legal: +List<U32> -> Type, -runs: R -> Game.Layout -> Nat -> Type) -> Type:
  Opt.result(R, r, legal, r => x => n => Lift.serves(Game.Layout, R, seen, runs, r, x, n),
    x => Lift.tally(Game.Layout, seen, P.w, 0n, x), x => Lift.tally(Game.Layout, seen, P.h, 0n, x),
    x => Lift.tally(Game.Layout, seen, P.items, 0n, x))

def Real(-R: Data, -r: R, -runs: R -> Game.Layout -> Nat -> Type) -> Type:
  Best(R, r, x => Lift.placed(Game.Layout, decode, l => some_block(l), x), runs)

# n copies of a tiles costing c in all are no worse than every legal file that
# works.
def Beats(-R: Data, -r: R, -legal: +List<U32> -> Type, -runs: R -> Game.Layout -> Nat -> Type,
    -a: Nat, -n: Nat, -c: Nat) -> Type:
  @y:+List<U32> -> @k:Nat -> Yes(Nat.is_lt(0n, k)) -> (legal(y) & Full(seen(y))) ->
    Lift.serves(Game.Layout, R, seen, runs, r, y, k) ->
    Laws.no_worse(a, n, c, Nat.mul(wide(seen(y)), tall(seen(y))), k, Nat.mul(k, dear(seen(y))))

def widened(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R, +x: +List<U32>, +n: Nat,
    pos: Yes(Nat.is_lt(0n, n)), some: Lift.placed(Game.Layout, decode, l => some_block(l), x),
    full: Full(seen(x)), space: Full(seen(x)),
    parts: Yes(Nat.is_le(Laws.span(Nat.mul(wide(seen(x)), tall(seen(x))), n), 128n)) &
      Lift.serves(Game.Layout, R, seen, runs, r, x, n),
    best: Beats(R, r, x => Lift.placed(Game.Layout, seen, l => valid(l), x),
      r => l => n => capped(R, runs, r, l, n),
      Nat.mul(wide(seen(x)), tall(seen(x))), n, Nat.mul(n, dear(seen(x))))) -> Real(R, r, runs):
  (+small, works) = parts
  (x, n, pos, (some, full), works, space,
    +y => +k => +copies => legal => works_y =>
      judge(R, runs, r, Nat.mul(wide(seen(x)), tall(seen(x))), n, Nat.mul(n, dear(seen(x))), k,
        decode(y), small, copies, opened_wired(Y.read_literal(magic(), y)), legal, works_y,
        t => w => best(y, k, copies, t, w)))

def widen(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R,
    e: Best(R, r, x => Lift.placed(Game.Layout, seen, l => valid(l), x), r => l => n => capped(R, runs, r, l, n))) ->
    Real(R, r, runs):
  (+x, +n, pos, (ok, full), works, space, best) = e
  widened(R, runs, r, x, n, pos, legal_some(decode(x), ok), full, space, uncap(R, runs, r, n, seen(x), works), best)

# The answer beats every file that decodes and holds a block, each judged on
# what it builds. The model owes its facts only for `valid` layouts, but the
# first blueprint must span at most 128. `generate_all` below drops that limit.
law generate_near:
  for ~R: Data
  for ~runs: R -> Game.Layout -> Nat -> Type
  for ~keep: @r:R -> @l:Game.Layout -> @n:Nat -> Yes(valid(l)) -> runs(r, l, n) -> runs(r, norm(l), n)
  for ~search: @r:R -> @a:Nat -> @n:Nat -> @c:Nat ->
    G.decide(Lift.found(Game.Layout, R, l => normal(l), l => valid(l), runs, P.w, P.h, P.items, r, a, n, c))
  for +r: R
  for +area: Nat
  for +count: Nat
  for +cost: Nat
  for positive: Yes(Nat.is_lt(0n, area))
  for small: Yes(Nat.is_le(Laws.span(area, count), 128n))
  for start: Lift.possible(Game.Layout, R, l => valid(l), runs, P.w, P.h, P.items, r, area, count, cost)
  Opt.result(R, r, x => Lift.placed(Game.Layout, decode, l => some_block(l), x),
    r => x => n => Lift.serves(Game.Layout, R, seen, runs, r, x, n),
    x => Lift.tally(Game.Layout, seen, P.w, 0n, x), x => Lift.tally(Game.Layout, seen, P.h, 0n, x),
    x => Lift.tally(Game.Layout, seen, P.items, 0n, x))

def generate_near(R, runs, keep, search, r, area, count, cost, positive, small, start):
  widen(R, runs, r, generate(~R, ~(r => l => n => capped(R, runs, r, l, n)),
    ~(r => +l => +n => ok => works => capped_keep(R, runs, r, l, n, x => keep(r, l, n, ok, x), works)),
    ~(r => +a => +n => c => capped_search(R, runs, r, a, n, c, A.le_or_gt(Laws.span(a, n), 128n),
      search(r, a, n, c))),
    r, area, count, cost, positive, capped_start(R, runs, r, area, count, cost, small, start)))

# The kernel checks a template only where something instantiates it. Nothing
# runs in this smallest model, so the search is empty and no seed exists.
def idle(r: Unit, l: Game.Layout, n: Nat) -> Type:
  Empty

def near_idle_search(-r: Unit, -a: Nat, -n: Nat, -c: Nat, e: Found(Unit, idle, r, a, n, c)) -> Empty:
  (l, in, pos, ok, works, rest) = e
  works

def nothing_near(+area: Nat, +count: Nat, +cost: Nat, positive: Yes(Nat.is_lt(0n, area)),
    small: Yes(Nat.is_le(Laws.span(area, count), 128n)),
    start: Lift.possible(Game.Layout, Unit, l => valid(l), idle, P.w, P.h, P.items, Unit{}, area, count, cost)) ->
    Best(Unit, Unit{}, x => Lift.placed(Game.Layout, decode, l => some_block(l), x), idle):
  generate_near(~Unit, ~idle, ~(r => l => n => ok => works => Empty.absurd(Empty, works)),
    ~(r => a => n => c => Inr{e => near_idle_search(r, a, n, c, e)}), Unit{}, area, count, cost, positive,
    small, start)

# Without the bound on the seed
# =============================
#
# The layouts above fit 128 by 128, and a rival that builds a longer box loses
# only to a seed whose span is at most 128. Here the normal form may be long
# too. Its header is the tight box cut down to 128 per side, which the reader
# accepts, and its tiles sit past the header, as the game allows. The file
# stores each coordinate less 2^15, so a box up to 2^16 per side fits the signed
# shorts of Point2. No file holds more: every tile of a file is a short, so its
# tiles lie within 2^16 of each other (`band`). Every file that decodes and
# holds a block therefore builds a `wvalid` layout, and `generate_all` needs no
# bound.

# Big constants
# -------------
#
# Nothing here names 2^15 or 2^16 as a number: the checker would expand it in
# unary. Bounds are Y.fit tests, which halve, and the file's shift is computed
# from the layout.

# Signed arithmetic
# -----------------

def cancel_r(+a: Nat, +b: Nat, +c: Nat, e: {Nat.add(a, c) == Nat.add(b, c) : Nat}) -> {a == b : Nat}:
  A.add_cancel_l(c, a, b,
    Equal.trans(Nat, Nat.add(c, a), Nat.add(a, c), Nat.add(c, b), A.add_comm(c, a),
      Equal.trans(Nat, Nat.add(a, c), Nat.add(b, c), Nat.add(c, b), e, A.add_comm(b, c))))

def neg_rel_le(d: Nat, +x: Nat) -> Yes(Nat.is_le(S.neg(S.rel(d, x)), d)):
  match d:
    case 0n:
      {==}
    case 1n++p:
      match x:
        case 0n:
          A.le_refl(p)
        case 1n++q:
          A.le_trans(S.neg(S.rel(p, q)), p, 1n+p, neg_rel_le(p, q), A.le_succ(p))

def neg_rel_zero(d: Nat) -> {d == S.neg(S.rel(d, 0n)) : Nat}:
  match d:
    case 0n:
      {==}
    case 1n+p:
      {==}

# Sliding back by d undoes rel(d, x).
def slide_rel(+d: Nat, +x: Nat) -> {x == S.slide(d, S.rel(d, x)) : Nat}:
  +s = S.rel(d, x)
  Equal.sym(Nat, S.slide(d, s), x, cancel_r(S.slide(d, s), x, S.neg(s),
    Equal.trans(Nat, Nat.add(S.slide(d, s), S.neg(s)), Nat.add(d, S.pos(s)), Nat.add(x, S.neg(s)),
      S.slide_value(d, s, neg_rel_le(d, x)),
      Equal.trans(Nat, Nat.add(d, S.pos(s)), Nat.add(S.pos(s), d), Nat.add(x, S.neg(s)),
        A.add_comm(d, S.pos(s)), S.rel_value(d, x)))))

# (p1 + p2) + d = u + (n1 + n2), from p1 + d = x + n1 and p2 + x = u + n2.
def plus_sum(+p1: Nat, +n1: Nat, +p2: Nat, +n2: Nat, +d: Nat, +x: Nat, +u: Nat,
    e1: {Nat.add(p1, d) == Nat.add(x, n1) : Nat}, e2: {Nat.add(p2, x) == Nat.add(u, n2) : Nat}) ->
    {Nat.add(Nat.add(p1, p2), d) == Nat.add(u, Nat.add(n1, n2)) : Nat}:
  %A.add_comm(p2, p1) : {Nat.add(_, d) == Nat.add(u, Nat.add(n1, n2)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(p2, p1), d), Nat.add(p2, Nat.add(p1, d)), A.add_assoc(p2, p1, d)) :
    {_ == Nat.add(u, Nat.add(n1, n2)) : Nat}
  %Equal.sym(Nat, Nat.add(p1, d), Nat.add(x, n1), e1) : {Nat.add(p2, _) == Nat.add(u, Nat.add(n1, n2)) : Nat}
  %A.add_assoc(p2, x, n1) : {_ == Nat.add(u, Nat.add(n1, n2)) : Nat}
  %Equal.sym(Nat, Nat.add(p2, x), Nat.add(u, n2), e2) : {Nat.add(_, n1) == Nat.add(u, Nat.add(n1, n2)) : Nat}
  %A.add_comm(n2, n1) : {Nat.add(Nat.add(u, n2), n1) == Nat.add(u, _) : Nat}
  A.add_assoc(u, n2, n1)

# (x - d) + (u - x) = u - d
def plus_rels(+d: Nat, +x: Nat, +u: Nat) -> {S.rel(d, u) == S.plus(S.rel(d, x), S.rel(x, u)) : Y.Signed}:
  +s = S.rel(d, x)
  +t = S.rel(x, u)
  Equal.sym(Y.Signed, S.plus(s, t), S.rel(d, u),
    S.rel_cross(Nat.add(S.neg(s), S.neg(t)), Nat.add(S.pos(s), S.pos(t)), d, u,
      plus_sum(S.pos(s), S.neg(s), S.pos(t), S.neg(t), d, x, u, S.rel_value(d, x), S.rel_value(x, u))))

# a + c < b + c gives a < b.
def lt_cancel_by(+a: Nat, +b: Nat, +c: Nat, o: Yes(Nat.is_lt(a, b)) | Yes(Nat.is_le(b, a)),
    e: Yes(Nat.is_lt(Nat.add(a, c), Nat.add(b, c)))) -> Yes(Nat.is_lt(a, b)):
  match o:
    case Inl{lt}:
      lt
    case Inr{ge}:
      Empty.absurd(Yes(Nat.is_lt(a, b)),
        A.lt_not_le(Nat.add(a, c), Nat.add(b, c), e, A.add_le_add_r(b, a, c, ge)))

def lt_cancel_r(+a: Nat, +b: Nat, +c: Nat, e: Yes(Nat.is_lt(Nat.add(a, c), Nat.add(b, c)))) ->
    Yes(Nat.is_lt(a, b)):
  lt_cancel_by(a, b, c, A.lt_or_ge(a, b), e)

def rel_self(x: Nat) -> {Y.Plus{0n} == S.rel(x, x) : Y.Signed}:
  match x:
    case 0n:
      {==}
    case 1n+p:
      rel_self(p)

def le_cancel_by(+a: Nat, +b: Nat, +c: Nat, o: Yes(Nat.is_le(a, b)) | Yes(Nat.is_lt(b, a)),
    e: Yes(Nat.is_le(Nat.add(a, c), Nat.add(b, c)))) -> Yes(Nat.is_le(a, b)):
  match o:
    case Inl{le}:
      le
    case Inr{gt}:
      Empty.absurd(Yes(Nat.is_le(a, b)),
        A.lt_not_le(Nat.add(b, c), Nat.add(a, c), A.add_lt_add_r(b, a, c, gt), e))

def le_cancel_r(+a: Nat, +b: Nat, +c: Nat, e: Yes(Nat.is_le(Nat.add(a, c), Nat.add(b, c)))) ->
    Yes(Nat.is_le(a, b)):
  le_cancel_by(a, b, c, A.le_or_gt(a, b), e)

# Halves
# ------

# floor(m / 2) + ceil(m / 2) = m
def half_sum(m: Nat) -> {Nat.add(Y.half(m), Y.half(1n+m)) == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      match p:
        case 0n:
          {==}
        case 1n++q:
          %Equal.sym(Nat, Nat.add(Y.half(q), 1n+Y.half(1n+q)), 1n+Nat.add(Y.half(q), Y.half(1n+q)),
            A.add_succ(Y.half(q), Y.half(1n+q))) : {1n+_ == 2n+q : Nat}
          Equal.cong(Nat, Nat, z => 2n+z, Nat.add(Y.half(q), Y.half(1n+q)), q, half_sum(q))

def half_succ(m: Nat) -> Yes(Nat.is_le(Y.half(1n+m), 1n+Y.half(m))):
  match m:
    case 0n:
      {==}
    case 1n+p:
      match p:
        case 0n:
          {==}
        case 1n+q:
          half_succ(q)

# The file's coordinates
# ----------------------

# With c = ceil(m / 2), every x <= m less c is a short when m < 2^16.
def short_at(s: Y.Signed, +m: Nat, +x: Nat,
    e: {Nat.add(S.pos(s), Y.half(1n+m)) == Nat.add(x, S.neg(s)) : Nat},
    le: Yes(Nat.is_le(x, m)), ok: Yes(Y.fit(16n, m))) -> Yes(S.short_fits(s)):
  match s:
    case Y.Plus{+n}:
      Y.fits_le(15n, n, Y.half(m),
        le_cancel_r(n, Y.half(m), Y.half(1n+m),
          %Equal.sym(Nat, Nat.add(Y.half(m), Y.half(1n+m)), m, half_sum(m)) :
            Yes(Nat.is_le(Nat.add(n, Y.half(1n+m)), _))
          %Equal.sym(Nat, Nat.add(n, Y.half(1n+m)), x,
            Equal.trans(Nat, Nat.add(n, Y.half(1n+m)), Nat.add(x, 0n), x, e, A.add_zero(x))) :
            Yes(Nat.is_le(_, m))
          le),
        ok)
    case Y.Minus{+n}:
      Y.fits_le(15n, n, Y.half(m),
        A.le_trans(1n+n, Y.half(1n+m), 1n+Y.half(m),
          %Equal.sym(Nat, Y.half(1n+m), Nat.add(x, 1n+n), e) : Yes(Nat.is_le(1n+n, _))
          A.le_add_l(x, 1n+n),
          half_succ(m)),
        ok)

def short_mid(+m: Nat, +x: Nat, le: Yes(Nat.is_le(x, m)), ok: Yes(Y.fit(16n, m))) ->
    Yes(S.short_fits(S.rel(Y.half(1n+m), x))):
  short_at(S.rel(Y.half(1n+m), x), m, x, S.rel_value(Y.half(1n+m), x), le, ok)

# Tiles and their bounds
# ----------------------

# The last start of a tile on axis a; 0 for none.
def top(ts: +List<Game.Tile>, +a: P.Axis) -> Nat:
  match ts:
    case Nil{}:
      0n
    case +t <> us:
      Nat.max(P.pos(a, t), top(us, a))

# Every tile starts at m or earlier.
def atmost(ts: +List<Game.Tile>, +a: P.Axis, +m: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> us:
      Bool.and(Nat.is_le(P.pos(a, t), m), atmost(us, a, m))

# Every tile starts within 2^16 of the origin.
def fits16(ts: +List<Game.Tile>, +a: P.Axis) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> us:
      Bool.and(Y.fit(16n, P.pos(a, t)), fits16(us, a))

# Every tile starts within 2^16 of b.
def near(ts: +List<Game.Tile>, +a: P.Axis, +b: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> us:
      Bool.and(Y.fit(16n, Nat.sub(P.pos(a, t), b)), near(us, a, b))

# The links of a tile as a file holds them: Msch.wired, and each a short away.
def aims(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{b, +x, +y, r, ls}:
      S.aims_ok(b, S.offsets(x, y, ls))

def all_aims(ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case t <> us:
      Bool.and(aims(t), all_aims(us))

def atmost_up(ts: +List<Game.Tile>, +a: P.Axis, +m: Nat, +n: Nat, +le: Yes(Nat.is_le(m, n)),
    +e: Yes(atmost(ts, a, m))) -> Yes(atmost(ts, a, n)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      Y.both(Nat.is_le(P.pos(a, t), n), atmost(us, a, n),
        A.le_trans(P.pos(a, t), m, n, Y.and_left(Nat.is_le(P.pos(a, t), m), atmost(us, a, m), e), le),
        atmost_up(us, a, m, n, le, Y.and_right(Nat.is_le(P.pos(a, t), m), atmost(us, a, m), e)))

def top_atmost(ts: +List<Game.Tile>, +a: P.Axis) -> Yes(atmost(ts, a, top(ts, a))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      Y.both(Nat.is_le(P.pos(a, t), top(t <> us, a)), atmost(us, a, top(t <> us, a)),
        P.max_ge_l(P.pos(a, t), top(us, a)),
        atmost_up(us, a, top(us, a), Nat.max(P.pos(a, t), top(us, a)), P.max_ge_r(P.pos(a, t), top(us, a)),
          top_atmost(us, a)))

def fit_max(+k: Nat, +a: Nat, +b: Nat, c: {Nat.max(a, b) == a : Nat} | {Nat.max(a, b) == b : Nat},
    x: Yes(Y.fit(k, a)), y: Yes(Y.fit(k, b))) -> Yes(Y.fit(k, Nat.max(a, b))):
  match c:
    case Inl{e}:
      %Equal.sym(Nat, Nat.max(a, b), a, e) : Yes(Y.fit(k, _))
      x
    case Inr{e}:
      %Equal.sym(Nat, Nat.max(a, b), b, e) : Yes(Y.fit(k, _))
      y

def top_fits(ts: +List<Game.Tile>, +a: P.Axis, +e: Yes(fits16(ts, a))) -> Yes(Y.fit(16n, top(ts, a))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      fit_max(16n, P.pos(a, t), top(us, a), P.max_is(P.pos(a, t), top(us, a)),
        Y.and_left(Y.fit(16n, P.pos(a, t)), fits16(us, a), e),
        top_fits(us, a, Y.and_right(Y.fit(16n, P.pos(a, t)), fits16(us, a), e)))

# The encoding
# ------------

# Half of the last start, rounded up: the file stores each coordinate less it.
def mid(+ts: +List<Game.Tile>, +a: P.Axis) -> Nat:
  Y.half(1n+top(ts, a))

def wmark(+mx: Nat, +my: Nat, t: Game.Tile) -> S.Mark:
  match t:
    case Game.Tile{b, +x, +y, r, ls}:
      S.Mark{b, Y.Two{S.rel(mx, x), S.rel(my, y)}, r, S.offsets(x, y, ls)}

def wmarks(+mx: Nat, +my: Nat, ts: +List<Game.Tile>) -> +List<S.Mark>:
  match ts:
    case Nil{}:
      Nil{}
    case t <> more:
      wmark(mx, my, t) <> wmarks(mx, my, more)

def wprint(l: Game.Layout) -> S.Print:
  match l:
    case Game.Layout{w, h, +ts}:
      S.Print{w, h, wmarks(mid(ts, P.X{}), mid(ts, P.Y{}), ts)}

# Like Msch.encode, with the coordinates of wprint.
def wencode(l: Game.Layout) -> +List<U32>:
  Y.cat(magic(), 1 <> Z.stored(S.write_print(wprint(l))))

# The layouts wencode writes back exactly: the header within 128, every tile
# within 2^16 of the origin and some at 0 on each axis, links as in a file, no
# overlap.
def wfits(+l: Game.Layout) -> Bool:
  match l:
    case Game.Layout{+w, +h, +ts}:
      Bool.and(Nat.is_le(w, 128n), Bool.and(Nat.is_le(h, 128n), Bool.and(S.few(S.many(Game.Tile, ts)),
      Bool.and(all_aims(ts), Bool.and(fits16(ts, P.X{}), Bool.and(fits16(ts, P.Y{}),
      Bool.and(P.filled(ts), Bool.and(Nat.is_eq(P.low(ts, P.X{}), 0n), Bool.and(Nat.is_eq(P.low(ts, P.Y{}), 0n),
        P.separate(ts))))))))))

# The marks are in range
# ----------------------

def wmarks_many(+mx: Nat, +my: Nat, ts: +List<Game.Tile>) ->
    {S.many(S.Mark, wmarks(mx, my, ts)) == S.many(Game.Tile, ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case t <> +more:
      A.succ_cong(S.many(S.Mark, wmarks(mx, my, more)), S.many(Game.Tile, more), wmarks_many(mx, my, more))

def wmarks_ok(us: +List<Game.Tile>, +mx: Nat, +my: Nat, +ax: Yes(atmost(us, P.X{}, mx)),
    +ay: Yes(atmost(us, P.Y{}, my)), +fx: Yes(Y.fit(16n, mx)), +fy: Yes(Y.fit(16n, my)),
    +am: Yes(all_aims(us))) ->
    Yes(S.marks_ok(wmarks(Y.half(1n+mx), Y.half(1n+my), us))):
  match us:
    case Nil{}:
      {==}
    case Game.Tile{+b, +x, +y, +r, +ls} <> +more:
      +cx = Y.half(1n+mx)
      +cy = Y.half(1n+my)
      +o = S.offsets(x, y, ls)
      Y.both(S.mark_ok(S.Mark{b, Y.Two{S.rel(cx, x), S.rel(cy, y)}, r, o}), S.marks_ok(wmarks(cx, cy, more)),
        Y.both(S.point_fits(Y.Two{S.rel(cx, x), S.rel(cy, y)}), S.aims_ok(b, o),
          Y.both(S.short_fits(S.rel(cx, x)), S.short_fits(S.rel(cy, y)),
            short_mid(mx, x, Y.and_left(Nat.is_le(x, mx), atmost(more, P.X{}, mx), ax), fx),
            short_mid(my, y, Y.and_left(Nat.is_le(y, my), atmost(more, P.Y{}, my), ay), fy)),
          Y.and_left(S.aims_ok(b, o), all_aims(more), am)),
        wmarks_ok(more, mx, my, Y.and_right(Nat.is_le(x, mx), atmost(more, P.X{}, mx), ax),
          Y.and_right(Nat.is_le(y, my), atmost(more, P.Y{}, my), ay), fx, fy,
          Y.and_right(S.aims_ok(b, o), all_aims(more), am)))

# Settling finds the shift again
# ------------------------------

def links_clear_x(+m: Nat, +ay: Y.Signed, +x: Nat, +y: Nat, ls: +List<Game.Link>) ->
    Yes(S.links_clear(S.X{}, m, Y.Two{S.rel(m, x), ay}, S.offsets(x, y, ls))):
  match ls:
    case Nil{}:
      {==}
    case Game.Link{+u, +v} <> +t:
      +rest = S.links_clear(S.X{}, m, Y.Two{S.rel(m, x), ay}, S.offsets(x, y, t))
      %plus_rels(m, x, u) : Yes(Bool.and(Nat.is_le(S.neg(_), m), rest))
      Y.both(Nat.is_le(S.neg(S.rel(m, u)), m), rest, neg_rel_le(m, u), links_clear_x(m, ay, x, y, t))

def links_clear_y(+m: Nat, +ax: Y.Signed, +x: Nat, +y: Nat, ls: +List<Game.Link>) ->
    Yes(S.links_clear(S.Y{}, m, Y.Two{ax, S.rel(m, y)}, S.offsets(x, y, ls))):
  match ls:
    case Nil{}:
      {==}
    case Game.Link{+u, +v} <> +t:
      +rest = S.links_clear(S.Y{}, m, Y.Two{ax, S.rel(m, y)}, S.offsets(x, y, t))
      %plus_rels(m, y, v) : Yes(Bool.and(Nat.is_le(S.neg(_), m), rest))
      Y.both(Nat.is_le(S.neg(S.rel(m, v)), m), rest, neg_rel_le(m, v), links_clear_y(m, ax, x, y, t))

def clear_x(+mx: Nat, +my: Nat, ts: +List<Game.Tile>) -> Yes(S.clear(S.X{}, mx, wmarks(mx, my, ts))):
  match ts:
    case Nil{}:
      {==}
    case Game.Tile{+b, +x, +y, +r, +ls} <> +more:
      +at = {Y.Two{S.rel(mx, x), S.rel(my, y)} : Y.Two<Y.Signed>}
      +links = S.links_clear(S.X{}, mx, at, S.offsets(x, y, ls))
      Y.both(Bool.and(Nat.is_le(S.neg(S.rel(mx, x)), mx), links), S.clear(S.X{}, mx, wmarks(mx, my, more)),
        Y.both(Nat.is_le(S.neg(S.rel(mx, x)), mx), links, neg_rel_le(mx, x),
          links_clear_x(mx, S.rel(my, y), x, y, ls)),
        clear_x(mx, my, more))

def clear_y(+mx: Nat, +my: Nat, ts: +List<Game.Tile>) -> Yes(S.clear(S.Y{}, my, wmarks(mx, my, ts))):
  match ts:
    case Nil{}:
      {==}
    case Game.Tile{+b, +x, +y, +r, +ls} <> +more:
      +at = {Y.Two{S.rel(mx, x), S.rel(my, y)} : Y.Two<Y.Signed>}
      +links = S.links_clear(S.Y{}, my, at, S.offsets(x, y, ls))
      Y.both(Bool.and(Nat.is_le(S.neg(S.rel(my, y)), my), links), S.clear(S.Y{}, my, wmarks(mx, my, more)),
        Y.both(Nat.is_le(S.neg(S.rel(my, y)), my), links, neg_rel_le(my, y),
          links_clear_y(my, S.rel(mx, x), x, y, ls)),
        clear_y(mx, my, more))

def depth_has(+a: S.Axis, +mx: Nat, +my: Nat, ts: +List<Game.Tile>, +t: Game.Tile, h: P.Has(t, ts)) ->
    Yes(Nat.is_le(S.mark_depth(a, wmark(mx, my, t)), S.depth(a, wmarks(mx, my, ts)))):
  match ts:
    case Nil{}:
      match h:
    case +u <> +us:
      match h:
        case Inl{e}:
          +rest = S.depth(a, wmarks(mx, my, us))
          %Equal.sym(Game.Tile, t, u, e) : Yes(Nat.is_le(S.mark_depth(a, wmark(mx, my, _)), Nat.max(S.mark_depth(a, wmark(mx, my, u)), rest)))
          S.le_max_l(S.mark_depth(a, wmark(mx, my, u)), rest)
        case Inr{n}:
          +rest = S.depth(a, wmarks(mx, my, us))
          A.le_trans(S.mark_depth(a, wmark(mx, my, t)), rest, Nat.max(S.mark_depth(a, wmark(mx, my, u)), rest),
            depth_has(a, mx, my, us, t, n), S.le_max_r(S.mark_depth(a, wmark(mx, my, u)), rest))

def mark_neg_x(+mx: Nat, +my: Nat, t: Game.Tile) ->
    Yes(Nat.is_le(S.neg(S.rel(mx, P.pos(P.X{}, t))), S.mark_depth(S.X{}, wmark(mx, my, t)))):
  match t:
    case Game.Tile{b, +x, +y, r, +ls}:
      S.le_max_l(S.neg(S.rel(mx, x)),
        S.links_depth(S.X{}, Y.Two{S.rel(mx, x), S.rel(my, y)}, S.offsets(x, y, ls)))

def mark_neg_y(+mx: Nat, +my: Nat, t: Game.Tile) ->
    Yes(Nat.is_le(S.neg(S.rel(my, P.pos(P.Y{}, t))), S.mark_depth(S.Y{}, wmark(mx, my, t)))):
  match t:
    case Game.Tile{b, +x, +y, r, +ls}:
      S.le_max_l(S.neg(S.rel(my, y)),
        S.links_depth(S.Y{}, Y.Two{S.rel(mx, x), S.rel(my, y)}, S.offsets(x, y, ls)))

# A tile at 0 sets the depth to the whole shift.
def depth_x_at(+mx: Nat, +my: Nat, +ts: +List<Game.Tile>, lt: P.LowTouch(ts, P.X{}, P.low(ts, P.X{})),
    z: {P.low(ts, P.X{}) == 0n : Nat}) -> {mx == S.depth(S.X{}, wmarks(mx, my, ts)) : Nat}:
  (+t, (h, e)) = lt
  +d = S.depth(S.X{}, wmarks(mx, my, ts))
  +md = S.mark_depth(S.X{}, wmark(mx, my, t))
  A.le_antisym(mx, d,
    A.le_trans(mx, md, d,
      %Equal.sym(Nat, mx, S.neg(S.rel(mx, 0n)), neg_rel_zero(mx)) : Yes(Nat.is_le(_, md))
      %Equal.trans(Nat, P.pos(P.X{}, t), P.low(ts, P.X{}), 0n, e, z) : Yes(Nat.is_le(S.neg(S.rel(mx, _)), md))
      mark_neg_x(mx, my, t),
      depth_has(S.X{}, mx, my, ts, t, h)),
    S.depth_least(S.X{}, mx, wmarks(mx, my, ts), clear_x(mx, my, ts)))

def depth_x(+mx: Nat, +my: Nat, +ts: +List<Game.Tile>, f: Yes(P.filled(ts)),
    z: {P.low(ts, P.X{}) == 0n : Nat}) -> {mx == S.depth(S.X{}, wmarks(mx, my, ts)) : Nat}:
  depth_x_at(mx, my, ts, P.low_touch(ts, P.X{}, f), z)

def depth_y_at(+mx: Nat, +my: Nat, +ts: +List<Game.Tile>, lt: P.LowTouch(ts, P.Y{}, P.low(ts, P.Y{})),
    z: {P.low(ts, P.Y{}) == 0n : Nat}) -> {my == S.depth(S.Y{}, wmarks(mx, my, ts)) : Nat}:
  (+t, (h, e)) = lt
  +d = S.depth(S.Y{}, wmarks(mx, my, ts))
  +md = S.mark_depth(S.Y{}, wmark(mx, my, t))
  A.le_antisym(my, d,
    A.le_trans(my, md, d,
      %Equal.sym(Nat, my, S.neg(S.rel(my, 0n)), neg_rel_zero(my)) : Yes(Nat.is_le(_, md))
      %Equal.trans(Nat, P.pos(P.Y{}, t), P.low(ts, P.Y{}), 0n, e, z) : Yes(Nat.is_le(S.neg(S.rel(my, _)), md))
      mark_neg_y(mx, my, t),
      depth_has(S.Y{}, mx, my, ts, t, h)),
    S.depth_least(S.Y{}, my, wmarks(mx, my, ts), clear_y(mx, my, ts)))

def depth_y(+mx: Nat, +my: Nat, +ts: +List<Game.Tile>, f: Yes(P.filled(ts)),
    z: {P.low(ts, P.Y{}) == 0n : Nat}) -> {my == S.depth(S.Y{}, wmarks(mx, my, ts)) : Nat}:
  depth_y_at(mx, my, ts, P.low_touch(ts, P.Y{}, f), z)

def links_back(+mx: Nat, +my: Nat, +x: Nat, +y: Nat, ls: +List<Game.Link>) ->
    {S.settle_links(mx, my, Y.Two{S.rel(mx, x), S.rel(my, y)}, S.offsets(x, y, ls)) == ls : +List<Game.Link>}:
  match ls:
    case Nil{}:
      {==}
    case Game.Link{+u, +v} <> +t:
      +at = {Y.Two{S.rel(mx, x), S.rel(my, y)} : Y.Two<Y.Signed>}
      +tail = S.settle_links(mx, my, at, S.offsets(x, y, t))
      %plus_rels(mx, x, u) :
        {Game.Link{S.slide(mx, _), S.slide(my, S.plus(S.rel(my, y), S.rel(y, v)))} <> tail ==
          Game.Link{u, v} <> t : +List<Game.Link>}
      %plus_rels(my, y, v) :
        {Game.Link{S.slide(mx, S.rel(mx, u)), S.slide(my, _)} <> tail == Game.Link{u, v} <> t : +List<Game.Link>}
      %slide_rel(mx, u) : {Game.Link{_, S.slide(my, S.rel(my, v))} <> tail == Game.Link{u, v} <> t : +List<Game.Link>}
      %slide_rel(my, v) : {Game.Link{u, _} <> tail == Game.Link{u, v} <> t : +List<Game.Link>}
      Equal.cong(+List<Game.Link>, +List<Game.Link>, k => Game.Link{u, v} <> k, tail, t, links_back(mx, my, x, y, t))

def tile_back(+mx: Nat, +my: Nat, t: Game.Tile) -> {S.settle_mark(mx, my, wmark(mx, my, t)) == t : Game.Tile}:
  match t:
    case Game.Tile{+b, +x, +y, +r, +ls}:
      +at = {Y.Two{S.rel(mx, x), S.rel(my, y)} : Y.Two<Y.Signed>}
      +k = S.settle_links(mx, my, at, S.offsets(x, y, ls))
      %slide_rel(mx, x) : {Game.Tile{b, _, S.slide(my, S.rel(my, y)), r, k} == Game.Tile{b, x, y, r, ls} : Game.Tile}
      %slide_rel(my, y) : {Game.Tile{b, x, _, r, k} == Game.Tile{b, x, y, r, ls} : Game.Tile}
      Equal.cong(+List<Game.Link>, Game.Tile, z => Game.Tile{b, x, y, r, z}, k, ls, links_back(mx, my, x, y, ls))

def tiles_back(+mx: Nat, +my: Nat, ts: +List<Game.Tile>) ->
    {S.settle_marks(mx, my, wmarks(mx, my, ts)) == ts : +List<Game.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +more:
      %Equal.sym(Game.Tile, S.settle_mark(mx, my, wmark(mx, my, t)), t, tile_back(mx, my, t)) :
        {_ <> S.settle_marks(mx, my, wmarks(mx, my, more)) == t <> more : +List<Game.Tile>}
      Equal.cong(+List<Game.Tile>, +List<Game.Tile>, k => t <> k, S.settle_marks(mx, my, wmarks(mx, my, more)), more,
        tiles_back(mx, my, more))

def settle_back(+w: Nat, +h: Nat, +mx: Nat, +my: Nat, +ts: +List<Game.Tile>, +f: Yes(P.filled(ts)),
    zx: {P.low(ts, P.X{}) == 0n : Nat}, zy: {P.low(ts, P.Y{}) == 0n : Nat}) ->
    {S.settle(S.Print{w, h, wmarks(mx, my, ts)}) == Game.Layout{w, h, ts} : Game.Layout}:
  +ms = wmarks(mx, my, ts)
  %depth_x(mx, my, ts, f, zx) :
    {Game.Layout{w, h, S.settle_marks(_, S.depth(S.Y{}, ms), ms)} == Game.Layout{w, h, ts} : Game.Layout}
  %depth_y(mx, my, ts, f, zy) : {Game.Layout{w, h, S.settle_marks(mx, _, ms)} == Game.Layout{w, h, ts} : Game.Layout}
  Equal.cong(+List<Game.Tile>, Game.Layout, k => Game.Layout{w, h, k}, S.settle_marks(mx, my, ms), ts,
    tiles_back(mx, my, ts))

# Conjunctions
# ------------

def unpack4(+b1: Bool, +b2: Bool, +b3: Bool, -b4: Bool,
    +e: Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, b4))))) ->
    Yes(b1) & (Yes(b2) & (Yes(b3) & Yes(b4))):
  P.conj(b1, Bool.and(b2, Bool.and(b3, b4)),
    Yes(b2) & (Yes(b3) & Yes(b4)), e, +e1 =>
  P.conj(b2, Bool.and(b3, b4),
    Yes(b3) & Yes(b4), e1, +e2 =>
  P.conj(b3, b4, Yes(b4), e2, z => z)))

def pack4(b1: Bool, b2: Bool, b3: Bool, -b4: Bool,
    e: Yes(b1) & (Yes(b2) & (Yes(b3) & Yes(b4)))) ->
    Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, b4)))):
  (x1, x2, x3, x4) = e
  P.and_i(b1, Bool.and(b2, Bool.and(b3, b4)), x1,
    P.and_i(b2, Bool.and(b3, b4), x2,
    P.and_i(b3, b4, x3,
    x4)))

def unpack7(+b1: Bool, +b2: Bool, +b3: Bool, +b4: Bool, +b5: Bool, +b6: Bool, -b7: Bool,
    +e: Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7)))))))) ->
    Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & Yes(b7)))))):
  P.conj(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7))))),
    Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & Yes(b7))))), e, +e1 =>
  P.conj(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7)))),
    Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & Yes(b7)))), e1, +e2 =>
  P.conj(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7))),
    Yes(b4) & (Yes(b5) & (Yes(b6) & Yes(b7))), e2, +e3 =>
  P.conj(b4, Bool.and(b5, Bool.and(b6, b7)),
    Yes(b5) & (Yes(b6) & Yes(b7)), e3, +e4 =>
  P.conj(b5, Bool.and(b6, b7),
    Yes(b6) & Yes(b7), e4, +e5 =>
  P.conj(b6, b7, Yes(b7), e5, z => z))))))

def pack7(b1: Bool, b2: Bool, b3: Bool, b4: Bool, b5: Bool, b6: Bool, -b7: Bool,
    e: Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & Yes(b7))))))) ->
    Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7))))))):
  (x1, x2, x3, x4, x5, x6, x7) = e
  P.and_i(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7))))), x1,
    P.and_i(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7)))), x2,
    P.and_i(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, b7))), x3,
    P.and_i(b4, Bool.and(b5, Bool.and(b6, b7)), x4,
    P.and_i(b5, Bool.and(b6, b7), x5,
    P.and_i(b6, b7, x6,
    x7))))))

def unpack10(+b1: Bool, +b2: Bool, +b3: Bool, +b4: Bool, +b5: Bool, +b6: Bool, +b7: Bool, +b8: Bool, +b9: Bool, -b10: Bool,
    +e: Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))))))))))) ->
    Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10))))))))):
  P.conj(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))))))),
    Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10)))))))), e, +e1 =>
  P.conj(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))))))),
    Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10))))))), e1, +e2 =>
  P.conj(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))))),
    Yes(b4) & (Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10)))))), e2, +e3 =>
  P.conj(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))))),
    Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10))))), e3, +e4 =>
  P.conj(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))),
    Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10)))), e4, +e5 =>
  P.conj(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))),
    Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10))), e5, +e6 =>
  P.conj(b7, Bool.and(b8, Bool.and(b9, b10)),
    Yes(b8) & (Yes(b9) & Yes(b10)), e6, +e7 =>
  P.conj(b8, Bool.and(b9, b10),
    Yes(b9) & Yes(b10), e7, +e8 =>
  P.conj(b9, b10, Yes(b10), e8, z => z)))))))))

def pack10(b1: Bool, b2: Bool, b3: Bool, b4: Bool, b5: Bool, b6: Bool, b7: Bool, b8: Bool, b9: Bool, -b10: Bool,
    e: Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & (Yes(b6) & (Yes(b7) & (Yes(b8) & (Yes(b9) & Yes(b10)))))))))) ->
    Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))))))))):
  (x1, x2, x3, x4, x5, x6, x7, x8, x9, x10) = e
  P.and_i(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))))))), x1,
    P.and_i(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))))))), x2,
    P.and_i(b3, Bool.and(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))))), x3,
    P.and_i(b4, Bool.and(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))))), x4,
    P.and_i(b5, Bool.and(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10)))), x5,
    P.and_i(b6, Bool.and(b7, Bool.and(b8, Bool.and(b9, b10))), x6,
    P.and_i(b7, Bool.and(b8, Bool.and(b9, b10)), x7,
    P.and_i(b8, Bool.and(b9, b10), x8,
    P.and_i(b9, b10, x9,
    x10)))))))))


# The round trip
# --------------

def split(+a: Bool, -b: Bool, +e: Yes(Bool.and(a, b))) -> Yes(a) & Yes(b):
  (P.and_l(a, b, e), P.and_r(a, b, e))

def print_fits(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +sw: Yes(Nat.is_le(w, 128n)), +sh: Yes(Nat.is_le(h, 128n)),
    +few: Yes(S.few(S.many(Game.Tile, ts))), +am: Yes(all_aims(ts)), +fx: Yes(fits16(ts, P.X{})),
    +fy: Yes(fits16(ts, P.Y{}))) ->
    Yes(S.print_ok(S.Print{w, h, wmarks(mid(ts, P.X{}), mid(ts, P.Y{}), ts)})):
  +ms = wmarks(mid(ts, P.X{}), mid(ts, P.Y{}), ts)
  Y.both(Nat.is_le(w, 128n), Bool.and(Nat.is_le(h, 128n), Bool.and(S.few(S.many(S.Mark, ms)), S.marks_ok(ms))), sw,
    Y.both(Nat.is_le(h, 128n), Bool.and(S.few(S.many(S.Mark, ms)), S.marks_ok(ms)), sh,
      Y.both(S.few(S.many(S.Mark, ms)), S.marks_ok(ms),
        %Equal.sym(Nat, S.many(S.Mark, ms), S.many(Game.Tile, ts), wmarks_many(mid(ts, P.X{}), mid(ts, P.Y{}), ts)) :
          Yes(S.few(_))
        few,
        wmarks_ok(ts, top(ts, P.X{}), top(ts, P.Y{}), top_atmost(ts, P.X{}), top_atmost(ts, P.Y{}),
          top_fits(ts, P.X{}, fx), top_fits(ts, P.Y{}, fy), am))))

def round_parts(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +ok: Yes(S.print_ok(S.Print{w, h, wmarks(mid(ts, P.X{}), mid(ts, P.Y{}), ts)})),
    +f: Yes(P.filled(ts)), zx: {P.low(ts, P.X{}) == 0n : Nat}, zy: {P.low(ts, P.Y{}) == 0n : Nat},
    +s: Yes(P.separate(ts))) ->
    {seen(wencode(Game.Layout{w, h, ts})) == Some{Game.Layout{w, h, ts}} : Print()}:
  +p = {S.Print{w, h, wmarks(mid(ts, P.X{}), mid(ts, P.Y{}), ts)} : S.Print}
  +xs = S.write_print(p)
  +l = {Game.Layout{w, h, ts} : Game.Layout}
  %Equal.sym(Maybe<&2, +List<U32>>, Z.inflate(Z.stored(xs)), Some{xs}, Z.round_trip(xs, raw_bytes(xs, S.print_raw(p)))) :
    {laid(unpacked(False{}, _)) == Some{l} : Print()}
  %Equal.sym(Maybe<&2, S.Print>, S.read_print(xs), Some{p}, S.print_write(p, ok)) :
    {laid(S.settled(_)) == Some{l} : Print()}
  %Equal.sym(Game.Layout, S.settle(p), l, settle_back(w, h, mid(ts, P.X{}), mid(ts, P.Y{}), ts, f, zx, zy)) :
    {Some{O.built(_)} == Some{l} : Print()}
  Equal.cong(Game.Layout, Print(), k => Some{k}, O.built(l), l, O.built_same(l, s))

def wround_at(+w: Nat, +h: Nat, +ts: +List<Game.Tile>,
    f: Yes(Nat.is_le(w, 128n)) & (Yes(Nat.is_le(h, 128n)) & (Yes(S.few(S.many(Game.Tile, ts))) &
      (Yes(all_aims(ts)) & (Yes(fits16(ts, P.X{})) & (Yes(fits16(ts, P.Y{})) & (Yes(P.filled(ts)) &
      (Yes(Nat.is_eq(P.low(ts, P.X{}), 0n)) & (Yes(Nat.is_eq(P.low(ts, P.Y{}), 0n)) & Yes(P.separate(ts))))))))))) ->
    {seen(wencode(Game.Layout{w, h, ts})) == Some{Game.Layout{w, h, ts}} : Print()}:
  (sw, sh, few, am, fx, fy, g, zx, zy, s) = f
  round_parts(w, h, ts, print_fits(w, h, ts, sw, sh, few, am, fx, fy), g,
    A.eq_of_is_eq(P.low(ts, P.X{}), 0n, zx), A.eq_of_is_eq(P.low(ts, P.Y{}), 0n, zy), s)

law wround:
  for +l: Game.Layout
  for +ok: Yes(wfits(l))
  {seen(wencode(l)) == Some{l} : Print()}

def wround(l, ok):
  match l:
    case Game.Layout{+w, +h, +ts}:
      wround_at(w, h, ts, unpack10(Nat.is_le(w, 128n), Nat.is_le(h, 128n), S.few(S.many(Game.Tile, ts)),
        all_aims(ts), fits16(ts, P.X{}), fits16(ts, P.Y{}), P.filled(ts), Nat.is_eq(P.low(ts, P.X{}), 0n),
        Nat.is_eq(P.low(ts, P.Y{}), 0n), P.separate(ts), ok))

def unpack6(+b1: Bool, +b2: Bool, +b3: Bool, +b4: Bool, +b5: Bool, -b6: Bool,
    +e: Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6))))))) ->
    Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & Yes(b6))))):
  P.conj(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6)))),
    Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & Yes(b6)))), e, +e1 =>
  P.conj(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6))),
    Yes(b3) & (Yes(b4) & (Yes(b5) & Yes(b6))), e1, +e2 =>
  P.conj(b3, Bool.and(b4, Bool.and(b5, b6)),
    Yes(b4) & (Yes(b5) & Yes(b6)), e2, +e3 =>
  P.conj(b4, Bool.and(b5, b6),
    Yes(b5) & Yes(b6), e3, +e4 =>
  P.conj(b5, b6, Yes(b6), e4, z => z)))))

def pack6(b1: Bool, b2: Bool, b3: Bool, b4: Bool, b5: Bool, -b6: Bool,
    e: Yes(b1) & (Yes(b2) & (Yes(b3) & (Yes(b4) & (Yes(b5) & Yes(b6)))))) ->
    Yes(Bool.and(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6)))))):
  (x1, x2, x3, x4, x5, x6) = e
  P.and_i(b1, Bool.and(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6)))), x1,
    P.and_i(b2, Bool.and(b3, Bool.and(b4, Bool.and(b5, b6))), x2,
    P.and_i(b3, Bool.and(b4, Bool.and(b5, b6)), x3,
    P.and_i(b4, Bool.and(b5, b6), x4,
    P.and_i(b5, b6, x5,
    x6)))))


# The band of a file
# ------------------
#
# A file stores shorts, and settle adds the same d to each. So every
# position p has d - p <= 2^15 and p - d < 2^15, and any two positions lie
# within 2^16 of each other.

def band1(+p: Nat, +d: Nat) -> Bool:
  Bool.and(S.upto(15n, Nat.sub(d, p)), Y.fit(15n, Nat.sub(p, d)))

def band(ts: +List<Game.Tile>, +a: P.Axis, +d: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> us:
      Bool.and(band1(P.pos(a, t), d), band(us, a, d))

def sub_bound(p: Nat, q: Nat, +c: Nat, e: Yes(Nat.is_le(p, Nat.add(q, c)))) -> Yes(Nat.is_le(Nat.sub(p, q), c)):
  match p q:
    case 0n _:
      A.zero_le(c)
    case 1n+a 0n:
      e
    case 1n+a 1n+b:
      sub_bound(a, b, c, e)

def le_sub_add(p: Nat, d: Nat) -> Yes(Nat.is_le(p, Nat.add(d, Nat.sub(p, d)))):
  match p d:
    case 0n +e:
      A.zero_le(Nat.add(e, 0n))
    case 1n++a 0n:
      A.le_refl(1n+a)
    case 1n+a 1n+b:
      le_sub_add(a, b)

def pos_fit(s: Y.Signed, ok: Yes(S.short_fits(s))) -> Yes(Y.fit(15n, S.pos(s))):
  match s:
    case Y.Plus{n}:
      ok
    case Y.Minus{n}:
      S.zero_fits(15n)

def slide_lo(+d: Nat, +s: Y.Signed, v: {Nat.add(S.slide(d, s), S.neg(s)) == Nat.add(d, S.pos(s)) : Nat}) ->
    Yes(Nat.is_le(d, Nat.add(S.slide(d, s), S.neg(s)))):
  %Equal.sym(Nat, Nat.add(S.slide(d, s), S.neg(s)), Nat.add(d, S.pos(s)), v) : Yes(Nat.is_le(d, _))
  A.le_add_r(d, S.pos(s))

def slide_hi(+d: Nat, +s: Y.Signed, v: {Nat.add(S.slide(d, s), S.neg(s)) == Nat.add(d, S.pos(s)) : Nat}) ->
    Yes(Nat.is_le(S.slide(d, s), Nat.add(d, S.pos(s)))):
  %v : Yes(Nat.is_le(S.slide(d, s), _))
  A.le_add_r(S.slide(d, s), S.neg(s))

def band_slide(+d: Nat, +s: Y.Signed, +le: Yes(Nat.is_le(S.neg(s), d)), +ok: Yes(S.short_fits(s))) ->
    Yes(band1(S.slide(d, s), d)):
  +p = S.slide(d, s)
  +v = S.slide_value(d, s, le)
  Y.both(S.upto(15n, Nat.sub(d, p)), Y.fit(15n, Nat.sub(p, d)),
    S.upto_le(15n, Nat.sub(d, p), S.neg(s), sub_bound(d, p, S.neg(s), slide_lo(d, s, v)), S.neg_upto(s, ok)),
    Y.fits_le(15n, Nat.sub(p, d), S.pos(s), sub_bound(p, d, S.pos(s), slide_hi(d, s, v)), pos_fit(s, ok)))

# b <= 2^k and a < 2^k give b + a < 2^(k+1).
def uf_add(+k: Nat, b: Nat, +a: Nat, y: Yes(S.upto(k, b)), x: Yes(Y.fit(k, a))) ->
    Yes(Y.fit(1n+k, Nat.add(b, a))):
  match b:
    case 0n:
      S.fit_wider(k, a, x)
    case 1n++q:
      S.fits_add(k, q, a, y, x)

def pair_le(+p: Nat, +q: Nat, +d: Nat) ->
    Yes(Nat.is_le(Nat.add(d, Nat.sub(p, d)), Nat.add(q, Nat.add(Nat.sub(d, q), Nat.sub(p, d))))):
  +u = Nat.sub(p, d)
  +v = Nat.sub(d, q)
  %A.add_assoc(q, v, u) : Yes(Nat.is_le(Nat.add(d, u), _))
  A.add_le_add_r(d, Nat.add(q, v), u, le_sub_add(d, q))

def pair_near(+p: Nat, +q: Nat, +d: Nat, +bp: Yes(band1(p, d)), +bq: Yes(band1(q, d))) ->
    Yes(Y.fit(16n, Nat.sub(p, q))):
  +u = Nat.sub(p, d)
  +v = Nat.sub(d, q)
  Y.fits_le(16n, Nat.sub(p, q), Nat.add(v, u),
    sub_bound(p, q, Nat.add(v, u),
      A.le_trans(p, Nat.add(d, u), Nat.add(q, Nat.add(v, u)), le_sub_add(p, d), pair_le(p, q, d))),
    uf_add(15n, v, u, Y.and_left(S.upto(15n, v), Y.fit(15n, Nat.sub(q, d)), bq),
      Y.and_right(S.upto(15n, Nat.sub(d, p)), Y.fit(15n, u), bp)))

def mark_band_x(+dx: Nat, +dy: Nat, m: S.Mark, +c: Yes(S.mark_clear(S.X{}, dx, m)), +ok: Yes(S.mark_ok(m))) ->
    Yes(band1(P.pos(P.X{}, S.settle_mark(dx, dy, m)), dx)):
  match m:
    case S.Mark{+b, +at, r, +ls}:
      +s = S.along(S.X{}, at)
      band_slide(dx, s, Y.and_left(Nat.is_le(S.neg(s), dx), S.links_clear(S.X{}, dx, at, ls), c),
        S.along_fits(S.X{}, at, Y.and_left(S.point_fits(at), S.aims_ok(b, ls), ok)))

def mark_band_y(+dx: Nat, +dy: Nat, m: S.Mark, +c: Yes(S.mark_clear(S.Y{}, dy, m)), +ok: Yes(S.mark_ok(m))) ->
    Yes(band1(P.pos(P.Y{}, S.settle_mark(dx, dy, m)), dy)):
  match m:
    case S.Mark{+b, +at, r, +ls}:
      +s = S.along(S.Y{}, at)
      band_slide(dy, s, Y.and_left(Nat.is_le(S.neg(s), dy), S.links_clear(S.Y{}, dy, at, ls), c),
        S.along_fits(S.Y{}, at, Y.and_left(S.point_fits(at), S.aims_ok(b, ls), ok)))

def marks_band_x(+dx: Nat, +dy: Nat, ms: +List<S.Mark>, +c: Yes(S.clear(S.X{}, dx, ms)), +ok: Yes(S.marks_ok(ms))) ->
    Yes(band(S.settle_marks(dx, dy, ms), P.X{}, dx)):
  match ms:
    case Nil{}:
      {==}
    case +m <> +t:
      Y.both(band1(P.pos(P.X{}, S.settle_mark(dx, dy, m)), dx), band(S.settle_marks(dx, dy, t), P.X{}, dx),
        mark_band_x(dx, dy, m, Y.and_left(S.mark_clear(S.X{}, dx, m), S.clear(S.X{}, dx, t), c),
          Y.and_left(S.mark_ok(m), S.marks_ok(t), ok)),
        marks_band_x(dx, dy, t, Y.and_right(S.mark_clear(S.X{}, dx, m), S.clear(S.X{}, dx, t), c),
          Y.and_right(S.mark_ok(m), S.marks_ok(t), ok)))

def marks_band_y(+dx: Nat, +dy: Nat, ms: +List<S.Mark>, +c: Yes(S.clear(S.Y{}, dy, ms)), +ok: Yes(S.marks_ok(ms))) ->
    Yes(band(S.settle_marks(dx, dy, ms), P.Y{}, dy)):
  match ms:
    case Nil{}:
      {==}
    case +m <> +t:
      Y.both(band1(P.pos(P.Y{}, S.settle_mark(dx, dy, m)), dy), band(S.settle_marks(dx, dy, t), P.Y{}, dy),
        mark_band_y(dx, dy, m, Y.and_left(S.mark_clear(S.Y{}, dy, m), S.clear(S.Y{}, dy, t), c),
          Y.and_left(S.mark_ok(m), S.marks_ok(t), ok)),
        marks_band_y(dx, dy, t, Y.and_right(S.mark_clear(S.Y{}, dy, m), S.clear(S.Y{}, dy, t), c),
          Y.and_right(S.mark_ok(m), S.marks_ok(t), ok)))

# Some shift for each axis that bands every tile.
def Banded(ts: +List<Game.Tile>) -> Type:
  &dx: Nat -> &dy: Nat -> (Yes(band(ts, P.X{}, dx)) & Yes(band(ts, P.Y{}, dy)))

def settle_band(p: S.Print, +ok: Yes(S.print_ok(p))) -> Banded(P.tiles(S.settle(p))):
  match p:
    case S.Print{+w, +h, +ms}:
      +mo = fourth(Yes(Nat.is_le(w, 128n)), Yes(Nat.is_le(h, 128n)), Yes(S.few(S.many(S.Mark, ms))),
        Yes(S.marks_ok(ms)), S.four_parts(Nat.is_le(w, 128n), Nat.is_le(h, 128n), S.few(S.many(S.Mark, ms)),
          S.marks_ok(ms), ok))
      +dx = S.depth(S.X{}, ms)
      +dy = S.depth(S.Y{}, ms)
      (dx, dy, marks_band_x(dx, dy, ms, S.depth_clear(S.X{}, ms), mo),
        marks_band_y(dx, dy, ms, S.depth_clear(S.Y{}, ms), mo))

def band_part(ts: +List<Game.Tile>, -us: +List<Game.Tile>, p: O.Part(ts, us), +a: P.Axis, +d: Nat,
    +f: Yes(band(ts, a, d))) -> Yes(band(us, a, d)):
  match ts:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, us, Nil{}, p) : Yes(band(_, a, d))
      {==}
    case +t <> +r:
      match p:
        case Inl{q}:
          band_part(r, us, q, a, d, Y.and_right(band1(P.pos(a, t), d), band(r, a, d), f))
        case Inr{(vs, e, q)}:
          %Equal.sym(+List<Game.Tile>, us, t <> vs, e) : Yes(band(_, a, d))
          Y.both(band1(P.pos(a, t), d), band(vs, a, d), Y.and_left(band1(P.pos(a, t), d), band(r, a, d), f),
            band_part(r, vs, q, a, d, Y.and_right(band1(P.pos(a, t), d), band(r, a, d), f)))

def band_has(ts: +List<Game.Tile>, +a: P.Axis, +d: Nat, -t: Game.Tile, h: P.Has(t, ts),
    +f: Yes(band(ts, a, d))) -> Yes(band1(P.pos(a, t), d)):
  match ts:
    case Nil{}:
      match h:
    case +u <> +us:
      match h:
        case Inl{e}:
          %Equal.sym(Game.Tile, t, u, e) : Yes(band1(P.pos(a, _), d))
          Y.and_left(band1(P.pos(a, u), d), band(us, a, d), f)
        case Inr{n}:
          band_has(us, a, d, t, n, Y.and_right(band1(P.pos(a, u), d), band(us, a, d), f))

def band_near(ts: +List<Game.Tile>, +a: P.Axis, +d: Nat, +b: Nat, +bb: Yes(band1(b, d)),
    +f: Yes(band(ts, a, d))) -> Yes(near(ts, a, b)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      Y.both(Y.fit(16n, Nat.sub(P.pos(a, t), b)), near(r, a, b),
        pair_near(P.pos(a, t), b, d, Y.and_left(band1(P.pos(a, t), d), band(r, a, d), f), bb),
        band_near(r, a, d, b, bb, Y.and_right(band1(P.pos(a, t), d), band(r, a, d), f)))

def low_near(+ts: +List<Game.Tile>, +a: P.Axis, +d: Nat, lt: P.LowTouch(ts, a, P.low(ts, a)),
    +f: Yes(band(ts, a, d))) -> Yes(near(ts, a, P.low(ts, a))):
  (+t, (h, e)) = lt
  band_near(ts, a, d, P.low(ts, a),
    %e : Yes(band1(_, d))
    band_has(ts, a, d, t, h, f),
    f)

# Valid layouts, long ones included
# ---------------------------------

def many_part(ts: +List<Game.Tile>, +us: +List<Game.Tile>, p: O.Part(ts, us)) ->
    Yes(Nat.is_le(S.many(Game.Tile, us), S.many(Game.Tile, ts))):
  match ts:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, us, Nil{}, p) : Yes(Nat.is_le(S.many(Game.Tile, _), 0n))
      {==}
    case +t <> +r:
      match p:
        case Inl{q}:
          A.le_trans(S.many(Game.Tile, us), S.many(Game.Tile, r), 1n+S.many(Game.Tile, r),
            many_part(r, us, q), A.le_succ(S.many(Game.Tile, r)))
        case Inr{(+vs, e, q)}:
          %Equal.sym(+List<Game.Tile>, us, t <> vs, e) : Yes(Nat.is_le(S.many(Game.Tile, _), 1n+S.many(Game.Tile, r)))
          many_part(r, vs, q)

def aims_part(ts: +List<Game.Tile>, -us: +List<Game.Tile>, p: O.Part(ts, us), +f: Yes(all_aims(ts))) ->
    Yes(all_aims(us)):
  match ts:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, us, Nil{}, p) : Yes(all_aims(_))
      {==}
    case +t <> +r:
      match p:
        case Inl{q}:
          aims_part(r, us, q, Y.and_right(aims(t), all_aims(r), f))
        case Inr{(vs, e, q)}:
          %Equal.sym(+List<Game.Tile>, us, t <> vs, e) : Yes(all_aims(_))
          Y.both(aims(t), all_aims(vs), Y.and_left(aims(t), all_aims(r), f),
            aims_part(r, vs, q, Y.and_right(aims(t), all_aims(r), f)))

def tile_aims(+k: Nat, t: Game.Tile, +e: Yes(S.tile_within(k, t))) -> Yes(aims(t)):
  match t:
    case Game.Tile{+b, +x, +y, r, +ls}:
      Y.and_right(Y.fit(k, y), S.aims_ok(b, S.offsets(x, y, ls)),
        Y.and_right(Y.fit(k, x), Bool.and(Y.fit(k, y), S.aims_ok(b, S.offsets(x, y, ls))), e))

def within_aims(+k: Nat, ts: +List<Game.Tile>, +e: Yes(S.tiles_within(k, ts))) -> Yes(all_aims(ts)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      Y.both(aims(t), all_aims(r), tile_aims(k, t, Y.and_left(S.tile_within(k, t), S.tiles_within(k, r), e)),
        within_aims(k, r, Y.and_right(S.tile_within(k, t), S.tiles_within(k, r), e)))

# Msch.valid without the header: the tiles may run past it, each within 2^16
# of the lowest along each axis. The links are those a file can hold.
def wvalid_tiles(+ts: +List<Game.Tile>) -> Bool:
  Bool.and(P.filled(ts), Bool.and(P.separate(ts), Bool.and(S.few(S.many(Game.Tile, ts)),
    Bool.and(all_aims(ts), Bool.and(near(ts, P.X{}, P.low(ts, P.X{})), near(ts, P.Y{}, P.low(ts, P.Y{})))))))

def wvalid(+l: Game.Layout) -> Bool:
  wvalid_tiles(P.tiles(l))

def third(-T: Type, -U: Type, -V: Type, -W: Type, x: T & (U & (V & W))) -> V:
  (a, b, c, d) = x
  c

def built_wvalid(l: Game.Layout, +wi: Yes(S.within(17n, l)), bd: Banded(P.tiles(l)), +some: Yes(P.filled(P.tiles(l)))) ->
    Yes(wvalid(O.built(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      (+dx, +dy, bx, by) = bd
      +l0 = {Game.Layout{w, h, ts} : Game.Layout}
      +us = P.tiles(O.built(l0))
      +fu = O.built_filled(l0, some)
      pack6(P.filled(us), P.separate(us), S.few(S.many(Game.Tile, us)), all_aims(us),
        near(us, P.X{}, P.low(us, P.X{})), near(us, P.Y{}, P.low(us, P.Y{})),
        (fu, O.built_separate(l0),
          S.upto_le(14n, S.many(Game.Tile, us), S.many(Game.Tile, ts), many_part(ts, us, O.built_part(l0)),
            third(Yes(Nat.is_le(w, 128n)), Yes(Nat.is_le(h, 128n)), Yes(S.few(S.many(Game.Tile, ts))),
              Yes(S.tiles_within(17n, ts)), S.range_parts(17n, w, h, ts, wi))),
          aims_part(ts, us, O.built_part(l0), within_aims(17n, ts,
            fourth(Yes(Nat.is_le(w, 128n)), Yes(Nat.is_le(h, 128n)), Yes(S.few(S.many(Game.Tile, ts))),
              Yes(S.tiles_within(17n, ts)), S.range_parts(17n, w, h, ts, wi)))),
          low_near(us, P.X{}, dx, P.low_touch(us, P.X{}, fu), band_part(ts, us, O.built_part(l0), P.X{}, dx, bx)),
          low_near(us, P.Y{}, dy, P.low_touch(us, P.Y{}, fu), band_part(ts, us, O.built_part(l0), P.Y{}, dy, by))))

# What a decoded print carries: Schematic's range, and a band.
def Dec(m: Print()) -> Type:
  match m:
    case None{}:
      Unit
    case Some{l}:
      Yes(S.within(17n, l)) & Banded(P.tiles(l))

def settled_some(+p: S.Print, +x: Yes(S.print_ok(p))) -> Dec(Some{S.settle(p)}):
  (S.settle_range(p, x), settle_band(p, x))

def settled_dec(m: Maybe<&2, S.Print>, x: S.Ranged(m)) -> Dec(S.settled(m)):
  match m:
    case None{}:
      Unit{}
    case Some{+p}:
      settled_some(p, x)

def body_dec(+xs: +List<U32>) -> Dec(S.body(xs)):
  settled_dec(S.read_print(xs), S.finish_ranged(S.read_all(False{}, xs), S.all_holds(False{}, xs)))

def body_v0_dec(+xs: +List<U32>) -> Dec(S.body_v0(xs)):
  settled_dec(S.read_print_v0(xs), S.finish_ranged(S.read_all(True{}, xs), S.all_holds(True{}, xs)))

def unpacked_dec(old: Bool, m: Maybe<&2, +List<U32>>) -> Dec(unpacked(old, m)):
  match old m:
    case True{} None{}:
      Unit{}
    case False{} None{}:
      Unit{}
    case True{} Some{+xs}:
      body_v0_dec(xs)
    case False{} Some{+xs}:
      body_dec(xs)

def versioned_dec(zero: Bool, one: Bool, +rest: +List<U32>) -> Dec(versioned(zero, one, rest)):
  match zero one:
    case True{} _:
      unpacked_dec(True{}, Z.inflate(rest))
    case False{} True{}:
      unpacked_dec(False{}, Z.inflate(rest))
    case False{} False{}:
      Unit{}

def opened_dec(r: Y.Read(Unit)) -> Dec(opened(r)):
  match r:
    case None{}:
      Unit{}
    case Some{(u, rest)}:
      match rest:
        case Nil{}:
          Unit{}
        case +v <> +t:
          versioned_dec(Y.same(v, 0), Y.same(v, 1), t)

def rival_valid(m: Print(), d: Dec(m), e: Lift.holds(Game.Layout, l => Yes(some_block(l)), m)) ->
    Lift.holds(Game.Layout, l => Yes(wvalid(l)), laid(m)):
  match m:
    case None{}:
      e
    case Some{+l}:
      (wi, bd) = d
      built_wvalid(l, wi, bd, e)

# No rival is lost: every file that decodes and holds a block builds a
# `wvalid` layout, however far apart its tiles.
law placed_wide:
  for +x: +List<U32>
  for e: Lift.placed(Game.Layout, decode, l => some_block(l), x)
  Lift.placed(Game.Layout, seen, l => wvalid(l), x)

def placed_wide(x, e):
  rival_valid(decode(x), opened_dec(Y.read_literal(magic(), x)), e)

def wfilled(+ts: +List<Game.Tile>, +e: Yes(wvalid_tiles(ts))) -> Yes(P.filled(ts)):
  Y.and_left(P.filled(ts), Bool.and(P.separate(ts), Bool.and(S.few(S.many(Game.Tile, ts)),
    Bool.and(all_aims(ts), Bool.and(near(ts, P.X{}, P.low(ts, P.X{})), near(ts, P.Y{}, P.low(ts, P.Y{})))))), e)

def wvalid_some(l: Game.Layout, +e: Yes(wvalid(O.built(l)))) -> Yes(some_block(l)):
  match l:
    case Game.Layout{+w, +h, +ts}:
      holds_some(ts, wfilled(O.survivors(ts), e))

# And the answer is such a file.
def legal_wide(m: Print(), e: Lift.holds(Game.Layout, l => Yes(wvalid(l)), laid(m))) ->
    Lift.holds(Game.Layout, l => Yes(some_block(l)), m):
  match m:
    case None{}:
      e
    case Some{+l}:
      wvalid_some(l, e)

# The normal form
# ---------------
#
# Msch.norm, then the header cut to 128 a side. On a layout Msch.valid takes,
# the cut changes nothing.

def clamp(+m: Game.Layout) -> Game.Layout:
  Game.Layout{Nat.min(P.w(m), 128n), Nat.min(P.h(m), 128n), P.tiles(m)}

def wnorm(+l: Game.Layout) -> Game.Layout:
  clamp(norm(l))

# The header is the tight box cut to 128, and the box is at the origin.
def wtight(+l: Game.Layout) -> Bool:
  Bool.and(Nat.is_eq(P.header(P.X{}, l), Nat.min(P.w(l), 128n)),
    Bool.and(Nat.is_eq(P.header(P.Y{}, l), Nat.min(P.h(l), 128n)),
      Bool.and(Nat.is_eq(P.low(P.tiles(l), P.X{}), 0n), Nat.is_eq(P.low(P.tiles(l), P.Y{}), 0n))))

# What a search may assume.
def wnormal(+l: Game.Layout) -> Bool:
  Bool.and(wvalid(l), Bool.and(wtight(l), neat(P.tiles(l), P.tiles(l))))

# Offsets of links kept
# ---------------------

def points_keep(b: Bool, -k: Game.Link, -rest: +List<Game.Link>, +x: Nat, +y: Nat,
    +pk: Yes(S.point_fits(S.offset(x, y, k))), +pr: Yes(S.points_fit(S.offsets(x, y, rest)))) ->
    Yes(S.points_fit(S.offsets(x, y, P.keep_link(b, k, rest)))):
  match b:
    case True{}:
      Y.both(S.point_fits(S.offset(x, y, k)), S.points_fit(S.offsets(x, y, rest)), pk, pr)
    case False{}:
      pr

def points_picked(ks: +List<Game.Link>, +x: Nat, +y: Nat, +c: +List<Game.Tile>,
    +e: Yes(S.points_fit(S.offsets(x, y, ks)))) -> Yes(S.points_fit(S.offsets(x, y, picked(c, ks)))):
  match ks:
    case Nil{}:
      {==}
    case +k <> +r:
      points_keep(hit(c, k), k, picked(c, r), x, y,
        Y.and_left(S.point_fits(S.offset(x, y, k)), S.points_fit(S.offsets(x, y, r)), e),
        points_picked(r, x, y, c, Y.and_right(S.point_fits(S.offset(x, y, k)), S.points_fit(S.offsets(x, y, r)), e)))

def self_fits(+x: Nat) -> Yes(S.short_fits(S.rel(x, x))):
  %rel_self(x) : Yes(S.short_fits(_))
  S.zero_fits(15n)

def points_wire(ls: +List<Game.Link>, kept: +List<Game.Link>, +x: Nat, +y: Nat,
    pk: Yes(S.points_fit(S.offsets(x, y, kept)))) ->
    Yes(S.points_fit(S.offsets(x, y, wire(ls, kept, Game.Link{x, y})))):
  match ls:
    case Nil{}:
      {==}
    case l <> r:
      match kept:
        case Nil{}:
          Y.both(S.point_fits(S.offset(x, y, Game.Link{x, y})), True{},
            Y.both(S.short_fits(S.rel(x, x)), S.short_fits(S.rel(y, y)), self_fits(x), self_fits(y)), {==})
        case k <> more:
          pk

def rel_sub(+d: Nat, +x: Nat, +i: Nat, +lx: Yes(Nat.is_le(d, x)), +li: Yes(Nat.is_le(d, i))) ->
    {S.rel(Nat.sub(x, d), Nat.sub(i, d)) == S.rel(x, i) : Y.Signed}:
  %Equal.sym(Y.Signed, S.rel(Nat.sub(x, d), Nat.sub(i, d)), S.rel(Nat.add(d, Nat.sub(x, d)), Nat.add(d, Nat.sub(i, d))),
    S.rel_shift(d, Nat.sub(x, d), Nat.sub(i, d))) : {_ == S.rel(x, i) : Y.Signed}
  %Equal.sym(Nat, Nat.add(d, Nat.sub(x, d)), x, A.add_sub_of_le(d, x, lx)) :
    {S.rel(_, Nat.add(d, Nat.sub(i, d))) == S.rel(x, i) : Y.Signed}
  %Equal.sym(Nat, Nat.add(d, Nat.sub(i, d)), i, A.add_sub_of_le(d, i, li)) :
    {S.rel(x, _) == S.rel(x, i) : Y.Signed}
  {==}

def point_shift(+x: Nat, +y: Nat, +dx: Nat, +dy: Nat, k: Game.Link, +lx: Yes(Nat.is_le(dx, x)),
    +ly: Yes(Nat.is_le(dy, y)), +kept: Yes(P.link_kept(dx, dy, k)), +e: Yes(S.point_fits(S.offset(x, y, k)))) ->
    Yes(S.point_fits(S.offset(Nat.sub(x, dx), Nat.sub(y, dy), P.shift_link(k, dx, dy)))):
  match k:
    case Game.Link{+i, +j}:
      %Equal.sym(Y.Signed, S.rel(Nat.sub(x, dx), Nat.sub(i, dx)), S.rel(x, i),
        rel_sub(dx, x, i, lx, P.and_l(Nat.is_le(dx, i), Nat.is_le(dy, j), kept))) :
        Yes(Bool.and(S.short_fits(_), S.short_fits(S.rel(Nat.sub(y, dy), Nat.sub(j, dy)))))
      %Equal.sym(Y.Signed, S.rel(Nat.sub(y, dy), Nat.sub(j, dy)), S.rel(y, j),
        rel_sub(dy, y, j, ly, P.and_r(Nat.is_le(dx, i), Nat.is_le(dy, j), kept))) :
        Yes(Bool.and(S.short_fits(S.rel(x, i)), S.short_fits(_)))
      e

def points_kept(b: Bool, +k: Game.Link, +r: +List<Game.Link>, +x: Nat, +y: Nat, +dx: Nat, +dy: Nat,
    +lx: Yes(Nat.is_le(dx, x)), +ly: Yes(Nat.is_le(dy, y)), e: {P.link_kept(dx, dy, k) == b : Bool},
    +pk: Yes(S.point_fits(S.offset(x, y, k))),
    +pr: Yes(S.points_fit(S.offsets(Nat.sub(x, dx), Nat.sub(y, dy), P.shift_links(r, dx, dy))))) ->
    Yes(S.points_fit(S.offsets(Nat.sub(x, dx), Nat.sub(y, dy), P.keep_link(b, P.shift_link(k, dx, dy), P.shift_links(r, dx, dy))))):
  match b:
    case True{}:
      Y.both(S.point_fits(S.offset(Nat.sub(x, dx), Nat.sub(y, dy), P.shift_link(k, dx, dy))),
        S.points_fit(S.offsets(Nat.sub(x, dx), Nat.sub(y, dy), P.shift_links(r, dx, dy))),
        point_shift(x, y, dx, dy, k, lx, ly, e, pk), pr)
    case False{}:
      pr

def points_shift(ls: +List<Game.Link>, +x: Nat, +y: Nat, +dx: Nat, +dy: Nat, +lx: Yes(Nat.is_le(dx, x)),
    +ly: Yes(Nat.is_le(dy, y)), +e: Yes(S.points_fit(S.offsets(x, y, ls)))) ->
    Yes(S.points_fit(S.offsets(Nat.sub(x, dx), Nat.sub(y, dy), P.shift_links(ls, dx, dy)))):
  match ls:
    case Nil{}:
      {==}
    case +k <> +r:
      points_kept(P.link_kept(dx, dy, k), k, r, x, y, dx, dy, lx, ly, {==},
        Y.and_left(S.point_fits(S.offset(x, y, k)), S.points_fit(S.offsets(x, y, r)), e),
        points_shift(r, x, y, dx, dy, lx, ly, Y.and_right(S.point_fits(S.offset(x, y, k)), S.points_fit(S.offsets(x, y, r)), e)))

def node_fit_of(+x: Nat, +y: Nat, +ls: +List<Game.Link>, e: Yes(Y.fit(8n, S.many(Y.Two<Y.Signed>, S.offsets(x, y, ls))))) ->
    Yes(Y.fit(8n, S.many(Game.Link, ls))):
  %offsets_many(x, y, ls) : Yes(Y.fit(8n, _))
  e

def node_fit(+x: Nat, +y: Nat, +x0: Nat, +y0: Nat, +ls: +List<Game.Link>, +ws: +List<Game.Link>,
    le: Yes(Nat.is_le(S.many(Game.Link, ws), S.many(Game.Link, ls))),
    e: Yes(Y.fit(8n, S.many(Y.Two<Y.Signed>, S.offsets(x0, y0, ls))))) ->
    Yes(Y.fit(8n, S.many(Y.Two<Y.Signed>, S.offsets(x, y, ws)))):
  %Equal.sym(Nat, S.many(Y.Two<Y.Signed>, S.offsets(x, y, ws)), S.many(Game.Link, ws), offsets_many(x, y, ws)) :
    Yes(Y.fit(8n, _))
  Y.fits_le(8n, S.many(Game.Link, ws), S.many(Game.Link, ls), le, node_fit_of(x0, y0, ls, e))

def aims_trim(+ts: +List<Game.Tile>, t: Game.Tile, +e: Yes(aims(t))) -> Yes(aims(trim(ts, t))):
  match t:
    case Game.Tile{b, +x, +y, +r, +ls}:
      match b:
        case Game.Node{}:
          +c = around(Game.Node{}, x, y, r, ts)
          +ws = wire(ls, picked(c, ls), Game.Link{x, y})
          +o = S.offsets(x, y, ls)
          Y.both(Y.fit(8n, S.many(Y.Two<Y.Signed>, S.offsets(x, y, ws))), S.points_fit(S.offsets(x, y, ws)),
            node_fit(x, y, x, y, ls, ws, wire_fewer(ls, picked(c, ls), Game.Link{x, y}, picked_fewer(ls, c)),
              Y.and_left(Y.fit(8n, S.many(Y.Two<Y.Signed>, o)), S.points_fit(o), e)),
            points_wire(ls, picked(c, ls), x, y,
              points_picked(ls, x, y, c, Y.and_right(Y.fit(8n, S.many(Y.Two<Y.Signed>, o)), S.points_fit(o), e))))
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}

def aims_trims(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +e: Yes(all_aims(us))) ->
    Yes(all_aims(trim_all(ts, us))):
  match us:
    case Nil{}:
      {==}
    case +t <> +r:
      Y.both(aims(trim(ts, t)), all_aims(trim_all(ts, r)),
        aims_trim(ts, t, Y.and_left(aims(t), all_aims(r), e)),
        aims_trims(r, ts, Y.and_right(aims(t), all_aims(r), e)))

def bare_shift(ls: +List<Game.Link>, -x: Nat, -y: Nat, -i: Nat, -j: Nat, +dx: Nat, +dy: Nat,
    e: Yes(S.no_links(S.offsets(x, y, ls)))) -> Yes(S.no_links(S.offsets(i, j, P.shift_links(ls, dx, dy)))):
  match ls:
    case Nil{}:
      {==}
    case k <> r:
      Empty.absurd(Yes(S.no_links(S.offsets(i, j, P.shift_links(k <> r, dx, dy)))), A.false_true(e))

def aims_shift(t: Game.Tile, +dx: Nat, +dy: Nat, +lx: Yes(Nat.is_le(dx, P.pos(P.X{}, t))),
    +ly: Yes(Nat.is_le(dy, P.pos(P.Y{}, t))), +e: Yes(aims(t))) -> Yes(aims(P.shift(t, dx, dy))):
  match t:
    case Game.Tile{b, +x, +y, r, +ls}:
      match b:
        case Game.Node{}:
          +ws = P.shift_links(ls, dx, dy)
          +o = S.offsets(x, y, ls)
          +i = Nat.sub(x, dx)
          +j = Nat.sub(y, dy)
          Y.both(Y.fit(8n, S.many(Y.Two<Y.Signed>, S.offsets(i, j, ws))), S.points_fit(S.offsets(i, j, ws)),
            node_fit(i, j, x, y, ls, ws, shift_fewer(ls, dx, dy),
              Y.and_left(Y.fit(8n, S.many(Y.Two<Y.Signed>, o)), S.points_fit(o), e)),
            points_shift(ls, x, y, dx, dy, lx, ly, Y.and_right(Y.fit(8n, S.many(Y.Two<Y.Signed>, o)), S.points_fit(o), e)))
        case Game.Smelter{}:
          bare_shift(ls, x, y, Nat.sub(x, dx), Nat.sub(y, dy), dx, dy, e)
        case Game.Conveyor{}:
          bare_shift(ls, x, y, Nat.sub(x, dx), Nat.sub(y, dy), dx, dy, e)
        case Game.Titanium{}:
          bare_shift(ls, x, y, Nat.sub(x, dx), Nat.sub(y, dy), dx, dy, e)

def aims_shifts(us: +List<Game.Tile>, +dx: Nat, +dy: Nat, +fx: Yes(P.floor(us, P.X{}, dx)),
    +fy: Yes(P.floor(us, P.Y{}, dy)), +e: Yes(all_aims(us))) -> Yes(all_aims(P.shift_all(us, dx, dy))):
  match us:
    case Nil{}:
      {==}
    case +t <> +r:
      Y.both(aims(P.shift(t, dx, dy)), all_aims(P.shift_all(r, dx, dy)),
        aims_shift(t, dx, dy, P.and_l(Nat.is_le(dx, P.pos(P.X{}, t)), P.floor(r, P.X{}, dx), fx),
          P.and_l(Nat.is_le(dy, P.pos(P.Y{}, t)), P.floor(r, P.Y{}, dy), fy), Y.and_left(aims(t), all_aims(r), e)),
        aims_shifts(r, dx, dy, P.and_r(Nat.is_le(dx, P.pos(P.X{}, t)), P.floor(r, P.X{}, dx), fx),
          P.and_r(Nat.is_le(dy, P.pos(P.Y{}, t)), P.floor(r, P.Y{}, dy), fy), Y.and_right(aims(t), all_aims(r), e)))

def many_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>) ->
    {S.many(Game.Tile, trim_all(ts, us)) == S.many(Game.Tile, us) : Nat}:
  match us:
    case Nil{}:
      {==}
    case t <> +r:
      A.succ_cong(S.many(Game.Tile, trim_all(ts, r)), S.many(Game.Tile, r), many_trim(r, ts))

def many_shift(us: +List<Game.Tile>, +dx: Nat, +dy: Nat) ->
    {S.many(Game.Tile, P.shift_all(us, dx, dy)) == S.many(Game.Tile, us) : Nat}:
  match us:
    case Nil{}:
      {==}
    case t <> +r:
      A.succ_cong(S.many(Game.Tile, P.shift_all(r, dx, dy)), S.many(Game.Tile, r), many_shift(r, dx, dy))

def near_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +a: P.Axis, +b: Nat) ->
    {near(trim_all(ts, us), a, b) == near(us, a, b) : Bool}:
  match us:
    case Nil{}:
      {==}
    case Game.Tile{c, +x, +y, r, ls} <> +more:
      Equal.cong(Bool, Bool, z => Bool.and(Y.fit(16n, Nat.sub(P.pick(a, x, y), b)), z),
        near(trim_all(ts, more), a, b), near(more, a, b), near_trim(more, ts, a, b))

# After the move every tile is within 2^16 of the origin.
def near_shift(us: +List<Game.Tile>, +a: P.Axis, +dx: Nat, +dy: Nat, +e: Yes(near(us, a, P.pick(a, dx, dy)))) ->
    Yes(near(P.shift_all(us, dx, dy), a, 0n)):
  match us:
    case Nil{}:
      {==}
    case +t <> +r:
      +q = Nat.sub(P.pos(a, t), P.pick(a, dx, dy))
      %Equal.sym(Nat, P.pos(a, P.shift(t, dx, dy)), q, P.pos_shift(a, t, dx, dy)) :
        Yes(Bool.and(Y.fit(16n, Nat.sub(_, 0n)), near(P.shift_all(r, dx, dy), a, 0n)))
      %Equal.sym(Nat, Nat.sub(q, 0n), q, P.sub_zero(q)) :
        Yes(Bool.and(Y.fit(16n, _), near(P.shift_all(r, dx, dy), a, 0n)))
      Y.both(Y.fit(16n, q), near(P.shift_all(r, dx, dy), a, 0n), Y.and_left(Y.fit(16n, q), near(r, a, P.pick(a, dx, dy)), e),
        near_shift(r, a, dx, dy, Y.and_right(Y.fit(16n, q), near(r, a, P.pick(a, dx, dy)), e)))

def yes_eq(+a: Bool, -b: Bool, e: {a == b : Bool}, ok: Yes(b)) -> Yes(a):
  Equal.trans(Bool, a, b, True{}, e, ok)

def few_eq(+m: Nat, +n: Nat, e: {m == n : Nat}, ok: Yes(S.few(n))) -> Yes(S.few(m)):
  %Equal.sym(Nat, m, n, e) : Yes(S.few(_))
  ok

def near_low(+ts: +List<Game.Tile>, +a: P.Axis, -b: Nat, e: {P.low(ts, a) == b : Nat}, ok: Yes(near(ts, a, b))) ->
    Yes(near(ts, a, P.low(ts, a))):
  %Equal.sym(Nat, P.low(ts, a), b, e) : Yes(near(ts, a, _))
  ok

def Six(+ts: +List<Game.Tile>) -> Type:
  Yes(P.filled(ts)) & (Yes(P.separate(ts)) & (Yes(S.few(S.many(Game.Tile, ts))) & (Yes(all_aims(ts)) &
    (Yes(near(ts, P.X{}, P.low(ts, P.X{}))) & Yes(near(ts, P.Y{}, P.low(ts, P.Y{})))))))

def six(+ts: +List<Game.Tile>, +e: Yes(wvalid_tiles(ts))) -> Six(ts):
  unpack6(P.filled(ts), P.separate(ts), S.few(S.many(Game.Tile, ts)), all_aims(ts),
    near(ts, P.X{}, P.low(ts, P.X{})), near(ts, P.Y{}, P.low(ts, P.Y{})), e)

def unsix(+ts: +List<Game.Tile>, e: Six(ts)) -> Yes(wvalid_tiles(ts)):
  pack6(P.filled(ts), P.separate(ts), S.few(S.many(Game.Tile, ts)), all_aims(ts),
    near(ts, P.X{}, P.low(ts, P.X{})), near(ts, P.Y{}, P.low(ts, P.Y{})), e)

def trimmed_at(+ts: +List<Game.Tile>, p: Six(ts)) -> Six(trim_all(ts, ts)):
  (f, s, fw, am, nx, ny) = p
  +vs = trim_all(ts, ts)
  +lx = P.low(ts, P.X{})
  +ly = P.low(ts, P.Y{})
  (yes_eq(P.filled(vs), P.filled(ts), filled_trim(ts, ts), f),
    yes_eq(P.separate(vs), P.separate(ts), separate_trim(ts, ts), s),
    few_eq(S.many(Game.Tile, vs), S.many(Game.Tile, ts), many_trim(ts, ts), fw),
    aims_trims(ts, ts, am),
    near_low(vs, P.X{}, lx, low_trim(ts, ts, P.X{}),
      yes_eq(near(vs, P.X{}, lx), near(ts, P.X{}, lx), near_trim(ts, ts, P.X{}, lx), nx)),
    near_low(vs, P.Y{}, ly, low_trim(ts, ts, P.Y{}),
      yes_eq(near(vs, P.Y{}, ly), near(ts, P.Y{}, ly), near_trim(ts, ts, P.Y{}, ly), ny)))

def moved_at(+vs: +List<Game.Tile>, p: Six(vs)) -> Six(P.moved(vs)):
  (f, s, fw, am, nx, ny) = p
  +dx = P.low(vs, P.X{})
  +dy = P.low(vs, P.Y{})
  +us = P.shift_all(vs, dx, dy)
  (yes_eq(P.filled(us), P.filled(vs), P.filled_shift(vs, dx, dy), f),
    yes_eq(P.separate(us), P.separate(vs), P.separate_shift(vs, dx, dy, P.low_floor(vs, P.X{}), P.low_floor(vs, P.Y{})), s),
    few_eq(S.many(Game.Tile, us), S.many(Game.Tile, vs), many_shift(vs, dx, dy), fw),
    aims_shifts(vs, dx, dy, P.low_floor(vs, P.X{}), P.low_floor(vs, P.Y{}), am),
    near_low(us, P.X{}, 0n, P.moved_low(vs, P.X{}), near_shift(vs, P.X{}, dx, dy, nx)),
    near_low(us, P.Y{}, 0n, P.moved_low(vs, P.Y{}), near_shift(vs, P.Y{}, dx, dy, ny)))

def norm_six(l: Game.Layout, +e: Yes(wvalid(l))) -> Six(P.tiles(wnorm(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      moved_at(trim_all(ts, ts), trimmed_at(ts, six(ts, e)))

def wkeep_valid_at(l: Game.Layout, +e: Yes(wvalid(l))) -> Yes(wvalid(wnorm(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      +l0 = {Game.Layout{w, h, ts} : Game.Layout}
      unsix(P.tiles(wnorm(l0)), norm_six(l0, e))

def wnormal_at(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +e: Yes(wvalid(Game.Layout{w, h, ts}))) ->
    Yes(wnormal(wnorm(Game.Layout{w, h, ts}))):
  +l0 = {Game.Layout{w, h, ts} : Game.Layout}
  +n = norm(l0)
  +m = wnorm(l0)
  +vs = trim_all(ts, ts)
  +dx = P.low(vs, P.X{})
  +dy = P.low(vs, P.Y{})
  +a = Nat.is_eq(P.header(P.X{}, m), Nat.min(P.w(m), 128n))
  +b = Nat.is_eq(P.header(P.Y{}, m), Nat.min(P.h(m), 128n))
  +c = Nat.is_eq(P.low(P.tiles(m), P.X{}), 0n)
  +d = Nat.is_eq(P.low(P.tiles(m), P.Y{}), 0n)
  +nt = neat(P.tiles(m), P.tiles(m))
  P.and_i(wvalid(m), Bool.and(wtight(m), nt), wkeep_valid_at(l0, e),
    P.and_i(wtight(m), nt,
      P.and_i(a, Bool.and(b, Bool.and(c, d)), A.is_eq_of_eq(Nat.min(P.w(m), 128n), Nat.min(P.w(m), 128n), {==}),
        P.and_i(b, Bool.and(c, d), A.is_eq_of_eq(Nat.min(P.h(m), 128n), Nat.min(P.h(m), 128n), {==}),
          P.and_i(c, d, A.is_eq_of_eq(P.low(P.tiles(m), P.X{}), 0n, P.normal_low(P.X{}, cull(l0))),
            A.is_eq_of_eq(P.low(P.tiles(m), P.Y{}), 0n, P.normal_low(P.Y{}, cull(l0)))))),
      shifts_neat(vs, vs, dx, dy, P.low_floor(vs, P.X{}), P.low_floor(vs, P.Y{}), P.low_floor(vs, P.X{}),
        P.low_floor(vs, P.Y{}), cull_neat(l0))))

def wis_normal_at(l: Game.Layout, +e: Yes(wvalid(l))) -> Yes(wnormal(wnorm(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      wnormal_at(w, h, ts, e)

def near_fits(us: +List<Game.Tile>, +a: P.Axis, +e: Yes(near(us, a, 0n))) -> Yes(fits16(us, a)):
  match us:
    case Nil{}:
      {==}
    case +t <> +r:
      +p = P.pos(a, t)
      Y.both(Y.fit(16n, p), fits16(r, a),
        %P.sub_zero(p) : Yes(Y.fit(16n, _))
        Y.and_left(Y.fit(16n, Nat.sub(p, 0n)), near(r, a, 0n), e),
        near_fits(r, a, Y.and_right(Y.fit(16n, Nat.sub(p, 0n)), near(r, a, 0n), e)))

def near_zero(+us: +List<Game.Tile>, +a: P.Axis, z: {P.low(us, a) == 0n : Nat}, e: Yes(near(us, a, P.low(us, a)))) ->
    Yes(near(us, a, 0n)):
  %z : Yes(near(us, a, _))
  e

def wfits_of(+w: Nat, +h: Nat, +us: +List<Game.Tile>, lw: Yes(Nat.is_le(w, 128n)), lh: Yes(Nat.is_le(h, 128n)),
    p: Six(us), +zx: {P.low(us, P.X{}) == 0n : Nat}, +zy: {P.low(us, P.Y{}) == 0n : Nat}) ->
    Yes(wfits(Game.Layout{w, h, us})):
  (f, s, fw, am, nx, ny) = p
  pack10(Nat.is_le(w, 128n), Nat.is_le(h, 128n), S.few(S.many(Game.Tile, us)), all_aims(us), fits16(us, P.X{}),
    fits16(us, P.Y{}), P.filled(us), Nat.is_eq(P.low(us, P.X{}), 0n), Nat.is_eq(P.low(us, P.Y{}), 0n), P.separate(us),
    (lw, lh, fw, am, near_fits(us, P.X{}, near_zero(us, P.X{}, zx, nx)), near_fits(us, P.Y{}, near_zero(us, P.Y{}, zy, ny)),
      f, A.is_eq_of_eq(P.low(us, P.X{}), 0n, zx), A.is_eq_of_eq(P.low(us, P.Y{}), 0n, zy), s))

def wnorm_fits_at(l: Game.Layout, +e: Yes(wvalid(l))) -> Yes(wfits(wnorm(l))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      +l0 = {Game.Layout{w, h, ts} : Game.Layout}
      +n = norm(l0)
      wfits_of(Nat.min(P.w(n), 128n), Nat.min(P.h(n), 128n), P.tiles(n), P.min_le_r(P.w(n), 128n),
        P.min_le_r(P.h(n), 128n), norm_six(l0, e), P.normal_low(P.X{}, cull(l0)), P.normal_low(P.Y{}, cull(l0)))

# The rest of what Lift.generate asks
# -----------------------------------

def wkeep_w_at(l: Game.Layout) -> {P.w(wnorm(l)) == P.w(l) : Nat}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      keep_w(Game.Layout{w, h, ts})

def wkeep_h_at(l: Game.Layout) -> {P.h(wnorm(l)) == P.h(l) : Nat}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      keep_h(Game.Layout{w, h, ts})

def wkeep_items_at(l: Game.Layout) -> {P.items(wnorm(l)) == P.items(l) : Nat}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      keep_items(Game.Layout{w, h, ts})

def six_separate(-ts: +List<Game.Tile>, p: Six(ts)) -> Yes(P.separate(ts)):
  (f, s, fw, am, nx, ny) = p
  s

# Every tile costs at most 14 items a cell, and separate tiles fit their box.
def wper_tile_at(l: Game.Layout, +e: Yes(wvalid(l))) -> Yes(Nat.is_le(P.items(l), Nat.mul(14n, Nat.mul(P.w(l), P.h(l))))):
  match l:
    case Game.Layout{+w, +h, +ts}:
      +sx = P.span(ts, P.X{})
      +sy = P.span(ts, P.Y{})
      paid(P.cost_sum(ts), sx, sy, 14n,
        Price.widen(P.cost_sum(ts), P.area_sum(ts), Nat.mul(sx, sy), 14n, Price.tiles_price(~14n, ~Price.per_tile, ts),
          P.packed(ts, six_separate(ts, six(ts, e)))))

def wide_round_at(l: Game.Layout, +ok: Yes(wfits(l))) -> {seen(wencode(l)) == Some{l} : Print()}:
  match l:
    case Game.Layout{+w, +h, +ts}:
      wround(Game.Layout{w, h, ts}, ok)

# Lift.generate with the wide forms
# ---------------------------------

law wgenerate:
  for ~R: Data
  for ~runs: R -> Game.Layout -> Nat -> Type
  for ~keep: @r:R -> @l:Game.Layout -> @n:Nat -> Yes(wvalid(l)) -> runs(r, l, n) -> runs(r, wnorm(l), n)
  for ~search: @r:R -> @a:Nat -> @n:Nat -> @c:Nat ->
    G.decide(Lift.found(Game.Layout, R, l => wnormal(l), l => wvalid(l), runs, P.w, P.h, P.items, r, a, n, c))
  for +r: R
  for +area: Nat
  for +count: Nat
  for +cost: Nat
  for positive: Yes(Nat.is_lt(0n, area))
  for start: Lift.possible(Game.Layout, R, l => wvalid(l), runs, P.w, P.h, P.items, r, area, count, cost)
  Opt.result(R, r, x => Lift.placed(Game.Layout, seen, l => wvalid(l), x),
    r => x => n => Lift.serves(Game.Layout, R, seen, runs, r, x, n),
    x => Lift.tally(Game.Layout, seen, P.w, 0n, x), x => Lift.tally(Game.Layout, seen, P.h, 0n, x),
    x => Lift.tally(Game.Layout, seen, P.items, 0n, x))

def wgenerate(R, runs, keep, search, r, area, count, cost, positive, start):
  Lift.generate(~Game.Layout, ~R, ~seen, ~wencode, ~(+l => wfits(l)), ~(l => +ok => wide_round_at(l, ok)),
    ~(+l => wvalid(l)), ~runs, ~P.w, ~P.h, ~P.items, ~(+l => wnorm(l)), ~(+l => wnormal(l)),
    ~(l => +ok => wis_normal_at(l, ok)), ~(l => +ok => wnorm_fits_at(l, ok)), ~(l => +ok => wkeep_valid_at(l, ok)),
    ~keep, ~(l => ok => wkeep_w_at(l)), ~(l => ok => wkeep_h_at(l)), ~(l => ok => wkeep_items_at(l)), ~14n,
    ~(l => +ok => wper_tile_at(l, ok)), ~search, r, area, count, cost, positive, start)

# From wide-valid files to every file
# -----------------------------------

def lift_legal(+y: +List<U32>,
    legal: Lift.placed(Game.Layout, decode, l => some_block(l), y) & Full(seen(y))) ->
    Lift.placed(Game.Layout, seen, l => wvalid(l), y) & Full(seen(y)):
  (some, full) = legal
  (placed_wide(y, some), full)

def wwiden(-R: Data, -runs: R -> Game.Layout -> Nat -> Type, -r: R,
    e: Best(R, r, x => Lift.placed(Game.Layout, seen, l => wvalid(l), x), runs)) -> Real(R, r, runs):
  (+x, +n, pos, (ok, full), works, space, best) = e
  (x, n, pos, (legal_wide(decode(x), ok), full), works, space,
    +y => +k => +copies => legal => works_y => best(y, k, copies, lift_legal(y, legal), works_y))

# The whole theorem: the answer beats every file that decodes and holds a
# block, each judged on what it builds, for a first blueprint of any area.
law generate_all:
  for ~R: Data
  for ~runs: R -> Game.Layout -> Nat -> Type
  for ~keep: @r:R -> @l:Game.Layout -> @n:Nat -> Yes(wvalid(l)) -> runs(r, l, n) -> runs(r, wnorm(l), n)
  for ~search: @r:R -> @a:Nat -> @n:Nat -> @c:Nat ->
    G.decide(Lift.found(Game.Layout, R, l => wnormal(l), l => wvalid(l), runs, P.w, P.h, P.items, r, a, n, c))
  for +r: R
  for +area: Nat
  for +count: Nat
  for +cost: Nat
  for positive: Yes(Nat.is_lt(0n, area))
  for start: Lift.possible(Game.Layout, R, l => wvalid(l), runs, P.w, P.h, P.items, r, area, count, cost)
  Opt.result(R, r, x => Lift.placed(Game.Layout, decode, l => some_block(l), x),
    r => x => n => Lift.serves(Game.Layout, R, seen, runs, r, x, n),
    x => Lift.tally(Game.Layout, seen, P.w, 0n, x), x => Lift.tally(Game.Layout, seen, P.h, 0n, x),
    x => Lift.tally(Game.Layout, seen, P.items, 0n, x))

def generate_all(R, runs, keep, search, r, area, count, cost, positive, start):
  wwiden(R, runs, r, wgenerate(~R, ~runs, ~keep, ~search, r, area, count, cost, positive, start))

# The kernel checks a template only where something instantiates it. Nothing
# runs in this smallest model, so the search is empty and no seed exists.
def idle_search(-r: Unit, -a: Nat, -n: Nat, -c: Nat,
    e: Lift.found(Game.Layout, Unit, l => wnormal(l), l => wvalid(l), idle, P.w, P.h, P.items, r, a, n, c)) -> Empty:
  (l, in, pos, ok, works, rest) = e
  works

def nothing(+area: Nat, +count: Nat, +cost: Nat, positive: Yes(Nat.is_lt(0n, area)),
    start: Lift.possible(Game.Layout, Unit, l => wvalid(l), idle, P.w, P.h, P.items, Unit{}, area, count, cost)) ->
    Real(Unit, Unit{}, idle):
  generate_all(~Unit, ~idle, ~(r => l => n => ok => works => Empty.absurd(Empty, works)),
    ~(r => a => n => c => Inr{e => idle_search(r, a, n, c, e)}), Unit{}, area, count, cost,
    positive, start)

# Seeds for `generate_all`
# ------------------------
#
# `valid` allows dead links too long for any file, but normalizing drops them.
# A first blueprint found among `valid` layouts therefore serves `generate_all`
# once normalized.

def filled_of(+l: Game.Layout, +p: Yes(P.placeable(l))) -> Yes(some_block(l)):
  P.and_l(P.filled(P.tiles(l)), Bool.and(Nat.is_le(P.w(l), 128n),
    Bool.and(Nat.is_le(P.h(l), 128n), P.separate(P.tiles(l)))), p)

def normal_fits_all(+l: Game.Layout, +e: Yes(normal(l))) -> Yes(fits(l)):
  P.and_i(S.in_range(l), P.separate(P.tiles(l)), normal_fits(l, e), normal_separate(l, e))

def normal_placed(+l: Game.Layout, +e: Yes(normal(l))) ->
    Lift.placed(Game.Layout, decode, x => some_block(x), encode(l)):
  %Equal.sym(Print(), decode(encode(l)), Some{l}, round(l, normal_fits(l, e))) :
    Lift.holds(Game.Layout, x => Yes(some_block(x)), _)
  normal_parts(Yes(some_block(l)), l, e, +v => n => w => filled_of(l, P.valid_placeable(l, v)))

def wvalid_of(+l: Game.Layout, m: Print(), +same: {m == Some{l} : Print()},
    e: Lift.holds(Game.Layout, x => Yes(wvalid(x)), m)) -> Yes(wvalid(l)):
  %Equal.sym(Print(), Some{l}, m, Equal.sym(Print(), m, Some{l}, same)) :
    Lift.holds(Game.Layout, x => Yes(wvalid(x)), _)
  e

def normal_wvalid(+l: Game.Layout, +e: Yes(normal(l))) -> Yes(wvalid(l)):
  wvalid_of(l, seen(encode(l)), seen_round(l, normal_fits_all(l, e)),
    placed_wide(encode(l), normal_placed(l, e)))

law norm_wvalid:
  for +l: Game.Layout
  for +e: Yes(valid(l))
  Yes(wvalid(norm(l)))

def norm_wvalid(l, e):
  normal_wvalid(norm(l), is_normal(l, e))
