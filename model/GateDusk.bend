import Base
import ./Arith.bend as A
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./GateBelt.bend as Gb
import ./GateDawn.bend as Da
import ./GateRuns.bend as Th
import ./GateStock.bend as St
import ./Machine.bend as M
import ./Order.bend as Or
import ./Timing.bend as T

# The end of a tick of the 4x3 print: what GateRuns.loop_is leaves is again a
# print between two ticks (GateDawn.Dawn), and the tick's work is counted.
# explore/gate/gen/dusk.py writes this file.

# ---- The next state ----

def cup(+p: Th.Pot) -> Da.Cup:
  Da.Cup{Th.p_coal(p), Th.p_sand(p), Th.p_made(p), Th.p_prog(p), Th.p_turn(p), Th.p_left(p)}

# What the outlet's last deadline is counted as: one less in every tick, also when
# its belt was asleep.
def later_room(v: Bool, +room: Nat) -> Nat:
  match v:
    case True{}:
      room
    case False{}:
      A.pred(room)

def rested(+v: Bool, +s: Th.Strip) -> Th.Strip:
  Th.Strip{Th.s_load(s), Th.s_low(s), Th.s_nap(s), Th.s_due(s), later_room(v, Th.s_room(s))}

def dusk(+x: Da.Past, +z: Th.Z, +hc: Nat, +hs: Nat, +ag: Nat) -> Da.Past:
  Da.Past{cup(Th.z_a(z)), cup(Th.z_b(z)), Th.z_f(z), Th.z_coal(z), Th.z_sand(z), rested(Th.z_v(z), Th.z_out(z)), Th.z_n7(z), Th.z_n8(z), List.reverse.go(&2, Nat, Th.z_done(z), Nil{}), hc, hs,
    Nat.sub(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z))), B.later(Da.x_clock(x)), True{}, 1n+ag}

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

def two_most(+x: Nat, +y: Nat, +k: Nat, +a: T.Le(x, k), +b: T.Le(y, k)) -> T.Le(Nat.add(x, y), Nat.mul(2n, k)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{2n, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [x, y, k], (a, (b, Unit{})), {==})

# The dials of the smelters in the order of the cells.
def counted(+t: M.Timing, +x: Da.Past, +z: Th.Z) -> Nat:
  T.paced(t, [Da.c_prog(Da.x_a(x)), Da.c_prog(Da.x_b(x))], [Th.p_prog(Th.z_a(z)), Th.p_prog(Th.z_b(z))])

def sum_up(+a: Nat, +b: Nat, +x: Nat, +y: Nat, +p: T.Le(a, x), +q: T.Le(b, y)) -> T.Le(Nat.add(a, b), Nat.add(x, Nat.add(y, 0n))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [a, b, x, y], (p, (q, Unit{})), {==})

def sum_down(+a: Nat, +b: Nat, +x: Nat, +y: Nat, +p: T.Le(x, a), +q: T.Le(y, b)) -> T.Le(Nat.add(x, Nat.add(y, 0n)), Nat.add(a, b)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [x, y, a, b], (p, (q, Unit{})), {==})

# si: the silicon in the print, m of it in smelters, b on the belt.
def kept_end(t: M.Timing, +h0: Nat, +w: Nat, +l: Nat, +m: Nat, +b: Nat, +so: Nat, +l2: T.Le(l, 78n), k: Th.Kept(t, h0, w, l, Nat.add(m, Nat.add(b, so))),
  x: St.OneOf({Nat.add(Nat.mul(40n, so), Nat.sub(Nat.add(h0, w), Nat.mul(40n, so))) == Nat.add(h0, w) : Nat}, M.Both({Nat.sub(Nat.add(h0, w), Nat.mul(40n, so)) == 0n : Nat}, T.Le(Nat.add(h0, w), Nat.mul(40n, so))))) ->
    Th.Kept(t, Nat.sub(Nat.add(h0, w), Nat.mul(40n, so)), 0n, l, Nat.add(m, Nat.add(b, 0n))):
  match t x:
    case M.Float{} y:
      Unit{}
    case M.Nominal{} Inl{+e}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}, T.K{78n}}}, [T.Claim{T.Plus{T.Times{40n, T.V{4n}}, T.V{0n}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.K{78n}}}], [Nat.sub(Nat.add(h0, w), Nat.mul(40n, so)), l, m, b, so, h0, w], (A.le_of_eq(Nat.add(Nat.mul(40n, so), Nat.sub(Nat.add(h0, w), Nat.mul(40n, so))), Nat.add(h0, w), e), (k, Unit{})), {==})
    case M.Nominal{} Inr{y}:
      (e, le) = y
      %Equal.sym(Nat, Nat.sub(Nat.add(h0, w), Nat.mul(40n, so)), 0n, e) : T.Le(Nat.add(_, Nat.add(0n, l)), Nat.add(Nat.mul(40n, Nat.add(m, Nat.add(b, 0n))), 78n))
      A.le_trans(l, 78n, Nat.add(Nat.mul(40n, Nat.add(m, Nat.add(b, 0n))), 78n), l2, A.le_add_l(Nat.mul(40n, Nat.add(m, Nat.add(b, 0n))), 78n))

# ---- The outlet's belt ----

# It was visited, or it is empty.
def calm(v: Bool, +many: Nat, +nap: Nat, +past: Nat, +le: T.Le(past, M.ones(v)), +in: T.Le(1n, Nat.add(0n, Nat.add(past, Th.nods(nap)))), x: St.OneOf({many == 0n : Nat}, {nap == 0n : Nat})) -> St.OneOf({v == True{} : Bool}, {many == 0n : Nat}):
  match v x:
    case True{} y:
      Inl{{==}}
    case False{} Inl{y}:
      Inr{y}
    case False{} Inr{+y}:
      +i2 = {(%y : T.Le(1n, Nat.add(past, Th.nods(_)))
        in) : T.Le(1n, Nat.add(past, 0n))}
      Empty.absurd(St.OneOf({False{} == True{} : Bool}, {many == 0n : Nat}), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.Claim{T.V{0n}, T.K{0n}}], [past], (i2, (le, Unit{})), {==})))

def no_true(-G: Type, h: {False{} == True{} : Bool}) -> G:
  Empty.absurd(G, A.false_true(h))

