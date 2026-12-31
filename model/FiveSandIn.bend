import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The sand feed of the print with five smelters: the phase conveyor outside takes
# sand while it holds less than ten. The loop is that of model/FourFeed.bend of
# the four smelters.

def fat(+k: Nat, +s: F.Tank) -> F.Tank:
  F.Tank{Nat.add(k, F.k_n(s)), F.k_take(s), F.k_turn(s), F.k_seen(s)}

# The print after k sand came in.
def grow(+k: Nat, +z: F.Z) -> F.Z:
  F.set_link(fat(k, F.z_y(z)), z)

# Nothing went in, or it fits.
def Kept(+k: Nat, +n: Nat) -> Data:
  St.OneOf({k == 0n : Nat}, T.Le(Nat.add(k, n), 10n))

# What a feed leaves: r items wait, k went in.
def Grown(+b: F.Beat, +z: F.Z, +todo: +List<Nat>, +tot: Nat, +f: B.Fill) -> Type:
  &r:Nat -> &k:Nat -> ({f == B.Fill{r, k, F.work_at(b, grow(k, z), todo)} : B.Fill} &
    ({Nat.add(r, k) == tot : Nat} & (Kept(k, F.k_n(F.z_y(z))) & (T.Le(1n+r, 1n) | T.Le(10n, Nat.add(k, F.k_n(F.z_y(z))))))))

def go(+n: Nat, +t: M.Timing, +l: B.Luck, +k: B.Tick, +f: B.Fill) -> B.Fill:
  B.fill.go(n, P.parts(t, l), k, Some{14n}, Game.South{}, 18n, 1n, M.Sand{}, f)

def offer(+t: M.Timing, +l: B.Luck, +k: B.Tick, +w: B.Work) -> Maybe<&2, B.Work>:
  B.give(P.parts(t, l), k, Some{14n}, Game.South{}, B.supply(18n), M.Sand{}, w)

# One round with nothing left.
def go_none(+n: Nat, +t: M.Timing, +l: B.Luck, +k: B.Tick, +j: Nat, +w: B.Work) -> {go(n, t, l, k, B.Fill{0n, j, w}) == B.Fill{0n, j, w} : B.Fill}:
  Arr.fill_same(n, P.parts(t, l), k, Some{14n}, Game.South{}, 18n, 1n, M.Sand{}, 0n, j, w, {==})

def go_full(+n: Nat, +t: M.Timing, +l: B.Luck, +k: B.Tick, +q: Nat, +j: Nat, +w: B.Work, +e: {offer(t, l, k, w) == None{} : Maybe<&2, B.Work>}) -> {go(n, t, l, k, B.Fill{1n+q, j, w}) == B.Fill{1n+q, j, w} : B.Fill}:
  Arr.fill_same(n, P.parts(t, l), k, Some{14n}, Game.South{}, 18n, 1n, M.Sand{}, 1n+q, j, w,
    (%Equal.sym(Bool, Nat.is_le(1n, 1n+q), True{}, A.zero_le(q)) : {B.ripe_give(_, P.parts(t, l), k, Some{14n}, Game.South{}, B.supply(18n), M.Sand{}, w) == None{} : Maybe<&2, B.Work>}
      e))

def less_zero(q: Nat) -> {Nat.sub(q, 0n) == q : Nat}:
  match q:
    case 0n:
      {==}
    case 1n++x:
      {==}

def go_in(+m: Nat, +t: M.Timing, +l: B.Luck, +k: B.Tick, +q: Nat, +j: Nat, +w: B.Work, +v: B.Work, +e: {offer(t, l, k, w) == Some{v} : Maybe<&2, B.Work>}) -> {go(1n+m, t, l, k, B.Fill{1n+q, j, w}) == go(m, t, l, k, B.Fill{q, 1n+j, v}) : B.Fill}:
  %Equal.sym(Bool, Nat.is_le(1n, 1n+q), True{}, A.zero_le(q)) : {go(m, t, l, k, B.fed(B.ripe_give(_, P.parts(t, l), k, Some{14n}, Game.South{}, B.supply(18n), M.Sand{}, w), 1n+q, 1n, j, w)) == go(m, t, l, k, B.Fill{q, 1n+j, v}) : B.Fill}
  %Equal.sym(Maybe<&2, B.Work>, offer(t, l, k, w), Some{v}, e) : {go(m, t, l, k, B.fed(_, 1n+q, 1n, j, w)) == go(m, t, l, k, B.Fill{q, 1n+j, v}) : B.Fill}
  %Equal.sym(Nat, Nat.sub(q, 0n), q, less_zero(q)) : {go(m, t, l, k, B.Fill{_, 1n+j, v}) == go(m, t, l, k, B.Fill{q, 1n+j, v}) : B.Fill}
  {==}

def answer(ok: Bool, +b: F.Beat, +z: F.Z, +todo: +List<Nat>) -> Maybe<&2, B.Work>:
  match ok:
    case True{}:
      Some{F.work_at(b, grow(1n, z), todo)}
    case False{}:
      None{}

