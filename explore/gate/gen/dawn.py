# Writes model/GateDawn.bend: the print between two ticks, and how the feeds lead from
# there to what GateRuns.loop_is starts with.
from lib import *
LIN=lambda g,h: L(g,h,{})
out='''import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./GateBelt.bend as Gb
import ./GateDoor.bend as Gd
import ./GateIn.bend as In
import ./GateRuns.bend as Th
import ./GateStock.bend as St
import ./Machine.bend as M
import ./Order.bend as Or
import ./Timing.bend as T

# The 4x3 print between two ticks, and how the feeds lead from there to what
# GateRuns.loop_is starts with. explore/gate/gen/dawn.py writes this file.

# ---- The state ----

# How far an item of the slow belt may be from its start after a ticks: a steps of
# 18790482 and what rounding adds.
def ladder(a: Nat) -> U32:
  match a:
'''
for i in range(20): out+=f"    case {i}n:\n      {i*18790514}\n"
out+=f"    case 20n+b:\n      {20*18790514}\n\n"
N='Nat'; S='Th.Strip'
out+=rec('Cup','c_',[('coal',N),('sand',N),('made',N),('prog','U32'),('turn',N),('left',N)]).replace('type Cup','# A smelter between two ticks.\ntype Cup')
out+='''def pot(+c: Cup) -> Th.Pot:
  Th.Pot{c_coal(c), c_sand(c), c_made(c), c_prog(c), c_turn(c), c_left(c), False{}, 0n}

'''
out+=rec('Fix','f_',[('t','M.Timing'),('l','B.Luck'),('m',N),('owed',N),('o','U32'),('g','U32'),('v',N),('u',N),('sg','U32'),('md','U32'),('gg','U32'),('qq','U32'),('pp','U32')]).replace('type Fix','# What never changes: see GateRuns.Env.\ntype Fix')
out+=rec('Past','x_',[('a','Cup'),('b','Cup'),('f','B.Sides'),('coal',S),('sand',S),('out',S),('n7',N),('n8',N),('todo','+List<Nat>'),('gc',N),('gs',N),('h0',N),('clock',N),('warm','Bool'),('age',N)]).replace('type Past','# gc, gs: the credit of the two lines, h0: the work done and not yet sold, todo: the update\n# list, age: how long ago an item came onto the belt with the sand.\ntype Past')
out+='''# The print as the next tick finds it.
def dawn(+x: Past) -> Th.Z:
  Th.Z{pot(x_a(x)), pot(x_b(x)), x_f(x), x_coal(x), x_sand(x), x_out(x), x_n7(x), x_n8(x), Nil{}, 0n, False{}}

def tick(+x: Past) -> B.Tick:
  B.tick_of(B.later(x_clock(x)), x_warm(x))

# hc, hs: the credit after the feeds of the tick. ag: the age after them.
def env(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +ag: Nat) -> Th.Env:
  Th.Env{f_t(f), f_l(f), tick(x), f_m(f), f_owed(f), Nat.add(Nat.mul(f_m(f), Th.coal_x(dawn(x))), x_gc(x)), hc, Nat.add(Nat.mul(f_m(f), Th.sand_x(dawn(x))), x_gs(x)), hs, x_h0(x),
    c_prog(x_a(x)), c_prog(x_b(x)), f_o(f), f_g(f), f_v(f), f_u(f), 1n+B.rem5(x_clock(x)), f_sg(f), f_md(f), f_gg(f), f_qq(f), f_pp(f), ladder(ag), ladder(1n+ag)}

# The print before a feed.
def dock(+f: Fix, +x: Past) -> In.Dock:
  In.Dock{env(f, x, 0n, 0n, 0n), dawn(x), x_todo(x)}

'''
out+=bundle('Ready','+t: M.Timing, +c: Cup','t, c',[('coal','T.Le(c_coal(c), 10n)'),('sand','T.Le(c_sand(c), 10n)'),('craft','Cr.Craft(t, c_left(c), c_prog(c))')],'# A smelter in order.\n')
lst=[(f'has{i}',f'{{Or.tally(x_todo(x), {i}n) == 1n : Nat}}') for i in (0,1)]
for i,n in ((6,'coal'),(2,'sand'),(4,'out')): lst.append(('in_'+n,f'{{Nat.add(Or.tally(x_todo(x), {i}n), Th.nods(Th.s_nap(x_{n}(x)))) == 1n : Nat}}'))
lst+=[('known','Or.All(~Th.known, x_todo(x))'),('len','T.Le(Nat.add(M.len(x_todo(x)), Th.dozing(dawn(x))), 8n)')]
out+=bundle('Listed','+x: Past','x',lst,'# Every smelter is on the update list once, and a belt is either on it once or asleep.\n')
LANE=lambda n,it,v,c,j,s:f'Th.Lane(f_o(f), f_{v}(f), {c}n, {j}n, M.{it}{{}}, {s})'
AP=lambda s:f'Gb.Apart(f_gg(f), f_qq(f), f_pp(f), Th.s_load({s}))'
WT=lambda q:f'St.OneOf({{c_made(x_{q}(x)) == 0n : Nat}}, T.Le(9n, Nat.add(Th.s_room(x_out(x)), 1n+B.rem5(x_clock(x)))))'
HELD='Nat.add(Nat.mul(40n, c_made(x_a(x))), Nat.mul(80n, c_made(x_b(x))))'
out+='''# The sand's belt is empty and smelter 0 has nothing for it, or an item came not long ago.
def Aged(+f: Fix, +x: Past) -> Data:
  St.OneOf(M.Both({Dr.many(Th.s_due(x_sand(x))) == 0n : Nat}, T.Le(Nat.add(c_sand(x_a(x)), c_made(x_a(x))), 0n)),
    M.Both(T.Le(x_age(x), 19n), M.Both(Gb.Young(ladder(x_age(x)), Th.s_load(x_sand(x))), T.Le(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f))))))

'''
DAWN=[('a','Ready(f_t(f), x_a(x))'),('b','Ready(f_t(f), x_b(x))'),
 ('coal',LANE('coal','Coal','v',5,12,'x_coal(x)')),('sand',LANE('sand','Sand','u',12,28,'x_sand(x)')),('out',LANE('out','Silicon','u',12,28,'x_out(x)')),
 ('rc','St.Rest(f_owed(f), Nat.mul(f_m(f), 40n), 40n, 798n, x_gc(x), Th.coal_x(dawn(x)), 7n, Dr.rear(Th.s_due(x_coal(x))))'),
 ('lc','{Th.s_low(x_coal(x)) == Dr.lowest(Th.s_load(x_coal(x))) : U32}'),
 ('rs','St.Rest(f_owed(f), Nat.mul(f_m(f), 20n), 20n, 458n, x_gs(x), Th.sand_x(dawn(x)), 17n, Dr.rear(Th.s_due(x_sand(x))))'),
 ('ls','{Th.s_low(x_sand(x)) == Dr.lowest(Th.s_load(x_sand(x))) : U32}'),
 ('pc',AP('x_coal(x)')),('ps',AP('x_sand(x)')),
 ('warm','St.OneOf({x_warm(x) == True{} : Bool}, T.Le(Th.coal_x(dawn(x)), 478n))'),
 ('age','Aged(f, x)'),
 ('fit','T.Le(Dr.rear(Th.s_due(x_out(x))), Th.s_room(x_out(x)))'),
 ('lo','St.OneOf(M.Both(T.Le(1n, Dr.many(Th.s_due(x_out(x)))), T.Le(9n, Th.s_room(x_out(x)))), {M.open(Th.s_low(x_out(x)), True{}) == True{} : Bool})'),
 ('pot',f'T.Le(Nat.add(Nat.mul(3n, Th.s_room(x_out(x))), {HELD}), Nat.add(Nat.add(c_left(x_a(x)), Nat.mul(2n, c_left(x_b(x)))), 24n))'),
 ('wa',WT('a')),('wb',WT('b')),
 ('kept','Th.Kept(f_t(f), x_h0(x), 0n, Th.lefts(dawn(x)), Th.silicon(dawn(x)))'),('list','Listed(x)')]
