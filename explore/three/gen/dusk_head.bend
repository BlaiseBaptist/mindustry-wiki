import Base
import ./Arith.bend as A
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./ThreeDawn.bend as Da
import ./ThreeRuns.bend as Th
import ./Timing.bend as T

# The end of a tick of the 6x3 print: what ThreeRuns.loop_is leaves is again a
# print between two ticks (ThreeDawn.Dawn), and the tick's work is counted.

# ---- The next state ----

def cup(+p: Th.Pot) -> Da.Cup:
  Da.Cup{Th.p_coal(p), Th.p_sand(p), Th.p_made(p), Th.p_prog(p), Th.p_turn(p), Th.p_left(p)}

# How long a belt on the way out has lain empty: from anew if it was visited, or
# if the smelters gave silicon away in this tick.
def wait(fire: Bool, v: Bool, +l: Nat) -> Nat:
  match fire v:
    case True{} x:
      0n
    case False{} True{}:
      0n
    case False{} False{}:
      1n+l

def dusk(+x: Da.Past, +z: Th.Z, +hc: Nat, +hs: Nat) -> Da.Past:
  Da.Past{cup(Th.z_a(z)), cup(Th.z_b(z)), cup(Th.z_c(z)), Th.z_f1(z), Th.z_f2(z), Th.z_f7(z), Th.z_coal(z), Th.z_sand(z), Th.z_out(z), Th.z_side(z), Th.z_n11(z), Th.z_n12(z),
    wait(B.fire_of(Da.tick(x)), Th.z_v6(z), Th.z_l6(z)), wait(B.fire_of(Da.tick(x)), Th.z_v10(z), Th.z_l10(z)), List.reverse.go(&2, Nat, Th.z_done(z), Nil{}), hc, hs,
    Nat.sub(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z))), B.later(Da.x_clock(x)), True{}}

# ---- The clock ----

def rem_next(c: Nat) -> St.OneOf({B.rem5(1n+c) == 0n : Nat}, {B.rem5(1n+c) == 1n+B.rem5(c) : Nat}):
  match c:
    case 0n:
      Inr{{==}}
    case 1n:
      Inr{{==}}
    case 2n:
      Inr{{==}}
    case 3n:
      Inr{{==}}
    case 4n:
      Inl{{==}}
    case 5n+p:
      rem_next(p)

def later_next(c: Nat) -> St.OneOf({B.rem5(B.later(c)) == 0n : Nat}, {B.rem5(B.later(c)) == 1n+B.rem5(c) : Nat}):
  match c:
    case 0n:
      Inr{{==}}
    case 1n:
      Inr{{==}}
    case 2n:
      Inr{{==}}
    case 3n:
      Inr{{==}}
    case 4n:
      Inl{{==}}
    case 5n:
      Inr{{==}}
    case 6n:
      Inr{{==}}
    case 7n:
      Inr{{==}}
    case 8n:
      Inr{{==}}
    case 9n:
      Inl{{==}}
    case 10n:
      Inr{{==}}
    case 11n:
      Inr{{==}}
    case 12n:
      Inr{{==}}
    case 13n:
      Inr{{==}}
    case 14n:
      Inl{{==}}
    case 15n:
      Inr{{==}}
    case 16n:
      Inr{{==}}
    case 17n:
      Inr{{==}}
    case 18n:
      Inr{{==}}
    case 19n+x:
      Inl{{==}}

def lag_next(+c: Nat, +l: Nat, +le: T.Le(l, B.rem5(c)), +no: {Nat.is_eq(B.rem5(B.later(c)), 0n) == False{} : Bool}, x: St.OneOf({B.rem5(B.later(c)) == 0n : Nat}, {B.rem5(B.later(c)) == 1n+B.rem5(c) : Nat})) -> T.Le(1n+l, B.rem5(B.later(c))):
  match x:
    case Inl{+e}:
      Empty.absurd(T.Le(1n+l, B.rem5(B.later(c))), A.true_false((%e : {Nat.is_eq(_, 0n) == False{} : Bool}
        no)))
    case Inr{+e}:
      %Equal.sym(Nat, B.rem5(B.later(c)), 1n+B.rem5(c), e) : T.Le(1n+l, _)
      le