def fit_end(v: Bool, +rear: Nat, +room: Nat, +h: T.Le(rear, room), x: St.OneOf({v == True{} : Bool}, {rear == 0n : Nat})) -> T.Le(rear, later_room(v, room)):
  match v x:
    case True{} y:
      h
    case False{} Inl{y}:
      no_true(T.Le(rear, A.pred(room)), y)
    case False{} Inr{+y}:
      %Equal.sym(Nat, rear, 0n, y) : T.Le(_, A.pred(room))
      A.zero_le(A.pred(room))

def calm_rear(+v: Bool, +d: Dr.Due, x: St.OneOf({v == True{} : Bool}, {Dr.many(d) == 0n : Nat})) -> St.OneOf({v == True{} : Bool}, {Dr.rear(d) == 0n : Nat}):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      Inr{Th.none_rear(d, y)}

def low_end(v: Bool, +many: Nat, +room: Nat, -Free: Data, h: St.OneOf(M.Both(T.Le(1n, many), T.Le(9n, room)), Free), x: St.OneOf({v == True{} : Bool}, {many == 0n : Nat})) -> St.OneOf(M.Both(T.Le(1n, many), T.Le(9n, later_room(v, room))), Free):
  match v h x:
    case True{} y w:
      y
    case False{} Inr{y} w:
      Inr{y}
    case False{} Inl{y} Inl{w}:
      no_true(St.OneOf(M.Both(T.Le(1n, many), T.Le(9n, A.pred(room))), Free), w)
    case False{} Inl{y} Inr{+w}:
      no_true(St.OneOf(M.Both(T.Le(1n, many), T.Le(9n, A.pred(room))), Free), (%w : T.Le(1n, _)
        M.fst(T.Le(1n, many), T.Le(9n, room), y)))

# A smelter with silicon has long to wait only if the belt has.
def wait_most(fire: Bool, +made: Nat, +v: Bool, +lag: Nat, +room: Nat, x: Th.Wait(fire, True{}, made, v, lag, room)) -> St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(room, Nat.add(M.ones(v), lag)))):
  match fire x:
    case True{} Inl{y}:
      Inl{y}
    case True{} Inr{y}:
      Inr{T.lin(T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.V{1n}}}], [room, M.ones(v), lag], (y, Unit{}), {==})}
    case False{} y:
      y

def none_wait(+made: Nat, +lag: Nat, +l5: T.Le(lag, 5n), x: St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(0n, Nat.add(0n, lag))))) -> T.Le(made, 0n):
  match x:
    case Inl{y}:
      A.le_of_eq(made, 0n, y)
    case Inr{y}:
      no_true(T.Le(made, 0n), A.le_trans(9n, lag, 5n, y, l5))

def pot_none(+a: Nat, +b: Nat, +s: Nat, +x: T.Le(a, 0n), +y: T.Le(b, 0n)) -> T.Le(Nat.add(0n, Nat.add(Nat.mul(40n, a), Nat.mul(80n, b))), s):
  %Equal.sym(Nat, a, 0n, A.le_zero(a, x)) : T.Le(Nat.add(0n, Nat.add(Nat.mul(40n, _), Nat.mul(80n, b))), s)
  %Equal.sym(Nat, b, 0n, A.le_zero(b, y)) : T.Le(Nat.add(0n, Nat.add(0n, Nat.mul(80n, _))), s)
  A.zero_le(s)

def pot_true(+r: Nat, +h: Nat, +la: Nat, +lb: Nat, +sa: Nat, +sb: Nat, +p: T.Le(Nat.add(Nat.mul(3n, r), Nat.add(h, 3n)), Nat.add(Nat.add(Nat.add(la, sa), Nat.mul(2n, Nat.add(lb, sb))), 24n)), +a1: T.Le(sa, 1n), +b1: T.Le(sb, 1n)) -> T.Le(Nat.add(Nat.mul(3n, r), h), Nat.add(Nat.add(la, Nat.mul(2n, lb)), 24n)):
  T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{2n, T.V{3n}}}, T.K{24n}}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.V{1n}, T.K{3n}}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{4n}}, T.Times{2n, T.Plus{T.V{3n}, T.V{5n}}}}, T.K{24n}}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{5n}, T.K{1n}}], [r, h, la, lb, sa, sb], (p, (a1, (b1, (b1, Unit{})))), {==})

def pot_false(+r: Nat, +h: Nat, +la: Nat, +lb: Nat, +sa: Nat, +sb: Nat, +p: T.Le(Nat.add(Nat.mul(3n, 1n+r), Nat.add(h, 0n)), Nat.add(Nat.add(Nat.add(la, sa), Nat.mul(2n, Nat.add(lb, sb))), 24n)), +a1: T.Le(sa, 1n), +b1: T.Le(sb, 1n)) -> T.Le(Nat.add(Nat.mul(3n, r), h), Nat.add(Nat.add(la, Nat.mul(2n, lb)), 24n)):
  T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{2n, T.V{3n}}}, T.K{24n}}}, [T.Claim{T.Plus{T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{4n}}, T.Times{2n, T.Plus{T.V{3n}, T.V{5n}}}}, T.K{24n}}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{5n}, T.K{1n}}], [r, h, la, lb, sa, sb], (p, (a1, (b1, (b1, Unit{})))), {==})

def pot_end(v: Bool, room: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +sa: Nat, +sb: Nat, +lag: Nat, +l5: T.Le(lag, 5n), +p: T.Le(Nat.add(Nat.mul(3n, room), Nat.add(Nat.add(Nat.mul(40n, a), Nat.mul(80n, b)), Nat.mul(3n, M.ones(v)))), Nat.add(Nat.add(Nat.add(la, sa), Nat.mul(2n, Nat.add(lb, sb))), 24n)), +a1: T.Le(sa, 1n), +b1: T.Le(sb, 1n),
  +wa: St.OneOf({a == 0n : Nat}, T.Le(9n, Nat.add(room, Nat.add(M.ones(v), lag)))), +wb: St.OneOf({b == 0n : Nat}, T.Le(9n, Nat.add(room, Nat.add(M.ones(v), lag))))) -> T.Le(Nat.add(Nat.mul(3n, later_room(v, room)), Nat.add(Nat.mul(40n, a), Nat.mul(80n, b))), Nat.add(Nat.add(la, Nat.mul(2n, lb)), 24n)):
  match v room:
    case True{} +r:
      pot_true(r, Nat.add(Nat.mul(40n, a), Nat.mul(80n, b)), la, lb, sa, sb, p, a1, b1)
    case False{} 0n:
      pot_none(a, b, Nat.add(Nat.add(la, Nat.mul(2n, lb)), 24n), none_wait(a, lag, l5, wa), none_wait(b, lag, l5, wb))
    case False{} 1n++r:
      pot_false(r, Nat.add(Nat.mul(40n, a), Nat.mul(80n, b)), la, lb, sa, sb, p, a1, b1)

