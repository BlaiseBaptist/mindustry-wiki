# Writes model/SizesRole.bend: the role of a tile, and what Chain.gives, takes and draws say of it.
BL='Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void'.split()
D=['East','North','West','South']
T='B.Tile{B.%s{}, x, y, rot, set, to, ls}'
ANY=[b for b in BL if b not in('Smelter','Node','Bridge','Phase','Unloader')]
o='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SizesKind.bend as K

# The role of a tile for SizesKind.bend, and that it may do there all that Chain.bend lets the tile do.
# Written by explore/sizes/gen_role.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def span_role(w: Maybe<&2, B.Way>) -> K.Role:
  match w:
    case None{}:
      K.End{}
    case Some{B.Way{k, d}}:
      K.Link{d}

def role_of(t: B.Tile, +ts: +List<B.Tile>) -> K.Role:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          K.Oven{}
        case B.Node{}:
          K.Idle{}
        case B.Bridge{}:
          span_role(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}))
        case B.Phase{}:
          span_role(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}))
        case B.Unloader{}:
          K.Lift{}
        case o:
          K.Any{}

# ---- Handing on ----

def gives_ok(raw: Bool, k: K.Role) -> Bool:
  match k:
    case K.Oven{}:
      Bool.not(raw)
    case K.Any{}:
      True{}
    case K.Lift{}:
      True{}
    case K.End{}:
      True{}
    case o:
      False{}

def span_gives(w: Maybe<&2, B.Way>, +raw: Bool, +r: Bool, h: Yes(C.no_way(w) && r)) -> Yes(gives_ok(raw, span_role(w))):
  match w:
    case None{}:
      {==}
    case Some{B.Way{k, d}}:
      Empty.absurd(Yes(False{}), A.false_true(h))

