import sys; sys.path.insert(0,'/root/w/gen')
import re
three=open('/tmp/three_ThreeDusk.bend').read()
def grab(n):
    m=re.search(r'^def '+re.escape(n)+r'\(.*?\n\n',three,re.S|re.M); return m.group(0)
Z='z'; E='Da.env(f, x, hc, hs, kc, ks)'
P='+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts('+E+', z, Nil{})'
A='f, x, hc, hs, kc, ks, z, fa'
G=f'{E}, z, Nil{{}}'
OA=', '.join([f'M.ones(F.p_seen(F.z_{w}(z)))' for w in 'acde']+[f'M.ones(F.k_seen(F.z_{w}(z)))' for w in 'pqxy']+['F.s_nap(F.z_h1(z))','F.s_nap(F.z_h2(z))','F.z_n3(z)','F.z_n4(z)'])
ORD=f'Ff.f_ord({G}, fa)'
o=[]
o.append('''import Base
import ./Arith.bend as A
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FourBelt.bend as Fb
import ./FourBoard.bend as F
import ./FourDawn.bend as Da
import ./FourFacts.bend as Ff
import ./FourNight.bend as Fn
import ./FourOrder.bend as Fo
import ./FourSums.bend as Su
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# The end of a tick of the 24-tile print: what the updates leave is ready for the
# next tick, and the books of the tick. Some general lemmas are those of
# model/ThreeDusk.bend of claude/bend2-three 5a1cb2b.

def dusk(+x: Da.Past, +z: F.Z, +hc: Nat, +hs: Nat) -> Da.Past:
  Da.Past{z, F.after(Da.p_b(x)), List.reverse.go(&2, Nat, F.z_done(z), Nil{}), hc, hs, Nat.sub(Nat.add(Da.p_h0(x), Ff.dids(z)), Nat.mul(40n, F.z_sold(z))), B.later(Da.p_clock(x))}

# ---- The list is done ----

def seat_seen(b: Bool, +done: +List<Nat>, +i: Nat, h: Fo.Seat(Nil{}, done, i, M.ones(b))) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      (a, c) = h
      Empty.absurd({False{} == True{} : Bool}, A.zero_succ(0n, a))

def count_rev(+xs: +List<Nat>, +k: Nat) -> {L.count(List.reverse.go(&2, Nat, xs, Nil{}), k) == L.count(xs, k) : Nat}:
  Equal.trans(Nat, L.count(List.reverse.go(&2, Nat, xs, Nil{}), k), Nat.add(L.count(xs, k), 0n), L.count(xs, k), Or.count_reverse(xs, Nil{}, k), A.add_zero(L.count(xs, k)))

def seat_next(+b: Bool, +done: +List<Nat>, +i: Nat, h: Fo.Seat(Nil{}, done, i, M.ones(b))) -> Fo.Seat(List.reverse.go(&2, Nat, done, Nil{}), Nil{}, i, 0n):
  (a, c) = h
  (Equal.trans(Nat, Nat.add(L.count(List.reverse.go(&2, Nat, done, Nil{}), i), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), i), 1n, A.add_zero(L.count(List.reverse.go(&2, Nat, done, Nil{}), i)),
    Equal.trans(Nat, L.count(List.reverse.go(&2, Nat, done, Nil{}), i), L.count(done, i), 1n, count_rev(done, i), Equal.trans(Nat, L.count(done, i), M.ones(b), 1n, c, a))), {==})

def bed_next(+done: +List<Nat>, +i: Nat, +nap: Nat, +h: Fo.Bed(Nil{}, done, i, nap)) -> Fo.Bed(List.reverse.go(&2, Nat, done, Nil{}), Nil{}, i, nap):
  %Equal.sym(Nat, L.count(List.reverse.go(&2, Nat, done, Nil{}), i), L.count(done, i), count_rev(done, i)) : {Nat.add(Fo.asleep(nap), Nat.add(_, 0n)) == 1n : Nat}
  %Equal.sym(Nat, Nat.add(L.count(done, i), 0n), L.count(done, i), A.add_zero(L.count(done, i))) : {Nat.add(Fo.asleep(nap), _) == 1n : Nat}
  h

def none_rear(d: Dr.Due, +h: {Dr.many(d) == 0n : Nat}) -> {Dr.rear(d) == 0n : Nat}:
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{+e}:
      Empty.absurd({Dr.rear(Dr.D1{e}) == 0n : Nat}, A.zero_succ(0n, Equal.sym(Nat, 1n, 0n, h)))
    case Dr.D2{+e, +f}:
      Empty.absurd({Dr.rear(Dr.D2{e, f}) == 0n : Nat}, A.zero_succ(1n, Equal.sym(Nat, 2n, 0n, h)))
    case Dr.D3{+e, +f, +g}:
      Empty.absurd({Dr.rear(Dr.D3{e, f, g}) == 0n : Nat}, A.zero_succ(2n, Equal.sym(Nat, 3n, 0n, h)))

# A belt is on the next list, or it is empty.
def bed_rear(+n: Nat, +nap: Nat, +d: Dr.Due, +h: {Nat.add(Fo.asleep(nap), Nat.add(n, 0n)) == 1n : Nat}, x: St.OneOf({Dr.many(d) == 0n : Nat}, {nap == 0n : Nat})) -> St.OneOf({n == 1n : Nat}, {Dr.rear(d) == 0n : Nat}):
  match x:
    case Inl{y}:
      Inr{none_rear(d, y)}
    case Inr{+y}:
      Inl{Equal.trans(Nat, n, Nat.add(n, 0n), 1n, Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)), (%y : {Nat.add(Fo.asleep(_), Nat.add(n, 0n)) == 1n : Nat}
        h))}

def span_next(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +n: Nat, +r: Nat, +e: {r == Nat.add(n, 0n) : Nat}, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(0n, n))))), 14n)) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(r, 0n))))), 14n):
  %Equal.sym(Nat, r, Nat.add(n, 0n), e) : T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(_, 0n))))), 14n)
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.K{0n}}, T.K{0n}}}}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.K{14n}}], [a, b, c, d, n], (h, Unit{}), {==})

# ---- The clock ----

''')
def step(c):
    return 'Inr{({==}, ({==}, {==}))}' if c%5==3 else 'Inl{({==}, {==})}'