def room_less(v: Bool, room: Nat) -> T.Le(Nat.add(room, M.ones(v)), Nat.add(later_room(v, room), 1n)):
  match v room:
    case True{} +r:
      A.le_refl(Nat.add(r, 1n))
    case False{} 0n:
      {==}
    case False{} 1n++r:
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [r], Unit{}, {==})

def wait_end(+c: Nat, fire: Bool, +isf: {Nat.is_eq(B.rem5(B.later(c)), 0n) == fire : Bool}, +made: Nat, +v: Bool, +room: Nat, x: Th.Wait(fire, True{}, made, v, 1n+B.rem5(c), room), nx: St.OneOf({B.rem5(B.later(c)) == 0n : Nat}, {B.rem5(B.later(c)) == 1n+B.rem5(c) : Nat})) ->
    St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(later_room(v, room), 1n+B.rem5(B.later(c))))):
  match fire x nx:
    case True{} Inl{y} w:
      Inl{y}
    case True{} Inr{y} w:
      Inr{T.lin(T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.K{9n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.K{1n}}}], [later_room(v, room), B.rem5(B.later(c)), room, M.ones(v)], (y, (room_less(v, room), Unit{})), {==})}
    case False{} Inl{y} w:
      Inl{y}
    case False{} Inr{y} Inl{+w}:
      Empty.absurd(St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(later_room(v, room), 1n+B.rem5(B.later(c))))), A.true_false((%w : {Nat.is_eq(_, 0n) == False{} : Bool}
        isf)))
    case False{} Inr{y} Inr{+w}:
      Inr{T.lin(T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.K{9n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{4n}}}}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.K{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{4n}}, T.V{1n}}], [later_room(v, room), B.rem5(B.later(c)), room, M.ones(v), B.rem5(c)], (y, (room_less(v, room), (A.le_of_eq(1n+B.rem5(c), B.rem5(B.later(c)), Equal.sym(Nat, B.rem5(B.later(c)), 1n+B.rem5(c), w)), Unit{}))), {==})}

# ---- The sand's belt ----

def aged_end(+owed: Nat, +hs: Nat, +ag: Nat, +y0: U32, +s: Th.Strip, +p: Th.Pot, +a18: T.Le(ag, 18n), +paid: T.Le(Nat.mul(ag, owed), hs), x: Th.Age(y0, Da.ladder(1n+ag), s, 0n), se: Th.Seal(p, s)) ->
    St.OneOf(M.Both({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(Nat.add(Th.p_sand(p), Th.p_made(p)), 0n)), M.Both(T.Le(1n+ag, 19n), M.Both(Gb.Young(Da.ladder(1n+ag), Th.s_load(s)), T.Le(Nat.mul(1n+ag, owed), Nat.add(hs, owed))))):
  match x se:
    case Inl{y} Inl{w}:
      Inl{(y, w)}
    case Inl{+y} Inr{w}:
      (+u, no) = w
      no_true(St.OneOf(M.Both({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(Nat.add(Th.p_sand(p), Th.p_made(p)), 0n)), M.Both(T.Le(1n+ag, 19n), M.Both(Gb.Young(Da.ladder(1n+ag), Th.s_load(s)), T.Le(Nat.mul(1n+ag, owed), Nat.add(hs, owed))))), (%y : T.Le(1n, _)
        u))
    case Inr{Inl{y}} w:
      (g, e) = y
      Inr{(a18, (g, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{2n}}], [owed, Nat.mul(ag, owed), hs], (paid, Unit{}), {==})))}
    case Inr{Inr{y}} w:
      (g, e) = y
      no_true(St.OneOf(M.Both({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(Nat.add(Th.p_sand(p), Th.p_made(p)), 0n)), M.Both(T.Le(1n+ag, 19n), M.Both(Gb.Young(Da.ladder(1n+ag), Th.s_load(s)), T.Le(Nat.mul(1n+ag, owed), Nat.add(hs, owed))))), e)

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

def in_rev(+xs: +List<Nat>, +k: Nat, +nod: Nat, +h: T.Le(1n, Nat.add(0n, Nat.add(Or.tally(xs, k), nod))), +u: T.Le(Nat.add(0n, Nat.add(Or.tally(xs, k), nod)), 1n)) -> {Nat.add(Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k), nod) == 1n : Nat}:
  %Equal.sym(Nat, Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k), Or.tally(xs, k), tally_rev(xs, k)) : {Nat.add(_, nod) == 1n : Nat}
  A.le_antisym(Nat.add(Or.tally(xs, k), nod), 1n, u, h)

def short_rev(+xs: +List<Nat>, +doz: Nat, +h: T.Le(Nat.add(0n, Nat.add(M.len(xs), doz)), 8n)) -> T.Le(Nat.add(M.len(List.reverse.go(&2, Nat, xs, Nil{})), doz), 8n):
  %Equal.sym(Nat, M.len(List.reverse.go(&2, Nat, xs, Nil{})), Nat.add(M.len(xs), 0n), len_rev(xs, Nil{})) : T.Le(Nat.add(_, doz), 8n)
  %Equal.sym(Nat, Nat.add(M.len(xs), 0n), M.len(xs), A.add_zero(M.len(xs))) : T.Le(Nat.add(_, doz), 8n)
  h

def ready_end(+t: M.Timing, +p0: U32, +p: Th.Pot, +k: Th.PotOk(t, p0, p)) -> Da.Ready(t, cup(p)):
  (Th.potok_coal(t, p0, p, k), (Th.potok_sand(t, p0, p, k), Th.potok_craft(t, p0, p, k)))

def Drawn(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Th.Strip) -> Data:
  M.Both(St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, d, Dr.rear(Th.s_due(s))), {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32})

def drawn_end(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Th.Strip, x: Th.Drawing(e, p, full, a, h, y, d, s, 0n)) -> Drawn(e, p, full, a, h, y, d, s):
  match x:
    case Inl{y0}:
      y0
    case Inr{y0}:
      (g, w) = y0
      no_true(Drawn(e, p, full, a, h, y, d, s), w)

def going_of(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Th.Strip, x: Drawn(e, p, full, a, h, y, d, s)) -> St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, d, Dr.rear(Th.s_due(s))):
  (a0, b0) = x
  a0

def low_of(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Th.Strip, x: Drawn(e, p, full, a, h, y, d, s)) -> {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}:
  (a0, b0) = x
  b0

