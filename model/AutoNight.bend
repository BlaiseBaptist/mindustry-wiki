import Base
import ./Arith.bend as A
import ./AutoCaps.bend as Ca
import ./AutoPlan.bend as Pl
import ./AutoSpot.bend as Sp
import ./AutoTally.bend as Ta
import ./AutoWake.bend as Wa
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# From one tick to the next: what the print holds stays, no smelter has worked
# yet, and the outlets' debts stay bounded.

def two(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: {a == b : Nat}, +y: {c == d : Nat}) -> {Nat.add(a, c) == Nat.add(b, d) : Nat}:
  Equal.trans(Nat, Nat.add(a, c), Nat.add(b, c), Nat.add(b, d), Equal.cong(Nat, Nat, z => Nat.add(z, c), a, b, x), Equal.cong(Nat, Nat, z => Nat.add(b, z), c, d, y))

# ---- What the print holds ----

def line_wake_one(x: Sp.Spot, +n: Bool, +it: M.Item, +mm: Nat) -> {Ta.val(Ta.InLine{it, mm}, Wa.wake_spot(x, n)) == Ta.val(Ta.InLine{it, mm}, x) : Nat}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      {==}
    case Sp.Head{+fresh, +item, +quick, +due, +h}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def line_wake(xs: +List<Sp.Spot>, +cs: +List<B.Cell>, +it: M.Item, +mm: Nat) -> {Ta.sum(Wa.wake_all(xs, cs), Ta.InLine{it, mm}) == Ta.sum(xs, Ta.InLine{it, mm}) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      two(Ta.val(Ta.InLine{it, mm}, Wa.wake_spot(x, Wa.nap_head(cs))), Ta.val(Ta.InLine{it, mm}, x), Ta.sum(Wa.wake_all(r, Wa.after_head(cs)), Ta.InLine{it, mm}), Ta.sum(r, Ta.InLine{it, mm}), line_wake_one(x, Wa.nap_head(cs), it, mm), line_wake(r, Wa.after_head(cs), it, mm))

def worth_wake_one(x: Sp.Spot, +n: Bool) -> {Ta.val(Ta.Worth{}, Wa.wake_spot(x, n)) == Ta.val(Ta.Worth{}, x) : Nat}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      {==}
    case Sp.Head{+fresh, +item, +quick, +due, +h}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def worth_wake(xs: +List<Sp.Spot>, +cs: +List<B.Cell>) -> {Ta.sum(Wa.wake_all(xs, cs), Ta.Worth{}) == Ta.sum(xs, Ta.Worth{}) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      two(Ta.val(Ta.Worth{}, Wa.wake_spot(x, Wa.nap_head(cs))), Ta.val(Ta.Worth{}, x), Ta.sum(Wa.wake_all(r, Wa.after_head(cs)), Ta.Worth{}), Ta.sum(r, Ta.Worth{}), worth_wake_one(x, Wa.nap_head(cs)), worth_wake(r, Wa.after_head(cs)))

def pot_wake_one(x: Sp.Spot, +n: Bool, +b: Nat) -> {Ta.val(Ta.Pot{b}, Wa.wake_spot(x, n)) == Ta.val(Ta.Pot{b}, x) : Nat}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      {==}
    case Sp.Head{+fresh, +item, +quick, +due, +h}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def pot_wake(xs: +List<Sp.Spot>, +cs: +List<B.Cell>, +b: Nat) -> {Ta.sum(Wa.wake_all(xs, cs), Ta.Pot{b}) == Ta.sum(xs, Ta.Pot{b}) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      two(Ta.val(Ta.Pot{b}, Wa.wake_spot(x, Wa.nap_head(cs))), Ta.val(Ta.Pot{b}, x), Ta.sum(Wa.wake_all(r, Wa.after_head(cs)), Ta.Pot{b}), Ta.sum(r, Ta.Pot{b}), pot_wake_one(x, Wa.nap_head(cs), b), pot_wake(r, Wa.after_head(cs), b))

def adds_wake_one(x: Sp.Spot, +n: Bool, +b: Nat) -> {Ta.val(Ta.Adds{b}, Wa.wake_spot(x, n)) == Ta.val(Ta.Own{b}, x) : Nat}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      {==}
    case Sp.Head{+fresh, +item, +quick, +due, +h}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def adds_wake(xs: +List<Sp.Spot>, +cs: +List<B.Cell>, +b: Nat) -> {Ta.sum(Wa.wake_all(xs, cs), Ta.Adds{b}) == Ta.sum(xs, Ta.Own{b}) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      two(Ta.val(Ta.Adds{b}, Wa.wake_spot(x, Wa.nap_head(cs))), Ta.val(Ta.Own{b}, x), Ta.sum(Wa.wake_all(r, Wa.after_head(cs)), Ta.Adds{b}), Ta.sum(r, Ta.Own{b}), adds_wake_one(x, Wa.nap_head(cs), b), adds_wake(r, Wa.after_head(cs), b))

def yet_wake_one(x: Sp.Spot, +n: Bool) -> {Ta.val(Ta.Yet{}, Wa.wake_spot(x, n)) == M.ones(Pl.is_melt(Some{Pl.kind(x)})) : Nat}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      {==}
    case Sp.Head{+fresh, +item, +quick, +due, +h}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def yet_wake(xs: +List<Sp.Spot>, +cs: +List<B.Cell>) -> {Ta.sum(Wa.wake_all(xs, cs), Ta.Yet{}) == Ca.melts(Pl.kinds_of(xs)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      two(Ta.val(Ta.Yet{}, Wa.wake_spot(x, Wa.nap_head(cs))), M.ones(Pl.is_melt(Some{Pl.kind(x)})), Ta.sum(Wa.wake_all(r, Wa.after_head(cs)), Ta.Yet{}), Ca.melts(Pl.kinds_of(r)), yet_wake_one(x, Wa.nap_head(cs)), yet_wake(r, Wa.after_head(cs)))

def did_wake_one(x: Sp.Spot, +n: Bool) -> {Ta.val(Ta.Did{}, Wa.wake_spot(x, n)) == 0n : Nat}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      {==}
    case Sp.Head{+fresh, +item, +quick, +due, +h}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def did_wake(xs: +List<Sp.Spot>, +cs: +List<B.Cell>) -> {Ta.sum(Wa.wake_all(xs, cs), Ta.Did{}) == 0n : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      two(Ta.val(Ta.Did{}, Wa.wake_spot(x, Wa.nap_head(cs))), 0n, Ta.sum(Wa.wake_all(r, Wa.after_head(cs)), Ta.Did{}), 0n, did_wake_one(x, Wa.nap_head(cs)), did_wake(r, Wa.after_head(cs)))

def when_nil(q: Bool) -> {Ta.when(q, 0n) == 0n : Nat}:
  match q:
    case True{}:
      {==}
    case False{}:
      {==}

def waits_wake_one(x: Sp.Spot, +n: Bool, +b: Nat) -> {Ta.val(Ta.Waits{b}, Wa.wake_spot(x, n)) == 0n : Nat}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      when_nil(Nat.is_eq(out, b))
    case Sp.Head{+fresh, +item, +quick, +due, +h}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def waits_wake(xs: +List<Sp.Spot>, +cs: +List<B.Cell>, +b: Nat) -> {Ta.sum(Wa.wake_all(xs, cs), Ta.Waits{b}) == 0n : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      two(Ta.val(Ta.Waits{b}, Wa.wake_spot(x, Wa.nap_head(cs))), 0n, Ta.sum(Wa.wake_all(r, Wa.after_head(cs)), Ta.Waits{b}), 0n, waits_wake_one(x, Wa.nap_head(cs), b), waits_wake(r, Wa.after_head(cs), b))

def own_one(x: Sp.Spot, +b: Nat) -> {Ta.val(Ta.Own{b}, Pl.kind(x)) == Ta.val(Ta.Own{b}, x) : Nat}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      {==}
    case Sp.Head{+fresh, +item, +quick, +due, +h}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def own_kinds(xs: +List<Sp.Spot>, +b: Nat) -> {Ta.sum(Pl.kinds_of(xs), Ta.Own{b}) == Ta.sum(xs, Ta.Own{b}) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      two(Ta.val(Ta.Own{b}, Pl.kind(x)), Ta.val(Ta.Own{b}, x), Ta.sum(Pl.kinds_of(r), Ta.Own{b}), Ta.sum(r, Ta.Own{b}), own_one(x, b), own_kinds(r, b))

def kind_wake(x: Sp.Spot, +n: Bool) -> {Pl.kind(Wa.wake_spot(x, n)) == Pl.kind(x) : Sp.Spot}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      {==}
    case Sp.Head{+fresh, +item, +quick, +due, +h}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def kinds_wake(xs: +List<Sp.Spot>, +cs: +List<B.Cell>) -> {Pl.kinds_of(Wa.wake_all(xs, cs)) == Pl.kinds_of(xs) : +List<Sp.Spot>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(+List<Sp.Spot>, Pl.kind(Wa.wake_spot(x, Wa.nap_head(cs))) <> Pl.kinds_of(Wa.wake_all(r, Wa.after_head(cs))), Pl.kind(x) <> Pl.kinds_of(Wa.wake_all(r, Wa.after_head(cs))), Pl.kind(x) <> Pl.kinds_of(r),
        Equal.cong(Sp.Spot, +List<Sp.Spot>, y => y <> Pl.kinds_of(Wa.wake_all(r, Wa.after_head(cs))), Pl.kind(Wa.wake_spot(x, Wa.nap_head(cs))), Pl.kind(x), kind_wake(x, Wa.nap_head(cs))),
        Equal.cong(+List<Sp.Spot>, +List<Sp.Spot>, y => Pl.kind(x) <> y, Pl.kinds_of(Wa.wake_all(r, Wa.after_head(cs))), Pl.kinds_of(r), kinds_wake(r, Wa.after_head(cs))))

# ---- An outlet's clock ----

# s ran on: down by one, or from none to at most four.
def Lagged(+s: Nat, +s2: Nat) -> Data:
  St.OneOf({s == 1n+s2 : Nat}, M.Both({s == 0n : Nat}, T.Le(s2, 4n)))

def lag_is(s: Nat) -> Lagged(s, Wa.lag(s)):
  match s:
    case 0n:
      Inr{({==}, {==})}
    case 1n++k:
      Inl{{==}}

def lag_one(x: Sp.Spot, +n: Bool) -> Lagged(Ta.s_of(Some{x}), Ta.s_of(Some{Wa.wake_spot(x, n)})):
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      Inr{({==}, {==})}
    case Sp.Head{+fresh, +item, +quick, +due, +h}:
      Inr{({==}, {==})}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      lag_is(s)
    case Sp.Idle{+fresh}:
      Inr{({==}, {==})}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Inr{({==}, {==})}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      Inr{({==}, {==})}
    case Sp.Rest{}:
      Inr{({==}, {==})}

def lag_at(xs: +List<Sp.Spot>, +cs: +List<B.Cell>, b: Nat) -> Lagged(Ta.open_in(xs, b), Ta.open_in(Wa.wake_all(xs, cs), b)):
  match xs b:
    case Nil{} j:
      Inr{({==}, {==})}
    case Con{+x, +r} 0n:
      lag_one(x, Wa.nap_head(cs))
    case Con{+x, +r} 1n++j:
      lag_at(r, Wa.after_head(cs), j)

# ---- Smelters without silicon that waits hold less than one each ----

def no_left(a: Nat, +b: Nat, h: {Nat.add(a, b) == 0n : Nat}) -> {a == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++x:
      Empty.absurd({1n+x == 0n : Nat}, A.false_true(A.le_of_eq(1n+Nat.add(x, b), 0n, h)))

def no_right(a: Nat, +b: Nat, h: {Nat.add(a, b) == 0n : Nat}) -> {b == 0n : Nat}:
  match a:
    case 0n:
      h
    case 1n++x:
      Empty.absurd({b == 0n : Nat}, A.false_true(A.le_of_eq(1n+Nat.add(x, b), 0n, h)))

def pot_go(q: Bool, +g: Nat, +made: Nat, +steps: Nat, +rest: Nat, +su: {Nat.add(steps, rest) == 39n : Nat}, +no: {Ta.when(q, made) == 0n : Nat}) -> T.Le(Ta.when(q, Ta.pot(g, made, steps)), Nat.mul(Ta.when(q, Nat.mul(5n, g)), 39n)):
  match q:
    case True{}:
      A.mul_le_mul_l(Nat.mul(5n, g), Nat.add(Nat.mul(40n, made), steps), 39n, (%Equal.sym(Nat, made, 0n, no) : T.Le(Nat.add(Nat.mul(40n, _), steps), 39n)
        %su : T.Le(steps, _)
        A.le_add_r(steps, rest)))
    case False{}:
      {==}

def zero_low(+n: Nat) -> T.Le(0n, n):
  A.zero_le(n)

def pot_melt(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +did: Bool, +out: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +b: Nat, +no: {Ta.when(Nat.is_eq(out, b), made) == 0n : Nat}, h: Sp.Melts(r, p, c, c0, False{}, did, coal, sand, made, steps, rest)) ->
    T.Le(Ta.when(Nat.is_eq(out, b), Ta.pot(g, made, steps)), Nat.mul(Ta.when(Nat.is_eq(out, b), Nat.mul(5n, g)), 39n)):
  (a, h1) = h
  (d, h2) = h1
  (f, h3) = h2
  (i, h4) = h3
  (su, j) = h4
  pot_go(Nat.is_eq(out, b), g, made, steps, rest, su, no)

def pot_one(x: Sp.Spot, +r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +b: Nat, +fr: {Sp.fresh_of(x) == False{} : Bool}, +fit: Sp.Fit(r, p, x, c, c0), +no: {Ta.val(Ta.Waits{b}, x) == 0n : Nat}) -> T.Le(Ta.val(Ta.Pot{b}, x), Nat.mul(Ta.val(Ta.Own{b}, x), 39n)):
  match x:
    case Sp.Melt{True{}, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      Empty.absurd(T.Le(Ta.when(Nat.is_eq(out, b), Ta.pot(g, made, steps)), Nat.mul(Ta.when(Nat.is_eq(out, b), Nat.mul(5n, g)), 39n)), A.true_false(fr))
    case Sp.Melt{False{}, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      pot_melt(r, p, c, c0, did, out, g, coal, sand, made, steps, rest, b, no, fit)
    case Sp.Head{+fresh, +item, +quick, +due, +h}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def spot_ready(+k: Nat, +x: Sp.Spot, +c: B.Cell, +done: +List<Nat>, q: Sp.Queue(k, x, c, Nil{}, done)) -> {Sp.fresh_of(x) == False{} : Bool}:
  (a, q1) = q
  Wa.not_fresh(Sp.fresh_of(x), a)

def add_low(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: T.Le(a, Nat.mul(c, 39n)), +y: T.Le(b, Nat.mul(d, 39n))) -> T.Le(Nat.add(a, b), Nat.mul(Nat.add(c, d), 39n)):
  %Equal.sym(Nat, Nat.mul(Nat.add(c, d), 39n), Nat.add(Nat.mul(c, 39n), Nat.mul(d, 39n)), A.add_mul(c, d, 39n)) : T.Le(Nat.add(a, b), _)
  A.add_le_add(a, Nat.mul(c, 39n), b, Nat.mul(d, 39n), x, y)

def pot_low(parts: +List<B.Part>, xs: +List<Sp.Spot>, cells: +List<B.Cell>, olds: +List<B.Cell>, +r: Sp.Rule, +done: +List<Nat>, +k: Nat, +b: Nat, +h: Sp.Good(parts, xs, cells, olds, r, Nil{}, done, k), +no: {Ta.sum(xs, Ta.Waits{b}) == 0n : Nat}) ->
    T.Le(Ta.sum(xs, Ta.Pot{b}), Nat.mul(Ta.sum(xs, Ta.Own{b}), 39n)):
  match parts xs cells olds:
    case Nil{} Nil{} Nil{} Nil{}:
      {==}
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}:
      (hd, tl) = h
      (fit, q) = hd
      add_low(Ta.val(Ta.Pot{b}, x), Ta.sum(xr, Ta.Pot{b}), Ta.val(Ta.Own{b}, x), Ta.sum(xr, Ta.Own{b}), pot_one(x, r, p, c, c0, b, spot_ready(k, x, c, done, q), fit, no_left(Ta.val(Ta.Waits{b}, x), Ta.sum(xr, Ta.Waits{b}), no)),
        pot_low(ps, xr, cs, os, r, done, 1n+k, b, tl, no_right(Ta.val(Ta.Waits{b}, x), Ta.sum(xr, Ta.Waits{b}), no)))
    case Nil{} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(T.Le(Ta.sum(Nil{}, Ta.Pot{b}), Nat.mul(Ta.sum(Nil{}, Ta.Own{b}), 39n)), h)
    case Nil{} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(T.Le(Ta.sum(Nil{}, Ta.Pot{b}), Nat.mul(Ta.sum(Nil{}, Ta.Own{b}), 39n)), h)
    case Nil{} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(T.Le(Ta.sum(Nil{}, Ta.Pot{b}), Nat.mul(Ta.sum(Nil{}, Ta.Own{b}), 39n)), h)
    case Nil{} Con{+x, +xr} Nil{} Nil{}:
      Empty.absurd(T.Le(Ta.sum(x <> xr, Ta.Pot{b}), Nat.mul(Ta.sum(x <> xr, Ta.Own{b}), 39n)), h)
    case Nil{} Con{+x, +xr} Nil{} Con{+c0, +os}:
      Empty.absurd(T.Le(Ta.sum(x <> xr, Ta.Pot{b}), Nat.mul(Ta.sum(x <> xr, Ta.Own{b}), 39n)), h)
    case Nil{} Con{+x, +xr} Con{+c, +cs} Nil{}:
      Empty.absurd(T.Le(Ta.sum(x <> xr, Ta.Pot{b}), Nat.mul(Ta.sum(x <> xr, Ta.Own{b}), 39n)), h)
    case Nil{} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(T.Le(Ta.sum(x <> xr, Ta.Pot{b}), Nat.mul(Ta.sum(x <> xr, Ta.Own{b}), 39n)), h)
    case Con{+p, +ps} Nil{} Nil{} Nil{}:
      Empty.absurd(T.Le(Ta.sum(Nil{}, Ta.Pot{b}), Nat.mul(Ta.sum(Nil{}, Ta.Own{b}), 39n)), h)
    case Con{+p, +ps} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(T.Le(Ta.sum(Nil{}, Ta.Pot{b}), Nat.mul(Ta.sum(Nil{}, Ta.Own{b}), 39n)), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(T.Le(Ta.sum(Nil{}, Ta.Pot{b}), Nat.mul(Ta.sum(Nil{}, Ta.Own{b}), 39n)), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(T.Le(Ta.sum(Nil{}, Ta.Pot{b}), Nat.mul(Ta.sum(Nil{}, Ta.Own{b}), 39n)), h)
    case Con{+p, +ps} Con{+x, +xr} Nil{} Nil{}:
      Empty.absurd(T.Le(Ta.sum(x <> xr, Ta.Pot{b}), Nat.mul(Ta.sum(x <> xr, Ta.Own{b}), 39n)), h)
    case Con{+p, +ps} Con{+x, +xr} Nil{} Con{+c0, +os}:
      Empty.absurd(T.Le(Ta.sum(x <> xr, Ta.Pot{b}), Nat.mul(Ta.sum(x <> xr, Ta.Own{b}), 39n)), h)
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Nil{}:
      Empty.absurd(T.Le(Ta.sum(x <> xr, Ta.Pot{b}), Nat.mul(Ta.sum(x <> xr, Ta.Own{b}), 39n)), h)

# ---- The outlets ----

# What is checked of a plan: the smelters of each outlet give at most 40 a craft.
def Few(bs: +List<Nat>, +xs: +List<Sp.Spot>) -> Data:
  match bs:
    case Nil{}:
      Unit
    case Con{+b, r}:
      M.Both(T.Le(Ta.sum(xs, Ta.Own{b}), 40n), Few(r, xs))

def debt_zero(+pot: Nat, +own: Nat, +s2: Nat, +few: T.Le(own, 40n), +low: T.Le(pot, Nat.mul(own, 39n)), +u: T.Le(s2, 4n)) -> T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)):
  +m = {A.mul_le_mul_r(own, 40n, 39n, few) : T.Le(Nat.mul(own, 39n), 1560n)}
  +n = {A.mul_le_mul_l(40n, s2, 4n, u) : T.Le(Nat.mul(40n, s2), 160n)}
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.K{1760n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.K{1560n}}, T.Claim{T.V{1n}, T.K{40n}}, T.Claim{T.V{3n}, T.K{160n}}], [pot, own, Nat.mul(own, 39n), Nat.mul(40n, s2)], (low, (m, (few, (n, Unit{})))), {==})

def debt_rest(+pot: Nat, +own: Nat, +adds: Nat, +s: Nat, +s2: Nat, +waits: Nat, +few: T.Le(own, 40n), x: M.Both({s == 0n : Nat}, T.Le(s2, 4n)), wa: St.OneOf(T.Le(1n, s), {waits == 0n : Nat}), low: @+z:{waits == 0n : Nat} -> T.Le(pot, Nat.mul(own, 39n))) -> T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)):
  (+e, u) = x
  match wa:
    case Inl{z}:
      Empty.absurd(T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)), A.false_true((%e : T.Le(1n, _)
        z)))
    case Inr{+z}:
      debt_zero(pot, own, s2, few, low(z), u)

def debt_new(+pot: Nat, +own: Nat, +adds: Nat, +s: Nat, +s2: Nat, +waits: Nat, +few: T.Le(own, 40n), +old: T.Le(Nat.add(Nat.add(pot, adds), Nat.mul(40n, s)), Nat.add(1760n, 0n)), lg: Lagged(s, s2), wa: St.OneOf(T.Le(1n, s), {waits == 0n : Nat}), low: @+z:{waits == 0n : Nat} -> T.Le(pot, Nat.mul(own, 39n))) ->
    T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)):
  match lg wa:
    case Inl{+x} z:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{40n, T.V{3n}}}, T.K{1760n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.Times{40n, T.Plus{T.K{1n}, T.V{3n}}}}, T.K{1760n}}, T.Claim{T.V{1n}, T.K{40n}}], [pot, own, adds, s2], ((%x : T.Le(Nat.add(Nat.add(pot, adds), Nat.mul(40n, _)), 1760n)
        old), (few, Unit{})), {==})
    case Inr{x} z:
      debt_rest(pot, own, adds, s, s2, waits, few, x, z, low)

