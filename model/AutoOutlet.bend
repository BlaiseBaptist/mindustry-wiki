import Base
import ./Arith.bend as A
import ./AutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./AutoTies.bend as Tz
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# What an outlet owes its smelters stays bounded: through every silicon that
# goes on it, and through every smelter's update.

# What n silicon count for on the outlet of a smelter.
def given(+g: Nat, +n: Nat) -> Nat:
  Nat.mul(Nat.mul(5n, g), Nat.mul(40n, n))

def given_more(+g: Nat, +n: Nat) -> {given(g, 1n+n) == Nat.add(Nat.mul(40n, Nat.mul(5n, g)), given(g, n)) : Nat}:
  %Equal.sym(Nat, Nat.mul(40n, 1n+n), Nat.add(40n, Nat.mul(40n, n)), A.mul_succ(40n, n)) : {Nat.mul(Nat.mul(5n, g), _) == Nat.add(Nat.mul(40n, Nat.mul(5n, g)), given(g, n)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(5n, g), Nat.add(40n, Nat.mul(40n, n))), Nat.add(Nat.mul(Nat.mul(5n, g), 40n), given(g, n)), A.mul_add(Nat.mul(5n, g), 40n, Nat.mul(40n, n))) :
    {_ == Nat.add(Nat.mul(40n, Nat.mul(5n, g)), given(g, n)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(5n, g), 40n), Nat.mul(40n, Nat.mul(5n, g)), A.mul_comm(Nat.mul(5n, g), 40n)) : {Nat.add(_, given(g, n)) == Nat.add(Nat.mul(40n, Nat.mul(5n, g)), given(g, n)) : Nat}
  {==}

# ---- A silicon goes on ----

def grown(+p: Nat, +q: Nat, +s: Nat, +a: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.add(p, q), Nat.mul(40n, s)), Nat.add(1760n, x))) ->
    T.Le(Nat.add(Nat.add(p, q), Nat.mul(40n, Nat.add(s, a))), Nat.add(1760n, Nat.add(Nat.mul(40n, a), x))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{40n, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1760n}, T.Plus{T.Times{40n, T.V{3n}}, T.V{4n}}}},
    [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.Plus{T.K{1760n}, T.V{4n}}}], [p, q, s, a, x], (h, Unit{}), {==})

def on_here(+xs: +List<Sp.Spot>, +ys: +List<Sp.Spot>, +b: Nat, +a: Nat, +x: Nat, +some: T.Le(1n, a), +e1: {Ta.sum(ys, Ta.Pot{b}) == Ta.sum(xs, Ta.Pot{b}) : Nat}, +e2: {Ta.sum(ys, Ta.Adds{b}) == Ta.sum(xs, Ta.Adds{b}) : Nat},
  +f: {Ta.open_in(ys, b) == Nat.add(Ta.open_in(xs, b), a) : Nat}, +h: Ta.Outlet(xs, b, x)) -> Ta.Outlet(ys, b, Nat.add(Nat.mul(40n, a), x)):
  ((%Equal.sym(Nat, Ta.sum(ys, Ta.Pot{b}), Ta.sum(xs, Ta.Pot{b}), e1) : T.Le(Nat.add(Nat.add(_, Ta.sum(ys, Ta.Adds{b})), Nat.mul(40n, Ta.open_in(ys, b))), Nat.add(1760n, Nat.add(Nat.mul(40n, a), x)))
    %Equal.sym(Nat, Ta.sum(ys, Ta.Adds{b}), Ta.sum(xs, Ta.Adds{b}), e2) : T.Le(Nat.add(Nat.add(Ta.sum(xs, Ta.Pot{b}), _), Nat.mul(40n, Ta.open_in(ys, b))), Nat.add(1760n, Nat.add(Nat.mul(40n, a), x)))
    %Equal.sym(Nat, Ta.open_in(ys, b), Nat.add(Ta.open_in(xs, b), a), f) : T.Le(Nat.add(Nat.add(Ta.sum(xs, Ta.Pot{b}), Ta.sum(xs, Ta.Adds{b})), Nat.mul(40n, _)), Nat.add(1760n, Nat.add(Nat.mul(40n, a), x)))
    grown(Ta.sum(xs, Ta.Pot{b}), Ta.sum(xs, Ta.Adds{b}), Ta.open_in(xs, b), a, x, M.fst(T.Le(Nat.add(Nat.add(Ta.sum(xs, Ta.Pot{b}), Ta.sum(xs, Ta.Adds{b})), Nat.mul(40n, Ta.open_in(xs, b))), Nat.add(1760n, x)), St.OneOf(T.Le(1n, Ta.open_in(xs, b)), {Ta.sum(xs, Ta.Waits{b}) == 0n : Nat}), h))),
   Inl{(%Equal.sym(Nat, Ta.open_in(ys, b), Nat.add(Ta.open_in(xs, b), a), f) : T.Le(1n, _)
     A.le_trans(1n, a, Nat.add(Ta.open_in(xs, b), a), some, A.le_add_l(Ta.open_in(xs, b), a)))})

