#!/usr/bin/env python3
"""Writes model/FiveHoist.bend: a whole visit of the unloaders 6 and 8."""
P_='P.parts(t, l)'
s='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveEight.bend as E8
import ./FiveEightGo.bend as G8
import ./FiveLift.bend as Li
import ./FiveMoves.bend as Fm
import ./FivePull.bend as Pu
import ./FiveSix.bend as S
import ./FiveSixGo.bend as G
import ./FiveSixSi.bend as Si
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Order.bend as Or
import ./PhaseEnd.bend as En
import ./Timing.bend as T

# One visit of the unloaders 6 and 8 of the print with five smelters, whole: the
# timer winds, or no item can move, or the item whose turn it is moves. Written by
# explore/three/gen/hoist5.py.

'''
CFG=dict(six=dict(i='2n',z='F.z_u(z)',h='F.Six{}',ps='S.trio(g, ua, ur, uh)',ex='+g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat',xa='g, ua, ur, uh'),
         eight=dict(i='8n',z='F.z_v(z)',h='F.Eight{}',ps='ps',ex='+ps: +List<B.Partner>, +ok: E8.Ok(ps)',xa='ps, ok'))
for n,c in CFG.items():
    i,ps,ex,xa=c['i'],c['ps'],c['ex'],c['xa']
    W='F.work_at(b, z, rest)'; W1=f'F.work_at(b, z, Con{{{i}, rest}})'
    tm=f'F.m_time({c["z"]})'; la=f'F.m_last({c["z"]})'
    now=f'({tm} + P.unit(t) : U32)'; full='P.full(t)'
    B0=f'{ex}, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>'; BA=f'{xa}, t, l, b, k, z, rest'
    put=lambda a,b_,p,z,r='rest':f'put_{n}(b, {a}, {b_}, {p}, {z}, {r})'
    if n=='six':
        ore=f'''  Sigma<&2, &2, G.Way6, +x => Sigma<&2, &2, S.Order, +q => Sigma<&2, &2, Nat, +qa => Sigma<&2, &2, Nat, +qr => Sigma<&2, &2, Nat, +qh =>
    M.Both({{v == {put(f"G.clock(x, {now}, {full})","En.item(o)","S.trio(q, qa, qr, qh)","G.moved(o, x, z)")} : B.Work}}, M.Both(G.Why(o, x, z, ua, ur, uh), G.Mem(x, ua, ur, uh, qa, qr, qh)))>>>>>'''
        sil=f'''  &f:Si.From -> &q:S.Order -> &qa:Nat -> &qr:Nat -> &qh:Nat -> &next:M.Load -> &gg:Fm.Trio -> ({{Nat.is_eq(Si.made(f, z), 0n) == False{{}} : Bool}} & (Fm.Pushed(Fm.X{{}}, F.z_j(z), next) &
    {{v == {put(f"({now} - {full} : U32)","M.Silicon{}","S.trio(q, qa, qr, qh)","Si.taken(f, Si.laid(z, next, gg))","M.wake(Fm.wakes(F.z_j(z)), 15n, rest)")} : B.Work}}))'''
    else:
        ore=f'''  Sigma<&2, &2, G8.Way8, +x => Sigma<&2, &2, +List<B.Partner>, +qs =>
    M.Both(E8.Ok(qs), M.Both({{v == {put(f"G8.clock(x, {now}, {full})","En.item(o)","qs","G8.moved8(o, x, z)")} : B.Work}}, G8.Why(o, x, z)))>>'''
        sil='  Empty'
    s+=f'''# ---- {n.capitalize()} ----

def put_{n}(+b: F.Beat, +time: U32, +last: M.Item, +ps: +List<B.Partner>, +z: F.Z, +rest: +List<Nat>) -> B.Work:
  F.work_at(b, F.set_done(Con{{{i}, F.z_done(z)}}, F.set_hoist({c["h"]}, F.Arm{{time, last, ps}}, z)), rest)

def Ore_{n}(+o: En.Ore, {B0}, +v: B.Work) -> Data:
{ore}

def Silicon_{n}({B0}, +v: B.Work) -> Type:
{sil}

def Acts_{n}(c: M.Item, {B0}, +v: B.Work) -> Type:
  match c:
    case M.Coal{{}}:
      Ore_{n}(En.Coal{{}}, {BA}, v)
    case M.Sand{{}}:
      Ore_{n}(En.Sand{{}}, {BA}, v)
    case M.Silicon{{}}:
      Silicon_{n}({BA}, v)

