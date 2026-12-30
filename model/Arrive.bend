import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T

# What a print's proof may use of its supply. Arrival says it for one tick of one
# line, and nothing about the feed's clock: at least what is asked comes in,
# unless five items wait and the belt lets none in. The feed of the law (B.fill)
# is one such supply (arrival_of). A stricter rule for what may arrive only has
# to show Arrival again.

# g, h: the credit before and after a tick, k: the items that went in. An item is
# worth q, owed is what a tick asks. shut: the belt let no more in.
def Arrival(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, -Shut: Data) -> Type:
  T.Le(h, Nat.mul(5n, q)) &
    ((T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))) &
        (({h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))) & (T.Le(1n+h, q) | Shut))) |
      ({h == Nat.mul(5n, q) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, owed)) & Shut)))

# The credit is covered by a backlog of level units, unit to an item.
def Covered(+g: Nat, +q: Nat, +unit: Nat, +level: Nat) -> Data:
  T.Le(Nat.mul(g, unit), Nat.mul(q, level))

# ---- Arithmetic ----

def nope(+q: Nat, +x: Nat, +qp: T.Le(1n, q), +h: T.Le(Nat.add(q, x), x)) -> Empty:
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{1n}}], [q, x], (qp, (h, Unit{})), {==}))

def too_big(+x: Nat, +q: Nat, +a: T.Le(1n+Nat.mul(5n, q), x), +b: T.Le(1n+x, q)) -> Empty:
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.Times{5n, T.V{1n}}}, T.V{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}],
    [x, q], (a, (b, Unit{})), {==}))

def swap3(+k: Nat, +q: Nat, +unit: Nat) -> {Nat.mul(q, Nat.mul(k, unit)) == Nat.mul(Nat.mul(k, q), unit) : Nat}:
  Equal.trans(Nat, Nat.mul(q, Nat.mul(k, unit)), Nat.mul(Nat.mul(q, k), unit), Nat.mul(Nat.mul(k, q), unit),
    Equal.sym(Nat, Nat.mul(Nat.mul(q, k), unit), Nat.mul(q, Nat.mul(k, unit)), A.mul_assoc(q, k, unit)),
    Equal.cong(Nat, Nat, x => Nat.mul(x, unit), Nat.mul(q, k), Nat.mul(k, q), A.mul_comm(q, k)))

def min_left(a: Nat, b: Nat, e: T.Le(a, b)) -> {Nat.min(a, b) == a : Nat}:
  match a b:
    case 0n b:
      {==}
    case 1n++x 0n:
      Empty.absurd({0n == 1n+x : Nat}, A.false_true(e))
    case 1n++x 1n++y:
      A.succ_cong(Nat.min(x, y), x, min_left(x, y, e))

