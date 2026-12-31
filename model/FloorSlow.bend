import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorLead.bend as FD
import ./FloorMore.bend as F
import ./FloorMove.bend as V
import ./FloorPick.bend as K
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M

# TURNS OF A MACHINE THAT IS FAR FROM DONE, and of an unloader that may take from it.
# all: how many items it holds. A turn makes it at most one tick more, and only if it
# has what a craft needs.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- How many it holds ----

def all(held: +List<Nat>) -> Nat:
  match held:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(x, all(r))

def same_len(xs: +List<Nat>, ys: +List<Nat>) -> Bool:
  match xs ys:
    case Nil{} Nil{}:
      True{}
    case Con{x, r} Con{y, s}:
      same_len(r, s)
    case _ _:
      False{}

def all_covers(held: +List<Nat>, old: +List<Nat>, +y: Yes(F.covers(held, old))) -> Le(all(old), all(held)):
  match held old:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+z, +s}:
      Empty.absurd(Le(Nat.add(z, all(s)), 0n), M.clash(y))
    case Con{+x, +r} Nil{}:
      A.zero_le(Nat.add(x, all(r)))
    case Con{+x, +r} Con{+z, +s}:
      A.add_le_add(z, x, all(s), all(r), R.and_l(Nat.is_le(z, x), F.covers(r, s), y), all_covers(r, s, R.and_r(Nat.is_le(z, x), F.covers(r, s), y)))

def len_covers(held: +List<Nat>, old: +List<Nat>, ns: +List<Nat>, +y: Yes(F.covers(held, old)), +z: Yes(same_len(old, ns))) -> Yes(same_len(held, ns)):
  match held old ns:
    case Nil{} Nil{} ns:
      z
    case Nil{} Con{+b, +s} +ns:
      Empty.absurd(Yes(same_len(Nil{}, ns)), M.clash(y))
    case Con{+x, +r} Nil{} +ns:
      Empty.absurd(Yes(same_len(x <> r, ns)), M.clash(y))
    case Con{+x, +r} Con{+b, +s} Nil{}:
      z
    case Con{+x, +r} Con{+b, +s} Con{c, +q}:
      len_covers(r, s, q, R.and_r(Nat.is_le(b, x), F.covers(r, s), y), z)

def len_less(old: +List<Nat>, g: Nat, ns: +List<Nat>, z: Yes(same_len(old, ns))) -> Yes(same_len(G.less_at(old, g), ns)):
  match old g ns:
    case Nil{} g ns:
      z
    case Con{b, s} 0n Nil{}:
      z
    case Con{b, s} 0n Con{c, q}:
      z
    case Con{b, s} 1n+p Nil{}:
      z
    case Con{b, s} 1n+p Con{c, q}:
      len_less(s, p, q, z)

def sub_one(x: Nat) -> Le(x, 1n+Nat.sub(x, 1n)):
  match x:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, Nat.sub(p, 0n), p, F.sub_zero(p)) : Le(p, _)
      A.le_refl(p)

def all_less(held: +List<Nat>, g: Nat) -> Le(all(held), 1n+all(G.less_at(held, g))):
  match held g:
    case Nil{} g:
      {==}
    case Con{+x, +r} 0n:
      A.add_le_add_r(x, 1n+Nat.sub(x, 1n), all(r), sub_one(x))
    case Con{+x, +r} 1n+p:
      %A.add_succ(x, all(G.less_at(r, p))) : Le(Nat.add(x, all(r)), _)
      A.add_le_add_l(x, all(r), 1n+all(G.less_at(r, p)), all_less(r, p))

def all_needs(held: +List<Nat>, ns: +List<Nat>, +l: Yes(same_len(held, ns)), +y: Yes(G.affords(held, ns))) -> Le(all(ns), all(held)):
  match held ns:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+b, +s}:
      Empty.absurd(Le(Nat.add(b, all(s)), 0n), M.clash(l))
    case Con{+x, +r} Nil{}:
      A.zero_le(Nat.add(x, all(r)))
    case Con{+x, +r} Con{+b, +s}:
      A.add_le_add(b, x, all(s), all(r), R.and_l(Nat.is_le(b, x), G.affords(r, s), y), all_needs(r, s, l, R.and_r(Nat.is_le(b, x), G.affords(r, s), y)))

# ---- An unloader that found nothing: the machine is empty ----

# It tried item g, among n from i on.
def tried(n: Nat, +i: Nat, +kinds: Nat, +g: Nat) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n+m:
      Bool.or(Nat.is_eq(i, g), tried(m, G.wrapped(i, kinds), kinds, g))

