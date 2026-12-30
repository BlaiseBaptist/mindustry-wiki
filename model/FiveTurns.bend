import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourUp.bend as U
import ./Machine.bend as M
import ./Moves.bend as V
import ./Timing.bend as T

# How often the unset unloaders of five smelters have a turn for one item.
#
# An unloader steps each time its timer is full. A step is a turn for item i if
# it takes i, or if i can't be moved then. The unloader below A and H (6) has
# three items to go round; the one between H, R and E (8) has no way for
# silicon and goes round with two.
#
# later, turned: a clock k that starts at 17 for 6 and at 11 for 8 and goes down
#   by one at each visit doesn't run out before the next turn.
# rested, no_move: after a move at least four visits pass without a step.
#   A turn that moves nothing, both ends being level, has no such rest.
#
# now, T: the timer before the visit and after; u: what a visit adds; f: full.

# ---- On numbers ----

# The timer reaches 1n+w more steps within k visits.
def Due(+T: Nat, +w: Nat, +k: Nat, +u: Nat, +f: Nat) -> Data:
  T.Le(Nat.mul(1n+w, f), Nat.add(T, Nat.mul(k, u)))

# Some visits are left while a step is still to come.
def due_left(+T: Nat, +w: Nat, k: Nat, +u: Nat, +f: Nat, +d: Due(T, w, k, u, f), +r: T.Le(1n+T, f)) -> T.Le(1n, k):
  match k:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}},
        [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [T, f, Nat.mul(w, f)],
        ((%A.add_zero(T) : T.Le(Nat.mul(1n+w, f), _)
          d), (r, Unit{})), {==})))
    case 1n++p:
      A.zero_le(p)

# A visit without a step.
def due_on(+T: Nat, +w: Nat, +k: Nat, +u: Nat, +f: Nat, +S: Nat, +d: Due(T, w, 1n+k, u, f), +s: T.Le(Nat.add(T, u), S)) -> Due(S, w, k, u, f):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{2n}}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{1n}}],
    [Nat.mul(1n+w, f), S, Nat.mul(k, u), T, u], (d, (s, Unit{})), {==})

# A step that brings the item nearer.
def due_step(+T: Nat, +w: Nat, +v: Nat, +k: Nat, +u: Nat, +f: Nat, +S: Nat, +d: Due(T, w, 1n+k, u, f), +n: T.Le(1n+v, w),
  +s: T.Le(Nat.add(T, u), Nat.add(S, f))) -> Due(S, v, k, u, f):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}},
    [T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{2n}}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{1n}, T.V{5n}}},
      T.Claim{T.V{0n}, T.V{6n}}],
    [Nat.mul(1n+v, f), S, Nat.mul(k, u), T, u, f, Nat.mul(w, f)], (d, (s, (A.mul_le_mul_r(1n+v, w, f, n), Unit{}))), {==})

# A turn: the clock starts again.
def due_new(+S: Nat, +v: Nat, +n: Nat, +k: Nat, +u: Nat, +f: Nat, +h: T.Le(v, n), +b: T.Le(Nat.mul(1n+n, f), Nat.mul(k, u))) -> Due(S, v, k, u, f):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.V{2n}}],
    [Nat.mul(1n+v, f), S, Nat.mul(k, u), Nat.mul(1n+n, f)], (A.mul_le_mul_r(1n+v, 1n+n, f, h), (b, Unit{})), {==})

# ---- After a move ----

# m visits are still to pass before the next step: the timer is that low.
def Rest(+T: Nat, m: Nat, +u: Nat, +f: Nat) -> Data:
  match m:
    case 0n:
      T.Le(T, f)
    case 1n+p:
      T.Le(Nat.add(T, Nat.mul(1n+p, u)), Nat.mul(5n, u))

def rest_low(+T: Nat, m: Nat, +u: Nat, +f: Nat, +b: T.Le(1n+Nat.mul(5n, u), f), +h: Rest(T, m, u, f)) -> T.Le(T, f):
  match m:
    case 0n:
      h
    case 1n+p:
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{3n}}, T.V{1n}}],
        [T, f, Nat.mul(1n+p, u), Nat.mul(5n, u)], (h, (b, Unit{})), {==})

# No step while m isn't 0.
def rested(+T: Nat, +p: Nat, +u: Nat, +f: Nat, +S: Nat, +b: T.Le(1n+Nat.mul(5n, u), f), +h: Rest(T, 1n+p, u, f), +s: T.Le(S, Nat.add(T, u))) ->
    T.Le(1n+S, f):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}},
    [T.Claim{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}, T.V{5n}}, T.Claim{T.Plus{T.K{1n}, T.V{5n}}, T.V{1n}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [S, f, T, u, Nat.mul(p, u), Nat.mul(5n, u)], (h, (b, (s, Unit{}))), {==})

def rest_on(+T: Nat, p: Nat, +u: Nat, +f: Nat, +S: Nat, +b: T.Le(1n+Nat.mul(5n, u), f), +h: Rest(T, 1n+p, u, f), +s: T.Le(S, Nat.add(T, u))) ->
    Rest(S, p, u, f):
  match p:
    case 0n:
      A.le_trans(S, 1n+S, f, A.le_succ(S), rested(T, 0n, u, f, S, b, h, s))
    case 1n+q:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}},
        [T.Claim{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}],
        [S, Nat.mul(1n+q, u), Nat.mul(5n, u), T, u], (h, (s, Unit{})), {==})

# A move leaves at most one visit's worth on the timer.
def rest_new(+T: Nat, +u: Nat, +f: Nat, +S: Nat, +h: T.Le(T, f), +s: T.Le(Nat.add(S, f), Nat.add(T, u))) -> Rest(S, 4n, u, f):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Times{5n, T.V{1n}}},
    [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{2n}, T.V{1n}}}], [S, u, T, f], (h, (s, Unit{})), {==})

# ---- Which item comes how soon ----

