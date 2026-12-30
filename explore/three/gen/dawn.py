# Writes model/ThreeDawn.bend.
import subprocess,sys
def data(name,letter,fields,doc):
    o='%s\ntype %s is Data:\n  %s{%s}\n'%(doc,name,name,', '.join('%s: %s'%f for f in fields))
    for f,t in fields:
        o+='\ndef %s_%s(x: %s) -> %s:\n  match x:\n    case %s{%s}:\n      %s\n'%(letter,f,name,t,name,', '.join(n for n,_ in fields),f)
    return o
def both(name,low,params,args,parts,doc):
    # parts: (name, type). A nested M.Both with a projection for each part.
    body=parts[-1][1]
    for n,t in reversed(parts[:-1]): body='M.Both(%s,\n    %s)'%(t,body)
    o='%s\ndef %s(%s) -> Data:\n  %s\n'%(doc,name,params,body)
    pat=parts[-1][0]+'0'
    for n,t in reversed(parts[:-1]): pat='(%s0, %s)'%(n,pat)
    for n,t in parts:
        o+='\ndef %s_%s(%s, all: %s(%s)) -> %s:\n  %s = all\n  %s0\n'%(low,n,params,name,args,t,pat,n)
    return o
out=[]
out.append('''import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./ThreeIn.bend as In
import ./ThreeRuns.bend as Th
import ./Timing.bend as T

# The 6x3 print between two ticks, and how the feeds lead from there to what
# ThreeRuns.loop_is starts with. explore/three/gen/dawn.py writes this file.

# ---- The state ----
''')
N='Nat'
out.append(data('Cup','c',[('coal',N),('sand',N),('made',N),('prog','U32'),('turn',N),('left',N)],'# A smelter between two ticks.'))
out.append('''def pot(+c: Cup) -> Th.Pot:
  Th.Pot{c_coal(c), c_sand(c), c_made(c), c_prog(c), c_turn(c), c_left(c), False{}, 0n}
''')
out.append(data('Fix','f',[('t','M.Timing'),('l','B.Luck'),('m',N),('owed',N),('o','U32'),('g','U32'),('v',N),('u',N)],'# What never changes: see ThreeRuns.Env.'))
S='Th.Strip'
out.append(data('Past','x',[('a','Cup'),('b','Cup'),('c','Cup'),('f1','B.Sides'),('f2','B.Sides'),('f7','B.Sides'),('coal',S),('sand',S),('out',S),('side',S),('n11',N),('n12',N),('l6',N),('l10',N),('todo','+List<Nat>'),('gc',N),('gs',N),('h0',N),('clock',N),('warm','Bool')],
 '# gc, gs: the credit of the two lines, h0: the work done and not yet sold, todo: the update list.'))
out.append('''# The print as the next tick finds it.
def dawn(+x: Past) -> Th.Z:
  Th.Z{pot(x_a(x)), pot(x_b(x)), pot(x_c(x)), x_f1(x), x_f2(x), x_f7(x), x_coal(x), x_sand(x), x_out(x), x_side(x), x_n11(x), x_n12(x), Nil{}, 0n, False{}, x_l6(x), False{}, x_l10(x)}

def tick(+x: Past) -> B.Tick:
  B.tick_of(B.later(x_clock(x)), x_warm(x))

# hc, hs: the credit after the feeds of the tick.
def env(+f: Fix, +x: Past, +hc: Nat, +hs: Nat) -> Th.Env:
  Th.Env{f_t(f), f_l(f), tick(x), f_m(f), f_owed(f), Nat.add(Nat.mul(f_m(f), Th.coal_x(dawn(x))), x_gc(x)), hc, Nat.add(Nat.mul(f_m(f), Th.sand_x(dawn(x))), x_gs(x)), hs, x_h0(x),
    c_prog(x_a(x)), c_prog(x_b(x)), c_prog(x_c(x)), f_o(f), f_g(f), f_v(f), f_u(f), B.rem5(x_clock(x))}
''')
out.append(both('Ready','ready','+t: M.Timing, +c: Cup','t, c',[('coal','T.Le(c_coal(c), 10n)'),('sand','T.Le(c_sand(c), 10n)'),('craft','Cr.Craft(t, c_left(c), c_prog(c))')],'# A smelter in order.'))
out.append(both('Exit','exit','+k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +spare: Nat, +top: Nat','k, s, l, held, spare, top',[
 ('some','St.OneOf(M.Both(T.Le(1n, Dr.many(Th.s_due(s))), T.Le(1n, Dr.rear(Th.s_due(s)))), M.Both({Dr.many(Th.s_due(s)) == 0n : Nat}, {Th.s_low(s) == M.one() : U32}))'),
 ('time','T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), held), Nat.add(spare, Nat.mul(k, l)))'),
 ('phase','St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, {l == 0n : Nat})'),
 ('lag','T.Le(l, top)')],'# A belt on the way out, see ThreeRuns.Outlet.'))
