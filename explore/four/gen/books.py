import sys,re; sys.path.insert(0,'/root/w/gen')
three=open('/tmp/three_ThreeDusk.bend').read()
def grab(n): return re.search(r'^def '+re.escape(n)+r'\(.*?\n\n',three,re.S|re.M).group(0)
E='Da.env(f, x, hc, hs, kc, ks)'
P='+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +z: F.Z, +fa: Ff.Facts('+E+', z, Nil{})'
A='f, x, hc, hs, kc, ks, z, fa'; G=f'{E}, z, Nil{{}}'
o=['''import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./FourBoard.bend as F
import ./FourDawn.bend as Da
import ./FourDusk.bend as Du
import ./FourFacts.bend as Ff
import ./FourNight.bend as Fn
import ./FourSums.bend as Su
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The books of a tick of the 24-tile print: Behind.bend's two lines, its reason,
# and the work the dials show. Some general lemmas are those of
# model/ThreeDusk.bend of claude/bend2-three 5a1cb2b.

def coal_on(+f: Da.Fix, +x: Da.Past) -> Nat:
  Nat.add(Nat.mul(Da.f_m(f), Da.coal_of(Da.p_z(x))), Da.p_gc(x))

def sand_on(+f: Da.Fix, +x: Da.Past) -> Nat:
  Nat.add(Nat.mul(Da.f_m(f), Da.sand_of(Da.p_z(x))), Da.p_gs(x))

def coal_top(+f: Da.Fix) -> Nat:
  1n+Nat.mul(Da.f_m(f), 2356n)

def sand_top(+f: Da.Fix) -> Nat:
  1n+Nat.mul(Da.f_m(f), 1276n)

# The credit: all of it is kept, or the print was full and it is at its most.
def Gone(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat) -> Data:
  St.OneOf(T.Le(Nat.add(g, w), Nat.add(h, Nat.mul(k, q))), M.Both({h == Nat.mul(5n, q) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, w)), T.Le(10n, Nat.add(k, x)))))

def gone_or(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, c: (T.Le(Nat.add(g, w), Nat.add(h, Nat.mul(k, q))) & (({h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, w))) & (T.Le(1n+h, q) | T.Le(10n, Nat.add(k, x))))) |
  ({h == Nat.mul(5n, q) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, w)) & T.Le(10n, Nat.add(k, x))))) -> Gone(g, w, q, k, h, x):
  match c:
    case Inl{y}:
      (a, y1) = y
      Inl{a}
    case Inr{y}:
      (a, y1) = y
      (b, d) = y1
      Inr{(a, (b, d))}

def gone_is(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, a: Arr.Arrival(g, w, q, k, h, T.Le(10n, Nat.add(k, x)))) -> Gone(g, w, q, k, h, x):
  (top, c) = a
  gone_or(g, w, q, k, h, x, c)

''',grab('five_of'),grab('low_line'),'''def all_work(+m: Nat, +owed: Nat, +w: Nat, +some: T.Le(4n, w), +fit: T.Le(owed, Nat.mul(4n, m))) -> T.Le(owed, Nat.mul(m, w)):
  A.le_trans(owed, Nat.mul(4n, m), Nat.mul(m, w), fit, (%A.mul_comm(m, 4n) : T.Le(_, Nat.mul(m, w))
    A.mul_le_mul_l(m, 4n, w, some)))

# k items of worth m u and as many steps of work.
def worth_of(+k: Nat, +m: Nat, +u: Nat) -> {Nat.mul(m, Nat.mul(u, k)) == Nat.mul(k, Nat.mul(m, u)) : Nat}:
  %A.mul_comm(Nat.mul(m, u), k) : {Nat.mul(m, Nat.mul(u, k)) == _ : Nat}
  Equal.sym(Nat, Nat.mul(Nat.mul(m, u), k), Nat.mul(m, Nat.mul(u, k)), A.mul_assoc(m, u, k))

def line_sum(+mb: Nat, +mk: Nat, +mc: Nat, +md: Nat, +me: Nat, +g: Nat, +w: Nat, +h: Nat, +a: T.Le(Nat.add(mb, mk), Nat.add(mc, md)), +c: T.Le(Nat.add(g, w), Nat.add(h, mk)), +e: T.Le(md, me)) -> T.Le(Nat.add(Nat.add(mb, g), w), Nat.add(Nat.add(mc, h), me)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{6n}}, T.Plus{T.Plus{T.V{2n}, T.V{7n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.Plus{T.V{7n}, T.V{1n}}}, T.Claim{T.V{3n}, T.V{4n}}], [mb, mk, mc, md, me, g, w, h], (a, (c, (e, Unit{}))), {==})

# b: the ore before, k items came, b2 and d: the ore and the work after.
def line_kept(+m: Nat, +u: Nat, +b: Nat, +k: Nat, +b2: Nat, +d: Nat, +w2: Nat, +g: Nat, +w: Nat, +h: Nat, +a: T.Le(Nat.add(b, Nat.mul(u, k)), Nat.add(b2, d)), +c: T.Le(Nat.add(g, w), Nat.add(h, Nat.mul(k, Nat.mul(m, u)))), +le: T.Le(d, w2)) ->
    T.Le(Nat.add(Nat.add(Nat.mul(m, b), g), w), Nat.add(Nat.add(Nat.mul(m, b2), h), Nat.mul(m, w2))):
  line_sum(Nat.mul(m, b), Nat.mul(m, Nat.mul(u, k)), Nat.mul(m, b2), Nat.mul(m, d), Nat.mul(m, w2), g, w, h,
    (%A.mul_add(m, b, Nat.mul(u, k)) : T.Le(_, Nat.add(Nat.mul(m, b2), Nat.mul(m, d)))
     %A.mul_add(m, b2, d) : T.Le(Nat.mul(m, Nat.add(b, Nat.mul(u, k))), _)
      A.mul_le_mul_l(m, Nat.add(b, Nat.mul(u, k)), Nat.add(b2, d), a)),
    (%Equal.sym(Nat, Nat.mul(m, Nat.mul(u, k)), Nat.mul(k, Nat.mul(m, u)), worth_of(k, m, u)) : T.Le(Nat.add(g, w), Nat.add(h, _))
      c), A.mul_le_mul_l(m, d, w2, le))

# n: what is short of the top without the credit.
def line_full(+m: Nat, +u: Nat, +n: Nat, +b2: Nat, +h: Nat, +some: T.Le(1n, m), +eh: {h == Nat.mul(5n, Nat.mul(m, u)) : Nat}, +le: T.Le(1n+n, b2)) -> T.Le(1n+Nat.mul(m, Nat.add(n, Nat.mul(5n, u))), Nat.add(Nat.mul(m, b2), h)):
  %Equal.sym(Nat, h, Nat.mul(5n, Nat.mul(m, u)), eh) : T.Le(1n+Nat.mul(m, Nat.add(n, Nat.mul(5n, u))), Nat.add(Nat.mul(m, b2), _))
  %Equal.sym(Nat, Nat.mul(5n, Nat.mul(m, u)), Nat.mul(m, Nat.mul(5n, u)), five_of(m, u)) : T.Le(1n+Nat.mul(m, Nat.add(n, Nat.mul(5n, u))), Nat.add(Nat.mul(m, b2), _))
  %Equal.sym(Nat, Nat.mul(m, Nat.add(n, Nat.mul(5n, u))), Nat.add(Nat.mul(m, n), Nat.mul(m, Nat.mul(5n, u))), A.mul_add(m, n, Nat.mul(5n, u))) : T.Le(1n+_, Nat.add(Nat.mul(m, b2), Nat.mul(m, Nat.mul(5n, u))))
  A.add_le_add_r(1n+Nat.mul(m, n), Nat.mul(m, b2), Nat.mul(m, Nat.mul(5n, u)), A.le_trans(1n+Nat.mul(m, n), Nat.add(m, Nat.mul(m, n)), Nat.mul(m, b2), A.add_le_add_r(1n, m, Nat.mul(m, n), some),
    (%A.mul_succ(m, n) : T.Le(_, Nat.mul(m, b2))
      A.mul_le_mul_l(m, 1n+n, b2, le))))

def came_in(+s: Nat, +p: Nat, +x: Nat, +r: Nat, +k: Nat) -> T.Le(Nat.add(Su.coal_all(s, p, x, r), Nat.mul(40n, k)), Su.coal_all(s, p, Nat.add(k, x), r)):
  T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.Times{40n, T.V{4n}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{2n}}}}}, T.V{3n}}}, [], [s, p, x, r, k], Unit{}, {==})

def sand_in(+s: Nat, +p: Nat, +x: Nat, +r: Nat, +k: Nat) -> T.Le(Nat.add(Su.sand_all(s, p, x, r), Nat.mul(20n, k)), Su.sand_all(s, p, Nat.add(k, x), r)):
  T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{2n}}}}}, T.V{3n}}}, [], [s, p, x, r, k], Unit{}, {==})

def coal_still(+b0: Nat, +b1: Nat, +b2: Nat, +d: Nat, +a: T.Le(2161n, b0), +b: T.Le(b0, b1), +c: T.Le(b1, Nat.add(b2, d)), +few: T.Le(d, 4n)) -> T.Le(2157n, b2):
  T.lin(T.Claim{T.K{2157n}, T.V{2n}}, [T.Claim{T.K{2161n}, T.V{0n}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.K{4n}}], [b0, b1, b2, d], (a, (b, (c, (few, Unit{})))), {==})

def sand_still(+b0: Nat, +b1: Nat, +b2: Nat, +d: Nat, +a: T.Le(1181n, b0), +b: T.Le(b0, b1), +c: T.Le(b1, Nat.add(b2, d)), +few: T.Le(d, 4n)) -> T.Le(1177n, b2):
  T.lin(T.Claim{T.K{1177n}, T.V{2n}}, [T.Claim{T.K{1181n}, T.V{0n}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.K{4n}}], [b0, b1, b2, d], (a, (b, (c, (few, Unit{})))), {==})

''']
W=', +w: Nat, +le: T.Le(Ff.dids(z), w)'
for O,ore,p,x_,h,gg,kk,u,n,inn in (('Coal','coal','p','x','hc','p_gc','kc','40n','2156n','came_in'),('Sand','sand','q','y','hs','p_gs','ks','20n','1176n','sand_in')):
    y='Du.dusk(x, z, hc, hs)'; zz='Da.p_z(x)'
    B0=f'Da.{ore}_of({zz})'; B2=f'Da.{ore}_of(z)'; b1=f'Ff.e_{ore[0]}b({E})'; q=f'Da.{ore}_worth(f)'; l='Da.f_owed(f)'; g=f'Da.{gg}(x)'; X=f'F.k_n(F.z_{x_}({zz}))'
    grown=f'{inn}(Ff.{ore}s({zz}), F.k_n(F.z_{p}({zz})), {X}, Ff.lefts({zz}), {kk})'
    ret=f'Be.Line({ore}_on(f, x), {ore}_on(f, {y}), {l}, Nat.mul(Da.f_m(f), w), {ore}_top(f))'
    big=f'Nat.add({B0}, Nat.mul({u}, {kk}))'
    o.append(f'''def line_{ore}({P}, +fm: Da.Firm(f), +dn: Da.Dawn(f, x){W}, c: Gone({g}, {l}, {q}, {kk}, {h}, {X})) -> {ret}:
  match c:
    case Inl{{+a}}:
      Inl{{line_kept(Da.f_m(f), {u}, {B0}, {kk}, {B2}, Ff.dids(z), w, {g}, {l}, {h}, A.le_trans({big}, {b1}, Nat.add({B2}, Ff.dids(z)), {grown}, Du.{ore}_base({A})), a, le)}}
    case Inr{{+y}}:
      Inr{{line_full(Da.f_m(f), {u}, {n}, {B2}, {h}, Da.firm_some(f, fm), M.fst({{{h} == Nat.mul(5n, {q}) : Nat}}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, {q}), Nat.mul({kk}, {q})), Nat.add({g}, {l})), T.Le(10n, Nat.add({kk}, {X}))), y),
        {ore}_still({B0}, {b1}, {B2}, Ff.dids(z), {ore}_first(f, x, {h}, {kk}, fm, dn, M.snd({{{h} == Nat.mul(5n, {q}) : Nat}}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, {q}), Nat.mul({kk}, {q})), Nat.add({g}, {l})), T.Le(10n, Nat.add({kk}, {X}))), y)),
          A.le_trans({B0}, {big}, {b1}, A.le_add_r({B0}, Nat.mul({u}, {kk})), {grown}), Du.{ore}_base({A}), Du.dids_low({A})))}}

''')
    o.insert(-1,f'''def {ore}_first(+f: Da.Fix, +x: Da.Past, +h: Nat, +k: Nat, +fm: Da.Firm(f), +dn: Da.Dawn(f, x), y: M.Both(T.Le(1n+Nat.add(Nat.mul(5n, {q}), Nat.mul(k, {q})), Nat.add({g}, {l})), T.Le(10n, Nat.add(k, {X})))) -> T.Le({"2161n" if ore=="coal" else "1181n"}, {B0}):
  (a, b) = y
  Fn.{ore}_lost(Da.p_b(x), {B0}, {X}, k, Nat.mul(k, {q}), {g}, {l}, {q}, h, Da.small_{ore}(Da.f_m(f), {l}, Da.firm_few(f, fm)), Da.dawn_{ore}_wait(f, x, dn), Da.some_or(k, {q}), Da.dawn_{ore}_top(f, x, dn), a, b)

''')
o.append(f'''def reason_go(+m: Nat, +owed: Nat, +wk: Nat, +w: Nat, +cx: Nat, +sx: Nat, +hc: Nat, +hs: Nat, +le: T.Le(wk, w), +fit: T.Le(owed, Nat.mul(4n, m)), +bc: T.Le(hc, Nat.mul(5n, Nat.mul(m, 40n))), +bs: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), x: Su.Stall(4n, wk, cx, sx)) ->
    Be.Reason(owed, Nat.mul(m, w), Nat.add(Nat.mul(m, cx), hc), 1n+Nat.mul(m, 2356n), Nat.add(Nat.mul(m, sx), hs), 1n+Nat.mul(m, 1276n)):
  match x:
    case Inl{{y}}:
      Inl{{all_work(m, owed, w, A.le_trans(4n, wk, w, y, le), fit)}}
    case Inr{{Inl{{y}}}}:
      Inr{{Inl{{low_line(m, cx, hc, 40n, 2156n, y, bc)}}}}
    case Inr{{Inr{{y}}}}:
      Inr{{Inr{{low_line(m, sx, hs, 20n, 1176n, y, bs)}}}}

def stall_end({P}) -> Su.Stall(4n, Ff.dids(z), Da.coal_of(z), Da.sand_of(z)):
''')
ss=['M.ones(_)' ]
def st(i):
    xs=[f'M.ones(F.p_seen(F.z_{w}(z)))' for w in 'acde']; ys=xs[:i]+['M.ones(_)']+['1n']*(3-i)
    return f'Nat.add({ys[0]}, Nat.add({ys[1]}, Nat.add({ys[2]}, {ys[3]})))'