def min_right(a: Nat, b: Nat, e: T.Le(b, a)) -> {Nat.min(a, b) == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n++y:
      Empty.absurd({0n == 1n+y : Nat}, A.false_true(e))
    case 1n++x 0n:
      {==}
    case 1n++x 1n++y:
      A.succ_cong(Nat.min(x, y), y, min_right(x, y, e))

def cancel_lt(+x: Nat, +q: Nat, +unit: Nat, +level: Nat, +c: Covered(x, q, unit, level), +less: T.Le(1n+level, unit), b: Bool,
  +e: {Nat.is_le(1n+x, q) == b : Bool}, +qp: T.Le(1n, q)) -> T.Le(1n+x, q):
  match b:
    case True{}:
      e
    case False{}:
      # q <= x, so q (1 + level) <= q unit <= x unit <= q level
      +qx = {A.lt_of_le_false(1n+x, q, e) : {Nat.is_lt(q, 1n+x) == True{} : Bool}}
      +qx2 = {A.succ_le_of_lt(q, 1n+x, qx) : T.Le(q, x)}
      +a = {A.mul_le_mul_l(q, 1n+level, unit, less) : T.Le(Nat.mul(q, 1n+level), Nat.mul(q, unit))}
      +d = {A.mul_le_mul_r(q, x, unit, qx2) : T.Le(Nat.mul(q, unit), Nat.mul(x, unit))}
      Empty.absurd(T.Le(1n+x, q), nope(q, Nat.mul(q, level), qp,
        (%A.mul_succ(q, level) : T.Le(_, Nat.mul(q, level))
          A.le_trans(Nat.mul(q, 1n+level), Nat.mul(q, unit), Nat.mul(q, level), a, A.le_trans(Nat.mul(q, unit), Nat.mul(x, unit), Nat.mul(q, level), d, c)))))

# Credit after k items left the backlog.
def credit_pay(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +unit: Nat, +num: Nat, +level: Nat, +rest: Nat, +x: Nat,
  +c: Covered(g, q, unit, level), +in: T.Le(Nat.mul(owed, unit), Nat.mul(q, num)), +sum: {Nat.add(rest, Nat.mul(k, unit)) == Nat.add(num, level) : Nat},
  +pay: T.Le(Nat.add(x, Nat.mul(k, q)), Nat.add(g, owed))) -> Covered(x, q, unit, rest):
  +a = {A.mul_le_mul_r(Nat.add(x, Nat.mul(k, q)), Nat.add(g, owed), unit, pay) : T.Le(Nat.mul(Nat.add(x, Nat.mul(k, q)), unit), Nat.mul(Nat.add(g, owed), unit))}
  +a1 = {(%A.add_mul(x, Nat.mul(k, q), unit) : T.Le(_, Nat.mul(Nat.add(g, owed), unit))
      a) : T.Le(Nat.add(Nat.mul(x, unit), Nat.mul(Nat.mul(k, q), unit)), Nat.mul(Nat.add(g, owed), unit))}
  +a2 = {(%A.add_mul(g, owed, unit) : T.Le(Nat.add(Nat.mul(x, unit), Nat.mul(Nat.mul(k, q), unit)), _)
      a1) : T.Le(Nat.add(Nat.mul(x, unit), Nat.mul(Nat.mul(k, q), unit)), Nat.add(Nat.mul(g, unit), Nat.mul(owed, unit)))}
  +b1 = {(%Equal.sym(Nat, Nat.mul(q, Nat.add(num, level)), Nat.add(Nat.mul(q, num), Nat.mul(q, level)), A.mul_add(q, num, level)) : T.Le(Nat.add(Nat.mul(q, num), Nat.mul(q, level)), _)
      A.le_refl(Nat.add(Nat.mul(q, num), Nat.mul(q, level)))) : T.Le(Nat.add(Nat.mul(q, num), Nat.mul(q, level)), Nat.mul(q, Nat.add(num, level)))}
  +b2 = {(%Equal.sym(Nat, Nat.add(rest, Nat.mul(k, unit)), Nat.add(num, level), sum) : T.Le(Nat.add(Nat.mul(q, num), Nat.mul(q, level)), Nat.mul(q, _))
      b1) : T.Le(Nat.add(Nat.mul(q, num), Nat.mul(q, level)), Nat.mul(q, Nat.add(rest, Nat.mul(k, unit))))}
  +b3 = {(%A.mul_add(q, rest, Nat.mul(k, unit)) : T.Le(Nat.add(Nat.mul(q, num), Nat.mul(q, level)), _)
      b2) : T.Le(Nat.add(Nat.mul(q, num), Nat.mul(q, level)), Nat.add(Nat.mul(q, rest), Nat.mul(q, Nat.mul(k, unit))))}
  +same = {swap3(k, q, unit) : {Nat.mul(q, Nat.mul(k, unit)) == Nat.mul(Nat.mul(k, q), unit) : Nat}}
  +b4 = {(%same : T.Le(Nat.add(Nat.mul(q, num), Nat.mul(q, level)), Nat.add(Nat.mul(q, rest), _))
      b3) : T.Le(Nat.add(Nat.mul(q, num), Nat.mul(q, level)), Nat.add(Nat.mul(q, rest), Nat.mul(Nat.mul(k, q), unit)))}
  T.lin(T.Claim{T.V{0n}, T.V{1n}},
    [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.Plus{T.V{1n}, T.V{2n}}},
      T.Claim{T.V{3n}, T.V{6n}}, T.Claim{T.V{4n}, T.V{5n}}],
    [Nat.mul(x, unit), Nat.mul(q, rest), Nat.mul(Nat.mul(k, q), unit), Nat.mul(g, unit), Nat.mul(owed, unit), Nat.mul(q, num), Nat.mul(q, level)],
    (a2, (b4, (c, (in, Unit{})))), {==})

