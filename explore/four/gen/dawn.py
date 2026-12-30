import sys; sys.path.insert(0,'/root/w/gen')
import facts as X
from facts import record,conj,tup,ordargs
from lia import raw,OUT
OUT.clear()
raw('''import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FourBelt.bend as Fb
import ./FourBoard.bend as F
import ./FourFacts.bend as Ff
import ./FourFeed.bend as Fe
import ./FourNight.bend as Fn
import ./FourOrder.bend as Fo
import ./FourSums.bend as Su
import ./Law.bend as L
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# The 24-tile print between two ticks, and the facts of a tick after its feeds.

# What never changes. owed / m: the work a tick asks, o, g, v: the belts.''')
raw(record('Fix',[('t','M.Timing'),('l','B.Luck'),('m','Nat'),('owed','Nat'),('o','U32'),('g','U32'),('v','Nat')]))
raw('''# z: the print as the last tick left it, b: the beat of the tick to come, gc, gs: the
# credit of the two ores, h0: the work done and not yet sold.''')
raw(record('Past',[('z','F.Z'),('b','F.Beat'),('todo','+List<Nat>'),('gc','Nat'),('gs','Nat'),('h0','Nat'),('clock','Nat')]))
raw('''def fresh_pot(+p: F.Pot) -> F.Pot:
  F.Pot{F.p_coal(p), F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), False{}, 0n, F.p_prog(p)}

def fresh_tank(+k: F.Tank) -> F.Tank:
  F.Tank{F.k_n(k), F.k_take(k), F.k_turn(k), False{}}

# Nothing is visited yet.
def fresh(+z: F.Z) -> F.Z:
  F.Z{fresh_pot(F.z_a(z)), fresh_pot(F.z_c(z)), fresh_pot(F.z_d(z)), fresh_pot(F.z_e(z)), fresh_tank(F.z_p(z)), fresh_tank(F.z_q(z)), fresh_tank(F.z_x(z)), fresh_tank(F.z_y(z)),
    F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), F.z_n3(z), F.z_n4(z), Nil{}, 0n}

def dawn(+x: Past) -> F.Z:
  fresh(p_z(x))

def coal_of(+z: F.Z) -> Nat:
  Su.coal_all(Ff.coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), Ff.lefts(z))

def sand_of(+z: F.Z) -> Nat:
  Su.sand_all(Ff.sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), Ff.lefts(z))

def coal_worth(+f: Fix) -> Nat:
  Nat.mul(f_m(f), 40n)

def sand_worth(+f: Fix) -> Nat:
  Nat.mul(f_m(f), 20n)

def fire_at(+c: Nat) -> Bool:
  Nat.is_eq(B.rem5(B.later(c)), 0n)

# Ticks from the tick after clock c to the next offer.
def phase_at(+c: Nat) -> Nat:
  Nat.sub(4n, B.rem5(B.later(c)))

def tick(+x: Past) -> B.Tick:
  B.tick_of(B.later(p_clock(x)), F.had_of(p_b(x)))

# hc, hs: the credit after the feeds, kc, ks: the items that came in.
def env(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat) -> Ff.Env:
  Ff.Env{f_t(f), f_l(f), p_b(x), tick(x), fire_at(p_clock(x)), f_o(f), f_g(f), f_v(f), phase_at(p_clock(x)), p_h0(x),
    Su.coal_all(Ff.coals(p_z(x)), F.k_n(F.z_p(p_z(x))), Nat.add(kc, F.k_n(F.z_x(p_z(x)))), Ff.lefts(p_z(x))), Nat.add(hc, Fn.uses(p_b(x), f_owed(f))), Nat.mul(5n, coal_worth(f)),
    Su.sand_all(Ff.sands(p_z(x)), F.k_n(F.z_q(p_z(x))), Nat.add(ks, F.k_n(F.z_y(p_z(x)))), Ff.lefts(p_z(x))), Nat.add(hs, Fn.uses(p_b(x), f_owed(f))), Nat.mul(5n, sand_worth(f)),
    [F.p_prog(F.z_a(p_z(x))), F.p_prog(F.z_c(p_z(x))), F.p_prog(F.z_d(p_z(x))), F.p_prog(F.z_e(p_z(x)))]}

def fed(+x: Past, +kc: Nat, +g1: B.Sides, +g2: B.Sides, +ks: Nat, +g3: B.Sides, +g4: B.Sides) -> F.Z:
  Fe.grow(En.Sand{}, ks, g3, g4, Fe.grow(En.Coal{}, kc, g1, g2, dawn(x)))
''')
half=lambda p,q,h,i:f'Fn.Halves(fire_at(p_clock(x)), phase_at(p_clock(x)), F.p_made(F.z_{p}(p_z(x))), F.p_made(F.z_{q}(p_z(x))), F.p_left(F.z_{p}(p_z(x))), F.p_left(F.z_{q}(p_z(x))), 0n, 0n, Dr.rear(F.s_due(F.z_{h}(p_z(x)))), L.count(p_todo(x), {i}n))'
z='p_z(x)'
nil=', '.join(['0n']*8+[f'F.s_nap(F.z_h1({z}))',f'F.s_nap(F.z_h2({z}))',f'F.z_n3({z})',f'F.z_n4({z})'])
def ore(o,O,p,x,g):
    s=f'Ff.{o}s({z}), F.k_n(F.z_{p}({z}))'
    return [(f'{o}_end',f'Fn.{O}End(p_b(x), {s}, Ff.lefts({z}))'),(f'{o}_wait',f'Fn.{O}Wait(p_b(x), {g}(x), f_owed(f), {o}_worth(f), F.k_n(F.z_{x}({z})), {o}_of({z}))'),
      (f'{o}_ten',f'M.Both(T.Le(F.k_n(F.z_{p}({z})), 10n), T.Le(F.k_n(F.z_{x}({z})), 10n))'),(f'{o}_top',f'T.Le({g}(x), Nat.mul(5n, {o}_worth(f)))')]
