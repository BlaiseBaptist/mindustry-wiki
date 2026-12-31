import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./FloorRoom.bend as R
import ./FluidClock.bend as C
import ./FluidMade.bend as Md
import ./FluidOne.bend as O
import ./FluidRoom.bend as X
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenPour.bend as Gp
import ./GenWetRecipes.bend as Rs
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# No print that makes slag has fewer than 4 tiles, and none that makes oil or
# cryofluid fewer than 8, in any number of copies. This follows from the rules a
# print must keep (GenPour.legal and plumbed): a maker, a power node of its own, a
# block where the items come in and a pipe where the liquid leaves. How well the
# print keeps up plays no part. Written by explore/fluids/proof/pre.py from size.src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The maker ----

def is_true(b: Bool, h: Yes(Bool.not(Bool.xor(b, True{})))) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), M.clash(h))

def Fine(+k: G.Maker, +s: Nat) -> Data:
  M.Both(Yes(Nat.is_eq(G.maker_size(k), s)), Yes(G.power_of(k)))

def pick_fine(+a: Bool, +b: Bool, +c: Bool, +d: Bool, +e: Bool, +h: Yes((a && (b && (c && (Bool.not(Bool.xor(d, True{})) && e)))) || False{})) -> M.Both(Yes(b), Yes(d)):
  +i = {Z.right(a, b && (c && (Bool.not(Bool.xor(d, True{})) && e)), Z.or_out(a && (b && (c && (Bool.not(Bool.xor(d, True{})) && e))), h)) : Yes(b && (c && (Bool.not(Bool.xor(d, True{})) && e)))}
  (Z.left(b, c && (Bool.not(Bool.xor(d, True{})) && e), i), is_true(d, Z.left(Bool.not(Bool.xor(d, True{})), e, Z.right(c, Bool.not(Bool.xor(d, True{})) && e, Z.right(b, c && (Bool.not(Bool.xor(d, True{})) && e), i)))))

def fine_of(z: C.Brew, k: G.Maker, h: Yes(L.one_of(G.makers_of(Md.recipe(z)), k))) -> Fine(k, O.size(z)):
  match z k:
    case C.Slag{} G.Maker{a0, +a1, a2, +a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      pick_fine(Nat.is_eq(a0, 11n), Nat.is_eq(a1, 1n), Nat.is_eq(a2, 110n), a3, Nat.is_eq(a4, 10n) && (U32.is_eq(a5, 53687092) && (U32.is_eq(a6, 536870912) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [1n, 0n]) && (Nat.is_eq(a10, 1n) && Nat.is_eq(a11, 0n))))))), h)
    case C.Oil{} G.Maker{a0, +a1, a2, +a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      pick_fine(Nat.is_eq(a0, 14n), Nat.is_eq(a1, 2n), Nat.is_eq(a2, 65n), a3, Nat.is_eq(a4, 20n) && (U32.is_eq(a5, 26843546) && (U32.is_eq(a6, 536870912) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [1n, 0n]) && (Nat.is_eq(a10, 1n) && Nat.is_eq(a11, 0n))))))), h)
    case C.Cryo{} G.Maker{a0, +a1, a2, +a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      pick_fine(Nat.is_eq(a0, 8n), Nat.is_eq(a1, 2n), Nat.is_eq(a2, 165n), a3, Nat.is_eq(a4, 120n) && (U32.is_eq(a5, 8947849) && (U32.is_eq(a6, 1073741824) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [1n, 0n]) && (Nat.is_eq(a10, 1n) && Nat.is_eq(a11, 0n))))))), h)

def sides(ts: +List<G.Tile>, +z: C.Brew, +kn: Yes(L.all_known(ts, Md.recipe(z)))) -> Yes(X.all_sided(ts, O.size(z))):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.both(Nat.is_eq(G.maker_size(k), O.size(z)), X.all_sided(r, O.size(z)), M.fst(Yes(Nat.is_eq(G.maker_size(k), O.size(z))), Yes(G.power_of(k)), fine_of(z, k, Z.left(L.one_of(G.makers_of(Md.recipe(z)), k), L.set_ok(item, Md.recipe(z)), Z.left(L.one_of(G.makers_of(Md.recipe(z)), k) && L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn)))), sides(r, z, Z.right(L.one_of(G.makers_of(Md.recipe(z)), k) && L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn)))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))

