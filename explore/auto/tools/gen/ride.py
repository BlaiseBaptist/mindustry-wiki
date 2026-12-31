import sys; sys.path.insert(0,'/tmp/gen')
from feed import imports, EX
from tie import GET, MB
from morn import EF,ET,EV,EN,EFOR,HALL,FREE,QC,QS,W0,GT,GN,HK,C,SA
import day
from day import *
import re
AIM=[(x,ET[x]) for x in EF]+[tuple(x.strip("+").split(": ",1)) for x in re.split(r", (?=\+\w+: )",f"{GT}, {GA}, {Z}")]+[("n1","Nat"),("p1","Nat"),("n2","Nat"),("p2","Nat")]
AT=", ".join(f"+{a}: {b}" for a,b in AIM); AN=", ".join(a for a,b in AIM)
MND=[("cells","+List<B.Cell>"),("order","+List<Nat>"),("clock","Nat"),("warm","Bool"),("l1","Nat"),("l2","Nat"),("d1","Nat"),("d2","Nat"),("xs","+List<Sp.Spot>"),("gc","Nat"),("gs","Nat"),("nc","Nat"),("ns","Nat"),("c","R.Rate"),("d","R.Rate")]
MT=", ".join(f"+{a}: {b}" for a,b in MND); MN=", ".join(a for a,b in MND)
CK2=CK+[("bc",f"T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), {C}))"),("bs",f"T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), {SA}))")]
CK2T=", ".join(f"+{a}: {b}" for a,b in CK2); CK2N=", ".join(a for a,b in CK2)
FE=lambda en,di,ba,it,r:f"B.Feed{{{en}, {di}, {ba}, {it}, {r}}}"
PL=f"B.Plant{{parts, [{FE('enc','dic','bac',C,'c')}, {FE('ens','dis','bas',SA,'d')}]}}"
AIMV=f"Aim{{{AN}}}"; MINDV=f"Mind{{{MN}}}"
SIDE=lambda i,q,n,pp,g,l,d,w,st:f"Ri.Side(owed, {q}, {n}, {pp}, {g}, {l}, {d}, S9.seen({w}, {i}, {PL}, {st}))"
NOW="B.later(clock)"
MORN=f"Mr.Morn({EN}, {GN}, 1n+top, {NOW}, cells, order, xs, gc, gs)"
INV=["{ts == t : M.Timing}",f"{{{PL} == pl : B.Plant}}",f"{{{STATE} == s : B.State}}",f"Facts({AN})","T.Le(clock, 19n)",MORN,f"T.Le(nc, start(warm, {SM('xs',C)}))",f"T.Le(ns, start(warm, {SM('xs',SA)}))",
 SIDE("0n",QC,"n1","p1","gc","l1","d1","w",STATE),SIDE("1n",QS,"n2","p2","gs","l2","d2","w",STATE)]
def dest(h,names,ind="      "):
    o="";cur=h
    for i,n in enumerate(names[:-1]):
        nx=names[-1] if i==len(names)-2 else f"{h}_{i+1}"
        o+=f"{ind}({n}, {nx}) = {cur}\n"; cur=nx
    return o
GETN=lambda nm,ty,var:f"def {nm}(a: Aim) -> {ty}:\n  match a:\n    case Aim{{{', '.join('+'+a for a,b in AIM)}}}:\n      {var}\n\n"
GETM=lambda nm,ty,var:f"def {nm}(g: Mind) -> {ty}:\n  match g:\n    case Mind{{{', '.join('+'+a for a,b in MND)}}}:\n      {var}\n\n"
BIT0="Ri.bit(h, 0n)"; BIT1="Ri.bit(h, 1n)"
def sub(t,**k):
    for a,b in k.items(): t=re.sub(rf"(?<![\w.{{+]){a}(?![\w:])",b.replace("\\","\\\\"),t)
    return t
