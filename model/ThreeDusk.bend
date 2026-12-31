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

# ---- After the last update ----

def len_rev(xs: +List<Nat>, +ys: +List<Nat>) -> {M.len(List.reverse.go(&2, Nat, xs, ys)) == Nat.add(M.len(xs), M.len(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, r, x <> ys)), Nat.add(M.len(r), 1n+M.len(ys)), 1n+Nat.add(M.len(r), M.len(ys)), len_rev(r, x <> ys), A.add_succ(M.len(r), M.len(ys)))

def tally_rev(+xs: +List<Nat>, +k: Nat) -> {Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k) == Or.tally(xs, k) : Nat}:
  Equal.trans(Nat, Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k), Nat.add(Or.tally(xs, k), 0n), Or.tally(xs, k), Or.count_reverse(xs, Nil{}, k), A.add_zero(Or.tally(xs, k)))

def once_rev(+xs: +List<Nat>, +k: Nat, +seen: Bool, +d: {Or.tally(xs, k) == M.ones(seen) : Nat}, +s: {seen == True{} : Bool}) -> {Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k) == 1n : Nat}:
  Equal.trans(Nat, Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k), Or.tally(xs, k), 1n, tally_rev(xs, k), Equal.trans(Nat, Or.tally(xs, k), M.ones(seen), 1n, d, Equal.cong(Bool, Nat, b => M.ones(b), seen, True{}, s)))

def in_rev(+xs: +List<Nat>, +k: Nat, +nod: Nat, +h: T.Le(1n, Nat.add(0n, Nat.add(Or.tally(xs, k), nod)))) -> T.Le(1n, Nat.add(Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k), nod)):
  %Equal.sym(Nat, Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k), Or.tally(xs, k), tally_rev(xs, k)) : T.Le(1n, Nat.add(_, nod))
  h

def short_rev(+xs: +List<Nat>, +doz: Nat, +h: T.Le(Nat.add(0n, Nat.add(M.len(xs), doz)), 11n)) -> T.Le(Nat.add(M.len(List.reverse.go(&2, Nat, xs, Nil{})), doz), 11n):
  %Equal.sym(Nat, M.len(List.reverse.go(&2, Nat, xs, Nil{})), Nat.add(M.len(xs), 0n), len_rev(xs, Nil{})) : T.Le(Nat.add(_, doz), 11n)
  %Equal.sym(Nat, Nat.add(M.len(xs), 0n), M.len(xs), A.add_zero(M.len(xs))) : T.Le(Nat.add(_, doz), 11n)
  h

def ready_end(+t: M.Timing, +p0: U32, +p: Th.Pot, +k: Th.PotOk(t, p0, p)) -> Da.Ready(t, cup(p)):
  (Th.potok_coal(t, p0, p, k), (Th.potok_sand(t, p0, p, k), Th.potok_craft(t, p0, p, k)))

def Drawn(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Th.Strip) -> Data:
  M.Both(St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, 7n, Dr.rear(Th.s_due(s))), {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32})

def drawn_end(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Th.Strip, x: Th.Drawing(e, p, full, a, h, y, s, 0n)) -> Drawn(e, p, full, a, h, y, s):
  match x:
    case Inl{y0}:
      y0
    case Inr{y0}:
      (g, w) = y0
      Empty.absurd(Drawn(e, p, full, a, h, y, s), A.false_true(w))

def going_of(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Th.Strip, x: Drawn(e, p, full, a, h, y, s)) -> St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, 7n, Dr.rear(Th.s_due(s))):
  (a0, b0) = x
  a0

def low_of(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Th.Strip, x: Drawn(e, p, full, a, h, y, s)) -> {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}:
  (a0, b0) = x
  b0

def credit_most(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, x: St.Going(m, owed, q, p, full, a, h, y, d, e)) -> T.Le(h, Nat.mul(5n, q)):
  (b, op) = x
  (h5, flow) = b
  h5

def fits_one(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, x: St.Fits(m, owed, p, full)) -> T.Le(1n, m):
  (a, b) = x
  (c, d) = a
  c

def fits_owed(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, x: St.Fits(m, owed, p, full)) -> T.Le(owed, Nat.mul(3n, m)):
  (a, b) = x
  (c, d) = a
  d

def end_seen_a(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> {Th.p_seen(Th.z_a(z)) == True{} : Bool}:
  seen_of(Th.p_seen(Th.z_a(z)), Th.ord_qa(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa)))