o.append('def phase_next(c: Nat, +h: T.Le(c, 19n)) -> Fn.Step(Da.fire_at(B.later(c)), Da.phase_at(c), Da.phase_at(B.later(c))):\n  match c:\n'+''.join(f'    case {c}n:\n      {step(c)}\n' for c in range(20))+'    case 20n++j:\n      Empty.absurd(Fn.Step(Da.fire_at(B.later(20n+j)), Da.phase_at(20n+j), Da.phase_at(B.later(20n+j))), A.false_true(h))\n\n')
o.append('def clock_next(c: Nat) -> T.Le(B.later(c), 19n):\n  match c:\n'+''.join(f'    case {c}n:\n      {{==}}\n' for c in range(19))+'    case 19n++j:\n      {==}\n\n')
o.append('''# ---- One smelter ----

def pot_next(+t: M.Timing, +p: F.Pot, +h: Ff.PotOk(t, p)) -> Ff.PotOk(t, Da.fresh_pot(p)):
  (Ff.pot_coal(t, p, h), (Ff.pot_sand(t, p, h), (Ff.pot_craft(t, p, h), Inl{({==}, {==})})))

def left_low(+t: M.Timing, +p: F.Pot, +h: Ff.PotOk(t, p)) -> T.Le(F.p_left(p), 39n):
  Cr.craft_most(t, F.p_left(p), F.p_prog(p), Ff.pot_craft(t, p, h))

def did_one(+t: M.Timing, +p: F.Pot, h: Ff.Track(t, p)) -> T.Le(F.p_did(p), 1n):
  match h:
    case Inl{y}:
      (a, b) = y
      A.le_trans(F.p_did(p), 0n, 1n, A.le_of_eq(F.p_did(p), 0n, a), {==})
    case Inr{y}:
      (a, b) = y
      A.le_of_eq(F.p_did(p), 1n, a)

def four_most(+k: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: T.Le(a, k), +y: T.Le(b, k), +z: T.Le(c, k), +w: T.Le(d, k)) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(4n, k)):
  T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Times{4n, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}, T.Claim{T.V{2n}, T.V{0n}}, T.Claim{T.V{3n}, T.V{0n}}, T.Claim{T.V{4n}, T.V{0n}}], [k, a, b, c, d], (x, (y, (z, (w, Unit{})))), {==})

''')
def D(n,ret,body,extra=''): o.append(f'def {n}({P}{extra}) -> {ret}:\n  {body}\n\n')
idx={'a':0,'c':1,'d':2,'e':3,'p':4,'q':5,'x':11,'y':12}
for w,i in idx.items():
    g='p_seen' if w in 'acde' else 'k_seen'
    D(f'seen_{w}',f'{{F.{g}(F.z_{w}(z)) == True{{}} : Bool}}',f'seat_seen(F.{g}(F.z_{w}(z)), F.z_done(z), {i}n, Fo.ord_seat{i}(Nil{{}}, F.z_done(z), {OA}, {ORD}))')