DAWN=[(w,f'Ff.PotOk(f_t(f), fresh_pot(F.z_{w}({z})))') for w in 'acde']+ore('coal','Coal','p','x','p_gc')+ore('sand','Sand','q','y','p_gs')+[
 ('west',half('a','c','h1',8)),('east',half('d','e','h2',9)),('lw',f'Fb.Lane(f_o(f), f_v(f), F.z_h1({z}))'),('le',f'Fb.Lane(f_o(f), f_v(f), F.z_h2({z}))'),
 ('books',f'Su.Books(f_t(f), p_h0(x), 0n, Ff.lefts({z}), 0n, Nat.add(F.p_made(F.z_a({z})), F.p_made(F.z_c({z}))), Nat.add(F.p_made(F.z_d({z})), F.p_made(F.z_e({z}))), Dr.many(F.s_due(F.z_h1({z}))), Dr.many(F.s_due(F.z_h2({z}))))'),
 ('ord',f'Fo.Ord(p_todo(x), Nil{{}}, {nil})'),('clock','T.Le(p_clock(x), 19n)')]
own=lambda t,n:t.replace(f'x: {n}) ->',f'all: {n}) ->').replace(' = x\n',' = all\n')
raw(own(conj('Dawn','+f: Fix, +x: Past','f, x',DAWN,'dawn'),'Dawn(f, x)'))
FIRM=[('fast','Dr.Speed(f_o(f), f_g(f), 43003360, f_v(f), 5n)'),('wide','Dr.Wide(f_o(f), f_v(f), 5n, 12n)'),('some','T.Le(1n, f_m(f))'),('few','T.Le(f_owed(f), Nat.mul(4n, f_m(f)))')]
raw(conj('Firm','+f: Fix','f',FIRM,'firm'))
raw('''def speed_at(+e1: U32, +o: U32, +e2: U32, +g: U32, +s: U32, +e3: Nat, +v: Nat, +c: Nat, +x: {o == e1 : U32}, +y: {g == e2 : U32}, +z: {v == e3 : Nat}, h: Dr.Speed(o, g, s, v, c)) -> Dr.Speed(e1, e2, s, e3, c):
  %x : Dr.Speed(_, e2, s, e3, c)
  %y : Dr.Speed(o, _, s, e3, c)
  %z : Dr.Speed(o, g, s, _, c)
  h

def wide_at(+e1: U32, +o: U32, +e3: Nat, +v: Nat, +c: Nat, +j: Nat, +x: {o == e1 : U32}, +z: {v == e3 : Nat}, h: Dr.Wide(o, v, c, j)) -> Dr.Wide(e1, e3, c, j):
  %x : Dr.Wide(_, e3, c, j)
  %z : Dr.Wide(o, _, c, j)
  h

def gear_at(+e: Ff.Env, +f: Fix, +o: {f_o(f) == Ff.e_o(e) : U32}, +g: {f_g(f) == Ff.e_g(e) : U32}, +v: {f_v(f) == Ff.e_v(e) : Nat}, +fi: {B.fire_of(Ff.e_k(e)) == Ff.e_fire(e) : Bool}, +wa: {B.warm_of(Ff.e_k(e)) == F.had_of(Ff.e_b(e)) : Bool}, +fm: Firm(f)) -> Ff.Gear(e):
  (speed_at(Ff.e_o(e), f_o(f), Ff.e_g(e), f_g(f), 43003360, Ff.e_v(e), f_v(f), 5n, o, g, v, firm_fast(f, fm)), (wide_at(Ff.e_o(e), f_o(f), Ff.e_v(e), f_v(f), 5n, 12n, o, v, firm_wide(f, fm)), (fi, wa)))

def gear_dawn(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +fm: Firm(f)) -> Ff.Gear(env(f, x, hc, hs, kc, ks)):
  gear_at(env(f, x, hc, hs, kc, ks), f, {==}, {==}, {==}, {==}, {==}, fm)

def small_coal(+m: Nat, +w: Nat, +h: T.Le(w, Nat.mul(4n, m))) -> T.Le(Nat.mul(5n, w), Nat.mul(m, 40n)):
  %A.mul_comm(40n, m) : T.Le(Nat.mul(5n, w), _)
  T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{40n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}], [w, m], (h, (h, (h, (h, (h, Unit{}))))), {==})

def small_sand(+m: Nat, +w: Nat, +h: T.Le(w, Nat.mul(4n, m))) -> T.Le(Nat.mul(5n, w), Nat.mul(m, 20n)):
  %A.mul_comm(20n, m) : T.Le(Nat.mul(5n, w), _)
  T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{20n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}], [w, m], (h, (h, (h, (h, (h, Unit{}))))), {==})

# ---- What came ----

def came_is(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, a: Arr.Arrival(g, w, q, k, h, T.Le(10n, Nat.add(k, x)))) -> Fn.Came(g, w, q, k, Nat.mul(k, q), h, x):
  (top, c) = a
  came_or(g, w, q, k, h, x, c)

def came_or(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, c: (T.Le(Nat.add(g, w), Nat.add(h, Nat.mul(k, q))) & (({h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, w))) & (T.Le(1n+h, q) | T.Le(10n, Nat.add(k, x))))) |
  ({h == Nat.mul(5n, q) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, w)) & T.Le(10n, Nat.add(k, x))))) -> Fn.Came(g, w, q, k, Nat.mul(k, q), h, x):
  match c:
    case Inl{y}:
      (a, y1) = y
      (b, d) = y1
      came_some(g, w, q, k, h, x, b)
    case Inr{y}:
      (a, y1) = y
      (b, d) = y1
      Inr{Inr{(a, (b, d))}}

def came_some(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, b: {h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, w))) -> Fn.Came(g, w, q, k, Nat.mul(k, q), h, x):
  match b:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      Inr{Inl{y}}

def some_or(k: Nat, +q: Nat) -> Fn.Some_or(k, q, Nat.mul(k, q)):
  match k:
    case 0n:
      Inl{{==}}
    case 1n++j:
      Inr{A.le_add_r(q, Nat.mul(j, q))}
''')
# order: helper defs first
i=[k for k,o in enumerate(OUT) if 'def came_is' in o][0]
t=OUT[i]; a=t.index('def came_is'); b=t.index('def came_or'); c=t.index('def came_some'); d=t.index('def some_or')
OUT[i]=t[:a]+t[c:d]+t[b:c]+t[a:b]+t[d:]
P='+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f)'
Z1='fed(x, kc, g1, g2, ks, g3, g4)'; E='env(f, x, hc, hs, kc, ks)'
C=f'+cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x({z}))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y({z}))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x({z}))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y({z}))), 10n)'
pa='f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts'
typ=dict(X.FACTS)
import re
def ty(n):
    t=typ[n]
    t=re.sub(r'(?<![\w.])(PotOk|coals|sands|lefts|dids|seens|West|East|e_\w+)(?=\()',r'Ff.\1',t)
    t=re.sub(r'\bz\b(?!_)',Z1,t); t=re.sub(r'(?<![\w.{])e\b(?=[,)])',E,t); return re.sub(r'\btodo\b','p_todo(x)',t)
