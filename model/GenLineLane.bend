import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenMoves.bend as Mo
import ./Machine.bend as M

# What a lane of a junction does in a tick, and the link of a bridge on its beat, for every print: GenBlocks.lane over GenMoves.
# wait: 26 ticks for a junction, 74 for a link.

def doors(+parts: +List<G.Part>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat) -> +List<Mo.Door>:
  Mo.outs(3n, parts, to, G.part_at(parts, to), dir, f, item)

# The first item is too young; or no block beyond takes it; or it lands there and the others move up.
def Passes(+parts: +List<G.Part>, +t: B.Tick, +wait: Nat, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work, +r: G.Passed) -> Type:
  ({r == G.Passed{G.Parcel{item, age} <> rest, w} : G.Passed} & {Nat.is_le(wait, age) == False{} : Bool}) |
    (({r == G.Passed{G.Parcel{item, age} <> rest, w} : G.Passed} & {Mo.any(doors(parts, to, dir, f, item), G.cells_of(w), item) == False{} : Bool}) |
      (&v:G.Work -> ({r == G.Passed{rest, v} : G.Passed} & Mo.Landing(parts, t, item, doors(parts, to, dir, f, item), w, v))))

def given_is(+got: Maybe<&2, G.Work>, +parts: +List<G.Part>, +t: B.Tick, +wait: Nat, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work,
  g: Mo.Given(parts, t, item, doors(parts, to, dir, f, item), w, got)) -> Passes(parts, t, wait, to, dir, f, item, age, rest, w, G.lane_go(got, item, age, rest, w)):
  match g:
    case Inl{n}:
      (q, no) = n
      %Equal.sym(Maybe<&2, G.Work>, got, None{}, q) : Passes(parts, t, wait, to, dir, f, item, age, rest, w, G.lane_go(_, item, age, rest, w))
      Inr{Inl{({==}, no)}}
    case Inr{y}:
      (v, l) = y
      (q, land) = l
      %Equal.sym(Maybe<&2, G.Work>, got, Some{v}, q) : Passes(parts, t, wait, to, dir, f, item, age, rest, w, G.lane_go(_, item, age, rest, w))
      Inr{Inr{(v, ({==}, land))}}

def ripe_is(ripe: Bool, +parts: +List<G.Part>, +t: B.Tick, +wait: Nat, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work,
  +ok: Mo.Valves(parts, G.cells_of(w)), +is0: {Nat.is_le(wait, age) == ripe : Bool}) ->
    Passes(parts, t, wait, to, dir, f, item, age, rest, w, G.lane_go(G.ripe_give(ripe, parts, t, to, dir, f, item, w), item, age, rest, w)):
  match ripe:
    case True{}:
      given_is(G.give(parts, t, to, dir, f, item, w), parts, t, wait, to, dir, f, item, age, rest, w, Mo.give_is(parts, t, to, dir, f, item, w, ok))
    case False{}:
      Inl{({==}, is0)}

law lane_is:
  for +parts: +List<G.Part>
  for +t: B.Tick
  for +wait: Nat
  for +to: Maybe<&2, Nat>
  for +dir: Game.Rot
  for +f: B.From
  for +item: Nat
  for +age: Nat
  for +rest: +List<G.Parcel>
  for +w: G.Work
  for +ok: Mo.Valves(parts, G.cells_of(w))
  Passes(parts, t, wait, to, dir, f, item, age, rest, w, G.lane(G.Parcel{item, age} <> rest, wait, parts, t, to, dir, f, w))

def lane_is(parts, t, wait, to, dir, f, item, age, rest, w, ok):
  ripe_is(Nat.is_le(wait, age), parts, t, wait, to, dir, f, item, age, rest, w, ok, {==})

# ---- How the items ripen ----

# After n ticks an item that waits is n older, but not over cap.
def aged(n: Nat, +cap: Nat, +a: Nat) -> Nat:
  match n:
    case 0n:
      a
    case 1n+p:
      aged(p, cap, Nat.min(cap, 1n+a))