def drain_val(k: Ta.Sel, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +o: M.Yes(Ta.for_outlets(k))) -> {Ta.val(k, Sp.Drain{fresh, quick, side, due, s}) == 0n : Nat}:
  match k:
    case Ta.InLine{i, m}:
      {==}
    case Ta.Yet{}:
      {==}
    case Ta.Did{}:
      {==}
    case Ta.Worth{}:
      Empty.absurd({Ta.val(Ta.Worth{}, Sp.Drain{fresh, quick, side, due, s}) == 0n : Nat}, M.clash(o))
    case Ta.Pot{b}:
      {==}
    case Ta.Adds{b}:
      {==}
    case Ta.Own{b}:
      {==}
    case Ta.Waits{b}:
      {==}

def drain_sum(+xs: +List<Sp.Spot>, +j: Nat, +k: Ta.Sel, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +fresh2: Bool, +quick2: Bool, +side2: Bool, +due2: Dr.Due, +s2: Nat,
  +e: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +o: M.Yes(Ta.for_outlets(k))) ->
    {Ta.sum(List.set(&2, Sp.Spot, xs, j, Sp.Drain{fresh2, quick2, side2, due2, s2}), k) == Ta.sum(xs, k) : Nat}:
  Ta.sum_same(xs, j, k, Sp.Drain{fresh, quick, side, due, s}, Sp.Drain{fresh2, quick2, side2, due2, s2}, e,
    Equal.trans(Nat, Ta.val(k, Sp.Drain{fresh, quick, side, due, s}), 0n, Ta.val(k, Sp.Drain{fresh2, quick2, side2, due2, s2}), drain_val(k, fresh, quick, side, due, s, o),
      Equal.sym(Nat, Ta.val(k, Sp.Drain{fresh2, quick2, side2, due2, s2}), 0n, drain_val(k, fresh2, quick2, side2, due2, s2, o))))

def outlet_on(q: Bool, +b: Nat, +xs: +List<Sp.Spot>, +ys: +List<Sp.Spot>, +j: Nat, +a: Nat, +x: Nat, +some: T.Le(1n, a), +is0: {Nat.is_eq(j, b) == q : Bool},
  +e1: {Ta.sum(ys, Ta.Pot{b}) == Ta.sum(xs, Ta.Pot{b}) : Nat}, +e2: {Ta.sum(ys, Ta.Adds{b}) == Ta.sum(xs, Ta.Adds{b}) : Nat}, +e3: {Ta.sum(ys, Ta.Waits{b}) == Ta.sum(xs, Ta.Waits{b}) : Nat},
  f: {Nat.is_eq(j, b) == False{} : Bool} -> {Ta.open_in(ys, b) == Ta.open_in(xs, b) : Nat}, +u: {Ta.open_in(ys, j) == Nat.add(Ta.open_in(xs, j), a) : Nat}, +h: Ta.Outlet(xs, b, Ta.when(q, x))) ->
    Ta.Outlet(ys, b, Ta.when(q, Nat.add(Nat.mul(40n, a), x))):
  match q:
    case False{}:
      Ta.outlet_as(xs, ys, b, 0n, e1, e2, e3, f(is0), h)
    case True{}:
      on_here(xs, ys, b, a, x, some, e1, e2, (%A.eq_of_is_eq(j, b, is0) : {Ta.open_in(ys, _) == Nat.add(Ta.open_in(xs, _), a) : Nat}
        u), h)

# An outlet's spot changes and it owes a more ticks.
law owes_on:
  for bs: +List<Nat>
  for +xs: +List<Sp.Spot>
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
  for +e: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}
  for +some: T.Le(1n, a)
  for +h: Ta.Owes(bs, xs, j, x)
  Ta.Owes(bs, List.set(&2, Sp.Spot, xs, j, Sp.Drain{fresh2, quick2, side2, due2, Nat.add(s, a)}), j, Nat.add(Nat.mul(40n, a), x))

