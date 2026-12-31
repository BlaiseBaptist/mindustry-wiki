import Base
import ../../model/Lasting.bend as L
import ../../model/Machine.bend as M
import ../../model/Timing.bend as T

# One combustion generator and one silicon smelter. Power in hundredths a tick:
# it makes 100, the smelter needs 50. A coal burns 120 ticks; it holds 10.

def none(n: Nat, +t: +List<Nat>) -> +List<Nat>:
  match n:
    case 0n:
      t
    case 1n+p:
      0n <> none(p, t)

def always(n: Nat, +x: Nat) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+p:
      x <> always(p, x)

# The first coal comes at once, the second as late as the guarantee allows: in tick 240.
def coal() -> +List<Nat>:
  1n <> none(238n, [1n])

def plant(+late: Nat, +stock: Nat) -> +List<L.Burner>:
  [L.fresh(100n, 119n, 9n, late, stock, coal())]

# The supply keeps the guarantee of the official law,
law on_time:
  {L.supplied(240n, 0n, 0n, 119n, 119n, coal()) == True{} : Bool}

def on_time():
  {==}

# and yet the plant goes dark: full power up to tick 121, none in tick 122.
law goes_dark:
  {L.never_short(120n, L.nexts(plant(119n, 0n)), L.glows(plant(119n, 0n)), 0n, 0n, always(240n, 50n)) == True{} : Bool}

def goes_dark():
  {==}

law goes_dark_then:
  {L.never_short(121n, L.nexts(plant(119n, 0n)), L.glows(plant(119n, 0n)), 0n, 0n, always(240n, 50n)) == False{} : Bool}

def goes_dark_then():
  {==}

# Nothing has power in the very first tick without a battery.
law first_tick:
  {L.never_short(1n, plant(0n, 1n), 0n, 0n, 0n, [50n]) == False{} : Bool}

def first_tick():
  {==}

# With one coal in it before the start: never short, for any arrivals that keep
# the guarantee, any number of ticks, and any use up to the 100 it makes.
law with_one_coal:
  for +n: Nat
  for +fs: +List<Nat>
  for +ns: +List<Nat>
  for +s: M.Yes(L.supplied(1n+n, 0n, 0n, 119n, 119n, fs))
  for +m: M.Yes(L.modest(100n, ns))
  M.Yes(L.never_short(n, L.nexts([L.fresh(100n, 119n, 9n, 0n, 1n, fs)]), L.glows([L.fresh(100n, 119n, 9n, 0n, 1n, fs)]), 0n, 0n, ns))

def with_one_coal(n, fs, ns, s, m):
  L.lasting_dry([L.fresh(100n, 119n, 9n, 0n, 1n, fs)], 100n, 0n, 0n, {==}, {==}, n, ns,
    M.joined(L.good(1n+n, L.fresh(100n, 119n, 9n, 0n, 1n, fs)), True{},
      L.supplied_good(1n+n, 100n, 119n, 9n, 0n, 1n, fs, L.one_in_stock(1n+n, 0n, 0n, 119n, fs, s)), {==}), m)

# Or with a battery that holds 120 ticks of the generator's power (a small one
# holds 4,000 ticks of it) and no coal: never short from the first tick on.
law with_battery:
  for +n: Nat
  for +room: Nat
  for +fs: +List<Nat>
  for +ns: +List<Nat>
  for +s: M.Yes(L.supplied(n, 0n, 0n, 119n, 119n, fs))
  for +m: M.Yes(L.modest(100n, ns))
  M.Yes(L.never_short(n, [L.fresh(100n, 119n, 9n, 119n, 0n, fs)], 0n, 12000n, room, ns))

def with_battery(n, room, fs, ns, s, m):
  L.lasting([L.fresh(100n, 119n, 9n, 119n, 0n, fs)], 100n, 12000n, room, {==}, {==}, n, ns,
    M.joined(L.good(n, L.fresh(100n, 119n, 9n, 119n, 0n, fs)), True{}, L.supplied_good(n, 100n, 119n, 9n, 119n, 0n, fs, s), {==}), m)
