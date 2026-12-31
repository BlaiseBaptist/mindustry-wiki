import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FivePull.bend as Pu
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as V
import ./Stock.bend as St
import ./Timing.bend as T

# An update of an unset unloader in full: the timer runs, or an item gets its
# turn, or none can move. And: the fuller of two blocks comes later in its order.

def cans(+ps: +List<B.Partner>, +parts: +List<B.Part>, +w: B.Work, +me: Nat, +c: M.Item) -> Bool:
  U.can(ps, parts, B.cells_of(w), me, c)

# c is the first item after the last one that can move.
def Turn(+last: M.Item, +c: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +w: B.Work, +me: Nat) -> Data:
  M.Both(M.Yes(cans(ps, parts, w, me, c)), St.OneOf({c == B.after_item(last) : M.Item}, M.Both(M.No(cans(ps, parts, w, me, B.after_item(last))),
    St.OneOf({c == B.after_item(B.after_item(last)) : M.Item}, M.Both(M.No(cans(ps, parts, w, me, B.after_item(B.after_item(last)))), {c == last : M.Item})))))

def Nothing(+last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +w: B.Work, +me: Nat) -> Data:
  M.Both(M.No(cans(ps, parts, w, me, B.after_item(last))), M.Both(M.No(cans(ps, parts, w, me, B.after_item(B.after_item(last)))), M.No(cans(ps, parts, w, me, last))))

def Steps(+last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +now: U32, +full: U32, +out: B.Moved) -> Type:
  (Nothing(last, ps, parts, w, me) & {out == B.Moved{B.Lift{M.lower(now, full), last, ps}, w} : B.Moved}) |
    (&c:M.Item -> (Turn(last, c, ps, parts, w, me) & Pu.Pulled(ps, parts, t, me, c, w, now, full, out)))

def Lifts(+unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +out: B.Moved) -> Type:
  (M.Yes(U32.is_lt((timer + unit : U32), full)) & {out == B.Moved{B.Lift{(timer + unit : U32), last, ps}, w} : B.Moved}) |
    (M.No(U32.is_lt((timer + unit : U32), full)) & Steps(last, ps, parts, t, me, w, (timer + unit : U32), full, out))

def acts(+c: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +now: U32, +full: U32, +last: M.Item, +v: V.Valves(parts, B.cells_of(w)), +e: M.Yes(cans(ps, parts, w, me, c))) ->
    Pu.Pulled(ps, parts, t, me, c, w, now, full, B.act(U.picked(ps, parts, B.cells_of(w), me, c), now, full, last, ps, parts, t, me, w)):
  Pu.pull_is(ps, parts, t, me, c, w, now, full, v, e)

def steps(b1: Bool, b2: Bool, b3: Bool, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +now: U32, +full: U32, +v: V.Valves(parts, B.cells_of(w)),
  +e1: {cans(ps, parts, w, me, B.after_item(last)) == b1 : Bool}, +e2: {cans(ps, parts, w, me, B.after_item(B.after_item(last))) == b2 : Bool}, +e3: {cans(ps, parts, w, me, last) == b3 : Bool}) ->
    Steps(last, ps, parts, t, me, w, now, full, B.act(B.or_try(B.chosen(b1, B.after_item(last), B.stats(ps, parts, B.cells_of(w), me, B.after_item(last))),
      u => B.or_try(B.chosen(b2, B.after_item(B.after_item(last)), B.stats(ps, parts, B.cells_of(w), me, B.after_item(B.after_item(last)))), x => B.chosen(b3, last, B.stats(ps, parts, B.cells_of(w), me, last)))), now, full, last, ps, parts, t, me, w)):
  match b1 b2 b3:
    case True{} _ _:
      Inr{(B.after_item(last), ((e1, Inl{{==}}), acts(B.after_item(last), ps, parts, t, me, w, now, full, last, v, e1)))}
    case False{} True{} _:
      Inr{(B.after_item(B.after_item(last)), ((e2, Inr{(e1, Inl{{==}})}), acts(B.after_item(B.after_item(last)), ps, parts, t, me, w, now, full, last, v, e2)))}
    case False{} False{} True{}:
      Inr{(last, ((e3, Inr{(e1, Inr{(e2, {==})})}), acts(last, ps, parts, t, me, w, now, full, last, v, e3)))}
    case False{} False{} False{}:
      Inl{((e1, (e2, e3)), {==})}