# It tries every item below l.
def tries(l: Nat, +kinds: Nat, +last: Nat) -> Bool:
  match l:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(tried(kinds, G.wrapped(last, kinds), kinds, m), tries(m, kinds, last))

def lt_split(g: Nat, m: Nat, b: Yes(Nat.is_lt(g, 1n+m))) -> Yes(Bool.or(Nat.is_eq(g, m), Nat.is_lt(g, m))):
  match g m:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      {==}
    case 1n++p 0n:
      Empty.absurd(Yes(False{}), A.lt_not_le(p, 0n, b, A.zero_le(p)))
    case 1n+p 1n+q:
      lt_split(p, q, b)

def tries_at(l: Nat, +kinds: Nat, +last: Nat, +g: Nat, +b: Yes(Nat.is_lt(g, l)), +y: Yes(tries(l, kinds, last))) -> Yes(tried(kinds, G.wrapped(last, kinds), kinds, g)):
  match l:
    case 0n:
      Empty.absurd(Yes(tried(kinds, G.wrapped(last, kinds), kinds, g)), A.lt_not_le(g, 0n, b, A.zero_le(g)))
    case 1n++m:
      +a = {tried(kinds, G.wrapped(last, kinds), kinds, m) : Bool}
      T.either(Nat.is_eq(g, m), Nat.is_lt(g, m), Yes(tried(kinds, G.wrapped(last, kinds), kinds, g)), lt_split(g, m, b),
        e => (%Equal.sym(Nat, g, m, A.eq_of_is_eq(g, m, e)) : Yes(tried(kinds, G.wrapped(last, kinds), kinds, _)); R.and_l(a, tries(m, kinds, last), y)),
        c => tries_at(m, kinds, last, g, c, R.and_r(a, tries(m, kinds, last), y)))

def dry_at(n: Nat, +i: Nat, +kinds: Nat, +gr: G.Grain, +go: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +g: Nat, +t: Yes(tried(n, i, kinds, g)), +y: Yes(V.dry(n, i, kinds, gr, go, ps, parts, cells, me))) ->
    Yes(Bool.not(K.giver(gr, go, G.stats(ps, parts, cells, me, g, gr)))):
  match n:
    case 0n:
      Empty.absurd(Yes(Bool.not(K.giver(gr, go, G.stats(ps, parts, cells, me, g, gr)))), M.clash(t))
    case 1n++m:
      +a = {Bool.not(K.giver(gr, go, G.stats(ps, parts, cells, me, i, gr))) : Bool}
      +b = {V.dry(m, G.wrapped(i, kinds), kinds, gr, go, ps, parts, cells, me) : Bool}
      T.either(Nat.is_eq(i, g), tried(m, G.wrapped(i, kinds), kinds, g), Yes(Bool.not(K.giver(gr, go, G.stats(ps, parts, cells, me, g, gr)))), t,
        e => (%A.eq_of_is_eq(i, g, e) : Yes(Bool.not(K.giver(gr, go, G.stats(ps, parts, cells, me, _, gr)))); R.and_l(a, b, y)),
        c => dry_at(m, G.wrapped(i, kinds), kinds, gr, go, ps, parts, cells, me, g, c, R.and_r(a, b, y)))

# None of the items below l.
def nones(l: Nat, +held: +List<Nat>) -> Bool:
  match l:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(Nat.is_eq(G.nth0(held, m), 0n), nones(m, held))

def nones_tail(l: Nat, +x: Nat, +r: +List<Nat>, +y: Yes(nones(1n+l, x <> r))) -> Yes(Bool.and(Nat.is_eq(x, 0n), nones(l, r))):
  match l:
    case 0n:
      y
    case 1n++m:
      +a = {Nat.is_eq(G.nth0(r, m), 0n) : Bool}
      +h = {nones_tail(m, x, r, R.and_r(a, nones(1n+m, x <> r), y)) : Yes(Bool.and(Nat.is_eq(x, 0n), nones(m, r)))}
      R.and_i(Nat.is_eq(x, 0n), Bool.and(a, nones(m, r)), R.and_l(Nat.is_eq(x, 0n), nones(m, r), h), R.and_i(a, nones(m, r), R.and_l(a, nones(1n+m, x <> r), y), R.and_r(Nat.is_eq(x, 0n), nones(m, r), h)))