def outlet_wake(+parts: +List<B.Part>, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +olds: +List<B.Cell>, +r: Sp.Rule, +done: +List<Nat>, +k: Nat, +b: Nat, +good: Sp.Good(parts, xs, cells, olds, r, Nil{}, done, k), +few: T.Le(Ta.sum(xs, Ta.Own{b}), 40n), h: Ta.Outlet(xs, b, 0n)) -> Ta.Outlet(Wa.wake_all(xs, cells), b, 0n):
  (old, wa) = h
  +ys = {Wa.wake_all(xs, cells) : +List<Sp.Spot>}
  ((%Equal.sym(Nat, Ta.sum(ys, Ta.Pot{b}), Ta.sum(xs, Ta.Pot{b}), pot_wake(xs, cells, b)) : T.Le(Nat.add(Nat.add(_, Ta.sum(ys, Ta.Adds{b})), Nat.mul(40n, Ta.open_in(ys, b))), Nat.add(1760n, 0n))
    %Equal.sym(Nat, Ta.sum(ys, Ta.Adds{b}), Ta.sum(xs, Ta.Own{b}), adds_wake(xs, cells, b)) : T.Le(Nat.add(Nat.add(Ta.sum(xs, Ta.Pot{b}), _), Nat.mul(40n, Ta.open_in(ys, b))), Nat.add(1760n, 0n))
    debt_new(Ta.sum(xs, Ta.Pot{b}), Ta.sum(xs, Ta.Own{b}), Ta.sum(xs, Ta.Adds{b}), Ta.open_in(xs, b), Ta.open_in(ys, b), Ta.sum(xs, Ta.Waits{b}), few, old, lag_at(xs, cells, b), wa, +z => pot_low(parts, xs, cells, olds, r, done, k, b, good, z))), Inr{waits_wake(xs, cells, b)})

