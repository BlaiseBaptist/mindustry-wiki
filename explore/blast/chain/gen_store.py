# Writes model/BlastChainStore.bend: the arithmetic of one mixer that feeds another.
from names import *
G5 = '+y: Nat, +e: Nat, +r: Nat, +u: Nat, +g: Nat'
def pot(name, params, src, dst, hyps, zero='Unit{}', doc=''):
    return ''
s = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraLoop.bend as Lo
import ./PyraOne.bend as On
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# A mixer P that feeds a mixer B next to it, both with crafts of 80 ticks: what waits
# between them, and how far each may be behind the work that was asked. Nothing here is
# about blast compound: it holds for any two kinds with crafts of 80 ticks, where B
# takes one item of P a craft and both hold 10 of an item. BlastChainClock.bend is
# the other half of this. Written by explore/blast/chain/gen_store.py.
#
# y: what waits in P, e: what B holds of it, r: steps left of B's craft, u: 1 while
# B's visit is to come, g: ticks since P last offered what waits (every fifth tick).

# ---- The store between them ----

# While something waits in P, B has enough for 800 ticks.
def Pot(y: Nat, +e: Nat, +r: Nat, +u: Nat, +g: Nat) -> Data:
  match y:
    case 0n:
      Unit
    case 1n+j:
      T.Le(Nat.add(800n, u), Nat.add(Nat.mul(80n, e), Nat.add(r, Nat.add(1n, g))))

'''
def lem(nm, y0, src, dst, hyps, extra, doc, ydst=None):
    """src, dst: (e, r, u, g) before and after; y0: how y is before."""
    global s
    a = f'Pot({y0}, {", ".join(src)})'; b = lambda y: f'Pot({ydst or y}, {", ".join(dst)})'
    L = lambda t: f'800 + {t[2]} <= 80*({t[0]}) + ({t[1]} + (1 + {t[3]}))'
    return a, b, L
def simple(nm, src, dst, params, hyps, lin, doc, ids=''):
    global s
    s += f'''# {doc}
def {nm}(y: Nat, {params}, h: Pot(y, {", ".join(src)}){hyps}) -> Pot(y, {", ".join(dst)}):
  match y:
    case 0n:
      Unit{{}}
    case 1n++j:
      +k = h
      @lin{{{{ {lin} }}}}

'''
simple('pot_more', ('e','r','u','g'), ('1n+e','r','u','g'), '+e: Nat, +r: Nat, +u: Nat, +g: Nat', '', '800 + u <= 80*(1 + e) + (r + (1 + g)) ||| 800 + u <= 80*e + (r + (1 + g)) :: k', 'B gets one more.')
simple('pot_rest', ('e','r','1n','g'), ('e','r','0n','g'), '+e: Nat, +r: Nat, +g: Nat', '', '800 + 0 <= 80*e + (r + (1 + g)) ||| 800 + 1 <= 80*e + (r + (1 + g)) :: k', "B's visit without a step.")
simple('pot_on', ('e','r','1n','g'), ('e','A.pred(r)','0n','g'), '+e: Nat, +r: Nat, +g: Nat', '', '800 + 0 <= 80*e + (q + (1 + g)) ||| 800 + 1 <= 80*e + (r + (1 + g)) :: k ||| r <= 1 + q :: Lo.pred_up(r) ||| q := A.pred(r)', "B's visit with a step.")
simple('pot_over', ('e','0n','1n','g'), ('Nat.sub(e, 1n)','79n','0n','g'), '+e: Nat, +g: Nat', ', +e1: T.Le(1n, e)', '800 + 0 <= 80*q + (79 + (1 + g)) ||| 800 + 1 <= 80*e + (0 + (1 + g)) :: k ||| e <= 1 + q :: A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)) ||| q := Nat.sub(e, 1n)', "B's visit that ends a craft.")
simple('pot_tick', ('e','r','0n','g'), ('e','r','1n','1n+g'), '+e: Nat, +r: Nat, +g: Nat', '', '800 + 1 <= 80*e + (r + (1 + (1 + g))) ||| 800 + 0 <= 80*e + (r + (1 + g)) :: k', 'The next tick.')
s += '''# P offers one and B takes it.
def pot_drop(q: Nat, +e: Nat, +r: Nat, +u: Nat, +g: Nat, h: Pot(1n+q, e, r, u, g), +g5: T.Le(g, 5n)) -> Pot(q, 1n+e, r, u, 0n):
  match q:
    case 0n:
      Unit{}
    case 1n++j:
      +k = h
      @lin{{ 800 + u <= 80*(1 + e) + (r + (1 + 0)) ||| 800 + u <= 80*e + (r + (1 + g)) :: k ||| g <= 5 :: g5 }}

