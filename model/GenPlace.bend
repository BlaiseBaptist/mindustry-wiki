import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Overlap.bend as O
import ./Place.bend as P
import ./Ports.bend as Ports

# What a paste of a file builds: the second half of BlockPlace.bend for the
# blocks of GenBlocks, with the makers as data and the large node. Restated from
# there; new is that a large node can take the place of a small one, so nodes
# are queued in a round of their own.
#
# Not restated: moving a print (works_moved, to_origin). So a rival's file
# counts at the place where it lies.
#
# Left out, as in BlockPlace: the power links the game adds by itself
# (claude/bend2-paste has these for silicon; see GEN.md).

# ---- What a player gets from a file ----
#
# From Mindustry v160.9, for a paste on clear ground with desktop controls:
# - Schematics.toPlans sorts the plans by schematicPriority. The sort is stable
#   and only nodes have a lower priority, so they go last.
# - InputHandler.flushPlans takes the plans in that order and checks each one
#   against the plans already queued, before anything is built (validPlace).
#   A plan that overlaps a queued one is skipped, unless its block can replace
#   the other's and both have the same position. A mass driver's position in
#   the game is its middle; nothing replaces it and it replaces nothing.
# - BuilderComp.addBuild then removes the queued plan at that position.

def Yes(b: Bool) -> Data:
  P.Yes(b)

def filled(ts: +List<G.Tile>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      True{}

def put(b: Bool, t: G.Tile, ts: +List<G.Tile>) -> +List<G.Tile>:
  match b:
    case False{}:
      ts
    case True{}:
      t <> ts

# In the transportation group. Overlap.bend had only the two belts of these.
def carries(b: G.Block) -> Bool:
  match b:
    case G.Factory{k}:
      False{}
    case G.Node{}:
      False{}
    case G.Large{}:
      False{}
    case G.Driver{}:
      False{}
    case G.Void{}:
      False{}
    case o:
      True{}

# The blocks with a rotation. For them alone quickRotate lets a block replace
# its own kind, whatever the two rotations.
def turns(b: G.Block) -> Bool:
  match b:
    case G.Conveyor{}:
      True{}
    case G.Titanium{}:
      True{}
    case G.Armored{}:
      True{}
    case G.Plastanium{}:
      True{}
    case o:
      False{}

def is_plain(b: G.Block) -> Bool:
  match b:
    case G.Conveyor{}:
      True{}
    case G.Titanium{}:
      True{}
    case G.Armored{}:
      True{}
    case o:
      False{}

def is_tray(b: G.Block) -> Bool:
  match b:
    case G.Plastanium{}:
      True{}
    case o:
      False{}

def kin(a: G.Block, b: G.Block) -> Bool:
  match a b:
    case G.Conveyor{} G.Conveyor{}:
      True{}
    case G.Titanium{} G.Titanium{}:
      True{}
    case G.Armored{} G.Armored{}:
      True{}
    case G.Plastanium{} G.Plastanium{}:
      True{}
    case G.Junction{} G.Junction{}:
      True{}
    case G.Bridge{} G.Bridge{}:
      True{}
    case G.Phase{} G.Phase{}:
      True{}
    case G.Sorter{} G.Sorter{}:
      True{}
    case G.Inverted{} G.Inverted{}:
      True{}
    case G.Router{} G.Router{}:
      True{}
    case G.Distributor{} G.Distributor{}:
      True{}
    case G.Overflow{} G.Overflow{}:
      True{}
    case G.Underflow{} G.Underflow{}:
      True{}
    case G.Unloader{} G.Unloader{}:
      True{}
    case _ _:
      False{}

def carried(+a: G.Block, +b: G.Block) -> Bool:
  (carries(a) && carries(b)) && (Nat.is_le(G.size(b), G.size(a)) &&
    ((Bool.not(kin(a, b)) || turns(a)) && Bool.not(is_plain(a) && is_tray(b))))

def widens(a: G.Block, b: G.Block) -> Bool:
  match a b:
    case G.Large{} G.Node{}:
      True{}
    case _ _:
      False{}

# Block.canReplace(other), here for a over b: both in the transportation group;
# a at least as large (the group has anyReplace); not a's own kind, unless it
# rotates; and Conveyor.canReplace refuses a plastanium conveyor. Or both nodes
# and a the larger: they are of one group and one class (PowerNode). Makers are
# in no group. kin is only asked about blocks that carry.
def can_replace(+a: G.Block, +b: G.Block) -> Bool:
  widens(a, b) || carried(a, b)


def is_node(t: G.Tile) -> Bool:
  G.is_node(G.block_of(t))

def replaces(t: G.Tile, u: G.Tile) -> Bool:
  can_replace(G.block_of(t), G.block_of(u))

def tx(t: G.Tile) -> Nat:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      x

def ty(t: G.Tile) -> Nat:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      y

# Real blocks at one position overlap; asked again here since a maker is data,
# and its size could be nothing.
def same_place(+t: G.Tile, +u: G.Tile) -> Bool:
  Bool.and(G.overlap(t, u), Bool.and(Nat.is_eq(tx(t), tx(u)), Nat.is_eq(ty(t), ty(u))))

# validPlace for t against one queued plan u.
def lands(+t: G.Tile, +u: G.Tile) -> Bool:
  Bool.or(Bool.not(G.overlap(t, u)), Bool.and(replaces(t, u), same_place(t, u)))

def fits(queue: +List<G.Tile>, +t: G.Tile) -> Bool:
  match queue:
    case Nil{}:
      True{}
    case +u <> us:
      Bool.and(lands(t, u), fits(us, t))

# Nodes are queued last. Each of the two rounds below puts either the other
# blocks (late is False) or the nodes; what is not its turn waits.
def waits(late: Bool, t: G.Tile) -> Bool:
  match late:
    case False{}:
      is_node(t)
    case True{}:
      Bool.not(is_node(t))

# The tiles of a round.
def early(+late: Bool, ts: +List<G.Tile>) -> +List<G.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case +t <> us:
      put(Bool.not(waits(late, t)), t, early(late, us))

# Whether a later plan of the round took the position of t.
def replaced(+late: Bool, us: +List<G.Tile>, +t: G.Tile) -> Bool:
  match us:
    case Nil{}:
      False{}
    case +u <> r:
      Bool.or(Bool.and(Bool.not(waits(late, u)), same_place(u, t)), replaced(late, r, t))

def queued(+late: Bool, +t: G.Tile, +queue: +List<G.Tile>) -> Bool:
  Bool.and(Bool.not(waits(late, t)), fits(queue, t))

def stays(+late: Bool, +t: G.Tile, queue: +List<G.Tile>, rest: +List<G.Tile>) -> Bool:
  Bool.or(waits(late, t), Bool.and(fits(queue, t), Bool.not(replaced(late, rest, t))))

def close(+late: Bool, +t: G.Tile, queue: +List<G.Tile>, +rest: +List<G.Tile>) -> +List<G.Tile>:
  put(stays(late, t, queue, rest), t, rest)

# The plans of a round that survive; the others wait in their list positions. The queue
# keeps replaced plans, as the game's plan tree does: a conveyor can't follow a
# sorter that replaced a plastanium conveyor.
def first(+late: Bool, ts: +List<G.Tile>, +queue: +List<G.Tile>) -> +List<G.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case +t <> us:
      close(late, t, queue, first(late, us, put(queued(late, t, queue), t, queue)))

# A node has to clear es, the blocks that were queued before any node.
def sift(ts: +List<G.Tile>, +es: +List<G.Tile>) -> +List<G.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case +t <> r:
      put(Bool.or(Bool.not(is_node(t)), G.clear_of(es, t)), t, sift(r, es))

def sifted(+ts: +List<G.Tile>) -> +List<G.Tile>:
  sift(ts, early(False{}, ts))

def survivors(ts: +List<G.Tile>) -> +List<G.Tile>:
  first(True{}, sifted(first(False{}, ts, Nil{})), Nil{})

# Overlaps go both ways.

def cross_comm(+p: Nat, +s: Nat, +q: Nat, +r: Nat) ->
    {Bool.and(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s))) ==
      Bool.and(Nat.is_lt(q, Nat.add(p, s)), Nat.is_lt(p, Nat.add(q, r))) : Bool}:
  O.and_comm(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)))

def overlap_comm(t: G.Tile, u: G.Tile) -> {G.overlap(t, u) == G.overlap(u, t) : Bool}:
  match t:
    case G.Tile{+a, +x, +y, r1, i1, t1, l1}:
      match u:
        case G.Tile{+b, +v, +w, r2, i2, t2, l2}:
          +sx = Bool.and(Nat.is_lt(x, Nat.add(v, G.size(b))), Nat.is_lt(v, Nat.add(x, G.size(a))))
          +sy = Bool.and(Nat.is_lt(y, Nat.add(w, G.size(b))), Nat.is_lt(w, Nat.add(y, G.size(a))))
          %cross_comm(x, G.size(a), v, G.size(b)) : {Bool.and(sx, sy) == Bool.and(_,
            Bool.and(Nat.is_lt(w, Nat.add(y, G.size(a))), Nat.is_lt(y, Nat.add(w, G.size(b))))) : Bool}
          %cross_comm(y, G.size(a), w, G.size(b)) : {Bool.and(sx, sy) == Bool.and(sx, _) : Bool}
          {==}

def flip(+t: G.Tile, +u: G.Tile, e: Yes(Bool.not(G.overlap(t, u)))) -> Yes(Bool.not(G.overlap(u, t))):
  %overlap_comm(t, u) : {Bool.not(_) == True{} : Bool}
  e

def place_overlap(+t: G.Tile, +u: G.Tile, e: Yes(same_place(t, u))) -> Yes(G.overlap(t, u)):
  P.and_l(G.overlap(t, u), Bool.and(Nat.is_eq(tx(t), tx(u)), Nat.is_eq(ty(t), ty(u))), e)

# Part of a print: some tiles left out, the rest in order. Every way to place
# a print yields a part of it, so these bounds don't depend on built.

def Part(ts: +List<G.Tile>, us: +List<G.Tile>) -> Type:
  match ts:
    case Nil{}:
      {us == Nil{} : +List<G.Tile>}
    case t <> r:
      Part(r, us) | (&vs: +List<G.Tile> -> ({us == t <> vs : +List<G.Tile>} & Part(r, vs)))

