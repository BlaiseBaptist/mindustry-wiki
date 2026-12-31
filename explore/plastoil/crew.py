#!/usr/bin/env python3
"""crew.py: writes model/PlastOilCrew.bend and PlastOilBoth.bend from model/ChainLaw.bend (claude/bend2-chains2 35ea4c77):
its lemmas about work, once more for finished crafts, and what follows for a compressor and a press."""
import os
R=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'))+'/model/'
s=open(R+'ChainLaw.bend').read()
def cut(a,z): return s[s.index(a):s.index(z)]
body=cut('def one_turn(','def less_out(')+cut('def between_le(','# ---- In the long run')+cut('# n copies of a print that works at r','# ---- The start of a print')
body=body.replace('one_turn(','one_end(').replace('turns_le(','ends_le(').replace('between_le(','done_le(').replace('gained_le(','batches_le(').replace('keeps_crew(','keeps_givers(')
body=body.replace('L.worked(','Po.finished(').replace('L.between(','Po.done(').replace('L.work(','Po.crafts(')
body=body.replace('U32.is_eq(p2, L.paced(G.gain_of(m), G.whole_of(m), p))','U32.is_lt(p2, p)').replace('that works at r a tick','that finishes r crafts a tick')
for f in ('none_le','ones_and','marked_split','marked_tail','marked','less_out','margin','swap','left','right'):
    import re
    body=re.sub(r'(?<![\w.])'+f+r'\(','Ch.'+f+'(',body)
head='''import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./ChainCrew.bend as Crew
import ./ChainLaw.bend as Ch
import ./FloorNeed.bend as N
import ./GenBlocks.bend as G
import ./GenGifts.bend as Gf
import ./GenLaw.bend as L
import ./GenPour.bend as Po
import ./GenSprings.bend as Sp
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# ChainLaw.crews counts the machines that a request asks work of. Those that give a
# liquid to others (GenGifts) are asked for crafts instead. The same law for them, for
# any request of GenGifts:
#   givers   who serves the request has enough machines of every kind that gives.
# Written by explore/plastoil/crew.py from ChainLaw.bend (claude/bend2-chains2 35ea4c77).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

'''
tail='''# ---- The law ----

# For each kind that gives: the crafts that w of the goal a second takes are at most one
# a tick for each machine of this kind in n copies.
def Given(hs: +List<Gf.Gift>, +w: Rate.Rate, +n: Nat, +tiles: +List<G.Tile>) -> Data:
  match hs:
    case Nil{}:
      Unit
    case Con{Gf.Gift{liquid, +name, full, batch, +crafts}, rest}:
      M.Both(Yes(Nat.is_le(Rate.num(Rate.per_tick(L.times(crafts, w))), Nat.mul(Rate.den(Rate.per_tick(L.times(crafts, w))), Nat.mul(n, Ch.crew(tiles, name))))), Given(rest, w, n, tiles))

def givers_go(hs: +List<Gf.Gift>, +w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +r: G.Recipe, +d: G.Design, +l: B.Luck, +sl: Yes(N.all_slow(gs)),
  h: Gf.Gives(hs, w, n, gs, L.start(G.Job{r, d, M.Float{}, l}))) -> Given(hs, w, n, G.tiles_of(d)):
  match hs:
    case Nil{}:
      Unit{}
    case Con{Gf.Gift{liquid, +name, full, batch, +crafts}, +rest}:
      (one, more) = h
      +x = {L.start(G.Job{r, d, M.Float{}, l}) : G.Live}
      +q = {Rate.per_tick(L.times(crafts, w)) : Rate.Rate}
      ((%Ch.start_crew(r, d, M.Float{}, l, name) : Yes(Nat.is_le(Rate.num(q), Nat.mul(Rate.den(q), Nat.mul(n, _))));
        keeps_givers(x, q, n, gs, name, Ch.marks(Ch.cells_at(x)), sl, Ch.clean_self(Ch.cells_at(x)), one)), givers_go(rest, w, n, gs, r, d, l, sl, more))

# The crafts for the supply that the print names.
def named(+hs: +List<Gf.Gift>, +q: L.Request, +d: G.Design, +n: Nat, k: Gf.keeps_giving(hs, q, d, n)) -> Gf.Gives(hs, L.wanted_of(q), n, L.asked(d), L.start(G.Job{L.recipe_of(q), d, M.Float{}, Ch.luck()})):
  +e = {N.supplied_none(d) : {L.supplied(d, Nil{}) == d : G.Design}}
  +o = {N.offer_none(L.inlets(d), Nil{}, G.tiles_of(d), L.split(q, Nat.sub(n, 1n))) : M.Yes(L.offers(d, Nil{}, L.split(q, Nat.sub(n, 1n))))}
  %e : Gf.Gives(hs, L.wanted_of(q), n, L.asked(_), L.start(G.Job{L.recipe_of(q), _, M.Float{}, Ch.luck()}))
  k(Nil{}, Nil{}, o, o, N.suits_self(L.inlets(L.supplied(d, Nil{}))), Ch.luck())

# WHO SERVES A REQUEST HAS THE MACHINES THAT GIVE. d in n copies keeps the rules for q (le)
# and finishes the crafts (k), however it is built.
law givers:
  for +hs: +List<Gf.Gift>
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for +le: Yes(L.legal(d, L.split(q, Nat.sub(n, 1n))))
  for k: Gf.keeps_giving(hs, q, d, n)
  Given(hs, L.wanted_of(q), n, G.tiles_of(d))

def givers(hs, q, d, n, le, k):
  givers_go(hs, L.wanted_of(q), n, L.asked(d), L.recipe_of(q), d, Ch.luck(), N.asked_slow(d, N.legal_calm(d, L.split(q, Nat.sub(n, 1n)), le)), named(hs, q, d, n, k))
'''
open(R+'PlastOilCrew.bend','w').write(head+body+tail)