pt='Da.f_t(f)'
for w in 'acde': D(f'left_{w}',f'T.Le(F.p_left(F.z_{w}(z)), 39n)',f'left_low({pt}, F.z_{w}(z), Ff.f_p{w}({G}, fa))')
D('lefts_low','T.Le(Ff.lefts(z), 156n)','four_most(39n, '+', '.join(f'F.p_left(F.z_{w}(z))' for w in 'acde')+', '+', '.join(f'left_{w}({A})' for w in 'acde')+')')
D('dids_low','T.Le(Ff.dids(z), 4n)','four_most(1n, '+', '.join(f'F.p_did(F.z_{w}(z))' for w in 'acde')+', '+', '.join(f'did_one({pt}, F.z_{w}(z), Ff.pot_track({pt}, F.z_{w}(z), Ff.f_p{w}({G}, fa)))' for w in 'acde')+')')
for O,ore,p,x,h,gg,kk in (('Coal','coal','p','x','hc','p_gc','kc'),('Sand','sand','q','y','hs','p_gs','ks')):
    V='+b: F.Beat, +s: Nat, +p: Nat, +x: Nat, +r: Nat, +d: Nat, +fp: Bool, +fx: Bool, +b0: Nat, +rr: Nat, +rf: Nat'
    o.append(f'''def {ore}_seen({V}, +e1: {{fp == True{{}} : Bool}}, +e2: {{fx == True{{}} : Bool}}, +h: Su.{O}(b, s, p, x, r, d, fp, fx, b0, rr, rf)) -> Su.{O}(b, s, p, x, r, d, True{{}}, True{{}}, b0, rr, rf):
  %e1 : Su.{O}(b, s, p, x, r, d, _, True{{}}, b0, rr, rf)
  %e2 : Su.{O}(b, s, p, x, r, d, fp, _, b0, rr, rf)
  h

''')
    q=f'Da.{ore}_worth(f)'; b0=f'Ff.e_{ore[0]}b({E})'
    args=f'Ff.{ore}s(z), F.k_n(F.z_{p}(z)), F.k_n(F.z_{x}(z)), Ff.lefts(z), Ff.dids(z)'
    rr=f'Nat.add({h}, Fn.uses(Da.p_b(x), Da.f_owed(f)))'
    D(f'{ore}_done',f'Su.{O}(Da.p_b(x), {args}, True{{}}, True{{}}, {b0}, {rr}, Nat.mul(5n, {q}))',
      f'{ore}_seen(Da.p_b(x), {args}, F.k_seen(F.z_{p}(z)), F.k_seen(F.z_{x}(z)), {b0}, {rr}, Nat.mul(5n, {q}), seen_{p}({A}), seen_{x}({A}), Ff.f_{ore}({G}, fa))')
    for nm,dn in (('next',f'Fn.{O}Wait(F.after(Da.p_b(x)), {h}, Da.f_owed(f), {q}, F.k_n(F.z_{x}(z)), Da.{ore}_of(z))'),('last',f'Fn.{O}End(F.after(Da.p_b(x)), Ff.{ore}s(z), F.k_n(F.z_{p}(z)), Ff.lefts(z))')):
        D(f'{ore}_{nm}',dn,f'Fn.{ore}_{nm}(Da.p_b(x), {args}, {b0}, {h}, Da.f_owed(f), {q}, {ore}_done({A}), dids_low({A}))')
    D(f'{ore}_base',f'T.Le({b0}, Nat.add(Da.{ore}_of(z), Ff.dids(z)))',f'Fn.{ore}_base(Da.p_b(x), {args}, {b0}, {rr}, Nat.mul(5n, {q}), True{{}}, True{{}}, {ore}_done({A}))')
    D(f'{ore}_ten',f'M.Both(T.Le(F.k_n(F.z_{p}(z)), 10n), T.Le(F.k_n(F.z_{x}(z)), 10n))',f'Fn.{ore}_ten(Da.p_b(x), {args}, {b0}, {rr}, Nat.mul(5n, {q}), True{{}}, True{{}}, {ore}_done({A}))')