def end_seen_b(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> {Th.p_seen(Th.z_b(z)) == True{} : Bool}:
  seen_of(Th.p_seen(Th.z_b(z)), Th.ord_qb(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa)))

def end_seen_c(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> {Th.p_seen(Th.z_c(z)) == True{} : Bool}:
  seen_of(Th.p_seen(Th.z_c(z)), Th.ord_qc(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa)))

def end_time_a(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Th.Timer(B.fire_of(Da.tick(x)), True{}, Th.p_made(Th.z_a(z)), Th.z_v6(z), Dr.rear(Th.s_due(Th.z_out(z)))):
  %end_seen_a(f, x, hc, hs, n, z, fa) : Th.Timer(B.fire_of(Da.tick(x)), _, Th.p_made(Th.z_a(z)), Th.z_v6(z), Dr.rear(Th.s_due(Th.z_out(z))))
  Th.facts_ta(Da.env(f, x, hc, hs), n, z, Nil{}, fa)

def end_shift_a(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Th.Shift(Da.f_t(f), True{}, Th.p_did(Th.z_a(z)), Da.c_prog(Da.x_a(x)), Th.p_prog(Th.z_a(z))):
  %end_seen_a(f, x, hc, hs, n, z, fa) : Th.Shift(Da.f_t(f), _, Th.p_did(Th.z_a(z)), Da.c_prog(Da.x_a(x)), Th.p_prog(Th.z_a(z)))
  Th.potok_shift(Da.f_t(f), Da.c_prog(Da.x_a(x)), Th.z_a(z), Th.facts_a(Da.env(f, x, hc, hs), n, z, Nil{}, fa))

def end_time_b(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Th.Timer(B.fire_of(Da.tick(x)), True{}, Th.p_made(Th.z_b(z)), Th.z_v6(z), Dr.rear(Th.s_due(Th.z_out(z)))):
  %end_seen_b(f, x, hc, hs, n, z, fa) : Th.Timer(B.fire_of(Da.tick(x)), _, Th.p_made(Th.z_b(z)), Th.z_v6(z), Dr.rear(Th.s_due(Th.z_out(z))))
  Th.facts_tb(Da.env(f, x, hc, hs), n, z, Nil{}, fa)

def end_shift_b(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Th.Shift(Da.f_t(f), True{}, Th.p_did(Th.z_b(z)), Da.c_prog(Da.x_b(x)), Th.p_prog(Th.z_b(z))):
  %end_seen_b(f, x, hc, hs, n, z, fa) : Th.Shift(Da.f_t(f), _, Th.p_did(Th.z_b(z)), Da.c_prog(Da.x_b(x)), Th.p_prog(Th.z_b(z)))
  Th.potok_shift(Da.f_t(f), Da.c_prog(Da.x_b(x)), Th.z_b(z), Th.facts_b(Da.env(f, x, hc, hs), n, z, Nil{}, fa))

def end_time_c(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Th.Timer(B.fire_of(Da.tick(x)), True{}, Th.p_made(Th.z_c(z)), Th.z_v10(z), Dr.rear(Th.s_due(Th.z_side(z)))):
  %end_seen_c(f, x, hc, hs, n, z, fa) : Th.Timer(B.fire_of(Da.tick(x)), _, Th.p_made(Th.z_c(z)), Th.z_v10(z), Dr.rear(Th.s_due(Th.z_side(z))))
  Th.facts_tc(Da.env(f, x, hc, hs), n, z, Nil{}, fa)

def end_shift_c(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Th.Shift(Da.f_t(f), True{}, Th.p_did(Th.z_c(z)), Da.c_prog(Da.x_c(x)), Th.p_prog(Th.z_c(z))):
  %end_seen_c(f, x, hc, hs, n, z, fa) : Th.Shift(Da.f_t(f), _, Th.p_did(Th.z_c(z)), Da.c_prog(Da.x_c(x)), Th.p_prog(Th.z_c(z)))
  Th.potok_shift(Da.f_t(f), Da.c_prog(Da.x_c(x)), Th.z_c(z), Th.facts_c(Da.env(f, x, hc, hs), n, z, Nil{}, fa))

def end_few(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> T.Le(Th.works(z), 3n):
  three_most(Th.p_did(Th.z_a(z)), Th.p_did(Th.z_b(z)), Th.p_did(Th.z_c(z)), did_most(Da.f_t(f), True{}, Th.p_did(Th.z_a(z)), Da.c_prog(Da.x_a(x)), Th.p_prog(Th.z_a(z)), end_shift_a(f, x, hc, hs, n, z, fa)), did_most(Da.f_t(f), True{}, Th.p_did(Th.z_b(z)), Da.c_prog(Da.x_b(x)), Th.p_prog(Th.z_b(z)), end_shift_b(f, x, hc, hs, n, z, fa)), did_most(Da.f_t(f), True{}, Th.p_did(Th.z_c(z)), Da.c_prog(Da.x_c(x)), Th.p_prog(Th.z_c(z)), end_shift_c(f, x, hc, hs, n, z, fa)))

def end_lefts(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> T.Le(Th.lefts(z), 117n):
  lefts_most(Th.p_left(Th.z_a(z)), Th.p_left(Th.z_b(z)), Th.p_left(Th.z_c(z)), left_most(Da.f_t(f), Th.p_left(Th.z_a(z)), Th.p_prog(Th.z_a(z)), Th.potok_craft(Da.f_t(f), Da.c_prog(Da.x_a(x)), Th.z_a(z), Th.facts_a(Da.env(f, x, hc, hs), n, z, Nil{}, fa))), left_most(Da.f_t(f), Th.p_left(Th.z_b(z)), Th.p_prog(Th.z_b(z)), Th.potok_craft(Da.f_t(f), Da.c_prog(Da.x_b(x)), Th.z_b(z), Th.facts_b(Da.env(f, x, hc, hs), n, z, Nil{}, fa))), left_most(Da.f_t(f), Th.p_left(Th.z_c(z)), Th.p_prog(Th.z_c(z)), Th.potok_craft(Da.f_t(f), Da.c_prog(Da.x_c(x)), Th.z_c(z), Th.facts_c(Da.env(f, x, hc, hs), n, z, Nil{}, fa))))

def end_drawn_coal(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Drawn(Da.env(f, x, hc, hs), 40n, 1237n, Th.e_ac(Da.env(f, x, hc, hs)), hc, Nat.add(Th.coal_x(z), Th.works(z)), Th.z_coal(z)):
  drawn_end(Da.env(f, x, hc, hs), 40n, 1237n, Th.e_ac(Da.env(f, x, hc, hs)), hc, Nat.add(Th.coal_x(z), Th.works(z)), Th.z_coal(z), Th.facts_ci(Da.env(f, x, hc, hs), n, z, Nil{}, fa))

def end_both_coal(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{}), +fm: Da.Firm(f)) -> St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 1237n, hc, Th.coal_x(z), Dr.rear(Th.s_due(Th.z_coal(z)))) & St.Line(Da.f_m(f), Da.f_owed(f), 1237n, Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x)), hc, Th.coal_x(z), Th.works(z)):
  St.line_ends(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 1237n, Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x)), hc, Nat.add(Th.coal_x(z), Th.works(z)), Dr.rear(Th.s_due(Th.z_coal(z))), Th.coal_x(z), Th.works(z), fits_one(Da.f_m(f), Da.f_owed(f), 40n, 1237n, Da.firm_coal(f, fm)), end_few(f, x, hc, hs, n, z, fa), A.le_refl(Nat.add(Th.coal_x(z), Th.works(z))), going_of(Da.env(f, x, hc, hs), 40n, 1237n, Th.e_ac(Da.env(f, x, hc, hs)), hc, Nat.add(Th.coal_x(z), Th.works(z)), Th.z_coal(z), end_drawn_coal(f, x, hc, hs, n, z, fa)))

def end_low_coal(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> {Th.s_low(Th.z_coal(z)) == Dr.lowest(Th.s_load(Th.z_coal(z))) : U32}:
  low_of(Da.env(f, x, hc, hs), 40n, 1237n, Th.e_ac(Da.env(f, x, hc, hs)), hc, Nat.add(Th.coal_x(z), Th.works(z)), Th.z_coal(z), end_drawn_coal(f, x, hc, hs, n, z, fa))

def end_most_coal(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> T.Le(hc, Nat.mul(5n, Nat.mul(Da.f_m(f), 40n))):
  credit_most(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 1237n, Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x)), hc, Nat.add(Th.coal_x(z), Th.works(z)), 7n, Dr.rear(Th.s_due(Th.z_coal(z))), going_of(Da.env(f, x, hc, hs), 40n, 1237n, Th.e_ac(Da.env(f, x, hc, hs)), hc, Nat.add(Th.coal_x(z), Th.works(z)), Th.z_coal(z), end_drawn_coal(f, x, hc, hs, n, z, fa)))

def end_drawn_sand(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Drawn(Da.env(f, x, hc, hs), 20n, 697n, Th.e_as_(Da.env(f, x, hc, hs)), hs, Nat.add(Th.sand_x(z), Th.works(z)), Th.z_sand(z)):
  drawn_end(Da.env(f, x, hc, hs), 20n, 697n, Th.e_as_(Da.env(f, x, hc, hs)), hs, Nat.add(Th.sand_x(z), Th.works(z)), Th.z_sand(z), Th.facts_si(Da.env(f, x, hc, hs), n, z, Nil{}, fa))

def end_both_sand(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{}), +fm: Da.Firm(f)) -> St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 697n, hs, Th.sand_x(z), Dr.rear(Th.s_due(Th.z_sand(z)))) & St.Line(Da.f_m(f), Da.f_owed(f), 697n, Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x)), hs, Th.sand_x(z), Th.works(z)):
  St.line_ends(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 697n, Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x)), hs, Nat.add(Th.sand_x(z), Th.works(z)), Dr.rear(Th.s_due(Th.z_sand(z))), Th.sand_x(z), Th.works(z), fits_one(Da.f_m(f), Da.f_owed(f), 20n, 697n, Da.firm_sand(f, fm)), end_few(f, x, hc, hs, n, z, fa), A.le_refl(Nat.add(Th.sand_x(z), Th.works(z))), going_of(Da.env(f, x, hc, hs), 20n, 697n, Th.e_as_(Da.env(f, x, hc, hs)), hs, Nat.add(Th.sand_x(z), Th.works(z)), Th.z_sand(z), end_drawn_sand(f, x, hc, hs, n, z, fa)))