def pred(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+m:
      m

def nones_all(held: +List<Nat>, l: Nat, +e: {List.length(&2, Nat, held) == l : Nat}, +y: Yes(nones(l, held))) -> Yes(Nat.is_eq(all(held), 0n)):
  match held l:
    case Nil{} l:
      {==}
    case Con{+x, +r} 0n:
      Empty.absurd(Yes(Nat.is_eq(Nat.add(x, all(r)), 0n)), M.clash(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), 1n+List.length(&2, Nat, r), 0n, e)))
    case Con{+x, +r} 1n++m:
      +h = {nones_tail(m, x, r, y) : Yes(Bool.and(Nat.is_eq(x, 0n), nones(m, r)))}
      %Equal.sym(Nat, x, 0n, A.eq_of_is_eq(x, 0n, R.and_l(Nat.is_eq(x, 0n), nones(m, r), h))) : Yes(Nat.is_eq(Nat.add(_, all(r)), 0n))
      nones_all(r, m, Equal.cong(Nat, Nat, z => pred(z), 1n+List.length(&2, Nat, r), 1n+m, e), R.and_r(Nat.is_eq(x, 0n), nones(m, r), h))

# What a neighbour j holds is given; if nothing is, j holds nothing.
def is_none(b: Bool, +n: Nat, +e: {Nat.is_eq(n, 0n) == b : Bool}, f: Yes(Bool.not(b)) -> Empty) -> Yes(Nat.is_eq(n, 0n)):
  match b:
    case True{}:
      e
    case False{}:
      Empty.absurd(Yes(Nat.is_eq(n, 0n)), f({==}))

def not_both(b: Bool, x: Yes(b), y: Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      M.clash(y)
    case False{}:
      M.clash(x)

def none_at(+kinds: Nat, +last: Nat, +gr: G.Grain, +go: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +g: Nat, +j: Nat, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +powered: Bool, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>,
  +ep: {List.get(&2, G.Part, parts, j) == Some{G.Oven{powered, late, gain, full, near}} : Maybe<&2, G.Part>}, +ec: {List.get(&2, G.Cell, cells, j) == Some{G.Craft{m, held, p, turn}} : Maybe<&2, G.Cell>}, +l: Yes(K.listed(gr, go, ps, j)),
  +t: Yes(tried(kinds, G.wrapped(last, kinds), kinds, g)), +y: Yes(V.dries(kinds, last, gr, go, ps, parts, cells, me))) -> Yes(Nat.is_eq(G.nth0(held, g), 0n)):
  is_none(Nat.is_eq(G.nth0(held, g), 0n), G.nth0(held, g), {==}, h =>
    not_both(K.giver(gr, go, G.stats(ps, parts, cells, me, g, gr)),
      K.listed_gives(gr, go, ps, j, parts, cells, me, g, l, (%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, j), Some{G.Oven{powered, late, gain, full, near}}, ep) : Yes(G.gives_at(_, List.get(&2, G.Cell, cells, j), g));
        %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, j), Some{G.Craft{m, held, p, turn}}, ec) : Yes(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, _, g)); h)),
      dry_at(kinds, G.wrapped(last, kinds), kinds, gr, go, ps, parts, cells, me, g, t, y)))

def nones_dry(l: Nat, +kinds: Nat, +last: Nat, +gr: G.Grain, +go: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +j: Nat, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +powered: Bool, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>,
  +ep: {List.get(&2, G.Part, parts, j) == Some{G.Oven{powered, late, gain, full, near}} : Maybe<&2, G.Part>}, +ec: {List.get(&2, G.Cell, cells, j) == Some{G.Craft{m, held, p, turn}} : Maybe<&2, G.Cell>}, +li: Yes(K.listed(gr, go, ps, j)),
  +t: Yes(tries(l, kinds, last)), +y: Yes(V.dries(kinds, last, gr, go, ps, parts, cells, me))) -> Yes(nones(l, held)):
  match l:
    case 0n:
      {==}
    case 1n++k:
      +a = {tried(kinds, G.wrapped(last, kinds), kinds, k) : Bool}
      R.and_i(Nat.is_eq(G.nth0(held, k), 0n), nones(k, held), none_at(kinds, last, gr, go, ps, parts, cells, me, k, j, m, held, p, turn, powered, late, gain, full, near, ep, ec, li, R.and_l(a, tries(k, kinds, last), t), y),
        nones_dry(k, kinds, last, gr, go, ps, parts, cells, me, j, m, held, p, turn, powered, late, gain, full, near, ep, ec, li, R.and_r(a, tries(k, kinds, last), t), y))

def len_same(xs: +List<Nat>, ys: +List<Nat>, y: Yes(same_len(xs, ys))) -> {List.length(&2, Nat, xs) == List.length(&2, Nat, ys) : Nat}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+b, +s}:
      Empty.absurd({0n == 1n+List.length(&2, Nat, s) : Nat}, M.clash(y))
    case Con{+x, +r} Nil{}:
      Empty.absurd({1n+List.length(&2, Nat, r) == 0n : Nat}, M.clash(y))
    case Con{+x, +r} Con{+b, +s}:
      Equal.cong(Nat, Nat, z => 1n+z, List.length(&2, Nat, r), List.length(&2, Nat, s), len_same(r, s, y))