def credit_most(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, x: St.Going(m, owed, q, p, full, a, h, y, d, e)) -> T.Le(h, Nat.mul(5n, q)):
  (b, op) = x
  (h5, flow) = b
  h5

def end_seen_a(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> {Th.p_seen(Th.z_a(z)) == True{} : Bool}:
  seen_of(Th.p_seen(Th.z_a(z)), Th.ord_qa(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)))

def end_seen_b(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> {Th.p_seen(Th.z_b(z)) == True{} : Bool}:
  seen_of(Th.p_seen(Th.z_b(z)), Th.ord_qb(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)))

def end_time_a(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> Th.Wait(B.fire_of(Da.tick(x)), True{}, Th.p_made(Th.z_a(z)), Th.z_v(z), 1n+B.rem5(Da.x_clock(x)), Th.s_room(Th.z_out(z))):
  %end_seen_a(f, x, hc, hs, ag, n, z, fa) : Th.Wait(B.fire_of(Da.tick(x)), _, Th.p_made(Th.z_a(z)), Th.z_v(z), 1n+B.rem5(Da.x_clock(x)), Th.s_room(Th.z_out(z)))
  Th.facts_ta(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)

def end_shift_a(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> Th.Shift(Da.f_t(f), True{}, Th.p_did(Th.z_a(z)), Da.c_prog(Da.x_a(x)), Th.p_prog(Th.z_a(z))):
  %end_seen_a(f, x, hc, hs, ag, n, z, fa) : Th.Shift(Da.f_t(f), _, Th.p_did(Th.z_a(z)), Da.c_prog(Da.x_a(x)), Th.p_prog(Th.z_a(z)))
  Th.potok_shift(Da.f_t(f), Da.c_prog(Da.x_a(x)), Th.z_a(z), Th.facts_a(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa))

def end_time_b(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> Th.Wait(B.fire_of(Da.tick(x)), True{}, Th.p_made(Th.z_b(z)), Th.z_v(z), 1n+B.rem5(Da.x_clock(x)), Th.s_room(Th.z_out(z))):
  %end_seen_b(f, x, hc, hs, ag, n, z, fa) : Th.Wait(B.fire_of(Da.tick(x)), _, Th.p_made(Th.z_b(z)), Th.z_v(z), 1n+B.rem5(Da.x_clock(x)), Th.s_room(Th.z_out(z)))
  Th.facts_tb(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)

def end_shift_b(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> Th.Shift(Da.f_t(f), True{}, Th.p_did(Th.z_b(z)), Da.c_prog(Da.x_b(x)), Th.p_prog(Th.z_b(z))):
  %end_seen_b(f, x, hc, hs, ag, n, z, fa) : Th.Shift(Da.f_t(f), _, Th.p_did(Th.z_b(z)), Da.c_prog(Da.x_b(x)), Th.p_prog(Th.z_b(z)))
  Th.potok_shift(Da.f_t(f), Da.c_prog(Da.x_b(x)), Th.z_b(z), Th.facts_b(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa))

def end_few(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> T.Le(Th.works(z), 2n):
  two_most(Th.p_did(Th.z_a(z)), Th.p_did(Th.z_b(z)), 1n, did_most(Da.f_t(f), True{}, Th.p_did(Th.z_a(z)), Da.c_prog(Da.x_a(x)), Th.p_prog(Th.z_a(z)), end_shift_a(f, x, hc, hs, ag, n, z, fa)), did_most(Da.f_t(f), True{}, Th.p_did(Th.z_b(z)), Da.c_prog(Da.x_b(x)), Th.p_prog(Th.z_b(z)), end_shift_b(f, x, hc, hs, ag, n, z, fa)))

def end_lefts(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> T.Le(Th.lefts(z), 78n):
  two_most(Th.p_left(Th.z_a(z)), Th.p_left(Th.z_b(z)), 39n, left_most(Da.f_t(f), Th.p_left(Th.z_a(z)), Th.p_prog(Th.z_a(z)), Th.potok_craft(Da.f_t(f), Da.c_prog(Da.x_a(x)), Th.z_a(z), Th.facts_a(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa))), left_most(Da.f_t(f), Th.p_left(Th.z_b(z)), Th.p_prog(Th.z_b(z)), Th.potok_craft(Da.f_t(f), Da.c_prog(Da.x_b(x)), Th.z_b(z), Th.facts_b(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa))))

def end_drawn_coal(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> Drawn(Da.env(f, x, hc, hs, ag), 40n, 798n, Th.e_ac(Da.env(f, x, hc, hs, ag)), hc, Nat.add(Th.coal_x(z), Th.works(z)), 7n, Th.z_coal(z)):
  drawn_end(Da.env(f, x, hc, hs, ag), 40n, 798n, Th.e_ac(Da.env(f, x, hc, hs, ag)), hc, Nat.add(Th.coal_x(z), Th.works(z)), 7n, Th.z_coal(z), Th.facts_ci(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa))

def end_both_coal(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{}), +fm: Da.Firm(f)) -> St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 798n, hc, Th.coal_x(z), 7n, Dr.rear(Th.s_due(Th.z_coal(z)))) & St.Line(Da.f_m(f), Da.f_owed(f), 798n, Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x)), hc, Th.coal_x(z), Th.works(z)):
  St.line_ends(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 798n, Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x)), hc, Nat.add(Th.coal_x(z), Th.works(z)), 7n, Dr.rear(Th.s_due(Th.z_coal(z))), Th.coal_x(z), Th.works(z), Da.firm_one(f, fm), end_few(f, x, hc, hs, ag, n, z, fa), A.le_refl(Nat.add(Th.coal_x(z), Th.works(z))), going_of(Da.env(f, x, hc, hs, ag), 40n, 798n, Th.e_ac(Da.env(f, x, hc, hs, ag)), hc, Nat.add(Th.coal_x(z), Th.works(z)), 7n, Th.z_coal(z), end_drawn_coal(f, x, hc, hs, ag, n, z, fa)))

def end_low_coal(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> {Th.s_low(Th.z_coal(z)) == Dr.lowest(Th.s_load(Th.z_coal(z))) : U32}:
  low_of(Da.env(f, x, hc, hs, ag), 40n, 798n, Th.e_ac(Da.env(f, x, hc, hs, ag)), hc, Nat.add(Th.coal_x(z), Th.works(z)), 7n, Th.z_coal(z), end_drawn_coal(f, x, hc, hs, ag, n, z, fa))

def end_most_coal(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> T.Le(hc, Nat.mul(5n, Nat.mul(Da.f_m(f), 40n))):
  credit_most(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 798n, Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x)), hc, Nat.add(Th.coal_x(z), Th.works(z)), 7n, Dr.rear(Th.s_due(Th.z_coal(z))), going_of(Da.env(f, x, hc, hs, ag), 40n, 798n, Th.e_ac(Da.env(f, x, hc, hs, ag)), hc, Nat.add(Th.coal_x(z), Th.works(z)), 7n, Th.z_coal(z), end_drawn_coal(f, x, hc, hs, ag, n, z, fa)))

def end_drawn_sand(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> Drawn(Da.env(f, x, hc, hs, ag), 20n, 458n, Th.e_as_(Da.env(f, x, hc, hs, ag)), hs, Nat.add(Th.sand_x(z), Th.works(z)), 17n, Th.z_sand(z)):
  drawn_end(Da.env(f, x, hc, hs, ag), 20n, 458n, Th.e_as_(Da.env(f, x, hc, hs, ag)), hs, Nat.add(Th.sand_x(z), Th.works(z)), 17n, Th.z_sand(z), Th.facts_si(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa))

def end_both_sand(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{}), +fm: Da.Firm(f)) -> St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 458n, hs, Th.sand_x(z), 17n, Dr.rear(Th.s_due(Th.z_sand(z)))) & St.Line(Da.f_m(f), Da.f_owed(f), 458n, Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x)), hs, Th.sand_x(z), Th.works(z)):
  St.line_ends(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 458n, Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x)), hs, Nat.add(Th.sand_x(z), Th.works(z)), 17n, Dr.rear(Th.s_due(Th.z_sand(z))), Th.sand_x(z), Th.works(z), Da.firm_one(f, fm), end_few(f, x, hc, hs, ag, n, z, fa), A.le_refl(Nat.add(Th.sand_x(z), Th.works(z))), going_of(Da.env(f, x, hc, hs, ag), 20n, 458n, Th.e_as_(Da.env(f, x, hc, hs, ag)), hs, Nat.add(Th.sand_x(z), Th.works(z)), 17n, Th.z_sand(z), end_drawn_sand(f, x, hc, hs, ag, n, z, fa)))