def end_low_sand(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> {Th.s_low(Th.z_sand(z)) == Dr.lowest(Th.s_load(Th.z_sand(z))) : U32}:
  low_of(Da.env(f, x, hc, hs), 20n, 697n, Th.e_as_(Da.env(f, x, hc, hs)), hs, Nat.add(Th.sand_x(z), Th.works(z)), Th.z_sand(z), end_drawn_sand(f, x, hc, hs, n, z, fa))

def end_most_sand(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> T.Le(hs, Nat.mul(5n, Nat.mul(Da.f_m(f), 20n))):
  credit_most(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 697n, Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x)), hs, Nat.add(Th.sand_x(z), Th.works(z)), 7n, Dr.rear(Th.s_due(Th.z_sand(z))), going_of(Da.env(f, x, hc, hs), 20n, 697n, Th.e_as_(Da.env(f, x, hc, hs)), hs, Nat.add(Th.sand_x(z), Th.works(z)), Th.z_sand(z), end_drawn_sand(f, x, hc, hs, n, z, fa)))

def pair_a(-A: Type, -B: Type, p: A & B) -> A:
  (a, b) = p
  a

def pair_b(-A: Type, -B: Type, p: A & B) -> B:
  (a, b) = p
  b

def two_ones(+a: Bool, +b: Bool) -> T.Le(Nat.add(M.ones(a), M.ones(b)), 2n):
  A.add_le_add(M.ones(a), 1n, M.ones(b), 1n, ones_most(a), ones_most(b))

