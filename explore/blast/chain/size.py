#!/usr/bin/env python3
"""Writes model/BlastChainSize.bend: no print that holds a blast mixer and a pyratite mixer has fewer than 12 tiles.
The case tables (full, tight, spare_at) are spelled out here."""
import itertools, os
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'..','..','..'))
out=[]
def emit(s): out.append(s.strip('\n')+'\n')
IN=lambda x,k: k<=x<k+2
TOUCH=lambda a,b: a<b+2 and b<a+2
def table(names, bounds, hyps, goal, stop):
    """all cases of the variables below their bounds. stop(vals): None or a proof as soon as the first values decide."""
    rows=[]
    def go(vals):
        i=len(vals)
        s=stop(vals)
        if s is not None:
            rows.append((vals,names[i:],s)); return
        for v in range(bounds[i]): go(vals+[v])
        rows.append((vals+[None],names[i+1:],f'A.not_lt_zero(z, {hyps[i]})'))
    go([])
    t=''
    for vals,rest,proof in rows:
        pat=' '.join([(f'{v}n' if v is not None else f'{bounds[i]}n++z') for i,v in enumerate(vals)]+rest)
        t+=f'    case {pat}:\n      {goal(vals,rest,bounds,proof)}\n'
    return t
val=lambda v,b: f'{v}n' if v is not None else f'{b}n+z'

