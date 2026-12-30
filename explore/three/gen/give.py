#!/usr/bin/env python3
"""give.py: writes model/FiveGive.bend: where the print's ore goes, exactly, by running B.accepts and B.hand on every number of items that matters."""
import re
PF=['coal','sand','made','prog','turn','left','seen','did','from']; PT=['Nat','Nat','Nat','U32','Nat','Nat','Bool','Nat','U32']
ZF=['a','r','h','l','e','p','y','k','c','j','i','u','v','fj','fi','fg','n1','n2','done','sold']
ZT=['F.Pot']*5+['F.Tank']*2+['F.Strip']*4+['F.Arm']*2+['B.Sides']*3+['Nat','Nat','+List<Nat>','Nat']
S='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./PhaseEnd.bend as En

# Where ore goes in the print with five smelters, exactly: the gate g and the
# sorters i and j ask their neighbours in a fixed order. Every law runs the
# rules on each number of items that matters. Written by explore/three/gen/give.py.

def ore(o: En.Ore, +p: F.Pot) -> Nat:
  match o:
    case En.Coal{}:
      F.p_coal(p)
    case En.Sand{}:
      F.p_sand(p)

def more(o: En.Ore, +p: F.Pot) -> F.Pot:
  match o:
    case En.Coal{}:
      F.Pot{1n+F.p_coal(p), F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}
    case En.Sand{}:
      F.Pot{F.p_coal(p), 1n+F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}

def room(+o: En.Ore, +w: F.Who, +z: F.Z) -> Bool:
  Nat.is_lt(ore(o, F.pot(w, z)), 10n)

# z with one more ore in w.
def fed(+o: En.Ore, +w: F.Who, +z: F.Z) -> F.Z:
  F.set_pot(w, more(o, F.pot(w, z)), z)

def either(first: Bool, x: F.Z, y: F.Z) -> F.Z:
  match first:
    case True{}:
      x
    case False{}:
      y

def takes(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +to: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item) -> Bool:
  B.accepts(3n, P.parts(t, l), F.cells(b, z), Some{to}, B.part_at(P.parts(t, l), Some{to}), B.cell_at(F.cells(b, z), Some{to}), dir, f, item)

def hands(+t: M.Timing, +l: B.Luck, +k: B.Tick, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +to: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item) -> B.Work:
  B.hand(3n, P.parts(t, l), k, Some{to}, B.part_at(P.parts(t, l), Some{to}), B.cell_at(F.cells(b, z), Some{to}), dir, f, item, F.work_at(b, z, todo))

def on_belt(+i: Nat) -> B.From:
  B.From{i, True{}, False{}, False{}, False{}, False{}}

