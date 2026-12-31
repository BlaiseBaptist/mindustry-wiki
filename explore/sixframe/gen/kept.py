V0='+fire: Bool, +phi: Nat, +u: Nat, +m: Nat, +l: Nat, +k: Nat, +w: Nat, +shut: Nat, +tl: Nat, +m1: Nat, +l1: Nat'
A0='fire, phi, u, m, l, k, w, shut, tl, m1, l1'
R=lambda x:f'Dr.rear(F.s_due({x}))'
LIM='M.Both(T.Le(l, 39n), M.Both(T.Le(k, 39n), M.Both(T.Le(l1, 39n), M.Both(T.Le(w, 1n), T.Le(tl, 1n)))))'
CR=lambda n:f'T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, {n})), l), Nat.add(Nat.mul(40n, m), 1n+l1))'
ED='Sil.Edge(fire, phi, u, m, l, k, 0n, w, shut, tl)'
FR=lambda x:f'{{F.s_low({x}) == Dr.lowest(F.s_load({x})) : U32}}'
OB=lambda x,k,w,tl:f'St.OneOf(Op.Openly(q, {x}), Be.Back({R(x)}, {k}, {w}, {tl}))'
LT=lambda x,m,l,k,v,w,tl:f'Be.Late({R(x)}, {m}, {l}, {k}, {v}, {w}, {tl})'
ST=lambda x,*a:f'St.OneOf({FR(x)}, M.Both(T.Below(M.gap(), F.s_low({x})), {LT(x,*a)}))'
CEE=lambda x,*a:f'Op.Cee(q, {x}, {", ".join(a)})'
TOP=lambda x:f'Fs.Spread(0n, 0n, F.s_load({x}))'
TL='Be.bit(tl, tl1)'; T1='''M.snd(T.Le(w, 1n), T.Le(tl, 1n), M.snd(T.Le(l1, 39n), M.Both(T.Le(w, 1n), T.Le(tl, 1n)), M.snd(T.Le(k, 39n), M.Both(T.Le(l1, 39n), M.Both(T.Le(w, 1n), T.Le(tl, 1n))), M.snd(T.Le(l, 39n), M.Both(T.Le(k, 39n), M.Both(T.Le(l1, 39n), M.Both(T.Le(w, 1n), T.Le(tl, 1n)))), b))))'''
TL=f'Be.bit(tl, {T1})'
MO=lambda n:f'Fl.More(q, Fm.E{{}}, {n}, s0, s, woke)'
STR='+q: Fl.Gear, +f: Fl.Fit(q), +s0: F.Strip, +s: F.Strip, +woke: Bool'
RE=lambda n,c:f'St.OneOf(T.Le({R("s")}, {c}n), T.Le({R("s")}, Nat.add({12*n}n, {R("s0")})))'
s=f'''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveBehind.bend as Be
import ./FiveLanes.bend as Fl
import ./FiveMoves.bend as Fm
import ./FiveOpen.bend as Op
import ./FiveShip.bend as Sh
import ./FiveSilicon.bend as Sil
import ./FiveSpread.bend as Fs
import ./FiveState.bend as F
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# Every visit keeps what FiveOpen.bend says of the belt c: of E, of R, of the
# belt, and the next tick.

# ---- E is visited ----

def lane_of_e({STR}, +n: Nat, +h: {MO("n")}) -> Fl.Lane(q, F.Cee{{}}, s):
  Fl.more_lane(q, Fm.E{{}}, n, s0, s, woke, h)

def roof_two(n: Nat, +h: T.Le(n, 2n)) -> T.Le(1n+Dr.roof(n, 28n, 12n), 41n):
  match n:
    case 0n:
      {{==}}
    case 1n:
      {{==}}
    case 2n:
      {{==}}
    case 3n+k:
      Empty.absurd(T.Le(1n+Dr.roof(3n+k, 28n, 12n), 41n), A.false_true(h))

def little(+r: Nat, +h: T.Le(r, 41n)) -> T.Le(Nat.add(0n, Nat.mul(32n, r)), 2048n):
  A.le_trans(Nat.mul(32n, r), 1312n, 2048n, T.lin(T.Claim{{T.Times{{32n, T.V{{0n}}}}, T.Times{{32n, T.K{{41n}}}}}}, [T.Claim{{T.V{{0n}}, T.K{{41n}}}}], [r], (h, Unit{{}}), {{==}}), {{==}})

def lone_before({STR}, +n: Nat, +h: {MO("n")}, +e: {FR("s0")}, +t: {TOP("s0")}) -> M.Both(T.Under(M.side_gap(), Dr.lowest(F.s_load(s0))), T.Le(Fs.items(F.s_load(s0)), 1n)):
  +a = {{(%e : T.Under(M.side_gap(), _)
    Fl.more_open(q, Fm.E{{}}, n, s0, s, woke, h)) : T.Under(M.side_gap(), Dr.lowest(F.s_load(s0)))}}
  (a, Op.alone(F.s_load(s0), t, a))

def gap_low({STR}, +n: Nat, +h: {MO("n")}) -> T.Below(M.gap(), F.s_low(s)):
  %Equal.sym(U32, F.s_low(s), F.s_low(s0), Fl.more_low(q, Fm.E{{}}, n, s0, s, woke, h)) : T.Below(M.gap(), _)
  Op.past_mid(M.gap(), M.side_gap(), F.s_low(s0), {{==}}, Fl.more_open(q, Fm.E{{}}, n, s0, s, woke, h))

# With one more it is open.
def open_after({STR}, +la0: Fl.Lane(q, F.Cee{{}}, s0), +h: {MO("1n")}, +e: {FR("s0")}, +t: {TOP("s0")}) -> Op.Openly(q, s):
  +y = {{lone_before(q, f, s0, s, woke, 1n, h, e, t) : M.Both(T.Under(M.side_gap(), Dr.lowest(F.s_load(s0))), T.Le(Fs.items(F.s_load(s0)), 1n))}}
  +o = {{M.snd(T.Under(M.side_gap(), Dr.lowest(F.s_load(s0))), T.Le(Fs.items(F.s_load(s0)), 1n), y) : T.Le(Fs.items(F.s_load(s0)), 1n)}}
  +c = {{(%Equal.sym(Nat, Dr.many(F.s_due(s)), 1n+Dr.many(F.s_due(s0)), Fl.more_many(q, Fm.E{{}}, 1n, s0, s, woke, h)) : T.Le(_, 2n)
    (%Equal.sym(Nat, Dr.many(F.s_due(s0)), Fs.items(F.s_load(s0)), Op.many_items(F.s_due(s0), F.s_load(s0), Fl.q_o(q), Fl.q_v(q), Fl.lane_row(q, F.Cee{{}}, s0, la0))) : T.Le(1n+_, 2n)
      o)) : T.Le(Dr.many(F.s_due(s)), 2n)}}
  (c, (gap_low(q, f, s0, s, woke, 1n, h), (0n, ((%Equal.sym(M.Load, F.s_load(s), Fl.drop(Fl.q_mid(q), F.s_load(s0)), load_mid(q, f, s0, s, woke, h)) : Fs.Spread(T.val(Fl.q_mid(q)), 0n, _)
    Op.beside(F.s_load(s0), Fl.q_mid(q), mid_one(q, f), mid_top(q, f), mid_top(q, f), o, t, M.fst(T.Under(M.side_gap(), Dr.lowest(F.s_load(s0))), T.Le(Fs.items(F.s_load(s0)), 1n), y))),
      little({R("s")}, A.le_trans({R("s")}, 1n+Dr.roof(Dr.many(F.s_due(s)), 28n, 12n), 41n, Fl.lane_tall(q, F.Cee{{}}, s, lane_of_e(q, f, s0, s, woke, 1n, h)), roof_two(Dr.many(F.s_due(s)), c)))))))

'''
s=s.replace('def open_after(',f'''def mid_one(+q: Fl.Gear, +f: Fl.Fit(q)) -> T.Below(Fl.q_mid(q), M.one()):
  %Fl.fit_mid(q, f) : T.Below(_, M.one())
  {{==}}

def mid_top(+q: Fl.Gear, +f: Fl.Fit(q)) -> T.Below(Fl.q_mid(q), Fs.top()):
  %Fl.fit_mid(q, f) : T.Below(_, Fs.top())
  {{==}}

def load_mid({STR}, +h: {MO("1n")}) -> {{F.s_load(s) == Fl.drop(Fl.q_mid(q), F.s_load(s0)) : M.Load}}:
  %Fl.fit_mid(q, f) : {{F.s_load(s) == Fl.drop(_, F.s_load(s0)) : M.Load}}
  Fl.more_load(q, Fm.E{{}}, 1n, s0, s, woke, h)

def open_after(''')
TPE=lambda n:f'''def tops_e{n}({STR}, +h: {MO(str(n)+"n")}, +t: {TOP("s0")}) -> {TOP("s")}:
  %Equal.sym(M.Load, F.s_load(s), Fl.heap({n}n, M.middle(), F.s_load(s0)), Fl.more_load(q, Fm.E{{}}, {n}n, s0, s, woke, h)) : Fs.Spread(0n, 0n, _)
  '''+('Op.tops_push(F.s_load(s0), M.middle(), {==}, {==}, t)' if n==1 else 'Op.tops_push(Fl.drop(M.middle(), F.s_load(s0)), M.middle(), {==}, {==}, Op.tops_push(F.s_load(s0), M.middle(), {==}, {==}, t))')+'\n\n'