# How many steps may take another item before i, after `last` was taken. three: silicon can go too.
def away(three: Bool, last: M.Item, i: M.Item) -> Nat:
  match three last i:
    case True{} +l +j:
      U.wait(l, j)
    case False{} M.Sand{} M.Sand{}:
      1n
    case False{} M.Coal{} M.Coal{}:
      1n
    case False{} M.Silicon{} M.Coal{}:
      1n
    case False{} _ _:
      0n

def top(three: Bool) -> Nat:
  match three:
    case True{}:
      2n
    case False{}:
      1n

def away_top(three: Bool, last: M.Item, i: M.Item) -> T.Le(away(three, last, i), top(three)):
  match three last i:
    case True{} M.Sand{} M.Sand{}:
      {==}
    case True{} M.Sand{} M.Coal{}:
      {==}
    case True{} M.Sand{} M.Silicon{}:
      {==}
    case True{} M.Coal{} M.Sand{}:
      {==}
    case True{} M.Coal{} M.Coal{}:
      {==}
    case True{} M.Coal{} M.Silicon{}:
      {==}
    case True{} M.Silicon{} M.Sand{}:
      {==}
    case True{} M.Silicon{} M.Coal{}:
      {==}
    case True{} M.Silicon{} M.Silicon{}:
      {==}
    case False{} M.Sand{} M.Sand{}:
      {==}
    case False{} M.Sand{} M.Coal{}:
      {==}
    case False{} M.Sand{} M.Silicon{}:
      {==}
    case False{} M.Coal{} M.Sand{}:
      {==}
    case False{} M.Coal{} M.Coal{}:
      {==}
    case False{} M.Coal{} M.Silicon{}:
      {==}
    case False{} M.Silicon{} M.Sand{}:
      {==}
    case False{} M.Silicon{} M.Coal{}:
      {==}
    case False{} M.Silicon{} M.Silicon{}:
      {==}

def is_silicon(i: M.Item) -> Bool:
  match i:
    case M.Silicon{}:
      True{}
    case _:
      False{}

# With two items to go round neither is silicon.
def Fits(three: Bool, +c: M.Item) -> Data:
  match three:
    case True{}:
      Unit
    case False{}:
      M.No(is_silicon(c))

# What a step takes is i, or brings i nearer.
def nearer_two(last: M.Item, c: M.Item, i: M.Item, +fc: M.No(is_silicon(c)), +fi: M.No(is_silicon(i)), h: T.Le(1n+U.wait(c, i), U.wait(last, i))) ->
    {c == i : M.Item} | T.Le(1n+away(False{}, c, i), away(False{}, last, i)):
  match last c i:
    case M.Sand{} M.Sand{} M.Sand{}:
      Inl{{==}}
    case M.Sand{} M.Sand{} M.Coal{}:
      Empty.absurd({M.Sand{} == M.Coal{} : M.Item} | T.Le(1n, 0n), M.clash(h))
    case M.Sand{} M.Coal{} M.Sand{}:
      Inr{{==}}
    case M.Sand{} M.Coal{} M.Coal{}:
      Inl{{==}}
    case M.Coal{} M.Sand{} M.Sand{}:
      Inl{{==}}
    case M.Coal{} M.Sand{} M.Coal{}:
      Inr{{==}}
    case M.Coal{} M.Coal{} M.Sand{}:
      Empty.absurd({M.Coal{} == M.Sand{} : M.Item} | T.Le(1n, 0n), M.clash(h))
    case M.Coal{} M.Coal{} M.Coal{}:
      Inl{{==}}
    case M.Silicon{} M.Sand{} M.Sand{}:
      Inl{{==}}
    case M.Silicon{} M.Sand{} M.Coal{}:
      Inr{{==}}
    case M.Silicon{} M.Coal{} M.Sand{}:
      Empty.absurd({M.Coal{} == M.Sand{} : M.Item} | T.Le(1n, 0n), M.clash(h))
    case M.Silicon{} M.Coal{} M.Coal{}:
      Inl{{==}}
    case +l M.Silicon{} +j:
      Empty.absurd({M.Silicon{} == j : M.Item} | T.Le(1n+away(False{}, M.Silicon{}, j), away(False{}, l, j)), A.true_false(fc))
    case +l +d M.Silicon{}:
      Empty.absurd({d == M.Silicon{} : M.Item} | T.Le(1n+away(False{}, d, M.Silicon{}), away(False{}, l, M.Silicon{})), A.true_false(fi))

def nearer(three: Bool, +last: M.Item, +c: M.Item, +i: M.Item, +fc: Fits(three, c), +fi: Fits(three, i), h: U.Nearer(last, c, i)) ->
    {c == i : M.Item} | T.Le(1n+away(three, c, i), away(three, last, i)):
  match three:
    case True{}:
      h
    case False{}:
      match h:
        case Inl{q}:
          Inl{q}
        case Inr{+n}:
          nearer_two(last, c, i, fc, fi, n)

# ---- One visit of the unloader ----

def timer_out(m: B.Moved) -> U32:
  match m:
    case B.Moved{B.Lift{timer, last, ps}, w}:
      timer
    case _:
      0

def last_out(m: B.Moved) -> M.Item:
  match m:
    case B.Moved{B.Lift{timer, last, ps}, w}:
      last
    case _:
      M.Sand{}

# What a step leaves on the timer: no more than full, and no less than what is over.
def Low(+S: U32, +timer: U32, +unit: U32, +full: U32) -> Data:
  M.Both(T.Le(T.val(S), T.val(full)), T.Le(Nat.add(T.val(timer), T.val(unit)), Nat.add(T.val(S), T.val(full))))

# The timer and the speeds are small numbers.
def Small(+timer: U32, +unit: U32, +full: U32) -> Data:
  M.Both(M.No(T.tall32(full)), M.Both(T.Le(T.val(timer), T.val(full)), T.Le(T.val(unit), T.val(full))))

def small_of(+a: U32, +full: U32, +t: M.No(T.tall32(full)), +h: T.Le(T.val(a), T.val(full))) -> M.No(T.tall32(a)):
  T.small(a, full, T.val_le(a, full, h), t)