def none_when(q: Bool, +xs: +List<Sp.Spot>, +b: Nat, +h: Ta.Outlet(xs, b, Ta.when(q, 0n))) -> Ta.Outlet(xs, b, 0n):
  match q:
    case True{}:
      h
    case False{}:
      h

def when_none(q: Bool, +xs: +List<Sp.Spot>, +b: Nat, +h: Ta.Outlet(xs, b, 0n)) -> Ta.Outlet(xs, b, Ta.when(q, 0n)):
  match q:
    case True{}:
      h
    case False{}:
      h

law owes_wake:
  for bs: +List<Nat>
  for +parts: +List<B.Part>
  for +xs: +List<Sp.Spot>
  for +cells: +List<B.Cell>
  for +olds: +List<B.Cell>
  for +r: Sp.Rule
  for +done: +List<Nat>
  for +k: Nat
  for +good: Sp.Good(parts, xs, cells, olds, r, Nil{}, done, k)
  for +few: Few(bs, xs)
  for +h: Ta.Owes(bs, xs, 0n, 0n)
  Ta.Owes(bs, Wa.wake_all(xs, cells), 0n, 0n)

def owes_wake(bs, parts, xs, cells, olds, r, done, k, good, few, h):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +br}:
      (f1, f2) = few
      (h1, h2) = h
      (when_none(Nat.is_eq(0n, b), Wa.wake_all(xs, cells), b, outlet_wake(parts, xs, cells, olds, r, done, k, b, good, f1, none_when(Nat.is_eq(0n, b), xs, b, h1))), owes_wake(br, parts, xs, cells, olds, r, done, k, good, f2, h2))

