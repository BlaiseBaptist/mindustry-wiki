import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorKind.bend as KD
import ./FloorLift.bend as V
import ./FloorMade.bend as D
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSums.bend as U
import ./FloorTick.bend as K
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./PulvDry.bend as Z
import ./Rate.bend as Rate

# WHAT A PRINT DELIVERS WITHOUT THE MACHINES OF AN EMPTY ZONE (dry_ticks, sums).
# FloorTick and FloorFlood count what the machines can make that something hands
# to. The two machines of a zone as in PulvDry never get anything, so they don't
# count either. Written by dryFlood.py from those two files and dryFlood.inc.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- The marks without the zone ----

def cross_one(out: Bool, a: W.Mark) -> W.Mark:
  match out:
    case True{}:
      a
    case False{}:
      W.Lone{}

def crossed(ms: +List<W.Mark>, +i: Nat, +zo: Z.Zone) -> +List<W.Mark>:
  match ms:
    case Nil{}:
      Nil{}
    case Con{a, r}:
      cross_one(Z.off_two(zo, Some{i}), a) <> crossed(r, 1n+i, zo)

# An empty machine can't start.
def idle_pays(c: G.Cell, +n: Nat, +k: FF.Orb, +g: Nat, y: Yes(Z.idle(c, g))) -> Yes(V.pays(c, n, k)):
  match c:
    case G.Craft{+m, +held, +p, turn}:
      +a = {Bool.not(G.needed(G.nth0(G.needs_of(m), g))) : Bool}
      +b = {Bool.not(G.affords(held, G.needs_of(m))) : Bool}
      T.or_l(b, Nat.is_eq(n, D.count(k)), R.and_r(a, b, R.and_l(Bool.and(a, b), Z.unmoved(m, p), R.and_r(Z.zero(held), Bool.and(Bool.and(a, b), Z.unmoved(m, p)), y))))
#for C=G.Belt{+load, +low, +nap} | C=G.Held{+it, +fr, +gt, +ag, +ts} | C=G.Lanes{+sn, +e1, +n1, +w1, +s1} | C=G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} | C=G.Flips{+e1, +n1, +w1, +s1} | C=G.Lift{+tm, +ls, +pp} | C=G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} | C=G.Still{}
    case <C>:
      {==}
#end

def zone_idle(+cs: +List<G.Cell>, +zo: Z.Zone, +g: Nat, +i: Nat, +e: {Z.off_two(zo, Some{i}) == False{} : Bool}, +gd: Yes(Z.good(cs, zo, g))) -> Yes(Z.idle_at(List.get(&2, G.Cell, cs, i), g)):
  +g1 = {Z.all_fine(cs, 0n, zo, g) : Bool}
  +g2 = {Z.blank_at(List.get(&2, G.Cell, cs, Z.hub_of(zo)), zo) : Bool}
  +g3 = {Z.idle_at(List.get(&2, G.Cell, cs, Z.left_of(zo)), g) : Bool}
  +g4 = {Z.idle_at(List.get(&2, G.Cell, cs, Z.right_of(zo)), g) : Bool}
  +y = {R.and_r(g2, Bool.and(g3, g4), R.and_r(g1, Bool.and(g2, Bool.and(g3, g4)), gd)) : Yes(Bool.and(g3, g4))}
  Z.two_idle(Nat.is_eq(i, Z.left_of(zo)), Nat.is_eq(i, Z.right_of(zo)), i, Z.left_of(zo), Z.right_of(zo), cs, g, {==}, {==}, (%Equal.sym(Bool, Z.off_two(zo, Some{i}), False{}, e) : Yes(Bool.not(_)); {==}), R.and_l(g3, g4, y), R.and_r(g3, g4, y))

def cross_pays(out: Bool, +a: W.Mark, +m: G.Plant, +cs: +List<G.Cell>, +i: Nat, +g: Nat, +c: G.Cell, +k: FF.Orb, +zo: Z.Zone, +o: {Z.off_two(zo, Some{i}) == out : Bool}, +e: {List.get(&2, G.Cell, cs, i) == Some{c} : Maybe<&2, G.Cell>}, +y: Yes(W.says(a, m, cs, i, g)), +gd: Yes(Z.good(cs, zo, g))) ->
    Yes(V.pays(c, Nat.mul(D.count(k), W.one(cross_one(out, a))), k)):
  match out:
    case True{}:
      K.mark_pays(a, m, cs, i, g, c, k, e, y)
    case False{}:
      idle_pays(c, Nat.mul(D.count(k), 0n), k, g, (%e : Yes(Z.idle_at(_, g)); zone_idle(cs, zo, g, i, o, gd)))

# j: the place of the mark counted from i0 on.
def nth_dry(ms: +List<W.Mark>, j: Nat, +i0: Nat, +m: G.Plant, +cs: +List<G.Cell>, +i: Nat, +g: Nat, +c: G.Cell, +k: FF.Orb, +zo: Z.Zone, +s: {Nat.add(j, i0) == i : Nat}, +e: {List.get(&2, G.Cell, cs, i) == Some{c} : Maybe<&2, G.Cell>},
  +y: Yes(W.all_say(ms, m, cs, i0, g)), +gd: Yes(Z.good(cs, zo, g))) -> Yes(V.pays(c, Nat.mul(D.count(k), D.nth_mark(crossed(ms, i0, zo), j)), k)):
  match ms j:
    case Nil{} j:
      K.may_pays(c, k)
    case Con{+a, +r} 0n:
      +o = {Z.off_two(zo, Some{i0}) : Bool}
      cross_pays(o, a, m, cs, i, g, c, k, zo, (%s : {Z.off_two(zo, Some{_}) == o : Bool}; {==}), e, (%s : Yes(W.says(a, m, cs, _, g)); R.and_l(W.says(a, m, cs, i0, g), W.all_say(r, m, cs, 1n+i0, g), y)), gd)
    case Con{+a, +r} 1n++p:
      nth_dry(r, p, 1n+i0, m, cs, i, g, c, k, zo, Equal.trans(Nat, Nat.add(p, 1n+i0), 1n+Nat.add(p, i0), i, A.add_succ(p, i0), s), e, R.and_r(W.says(a, m, cs, i0, g), W.all_say(r, m, cs, 1n+i0, g), y), gd)

# ---- A tick keeps the zone ----

def to_zone(s: G.State, +zo: Z.Zone, +g: Nat, y: Yes(Z.keeps(W.cells_of(s), zo, g))) -> Yes(Z.keeps(Z.state_cells(s), zo, g)):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

def of_zone(s: G.State, +zo: Z.Zone, +g: Nat, y: Yes(Z.keeps(Z.state_cells(s), zo, g))) -> Yes(Z.keeps(W.cells_of(s), zo, g)):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

def keeps_step(+m: G.Plant, +h: S.Haul, +s: G.State, +zo: Z.Zone, +g: Nat, +az: Yes(Z.alone(m, zo)), +kz: Yes(Z.keeps(W.cells_of(s), zo, g))) -> Yes(Z.keeps(W.cells_of(L.after(m, h, s)), zo, g)):
  of_zone(L.after(m, h, s), zo, g, Z.step_dry(m, h, s, zo, g, az, to_zone(s, zo, g, kz)))

# ---- A visit ----