def end_o6(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Da.Exit(2n, Th.z_out(z), wait(B.fire_of(Da.tick(x)), Th.z_v6(z), Th.z_l6(z)), Nat.mul(36n, Nat.add(Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z)))), Nat.add(Th.p_left(Th.z_a(z)), Th.p_left(Th.z_b(z))), B.rem5(B.later(Da.x_clock(x)))):
  exit_end(Da.env(f, x, hc, hs), Da.x_clock(x), 2n, Th.z_out(z), Th.z_v6(z), Th.z_l6(z), Nat.mul(36n, Nat.add(Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z)))), Nat.add(Th.p_left(Th.z_a(z)), Th.p_left(Th.z_b(z))), Nat.add(M.ones(Th.p_seen(Th.z_a(z))), M.ones(Th.p_seen(Th.z_b(z)))), two_ones(Th.p_seen(Th.z_a(z)), Th.p_seen(Th.z_b(z))), {==},
    quiet_two(B.fire_of(Da.tick(x)), Th.z_v6(z), Dr.rear(Th.s_due(Th.z_out(z))), Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z)), end_time_a(f, x, hc, hs, n, z, fa), end_time_b(f, x, hc, hs, n, z, fa)), Th.facts_o6(Da.env(f, x, hc, hs), n, z, Nil{}, fa))