lst=[]
for i in (0,4,3): lst.append(('has%d'%i,'{Or.tally(x_todo(x), %dn) == 1n : Nat}'%i))
for i,n in ((8,'coal'),(9,'sand'),(6,'out'),(10,'side')): lst.append(('in_'+n,'T.Le(1n, Nat.add(Or.tally(x_todo(x), %dn), Th.nods(Th.s_nap(x_%s(x)))))'%(i,n)))
lst+=[('known','Or.All(~Th.known, x_todo(x))'),('len','T.Le(Nat.add(M.len(x_todo(x)), Th.dozing(dawn(x))), 11n)')]
out.append(both('Listed','listed','+x: Past','x',lst,'# Every smelter is on the update list once, and a belt that is not on it is asleep.'))
lane=lambda n,it,v,c,j:'Th.Lane(f_o(f), f_%s(f), %dn, %dn, M.%s{}, x_%s(x))'%(v,c,j,it,n)
z='dawn(x)'
out.append(both('Dawn','dawn','+f: Fix, +x: Past','f, x',[
 ('a','Ready(f_t(f), x_a(x))'),('b','Ready(f_t(f), x_b(x))'),('c','Ready(f_t(f), x_c(x))'),
 ('coal',lane('coal','Coal','v',5,12)),('sand',lane('sand','Sand','v',5,12)),('out',lane('out','Silicon','v',5,12)),('side',lane('side','Silicon','u',12,28)),
 ('rc','St.Rest(f_owed(f), Nat.mul(f_m(f), 40n), 40n, 1237n, x_gc(x), Th.coal_x(dawn(x)), Dr.rear(Th.s_due(x_coal(x))))'),
 ('lc','{Th.s_low(x_coal(x)) == Dr.lowest(Th.s_load(x_coal(x))) : U32}'),
 ('rs','St.Rest(f_owed(f), Nat.mul(f_m(f), 20n), 20n, 697n, x_gs(x), Th.sand_x(dawn(x)), Dr.rear(Th.s_due(x_sand(x))))'),
 ('ls','{Th.s_low(x_sand(x)) == Dr.lowest(Th.s_load(x_sand(x))) : U32}'),
 ('warm','St.OneOf({x_warm(x) == True{} : Bool}, T.Le(Th.coal_x(dawn(x)), 917n))'),
 ('o6','Exit(2n, x_out(x), x_l6(x), Nat.mul(36n, Nat.add(c_made(x_a(x)), c_made(x_b(x)))), Nat.add(c_left(x_a(x)), c_left(x_b(x))), B.rem5(x_clock(x)))'),
 ('o10','Exit(1n, x_side(x), x_l10(x), Nat.mul(34n, c_made(x_c(x))), c_left(x_c(x)), B.rem5(x_clock(x)))'),
 ('kept','Th.Kept(f_t(f), x_h0(x), 0n, Th.lefts(dawn(x)), Th.silicon(dawn(x)))'),
 ('list','Listed(x)')],'# All that the print keeps between two ticks.'))
out.append(both('Firm','firm','+f: Fix','f',[
 ('quick','Dr.Speed(f_o(f), f_g(f), 43003360, f_v(f), 5n)'),('qwide','Dr.Wide(f_o(f), f_v(f), 5n, 12n)'),
 ('slow','Dr.Speed(f_o(f), f_g(f), 18790482, f_u(f), 12n)'),('swide','Dr.Wide(f_o(f), f_u(f), 12n, 28n)'),
 ('coal','St.Fits(f_m(f), f_owed(f), 40n, 1237n)'),('sand','St.Fits(f_m(f), f_owed(f), 20n, 697n)'),
 ('seven','T.Le(Nat.add(Nat.mul(7n, f_v(f)), T.val(f_g(f))), T.val(f_o(f)))')],'# The belts and the request.'))
