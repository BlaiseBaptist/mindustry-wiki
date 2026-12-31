# Writes model/GateDusk.bend: the end of a tick. dusk_head.bend is its first part.
from lib import *
LIN=lambda g,h: L(g,h,{})
P='+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), n, z, Nil{})'
AR='f, x, hc, hs, ag, n, z, fa'
E='Da.env(f, x, hc, hs, ag)'
F=lambda k:'Th.facts_%s(%s, n, z, Nil{}, fa)'%(k,E)
O=lambda k:'Th.ord_%s(n, z, Nil{}, %s)'%(k,F('ord'))
D='dusk(x, z, hc, hs, ag)'
def law(n,ty,b,ex=''): return '\ndef %s(%s%s) -> %s:\n  %s\n'%(n,P,ex,ty,b)
o=f'''
def two_most(+x: Nat, +y: Nat, +k: Nat, +a: T.Le(x, k), +b: T.Le(y, k)) -> T.Le(Nat.add(x, y), Nat.mul(2n, k)):
  {LIN('x+y <= 2*(k)',[('x <= k','a'),('y <= k','b')])}

# The dials of the smelters in the order of the cells.
def counted(+t: M.Timing, +x: Da.Past, +z: Th.Z) -> Nat:
  T.paced(t, [Da.c_prog(Da.x_a(x)), Da.c_prog(Da.x_b(x))], [Th.p_prog(Th.z_a(z)), Th.p_prog(Th.z_b(z))])

def sum_up(+a: Nat, +b: Nat, +x: Nat, +y: Nat, +p: T.Le(a, x), +q: T.Le(b, y)) -> T.Le(Nat.add(a, b), Nat.add(x, Nat.add(y, 0n))):
  {LIN('a+b <= x+(y+0)',[('a <= x','p'),('b <= y','q')])}

def sum_down(+a: Nat, +b: Nat, +x: Nat, +y: Nat, +p: T.Le(x, a), +q: T.Le(y, b)) -> T.Le(Nat.add(x, Nat.add(y, 0n)), Nat.add(a, b)):
  {LIN('x+(y+0) <= a+b',[('x <= a','p'),('y <= b','q')])}

# si: the silicon in the print, m of it in smelters, b on the belt.
def kept_end(t: M.Timing, +h0: Nat, +w: Nat, +l: Nat, +m: Nat, +b: Nat, +so: Nat, +l2: T.Le(l, 78n), k: Th.Kept(t, h0, w, l, Nat.add(m, Nat.add(b, so))),
  x: St.OneOf({{Nat.add(Nat.mul(40n, so), Nat.sub(Nat.add(h0, w), Nat.mul(40n, so))) == Nat.add(h0, w) : Nat}}, M.Both({{Nat.sub(Nat.add(h0, w), Nat.mul(40n, so)) == 0n : Nat}}, T.Le(Nat.add(h0, w), Nat.mul(40n, so))))) ->
    Th.Kept(t, Nat.sub(Nat.add(h0, w), Nat.mul(40n, so)), 0n, l, Nat.add(m, Nat.add(b, 0n))):
  match t x:
    case M.Float{{}} y:
      Unit{{}}
    case M.Nominal{{}} Inl{{+e}}:
      {L('u+(0+l) <= 40*(m+(b+0))+78',[('40*(so)+u <= h0+w','A.le_of_eq(Nat.add(Nat.mul(40n, so), Nat.sub(Nat.add(h0, w), Nat.mul(40n, so))), Nat.add(h0, w), e)'),('h0+(w+l) <= 40*(m+(b+so))+78','k')],{'u':'Nat.sub(Nat.add(h0, w), Nat.mul(40n, so))'})}
    case M.Nominal{{}} Inr{{y}}:
      (e, le) = y
      %Equal.sym(Nat, Nat.sub(Nat.add(h0, w), Nat.mul(40n, so)), 0n, e) : T.Le(Nat.add(_, Nat.add(0n, l)), Nat.add(Nat.mul(40n, Nat.add(m, Nat.add(b, 0n))), 78n))
      A.le_trans(l, 78n, Nat.add(Nat.mul(40n, Nat.add(m, Nat.add(b, 0n))), 78n), l2, A.le_add_l(Nat.mul(40n, Nat.add(m, Nat.add(b, 0n))), 78n))

# ---- The outlet's belt ----

# It was visited, or it is empty.
def calm(v: Bool, +many: Nat, +nap: Nat, +past: Nat, +le: T.Le(past, M.ones(v)), +in: T.Le(1n, Nat.add(0n, Nat.add(past, Th.nods(nap)))), x: St.OneOf({{many == 0n : Nat}}, {{nap == 0n : Nat}})) -> St.OneOf({{v == True{{}} : Bool}}, {{many == 0n : Nat}}):
  match v x:
    case True{{}} y:
      Inl{{{{==}}}}
    case False{{}} Inl{{y}}:
      Inr{{y}}
    case False{{}} Inr{{+y}}:
      +i2 = {{(%y : T.Le(1n, Nat.add(past, Th.nods(_)))
        in) : T.Le(1n, Nat.add(past, 0n))}}
      Empty.absurd(St.OneOf({{False{{}} == True{{}} : Bool}}, {{many == 0n : Nat}}), A.false_true({LIN('1 <= 0',[('1 <= past+0','i2'),('past <= 0','le')])}))

def no_true(-G: Type, h: {{False{{}} == True{{}} : Bool}}) -> G:
  Empty.absurd(G, A.false_true(h))

def fit_end(v: Bool, +rear: Nat, +room: Nat, +h: T.Le(rear, room), x: St.OneOf({{v == True{{}} : Bool}}, {{rear == 0n : Nat}})) -> T.Le(rear, later_room(v, room)):
  match v x:
    case True{{}} y:
      h
    case False{{}} Inl{{y}}:
      no_true(T.Le(rear, A.pred(room)), y)
    case False{{}} Inr{{+y}}:
      %Equal.sym(Nat, rear, 0n, y) : T.Le(_, A.pred(room))
      A.zero_le(A.pred(room))

def calm_rear(+v: Bool, +d: Dr.Due, x: St.OneOf({{v == True{{}} : Bool}}, {{Dr.many(d) == 0n : Nat}})) -> St.OneOf({{v == True{{}} : Bool}}, {{Dr.rear(d) == 0n : Nat}}):
  match x:
    case Inl{{y}}:
      Inl{{y}}
    case Inr{{y}}:
      Inr{{Th.none_rear(d, y)}}

def low_end(v: Bool, +many: Nat, +room: Nat, -Free: Data, h: St.OneOf(M.Both(T.Le(1n, many), T.Le(9n, room)), Free), x: St.OneOf({{v == True{{}} : Bool}}, {{many == 0n : Nat}})) -> St.OneOf(M.Both(T.Le(1n, many), T.Le(9n, later_room(v, room))), Free):
  match v h x:
    case True{{}} y w:
      y
    case False{{}} Inr{{y}} w:
      Inr{{y}}
    case False{{}} Inl{{y}} Inl{{w}}:
      no_true(St.OneOf(M.Both(T.Le(1n, many), T.Le(9n, A.pred(room))), Free), w)
    case False{{}} Inl{{y}} Inr{{+w}}:
      no_true(St.OneOf(M.Both(T.Le(1n, many), T.Le(9n, A.pred(room))), Free), (%w : T.Le(1n, _)
        M.fst(T.Le(1n, many), T.Le(9n, room), y)))

# A smelter with silicon has long to wait only if the belt has.
def wait_most(fire: Bool, +made: Nat, +v: Bool, +lag: Nat, +room: Nat, x: Th.Wait(fire, True{{}}, made, v, lag, room)) -> St.OneOf({{made == 0n : Nat}}, T.Le(9n, Nat.add(room, Nat.add(M.ones(v), lag)))):
  match fire x:
    case True{{}} Inl{{y}}:
      Inl{{y}}
    case True{{}} Inr{{y}}:
      Inr{{{LIN('9 <= r+(o+lag)',[('9 <= r+o','y')]).replace('[r, o, lag]','[room, M.ones(v), lag]')}}}
    case False{{}} y:
      y

def none_wait(+made: Nat, +lag: Nat, +l5: T.Le(lag, 5n), x: St.OneOf({{made == 0n : Nat}}, T.Le(9n, Nat.add(0n, Nat.add(0n, lag))))) -> T.Le(made, 0n):
  match x:
    case Inl{{y}}:
      A.le_of_eq(made, 0n, y)
    case Inr{{y}}:
      no_true(T.Le(made, 0n), A.le_trans(9n, lag, 5n, y, l5))

def pot_none(+a: Nat, +b: Nat, +s: Nat, +x: T.Le(a, 0n), +y: T.Le(b, 0n)) -> T.Le(Nat.add(0n, Nat.add(Nat.mul(40n, a), Nat.mul(80n, b))), s):
  %Equal.sym(Nat, a, 0n, A.le_zero(a, x)) : T.Le(Nat.add(0n, Nat.add(Nat.mul(40n, _), Nat.mul(80n, b))), s)
  %Equal.sym(Nat, b, 0n, A.le_zero(b, y)) : T.Le(Nat.add(0n, Nat.add(0n, Nat.mul(80n, _))), s)
  A.zero_le(s)
'''
SPA='Nat.add(Nat.add(Nat.add(la, sa), Nat.mul(2n, Nat.add(lb, sb))), 24n)'; HE='Nat.add(Nat.mul(40n, a), Nat.mul(80n, b))'
WA=lambda q:f'St.OneOf({{{q} == 0n : Nat}}, T.Le(9n, Nat.add(room, Nat.add(M.ones(v), lag))))'
o+=f'''
def pot_true(+r: Nat, +h: Nat, +la: Nat, +lb: Nat, +sa: Nat, +sb: Nat, +p: T.Le(Nat.add(Nat.mul(3n, r), Nat.add(h, 3n)), {SPA}), +a1: T.Le(sa, 1n), +b1: T.Le(sb, 1n)) -> T.Le(Nat.add(Nat.mul(3n, r), h), Nat.add(Nat.add(la, Nat.mul(2n, lb)), 24n)):
  {LIN('3*(r)+h <= (la+2*(lb))+24',[('3*(r)+(h+3) <= ((la+sa)+2*(lb+sb))+24','p'),('sa <= 1','a1'),('sb <= 1','b1')])}

def pot_false(+r: Nat, +h: Nat, +la: Nat, +lb: Nat, +sa: Nat, +sb: Nat, +p: T.Le(Nat.add(Nat.mul(3n, 1n+r), Nat.add(h, 0n)), {SPA}), +a1: T.Le(sa, 1n), +b1: T.Le(sb, 1n)) -> T.Le(Nat.add(Nat.mul(3n, r), h), Nat.add(Nat.add(la, Nat.mul(2n, lb)), 24n)):
  {LIN('3*(r)+h <= (la+2*(lb))+24',[('3*(1+r)+(h+0) <= ((la+sa)+2*(lb+sb))+24','p'),('sa <= 1','a1'),('sb <= 1','b1')])}

def pot_end(v: Bool, room: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +sa: Nat, +sb: Nat, +lag: Nat, +l5: T.Le(lag, 5n), +p: T.Le(Nat.add(Nat.mul(3n, room), Nat.add({HE}, Nat.mul(3n, M.ones(v)))), {SPA}), +a1: T.Le(sa, 1n), +b1: T.Le(sb, 1n),
  +wa: {WA('a')}, +wb: {WA('b')}) -> T.Le(Nat.add(Nat.mul(3n, later_room(v, room)), {HE}), Nat.add(Nat.add(la, Nat.mul(2n, lb)), 24n)):
  match v room:
    case True{{}} +r:
      pot_true(r, {HE}, la, lb, sa, sb, p, a1, b1)
    case False{{}} 0n:
      pot_none(a, b, Nat.add(Nat.add(la, Nat.mul(2n, lb)), 24n), none_wait(a, lag, l5, wa), none_wait(b, lag, l5, wb))
    case False{{}} 1n++r:
      pot_false(r, {HE}, la, lb, sa, sb, p, a1, b1)

def room_less(v: Bool, room: Nat) -> T.Le(Nat.add(room, M.ones(v)), Nat.add(later_room(v, room), 1n)):
  match v room:
    case True{{}} +r:
      A.le_refl(Nat.add(r, 1n))
    case False{{}} 0n:
      {{==}}
    case False{{}} 1n++r:
      {LIN('(1+r)+0 <= r+1',[])}

def wait_end(+c: Nat, fire: Bool, +isf: {{Nat.is_eq(B.rem5(B.later(c)), 0n) == fire : Bool}}, +made: Nat, +v: Bool, +room: Nat, x: Th.Wait(fire, True{{}}, made, v, 1n+B.rem5(c), room), nx: St.OneOf({{B.rem5(B.later(c)) == 0n : Nat}}, {{B.rem5(B.later(c)) == 1n+B.rem5(c) : Nat}})) ->
    St.OneOf({{made == 0n : Nat}}, T.Le(9n, Nat.add(later_room(v, room), 1n+B.rem5(B.later(c))))):
  match fire x nx:
    case True{{}} Inl{{y}} w:
      Inl{{y}}
    case True{{}} Inr{{y}} w:
      Inr{{{L('9 <= n+(1+k)',[('9 <= r+o','y'),('r+o <= n+1','room_less(v, room)')],{'n':'later_room(v, room)','k':'B.rem5(B.later(c))','r':'room','o':'M.ones(v)'})}}}
    case False{{}} Inl{{y}} w:
      Inl{{y}}
    case False{{}} Inr{{y}} Inl{{+w}}:
      Empty.absurd(St.OneOf({{made == 0n : Nat}}, T.Le(9n, Nat.add(later_room(v, room), 1n+B.rem5(B.later(c))))), A.true_false((%w : {{Nat.is_eq(_, 0n) == False{{}} : Bool}}
        isf)))
    case False{{}} Inr{{y}} Inr{{+w}}:
      Inr{{{L('9 <= n+(1+k)',[('9 <= r+(o+(1+l))','y'),('r+o <= n+1','room_less(v, room)'),('1+l <= k','A.le_of_eq(1n+B.rem5(c), B.rem5(B.later(c)), Equal.sym(Nat, B.rem5(B.later(c)), 1n+B.rem5(c), w))')],{'n':'later_room(v, room)','k':'B.rem5(B.later(c))','r':'room','o':'M.ones(v)','l':'B.rem5(c)'})}}}

# ---- The sand's belt ----

def aged_end(+owed: Nat, +hs: Nat, +ag: Nat, +y0: U32, +s: Th.Strip, +p: Th.Pot, +a18: T.Le(ag, 18n), +paid: T.Le(Nat.mul(ag, owed), hs), x: Th.Age(y0, Da.ladder(1n+ag), s, 0n), se: Th.Seal(p, s)) ->
    St.OneOf(M.Both({{Dr.many(Th.s_due(s)) == 0n : Nat}}, T.Le(Nat.add(Th.p_sand(p), Th.p_made(p)), 0n)), M.Both(T.Le(1n+ag, 19n), M.Both(Gb.Young(Da.ladder(1n+ag), Th.s_load(s)), T.Le(Nat.mul(1n+ag, owed), Nat.add(hs, owed))))):
  match x se:
    case Inl{{y}} Inl{{w}}:
      Inl{{(y, w)}}
    case Inl{{+y}} Inr{{w}}:
      (+u, no) = w
      no_true(@G@, (%y : T.Le(1n, _)
        u))
    case Inr{{Inl{{y}}}} w:
      (g, e) = y
      Inr{{(a18, (g, {LIN('owed+q <= hs+owed',[('q <= hs','paid')]).replace('[owed, q, hs]','[owed, Nat.mul(ag, owed), hs]')}))}}
    case Inr{{Inr{{y}}}} w:
      (g, e) = y
      no_true(@G@, e)

# ---- After the last update ----

def len_rev(xs: +List<Nat>, +ys: +List<Nat>) -> {{M.len(List.reverse.go(&2, Nat, xs, ys)) == Nat.add(M.len(xs), M.len(ys)) : Nat}}:
  match xs:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +r}}:
      Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, r, x <> ys)), Nat.add(M.len(r), 1n+M.len(ys)), 1n+Nat.add(M.len(r), M.len(ys)), len_rev(r, x <> ys), A.add_succ(M.len(r), M.len(ys)))

def tally_rev(+xs: +List<Nat>, +k: Nat) -> {{Or.tally(List.reverse.go(&2, Nat, xs, Nil{{}}), k) == Or.tally(xs, k) : Nat}}:
  Equal.trans(Nat, Or.tally(List.reverse.go(&2, Nat, xs, Nil{{}}), k), Nat.add(Or.tally(xs, k), 0n), Or.tally(xs, k), Or.count_reverse(xs, Nil{{}}, k), A.add_zero(Or.tally(xs, k)))

def once_rev(+xs: +List<Nat>, +k: Nat, +seen: Bool, +d: {{Or.tally(xs, k) == M.ones(seen) : Nat}}, +s: {{seen == True{{}} : Bool}}) -> {{Or.tally(List.reverse.go(&2, Nat, xs, Nil{{}}), k) == 1n : Nat}}:
  Equal.trans(Nat, Or.tally(List.reverse.go(&2, Nat, xs, Nil{{}}), k), Or.tally(xs, k), 1n, tally_rev(xs, k), Equal.trans(Nat, Or.tally(xs, k), M.ones(seen), 1n, d, Equal.cong(Bool, Nat, b => M.ones(b), seen, True{{}}, s)))

def in_rev(+xs: +List<Nat>, +k: Nat, +nod: Nat, +h: T.Le(1n, Nat.add(0n, Nat.add(Or.tally(xs, k), nod))), +u: T.Le(Nat.add(0n, Nat.add(Or.tally(xs, k), nod)), 1n)) -> {{Nat.add(Or.tally(List.reverse.go(&2, Nat, xs, Nil{{}}), k), nod) == 1n : Nat}}:
  %Equal.sym(Nat, Or.tally(List.reverse.go(&2, Nat, xs, Nil{{}}), k), Or.tally(xs, k), tally_rev(xs, k)) : {{Nat.add(_, nod) == 1n : Nat}}
  A.le_antisym(Nat.add(Or.tally(xs, k), nod), 1n, u, h)

def short_rev(+xs: +List<Nat>, +doz: Nat, +h: T.Le(Nat.add(0n, Nat.add(M.len(xs), doz)), 8n)) -> T.Le(Nat.add(M.len(List.reverse.go(&2, Nat, xs, Nil{{}})), doz), 8n):
  %Equal.sym(Nat, M.len(List.reverse.go(&2, Nat, xs, Nil{{}})), Nat.add(M.len(xs), 0n), len_rev(xs, Nil{{}})) : T.Le(Nat.add(_, doz), 8n)
  %Equal.sym(Nat, Nat.add(M.len(xs), 0n), M.len(xs), A.add_zero(M.len(xs))) : T.Le(Nat.add(_, doz), 8n)
  h

def ready_end(+t: M.Timing, +p0: U32, +p: Th.Pot, +k: Th.PotOk(t, p0, p)) -> Da.Ready(t, cup(p)):
  (Th.potok_coal(t, p0, p, k), (Th.potok_sand(t, p0, p, k), Th.potok_craft(t, p0, p, k)))

def Drawn(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Th.Strip) -> Data:
  M.Both(St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, d, Dr.rear(Th.s_due(s))), {{Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}})

def drawn_end(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Th.Strip, x: Th.Drawing(e, p, full, a, h, y, d, s, 0n)) -> Drawn(e, p, full, a, h, y, d, s):
  match x:
    case Inl{{y0}}:
      y0
    case Inr{{y0}}:
      (g, w) = y0
      no_true(Drawn(e, p, full, a, h, y, d, s), w)

def going_of(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Th.Strip, x: Drawn(e, p, full, a, h, y, d, s)) -> St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, d, Dr.rear(Th.s_due(s))):
  (a0, b0) = x
  a0

def low_of(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Th.Strip, x: Drawn(e, p, full, a, h, y, d, s)) -> {{Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}}:
  (a0, b0) = x
  b0

def credit_most(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, x: St.Going(m, owed, q, p, full, a, h, y, d, e)) -> T.Le(h, Nat.mul(5n, q)):
  (b, op) = x
  (h5, flow) = b
  h5
'''
o=o.replace('@G@','St.OneOf(M.Both({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(Nat.add(Th.p_sand(p), Th.p_made(p)), 0n)), M.Both(T.Le(1n+ag, 19n), M.Both(Gb.Young(Da.ladder(1n+ag), Th.s_load(s)), T.Le(Nat.mul(1n+ag, owed), Nat.add(hs, owed)))))')
for q in 'ab': o+=law('end_seen_'+q,'{Th.p_seen(Th.z_%s(z)) == True{} : Bool}'%q,'seen_of(Th.p_seen(Th.z_%s(z)), %s)'%(q,O('q'+q)))
seen=lambda q:'end_seen_%s(%s)'%(q,AR)
LAG='1n+B.rem5(Da.x_clock(x))'; FI='B.fire_of(Da.tick(x))'; RO='Th.s_room(Th.z_out(z))'
for q in 'ab':
    w=lambda b,q=q:f'Th.Wait({FI}, {b}, Th.p_made(Th.z_{q}(z)), Th.z_v(z), {LAG}, {RO})'
    o+=law('end_time_'+q,w('True{}'),f'%{seen(q)} : {w("_")}\n  {F("t"+q)}')
    o+=law('end_shift_'+q,'Th.Shift(Da.f_t(f), True{}, Th.p_did(Th.z_%s(z)), Da.c_prog(Da.x_%s(x)), Th.p_prog(Th.z_%s(z)))'%(q,q,q),
     '%%%s : Th.Shift(Da.f_t(f), _, Th.p_did(Th.z_%s(z)), Da.c_prog(Da.x_%s(x)), Th.p_prog(Th.z_%s(z)))\n  Th.potok_shift(Da.f_t(f), Da.c_prog(Da.x_%s(x)), Th.z_%s(z), %s)'%(seen(q),q,q,q,q,q,F(q)))
