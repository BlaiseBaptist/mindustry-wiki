import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenMoves.bend as Mo
import ./GenPhaseEnd.bend as En
import ./GenPhaseLink.bend as Ln
import ./Machine.bend as M

# An item comes into a phase conveyor or its end, and what the update of either is, for any recipe and
# every plant. The laws of AutoPhase, AutoHop and AutoExit that need no spots, written by explore/genphase/door.py.

def span_of(+to: Maybe<&2, B.Way>, +pw: Bool, +open: B.Sides, +near: +List<B.Way>) -> G.Part:
  G.Span{True{}, pw, to, open, near}

# ---- An empty one ----

def zeros_row(i: Nat, +more: Nat) -> {En.row(i, 0n, more) == G.zeros0(Nat.add(i, 1n+more)) : +List<Nat>}:
  match i:
    case 0n:
      {==}
    case 1n+j:
      Equal.cong(+List<Nat>, +List<Nat>, x => Con{0n, x}, En.row(j, 0n, more), G.zeros0(Nat.add(j, 1n+more)), zeros_row(j, more))

# As it is built.
def empty_is(o: En.Ore) -> {En.held(o, 0n) == G.zeros0(En.kinds(o)) : +List<Nat>}:
  match o:
    case En.Ore{at, +more}:
      zeros_row(at, more)

# It never sleeps.
def stock_wakes(+o: En.Ore, +n: Nat, +tk: Nat, +tu: Nat, +count: Nat, +had: Bool) -> {G.cell_asleep(En.stock(o, n, tk, tu, count, had)) == False{} : Bool}:
  {==}

def stock_naps(+o: En.Ore, +n: Nat, +tk: Nat, +tu: Nat, +count: Nat, +had: Bool) -> {G.asleep(Some{En.stock(o, n, tk, tu, count, had)}) == False{} : Bool}:
  {==}

# ---- One more item ----

def takes_one(+o: En.Ore, +to: Maybe<&2, B.Way>, +pw: Bool, +open: B.Sides, +near: +List<B.Way>, +n: Nat, +tk: Nat, +tu: Nat, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From, +tock: Bool) ->
    {G.take(Some{span_of(to, pw, open, near)}, Some{En.stock(o, n, tk, tu, count, had)}, dir, f, En.item(o), tock) == G.guard(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), En.stock(o, 1n+n, tk, tu, count, had)) : Maybe<&2, G.Cell>}:
  %Equal.sym(Nat, G.sum(En.held(o, n)), n, En.held_sum(o, n)) :
    {G.guard(Nat.is_lt(_, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), G.Stock{G.more_at(En.held(o, n), En.item(o)), tk, tu, Nil{}, count, had}) == G.guard(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), En.stock(o, 1n+n, tk, tu, count, had)) : Maybe<&2, G.Cell>}
  %Equal.sym(+List<Nat>, G.more_at(En.held(o, n), En.item(o)), En.held(o, 1n+n), En.held_more(o, n)) :
    {G.guard(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), G.Stock{_, tk, tu, Nil{}, count, had}) == G.guard(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), En.stock(o, 1n+n, tk, tu, count, had)) : Maybe<&2, G.Cell>}
  {==}

def guard_taken(b: Bool, +c: G.Cell) -> {G.taken(G.guard(b, c)) == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# Whether its door takes the item: with fewer than 10, over a link or from a side it doesn't point at.
law door_asks:
  for +o: En.Ore
  for +to: Maybe<&2, B.Way>
  for +pw: Bool
  for +open: B.Sides
  for +near: +List<B.Way>
  for +n: Nat
  for +tk: Nat
  for +tu: Nat
  for +count: Nat
  for +had: Bool
  for +dir: Game.Rot
  for +f: B.From
  {Mo.taker(Some{span_of(to, pw, open, near)}, Some{En.stock(o, n, tk, tu, count, had)}, dir, f, En.item(o)) == (Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir))) : Bool}

def door_asks(o, to, pw, open, near, n, tk, tu, count, had, dir, f):
  +d = {En.stock(o, 1n+n, tk, tu, count, had) : G.Cell}
  +b = {Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)) : Bool}
  Equal.trans(Bool, G.taken(G.take(Some{span_of(to, pw, open, near)}, Some{En.stock(o, n, tk, tu, count, had)}, dir, f, En.item(o), False{})), G.taken(G.guard(b, d)), b,
    Equal.cong(Maybe<&2, G.Cell>, Bool, z => G.taken(z), G.take(Some{span_of(to, pw, open, near)}, Some{En.stock(o, n, tk, tu, count, had)}, dir, f, En.item(o), False{}), G.guard(b, d),
      takes_one(o, to, pw, open, near, n, tk, tu, count, had, dir, f, False{})), guard_taken(b, d))

