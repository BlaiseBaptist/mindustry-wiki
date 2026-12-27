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

# The whole theorem: the answer beats every file that decodes and holds a
# block, each judged on what it builds. It needs a first blueprint whose span
# is at most 128.
law generate_all:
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

def generate_all(R, runs, keep, search, r, area, count, cost, positive, small, start):
  widen(R, runs, r, generate(~R, ~(r => l => n => capped(R, runs, r, l, n)),
    ~(r => +l => +n => ok => works => capped_keep(R, runs, r, l, n, x => keep(r, l, n, ok, x), works)),
    ~(r => +a => +n => c => capped_search(R, runs, r, a, n, c, A.le_or_gt(Laws.span(a, n), 128n),
      search(r, a, n, c))),
    r, area, count, cost, positive, capped_start(R, runs, r, area, count, cost, small, start)))

# The kernel checks a template only where something instantiates it. Nothing
# runs in this smallest model, so the search is empty and no seed exists.
def idle(r: Unit, l: Game.Layout, n: Nat) -> Type:
  Empty

def idle_search(-r: Unit, -a: Nat, -n: Nat, -c: Nat, e: Found(Unit, idle, r, a, n, c)) -> Empty:
  (l, in, pos, ok, works, rest) = e
  works

def nothing(+area: Nat, +count: Nat, +cost: Nat, positive: Yes(Nat.is_lt(0n, area)),
    small: Yes(Nat.is_le(Laws.span(area, count), 128n)),
    start: Lift.possible(Game.Layout, Unit, l => valid(l), idle, P.w, P.h, P.items, Unit{}, area, count, cost)) ->
    Best(Unit, Unit{}, x => Lift.placed(Game.Layout, decode, l => some_block(l), x), idle):
  generate_all(~Unit, ~idle, ~(r => l => n => ok => works => Empty.absurd(Empty, works)),
    ~(r => a => n => c => Inr{e => idle_search(r, a, n, c, e)}), Unit{}, area, count, cost, positive,
    small, start)