aft=subprocess.run([sys.executable,'explore/three/gen/enters.py','after'],capture_output=True,text=True,check=True).stdout
import re
aft=re.sub(r'(?<![\w.])(InGrew|innew_\w+)\(',r'In.\1(',aft)
out.append('# ---- A belt after its feed ----\n\n'+aft)
out.append(r'''def last_rear(n: Nat, +it: M.Item, +i: Nat, +o: U32, +v: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +gr: In.InGrew(it, i, o, v, n, s0, s, woke)) ->
    St.OneOf(M.Both(T.Le(1n, n), T.Le(Dr.rear(Th.s_due(s)), Nat.add(8n, Nat.mul(5n, n)))), T.Le(Dr.rear(Th.s_due(s)), Nat.add(Dr.rear(Th.s_due(s0)), Nat.mul(5n, n)))):
  match n:
    case 0n:
      %Equal.sym(Th.Strip, s, s0, M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr)) : St.OneOf(M.Both(T.Le(1n, 0n), T.Le(Dr.rear(Th.s_due(_)), Nat.add(8n, Nat.mul(5n, 0n)))), T.Le(Dr.rear(Th.s_due(_)), Nat.add(Dr.rear(Th.s_due(s0)), Nat.mul(5n, 0n))))
      Inr{A.le_add_r(Dr.rear(Th.s_due(s0)), 0n)}
    case 1n++m:
      last_more(m, Dr.rear(Th.s_due(s)), Dr.rear(Th.s_due(s0)), In.innew_rear(it, i, o, v, 1n+m, s0, s, woke, gr))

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

def roof_most(d: Dr.Due) -> T.Le(1n+Dr.roof(Dr.many(d), 12n, 5n), 23n):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, h}:
      {==}

def last_of(+n: Nat, +it: M.Item, +i: Nat, +o: U32, +v: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +la: Th.Lane(o, v, 5n, 12n, it, s0), +gr: In.InGrew(it, i, o, v, n, s0, s, woke)) ->
    St.Last(n, Dr.rear(Th.s_due(s0)), Dr.rear(Th.s_due(s))):
  (A.le_trans(n, Dr.many(Th.s_due(s)), 3n, (%Equal.sym(Nat, Dr.many(Th.s_due(s)), Nat.add(Dr.many(Th.s_due(s0)), n), in_many_on(it, i, o, v, n, s0, s, woke, gr)) : T.Le(n, _)
      A.le_add_l(Dr.many(Th.s_due(s0)), n)), many_most(Th.s_due(s))),
    (A.le_trans(Dr.rear(Th.s_due(s)), 1n+Dr.roof(Dr.many(Th.s_due(s)), 12n, 5n), 23n, Th.lane_tall(o, v, 5n, 12n, it, s, in_lane_on(it, i, o, v, n, s0, s, woke, la, gr)), roof_most(Th.s_due(s))),
      last_rear(n, it, i, o, v, s0, s, woke, gr)))

def not_less(+x: Nat, -G: Type, +h: T.Le(1n+x, x)) -> G:
  Empty.absurd(G, A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{0n}}], [x], (h, Unit{}), {==})))

def none_low(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Th.Strip, +ah: Nat, +la: Th.Lane(o, v, c, j, it, s), +in: T.Le(1n, Nat.add(ah, Th.nods(Th.s_nap(s)))), x: St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, {Th.s_nap(s) == 0n : Nat})) ->
    St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(1n, ah)):
  match x:
    case Inl{e}:
      Inl{e}
    case Inr{+e}:
      Inr{(%A.add_zero(ah) : T.Le(1n, _)
        (%e : T.Le(1n, Nat.add(ah, Th.nods(_)))
          in))}

# A belt that holds an item is on the list.
def waits(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Th.Strip, +ah: Nat, +la: Th.Lane(o, v, c, j, it, s), +in: T.Le(1n, Nat.add(ah, Th.nods(Th.s_nap(s))))) ->
    St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(1n, ah)):
  none_low(o, v, c, j, it, s, ah, la, in, Th.lane_nap(o, v, c, j, it, s, la))

def same_low(n: Nat, +it: M.Item, +i: Nat, +o: U32, +v: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +gr: In.InGrew(it, i, o, v, n, s0, s, woke), +lo: {Th.s_low(s0) == Dr.lowest(Th.s_load(s0)) : U32}, +no: {Dr.many(Th.s_due(s)) == 0n : Nat}) ->
    {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}:
  match n:
    case 0n:
      %Equal.sym(Th.Strip, s, s0, M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr)) : {Th.s_low(_) == Dr.lowest(Th.s_load(_)) : U32}
      lo
    case 1n++m:
      Empty.absurd({Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}, A.succ_zero(Nat.add(Dr.many(Th.s_due(s0)), m),
        Equal.trans(Nat, 1n+Nat.add(Dr.many(Th.s_due(s0)), m), Nat.add(Dr.many(Th.s_due(s0)), 1n+m), 0n, Equal.sym(Nat, Nat.add(Dr.many(Th.s_due(s0)), 1n+m), 1n+Nat.add(Dr.many(Th.s_due(s0)), m), A.add_succ(Dr.many(Th.s_due(s0)), m)),
          Equal.trans(Nat, Nat.add(Dr.many(Th.s_due(s0)), 1n+m), Dr.many(Th.s_due(s)), 0n, Equal.sym(Nat, Dr.many(Th.s_due(s)), Nat.add(Dr.many(Th.s_due(s0)), 1n+m), In.innew_many(it, i, o, v, 1n+m, s0, s, woke, gr)), no))))

# With no item on the belt there is no deadline to wait for.
def going_empty(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +e: Nat, +no: {e == 0n : Nat}, x: St.Going(m, owed, q, p, full, a, h, y, 8n, e)) -> St.Going(m, owed, q, p, full, a, h, y, 7n, e):
  (b, op) = x
  (+r, s) = op
  (le, safe) = s
  (b, (r, ((%Equal.sym(Nat, e, 0n, no) : T.Le(_, Nat.add(7n, r))
    A.zero_le(Nat.add(7n, r))), safe)))

def drawing(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Th.Strip, +ahead: Nat, +g: St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, 8n, Dr.rear(Th.s_due(s))),
  low: {Dr.many(Th.s_due(s)) == 0n : Nat} -> {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}, x: St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(1n, ahead))) -> Th.Drawing(e, p, full, a, h, y, s, ahead):
  match x:
    case Inl{+no}:
      Inl{(going_empty(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, Dr.rear(Th.s_due(s)), Th.none_rear(Th.s_due(s), no), g), low(no))}
    case Inr{w}:
      Inr{(g, w)}
''')
# last_more has to stand before last_rear
i=out[-1]
out[-1]=r'''def last_more(+m: Nat, +r: Nat, +r0: Nat, x: St.OneOf(T.Le(r, Nat.add(8n, Nat.mul(5n, 1n+m))), T.Le(r, Nat.add(r0, Nat.mul(5n, 1n+m))))) ->
    St.OneOf(M.Both(T.Le(1n, 1n+m), T.Le(r, Nat.add(8n, Nat.mul(5n, 1n+m)))), T.Le(r, Nat.add(r0, Nat.mul(5n, 1n+m)))):
  match x:
    case Inl{y}:
      Inl{(A.zero_le(m), y)}
    case Inr{y}:
      Inr{y}

'''+i

