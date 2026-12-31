import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./ChainBits.bend as Lo
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# A machine P that feeds a machine B next to it: the ticks since P last offered what waits, and how far each is behind the
# work that was asked. Nothing here is about a recipe. Written by explore/chains2/gen/gen_store.py.

# ---- The dial of P's offers ----

# At most this many ticks since the last offer, after the tick with this clock.
def dial(clock: Nat) -> Nat:
  1n+B.rem5(clock)

def rem_low(n: Nat) -> T.Le(B.rem5(n), 4n):
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n++k:
      rem_low(k)

def dial_low(+clock: Nat) -> T.Le(dial(clock), 5n):
  rem_low(clock)

def rem_up(n: Nat, +h: {Nat.is_eq(B.rem5(1n+n), 0n) == False{} : Bool}) -> {B.rem5(1n+n) == 1n+B.rem5(n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      Empty.absurd({B.rem5(5n) == 1n+B.rem5(4n) : Nat}, M.clash(Equal.sym(Bool, True{}, False{}, h)))
    case 5n++k:
      rem_up(k, h)

def dial_more(+c: Nat, +g: Nat, +h: {Nat.is_eq(B.rem5(1n+c), 0n) == False{} : Bool}, +l: T.Le(g, dial(c))) -> T.Le(1n+g, dial(1n+c)):
  %Equal.sym(Nat, B.rem5(1n+c), 1n+B.rem5(c), rem_up(c, h)) : T.Le(g, _)
  l

def Dial(fire: Bool, u: Nat, +most: Nat, +g: Nat) -> Data:
  match fire u:
    case True{} 0n:
      T.Le(g, 0n)
    case fire u:
      T.Le(g, most)

def dial_most(fire: Bool, u: Nat, +most: Nat, +g: Nat, h: Dial(fire, u, most, g)) -> T.Le(g, most):
  match fire u:
    case True{} 0n:
      A.le_trans(g, 0n, most, h, A.zero_le(most))
    case True{} 1n+j:
      h
    case False{} u:
      h

# At the end of a tick: the dial of its clock holds.
def dial_after(fire: Bool, +c: Nat, +g: Nat, +e: {Nat.is_eq(B.rem5(1n+c), 0n) == fire : Bool}, h: Dial(fire, 0n, dial(c), g)) -> T.Le(1n+g, dial(1n+c)):
  match fire:
    case True{}:
      A.le_trans(g, 0n, B.rem5(1n+c), h, A.zero_le(B.rem5(1n+c)))
    case False{}:
      dial_more(c, g, e, h)

def dial_next(clock: Nat, +g: Nat, h: Dial(B.fire_of(B.tick_of(B.later(clock), True{})), 0n, dial(clock), g)) -> T.Le(1n+g, dial(B.later(clock))):
  match clock:
    case 0n:
      dial_after(Nat.is_eq(B.rem5(1n), 0n), 0n, g, {==}, h)
    case 1n:
      dial_after(Nat.is_eq(B.rem5(2n), 0n), 1n, g, {==}, h)
    case 2n:
      dial_after(Nat.is_eq(B.rem5(3n), 0n), 2n, g, {==}, h)
    case 3n:
      dial_after(Nat.is_eq(B.rem5(4n), 0n), 3n, g, {==}, h)
    case 4n:
      dial_after(Nat.is_eq(B.rem5(5n), 0n), 4n, g, {==}, h)
    case 5n:
      dial_after(Nat.is_eq(B.rem5(6n), 0n), 5n, g, {==}, h)
    case 6n:
      dial_after(Nat.is_eq(B.rem5(7n), 0n), 6n, g, {==}, h)
    case 7n:
      dial_after(Nat.is_eq(B.rem5(8n), 0n), 7n, g, {==}, h)
    case 8n:
      dial_after(Nat.is_eq(B.rem5(9n), 0n), 8n, g, {==}, h)
    case 9n:
      dial_after(Nat.is_eq(B.rem5(10n), 0n), 9n, g, {==}, h)
    case 10n:
      dial_after(Nat.is_eq(B.rem5(11n), 0n), 10n, g, {==}, h)
    case 11n:
      dial_after(Nat.is_eq(B.rem5(12n), 0n), 11n, g, {==}, h)
    case 12n:
      dial_after(Nat.is_eq(B.rem5(13n), 0n), 12n, g, {==}, h)
    case 13n:
      dial_after(Nat.is_eq(B.rem5(14n), 0n), 13n, g, {==}, h)
    case 14n:
      dial_after(Nat.is_eq(B.rem5(15n), 0n), 14n, g, {==}, h)
    case 15n:
      dial_after(Nat.is_eq(B.rem5(16n), 0n), 15n, g, {==}, h)
    case 16n:
      dial_after(Nat.is_eq(B.rem5(17n), 0n), 16n, g, {==}, h)
    case 17n:
      dial_after(Nat.is_eq(B.rem5(18n), 0n), 17n, g, {==}, h)
    case 18n:
      dial_after(Nat.is_eq(B.rem5(19n), 0n), 18n, g, {==}, h)
    case 19n+j:
      h

# ---- The work that a machine is behind ----

# S: the work asked since the start. n: the steps made. J: the work of a step.
def Behind(+S: Nat, +J: Nat, +n: Nat, +lag: Nat) -> Data:
  {lag == Nat.sub(S, Nat.mul(n, J)) : Nat}

def sub_zero(b: Nat) -> {Nat.sub(0n, b) == 0n : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+p:
      {==}

def sub_two(s: Nat, x: Nat, +d: Nat) -> {Nat.sub(Nat.sub(s, x), d) == Nat.sub(s, Nat.add(d, x)) : Nat}:
  match s x:
    case 0n 0n:
      %Equal.sym(Nat, Nat.add(d, 0n), d, A.add_zero(d)) : {Nat.sub(0n, d) == Nat.sub(0n, _) : Nat}
      {==}
    case 0n 1n++q:
      Equal.trans(Nat, Nat.sub(0n, d), 0n, Nat.sub(0n, Nat.add(d, 1n+q)), sub_zero(d), Equal.sym(Nat, Nat.sub(0n, Nat.add(d, 1n+q)), 0n, sub_zero(Nat.add(d, 1n+q))))
    case 1n++p 0n:
      %Equal.sym(Nat, Nat.add(d, 0n), d, A.add_zero(d)) : {Nat.sub(1n+p, d) == Nat.sub(1n+p, _) : Nat}
      {==}
    case 1n++p 1n++q:
      %Equal.sym(Nat, Nat.add(d, 1n+q), 1n+Nat.add(d, q), A.add_succ(d, q)) : {Nat.sub(Nat.sub(p, q), d) == Nat.sub(1n+p, _) : Nat}
      sub_two(p, q, d)

def behind_on(+S: Nat, +J: Nat, +n: Nat, +lag: Nat, h: Behind(S, J, n, lag)) -> Behind(S, J, 1n+n, Nat.sub(lag, J)):
  %Equal.sym(Nat, lag, Nat.sub(S, Nat.mul(n, J)), h) : {Nat.sub(_, J) == Nat.sub(S, Nat.add(J, Nat.mul(n, J))) : Nat}
  sub_two(S, Nat.mul(n, J), J)

def behind_up(+S: Nat, +J: Nat, +n: Nat, +lag: Nat, h: Behind(S, J, n, lag)) -> T.Le(S, Nat.add(lag, Nat.mul(n, J))):
  %Equal.sym(Nat, lag, Nat.sub(S, Nat.mul(n, J)), h) : T.Le(S, Nat.add(_, Nat.mul(n, J)))
  Su.up(S, Nat.mul(n, J))

def behind_le(+S: Nat, +J: Nat, +n: Nat, +lag: Nat, +m: Nat, h: Behind(S, J, n, lag), +g: T.Le(S, Nat.add(Nat.mul(n, J), m))) -> T.Le(lag, m):
  %Equal.sym(Nat, lag, Nat.sub(S, Nat.mul(n, J)), h) : T.Le(_, m)
  Su.down(S, Nat.mul(n, J), m, g)

# In the next tick N more is asked.
def behind_tick(+S: Nat, +J: Nat, +n: Nat, +N: Nat, +lag: Nat, h: Behind(S, J, n, lag)) -> T.Le(Nat.sub(Nat.add(S, N), Nat.mul(n, J)), Nat.add(lag, N)):
  +k = {behind_up(S, J, n, lag, h) : T.Le(S, Nat.add(lag, Nat.mul(n, J)))}
  Su.down(Nat.add(S, N), Nat.mul(n, J), Nat.add(lag, N), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}], [S, N, Nat.mul(n, J), lag], (k, Unit{}), {==}))

