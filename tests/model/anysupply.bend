import Base
import ../../model/AnySupply.bend as Any
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ./law.bend as D

# The law for any arrivals (model/AnySupply.bend).

# ---- The guarantee ----

def brought(n: Nat, +full: Bool, last: Bool) -> +List<Any.Seen>:
  match n:
    case 0n:
      [Any.Seen{last, full}]
    case 1n+k:
      Any.Seen{False{}, full} <> brought(k, full, last)

# At 3 items a second one item has to come within 20 ticks.
def twenty() -> R.Rate:
  R.per_tick(R.Rate{3n, 0n})

def in_time() -> {Any.settles(brought(19n, False{}, True{}), twenty(), 0n) == True{} : Bool}:
  {==}

def too_late() -> {Any.settles(brought(20n, False{}, True{}), twenty(), 0n) == False{} : Bool}:
  {==}

# A full inlet owes nothing.
def full_waits() -> {Any.settles(brought(60n, True{}, False{}), twenty(), 0n) == True{} : Bool}:
  {==}

# More than guaranteed is no credit for later.
def no_credit() -> {Any.settles(Any.Seen{True{}, False{}} <> (Any.Seen{True{}, False{}} <> brought(20n, False{}, True{})), twenty(), 0n) == False{} : Bool}:
  {==}

# ---- k2-cost126 fails ----

# k ticks. The next coal comes after c ticks and then after each of the gaps;
# the next sand comes after d ticks and then every 10. The rows have a place for
# each feed and each rate.
def arrivals(k: Nat, c: Nat, d: Nat, gaps: +List<Nat>) -> +List<Any.Haul>:
  match k:
    case 0n:
      Nil{}
    case 1n+r:
      match c d gaps:
        case 0n d Nil{}:
          Nil{}
        case 0n 0n Con{g, more}:
          Any.Haul{[True{}, True{}, False{}, False{}]} <> arrivals(r, Nat.sub(g, 1n), 9n, more)
        case 0n 1n+e Con{g, more}:
          Any.Haul{[True{}, False{}, False{}, False{}]} <> arrivals(r, Nat.sub(g, 1n), e, more)
        case 1n+f 0n gaps:
          Any.Haul{[False{}, True{}, False{}, False{}]} <> arrivals(r, f, 9n, gaps)
        case 1n+f 1n+e gaps:
          Any.Haul{[False{}, False{}, False{}, False{}]} <> arrivals(r, f, e, gaps)

# An item from both inlets in every tick.
def both(k: Nat) -> +List<Any.Haul>:
  match k:
    case 0n:
      Nil{}
    case 1n+r:
      Any.Haul{[True{}, True{}, False{}, False{}]} <> both(r)

# 3 coal and 6 sand a second, which is what the print uses.
def own_rates() -> +List<R.Rate>:
  [R.Rate{3n, 0n}, R.Rate{6n, 0n}]

# Coal comes every 17 to 20 ticks, never later than guaranteed, and sand every
# 10. After 845 ticks both inlets bring an item in every tick. At tick 905 both
# smelters hold ten sand and no coal, and no silicon is made again.

def print126() -> Any.Run:
  Any.Run{B.Plant{[B.Oven{True{}, 1, 40, [B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}]}, B.Oven{True{}, 1, 40,
  [B.Way{0n, Game.South{}}, B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}]}, B.Track{18790482, False{}, Game.North{}, Some{3n}, False{}},
  B.Gate{B.Over{}, None{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}}, B.Track{18790482, False{}, Game.West{}, Some{9n}, False{}}, B.Fixed{}, B.Track{43003360,
  False{}, Game.West{}, Some{3n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{2n}, True{}}, B.Track{18790482, False{}, Game.West{}, Some{6n}, True{}},
  B.Sink{}], [B.Feed{Some{2n}, Game.North{}, 7n, M.Coal{}, R.Rate{3n, 59n}}, B.Feed{Some{6n}, Game.West{}, 8n, M.Sand{}, R.Rate{6n, 59n}}]}, [R.Rate{3n, 59n}, R.Rate{6n,
  59n}], 4n, 10n}

