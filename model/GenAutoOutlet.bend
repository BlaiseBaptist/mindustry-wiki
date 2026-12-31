import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoPay.bend as Pa
import ./GenAutoTally.bend as Ta
import ./GenAutoTies.bend as Tz
import ./Drift.bend as Dr
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# What an outlet owes its makers stays bounded: through every item that goes on it, and through every maker's update.
# AutoOutlet for any recipe. qq: the maker and its short; an item counts its pace.

# ---- An item goes on ----

def on_here(+qq: Ta.Of, +xs: +List<C.Spot>, +ys: +List<C.Spot>, +b: Nat, +a: Nat, +x: Nat, +some: T.Le(1n, a), +e1: {Ta.sum(qq, ys, Ta.Pot{b}) == Ta.sum(qq, xs, Ta.Pot{b}) : Nat}, +e2: {Ta.sum(qq, ys, Ta.Adds{b}) == Ta.sum(qq, xs, Ta.Adds{b}) : Nat},
  +f: {Ta.open_in(ys, b) == Nat.add(Ta.open_in(xs, b), a) : Nat}, +h: Ta.Outlet(qq, xs, b, x)) -> Ta.Outlet(qq, ys, b, Nat.add(Nat.mul(Ta.pace_of(qq), a), x)):
  ((%Equal.sym(Nat, Ta.sum(qq, ys, Ta.Pot{b}), Ta.sum(qq, xs, Ta.Pot{b}), e1) : T.Le(Nat.add(Nat.add(_, Ta.sum(qq, ys, Ta.Adds{b})), Nat.mul(Ta.pace_of(qq), Ta.open_in(ys, b))), Nat.add(Ta.limit_of(qq), Nat.add(Nat.mul(Ta.pace_of(qq), a), x)))
    %Equal.sym(Nat, Ta.sum(qq, ys, Ta.Adds{b}), Ta.sum(qq, xs, Ta.Adds{b}), e2) : T.Le(Nat.add(Nat.add(Ta.sum(qq, xs, Ta.Pot{b}), _), Nat.mul(Ta.pace_of(qq), Ta.open_in(ys, b))), Nat.add(Ta.limit_of(qq), Nat.add(Nat.mul(Ta.pace_of(qq), a), x)))
    %Equal.sym(Nat, Ta.open_in(ys, b), Nat.add(Ta.open_in(xs, b), a), f) : T.Le(Nat.add(Nat.add(Ta.sum(qq, xs, Ta.Pot{b}), Ta.sum(qq, xs, Ta.Adds{b})), Nat.mul(Ta.pace_of(qq), _)), Nat.add(Ta.limit_of(qq), Nat.add(Nat.mul(Ta.pace_of(qq), a), x)))
    Pa.grown(Ta.pace_of(qq), Ta.sum(qq, xs, Ta.Pot{b}), Ta.sum(qq, xs, Ta.Adds{b}), Ta.open_in(xs, b), a, x, Ta.limit_of(qq), M.fst(T.Le(Nat.add(Nat.add(Ta.sum(qq, xs, Ta.Pot{b}), Ta.sum(qq, xs, Ta.Adds{b})), Nat.mul(Ta.pace_of(qq), Ta.open_in(xs, b))), Nat.add(Ta.limit_of(qq), x)), St.OneOf(T.Le(1n, Ta.open_in(xs, b)), {Ta.sum(qq, xs, Ta.Waits{b}) == 0n : Nat}), h))),
   Inl{(%Equal.sym(Nat, Ta.open_in(ys, b), Nat.add(Ta.open_in(xs, b), a), f) : T.Le(1n, _)
     A.le_trans(1n, a, Nat.add(Ta.open_in(xs, b), a), some, A.le_add_l(Ta.open_in(xs, b), a)))})

