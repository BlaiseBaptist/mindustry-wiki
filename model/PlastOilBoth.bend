import Base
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

# five
def no_five(+m: G.Maker, +y: Yes(L.one_of(G.makers_of(rec()), m)), +n: No(L.same_maker(m, Z.compressor()))) -> {M.ones(Nat.is_eq(G.name_of(m), 5n)) == 0n : Nat}:
  %Equal.sym(G.Maker, m, Z.presser(), V.maker_sound(m, Z.presser(), other_kind(L.same_maker(m, Z.compressor()), L.same_maker(m, Z.presser()), y, n))) : {M.ones(Nat.is_eq(G.name_of(_), 5n)) == 0n : Nat}
  {==}

def block_five(b: G.Block, +y: Yes(L.known(b, rec())), +n: No(Z.is_of(b, Z.compressor()))) -> {M.ones(Ch.is_name(b, 5n)) == 0n : Nat}:
  match b:
    case G.Factory{+m}:
      no_five(m, y, n)
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

# Without a machine that is the compressor the crew of number 5 is empty.
def tiles_five(ts: +List<G.Tile>, +y: Yes(L.all_known(ts, rec())), +n: No(Z.has_a(ts, Z.compressor()))) -> {Ch.crew(ts, 5n) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, x, yy, rot, +set, to, links}, +r}:
      +a = {L.known(b, rec()) : Bool}
      +c = {L.set_ok(set, rec()) : Bool}
      %Equal.sym(Nat, M.ones(Ch.is_name(b, 5n)), 0n, block_five(b, Ch.left(a, c, Ch.left(a && c, L.all_known(r, rec()), y)), or_no_l(Z.is_of(b, Z.compressor()), Z.has_a(r, Z.compressor()), n))) : {Nat.add(_, Ch.crew(r, 5n)) == 0n : Nat}
      tiles_five(r, Ch.right(a && c, L.all_known(r, rec()), y), or_no_r(Z.is_of(b, Z.compressor()), Z.has_a(r, Z.compressor()), n))

# fourteen
def no_fourteen(+m: G.Maker, +y: Yes(L.one_of(G.makers_of(rec()), m)), +n: No(L.same_maker(m, Z.presser()))) -> {M.ones(Nat.is_eq(G.name_of(m), 14n)) == 0n : Nat}:
  %Equal.sym(G.Maker, m, Z.compressor(), V.maker_sound(m, Z.compressor(), the_other(L.same_maker(m, Z.compressor()), L.same_maker(m, Z.presser()), y, n))) : {M.ones(Nat.is_eq(G.name_of(_), 14n)) == 0n : Nat}
  {==}

def block_fourteen(b: G.Block, +y: Yes(L.known(b, rec())), +n: No(Z.is_of(b, Z.presser()))) -> {M.ones(Ch.is_name(b, 14n)) == 0n : Nat}:
  match b:
    case G.Factory{+m}:
      no_fourteen(m, y, n)
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

# Without a machine that is the presser the crew of number 14 is empty.
def tiles_fourteen(ts: +List<G.Tile>, +y: Yes(L.all_known(ts, rec())), +n: No(Z.has_a(ts, Z.presser()))) -> {Ch.crew(ts, 14n) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, x, yy, rot, +set, to, links}, +r}:
      +a = {L.known(b, rec()) : Bool}
      +c = {L.set_ok(set, rec()) : Bool}
      %Equal.sym(Nat, M.ones(Ch.is_name(b, 14n)), 0n, block_fourteen(b, Ch.left(a, c, Ch.left(a && c, L.all_known(r, rec()), y)), or_no_l(Z.is_of(b, Z.presser()), Z.has_a(r, Z.presser()), n))) : {Nat.add(_, Ch.crew(r, 14n)) == 0n : Nat}
      tiles_fourteen(r, Ch.right(a && c, L.all_known(r, rec()), y), or_no_r(Z.is_of(b, Z.presser()), Z.has_a(r, Z.presser()), n))

def some_work(w: Rate.Rate, +p: U.positive(w)) -> Yes(Nat.is_lt(0n, Rate.num(Rate.per_tick(L.times(Rate.Rate{60n, 0n}, w))))):
  match w:
    case Rate.Rate{n, q}:
      match n:
        case 0n:
          Empty.absurd(Yes(Nat.is_lt(0n, 0n)), M.clash(p))
        case 1n+m:
          {==}

def some_crafts(w: Rate.Rate, +p: U.positive(w)) -> Yes(Nat.is_lt(0n, Rate.num(Rate.per_tick(L.times(Rate.Rate{5n, 1n}, w))))):
  match w:
    case Rate.Rate{n, q}:
      match n:
        case 0n:
          Empty.absurd(Yes(Nat.is_lt(0n, 0n)), M.clash(p))
        case 1n+m:
          {==}

def yes_or(b: Bool, e: No(b) -> Empty) -> Yes(b):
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
