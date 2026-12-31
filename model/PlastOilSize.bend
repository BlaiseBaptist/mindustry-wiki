import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenGiftRecipes.bend as Rs
import ./KilnSize.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# No print that makes plastanium from titanium and spore pods with a compressor and a
# spore press of its own has fewer than 12 tiles (twelve). This follows from the rules
# a print must keep (GenLaw.legal): it holds two machines (2x2 each), a power node and
# an inlet for titanium, one for spore pods and an outlet. Of the boxes under 12 tiles
# only 2x5 and 5x2 have room for two machines and a node; there one tile is left beside
# the node, with an outer side on at most one side across and one up or down, and what
# stands outside the three ports would overlap (KilnSize).
# Written by explore/plastoil/size.py from BlastChainSize.bend (claude/bend2-blast 54f41ad9).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# Two machines, at kx, ky and at jx, jy, stand over a common place.
def near(+a: Nat, +b: Nat) -> Bool:
  Nat.is_lt(a, Nat.add(b, 2n)) && Nat.is_lt(b, Nat.add(a, 2n))

def touch(+kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat) -> Bool:
  near(kx, jx) && near(ky, jy)

# ---- The two machines of a print ----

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

def compressor() -> G.Maker:
  Rs.plastanium_compressor_in_plastanium_from_spores()

def presser() -> G.Maker:
  Rs.spore_press_in_plastanium_from_spores()

# The print has a compressor and a spore press.
def both_kinds(+d: G.Design) -> Bool:
  has_a(G.tiles_of(d), compressor()) && has_a(G.tiles_of(d), presser())

def Machine(+k: G.Maker) -> Data:
  K.Both({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k)))

def machine_pick(a: Bool, +n: Nat, c: Bool, d: Bool, e: Bool, h: Yes(a && (Nat.is_eq(n, 2n) && (c && (Bool.not(Bool.xor(d, True{})) && e))))) -> K.Both({n == 2n : Nat}, Yes(d)):
  match a c d:
    case True{} True{} True{}:
      (A.eq_of_is_eq(n, 2n, K.left(Nat.is_eq(n, 2n), e, h)), {==})
    case True{} True{} False{}:
      Empty.absurd(K.Both({n == 2n : Nat}, Yes(False{})), M.clash(K.right(Nat.is_eq(n, 2n), False{}, h)))
    case True{} False{} d:
      Empty.absurd(K.Both({n == 2n : Nat}, Yes(d)), M.clash(K.right(Nat.is_eq(n, 2n), False{}, h)))
    case False{} c d:
      Empty.absurd(K.Both({n == 2n : Nat}, Yes(d)), M.clash(h))

def comp_is(k: G.Maker, h: Yes(L.same_maker(k, compressor()))) -> Machine(k):
  match k:
    case G.Maker{a0, +a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      machine_pick(Nat.is_eq(a0, 5n), a1, Nat.is_eq(a2, 335n), a3, Nat.is_eq(a4, 60n) && (U32.is_eq(a5, 8947849) && (U32.is_eq(a6, 536870912) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [2n, 0n, 0n, 0n]) && (Nat.is_eq(a10, 1n) && Nat.is_eq(a11, 1n))))))), h)

def oil_is(k: G.Maker, h: Yes(L.same_maker(k, presser()))) -> Machine(k):
  match k:
    case G.Maker{a0, +a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      machine_pick(Nat.is_eq(a0, 14n), a1, Nat.is_eq(a2, 65n), a3, Nat.is_eq(a4, 20n) && (U32.is_eq(a5, 26843546) && (U32.is_eq(a6, 536870912) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [0n, 0n, 1n, 0n]) && (Nat.is_eq(a10, 3n) && Nat.is_eq(a11, 0n))))))), h)