def capped_cover(b: Bool, +h: Nat, +q: Nat, +unit: Nat, +level: Nat, +c: Covered(h, q, unit, level), +five: T.Le(h, Nat.mul(5n, q)),
  +e: {Nat.is_le(level, Nat.mul(5n, unit)) == b : Bool}) -> Covered(h, q, unit, Nat.min(level, Nat.mul(5n, unit))):
  match b:
    case True{}:
      %Equal.sym(Nat, Nat.min(level, Nat.mul(5n, unit)), level, min_left(level, Nat.mul(5n, unit), e)) : Covered(h, q, unit, _)
      c
    case False{}:
      %Equal.sym(Nat, Nat.min(level, Nat.mul(5n, unit)), Nat.mul(5n, unit),
        min_right(level, Nat.mul(5n, unit), A.lt_le(Nat.mul(5n, unit), level, A.lt_of_le_false(level, Nat.mul(5n, unit), e)))) : Covered(h, q, unit, _)
      %Equal.sym(Nat, Nat.mul(q, Nat.mul(5n, unit)), Nat.mul(Nat.mul(5n, q), unit), swap3(5n, q, unit)) : T.Le(Nat.mul(h, unit), _)
      A.mul_le_mul_r(h, Nat.mul(5n, q), unit, five)

# ---- One tick of credit ----

# The backlog of the law's feed, level units and num more a tick, k items of unit
# taken, gives an arrival. Shut or less than an item is left.
def Credits(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +unit: Nat, +rest: Nat, -Shut: Data) -> Type:
  &h:Nat -> (Arrival(g, owed, q, k, h, Shut) & Covered(h, q, unit, Nat.min(rest, Nat.mul(5n, unit))))

def end_case(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +unit: Nat, +rest: Nat, -Shut: Data, +qp: T.Le(1n, q), +x: Nat,
  +pl: T.Le(Nat.add(x, Nat.mul(k, q)), Nat.add(g, owed)), +pr: T.Le(Nat.add(g, owed), Nat.add(x, Nat.mul(k, q))), +cx: Covered(x, q, unit, rest),
  b: Bool, end: T.Le(1n+rest, unit) | Shut, +e: {Nat.is_le(x, Nat.mul(5n, q)) == b : Bool}) -> Credits(g, owed, q, k, unit, rest, Shut):
  match b end:
    case True{} Inl{less}:
      (x, ((e, Inl{(pr, (Inr{pl}, Inl{cancel_lt(x, q, unit, rest, cx, less, Nat.is_le(1n+x, q), {==}, qp)}))}),
        capped_cover(Nat.is_le(rest, Nat.mul(5n, unit)), x, q, unit, rest, cx, e, {==})))
    case True{} Inr{shut}:
      (x, ((e, Inl{(pr, (Inr{pl}, Inr{shut}))}), capped_cover(Nat.is_le(rest, Nat.mul(5n, unit)), x, q, unit, rest, cx, e, {==})))
    case False{} Inl{less}:
      +big = {A.succ_le_of_lt(Nat.mul(5n, q), x, A.lt_of_le_false(x, Nat.mul(5n, q), e)) : T.Le(1n+Nat.mul(5n, q), x)}
      Empty.absurd(Credits(g, owed, q, k, unit, rest, Shut), too_big(x, q, big,
        cancel_lt(x, q, unit, rest, cx, less, Nat.is_le(1n+x, q), {==}, qp)))
    case False{} Inr{shut}:
      +f = {Nat.mul(5n, q) : Nat}
      +big = {A.succ_le_of_lt(f, x, A.lt_of_le_false(x, f, e)) : T.Le(1n+f, x)}
      +fits = {A.le_trans(f, 1n+f, x, A.le_succ(f), big) : T.Le(f, x)}
      +cf = {A.le_trans(Nat.mul(f, unit), Nat.mul(x, unit), Nat.mul(q, rest), A.mul_le_mul_r(f, x, unit, fits), cx) : Covered(f, q, unit, rest)}
      (f, ((A.le_refl(f), Inr{({==}, (A.le_trans(1n+Nat.add(f, Nat.mul(k, q)), Nat.add(x, Nat.mul(k, q)), Nat.add(g, owed),
          A.add_le_add_r(1n+f, x, Nat.mul(k, q), big), pl), shut))}),
        capped_cover(Nat.is_le(rest, Nat.mul(5n, unit)), f, q, unit, rest, cf, A.le_refl(f), {==})))