def part(o,p,x,g,s,k,h,c,t):
    a=f'p_b(x), Ff.{o}s({z}), F.k_n(F.z_{p}({z})), F.k_n(F.z_{x}({z})), Ff.lefts({z})'
    ten=f'dawn_{o}_ten(f, x, dn)'; tt=f'T.Le(F.k_n(F.z_{p}({z})), 10n), T.Le(F.k_n(F.z_{x}({z})), 10n)'
    return f'Fn.{o}_fed({a}, {k}, Nat.mul({k}, {o}_worth(f)), {g}(x), f_owed(f), {o}_worth(f), {h}, small_{o}(f_m(f), f_owed(f), firm_few(f, fm)), dawn_{o}_wait(f, x, dn), {c}, some_or({k}, {o}_worth(f)), dawn_{o}_top(f, x, dn), dawn_{o}_end(f, x, dn), M.fst({tt}, {ten}), {t})'
body={'coal':part('coal','p','x','p_gc','coals','kc','hc','cc','tc'),'sand':part('sand','q','y','p_gs','sands','ks','hs','cs','ts'),
 'stall':'Inl{{==}}','early':f'Fn.coal_calm(p_b(x), Ff.coals({z}), F.k_n(F.z_p({z})), F.k_n(F.z_x({z})), Ff.lefts({z}), kc, dawn_coal_end(f, x, dn), tc)','from':'{==}'}
