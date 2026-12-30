#!/usr/bin/env python3
"""state.py: writes model/FiveState.bend, after explore/four/gen/board.py of claude/bend2-four 9893016."""
import re
def rec(name, pre, fields, doc=''):
    out=doc+f"type {name} is Data:\n  {name}{{{', '.join(f'{f}: {t}' for f,t in fields)}}}\n\n"
    names=', '.join(f for f,_ in fields)
    for f,t in fields:
        out+=f"def {pre}_{f}(x: {name}) -> {t}:\n  match x:\n    case {name}{{{names}}}:\n      {f}\n\n"
    return out
pot=[('coal','Nat'),('sand','Nat'),('made','Nat'),('prog','U32'),('turn','Nat'),('left','Nat'),('seen','Bool'),('did','Nat'),('from','U32')]
tank=[('n','Nat'),('take','M.Item'),('turn','Nat'),('seen','Bool')]
strip=[('load','M.Load'),('low','U32'),('nap','Nat'),('due','Dr.Due')]
arm=[('time','U32'),('last','M.Item'),('ps','+List<B.Partner>')]
who=['A','R','H','L','E']; at=dict(A=0,R=3,H=5,L=7,E=9)
lanes=[('Kay','k',13),('Cee','c',6),('Jay','j',15),('Eye','i',16)]
arms=[('Six','u',2),('Eight','v',8)]
gates=[('fj',1,'P.sorter(2n, 5n, 0n, 15n)'),('fi',10,'P.sorter(11n, 16n, 7n, 5n)'),('fg',11,'P.gate(12n, 13n, 10n, 5n)')]
zf=[(w.lower(),'Pot') for w in who]+[('p','Tank'),('y','Tank')]+[(f,'Strip') for _,f,_ in lanes]+[('u','Arm'),('v','Arm')]+[(f,'B.Sides') for f,_,_ in gates]+[('n1','Nat'),('n2','Nat'),('done','+List<Nat>'),('sold','Nat')]
def setz(**kw): return 'Z{'+', '.join(kw.get(f, f'z_{f}(z)') for f,_ in zf)+'}'
def pick(name,ty,cases,res,bind='w'):
    return f"def {name}({bind}: {ty}) -> {res}:\n  match {bind}:\n"+''.join(f"    case {k}{{}}:\n      {v}\n" for k,v in cases)+"\n"
def get(name,ty,cases,res): return f"def {name}(w: {ty}, +z: Z) -> {res}:\n  match w:\n"+''.join(f"    case {k}{{}}:\n      z_{v}(z)\n" for k,v in cases)+"\n"
def put(name,ty,cases,res): return f"def {name}(w: {ty}, +x: {res}, +z: Z) -> Z:\n  match w:\n"+''.join(f"    case {k}{{}}:\n      {setz(**{v:'x'})}\n" for k,v in cases)+"\n"
S='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveBoard.bend as P
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./PhaseEnd.bend as En

# The state of the print with five smelters in the proof, as a record, and what
# the flip bits of its gates can do to it. FiveBoard.bend has the picture.

'''
S+=rec('Pot','p',pot,'# A smelter. left: the full steps before the last of its craft. seen: visited in\n# this tick, did: 1 if it worked then, from: its progress at the start of the tick.\n')
S+=rec('Tank','k',tank,'# The phase end or the phase conveyor outside, with n sand. seen: visited in this tick.\n')
S+=rec('Strip','s',strip,'# A belt and the deadlines of its items.\n')
S+=rec('Arm','m',arm,'# An unloader.\n')
S+=rec('Z','z',zf,'''# The print in a tick. p: the end P, y: the phase conveyor outside. k: the coal belt; c, j, i: the
# silicon belts right of the node, below j and above i. u, v: the unloaders 6 and 8. fj, fi, fg: the flips
# of the sorters and the gate. n1, n2: the naps of the empty belts 17 and 18.
''')
S+=f'''# The links' two-tick beat: before the first tick, on a tick they wait, on one they send.
type Beat is Data:
  Cold{{}}
  Rest{{}}
  Go{{}}

def after(b: Beat) -> Beat:
  match b:
    case Cold{{}}:
      Rest{{}}
    case Rest{{}}:
      Go{{}}
    case Go{{}}:
      Rest{{}}

def count_of(b: Beat) -> Nat:
  match b:
    case Cold{{}}:
      0n
    case Rest{{}}:
      0n
    case Go{{}}:
      1n

def had_of(b: Beat) -> Bool:
  match b:
    case Cold{{}}:
      False{{}}
    case Rest{{}}:
      True{{}}
    case Go{{}}:
      True{{}}