def owes_on(bs, xs, j, a, x, fresh, quick, side, due, s, fresh2, quick2, side2, due2, e, some, h):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (o, c) = h
      +y = {Sp.Drain{fresh2, quick2, side2, due2, Nat.add(s, a)} : Sp.Spot}
      (outlet_on(Nat.is_eq(j, b), b, xs, List.set(&2, Sp.Spot, xs, j, y), j, a, x, some, {==},
          drain_sum(xs, j, Ta.Pot{b}, fresh, quick, side, due, s, fresh2, quick2, side2, due2, Nat.add(s, a), e, {==}),
          drain_sum(xs, j, Ta.Adds{b}, fresh, quick, side, due, s, fresh2, quick2, side2, due2, Nat.add(s, a), e, {==}),
          drain_sum(xs, j, Ta.Waits{b}, fresh, quick, side, due, s, fresh2, quick2, side2, due2, Nat.add(s, a), e, {==}),
          ne => Ta.open_other(xs, j, b, y, ne),
          Equal.trans(Nat, Ta.open_in(List.set(&2, Sp.Spot, xs, j, y), j), Nat.add(s, a), Nat.add(Ta.open_in(xs, j), a), Ta.open_at(xs, j, Sp.Drain{fresh, quick, side, due, s}, y, e),
            Equal.cong(Maybe<&2, Sp.Spot>, Nat, z => Nat.add(Ta.s_of(z), a), Some{Sp.Drain{fresh, quick, side, due, s}}, List.get(&2, Sp.Spot, xs, j), Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, xs, j), Some{Sp.Drain{fresh, quick, side, due, s}}, e))), o),
        owes_on(r, xs, j, a, x, fresh, quick, side, due, s, fresh2, quick2, side2, due2, e, some, c))

law outlets_on:
  for +bs: +List<Nat>
  for +xs: +List<Sp.Spot>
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
  for +e: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}
  for +some: T.Le(1n, a)
  for h: Ta.Outlets(bs, xs, j, x)
  Ta.Outlets(bs, List.set(&2, Sp.Spot, xs, j, Sp.Drain{fresh2, quick2, side2, due2, Nat.add(s, a)}), j, Nat.add(Nat.mul(40n, a), x))

def outlets_on(bs, xs, j, a, x, fresh, quick, side, due, s, fresh2, quick2, side2, due2, e, some, h):
  (u, c) = h
  (owes_on(bs, xs, j, a, x, fresh, quick, side, due, s, fresh2, quick2, side2, due2, e, some, u), Tz.ties_same(xs, j, Sp.Drain{fresh, quick, side, due, s}, Sp.Drain{fresh2, quick2, side2, due2, Nat.add(s, a)}, e, {==}, c))

# ---- A smelter's update ends ----

# n silicon went out and at most one step was done.
def paid(+g: Nat, +made: Nat, +steps: Nat, +made2: Nat, +steps2: Nat, +n: Nat, +h: T.Le(Nat.add(Nat.add(Nat.mul(40n, made2), steps2), Nat.mul(40n, n)), 1n+Nat.add(Nat.mul(40n, made), steps))) ->
    T.Le(Nat.add(Ta.pot(g, made2, steps2), given(g, n)), Nat.add(Nat.mul(5n, g), Ta.pot(g, made, steps))):
  +u = {Nat.mul(5n, g) : Nat}
  +a = {Nat.add(Nat.mul(40n, made2), steps2) : Nat}
  +b = {Nat.add(Nat.mul(40n, made), steps) : Nat}
  %A.mul_add(u, a, Nat.mul(40n, n)) : T.Le(_, Nat.add(u, Nat.mul(u, b)))
  %A.mul_succ(u, b) : T.Le(Nat.mul(u, Nat.add(a, Nat.mul(40n, n))), _)
  A.mul_le_mul_l(u, Nat.add(a, Nat.mul(40n, n)), 1n+b, h)

def less(+p: Nat, +q: Nat, +p2: Nat, +q2: Nat, +s: Nat, +x: Nat, +vp: Nat, +vp2: Nat, +u: Nat, +a: T.Le(Nat.add(p2, vp), Nat.add(p, vp2)), +b: T.Le(Nat.add(q2, u), Nat.add(q, 0n)),
  +c: T.Le(Nat.add(vp2, x), Nat.add(u, vp)), +h: T.Le(Nat.add(Nat.add(p, q), s), Nat.add(1760n, x))) -> T.Le(Nat.add(Nat.add(p2, q2), s), 1760n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.K{1760n}},
    [T.Claim{T.Plus{T.V{2n}, T.V{6n}}, T.Plus{T.V{0n}, T.V{7n}}}, T.Claim{T.Plus{T.V{3n}, T.V{8n}}, T.Plus{T.V{1n}, T.K{0n}}}, T.Claim{T.Plus{T.V{7n}, T.V{5n}}, T.Plus{T.V{8n}, T.V{6n}}},
      T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.K{1760n}, T.V{5n}}}],
    [p, q, p2, q2, s, x, vp, vp2, u], (a, (b, (c, (h, Unit{})))), {==})

