import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorSlope.bend as Sl
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T
import ./FloorRoom.bend as R
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Re
import ./GenUp.bend as Up
import ./Rate.bend as Rate

# HOW MANY TILES A PRINT NEEDS, recipe by recipe, with nothing left open. Written
# by explore/floor/recipes.py. NAME_size: a copy that must do the work of m
# machines covers at least Ta.limit(rows, side - 1, power, m) tiles, whatever it is
# built of, large power nodes included. NAME_floor: what no answer to a request
# can beat, over all numbers of copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- The limits rise from the first on ----

def quarters_rise(+m: Nat, +s: Nat, +e: Nat) -> Le(Sl.quarters(2n, s, e), Sl.quarters(2n+m, s, e)):
  +c = {1n+Nat.mul(4n, Nat.mul(s, s)) : Nat}
  A.add_le_add_r(Nat.mul(2n, c), Nat.mul(2n+m, c), Nat.mul(4n, e), A.mul_le_mul_r(2n, 2n+m, c, A.zero_le(m)))

def right_max(a: Nat, b: Nat) -> Le(b, Nat.max(a, b)):
  match a b:
    case 0n +b:
      A.le_refl(b)
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      right_max(p, q)

def rises(m: Nat, +rows: +List<Nat>, +u: Nat, +power: Bool, +c: Le(Ta.limit(rows, u, power, 1n), F.ceil(Sl.quarters(2n, 1n+u, R.bit(power)), 3n))) -> Le(Ta.limit(rows, u, power, 1n), Ta.limit(rows, u, power, 1n+m)):
  match m:
    case 0n:
      A.le_refl(Ta.limit(rows, u, power, 1n))
    case 1n++p:
      +x = {Sl.quarters(2n, 1n+u, R.bit(power)) : Nat}
      +y = {Sl.quarters(2n+p, 1n+u, R.bit(power)) : Nat}
      A.le_trans(Ta.limit(rows, u, power, 1n), F.ceil(x, 3n), Ta.limit(rows, u, power, 2n+p), c,
        A.le_trans(F.ceil(x, 3n), F.ceil(y, 3n), Ta.limit(rows, u, power, 2n+p),
          F.ceil_least(x, 3n, F.ceil(y, 3n), A.le_trans(x, y, Nat.mul(F.ceil(y, 3n), 4n), quarters_rise(p, 1n+u, R.bit(power)), F.ceil_enough(y, 3n))),
          right_max(Ta.row(rows, 2n+p), F.ceil(y, 3n))))

# ---- The scans, one for each kind of machine ----

# 1x1 with power.
def one_rows() -> +List<Nat>:
  [3n, 4n, 6n, 7n, 8n]

def one_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit(one_rows(), 0n, True{}, m)

def one_scan() -> Yes(Ta.scanned(one_rows(), T.Job{0n, True{}, 0n, False{}}, 1n)):
  {==}

def one_least(m: Nat) -> Le(one_limit(1n), one_limit(1n+m)):
  rises(m, one_rows(), 0n, True{}, {==})

# 2x2 without power.
def press_rows() -> +List<Nat>:
  [6n, 10n, 16n, 20n, 24n]

def press_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit(press_rows(), 1n, False{}, m)

def press_scan() -> Yes(Ta.scanned(press_rows(), T.Job{1n, False{}, 0n, False{}}, 1n)):
  {==}

def press_least(m: Nat) -> Le(press_limit(1n), press_limit(1n+m)):
  rises(m, press_rows(), 1n, False{}, {==})

# 2x2 with power.
def two_rows() -> +List<Nat>:
  [6n, 10n, 16n, 20n, 26n]

def two_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit(two_rows(), 1n, True{}, m)

def two_scan() -> Yes(Ta.scanned(two_rows(), T.Job{1n, True{}, 0n, False{}}, 1n)):
  {==}

def two_least(m: Nat) -> Le(two_limit(1n), two_limit(1n+m)):
  rises(m, two_rows(), 1n, True{}, {==})

# 3x3 with power.
def three_rows() -> +List<Nat>:
  [12n, 21n, 33n, 42n]

def three_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit(three_rows(), 2n, True{}, m)

def three_scan() -> Yes(Ta.scanned(three_rows(), T.Job{2n, True{}, 0n, False{}}, 1n)):
  {==}

