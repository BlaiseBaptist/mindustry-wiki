import Base
import ../../model/Game.bend as G
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Service.bend as V
import ../../model/Timing.bend as T

# The definition of P8 (Timing.bend) against the real game: the prints of
# tests/fixtures/banks and its side folder. --verdict checks the facts at the
# top. Running this file compiles main, which follows each print for 20 minutes
# of Float ticks, as the real-game runs did, and exits with an error if any
# answer differs from what the game did.

def tile(b: G.Block, x: Nat, y: Nat, r: G.Rot, links: +List<G.Link>) -> G.Tile:
  G.Tile{b, x, y, r, links}

# 4x2.json: one smelter, coal and sand from the west.
#   D S S N
#   C S S O
def single(coal: R.Rate, sand: R.Rate) -> P.Design:
  P.Design{G.Layout{4n, 2n, [tile(G.Smelter{}, 1n, 0n, G.East{}, []), tile(G.Conveyor{}, 0n, 0n, G.East{}, []),
      tile(G.Conveyor{}, 0n, 1n, G.East{}, []), tile(G.Conveyor{}, 3n, 0n, G.East{}, []),
      tile(G.Node{}, 3n, 1n, G.East{}, [G.Link{1n, 0n}])]},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, coal}, P.Inlet{0n, 1n, G.East{}, M.Sand{}, sand}],
    [P.Outlet{3n, 0n, G.East{}}], [G.Link{3n, 1n}]}

# pair-7x2.json (belt: plain) and pair-7x2-titanium.json.
#   D S S N S S D
#   C S S O S S C
def pair(belt: G.Block, +coal: R.Rate, +sand: R.Rate) -> P.Design:
  P.Design{G.Layout{7n, 2n, [tile(G.Smelter{}, 1n, 0n, G.East{}, []), tile(G.Smelter{}, 4n, 0n, G.East{}, []),
      tile(G.Conveyor{}, 0n, 0n, G.East{}, []), tile(G.Conveyor{}, 0n, 1n, G.East{}, []),
      tile(G.Conveyor{}, 6n, 0n, G.West{}, []), tile(G.Conveyor{}, 6n, 1n, G.West{}, []),
      tile(belt, 3n, 0n, G.South{}, []), tile(G.Node{}, 3n, 1n, G.East{}, [])]},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, coal}, P.Inlet{0n, 1n, G.East{}, M.Sand{}, sand},
      P.Inlet{6n, 0n, G.West{}, M.Coal{}, coal}, P.Inlet{6n, 1n, G.West{}, M.Sand{}, sand}],
    [P.Outlet{3n, 0n, G.South{}}], [G.Link{3n, 1n}]}

# pairs-14x2.json: two such pairs, the inner inlets from below and above.
def pairs(+belt: G.Block, +coal: R.Rate, +sand: R.Rate) -> P.Design:
  P.Design{G.Layout{14n, 2n, [tile(G.Smelter{}, 1n, 0n, G.East{}, []), tile(G.Smelter{}, 4n, 0n, G.East{}, []),
      tile(G.Conveyor{}, 0n, 0n, G.East{}, []), tile(G.Conveyor{}, 0n, 1n, G.East{}, []),
      tile(G.Conveyor{}, 6n, 0n, G.West{}, []), tile(G.Conveyor{}, 6n, 1n, G.West{}, []),
      tile(belt, 3n, 0n, G.South{}, []), tile(G.Node{}, 3n, 1n, G.East{}, [G.Link{8n, 0n}]),
      tile(G.Smelter{}, 8n, 0n, G.East{}, []), tile(G.Smelter{}, 11n, 0n, G.East{}, []),
      tile(G.Conveyor{}, 7n, 0n, G.East{}, []), tile(G.Conveyor{}, 7n, 1n, G.East{}, []),
      tile(G.Conveyor{}, 13n, 0n, G.West{}, []), tile(G.Conveyor{}, 13n, 1n, G.West{}, []),
      tile(belt, 10n, 0n, G.South{}, []), tile(G.Node{}, 10n, 1n, G.East{}, [])]},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, coal}, P.Inlet{0n, 1n, G.East{}, M.Sand{}, sand},
      P.Inlet{6n, 0n, G.North{}, M.Coal{}, coal}, P.Inlet{6n, 1n, G.South{}, M.Sand{}, sand},
      P.Inlet{7n, 0n, G.North{}, M.Coal{}, coal}, P.Inlet{7n, 1n, G.South{}, M.Sand{}, sand},
      P.Inlet{13n, 0n, G.West{}, M.Coal{}, coal}, P.Inlet{13n, 1n, G.West{}, M.Sand{}, sand}],
    [P.Outlet{3n, 0n, G.South{}}, P.Outlet{10n, 0n, G.South{}}], [G.Link{3n, 1n}, G.Link{10n, 1n}]}

# side/: a coal belt runs east under the smelter and turns up into it, so its
# first tile lies along the smelter's side, where silicon can land on it.
def ordered(smelter_first: Bool, s: G.Tile, belts: +List<G.Tile>, node: G.Tile) -> +List<G.Tile>:
  match smelter_first:
    case True{}:
      s <> List.append(&2, G.Tile, belts, [node])
    case False{}:
      List.append(&2, G.Tile, belts, [s, node])