s+=TPE(1)+TPE(2)
HY=lambda n:f'{V0}, +h: {MO(n)}, +c: {CEE("s0","m","l","k","0n","w","tl")}, +g: {ED}, +e: {CR(n)}, +b: {LIM}, +sh: T.Le({R("s0")}, 8n+shut), +la0: Fl.Lane(q, F.Cee{{}}, s0)'
HC=f'{A0}, h, c, g, e, b, sh, la0'
MZ='Be.zero_one_or(m1)'; LZ='Be.zero_or(l1)'
GOAL=CEE('s','m1','l1','k','1n','w','tl')
SPL=lambda n:f'''def one{n}_go({STR}, {HY(str(n)+"n")}, z: {ST("s0","m","l","k","0n","w","tl")}) -> {GOAL}:
  match z:
'''
RR=lambda n:f'Fl.more_rear(q, Fm.E{{}}, {n}n, s0, s, woke, h)'
T0=f'M.fst({TOP("s0")}, M.Both({OB("s0","k","w","tl")}, {ST("s0","m","l","k","0n","w","tl")}), c)'
s+=SPL(1)+f'''    case Inl{{+x}}:
      (tops_e1(q, f, s0, s, woke, h, {T0}), (Inl{{open_after(q, f, s0, s, woke, la0, h, x, {T0})}}, Inr{{(gap_low(q, f, s0, s, woke, 1n, h),
        Be.one_fresh({A0}, {R("s0")}, {R("s")}, g, e, b, {TL}, {RR(1)}, sh, {MZ}, {LZ}))}}))
    case Inr{{(+y, +a)}}:
      late1(q, f, s0, s, woke, {HC}, Be.one_stale({A0}, {R("s0")}, {R("s")}, a, e, b, {TL}, {RR(1)}, {MZ}, {LZ}))

'''
BL=f'M.Both(Be.Back({R("s")}, k, w, tl), {LT("s","m1","l1","k","1n","w","tl")})'
for n in (1,2):
    d=f'''def late{n}({STR}, {HY(str(n)+"n")}, +r: {BL}) -> {GOAL}:
  (tops_e{n}(q, f, s0, s, woke, h, {T0}), (Inr{{M.fst(Be.Back({R("s")}, k, w, tl), {LT("s","m1","l1","k","1n","w","tl")}, r)}}, Inr{{(gap_low(q, f, s0, s, woke, {n}n, h),
    M.snd(Be.Back({R("s")}, k, w, tl), {LT("s","m1","l1","k","1n","w","tl")}, r))}}))

'''
    if n==1: s=s.replace('def one1_go(',d+'def one1_go(')
    else: s+=d
