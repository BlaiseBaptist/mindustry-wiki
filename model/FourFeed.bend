import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./FourBoard.bend as F
import ./FourMoves.bend as Fm
import ./Game.bend as Game
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Timing.bend as T

# The feeds of the 24-tile print: the items that wait at an inlet go into the
# phase conveyor outside, one by one, until it holds ten or none waits.

def fat(+k: Nat, +s: F.Tank) -> F.Tank:
  F.Tank{Nat.add(k, F.k_n(s)), F.k_take(s), F.k_turn(s), F.k_seen(s)}

# The print after k items of ore o came in.
def grow(+o: En.Ore, +k: Nat, +g1: B.Sides, +g2: B.Sides, +z: F.Z) -> F.Z:
  F.set_head(o, fat(k, F.head(o, z)), F.with_flips(g1, g2, z))

def grow_more(o: En.Ore, +b: F.Beat, +todo: +List<Nat>, +k: Nat, +g1: B.Sides, +g2: B.Sides, +h1: B.Sides, +h2: B.Sides, +z: F.Z) ->
    {F.work_at(b, F.set_head(o, Fm.up(F.head(o, grow(o, k, g1, g2, z))), F.with_flips(h1, h2, grow(o, k, g1, g2, z))), todo) == F.work_at(b, grow(o, 1n+k, h1, h2, z), todo) : B.Work}:
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

def grow_n(o: En.Ore, +k: Nat, +g1: B.Sides, +g2: B.Sides, +z: F.Z) -> {F.k_n(F.head(o, grow(o, k, g1, g2, z))) == Nat.add(k, F.k_n(F.head(o, z))) : Nat}:
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

# What a feed leaves: r items wait, k went in.
def Grown(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +tot: Nat, +f: B.Fill) -> Type:
  &r:Nat -> &k:Nat -> &g1:B.Sides -> &g2:B.Sides -> ({f == B.Fill{r, k, F.work_at(b, grow(o, k, g1, g2, z), todo)} : B.Fill} &
    ({Nat.add(r, k) == tot : Nat} & (T.Le(Nat.add(k, F.k_n(F.head(o, z))), 10n) & (T.Le(1n+r, 1n) | T.Le(10n, Nat.add(k, F.k_n(F.head(o, z))))))))

def go(+n: Nat, +o: En.Ore, +t: M.Timing, +l: B.Luck, +k: B.Tick, +f: B.Fill) -> B.Fill:
  B.fill.go(n, F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, Fm.back_of(o), 1n, En.item(o), f)

def offer(+o: En.Ore, +t: M.Timing, +l: B.Luck, +k: B.Tick, +w: B.Work) -> Maybe<&2, B.Work>:
  B.give(F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, B.supply(Fm.back_of(o)), En.item(o), w)

# One round with nothing left.
def go_none(+n: Nat, +o: En.Ore, +t: M.Timing, +l: B.Luck, +k: B.Tick, +j: Nat, +w: B.Work) -> {go(n, o, t, l, k, B.Fill{0n, j, w}) == B.Fill{0n, j, w} : B.Fill}:
  Arr.fill_same(n, F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, Fm.back_of(o), 1n, En.item(o), 0n, j, w, {==})

def go_full(+n: Nat, +o: En.Ore, +t: M.Timing, +l: B.Luck, +k: B.Tick, +q: Nat, +j: Nat, +w: B.Work, +e: {offer(o, t, l, k, w) == None{} : Maybe<&2, B.Work>}) -> {go(n, o, t, l, k, B.Fill{1n+q, j, w}) == B.Fill{1n+q, j, w} : B.Fill}:
  Arr.fill_same(n, F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, Fm.back_of(o), 1n, En.item(o), 1n+q, j, w,
    (%Equal.sym(Bool, Nat.is_le(1n, 1n+q), True{}, A.zero_le(q)) : {B.ripe_give(_, F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, B.supply(Fm.back_of(o)), En.item(o), w) == None{} : Maybe<&2, B.Work>}
      e))

def less_zero(q: Nat) -> {Nat.sub(q, 0n) == q : Nat}:
  match q:
    case 0n:
      {==}
    case 1n++x:
      {==}