# ---- The belts on the way out ----

def phase_end(v: Bool, +l: Nat, +many: Nat, x: Th.Phase(v, l, many, 0n)) -> St.OneOf(M.Both({v == True{} : Bool}, {l == 0n : Nat}), M.Both({v == False{} : Bool}, {many == 0n : Nat})):
  match v x:
    case True{} y:
      Inl{({==}, y)}
    case False{} Inl{y}:
      Inr{({==}, y)}
    case False{} Inr{y}:
      (a, b) = y
      Empty.absurd(St.OneOf(M.Both({False{} == True{} : Bool}, {l == 0n : Nat}), M.Both({False{} == False{} : Bool}, {many == 0n : Nat})), A.false_true(b))

# In a fire tick nothing is left in the smelters unless the belt has an item.
def Quiet(+fire: Bool, +v: Bool, +rear: Nat, +held: Nat) -> Data:
  St.OneOf({fire == False{} : Bool}, St.OneOf({v == True{} : Bool}, St.OneOf(T.Le(1n, rear), {held == 0n : Nat})))

def time_seen(+a: Nat, +held: Nat, +k: Nat, +sp: Nat, +se: Nat, +l: Nat, +h: T.Le(Nat.add(a, Nat.add(held, Nat.mul(k, 1n))), Nat.add(Nat.add(sp, se), Nat.mul(k, l))), +few: T.Le(se, k), +no: {l == 0n : Nat}) -> T.Le(Nat.add(a, held), Nat.add(sp, Nat.mul(k, 0n))):
  +h2 = {(%no : T.Le(Nat.add(a, Nat.add(held, Nat.mul(k, 1n))), Nat.add(Nat.add(sp, se), Nat.mul(k, _)))
    h) : T.Le(Nat.add(a, Nat.add(held, Nat.mul(k, 1n))), Nat.add(Nat.add(sp, se), Nat.mul(k, 0n)))}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Plus{T.Plus{T.V{2n}, T.V{5n}}, T.V{3n}}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.V{4n}}],
    [a, held, sp, Nat.mul(k, 0n), Nat.mul(k, 1n), se, k], (h2, (few, (A.le_of_eq(k, Nat.mul(k, 1n), Equal.sym(Nat, Nat.mul(k, 1n), k, A.mul_one(k))), Unit{}))), {==})

def time_waits(+a: Nat, +held: Nat, +k: Nat, +sp: Nat, +se: Nat, +l: Nat, +h: T.Le(Nat.add(a, Nat.add(held, Nat.mul(k, 0n))), Nat.add(Nat.add(sp, se), Nat.mul(k, l))), +few: T.Le(se, k)) -> T.Le(Nat.add(a, held), Nat.add(sp, Nat.mul(k, 1n+l))):
  %Equal.sym(Nat, Nat.mul(k, 1n+l), Nat.add(k, Nat.mul(k, l)), A.mul_succ(k, l)) : T.Le(Nat.add(a, held), Nat.add(sp, _))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{6n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Plus{T.Plus{T.V{2n}, T.V{5n}}, T.V{3n}}}, T.Claim{T.V{5n}, T.V{6n}}],
    [a, held, sp, Nat.mul(k, l), Nat.mul(k, 0n), se, k], (h, (few, Unit{})), {==})