def end_is(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +unit: Nat, +num: Nat, +level: Nat, +rest: Nat, -Shut: Data, +qp: T.Le(1n, q),
  +c: Covered(g, q, unit, level), +in: T.Le(Nat.mul(owed, unit), Nat.mul(q, num)), +sum: {Nat.add(rest, Nat.mul(k, unit)) == Nat.add(num, level) : Nat},
  end: T.Le(1n+rest, unit) | Shut, +x: Nat, +pay: {Nat.add(x, Nat.mul(k, q)) == Nat.add(g, owed) : Nat}, b: Bool,
  +e: {Nat.is_le(x, Nat.mul(5n, q)) == b : Bool}) -> Credits(g, owed, q, k, unit, rest, Shut):
  end_case(g, owed, q, k, unit, rest, Shut, qp, x, A.le_of_eq(Nat.add(x, Nat.mul(k, q)), Nat.add(g, owed), pay), A.le_of_eq(Nat.add(g, owed), Nat.add(x, Nat.mul(k, q)), Equal.sym(Nat, Nat.add(x, Nat.mul(k, q)), Nat.add(g, owed), pay)), credit_pay(g, owed, q, k, unit, num, level, rest, x, c, in, sum, A.le_of_eq(Nat.add(x, Nat.mul(k, q)), Nat.add(g, owed), pay)), b, end, e)

def zero_less(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +unit: Nat, +rest: Nat, -Shut: Data, +qp: T.Le(1n, q),
  +less: T.Le(Nat.add(g, owed), Nat.mul(k, q))) -> Credits(g, owed, q, k, unit, rest, Shut):
  (0n, ((A.zero_le(Nat.mul(5n, q)), Inl{(less, (Inl{{==}}, Inl{qp}))}), A.zero_le(Nat.mul(q, Nat.min(rest, Nat.mul(5n, unit))))))

def arrival_at(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +unit: Nat, +num: Nat, +level: Nat, +rest: Nat, -Shut: Data, +qp: T.Le(1n, q),
  +c: Covered(g, q, unit, level), +in: T.Le(Nat.mul(owed, unit), Nat.mul(q, num)), +sum: {Nat.add(rest, Nat.mul(k, unit)) == Nat.add(num, level) : Nat},
  end: T.Le(1n+rest, unit) | Shut, b: Bool, +e: {Nat.is_le(Nat.mul(k, q), Nat.add(g, owed)) == b : Bool}) -> Credits(g, owed, q, k, unit, rest, Shut):
  match b:
    case True{}:
      +x = {Nat.sub(Nat.add(g, owed), Nat.mul(k, q)) : Nat}
      end_is(g, owed, q, k, unit, num, level, rest, Shut, qp, c, in, sum, end, x,
        Equal.trans(Nat, Nat.add(x, Nat.mul(k, q)), Nat.add(Nat.mul(k, q), x), Nat.add(g, owed), A.add_comm(x, Nat.mul(k, q)),
          A.add_sub_of_le(Nat.mul(k, q), Nat.add(g, owed), e)),
        Nat.is_le(x, Nat.mul(5n, q)), {==})
    case False{}:
      zero_less(g, owed, q, k, unit, rest, Shut, qp, A.lt_le(Nat.add(g, owed), Nat.mul(k, q), A.lt_of_le_false(Nat.mul(k, q), Nat.add(g, owed), e)))

law arrival_of:
  for +g: Nat
  for +owed: Nat
  for +q: Nat
  for +k: Nat
  for +unit: Nat
  for +num: Nat
  for +level: Nat
  for +rest: Nat
  for -Shut: Data
  for +qp: T.Le(1n, q)
  for +c: Covered(g, q, unit, level)
  for +in: T.Le(Nat.mul(owed, unit), Nat.mul(q, num))
  for +sum: {Nat.add(rest, Nat.mul(k, unit)) == Nat.add(num, level) : Nat}
  for end: T.Le(1n+rest, unit) | Shut
  Credits(g, owed, q, k, unit, rest, Shut)

