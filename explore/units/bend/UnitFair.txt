import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T
import ./UnitKeeps.bend as H
import ./UnitMachine.bend as U

# From the guarantee in the words of AnySupply (S.Enough: at least floor(r t)
# items in every stretch of t ticks in none of which the inlet is full) to the
# count UnitKeeps needs: no inlet ever owes a whole item.

def Fair(+gs: +List<R.Rate>, +w: +List<S.Haul>, +time: Nat, +x: U.Print) -> Type:
  @+i:Nat -> S.Enough(S.nth_rate(gs, i), U.seen(w, i, time, x))

# What each inlet has to bring, for rn / (1 + p) units a tick.
def rates(ls: +List<U.Lane>, +rn: Nat, +p: Nat) -> +List<R.Rate>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{U.Lane{early, a, room, side, level}, r}:
      R.Rate{Nat.mul(rn, a), p} <> rates(r, rn, p)

# ---- Lists by place ----

def drop(xs: +List<Nat>, i: Nat) -> +List<Nat>:
  match xs i:
    case Nil{} _:
      Nil{}
    case Con{x, r} 0n:
      x <> r
    case Con{x, r} 1n+k:
      drop(r, k)

def drop_nth(xs: +List<Nat>, i: Nat) -> {S.nth_nat(xs, i) == H.hd(drop(xs, i)) : Nat}:
  match xs i:
    case Nil{} _:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+k:
      drop_nth(r, k)

def drop_tl(xs: +List<Nat>, i: Nat) -> {H.tl(drop(xs, i)) == drop(xs, 1n+i) : +List<Nat>}:
  match xs i:
    case Nil{} _:
      {==}
    case Con{x, Nil{}} 0n:
      {==}
    case Con{x, Con{y, r}} 0n:
      {==}
    case Con{x, r} 1n+k:
      drop_tl(r, k)

def dropb(xs: +List<Bool>, i: Nat) -> +List<Bool>:
  match xs i:
    case Nil{} _:
      Nil{}
    case Con{x, r} 0n:
      x <> r
    case Con{x, r} 1n+k:
      dropb(r, k)

def dropb_nth(xs: +List<Bool>, i: Nat) -> {S.nth_bool(xs, i) == S.head_bool(dropb(xs, i)) : Bool}:
  match xs i:
    case Nil{} _:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+k:
      dropb_nth(r, k)

def dropb_tl(xs: +List<Bool>, i: Nat) -> {S.tail_bool(dropb(xs, i)) == dropb(xs, 1n+i) : +List<Bool>}:
  match xs i:
    case Nil{} _:
      {==}
    case Con{x, Nil{}} 0n:
      {==}
    case Con{x, Con{y, r}} 0n:
      {==}
    case Con{x, r} 1n+k:
      dropb_tl(r, k)

def dropb_all(xs: +List<Bool>) -> {dropb(xs, 0n) == xs : +List<Bool>}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, r}:
      {==}

def drop_all(xs: +List<Nat>) -> {drop(xs, 0n) == xs : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, r}:
      {==}

# ---- What a tick leaves as it was ----

def loaded_rate(take: Bool, +early: +List<Bool>, +a: Nat, +room: Nat, +side: U.Side, +level: Nat, +rn: Nat, +p: Nat, +r: +List<U.Lane>) ->
    {rates(U.loaded(take, early, a, room, side, level) <> r, rn, p) == R.Rate{Nat.mul(rn, a), p} <> rates(r, rn, p) : +List<R.Rate>}:
  match take:
    case True{}:
      {==}
    case False{}:
      {==}