def drain_val(qq: Ta.Of, k: Ta.Sel, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +o: M.Yes(Ta.for_outlets(k))) -> {Ta.val(qq, k, C.Drain{fresh, quick, side, due, s}) == 0n : Nat}:
  match qq k:
    case Ta.Of{+mk, +short} Ta.InLine{i, m}:
      {==}
    case Ta.Of{+mk, +short} Ta.Yet{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Did{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Worth{}:
      Empty.absurd({Ta.val(Ta.Of{mk, short}, Ta.Worth{}, C.Drain{fresh, quick, side, due, s}) == 0n : Nat}, M.clash(o))
    case Ta.Of{+mk, +short} Ta.Pot{b}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{b}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{b}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{b}:
      {==}

def drain_sum(+qq: Ta.Of, +xs: +List<C.Spot>, +j: Nat, +k: Ta.Sel, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +fresh2: Bool, +quick2: Bool, +side2: Bool, +due2: Dr.Due, +s2: Nat,
  +e: {List.get(&2, C.Spot, xs, j) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}, +o: M.Yes(Ta.for_outlets(k))) ->
    {Ta.sum(qq, List.set(&2, C.Spot, xs, j, C.Drain{fresh2, quick2, side2, due2, s2}), k) == Ta.sum(qq, xs, k) : Nat}:
  Ta.sum_same(qq, xs, j, k, C.Drain{fresh, quick, side, due, s}, C.Drain{fresh2, quick2, side2, due2, s2}, e,
    Equal.trans(Nat, Ta.val(qq, k, C.Drain{fresh, quick, side, due, s}), 0n, Ta.val(qq, k, C.Drain{fresh2, quick2, side2, due2, s2}), drain_val(qq, k, fresh, quick, side, due, s, o),
      Equal.sym(Nat, Ta.val(qq, k, C.Drain{fresh2, quick2, side2, due2, s2}), 0n, drain_val(qq, k, fresh2, quick2, side2, due2, s2, o))))

def outlet_on(+qq: Ta.Of, q: Bool, +b: Nat, +xs: +List<C.Spot>, +ys: +List<C.Spot>, +j: Nat, +a: Nat, +x: Nat, +some: T.Le(1n, a), +is0: {Nat.is_eq(j, b) == q : Bool},
  +e1: {Ta.sum(qq, ys, Ta.Pot{b}) == Ta.sum(qq, xs, Ta.Pot{b}) : Nat}, +e2: {Ta.sum(qq, ys, Ta.Adds{b}) == Ta.sum(qq, xs, Ta.Adds{b}) : Nat}, +e3: {Ta.sum(qq, ys, Ta.Waits{b}) == Ta.sum(qq, xs, Ta.Waits{b}) : Nat},
  f: {Nat.is_eq(j, b) == False{} : Bool} -> {Ta.open_in(ys, b) == Ta.open_in(xs, b) : Nat}, +u: {Ta.open_in(ys, j) == Nat.add(Ta.open_in(xs, j), a) : Nat}, +h: Ta.Outlet(qq, xs, b, C.when(q, x))) ->
    Ta.Outlet(qq, ys, b, C.when(q, Nat.add(Nat.mul(Ta.pace_of(qq), a), x))):
  match q:
    case False{}:
      Ta.outlet_as(qq, xs, ys, b, 0n, e1, e2, e3, f(is0), h)
    case True{}:
      on_here(qq, xs, ys, b, a, x, some, e1, e2, (%A.eq_of_is_eq(j, b, is0) : {Ta.open_in(ys, _) == Nat.add(Ta.open_in(xs, _), a) : Nat}
        u), h)

# An outlet's spot changes and it owes a more ticks.
law owes_on:
  for +qq: Ta.Of
  for bs: +List<Nat>
  for +xs: +List<C.Spot>
  for +j: Nat
  for +a: Nat
  for +x: Nat
  for +fresh: Bool
  for +quick: Bool
  for +side: Bool
  for +due: Dr.Due
  for +s: Nat
  for +fresh2: Bool
  for +quick2: Bool
  for +side2: Bool
  for +due2: Dr.Due
  for +e: {List.get(&2, C.Spot, xs, j) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}
  for +some: T.Le(1n, a)
  for +h: Ta.Owes(qq, bs, xs, j, x)
  Ta.Owes(qq, bs, List.set(&2, C.Spot, xs, j, C.Drain{fresh2, quick2, side2, due2, Nat.add(s, a)}), j, Nat.add(Nat.mul(Ta.pace_of(qq), a), x))

def owes_on(qq, bs, xs, j, a, x, fresh, quick, side, due, s, fresh2, quick2, side2, due2, e, some, h):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (o, c) = h
      +y = {C.Drain{fresh2, quick2, side2, due2, Nat.add(s, a)} : C.Spot}
      (outlet_on(qq, Nat.is_eq(j, b), b, xs, List.set(&2, C.Spot, xs, j, y), j, a, x, some, {==},
          drain_sum(qq, xs, j, Ta.Pot{b}, fresh, quick, side, due, s, fresh2, quick2, side2, due2, Nat.add(s, a), e, {==}),
          drain_sum(qq, xs, j, Ta.Adds{b}, fresh, quick, side, due, s, fresh2, quick2, side2, due2, Nat.add(s, a), e, {==}),
          drain_sum(qq, xs, j, Ta.Waits{b}, fresh, quick, side, due, s, fresh2, quick2, side2, due2, Nat.add(s, a), e, {==}),
          ne => Ta.open_other(xs, j, b, y, ne),
          Equal.trans(Nat, Ta.open_in(List.set(&2, C.Spot, xs, j, y), j), Nat.add(s, a), Nat.add(Ta.open_in(xs, j), a), Ta.open_at(xs, j, C.Drain{fresh, quick, side, due, s}, y, e),
            Equal.cong(Maybe<&2, C.Spot>, Nat, z => Nat.add(Ta.s_of(z), a), Some{C.Drain{fresh, quick, side, due, s}}, List.get(&2, C.Spot, xs, j), Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, xs, j), Some{C.Drain{fresh, quick, side, due, s}}, e))), o),
        owes_on(qq, r, xs, j, a, x, fresh, quick, side, due, s, fresh2, quick2, side2, due2, e, some, c))