def land_by(b: Bool, +got: Maybe<&2, G.Cell>, +j: Nat, +d: G.Cell, +w: G.Work, +eg: {got == G.guard(b, d) : Maybe<&2, G.Cell>}, +y: M.Yes(b)) ->
    {G.stored(got, False{}, Some{j}, w) == G.put(j, d, False{}, w) : G.Work}:
  %Equal.sym(Maybe<&2, G.Cell>, got, G.guard(b, d), eg) : {G.stored(_, False{}, Some{j}, w) == G.put(j, d, False{}, w) : G.Work}
  %Equal.sym(Bool, b, True{}, y) : {G.stored(G.guard(_, d), False{}, Some{j}, w) == G.put(j, d, False{}, w) : G.Work}
  {==}

# What a landing there leaves: the same block with one item more.
law span_lands:
  for +o: En.Ore
  for +to: Maybe<&2, B.Way>
  for +pw: Bool
  for +open: B.Sides
  for +near: +List<B.Way>
  for +n: Nat
  for +tk: Nat
  for +tu: Nat
  for +count: Nat
  for +had: Bool
  for +dir: Game.Rot
  for +f: B.From
  for +t: B.Tick
  for +w: G.Work
  for +j: Nat
  for +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{En.stock(o, n, tk, tu, count, had)} : Maybe<&2, G.Cell>}
  for +go: M.Yes(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)))
  {Mo.land(Mo.Door{Some{j}, dir, f, Some{span_of(to, pw, open, near)}}, En.item(o), t, w) == G.put(j, En.stock(o, 1n+n, tk, tu, count, had), False{}, w) : G.Work}

def span_lands(o, to, pw, open, near, n, tk, tu, count, had, dir, f, t, w, j, gc, go):
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells_of(w), j), Some{En.stock(o, n, tk, tu, count, had)}, gc) :
    {Mo.arrive(Some{span_of(to, pw, open, near)}, Some{j}, _, dir, f, En.item(o), t, w) == G.put(j, En.stock(o, 1n+n, tk, tu, count, had), False{}, w) : G.Work}
  land_by(Nat.is_lt(n, 10n) && (B.link_of(f) || B.not_ahead(to, dir)), G.take(Some{span_of(to, pw, open, near)}, Some{En.stock(o, n, tk, tu, count, had)}, dir, f, En.item(o), B.tock_of(t)), j, En.stock(o, 1n+n, tk, tu, count, had), w,
    takes_one(o, to, pw, open, near, n, tk, tu, count, had, dir, f, B.tock_of(t)), go)

# ---- The updates ----

# How much its count grows: by one if it had an update before, once the power is on.
def grows(had: Bool, +t: B.Tick) -> Nat:
  M.ones(B.warm_of(t) && (True{} && had))

def counts(had: Bool, warm: Bool, +h: M.Yes(Bool.not(had) || warm)) -> {M.ones(warm && (True{} && had)) == M.ones(had) : Nat}:
  match had warm:
    case True{} True{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({M.ones(False{} && (True{} && True{})) == M.ones(True{}) : Nat}, M.clash(h))

# The linked one: GenPhaseLink.sends_is says what links does.
law link_updates:
  for +o: En.Ore
  for +n: Nat
  for +tk: Nat
  for +tu: Nat
  for +count: Nat
  for +had: Bool
  for +open: B.Sides
  for +near: +List<B.Way>
  for +parts: +List<G.Part>
  for +t: B.Tick
  for +i: Nat
  for +far: Nat
  for +aim: Game.Rot
  for +w: G.Work
  {G.update(Some{span_of(Some{B.Way{far, aim}}, True{}, open, near)}, En.stock(o, n, tk, tu, count, had), parts, t, i, w) ==
    Ln.links(Nat.is_le(2n, Nat.add(count, grows(had, t))), o, n, tk, tu, Nat.add(count, grows(had, t)), parts, t, i, far, aim, w) : G.Moved}

def link_updates(o, n, tk, tu, count, had, open, near, parts, t, i, far, aim, w):
  {==}

# Its end, whose link comes in from the side q: GenPhaseEnd.hands_is says what hands does.
law end_updates:
  for +o: En.Ore
  for +n: Nat
  for +tk: Nat
  for +tu: Nat
  for +count: Nat
  for +had: Bool
  for +pw: Bool
  for +q: Game.Rot
  for +near: +List<B.Way>
  for +parts: +List<G.Part>
  for +t: B.Tick
  for +i: Nat
  for +w: G.Work
  {G.update(Some{span_of(None{}, pw, En.open_but(q), near)}, En.stock(o, n, tk, tu, count, had), parts, t, i, w) == En.hands(o, n, tk, tu, count, q, parts, t, i, near, w) : G.Moved}

def end_updates(o, n, tk, tu, count, had, pw, q, near, parts, t, i, w):
  {==}
