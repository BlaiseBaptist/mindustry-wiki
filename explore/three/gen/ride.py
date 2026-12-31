base='+f: Da.Fix, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +x: Da.Past, +l: Nat, +dc: Nat, +m: Nat, +ds: Nat, +c: R.Rate, +d: R.Rate'
bs='f, n, p, b, q, x, l, dc, m, ds, c, d'
PL='Th.plant(Da.f_t(f), Da.f_l(f), c, d)'; ST='Po.state(x, l, m)'
AFT='S.after(%s, h, %s)'%(PL,ST); FED='S.fed(%s, h, %s)'%(PL,ST)
HW='+h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>'; hw='h, rest, w'
K1='Nat.mul(Da.f_m(f), 40n)'; K2='Nat.mul(Da.f_m(f), 20n)'
S1='Side(Da.f_owed(f), %s, n, p, Da.x_gc(x), l, dc, L1)'%K1
SEE=lambda i:'S.seen(rest, %dn, %s, %s)'%(i,PL,AFT)
V=lambda i:'S.nth_nat(S.levels_of(%s), %dn)'%(AFT,i)
SET1='Settled(n, p, bit(h, 0n), dc, %s, %s)'%(V(0),SEE(0)); SET2='Settled(b, q, bit(h, 1n), ds, %s, %s)'%(V(1),SEE(1))
CORE='+fm: Da.Firm(f), +dn: Da.Dawn(f, x), +n1: T.Le(n, p), +n2: T.Le(b, q), +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(%s, n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(%s, b)), +v1: Arr.Covered(Da.x_gc(x), %s, 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.x_gs(x), %s, 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q)'%(K1,K2,K1,K2)
co='fm, dn, n1, n2, u1, u2, v1, v2, w1, w2'
STEP='Step(Da.f_t(f), Aim{f, n, p, b, q}, Mind{x, l, dc, m, ds, c, d}, Ride{w, %s, %s}, Ride{rest, %s, %s}, Tk.labour(Da.f_t(f), %s), B.silicon(%s))'%(PL,ST,PL,AFT,FED,FED)
WENT=lambda z:'Tk.Went(f, x, l, m, bit(h, 0n), bit(h, 1n), n, p, dc, b, q, ds, B.live_state(B.step(%s)), Tk.labour(Da.f_t(f), %s), B.silicon(%s))'%(z,z,z)
LIVE='Po.live(f, x, l, m, bit(h, 0n), bit(h, 1n))'
LO=lambda z:('T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(%s))), 0n)), R.Rate{n, p}, bit(h, 0n), dc), p)'%z,'T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(%s))), 1n)), R.Rate{b, q}, bit(h, 1n), ds), q)'%z)
RIDE='Step(Da.f_t(f), Aim{f, n, p, b, q}, Mind{x, l, dc, m, ds, c, d}, Ride{w, %s, %s}, next(Ride{w, %s, %s}), Tk.labour(Da.f_t(f), now(Ride{w, %s, %s})), B.silicon(now(Ride{w, %s, %s})))'%((PL,ST)*4)
SI1='Side(Da.f_owed(f), %s, n, p, Da.x_gc(x), l, dc, S.seen(w, 0n, %s, %s))'%(K1,PL,ST); SI2='Side(Da.f_owed(f), %s, b, q, Da.x_gs(x), m, ds, S.seen(w, 1n, %s, %s))'%(K2,PL,ST)
def side(k,i,w): 
    a='Da.f_owed(f), %s, n, p, Da.x_gc(x), l, dc, S.seen(%s, 0n, %s, %s)'%(K1,w,PL,ST) if i==1 else 'Da.f_owed(f), %s, b, q, Da.x_gs(x), m, ds, S.seen(%s, 1n, %s, %s)'%(K2,w,PL,ST)
    return 'side_%s(%s, s%d)'%(k,a,i)
def cores(w): return 'fm, dn, '+', '.join(side(k,i,w) for k in 'abcd' for i in (1,2))
BC=lambda t:t.replace('@h','both_come()')
def come(i):
    v=V(i-1).replace('h,','both_come(),'); nm=('n','p','dc') if i==1 else ('b','q','ds')
    see='S.seen(Nil{}, %dn, %s, %s)'%(i-1,PL,AFT.replace('h,','both_come(),'))
    return 'M.joined(Nat.is_le(S.owed(Nat.is_le(5n, %s), R.Rate{%s, %s}, True{}, %s), %s), True{}, come_owes(Nat.is_le(5n, %s), %s, %s, %s, %s, %s), {==})'%(v,nm[0],nm[1],nm[2],nm[1],v,nm[0],nm[1],nm[2],side('a',i,'Nil{}'),side('d',i,'Nil{}'))