did=lambda q:'did_most(Da.f_t(f), True{}, Th.p_did(Th.z_%s(z)), Da.c_prog(Da.x_%s(x)), Th.p_prog(Th.z_%s(z)), end_shift_%s(%s))'%(q,q,q,q,AR)
o+=law('end_few','T.Le(Th.works(z), 2n)','two_most(Th.p_did(Th.z_a(z)), Th.p_did(Th.z_b(z)), 1n, %s, %s)'%(did('a'),did('b')))
lf=lambda q:'left_most(Da.f_t(f), Th.p_left(Th.z_%s(z)), Th.p_prog(Th.z_%s(z)), Th.potok_craft(Da.f_t(f), Da.c_prog(Da.x_%s(x)), Th.z_%s(z), %s))'%(q,q,q,q,F(q))
o+=law('end_lefts','T.Le(Th.lefts(z), 78n)','two_most(Th.p_left(Th.z_a(z)), Th.p_left(Th.z_b(z)), 39n, %s, %s)'%(lf('a'),lf('b')))
def rest(n,p,full,hh,d): return f'St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), {p}n), {p}n, {full}n, {hh}, Th.{n}_x(z), {d}n, Dr.rear(Th.s_due(Th.z_{n}(z))))'
def line(n,full,hh,g): return f'St.Line(Da.f_m(f), Da.f_owed(f), {full}n, Nat.add(Nat.mul(Da.f_m(f), Th.{n}_x(Da.dawn(x))), Da.x_g{g}(x)), {hh}, Th.{n}_x(z), Th.works(z))'
for n,p,full,ac,hh,g,d in (('coal','40','798','e_ac','hc','c',7),('sand','20','458','e_as_','hs','s',17)):
    a='Th.%s(%s)'%(ac,E); y='Nat.add(Th.%s_x(z), Th.works(z))'%n
    phi=f'Nat.add(Nat.mul(Da.f_m(f), Th.{n}_x(Da.dawn(x))), Da.x_g{g}(x))'
    ag=f'{E}, {p}n, {full}n, {a}, {hh}, {y}, {d}n, Th.z_{n}(z)'
    o+=law('end_drawn_'+n,f'Drawn({ag})',f'drawn_end({ag}, {F("ci" if n=="coal" else "si")})')
    go=f'going_of({ag}, end_drawn_{n}({AR}))'
    o+=law('end_both_'+n,rest(n,p,full,hh,d)+' & '+line(n,full,hh,g),f'St.line_ends(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), {p}n), {p}n, {full}n, {phi}, {hh}, {y}, {d}n, Dr.rear(Th.s_due(Th.z_{n}(z))), Th.{n}_x(z), Th.works(z), Da.firm_one(f, fm), end_few({AR}), A.le_refl({y}), {go})',', +fm: Da.Firm(f)')
    o+=law('end_low_'+n,f'{{Th.s_low(Th.z_{n}(z)) == Dr.lowest(Th.s_load(Th.z_{n}(z))) : U32}}',f'low_of({ag}, end_drawn_{n}({AR}))')
    o+=law('end_most_'+n,f'T.Le({hh}, Nat.mul(5n, Nat.mul(Da.f_m(f), {p}n)))',f'credit_most(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), {p}n), {p}n, {full}n, {phi}, {hh}, {y}, {d}n, Dr.rear(Th.s_due(Th.z_{n}(z))), {go})')