def time_gone(+k: Nat, +r: Nat, +held: Nat, +sp: Nat, +nr: {r == 0n : Nat}, x: St.OneOf(T.Le(1n, r), {held == 0n : Nat})) -> T.Le(Nat.add(Nat.mul(k, r), held), Nat.add(sp, Nat.mul(k, 0n))):
  match x:
    case Inl{+y}:
      Empty.absurd(T.Le(Nat.add(Nat.mul(k, r), held), Nat.add(sp, Nat.mul(k, 0n))), A.false_true((%nr : T.Le(1n, _)
        y)))
    case Inr{+y}:
      %Equal.sym(Nat, r, 0n, nr) : T.Le(Nat.add(Nat.mul(k, _), held), Nat.add(sp, Nat.mul(k, 0n)))
      %Equal.sym(Nat, held, 0n, y) : T.Le(Nat.add(Nat.mul(k, 0n), _), Nat.add(sp, Nat.mul(k, 0n)))
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{0n}}}, [], [Nat.mul(k, 0n), sp], Unit{}, {==})

def Left(+k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +spare: Nat, +top: Nat) -> Data:
  M.Both(T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), held), Nat.add(spare, Nat.mul(k, l))), M.Both(St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, {l == 0n : Nat}), T.Le(l, top)))

def left_seen(fire: Bool, +k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +sp: Nat, +top: Nat, +a: T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), held), Nat.add(sp, Nat.mul(k, 0n)))) -> Left(k, s, wait(fire, True{}, l), held, sp, top):
  match fire:
    case True{}:
      (a, (Inr{{==}}, A.zero_le(top)))
    case False{}:
      (a, (Inr{{==}}, A.zero_le(top)))

def left_waits(fire: Bool, +k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +sp: Nat, +c: Nat, +no: {Dr.many(Th.s_due(s)) == 0n : Nat}, +le: T.Le(l, B.rem5(c)), +isf: {Nat.is_eq(B.rem5(B.later(c)), 0n) == fire : Bool},
  +a: T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), held), Nat.add(sp, Nat.mul(k, 1n+l))), q: Quiet(fire, False{}, Dr.rear(Th.s_due(s)), held)) -> Left(k, s, wait(fire, False{}, l), held, sp, B.rem5(B.later(c))):
  match fire q:
    case False{} x:
      (a, (Inl{no}, lag_next(c, l, le, isf, later_next(c))))
    case True{} Inl{x}:
      Empty.absurd(Left(k, s, 0n, held, sp, B.rem5(B.later(c))), A.true_false(x))
    case True{} Inr{Inl{x}}:
      Empty.absurd(Left(k, s, 0n, held, sp, B.rem5(B.later(c))), A.false_true(x))
    case True{} Inr{Inr{x}}:
      (time_gone(k, Dr.rear(Th.s_due(s)), held, sp, Th.none_rear(Th.s_due(s), no), x), (Inr{{==}}, A.zero_le(B.rem5(B.later(c)))))

def left_a(+k: Nat, +s: Th.Strip, +v: Bool, +l: Nat, +held: Nat, +sp: Nat, +se: Nat, +c: Nat, +few: T.Le(se, k), +h: T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), Nat.add(held, Nat.mul(k, M.ones(v)))), Nat.add(Nat.add(sp, se), Nat.mul(k, l))),
  +le: T.Le(l, B.rem5(c)), +q: Quiet(Nat.is_eq(B.rem5(B.later(c)), 0n), v, Dr.rear(Th.s_due(s)), held), +ev: {v == True{} : Bool}, +el: {l == 0n : Nat}) ->
    Left(k, s, wait(Nat.is_eq(B.rem5(B.later(c)), 0n), v, l), held, sp, B.rem5(B.later(c))):
  +h2 = {(%ev : T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), Nat.add(held, Nat.mul(k, M.ones(_)))), Nat.add(Nat.add(sp, se), Nat.mul(k, l)))
    h) : T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), Nat.add(held, Nat.mul(k, 1n))), Nat.add(Nat.add(sp, se), Nat.mul(k, l)))}
  %Equal.sym(Bool, v, True{}, ev) : Left(k, s, wait(Nat.is_eq(B.rem5(B.later(c)), 0n), _, l), held, sp, B.rem5(B.later(c)))
  left_seen(Nat.is_eq(B.rem5(B.later(c)), 0n), k, s, l, held, sp, B.rem5(B.later(c)), time_seen(Nat.mul(k, Dr.rear(Th.s_due(s))), held, k, sp, se, l, h2, few, el))