def lifts(run: Bool, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +v: V.Valves(parts, B.cells_of(w)),
  +e: {U32.is_lt((timer + unit : U32), full) == run : Bool}) -> Lifts(unit, full, timer, last, ps, parts, t, me, w, B.lifting(False{}, run, None{}, timer, (timer + unit : U32), full, last, ps, parts, t, me, w)):
  match run:
    case True{}:
      Inl{(e, {==})}
    case False{}:
      Inr{(e, steps(cans(ps, parts, w, me, B.after_item(last)), cans(ps, parts, w, me, B.after_item(B.after_item(last))), cans(ps, parts, w, me, last), last, ps, parts, t, me, w, (timer + unit : U32), full, v, {==}, {==}, {==}))}

law lift_is:
  for +unit: U32
  for +full: U32
  for +timer: U32
  for +last: M.Item
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +me: Nat
  for +w: B.Work
  for +v: V.Valves(parts, B.cells_of(w))
  for +some: {Nat.is_lt(List.length(&2, B.Partner, ps), 2n) == False{} : Bool}
  Lifts(unit, full, timer, last, ps, parts, t, me, w, B.lifter(None{}, unit, full, timer, last, ps, parts, t, me, w))

def lift_is(unit, full, timer, last, ps, parts, t, me, w, v, some):
  %Equal.sym(Bool, Nat.is_lt(List.length(&2, B.Partner, ps), 2n), False{}, some) :
    Lifts(unit, full, timer, last, ps, parts, t, me, w, B.lifting(_, U32.is_lt((timer + unit : U32), full), None{}, timer, (timer + unit : U32), full, last, ps, parts, t, me, w))
  lifts(U32.is_lt((timer + unit : U32), full), unit, full, timer, last, ps, parts, t, me, w, v, {==})

# ---- The key of a block with n of the item ----

def some(n: Nat) -> Bool:
  Bool.not(Nat.is_eq(n, 0n))

def rank(+n: Nat) -> Nat:
  B.key(Nat.mul(3n, n), some(n), Nat.is_lt(n, 10n))

def third(k: Nat, j: Nat, +h: T.Le(Nat.mul(3n, k), Nat.mul(3n, j))) -> T.Le(k, j):
  match k j:
    case 0n j:
      A.zero_le(j)
    case 1n+x 0n:
      h
    case 1n++x 1n++y:
      third(x, y, T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}, T.Times{3n, T.Plus{T.K{1n}, T.V{1n}}}}], [x, y], (h, Unit{}), {==}))

def rank_big(+k: Nat, +j: Nat, +h: T.Le(rank(11n+k), rank(11n+j))) -> T.Le(11n+k, 11n+j):
  third(k, j, T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.Plus{T.K{62n}, T.Plus{T.K{31n}, T.Times{3n, T.Plus{T.K{11n}, T.V{0n}}}}}, T.Plus{T.K{62n}, T.Plus{T.K{31n}, T.Times{3n, T.Plus{T.K{11n}, T.V{1n}}}}}}], [k, j], (h, Unit{}), {==}))

law rank_le:
  for n: Nat
  for m: Nat
  for +h: T.Le(rank(n), rank(m))
  T.Le(n, m)