# ---- A turn of the machine itself ----

# The first ticks of its craft: none is the last.
def one_brisk(+q: U32, +a: U32, +full: U32, +whole: U32) -> Bool:
  Bool.and(Bool.and(U32.is_lt(q, full), U32.is_eq(M.lower(q, whole), q)), U32.is_eq(q, a))

def brisk(n: Nat, +full: U32, +whole: U32) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(one_brisk(FF.next(U32.from_nat(m)), U32.from_nat(1n+m), full, whole), brisk(m, full, whole))

def with_or(a: Bool, b: Bool, c: Bool, y: Yes(Bool.and(a, b))) -> Yes(Bool.and(a, Bool.or(b, c))):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(Yes(c), M.clash(y))
    case False{} b:
      Empty.absurd(Yes(False{}), M.clash(y))

def with_or2(a: Bool, b: Bool, c: Bool, y: Yes(Bool.and(a, c))) -> Yes(Bool.and(a, Bool.or(b, c))):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      y
    case False{} b:
      Empty.absurd(Yes(False{}), M.clash(y))

def brisk_at(n: Nat, +full: U32, +whole: U32, +p: U32, +h: Yes(FF.among(n, p)), +y: Yes(brisk(n, full, whole))) -> Yes(Bool.and(Bool.and(U32.is_lt(FF.next(p), full), U32.is_eq(M.lower(FF.next(p), whole), FF.next(p))), FF.among(1n+n, FF.next(p)))):
  match n:
    case 0n:
      Empty.absurd(Yes(Bool.and(Bool.and(U32.is_lt(FF.next(p), full), U32.is_eq(M.lower(FF.next(p), whole), FF.next(p))), FF.among(1n, FF.next(p)))), M.clash(h))
    case 1n++m:
      +a = {Bool.and(U32.is_lt(FF.next(p), full), U32.is_eq(M.lower(FF.next(p), whole), FF.next(p))) : Bool}
      +b = {U32.is_eq(FF.next(p), U32.from_nat(1n+m)) : Bool}
      +c = {FF.among(1n+m, FF.next(p)) : Bool}
      T.either(U32.is_eq(p, U32.from_nat(m)), FF.among(m, p), Yes(Bool.and(a, Bool.or(b, c))), h,
        e => with_or(a, b, c, (%Equal.sym(U32, p, U32.from_nat(m), M.u32_sound(p, U32.from_nat(m), e)) : Yes(one_brisk(FF.next(_), U32.from_nat(1n+m), full, whole)); R.and_l(one_brisk(FF.next(U32.from_nat(m)), U32.from_nat(1n+m), full, whole), brisk(m, full, whole), y))),
        z => with_or2(a, b, c, brisk_at(m, full, whole, p, z, R.and_r(one_brisk(FF.next(U32.from_nat(m)), U32.from_nat(1n+m), full, whole), brisk(m, full, whole), y))))

# Its progress after a turn.
def went(a: Bool, +p: U32) -> U32:
  match a:
    case True{}:
      FF.next(p)
    case False{}:
      p

def heat_slow(b: Bool, +e: Yes(b), +m: G.Maker, +held: +List<Nat>, +p: U32, +full: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +j: Nat, +near: +List<B.Way>, +w: G.Work, +l: {M.lower(FF.next(p), G.whole_of(m)) == FF.next(p) : U32}) ->
    {G.heat(b, m, held, FF.next(p), full, turn, parts, t, j, near, w) == G.Moved{G.Craft{m, held, FF.next(p), turn}, w} : G.Moved}:
  match b:
    case True{}:
      Equal.cong(U32, G.Moved, z => G.Moved{G.Craft{m, held, z, turn}, w}, M.lower(FF.next(p), G.whole_of(m)), FF.next(p), l)
    case False{}:
      Empty.absurd({G.heat(False{}, m, held, FF.next(p), full, turn, parts, t, j, near, w) == G.Moved{G.Craft{m, held, FF.next(p), turn}, w} : G.Moved}, M.clash(e))