def small_full(+timer: U32, +unit: U32, +full: U32, h: Small(timer, unit, full)) -> M.No(T.tall32(full)):
  (t, r) = h
  t

def small_timer(+timer: U32, +unit: U32, +full: U32, h: Small(timer, unit, full)) -> T.Le(T.val(timer), T.val(full)):
  (t, r) = h
  (a, b) = r
  a

def small_unit(+timer: U32, +unit: U32, +full: U32, h: Small(timer, unit, full)) -> T.Le(T.val(unit), T.val(full)):
  (t, r) = h
  (a, b) = r
  b

def sum_most(+timer: U32, +unit: U32, +full: U32, +h: Small(timer, unit, full)) ->
    T.Le(T.val((timer + unit : U32)), Nat.add(T.val(timer), T.val(unit))):
  T.add_most(timer, unit, small_of(timer, full, small_full(timer, unit, full, h), small_timer(timer, unit, full, h)),
    small_of(unit, full, small_full(timer, unit, full, h), small_unit(timer, unit, full, h)))

def sum_least(+timer: U32, +unit: U32, +full: U32, +h: Small(timer, unit, full)) ->
    T.Le(Nat.add(T.val(timer), T.val(unit)), T.val((timer + unit : U32))):
  T.add_least(timer, unit, small_of(timer, full, small_full(timer, unit, full, h), small_timer(timer, unit, full, h)),
    small_of(unit, full, small_full(timer, unit, full, h), small_unit(timer, unit, full, h)))

def pick_least(b: Bool, +x: U32, +y: U32, +f: Nat, +hx: T.Le(f, T.val(x)), +hy: T.Le(f, T.val(y))) -> T.Le(f, T.val(M.pick(b, x, y))):
  match b:
    case True{}:
      hx
    case False{}:
      hy

def pick_most(b: Bool, +now: U32, +full: U32, +q: {U32.is_lt(full, now) == b : Bool}) -> T.Le(T.val(M.pick(b, full, now)), T.val(full)):
  match b:
    case True{}:
      A.le_refl(T.val(full))
    case False{}:
      T.nlt_val(full, now, q)

# The timer stays full.
def low_full(+timer: U32, +unit: U32, +full: U32, +h: Small(timer, unit, full), +g: M.No(U32.is_lt((timer + unit : U32), full))) ->
    Low(M.lower((timer + unit : U32), full), timer, unit, full):
  (pick_most(U32.is_lt(full, (timer + unit : U32)), (timer + unit : U32), full, {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.V{3n}, T.V{2n}}],
      [T.val(timer), T.val(unit), T.val(M.lower((timer + unit : U32), full)), T.val(full)],
      (small_timer(timer, unit, full, h), (small_unit(timer, unit, full, h),
        (pick_least(U32.is_lt(full, (timer + unit : U32)), full, (timer + unit : U32), T.val(full), A.le_refl(T.val(full)),
          T.nlt_val((timer + unit : U32), full, g)), Unit{}))), {==}))

# A move takes a full count off the timer.
def over_most(+timer: U32, +unit: U32, +full: U32, +h: Small(timer, unit, full), +g: M.No(U32.is_lt((timer + unit : U32), full))) ->
    T.Le(Nat.add(T.val(((timer + unit : U32) - full : U32)), T.val(full)), Nat.add(T.val(timer), T.val(unit))):
  A.le_trans(Nat.add(T.val(((timer + unit : U32) - full : U32)), T.val(full)), T.val((timer + unit : U32)), Nat.add(T.val(timer), T.val(unit)),
    T.sub_val((timer + unit : U32), full, T.nlt_val((timer + unit : U32), full, g)), sum_most(timer, unit, full, h))

def low_over(+timer: U32, +unit: U32, +full: U32, +h: Small(timer, unit, full), +g: M.No(U32.is_lt((timer + unit : U32), full))) ->
    Low(((timer + unit : U32) - full : U32), timer, unit, full):
  (T.lin(T.Claim{T.V{2n}, T.V{3n}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}],
      [T.val(timer), T.val(unit), T.val(((timer + unit : U32) - full : U32)), T.val(full)],
      (small_timer(timer, unit, full, h), (small_unit(timer, unit, full, h), (over_most(timer, unit, full, h, g), Unit{}))), {==}),
    A.le_trans(Nat.add(T.val(timer), T.val(unit)), T.val((timer + unit : U32)), Nat.add(T.val(((timer + unit : U32) - full : U32)), T.val(full)),
      sum_least(timer, unit, full, h), T.sub_keeps((timer + unit : U32), full)))

# ---- The clock over one visit ----

# After a visit the timer isn't over full, and either the clock went down by one, or this was a turn for i and it starts again at n.
def Turn(+three: Bool, +i: M.Item, +n: Nat, +unit: U32, +full: U32, +timer: U32, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>,
  +me: Nat, +out: B.Moved) -> Type:
  M.No(U32.is_lt((timer + unit : U32), full)) & (({last_out(out) == i : M.Item} | M.No(U.can(ps, parts, cells, me, i))) &
    Due(T.val(timer_out(out)), away(three, last_out(out), i), n, T.val(unit), T.val(full)))

def Ticked(+three: Bool, +i: M.Item, +k: Nat, +n: Nat, +unit: U32, +full: U32, +timer: U32, +ps: +List<B.Partner>, +parts: +List<B.Part>,
  +cells: +List<B.Cell>, +me: Nat, +out: B.Moved) -> Type:
  T.Le(T.val(timer_out(out)), T.val(full)) &
    (Due(T.val(timer_out(out)), away(three, last_out(out), i), k, T.val(unit), T.val(full)) | Turn(three, i, n, unit, full, timer, ps, parts, cells, me, out))

# The step took c. Its timer is one of the two above.
def Took(+c: M.Item, +timer: U32, +unit: U32, +full: U32, +out: B.Moved) -> Data:
  M.Both({last_out(out) == c : M.Item}, Low(timer_out(out), timer, unit, full))

