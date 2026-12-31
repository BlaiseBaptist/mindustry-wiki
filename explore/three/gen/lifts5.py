#!/usr/bin/env python3
"""Writes model/FiveLifts.bend: a visit of the unloader 6 or 8 keeps what FiveFacts.bend says of the tick."""
from facts5 import F_,N,AT,PROJ,P
from turns5 import IMP,CNT,ARGS,VARS,C,Z,TURN,law_head,K
out=[];w=out.append
def tupl(ps): return ps[0] if len(ps)==1 else f'({ps[0]}, {tupl(ps[1:])})'
w(IMP.replace('import ./FiveCook.bend as Ck\n','import ./FiveBoard.bend as P\nimport ./FiveCook.bend as Ck\nimport ./FiveCooks.bend as Co\nimport ./FiveEight.bend as E8\nimport ./FiveEightGo.bend as G8\n').replace('import ./FiveLanes','import ./FiveHoist.bend as Hi\nimport ./FiveLanes').replace('import ./FiveMoves','import ./FiveLift.bend as Li\nimport ./FiveMoves').replace('import ./FiveSilica.','import ./FiveRolls.bend as Ro\nimport ./FiveSilica.').replace('import ./FiveState','import ./FiveSix.bend as S\nimport ./FiveSixGo.bend as G\nimport ./FiveSixOre.bend as So\nimport ./FiveSixSi.bend as Si\nimport ./FiveState').replace('import ./Stock','import ./PhaseEnd.bend as En\nimport ./Stock')+'''
# A visit of the unloader 6 or 8 keeps what FiveFacts.bend says of the tick.
# Written by explore/three/gen/lifts5.py.

def arms_of(+d: Cl.Gear, '''.replace('+d: Cl.Gear','+e: Ff.Env')+VARS+''', +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Rest(Ff.e_d(e), '''+C()+''', done, todo)) -> Ff.Arms(u, v):
  (a, (b, c)) = h
  b

# ---- What the unloader 6 can and can't move ----

def can6_of(c: M.Item, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +h: M.Yes(Li.cans(S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n, c))) -> Ff.Can6(c, z):
  match c:
    case M.Silicon{}:
      Unit{}
'''+''.join(f'''    case M.{o}{{}}:
      %So.can_is(En.{o}{{}}, g, t, l, b, z, ua, ur, uh) : {{_ == True{{}} : Bool}}
      h
''' for o in ('Coal','Sand'))+'''
def not6_of(c: M.Item, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +h: M.No(Li.cans(S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n, c))) -> Ff.Not6(c, z):
  match c:
    case M.Silicon{}:
      Unit{}
'''+''.join(f'''    case M.{o}{{}}:
      %So.can_is(En.{o}{{}}, g, t, l, b, z, ua, ur, uh) : {{_ == False{{}} : Bool}}
      h
''' for o in ('Coal','Sand'))+'''
def idle8(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +ok: E8.Ok(ps), +c: M.No(Li.cans(ps, P.parts(t, l), F.work_at(b, z, rest), 8n, En.item(o)))) -> Ff.Idle8s(o, z):
  '''+tupl([f'G8.eight_idle(o, t, l, b, k, z, rest, ps, G8.{a}{{}}, G8.{b}{{}}, {{==}}, ok, c)' for a,b in ('RH','RE','HR','HE','ER','EH')])+'''

def not8_of(c: M.Item, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +ok: E8.Ok(ps), +h: M.No(Li.cans(ps, P.parts(t, l), F.work_at(b, z, rest), 8n, c))) -> Ff.Not8(c, z):
  match c:
    case M.Silicon{}:
      Unit{}
    case M.Coal{}:
      idle8(En.Coal{}, t, l, b, k, z, rest, ps, ok, h)
    case M.Sand{}:
      idle8(En.Sand{}, t, l, b, k, z, rest, ps, ok, h)

def nothing6(last: M.Item, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, h: Li.Nothing(last, S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n)) -> M.Both(Ff.Not6(M.Coal{}, z), Ff.Not6(M.Sand{}, z)):
  match last:
''')
def cyc(last):  # sand -> coal -> silicon -> sand
    o=['Sand','Coal','Silicon']; i=o.index(last); return [o[(i+1)%3],o[(i+2)%3],last]