o+='''
def pair_a(-A: Type, -B: Type, p: A & B) -> A:
  (a, b) = p
  a

def pair_b(-A: Type, -B: Type, p: A & B) -> B:
  (a, b) = p
  b
'''
HELD='Nat.add(Nat.mul(40n, Th.p_made(Th.z_a(z))), Nat.mul(80n, Th.p_made(Th.z_b(z))))'
SPARE='Nat.add(Nat.add(Th.p_left(Th.z_a(z)), M.ones(Th.p_seen(Th.z_a(z)))), Nat.mul(2n, Nat.add(Th.p_left(Th.z_b(z)), M.ones(Th.p_seen(Th.z_b(z))))))'
OL=lambda k:f'Th.outlet_{k}(Th.z_out(z), Th.z_v(z), {HELD}, {SPARE}, 0n, Or.tally(Th.z_done(z), 4n), {F("o4")})'
DU='Th.s_due(Th.z_out(z))'
o+=law('end_calm',f'St.OneOf({{Th.z_v(z) == True{{}} : Bool}}, {{Dr.many({DU}) == 0n : Nat}})',f'calm(Th.z_v(z), Dr.many({DU}), Th.s_nap(Th.z_out(z)), Or.tally(Th.z_done(z), 4n), {OL("past")}, {O("in_out")}, Th.lane_nap(Da.f_o(f), Da.f_u(f), 12n, 28n, M.Silicon{{}}, Th.z_out(z), {F("out")}))')
CA=f'end_calm({AR})'
o+=law('end_fit',f'T.Le(Dr.rear({DU}), later_room(Th.z_v(z), {RO}))',f'fit_end(Th.z_v(z), Dr.rear({DU}), {RO}, {OL("fit")}, calm_rear(Th.z_v(z), {DU}, {CA}))')
FREE='{M.open(Th.s_low(Th.z_out(z)), True{}) == True{} : Bool}'
o+=law('end_lo',f'St.OneOf(M.Both(T.Le(1n, Dr.many({DU})), T.Le(9n, later_room(Th.z_v(z), {RO}))), {FREE})',f'low_end(Th.z_v(z), Dr.many({DU}), {RO}, {FREE}, {OL("low")}, {CA})')
wm=lambda q:f'wait_most({FI}, Th.p_made(Th.z_{q}(z)), Th.z_v(z), {LAG}, {RO}, end_time_{q}({AR}))'
on1=lambda q:f'ones_most(Th.p_seen(Th.z_{q}(z)))'
o+=law('end_pot',f'T.Le(Nat.add(Nat.mul(3n, later_room(Th.z_v(z), {RO})), {HELD}), Nat.add(Nat.add(Th.p_left(Th.z_a(z)), Nat.mul(2n, Th.p_left(Th.z_b(z)))), 24n))',
 f'pot_end(Th.z_v(z), {RO}, Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z)), Th.p_left(Th.z_a(z)), Th.p_left(Th.z_b(z)), M.ones(Th.p_seen(Th.z_a(z))), M.ones(Th.p_seen(Th.z_b(z))), {LAG}, Da.rem_most(Da.x_clock(x)), {OL("pot")}, {on1("a")}, {on1("b")},\n    {wm("a")},\n    {wm("b")})')
