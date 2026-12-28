import Base
import ./Game.bend as Game
import ./Arith.bend as A
import ./Place.bend as P
import ../Objective.bend as Laws

# What a print with overlapping tiles becomes when a player places it, and why
# neither such a print nor one longer than 128 can beat a small seed.
#
# From Mindustry v160.9, for a paste on clear ground with desktop controls:
# - Schematics.toPlans sorts the plans by schematicPriority. The sort is stable
#   and only nodes have a lower priority, so they go last.
# - InputHandler.flushPlans takes the plans in that order and checks each one
#   against the plans already queued, before anything is built (validPlace).
#   A plan that overlaps a queued one is skipped, unless its block can replace
#   the other's and both have the same position.
# - BuilderComp.addBuild then removes the queued plan at that position.
# So the plans left in the queue never overlap, and all of them get built.

def Yes(b: Bool) -> Data:
  P.Yes(b)

def put(b: Bool, t: Game.Tile, ts: +List<Game.Tile>) -> +List<Game.Tile>:
  match b:
    case False{}:
      ts
    case True{}:
      t <> ts

def is_node(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{Game.Node{}, x, y, r, ls}:
      True{}
    case Game.Tile{b, x, y, r, ls}:
      False{}

def is_belt(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{Game.Conveyor{}, x, y, r, ls}:
      True{}
    case Game.Tile{Game.Titanium{}, x, y, r, ls}:
      True{}
    case Game.Tile{b, x, y, r, ls}:
      False{}

# Block.canReplace for this block set. Both belts are in the transportation
# group and rotate, so a belt replaces any belt, its own kind too, whatever the
# rotations. Smelters have no group, and neither they nor nodes rotate, so they
# don't even replace their own kind.
def replaces(t: Game.Tile, u: Game.Tile) -> Bool:
  Bool.and(is_belt(t), is_belt(u))

def same_place(+t: Game.Tile, +u: Game.Tile) -> Bool:
  Bool.and(Nat.is_eq(P.pos(P.X{}, t), P.pos(P.X{}, u)),
    Nat.is_eq(P.pos(P.Y{}, t), P.pos(P.Y{}, u)))

# validPlace for t against one queued plan u.
def lands(+t: Game.Tile, +u: Game.Tile) -> Bool:
  Bool.or(Bool.not(P.overlap(t, u)), Bool.and(replaces(t, u), same_place(t, u)))

def fits(queue: +List<Game.Tile>, +t: Game.Tile) -> Bool:
  match queue:
    case Nil{}:
      True{}
    case +u <> us:
      Bool.and(lands(t, u), fits(us, t))

# Smelters and belts.
def early(ts: +List<Game.Tile>) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case +t <> us:
      put(Bool.not(is_node(t)), t, early(us))

# Whether a later early plan took the position of t.
def replaced(us: +List<Game.Tile>, +t: Game.Tile) -> Bool:
  match us:
    case Nil{}:
      False{}
    case +u <> r:
      Bool.or(Bool.and(Bool.not(is_node(u)), same_place(u, t)), replaced(r, t))

def queued(+t: Game.Tile, +queue: +List<Game.Tile>) -> Bool:
  Bool.and(Bool.not(is_node(t)), fits(queue, t))

def stays(+t: Game.Tile, queue: +List<Game.Tile>, rest: +List<Game.Tile>) -> Bool:
  Bool.or(is_node(t), Bool.and(fits(queue, t), Bool.not(replaced(rest, t))))

def close(+t: Game.Tile, queue: +List<Game.Tile>, +rest: +List<Game.Tile>) -> +List<Game.Tile>:
  put(stays(t, queue, rest), t, rest)

# The early plans that survive. Nodes wait in their list positions. The queue
# keeps replaced plans, as the game's plan tree does. This changes nothing: the
# replacement covers the same cell and is a belt too.
def first(ts: +List<Game.Tile>, +queue: +List<Game.Tile>) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case +t <> us:
      close(t, queue, first(us, put(queued(t, queue), t, queue)))

# Early tiles stay. A node stays if it clears everything kept before it and
# every early tile after it, since those were queued before any node.
def clears(+t: Game.Tile, queue: +List<Game.Tile>, us: +List<Game.Tile>) -> Bool:
  Bool.or(Bool.not(is_node(t)), Bool.and(P.apart(queue, t), P.apart(early(us), t)))

def second(ts: +List<Game.Tile>, +queue: +List<Game.Tile>) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case +t <> +us:
      put(clears(t, queue, us), t, second(us, put(clears(t, queue, us), t, queue)))

def survivors(ts: +List<Game.Tile>) -> +List<Game.Tile>:
  second(first(ts, Nil{}), Nil{})

# The surviving tiles, in the order of the file. Their links are positions, so
# they stay as they are and mean whatever stands there now. The links of a
# skipped or replaced tile are gone with it.
def built(l: Game.Layout) -> Game.Layout:
  match l:
    case Game.Layout{w, h, ts}:
      Game.Layout{w, h, survivors(ts)}

# Booleans

def or_l(a: Bool, -b: Bool, e: Yes(a)) -> Yes(Bool.or(a, b)):
  match a:
    case False{}:
      Empty.absurd(Yes(b), A.false_true(e))
    case True{}:
      {==}

def or_r(a: Bool, -b: Bool, e: Yes(b)) -> Yes(Bool.or(a, b)):
  match a:
    case False{}:
      e
    case True{}:
      {==}

def and_comm(a: Bool, b: Bool) -> {Bool.and(a, b) == Bool.and(b, a) : Bool}:
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      {==}
    case True{} False{}:
      {==}
    case True{} True{}:
      {==}

def cross_comm(+a: P.Axis, +t: Game.Tile, +u: Game.Tile) ->
    {P.cross(a, t, u) == P.cross(a, u, t) : Bool}:
  and_comm(Nat.is_lt(P.pos(a, t), P.edge(a, u)), Nat.is_lt(P.pos(a, u), P.edge(a, t)))

def overlap_comm(+t: Game.Tile, +u: Game.Tile) -> {P.overlap(t, u) == P.overlap(u, t) : Bool}:
  %cross_comm(P.X{}, t, u) : {P.overlap(t, u) == Bool.and(_, P.cross(P.Y{}, u, t)) : Bool}
  %cross_comm(P.Y{}, t, u) : {P.overlap(t, u) == Bool.and(P.cross(P.X{}, t, u), _) : Bool}
  {==}

def flip(+t: Game.Tile, +u: Game.Tile, e: Yes(Bool.not(P.overlap(t, u)))) ->
    Yes(Bool.not(P.overlap(u, t))):
  %overlap_comm(t, u) : {Bool.not(_) == True{} : Bool}
  e

# Tiles at one position overlap.

def meet(+p: Nat, +q: Nat, +s: Nat, +r: Nat, +e: {p == q : Nat}, ps: Yes(Nat.is_lt(0n, s)),
    pr: Yes(Nat.is_lt(0n, r))) -> Yes(P.crosses(p, s, q, r)):
  %e : {P.crosses(p, s, _, r) == True{} : Bool}
  P.and_i(Nat.is_lt(p, Nat.add(p, r)), Nat.is_lt(p, Nat.add(p, s)),
    P.add_pos(p, r, pr), P.add_pos(p, s, ps))

def place_overlap(+t: Game.Tile, +u: Game.Tile, +e: Yes(same_place(t, u))) -> Yes(P.overlap(t, u)):
  P.and_i(P.cross(P.X{}, t, u), P.cross(P.Y{}, t, u),
    meet(P.pos(P.X{}, t), P.pos(P.X{}, u), P.extent(t), P.extent(u),
      A.eq_of_is_eq(P.pos(P.X{}, t), P.pos(P.X{}, u),
        P.and_l(Nat.is_eq(P.pos(P.X{}, t), P.pos(P.X{}, u)),
          Nat.is_eq(P.pos(P.Y{}, t), P.pos(P.Y{}, u)), e)),
      P.extent_pos(t), P.extent_pos(u)),
    meet(P.pos(P.Y{}, t), P.pos(P.Y{}, u), P.extent(t), P.extent(u),
      A.eq_of_is_eq(P.pos(P.Y{}, t), P.pos(P.Y{}, u),
        P.and_r(Nat.is_eq(P.pos(P.X{}, t), P.pos(P.X{}, u)),
          Nat.is_eq(P.pos(P.Y{}, t), P.pos(P.Y{}, u)), e)),
      P.extent_pos(t), P.extent_pos(u)))

# Part of a print: some tiles left out, the rest in order. Every way to place
# a print yields a part of it, so these bounds don't depend on built.

def Part(ts: +List<Game.Tile>, us: +List<Game.Tile>) -> Type:
  match ts:
    case Nil{}:
      {us == Nil{} : +List<Game.Tile>}
    case t <> r:
      Part(r, us) | (&vs: +List<Game.Tile> -> ({us == t <> vs : +List<Game.Tile>} & Part(r, vs)))

def part_put(b: Bool, -t: Game.Tile, -ts: +List<Game.Tile>, us: +List<Game.Tile>,
    p: Part(ts, us)) -> Part(t <> ts, put(b, t, us)):
  match b:
    case False{}:
      Inl{p}
    case True{}:
      Inr{(us, ({==}, p))}

def part_floor(ts: +List<Game.Tile>, -us: +List<Game.Tile>, +a: P.Axis, +d: Nat, p: Part(ts, us),
    +f: Yes(P.floor(ts, a, d))) -> Yes(P.floor(us, a, d)):
  match ts:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, us, Nil{}, p) : {P.floor(_, a, d) == True{} : Bool}
      {==}
    case +t <> +r:
      match p:
        case Inl{q}:
          part_floor(r, us, a, d, q, P.and_r(Nat.is_le(d, P.pos(a, t)), P.floor(r, a, d), f))
        case Inr{(vs, e, q)}:
          %Equal.sym(+List<Game.Tile>, us, t <> vs, e) : {P.floor(_, a, d) == True{} : Bool}
          P.and_i(Nat.is_le(d, P.pos(a, t)), P.floor(vs, a, d),
            P.and_l(Nat.is_le(d, P.pos(a, t)), P.floor(r, a, d), f),
            part_floor(r, vs, a, d, q, P.and_r(Nat.is_le(d, P.pos(a, t)), P.floor(r, a, d), f)))

def part_roof(ts: +List<Game.Tile>, -us: +List<Game.Tile>, +a: P.Axis, +d: Nat, p: Part(ts, us),
    +f: Yes(P.roof(ts, a, d))) -> Yes(P.roof(us, a, d)):
  match ts:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, us, Nil{}, p) : {P.roof(_, a, d) == True{} : Bool}
      {==}
    case +t <> +r:
      match p:
        case Inl{q}:
          part_roof(r, us, a, d, q, P.and_r(Nat.is_le(P.edge(a, t), d), P.roof(r, a, d), f))
        case Inr{(vs, e, q)}:
          %Equal.sym(+List<Game.Tile>, us, t <> vs, e) : {P.roof(_, a, d) == True{} : Bool}
          P.and_i(Nat.is_le(P.edge(a, t), d), P.roof(vs, a, d),
            P.and_l(Nat.is_le(P.edge(a, t), d), P.roof(r, a, d), f),
            part_roof(r, vs, a, d, q, P.and_r(Nat.is_le(P.edge(a, t), d), P.roof(r, a, d), f)))

