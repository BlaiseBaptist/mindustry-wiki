# An unloader's visit: its list keeps its members, and either it only waits,
# or it was due and then has to wait again.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Game.bend as Game
import ./Timing.bend as T
import ./LeakVisit.bend as V
import ./LeakStep.bend as S

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- The list ----

def lift_shuns(got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work, +x: Nat, +h: Yes(V.far(sorted, x))) ->
    Yes(S.shuns(Some{V.cell_of(B.lifted(got, from, to, item, sorted, now, full, w))}, x)):
  match got:
    case None{}:
      V.far_ranks(sorted, None{}, None{}, x, h)
    case Some{v}:
      V.far_ranks(sorted, Some{from}, Some{to}, x, h)

def moving_shuns(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +x: Nat, +h: Yes(V.far(sorted, x))) -> Yes(S.shuns(Some{V.cell_of(B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w))}, x)):
  match yes:
    case True{}:
      lift_shuns(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w, x, h)
    case False{}:
      V.far_ranks(sorted, None{}, None{}, x, h)

def move_shuns(a: Maybe<&2, B.Stat>, b: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +x: Nat, +h: Yes(V.far(sorted, x))) -> Yes(S.shuns(Some{V.cell_of(B.move(a, b, item, sorted, now, full, parts, t, me, w))}, x)):
  match a b:
    case None{} b:
      V.far_ranks(sorted, None{}, None{}, x, h)
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} None{}:
      V.far_ranks(sorted, None{}, None{}, x, h)
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_shuns(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, now, full, parts, t, me, w, x, h)

def act_shuns(c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +x: Nat, +s: Yes(V.strange(ps, x)),
  h: V.FarChosen(c, x)) -> Yes(S.shuns(Some{V.cell_of(B.act(c, now, full, last, ps, parts, t, me, w))}, x)):
  match c:
    case None{}:
      s
    case Some{B.Chosen{+item, +ss}}:
      +so = {B.sort(B.bump(ss), Nil{}) : +List<B.Stat>}
      move_shuns(B.first_taker(so), B.last_giver(so), item, so, now, full, parts, t, me, w, x, V.far_all(ss, x, h))

def lifting_shuns(few: Bool, wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +x: Nat, +s: Yes(V.strange(ps, x))) -> Yes(S.shuns(Some{V.cell_of(B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w))}, x)):
  match few wait:
    case True{} wait:
      s
    case False{} True{}:
      s
    case False{} False{}:
      act_shuns(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w, x, s, V.choose_far(set, last, ps, parts, B.cells_of(w), me, x, s))

# It stays an unloader's cell.
def lifted_lift(got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work) ->
    Yes(V.lifts(Some{V.cell_of(B.lifted(got, from, to, item, sorted, now, full, w))})):
  match got:
    case None{}:
      {==}
    case Some{v}:
      {==}

def moving_lift(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) ->
    Yes(V.lifts(Some{V.cell_of(B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w))})):
  match yes:
    case True{}:
      lifted_lift(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w)
    case False{}:
      {==}

def move_lift(a: Maybe<&2, B.Stat>, b: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) ->
    Yes(V.lifts(Some{V.cell_of(B.move(a, b, item, sorted, now, full, parts, t, me, w))})):
  match a b:
    case None{} b:
      {==}
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} None{}:
      {==}
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_lift(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, now, full, parts, t, me, w)

def act_lift(c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) ->
    Yes(V.lifts(Some{V.cell_of(B.act(c, now, full, last, ps, parts, t, me, w))})):
  match c:
    case None{}:
      {==}
    case Some{B.Chosen{+item, +ss}}:
      +so = {B.sort(B.bump(ss), Nil{}) : +List<B.Stat>}
      move_lift(B.first_taker(so), B.last_giver(so), item, so, now, full, parts, t, me, w)

def lifting_lift(few: Bool, wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) ->
    Yes(V.lifts(Some{V.cell_of(B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w))})):
  match few wait:
    case True{} wait:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      act_lift(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w)

# ---- The timer ----

def timer_of(c: Maybe<&2, B.Cell>) -> U32:
  match c:
    case Some{B.Lift{timer, last, ps}}:
      timer
    case o:
      0

# What a due visit does with a timer of 60 at most.
def Due(+timer: U32, +now: U32) -> Data:
  M.Both(M.Both(T.Le(49n, T.val(timer)), T.Le(T.val((now - 60 : U32)), 11n)), M.Both(T.Le(T.val(M.lower(now, 60)), 11n+T.val(timer)), T.Le(T.val(M.lower(now, 60)), 60n)))

