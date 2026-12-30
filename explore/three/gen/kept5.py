#!/usr/bin/env python3
"""Writes model/FiveKept.bend."""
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
  A.le_trans(Nat.mul(32n, r), 1312n, 2048n, A.mul_le_mul_l(32n, r, 41n, h), {{==}})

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
    case Inr{{(y, a)}}:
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
    case Inr{{(y, a)}}:
      Empty.absurd({GOAL}, A.false_true(Be.two_stale({A0}, {R("s0")}, {R("s")}, a, e, b)))

'''
ZZ=f'M.snd({OB("s0","k","w","tl")}, {ST("s0","m","l","k","0n","w","tl")}, M.snd({TOP("s0")}, M.Both({OB("s0","k","w","tl")}, {ST("s0","m","l","k","0n","w","tl")}), c))'
OO=ZZ.replace('M.snd(','M.fst(',1)
s+=f'''def none_stale({V0}, +q: Fl.Gear, +s0: F.Strip, +e: {CR("0n")}, +b: {LIM}, z: {ST("s0","m","l","k","0n","w","tl")}) -> {ST("s0","m1","l1","k","1n","w","tl")}:
  match z:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{(y, a)}}:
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
    case Inr{{(y, a)}}:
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
    case Inr{{(y, a)}}:
      Inr{{(y, Be.night_late(m, l, k, {R("s")}, a))}}

def night_keeps(q, s, m, l, k, c):
  (t, (o, z)) = c
  (t, (night_open(q, s, k, o), night_late(s, m, l, k, z)))
'''
open('model/FiveKept.bend','w').write(s)

CELLS=['B.Smelt{y0, y1, y2, y3, y4}','B.Held{y0, y1, y2, y3, y4, y5, y6}','B.Lanes{y0, y1, y2, y3, y4}','B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}','B.Flips{y0, y1, y2, y3}','B.Lift{y0, y1, y2}','B.Tray{y0, y1, y2, y3, y4, y5}','B.Still{}']
SPR=lambda n,x:f'Fs.Spread(T.val(Fl.q_mid(q)), {n}, {x})'
AF='M.Both(Fs.Spread(mm, Nat.add(n, 32n), Sh.load_of(r)), T.Le(Fs.items(Sh.load_of(r)), most))'
B1='k, w, 0n'
t=f'''
# ---- The belt is visited ----

def on_it(+mm: Nat, +n: Nat, +most: Nat, r: B.Moved, h: Fs.After(mm, n, most, r)) -> {AF}:
  match r:
    case B.Moved{{B.Belt{{load, low, nap}}, w}}:
      h
'''+''.join(f'    case B.Moved{{{c}, w}}:\n      Empty.absurd({AF.replace("Sh.load_of(r)","M.Empty{}")}, h)\n' for c in CELLS)+f'''
def rolls(+q: Fl.Gear, +f: Fl.Fit(q), h: Sh.Here, +n: Nat, +mm: Nat, +p: Fs.Spread(mm, n, F.s_load(Sh.strip(Sh.w_of(h), Sh.z_of(h))))) ->
    M.Both(Fs.Spread(mm, Nat.add(n, 32n), Sh.load_of(Sh.rolled(q, h))), T.Le(Fs.items(Sh.load_of(Sh.rolled(q, h))), Fs.items(F.s_load(Sh.strip(Sh.w_of(h), Sh.z_of(h)))))):
  match h:
    case Sh.Here{{+t, +l, +b, +k, +w, +z, +rest}}:
      on_it(mm, n, Fs.items(F.s_load(Sh.strip(w, z))), Sh.rolled(q, Sh.Here{{t, l, b, k, w, z, rest}}), (%Equal.sym(U32, Fl.q_s(q), Fs.speed(), Fl.fit_plain(q, f)) :
        Fs.After(mm, n, Fs.items(F.s_load(Sh.strip(w, z))), B.roll(F.s_load(Sh.strip(w, z)), F.s_nap(Sh.strip(w, z)), _, M.one(), Sh.P.parts(t, l), k, B.Lane{{Sh.at(w), Some{{Sh.rim(w)}}, Sh.rot_of(w)}}, F.work_at(b, z, rest)))
        Fs.spread_is(F.s_load(Sh.strip(w, z)), mm, n, F.s_nap(Sh.strip(w, z)), Sh.P.parts(t, l), k, B.Lane{{Sh.at(w), Some{{Sh.rim(w)}}, Sh.rot_of(w)}}, F.work_at(b, z, rest), p)))