def took(+ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +c: M.Item, +w: B.Work, +timer: U32, +unit: U32, +full: U32, +out: B.Moved,
  +h: Small(timer, unit, full), +g: M.No(U32.is_lt((timer + unit : U32), full)), p: U.Pulled(ps, parts, t, me, c, w, (timer + unit : U32), full, out)) ->
    Took(c, timer, unit, full, out):
  (+x, r1) = p
  (+y, r2) = r1
  (+qs, r3) = r2
  (o, r4) = r3
  (e, r5) = r4
  (f, r6) = r5
  (kin, r7) = r6
  match r7:
    case Inl{kept}:
      (a, r8) = kept
      (b, q) = r8
      %Equal.sym(B.Moved, out, B.Moved{B.Lift{M.lower((timer + unit : U32), full), c, qs}, w}, q) : Took(c, timer, unit, full, _)
      ({==}, low_full(timer, unit, full, h, g))
    case Inr{went}:
      (+v, r8) = went
      (land, q) = r8
      %Equal.sym(B.Moved, out, B.Moved{B.Lift{((timer + unit : U32) - full : U32), c, qs},
        B.stored(B.less_one(B.cell_at(B.cells_of(v), Some{U.partner_to(y)}), c), False{}, Some{U.partner_to(y)}, v)}, q) : Took(c, timer, unit, full, _)
      ({==}, low_over(timer, unit, full, h, g))

# With two items to go round, silicon can't be moved.
def Goes(three: Bool, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) -> Data:
  match three:
    case True{}:
      Unit
    case False{}:
      M.No(U.can(ps, parts, cells, me, M.Silicon{}))

def fits_two(c: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +e: M.Yes(U.can(ps, parts, cells, me, c)),
  +s: M.No(U.can(ps, parts, cells, me, M.Silicon{}))) -> M.No(is_silicon(c)):
  match c:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      Empty.absurd(M.No(True{}), U.yes_no(U.can(ps, parts, cells, me, M.Silicon{}), e, s))

def fits(three: Bool, +c: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat,
  +e: M.Yes(U.can(ps, parts, cells, me, c)), +s: Goes(three, ps, parts, cells, me)) -> Fits(three, c):
  match three:
    case True{}:
      Unit{}
    case False{}:
      fits_two(c, ps, parts, cells, me, e, s)

def item_of(m: Maybe<&2, B.Chosen>) -> M.Item:
  match m:
    case None{}:
      M.Sand{}
    case Some{B.Chosen{item, ss}}:
      item