def at0() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Flips{False{}, False{}, False{}, False{}},
  B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n,
  2n, 4n, 6n, 7n, 8n, 9n], [0n, 0n], 0n, False{}, False{}}, [0n, 0n]}

def at40() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Belt{M.One{M.Coal{}, 300647712}, 300647712, 0n}, B.Flips{False{}, False{}, False{},
  False{}}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}, B.Belt{M.One{M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{},
  536870912, 40n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], [0n, 0n], 0n, True{}, False{}}, [45n, 12n]}

def at80() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.One{M.Coal{}, 357019200}, 357019200, 0n}, B.Flips{False{}, False{}, False{},
  False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.One{M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{},
  536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n], [0n, 0n], 0n, True{}, False{}}, [54n, 12n]}

def at120() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Belt{M.One{M.Coal{}, 357019200}, 357019200, 0n}, B.Flips{False{}, False{}, False{},
  False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.One{M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{},
  536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n], [0n, 0n], 0n, True{}, False{}}, [54n, 12n]}

def at160() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 5n, 0n, 30, 0n}, B.Belt{M.Two{M.Coal{}, 432181184, M.Coal{}, 56371448}, 56371448, 0n}, B.Flips{False{},
  False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.One{M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n], [0n, 0n], 0n, True{}, False{}}, [6n, 12n]}

def at200() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{8n, 7n, 0n, 30, 3n}, B.Belt{M.Two{M.Coal{}, 488552672, M.Coal{}, 131533368}, 131533368, 0n}, B.Flips{False{},
  False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.One{M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 0n], 0n, True{}, False{}}, [18n, 12n]}

def at240() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 9n, 0n, 30, 3n}, B.Belt{M.Two{M.Coal{}, 507343168, M.Coal{}, 150323856}, 150323856, 0n}, B.Flips{False{},
  False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.One{M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 0n], 0n, True{}, False{}}, [21n, 12n]}

def at280() -> Any.Track:
  Any.Track{B.State{[B.Smelt{1n, 10n, 0n, 1, 0n}, B.Smelt{10n, 10n, 0n, 30, 3n}, B.Belt{M.One{M.Coal{}, 244276256}, 244276256, 0n}, B.Flips{False{}, False{}, False{},
  False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 536870912, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 0n], 0n, True{}, False{}}, [36n, 12n]}

def at320() -> Any.Track:
  Any.Track{B.State{[B.Smelt{1n, 9n, 0n, 1, 4n}, B.Smelt{10n, 10n, 0n, 30, 3n}, B.Belt{M.One{M.Coal{}, 244276256}, 244276256, 0n}, B.Flips{False{}, False{}, False{},
  False{}}, B.Belt{M.One{M.Silicon{}, 306016448}, 306016448, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Empty{},
  536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 1n], 0n, True{}, False{}}, [36n, 12n]}

def at360() -> Any.Track:
  Any.Track{B.State{[B.Smelt{1n, 9n, 0n, 1, 4n}, B.Smelt{10n, 10n, 0n, 30, 3n}, B.Belt{M.One{M.Coal{}, 319438208}, 319438208, 0n}, B.Flips{False{}, False{}, False{},
  False{}}, B.Belt{M.One{M.Silicon{}, 306016448}, 306016448, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Empty{},
  536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 1n], 0n, True{}, False{}}, [48n, 12n]}

def at400() -> Any.Track:
  Any.Track{B.State{[B.Smelt{1n, 9n, 0n, 1, 2n}, B.Smelt{10n, 10n, 0n, 30, 3n}, B.Belt{M.Three{M.Coal{}, 413390688, M.Coal{}, 37580964, M.Silicon{}, 268435456}, 37580964,
  0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n},
  B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 1n], 0n, True{}, False{}}, [3n, 12n]}

def at440() -> Any.Track:
  Any.Track{B.State{[B.Smelt{1n, 9n, 0n, 1, 4n}, B.Smelt{10n, 10n, 0n, 30, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 93952408}, 93952408,
  0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 306016448}, 306016448, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{},
  193380912}, 193380912, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 1n], 0n, True{}, False{}},
  [12n, 12n]}

def at480() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 9n, 0n, 0, 4n}, B.Smelt{9n, 10n, 0n, 30, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 306016448}, 306016448, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 408129280,
  M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [2n, 1n], 0n, True{},
  False{}}, [27n, 12n]}