def end_o10(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Da.Exit(1n, Th.z_side(z), wait(B.fire_of(Da.tick(x)), Th.z_v10(z), Th.z_l10(z)), Nat.mul(34n, Th.p_made(Th.z_c(z))), Th.p_left(Th.z_c(z)), B.rem5(B.later(Da.x_clock(x)))):
  exit_end(Da.env(f, x, hc, hs), Da.x_clock(x), 1n, Th.z_side(z), Th.z_v10(z), Th.z_l10(z), Nat.mul(34n, Th.p_made(Th.z_c(z))), Th.p_left(Th.z_c(z)), M.ones(Th.p_seen(Th.z_c(z))), ones_most(Th.p_seen(Th.z_c(z))), {==},
    quiet_one(B.fire_of(Da.tick(x)), Th.z_v10(z), Dr.rear(Th.s_due(Th.z_side(z))), Th.p_made(Th.z_c(z)), 34n, end_time_c(f, x, hc, hs, n, z, fa)), Th.facts_o10(Da.env(f, x, hc, hs), n, z, Nil{}, fa))

def end_list(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Da.Listed(dusk(x, z, hc, hs)):
  (once_rev(Th.z_done(z), 0n, Th.p_seen(Th.z_a(z)), Th.ord_da(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa)), end_seen_a(f, x, hc, hs, n, z, fa)), (once_rev(Th.z_done(z), 4n, Th.p_seen(Th.z_b(z)), Th.ord_db(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa)), end_seen_b(f, x, hc, hs, n, z, fa)), (once_rev(Th.z_done(z), 3n, Th.p_seen(Th.z_c(z)), Th.ord_dc(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa)), end_seen_c(f, x, hc, hs, n, z, fa)), (in_rev(Th.z_done(z), 8n, Th.nods(Th.s_nap(Th.z_coal(z))), Th.ord_in_coal(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa))), (in_rev(Th.z_done(z), 9n, Th.nods(Th.s_nap(Th.z_sand(z))), Th.ord_in_sand(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa))), (in_rev(Th.z_done(z), 6n, Th.nods(Th.s_nap(Th.z_out(z))), Th.ord_in_out(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa))), (in_rev(Th.z_done(z), 10n, Th.nods(Th.s_nap(Th.z_side(z))), Th.ord_in_side(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa))), (Or.all_reverse(~Th.known, Th.z_done(z), Nil{}, Th.ord_done(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa)), Unit{}), short_rev(Th.z_done(z), Th.dozing(z), Th.ord_len(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs), n, z, Nil{}, fa)))))))))))

def end_kept(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Th.Kept(Da.f_t(f), Da.x_h0(dusk(x, z, hc, hs)), 0n, Th.lefts(z), Th.silicon(Da.dawn(dusk(x, z, hc, hs)))):
  kept_end(Da.f_t(f), Da.x_h0(x), Th.works(z), Th.lefts(z), Th.three(Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z)), Th.p_made(Th.z_c(z))), Dr.many(Th.s_due(Th.z_out(z))), Dr.many(Th.s_due(Th.z_side(z))), Th.z_sold(z), end_lefts(f, x, hc, hs, n, z, fa), Th.facts_kept(Da.env(f, x, hc, hs), n, z, Nil{}, fa),
    sub_covers(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z)), Nat.is_le(Nat.mul(40n, Th.z_sold(z)), Nat.add(Da.x_h0(x), Th.works(z))), {==}))

