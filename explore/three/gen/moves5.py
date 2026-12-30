#!/usr/bin/env python3
"""moves5.py: writes model/FiveMoves.bend, after FourMoves.bend (explore/four/gen/moves.py and moves2.py of claude/bend2-four 9893016): silicon onto a belt."""
import re
four=open('/opt/t/four/model/FourMoves.bend').read() if len(__import__('sys').argv)<2 else open(__import__('sys').argv[1]).read()
def between(a,b): return four[four.index(a):four.index(b,four.index(a))]
who=['A','R','H','L','E','X']; at=dict(A=0,R=3,H=5,L=7,E=9,X=2); base=dict(A='a',R='r',H='h',L='l',E='e',X='six')
lane=dict(A='j',R='c',H='i',L='i',E='c',X='j'); LN=dict(j='Jay',c='Cee',i='Eye'); no=dict(j=15,c=6,i=16); side=dict(A=0,R=0,H=0,L=0,E=1,X=0)
def fn(n,res,f): return f'def {n}(w: Src) -> {res}:\n  match w:\n'+''.join(f'    case {w}{{}}:\n      {f(w)}\n' for w in who)+'\n'
gen=between('# ---- A fact about every door','# ---- Ore into a smelter ----')
nob=between('def or_no_l(','def ten(')
sil=between('# ---- Any landing','# ---- Ore over a link')
def trio(s):
    s=s.replace('+g1: B.Sides, +g2: B.Sides','+g: Trio').replace('&g1:B.Sides -> &g2:B.Sides','&g:Trio').replace('F.with_flips(g1, g2, z)','flip(g, z)').replace('g1, g2','g').replace('(g1, (g2, ','(g, (')
    return s
def src(s): return s.replace('F.Who','Src').replace('F.who_at','src_at').replace('F.base_of','src_base').replace('F.half_of','src_lane').replace('F.half_at','F.lane_at').replace('F.side_of','src_side').replace('F.parts(','P.parts(').replace('F.near(','P.near(')
gen=src(gen); nob=src(nob); sil=sil.replace(sil[sil.index('law silicon_lands:'):],'')   # the last part is written anew
i=sil.index('def landed_at('); j=sil.index('# ---- Silicon onto a belt')
head_l=trio(sil[:i])
landed='''def landed_at(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +item: M.Item, +es: +List<Mo.Door>, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  i: Mo.In(d, es), tk: {Mo.takes(F.cells(b, z), item, d) == True{} : Bool}, +end: {v == Mo.land(d, item, k, Mo.recell(F.work_at(b, z, todo), ds)) : B.Work}, x: F.Turned(b, z, ds)) ->
    Landed(t, l, b, z, todo, k, item, es, v):
  (+g1, y) = x
  (+g2, y1) = y
  (+g3, +e) = y1
  (Trio{g1, g2, g3}, (d, (i, (tk,
    (%e : {v == Mo.land(d, item, k, Mo.recell(F.work_at(b, z, todo), _)) : B.Work}
     end)))))

'''+sil[sil.index('def landed('):j]
sil=trio(src(sil[j:])); landed=src(landed)
# cases over the sources
def cases(s,name,body):
    i=s.index(name); m=s.index('\n  match w:\n',i)+len('\n  match w:\n'); e=s.index('\n\n',m)
    return s[:m]+body.rstrip('\n')+s[e:]
pu=''
for w in who:
    L=f'F.z_{lane[w]}(z)'
    bt=f'B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load({L}), M.Silicon{{}}, F.s_low({L}))'
    pu+=f'''    case {w}{{}}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, {bt}, Some{{B.Belt{{next, F.s_low({L}), 0n}}}}, es) :
           {{B.stored(_, Nat.is_eq(F.s_nap({L}), 60n), Some{{{no[lane[w]]}n}}, F.work_at(b, flip(g, z), todo)) ==
             F.work_at(b, F.set_lane(src_lane({w}{{}}), fuller({w}{{}}, {L}, next), flip(g, z)), M.wake(wakes({L}), {no[lane[w]]}n, todo)) : B.Work}}
         {{==}}))))
'''
sil=cases(sil,'def track_put(',pu)
sil=cases(sil,'def track_there(',''.join(f'    case {w}{{}}:\n      track_got(M.meet(0n, dir, rot), ar, src_side({w}{{}}), B.belt_of(f), F.s_load(F.z_{lane[w]}(z)), F.s_low(F.z_{lane[w]}(z)), ok, h)\n' for w in who))
# a belt that comes from there takes nothing
sil=sil.replace('''def silicon_part(''','''def shut_way(e: M.Exit) -> Bool:
  match e:
    case M.Wall{}:
      True{}
    case o:
      False{}

def track_ok(there: Bool, +armored: Bool, +e: M.Exit, +side: Bool) -> Bool:
  match there:
    case True{}:
      Bool.not(armored) && exit_ok(e, side)
    case False{}:
      shut_way(e)

def silicon_part(''',1)
sil=sil.replace('''      B.is_place(to, lane_no(w)) && (Bool.not(armored) && exit_ok(M.meet(0n, dir, rot), src_side(w)))
    case o:
      False{}''','''      track_ok(B.is_place(to, lane_no(w)), armored, M.meet(0n, dir, rot), src_side(w))
    case B.Lifter{a, b, c}:
      True{}
    case o:
      False{}''',1)