law part_items:
  for ts: +List<Game.Tile>
  for +us: +List<Game.Tile>
  for p: Part(ts, us)
  Yes(Nat.is_le(P.cost_sum(us), P.cost_sum(ts)))

def part_items(ts, us, p):
  match ts:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, us, Nil{}, p) : {Nat.is_le(P.cost_sum(_), 0n) == True{} : Bool}
      {==}
    case +t <> +r:
      match p:
        case Inl{q}:
          A.le_trans(P.cost_sum(us), P.cost_sum(r), Nat.add(P.price(t), P.cost_sum(r)),
            part_items(r, us, q), A.le_add_l(P.price(t), P.cost_sum(r)))
        case Inr{(+vs, e, q)}:
          %Equal.sym(+List<Game.Tile>, us, t <> vs, e) :
            {Nat.is_le(P.cost_sum(_), P.cost_sum(t <> r)) == True{} : Bool}
          A.add_le_add_l(P.price(t), P.cost_sum(vs), P.cost_sum(r), part_items(r, vs, q))

def low_most(+ts: +List<Game.Tile>, +a: P.Axis, +d: Nat, f: Yes(P.floor(ts, a, d)),
    x: P.LowTouch(ts, a, P.low(ts, a))) -> Yes(Nat.is_le(d, P.low(ts, a))):
  (t, m, e) = x
  %e : {Nat.is_le(d, _) == True{} : Bool}
  P.floor_at(ts, a, d, t, f, m)

law part_low:
  for +ts: +List<Game.Tile>
  for +us: +List<Game.Tile>
  for +a: P.Axis
  for p: Part(ts, us)
  for f: Yes(P.filled(us))
  Yes(Nat.is_le(P.low(ts, a), P.low(us, a)))

def part_low(ts, us, a, p, f):
  low_most(us, a, P.low(ts, a), part_floor(ts, us, a, P.low(ts, a), p, P.low_floor(ts, a)),
    P.low_touch(us, a, f))

law part_high:
  for +ts: +List<Game.Tile>
  for +us: +List<Game.Tile>
  for +a: P.Axis
  for p: Part(ts, us)
  Yes(Nat.is_le(P.high(us, a), P.high(ts, a)))