def at520() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{8n, 10n, 0n, 30, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560,
  M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [4n, 1n], 0n, True{},
  False{}}, [42n, 12n]}

def at560() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{7n, 10n, 0n, 30, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560,
  M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 3n], 0n, True{},
  False{}}, [0n, 12n]}

def at600() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{6n, 10n, 0n, 30, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560,
  M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{},
  False{}}, [0n, 0n]}

def at640() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{5n, 10n, 0n, 30, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560,
  M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{},
  False{}}, [0n, 0n]}

def at680() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{4n, 10n, 0n, 30, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560,
  M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{},
  False{}}, [0n, 0n]}

def at720() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{3n, 10n, 0n, 30, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560,
  M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{},
  False{}}, [0n, 0n]}

def at760() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{2n, 10n, 0n, 30, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560,
  M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{},
  False{}}, [0n, 0n]}

def at800() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{1n, 10n, 0n, 30, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560,
  M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{},
  False{}}, [0n, 0n]}

def at840() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{0n, 10n, 0n, 0, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 2n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560,
  M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{},
  False{}}, [0n, 0n]}

def at880() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{0n, 10n, 0n, 0, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 42n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560,
  M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{},
  False{}}, [0n, 0n]}

def at905() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{0n, 10n, 0n, 0, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192},
  107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560,
  M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n], [5n, 5n], 5n, True{},
  False{}}, [0n, 0n]}

def from0() -> +List<Any.Haul>:
  arrivals(40n, 7n, 7n, [17n, 18n])

def gets40() -> M.Yes(Any.gets(print126(), from0(), at0(), at40())):
  {==}

def from40() -> +List<Any.Haul>:
  arrivals(40n, 2n, 7n, [19n, 20n])

def gets80() -> M.Yes(Any.gets(print126(), from40(), at40(), at80())):
  {==}

def from80() -> +List<Any.Haul>:
  arrivals(40n, 1n, 7n, [20n, 19n])

def gets120() -> M.Yes(Any.gets(print126(), from80(), at80(), at120())):
  {==}

def from120() -> +List<Any.Haul>:
  arrivals(40n, 0n, 7n, [17n, 20n, 17n])

def gets160() -> M.Yes(Any.gets(print126(), from120(), at120(), at160())):
  {==}

def from160() -> +List<Any.Haul>:
  arrivals(40n, 14n, 7n, [19n, 20n])

def gets200() -> M.Yes(Any.gets(print126(), from160(), at160(), at200())):
  {==}

def from200() -> +List<Any.Haul>:
  arrivals(40n, 13n, 7n, [19n, 18n])

def gets240() -> M.Yes(Any.gets(print126(), from200(), at200(), at240())):
  {==}

def from240() -> +List<Any.Haul>:
  arrivals(40n, 10n, 7n, [17n, 20n])

def gets280() -> M.Yes(Any.gets(print126(), from240(), at240(), at280())):
  {==}

def from280() -> +List<Any.Haul>:
  arrivals(40n, 7n, 7n, [20n, 18n])

def gets320() -> M.Yes(Any.gets(print126(), from280(), at280(), at320())):
  {==}

def from320() -> +List<Any.Haul>:
  arrivals(40n, 5n, 7n, [18n, 17n])

def gets360() -> M.Yes(Any.gets(print126(), from320(), at320(), at360())):
  {==}

def from360() -> +List<Any.Haul>:
  arrivals(40n, 0n, 7n, [18n, 20n, 19n])

def gets400() -> M.Yes(Any.gets(print126(), from360(), at360(), at400())):
  {==}