# B is full.
def pot_full(y: Nat, +e: Nat, +r: Nat, +u: Nat, +g: Nat, +h: T.Le(10n, e), +u1: T.Le(u, 1n)) -> Pot(y, e, r, u, g):
  match y:
    case 0n:
      Unit{}
    case 1n+j:
      @lin{{ 800 + u <= 80*e + (r + (1 + g)) ||| 10 <= e :: h ||| u <= 1 :: u1 }}

# B has none: then none waits in P.
def pot_none(y: Nat, +e: Nat, +r: Nat, +u: Nat, +g: Nat, h: Pot(y, e, r, u, g), +g5: T.Le(g, 5n), +r1: T.Le(r, 79n), +e0: T.Le(e, 0n)) -> T.Le(y, 0n):
  match y:
    case 0n:
      {==}
    case 1n++j:
      +k = h
      Empty.absurd(T.Le(1n+j, 0n), M.clash(@lin{{ 715 <= 0 ||| 800 + u <= 80*e + (r + (1 + g)) :: k ||| g <= 5 :: g5 ||| r <= 79 :: r1 ||| e <= 0 :: e0 }}))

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

# ---- The counts ----

# P's crafts are B's, and what waits, and what B holds.
def Cnt(+kP: Nat, +kB: Nat, +y: Nat, +e: Nat) -> Data:
  M.Both(T.Le(kP, Nat.add(kB, Nat.add(y, e))), T.Le(Nat.add(kB, Nat.add(y, e)), kP))

'''
def cnt(nm, dst, params, hy, lin, doc):
    global s
    a, b, c, d = dst; ts = lambda x: x.replace('1n+', '1 + ').replace('Nat.sub(e, 1n)', 'q')
    A_, B_, C_, D_ = map(ts, dst)
    s += f'''# {doc}
def {nm}({params}, h: Cnt({hy})) -> Cnt({a}, {b}, {c}, {d}):
  (+h1, +h2) = h
  (@lin{{{{ {A_} <= {B_} + ({C_} + ({D_})) ||| {lin[0]} }}}}, @lin{{{{ {B_} + ({C_} + ({D_})) <= {A_} ||| {lin[1]} }}}})

'''
P4 = '+kP: Nat, +kB: Nat, +y: Nat, +e: Nat'; H = ('kP <= kB + (y + e) :: h1', 'kB + (y + e) <= kP :: h2')
cnt('cnt_give', ('1n+kP','kB','y','1n+e'), P4, 'kP, kB, y, e', H, 'A craft of P goes to B.')
cnt('cnt_keep', ('1n+kP','kB','1n+y','e'), P4, 'kP, kB, y, e', H, 'A craft of P waits.')
cnt('cnt_drop', ('kP','kB','y','1n+e'), P4, 'kP, kB, 1n+y, e', ('kP <= kB + (1 + y + e) :: h1', 'kB + (1 + y + e) <= kP :: h2'), 'What waited goes to B.')
Q = ' ||| q := Nat.sub(e, 1n)'
cnt('cnt_use', ('kP','1n+kB','y','Nat.sub(e, 1n)'), P4 + ', +e1: T.Le(1n, e)', 'kP, kB, y, e', (H[0] + ' ||| e <= 1 + q :: A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1))' + Q, H[1] + ' ||| 1 + q <= e :: A.le_of_eq(Nat.add(1n, Nat.sub(e, 1n)), e, Equal.sym(Nat, e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)))' + Q), 'B uses one.')
s += '''def cnt_none(+kP: Nat, +kB: Nat, +y: Nat, +e: Nat, h: Cnt(kP, kB, y, e), +y0: T.Le(y, 0n), +e0: T.Le(e, 0n)) -> T.Le(kP, kB):
  (+h1, +h2) = h
  @lin{{ kP <= kB ||| kP <= kB + (y + e) :: h1 ||| y <= 0 :: y0 ||| e <= 0 :: e0 }}

def cnt_ten(+kP: Nat, +kB: Nat, +y: Nat, +e: Nat, h: Cnt(kP, kB, y, e), +y1: T.Le(10n, y)) -> T.Le(Nat.add(10n, kB), kP):
  (+h1, +h2) = h
  @lin{{ 10 + kB <= kP ||| kB + (y + e) <= kP :: h2 ||| 10 <= y :: y1 }}

# ---- The work that a mixer is behind ----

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
  Su.down(Nat.add(S, N), Nat.mul(n, J), Nat.add(lag, N), @lin{{ S + N <= x + (lag + N) ||| S <= lag + x :: k ||| x := Nat.mul(n, J) }})

