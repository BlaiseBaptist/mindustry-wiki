import re
three=open('/tmp/three_ThreeTick.bend').read()
def grab(n): return re.search(r'^def '+re.escape(n)+r'\(.*?\n\n',three,re.S|re.M).group(0)
def blk(a,b): return three[three.index(a):three.index(b)]
Z='Da.p_z(x)'
PT='F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n})'
PS='F.parts(Da.f_t(f), Da.f_l(f))'
IN='F.work_at(Da.p_b(x), Fe.grow(En.Coal{}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x))'
FED='F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x))'
RUN=f'B.run(68n, {PS}, Da.tick(x), {FED})'
LIVE='Po.live(f, x, l, m, c, d)'
NX=f'B.live_state(B.step({LIVE}))'
base='+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool'
rat='+n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat'
WA='f, x, l, m, c, d, n, p, dc, b, q, ds'
WENT=f'Went({WA}, {NX}, labour(Da.f_t(f), {LIVE}), B.silicon({LIVE}))'
fl8='+r8: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides'; fl9='+r9: Nat, +k9: Nat, +g3: B.Sides, +g4: B.Sides'
X1=f'F.k_n(F.z_x({Z}))'; Y1=f'F.k_n(F.z_y({Z}))'
SH8=f'T.Le(10n, Nat.add(k8, {X1}))'; SH9=f'T.Le(10n, Nat.add(k9, {Y1}))'
DN='+dn: Da.Dawn(f, x), +fm: Da.Firm(f)'
own=f'''+u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Da.coal_worth(f), n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Da.sand_worth(f), b)),
  +v1: Arr.Covered(Da.p_gc(x), Da.coal_worth(f), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.p_gs(x), Da.sand_worth(f), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q)'''