def now_of(seen: Bool, b: Beat) -> Beat:
  match seen:
    case False{{}}:
      b
    case True{{}}:
      after(b)

'''
S+='''def smelt(+p: Pot) -> B.Cell:
  B.Smelt{p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p)}

def end_cell(+k: Tank) -> B.Cell:
  En.stock(En.Sand{}, k_n(k), k_take(k), k_turn(k), 0n, False{})

def link_at(+b: Beat, +k: Tank) -> B.Cell:
  En.stock(En.Sand{}, k_n(k), k_take(k), k_turn(k), count_of(b), had_of(b))

def link_cell(+b: Beat, +k: Tank) -> B.Cell:
  link_at(now_of(k_seen(k), b), k)

def flips(+f: B.Sides) -> B.Cell:
  B.Flips{B.bit(f, Game.East{}), B.bit(f, Game.North{}), B.bit(f, Game.West{}), B.bit(f, Game.South{})}

def belt_of(+s: Strip) -> B.Cell:
  B.Belt{s_load(s), s_low(s), s_nap(s)}

def bare(+n: Nat) -> B.Cell:
  B.Belt{M.Empty{}, M.one(), n}

def lift_of(+m: Arm) -> B.Cell:
  B.Lift{m_time(m), m_last(m), m_ps(m)}

def board(+b: Beat, +z: Z, +g1: B.Cell, +g2: B.Cell, +g3: B.Cell) -> +List<B.Cell>:
  [smelt(z_a(z)), g1, lift_of(z_u(z)), smelt(z_r(z)), B.Still{}, smelt(z_h(z)), belt_of(z_c(z)), smelt(z_l(z)), lift_of(z_v(z)), smelt(z_e(z)), g2, g3,
   end_cell(z_p(z)), belt_of(z_k(z)), link_cell(b, z_y(z)), belt_of(z_j(z)), belt_of(z_i(z)), bare(z_n1(z)), bare(z_n2(z)), B.Still{}, B.Still{}, B.Still{}]

def cells(+b: Beat, +z: Z) -> +List<B.Cell>:
  board(b, z, flips(z_fj(z)), flips(z_fi(z)), flips(z_fg(z)))

def work_at(+b: Beat, +z: Z, +todo: +List<Nat>) -> B.Work:
  B.Work{cells(b, z), z_done(z), todo, z_sold(z), False{}, False{}}

# ---- The parts of the state by name ----

'''
S+='type Who is Data:\n'+''.join(f'  {w}{{}}\n' for w in who)+'\n'
S+='# The belts: Kay brings coal, the others take silicon out: Cee from R and E, Jay from A and the unloader 6, Eye from L and H.\ntype Lane is Data:\n'+''.join(f'  {w}{{}}\n' for w,_,_ in lanes)+'\n'
S+='type Hoist is Data:\n'+''.join(f'  {w}{{}}\n' for w,_,_ in arms)+'\n'
S+=pick('who_at','Who',[(w,f'{at[w]}n') for w in who],'Nat')+pick('base_of','Who',[(w,f'P.base_{w.lower()}()') for w in who],'+List<B.Way>')
S+=pick('lane_at','Lane',[(w,f'{n}n') for w,_,n in lanes],'Nat')
S+=pick('hoist_at','Hoist',[(w,f'{n}n') for w,_,n in arms],'Nat')+pick('hoist_base','Hoist',[('Six','P.base_six()'),('Eight','P.base_eight()')],'+List<B.Way>')
W=[(w,w.lower()) for w in who]; L=[(w,f) for w,f,_ in lanes]; H=[(w,f) for w,f,_ in arms]
S+=get('pot','Who',W,'Pot')+put('set_pot','Who',W,'Pot')+get('lane','Lane',L,'Strip')+put('set_lane','Lane',L,'Strip')+get('hoist','Hoist',H,'Arm')+put('set_hoist','Hoist',H,'Arm')
for nm,f,ty in (('end','p','Tank'),('link','y','Tank'),('done','done','+List<Nat>'),('sold','sold','Nat'),('n1','n1','Nat'),('n2','n2','Nat')):
    S+=f'def set_{nm}(+x: {ty}, +z: Z) -> Z:\n  {setz(**{f:"x"})}\n\n'
S+=f'def with_flips(+g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +z: Z) -> Z:\n  {setz(fj="g1",fi="g2",fg="g3")}\n\n'
S+=f'''# ---- Flip bits ----

def first(ds: +List<B.Cell>, c: B.Cell) -> B.Cell:
  match ds:
    case Nil{{}}:
      c
    case Con{{d, r}}:
      d

