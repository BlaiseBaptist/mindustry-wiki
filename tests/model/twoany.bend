import Base
import ../../model/AnySupply.bend as S
import ../../model/AnyUp.bend as Up
import ../../model/Blocks.bend as B
import ../../model/KeepUp.bend as K
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Table.bend as Tb
import ../../model/Timing.bend as T
import ../../model/TwoAny.bend as Any

# What model/TwoAny.bend proves, used and with its edges.

# The claim is about rates up to 3 a second, by its number.
def up_to_three() -> Up.AnyUp(Tb.chosen(2n), R.Rate{60n, 19n}):
  Any.two_any()

def at(n: Nat) -> R.Rate:
  R.Rate{n, 0n}

# At exactly 3 silicon a second, connected for 11 coal and 11 sand, with 3 and 6 guaranteed.
def just_enough(+l: B.Luck) ->
    Up.SteadyAny(K.begin(Tb.chosen(2n), at(11n), at(11n), M.Nominal{}, l), K.begin(Tb.chosen(2n), at(11n), at(11n), M.Float{}, l), at(3n), S.asked(Tb.made(Tb.chosen(2n), at(3n), at(6n)))):
  Any.two_any(at(3n), {==}, {==}, at(11n), at(11n), (({==}, {==}), ({==}, {==})), at(3n), at(6n), (({==}, {==}), ({==}, {==})), {==}, l)

# Less coal than is used is no such guarantee.
def too_little(h: K.Enough(Tb.base_of(Tb.chosen(2n)), at(3n), at(2n), at(6n))) -> Empty:
  (a, b) = h
  (c, d) = a
  M.clash(c)

# Three coal a second is an item every 20 ticks: 19 empty ticks are allowed, 20 are not.
def quiet(n: Nat) -> +List<S.Seen>:
  match n:
    case 0n:
      []
    case 1n+p:
      S.Seen{False{}, False{}} <> quiet(p)

def nineteen() -> {S.settles(quiet(19n), R.per_tick(at(3n)), 0n) == True{} : Bool}:
  {==}

def twenty() -> {S.settles(quiet(20n), R.per_tick(at(3n)), 0n) == False{} : Bool}:
  {==}

# Pick: 3 of 60 parts a tick. An item that comes with 10 owed is a tick at 50, one that is due at 57 a tick at 3.
def early() -> {Nat.is_le(60n, Nat.add(50n, 10n)) == True{} : Bool}:
  {==}

def picked(p: Any.Pick(3n, 59n, True{}, 10n, False{})) -> Nat:
  (k, r) = p
  k

def early_rate() -> {picked(Any.pick(True{}, 3n, 59n, 10n, 0n, 1n, {==}, {==}, Inl{{==}}, {==}, {==})) == 50n : Nat}:
  {==}

# Late and not forgiven: a tick that brings nothing with 57 owed breaks the guarantee.
def overdue(h: T.Le(S.owed(False{}, R.Rate{3n, 59n}, False{}, 57n), 59n)) -> Empty:
  M.clash(h)