def when_none(q: Bool) -> {Ta.when(q, 0n) == 0n : Nat}:
  match q:
    case True{}:
      {==}
    case False{}:
      {==}

def no_extra(+xs: +List<Sp.Spot>, +b: Nat, +q: Bool, +h: Ta.Outlet(xs, b, 0n)) -> Ta.Outlet(xs, b, Ta.when(q, 0n)):
  %Equal.sym(Nat, Ta.when(q, 0n), 0n, when_none(q)) : Ta.Outlet(xs, b, _)
  h

def Quiet(+made: Nat, +s: Nat) -> Data:
  St.OneOf({made == 0n : Nat}, T.Le(1n, s))

# w: what waited in smelters that were updated before, w2: with this one.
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

def outlet_end(q: Bool, +xs: +List<Sp.Spot>, +ys: +List<Sp.Spot>, +b: Nat, +x: Nat, +vp: Nat, +vp2: Nat, +u: Nat, +made: Nat, +c: T.Le(Nat.add(vp2, x), Nat.add(u, vp)),
  +e1: T.Le(Nat.add(Ta.sum(ys, Ta.Pot{b}), Ta.when(q, vp)), Nat.add(Ta.sum(xs, Ta.Pot{b}), Ta.when(q, vp2))), +e2: T.Le(Nat.add(Ta.sum(ys, Ta.Adds{b}), Ta.when(q, u)), Nat.add(Ta.sum(xs, Ta.Adds{b}), Ta.when(q, 0n))),
  +e3: {Nat.add(Ta.sum(ys, Ta.Waits{b}), Ta.when(q, 0n)) == Nat.add(Ta.sum(xs, Ta.Waits{b}), Ta.when(q, made)) : Nat}, +f: {Ta.open_in(ys, b) == Ta.open_in(xs, b) : Nat},
  +now: Quiet(Ta.when(q, made), Ta.open_in(xs, b)), +h: Ta.Outlet(xs, b, Ta.when(q, x))) -> Ta.Outlet(ys, b, 0n):
  match q:
    case True{}:
      (o, w) = h
      %Equal.sym(Nat, Ta.open_in(ys, b), Ta.open_in(xs, b), f) : M.Both(T.Le(Nat.add(Nat.add(Ta.sum(ys, Ta.Pot{b}), Ta.sum(ys, Ta.Adds{b})), Nat.mul(40n, _)), Nat.add(1760n, 0n)), St.OneOf(T.Le(1n, _), {Ta.sum(ys, Ta.Waits{b}) == 0n : Nat}))
      (less(Ta.sum(xs, Ta.Pot{b}), Ta.sum(xs, Ta.Adds{b}), Ta.sum(ys, Ta.Pot{b}), Ta.sum(ys, Ta.Adds{b}), Nat.mul(40n, Ta.open_in(xs, b)), x, vp, vp2, u, e1, e2, c, o),
        still(Ta.sum(xs, Ta.Waits{b}), Ta.sum(ys, Ta.Waits{b}), made, Ta.open_in(xs, b), e3, w, now))
    case False{}:
      (o, w) = h
      %Equal.sym(Nat, Ta.open_in(ys, b), Ta.open_in(xs, b), f) : M.Both(T.Le(Nat.add(Nat.add(Ta.sum(ys, Ta.Pot{b}), Ta.sum(ys, Ta.Adds{b})), Nat.mul(40n, _)), Nat.add(1760n, 0n)), St.OneOf(T.Le(1n, _), {Ta.sum(ys, Ta.Waits{b}) == 0n : Nat}))
      (less(Ta.sum(xs, Ta.Pot{b}), Ta.sum(xs, Ta.Adds{b}), Ta.sum(ys, Ta.Pot{b}), Ta.sum(ys, Ta.Adds{b}), Nat.mul(40n, Ta.open_in(xs, b)), 0n, 0n, 0n, 0n, e1, e2, {==}, o),
        still(Ta.sum(xs, Ta.Waits{b}), Ta.sum(ys, Ta.Waits{b}), 0n, Ta.open_in(xs, b), e3, w, now))