def dayv(t): return sub(t,ca=BIT0,sa=BIT1,now=NOW)
PLd=dayv(PLANT); F1d=dayv(F1W); F2d=dayv(F2W)
FED=f"S9.fed({PL}, h, {STATE})"
NEXTS=f"S9.after({PL}, h, {STATE})"
LVD=f"B.Live{{{PLd}, {STATE}}}"
LEV=lambda z,i:f"S9.nth_nat(S9.levels_of({z}), {i})"
DEB=lambda lv,n,pp,b,d:f"S9.owed(Nat.is_le(5n, {lv}), R.Rate{{{n}, {pp}}}, {b}, {d})"
SET1=lambda nx:f"Ri.Settled(n1, p1, {BIT0}, d1, {LEV(nx,'0n')}, S9.seen(rest, 0n, {PL}, {nx}))"
SET2=lambda nx:f"Ri.Settled(n2, p2, {BIT1}, d2, {LEV(nx,'1n')}, S9.seen(rest, 1n, {PL}, {nx}))"
STEP=lambda t,a,g,r,y,w,si:f"Step({t}, {a}, {g}, {r}, {y}, {w}, {si})"
H=f'''# All ticks of a checked print: what is kept between two ticks, and that each
# tick keeps it, whatever comes in.

# What stays the same. n1 in 1 + p1 ticks: the coal that is guaranteed, n2 in
# 1 + p2: the sand.
type Aim is Data:
  Aim{{{", ".join(f"{a}: {b}" for a,b in AIM)}}}

# nc and ns: the work held as coal and as sand, as the count takes it.
type Mind is Data:
  Mind{{{", ".join(f"{a}: {b}" for a,b in MND)}}}

def Facts({AT}) -> Data:
  {both([b for a,b in CK2])}

# Before the first tick nothing counts.
def start(warm: Bool, +s: Nat) -> Nat:
  match warm:
    case True{{}}:
      s
    case False{{}}:
      0n

# In the first tick a smelter does nothing yet, so only what is owed counts.
def turned(warm: Bool, +s: Nat, +owed: Nat, +done: Nat) -> Nat:
  match warm:
    case True{{}}:
      s
    case False{{}}:
      Nat.sub(owed, done)

def Inv(+t: M.Timing, a: Aim, g: Mind, r: Ri.Ride) -> Data:
  match a g r:
    case Aim{{{", ".join("+"+a for a,b in AIM)}}} Mind{{{", ".join("+"+a for a,b in MND)}}} Ri.Ride{{+w, +pl, +s}}:
      {both(INV)}

'''
H+=GETN("owes","Nat","owed")+GETN("part","Nat","m")+GETN("coal_most","Nat",BR(C))+GETN("sand_most","Nat",BR(SA))
H+=GETN("size","Nat","List.length(&2, Sp.Spot, Pl.p_kinds(p))")
H+=GETM("coal_on","Nat","nc")+GETM("sand_on","Nat","ns")+GETM("done_on","Nat","Ta.sum(xs, Ta.Worth{})")
H+=f'''# A tick from r to y with w steps of work, in which si silicon leaves.
def Step(+t: M.Timing, +a: Aim, +g: Mind, +r: Ri.Ride, +y: Ri.Ride, +w: Nat, +si: Nat) -> Data:
  Sigma<&2, &2, Mind, +h => {both(["Inv(t, a, h, y)","Tk.Lined(coal_on(g), coal_on(h), owes(a), Nat.mul(part(a), w), coal_most(a))","Tk.Lined(sand_on(g), sand_on(h), owes(a), Nat.mul(part(a), w), sand_most(a))",
   "Tk.Cause(owes(a), Nat.mul(part(a), w), coal_on(h), coal_most(a), sand_on(h), sand_most(a))","Bk.Honest(t, Nat.add(w, done_on(g)), Nat.add(Nat.mul(40n, si), done_on(h)))"])}>

# ---- The first tick ----

def other(+d: Nat, +a: Nat, +e: {{Nat.is_le(d, a) == False{{}} : Bool}}, o: {{Nat.is_le(d, a) == True{{}} : Bool}} | {{Nat.is_lt(a, d) == True{{}} : Bool}}) -> T.Le(a, d):
  match o:
    case Inl{{+x}}:
      Empty.absurd(T.Le(a, d), A.true_false(Equal.trans(Bool, True{{}}, Nat.is_le(d, a), False{{}}, Equal.sym(Bool, Nat.is_le(d, a), True{{}}, x), e)))
    case Inr{{+x}}:
      A.lt_le(a, d, x)

def back_at(b: Bool, +a: Nat, +d: Nat, +e: {{Nat.is_le(d, a) == b : Bool}}) -> M.Both(T.Le(a, Nat.add(Nat.sub(a, d), d)), T.Le(Nat.sub(a, d), a)):
  match b:
    case True{{}}:
      +u = {{Nat.sub(a, d) : Nat}}
      +q = {{A.add_sub_of_le(d, a, e) : {{Nat.add(d, Nat.sub(a, d)) == a : Nat}}}}
      (T.lin(T.Claim{{T.V{{0n}}, T.Plus{{T.V{{2n}}, T.V{{1n}}}}}}, [T.Claim{{T.V{{0n}}, T.Plus{{T.V{{1n}}, T.V{{2n}}}}}}], [a, d, u], (A.le_of_eq(a, Nat.add(d, u), Equal.sym(Nat, Nat.add(d, u), a, q)), Unit{{}}), {{==}}),
        T.lin(T.Claim{{T.V{{2n}}, T.V{{0n}}}}, [T.Claim{{T.Plus{{T.V{{1n}}, T.V{{2n}}}}, T.V{{0n}}}}], [a, d, u], (A.le_of_eq(Nat.add(d, u), a, q), Unit{{}}), {{==}}))
    case False{{}}:
      %Equal.sym(Nat, Nat.sub(a, d), 0n, S9.sub_none(a, d, e)) : M.Both(T.Le(a, Nat.add(_, d)), T.Le(_, a))
      (other(d, a, e, A.le_or_gt(d, a)), A.zero_le(a))

def back(+a: Nat, +d: Nat) -> M.Both(T.Le(a, Nat.add(Nat.sub(a, d), d)), T.Le(Nat.sub(a, d), a)):
  back_at(Nat.is_le(d, a), a, d, {{==}})

def sub_low(+a: Nat, +d: Nat, +b: Nat, +h: T.Le(a, Nat.add(b, d))) -> T.Le(Nat.sub(a, d), b):
  sub_at(Nat.is_le(d, a), a, d, b, {{==}}, h)

# The number that counts after a tick, and that the print holds it.
def Turned(+warm: Bool, +n: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat) -> Data:
  M.Both(Tk.Lined(n, turned(warm, b, owed, done), owed, done, full), T.Le(turned(warm, b, owed, done), b))

def turn_line(warm: Bool, +n: Nat, +a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat, +h: T.Le(n, start(warm, a)), +of: T.Le(1n+owed, full), k: Da2.Kept(a, b, owed, done, full)) -> Turned(warm, n, b, owed, done, full):
  match warm k:
    case True{{}} Inl{{+x}}:
      (Inl{{A.le_trans(Nat.add(n, owed), Nat.add(a, owed), Nat.add(b, done), A.add_le_add(n, a, owed, owed, h, A.le_refl(owed)), x)}}, A.le_refl(b))
    case True{{}} Inr{{+x}}:
      (Inr{{x}}, A.le_refl(b))
    case False{{}} Inl{{+x}}:
      (Inl{{cold_line(n, owed, done, h)}}, sub_low(owed, done, b, A.le_trans(owed, Nat.add(a, owed), Nat.add(b, done), A.le_add_l(a, owed), x)))
    case False{{}} Inr{{+x}}:
      (Inl{{cold_line(n, owed, done, h)}}, A.le_trans(Nat.sub(owed, done), owed, b, M.snd(T.Le(owed, Nat.add(Nat.sub(owed, done), done)), T.Le(Nat.sub(owed, done), owed), back(owed, done)), A.le_trans(owed, full, b, A.le_trans(owed, 1n+owed, full, A.le_succ(owed), of), x)))

def turn_cause(warm: Bool, +owed: Nat, +done: Nat, +c: Nat, +cf: Nat, +s: Nat, +sf: Nat, +of: T.Le(1n+owed, cf), k: Da2.Cold(warm, owed, done, c, cf, s, sf)) -> Tk.Cause(owed, done, turned(warm, c, owed, done), cf, turned(warm, s, owed, done), sf):
  match warm k:
    case w Inl{{+x}}:
      Inl{{x}}
    case True{{}} Inr{{Inl{{+x}}}}:
      Empty.absurd(Tk.Cause(owed, done, c, cf, s, sf), A.true_false(x))
    case True{{}} Inr{{Inr{{Inl{{+x}}}}}}:
      Inr{{Inl{{x}}}}
    case True{{}} Inr{{Inr{{Inr{{+x}}}}}}:
      Inr{{Inr{{x}}}}
    case False{{}} Inr{{+x}}:
      Inr{{Inl{{A.le_trans(1n+Nat.sub(owed, done), 1n+owed, cf, M.snd(T.Le(owed, Nat.add(Nat.sub(owed, done), done)), T.Le(Nat.sub(owed, done), owed), back(owed, done)), of)}}}}

def owed_full(+owed: Nat, +m: Nat, +k: Nat, +b: Nat, +one: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, k)), +hb: T.Le(1n+k, b)) -> T.Le(1n+owed, Nat.mul(m, b)):
  A.le_trans(1n+owed, Nat.mul(m, 1n+k), Nat.mul(m, b), (%Equal.sym(Nat, Nat.mul(m, 1n+k), Nat.add(m, Nat.mul(m, k)), A.mul_succ(m, k)) : T.Le(1n+owed, _)
    A.add_le_add(1n, m, owed, Nat.mul(m, k), one, hw)), A.mul_le_mul_l(m, 1n+k, b, hb))

# ---- The machine as the day sees it ----

def fed_is(h: S9.Haul, {AT}, {MT}) -> {{{LVD} == {FED} : B.Live}}:
  match h:
    case S9.Haul{{Nil{{}}}}:
      {{==}}
    case S9.Haul{{Con{{b, Nil{{}}}}}}:
      {{==}}
    case S9.Haul{{Con{{b, Con{{b2, r}}}}}}:
      {{==}}

'''
SHd=lambda w:dayv(SHUT("r1","k1","r2","k2",w))
H=H.replace("# The number that counts after a tick, and that","""# The number that counts after a tick, and that""")
subat='''def sub_at(q: Bool, +a: Nat, +d: Nat, +b: Nat, +e: {Nat.is_le(d, a) == q : Bool}, +h: T.Le(a, Nat.add(b, d))) -> T.Le(Nat.sub(a, d), b):
  match q:
    case True{}:
      +u = {Nat.sub(a, d) : Nat}
      T.lin(T.Claim{T.V{2n}, T.V{3n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{1n}}}], [a, d, u, b], (A.le_of_eq(Nat.add(d, u), a, A.add_sub_of_le(d, a, e)), (h, Unit{})), {==})
    case False{}:
      %Equal.sym(Nat, Nat.sub(a, d), 0n, S9.sub_none(a, d, e)) : T.Le(_, b)
      A.zero_le(b)

'''
H=H.replace("def sub_low(",subat+"def sub_low(")
H=H.replace("def turn_line(",'''def cold_line(+n: Nat, +owed: Nat, +done: Nat, +h: T.Le(n, 0n)) -> T.Le(Nat.add(n, owed), Nat.add(Nat.sub(owed, done), done)):
  A.le_trans(Nat.add(n, owed), owed, Nat.add(Nat.sub(owed, done), done), A.add_le_add(n, 0n, owed, owed, h, A.le_refl(owed)), M.fst(T.Le(owed, Nat.add(Nat.sub(owed, done), done)), T.Le(Nat.sub(owed, done), owed), back(owed, done)))

def turn_line(''',1)
H+=f'''def levels_shut(+m: B.Plant, +now: Nat, +r1: Nat, +k1: Nat, +r2: Nat, +k2: Nat, w: B.Work) -> {{S9.levels_of(B.live_state(B.after(m, {SHUT("r1","k1","r2","k2","w")}))) == [Nat.min(r1, 5n), Nat.min(r2, 5n)] : +List<Nat>}}:
  match w:
    case B.Work{{+a, +b, +e, +f, +g, +h}}:
      {{==}}

def levels_day({AT}, {MT}, +h: S9.Haul) -> {{S9.levels_of(B.live_state(B.step({LVD}))) == [Nat.min(In.rest_of({F1d}), 5n), Nat.min(In.rest_of({F2d}), 5n)] : +List<Nat>}}:
  Equal.trans(+List<Nat>, S9.levels_of(B.live_state(B.step({LVD}))), S9.levels_of(B.live_state(B.after({PLd}, {dayv(SHUT(f"In.rest_of({F1W})",f"Da2.count_of({F1W})",f"In.rest_of({F2W})",f"Da2.count_of({F2W})",RUN(f"Fe.work_of({F2W})")))}))), [Nat.min(In.rest_of({F1d}), 5n), Nat.min(In.rest_of({F2d}), 5n)],
    Equal.cong(B.After, +List<Nat>, x => S9.levels_of(B.live_state(B.after({PLd}, x))), B.tick({PLd}, {STATE}), {dayv(SHUT(f"In.rest_of({F1W})",f"Da2.count_of({F1W})",f"In.rest_of({F2W})",f"Da2.count_of({F2W})",RUN(f"Fe.work_of({F2W})")))},
      Da2.split_is({EN}, {GAN}, clock, {NOW}, {{==}}, warm, cells, order, {BIT0}, l1, {BIT1}, l2)),
    levels_shut({PLd}, {NOW}, In.rest_of({F1d}), Da2.count_of({F1d}), In.rest_of({F2d}), Da2.count_of({F2d}), {dayv(RUN(f"Fe.work_of({F2W})"))}))

'''
# the day from what is kept
NG=lambda nx,wk,si,a,b:"Da2."+dayv(RESN("NX_","WK_","SI_","LA_","LB_")).replace("NX_",nx).replace("WK_",wk).replace("SI_",si).replace("LA_",a).replace("LB_",b)
LABz=lambda z:f"Tk.labour(ts, {z})"
NZ=lambda z:NG(f"B.live_state(B.step({z}))",LABz(z),f"B.silicon({z})",f"In.rest_of({F1d})",f"In.rest_of({F2d})")
CKd=CKN
MOL=["st0","ou0","fu0","ye0x","frx"]
KEPT=[("lc19","T.Le(clock, 19n)"),("mo",MORN),("s1",SIDE("0n",QC,"n1","p1","gc","l1","d1","w",STATE)),("s2",SIDE("1n",QS,"n2","p2","gs","l2","d2","w",STATE))]
Fx=[("Front",)]
FRO=lambda j,it,q,Q_,g,n:f"Mr.Front(xs, {j}, {it}, {q}, owed, {Q_}, {g})"
SDA=lambda f,i,q,n,pp,g,l,d,s:f"Ri.{f}(owed, {q}, {n}, {pp}, {g}, {l}, {d}, S9.seen(w, {i}, {PL}, {STATE}), {s})"
S1=lambda f:SDA(f,"0n",QC,"n1","p1","gc","l1","d1","s1"); S2=lambda f:SDA(f,"1n",QS,"n2","p2","gs","l2","d2","s2")
L1d=dayv(LO1.replace("Dt.debt","Dt.debt")); L2d=dayv(LO2(F1).replace("work_of","Fe.work_of"))
H+=f'''def later_low(clock: Nat, +h: T.Le(clock, 19n)) -> T.Le(B.later(clock), 19n):
  match clock:
    case 19n+c:
      {{==}}
@@LATER@@
def day_from({AT}, {MT}, {CK2T}, +h: S9.Haul, +w: +List<S9.Haul>, +lc19: T.Le(clock, 19n), +s1: {KEPT[2][1]}, +s2: {KEPT[3][1]}, +low1: {L1d}, +low2: {L2d}, mo: {MORN}) -> {NZ(LVD)}:
  (st0, m1) = mo
  (ou0, m2) = m1
  (fu0, m3) = m2
  (yy, fr) = m3
  (ye0, di0) = yy
  (f1, f2) = fr
  (+frc, f1b) = f1
  (+duc, f1c) = f1b
  (getc, cac) = f1c
  (+frs, f2b) = f2
  (+dus, f2c) = f2b
  (gets, cas) = f2c
  Da2.day_is({SN}, {NOW}, warm, cells, order, xs, gc, gs, {BIT0}, n1, p1, l1, d1, {BIT1}, n2, p2, l2, d2, {CKN}, {MON}, {S1("side_c")}, {S1("side_b")}, {S1("side_d")}, {S2("side_c")}, {S2("side_b")}, {S2("side_d")}, clock, {{==}}, later_low(clock, lc19), low1, low2)

# The same for the machine with its arrivals, from the guarantee.
def low_of(+n: Nat, +pp: Nat, +b: Bool, +dd: Nat, +i: Nat, +z: B.State, +u: Nat, +r: Nat, +ls: +List<Nat>, +e: {{S9.levels_of(z) == ls : +List<Nat>}}, +el: {{S9.nth_nat(ls, i) == Nat.min(r, 5n) : Nat}}, +log: +List<S9.Seen>, +h: Ri.Settled(n, pp, b, dd, S9.nth_nat(S9.levels_of(z), i), log)) -> T.Le(Dt.debt(r, n, pp, b, dd), pp):
  %el : T.Le(S9.owed(Nat.is_le(5n, _), R.Rate{{n, pp}}, b, dd), pp)
  %e : T.Le(S9.owed(Nat.is_le(5n, S9.nth_nat(_, i)), R.Rate{{n, pp}}, b, dd), pp)
  Ri.settled_low(n, pp, b, dd, S9.nth_nat(S9.levels_of(z), i), log, h)

def step_night({AT}, {MT}, {CK2T}, +h: S9.Haul, +rest: +List<S9.Haul>, +w: +List<S9.Haul>, +lc19: T.Le(clock, 19n), +mo: {MORN}, +s1: {KEPT[2][1]}, +s2: {KEPT[3][1]}, +zl: B.Live, +ez: {{{LVD} == zl : B.Live}},
  +e1: Ri.Settled(n1, p1, {BIT0}, d1, {LEV("B.live_state(B.step(zl))","0n")}, S9.seen(rest, 0n, {PL}, B.live_state(B.step(zl)))), +e2: Ri.Settled(n2, p2, {BIT1}, d2, {LEV("B.live_state(B.step(zl))","1n")}, S9.seen(rest, 1n, {PL}, B.live_state(B.step(zl))))) -> {NZ("zl")}:
  +ev = {{(%ez : {{S9.levels_of(B.live_state(B.step(_))) == [Nat.min(In.rest_of({F1d}), 5n), Nat.min(In.rest_of({F2d}), 5n)] : +List<Nat>}}
    levels_day({AN}, {MN}, h)) : {{S9.levels_of(B.live_state(B.step(zl))) == [Nat.min(In.rest_of({F1d}), 5n), Nat.min(In.rest_of({F2d}), 5n)] : +List<Nat>}}}}
  %ez : {NZ("_")}
  day_from({AN}, {MN}, {CK2N}, h, w, lc19, s1, s2,
    low_of(n1, p1, {BIT0}, d1, 0n, B.live_state(B.step(zl)), 0n, In.rest_of({F1d}), [Nat.min(In.rest_of({F1d}), 5n), Nat.min(In.rest_of({F2d}), 5n)], ev, {{==}}, S9.seen(rest, 0n, {PL}, B.live_state(B.step(zl))), e1),
    low_of(n2, p2, {BIT1}, d2, 1n, B.live_state(B.step(zl)), 0n, In.rest_of({F2d}), [Nat.min(In.rest_of({F1d}), 5n), Nat.min(In.rest_of({F2d}), 5n)], ev, {{==}}, S9.seen(rest, 1n, {PL}, B.live_state(B.step(zl))), e2), mo)

# ---- What is kept after the tick ----

def side_as(+i: Nat, +pl: B.Plant, +w: +List<S9.Haul>, +s: B.State, +z: B.State, +e: {{s == z : B.State}}, +owed: Nat, +k: Nat, +n: Nat, +pp: Nat, +g: Nat, +l: Nat, +o: Nat, +h: Ri.Side(owed, k, n, pp, g, l, o, S9.seen(w, i, pl, s))) -> Ri.Side(owed, k, n, pp, g, l, o, S9.seen(w, i, pl, z)):
  %e : Ri.Side(owed, k, n, pp, g, l, o, S9.seen(w, i, pl, _))
  h

'''
later="".join(f"    case {i}n:\n      {{==}}\n" for i in range(19))
H=H.replace("@@LATER@@",'''    case +c:
      later_go(c, h)
''')
NXs="B.State{cells2, order2, [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], "+NOW+", True{}, False{}}"
YM=f"Mind{{cells2, order2, {NOW}, True{{}}, Nat.min(lv1, 5n), Nat.min(lv2, 5n), {DEB('Nat.min(lv1, 5n)','n1','p1',BIT0,'d1')}, {DEB('Nat.min(lv2, 5n)','n2','p2',BIT1,'d2')}, ys, g1, g2, turned(warm, {SM('ys',C)}, owed, Nat.mul(m, work)), turned(warm, {SM('ys',SA)}, owed, Nat.mul(m, work)), c, d}}"
FACTS="("+", (".join(CK2N.split(", ")[:-1])+", "+CK2N.split(", ")[-1]+")"*(len(CK2)-1)
def newside(i,q,n,pp,g,lv,b,dd,cv,s,e):
    st=NXs; nl=f"Nat.min({lv}, 5n)"
    A_=S1 if i=="0n" else S2
    return f"""side_as({i}, {PL}, rest, nx, {st}, en, owed, {q}, {n}, {pp}, {g}, {nl}, {DEB(nl,n,pp,b,dd)},
          Ri.side_next(owed, {q}, {n}, {pp}, {g}, {nl}, {b}, {dd}, {LEV('nx',i)}, S9.seen(rest, {i}, {PL}, nx), Equal.cong(B.State, Nat, y => {LEV('y',i)}, nx, {st}, en), {A_('side_a')}, {A_('side_b')}, {cv}, {e}))"""