def part_high(ts, us, a, p):
  P.high_least(us, a, P.high(ts, a), part_roof(ts, us, a, P.high(ts, a), p, P.high_roof(ts, a)))

# a - c <= b - d
def sub_mono(+d: Nat, +c: Nat, +a: Nat, +b: Nat, dc: Yes(Nat.is_le(d, c)),
    ab: Yes(Nat.is_le(a, b))) -> Yes(Nat.is_le(Nat.sub(a, c), Nat.sub(b, d))):
  match d c a b:
    case 0n _ _ _:
      %Equal.sym(Nat, Nat.sub(b, 0n), b, P.sub_zero(b)) :
        {Nat.is_le(Nat.sub(a, c), _) == True{} : Bool}
      A.le_trans(Nat.sub(a, c), a, b, P.sub_le(a, c), ab)
    case 1n++e 0n _ _:
      Empty.absurd(Yes(Nat.is_le(Nat.sub(a, 0n), Nat.sub(b, 1n+e))), A.false_true(dc))
    case 1n++e 1n++k 0n _:
      A.zero_le(Nat.sub(b, 1n+e))
    case 1n++e 1n++k 1n++p 0n:
      Empty.absurd(Yes(Nat.is_le(Nat.sub(p, k), 0n)), A.false_true(ab))
    case 1n++e 1n++k 1n++p 1n++q:
      sub_mono(e, k, p, q, dc, ab)

# p and q are the same proof: a Part can be used only once.
def part_span(+ts: +List<Game.Tile>, +us: +List<Game.Tile>, +a: P.Axis, p: Part(ts, us),
    q: Part(ts, us), f: Yes(P.filled(us))) -> Yes(Nat.is_le(P.span(us, a), P.span(ts, a))):
  sub_mono(P.low(ts, a), P.low(us, a), P.high(us, a), P.high(ts, a),
    part_low(ts, us, a, p, f), part_high(ts, us, a, q))

def part_cons(-t: Game.Tile, -r: +List<Game.Tile>, -ws: +List<Game.Tile>, -vs: +List<Game.Tile>,
    q: Part(t <> ws, vs), k: @-ys:+List<Game.Tile> -> Part(ws, ys) -> Part(r, ys)) ->
    Part(t <> r, vs):
  match q:
    case Inl{y}:
      Inl{k(vs, y)}
    case Inr{(ys, e, y)}:
      Inr{(ys, (e, k(ys, y)))}

def part_trans(ts: +List<Game.Tile>, -us: +List<Game.Tile>, -vs: +List<Game.Tile>, p: Part(ts, us),
    q: Part(us, vs)) -> Part(ts, vs):
  match ts:
    case Nil{}:
      %p : Part(_, vs)
      q
    case t <> +r:
      match p:
        case Inl{x}:
          Inl{part_trans(r, us, vs, x, q)}
        case Inr{(ws, e, x)}:
          part_cons(t, r, ws, vs, (%e : Part(_, vs); q), ys => y => part_trans(r, ws, ys, x, y))