# n steps further on: that much less is left, or nothing.
def behind_far(+S: Nat, +J: Nat, +n: Nat, +lag: Nat, +k: Nat, +g: Nat, h: Behind(S, J, n, lag), +kg: T.Le(k, g)) -> T.Le(Nat.sub(S, Nat.mul(Nat.add(n, g), J)), Nat.sub(lag, Nat.mul(k, J))):
  +u = {behind_up(S, J, n, lag, h) : T.Le(S, Nat.add(lag, Nat.mul(n, J)))}
  +v = {A.mul_le_mul_r(k, g, J, kg) : T.Le(Nat.mul(k, J), Nat.mul(g, J))}
  +w = {Su.up(lag, Nat.mul(k, J)) : T.Le(lag, Nat.add(Nat.sub(lag, Nat.mul(k, J)), Nat.mul(k, J)))}
  %Equal.sym(Nat, Nat.mul(Nat.add(n, g), J), Nat.add(Nat.mul(n, J), Nat.mul(g, J)), A.add_mul(n, g, J)) : T.Le(Nat.sub(S, _), Nat.sub(lag, Nat.mul(k, J)))
  Su.down(S, Nat.add(Nat.mul(n, J), Nat.mul(g, J)), Nat.sub(lag, Nat.mul(k, J)),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.V{5n}, T.V{2n}}, T.Claim{T.V{4n}, T.Plus{T.V{3n}, T.V{5n}}}], [S, Nat.mul(n, J), Nat.mul(g, J), Nat.sub(lag, Nat.mul(k, J)), lag, Nat.mul(k, J)], (u, (v, (w, Unit{}))), {==}))