# What a visit of {n} gives.
def Goes_{n}({B0}, +v: B.Work) -> Type:
  (M.Yes(U32.is_lt({now}, {full})) & {{v == {put(now,la,ps,"z")} : B.Work}}) |
    (M.No(U32.is_lt({now}, {full})) & ((Li.Nothing({la}, {ps}, {P_}, {W}, {i}) & {{v == {put(f"M.lower({now}, {full})",la,ps,"z")} : B.Work}}) |
      (&c:M.Item -> (Li.Turn({la}, c, {ps}, {P_}, {W}, {i}) & Acts_{n}(c, {BA}, v)))))

'''
    # settle
    D=f'Goes_{n}({BA}, B.settle({i}, out))'
    PUL=lambda it:f'Pu.Pulled({ps}, {P_}, k, {i}, {it}, {W}, {now}, {full}, out)'
    BO=f'{B0}, +out: B.Moved'
    if n=='six':
        s+=f'''def ore_{n}(+o: En.Ore, {BO}, d: G.Did(o, g, t, l, b, k, z, rest, ua, ur, uh, {now}, {full}, out)) -> Ore_{n}(o, {BA}, B.settle({i}, out)):
  (+x, d1) = d
  (+q, d2) = d1
  (+qa, d3) = d2
  (+qr, d4) = d3
  (+qh, d5) = d4
  (e, w) = d5
  (x, (q, (qa, (qr, (qh, (Equal.cong(B.Moved, B.Work, y => B.settle({i}, y), out, B.Moved{{B.Lift{{G.clock(x, {now}, {full}), En.item(o), S.trio(q, qa, qr, qh)}}, F.work_at(b, G.moved(o, x, z), rest)}}, e), w))))))

def silicon_{n}({BO}, d: Si.Sells(b, z, rest, {now}, {full}, out)) -> Silicon_{n}({BA}, B.settle({i}, out)):
  (+f, d1) = d
  (+q, d2) = d1
  (+qa, d3) = d2
  (+qr, d4) = d3
  (+qh, d5) = d4
  (+next, d6) = d5
  (+gg, d7) = d6
  (m, d8) = d7
  (p, e) = d8
  sold_{n}(f, {BA}, out, q, qa, qr, qh, next, gg, m, p, e)

'''
        SM='B.Moved{B.Lift{(%s - %s : U32), M.Silicon{}, S.trio(q, qa, qr, qh)}, F.work_at(b, Si.taken(f, Si.laid(z, next, gg)), M.wake(Fm.wakes(F.z_j(z)), 15n, rest))}'%(now,full)
        so=f'''def sold_{n}(f: Si.From, {BO}, +q: S.Order, +qa: Nat, +qr: Nat, +qh: Nat, +next: M.Load, +gg: Fm.Trio, +m: {{Nat.is_eq(Si.made(f, z), 0n) == False{{}} : Bool}}, p: Fm.Pushed(Fm.X{{}}, F.z_j(z), next),
  +e: {{out == {SM} : B.Moved}}) -> Silicon_{n}({BA}, B.settle({i}, out)):
  match f:
'''
        for f in 'RH':
            so+=f'''    case Si.{f}{{}}:
      (Si.{f}{{}}, (q, (qa, (qr, (qh, (next, (gg, (m, (p, Equal.cong(B.Moved, B.Work, y => B.settle({i}, y), out, {SM.replace("Si.taken(f,",f"Si.taken(Si.{f}{{}},")}, e))))))))))
'''
        s=s.replace('def silicon_six(',so+'\ndef silicon_six(')
        go=lambda o:f'ore_{n}({o}, {BA}, out, G.six_ore({o}, g, t, l, b, k, z, rest, ua, ur, uh, {now}, {full}, out, x))'
        gs=f'silicon_{n}({BA}, out, Si.six_silicon(g, t, l, b, k, z, rest, ua, ur, uh, {now}, {full}, out, x))'
        two='two_six(g, ua, ur, uh)'
        s+='def two_six(g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat) -> {Nat.is_lt(List.length(&2, B.Partner, S.trio(g, ua, ur, uh)), 2n) == False{} : Bool}:\n  match g:\n'+''.join(f'    case S.{o}{{}}:\n      {{==}}\n' for o in ['ARH','AHR','RAH','RHA','HAR','HRA'])+'\n'
    else:
        s+=f'''def ore_{n}(+o: En.Ore, {BO}, d: G8.Did(o, t, l, b, k, z, rest, ps, {now}, {full}, out)) -> Ore_{n}(o, {BA}, B.settle({i}, out)):
  (+x, d1) = d
  (+qs, d2) = d1
  (h, d3) = d2
  (e, w) = d3
  (x, (qs, (h, (Equal.cong(B.Moved, B.Work, y => B.settle({i}, y), out, B.Moved{{B.Lift{{G8.clock(x, {now}, {full}), En.item(o), qs}}, F.work_at(b, G8.moved8(o, x, z), rest)}}, e), w))))