emit('''
import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./KilnSize.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# No print that makes blast compound from coal, lead, sand and spore pods with a
# blast mixer and a pyratite mixer of its own has fewer than 12 tiles (twelve). This
# follows from the rules a print must keep (GenLaw.legal): it holds two mixers (2x2
# each), a power node and an inlet for lead, one for sand and an outlet. Of the boxes
# under 12 tiles only 2x5 and 5x2 have room for two mixers and a node; there one
# tile is left beside the node, with an outer side on at most one side across and one
# up or down, and what stands outside the three ports would overlap (KilnSize).
# Written by explore/blast/chain/size.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# Two mixers, at kx, ky and at jx, jy, stand over a common place.
def near(+a: Nat, +b: Nat) -> Bool:
  Nat.is_lt(a, Nat.add(b, 2n)) && Nat.is_lt(b, Nat.add(a, 2n))

def touch(+kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat) -> Bool:
  near(kx, jx) && near(ky, jy)

# ---- The two mixers of a print ----

# There is a machine of this kind.
def is_of(b: G.Block, +m: G.Maker) -> Bool:
  match b:
    case G.Factory{k}:
      L.same_maker(k, m)
    case o:
      False{}

def has_a(ts: +List<G.Tile>, +m: G.Maker) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      is_of(G.block_of(t), m) || has_a(r, m)

def blaster() -> G.Maker:
  Rs.blast_mixer_in_blast_from_coal()

def igniter() -> G.Maker:
  Rs.pyratite_mixer_in_blast_from_coal()

# The print has a blast mixer and a pyratite mixer.
def both_kinds(+d: G.Design) -> Bool:
  has_a(G.tiles_of(d), blaster()) && has_a(G.tiles_of(d), igniter())

def Mixer(+k: G.Maker) -> Data:
  K.Both({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k)))

def mixer_pick(a: Bool, +n: Nat, c: Bool, d: Bool, e: Bool, h: Yes(a && (Nat.is_eq(n, 2n) && (c && (Bool.not(Bool.xor(d, True{})) && e))))) -> K.Both({n == 2n : Nat}, Yes(d)):
  match a c d:
    case True{} True{} True{}:
      (A.eq_of_is_eq(n, 2n, K.left(Nat.is_eq(n, 2n), e, h)), {==})
    case True{} True{} False{}:
      Empty.absurd(K.Both({n == 2n : Nat}, Yes(False{})), M.clash(K.right(Nat.is_eq(n, 2n), False{}, h)))
    case True{} False{} d:
      Empty.absurd(K.Both({n == 2n : Nat}, Yes(d)), M.clash(K.right(Nat.is_eq(n, 2n), False{}, h)))
    case False{} c d:
      Empty.absurd(K.Both({n == 2n : Nat}, Yes(d)), M.clash(h))
''')
for nm,m,ticks,wd,needs in (('blast','blaster',50,10,'[0n, 0n, 0n, 1n, 0n, 1n], 4n'),('pyra','igniter',75,9,'[2n, 2n, 1n, 0n, 0n, 0n], 5n')):
    lst,mk=needs.rsplit(', ',1)
    emit(f'''
def {nm}_is(k: G.Maker, h: Yes(L.same_maker(k, {m}()))) -> Mixer(k):
  match k:
    case G.Maker{{a0, +a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}}:
      mixer_pick(Nat.is_eq(a0, {wd}n), a1, Nat.is_eq(a2, {ticks}n), a3, Nat.is_eq(a4, 80n) && (U32.is_eq(a5, 13421773) && (U32.is_eq(a6, 1073741824) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, {lst}) && (Nat.is_eq(a10, {mk}) && Nat.is_eq(a11, 1n))))))), h)
''')
BL='Node Large Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void'.split()
emit('''
# A mixer of the kind m stands somewhere in the list, clear of the tile t.
def Stand(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => K.Both(Yes(L.needs_power(ts)), Yes(K.stands(ts, x, y)))>>

def Beside(+ts: +List<G.Tile>, +kx: Nat, +ky: Nat) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => K.Both(Yes(K.stands(ts, x, y)), No(touch(kx, ky, x, y)))>>

def Twain(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => K.Both(Yes(L.needs_power(ts)), K.Both(Yes(K.stands(ts, x, y)), Beside(ts, x, y)))>>

def stands_first(+k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, z: Mixer(k)) ->
    K.Both(Yes(L.needs_power(G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r)), Yes(K.stands(G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r, x, y))):
  (+s, pw) = z
  (K.or_a(G.power_of(k), L.needs_power(r), pw),
    K.or_a(Nat.is_eq(G.maker_size(k), 2n) && (Nat.is_eq(x, x) && Nat.is_eq(y, y)), K.stands(r, x, y),
      K.both(Nat.is_eq(G.maker_size(k), 2n), Nat.is_eq(x, x) && Nat.is_eq(y, y), K.eq_yes(G.maker_size(k), 2n, s), K.both(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y)))))

def stands_later(t: G.Tile, +r: +List<G.Tile>, +x: Nat, +y: Nat, h: Yes(K.stands(r, x, y))) -> Yes(K.stands(t <> r, x, y)):
  match t:
    case G.Tile{+b, +a, +c, +rot, +item, +to, +links}:
      K.or_in(K.isa(0n, G.Tile{b, a, c, rot, item, to, links}) && K.foot(G.Tile{b, a, c, rot, item, to, links}, x, y), K.stands(r, x, y), h)

def beside_later(+t: G.Tile, +r: +List<G.Tile>, +kx: Nat, +ky: Nat, b: Beside(r, kx, ky)) -> Beside(t <> r, kx, ky):
  (+x, b1) = b
  (+y, b2) = b1
  (s, n) = b2
  (x, (y, (stands_later(t, r, x, y, s), n)))

def pair_later(t: G.Tile, +r: +List<G.Tile>, p: Twain(r)) -> Twain(t <> r):
  match t:
    case G.Tile{+b, +a, +c, +rot, +item, +to, +links}:
      (+x, p1) = p
      (+y, p2) = p1
      (+w, p3) = p2
      (+s, o) = p3
      +u = {G.Tile{b, a, c, rot, item, to, links} : G.Tile}
      (x, (y, (K.or_in(G.uses_power(b), L.needs_power(r), w), (stands_later(u, r, x, y, s), beside_later(u, r, x, y, o)))))

def no_of(b: Bool, h: Yes(Bool.not(b))) -> No(b):
  match b:
    case True{}:
      Empty.absurd(No(True{}), M.clash(h))
    case False{}:
      {==}

# What a block of 2x2 is clear of does not touch it.
def no_touch(+kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +s: Nat, +z: Nat, +es: {s == 2n : Nat}, +ez: {z == 2n : Nat}, h: Yes(Bool.not((Nat.is_lt(kx, Nat.add(jx, z)) && Nat.is_lt(jx, Nat.add(kx, s))) && (Nat.is_lt(ky, Nat.add(jy, z)) && Nat.is_lt(jy, Nat.add(ky, s)))))) ->
    No(touch(kx, ky, jx, jy)):
  no_of(touch(kx, ky, jx, jy),
    (%es : Yes(Bool.not((Nat.is_lt(kx, Nat.add(jx, 2n)) && Nat.is_lt(jx, Nat.add(kx, _))) && (Nat.is_lt(ky, Nat.add(jy, 2n)) && Nat.is_lt(jy, Nat.add(ky, _)))));
     %ez : Yes(Bool.not((Nat.is_lt(kx, Nat.add(jx, _)) && Nat.is_lt(jx, Nat.add(kx, s))) && (Nat.is_lt(ky, Nat.add(jy, _)) && Nat.is_lt(jy, Nat.add(ky, s)))));
     h))

''')
def second(nm,m):
    plain=''.join(f'''    case Con{{G.Tile{{G.{b}{{}}, +x, +y, +rot, +item, +to, +links}}, +r}}:
      beside_later(G.Tile{{G.{b}{{}}, x, y, rot, item, to, links}}, r, kx, ky, {nm}_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{{G.Factory{{k}}, 4n+kx, 4n+ky, rt, i2, t2, l2}}, G.Tile{{G.{b}{{}}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}})), G.clear_of(G.shift(r), G.Tile{{G.Factory{{k}}, 4n+kx, 4n+ky, rt, i2, t2, l2}}), c)))
''' for b in BL)
    return f'''
# A {nm} mixer in the rest of the list, which is clear of the mixer k at kx, ky.
def {nm}_beside_go(b: Bool, +m: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, +k: G.Maker, +kx: Nat, +ky: Nat, +zk: Mixer(k),
  +e: {{L.same_maker(m, {m}()) == b : Bool}}, h: Yes(b || has_a(r, {m}())), +c: Yes(Bool.not((Nat.is_lt(kx, Nat.add(x, G.maker_size(m))) && Nat.is_lt(x, Nat.add(kx, G.maker_size(k)))) && (Nat.is_lt(ky, Nat.add(y, G.maker_size(m))) && Nat.is_lt(y, Nat.add(ky, G.maker_size(k)))))),
  f: Yes(has_a(r, {m}())) -> Beside(r, kx, ky)) -> Beside(G.Tile{{G.Factory{{m}}, x, y, rot, item, to, links}} <> r, kx, ky):
  match b:
    case True{{}}:
      +zm = {{{nm}_is(m, e) : Mixer(m)}}
      +t = {{G.Tile{{G.Factory{{m}}, x, y, rot, item, to, links}} : G.Tile}}
      (x, (y, (M.snd(Yes(L.needs_power(t <> r)), Yes(K.stands(t <> r, x, y)), stands_first(m, x, y, rot, item, to, links, r, zm)),
        no_touch(kx, ky, x, y, G.maker_size(k), G.maker_size(m), M.fst({{G.maker_size(k) == 2n : Nat}}, Yes(G.power_of(k)), zk), M.fst({{G.maker_size(m) == 2n : Nat}}, Yes(G.power_of(m)), zm), c))))
    case False{{}}:
      beside_later(G.Tile{{G.Factory{{m}}, x, y, rot, item, to, links}}, r, kx, ky, f(h))

def {nm}_beside(ts: +List<G.Tile>, +k: G.Maker, +kx: Nat, +ky: Nat, +rt: Game.Rot, +i2: Maybe<&2, Nat>, +t2: Maybe<&2, Game.Link>, +l2: +List<Game.Link>, +zk: Mixer(k), +h: Yes(has_a(ts, {m}())),
  +c: Yes(G.clear_of(G.shift(ts), G.Tile{{G.Factory{{k}}, 4n+kx, 4n+ky, rt, i2, t2, l2}}))) -> Beside(ts, kx, ky):
  match ts:
    case Nil{{}}:
      Empty.absurd(Beside(Nil{{}}, kx, ky), M.clash(h))
    case Con{{G.Tile{{G.Factory{{+m}}, +x, +y, +rot, +item, +to, +links}}, +r}}:
      +me = {{G.Tile{{G.Factory{{k}}, 4n+kx, 4n+ky, rt, i2, t2, l2}} : G.Tile}}
      +ov = {{Bool.not(G.overlap(me, G.Tile{{G.Factory{{m}}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}})) : Bool}}
      {nm}_beside_go(L.same_maker(m, {m}()), m, x, y, rot, item, to, links, r, k, kx, ky, zk, {{==}}, h, K.left(ov, G.clear_of(G.shift(r), me), c),
        u => {nm}_beside(r, k, kx, ky, rt, i2, t2, l2, zk, u, K.right(ov, G.clear_of(G.shift(r), me), c)))
{plain}'''
emit(second('blast','blaster')); emit(second('pyra','igniter'))
TL=lambda b:f'G.Tile{{{b}, x, y, rot, item, to, links}}'
ST=lambda b:f'G.Tile{{{b}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}}'
emit(f'''
def first_two(+k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, +z: Mixer(k), o: Beside(r, x, y)) -> Twain({TL('G.Factory{k}')} <> r):
  +t = {{{TL('G.Factory{k}')} : G.Tile}}
  +f = {{stands_first(k, x, y, rot, item, to, links, r, z) : K.Both(Yes(L.needs_power(t <> r)), Yes(K.stands(t <> r, x, y)))}}
  (x, (y, (M.fst(Yes(L.needs_power(t <> r)), Yes(K.stands(t <> r, x, y)), f), (M.snd(Yes(L.needs_power(t <> r)), Yes(K.stands(t <> r, x, y)), f), beside_later(t, r, x, y, o)))))

# What same_maker asks besides the first number.
def tail_of(a1: Nat, a2: Nat, a3: Bool, a4: Nat, a5: U32, a6: U32, a7: Nat, a8: Nat, a9: +List<Nat>, a10: Nat, a11: Nat, m: G.Maker) -> Bool:
  match m:
    case G.Maker{{b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11}}:
      Nat.is_eq(a1, b1) && (Nat.is_eq(a2, b2) && (Bool.not(Bool.xor(a3, b3)) && (Nat.is_eq(a4, b4) && (U32.is_eq(a5, b5) && (U32.is_eq(a6, b6) && (Nat.is_eq(a7, b7) && (Nat.is_eq(a8, b8) && (L.same_nats(a9, b9) && (Nat.is_eq(a10, b10) && Nat.is_eq(a11, b11))))))))))

def first_yes(a: Bool, -b: Bool, h: Yes(a && b)) -> Yes(a):
  K.left(a, b, h)

# No machine is of both kinds.
def ten_nine(+n: Nat, +a: {{n == 10n : Nat}}, +b: {{n == 9n : Nat}}) -> Empty:
  +c = {{(%b : {{_ == 10n : Nat}}; a) : {{9n == 10n : Nat}}}}
  A.true_false((%Equal.sym(Nat, 9n, 10n, c) : {{Nat.is_eq(9n, _) == False{{}} : Bool}}; {{==}}))

def one_kind(k: G.Maker, +a: Yes(L.same_maker(k, blaster())), +b: Yes(L.same_maker(k, igniter()))) -> Empty:
  match k:
    case G.Maker{{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8, +a9, +a10, +a11}}:
      ten_nine(a0, A.eq_of_is_eq(a0, 10n, first_yes(Nat.is_eq(a0, 10n), tail_of(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, blaster()), a)),
        A.eq_of_is_eq(a0, 9n, first_yes(Nat.is_eq(a0, 9n), tail_of(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, igniter()), b)))

# The first mixer of the two and the other one after it.
def pair_go(a: Bool, b: Bool, +k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>,
  +ea: {{L.same_maker(k, blaster()) == a : Bool}}, +eb: {{L.same_maker(k, igniter()) == b : Bool}}, +h: Yes(a || has_a(r, blaster())), +g: Yes(b || has_a(r, igniter())),
  +c: Yes(G.clear_of(G.shift(r), {ST('G.Factory{k}')})), f: Yes(has_a(r, blaster())) -> Yes(has_a(r, igniter())) -> Twain(r)) -> Twain({TL('G.Factory{k}')} <> r):
  match a b:
    case False{{}} False{{}}:
      pair_later({TL('G.Factory{k}')}, r, f(h, g))
    case True{{}} False{{}}:
      first_two(k, x, y, rot, item, to, links, r, blast_is(k, ea), pyra_beside(r, k, x, y, rot, item, B.shift_to(to), B.shift_links(links), blast_is(k, ea), g, c))
    case False{{}} True{{}}:
      first_two(k, x, y, rot, item, to, links, r, pyra_is(k, eb), blast_beside(r, k, x, y, rot, item, B.shift_to(to), B.shift_links(links), pyra_is(k, eb), h, c))
    case True{{}} True{{}}:
      Empty.absurd(Twain({TL('G.Factory{k}')} <> r), one_kind(k, ea, eb))

def pair_in(ts: +List<G.Tile>, +h: Yes(has_a(ts, blaster())), +g: Yes(has_a(ts, igniter())), +c: Yes(G.apart(G.shift(ts)))) -> Twain(ts):
  match ts:
    case Nil{{}}:
      Empty.absurd(Twain(Nil{{}}), M.clash(h))
    case Con{{G.Tile{{G.Factory{{+k}}, +x, +y, +rot, +item, +to, +links}}, +r}}:
      +t = {{{ST('G.Factory{k}')} : G.Tile}}
      pair_go(L.same_maker(k, blaster()), L.same_maker(k, igniter()), k, x, y, rot, item, to, links, r, {{==}}, {{==}}, h, g, K.left(G.clear_of(G.shift(r), t), G.apart(G.shift(r)), c),
        u => v => pair_in(r, u, v, K.right(G.clear_of(G.shift(r), t), G.apart(G.shift(r)), c)))
'''+''.join(f'''    case Con{{G.Tile{{G.{b}{{}}, +x, +y, +rot, +item, +to, +links}}, +r}}:
      pair_later({TL('G.'+b+'{}')}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), {ST('G.'+b+'{}')}), G.apart(G.shift(r)), c)))
''' for b in BL))