for last in ('Coal','Sand','Silicon'):
    r=cyc(last); nm=dict(zip(r,'abc'))
    w(f'    case M.{last}{{}}:\n      (a, (b1, c)) = h\n      ('+', '.join(f'not6_of(M.{o}{{}}, g, t, l, b, z, rest, ua, ur, uh, {nm[o].replace("b","b1")})' for o in ('Coal','Sand'))+')\n')
w('''
def nothing8(last: M.Item, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +ok: E8.Ok(ps), h: Li.Nothing(last, ps, P.parts(t, l), F.work_at(b, z, rest), 8n)) -> M.Both(Ff.Not8(M.Coal{}, z), Ff.Not8(M.Sand{}, z)):
  match last:
''')
for last in ('Coal','Sand','Silicon'):
    r=cyc(last); nm=dict(zip(r,'abc'))
    w(f'    case M.{last}{{}}:\n      (a, (b1, c)) = h\n      ('+', '.join(f'not8_of(M.{o}{{}}, t, l, b, k, z, rest, ps, ok, {nm[o].replace("b","b1")})' for o in ('Coal','Sand'))+')\n')
AI='B.after_item(last)'; AII='B.after_item(B.after_item(last))'
w(f'''
def turned6(+last: M.Item, +c: M.Item, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, h: Li.Turn(last, c, S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n)) -> Ff.Turn6(z, last, c):
  (a, r) = h
  (can6_of(c, g, t, l, b, z, rest, ua, ur, uh, a), turned6_or(last, c, g, t, l, b, z, rest, ua, ur, uh, r))

def turned8(+last: M.Item, +c: M.Item, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +ok: E8.Ok(ps), h: Li.Turn(last, c, ps, P.parts(t, l), F.work_at(b, z, rest), 8n)) -> Ff.Turn8(z, last, c):
  (a, r) = h
  turned8_or(last, c, t, l, b, k, z, rest, ps, ok, r)
''')
ins=''
for v,sig,call,ps,me in (('6','+last: M.Item, +c: M.Item, +g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat','g, t, l, b, z, rest, ua, ur, uh','S.trio(g, ua, ur, uh)',2),
     ('8','+last: M.Item, +c: M.Item, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +ok: E8.Ok(ps)','t, l, b, k, z, rest, ps, ok','ps',8)):
    NC=lambda c:f'M.No(Li.cans({ps}, P.parts(t, l), F.work_at(b, z, rest), {me}n, {c}))'
    ins+=f'''
def turned{v}_or({sig}, h: St.OneOf({{c == {AI} : M.Item}}, M.Both({NC(AI)}, St.OneOf({{c == {AII} : M.Item}}, M.Both({NC(AII)}, {{c == last : M.Item}}))))) -> Ff.Turn(Ff.Not{v}({AI}, z), Ff.Not{v}({AII}, z), last, c):
  match h:
    case Inl{{e}}:
      Inl{{e}}
    case Inr{{(n, Inl{{e}})}}:
      Inr{{(not{v}_of({AI}, {call}, n), Inl{{e}})}}
    case Inr{{(n, Inr{{(n2, e)}})}}:
      Inr{{(not{v}_of({AI}, {call}, n), Inr{{(not{v}_of({AII}, {call}, n2), e)}})}}
'''
t=out.pop(); w(ins); w(t)
def FACTS(i): return f'+gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{{{i}, rest}}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{{{i}, rest}}), +runs: Ff.Runs(e, ms, z0, z)'
HEAD='e, n, z0, z, rest, ms, gear, facts, fuel, runs'
NEW=lambda i:f'Co.new_of(e, Ff.core(z), {i}, rest, F.z_done(z), {{==}}, facts)'
W=lambda i:f'Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{{{i}, rest}}))'
CORE=lambda **k:'Ff.Core{'+', '.join(k.get(a,PROJ[a]) for a in N)+'}'
SO='S.trio(g, ua, ur, uh)'
w(f'''
# ---- The state after a visit ----

def with_six(+m: F.Arm, c: Ff.Core) -> Ff.Core:
  match c:
    case {C()}:
      {C(u='m')}

def with_eight(+m: F.Arm, c: Ff.Core) -> Ff.Core:
  match c:
    case {C()}:
      {C(v='m')}

# y: the state after coal or sand was moved.
def core_six(+z: F.Z, +y: F.Z, +m: F.Arm, +dn: +List<Nat>, +e: {{Ff.core(y) == Ff.core(z) : Ff.Core}}) -> {{Ff.core(F.set_done(dn, F.set_hoist(F.Six{{}}, m, y))) == {CORE(u='m')} : Ff.Core}}:
  Equal.cong(Ff.Core, Ff.Core, c => with_six(m, c), Ff.core(y), Ff.core(z), e)

def core_eight(+z: F.Z, +y: F.Z, +m: F.Arm, +dn: +List<Nat>, +e: {{Ff.core(y) == Ff.core(z) : Ff.Core}}) -> {{Ff.core(F.set_done(dn, F.set_hoist(F.Eight{{}}, m, y))) == {CORE(v='m')} : Ff.Core}}:
  Equal.cong(Ff.Core, Ff.Core, c => with_eight(m, c), Ff.core(y), Ff.core(z), e)

def done_moved(+o: En.Ore, x: G.Way6, +z: F.Z) -> {{F.z_done(G.moved(o, x, z)) == F.z_done(z) : +List<Nat>}}:
  match x:
'''+''.join(f'    case G.{x}{{}}:\n      {{==}}\n' for x in ('Keep','AR','AH','RH','HR'))+'''
def done_shift(+o: En.Ore, to: F.Who, from: F.Who, +z: F.Z) -> {F.z_done(G.shift(o, to, from, z)) == F.z_done(z) : +List<Nat>}:
  match to from:
'''+''.join(f'    case F.{x}{{}} F.{y}{{}}:\n      {{==}}\n' for x in 'ARHLE' for y in 'ARHLE')+'''
def done_moved8(+o: En.Ore, x: G8.Way8, +z: F.Z) -> {F.z_done(G8.moved8(o, x, z)) == F.z_done(z) : +List<Nat>}:
  match x:
    case G8.Stay{}:
      {==}
    case G8.Go{+p, +q}:
      done_shift(o, G8.who(p), G8.who(q), z)
''')
DF=dict
for v,i,H,arm,wz,corel in (('six','2n','Six','u','F.z_u(z)','core_six'),('eight','8n','Eight','v','F.z_v(z)','core_eight')):
    V=H; U='Lift6' if v=='six' else 'Lift8'
    on=f'Ff.{v}_on(u, z)'
    AF=f'Ff.after(e, Ff.{V}{{m, u}}, z)'
    CR=CORE(**{arm:'m'})
    AR=('Ff.Arms(m, F.z_v(z))' if v=='six' else 'Ff.Arms(F.z_u(z), m)')
    w(f'''
# The end of a visit that moves no silicon: m, u: the unloader and what it did.
def {v}_ends({TURN}, {FACTS(i)}, +m: F.Arm, +u: Ff.{U}, +co: {{Ff.core({on}) == Ff.core(z) : Ff.Core}}, +dn: {{F.z_done({on}) == F.z_done(z) : +List<Nat>}}, +ar: {AR},
  +eq: {{{W(i)} == F.work_at(Ff.e_b(e), F.set_done(Con{{{i}, F.z_done({on})}}, F.set_hoist(F.{H}{{}}, m, {on})), rest) : B.Work}}, +dz: Ff.Does{v.replace("six","6").replace("eight","8")}(e, z, m, u)) -> Ff.Holds(e, n, z0, {W(i)}):
  Co.add(e, n, z0, z, ms, rest, Ff.{V}{{m, u}}, rest, {W(i)}, (%dn : {{{W(i)} == F.work_at(Ff.e_b(e), F.set_done(Con{{{i}, _}}, F.set_hoist(F.{H}{{}}, m, {on})), rest) : B.Work}}
      eq),
    (%Equal.sym(Ff.Core, Ff.core({AF}), {CR}, {corel}(z, {on}, m, Con{{{i}, F.z_done(z)}}, co)) : Ff.Facts(e, _, Con{{{i}, F.z_done(z)}}, rest)
      Ho.hold_{v}(e, {Z}, F.z_done(z), rest, m, ar, facts)),
    (%Equal.sym(Ff.Core, Ff.core({AF}), {CR}, {corel}(z, {on}, m, Con{{{i}, F.z_done(z)}}, co)) : Ff.Fuel(n, _, rest)
      Hm.fuel_plain(n, Ff.core(z), {i}, rest, fuel)), dz, {NEW(i)}, (facts, runs))
''')
# ------- six
E4='Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e)'
NOW6='(F.m_time(F.z_u(z)) + P.unit(Ff.e_t(e)) : U32)'; FULL='P.full(Ff.e_t(e))'
LAST='F.m_last(F.z_u(z))'
PSQ=f'+eg: {{F.m_ps(F.z_u(z)) == {SO} : +List<B.Partner>}}'
G4='+g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat'
SIX=lambda time,last,ps:f'F.Arm{{{time}, {last}, {ps}}}'
OK8='+ok: E8.Ok(F.m_ps(F.z_v(z)))'
ORE6=lambda o:f'Hi.Ore_six({o}, g, ua, ur, uh, {E4}, z, rest, {W("2n")})'
LOW=f'+lt: M.No(U32.is_lt({NOW6}, {FULL}))'
w(f'''
# ---- The unloader 6 ----

def six_wait({TURN}, {FACTS("2n")}, {G4}, {PSQ}, {OK8}, +lt: M.Yes(U32.is_lt({NOW6}, {FULL})), +eq: {{{W("2n")} == Hi.put_six(Ff.e_b(e), {NOW6}, {LAST}, {SO}, z, rest) : B.Work}}) -> Ff.Holds(e, n, z0, {W("2n")}):
  six_ends({HEAD}, {SIX(NOW6,LAST,SO)}, Ff.Wait6{{}}, {{==}}, {{==}}, ((g, (ua, (ur, (uh, {{==}})))), ok), eq, (lt, (%Equal.sym(+List<B.Partner>, F.m_ps(F.z_u(z)), {SO}, eg) : {{{SIX(NOW6,LAST,SO)} == {SIX(NOW6,LAST,"_")} : F.Arm}}
    {{==}})))

def six_idle({TURN}, {FACTS("2n")}, {G4}, {PSQ}, {OK8}, {LOW}, +no: M.Both(Ff.Not6(M.Coal{{}}, z), Ff.Not6(M.Sand{{}}, z)), +eq: {{{W("2n")} == Hi.put_six(Ff.e_b(e), M.lower({NOW6}, {FULL}), {LAST}, {SO}, z, rest) : B.Work}}) -> Ff.Holds(e, n, z0, {W("2n")}):
  six_ends({HEAD}, {SIX(f"M.lower({NOW6}, {FULL})",LAST,SO)}, Ff.Idle6{{}}, {{==}}, {{==}}, ((g, (ua, (ur, (uh, {{==}})))), ok), eq, (lt, ((%Equal.sym(+List<B.Partner>, F.m_ps(F.z_u(z)), {SO}, eg) : {{{SIX(f"M.lower({NOW6}, {FULL})",LAST,SO)} == {SIX(f"M.lower({NOW6}, {FULL})",LAST,"_")} : F.Arm}}
    {{==}}), no)))

def six_ore(+o: En.Ore, {TURN}, {FACTS("2n")}, {G4}, {PSQ}, {OK8}, {LOW}, +tu: Ff.Turn6(z, {LAST}, En.item(o)), h: {ORE6("o")}) -> Ff.Holds(e, n, z0, {W("2n")}):
  (+x, h1) = h
  (+q, h2) = h1
  (+qa, h3) = h2
  (+qr, h4) = h3
  (+qh, h5) = h4
  (+eq, h6) = h5
  (why, mem) = h6
  six_ends({HEAD}, {SIX(f"G.clock(x, {NOW6}, {FULL})","En.item(o)","S.trio(q, qa, qr, qh)")}, Ff.Ore6{{o, x}}, Ff.core_moved(o, x, z), done_moved(o, x, z), ((q, (qa, (qr, (qh, {{==}})))), ok), eq,
    {tupl(['lt','tu','g','ua','ur','uh','q','qa','qr','qh','eg','{==}','why','mem'])})
''')
# silicon
MH=PROJ['mh']; SJ='F.z_j(z)'; NS=f'Fm.fuller(Fm.X{{}}, {SJ}, next)'
AS=f'Si.taken(Si.H{{}}, Si.laid(z, next, gg))'
ARM=SIX(f'({NOW6} - {FULL} : U32)','M.Silicon{}','S.trio(q, qa, qr, qh)')
TDS=f'M.wake(Fm.wakes({SJ}), 15n, rest)'
w(f'''
def pred_of(+a: Nat, h: {{Nat.is_eq(a, 0n) == False{{}} : Bool}}) -> {{a == 1n+A.pred(a) : Nat}}:
  match a:
    case 0n:
      Empty.absurd({{0n == 1n : Nat}}, A.true_false(h))
    case 1n+b:
      {{==}}

def sub_none(a: Nat) -> {{Nat.sub(a, 0n) == a : Nat}}:
  match a:
    case 0n:
      {{==}}
    case 1n+b:
      {{==}}

def less_of(a: Nat) -> {{Nat.sub(a, 1n) == A.pred(a) : Nat}}:
  match a:
    case 0n:
      {{==}}
    case 1n++b:
      sub_none(b)

def one_more(+q: Fl.Gear, +s: F.Strip, +next: M.Load, h: Fl.Next(q, Fm.X{{}}, 0n, s, s, False{{}}, 15n, Nil{{}}, next)) -> Fl.More(q, Fm.X{{}}, 1n, s, Fm.fuller(Fm.X{{}}, s, next), Fm.wakes(s)):
  (+again, y) = h
  (a, +fi) = y
  (%M.snd({{F.s_nap(Fm.fuller(Fm.X{{}}, s, next)) == 0n : Nat}}, {{again == Fm.wakes(s) : Bool}}, Fl.more_awake(q, Fm.X{{}}, 1n, s, Fm.fuller(Fm.X{{}}, s, next), again, fi)) : Fl.More(q, Fm.X{{}}, 1n, s, Fm.fuller(Fm.X{{}}, s, next), _)
    fi)

def some_le(a: Nat, h: {{Nat.is_eq(a, 0n) == False{{}} : Bool}}) -> T.Le(1n, a):
  match a:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), A.true_false(h))
    case 1n++b:
      A.zero_le(b)

def more_many(+q: Fl.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: Fl.More(q, Fm.X{{}}, 1n, s0, s, woke)) -> {{Dr.many(F.s_due(s)) == 1n+Dr.many(F.s_due(s0)) : Nat}}:
  (a, r) = h
  (b, r2) = r
  b

def six_si({TURN}, {FACTS("2n")}, {G4}, {OK8}, {LOW}, +tu: Ff.Turn6(z, {LAST}, M.Silicon{{}}), +q: S.Order, +qa: Nat, +qr: Nat, +qh: Nat, +next: M.Load, +gg: Fm.Trio, +some: {{Nat.is_eq({MH}, 0n) == False{{}} : Bool}},
  +mo: Fl.More(Ff.e_q(e), Fm.X{{}}, 1n, {SJ}, {NS}, Fm.wakes({SJ})), +eq: {{{W("2n")} == Hi.put_six(Ff.e_b(e), ({NOW6} - {FULL} : U32), M.Silicon{{}}, S.trio(q, qa, qr, qh), {AS}, {TDS}) : B.Work}}) -> Ff.Holds(e, n, z0, {W("2n")}):
  Co.add(e, n, z0, z, ms, rest, Ff.Six{{{ARM}, Ff.Sil6{{next, gg}}}}, {TDS}, {W("2n")}, eq,
    (%Equal.sym(Nat, Nat.sub({MH}, 1n), A.pred({MH}), less_of({MH})) : Ff.Facts(e, {CORE(mh="_",sj=NS,u=ARM)}, Con{{2n, F.z_done(z)}}, {TDS})
      Hm.hold_six_si(e, {Z}, F.z_done(z), rest, Co.fit_of(e, gear), A.pred({MH}), {ARM}, ((q, (qa, (qr, (qh, {{==}})))), ok), {NS}, Fm.wakes({SJ}), mo, (%pred_of({MH}, some) : Ff.Facts(e, {CORE(mh="_")}, F.z_done(z), Con{{2n, rest}})
        facts))),
    Hm.fuel_put_sj(n, {Z}, 2n, rest, {NS}, Fm.wakes({SJ}), fuel, Inr{{({{==}}, {{==}})}}), (lt, (tu, ({{==}}, ({{==}}, (some_le({MH}, some), more_many(Ff.e_q(e), {SJ}, {NS}, Fm.wakes({SJ}), mo)))))), {NEW("2n")}, (facts, runs))

def six_from(f: Si.From, {TURN}, {FACTS("2n")}, {G4}, {OK8}, {LOW}, +tu: Ff.Turn6(z, {LAST}, M.Silicon{{}}), +q: S.Order, +qa: Nat, +qr: Nat, +qh: Nat, +next: M.Load, +gg: Fm.Trio, +some: {{Nat.is_eq(Si.made(f, z), 0n) == False{{}} : Bool}},
  +pu: Fm.Pushed(Fm.X{{}}, {SJ}, next), +eq: {{{W("2n")} == Hi.put_six(Ff.e_b(e), ({NOW6} - {FULL} : U32), M.Silicon{{}}, S.trio(q, qa, qr, qh), Si.taken(f, Si.laid(z, next, gg)), {TDS}) : B.Work}}) -> Ff.Holds(e, n, z0, {W("2n")}):
  match f:
    case Si.R{{}}:
      Empty.absurd(Ff.Holds(e, n, z0, {W("2n")}), A.true_false((%Co.empty_r({", ".join(PROJ["m"+y] for y in P)}, Co.few(e, {Z}, F.z_done(z), Con{{2n, rest}}, facts)) : {{Nat.is_eq(_, 0n) == False{{}} : Bool}}
        some)))
    case Si.H{{}}:
      six_si({HEAD}, g, ua, ur, uh, ok, lt, tu, q, qa, qr, qh, next, gg, some, one_more(Ff.e_q(e), {SJ}, next, Fl.put_first(Ff.e_q(e), Fm.X{{}}, {SJ}, 15n, Nil{{}}, next, Fl.got(Ff.e_q(e), Fm.X{{}}, Co.fit_of(e, gear), {SJ}, next, Ro.lane_j(e, {Z}, F.z_done(z), Con{{2n, rest}}, Co.silica(e, Ff.core(z), F.z_done(z), Con{{2n, rest}}, facts)), pu), pu)), eq)

def six_silicon({TURN}, {FACTS("2n")}, {G4}, {OK8}, {LOW}, +tu: Ff.Turn6(z, {LAST}, M.Silicon{{}}), h: Hi.Silicon_six(g, ua, ur, uh, {E4}, z, rest, {W("2n")})) -> Ff.Holds(e, n, z0, {W("2n")}):
  (+f, h1) = h
  (+q, h2) = h1
  (+qa, h3) = h2
  (+qr, h4) = h3
  (+qh, h5) = h4
  (+next, h6) = h5
  (+gg, h7) = h6
  (+some, h8) = h7
  (+pu, eq) = h8
  six_from(f, {HEAD}, g, ua, ur, uh, ok, lt, tu, q, qa, qr, qh, next, gg, some, pu, eq)

def six_acts(c: M.Item, {TURN}, {FACTS("2n")}, {G4}, {PSQ}, {OK8}, {LOW}, +tu: Ff.Turn6(z, {LAST}, c), h: Hi.Acts_six(c, g, ua, ur, uh, {E4}, z, rest, {W("2n")})) -> Ff.Holds(e, n, z0, {W("2n")}):
  match c:
    case M.Coal{{}}:
      six_ore(En.Coal{{}}, {HEAD}, g, ua, ur, uh, eg, ok, lt, tu, h)
    case M.Sand{{}}:
      six_ore(En.Sand{{}}, {HEAD}, g, ua, ur, uh, eg, ok, lt, tu, h)
    case M.Silicon{{}}:
      six_silicon({HEAD}, g, ua, ur, uh, ok, lt, tu, h)

def six_or({TURN}, {FACTS("2n")}, {G4}, {PSQ}, {OK8}, h: Hi.Goes_six(g, ua, ur, uh, {E4}, z, rest, {W("2n")})) -> Ff.Holds(e, n, z0, {W("2n")}):
  match h:
    case Inl{{(a, eq)}}:
      six_wait({HEAD}, g, ua, ur, uh, eg, ok, a, eq)
    case Inr{{(a, Inl{{(no, eq)}})}}:
      six_idle({HEAD}, g, ua, ur, uh, eg, ok, a, nothing6({LAST}, g, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), z, rest, ua, ur, uh, no), eq)
    case Inr{{(a, Inr{{(+c, (tu, y))}})}}:
      six_acts(c, {HEAD}, g, ua, ur, uh, eg, ok, a, turned6({LAST}, c, g, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), z, rest, ua, ur, uh, tu), y)

def six_arms({TURN}, {FACTS("2n")}, h: Ff.Arms(F.z_u(z), F.z_v(z))) -> Ff.Holds(e, n, z0, {W("2n")}):
  (h0, +ok) = h
  (+g, h1) = h0
  (+ua, h2) = h1
  (+ur, h3) = h2
  (+uh, +eg) = h3
  six_or({HEAD}, g, ua, ur, uh, eg, ok, Hi.six_goes(g, ua, ur, uh, {E4}, z, rest, eg))
'''.replace('(h0, +ok) = h\n','(h0, ok) = h\n').replace('''  (+g, h1) = h0
  (+ua, h2) = h1
  (+ur, h3) = h2
  (+uh, +eg) = h3
''','''  (+g, h1) = h0
  (+ua, h2) = h1
  (+ur, h3) = h2
  (+uh, eg) = h3
''').replace(f'  six_or({HEAD}, g, ua, ur, uh, eg, ok, Hi.six_goes(g, ua, ur, uh, {E4}, z, rest, eg))\n',f'  six_with({HEAD}, g, ua, ur, uh, eg, ok)\n').replace('\ndef six_arms(',f'''
def six_with({TURN}, {FACTS("2n")}, {G4}, {PSQ}, {OK8}) -> Ff.Holds(e, n, z0, {W("2n")}):
  six_or({HEAD}, g, ua, ur, uh, eg, ok, Hi.six_goes(g, ua, ur, uh, {E4}, z, rest, eg))

def six_arms('''))
def law(name,i,body,doc=''):
    w(f'\n{doc}law {name}:\n{law_head()}  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{{{i}, rest}})\n  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{{{i}, rest}})\n  for +runs: Ff.Runs(e, ms, z0, z)\n  Ff.Holds(e, n, z0, {W(i)})\n\ndef {name}({HEAD}):\n  {body}\n')
