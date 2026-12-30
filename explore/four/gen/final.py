import re
s=open('/tmp/three_ThreeAny.bend').read()
def grab(n):
    m=re.search(r'^(?:def|law) '+re.escape(n)+r'\(.*?(?=\n\n|\Z)',s,re.S|re.M); return m.group(0)+'\n\n'
def ad(t):
    t=t.replace('477n','556n').replace('90n','120n').replace('Th.plant','F.plant').replace('Da.x_','Da.p_').replace('G.three()','Pr.four()').replace('three_by','four_by').replace('three_full','four_full').replace('Du.is_nom','Bo.is_nom')
    # one belt only
    t=t.replace(', +u: Nat','').replace(', v, u, ',', v, ').replace(', v, u)',', v)').replace(', v, u}',', v}')
    t=re.sub(r', \+sb: Fe\.Belt\(o, g, 18790482, u, 12n, 28n\), \+seven: T\.Le\(Nat\.add\(Nat\.mul\(7n, v\), T\.val\(g\)\), T\.val\(o\)\)','',t)
    return t.replace('qb, sb, seven','qb')
o='''import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Cycle.bend as C
import ./Drift.bend as Dr
import ./FourBoard.bend as F
import ./FourBooks.bend as Bo
import ./FourDawn.bend as Da
import ./FourFacts.bend as Ff
import ./FourNight.bend as Fn
import ./FourPour.bend as Po
import ./FourPrint.bend as Pr
import ./FourRide.bend as Ri
import ./FourStart.bend as Go
import ./FourSums.bend as Su
import ./FourTick.bend as Tk
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Stock.bend as St
import ./Table.bend as Tb
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# The 6x4 of 24 tiles and cost 310 with four smelters (FourPrint.four) keeps up at
# every rate up to 6 silicon a second, however unevenly coal and sand come: the
# law four_any, with nothing left open. After model/ThreeAny.bend of
# claude/bend2-three 5a1cb2b.

# ---- The silicon in the print ----

def few_items(d: Dr.Due) -> T.Le(Dr.many(d), 3n):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, h}:
      {==}

def halves_few(+fire: Bool, +f1: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +rear: Nat, +tl: Nat, h: Fn.Halves(fire, f1, m, n, l, k, 0n, 0n, rear, tl), +ll: T.Le(l, 39n), +kk: T.Le(k, 39n)) -> T.Le(Nat.add(m, n), 2n):
  (+u, +x) = h
  Fn.half_few(fire, f1, m, n, l, k, rear, tl, u, x, ll, kk)

def left_low(+t: M.Timing, +p: F.Pot, +h: Ff.PotOk(t, Da.fresh_pot(p))) -> T.Le(F.p_left(p), 39n):
  Cr.craft_most(t, F.p_left(p), F.p_prog(p), Ff.pot_craft(t, Da.fresh_pot(p), h))

def kept_low(t: M.Timing, +k0: Nat, +r: Nat, +m1: Nat, +m2: Nat, +n1: Nat, +n2: Nat, +nom: {t == M.Nominal{} : M.Timing}, +b: Su.Books(t, k0, 0n, r, 0n, m1, m2, n1, n2), +a: T.Le(m1, 2n), +c: T.Le(m2, 2n), +e: T.Le(n1, 3n), +f: T.Le(n2, 3n)) -> T.Le(k0, 556n):
  match t:
    case M.Float{}:
      Empty.absurd(T.Le(k0, 556n), A.false_true(Equal.cong(M.Timing, Bool, y => Bo.is_nom(y), M.Float{}, M.Nominal{}, nom)))
    case M.Nominal{}:
      Fn.books_most(k0, r, m1, m2, n1, n2, b, a, c, e, f)

'''
def hv(a,b,h,i,nm):
    pz='Da.p_z(x)'
    return (f'halves_few(Da.fire_at(Da.p_clock(x)), Da.phase_at(Da.p_clock(x)), F.p_made(F.z_{a}({pz})), F.p_made(F.z_{b}({pz})), F.p_left(F.z_{a}({pz})), F.p_left(F.z_{b}({pz})), Dr.rear(F.s_due(F.z_{h}({pz}))), L.count(Da.p_todo(x), {i}n), Da.dawn_{nm}(f, x, dn),'
     f' left_low(Da.f_t(f), F.z_{a}({pz}), Da.dawn_{a}(f, x, dn)), left_low(Da.f_t(f), F.z_{b}({pz}), Da.dawn_{b}(f, x, dn)))')