law outlets_on:
  for +qq: Ta.Of
  for +bs: +List<Nat>
  for +xs: +List<C.Spot>
  for +j: Nat
  for +a: Nat
  for +x: Nat
  for +fresh: Bool
  for +quick: Bool
  for +side: Bool
  for +due: Dr.Due
  for +s: Nat
  for +fresh2: Bool
  for +quick2: Bool
  for +side2: Bool
  for +due2: Dr.Due
  for +e: {List.get(&2, C.Spot, xs, j) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}
  for +some: T.Le(1n, a)
  for h: Ta.Outlets(qq, bs, xs, j, x)
  Ta.Outlets(qq, bs, List.set(&2, C.Spot, xs, j, C.Drain{fresh2, quick2, side2, due2, Nat.add(s, a)}), j, Nat.add(Nat.mul(Ta.pace_of(qq), a), x))

def outlets_on(qq, bs, xs, j, a, x, fresh, quick, side, due, s, fresh2, quick2, side2, due2, e, some, h):
  (u, c) = h
  (owes_on(qq, bs, xs, j, a, x, fresh, quick, side, due, s, fresh2, quick2, side2, due2, e, some, u), Tz.ties_same(xs, j, C.Drain{fresh, quick, side, due, s}, C.Drain{fresh2, quick2, side2, due2, Nat.add(s, a)}, e, {==}, c))

# ---- A maker's update ends ----

def zero_off(+a: Nat, +u: Nat, +b: Nat, +h: T.Le(Nat.add(a, u), Nat.add(b, 0n))) -> T.Le(Nat.add(a, u), b):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}], [a, u, b], (h, Unit{}), {==})