for i,w in enumerate('acde'): o.append(f'  %Du.seen_{w}({A}) : Su.Stall({st(i)}, Ff.dids(z), Da.coal_of(z), Da.sand_of(z))\n')
o.append(f'''  Ff.f_stall({G}, fa)

def reason_end({P}, +fm: Da.Firm(f){W}, +tc: T.Le(hc, Nat.mul(5n, Da.coal_worth(f))), +ts: T.Le(hs, Nat.mul(5n, Da.sand_worth(f)))) -> Be.Reason(Da.f_owed(f), Nat.mul(Da.f_m(f), w), coal_on(f, Du.dusk(x, z, hc, hs)), coal_top(f), sand_on(f, Du.dusk(x, z, hc, hs)), sand_top(f)):
  reason_go(Da.f_m(f), Da.f_owed(f), Ff.dids(z), w, Da.coal_of(z), Da.sand_of(z), hc, hs, le, Da.firm_few(f, fm), tc, ts, stall_end({A}))

# ---- The dials ----

''')
o.append(grab('ones_most')+grab('is_nom'))
o.append('''# The dial shows the work of a smelter.
def shows(+t: M.Timing, +p: F.Pot, h: Ff.Track(t, p)) -> T.Le(F.p_did(p), M.ones(U32.is_eq(F.p_prog(p), T.pace(t, F.p_from(p))))):
  match h:
    case Inl{y}:
      (a, b) = y
      A.le_trans(F.p_did(p), 0n, M.ones(U32.is_eq(F.p_prog(p), T.pace(t, F.p_from(p)))), A.le_of_eq(F.p_did(p), 0n, a), A.zero_le(M.ones(U32.is_eq(F.p_prog(p), T.pace(t, F.p_from(p))))))
    case Inr{y}:
      (a, y1) = y
      (b, c) = y1
      %Equal.sym(U32, F.p_prog(p), T.pace(t, F.p_from(p)), b) : T.Le(F.p_did(p), M.ones(U32.is_eq(_, T.pace(t, F.p_from(p)))))
      %Equal.sym(Bool, U32.is_eq(T.pace(t, F.p_from(p)), T.pace(t, F.p_from(p))), True{}, M.u32_same(T.pace(t, F.p_from(p)))) : T.Le(F.p_did(p), M.ones(_))
      A.le_of_eq(F.p_did(p), 1n, a)

# With the exact clock it shows no other.
def shows_nom(+p: F.Pot, +c: Cr.Craft(M.Nominal{}, F.p_left(p), F.p_prog(p)), h: Ff.Track(M.Nominal{}, p)) -> T.Le(M.ones(U32.is_eq(F.p_prog(p), T.pace(M.Nominal{}, F.p_from(p)))), F.p_did(p)):
  match h:
    case Inl{y}:
      (a, b) = y
      %b : T.Le(M.ones(U32.is_eq(F.p_prog(p), T.pace(M.Nominal{}, _))), F.p_did(p))
      %Equal.sym(Bool, U32.is_eq(F.p_prog(p), T.pace(M.Nominal{}, F.p_prog(p))), False{}, Cr.craft_still(F.p_left(p), F.p_prog(p), c)) : T.Le(M.ones(_), F.p_did(p))
      A.zero_le(F.p_did(p))
    case Inr{y}:
      (a, b) = y
      %Equal.sym(Nat, F.p_did(p), 1n, a) : T.Le(M.ones(U32.is_eq(F.p_prog(p), T.pace(M.Nominal{}, F.p_from(p)))), _)
      ones_most(U32.is_eq(F.p_prog(p), T.pace(M.Nominal{}, F.p_from(p))))

def shows_by(t: M.Timing, +p: F.Pot, +nom: {M.Nominal{} == t : M.Timing}, +h: Ff.PotOk(t, p)) -> T.Le(M.ones(U32.is_eq(F.p_prog(p), T.pace(t, F.p_from(p)))), F.p_did(p)):
  match t:
    case M.Nominal{}:
      shows_nom(p, Ff.pot_craft(M.Nominal{}, p, h), Ff.pot_track(M.Nominal{}, p, h))
    case M.Float{}:
      Empty.absurd(T.Le(M.ones(U32.is_eq(F.p_prog(p), T.pace(M.Float{}, F.p_from(p)))), F.p_did(p)), A.true_false(Equal.cong(M.Timing, Bool, y => is_nom(y), M.Nominal{}, M.Float{}, nom)))

def sum_up(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, +y: Nat, +z: Nat, +w: Nat, +p: T.Le(a, x), +q: T.Le(b, y), +r: T.Le(c, z), +s: T.Le(d, w)) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.add(x, Nat.add(y, Nat.add(z, Nat.add(w, 0n))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.K{0n}}}}}}, [T.Claim{T.V{0n}, T.V{4n}}, T.Claim{T.V{1n}, T.V{5n}}, T.Claim{T.V{2n}, T.V{6n}}, T.Claim{T.V{3n}, T.V{7n}}], [a, b, c, d, x, y, z, w], (p, (q, (r, (s, Unit{})))), {==})

def sum_down(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, +y: Nat, +z: Nat, +w: Nat, +p: T.Le(x, a), +q: T.Le(y, b), +r: T.Le(z, c), +s: T.Le(w, d)) -> T.Le(Nat.add(x, Nat.add(y, Nat.add(z, Nat.add(w, 0n)))), Nat.add(a, Nat.add(b, Nat.add(c, d)))):
  T.lin(T.Claim{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.K{0n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [T.Claim{T.V{4n}, T.V{0n}}, T.Claim{T.V{5n}, T.V{1n}}, T.Claim{T.V{6n}, T.V{2n}}, T.Claim{T.V{7n}, T.V{3n}}], [a, b, c, d, x, y, z, w], (p, (q, (r, (s, Unit{})))), {==})

''')
now='['+', '.join(f'F.p_prog(F.z_{w}(z))' for w in 'acde')+']'; was='['+', '.join(f'F.p_prog(F.z_{w}(Da.p_z(x)))' for w in 'acde')+']'
dd=', '.join(f'F.p_did(F.z_{w}(z))' for w in 'acde'); sh=', '.join(f'M.ones(U32.is_eq(F.p_prog(F.z_{w}(z)), T.pace(Da.f_t(f), F.p_from(F.z_{w}(z)))))' for w in 'acde')
o.append(f'''# The work the dials show.
def counted(+t: M.Timing, +x: Da.Past, +z: F.Z) -> Nat:
  T.paced(t, {was}, {now})

def work_shown({P}) -> T.Le(Ff.dids(z), counted(Da.f_t(f), x, z)):
  %Ff.f_from({G}, fa) : T.Le(Ff.dids(z), T.paced(Da.f_t(f), _, {now}))
  sum_up({dd}, {sh}, {', '.join(f'shows(Da.f_t(f), F.z_{w}(z), Ff.pot_track(Da.f_t(f), F.z_{w}(z), Ff.f_p{w}({G}, fa)))' for w in 'acde')})

def work_nom({P}, +nom: {{M.Nominal{{}} == Da.f_t(f) : M.Timing}}) -> T.Le(counted(Da.f_t(f), x, z), Ff.dids(z)):
  %Ff.f_from({G}, fa) : T.Le(T.paced(Da.f_t(f), _, {now}), Ff.dids(z))
  sum_down({dd}, {sh}, {', '.join(f'shows_by(Da.f_t(f), F.z_{w}(z), nom, Ff.f_p{w}({G}, fa))' for w in 'acde')})

def work_paid(+x: Da.Past, +z: F.Z, +hc: Nat, +hs: Nat) -> T.Le(Nat.add(Ff.dids(z), Da.p_h0(x)), Nat.add(Nat.mul(40n, F.z_sold(z)), Da.p_h0(Du.dusk(x, z, hc, hs)))):
  %A.add_comm(Da.p_h0(x), Ff.dids(z)) : T.Le(_, Nat.add(Nat.mul(40n, F.z_sold(z)), Da.p_h0(Du.dusk(x, z, hc, hs))))
  Du.paid(Nat.add(Da.p_h0(x), Ff.dids(z)), Nat.mul(40n, F.z_sold(z)), Du.sub_covers(Nat.add(Da.p_h0(x), Ff.dids(z)), Nat.mul(40n, F.z_sold(z)), Nat.is_le(Nat.mul(40n, F.z_sold(z)), Nat.add(Da.p_h0(x), Ff.dids(z))), {{==}}))
''')
s=''.join(o)
open('/home/user/mindustry-wiki/model/FourBooks.bend','w').write(s)