def left_b(+k: Nat, +s: Th.Strip, +v: Bool, +l: Nat, +held: Nat, +sp: Nat, +se: Nat, +c: Nat, +few: T.Le(se, k), +h: T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), Nat.add(held, Nat.mul(k, M.ones(v)))), Nat.add(Nat.add(sp, se), Nat.mul(k, l))),
  +le: T.Le(l, B.rem5(c)), +q: Quiet(Nat.is_eq(B.rem5(B.later(c)), 0n), v, Dr.rear(Th.s_due(s)), held), +ev: {v == False{} : Bool}, +no: {Dr.many(Th.s_due(s)) == 0n : Nat}) ->
    Left(k, s, wait(Nat.is_eq(B.rem5(B.later(c)), 0n), v, l), held, sp, B.rem5(B.later(c))):
  +h2 = {(%ev : T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), Nat.add(held, Nat.mul(k, M.ones(_)))), Nat.add(Nat.add(sp, se), Nat.mul(k, l)))
    h) : T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), Nat.add(held, Nat.mul(k, 0n))), Nat.add(Nat.add(sp, se), Nat.mul(k, l)))}
  +q2 = {(%ev : Quiet(Nat.is_eq(B.rem5(B.later(c)), 0n), _, Dr.rear(Th.s_due(s)), held)
    q) : Quiet(Nat.is_eq(B.rem5(B.later(c)), 0n), False{}, Dr.rear(Th.s_due(s)), held)}
  %Equal.sym(Bool, v, False{}, ev) : Left(k, s, wait(Nat.is_eq(B.rem5(B.later(c)), 0n), _, l), held, sp, B.rem5(B.later(c)))
  left_waits(Nat.is_eq(B.rem5(B.later(c)), 0n), k, s, l, held, sp, c, no, le, {==}, time_waits(Nat.mul(k, Dr.rear(Th.s_due(s))), held, k, sp, se, l, h2, few), q2)

def left_end(+k: Nat, +s: Th.Strip, +v: Bool, +l: Nat, +held: Nat, +sp: Nat, +se: Nat, +c: Nat, +few: T.Le(se, k), +h: T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), Nat.add(held, Nat.mul(k, M.ones(v)))), Nat.add(Nat.add(sp, se), Nat.mul(k, l))),
  +le: T.Le(l, B.rem5(c)), +q: Quiet(Nat.is_eq(B.rem5(B.later(c)), 0n), v, Dr.rear(Th.s_due(s)), held), x: St.OneOf(M.Both({v == True{} : Bool}, {l == 0n : Nat}), M.Both({v == False{} : Bool}, {Dr.many(Th.s_due(s)) == 0n : Nat}))) ->
    Left(k, s, wait(Nat.is_eq(B.rem5(B.later(c)), 0n), v, l), held, sp, B.rem5(B.later(c))):
  match x:
    case Inl{y}:
      (ev, el) = y
      left_a(k, s, v, l, held, sp, se, c, few, h, le, q, ev, el)
    case Inr{y}:
      (ev, no) = y
      left_b(k, s, v, l, held, sp, se, c, few, h, le, q, ev, no)