def end_low_sand(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> {Th.s_low(Th.z_sand(z)) == Dr.lowest(Th.s_load(Th.z_sand(z))) : U32}:
  low_of(Da.env(f, x, hc, hs, ag), 20n, 458n, Th.e_as_(Da.env(f, x, hc, hs, ag)), hs, Nat.add(Th.sand_x(z), Th.works(z)), 17n, Th.z_sand(z), end_drawn_sand(f, x, hc, hs, ag, n, z, fa))

def end_most_sand(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> T.Le(hs, Nat.mul(5n, Nat.mul(Da.f_m(f), 20n))):
  credit_most(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 458n, Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x)), hs, Nat.add(Th.sand_x(z), Th.works(z)), 17n, Dr.rear(Th.s_due(Th.z_sand(z))), going_of(Da.env(f, x, hc, hs, ag), 20n, 458n, Th.e_as_(Da.env(f, x, hc, hs, ag)), hs, Nat.add(Th.sand_x(z), Th.works(z)), 17n, Th.z_sand(z), end_drawn_sand(f, x, hc, hs, ag, n, z, fa)))

def pair_a(-A: Type, -B: Type, p: A & B) -> A:
  (a, b) = p
  a

def pair_b(-A: Type, -B: Type, p: A & B) -> B:
  (a, b) = p
  b