def is_some(m: Maybe<&2, B.Chosen>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{c}:
      True{}

# Two names for what was chosen are the same item.
def same_item(+got: Maybe<&2, B.Chosen>, +c: M.Item, +d: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat,
  +p: {got == U.picked(ps, parts, cells, me, c) : Maybe<&2, B.Chosen>}, +q: {got == U.picked(ps, parts, cells, me, d) : Maybe<&2, B.Chosen>}) -> {d == c : M.Item}:
  %p : {d == item_of(_) : M.Item}
  %Equal.sym(Maybe<&2, B.Chosen>, got, U.picked(ps, parts, cells, me, d), q) : {d == item_of(_) : M.Item}
  {==}

def none_not(+got: Maybe<&2, B.Chosen>, +c: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat,
  +p: {got == U.picked(ps, parts, cells, me, c) : Maybe<&2, B.Chosen>}, +q: {got == None{} : Maybe<&2, B.Chosen>}) -> Empty:
  M.clash((%q : M.Yes(is_some(_))
    (%Equal.sym(Maybe<&2, B.Chosen>, got, U.picked(ps, parts, cells, me, c), p) : M.Yes(is_some(_))
      {==})))

def can_chosen(+got: Maybe<&2, B.Chosen>, +c: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat,
  +p: {got == U.picked(ps, parts, cells, me, c) : Maybe<&2, B.Chosen>}, h: U.Picks(ps, parts, cells, me, got)) -> M.Yes(U.can(ps, parts, cells, me, c)):
  match h:
    case Inl{+q}:
      Empty.absurd(M.Yes(U.can(ps, parts, cells, me, c)), none_not(got, c, ps, parts, cells, me, p, q))
    case Inr{r}:
      (+d, s) = r
      (+q, e) = s
      %same_item(got, c, d, ps, parts, cells, me, p, q) : M.Yes(U.can(ps, parts, cells, me, _))
      e

def near_as(three: Bool, +last: M.Item, +c: M.Item, +d: M.Item, +i: M.Item, +q: {d == c : M.Item}, n: U.Nearer(last, d, i)) -> U.Nearer(last, c, i):
  %q : U.Nearer(last, _, i)
  n

# While i can be moved, what is chosen is i or brings i nearer.
def chosen_near(+three: Bool, +last: M.Item, +i: M.Item, +c: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat,
  +p: {B.choose(None{}, last, ps, parts, cells, me) == U.picked(ps, parts, cells, me, c) : Maybe<&2, B.Chosen>},
  +e: M.Yes(U.can(ps, parts, cells, me, i)), +s: Goes(three, ps, parts, cells, me),
  h: U.Served(last, i, ps, parts, cells, me, B.choose(None{}, last, ps, parts, cells, me))) ->
    {c == i : M.Item} | T.Le(1n+away(three, c, i), away(three, last, i)):
  (+d, r) = h
  (+q, n) = r
  nearer(three, last, c, i, fits(three, c, ps, parts, cells, me, can_chosen(B.choose(None{}, last, ps, parts, cells, me), c, ps, parts, cells, me, p,
      U.choose_is(None{}, last, ps, parts, cells, me)), s), fits(three, i, ps, parts, cells, me, e, s),
    near_as(three, last, c, d, i, same_item(B.choose(None{}, last, ps, parts, cells, me), c, d, ps, parts, cells, me, p, q), n))

# The clock before a visit, and the numbers it needs. u and f are what a visit adds and a full timer.
def Clock(+three: Bool, +last: M.Item, +i: M.Item, +k: Nat, +n: Nat, +unit: U32, +full: U32, +timer: U32) -> Data:
  M.Both(Small(timer, unit, full), M.Both(Due(T.val(timer), away(three, last, i), 1n+k, T.val(unit), T.val(full)),
    T.Le(Nat.mul(1n+top(three), T.val(full)), Nat.mul(n, T.val(unit)))))

def c_small(+three: Bool, +last: M.Item, +i: M.Item, +k: Nat, +n: Nat, +unit: U32, +full: U32, +timer: U32, c: Clock(three, last, i, k, n, unit, full, timer)) ->
    Small(timer, unit, full):
  (a, b) = c
  a

def c_due(+three: Bool, +last: M.Item, +i: M.Item, +k: Nat, +n: Nat, +unit: U32, +full: U32, +timer: U32, c: Clock(three, last, i, k, n, unit, full, timer)) ->
    Due(T.val(timer), away(three, last, i), 1n+k, T.val(unit), T.val(full)):
  (a, b) = c
  (d, e) = b
  d

def c_round(+three: Bool, +last: M.Item, +i: M.Item, +k: Nat, +n: Nat, +unit: U32, +full: U32, +timer: U32, c: Clock(three, last, i, k, n, unit, full, timer)) ->
    T.Le(Nat.mul(1n+top(three), T.val(full)), Nat.mul(n, T.val(unit))):
  (a, b) = c
  (d, e) = b
  e

def new_clock(+three: Bool, +last: M.Item, +i: M.Item, +k: Nat, +n: Nat, +unit: U32, +full: U32, +timer: U32, +c: Clock(three, last, i, k, n, unit, full, timer),
  +S: Nat, +l: M.Item) -> Due(S, away(three, l, i), n, T.val(unit), T.val(full)):
  due_new(S, away(three, l, i), top(three), n, T.val(unit), T.val(full), away_top(three, l, i), c_round(three, last, i, k, n, unit, full, timer, c))

# i can't be moved at this step.
def tick_idle(+three: Bool, +last: M.Item, +i: M.Item, +k: Nat, +n: Nat, +unit: U32, +full: U32, +timer: U32, +ps: +List<B.Partner>, +parts: +List<B.Part>,
  +cells: +List<B.Cell>, +me: Nat, +out: B.Moved, +c: Clock(three, last, i, k, n, unit, full, timer), +g: M.No(U32.is_lt((timer + unit : U32), full)),
  +no: M.No(U.can(ps, parts, cells, me, i)), +l: Low(timer_out(out), timer, unit, full)) -> Ticked(three, i, k, n, unit, full, timer, ps, parts, cells, me, out):
  (M.fst(T.Le(T.val(timer_out(out)), T.val(full)), T.Le(Nat.add(T.val(timer), T.val(unit)), Nat.add(T.val(timer_out(out)), T.val(full))), l),
    Inr{(g, (Inr{no}, new_clock(three, last, i, k, n, unit, full, timer, c, T.val(timer_out(out)), last_out(out))))})

# The step takes c while i can be moved.
def tick_took(+three: Bool, +last: M.Item, +i: M.Item, +k: Nat, +n: Nat, +unit: U32, +full: U32, +timer: U32, +ps: +List<B.Partner>, +parts: +List<B.Part>,
  +cells: +List<B.Cell>, +me: Nat, +out: B.Moved, +c: Clock(three, last, i, k, n, unit, full, timer), +g: M.No(U32.is_lt((timer + unit : U32), full)),
  +d: M.Item, +q: {last_out(out) == d : M.Item}, +l: Low(timer_out(out), timer, unit, full),
  h: {d == i : M.Item} | T.Le(1n+away(three, d, i), away(three, last, i))) -> Ticked(three, i, k, n, unit, full, timer, ps, parts, cells, me, out):
  match h:
    case Inl{+e}:
      (M.fst(T.Le(T.val(timer_out(out)), T.val(full)), T.Le(Nat.add(T.val(timer), T.val(unit)), Nat.add(T.val(timer_out(out)), T.val(full))), l),
        Inr{(g, (Inl{Equal.trans(M.Item, last_out(out), d, i, q, e)}, new_clock(three, last, i, k, n, unit, full, timer, c, T.val(timer_out(out)), last_out(out))))})
    case Inr{+s}:
      (M.fst(T.Le(T.val(timer_out(out)), T.val(full)), T.Le(Nat.add(T.val(timer), T.val(unit)), Nat.add(T.val(timer_out(out)), T.val(full))), l),
        Inl{(%Equal.sym(M.Item, last_out(out), d, q) : Due(T.val(timer_out(out)), away(three, _, i), k, T.val(unit), T.val(full))
          due_step(T.val(timer), away(three, last, i), away(three, d, i), k, T.val(unit), T.val(full), T.val(timer_out(out)),
            c_due(three, last, i, k, n, unit, full, timer, c), s,
            M.snd(T.Le(T.val(timer_out(out)), T.val(full)), T.Le(Nat.add(T.val(timer), T.val(unit)), Nat.add(T.val(timer_out(out)), T.val(full))), l)))})

def served_not(+last: M.Item, +i: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +got: Maybe<&2, B.Chosen>,
  +q: {got == None{} : Maybe<&2, B.Chosen>}, h: U.Served(last, i, ps, parts, cells, me, got)) -> Empty:
  (+d, r) = h
  (+p, m) = r
  none_not(got, d, ps, parts, cells, me, p, q)

# The step, by whether i can be moved.
def tick_step(yes: Bool, +three: Bool, +last: M.Item, +i: M.Item, +k: Nat, +n: Nat, +unit: U32, +full: U32, +timer: U32, +ps: +List<B.Partner>,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +out: B.Moved, +c: Clock(three, last, i, k, n, unit, full, timer),
  +g: M.No(U32.is_lt((timer + unit : U32), full)), +s: Goes(three, ps, parts, B.cells_of(w), me),
  +y: {U.can(ps, parts, B.cells_of(w), me, i) == yes : Bool}, a: U.Acted(None{}, (timer + unit : U32), full, last, ps, parts, t, me, w, out)) ->
    Ticked(three, i, k, n, unit, full, timer, ps, parts, B.cells_of(w), me, out):
  match yes a:
    case False{} Inl{r}:
      (q, o) = r
      tick_idle(three, last, i, k, n, unit, full, timer, ps, parts, B.cells_of(w), me, out, c, g, y,
        (%Equal.sym(B.Moved, out, B.Moved{B.Lift{M.lower((timer + unit : U32), full), last, ps}, w}, o) : Low(timer_out(_), timer, unit, full)
          low_full(timer, unit, full, c_small(three, last, i, k, n, unit, full, timer, c), g)))
    case False{} Inr{r}:
      (+d, r1) = r
      (q, p) = r1
      tick_idle(three, last, i, k, n, unit, full, timer, ps, parts, B.cells_of(w), me, out, c, g, y,
        M.snd({last_out(out) == d : M.Item}, Low(timer_out(out), timer, unit, full),
          took(ps, parts, t, me, d, w, timer, unit, full, out, c_small(three, last, i, k, n, unit, full, timer, c), g, p)))
    case True{} Inl{r}:
      (+q, o) = r
      Empty.absurd(Ticked(three, i, k, n, unit, full, timer, ps, parts, B.cells_of(w), me, out),
        served_not(last, i, ps, parts, B.cells_of(w), me, B.choose(None{}, last, ps, parts, B.cells_of(w), me), q,
          U.turn_comes(last, i, ps, parts, B.cells_of(w), me, y)))
    case True{} Inr{r}:
      (+d, r1) = r
      (+q, p) = r1
      +z = {took(ps, parts, t, me, d, w, timer, unit, full, out, c_small(three, last, i, k, n, unit, full, timer, c), g, p) : Took(d, timer, unit, full, out)}
      tick_took(three, last, i, k, n, unit, full, timer, ps, parts, B.cells_of(w), me, out, c, g, d,
        M.fst({last_out(out) == d : M.Item}, Low(timer_out(out), timer, unit, full), z),
        M.snd({last_out(out) == d : M.Item}, Low(timer_out(out), timer, unit, full), z),
        chosen_near(three, last, i, d, ps, parts, B.cells_of(w), me, q, y, s, U.turn_comes(last, i, ps, parts, B.cells_of(w), me, y)))

def tick_of(+three: Bool, +last: M.Item, +i: M.Item, +k: Nat, +n: Nat, +unit: U32, +full: U32, +timer: U32, +ps: +List<B.Partner>,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +out: B.Moved, +c: Clock(three, last, i, k, n, unit, full, timer),
  +s: Goes(three, ps, parts, B.cells_of(w), me), +two: M.No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n)),
  h: U.Lifted(None{}, unit, full, timer, last, ps, parts, t, me, w, out)) ->
    Ticked(three, i, k, n, unit, full, timer, ps, parts, B.cells_of(w), me, out):
  match h:
    case Inl{r}:
      (+few, o) = r
      Empty.absurd(Ticked(three, i, k, n, unit, full, timer, ps, parts, B.cells_of(w), me, out),
        U.yes_no(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), few, two))
    case Inr{r}:
      match r:
        case Inl{r1}:
          (+e, o) = r1
          %Equal.sym(B.Moved, out, B.Moved{B.Lift{(timer + unit : U32), last, ps}, w}, o) :
            Ticked(three, i, k, n, unit, full, timer, ps, parts, B.cells_of(w), me, _)
          (T.le_val((timer + unit : U32), full, T.lt_le((timer + unit : U32), full, e)),
            Inl{due_on(T.val(timer), away(three, last, i), k, T.val(unit), T.val(full), T.val((timer + unit : U32)),
              c_due(three, last, i, k, n, unit, full, timer, c), sum_least(timer, unit, full, c_small(three, last, i, k, n, unit, full, timer, c)))})
        case Inr{r1}:
          (+g, a) = r1
          tick_step(U.can(ps, parts, B.cells_of(w), me, i), three, last, i, k, n, unit, full, timer, ps, parts, t, me, w, out, c, g, s, {==}, a)