def tops_from(load: M.Load, +mm: Nat, +n: Nat, +h: Fs.Spread(mm, n, load)) -> Fs.Spread(0n, 0n, load):
  match load:
    case M.Empty{{}}:
      Unit{{}}
    case M.One{{+a, +p}}:
      Op.spot0(p, 0n, Fs.spot_top(mm, n, p, h))
    case M.Two{{+a, +p, +b, +q}}:
      (hp, (hq, t)) = h
      (Op.spot0(p, 0n, Fs.spot_top(mm, n, p, hp)), (Op.spot0(q, 0n, Fs.spot_top(mm, n, q, hq)), t))
    case M.Three{{+a, +p, +b, +q, +c, +r}}:
      (hp, (hq, (hr, t))) = h
      (Op.spot0(p, 0n, Fs.spot_top(mm, n, p, hp)), (Op.spot0(q, 0n, Fs.spot_top(mm, n, q, hq)), (Op.spot0(r, 0n, Fs.spot_top(mm, n, r, hr)), t)))

def past_by(+e: Nat, +g: U32, +mm: Nat, +n: Nat, +p: U32, +a: T.Le(Nat.add(T.val(g), e), mm), +b: T.Le(n, e), +h: Fs.Spot(mm, n, p)) -> T.Below(g, p):
  T.val_le(g, p, T.le_cancel(e, T.val(g), T.val(p), (%A.add_comm(T.val(g), e) : T.Le(_, Nat.add(e, T.val(p)))
    (%A.add_comm(T.val(p), e) : T.Le(Nat.add(T.val(g), e), _)
      A.le_trans(Nat.add(T.val(g), e), mm, Nat.add(T.val(p), e), a, A.le_trans(mm, Nat.add(T.val(p), n), Nat.add(T.val(p), e), Fs.spot_low(mm, n, p, h), A.add_le_add_l(T.val(p), n, e, b)))))))

def past_gap(+g: U32, +mm: Nat, +n: Nat, +p: U32, +a: T.Le(Nat.add(T.val(g), 2048n), mm), +b: T.Le(n, 2048n), +h: Fs.Spot(mm, n, p)) -> T.Below(g, p):
  past_by(2048n, g, mm, n, p, a, b, h)

def pick_past(b: Bool, +g: U32, +x: U32, +y: U32, +hx: T.Below(g, x), +hy: T.Below(g, y)) -> T.Below(g, M.pick(b, x, y)):
  match b:
    case True{{}}:
      hx
    case False{{}}:
      hy

def lower_past(+g: U32, +x: U32, +y: U32, +hx: T.Below(g, x), +hy: T.Below(g, y)) -> T.Below(g, M.lower(x, y)):
  pick_past(U32.is_lt(y, x), g, y, x, hy, hx)

def all_past(load: M.Load, +g: U32, +mm: Nat, +n: Nat, +o: T.Below(g, M.one()), +a: T.Le(Nat.add(T.val(g), 2048n), mm), +b: T.Le(n, 2048n), +h: Fs.Spread(mm, n, load)) -> T.Below(g, Dr.lowest(load)):
  match load:
    case M.Empty{{}}:
      o
    case M.One{{+i, +p}}:
      past_gap(g, mm, n, p, a, b, h)
    case M.Two{{+i, +p, +j, +q}}:
      (hp, (hq, t)) = h
      lower_past(g, p, q, past_gap(g, mm, n, p, a, b, hp), past_gap(g, mm, n, q, a, b, hq))
    case M.Three{{+i, +p, +j, +q, +c, +r}}:
      (hp, (hq, (hr, t))) = h
      lower_past(g, M.lower(p, q), r, lower_past(g, p, q, past_gap(g, mm, n, p, a, b, hp), past_gap(g, mm, n, q, a, b, hq)), past_gap(g, mm, n, r, a, b, hr))