pz='Da.p_z(x)'
o+=f'''def ride_done(a: Ri.Aim, g: Ri.Mind, r: Ri.Ride, +i: Ri.Inv(M.Nominal{{}}, a, g, r)) -> T.Le(Ri.done_on(a, g, r), 556n):
  match a g r:
    case Ri.Aim{{+f, +n, +p, +b, +q}} Ri.Mind{{+x, +l, +dc, +m, +ds, +c, +d}} Ri.Ride{{+w, +pl, +s}}:
      (et, i1) = i
      (ep, i2) = i1
      (es, i3) = i2
      (fm, i4) = i3
      (lv, i5) = i4
      (+dn, i6) = i5
      kept_low(Da.f_t(f), Da.p_h0(x), Ff.lefts({pz}), Nat.add(F.p_made(F.z_a({pz})), F.p_made(F.z_c({pz}))), Nat.add(F.p_made(F.z_d({pz})), F.p_made(F.z_e({pz}))), Dr.many(F.s_due(F.z_h1({pz}))), Dr.many(F.s_due(F.z_h2({pz}))), et, Da.dawn_books(f, x, dn),
        {hv('a','c','h1',8,'west')},
        {hv('d','e','h2',9,'east')}, few_items(F.s_due(F.z_h1({pz}))), few_items(F.s_due(F.z_h2({pz}))))

# ---- All ticks ----

'''
o+=grab('coal_ok')+'''def sand_ok(+a: Ri.Aim) -> T.Le(Ri.sand_most(a), Ri.coal_most(a)):
  A.mul_le_mul_l(Ri.part(a), 1276n, 2356n, {==})

'''
for n in ('ride_behind','ride_sells'): o+=ad(grab(n))
o+='# ---- From work to silicon a second ----\n\n'
for n in ('one_times','silicon_least','labour_least','silicon_from','labour_from'): o+=ad(grab(n))
o+='''# ---- The start ----

def new_pot() -> F.Pot:
  F.Pot{0n, 0n, 0n, 0, 0n, 39n, False{}, 0n, 0}

def new_tank() -> F.Tank:
  F.Tank{0n, M.Sand{}, 0n, False{}}

def new_strip() -> F.Strip:
  F.Strip{M.Empty{}, M.one(), 0n, Dr.D0{}}

def new_sides() -> B.Sides:
  B.Sides{False{}, False{}, False{}, False{}}

def new_past() -> Da.Past:
  Da.Past{F.Z{new_pot(), new_pot(), new_pot(), new_pot(), new_tank(), new_tank(), new_tank(), new_tank(), new_sides(), new_sides(), new_strip(), new_strip(), 0n, 0n, Nil{}, 0n}, F.Cold{},
    [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 11n, 12n, 13n, 14n, 15n, 16n], 0n, 0n, 0n, 0n}

'''+grab('craft_new')+'''def pot_new(+t: M.Timing) -> Ff.PotOk(t, new_pot()):
  ({==}, ({==}, (craft_new(t), Inl{({==}, {==})})))

def books_new(t: M.Timing) -> Su.Books(t, 0n, 0n, 156n, 0n, 0n, 0n, 0n, 0n):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      {==}

def coal_new(+m: Nat, +l: Nat, +h: T.Le(l, Nat.mul(4n, m))) -> T.Le(Nat.mul(3n, l), Nat.mul(5n, Nat.mul(m, 40n))):
  %A.mul_comm(40n, m) : T.Le(Nat.mul(3n, l), Nat.mul(5n, _))
  T.lin(T.Claim{T.Times{3n, T.V{1n}}, T.Times{5n, T.Times{40n, T.V{0n}}}}, [HYPS], [m, l], (h, (h, (h, Unit{}))), {==})

def sand_new(+m: Nat, +l: Nat, +h: T.Le(l, Nat.mul(4n, m))) -> T.Le(Nat.mul(3n, l), Nat.mul(5n, Nat.mul(m, 20n))):
  %A.mul_comm(20n, m) : T.Le(Nat.mul(3n, l), Nat.mul(5n, _))
  T.lin(T.Claim{T.Times{3n, T.V{1n}}, T.Times{5n, T.Times{20n, T.V{0n}}}}, [HYPS], [m, l], (h, (h, (h, Unit{}))), {==})

def half_new() -> Fn.Halves(False{}, 3n, 0n, 0n, 39n, 39n, 0n, 0n, 0n, 1n):
  (0n, ({==}, Inl{{==}}))

def lane_new(+o: U32, +v: Nat) -> Fb.Lane(o, v, new_strip()):
  (Unit{}, ({==}, (Inl{{==}}, Inl{{==}})))

def seat_new() -> M.Both({1n == 1n : Nat}, {0n == 0n : Nat}):
  ({==}, {==})

def ord_new() -> Fo.Ord(Da.p_todo(new_past()), Nil{}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n):
  (seat_new(), (seat_new(), (seat_new(), (seat_new(), (seat_new(), (seat_new(), (seat_new(), (seat_new(), ({==}, ({==}, ({==}, ({==}, (KNOWN, (Unit{}, {==}))))))))))))))

def dawn_new(+f: Da.Fix, +few: T.Le(Da.f_owed(f), Nat.mul(4n, Da.f_m(f)))) -> Da.Dawn(f, new_past()):
  (pot_new(Da.f_t(f)), (pot_new(Da.f_t(f)), (pot_new(Da.f_t(f)), (pot_new(Da.f_t(f)),
    ({==}, (coal_new(Da.f_m(f), Da.f_owed(f), few), (({==}, {==}), (A.zero_le(Nat.mul(5n, Da.coal_worth(f))), ({==}, (sand_new(Da.f_m(f), Da.f_owed(f), few), (({==}, {==}), (A.zero_le(Nat.mul(5n, Da.sand_worth(f))),
      (half_new(), (half_new(), (lane_new(Da.f_o(f), Da.f_v(f)), (lane_new(Da.f_o(f), Da.f_v(f)), (books_new(Da.f_t(f)), (ord_new(), {==}))))))))))))))))))

'''.replace('HYPS',', '.join(['T.Claim{T.V{1n}, T.Times{4n, T.V{0n}}}']*3)).replace('KNOWN','('+', ('.join(['{==}']*14)+', Unit{}'+')'*14)
o=o.replace('import ./FourBoard.bend as F\n','import ./FourBelt.bend as Fb\nimport ./FourBoard.bend as F\n').replace('import ./FourPour.bend as Po\n','import ./FourOrder.bend as Fo\nimport ./FourPour.bend as Po\n')
o+=ad(grab('per_some'))
o+='''def tens(+n: Nat) -> T.Le(Nat.mul(Nat.mul(2n, n), 10n), Nat.mul(20n, n)):
  %A.mul_comm(10n, Nat.mul(2n, n)) : T.Le(_, Nat.mul(20n, n))
  T.lin(T.Claim{T.Times{10n, T.Times{2n, T.V{0n}}}, T.Times{20n, T.V{0n}}}, [], [n], Unit{}, {==})

def twelves(+d: Nat) -> T.Le(Nat.mul(120n, d), Nat.mul(Nat.mul(4n, Nat.mul(3n, d)), 10n)):
  %A.mul_comm(10n, Nat.mul(4n, Nat.mul(3n, d))) : T.Le(Nat.mul(120n, d), _)
  T.lin(T.Claim{T.Times{120n, T.V{0n}}, T.Times{10n, T.Times{4n, T.Times{3n, T.V{0n}}}}}, [], [d], Unit{}, {==})

def owed_four(+n: Nat, +d: Nat, +h: T.Le(Nat.mul(n, 20n), Nat.mul(120n, d))) -> T.Le(Nat.mul(2n, n), Nat.mul(4n, Nat.mul(3n, d))):
  R.le_mul_cancel(Nat.mul(2n, n), Nat.mul(4n, Nat.mul(3n, d)), 9n,
    A.le_trans(Nat.mul(Nat.mul(2n, n), 10n), Nat.mul(20n, n), Nat.mul(Nat.mul(4n, Nat.mul(3n, d)), 10n), tens(n),
      A.le_trans(Nat.mul(20n, n), Nat.mul(120n, d), Nat.mul(Nat.mul(4n, Nat.mul(3n, d)), 10n), (%A.mul_comm(n, 20n) : T.Le(_, Nat.mul(120n, d))
        h), twelves(d))))

# r is at most 6 a second: four smelters craft once in 40 ticks each.
def four_full(r: R.Rate, +h: R.Le(r, Tb.rate(120n))) -> T.Le(H.owed_of(r), Nat.mul(4n, H.per_of(r))):
  match r:
    case R.Rate{+a, +p}:
      owed_four(a, 1n+p, h)

'''
o+=grab('belt_speed')+grab('belt_wide')
QB='+qb: Fe.Belt(o, g, 43003360, v, 5n, 12n)'
o+=f'''def firm_by(+f: Da.Fix, +m: Nat, +owed: Nat, +o: U32, +g: U32, +v: Nat, +em: {{m == Da.f_m(f) : Nat}}, +ew: {{owed == Da.f_owed(f) : Nat}}, +eo: {{o == Da.f_o(f) : U32}}, +eg: {{g == Da.f_g(f) : U32}}, +ev: {{v == Da.f_v(f) : Nat}},
  +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(4n, m)), {QB}) -> Da.Firm(f):
  (Da.speed_at(Da.f_o(f), o, Da.f_g(f), g, 43003360, Da.f_v(f), v, 5n, eo, eg, ev, belt_speed(o, g, 43003360, v, 5n, 12n, qb)), (Da.wide_at(Da.f_o(f), o, Da.f_v(f), v, 5n, 12n, eo, ev, belt_wide(o, g, 43003360, v, 5n, 12n, qb)),
    ((%em : T.Le(1n, _)
      one), (%em : T.Le(Da.f_owed(f), Nat.mul(4n, _))
      %ew : T.Le(_, Nat.mul(4n, m))
      few))))

def firm_fix(+t: M.Timing, +l: B.Luck, +m: Nat, +owed: Nat, +o: U32, +g: U32, +v: Nat, +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(4n, m)), {QB}) -> Da.Firm(Da.Fix{{t, l, m, owed, o, g, v}}):
  firm_by(Da.Fix{{t, l, m, owed, o, g, v}}, m, owed, o, g, v, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, one, few, qb)

# o, g, v: the belts' measures. They stay variables up to four_by: put in, they
# are numbers too large for the kernel to compare.
'''
for n in ('fix_of','firm_as','firm','drawn_out','drawn_deep','two_ways','coal_use','sand_use','under_one','aim','mind','plant0','state0','covered_new','inv_as','side_new','inv_new','starts','aim_owes','aim_part','both_settled','settled0','live0','steady_any'):
    t=grab(n) if n in ('covered_new',) else ad(grab(n))
    if n=='inv_new': t=t.replace('(fm, (dawn_new(f), (s1, s2))))))','(fm, (({==}, {==}), (dawn_new(f, Da.firm_few(f, fm)), (s1, s2)))))))')
    o+=t