def rank_le(n, m, h):
  match n m:
    case 0n 0n:
      {==}
    case 0n 1n:
      {==}
    case 0n 2n:
      {==}
    case 0n 3n:
      {==}
    case 0n 4n:
      {==}
    case 0n 5n:
      {==}
    case 0n 6n:
      {==}
    case 0n 7n:
      {==}
    case 0n 8n:
      {==}
    case 0n 9n:
      {==}
    case 0n 10n:
      {==}
    case 0n 11n+j:
      {==}
    case 1n 0n:
      h
    case 1n 1n:
      {==}
    case 1n 2n:
      {==}
    case 1n 3n:
      {==}
    case 1n 4n:
      {==}
    case 1n 5n:
      {==}
    case 1n 6n:
      {==}
    case 1n 7n:
      {==}
    case 1n 8n:
      {==}
    case 1n 9n:
      {==}
    case 1n 10n:
      {==}
    case 1n 11n+j:
      {==}
    case 2n 0n:
      h
    case 2n 1n:
      h
    case 2n 2n:
      {==}
    case 2n 3n:
      {==}
    case 2n 4n:
      {==}
    case 2n 5n:
      {==}
    case 2n 6n:
      {==}
    case 2n 7n:
      {==}
    case 2n 8n:
      {==}
    case 2n 9n:
      {==}
    case 2n 10n:
      {==}
    case 2n 11n+j:
      {==}
    case 3n 0n:
      h
    case 3n 1n:
      h
    case 3n 2n:
      h
    case 3n 3n:
      {==}
    case 3n 4n:
      {==}
    case 3n 5n:
      {==}
    case 3n 6n:
      {==}
    case 3n 7n:
      {==}
    case 3n 8n:
      {==}
    case 3n 9n:
      {==}
    case 3n 10n:
      {==}
    case 3n 11n+j:
      {==}
    case 4n 0n:
      h
    case 4n 1n:
      h
    case 4n 2n:
      h
    case 4n 3n:
      h
    case 4n 4n:
      {==}
    case 4n 5n:
      {==}
    case 4n 6n:
      {==}
    case 4n 7n:
      {==}
    case 4n 8n:
      {==}
    case 4n 9n:
      {==}
    case 4n 10n:
      {==}
    case 4n 11n+j:
      {==}
    case 5n 0n:
      h
    case 5n 1n:
      h
    case 5n 2n:
      h
    case 5n 3n:
      h
    case 5n 4n:
      h
    case 5n 5n:
      {==}
    case 5n 6n:
      {==}
    case 5n 7n:
      {==}
    case 5n 8n:
      {==}
    case 5n 9n:
      {==}
    case 5n 10n:
      {==}
    case 5n 11n+j:
      {==}
    case 6n 0n:
      h
    case 6n 1n:
      h
    case 6n 2n:
      h
    case 6n 3n:
      h
    case 6n 4n:
      h
    case 6n 5n:
      h
    case 6n 6n:
      {==}
    case 6n 7n:
      {==}
    case 6n 8n:
      {==}
    case 6n 9n:
      {==}
    case 6n 10n:
      {==}
    case 6n 11n+j:
      {==}
    case 7n 0n:
      h
    case 7n 1n:
      h
    case 7n 2n:
      h
    case 7n 3n:
      h
    case 7n 4n:
      h
    case 7n 5n:
      h
    case 7n 6n:
      h
    case 7n 7n:
      {==}
    case 7n 8n:
      {==}
    case 7n 9n:
      {==}
    case 7n 10n:
      {==}
    case 7n 11n+j:
      {==}
    case 8n 0n:
      h
    case 8n 1n:
      h
    case 8n 2n:
      h
    case 8n 3n:
      h
    case 8n 4n:
      h
    case 8n 5n:
      h
    case 8n 6n:
      h
    case 8n 7n:
      h
    case 8n 8n:
      {==}
    case 8n 9n:
      {==}
    case 8n 10n:
      {==}
    case 8n 11n+j:
      {==}
    case 9n 0n:
      h
    case 9n 1n:
      h
    case 9n 2n:
      h
    case 9n 3n:
      h
    case 9n 4n:
      h
    case 9n 5n:
      h
    case 9n 6n:
      h
    case 9n 7n:
      h
    case 9n 8n:
      h
    case 9n 9n:
      {==}
    case 9n 10n:
      {==}
    case 9n 11n+j:
      {==}
    case 10n 0n:
      h
    case 10n 1n:
      h
    case 10n 2n:
      h
    case 10n 3n:
      h
    case 10n 4n:
      h
    case 10n 5n:
      h
    case 10n 6n:
      h
    case 10n 7n:
      h
    case 10n 8n:
      h
    case 10n 9n:
      h
    case 10n 10n:
      {==}
    case 10n 11n+j:
      {==}
    case 11n+k 0n:
      h
    case 11n+k 1n:
      h
    case 11n+k 2n:
      h
    case 11n+k 3n:
      h
    case 11n+k 4n:
      h
    case 11n+k 5n:
      h
    case 11n+k 6n:
      h
    case 11n+k 7n:
      h
    case 11n+k 8n:
      h
    case 11n+k 9n:
      h
    case 11n+k 10n:
      T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{62n}, T.Plus{T.K{31n}, T.Times{3n, T.Plus{T.K{11n}, T.V{0n}}}}}, T.K{123n}}], [k], (h, Unit{}), {==})
    case 11n++k 11n++j:
      rank_big(k, j, h)