def part_put(b: Bool, -t: G.Tile, -ts: +List<G.Tile>, us: +List<G.Tile>,
    p: Part(ts, us)) -> Part(t <> ts, put(b, t, us)):
  match b:
    case False{}:
      Inl{p}
    case True{}:
      Inr{(us, ({==}, p))}

def part_cons(-t: G.Tile, -r: +List<G.Tile>, -ws: +List<G.Tile>, -vs: +List<G.Tile>,
    q: Part(t <> ws, vs), k: @-ys:+List<G.Tile> -> Part(ws, ys) -> Part(r, ys)) ->
    Part(t <> r, vs):
  match q:
    case Inl{y}:
      Inl{k(vs, y)}
    case Inr{(ys, e, y)}:
      Inr{(ys, (e, k(ys, y)))}

def part_trans(ts: +List<G.Tile>, -us: +List<G.Tile>, -vs: +List<G.Tile>, p: Part(ts, us),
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

def first_part(+late: Bool, ts: +List<G.Tile>, +queue: +List<G.Tile>) -> Part(ts, first(late, ts, queue)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      part_put(stays(late, t, queue, first(late, us, put(queued(late, t, queue), t, queue))), t, us,
        first(late, us, put(queued(late, t, queue), t, queue)),
        first_part(late, us, put(queued(late, t, queue), t, queue)))

def sift_part(ts: +List<G.Tile>, +es: +List<G.Tile>) -> Part(ts, sift(ts, es)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      part_put(Bool.or(Bool.not(is_node(t)), G.clear_of(es, t)), t, r, sift(r, es), sift_part(r, es))

def survivors_part(+ts: +List<G.Tile>) -> Part(ts, survivors(ts)):
  +a = first(False{}, ts, Nil{})
  part_trans(ts, a, survivors(ts), first_part(False{}, ts, Nil{}),
    part_trans(a, sifted(a), survivors(ts), sift_part(a, early(False{}, a)), first_part(True{}, sifted(a), Nil{})))

# No overlap among the survivors of a round

# Every tile of us was accepted by a queue that held t.
def past(us: +List<G.Tile>, +t: G.Tile) -> Bool:
  match us:
    case Nil{}:
      True{}
    case +u <> r:
      Bool.and(lands(u, t), past(r, t))

def all_fit(us: +List<G.Tile>, +queue: +List<G.Tile>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case +u <> r:
      Bool.and(fits(queue, u), all_fit(r, queue))

def fit_old(us: +List<G.Tile>, +t: G.Tile, +queue: +List<G.Tile>,
    +e: Yes(all_fit(us, t <> queue))) -> Yes(all_fit(us, queue)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(fits(queue, u), all_fit(r, queue),
        P.and_r(lands(u, t), fits(queue, u),
          P.and_l(fits(t <> queue, u), all_fit(r, t <> queue), e)),
        fit_old(r, t, queue, P.and_r(fits(t <> queue, u), all_fit(r, t <> queue), e)))

def fit_new(us: +List<G.Tile>, +t: G.Tile, +queue: +List<G.Tile>,
    +e: Yes(all_fit(us, t <> queue))) -> Yes(past(us, t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(lands(u, t), past(r, t),
        P.and_l(lands(u, t), fits(queue, u),
          P.and_l(fits(t <> queue, u), all_fit(r, t <> queue), e)),
        fit_new(r, t, queue, P.and_r(fits(t <> queue, u), all_fit(r, t <> queue), e)))

def apart_step(+late: Bool, node: Bool, +u: G.Tile, +r: +List<G.Tile>, +t: G.Tile,
    +e: Yes(past(put(Bool.not(node), u, early(late, r)), t)),
    +n: Yes(Bool.not(Bool.or(Bool.and(Bool.not(node), same_place(u, t)), replaced(late, r, t)))),
    ih: Yes(past(early(late, r), t)) -> Yes(Bool.not(replaced(late, r, t))) -> Yes(G.clear_of(early(late, r), t))) ->
    Yes(G.clear_of(put(Bool.not(node), u, early(late, r)), t)):
  match node:
    case True{}:
      ih(e, n)
    case False{}:
      P.and_i(Bool.not(G.overlap(t, u)), G.clear_of(early(late, r), t),
        flip(u, t, O.beside(Bool.not(G.overlap(u, t)), replaces(u, t), same_place(u, t),
          P.and_l(lands(u, t), past(early(late, r), t), e),
          O.nor_l(same_place(u, t), replaced(late, r, t), n))),
        ih(P.and_r(lands(u, t), past(early(late, r), t), e), O.nor_r(same_place(u, t), replaced(late, r, t), n)))

def past_apart(+late: Bool, us: +List<G.Tile>, +t: G.Tile, +e: Yes(past(early(late, us), t)),
    +n: Yes(Bool.not(replaced(late, us, t)))) -> Yes(G.clear_of(early(late, us), t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      apart_step(late, waits(late, u), u, r, t, e, n, x => y => past_apart(late, r, t, x, y))

def early_put(+late: Bool, b: Bool, +t: G.Tile, -us: +List<G.Tile>) ->
    {early(late, put(b, t, us)) == put(Bool.and(b, Bool.not(waits(late, t))), t, early(late, us)) :
      +List<G.Tile>}:
  match b:
    case False{}:
      {==}
    case True{}:
      {==}

def First(+us: +List<G.Tile>, +queue: +List<G.Tile>) -> Data:
  Yes(Bool.and(all_fit(us, queue), G.apart(us)))

# node, fit and gone stand for waits(late, t), fits(queue, t) and replaced(late, rest, t).
def first_step(+late: Bool, node: Bool, fit: Bool, gone: Bool, +t: G.Tile, +queue: +List<G.Tile>,
    +us: +List<G.Tile>, f: {fits(queue, t) == fit : Bool},
    +ih: First(us, put(Bool.and(Bool.not(node), fit), t, queue)),
    ap: Yes(past(us, t)) -> Yes(Bool.not(gone)) -> Yes(G.clear_of(us, t))) ->
    First(put(Bool.and(Bool.or(node, Bool.and(fit, Bool.not(gone))), Bool.not(node)), t, us),
      queue):
  match node fit gone:
    case True{} _ _:
      ih
    case False{} False{} _:
      ih
    case False{} True{} True{}:
      P.and_i(all_fit(us, queue), G.apart(us),
        fit_old(us, t, queue, P.and_l(all_fit(us, t <> queue), G.apart(us), ih)),
        P.and_r(all_fit(us, t <> queue), G.apart(us), ih))
    case False{} True{} False{}:
      P.and_i(Bool.and(fits(queue, t), all_fit(us, queue)),
        Bool.and(G.clear_of(us, t), G.apart(us)),
        P.and_i(fits(queue, t), all_fit(us, queue), f,
          fit_old(us, t, queue, P.and_l(all_fit(us, t <> queue), G.apart(us), ih))),
        P.and_i(G.clear_of(us, t), G.apart(us),
          ap(fit_new(us, t, queue, P.and_l(all_fit(us, t <> queue), G.apart(us), ih)), {==}),
          P.and_r(all_fit(us, t <> queue), G.apart(us), ih)))

def first_ok(+late: Bool, ts: +List<G.Tile>, +queue: +List<G.Tile>) ->
    First(early(late, first(late, ts, queue)), queue):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      +rest = first(late, us, put(queued(late, t, queue), t, queue))
      %Equal.sym(+List<G.Tile>, early(late, put(stays(late, t, queue, rest), t, rest)),
        put(Bool.and(stays(late, t, queue, rest), Bool.not(waits(late, t))), t, early(late, rest)),
        early_put(late, stays(late, t, queue, rest), t, rest)) : First(_, queue)
      first_step(late, waits(late, t), fits(queue, t), replaced(late, rest, t), t, queue, early(late, rest), {==},
        first_ok(late, us, put(queued(late, t, queue), t, queue)), x => y => past_apart(late, rest, t, x, y))


def all_clear(us: +List<G.Tile>, +queue: +List<G.Tile>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case +u <> r:
      Bool.and(G.clear_of(queue, u), all_clear(r, queue))

def clear_push(us: +List<G.Tile>, +t: G.Tile, +queue: +List<G.Tile>,
    +x: Yes(G.clear_of(us, t)), +e: Yes(all_clear(us, queue))) -> Yes(all_clear(us, t <> queue)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(G.clear_of(t <> queue, u), all_clear(r, t <> queue),
        P.and_i(Bool.not(G.overlap(u, t)), G.clear_of(queue, u),
          flip(t, u, P.and_l(Bool.not(G.overlap(t, u)), G.clear_of(r, t), x)),
          P.and_l(G.clear_of(queue, u), all_clear(r, queue), e)),
        clear_push(r, t, queue, P.and_r(Bool.not(G.overlap(t, u)), G.clear_of(r, t), x),
          P.and_r(G.clear_of(queue, u), all_clear(r, queue), e)))

def clear_new(us: +List<G.Tile>, +t: G.Tile, +queue: +List<G.Tile>,
    +e: Yes(all_clear(us, t <> queue))) -> Yes(G.clear_of(us, t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(Bool.not(G.overlap(t, u)), G.clear_of(r, t),
        flip(u, t, P.and_l(Bool.not(G.overlap(u, t)), G.clear_of(queue, u),
          P.and_l(G.clear_of(t <> queue, u), all_clear(r, t <> queue), e))),
        clear_new(r, t, queue, P.and_r(G.clear_of(t <> queue, u), all_clear(r, t <> queue), e)))

def clear_old(us: +List<G.Tile>, +t: G.Tile, +queue: +List<G.Tile>,
    +e: Yes(all_clear(us, t <> queue))) -> Yes(all_clear(us, queue)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(G.clear_of(queue, u), all_clear(r, queue),
        P.and_r(Bool.not(G.overlap(u, t)), G.clear_of(queue, u),
          P.and_l(G.clear_of(t <> queue, u), all_clear(r, t <> queue), e)),
        clear_old(r, t, queue, P.and_r(G.clear_of(t <> queue, u), all_clear(r, t <> queue), e)))

def clear_nil(us: +List<G.Tile>) -> Yes(all_clear(us, Nil{})):
  match us:
    case Nil{}:
      {==}
    case u <> r:
      clear_nil(r)

def not_not(b: Bool) -> {Bool.not(Bool.not(b)) == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# A tile that is no node stays in any case.
def stay_put(node: Bool, x: Bool, -t: G.Tile, -us: +List<G.Tile>) ->
    {put(Bool.and(Bool.or(Bool.not(node), x), Bool.not(node)), t, us) == put(Bool.not(node), t, us) : +List<G.Tile>}:
  match node x:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} _:
      {==}

# The second round leaves the blocks of the first alone,
def first_keeps(ts: +List<G.Tile>, +queue: +List<G.Tile>) ->
    {early(False{}, first(True{}, ts, queue)) == early(False{}, ts) : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      +rest = first(True{}, us, put(queued(True{}, t, queue), t, queue))
      +x = Bool.and(fits(queue, t), Bool.not(replaced(True{}, rest, t)))
      %Equal.sym(+List<G.Tile>, early(False{}, put(Bool.or(Bool.not(is_node(t)), x), t, rest)),
        put(Bool.and(Bool.or(Bool.not(is_node(t)), x), Bool.not(is_node(t))), t, early(False{}, rest)),
        early_put(False{}, Bool.or(Bool.not(is_node(t)), x), t, rest)) :
        {_ == put(Bool.not(is_node(t)), t, early(False{}, us)) : +List<G.Tile>}
      %Equal.sym(+List<G.Tile>, early(False{}, rest), early(False{}, us), first_keeps(us, put(queued(True{}, t, queue), t, queue))) :
        {put(Bool.and(Bool.or(Bool.not(is_node(t)), x), Bool.not(is_node(t))), t, _) == put(Bool.not(is_node(t)), t, early(False{}, us)) : +List<G.Tile>}
      stay_put(is_node(t), x, t, early(False{}, us))

# and so does the sieve between them.
def sift_keeps(ts: +List<G.Tile>, +es: +List<G.Tile>) -> {early(False{}, sift(ts, es)) == early(False{}, ts) : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      +x = G.clear_of(es, t)
      %Equal.sym(+List<G.Tile>, early(False{}, put(Bool.or(Bool.not(is_node(t)), x), t, sift(us, es))),
        put(Bool.and(Bool.or(Bool.not(is_node(t)), x), Bool.not(is_node(t))), t, early(False{}, sift(us, es))),
        early_put(False{}, Bool.or(Bool.not(is_node(t)), x), t, sift(us, es))) :
        {_ == put(Bool.not(is_node(t)), t, early(False{}, us)) : +List<G.Tile>}
      %Equal.sym(+List<G.Tile>, early(False{}, sift(us, es)), early(False{}, us), sift_keeps(us, es)) :
        {put(Bool.and(Bool.or(Bool.not(is_node(t)), x), Bool.not(is_node(t))), t, _) == put(Bool.not(is_node(t)), t, early(False{}, us)) : +List<G.Tile>}
      stay_put(is_node(t), x, t, early(False{}, us))

def sift_put(node: Bool, x: Bool, +t: G.Tile, +ns: +List<G.Tile>, +es: +List<G.Tile>, e: {G.clear_of(es, t) == x : Bool}, h: Yes(all_clear(ns, es))) ->
    Yes(all_clear(put(Bool.and(Bool.or(Bool.not(node), x), Bool.not(Bool.not(node))), t, ns), es)):
  match node x:
    case True{} True{}:
      P.and_i(G.clear_of(es, t), all_clear(ns, es), e, h)
    case True{} False{}:
      h
    case False{} _:
      h

# After the sieve every node clears es.
def sift_clear(ts: +List<G.Tile>, +es: +List<G.Tile>) -> Yes(all_clear(early(True{}, sift(ts, es)), es)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      +x = G.clear_of(es, t)
      %Equal.sym(+List<G.Tile>, early(True{}, put(Bool.or(Bool.not(is_node(t)), x), t, sift(us, es))),
        put(Bool.and(Bool.or(Bool.not(is_node(t)), x), Bool.not(Bool.not(is_node(t)))), t, early(True{}, sift(us, es))),
        early_put(True{}, Bool.or(Bool.not(is_node(t)), x), t, sift(us, es))) : Yes(all_clear(_, es))
      sift_put(is_node(t), x, t, early(True{}, sift(us, es)), es, {==}, sift_clear(us, es))

def clear_put(b: Bool, c: Bool, +t: G.Tile, +ns: +List<G.Tile>, -ms: +List<G.Tile>, +es: +List<G.Tile>, h: Yes(all_clear(put(c, t, ms), es)),
  k: Yes(all_clear(ms, es)) -> Yes(all_clear(ns, es))) -> Yes(all_clear(put(Bool.and(b, c), t, ns), es)):
  match b c:
    case True{} True{}:
      +g = {h : Yes(Bool.and(G.clear_of(es, t), all_clear(ms, es)))}
      P.and_i(G.clear_of(es, t), all_clear(ns, es), P.and_l(G.clear_of(es, t), all_clear(ms, es), g), k(P.and_r(G.clear_of(es, t), all_clear(ms, es), g)))
    case True{} False{}:
      k(h)
    case False{} True{}:
      k(P.and_r(G.clear_of(es, t), all_clear(ms, es), h))
    case False{} False{}:
      k(h)

def first_clear(ts: +List<G.Tile>, +queue: +List<G.Tile>, +es: +List<G.Tile>, h: Yes(all_clear(early(True{}, ts), es))) ->
    Yes(all_clear(early(True{}, first(True{}, ts, queue)), es)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      +rest = first(True{}, us, put(queued(True{}, t, queue), t, queue))
      %Equal.sym(+List<G.Tile>, early(True{}, put(stays(True{}, t, queue, rest), t, rest)),
        put(Bool.and(stays(True{}, t, queue, rest), Bool.not(waits(True{}, t))), t, early(True{}, rest)),
        early_put(True{}, stays(True{}, t, queue, rest), t, rest)) : Yes(all_clear(_, es))
      clear_put(stays(True{}, t, queue, rest), Bool.not(waits(True{}, t)), t, early(True{}, rest), early(True{}, us), es, h,
        k => first_clear(us, put(queued(True{}, t, queue), t, queue), es, k))

def all_from(node: Bool, +u: G.Tile, +r: +List<G.Tile>, +t: G.Tile, a: Yes(G.clear_of(put(Bool.not(node), u, early(False{}, r)), t)),
  b: Yes(G.clear_of(put(Bool.not(Bool.not(node)), u, early(True{}, r)), t)),
  k: Yes(G.clear_of(early(False{}, r), t)) -> Yes(G.clear_of(early(True{}, r), t)) -> Yes(G.clear_of(r, t))) -> Yes(G.clear_of(u <> r, t)):
  match node:
    case True{}:
      +c = {b : Yes(Bool.and(Bool.not(G.overlap(t, u)), G.clear_of(early(True{}, r), t)))}
      P.and_i(Bool.not(G.overlap(t, u)), G.clear_of(r, t), P.and_l(Bool.not(G.overlap(t, u)), G.clear_of(early(True{}, r), t), c),
        k(a, P.and_r(Bool.not(G.overlap(t, u)), G.clear_of(early(True{}, r), t), c)))
    case False{}:
      +c = {a : Yes(Bool.and(Bool.not(G.overlap(t, u)), G.clear_of(early(False{}, r), t)))}
      P.and_i(Bool.not(G.overlap(t, u)), G.clear_of(r, t), P.and_l(Bool.not(G.overlap(t, u)), G.clear_of(early(False{}, r), t), c),
        k(P.and_r(Bool.not(G.overlap(t, u)), G.clear_of(early(False{}, r), t), c), b))

# What clears both rounds clears all.
def clear_both(us: +List<G.Tile>, +t: G.Tile, a: Yes(G.clear_of(early(False{}, us), t)), b: Yes(G.clear_of(early(True{}, us), t))) -> Yes(G.clear_of(us, t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      all_from(is_node(u), u, r, t, a, b, x => y => clear_both(r, t, x, y))

def mix_step(node: Bool, +t: G.Tile, +r: +List<G.Tile>, +a: Yes(G.apart(put(Bool.not(node), t, early(False{}, r)))),
  +b: Yes(G.apart(put(Bool.not(Bool.not(node)), t, early(True{}, r)))),
  +c: Yes(all_clear(put(Bool.not(Bool.not(node)), t, early(True{}, r)), put(Bool.not(node), t, early(False{}, r)))),
  k: Yes(G.apart(early(False{}, r))) -> Yes(G.apart(early(True{}, r))) -> Yes(all_clear(early(True{}, r), early(False{}, r))) -> Yes(G.apart(r))) ->
    Yes(G.apart(t <> r)):
  match node:
    case True{}:
      +es = early(False{}, r)
      +ns = early(True{}, r)
      P.and_i(G.clear_of(r, t), G.apart(r),
        clear_both(r, t, P.and_l(G.clear_of(es, t), all_clear(ns, es), c), P.and_l(G.clear_of(ns, t), G.apart(ns), b)),
        k(a, P.and_r(G.clear_of(ns, t), G.apart(ns), b), P.and_r(G.clear_of(es, t), all_clear(ns, es), c)))
    case False{}:
      +es = early(False{}, r)
      +ns = early(True{}, r)
      P.and_i(G.clear_of(r, t), G.apart(r),
        clear_both(r, t, P.and_l(G.clear_of(es, t), G.apart(es), a), clear_new(ns, t, es, c)),
        k(P.and_r(G.clear_of(es, t), G.apart(es), a), b, clear_old(ns, t, es, c)))

# Both rounds without overlap, and none between them: no overlap at all.
def mix(ts: +List<G.Tile>, a: Yes(G.apart(early(False{}, ts))), b: Yes(G.apart(early(True{}, ts))),
  c: Yes(all_clear(early(True{}, ts), early(False{}, ts)))) -> Yes(G.apart(ts)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      mix_step(is_node(t), t, r, a, b, c, x => y => z => mix(r, x, y, z))

def round_apart(+late: Bool, +ts: +List<G.Tile>) -> Yes(G.apart(early(late, first(late, ts, Nil{})))):
  P.and_r(all_fit(early(late, first(late, ts, Nil{})), Nil{}), G.apart(early(late, first(late, ts, Nil{}))), first_ok(late, ts, Nil{}))

def survivors_early(+ts: +List<G.Tile>) -> {early(False{}, survivors(ts)) == early(False{}, first(False{}, ts, Nil{})) : +List<G.Tile>}:
  +a = first(False{}, ts, Nil{})
  Equal.trans(+List<G.Tile>, early(False{}, survivors(ts)), early(False{}, sifted(a)), early(False{}, a), first_keeps(sifted(a), Nil{}), sift_keeps(a, early(False{}, a)))

def survivors_separate(+ts: +List<G.Tile>) -> Yes(G.apart(survivors(ts))):
  +a = first(False{}, ts, Nil{})
  +e = survivors_early(ts)
  mix(survivors(ts),
    (%Equal.sym(+List<G.Tile>, early(False{}, survivors(ts)), early(False{}, a), e) : Yes(G.apart(_)); round_apart(False{}, ts)),
    round_apart(True{}, sifted(a)),
    (%Equal.sym(+List<G.Tile>, early(False{}, survivors(ts)), early(False{}, a), e) : Yes(all_clear(early(True{}, survivors(ts)), _));
      first_clear(sifted(a), Nil{}, early(False{}, a), sift_clear(a, early(False{}, a)))))

# A print without overlaps is built as it is.

def apart_fits(queue: +List<G.Tile>, +t: G.Tile, +e: Yes(G.clear_of(queue, t))) ->
    Yes(fits(queue, t)):
  match queue:
    case Nil{}:
      {==}
    case +u <> +us:
      P.and_i(lands(t, u), fits(us, t),
        O.or_l(Bool.not(G.overlap(t, u)), Bool.and(replaces(t, u), same_place(t, u)),
          P.and_l(Bool.not(G.overlap(t, u)), G.clear_of(us, t), e)),
        apart_fits(us, t, P.and_r(Bool.not(G.overlap(t, u)), G.clear_of(us, t), e)))

def apart_unreplaced(+late: Bool, us: +List<G.Tile>, +t: G.Tile, +e: Yes(G.clear_of(us, t))) ->
    Yes(Bool.not(replaced(late, us, t))):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      O.nor_i(Bool.and(Bool.not(waits(late, u)), same_place(u, t)), replaced(late, r, t),
        P.not_i(Bool.and(Bool.not(waits(late, u)), same_place(u, t)), y =>
          P.not_yes(G.overlap(u, t),
            flip(t, u, P.and_l(Bool.not(G.overlap(t, u)), G.clear_of(r, t), e)),
            place_overlap(u, t, P.and_r(Bool.not(waits(late, u)), same_place(u, t), y)))),
        apart_unreplaced(late, r, t, P.and_r(Bool.not(G.overlap(t, u)), G.clear_of(r, t), e)))

def early_apart_step(b: Bool, +u: G.Tile, +us: +List<G.Tile>, +t: G.Tile,
    x: Yes(Bool.not(G.overlap(t, u))), y: Yes(G.clear_of(us, t))) -> Yes(G.clear_of(put(b, u, us), t)):
  match b:
    case False{}:
      y
    case True{}:
      P.and_i(Bool.not(G.overlap(t, u)), G.clear_of(us, t), x, y)

def early_apart(+late: Bool, us: +List<G.Tile>, +t: G.Tile, +e: Yes(G.clear_of(us, t))) ->
    Yes(G.clear_of(early(late, us), t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      early_apart_step(Bool.not(waits(late, u)), u, early(late, r), t,
        P.and_l(Bool.not(G.overlap(t, u)), G.clear_of(r, t), e),
        early_apart(late, r, t, P.and_r(Bool.not(G.overlap(t, u)), G.clear_of(r, t), e)))

def put_clear(b: Bool, +t: G.Tile, +us: +List<G.Tile>, +queue: +List<G.Tile>,
    x: Yes(G.clear_of(us, t)), c: Yes(all_clear(us, queue))) -> Yes(all_clear(us, put(b, t, queue))):
  match b:
    case False{}:
      c
    case True{}:
      clear_push(us, t, queue, x, c)

def put_yes(b: Bool, -t: G.Tile, -us: +List<G.Tile>, e: Yes(b)) ->
    {put(b, t, us) == t <> us : +List<G.Tile>}:
  match b:
    case False{}:
      Empty.absurd({us == t <> us : +List<G.Tile>}, A.false_true(e))
    case True{}:
      {==}

def first_same(+late: Bool, ts: +List<G.Tile>, +queue: +List<G.Tile>, +s: Yes(G.apart(ts)),
    +c: Yes(all_clear(ts, queue))) -> {first(late, ts, queue) == ts : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(+List<G.Tile>, first(late, us, put(queued(late, t, queue), t, queue)), us,
        first_same(late, us, put(queued(late, t, queue), t, queue), P.and_r(G.clear_of(us, t), G.apart(us), s),
          put_clear(queued(late, t, queue), t, us, queue, P.and_l(G.clear_of(us, t), G.apart(us), s),
            P.and_r(G.clear_of(queue, t), all_clear(us, queue), c)))) :
        {close(late, t, queue, _) == t <> us : +List<G.Tile>}
      put_yes(stays(late, t, queue, us), t, us,
        O.or_r(waits(late, t), Bool.and(fits(queue, t), Bool.not(replaced(late, us, t))),
          P.and_i(fits(queue, t), Bool.not(replaced(late, us, t)),
            apart_fits(queue, t, P.and_l(G.clear_of(queue, t), all_clear(us, queue), c)),
            apart_unreplaced(late, us, t, P.and_l(G.clear_of(us, t), G.apart(us), s)))))

def split_step(node: Bool, +t: G.Tile, +r: +List<G.Tile>, +x: Yes(G.clear_of(early(False{}, r), t)), +y: Yes(G.clear_of(early(True{}, r), t)),
  z: Yes(all_clear(early(True{}, r), early(False{}, r)))) ->
    Yes(all_clear(put(Bool.not(Bool.not(node)), t, early(True{}, r)), put(Bool.not(node), t, early(False{}, r)))):
  match node:
    case True{}:
      P.and_i(G.clear_of(early(False{}, r), t), all_clear(early(True{}, r), early(False{}, r)), x, z)
    case False{}:
      clear_push(early(True{}, r), t, early(False{}, r), y, z)

def split(ts: +List<G.Tile>, +s: Yes(G.apart(ts))) -> Yes(all_clear(early(True{}, ts), early(False{}, ts))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      +c = P.and_l(G.clear_of(r, t), G.apart(r), s)
      split_step(is_node(t), t, r, early_apart(False{}, r, t, c), early_apart(True{}, r, t, c), split(r, P.and_r(G.clear_of(r, t), G.apart(r), s)))

def sift_stay(node: Bool, +t: G.Tile, +r: +List<G.Tile>, -out: +List<G.Tile>, +es: +List<G.Tile>, +h: Yes(all_clear(put(Bool.not(Bool.not(node)), t, early(True{}, r)), es)),
  k: Yes(all_clear(early(True{}, r), es)) -> {out == r : +List<G.Tile>}) -> {put(Bool.or(Bool.not(node), G.clear_of(es, t)), t, out) == t <> r : +List<G.Tile>}:
  match node:
    case True{}:
      %Equal.sym(+List<G.Tile>, out, r, k(P.and_r(G.clear_of(es, t), all_clear(early(True{}, r), es), h))) : {put(G.clear_of(es, t), t, _) == t <> r : +List<G.Tile>}
      put_yes(G.clear_of(es, t), t, r, P.and_l(G.clear_of(es, t), all_clear(early(True{}, r), es), h))
    case False{}:
      Equal.cong(+List<G.Tile>, +List<G.Tile>, q => t <> q, out, r, k(h))

def sift_same(ts: +List<G.Tile>, +es: +List<G.Tile>, h: Yes(all_clear(early(True{}, ts), es))) -> {sift(ts, es) == ts : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      sift_stay(is_node(t), t, r, sift(r, es), es, h, k => sift_same(r, es, k))

def survivors_same(+ts: +List<G.Tile>, +s: Yes(G.apart(ts))) -> {survivors(ts) == ts : +List<G.Tile>}:
  %Equal.sym(+List<G.Tile>, first(False{}, ts, Nil{}), ts, first_same(False{}, ts, Nil{}, s, clear_nil(ts))) :
    {first(True{}, sifted(_), Nil{}) == ts : +List<G.Tile>}
  %Equal.sym(+List<G.Tile>, sifted(ts), ts, sift_same(ts, early(False{}, ts), split(ts, s))) :
    {first(True{}, _, Nil{}) == ts : +List<G.Tile>}
  first_same(True{}, ts, Nil{}, s, clear_nil(ts))

# ---- Boxes and cost ----

def join(b: B.Bounds, c: B.Bounds) -> B.Bounds:
  match b:
    case B.Bounds{l, d, r, u}:
      match c:
        case B.Bounds{l2, d2, r2, u2}:
          B.Bounds{Nat.min(l, l2), Nat.min(d, d2), Nat.max(r, r2), Nat.max(u, u2)}

def tile_box(t: G.Tile) -> B.Bounds:
  match t:
    case G.Tile{+b, +x, +y, rot, item, to, links}:
      B.Bounds{x, y, Nat.add(x, G.size(b)), Nat.add(y, G.size(b))}

def four(a: Bool, b: Bool, c: Bool, d: Bool) -> Bool:
  Bool.and(Bool.and(a, b), Bool.and(c, d))

# b lies in c.
def within(b: B.Bounds, c: B.Bounds) -> Bool:
  match b:
    case B.Bounds{l, d, r, u}:
      match c:
        case B.Bounds{l2, d2, r2, u2}:
          four(Nat.is_le(l2, l), Nat.is_le(d2, d), Nat.is_le(r, r2), Nat.is_le(u, u2))

def all_in(ts: +List<G.Tile>, +c: B.Bounds) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(within(tile_box(t), c), all_in(r, c))

def four_i(a: Bool, b: Bool, c: Bool, d: Bool, x: Yes(a), y: Yes(b), z: Yes(c), w: Yes(d)) -> Yes(four(a, b, c, d)):
  match a b c d:
    case True{} True{} True{} True{}:
      {==}
    case False{} _ _ _:
      x
    case True{} False{} _ _:
      y
    case True{} True{} False{} _:
      z
    case True{} True{} True{} False{}:
      w

def four_1(+a: Bool, +b: Bool, +c: Bool, +d: Bool, e: Yes(four(a, b, c, d))) -> Yes(a):
  P.and_l(a, b, P.and_l(Bool.and(a, b), Bool.and(c, d), e))

def four_2(+a: Bool, +b: Bool, +c: Bool, +d: Bool, e: Yes(four(a, b, c, d))) -> Yes(b):
  P.and_r(a, b, P.and_l(Bool.and(a, b), Bool.and(c, d), e))

def four_3(+a: Bool, +b: Bool, +c: Bool, +d: Bool, e: Yes(four(a, b, c, d))) -> Yes(c):
  P.and_l(c, d, P.and_r(Bool.and(a, b), Bool.and(c, d), e))

def four_4(+a: Bool, +b: Bool, +c: Bool, +d: Bool, e: Yes(four(a, b, c, d))) -> Yes(d):
  P.and_r(c, d, P.and_r(Bool.and(a, b), Bool.and(c, d), e))

def pick_least(-m: Nat, -a: Nat, -b: Nat, -d: Nat, c: {m == a : Nat} | {m == b : Nat}, x: Yes(Nat.is_le(d, a)),
  y: Yes(Nat.is_le(d, b))) -> Yes(Nat.is_le(d, m)):
  match c:
    case Inl{e}:
      %Equal.sym(Nat, m, a, e) : {Nat.is_le(d, _) == True{} : Bool}
      x
    case Inr{e}:
      %Equal.sym(Nat, m, b, e) : {Nat.is_le(d, _) == True{} : Bool}
      y

def le_min(-d: Nat, +a: Nat, +b: Nat, x: Yes(Nat.is_le(d, a)), y: Yes(Nat.is_le(d, b))) ->
    Yes(Nat.is_le(d, Nat.min(a, b))):
  pick_least(Nat.min(a, b), a, b, d, P.min_is(a, b), x, y)

def within_refl(b: B.Bounds) -> Yes(within(b, b)):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      four_i(Nat.is_le(l, l), Nat.is_le(d, d), Nat.is_le(r, r), Nat.is_le(u, u), A.le_refl(l), A.le_refl(d),
        A.le_refl(r), A.le_refl(u))

def within_trans(b: B.Bounds, c: B.Bounds, e: B.Bounds, +x: Yes(within(b, c)), +y: Yes(within(c, e))) ->
    Yes(within(b, e)):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      match c:
        case B.Bounds{+l2, +d2, +r2, +u2}:
          match e:
            case B.Bounds{+l3, +d3, +r3, +u3}:
              +a1 = Nat.is_le(l2, l)
              +a2 = Nat.is_le(d2, d)
              +a3 = Nat.is_le(r, r2)
              +a4 = Nat.is_le(u, u2)
              +b1 = Nat.is_le(l3, l2)
              +b2 = Nat.is_le(d3, d2)
              +b3 = Nat.is_le(r2, r3)
              +b4 = Nat.is_le(u2, u3)
              four_i(Nat.is_le(l3, l), Nat.is_le(d3, d), Nat.is_le(r, r3), Nat.is_le(u, u3),
                A.le_trans(l3, l2, l, four_1(b1, b2, b3, b4, y), four_1(a1, a2, a3, a4, x)),
                A.le_trans(d3, d2, d, four_2(b1, b2, b3, b4, y), four_2(a1, a2, a3, a4, x)),
                A.le_trans(r, r2, r3, four_3(a1, a2, a3, a4, x), four_3(b1, b2, b3, b4, y)),
                A.le_trans(u, u2, u3, four_4(a1, a2, a3, a4, x), four_4(b1, b2, b3, b4, y)))

def join_l(b: B.Bounds, c: B.Bounds) -> Yes(within(b, join(b, c))):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      match c:
        case B.Bounds{+l2, +d2, +r2, +u2}:
          four_i(Nat.is_le(Nat.min(l, l2), l), Nat.is_le(Nat.min(d, d2), d), Nat.is_le(r, Nat.max(r, r2)),
            Nat.is_le(u, Nat.max(u, u2)), P.min_le_l(l, l2), P.min_le_l(d, d2), P.max_ge_l(r, r2), P.max_ge_l(u, u2))

def join_r(b: B.Bounds, c: B.Bounds) -> Yes(within(c, join(b, c))):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      match c:
        case B.Bounds{+l2, +d2, +r2, +u2}:
          four_i(Nat.is_le(Nat.min(l, l2), l2), Nat.is_le(Nat.min(d, d2), d2), Nat.is_le(r2, Nat.max(r, r2)),
            Nat.is_le(u2, Nat.max(u, u2)), P.min_le_r(l, l2), P.min_le_r(d, d2), P.max_ge_r(r, r2), P.max_ge_r(u, u2))

def join_least(b: B.Bounds, c: B.Bounds, e: B.Bounds, +x: Yes(within(b, e)), +y: Yes(within(c, e))) ->
    Yes(within(join(b, c), e)):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      match c:
        case B.Bounds{+l2, +d2, +r2, +u2}:
          match e:
            case B.Bounds{+l3, +d3, +r3, +u3}:
              +a1 = Nat.is_le(l3, l)
              +a2 = Nat.is_le(d3, d)
              +a3 = Nat.is_le(r, r3)
              +a4 = Nat.is_le(u, u3)
              +b1 = Nat.is_le(l3, l2)
              +b2 = Nat.is_le(d3, d2)
              +b3 = Nat.is_le(r2, r3)
              +b4 = Nat.is_le(u2, u3)
              four_i(Nat.is_le(l3, Nat.min(l, l2)), Nat.is_le(d3, Nat.min(d, d2)), Nat.is_le(Nat.max(r, r2), r3),
                Nat.is_le(Nat.max(u, u2), u3),
                le_min(l3, l, l2, four_1(a1, a2, a3, a4, x), four_1(b1, b2, b3, b4, y)),
                le_min(d3, d, d2, four_2(a1, a2, a3, a4, x), four_2(b1, b2, b3, b4, y)),
                P.max_le(r, r2, r3, four_3(a1, a2, a3, a4, x), four_3(b1, b2, b3, b4, y)),
                P.max_le(u, u2, u3, four_4(a1, a2, a3, a4, x), four_4(b1, b2, b3, b4, y)))

def widen_join(b: B.Bounds, x: Nat, y: Nat, s: Nat) ->
    {L.widen(b, x, y, s) == join(b, B.Bounds{x, y, Nat.add(x, s), Nat.add(y, s)}) : B.Bounds}:
  match b:
    case B.Bounds{l, d, r, u}:
      {==}

def bounds_cons(t: G.Tile, u: G.Tile, r: +List<G.Tile>) ->
    {L.bounds(t <> u <> r) == join(L.bounds(u <> r), tile_box(t)) : B.Bounds}:
  match t:
    case G.Tile{+b, x, y, rot, item, to, links}:
      widen_join(L.bounds(u <> r), x, y, G.size(b))

def bounds_one(t: G.Tile) -> {L.bounds(t <> Nil{}) == tile_box(t) : B.Bounds}:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      {==}

def all_wider(ts: +List<G.Tile>, +c: B.Bounds, +e: B.Bounds, +x: Yes(all_in(ts, c)), +y: Yes(within(c, e))) ->
    Yes(all_in(ts, e)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      P.and_i(within(tile_box(t), e), all_in(r, e),
        within_trans(tile_box(t), c, e, P.and_l(within(tile_box(t), c), all_in(r, c), x), y),
        all_wider(r, c, e, P.and_r(within(tile_box(t), c), all_in(r, c), x), y))

# The box read from the tiles holds them all,
def bounds_hold(ts: +List<G.Tile>) -> Yes(all_in(ts, L.bounds(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, r}:
      match r:
        case Nil{}:
          %Equal.sym(B.Bounds, L.bounds(t <> Nil{}), tile_box(t), bounds_one(t)) :
            {Bool.and(within(tile_box(t), _), True{}) == True{} : Bool}
          P.and_i(within(tile_box(t), tile_box(t)), True{}, within_refl(tile_box(t)), {==})
        case Con{+u, +s}:
          +b = L.bounds(u <> s)
          %Equal.sym(B.Bounds, L.bounds(t <> u <> s), join(b, tile_box(t)), bounds_cons(t, u, s)) :
            {all_in(t <> u <> s, _) == True{} : Bool}
          P.and_i(within(tile_box(t), join(b, tile_box(t))), all_in(u <> s, join(b, tile_box(t))),
            join_r(b, tile_box(t)), all_wider(u <> s, b, join(b, tile_box(t)), bounds_hold(u <> s), join_l(b, tile_box(t))))

# and is the smallest that does.
def bounds_least(ts: +List<G.Tile>, +c: B.Bounds, f: Yes(filled(ts)), +x: Yes(all_in(ts, c))) ->
    Yes(within(L.bounds(ts), c)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(within(B.Bounds{0n, 0n, 0n, 0n}, c)), A.false_true(f))
    case Con{+t, r}:
      match r:
        case Nil{}:
          %Equal.sym(B.Bounds, L.bounds(t <> Nil{}), tile_box(t), bounds_one(t)) : {within(_, c) == True{} : Bool}
          P.and_l(within(tile_box(t), c), True{}, x)
        case Con{+u, +s}:
          %Equal.sym(B.Bounds, L.bounds(t <> u <> s), join(L.bounds(u <> s), tile_box(t)), bounds_cons(t, u, s)) :
            {within(_, c) == True{} : Bool}
          join_least(L.bounds(u <> s), tile_box(t), c,
            bounds_least(u <> s, c, {==}, P.and_r(within(tile_box(t), c), all_in(u <> s, c), x)),
            P.and_l(within(tile_box(t), c), all_in(u <> s, c), x))

def box_area(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{left, bottom, right, top}:
      Nat.mul(Nat.sub(right, left), Nat.sub(top, bottom))

# The area of the tiles' own box. The layout's width and height don't count.
def area(l: G.Layout) -> Nat:
  match l:
    case G.Layout{w, h, ts}:
      box_area(L.bounds(ts))

def cost_sum(ts: +List<G.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(G.cost(G.block_of(t)), cost_sum(r))

def cost(l: G.Layout) -> Nat:
  match l:
    case G.Layout{w, h, ts}:
      cost_sum(ts)

def tiles(l: G.Layout) -> +List<G.Tile>:
  match l:
    case G.Layout{w, h, ts}:
      ts

def area_within(b: B.Bounds, c: B.Bounds, +e: Yes(within(b, c))) -> Yes(Nat.is_le(box_area(b), box_area(c))):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      match c:
        case B.Bounds{+l2, +d2, +r2, +u2}:
          +a1 = Nat.is_le(l2, l)
          +a2 = Nat.is_le(d2, d)
          +a3 = Nat.is_le(r, r2)
          +a4 = Nat.is_le(u, u2)
          A.mul_le_mul(Nat.sub(r, l), Nat.sub(r2, l2), Nat.sub(u, d), Nat.sub(u2, d2),
            O.sub_mono(l2, l, r, r2, four_1(a1, a2, a3, a4, e), four_3(a1, a2, a3, a4, e)),
            O.sub_mono(d2, d, u, u2, four_2(a1, a2, a3, a4, e), four_4(a1, a2, a3, a4, e)))

# ---- What a tile is, without its rotation, setting and links ----

def bare(t: G.Tile) -> G.Tile:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      G.Tile{b, x, y, Game.East{}, None{}, None{}, Nil{}}

def bares(ts: +List<G.Tile>) -> +List<G.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      bare(t) <> bares(r)

def box_bare(t: G.Tile) -> {tile_box(t) == tile_box(bare(t)) : B.Bounds}:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      {==}

def block_bare(t: G.Tile) -> {G.block_of(t) == G.block_of(bare(t)) : G.Block}:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      {==}

def overlap_bare(t: G.Tile, u: G.Tile) -> {G.overlap(t, u) == G.overlap(bare(t), bare(u)) : Bool}:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      match u:
        case G.Tile{b2, x2, y2, rot2, item2, to2, links2}:
          {==}

def clear_bare(ts: +List<G.Tile>, +t: G.Tile) -> {G.clear_of(ts, t) == G.clear_of(bares(ts), bare(t)) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      %overlap_bare(t, u) : {G.clear_of(u <> r, t) == Bool.and(Bool.not(_), G.clear_of(bares(r), bare(t))) : Bool}
      %clear_bare(r, t) : {G.clear_of(u <> r, t) == Bool.and(Bool.not(G.overlap(t, u)), _) : Bool}
      {==}

def apart_bare(ts: +List<G.Tile>) -> {G.apart(ts) == G.apart(bares(ts)) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %clear_bare(r, t) : {G.apart(t <> r) == Bool.and(_, G.apart(bares(r))) : Bool}
      %apart_bare(r) : {G.apart(t <> r) == Bool.and(G.clear_of(r, t), _) : Bool}
      {==}

def bounds_bare(ts: +List<G.Tile>) -> {L.bounds(ts) == L.bounds(bares(ts)) : B.Bounds}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, r}:
      match r:
        case Nil{}:
          %Equal.sym(B.Bounds, L.bounds(t <> Nil{}), tile_box(t), bounds_one(t)) :
            {_ == L.bounds(bare(t) <> Nil{}) : B.Bounds}
          %Equal.sym(B.Bounds, L.bounds(bare(t) <> Nil{}), tile_box(bare(t)), bounds_one(bare(t))) :
            {tile_box(t) == _ : B.Bounds}
          box_bare(t)
        case Con{+u, +s}:
          %Equal.sym(B.Bounds, L.bounds(t <> u <> s), join(L.bounds(u <> s), tile_box(t)), bounds_cons(t, u, s)) :
            {_ == L.bounds(bare(t) <> bare(u) <> bares(s)) : B.Bounds}
          %Equal.sym(B.Bounds, L.bounds(bare(t) <> bare(u) <> bares(s)),
            join(L.bounds(bare(u) <> bares(s)), tile_box(bare(t))), bounds_cons(bare(t), bare(u), bares(s))) :
            {join(L.bounds(u <> s), tile_box(t)) == _ : B.Bounds}
          %box_bare(t) : {join(L.bounds(u <> s), tile_box(t)) == join(L.bounds(bare(u) <> bares(s)), _) : B.Bounds}
          %bounds_bare(u <> s) : {join(L.bounds(u <> s), tile_box(t)) == join(_, tile_box(t)) : B.Bounds}
          {==}

def cost_bare(ts: +List<G.Tile>) -> {cost_sum(ts) == cost_sum(bares(ts)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %block_bare(t) : {cost_sum(t <> r) == Nat.add(G.cost(_), cost_sum(bares(r))) : Nat}
      %cost_bare(r) : {cost_sum(t <> r) == Nat.add(G.cost(G.block_of(t)), _) : Nat}
      {==}

# ---- A choice of a file's tiles is no larger and costs no more ----

def part_in(ts: +List<G.Tile>, -us: +List<G.Tile>, +c: B.Bounds, p: Part(ts, us), +f: Yes(all_in(ts, c))) ->
    Yes(all_in(us, c)):
  match ts:
    case Nil{}:
      %Equal.sym(+List<G.Tile>, us, Nil{}, p) : {all_in(_, c) == True{} : Bool}
      {==}
    case Con{+t, +r}:
      match p:
        case Inl{q}:
          part_in(r, us, c, q, P.and_r(within(tile_box(t), c), all_in(r, c), f))
        case Inr{(vs, e, q)}:
          %Equal.sym(+List<G.Tile>, us, t <> vs, e) : {all_in(_, c) == True{} : Bool}
          P.and_i(within(tile_box(t), c), all_in(vs, c), P.and_l(within(tile_box(t), c), all_in(r, c), f),
            part_in(r, vs, c, q, P.and_r(within(tile_box(t), c), all_in(r, c), f)))

def part_cost(ts: +List<G.Tile>, +us: +List<G.Tile>, p: Part(ts, us)) -> Yes(Nat.is_le(cost_sum(us), cost_sum(ts))):
  match ts:
    case Nil{}:
      %Equal.sym(+List<G.Tile>, us, Nil{}, p) : {Nat.is_le(cost_sum(_), 0n) == True{} : Bool}
      {==}
    case Con{+t, +r}:
      match p:
        case Inl{q}:
          A.le_trans(cost_sum(us), cost_sum(r), cost_sum(t <> r), part_cost(r, us, q),
            A.le_add_l(G.cost(G.block_of(t)), cost_sum(r)))
        case Inr{(+vs, e, q)}:
          %Equal.sym(+List<G.Tile>, us, t <> vs, e) : {Nat.is_le(cost_sum(_), cost_sum(t <> r)) == True{} : Bool}
          A.add_le_add_l(G.cost(G.block_of(t)), cost_sum(vs), cost_sum(r), part_cost(r, vs, q))

def part_box(+ts: +List<G.Tile>, +us: +List<G.Tile>, p: Part(ts, us), f: Yes(filled(us))) ->
    Yes(within(L.bounds(us), L.bounds(ts))):
  bounds_least(us, L.bounds(ts), f, part_in(ts, us, L.bounds(ts), p, bounds_hold(ts)))

def part_area(+ts: +List<G.Tile>, us: +List<G.Tile>, p: Part(ts, us)) ->
    Yes(Nat.is_le(box_area(L.bounds(us)), box_area(L.bounds(ts)))):
  match us:
    case Nil{}:
      A.zero_le(box_area(L.bounds(ts)))
    case Con{+u, +r}:
      area_within(L.bounds(u <> r), L.bounds(ts), part_box(ts, u <> r, p, {==}))

# us holds some of the file's tiles, in order, with any rotations, settings and
# links. However a player's game picks and links them, these two hold: on a
# phone, with nodes linked by hand, or half built.
def Drawn(+ts: +List<G.Tile>, +us: +List<G.Tile>) -> Type:
  Part(bares(ts), bares(us))

def drawn_area(+ts: +List<G.Tile>, +us: +List<G.Tile>, p: Drawn(ts, us)) ->
    Yes(Nat.is_le(box_area(L.bounds(us)), box_area(L.bounds(ts)))):
  %Equal.sym(B.Bounds, L.bounds(us), L.bounds(bares(us)), bounds_bare(us)) :
    {Nat.is_le(box_area(_), box_area(L.bounds(ts))) == True{} : Bool}
  %Equal.sym(B.Bounds, L.bounds(ts), L.bounds(bares(ts)), bounds_bare(ts)) :
    {Nat.is_le(box_area(L.bounds(bares(us))), box_area(_)) == True{} : Bool}
  part_area(bares(ts), bares(us), p)

def drawn_cost(+ts: +List<G.Tile>, +us: +List<G.Tile>, p: Drawn(ts, us)) ->
    Yes(Nat.is_le(cost_sum(us), cost_sum(ts))):
  %Equal.sym(Nat, cost_sum(us), cost_sum(bares(us)), cost_bare(us)) :
    {Nat.is_le(_, cost_sum(ts)) == True{} : Bool}
  %Equal.sym(Nat, cost_sum(ts), cost_sum(bares(ts)), cost_bare(ts)) :
    {Nat.is_le(cost_sum(bares(us)), _) == True{} : Bool}
  part_cost(bares(ts), bares(us), p)

def part_bare(ts: +List<G.Tile>, -us: +List<G.Tile>, p: Part(ts, us)) -> Part(bares(ts), bares(us)):
  match ts:
    case Nil{}:
      %Equal.sym(+List<G.Tile>, us, Nil{}, p) : {bares(_) == Nil{} : +List<G.Tile>}
      {==}
    case Con{t, +r}:
      match p:
        case Inl{q}:
          Inl{part_bare(r, us, q)}
        case Inr{(vs, e, q)}:
          %Equal.sym(+List<G.Tile>, us, t <> vs, e) : Part(bare(t) <> bares(r), bares(_))
          Inr{(bares(vs), ({==}, part_bare(r, vs, q)))}


# ---- Rotations and links of what gets built ----

# BuildPlan drops the rotation of a block that doesn't rotate: it starts at
# East, the value a file holds for it when the game wrote the file.
def face(b: G.Block, rot: Game.Rot) -> Game.Rot:
  match b:
    case G.Conveyor{}:
      rot
    case G.Titanium{}:
      rot
    case G.Armored{}:
      rot
    case G.Plastanium{}:
      rot
    case o:
      Game.East{}

def span_or(yes: Bool, t: G.Tile, rest: Unit -> Maybe<&2, G.Tile>) -> Maybe<&2, G.Tile>:
  match yes:
    case True{}:
      Some{t}
    case False{}:
      rest(Unit{})

# The next bridge of the same kind to be built.
def next_span(+b: G.Block, ts: +List<G.Tile>) -> Maybe<&2, G.Tile>:
  match ts:
    case Nil{}:
      None{}
    case Con{+t, r}:
      span_or(G.same_span(b, G.block_of(t)), t, u => next_span(b, r))

# ItemBridge.playerPlaced: a bridge just built is linked from the bridge of its
# kind built before it, if that one has no link, is in line and in range but
# not next to it, and isn't what the new one links to. The game stores a bridge
# without a link as a link to nowhere, not as none, so this happens only to
# files that hold no link at all for it.
def hooks(b: G.Block, +x: Nat, +y: Nat, u: G.Tile) -> Bool:
  match u:
    case G.Tile{k, +ux, +uy, rot, item, to, links}:
      Bool.and(Bool.or(Nat.is_eq(x, ux), Nat.is_eq(y, uy)),
        Bool.and(Nat.is_le(Nat.add(B.dist(x, ux), B.dist(y, uy)), G.reach(b)),
          Bool.and(Nat.is_lt(1n, Nat.add(B.dist(x, ux), B.dist(y, uy))), Bool.not(B.points_at(to, x, y)))))

def spot_of(t: G.Tile) -> Game.Link:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      Game.Link{x, y}

def hook(yes: Bool, u: G.Tile) -> Maybe<&2, Game.Link>:
  match yes:
    case True{}:
      Some{spot_of(u)}
    case False{}:
      None{}

def aim(to: Maybe<&2, Game.Link>, +b: G.Block, +x: Nat, +y: Nat, next: Maybe<&2, G.Tile>) -> Maybe<&2, Game.Link>:
  match to:
    case Some{k}:
      Some{k}
    case None{}:
      match next:
        case None{}:
          None{}
        case Some{+u}:
          hook(hooks(b, x, y, u), u)

# Whether a building stands there. A tile that was skipped or replaced doesn't.
def covered(ts: +List<G.Tile>, +x: Nat, +y: Nat) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      Bool.or(G.covers(t, x, y), covered(r, x, y))

def lands_on(+ks: +List<G.Tile>, k: Game.Link) -> Bool:
  match k:
    case Game.Link{x, y}:
      covered(ks, x, y)

def keep_link(yes: Bool, k: Game.Link, r: +List<Game.Link>) -> +List<Game.Link>:
  match yes:
    case True{}:
      k <> r
    case False{}:
      r

# A node skips a link to nothing, and a bridge or driver whose link leads to
# nothing works as one without a link.
def cut_links(links: +List<Game.Link>, +ks: +List<G.Tile>) -> +List<Game.Link>:
  match links:
    case Nil{}:
      Nil{}
    case Con{+k, r}:
      keep_link(lands_on(ks, k), k, cut_links(r, ks))

def keep_to(yes: Bool, k: Game.Link) -> Maybe<&2, Game.Link>:
  match yes:
    case True{}:
      Some{k}
    case False{}:
      None{}

def cut_to(to: Maybe<&2, Game.Link>, +ks: +List<G.Tile>) -> Maybe<&2, Game.Link>:
  match to:
    case None{}:
      None{}
    case Some{+k}:
      keep_to(lands_on(ks, k), k)

def finish(t: G.Tile, +r: +List<G.Tile>, +ks: +List<G.Tile>) -> G.Tile:
  match t:
    case G.Tile{+b, +x, +y, rot, item, to, links}:
      G.Tile{b, x, y, face(b, rot), item, cut_to(aim(to, b, x, y, next_span(b, r)), ks), cut_links(links, ks)}

def settle(ts: +List<G.Tile>, +ks: +List<G.Tile>) -> +List<G.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, +r}:
      finish(t, r, ks) <> settle(r, ks)

def settled(+ks: +List<G.Tile>) -> +List<G.Tile>:
  settle(ks, ks)

# What a player gets from a file, in the file's order.
def built(l: G.Layout) -> G.Layout:
  match l:
    case G.Layout{w, h, ts}:
      G.Layout{w, h, settled(survivors(ts))}

# Settling moves nothing

def finish_bare(t: G.Tile, +r: +List<G.Tile>, +ks: +List<G.Tile>) -> {bare(finish(t, r, ks)) == bare(t) : G.Tile}:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      {==}

def settle_bare(ts: +List<G.Tile>, +ks: +List<G.Tile>) -> {bares(settle(ts, ks)) == bares(ts) : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(G.Tile, bare(finish(t, r, ks)), bare(t), finish_bare(t, r, ks)) :
        {_ <> bares(settle(r, ks)) == bare(t) <> bares(r) : +List<G.Tile>}
      %Equal.sym(+List<G.Tile>, bares(settle(r, ks)), bares(r), settle_bare(r, ks)) :
        {bare(t) <> _ == bare(t) <> bares(r) : +List<G.Tile>}
      {==}

def tiles_built(l: G.Layout) -> {tiles(built(l)) == settled(survivors(tiles(l))) : +List<G.Tile>}:
  match l:
    case G.Layout{w, h, ts}:
      {==}

def built_bare(+l: G.Layout) -> {bares(tiles(built(l))) == bares(survivors(tiles(l))) : +List<G.Tile>}:
  %Equal.sym(+List<G.Tile>, tiles(built(l)), settled(survivors(tiles(l))), tiles_built(l)) :
    {bares(_) == bares(survivors(tiles(l))) : +List<G.Tile>}
  settle_bare(survivors(tiles(l)), survivors(tiles(l)))

def built_drawn(+l: G.Layout) -> Drawn(tiles(l), tiles(built(l))):
  %Equal.sym(+List<G.Tile>, bares(tiles(built(l))), bares(survivors(tiles(l))), built_bare(l)) :
    Part(bares(tiles(l)), _)
  part_bare(tiles(l), survivors(tiles(l)), survivors_part(tiles(l)))

# What a player gets never overlaps.
law built_apart:
  for +l: G.Layout
  Yes(G.apart(tiles(built(l))))

def built_apart(l):
  %Equal.sym(Bool, G.apart(tiles(built(l))), G.apart(bares(tiles(built(l)))), apart_bare(tiles(built(l)))) :
    {_ == True{} : Bool}
  %Equal.sym(+List<G.Tile>, bares(tiles(built(l))), bares(survivors(tiles(l))), built_bare(l)) :
    {G.apart(_) == True{} : Bool}
  %apart_bare(survivors(tiles(l))) : {_ == True{} : Bool}
  survivors_separate(tiles(l))

def area_of(l: G.Layout) -> {area(l) == box_area(L.bounds(tiles(l))) : Nat}:
  match l:
    case G.Layout{w, h, ts}:
      {==}

def cost_of(l: G.Layout) -> {cost(l) == cost_sum(tiles(l)) : Nat}:
  match l:
    case G.Layout{w, h, ts}:
      {==}

# Its own box has no more area than the box of the file's tiles,
law built_area:
  for +l: G.Layout
  Yes(Nat.is_le(area(built(l)), area(l)))

def built_area(l):
  %Equal.sym(Nat, area(built(l)), box_area(L.bounds(tiles(built(l)))), area_of(built(l))) :
    {Nat.is_le(_, area(l)) == True{} : Bool}
  %Equal.sym(Nat, area(l), box_area(L.bounds(tiles(l))), area_of(l)) :
    {Nat.is_le(box_area(L.bounds(tiles(built(l)))), _) == True{} : Bool}
  drawn_area(tiles(l), tiles(built(l)), built_drawn(l))

# and it costs no more.
law built_cost:
  for +l: G.Layout
  Yes(Nat.is_le(cost(built(l)), cost(l)))

def built_cost(l):
  %Equal.sym(Nat, cost(built(l)), cost_sum(tiles(built(l))), cost_of(built(l))) :
    {Nat.is_le(_, cost(l)) == True{} : Bool}
  %Equal.sym(Nat, cost(l), cost_sum(tiles(l)), cost_of(l)) :
    {Nat.is_le(cost_sum(tiles(built(l))), _) == True{} : Bool}
  drawn_cost(tiles(l), tiles(built(l)), built_drawn(l))

# ---- A clean file is built as it is ----

def all_land(links: +List<Game.Link>, +ks: +List<G.Tile>) -> Bool:
  match links:
    case Nil{}:
      True{}
    case Con{k, r}:
      Bool.and(lands_on(ks, k), all_land(r, ks))

def to_lands(to: Maybe<&2, Game.Link>, +ks: +List<G.Tile>) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{k}:
      lands_on(ks, k)

# Every link of the tile leads to a building.
def linked(t: G.Tile, +ks: +List<G.Tile>) -> Bool:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      Bool.and(to_lands(to, ks), all_land(links, ks))

def all_linked(ts: +List<G.Tile>, +ks: +List<G.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(linked(t, ks), all_linked(r, ks))

# No bridge gets linked by the way it is built.
def stays_open(to: Maybe<&2, Game.Link>, b: G.Block, +x: Nat, +y: Nat, next: Maybe<&2, G.Tile>) -> Bool:
  match to:
    case Some{k}:
      True{}
    case None{}:
      match next:
        case None{}:
          True{}
        case Some{u}:
          Bool.not(hooks(b, x, y, u))

# It has the rotation it is built with, and doesn't get linked.
def steady(t: G.Tile, +r: +List<G.Tile>) -> Bool:
  match t:
    case G.Tile{+b, x, y, +rot, item, to, links}:
      Bool.and(Ports.same_rot(face(b, rot), rot), stays_open(to, b, x, y, next_span(b, r)))

def all_steady(ts: +List<G.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, +r}:
      Bool.and(steady(t, r), all_steady(r))

# No overlap, links that lead somewhere, rotations only where they mean
# something, and no bridge that waits for a link.
def clean(l: G.Layout) -> Bool:
  match l:
    case G.Layout{w, h, +ts}:
      Bool.and(G.apart(ts), Bool.and(all_linked(ts, ts), all_steady(ts)))

def rot_eq(a: Game.Rot, b: Game.Rot, e: Yes(Ports.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, A.false_true(e))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, A.false_true(e))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, A.false_true(e))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, A.false_true(e))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, A.false_true(e))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, A.false_true(e))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, A.false_true(e))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, A.false_true(e))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.South{}:
      {==}

def no_hook(yes: Bool, u: G.Tile, e: Yes(Bool.not(yes))) -> {hook(yes, u) == None{} : Maybe<&2, Game.Link>}:
  match yes:
    case True{}:
      Empty.absurd({hook(True{}, u) == None{} : Maybe<&2, Game.Link>}, A.false_true(e))
    case False{}:
      {==}

def aim_same(to: Maybe<&2, Game.Link>, b: G.Block, +x: Nat, +y: Nat, next: Maybe<&2, G.Tile>,
  e: Yes(stays_open(to, b, x, y, next))) -> {aim(to, b, x, y, next) == to : Maybe<&2, Game.Link>}:
  match to:
    case Some{k}:
      {==}
    case None{}:
      match next:
        case None{}:
          {==}
        case Some{+u}:
          no_hook(hooks(b, x, y, u), u, e)

def keep_to_same(yes: Bool, k: Game.Link, e: Yes(yes)) -> {keep_to(yes, k) == Some{k} : Maybe<&2, Game.Link>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({keep_to(False{}, k) == Some{k} : Maybe<&2, Game.Link>}, A.false_true(e))

def keep_link_same(yes: Bool, k: Game.Link, r: +List<Game.Link>, e: Yes(yes)) ->
    {keep_link(yes, k, r) == k <> r : +List<Game.Link>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({keep_link(False{}, k, r) == k <> r : +List<Game.Link>}, A.false_true(e))

def cut_to_same(to: Maybe<&2, Game.Link>, +ks: +List<G.Tile>, e: Yes(to_lands(to, ks))) ->
    {cut_to(to, ks) == to : Maybe<&2, Game.Link>}:
  match to:
    case None{}:
      {==}
    case Some{+k}:
      keep_to_same(lands_on(ks, k), k, e)

def cut_links_same(links: +List<Game.Link>, +ks: +List<G.Tile>, +e: Yes(all_land(links, ks))) ->
    {cut_links(links, ks) == links : +List<Game.Link>}:
  match links:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      %Equal.sym(+List<Game.Link>, cut_links(r, ks), r, cut_links_same(r, ks, P.and_r(lands_on(ks, k), all_land(r, ks),
        e))) : {keep_link(lands_on(ks, k), k, _) == k <> r : +List<Game.Link>}
      keep_link_same(lands_on(ks, k), k, r, P.and_l(lands_on(ks, k), all_land(r, ks), e))

def finish_same(t: G.Tile, +r: +List<G.Tile>, +ks: +List<G.Tile>, +x: Yes(linked(t, ks)), +y: Yes(steady(t, r))) ->
    {finish(t, r, ks) == t : G.Tile}:
  match t:
    case G.Tile{+b, +px, +py, +rot, +item, +to, +links}:
      +t = {G.Tile{b, px, py, rot, item, to, links} : G.Tile}
      +open = stays_open(to, b, px, py, next_span(b, r))
      %Equal.sym(Maybe<&2, Game.Link>, aim(to, b, px, py, next_span(b, r)), to,
        aim_same(to, b, px, py, next_span(b, r), P.and_r(Ports.same_rot(face(b, rot), rot), open, y))) :
        {G.Tile{b, px, py, face(b, rot), item, cut_to(_, ks), cut_links(links, ks)} == t : G.Tile}
      %Equal.sym(Maybe<&2, Game.Link>, cut_to(to, ks), to, cut_to_same(to, ks,
        P.and_l(to_lands(to, ks), all_land(links, ks), x))) :
        {G.Tile{b, px, py, face(b, rot), item, _, cut_links(links, ks)} == t : G.Tile}
      %Equal.sym(+List<Game.Link>, cut_links(links, ks), links, cut_links_same(links, ks,
        P.and_r(to_lands(to, ks), all_land(links, ks), x))) :
        {G.Tile{b, px, py, face(b, rot), item, to, _} == t : G.Tile}
      %Equal.sym(Game.Rot, face(b, rot), rot, rot_eq(face(b, rot), rot, P.and_l(Ports.same_rot(face(b, rot), rot), open,
        y))) : {G.Tile{b, px, py, _, item, to, links} == t : G.Tile}
      {==}

def settle_same(ts: +List<G.Tile>, +ks: +List<G.Tile>, +x: Yes(all_linked(ts, ks)), +y: Yes(all_steady(ts))) ->
    {settle(ts, ks) == ts : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(G.Tile, finish(t, r, ks), t, finish_same(t, r, ks, P.and_l(linked(t, ks), all_linked(r, ks), x),
        P.and_l(steady(t, r), all_steady(r), y))) : {_ <> settle(r, ks) == t <> r : +List<G.Tile>}
      %Equal.sym(+List<G.Tile>, settle(r, ks), r, settle_same(r, ks, P.and_r(linked(t, ks), all_linked(r, ks), x),
        P.and_r(steady(t, r), all_steady(r), y))) : {t <> _ == t <> r : +List<G.Tile>}
      {==}

law built_same:
  for l: G.Layout
  for +c: Yes(clean(l))
  {built(l) == l : G.Layout}

def built_same(l, c):
  match l:
    case G.Layout{w, h, +ts}:
      +ap = G.apart(ts)
      +li = all_linked(ts, ts)
      %Equal.sym(+List<G.Tile>, survivors(ts), ts, survivors_same(ts, P.and_l(ap, Bool.and(li, all_steady(ts)), c))) :
        {G.Layout{w, h, settled(_)} == G.Layout{w, h, ts} : G.Layout}
      %Equal.sym(+List<G.Tile>, settled(ts), ts, settle_same(ts, ts,
        P.and_l(li, all_steady(ts), P.and_r(ap, Bool.and(li, all_steady(ts)), c)),
        P.and_r(li, all_steady(ts), P.and_r(ap, Bool.and(li, all_steady(ts)), c)))) :
        {G.Layout{w, h, _} == G.Layout{w, h, ts} : G.Layout}
      {==}

# ---- Every link in what gets built leads to a building ----

def covers_bare(t: G.Tile, +x: Nat, +y: Nat) -> {G.covers(t, x, y) == G.covers(bare(t), x, y) : Bool}:
  match t:
    case G.Tile{b, tx, ty, rot, item, to, links}:
      {==}

def covered_bare(ts: +List<G.Tile>, +x: Nat, +y: Nat) -> {covered(ts, x, y) == covered(bares(ts), x, y) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %covers_bare(t, x, y) : {covered(t <> r, x, y) == Bool.or(_, covered(bares(r), x, y)) : Bool}
      %covered_bare(r, x, y) : {covered(t <> r, x, y) == Bool.or(G.covers(t, x, y), _) : Bool}
      {==}

def lands_same(k: Game.Link, +ks: +List<G.Tile>, +us: +List<G.Tile>, e: {bares(us) == bares(ks) : +List<G.Tile>}) ->
    {lands_on(us, k) == lands_on(ks, k) : Bool}:
  match k:
    case Game.Link{+x, +y}:
      %Equal.sym(Bool, covered(us, x, y), covered(bares(us), x, y), covered_bare(us, x, y)) :
        {_ == covered(ks, x, y) : Bool}
      %Equal.sym(Bool, covered(ks, x, y), covered(bares(ks), x, y), covered_bare(ks, x, y)) :
        {covered(bares(us), x, y) == _ : Bool}
      %Equal.sym(+List<G.Tile>, bares(us), bares(ks), e) : {covered(_, x, y) == covered(bares(ks), x, y) : Bool}
      {==}

def keep_to_lands(+yes: Bool, +k: Game.Link, +us: +List<G.Tile>, e: {lands_on(us, k) == yes : Bool}) ->
    Yes(to_lands(keep_to(yes, k), us)):
  match yes:
    case True{}:
      e
    case False{}:
      {==}

def cut_to_lands(to: Maybe<&2, Game.Link>, +ks: +List<G.Tile>, +us: +List<G.Tile>,
  +e: {bares(us) == bares(ks) : +List<G.Tile>}) -> Yes(to_lands(cut_to(to, ks), us)):
  match to:
    case None{}:
      {==}
    case Some{+k}:
      keep_to_lands(lands_on(ks, k), k, us, lands_same(k, ks, us, e))

def keep_link_lands(yes: Bool, +k: Game.Link, +r: +List<Game.Link>, +us: +List<G.Tile>,
  e: {lands_on(us, k) == yes : Bool}, x: Yes(all_land(r, us))) -> Yes(all_land(keep_link(yes, k, r), us)):
  match yes:
    case True{}:
      P.and_i(lands_on(us, k), all_land(r, us), e, x)
    case False{}:
      x

def cut_links_land(links: +List<Game.Link>, +ks: +List<G.Tile>, +us: +List<G.Tile>,
  +e: {bares(us) == bares(ks) : +List<G.Tile>}) -> Yes(all_land(cut_links(links, ks), us)):
  match links:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      keep_link_lands(lands_on(ks, k), k, cut_links(r, ks), us, lands_same(k, ks, us, e), cut_links_land(r, ks, us, e))

def finish_linked(t: G.Tile, +r: +List<G.Tile>, +ks: +List<G.Tile>, +us: +List<G.Tile>,
  +e: {bares(us) == bares(ks) : +List<G.Tile>}) -> Yes(linked(finish(t, r, ks), us)):
  match t:
    case G.Tile{+b, +x, +y, rot, item, +to, +links}:
      P.and_i(to_lands(cut_to(aim(to, b, x, y, next_span(b, r)), ks), us), all_land(cut_links(links, ks), us),
        cut_to_lands(aim(to, b, x, y, next_span(b, r)), ks, us, e), cut_links_land(links, ks, us, e))

def settle_linked(ts: +List<G.Tile>, +ks: +List<G.Tile>, +us: +List<G.Tile>,
  +e: {bares(us) == bares(ks) : +List<G.Tile>}) -> Yes(all_linked(settle(ts, ks), us)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      P.and_i(linked(finish(t, r, ks), us), all_linked(settle(r, ks), us), finish_linked(t, r, ks, us, e),
        settle_linked(r, ks, us, e))

law built_linked:
  for +l: G.Layout
  Yes(all_linked(tiles(built(l)), tiles(built(l))))

def built_linked(l):
  +ks = survivors(tiles(l))
  %Equal.sym(+List<G.Tile>, tiles(built(l)), settled(ks), tiles_built(l)) : {all_linked(_, _) == True{} : Bool}
  settle_linked(ks, ks, settled(ks), settle_bare(ks, ks))

# ---- A file with ports ----

# What the player builds from file l, with ports and grid chosen for it.
def pasted(l: G.Layout, ins: +List<G.Inlet>, os: +List<Ports.Outlet>, gs: +List<Game.Link>) -> G.Design:
  G.Design{built(l), ins, os, gs}