rev='List.reverse.go(&2, Nat, F.z_done(z), Nil{})'
for i,nap in ((8,'F.s_nap(F.z_h1(z))'),(9,'F.s_nap(F.z_h2(z))'),(13,'F.z_n3(z)'),(14,'F.z_n4(z)')):
    D(f'bed_{i}',f'Fo.Bed({rev}, Nil{{}}, {i}n, {nap})',f'bed_next(F.z_done(z), {i}n, {nap}, Fo.ord_bed{i}(Nil{{}}, F.z_done(z), {OA}, {ORD}))')
for side,W,(a,b),h,ln,i in (('west','West','ac','h1','lw',8),('east','East','de','h2','le',9)):
    mm=f'F.p_made(F.z_{a}(z)), F.p_made(F.z_{b}(z)), F.p_left(F.z_{a}(z)), F.p_left(F.z_{b}(z))'; rr=f'Dr.rear(F.s_due(F.z_{h}(z)))'
    fi,ph='Da.fire_at(Da.p_clock(x))','Da.phase_at(Da.p_clock(x))'
    D(f'{side}_seen',f'Fn.Halves({fi}, {ph}, {mm}, 1n, 1n, {rr}, 0n)',f'''%seen_{a}({A}) : Fn.Halves({fi}, {ph}, {mm}, M.ones(_), 1n, {rr}, 0n)
  %seen_{b}({A}) : Fn.Halves({fi}, {ph}, {mm}, M.ones(F.p_seen(F.z_{a}(z))), M.ones(_), {rr}, 0n)
  Ff.f_{side}({G}, fa)''')
    D(f'{side}_next',f'Fn.Halves(Da.fire_at(B.later(Da.p_clock(x))), Da.phase_at(B.later(Da.p_clock(x))), {mm}, 0n, 0n, {rr}, L.count({rev}, {i}n))',
      f'Fn.half_next({fi}, Da.fire_at(B.later(Da.p_clock(x))), {ph}, Da.phase_at(B.later(Da.p_clock(x))), {mm}, {rr}, L.count({rev}, {i}n), {side}_seen({A}), left_{a}({A}), left_{b}({A}), bed_rear(L.count({rev}, {i}n), F.s_nap(F.z_{h}(z)), F.s_due(F.z_{h}(z)), bed_{i}({A}), Fb.lane_nap(Da.f_o(f), Da.f_v(f), F.z_{h}(z), Ff.f_{ln}({G}, fa))), phase_next(Da.p_clock(x), ck))',', +ck: T.Le(Da.p_clock(x), 19n)')