out+=bundle('Dawn','+f: Fix, +x: Past','f, x',DAWN,'# All that the print keeps between two ticks.\n')
SP=lambda s,v,c:f'Dr.Speed(f_o(f), f_g(f), {s}, f_{v}(f), {c}n)'
FIRM=[('quick',SP(43003360,'v',5)),('qwide','Dr.Wide(f_o(f), f_v(f), 5n, 12n)'),('slow',SP(18790482,'u',12)),('swide','Dr.Wide(f_o(f), f_u(f), 12n, 28n)'),
 ('marks','Gb.Marks(f_o(f), f_g(f), f_gg(f), f_qq(f), f_pp(f))'),('side','{M.side_gap() == f_sg(f) : U32}'),('far','T.Le(Nat.add(1n+T.val(f_sg(f)), Nat.mul(8n, f_u(f))), T.val(f_o(f)))'),
 ('mid','M.Both({M.entry(True{}) == f_md(f) : U32}, Dr.Near(f_o(f), f_md(f), Nat.mul(16n, f_u(f))))'),
 ('seven','T.Le(Nat.add(Nat.mul(7n, f_v(f)), T.val(f_g(f))), T.val(f_o(f)))'),('teen','T.Le(Nat.add(Nat.mul(17n, f_u(f)), T.val(f_g(f))), T.val(f_o(f)))'),
 ('rq','Gd.Room(f_o(f), f_g(f), f_pp(f), f_v(f), 5n, 3n, 8n)'),('rs','Gd.Room(f_o(f), f_g(f), f_pp(f), f_u(f), 12n, 6n, 18n)'),
 ('one','T.Le(1n, f_m(f))'),('four','T.Le(Nat.mul(3n, f_owed(f)), Nat.mul(4n, f_m(f)))'),
 ('coal','T.Le(Nat.mul(6n, f_owed(f)), Nat.mul(f_m(f), 40n))'),('sand','T.Le(Nat.mul(13n, f_owed(f)), Nat.mul(f_m(f), 20n))'),('least','T.Le(Nat.mul(f_m(f), 20n), Nat.mul(19n, f_owed(f)))')]