# ---- geometry ----
emit('''
# ---- The one free place ----

def free(+x: Nat, +y: Nat, +kx: Nat, +ky: Nat) -> Data:
  No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n))
''')
# tight: two mixers don't fit in 3x3
def stop(v): return 'A.true_false(n)' if len(v)==4 else None
emit('''
# Two mixers have no room in 3x3.
def tight(kx: Nat, ky: Nat, jx: Nat, jy: Nat, a: Yes(Nat.is_lt(1n+kx, 3n)), b: Yes(Nat.is_lt(1n+ky, 3n)), c: Yes(Nat.is_lt(1n+jx, 3n)), d: Yes(Nat.is_lt(1n+jy, 3n)), n: No(touch(kx, ky, jx, jy))) -> Empty:
  match kx ky jx jy:
'''+table(['kx','ky','jx','jy'],[2,2,2,2],'abcd',lambda vals,rest,b,p:p,stop))
# 2 wide rows: ky=jy=0 first
emit('''
def low(k: Nat, h: Yes(Nat.is_lt(1n+k, 2n))) -> {k == 0n : Nat}:
  match k:
    case 0n:
      {==}
    case 1n++z:
      Empty.absurd({1n+z == 0n : Nat}, A.not_lt_zero(z, h))
''')
def mk(W):
    def stop(v):
        if len(v)>=2 and TOUCH(v[0],v[1]): return 'A.true_false(n)'
        if len(v)==4:
            k,j,x,y=v
            if IN(x,k): return 'A.true_false(p)'
            if IN(x,j): return 'A.true_false(q)'
            return '{==}'
        return None
    return stop
emit('''
# In 4x2 two mixers leave no place.
def full(kx: Nat, jx: Nat, x: Nat, y: Nat, a: Yes(Nat.is_lt(1n+kx, 4n)), c: Yes(Nat.is_lt(1n+jx, 4n)), i: Yes(Nat.is_lt(x, 4n)), j: Yes(Nat.is_lt(y, 2n)), n: No(touch(kx, 0n, jx, 0n)), p: free(x, y, kx, 0n), q: free(x, y, jx, 0n)) -> Empty:
  match kx jx x y:
'''+table(['kx','jx','x','y'],[3,3,4,2],'acij',lambda vals,rest,b,p:p,mk(4)))
SP={(0,2):4,(2,0):4,(0,3):2,(3,0):2,(1,3):0,(3,1):0}
emit('''
# In 5x2 they leave one column.
def spare(kx: Nat, jx: Nat) -> Nat:
  match kx jx:
    case 0n 2n:
      4n
    case 2n 0n:
      4n
    case 0n 3n:
      2n
    case 3n 0n:
      2n
    case k j:
      0n
''')
def goal(vals,rest,b,p):
    if p=='{==}': return p
    a=[val(v,b[i]) for i,v in enumerate(vals)]+rest
    return f'Empty.absurd({{{a[2]} == spare({a[0]}, {a[1]}) : Nat}}, {p})'
emit('''
def spare_at(kx: Nat, jx: Nat, x: Nat, y: Nat, a: Yes(Nat.is_lt(1n+kx, 5n)), c: Yes(Nat.is_lt(1n+jx, 5n)), i: Yes(Nat.is_lt(x, 5n)), j: Yes(Nat.is_lt(y, 2n)), n: No(touch(kx, 0n, jx, 0n)), p: free(x, y, kx, 0n), q: free(x, y, jx, 0n)) -> {x == spare(kx, jx) : Nat}:
  match kx jx x y:
'''+table(['kx','jx','x','y'],[4,4,5,2],'acij',goal,mk(5)))
def goal2(vals,rest,b,p):
    a=[val(v,b[i]) for i,v in enumerate(vals)]+rest
    return p if p=='{==}' else f'Empty.absurd(No(Nat.is_le(5n, 1n+spare({a[0]}, {a[1]})) && Nat.is_le(spare({a[0]}, {a[1]}), 0n)), {p})'