def end_calm(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> St.OneOf({Th.z_v(z) == True{} : Bool}, {Dr.many(Th.s_due(Th.z_out(z))) == 0n : Nat}):
  calm(Th.z_v(z), Dr.many(Th.s_due(Th.z_out(z))), Th.s_nap(Th.z_out(z)), Or.tally(Th.z_done(z), 4n), Th.outlet_past(Th.z_out(z), Th.z_v(z), Nat.add(Nat.mul(40n, Th.p_made(Th.z_a(z))), Nat.mul(80n, Th.p_made(Th.z_b(z)))), Nat.add(Nat.add(Th.p_left(Th.z_a(z)), M.ones(Th.p_seen(Th.z_a(z)))), Nat.mul(2n, Nat.add(Th.p_left(Th.z_b(z)), M.ones(Th.p_seen(Th.z_b(z)))))), 0n, Or.tally(Th.z_done(z), 4n), Th.facts_o4(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), Th.ord_in_out(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), Th.lane_nap(Da.f_o(f), Da.f_u(f), 12n, 28n, M.Silicon{}, Th.z_out(z), Th.facts_out(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)))

def end_fit(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> T.Le(Dr.rear(Th.s_due(Th.z_out(z))), later_room(Th.z_v(z), Th.s_room(Th.z_out(z)))):
  fit_end(Th.z_v(z), Dr.rear(Th.s_due(Th.z_out(z))), Th.s_room(Th.z_out(z)), Th.outlet_fit(Th.z_out(z), Th.z_v(z), Nat.add(Nat.mul(40n, Th.p_made(Th.z_a(z))), Nat.mul(80n, Th.p_made(Th.z_b(z)))), Nat.add(Nat.add(Th.p_left(Th.z_a(z)), M.ones(Th.p_seen(Th.z_a(z)))), Nat.mul(2n, Nat.add(Th.p_left(Th.z_b(z)), M.ones(Th.p_seen(Th.z_b(z)))))), 0n, Or.tally(Th.z_done(z), 4n), Th.facts_o4(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), calm_rear(Th.z_v(z), Th.s_due(Th.z_out(z)), end_calm(f, x, hc, hs, ag, n, z, fa)))

def end_lo(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> St.OneOf(M.Both(T.Le(1n, Dr.many(Th.s_due(Th.z_out(z)))), T.Le(9n, later_room(Th.z_v(z), Th.s_room(Th.z_out(z))))), {M.open(Th.s_low(Th.z_out(z)), True{}) == True{} : Bool}):
  low_end(Th.z_v(z), Dr.many(Th.s_due(Th.z_out(z))), Th.s_room(Th.z_out(z)), {M.open(Th.s_low(Th.z_out(z)), True{}) == True{} : Bool}, Th.outlet_low(Th.z_out(z), Th.z_v(z), Nat.add(Nat.mul(40n, Th.p_made(Th.z_a(z))), Nat.mul(80n, Th.p_made(Th.z_b(z)))), Nat.add(Nat.add(Th.p_left(Th.z_a(z)), M.ones(Th.p_seen(Th.z_a(z)))), Nat.mul(2n, Nat.add(Th.p_left(Th.z_b(z)), M.ones(Th.p_seen(Th.z_b(z)))))), 0n, Or.tally(Th.z_done(z), 4n), Th.facts_o4(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), end_calm(f, x, hc, hs, ag, n, z, fa))

def end_pot(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> T.Le(Nat.add(Nat.mul(3n, later_room(Th.z_v(z), Th.s_room(Th.z_out(z)))), Nat.add(Nat.mul(40n, Th.p_made(Th.z_a(z))), Nat.mul(80n, Th.p_made(Th.z_b(z))))), Nat.add(Nat.add(Th.p_left(Th.z_a(z)), Nat.mul(2n, Th.p_left(Th.z_b(z)))), 24n)):
  pot_end(Th.z_v(z), Th.s_room(Th.z_out(z)), Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z)), Th.p_left(Th.z_a(z)), Th.p_left(Th.z_b(z)), M.ones(Th.p_seen(Th.z_a(z))), M.ones(Th.p_seen(Th.z_b(z))), 1n+B.rem5(Da.x_clock(x)), Da.rem_most(Da.x_clock(x)), Th.outlet_pot(Th.z_out(z), Th.z_v(z), Nat.add(Nat.mul(40n, Th.p_made(Th.z_a(z))), Nat.mul(80n, Th.p_made(Th.z_b(z)))), Nat.add(Nat.add(Th.p_left(Th.z_a(z)), M.ones(Th.p_seen(Th.z_a(z)))), Nat.mul(2n, Nat.add(Th.p_left(Th.z_b(z)), M.ones(Th.p_seen(Th.z_b(z)))))), 0n, Or.tally(Th.z_done(z), 4n), Th.facts_o4(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), ones_most(Th.p_seen(Th.z_a(z))), ones_most(Th.p_seen(Th.z_b(z))),
    wait_most(B.fire_of(Da.tick(x)), Th.p_made(Th.z_a(z)), Th.z_v(z), 1n+B.rem5(Da.x_clock(x)), Th.s_room(Th.z_out(z)), end_time_a(f, x, hc, hs, ag, n, z, fa)),
    wait_most(B.fire_of(Da.tick(x)), Th.p_made(Th.z_b(z)), Th.z_v(z), 1n+B.rem5(Da.x_clock(x)), Th.s_room(Th.z_out(z)), end_time_b(f, x, hc, hs, ag, n, z, fa)))

def end_wait_a(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> St.OneOf({Th.p_made(Th.z_a(z)) == 0n : Nat}, T.Le(9n, Nat.add(later_room(Th.z_v(z), Th.s_room(Th.z_out(z))), 1n+B.rem5(B.later(Da.x_clock(x)))))):
  wait_end(Da.x_clock(x), B.fire_of(Da.tick(x)), {==}, Th.p_made(Th.z_a(z)), Th.z_v(z), Th.s_room(Th.z_out(z)), end_time_a(f, x, hc, hs, ag, n, z, fa), later_next(Da.x_clock(x)))

def end_wait_b(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> St.OneOf({Th.p_made(Th.z_b(z)) == 0n : Nat}, T.Le(9n, Nat.add(later_room(Th.z_v(z), Th.s_room(Th.z_out(z))), 1n+B.rem5(B.later(Da.x_clock(x)))))):
  wait_end(Da.x_clock(x), B.fire_of(Da.tick(x)), {==}, Th.p_made(Th.z_b(z)), Th.z_v(z), Th.s_room(Th.z_out(z)), end_time_b(f, x, hc, hs, ag, n, z, fa), later_next(Da.x_clock(x)))

def end_age(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{}), +a18: T.Le(ag, 18n), +paid: T.Le(Nat.mul(ag, Da.f_owed(f)), hs)) -> Da.Aged(f, dusk(x, z, hc, hs, ag)):
  aged_end(Da.f_owed(f), hs, ag, Da.ladder(ag), Th.z_sand(z), Th.z_a(z), a18, paid, Th.facts_age(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa), Th.facts_seal(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa))

def end_list(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> Da.Listed(dusk(x, z, hc, hs, ag)):
  (once_rev(Th.z_done(z), 0n, Th.p_seen(Th.z_a(z)), Th.ord_da(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), end_seen_a(f, x, hc, hs, ag, n, z, fa)), (once_rev(Th.z_done(z), 1n, Th.p_seen(Th.z_b(z)), Th.ord_db(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), end_seen_b(f, x, hc, hs, ag, n, z, fa)), (in_rev(Th.z_done(z), 6n, Th.nods(Th.s_nap(Th.z_coal(z))), Th.ord_in_coal(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), Th.ord_up_coal(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa))), (in_rev(Th.z_done(z), 2n, Th.nods(Th.s_nap(Th.z_sand(z))), Th.ord_in_sand(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), Th.ord_up_sand(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa))), (in_rev(Th.z_done(z), 4n, Th.nods(Th.s_nap(Th.z_out(z))), Th.ord_in_out(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), Th.ord_up_out(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa))), (Or.all_reverse(~Th.known, Th.z_done(z), Nil{}, Th.ord_done(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), Unit{}), short_rev(Th.z_done(z), Th.dozing(z), Th.ord_len(n, z, Nil{}, Th.facts_ord(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)))))))))

def end_kept(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> Th.Kept(Da.f_t(f), Da.x_h0(dusk(x, z, hc, hs, ag)), 0n, Th.lefts(z), Th.silicon(Da.dawn(dusk(x, z, hc, hs, ag)))):
  kept_end(Da.f_t(f), Da.x_h0(x), Th.works(z), Th.lefts(z), Nat.add(Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z))), Dr.many(Th.s_due(Th.z_out(z))), Th.z_sold(z), end_lefts(f, x, hc, hs, ag, n, z, fa), Th.facts_kept(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa),
    sub_covers(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z)), Nat.is_le(Nat.mul(40n, Th.z_sold(z)), Nat.add(Da.x_h0(x), Th.works(z))), {==}))

# The print is ready for the next tick.
def dusk_dawn(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{}), +fm: Da.Firm(f), +a18: T.Le(ag, 18n), +paid: T.Le(Nat.mul(ag, Da.f_owed(f)), hs)) -> Da.Dawn(f, dusk(x, z, hc, hs, ag)):
  (ready_end(Da.f_t(f), Da.c_prog(Da.x_a(x)), Th.z_a(z), Th.facts_a(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), (ready_end(Da.f_t(f), Da.c_prog(Da.x_b(x)), Th.z_b(z), Th.facts_b(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)), (Th.facts_coal(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa), (Th.facts_sand(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa), (Th.facts_out(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa), (pair_a(St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 798n, hc, Th.coal_x(z), 7n, Dr.rear(Th.s_due(Th.z_coal(z)))), St.Line(Da.f_m(f), Da.f_owed(f), 798n, Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x)), hc, Th.coal_x(z), Th.works(z)), end_both_coal(f, x, hc, hs, ag, n, z, fa, fm)), (end_low_coal(f, x, hc, hs, ag, n, z, fa), (pair_a(St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 458n, hs, Th.sand_x(z), 17n, Dr.rear(Th.s_due(Th.z_sand(z)))), St.Line(Da.f_m(f), Da.f_owed(f), 458n, Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x)), hs, Th.sand_x(z), Th.works(z)), end_both_sand(f, x, hc, hs, ag, n, z, fa, fm)), (end_low_sand(f, x, hc, hs, ag, n, z, fa), (Th.facts_gc(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa), (Th.facts_gs(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa), (Inl{{==}}, (end_age(f, x, hc, hs, ag, n, z, fa, a18, paid), (end_fit(f, x, hc, hs, ag, n, z, fa), (end_lo(f, x, hc, hs, ag, n, z, fa), (end_pot(f, x, hc, hs, ag, n, z, fa), (end_wait_a(f, x, hc, hs, ag, n, z, fa), (end_wait_b(f, x, hc, hs, ag, n, z, fa), (end_kept(f, x, hc, hs, ag, n, z, fa), end_list(f, x, hc, hs, ag, n, z, fa))))))))))))))))))))