def Did(b: Bool, +x: Nat, +w: B.Work, +v: B.Work, +old: U32, +new: U32) -> Data:
  match b:
    case True{}:
      M.Both(V.RelD(x, w, v), M.Both(T.Le(49n, T.val(old)), T.Le(T.val(new), 11n)))
    case False{}:
      M.Both(V.Rel(False{}, x, w, v), M.Both(T.Le(T.val(new), 11n+T.val(old)), T.Le(T.val(new), 60n)))

def Outcome(+x: Nat, +w: B.Work, +v: B.Work, +old: U32, +new: U32) -> Data:
  Sigma<&2, &2, Bool, b => Did(b, x, w, v, old, new)>

def capped(+x: Nat, +w: B.Work, +v: B.Work, +timer: U32, +now: U32, +r: V.Rel(False{}, x, w, v), d: Due(timer, now)) -> Outcome(x, w, v, timer, M.lower(now, 60)):
  (a, b) = d
  (False{}, (r, b))

def lifted_out(got: Maybe<&2, B.Work>, +x: Nat, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +timer: U32, +now: U32, +w: B.Work, r: V.RelM(False{}, x, w, got), g: V.RelM(False{}, from, w, got),
  d: Due(timer, now)) -> Outcome(x, w, V.moved_of(B.lifted(got, from, to, item, sorted, now, 60, w)), timer, timer_of(Some{V.cell_of(B.lifted(got, from, to, item, sorted, now, 60, w))})):
  match got:
    case None{}:
      capped(x, w, B.lose(w), timer, now, V.rel_lose(False{}, x, w), d)
    case Some{+v}:
      (a, b) = d
      (True{}, (V.less_rel(x, from, item, w, v, r, g), a))

def moving_out(yes: Bool, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +timer: U32, +now: U32, +me: Nat, +w: B.Work, d: Due(timer, now)) ->
    Outcome(x, w, V.moved_of(B.moving(yes, to, dir, from, item, sorted, now, 60, parts, t, me, w)), timer, timer_of(Some{V.cell_of(B.moving(yes, to, dir, from, item, sorted, now, 60, parts, t, me, w))})):
  match yes:
    case False{}:
      capped(x, w, w, timer, now, V.rel_refl(False{}, x, w), d)
    case True{}:
      lifted_out(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), x, from, to, item, sorted, timer, now, w,
        V.give_rel(False{}, x, parts, t, Some{to}, dir, B.plain(me), item, w, {==}, {==}), V.give_rel(False{}, from, parts, t, Some{to}, dir, B.plain(me), item, w, {==}, {==}), d)

def move_out(a: Maybe<&2, B.Stat>, b: Maybe<&2, B.Stat>, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +item: M.Item, +sorted: +List<B.Stat>, +timer: U32, +now: U32, +me: Nat, +w: B.Work, d: Due(timer, now)) ->
    Outcome(x, w, V.moved_of(B.move(a, b, item, sorted, now, 60, parts, t, me, w)), timer, timer_of(Some{V.cell_of(B.move(a, b, item, sorted, now, 60, parts, t, me, w))})):
  match a b:
    case None{} b:
      capped(x, w, w, timer, now, V.rel_refl(False{}, x, w), d)
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} None{}:
      capped(x, w, w, timer, now, V.rel_refl(False{}, x, w), d)
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_out(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), x, parts, t, tk, td, fk, item, sorted, timer, now, me, w, d)

def act_out(c: Maybe<&2, B.Chosen>, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +timer: U32, +now: U32, +last: M.Item, +ps: +List<B.Partner>, +me: Nat, +w: B.Work, d: Due(timer, now)) ->
    Outcome(x, w, V.moved_of(B.act(c, now, 60, last, ps, parts, t, me, w)), timer, timer_of(Some{V.cell_of(B.act(c, now, 60, last, ps, parts, t, me, w))})):
  match c:
    case None{}:
      capped(x, w, w, timer, now, V.rel_refl(False{}, x, w), d)
    case Some{B.Chosen{+item, +ss}}:
      +so = {B.sort(B.bump(ss), Nil{}) : +List<B.Stat>}
      move_out(B.first_taker(so), B.last_giver(so), x, parts, t, item, so, timer, now, me, w, d)

# The two numbers of its timer as machine words. The kernel gets these as
# equations, for it runs out of fuel comparing the values inside larger claims.
def val_60() -> {T.val(60) == 60n : Nat}:
  {==}

def val_11() -> {T.val(11) == 11n : Nat}:
  {==}

def low_of_60() -> No(T.tall32(60)):
  {==}

def low_of_11() -> No(T.tall32(11)):
  {==}

def right_as(+x: Nat, +a: Nat, +b: Nat, +e: {a == b : Nat}, +h: T.Le(x, a)) -> T.Le(x, b):
  %e : T.Le(x, _)
  h