o+='''# ---- The print ----

def begin_is(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {live0(t, l, c, s) == K.begin(Pr.four(), c, s, t, l) : B.Live}:
  Equal.sym(B.Live, K.begin(Pr.four(), c, s, t, l), live0(t, l, c, s), Go.init_is(t, l, c, s))

'''
for n in ('asks','any_as','three_by'): o+=ad(grab(n)).replace('T.val(43003328), T.val(18790450)','T.val(43003328)').replace('Fe.quick_belt(), Fe.slow_belt(), Fe.quick_seven()','Fe.quick_belt()')
i=s.index('def three_any():'); body=ad(s[i:]).replace('three_any','four_any')
o+='''# The 6x4 with four smelters keeps up at every rate up to 6 a second, for every
# pattern of arrivals that keeps the guarantee. Nothing is left open.
law four_any:
  Up.AnyUp(Pr.four(), Tb.rate(120n))

'''+body.rstrip()+'''

# The print is one of 24 tiles with four smelters that the table's laws accept.
law four_good:
  Tb.Good(4n, Pr.four())

def four_good():
  Pr.good()

law four_ports:
  K.TwoPorts(Pr.four())

def four_ports():
  Pr.ports()
'''
open('/home/user/mindustry-wiki/model/FourSmelters.bend','w').write(o)