# ---- A phase conveyor and its end stay in step ----

# Everybody has had its update.
def Done(xs: +List<Sp.Spot>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{+x, r}:
      M.Both({Sp.fresh_of(x) == False{} : Bool}, Done(r))

def all_done(parts: +List<B.Part>, xs: +List<Sp.Spot>, cells: +List<B.Cell>, olds: +List<B.Cell>, +r: Sp.Rule, +done: +List<Nat>, +k: Nat, h: Sp.Good(parts, xs, cells, olds, r, Nil{}, done, k)) -> Done(xs):
  match parts xs cells olds:
    case Nil{} Nil{} Nil{} Nil{}:
      Unit{}
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}:
      (hd, tl) = h
      (fit, q) = hd
      (spot_ready(k, x, c, done, q), all_done(ps, xr, cs, os, r, done, 1n+k, tl))
    case Nil{} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(Done(Nil{}), h)
    case Nil{} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(Done(Nil{}), h)
    case Nil{} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Done(Nil{}), h)
    case Nil{} Con{+x, +xr} Nil{} Nil{}:
      Empty.absurd(Done(x <> xr), h)
    case Nil{} Con{+x, +xr} Nil{} Con{+c0, +os}:
      Empty.absurd(Done(x <> xr), h)
    case Nil{} Con{+x, +xr} Con{+c, +cs} Nil{}:
      Empty.absurd(Done(x <> xr), h)
    case Nil{} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Done(x <> xr), h)
    case Con{+p, +ps} Nil{} Nil{} Nil{}:
      Empty.absurd(Done(Nil{}), h)
    case Con{+p, +ps} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(Done(Nil{}), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(Done(Nil{}), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Done(Nil{}), h)
    case Con{+p, +ps} Con{+x, +xr} Nil{} Nil{}:
      Empty.absurd(Done(x <> xr), h)
    case Con{+p, +ps} Con{+x, +xr} Nil{} Con{+c0, +os}:
      Empty.absurd(Done(x <> xr), h)
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Nil{}:
      Empty.absurd(Done(x <> xr), h)

def lag_low(had: Bool, odd: Bool, full: Bool) -> T.Le(Sp.lag(True{}, had, odd, full, True{}), Sp.lag(False{}, had, odd, full, False{})):
  match had odd full:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

def lag_fall(room: Bool, +a: Nat, +b: Nat, +r: Nat, +l: T.Le(a, b), +h: T.Le(Sp.lag_of(room, b), r)) -> T.Le(Sp.lag_of(room, a), r):
  match room:
    case True{}:
      A.zero_le(r)
    case False{}:
      A.le_trans(a, b, r, l, h)

def drawn_wake(y: Sp.Spot, +nap: Bool, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +fr: {Sp.fresh_of(y) == False{} : Bool}, h: Sp.Drawn(j, False{}, item, n, odd, had, Some{y})) -> Sp.Drawn(j, True{}, item, n, odd, had, Some{Wa.wake_spot(y, nap)}):
  match y:
    case Sp.Tail{+end, +it, +k, +r, +g, +from}:
      (a, h1) = h
      (b, c) = h1
      (a, (b, lag_fall(Nat.is_lt(n, 10n), Sp.lag(True{}, had, odd, Sp.is_full(k), True{}), Sp.lag(False{}, had, odd, Sp.is_full(k), False{}), r, lag_low(had, odd, Sp.is_full(k)),
        (%fr : T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(False{}, had, odd, Sp.is_full(k), _)), r)
          c))))
    case Sp.Melt{a, b, c, d, e, f, g, i, k}:
      h
    case Sp.Head{a, b, c, d, e}:
      h
    case Sp.Drain{a, b, c, d, e}:
      h
    case Sp.Link{a, b, c, d, e, f}:
      h
    case Sp.Idle{a}:
      h
    case Sp.Rest{}:
      h

