import Base
import ../../model/AnySupply.bend as S
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/UnitBest.bend as Best
import ../../model/UnitLaw.bend as L
import ../../model/UnitMachine.bend as U
import ../../model/UnitNova.bend as Nova

# The law for one unit factory (model/UnitLaw.bend).

# ---- For tests/unit-traces.mjs: the machine from outside ----

def begin_print(u: L.Unit1, +es: +List<+List<Bool>>) -> U.Print:
  L.start(u, es)

def next_print(u: L.Unit1, +h: S.Haul, +p: U.Print) -> U.Print:
  U.step(L.time(u), h, p)

def units_out(u: L.Unit1, +h: S.Haul, +p: U.Print) -> Nat:
  U.out(L.time(u), h, p)

# ---- What is legal ----

def legal_prints() -> {[L.legal(L.Dagger{}, L.print(L.Dagger{})), L.legal(L.Flare{}, L.print(L.Flare{})), L.plain(L.Risso{}, L.print(L.Risso{}))] == [True{}, True{}, True{}] : +List<Bool>}:
  {==}

# Three items and a node don't fit in one column: the node lies outside.
def nova_too_small() -> {L.legal(L.Nova{}, L.print(L.Nova{})) == False{} : Bool}:
  {==}

def flare(+w: Nat, node: L.Block, +nx: Nat, +ny: Nat) -> L.Design:
  L.Design{w, 3n, [L.Part{L.Factory{L.Flare{}, Game.South{}}, 0n, 0n}, L.Part{L.Conveyor{Game.West{}, L.Silicon{}, Game.West{}}, 3n, 0n}, L.Part{node, nx, ny}]}

# A large node is as good for the law as a small one. One on the factory, or one outside the box, is not.
def nodes() -> {[L.legal(L.Flare{}, flare(4n, L.Node{}, 3n, 2n)), L.legal(L.Flare{}, flare(5n, L.LargeNode{}, 3n, 1n)), L.plain(L.Flare{}, flare(4n, L.Node{}, 3n, 2n)),
    L.legal(L.Flare{}, flare(4n, L.Node{}, 1n, 1n)), L.legal(L.Flare{}, flare(4n, L.LargeNode{}, 3n, 1n)), L.legal(L.Flare{}, flare(4n, L.Extra{1n, 1n}, 3n, 2n))] ==
    [True{}, False{}, True{}, False{}, False{}, False{}] : +List<Bool>}:
  {==}

# The wrong unit, or an item that nothing brings.
def wrong() -> {[L.legal(L.Mono{}, flare(4n, L.Node{}, 3n, 2n)), L.legal(L.Mono{}, L.print(L.Flare{}))] == [False{}, False{}] : +List<Bool>}:
  {==}

# ---- What it is best at ----

# The dagger's 4x3 print serves one unit in 918 ticks, 3.92 a minute, and no legal print is better.
def dagger_rate() -> R.Rate:
  R.Rate{1n, 917n}

def dagger() -> L.works(L.Dagger{}, dagger_rate(), L.print(L.Dagger{})) & L.Best(L.Dagger{}, L.print(L.Dagger{})):
  Best.one_factory(L.Dagger{}, dagger_rate(), {==}, {==})

# One unit in 917 ticks is out of reach.
def too_fast() -> {Best.reach(L.Dagger{}, R.Rate{1n, 916n}) == False{} : Bool}:
  {==}

def cost() -> {L.total(L.print(L.Dagger{})) == 260n : Nat}:
  {==}

# The nova's 3x5 print: one unit in 2418 ticks.
def nova() -> L.works(L.Nova{}, R.Rate{1n, 2417n}, Nova.nova_print()) & L.Best(L.Nova{}, Nova.nova_print()):
  Nova.one_nova(R.Rate{1n, 2417n}, {==})

def nova_size() -> {[L.area(Nova.nova_print()), L.total(Nova.nova_print())] == [15n, 261n] : +List<Nat>}:
  {==}