def three_least(m: Nat) -> Le(three_limit(1n), three_limit(1n+m)):
  rises(m, three_rows(), 2n, True{}, {==})

# ---- The recipes ----

# Silicon in smelters: 2x2 with power.
def silicon_kind() -> FF.Orb:
  FF.Orb{2n, 1n, 40n, 536870912}

law silicon_size:
  Best.Size(Re.silicon(), Ta.speed(silicon_kind()), m => two_limit(m))

def silicon_size():
  Ta.size(Re.silicon(), silicon_kind(), two_rows(), 1n, True{}, {==}, {==}, {==}, {==}, {==}, {==}, two_scan())

law silicon_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.silicon(), w, bs}, F.lowest(~(m => two_limit(m)), Best.makers_for(w, Ta.speed(silicon_kind()))))

def silicon_floor(w, bs, want):
  Best.floor(~(m => two_limit(m)), ~(m => two_least(m)), Ta.speed(silicon_kind()), {==}, L.Request{Re.silicon(), w, bs}, want, silicon_size())

# Graphite in presses: 2x2 without power.
def graphite_kind() -> FF.Orb:
  FF.Orb{0n, 1n, 90n, 1073741824}

law graphite_size:
  Best.Size(Re.graphite(), Ta.speed(graphite_kind()), m => press_limit(m))

def graphite_size():
  Ta.size(Re.graphite(), graphite_kind(), press_rows(), 1n, False{}, {==}, {==}, {==}, {==}, {==}, {==}, press_scan())

law graphite_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.graphite(), w, bs}, F.lowest(~(m => press_limit(m)), Best.makers_for(w, Ta.speed(graphite_kind()))))

def graphite_floor(w, bs, want):
  Best.floor(~(m => press_limit(m)), ~(m => press_least(m)), Ta.speed(graphite_kind()), {==}, L.Request{Re.graphite(), w, bs}, want, graphite_size())

# Metaglass in kilns: 2x2 with power.
def metaglass_kind() -> FF.Orb:
  FF.Orb{1n, 1n, 30n, 536870912}

law metaglass_size:
  Best.Size(Re.metaglass(), Ta.speed(metaglass_kind()), m => two_limit(m))

def metaglass_size():
  Ta.size(Re.metaglass(), metaglass_kind(), two_rows(), 1n, True{}, {==}, {==}, {==}, {==}, {==}, {==}, two_scan())

law metaglass_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.metaglass(), w, bs}, F.lowest(~(m => two_limit(m)), Best.makers_for(w, Ta.speed(metaglass_kind()))))

def metaglass_floor(w, bs, want):
  Best.floor(~(m => two_limit(m)), ~(m => two_least(m)), Ta.speed(metaglass_kind()), {==}, L.Request{Re.metaglass(), w, bs}, want, metaglass_size())

# Pyratite in mixers: 2x2 with power.
def pyratite_kind() -> FF.Orb:
  FF.Orb{3n, 1n, 80n, 1073741824}

law pyratite_size:
  Best.Size(Re.pyratite(), Ta.speed(pyratite_kind()), m => two_limit(m))

def pyratite_size():
  Ta.size(Re.pyratite(), pyratite_kind(), two_rows(), 1n, True{}, {==}, {==}, {==}, {==}, {==}, {==}, two_scan())

law pyratite_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.pyratite(), w, bs}, F.lowest(~(m => two_limit(m)), Best.makers_for(w, Ta.speed(pyratite_kind()))))

def pyratite_floor(w, bs, want):
  Best.floor(~(m => two_limit(m)), ~(m => two_least(m)), Ta.speed(pyratite_kind()), {==}, L.Request{Re.pyratite(), w, bs}, want, pyratite_size())

# Blast compound in mixers: 2x2 with power.
def blast_compound_kind() -> FF.Orb:
  FF.Orb{1n, 1n, 80n, 1073741824}

law blast_compound_size:
  Best.Size(Re.blast_compound(), Ta.speed(blast_compound_kind()), m => two_limit(m))

def blast_compound_size():
  Ta.size(Re.blast_compound(), blast_compound_kind(), two_rows(), 1n, True{}, {==}, {==}, {==}, {==}, {==}, {==}, two_scan())