emit('''
def spare_end(kx: Nat, jx: Nat, a: Yes(Nat.is_lt(1n+kx, 5n)), c: Yes(Nat.is_lt(1n+jx, 5n)), n: No(touch(kx, 0n, jx, 0n))) -> No(Nat.is_le(5n, 1n+spare(kx, jx)) && Nat.is_le(spare(kx, jx), 0n)):
  match kx jx:
'''+table(['kx','jx'],[4,4],'ac',goal2,lambda v: '{==}' if len(v)==2 and (not TOUCH(*v) ) else ('A.true_false(n)' if len(v)==2 else None)))
FR='K.Free'
emit('''
# A place free of both mixers.
def Open(+w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +x: Nat, +y: Nat) -> Data:
  K.Both(K.Free(w, h, kx, ky, x, y), K.Free(w, h, jx, jy, x, y))

def op_k(+w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +x: Nat, +y: Nat, o: Open(w, h, kx, ky, jx, jy, x, y)) -> K.Free(w, h, kx, ky, x, y):
  M.fst(K.Free(w, h, kx, ky, x, y), K.Free(w, h, jx, jy, x, y), o)

def op_j(+w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +x: Nat, +y: Nat, o: Open(w, h, kx, ky, jx, jy, x, y)) -> K.Free(w, h, jx, jy, x, y):
  M.snd(K.Free(w, h, kx, ky, x, y), K.Free(w, h, jx, jy, x, y), o)

def turned(+w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +x: Nat, +y: Nat, +o: Open(w, h, kx, ky, jx, jy, x, y)) -> Open(h, w, ky, kx, jy, jx, y, x):
  (K.turned(w, h, kx, ky, x, y, op_k(w, h, kx, ky, jx, jy, x, y, o)), K.turned(w, h, jx, jy, x, y, op_j(w, h, kx, ky, jx, jy, x, y, o)))

def flat_go(+kx: Nat, +jx: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +a: Yes(Nat.is_lt(1n+kx, 5n)), +c: Yes(Nat.is_lt(1n+jx, 5n)), +n: No(touch(kx, 0n, jx, 0n)),
  +g: Open(5n, 2n, kx, 0n, jx, 0n, gx, gy), +p: Open(5n, 2n, kx, 0n, jx, 0n, px, py), +q: Open(5n, 2n, kx, 0n, jx, 0n, qx, qy), +u: K.Off(gx, gy, px, py), +v: K.Off(gx, gy, qx, qy)) -> K.Corner(5n, 2n, px, py, qx, qy):
''' + ''.join(f'''  +{z}k = {{op_k(5n, 2n, kx, 0n, jx, 0n, {z}x, {z}y, {z}) : K.Free(5n, 2n, kx, 0n, {z}x, {z}y)}}
  +{z}j = {{op_j(5n, 2n, kx, 0n, jx, 0n, {z}x, {z}y, {z}) : K.Free(5n, 2n, jx, 0n, {z}x, {z}y)}}
  +{z}2 = {{K.in_h(5n, 2n, kx, 0n, {z}x, {z}y, {z}k) : Yes(Nat.is_lt({z}y, 2n))}}
  +e{z} = {{spare_at(kx, jx, {z}x, {z}y, a, c, K.in_w(5n, 2n, kx, 0n, {z}x, {z}y, {z}k), {z}2, n, K.clear(5n, 2n, kx, 0n, {z}x, {z}y, {z}k), K.clear(5n, 2n, jx, 0n, {z}x, {z}y, {z}j)) : {{{z}x == spare(kx, jx) : Nat}}}}
''' for z in 'gpq')+'''  +sp = {spare(kx, jx) : Nat}
  +pg = {K.eq_yes(px, gx, Equal.trans(Nat, px, sp, gx, ep, Equal.sym(Nat, gx, sp, eg))) : Yes(Nat.is_eq(px, gx))}
  +qg = {K.eq_yes(qx, gx, Equal.trans(Nat, qx, sp, gx, eq, Equal.sym(Nat, gx, sp, eg))) : Yes(Nat.is_eq(qx, gx))}
  ((Equal.trans(Nat, px, sp, qx, ep, Equal.sym(Nat, qx, sp, eq)),
    K.other(gy, py, qy, g2, p2, q2, K.and_no(Nat.is_eq(px, gx), Nat.is_eq(py, gy), pg, u), K.and_no(Nat.is_eq(qx, gx), Nat.is_eq(qy, gy), qg, v))),
    ((%Equal.sym(Nat, px, sp, ep) : No(Nat.is_le(5n, 1n+_) && Nat.is_le(_, 0n)); spare_end(kx, jx, a, c, n)), K.end_y(py, p2)))

def flat(+kx: Nat, ky: Nat, +jx: Nat, jy: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +a: Yes(Nat.is_lt(1n+kx, 5n)), b: Yes(Nat.is_lt(1n+ky, 2n)), +c: Yes(Nat.is_lt(1n+jx, 5n)), d: Yes(Nat.is_lt(1n+jy, 2n)), +n: No(touch(kx, ky, jx, jy)),
  +g: Open(5n, 2n, kx, ky, jx, jy, gx, gy), +p: Open(5n, 2n, kx, ky, jx, jy, px, py), +q: Open(5n, 2n, kx, ky, jx, jy, qx, qy), +u: K.Off(gx, gy, px, py), +v: K.Off(gx, gy, qx, qy)) -> K.Corner(5n, 2n, px, py, qx, qy):
  match ky jy:
    case 0n 0n:
      flat_go(kx, jx, gx, gy, px, py, qx, qy, a, c, n, g, p, q, u, v)
    case 1n++z jy:
      Empty.absurd(K.Corner(5n, 2n, px, py, qx, qy), A.not_lt_zero(z, b))
    case 0n 1n++z:
      Empty.absurd(K.Corner(5n, 2n, px, py, qx, qy), A.not_lt_zero(z, d))

def full2(+kx: Nat, ky: Nat, +jx: Nat, jy: Nat, +x: Nat, +y: Nat, +a: Yes(Nat.is_lt(1n+kx, 4n)), b: Yes(Nat.is_lt(1n+ky, 2n)), +c: Yes(Nat.is_lt(1n+jx, 4n)), d: Yes(Nat.is_lt(1n+jy, 2n)), +n: No(touch(kx, ky, jx, jy)), +o: Open(4n, 2n, kx, ky, jx, jy, x, y)) -> Empty:
  match ky jy:
    case 0n 0n:
      +k = {op_k(4n, 2n, kx, 0n, jx, 0n, x, y, o) : K.Free(4n, 2n, kx, 0n, x, y)}
      full(kx, jx, x, y, a, c, K.in_w(4n, 2n, kx, 0n, x, y, k), K.in_h(4n, 2n, kx, 0n, x, y, k), n, K.clear(4n, 2n, kx, 0n, x, y, k), K.clear(4n, 2n, jx, 0n, x, y, op_j(4n, 2n, kx, 0n, jx, 0n, x, y, o)))
    case 1n++z jy:
      A.not_lt_zero(z, b)
    case 0n 1n++z:
      A.not_lt_zero(z, d)

def big(+w: Nat, +h: Nat, +m: Nat, +n: Nat, +a: Yes(Nat.is_le(m, w)), +b: Yes(Nat.is_le(n, h)), +c: Yes(Nat.is_le(12n, Nat.mul(m, n))), +l: Yes(Nat.is_lt(Nat.mul(w, h), 12n))) -> Empty:
  K.yes_no(Nat.is_le(12n, Nat.mul(w, h)), A.le_trans(12n, Nat.mul(m, n), Nat.mul(w, h), c, A.mul_le_mul(m, w, n, h, a, b)), K.never(Nat.is_le(12n, Nat.mul(w, h)), A.lt_not_le(Nat.mul(w, h), 12n, l)))

def lift(+k: Nat, +w: Nat, +a: Yes(Nat.is_lt(1n+k, w)), +b: Yes(Nat.is_le(w, 3n))) -> Yes(Nat.is_lt(1n+k, 3n)):
  A.lt_le_trans(1n+k, w, 3n, a, b)
''')
C=lambda w,h:f'K.Corner({w}, {h}, px, py, qx, qy)'
def tightc(w,h): return f'''    case {w}n {h}n:
      Empty.absurd({C(f'{w}n',f'{h}n')}, tight(kx, ky, jx, jy, lift(kx, {w}n, a, {{==}}), lift(ky, {h}n, b, {{==}}), lift(jx, {w}n, c, {{==}}), lift(jy, {h}n, d, {{==}}), n))
'''
fl='K.flip({0} && {1}, {2} && {3}, n)'
NT='turn_touch(kx, ky, jx, jy, n)'
emit(f'''
def turn_touch(+kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +n: No(touch(kx, ky, jx, jy))) -> No(touch(ky, kx, jy, jx)):
  K.flip(near(kx, jx), near(ky, jy), n)

def shape(w: Nat, h: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +a: Yes(Nat.is_lt(1n+kx, w)), +b: Yes(Nat.is_lt(1n+ky, h)), +c: Yes(Nat.is_lt(1n+jx, w)), +d: Yes(Nat.is_lt(1n+jy, h)), +n: No(touch(kx, ky, jx, jy)),
  +l: Yes(Nat.is_lt(Nat.mul(w, h), 12n)), +g: Open(w, h, kx, ky, jx, jy, gx, gy), +p: Open(w, h, kx, ky, jx, jy, px, py), +q: Open(w, h, kx, ky, jx, jy, qx, qy), +u: K.Off(gx, gy, px, py), +v: K.Off(gx, gy, qx, qy)) -> {C('w','h')}:
  match w h:
    case 0n +h:
      Empty.absurd({C('0n','h')}, M.clash(a))
    case 1n +h:
      Empty.absurd({C('1n','h')}, A.not_lt_zero(kx, a))
    case 2n++i 0n:
      Empty.absurd({C('2n+i','0n')}, M.clash(b))
    case 2n++i 1n:
      Empty.absurd({C('2n+i','1n')}, A.not_lt_zero(ky, b))
{tightc(2,2)}{tightc(2,3)}{tightc(3,2)}{tightc(3,3)}    case 4n 2n:
      Empty.absurd({C('4n','2n')}, full2(kx, ky, jx, jy, gx, gy, a, b, c, d, n, g))
    case 2n 4n:
      Empty.absurd({C('2n','4n')}, full2(ky, kx, jy, jx, gy, gx, b, a, d, c, {NT}, turned(2n, 4n, kx, ky, jx, jy, gx, gy, g)))
    case 5n 2n:
      flat(kx, ky, jx, jy, gx, gy, px, py, qx, qy, a, b, c, d, n, g, p, q, u, v)
    case 2n 5n:
      K.turned_back(2n, 5n, px, py, qx, qy, flat(ky, kx, jy, jx, gy, gx, py, px, qy, qx, b, a, d, c, {NT},
        turned(2n, 5n, kx, ky, jx, jy, gx, gy, g), turned(2n, 5n, kx, ky, jx, jy, px, py, p), turned(2n, 5n, kx, ky, jx, jy, qx, qy, q),
        K.flip(Nat.is_eq(px, gx), Nat.is_eq(py, gy), u), K.flip(Nat.is_eq(qx, gx), Nat.is_eq(qy, gy), v)))
    case 2n 6n++j:
      Empty.absurd({C('2n','6n+j')}, big(2n, 6n+j, 2n, 6n, {{==}}, A.zero_le(j), {{==}}, l))
    case 6n++i 2n:
      Empty.absurd({C('6n+i','2n')}, big(6n+i, 2n, 6n, 2n, A.zero_le(i), {{==}}, {{==}}, l))
    case 3n 4n++j:
      Empty.absurd({C('3n','4n+j')}, big(3n, 4n+j, 3n, 4n, {{==}}, A.zero_le(j), {{==}}, l))
    case 4n++i 3n++j:
      Empty.absurd({C('4n+i','3n+j')}, big(4n+i, 3n+j, 4n, 3n, A.zero_le(i), A.zero_le(j), {{==}}, l))
''')
emit('''
# ---- Counted from the corner of the box ----

def near_sub(l: Nat, x: Nat, k: Nat, a: Yes(Nat.is_le(l, x)), b: Yes(Nat.is_le(l, k))) -> {near(x, k) == near(Nat.sub(x, l), Nat.sub(k, l)) : Bool}:
  match l x k:
    case 0n +x +k:
      %Equal.sym(Nat, Nat.sub(x, 0n), x, K.sub_none(x)) : {near(x, k) == near(_, Nat.sub(k, 0n)) : Bool}
      %Equal.sym(Nat, Nat.sub(k, 0n), k, K.sub_none(k)) : {near(x, k) == near(x, _) : Bool}
      {==}
    case 1n++p 0n +k:
      Empty.absurd({near(0n, k) == near(Nat.sub(0n, 1n+p), Nat.sub(k, 1n+p)) : Bool}, M.clash(a))
    case 1n++p 1n++q 0n:
      Empty.absurd({near(1n+q, 0n) == near(Nat.sub(1n+q, 1n+p), Nat.sub(0n, 1n+p)) : Bool}, M.clash(b))
    case 1n+p 1n+q 1n+s:
      near_sub(p, q, s, a, b)
''')
BB='B.Bounds{l, d, r, t}'
def lts(ax,v):  # 1 + (v - lo) < hi - lo
    lo,hi,i1,i2=(('l','r','K.in_l','K.in_r') if ax=='x' else ('d','t','K.in_d','K.in_t'))
    kx=v+'x'; ky=v+'y'; c=v+ax
    return f'(%K.suc_sub({lo}, {c}, {i1}(l, d, r, t, {kx}, {ky}, {v})) : Yes(Nat.is_lt(_, Nat.sub({hi}, {lo}))); K.lt_sub({lo}, 1n+{c}, {hi}, {i1}(l, d, r, t, 1n+{kx}, 1n+{ky}, {v}1), {i2}(l, d, r, t, 1n+{kx}, 1n+{ky}, {v}1)))'