assert 'case B.Lifter{a, b, c}' in sil
sd=sil.index('def silicon_door(')
extra='''def wall_no(e: M.Exit, +ar: Bool, +belt: Bool, +load: M.Load, +low: U32, +ok: M.Yes(shut_way(e)), +h: {B.taken(B.belt_take(e, ar, belt, load, M.Silicon{}, low)) == True{} : Bool}) -> Empty:
  match e:
    case M.Wall{}:
      A.false_true(h)
    case M.Sink{}:
      A.false_true(ok)
    case M.Into{k, s}:
      A.false_true(ok)

def cell_no(c: Maybe<&2, B.Cell>, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +dir: Game.Rot, +f: B.From, +ok: M.Yes(shut_way(M.meet(0n, dir, rot))),
  +h: {B.taken(B.take(Some{B.Track{sp, ar, rot, fr, al}}, c, dir, f, M.Silicon{}, False{})) == True{} : Bool}) -> Empty:
  match c:
    case Some{B.Belt{+load, +low, +nap}}:
      wall_no(M.meet(0n, dir, rot), ar, B.belt_of(f), load, low, ok, h)
@@NOBELT@@

def lifter_no(c: Maybe<&2, B.Cell>, +a: Maybe<&2, M.Item>, +u: U32, +fu: U32, +dir: Game.Rot, +f: B.From, h: {B.taken(B.take(Some{B.Lifter{a, u, fu}}, c, dir, f, M.Silicon{}, False{})) == True{} : Bool}) -> Empty:
  match c:
@@ALLCELLS@@

def track_any(there: Bool, +w: Src, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g: Trio,
  +p: {B.is_place(to, lane_no(w)) == there : Bool}, +ok: M.Yes(track_ok(there, ar, M.meet(0n, dir, rot), src_side(w))),
  +h: {Mo.takes(F.cells(b, z), M.Silicon{}, Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}) == True{} : Bool}) ->
    SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))):
  match there:
    case True{}:
      track_in(w, sp, ar, rot, fr, al, to, dir, f, b, z, todo, k, g, M.joined(B.is_place(to, lane_no(w)), Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), src_side(w)), p, ok), h)
    case False{}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))),
        cell_no(B.cell_at(F.cells(b, z), to), sp, ar, rot, fr, al, dir, f, ok, h))

'''
bl=open('model/Blocks.bend').read()
def args(s):
    d=0;n=1 if s else 0
    for ch in s:
        if ch in '<(':d+=1
        if ch in '>)':d-=1
        if ch==',' and d==0:n+=1
    return n