def pulls_wake(y: Sp.Spot, +nap: Bool, +j: Nat, +item: M.Item, h: Sp.Pulls(j, item, Some{y})) -> Sp.Pulls(j, item, Some{Wa.wake_spot(y, nap)}):
  match y:
    case Sp.Link{a, b, c, d, e, f}:
      h
    case Sp.Tail{a, b, c, d, e, f}:
      h
    case Sp.Melt{a, b, c, d, e, f, g, i, k}:
      h
    case Sp.Head{a, b, c, d, e}:
      h
    case Sp.Drain{a, b, c, d, e}:
      h
    case Sp.Idle{a}:
      h
    case Sp.Rest{}:
      h

def drawn_get(zs: +List<Sp.Spot>, cs: +List<B.Cell>, i: Nat, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +d: Done(zs), h: Sp.Drawn(j, False{}, item, n, odd, had, List.get(&2, Sp.Spot, zs, i))) ->
    Sp.Drawn(j, True{}, item, n, odd, had, List.get(&2, Sp.Spot, Wa.wake_all(zs, cs), i)):
  match zs i:
    case Nil{} i:
      h
    case Con{+x, +r} 0n:
      (a, b) = d
      drawn_wake(x, Wa.nap_head(cs), j, item, n, odd, had, a, h)
    case Con{+x, +r} 1n+i:
      (a, b) = d
      drawn_get(r, Wa.after_head(cs), i, j, item, n, odd, had, b, h)