for w in 'acde': body['p'+w]=f'dawn_{w}(f, x, dn)'
res=[]
for n,_ in X.FACTS:
    b=body.get(n,f'dawn_{n}(f, x, dn)')
    raw(f'def fed_{n}({P}, {C}) -> {ty(n)}:\n  {b}')
    res.append(f'fed_{n}({pa})')
raw(f'''# The facts of FourFacts.bend hold before the first visit.
law fed_facts:
  '''+'\n  '.join('for '+q for q in re.split(r', (?=\+)',P+', '+C))+f'''
  Ff.Facts({E}, {Z1}, p_todo(x))

def fed_facts({pa}):
  {tup(res)}

# 68 visits are enough.
def fed_fuel(+f: Fix, +x: Past, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x)) -> Ff.Fuel(68n, {Z1}, p_todo(x)):
  fuel_most(Fo.asleep(F.s_nap(F.z_h1({z}))), Fo.asleep(F.s_nap(F.z_h2({z}))), Fo.asleep(F.z_n3({z})), Fo.asleep(F.z_n4({z})), M.len(p_todo(x)), Fo.ord_span(p_todo(x), Nil{{}}, {nil}, dawn_ord(f, x, dn)))''')
OUT[-1:]=['''def fuel_most(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +n: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(n, 0n))))), 14n)) -> T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, n)), 68n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.V{4n}}}, T.K{68n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.K{0n}}}}}}, T.K{14n}}, T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.K{0n}}}}}}, T.K{14n}}], [a, b, c, d, n], (h, (h, Unit{})), {==})

''',OUT[-1]]
open('/home/user/mindustry-wiki/model/FourDawn.bend','w').write(''.join(OUT))