def begin_rates(ls: +List<U.Lane>, +cs: +List<Bool>, +rn: Nat, +p: Nat) -> {rates(U.begin_all(ls, cs), rn, p) == rates(ls, rn, p) : +List<R.Rate>}:
  match ls:
    case Nil{}:
      {==}
    case Con{U.Lane{+early, +a, +room, +side, +level}, +r}:
      Equal.trans(+List<R.Rate>, rates(U.begin_all(U.Lane{early, a, room, side, level} <> r, cs), rn, p), R.Rate{Nat.mul(rn, a), p} <> rates(U.begin_all(r, S.tail_bool(cs)), rn, p),
        R.Rate{Nat.mul(rn, a), p} <> rates(r, rn, p),
        loaded_rate(U.takes(U.belt_of(side), Nat.add(M.ones(S.head_bool(cs)), level)), early, a, room, side, Nat.add(M.ones(S.head_bool(cs)), level), rn, p, U.begin_all(r, S.tail_bool(cs))),
        Equal.cong(+List<R.Rate>, +List<R.Rate>, z => R.Rate{Nat.mul(rn, a), p} <> z, rates(U.begin_all(r, S.tail_bool(cs)), rn, p), rates(r, rn, p), begin_rates(r, S.tail_bool(cs), rn, p)))

def end_rates(ls: +List<U.Lane>, +made: Bool, +rn: Nat, +p: Nat) -> {rates(U.end_all(ls, made), rn, p) == rates(ls, rn, p) : +List<R.Rate>}:
  match ls:
    case Nil{}:
      {==}
    case Con{U.Lane{+early, +a, +room, +side, +level}, +r}:
      Equal.cong(+List<R.Rate>, +List<R.Rate>, z => R.Rate{Nat.mul(rn, a), p} <> z, rates(U.end_all(r, made), rn, p), rates(r, rn, p), end_rates(r, made, rn, p))

def end_levels(ls: +List<U.Lane>, +made: Bool) -> {U.levels(U.end_all(ls, made)) == U.levels(ls) : +List<Nat>}:
  match ls:
    case Nil{}:
      {==}
    case Con{U.Lane{+early, +a, +room, +side, +level}, +r}:
      Equal.cong(+List<Nat>, +List<Nat>, z => level <> z, U.levels(U.end_all(r, made)), U.levels(r), end_levels(r, made))

# ---- From all inlets together to each tick ----

def Sets(rs: +List<R.Rate>, +gl: +List<Nat>, +i: Nat, +w: +List<S.Haul>, +time: Nat, +x: U.Print) -> Data:
  match rs:
    case Nil{}:
      Unit
    case Con{+r, more}:
      M.Both(M.Yes(S.settles(U.seen(w, i, time, x), r, H.hd(gl))), Sets(more, H.tl(gl), 1n+i, w, time, x))

# One inlet's tick in the count of AnySupply.
def Settled(+full: Bool, +came: Bool, +n: Nat, +p: Nat, +g: Nat, +log: +List<S.Seen>) -> Data:
  M.Yes(Nat.is_le(S.owed(full, R.Rate{n, p}, came, g), p) && S.settles(log, R.Rate{n, p}, S.owed(full, R.Rate{n, p}, came, g)))

def tick_join(+a: Bool, +b: Bool, -P: Data, -Q: Data, +s: M.Yes(a && b), r: M.Both(P, Q)) -> M.Both(M.Both(M.Yes(a), P), M.Both(M.Yes(b), Q)):
  (x, y) = r
  ((M.left(a, b, s), x), (M.right(a, b, s), y))