TW=r'''
# ---- @Name@ ----

def @n@_shut(k: Nat, +o: U32, +v: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +gr: In.InGrew(M.@Name@{}, @B@n, o, v, k, s0, s, woke), x: St.OneOf(T.Le(8n, Dr.rear(Th.s_due(s0))), T.Le(1n+Arr.room(Th.s_load(s)), Arr.room(Th.s_load(s0))))) ->
    T.Le(1n, k) | T.Le(8n, Dr.rear(Th.s_due(s0))):
  match k x:
    case 0n Inl{y}:
      Inr{y}
    case 0n Inr{y}:
      not_less(Arr.room(Th.s_load(s0)), T.Le(1n, 0n) | T.Le(8n, Dr.rear(Th.s_due(s0))), (%M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr) : T.Le(1n+Arr.room(Th.s_load(_)), Arr.room(Th.s_load(s0)))
        y))
    case 1n++m y:
      Inl{A.zero_le(m)}

def @n@_going(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k: Nat, +s: Th.Strip, +woke: Bool, +h: Nat, +fm: Firm(f), +dn: Dawn(f, x), +gr: In.InGrew(M.@Name@{}, @B@n, f_o(f), f_v(f), k, x_@n@(x), s, woke),
  came: Arr.Arrival(x_g@g@(x), f_owed(f), Nat.mul(f_m(f), @p@n), k, h, In.@Name@Shut(In.Dock{env(f, x, hc, hs), dawn(x), x_todo(x)}, Th.s_load(s)))) ->
    St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), @p@n), @p@n, @full@n, Nat.add(Nat.mul(f_m(f), Th.@n@_x(dawn(x))), x_g@g@(x)), h, Nat.add(Th.@n@_x(dawn(x)), Nat.mul(k, @p@n)), 8n, Dr.rear(Th.s_due(s))):
  St.line_fed(f_m(f), f_owed(f), @p@n, @full@n, x_g@g@(x), Th.@n@_x(dawn(x)), Dr.rear(Th.s_due(x_@n@(x))), k, h, Dr.rear(Th.s_due(s)), In.@Name@Shut(In.Dock{env(f, x, hc, hs), dawn(x), x_todo(x)}, Th.s_load(s)),
    firm_@n@(f, fm), dawn_r@g@(f, x, dn), came, last_of(k, M.@Name@{}, @B@n, f_o(f), f_v(f), x_@n@(x), s, woke, dawn_@n@(f, x, dn), gr), y => @n@_shut(k, f_o(f), f_v(f), x_@n@(x), s, woke, gr, y))

# k items more are @p@ k steps of work more.
def @n@_more(+a: Nat, +b: Nat, +c: Nat, +n: Nat, +l: Nat, +k: Nat, +n2: Nat, +is0: {n2 == Nat.add(n, k) : Nat}) ->
    {Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, c, n)), l), Nat.mul(k, @p@n)) == Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, c, n2)), l), 0n) : Nat}:
  %%Equal.sym(Nat, n2, Nat.add(n, k), is0) : {Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, c, n)), l), Nat.mul(k, @p@n)) == Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, c, _)), l), 0n) : Nat}
  %%A.mul_comm(@p@n, k) : {Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, c, n)), l), _) == Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, c, Nat.add(n, k))), l), 0n) : Nat}
  A.le_antisym(Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, c, n)), l), Nat.mul(@p@n, k)), Nat.add(Nat.add(Nat.mul(@p@n, Th.items(a, b, c, Nat.add(n, k))), l), 0n),
    T.lin(T.Claim{@L@, @R@}, [], [a, b, c, n, l, k], Unit{}, {==}), T.lin(T.Claim{@R@, @L@}, [], [a, b, c, n, l, k], Unit{}, {==}))
'''.replace('%%','%')
def it(p,n): return 'T.Times{%sn, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, %s}}}}'%(p,n)
def tw(n,B,g,p,full):
    r=TW
    LL='T.Plus{T.Plus{%s, T.V{4n}}, T.Times{%sn, T.V{5n}}}'%(it(p,'T.V{3n}'),p)
    RR='T.Plus{T.Plus{%s, T.V{4n}}, T.K{0n}}'%it(p,'T.Plus{T.V{3n}, T.V{5n}}')
    for a,b in [('@Name@',n.capitalize()),('@n@',n),('@B@',B),('@g@',g),('@p@',p),('@full@',full),('@L@',LL),('@R@',RR)]: r=r.replace(a,b)
    return r