for q in 'ab':
    o+=law('end_wait_'+q,f'St.OneOf({{Th.p_made(Th.z_{q}(z)) == 0n : Nat}}, T.Le(9n, Nat.add(later_room(Th.z_v(z), {RO}), 1n+B.rem5(B.later(Da.x_clock(x))))))',f'wait_end(Da.x_clock(x), {FI}, {{==}}, Th.p_made(Th.z_{q}(z)), Th.z_v(z), {RO}, end_time_{q}({AR}), later_next(Da.x_clock(x)))')
o+=law('end_age',f'Da.Aged(f, {D})',f'aged_end(Da.f_owed(f), hs, ag, Da.ladder(ag), Th.z_sand(z), Th.z_a(z), a18, paid, {F("age")}, {F("seal")})',', +a18: T.Le(ag, 18n), +paid: T.Le(Nat.mul(ag, Da.f_owed(f)), hs)')
on=lambda q,k,d:'once_rev(Th.z_done(z), %sn, Th.p_seen(Th.z_%s(z)), %s, %s)'%(k,q,O(d),seen(q))
inn=lambda n,k:'in_rev(Th.z_done(z), %sn, Th.nods(Th.s_nap(Th.z_%s(z))), %s, %s)'%(k,n,O('in_'+n),O('up_'+n))
o+=law('end_list','Da.Listed(%s)'%D,tup([on('a','0','da'),on('b','1','db'),inn('coal','6'),inn('sand','2'),inn('out','4'),'Or.all_reverse(~Th.known, Th.z_done(z), Nil{}, %s, Unit{})'%O('done'),'short_rev(Th.z_done(z), Th.dozing(z), %s)'%O('len')]))
sub='sub_covers(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z)), Nat.is_le(Nat.mul(40n, Th.z_sold(z)), Nat.add(Da.x_h0(x), Th.works(z))), {==})'
o+=law('end_kept','Th.Kept(Da.f_t(f), Da.x_h0(%s), 0n, Th.lefts(z), Th.silicon(Da.dawn(%s)))'%(D,D),
 'kept_end(Da.f_t(f), Da.x_h0(x), Th.works(z), Th.lefts(z), Nat.add(Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z))), Dr.many(Th.s_due(Th.z_out(z))), Th.z_sold(z), end_lefts(%s), %s,\n    %s)'%(AR,F('kept'),sub))