# One visit of an unset unloader: with 1n+k visits left before it, k are left after it, unless it was a turn for i; then n are.
law ticks:
  for +three: Bool
  for +last: M.Item
  for +i: M.Item
  for +k: Nat
  for +n: Nat
  for +unit: U32
  for +full: U32
  for +timer: U32
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +me: Nat
  for +w: B.Work
  for +v: V.Valves(parts, B.cells_of(w))
  for +c: Clock(three, last, i, k, n, unit, full, timer)
  for +s: Goes(three, ps, parts, B.cells_of(w), me)
  for +two: M.No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n))
  Ticked(three, i, k, n, unit, full, timer, ps, parts, B.cells_of(w), me, B.lifter(None{}, unit, full, timer, last, ps, parts, t, me, w))

def ticks(three, last, i, k, n, unit, full, timer, ps, parts, t, me, w, v, c, s, two):
  tick_of(three, last, i, k, n, unit, full, timer, ps, parts, t, me, w, B.lifter(None{}, unit, full, timer, last, ps, parts, t, me, w), c, s, two,
    U.lifter_is(None{}, unit, full, timer, last, ps, parts, t, me, w, v))

# No visits left means that a step is due: while the timer isn't full, k is above 0.
law left:
  for +three: Bool
  for +last: M.Item
  for +i: M.Item
  for +k: Nat
  for +unit: U32
  for +full: U32
  for +timer: U32
  for +d: Due(T.val(timer), away(three, last, i), k, T.val(unit), T.val(full))
  for +r: T.Le(1n+T.val(timer), T.val(full))
  T.Le(1n, k)

def left(three, last, i, k, unit, full, timer, d, r):
  due_left(T.val(timer), away(three, last, i), k, T.val(unit), T.val(full), d, r)

# ---- The rest after a move ----