def go_in(+m: Nat, +o: En.Ore, +t: M.Timing, +l: B.Luck, +k: B.Tick, +q: Nat, +j: Nat, +w: B.Work, +v: B.Work, +e: {offer(o, t, l, k, w) == Some{v} : Maybe<&2, B.Work>}) -> {go(1n+m, o, t, l, k, B.Fill{1n+q, j, w}) == go(m, o, t, l, k, B.Fill{q, 1n+j, v}) : B.Fill}:
  %Equal.sym(Bool, Nat.is_le(1n, 1n+q), True{}, A.zero_le(q)) : {go(m, o, t, l, k, B.fed(B.ripe_give(_, F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, B.supply(Fm.back_of(o)), En.item(o), w), 1n+q, 1n, j, w)) == go(m, o, t, l, k, B.Fill{q, 1n+j, v}) : B.Fill}
  %Equal.sym(Maybe<&2, B.Work>, offer(o, t, l, k, w), Some{v}, e) : {go(m, o, t, l, k, B.fed(_, 1n+q, 1n, j, w)) == go(m, o, t, l, k, B.Fill{q, 1n+j, v}) : B.Fill}
  %Equal.sym(Nat, Nat.sub(q, 0n), q, less_zero(q)) : {go(m, o, t, l, k, B.Fill{_, 1n+j, v}) == go(m, o, t, l, k, B.Fill{q, 1n+j, v}) : B.Fill}
  {==}

# The grown print after one more item.
def in_next(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +j: Nat, +g1: B.Sides, +g2: B.Sides, +v: B.Work, h: Fm.HeadIn(o, b, grow(o, j, g1, g2, z), todo, v)) ->
    &h1:B.Sides -> &h2:B.Sides -> ({v == F.work_at(b, grow(o, 1n+j, h1, h2, z), todo) : B.Work} & T.Le(1n+Nat.add(j, F.k_n(F.head(o, z))), 10n)):
  (+h1, a) = h
  (+h2, c) = a
  (+le, +e) = c
  (h1, (h2, (Equal.trans(B.Work, v, F.work_at(b, F.set_head(o, Fm.up(F.head(o, grow(o, j, g1, g2, z))), F.with_flips(h1, h2, grow(o, j, g1, g2, z))), todo), F.work_at(b, grow(o, 1n+j, h1, h2, z), todo), e, grow_more(o, b, todo, j, g1, g2, h1, h2, z)),
    (%grow_n(o, j, g1, g2, z) : T.Le(1n+_, 10n)
      le))))

def grown_as(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +tot: Nat, +tot2: Nat, +f: B.Fill, +f2: B.Fill, +e: {f2 == f : B.Fill}, +s: {tot == tot2 : Nat}, h: Grown(o, b, z, todo, tot, f)) -> Grown(o, b, z, todo, tot2, f2):
  %Equal.sym(B.Fill, f2, f, e) : Grown(o, b, z, todo, tot2, _)
  %s : Grown(o, b, z, todo, _, f)
  h

def full_now(+o: En.Ore, +j: Nat, +g1: B.Sides, +g2: B.Sides, +z: F.Z, +h: T.Le(10n, F.k_n(F.head(o, grow(o, j, g1, g2, z))))) -> T.Le(10n, Nat.add(j, F.k_n(F.head(o, z)))):
  %grow_n(o, j, g1, g2, z) : T.Le(10n, _)
  h

def round_in(+m: Nat, +o: En.Ore, +t: M.Timing, +l: B.Luck, +k: B.Tick, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +q: Nat, +j: Nat, +g1: B.Sides, +g2: B.Sides, +w: B.Work, +ew: {w == F.work_at(b, grow(o, j, g1, g2, z), todo) : B.Work}, +cap: T.Le(Nat.add(j, F.k_n(F.head(o, z))), 10n),
  +v: B.Work, +e: {offer(o, t, l, k, w) == Some{v} : Maybe<&2, B.Work>},
  i: &h1:B.Sides -> &h2:B.Sides -> ({v == F.work_at(b, grow(o, 1n+j, h1, h2, z), todo) : B.Work} & T.Le(1n+Nat.add(j, F.k_n(F.head(o, z))), 10n)),
  then: @+h1:B.Sides -> @+h2:B.Sides -> @+c1:T.Le(Nat.add(1n+j, F.k_n(F.head(o, z))), 10n) -> Grown(o, b, z, todo, Nat.add(q, 1n+j), go(m, o, t, l, k, B.Fill{q, 1n+j, F.work_at(b, grow(o, 1n+j, h1, h2, z), todo)}))) ->
    Grown(o, b, z, todo, Nat.add(1n+q, j), go(1n+m, o, t, l, k, B.Fill{1n+q, j, w})):
  (+h1, i1) = i
  (+h2, i2) = i1
  (+ev, +c1) = i2
  grown_as(o, b, z, todo, Nat.add(q, 1n+j), Nat.add(1n+q, j), go(m, o, t, l, k, B.Fill{q, 1n+j, F.work_at(b, grow(o, 1n+j, h1, h2, z), todo)}), go(1n+m, o, t, l, k, B.Fill{1n+q, j, w}),
    Equal.trans(B.Fill, go(1n+m, o, t, l, k, B.Fill{1n+q, j, w}), go(m, o, t, l, k, B.Fill{q, 1n+j, v}), go(m, o, t, l, k, B.Fill{q, 1n+j, F.work_at(b, grow(o, 1n+j, h1, h2, z), todo)}), go_in(m, o, t, l, k, q, j, w, v, e),
      Equal.cong(B.Work, B.Fill, y2 => go(m, o, t, l, k, B.Fill{q, 1n+j, y2}), v, F.work_at(b, grow(o, 1n+j, h1, h2, z), todo), ev)),
    A.add_succ(q, j), then(h1, h2, c1))