out+=bundle('Firm','+f: Fix','f',FIRM,'# The belts and the request. least: it is 30/19 of silicon a second or more.\n')
out+=r'''
# ---- A belt after its feed ----

def many_most(d: Dr.Due) -> T.Le(Dr.many(d), 3n):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, h}:
      {==}

def not_less(+x: Nat, -G: Type, +h: T.Le(1n+x, x)) -> G:
  Empty.absurd(G, A.false_true(@NL@))

# A belt that holds an item is on the list.
def waits(+many: Nat, +nap: Nat, +ah: Nat, +in: {Nat.add(ah, Th.nods(nap)) == 1n : Nat}, x: St.OneOf({many == 0n : Nat}, {nap == 0n : Nat})) -> St.OneOf({many == 0n : Nat}, T.Le(1n, ah)):
  match x:
    case Inl{e}:
      Inl{e}
    case Inr{+e}:
      Inr{(%A.add_zero(ah) : T.Le(1n, _)
        (%e : T.Le(1n, Nat.add(ah, Th.nods(_)))
          A.le_of_eq(1n, Nat.add(ah, Th.nods(nap)), Equal.sym(Nat, Nat.add(ah, Th.nods(nap)), 1n, in))))}

# With no item on the belt there is no deadline to wait for.
def going_empty(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, +no: {e == 0n : Nat}, x: St.Going(m, owed, q, p, full, a, h, y, 1n+d, e)) -> St.Going(m, owed, q, p, full, a, h, y, d, e):
  (b, op) = x
  (+r, s) = op
  (le, safe) = s
  (b, (r, ((%Equal.sym(Nat, e, 0n, no) : T.Le(_, Nat.add(d, r))
    A.zero_le(Nat.add(d, r))), safe)))

def drawing(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Th.Strip, +ahead: Nat, +g: St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, 1n+d, Dr.rear(Th.s_due(s))),
  low: {Dr.many(Th.s_due(s)) == 0n : Nat} -> {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}, x: St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(1n, ahead))) -> Th.Drawing(e, p, full, a, h, y, d, s, ahead):
  match x:
    case Inl{+no}:
      Inl{(going_empty(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, d, Dr.rear(Th.s_due(s)), Th.none_rear(Th.s_due(s), no), g), low(no))}
    case Inr{w}:
      Inr{(g, w)}

def turn_mul(+f: Nat, +b: Nat, +c: Nat, +n: Nat, +h: T.Le(f, Nat.add(b, Nat.mul(c, n)))) -> T.Le(f, Nat.add(b, Nat.mul(n, c))):
  %A.mul_comm(c, n) : T.Le(f, Nat.add(b, _))
  h

def none_more(+many: Nat, +a: Nat, +m: Nat, -G: Type, +is0: {many == Nat.add(a, 1n+m) : Nat}, +no: {many == 0n : Nat}) -> G:
  Empty.absurd(G, A.false_true(@NM@))
'''.replace('@NL@',LIN('1 <= 0',[('1+x <= x','h')])).replace('@NM@',LIN('1 <= 0',[('a+(1+m) <= many','A.le_of_eq(Nat.add(a, 1n+m), many, Equal.sym(Nat, many, Nat.add(a, 1n+m), is0))'),('many <= 0','A.le_of_eq(many, 0n, no)')]))
GR='In.@Name@Grew(dock(f, x), k, s, woke)'
S0='x_@n@(x)'
P1='k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool'
EQ='{s == x_@n@(x) : Th.Strip}, {woke == False{} : Bool}, gr'
NEW=lambda w:f'In.@n@new_{w}(dock(f, x), 1n+m, s, woke, gr)'
def on(name,ty,z,o,extra=''):
    m=ty.replace('(s)','(_)').replace(', s)',', _)')
    return f'''
def @n@_{name}({P1}{extra}, +gr: {GR}) -> {ty}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, {S0}, M.fst({EQ})) : {m.replace('k)','0n)') if 'many' in name else m}
      {z}
    case 1n++m:
      {o}
'''
TW='\n# ---- @Name@ ----\n'
LN='Th.Lane(f_o(f), f_@v@(f), @c@n, @j@n, M.@Name@{}, s)'
TW+=on('lane',LN,'la',NEW('lane'),f', +la: {LN.replace(", s)",", "+S0+")")}')
TW+=on('many',f'{{Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due({S0})), k) : Nat}}',f'Equal.sym(Nat, Nat.add(Dr.many(Th.s_due({S0})), 0n), Dr.many(Th.s_due({S0})), A.add_zero(Dr.many(Th.s_due({S0}))))',NEW('many')).replace('+gr: '+GR+') -> {Dr','+gr: '+GR+') -> {Dr')
TW+=on('apart',AP('s'),'pa',NEW('apart'),f', +pa: {AP(S0)}')
TW+=on('low',f'{{Th.s_low(s) == Th.s_low({S0}) : U32}}','{==}',NEW('low'))
TW+=f'''
def @n@_nap({P1}, +gr: {GR}) -> {{Nat.add(Th.nods(Th.s_nap(s)), M.ones(woke)) == Th.nods(Th.s_nap({S0})) : Nat}}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, {S0}, M.fst({EQ})) : {{Nat.add(Th.nods(Th.s_nap(_)), M.ones(woke)) == Th.nods(Th.s_nap({S0})) : Nat}}
      %Equal.sym(Bool, woke, False{{}}, M.snd({EQ})) : {{Nat.add(Th.nods(Th.s_nap({S0})), M.ones(_)) == Th.nods(Th.s_nap({S0})) : Nat}}
      A.add_zero(Th.nods(Th.s_nap({S0})))
    case 1n++m:
      %Equal.sym(Nat, Th.s_nap(s), 0n, {NEW('nap')}) : {{Nat.add(Th.nods(_), M.ones(woke)) == Th.nods(Th.s_nap({S0})) : Nat}}
      %Equal.sym(Bool, woke, Nat.is_eq(Th.s_nap({S0}), 60n), {NEW('woke')}) : {{M.ones(_) == Th.nods(Th.s_nap({S0})) : Nat}}
      {{==}}

def @n@_rear({P1}, +gr: {GR}) ->
    St.OneOf(M.Both(T.Le(1n, k), T.Le(Dr.rear(Th.s_due(s)), Nat.add(@b@n, Nat.mul(k, @c@n)))), M.Both({{k == 0n : Nat}}, T.Le(Dr.rear(Th.s_due(s)), Dr.rear(Th.s_due({S0}))))):
  match k:
    case 0n:
      Inr{{({{==}}, (%Equal.sym(Th.Strip, s, {S0}, M.fst({EQ})) : T.Le(Dr.rear(Th.s_due(_)), Dr.rear(Th.s_due({S0})))
        A.le_refl(Dr.rear(Th.s_due({S0})))))}}
    case 1n++m:
      Inl{{(A.zero_le(m), turn_mul(Dr.rear(Th.s_due(s)), @b@n, @c@n, 1n+m, {NEW('rear')}))}}

def @n@_few(+k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: {GR}) -> T.Le(k, 3n):
  A.le_trans(k, Dr.many(Th.s_due(s)), 3n, (%Equal.sym(Nat, Dr.many(Th.s_due(s)), Nat.add(Dr.many(Th.s_due({S0})), k), @n@_many(k, f, x, s, woke, gr)) : T.Le(k, _)
    A.le_add_l(Dr.many(Th.s_due({S0})), k)), many_most(Th.s_due(s)))

def @n@_last(+k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: {GR}) -> St.Last(@c@n, @d@n, k, Dr.rear(Th.s_due({S0})), Dr.rear(Th.s_due(s))):
  (@n@_few(k, f, x, s, woke, gr), @n@_rear(k, f, x, s, woke, gr))

def @n@_same({P1}, +gr: {GR}, +lo: {{Th.s_low({S0}) == Dr.lowest(Th.s_load({S0})) : U32}}, +no: {{Dr.many(Th.s_due(s)) == 0n : Nat}}) -> {{Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, {S0}, M.fst({EQ})) : {{Th.s_low(_) == Dr.lowest(Th.s_load(_)) : U32}}
      lo
    case 1n++m:
      none_more(Dr.many(Th.s_due(s)), Dr.many(Th.s_due({S0})), m, {{Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}}, {NEW('many')}, no)

# The entrance was shut before the feed, if nothing came in.
def @n@_closed({P1}, +gr: {GR}, y: In.@Name@Shut(dock(f, x), Th.s_load(s))) -> T.Le(1n, k) | M.Both(In.Close(Th.s_load({S0})), T.Le(@b@n, Dr.rear(Th.s_due({S0})))):
  match k y:
    case 0n Inl{{z}}:
      Inr{{z}}
    case 0n Inr{{z}}:
      not_less(Arr.room(Th.s_load({S0})), T.Le(1n, 0n) | M.Both(In.Close(Th.s_load({S0})), T.Le(@b@n, Dr.rear(Th.s_due({S0})))), (%M.fst({EQ}) : T.Le(1n+Arr.room(Th.s_load(_)), Arr.room(Th.s_load({S0})))
        z))
    case 1n++m z:
      Inl{{A.zero_le(m)}}

def @n@_shut_r(+k: Nat, +load: M.Load, +e: Nat, y: T.Le(1n, k) | M.Both(In.Close(load), T.Le(@b@n, e))) -> T.Le(1n, k) | T.Le(@b@n, e):
  match y:
    case Inl{{z}}:
      Inl{{z}}
    case Inr{{z}}:
      (z1, z2) = z
      Inr{{z2}}

def @n@_going(+f: Fix, +x: Past, +k: Nat, +s: Th.Strip, +woke: Bool, +h: Nat, +fm: Firm(f), +dn: Dawn(f, x), +gr: {GR},
  came: Arr.Arrival(x_g@g@(x), f_owed(f), Nat.mul(f_m(f), @p@n), k, h, In.@Name@Shut(dock(f, x), Th.s_load(s)))) ->
    St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), @p@n), @p@n, @full@n, Nat.add(Nat.mul(f_m(f), Th.@n@_x(dawn(x))), x_g@g@(x)), h, Nat.add(Th.@n@_x(dawn(x)), Nat.mul(k, @p@n)), @b@n, Dr.rear(Th.s_due(s))):
  St.line_fed(f_m(f), f_owed(f), @p@n, @full@n, @c@n, @d@n, x_g@g@(x), Th.@n@_x(dawn(x)), Dr.rear(Th.s_due({S0})), k, h, Dr.rear(Th.s_due(s)), In.@Name@Shut(dock(f, x), Th.s_load(s)),
    firm_@n@(f, fm), dawn_r@g@(f, x, dn), came, @n@_last(k, f, x, s, woke, gr), y => @n@_shut_r(k, Th.s_load({S0}), Dr.rear(Th.s_due({S0})), @n@_closed(k, f, x, s, woke, gr, y)))

# k items more are @p@ k steps of work more.
def @n@_plus(+a: Nat, +b: Nat, +n: Nat, +l: Nat, +k: Nat, +n2: Nat, +is0: {{n2 == Nat.add(n, k) : Nat}}) ->
    {{Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, n)), l), Nat.mul(k, @p@n)) == Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, n2)), l), 0n) : Nat}}:
  %Equal.sym(Nat, n2, Nat.add(n, k), is0) : {{Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, n)), l), Nat.mul(k, @p@n)) == Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, _)), l), 0n) : Nat}}
  %A.mul_comm(@p@n, k) : {{Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, n)), l), _) == Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, Nat.add(n, k))), l), 0n) : Nat}}
  A.le_antisym(Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, n)), l), Nat.mul(@p@n, k)), Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, Nat.add(n, k))), l), 0n),
    @L@,
    @R@)

def @n@_more(+k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: {GR}) -> {{Nat.add(Th.@n@_x(dawn(x)), Nat.mul(k, @p@n)) == Nat.add(Nat.add(Nat.mul(@p@n, Th.items(c_@n@(x_a(x)), c_@n@(x_b(x)), Dr.many(Th.s_due(s)))), Th.lefts(dawn(x))), 0n) : Nat}}:
  @n@_plus(c_@n@(x_a(x)), c_@n@(x_b(x)), Dr.many(Th.s_due({S0})), Th.lefts(dawn(x)), k, Dr.many(Th.s_due(s)), @n@_many(k, f, x, s, woke, gr))
'''
def tw(n,v,c,j,b,g,p,full):
    l=f'({p}*(a+(b+n))+l)+{p}*(k)'; q=f'({p}*(a+(b+(n+k)))+l)+0'
    r=TW
    for a,z in [('@Name@',n.capitalize()),('@n@',n),('@v@',v),('@c@',c),('@j@',j),('@b@',b),('@d@',b-1),('@g@',g),('@p@',p),('@full@',full),('@L@',LIN(l+' <= '+q,[])),('@R@',LIN(q+' <= '+l,[]))]: r=r.replace(a,str(z))
    return r