# The tick's own part and the rest, for the inlets from i on.
def tick_sets(ls: +List<U.Lane>, +cs: +List<Bool>, +gl: +List<Nat>, +i: Nat, +rn: Nat, +p: Nat, +h: S.Haul, +rest: +List<S.Haul>, +time: Nat, +x: U.Print,
  +el: {drop(U.levels(U.lanes_of(U.step(time, h, x))), i) == U.levels(ls) : +List<Nat>}, +ec: {dropb(S.brings_of(h), i) == cs : +List<Bool>},
  +s: Sets(rates(ls, rn, p), gl, i, h <> rest, time, x)) ->
    M.Both(H.Small(ls, cs, gl, rn, p), Sets(rates(ls, rn, p), H.nexts(ls, cs, gl, rn, p), i, rest, time, U.step(time, h, x))):
  match ls:
    case Nil{}:
      (Unit{}, Unit{})
    case Con{U.Lane{+early, +a, +room, +side, +level}, +r}:
      (+s1, +s2) = s
      +e1 = {Equal.trans(Nat, S.nth_nat(U.levels(U.lanes_of(U.step(time, h, x))), i), H.hd(drop(U.levels(U.lanes_of(U.step(time, h, x))), i)), level,
        drop_nth(U.levels(U.lanes_of(U.step(time, h, x))), i),
        Equal.cong(+List<Nat>, Nat, z => H.hd(z), drop(U.levels(U.lanes_of(U.step(time, h, x))), i), level <> U.levels(r), el)) :
          {S.nth_nat(U.levels(U.lanes_of(U.step(time, h, x))), i) == level : Nat}}
      +e2 = {Equal.trans(Bool, S.nth_bool(S.brings_of(h), i), S.head_bool(dropb(S.brings_of(h), i)), S.head_bool(cs), dropb_nth(S.brings_of(h), i),
        Equal.cong(+List<Bool>, Bool, z => S.head_bool(z), dropb(S.brings_of(h), i), cs, ec)) : {S.nth_bool(S.brings_of(h), i) == S.head_bool(cs) : Bool}}
      +both = {(%e1 : Settled(Nat.is_le(5n, _), S.head_bool(cs), Nat.mul(rn, a), p, H.hd(gl), U.seen(rest, i, time, U.step(time, h, x)))
          %e2 : Settled(Nat.is_le(5n, S.nth_nat(U.levels(U.lanes_of(U.step(time, h, x))), i)), _, Nat.mul(rn, a), p, H.hd(gl), U.seen(rest, i, time, U.step(time, h, x)))
          s1) : Settled(Nat.is_le(5n, level), S.head_bool(cs), Nat.mul(rn, a), p, H.hd(gl), U.seen(rest, i, time, U.step(time, h, x)))}
      tick_join(Nat.is_le(S.owed(Nat.is_le(5n, level), R.Rate{Nat.mul(rn, a), p}, S.head_bool(cs), H.hd(gl)), p),
        S.settles(U.seen(rest, i, time, U.step(time, h, x)), R.Rate{Nat.mul(rn, a), p}, S.owed(Nat.is_le(5n, level), R.Rate{Nat.mul(rn, a), p}, S.head_bool(cs), H.hd(gl))),
        H.Small(r, S.tail_bool(cs), H.tl(gl), rn, p), Sets(rates(r, rn, p), H.nexts(r, S.tail_bool(cs), H.tl(gl), rn, p), 1n+i, rest, time, U.step(time, h, x)), both,
        tick_sets(r, S.tail_bool(cs), H.tl(gl), 1n+i, rn, p, h, rest, time, x,
          Equal.trans(+List<Nat>, drop(U.levels(U.lanes_of(U.step(time, h, x))), 1n+i), H.tl(drop(U.levels(U.lanes_of(U.step(time, h, x))), i)), U.levels(r),
            Equal.sym(+List<Nat>, H.tl(drop(U.levels(U.lanes_of(U.step(time, h, x))), i)), drop(U.levels(U.lanes_of(U.step(time, h, x))), 1n+i), drop_tl(U.levels(U.lanes_of(U.step(time, h, x))), i)),
            Equal.cong(+List<Nat>, +List<Nat>, z => H.tl(z), drop(U.levels(U.lanes_of(U.step(time, h, x))), i), level <> U.levels(r), el)),
          Equal.trans(+List<Bool>, dropb(S.brings_of(h), 1n+i), S.tail_bool(dropb(S.brings_of(h), i)), S.tail_bool(cs),
            Equal.sym(+List<Bool>, S.tail_bool(dropb(S.brings_of(h), i)), dropb(S.brings_of(h), 1n+i), dropb_tl(S.brings_of(h), i)),
            Equal.cong(+List<Bool>, +List<Bool>, z => S.tail_bool(z), dropb(S.brings_of(h), i), cs, ec)),
          s2))