# One round, from what the conveyor answers.
def round(+m: Nat, +o: En.Ore, +t: M.Timing, +l: B.Luck, +k: B.Tick, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +q: Nat, +j: Nat, +g1: B.Sides, +g2: B.Sides, +w: B.Work, +ew: {w == F.work_at(b, grow(o, j, g1, g2, z), todo) : B.Work}, +cap: T.Le(Nat.add(j, F.k_n(F.head(o, z))), 10n),
  ans: Fm.Offered(o, b, grow(o, j, g1, g2, z), todo, offer(o, t, l, k, w)),
  then: @+h1:B.Sides -> @+h2:B.Sides -> @+c1:T.Le(Nat.add(1n+j, F.k_n(F.head(o, z))), 10n) -> Grown(o, b, z, todo, Nat.add(q, 1n+j), go(m, o, t, l, k, B.Fill{q, 1n+j, F.work_at(b, grow(o, 1n+j, h1, h2, z), todo)}))) ->
    Grown(o, b, z, todo, Nat.add(1n+q, j), go(1n+m, o, t, l, k, B.Fill{1n+q, j, w})):
  match ans:
    case Inl{x}:
      (+e, f) = x
      (1n+q, (j, (g1, (g2, (Equal.trans(B.Fill, go(1n+m, o, t, l, k, B.Fill{1n+q, j, w}), B.Fill{1n+q, j, w}, B.Fill{1n+q, j, F.work_at(b, grow(o, j, g1, g2, z), todo)}, go_full(1n+m, o, t, l, k, q, j, w, e), Equal.cong(B.Work, B.Fill, y => B.Fill{1n+q, j, y}, w, F.work_at(b, grow(o, j, g1, g2, z), todo), ew)),
        ({==}, (cap, Inr{full_now(o, j, g1, g2, z, f)})))))))
    case Inr{x}:
      (+v, y) = x
      (+e, i) = y
      round_in(m, o, t, l, k, b, z, todo, q, j, g1, g2, w, ew, cap, v, e, in_next(o, b, z, todo, j, g1, g2, v, i), then)

# q items wait, j went in already; n rounds are enough.
law grown:
  for n: Nat
  for +o: En.Ore
  for +t: M.Timing
  for +l: B.Luck
  for +k: B.Tick
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for q: Nat
  for +j: Nat
  for +g1: B.Sides
  for +g2: B.Sides
  for +le: T.Le(q, n)
  for +cap: T.Le(Nat.add(j, F.k_n(F.head(o, z))), 10n)
  Grown(o, b, z, todo, Nat.add(q, j), go(n, o, t, l, k, B.Fill{q, j, F.work_at(b, grow(o, j, g1, g2, z), todo)}))

def grown(n, o, t, l, k, b, z, todo, q, j, g1, g2, le, cap):
  match n q:
    case n 0n:
      (0n, (j, (g1, (g2, (go_none(n, o, t, l, k, j, F.work_at(b, grow(o, j, g1, g2, z), todo)), ({==}, (cap, Inl{{==}})))))))
    case 0n 1n+q:
      Empty.absurd(Grown(o, b, z, todo, Nat.add(1n+q, j), go(0n, o, t, l, k, B.Fill{1n+q, j, F.work_at(b, grow(o, j, g1, g2, z), todo)})), A.false_true(le))
    case 1n++m 1n++q:
      round(m, o, t, l, k, b, z, todo, q, j, g1, g2, F.work_at(b, grow(o, j, g1, g2, z), todo), {==}, cap, Fm.offered_is(o, t, l, b, grow(o, j, g1, g2, z), todo, k),
        +h1 => +h2 => +c1 => grown(m, o, t, l, k, b, z, todo, q, 1n+j, h1, h2, le, c1))