def cook_slow(a: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +full: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +j: Nat, +near: +List<B.Way>, +w: G.Work, +f: Yes(U32.is_lt(FF.next(p), full)), +l: {M.lower(FF.next(p), G.whole_of(m)) == FF.next(p) : U32}) ->
    {G.cook(a, m, held, p, turn, 1, full, parts, t, j, near, w) == G.Moved{G.Craft{m, held, went(a, p), turn}, w} : G.Moved}:
  match a:
    case True{}:
      heat_slow(U32.is_lt(FF.next(p), full), f, m, held, p, full, turn, parts, t, j, near, w, l)
    case False{}:
      {==}

def no_need(n: Nat, +y: Yes(Nat.is_eq(n, 0n))) -> {G.needed(n) == False{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+q:
      Empty.absurd({G.needed(1n+q) == False{} : Bool}, M.clash(y))

def dump_none(n: Nat, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +j: Nat, +near: +List<B.Way>, +w: G.Work, +e: {G.needed(G.nth0(held, G.makes_of(m))) == False{} : Bool}) ->
    {G.dump_all(n, parts, t, j, near, G.Moved{G.Craft{m, held, p, turn}, w}) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}:
  match n:
    case 0n:
      {==}
    case 1n++k:
      %Equal.sym(Bool, G.needed(G.nth0(held, G.makes_of(m))), False{}, e) : {G.dump_all(k, parts, t, j, near, G.dump_if(_, m, held, p, turn, parts, t, j, near, w)) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}
      dump_none(k, m, held, p, turn, parts, t, j, near, w, e)

def dump_still(fire: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +j: Nat, +near: +List<B.Way>, +w: G.Work, +z: Yes(Nat.is_eq(G.nth0(held, G.makes_of(m)), 0n))) ->
    {G.dump(fire, parts, t, j, near, G.Moved{G.Craft{m, held, p, turn}, w}) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}:
  match fire:
    case True{}:
      dump_none(G.count_of(m), m, held, p, turn, parts, t, j, near, w, no_need(G.nth0(held, G.makes_of(m)), z))
    case False{}:
      {==}

# Whether it works this turn.
def works(+powered: Bool, +late: Bool, +t: B.Tick, +m: G.Maker, +held: +List<Nat>) -> Bool:
  Bool.and(Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))), G.affords(held, G.needs_of(m)))

def turn_slow(+powered: Bool, +late: Bool, +full: U32, +near: +List<B.Way>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +j: Nat, +w: G.Work,
  +f: Yes(U32.is_lt(FF.next(p), full)), +l: {M.lower(FF.next(p), G.whole_of(m)) == FF.next(p) : U32}, +z: Yes(Nat.is_eq(G.nth0(held, G.makes_of(m)), 0n))) ->
    {G.update(Some{G.Oven{powered, late, 1, full, near}}, G.Craft{m, held, p, turn}, parts, t, j, w) == G.Moved{G.Craft{m, held, went(works(powered, late, t, m, held), p), turn}, w} : G.Moved}:
  %Equal.sym(G.Moved, G.cook(works(powered, late, t, m, held), m, held, p, turn, 1, full, parts, t, j, near, w), G.Moved{G.Craft{m, held, went(works(powered, late, t, m, held), p), turn}, w}, cook_slow(works(powered, late, t, m, held), m, held, p, full, turn, parts, t, j, near, w, f, l)) :
    {G.dump(B.fire_of(t), parts, t, j, near, _) == G.Moved{G.Craft{m, held, went(works(powered, late, t, m, held), p), turn}, w} : G.Moved}
  dump_still(B.fire_of(t), m, held, went(works(powered, late, t, m, held), p), turn, parts, t, j, near, w, z)

# ---- An unloader that may take from it ----

def among_up(n: Nat, +a: Nat, +p: U32, y: Yes(FF.among(a, p))) -> Yes(FF.among(Nat.add(n, a), p)):
  match n:
    case 0n:
      y
    case 1n++q:
      T.or_r(U32.is_eq(p, U32.from_nat(Nat.add(q, a))), FF.among(Nat.add(q, a), p), among_up(q, a, p, y))

# With its timer at t it moves nothing in its next left visits.
def waits(left: Nat, +t: U32) -> Bool:
  match left:
    case 0n:
      FF.among(61n, t)
    case 1n:
      FF.among(49n, t)
    case 2n:
      FF.among(38n, t)
    case o:
      False{}

def implies(a: Bool, b: Bool) -> Bool:
  Bool.or(Bool.not(a), b)

# Its timer after a visit: it goes on, or was due and starts again.
def clock_one(under: Bool, +t: U32, +now: U32) -> Bool:
  match under:
    case True{}:
      Bool.and(FF.among(61n, now), implies(waits(2n, t), waits(1n, now)))
    case False{}:
      Bool.and(Bool.and(FF.among(61n, M.lower(now, 60)), FF.among(12n, (now - 60 : U32))), Bool.and(Bool.not(waits(1n, t)), Bool.not(waits(2n, t))))

