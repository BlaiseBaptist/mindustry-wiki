"""model/ChainGlassSize.bend: no print of the chain lead + scrap -> metaglass has fewer than 8 tiles.
The argument about the box is KilnSize's; only the items and where the kiln comes from differ."""
import os,re
ROOT=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','..'))
src=open(os.path.join(ROOT,'model/KilnSize.bend')).read()
names=set(re.findall(r'^def ([\w.]+)\(',src,re.M))
def block(name,kw='def'):
    i=src.index(f'\n{kw} {name}'+('(' if kw=='def' and name!='eight' else ''))+1
    j=re.search(r'\n\n(?=\S)',src[i:]+'\n\n#').start()
    return src[i:i+j]
def outside(s,own):
    return re.sub(r'(?<![\w.{])([a-zA-Z_]\w*)(?=\()',lambda m:'Z.'+m[1] if m[1] in names and m[1] not in own else m[1],s)
crowd=block('crowded')
for a,b in (('Source(ins, ts, L.bounds(ts), 2n)','Source(ins, ts, L.bounds(ts), 3n)'),('here(ins, 2n,','here(ins, 3n,'),('here_as(ins, 2n,','here_as(ins, 3n,'),('0n, 2n, x, y, f, {==}','0n, 3n, x, y, f, {==}'),('grid, n, 2n, u, v, dir','grid, n, 3n, u, v, dir'),('sand','scrap')):
    assert a in crowd,a; crowd=crowd.replace(a,b)
fin=block('final'); fin=fin.replace('Source(ins, ts, L.bounds(ts), 2n)','Source(ins, ts, L.bounds(ts), 3n)').replace('sand','scrap')
i=src.index('def eight(d, w, bs, want, h):'); eight=src[i:].rstrip('\n')
for a,b in (('Rs.metaglass()','Rs.metaglass_from_scrap()'),('supplied_ok(3n,','supplied_ok(4n,'),('L.within(ins, 2n, S.nth_rate(bs, 2n)) && L.enough(ins, 2n, L.use(q, 2n))','L.within(ins, 3n, S.nth_rate(bs, 3n)) && L.enough(ins, 3n, L.use(q, 3n))'),
  ('supply(ins, ts, q, 2n, ok','supply(ins, ts, q, 3n, ok'),('left(Nat.is_lt(0n, L.makers(ts)), G1, p0)) : Fed(ts)','mk) : Fed(ts)'),('def eight(d, w, bs, want, h)','def eight(d, w, bs, want, mk, h)')):
    assert a in eight,a; eight=eight.replace(a,b)