# While 1n+p visits of rest are left, a visit only winds the timer.
def Still(+unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +w: B.Work, +p: Nat, +out: B.Moved) -> Type:
  {out == B.Moved{B.Lift{(timer + unit : U32), last, ps}, w} : B.Moved} & Rest(T.val((timer + unit : U32)), p, T.val(unit), T.val(full))

def no_step(+unit: U32, +full: U32, +timer: U32, +p: Nat, +h: Small(timer, unit, full), +b: T.Le(1n+Nat.mul(5n, T.val(unit)), T.val(full)),
  +r: Rest(T.val(timer), 1n+p, T.val(unit), T.val(full)), +g: M.No(U32.is_lt((timer + unit : U32), full))) -> Empty:
  U.never_less(T.val(full), A.le_trans(1n+T.val(full), 1n+T.val((timer + unit : U32)), T.val(full), T.nlt_val((timer + unit : U32), full, g),
    rested(T.val(timer), p, T.val(unit), T.val(full), T.val((timer + unit : U32)), b, r, sum_most(timer, unit, full, h))))

def still_of(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick,
  +me: Nat, +w: B.Work, +p: Nat, +out: B.Moved, +h: Small(timer, unit, full), +b: T.Le(1n+Nat.mul(5n, T.val(unit)), T.val(full)),
  +r: Rest(T.val(timer), 1n+p, T.val(unit), T.val(full)), +two: M.No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n)),
  l: U.Lifted(set, unit, full, timer, last, ps, parts, t, me, w, out)) -> Still(unit, full, timer, last, ps, w, p, out):
  match l:
    case Inl{x}:
      (+few, o) = x
      Empty.absurd(Still(unit, full, timer, last, ps, w, p, out), U.yes_no(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), few, two))
    case Inr{x}:
      match x:
        case Inl{y}:
          (e, o) = y
          (o, rest_on(T.val(timer), p, T.val(unit), T.val(full), T.val((timer + unit : U32)), b, r, sum_most(timer, unit, full, h)))
        case Inr{y}:
          (+g, a) = y
          Empty.absurd(Still(unit, full, timer, last, ps, w, p, out), no_step(unit, full, timer, p, h, b, r, g))

law rests:
  for +set: Maybe<&2, M.Item>
  for +unit: U32
  for +full: U32
  for +timer: U32
  for +last: M.Item
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +me: Nat
  for +w: B.Work
  for +p: Nat
  for +v: V.Valves(parts, B.cells_of(w))
  for +h: Small(timer, unit, full)
  for +b: T.Le(1n+Nat.mul(5n, T.val(unit)), T.val(full))
  for +r: Rest(T.val(timer), 1n+p, T.val(unit), T.val(full))
  for +two: M.No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n))
  Still(unit, full, timer, last, ps, w, p, B.lifter(set, unit, full, timer, last, ps, parts, t, me, w))

def rests(set, unit, full, timer, last, ps, parts, t, me, w, p, v, h, b, r, two):
  still_of(set, unit, full, timer, last, ps, parts, t, me, w, p, B.lifter(set, unit, full, timer, last, ps, parts, t, me, w), h, b, r, two,
    U.lifter_is(set, unit, full, timer, last, ps, parts, t, me, w, v))

# What a move leaves on the timer gives four visits of rest.
law rest_after:
  for +unit: U32
  for +full: U32
  for +timer: U32
  for +h: Small(timer, unit, full)
  for +g: M.No(U32.is_lt((timer + unit : U32), full))
  Rest(T.val(((timer + unit : U32) - full : U32)), 4n, T.val(unit), T.val(full))

def rest_after(unit, full, timer, h, g):
  rest_new(T.val(timer), T.val(unit), T.val(full), T.val(((timer + unit : U32) - full : U32)), small_timer(timer, unit, full, h),
    over_most(timer, unit, full, h, g))

# ---- The speeds of the game ----

# x is at most k times unit.
def Up(+x: U32, +k: Nat, +unit: U32) -> Data:
  T.Le(T.val(x), Nat.mul(k, T.val(unit)))

def up_add(+x: U32, +y: U32, +k: Nat, +j: Nat, +unit: U32, +tx: M.No(T.tall32(x)), +ty: M.No(T.tall32(y)), +hx: Up(x, k, unit), +hy: Up(y, j, unit)) ->
    Up((x + y : U32), Nat.add(k, j), unit):
  %Equal.sym(Nat, Nat.mul(Nat.add(k, j), T.val(unit)), Nat.add(Nat.mul(k, T.val(unit)), Nat.mul(j, T.val(unit))), A.add_mul(k, j, T.val(unit))) :
    T.Le(T.val((x + y : U32)), _)
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.V{4n}, T.V{2n}}],
    [T.val((x + y : U32)), Nat.mul(k, T.val(unit)), Nat.mul(j, T.val(unit)), T.val(x), T.val(y)], (T.add_most(x, y, tx, ty), (hx, (hy, Unit{}))), {==})

# At least k times unit is x.
def Down(+x: U32, +k: Nat, +unit: U32) -> Data:
  T.Le(Nat.mul(k, T.val(unit)), T.val(x))

def down_add(+x: U32, +y: U32, +k: Nat, +j: Nat, +unit: U32, +tx: M.No(T.tall32(x)), +ty: M.No(T.tall32(y)), +hx: Down(x, k, unit), +hy: Down(y, j, unit)) ->
    Down((x + y : U32), Nat.add(k, j), unit):
  %Equal.sym(Nat, Nat.mul(Nat.add(k, j), T.val(unit)), Nat.add(Nat.mul(k, T.val(unit)), Nat.mul(j, T.val(unit))), A.add_mul(k, j, T.val(unit))) :
    T.Le(_, T.val((x + y : U32)))
  T.lin(T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}},
    [T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{0n}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{4n}}],
    [T.val((x + y : U32)), Nat.mul(k, T.val(unit)), Nat.mul(j, T.val(unit)), T.val(x), T.val(y)], (T.add_least(x, y, tx, ty), (hx, (hy, Unit{}))), {==})