def fed(w: +List<S.Haul>, +gl: +List<Nat>, +x: U.Print, +rn: Nat, +p: Nat, +time: Nat, +s: Sets(rates(U.lanes_of(x), rn, p), gl, 0n, w, time, x)) -> H.Fed(w, gl, x, rn, p, time):
  match w x:
    case Nil{} _:
      Unit{}
    case Con{+h, +rest} U.Print{+phase, +ls}:
      +ab = {tick_sets(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, 0n, rn, p, h, rest, time, U.Print{phase, ls},
        Equal.trans(+List<Nat>, drop(U.levels(U.lanes_of(U.step(time, h, U.Print{phase, ls}))), 0n), U.levels(U.lanes_of(U.step(time, h, U.Print{phase, ls}))), U.levels(U.begin_all(ls, S.brings_of(h))),
          drop_all(U.levels(U.lanes_of(U.step(time, h, U.Print{phase, ls})))),
          end_levels(U.begin_all(ls, S.brings_of(h)), U.made(U.works(time, phase, U.begin_all(ls, S.brings_of(h))), time, phase))),
        dropb_all(S.brings_of(h)),
        (%Equal.sym(+List<R.Rate>, rates(U.begin_all(ls, S.brings_of(h)), rn, p), rates(ls, rn, p), begin_rates(ls, S.brings_of(h), rn, p)) : Sets(_, gl, 0n, h <> rest, time, U.Print{phase, ls})
         s)) : M.Both(H.Small(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p),
           Sets(rates(U.begin_all(ls, S.brings_of(h)), rn, p), H.nexts(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p), 0n, rest, time, U.step(time, h, U.Print{phase, ls})))}
      (T.first(H.Small(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p), Sets(rates(U.begin_all(ls, S.brings_of(h)), rn, p), H.nexts(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p), 0n, rest, time, U.step(time, h, U.Print{phase, ls})), ab), fed(rest, H.nexts(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p), U.step(time, h, U.Print{phase, ls}), rn, p, time,
        (%Equal.sym(+List<R.Rate>, rates(U.end_all(U.begin_all(ls, S.brings_of(h)), U.made(U.works(time, phase, U.begin_all(ls, S.brings_of(h))), time, phase)), rn, p), rates(U.begin_all(ls, S.brings_of(h)), rn, p),
            end_rates(U.begin_all(ls, S.brings_of(h)), U.made(U.works(time, phase, U.begin_all(ls, S.brings_of(h))), time, phase), rn, p)) :
          Sets(_, H.nexts(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p), 0n, rest, time, U.step(time, h, U.Print{phase, ls}))
         T.second(H.Small(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p), Sets(rates(U.begin_all(ls, S.brings_of(h)), rn, p), H.nexts(U.begin_all(ls, S.brings_of(h)), S.brings_of(h), gl, rn, p), 0n, rest, time, U.step(time, h, U.Print{phase, ls})), ab))))

# ---- From the guarantee ----

# Fair can be used once only, so what it says of all inlets is asked as one question.
def all_settle(rs: +List<R.Rate>, +i: Nat, +w: +List<S.Haul>, +time: Nat, +x: U.Print) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{r, more}:
      S.settles(U.seen(w, i, time, x), r, 0n) && all_settle(more, 1n+i, w, time, x)

# rs from place i on, as nth_rate sees them.
def shift(rs: +List<R.Rate>, i: Nat) -> +List<R.Rate>:
  match rs i:
    case Nil{} _:
      Nil{}
    case Con{r, more} 0n:
      r <> more
    case Con{r, more} 1n+k:
      shift(more, k)

def shift_all(rs: +List<R.Rate>) -> {shift(rs, 0n) == rs : +List<R.Rate>}:
  match rs:
    case Nil{}:
      {==}
    case Con{r, m}:
      {==}

def shift_nth(rs: +List<R.Rate>, i: Nat, +r: R.Rate, +more: +List<R.Rate>, +e: {shift(rs, i) == r <> more : +List<R.Rate>}) -> {S.nth_rate(rs, i) == r : R.Rate}:
  match rs i:
    case Nil{} _:
      Equal.cong(+List<R.Rate>, R.Rate, z => S.nth_rate(z, 0n), Nil{}, r <> more, e)
    case Con{q, m} 0n:
      Equal.cong(+List<R.Rate>, R.Rate, z => S.nth_rate(z, 0n), q <> m, r <> more, e)
    case Con{q, m} 1n+k:
      shift_nth(m, k, r, more, e)

def rest_of(rs: +List<R.Rate>) -> +List<R.Rate>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{r, m}:
      m