out.append(tw('coal','8','c','40','1237')+tw('sand','9','s','20','697'))
E='env(f, x, hc, hs)'
Z2='In.with_sand(In.with_coal(dawn(x), s8), s9)'
T2='M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x)))'
P='+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)'
AR='f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9'
NAP='f_o(f), f_v(f), '
n8='in_nap_on(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8, g8)'
n9='in_nap_on(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9, g9)'
def le(a,b,e): return 'A.le_of_eq(%s, %s, %s)'%(a,b,e)
o='''
# ---- The update list after the feeds ----

def pot_ready(+t: M.Timing, +c: Cup, +r: Ready(t, c)) -> Th.PotOk(t, c_prog(c), pot(c)):
  (ready_coal(t, c, r), (ready_sand(t, c, r), (ready_craft(t, c, r), ({==}, {==}))))

def tally_2(+w8: Bool, +w9: Bool, +xs: +List<Nat>, +i: Nat, +n8: {Or.one(8n, i) == 0n : Nat}, +n9: {Or.one(9n, i) == 0n : Nat}) -> {Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i) == Or.tally(xs, i) : Nat}:
  Equal.trans(Nat, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i), Or.tally(M.wake(w8, 8n, xs), i), Or.tally(xs, i), Th.wake_same(w9, M.wake(w8, 8n, xs), 9n, i, n9), Th.wake_same(w8, xs, 8n, i, n8))

def tally_8(+w8: Bool, +w9: Bool, +xs: +List<Nat>) -> {Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), 8n) == Nat.add(Or.tally(xs, 8n), M.ones(w8)) : Nat}:
  Equal.trans(Nat, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), 8n), Or.tally(M.wake(w8, 8n, xs), 8n), Nat.add(Or.tally(xs, 8n), M.ones(w8)), Th.wake_same(w9, M.wake(w8, 8n, xs), 9n, 8n, {==}), Th.wake_more(w8, xs, 8n, {==}))

def tally_9(+w8: Bool, +w9: Bool, +xs: +List<Nat>) -> {Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), 9n) == Nat.add(Or.tally(xs, 9n), M.ones(w9)) : Nat}:
  Equal.trans(Nat, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), 9n), Nat.add(Or.tally(M.wake(w8, 8n, xs), 9n), M.ones(w9)), Nat.add(Or.tally(xs, 9n), M.ones(w9)), Th.wake_more(w9, M.wake(w8, 8n, xs), 9n, {==}),
    Equal.cong(Nat, Nat, n => Nat.add(n, M.ones(w9)), Or.tally(M.wake(w8, 8n, xs), 9n), Or.tally(xs, 9n), Th.wake_same(w8, xs, 8n, 9n, {==})))

def len_2(+w8: Bool, +w9: Bool, +xs: +List<Nat>) -> {M.len(M.wake(w9, 9n, M.wake(w8, 8n, xs))) == Nat.add(Nat.add(M.len(xs), M.ones(w8)), M.ones(w9)) : Nat}:
  Equal.trans(Nat, M.len(M.wake(w9, 9n, M.wake(w8, 8n, xs))), Nat.add(M.len(M.wake(w8, 8n, xs)), M.ones(w9)), Nat.add(Nat.add(M.len(xs), M.ones(w8)), M.ones(w9)), Th.wake_len(w9, M.wake(w8, 8n, xs), 9n),
    Equal.cong(Nat, Nat, n => Nat.add(n, M.ones(w9)), M.len(M.wake(w8, 8n, xs)), Nat.add(M.len(xs), M.ones(w8)), Th.wake_len(w8, xs, 8n)))

# A belt that got on the list by the feed is awake.
def in_moved(+a: Nat, +n: Nat, +w: Nat, +n0: Nat, +b: Nat, +ea: {b == Nat.add(a, w) : Nat}, +en: {Nat.add(n, w) == n0 : Nat}, +in: T.Le(1n, Nat.add(a, n0))) -> T.Le(1n, Nat.add(b, n)):
  T.lin(T.Claim{T.K{1n}, T.Plus{T.V{4n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{4n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{3n}}}], [a, n, w, n0, b],
    (A.le_of_eq(Nat.add(a, w), b, Equal.sym(Nat, b, Nat.add(a, w), ea)), (A.le_of_eq(n0, Nat.add(n, w), Equal.sym(Nat, Nat.add(n, w), n0, en)), (in, Unit{}))), {==})

def len_moved(+len: Nat, +l0: Nat, +a: Nat, +a0: Nat, +wa: Nat, +b: Nat, +b0: Nat, +wb: Nat, +r: Nat, +el: {len == Nat.add(Nat.add(l0, wa), wb) : Nat}, +ea: {Nat.add(a, wa) == a0 : Nat}, +eb: {Nat.add(b, wb) == b0 : Nat},
  +le: T.Le(Nat.add(l0, Nat.add(a0, Nat.add(b0, r))), 11n)) -> T.Le(Nat.add(len, Nat.add(a, Nat.add(b, r))), 11n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{8n}}}}, T.K{11n}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{4n}}, T.V{7n}}}, T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.V{3n}}, T.Claim{T.Plus{T.V{5n}, T.V{7n}}, T.V{6n}},
      T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.Plus{T.V{6n}, T.V{8n}}}}, T.K{11n}}], [len, l0, a, a0, wa, b, b0, wb, r],
    (A.le_of_eq(len, Nat.add(Nat.add(l0, wa), wb), el), (A.le_of_eq(Nat.add(a, wa), a0, ea), (A.le_of_eq(Nat.add(b, wb), b0, eb), (le, Unit{})))), {==})

def fuel_60(+len: Nat, +z: Nat, +le: T.Le(Nat.add(len, z), 11n)) -> T.Le(Nat.add(z, Nat.mul(2n, len)), 60n):
  T.lin(T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{60n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{11n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{11n}}], [len, z], (le, (le, Unit{})), {==})
'''
def d(i,ty): 
    o='\n'
# single facts
def law(n,ty,body,extra='',ex2=''): return '\ndef %s(%s%s) -> %s:\n%s\n'%(n,P,extra,ty,body)
o+=law('two_has0','{Nat.add(Or.tally(%s, 0n), 0n) == 1n : Nat}'%T2,'  two_has(w8, w9, x_todo(x), 0n, {==}, {==}, listed_has0(x, dawn_list(f, x, dn)))')
o=o.replace('\ndef two_has0','''
def two_has(+w8: Bool, +w9: Bool, +xs: +List<Nat>, +i: Nat, +n8: {Or.one(8n, i) == 0n : Nat}, +n9: {Or.one(9n, i) == 0n : Nat}, +is0: {Or.tally(xs, i) == 1n : Nat}) -> {Nat.add(Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i), 0n) == 1n : Nat}:
  %Equal.sym(Nat, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i), Or.tally(xs, i), tally_2(w8, w9, xs, i, n8, n9)) : {Nat.add(_, 0n) == 1n : Nat}
  %Equal.sym(Nat, Or.tally(xs, i), 1n, is0) : {Nat.add(_, 0n) == 1n : Nat}
  {==}

def two_in(+w8: Bool, +w9: Bool, +xs: +List<Nat>, +i: Nat, +n: Nat, +n8: {Or.one(8n, i) == 0n : Nat}, +n9: {Or.one(9n, i) == 0n : Nat}, +in: T.Le(1n, Nat.add(Or.tally(xs, i), n))) -> T.Le(1n, Nat.add(Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i), n)):
  %Equal.sym(Nat, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i), Or.tally(xs, i), tally_2(w8, w9, xs, i, n8, n9)) : T.Le(1n, Nat.add(_, n))
  in

def two_has0''')
for i in ('4','3'): o+=law('two_has'+i,'{Nat.add(Or.tally(%s, %sn), 0n) == 1n : Nat}'%(T2,i),'  two_has(w8, w9, x_todo(x), %sn, {==}, {==}, listed_has%s(x, dawn_list(f, x, dn)))'%(i,i))
for i,n,s,w,nn in (('8','coal','s8','w8',n8),('9','sand','s9','w9',n9)):
    o+=law('two_in_'+n,'T.Le(1n, Nat.add(Or.tally(%s, %sn), Th.nods(Th.s_nap(%s))))'%(T2,i,s),
     '  in_moved(Or.tally(x_todo(x), %sn), Th.nods(Th.s_nap(%s)), M.ones(%s), Th.nods(Th.s_nap(x_%s(x))), Or.tally(%s, %sn), tally_%s(w8, w9, x_todo(x)), %s, listed_in_%s(x, dawn_list(f, x, dn)))'%(i,s,w,n,T2,i,i,nn,n))