def up_one(+u: U32) -> Up(u, 1n, u):
  %Equal.sym(Nat, Nat.mul(1n, T.val(u)), T.val(u), A.one_mul(T.val(u))) : T.Le(T.val(u), _)
  A.le_refl(T.val(u))

def down_one(+u: U32) -> Down(u, 1n, u):
  %Equal.sym(Nat, Nat.mul(1n, T.val(u)), T.val(u), A.one_mul(T.val(u))) : T.Le(_, T.val(u))
  A.le_refl(T.val(u))

def two(+u: U32) -> U32:
  (u + u : U32)

# Eight times the speed is still a small number.
def Short(+u: U32) -> Data:
  M.Both(M.No(T.tall32(u)), M.Both(M.No(T.tall32(two(u))), M.Both(M.No(T.tall32(two(two(u)))), M.No(T.tall32(two(two(two(u))))))))

def short_one(+u: U32, s: Short(u)) -> M.No(T.tall32(u)):
  (a, r) = s
  a

def short_two(+u: U32, s: Short(u)) -> M.No(T.tall32(two(u))):
  (a, r) = s
  (b, r1) = r
  b

def short_four(+u: U32, s: Short(u)) -> M.No(T.tall32(two(two(u)))):
  (a, r) = s
  (b, r1) = r
  (c, d) = r1
  c

def short_eight(+u: U32, s: Short(u)) -> M.No(T.tall32(two(two(two(u))))):
  (a, r) = s
  (b, r1) = r
  (c, d) = r1
  d

def up_two(+u: U32, +s: Short(u)) -> Up(two(u), 2n, u):
  up_add(u, u, 1n, 1n, u, short_one(u, s), short_one(u, s), up_one(u), up_one(u))

def up_four(+u: U32, +s: Short(u)) -> Up(two(two(u)), 4n, u):
  up_add(two(u), two(u), 2n, 2n, u, short_two(u, s), short_two(u, s), up_two(u, s), up_two(u, s))

def up_eight(+u: U32, +s: Short(u)) -> Up(two(two(two(u))), 8n, u):
  up_add(two(two(u)), two(two(u)), 4n, 4n, u, short_four(u, s), short_four(u, s), up_four(u, s), up_four(u, s))

# Three steps take at most 17 visits.
law round_three:
  for +unit: U32
  for +full: U32
  for +s: Short(unit)
  for +t: M.No(T.tall32(two(two(two(two(unit))))))
  for +a: M.No(T.tall32(full))
  for +b: M.No(T.tall32(two(full)))
  for +e: T.Below((two(full) + full : U32), (two(two(two(two(unit)))) + unit : U32))
  T.Le(Nat.mul(1n+top(True{}), T.val(full)), Nat.mul(17n, T.val(unit)))

def round_three(unit, full, s, t, a, b, e):
  A.le_trans(Nat.mul(3n, T.val(full)), T.val((two(full) + full : U32)), Nat.mul(17n, T.val(unit)),
    down_add(two(full), full, 2n, 1n, full, b, a, down_add(full, full, 1n, 1n, full, a, a, down_one(full), down_one(full)), down_one(full)),
    A.le_trans(T.val((two(full) + full : U32)), T.val((two(two(two(two(unit)))) + unit : U32)), Nat.mul(17n, T.val(unit)),
      T.le_val((two(full) + full : U32), (two(two(two(two(unit)))) + unit : U32), e),
      up_add(two(two(two(two(unit)))), unit, 16n, 1n, unit, t, short_one(unit, s),
        up_add(two(two(two(unit))), two(two(two(unit))), 8n, 8n, unit, short_eight(unit, s), short_eight(unit, s), up_eight(unit, s), up_eight(unit, s)),
        up_one(unit))))

# Two steps take at most 11.
law round_two:
  for +unit: U32
  for +full: U32
  for +s: Short(unit)
  for +t: M.No(T.tall32((two(two(two(unit))) + two(unit) : U32)))
  for +a: M.No(T.tall32(full))
  for +e: T.Below(two(full), ((two(two(two(unit))) + two(unit) : U32) + unit : U32))
  T.Le(Nat.mul(1n+top(False{}), T.val(full)), Nat.mul(11n, T.val(unit)))

def round_two(unit, full, s, t, a, e):
  A.le_trans(Nat.mul(2n, T.val(full)), T.val(two(full)), Nat.mul(11n, T.val(unit)),
    down_add(full, full, 1n, 1n, full, a, a, down_one(full), down_one(full)),
    A.le_trans(T.val(two(full)), T.val(((two(two(two(unit))) + two(unit) : U32) + unit : U32)), Nat.mul(11n, T.val(unit)),
      T.le_val(two(full), ((two(two(two(unit))) + two(unit) : U32) + unit : U32), e),
      up_add((two(two(two(unit))) + two(unit) : U32), unit, 10n, 1n, unit, t, short_one(unit, s),
        up_add(two(two(two(unit))), two(unit), 8n, 2n, unit, short_eight(unit, s), short_two(unit, s), up_eight(unit, s), up_two(unit, s)),
        up_one(unit))))

# Five visits don't fill the timer.
law round_rest:
  for +unit: U32
  for +full: U32
  for +s: Short(unit)
  for +e: T.Under((two(two(unit)) + unit : U32), full)
  T.Le(1n+Nat.mul(5n, T.val(unit)), T.val(full))

def round_rest(unit, full, s, e):
  A.le_trans(1n+Nat.mul(5n, T.val(unit)), 1n+T.val((two(two(unit)) + unit : U32)), T.val(full),
    down_add(two(two(unit)), unit, 4n, 1n, unit, short_four(unit, s), short_one(unit, s),
      down_add(two(unit), two(unit), 2n, 2n, unit, short_two(unit, s), short_two(unit, s),
        down_add(unit, unit, 1n, 1n, unit, short_one(unit, s), short_one(unit, s), down_one(unit), down_one(unit)),
        down_add(unit, unit, 1n, 1n, unit, short_one(unit, s), short_one(unit, s), down_one(unit), down_one(unit))),
      down_one(unit)),
    T.lt_val((two(two(unit)) + unit : U32), full, e))
