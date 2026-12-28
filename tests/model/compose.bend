import Base
import ../../model/Game.bend as G
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Compose.bend as C

# Checked by --verdict. Concrete facts about model/Compose.bend.

# ---- 1. The claim without the order condition is false ----

# The trial's 4x2 print (smelter 0, coal belt 1, sand belt 2, outlet belt 3)
# and one lone belt 4 that nothing feeds. Side True: 0..3, side False: 4.
def parts() -> +List<M.Part>:
  [M.Oven{True{}, 1, 40, [M.Into{3n, False{}}]},
    M.Track{18790482, M.Into{0n, False{}}, False{}}, M.Track{18790482, M.Into{0n, False{}}, False{}},
    M.Track{18790482, M.Sink{}, False{}}, M.Track{18790482, M.Wall{}, False{}}]

def feeds() -> +List<P.Feed>:
  [P.Feed{Some{1n}, False{}, M.Coal{}, R.Rate{3n, 119n}}, P.Feed{Some{2n}, False{}, M.Sand{}, R.Rate{3n, 59n}}]

def mask() -> +List<Bool>:
  [True{}, True{}, True{}, True{}, False{}]

def whole() -> P.Plant:
  P.Plant{parts(), feeds()}

def side(p: Bool) -> P.Plant:
  P.Plant{parts(), C.kfeeds(mask(), p, feeds())}

# The update order starts with the lone belt second.
def s0() -> P.State:
  P.State{M.fresh_all(parts()), [1n, 4n, 0n, 2n, 3n], [0n, 0n], 0n, False{}}

def a0() -> P.State:
  C.alone(mask(), True{}, feeds(), s0())

def b0() -> P.State:
  C.alone(mask(), False{}, feeds(), s0())

def silicon_at(+m: P.Plant, n: Nat, s: P.State) -> Nat:
  C.rsil(C.arep(P.tick(m, C.tick_n(n, m, s))))

# Both sides are closed: no part hands an item across.
def closed_true() -> M.Yes(C.closed(mask(), True{}, parts())):
  {==}

def closed_false() -> M.Yes(C.closed(mask(), False{}, parts())):
  {==}

# The order is fair for the first 59 ticks (0..58). At tick 59 the lone belt 4
# falls asleep with [0, 2, 3] still to update and moves the last entry, the
# outlet belt 3, ahead of the smelter and the sand belt; side True alone keeps
# the order 0, 2, 3.
def fair_first() -> M.Yes(C.fair_n(59n, parts(), feeds(), mask(), s0())):
  {==}

def unfair_59() -> M.No(C.fair_tick(parts(), feeds(), mask(), C.tick_n(59n, whole(), s0()))):
  {==}

# So the theorem holds up to there: tick 58, every counter.
def up_to_58() -> C.TickRel(mask(), feeds(), P.tick(whole(), C.tick_n(58n, whole(), s0())),     P.tick(side(True{}), C.tick_n(58n, side(True{}), a0())), P.tick(side(False{}), C.tick_n(58n, side(False{}), b0()))):
  C.tick_at(58n, parts(), feeds(), mask(), s0(), a0(), b0(), C.alone_rel(mask(), feeds(), s0()), {==}, {==}, {==})

# And later the counters differ: at tick 134 the whole delivers one silicon
# and the two sides alone none; side True delivers it a tick later.
def whole_134() -> {silicon_at(whole(), 134n, s0()) == 1n : Nat}:
  {==}

def true_134() -> {silicon_at(side(True{}), 134n, a0()) == 0n : Nat}:
  {==}

def false_134() -> {silicon_at(side(False{}), 134n, b0()) == 0n : Nat}:
  {==}

def true_135() -> {silicon_at(side(True{}), 135n, a0()) == 1n : Nat}:
  {==}

def whole_135() -> {silicon_at(whole(), 135n, s0()) == 0n : Nat}:
  {==}


# ---- 2. A legal print of two copies of the 4x2 print, one above the other ----

def tile(b: G.Block, x: Nat, y: Nat, links: +List<G.Link>) -> G.Tile:
  G.Tile{b, x, y, G.East{}, links}