# One machine isn't further behind than the other and the steps between them. n, l: the one, m, k: the other.
def behind_by(+S: Nat, +J: Nat, +n: Nat, +l: Nat, +m: Nat, +k: Nat, +j: Nat, +top: Nat, +low: Nat, +N: Nat, h: Behind(S, J, n, l), h2: Behind(S, J, m, k),
  +a: T.Le(k, Nat.add(low, N)), +st: T.Le(m, Nat.add(j, n)), +w: T.Le(Nat.add(low, Nat.add(N, Nat.mul(j, J))), top)) -> T.Le(l, top):
  +u = {behind_up(S, J, m, k, h2) : T.Le(S, Nat.add(k, Nat.mul(m, J)))}
  +v = {(%A.add_mul(j, n, J) : T.Le(Nat.mul(m, J), _); A.mul_le_mul_r(m, Nat.add(j, n), J, st)) : T.Le(Nat.mul(m, J), Nat.add(Nat.mul(j, J), Nat.mul(n, J)))}
  behind_le(S, J, n, l, top, h, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{3n}}}, T.V{2n}}], [S, Nat.mul(n, J), top, Nat.mul(j, J), low, N], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}], [S, Nat.mul(n, J), Nat.mul(j, J), low, N, k, Nat.mul(m, J)], (u, (v, (a, Unit{}))), {==}) : T.Le(S, Nat.add(Nat.add(Nat.add(Nat.mul(n, J), Nat.mul(j, J)), low), N))}, (w, Unit{})), {==}))