sub=lambda v:f'Nat.sub({v}x, l), Nat.sub({v}y, d)'
emit(f'''
def touch_sub(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +k: Yes(K.cell_in({BB}, kx, ky)), +j: Yes(K.cell_in({BB}, jx, jy)), +n: No(touch(kx, ky, jx, jy))) -> No(touch({sub('k')}, {sub('j')})):
  %near_sub(l, kx, jx, K.in_l(l, d, r, t, kx, ky, k), K.in_l(l, d, r, t, jx, jy, j)) : No(_ && near(Nat.sub(ky, d), Nat.sub(jy, d)))
  %near_sub(d, ky, jy, K.in_d(l, d, r, t, kx, ky, k), K.in_d(l, d, r, t, jx, jy, j)) : No(near(kx, jx) && _)
  n

# x, y lies in the box and on neither mixer.
def Room(+b: B.Bounds, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +x: Nat, +y: Nat) -> Data:
  K.Both(K.Site(b, kx, ky, x, y), K.Site(b, jx, jy, x, y))

def opened(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +x: Nat, +y: Nat, +k: Yes(K.cell_in({BB}, kx, ky)), +j: Yes(K.cell_in({BB}, jx, jy)), +z: Room({BB}, kx, ky, jx, jy, x, y)) ->
    Open(Nat.sub(r, l), Nat.sub(t, d), {sub('k')}, {sub('j')}, Nat.sub(x, l), Nat.sub(y, d)):
  (K.freed(l, d, r, t, kx, ky, x, y, k, M.fst(K.Site({BB}, kx, ky, x, y), K.Site({BB}, jx, jy, x, y), z)), K.freed(l, d, r, t, jx, jy, x, y, j, M.snd(K.Site({BB}, kx, ky, x, y), K.Site({BB}, jx, jy, x, y), z)))

def room_in(+b: B.Bounds, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +x: Nat, +y: Nat, z: Room(b, kx, ky, jx, jy, x, y)) -> Yes(K.cell_in(b, x, y)):
  M.fst(Yes(K.cell_in(b, x, y)), free(x, y, kx, ky), M.fst(K.Site(b, kx, ky, x, y), K.Site(b, jx, jy, x, y), z))

# In a box of fewer than 12 tiles with two mixers and a node at gx, gy, all other
# places are one, and it has no two sides that lie across from each other.
def port(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat,
  +k: Yes(K.cell_in({BB}, kx, ky)), +k1: Yes(K.cell_in({BB}, 1n+kx, 1n+ky)), +j: Yes(K.cell_in({BB}, jx, jy)), +j1: Yes(K.cell_in({BB}, 1n+jx, 1n+jy)), +n: No(touch(kx, ky, jx, jy)), small: Yes(Nat.is_lt(F.area_of({BB}), 12n)),
  +g: Room({BB}, kx, ky, jx, jy, gx, gy), +p: Room({BB}, kx, ky, jx, jy, px, py), +q: Room({BB}, kx, ky, jx, jy, qx, qy), +u: K.Off(gx, gy, px, py), +v: K.Off(gx, gy, qx, qy)) -> K.Port(l, d, r, t, px, py, qx, qy):
  +ig = {{room_in({BB}, kx, ky, jx, jy, gx, gy, g) : Yes(K.cell_in({BB}, gx, gy))}}
  +ip = {{room_in({BB}, kx, ky, jx, jy, px, py, p) : Yes(K.cell_in({BB}, px, py))}}
  +iq = {{room_in({BB}, kx, ky, jx, jy, qx, qy, q) : Yes(K.cell_in({BB}, qx, qy))}}
  K.port_go(l, d, r, t, px, py, qx, qy, ip, iq,
    shape(Nat.sub(r, l), Nat.sub(t, d), {sub('k')}, {sub('j')}, {sub('g')}, {sub('p')}, {sub('q')},
      {lts('x','k')},
      {lts('y','k')},
      {lts('x','j')},
      {lts('y','j')},
      touch_sub(l, d, r, t, kx, ky, jx, jy, k, j, n), small,
      opened(l, d, r, t, kx, ky, jx, jy, gx, gy, k, j, g), opened(l, d, r, t, kx, ky, jx, jy, px, py, k, j, p), opened(l, d, r, t, kx, ky, jx, jy, qx, qy, k, j, q),
      K.off_sub(l, d, r, t, gx, gy, px, py, ig, ip, u), K.off_sub(l, d, r, t, gx, gy, qx, qy, ig, iq, v)))
''')
GA=lambda x,y,f:f'Gate(b, kx, ky, jx, jy, gx, gy, {x}, {y}, {f})'
A8='b, kx, ky, jx, jy, gx, gy'
D8='+b: B.Bounds, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat'
KG=lambda k,x='x',y='y',f='f',b='b':f'K.Gate({b}, {k}x, {k}y, gx, gy, {x}, {y}, {f})'
def prt(x,y,f,p,q,g,a,c):
    return f'port(l, d, r, w, kx, ky, jx, jy, gx, gy, {x}, {y}, {p}, {q}, k, k1, j, j1, n0, small, n, gate_room({A8}, {x}, {y}, {f}, {a}), gate_room({A8}, {p}, {q}, {g}, {c}), gate_off({A8}, {x}, {y}, {f}, {a}), gate_off({A8}, {p}, {q}, {g}, {c}))'
