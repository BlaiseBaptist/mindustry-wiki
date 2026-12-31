from zed import *
from p import LN
import re
from board import bd,VAL
# the belts that carry something: r, rn: the last deadline of a stuck belt with 1 + n items is d + r + rn*n at most
SI={'coal':dict(i=6,it='Coal',v='e_v',c=5,j=12,w='43003360',sp='fast',wd='wide',front=3,rot='West'),'sand':dict(i=2,it='Sand',v='e_u',c=12,j=28,w='18790482',sp='slow',wd='broad',front=3,rot='North'),
    'out':dict(i=4,it='Silicon',v='e_u',c=12,j=28,w='18790482',sp='slow',wd='broad',front=9,rot='West')}
out='''
# ---- Visits to the belts ----

# The print before a visit.
def set_out(+e: Env, +z: Z, +rest: +List<Nat>) -> Here:
  Here{e, z, rest}

def none_or(d: Dr.Due) -> St.OneOf({Dr.many(d) == 0n : Nat}, T.Le(1n, Dr.many(d))):
  match d:
    case Dr.D0{}:
      Inl{{==}}
    case Dr.D1{e}:
      Inr{{==}}
    case Dr.D2{e, f}:
      Inr{{==}}
    case Dr.D3{e, f, h}:
      Inr{{==}}

def none_rear(d: Dr.Due, +no: {Dr.many(d) == 0n : Nat}) -> {Dr.rear(d) == 0n : Nat}:
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      Empty.absurd({e == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 1n, 0n, no)))
    case Dr.D2{e, f}:
      Empty.absurd({f == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 2n, 0n, no)))
    case Dr.D3{e, f, h}:
      Empty.absurd({h == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 3n, 0n, no)))

def up_one(+a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(a, 1n+b):
  A.le_trans(a, b, 1n+b, h, A.le_succ(b))

def not_none(+n: Nat, -R: Data, +some: T.Le(1n, n), +no: {n == 0n : Nat}) -> R:
  Empty.absurd(R, A.false_true((%no : T.Le(1n, _)
    some)))

def roof_is(n: Nat, +j: Nat, +c: Nat) -> {Dr.roof(1n+n, j, c) == Nat.add(Nat.mul(n, c), j) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      Equal.trans(Nat, Nat.add(Dr.roof(1n+m, j, c), c), Nat.add(Nat.add(Nat.mul(m, c), j), c), Nat.add(Nat.add(c, Nat.mul(m, c)), j),
        Equal.cong(Nat, Nat, w => Nat.add(w, c), Dr.roof(1n+m, j, c), Nat.add(Nat.mul(m, c), j), roof_is(m, j, c)),
        turn_sum(Nat.mul(m, c), j, c))

def turn_sum(+x: Nat, +j: Nat, +c: Nat) -> {Nat.add(Nat.add(x, j), c) == Nat.add(Nat.add(c, x), j) : Nat}:
  A.le_antisym(Nat.add(Nat.add(x, j), c), Nat.add(Nat.add(c, x), j), '''+L('(x+j)+c <= (c+x)+j',[],{})+', '+L('(c+x)+j <= (x+j)+c',[],{})+''')

def or_left(a: Bool, -b: Bool, +h: {Bool.or(a, b) == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))

def or_right(a: Bool, -b: Bool, +h: {Bool.or(a, b) == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case False{}:
      h
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.true_false(h))

def guard_no(+x: Nat, b: Bool, -c: B.Cell, +e: {Nat.is_lt(x, 10n) == b : Bool}, +h: {B.taken(B.guard(b, c)) == False{} : Bool}) -> T.Le(10n, x):
  match b:
    case False{}:
      A.le_of_lt_false(x, 10n, e)
    case True{}:
      Empty.absurd(T.Le(10n, x), A.true_false(h))

def kept_same(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat, +si2: Nat, +le: T.Le(si, si2), +x: Kept(t, h0, did, left, si)) -> Kept(t, h0, did, left, si2):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      A.le_trans(Nat.add(h0, Nat.add(did, left)), Nat.add(Nat.mul(40n, si), 78n), Nat.add(Nat.mul(40n, si2), 78n), x,
        A.add_le_add_r(Nat.mul(40n, si), Nat.mul(40n, si2), 78n, A.mul_le_mul_l(40n, si, si2, le)))

def stall_on(+s: Nat, +w: Nat, +cx: Nat, +sx: Nat, +cx2: Nat, +sx2: Nat, +c: T.Le(cx2, cx), +d: T.Le(sx2, sx), x: Stall(s, w, cx, sx)) -> Stall(s, w, cx2, sx2):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      Inr{Inl{A.le_trans(cx2, cx, 598n, c, y)}}
    case Inr{Inr{y}}:
      Inr{Inr{A.le_trans(sx2, sx, 358n, d, y)}}

'''
# order helper defs
def move(out,a,b):
    i=out.index(f'def {a}('); j=out.index('\n\ndef ',i)+2
    d=out[i:j]; out=out[:i]+out[j:]
    k=out.index(f'def {b}('); return out[:k]+d+out[k:]