def gap_is(+q: Fl.Gear, +f: Fl.Fit(q)) -> {{M.gap() == Fl.q_g(q) : U32}}:
  Dr.speed_apart(Fl.q_o(q), Fl.q_g(q), Fl.q_s(q), Fl.q_v(q), 12n, Fl.fit_speed(q, f))

def gap_one(+q: Fl.Gear, +f: Fl.Fit(q)) -> T.Below(Fl.q_g(q), M.one()):
  %gap_is(q, f) : T.Below(_, M.one())
  {{==}}

def fallen(+r: Nat, r0: Nat, +n: Nat, +a: T.Le(18n, r), +b: T.Le(r, A.pred(r0)), +c: T.Le(Nat.add(n, Nat.mul(32n, r0)), 2048n)) -> T.Le(Nat.add(Nat.add(n, 32n), Nat.mul(32n, r)), 2048n):
  match r0:
    case 0n:
      Empty.absurd(T.Le(Nat.add(Nat.add(n, 32n), Nat.mul(32n, r)), 2048n), A.false_true(A.le_trans(18n, r, 0n, a, b)))
    case 1n++p:
      A.le_trans(Nat.add(Nat.add(n, 32n), Nat.mul(32n, r)), Nat.add(n, Nat.mul(32n, 1n+p)), 2048n,
        A.le_trans(Nat.add(Nat.add(n, 32n), Nat.mul(32n, r)), Nat.add(Nat.add(n, 32n), Nat.mul(32n, p)), Nat.add(n, Nat.mul(32n, 1n+p)), A.add_le_add_l(Nat.add(n, 32n), Nat.mul(32n, r), Nat.mul(32n, p), A.mul_le_mul_l(32n, r, p, b)),
          T.lin(T.Claim{{T.Plus{{T.Plus{{T.V{{0n}}, T.K{{32n}}}}, T.Times{{32n, T.V{{1n}}}}}}, T.Plus{{T.V{{0n}}, T.Times{{32n, T.Plus{{T.K{{1n}}, T.V{{1n}}}}}}}}}}, [], [n, p], Unit{{}}, {{==}})), c)

def one_less(+r: Nat, r0: Nat, +b: T.Le(r, A.pred(r0))) -> St.OneOf(T.Le(1n+r, r0), {{r == 0n : Nat}}):
  match r0:
    case 0n:
      Inr{{A.le_zero(r, b)}}
    case 1n+p:
      Inl{{b}}