# ---- The books of the tick ----

# The work a line's stock is worth: an item in the print or its credit outside.
def coal_on(+f: Da.Fix, +x: Da.Past) -> Nat:
  Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x))

def sand_on(+f: Da.Fix, +x: Da.Past) -> Nat:
  Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x))

def coal_top(+f: Da.Fix) -> Nat:
  1n+Nat.mul(Da.f_m(f), 798n)

def sand_top(+f: Da.Fix) -> Nat:
  1n+Nat.mul(Da.f_m(f), 458n)

def line_more(+a: Nat, +owed: Nat, +b: Nat, +d: Nat, +d2: Nat, +full: Nat, +le: T.Le(d, d2), x: T.Le(Nat.add(a, owed), Nat.add(b, d)) | T.Le(full, b)) -> Be.Line(a, b, owed, d2, full):
  match x:
    case Inl{y}:
      Inl{A.le_trans(Nat.add(a, owed), Nat.add(b, d), Nat.add(b, d2), y, A.add_le_add_l(b, d, d2, le))}
    case Inr{y}:
      Inr{y}

# w: the tick's work as the dials show it.
def line_coal(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{}), +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Line(coal_on(f, x), coal_on(f, dusk(x, z, hc, hs, ag)), Da.f_owed(f), Nat.mul(Da.f_m(f), w), coal_top(f)):
  line_more(coal_on(f, x), Da.f_owed(f), coal_on(f, dusk(x, z, hc, hs, ag)), Nat.mul(Da.f_m(f), Th.works(z)), Nat.mul(Da.f_m(f), w), coal_top(f), A.mul_le_mul_l(Da.f_m(f), Th.works(z), w, le), pair_b(St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 798n, hc, Th.coal_x(z), 7n, Dr.rear(Th.s_due(Th.z_coal(z)))), St.Line(Da.f_m(f), Da.f_owed(f), 798n, Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x)), hc, Th.coal_x(z), Th.works(z)), end_both_coal(f, x, hc, hs, ag, n, z, fa, fm)))

def line_sand(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{}), +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Line(sand_on(f, x), sand_on(f, dusk(x, z, hc, hs, ag)), Da.f_owed(f), Nat.mul(Da.f_m(f), w), sand_top(f)):
  line_more(sand_on(f, x), Da.f_owed(f), sand_on(f, dusk(x, z, hc, hs, ag)), Nat.mul(Da.f_m(f), Th.works(z)), Nat.mul(Da.f_m(f), w), sand_top(f), A.mul_le_mul_l(Da.f_m(f), Th.works(z), w, le), pair_b(St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 458n, hs, Th.sand_x(z), 17n, Dr.rear(Th.s_due(Th.z_sand(z)))), St.Line(Da.f_m(f), Da.f_owed(f), 458n, Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x)), hs, Th.sand_x(z), Th.works(z)), end_both_sand(f, x, hc, hs, ag, n, z, fa, fm)))

def five_of(+m: Nat, +p: Nat) -> {Nat.mul(5n, Nat.mul(m, p)) == Nat.mul(m, Nat.mul(5n, p)) : Nat}:
  %A.mul_assoc(5n, m, p) : {_ == Nat.mul(m, Nat.mul(5n, p)) : Nat}
  %A.mul_comm(m, 5n) : {Nat.mul(_, p) == Nat.mul(m, Nat.mul(5n, p)) : Nat}
  A.mul_assoc(m, 5n, p)

# x steps of work and five items waiting: less than the line's top.
def low_line(+m: Nat, +x: Nat, +h: Nat, +p: Nat, +a: Nat, +lx: T.Le(x, a), +lh: T.Le(h, Nat.mul(5n, Nat.mul(m, p)))) -> T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+Nat.mul(m, Nat.add(a, Nat.mul(5n, p)))):
  %Equal.sym(Nat, Nat.mul(m, Nat.add(a, Nat.mul(5n, p))), Nat.add(Nat.mul(m, a), Nat.mul(m, Nat.mul(5n, p))), A.mul_add(m, a, Nat.mul(5n, p))) : T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+_)
  %five_of(m, p) : T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+Nat.add(Nat.mul(m, a), _))
  A.add_le_add(Nat.mul(m, x), Nat.mul(m, a), h, Nat.mul(5n, Nat.mul(m, p)), A.mul_le_mul_l(m, x, a, lx), lh)