own={'crowded','final','eight','kiln_in'}
BL='Node Large Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void'.split()
kiln='''def is_kiln(k: G.Maker, e: Yes(L.same_maker(k, KB()))) -> Both({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k))):
  %Equal.sym(G.Maker, k, KB(), V.maker_sound(k, KB(), e)) : Both({G.maker_size(_) == 2n : Nat}, Yes(G.power_of(_)))
  ({==}, {==})

# The rest has a maker of it if this block is a pulverizer.
def not_this(+k: G.Maker, +r: +List<G.Tile>, e: Yes(L.same_maker(k, KP())), h: Yes(Bool.not(Bool.and(N.off(G.makes_of(k), 1n), K.tiles_off(r, 1n))))) -> Yes(K.has_maker(r, 1n)):
  not_go(k, r, V.maker_sound(k, KP(), e), h)

# A print of this chain that makes metaglass holds a kiln.
def kiln_in(ts: +List<G.Tile>, +kn: Yes(L.all_known(ts, rec())), +some: Yes(K.has_maker(ts, 1n))) -> Fed(ts):
  match ts:
    case Nil{}:
      Empty.absurd(Fed(Nil{}), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      +a = {L.one_of([KB(), KP()], k) : Bool}
      +b = {L.set_ok(item, rec()) : Bool}
      +t = {G.Tile{G.Factory{k}, x, y, rot, item, to, links} : G.Tile}
      T.either(L.same_maker(k, KB()), L.same_maker(k, KP()) || False{}, Fed(t <> r), left(a, b, left(a && b, L.all_known(r, rec()), kn)),
        e => kiln_here(k, x, y, rot, item, to, links, r, is_kiln(k, e)),
        e => kiln_later(t, r, kiln_in(r, right(a && b, L.all_known(r, rec()), kn), not_this(k, r, or_out(L.same_maker(k, KP()), e), some))))
'''
kiln=kiln.replace('def not_this(','''def not_go(k: G.Maker, +r: +List<G.Tile>, +e: {k == KP() : G.Maker}, h: Yes(Bool.not(Bool.and(N.off(G.makes_of(k), 1n), K.tiles_off(r, 1n))))) -> Yes(K.has_maker(r, 1n)):
  %e : Yes(Bool.not(Bool.and(N.off(G.makes_of(_), 1n), K.tiles_off(r, 1n))))
  h

def not_this(''',1)
for b in BL:
    kiln+=f'''    case Con{{G.Tile{{G.{b}{{}}, +x, +y, +rot, +item, +to, +links}}, +r}}:
      kiln_later(G.Tile{{G.{b}{{}}, x, y, rot, item, to, links}}, r, kiln_in(r, right(L.set_ok(item, rec()), L.all_known(r, rec()), kn), some))
'''
head='''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./ChainMaker.bend as K
import ./ChainNone.bend as N
import ./Final.bend as F
import ./FloorSite.bend as V
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# NO PRINT THAT TURNS LEAD AND SCRAP INTO METAGLASS HAS FEWER THAN 8 TILES (size),
# whatever machines, conveyors and nodes it is built from. Who delivers metaglass has a
# kiln (ChainMaker): 2x2 tiles. It needs a node of its own, an inlet for lead, one for
# scrap and an outlet, and those three don't fit on what is left of a box of 7 tiles:
# the box argument is that of KilnSize, with scrap in place of sand.
# Written by explore/chains2/gen/gen_size.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Both(A: Data, B: Data) -> Data:
  M.Both(A, B)

def rec() -> G.Recipe:
  Rs.metaglass_from_scrap()

def KB() -> G.Maker:
  Rs.kiln_in_metaglass_from_scrap()

def KP() -> G.Maker:
  Rs.pulverizer_in_metaglass_from_scrap()

'''
law='''# d: a design with a kiln (mk) that keeps the rules for one copy's share w of the
# metaglass and any budget bs, w not zero.
law eight:
  for +d: G.Design
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Yes(Nat.is_lt(0n, R.num(w)))
  for +mk: Yes(K.has_maker(G.tiles_of(d), 1n))
  for +h: Yes(L.legal(d, L.Request{Rs.metaglass_from_scrap(), w, bs}))
  Yes(Nat.is_le(8n, F.area_of(L.bounds(G.tiles_of(d)))))

'''
tail='''

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{rec(), w, bs}

def share_pos(w: R.Rate, k: Nat, h: U.positive(w)) -> Yes(Nat.is_lt(0n, R.num(M.share(w, k)))):
  match w:
    case R.Rate{a, p}:
      h

def with_kiln(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +k: Nat, +want: U.positive(w), h: L.works(ask(w, bs), d, 1n+k)) -> Yes(Nat.is_le(8n, X.area(d))):
  (+le, kp) = h
  +j = {Nat.sub(1n+k, 1n) : Nat}
  eight(d, M.share(w, j), L.shares(bs, j), share_pos(w, j, want), K.maker(ask(w, bs), d, 1n+k, want, {==}, (le, kp)), le)

def size_go(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, n: Nat, +want: U.positive(w), pn: Yes(Nat.is_lt(0n, n)), h: L.works(ask(w, bs), d, n)) -> Yes(Nat.is_le(8n, X.area(d))):
  match n:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(8n, X.area(d))), M.clash(pn))
    case 1n++k:
      with_kiln(w, bs, d, k, want, h)

# THE SIZE LIMIT, for any rate w above none, any supply bs and any number n of copies.
law size:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +d: G.Design
  for +n: Nat
  for +want: U.positive(w)
  for pn: Yes(Nat.is_lt(0n, n))
  for h: L.works(ask(w, bs), d, n)
  Yes(Nat.is_le(8n, X.area(d)))

def size(w, bs, d, n, want, pn, h):
  size_go(w, bs, d, n, want, pn, h)
'''
body='\n\n'.join([kiln.rstrip(),outside(crowd,own),outside(fin,own)])+'\n\n'+law+eight+tail
body=re.sub(r'(?<![\w.])(Fed|Source|left|right|kiln_here|kiln_later|or_out)(?=\()',r'Z.\1',body)
open(os.path.join(ROOT,'model/ChainGlassSize.bend'),'w').write(head+body)