out+=tw('coal','v',5,12,8,'c',40,798)+tw('sand','u',12,28,18,'s',20,458)
# ---- the list
T2='M.wake(w2, 2n, M.wake(w6, 6n, xs))'
XT='M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x)))'
out+=f'''
# ---- The update list after the feeds ----

def pot_ready(+t: M.Timing, +c: Cup, +r: Ready(t, c)) -> Th.PotOk(t, c_prog(c), pot(c)):
  (ready_coal(t, c, r), (ready_sand(t, c, r), (ready_craft(t, c, r), ({{==}}, {{==}}))))

def tally_two(+w6: Bool, +w2: Bool, +xs: +List<Nat>, +i: Nat, +n6: {{Or.one(6n, i) == 0n : Nat}}, +n2: {{Or.one(2n, i) == 0n : Nat}}) -> {{Or.tally({T2}, i) == Or.tally(xs, i) : Nat}}:
  Equal.trans(Nat, Or.tally({T2}, i), Or.tally(M.wake(w6, 6n, xs), i), Or.tally(xs, i), Th.wake_same(w2, M.wake(w6, 6n, xs), 2n, i, n2), Th.wake_same(w6, xs, 6n, i, n6))

def tally_6(+w6: Bool, +w2: Bool, +xs: +List<Nat>) -> {{Or.tally({T2}, 6n) == Nat.add(Or.tally(xs, 6n), M.ones(w6)) : Nat}}:
  Equal.trans(Nat, Or.tally({T2}, 6n), Or.tally(M.wake(w6, 6n, xs), 6n), Nat.add(Or.tally(xs, 6n), M.ones(w6)), Th.wake_same(w2, M.wake(w6, 6n, xs), 2n, 6n, {{==}}), Th.wake_more(w6, xs, 6n, {{==}}))

def tally_2(+w6: Bool, +w2: Bool, +xs: +List<Nat>) -> {{Or.tally({T2}, 2n) == Nat.add(Or.tally(xs, 2n), M.ones(w2)) : Nat}}:
  Equal.trans(Nat, Or.tally({T2}, 2n), Nat.add(Or.tally(M.wake(w6, 6n, xs), 2n), M.ones(w2)), Nat.add(Or.tally(xs, 2n), M.ones(w2)), Th.wake_more(w2, M.wake(w6, 6n, xs), 2n, {{==}}),
    Equal.cong(Nat, Nat, n => Nat.add(n, M.ones(w2)), Or.tally(M.wake(w6, 6n, xs), 2n), Or.tally(xs, 2n), Th.wake_same(w6, xs, 6n, 2n, {{==}})))

def len_two(+w6: Bool, +w2: Bool, +xs: +List<Nat>) -> {{M.len({T2}) == Nat.add(Nat.add(M.len(xs), M.ones(w6)), M.ones(w2)) : Nat}}:
  Equal.trans(Nat, M.len({T2}), Nat.add(M.len(M.wake(w6, 6n, xs)), M.ones(w2)), Nat.add(Nat.add(M.len(xs), M.ones(w6)), M.ones(w2)), Th.wake_len(w2, M.wake(w6, 6n, xs), 2n),
    Equal.cong(Nat, Nat, n => Nat.add(n, M.ones(w2)), M.len(M.wake(w6, 6n, xs)), Nat.add(M.len(xs), M.ones(w6)), Th.wake_len(w6, xs, 6n)))

# A belt that got on the list by the feed is awake.
def in_moved(+a: Nat, +n: Nat, +w: Nat, +n0: Nat, +b: Nat, +ea: {{b == Nat.add(a, w) : Nat}}, +en: {{Nat.add(n, w) == n0 : Nat}}, +in: {{Nat.add(a, n0) == 1n : Nat}}) -> {{Nat.add(b, n) == 1n : Nat}}:
  %Equal.sym(Nat, b, Nat.add(a, w), ea) : {{Nat.add(_, n) == 1n : Nat}}
  A.le_antisym(Nat.add(Nat.add(a, w), n), 1n,
    {LIN('(a+w)+n <= 1',[('n+w <= n0','A.le_of_eq(Nat.add(n, w), n0, en)'),('a+n0 <= 1','A.le_of_eq(Nat.add(a, n0), 1n, in)')])},
    {LIN('1 <= (a+w)+n',[('n0 <= n+w','A.le_of_eq(n0, Nat.add(n, w), Equal.sym(Nat, Nat.add(n, w), n0, en))'),('1 <= a+n0','A.le_of_eq(1n, Nat.add(a, n0), Equal.sym(Nat, Nat.add(a, n0), 1n, in))')])})

def len_moved(+len: Nat, +l0: Nat, +a: Nat, +a0: Nat, +wa: Nat, +b: Nat, +b0: Nat, +wb: Nat, +r: Nat, +el: {{len == Nat.add(Nat.add(l0, wa), wb) : Nat}}, +ea: {{Nat.add(a, wa) == a0 : Nat}}, +eb: {{Nat.add(b, wb) == b0 : Nat}},
  +le: T.Le(Nat.add(l0, Nat.add(a0, Nat.add(b0, r))), 8n)) -> T.Le(Nat.add(len, Nat.add(a, Nat.add(b, r))), 8n):
  {LIN('len+(a+(b+r)) <= 8',[('len <= (l0+wa)+wb','A.le_of_eq(len, Nat.add(Nat.add(l0, wa), wb), el)'),('a+wa <= a0','A.le_of_eq(Nat.add(a, wa), a0, ea)'),('b+wb <= b0','A.le_of_eq(Nat.add(b, wb), b0, eb)'),('l0+(a0+(b0+r)) <= 8','le')])}

def fuel_40(+len: Nat, +z: Nat, +le: T.Le(Nat.add(len, z), 8n)) -> T.Le(Nat.add(z, Nat.mul(2n, len)), 40n):
  {LIN('z+2*(len) <= 40',[('len+z <= 8','le')])}

def same_in(+b: Nat, +a: Nat, +n: Nat, +e: {{b == a : Nat}}, +in: {{Nat.add(a, n) == 1n : Nat}}) -> {{Nat.add(b, n) == 1n : Nat}}:
  %Equal.sym(Nat, b, a, e) : {{Nat.add(_, n) == 1n : Nat}}
  in

def none_in(+a: Nat, +in: {{a == 1n : Nat}}) -> {{Nat.add(a, 0n) == 1n : Nat}}:
  %Equal.sym(Nat, a, 1n, in) : {{Nat.add(_, 0n) == 1n : Nat}}
  {{==}}
'''
P2='+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2)'
A2='f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2'
Z2='In.with_sand(In.with_coal(dawn(x), s6), s2)'
LI='dawn_list(f, x, dn)'
def law(n,ty,body,ex=''): return f'\ndef {n}({P2}{ex}) -> {ty}:\n  {body}\n'
C=lambda n,ex='':f'{n}({A2}{ex})'
for i in (0,1):
    out+=law(f'two_has{i}',f'{{Nat.add(Or.tally({XT}, {i}n), 0n) == 1n : Nat}}',f'none_in(Or.tally({XT}, {i}n), Equal.trans(Nat, Or.tally({XT}, {i}n), Or.tally(x_todo(x), {i}n), 1n, tally_two(w6, w2, x_todo(x), {i}n, {{==}}, {{==}}), listed_has{i}(x, {LI})))')