def rest(ds: +List<B.Cell>) -> +List<B.Cell>:
  match ds:
    case Nil{{}}:
      Nil{{}}
    case Con{{d, r}}:
      r

def is_gate(p: B.Part) -> Bool:
  match p:
    case B.Gate{{k, s, n}}:
      True{{}}
    case o:
      False{{}}

def choose(gate: Bool, c: B.Cell, d: B.Cell) -> B.Cell:
  match gate:
    case True{{}}:
      d
    case False{{}}:
      c

# cs, with the gates' cells from ds.
def merge(ps: +List<B.Part>, cs: +List<B.Cell>, +ds: +List<B.Cell>) -> +List<B.Cell>:
  match ps cs:
    case Con{{p, r}} Con{{+c, s}}:
      choose(is_gate(p), c, first(ds, c)) <> merge(r, s, rest(ds))
    case _ cs:
      cs

def alike_is(p: B.Part, +c: B.Cell, +d: B.Cell, +a: Mo.Alike(p, c, d)) -> {{d == choose(is_gate(p), c, d) : B.Cell}}:
  match p:
    case B.Gate{{k, s, n}}:
      {{==}}
@@OTHERS@@
def merged(ps: +List<B.Part>, cs: +List<B.Cell>, ds: +List<B.Cell>, +f: Mo.Flipped(ps, cs, ds)) -> {{ds == merge(ps, cs, ds) : +List<B.Cell>}}:
  match ps cs ds:
    case Nil{{}} +cs +ds:
      Equal.sym(+List<B.Cell>, cs, ds, f)
    case Con{{p, r}} Nil{{}} Nil{{}}:
      {{==}}
    case Con{{+p, +r}} Con{{+c, +s}} Con{{+d, +e}}:
      %alike_is(p, c, d, M.fst(Mo.Alike(p, c, d), Mo.Flipped(r, s, e), f)) : {{Con{{d, e}} == Con{{_, merge(r, s, e)}} : +List<B.Cell>}}
      %merged(r, s, e, M.snd(Mo.Alike(p, c, d), Mo.Flipped(r, s, e), f)) : {{Con{{d, e}} == Con{{d, _}} : +List<B.Cell>}}
      {{==}}
    case Con{{+p, +r}} Nil{{}} Con{{+d, +e}}:
      Empty.absurd({{Con{{d, e}} == merge(Con{{p, r}}, Nil{{}}, Con{{d, e}}) : +List<B.Cell>}}, f)
    case Con{{+p, +r}} Con{{+c, +s}} Nil{{}}:
      Empty.absurd({{Nil{{}} == merge(Con{{p, r}}, Con{{c, s}}, Nil{{}}) : +List<B.Cell>}}, f)

def Bits(+d: B.Cell) -> Data:
  Sigma<&2, &2, B.Sides, +f => {{flips(f) == d : B.Cell}}>

def bits(+e: Nat, +n: Nat, +w: Nat, +s: Nat, d: B.Cell, +h: Mo.Sound(Some{{gate(e, n, w, s)}}, Some{{d}})) -> Bits(d):
  match d:
    case B.Flips{{+e1, +n1, +w1, +s1}}:
      (B.Sides{{e1, n1, w1, s1}}, {{==}})
    case B.Belt{{+y0, +y1, +y2}}:
      Empty.absurd(Bits(B.Belt{{y0, y1, y2}}), h)
    case B.Smelt{{+y0, +y1, +y2, +y3, +y4}}:
      Empty.absurd(Bits(B.Smelt{{y0, y1, y2, y3, y4}}), h)
    case B.Held{{+y0, +y1, +y2, +y3, +y4, +y5, +y6}}:
      Empty.absurd(Bits(B.Held{{y0, y1, y2, y3, y4, y5, y6}}), h)
    case B.Lanes{{+y0, +y1, +y2, +y3, +y4}}:
      Empty.absurd(Bits(B.Lanes{{y0, y1, y2, y3, y4}}), h)
    case B.Stock{{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}}:
      Empty.absurd(Bits(B.Stock{{y0, y1, y2, y3, y4, y5, y6, y7}}), h)
    case B.Lift{{+y0, +y1, +y2}}:
      Empty.absurd(Bits(B.Lift{{y0, y1, y2}}), h)
    case B.Tray{{+y0, +y1, +y2, +y3, +y4, +y5}}:
      Empty.absurd(Bits(B.Tray{{y0, y1, y2, y3, y4, y5}}), h)
    case B.Still{{}}:
      Empty.absurd(Bits(B.Still{{}}), h)