BL='Node Large Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void'.split()
def kind(word,num,has,other,pick):
    return f'''# {word}
def no_{word}(+m: G.Maker, +y: Yes(L.one_of(G.makers_of(rec()), m)), +n: No(L.same_maker(m, Z.{has}()))) -> {{M.ones(Nat.is_eq(G.name_of(m), {num}n)) == 0n : Nat}}:
  %Equal.sym(G.Maker, m, Z.{other}(), V.maker_sound(m, Z.{other}(), {pick}(L.same_maker(m, Z.compressor()), L.same_maker(m, Z.presser()), y, n))) : {{M.ones(Nat.is_eq(G.name_of(_), {num}n)) == 0n : Nat}}
  {{==}}

def block_{word}(b: G.Block, +y: Yes(L.known(b, rec())), +n: No(Z.is_of(b, Z.{has}()))) -> {{M.ones(Ch.is_name(b, {num}n)) == 0n : Nat}}:
  match b:
    case G.Factory{{+m}}:
      no_{word}(m, y, n)
'''+''.join(f'    case G.{b}{{}}:\n      {{==}}\n' for b in BL)+f'''
# Without a machine that is the {has} the crew of number {num} is empty.
def tiles_{word}(ts: +List<G.Tile>, +y: Yes(L.all_known(ts, rec())), +n: No(Z.has_a(ts, Z.{has}()))) -> {{Ch.crew(ts, {num}n) == 0n : Nat}}:
  match ts:
    case Nil{{}}:
      {{==}}
    case Con{{G.Tile{{+b, x, yy, rot, +set, to, links}}, +r}}:
      +a = {{L.known(b, rec()) : Bool}}
      +c = {{L.set_ok(set, rec()) : Bool}}
      %Equal.sym(Nat, M.ones(Ch.is_name(b, {num}n)), 0n, block_{word}(b, Ch.left(a, c, Ch.left(a && c, L.all_known(r, rec()), y)), or_no_l(Z.is_of(b, Z.{has}()), Z.has_a(r, Z.{has}()), n))) : {{Nat.add(_, Ch.crew(r, {num}n)) == 0n : Nat}}
      tiles_{word}(r, Ch.right(a && c, L.all_known(r, rec()), y), or_no_r(Z.is_of(b, Z.{has}()), Z.has_a(r, Z.{has}()), n))

'''
def asks(word,rate):
    return f'''def some_{word}(w: Rate.Rate, +p: U.positive(w)) -> Yes(Nat.is_lt(0n, Rate.num(Rate.per_tick(L.times({rate}, w))))):
  match w:
    case Rate.Rate{{n, q}}:
      match n:
        case 0n:
          Empty.absurd(Yes(Nat.is_lt(0n, 0n)), M.clash(p))
        case 1n+m:
          {{==}}

'''
both='''import Base
import ./Arith.bend as A
import ./ChainLaw.bend as Ch
import ./FloorFlood.bend as FL
import ./FloorSite.bend as V
import ./GenBlocks.bend as G
import ./GenGiftRecipes.bend as Rs
import ./GenGifts.bend as Gf
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PlastOilCrew.bend as Cr
import ./PlastOilSize.bend as Z
import ./Rate.bend as Rate

# A print that serves a request for plastanium from titanium and spore pods (GenGifts)
# has a compressor and a spore press (both): the request asks for work of the
# compressors (ChainLaw.crews) and for crafts of the presses (PlastOilCrew.givers).
# PlastOilBest makes the SIZE LIMIT OF 12 TILES of it. Written by explore/plastoil/crew.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def rec() -> G.Recipe:
  Rs.plastanium_from_spores()

def ask(+w: Rate.Rate, +bs: +List<Rate.Rate>) -> L.Request:
  L.Request{rec(), w, bs}

def other_kind(a: Bool, b: Bool, y: Yes(a || (b || False{})), n: No(a)) -> Yes(b):
  match a b:
    case True{} b:
      Empty.absurd(Yes(b), A.true_false(n))
    case False{} True{}:
      {==}
    case False{} False{}:
      y

def the_other(a: Bool, b: Bool, y: Yes(a || (b || False{})), n: No(b)) -> Yes(a):
  match a b:
    case True{} b:
      {==}
    case False{} True{}:
      Empty.absurd(Yes(False{}), A.true_false(n))
    case False{} False{}:
      y

def or_no_l(a: Bool, b: Bool, n: No(a || b)) -> No(a):
  match a:
    case True{}:
      n
    case False{}:
      {==}

def or_no_r(a: Bool, b: Bool, n: No(a || b)) -> No(b):
  match a:
    case True{}:
      Empty.absurd(No(b), A.true_false(n))
    case False{}:
      n

'''+kind('five',5,'compressor','presser','other_kind')+kind('fourteen',14,'presser','compressor','the_other')+asks('work','Rate.Rate{60n, 0n}')+asks('crafts','Rate.Rate{5n, 1n}')+'''def yes_or(b: Bool, e: No(b) -> Empty) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), e({==}))

def zero_right(+a: Nat, +b: Nat) -> {Nat.mul(a, Nat.mul(b, 0n)) == 0n : Nat}:
  %Equal.sym(Nat, Nat.mul(b, 0n), 0n, A.mul_zero(b)) : {Nat.mul(a, _) == 0n : Nat}
  A.mul_zero(a)

# An empty crew serves nothing.
def nobody(+a: Nat, +d: Nat, +n: Nat, +k: Nat, +p: Yes(Nat.is_lt(0n, a)), +e: {k == 0n : Nat}, y: Yes(Nat.is_le(a, Nat.mul(d, Nat.mul(n, k))))) -> Empty:
  A.lt_not_le(0n, a, p, (%zero_right(d, n) : Yes(Nat.is_le(a, _)); %e : Yes(Nat.is_le(a, Nat.mul(d, Nat.mul(n, _)))); y))

def known_all(+w: Rate.Rate, +bs: +List<Rate.Rate>, +d: G.Design, +n: Nat, +le: Yes(L.legal(d, L.split(ask(w, bs), Nat.sub(n, 1n))))) -> Yes(L.all_known(G.tiles_of(d), rec())):
  FL.known_of(L.split(ask(w, bs), Nat.sub(n, 1n)), d, le)

def has_compressor(+w: Rate.Rate, +d: G.Design, +n: Nat, +want: U.positive(w), +y: Yes(L.all_known(G.tiles_of(d), rec())), h: Ch.Crewed(G.toils_of(rec()), w, n, G.tiles_of(d))) -> Yes(Z.has_a(G.tiles_of(d), Z.compressor())):
  (+c, u) = h
  +q = {Rate.per_tick(L.times(Rate.Rate{60n, 0n}, w)) : Rate.Rate}
  yes_or(Z.has_a(G.tiles_of(d), Z.compressor()), no => nobody(Rate.num(q), Rate.den(q), n, Ch.crew(G.tiles_of(d), 5n), some_work(w, want), tiles_five(G.tiles_of(d), y, no), c))

def has_press(+w: Rate.Rate, +d: G.Design, +n: Nat, +want: U.positive(w), +y: Yes(L.all_known(G.tiles_of(d), rec())), h: Cr.Given(Rs.plastanium_from_spores_gifts(), w, n, G.tiles_of(d))) -> Yes(Z.has_a(G.tiles_of(d), Z.presser())):
  (+c, u) = h
  +q = {Rate.per_tick(L.times(Rate.Rate{5n, 1n}, w)) : Rate.Rate}
  yes_or(Z.has_a(G.tiles_of(d), Z.presser()), no => nobody(Rate.num(q), Rate.den(q), n, Ch.crew(G.tiles_of(d), 14n), some_crafts(w, want), tiles_fourteen(G.tiles_of(d), y, no), c))

# A PRINT THAT SERVES THE REQUEST HOLDS A COMPRESSOR AND A PRESS. w: any rate that is
# asked for, not zero; bs: what there is of each item a second.
law both:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +d: G.Design
  for +n: Nat
  for +want: U.positive(w)
  for +le: Yes(L.legal(d, L.split(ask(w, bs), Nat.sub(n, 1n))))
  for h: L.works(ask(w, bs), d, n)
  for g: Gf.keeps_giving(Rs.plastanium_from_spores_gifts(), ask(w, bs), d, n)
  Yes(Z.both_kinds(d))

def both(w, bs, d, n, want, le, h, g):
  M.joined(Z.has_a(G.tiles_of(d), Z.compressor()), Z.has_a(G.tiles_of(d), Z.presser()),
    has_compressor(w, d, n, want, known_all(w, bs, d, n, le), Ch.crews(ask(w, bs), d, n, h)),
    has_press(w, d, n, want, known_all(w, bs, d, n, le), Cr.givers(Rs.plastanium_from_spores_gifts(), ask(w, bs), d, n, le, g)))
'''
open(R+'PlastOilBoth.bend','w').write(both)