def beside(smelter_first: Bool, +belt: G.Block, coal: R.Rate) -> P.Design:
  P.Design{G.Layout{3n, 4n, ordered(smelter_first, tile(G.Smelter{}, 0n, 1n, G.East{}, []),
      [tile(belt, 0n, 0n, G.East{}, []), tile(belt, 1n, 0n, G.North{}, []),
        tile(G.Conveyor{}, 0n, 3n, G.South{}, []), tile(G.Conveyor{}, 2n, 1n, G.East{}, [])],
      tile(G.Node{}, 2n, 2n, G.East{}, []))},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, coal}, P.Inlet{0n, 3n, G.South{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{2n, 1n, G.East{}}], [G.Link{2n, 2n}]}

# Coal and sand merge on the one belt that feeds the smelter.
#   . S S N
#   B S S O
def merged(coal: R.Rate, sand: R.Rate) -> P.Design:
  P.Design{G.Layout{4n, 2n, [tile(G.Smelter{}, 1n, 0n, G.East{}, []), tile(G.Conveyor{}, 0n, 0n, G.East{}, []),
      tile(G.Conveyor{}, 3n, 0n, G.East{}, []), tile(G.Node{}, 3n, 1n, G.East{}, [G.Link{1n, 0n}])]},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, coal}, P.Inlet{0n, 0n, G.North{}, M.Sand{}, sand}],
    [P.Outlet{3n, 0n, G.East{}}], [G.Link{3n, 1n}]}

def tenths(n: Nat) -> R.Rate:
  R.Rate{n, 9n}

# ---- Running ----

# Labour and the state after n more ticks.
def count(n: Nat, t: V.Tally<P.Live>) -> V.Tally<P.Live>:
  match n:
    case 0n:
      t
    case 1n+p:
      match t:
        case V.Tally{a, b, c, s}:
          count(p, V.plus(P.Live, a, b, c, T.shift_on(~P.Live, ~P.step, ~T.dial, s)))

# Smelter-ticks lost by k smelters from tick 3,600 to tick 75,600 (20 minutes),
# after a minute to start up. A print that keeps every smelter busy loses 0.
def lost(+k: Nat, d: P.Design) -> Nat:
  Nat.sub(Nat.mul(k, 72000n), V.silicon_of(P.Live,
    count(72000n, V.fresh(P.Live, V.state_of(P.Live, count(3600n, V.fresh(P.Live, P.init(T.float(d)))))))))

def works(+k: Nat, d: P.Design) -> Nat:
  M.ones(Nat.is_eq(lost(k, d), 0n))

def expect.if(ok: Bool, +name: String, +want: Nat, +got: Nat) -> IO(Unit):
  match ok:
    case True{}:
      IO.print(name ++ ": " ++ Nat.show(got))
    case False{}:
      IO.die(Unit, 1, name ++ ": expected " ++ Nat.show(want) ++ ", got " ++ Nat.show(got))

def expect(+name: String, +want: Nat, +got: Nat) -> IO(Unit):
  expect.if(Nat.is_eq(want, got), name, want, got)

# In both tile orders: 1 only if the smelter works all the time in both.
def passing(+belt: G.Block, +coal: R.Rate) -> Nat:
  Nat.add(works(1n, beside(True{}, belt, coal)), works(1n, beside(False{}, belt, coal)))

def main() -> IO(Unit):
  do IO<Unit>:
    expect("4x2 keeps its smelter busy", 1n, works(1n, single(tenths(15n), tenths(30n))))
    expect("4x2, all the supply a belt takes", 1n, works(1n, single(tenths(110n), tenths(110n))))
    expect("7x2", 1n, works(2n, pair(G.Conveyor{}, tenths(15n), tenths(30n))))
    expect("7x2, titanium outlet", 1n, works(2n, pair(G.Titanium{}, tenths(15n), tenths(30n))))
    expect("7x2, a tenth more supply", 1n, works(2n, pair(G.Conveyor{}, tenths(17n), tenths(33n))))
    expect("14x2", 1n, works(4n, pairs(G.Conveyor{}, tenths(15n), tenths(30n))))
    expect("14x2, titanium outlets", 1n, works(4n, pairs(G.Titanium{}, tenths(15n), tenths(30n))))
    expect("coal passing on conveyor at 1.6/s, of 2 orders", 0n, passing(G.Conveyor{}, tenths(16n)))
    expect("coal passing on conveyor at 3/s", 2n, passing(G.Conveyor{}, tenths(30n)))
    expect("coal passing on conveyor at 4.5/s", 2n, passing(G.Conveyor{}, tenths(45n)))
    expect("coal passing on titanium at 1.5/s", 0n, passing(G.Titanium{}, tenths(15n)))
    expect("coal passing on titanium at 1.6/s", 0n, passing(G.Titanium{}, tenths(16n)))
    expect("coal passing on titanium at 3/s", 0n, passing(G.Titanium{}, tenths(30n)))
    expect("coal passing on titanium at 4.5/s", 2n, passing(G.Titanium{}, tenths(45n)))
    expect("coal passing on titanium at 9/s", 2n, passing(G.Titanium{}, tenths(90n)))
    expect("coal passing on conveyor at 1.5/s, 20 minutes only", 2n, passing(G.Conveyor{}, tenths(15n)))
    expect("coal and sand on one belt, a tenth more", 0n, works(1n, merged(tenths(17n), tenths(33n))))