'''
S=S[:S.index('def bits(')]+'def bits(+kind: B.Valve, +set: Maybe<&2, M.Item>, +nr: B.Four, d: B.Cell, +h: Mo.Sound(Some{B.Gate{kind, set, nr}}, Some{d})) -> Bits(d):\n'+S[S.index('  match d:',S.index('def bits(')):]
n=22
S+='''def valves(+t: M.Timing, +l: B.Luck, +b: Beat, +z: Z) -> Mo.Valves(P.parts(t, l), cells(b, z)):
  '''+'('+', ('.join(['Unit{}']*n)+', Unit{}'+')'*n+'''

# The state after some flips.
def Turned(+b: Beat, +z: Z, +ds: +List<B.Cell>) -> Data:
  Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g3 => {ds == cells(b, with_flips(g1, g2, g3, z)) : +List<B.Cell>}>>>

def turned_at(+b: Beat, +z: Z, +ds: +List<B.Cell>, +d1: B.Cell, +d2: B.Cell, +d3: B.Cell, +e: {ds == board(b, z, d1, d2, d3) : +List<B.Cell>}, x: Bits(d1), y: Bits(d2), w: Bits(d3)) -> Turned(b, z, ds):
  (+g1, +p1) = x
  (+g2, +p2) = y
  (+g3, +p3) = w
  (g1, (g2, (g3,
    (%Equal.sym(B.Cell, flips(g1), d1, p1) : {ds == board(b, z, _, flips(g2), flips(g3)) : +List<B.Cell>}
     %Equal.sym(B.Cell, flips(g2), d2, p2) : {ds == board(b, z, d1, _, flips(g3)) : +List<B.Cell>}
     %Equal.sym(B.Cell, flips(g3), d3, p3) : {ds == board(b, z, d1, d2, _) : +List<B.Cell>}
     e))))

def turned(+t: M.Timing, +l: B.Luck, +b: Beat, +z: Z, +ds: +List<B.Cell>, +f: Mo.Flipped(P.parts(t, l), cells(b, z), ds)) -> Turned(b, z, ds):
  +r1 = {rest(ds) : +List<B.Cell>}
  +r10 = {rest(rest(rest(rest(rest(rest(rest(rest(rest(r1))))))))) : +List<B.Cell>}
  +d1 = {first(r1, flips(z_fj(z))) : B.Cell}
  +d2 = {first(r10, flips(z_fi(z))) : B.Cell}
  +d3 = {first(rest(r10), flips(z_fg(z))) : B.Cell}
  +e = {merged(P.parts(t, l), cells(b, z), ds, f) : {ds == board(b, z, d1, d2, d3) : +List<B.Cell>}}
  +v = {Mo.flipped_valves(P.parts(t, l), cells(b, z), ds, valves(t, l, b, z), f) : Mo.Valves(P.parts(t, l), ds)}
  +u = {(%e : Mo.Valves(P.parts(t, l), _)
      v) : Mo.Valves(P.parts(t, l), board(b, z, d1, d2, d3))}
  turned_at(b, z, ds, d1, d2, d3, e,
    bits(B.Invert{}, Some{M.Silicon{}}, B.Four{Some{2n}, Some{5n}, Some{0n}, Some{15n}}, d1, Mo.sound_get(P.parts(t, l), board(b, z, d1, d2, d3), 1n, u)),
    bits(B.Invert{}, Some{M.Silicon{}}, B.Four{Some{11n}, Some{16n}, Some{7n}, Some{5n}}, d2, Mo.sound_get(P.parts(t, l), board(b, z, d1, d2, d3), 10n, u)),
    bits(B.Under{}, None{}, B.Four{Some{12n}, Some{13n}, Some{10n}, Some{5n}}, d3, Mo.sound_get(P.parts(t, l), board(b, z, d1, d2, d3), 11n, u)))
'''
ps=re.search(r'type Part is Data:\n((?:  .*\n)+)',open('model/Blocks.bend').read()).group(1)
oth=''
for ln in re.findall(r'^  (\w+)\{(.*)\}',ps,re.M):
    if ln[0]=='Gate': continue
    depth=0; n=1 if ln[1] else 0
    for ch in ln[1]:
        if ch in '<(': depth+=1
        if ch in '>)': depth-=1
        if ch==',' and depth==0: n+=1
    oth+=f"    case B.{ln[0]}{{{', '.join(f'y{i}' for i in range(n))}}}:\n      Equal.sym(B.Cell, c, d, a)\n"
S=S.replace('@@OTHERS@@',oth)
open('model/FiveState.bend','w').write(S)