out=move(out,'turn_sum','roof_is')
out+='''def roof_five(+n: Nat, +f: Nat, +le: T.Le(f, Dr.roof(1n+n, 12n, 5n))) -> T.Le(f, Nat.add(7n, Nat.add(5n, Nat.mul(5n, n)))):
  A.le_trans(f, Nat.add(Nat.mul(n, 5n), 12n), Nat.add(7n, Nat.add(5n, Nat.mul(5n, n))), (%roof_is(n, 12n, 5n) : T.Le(f, _)
      le), (%A.mul_comm(5n, n) : T.Le(Nat.add(_, 12n), Nat.add(7n, Nat.add(5n, Nat.mul(5n, n))))
      '''+L('x+12 <= 7+(5+x)',[],dict(x='Nat.mul(5n, n)'))+'''))

def roof_twelve(+n: Nat, +f: Nat, +le: T.Le(f, Dr.roof(1n+n, 28n, 12n))) -> T.Le(f, Nat.add(17n, Nat.add(11n, Nat.mul(12n, n)))):
  A.le_trans(f, Nat.add(Nat.mul(n, 12n), 28n), Nat.add(17n, Nat.add(11n, Nat.mul(12n, n))), (%roof_is(n, 28n, 12n) : T.Le(f, _)
      le), (%A.mul_comm(12n, n) : T.Le(Nat.add(_, 28n), Nat.add(17n, Nat.add(11n, Nat.mul(12n, n))))
      '''+L('x+28 <= 17+(11+x)',[],dict(x='Nat.mul(12n, n)'))+'''))

def jam_coal(+n: Nat, +y: Nat, +h: T.Le(Nat.mul(40n, Nat.add(21n, n)), y)) -> T.Le(Nat.add(798n, Nat.add(3n, Nat.mul(2n, Nat.add(5n, Nat.mul(5n, n))))), Nat.add(y, Nat.mul(5n, 40n))):
  '''+L('798+(3+2*(5+5*(n))) <= y+200',[('40*(21+n) <= y','h')],{})+'''

def jam_sand(+n: Nat, +y: Nat, +h: T.Le(Nat.mul(20n, Nat.add(21n, n)), y), +few: T.Le(n, 2n)) -> T.Le(Nat.add(458n, Nat.add(3n, Nat.mul(2n, Nat.add(11n, Nat.mul(12n, n))))), Nat.add(y, Nat.mul(5n, 20n))):
  '''+L('458+(3+2*(11+12*(n))) <= y+100',[('20*(21+n) <= y','h'),('n <= 2','few')],{})+'''

def more_yet(+x: Nat, +l: Nat, +w: Nat) -> T.Le(x, Nat.add(Nat.add(x, l), w)):
  '''+L('x <= (x+l)+w',[],{})+'''

# Seen by the tick: the deadline of the last item is one less, or was for this one.
def draw_seen(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +d: Nat, +s: Strip, +s2: Strip, +ah: Nat, -ah2: Nat, +le: T.Le(y, y2), +far: T.Le(Dr.rear(s_due(s2)), A.pred(Dr.rear(s_due(s)))), +low: {s_low(s2) == Dr.lowest(s_load(s2)) : U32},
  x: Drawing(e, p, full, a, h, y, d, s, ah)) -> Drawing(e, p, full, a, h, y2, d, s2, ah2):
  match x:
    case Inl{z}:
      (g, old) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s2)), y2, le,
        St.line_less(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), A.le_trans(Dr.rear(s_due(s2)), A.pred(Dr.rear(s_due(s))), Dr.rear(s_due(s)), far, Cr.pred_le(Dr.rear(s_due(s)))), g)), low)}
    case Inr{z}:
      (g, some) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s2)), y2, le,
        St.line_seen(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), far, g)), low)}

# A stuck belt, and 20 in the smelters.
def draw_jams(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +d: Nat, +s: Strip, +s2: Strip, +ah: Nat, -ah2: Nat, +le: T.Le(y, y2), +r: Nat, +top: T.Le(Dr.rear(s_due(s2)), Nat.add(d, r)), +much: T.Le(Nat.add(full, Nat.add(3n, Nat.mul(2n, r))), Nat.add(y2, Nat.mul(5n, p))),
  +low: {s_low(s2) == Dr.lowest(s_load(s2)) : U32}, x: Drawing(e, p, full, a, h, y, d, s, ah)) -> Drawing(e, p, full, a, h, y2, d, s2, ah2):
  match x:
    case Inl{z}:
      (g, old) = z
      Inl{(St.line_jams(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y2, d, d, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), r, top, much,
        St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s)), y2, le, g)), low)}
    case Inr{z}:
      (g, some) = z
      Inl{(St.line_jams(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y2, 1n+d, d, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), r, top, much,
        St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 1n+d, Dr.rear(s_due(s)), y2, le, g)), low)}

# ---- The sand's belt ----

def top_none(x: Nat, +y: Nat, +h: T.Le(Nat.add(1n+x, y), 1n)) -> {x == 0n : Nat}:
  match x:
    case 0n:
      {==}
    case 1n+r:
      Empty.absurd({1n+r == 0n : Nat}, A.false_true(h))

def top_last(+x: Nat, +y: Nat, +w: Nat, +h: T.Le(Nat.add(1n+x, Nat.add(y, w)), 1n)) -> T.Le(1n+y, 1n):
  '''+L('1+y <= 1',[('(1+x)+(y+w) <= 1','h')],{})+'''

def young_now(+y0: U32, +y1: U32, +s: Strip, +ah: Nat, +some: T.Le(1n, Dr.many(s_due(s))), +on: T.Le(1n, ah), x: Age(y0, y1, s, ah)) -> Gb.Young(y0, s_load(s)):
  match x:
    case Inl{y}:
      not_none(Dr.many(s_due(s)), Gb.Young(y0, s_load(s)), some, y)
    case Inr{Inl{y}}:
      (g, no) = y
      not_none(ah, Gb.Young(y0, s_load(s)), on, no)
    case Inr{Inr{y}}:
      (g, some) = y
      g

def young_many(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, +y: U32, r: Dr.Row(o, v, c, it, d, load), x: Gb.Young(y, load)) -> T.Le(1n, Dr.many(d)):
  match d load:
    case Dr.D0{} M.Empty{}:
      Empty.absurd(T.Le(1n, 0n), x)
    case Dr.D0{} M.One{+a, +p}:
      Empty.absurd(T.Le(1n, 0n), r)
    case Dr.D0{} M.Two{+a, +p, +b, +q}:
      Empty.absurd(T.Le(1n, 0n), r)
    case Dr.D0{} M.Three{+a, +p, +b, +q, +k, +w}:
      Empty.absurd(T.Le(1n, 0n), r)
    case Dr.D1{e} l:
      {==}
    case Dr.D2{e, f} l:
      {==}
    case Dr.D3{e, f, h} l:
      {==}

def shut_side(b: Bool, +s: U32, +x: U32, +e: {U32.is_lt(s, x) == b : Bool}, +le: T.Below(x, s)) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true('''+L('1 <= 0',[('1+s <= x','T.lt_val(s, x, e)'),('x <= s','T.le_val(x, s, le)')],dict(s='T.val(s)',x='T.val(x)'))+'''))

# An item near its start keeps the side of the belt shut.
def seal_on(+p: Pot, +s: Strip, +y: U32, +some: T.Le(1n, Dr.many(s_due(s))), +lw: {s_low(s) == Dr.lowest(s_load(s)) : U32}, +g: Gb.Young(y, s_load(s)), +shy: T.Below(y, M.side_gap())) -> Seal(p, s):
  Inr{(some, (%Equal.sym(U32, s_low(s), Dr.lowest(s_load(s)), lw) : {M.open(_, True{}) == False{} : Bool}
    shut_side(U32.is_lt(M.side_gap(), Dr.lowest(s_load(s))), M.side_gap(), Dr.lowest(s_load(s)), {==}, T.below_trans(Dr.lowest(s_load(s)), y, M.side_gap(), Gb.young_low(s_load(s), y, g), shy))))}

def seal_none(+p: Pot, +s: Strip, +s2: Strip, +no: {Dr.many(s_due(s)) == 0n : Nat}, x: Seal(p, s)) -> Seal(p, s2):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      (some, z) = y
      not_none(Dr.many(s_due(s)), Seal(p, s2), some, no)

# ---- The outlet's belt ----

def once_now(+v: Bool, +ah: Nat, +room: Nat, +on: T.Le(1n, ah), x: St.OneOf({v == False{} : Bool}, St.OneOf({ah == 0n : Nat}, T.Le(10n, room)))) -> St.OneOf({v == False{} : Bool}, T.Le(10n, room)):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      not_none(ah, St.OneOf({v == False{} : Bool}, T.Le(10n, room)), on, y)
    case Inr{Inr{y}}:
      Inr{y}

def ten(r: Nat, +x: Nat, +h: T.Le(10n, r)) -> T.Le(9n, Nat.add(A.pred(r), x)):
  match r:
    case 0n:
      Empty.absurd(T.Le(9n, Nat.add(0n, x)), A.false_true(h))
    case 1n++k:
      '''+L('9 <= k+x',[('10 <= 1+k','h')],{})+'''

def later(+r: Nat, +x: Nat, +h: T.Le(9n, Nat.add(r, x))) -> T.Le(9n, Nat.add(A.pred(r), 1n+x)):
  '''+L('9 <= q+(1+x)',[('9 <= r+x','h'),('r <= 1+q','St.pred_least(r)')],dict(q='A.pred(r)'))+'''

def wait_seen(fire: Bool, seen: Bool, +made: Nat, v: Bool, +lag: Nat, +r: Nat, +ov: St.OneOf({v == False{} : Bool}, T.Le(10n, r)), x: Wait(fire, seen, made, v, lag, r)) -> Wait(fire, seen, made, True{}, lag, A.pred(r)):
  match fire seen v ov x:
    case True{} True{} +w +y Inl{z}:
      Inl{z}
    case True{} False{} +w +y Inl{z}:
      Inl{z}
    case False{} True{} +w +y Inl{z}:
      Inl{z}
    case False{} False{} +w +y Inl{z}:
      Inl{z}
    case True{} True{} +w Inr{+y} Inr{z}:
      Inr{ten(r, 1n, y)}
    case True{} False{} +w Inr{+y} Inr{z}:
      Inr{ten(r, 1n+lag, y)}
    case False{} True{} +w Inr{+y} Inr{z}:
      Inr{ten(r, 1n+lag, y)}
    case False{} False{} +w Inr{+y} Inr{z}:
      Inr{ten(r, 1n+lag, y)}
    case True{} True{} False{} Inl{y} Inr{z}:
      Inr{later(r, 0n, z)}
    case True{} False{} False{} Inl{y} Inr{z}:
      Inr{later(r, lag, z)}
    case False{} True{} False{} Inl{y} Inr{z}:
      Inr{later(r, lag, z)}
    case False{} False{} False{} Inl{y} Inr{z}:
      Inr{later(r, lag, z)}
    case True{} True{} True{} Inl{y} Inr{z}:
      Empty.absurd(Wait(True{}, True{}, made, True{}, lag, A.pred(r)), A.true_false(y))
    case True{} False{} True{} Inl{y} Inr{z}:
      Empty.absurd(Wait(True{}, False{}, made, True{}, lag, A.pred(r)), A.true_false(y))
    case False{} True{} True{} Inl{y} Inr{z}:
      Empty.absurd(Wait(False{}, True{}, made, True{}, lag, A.pred(r)), A.true_false(y))
    case False{} False{} True{} Inl{y} Inr{z}:
      Empty.absurd(Wait(False{}, False{}, made, True{}, lag, A.pred(r)), A.true_false(y))

def soon(+ov: Nat, +lg: Nat, +o1: T.Le(ov, 1n), +l5: T.Le(lg, 5n), +h: T.Le(9n, Nat.add(0n, Nat.add(ov, lg)))) -> Empty:
  A.false_true('''+L('1 <= 0',[('9 <= 0+(ov+lg)','h'),('ov <= 1','o1'),('lg <= 5','l5')],{})+''')

# One visit: the room is one less.
def pot_seen(r: Nat, +ma: Nat, +mb: Nat, +ov: Nat, +lg: Nat, +sp: Nat, +o1: T.Le(ov, 1n), +l5: T.Le(lg, 5n), +wa: St.OneOf({ma == 0n : Nat}, T.Le(9n, Nat.add(r, Nat.add(ov, lg)))), +wb: St.OneOf({mb == 0n : Nat}, T.Le(9n, Nat.add(r, Nat.add(ov, lg)))),
  +pot: T.Le(Nat.add(Nat.mul(3n, r), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), Nat.mul(3n, ov))), Nat.add(sp, 24n))) -> T.Le(Nat.add(Nat.mul(3n, A.pred(r)), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), Nat.mul(3n, 1n))), Nat.add(sp, 24n)):
  match r wa wb:
    case 1n++k x y:
      '''+L('3*(k)+((40*(ma)+80*(mb))+3) <= sp+24',[('3*(1+k)+((40*(ma)+80*(mb))+3*(ov)) <= sp+24','pot')],{})+'''
    case 0n Inl{x} Inl{y}:
      %Equal.sym(Nat, ma, 0n, x) : T.Le(Nat.add(0n, Nat.add(Nat.add(Nat.mul(40n, _), Nat.mul(80n, mb)), 3n)), Nat.add(sp, 24n))
      %Equal.sym(Nat, mb, 0n, y) : T.Le(Nat.add(0n, Nat.add(Nat.add(0n, Nat.mul(80n, _)), 3n)), Nat.add(sp, 24n))
      '''+L('3 <= sp+24',[],{})+'''
    case 0n Inr{+x} y:
      Empty.absurd(T.Le(Nat.add(0n, Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), 3n)), Nat.add(sp, 24n)), soon(ov, lg, o1, l5, x))
    case 0n Inl{x} Inr{+y}:
      Empty.absurd(T.Le(Nat.add(0n, Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), 3n)), Nat.add(sp, 24n)), soon(ov, lg, o1, l5, y))

# With 8 visits to go at most, the side is open.
def rear_many(d: Dr.Due, +h: T.Le(9n, Dr.rear(d))) -> T.Le(1n, Dr.many(d)):
  match d:
    case Dr.D0{}:
      Empty.absurd(T.Le(1n, 0n), A.false_true(h))
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, g}:
      {==}

def side_low(b: Bool, +o: U32, +u: Nat, +sg: U32, +js: {M.side_gap() == sg : U32}, +far: T.Le(Nat.add(1n+T.val(sg), Nat.mul(8n, u)), T.val(o)), +load: M.Load, +low: U32, +d: Dr.Due, +q: Nat, +row: Dr.Row(o, u, 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +fit: T.Le(Dr.rear(d), q), +e: {Nat.is_lt(Dr.rear(d), 9n) == b : Bool}) -> St.OneOf(M.Both(T.Le(1n, Dr.many(d)), T.Le(9n, q)), {M.open(low, True{}) == True{} : Bool}):
  match b:
    case False{}:
      +r9 = {A.le_of_lt_false(Dr.rear(d), 9n, e) : T.Le(9n, Dr.rear(d))}
      Inl{(rear_many(d, r9), A.le_trans(9n, Dr.rear(d), q, r9, fit))}
    case True{}:
      +le = {A.succ_le_of_lt(Dr.rear(d), 9n, e) : T.Le(1n+Dr.rear(d), 9n)}
      Inr{(%Equal.sym(U32, low, Dr.lowest(load), lw) : {M.open(_, True{}) == True{} : Bool}
        Gd.side_open(load, d, o, u, 12n, M.Silicon{}, sg, 8n, js, far, row, le))}

'''
DRW={'coal':('ci',40,798,'e_ac','e_hc','coal_x',7,'Nat.add(5n, Nat.mul(5n, n))','roof_five'),'sand':('si',20,458,'e_as_','e_hs','sand_x',17,'Nat.add(11n, Nat.mul(12n, n))','roof_twelve')}
W0='B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}'
def sub(t,z2,T2,n): return re.sub(r'\b(z|todo|n)\b',lambda m:{'z':z2,'todo':T2,'n':n}[m[1]],t)
FD=dict(C.FACTS)
GEAR=lambda w: f'gear_{w}(e, gear)'
def emit(name,head,z2,T2,fc,ff,pre=''):
    """split into one lemma per changed fact"""
    o=''
    args=', '.join(re.findall(r'[+-]?(\w+):',re.sub(r'\{[^{}]*\}|\([^()]*\)','',re.sub(r'\{[^{}]*\}|\([^()]*\)','',re.sub(r'\([^()]*\)','',head[1:-1])))))
    for x in FN:
        if fc[x]==ff(x): continue
        o+=f'def {name}_{x}{head} -> {sub(FD[x],z2,T2,"f")}:\n{pre}  {fc[x]}\n\n'
        fc[x]=f'{name}_{x}({args})'
    o+=f'def {name}{head} -> Facts(e, f, {z2}, {T2}):\n  '+tup([fc[x] for x in FN])+'\n\n'
    return o,args