law('turn_six','2n',f'six_arms({HEAD}, arms_of(e, {Z}, F.z_done(z), Con{{2n, rest}}, Ro.rest_of(e, Ff.core(z), F.z_done(z), Con{{2n, rest}}, facts)))')
# ------ eight
NOW8='(F.m_time(F.z_v(z)) + P.unit(Ff.e_t(e)) : U32)'; LAST8='F.m_last(F.z_v(z))'; PS='F.m_ps(F.z_v(z))'
LOW8=f'+lt: M.No(U32.is_lt({NOW8}, {FULL}))'
AR6=f'+a6: Sigma<&2, &2, S.Order, +g => Sigma<&2, &2, Nat, +ua => Sigma<&2, &2, Nat, +ur => Sigma<&2, &2, Nat, +uh => {{F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}}>>>>'
OKP=f'+ok: E8.Ok({PS})'
w(f'''
# ---- The unloader 8 ----

def eight_ore(+o: En.Ore, {TURN}, {FACTS("8n")}, {AR6}, {OKP}, {LOW8}, +tu: Ff.Turn8(z, {LAST8}, En.item(o)), h: Hi.Ore_eight(o, {PS}, ok, {E4}, z, rest, {W("8n")})) -> Ff.Holds(e, n, z0, {W("8n")}):
  (+x, h1) = h
  (+qs, h2) = h1
  (+ok1, h3) = h2
  (+eq, why) = h3
  eight_ends({HEAD}, {SIX(f"G8.clock(x, {NOW8}, {FULL})","En.item(o)","qs")}, Ff.Ore8{{o, x}}, Ff.core_moved8(o, x, z), done_moved8(o, x, z), (a6, ok1), eq, (lt, (tu, (why, ({{==}}, {{==}})))))

def eight_acts(c: M.Item, {TURN}, {FACTS("8n")}, {AR6}, {OKP}, {LOW8}, +tu: Ff.Turn8(z, {LAST8}, c), h: Hi.Acts_eight(c, {PS}, ok, {E4}, z, rest, {W("8n")})) -> Ff.Holds(e, n, z0, {W("8n")}):
  match c:
    case M.Coal{{}}:
      eight_ore(En.Coal{{}}, {HEAD}, a6, ok, lt, tu, h)
    case M.Sand{{}}:
      eight_ore(En.Sand{{}}, {HEAD}, a6, ok, lt, tu, h)
    case M.Silicon{{}}:
      Empty.absurd(Ff.Holds(e, n, z0, {W("8n")}), h)

def eight_or({TURN}, {FACTS("8n")}, {AR6}, {OKP}, h: Hi.Goes_eight({PS}, ok, {E4}, z, rest, {W("8n")})) -> Ff.Holds(e, n, z0, {W("8n")}):
  match h:
    case Inl{{(a, eq)}}:
      eight_ends({HEAD}, {SIX(NOW8,LAST8,PS)}, Ff.Wait8{{}}, {{==}}, {{==}}, (a6, ok), eq, (a, {{==}}))
    case Inr{{(a, Inl{{(no, eq)}})}}:
      eight_ends({HEAD}, {SIX(f"M.lower({NOW8}, {FULL})",LAST8,PS)}, Ff.Idle8{{}}, {{==}}, {{==}}, (a6, ok), eq, (a, ({{==}}, nothing8({LAST8}, {E4}, z, rest, {PS}, ok, no))))
    case Inr{{(a, Inr{{(+c, (tu, y))}})}}:
      eight_acts(c, {HEAD}, a6, ok, a, turned8({LAST8}, c, {E4}, z, rest, {PS}, ok, tu), y)

def eight_with({TURN}, {FACTS("8n")}, {AR6}, {OKP}) -> Ff.Holds(e, n, z0, {W("8n")}):
  eight_or({HEAD}, a6, ok, Hi.eight_goes({PS}, ok, {E4}, z, rest, {{==}}))

def eight_arms({TURN}, {FACTS("8n")}, h: Ff.Arms(F.z_u(z), F.z_v(z))) -> Ff.Holds(e, n, z0, {W("8n")}):
  (a6, ok) = h
  eight_with({HEAD}, a6, ok)
''')
law('turn_eight','8n',f'eight_arms({HEAD}, arms_of(e, {Z}, F.z_done(z), Con{{8n, rest}}, Ro.rest_of(e, Ff.core(z), F.z_done(z), Con{{8n, rest}}, facts)))')
open('model/FiveLifts.bend','w').write(''.join(out))