s+=SPL(2)+f'''    case Inl{{+x}}:
      late2(q, f, s0, s, woke, {HC}, Be.two_fresh({A0}, {R("s0")}, {R("s")}, g, e, b, {TL}, {RR(2)}, sh, {MZ}, {LZ}))
    case Inr{{(+y, +a)}}:
      Empty.absurd({GOAL}, A.false_true(Be.two_stale({A0}, {R("s0")}, {R("s")}, a, e, b)))

'''
ZZ=f'M.snd({OB("s0","k","w","tl")}, {ST("s0","m","l","k","0n","w","tl")}, M.snd({TOP("s0")}, M.Both({OB("s0","k","w","tl")}, {ST("s0","m","l","k","0n","w","tl")}), c))'
OO=ZZ.replace('M.snd(','M.fst(',1)
s+=f'''def none_stale({V0}, +q: Fl.Gear, +s0: F.Strip, +e: {CR("0n")}, +b: {LIM}, z: {ST("s0","m","l","k","0n","w","tl")}) -> {ST("s0","m1","l1","k","1n","w","tl")}:
  match z:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{(y, +a)}}:
      Inr{{(y, Be.none_stale({A0}, {R("s0")}, a, e, b, {TL}, {MZ}, {LZ}))}}

law beside_keeps:
  for n: Nat
'''
import re
def sp(t):
    out=[];d=0;c=''
    for ch in t:
        if ch in '(<{': d+=1
        if ch in ')>}': d-=1
        if ch==',' and d==0: out.append(c.strip()); c=''
        else: c+=ch
    return out+[c.strip()]