# P is j steps ahead: then it is that much less behind.
def behind_less(+S: Nat, +J: Nat, +n: Nat, +l: Nat, +m: Nat, +k: Nat, +j: Nat, +top: Nat, +low: Nat, +N: Nat, h: Behind(S, J, n, l), h2: Behind(S, J, m, k),
  +a: T.Le(k, Nat.add(low, N)), +st: T.Le(Nat.add(j, m), n), +w: T.Le(Nat.add(low, N), Nat.add(top, Nat.mul(j, J)))) -> T.Le(l, top):
  +u = {behind_up(S, J, m, k, h2) : T.Le(S, Nat.add(k, Nat.mul(m, J)))}
  +v = {(%A.add_mul(j, m, J) : T.Le(_, Nat.mul(n, J)); A.mul_le_mul_r(Nat.add(j, m), n, J, st)) : T.Le(Nat.add(Nat.mul(j, J), Nat.mul(m, J)), Nat.mul(n, J))}
  behind_le(S, J, n, l, top, h, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{2n}, T.V{3n}}}], [S, Nat.mul(n, J), top, Nat.mul(j, J), low, N], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.V{2n}}, T.Claim{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}], [S, Nat.mul(j, J), Nat.mul(n, J), low, N, k, Nat.mul(m, J)], (u, (v, (a, Unit{}))), {==}) : T.Le(Nat.add(S, Nat.mul(j, J)), Nat.add(Nat.add(Nat.mul(n, J), low), N))}, (w, Unit{})), {==}))

# ---- A supply line of a machine that is less behind ----

def item_less(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +k: Nat, +lag: Nat, +l2: Nat, +w: Nat, +u: Nat, +i: Su.Item(N, q, C, E, R, a, k, lag, w, u), +h: T.Le(l2, lag)) -> Su.Item(N, q, C, E, R, a, k, l2, w, u):
  +i1 = {M.fst(T.Le(lag, Nat.add(Su.worth(q, C, R, a, k), E)), M.Both(T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N)))), T.Le(Nat.mul(w, N), Nat.mul(5n, q))), i) : T.Le(lag, Nat.add(Su.worth(q, C, R, a, k), E))}
  +i2 = {M.fst(T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N)))), T.Le(Nat.mul(w, N), Nat.mul(5n, q)), M.snd(T.Le(lag, Nat.add(Su.worth(q, C, R, a, k), E)), M.Both(T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N)))), T.Le(Nat.mul(w, N), Nat.mul(5n, q))), i)) : T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N))))}
  +i3 = {M.snd(T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N)))), T.Le(Nat.mul(w, N), Nat.mul(5n, q)), M.snd(T.Le(lag, Nat.add(Su.worth(q, C, R, a, k), E)), M.Both(T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N)))), T.Le(Nat.mul(w, N), Nat.mul(5n, q))), i)) : T.Le(Nat.mul(w, N), Nat.mul(5n, q))}
  (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{0n}, T.V{3n}}], [l2, Su.worth(q, C, R, a, k), E, lag], (i1, (h, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{5n, T.V{3n}}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{5n, T.V{3n}}, T.V{4n}}}}, T.Claim{T.V{0n}, T.V{5n}}], [l2, Nat.mul(w, N), Su.worth(q, C, R, a, k), q, Nat.mul(u, N), lag], (i2, (h, Unit{})), {==}), i3))

def in_less(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +l2: Nat, +a: Nat, +u: Nat, i: Lo.In_b(x, rs, N, q, C, E, R, lag, a, u), +h: T.Le(l2, lag)) -> Lo.In_b(x, rs, N, q, C, E, R, l2, a, u):
  match x:
    case On.Bt{+b, +low, +n}:
      (+w, r) = i
      (k, r2) = r
      (it, dr) = r2
      (w, (k, (item_less(N, q, C, E, R, a, Li.count(b), lag, l2, w, u, it, h), dr)))