low=lambda i,r,b,d,p:f'T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of({NX}), {i}n)), {r}, {b}, {d}), {p})'
lows=f'+lo1: {low(0,"R.Rate{n, p}","c","dc","p")}, +lo2: {low(1,"R.Rate{b, q}","d","ds","q")}'
TK=f'B.tick({PT}, Po.state(x, l, m))'
EQ=f'+e: {{{TK} == Po.shut_down(x, r8, k8, r9, k9, {RUN}) : B.After}}'
lv='Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc))'; sv='Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds))'
CR8=f'De.Credited(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), k8, 1n+p, {lv}, {SH8})'; CR9=f'De.Credited(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), k9, 1n+q, {sv}, {SH9})'
LW='Da.f_owed(f), Nat.mul(Da.f_m(f), work)'
CNT='Bo.counted(Da.f_t(f), x, z)'; DU='Du.dusk(x, z, hc, hs)'; E='Da.env(f, x, hc, hs, k8, k9)'
FA=f'+z: F.Z, +fa: Ff.Facts({E}, z, Nil{{}})'
CV=f'+cvc: Arr.Covered(hc, Da.coal_worth(f), 1n+p, {lv}), +cvs: Arr.Covered(hs, Da.sand_worth(f), 1n+q, {sv})'
TOPS='+tc: T.Le(hc, Nat.mul(5n, Da.coal_worth(f))), +ts: T.Le(hs, Nat.mul(5n, Da.sand_worth(f)))'
GN=f'+gc: Bo.Gone(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), k8, hc, {X1}), +gs: Bo.Gone(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), k9, hs, {Y1})'
AF='f, x, hc, hs, k8, k9, z, fa'
Y='y'
o=f'''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./FourBoard.bend as F
import ./FourBooks.bend as Bo
import ./FourDawn.bend as Da
import ./FourDusk.bend as Du
import ./FourFacts.bend as Ff
import ./FourFeed.bend as Fe
import ./FourNight.bend as Fn
import ./FourPour.bend as Po
import ./FourRun.bend as Ru
import ./Law.bend as L
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Ports.bend as P
import ./Rate.bend as R
import ./Stock.bend as St
import ./ThreeDebt.bend as De
import ./Timing.bend as T

# One tick of the 24-tile print with any arrivals, and its books: the law day.
# After model/ThreeTick.bend of claude/bend2-three 5a1cb2b.

'''+grab('labour')+'# Behind.Line and Behind.Reason, in a form that can be used more than once.\n'
for n in ('Lined','Cause','lined','lined_is','cause','cause_is','Nom','many_one','nom_paid'): o+=grab(n)
o+=f'''def min_low(a: Nat, b: Nat) -> T.Le(Nat.min(a, b), b):
  match a b:
    case 0n +b:
      A.zero_le(b)
    case 1n+x 0n:
      {{==}}
    case 1n++x 1n++y:
      min_low(x, y)

# nx: the machine's state after the tick, y: the print then, l2 and m2: the items that
# wait then. work, si: the smelters' work in the tick and the silicon that leaves.
def Went({base}, {rat}, +nx: B.State, +work: Nat, +si: Nat) -> Data:
  Sigma<&2, &2, Da.Past, +y => Sigma<&2, &2, Nat, +l2 => Sigma<&2, &2, Nat, +m2 =>
    M.Both({{nx == Po.state(y, l2, m2) : B.State}}, M.Both(M.Both(T.Le(l2, 5n), T.Le(m2, 5n)), M.Both(Da.Dawn(f, y),
    M.Both(Arr.Covered(Da.p_gc(y), Da.coal_worth(f), 1n+p, Nat.add(Nat.mul(l2, 1n+p), S.owed(Nat.is_le(5n, l2), R.Rate{{n, p}}, c, dc))),
    M.Both(Arr.Covered(Da.p_gs(y), Da.sand_worth(f), 1n+q, Nat.add(Nat.mul(m2, 1n+q), S.owed(Nat.is_le(5n, m2), R.Rate{{b, q}}, d, ds))),
    M.Both(Lined(Bo.coal_on(f, x), Bo.coal_on(f, y), {LW}, Bo.coal_top(f)),
    M.Both(Lined(Bo.sand_on(f, x), Bo.sand_on(f, y), {LW}, Bo.sand_top(f)),
    M.Both(Cause({LW}, Bo.coal_on(f, y), Bo.coal_top(f), Bo.sand_on(f, y), Bo.sand_top(f)),
      Nom(Da.f_t(f), Nat.add(work, Da.p_h0(x)), Nat.add(Nat.mul(40n, si), Da.p_h0(y)))))))))))>>>

# ---- Before the updates ----

def levels_after(+k: B.Plant, +x: Da.Past, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +w: B.Work) -> {{S.levels_of(B.live_state(B.after(k, Po.shut_down(x, r8, k8, r9, k9, w)))) == [Nat.min(r8, 5n), Nat.min(r9, 5n)] : +List<Nat>}}:
  match w:
    case B.Work{{cells, done, todo, sold, wrong, lost}}:
      {{==}}

def shut_levels({base}, {fl8}, {fl9}, {EQ}) -> {{S.levels_of({NX}) == [Nat.min(r8, 5n), Nat.min(r9, 5n)] : +List<Nat>}}:
  Equal.trans(+List<Nat>, S.levels_of({NX}), S.levels_of(B.live_state(B.after({PT}, Po.shut_down(x, r8, k8, r9, k9, {RUN})))), [Nat.min(r8, 5n), Nat.min(r9, 5n)],
    Equal.cong(B.After, +List<Nat>, a => S.levels_of(B.live_state(B.after({PT}, a))), {TK}, Po.shut_down(x, r8, k8, r9, k9, {RUN}), e),
    levels_after({PT}, x, r8, k8, r9, k9, {RUN}))

'''
SL='shut_levels(f, x, l, m, c, d, r8, k8, g1, g2, r9, k9, g3, g4, e)'
for nm,CR,g,worth,k,nn,pp,lvl,debt,came,r,sh,u,rate,v,ui,wi,i,num in (('coal',CR8,'Da.p_gc(x)','Da.coal_worth(f)','k8','n','p','l','dc','c','r8',SH8,'40n','R.Rate{n, p}','v1','u1','w1',0,'39n'),('sand',CR9,'Da.p_gs(x)','Da.sand_worth(f)','k9','b','q','m','ds','d','r9',SH9,'20n','R.Rate{b, q}','v2','u2','w2',1,'19n')):
    o+=f'''def {nm}_credit({base}, {rat}, {fl8}, {fl9}, {DN}, {own},
  {lows}, {EQ}, +sum: {{Nat.add({r}, {k}) == Nat.add(M.ones({came}), {lvl}) : Nat}}, sh: T.Le(1n+{r}, 1n) | {sh}) -> {CR}:
  De.credit_on({g}, Da.f_owed(f), {worth}, {k}, {nn}, {pp}, {lvl}, {debt}, {came}, {r}, {sh}, many_one(Da.f_m(f), {num}, Da.firm_some(f, fm)), {v}, {ui}, {wi},
    (%{SL} : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(_, {i}n)), {rate}, {came}, {debt}), {pp})
      lo{i+1}), sum, sh)

'''
fin='hc, hs, r8, k8, g1, g2, r9, k9, g3, g4'
finP=f'+hc: Nat, +hs: Nat, {fl8}, {fl9}'
bookret=lambda work,si:f'Went({WA}, {NX}, {work}, {si})'
o+=f'''# ---- After the updates ----

def books({base}, {rat}, {finP}, {FA}, {DN}, {CV}, {TOPS}, {GN}, +es: {{{NX} == Po.state({DU}, Nat.min(r8, 5n), Nat.min(r9, 5n)) : B.State}}) -> {bookret(CNT,'F.z_sold(z)')}:
  ({DU}, (Nat.min(r8, 5n), (Nat.min(r9, 5n), (es, ((min_low(r8, 5n), min_low(r9, 5n)), (Du.dusk_dawn({AF}, tc, ts, Da.dawn_clock(f, x, dn)), (cvc, (cvs,
    (lined(Bo.coal_on(f, x), Bo.coal_on(f, {DU}), Da.f_owed(f), Nat.mul(Da.f_m(f), {CNT}), Bo.coal_top(f), Bo.line_coal({AF}, fm, dn, {CNT}, Bo.work_shown({AF}), gc)),
    (lined(Bo.sand_on(f, x), Bo.sand_on(f, {DU}), Da.f_owed(f), Nat.mul(Da.f_m(f), {CNT}), Bo.sand_top(f), Bo.line_sand({AF}, fm, dn, {CNT}, Bo.work_shown({AF}), gs)),
    (cause(Da.f_owed(f), Nat.mul(Da.f_m(f), {CNT}), Bo.coal_on(f, {DU}), Bo.coal_top(f), Bo.sand_on(f, {DU}), Bo.sand_top(f), Bo.reason_end({AF}, fm, {CNT}, Bo.work_shown({AF}), tc, ts)),
      nom_paid(Da.f_t(f), {CNT}, Ff.dids(z), Da.p_h0(x), Nat.add(Nat.mul(40n, F.z_sold(z)), Da.p_h0({DU})), {{==}}, Bo.work_paid(x, z, hc, hs), nom => Bo.work_nom({AF}, nom)))))))))))))

def told({base}, {rat}, +nx: B.State, +w: Nat, +w2: Nat, +s: Nat, +s2: Nat, +ew: {{w == w2 : Nat}}, +es: {{s == s2 : Nat}}, +g: Went({WA}, nx, w, s)) -> Went({WA}, nx, w2, s2):
  %ew : Went({WA}, nx, _, s2)
  %es : Went({WA}, nx, w, _)
  g

'''
LO='Po.left_of(x, hc, hs, z, r8, k8, r9, k9)'
o+=f'''def closed({base}, {rat}, {finP}, {FA}, {DN}, {CV}, {TOPS}, {GN}, +e: {{{TK} == {LO} : B.After}}) -> {WENT}:
  told({WA}, {NX}, {CNT}, labour(Da.f_t(f), {LIVE}), F.z_sold(z), B.silicon({LIVE}),
    Equal.cong(B.After, Nat, a => T.between(Da.f_t(f), L.dial({LIVE}), L.dial(B.after({PT}, a))), {LO}, {TK}, Equal.sym(B.After, {TK}, {LO}, e)),
    Equal.cong(B.After, Nat, a => M.silicon_in(B.report_of(a)), {LO}, {TK}, Equal.sym(B.After, {TK}, {LO}, e)),
    books({WA}, {fin}, z, fa, dn, fm, cvc, cvs, tc, ts, gc, gs, Equal.cong(B.After, B.State, a => B.live_state(B.after({PT}, a)), {TK}, {LO}, e)))

# What is known of a tick is opened towards any goal G: the goals below would be
# computed in full otherwise, all updates of a tick included.
def open_over(+e0: Ff.Env, +v: B.Work, -G: Type, ov: Ru.Over(e0, v), go: @+z:F.Z -> @+ez:{{v == F.work_at(Ff.e_b(e0), z, Nil{{}}) : B.Work}} -> @+fa:Ff.Facts(e0, z, Nil{{}}) -> G) -> G:
  (+z, o1) = ov
  (ez, fa) = o1
  go(z, ez, fa)

# An arrival in the three forms the proof uses.
def arrived(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, a: Arr.Arrival(g, w, q, k, h, T.Le(10n, Nat.add(k, x)))) -> M.Both(T.Le(h, Nat.mul(5n, q)), M.Both(Fn.Came(g, w, q, k, Nat.mul(k, q), h, x), Bo.Gone(g, w, q, k, h, x))):
  (+top, c) = a
  (top, both_or(g, w, q, k, h, x, c))

'''
COR='''(T.Le(Nat.add(g, w), Nat.add(h, Nat.mul(k, q))) & (({h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, w))) & (T.Le(1n+h, q) | T.Le(10n, Nat.add(k, x))))) |
  ({h == Nat.mul(5n, q) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, w)) & T.Le(10n, Nat.add(k, x))))'''