def clocks(n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      +t = {U32.from_nat(m) : U32}
      Bool.and(clock_one(U32.is_lt((t + 11 : U32), 60), t, (t + 11 : U32)), clocks(m))

def clocks_right() -> {clocks(61n) == True{} : Bool}:
  {==}

def clock_at(n: Nat, +t: U32, h: Yes(FF.among(n, t)), +y: Yes(clocks(n))) -> Yes(clock_one(U32.is_lt((t + 11 : U32), 60), t, (t + 11 : U32))):
  match n:
    case 0n:
      Empty.absurd(Yes(clock_one(U32.is_lt((t + 11 : U32), 60), t, (t + 11 : U32))), M.clash(h))
    case 1n++m:
      +q = {U32.from_nat(m) : U32}
      +a = {clock_one(U32.is_lt((q + 11 : U32), 60), q, (q + 11 : U32)) : Bool}
      T.either(U32.is_eq(t, q), FF.among(m, t), Yes(clock_one(U32.is_lt((t + 11 : U32), 60), t, (t + 11 : U32))), h,
        e => (%Equal.sym(U32, t, q, M.u32_sound(t, q, e)) : Yes(clock_one(U32.is_lt((_ + 11 : U32), 60), _, (_ + 11 : U32))); R.and_l(a, clocks(m), y)),
        z => clock_at(m, t, z, R.and_r(a, clocks(m), y)))

# After a visit in which it was due its timer is a or b.
def timer_of(r: G.Moved, +a: U32, +b: U32) -> Bool:
  match r:
    case G.Moved{G.Lift{+t, last, ps}, w}:
      Bool.or(U32.is_eq(t, a), U32.is_eq(t, b))
    case G.Moved{c, w}:
      False{}

def first_timer(+a: U32, +b: U32) -> Yes(Bool.or(U32.is_eq(a, a), U32.is_eq(a, b))):
  T.or_l(U32.is_eq(a, a), U32.is_eq(a, b), M.u32_same(a))

def lifted_timer(got: Maybe<&2, G.Work>, +from: Nat, +to: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +w: G.Work) -> Yes(timer_of(G.lifted(got, from, to, item, ss, now, full, w), M.lower(now, full), (now - full : U32))):
  match got:
    case None{}:
      first_timer(M.lower(now, full), (now - full : U32))
    case Some{v}:
      T.or_r(U32.is_eq((now - full : U32), M.lower(now, full)), U32.is_eq((now - full : U32), (now - full : U32)), M.u32_same((now - full : U32)))

def moving_timer(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work) -> Yes(timer_of(G.moving(yes, to, dir, from, item, ss, now, full, parts, t, i, w), M.lower(now, full), (now - full : U32))):
  match yes:
    case True{}:
      lifted_timer(G.give(parts, t, Some{to}, dir, B.plain(i), item, w), from, to, item, ss, now, full, w)
    case False{}:
      first_timer(M.lower(now, full), (now - full : U32))

def move_timer(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work) -> Yes(timer_of(G.move(to, from, item, ss, now, full, parts, t, i, w), M.lower(now, full), (now - full : U32))):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_timer(Bool.or(Bool.not(Nat.is_eq(fl, tl)), Bool.not(ft)), tk, td, fk, item, ss, now, full, parts, t, i, w)
    case None{} from:
      first_timer(M.lower(now, full), (now - full : U32))
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} None{}:
      first_timer(M.lower(now, full), (now - full : U32))

def act_timer(c: Maybe<&2, G.Chosen>, +gr: G.Grain, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work) -> Yes(timer_of(G.act(c, gr, now, full, last, ps, parts, t, i, w), M.lower(now, full), (now - full : U32))):
  match c:
    case None{}:
      first_timer(M.lower(now, full), (now - full : U32))
    case Some{G.Chosen{+item, +ss}}:
      +so = {G.sort(G.full_of(gr), B.bump(ss), Nil{}) : +List<B.Stat>}
      move_timer(B.first_taker(so), B.last_giver(so), item, so, now, full, parts, t, i, w)

# What its visit leaves, with left more before the first unloader's: nothing went from
# the machine k and it still waits if it did, or it was due, took one, and waits now.
def robs(r: G.Moved, +k: F.Watch, +left: Nat, +t0: U32) -> Bool:
  match r:
    case G.Moved{G.Lift{+t, +g, ps}, +v}:
      Bool.and(FF.among(61n, t), Bool.or(Bool.and(F.line(v, k), implies(waits(1n+left, t0), waits(left, t))), Bool.and(F.line(v, F.less(k, g)), Bool.and(Bool.not(waits(1n+left, t0)), waits(left, t)))))
    case G.Moved{c, w}:
      False{}