def room0(+z: Nat, +x: Nat, +a: Nat, +h: T.Le(a, Nat.add(z, x))) -> T.Le(a, Nat.add(Nat.add(z, 0n), x)):
  T.lin(T.Claim{T.V{2n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, [T.Claim{T.V{2n}, T.Plus{T.V{0n}, T.V{1n}}}], [z, x, a], (h, Unit{}), {==})

def when_none(q: Bool) -> {C.when(q, 0n) == 0n : Nat}:
  match q:
    case True{}:
      {==}
    case False{}:
      {==}

def no_extra(+qq: Ta.Of, +xs: +List<C.Spot>, +b: Nat, +q: Bool, +h: Ta.Outlet(qq, xs, b, 0n)) -> Ta.Outlet(qq, xs, b, C.when(q, 0n)):
  %Equal.sym(Nat, C.when(q, 0n), 0n, when_none(q)) : Ta.Outlet(qq, xs, b, _)
  h

def Quiet(+made: Nat, +s: Nat) -> Data:
  St.OneOf({made == 0n : Nat}, T.Le(1n, s))

# w: what waited in makers that were updated before, w2: with this one.
def still(+w: Nat, +w2: Nat, +made: Nat, +s: Nat, +e: {Nat.add(w2, 0n) == Nat.add(w, made) : Nat}, was: St.OneOf(T.Le(1n, s), {w == 0n : Nat}), now: Quiet(made, s)) -> St.OneOf(T.Le(1n, s), {w2 == 0n : Nat}):
  match was now:
    case Inl{+a} n:
      Inl{a}
    case Inr{+a} Inr{+b}:
      Inl{b}
    case Inr{+a} Inl{+b}:
      Inr{Equal.trans(Nat, w2, Nat.add(w2, 0n), 0n, Equal.sym(Nat, Nat.add(w2, 0n), w2, A.add_zero(w2)),
        Equal.trans(Nat, Nat.add(w2, 0n), Nat.add(w, made), 0n, e, (%Equal.sym(Nat, w, 0n, a) : {Nat.add(_, made) == 0n : Nat}
          b)))}

def outlet_end(+qq: Ta.Of, q: Bool, +xs: +List<C.Spot>, +ys: +List<C.Spot>, +b: Nat, +x: Nat, +vp: Nat, +vp2: Nat, +u: Nat, +made: Nat, +c: T.Le(Nat.add(vp2, x), Nat.add(u, vp)),
  +e1: T.Le(Nat.add(Ta.sum(qq, ys, Ta.Pot{b}), C.when(q, vp)), Nat.add(Ta.sum(qq, xs, Ta.Pot{b}), C.when(q, vp2))), +e2: T.Le(Nat.add(Ta.sum(qq, ys, Ta.Adds{b}), C.when(q, u)), Nat.add(Ta.sum(qq, xs, Ta.Adds{b}), C.when(q, 0n))),
  +e3: {Nat.add(Ta.sum(qq, ys, Ta.Waits{b}), C.when(q, 0n)) == Nat.add(Ta.sum(qq, xs, Ta.Waits{b}), C.when(q, made)) : Nat}, +f: {Ta.open_in(ys, b) == Ta.open_in(xs, b) : Nat},
  +now: Quiet(C.when(q, made), Ta.open_in(xs, b)), +h: Ta.Outlet(qq, xs, b, C.when(q, x))) -> Ta.Outlet(qq, ys, b, 0n):
  match q:
    case True{}:
      (o, w) = h
      %Equal.sym(Nat, Ta.open_in(ys, b), Ta.open_in(xs, b), f) : M.Both(T.Le(Nat.add(Nat.add(Ta.sum(qq, ys, Ta.Pot{b}), Ta.sum(qq, ys, Ta.Adds{b})), Nat.mul(Ta.pace_of(qq), _)), Nat.add(Ta.limit_of(qq), 0n)), St.OneOf(T.Le(1n, _), {Ta.sum(qq, ys, Ta.Waits{b}) == 0n : Nat}))
      (Pa.settled(Ta.sum(qq, xs, Ta.Pot{b}), Ta.sum(qq, xs, Ta.Adds{b}), Ta.sum(qq, ys, Ta.Pot{b}), Ta.sum(qq, ys, Ta.Adds{b}), Nat.mul(Ta.pace_of(qq), Ta.open_in(xs, b)), x, vp, vp2, u, Nat.add(Ta.limit_of(qq), 0n), e1, zero_off(Ta.sum(qq, ys, Ta.Adds{b}), u, Ta.sum(qq, xs, Ta.Adds{b}), e2), c, room0(Ta.limit_of(qq), x, Nat.add(Nat.add(Ta.sum(qq, xs, Ta.Pot{b}), Ta.sum(qq, xs, Ta.Adds{b})), Nat.mul(Ta.pace_of(qq), Ta.open_in(xs, b))), o)),
        still(Ta.sum(qq, xs, Ta.Waits{b}), Ta.sum(qq, ys, Ta.Waits{b}), made, Ta.open_in(xs, b), e3, w, now))
    case False{}:
      (o, w) = h
      %Equal.sym(Nat, Ta.open_in(ys, b), Ta.open_in(xs, b), f) : M.Both(T.Le(Nat.add(Nat.add(Ta.sum(qq, ys, Ta.Pot{b}), Ta.sum(qq, ys, Ta.Adds{b})), Nat.mul(Ta.pace_of(qq), _)), Nat.add(Ta.limit_of(qq), 0n)), St.OneOf(T.Le(1n, _), {Ta.sum(qq, ys, Ta.Waits{b}) == 0n : Nat}))
      (Pa.settled(Ta.sum(qq, xs, Ta.Pot{b}), Ta.sum(qq, xs, Ta.Adds{b}), Ta.sum(qq, ys, Ta.Pot{b}), Ta.sum(qq, ys, Ta.Adds{b}), Nat.mul(Ta.pace_of(qq), Ta.open_in(xs, b)), 0n, 0n, 0n, 0n, Nat.add(Ta.limit_of(qq), 0n), e1, zero_off(Ta.sum(qq, ys, Ta.Adds{b}), 0n, Ta.sum(qq, xs, Ta.Adds{b}), e2), {==}, room0(Ta.limit_of(qq), 0n, Nat.add(Nat.add(Ta.sum(qq, xs, Ta.Pot{b}), Ta.sum(qq, xs, Ta.Adds{b})), Nat.mul(Ta.pace_of(qq), Ta.open_in(xs, b))), o)),
        still(Ta.sum(qq, xs, Ta.Waits{b}), Ta.sum(qq, ys, Ta.Waits{b}), 0n, Ta.open_in(xs, b), e3, w, now))

def quiet_at(q: Bool, +out: Nat, +b: Nat, +made: Nat, +xs: +List<C.Spot>, +is0: {Nat.is_eq(out, b) == q : Bool}, now: Quiet(made, Ta.open_in(xs, out))) -> Quiet(C.when(q, made), Ta.open_in(xs, b)):
  match q now:
    case False{} n:
      Inl{{==}}
    case True{} Inl{e}:
      Inl{e}
    case True{} Inr{e}:
      Inr{(%A.eq_of_is_eq(out, b, is0) : T.Le(1n, Ta.open_in(xs, _))
        e)}

def paid_one(+t: Nat, +c: Nat, +g: Nat, +made: Nat, +steps: Nat, +made2: Nat, +steps2: Nat, +n: Nat,
  +h: T.Le(Nat.add(Nat.add(Nat.mul(t, made2), Nat.mul(c, steps2)), Nat.mul(t, n)), Nat.add(c, Nat.add(Nat.mul(t, made), Nat.mul(c, steps))))) ->
    T.Le(Nat.add(Pa.pot(t, c, g, made2, steps2), Pa.given(t, g, n)), Nat.add(Nat.mul(Nat.mul(5n, g), c), Pa.pot(t, c, g, made, steps))):
  +one = {A.mul_one(c) : {Nat.mul(c, 1n) == c : Nat}}
  %one : T.Le(Nat.add(Pa.pot(t, c, g, made2, steps2), Pa.given(t, g, n)), Nat.add(Nat.mul(Nat.mul(5n, g), _), Pa.pot(t, c, g, made, steps)))
  Pa.paid(t, c, g, 1n, made, steps, made2, steps2, n, (%Equal.sym(Nat, Nat.mul(c, 1n), c, one) : T.Le(Nat.add(Nat.add(Nat.mul(t, made2), Nat.mul(c, steps2)), Nat.mul(t, n)), Nat.add(_, Nat.add(Nat.mul(t, made), Nat.mul(c, steps))))
    h))

# n items went out, and at most one step was done: a craft that ended had at least pace steps.
law owes_end:
  for +mk: G.Maker
  for +short: Nat
  for bs: +List<Nat>
  for +xs: +List<C.Spot>
  for +i: Nat
  for +n: Nat
  for +did0: Bool
  for +did: Bool
  for +out: Nat
  for +g: Nat
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +held2: +List<Nat>
  for +steps2: Nat
  for +rest2: Nat
  for +e: {List.get(&2, C.Spot, xs, i) == Some{C.Make{True{}, did0, out, g, held, steps, rest}} : Maybe<&2, C.Spot>}
  for +pay: T.Le(Nat.add(Nat.add(Nat.mul(C.pace(mk, short), Ta.made(mk, held2)), Nat.mul(G.count_of(mk), steps2)), Nat.mul(C.pace(mk, short), n)), Nat.add(G.count_of(mk), Nat.add(Nat.mul(C.pace(mk, short), Ta.made(mk, held)), Nat.mul(G.count_of(mk), steps))))
  for +now: Quiet(Ta.made(mk, held2), Ta.open_in(xs, out))
  for +h: Ta.Owes(Ta.Of{mk, short}, bs, xs, out, Pa.given(C.pace(mk, short), g, n))
  Ta.Owes(Ta.Of{mk, short}, bs, List.set(&2, C.Spot, xs, i, C.Make{False{}, did, out, g, held2, steps2, rest2}), 0n, 0n)

def owes_end(mk, short, bs, xs, i, n, did0, did, out, g, held, steps, rest, held2, steps2, rest2, e, pay, now, h):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (o, c) = h
      +x = {C.Make{True{}, did0, out, g, held, steps, rest} : C.Spot}
      +y = {C.Make{False{}, did, out, g, held2, steps2, rest2} : C.Spot}
      +q = {Ta.Of{mk, short} : Ta.Of}
      (no_extra(q, List.set(&2, C.Spot, xs, i, y), b, Nat.is_eq(0n, b),
          outlet_end(q, Nat.is_eq(out, b), xs, List.set(&2, C.Spot, xs, i, y), b, Pa.given(C.pace(mk, short), g, n), Ta.pot(mk, short, g, held, steps), Ta.pot(mk, short, g, held2, steps2), Nat.mul(Nat.mul(5n, g), G.count_of(mk)), Ta.made(mk, held2),
            paid_one(C.pace(mk, short), G.count_of(mk), g, Ta.made(mk, held), steps, Ta.made(mk, held2), steps2, n, pay),
            Ta.sum_up(q, xs, i, Ta.Pot{b}, x, y, e), Ta.sum_up(q, xs, i, Ta.Adds{b}, x, y, e), Ta.sum_set(q, xs, i, Ta.Waits{b}, x, y, e),
            Ta.open_same(Nat.is_eq(i, b), xs, i, b, x, y, e, {==}, {==}), quiet_at(Nat.is_eq(out, b), out, b, Ta.made(mk, held2), xs, {==}, now), o)),
        owes_end(mk, short, r, xs, i, n, did0, did, out, g, held, steps, rest, held2, steps2, rest2, e, pay, now, c))

law outlets_end:
  for +mk: G.Maker
  for +short: Nat
  for +bs: +List<Nat>
  for +xs: +List<C.Spot>
  for +i: Nat
  for +n: Nat
  for +did0: Bool
  for +did: Bool
  for +out: Nat
  for +g: Nat
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +held2: +List<Nat>
  for +steps2: Nat
  for +rest2: Nat
  for +e: {List.get(&2, C.Spot, xs, i) == Some{C.Make{True{}, did0, out, g, held, steps, rest}} : Maybe<&2, C.Spot>}
  for +pay: T.Le(Nat.add(Nat.add(Nat.mul(C.pace(mk, short), Ta.made(mk, held2)), Nat.mul(G.count_of(mk), steps2)), Nat.mul(C.pace(mk, short), n)), Nat.add(G.count_of(mk), Nat.add(Nat.mul(C.pace(mk, short), Ta.made(mk, held)), Nat.mul(G.count_of(mk), steps))))
  for +now: Quiet(Ta.made(mk, held2), Ta.open_in(xs, out))
  for h: Ta.Outlets(Ta.Of{mk, short}, bs, xs, out, Pa.given(C.pace(mk, short), g, n))
  Ta.Outlets(Ta.Of{mk, short}, bs, List.set(&2, C.Spot, xs, i, C.Make{False{}, did, out, g, held2, steps2, rest2}), 0n, 0n)

def outlets_end(mk, short, bs, xs, i, n, did0, did, out, g, held, steps, rest, held2, steps2, rest2, e, pay, now, h):
  (u, c) = h
  (owes_end(mk, short, bs, xs, i, n, did0, did, out, g, held, steps, rest, held2, steps2, rest2, e, pay, now, u), Tz.ties_same(xs, i, C.Make{True{}, did0, out, g, held, steps, rest}, C.Make{False{}, did, out, g, held2, steps2, rest2}, e, {==}, c))