def two_fit(+m: Nat, +owed: Nat, +four: T.Le(Nat.mul(3n, owed), Nat.mul(4n, m)), x: {Nat.is_le(owed, Nat.mul(2n, m)) == True{} : Bool} | {Nat.is_lt(Nat.mul(2n, m), owed) == True{} : Bool}) -> T.Le(owed, Nat.mul(2n, m)):
  match x:
    case Inl{y}:
      y
    case Inr{+y}:
      no_true(T.Le(owed, Nat.mul(2n, m)), T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.Times{2n, T.V{0n}}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.Times{2n, T.V{0n}}}, T.V{1n}}, T.Claim{T.Times{3n, T.V{1n}}, T.Times{4n, T.V{0n}}}], [m, owed], (A.succ_le_of_lt(Nat.mul(2n, m), owed, y), (A.succ_le_of_lt(Nat.mul(2n, m), owed, y), (four, Unit{}))), {==}))

def all_work(+m: Nat, +owed: Nat, +w: Nat, +some: T.Le(2n, w), +fit: T.Le(owed, Nat.mul(2n, m))) -> T.Le(owed, Nat.mul(m, w)):
  A.le_trans(owed, Nat.mul(2n, m), Nat.mul(m, w), fit, (%A.mul_comm(m, 2n) : T.Le(_, Nat.mul(m, w))
    A.mul_le_mul_l(m, 2n, w, some)))

def reason_go(+m: Nat, +owed: Nat, +wk: Nat, +w: Nat, +cx: Nat, +sx: Nat, +hc: Nat, +hs: Nat, +le: T.Le(wk, w), +fit: T.Le(owed, Nat.mul(2n, m)), +bc: T.Le(hc, Nat.mul(5n, Nat.mul(m, 40n))), +bs: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), x: Th.Stall(2n, wk, cx, sx)) ->
    Be.Reason(owed, Nat.mul(m, w), Nat.add(Nat.mul(m, cx), hc), 1n+Nat.mul(m, 798n), Nat.add(Nat.mul(m, sx), hs), 1n+Nat.mul(m, 458n)):
  match x:
    case Inl{y}:
      Inl{all_work(m, owed, w, A.le_trans(2n, wk, w, y, le), fit)}
    case Inr{Inl{y}}:
      Inr{Inl{low_line(m, cx, hc, 40n, 598n, y, bc)}}
    case Inr{Inr{y}}:
      Inr{Inr{low_line(m, sx, hs, 20n, 358n, y, bs)}}

def stall_end(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> Th.Stall(2n, Th.works(z), Th.coal_x(z), Th.sand_x(z)):
  %end_seen_a(f, x, hc, hs, ag, n, z, fa) : Th.Stall(Nat.add(M.ones(_), 1n), Th.works(z), Th.coal_x(z), Th.sand_x(z))
  %end_seen_b(f, x, hc, hs, ag, n, z, fa) : Th.Stall(Nat.add(M.ones(Th.p_seen(Th.z_a(z))), M.ones(_)), Th.works(z), Th.coal_x(z), Th.sand_x(z))
  Th.facts_stall(Da.env(f, x, hc, hs, ag), n, z, Nil{}, fa)

def reason_end(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{}), +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Reason(Da.f_owed(f), Nat.mul(Da.f_m(f), w), coal_on(f, dusk(x, z, hc, hs, ag)), coal_top(f), sand_on(f, dusk(x, z, hc, hs, ag)), sand_top(f)):
  reason_go(Da.f_m(f), Da.f_owed(f), Th.works(z), w, Th.coal_x(z), Th.sand_x(z), hc, hs, le, two_fit(Da.f_m(f), Da.f_owed(f), Da.firm_four(f, fm), A.le_or_gt(Da.f_owed(f), Nat.mul(2n, Da.f_m(f)))), end_most_coal(f, x, hc, hs, ag, n, z, fa), end_most_sand(f, x, hc, hs, ag, n, z, fa), stall_end(f, x, hc, hs, ag, n, z, fa))

# The dials.
def work_shown(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})) -> T.Le(Th.works(z), counted(Da.f_t(f), x, z)):
  sum_up(Th.p_did(Th.z_a(z)), Th.p_did(Th.z_b(z)), M.ones(U32.is_eq(Th.p_prog(Th.z_a(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_a(x))))), M.ones(U32.is_eq(Th.p_prog(Th.z_b(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_b(x))))), shows(Da.f_t(f), Th.p_did(Th.z_a(z)), Da.c_prog(Da.x_a(x)), Th.p_prog(Th.z_a(z)), end_shift_a(f, x, hc, hs, ag, n, z, fa)), shows(Da.f_t(f), Th.p_did(Th.z_b(z)), Da.c_prog(Da.x_b(x)), Th.p_prog(Th.z_b(z)), end_shift_b(f, x, hc, hs, ag, n, z, fa)))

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

def work_nom(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{}), +dn: Da.Dawn(f, x), +nom: {M.Nominal{} == Da.f_t(f) : M.Timing}) -> T.Le(counted(Da.f_t(f), x, z), Th.works(z)):
  sum_down(Th.p_did(Th.z_a(z)), Th.p_did(Th.z_b(z)), M.ones(U32.is_eq(Th.p_prog(Th.z_a(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_a(x))))), M.ones(U32.is_eq(Th.p_prog(Th.z_b(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_b(x))))), shows_by(Da.f_t(f), Th.p_did(Th.z_a(z)), Da.c_prog(Da.x_a(x)), Th.p_prog(Th.z_a(z)), Da.c_left(Da.x_a(x)), nom, Da.ready_craft(Da.f_t(f), Da.x_a(x), Da.dawn_a(f, x, dn)), end_shift_a(f, x, hc, hs, ag, n, z, fa)), shows_by(Da.f_t(f), Th.p_did(Th.z_b(z)), Da.c_prog(Da.x_b(x)), Th.p_prog(Th.z_b(z)), Da.c_left(Da.x_b(x)), nom, Da.ready_craft(Da.f_t(f), Da.x_b(x), Da.dawn_b(f, x, dn)), end_shift_b(f, x, hc, hs, ag, n, z, fa)))

def work_paid(+x: Da.Past, +z: Th.Z, +hc: Nat, +hs: Nat, +ag: Nat) -> T.Le(Nat.add(Th.works(z), Da.x_h0(x)), Nat.add(Nat.mul(40n, Th.z_sold(z)), Da.x_h0(dusk(x, z, hc, hs, ag)))):
  %A.add_comm(Da.x_h0(x), Th.works(z)) : T.Le(_, Nat.add(Nat.mul(40n, Th.z_sold(z)), Da.x_h0(dusk(x, z, hc, hs, ag))))
  paid(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z)), sub_covers(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z)), Nat.is_le(Nat.mul(40n, Th.z_sold(z)), Nat.add(Da.x_h0(x), Th.works(z))), {==}))