def never(b: Bool, +c: Bool, y: Yes(Bool.not(b))) -> Yes(implies(b, c)):
  T.or_l(Bool.not(b), c, y)

# Not due for the first unloader's next turn, so not due now.
def wait_no(left: Nat, +t0: U32, +le: Yes(Nat.is_le(left, 1n)), +y: Yes(Bool.and(Bool.not(waits(1n, t0)), Bool.not(waits(2n, t0))))) -> Yes(Bool.not(waits(1n+left, t0))):
  match left:
    case 0n:
      R.and_l(Bool.not(waits(1n, t0)), Bool.not(waits(2n, t0)), y)
    case 1n:
      R.and_r(Bool.not(waits(1n, t0)), Bool.not(waits(2n, t0)), y)
    case 2n+q:
      Empty.absurd(Yes(Bool.not(waits(3n+q, t0))), M.clash(le))

def wait_new(left: Nat, +t: U32, +le: Yes(Nat.is_le(left, 1n)), +y: Yes(FF.among(12n, t))) -> Yes(waits(left, t)):
  match left:
    case 0n:
      among_up(49n, 12n, t, y)
    case 1n:
      among_up(37n, 12n, t, y)
    case 2n+q:
      Empty.absurd(Yes(waits(2n+q, t)), M.clash(le))

def due_robs(r: G.Moved, +k: F.Watch, +left: Nat, +le: Yes(Nat.is_le(left, 1n)), +t0: U32, +now: U32, +tm: Yes(timer_of(r, M.lower(now, 60), (now - 60 : U32))), +ok: Yes(F.okl(r, k, (now - 60 : U32))),
  +a1: Yes(FF.among(61n, M.lower(now, 60))), +a2: Yes(FF.among(12n, (now - 60 : U32))), +no: Yes(Bool.not(waits(1n+left, t0)))) -> Yes(robs(r, k, left, t0)):
  match r:
    case G.Moved{G.Lift{+t, +g, +ps}, +v}:
      +l1 = {F.line(v, k) : Bool}
      +l2 = {F.line(v, F.less(k, g)) : Bool}
      +e = {U32.is_eq(t, (now - 60 : U32)) : Bool}
      +x1 = {implies(waits(1n+left, t0), waits(left, t)) : Bool}
      +x2 = {Bool.and(Bool.not(waits(1n+left, t0)), waits(left, t)) : Bool}
      R.and_i(FF.among(61n, t), Bool.or(Bool.and(l1, x1), Bool.and(l2, x2)),
        T.either(U32.is_eq(t, M.lower(now, 60)), e, Yes(FF.among(61n, t)), tm, z => (%Equal.sym(U32, t, M.lower(now, 60), M.u32_sound(t, M.lower(now, 60), z)) : Yes(FF.among(61n, _)); a1),
          z => (%Equal.sym(U32, t, (now - 60 : U32), M.u32_sound(t, (now - 60 : U32), z)) : Yes(FF.among(61n, _)); among_up(49n, 12n, (now - 60 : U32), a2))),
        T.either(l1, Bool.and(e, l2), Yes(Bool.or(Bool.and(l1, x1), Bool.and(l2, x2))), ok,
          z => T.or_l(Bool.and(l1, x1), Bool.and(l2, x2), R.and_i(l1, x1, z, never(waits(1n+left, t0), waits(left, t), no))),
          +z => T.or_r(Bool.and(l1, x1), Bool.and(l2, x2), R.and_i(l2, x2, R.and_r(e, l2, z), R.and_i(Bool.not(waits(1n+left, t0)), waits(left, t), no,
            (%Equal.sym(U32, t, (now - 60 : U32), M.u32_sound(t, (now - 60 : U32), R.and_l(e, l2, z))) : Yes(waits(left, _)); wait_new(left, (now - 60 : U32), le, a2)))))))
    case G.Moved{G.Belt{+load, +low, +nap} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Craft{+mk, +hd, +pg, +tn} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Still{} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))

def imply(a: Bool, +b: Bool, f: Yes(a) -> Yes(b)) -> Yes(implies(a, b)):
  match a:
    case True{}:
      f({==})
    case False{}:
      {==}

def use(a: Bool, +b: Bool, y: Yes(implies(a, b)), z: Yes(a)) -> Yes(b):
  match a:
    case True{}:
      y
    case False{}:
      Empty.absurd(Yes(b), M.clash(z))

