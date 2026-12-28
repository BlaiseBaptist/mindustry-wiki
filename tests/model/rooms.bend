import Base
import ../../model/Final.bend as F
import ../../model/Five.bend as V
import ../../model/Slope.bend as Sl
import ../../model/Table.bend as X
import ../../model/Top.bend as Top

# Checked by --verdict.

# Which Rooms are open, for U units, and the least area each asks for: with the
# proved limit alone (`open`) and with the five Needs of Five.bend (`left`). All
# of Top.plan and Top.open depends on q through U = F.units(q) alone.

def plan_at(+U: Nat) -> F.Plan:
  F.offer(Top.best_row(X.prints(), U), U)

# The least area that a rival in c copies may have, from a up.
def least(fuel: Nat, b: Bool, +a: Nat, +best: F.Plan, +c: Nat) -> Nat:
  match fuel b:
    case 0n _:
      a
    case 1n+f True{}:
      a
    case 1n+f False{}:
      least(f, F.wins(best, F.Plan{1n+a, c}), 1n+a, best, c)

def ask_one(b: Bool, +a: Nat, +best: F.Plan, +c: Nat, rest: +List<F.Plan>) -> +List<F.Plan>:
  match b:
    case True{}:
      F.Plan{least(60n, F.wins(best, F.Plan{a, c}), a, best, c), c} <> rest
    case False{}:
      rest

def asks_go(~limit: Nat -> Nat, n: Nat, +k: Nat, +best: F.Plan, +K: Nat) -> +List<F.Plan>:
  match n:
    case 0n:
      []
    case 1n+m:
      ask_one(F.open(~limit, best, K, k), limit(F.ceil(K, k)), best, 1n+k, asks_go(~limit, m, 1n+k, best, K))

# The Rooms for U units, among 1 to n copies: Plan{a, c} for "in c copies, at
# least a tiles". With 4 or more copies nothing is open for U up to 110.
def asks_at(~limit: Nat -> Nat, +U: Nat, +n: Nat) -> +List<F.Plan>:
  asks_go(~limit, n, 0n, plan_at(U), F.ceil(U, 29n))

def open_60() -> {asks_at(~Sl.top_limit, 60n, 4n) == [] : +List<F.Plan>}:
  {==}

def left_60() -> {asks_at(~V.shared_limit, 60n, 4n) == [] : +List<F.Plan>}:
  {==}

def open_90() -> {asks_at(~Sl.top_limit, 90n, 4n) == [F.Plan{X.area_at(3n), 1n}] : +List<F.Plan>}:
  {==}

def left_90() -> {asks_at(~V.shared_limit, 90n, 4n) == [] : +List<F.Plan>}:
  {==}

def open_120() -> {asks_at(~Sl.top_limit, 120n, 4n) == [F.Plan{X.area_at(4n), 1n}] : +List<F.Plan>}:
  {==}

def left_120() -> {asks_at(~V.shared_limit, 120n, 4n) == [] : +List<F.Plan>}:
  {==}

def open_150() -> {asks_at(~Sl.top_limit, 150n, 4n) == [F.Plan{X.area_at(5n), 1n}] : +List<F.Plan>}:
  {==}

def left_150() -> {asks_at(~V.shared_limit, 150n, 4n) == [] : +List<F.Plan>}:
  {==}

def open_160() -> {asks_at(~Sl.top_limit, 160n, 4n) == [F.Plan{X.area_at(11n), 1n}] : +List<F.Plan>}:
  {==}

def left_160() -> {asks_at(~V.shared_limit, 160n, 4n) == [] : +List<F.Plan>}:
  {==}

def open_180() -> {asks_at(~Sl.top_limit, 180n, 4n) == [F.Plan{X.area_at(6n), 1n}] : +List<F.Plan>}:
  {==}

def left_180() -> {asks_at(~V.shared_limit, 180n, 4n) == [F.Plan{X.area_at(6n), 1n}] : +List<F.Plan>}:
  {==}

def open_210() -> {asks_at(~Sl.top_limit, 210n, 4n) == [F.Plan{X.area_at(7n), 1n}] : +List<F.Plan>}:
  {==}

def left_210() -> {asks_at(~V.shared_limit, 210n, 4n) == [F.Plan{X.area_at(7n), 1n}] : +List<F.Plan>}:
  {==}

def open_240() -> {asks_at(~Sl.top_limit, 240n, 4n) == [F.Plan{X.area_at(8n), 1n}] : +List<F.Plan>}:
  {==}

def left_240() -> {asks_at(~V.shared_limit, 240n, 4n) == [F.Plan{X.area_at(8n), 1n}] : +List<F.Plan>}:
  {==}

def open_270() -> {asks_at(~Sl.top_limit, 270n, 4n) == [F.Plan{X.area_at(9n), 1n}] : +List<F.Plan>}:
  {==}

def left_270() -> {asks_at(~V.shared_limit, 270n, 4n) == [F.Plan{X.area_at(9n), 1n}] : +List<F.Plan>}:
  {==}

def open_300() -> {asks_at(~Sl.top_limit, 300n, 4n) == [F.Plan{X.area_at(10n), 1n}, F.Plan{25n, 2n}] : +List<F.Plan>}:
  {==}

def left_300() -> {asks_at(~V.shared_limit, 300n, 4n) == [F.Plan{X.area_at(10n), 1n}] : +List<F.Plan>}:
  {==}

def open_320() -> {asks_at(~Sl.top_limit, 320n, 4n) == [F.Plan{77n, 1n}, F.Plan{X.area_at(11n), 2n}] : +List<F.Plan>}:
  {==}

def left_320() -> {asks_at(~V.shared_limit, 320n, 4n) == [F.Plan{77n, 1n}] : +List<F.Plan>}:
  {==}