for i,n,k,s,w,g in ((6,'coal','k6','s6','w6','g6'),(2,'sand','k2','s2','w2','g2')):
    out+=law('two_in_'+n,f'{{Nat.add(Or.tally({XT}, {i}n), Th.nods(Th.s_nap({s}))) == 1n : Nat}}',f'in_moved(Or.tally(x_todo(x), {i}n), Th.nods(Th.s_nap({s})), M.ones({w}), Th.nods(Th.s_nap(x_{n}(x))), Or.tally({XT}, {i}n), tally_{i}(w6, w2, x_todo(x)), {n}_nap({k}, f, x, {s}, {w}, {g}), listed_in_{n}(x, {LI}))')
out+=law('two_in_out',f'{{Nat.add(Or.tally({XT}, 4n), Th.nods(Th.s_nap(x_out(x)))) == 1n : Nat}}',f'same_in(Or.tally({XT}, 4n), Or.tally(x_todo(x), 4n), Th.nods(Th.s_nap(x_out(x))), tally_two(w6, w2, x_todo(x), 4n, {{==}}, {{==}}), listed_in_out(x, {LI}))')
rest='Nat.add(Th.nods(Th.s_nap(x_out(x))), Nat.add(Th.nods(x_n7(x)), Th.nods(x_n8(x))))'
out+=law('two_len',f'T.Le(Nat.add(M.len({XT}), Th.dozing({Z2})), 8n)',f'len_moved(M.len({XT}), M.len(x_todo(x)), Th.nods(Th.s_nap(s6)), Th.nods(Th.s_nap(x_coal(x))), M.ones(w6), Th.nods(Th.s_nap(s2)), Th.nods(Th.s_nap(x_sand(x))), M.ones(w2), {rest}, len_two(w6, w2, x_todo(x)), coal_nap(k6, f, x, s6, w6, g6), sand_nap(k2, f, x, s2, w2, g2), listed_len(x, {LI}))')
def io(n,i,s):
    v=f'Nat.add(Or.tally({XT}, {i}n), Th.nods(Th.s_nap({s})))'
    return [f'A.le_of_eq(1n, {v}, Equal.sym(Nat, {v}, 1n, {C("two_in_"+n)}))',f'A.le_of_eq({v}, 1n, {C("two_in_"+n)})']
out+=law('two_ord',f'Th.Ord(40n, {Z2}, {XT})',tup(['{==}',C('two_has0'),'{==}',C('two_has1')]+io('coal',6,'s6')+io('sand',2,'s2')+io('out',4,'x_out(x)')+[f'Th.wake_all(w2, M.wake(w6, 6n, x_todo(x)), 2n, Th.wake_all(w6, x_todo(x), 6n, listed_known(x, {LI}), {{==}}), {{==}})','Unit{}',C('two_len'),f'fuel_40(M.len({XT}), Th.dozing({Z2}), {C("two_len")})']))
# ---- other facts
def lin_pot(): return LIN('3*(r)+(h+0) <= ((a+0)+2*(b+0))+24',[('3*(r)+h <= (a+2*(b))+24','p')])
out+=f'''
# ---- The other facts ----

def wait_dawn(fire: Bool, +made: Nat, +lag: Nat, +room: Nat, +h: St.OneOf({{made == 0n : Nat}}, T.Le(9n, Nat.add(room, lag)))) -> Th.Wait(fire, False{{}}, made, False{{}}, lag, room):
  match fire:
    case True{{}}:
      h
    case False{{}}:
      h

def pot_dawn(+r: Nat, +h: Nat, +a: Nat, +b: Nat, +p: T.Le(Nat.add(Nat.mul(3n, r), h), Nat.add(Nat.add(a, Nat.mul(2n, b)), 24n))) -> T.Le(Nat.add(Nat.mul(3n, r), Nat.add(h, 0n)), Nat.add(Nat.add(Nat.add(a, 0n), Nat.mul(2n, Nat.add(b, 0n))), 24n)):
  {lin_pot()}

def warm_dawn(-W: Data, +x: Nat, +k: Nat, +y: Nat, +few: T.Le(k, 3n), +is0: {{Nat.add(x, Nat.mul(k, 40n)) == Nat.add(y, 0n) : Nat}}, h: St.OneOf(W, T.Le(x, 478n))) -> St.OneOf(W, T.Le(y, 598n)):
  match h:
    case Inl{{w}}:
      Inl{{w}}
    case Inr{{w}}:
      Inr{{warm_least(x, Nat.mul(k, 40n), y, A.mul_le_mul_r(k, 3n, 40n, few), is0, w)}}
'''.replace('\ndef warm_dawn(',f'''
def warm_least(+x: Nat, +j: Nat, +y: Nat, +few: T.Le(j, 120n), +is0: {{Nat.add(x, j) == Nat.add(y, 0n) : Nat}}, +w: T.Le(x, 478n)) -> T.Le(y, 598n):
  {LIN('y <= 598',[('y+0 <= x+j','A.le_of_eq(Nat.add(y, 0n), Nat.add(x, j), Equal.sym(Nat, Nat.add(x, j), Nat.add(y, 0n), is0))'),('j <= 120','few'),('x <= 478','w')])}

def warm_dawn(''')
E='env(f, x, hc, hs, ag)'
EX=', +hc: Nat, +hs: Nat, +ag: Nat'; AX=', hc, hs, ag'
def draw(n,i,v,c,j,b,g,p,full,k,s,w,gr,h):
    al={'coal':'e_ac','sand':'e_as_'}[n]; N=n.capitalize()
    ty=f'Th.Drawing({E}, {p}n, {full}n, Th.{al}({E}), {h}, Nat.add(Th.{n}_x({Z2}), Th.works({Z2})), {b-1}n, {s}, Or.tally({XT}, {i}n))'
    ex=EX+f', +fm: Firm(f), came: Arr.Arrival(x_g{g}(x), f_owed(f), Nat.mul(f_m(f), {p}n), {k}, {h}, In.{N}Shut(dock(f, x), Th.s_load({s})))'
    lane=f'{n}_lane({k}, f, x, {s}, {w}, dawn_{n}(f, x, dn), {gr})'
    body=f'''drawing({E}, {p}n, {full}n, Th.{al}({E}), {h}, Nat.add(Th.{n}_x({Z2}), Th.works({Z2})), {b-1}n, {s}, Or.tally({XT}, {i}n),
    (%{n}_more({k}, f, x, {s}, {w}, {gr}) : St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), {p}n), {p}n, {full}n, Nat.add(Nat.mul(f_m(f), Th.{n}_x(dawn(x))), x_g{g}(x)), {h}, _, {b}n, Dr.rear(Th.s_due({s})))
      {n}_going(f, x, {k}, {s}, {w}, {h}, fm, dn, {gr}, came)),
    no => {n}_same({k}, f, x, {s}, {w}, {gr}, dawn_l{g}(f, x, dn), no),
    waits(Dr.many(Th.s_due({s})), Th.s_nap({s}), Or.tally({XT}, {i}n), {C('two_in_'+n)}, Th.lane_nap(f_o(f), f_{v}(f), {c}n, {j}n, M.{N}{{}}, {s}, {lane})))'''
    return law('two_draw_'+n,ty,body,ex),lane