for i,n in (('6','out'),('10','side')):
    o+=law('two_in_'+n,'T.Le(1n, Nat.add(Or.tally(%s, %sn), Th.nods(Th.s_nap(x_%s(x)))))'%(T2,i,n),'  two_in(w8, w9, x_todo(x), %sn, Th.nods(Th.s_nap(x_%s(x))), {==}, {==}, listed_in_%s(x, dawn_list(f, x, dn)))'%(i,n,n))
rest='Nat.add(Th.nods(Th.s_nap(x_out(x))), Nat.add(Th.nods(Th.s_nap(x_side(x))), Nat.add(Th.nods(x_n11(x)), Th.nods(x_n12(x)))))'
o+=law('two_len','T.Le(Nat.add(M.len(%s), Th.dozing(%s)), 11n)'%(T2,Z2),'  len_moved(M.len(%s), M.len(x_todo(x)), Th.nods(Th.s_nap(s8)), Th.nods(Th.s_nap(x_coal(x))), M.ones(w8), Th.nods(Th.s_nap(s9)), Th.nods(Th.s_nap(x_sand(x))), M.ones(w9), %s, len_2(w8, w9, x_todo(x)), %s, %s, listed_len(x, dawn_list(f, x, dn)))'%(T2,rest,n8,n9))
L=lambda n:'%s(%s)'%(n,AR)
o+=law('two_ord','Th.Ord(60n, %s, %s)'%(Z2,T2),'  ({==}, (%s, ({==}, (%s, ({==}, (%s, (%s, (%s, (%s, (%s, (Th.wake_all(w9, M.wake(w8, 8n, x_todo(x)), 9n, Th.wake_all(w8, x_todo(x), 8n, listed_known(x, dawn_list(f, x, dn)), {==}), {==}), (Unit{}, (%s, fuel_60(M.len(%s), Th.dozing(%s), %s))))))))))))))'%(L('two_has0'),L('two_has4'),L('two_has3'),L('two_in_coal'),L('two_in_sand'),L('two_in_out'),L('two_in_side'),L('two_len'),T2,Z2,L('two_len')))
o+='''
# ---- The other facts ----

def timer_dawn(fire: Bool, +made: Nat, +v: Bool, +rear: Nat) -> Th.Timer(fire, False{}, made, v, rear):
  match fire:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

def phase_dawn(+l: Nat, +many: Nat, +ahead: Nat, x: St.OneOf({many == 0n : Nat}, {l == 0n : Nat}), y: St.OneOf({many == 0n : Nat}, T.Le(1n, ahead))) -> Th.Phase(False{}, l, many, ahead):
  match x y:
    case Inl{a} b:
      Inl{a}
    case Inr{a} Inl{b}:
      Inl{b}
    case Inr{a} Inr{b}:
      Inr{(a, b)}

def exit_dawn(+e: Th.Env, +k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +spare: Nat, +ahead: Nat, +x: Exit(k, s, l, held, spare, Th.e_lag(e)), y: St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(1n, ahead))) ->
    Th.Outlet(e, k, s, False{}, l, held, Nat.add(spare, 0n), ahead):
  (exit_some(k, s, l, held, spare, Th.e_lag(e), x), (exit_more(k, Nat.mul(k, Dr.rear(Th.s_due(s))), held, spare, Nat.mul(k, l), exit_time(k, s, l, held, spare, Th.e_lag(e), x)),
    (phase_dawn(l, Dr.many(Th.s_due(s)), ahead, exit_phase(k, s, l, held, spare, Th.e_lag(e), x), y), exit_lag(k, s, l, held, spare, Th.e_lag(e), x))))

def warm_dawn(-W: Data, +x: Nat, +k: Nat, +y: Nat, +few: T.Le(k, 3n), +is0: {Nat.add(x, Nat.mul(k, 40n)) == Nat.add(y, 0n) : Nat}, h: St.OneOf(W, T.Le(x, 917n))) -> St.OneOf(W, T.Le(y, 1037n)):
  match h:
    case Inl{w}:
      Inl{w}
    case Inr{w}:
      Inr{warm_least(x, Nat.mul(k, 40n), y, A.mul_le_mul_r(k, 3n, 40n, few), is0, w)}
'''
o=o.replace('\ndef exit_dawn(','''
def exit_more(+k: Nat, +r: Nat, +held: Nat, +spare: Nat, +l: Nat, +h: T.Le(Nat.add(r, held), Nat.add(spare, l))) -> T.Le(Nat.add(r, Nat.add(held, Nat.mul(k, 0n))), Nat.add(Nat.add(spare, 0n), l)):
  %Equal.sym(Nat, Nat.mul(k, 0n), 0n, A.mul_zero(k)) : T.Le(Nat.add(r, Nat.add(held, _)), Nat.add(Nat.add(spare, 0n), l))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [r, held, spare, l], (h, Unit{}), {==})

def exit_dawn(''').replace('\ndef warm_dawn(','''
def warm_least(+x: Nat, +j: Nat, +y: Nat, +few: T.Le(j, 120n), +is0: {Nat.add(x, j) == Nat.add(y, 0n) : Nat}, +w: T.Le(x, 917n)) -> T.Le(y, 1037n):
  +e = {(%A.add_zero(y) : {Nat.add(x, j) == _ : Nat}
    is0) : {Nat.add(x, j) == y : Nat}}
  %e : T.Le(_, 1037n)
  A.add_le_add(x, 917n, j, 120n, w, few)

def warm_dawn(''')
def items(n,s): return ', '.join(['c_%s(x_%s(x))'%(n,q) for q in 'abc'])
def morefn(n,s,k,gr,B): return '%s_more(%s, Dr.many(Th.s_due(x_%s(x))), Th.lefts(dawn(x)), %s, Dr.many(Th.s_due(%s)), in_many_on(M.%s{}, %sn, f_o(f), f_v(f), %s, x_%s(x), %s, w%s, %s))'%(n,items(n,s),n,k,s,n.capitalize(),B,k,n,s,B,gr)
def draw(n,s,k,gr,B,g,p,full,h):
    al={'coal':'e_ac','sand':'e_as_'}[n]
    ty='Th.Drawing(%s, %sn, %sn, Th.%s(%s), %s, Nat.add(Th.%s_x(%s), Th.works(%s)), %s, Or.tally(%s, %sn))'%(E,p,full,al,E,h,n,Z2,Z2,s,T2,B)
    ex=', +fm: Firm(f), came: Arr.Arrival(x_g%s(x), f_owed(f), Nat.mul(f_m(f), %sn), %s, %s, In.%sShut(In.Dock{%s, dawn(x), x_todo(x)}, Th.s_load(%s)))'%(g,p,k,h,n.capitalize(),E,s)
    lane='in_lane_on(M.%s{}, %sn, f_o(f), f_v(f), %s, x_%s(x), %s, w%s, dawn_%s(f, x, dn), %s)'%(n.capitalize(),B,k,n,s,B,n,gr)
    b='  drawing(%s, %sn, %sn, Th.%s(%s), %s, Nat.add(Th.%s_x(%s), Th.works(%s)), %s, Or.tally(%s, %sn),\n'%(E,p,full,al,E,h,n,Z2,Z2,s,T2,B)
    b+='    (%%%s : St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), %sn), %sn, %sn, Nat.add(Nat.mul(f_m(f), Th.%s_x(dawn(x))), x_g%s(x)), %s, _, 8n, Dr.rear(Th.s_due(%s)))\n      %s_going(f, x, hc, hs, %s, %s, w%s, %s, fm, dn, %s, came)),\n'%(morefn(n,s,k,gr,B),p,p,full,n,g,h,s,n,k,s,B,h,gr)
    b+='    no => same_low(%s, M.%s{}, %sn, f_o(f), f_v(f), x_%s(x), %s, w%s, %s, dawn_l%s(f, x, dn), no),\n'%(k,n.capitalize(),B,n,s,B,gr,g)
    b+='    waits(f_o(f), f_v(f), 5n, 12n, M.%s{}, %s, Or.tally(%s, %sn), %s, two_in_%s(%s)))'%(n.capitalize(),s,T2,B,lane,n,AR)
    return law('two_draw_'+n,ty,b,ex),lane,ex