emit(f'''
# ---- Together ----

# A port: in the box, on no mixer, not on the node, on the rim.
def Gate({D8}, +x: Nat, +y: Nat, +f: Game.Rot) -> Data:
  K.Both({KG('k')}, {KG('j')})

def gate_room({D8}, +x: Nat, +y: Nat, +f: Game.Rot, +z: {GA('x','y','f')}) -> Room(b, kx, ky, jx, jy, x, y):
  (K.gate_site(b, kx, ky, gx, gy, x, y, f, M.fst({KG('k')}, {KG('j')}, z)), K.gate_site(b, jx, jy, gx, gy, x, y, f, M.snd({KG('k')}, {KG('j')}, z)))

def gate_off({D8}, +x: Nat, +y: Nat, +f: Game.Rot, z: {GA('x','y','f')}) -> K.Off(gx, gy, x, y):
  K.gate_off(b, kx, ky, gx, gy, x, y, f, M.fst({KG('k')}, {KG('j')}, z))

def gate_out({D8}, +x: Nat, +y: Nat, +f: Game.Rot, z: {GA('x','y','f')}) -> Yes(B.looks_out(b, x, y, f)):
  K.gate_out(b, kx, ky, gx, gy, x, y, f, M.fst({KG('k')}, {KG('j')}, z))

# Three ports with different places or sides don't fit.
def no_three(b0: B.Bounds, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +p: Nat, +q: Nat, +g: Game.Rot, +u: Nat, +v: Nat, +h: Game.Rot,
  +k: Yes(K.cell_in(b0, kx, ky)), +k1: Yes(K.cell_in(b0, 1n+kx, 1n+ky)), +j: Yes(K.cell_in(b0, jx, jy)), +j1: Yes(K.cell_in(b0, 1n+jx, 1n+jy)), +n0: No(touch(kx, ky, jx, jy)), +small: Yes(Nat.is_lt(F.area_of(b0), 12n)), +n: Room(b0, kx, ky, jx, jy, gx, gy),
  +a: Gate(b0, kx, ky, jx, jy, gx, gy, x, y, f), +c: Gate(b0, kx, ky, jx, jy, gx, gy, p, q, g), +e: Gate(b0, kx, ky, jx, jy, gx, gy, u, v, h),
  t: K.Twins(x, y, f, p, q, g), t2: K.Twins(x, y, f, u, v, h), t3: K.Twins(p, q, g, u, v, h)) -> Empty:
  match b0:
    case B.Bounds{{+l, +d, +r, +w}}:
      +b = {{B.Bounds{{l, d, r, w}} : B.Bounds}}
      +z = {{{prt('x','y','f','p','q','g','a','c')} : K.Port(l, d, r, w, x, y, p, q)}}
      +z2 = {{{prt('x','y','f','u','v','h','a','e')} : K.Port(l, d, r, w, x, y, u, v)}}
      +X = {{Nat.is_le(r, 1n+x) && Nat.is_le(x, l) : Bool}}
      +Y = {{Nat.is_le(w, 1n+y) && Nat.is_le(y, d) : Bool}}
      +same = {{M.fst(K.Both({{x == p : Nat}}, {{y == q : Nat}}), K.Both(No(X), No(Y)), z) : K.Both({{x == p : Nat}}, {{y == q : Nat}})}}
      +same2 = {{M.fst(K.Both({{x == u : Nat}}, {{y == v : Nat}}), K.Both(No(X), No(Y)), z2) : K.Both({{x == u : Nat}}, {{y == v : Nat}})}}
      +xp = {{M.fst({{x == p : Nat}}, {{y == q : Nat}}, same) : {{x == p : Nat}}}}
      +yq = {{M.snd({{x == p : Nat}}, {{y == q : Nat}}, same) : {{y == q : Nat}}}}
      +xu = {{M.fst({{x == u : Nat}}, {{y == v : Nat}}, same2) : {{x == u : Nat}}}}
      +yv = {{M.snd({{x == u : Nat}}, {{y == v : Nat}}, same2) : {{y == v : Nat}}}}
      +ends = {{M.snd(K.Both({{x == p : Nat}}, {{y == q : Nat}}), K.Both(No(X), No(Y)), z) : K.Both(No(X), No(Y))}}
      +m1 = {{M.fst(No(X), No(Y), ends) : No(X)}}
      +m2 = {{M.snd(No(X), No(Y), ends) : No(Y)}}
      +o1 = {{gate_out({A8}, x, y, f, a) : Yes(B.looks_out(b, x, y, f))}}
      +o2 = {{(%Equal.sym(Nat, x, p, xp) : Yes(B.looks_out(b, _, y, g)); %Equal.sym(Nat, y, q, yq) : Yes(B.looks_out(b, p, _, g)); gate_out({A8}, p, q, g, c)) : Yes(B.looks_out(b, x, y, g))}}
      +o3 = {{(%Equal.sym(Nat, x, u, xu) : Yes(B.looks_out(b, _, y, h)); %Equal.sym(Nat, y, v, yv) : Yes(B.looks_out(b, u, _, h)); gate_out({A8}, u, v, h, e)) : Yes(B.looks_out(b, x, y, h))}}
      K.two_alike(K.across(f), K.across(g), K.across(h),
        s => t(xp, yq, K.one_side(f, g, l, d, r, w, x, y, m1, m2, o1, o2, s)),
        s => t2(xu, yv, K.one_side(f, h, l, d, r, w, x, y, m1, m2, o1, o3, s)),
        s => t3(Equal.trans(Nat, p, x, u, Equal.sym(Nat, x, p, xp), xu), Equal.trans(Nat, q, y, v, Equal.sym(Nat, y, q, yq), yv), K.one_side(g, h, l, d, r, w, x, y, m1, m2, o2, o3, s)))

# The two mixers, the node and the ports lie in the box of the print.
def corner(+ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +k: Yes(K.stands(ts, kx, ky))) -> Yes(K.cell_in(L.bounds(ts), kx, ky)):
  K.in_box(0n, ts, kx, ky, K.under(ts, kx, ky, kx, ky, k, K.both(M.inside(kx, kx, 2n), M.inside(ky, ky, 2n), K.first_in(kx), K.first_in(ky))))

def corner2(+ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +k: Yes(K.stands(ts, kx, ky))) -> Yes(K.cell_in(L.bounds(ts), 1n+kx, 1n+ky)):
  K.in_box(0n, ts, 1n+kx, 1n+ky, K.under(ts, kx, ky, 1n+kx, 1n+ky, k, K.both(M.inside(1n+kx, kx, 2n), M.inside(1n+ky, ky, 2n), K.corner_in(kx), K.corner_in(ky))))

def gate_at(+ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +h: Yes(G.apart(G.shift(ts))), +k: Yes(K.stands(ts, kx, ky)), +j: Yes(K.stands(ts, jx, jy)), +g: Yes(K.has(1n, ts, gx, gy)), +a: Yes(K.has(2n, ts, x, y)),
  +o: Yes(B.looks_out(L.bounds(ts), x, y, f))) -> Gate(L.bounds(ts), kx, ky, jx, jy, gx, gy, x, y, f):
  (K.gate_at(ts, kx, ky, gx, gy, x, y, f, h, k, g, a, o), K.gate_at(ts, jx, jy, gx, gy, x, y, f, h, j, g, a, o))
''')
des=lambda nm,x,y,f: f'''  (+{x}, {nm}1) = {nm}
  (+{y}, {nm}2) = {nm}1
  (+{f}, {nm}3) = {nm}2
'''
def src(nm,i,x,y,f,k):
    T1=f'Yes(K.here(ins, {i}n, {x}, {y}, {f}))'; T2=f'Yes(K.has(2n, ts, {x}, {y}))'; T3=f'Yes(B.looks_out(L.bounds(ts), {x}, {y}, {f}))'
    return f'''  +w{k} = {{{nm}3 : K.Both({T1}, K.Both({T2}, {T3}))}}
  +h{k} = {{M.fst({T1}, K.Both({T2}, {T3}), w{k}) : {T1}}}
  +v{k} = {{M.snd({T1}, K.Both({T2}, {T3}), w{k}) : K.Both({T2}, {T3})}}
  +c{k} = {{M.fst({T2}, {T3}, v{k}) : {T2}}}
  +l{k} = {{M.snd({T2}, {T3}, v{k}) : {T3}}}
'''
GT=lambda x,y,f,c,l:f'gate_at(ts, kx, ky, jx, jy, gx, gy, {x}, {y}, {f}, ap, k, j, g, {c}, {l})'
emit(f'''
def crowded(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +u: Nat, +v: Nat, +dir: Game.Rot, +r: +List<P.Outlet>, +grid: +List<Game.Link>, +gx: Nat, +gy: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +k: Yes(K.stands(ts, kx, ky)), +j: Yes(K.stands(ts, jx, jy)), +n0: No(touch(kx, ky, jx, jy)),
  lead: K.Source(ins, ts, L.bounds(ts), 0n), sand: K.Source(ins, ts, L.bounds(ts), 1n),
  +h: Yes(G.apart(K.plot(ts, ins, P.Outlet{{u, v, dir}} <> r, grid))), +g: Yes(K.has(1n, ts, gx, gy)), +o: Yes(K.has(2n, ts, u, v)), +lo: Yes(B.looks_out(L.bounds(ts), u, v, dir)), +small: Yes(Nat.is_lt(F.area_of(L.bounds(ts)), 12n))) -> Empty:
{des('lead','x','y','f')}{des('sand','p','q','e')}{src('lead',0,'x','y','f',1)}{src('sand',1,'p','q','e',2)}  +us = {{P.Outlet{{u, v, dir}} <> r : +List<P.Outlet>}}
  +n = {{G.tlen(G.shift(ts)) : Nat}}
  +ap = {{K.apart_print(ts, ins, us, grid, h) : Yes(G.apart(G.shift(ts)))}}
  no_three(L.bounds(ts), kx, ky, jx, jy, gx, gy, x, y, f, p, q, e, u, v, dir,
    corner(ts, kx, ky, k), corner2(ts, kx, ky, k), corner(ts, jx, jy, j), corner2(ts, jx, jy, j), n0,
    small, (K.site_at(1n, ts, kx, ky, gx, gy, ap, {{==}}, {{==}}, k, g), K.site_at(1n, ts, jx, jy, gx, gy, ap, {{==}}, {{==}}, j, g)),
    {GT('x','y','f','c1','l1')}, {GT('p','q','e','c2','l2')}, {GT('u','v','dir','o','lo')},
    a => b => m => K.no_twins(ins, us, G.shift(ts), grid, n, 0n, 1n, x, y, f, {{==}}, h1, K.here_as(ins, 1n, p, q, e, x, y, f, a, b, m, h2), h),
    a => b => m => K.no_loop(ins, r, G.shift(ts), grid, n, 0n, u, v, dir, K.here_as(ins, 0n, x, y, f, u, v, dir, Equal.sym(Nat, x, u, a), Equal.sym(Nat, y, v, b), Equal.sym(Game.Rot, f, dir, m), h1), h),
    a => b => m => K.no_loop(ins, r, G.shift(ts), grid, n, 1n, u, v, dir, K.here_as(ins, 1n, p, q, e, u, v, dir, Equal.sym(Nat, p, u, a), Equal.sym(Nat, q, v, b), Equal.sym(Game.Rot, e, dir, m), h2), h))

def Knot(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Yes(K.has(1n, ts, x, y))>>

def final(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, outs: +List<P.Outlet>, +grid: +List<Game.Link>, so: Yes(B.some_outlet(outs)), node: Knot(ts), two: Twain(ts),
  lead: K.Source(ins, ts, L.bounds(ts), 0n), sand: K.Source(ins, ts, L.bounds(ts), 1n), +ok: Yes(L.outlets_ok(outs, ts, L.bounds(ts))), +h: Yes(G.apart(K.plot(ts, ins, outs, grid))), small: Yes(Nat.is_lt(F.area_of(L.bounds(ts)), 12n))) -> Empty:
  match outs:
    case Nil{{}}:
      M.clash(so)
    case Con{{P.Outlet{{+u, +v, +dir}}, +r}}:
      (+gx, n1) = node
      (+gy, g) = n1
      (+kx, t1) = two
      (+ky, t2) = t1
      (pw, t3) = t2
      (+k, t4) = t3
      (+jx, t5) = t4
      (+jy, t6) = t5
      (+j, +n) = t6
      +b = {{L.bounds(ts) : B.Bounds}}
      +s = {{G.find(ts, 0n, u, v) : Maybe<&2, G.Spot>}}
      +z = {{K.out_port(s, b, u, v, dir, K.left(L.outlet_at(s, b, u, v, dir), L.outlets_ok(r, ts, b), ok)) : K.Both(Yes(K.spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)))}}
      crowded(ts, ins, u, v, dir, r, grid, gx, gy, kx, ky, jx, jy, k, j, n, lead, sand, h, g, K.found(2n, ts, 0n, u, v, M.fst(Yes(K.spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)), z)), M.snd(Yes(K.spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)), z), small)

def pair_power(+ts: +List<G.Tile>, p: Twain(ts)) -> Yes(L.needs_power(ts)):
  (x, p1) = p
  (y, p2) = p1
  (w, r) = p2
  w

def used(w: R.Rate, +h: Yes(Nat.is_lt(0n, R.num(w)))) -> Yes(Nat.is_lt(0n, R.num(L.times(R.Rate{{2n, 0n}}, w)))):
  match w:
    case R.Rate{{n, p}}:
      match n:
        case 0n:
          Empty.absurd(Yes(Nat.is_lt(0n, 0n)), M.clash(h))
        case 1n+m:
          {{==}}

def ended(b: Bool, +n: Nat, e: {{Nat.is_le(12n, n) == b : Bool}}, f: Yes(Nat.is_lt(n, 12n)) -> Empty) -> Yes(b):
  match b:
    case True{{}}:
      {{==}}
    case False{{}}:
      Empty.absurd(Yes(False{{}}), f(A.lt_of_le_false(12n, n, e)))

# EVERY PRINT WITH A BLAST MIXER AND A PYRATITE MIXER OF ITS OWN HAS 12 TILES OR MORE. d: a
# design that keeps the rules for one copy's share w and any budget bs, w not zero;
# both: it holds the two machines. How well it keeps up plays no part. Small and
# large nodes are allowed.
law twelve:
  for +d: G.Design
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Yes(Nat.is_lt(0n, R.num(w)))
  for +two: Yes(both_kinds(d))
  for +h: Yes(L.legal(d, L.Request{{Rs.blast_from_coal(), w, bs}}))
  Yes(Nat.is_le(12n, F.area_of(L.bounds(G.tiles_of(d)))))
''')
N='G.kinds_of(rec)'
def gd(i): return f'{{L.within(ins, {i}n, S.nth_rate(bs, {i}n)) && L.enough(ins, {i}n, L.use(q, {i}n)) : Bool}}'
emit(f'''
def twelve(d, w, bs, want, two, h):
  match d:
    case G.Design{{G.Layout{{+wide, +high, +ts}}, +ins, +outs, +grid}}:
      +d1 = {{G.Design{{G.Layout{{wide, high, ts}}, ins, outs, grid}} : G.Design}}
      +rec = {{Rs.blast_from_coal() : G.Recipe}}
      +q = {{L.Request{{Rs.blast_from_coal(), w, bs}} : L.Request}}
      +b = {{L.bounds(ts) : B.Bounds}}
      +front = {{K.left(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(6n, 0n, ins, q), h) : Yes(L.all_known(ts, rec) && G.placed(d1))}}
      +rest = {{K.right(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(6n, 0n, ins, q), h) : Yes(L.ports_ok(d1, q) && L.supplied_ok(6n, 0n, ins, q))}}
      +sup = {{K.right(L.ports_ok(d1, q), L.supplied_ok(6n, 0n, ins, q), rest) : Yes(L.supplied_ok(6n, 0n, ins, q))}}
      +G5 = {{P.distinct(grid) && L.all_nodes(grid, ts) : Bool}}
      +G4 = {{(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}}
      +G3 = {{L.outlets_ok(outs, ts, b) && G4 : Bool}}
      +G2 = {{L.inlets_ok(ins, rec, ts, b) && G3 : Bool}}
      +G1 = {{B.some_outlet(outs) && G2 : Bool}}
      +G0 = {{Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}}
      +p0 = {{K.right(B.box_ok(b), G0, K.left(L.ports_ok(d1, q), L.supplied_ok(6n, 0n, ins, q), rest)) : Yes(G0)}}
      +p1 = {{K.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}}
      +p2 = {{K.right(B.some_outlet(outs), G2, p1) : Yes(G2)}}
      +p3 = {{K.right(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(G3)}}
      +p4 = {{K.right(L.outlets_ok(outs, ts, b), G4, p3) : Yes(G4)}}
      +p5 = {{K.right(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4) : Yes(G5)}}
      +ok = {{K.left(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(L.inlets_ok(ins, rec, ts, b))}}
      +ap = {{K.right(G.all_modelled(ts), G.apart(G.places_of(G.site(d1))), K.right(L.all_known(ts, rec), G.placed(d1), front)) : Yes(G.apart(K.plot(ts, ins, outs, grid)))}}
      +pr = {{pair_in(ts, K.left(has_a(ts, blaster()), has_a(ts, igniter()), two), K.right(has_a(ts, blaster()), has_a(ts, igniter()), two), K.apart_print(ts, ins, outs, grid, ap)) : Twain(ts)}}
      +one = {gd(0)}
      +oth = {gd(1)}
      +s1 = {{K.right(one, oth && L.supplied_ok(4n, 2n, ins, q), sup) : Yes(oth && L.supplied_ok(4n, 2n, ins, q))}}
      ended(Nat.is_le(12n, F.area_of(b)), F.area_of(b), {{==}}, small =>
        final(ts, ins, outs, grid, K.left(B.some_outlet(outs), G2, p1),
          K.linked(grid, ts, K.granted(B.some_link(grid), L.needs_power(ts), pair_power(ts, pr), K.left(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4)), K.right(P.distinct(grid), L.all_nodes(grid, ts), p5)),
          pr, K.supply(ins, ts, q, 0n, ok, used(w, want), K.left(one, oth && L.supplied_ok(4n, 2n, ins, q), sup)), K.supply(ins, ts, q, 1n, ok, used(w, want), K.left(oth, L.supplied_ok(4n, 2n, ins, q), s1)),
          K.left(L.outlets_ok(outs, ts, b), G4, p3), ap, small))
''')
open(os.path.join(ROOT,'model/BlastChainSize.bend'),'w').write('\n'.join(out))