dc,lc=draw('coal',6,'v',5,12,8,'c',40,798,'k6','s6','w6','g6','hc')
ds,ls=draw('sand',2,'u',12,28,18,'s',20,458,'k2','s2','w2','g2','hs')
out+=dc+ds
out+=law('two_warm',f'St.OneOf({{B.warm_of(tick(x)) == True{{}} : Bool}}, T.Le(Th.coal_x({Z2}), 598n))',f'warm_dawn({{x_warm(x) == True{{}} : Bool}}, Th.coal_x(dawn(x)), k6, Th.coal_x({Z2}), coal_few(k6, f, x, s6, w6, g6), coal_more(k6, f, x, s6, w6, g6), dawn_warm(f, x, dn))')
# ---- the age
out+=f'''
# ---- How long ago sand came ----

# ag: the age that the tick starts with. Its steps are few and paid for.
def Young2(+f: Fix, +x: Past, +s: Th.Strip, +hs: Nat, +ag: Nat) -> Data:
  M.Both(T.Le(ag, 18n), M.Both(T.Le(Nat.mul(ag, f_owed(f)), hs), St.OneOf({{Dr.many(Th.s_due(s)) == 0n : Nat}}, Gb.Young(ladder(ag), Th.s_load(s)))))

def below_12(+g: U32, +x: U32, +t: U32, +e: {{U32.is_le(g, x) == False{{}} : Bool}}, +le: T.Below(g, t)) -> T.Below(x, t):
  T.val_le(x, t, A.le_trans(T.val(x), T.val(g), T.val(t), A.le_trans(T.val(x), 1n+T.val(x), T.val(g), A.le_succ(T.val(x)), T.nle_val(g, x, e)), T.le_val(g, t, le)))

def closed_12(+load: M.Load, +c: In.Close(load)) -> Gb.Young(ladder(12n), load):
  Gb.low_young(load, 225486168, {{==}}, below_12(M.gap(), Dr.lowest(load), 225486168, c, {{==}}))

# With less than a belt's worth of credit the item is young still.
def few_steps(+a: Nat, +owed: Nat, +g: Nat, +h: Nat, +q: Nat, +k: Nat, +paid: T.Le(Nat.mul(a, owed), Nat.add(g, owed)), +more: T.Le(Nat.add(g, owed), Nat.add(h, 0n)), +less: T.Le(1n+h, q), +least: T.Le(q, Nat.mul(19n, owed)), +big: T.Le(19n, a)) -> Empty:
  A.false_true({LIN('1 <= 0',[('n19 <= ao','A.mul_le_mul_r(19n, a, owed, big)'),('ao <= g+owed','paid'),('g+owed <= h+0','more'),('1+h <= q','less'),('q <= n19','least')]).replace('n19',' Nat.mul(19n, owed)').replace('ao','Nat.mul(a, owed)')})

def paid_on(+z: Nat, +g: Nat, +h: Nat, +paid: T.Le(z, g), +more: T.Le(g, Nat.add(h, 0n))) -> T.Le(z, h):
  {LIN('z <= h',[('z <= g','paid'),('g <= h+0','more')])}

def paid_12(+owed: Nat, +q: Nat, +h: Nat, +slow: T.Le(Nat.mul(13n, owed), q), +more: T.Le(q, h)) -> T.Le(Nat.mul(12n, owed), h):
  A.le_trans(Nat.mul(12n, owed), Nat.mul(13n, owed), h, A.mul_le_mul_r(12n, 13n, owed, {{==}}), A.le_trans(Nat.mul(13n, owed), q, h, slow, more))
'''
SG='Sigma<&2, &2, Nat, +ag => Young2(f, x, s, hs, ag)>'
SG0='Sigma<&2, &2, Nat, +ag => Young2(f, x, x_sand(x), hs, ag)>'
YA='+f: Fix, +x: Past, +hs: Nat'
out+=f'''
def age_keep({YA}, +a: T.Le(x_age(x), 19n), +y: Gb.Young(ladder(x_age(x)), Th.s_load(x_sand(x))), +paid: T.Le(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f))), +more: T.Le(Nat.add(x_gs(x), f_owed(f)), Nat.add(hs, 0n)),
  +less: T.Le(1n+hs, Nat.mul(f_m(f), 20n)), +fm: Firm(f), x0: {{Nat.is_le(x_age(x), 18n) == True{{}} : Bool}} | {{Nat.is_le(19n, x_age(x)) == True{{}} : Bool}}) -> {SG0}:
  match x0:
    case Inl{{z}}:
      (x_age(x), (z, (paid_on(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f)), hs, paid, more), Inr{{y}})))
    case Inr{{z}}:
      Empty.absurd({SG0}, few_steps(x_age(x), f_owed(f), x_gs(x), hs, Nat.mul(f_m(f), 20n), 0n, paid, more, less, firm_least(f, fm), z))

def age_shut({YA}, +fm: Firm(f), +c: In.Close(Th.s_load(x_sand(x))), +more: T.Le(Nat.mul(f_m(f), 20n), hs)) -> {SG0}:
  (12n, ({{==}}, (paid_12(f_owed(f), Nat.mul(f_m(f), 20n), hs, firm_sand(f, fm), more), Inr{{closed_12(Th.s_load(x_sand(x)), c)}})))
'''
open('/dev/null','w')
SH='In.SandShut(dock(f, x), Th.s_load(x_sand(x)))'
out+=f'''
def shut_only(+f: Fix, +x: Past, y: {SH}) -> In.Close(Th.s_load(x_sand(x))):
  match y:
    case Inl{{z}}:
      (z1, z2) = z
      z1
    case Inr{{z}}:
      not_less(Arr.room(Th.s_load(x_sand(x))), In.Close(Th.s_load(x_sand(x))), z)

def split_18(+a: Nat, x: T.Le(a, 18n) | {{Nat.is_lt(18n, a) == True{{}} : Bool}}) -> T.Le(a, 18n) | T.Le(19n, a):
  match x:
    case Inl{{z}}:
      Inl{{z}}
    case Inr{{z}}:
      Inr{{A.succ_le_of_lt(18n, a, z)}}

def age_mid({YA}, +fm: Firm(f), +a: T.Le(x_age(x), 19n), +y: Gb.Young(ladder(x_age(x)), Th.s_load(x_sand(x))), +paid: T.Le(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f))), +more: T.Le(Nat.add(x_gs(x), f_owed(f)), Nat.add(hs, 0n)),
  +c: In.Close(Th.s_load(x_sand(x))), z: {{Nat.is_le(Nat.mul(f_m(f), 20n), hs) == True{{}} : Bool}} | {{Nat.is_lt(hs, Nat.mul(f_m(f), 20n)) == True{{}} : Bool}}) -> {SG0}:
  match z:
    case Inl{{w}}:
      age_shut(f, x, hs, fm, c, w)
    case Inr{{w}}:
      age_keep(f, x, hs, a, y, paid, more, A.succ_le_of_lt(hs, Nat.mul(f_m(f), 20n), w), fm, split_18(x_age(x), A.le_or_gt(x_age(x), 18n)))

def age_free({YA}, +fm: Firm(f), +a: T.Le(x_age(x), 19n), +y: Gb.Young(ladder(x_age(x)), Th.s_load(x_sand(x))), +paid: T.Le(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f))), +more: T.Le(Nat.add(x_gs(x), f_owed(f)), Nat.add(hs, 0n)),
  z: T.Le(1n+hs, Nat.mul(f_m(f), 20n)) | {SH}) -> {SG0}:
  match z:
    case Inl{{w}}:
      age_keep(f, x, hs, a, y, paid, more, w, fm, split_18(x_age(x), A.le_or_gt(x_age(x), 18n)))
    case Inr{{w}}:
      age_mid(f, x, hs, fm, a, y, paid, more, shut_only(f, x, w), A.le_or_gt(Nat.mul(f_m(f), 20n), hs))

def five_q(+q: Nat, +h: Nat, +e: {{h == Nat.mul(5n, q) : Nat}}) -> T.Le(q, h):
  %Equal.sym(Nat, h, Nat.mul(5n, q), e) : T.Le(q, _)
  {LIN('q <= 5*(q)',[])}

def age_none({YA}, +fm: Firm(f), +ad: Aged(f, x), came: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), 0n, hs, {SH})) -> {SG0}:
  match ad came:
    case Inl{{+z}} c:
      (n, d) = z
      (0n, ({{==}}, (A.zero_le(hs), Inl{{n}})))
    case Inr{{+z}} c:
      (c1, c2) = c
      age_some(f, x, hs, fm, z, c2)

'''
AI='M.Both(T.Le(x_age(x), 19n), M.Both(Gb.Young(ladder(x_age(x)), Th.s_load(x_sand(x))), T.Le(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f)))))'
some=f'''def age_some({YA}, +fm: Firm(f), +z: {AI},
  c: (T.Le(Nat.add(x_gs(x), f_owed(f)), Nat.add(hs, 0n)) & (({{hs == 0n : Nat}} | T.Le(Nat.add(hs, 0n), Nat.add(x_gs(x), f_owed(f)))) & (T.Le(1n+hs, Nat.mul(f_m(f), 20n)) | {SH}))) |
    ({{hs == Nat.mul(5n, Nat.mul(f_m(f), 20n)) : Nat}} & (T.Le(1n+Nat.add(Nat.mul(5n, Nat.mul(f_m(f), 20n)), 0n), Nat.add(x_gs(x), f_owed(f))) & {SH}))) -> {SG0}:
  (+a, z2) = z
  (+y, +paid) = z2
  match c:
    case Inl{{u}}:
      (+u1, u2) = u
      (u3, u4) = u2
      age_free(f, x, hs, fm, a, y, paid, u1, u4)
    case Inr{{u}}:
      (+u1, u2) = u
      (u3, u4) = u2
      age_shut(f, x, hs, fm, shut_only(f, x, u4), five_q(Nat.mul(f_m(f), 20n), hs, u1))

'''
out=out.replace('def age_none(',some+'def age_none(')
out+=f'''def age_on(k: Nat, {YA}, +s: Th.Strip, +woke: Bool, +fm: Firm(f), +ad: Aged(f, x), +gr: In.SandGrew(dock(f, x), k, s, woke), came: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), k, hs, In.SandShut(dock(f, x), Th.s_load(s)))) -> {SG}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_sand(x), M.fst({{s == x_sand(x) : Th.Strip}}, {{woke == False{{}} : Bool}}, gr)) : Sigma<&2, &2, Nat, +ag => Young2(f, x, _, hs, ag)>
      age_none(f, x, hs, fm, ad, (%M.fst({{s == x_sand(x) : Th.Strip}}, {{woke == False{{}} : Bool}}, gr) : Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), 0n, hs, In.SandShut(dock(f, x), Th.s_load(_)))
        came))
    case 1n++m:
      (0n, ({{==}}, (A.zero_le(hs), Inr{{In.sandnew_young(dock(f, x), 1n+m, s, woke, gr)}})))

def age_dawn(+y0: U32, +y1: U32, +s: Th.Strip, +ahead: Nat, x: St.OneOf({{Dr.many(Th.s_due(s)) == 0n : Nat}}, Gb.Young(y0, Th.s_load(s))), w: St.OneOf({{Dr.many(Th.s_due(s)) == 0n : Nat}}, T.Le(1n, ahead))) -> Th.Age(y0, y1, s, ahead):
  match x w:
    case Inl{{e}} z:
      Inl{{e}}
    case Inr{{y}} Inl{{e}}:
      Inl{{e}}
    case Inr{{y}} Inr{{z}}:
      Inr{{Inr{{(y, z)}}}}

def shy_19(a: Nat, +le: T.Le(a, 19n)) -> T.Below(ladder(a), M.side_gap()):
  match a:
'''
for i in range(20): out+=f"    case {i}n:\n      {{==}}\n"
out+=f"    case 20n+b:\n      Empty.absurd(T.Below(ladder(20n+b), M.side_gap()), A.false_true(le))\n\n"
out+='''def step_18(a: Nat, +le: T.Le(a, 18n)) -> Gb.Step(ladder(a), 18790482, ladder(1n+a)):
  match a:
'''
for i in range(19): out+=f"    case {i}n:\n      ({{==}}, ({{==}}, ({{==}}, ({{==}}, {{==}}))))\n"
out+=f"    case 19n+b:\n      Empty.absurd(Gb.Step(ladder(19n+b), 18790482, ladder(1n+(19n+b))), A.false_true(le))\n"
out+=f'''
# Smelter 0 can't put silicon onto the belt with the sand.
def seal_dawn(+f: Fix, +x: Past, +s: Th.Strip, +k: Nat, +is0: {{Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(x_sand(x))), k) : Nat}}, +sl: {{Th.s_low(s) == Th.s_low(x_sand(x)) : U32}}, +lo: {{Th.s_low(x_sand(x)) == Dr.lowest(Th.s_load(x_sand(x))) : U32}},
  +la: Th.Lane(f_o(f), f_u(f), 12n, 28n, M.Sand{{}}, x_sand(x)), ad: Aged(f, x)) -> Th.Seal(pot(x_a(x)), s):
  match ad:
    case Inl{{z}}:
      (n, d) = z
      Inl{{d}}
    case Inr{{z}}:
      (+a, z2) = z
      (+y, paid) = z2
      Inr{{((%Equal.sym(Nat, Dr.many(Th.s_due(s)), Nat.add(Dr.many(Th.s_due(x_sand(x))), k), is0) : T.Le(1n, _)
          A.le_trans(1n, Dr.many(Th.s_due(x_sand(x))), Nat.add(Dr.many(Th.s_due(x_sand(x))), k), Th.young_many(f_o(f), f_u(f), 12n, M.Sand{{}}, Th.s_due(x_sand(x)), Th.s_load(x_sand(x)), ladder(x_age(x)), Th.lane_row(f_o(f), f_u(f), 12n, 28n, M.Sand{{}}, x_sand(x), la), y), A.le_add_r(Dr.many(Th.s_due(x_sand(x))), k))),
        (%Equal.sym(U32, Th.s_low(s), Th.s_low(x_sand(x)), sl) : {{M.open(_, True{{}}) == False{{}} : Bool}}
          (%Equal.sym(U32, Th.s_low(x_sand(x)), Dr.lowest(Th.s_load(x_sand(x))), lo) : {{M.open(_, True{{}}) == False{{}} : Bool}}
            shut_low(Dr.lowest(Th.s_load(x_sand(x))), T.below_trans(Dr.lowest(Th.s_load(x_sand(x))), ladder(x_age(x)), M.side_gap(), Gb.young_low(Th.s_load(x_sand(x)), ladder(x_age(x)), y), shy_19(x_age(x), a))))))}}
'''
CE=f'came: Arr.Arrival(x_gc(x), f_owed(f), Nat.mul(f_m(f), 40n), k6, hc, In.CoalShut(dock(f, x), Th.s_load(s6)))'
ex=EX+', +fm: Firm(f), +yg: Young2(f, x, s2, hs, ag), cc: '+CE[6:]+', cs: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), k2, hs, In.SandShut(dock(f, x), Th.s_load(s2)))'
YG='M.snd(T.Le(Nat.mul(ag, f_owed(f)), hs), St.OneOf({Dr.many(Th.s_due(s2)) == 0n : Nat}, Gb.Young(ladder(ag), Th.s_load(s2))), M.snd(T.Le(ag, 18n), M.Both(T.Le(Nat.mul(ag, f_owed(f)), hs), St.OneOf({Dr.many(Th.s_due(s2)) == 0n : Nat}, Gb.Young(ladder(ag), Th.s_load(s2)))), yg))'
SND=f'waits(Dr.many(Th.s_due(s2)), Th.s_nap(s2), Or.tally({XT}, 2n), {C("two_in_sand")}, Th.lane_nap(f_o(f), f_u(f), 12n, 28n, M.Sand{{}}, s2, {ls}))'
fire='B.fire_of(tick(x))'
wd=lambda q:f'wait_dawn({fire}, c_made(x_{q}(x)), 1n+B.rem5(x_clock(x)), Th.s_room(x_out(x)), dawn_w{q}(f, x, dn))'
seq=['pot_ready(f_t(f), x_a(x), dawn_a(f, x, dn))','pot_ready(f_t(f), x_b(x), dawn_b(f, x, dn))','Inl{{==}}',C('two_warm'),lc,ls,'dawn_out(f, x, dn)',C('two_draw_coal',AX+', fm, cc'),C('two_draw_sand',AX+', fm, cs'),
 'coal_apart(k6, f, x, s6, w6, dawn_pc(f, x, dn), g6)','sand_apart(k2, f, x, s2, w2, dawn_ps(f, x, dn), g2)',
 f'age_dawn(ladder(ag), ladder(1n+ag), s2, Or.tally({XT}, 2n), {YG}, {SND})',
 'seal_dawn(f, x, s2, k2, sand_many(k2, f, x, s2, w2, g2), sand_low(k2, f, x, s2, w2, g2), dawn_ls(f, x, dn), dawn_sand(f, x, dn), dawn_age(f, x, dn))',
 tup(['dawn_fit(f, x, dn)','dawn_lo(f, x, dn)',f'pot_dawn(Th.s_room(x_out(x)), {HELD}, c_left(x_a(x)), c_left(x_b(x)), dawn_pot(f, x, dn))','{==}','Inl{{==}}']),
 wd('a'),wd('b'),'dawn_kept(f, x, dn)',C('two_ord')]