def on_waits(left: Nat, +t0: U32, +now: U32, +le: Yes(Nat.is_le(left, 1n)), +a: Yes(FF.among(61n, now)), +y: Yes(implies(waits(2n, t0), waits(1n, now)))) -> Yes(implies(waits(1n+left, t0), waits(left, now))):
  match left:
    case 0n:
      T.or_r(Bool.not(waits(1n, t0)), waits(0n, now), a)
    case 1n:
      y
    case 2n+q:
      Empty.absurd(Yes(implies(waits(3n+q, t0), waits(2n+q, now))), M.clash(le))

def less_waits(left: Nat, +t0: U32, +le: Yes(Nat.is_le(left, 1n)), y: Yes(waits(1n+left, t0))) -> Yes(waits(left, t0)):
  match left:
    case 0n:
      among_up(12n, 49n, t0, y)
    case 1n:
      among_up(11n, 38n, t0, y)
    case 2n+q:
      Empty.absurd(Yes(waits(2n+q, t0)), M.clash(le))

def still_robs(+t: U32, +g: Nat, +ps: +List<B.Partner>, +v: G.Work, +k: F.Watch, +left: Nat, +t0: U32, +a: Yes(FF.among(61n, t)), +y: F.Fit(v, k), +z: Yes(implies(waits(1n+left, t0), waits(left, t)))) -> Yes(robs(G.Moved{G.Lift{t, g, ps}, v}, k, left, t0)):
  +l1 = {F.line(v, k) : Bool}
  +l2 = {F.line(v, F.less(k, g)) : Bool}
  +x1 = {implies(waits(1n+left, t0), waits(left, t)) : Bool}
  +x2 = {Bool.and(Bool.not(waits(1n+left, t0)), waits(left, t)) : Bool}
  R.and_i(FF.among(61n, t), Bool.or(Bool.and(l1, x1), Bool.and(l2, x2)), a, T.or_l(Bool.and(l1, x1), Bool.and(l2, x2), R.and_i(l1, x1, y, z)))

def lift_robs(few: Bool, under: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +t0: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: F.Watch, +left: Nat, +le: Yes(Nat.is_le(left, 1n)),
  +a: Yes(FF.among(61n, t0)), +y: F.Fit(w, k), +c: Yes(clock_one(under, t0, (t0 + 11 : U32)))) -> Yes(robs(G.lifting(few, under, set, kinds, gr, t0, (t0 + 11 : U32), 60, last, ps, parts, t, i, w), k, left, t0)):
  match few under:
    case True{} under:
      +now = {(t0 + 11 : U32) : U32}
      still_robs(t0, last, ps, w, k, left, t0, a, y, imply(waits(1n+left, t0), waits(left, t0), z => less_waits(left, t0, le, z)))
    case False{} True{}:
      +now = {(t0 + 11 : U32) : U32}
      +b = {FF.among(61n, now) : Bool}
      +d = {implies(waits(2n, t0), waits(1n, now)) : Bool}
      still_robs(now, last, ps, w, k, left, t0, R.and_l(b, d, c), y, on_waits(left, t0, now, le, R.and_l(b, d, c), R.and_r(b, d, c)))
    case False{} False{}:
      +now = {(t0 + 11 : U32) : U32}
      +b1 = {FF.among(61n, M.lower(now, 60)) : Bool}
      +b2 = {FF.among(12n, (now - 60 : U32)) : Bool}
      +b3 = {Bool.and(Bool.not(waits(1n, t0)), Bool.not(waits(2n, t0))) : Bool}
      +c1 = {R.and_l(Bool.and(b1, b2), b3, c) : Yes(Bool.and(b1, b2))}
      due_robs(G.act(G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), gr, now, 60, last, ps, parts, t, i, w), k, left, le, t0, now,
        act_timer(G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), gr, now, 60, last, ps, parts, t, i, w), F.lifting_ok(False{}, set, kinds, gr, t0, now, 60, last, ps, parts, t, i, w, k, y),
        R.and_l(b1, b2, c1), R.and_r(b1, b2, c1), wait_no(left, t0, le, R.and_r(Bool.and(b1, b2), b3, c)))

# The visit of an unloader i of 11 items a second, up to the order.
def thief_turn(+set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +t0: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: F.Watch, +left: Nat, +le: Yes(Nat.is_le(left, 1n)), +a: Yes(FF.among(61n, t0)), +y: F.Fit(w, k)) ->
    Yes(robs(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, i, w), k, left, t0)):
  lift_robs(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((t0 + 11 : U32), 60), set, kinds, gr, t0, last, ps, parts, t, i, w, k, left, le, a, y, clock_at(61n, t0, a, clocks_right()))