bo=f'''def both_or(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, c: {COR}) -> M.Both(Fn.Came(g, w, q, k, Nat.mul(k, q), h, x), Bo.Gone(g, w, q, k, h, x)):
  match c:
    case Inl{{y}}:
      (+a, y1) = y
      (b, d) = y1
      (Da.came_some(g, w, q, k, h, x, b), Inl{{a}})
    case Inr{{y}}:
      (+a, y1) = y
      (+b, d) = y1
      both_lost(g, w, q, k, h, x, a, b, d)

'''
bl='''def both_lost(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, +a: {h == Nat.mul(5n, q) : Nat}, +b: T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, w)), +d: T.Le(10n, Nat.add(k, x))) -> M.Both(Fn.Came(g, w, q, k, Nat.mul(k, q), h, x), Bo.Gone(g, w, q, k, h, x)):
  (Inr{Inr{(a, (b, d))}}, Inr{(a, (b, d))})

'''
i=o.index('# An arrival in the three forms'); o=o[:i]+bl+bo+o[i:]
AR=lambda g,q,k,h,X:f'M.Both(T.Le({h}, Nat.mul(5n, {q})), M.Both(Fn.Came({g}, Da.f_owed(f), {q}, {k}, Nat.mul({k}, {q}), {h}, {X}), Bo.Gone({g}, Da.f_owed(f), {q}, {k}, {h}, {X})))'
a8=AR('Da.p_gc(x)','Da.coal_worth(f)','k8','hc',X1); a9=AR('Da.p_gs(x)','Da.sand_worth(f)','k9','hs',Y1)
CM8,CM9=[f'Fn.Came({g}, Da.f_owed(f), {q}, {k}, Nat.mul({k}, {q}), {h}, {X})' for g,q,k,h,X in (('Da.p_gc(x)','Da.coal_worth(f)','k8','hc',X1),('Da.p_gs(x)','Da.sand_worth(f)','k9','hs',Y1))]
CM=f'+cc: {CM8}, +cs: {CM9}, +t8: T.Le(Nat.add(k8, {X1}), 10n), +t9: T.Le(Nat.add(k9, {Y1}), 10n)'
o+=f'''def open_credit(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +unit: Nat, +level: Nat, +x: Nat, -G: Type, c: De.Credited(g, w, q, k, unit, level, T.Le(10n, Nat.add(k, x))),
  go: @+h:Nat -> @+t:T.Le(h, Nat.mul(5n, q)) -> @+cm:Fn.Came(g, w, q, k, Nat.mul(k, q), h, x) -> @+gn:Bo.Gone(g, w, q, k, h, x) -> @+cv:Arr.Covered(h, q, unit, level) -> G) -> G:
  (+h, c1) = c
  (a, +cv) = c1
  open_arrived(g, w, q, k, h, x, G, arrived(g, w, q, k, h, x, a), +t => +cm => +gn => go(h, t, cm, gn, cv))

def open_fill(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +tot: Nat, +f: B.Fill, -G: Type, h: Fe.Grown(o, b, z, todo, tot, f),
  go: @+r:Nat -> @+k:Nat -> @+g1:B.Sides -> @+g2:B.Sides -> @+e:{{f == B.Fill{{r, k, F.work_at(b, Fe.grow(o, k, g1, g2, z), todo)}} : B.Fill}} -> @+sum:{{Nat.add(r, k) == tot : Nat}} -> @+t:T.Le(Nat.add(k, F.k_n(F.head(o, z))), 10n) -> (T.Le(1n+r, 1n) | T.Le(10n, Nat.add(k, F.k_n(F.head(o, z))))) -> G) -> G:
  (+r, h1) = h
  (+k, h2) = h1
  (+g1, h3) = h2
  (+g2, h4) = h3
  (+e, h5) = h4
  (+sum, h6) = h5
  (+t, sh) = h6
  go(r, k, g1, g2, e, sum, t, sh)

def holds_in(+f: Da.Fix, +x: Da.Past, {finP}, {DN}, {CM}) -> Ff.Holds({E}, 68n, {FED}):
  Po.facts_hold({E}, 68n, Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x), {{==}}, Da.gear_dawn(f, x, hc, hs, k8, k9, fm), Da.fed_facts(f, x, hc, hs, k8, k9, g1, g2, g3, g4, dn, fm, cc, cs, t8, t9), Da.fed_fuel(f, x, k8, k9, g1, g2, g3, g4, dn))

# v: the work after the updates.
def day_over({base}, {rat}, {finP}, +v: B.Work, {DN}, {CV}, {TOPS}, {GN}, +e: {{{TK} == Po.shut_down(x, r8, k8, r9, k9, v) : B.After}}, ov: Ru.Over({E}, v)) -> {WENT}:
  open_over({E}, v, {WENT}, ov, +z => +ez => +fa => closed({WA}, {fin}, z, fa, dn, fm, cvc, cvs, tc, ts, gc, gs,
    Equal.trans(B.After, {TK}, Po.shut_down(x, r8, k8, r9, k9, v), {LO}, e, Po.over_end(x, hc, hs, v, z, r8, k8, r9, k9, ez, Du.seen_x({AF}), Du.seen_y({AF})))))

def day_run({base}, {rat}, {fl8}, {fl9}, {DN}, {EQ}, +t8: T.Le(Nat.add(k8, {X1}), 10n), +t9: T.Le(Nat.add(k9, {Y1}), 10n), c8: {CR8}, c9: {CR9}) -> {WENT}:
  open_credit(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), k8, 1n+p, {lv}, {X1}, {WENT}, c8, +hc => +tc => +cc => +gc => +cvc =>
    open_credit(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), k9, 1n+q, {sv}, {Y1}, {WENT}, c9, +hs => +ts => +cs => +gs => +cvs =>
      day_over({WA}, {fin}, {RUN}, dn, fm, cvc, cvs, tc, ts, gc, gs, e, Po.over_in(68n, f, x, hc, hs, k8, k9, {FED}, holds_in(f, x, {fin}, dn, fm, cc, cs, t8, t9)))))

# n / (1 + p) and b / (1 + q): what the inlets guarantee a tick, dc and ds: what
# they owe before it. u1, u2: that is enough. lo1, lo2: the debt after the tick is
# below an item. l5, m5: at most five items wait.
law day:
  '''.replace('PLACE','')