def from400() -> +List<Any.Haul>:
  arrivals(40n, 17n, 7n, [18n, 17n])

def gets440() -> M.Yes(Any.gets(print126(), from400(), at400(), at440())):
  {==}

def from440() -> +List<Any.Haul>:
  arrivals(40n, 12n, 7n, [18n, 17n])

def gets480() -> M.Yes(Any.gets(print126(), from440(), at440(), at480())):
  {==}

def from480() -> +List<Any.Haul>:
  arrivals(40n, 7n, 7n, [18n, 19n])

def gets520() -> M.Yes(Any.gets(print126(), from480(), at480(), at520())):
  {==}

def from520() -> +List<Any.Haul>:
  arrivals(40n, 4n, 7n, [17n, 20n])

def gets560() -> M.Yes(Any.gets(print126(), from520(), at520(), at560())):
  {==}

def from560() -> +List<Any.Haul>:
  arrivals(40n, 1n, 7n, [19n, 17n, 20n])

def gets600() -> M.Yes(Any.gets(print126(), from560(), at560(), at600())):
  {==}

def from600() -> +List<Any.Haul>:
  arrivals(40n, 17n, 7n, [19n, 20n])

def gets640() -> M.Yes(Any.gets(print126(), from600(), at600(), at640())):
  {==}

def from640() -> +List<Any.Haul>:
  arrivals(40n, 16n, 7n, [17n, 20n])

def gets680() -> M.Yes(Any.gets(print126(), from640(), at640(), at680())):
  {==}

def from680() -> +List<Any.Haul>:
  arrivals(40n, 13n, 7n, [20n, 20n])

def gets720() -> M.Yes(Any.gets(print126(), from680(), at680(), at720())):
  {==}

def from720() -> +List<Any.Haul>:
  arrivals(40n, 13n, 7n, [19n, 17n])

def gets760() -> M.Yes(Any.gets(print126(), from720(), at720(), at760())):
  {==}

def from760() -> +List<Any.Haul>:
  arrivals(40n, 9n, 7n, [18n, 19n])

def gets800() -> M.Yes(Any.gets(print126(), from760(), at760(), at800())):
  {==}

def from800() -> +List<Any.Haul>:
  arrivals(40n, 6n, 7n, [20n, 19n])

def gets840() -> M.Yes(Any.gets(print126(), from800(), at800(), at840())):
  {==}

def from840() -> +List<Any.Haul>:
  List.append(&2, Any.Haul, arrivals(5n, 5n, 7n, []), both(35n))

def gets880() -> M.Yes(Any.gets(print126(), from840(), at840(), at880())):
  {==}

def from880() -> +List<Any.Haul>:
  both(25n)

def gets905() -> M.Yes(Any.gets(print126(), from880(), at880(), at905())):
  {==}

# These 20 ticks lead back to the same state without one silicon.
def back905() -> M.Yes(Any.gets(print126(), both(20n), at905(), at905())):
  {==}

def quiet905() -> M.Yes(Any.quiet(~B.silicon, print126(), both(20n), at905())):
  {==}

def starves905() -> Any.Starves(print126(), at905(), 3n, 60n):
  Any.starves(print126(), at905(), 3n, 60n, both(20n), back905(), quiet905(), {==})

def starves880() -> Any.Starves(print126(), at880(), 3n, 60n):
  Any.starves_from(print126(), from880(), at880(), at905(), 3n, 60n, gets905(), starves905())

def starves840() -> Any.Starves(print126(), at840(), 3n, 60n):
  Any.starves_from(print126(), from840(), at840(), at880(), 3n, 60n, gets880(), starves880())

def starves800() -> Any.Starves(print126(), at800(), 3n, 60n):
  Any.starves_from(print126(), from800(), at800(), at840(), 3n, 60n, gets840(), starves840())

def starves760() -> Any.Starves(print126(), at760(), 3n, 60n):
  Any.starves_from(print126(), from760(), at760(), at800(), 3n, 60n, gets800(), starves800())

