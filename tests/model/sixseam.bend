import Base
import ../../model/Machine.bend as M
import ../../model/NetSeam.bend as N
import ../../model/PhaseEnd.bend as En
import ../../model/SixSeam.bend as S
import ../../model/Timing.bend as T

# The named form of the seam in use, with halves that say nothing, and single visits.

def plain(x: N.Moment) -> Data:
  Unit

def fine(ev: N.Ev, x: N.Moment) -> Data:
  Unit

def coal() -> N.CoalVisits(~plain, ~plain, ~fine, S.wire()):
  S.from_coal(~plain, ~plain, ~fine, a => b => c => d => e => f => p => q => pl => ql => u => v => x => y => bt => m => owed => lag => gc => gs => ev => pa => co => sa => vi => (Unit{}, Unit{}))

def sand() -> N.SandVisits(~plain, ~fine, S.wire()):
  S.from_sand(~plain, ~fine, a => b => c => d => e => f => p => q => pl => ql => u => v => x => y => bt => m => owed => lag => gc => gs => ev => pa => sa => vi => fi => Unit{})

def turns() -> N.Turns(~plain, S.wire()):
  S.from_turns(~plain, a => b => c => d => e => f => p => q => pl => ql => u => v => x => y => bt => m => owed => lag => gc => gs => h => pa => i => t => Unit{})

def dish(c: Nat, s: Nat) -> N.Dish:
  N.Dish{c, s, 7n, False{}}

def print(+u: N.Crane) -> N.Nums:
  +t = {N.Tank{3n, False{}} : N.Tank}
  +w = {N.Crane{4n, [1n, 1n, 1n, 1n], False{}} : N.Crane}
  S.six(dish(5n, 1n), dish(2n, 6n), dish(9n, 10n), dish(4n, 6n), dish(0n, 0n), dish(8n, 7n), t, t, t, t, u, w, w, w)

# The first unloader moves a sand from D (place 2) to A (place 0). B and D hold 6 each; of two that are as full
# the one that took part more recently gives: D, one move ago against two.
def moves(+b: N.Beat) -> N.Visit(S.wire(), b, N.Lift{0n, N.Pass{2n, 0n, 5n}}, print(N.Crane{1n, [0n, 2n, 1n], False{}})):
  ({==}, ({==}, ({==}, (({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, ((Inr{Inr{({==}, {==})}}, (Inr{Inl{{==}}}, (Inr{Inl{{==}}}, Unit{}))),
    (Inr{Inl{{==}}}, (Inr{Inr{({==}, {==})}}, (Inr{Inr{({==}, {==})}}, Unit{})))))))))))

def moved() -> {N.after(S.wire(), N.Lift{0n, N.Pass{2n, 0n, 5n}}, print(N.Crane{1n, [0n, 2n, 1n], False{}})) ==
    N.set_dish(0n, dish(5n, 2n), N.set_dish(3n, dish(4n, 5n), print(N.Crane{5n, [0n, 3n, 0n], True{}}))) : N.Nums}:
  {==}

# A smelter without enough sand stands still.
def waits(+b: N.Beat) -> N.Visit(S.wire(), b, N.Cook{0n, 5n, 1n, 7n, 0n}, print(N.Crane{1n, [0n, 2n, 1n], False{}})):
  ({==}, ({==}, Inl{({==}, ({==}, ({==}, ({==}, Inr{Inr{{==}}}))))}))