i=o.index('def open_credit('); o=o[:i]+f'''def open_arrived(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, -G: Type, a: M.Both(T.Le(h, Nat.mul(5n, q)), M.Both(Fn.Came(g, w, q, k, Nat.mul(k, q), h, x), Bo.Gone(g, w, q, k, h, x))),
  go: @+t:T.Le(h, Nat.mul(5n, q)) -> @+cm:Fn.Came(g, w, q, k, Nat.mul(k, q), h, x) -> @+gn:Bo.Gone(g, w, q, k, h, x) -> G) -> G:
  (t, a1) = a
  (cm, gn) = a1
  go(t, cm, gn)

'''+o[i:]
DP=f'{base}, {rat}, {DN}, {own}, {lows}, +l5: T.Le(l, 5n), +m5: T.Le(m, 5n)'
fors=re.split(r',\s+(?=\+\w+:)',DP)
da='f, x, l, m, c, d, n, p, dc, b, q, ds, dn, fm, u1, u2, v1, v2, w1, w2, lo1, lo2, l5, m5'
crs='dn, fm, u1, u2, v1, v2, w1, w2, lo1, lo2'
o+='\n  '.join('for '+q for q in fors)+f'''
  {WENT}

def day({da}):
  open_fill(En.Coal{{}}, Da.p_b(x), Da.dawn(x), Da.p_todo(x), Nat.add(M.ones(c), l), Po.fill8(f, x, Nat.add(M.ones(c), l)), {WENT}, Po.coals(f, x, Nat.add(M.ones(c), l), dn, Po.six(c, l, l5)), +r8 => +k8 => +g1 => +g2 => +e8 => +sum8 => +t8 => sh8 =>
    open_fill(En.Sand{{}}, Da.p_b(x), Fe.grow(En.Coal{{}}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x), Nat.add(M.ones(d), m), Po.fill9(f, x, Nat.add(M.ones(d), m), {IN}), {WENT}, Po.sands(f, x, Nat.add(M.ones(d), m), k8, g1, g2, dn, Po.six(d, m, m5)), +r9 => +k9 => +g3 => +g4 => +e9 => +sum9 => +t9 => sh9 =>
      day_fed({WA}, r8, k8, g1, g2, r9, k9, g3, g4, {crs}, Po.fed_tick(f, x, l, m, c, d, r8, k8, g1, g2, r9, k9, g3, g4, e8, e9), sum8, t8, sh8, sum9, t9, sh9)))
'''
dayfed=f'''def day_fed({base}, {rat}, {fl8}, {fl9}, {DN}, {own}, {lows}, {EQ},
  +sum8: {{Nat.add(r8, k8) == Nat.add(M.ones(c), l) : Nat}}, +t8: T.Le(Nat.add(k8, {X1}), 10n), sh8: T.Le(1n+r8, 1n) | {SH8}, +sum9: {{Nat.add(r9, k9) == Nat.add(M.ones(d), m) : Nat}}, +t9: T.Le(Nat.add(k9, {Y1}), 10n), sh9: T.Le(1n+r9, 1n) | {SH9}) -> {WENT}:
  day_run({WA}, r8, k8, g1, g2, r9, k9, g3, g4, dn, fm, e, t8, t9,
    coal_credit({WA}, r8, k8, g1, g2, r9, k9, g3, g4, {crs}, e, sum8, sh8), sand_credit({WA}, r8, k8, g1, g2, r9, k9, g3, g4, {crs}, e, sum9, sh9))

'''
i=o.index('# n / (1 + p) and b'); o=o[:i]+dayfed+o[i:]
open('/home/user/mindustry-wiki/model/FourTick.bend','w').write(o)