def min_up(wait: Nat, cap: Nat, x: Nat, +a: {Nat.is_le(wait, cap) == True{} : Bool}, +b: {Nat.is_le(wait, x) == True{} : Bool}) -> {Nat.is_le(wait, Nat.min(cap, x)) == True{} : Bool}:
  match wait cap x:
    case 0n +cap +x:
      A.zero_le(Nat.min(cap, x))
    case 1n+n 0n x:
      Empty.absurd({Nat.is_le(1n+n, Nat.min(0n, x)) == True{} : Bool}, A.false_true(a))
    case 1n+n 1n+c 0n:
      Empty.absurd({Nat.is_le(1n+n, Nat.min(1n+c, 0n)) == True{} : Bool}, A.false_true(b))
    case 1n+n 1n+c 1n+y:
      min_up(n, c, y, a, b)

law ripens:
  for n: Nat
  for +cap: Nat
  for +a: Nat
  for +h: {Nat.is_le(cap, Nat.add(n, a)) == True{} : Bool}
  {Nat.is_le(cap, aged(n, cap, a)) == True{} : Bool}

def slide(p: Nat, +a: Nat) -> {Nat.add(p, 1n+a) == 1n+Nat.add(p, a) : Nat}:
  match p:
    case 0n:
      {==}
    case 1n+q:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(q, 1n+a), 1n+Nat.add(q, a), slide(q, a))

def min_is(a: Nat, b: Nat, +h: {Nat.is_le(b, a) == True{} : Bool}) -> {Nat.min(a, b) == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      Empty.absurd({Nat.min(0n, 1n+y) == 1n+y : Nat}, A.false_true(h))
    case 1n+x 0n:
      {==}
    case 1n+x 1n+y:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.min(x, y), y, min_is(x, y, h))

def below(cap: Nat, x: Nat, +h: {Nat.is_le(cap, x) == False{} : Bool}) -> {Nat.is_le(x, cap) == True{} : Bool}:
  match cap x:
    case 0n +x:
      Empty.absurd({Nat.is_le(x, 0n) == True{} : Bool}, A.true_false(Equal.trans(Bool, True{}, Nat.is_le(0n, x), False{}, Equal.sym(Bool, Nat.is_le(0n, x), True{}, A.zero_le(x)), h)))
    case 1n+c 0n:
      {==}
    case 1n+c 1n+y:
      below(c, y, h)

def capped_go(c: Bool, +p: Nat, +cap: Nat, +x: Nat, +h: {Nat.is_le(cap, Nat.add(p, x)) == True{} : Bool}, +is0: {Nat.is_le(cap, x) == c : Bool}) ->
    {Nat.is_le(cap, Nat.add(p, Nat.min(cap, x))) == True{} : Bool}:
  match c:
    case True{}:
      A.le_trans(cap, Nat.min(cap, x), Nat.add(p, Nat.min(cap, x)), min_up(cap, cap, x, A.le_refl(cap), is0), A.le_add_l(p, Nat.min(cap, x)))
    case False{}:
      %Equal.sym(Nat, Nat.min(cap, x), x, min_is(cap, x, below(cap, x, is0))) : {Nat.is_le(cap, Nat.add(p, _)) == True{} : Bool}
      h

# The cap doesn't hold an item back: with p ticks to go it still gets there.
def capped(p: Nat, +cap: Nat, +x: Nat, +h: {Nat.is_le(cap, Nat.add(p, x)) == True{} : Bool}) -> {Nat.is_le(cap, Nat.add(p, Nat.min(cap, x))) == True{} : Bool}:
  match p:
    case 0n:
      min_up(cap, cap, x, A.le_refl(cap), h)
    case 1n+ +q:
      capped_go(Nat.is_le(cap, x), 1n+q, cap, x, h, {==})

def ripens(n, cap, a, h):
  match n:
    case 0n:
      h
    case 1n+ +p:
      ripens(p, cap, Nat.min(cap, 1n+a), capped(p, cap, 1n+a, (%Equal.sym(Nat, Nat.add(p, 1n+a), 1n+Nat.add(p, a), slide(p, a)) : {Nat.is_le(cap, _) == True{} : Bool}
        h)))

# Every item of a lane ages alike, so their order stays.
law older_len:
  for q: +List<G.Parcel>
  for +cap: Nat
  {G.qlen(G.older(q, cap)) == G.qlen(q) : Nat}

def older_len(q, cap):
  match q:
    case Nil{}:
      {==}
    case Con{G.Parcel{+i, +a}, +r}:
      Equal.cong(Nat, Nat, x => 1n+x, G.qlen(G.older(r, cap)), G.qlen(r), older_len(r, cap))