o=f'''
# ---- One tick with any arrivals ----

# The new state of mind from what the tick shows.
def step_new({base}, {HW}, {CORE}, +set1: {SET1}, +set2: {SET2}, +go: {WENT(FED)}) -> {STEP}:
  (y, g1) = go
  (l2, g2) = g1
  (m2, g3) = g2
  (es, g4) = g3
  (dy, g5) = g4
  (cv, g6) = g5
  (cw, g7) = g6
  +e = es
  (Mind{{y, l2, S.owed(Nat.is_le(5n, l2), R.Rate{{n, p}}, bit(h, 0n), dc), m2, S.owed(Nat.is_le(5n, m2), R.Rate{{b, q}}, bit(h, 1n), ds), c, d}},
    (({{==}}, ({{==}}, (Equal.sym(B.State, {AFT}, Po.state(y, l2, m2), e), (fm, (dy,
      (side_as(0n, f, c, d, rest, {AFT}, Po.state(y, l2, m2), e, {K1}, n, p, Da.x_gc(y), l2, S.owed(Nat.is_le(5n, l2), R.Rate{{n, p}}, bit(h, 0n), dc),
         side_next(Da.f_owed(f), {K1}, n, p, Da.x_gc(y), l2, bit(h, 0n), dc, {V(0)}, {SEE(0)}, Equal.cong(B.State, Nat, z => S.nth_nat(S.levels_of(z), 0n), {AFT}, Po.state(y, l2, m2), e), n1, u1, cv, set1)),
       side_as(1n, f, c, d, rest, {AFT}, Po.state(y, l2, m2), e, {K2}, b, q, Da.x_gs(y), m2, S.owed(Nat.is_le(5n, m2), R.Rate{{b, q}}, bit(h, 1n), ds),
         side_next(Da.f_owed(f), {K2}, b, q, Da.x_gs(y), m2, bit(h, 1n), ds, {V(1)}, {SEE(1)}, Equal.cong(B.State, Nat, z => S.nth_nat(S.levels_of(z), 1n), {AFT}, Po.state(y, l2, m2), e), n2, u2, cw, set2)))))))), g7))

def step_live({base}, {HW}, {CORE}, +z: B.Live, +ez: {{{LIVE} == z : B.Live}}, +lo1: {LO('z')[0]}, +lo2: {LO('z')[1]}) -> {WENT('z')}:
  +k1 = {{(%Equal.sym(B.Live, {LIVE}, z, ez) : {LO('_')[0]}
    lo1) : {LO(LIVE)[0]}}}
  +k2 = {{(%Equal.sym(B.Live, {LIVE}, z, ez) : {LO('_')[1]}
    lo2) : {LO(LIVE)[1]}}}
  %ez : {WENT('_')}
  Tk.day(f, x, l, m, bit(h, 0n), bit(h, 1n), n, p, dc, b, q, ds, dn, fm, u1, u2, v1, v2, w1, w2, k1, k2)

# h: what comes, rest: what comes after it.
def step_any({base}, {HW}, {CORE}, +set1: {SET1}, +set2: {SET2}) -> {STEP}:
  step_new({bs}, {hw}, {co}, set1, set2,
    step_live({bs}, {hw}, {co}, {FED}, fed_is(h, f, x, l, m, c, d), settled_low(n, p, bit(h, 0n), dc, {V(0)}, {SEE(0)}, set1), settled_low(b, q, bit(h, 1n), ds, {V(1)}, {SEE(1)}, set2)))

def ride_on(w: +List<S.Haul>, {base}, +fm: Da.Firm(f), +dn: Da.Dawn(f, x), +s1: {SI1}, +s2: {SI2}) -> {RIDE}:
  match w:
    case Nil{{}}:
      step_any({bs}, both_come(), Nil{{}}, Nil{{}}, {cores('Nil{}')},
        {come(1)},
        {come(2)})
    case Con{{+h, +r}}:
      step_any({bs}, h, r, h <> r, {cores('h <> r')}, {side('e',1,'h <> r')}, {side('e',2,'h <> r')})

def ride(+t: M.Timing, a: Aim, g: Mind, r: Ride, +i: Inv(t, a, g, r)) -> Step(t, a, g, r, next(r), Tk.labour(t, now(r)), B.silicon(now(r))):
  match a g r:
    case Aim{{+f, +n, +p, +b, +q}} Mind{{+x, +l, +dc, +m, +ds, +c, +d}} Ride{{+w, +pl, +s}}:
      (et, i1) = i
      (ep, i2) = i1
      (es, i3) = i2
      (fm, i4) = i3
      (dn, i5) = i4
      (s1, s2) = i5
      %et : Step(_, Aim{{f, n, p, b, q}}, Mind{{x, l, dc, m, ds, c, d}}, Ride{{w, pl, s}}, next(Ride{{w, pl, s}}), Tk.labour(_, now(Ride{{w, pl, s}})), B.silicon(now(Ride{{w, pl, s}})))
      %ep : Step(Da.f_t(f), Aim{{f, n, p, b, q}}, Mind{{x, l, dc, m, ds, c, d}}, Ride{{w, _, s}}, next(Ride{{w, _, s}}), Tk.labour(Da.f_t(f), now(Ride{{w, _, s}})), B.silicon(now(Ride{{w, _, s}})))
      %es : Step(Da.f_t(f), Aim{{f, n, p, b, q}}, Mind{{x, l, dc, m, ds, c, d}}, Ride{{w, {PL}, _}}, next(Ride{{w, {PL}, _}}), Tk.labour(Da.f_t(f), now(Ride{{w, {PL}, _}})), B.silicon(now(Ride{{w, {PL}, _}})))
      ride_on(w, {bs}, fm, dn, s1, s2)
'''
pre='''
# The same state by another name.
def side_as(+i: Nat, +f: Da.Fix, +c: R.Rate, +d: R.Rate, +w: +List<S.Haul>, +s: B.State, +z: B.State, +e: {s == z : B.State}, +k: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +o: Nat, +h: Side(Da.f_owed(f), k, n, p, g, l, o, S.seen(w, i, Th.plant(Da.f_t(f), Da.f_l(f), c, d), s))) -> Side(Da.f_owed(f), k, n, p, g, l, o, S.seen(w, i, Th.plant(Da.f_t(f), Da.f_l(f), c, d), z)):
  %e : Side(Da.f_owed(f), k, n, p, g, l, o, S.seen(w, i, Th.plant(Da.f_t(f), Da.f_l(f), c, d), _))
  h
'''
tail='''
# ---- For as long as the arrivals go on ----

def ride_turn(~t: M.Timing, +a: Aim, +g: Mind, +r: Ride, go: Step(t, a, g, r, next(r), Tk.labour(t, now(r)), B.silicon(now(r)))) ->
    H.Turn(~Ride, ~next, ~(z => Tk.labour(t, now(z))), ~Aim, ~Mind, ~(a => b => z => Inv(t, a, b, z)), ~(a => b => z => coal_on(a, b, z)), ~(a => b => z => sand_on(a, b, z)), ~(a => owes(a)), ~(a => part(a)), ~(a => coal_most(a)), ~(a => sand_most(a)), a, g, r):
  (+h, r1) = go
  (i, r2) = r1
  (x, r3) = r2
  (y, r4) = r3
  (c, d) = r4
  +w = {Nat.mul(part(a), Tk.labour(t, now(r))) : Nat}
  (h, (i, (Tk.lined_is(coal_on(a, g, r), coal_on(a, h, next(r)), owes(a), w, coal_most(a), x),
    (Tk.lined_is(sand_on(a, g, r), sand_on(a, h, next(r)), owes(a), w, sand_most(a), y),
      Tk.cause_is(owes(a), w, coal_on(a, h, next(r)), coal_most(a), sand_on(a, h, next(r)), sand_most(a), c)))))

def ride_stage(+a: Aim, +g: Mind, +r: Ride, go: Step(M.Nominal{}, a, g, r, next(r), Tk.labour(M.Nominal{}, now(r)), B.silicon(now(r)))) ->
    H.Stage(~Ride, ~next, ~(z => Tk.labour(M.Nominal{}, now(z))), ~(z => B.silicon(now(z))), ~Aim, ~Mind, ~(a => b => z => Inv(M.Nominal{}, a, b, z)), ~(a => b => z => done_on(a, b, z)), a, g, r):
  (+h, r1) = go
  (i, r2) = r1
  (x, r3) = r2
  (y, r4) = r3
  (c, d) = r4
  (h, (i, d))

# The work in the silicon that has not left yet: at most 14 pieces of it.
def made_two(+n: Nat, +r: Nat, +le: Nat, +l: Nat, +a: T.Le(Nat.add(Nat.mul(2n, r), Nat.mul(36n, n)), Nat.add(le, Nat.mul(2n, l))), +b: T.Le(le, 78n), +c: T.Le(l, 4n)) -> T.Le(Nat.mul(36n, n), 86n):
  T.lin(T.Claim{T.V{0n}, T.K{86n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.Times{2n, T.V{3n}}}}, T.Claim{T.V{2n}, T.K{78n}}, T.Claim{T.V{3n}, T.K{4n}}, T.Claim{T.V{3n}, T.K{4n}}], [Nat.mul(36n, n), Nat.mul(2n, r), le, l], (a, (b, (c, (c, Unit{})))), {==})
'''
open('model/ThreeRide.bend','w').write(open('explore/three/gen/ride_head.bend').read()+pre+o+tail)
