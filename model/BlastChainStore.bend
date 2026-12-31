import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraLoop.bend as Lo
import ./PyraOne.bend as On
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# A mixer P that feeds a mixer B next to it, both with crafts of 80 ticks: what waits
# between them, and how far each may be behind the work that was asked. Nothing here is
# about blast compound: it holds for any two kinds with crafts of 80 ticks, where B
# takes one item of P a craft and both hold 10 of an item. BlastChainClock.bend is
# the other half of this. Written by explore/blast/chain/gen_store.py.
#
# y: what waits in P, e: what B holds of it, r: steps left of B's craft, u: 1 while
# B's visit is to come, g: ticks since P last offered what waits (every fifth tick).

# ---- The store between them ----

# While something waits in P, B has enough for 800 ticks.
def Pot(y: Nat, +e: Nat, +r: Nat, +u: Nat, +g: Nat) -> Data:
  match y:
    case 0n:
      Unit
    case 1n+j:
      T.Le(Nat.add(800n, u), Nat.add(Nat.mul(80n, e), Nat.add(r, Nat.add(1n, g))))

# B gets one more.
def pot_more(y: Nat, +e: Nat, +r: Nat, +u: Nat, +g: Nat, h: Pot(y, e, r, u, g)) -> Pot(y, 1n+e, r, u, g):
  match y:
    case 0n:
      Unit{}
    case 1n++j:
      +k = h
      T.lin(T.Claim{T.Plus{T.K{800n}, T.V{0n}}, T.Plus{T.Times{80n, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, [T.Claim{T.Plus{T.K{800n}, T.V{0n}}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}], [u, e, r, g], (k, Unit{}), {==})

# B's visit without a step.
def pot_rest(y: Nat, +e: Nat, +r: Nat, +g: Nat, h: Pot(y, e, r, 1n, g)) -> Pot(y, e, r, 0n, g):
  match y:
    case 0n:
      Unit{}
    case 1n++j:
      +k = h
      T.lin(T.Claim{T.Plus{T.K{800n}, T.K{0n}}, T.Plus{T.Times{80n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}}, [T.Claim{T.Plus{T.K{800n}, T.K{1n}}, T.Plus{T.Times{80n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}}], [e, r, g], (k, Unit{}), {==})

# B's visit with a step.
def pot_on(y: Nat, +e: Nat, +r: Nat, +g: Nat, h: Pot(y, e, r, 1n, g)) -> Pot(y, e, A.pred(r), 0n, g):
  match y:
    case 0n:
      Unit{}
    case 1n++j:
      +k = h
      T.lin(T.Claim{T.Plus{T.K{800n}, T.K{0n}}, T.Plus{T.Times{80n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}}, [T.Claim{T.Plus{T.K{800n}, T.K{1n}}, T.Plus{T.Times{80n, T.V{0n}}, T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{2n}}}}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}], [e, A.pred(r), g, r], (k, (Lo.pred_up(r), Unit{})), {==})

# B's visit that ends a craft.
def pot_over(y: Nat, +e: Nat, +g: Nat, h: Pot(y, e, 0n, 1n, g), +e1: T.Le(1n, e)) -> Pot(y, Nat.sub(e, 1n), 79n, 0n, g):
  match y:
    case 0n:
      Unit{}
    case 1n++j:
      +k = h
      T.lin(T.Claim{T.Plus{T.K{800n}, T.K{0n}}, T.Plus{T.Times{80n, T.V{0n}}, T.Plus{T.K{79n}, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.K{722n}, T.Plus{T.Plus{T.Times{78n, T.V{0n}}, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{722n}, T.Plus{T.Plus{T.Times{78n, T.V{0n}}, T.V{1n}}, T.Times{2n, T.V{2n}}}}, [T.Claim{T.K{724n}, T.Plus{T.Plus{T.Times{76n, T.V{0n}}, T.V{1n}}, T.Times{4n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{724n}, T.Plus{T.Plus{T.Times{76n, T.V{0n}}, T.V{1n}}, T.Times{4n, T.V{2n}}}}, [T.Claim{T.K{726n}, T.Plus{T.Plus{T.Times{74n, T.V{0n}}, T.V{1n}}, T.Times{6n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{726n}, T.Plus{T.Plus{T.Times{74n, T.V{0n}}, T.V{1n}}, T.Times{6n, T.V{2n}}}}, [T.Claim{T.K{728n}, T.Plus{T.Plus{T.Times{72n, T.V{0n}}, T.V{1n}}, T.Times{8n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{728n}, T.Plus{T.Plus{T.Times{72n, T.V{0n}}, T.V{1n}}, T.Times{8n, T.V{2n}}}}, [T.Claim{T.K{730n}, T.Plus{T.Plus{T.Times{70n, T.V{0n}}, T.V{1n}}, T.Times{10n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{730n}, T.Plus{T.Plus{T.Times{70n, T.V{0n}}, T.V{1n}}, T.Times{10n, T.V{2n}}}}, [T.Claim{T.K{732n}, T.Plus{T.Plus{T.Times{68n, T.V{0n}}, T.V{1n}}, T.Times{12n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{732n}, T.Plus{T.Plus{T.Times{68n, T.V{0n}}, T.V{1n}}, T.Times{12n, T.V{2n}}}}, [T.Claim{T.K{734n}, T.Plus{T.Plus{T.Times{66n, T.V{0n}}, T.V{1n}}, T.Times{14n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{734n}, T.Plus{T.Plus{T.Times{66n, T.V{0n}}, T.V{1n}}, T.Times{14n, T.V{2n}}}}, [T.Claim{T.K{736n}, T.Plus{T.Plus{T.Times{64n, T.V{0n}}, T.V{1n}}, T.Times{16n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{736n}, T.Plus{T.Plus{T.Times{64n, T.V{0n}}, T.V{1n}}, T.Times{16n, T.V{2n}}}}, [T.Claim{T.K{738n}, T.Plus{T.Plus{T.Times{62n, T.V{0n}}, T.V{1n}}, T.Times{18n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{738n}, T.Plus{T.Plus{T.Times{62n, T.V{0n}}, T.V{1n}}, T.Times{18n, T.V{2n}}}}, [T.Claim{T.K{740n}, T.Plus{T.Plus{T.Times{60n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{740n}, T.Plus{T.Plus{T.Times{60n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}}, [T.Claim{T.K{742n}, T.Plus{T.Plus{T.Times{58n, T.V{0n}}, T.V{1n}}, T.Times{22n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{742n}, T.Plus{T.Plus{T.Times{58n, T.V{0n}}, T.V{1n}}, T.Times{22n, T.V{2n}}}}, [T.Claim{T.K{744n}, T.Plus{T.Plus{T.Times{56n, T.V{0n}}, T.V{1n}}, T.Times{24n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{744n}, T.Plus{T.Plus{T.Times{56n, T.V{0n}}, T.V{1n}}, T.Times{24n, T.V{2n}}}}, [T.Claim{T.K{746n}, T.Plus{T.Plus{T.Times{54n, T.V{0n}}, T.V{1n}}, T.Times{26n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{746n}, T.Plus{T.Plus{T.Times{54n, T.V{0n}}, T.V{1n}}, T.Times{26n, T.V{2n}}}}, [T.Claim{T.K{748n}, T.Plus{T.Plus{T.Times{52n, T.V{0n}}, T.V{1n}}, T.Times{28n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{748n}, T.Plus{T.Plus{T.Times{52n, T.V{0n}}, T.V{1n}}, T.Times{28n, T.V{2n}}}}, [T.Claim{T.K{750n}, T.Plus{T.Plus{T.Times{50n, T.V{0n}}, T.V{1n}}, T.Times{30n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{750n}, T.Plus{T.Plus{T.Times{50n, T.V{0n}}, T.V{1n}}, T.Times{30n, T.V{2n}}}}, [T.Claim{T.K{752n}, T.Plus{T.Plus{T.Times{48n, T.V{0n}}, T.V{1n}}, T.Times{32n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{752n}, T.Plus{T.Plus{T.Times{48n, T.V{0n}}, T.V{1n}}, T.Times{32n, T.V{2n}}}}, [T.Claim{T.K{754n}, T.Plus{T.Plus{T.Times{46n, T.V{0n}}, T.V{1n}}, T.Times{34n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{754n}, T.Plus{T.Plus{T.Times{46n, T.V{0n}}, T.V{1n}}, T.Times{34n, T.V{2n}}}}, [T.Claim{T.K{756n}, T.Plus{T.Plus{T.Times{44n, T.V{0n}}, T.V{1n}}, T.Times{36n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{756n}, T.Plus{T.Plus{T.Times{44n, T.V{0n}}, T.V{1n}}, T.Times{36n, T.V{2n}}}}, [T.Claim{T.K{758n}, T.Plus{T.Plus{T.Times{42n, T.V{0n}}, T.V{1n}}, T.Times{38n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{758n}, T.Plus{T.Plus{T.Times{42n, T.V{0n}}, T.V{1n}}, T.Times{38n, T.V{2n}}}}, [T.Claim{T.K{760n}, T.Plus{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Times{40n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{760n}, T.Plus{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Times{40n, T.V{2n}}}}, [T.Claim{T.K{762n}, T.Plus{T.Plus{T.Times{38n, T.V{0n}}, T.V{1n}}, T.Times{42n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{762n}, T.Plus{T.Plus{T.Times{38n, T.V{0n}}, T.V{1n}}, T.Times{42n, T.V{2n}}}}, [T.Claim{T.K{764n}, T.Plus{T.Plus{T.Times{36n, T.V{0n}}, T.V{1n}}, T.Times{44n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{764n}, T.Plus{T.Plus{T.Times{36n, T.V{0n}}, T.V{1n}}, T.Times{44n, T.V{2n}}}}, [T.Claim{T.K{766n}, T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.V{1n}}, T.Times{46n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{766n}, T.Plus{T.Plus{T.Times{34n, T.V{0n}}, T.V{1n}}, T.Times{46n, T.V{2n}}}}, [T.Claim{T.K{768n}, T.Plus{T.Plus{T.Times{32n, T.V{0n}}, T.V{1n}}, T.Times{48n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{768n}, T.Plus{T.Plus{T.Times{32n, T.V{0n}}, T.V{1n}}, T.Times{48n, T.V{2n}}}}, [T.Claim{T.K{770n}, T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Times{50n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{770n}, T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Times{50n, T.V{2n}}}}, [T.Claim{T.K{772n}, T.Plus{T.Plus{T.Times{28n, T.V{0n}}, T.V{1n}}, T.Times{52n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{772n}, T.Plus{T.Plus{T.Times{28n, T.V{0n}}, T.V{1n}}, T.Times{52n, T.V{2n}}}}, [T.Claim{T.K{774n}, T.Plus{T.Plus{T.Times{26n, T.V{0n}}, T.V{1n}}, T.Times{54n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{774n}, T.Plus{T.Plus{T.Times{26n, T.V{0n}}, T.V{1n}}, T.Times{54n, T.V{2n}}}}, [T.Claim{T.K{776n}, T.Plus{T.Plus{T.Times{24n, T.V{0n}}, T.V{1n}}, T.Times{56n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{776n}, T.Plus{T.Plus{T.Times{24n, T.V{0n}}, T.V{1n}}, T.Times{56n, T.V{2n}}}}, [T.Claim{T.K{778n}, T.Plus{T.Plus{T.Times{22n, T.V{0n}}, T.V{1n}}, T.Times{58n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{778n}, T.Plus{T.Plus{T.Times{22n, T.V{0n}}, T.V{1n}}, T.Times{58n, T.V{2n}}}}, [T.Claim{T.K{780n}, T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{60n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{780n}, T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{60n, T.V{2n}}}}, [T.Claim{T.K{782n}, T.Plus{T.Plus{T.Times{18n, T.V{0n}}, T.V{1n}}, T.Times{62n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{782n}, T.Plus{T.Plus{T.Times{18n, T.V{0n}}, T.V{1n}}, T.Times{62n, T.V{2n}}}}, [T.Claim{T.K{784n}, T.Plus{T.Plus{T.Times{16n, T.V{0n}}, T.V{1n}}, T.Times{64n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{784n}, T.Plus{T.Plus{T.Times{16n, T.V{0n}}, T.V{1n}}, T.Times{64n, T.V{2n}}}}, [T.Claim{T.K{786n}, T.Plus{T.Plus{T.Times{14n, T.V{0n}}, T.V{1n}}, T.Times{66n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{786n}, T.Plus{T.Plus{T.Times{14n, T.V{0n}}, T.V{1n}}, T.Times{66n, T.V{2n}}}}, [T.Claim{T.K{788n}, T.Plus{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Times{68n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{788n}, T.Plus{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Times{68n, T.V{2n}}}}, [T.Claim{T.K{790n}, T.Plus{T.Plus{T.Times{10n, T.V{0n}}, T.V{1n}}, T.Times{70n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{790n}, T.Plus{T.Plus{T.Times{10n, T.V{0n}}, T.V{1n}}, T.Times{70n, T.V{2n}}}}, [T.Claim{T.K{792n}, T.Plus{T.Plus{T.Times{8n, T.V{0n}}, T.V{1n}}, T.Times{72n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{792n}, T.Plus{T.Plus{T.Times{8n, T.V{0n}}, T.V{1n}}, T.Times{72n, T.V{2n}}}}, [T.Claim{T.K{794n}, T.Plus{T.Plus{T.Times{6n, T.V{0n}}, T.V{1n}}, T.Times{74n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{794n}, T.Plus{T.Plus{T.Times{6n, T.V{0n}}, T.V{1n}}, T.Times{74n, T.V{2n}}}}, [T.Claim{T.K{796n}, T.Plus{T.Plus{T.Times{4n, T.V{0n}}, T.V{1n}}, T.Times{76n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{796n}, T.Plus{T.Plus{T.Times{4n, T.V{0n}}, T.V{1n}}, T.Times{76n, T.V{2n}}}}, [T.Claim{T.K{798n}, T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.V{1n}}, T.Times{78n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], ({T.lin(T.Claim{T.K{798n}, T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.V{1n}}, T.Times{78n, T.V{2n}}}}, [T.Claim{T.Plus{T.K{800n}, T.K{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.K{0n}, T.Plus{T.K{1n}, T.V{1n}}}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [Nat.sub(e, 1n), g, e], (k, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(798n, Nat.add(Nat.add(Nat.mul(2n, Nat.sub(e, 1n)), g), Nat.mul(78n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(796n, Nat.add(Nat.add(Nat.mul(4n, Nat.sub(e, 1n)), g), Nat.mul(76n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(794n, Nat.add(Nat.add(Nat.mul(6n, Nat.sub(e, 1n)), g), Nat.mul(74n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(792n, Nat.add(Nat.add(Nat.mul(8n, Nat.sub(e, 1n)), g), Nat.mul(72n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(790n, Nat.add(Nat.add(Nat.mul(10n, Nat.sub(e, 1n)), g), Nat.mul(70n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(788n, Nat.add(Nat.add(Nat.mul(12n, Nat.sub(e, 1n)), g), Nat.mul(68n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(786n, Nat.add(Nat.add(Nat.mul(14n, Nat.sub(e, 1n)), g), Nat.mul(66n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(784n, Nat.add(Nat.add(Nat.mul(16n, Nat.sub(e, 1n)), g), Nat.mul(64n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(782n, Nat.add(Nat.add(Nat.mul(18n, Nat.sub(e, 1n)), g), Nat.mul(62n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(780n, Nat.add(Nat.add(Nat.mul(20n, Nat.sub(e, 1n)), g), Nat.mul(60n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(778n, Nat.add(Nat.add(Nat.mul(22n, Nat.sub(e, 1n)), g), Nat.mul(58n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(776n, Nat.add(Nat.add(Nat.mul(24n, Nat.sub(e, 1n)), g), Nat.mul(56n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(774n, Nat.add(Nat.add(Nat.mul(26n, Nat.sub(e, 1n)), g), Nat.mul(54n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(772n, Nat.add(Nat.add(Nat.mul(28n, Nat.sub(e, 1n)), g), Nat.mul(52n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(770n, Nat.add(Nat.add(Nat.mul(30n, Nat.sub(e, 1n)), g), Nat.mul(50n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(768n, Nat.add(Nat.add(Nat.mul(32n, Nat.sub(e, 1n)), g), Nat.mul(48n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(766n, Nat.add(Nat.add(Nat.mul(34n, Nat.sub(e, 1n)), g), Nat.mul(46n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(764n, Nat.add(Nat.add(Nat.mul(36n, Nat.sub(e, 1n)), g), Nat.mul(44n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(762n, Nat.add(Nat.add(Nat.mul(38n, Nat.sub(e, 1n)), g), Nat.mul(42n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(760n, Nat.add(Nat.add(Nat.mul(40n, Nat.sub(e, 1n)), g), Nat.mul(40n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(758n, Nat.add(Nat.add(Nat.mul(42n, Nat.sub(e, 1n)), g), Nat.mul(38n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(756n, Nat.add(Nat.add(Nat.mul(44n, Nat.sub(e, 1n)), g), Nat.mul(36n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(754n, Nat.add(Nat.add(Nat.mul(46n, Nat.sub(e, 1n)), g), Nat.mul(34n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(752n, Nat.add(Nat.add(Nat.mul(48n, Nat.sub(e, 1n)), g), Nat.mul(32n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(750n, Nat.add(Nat.add(Nat.mul(50n, Nat.sub(e, 1n)), g), Nat.mul(30n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(748n, Nat.add(Nat.add(Nat.mul(52n, Nat.sub(e, 1n)), g), Nat.mul(28n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(746n, Nat.add(Nat.add(Nat.mul(54n, Nat.sub(e, 1n)), g), Nat.mul(26n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(744n, Nat.add(Nat.add(Nat.mul(56n, Nat.sub(e, 1n)), g), Nat.mul(24n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(742n, Nat.add(Nat.add(Nat.mul(58n, Nat.sub(e, 1n)), g), Nat.mul(22n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(740n, Nat.add(Nat.add(Nat.mul(60n, Nat.sub(e, 1n)), g), Nat.mul(20n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(738n, Nat.add(Nat.add(Nat.mul(62n, Nat.sub(e, 1n)), g), Nat.mul(18n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(736n, Nat.add(Nat.add(Nat.mul(64n, Nat.sub(e, 1n)), g), Nat.mul(16n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(734n, Nat.add(Nat.add(Nat.mul(66n, Nat.sub(e, 1n)), g), Nat.mul(14n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(732n, Nat.add(Nat.add(Nat.mul(68n, Nat.sub(e, 1n)), g), Nat.mul(12n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(730n, Nat.add(Nat.add(Nat.mul(70n, Nat.sub(e, 1n)), g), Nat.mul(10n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(728n, Nat.add(Nat.add(Nat.mul(72n, Nat.sub(e, 1n)), g), Nat.mul(8n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(726n, Nat.add(Nat.add(Nat.mul(74n, Nat.sub(e, 1n)), g), Nat.mul(6n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(724n, Nat.add(Nat.add(Nat.mul(76n, Nat.sub(e, 1n)), g), Nat.mul(4n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==}) : T.Le(722n, Nat.add(Nat.add(Nat.mul(78n, Nat.sub(e, 1n)), g), Nat.mul(2n, e)))}, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{}))), {==})

# The next tick.
def pot_tick(y: Nat, +e: Nat, +r: Nat, +g: Nat, h: Pot(y, e, r, 0n, g)) -> Pot(y, e, r, 1n, 1n+g):
  match y:
    case 0n:
      Unit{}
    case 1n++j:
      +k = h
      T.lin(T.Claim{T.Plus{T.K{800n}, T.K{1n}}, T.Plus{T.Times{80n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.Plus{T.K{1n}, T.V{2n}}}}}}, [T.Claim{T.Plus{T.K{800n}, T.K{0n}}, T.Plus{T.Times{80n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}}], [e, r, g], (k, Unit{}), {==})

# P offers one and B takes it.
def pot_drop(q: Nat, +e: Nat, +r: Nat, +u: Nat, +g: Nat, h: Pot(1n+q, e, r, u, g), +g5: T.Le(g, 5n)) -> Pot(q, 1n+e, r, u, 0n):
  match q:
    case 0n:
      Unit{}
    case 1n++j:
      +k = h
      T.lin(T.Claim{T.Plus{T.K{800n}, T.V{0n}}, T.Plus{T.Times{80n, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.K{800n}, T.V{0n}}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Claim{T.V{3n}, T.K{5n}}], [u, e, r, g], (k, (g5, Unit{})), {==})

# B is full.
def pot_full(y: Nat, +e: Nat, +r: Nat, +u: Nat, +g: Nat, +h: T.Le(10n, e), +u1: T.Le(u, 1n)) -> Pot(y, e, r, u, g):
  match y:
    case 0n:
      Unit{}
    case 1n+j:
      T.lin(T.Claim{T.Plus{T.K{800n}, T.V{0n}}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, [T.Claim{T.K{790n}, T.Times{79n, T.V{1n}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [u, e, r, g], ({T.lin(T.Claim{T.K{790n}, T.Times{79n, T.V{0n}}}, [T.Claim{T.K{770n}, T.Times{77n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{770n}, T.Times{77n, T.V{0n}}}, [T.Claim{T.K{750n}, T.Times{75n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{750n}, T.Times{75n, T.V{0n}}}, [T.Claim{T.K{730n}, T.Times{73n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{730n}, T.Times{73n, T.V{0n}}}, [T.Claim{T.K{710n}, T.Times{71n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{710n}, T.Times{71n, T.V{0n}}}, [T.Claim{T.K{690n}, T.Times{69n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{690n}, T.Times{69n, T.V{0n}}}, [T.Claim{T.K{670n}, T.Times{67n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{670n}, T.Times{67n, T.V{0n}}}, [T.Claim{T.K{650n}, T.Times{65n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{650n}, T.Times{65n, T.V{0n}}}, [T.Claim{T.K{630n}, T.Times{63n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{630n}, T.Times{63n, T.V{0n}}}, [T.Claim{T.K{610n}, T.Times{61n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{610n}, T.Times{61n, T.V{0n}}}, [T.Claim{T.K{590n}, T.Times{59n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{590n}, T.Times{59n, T.V{0n}}}, [T.Claim{T.K{570n}, T.Times{57n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{570n}, T.Times{57n, T.V{0n}}}, [T.Claim{T.K{550n}, T.Times{55n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{550n}, T.Times{55n, T.V{0n}}}, [T.Claim{T.K{530n}, T.Times{53n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{530n}, T.Times{53n, T.V{0n}}}, [T.Claim{T.K{510n}, T.Times{51n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{510n}, T.Times{51n, T.V{0n}}}, [T.Claim{T.K{490n}, T.Times{49n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{490n}, T.Times{49n, T.V{0n}}}, [T.Claim{T.K{470n}, T.Times{47n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{470n}, T.Times{47n, T.V{0n}}}, [T.Claim{T.K{450n}, T.Times{45n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{450n}, T.Times{45n, T.V{0n}}}, [T.Claim{T.K{430n}, T.Times{43n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{430n}, T.Times{43n, T.V{0n}}}, [T.Claim{T.K{410n}, T.Times{41n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{410n}, T.Times{41n, T.V{0n}}}, [T.Claim{T.K{390n}, T.Times{39n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{390n}, T.Times{39n, T.V{0n}}}, [T.Claim{T.K{370n}, T.Times{37n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{370n}, T.Times{37n, T.V{0n}}}, [T.Claim{T.K{350n}, T.Times{35n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{350n}, T.Times{35n, T.V{0n}}}, [T.Claim{T.K{330n}, T.Times{33n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{330n}, T.Times{33n, T.V{0n}}}, [T.Claim{T.K{310n}, T.Times{31n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{310n}, T.Times{31n, T.V{0n}}}, [T.Claim{T.K{290n}, T.Times{29n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{290n}, T.Times{29n, T.V{0n}}}, [T.Claim{T.K{270n}, T.Times{27n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{270n}, T.Times{27n, T.V{0n}}}, [T.Claim{T.K{250n}, T.Times{25n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{250n}, T.Times{25n, T.V{0n}}}, [T.Claim{T.K{230n}, T.Times{23n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{230n}, T.Times{23n, T.V{0n}}}, [T.Claim{T.K{210n}, T.Times{21n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{210n}, T.Times{21n, T.V{0n}}}, [T.Claim{T.K{190n}, T.Times{19n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{190n}, T.Times{19n, T.V{0n}}}, [T.Claim{T.K{170n}, T.Times{17n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{170n}, T.Times{17n, T.V{0n}}}, [T.Claim{T.K{150n}, T.Times{15n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{150n}, T.Times{15n, T.V{0n}}}, [T.Claim{T.K{130n}, T.Times{13n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{130n}, T.Times{13n, T.V{0n}}}, [T.Claim{T.K{110n}, T.Times{11n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{110n}, T.Times{11n, T.V{0n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [e], (h, (h, (h, Unit{}))), {==}) : T.Le(30n, Nat.mul(3n, e))}, (h, (h, Unit{}))), {==}) : T.Le(50n, Nat.mul(5n, e))}, (h, (h, Unit{}))), {==}) : T.Le(70n, Nat.mul(7n, e))}, (h, (h, Unit{}))), {==}) : T.Le(90n, Nat.mul(9n, e))}, (h, (h, Unit{}))), {==}) : T.Le(110n, Nat.mul(11n, e))}, (h, (h, Unit{}))), {==}) : T.Le(130n, Nat.mul(13n, e))}, (h, (h, Unit{}))), {==}) : T.Le(150n, Nat.mul(15n, e))}, (h, (h, Unit{}))), {==}) : T.Le(170n, Nat.mul(17n, e))}, (h, (h, Unit{}))), {==}) : T.Le(190n, Nat.mul(19n, e))}, (h, (h, Unit{}))), {==}) : T.Le(210n, Nat.mul(21n, e))}, (h, (h, Unit{}))), {==}) : T.Le(230n, Nat.mul(23n, e))}, (h, (h, Unit{}))), {==}) : T.Le(250n, Nat.mul(25n, e))}, (h, (h, Unit{}))), {==}) : T.Le(270n, Nat.mul(27n, e))}, (h, (h, Unit{}))), {==}) : T.Le(290n, Nat.mul(29n, e))}, (h, (h, Unit{}))), {==}) : T.Le(310n, Nat.mul(31n, e))}, (h, (h, Unit{}))), {==}) : T.Le(330n, Nat.mul(33n, e))}, (h, (h, Unit{}))), {==}) : T.Le(350n, Nat.mul(35n, e))}, (h, (h, Unit{}))), {==}) : T.Le(370n, Nat.mul(37n, e))}, (h, (h, Unit{}))), {==}) : T.Le(390n, Nat.mul(39n, e))}, (h, (h, Unit{}))), {==}) : T.Le(410n, Nat.mul(41n, e))}, (h, (h, Unit{}))), {==}) : T.Le(430n, Nat.mul(43n, e))}, (h, (h, Unit{}))), {==}) : T.Le(450n, Nat.mul(45n, e))}, (h, (h, Unit{}))), {==}) : T.Le(470n, Nat.mul(47n, e))}, (h, (h, Unit{}))), {==}) : T.Le(490n, Nat.mul(49n, e))}, (h, (h, Unit{}))), {==}) : T.Le(510n, Nat.mul(51n, e))}, (h, (h, Unit{}))), {==}) : T.Le(530n, Nat.mul(53n, e))}, (h, (h, Unit{}))), {==}) : T.Le(550n, Nat.mul(55n, e))}, (h, (h, Unit{}))), {==}) : T.Le(570n, Nat.mul(57n, e))}, (h, (h, Unit{}))), {==}) : T.Le(590n, Nat.mul(59n, e))}, (h, (h, Unit{}))), {==}) : T.Le(610n, Nat.mul(61n, e))}, (h, (h, Unit{}))), {==}) : T.Le(630n, Nat.mul(63n, e))}, (h, (h, Unit{}))), {==}) : T.Le(650n, Nat.mul(65n, e))}, (h, (h, Unit{}))), {==}) : T.Le(670n, Nat.mul(67n, e))}, (h, (h, Unit{}))), {==}) : T.Le(690n, Nat.mul(69n, e))}, (h, (h, Unit{}))), {==}) : T.Le(710n, Nat.mul(71n, e))}, (h, (h, Unit{}))), {==}) : T.Le(730n, Nat.mul(73n, e))}, (h, (h, Unit{}))), {==}) : T.Le(750n, Nat.mul(75n, e))}, (h, (h, Unit{}))), {==}) : T.Le(770n, Nat.mul(77n, e))}, (h, (h, Unit{}))), {==}) : T.Le(790n, Nat.mul(79n, e))}, (h, (u1, Unit{}))), {==})

# B has none: then none waits in P.
def pot_none(y: Nat, +e: Nat, +r: Nat, +u: Nat, +g: Nat, h: Pot(y, e, r, u, g), +g5: T.Le(g, 5n), +r1: T.Le(r, 79n), +e0: T.Le(e, 0n)) -> T.Le(y, 0n):
  match y:
    case 0n:
      {==}
    case 1n++j:
      +k = h
      Empty.absurd(T.Le(1n+j, 0n), M.clash(T.lin(T.Claim{T.K{715n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{2n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{4n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{6n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{6n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{8n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{8n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{10n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{10n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{12n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{12n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{14n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{14n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{16n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{16n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{18n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{18n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{20n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{20n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{22n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{22n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{24n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{24n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{26n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{26n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{28n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{28n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{30n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{30n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{32n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{32n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{34n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{34n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{36n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{36n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{38n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{38n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{40n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{40n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{42n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{42n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{44n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{44n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{46n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{46n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{48n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{48n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{50n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{50n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{52n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{52n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{54n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{54n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{56n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{56n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{58n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{58n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{60n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{60n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{62n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{62n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{64n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{64n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{66n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{66n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{68n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{68n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{70n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{70n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{72n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{72n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{74n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{74n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{76n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{76n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{78n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{78n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{80n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [u, e], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{715n}}, T.Times{80n, T.V{1n}}}, [T.Claim{T.Plus{T.K{800n}, T.V{0n}}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Claim{T.V{3n}, T.K{5n}}, T.Claim{T.V{2n}, T.K{79n}}], [u, e, r, g], (k, (g5, (r1, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(80n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(78n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(76n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(74n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(72n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(70n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(68n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(66n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(64n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(62n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(60n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(58n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(56n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(54n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(52n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(50n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(48n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(46n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(44n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(42n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(40n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(38n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(36n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(34n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(32n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(30n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(28n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(26n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(24n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(22n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(20n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(18n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(16n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(14n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(12n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(10n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(8n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(6n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(4n, e))}, (e0, (e0, Unit{}))), {==}) : T.Le(Nat.add(u, 715n), Nat.mul(2n, e))}, (e0, (e0, Unit{}))), {==})))

# ---- The dial of P's offers ----

# At most this many ticks since the last offer, after the tick with this clock.
def dial(clock: Nat) -> Nat:
  1n+B.rem5(clock)

def rem_low(n: Nat) -> T.Le(B.rem5(n), 4n):
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n++k:
      rem_low(k)

def dial_low(+clock: Nat) -> T.Le(dial(clock), 5n):
  rem_low(clock)

def rem_up(n: Nat, +h: {Nat.is_eq(B.rem5(1n+n), 0n) == False{} : Bool}) -> {B.rem5(1n+n) == 1n+B.rem5(n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      Empty.absurd({B.rem5(5n) == 1n+B.rem5(4n) : Nat}, M.clash(Equal.sym(Bool, True{}, False{}, h)))
    case 5n++k:
      rem_up(k, h)

def dial_more(+c: Nat, +g: Nat, +h: {Nat.is_eq(B.rem5(1n+c), 0n) == False{} : Bool}, +l: T.Le(g, dial(c))) -> T.Le(1n+g, dial(1n+c)):
  %Equal.sym(Nat, B.rem5(1n+c), 1n+B.rem5(c), rem_up(c, h)) : T.Le(g, _)
  l

def Dial(fire: Bool, u: Nat, +most: Nat, +g: Nat) -> Data:
  match fire u:
    case True{} 0n:
      T.Le(g, 0n)
    case fire u:
      T.Le(g, most)

def dial_most(fire: Bool, u: Nat, +most: Nat, +g: Nat, h: Dial(fire, u, most, g)) -> T.Le(g, most):
  match fire u:
    case True{} 0n:
      A.le_trans(g, 0n, most, h, A.zero_le(most))
    case True{} 1n+j:
      h
    case False{} u:
      h

# At the end of a tick: the dial of its clock holds.
def dial_after(fire: Bool, +c: Nat, +g: Nat, +e: {Nat.is_eq(B.rem5(1n+c), 0n) == fire : Bool}, h: Dial(fire, 0n, dial(c), g)) -> T.Le(1n+g, dial(1n+c)):
  match fire:
    case True{}:
      A.le_trans(g, 0n, B.rem5(1n+c), h, A.zero_le(B.rem5(1n+c)))
    case False{}:
      dial_more(c, g, e, h)

def dial_next(clock: Nat, +g: Nat, h: Dial(B.fire_of(B.tick_of(B.later(clock), True{})), 0n, dial(clock), g)) -> T.Le(1n+g, dial(B.later(clock))):
  match clock:
    case 0n:
      dial_after(Nat.is_eq(B.rem5(1n), 0n), 0n, g, {==}, h)
    case 1n:
      dial_after(Nat.is_eq(B.rem5(2n), 0n), 1n, g, {==}, h)
    case 2n:
      dial_after(Nat.is_eq(B.rem5(3n), 0n), 2n, g, {==}, h)
    case 3n:
      dial_after(Nat.is_eq(B.rem5(4n), 0n), 3n, g, {==}, h)
    case 4n:
      dial_after(Nat.is_eq(B.rem5(5n), 0n), 4n, g, {==}, h)
    case 5n:
      dial_after(Nat.is_eq(B.rem5(6n), 0n), 5n, g, {==}, h)
    case 6n:
      dial_after(Nat.is_eq(B.rem5(7n), 0n), 6n, g, {==}, h)
    case 7n:
      dial_after(Nat.is_eq(B.rem5(8n), 0n), 7n, g, {==}, h)
    case 8n:
      dial_after(Nat.is_eq(B.rem5(9n), 0n), 8n, g, {==}, h)
    case 9n:
      dial_after(Nat.is_eq(B.rem5(10n), 0n), 9n, g, {==}, h)
    case 10n:
      dial_after(Nat.is_eq(B.rem5(11n), 0n), 10n, g, {==}, h)
    case 11n:
      dial_after(Nat.is_eq(B.rem5(12n), 0n), 11n, g, {==}, h)
    case 12n:
      dial_after(Nat.is_eq(B.rem5(13n), 0n), 12n, g, {==}, h)
    case 13n:
      dial_after(Nat.is_eq(B.rem5(14n), 0n), 13n, g, {==}, h)
    case 14n:
      dial_after(Nat.is_eq(B.rem5(15n), 0n), 14n, g, {==}, h)
    case 15n:
      dial_after(Nat.is_eq(B.rem5(16n), 0n), 15n, g, {==}, h)
    case 16n:
      dial_after(Nat.is_eq(B.rem5(17n), 0n), 16n, g, {==}, h)
    case 17n:
      dial_after(Nat.is_eq(B.rem5(18n), 0n), 17n, g, {==}, h)
    case 18n:
      dial_after(Nat.is_eq(B.rem5(19n), 0n), 18n, g, {==}, h)
    case 19n+j:
      h

# ---- The counts ----

# P's crafts are B's, and what waits, and what B holds.
def Cnt(+kP: Nat, +kB: Nat, +y: Nat, +e: Nat) -> Data:
  M.Both(T.Le(kP, Nat.add(kB, Nat.add(y, e))), T.Le(Nat.add(kB, Nat.add(y, e)), kP))

# A craft of P goes to B.
def cnt_give(+kP: Nat, +kB: Nat, +y: Nat, +e: Nat, h: Cnt(kP, kB, y, e)) -> Cnt(1n+kP, kB, y, 1n+e):
  (+h1, +h2) = h
  (T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}], [kP, kB, y, e], (h1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.K{1n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}], [kB, y, e, kP], (h2, Unit{}), {==}))

# A craft of P waits.
def cnt_keep(+kP: Nat, +kB: Nat, +y: Nat, +e: Nat, h: Cnt(kP, kB, y, e)) -> Cnt(1n+kP, kB, 1n+y, e):
  (+h1, +h2) = h
  (T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}], [kP, kB, y, e], (h1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}], [kB, y, e, kP], (h2, Unit{}), {==}))

# What waited goes to B.
def cnt_drop(+kP: Nat, +kB: Nat, +y: Nat, +e: Nat, h: Cnt(kP, kB, 1n+y, e)) -> Cnt(kP, kB, y, 1n+e):
  (+h1, +h2) = h
  (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}}], [kP, kB, y, e], (h1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.V{3n}}], [kB, y, e, kP], (h2, Unit{}), {==}))

# B uses one.
def cnt_use(+kP: Nat, +kB: Nat, +y: Nat, +e: Nat, +e1: T.Le(1n, e), h: Cnt(kP, kB, y, e)) -> Cnt(kP, 1n+kB, y, Nat.sub(e, 1n)):
  (+h1, +h2) = h
  (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Plus{T.K{1n}, T.V{3n}}}], [kP, kB, y, Nat.sub(e, 1n), e], (h1, (A.le_of_eq(e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1)), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{4n}}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{4n}}], [kB, y, Nat.sub(e, 1n), kP, e], (h2, (A.le_of_eq(Nat.add(1n, Nat.sub(e, 1n)), e, Equal.sym(Nat, e, Nat.add(1n, Nat.sub(e, 1n)), Su.sub_yes(e, 1n, e1))), Unit{})), {==}))

def cnt_none(+kP: Nat, +kB: Nat, +y: Nat, +e: Nat, h: Cnt(kP, kB, y, e), +y0: T.Le(y, 0n), +e0: T.Le(e, 0n)) -> T.Le(kP, kB):
  (+h1, +h2) = h
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.V{3n}, T.K{0n}}], [kP, kB, y, e], (h1, (y0, (e0, Unit{}))), {==})

def cnt_ten(+kP: Nat, +kB: Nat, +y: Nat, +e: Nat, h: Cnt(kP, kB, y, e), +y1: T.Le(10n, y)) -> T.Le(Nat.add(10n, kB), kP):
  (+h1, +h2) = h
  T.lin(T.Claim{T.Plus{T.K{10n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{1n}}, T.Claim{T.K{10n}, T.V{2n}}], [kB, kP, y, e], (h2, (y1, Unit{})), {==})

# ---- The work that a mixer is behind ----

# S: the work asked since the start. n: the steps made. J: the work of a step.
def Behind(+S: Nat, +J: Nat, +n: Nat, +lag: Nat) -> Data:
  {lag == Nat.sub(S, Nat.mul(n, J)) : Nat}

def sub_zero(b: Nat) -> {Nat.sub(0n, b) == 0n : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+p:
      {==}

def sub_two(s: Nat, x: Nat, +d: Nat) -> {Nat.sub(Nat.sub(s, x), d) == Nat.sub(s, Nat.add(d, x)) : Nat}:
  match s x:
    case 0n 0n:
      %Equal.sym(Nat, Nat.add(d, 0n), d, A.add_zero(d)) : {Nat.sub(0n, d) == Nat.sub(0n, _) : Nat}
      {==}
    case 0n 1n++q:
      Equal.trans(Nat, Nat.sub(0n, d), 0n, Nat.sub(0n, Nat.add(d, 1n+q)), sub_zero(d), Equal.sym(Nat, Nat.sub(0n, Nat.add(d, 1n+q)), 0n, sub_zero(Nat.add(d, 1n+q))))
    case 1n++p 0n:
      %Equal.sym(Nat, Nat.add(d, 0n), d, A.add_zero(d)) : {Nat.sub(1n+p, d) == Nat.sub(1n+p, _) : Nat}
      {==}
    case 1n++p 1n++q:
      %Equal.sym(Nat, Nat.add(d, 1n+q), 1n+Nat.add(d, q), A.add_succ(d, q)) : {Nat.sub(Nat.sub(p, q), d) == Nat.sub(1n+p, _) : Nat}
      sub_two(p, q, d)

def behind_on(+S: Nat, +J: Nat, +n: Nat, +lag: Nat, h: Behind(S, J, n, lag)) -> Behind(S, J, 1n+n, Nat.sub(lag, J)):
  %Equal.sym(Nat, lag, Nat.sub(S, Nat.mul(n, J)), h) : {Nat.sub(_, J) == Nat.sub(S, Nat.add(J, Nat.mul(n, J))) : Nat}
  sub_two(S, Nat.mul(n, J), J)

def behind_up(+S: Nat, +J: Nat, +n: Nat, +lag: Nat, h: Behind(S, J, n, lag)) -> T.Le(S, Nat.add(lag, Nat.mul(n, J))):
  %Equal.sym(Nat, lag, Nat.sub(S, Nat.mul(n, J)), h) : T.Le(S, Nat.add(_, Nat.mul(n, J)))
  Su.up(S, Nat.mul(n, J))

def behind_le(+S: Nat, +J: Nat, +n: Nat, +lag: Nat, +m: Nat, h: Behind(S, J, n, lag), +g: T.Le(S, Nat.add(Nat.mul(n, J), m))) -> T.Le(lag, m):
  %Equal.sym(Nat, lag, Nat.sub(S, Nat.mul(n, J)), h) : T.Le(_, m)
  Su.down(S, Nat.mul(n, J), m, g)

# In the next tick N more is asked.
def behind_tick(+S: Nat, +J: Nat, +n: Nat, +N: Nat, +lag: Nat, h: Behind(S, J, n, lag)) -> T.Le(Nat.sub(Nat.add(S, N), Nat.mul(n, J)), Nat.add(lag, N)):
  +k = {behind_up(S, J, n, lag, h) : T.Le(S, Nat.add(lag, Nat.mul(n, J)))}
  Su.down(Nat.add(S, N), Nat.mul(n, J), Nat.add(lag, N), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}], [S, N, Nat.mul(n, J), lag], (k, Unit{}), {==}))

# One mixer isn't further behind than the other and the steps between them. n, l: the one, m, k: the other.
def behind_by(+S: Nat, +J: Nat, +n: Nat, +l: Nat, +m: Nat, +k: Nat, +j: Nat, +top: Nat, +low: Nat, +N: Nat, h: Behind(S, J, n, l), h2: Behind(S, J, m, k),
  +a: T.Le(k, Nat.add(low, N)), +st: T.Le(m, Nat.add(j, n)), +w: T.Le(Nat.add(low, Nat.add(N, Nat.mul(j, J))), top)) -> T.Le(l, top):
  +u = {behind_up(S, J, m, k, h2) : T.Le(S, Nat.add(k, Nat.mul(m, J)))}
  +v = {(%A.add_mul(j, n, J) : T.Le(Nat.mul(m, J), _); A.mul_le_mul_r(m, Nat.add(j, n), J, st)) : T.Le(Nat.mul(m, J), Nat.add(Nat.mul(j, J), Nat.mul(n, J)))}
  behind_le(S, J, n, l, top, h, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{3n}}}, T.V{2n}}], [S, Nat.mul(n, J), top, Nat.mul(j, J), low, N], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}], [S, Nat.mul(n, J), Nat.mul(j, J), low, N, k, Nat.mul(m, J)], (u, (v, (a, Unit{}))), {==}) : T.Le(S, Nat.add(Nat.add(Nat.add(Nat.mul(n, J), Nat.mul(j, J)), low), N))}, (w, Unit{})), {==}))

# P is j steps ahead: then it is that much less behind.
def behind_less(+S: Nat, +J: Nat, +n: Nat, +l: Nat, +m: Nat, +k: Nat, +j: Nat, +top: Nat, +low: Nat, +N: Nat, h: Behind(S, J, n, l), h2: Behind(S, J, m, k),
  +a: T.Le(k, Nat.add(low, N)), +st: T.Le(Nat.add(j, m), n), +w: T.Le(Nat.add(low, N), Nat.add(top, Nat.mul(j, J)))) -> T.Le(l, top):
  +u = {behind_up(S, J, m, k, h2) : T.Le(S, Nat.add(k, Nat.mul(m, J)))}
  +v = {(%A.add_mul(j, m, J) : T.Le(_, Nat.mul(n, J)); A.mul_le_mul_r(Nat.add(j, m), n, J, st)) : T.Le(Nat.add(Nat.mul(j, J), Nat.mul(m, J)), Nat.mul(n, J))}
  behind_le(S, J, n, l, top, h, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{2n}, T.V{3n}}}], [S, Nat.mul(n, J), top, Nat.mul(j, J), low, N], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.V{2n}}, T.Claim{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}], [S, Nat.mul(j, J), Nat.mul(n, J), low, N, k, Nat.mul(m, J)], (u, (v, (a, Unit{}))), {==}) : T.Le(Nat.add(S, Nat.mul(j, J)), Nat.add(Nat.add(Nat.mul(n, J), low), N))}, (w, Unit{})), {==}))

# ---- A supply line of a mixer that is less behind ----

def item_less(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +k: Nat, +lag: Nat, +l2: Nat, +w: Nat, +u: Nat, +i: Su.Item(N, q, C, E, R, a, k, lag, w, u), +h: T.Le(l2, lag)) -> Su.Item(N, q, C, E, R, a, k, l2, w, u):
  +i1 = {M.fst(T.Le(lag, Nat.add(Su.worth(q, C, R, a, k), E)), M.Both(T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N)))), T.Le(Nat.mul(w, N), Nat.mul(5n, q))), i) : T.Le(lag, Nat.add(Su.worth(q, C, R, a, k), E))}
  +i2 = {M.fst(T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N)))), T.Le(Nat.mul(w, N), Nat.mul(5n, q)), M.snd(T.Le(lag, Nat.add(Su.worth(q, C, R, a, k), E)), M.Both(T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N)))), T.Le(Nat.mul(w, N), Nat.mul(5n, q))), i)) : T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N))))}
  +i3 = {M.snd(T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N)))), T.Le(Nat.mul(w, N), Nat.mul(5n, q)), M.snd(T.Le(lag, Nat.add(Su.worth(q, C, R, a, k), E)), M.Both(T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, k), Nat.add(Nat.mul(5n, q), Nat.mul(u, N)))), T.Le(Nat.mul(w, N), Nat.mul(5n, q))), i)) : T.Le(Nat.mul(w, N), Nat.mul(5n, q))}
  (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{0n}, T.V{3n}}], [l2, Su.worth(q, C, R, a, k), E, lag], (i1, (h, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{5n, T.V{3n}}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{5n, T.V{3n}}, T.V{4n}}}}, T.Claim{T.V{0n}, T.V{5n}}], [l2, Nat.mul(w, N), Su.worth(q, C, R, a, k), q, Nat.mul(u, N), lag], (i2, (h, Unit{})), {==}), i3))

def in_less(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +l2: Nat, +a: Nat, +u: Nat, i: Lo.In_b(x, rs, N, q, C, E, R, lag, a, u), +h: T.Le(l2, lag)) -> Lo.In_b(x, rs, N, q, C, E, R, l2, a, u):
  match x:
    case On.Bt{+b, +low, +n}:
      (+w, r) = i
      (k, r2) = r
      (it, dr) = r2
      (w, (k, (item_less(N, q, C, E, R, a, Li.count(b), lag, l2, w, u, it, h), dr)))

# ---- Steps in a tick ----

def count_on(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, +n: Nat, +n0: Nat, h: Lo.Did(1n, wk, p, p0, tm), c: {n == Nat.add(wk, n0) : Nat}) -> {1n+n == Nat.add(1n, n0) : Nat}:
  (+z, r) = h
  Equal.cong(Nat, Nat, x => 1n+x, n, n0, (%z : {n == Nat.add(_, n0) : Nat}; c))