def item_out(item: M.Item, h: Yes(M.same_item(item, M.Silicon{}))) -> Yes(Bool.not(H.raw(item))):
  match item:
    case M.Coal{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case M.Sand{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case M.Silicon{}:
      {==}

'''
def fn(name,args,ret,cases,m='b'):
    s=f'def {name}({args}) -> {ret}:\n  match {m}:\n'
    for b in BL: s+=f'    case B.{b}{{}}:\n      {cases(b)}\n'
    return s+'\n'
pre='b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>'
TB='B.Tile{b, x, y, rot, set, to, ls}'
o+=fn('gives_go',pre+f', +ts: +List<B.Tile>, +k: Nat, +in: Game.Rot, +out: Game.Rot, +item: M.Item, h: Yes(C.gives({TB}, ts, k, in, out, item))',f'Yes(gives_ok(H.raw(item), role_of({TB}, ts)))',
 lambda b:'item_out(item, h)' if b=='Smelter' else 'Empty.absurd(Yes(False{}), A.false_true(h))' if b=='Node' else f'span_gives(B.link_way(ts, {T%b}), H.raw(item), B.bit(B.open_sides(ts, k), out), h)' if b in('Bridge','Phase') else '{==}')
o+='''def gives_role(t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +in: Game.Rot, +out: Game.Rot, +item: M.Item, h: Yes(C.gives(t, ts, k, in, out, item))) -> Yes(gives_ok(H.raw(item), role_of(t, ts))):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      gives_go(b, x, y, rot, set, to, ls, ts, k, in, out, item, h)

# ---- Taking ----

def turned(d: Game.Rot, e: Game.Rot, h: Yes(Bool.not(P.same_rot(B.back(d), e)))) -> Yes(Bool.not(P.same_rot(d, B.back(e)))):
  match d e:
'''
opp={'East':'West','West':'East','North':'South','South':'North'}
for d in D:
    for e in D: o+=f'    case Game.{d}{{}} Game.{e}{{}}:\n      '+('Empty.absurd(Yes(False{}), A.false_true(h))' if opp[d]==e else '{==}')+'\n'
o+='''
def span_takes(w: Maybe<&2, B.Way>, +raw: Bool, +d: Game.Rot, h: Yes(B.not_ahead(w, d))) -> Yes(K.feeds(raw, False{}, d, span_role(w))):
  match w:
    case None{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case Some{B.Way{k, +e}}:
      turned(d, e, h)

def or_none(b: Bool, h: Yes(b)) -> Yes(b || False{}):
  match b:
    case True{}:
      {==}
    case False{}:
      h

'''
o+=fn('takes_go',pre+f', +ts: +List<B.Tile>, +d: Game.Rot, +belt: Bool, +item: M.Item, h: Yes(C.takes({TB}, ts, d, belt, item))',f'Yes(K.feeds(H.raw(item), False{{}}, d, role_of({TB}, ts)))',
 lambda b:'or_none(H.raw(item), h)' if b=='Smelter' else 'Empty.absurd(Yes(False{}), A.false_true(h))' if b in('Node','Unloader') else f'span_takes(B.link_way(ts, {T%b}), H.raw(item), d, h)' if b in('Bridge','Phase') else '{==}')
o+='''def takes_role(t: B.Tile, +ts: +List<B.Tile>, +d: Game.Rot, +belt: Bool, +item: M.Item, h: Yes(C.takes(t, ts, d, belt, item))) -> Yes(K.feeds(H.raw(item), False{}, d, role_of(t, ts))):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      takes_go(b, x, y, rot, set, to, ls, ts, d, belt, item, h)

# ---- Both together ----

def pair_go(raw: Bool, a: K.Role, +d: Game.Rot, b: K.Role, g: Yes(gives_ok(raw, a)), h: Yes(K.feeds(raw, False{}, d, b))) -> Yes(K.beside(raw, a, d, b)):
  match raw a b:
'''
R=['Open{}','Idle{}','Oven{}','Lift{}','End{}','Link{e}','Any{}']
for raw in('True','False'):
    for a in R:
        for b in R:
            gv=a in('Lift{}','End{}','Any{}') or (a=='Oven{}' and raw=='False')
            tk={'Open{}':True,'Any{}':True,'Link{e}':'L','Oven{}':raw=='True'}.get(b,False)
            a2=a.replace('{e}','{c}');goal=f'Yes(K.beside({raw}{{}}, K.{a2}, d, K.{b}))'
            if not gv: v=f'Empty.absurd({goal}, A.false_true(g))'
            elif tk is False: v=f'Empty.absurd({goal}, A.false_true(h))'
            elif tk=='L' and a!='Any{}': v='h'
            else: v='{==}'
            o+=f'    case {raw}{{}} K.{a2} K.{b}:\n      {v}\n'
o+='''
# ---- Drawing from a smelter or a stack, and stacks ----

def drawn_lift(raw: Bool, +d: Game.Rot) -> Yes(K.beside(raw, K.Oven{}, d, K.Lift{})):
  {==}

'''
Y2='B.Tile{by, x2, y2, rot2, set2, to2, ls2}'
o+=fn('draws_from',pre+', +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +set2: Maybe<&2, M.Item>, +item: M.Item, h: Yes(C.drawn_by(B.Unloader{}, b, set2, item))',f'Yes(K.beside(raw, role_of({TB}, ts), d, K.Lift{{}}))',
 lambda b:'{==}' if b in('Smelter',) else 'any_lift(raw)' if b=='Plastanium' else f'Empty.absurd(Yes(K.beside(raw, role_of({T%b}, ts), d, K.Lift{{}})), A.false_true(h))')
i=o.index('def draws_from');o=o[:i]+'''def any_lift(raw: Bool) -> Yes(True{}):
  {==}

'''+o[i:]
PB='B.Tile{by, x, y, rot, set, to, ls}'
o+=fn('draws_go','by: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +item: M.Item, h: Yes(C.draws(B.block_of(p), '+PB+', item))',f'Yes(K.beside(raw, role_of(p, ts), d, role_of({PB}, ts)))',
 lambda b:'draws_tile(p, ts, raw, d, set, item, h)' if b=='Unloader' else f'Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of({T%b}, ts))), A.false_true(h))',m='by')
i=o.index('def draws_go');o=o[:i]+'''def draws_tile(p: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +set: Maybe<&2, M.Item>, +item: M.Item, h: Yes(C.drawn_by(B.Unloader{}, B.block_of(p), set, item))) -> Yes(K.beside(raw, role_of(p, ts), d, K.Lift{})):
  match p:
    case B.Tile{b, +x, +y, +rot, +s, +to, +ls}:
      draws_from(b, x, y, rot, s, to, ls, ts, raw, d, set, item, h)

'''+o[i:]
o+='''def draws_role(+p: B.Tile, q: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +item: M.Item, h: Yes(C.draws(B.block_of(p), q, item))) -> Yes(K.beside(raw, role_of(p, ts), d, role_of(q, ts))):
  match q:
    case B.Tile{by, +x, +y, +rot, +set, +to, +ls}:
      draws_go(by, x, y, rot, set, to, ls, p, ts, raw, d, item, h)

# Not a node.
def live(k: K.Role) -> Bool:
  match k:
    case K.Idle{}:
      False{}
    case o:
      True{}

def full_any(raw: Bool, d: Game.Rot, b: K.Role, h: Yes(live(b))) -> Yes(K.beside(raw, K.Any{}, d, b)):
  match raw b:
'''
for raw in('True','False'):
    for b in R: o+=f'    case {raw}{{}} K.{b}:\n      '+('Empty.absurd(Yes(False{}), A.false_true(h))' if b=='Idle{}' else '{==}')+'\n'
o+='\n'
o+=fn('tray_go',pre+', +ts: +List<B.Tile>, h: Yes(B.stack_block(b))',f'{{role_of({TB}, ts) == K.Any{{}} : K.Role}}',lambda b:'{==}' if b=='Plastanium' else f'Empty.absurd({{role_of({T%b}, ts) == K.Any{{}} : K.Role}}, A.false_true(h))')
o+='''def tray_role(t: B.Tile, +ts: +List<B.Tile>, h: Yes(B.stack_block(B.block_of(t)))) -> {role_of(t, ts) == K.Any{} : K.Role}:
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      tray_go(b, x, y, rot, set, to, ls, ts, h)

# ---- At the ports ----

def out_role(raw: Bool, k: K.Role, r: Yes(Bool.not(raw)), s: Yes(live(k)), n: {k == K.Oven{} : K.Role} -> Empty, h: Yes(gives_ok(raw, k))) -> Yes(K.lets_out(k)):
  match k:
'''
for b in R: o+=f'    case K.{b}:\n      '+({'Oven{}':'Empty.absurd(Yes(False{}), n({==}))','Idle{}':'Empty.absurd(Yes(False{}), A.false_true(h))','Link{e}':'Empty.absurd(Yes(False{}), A.false_true(h))'}.get(b,'{==}'))+'\n'
o+='''
def in_role(raw: Bool, d: Game.Rot, k: K.Role, n: {k == K.Oven{} : K.Role} -> Empty, h: Yes(K.feeds(raw, False{}, d, k))) -> Yes(K.lets_in(k)):
  match k:
'''
for b in R: o+=f'    case K.{b}:\n      '+({'Oven{}':'Empty.absurd(Yes(False{}), n({==}))','Idle{}':'Empty.absurd(Yes(False{}), A.false_true(h))','Lift{}':'Empty.absurd(Yes(False{}), A.false_true(h))'}.get(b,'{==}'))+'\n'
o+='''
def span_spans(w: Maybe<&2, B.Way>) -> Yes(K.spans(span_role(w))):
  match w:
    case None{}:
      {==}
    case Some{B.Way{k, d}}:
      {==}

'''
o+=fn('spans_go',pre+', +ts: +List<B.Tile>, h: Yes(C.is_span(b))',f'Yes(K.spans(role_of({TB}, ts)))',lambda b:f'span_spans(B.link_way(ts, {T%b}))' if b in('Bridge','Phase') else f'Empty.absurd(Yes(K.spans(role_of({T%b}, ts))), A.false_true(h))')
o+='''def spans_role(t: B.Tile, +ts: +List<B.Tile>, h: Yes(C.is_span(B.block_of(t)))) -> Yes(K.spans(role_of(t, ts))):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      spans_go(b, x, y, rot, set, to, ls, ts, h)

def link_role_go(w: Maybe<&2, B.Way>, +k: Nat, +d: Game.Rot, e: {w == Some{B.Way{k, d}} : Maybe<&2, B.Way>}) -> {span_role(w) == K.Link{d} : K.Role}:
  Equal.cong(Maybe<&2, B.Way>, K.Role, z => span_role(z), w, Some{B.Way{k, d}}, e)

'''
o+=fn('links_go',pre+', +ts: +List<B.Tile>, +k: Nat, +d: Game.Rot, s: Yes(C.is_span(b)), e: {B.link_way(ts, '+TB+') == Some{B.Way{k, d}} : Maybe<&2, B.Way>}',f'{{role_of({TB}, ts) == K.Link{{d}} : K.Role}}',lambda b:f'link_role_go(B.link_way(ts, {T%b}), k, d, e)' if b in('Bridge','Phase') else f'Empty.absurd({{role_of({T%b}, ts) == K.Link{{d}} : K.Role}}, A.false_true(s))')
o+='''def link_role(t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +d: Game.Rot, s: Yes(C.is_span(B.block_of(t))), e: {B.link_way(ts, t) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}) -> {role_of(t, ts) == K.Link{d} : K.Role}:
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      links_go(b, x, y, rot, set, to, ls, ts, k, d, s, e)
'''
o+='''
# ---- What stands on a free cell ----

def free_role(k: K.Role) -> K.Role:
  match k:
    case K.Open{}:
      K.Any{}
    case K.Idle{}:
      K.Any{}
    case K.Oven{}:
      K.Any{}
    case o:
      o

def span_free(w: Maybe<&2, B.Way>) -> {free_role(span_role(w)) == span_role(w) : K.Role}:
  match w:
    case None{}:
      {==}
    case Some{B.Way{k, d}}:
      {==}

'''
def bad(b,g,h): return f'Empty.absurd({g}, A.false_true({h}))'
o+=fn('free_go',pre+f', +ts: +List<B.Tile>, s: Yes(Bool.not(PF.smelts(b))), n: Yes(Bool.not(B.is_node(b)))',f'{{free_role(role_of({TB}, ts)) == role_of({TB}, ts) : K.Role}}',
 lambda b: bad(b,f'{{free_role(role_of({T%b}, ts)) == role_of({T%b}, ts) : K.Role}}','s' if b=='Smelter' else 'n') if b in('Smelter','Node') else f'span_free(B.link_way(ts, {T%b}))' if b in('Bridge','Phase') else '{==}')
o+='''def free_same(t: B.Tile, +ts: +List<B.Tile>, s: Yes(Bool.not(PF.sm(t))), n: Yes(Bool.not(PF.nd(t)))) -> {free_role(role_of(t, ts)) == role_of(t, ts) : K.Role}:
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      free_go(b, x, y, rot, set, to, ls, ts, s, n)

'''
o+=fn('sm_go',pre+', +ts: +List<B.Tile>, h: Yes(PF.smelts(b))',f'{{role_of({TB}, ts) == K.Oven{{}} : K.Role}}',lambda b:'{==}' if b=='Smelter' else bad(b,f'{{role_of({T%b}, ts) == K.Oven{{}} : K.Role}}','h'))
o+='''def sm_role(t: B.Tile, +ts: +List<B.Tile>, h: Yes(PF.sm(t))) -> {role_of(t, ts) == K.Oven{} : K.Role}:
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      sm_go(b, x, y, rot, set, to, ls, ts, h)

'''
SZ={'Smelter':2,'Distributor':2,'Driver':3}
o+=fn('sizes','b: B.Block','{B.size(b) == 1n : Nat} | ({B.size(b) == 2n : Nat} | {B.size(b) == 3n : Nat})',lambda b:'Inr{Inr{{==}}}' if b=='Driver' else 'Inr{Inl{{==}}}' if b in SZ else 'Inl{{==}}')
o+=fn('sm_size','b: B.Block, h: Yes(PF.smelts(b))','{B.size(b) == 2n : Nat}',lambda b:'{==}' if b=='Smelter' else bad(b,'{B.size(B.%s{}) == 2n : Nat}'%b,'h'))
o+=fn('two_go',pre+', +ts: +List<B.Tile>, s: Yes(Bool.not(PF.smelts(b))), h: Yes(Nat.is_eq(B.size(b), 2n))',f'{{role_of({TB}, ts) == K.Any{{}} : K.Role}}',lambda b:'{==}' if b=='Distributor' else bad(b,f'{{role_of({T%b}, ts) == K.Any{{}} : K.Role}}','s' if b=='Smelter' else 'h'))
o+='''def two_role(t: B.Tile, +ts: +List<B.Tile>, s: Yes(Bool.not(PF.sm(t))), h: Yes(Nat.is_eq(B.size(B.block_of(t)), 2n))) -> {role_of(t, ts) == K.Any{} : K.Role}:
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      two_go(b, x, y, rot, set, to, ls, ts, s, h)
'''
open('/home/user/mindustry-wiki/model/SizesRole.bend','w').write(o)