d8,l8,ex8=draw('coal','s8','k8','g8','8','c','40','1237','hc')
d9,l9,ex9=draw('sand','s9','k9','g9','9','s','20','697','hs')
o+=d8+d9
wt=lambda n,B,v,c,j:'waits(f_o(f), f_%s(f), %dn, %dn, M.Silicon{}, x_%s(x), Or.tally(%s, %sn), dawn_%s(f, x, dn), two_in_%s(%s))'%(v,c,j,n,T2,B,n,n,AR)
o+=law('two_out','Th.Outlet(%s, 2n, x_out(x), False{}, x_l6(x), Nat.mul(36n, Nat.add(c_made(x_a(x)), c_made(x_b(x)))), Nat.add(Nat.add(c_left(x_a(x)), c_left(x_b(x))), 0n), Or.tally(%s, 6n))'%(E,T2),
 '  exit_dawn(%s, 2n, x_out(x), x_l6(x), Nat.mul(36n, Nat.add(c_made(x_a(x)), c_made(x_b(x)))), Nat.add(c_left(x_a(x)), c_left(x_b(x))), Or.tally(%s, 6n), dawn_o6(f, x, dn), %s)'%(E,T2,wt('out','6','v',5,12)))
o+=law('two_side','Th.Outlet(%s, 1n, x_side(x), False{}, x_l10(x), Nat.mul(34n, c_made(x_c(x))), Nat.add(c_left(x_c(x)), 0n), Or.tally(%s, 10n))'%(E,T2),
 '  exit_dawn(%s, 1n, x_side(x), x_l10(x), Nat.mul(34n, c_made(x_c(x))), c_left(x_c(x)), Or.tally(%s, 10n), dawn_o10(f, x, dn), %s)'%(E,T2,wt('side','10','u',12,28)))