def ten(n: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +todo: +List<Nat>, +tk: M.Item, +tn: Nat, +sn: Bool, +a: F.Pot, +r: F.Pot, +h: F.Pot, +l1: F.Pot, +e: F.Pot, +p: F.Tank, +kk: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {offer(t, l, k, F.work_at(b, F.Z{a, r, h, l1, e, p, F.Tank{n, tk, tn, sn}, kk, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo)) == answer(Nat.is_lt(n, 10n), b, F.Z{a, r, h, l1, e, p, F.Tank{n, tk, tn, sn}, kk, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo) : Maybe<&2, B.Work>}:
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n+m:
      {==}

def offer_is(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +todo: +List<Nat>, z: F.Z) -> {offer(t, l, k, F.work_at(b, z, todo)) == answer(Nat.is_lt(F.k_n(F.z_y(z)), 10n), b, z, todo) : Maybe<&2, B.Work>}:
  match z:
    case F.Z{+a, +r, +h, +l1, +e, +p, F.Tank{+n, +tk, +tn, +sn}, +kk, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      ten(n, t, l, b, k, todo, tk, tn, sn, a, r, h, l1, e, p, kk, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def Then(+m: Nat, +t: M.Timing, +l: B.Luck, +k: B.Tick, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +q: Nat, +j: Nat) -> Type:
  Grown(b, z, todo, Nat.add(q, 1n+j), go(m, t, l, k, B.Fill{q, 1n+j, F.work_at(b, grow(1n+j, z), todo)}))

def grown_as(+b: F.Beat, +z: F.Z, +todo: +List<Nat>, +tot: Nat, +tot2: Nat, +f: B.Fill, +f2: B.Fill, +e: {f2 == f : B.Fill}, +s: {tot == tot2 : Nat}, h: Grown(b, z, todo, tot, f)) -> Grown(b, z, todo, tot2, f2):
  %Equal.sym(B.Fill, f2, f, e) : Grown(b, z, todo, tot2, _)
  %s : Grown(b, z, todo, _, f)
  h

def round(ok: Bool, +m: Nat, +t: M.Timing, +l: B.Luck, +k: B.Tick, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +q: Nat, +j: Nat, +cap: Kept(j, F.k_n(F.z_y(z))), +is0: {Nat.is_lt(Nat.add(j, F.k_n(F.z_y(z))), 10n) == ok : Bool},
  +e: {offer(t, l, k, F.work_at(b, grow(j, z), todo)) == answer(ok, b, grow(j, z), todo) : Maybe<&2, B.Work>}, then: @+c1:Kept(1n+j, F.k_n(F.z_y(z))) -> Then(m, t, l, k, b, z, todo, q, j)) ->
    Grown(b, z, todo, Nat.add(1n+q, j), go(1n+m, t, l, k, B.Fill{1n+q, j, F.work_at(b, grow(j, z), todo)})):
  match ok:
    case True{}:
      grown_as(b, z, todo, Nat.add(q, 1n+j), Nat.add(1n+q, j), go(m, t, l, k, B.Fill{q, 1n+j, F.work_at(b, grow(1n+j, z), todo)}), go(1n+m, t, l, k, B.Fill{1n+q, j, F.work_at(b, grow(j, z), todo)}),
        go_in(m, t, l, k, q, j, F.work_at(b, grow(j, z), todo), F.work_at(b, grow(1n+j, z), todo), e), A.add_succ(q, j), then(Inr{A.succ_le_of_lt(Nat.add(j, F.k_n(F.z_y(z))), 10n, is0)}))
    case False{}:
      (1n+q, (j, (go_full(1n+m, t, l, k, q, j, F.work_at(b, grow(j, z), todo), e), ({==}, (cap, Inr{A.le_of_lt_false(Nat.add(j, F.k_n(F.z_y(z))), 10n, is0)})))))

# q items wait, j went in already; n rounds are enough.
law grown:
  for n: Nat
  for +t: M.Timing
  for +l: B.Luck
  for +k: B.Tick
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for q: Nat
  for +j: Nat
  for +le: T.Le(q, n)
  for +cap: Kept(j, F.k_n(F.z_y(z)))
  Grown(b, z, todo, Nat.add(q, j), go(n, t, l, k, B.Fill{q, j, F.work_at(b, grow(j, z), todo)}))

def grown(n, t, l, k, b, z, todo, q, j, le, cap):
  match n q:
    case n 0n:
      (0n, (j, (go_none(n, t, l, k, j, F.work_at(b, grow(j, z), todo)), ({==}, (cap, Inl{{==}})))))
    case 0n 1n+q:
      Empty.absurd(Grown(b, z, todo, Nat.add(1n+q, j), go(0n, t, l, k, B.Fill{1n+q, j, F.work_at(b, grow(j, z), todo)})), A.false_true(le))
    case 1n++m 1n++q:
      round(Nat.is_lt(Nat.add(j, F.k_n(F.z_y(z))), 10n), m, t, l, k, b, z, todo, q, j, cap, {==}, offer_is(t, l, b, k, todo, grow(j, z)),
        +c1 => grown(m, t, l, k, b, z, todo, q, 1n+j, le, c1))