OARGS=lambda t: f"z_out(z), z_v(z), {C.MADE}, {C.SPARE}, Or.tally({t}, 4n), Or.tally(z_done(z), 4n)"
def outlet_after(T3,T2,done2,new,fit2,low2,no2,ff):
    """the facts o4, ta, tb after the visit"""
    oa=OARGS(T3)+', '+ff('o4'); fc={}
    AH=f'Or.tally({T3}, 4n)'
    SOFT=lambda x: f'soft(B.fire_of(e_k(e)), p_seen(z_{x}(z)), p_made(z_{x}(z)), z_v(z), e_lag(e), s_room(z_out(z)), {ff("t"+x)})'
    UP=f'ord_up_out(1n+f, z, {T3}, {ff("ord")})'
    past=f'top_last(Or.tally(rest, 4n), Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))), {UP})' if done2 else f'A.le_trans(Or.tally(z_done(z), 4n), M.ones(z_v(z)), 1n, outlet_past({oa}), T.bit_le(z_v(z)))'
    fc['o4']=f'({fit2}, ({low2}, (pot_seen(s_room(z_out(z)), p_made(z_a(z)), p_made(z_b(z)), M.ones(z_v(z)), e_lag(e), {C.SPARE}, T.bit_le(z_v(z)), {GEAR("lag")}, {SOFT("a")}, {SOFT("b")}, outlet_pot({oa})), ({past}, Inr{{Inl{{{no2}}}}}))))'
    for x in 'ab': fc['t'+x]=f'wait_seen(B.fire_of(e_k(e)), p_seen(z_{x}(z)), p_made(z_{x}(z)), z_v(z), e_lag(e), s_room(z_out(z)), once_now(z_v(z), {AH}, s_room(z_out(z)), A.zero_le(Or.tally(rest, 4n)), outlet_once({oa})), {ff("t"+x)})'
    return fc