def pulls_get(zs: +List<Sp.Spot>, cs: +List<B.Cell>, i: Nat, +j: Nat, +item: M.Item, h: Sp.Pulls(j, item, List.get(&2, Sp.Spot, zs, i))) -> Sp.Pulls(j, item, List.get(&2, Sp.Spot, Wa.wake_all(zs, cs), i)):
  match zs i:
    case Nil{} i:
      h
    case Con{+x, +r} 0n:
      pulls_wake(x, Wa.nap_head(cs), j, item, h)
    case Con{+x, +r} 1n+i:
      pulls_get(r, Wa.after_head(cs), i, j, item, h)

def tie_wake(x: Sp.Spot, +nap: Bool, +zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, +fr: {Sp.fresh_of(x) == False{} : Bool}, +d: Done(zs), h: Sp.Tie(zs, j, x)) -> Sp.Tie(Wa.wake_all(zs, cs), j, Wa.wake_spot(x, nap)):
  match x:
    case Sp.Link{+fresh, +item, +n, +odd, +had, +far}:
      drawn_get(zs, cs, far, j, item, n, odd, had, d, (%fr : Sp.Drawn(j, _, item, n, odd, had, List.get(&2, Sp.Spot, zs, far))
        h))
    case Sp.Tail{+fresh, +item, +n, +r, +g, +from}:
      pulls_get(zs, cs, from, j, item, h)
    case Sp.Melt{a, b, c, d, e, f, g, i, k}:
      Unit{}
    case Sp.Head{a, b, c, d, e}:
      Unit{}
    case Sp.Drain{a, b, c, d, e}:
      Unit{}
    case Sp.Idle{a}:
      Unit{}
    case Sp.Rest{}:
      Unit{}