rd=lambda q:'ready_end(Da.f_t(f), Da.c_prog(Da.x_%s(x)), Th.z_%s(z), %s)'%(q,q,F(q))
RC,LC=rest('coal','40','798','hc',7),line('coal','798','hc','c'); RS,LS=rest('sand','20','458','hs',17),line('sand','458','hs','s')
seq=[rd('a'),rd('b'),F('coal'),F('sand'),F('out'),'pair_a(%s, %s, end_both_coal(%s, fm))'%(RC,LC,AR),'end_low_coal(%s)'%AR,'pair_a(%s, %s, end_both_sand(%s, fm))'%(RS,LS,AR),'end_low_sand(%s)'%AR,F('gc'),F('gs'),'Inl{{==}}',f'end_age({AR}, a18, paid)',f'end_fit({AR})',f'end_lo({AR})',f'end_pot({AR})',f'end_wait_a({AR})',f'end_wait_b({AR})','end_kept(%s)'%AR,'end_list(%s)'%AR]
o+='\n# The print is ready for the next tick.'+law('dusk_dawn','Da.Dawn(f, %s)'%D,tup(seq),', +fm: Da.Firm(f), +a18: T.Le(ag, 18n), +paid: T.Le(Nat.mul(ag, Da.f_owed(f)), hs)')
o+='''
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
def line_coal(@P@, +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Line(coal_on(f, x), coal_on(f, @D@), Da.f_owed(f), Nat.mul(Da.f_m(f), w), coal_top(f)):
  line_more(coal_on(f, x), Da.f_owed(f), coal_on(f, @D@), Nat.mul(Da.f_m(f), Th.works(z)), Nat.mul(Da.f_m(f), w), coal_top(f), A.mul_le_mul_l(Da.f_m(f), Th.works(z), w, le), pair_b(@RC@, @LC@, end_both_coal(@AR@, fm)))

def line_sand(@P@, +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Line(sand_on(f, x), sand_on(f, @D@), Da.f_owed(f), Nat.mul(Da.f_m(f), w), sand_top(f)):
  line_more(sand_on(f, x), Da.f_owed(f), sand_on(f, @D@), Nat.mul(Da.f_m(f), Th.works(z)), Nat.mul(Da.f_m(f), w), sand_top(f), A.mul_le_mul_l(Da.f_m(f), Th.works(z), w, le), pair_b(@RS@, @LS@, end_both_sand(@AR@, fm)))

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
      no_true(T.Le(owed, Nat.mul(2n, m)), @TF@)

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

def stall_end(@P@) -> Th.Stall(2n, Th.works(z), Th.coal_x(z), Th.sand_x(z)):
  %@SA@ : Th.Stall(Nat.add(M.ones(_), 1n), Th.works(z), Th.coal_x(z), Th.sand_x(z))
  %@SB@ : Th.Stall(Nat.add(M.ones(Th.p_seen(Th.z_a(z))), M.ones(_)), Th.works(z), Th.coal_x(z), Th.sand_x(z))
  @ST@

def reason_end(@P@, +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Reason(Da.f_owed(f), Nat.mul(Da.f_m(f), w), coal_on(f, @D@), coal_top(f), sand_on(f, @D@), sand_top(f)):
  reason_go(Da.f_m(f), Da.f_owed(f), Th.works(z), w, Th.coal_x(z), Th.sand_x(z), hc, hs, le, two_fit(Da.f_m(f), Da.f_owed(f), Da.firm_four(f, fm), A.le_or_gt(Da.f_owed(f), Nat.mul(2n, Da.f_m(f)))), end_most_coal(@AR@), end_most_sand(@AR@), stall_end(@AR@))

# The dials.
def work_shown(@P@) -> T.Le(Th.works(z), counted(Da.f_t(f), x, z)):
  sum_up(@ABC@, @SHOWS@)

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

def work_nom(@PN@) -> T.Le(counted(Da.f_t(f), x, z), Th.works(z)):
  @NOM@

def work_paid(+x: Da.Past, +z: Th.Z, +hc: Nat, +hs: Nat, +ag: Nat) -> T.Le(Nat.add(Th.works(z), Da.x_h0(x)), Nat.add(Nat.mul(40n, Th.z_sold(z)), Da.x_h0(@D@))):
  %A.add_comm(Da.x_h0(x), Th.works(z)) : T.Le(_, Nat.add(Nat.mul(40n, Th.z_sold(z)), Da.x_h0(@D@)))
  paid(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z)), @SUB@)
'''.replace('@TF@',LIN('1 <= 0',[('1+2*(m) <= owed','A.succ_le_of_lt(Nat.mul(2n, m), owed, y)'),('3*(owed) <= 4*(m)','four')]))
eq=lambda q:'U32.is_eq(Th.p_prog(Th.z_%s(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_%s(x))))'%(q,q)
ABC=', '.join('Th.p_did(Th.z_%s(z))'%q for q in 'ab')+', '+', '.join('M.ones(%s)'%eq(q) for q in 'ab')
SH=', '.join('shows(Da.f_t(f), Th.p_did(Th.z_%s(z)), Da.c_prog(Da.x_%s(x)), Th.p_prog(Th.z_%s(z)), end_shift_%s(%s))'%(q,q,q,q,AR) for q in 'ab')
NM='sum_down(%s, %s)'%(ABC,', '.join('shows_by(Da.f_t(f), Th.p_did(Th.z_%s(z)), Da.c_prog(Da.x_%s(x)), Th.p_prog(Th.z_%s(z)), Da.c_left(Da.x_%s(x)), nom, Da.ready_craft(Da.f_t(f), Da.x_%s(x), Da.dawn_%s(f, x, dn)), end_shift_%s(%s))'%(q,q,q,q,q,q,q,AR) for q in 'ab'))
PN=P+', +dn: Da.Dawn(f, x), +nom: {M.Nominal{} == Da.f_t(f) : M.Timing}'
for a,b in [('@P@',P),('@D@',D),('@AR@',AR),('@RC@',RC),('@LC@',LC),('@RS@',RS),('@LS@',LS),('@SA@',seen('a')),('@SB@',seen('b')),('@ST@',F('stall')),('@ABC@',ABC),('@SHOWS@',SH),('@NOM@',NM),('@PN@',PN),('@SUB@',sub)]: o=o.replace(a,b)
open('../../../model/GateDusk.bend','w').write(open('dusk_head.bend').read().rstrip()+'\n'+o)
