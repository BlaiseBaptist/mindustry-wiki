#!/usr/bin/env python3
"""roll.py: writes model/FiveRoll.bend from the last part of model/Drift.bend: the law of one belt visit, with B.give itself in place of the doors."""
import re
src=open('model/Drift.bend').read()
blocks=re.split(r'\n(?=(?:def|law|type) )',src)
name=lambda b: re.match(r'(?:def|law|type) ([\w.]+)',b)
own={'Held','Left','one_go','one_end','one_is','two_go','two_free','two_end','two_is','three_go','three_free','three_end','three_is','roll_is'}
all_=[name(b).group(1) for b in blocks if name(b)]
ctors=['D0','D1','D2','D3','Site']
out=[]
for b in blocks:
    m=name(b)
    if not m or m.group(1) not in own: continue
    b=re.sub(r'\n\n+(#[^\n]*\n?)+\s*$','\n',b.rstrip()+'\n').rstrip()
    out.append(b)
t='\n\n'.join(out)
t=re.sub(r'\n  ~valves: [^\n]*','',t); t=re.sub(r'\n  for ~valves: [^\n]*','',t)
t=t.replace('~valves, ','').replace('def roll_is(E, P, at, valves, pass,','def roll_is(E, P, at, pass,')
t=re.sub(r'Mo\.Given\(parts_of\(at\(e\)\), tick_of\(at\(e\)\), item_of\(at\(e\)\), doors\(at\(e\)\), w, got\)','Given(at(e), w, got)',t)
t=re.sub(r'Mo\.give_is\(.*?, w, valves\(e, \dn, w, i\)\)','given(at(e), w, gives(at(e), w), {==})',t)
t=t.replace('{Mo.any(doors(x), B.cells_of(w), item_of(x)) == False{} : Bool}','{gives(x, w) == None{} : Maybe<&2, B.Work>}')
bad=[l for l in t.split('\n') if 'Mo.' in l or 'valves' in l]
assert not bad,bad[:3]
names=[n for n in all_ if n not in own and n not in ('Passes','doors')]
pat=re.compile(r'(?<![\w.])('+'|'.join(sorted(map(re.escape,names+ctors),key=len,reverse=True))+r')(?=[({])|(?<![\w.])(Due|Site)(?![\w({])')
t=pat.sub(lambda m:'D.'+m.group(0),t)
t=re.sub(r'(?<=-> )(Site|Due)\b',r'D.\1',t)
head='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Machine.bend as M
import ./Timing.bend as T

# One visit of a belt that carries one kind of item, as Drift.roll_is, but it
# says what B.give does with the lead item, not only which doors could take it:
# the order in which neighbours are asked matters for five smelters.
# Written by explore/three/gen/roll.py from Drift.bend.

def gives(+x: D.Site, +w: B.Work) -> Maybe<&2, B.Work>:
  B.give(D.parts_of(x), D.tick_of(x), D.front_of(x), D.rot_of(x), D.giver(x), D.item_of(x), w)

# v is w with one item of the belt handed on.
def Passes(+x: D.Site, +w: B.Work, +v: B.Work) -> Data:
  {gives(x, w) == Some{v} : Maybe<&2, B.Work>}

def Given(+x: D.Site, +w: B.Work, +got: Maybe<&2, B.Work>) -> Type:
  ({got == None{} : Maybe<&2, B.Work>} & {gives(x, w) == None{} : Maybe<&2, B.Work>}) |
    (&v:B.Work -> ({got == Some{v} : Maybe<&2, B.Work>} & Passes(x, w, v)))

def given(+x: D.Site, +w: B.Work, got: Maybe<&2, B.Work>, +e: {gives(x, w) == got : Maybe<&2, B.Work>}) -> Given(x, w, got):
  match got:
    case None{}:
      Inl{({==}, e)}
    case Some{+v}:
      Inr{(v, ({==}, e))}

'''
t=t.replace('@l:Passes(at(e), w, v)','@l:Passes(at(e), w, v)')
open('model/FiveRoll.bend','w').write(head+t+'\n')