o.append(grab('sub_none')+grab('sub_covers')+grab('paid'))
o.append('''def sold_or(+a: Nat, +b: Nat, x: St.OneOf({Nat.add(b, Nat.sub(a, b)) == a : Nat}, M.Both({Nat.sub(a, b) == 0n : Nat}, T.Le(a, b)))) -> St.OneOf({Nat.add(b, Nat.sub(a, b)) == a : Nat}, {Nat.sub(a, b) == 0n : Nat}):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      (e, le) = y
      Inr{e}

''')
hw='Nat.add(Da.p_h0(x), Ff.dids(z))'; so='Nat.mul(40n, F.z_sold(z))'
bk='Nat.add(F.p_made(F.z_a(z)), F.p_made(F.z_c(z))), Nat.add(F.p_made(F.z_d(z)), F.p_made(F.z_e(z))), Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z)))'
D('books_next',f'Su.Books({pt}, Nat.sub({hw}, {so}), 0n, Ff.lefts(z), 0n, {bk})',f'Fn.books_next({pt}, Da.p_h0(x), Ff.dids(z), Ff.lefts(z), F.z_sold(z), {bk}, Nat.sub({hw}, {so}), Ff.f_books({G}, fa), sold_or({hw}, {so}, sub_covers({hw}, {so}, Nat.is_le({so}, {hw}), {{==}})), lefts_low({A}))')
seats=[f'seat_next(F.{"p_seen" if w in "acde" else "k_seen"}(F.z_{w}(z)), F.z_done(z), {i}n, Fo.ord_seat{i}(Nil{{}}, F.z_done(z), {OA}, {ORD}))' for w,i in idx.items()]+[f'bed_{i}({A})' for i in (8,9,13,14)]+[
  f'Or.all_reverse(~(k => Fo.known(k)), F.z_done(z), Nil{{}}, Fo.ord_alldone(Nil{{}}, F.z_done(z), {OA}, {ORD}), Unit{{}})','Unit{}',
  f'span_next(Fo.asleep(F.s_nap(F.z_h1(z))), Fo.asleep(F.s_nap(F.z_h2(z))), Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)), M.len(F.z_done(z)), M.len({rev}), Fo.len_reverse(F.z_done(z), Nil{{}}), Fo.ord_span(Nil{{}}, F.z_done(z), {OA}, {ORD}))']
tup=lambda xs: xs[0] if len(xs)==1 else f'({xs[0]}, {tup(xs[1:])})'
nil=', '.join(['0n']*8+['F.s_nap(F.z_h1(z))','F.s_nap(F.z_h2(z))','F.z_n3(z)','F.z_n4(z)'])
D('ord_next',f'Fo.Ord({rev}, Nil{{}}, {nil})',tup(seats))
top=f'+tc: T.Le(hc, Nat.mul(5n, Da.coal_worth(f))), +ts: T.Le(hs, Nat.mul(5n, Da.sand_worth(f))), +ck: T.Le(Da.p_clock(x), 19n)'
parts=[f'pot_next({pt}, F.z_{w}(z), Ff.f_p{w}({G}, fa))' for w in 'acde']+[f'coal_{n}({A})' for n in ('last','next','ten')]+['tc']+[f'sand_{n}({A})' for n in ('last','next','ten')]+['ts',f'west_next({A}, ck)',f'east_next({A}, ck)',f'Ff.f_lw({G}, fa)',f'Ff.f_le({G}, fa)',f'books_next({A})',f'ord_next({A})','clock_next(Da.p_clock(x))']
o.append('# The print is ready for the next tick.\n')
D('dusk_dawn','Da.Dawn(f, dusk(x, z, hc, hs))',tup(parts),', '+top)
open('/home/user/mindustry-wiki/model/FourDusk.bend','w').write(''.join(o))