H+=f'''def step_new({AT}, {MT}, {CK2T}, +h: S9.Haul, +rest: +List<S9.Haul>, +w: +List<S9.Haul>, +lc19: T.Le(clock, 19n), +hc: T.Le(nc, start(warm, {SM('xs',C)})), +hs: T.Le(ns, start(warm, {SM('xs',SA)})), +s1: {KEPT[2][1]}, +s2: {KEPT[3][1]}, +nx: B.State, +work: Nat, +si: Nat, +lv1: Nat, +lv2: Nat,
  +e1: {SET1("nx")}, +e2: {SET2("nx")}, go: {NG("nx","work","si","lv1","lv2")}) -> {STEP("ts",AIMV,MINDV,f"Ri.Ride{{w, {PL}, {STATE}}}",f"Ri.Ride{{rest, {PL}, nx}}","work","si")}:
  (+cells2, a1) = go
  (+order2, a2) = a1
  (+ys, a3) = a2
  (+g1, a4) = a3
  (+g2, a5) = a4
  (enx, a6) = a5
  (mo2, a7) = a6
  (cv1, a8) = a7
  (cv2, a9) = a8
  (kc2, b1) = a9
  (ks2, b2) = b1
  (co, ho) = b2
  +en = enx
  +ofc = {{owed_full(owed, m, Pl.p_k(p), Pl.brim(Pl.p_k(p), {C}), some, hw, bc) : T.Le(1n+owed, {BR(C)})}}
  +ofs = {{owed_full(owed, m, Pl.p_k(p), Pl.brim(Pl.p_k(p), {SA}), some, hw, bs) : T.Le(1n+owed, {BR(SA)})}}
  +done = {{Nat.mul(m, work) : Nat}}
  +tc = {{turn_line(warm, nc, {SM('xs',C)}, {SM('ys',C)}, owed, done, {BR(C)}, hc, ofc, kc2) : Turned(warm, nc, {SM('ys',C)}, owed, done, {BR(C)})}}
  +tz = {{turn_line(warm, ns, {SM('xs',SA)}, {SM('ys',SA)}, owed, done, {BR(SA)}, hs, ofs, ks2) : Turned(warm, ns, {SM('ys',SA)}, owed, done, {BR(SA)})}}
  +nc2 = {{turned(warm, {SM('ys',C)}, owed, done) : Nat}}
  +ns2 = {{turned(warm, {SM('ys',SA)}, owed, done) : Nat}}
  ({YM},
    (({{==}}, ({{==}}, (Equal.sym(B.State, nx, {NXs}, en), ({FACTS}, (later_low(clock, lc19), (mo2,
      (M.snd(Tk.Lined(nc, nc2, owed, done, {BR(C)}), T.Le(nc2, {SM('ys',C)}), tc), (M.snd(Tk.Lined(ns, ns2, owed, done, {BR(SA)}), T.Le(ns2, {SM('ys',SA)}), tz),
        ({newside("0n",QC,"n1","p1","g1","lv1",BIT0,"d1","cv1","s1","e1")},
         {newside("1n",QS,"n2","p2","g2","lv2",BIT1,"d2","cv2","s2","e2")}))))))))),
      (M.fst(Tk.Lined(nc, nc2, owed, done, {BR(C)}), T.Le(nc2, {SM('ys',C)}), tc), (M.fst(Tk.Lined(ns, ns2, owed, done, {BR(SA)}), T.Le(ns2, {SM('ys',SA)}), tz),
        (turn_cause(warm, owed, done, {SM('ys',C)}, {BR(C)}, {SM('ys',SA)}, {BR(SA)}, ofc, co), ho)))))

# h: what comes, rest: what comes after it.
def step_any({AT}, {MT}, {CK2T}, +h: S9.Haul, +rest: +List<S9.Haul>, +w: +List<S9.Haul>, +lc19: T.Le(clock, 19n), +mo: {MORN}, +hc: T.Le(nc, start(warm, {SM('xs',C)})), +hs: T.Le(ns, start(warm, {SM('xs',SA)})), +s1: {KEPT[2][1]}, +s2: {KEPT[3][1]},
  +e1: {SET1(NEXTS)}, +e2: {SET2(NEXTS)}) -> {STEP("ts",AIMV,MINDV,f"Ri.Ride{{w, {PL}, {STATE}}}",f"Ri.Ride{{rest, {PL}, {NEXTS}}}",LABz(FED),f"B.silicon({FED})")}:
  step_new({AN}, {MN}, {CK2N}, h, rest, w, lc19, hc, hs, s1, s2, {NEXTS}, {LABz(FED)}, B.silicon({FED}), In.rest_of({F1d}), In.rest_of({F2d}), e1, e2,
    step_night({AN}, {MN}, {CK2N}, h, rest, w, lc19, mo, s1, s2, {FED}, fed_is(h, {AN}, {MN}), e1, e2))

'''
RW=f"Ri.Ride{{w, {PL}, {STATE}}}"
COM="Ri.both_come()"
def nilset(i,n,pp,dd,s):
    A_=S1 if i=="0n" else S2
    nx=f"S9.after({PL}, {COM}, {STATE})"
    lv=LEV(nx,i)
    f=lambda x:A_(x).replace("S9.seen(w,","S9.seen(Nil{},")
    return f"M.joined(Nat.is_le({DEB(lv,n,pp,'True{}',dd)}, {pp}), True{{}}, Ri.come_owes(Nat.is_le(5n, {lv}), {n}, {pp}, {dd}, {f('side_a')}, {f('side_d')}), {{==}})"