def row(+y: Nat) -> +List<G.Tile>:
  [tile(G.Smelter{}, 1n, y, []), tile(G.Conveyor{}, 0n, y, []), tile(G.Conveyor{}, 0n, 1n+y, []),
    tile(G.Conveyor{}, 3n, y, []), tile(G.Node{}, 3n, 1n+y, [G.Link{1n, y}])]

def stack() -> P.Design:
  P.Design{G.Layout{4n, 4n, List.append(&2, G.Tile, row(0n), row(2n))},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, R.Rate{3n, 1n}}, P.Inlet{0n, 1n, G.East{}, M.Sand{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 2n, G.East{}, M.Coal{}, R.Rate{3n, 1n}}, P.Inlet{0n, 3n, G.East{}, M.Sand{}, R.Rate{3n, 1n}}],
    [P.Outlet{3n, 0n, G.East{}}, P.Outlet{3n, 2n, G.East{}}], [G.Link{3n, 1n}, G.Link{3n, 3n}]}

def legal_stack() -> M.Yes(P.legal(stack(), R.Request{R.Rate{1n, 1n}, R.Rate{6n, 1n}, R.Rate{6n, 1n}})):
  {==}

def plant_parts(m: P.Plant) -> +List<M.Part>:
  match m:
    case P.Plant{ps, fs}:
      ps

def plant_feeds(m: P.Plant) -> +List<P.Feed>:
  match m:
    case P.Plant{ps, fs}:
      fs

def live_state(x: P.Live) -> P.State:
  match x:
    case P.Live{m, s}:
      s

def sparts() -> +List<M.Part>:
  plant_parts(P.compile(P.job(stack())))

def sfeeds() -> +List<P.Feed>:
  plant_feeds(P.compile(P.job(stack())))

def t0() -> P.State:
  live_state(P.init(P.job(stack())))

# Parts: the 8 tiles that are not nodes' neighbours in the order (tiles 0..9,
# nodes 4 and 9), the 4 feeder belts 10..13 and the 2 sinks 14, 15. The lower
# copy, its feeders and its sink are side True.
def smask() -> +List<Bool>:
  [True{}, True{}, True{}, True{}, True{}, False{}, False{}, False{}, False{}, False{},
   True{}, True{}, False{}, False{}, True{}, False{}]

def sside(p: Bool) -> P.Plant:
  P.Plant{sparts(), C.kfeeds(smask(), p, sfeeds())}

def same_plant() -> {P.compile(P.job(stack())) == P.Plant{sparts(), sfeeds()} : P.Plant}:
  {==}

def sclosed_true() -> M.Yes(C.closed(smask(), True{}, sparts())):
  {==}

def sclosed_false() -> M.Yes(C.closed(smask(), False{}, sparts())):
  {==}

# Fair for ticks 0..58; at tick 59 the feeder belts and the idle outlet belts
# fall asleep, and the last entry of the order (the upper sink) moves.
def sfair_first() -> M.Yes(C.fair_n(59n, sparts(), sfeeds(), smask(), t0())):
  {==}

def sunfair_59() -> M.No(C.fair_tick(sparts(), sfeeds(), smask(), C.tick_n(59n, P.Plant{sparts(), sfeeds()}, t0()))):
  {==}

def stack_10() -> C.TickRel(smask(), sfeeds(), P.tick(P.Plant{sparts(), sfeeds()}, C.tick_n(10n, P.Plant{sparts(), sfeeds()}, t0())),
    P.tick(sside(True{}), C.tick_n(10n, sside(True{}), C.alone(smask(), True{}, sfeeds(), t0()))),
    P.tick(sside(False{}), C.tick_n(10n, sside(False{}), C.alone(smask(), False{}, sfeeds(), t0())))):
  C.tick_at(10n, sparts(), sfeeds(), smask(), t0(), C.alone(smask(), True{}, sfeeds(), t0()),
    C.alone(smask(), False{}, sfeeds(), t0()), C.alone_rel(smask(), sfeeds(), t0()), {==}, {==}, {==})

def main() -> IO(Unit):
  IO.print("compose")