def left_as(+x: Nat, +a: Nat, +b: Nat, +e: {a == b : Nat}, +h: T.Le(a, x)) -> T.Le(b, x):
  %e : T.Le(_, x)
  h

def sum_as(+x: Nat, +y: Nat, +a: Nat, +b: Nat, +e: {a == b : Nat}, +h: T.Le(x, Nat.add(y, a))) -> T.Le(x, Nat.add(b, y)):
  %e : T.Le(x, Nat.add(_, y))
  %A.add_comm(y, a) : T.Le(x, _)
  h

def low_60(+t: U32, +h: T.Le(T.val(t), 60n)) -> No(T.tall32(t)):
  T.small(t, 60, T.val_le(t, 60, right_as(T.val(t), 60n, T.val(60), Equal.sym(Nat, T.val(60), 60n, val_60()), h)), low_of_60())

def now_most(+timer: U32, +h: T.Le(T.val(timer), 60n)) -> T.Le(T.val((timer + 11 : U32)), 11n+T.val(timer)):
  sum_as(T.val((timer + 11 : U32)), T.val(timer), T.val(11), 11n, val_11(), T.add_most(timer, 11, low_60(timer, h), low_of_11()))

def lower_l(+a: U32, +b: U32) -> T.Le(T.val(M.lower(a, b)), T.val(a)):
  T.le_val(M.lower(a, b), a, T.lower_le(a, b, U32.is_lt(b, a), {==}))

def lower_r_go(c: Bool, +a: U32, +b: U32, +e: {U32.is_lt(b, a) == c : Bool}) -> T.Le(T.val(M.pick(c, b, a)), T.val(b)):
  match c:
    case True{}:
      A.le_refl(T.val(b))
    case False{}:
      T.nlt_val(b, a, e)

def due_diff(+d: Nat, +now: Nat, +old: Nat, +sixty: Nat, +e: {sixty == 60n : Nat}, +s: T.Le(Nat.add(d, sixty), now), +n: T.Le(now, 11n+old), +h: T.Le(old, 60n)) -> T.Le(d, 11n):
  T.lin(T.Claim{T.V{0n}, T.K{11n}}, [T.Claim{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.K{11n}, T.V{2n}}}, T.Claim{T.V{2n}, T.K{60n}}],
    [d, now, old], ((%e : T.Le(Nat.add(d, _), now)
      s), (n, (h, Unit{}))), {==})

def due_ok(+timer: U32, +h: T.Le(T.val(timer), 60n), +e: No(U32.is_lt((timer + 11 : U32), 60))) -> Due(timer, (timer + 11 : U32)):
  +now = {(timer + 11 : U32) : U32}
  +n = {now_most(timer, h) : T.Le(T.val(now), 11n+T.val(timer))}
  +big = {T.nlt_val(now, 60, e) : T.Le(T.val(60), T.val(now))}
  ((A.le_trans(60n, T.val(now), 11n+T.val(timer), left_as(T.val(now), T.val(60), 60n, val_60(), big), n),
    due_diff(T.val((now - 60 : U32)), T.val(now), T.val(timer), T.val(60), val_60(), T.sub_val(now, 60, big), n, h)),
   (A.le_trans(T.val(M.lower(now, 60)), T.val(now), 11n+T.val(timer), lower_l(now, 60), n), right_as(T.val(M.lower(now, 60)), T.val(60), 60n, val_60(), lower_r_go(U32.is_lt(60, now), now, 60, {==}))))

def lifting_out(few: Bool, wait: Bool, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +set: Maybe<&2, M.Item>, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +me: Nat, +w: B.Work,
  +h: T.Le(T.val(timer), 60n), +e: {U32.is_lt((timer + 11 : U32), 60) == wait : Bool}) ->
    Outcome(x, w, V.moved_of(B.lifting(few, wait, set, timer, (timer + 11 : U32), 60, last, ps, parts, t, me, w)), timer, timer_of(Some{V.cell_of(B.lifting(few, wait, set, timer, (timer + 11 : U32), 60, last, ps, parts, t, me, w))})):
  match few wait:
    case True{} wait:
      (False{}, (V.rel_refl(False{}, x, w), (A.le_add_l(11n, T.val(timer)), h)))
    case False{} True{}:
      (False{}, (V.rel_refl(False{}, x, w), (now_most(timer, h), A.le_trans(T.val((timer + 11 : U32)), 1n+T.val((timer + 11 : U32)), 60n, A.le_succ(T.val((timer + 11 : U32))), right_as(1n+T.val((timer + 11 : U32)), T.val(60), 60n, val_60(), T.lt_val((timer + 11 : U32), 60, e))))))
    case False{} False{}:
      act_out(B.choose(set, last, ps, parts, B.cells_of(w), me), x, parts, t, timer, (timer + 11 : U32), last, ps, me, w, due_ok(timer, h, e))