def quiet_at(q: Bool, +out: Nat, +b: Nat, +made: Nat, +xs: +List<Sp.Spot>, +is0: {Nat.is_eq(out, b) == q : Bool}, now: Quiet(made, Ta.open_in(xs, out))) -> Quiet(Ta.when(q, made), Ta.open_in(xs, b)):
  match q now:
    case False{} n:
      Inl{{==}}
    case True{} Inl{e}:
      Inl{e}
    case True{} Inr{e}:
      Inr{(%A.eq_of_is_eq(out, b, is0) : T.Le(1n, Ta.open_in(xs, _))
        e)}

law owes_end:
  for bs: +List<Nat>
  for +xs: +List<Sp.Spot>
  for +i: Nat
  for +n: Nat
  for +did0: Bool
  for +did: Bool
  for +out: Nat
  for +g: Nat
  for +coal: Nat
  for +sand: Nat
  for +made: Nat
  for +steps: Nat
  for +rest: Nat
  for +coal2: Nat
  for +sand2: Nat
  for +made2: Nat
  for +steps2: Nat
  for +rest2: Nat
  for +e: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Melt{True{}, did0, out, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}
  for +pay: T.Le(Nat.add(Nat.add(Nat.mul(40n, made2), steps2), Nat.mul(40n, n)), 1n+Nat.add(Nat.mul(40n, made), steps))
  for +now: Quiet(made2, Ta.open_in(xs, out))
  for +h: Ta.Owes(bs, xs, out, given(g, n))
  Ta.Owes(bs, List.set(&2, Sp.Spot, xs, i, Sp.Melt{False{}, did, out, g, coal2, sand2, made2, steps2, rest2}), 0n, 0n)

def owes_end(bs, xs, i, n, did0, did, out, g, coal, sand, made, steps, rest, coal2, sand2, made2, steps2, rest2, e, pay, now, h):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (o, c) = h
      +x = {Sp.Melt{True{}, did0, out, g, coal, sand, made, steps, rest} : Sp.Spot}
      +y = {Sp.Melt{False{}, did, out, g, coal2, sand2, made2, steps2, rest2} : Sp.Spot}
      (no_extra(List.set(&2, Sp.Spot, xs, i, y), b, Nat.is_eq(0n, b),
          outlet_end(Nat.is_eq(out, b), xs, List.set(&2, Sp.Spot, xs, i, y), b, given(g, n), Ta.pot(g, made, steps), Ta.pot(g, made2, steps2), Nat.mul(5n, g), made2, paid(g, made, steps, made2, steps2, n, pay),
            Ta.sum_up(xs, i, Ta.Pot{b}, x, y, e), Ta.sum_up(xs, i, Ta.Adds{b}, x, y, e), Ta.sum_set(xs, i, Ta.Waits{b}, x, y, e),
            Ta.open_same(Nat.is_eq(i, b), xs, i, b, x, y, e, {==}, {==}), quiet_at(Nat.is_eq(out, b), out, b, made2, xs, {==}, now), o)),
        owes_end(r, xs, i, n, did0, did, out, g, coal, sand, made, steps, rest, coal2, sand2, made2, steps2, rest2, e, pay, now, c))

law outlets_end:
  for +bs: +List<Nat>
  for +xs: +List<Sp.Spot>
  for +i: Nat
  for +n: Nat
  for +did0: Bool
  for +did: Bool
  for +out: Nat
  for +g: Nat
  for +coal: Nat
  for +sand: Nat
  for +made: Nat
  for +steps: Nat
  for +rest: Nat
  for +coal2: Nat
  for +sand2: Nat
  for +made2: Nat
  for +steps2: Nat
  for +rest2: Nat
  for +e: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Melt{True{}, did0, out, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}
  for +pay: T.Le(Nat.add(Nat.add(Nat.mul(40n, made2), steps2), Nat.mul(40n, n)), 1n+Nat.add(Nat.mul(40n, made), steps))
  for +now: Quiet(made2, Ta.open_in(xs, out))
  for h: Ta.Outlets(bs, xs, out, given(g, n))
  Ta.Outlets(bs, List.set(&2, Sp.Spot, xs, i, Sp.Melt{False{}, did, out, g, coal2, sand2, made2, steps2, rest2}), 0n, 0n)

def outlets_end(bs, xs, i, n, did0, did, out, g, coal, sand, made, steps, rest, coal2, sand2, made2, steps2, rest2, e, pay, now, h):
  (u, c) = h
  (owes_end(bs, xs, i, n, did0, did, out, g, coal, sand, made, steps, rest, coal2, sand2, made2, steps2, rest2, e, pay, now, u), Tz.ties_same(xs, i, Sp.Melt{True{}, did0, out, g, coal, sand, made, steps, rest}, Sp.Melt{False{}, did, out, g, coal2, sand2, made2, steps2, rest2}, e, {==}, c))