# The print is ready for the next tick.
def dusk_dawn(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{}), +fm: Da.Firm(f)) -> Da.Dawn(f, dusk(x, z, hc, hs)):
  (ready_end(Da.f_t(f), Da.c_prog(Da.x_a(x)), Th.z_a(z), Th.facts_a(Da.env(f, x, hc, hs), n, z, Nil{}, fa)),
    (ready_end(Da.f_t(f), Da.c_prog(Da.x_b(x)), Th.z_b(z), Th.facts_b(Da.env(f, x, hc, hs), n, z, Nil{}, fa)),
    (ready_end(Da.f_t(f), Da.c_prog(Da.x_c(x)), Th.z_c(z), Th.facts_c(Da.env(f, x, hc, hs), n, z, Nil{}, fa)),
    (Th.facts_coal(Da.env(f, x, hc, hs), n, z, Nil{}, fa),
    (Th.facts_sand(Da.env(f, x, hc, hs), n, z, Nil{}, fa),
    (Th.facts_out(Da.env(f, x, hc, hs), n, z, Nil{}, fa),
    (Th.facts_side(Da.env(f, x, hc, hs), n, z, Nil{}, fa),
    (pair_a(St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 1237n, hc, Th.coal_x(z), Dr.rear(Th.s_due(Th.z_coal(z)))), St.Line(Da.f_m(f), Da.f_owed(f), 1237n, Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x)), hc, Th.coal_x(z), Th.works(z)), end_both_coal(f, x, hc, hs, n, z, fa, fm)),
    (end_low_coal(f, x, hc, hs, n, z, fa),
    (pair_a(St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 697n, hs, Th.sand_x(z), Dr.rear(Th.s_due(Th.z_sand(z)))), St.Line(Da.f_m(f), Da.f_owed(f), 697n, Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x)), hs, Th.sand_x(z), Th.works(z)), end_both_sand(f, x, hc, hs, n, z, fa, fm)),
    (end_low_sand(f, x, hc, hs, n, z, fa),
    (Inl{{==}},
    (end_o6(f, x, hc, hs, n, z, fa),
    (end_o10(f, x, hc, hs, n, z, fa),
    (end_kept(f, x, hc, hs, n, z, fa),
    end_list(f, x, hc, hs, n, z, fa))))))))))))))))

# ---- The books of the tick ----

# The work a line's stock is worth: an item in the print or its credit outside.
def coal_on(+f: Da.Fix, +x: Da.Past) -> Nat:
  Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x))

def sand_on(+f: Da.Fix, +x: Da.Past) -> Nat:
  Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x))

def coal_top(+f: Da.Fix) -> Nat:
  1n+Nat.mul(Da.f_m(f), 1237n)

def sand_top(+f: Da.Fix) -> Nat:
  1n+Nat.mul(Da.f_m(f), 697n)

def line_more(+a: Nat, +owed: Nat, +b: Nat, +d: Nat, +d2: Nat, +full: Nat, +le: T.Le(d, d2), x: T.Le(Nat.add(a, owed), Nat.add(b, d)) | T.Le(full, b)) -> Be.Line(a, b, owed, d2, full):
  match x:
    case Inl{y}:
      Inl{A.le_trans(Nat.add(a, owed), Nat.add(b, d), Nat.add(b, d2), y, A.add_le_add_l(b, d, d2, le))}
    case Inr{y}:
      Inr{y}

# w: the tick's work as the dials show it.
def line_coal(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{}), +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Line(coal_on(f, x), coal_on(f, dusk(x, z, hc, hs)), Da.f_owed(f), Nat.mul(Da.f_m(f), w), coal_top(f)):
  line_more(coal_on(f, x), Da.f_owed(f), coal_on(f, dusk(x, z, hc, hs)), Nat.mul(Da.f_m(f), Th.works(z)), Nat.mul(Da.f_m(f), w), coal_top(f), A.mul_le_mul_l(Da.f_m(f), Th.works(z), w, le), pair_b(St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 1237n, hc, Th.coal_x(z), Dr.rear(Th.s_due(Th.z_coal(z)))), St.Line(Da.f_m(f), Da.f_owed(f), 1237n, Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x)), hc, Th.coal_x(z), Th.works(z)), end_both_coal(f, x, hc, hs, n, z, fa, fm)))

def line_sand(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{}), +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Line(sand_on(f, x), sand_on(f, dusk(x, z, hc, hs)), Da.f_owed(f), Nat.mul(Da.f_m(f), w), sand_top(f)):
  line_more(sand_on(f, x), Da.f_owed(f), sand_on(f, dusk(x, z, hc, hs)), Nat.mul(Da.f_m(f), Th.works(z)), Nat.mul(Da.f_m(f), w), sand_top(f), A.mul_le_mul_l(Da.f_m(f), Th.works(z), w, le), pair_b(St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 697n, hs, Th.sand_x(z), Dr.rear(Th.s_due(Th.z_sand(z)))), St.Line(Da.f_m(f), Da.f_owed(f), 697n, Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x)), hs, Th.sand_x(z), Th.works(z)), end_both_sand(f, x, hc, hs, n, z, fa, fm)))

def five_of(+m: Nat, +p: Nat) -> {Nat.mul(5n, Nat.mul(m, p)) == Nat.mul(m, Nat.mul(5n, p)) : Nat}:
  %A.mul_assoc(5n, m, p) : {_ == Nat.mul(m, Nat.mul(5n, p)) : Nat}
  %A.mul_comm(m, 5n) : {Nat.mul(_, p) == Nat.mul(m, Nat.mul(5n, p)) : Nat}
  A.mul_assoc(m, 5n, p)