def arrival_of(g, owed, q, k, unit, num, level, rest, Shut, qp, c, in, sum, end):
  arrival_at(g, owed, q, k, unit, num, level, rest, Shut, qp, c, in, sum, end, Nat.is_le(Nat.mul(k, q), Nat.add(g, owed)), {==})

# ---- B.fill.go ----

def room(load: M.Load) -> Nat:
  match load:
    case M.Empty{}:
      3n
    case M.One{a, p}:
      2n
    case M.Two{a, p, b, q}:
      1n
    case M.Three{a, p, b, q, k, r}:
      0n

# The belt lets no item in, or one, the n-th of this tick, and holds next then.
# P(e, n, load, w): what the print keeps while its belt holds load after n items.
def Enters(~E: Data, ~P: E -> Nat -> M.Load -> B.Work -> Data, ~at: E -> Dr.Site, ~shut: E -> M.Load -> Data, +e: E, +n: Nat, +load: M.Load,
  +got: Maybe<&2, B.Work>) -> Type:
  ({got == None{} : Maybe<&2, B.Work>} & shut(e, load)) |
    (&next:M.Load -> &v:B.Work -> ({got == Some{v} : Maybe<&2, B.Work>} & ({room(load) == 1n+room(next) : Nat} & P(e, 1n+n, next, v))))

# What a feed with total units leaves of them.
def Filled(~E: Data, ~P: E -> Nat -> M.Load -> B.Work -> Data, ~at: E -> Dr.Site, ~shut: E -> M.Load -> Data, +e: E, +unit: Nat, +total: Nat,
  f: B.Fill) -> Type:
  match f:
    case B.Fill{+rest, +k, +w}:
      &load:M.Load -> (P(e, k, load, w) & ({Nat.add(rest, Nat.mul(k, unit)) == total : Nat} & (T.Le(1n+rest, unit) | shut(e, load))))

def fill_same(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +level: Nat,
  +k: Nat, +w: B.Work, +e: {B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) == None{} : Maybe<&2, B.Work>}) ->
    {B.fill.go(n, parts, t, entry, dir, back, unit, item, B.Fill{level, k, w}) == B.Fill{level, k, w} : B.Fill}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      %Equal.sym(Maybe<&2, B.Work>, B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), None{}, e) :
        {B.fill.go(m, parts, t, entry, dir, back, unit, item, B.fed(_, level, unit, k, w)) == B.Fill{level, k, w} : B.Fill}
      fill_same(m, parts, t, entry, dir, back, unit, item, level, k, w, e)

law fill_is:
  for ~E: Data
  for ~P: E -> Nat -> M.Load -> B.Work -> Data
  for ~at: E -> Dr.Site
  for ~shut: E -> M.Load -> Data
  for ~enter: @+e:E -> @+n:Nat -> @+load:M.Load -> @+w:B.Work -> @+h:P(e, n, load, w) ->
    Enters(~E, ~P, ~at, ~shut, e, n, load, B.give(Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w))
  for n: Nat
  for +e: E
  for +unit: Nat
  for +total: Nat
  for +level: Nat
  for +k: Nat
  for +load: M.Load
  for +w: B.Work
  for +i: P(e, k, load, w)
  for +sum: {Nat.add(level, Nat.mul(k, unit)) == total : Nat}
  for +more: T.Le(1n+room(load), n)
  Filled(~E, ~P, ~at, ~shut, e, unit, total, B.fill.go(n, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.Fill{level, k, w}))

def paid(+level: Nat, +unit: Nat, +ku: Nat, +total: Nat, +le: T.Le(unit, level), +sum: {Nat.add(level, ku) == total : Nat}) ->
    {Nat.add(Nat.sub(level, unit), Nat.add(unit, ku)) == total : Nat}:
  %sum : {Nat.add(Nat.sub(level, unit), Nat.add(unit, ku)) == _ : Nat}
  %A.add_assoc(Nat.sub(level, unit), unit, ku) : {_ == Nat.add(level, ku) : Nat}
  %A.add_comm(unit, Nat.sub(level, unit)) : {Nat.add(_, ku) == Nat.add(level, ku) : Nat}
  %Equal.sym(Nat, Nat.add(unit, Nat.sub(level, unit)), level, A.add_sub_of_le(unit, level, le)) : {Nat.add(_, ku) == Nat.add(level, ku) : Nat}
  {==}