con=lambda f:f.replace("S9.seen(w,","S9.seen(h <> r,")
RIDEV=f"Ri.Ride{{w, pl, s}}"
def stepv(ts,pl,s,t="t"): 
    r=f"Ri.Ride{{w, {pl}, {s}}}"
    return STEP(ts,AIMV,MINDV,r,f"Ri.next({r})",f"Tk.labour({ts}, Ri.now({r}))",f"B.silicon(Ri.now({r}))")
H+=f'''def ride_on(w: +List<S9.Haul>, {AT}, {MT}, {CK2T}, +lc19: T.Le(clock, 19n), +mo: {MORN}, +hc: T.Le(nc, start(warm, {SM('xs',C)})), +hs: T.Le(ns, start(warm, {SM('xs',SA)})), +s1: {KEPT[2][1]}, +s2: {KEPT[3][1]}) -> {stepv("ts",PL,STATE)}:
  match w:
    case Nil{{}}:
      step_any({AN}, {MN}, {CK2N}, {COM}, Nil{{}}, Nil{{}}, lc19, mo, hc, hs, s1, s2, {nilset("0n","n1","p1","d1","s1")}, {nilset("1n","n2","p2","d2","s2")})
    case Con{{+h, +r}}:
      step_any({AN}, {MN}, {CK2N}, h, r, h <> r, lc19, mo, hc, hs, s1, s2, {con(S1("side_e"))}, {con(S2("side_e"))})

law ride:
  for +t: M.Timing
  for a: Aim
  for g: Mind
  for r: Ri.Ride
  for +i: Inv(t, a, g, r)
  Step(t, a, g, r, Ri.next(r), Tk.labour(t, Ri.now(r)), B.silicon(Ri.now(r)))

def ride(t, a, g, r, i):
  match a g r:
    case Aim{{{", ".join("+"+a for a,b in AIM)}}} Mind{{{", ".join("+"+a for a,b in MND)}}} Ri.Ride{{+w, +pl, +s}}:
{dest("i",["et","ep","es","fa","iz"])}{dest("fa",CK2N.split(", "))}{dest("iz",["lc19","mo","hc","hs","s1","s2"])}      %et : {stepv("_","pl","s")}
      %ep : {stepv("ts","_","s")}
      %es : {stepv("ts",PL,"_")}
      ride_on(w, {AN}, {MN}, {CK2N}, lc19, mo, hc, hs, s1, s2)
'''
# later: helper for small clocks
H=H.replace("def later_low(","""def later_go(c: Nat, +h: T.Le(c, 19n)) -> T.Le(B.later(c), 19n):
  match c:
"""+later+"""    case 19n+c:
      {==}

def later_low(""").replace('''    case 19n+c:
      {==}
    case +c:
      later_go(c, h)
''','''    case +c:
      later_go(c, h)
''') if False else H.replace('''    case +c:
      later_go(c, h)
''',later)
EX3=EX+[f"import ./{f}.bend as {n}" for f,n in [("AutoTally","Ta"),("AutoGoes","Go"),("AutoTie","Ti"),("AutoNight","Ni"),("AutoMorn","Mr"),("AutoInlet","In"),("AutoFed","Fe"),("AutoCaps","Ca"),("AutoScene","Sc"),("AutoState","S"),("ThreeDebt","Dt"),("AutoDay","Da2"),("AnySupply","S9"),("ThreeRide","Ri"),("ThreeTick","Tk"),("AutoBooks","Bk"),("AutoWork","Wk"),("AutoWake","Wa"),("Law","Lw"),("Rate","R"),("Ports","P"),("AutoTall","Tl"),("AutoTurn","Tu"),("AutoSell","Sl")]]
if __name__=="__main__":
    H=H.replace("Da2.","Dy.");EX3=[x.replace("as Da2","as Dy") for x in EX3]
    open('/home/user/mindustry-wiki/model/AutoRide.bend','w').write(imports(H,EX3)+H)