# One mixer isn't further behind than the other and the steps between them. n, l: the one, m, k: the other.
def behind_by(+S: Nat, +J: Nat, +n: Nat, +l: Nat, +m: Nat, +k: Nat, +j: Nat, +top: Nat, +low: Nat, +N: Nat, h: Behind(S, J, n, l), h2: Behind(S, J, m, k),
  +a: T.Le(k, Nat.add(low, N)), +st: T.Le(m, Nat.add(j, n)), +w: T.Le(Nat.add(low, Nat.add(N, Nat.mul(j, J))), top)) -> T.Le(l, top):
  +u = {behind_up(S, J, m, k, h2) : T.Le(S, Nat.add(k, Nat.mul(m, J)))}
  +v = {(%A.add_mul(j, n, J) : T.Le(Nat.mul(m, J), _); A.mul_le_mul_r(m, Nat.add(j, n), J, st)) : T.Le(Nat.mul(m, J), Nat.add(Nat.mul(j, J), Nat.mul(n, J)))}
  behind_le(S, J, n, l, top, h, @lin{{ S <= z + top ||| S <= k + x :: u ||| x <= y + z :: v ||| k <= low + N :: a ||| low + (N + y) <= top :: w ||| x := Nat.mul(m, J) ||| y := Nat.mul(j, J) ||| z := Nat.mul(n, J) }})

# P is j steps ahead: then it is that much less behind.
def behind_less(+S: Nat, +J: Nat, +n: Nat, +l: Nat, +m: Nat, +k: Nat, +j: Nat, +top: Nat, +low: Nat, +N: Nat, h: Behind(S, J, n, l), h2: Behind(S, J, m, k),
  +a: T.Le(k, Nat.add(low, N)), +st: T.Le(Nat.add(j, m), n), +w: T.Le(Nat.add(low, N), Nat.add(top, Nat.mul(j, J)))) -> T.Le(l, top):
  +u = {behind_up(S, J, m, k, h2) : T.Le(S, Nat.add(k, Nat.mul(m, J)))}
  +v = {(%A.add_mul(j, m, J) : T.Le(_, Nat.mul(n, J)); A.mul_le_mul_r(Nat.add(j, m), n, J, st)) : T.Le(Nat.add(Nat.mul(j, J), Nat.mul(m, J)), Nat.mul(n, J))}
  behind_le(S, J, n, l, top, h, @lin{{ S <= z + top ||| S <= k + x :: u ||| y + x <= z :: v ||| k <= low + N :: a ||| low + N <= top + y :: w ||| x := Nat.mul(m, J) ||| y := Nat.mul(j, J) ||| z := Nat.mul(n, J) }})

# ---- A supply line of a mixer that is less behind ----

def item_less(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +k: Nat, +lag: Nat, +l2: Nat, +w: Nat, +u: Nat, +i: Su.Item(N, q, C, E, R, a, k, lag, w, u), +h: T.Le(l2, lag)) -> Su.Item(N, q, C, E, R, a, k, l2, w, u):
  ITEM

def in_less(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +l2: Nat, +a: Nat, +u: Nat, i: Lo.In_b(x, rs, N, q, C, E, R, lag, a, u), +h: T.Le(l2, lag)) -> Lo.In_b(x, rs, N, q, C, E, R, l2, a, u):
  match x:
    case On.Bt{+b, +low, +n}:
      (+w, r) = i
      (k, r2) = r
      (it, dr) = r2
      (w, (k, (item_less(N, q, C, E, R, a, Li.count(b), lag, l2, w, u, it, h), dr)))

# ---- Steps in a tick ----

def count_on(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, +n: Nat, +n0: Nat, h: Lo.Did(1n, wk, p, p0, tm), c: {n == Nat.add(wk, n0) : Nat}) -> {1n+n == Nat.add(1n, n0) : Nat}:
  (+z, r) = h
  Equal.cong(Nat, Nat, x => 1n+x, n, n0, (%z : {n == Nat.add(_, n0) : Nat}; c))
'''
if len(sys.argv) < 2:
    WW = 'Su.worth(q, C, R, a, k)'
    s = s.replace('  ITEM', '''  +i1 = {M.fst(T1, M.Both(T2, T3), i) : T1}
  +i2 = {M.fst(T2, T3, M.snd(T1, M.Both(T2, T3), i)) : T2}
  +i3 = {M.snd(T2, T3, M.snd(T1, M.Both(T2, T3), i)) : T3}
  (@lin{{ l2 <= v + E ||| lag <= v + E :: i1 ||| l2 <= lag :: h ||| v := WW }}, (@lin{{ l2 + x <= v + (5*q + y) ||| lag + x <= v + (5*q + y) :: i2 ||| l2 <= lag :: h ||| v := WW ||| x := Nat.mul(w, N) ||| y := Nat.mul(u, N) }}, i3))'''.replace('T1', f'T.Le(lag, Nat.add({WW}, E))').replace('T2', f'T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add({WW}, Nat.add(Nat.mul(5n, q), Nat.mul(u, N))))').replace('T3', 'T.Le(Nat.mul(w, N), Nat.mul(5n, q))').replace('WW', WW))
write('BlastChainStore', s)