def exit_end(+e: Th.Env, +c: Nat, +k: Nat, +s: Th.Strip, +v: Bool, +l: Nat, +held: Nat, +sp: Nat, +se: Nat, +few: T.Le(se, k), +lag: {Th.e_lag(e) == B.rem5(c) : Nat}, +q: Quiet(Nat.is_eq(B.rem5(B.later(c)), 0n), v, Dr.rear(Th.s_due(s)), held),
  +o: Th.Outlet(e, k, s, v, l, held, Nat.add(sp, se), 0n)) -> Da.Exit(k, s, wait(Nat.is_eq(B.rem5(B.later(c)), 0n), v, l), held, sp, B.rem5(B.later(c))):
  (a, r1) = o
  (b, r2) = r1
  (d, +g) = r2
  (a, left_end(k, s, v, l, held, sp, se, c, few, b, (%lag : T.Le(l, _)
    g), q, phase_end(v, l, Dr.many(Th.s_due(s)), d)))

# From the timers of the smelters that give to the belt.
def quiet_one(fire: Bool, +v: Bool, +rear: Nat, +made: Nat, +k: Nat, x: Th.Timer(fire, True{}, made, v, rear)) -> Quiet(fire, v, rear, Nat.mul(k, made)):
  match fire x:
    case False{} y:
      Inl{{==}}
    case True{} Inl{+y}:
      Inr{Inr{Inr{(%Equal.sym(Nat, made, 0n, y) : {Nat.mul(k, _) == 0n : Nat}
        A.mul_zero(k))}}}
    case True{} Inr{Inl{y}}:
      Inr{Inl{y}}
    case True{} Inr{Inr{y}}:
      Inr{Inr{Inl{y}}}

def quiet_two(fire: Bool, +v: Bool, +rear: Nat, +m: Nat, +n: Nat, x: Th.Timer(fire, True{}, m, v, rear), y: Th.Timer(fire, True{}, n, v, rear)) -> Quiet(fire, v, rear, Nat.mul(36n, Nat.add(m, n))):
  match fire x y:
    case False{} a b:
      Inl{{==}}
    case True{} Inl{+a} Inl{+b}:
      Inr{Inr{Inr{(%Equal.sym(Nat, m, 0n, a) : {Nat.mul(36n, Nat.add(_, n)) == 0n : Nat}
        %Equal.sym(Nat, n, 0n, b) : {Nat.mul(36n, _) == 0n : Nat}
        {==})}}}
    case True{} Inr{Inl{a}} b:
      Inr{Inl{a}}
    case True{} Inr{Inr{a}} b:
      Inr{Inr{Inl{a}}}
    case True{} Inl{a} Inr{Inl{b}}:
      Inr{Inl{b}}
    case True{} Inl{a} Inr{Inr{b}}:
      Inr{Inr{Inl{b}}}

def seen_of(b: Bool, +h: {Nat.add(0n, M.ones(b)) == 1n : Nat}) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, A.zero_succ(0n, h))

# ---- Work ----

def ones_most(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def did_most(+t: M.Timing, seen: Bool, +did: Nat, +p0: U32, +p: U32, x: Th.Shift(t, seen, did, p0, p)) -> T.Le(did, 1n):
  match seen x:
    case False{} y:
      (a, b) = y
      A.le_trans(did, 0n, 1n, A.le_of_eq(did, 0n, a), {==})
    case True{} Inl{y}:
      (a, b) = y
      A.le_of_eq(did, 1n, a)
    case True{} Inr{y}:
      (a, b) = y
      A.le_trans(did, 0n, 1n, A.le_of_eq(did, 0n, a), {==})

def three_most(+x: Nat, +y: Nat, +z: Nat, +a: T.Le(x, 1n), +b: T.Le(y, 1n), +c: T.Le(z, 1n)) -> T.Le(Th.three(x, y, z), 3n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{3n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}], [x, y, z], (a, (b, (c, Unit{}))), {==})