'''
GL='Op.Cee(q, s, m, l, k, v, w, 0n)'
OS=OB('s','k','w','0n'); PQ='+q: Fl.Gear, +f: Fl.Fit(q), +ro: Op.Room(q), +h: Sh.Here, +s0: F.Strip, +s: F.Strip'
S0='Sh.strip(Sh.w_of(h), Sh.z_of(h))'
t+=f'''
def keep_open({PQ}, +is0: {{{S0} == s0 : F.Strip}}, +la0: Fl.Lane(q, F.Cee{{}}, s0), +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{{}}, F.s_due(s), F.s_load(s)), +e: {FR("s")}, +d: {{F.s_load(s) == Sh.load_of(Sh.rolled(q, h)) : M.Load}},
  +fa: T.Le({R("s")}, A.pred({R("s0")})), +a: T.Le(18n, {R("s")}), +n: Nat, +c: T.Le(Dr.many(F.s_due(s0)), 2n), +p: {SPR("n","F.s_load(s0)")}, +y: T.Le(Nat.add(n, Nat.mul(32n, {R("s0")})), 2048n)) -> Op.Openly(q, s):
  +x = {{rolls(q, f, h, n, T.val(Fl.q_mid(q)), (%Equal.sym(F.Strip, {S0}, s0, is0) : {SPR("n","F.s_load(_)")}
    p)) : M.Both({SPR("Nat.add(n, 32n)","Sh.load_of(Sh.rolled(q, h))")}, T.Le(Fs.items(Sh.load_of(Sh.rolled(q, h))), Fs.items(F.s_load({S0}))))}}
  +x1 = {{(%Equal.sym(M.Load, F.s_load(s), Sh.load_of(Sh.rolled(q, h)), d) : {SPR("Nat.add(n, 32n)","_")}
    M.fst({SPR("Nat.add(n, 32n)","Sh.load_of(Sh.rolled(q, h))")}, T.Le(Fs.items(Sh.load_of(Sh.rolled(q, h))), Fs.items(F.s_load({S0}))), x)) : {SPR("Nat.add(n, 32n)","F.s_load(s)")}}}
  +x2 = {{(%Equal.sym(M.Load, F.s_load(s), Sh.load_of(Sh.rolled(q, h)), d) : T.Le(Fs.items(_), Fs.items(F.s_load(s0)))
    (%is0 : T.Le(Fs.items(Sh.load_of(Sh.rolled(q, h))), Fs.items(F.s_load(_)))
      M.snd({SPR("Nat.add(n, 32n)","Sh.load_of(Sh.rolled(q, h))")}, T.Le(Fs.items(Sh.load_of(Sh.rolled(q, h))), Fs.items(F.s_load({S0}))), x))) : T.Le(Fs.items(F.s_load(s)), Fs.items(F.s_load(s0)))}}
  +y1 = {{fallen({R("s")}, {R("s0")}, n, a, fa, y) : T.Le(Nat.add(Nat.add(n, 32n), Nat.mul(32n, {R("s")})), 2048n)}}
  ((%Equal.sym(Nat, Dr.many(F.s_due(s)), Fs.items(F.s_load(s)), Op.many_items(F.s_due(s), F.s_load(s), Fl.q_o(q), Fl.q_v(q), row)) : T.Le(_, 2n)
    A.le_trans(Fs.items(F.s_load(s)), Fs.items(F.s_load(s0)), 2n, x2, (%Op.many_items(F.s_due(s0), F.s_load(s0), Fl.q_o(q), Fl.q_v(q), Fl.lane_row(q, F.Cee{{}}, s0, la0)) : T.Le(_, 2n)
      c))), ((%Equal.sym(U32, F.s_low(s), Dr.lowest(F.s_load(s)), e) : T.Below(M.gap(), _)
        (%Equal.sym(U32, M.gap(), Fl.q_g(q), gap_is(q, f)) : T.Below(_, Dr.lowest(F.s_load(s)))
          all_past(F.s_load(s), Fl.q_g(q), T.val(Fl.q_mid(q)), Nat.add(n, 32n), gap_one(q, f), ro, A.le_trans(Nat.add(n, 32n), Nat.add(Nat.add(n, 32n), Nat.mul(32n, {R("s")})), 2048n, A.le_add_r(Nat.add(n, 32n), Nat.mul(32n, {R("s")})), y1), x1))), (Nat.add(n, 32n), (x1, y1))))

def keep_opened({PQ}, +is0: {{{S0} == s0 : F.Strip}}, +la0: Fl.Lane(q, F.Cee{{}}, s0), +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{{}}, F.s_due(s), F.s_load(s)), +e: {FR("s")}, +d: {{F.s_load(s) == Sh.load_of(Sh.rolled(q, h)) : M.Load}},
  +fa: T.Le({R("s")}, A.pred({R("s0")})), +a: T.Le(18n, {R("s")}), x: Op.Openly(q, s0)) -> Op.Openly(q, s):
  (c, x1) = x
  (g, y) = x1
  (+n, y1) = y
  (p, u) = y1
  keep_open(q, f, ro, h, s0, s, is0, la0, row, e, d, fa, a, n, c, p, u)