def first_part(ts: +List<Game.Tile>, +queue: +List<Game.Tile>) -> Part(ts, first(ts, queue)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      part_put(stays(t, queue, first(us, put(queued(t, queue), t, queue))), t, us,
        first(us, put(queued(t, queue), t, queue)),
        first_part(us, put(queued(t, queue), t, queue)))

def second_part(ts: +List<Game.Tile>, +queue: +List<Game.Tile>) -> Part(ts, second(ts, queue)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      part_put(clears(t, queue, us), t, us, second(us, put(clears(t, queue, us), t, queue)),
        second_part(us, put(clears(t, queue, us), t, queue)))

def survivors_part(+ts: +List<Game.Tile>) -> Part(ts, survivors(ts)):
  part_trans(ts, first(ts, Nil{}), survivors(ts), first_part(ts, Nil{}),
    second_part(first(ts, Nil{}), Nil{}))

def tiles_built(l: Game.Layout) ->
    {P.tiles(built(l)) == survivors(P.tiles(l)) : +List<Game.Tile>}:
  match l:
    case Game.Layout{w, h, ts}:
      {==}

law built_part:
  for +l: Game.Layout
  Part(P.tiles(l), P.tiles(built(l)))

def built_part(l):
  %Equal.sym(+List<Game.Tile>, P.tiles(built(l)), survivors(P.tiles(l)), tiles_built(l)) :
    Part(P.tiles(l), _)
  survivors_part(P.tiles(l))

# No overlap among the early survivors

# Every tile of us was accepted by a queue that held t.
def past(us: +List<Game.Tile>, +t: Game.Tile) -> Bool:
  match us:
    case Nil{}:
      True{}
    case +u <> r:
      Bool.and(lands(u, t), past(r, t))

def all_fit(us: +List<Game.Tile>, +queue: +List<Game.Tile>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case +u <> r:
      Bool.and(fits(queue, u), all_fit(r, queue))

def fit_old(us: +List<Game.Tile>, +t: Game.Tile, +queue: +List<Game.Tile>,
    +e: Yes(all_fit(us, t <> queue))) -> Yes(all_fit(us, queue)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(fits(queue, u), all_fit(r, queue),
        P.and_r(lands(u, t), fits(queue, u),
          P.and_l(fits(t <> queue, u), all_fit(r, t <> queue), e)),
        fit_old(r, t, queue, P.and_r(fits(t <> queue, u), all_fit(r, t <> queue), e)))

def fit_new(us: +List<Game.Tile>, +t: Game.Tile, +queue: +List<Game.Tile>,
    +e: Yes(all_fit(us, t <> queue))) -> Yes(past(us, t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(lands(u, t), past(r, t),
        P.and_l(lands(u, t), fits(queue, u),
          P.and_l(fits(t <> queue, u), all_fit(r, t <> queue), e)),
        fit_new(r, t, queue, P.and_r(fits(t <> queue, u), all_fit(r, t <> queue), e)))

# u was accepted next to t and is not at its position.
def beside(no: Bool, can: Bool, same: Bool, e: Yes(Bool.or(no, Bool.and(can, same))),
    n: Yes(Bool.not(same))) -> Yes(no):
  match no can same:
    case True{} _ _:
      {==}
    case False{} False{} _:
      e
    case False{} True{} False{}:
      e
    case False{} True{} True{}:
      n

def nor_l(a: Bool, -b: Bool, e: Yes(Bool.not(Bool.or(a, b)))) -> Yes(Bool.not(a)):
  match a:
    case False{}:
      {==}
    case True{}:
      e

def nor_r(a: Bool, -b: Bool, e: Yes(Bool.not(Bool.or(a, b)))) -> Yes(Bool.not(b)):
  match a:
    case False{}:
      e
    case True{}:
      Empty.absurd(Yes(Bool.not(b)), A.false_true(e))

def apart_step(node: Bool, +u: Game.Tile, +r: +List<Game.Tile>, +t: Game.Tile,
    +e: Yes(past(put(Bool.not(node), u, early(r)), t)),
    +n: Yes(Bool.not(Bool.or(Bool.and(Bool.not(node), same_place(u, t)), replaced(r, t)))),
    ih: Yes(past(early(r), t)) -> Yes(Bool.not(replaced(r, t))) -> Yes(P.apart(early(r), t))) ->
    Yes(P.apart(put(Bool.not(node), u, early(r)), t)):
  match node:
    case True{}:
      ih(e, n)
    case False{}:
      P.and_i(Bool.not(P.overlap(t, u)), P.apart(early(r), t),
        flip(u, t, beside(Bool.not(P.overlap(u, t)), replaces(u, t), same_place(u, t),
          P.and_l(lands(u, t), past(early(r), t), e),
          nor_l(same_place(u, t), replaced(r, t), n))),
        ih(P.and_r(lands(u, t), past(early(r), t), e), nor_r(same_place(u, t), replaced(r, t), n)))

def past_apart(us: +List<Game.Tile>, +t: Game.Tile, +e: Yes(past(early(us), t)),
    +n: Yes(Bool.not(replaced(us, t)))) -> Yes(P.apart(early(us), t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      apart_step(is_node(u), u, r, t, e, n, x => y => past_apart(r, t, x, y))

def early_put(b: Bool, +t: Game.Tile, -us: +List<Game.Tile>) ->
    {early(put(b, t, us)) == put(Bool.and(b, Bool.not(is_node(t))), t, early(us)) :
      +List<Game.Tile>}:
  match b:
    case False{}:
      {==}
    case True{}:
      {==}

def First(+us: +List<Game.Tile>, +queue: +List<Game.Tile>) -> Data:
  Yes(Bool.and(all_fit(us, queue), P.separate(us)))

# node, fit and gone stand for is_node(t), fits(queue, t) and replaced(rest, t).
def first_step(node: Bool, fit: Bool, gone: Bool, +t: Game.Tile, +queue: +List<Game.Tile>,
    +us: +List<Game.Tile>, f: {fits(queue, t) == fit : Bool},
    +ih: First(us, put(Bool.and(Bool.not(node), fit), t, queue)),
    ap: Yes(past(us, t)) -> Yes(Bool.not(gone)) -> Yes(P.apart(us, t))) ->
    First(put(Bool.and(Bool.or(node, Bool.and(fit, Bool.not(gone))), Bool.not(node)), t, us),
      queue):
  match node fit gone:
    case True{} _ _:
      ih
    case False{} False{} _:
      ih
    case False{} True{} True{}:
      P.and_i(all_fit(us, queue), P.separate(us),
        fit_old(us, t, queue, P.and_l(all_fit(us, t <> queue), P.separate(us), ih)),
        P.and_r(all_fit(us, t <> queue), P.separate(us), ih))
    case False{} True{} False{}:
      P.and_i(Bool.and(fits(queue, t), all_fit(us, queue)),
        Bool.and(P.apart(us, t), P.separate(us)),
        P.and_i(fits(queue, t), all_fit(us, queue), f,
          fit_old(us, t, queue, P.and_l(all_fit(us, t <> queue), P.separate(us), ih))),
        P.and_i(P.apart(us, t), P.separate(us),
          ap(fit_new(us, t, queue, P.and_l(all_fit(us, t <> queue), P.separate(us), ih)), {==}),
          P.and_r(all_fit(us, t <> queue), P.separate(us), ih)))

def first_ok(ts: +List<Game.Tile>, +queue: +List<Game.Tile>) ->
    First(early(first(ts, queue)), queue):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      +rest = first(us, put(queued(t, queue), t, queue))
      %Equal.sym(+List<Game.Tile>, early(put(stays(t, queue, rest), t, rest)),
        put(Bool.and(stays(t, queue, rest), Bool.not(is_node(t))), t, early(rest)),
        early_put(stays(t, queue, rest), t, rest)) : First(_, queue)
      first_step(is_node(t), fits(queue, t), replaced(rest, t), t, queue, early(rest), {==},
        first_ok(us, put(queued(t, queue), t, queue)), x => y => past_apart(rest, t, x, y))

# No overlap once the nodes are placed

def all_clear(us: +List<Game.Tile>, +queue: +List<Game.Tile>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case +u <> r:
      Bool.and(P.apart(queue, u), all_clear(r, queue))

def clear_push(us: +List<Game.Tile>, +t: Game.Tile, +queue: +List<Game.Tile>,
    +x: Yes(P.apart(us, t)), +e: Yes(all_clear(us, queue))) -> Yes(all_clear(us, t <> queue)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(P.apart(t <> queue, u), all_clear(r, t <> queue),
        P.and_i(Bool.not(P.overlap(u, t)), P.apart(queue, u),
          flip(t, u, P.and_l(Bool.not(P.overlap(t, u)), P.apart(r, t), x)),
          P.and_l(P.apart(queue, u), all_clear(r, queue), e)),
        clear_push(r, t, queue, P.and_r(Bool.not(P.overlap(t, u)), P.apart(r, t), x),
          P.and_r(P.apart(queue, u), all_clear(r, queue), e)))

def clear_new(us: +List<Game.Tile>, +t: Game.Tile, +queue: +List<Game.Tile>,
    +e: Yes(all_clear(us, t <> queue))) -> Yes(P.apart(us, t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(Bool.not(P.overlap(t, u)), P.apart(r, t),
        flip(u, t, P.and_l(Bool.not(P.overlap(u, t)), P.apart(queue, u),
          P.and_l(P.apart(t <> queue, u), all_clear(r, t <> queue), e))),
        clear_new(r, t, queue, P.and_r(P.apart(t <> queue, u), all_clear(r, t <> queue), e)))

def clear_old(us: +List<Game.Tile>, +t: Game.Tile, +queue: +List<Game.Tile>,
    +e: Yes(all_clear(us, t <> queue))) -> Yes(all_clear(us, queue)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(P.apart(queue, u), all_clear(r, queue),
        P.and_r(Bool.not(P.overlap(u, t)), P.apart(queue, u),
          P.and_l(P.apart(t <> queue, u), all_clear(r, t <> queue), e)),
        clear_old(r, t, queue, P.and_r(P.apart(t <> queue, u), all_clear(r, t <> queue), e)))

def tail_sep(b: Bool, +t: Game.Tile, +us: +List<Game.Tile>, e: Yes(P.separate(put(b, t, us)))) ->
    Yes(P.separate(us)):
  match b:
    case False{}:
      e
    case True{}:
      P.and_r(P.apart(us, t), P.separate(us), e)

def tail_clear(b: Bool, +t: Game.Tile, +us: +List<Game.Tile>, +queue: +List<Game.Tile>,
    e: Yes(all_clear(put(b, t, us), queue))) -> Yes(all_clear(us, queue)):
  match b:
    case False{}:
      e
    case True{}:
      P.and_r(P.apart(queue, t), all_clear(us, queue), e)

# A tile that stays clears both the queue and the early tiles after it.
def kept_clear(node: Bool, +t: Game.Tile, +us: +List<Game.Tile>, +queue: +List<Game.Tile>,
    s: Yes(P.separate(put(Bool.not(node), t, us))),
    c: Yes(all_clear(put(Bool.not(node), t, us), queue)),
    k: Yes(Bool.or(Bool.not(node), Bool.and(P.apart(queue, t), P.apart(us, t))))) ->
    Yes(Bool.and(P.apart(queue, t), P.apart(us, t))):
  match node:
    case True{}:
      k
    case False{}:
      P.and_i(P.apart(queue, t), P.apart(us, t),
        P.and_l(P.apart(queue, t), all_clear(us, queue), c),
        P.and_l(P.apart(us, t), P.separate(us), s))

def next_clear(b: Bool, +t: Game.Tile, +us: +List<Game.Tile>, +queue: +List<Game.Tile>,
    c: Yes(all_clear(us, queue)), k: Yes(b) -> Yes(Bool.and(P.apart(queue, t), P.apart(us, t)))) ->
    Yes(all_clear(us, put(b, t, queue))):
  match b:
    case False{}:
      c
    case True{}:
      clear_push(us, t, queue, P.and_r(P.apart(queue, t), P.apart(us, t), k({==})), c)

def Second(+us: +List<Game.Tile>, +queue: +List<Game.Tile>) -> Data:
  Yes(Bool.and(all_clear(us, queue), P.separate(us)))

def second_step(b: Bool, +t: Game.Tile, +us: +List<Game.Tile>, +queue: +List<Game.Tile>,
    -x: Bool, k: Yes(b) -> Yes(Bool.and(P.apart(queue, t), x)),
    +ih: Second(us, put(b, t, queue))) -> Second(put(b, t, us), queue):
  match b:
    case False{}:
      ih
    case True{}:
      P.and_i(Bool.and(P.apart(queue, t), all_clear(us, queue)),
        Bool.and(P.apart(us, t), P.separate(us)),
        P.and_i(P.apart(queue, t), all_clear(us, queue), P.and_l(P.apart(queue, t), x, k({==})),
          clear_old(us, t, queue, P.and_l(all_clear(us, t <> queue), P.separate(us), ih))),
        P.and_i(P.apart(us, t), P.separate(us),
          clear_new(us, t, queue, P.and_l(all_clear(us, t <> queue), P.separate(us), ih)),
          P.and_r(all_clear(us, t <> queue), P.separate(us), ih)))

def second_ok(ts: +List<Game.Tile>, +queue: +List<Game.Tile>, +s: Yes(P.separate(early(ts))),
    +c: Yes(all_clear(early(ts), queue))) -> Second(second(ts, queue), queue):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      second_step(clears(t, queue, us), t, second(us, put(clears(t, queue, us), t, queue)), queue,
        P.apart(early(us), t), k => kept_clear(is_node(t), t, early(us), queue, s, c, k),
        second_ok(us, put(clears(t, queue, us), t, queue),
          tail_sep(Bool.not(is_node(t)), t, early(us), s),
          next_clear(clears(t, queue, us), t, early(us), queue,
            tail_clear(Bool.not(is_node(t)), t, early(us), queue, c),
            k => kept_clear(is_node(t), t, early(us), queue, s, c, k))))

def clear_nil(us: +List<Game.Tile>) -> Yes(all_clear(us, Nil{})):
  match us:
    case Nil{}:
      {==}
    case u <> r:
      clear_nil(r)

def survivors_separate(+ts: +List<Game.Tile>) -> Yes(P.separate(survivors(ts))):
  P.and_r(all_clear(survivors(ts), Nil{}), P.separate(survivors(ts)),
    second_ok(first(ts, Nil{}), Nil{},
      P.and_r(all_fit(early(first(ts, Nil{})), Nil{}), P.separate(early(first(ts, Nil{}))),
        first_ok(ts, Nil{})),
      clear_nil(early(first(ts, Nil{})))))

# What a player gets never overlaps.
law built_separate:
  for +l: Game.Layout
  Yes(P.separate(P.tiles(built(l))))

def built_separate(l):
  %Equal.sym(+List<Game.Tile>, P.tiles(built(l)), survivors(P.tiles(l)), tiles_built(l)) :
    {P.separate(_) == True{} : Bool}
  survivors_separate(P.tiles(l))

# A print without overlaps is built as it is.

def apart_fits(queue: +List<Game.Tile>, +t: Game.Tile, +e: Yes(P.apart(queue, t))) ->
    Yes(fits(queue, t)):
  match queue:
    case Nil{}:
      {==}
    case +u <> +us:
      P.and_i(lands(t, u), fits(us, t),
        or_l(Bool.not(P.overlap(t, u)), Bool.and(replaces(t, u), same_place(t, u)),
          P.and_l(Bool.not(P.overlap(t, u)), P.apart(us, t), e)),
        apart_fits(us, t, P.and_r(Bool.not(P.overlap(t, u)), P.apart(us, t), e)))

def nor_i(a: Bool, -b: Bool, x: Yes(Bool.not(a)), y: Yes(Bool.not(b))) ->
    Yes(Bool.not(Bool.or(a, b))):
  match a:
    case False{}:
      y
    case True{}:
      x

def apart_unreplaced(us: +List<Game.Tile>, +t: Game.Tile, +e: Yes(P.apart(us, t))) ->
    Yes(Bool.not(replaced(us, t))):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      nor_i(Bool.and(Bool.not(is_node(u)), same_place(u, t)), replaced(r, t),
        P.not_i(Bool.and(Bool.not(is_node(u)), same_place(u, t)), y =>
          P.not_yes(P.overlap(u, t),
            flip(t, u, P.and_l(Bool.not(P.overlap(t, u)), P.apart(r, t), e)),
            place_overlap(u, t, P.and_r(Bool.not(is_node(u)), same_place(u, t), y)))),
        apart_unreplaced(r, t, P.and_r(Bool.not(P.overlap(t, u)), P.apart(r, t), e)))

def early_apart_step(b: Bool, +u: Game.Tile, +us: +List<Game.Tile>, +t: Game.Tile,
    x: Yes(Bool.not(P.overlap(t, u))), y: Yes(P.apart(us, t))) -> Yes(P.apart(put(b, u, us), t)):
  match b:
    case False{}:
      y
    case True{}:
      P.and_i(Bool.not(P.overlap(t, u)), P.apart(us, t), x, y)

def early_apart(us: +List<Game.Tile>, +t: Game.Tile, +e: Yes(P.apart(us, t))) ->
    Yes(P.apart(early(us), t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      early_apart_step(Bool.not(is_node(u)), u, early(r), t,
        P.and_l(Bool.not(P.overlap(t, u)), P.apart(r, t), e),
        early_apart(r, t, P.and_r(Bool.not(P.overlap(t, u)), P.apart(r, t), e)))

def put_clear(b: Bool, +t: Game.Tile, +us: +List<Game.Tile>, +queue: +List<Game.Tile>,
    x: Yes(P.apart(us, t)), c: Yes(all_clear(us, queue))) -> Yes(all_clear(us, put(b, t, queue))):
  match b:
    case False{}:
      c
    case True{}:
      clear_push(us, t, queue, x, c)

def put_yes(b: Bool, -t: Game.Tile, -us: +List<Game.Tile>, e: Yes(b)) ->
    {put(b, t, us) == t <> us : +List<Game.Tile>}:
  match b:
    case False{}:
      Empty.absurd({us == t <> us : +List<Game.Tile>}, A.false_true(e))
    case True{}:
      {==}

def first_same(ts: +List<Game.Tile>, +queue: +List<Game.Tile>, +s: Yes(P.separate(ts)),
    +c: Yes(all_clear(ts, queue))) -> {first(ts, queue) == ts : +List<Game.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(+List<Game.Tile>, first(us, put(queued(t, queue), t, queue)), us,
        first_same(us, put(queued(t, queue), t, queue), P.and_r(P.apart(us, t), P.separate(us), s),
          put_clear(queued(t, queue), t, us, queue, P.and_l(P.apart(us, t), P.separate(us), s),
            P.and_r(P.apart(queue, t), all_clear(us, queue), c)))) :
        {close(t, queue, _) == t <> us : +List<Game.Tile>}
      put_yes(stays(t, queue, us), t, us,
        or_r(is_node(t), Bool.and(fits(queue, t), Bool.not(replaced(us, t))),
          P.and_i(fits(queue, t), Bool.not(replaced(us, t)),
            apart_fits(queue, t, P.and_l(P.apart(queue, t), all_clear(us, queue), c)),
            apart_unreplaced(us, t, P.and_l(P.apart(us, t), P.separate(us), s)))))

def second_same(ts: +List<Game.Tile>, +queue: +List<Game.Tile>, +s: Yes(P.separate(ts)),
    +c: Yes(all_clear(ts, queue))) -> {second(ts, queue) == ts : +List<Game.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(+List<Game.Tile>, second(us, put(clears(t, queue, us), t, queue)), us,
        second_same(us, put(clears(t, queue, us), t, queue),
          P.and_r(P.apart(us, t), P.separate(us), s),
          put_clear(clears(t, queue, us), t, us, queue, P.and_l(P.apart(us, t), P.separate(us), s),
            P.and_r(P.apart(queue, t), all_clear(us, queue), c)))) :
        {put(clears(t, queue, us), t, _) == t <> us : +List<Game.Tile>}
      put_yes(clears(t, queue, us), t, us,
        or_r(Bool.not(is_node(t)), Bool.and(P.apart(queue, t), P.apart(early(us), t)),
          P.and_i(P.apart(queue, t), P.apart(early(us), t),
            P.and_l(P.apart(queue, t), all_clear(us, queue), c),
            early_apart(us, t, P.and_l(P.apart(us, t), P.separate(us), s)))))

def survivors_same(+ts: +List<Game.Tile>, +s: Yes(P.separate(ts))) ->
    {survivors(ts) == ts : +List<Game.Tile>}:
  %Equal.sym(+List<Game.Tile>, first(ts, Nil{}), ts, first_same(ts, Nil{}, s, clear_nil(ts))) :
    {second(_, Nil{}) == ts : +List<Game.Tile>}
  second_same(ts, Nil{}, s, clear_nil(ts))

law built_same:
  for l: Game.Layout
  for s: Yes(P.separate(P.tiles(l)))
  {built(l) == l : Game.Layout}

def built_same(l, s):
  match l:
    case Game.Layout{w, h, +ts}:
      Equal.cong(+List<Game.Tile>, Game.Layout, x => Game.Layout{w, h, x}, survivors(ts), ts,
        survivors_same(ts, s))

law built_twice:
  for +l: Game.Layout
  {built(built(l)) == built(l) : Game.Layout}

def built_twice(l):
  built_same(built(l), built_separate(l))

# Something is always built.

def put_filled(b: Bool, -t: Game.Tile, -us: +List<Game.Tile>, f: Yes(P.filled(us))) ->
    Yes(P.filled(put(b, t, us))):
  match b:
    case False{}:
      f
    case True{}:
      {==}

def first_filled_step(node: Bool, +t: Game.Tile, us: +List<Game.Tile>) ->
    Yes(P.filled(put(Bool.or(node, Bool.not(replaced(us, t))), t, us))):
  match node us:
    case True{} _:
      {==}
    case False{} Nil{}:
      {==}
    case False{} Con{+u, +r}:
      put_filled(Bool.not(replaced(u <> r, t)), t, u <> r, {==})

def first_filled(ts: +List<Game.Tile>, f: Yes(P.filled(ts))) -> Yes(P.filled(first(ts, Nil{}))):
  match ts:
    case Nil{}:
      f
    case +t <> +us:
      first_filled_step(is_node(t), t, first(us, put(queued(t, Nil{}), t, Nil{})))

def early_filled_step(node: Bool, -t: Game.Tile, -us: +List<Game.Tile>, -out: +List<Game.Tile>,
    x: Bool, f: Yes(P.filled(put(Bool.not(node), t, us))),
    ih: Yes(P.filled(us)) -> Yes(P.filled(out))) ->
    Yes(P.filled(put(Bool.or(Bool.not(node), x), t, out))):
  match node:
    case True{}:
      put_filled(x, t, out, ih(f))
    case False{}:
      {==}

def early_filled(ts: +List<Game.Tile>, +queue: +List<Game.Tile>, f: Yes(P.filled(early(ts)))) ->
    Yes(P.filled(second(ts, queue))):
  match ts:
    case Nil{}:
      f
    case +t <> +us:
      early_filled_step(is_node(t), t, early(us),
        second(us, put(clears(t, queue, us), t, queue)),
        Bool.and(P.apart(queue, t), P.apart(early(us), t)), f,
        x => early_filled(us, put(clears(t, queue, us), t, queue), x))

# With nothing queued, a node is skipped only for an early tile, which stays.
def second_filled_step(node: Bool, +t: Game.Tile, us: +List<Game.Tile>, -out: +List<Game.Tile>,
    ih: Yes(P.filled(us)) -> Yes(P.filled(out))) ->
    Yes(P.filled(put(Bool.or(Bool.not(node), P.apart(us, t)), t, out))):
  match node us:
    case False{} _:
      {==}
    case True{} Nil{}:
      {==}
    case True{} Con{+u, +r}:
      put_filled(P.apart(u <> r, t), t, out, ih({==}))

def second_filled(ts: +List<Game.Tile>, f: Yes(P.filled(ts))) -> Yes(P.filled(second(ts, Nil{}))):
  match ts:
    case Nil{}:
      f
    case +t <> +us:
      second_filled_step(is_node(t), t, early(us), second(us, put(clears(t, Nil{}, us), t, Nil{})),
        x => early_filled(us, put(clears(t, Nil{}, us), t, Nil{}), x))

law built_filled:
  for +l: Game.Layout
  for f: Yes(P.filled(P.tiles(l)))
  Yes(P.filled(P.tiles(built(l))))

def built_filled(l, f):
  %Equal.sym(+List<Game.Tile>, P.tiles(built(l)), survivors(P.tiles(l)), tiles_built(l)) :
    {P.filled(_) == True{} : Bool}
  second_filled(first(P.tiles(l), Nil{}), first_filled(P.tiles(l), f))

# Its box lies inside the print's box, and it costs no more.

law built_low:
  for +a: P.Axis
  for +l: Game.Layout
  for f: Yes(P.filled(P.tiles(l)))
  Yes(Nat.is_le(P.low(P.tiles(l), a), P.low(P.tiles(built(l)), a)))

def built_low(a, l, f):
  part_low(P.tiles(l), P.tiles(built(l)), a, built_part(l), built_filled(l, f))

law built_high:
  for +a: P.Axis
  for +l: Game.Layout
  Yes(Nat.is_le(P.high(P.tiles(built(l)), a), P.high(P.tiles(l), a)))

def built_high(a, l):
  part_high(P.tiles(l), P.tiles(built(l)), a, built_part(l))

law built_span:
  for +a: P.Axis
  for +l: Game.Layout
  for f: Yes(P.filled(P.tiles(l)))
  Yes(Nat.is_le(P.span(P.tiles(built(l)), a), P.span(P.tiles(l), a)))

def built_span(a, l, f):
  part_span(P.tiles(l), P.tiles(built(l)), a, built_part(l), built_part(l), built_filled(l, f))

law built_items:
  for +l: Game.Layout
  Yes(Nat.is_le(P.items(built(l)), P.items(l)))

def built_items(l):
  part_items(P.tiles(l), P.tiles(built(l)), built_part(l))

# Scores

def area(+l: Game.Layout) -> Nat:
  Nat.mul(P.w(l), P.h(l))

# (x < y or (x = y and t)) stays true when y grows and t only improves.
def tie(a: Bool, b: Bool, c: Bool, -d: Bool, e: Yes(Bool.or(a, Bool.and(b, c))),
    x: Yes(a) -> Yes(d), y: Yes(b) -> Yes(c) -> Yes(d)) -> Yes(d):
  match a b c:
    case True{} _ _:
      x({==})
    case False{} True{} True{}:
      y({==}, {==})
    case False{} True{} False{}:
      Empty.absurd(Yes(d), A.false_true(e))
    case False{} False{} _:
      Empty.absurd(Yes(d), A.false_true(e))

def weight_mono(+b: Nat, +b2: Nat, +m: Nat, +n: Nat, bb: Yes(Nat.is_le(b, b2))) ->
    Yes(Nat.is_le(Laws.weight(b, m, n), Laws.weight(b2, m, n))):
  A.mul_le_mul_r(Laws.num(b, m), Laws.num(b2, m), Laws.den(n),
    A.mul_le_mul_r(b, b2, Laws.lead(m), bb))

def fewer_up(+n: Nat, +c: Nat, +m: Nat, +d: Nat, +d2: Nat, dd: Yes(Nat.is_le(d, d2)),
    f: Laws.fewer(n, c, m, d)) -> Laws.fewer(n, c, m, d2):
  match f:
    case Inl{lt}:
      Inl{lt}
    case Inr{(e, le)}:
      Inr{(e, A.le_trans(c, d, d2, le, dd))}

# The weights tie after b grew to b2, or b2 weighs strictly more.
def tie_worse(+a: Nat, +n: Nat, +c: Nat, +b2: Nat, +m: Nat, +d2: Nat,
    wle: Yes(Nat.is_le(Laws.weight(a, n, m), Laws.weight(b2, m, n))),
    f: Laws.fewer(n, c, m, d2),
    s: Yes(Nat.is_lt(Laws.weight(a, n, m), Laws.weight(b2, m, n))) |
      Yes(Nat.is_le(Laws.weight(b2, m, n), Laws.weight(a, n, m)))) ->
    Laws.no_worse(a, n, c, b2, m, d2):
  match s:
    case Inl{lt}:
      Inl{lt}
    case Inr{ge}:
      Inr{(A.le_antisym(Laws.weight(a, n, m), Laws.weight(b2, m, n), wle, ge), f)}

def worse_cases(+a: Nat, +n: Nat, +c: Nat, +b: Nat, +m: Nat, +d: Nat, +b2: Nat, +d2: Nat,
    +wm: Yes(Nat.is_le(Laws.weight(b, m, n), Laws.weight(b2, m, n))),
    dd: Yes(Nat.is_le(d, d2)), e: Laws.no_worse(a, n, c, b, m, d)) -> Laws.no_worse(a, n, c, b2, m, d2):
  match e:
    case Inl{lt}:
      Inl{A.lt_le_trans(Laws.weight(a, n, m), Laws.weight(b, m, n), Laws.weight(b2, m, n), lt, wm)}
    case Inr{(eq, f)}:
      tie_worse(a, n, c, b2, m, d2,
        A.le_trans(Laws.weight(a, n, m), Laws.weight(b, m, n), Laws.weight(b2, m, n),
          A.le_of_eq(Laws.weight(a, n, m), Laws.weight(b, m, n), eq), wm),
        fewer_up(n, c, m, d, d2, dd, f),
        A.lt_or_ge(Laws.weight(a, n, m), Laws.weight(b2, m, n)))

# Raising a rival's area per copy or its cost never helps it.
law worse_rival:
  for +a: Nat
  for +n: Nat
  for +c: Nat
  for +b: Nat
  for +m: Nat
  for +d: Nat
  for +b2: Nat
  for +d2: Nat
  for +bb: Yes(Nat.is_le(b, b2))
  for +dd: Yes(Nat.is_le(d, d2))
  for e: Laws.no_worse(a, n, c, b, m, d)
  Laws.no_worse(a, n, c, b2, m, d2)

def worse_rival(a, n, c, b, m, d, b2, d2, bb, dd, e):
  worse_cases(a, n, c, b, m, d, b2, d2, weight_mono(b, b2, m, n, bb), dd, e)

law built_area:
  for +l: Game.Layout
  for +f: Yes(P.filled(P.tiles(l)))
  Yes(Nat.is_le(area(built(l)), area(l)))

def built_area(l, f):
  A.mul_le_mul(P.w(built(l)), P.w(l), P.h(built(l)), P.h(l),
    built_span(P.X{}, l, f), built_span(P.Y{}, l, f))

# Beating what a rival print builds also beats the rival by its raw tiles.
law raw_rival:
  for +a: Nat
  for +n: Nat
  for +c: Nat
  for +m: Nat
  for +l: Game.Layout
  for +f: Yes(P.filled(P.tiles(l)))
  for e: Laws.no_worse(a, n, c, Nat.mul(P.w(built(l)), P.h(built(l))), m,
    Nat.mul(m, P.items(built(l))))
  Laws.no_worse(a, n, c, Nat.mul(P.w(l), P.h(l)), m, Nat.mul(m, P.items(l)))

def raw_rival(a, n, c, m, l, f, e):
  worse_rival(a, n, c, area(built(l)), m, Nat.mul(m, P.items(built(l))),
    area(l), Nat.mul(m, P.items(l)), built_area(l, f),
    A.mul_le_mul_l(m, P.items(built(l)), P.items(l), built_items(l)), e)

# Prints longer than 128

def Long(-l: Game.Layout) -> Type:
  Yes(Nat.is_lt(128n, P.w(l))) | Yes(Nat.is_lt(128n, P.h(l)))

def span_pos(+l: Game.Layout, +a: P.Axis, f: Yes(P.filled(P.tiles(l)))) ->
    Yes(Nat.is_lt(0n, P.span(P.tiles(l), a))):
  A.lt_of_succ_le(0n, P.span(P.tiles(l), a),
    P.sub_pos(P.high(P.tiles(l), a), P.low(P.tiles(l), a), P.low_lt_high(P.tiles(l), a, f)))

law long_area:
  for +l: Game.Layout
  for +f: Yes(P.filled(P.tiles(l)))
  for s: Long(l)
  Yes(Nat.is_le(129n, Nat.mul(P.w(l), P.h(l))))

def long_area(l, f, s):
  match s:
    case Inl{x}:
      A.succ_le_of_lt(128n, area(l), A.lt_le_trans(128n, P.w(l), area(l), x,
        A.le_mul_r(P.w(l), P.h(l), span_pos(l, P.Y{}, f))))
    case Inr{x}:
      A.succ_le_of_lt(128n, area(l), A.lt_le_trans(128n, P.h(l), area(l), x,
        A.le_mul_l(P.w(l), P.h(l), span_pos(l, P.X{}, f))))

# Copies of a long print lose to any score whose span is at most 128, at any
# cost.
law long_loses:
  for +a: Nat
  for +n: Nat
  for +c: Nat
  for +m: Nat
  for +d: Nat
  for +l: Game.Layout
  for small: Yes(Nat.is_le(Laws.span(a, n), 128n))
  for copies: Yes(Nat.is_lt(0n, m))
  for +f: Yes(P.filled(P.tiles(l)))
  for s: Long(l)
  Laws.no_worse(a, n, c, Nat.mul(P.w(l), P.h(l)), m, d)

def long_loses(a, n, c, m, d, l, small, copies, f, s):
  +big = A.lt_of_succ_le(128n, area(l), long_area(l, f, s))
  Laws.escape(a, n, c, area(l), m, d, 128n,
    A.le_lt_trans(0n, 128n, area(l), {==}, big), copies, small, Inl{big})

def sides(+l: Game.Layout, +f: Yes(P.filled(P.tiles(l))), +s: Yes(P.separate(P.tiles(l))),
    x: Yes(Nat.is_le(P.w(l), 128n)) | Yes(Nat.is_lt(128n, P.w(l))),
    y: Yes(Nat.is_le(P.h(l), 128n)) | Yes(Nat.is_lt(128n, P.h(l)))) ->
    Yes(P.placeable(l)) | Long(l):
  match x:
    case Inr{big}:
      Inr{Inl{big}}
    case Inl{i}:
      match y:
        case Inr{big}:
          Inr{Inr{big}}
        case Inl{j}:
          Inl{P.and_i(P.filled(P.tiles(l)),
            Bool.and(Nat.is_le(P.w(l), 128n), Bool.and(Nat.is_le(P.h(l), 128n),
              P.separate(P.tiles(l)))), f,
            P.and_i(Nat.is_le(P.w(l), 128n),
              Bool.and(Nat.is_le(P.h(l), 128n), P.separate(P.tiles(l))), i,
              P.and_i(Nat.is_le(P.h(l), 128n), P.separate(P.tiles(l)), j, s)))}

# Every nonempty print builds something Place covers, or something too long.
law built_cases:
  for +l: Game.Layout
  for +f: Yes(P.filled(P.tiles(l)))
  Yes(P.placeable(built(l))) | Long(built(l))

def built_cases(l, f):
  sides(built(l), built_filled(l, f), built_separate(l),
    A.le_or_gt(P.w(built(l)), 128n), A.le_or_gt(P.h(built(l)), 128n))

def decided(+a: Nat, +n: Nat, +c: Nat, +m: Nat, +l: Game.Layout,
    small: Yes(Nat.is_le(Laws.span(a, n), 128n)), copies: Yes(Nat.is_lt(0n, m)),
    +f: Yes(P.filled(P.tiles(l))), s: Yes(P.placeable(built(l))) | Long(built(l))) ->
    Yes(P.valid(P.normal(built(l)))) |
      Laws.no_worse(a, n, c, Nat.mul(P.w(built(l)), P.h(built(l))), m,
        Nat.mul(m, P.items(built(l)))):
  match s:
    case Inl{+p}:
      Inl{P.placeable_normal(built(l), p)}
    case Inr{long}:
      Inr{long_loses(a, n, c, m, Nat.mul(m, P.items(built(l))), built(l), small, copies,
        built_filled(l, f), long)}

# For a caller whose answer (a tiles, n copies) has a span of at most 128: m
# copies of any nonempty print either lose to it, or build a layout whose normal
# form is valid.
law rival_cases:
  for +a: Nat
  for +n: Nat
  for +c: Nat
  for +m: Nat
  for +l: Game.Layout
  for small: Yes(Nat.is_le(Laws.span(a, n), 128n))
  for copies: Yes(Nat.is_lt(0n, m))
  for +f: Yes(P.filled(P.tiles(l)))
  Yes(P.valid(P.normal(built(l)))) |
    Laws.no_worse(a, n, c, Nat.mul(P.w(built(l)), P.h(built(l))), m,
      Nat.mul(m, P.items(built(l))))

def rival_cases(a, n, c, m, l, small, copies, f):
  decided(a, n, c, m, l, small, copies, f, built_cases(l, f))