def starves720() -> Any.Starves(print126(), at720(), 3n, 60n):
  Any.starves_from(print126(), from720(), at720(), at760(), 3n, 60n, gets760(), starves760())

def starves680() -> Any.Starves(print126(), at680(), 3n, 60n):
  Any.starves_from(print126(), from680(), at680(), at720(), 3n, 60n, gets720(), starves720())

def starves640() -> Any.Starves(print126(), at640(), 3n, 60n):
  Any.starves_from(print126(), from640(), at640(), at680(), 3n, 60n, gets680(), starves680())

def starves600() -> Any.Starves(print126(), at600(), 3n, 60n):
  Any.starves_from(print126(), from600(), at600(), at640(), 3n, 60n, gets640(), starves640())

def starves560() -> Any.Starves(print126(), at560(), 3n, 60n):
  Any.starves_from(print126(), from560(), at560(), at600(), 3n, 60n, gets600(), starves600())

def starves520() -> Any.Starves(print126(), at520(), 3n, 60n):
  Any.starves_from(print126(), from520(), at520(), at560(), 3n, 60n, gets560(), starves560())

def starves480() -> Any.Starves(print126(), at480(), 3n, 60n):
  Any.starves_from(print126(), from480(), at480(), at520(), 3n, 60n, gets520(), starves520())

def starves440() -> Any.Starves(print126(), at440(), 3n, 60n):
  Any.starves_from(print126(), from440(), at440(), at480(), 3n, 60n, gets480(), starves480())

def starves400() -> Any.Starves(print126(), at400(), 3n, 60n):
  Any.starves_from(print126(), from400(), at400(), at440(), 3n, 60n, gets440(), starves440())

def starves360() -> Any.Starves(print126(), at360(), 3n, 60n):
  Any.starves_from(print126(), from360(), at360(), at400(), 3n, 60n, gets400(), starves400())

def starves320() -> Any.Starves(print126(), at320(), 3n, 60n):
  Any.starves_from(print126(), from320(), at320(), at360(), 3n, 60n, gets360(), starves360())

def starves280() -> Any.Starves(print126(), at280(), 3n, 60n):
  Any.starves_from(print126(), from280(), at280(), at320(), 3n, 60n, gets320(), starves320())

def starves240() -> Any.Starves(print126(), at240(), 3n, 60n):
  Any.starves_from(print126(), from240(), at240(), at280(), 3n, 60n, gets280(), starves280())

def starves200() -> Any.Starves(print126(), at200(), 3n, 60n):
  Any.starves_from(print126(), from200(), at200(), at240(), 3n, 60n, gets240(), starves240())

def starves160() -> Any.Starves(print126(), at160(), 3n, 60n):
  Any.starves_from(print126(), from160(), at160(), at200(), 3n, 60n, gets200(), starves200())

def starves120() -> Any.Starves(print126(), at120(), 3n, 60n):
  Any.starves_from(print126(), from120(), at120(), at160(), 3n, 60n, gets160(), starves160())

def starves80() -> Any.Starves(print126(), at80(), 3n, 60n):
  Any.starves_from(print126(), from80(), at80(), at120(), 3n, 60n, gets120(), starves120())

def starves40() -> Any.Starves(print126(), at40(), 3n, 60n):
  Any.starves_from(print126(), from40(), at40(), at80(), 3n, 60n, gets80(), starves80())

def starves0() -> Any.Starves(print126(), at0(), 3n, 60n):
  Any.starves_from(print126(), from0(), at0(), at40(), 3n, 60n, gets40(), starves40())

def cost126_fails() -> Any.Fails(D.p_k2_cost126_ask(), D.p_k2_cost126(), 1n):
  (own_rates(), own_rates(), {==}, (B.no_luck(), Inl{starves0()}))

# It is legal, but it doesn't keep its request.
def cost126_refuted(h: Any.keeps_any(L.Filed{}, D.p_k2_cost126_ask(), D.p_k2_cost126(), 1n)) -> Empty:
  Any.fails_not(D.p_k2_cost126_ask(), D.p_k2_cost126(), 1n, cost126_fails(), h)