def keep_or({PQ}, +is0: {{{S0} == s0 : F.Strip}}, +la0: Fl.Lane(q, F.Cee{{}}, s0), +row: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{{}}, F.s_due(s), F.s_load(s)), +e: {FR("s")}, +d: {{F.s_load(s) == Sh.load_of(Sh.rolled(q, h)) : M.Load}},
  +fa: T.Le({R("s")}, A.pred({R("s0")})), +k: Nat, +w: Nat, +tl: Nat, +t1: T.Le(tl, 1n), o: {OB("s0","k","w","tl")}, c: {{Nat.is_lt({R("s")}, 18n) == True{{}} : Bool}} | {{Nat.is_le(18n, {R("s")}) == True{{}} : Bool}}) -> {OS}:
  match o c:
    case Inr{{+b}} _:
      Inr{{Be.belt_back(k, w, tl, {R("s0")}, {R("s")}, b, t1, one_less({R("s")}, {R("s0")}, fa))}}
    case Inl{{x}} Inl{{+z}}:
      Inr{{Inl{{A.succ_le_of_lt({R("s")}, 18n, z)}}}}
    case Inl{{x}} Inr{{+z}}:
      Inl{{keep_opened(q, f, ro, h, s0, s, is0, la0, row, e, d, fa, z, x)}}

def keep_tops({PQ}, +is0: {{{S0} == s0 : F.Strip}}, +d: {{F.s_load(s) == Sh.load_of(Sh.rolled(q, h)) : M.Load}}, +p: {TOP("s0")}) -> {TOP("s")}:
  %Equal.sym(M.Load, F.s_load(s), Sh.load_of(Sh.rolled(q, h)), d) : Fs.Spread(0n, 0n, _)
  tops_from(Sh.load_of(Sh.rolled(q, h)), 0n, 32n, M.fst(Fs.Spread(0n, 32n, Sh.load_of(Sh.rolled(q, h))), T.Le(Fs.items(Sh.load_of(Sh.rolled(q, h))), Fs.items(F.s_load({S0}))),
    rolls(q, f, h, 0n, 0n, (%Equal.sym(F.Strip, {S0}, s0, is0) : Fs.Spread(0n, 0n, F.s_load(_))
      p))))

law belt_keeps:
'''+''.join(f'  for {x}\n' for x in sp(PQ)+[f'+is0: {{{S0} == s0 : F.Strip}}','+la0: Fl.Lane(q, F.Cee{}, s0)','+sd: Nat']+sp('+m: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +tl: Nat')+['+t1: T.Le(tl, 1n)','+mo: Sh.Moves(q, h, s0, s, sd)','+c: '+CEE("s0","m","l","k","v","w","tl")])+f'''  {GL}

def belt_keeps(q, f, ro, h, s0, s, is0, la0, sd, m, l, k, v, w, tl, t1, mo, c):
  (+row, (+e, (roof, (many, (+fa, (+d, nap)))))) = mo
  (p, (o, z)) = c
  (keep_tops(q, f, ro, h, s0, s, is0, d, p), (keep_or(q, f, ro, h, s0, s, is0, la0, row, e, d, fa, k, w, tl, t1, o, A.lt_or_ge({R("s")}, 18n)), Inl{{e}}))
'''
open('model/FiveKept.bend','a').write(t.replace('Sh.P.','P.').replace("Sh.w_of(h)","Sh.w_of(h)"))
x=open('model/FiveKept.bend').read().replace('import ./FiveBehind.bend as Be\n','import ./FiveBehind.bend as Be\nimport ./FiveBoard.bend as P\n',1)
open('model/FiveKept.bend','w').write(x)