'''
def zz(sub): return 'F.Z{'+', '.join(sub.get(f,f) for f in ZF)+'}'
def two(name,doc,ore,w1,w2,to,dir,frm,tank=False):
    """w1 first, then w2 (None: only w1)"""
    global S
    fi=PF.index(ore.lower()); ws=[w for w in (w1,w2) if w]
    def pot(w): return 'F.Pot{'+', '.join(w.lower()+'n' if i==fi else w.lower()+str(i) for i in range(9))+'}'
    tk={'p':'F.Tank{pn, p1, p2, p3}'} if tank else {}   # P's sand decides nothing, but the rules look at it
    pz=zz({w.lower():pot(w) for w in ws}|tk)
    vs=[f'+{w.lower()}{i}: {PT[i]}' for w in ws for i in range(9) if i!=fi]+[f'+{f}: {t}' for f,t in zip(ZF,ZT) if f.upper() not in ws and f not in tk]+(['+p1: M.Item','+p2: Nat','+p3: Bool'] if tank else [])
    names=[v[1:].split(':')[0] for v in vs]
    O=f'En.{ore}{{}}'; r=lambda w,z: f'room({O}, F.{w}{{}}, {z})'
    acc=lambda z:(f'{r(w1,z)} || {r(w2,z)}' if w2 else r(w1,z))
    out=lambda z:(f'either({r(w1,z)}, fed({O}, F.{w1}{{}}, {z}), fed({O}, F.{w2}{{}}, {z}))' if w2 else f'fed({O}, F.{w1}{{}}, {z})')
    A=f'{to}n, Game.{dir}{{}}, {frm}, M.{ore}{{}}'
    yes=lambda z: f'{{takes(t, lu, b, {z}, {A}) == {acc(z)} : Bool}}'
    got=lambda z: f'{{hands(t, lu, kk, b, {z}, todo, {A}) == F.work_at(b, {out(z)}, todo) : B.Work}}'
    base='+t: M.Timing, +lu: B.Luck, +b: F.Beat'
    cs=[w.lower()+'n' for w in ws]+(['pn'] if tank else []); cnt=', '.join(c+': Nat' for c in cs)
    cases=[]
    for x in range(12):
        if not w2: cases.append([x]); continue
        if x<10: cases.append([x,None])
        else: cases+=[[x,y] for y in range(12)]
    if tank: cases=[c+[q] for c in cases for q in range(12)]
    def pats(c,last):
        o=[]
        for v,x in zip(cs,c):
            o.append('+'+v if x is None else f'{x}n' if x<11 else f'11n++{v}')
        return ' '.join(o)
    tie=' '.join(cs)
    S+=f'def {name}_takes_at({base}, {cnt}, {", ".join(vs)}) ->\n    {yes(pz)}:\n  match {tie}:\n'
    for c in cases: S+=f'    case {pats(c,0)}:\n      {{==}}\n'
    S+=f'\n# {doc}\ndef {name}_takes({base}, z: F.Z) -> {yes("z")}:\n  match z:\n'
    pp=zz({f:'+'+f for f in ZF}|{w.lower():pot(w).replace('F.Pot{','F.Pot{+').replace(', ',', +') for w in ws}|({'p':'F.Tank{+pn, +p1, +p2, +p3}'} if tank else {}))
    S+=f'    case {pp}:\n      {name}_takes_at(t, lu, b, {", ".join(cs)}, {", ".join(names)})\n\n'
    need=lambda z: f'{{{acc(z)} == True{{}} : Bool}}'
    S+=f'def {name}_hands_at({base}, +kk: B.Tick, +todo: +List<Nat>, {cnt}, {", ".join(vs)}, +ok: {need(pz)}) ->\n    {got(pz)}:\n  match {tie}:\n'
    for c in cases:
        if (c[len(ws)-1] or 0)>=10:
            num=lambda v,x: '11n+'+v if x==11 else str(x)+'n'
            z=zz({w.lower():pot(w).replace(w.lower()+'n',num(w.lower()+'n',x)) for w,x in zip(ws,c)}|({'p':'F.Tank{'+num('pn',c[-1])+', p1, p2, p3}'} if tank else {}))
            S+=f'    case {pats(c,0)}:\n      Empty.absurd({got(z)}, A.false_true(ok))\n'
        else: S+=f'    case {pats(c,0)}:\n      {{==}}\n'
    S+=f'\ndef {name}_hands({base}, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {need("z")}) -> {got("z")}:\n  match z:\n'
    S+=f'    case {pp}:\n      {name}_hands_at(t, lu, b, kk, todo, {", ".join(cs)}, {", ".join(names)}, ok)\n\n'
two('coal_in','Coal comes down to g: to L while it has room, else to H.','Coal','L','H',11,'South','on_belt(13n)',True)
two('sand_gate','Sand from P to g: to H while it has room, else to L.','Sand','H','L',11,'West','B.plain(12n)')
two('sand_east','Sand from P to E.','Sand','E',None,9,'East','B.plain(12n)')
for o in ('Coal','Sand'):
    for who,to,d in (('A',1,'West'),('R',3,'East'),('H',5,'North')): two(f'six_{o.lower()}_{who.lower()}',f'The unloader 6 gives {o.lower()} to {who}.',o,who,None,to,d,'B.plain(2n)')
    for who,to,d in (('R',3,'South'),('H',5,'West'),('E',9,'East')): two(f'eight_{o.lower()}_{who.lower()}',f'The unloader 8 gives {o.lower()} to {who}.',o,who,None,to,d,'B.plain(8n)')
open('model/FiveGive.bend','w').write(S)