# The dial shows at least the steps that were made, and no more under Nominal.
def shows(+t: M.Timing, +did: Nat, +p0: U32, +p: U32, x: Th.Shift(t, True{}, did, p0, p)) -> T.Le(did, M.ones(U32.is_eq(p, T.pace(t, p0)))):
  match x:
    case Inl{y}:
      (a, b) = y
      %Equal.sym(U32, p, T.pace(t, p0), b) : T.Le(did, M.ones(U32.is_eq(_, T.pace(t, p0))))
      %Equal.sym(Bool, U32.is_eq(T.pace(t, p0), T.pace(t, p0)), True{}, M.u32_same(T.pace(t, p0))) : T.Le(did, M.ones(_))
      A.le_of_eq(did, 1n, a)
    case Inr{y}:
      (a, b) = y
      A.le_trans(did, 0n, M.ones(U32.is_eq(p, T.pace(t, p0))), A.le_of_eq(did, 0n, a), A.zero_le(M.ones(U32.is_eq(p, T.pace(t, p0)))))

def shows_nom(+did: Nat, +p0: U32, +p: U32, +r: Nat, +c: Cr.Craft(M.Nominal{}, r, p0), x: Th.Shift(M.Nominal{}, True{}, did, p0, p)) -> T.Le(M.ones(U32.is_eq(p, T.pace(M.Nominal{}, p0))), did):
  match x:
    case Inl{y}:
      (a, b) = y
      %Equal.sym(Nat, did, 1n, a) : T.Le(M.ones(U32.is_eq(p, T.pace(M.Nominal{}, p0))), _)
      ones_most(U32.is_eq(p, T.pace(M.Nominal{}, p0)))
    case Inr{y}:
      (a, b) = y
      %Equal.sym(U32, p, p0, b) : T.Le(M.ones(U32.is_eq(_, T.pace(M.Nominal{}, p0))), did)
      %Equal.sym(Bool, U32.is_eq(p0, T.pace(M.Nominal{}, p0)), False{}, Cr.craft_still(r, p0, c)) : T.Le(M.ones(_), did)
      A.zero_le(did)

# The dials of the smelters in the order of the cells: 0, 3, 4.
def counted(+t: M.Timing, +x: Da.Past, +z: Th.Z) -> Nat:
  T.paced(t, [Da.c_prog(Da.x_a(x)), Da.c_prog(Da.x_c(x)), Da.c_prog(Da.x_b(x))], [Th.p_prog(Th.z_a(z)), Th.p_prog(Th.z_c(z)), Th.p_prog(Th.z_b(z))])

def sum_up(+a: Nat, +b: Nat, +c: Nat, +x: Nat, +y: Nat, +z: Nat, +p: T.Le(a, x), +q: T.Le(b, y), +r: T.Le(c, z)) -> T.Le(Th.three(a, b, c), Nat.add(x, Nat.add(z, Nat.add(y, 0n)))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{2n}, T.V{5n}}], [a, b, c, x, y, z], (p, (q, (r, Unit{}))), {==})

def sum_down(+a: Nat, +b: Nat, +c: Nat, +x: Nat, +y: Nat, +z: Nat, +p: T.Le(x, a), +q: T.Le(y, b), +r: T.Le(z, c)) -> T.Le(Nat.add(x, Nat.add(z, Nat.add(y, 0n))), Th.three(a, b, c)):
  T.lin(T.Claim{T.Plus{T.V{3n}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{3n}, T.V{0n}}, T.Claim{T.V{4n}, T.V{1n}}, T.Claim{T.V{5n}, T.V{2n}}], [a, b, c, x, y, z], (p, (q, (r, Unit{}))), {==})

