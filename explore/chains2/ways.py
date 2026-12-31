#!/usr/bin/env python3
"""Writes model/ChainWays.bend from explore/facts/facts.json and, for what separators give, build/site/calc/data.json (made from the game)."""
import json,os
ROOT=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'))
f=json.load(open(ROOT+'/explore/facts/facts.json')); d=json.load(open(ROOT+'/build/site/calc/data.json'))
NAMES='copper lead metaglass graphite sand coal titanium thorium scrap silicon plastanium phase-fabric surge-alloy spore-pod blast-compound pyratite'.split()
LIQ='water slag oil cryofluid'.split()
ID={**{n:i for i,n in enumerate(NAMES)},**{n:20+i for i,n in enumerate(LIQ)}}
gives={r['key']:sorted(ID[o] for o in r['outputs']) for r in d['recipes'] if r['kind']=='craft' and 'serpulo' in r['planets']}
rows=[]
for i,c in enumerate(f['crafters']):
    need=[ID[x['item']] for x in c['inputItems']]+[ID[x['liquid']] for x in c['inputLiquids']]
    make=[ID[x['item']] for x in c.get('outputItems') or []]+[ID[x['liquid']] for x in c.get('outputLiquids') or []] or gives.get(c['name'],[])
    if c['name'] in gives: assert sorted(make)==gives[c['name']],c['name']
    if make: rows.append((i,c['name'],c['size'],sorted(need),sorted(make)))
L=lambda xs:'['+', '.join(f'{x}n' for x in xs)+']'
CH=[('silicon_from_scrap',['coal','scrap'],'silicon'),('metaglass_from_scrap',['lead','scrap'],'metaglass'),('pyratite_from_scrap',['coal','lead','scrap'],'pyratite'),
    ('blast_from_coal',['coal','lead','sand','spore-pod'],'blast-compound'),('surge_from_coal',['copper','lead','sand','coal','titanium'],'surge-alloy'),('phase_from_scrap',['thorium','scrap'],'phase-fabric')]
def ways(table,raws,goal):
    have=set(raws); run=[]
    for _ in range(6):
        run=[r for r in table if set(r[3])<=have]; have|={m for r in run for m in r[4]}
    want={goal}
    for _ in range(6):
        for r in run:
            if set(r[4])&want: want|=set(r[3])
    # what is a raw item needn't be made, but it may be
    return [r for r in run if set(r[4])&want]