def ties_wake(xs: +List<Sp.Spot>, +ds: +List<B.Cell>, +zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, dx: Done(xs), +d: Done(zs), h: Sp.Ties(xs, zs, j)) -> Sp.Ties(Wa.wake_all(xs, ds), Wa.wake_all(zs, cs), j):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (a, b) = dx
      (u, v) = h
      (tie_wake(x, Wa.nap_head(ds), zs, cs, j, a, d, u), ties_wake(r, Wa.after_head(ds), zs, cs, 1n+j, b, d, v))

law outlets_wake:
  for +bs: +List<Nat>
  for +parts: +List<B.Part>
  for +xs: +List<Sp.Spot>
  for +cells: +List<B.Cell>
  for +olds: +List<B.Cell>
  for +r: Sp.Rule
  for +done: +List<Nat>
  for +k: Nat
  for +good: Sp.Good(parts, xs, cells, olds, r, Nil{}, done, k)
  for +few: Few(bs, xs)
  for +h: Ta.Outlets(bs, xs, 0n, 0n)
  Ta.Outlets(bs, Wa.wake_all(xs, cells), 0n, 0n)

def outlets_wake(bs, parts, xs, cells, olds, r, done, k, good, few, h):
  +d = {all_done(parts, xs, cells, olds, r, done, k, good) : Done(xs)}
  (owes_wake(bs, parts, xs, cells, olds, r, done, k, good, few, M.fst(Ta.Owes(bs, xs, 0n, 0n), Sp.Ties(xs, xs, 0n), h)), ties_wake(xs, cells, xs, cells, 0n, d, d, M.snd(Ta.Owes(bs, xs, 0n, 0n), Sp.Ties(xs, xs, 0n), h)))