# One round: ripe says whether an item waits. next is the claim for the rounds after it.
def round(~E: Data, ~P: E -> Nat -> M.Load -> B.Work -> Data, ~at: E -> Dr.Site, ~shut: E -> M.Load -> Data, +m: Nat, +e: E, +unit: Nat, +total: Nat,
  +level: Nat, +k: Nat, +load: M.Load, +w: B.Work, +i: P(e, k, load, w), +sum: {Nat.add(level, Nat.mul(k, unit)) == total : Nat},
  +more: T.Le(1n+room(load), 1n+m), ripe: Bool, +er: {Nat.is_le(unit, level) == ripe : Bool},
  got: Enters(~E, ~P, ~at, ~shut, e, k, load, B.give(Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w)),
  next: @+lv:Nat -> @+load2:M.Load -> @+v:B.Work -> @+i2:P(e, 1n+k, load2, v) -> @+s2:{Nat.add(lv, Nat.mul(1n+k, unit)) == total : Nat} ->
    @+m2:T.Le(1n+room(load2), m) -> Filled(~E, ~P, ~at, ~shut, e, unit, total, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.Fill{lv, 1n+k, v}))) ->
    Filled(~E, ~P, ~at, ~shut, e, unit, total, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.fed(B.ripe_give(ripe, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w), level, unit, k, w))):
  match ripe:
    case False{}:
      %Equal.sym(B.Fill, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.Fill{level, k, w}), B.Fill{level, k, w}, fill_same(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), level, k, w,
          (%Equal.sym(Bool, Nat.is_le(unit, level), False{}, er) : {B.ripe_give(_, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w) == None{} : Maybe<&2, B.Work>}
            {==}))) : Filled(~E, ~P, ~at, ~shut, e, unit, total, _)
      (load, (i, (sum, Inl{A.succ_le_of_lt(level, unit, A.lt_of_le_false(unit, level, er))})))
    case True{}:
      match got:
        case Inl{x}:
          (none, dark) = x
          +nn = none
          %Equal.sym(Maybe<&2, B.Work>, B.give(Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w), None{}, nn) : Filled(~E, ~P, ~at, ~shut, e, unit, total, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.fed(_, level, unit, k, w)))
          %Equal.sym(B.Fill, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.Fill{level, k, w}), B.Fill{level, k, w}, fill_same(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), level, k, w,
              (%Equal.sym(Bool, Nat.is_le(unit, level), True{}, er) : {B.ripe_give(_, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w) == None{} : Maybe<&2, B.Work>}
                nn))) : Filled(~E, ~P, ~at, ~shut, e, unit, total, _)
          (load, (i, (sum, Inr{dark})))
        case Inr{x}:
          (+load2, y) = x
          (+v, z) = y
          (some, r) = z
          (fits, i2) = r
          %Equal.sym(Maybe<&2, B.Work>, B.give(Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w), Some{v}, some) : Filled(~E, ~P, ~at, ~shut, e, unit, total, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.fed(_, level, unit, k, w)))
          next(Nat.sub(level, unit), load2, v, i2, paid(level, unit, Nat.mul(k, unit), total, er, sum),
            (%fits : T.Le(_, m)
              more))

def fill_is(E, P, at, shut, enter, n, e, unit, total, level, k, load, w, i, sum, more):
  match n:
    case 0n:
      Empty.absurd(Filled(~E, ~P, ~at, ~shut, e, unit, total, B.fill.go(0n, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.Fill{level, k, w})), A.false_true(more))
    case 1n++m:
      round(~E, ~P, ~at, ~shut, m, e, unit, total, level, k, load, w, i, sum, more, Nat.is_le(unit, level), {==}, enter(e, k, load, w, i),
        +lv => +load2 => +v => +i2 => +s2 => +m2 => fill_is(~E, ~P, ~at, ~shut, ~enter, m, e, unit, total, lv, 1n+k, load2, v, i2, s2, m2))