def shift_tl(rs: +List<R.Rate>, i: Nat) -> {rest_of(shift(rs, i)) == shift(rs, 1n+i) : +List<R.Rate>}:
  match rs i:
    case Nil{} _:
      {==}
    case Con{x, Nil{}} 0n:
      {==}
    case Con{x, Con{y, r}} 0n:
      {==}
    case Con{x, r} 1n+k:
      shift_tl(r, k)

def none_breaks_at(c: Bool, +r: R.Rate, +i: Nat, +w: +List<S.Haul>, +time: Nat, +x: U.Print, +gs: +List<R.Rate>, +b: Bool,
  +ec: {S.settles(U.seen(w, i, time, x), r, 0n) == c : Bool}, +no: {(S.settles(U.seen(w, i, time, x), r, 0n) && b) == False{} : Bool}, +en: {S.nth_rate(gs, i) == r : R.Rate},
  more: @+e:{b == False{} : Bool} -> Fair(gs, w, time, x) -> Empty, fair: Fair(gs, w, time, x)) -> Empty:
  match c:
    case False{}:
      S.broke_never(r, U.seen(w, i, time, x), ec, (%en : S.Enough(_, U.seen(w, i, time, x)); fair(i)))
    case True{}:
      more((%ec : {(_ && b) == False{} : Bool}; no), fair)

def none_breaks(rs: +List<R.Rate>, +i: Nat, +w: +List<S.Haul>, +time: Nat, +x: U.Print, +gs: +List<R.Rate>, +e: {shift(gs, i) == rs : +List<R.Rate>},
  +no: {all_settle(rs, i, w, time, x) == False{} : Bool}, fair: Fair(gs, w, time, x)) -> Empty:
  match rs:
    case Nil{}:
      A.true_false(no)
    case Con{+r, +more}:
      none_breaks_at(S.settles(U.seen(w, i, time, x), r, 0n), r, i, w, time, x, gs, all_settle(more, 1n+i, w, time, x), {==}, no, shift_nth(gs, i, r, more, e),
        +e2 => f => none_breaks(more, 1n+i, w, time, x, gs,
          Equal.trans(+List<R.Rate>, shift(gs, 1n+i), rest_of(shift(gs, i)), more, Equal.sym(+List<R.Rate>, rest_of(shift(gs, i)), shift(gs, 1n+i), shift_tl(gs, i)),
            Equal.cong(+List<R.Rate>, +List<R.Rate>, z => rest_of(z), shift(gs, i), r <> more, e)), e2, f), fair)

def settle_all_go(c: Bool, +rs: +List<R.Rate>, +w: +List<S.Haul>, +time: Nat, +x: U.Print, +e: {all_settle(rs, 0n, w, time, x) == c : Bool}, fair: Fair(rs, w, time, x)) -> M.Yes(c):
  match c:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), none_breaks(rs, 0n, w, time, x, rs, shift_all(rs), e, fair))

def as_sets(rs: +List<R.Rate>, +i: Nat, +w: +List<S.Haul>, +time: Nat, +x: U.Print, +e: M.Yes(all_settle(rs, i, w, time, x))) -> Sets(rs, Nil{}, i, w, time, x):
  match rs:
    case Nil{}:
      Unit{}
    case Con{+r, +more}:
      (M.left(S.settles(U.seen(w, i, time, x), r, 0n), all_settle(more, 1n+i, w, time, x), e),
        as_sets(more, 1n+i, w, time, x, M.right(S.settles(U.seen(w, i, time, x), r, 0n), all_settle(more, 1n+i, w, time, x), e)))

law fair_fed:
  for +w: +List<S.Haul>
  for +x: U.Print
  for +rn: Nat
  for +p: Nat
  for +time: Nat
  for fair: Fair(rates(U.lanes_of(x), rn, p), w, time, x)
  H.Fed(w, Nil{}, x, rn, p, time)

def fair_fed(w, x, rn, p, time, fair):
  fed(w, Nil{}, x, rn, p, time, as_sets(rates(U.lanes_of(x), rn, p), 0n, w, time, x,
    settle_all_go(all_settle(rates(U.lanes_of(x), rn, p), 0n, w, time, x), rates(U.lanes_of(x), rn, p), w, time, x, {==}, fair)))