def two_eight(+ps: +List<B.Partner>, +ok: E8.Ok(ps)) -> {{Nat.is_lt(List.length(&2, B.Partner, ps), 2n) == False{{}} : Bool}}:
  (a, (r, (h, e))) = ok
  E8.many(ps, r, h)

'''
        go=lambda o:f'ore_{n}({o}, {BA}, out, G8.eight_ore({o}, t, l, b, k, z, rest, ps, {now}, {full}, out, ok, x))'
        gs=f'G8.eight_silicon(t, l, b, k, z, rest, ps, {now}, {full}, out, ok, x)'
        two='two_eight(ps, ok)'
    s+=f'''def acts_{n}(c: M.Item, {BO}, x: {PUL("c")}) -> Acts_{n}(c, {BA}, B.settle({i}, out)):
  match c:
    case M.Coal{{}}:
      {go("En.Coal{}")}
    case M.Sand{{}}:
      {go("En.Sand{}")}
    case M.Silicon{{}}:
      {gs}

def turn_{n}({BO}, y: &c:M.Item -> (Li.Turn({la}, c, {ps}, {P_}, {W}, {i}) & {PUL("c")})) -> {D}:
  (+c, y1) = y
  (+tu, x) = y1
  Inr{{NOW}}

def goes_{n}({BO}, x: Li.Lifts(P.unit(t), {full}, {tm}, {la}, {ps}, {P_}, k, {i}, {W}, out)) -> {D}:
  match x:
    case Inl{{(a, e)}}:
      Inl{{(a, Equal.cong(B.Moved, B.Work, y => B.settle({i}, y), out, B.Moved{{B.Lift{{{now}, {la}, {ps}}}, {W}}}, e))}}
    case Inr{{(a, Inl{{(m, e)}})}}:
      Inr{{(a, Inl{{(m, Equal.cong(B.Moved, B.Work, y => B.settle({i}, y), out, B.Moved{{B.Lift{{M.lower({now}, {full}), {la}, {ps}}}, {W}}}, e))}})}}
    case Inr{{(a, Inr{{(+c, (m, y))}})}}:
      Inr{{(a, Inr{{(c, (m, acts_{n}(c, {BA}, out, y)))}})}}

law {n}_goes:
'''.replace(f'''def turn_{n}({BO}, y: &c:M.Item -> (Li.Turn({la}, c, {ps}, {P_}, {W}, {i}) & {PUL("c")})) -> {D}:
  (+c, y1) = y
  (+tu, x) = y1
  Inr{{NOW}}

''','')
    # split binders at top-level commas
    bs=[];d=0;cur=''
    for ch in B0:
        if ch in '(<{': d+=1
        if ch in ')>}': d-=1
        if ch==',' and d==0: bs.append(cur.strip()); cur=''
        else: cur+=ch
    bs.append(cur.strip())
    s+=''.join(f'  for {x}\n' for x in bs)
    L=f'B.lifter(None{{}}, P.unit(t), {full}, {tm}, {la}, {ps}, {P_}, k, {i}, {W})'
    s+=f'''  for +e: {{F.m_ps({c["z"]}) == {ps} : +List<B.Partner>}}
  Goes_{n}({BA}, Or.next({P_}, k, {W1}))

def {n}_goes({BA}, e):
  %Equal.sym(+List<B.Partner>, F.m_ps({c["z"]}), {ps}, e) : Goes_{n}({BA}, B.settle({i}, B.lifter(None{{}}, P.unit(t), {full}, {tm}, {la}, _, {P_}, k, {i}, {W})))
  goes_{n}({BA}, {L}, Li.lift_is(P.unit(t), {full}, {tm}, {la}, {ps}, {P_}, k, {i}, {W}, F.valves(t, l, b, z), {two}))

'''
open('model/FiveHoist.bend','w').write(s.rstrip('\n')+'\n')