law blast_compound_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.blast_compound(), w, bs}, F.lowest(~(m => two_limit(m)), Best.makers_for(w, Ta.speed(blast_compound_kind()))))

def blast_compound_floor(w, bs, want):
  Best.floor(~(m => two_limit(m)), ~(m => two_least(m)), Ta.speed(blast_compound_kind()), {==}, L.Request{Re.blast_compound(), w, bs}, want, blast_compound_size())

# Sand in pulverizers: 1x1 with power.
def sand_kind() -> FF.Orb:
  FF.Orb{0n, 1n, 40n, 536870912}

law sand_size:
  Best.Size(Re.sand(), Ta.speed(sand_kind()), m => one_limit(m))

def sand_size():
  Ta.size(Re.sand(), sand_kind(), one_rows(), 0n, True{}, {==}, {==}, {==}, {==}, {==}, {==}, one_scan())

law sand_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.sand(), w, bs}, F.lowest(~(m => one_limit(m)), Best.makers_for(w, Ta.speed(sand_kind()))))

def sand_floor(w, bs, want):
  Best.floor(~(m => one_limit(m)), ~(m => one_least(m)), Ta.speed(sand_kind()), {==}, L.Request{Re.sand(), w, bs}, want, sand_size())

# Phase fabric in weavers: 2x2 with power.
def phase_fabric_kind() -> FF.Orb:
  FF.Orb{2n, 1n, 120n, 1073741824}

law phase_fabric_size:
  Best.Size(Re.phase_fabric(), Ta.speed(phase_fabric_kind()), m => two_limit(m))

def phase_fabric_size():
  Ta.size(Re.phase_fabric(), phase_fabric_kind(), two_rows(), 1n, True{}, {==}, {==}, {==}, {==}, {==}, {==}, two_scan())

law phase_fabric_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.phase_fabric(), w, bs}, F.lowest(~(m => two_limit(m)), Best.makers_for(w, Ta.speed(phase_fabric_kind()))))

def phase_fabric_floor(w, bs, want):
  Best.floor(~(m => two_limit(m)), ~(m => two_least(m)), Ta.speed(phase_fabric_kind()), {==}, L.Request{Re.phase_fabric(), w, bs}, want, phase_fabric_size())

# Surge alloy in smelters: 3x3 with power.
def surge_alloy_kind() -> FF.Orb:
  FF.Orb{4n, 1n, 75n, 536870912}

law surge_alloy_size:
  Best.Size(Re.surge_alloy(), Ta.speed(surge_alloy_kind()), m => three_limit(m))

def surge_alloy_size():
  Ta.size(Re.surge_alloy(), surge_alloy_kind(), three_rows(), 2n, True{}, {==}, {==}, {==}, {==}, {==}, {==}, three_scan())

law surge_alloy_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.surge_alloy(), w, bs}, F.lowest(~(m => three_limit(m)), Best.makers_for(w, Ta.speed(surge_alloy_kind()))))

def surge_alloy_floor(w, bs, want):
  Best.floor(~(m => three_limit(m)), ~(m => three_least(m)), Ta.speed(surge_alloy_kind()), {==}, L.Request{Re.surge_alloy(), w, bs}, want, surge_alloy_size())

# Silicon in crucibles, without heat: 3x3 with power.
def crucible_silicon_kind() -> FF.Orb:
  FF.Orb{2n, 8n, 90n, 1073741824}

law crucible_silicon_size:
  Best.Size(Re.crucible_silicon(), Ta.speed(crucible_silicon_kind()), m => three_limit(m))

def crucible_silicon_size():
  Ta.size(Re.crucible_silicon(), crucible_silicon_kind(), three_rows(), 2n, True{}, {==}, {==}, {==}, {==}, {==}, {==}, three_scan())

law crucible_silicon_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.crucible_silicon(), w, bs}, F.lowest(~(m => three_limit(m)), Best.makers_for(w, Ta.speed(crucible_silicon_kind()))))

def crucible_silicon_floor(w, bs, want):
  Best.floor(~(m => three_limit(m)), ~(m => three_least(m)), Ta.speed(crucible_silicon_kind()), {==}, L.Request{Re.crucible_silicon(), w, bs}, want, crucible_silicon_size())