fire='B.fire_of(tick(x))'
o+=law('two_warm','St.OneOf({B.warm_of(tick(x)) == True{} : Bool}, T.Le(Th.coal_x(%s), 1037n))'%Z2,'  warm_dawn({x_warm(x) == True{} : Bool}, Th.coal_x(dawn(x)), k8, Th.coal_x(%s), M.fst(T.Le(k8, 3n), M.Both(T.Le(Dr.rear(Th.s_due(s8)), 23n), St.OneOf(M.Both(T.Le(1n, k8), T.Le(Dr.rear(Th.s_due(s8)), Nat.add(8n, Nat.mul(5n, k8)))), T.Le(Dr.rear(Th.s_due(s8)), Nat.add(Dr.rear(Th.s_due(x_coal(x))), Nat.mul(5n, k8))))), last_of(k8, M.Coal{}, 8n, f_o(f), f_v(f), x_coal(x), s8, w8, dawn_coal(f, x, dn), g8)), %s, dawn_warm(f, x, dn))'%(Z2,morefn('coal','s8','k8','g8','8')))
ex=', +fm: Firm(f), cc: Arr.Arrival(x_gc(x), f_owed(f), Nat.mul(f_m(f), 40n), k8, hc, In.CoalShut(In.Dock{%s, dawn(x), x_todo(x)}, Th.s_load(s8))), cs: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), k9, hs, In.SandShut(In.Dock{%s, dawn(x), x_todo(x)}, Th.s_load(s9)))'%(E,E)
pr=lambda q:'pot_ready(f_t(f), x_%s(x), dawn_%s(f, x, dn))'%(q,q)
seq=[pr('a'),pr('b'),pr('c'),'Inl{{==}}',L('two_warm'),l8,l9,'dawn_out(f, x, dn)','dawn_side(f, x, dn)','two_draw_coal(%s, fm, cc)'%AR,'two_draw_sand(%s, fm, cs)'%AR,L('two_out'),L('two_side'),
 'timer_dawn(%s, c_made(x_a(x)), False{}, Dr.rear(Th.s_due(x_out(x))))'%fire,'timer_dawn(%s, c_made(x_b(x)), False{}, Dr.rear(Th.s_due(x_out(x))))'%fire,'timer_dawn(%s, c_made(x_c(x)), False{}, Dr.rear(Th.s_due(x_side(x))))'%fire,'dawn_kept(f, x, dn)',L('two_ord')]
t=seq[-1]
for q in reversed(seq[:-1]): t='(%s,\n    %s)'%(q,t)
o+='''
# After both feeds the tick can start.'''+law('fed_facts','Th.Facts(%s, 60n, %s, %s)'%(E,Z2,T2),'  '+t,ex)
o+='''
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

# The fields of e are variables here, so that no speed is counted out.
def speed_at(+e1: U32, +o: U32, +e2: U32, +g: U32, +s: U32, +e3: Nat, +v: Nat, +c: Nat, +x: {o == e1 : U32}, +y: {g == e2 : U32}, +z: {v == e3 : Nat}, h: Dr.Speed(o, g, s, v, c)) -> Dr.Speed(e1, e2, s, e3, c):
  %x : Dr.Speed(_, e2, s, e3, c)
  %y : Dr.Speed(o, _, s, e3, c)
  %z : Dr.Speed(o, g, s, _, c)
  h

def wide_at(+e1: U32, +o: U32, +e3: Nat, +v: Nat, +c: Nat, +j: Nat, +x: {o == e1 : U32}, +z: {v == e3 : Nat}, h: Dr.Wide(o, v, c, j)) -> Dr.Wide(e1, e3, c, j):
  %x : Dr.Wide(_, e3, c, j)
  %z : Dr.Wide(o, _, c, j)
  h

def fits_at(+e1: Nat, +m: Nat, +e2: Nat, +w: Nat, +p: Nat, +full: Nat, +x: {m == e1 : Nat}, +y: {w == e2 : Nat}, h: St.Fits(m, w, p, full)) -> St.Fits(e1, e2, p, full):
  %x : St.Fits(_, e2, p, full)
  %y : St.Fits(m, _, p, full)
  h

def gear_at(+e: Th.Env, +f: Fix, +o: {f_o(f) == Th.e_o(e) : U32}, +g: {f_g(f) == Th.e_g(e) : U32}, +v: {f_v(f) == Th.e_v(e) : Nat}, +u: {f_u(f) == Th.e_u(e) : Nat}, +m: {f_m(f) == Th.e_m(e) : Nat}, +w: {f_owed(f) == Th.e_owed(e) : Nat},
  +lag: T.Le(Th.e_lag(e), 4n), +fm: Firm(f)) -> Th.Gear(e):
  (speed_at(Th.e_o(e), f_o(f), Th.e_g(e), f_g(f), 43003360, Th.e_v(e), f_v(f), 5n, o, g, v, firm_quick(f, fm)), (wide_at(Th.e_o(e), f_o(f), Th.e_v(e), f_v(f), 5n, 12n, o, v, firm_qwide(f, fm)),
    (speed_at(Th.e_o(e), f_o(f), Th.e_g(e), f_g(f), 18790482, Th.e_u(e), f_u(f), 12n, o, g, u, firm_slow(f, fm)), (wide_at(Th.e_o(e), f_o(f), Th.e_u(e), f_u(f), 12n, 28n, o, u, firm_swide(f, fm)),
      (lag, (fits_at(Th.e_m(e), f_m(f), Th.e_owed(e), f_owed(f), 40n, 1237n, m, w, firm_coal(f, fm)), fits_at(Th.e_m(e), f_m(f), Th.e_owed(e), f_owed(f), 20n, 697n, m, w, firm_sand(f, fm))))))))

def gear_dawn(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +fm: Firm(f)) -> Th.Gear(env(f, x, hc, hs)):
  gear_at(env(f, x, hc, hs), f, {==}, {==}, {==}, {==}, {==}, {==}, rem_most(x_clock(x)), fm)
'''
out.append(o)
open('model/ThreeDawn.bend','w').write('\n'.join(out))