LB=sp(STR+', '+V0)+[f'+h: Fl.Filled(q, Fm.E{{}}, n, s0, s, woke)',f'+c: {CEE("s0","m","l","k","0n","w","tl")}',f'+g: {ED}',f'+e: {CR("n")}',f'+b: {LIM}',f'+sh: T.Le({R("s0")}, 8n+shut)','+la0: Fl.Lane(q, F.Cee{}, s0)']
s+=''.join(f'  for {x}\n' for x in LB)+f'''  {GOAL}

def beside_keeps(n, q, f, s0, s, woke, {HC}):
  match n:
    case 0n:
      %Equal.sym(F.Strip, s, s0, M.fst({{s == s0 : F.Strip}}, {{woke == False{{}} : Bool}}, h)) : {CEE("_","m1","l1","k","1n","w","tl")}
      ({T0}, ({OO}, none_stale({A0}, q, s0, e, b, {ZZ})))
    case 1n:
      one1_go(q, f, s0, s, woke, {HC}, {ZZ})
    case 2n:
      one2_go(q, f, s0, s, woke, {HC}, {ZZ})
    case 3n++j:
      Empty.absurd({GOAL}, A.false_true(Be.not_three(fire, phi, u, m, l, k, w, shut, tl, m1, 3n+j, l1, g, e, b, A.zero_le(j))))

'''
# ---- R
MR='Fl.More(q, Fm.R{}, 1n, s0, s, woke)'
VR='+fire: Bool, +phi: Nat, +u: Nat, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +shut: Nat, +tl: Nat, +k1: Nat'; AR='fire, phi, u, m, l, k, v, shut, tl, k1'
C0=CEE("s0","m","l","k","v","0n","tl")
O0=OB("s0","k","0n","tl"); Z0=ST("s0","m","l","k","v","0n","tl")
TT=f'M.fst({TOP("s0")}, M.Both({O0}, {Z0}), c)'; R2=f'M.snd({TOP("s0")}, M.Both({O0}, {Z0}), c)'
BR=f'M.Both(Be.Back({R("s")}, k1, 1n, tl), {LT("s","m","l","k1","v","1n","tl")})'
G1=CEE('s','m','l','k1','v','1n','tl')
s+=f'''# ---- R is visited ----

def tops_r(+q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, +h: {MR}, +t: {TOP("s0")}) -> {TOP("s")}:
  %Equal.sym(M.Load, F.s_load(s), Fl.heap(1n, 0, F.s_load(s0)), Fl.more_load(q, Fm.R{{}}, 1n, s0, s, woke, h)) : Fs.Spread(0n, 0n, _)
  Op.tops_push(F.s_load(s0), 0, {{==}}, {{==}}, t)

# It ends a craft and puts the silicon on the belt.
law behind_keeps:
'''+''.join(f'  for {x}\n' for x in sp('+q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, '+VR)+[f'+h: {MR}',f'+c: {C0}','+g: Sil.Edge(fire, phi, u, m, l, k, v, 0n, shut, tl)','+e: T.Le(Nat.add(40n, k), 1n+k1)','+b: M.Both(T.Le(l, 39n), M.Both(T.Le(k1, 39n), M.Both(T.Le(v, 1n), T.Le(tl, 1n))))',f'+sh: T.Le({R("s0")}, 8n+shut)'])+f'''  {G1}

def behind_put(+q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, +m: Nat, +l: Nat, +v: Nat, +tl: Nat, +k1: Nat, +h: {MR}, +t: {TOP("s0")}, +r: {BR}) -> {G1}:
  (tops_r(q, s0, s, woke, h, t), (Inr{{M.fst(Be.Back({R("s")}, k1, 1n, tl), {LT("s","m","l","k1","v","1n","tl")}, r)}}, Inr{{((%Equal.sym(U32, F.s_low(s), F.s_low(s0), Fl.more_low(q, Fm.R{{}}, 1n, s0, s, woke, h)) : T.Below(M.gap(), _)
    Fl.more_open(q, Fm.R{{}}, 1n, s0, s, woke, h)), M.snd(Be.Back({R("s")}, k1, 1n, tl), {LT("s","m","l","k1","v","1n","tl")}, r))}}))

def behind_keeps(q, s0, s, woke, {AR}, h, c, g, e, b, sh):
  behind_put(q, s0, s, woke, m, l, v, tl, k1, h, {TT}, Be.behind_one({AR}, {R("s0")}, {R("s")}, g, e, b, Fl.more_rear(q, Fm.R{{}}, 1n, s0, s, woke, h), sh, Be.zero_one_or(m)))

# It is in the middle of one, or idle.
law behind_waits:
'''+''.join(f'  for {x}\n' for x in sp('+q: Fl.Gear, +s0: F.Strip, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +tl: Nat, +k1: Nat')+[f'+c: {C0}','+e: T.Le(k, 1n+k1)'])+f'''  {CEE("s0","m","l","k1","v","1n","tl")}

def wait_open(+q: Fl.Gear, +s0: F.Strip, +k: Nat, +tl: Nat, +k1: Nat, +e: T.Le(k, 1n+k1), o: {O0}) -> {OB("s0","k1","1n","tl")}:
  match o:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{+y}}:
      Inr{{Be.behind_back(k, 0n, tl, k1, {R("s0")}, y, e)}}

def wait_late(+s0: F.Strip, +m: Nat, +l: Nat, +k: Nat, +v: Nat, +tl: Nat, +k1: Nat, +e: T.Le(k, 1n+k1), z: {Z0}) -> {ST("s0","m","l","k1","v","1n","tl")}:
  match z:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{(y, +a)}}:
      Inr{{(y, Be.behind_late(m, l, k, v, tl, k1, {R("s0")}, a, e))}}

def behind_waits(q, s0, m, l, k, v, tl, k1, c, e):
  ({TT}, (wait_open(q, s0, k, tl, k1, e, M.fst({O0}, {Z0}, {R2})), wait_late(s0, m, l, k, v, tl, k1, e, M.snd({O0}, {Z0}, {R2}))))

# ---- The next tick ----

law night_keeps:
  for +q: Fl.Gear
  for +s: F.Strip
  for +m: Nat
  for +l: Nat
  for +k: Nat
  for +c: {CEE("s","m","l","k","1n","1n","0n")}
  {CEE("s","m","l","k","0n","0n","1n")}

def night_open(+q: Fl.Gear, +s: F.Strip, +k: Nat, o: {OB("s","k","1n","0n")}) -> {OB("s","k","0n","1n")}:
  match o:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{+y}}:
      Inr{{Be.night_back(k, {R("s")}, y)}}

def night_late(+s: F.Strip, +m: Nat, +l: Nat, +k: Nat, z: {ST("s","m","l","k","1n","1n","0n")}) -> {ST("s","m","l","k","0n","0n","1n")}:
  match z:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{(y, +a)}}:
      Inr{{(y, Be.night_late(m, l, k, {R("s")}, a))}}

def night_keeps(q, s, m, l, k, c):
  (t, (o, z)) = c
  (t, (night_open(q, s, k, o), night_late(s, m, l, k, z)))
'''
open('/home/user/mindustry-wiki/model/FiveKept.bend','w').write(s)
