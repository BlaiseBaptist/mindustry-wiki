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