# Silicon that leaves takes 40 steps of work with it.
def sub_none(+a: Nat, +b: Nat, +e: {Nat.is_le(b, a) == False{} : Bool}) -> {Nat.sub(a, b) == 0n : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      {==}
    case 1n+x 0n:
      Empty.absurd({Nat.sub(1n+x, 0n) == 0n : Nat}, A.true_false(e))
    case 1n++x 1n++y:
      sub_none(x, y, e)

def sub_covers(+a: Nat, +b: Nat, s: Bool, +is0: {Nat.is_le(b, a) == s : Bool}) -> St.OneOf({Nat.add(b, Nat.sub(a, b)) == a : Nat}, M.Both({Nat.sub(a, b) == 0n : Nat}, T.Le(a, b))):
  match s:
    case True{}:
      Inl{A.add_sub_of_le(b, a, is0)}
    case False{}:
      Inr{(sub_none(a, b, is0), A.lt_le(a, b, A.lt_of_le_false(b, a, is0)))}

def paid(+a: Nat, +b: Nat, x: St.OneOf({Nat.add(b, Nat.sub(a, b)) == a : Nat}, M.Both({Nat.sub(a, b) == 0n : Nat}, T.Le(a, b)))) -> T.Le(a, Nat.add(b, Nat.sub(a, b))):
  match x:
    case Inl{+e}:
      A.le_of_eq(a, Nat.add(b, Nat.sub(a, b)), Equal.sym(Nat, Nat.add(b, Nat.sub(a, b)), a, e))
    case Inr{y}:
      (e, le) = y
      A.le_trans(a, b, Nat.add(b, Nat.sub(a, b)), le, A.le_add_r(b, Nat.sub(a, b)))

def left_most(t: M.Timing, +r: Nat, +p: U32, c: Cr.Craft(t, r, p)) -> T.Le(r, 39n):
  match t:
    case M.Float{}:
      (a, b) = c
      a
    case M.Nominal{}:
      (a, b) = c
      a

def lefts_most(+x: Nat, +y: Nat, +z: Nat, +a: T.Le(x, 39n), +b: T.Le(y, 39n), +c: T.Le(z, 39n)) -> T.Le(Th.three(x, y, z), 117n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{117n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}, T.Claim{T.V{2n}, T.K{39n}}], [x, y, z], (a, (b, (c, Unit{}))), {==})

# si: the silicon in the print, m of it in smelters, b and c on the belts.
def kept_end(t: M.Timing, +h0: Nat, +w: Nat, +l: Nat, +m: Nat, +b: Nat, +c: Nat, +so: Nat, +l3: T.Le(l, 117n), k: Th.Kept(t, h0, w, l, Nat.add(m, Th.three(b, c, so))),
  x: St.OneOf({Nat.add(Nat.mul(40n, so), Nat.sub(Nat.add(h0, w), Nat.mul(40n, so))) == Nat.add(h0, w) : Nat}, M.Both({Nat.sub(Nat.add(h0, w), Nat.mul(40n, so)) == 0n : Nat}, T.Le(Nat.add(h0, w), Nat.mul(40n, so))))) ->
    Th.Kept(t, Nat.sub(Nat.add(h0, w), Nat.mul(40n, so)), 0n, l, Nat.add(m, Th.three(b, c, 0n))):
  match t x:
    case M.Float{} y:
      Unit{}
    case M.Nominal{} Inl{+e}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.K{0n}}}}}, T.K{117n}}}, [T.Claim{T.Plus{T.Times{40n, T.V{5n}}, T.V{0n}}, T.Plus{T.V{6n}, T.V{7n}}},
          T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.K{117n}}}],
        [Nat.sub(Nat.add(h0, w), Nat.mul(40n, so)), l, m, b, c, so, h0, w], (A.le_of_eq(Nat.add(Nat.mul(40n, so), Nat.sub(Nat.add(h0, w), Nat.mul(40n, so))), Nat.add(h0, w), e), (k, Unit{})), {==})
    case M.Nominal{} Inr{y}:
      (e, le) = y
      %Equal.sym(Nat, Nat.sub(Nat.add(h0, w), Nat.mul(40n, so)), 0n, e) : T.Le(Nat.add(_, Nat.add(0n, l)), Nat.add(Nat.mul(40n, Nat.add(m, Th.three(b, c, 0n))), 117n))
      A.le_trans(l, 117n, Nat.add(Nat.mul(40n, Nat.add(m, Th.three(b, c, 0n))), 117n), l3, A.le_add_l(Nat.mul(40n, Nat.add(m, Th.three(b, c, 0n))), 117n))