o='''import Base
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M

# WHICH MACHINES CAN TAKE PART IN A CHAIN. A request for a chain names raw items only, so
# a print may make what is between in any way. ways: of a list of machines those that can
# run when only the raw items come in, and that lead to the goal, directly or through others.
#   X_all    the recipe X of GenRecipes lists every machine without liquids that can take
#            part, and no other. So GenLaw.works and GenBest.Best are about all rivals
#            built of machines that take and make items. (Not so for surge alloy, see there.)
#   X_large  what could take part if every liquid were at hand (the game has pumps):
#            each further machine that makes an item is 2x2 or larger.
# So a rival with such a machine holds it, the last machine of the chain (2x2 or larger,
# with power) and a power node, 9 tiles, and has a tenth for the outlet, which is a carrying block. The
# last sentence is an argument, since liquids aren't part of GenBlocks; ten is the sum.
# The table is from explore/facts/facts.json. Written by explore/chains2/ways.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# name: GenBlocks.name_of. Items are the game's ids, liquids 20 and up.
type Way is Data:
  Way{name: Nat, size: Nat, needs: +List<Nat>, makes: +List<Nat>}

def has(xs: +List<Nat>, +i: Nat) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      Nat.is_eq(x, i) || has(r, i)

def all_in(xs: +List<Nat>, +ys: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      has(ys, x) && all_in(r, ys)

def some_in(xs: +List<Nat>, +ys: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      has(ys, x) || some_in(r, ys)

def keep(yes: Bool, w: Way, r: +List<Way>) -> +List<Way>:
  match yes:
    case True{}:
      w <> r
    case False{}:
      r

# The machines that run on what there is.
def able(ws: +List<Way>, +have: +List<Nat>) -> +List<Way>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{Way{+n, +s, +a, +b}, r}:
      keep(all_in(a, have), Way{n, s, a, b}, able(r, have))

def made(ws: +List<Way>, +have: +List<Nat>) -> +List<Nat>:
  match ws:
    case Nil{}:
      have
    case Con{Way{n, s, a, b}, r}:
      List.append(&2, Nat, b, made(r, have))

# Six steps are more than any chain of the game has.
def reach(k: Nat, +ws: +List<Way>, +have: +List<Nat>) -> +List<Nat>:
  match k:
    case 0n:
      have
    case 1n+j:
      reach(j, ws, made(able(ws, have), have))

# The machines that make something wanted.
def useful(ws: +List<Way>, +want: +List<Nat>) -> +List<Way>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{Way{+n, +s, +a, +b}, r}:
      keep(some_in(b, want), Way{n, s, a, b}, useful(r, want))

def needed(ws: +List<Way>, +want: +List<Nat>) -> +List<Nat>:
  match ws:
    case Nil{}:
      want
    case Con{Way{n, s, a, b}, r}:
      List.append(&2, Nat, a, needed(r, want))

def back(k: Nat, +ws: +List<Way>, +want: +List<Nat>) -> +List<Nat>:
  match k:
    case 0n:
      want
    case 1n+j:
      back(j, ws, needed(useful(ws, want), want))

def ways(+ws: +List<Way>, +raws: +List<Nat>, +goal: Nat) -> +List<Way>:
  +run = able(ws, reach(6n, ws, raws))
  useful(run, back(6n, run, [goal]))

def names(ws: +List<Way>) -> +List<Nat>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{Way{n, s, a, b}, r}:
      n <> names(r)

def called(ms: +List<G.Maker>) -> +List<Nat>:
  match ms:
    case Nil{}:
      Nil{}
    case Con{m, r}:
      G.name_of(m) <> called(r)

def same(+xs: +List<Nat>, +ys: +List<Nat>) -> Bool:
  all_in(xs, ys) && all_in(ys, xs)

def liquids() -> +List<Nat>:
  [20n, 21n, 22n, 23n]

# What isn't in the list and makes an item is 2x2 or larger.
def others_large(ws: +List<Way>, +listed: +List<Nat>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{Way{n, s, a, b}, r}:
      (has(listed, n) || (Nat.is_le(2n, s) || all_in(b, liquids()))) && others_large(r, listed)

def ten() -> {Nat.add(Nat.mul(2n, 2n), Nat.add(Nat.mul(2n, 2n), Nat.add(1n, 1n))) == 10n : Nat}:
  {==}

'''
dry=[r for r in rows if max(r[3]+r[4])<20]
def tab(name,note,rs): return f'# {note}\ndef {name}() -> +List<Way>:\n  ['+',\n   '.join(f'Way{{{i}n, {s}n, {L(a)}, {L(b)}}}' for i,n,s,a,b in rs)+']\n\n'
o+=tab('dry','The machines without liquids: '+', '.join(r[1] for r in dry)+'.',dry)+tab('all','All machines: '+', '.join(r[1] for r in rows)+'.',rows)
for fn,raws,goal in CH:
    R=[ID[x] for x in raws]; g=ID[goal]
    a=[r[1] for r in ways(dry,R,g)]; b=[r for r in ways(rows,R+[20,21,22,23],g) if r[1] not in a]
    assert all(r[2]>=2 or min(r[4])>=20 for r in b),(fn,b)
    if fn=='surge_from_coal':
        o+=f'''# {goal} from {', '.join(raws)}: {', '.join(a)}.
# THE RECIPE LISTS LESS: the crucible, with pyratite of its own, is missing. A best print
# for this request is best only among prints without a crucible (3x3), until the list
# has it or its size is counted.
law {fn}_short:
  {{same(names(ways(dry(), {L(R)}, {g}n)), called(G.makers_of(Rs.{fn}()))) == False{{}} : Bool}}

def {fn}_short():
  {{==}}

'''; continue
    o+=f'''# {goal} from {', '.join(raws)}: {', '.join(a)}.
law {fn}_all:
  Yes(same(names(ways(dry(), {L(R)}, {g}n)), called(G.makers_of(Rs.{fn}()))))

def {fn}_all():
  {{==}}

# With liquids also: {', '.join(r[1] for r in b)}.
law {fn}_large:
  Yes(others_large(ways(all(), List.append(&2, Nat, {L(R)}, liquids()), {g}n), called(G.makers_of(Rs.{fn}()))))

def {fn}_large():
  {{==}}

'''
open(ROOT+'/model/ChainWays.bend','w').write(o.rstrip('\n')+'\n')