# A machine of the kind m stands somewhere in the list, clear of the tile t.
def Stand(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => K.Both(Yes(L.needs_power(ts)), Yes(K.stands(ts, x, y)))>>

def Beside(+ts: +List<G.Tile>, +kx: Nat, +ky: Nat) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => K.Both(Yes(K.stands(ts, x, y)), No(touch(kx, ky, x, y)))>>

def Twain(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => K.Both(Yes(L.needs_power(ts)), K.Both(Yes(K.stands(ts, x, y)), Beside(ts, x, y)))>>

def stands_first(+k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, z: Machine(k)) ->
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

# A compressor in the rest of the list, which is clear of the machine k at kx, ky.
def comp_beside_go(b: Bool, +m: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, +k: G.Maker, +kx: Nat, +ky: Nat, +zk: Machine(k),
  +e: {L.same_maker(m, compressor()) == b : Bool}, h: Yes(b || has_a(r, compressor())), +c: Yes(Bool.not((Nat.is_lt(kx, Nat.add(x, G.maker_size(m))) && Nat.is_lt(x, Nat.add(kx, G.maker_size(k)))) && (Nat.is_lt(ky, Nat.add(y, G.maker_size(m))) && Nat.is_lt(y, Nat.add(ky, G.maker_size(k)))))),
  f: Yes(has_a(r, compressor())) -> Beside(r, kx, ky)) -> Beside(G.Tile{G.Factory{m}, x, y, rot, item, to, links} <> r, kx, ky):
  match b:
    case True{}:
      +zm = {comp_is(m, e) : Machine(m)}
      +t = {G.Tile{G.Factory{m}, x, y, rot, item, to, links} : G.Tile}
      (x, (y, (M.snd(Yes(L.needs_power(t <> r)), Yes(K.stands(t <> r, x, y)), stands_first(m, x, y, rot, item, to, links, r, zm)),
        no_touch(kx, ky, x, y, G.maker_size(k), G.maker_size(m), M.fst({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k)), zk), M.fst({G.maker_size(m) == 2n : Nat}, Yes(G.power_of(m)), zm), c))))
    case False{}:
      beside_later(G.Tile{G.Factory{m}, x, y, rot, item, to, links}, r, kx, ky, f(h))

def comp_beside(ts: +List<G.Tile>, +k: G.Maker, +kx: Nat, +ky: Nat, +rt: Game.Rot, +i2: Maybe<&2, Nat>, +t2: Maybe<&2, Game.Link>, +l2: +List<Game.Link>, +zk: Machine(k), +h: Yes(has_a(ts, compressor())),
  +c: Yes(G.clear_of(G.shift(ts), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}))) -> Beside(ts, kx, ky):
  match ts:
    case Nil{}:
      Empty.absurd(Beside(Nil{}, kx, ky), M.clash(h))
    case Con{G.Tile{G.Factory{+m}, +x, +y, +rot, +item, +to, +links}, +r}:
      +me = {G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2} : G.Tile}
      +ov = {Bool.not(G.overlap(me, G.Tile{G.Factory{m}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})) : Bool}
      comp_beside_go(L.same_maker(m, compressor()), m, x, y, rot, item, to, links, r, k, kx, ky, zk, {==}, h, K.left(ov, G.clear_of(G.shift(r), me), c),
        u => comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, u, K.right(ov, G.clear_of(G.shift(r), me), c)))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Node{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Node{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Large{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Large{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Conveyor{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Titanium{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Armored{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Armored{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Plastanium{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Junction{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Junction{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Bridge{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Phase{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Phase{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Sorter{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Inverted{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Router{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Router{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Distributor{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Overflow{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Underflow{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Unloader{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Driver{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Driver{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Void{}, x, y, rot, item, to, links}, r, kx, ky, comp_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Void{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))

# A press in the rest of the list, which is clear of the machine k at kx, ky.
def oil_beside_go(b: Bool, +m: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, +k: G.Maker, +kx: Nat, +ky: Nat, +zk: Machine(k),
  +e: {L.same_maker(m, presser()) == b : Bool}, h: Yes(b || has_a(r, presser())), +c: Yes(Bool.not((Nat.is_lt(kx, Nat.add(x, G.maker_size(m))) && Nat.is_lt(x, Nat.add(kx, G.maker_size(k)))) && (Nat.is_lt(ky, Nat.add(y, G.maker_size(m))) && Nat.is_lt(y, Nat.add(ky, G.maker_size(k)))))),
  f: Yes(has_a(r, presser())) -> Beside(r, kx, ky)) -> Beside(G.Tile{G.Factory{m}, x, y, rot, item, to, links} <> r, kx, ky):
  match b:
    case True{}:
      +zm = {oil_is(m, e) : Machine(m)}
      +t = {G.Tile{G.Factory{m}, x, y, rot, item, to, links} : G.Tile}
      (x, (y, (M.snd(Yes(L.needs_power(t <> r)), Yes(K.stands(t <> r, x, y)), stands_first(m, x, y, rot, item, to, links, r, zm)),
        no_touch(kx, ky, x, y, G.maker_size(k), G.maker_size(m), M.fst({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k)), zk), M.fst({G.maker_size(m) == 2n : Nat}, Yes(G.power_of(m)), zm), c))))
    case False{}:
      beside_later(G.Tile{G.Factory{m}, x, y, rot, item, to, links}, r, kx, ky, f(h))

def oil_beside(ts: +List<G.Tile>, +k: G.Maker, +kx: Nat, +ky: Nat, +rt: Game.Rot, +i2: Maybe<&2, Nat>, +t2: Maybe<&2, Game.Link>, +l2: +List<Game.Link>, +zk: Machine(k), +h: Yes(has_a(ts, presser())),
  +c: Yes(G.clear_of(G.shift(ts), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}))) -> Beside(ts, kx, ky):
  match ts:
    case Nil{}:
      Empty.absurd(Beside(Nil{}, kx, ky), M.clash(h))
    case Con{G.Tile{G.Factory{+m}, +x, +y, +rot, +item, +to, +links}, +r}:
      +me = {G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2} : G.Tile}
      +ov = {Bool.not(G.overlap(me, G.Tile{G.Factory{m}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})) : Bool}
      oil_beside_go(L.same_maker(m, presser()), m, x, y, rot, item, to, links, r, k, kx, ky, zk, {==}, h, K.left(ov, G.clear_of(G.shift(r), me), c),
        u => oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, u, K.right(ov, G.clear_of(G.shift(r), me), c)))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Node{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Node{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Large{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Large{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Conveyor{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Titanium{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Armored{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Armored{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Plastanium{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Junction{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Junction{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Bridge{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Phase{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Phase{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Sorter{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Inverted{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Router{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Router{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Distributor{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Overflow{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Underflow{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Unloader{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Driver{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Driver{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      beside_later(G.Tile{G.Void{}, x, y, rot, item, to, links}, r, kx, ky, oil_beside(r, k, kx, ky, rt, i2, t2, l2, zk, h, K.right(Bool.not(G.overlap(G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}, G.Tile{G.Void{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+kx, 4n+ky, rt, i2, t2, l2}), c)))

def first_two(+k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, +z: Machine(k), o: Beside(r, x, y)) -> Twain(G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r):
  +t = {G.Tile{G.Factory{k}, x, y, rot, item, to, links} : G.Tile}
  +f = {stands_first(k, x, y, rot, item, to, links, r, z) : K.Both(Yes(L.needs_power(t <> r)), Yes(K.stands(t <> r, x, y)))}
  (x, (y, (M.fst(Yes(L.needs_power(t <> r)), Yes(K.stands(t <> r, x, y)), f), (M.snd(Yes(L.needs_power(t <> r)), Yes(K.stands(t <> r, x, y)), f), beside_later(t, r, x, y, o)))))

# What same_maker asks besides the first number.
def tail_of(a1: Nat, a2: Nat, a3: Bool, a4: Nat, a5: U32, a6: U32, a7: Nat, a8: Nat, a9: +List<Nat>, a10: Nat, a11: Nat, m: G.Maker) -> Bool:
  match m:
    case G.Maker{b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11}:
      Nat.is_eq(a1, b1) && (Nat.is_eq(a2, b2) && (Bool.not(Bool.xor(a3, b3)) && (Nat.is_eq(a4, b4) && (U32.is_eq(a5, b5) && (U32.is_eq(a6, b6) && (Nat.is_eq(a7, b7) && (Nat.is_eq(a8, b8) && (L.same_nats(a9, b9) && (Nat.is_eq(a10, b10) && Nat.is_eq(a11, b11))))))))))

def first_yes(a: Bool, -b: Bool, h: Yes(a && b)) -> Yes(a):
  K.left(a, b, h)

# No machine is of both kinds.
def five_fourteen(+n: Nat, +a: {n == 5n : Nat}, +b: {n == 14n : Nat}) -> Empty:
  +c = {(%b : {_ == 5n : Nat}; a) : {14n == 5n : Nat}}
  A.true_false((%Equal.sym(Nat, 14n, 5n, c) : {Nat.is_eq(14n, _) == False{} : Bool}; {==}))

def one_kind(k: G.Maker, +a: Yes(L.same_maker(k, compressor())), +b: Yes(L.same_maker(k, presser()))) -> Empty:
  match k:
    case G.Maker{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8, +a9, +a10, +a11}:
      five_fourteen(a0, A.eq_of_is_eq(a0, 5n, first_yes(Nat.is_eq(a0, 5n), tail_of(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, compressor()), a)),
        A.eq_of_is_eq(a0, 14n, first_yes(Nat.is_eq(a0, 14n), tail_of(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, presser()), b)))

# The first machine of the two and the other one after it.
def pair_go(a: Bool, b: Bool, +k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>,
  +ea: {L.same_maker(k, compressor()) == a : Bool}, +eb: {L.same_maker(k, presser()) == b : Bool}, +h: Yes(a || has_a(r, compressor())), +g: Yes(b || has_a(r, presser())),
  +c: Yes(G.clear_of(G.shift(r), G.Tile{G.Factory{k}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)})), f: Yes(has_a(r, compressor())) -> Yes(has_a(r, presser())) -> Twain(r)) -> Twain(G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r):
  match a b:
    case False{} False{}:
      pair_later(G.Tile{G.Factory{k}, x, y, rot, item, to, links}, r, f(h, g))
    case True{} False{}:
      first_two(k, x, y, rot, item, to, links, r, comp_is(k, ea), oil_beside(r, k, x, y, rot, item, B.shift_to(to), B.shift_links(links), comp_is(k, ea), g, c))
    case False{} True{}:
      first_two(k, x, y, rot, item, to, links, r, oil_is(k, eb), comp_beside(r, k, x, y, rot, item, B.shift_to(to), B.shift_links(links), oil_is(k, eb), h, c))
    case True{} True{}:
      Empty.absurd(Twain(G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r), one_kind(k, ea, eb))

def pair_in(ts: +List<G.Tile>, +h: Yes(has_a(ts, compressor())), +g: Yes(has_a(ts, presser())), +c: Yes(G.apart(G.shift(ts)))) -> Twain(ts):
  match ts:
    case Nil{}:
      Empty.absurd(Twain(Nil{}), M.clash(h))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      +t = {G.Tile{G.Factory{k}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)} : G.Tile}
      pair_go(L.same_maker(k, compressor()), L.same_maker(k, presser()), k, x, y, rot, item, to, links, r, {==}, {==}, h, g, K.left(G.clear_of(G.shift(r), t), G.apart(G.shift(r)), c),
        u => v => pair_in(r, u, v, K.right(G.clear_of(G.shift(r), t), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Node{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Node{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Large{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Large{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Conveyor{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Titanium{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Armored{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Armored{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Plastanium{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Junction{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Junction{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Bridge{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Phase{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Phase{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Sorter{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Inverted{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Router{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Router{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Distributor{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Overflow{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Underflow{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Unloader{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Driver{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Driver{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      pair_later(G.Tile{G.Void{}, x, y, rot, item, to, links}, r, pair_in(r, h, g, K.right(G.clear_of(G.shift(r), G.Tile{G.Void{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), c)))

# ---- The one free place ----

def free(+x: Nat, +y: Nat, +kx: Nat, +ky: Nat) -> Data:
  No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n))

# Two machines have no room in 3x3.
def tight(kx: Nat, ky: Nat, jx: Nat, jy: Nat, a: Yes(Nat.is_lt(1n+kx, 3n)), b: Yes(Nat.is_lt(1n+ky, 3n)), c: Yes(Nat.is_lt(1n+jx, 3n)), d: Yes(Nat.is_lt(1n+jy, 3n)), n: No(touch(kx, ky, jx, jy))) -> Empty:
  match kx ky jx jy:
    case 0n 0n 0n 0n:
      A.true_false(n)
    case 0n 0n 0n 1n:
      A.true_false(n)
    case 0n 0n 0n 2n++z:
      A.not_lt_zero(z, d)
    case 0n 0n 1n 0n:
      A.true_false(n)
    case 0n 0n 1n 1n:
      A.true_false(n)
    case 0n 0n 1n 2n++z:
      A.not_lt_zero(z, d)
    case 0n 0n 2n++z jy:
      A.not_lt_zero(z, c)
    case 0n 1n 0n 0n:
      A.true_false(n)
    case 0n 1n 0n 1n:
      A.true_false(n)
    case 0n 1n 0n 2n++z:
      A.not_lt_zero(z, d)
    case 0n 1n 1n 0n:
      A.true_false(n)
    case 0n 1n 1n 1n:
      A.true_false(n)
    case 0n 1n 1n 2n++z:
      A.not_lt_zero(z, d)
    case 0n 1n 2n++z jy:
      A.not_lt_zero(z, c)
    case 0n 2n++z jx jy:
      A.not_lt_zero(z, b)
    case 1n 0n 0n 0n:
      A.true_false(n)
    case 1n 0n 0n 1n:
      A.true_false(n)
    case 1n 0n 0n 2n++z:
      A.not_lt_zero(z, d)
    case 1n 0n 1n 0n:
      A.true_false(n)
    case 1n 0n 1n 1n:
      A.true_false(n)
    case 1n 0n 1n 2n++z:
      A.not_lt_zero(z, d)
    case 1n 0n 2n++z jy:
      A.not_lt_zero(z, c)
    case 1n 1n 0n 0n:
      A.true_false(n)
    case 1n 1n 0n 1n:
      A.true_false(n)
    case 1n 1n 0n 2n++z:
      A.not_lt_zero(z, d)
    case 1n 1n 1n 0n:
      A.true_false(n)
    case 1n 1n 1n 1n:
      A.true_false(n)
    case 1n 1n 1n 2n++z:
      A.not_lt_zero(z, d)
    case 1n 1n 2n++z jy:
      A.not_lt_zero(z, c)
    case 1n 2n++z jx jy:
      A.not_lt_zero(z, b)
    case 2n++z ky jx jy:
      A.not_lt_zero(z, a)

def low(k: Nat, h: Yes(Nat.is_lt(1n+k, 2n))) -> {k == 0n : Nat}:
  match k:
    case 0n:
      {==}
    case 1n++z:
      Empty.absurd({1n+z == 0n : Nat}, A.not_lt_zero(z, h))

# In 4x2 two machines leave no place.
def full(kx: Nat, jx: Nat, x: Nat, y: Nat, a: Yes(Nat.is_lt(1n+kx, 4n)), c: Yes(Nat.is_lt(1n+jx, 4n)), i: Yes(Nat.is_lt(x, 4n)), j: Yes(Nat.is_lt(y, 2n)), n: No(touch(kx, 0n, jx, 0n)), p: free(x, y, kx, 0n), q: free(x, y, jx, 0n)) -> Empty:
  match kx jx x y:
    case 0n 0n x y:
      A.true_false(n)
    case 0n 1n x y:
      A.true_false(n)
    case 0n 2n 0n 0n:
      A.true_false(p)
    case 0n 2n 0n 1n:
      A.true_false(p)
    case 0n 2n 0n 2n++z:
      A.not_lt_zero(z, j)
    case 0n 2n 1n 0n:
      A.true_false(p)
    case 0n 2n 1n 1n:
      A.true_false(p)
    case 0n 2n 1n 2n++z:
      A.not_lt_zero(z, j)
    case 0n 2n 2n 0n:
      A.true_false(q)
    case 0n 2n 2n 1n:
      A.true_false(q)
    case 0n 2n 2n 2n++z:
      A.not_lt_zero(z, j)
    case 0n 2n 3n 0n:
      A.true_false(q)
    case 0n 2n 3n 1n:
      A.true_false(q)
    case 0n 2n 3n 2n++z:
      A.not_lt_zero(z, j)
    case 0n 2n 4n++z y:
      A.not_lt_zero(z, i)
    case 0n 3n++z x y:
      A.not_lt_zero(z, c)
    case 1n 0n x y:
      A.true_false(n)
    case 1n 1n x y:
      A.true_false(n)
    case 1n 2n x y:
      A.true_false(n)
    case 1n 3n++z x y:
      A.not_lt_zero(z, c)
    case 2n 0n 0n 0n:
      A.true_false(q)
    case 2n 0n 0n 1n:
      A.true_false(q)
    case 2n 0n 0n 2n++z:
      A.not_lt_zero(z, j)
    case 2n 0n 1n 0n:
      A.true_false(q)
    case 2n 0n 1n 1n:
      A.true_false(q)
    case 2n 0n 1n 2n++z:
      A.not_lt_zero(z, j)
    case 2n 0n 2n 0n:
      A.true_false(p)
    case 2n 0n 2n 1n:
      A.true_false(p)
    case 2n 0n 2n 2n++z:
      A.not_lt_zero(z, j)
    case 2n 0n 3n 0n:
      A.true_false(p)
    case 2n 0n 3n 1n:
      A.true_false(p)
    case 2n 0n 3n 2n++z:
      A.not_lt_zero(z, j)
    case 2n 0n 4n++z y:
      A.not_lt_zero(z, i)
    case 2n 1n x y:
      A.true_false(n)
    case 2n 2n x y:
      A.true_false(n)
    case 2n 3n++z x y:
      A.not_lt_zero(z, c)
    case 3n++z jx x y:
      A.not_lt_zero(z, a)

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

def spare_at(kx: Nat, jx: Nat, x: Nat, y: Nat, a: Yes(Nat.is_lt(1n+kx, 5n)), c: Yes(Nat.is_lt(1n+jx, 5n)), i: Yes(Nat.is_lt(x, 5n)), j: Yes(Nat.is_lt(y, 2n)), n: No(touch(kx, 0n, jx, 0n)), p: free(x, y, kx, 0n), q: free(x, y, jx, 0n)) -> {x == spare(kx, jx) : Nat}:
  match kx jx x y:
    case 0n 0n x y:
      Empty.absurd({x == spare(0n, 0n) : Nat}, A.true_false(n))
    case 0n 1n x y:
      Empty.absurd({x == spare(0n, 1n) : Nat}, A.true_false(n))
    case 0n 2n 0n 0n:
      Empty.absurd({0n == spare(0n, 2n) : Nat}, A.true_false(p))
    case 0n 2n 0n 1n:
      Empty.absurd({0n == spare(0n, 2n) : Nat}, A.true_false(p))
    case 0n 2n 0n 2n++z:
      Empty.absurd({0n == spare(0n, 2n) : Nat}, A.not_lt_zero(z, j))
    case 0n 2n 1n 0n:
      Empty.absurd({1n == spare(0n, 2n) : Nat}, A.true_false(p))
    case 0n 2n 1n 1n:
      Empty.absurd({1n == spare(0n, 2n) : Nat}, A.true_false(p))
    case 0n 2n 1n 2n++z:
      Empty.absurd({1n == spare(0n, 2n) : Nat}, A.not_lt_zero(z, j))
    case 0n 2n 2n 0n:
      Empty.absurd({2n == spare(0n, 2n) : Nat}, A.true_false(q))
    case 0n 2n 2n 1n:
      Empty.absurd({2n == spare(0n, 2n) : Nat}, A.true_false(q))
    case 0n 2n 2n 2n++z:
      Empty.absurd({2n == spare(0n, 2n) : Nat}, A.not_lt_zero(z, j))
    case 0n 2n 3n 0n:
      Empty.absurd({3n == spare(0n, 2n) : Nat}, A.true_false(q))
    case 0n 2n 3n 1n:
      Empty.absurd({3n == spare(0n, 2n) : Nat}, A.true_false(q))
    case 0n 2n 3n 2n++z:
      Empty.absurd({3n == spare(0n, 2n) : Nat}, A.not_lt_zero(z, j))
    case 0n 2n 4n 0n:
      {==}
    case 0n 2n 4n 1n:
      {==}
    case 0n 2n 4n 2n++z:
      Empty.absurd({4n == spare(0n, 2n) : Nat}, A.not_lt_zero(z, j))
    case 0n 2n 5n++z y:
      Empty.absurd({5n+z == spare(0n, 2n) : Nat}, A.not_lt_zero(z, i))
    case 0n 3n 0n 0n:
      Empty.absurd({0n == spare(0n, 3n) : Nat}, A.true_false(p))
    case 0n 3n 0n 1n:
      Empty.absurd({0n == spare(0n, 3n) : Nat}, A.true_false(p))
    case 0n 3n 0n 2n++z:
      Empty.absurd({0n == spare(0n, 3n) : Nat}, A.not_lt_zero(z, j))
    case 0n 3n 1n 0n:
      Empty.absurd({1n == spare(0n, 3n) : Nat}, A.true_false(p))
    case 0n 3n 1n 1n:
      Empty.absurd({1n == spare(0n, 3n) : Nat}, A.true_false(p))
    case 0n 3n 1n 2n++z:
      Empty.absurd({1n == spare(0n, 3n) : Nat}, A.not_lt_zero(z, j))
    case 0n 3n 2n 0n:
      {==}
    case 0n 3n 2n 1n:
      {==}
    case 0n 3n 2n 2n++z:
      Empty.absurd({2n == spare(0n, 3n) : Nat}, A.not_lt_zero(z, j))
    case 0n 3n 3n 0n:
      Empty.absurd({3n == spare(0n, 3n) : Nat}, A.true_false(q))
    case 0n 3n 3n 1n:
      Empty.absurd({3n == spare(0n, 3n) : Nat}, A.true_false(q))
    case 0n 3n 3n 2n++z:
      Empty.absurd({3n == spare(0n, 3n) : Nat}, A.not_lt_zero(z, j))
    case 0n 3n 4n 0n:
      Empty.absurd({4n == spare(0n, 3n) : Nat}, A.true_false(q))
    case 0n 3n 4n 1n:
      Empty.absurd({4n == spare(0n, 3n) : Nat}, A.true_false(q))
    case 0n 3n 4n 2n++z:
      Empty.absurd({4n == spare(0n, 3n) : Nat}, A.not_lt_zero(z, j))
    case 0n 3n 5n++z y:
      Empty.absurd({5n+z == spare(0n, 3n) : Nat}, A.not_lt_zero(z, i))
    case 0n 4n++z x y:
      Empty.absurd({x == spare(0n, 4n+z) : Nat}, A.not_lt_zero(z, c))
    case 1n 0n x y:
      Empty.absurd({x == spare(1n, 0n) : Nat}, A.true_false(n))
    case 1n 1n x y:
      Empty.absurd({x == spare(1n, 1n) : Nat}, A.true_false(n))
    case 1n 2n x y:
      Empty.absurd({x == spare(1n, 2n) : Nat}, A.true_false(n))
    case 1n 3n 0n 0n:
      {==}
    case 1n 3n 0n 1n:
      {==}
    case 1n 3n 0n 2n++z:
      Empty.absurd({0n == spare(1n, 3n) : Nat}, A.not_lt_zero(z, j))
    case 1n 3n 1n 0n:
      Empty.absurd({1n == spare(1n, 3n) : Nat}, A.true_false(p))
    case 1n 3n 1n 1n:
      Empty.absurd({1n == spare(1n, 3n) : Nat}, A.true_false(p))
    case 1n 3n 1n 2n++z:
      Empty.absurd({1n == spare(1n, 3n) : Nat}, A.not_lt_zero(z, j))
    case 1n 3n 2n 0n:
      Empty.absurd({2n == spare(1n, 3n) : Nat}, A.true_false(p))
    case 1n 3n 2n 1n:
      Empty.absurd({2n == spare(1n, 3n) : Nat}, A.true_false(p))
    case 1n 3n 2n 2n++z:
      Empty.absurd({2n == spare(1n, 3n) : Nat}, A.not_lt_zero(z, j))
    case 1n 3n 3n 0n:
      Empty.absurd({3n == spare(1n, 3n) : Nat}, A.true_false(q))
    case 1n 3n 3n 1n:
      Empty.absurd({3n == spare(1n, 3n) : Nat}, A.true_false(q))
    case 1n 3n 3n 2n++z:
      Empty.absurd({3n == spare(1n, 3n) : Nat}, A.not_lt_zero(z, j))
    case 1n 3n 4n 0n:
      Empty.absurd({4n == spare(1n, 3n) : Nat}, A.true_false(q))
    case 1n 3n 4n 1n:
      Empty.absurd({4n == spare(1n, 3n) : Nat}, A.true_false(q))
    case 1n 3n 4n 2n++z:
      Empty.absurd({4n == spare(1n, 3n) : Nat}, A.not_lt_zero(z, j))
    case 1n 3n 5n++z y:
      Empty.absurd({5n+z == spare(1n, 3n) : Nat}, A.not_lt_zero(z, i))
    case 1n 4n++z x y:
      Empty.absurd({x == spare(1n, 4n+z) : Nat}, A.not_lt_zero(z, c))
    case 2n 0n 0n 0n:
      Empty.absurd({0n == spare(2n, 0n) : Nat}, A.true_false(q))
    case 2n 0n 0n 1n:
      Empty.absurd({0n == spare(2n, 0n) : Nat}, A.true_false(q))
    case 2n 0n 0n 2n++z:
      Empty.absurd({0n == spare(2n, 0n) : Nat}, A.not_lt_zero(z, j))
    case 2n 0n 1n 0n:
      Empty.absurd({1n == spare(2n, 0n) : Nat}, A.true_false(q))
    case 2n 0n 1n 1n:
      Empty.absurd({1n == spare(2n, 0n) : Nat}, A.true_false(q))
    case 2n 0n 1n 2n++z:
      Empty.absurd({1n == spare(2n, 0n) : Nat}, A.not_lt_zero(z, j))
    case 2n 0n 2n 0n:
      Empty.absurd({2n == spare(2n, 0n) : Nat}, A.true_false(p))
    case 2n 0n 2n 1n:
      Empty.absurd({2n == spare(2n, 0n) : Nat}, A.true_false(p))
    case 2n 0n 2n 2n++z:
      Empty.absurd({2n == spare(2n, 0n) : Nat}, A.not_lt_zero(z, j))
    case 2n 0n 3n 0n:
      Empty.absurd({3n == spare(2n, 0n) : Nat}, A.true_false(p))
    case 2n 0n 3n 1n:
      Empty.absurd({3n == spare(2n, 0n) : Nat}, A.true_false(p))
    case 2n 0n 3n 2n++z:
      Empty.absurd({3n == spare(2n, 0n) : Nat}, A.not_lt_zero(z, j))
    case 2n 0n 4n 0n:
      {==}
    case 2n 0n 4n 1n:
      {==}
    case 2n 0n 4n 2n++z:
      Empty.absurd({4n == spare(2n, 0n) : Nat}, A.not_lt_zero(z, j))
    case 2n 0n 5n++z y:
      Empty.absurd({5n+z == spare(2n, 0n) : Nat}, A.not_lt_zero(z, i))
    case 2n 1n x y:
      Empty.absurd({x == spare(2n, 1n) : Nat}, A.true_false(n))
    case 2n 2n x y:
      Empty.absurd({x == spare(2n, 2n) : Nat}, A.true_false(n))
    case 2n 3n x y:
      Empty.absurd({x == spare(2n, 3n) : Nat}, A.true_false(n))
    case 2n 4n++z x y:
      Empty.absurd({x == spare(2n, 4n+z) : Nat}, A.not_lt_zero(z, c))
    case 3n 0n 0n 0n:
      Empty.absurd({0n == spare(3n, 0n) : Nat}, A.true_false(q))
    case 3n 0n 0n 1n:
      Empty.absurd({0n == spare(3n, 0n) : Nat}, A.true_false(q))
    case 3n 0n 0n 2n++z:
      Empty.absurd({0n == spare(3n, 0n) : Nat}, A.not_lt_zero(z, j))
    case 3n 0n 1n 0n:
      Empty.absurd({1n == spare(3n, 0n) : Nat}, A.true_false(q))
    case 3n 0n 1n 1n:
      Empty.absurd({1n == spare(3n, 0n) : Nat}, A.true_false(q))
    case 3n 0n 1n 2n++z:
      Empty.absurd({1n == spare(3n, 0n) : Nat}, A.not_lt_zero(z, j))
    case 3n 0n 2n 0n:
      {==}
    case 3n 0n 2n 1n:
      {==}
    case 3n 0n 2n 2n++z:
      Empty.absurd({2n == spare(3n, 0n) : Nat}, A.not_lt_zero(z, j))
    case 3n 0n 3n 0n:
      Empty.absurd({3n == spare(3n, 0n) : Nat}, A.true_false(p))
    case 3n 0n 3n 1n:
      Empty.absurd({3n == spare(3n, 0n) : Nat}, A.true_false(p))
    case 3n 0n 3n 2n++z:
      Empty.absurd({3n == spare(3n, 0n) : Nat}, A.not_lt_zero(z, j))
    case 3n 0n 4n 0n:
      Empty.absurd({4n == spare(3n, 0n) : Nat}, A.true_false(p))
    case 3n 0n 4n 1n:
      Empty.absurd({4n == spare(3n, 0n) : Nat}, A.true_false(p))
    case 3n 0n 4n 2n++z:
      Empty.absurd({4n == spare(3n, 0n) : Nat}, A.not_lt_zero(z, j))
    case 3n 0n 5n++z y:
      Empty.absurd({5n+z == spare(3n, 0n) : Nat}, A.not_lt_zero(z, i))
    case 3n 1n 0n 0n:
      {==}
    case 3n 1n 0n 1n:
      {==}
    case 3n 1n 0n 2n++z:
      Empty.absurd({0n == spare(3n, 1n) : Nat}, A.not_lt_zero(z, j))
    case 3n 1n 1n 0n:
      Empty.absurd({1n == spare(3n, 1n) : Nat}, A.true_false(q))
    case 3n 1n 1n 1n:
      Empty.absurd({1n == spare(3n, 1n) : Nat}, A.true_false(q))
    case 3n 1n 1n 2n++z:
      Empty.absurd({1n == spare(3n, 1n) : Nat}, A.not_lt_zero(z, j))
    case 3n 1n 2n 0n:
      Empty.absurd({2n == spare(3n, 1n) : Nat}, A.true_false(q))
    case 3n 1n 2n 1n:
      Empty.absurd({2n == spare(3n, 1n) : Nat}, A.true_false(q))
    case 3n 1n 2n 2n++z:
      Empty.absurd({2n == spare(3n, 1n) : Nat}, A.not_lt_zero(z, j))
    case 3n 1n 3n 0n:
      Empty.absurd({3n == spare(3n, 1n) : Nat}, A.true_false(p))
    case 3n 1n 3n 1n:
      Empty.absurd({3n == spare(3n, 1n) : Nat}, A.true_false(p))
    case 3n 1n 3n 2n++z:
      Empty.absurd({3n == spare(3n, 1n) : Nat}, A.not_lt_zero(z, j))
    case 3n 1n 4n 0n:
      Empty.absurd({4n == spare(3n, 1n) : Nat}, A.true_false(p))
    case 3n 1n 4n 1n:
      Empty.absurd({4n == spare(3n, 1n) : Nat}, A.true_false(p))
    case 3n 1n 4n 2n++z:
      Empty.absurd({4n == spare(3n, 1n) : Nat}, A.not_lt_zero(z, j))
    case 3n 1n 5n++z y:
      Empty.absurd({5n+z == spare(3n, 1n) : Nat}, A.not_lt_zero(z, i))
    case 3n 2n x y:
      Empty.absurd({x == spare(3n, 2n) : Nat}, A.true_false(n))
    case 3n 3n x y:
      Empty.absurd({x == spare(3n, 3n) : Nat}, A.true_false(n))
    case 3n 4n++z x y:
      Empty.absurd({x == spare(3n, 4n+z) : Nat}, A.not_lt_zero(z, c))
    case 4n++z jx x y:
      Empty.absurd({x == spare(4n+z, jx) : Nat}, A.not_lt_zero(z, a))

def spare_end(kx: Nat, jx: Nat, a: Yes(Nat.is_lt(1n+kx, 5n)), c: Yes(Nat.is_lt(1n+jx, 5n)), n: No(touch(kx, 0n, jx, 0n))) -> No(Nat.is_le(5n, 1n+spare(kx, jx)) && Nat.is_le(spare(kx, jx), 0n)):
  match kx jx:
    case 0n 0n:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(0n, 0n)) && Nat.is_le(spare(0n, 0n), 0n)), A.true_false(n))
    case 0n 1n:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(0n, 1n)) && Nat.is_le(spare(0n, 1n), 0n)), A.true_false(n))
    case 0n 2n:
      {==}
    case 0n 3n:
      {==}
    case 0n 4n++z:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(0n, 4n+z)) && Nat.is_le(spare(0n, 4n+z), 0n)), A.not_lt_zero(z, c))
    case 1n 0n:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(1n, 0n)) && Nat.is_le(spare(1n, 0n), 0n)), A.true_false(n))
    case 1n 1n:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(1n, 1n)) && Nat.is_le(spare(1n, 1n), 0n)), A.true_false(n))
    case 1n 2n:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(1n, 2n)) && Nat.is_le(spare(1n, 2n), 0n)), A.true_false(n))
    case 1n 3n:
      {==}
    case 1n 4n++z:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(1n, 4n+z)) && Nat.is_le(spare(1n, 4n+z), 0n)), A.not_lt_zero(z, c))
    case 2n 0n:
      {==}
    case 2n 1n:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(2n, 1n)) && Nat.is_le(spare(2n, 1n), 0n)), A.true_false(n))
    case 2n 2n:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(2n, 2n)) && Nat.is_le(spare(2n, 2n), 0n)), A.true_false(n))
    case 2n 3n:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(2n, 3n)) && Nat.is_le(spare(2n, 3n), 0n)), A.true_false(n))
    case 2n 4n++z:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(2n, 4n+z)) && Nat.is_le(spare(2n, 4n+z), 0n)), A.not_lt_zero(z, c))
    case 3n 0n:
      {==}
    case 3n 1n:
      {==}
    case 3n 2n:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(3n, 2n)) && Nat.is_le(spare(3n, 2n), 0n)), A.true_false(n))
    case 3n 3n:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(3n, 3n)) && Nat.is_le(spare(3n, 3n), 0n)), A.true_false(n))
    case 3n 4n++z:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(3n, 4n+z)) && Nat.is_le(spare(3n, 4n+z), 0n)), A.not_lt_zero(z, c))
    case 4n++z jx:
      Empty.absurd(No(Nat.is_le(5n, 1n+spare(4n+z, jx)) && Nat.is_le(spare(4n+z, jx), 0n)), A.not_lt_zero(z, a))

# A place free of both machines.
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
  +gk = {op_k(5n, 2n, kx, 0n, jx, 0n, gx, gy, g) : K.Free(5n, 2n, kx, 0n, gx, gy)}
  +gj = {op_j(5n, 2n, kx, 0n, jx, 0n, gx, gy, g) : K.Free(5n, 2n, jx, 0n, gx, gy)}
  +g2 = {K.in_h(5n, 2n, kx, 0n, gx, gy, gk) : Yes(Nat.is_lt(gy, 2n))}
  +eg = {spare_at(kx, jx, gx, gy, a, c, K.in_w(5n, 2n, kx, 0n, gx, gy, gk), g2, n, K.clear(5n, 2n, kx, 0n, gx, gy, gk), K.clear(5n, 2n, jx, 0n, gx, gy, gj)) : {gx == spare(kx, jx) : Nat}}
  +pk = {op_k(5n, 2n, kx, 0n, jx, 0n, px, py, p) : K.Free(5n, 2n, kx, 0n, px, py)}
  +pj = {op_j(5n, 2n, kx, 0n, jx, 0n, px, py, p) : K.Free(5n, 2n, jx, 0n, px, py)}
  +p2 = {K.in_h(5n, 2n, kx, 0n, px, py, pk) : Yes(Nat.is_lt(py, 2n))}
  +ep = {spare_at(kx, jx, px, py, a, c, K.in_w(5n, 2n, kx, 0n, px, py, pk), p2, n, K.clear(5n, 2n, kx, 0n, px, py, pk), K.clear(5n, 2n, jx, 0n, px, py, pj)) : {px == spare(kx, jx) : Nat}}
  +qk = {op_k(5n, 2n, kx, 0n, jx, 0n, qx, qy, q) : K.Free(5n, 2n, kx, 0n, qx, qy)}
  +qj = {op_j(5n, 2n, kx, 0n, jx, 0n, qx, qy, q) : K.Free(5n, 2n, jx, 0n, qx, qy)}
  +q2 = {K.in_h(5n, 2n, kx, 0n, qx, qy, qk) : Yes(Nat.is_lt(qy, 2n))}
  +eq = {spare_at(kx, jx, qx, qy, a, c, K.in_w(5n, 2n, kx, 0n, qx, qy, qk), q2, n, K.clear(5n, 2n, kx, 0n, qx, qy, qk), K.clear(5n, 2n, jx, 0n, qx, qy, qj)) : {qx == spare(kx, jx) : Nat}}
  +sp = {spare(kx, jx) : Nat}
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

def turn_touch(+kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +n: No(touch(kx, ky, jx, jy))) -> No(touch(ky, kx, jy, jx)):
  K.flip(near(kx, jx), near(ky, jy), n)

def shape(w: Nat, h: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +a: Yes(Nat.is_lt(1n+kx, w)), +b: Yes(Nat.is_lt(1n+ky, h)), +c: Yes(Nat.is_lt(1n+jx, w)), +d: Yes(Nat.is_lt(1n+jy, h)), +n: No(touch(kx, ky, jx, jy)),
  +l: Yes(Nat.is_lt(Nat.mul(w, h), 12n)), +g: Open(w, h, kx, ky, jx, jy, gx, gy), +p: Open(w, h, kx, ky, jx, jy, px, py), +q: Open(w, h, kx, ky, jx, jy, qx, qy), +u: K.Off(gx, gy, px, py), +v: K.Off(gx, gy, qx, qy)) -> K.Corner(w, h, px, py, qx, qy):
  match w h:
    case 0n +h:
      Empty.absurd(K.Corner(0n, h, px, py, qx, qy), M.clash(a))
    case 1n +h:
      Empty.absurd(K.Corner(1n, h, px, py, qx, qy), A.not_lt_zero(kx, a))
    case 2n++i 0n:
      Empty.absurd(K.Corner(2n+i, 0n, px, py, qx, qy), M.clash(b))
    case 2n++i 1n:
      Empty.absurd(K.Corner(2n+i, 1n, px, py, qx, qy), A.not_lt_zero(ky, b))
    case 2n 2n:
      Empty.absurd(K.Corner(2n, 2n, px, py, qx, qy), tight(kx, ky, jx, jy, lift(kx, 2n, a, {==}), lift(ky, 2n, b, {==}), lift(jx, 2n, c, {==}), lift(jy, 2n, d, {==}), n))
    case 2n 3n:
      Empty.absurd(K.Corner(2n, 3n, px, py, qx, qy), tight(kx, ky, jx, jy, lift(kx, 2n, a, {==}), lift(ky, 3n, b, {==}), lift(jx, 2n, c, {==}), lift(jy, 3n, d, {==}), n))
    case 3n 2n:
      Empty.absurd(K.Corner(3n, 2n, px, py, qx, qy), tight(kx, ky, jx, jy, lift(kx, 3n, a, {==}), lift(ky, 2n, b, {==}), lift(jx, 3n, c, {==}), lift(jy, 2n, d, {==}), n))
    case 3n 3n:
      Empty.absurd(K.Corner(3n, 3n, px, py, qx, qy), tight(kx, ky, jx, jy, lift(kx, 3n, a, {==}), lift(ky, 3n, b, {==}), lift(jx, 3n, c, {==}), lift(jy, 3n, d, {==}), n))
    case 4n 2n:
      Empty.absurd(K.Corner(4n, 2n, px, py, qx, qy), full2(kx, ky, jx, jy, gx, gy, a, b, c, d, n, g))
    case 2n 4n:
      Empty.absurd(K.Corner(2n, 4n, px, py, qx, qy), full2(ky, kx, jy, jx, gy, gx, b, a, d, c, turn_touch(kx, ky, jx, jy, n), turned(2n, 4n, kx, ky, jx, jy, gx, gy, g)))
    case 5n 2n:
      flat(kx, ky, jx, jy, gx, gy, px, py, qx, qy, a, b, c, d, n, g, p, q, u, v)
    case 2n 5n:
      K.turned_back(2n, 5n, px, py, qx, qy, flat(ky, kx, jy, jx, gy, gx, py, px, qy, qx, b, a, d, c, turn_touch(kx, ky, jx, jy, n),
        turned(2n, 5n, kx, ky, jx, jy, gx, gy, g), turned(2n, 5n, kx, ky, jx, jy, px, py, p), turned(2n, 5n, kx, ky, jx, jy, qx, qy, q),
        K.flip(Nat.is_eq(px, gx), Nat.is_eq(py, gy), u), K.flip(Nat.is_eq(qx, gx), Nat.is_eq(qy, gy), v)))
    case 2n 6n++j:
      Empty.absurd(K.Corner(2n, 6n+j, px, py, qx, qy), big(2n, 6n+j, 2n, 6n, {==}, A.zero_le(j), {==}, l))
    case 6n++i 2n:
      Empty.absurd(K.Corner(6n+i, 2n, px, py, qx, qy), big(6n+i, 2n, 6n, 2n, A.zero_le(i), {==}, {==}, l))
    case 3n 4n++j:
      Empty.absurd(K.Corner(3n, 4n+j, px, py, qx, qy), big(3n, 4n+j, 3n, 4n, {==}, A.zero_le(j), {==}, l))
    case 4n++i 3n++j:
      Empty.absurd(K.Corner(4n+i, 3n+j, px, py, qx, qy), big(4n+i, 3n+j, 4n, 3n, A.zero_le(i), A.zero_le(j), {==}, l))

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

def touch_sub(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +k: Yes(K.cell_in(B.Bounds{l, d, r, t}, kx, ky)), +j: Yes(K.cell_in(B.Bounds{l, d, r, t}, jx, jy)), +n: No(touch(kx, ky, jx, jy))) -> No(touch(Nat.sub(kx, l), Nat.sub(ky, d), Nat.sub(jx, l), Nat.sub(jy, d))):
  %near_sub(l, kx, jx, K.in_l(l, d, r, t, kx, ky, k), K.in_l(l, d, r, t, jx, jy, j)) : No(_ && near(Nat.sub(ky, d), Nat.sub(jy, d)))
  %near_sub(d, ky, jy, K.in_d(l, d, r, t, kx, ky, k), K.in_d(l, d, r, t, jx, jy, j)) : No(near(kx, jx) && _)
  n

# x, y lies in the box and on neither machine.
def Room(+b: B.Bounds, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +x: Nat, +y: Nat) -> Data:
  K.Both(K.Site(b, kx, ky, x, y), K.Site(b, jx, jy, x, y))

def opened(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +x: Nat, +y: Nat, +k: Yes(K.cell_in(B.Bounds{l, d, r, t}, kx, ky)), +j: Yes(K.cell_in(B.Bounds{l, d, r, t}, jx, jy)), +z: Room(B.Bounds{l, d, r, t}, kx, ky, jx, jy, x, y)) ->
    Open(Nat.sub(r, l), Nat.sub(t, d), Nat.sub(kx, l), Nat.sub(ky, d), Nat.sub(jx, l), Nat.sub(jy, d), Nat.sub(x, l), Nat.sub(y, d)):
  (K.freed(l, d, r, t, kx, ky, x, y, k, M.fst(K.Site(B.Bounds{l, d, r, t}, kx, ky, x, y), K.Site(B.Bounds{l, d, r, t}, jx, jy, x, y), z)), K.freed(l, d, r, t, jx, jy, x, y, j, M.snd(K.Site(B.Bounds{l, d, r, t}, kx, ky, x, y), K.Site(B.Bounds{l, d, r, t}, jx, jy, x, y), z)))

def room_in(+b: B.Bounds, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +x: Nat, +y: Nat, z: Room(b, kx, ky, jx, jy, x, y)) -> Yes(K.cell_in(b, x, y)):
  M.fst(Yes(K.cell_in(b, x, y)), free(x, y, kx, ky), M.fst(K.Site(b, kx, ky, x, y), K.Site(b, jx, jy, x, y), z))

# In a box of fewer than 12 tiles with two machines and a node at gx, gy, all other
# places are one, and it has no two sides that lie across from each other.
def port(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat,
  +k: Yes(K.cell_in(B.Bounds{l, d, r, t}, kx, ky)), +k1: Yes(K.cell_in(B.Bounds{l, d, r, t}, 1n+kx, 1n+ky)), +j: Yes(K.cell_in(B.Bounds{l, d, r, t}, jx, jy)), +j1: Yes(K.cell_in(B.Bounds{l, d, r, t}, 1n+jx, 1n+jy)), +n: No(touch(kx, ky, jx, jy)), small: Yes(Nat.is_lt(F.area_of(B.Bounds{l, d, r, t}), 12n)),
  +g: Room(B.Bounds{l, d, r, t}, kx, ky, jx, jy, gx, gy), +p: Room(B.Bounds{l, d, r, t}, kx, ky, jx, jy, px, py), +q: Room(B.Bounds{l, d, r, t}, kx, ky, jx, jy, qx, qy), +u: K.Off(gx, gy, px, py), +v: K.Off(gx, gy, qx, qy)) -> K.Port(l, d, r, t, px, py, qx, qy):
  +ig = {room_in(B.Bounds{l, d, r, t}, kx, ky, jx, jy, gx, gy, g) : Yes(K.cell_in(B.Bounds{l, d, r, t}, gx, gy))}
  +ip = {room_in(B.Bounds{l, d, r, t}, kx, ky, jx, jy, px, py, p) : Yes(K.cell_in(B.Bounds{l, d, r, t}, px, py))}
  +iq = {room_in(B.Bounds{l, d, r, t}, kx, ky, jx, jy, qx, qy, q) : Yes(K.cell_in(B.Bounds{l, d, r, t}, qx, qy))}
  K.port_go(l, d, r, t, px, py, qx, qy, ip, iq,
    shape(Nat.sub(r, l), Nat.sub(t, d), Nat.sub(kx, l), Nat.sub(ky, d), Nat.sub(jx, l), Nat.sub(jy, d), Nat.sub(gx, l), Nat.sub(gy, d), Nat.sub(px, l), Nat.sub(py, d), Nat.sub(qx, l), Nat.sub(qy, d),
      (%K.suc_sub(l, kx, K.in_l(l, d, r, t, kx, ky, k)) : Yes(Nat.is_lt(_, Nat.sub(r, l))); K.lt_sub(l, 1n+kx, r, K.in_l(l, d, r, t, 1n+kx, 1n+ky, k1), K.in_r(l, d, r, t, 1n+kx, 1n+ky, k1))),
      (%K.suc_sub(d, ky, K.in_d(l, d, r, t, kx, ky, k)) : Yes(Nat.is_lt(_, Nat.sub(t, d))); K.lt_sub(d, 1n+ky, t, K.in_d(l, d, r, t, 1n+kx, 1n+ky, k1), K.in_t(l, d, r, t, 1n+kx, 1n+ky, k1))),
      (%K.suc_sub(l, jx, K.in_l(l, d, r, t, jx, jy, j)) : Yes(Nat.is_lt(_, Nat.sub(r, l))); K.lt_sub(l, 1n+jx, r, K.in_l(l, d, r, t, 1n+jx, 1n+jy, j1), K.in_r(l, d, r, t, 1n+jx, 1n+jy, j1))),
      (%K.suc_sub(d, jy, K.in_d(l, d, r, t, jx, jy, j)) : Yes(Nat.is_lt(_, Nat.sub(t, d))); K.lt_sub(d, 1n+jy, t, K.in_d(l, d, r, t, 1n+jx, 1n+jy, j1), K.in_t(l, d, r, t, 1n+jx, 1n+jy, j1))),
      touch_sub(l, d, r, t, kx, ky, jx, jy, k, j, n), small,
      opened(l, d, r, t, kx, ky, jx, jy, gx, gy, k, j, g), opened(l, d, r, t, kx, ky, jx, jy, px, py, k, j, p), opened(l, d, r, t, kx, ky, jx, jy, qx, qy, k, j, q),
      K.off_sub(l, d, r, t, gx, gy, px, py, ig, ip, u), K.off_sub(l, d, r, t, gx, gy, qx, qy, ig, iq, v)))

# ---- Together ----

# A port: in the box, on no machine, not on the node, on the rim.
def Gate(+b: B.Bounds, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot) -> Data:
  K.Both(K.Gate(b, kx, ky, gx, gy, x, y, f), K.Gate(b, jx, jy, gx, gy, x, y, f))

def gate_room(+b: B.Bounds, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +z: Gate(b, kx, ky, jx, jy, gx, gy, x, y, f)) -> Room(b, kx, ky, jx, jy, x, y):
  (K.gate_site(b, kx, ky, gx, gy, x, y, f, M.fst(K.Gate(b, kx, ky, gx, gy, x, y, f), K.Gate(b, jx, jy, gx, gy, x, y, f), z)), K.gate_site(b, jx, jy, gx, gy, x, y, f, M.snd(K.Gate(b, kx, ky, gx, gy, x, y, f), K.Gate(b, jx, jy, gx, gy, x, y, f), z)))

def gate_off(+b: B.Bounds, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, z: Gate(b, kx, ky, jx, jy, gx, gy, x, y, f)) -> K.Off(gx, gy, x, y):
  K.gate_off(b, kx, ky, gx, gy, x, y, f, M.fst(K.Gate(b, kx, ky, gx, gy, x, y, f), K.Gate(b, jx, jy, gx, gy, x, y, f), z))

def gate_out(+b: B.Bounds, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, z: Gate(b, kx, ky, jx, jy, gx, gy, x, y, f)) -> Yes(B.looks_out(b, x, y, f)):
  K.gate_out(b, kx, ky, gx, gy, x, y, f, M.fst(K.Gate(b, kx, ky, gx, gy, x, y, f), K.Gate(b, jx, jy, gx, gy, x, y, f), z))

# Three ports with different places or sides don't fit.
def no_three(b0: B.Bounds, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +p: Nat, +q: Nat, +g: Game.Rot, +u: Nat, +v: Nat, +h: Game.Rot,
  +k: Yes(K.cell_in(b0, kx, ky)), +k1: Yes(K.cell_in(b0, 1n+kx, 1n+ky)), +j: Yes(K.cell_in(b0, jx, jy)), +j1: Yes(K.cell_in(b0, 1n+jx, 1n+jy)), +n0: No(touch(kx, ky, jx, jy)), +small: Yes(Nat.is_lt(F.area_of(b0), 12n)), +n: Room(b0, kx, ky, jx, jy, gx, gy),
  +a: Gate(b0, kx, ky, jx, jy, gx, gy, x, y, f), +c: Gate(b0, kx, ky, jx, jy, gx, gy, p, q, g), +e: Gate(b0, kx, ky, jx, jy, gx, gy, u, v, h),
  t: K.Twins(x, y, f, p, q, g), t2: K.Twins(x, y, f, u, v, h), t3: K.Twins(p, q, g, u, v, h)) -> Empty:
  match b0:
    case B.Bounds{+l, +d, +r, +w}:
      +b = {B.Bounds{l, d, r, w} : B.Bounds}
      +z = {port(l, d, r, w, kx, ky, jx, jy, gx, gy, x, y, p, q, k, k1, j, j1, n0, small, n, gate_room(b, kx, ky, jx, jy, gx, gy, x, y, f, a), gate_room(b, kx, ky, jx, jy, gx, gy, p, q, g, c), gate_off(b, kx, ky, jx, jy, gx, gy, x, y, f, a), gate_off(b, kx, ky, jx, jy, gx, gy, p, q, g, c)) : K.Port(l, d, r, w, x, y, p, q)}
      +z2 = {port(l, d, r, w, kx, ky, jx, jy, gx, gy, x, y, u, v, k, k1, j, j1, n0, small, n, gate_room(b, kx, ky, jx, jy, gx, gy, x, y, f, a), gate_room(b, kx, ky, jx, jy, gx, gy, u, v, h, e), gate_off(b, kx, ky, jx, jy, gx, gy, x, y, f, a), gate_off(b, kx, ky, jx, jy, gx, gy, u, v, h, e)) : K.Port(l, d, r, w, x, y, u, v)}
      +X = {Nat.is_le(r, 1n+x) && Nat.is_le(x, l) : Bool}
      +Y = {Nat.is_le(w, 1n+y) && Nat.is_le(y, d) : Bool}
      +same = {M.fst(K.Both({x == p : Nat}, {y == q : Nat}), K.Both(No(X), No(Y)), z) : K.Both({x == p : Nat}, {y == q : Nat})}
      +same2 = {M.fst(K.Both({x == u : Nat}, {y == v : Nat}), K.Both(No(X), No(Y)), z2) : K.Both({x == u : Nat}, {y == v : Nat})}
      +xp = {M.fst({x == p : Nat}, {y == q : Nat}, same) : {x == p : Nat}}
      +yq = {M.snd({x == p : Nat}, {y == q : Nat}, same) : {y == q : Nat}}
      +xu = {M.fst({x == u : Nat}, {y == v : Nat}, same2) : {x == u : Nat}}
      +yv = {M.snd({x == u : Nat}, {y == v : Nat}, same2) : {y == v : Nat}}
      +ends = {M.snd(K.Both({x == p : Nat}, {y == q : Nat}), K.Both(No(X), No(Y)), z) : K.Both(No(X), No(Y))}
      +m1 = {M.fst(No(X), No(Y), ends) : No(X)}
      +m2 = {M.snd(No(X), No(Y), ends) : No(Y)}
      +o1 = {gate_out(b, kx, ky, jx, jy, gx, gy, x, y, f, a) : Yes(B.looks_out(b, x, y, f))}
      +o2 = {(%Equal.sym(Nat, x, p, xp) : Yes(B.looks_out(b, _, y, g)); %Equal.sym(Nat, y, q, yq) : Yes(B.looks_out(b, p, _, g)); gate_out(b, kx, ky, jx, jy, gx, gy, p, q, g, c)) : Yes(B.looks_out(b, x, y, g))}
      +o3 = {(%Equal.sym(Nat, x, u, xu) : Yes(B.looks_out(b, _, y, h)); %Equal.sym(Nat, y, v, yv) : Yes(B.looks_out(b, u, _, h)); gate_out(b, kx, ky, jx, jy, gx, gy, u, v, h, e)) : Yes(B.looks_out(b, x, y, h))}
      K.two_alike(K.across(f), K.across(g), K.across(h),
        s => t(xp, yq, K.one_side(f, g, l, d, r, w, x, y, m1, m2, o1, o2, s)),
        s => t2(xu, yv, K.one_side(f, h, l, d, r, w, x, y, m1, m2, o1, o3, s)),
        s => t3(Equal.trans(Nat, p, x, u, Equal.sym(Nat, x, p, xp), xu), Equal.trans(Nat, q, y, v, Equal.sym(Nat, y, q, yq), yv), K.one_side(g, h, l, d, r, w, x, y, m1, m2, o2, o3, s)))

# The two machines, the node and the ports lie in the box of the print.
def corner(+ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +k: Yes(K.stands(ts, kx, ky))) -> Yes(K.cell_in(L.bounds(ts), kx, ky)):
  K.in_box(0n, ts, kx, ky, K.under(ts, kx, ky, kx, ky, k, K.both(M.inside(kx, kx, 2n), M.inside(ky, ky, 2n), K.first_in(kx), K.first_in(ky))))

def corner2(+ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +k: Yes(K.stands(ts, kx, ky))) -> Yes(K.cell_in(L.bounds(ts), 1n+kx, 1n+ky)):
  K.in_box(0n, ts, 1n+kx, 1n+ky, K.under(ts, kx, ky, 1n+kx, 1n+ky, k, K.both(M.inside(1n+kx, kx, 2n), M.inside(1n+ky, ky, 2n), K.corner_in(kx), K.corner_in(ky))))

def gate_at(+ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +h: Yes(G.apart(G.shift(ts))), +k: Yes(K.stands(ts, kx, ky)), +j: Yes(K.stands(ts, jx, jy)), +g: Yes(K.has(1n, ts, gx, gy)), +a: Yes(K.has(2n, ts, x, y)),
  +o: Yes(B.looks_out(L.bounds(ts), x, y, f))) -> Gate(L.bounds(ts), kx, ky, jx, jy, gx, gy, x, y, f):
  (K.gate_at(ts, kx, ky, gx, gy, x, y, f, h, k, g, a, o), K.gate_at(ts, jx, jy, gx, gy, x, y, f, h, j, g, a, o))

def crowded(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +u: Nat, +v: Nat, +dir: Game.Rot, +r: +List<P.Outlet>, +grid: +List<Game.Link>, +gx: Nat, +gy: Nat, +kx: Nat, +ky: Nat, +jx: Nat, +jy: Nat, +k: Yes(K.stands(ts, kx, ky)), +j: Yes(K.stands(ts, jx, jy)), +n0: No(touch(kx, ky, jx, jy)),
  titan: K.Source(ins, ts, L.bounds(ts), 0n), pods: K.Source(ins, ts, L.bounds(ts), 2n),
  +h: Yes(G.apart(K.plot(ts, ins, P.Outlet{u, v, dir} <> r, grid))), +g: Yes(K.has(1n, ts, gx, gy)), +o: Yes(K.has(2n, ts, u, v)), +lo: Yes(B.looks_out(L.bounds(ts), u, v, dir)), +small: Yes(Nat.is_lt(F.area_of(L.bounds(ts)), 12n))) -> Empty:
  (+x, titan1) = titan
  (+y, titan2) = titan1
  (+f, titan3) = titan2
  (+p, pods1) = pods
  (+q, pods2) = pods1
  (+e, pods3) = pods2
  +w1 = {titan3 : K.Both(Yes(K.here(ins, 0n, x, y, f)), K.Both(Yes(K.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f))))}
  +h1 = {M.fst(Yes(K.here(ins, 0n, x, y, f)), K.Both(Yes(K.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f))), w1) : Yes(K.here(ins, 0n, x, y, f))}
  +v1 = {M.snd(Yes(K.here(ins, 0n, x, y, f)), K.Both(Yes(K.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f))), w1) : K.Both(Yes(K.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f)))}
  +c1 = {M.fst(Yes(K.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f)), v1) : Yes(K.has(2n, ts, x, y))}
  +l1 = {M.snd(Yes(K.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f)), v1) : Yes(B.looks_out(L.bounds(ts), x, y, f))}
  +w2 = {pods3 : K.Both(Yes(K.here(ins, 2n, p, q, e)), K.Both(Yes(K.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e))))}
  +h2 = {M.fst(Yes(K.here(ins, 2n, p, q, e)), K.Both(Yes(K.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e))), w2) : Yes(K.here(ins, 2n, p, q, e))}
  +v2 = {M.snd(Yes(K.here(ins, 2n, p, q, e)), K.Both(Yes(K.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e))), w2) : K.Both(Yes(K.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e)))}
  +c2 = {M.fst(Yes(K.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e)), v2) : Yes(K.has(2n, ts, p, q))}
  +l2 = {M.snd(Yes(K.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e)), v2) : Yes(B.looks_out(L.bounds(ts), p, q, e))}
  +us = {P.Outlet{u, v, dir} <> r : +List<P.Outlet>}
  +n = {G.tlen(G.shift(ts)) : Nat}
  +ap = {K.apart_print(ts, ins, us, grid, h) : Yes(G.apart(G.shift(ts)))}
  no_three(L.bounds(ts), kx, ky, jx, jy, gx, gy, x, y, f, p, q, e, u, v, dir,
    corner(ts, kx, ky, k), corner2(ts, kx, ky, k), corner(ts, jx, jy, j), corner2(ts, jx, jy, j), n0,
    small, (K.site_at(1n, ts, kx, ky, gx, gy, ap, {==}, {==}, k, g), K.site_at(1n, ts, jx, jy, gx, gy, ap, {==}, {==}, j, g)),
    gate_at(ts, kx, ky, jx, jy, gx, gy, x, y, f, ap, k, j, g, c1, l1), gate_at(ts, kx, ky, jx, jy, gx, gy, p, q, e, ap, k, j, g, c2, l2), gate_at(ts, kx, ky, jx, jy, gx, gy, u, v, dir, ap, k, j, g, o, lo),
    a => b => m => K.no_twins(ins, us, G.shift(ts), grid, n, 0n, 2n, x, y, f, {==}, h1, K.here_as(ins, 2n, p, q, e, x, y, f, a, b, m, h2), h),
    a => b => m => K.no_loop(ins, r, G.shift(ts), grid, n, 0n, u, v, dir, K.here_as(ins, 0n, x, y, f, u, v, dir, Equal.sym(Nat, x, u, a), Equal.sym(Nat, y, v, b), Equal.sym(Game.Rot, f, dir, m), h1), h),
    a => b => m => K.no_loop(ins, r, G.shift(ts), grid, n, 2n, u, v, dir, K.here_as(ins, 2n, p, q, e, u, v, dir, Equal.sym(Nat, p, u, a), Equal.sym(Nat, q, v, b), Equal.sym(Game.Rot, e, dir, m), h2), h))

def Knot(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Yes(K.has(1n, ts, x, y))>>

def final(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, outs: +List<P.Outlet>, +grid: +List<Game.Link>, so: Yes(B.some_outlet(outs)), node: Knot(ts), two: Twain(ts),
  titan: K.Source(ins, ts, L.bounds(ts), 0n), pods: K.Source(ins, ts, L.bounds(ts), 2n), +ok: Yes(L.outlets_ok(outs, ts, L.bounds(ts))), +h: Yes(G.apart(K.plot(ts, ins, outs, grid))), small: Yes(Nat.is_lt(F.area_of(L.bounds(ts)), 12n))) -> Empty:
  match outs:
    case Nil{}:
      M.clash(so)
    case Con{P.Outlet{+u, +v, +dir}, +r}:
      (+gx, n1) = node
      (+gy, g) = n1
      (+kx, t1) = two
      (+ky, t2) = t1
      (pw, t3) = t2
      (+k, t4) = t3
      (+jx, t5) = t4
      (+jy, t6) = t5
      (+j, +n) = t6
      +b = {L.bounds(ts) : B.Bounds}
      +s = {G.find(ts, 0n, u, v) : Maybe<&2, G.Spot>}
      +z = {K.out_port(s, b, u, v, dir, K.left(L.outlet_at(s, b, u, v, dir), L.outlets_ok(r, ts, b), ok)) : K.Both(Yes(K.spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)))}
      crowded(ts, ins, u, v, dir, r, grid, gx, gy, kx, ky, jx, jy, k, j, n, titan, pods, h, g, K.found(2n, ts, 0n, u, v, M.fst(Yes(K.spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)), z)), M.snd(Yes(K.spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)), z), small)

def pair_power(+ts: +List<G.Tile>, p: Twain(ts)) -> Yes(L.needs_power(ts)):
  (x, p1) = p
  (y, p2) = p1
  (w, r) = p2
  w

def used(w: R.Rate, +h: Yes(Nat.is_lt(0n, R.num(w)))) -> Yes(Nat.is_lt(0n, R.num(L.times(R.Rate{2n, 0n}, w)))):
  match w:
    case R.Rate{n, p}:
      match n:
        case 0n:
          Empty.absurd(Yes(Nat.is_lt(0n, 0n)), M.clash(h))
        case 1n+m:
          {==}

def used_pods(w: R.Rate, +h: Yes(Nat.is_lt(0n, R.num(w)))) -> Yes(Nat.is_lt(0n, R.num(L.times(R.Rate{5n, 1n}, w)))):
  match w:
    case R.Rate{n, p}:
      match n:
        case 0n:
          Empty.absurd(Yes(Nat.is_lt(0n, 0n)), M.clash(h))
        case 1n+m:
          {==}

def ended(b: Bool, +n: Nat, e: {Nat.is_le(12n, n) == b : Bool}, f: Yes(Nat.is_lt(n, 12n)) -> Empty) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), f(A.lt_of_le_false(12n, n, e)))

# EVERY PRINT WITH A COMPRESSOR AND A SPORE PRESS OF ITS OWN HAS 12 TILES OR MORE. d: a
# design that keeps the rules for one copy's share w and any budget bs, w not zero;
# both: it holds the two machines. How well it keeps up plays no part. Small and
# large nodes are allowed.
law twelve:
  for +d: G.Design
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Yes(Nat.is_lt(0n, R.num(w)))
  for +two: Yes(both_kinds(d))
  for +h: Yes(L.legal(d, L.Request{Rs.plastanium_from_spores(), w, bs}))
  Yes(Nat.is_le(12n, F.area_of(L.bounds(G.tiles_of(d)))))

def twelve(d, w, bs, want, two, h):
  match d:
    case G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}:
      +d1 = {G.Design{G.Layout{wide, high, ts}, ins, outs, grid} : G.Design}
      +rec = {Rs.plastanium_from_spores() : G.Recipe}
      +q = {L.Request{Rs.plastanium_from_spores(), w, bs} : L.Request}
      +b = {L.bounds(ts) : B.Bounds}
      +front = {K.left(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(4n, 0n, ins, q), h) : Yes(L.all_known(ts, rec) && G.placed(d1))}
      +rest = {K.right(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(4n, 0n, ins, q), h) : Yes(L.ports_ok(d1, q) && L.supplied_ok(4n, 0n, ins, q))}
      +sup = {K.right(L.ports_ok(d1, q), L.supplied_ok(4n, 0n, ins, q), rest) : Yes(L.supplied_ok(4n, 0n, ins, q))}
      +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
      +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
      +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
      +G2 = {L.inlets_ok(ins, rec, ts, b) && G3 : Bool}
      +G1 = {B.some_outlet(outs) && G2 : Bool}
      +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
      +p0 = {K.right(B.box_ok(b), G0, K.left(L.ports_ok(d1, q), L.supplied_ok(4n, 0n, ins, q), rest)) : Yes(G0)}
      +p1 = {K.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
      +p2 = {K.right(B.some_outlet(outs), G2, p1) : Yes(G2)}
      +p3 = {K.right(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(G3)}
      +p4 = {K.right(L.outlets_ok(outs, ts, b), G4, p3) : Yes(G4)}
      +p5 = {K.right(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4) : Yes(G5)}
      +ok = {K.left(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(L.inlets_ok(ins, rec, ts, b))}
      +ap = {K.right(G.all_modelled(ts), G.apart(G.places_of(G.site(d1))), K.right(L.all_known(ts, rec), G.placed(d1), front)) : Yes(G.apart(K.plot(ts, ins, outs, grid)))}
      +pr = {pair_in(ts, K.left(has_a(ts, compressor()), has_a(ts, presser()), two), K.right(has_a(ts, compressor()), has_a(ts, presser()), two), K.apart_print(ts, ins, outs, grid, ap)) : Twain(ts)}
      +one = {L.within(ins, 0n, S.nth_rate(bs, 0n)) && L.enough(ins, 0n, L.use(q, 0n)) : Bool}
      +oth = {L.within(ins, 2n, S.nth_rate(bs, 2n)) && L.enough(ins, 2n, L.use(q, 2n)) : Bool}
      +s1 = {K.right(one, oth && L.supplied_ok(1n, 3n, ins, q), sup) : Yes(oth && L.supplied_ok(1n, 3n, ins, q))}
      ended(Nat.is_le(12n, F.area_of(b)), F.area_of(b), {==}, small =>
        final(ts, ins, outs, grid, K.left(B.some_outlet(outs), G2, p1),
          K.linked(grid, ts, K.granted(B.some_link(grid), L.needs_power(ts), pair_power(ts, pr), K.left(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4)), K.right(P.distinct(grid), L.all_nodes(grid, ts), p5)),
          pr, K.supply(ins, ts, q, 0n, ok, used(w, want), K.left(one, oth && L.supplied_ok(1n, 3n, ins, q), sup)), K.supply(ins, ts, q, 2n, ok, used_pods(w, want), K.left(oth, L.supplied_ok(1n, 3n, ins, q), s1)),
          K.left(L.outlets_ok(outs, ts, b), G4, p3), ap, small))