out+='\n# After both feeds the tick can start.'+law('fed_facts',f'Th.Facts({E}, 40n, {Z2}, {XT})',tup([s+'\n   ' for s in seq[:-1]]+seq[-1:]).replace('\n   ,',',\n   '),ex)
out=out.replace('\n# Smelter 0 can\'t put','''
def shut_low(+low: U32, +le: T.Below(low, M.side_gap())) -> {M.open(low, True{}) == False{} : Bool}:
  Th.shut_side(U32.is_lt(M.side_gap(), low), M.side_gap(), low, {==}, le)

# Smelter 0 can\'t put''')
out+='''
def rem_most(n: Nat) -> T.Le(B.rem5(n), 4n):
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
    case 5n+p:
      rem_most(p)

'''
GEAR=['quick','qwide','slow','swide']
out+=f'''# The fields of e are variables here, so that no speed is counted out.
def speed_at(+e1: U32, +o: U32, +e2: U32, +g: U32, +s: U32, +e3: Nat, +v: Nat, +c: Nat, +x: {{o == e1 : U32}}, +y: {{g == e2 : U32}}, +z: {{v == e3 : Nat}}, h: Dr.Speed(o, g, s, v, c)) -> Dr.Speed(e1, e2, s, e3, c):
  %x : Dr.Speed(_, e2, s, e3, c)
  %y : Dr.Speed(o, _, s, e3, c)
  %z : Dr.Speed(o, g, s, _, c)
  h

def step_at(+y: U32, +y1: U32, +z: U32, +z1: U32, +s: U32, +a: {{y == y1 : U32}}, +b: {{z == z1 : U32}}, h: Gb.Step(y, s, z)) -> Gb.Step(y1, s, z1):
  %a : Gb.Step(_, s, z1)
  %b : Gb.Step(y, s, _)
  h

def gear_at(+e: Th.Env, +f: Fix, +ag: Nat, +o: {{f_o(f) == Th.e_o(e) : U32}}, +g: {{f_g(f) == Th.e_g(e) : U32}}, +v: {{f_v(f) == Th.e_v(e) : Nat}}, +u: {{f_u(f) == Th.e_u(e) : Nat}}, +y0: {{ladder(ag) == Th.e_y0(e) : U32}}, +y1: {{ladder(1n+ag) == Th.e_y1(e) : U32}},
  +wd: Dr.Wide(Th.e_o(e), Th.e_v(e), 5n, 12n), +br: Dr.Wide(Th.e_o(e), Th.e_u(e), 12n, 28n), +lag: T.Le(Th.e_lag(e), 5n), +mk: Gb.Marks(Th.e_o(e), Th.e_g(e), Th.e_gg(e), Th.e_qq(e), Th.e_pp(e)), +sd: {{M.side_gap() == Th.e_sg(e) : U32}},
  +fr: T.Le(Nat.add(1n+T.val(Th.e_sg(e)), Nat.mul(8n, Th.e_u(e))), T.val(Th.e_o(e))), +md: M.Both({{M.entry(True{{}}) == Th.e_md(e) : U32}}, Dr.Near(Th.e_o(e), Th.e_md(e), Nat.mul(16n, Th.e_u(e)))), +sh: T.Below(Th.e_y1(e), M.side_gap()),
  +st: Gb.Step(ladder(ag), 18790482, ladder(1n+ag)), +fm: Firm(f)) -> Th.Gear(e):
  {tup(['speed_at(Th.e_o(e), f_o(f), Th.e_g(e), f_g(f), 43003360, Th.e_v(e), f_v(f), 5n, o, g, v, firm_quick(f, fm))','wd','speed_at(Th.e_o(e), f_o(f), Th.e_g(e), f_g(f), 18790482, Th.e_u(e), f_u(f), 12n, o, g, u, firm_slow(f, fm))','br','lag','mk','sd','fr','md','step_at(ladder(ag), Th.e_y0(e), ladder(1n+ag), Th.e_y1(e), 18790482, y0, y1, st)','sh'])}

def gear_dawn(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +ag: Nat, +fm: Firm(f), +a18: T.Le(ag, 18n)) -> Th.Gear({E}):
  gear_at({E}, f, ag, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, firm_qwide(f, fm), firm_swide(f, fm), rem_most(x_clock(x)), firm_marks(f, fm), firm_side(f, fm), firm_far(f, fm), firm_mid(f, fm), shy_19(1n+ag, a18), step_18(ag, a18), fm)

def coal_firm(+f: Fix, +x: Past, +fm: Firm(f), +dn: Dawn(f, x)) -> In.CoalFirm(dock(f, x)):
  {tup(['firm_qwide(f, fm)','Gb.marks_gap(f_o(f), f_g(f), f_gg(f), f_qq(f), f_pp(f), firm_marks(f, fm))','firm_seven(f, fm)','firm_marks(f, fm)','firm_rq(f, fm)','dawn_coal(f, x, dn)','dawn_lc(f, x, dn)','dawn_pc(f, x, dn)','{==}'])}

def sand_firm(+f: Fix, +x: Past, +fm: Firm(f), +dn: Dawn(f, x)) -> In.SandFirm(dock(f, x)):
  {tup(['firm_swide(f, fm)','Gb.marks_gap(f_o(f), f_g(f), f_gg(f), f_qq(f), f_pp(f), firm_marks(f, fm))','firm_teen(f, fm)','firm_marks(f, fm)','firm_rs(f, fm)','dawn_sand(f, x, dn)','dawn_ls(f, x, dn)','dawn_ps(f, x, dn)','{==}'])}
'''
open('../../../model/GateDawn.bend','w').write(out)