C=[(a,args(b)) for a,b in re.findall(r'^  (\w+)\{(.*)\}',re.search(r'type Cell is Data:\n((?:  .*\n)+)',bl).group(1),re.M)]
allc=['    case None{}:\n      A.false_true(h)']+[f"    case Some{{B.{c}{{{', '.join(f'y{i}' for i in range(n))}}}}}:\n      A.false_true(h)" for c,n in C]
extra=extra.replace('@@NOBELT@@','\n'.join(x for x in allc if 'B.Belt{' not in x)).replace('@@ALLCELLS@@','\n'.join(allc))
sil=sil[:sd]+extra+sil[sd:]
sil=sil.replace('track_in(w, y0, y1, y2, y3, y4, to, dir, f, b, z, todo, k, g, ok, h)','track_any(B.is_place(to, lane_no(w)), w, y0, y1, y2, y3, y4, to, dir, f, b, z, todo, k, g, {==}, ok, h)')
a=sil.index('Some{B.Lifter{y0, y1, y2}}}',sil.index('def silicon_door(')); q=sil.index('A.false_true(ok)',a)
sil=sil[:q]+'lifter_no(B.cell_at(F.cells(b, z), to), y0, y1, y2, dir, f, h)'+sil[q+len('A.false_true(ok)'):]
sl='''law silicon_lands:
  for w: Src
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  for +y: B.Way
  for +v: B.Work
  for n: Mo.Near(y, P.near(l, src_at(w), src_base(w)))
  for x: Mo.Landing(P.parts(t, l), k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(src_at(w)), M.Silicon{}, y), F.work_at(b, z, todo), v)
  SiliconIn(w, b, z, todo, v)

'''
for w in who:
    a,bs=f'{at[w]}n',f'P.base_{base[w]}()'
    sl+=f'''def lands_{w.lower()}(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, P.near(l, {a}, {bs})),
  x: Landed(t, l, b, z, todo, k, M.Silicon{{}}, Mo.beyond(P.parts(t, l), B.plain({a}), M.Silicon{{}}, y), v)) -> SiliconIn({w}{{}}, b, z, todo, v):
  (+g, x1) = x
  (+d, x3) = x1
  (i, x4) = x3
  (tk, end) = x4
  silicon_at({w}{{}}, b, z, todo, k, v, g, d,
    every_in(~(e => silicon_ok({w}{{}}, e)), Mo.beyond(P.parts(t, l), B.plain({a}), M.Silicon{{}}, y), d, i,
      around_near(~(e => silicon_ok({w}{{}}, e)), P.parts(t, l), {a}, M.Silicon{{}}, {bs}, y, out_ways(l, {a}, {bs}, y, n), {{==}})), tk, end)

'''
sl+='def silicon_lands(w, t, l, b, z, todo, k, y, v, n, x):\n  match w:\n'
for w in who: sl+=f'    case {w}{{}}:\n      lands_{w.lower()}(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{{}}, Mo.beyond(P.parts(t, l), B.plain({at[w]}n), M.Silicon{{}}, y), v, x))\n'
H='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as Ent
import ./FiveBoard.bend as P
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# Where the silicon of the print with five smelters goes: from A and the unloader
# 6 (X) onto the belt below j, from L and H onto the one above i, from R and E
# onto the belt right of the node. Written by explore/three/gen/moves5.py after FourMoves.bend.

type Src is Data:
'''+''.join(f'  {w}{{}}\n' for w in who)+'\n'+fn('src_at','Nat',lambda w:f'{at[w]}n')+fn('src_base','+List<B.Way>',lambda w:f'P.base_{base[w]}()')+fn('src_lane','F.Lane',lambda w:f'F.{LN[lane[w]]}{{}}')+'# E stands beside its belt, the others behind theirs.\n'+fn('src_side','Bool',lambda w:'True{}' if side[w] else 'False{}')+'# An item is off the belt 1 + stay visits after it entered, if nothing is ahead.\n'+fn('src_stay','Nat',lambda w:'14n' if side[w] else '28n')+'''# The flips of the sorters j and i and the gate g.
type Trio is Data:
  Trio{j: B.Sides, i: B.Sides, g: B.Sides}

def t_j(g: Trio) -> B.Sides:
  match g:
    case Trio{j, i, g}:
      j

def t_i(g: Trio) -> B.Sides:
  match g:
    case Trio{j, i, g}:
      i

def t_g(g: Trio) -> B.Sides:
  match g:
    case Trio{j, i, g}:
      g

def flip(+g: Trio, +z: F.Z) -> F.Z:
  F.with_flips(t_j(g), t_i(g), t_g(g), z)

'''
sil=sil.replace('def fuller(+s: F.Strip, +next: M.Load) -> F.Strip:\n  F.Strip{next, F.s_low(s), 0n, Ent.added(F.s_due(s), 5n, 12n)}','def fuller(+w: Src, +s: F.Strip, +next: M.Load) -> F.Strip:\n  F.Strip{next, F.s_low(s), 0n, Ent.added(F.s_due(s), 12n, src_stay(w))}').replace('fuller(F.','fuller(w, F.').replace('fuller(my_lane','fuller(w, my_lane')
assert '12n, src_stay' in sil
# nobody takes it: the belt has no room
at_=dict(A=(1,'East',0),R=(6,'East',3),H=(11,'North',7),L=(10,'East',2),E=(6,'South',1),X=(1,'West',0))
sl+='''
# Nobody takes the silicon: the belt has no room.
def belt_full(w: Src, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +no: Mo.Nobody(P.near(l, src_at(w), src_base(w)), P.parts(t, l), F.cells(b, z), B.plain(src_at(w)), M.Silicon{})) ->
    {B.taken(B.belt_in(M.open(F.s_low(my_lane(w, z)), src_side(w)) && True{}, F.s_load(my_lane(w, z)), M.Silicon{}, M.entry(src_side(w)), F.s_low(my_lane(w, z)))) == False{} : Bool}:
  match w:
'''
for w in who:
    to,di,k=at_[w]; i=at[w]; way=f'B.Way{{{to}n, Game.{di}{{}}}}'; L=f'F.z_{lane[w]}(z)'; ix='Inr{'*k+'Inl{{==}}'+'}'*k; sd=['False{}','True{}'][side[w]]
    x=f'''not_way(t, l, b, z, {i}n, M.Silicon{{}}, {to}n, Game.{di}{{}},
          Lu.not_one({way}, P.near(l, {i}n, P.base_{base[w]}()), P.parts(t, l), F.cells(b, z), B.plain({i}n), M.Silicon{{}}, in_ways(l, {i}n, P.base_{base[w]}(), {way}, {ix}), no))'''
    if w=='H':   # by g: the phase end comes first, and takes no silicon
        X=f'B.taken(B.belt_in(M.open(F.s_low({L}), {sd}) && True{{}}, F.s_load({L}), M.Silicon{{}}, M.entry({sd}), F.s_low({L})))'
        x=f'or_no_r(B.taken(B.guard(Nat.is_lt(Nat.add(F.k_n(F.z_p(z)), 0n), 10n) && False{{}}, B.Stock{{F.k_n(F.z_p(z)), 0n, 1n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z)), [], 0n, False{{}}}})), {X} || False{{}},\n        {x})'
    sl+=f'    case {w}{{}}:\n      or_no_l(B.taken(B.belt_in(M.open(F.s_low({L}), {sd}) && True{{}}, F.s_load({L}), M.Silicon{{}}, M.entry({sd}), F.s_low({L}))), False{{}},\n        {x})\n'
# the belt was open as well
def rep(a,b):
    global sil
    assert a in sil,a
    sil=sil.replace(a,b)
rep("""  {M.push(F.s_load(s), M.Silicon{}, M.entry(src_side(w))) == Some{next} : Maybe<&2, M.Load>}""","""  M.Both({M.push(F.s_load(s), M.Silicon{}, M.entry(src_side(w))) == Some{next} : Maybe<&2, M.Load>}, {M.open(F.s_low(s), src_side(w)) == True{} : Bool})""")
rep("""+next => M.Both({M.push(load, M.Silicon{}, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}, {got ==""","""+next => M.Both(M.Both({M.push(load, M.Silicon{}, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}, {M.open(low, side) == True{} : Bool}), {got ==""")
i=sil.index("def belt_got("); sil=sil[:i]+"""def with_open(+got: Maybe<&2, B.Cell>, +load: M.Load, +side: Bool, +low: U32, +o: {M.open(low, side) == True{} : Bool},
  x: Sigma<&2, &2, M.Load, +next => M.Both({M.push(load, M.Silicon{}, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}, {got == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>) -> Taken(got, load, side, low):
  (+next, y) = x
  (a, b) = y
  (next, ((a, o), b))

"""+sil[i:]
rep("def belt_got(free: Bool, +load: M.Load, +side: Bool, +low: U32, ","def belt_got(free: Bool, +load: M.Load, +side: Bool, +low: U32, +f: {M.open(low, side) && True{} == free : Bool}, ")
rep("      pushed(M.push(load, M.Silicon{}, M.entry(side)), low, h)","      with_open(B.belt_in(True{}, load, M.Silicon{}, M.entry(side), low), load, side, low, M.left(M.open(low, side), True{}, f), pushed(M.push(load, M.Silicon{}, M.entry(side)), low, h))")
rep("load, True{}, low, h)","load, True{}, low, {==}, h)"); rep("load, False{}, low, h)","load, False{}, low, {==}, h)")
open('model/FiveMoves.bend','w').write(H+gen+'# ---- Nobody takes it ----\n\n'+nob+src(head_l)+landed+sil+sl)