# x steps of work and five items waiting: less than the line's top.
def low_line(+m: Nat, +x: Nat, +h: Nat, +p: Nat, +a: Nat, +lx: T.Le(x, a), +lh: T.Le(h, Nat.mul(5n, Nat.mul(m, p)))) -> T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+Nat.mul(m, Nat.add(a, Nat.mul(5n, p)))):
  %Equal.sym(Nat, Nat.mul(m, Nat.add(a, Nat.mul(5n, p))), Nat.add(Nat.mul(m, a), Nat.mul(m, Nat.mul(5n, p))), A.mul_add(m, a, Nat.mul(5n, p))) : T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+_)
  %five_of(m, p) : T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+Nat.add(Nat.mul(m, a), _))
  A.add_le_add(Nat.mul(m, x), Nat.mul(m, a), h, Nat.mul(5n, Nat.mul(m, p)), A.mul_le_mul_l(m, x, a, lx), lh)

def all_work(+m: Nat, +owed: Nat, +w: Nat, +some: T.Le(3n, w), +fit: T.Le(owed, Nat.mul(3n, m))) -> T.Le(owed, Nat.mul(m, w)):
  A.le_trans(owed, Nat.mul(3n, m), Nat.mul(m, w), fit, (%A.mul_comm(m, 3n) : T.Le(_, Nat.mul(m, w))
    A.mul_le_mul_l(m, 3n, w, some)))

def reason_go(+m: Nat, +owed: Nat, +wk: Nat, +w: Nat, +cx: Nat, +sx: Nat, +hc: Nat, +hs: Nat, +le: T.Le(wk, w), +fit: T.Le(owed, Nat.mul(3n, m)), +bc: T.Le(hc, Nat.mul(5n, Nat.mul(m, 40n))), +bs: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), x: Th.Stall(3n, wk, cx, sx)) ->
    Be.Reason(owed, Nat.mul(m, w), Nat.add(Nat.mul(m, cx), hc), 1n+Nat.mul(m, 1237n), Nat.add(Nat.mul(m, sx), hs), 1n+Nat.mul(m, 697n)):
  match x:
    case Inl{y}:
      Inl{all_work(m, owed, w, A.le_trans(3n, wk, w, y, le), fit)}
    case Inr{Inl{y}}:
      Inr{Inl{low_line(m, cx, hc, 40n, 1037n, y, bc)}}
    case Inr{Inr{y}}:
      Inr{Inr{low_line(m, sx, hs, 20n, 597n, y, bs)}}

def stall_end(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> Th.Stall(3n, Th.works(z), Th.coal_x(z), Th.sand_x(z)):
  %end_seen_a(f, x, hc, hs, n, z, fa) : Th.Stall(Th.three(M.ones(_), 1n, 1n), Th.works(z), Th.coal_x(z), Th.sand_x(z))
  %end_seen_b(f, x, hc, hs, n, z, fa) : Th.Stall(Th.three(M.ones(Th.p_seen(Th.z_a(z))), M.ones(_), 1n), Th.works(z), Th.coal_x(z), Th.sand_x(z))
  %end_seen_c(f, x, hc, hs, n, z, fa) : Th.Stall(Th.three(M.ones(Th.p_seen(Th.z_a(z))), M.ones(Th.p_seen(Th.z_b(z))), M.ones(_)), Th.works(z), Th.coal_x(z), Th.sand_x(z))
  Th.facts_stall(Da.env(f, x, hc, hs), n, z, Nil{}, fa)

def reason_end(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{}), +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Reason(Da.f_owed(f), Nat.mul(Da.f_m(f), w), coal_on(f, dusk(x, z, hc, hs)), coal_top(f), sand_on(f, dusk(x, z, hc, hs)), sand_top(f)):
  reason_go(Da.f_m(f), Da.f_owed(f), Th.works(z), w, Th.coal_x(z), Th.sand_x(z), hc, hs, le, fits_owed(Da.f_m(f), Da.f_owed(f), 40n, 1237n, Da.firm_coal(f, fm)), end_most_coal(f, x, hc, hs, n, z, fa), end_most_sand(f, x, hc, hs, n, z, fa), stall_end(f, x, hc, hs, n, z, fa))

# The dials.
def work_shown(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})) -> T.Le(Th.works(z), counted(Da.f_t(f), x, z)):
  sum_up(Th.p_did(Th.z_a(z)), Th.p_did(Th.z_b(z)), Th.p_did(Th.z_c(z)), M.ones(U32.is_eq(Th.p_prog(Th.z_a(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_a(x))))), M.ones(U32.is_eq(Th.p_prog(Th.z_b(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_b(x))))), M.ones(U32.is_eq(Th.p_prog(Th.z_c(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_c(x))))), shows(Da.f_t(f), Th.p_did(Th.z_a(z)), Da.c_prog(Da.x_a(x)), Th.p_prog(Th.z_a(z)), end_shift_a(f, x, hc, hs, n, z, fa)), shows(Da.f_t(f), Th.p_did(Th.z_b(z)), Da.c_prog(Da.x_b(x)), Th.p_prog(Th.z_b(z)), end_shift_b(f, x, hc, hs, n, z, fa)), shows(Da.f_t(f), Th.p_did(Th.z_c(z)), Da.c_prog(Da.x_c(x)), Th.p_prog(Th.z_c(z)), end_shift_c(f, x, hc, hs, n, z, fa)))