NONE4=lambda T3,ff,b='out',i=4: f'top_none(Or.tally(rest, {i}n), Nat.add(Or.tally(z_done(z), {i}n), nods(s_nap(z_{b}(z)))), ord_up_{b}(1n+f, z, {T3}, {ff("ord")}))'
# ---- empty belts ----
for b in list(SI)+['n7','n8']:
    real=b in SI
    i=SI[b]['i'] if real else int(b[1:]); T3=f'Con{{{i}n, rest}}'; ff=lambda x: f'facts_{x}(e, 1n+f, z, {T3}, facts)'
    nap=f's_nap(z_{b}(z))' if real else f'z_{b}(z)'
    if real:
        S=f'z_{b}(z)'; D=SI[b]; OV=f"e_o(e), {D['v']}(e), {D['c']}n"
        RM=f'A.pred(s_room({S}))' if b=='out' else f's_room({S})'
        NO=f', +no: {{Dr.many(s_due({S})) == 0n : Nat}}'; NEW=f'Strip{{M.Empty{{}}, M.one(), dz, s_due({S}), {RM}}}'
    else: NO='';NEW='dz'
    vv={'v':'True{}'} if b=='out' else {}
    for how,done,T2 in (('up',f'Con{{{i}n, z_done(z)}}','rest'),('nap','z_done(z)','M.swap(rest)')):
        z2=zw(**{b:NEW,'done':done},**vv)
        fc={x:ff(x) for x in FN}
        TL=lambda j: f'Or.tally({T2}, {j}n)'
        SW=lambda j: f'Or.count_swap(rest, {j}n)'
        AT=lambda j: f'A.le_refl(Or.tally(rest, {j}n))' if how=='up' else f'is_same({TL(j)}, Or.tally(rest, {j}n), {SW(j)})'
        NOW=lambda no,j: no if how=='up' else f'Equal.trans(Nat, {TL(j)}, Or.tally(rest, {j}n), 0n, {SW(j)}, {no})'
        for nm,j,bb in (('ci',6,'coal'),('si',2,'sand')):
            _,p_,full,aa,hh,xx,dd,_,_=DRW[bb]
            Y_=f'Nat.add({xx}(z), works(z))'
            if bb==b: fc[nm]=(f'draw_seen(e, {p_}n, {full}n, {aa}(e), {hh}(e), {Y_}, {Y_}, {dd}n, z_{bb}(z), {NEW}, Or.tally({T3}, {j}n), {TL(j)}, A.le_refl({Y_}), '
                f'(%Equal.sym(Nat, Dr.rear(s_due({S})), 0n, none_rear(s_due({S}), no)) : T.Le(_, A.pred(_))\n    {{==}}), {{==}}, {ff(nm)})')
            elif how=='nap': fc[nm]=f'draw_on(e, {p_}n, {full}n, {aa}(e), {hh}(e), {Y_}, {Y_}, {dd}n, z_{bb}(z), Or.tally({T3}, {j}n), {TL(j)}, A.le_refl({Y_}), {AT(j)}, {ff(nm)})'
        if b=='sand': fc['age']='Inl{no}'; fc['gs']='Unit{}'; fc['seal']=f'seal_none(z_a(z), {S}, {NEW}, no, {ff("seal")})'
        elif how=='nap': fc['age']=f'(%Equal.sym(Nat, {TL(2)}, Or.tally(rest, 2n), {SW(2)}) : Age(e_y0(e), e_y1(e), z_sand(z), _)\n    {ff("age")})'
        if b=='coal': fc['gc']='Unit{}'
        if b=='out':
            fit2=f'(%Equal.sym(Nat, Dr.rear(s_due({S})), 0n, none_rear(s_due({S}), no)) : T.Le(_, {RM})\n    A.zero_le({RM}))'
            fc.update(outlet_after(T3,T2,how=='up',NEW,fit2,'Inr{{==}}',NOW(NONE4(T3,ff),4),ff))
        elif how=='nap':
            oh=C.MADE+', '+C.SPARE
            fc['o4']=f'(%Equal.sym(Nat, {TL(4)}, Or.tally(rest, 4n), {SW(4)}) : Outlet(z_out(z), z_v(z), {oh}, _, Or.tally(z_done(z), 4n))\n    {ff("o4")})'
        if real:
            la=f"{OV}, {D['j']}n, M.{D['it']}{{}}, {S}, {ff(b)}"
            fc[b]=(f"((%bare_row({OV}, M.{D['it']}{{}}, s_due({S}), s_load({S}), lane_row({la}), no) : Dr.Row({OV}, M.{D['it']}{{}}, s_due({S}), _)\n    lane_row({la})), (lane_tall({la}), Inl{{no}}))")
        O_=f'f, z, rest, {NEW}, {ff("ord")}'
        if how=='up': fc['ord']=f'awake_{i}({O_}, (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{{}}, zz) : T.Le(M.ones(_), 0n)\n    {{==}}))'
        else: fc['ord']=f'asleep_{i}({O_}, (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{{}}, zz) : T.Le(1n, M.ones(_))\n    {{==}}), ones_le(Nat.is_eq(dz, 60n)))'
        BB='False{}' if how=='up' else 'True{}'
        head=f'(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3}){NO}, +dz: Nat, +zz: {{Nat.is_eq(dz, 60n) == {BB} : Bool}})'
        o,_=emit(f'{b}_{how}',head,z2,T2,fc,ff); out+=o
    FA='e, f, z, rest, gear, facts, '+('no, ' if real else '')+'dz, zz'
    CELL='B.Belt{M.Empty{}, M.one(), dz}'
    G=lambda a:f'Holds(e, f, B.requeue({a}, {CELL}, {i}n, {W0}))'
    out+=f"""def {b}_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3}){NO}, +dz: Nat, b: Bool, +zz: {{Nat.is_eq(dz, 60n) == b : Bool}}) -> {G('b')}:
  match b:
    case False{{}}:
      ({zw(**{b:NEW,'done':f'Con{{{i}n, z_done(z)}}'},**vv)}, (rest, ({{==}}, (gear, {b}_up({FA})))))
    case True{{}}:
      ({zw(**{b:NEW},**vv)}, (M.swap(rest), ({{==}}, (gear, {b}_nap({FA})))))

"""
NEWF=lambda b: f'Strip{{load, low, nap, d, '+(f'A.pred(s_room(z_{b}(z)))' if b=='out' else f's_room(z_{b}(z))')+'}'
# ---- belts with items ----
for b in SI:
    D=SI[b]; i=D['i']; T3=f'Con{{{i}n, rest}}'; ff=lambda x: f'facts_{x}(e, 1n+f, z, {T3}, facts)'; S=f'z_{b}(z)'; N=b.capitalize()
    OVC=f"e_o(e), {D['v']}(e), {D['c']}n"; IT=f"M.{D['it']}{{}}"; H='set_out(e, z, rest)'
    RM=f'A.pred(s_room({S}))' if b=='out' else f's_room({S})'
    NEW=f'Strip{{load, low, nap, d, {RM}}}'
    PB='+load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due'
    ROW=f'Dr.Row({OVC}, {IT}, d, load)'
    GAP={'coal':', +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load)','sand':', +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load)','out':''}[b]
    COMMON=f'+row: {ROW}, +lw: {{low == Dr.lowest(load) : U32}}, +nz: {{nap == 0n : Nat}}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), {D["j"]}n, {D["c"]}n)){GAP}'
    laneN=f'(row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), {D["j"]}n, {D["c"]}n), top), Inr{{nz}}))'
    ordN=f'awake_{i}(f, z, rest, {NEW}, {ff("ord")}, (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)\n    {{==}}))'
    if b in DRW:
        nm,p_,full,aa,hh,xx,dd,rr,roof=DRW[b]
        SUM=f'{N}Sum({H}, Dr.many(d), x, y)'; sg=lambda k: f'{b}sum_{k}({H}, Dr.many(d), x, y, s)'
        npots={q:f'{b}_to(z_{q}(z), {w})' for q,w in zip('ab','xy')}
        z2=zw(**npots,f='g',**{b:NEW},done=f'Con{{{i}n, z_done(z)}}')
        for how in ('go','jam'):
            fc={x:ff(x) for x in FN}
            for q in 'ab':
                PK=f'e_t(e), e_p{q}(e), z_{q}(z), {ff(q)}'
                fc[q]='('+(f'{sg(q)}, (potok_sand({PK})' if b=='coal' else f'potok_coal({PK}), ({sg(q)}')+f', (potok_craft({PK}), potok_shift({PK}))))'
                if b=='sand': fc[q]=fc[q].replace(', (potok_craft',', (potok_craft')
            X1='coal_x(z)';X2=f'coal_x({z2})';Y1='sand_x(z)';Y2=f'sand_x({z2})'
            old=f'items(p_{b}(z_a(z)), p_{b}(z_b(z)), Dr.many(s_due({S})))'; new='items(x, y, Dr.many(d))'
            down=f'A.add_le_add_r(Nat.mul({p_}n, {new}), Nat.mul({p_}n, {old}), lefts(z), A.mul_le_mul_l({p_}n, {new}, {old}, {sg("down")}))'
            up=f'A.add_le_add_r(Nat.mul({p_}n, {old}), Nat.mul({p_}n, {new}), lefts(z), A.mul_le_mul_l({p_}n, {old}, {new}, {sg("up")}))'
            c_,s_=(down,f'A.le_refl({Y1})') if b=='coal' else (f'A.le_refl({X1})',down)
            fc['stall']=f'stall_on(seens(z), works(z), {X1}, {Y1}, {X2}, {Y2}, {c_}, {s_}, {ff("stall")})'
            if b=='coal': fc['warm']=f'warm_on({{B.warm_of(e_k(e)) == True{{}} : Bool}}, {X2}, {X1}, {down}, {ff("warm")})'
            fc[b]=laneN; fc['g'+b[0]]='gp'
            if b=='sand':
                fc['age']=f'Inr{{Inl{{(yg, {NONE4(T3,ff,"sand",2)})}}}}'
                fc['seal']=f'seal_on(sand_to(z_a(z), x), {NEW}, e_y1(e), young_many({OVC}, {IT}, d, load, e_y1(e), row, yg), lw, yg, {GEAR("shy")})'
            YO=f'Nat.add({xx}(z), works(z))'; YN=f'Nat.add({xx}({z2}), works(z))'
            YL=f'A.add_le_add_r({xx}(z), {xx}({z2}), works(z), {up})'
            CM=f'e, {p_}n, {full}n, {aa}(e), {hh}(e), {YO}, {YN}, {dd}n, {S}, {NEW}, Or.tally({T3}, {i}n), Or.tally(rest, {i}n), {YL}'
            if how=='go': fc[nm]=f'draw_seen({CM}, far, lw, {ff(nm)})'; EX=f', +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due({S}))))'
            else:
                EX=f', +n: Nat, +mn: {{Dr.many(d) == 1n+n : Nat}}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)'
                sm=L('21+n <= x+y+w',[('1+n <= w','is_same(Dr.many(d), 1n+n, mn)'),('10 <= x','ax'),('10 <= y','ay')],dict(w='Dr.many(d)'))
                few='' if b=='coal' else ', '+L('n <= 2',[('1+n <= w','is_same(Dr.many(d), 1n+n, mn)'),('w <= 3',f'three_most({OVC}, {IT}, d, load, row)')],dict(w='Dr.many(d)'))
                fc[nm]=(f'draw_jams({CM}, {rr}, {roof}(n, Dr.rear(d), (%mn : T.Le(Dr.rear(d), Dr.roof(_, {D["j"]}n, {D["c"]}n))\n    top)), '
                  f'jam_{b}(n, {YN}, A.le_trans(Nat.mul({p_}n, Nat.add(21n, n)), Nat.mul({p_}n, {new}), {YN}, A.mul_le_mul_l({p_}n, Nat.add(21n, n), {new}, {sm}), more_yet(Nat.mul({p_}n, {new}), lefts(z), works(z))){few}), lw, {ff(nm)})')
            fc['ord']=ordN
            head=f'(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3}), +x: Nat, +y: Nat, +g: B.Sides, {PB}, +s: {SUM}, {COMMON}{EX})'
            o,_=emit(f'{b}_{how}',head,z2,'rest',fc,ff); out+=o
    else:
        ZZ='h_z(h)'; front=9
        out+=f"""def {b}_sale(+h: Here, +sd: Nat, +g: B.Sides) -> B.Work:
  B.Work{{board({bd(ZZ,f='g')}), z_done({ZZ}), h_rest(h), sd, False{{}}, False{{}}}}

def {b}_site(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{{plan(h_e(y)), e_k(h_e(y)), {i}n, Some{{{front}n}}, Game.West{{}}, M.Silicon{{}}}}

# What the outlet's belt handed to the outside is sold.
def {N}Sold(+h: Here, +n: Nat, +w: B.Work) -> Data:
  {sigma([('sd','Nat'),('g','B.Sides')],'M.Both({w == %s_sale(h, sd, g) : B.Work}, {Nat.add(sd, n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_%s(h_z(h))))) : Nat})'%(b,b))}

"""
        PL='plan(h_e(h))'; KK='e_k(h_e(h))'; WS=lambda g: f'{b}_sale(h, sd, {g})'
        DOOR=f'Mo.outs(3n, {PL}, Some{{{front}n}}, B.part_at({PL}, Some{{{front}n}}), Game.West{{}}, B.From{{{i}n, True{{}}, False{{}}, False{{}}, False{{}}, False{{}}}}, M.Silicon{{}})'
        GG=lambda w: f'{N}Sold(h, n, {w})'
        TOT=f'Nat.add(z_sold({ZZ}), Dr.many(s_due(z_{b}({ZZ}))))'
        PA=f'+h: Here, +n: Nat, +sd: Nat, +g: B.Sides, +q: {{Nat.add(sd, 1n+n) == {TOT} : Nat}}'
        out+=f"""def {b}_gone({PA}, +d: Mo.Door, i: Mo.In(d, {DOOR})) -> {GG(f'Mo.land(d, M.Silicon{{}}, {KK}, {WS("g")})')}:
  match i:
    case Inl{{e}}:
      %e : {GG(f'Mo.land(_, M.Silicon{{}}, {KK}, {WS("g")})')}
      (1n+sd, (g, ({{==}}, (%A.add_succ(sd, n) : {{_ == {TOT} : Nat}}
        q))))
    case Inr{{e}}:
      Empty.absurd({GG(f'Mo.land(d, M.Silicon{{}}, {KK}, {WS("g")})')}, e)

def {b}_flip({PA}, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, f: Turned({bd(ZZ,f='g')}, ds), i: Mo.In(d, {DOOR}), end: {{v == Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({WS('g')}, ds)) : B.Work}}) -> {GG('v')}:
  (+j1, eq) = f
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({WS('g')}, ds)), end) : {GG('_')}
  %Equal.sym(+List<B.Cell>, ds, board({bd(ZZ,f='j1')}), eq) : {GG(f"Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({WS('g')}, _))")}
  {b}_gone(h, n, sd, j1, q, d, i)

def {b}_landed({PA}, +v: B.Work, l: Mo.Landing({PL}, {KK}, M.Silicon{{}}, {DOOR}, {WS('g')}, v)) -> {GG('v')}:
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  {b}_flip(h, n, sd, g, q, v, ds, d, turned(e_t(h_e(h)), e_l(h_e(h)), {bd(ZZ,f='g')}, ds, fl), i, end)

def {b}_doors(+h: Here, +n: Nat, +w: B.Work, i: {N}Sold(h, n, w)) -> Mo.Valves(Dr.parts_of({b}_site(h)), B.cells_of(w)):
  (+sd, i1) = i
  (+g, i2) = i1
  (eq, u) = i2
  %Equal.sym(B.Work, w, {WS('g')}, eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  {VAL}

def {b}_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: {N}Sold(h, 1n+n, w), l: Dr.Passes({b}_site(h), w, v)) -> {GG('v')}:
  (+sd, i1) = i
  (+g, i2) = i1
  (eq, q) = i2
  {b}_landed(h, n, sd, g, q, v,
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{{}}, {DOOR}, _, v)
      l))

"""
        fc={x:ff(x) for x in FN}
        z2=zw(f='g',out=NEW,done=f'Con{{{i}n, z_done(z)}}',sold='sd',v='True{}')
        fc[b]=laneN; fc['ord']=ordN
        low2=f'side_low(Nat.is_lt(Dr.rear(d), 9n), e_o(e), e_u(e), e_sg(e), {GEAR("side")}, {GEAR("far")}, load, low, d, {RM}, row, lw, fit2, {{==}})'
        fc.update(outlet_after(T3,'rest',True,NEW,'fit2',low2,NONE4(T3,ff),ff))
        env=dict(m='Nat.add(p_made(z_a(z)), p_made(z_b(z)))',sd='z_sold(z)',s2='sd',w2='Dr.many(d)',w4='Dr.many(s_due(z_out(z)))')
        fc['kept']=f'kept_same(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), silicon({z2}), '+L(f'm+(w4+sd) <= m+(w2+s2)',[('sd+w4 <= s2+w2',f'is_same(Nat.add(sd, Dr.many(d)), Nat.add(z_sold(z), Dr.many(s_due({S}))), q)')],env)+f', {ff("kept")})'
        head=f'(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3}), +sd: Nat, +g: B.Sides, {PB}, +q: {{Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due({S}))) : Nat}}, {COMMON}, +fit2: T.Le(Dr.rear(d), {RM}))'
        o,_=emit(f'{b}_go',head,z2,'rest',fc,ff); out+=o
if __name__=='__main__': open('x.bend','w').write(out)