def powers(ts: +List<G.Tile>, +z: C.Brew, +kn: Yes(L.all_known(ts, Md.recipe(z))), +some: Yes(Nat.is_lt(0n, L.makers(ts)))) -> M.Both(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts))):
  match ts:
    case Nil{}:
      Empty.absurd(M.Both(T.Le(1n, 0n), Yes(False{})), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      (A.zero_le(X.held(0n, r)), Z.or_a(G.power_of(k), L.needs_power(r), M.snd(Yes(Nat.is_eq(G.maker_size(k), O.size(z))), Yes(G.power_of(k)), fine_of(z, k, Z.left(L.one_of(G.makers_of(Md.recipe(z)), k), L.set_ok(item, Md.recipe(z)), Z.left(L.one_of(G.makers_of(Md.recipe(z)), k) && L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn))))))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Node{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Large{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Conveyor{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Titanium{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Armored{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Plastanium{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Junction{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Bridge{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Phase{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Sorter{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Inverted{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Router{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Distributor{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Overflow{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Underflow{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Unloader{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Driver{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Void{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, Md.recipe(z)), L.all_known(r, Md.recipe(z)), kn), some))))

# The box is at least as wide and as high as the maker.
def Roomy(+b: B.Bounds, +s: Nat) -> Data:
  M.Both(T.Le(s, X.wide(b)), T.Le(s, X.high(b)))

def lies_wide(t: R.Sq, +s: Nat, +w: Nat, +h: Nat, +side: Yes(R.side_is(t, s)), +o: Yes(R.lies(t, w, h))) -> M.Both(T.Le(s, w), T.Le(s, h)):
  match t:
    case R.Sq{+x, +y, +n}:
      %A.eq_of_is_eq(n, s, side) : M.Both(T.Le(_, w), T.Le(_, h))
      (A.le_trans(n, Nat.add(x, n), w, A.le_add_l(x, n), Z.left(Nat.is_le(Nat.add(x, n), w), Nat.is_le(Nat.add(y, n), h), o)),
        A.le_trans(n, Nat.add(y, n), h, A.le_add_l(y, n), Z.right(Nat.is_le(Nat.add(x, n), w), Nat.is_le(Nat.add(y, n), h), o)))

def side_sq(b: B.Bounds, +k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +s: Nat, h: Yes(Nat.is_eq(G.maker_size(k), s))) -> Yes(R.side_is(X.sq(b, G.Tile{G.Factory{k}, x, y, rot, item, to, links}), s)):
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      h

def roomy(ts: +List<G.Tile>, +s: Nat, +b: B.Bounds, +i: Yes(X.all_in(ts, b)), +y0: Yes(X.all_sided(ts, s)), +some: Yes(Nat.is_lt(0n, L.makers(ts)))) -> Roomy(b, s):
  match ts:
    case Nil{}:
      Empty.absurd(Roomy(b, s), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      lies_wide(X.sq(b, G.Tile{G.Factory{k}, x, y, rot, item, to, links}), s, X.wide(b), X.high(b), side_sq(b, k, x, y, rot, item, to, links, s, Z.left(Nat.is_eq(G.maker_size(k), s), X.all_sided(r, s), y0)), X.sq_lies(b, G.Tile{G.Factory{k}, x, y, rot, item, to, links}, Z.left(X.in_box(b, G.Tile{G.Factory{k}, x, y, rot, item, to, links}), X.all_in(r, b), i)))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Node{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Large{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Conveyor{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Titanium{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Armored{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Plastanium{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Junction{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Bridge{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Phase{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Sorter{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Inverted{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Router{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Distributor{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Overflow{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Underflow{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Unloader{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Driver{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      roomy(r, s, b, Z.right(X.in_box(b, G.Tile{G.Void{}, x, y, rot, item, to, links}), X.all_in(r, b), i), y0, some)

# ---- The pipe ----

# Without a pipe no liquid leaves.
def undrained(ts: +List<G.Tile>, +wet: +List<W.Jet>, +solid: +List<G.Tile>, +d: P.Outlet, +some: Yes(Nat.is_lt(0n, L.makers(ts))), +h: Yes(Gp.all_drained(ts, wet, Nil{}, solid, d, W.Nothing{}))) -> Empty:
  match ts:
    case Nil{}:
      M.clash(some)
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      M.clash(Z.left(False{}, Gp.all_drained(r, wet, Nil{}, solid, d, W.Nothing{}), h))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      undrained(r, wet, solid, d, some, h)

def piped(ps: +List<W.Pipes>, +dry: G.Design, +ss: +List<W.Source>, d: P.Outlet, +some: Yes(Nat.is_lt(0n, L.makers(G.tiles_of(dry)))), h: Yes(Gp.drained(Gp.Well{W.Wet{dry, ps, ss}, d}))) -> Yes(Nat.is_lt(0n, List.length(&2, W.Pipes, ps))):
  match ps d:
    case Nil{} P.Outlet{+x, +y, +dir}:
      Empty.absurd(Yes(False{}), undrained(G.tiles_of(dry), Gp.drink_jets(ss, Nil{}), G.tiles_of(dry), P.Outlet{x, y, dir}, some,
        Z.right(B.looks_out(W.box(W.Wet{dry, Nil{}, ss}), x, y, dir), Gp.all_drained(G.tiles_of(dry), Gp.drink_jets(ss, Nil{}), Nil{}, G.tiles_of(dry), P.Outlet{x, y, dir}, W.Nothing{}), h)))
    case Con{p, r} P.Outlet{+x, +y, +dir}:
      {==}

# ---- The tiles ----

def seven(w: Nat, h: Nat, +a: T.Le(2n, w), +b: T.Le(2n, h), +c: T.Le(7n, Nat.mul(w, h))) -> T.Le(8n, Nat.mul(w, h)):
  match w h:
    case 0n h:
      Empty.absurd(T.Le(8n, 0n), M.clash(a))
    case 1n h:
      Empty.absurd(T.Le(8n, Nat.mul(1n, h)), M.clash(a))
    case 2n++i 0n:
      Empty.absurd(T.Le(8n, Nat.mul(2n+i, 0n)), M.clash(b))
    case 2n++i 1n:
      Empty.absurd(T.Le(8n, Nat.mul(2n+i, 1n)), M.clash(b))
    case 2n 2n:
      Empty.absurd(T.Le(8n, 4n), M.clash(c))
    case 2n 3n:
      Empty.absurd(T.Le(8n, 6n), M.clash(c))
    case 3n 2n:
      Empty.absurd(T.Le(8n, 6n), M.clash(c))
    case 2n 4n++j:
      A.mul_le_mul(2n, 2n, 4n, 4n+j, {==}, A.zero_le(j))
    case 3n++i 3n++j:
      A.le_trans(8n, 9n, Nat.mul(3n+i, 3n+j), {==}, A.mul_le_mul(3n, 3n+i, 3n, 3n+j, A.zero_le(i), A.zero_le(j)))
    case 4n++i 2n:
      A.mul_le_mul(4n, 4n+i, 2n, 2n, A.zero_le(i), {==})

# What a print of 1 or 2 tiles a side takes with three tiles more.
def least(z: C.Brew) -> Nat:
  match z:
    case C.Slag{}:
      4n
    case C.Oil{}:
      8n
    case C.Cryo{}:
      8n

def enough(z: C.Brew, +w: Nat, +h: Nat, +a: T.Le(O.size(z), w), +b: T.Le(O.size(z), h), +c: T.Le(Nat.add(Nat.mul(O.size(z), O.size(z)), 3n), Nat.mul(w, h))) -> T.Le(least(z), Nat.mul(w, h)):
  match z:
    case C.Slag{}:
      c
    case C.Oil{}:
      seven(w, h, a, b, c)
    case C.Cryo{}:
      seven(w, h, a, b, c)

def summed(+s: Nat, +ts: +List<G.Tile>, +ps: +List<W.Pipes>, +area: Nat, +y: Yes(X.all_sided(ts, s)), +a: T.Le(1n, X.held(0n, ts)), +b: T.Le(1n, X.held(1n, ts)), +c: T.Le(1n, X.held(2n, ts)), +p: T.Le(1n, X.mass(W.feet(ps))), +o: T.Le(Nat.add(X.mass(W.feet(ps)), X.mass(ts)), area)) ->
    T.Le(Nat.add(Nat.mul(s, s), 3n), area):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{3n}}, T.V{1n}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.K{1n}, T.V{4n}}, T.Claim{T.K{1n}, T.V{5n}}, T.Claim{T.K{1n}, T.V{6n}}, T.Claim{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}, T.V{7n}}, T.Claim{T.Plus{T.V{6n}, T.V{7n}}, T.V{1n}}], [Nat.mul(s, s), area, Nat.mul(1n, Nat.mul(s, s)), Nat.mul(X.held(0n, ts), Nat.mul(s, s)), X.held(1n, ts), X.held(2n, ts), X.mass(W.feet(ps)), X.mass(ts)], (A.mul_le_mul_r(1n, X.held(0n, ts), Nat.mul(s, s), a), (A.le_of_eq(Nat.mul(s, s), Nat.mul(1n, Nat.mul(s, s)), Equal.sym(Nat, Nat.mul(1n, Nat.mul(s, s)), Nat.mul(s, s), A.one_mul(Nat.mul(s, s)))), (b, (c, (p, (X.counted(ts, s, y), (o, Unit{}))))))), {==})

def used(+p: Nat, w: Rate.Rate, +h: Yes(Nat.is_lt(0n, Rate.num(w)))) -> Yes(Nat.is_lt(0n, Rate.num(L.times(Rate.Rate{1n, p}, w)))):
  match w:
    case Rate.Rate{+n, +q}:
      %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : Yes(Nat.is_lt(0n, _))
      h

def shared_pos(w: Rate.Rate, +k: Nat, h: Yes(Nat.is_lt(0n, Rate.num(w)))) -> Yes(Nat.is_lt(0n, Rate.num(M.share(w, k)))):
  match w:
    case Rate.Rate{n, p}:
      h

# Of a copy's item the recipe needs some, and it comes in.
def needs(z: C.Brew, +w: Rate.Rate, +bs: +List<Rate.Rate>, +want: Yes(Nat.is_lt(0n, Rate.num(w)))) -> Yes(Nat.is_lt(0n, Rate.num(L.use(L.Request{Md.recipe(z), w, bs}, 0n)))):
  match z:
    case C.Slag{}:
      used(1n, w, want)
    case C.Oil{}:
      used(5n, w, want)
    case C.Cryo{}:
      used(23n, w, want)

def comes(z: C.Brew, +w: Rate.Rate, +bs: +List<Rate.Rate>, +ins: +List<G.Inlet>, +h: Yes(L.supplied_ok(G.kinds_of(Md.recipe(z)), 0n, ins, L.Request{Md.recipe(z), w, bs}))) -> Yes(L.within(ins, 0n, S.nth_rate(bs, 0n)) && L.enough(ins, 0n, L.use(L.Request{Md.recipe(z), w, bs}, 0n))):
  match z:
    case C.Slag{}:
      Z.left(L.within(ins, 0n, S.nth_rate(bs, 0n)) && L.enough(ins, 0n, L.use(L.Request{Md.recipe(C.Slag{}), w, bs}, 0n)), L.supplied_ok(1n, 1n, ins, L.Request{Md.recipe(C.Slag{}), w, bs}), h)
    case C.Oil{}:
      Z.left(L.within(ins, 0n, S.nth_rate(bs, 0n)) && L.enough(ins, 0n, L.use(L.Request{Md.recipe(C.Oil{}), w, bs}, 0n)), L.supplied_ok(1n, 1n, ins, L.Request{Md.recipe(C.Oil{}), w, bs}), h)
    case C.Cryo{}:
      Z.left(L.within(ins, 0n, S.nth_rate(bs, 0n)) && L.enough(ins, 0n, L.use(L.Request{Md.recipe(C.Cryo{}), w, bs}, 0n)), L.supplied_ok(1n, 1n, ins, L.Request{Md.recipe(C.Cryo{}), w, bs}), h)

def node_there(+ts: +List<G.Tile>, n: Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Yes(Z.has(1n, ts, x, y))>>) -> T.Le(1n, X.held(1n, ts)):
  (+x, n1) = n
  (+y, +h) = n1
  X.there(ts, 1n, x, y, h)

def port_there(+ins: +List<G.Inlet>, +ts: +List<G.Tile>, +b: B.Bounds, s: Z.Source(ins, ts, b, 0n)) -> T.Le(1n, X.held(2n, ts)):
  (+x, s1) = s
  (+y, s2) = s1
  (+f, s3) = s2
  (h, s4) = s3
  (+at, out) = s4
  X.there(ts, 2n, x, y, at)

# One print: dry its blocks, ps its pipes.
def print_least(+z: C.Brew, +w: Rate.Rate, +bs: +List<Rate.Rate>, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +ps: +List<W.Pipes>, +ss: +List<W.Source>, +ds: +List<W.Drink>, +d: P.Outlet,
  +want: Yes(Nat.is_lt(0n, Rate.num(w))), +laid: Yes(W.laid(ds, W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss})), +off: Yes(Gp.drained(Gp.Well{W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss}, d})), +h: Yes(Gp.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.Request{Md.recipe(z), w, bs}))) -> T.Le(least(z), F.area_of(W.around_all(ps, L.bounds(ts)))):
  +rec = {Md.recipe(z) : G.Recipe}
  +q = {L.Request{Md.recipe(z), w, bs} : L.Request}
  +b = {L.bounds(ts) : B.Bounds}
  +sup = {L.supplied_ok(G.kinds_of(rec), 0n, ins, q) : Bool}
  +front = {Z.left(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h) : Yes(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}))}
  +rest = {Z.right(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h) : Yes(Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup)}
  +kn = {Z.left(L.all_known(ts, rec), G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), front) : Yes(L.all_known(ts, rec))}
  +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
  +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
  +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
  +G2 = {L.inlets_ok(ins, rec, ts, b) && G3 : Bool}
  +G1 = {Bool.not(B.some_outlet(outs)) && G2 : Bool}
  +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
  +p0 = {Z.right(B.box_ok(b), G0, Z.left(Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q), sup, rest)) : Yes(G0)}
  +p1 = {Z.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
  +p2 = {Z.right(Bool.not(B.some_outlet(outs)), G2, p1) : Yes(G2)}
  +p3 = {Z.right(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(G3)}
  +p4 = {Z.right(L.outlets_ok(outs, ts, b), G4, p3) : Yes(G4)}
  +p5 = {Z.right(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4) : Yes(G5)}
  +some = {Z.left(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(Nat.is_lt(0n, L.makers(ts)))}
  +sd = {sides(ts, z, kn) : Yes(X.all_sided(ts, O.size(z)))}
  +pw = {powers(ts, z, kn, some) : M.Both(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)))}
  +node = {node_there(ts, Z.linked(grid, ts, Z.granted(B.some_link(grid), L.needs_power(ts), M.snd(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)), pw), Z.left(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4)), Z.right(P.distinct(grid), L.all_nodes(grid, ts), p5))) : T.Le(1n, X.held(1n, ts))}
  +port = {port_there(ins, ts, b, Z.supply(ins, ts, q, 0n, Z.left(L.inlets_ok(ins, rec, ts, b), G3, p2), needs(z, w, bs, want), comes(z, w, bs, ins, Z.right(Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q), sup, rest)))) : T.Le(1n, X.held(2n, ts))}
  +A2 = {G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), G.places_of(G.site(G.Design{G.Layout{wide, high, ts}, ins, outs, grid})))) : Bool}
  +A1 = {(A2 && W.links_ok(ps, ps)) && W.drinks_ok(ds, ss, ps, ts, W.around_all(ps, L.bounds(ts))) : Bool}
  +ap = {Z.left(A2, W.links_ok(ps, ps), Z.left(A2 && W.links_ok(ps, ps), W.drinks_ok(ds, ss, ps, ts, W.around_all(ps, L.bounds(ts))), Z.right(B.box_ok(W.around_all(ps, L.bounds(ts))) && W.ports_out(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, W.around_all(ps, L.bounds(ts))), A1, laid))) : Yes(A2)}
  +ld = {G.leads(ins, G.shift(ts), G.tlen(G.shift(ts))) : G.Leads}
  +dr = {G.drains(outs, G.shift(ts)) : G.Drains}
  +all = {X.whole(ps, ts, List.append(&2, G.Tile, G.extra_of(ld), List.append(&2, G.Tile, G.drain_extra(dr), List.append(&2, G.Tile, G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr)))), ap) : T.Le(Nat.add(X.mass(W.feet(ps)), X.mass(ts)), F.area_of(W.around_all(ps, L.bounds(ts))))}
  +sum = {summed(O.size(z), ts, ps, F.area_of(W.around_all(ps, L.bounds(ts))), sd, M.fst(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)), pw), node, port, X.one_pipe(ps, piped(ps, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ss, d, some, off)), all) : T.Le(Nat.add(Nat.mul(O.size(z), O.size(z)), 3n), F.area_of(W.around_all(ps, L.bounds(ts))))}
  +rm = {roomy(ts, O.size(z), W.around_all(ps, L.bounds(ts)), X.tiles_in(ps, ts, L.bounds(ts), X.in_bounds(ts)), sd, some) : Roomy(W.around_all(ps, L.bounds(ts)), O.size(z))}
  %X.area_is(W.around_all(ps, L.bounds(ts))) : T.Le(least(z), _)
  enough(z, X.wide(W.around_all(ps, L.bounds(ts))), X.high(W.around_all(ps, L.bounds(ts))), M.fst(T.Le(O.size(z), X.wide(W.around_all(ps, L.bounds(ts)))), T.Le(O.size(z), X.high(W.around_all(ps, L.bounds(ts)))), rm), M.snd(T.Le(O.size(z), X.wide(W.around_all(ps, L.bounds(ts)))), T.Le(O.size(z), X.high(W.around_all(ps, L.bounds(ts)))), rm),
    (%Equal.sym(Nat, Nat.mul(X.wide(W.around_all(ps, L.bounds(ts))), X.high(W.around_all(ps, L.bounds(ts)))), F.area_of(W.around_all(ps, L.bounds(ts))), X.area_is(W.around_all(ps, L.bounds(ts)))) : T.Le(Nat.add(Nat.mul(O.size(z), O.size(z)), 3n), _)
      sum))

# EVERY PRINT THAT MAKES SLAG HAS 4 TILES OR MORE, and every one that makes oil or
# cryofluid 8. n: how many copies share the request, at least one. w: any rate but
# zero. Small and large nodes are allowed.
law any_print:
  for +z: C.Brew
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +there: +List<Rate.Rate>
  for d: Gp.Well
  for +n: Nat
  for +want: Yes(Nat.is_lt(0n, Rate.num(w)))
  for h: Gp.works(W.Order{L.Request{Md.recipe(z), w, bs}, Md.drinks(z), there}, d, n)
  Yes(Nat.is_le(least(z), Gp.area(d)))

def any_print(z, w, bs, there, d, n, want, h):
  match d:
    case Gp.Well{W.Wet{G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}, +ps, +ss}, +dr}:
      (+pl, more) = h
      (+lg, keeps) = more
      +k = {Nat.sub(n, 1n) : Nat}
      +x = {W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss} : W.Wet}
      +E1 = {W.enough(Md.drinks(z), ss, there, M.share(w, k), k) : Bool}
      +E2 = {Rate.is_le(M.share(w, k), W.most()) : Bool}
      +a = {Z.left(W.laid(Md.drinks(z), x) && E1, Gp.drained(Gp.Well{x, dr}) && E2, pl) : Yes(W.laid(Md.drinks(z), x) && E1)}
      +c = {Z.right(W.laid(Md.drinks(z), x) && E1, Gp.drained(Gp.Well{x, dr}) && E2, pl) : Yes(Gp.drained(Gp.Well{x, dr}) && E2)}
      print_least(z, M.share(w, k), L.shares(bs, k), wide, high, ts, ins, outs, grid, ps, ss, Md.drinks(z), dr, shared_pos(w, k, want), Z.left(W.laid(Md.drinks(z), x), E1, a), Z.left(Gp.drained(Gp.Well{x, dr}), E2, c), lg)