def is_nom(t: M.Timing) -> Bool:
  match t:
    case M.Nominal{}:
      True{}
    case M.Float{}:
      False{}

def shows_by(t: M.Timing, +did: Nat, +p0: U32, +p: U32, +r: Nat, +nom: {M.Nominal{} == t : M.Timing}, +c: Cr.Craft(t, r, p0), +x: Th.Shift(t, True{}, did, p0, p)) -> T.Le(M.ones(U32.is_eq(p, T.pace(t, p0))), did):
  match t:
    case M.Nominal{}:
      shows_nom(did, p0, p, r, c, x)
    case M.Float{}:
      Empty.absurd(T.Le(M.ones(U32.is_eq(p, T.pace(M.Float{}, p0))), did), A.true_false(Equal.cong(M.Timing, Bool, y => is_nom(y), M.Nominal{}, M.Float{}, nom)))

def work_nom(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{}), +dn: Da.Dawn(f, x), +nom: {M.Nominal{} == Da.f_t(f) : M.Timing}) -> T.Le(counted(Da.f_t(f), x, z), Th.works(z)):
  sum_down(Th.p_did(Th.z_a(z)), Th.p_did(Th.z_b(z)), Th.p_did(Th.z_c(z)), M.ones(U32.is_eq(Th.p_prog(Th.z_a(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_a(x))))), M.ones(U32.is_eq(Th.p_prog(Th.z_b(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_b(x))))), M.ones(U32.is_eq(Th.p_prog(Th.z_c(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_c(x))))), shows_by(Da.f_t(f), Th.p_did(Th.z_a(z)), Da.c_prog(Da.x_a(x)), Th.p_prog(Th.z_a(z)), Da.c_left(Da.x_a(x)), nom, Da.ready_craft(Da.f_t(f), Da.x_a(x), Da.dawn_a(f, x, dn)), end_shift_a(f, x, hc, hs, n, z, fa)), shows_by(Da.f_t(f), Th.p_did(Th.z_b(z)), Da.c_prog(Da.x_b(x)), Th.p_prog(Th.z_b(z)), Da.c_left(Da.x_b(x)), nom, Da.ready_craft(Da.f_t(f), Da.x_b(x), Da.dawn_b(f, x, dn)), end_shift_b(f, x, hc, hs, n, z, fa)), shows_by(Da.f_t(f), Th.p_did(Th.z_c(z)), Da.c_prog(Da.x_c(x)), Th.p_prog(Th.z_c(z)), Da.c_left(Da.x_c(x)), nom, Da.ready_craft(Da.f_t(f), Da.x_c(x), Da.dawn_c(f, x, dn)), end_shift_c(f, x, hc, hs, n, z, fa)))

def work_paid(+x: Da.Past, +z: Th.Z, +hc: Nat, +hs: Nat) -> T.Le(Nat.add(Th.works(z), Da.x_h0(x)), Nat.add(Nat.mul(40n, Th.z_sold(z)), Da.x_h0(dusk(x, z, hc, hs)))):
  %A.add_comm(Da.x_h0(x), Th.works(z)) : T.Le(_, Nat.add(Nat.mul(40n, Th.z_sold(z)), Da.x_h0(dusk(x, z, hc, hs))))
  paid(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z)), sub_covers(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z)), Nat.is_le(Nat.mul(40n, Th.z_sold(z)), Nat.add(Da.x_h0(x), Th.works(z))), {==}))
