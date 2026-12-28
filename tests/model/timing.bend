import Base
import ../../model/Blocks.bend as B
import ../../model/Cycle.bend as C
import ../../model/Game.bend as G
import ../../model/Law.bend as Law
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Repeat.bend as Rep
import ../../model/Service.bend as V
import ../../model/Timing.bend as T
import ../../model/TimingBlocks.bend as W
import ./law.bend as D

# The definition of P8 (Timing.bend) against the real game: the prints of
# tests/fixtures/banks and its side folder. --verdict checks the proofs that
# the 4x2 and the 7x2 meet P8 with 5 coal and 5 sand per second on offer; that
# takes some 15 minutes. Running this file compiles main, which follows each
# print for 20 minutes of Float ticks, as the real-game runs did, then checks
# the quick condition, and exits with an error if any answer differs from what
# the game did.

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

# ---- The quick condition, run ----

# How a cover is found. Nothing here is trusted: T.quick checks what comes out.
# The states so far, how many, and those still to follow.
type Hunt is Data:
  Hunt{todo: +List<P.Live>, seen: +List<P.Live>}

def follow(+x: P.Live, +cs: +List<T.Row>) -> Maybe<&2, P.Live>:
  T.replay(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, cs, True{}, x)

def both_ways(a: Maybe<&2, P.Live>, b: Maybe<&2, P.Live>, k: Nat, +x: P.Live, +seen: +List<P.Live>, todo: +List<P.Live>) -> Hunt:
  match a b:
    case Some{y} Some{z}:
      +vs = T.zeros(k)
      Hunt{T.paint(vs, y) <> T.paint(vs, z) <> todo, x <> seen}
    case _ _:
      Hunt{Nil{}, x <> seen}

def expand(known: Bool, +x: P.Live, +todo: +List<P.Live>, +seen: +List<P.Live>, +cs: +List<T.Row>, +ds: +List<T.Row>, k: Nat) -> Hunt:
  match known:
    case True{}:
      Hunt{todo, seen}
    case False{}:
      both_ways(follow(x, cs), follow(x, ds), k, x, seen, todo)

def hunt(fuel: Nat, h: Hunt, +cs: +List<T.Row>, +ds: +List<T.Row>, +k: Nat) -> +List<P.Live>:
  match fuel h:
    case 0n Hunt{todo, seen}:
      seen
    case 1n+f Hunt{Nil{}, seen}:
      seen
    case 1n+f Hunt{Con{+x, +r}, +seen}:
      hunt(f, expand(T.among(~P.Live, ~P.same_live, x, seen), x, r, seen, cs, ds, k), cs, ds, k)

def sooner(yes: Bool, x: Nat, more: Unit -> Nat) -> Nat:
  match yes:
    case True{}:
      x
    case False{}:
      more(Unit{})

def word_at(vs: +List<U32>, i: Nat) -> U32:
  match vs i:
    case Nil{} i:
      0
    case Con{v, r} 0n:
      v
    case Con{v, r} 1n+j:
      word_at(r, j)

def clocks_at(+x: P.Live) -> +List<U32>:
  T.clocks_in(T.dial(x))

# The next tick at which smelter i starts a craft.
def craft_start(n: Nat, +i: Nat, +x: P.Live, +w: Nat) -> Nat:
  match n:
    case 0n:
      w
    case 1n+m:
      sooner(U32.is_lt(word_at(clocks_at(x), i), 13421760), w, u => craft_start(m, i, P.step(x), 1n+w))

# How many ticks clock v is behind clock p, if less than n.
def behind(n: Nat, +e: Nat, +v: U32, +p: U32) -> Nat:
  match n:
    case 0n:
      999n
    case 1n+m:
      sooner(U32.is_eq(v, p), e, u => behind(m, 1n+e, T.pace(M.Float{}, v), p))

def lags_of(vs: +List<U32>, +p: U32) -> +List<Nat>:
  match vs:
    case Nil{}:
      Nil{}
    case Con{v, r}:
      behind(200n, 0n, v, p) <> lags_of(r, p)

def ran(+d: P.Design, +w: Nat) -> P.Live:
  C.run(~P.Live, ~P.step, w, P.init(T.float(d)))

def cover_from(+x: P.Live, +lags: +List<Nat>) -> T.Cover<P.Live>:
  +k = T.size_lags(lags)
  T.Cover{lags, 0n, hunt(9000n, Hunt{[T.paint(T.zeros(k), x)], Nil{}}, T.plan(lags, T.crafts(1n, Nil{})), T.plan(lags, T.late(0n)), k)}

def lasts_at(+d: P.Design, +i: Nat, +w: Nat) -> Nat:
  +x = ran(d, w)
  +vs = clocks_at(x)
  M.ones(T.quick(d, w, cover_from(x, lags_of(vs, word_at(vs, i)))))

# 1 if the quick condition holds some time after w ticks, with smelter i as the
# first one: then no smelter ever waits again.
def lasting(+d: P.Design, +i: Nat, +w: Nat) -> Nat:
  lasts_at(d, i, craft_start(50n, i, ran(d, w), w))

def lasting_beside(+belt: G.Block, +coal: R.Rate) -> Nat:
  Nat.add(lasting(beside(True{}, belt, coal), 0n, 600n), lasting(beside(False{}, belt, coal), 0n, 600n))

# ---- Proof that the 4x2 meets P8 ----
#
# Written by a program from a run of the print. The kernel follows the print again
# in short pieces: *_warm to tick 413, *_ontime and *_late through one craft from
# each state of the cover, *_loop under Nominal timing.

def single_5() -> P.Design:
  single(R.Rate{5n, 0n}, R.Rate{5n, 0n})

def single_5_on(s: P.State) -> P.Live:
  P.Live{P.Plant{M.Oven{True{}, 13421773, 536870912, M.Into{3n, False{}} <> Nil{}} <> M.Track{18790482, M.Into{0n, False{}}, False{}} <> M.Track{18790482, M.Into{0n, False{}}, False{}} <> M.Track{18790482, M.Sink{}, False{}} <> M.Fixed{} <> M.Track{18790482, M.Wall{}, False{}} <> M.Track{18790482, M.Wall{}, False{}} <> M.Fixed{} <> Nil{}, P.Feed{Some{1n}, False{}, M.Coal{}, R.Rate{5n, 59n}} <> P.Feed{Some{2n}, False{}, M.Sand{}, R.Rate{5n, 59n}} <> Nil{}}, s}

def single_5_nominal(s: P.State) -> P.Live:
  P.Live{P.Plant{M.Oven{True{}, 1, 40, M.Into{3n, False{}} <> Nil{}} <> M.Track{18790482, M.Into{0n, False{}}, False{}} <> M.Track{18790482, M.Into{0n, False{}}, False{}} <> M.Track{18790482, M.Sink{}, False{}} <> M.Fixed{} <> M.Track{18790482, M.Wall{}, False{}} <> M.Track{18790482, M.Wall{}, False{}} <> M.Fixed{} <> Nil{}, P.Feed{Some{1n}, False{}, M.Coal{}, R.Rate{5n, 59n}} <> P.Feed{Some{2n}, False{}, M.Sand{}, R.Rate{5n, 59n}} <> Nil{}}, s}

def single_5_t413() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13420032, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 3n, False{}})

def single_5_x0() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 2n, False{}})

def single_5_x1() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 1n, False{}})

def single_5_x2() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 0n, False{}})

def single_5_x3() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 4n, False{}})

def single_5_x4() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 3n, False{}})

def single_5_states() -> +List<P.Live>:
  [single_5_x0(), single_5_x1(), single_5_x2(), single_5_x3(), single_5_x4()]

def single_5_quiet() -> +List<T.Row>:
  [T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[False{}]}]

def single_5_left8() -> +List<T.Row>:
  [T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[False{}]}, T.Row{[True{}]}]

def single_5_left16() -> +List<T.Row>:
  T.joined_rows(single_5_quiet(), single_5_left8())

def single_5_left24() -> +List<T.Row>:
  T.joined_rows(single_5_quiet(), single_5_left16())

def single_5_left32() -> +List<T.Row>:
  T.joined_rows(single_5_quiet(), single_5_left24())

def single_5_left1() -> +List<T.Row>:
  [T.Row{[True{}]}]

def single_5_left9() -> +List<T.Row>:
  T.joined_rows(single_5_quiet(), single_5_left1())

def single_5_left17() -> +List<T.Row>:
  T.joined_rows(single_5_quiet(), single_5_left9())

def single_5_left25() -> +List<T.Row>:
  T.joined_rows(single_5_quiet(), single_5_left17())

def single_5_left33() -> +List<T.Row>:
  T.joined_rows(single_5_quiet(), single_5_left25())

def single_5_t0() -> P.Live:
  single_5_on(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 5n <> 6n <> 7n <> Nil{}, 0n <> 0n <> Nil{}, 0n, False{}})

def single_5_t16() -> P.Live:
  single_5_on(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.One{M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 5n <> 6n <> 7n <> Nil{}, 20n <> 20n <> Nil{}, 1n, False{}})

def single_5_t32() -> P.Live:
  single_5_on(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 5n <> 6n <> 7n <> Nil{}, 40n <> 40n <> Nil{}, 2n, False{}})

def single_5_t48() -> P.Live:
  single_5_on(P.State{M.Smelt{1n, 1n, 0n, 0, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 5n <> 6n <> 7n <> Nil{}, 0n <> 0n <> Nil{}, 3n, False{}})

def single_5_t64() -> P.Live:
  single_5_on(P.State{M.Smelt{3n, 3n, 0n, 161061296, 0n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> Nil{}, 20n <> 20n <> Nil{}, 4n, False{}})

def single_5_t80() -> P.Live:
  single_5_on(P.State{M.Smelt{4n, 4n, 0n, 375809568, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> Nil{}, 40n <> 40n <> Nil{}, 0n, False{}})

def single_5_t96() -> P.Live:
  single_5_on(P.State{M.Smelt{4n, 3n, 0n, 53686884, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.One{M.Silicon{}, 75161928}, 75161928, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 0n <> 0n <> Nil{}, 1n, False{}})

def single_5_t112() -> P.Live:
  single_5_on(P.State{M.Smelt{6n, 5n, 0n, 268435296, 1n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 20n <> 20n <> Nil{}, 2n, False{}})

def single_5_t128() -> P.Live:
  single_5_on(P.State{M.Smelt{7n, 6n, 0n, 483183456, 1n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 7n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 40n <> 40n <> Nil{}, 3n, False{}})

def single_5_t144() -> P.Live:
  single_5_on(P.State{M.Smelt{7n, 5n, 0n, 161060896, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 0n <> 0n <> Nil{}, 4n, False{}})

def single_5_t160() -> P.Live:
  single_5_on(P.State{M.Smelt{9n, 7n, 0n, 375809184, 1n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Silicon{}, 526133664}, 526133664, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 20n <> 20n <> Nil{}, 0n, False{}})

def single_5_t176() -> P.Live:
  single_5_on(P.State{M.Smelt{9n, 6n, 0n, 53686500, 1n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.One{M.Silicon{}, 75161928}, 75161928, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 40n <> 40n <> Nil{}, 1n, False{}})

def single_5_t192() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 7n, 0n, 268434912, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 0n <> 0n <> Nil{}, 2n, False{}})

def single_5_t208() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 483183072, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 7n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 80n <> 20n <> Nil{}, 3n, False{}})

def single_5_t224() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 8n, 0n, 161060512, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 100n <> 40n <> Nil{}, 4n, False{}})

def single_5_t240() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 375808800, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.One{M.Silicon{}, 526133664}, 526133664, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 180n <> 0n <> Nil{}, 0n, False{}})

def single_5_t256() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 53686116, 1n} <> M.Belt{M.Two{M.Coal{}, 397284544, M.Coal{}, 182536112}, 182536112, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Silicon{}, 75161928}, 75161928, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 260n <> 20n <> Nil{}, 1n, False{}})

def single_5_t272() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 268434528, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 280n <> 40n <> Nil{}, 2n, False{}})

def single_5_t288() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 483182688, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 7n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 60n <> Nil{}, 3n, False{}})

def single_5_t304() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 161060128, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 332860000, M.Sand{}, 112742888}, 112742888, 0n} <> M.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 270n <> 80n <> Nil{}, 4n, False{}})

def single_5_t320() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 375808416, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 526133664}, 526133664, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 100n <> Nil{}, 0n, False{}})

def single_5_t336() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 53685732, 1n} <> M.Belt{M.Two{M.Coal{}, 397284544, M.Coal{}, 182536112}, 182536112, 0n} <> M.Belt{M.Two{M.Sand{}, 397284544, M.Sand{}, 182536112}, 182536112, 0n} <> M.Belt{M.One{M.Silicon{}, 75161928}, 75161928, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 180n <> Nil{}, 1n, False{}})

def single_5_t352() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 268434144, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 483183968, M.Sand{}, 263066736, M.Sand{}, 37580964}, 37580964, 0n} <> M.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 140n <> Nil{}, 2n, False{}})

def single_5_t368() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 483182304, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 7n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 220n <> Nil{}, 3n, False{}})

def single_5_t384() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 161059744, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 332860000, M.Sand{}, 112742888}, 112742888, 0n} <> M.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 270n <> 240n <> Nil{}, 4n, False{}})

def single_5_t400() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 375808032, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 526133664}, 526133664, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 260n <> Nil{}, 0n, False{}})

def single_5_starts() -> {P.init(T.float(single_5())) == single_5_t0() : P.Live}:
  {==}

def single_5_from0() -> {C.run(~P.Live, ~P.step, 16n, single_5_t0()) == single_5_t16() : P.Live}:
  {==}

def single_5_reach16() -> {C.run(~P.Live, ~P.step, 16n, single_5_t0()) == single_5_t16() : P.Live}:
  single_5_from0()

def single_5_from16() -> {C.run(~P.Live, ~P.step, 16n, single_5_t16()) == single_5_t32() : P.Live}:
  {==}

def single_5_reach32() -> {C.run(~P.Live, ~P.step, 32n, single_5_t0()) == single_5_t32() : P.Live}:
  T.run_on(16n, 16n, 32n, single_5_t0(), single_5_t16(), single_5_t32(), {==}, single_5_reach16(), single_5_from16())

def single_5_from32() -> {C.run(~P.Live, ~P.step, 16n, single_5_t32()) == single_5_t48() : P.Live}:
  {==}

def single_5_reach48() -> {C.run(~P.Live, ~P.step, 48n, single_5_t0()) == single_5_t48() : P.Live}:
  T.run_on(32n, 16n, 48n, single_5_t0(), single_5_t32(), single_5_t48(), {==}, single_5_reach32(), single_5_from32())

def single_5_from48() -> {C.run(~P.Live, ~P.step, 16n, single_5_t48()) == single_5_t64() : P.Live}:
  {==}

def single_5_reach64() -> {C.run(~P.Live, ~P.step, 64n, single_5_t0()) == single_5_t64() : P.Live}:
  T.run_on(48n, 16n, 64n, single_5_t0(), single_5_t48(), single_5_t64(), {==}, single_5_reach48(), single_5_from48())

def single_5_from64() -> {C.run(~P.Live, ~P.step, 16n, single_5_t64()) == single_5_t80() : P.Live}:
  {==}

def single_5_reach80() -> {C.run(~P.Live, ~P.step, 80n, single_5_t0()) == single_5_t80() : P.Live}:
  T.run_on(64n, 16n, 80n, single_5_t0(), single_5_t64(), single_5_t80(), {==}, single_5_reach64(), single_5_from64())

def single_5_from80() -> {C.run(~P.Live, ~P.step, 16n, single_5_t80()) == single_5_t96() : P.Live}:
  {==}

def single_5_reach96() -> {C.run(~P.Live, ~P.step, 96n, single_5_t0()) == single_5_t96() : P.Live}:
  T.run_on(80n, 16n, 96n, single_5_t0(), single_5_t80(), single_5_t96(), {==}, single_5_reach80(), single_5_from80())

def single_5_from96() -> {C.run(~P.Live, ~P.step, 16n, single_5_t96()) == single_5_t112() : P.Live}:
  {==}

def single_5_reach112() -> {C.run(~P.Live, ~P.step, 112n, single_5_t0()) == single_5_t112() : P.Live}:
  T.run_on(96n, 16n, 112n, single_5_t0(), single_5_t96(), single_5_t112(), {==}, single_5_reach96(), single_5_from96())

def single_5_from112() -> {C.run(~P.Live, ~P.step, 16n, single_5_t112()) == single_5_t128() : P.Live}:
  {==}

def single_5_reach128() -> {C.run(~P.Live, ~P.step, 128n, single_5_t0()) == single_5_t128() : P.Live}:
  T.run_on(112n, 16n, 128n, single_5_t0(), single_5_t112(), single_5_t128(), {==}, single_5_reach112(), single_5_from112())

def single_5_from128() -> {C.run(~P.Live, ~P.step, 16n, single_5_t128()) == single_5_t144() : P.Live}:
  {==}

def single_5_reach144() -> {C.run(~P.Live, ~P.step, 144n, single_5_t0()) == single_5_t144() : P.Live}:
  T.run_on(128n, 16n, 144n, single_5_t0(), single_5_t128(), single_5_t144(), {==}, single_5_reach128(), single_5_from128())

def single_5_from144() -> {C.run(~P.Live, ~P.step, 16n, single_5_t144()) == single_5_t160() : P.Live}:
  {==}

def single_5_reach160() -> {C.run(~P.Live, ~P.step, 160n, single_5_t0()) == single_5_t160() : P.Live}:
  T.run_on(144n, 16n, 160n, single_5_t0(), single_5_t144(), single_5_t160(), {==}, single_5_reach144(), single_5_from144())

def single_5_from160() -> {C.run(~P.Live, ~P.step, 16n, single_5_t160()) == single_5_t176() : P.Live}:
  {==}

def single_5_reach176() -> {C.run(~P.Live, ~P.step, 176n, single_5_t0()) == single_5_t176() : P.Live}:
  T.run_on(160n, 16n, 176n, single_5_t0(), single_5_t160(), single_5_t176(), {==}, single_5_reach160(), single_5_from160())

def single_5_from176() -> {C.run(~P.Live, ~P.step, 16n, single_5_t176()) == single_5_t192() : P.Live}:
  {==}

def single_5_reach192() -> {C.run(~P.Live, ~P.step, 192n, single_5_t0()) == single_5_t192() : P.Live}:
  T.run_on(176n, 16n, 192n, single_5_t0(), single_5_t176(), single_5_t192(), {==}, single_5_reach176(), single_5_from176())

def single_5_from192() -> {C.run(~P.Live, ~P.step, 16n, single_5_t192()) == single_5_t208() : P.Live}:
  {==}

def single_5_reach208() -> {C.run(~P.Live, ~P.step, 208n, single_5_t0()) == single_5_t208() : P.Live}:
  T.run_on(192n, 16n, 208n, single_5_t0(), single_5_t192(), single_5_t208(), {==}, single_5_reach192(), single_5_from192())

def single_5_from208() -> {C.run(~P.Live, ~P.step, 16n, single_5_t208()) == single_5_t224() : P.Live}:
  {==}

def single_5_reach224() -> {C.run(~P.Live, ~P.step, 224n, single_5_t0()) == single_5_t224() : P.Live}:
  T.run_on(208n, 16n, 224n, single_5_t0(), single_5_t208(), single_5_t224(), {==}, single_5_reach208(), single_5_from208())

def single_5_from224() -> {C.run(~P.Live, ~P.step, 16n, single_5_t224()) == single_5_t240() : P.Live}:
  {==}

def single_5_reach240() -> {C.run(~P.Live, ~P.step, 240n, single_5_t0()) == single_5_t240() : P.Live}:
  T.run_on(224n, 16n, 240n, single_5_t0(), single_5_t224(), single_5_t240(), {==}, single_5_reach224(), single_5_from224())

def single_5_from240() -> {C.run(~P.Live, ~P.step, 16n, single_5_t240()) == single_5_t256() : P.Live}:
  {==}

def single_5_reach256() -> {C.run(~P.Live, ~P.step, 256n, single_5_t0()) == single_5_t256() : P.Live}:
  T.run_on(240n, 16n, 256n, single_5_t0(), single_5_t240(), single_5_t256(), {==}, single_5_reach240(), single_5_from240())

def single_5_from256() -> {C.run(~P.Live, ~P.step, 16n, single_5_t256()) == single_5_t272() : P.Live}:
  {==}

def single_5_reach272() -> {C.run(~P.Live, ~P.step, 272n, single_5_t0()) == single_5_t272() : P.Live}:
  T.run_on(256n, 16n, 272n, single_5_t0(), single_5_t256(), single_5_t272(), {==}, single_5_reach256(), single_5_from256())

def single_5_from272() -> {C.run(~P.Live, ~P.step, 16n, single_5_t272()) == single_5_t288() : P.Live}:
  {==}

def single_5_reach288() -> {C.run(~P.Live, ~P.step, 288n, single_5_t0()) == single_5_t288() : P.Live}:
  T.run_on(272n, 16n, 288n, single_5_t0(), single_5_t272(), single_5_t288(), {==}, single_5_reach272(), single_5_from272())

def single_5_from288() -> {C.run(~P.Live, ~P.step, 16n, single_5_t288()) == single_5_t304() : P.Live}:
  {==}

def single_5_reach304() -> {C.run(~P.Live, ~P.step, 304n, single_5_t0()) == single_5_t304() : P.Live}:
  T.run_on(288n, 16n, 304n, single_5_t0(), single_5_t288(), single_5_t304(), {==}, single_5_reach288(), single_5_from288())

def single_5_from304() -> {C.run(~P.Live, ~P.step, 16n, single_5_t304()) == single_5_t320() : P.Live}:
  {==}

def single_5_reach320() -> {C.run(~P.Live, ~P.step, 320n, single_5_t0()) == single_5_t320() : P.Live}:
  T.run_on(304n, 16n, 320n, single_5_t0(), single_5_t304(), single_5_t320(), {==}, single_5_reach304(), single_5_from304())

def single_5_from320() -> {C.run(~P.Live, ~P.step, 16n, single_5_t320()) == single_5_t336() : P.Live}:
  {==}

def single_5_reach336() -> {C.run(~P.Live, ~P.step, 336n, single_5_t0()) == single_5_t336() : P.Live}:
  T.run_on(320n, 16n, 336n, single_5_t0(), single_5_t320(), single_5_t336(), {==}, single_5_reach320(), single_5_from320())

def single_5_from336() -> {C.run(~P.Live, ~P.step, 16n, single_5_t336()) == single_5_t352() : P.Live}:
  {==}

def single_5_reach352() -> {C.run(~P.Live, ~P.step, 352n, single_5_t0()) == single_5_t352() : P.Live}:
  T.run_on(336n, 16n, 352n, single_5_t0(), single_5_t336(), single_5_t352(), {==}, single_5_reach336(), single_5_from336())

def single_5_from352() -> {C.run(~P.Live, ~P.step, 16n, single_5_t352()) == single_5_t368() : P.Live}:
  {==}

def single_5_reach368() -> {C.run(~P.Live, ~P.step, 368n, single_5_t0()) == single_5_t368() : P.Live}:
  T.run_on(352n, 16n, 368n, single_5_t0(), single_5_t352(), single_5_t368(), {==}, single_5_reach352(), single_5_from352())

def single_5_from368() -> {C.run(~P.Live, ~P.step, 16n, single_5_t368()) == single_5_t384() : P.Live}:
  {==}

def single_5_reach384() -> {C.run(~P.Live, ~P.step, 384n, single_5_t0()) == single_5_t384() : P.Live}:
  T.run_on(368n, 16n, 384n, single_5_t0(), single_5_t368(), single_5_t384(), {==}, single_5_reach368(), single_5_from368())

def single_5_from384() -> {C.run(~P.Live, ~P.step, 16n, single_5_t384()) == single_5_t400() : P.Live}:
  {==}

def single_5_reach400() -> {C.run(~P.Live, ~P.step, 400n, single_5_t0()) == single_5_t400() : P.Live}:
  T.run_on(384n, 16n, 400n, single_5_t0(), single_5_t384(), single_5_t400(), {==}, single_5_reach384(), single_5_from384())

def single_5_from400() -> {C.run(~P.Live, ~P.step, 13n, single_5_t400()) == single_5_t413() : P.Live}:
  {==}

def single_5_reach413() -> {C.run(~P.Live, ~P.step, 413n, single_5_t0()) == single_5_t413() : P.Live}:
  T.run_on(400n, 13n, 413n, single_5_t0(), single_5_t400(), single_5_t413(), {==}, single_5_reach400(), single_5_from400())

def single_5_warm() -> {C.run(~P.Live, ~P.step, 413n, P.init(T.float(single_5()))) == single_5_t413() : P.Live}:
  %Equal.sym(P.Live, P.init(T.float(single_5())), single_5_t0(), single_5_starts()) : {C.run(~P.Live, ~P.step, 413n, _) == single_5_t413() : P.Live}
  single_5_reach413()

def single_5_y0_8() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.One{M.Silicon{}, 169114336}, 169114336, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 255n <> 255n <> Nil{}, 0n, False{}})

def single_5_y0_16() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.One{M.Silicon{}, 319438208}, 319438208, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 295n <> 295n <> Nil{}, 3n, False{}})

def single_5_y0_24() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 469762176}, 469762176, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 275n <> Nil{}, 1n, False{}})

def single_5_y0_32() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 4n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 4n, False{}})

def single_5_y0_40() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 12n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 2n, False{}})

def single_5_z0() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 2n, False{}})

def single_5_l0() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 3n, False{}})

def single_5_go0_0() -> {T.follow(single_5_quiet(), single_5_x0()) == Some{single_5_y0_8()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go0_8() -> {T.follow(single_5_quiet(), single_5_y0_8()) == Some{single_5_y0_16()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go0_16() -> {T.follow(single_5_quiet(), single_5_y0_16()) == Some{single_5_y0_24()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go0_24() -> {T.follow(single_5_quiet(), single_5_y0_24()) == Some{single_5_y0_32()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go0_32() -> {T.follow(single_5_quiet(), single_5_y0_32()) == Some{single_5_y0_40()} : Maybe<&2, P.Live>}:
  {==}

def single_5_ontime0_32() -> {T.follow(single_5_left8(), single_5_y0_32()) == Some{single_5_z0()} : Maybe<&2, P.Live>}:
  {==}

def single_5_late0_40() -> {T.follow(single_5_left1(), single_5_y0_40()) == Some{single_5_l0()} : Maybe<&2, P.Live>}:
  {==}

def single_5_ontime0_24() -> {T.follow(single_5_left16(), single_5_y0_24()) == Some{single_5_z0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left16(), single_5_quiet(), single_5_left8(), single_5_y0_24(), single_5_y0_32(), single_5_z0(), {==}, {==}, single_5_go0_24(), single_5_ontime0_32())

def single_5_ontime0_16() -> {T.follow(single_5_left24(), single_5_y0_16()) == Some{single_5_z0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left24(), single_5_quiet(), single_5_left16(), single_5_y0_16(), single_5_y0_24(), single_5_z0(), {==}, {==}, single_5_go0_16(), single_5_ontime0_24())

def single_5_ontime0_8() -> {T.follow(single_5_left32(), single_5_y0_8()) == Some{single_5_z0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left32(), single_5_quiet(), single_5_left24(), single_5_y0_8(), single_5_y0_16(), single_5_z0(), {==}, {==}, single_5_go0_8(), single_5_ontime0_16())

def single_5_ontime0_0() -> {T.follow(T.plan([0n], T.crafts(1n, Nil{})), single_5_x0()) == Some{single_5_z0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n], T.crafts(1n, Nil{})), single_5_quiet(), single_5_left32(), single_5_x0(), single_5_y0_8(), single_5_z0(), {==}, {==}, single_5_go0_0(), single_5_ontime0_8())

def single_5_late0_32() -> {T.follow(single_5_left9(), single_5_y0_32()) == Some{single_5_l0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left9(), single_5_quiet(), single_5_left1(), single_5_y0_32(), single_5_y0_40(), single_5_l0(), {==}, {==}, single_5_go0_32(), single_5_late0_40())

def single_5_late0_24() -> {T.follow(single_5_left17(), single_5_y0_24()) == Some{single_5_l0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left17(), single_5_quiet(), single_5_left9(), single_5_y0_24(), single_5_y0_32(), single_5_l0(), {==}, {==}, single_5_go0_24(), single_5_late0_32())

def single_5_late0_16() -> {T.follow(single_5_left25(), single_5_y0_16()) == Some{single_5_l0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left25(), single_5_quiet(), single_5_left17(), single_5_y0_16(), single_5_y0_24(), single_5_l0(), {==}, {==}, single_5_go0_16(), single_5_late0_24())

def single_5_late0_8() -> {T.follow(single_5_left33(), single_5_y0_8()) == Some{single_5_l0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left33(), single_5_quiet(), single_5_left25(), single_5_y0_8(), single_5_y0_16(), single_5_l0(), {==}, {==}, single_5_go0_8(), single_5_late0_16())

def single_5_late0_0() -> {T.follow(T.plan([0n], T.late(0n)), single_5_x0()) == Some{single_5_l0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n], T.late(0n)), single_5_quiet(), single_5_left33(), single_5_x0(), single_5_y0_8(), single_5_l0(), {==}, {==}, single_5_go0_0(), single_5_late0_8())

def single_5_y1_8() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.One{M.Silicon{}, 169114336}, 169114336, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 255n <> 255n <> Nil{}, 4n, False{}})

def single_5_y1_16() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.One{M.Silicon{}, 319438208}, 319438208, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 295n <> 295n <> Nil{}, 2n, False{}})

def single_5_y1_24() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 469762176}, 469762176, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 275n <> Nil{}, 0n, False{}})

def single_5_y1_32() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 4n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 3n, False{}})

def single_5_y1_40() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 12n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 1n, False{}})

def single_5_z1() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 1n, False{}})

def single_5_l1() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 2n, False{}})

def single_5_go1_0() -> {T.follow(single_5_quiet(), single_5_x1()) == Some{single_5_y1_8()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go1_8() -> {T.follow(single_5_quiet(), single_5_y1_8()) == Some{single_5_y1_16()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go1_16() -> {T.follow(single_5_quiet(), single_5_y1_16()) == Some{single_5_y1_24()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go1_24() -> {T.follow(single_5_quiet(), single_5_y1_24()) == Some{single_5_y1_32()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go1_32() -> {T.follow(single_5_quiet(), single_5_y1_32()) == Some{single_5_y1_40()} : Maybe<&2, P.Live>}:
  {==}

def single_5_ontime1_32() -> {T.follow(single_5_left8(), single_5_y1_32()) == Some{single_5_z1()} : Maybe<&2, P.Live>}:
  {==}

def single_5_late1_40() -> {T.follow(single_5_left1(), single_5_y1_40()) == Some{single_5_l1()} : Maybe<&2, P.Live>}:
  {==}

def single_5_ontime1_24() -> {T.follow(single_5_left16(), single_5_y1_24()) == Some{single_5_z1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left16(), single_5_quiet(), single_5_left8(), single_5_y1_24(), single_5_y1_32(), single_5_z1(), {==}, {==}, single_5_go1_24(), single_5_ontime1_32())

def single_5_ontime1_16() -> {T.follow(single_5_left24(), single_5_y1_16()) == Some{single_5_z1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left24(), single_5_quiet(), single_5_left16(), single_5_y1_16(), single_5_y1_24(), single_5_z1(), {==}, {==}, single_5_go1_16(), single_5_ontime1_24())

def single_5_ontime1_8() -> {T.follow(single_5_left32(), single_5_y1_8()) == Some{single_5_z1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left32(), single_5_quiet(), single_5_left24(), single_5_y1_8(), single_5_y1_16(), single_5_z1(), {==}, {==}, single_5_go1_8(), single_5_ontime1_16())

def single_5_ontime1_0() -> {T.follow(T.plan([0n], T.crafts(1n, Nil{})), single_5_x1()) == Some{single_5_z1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n], T.crafts(1n, Nil{})), single_5_quiet(), single_5_left32(), single_5_x1(), single_5_y1_8(), single_5_z1(), {==}, {==}, single_5_go1_0(), single_5_ontime1_8())

def single_5_late1_32() -> {T.follow(single_5_left9(), single_5_y1_32()) == Some{single_5_l1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left9(), single_5_quiet(), single_5_left1(), single_5_y1_32(), single_5_y1_40(), single_5_l1(), {==}, {==}, single_5_go1_32(), single_5_late1_40())

def single_5_late1_24() -> {T.follow(single_5_left17(), single_5_y1_24()) == Some{single_5_l1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left17(), single_5_quiet(), single_5_left9(), single_5_y1_24(), single_5_y1_32(), single_5_l1(), {==}, {==}, single_5_go1_24(), single_5_late1_32())

def single_5_late1_16() -> {T.follow(single_5_left25(), single_5_y1_16()) == Some{single_5_l1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left25(), single_5_quiet(), single_5_left17(), single_5_y1_16(), single_5_y1_24(), single_5_l1(), {==}, {==}, single_5_go1_16(), single_5_late1_24())

def single_5_late1_8() -> {T.follow(single_5_left33(), single_5_y1_8()) == Some{single_5_l1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left33(), single_5_quiet(), single_5_left25(), single_5_y1_8(), single_5_y1_16(), single_5_l1(), {==}, {==}, single_5_go1_8(), single_5_late1_16())

def single_5_late1_0() -> {T.follow(T.plan([0n], T.late(0n)), single_5_x1()) == Some{single_5_l1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n], T.late(0n)), single_5_quiet(), single_5_left33(), single_5_x1(), single_5_y1_8(), single_5_l1(), {==}, {==}, single_5_go1_0(), single_5_late1_8())

def single_5_y2_8() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.One{M.Silicon{}, 169114336}, 169114336, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 255n <> 255n <> Nil{}, 3n, False{}})

def single_5_y2_16() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.One{M.Silicon{}, 319438208}, 319438208, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 295n <> 295n <> Nil{}, 1n, False{}})

def single_5_y2_24() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 469762176}, 469762176, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 275n <> Nil{}, 4n, False{}})

def single_5_y2_32() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 4n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 2n, False{}})

def single_5_y2_40() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 12n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 0n, False{}})

def single_5_z2() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 0n, False{}})

def single_5_l2() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 1n, False{}})

def single_5_go2_0() -> {T.follow(single_5_quiet(), single_5_x2()) == Some{single_5_y2_8()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go2_8() -> {T.follow(single_5_quiet(), single_5_y2_8()) == Some{single_5_y2_16()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go2_16() -> {T.follow(single_5_quiet(), single_5_y2_16()) == Some{single_5_y2_24()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go2_24() -> {T.follow(single_5_quiet(), single_5_y2_24()) == Some{single_5_y2_32()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go2_32() -> {T.follow(single_5_quiet(), single_5_y2_32()) == Some{single_5_y2_40()} : Maybe<&2, P.Live>}:
  {==}

def single_5_ontime2_32() -> {T.follow(single_5_left8(), single_5_y2_32()) == Some{single_5_z2()} : Maybe<&2, P.Live>}:
  {==}

def single_5_late2_40() -> {T.follow(single_5_left1(), single_5_y2_40()) == Some{single_5_l2()} : Maybe<&2, P.Live>}:
  {==}

def single_5_ontime2_24() -> {T.follow(single_5_left16(), single_5_y2_24()) == Some{single_5_z2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left16(), single_5_quiet(), single_5_left8(), single_5_y2_24(), single_5_y2_32(), single_5_z2(), {==}, {==}, single_5_go2_24(), single_5_ontime2_32())

def single_5_ontime2_16() -> {T.follow(single_5_left24(), single_5_y2_16()) == Some{single_5_z2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left24(), single_5_quiet(), single_5_left16(), single_5_y2_16(), single_5_y2_24(), single_5_z2(), {==}, {==}, single_5_go2_16(), single_5_ontime2_24())

def single_5_ontime2_8() -> {T.follow(single_5_left32(), single_5_y2_8()) == Some{single_5_z2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left32(), single_5_quiet(), single_5_left24(), single_5_y2_8(), single_5_y2_16(), single_5_z2(), {==}, {==}, single_5_go2_8(), single_5_ontime2_16())

def single_5_ontime2_0() -> {T.follow(T.plan([0n], T.crafts(1n, Nil{})), single_5_x2()) == Some{single_5_z2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n], T.crafts(1n, Nil{})), single_5_quiet(), single_5_left32(), single_5_x2(), single_5_y2_8(), single_5_z2(), {==}, {==}, single_5_go2_0(), single_5_ontime2_8())

def single_5_late2_32() -> {T.follow(single_5_left9(), single_5_y2_32()) == Some{single_5_l2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left9(), single_5_quiet(), single_5_left1(), single_5_y2_32(), single_5_y2_40(), single_5_l2(), {==}, {==}, single_5_go2_32(), single_5_late2_40())

def single_5_late2_24() -> {T.follow(single_5_left17(), single_5_y2_24()) == Some{single_5_l2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left17(), single_5_quiet(), single_5_left9(), single_5_y2_24(), single_5_y2_32(), single_5_l2(), {==}, {==}, single_5_go2_24(), single_5_late2_32())

def single_5_late2_16() -> {T.follow(single_5_left25(), single_5_y2_16()) == Some{single_5_l2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left25(), single_5_quiet(), single_5_left17(), single_5_y2_16(), single_5_y2_24(), single_5_l2(), {==}, {==}, single_5_go2_16(), single_5_late2_24())

def single_5_late2_8() -> {T.follow(single_5_left33(), single_5_y2_8()) == Some{single_5_l2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left33(), single_5_quiet(), single_5_left25(), single_5_y2_8(), single_5_y2_16(), single_5_l2(), {==}, {==}, single_5_go2_8(), single_5_late2_16())

def single_5_late2_0() -> {T.follow(T.plan([0n], T.late(0n)), single_5_x2()) == Some{single_5_l2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n], T.late(0n)), single_5_quiet(), single_5_left33(), single_5_x2(), single_5_y2_8(), single_5_l2(), {==}, {==}, single_5_go2_0(), single_5_late2_8())

def single_5_y3_8() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.One{M.Silicon{}, 169114336}, 169114336, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 255n <> 255n <> Nil{}, 2n, False{}})

def single_5_y3_16() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.One{M.Silicon{}, 319438208}, 319438208, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 295n <> 295n <> Nil{}, 0n, False{}})

def single_5_y3_24() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 469762176}, 469762176, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 275n <> Nil{}, 3n, False{}})

def single_5_y3_32() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 4n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 1n, False{}})

def single_5_y3_40() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 12n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 4n, False{}})

def single_5_z3() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 4n, False{}})

def single_5_l3() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 0n, False{}})

def single_5_go3_0() -> {T.follow(single_5_quiet(), single_5_x3()) == Some{single_5_y3_8()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go3_8() -> {T.follow(single_5_quiet(), single_5_y3_8()) == Some{single_5_y3_16()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go3_16() -> {T.follow(single_5_quiet(), single_5_y3_16()) == Some{single_5_y3_24()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go3_24() -> {T.follow(single_5_quiet(), single_5_y3_24()) == Some{single_5_y3_32()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go3_32() -> {T.follow(single_5_quiet(), single_5_y3_32()) == Some{single_5_y3_40()} : Maybe<&2, P.Live>}:
  {==}

def single_5_ontime3_32() -> {T.follow(single_5_left8(), single_5_y3_32()) == Some{single_5_z3()} : Maybe<&2, P.Live>}:
  {==}

def single_5_late3_40() -> {T.follow(single_5_left1(), single_5_y3_40()) == Some{single_5_l3()} : Maybe<&2, P.Live>}:
  {==}

def single_5_ontime3_24() -> {T.follow(single_5_left16(), single_5_y3_24()) == Some{single_5_z3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left16(), single_5_quiet(), single_5_left8(), single_5_y3_24(), single_5_y3_32(), single_5_z3(), {==}, {==}, single_5_go3_24(), single_5_ontime3_32())

def single_5_ontime3_16() -> {T.follow(single_5_left24(), single_5_y3_16()) == Some{single_5_z3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left24(), single_5_quiet(), single_5_left16(), single_5_y3_16(), single_5_y3_24(), single_5_z3(), {==}, {==}, single_5_go3_16(), single_5_ontime3_24())

def single_5_ontime3_8() -> {T.follow(single_5_left32(), single_5_y3_8()) == Some{single_5_z3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left32(), single_5_quiet(), single_5_left24(), single_5_y3_8(), single_5_y3_16(), single_5_z3(), {==}, {==}, single_5_go3_8(), single_5_ontime3_16())

def single_5_ontime3_0() -> {T.follow(T.plan([0n], T.crafts(1n, Nil{})), single_5_x3()) == Some{single_5_z3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n], T.crafts(1n, Nil{})), single_5_quiet(), single_5_left32(), single_5_x3(), single_5_y3_8(), single_5_z3(), {==}, {==}, single_5_go3_0(), single_5_ontime3_8())

def single_5_late3_32() -> {T.follow(single_5_left9(), single_5_y3_32()) == Some{single_5_l3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left9(), single_5_quiet(), single_5_left1(), single_5_y3_32(), single_5_y3_40(), single_5_l3(), {==}, {==}, single_5_go3_32(), single_5_late3_40())

def single_5_late3_24() -> {T.follow(single_5_left17(), single_5_y3_24()) == Some{single_5_l3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left17(), single_5_quiet(), single_5_left9(), single_5_y3_24(), single_5_y3_32(), single_5_l3(), {==}, {==}, single_5_go3_24(), single_5_late3_32())

def single_5_late3_16() -> {T.follow(single_5_left25(), single_5_y3_16()) == Some{single_5_l3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left25(), single_5_quiet(), single_5_left17(), single_5_y3_16(), single_5_y3_24(), single_5_l3(), {==}, {==}, single_5_go3_16(), single_5_late3_24())

def single_5_late3_8() -> {T.follow(single_5_left33(), single_5_y3_8()) == Some{single_5_l3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left33(), single_5_quiet(), single_5_left25(), single_5_y3_8(), single_5_y3_16(), single_5_l3(), {==}, {==}, single_5_go3_8(), single_5_late3_16())

def single_5_late3_0() -> {T.follow(T.plan([0n], T.late(0n)), single_5_x3()) == Some{single_5_l3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n], T.late(0n)), single_5_quiet(), single_5_left33(), single_5_x3(), single_5_y3_8(), single_5_l3(), {==}, {==}, single_5_go3_0(), single_5_late3_8())

def single_5_y4_8() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.One{M.Silicon{}, 169114336}, 169114336, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 255n <> 255n <> Nil{}, 1n, False{}})

def single_5_y4_16() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.One{M.Silicon{}, 319438208}, 319438208, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 295n <> 295n <> Nil{}, 4n, False{}})

def single_5_y4_24() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 469762176}, 469762176, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 275n <> Nil{}, 2n, False{}})

def single_5_y4_32() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 4n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 0n, False{}})

def single_5_y4_40() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 12n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 3n, False{}})

def single_5_z4() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 3n, False{}})

def single_5_l4() -> P.Live:
  single_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 4n, False{}})

def single_5_go4_0() -> {T.follow(single_5_quiet(), single_5_x4()) == Some{single_5_y4_8()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go4_8() -> {T.follow(single_5_quiet(), single_5_y4_8()) == Some{single_5_y4_16()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go4_16() -> {T.follow(single_5_quiet(), single_5_y4_16()) == Some{single_5_y4_24()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go4_24() -> {T.follow(single_5_quiet(), single_5_y4_24()) == Some{single_5_y4_32()} : Maybe<&2, P.Live>}:
  {==}

def single_5_go4_32() -> {T.follow(single_5_quiet(), single_5_y4_32()) == Some{single_5_y4_40()} : Maybe<&2, P.Live>}:
  {==}

def single_5_ontime4_32() -> {T.follow(single_5_left8(), single_5_y4_32()) == Some{single_5_z4()} : Maybe<&2, P.Live>}:
  {==}

def single_5_late4_40() -> {T.follow(single_5_left1(), single_5_y4_40()) == Some{single_5_l4()} : Maybe<&2, P.Live>}:
  {==}

def single_5_ontime4_24() -> {T.follow(single_5_left16(), single_5_y4_24()) == Some{single_5_z4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left16(), single_5_quiet(), single_5_left8(), single_5_y4_24(), single_5_y4_32(), single_5_z4(), {==}, {==}, single_5_go4_24(), single_5_ontime4_32())

def single_5_ontime4_16() -> {T.follow(single_5_left24(), single_5_y4_16()) == Some{single_5_z4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left24(), single_5_quiet(), single_5_left16(), single_5_y4_16(), single_5_y4_24(), single_5_z4(), {==}, {==}, single_5_go4_16(), single_5_ontime4_24())

def single_5_ontime4_8() -> {T.follow(single_5_left32(), single_5_y4_8()) == Some{single_5_z4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left32(), single_5_quiet(), single_5_left24(), single_5_y4_8(), single_5_y4_16(), single_5_z4(), {==}, {==}, single_5_go4_8(), single_5_ontime4_16())

def single_5_ontime4_0() -> {T.follow(T.plan([0n], T.crafts(1n, Nil{})), single_5_x4()) == Some{single_5_z4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n], T.crafts(1n, Nil{})), single_5_quiet(), single_5_left32(), single_5_x4(), single_5_y4_8(), single_5_z4(), {==}, {==}, single_5_go4_0(), single_5_ontime4_8())

def single_5_late4_32() -> {T.follow(single_5_left9(), single_5_y4_32()) == Some{single_5_l4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left9(), single_5_quiet(), single_5_left1(), single_5_y4_32(), single_5_y4_40(), single_5_l4(), {==}, {==}, single_5_go4_32(), single_5_late4_40())

def single_5_late4_24() -> {T.follow(single_5_left17(), single_5_y4_24()) == Some{single_5_l4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left17(), single_5_quiet(), single_5_left9(), single_5_y4_24(), single_5_y4_32(), single_5_l4(), {==}, {==}, single_5_go4_24(), single_5_late4_32())

def single_5_late4_16() -> {T.follow(single_5_left25(), single_5_y4_16()) == Some{single_5_l4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left25(), single_5_quiet(), single_5_left17(), single_5_y4_16(), single_5_y4_24(), single_5_l4(), {==}, {==}, single_5_go4_16(), single_5_late4_24())

def single_5_late4_8() -> {T.follow(single_5_left33(), single_5_y4_8()) == Some{single_5_l4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, single_5_left33(), single_5_quiet(), single_5_left25(), single_5_y4_8(), single_5_y4_16(), single_5_l4(), {==}, {==}, single_5_go4_8(), single_5_late4_16())

def single_5_late4_0() -> {T.follow(T.plan([0n], T.late(0n)), single_5_x4()) == Some{single_5_l4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n], T.late(0n)), single_5_quiet(), single_5_left33(), single_5_x4(), single_5_y4_8(), single_5_l4(), {==}, {==}, single_5_go4_0(), single_5_late4_8())

def single_5_from5_on() -> +List<P.Live>:
  Nil{}

def single_5_from4_on() -> +List<P.Live>:
  single_5_x4() <> single_5_from5_on()

def single_5_from3_on() -> +List<P.Live>:
  single_5_x3() <> single_5_from4_on()

def single_5_from2_on() -> +List<P.Live>:
  single_5_x2() <> single_5_from3_on()

def single_5_from1_on() -> +List<P.Live>:
  single_5_x1() <> single_5_from2_on()

def single_5_ontime_from5() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_from5_on(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states())):
  T.loops_none(single_5_from5_on(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states(), {==})

def single_5_ontime_from4() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_from4_on(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states())):
  T.loops_go(single_5_from4_on(), single_5_x4(), single_5_from5_on(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states(), single_5_z4(), {==}, single_5_ontime4_0(), {==}, single_5_ontime_from5())

def single_5_ontime_from3() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_from3_on(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states())):
  T.loops_go(single_5_from3_on(), single_5_x3(), single_5_from4_on(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states(), single_5_z3(), {==}, single_5_ontime3_0(), {==}, single_5_ontime_from4())

def single_5_ontime_from2() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_from2_on(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states())):
  T.loops_go(single_5_from2_on(), single_5_x2(), single_5_from3_on(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states(), single_5_z2(), {==}, single_5_ontime2_0(), {==}, single_5_ontime_from3())

def single_5_ontime_from1() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_from1_on(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states())):
  T.loops_go(single_5_from1_on(), single_5_x1(), single_5_from2_on(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states(), single_5_z1(), {==}, single_5_ontime1_0(), {==}, single_5_ontime_from2())

def single_5_ontime_from0() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_states(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states())):
  T.loops_go(single_5_states(), single_5_x0(), single_5_from1_on(), T.plan([0n], T.crafts(1n, Nil{})), 1n, single_5_states(), single_5_z0(), {==}, single_5_ontime0_0(), {==}, single_5_ontime_from1())

def single_5_late_from5() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_from5_on(), T.plan([0n], T.late(0n)), 1n, single_5_states())):
  T.loops_none(single_5_from5_on(), T.plan([0n], T.late(0n)), 1n, single_5_states(), {==})

def single_5_late_from4() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_from4_on(), T.plan([0n], T.late(0n)), 1n, single_5_states())):
  T.loops_go(single_5_from4_on(), single_5_x4(), single_5_from5_on(), T.plan([0n], T.late(0n)), 1n, single_5_states(), single_5_l4(), {==}, single_5_late4_0(), {==}, single_5_late_from5())

def single_5_late_from3() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_from3_on(), T.plan([0n], T.late(0n)), 1n, single_5_states())):
  T.loops_go(single_5_from3_on(), single_5_x3(), single_5_from4_on(), T.plan([0n], T.late(0n)), 1n, single_5_states(), single_5_l3(), {==}, single_5_late3_0(), {==}, single_5_late_from4())

def single_5_late_from2() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_from2_on(), T.plan([0n], T.late(0n)), 1n, single_5_states())):
  T.loops_go(single_5_from2_on(), single_5_x2(), single_5_from3_on(), T.plan([0n], T.late(0n)), 1n, single_5_states(), single_5_l2(), {==}, single_5_late2_0(), {==}, single_5_late_from3())

def single_5_late_from1() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_from1_on(), T.plan([0n], T.late(0n)), 1n, single_5_states())):
  T.loops_go(single_5_from1_on(), single_5_x1(), single_5_from2_on(), T.plan([0n], T.late(0n)), 1n, single_5_states(), single_5_l1(), {==}, single_5_late1_0(), {==}, single_5_late_from2())

def single_5_late_from0() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, single_5_states(), T.plan([0n], T.late(0n)), 1n, single_5_states())):
  T.loops_go(single_5_states(), single_5_x0(), single_5_from1_on(), T.plan([0n], T.late(0n)), 1n, single_5_states(), single_5_l0(), {==}, single_5_late0_0(), {==}, single_5_late_from1())

def single_5_meets() -> M.Yes(T.quick(single_5(), 413n, T.Cover{[0n], 0n, single_5_states()})):
  T.quick_named(single_5(), 413n, [0n], 0n, single_5_states(), single_5_t413(), 1n, {==}, single_5_warm(), {==}, {==}, {==}, {==}, single_5_ontime_from0(), single_5_late_from0())

def single_5_n0() -> V.Tally<P.Live>:
  V.Tally{0n, 0n, 0n, single_5_nominal(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 5n <> 6n <> 7n <> Nil{}, 0n <> 0n <> Nil{}, 0n, False{}})}

def single_5_n16() -> V.Tally<P.Live>:
  V.Tally{0n, 1n, 1n, single_5_nominal(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.One{M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 5n <> 6n <> 7n <> Nil{}, 20n <> 20n <> Nil{}, 1n, False{}})}

def single_5_n32() -> V.Tally<P.Live>:
  V.Tally{0n, 2n, 2n, single_5_nominal(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 5n <> 6n <> 7n <> Nil{}, 40n <> 40n <> Nil{}, 2n, False{}})}

def single_5_n48() -> V.Tally<P.Live>:
  V.Tally{0n, 4n, 4n, single_5_nominal(P.State{M.Smelt{1n, 1n, 0n, 0, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 5n <> 6n <> 7n <> Nil{}, 0n <> 0n <> Nil{}, 3n, False{}})}

def single_5_n64() -> V.Tally<P.Live>:
  V.Tally{0n, 5n, 5n, single_5_nominal(P.State{M.Smelt{3n, 3n, 0n, 12, 0n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> Nil{}, 20n <> 20n <> Nil{}, 4n, False{}})}

def single_5_n80() -> V.Tally<P.Live>:
  V.Tally{0n, 6n, 6n, single_5_nominal(P.State{M.Smelt{4n, 4n, 0n, 28, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> Nil{}, 40n <> 40n <> Nil{}, 0n, False{}})}

def single_5_n96() -> V.Tally<P.Live>:
  V.Tally{0n, 8n, 8n, single_5_nominal(P.State{M.Smelt{4n, 3n, 0n, 4, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 0n <> 0n <> Nil{}, 1n, False{}})}

def single_5_n112() -> V.Tally<P.Live>:
  V.Tally{0n, 9n, 9n, single_5_nominal(P.State{M.Smelt{6n, 5n, 0n, 20, 1n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 20n <> 20n <> Nil{}, 2n, False{}})}

def single_5_n128() -> V.Tally<P.Live>:
  V.Tally{1n, 10n, 10n, single_5_nominal(P.State{M.Smelt{7n, 6n, 0n, 36, 1n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 8n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 40n <> 40n <> Nil{}, 3n, False{}})}

def single_5_n144() -> V.Tally<P.Live>:
  V.Tally{1n, 12n, 12n, single_5_nominal(P.State{M.Smelt{7n, 5n, 0n, 12, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 0n <> 0n <> Nil{}, 4n, False{}})}

def single_5_n160() -> V.Tally<P.Live>:
  V.Tally{2n, 13n, 13n, single_5_nominal(P.State{M.Smelt{9n, 7n, 0n, 28, 1n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 20n <> 20n <> Nil{}, 0n, False{}})}

def single_5_n176() -> V.Tally<P.Live>:
  V.Tally{2n, 14n, 14n, single_5_nominal(P.State{M.Smelt{9n, 6n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 40n <> 40n <> Nil{}, 1n, False{}})}

def single_5_n192() -> V.Tally<P.Live>:
  V.Tally{2n, 16n, 16n, single_5_nominal(P.State{M.Smelt{10n, 7n, 0n, 20, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 0n <> 0n <> Nil{}, 2n, False{}})}

def single_5_n208() -> V.Tally<P.Live>:
  V.Tally{3n, 16n, 17n, single_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 36, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 8n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 80n <> 20n <> Nil{}, 3n, False{}})}

def single_5_n224() -> V.Tally<P.Live>:
  V.Tally{3n, 17n, 18n, single_5_nominal(P.State{M.Smelt{10n, 8n, 0n, 12, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 100n <> 40n <> Nil{}, 4n, False{}})}

def single_5_n240() -> V.Tally<P.Live>:
  V.Tally{4n, 17n, 20n, single_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 28, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 180n <> 0n <> Nil{}, 0n, False{}})}

def single_5_n256() -> V.Tally<P.Live>:
  V.Tally{4n, 17n, 21n, single_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 260n <> 20n <> Nil{}, 1n, False{}})}

def single_5_n272() -> V.Tally<P.Live>:
  V.Tally{4n, 18n, 22n, single_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 20, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 280n <> 40n <> Nil{}, 2n, False{}})}

def single_5_n288() -> V.Tally<P.Live>:
  V.Tally{5n, 18n, 23n, single_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 36, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 8n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 60n <> Nil{}, 3n, False{}})}

def single_5_n304() -> V.Tally<P.Live>:
  V.Tally{5n, 19n, 24n, single_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 12, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 351650496, M.Sand{}, 131533368}, 131533368, 0n} <> M.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 275n <> 80n <> Nil{}, 4n, False{}})}

def single_5_n320() -> V.Tally<P.Live>:
  V.Tally{6n, 19n, 25n, single_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 28, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 100n <> Nil{}, 0n, False{}})}

def single_5_n336() -> V.Tally<P.Live>:
  V.Tally{6n, 19n, 25n, single_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 180n <> Nil{}, 1n, False{}})}

def single_5_n352() -> V.Tally<P.Live>:
  V.Tally{6n, 20n, 27n, single_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 20, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 501974464, M.Sand{}, 281857216, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 140n <> Nil{}, 2n, False{}})}

def single_5_n368() -> V.Tally<P.Live>:
  V.Tally{7n, 20n, 27n, single_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 36, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 8n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 220n <> Nil{}, 3n, False{}})}

def single_5_n384() -> V.Tally<P.Live>:
  V.Tally{7n, 21n, 28n, single_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 12, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 351650496, M.Sand{}, 131533368}, 131533368, 0n} <> M.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 275n <> 240n <> Nil{}, 4n, False{}})}

def single_5_n400() -> V.Tally<P.Live>:
  V.Tally{8n, 21n, 29n, single_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 28, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 260n <> Nil{}, 0n, False{}})}

def single_5_n416() -> V.Tally<P.Live>:
  V.Tally{8n, 21n, 29n, single_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 1n, False{}})}

def single_5_job_starts() -> {single_5_n0() == V.fresh(P.Live, P.init(P.job(single_5()))) : V.Tally<P.Live>}:
  {==}

def single_5_count0() -> {T.tallied(16n, single_5_n0()) == single_5_n16() : V.Tally<P.Live>}:
  {==}

def single_5_upto16() -> {T.tallied(16n, single_5_n0()) == single_5_n16() : V.Tally<P.Live>}:
  single_5_count0()

def single_5_count16() -> {T.tallied(16n, single_5_n16()) == single_5_n32() : V.Tally<P.Live>}:
  {==}

def single_5_upto32() -> {T.tallied(32n, single_5_n0()) == single_5_n32() : V.Tally<P.Live>}:
  T.tally_on(16n, 16n, 32n, single_5_n0(), single_5_n16(), single_5_n32(), {==}, single_5_upto16(), single_5_count16())

def single_5_count32() -> {T.tallied(16n, single_5_n32()) == single_5_n48() : V.Tally<P.Live>}:
  {==}

def single_5_upto48() -> {T.tallied(48n, single_5_n0()) == single_5_n48() : V.Tally<P.Live>}:
  T.tally_on(32n, 16n, 48n, single_5_n0(), single_5_n32(), single_5_n48(), {==}, single_5_upto32(), single_5_count32())

def single_5_count48() -> {T.tallied(16n, single_5_n48()) == single_5_n64() : V.Tally<P.Live>}:
  {==}

def single_5_upto64() -> {T.tallied(64n, single_5_n0()) == single_5_n64() : V.Tally<P.Live>}:
  T.tally_on(48n, 16n, 64n, single_5_n0(), single_5_n48(), single_5_n64(), {==}, single_5_upto48(), single_5_count48())

def single_5_count64() -> {T.tallied(16n, single_5_n64()) == single_5_n80() : V.Tally<P.Live>}:
  {==}

def single_5_upto80() -> {T.tallied(80n, single_5_n0()) == single_5_n80() : V.Tally<P.Live>}:
  T.tally_on(64n, 16n, 80n, single_5_n0(), single_5_n64(), single_5_n80(), {==}, single_5_upto64(), single_5_count64())

def single_5_count80() -> {T.tallied(16n, single_5_n80()) == single_5_n96() : V.Tally<P.Live>}:
  {==}

def single_5_upto96() -> {T.tallied(96n, single_5_n0()) == single_5_n96() : V.Tally<P.Live>}:
  T.tally_on(80n, 16n, 96n, single_5_n0(), single_5_n80(), single_5_n96(), {==}, single_5_upto80(), single_5_count80())

def single_5_count96() -> {T.tallied(16n, single_5_n96()) == single_5_n112() : V.Tally<P.Live>}:
  {==}

def single_5_upto112() -> {T.tallied(112n, single_5_n0()) == single_5_n112() : V.Tally<P.Live>}:
  T.tally_on(96n, 16n, 112n, single_5_n0(), single_5_n96(), single_5_n112(), {==}, single_5_upto96(), single_5_count96())

def single_5_count112() -> {T.tallied(16n, single_5_n112()) == single_5_n128() : V.Tally<P.Live>}:
  {==}

def single_5_upto128() -> {T.tallied(128n, single_5_n0()) == single_5_n128() : V.Tally<P.Live>}:
  T.tally_on(112n, 16n, 128n, single_5_n0(), single_5_n112(), single_5_n128(), {==}, single_5_upto112(), single_5_count112())

def single_5_count128() -> {T.tallied(16n, single_5_n128()) == single_5_n144() : V.Tally<P.Live>}:
  {==}

def single_5_upto144() -> {T.tallied(144n, single_5_n0()) == single_5_n144() : V.Tally<P.Live>}:
  T.tally_on(128n, 16n, 144n, single_5_n0(), single_5_n128(), single_5_n144(), {==}, single_5_upto128(), single_5_count128())

def single_5_count144() -> {T.tallied(16n, single_5_n144()) == single_5_n160() : V.Tally<P.Live>}:
  {==}

def single_5_upto160() -> {T.tallied(160n, single_5_n0()) == single_5_n160() : V.Tally<P.Live>}:
  T.tally_on(144n, 16n, 160n, single_5_n0(), single_5_n144(), single_5_n160(), {==}, single_5_upto144(), single_5_count144())

def single_5_count160() -> {T.tallied(16n, single_5_n160()) == single_5_n176() : V.Tally<P.Live>}:
  {==}

def single_5_upto176() -> {T.tallied(176n, single_5_n0()) == single_5_n176() : V.Tally<P.Live>}:
  T.tally_on(160n, 16n, 176n, single_5_n0(), single_5_n160(), single_5_n176(), {==}, single_5_upto160(), single_5_count160())

def single_5_count176() -> {T.tallied(16n, single_5_n176()) == single_5_n192() : V.Tally<P.Live>}:
  {==}

def single_5_upto192() -> {T.tallied(192n, single_5_n0()) == single_5_n192() : V.Tally<P.Live>}:
  T.tally_on(176n, 16n, 192n, single_5_n0(), single_5_n176(), single_5_n192(), {==}, single_5_upto176(), single_5_count176())

def single_5_count192() -> {T.tallied(16n, single_5_n192()) == single_5_n208() : V.Tally<P.Live>}:
  {==}

def single_5_upto208() -> {T.tallied(208n, single_5_n0()) == single_5_n208() : V.Tally<P.Live>}:
  T.tally_on(192n, 16n, 208n, single_5_n0(), single_5_n192(), single_5_n208(), {==}, single_5_upto192(), single_5_count192())

def single_5_count208() -> {T.tallied(16n, single_5_n208()) == single_5_n224() : V.Tally<P.Live>}:
  {==}

def single_5_upto224() -> {T.tallied(224n, single_5_n0()) == single_5_n224() : V.Tally<P.Live>}:
  T.tally_on(208n, 16n, 224n, single_5_n0(), single_5_n208(), single_5_n224(), {==}, single_5_upto208(), single_5_count208())

def single_5_count224() -> {T.tallied(16n, single_5_n224()) == single_5_n240() : V.Tally<P.Live>}:
  {==}

def single_5_upto240() -> {T.tallied(240n, single_5_n0()) == single_5_n240() : V.Tally<P.Live>}:
  T.tally_on(224n, 16n, 240n, single_5_n0(), single_5_n224(), single_5_n240(), {==}, single_5_upto224(), single_5_count224())

def single_5_count240() -> {T.tallied(16n, single_5_n240()) == single_5_n256() : V.Tally<P.Live>}:
  {==}

def single_5_upto256() -> {T.tallied(256n, single_5_n0()) == single_5_n256() : V.Tally<P.Live>}:
  T.tally_on(240n, 16n, 256n, single_5_n0(), single_5_n240(), single_5_n256(), {==}, single_5_upto240(), single_5_count240())

def single_5_count256() -> {T.tallied(16n, single_5_n256()) == single_5_n272() : V.Tally<P.Live>}:
  {==}

def single_5_upto272() -> {T.tallied(272n, single_5_n0()) == single_5_n272() : V.Tally<P.Live>}:
  T.tally_on(256n, 16n, 272n, single_5_n0(), single_5_n256(), single_5_n272(), {==}, single_5_upto256(), single_5_count256())

def single_5_count272() -> {T.tallied(16n, single_5_n272()) == single_5_n288() : V.Tally<P.Live>}:
  {==}

def single_5_upto288() -> {T.tallied(288n, single_5_n0()) == single_5_n288() : V.Tally<P.Live>}:
  T.tally_on(272n, 16n, 288n, single_5_n0(), single_5_n272(), single_5_n288(), {==}, single_5_upto272(), single_5_count272())

def single_5_count288() -> {T.tallied(16n, single_5_n288()) == single_5_n304() : V.Tally<P.Live>}:
  {==}

def single_5_upto304() -> {T.tallied(304n, single_5_n0()) == single_5_n304() : V.Tally<P.Live>}:
  T.tally_on(288n, 16n, 304n, single_5_n0(), single_5_n288(), single_5_n304(), {==}, single_5_upto288(), single_5_count288())

def single_5_count304() -> {T.tallied(16n, single_5_n304()) == single_5_n320() : V.Tally<P.Live>}:
  {==}

def single_5_upto320() -> {T.tallied(320n, single_5_n0()) == single_5_n320() : V.Tally<P.Live>}:
  T.tally_on(304n, 16n, 320n, single_5_n0(), single_5_n304(), single_5_n320(), {==}, single_5_upto304(), single_5_count304())

def single_5_count320() -> {T.tallied(16n, single_5_n320()) == single_5_n336() : V.Tally<P.Live>}:
  {==}

def single_5_upto336() -> {T.tallied(336n, single_5_n0()) == single_5_n336() : V.Tally<P.Live>}:
  T.tally_on(320n, 16n, 336n, single_5_n0(), single_5_n320(), single_5_n336(), {==}, single_5_upto320(), single_5_count320())

def single_5_count336() -> {T.tallied(16n, single_5_n336()) == single_5_n352() : V.Tally<P.Live>}:
  {==}

def single_5_upto352() -> {T.tallied(352n, single_5_n0()) == single_5_n352() : V.Tally<P.Live>}:
  T.tally_on(336n, 16n, 352n, single_5_n0(), single_5_n336(), single_5_n352(), {==}, single_5_upto336(), single_5_count336())

def single_5_count352() -> {T.tallied(16n, single_5_n352()) == single_5_n368() : V.Tally<P.Live>}:
  {==}

def single_5_upto368() -> {T.tallied(368n, single_5_n0()) == single_5_n368() : V.Tally<P.Live>}:
  T.tally_on(352n, 16n, 368n, single_5_n0(), single_5_n352(), single_5_n368(), {==}, single_5_upto352(), single_5_count352())

def single_5_count368() -> {T.tallied(16n, single_5_n368()) == single_5_n384() : V.Tally<P.Live>}:
  {==}

def single_5_upto384() -> {T.tallied(384n, single_5_n0()) == single_5_n384() : V.Tally<P.Live>}:
  T.tally_on(368n, 16n, 384n, single_5_n0(), single_5_n368(), single_5_n384(), {==}, single_5_upto368(), single_5_count368())

def single_5_count384() -> {T.tallied(16n, single_5_n384()) == single_5_n400() : V.Tally<P.Live>}:
  {==}

def single_5_upto400() -> {T.tallied(400n, single_5_n0()) == single_5_n400() : V.Tally<P.Live>}:
  T.tally_on(384n, 16n, 400n, single_5_n0(), single_5_n384(), single_5_n400(), {==}, single_5_upto384(), single_5_count384())

def single_5_count400() -> {T.tallied(16n, single_5_n400()) == single_5_n416() : V.Tally<P.Live>}:
  {==}

def single_5_upto416() -> {T.tallied(416n, single_5_n0()) == single_5_n416() : V.Tally<P.Live>}:
  T.tally_on(400n, 16n, 416n, single_5_n0(), single_5_n400(), single_5_n416(), {==}, single_5_upto400(), single_5_count400())

def single_5_o0() -> V.Tally<P.Live>:
  V.Tally{0n, 0n, 0n, single_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 1n, False{}})}

def single_5_o16() -> V.Tally<P.Live>:
  V.Tally{0n, 1n, 2n, single_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 20, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 501974464, M.Sand{}, 281857216, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 255n <> Nil{}, 2n, False{}})}

def single_5_o32() -> V.Tally<P.Live>:
  V.Tally{1n, 1n, 2n, single_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 36, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 8n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 3n, False{}})}

def single_5_o40() -> V.Tally<P.Live>:
  V.Tally{1n, 1n, 2n, single_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 7n <> 3n <> Nil{}, 300n <> 300n <> Nil{}, 1n, False{}})}

def single_5_lap0() -> {T.tallied(16n, single_5_o0()) == single_5_o16() : V.Tally<P.Live>}:
  {==}

def single_5_laps16() -> {T.tallied(16n, single_5_o0()) == single_5_o16() : V.Tally<P.Live>}:
  single_5_lap0()

def single_5_lap16() -> {T.tallied(16n, single_5_o16()) == single_5_o32() : V.Tally<P.Live>}:
  {==}

def single_5_laps32() -> {T.tallied(32n, single_5_o0()) == single_5_o32() : V.Tally<P.Live>}:
  T.tally_on(16n, 16n, 32n, single_5_o0(), single_5_o16(), single_5_o32(), {==}, single_5_laps16(), single_5_lap16())

def single_5_lap32() -> {T.tallied(8n, single_5_o32()) == single_5_o40() : V.Tally<P.Live>}:
  {==}

def single_5_laps40() -> {T.tallied(40n, single_5_o0()) == single_5_o40() : V.Tally<P.Live>}:
  T.tally_on(32n, 8n, 40n, single_5_o0(), single_5_o32(), single_5_o40(), {==}, single_5_laps32(), single_5_lap32())

def single_5_request() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{5n, 0n}, R.Rate{5n, 0n}}

def single_5_again() -> {single_5_o0() == V.fresh(P.Live, V.state_of(P.Live, single_5_n416())) : V.Tally<P.Live>}:
  {==}

def single_5_closes() -> {V.state_of(P.Live, single_5_o40()) == V.state_of(P.Live, single_5_n416()) : P.Live}:
  {==}

def single_5_loop() -> T.Loop(P.init(P.job(single_5())), 416n, 39n, single_5_n416(), single_5_o40()):
  T.loop_from(P.init(P.job(single_5())), 416n, 39n, single_5_n0(), single_5_o0(), single_5_n416(), single_5_o40(), single_5_job_starts(), single_5_upto416(), single_5_again(), single_5_laps40(), single_5_closes())

def single_5_runs() -> P.runs(single_5_request(), single_5(), 1n):
  T.runs_from(R.Rate{3n, 1n}, R.Rate{5n, 0n}, R.Rate{5n, 0n}, single_5(), 1n, 416n, 39n, single_5_n416(), single_5_o40(), {==}, single_5_loop(), {==}, {==}, {==})

# P8 for this print.
def single_5_runs8() -> T.runs8(single_5_request(), single_5(), 1n):
  T.quick_runs8(single_5_request(), single_5(), 1n, 413n, T.Cover{[0n], 0n, single_5_states()}, single_5_runs(), {==}, single_5_meets())

# ---- Proof that the 7x2 meets P8 ----
#
# Written by a program from a run of the print. The kernel follows the print again
# in short pieces: *_warm to tick 413, *_ontime and *_late through one craft from
# each state of the cover, *_loop under Nominal timing.

def pair_5() -> P.Design:
  pair(G.Conveyor{}, R.Rate{5n, 0n}, R.Rate{5n, 0n})

def pair_5_on(s: P.State) -> P.Live:
  P.Live{P.Plant{M.Oven{True{}, 13421773, 536870912, M.Into{6n, True{}} <> Nil{}} <> M.Oven{True{}, 13421773, 536870912, M.Into{6n, True{}} <> Nil{}} <> M.Track{18790482, M.Into{0n, False{}}, False{}} <> M.Track{18790482, M.Into{0n, False{}}, False{}} <> M.Track{18790482, M.Into{1n, False{}}, False{}} <> M.Track{18790482, M.Into{1n, False{}}, False{}} <> M.Track{18790482, M.Sink{}, False{}} <> M.Fixed{} <> M.Track{18790482, M.Wall{}, False{}} <> M.Track{18790482, M.Wall{}, False{}} <> M.Track{18790482, M.Wall{}, False{}} <> M.Track{18790482, M.Wall{}, False{}} <> M.Fixed{} <> Nil{}, P.Feed{Some{2n}, False{}, M.Coal{}, R.Rate{5n, 59n}} <> P.Feed{Some{3n}, False{}, M.Sand{}, R.Rate{5n, 59n}} <> P.Feed{Some{4n}, False{}, M.Coal{}, R.Rate{5n, 59n}} <> P.Feed{Some{5n}, False{}, M.Sand{}, R.Rate{5n, 59n}} <> Nil{}}, s}

def pair_5_nominal(s: P.State) -> P.Live:
  P.Live{P.Plant{M.Oven{True{}, 1, 40, M.Into{6n, True{}} <> Nil{}} <> M.Oven{True{}, 1, 40, M.Into{6n, True{}} <> Nil{}} <> M.Track{18790482, M.Into{0n, False{}}, False{}} <> M.Track{18790482, M.Into{0n, False{}}, False{}} <> M.Track{18790482, M.Into{1n, False{}}, False{}} <> M.Track{18790482, M.Into{1n, False{}}, False{}} <> M.Track{18790482, M.Sink{}, False{}} <> M.Fixed{} <> M.Track{18790482, M.Wall{}, False{}} <> M.Track{18790482, M.Wall{}, False{}} <> M.Track{18790482, M.Wall{}, False{}} <> M.Track{18790482, M.Wall{}, False{}} <> M.Fixed{} <> Nil{}, P.Feed{Some{2n}, False{}, M.Coal{}, R.Rate{5n, 59n}} <> P.Feed{Some{3n}, False{}, M.Sand{}, R.Rate{5n, 59n}} <> P.Feed{Some{4n}, False{}, M.Coal{}, R.Rate{5n, 59n}} <> P.Feed{Some{5n}, False{}, M.Sand{}, R.Rate{5n, 59n}} <> Nil{}}, s}

def pair_5_t413() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13420032, 1n} <> M.Smelt{10n, 9n, 0n, 13420032, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 3n, False{}})

def pair_5_x0() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 2n, False{}})

def pair_5_x1() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 1n, False{}})

def pair_5_x2() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 0n, False{}})

def pair_5_x3() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 4n, False{}})

def pair_5_x4() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Smelt{10n, 9n, 0n, 0, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 3n, False{}})

def pair_5_states() -> +List<P.Live>:
  [pair_5_x0(), pair_5_x1(), pair_5_x2(), pair_5_x3(), pair_5_x4()]

def pair_5_quiet() -> +List<T.Row>:
  [T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}]

def pair_5_left8() -> +List<T.Row>:
  [T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[False{}, False{}]}, T.Row{[True{}, True{}]}]

def pair_5_left16() -> +List<T.Row>:
  T.joined_rows(pair_5_quiet(), pair_5_left8())

def pair_5_left24() -> +List<T.Row>:
  T.joined_rows(pair_5_quiet(), pair_5_left16())

def pair_5_left32() -> +List<T.Row>:
  T.joined_rows(pair_5_quiet(), pair_5_left24())

def pair_5_left1() -> +List<T.Row>:
  [T.Row{[True{}, True{}]}]

def pair_5_left9() -> +List<T.Row>:
  T.joined_rows(pair_5_quiet(), pair_5_left1())

def pair_5_left17() -> +List<T.Row>:
  T.joined_rows(pair_5_quiet(), pair_5_left9())

def pair_5_left25() -> +List<T.Row>:
  T.joined_rows(pair_5_quiet(), pair_5_left17())

def pair_5_left33() -> +List<T.Row>:
  T.joined_rows(pair_5_quiet(), pair_5_left25())

def pair_5_t0() -> P.Live:
  pair_5_on(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 6n <> 8n <> 9n <> 10n <> 11n <> 12n <> Nil{}, 0n <> 0n <> 0n <> 0n <> Nil{}, 0n, False{}})

def pair_5_t16() -> P.Live:
  pair_5_on(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.One{M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 6n <> 8n <> 9n <> 10n <> 11n <> 12n <> Nil{}, 20n <> 20n <> 20n <> 20n <> Nil{}, 1n, False{}})

def pair_5_t32() -> P.Live:
  pair_5_on(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 6n <> 8n <> 9n <> 10n <> 11n <> 12n <> Nil{}, 40n <> 40n <> 40n <> 40n <> Nil{}, 2n, False{}})

def pair_5_t48() -> P.Live:
  pair_5_on(P.State{M.Smelt{1n, 1n, 0n, 0, 0n} <> M.Smelt{1n, 1n, 0n, 0, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 6n <> 8n <> 9n <> 10n <> 11n <> 12n <> Nil{}, 0n <> 0n <> 0n <> 0n <> Nil{}, 3n, False{}})

def pair_5_t64() -> P.Live:
  pair_5_on(P.State{M.Smelt{3n, 3n, 0n, 161061296, 0n} <> M.Smelt{3n, 3n, 0n, 161061296, 0n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> Nil{}, 20n <> 20n <> 20n <> 20n <> Nil{}, 4n, False{}})

def pair_5_t80() -> P.Live:
  pair_5_on(P.State{M.Smelt{4n, 4n, 0n, 375809568, 0n} <> M.Smelt{4n, 4n, 0n, 375809568, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> Nil{}, 40n <> 40n <> 40n <> 40n <> Nil{}, 0n, False{}})

def pair_5_t96() -> P.Live:
  pair_5_on(P.State{M.Smelt{4n, 3n, 0n, 53686884, 1n} <> M.Smelt{4n, 3n, 0n, 53686884, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Two{M.Silicon{}, 343597440, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 0n <> 0n <> 0n <> 0n <> Nil{}, 1n, False{}})

def pair_5_t112() -> P.Live:
  pair_5_on(P.State{M.Smelt{6n, 5n, 0n, 268435296, 1n} <> M.Smelt{6n, 5n, 0n, 268435296, 1n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Silicon{}, 429496992}, 429496992, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 20n <> 20n <> 20n <> 20n <> Nil{}, 2n, False{}})

def pair_5_t128() -> P.Live:
  pair_5_on(P.State{M.Smelt{7n, 6n, 0n, 483183456, 1n} <> M.Smelt{7n, 6n, 0n, 483183456, 1n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 10n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 40n <> 40n <> 40n <> 40n <> Nil{}, 3n, False{}})

def pair_5_t144() -> P.Live:
  pair_5_on(P.State{M.Smelt{7n, 5n, 0n, 161060896, 1n} <> M.Smelt{7n, 5n, 0n, 161060896, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Two{M.Silicon{}, 493921408, M.Silicon{}, 279173056}, 279173056, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 0n <> 0n <> 0n <> 0n <> Nil{}, 4n, False{}})

def pair_5_t160() -> P.Live:
  pair_5_on(P.State{M.Smelt{9n, 7n, 0n, 375809184, 1n} <> M.Smelt{9n, 7n, 0n, 375809184, 1n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 2n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 20n <> 20n <> 20n <> 20n <> Nil{}, 0n, False{}})

def pair_5_t176() -> P.Live:
  pair_5_on(P.State{M.Smelt{9n, 6n, 0n, 53686500, 1n} <> M.Smelt{9n, 6n, 0n, 53686500, 1n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Silicon{}, 343597440, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 40n <> 40n <> 40n <> 40n <> Nil{}, 1n, False{}})

def pair_5_t192() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 7n, 0n, 268434912, 1n} <> M.Smelt{10n, 7n, 0n, 268434912, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.One{M.Silicon{}, 429496992}, 429496992, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 0n <> 0n <> 0n <> 0n <> Nil{}, 2n, False{}})

def pair_5_t208() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 483183072, 1n} <> M.Smelt{10n, 9n, 0n, 483183072, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 10n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 80n <> 20n <> 80n <> 20n <> Nil{}, 3n, False{}})

def pair_5_t224() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 8n, 0n, 161060512, 1n} <> M.Smelt{10n, 8n, 0n, 161060512, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Silicon{}, 493921408, M.Silicon{}, 279173056}, 279173056, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 100n <> 40n <> 100n <> 40n <> Nil{}, 4n, False{}})

def pair_5_t240() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 375808800, 1n} <> M.Smelt{10n, 9n, 0n, 375808800, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Empty{}, 536870912, 2n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 180n <> 0n <> 180n <> 0n <> Nil{}, 0n, False{}})

def pair_5_t256() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 53686116, 1n} <> M.Smelt{10n, 9n, 0n, 53686116, 1n} <> M.Belt{M.Two{M.Coal{}, 397284544, M.Coal{}, 182536112}, 182536112, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Coal{}, 397284544, M.Coal{}, 182536112}, 182536112, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Silicon{}, 343597440, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 260n <> 20n <> 260n <> 20n <> Nil{}, 1n, False{}})

def pair_5_t272() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 268434528, 1n} <> M.Smelt{10n, 10n, 0n, 268434528, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.One{M.Silicon{}, 429496992}, 429496992, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 280n <> 40n <> 280n <> 40n <> Nil{}, 2n, False{}})

def pair_5_t288() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 483182688, 1n} <> M.Smelt{10n, 10n, 0n, 483182688, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 10n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 60n <> 300n <> 60n <> Nil{}, 3n, False{}})

def pair_5_t304() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 161060128, 1n} <> M.Smelt{10n, 10n, 0n, 161060128, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 332860000, M.Sand{}, 112742888}, 112742888, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 332860000, M.Sand{}, 112742888}, 112742888, 0n} <> M.Belt{M.Two{M.Silicon{}, 493921408, M.Silicon{}, 279173056}, 279173056, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 270n <> 80n <> 270n <> 80n <> Nil{}, 4n, False{}})

def pair_5_t320() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 375808416, 1n} <> M.Smelt{10n, 10n, 0n, 375808416, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 2n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 100n <> 300n <> 100n <> Nil{}, 0n, False{}})

def pair_5_t336() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 53685732, 1n} <> M.Smelt{10n, 9n, 0n, 53685732, 1n} <> M.Belt{M.Two{M.Coal{}, 397284544, M.Coal{}, 182536112}, 182536112, 0n} <> M.Belt{M.Two{M.Sand{}, 397284544, M.Sand{}, 182536112}, 182536112, 0n} <> M.Belt{M.Two{M.Coal{}, 397284544, M.Coal{}, 182536112}, 182536112, 0n} <> M.Belt{M.Two{M.Sand{}, 397284544, M.Sand{}, 182536112}, 182536112, 0n} <> M.Belt{M.Two{M.Silicon{}, 343597440, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 180n <> 300n <> 180n <> Nil{}, 1n, False{}})

def pair_5_t352() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 268434144, 1n} <> M.Smelt{10n, 10n, 0n, 268434144, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 483183968, M.Sand{}, 263066736, M.Sand{}, 37580964}, 37580964, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 483183968, M.Sand{}, 263066736, M.Sand{}, 37580964}, 37580964, 0n} <> M.Belt{M.One{M.Silicon{}, 429496992}, 429496992, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 140n <> 300n <> 140n <> Nil{}, 2n, False{}})

def pair_5_t368() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 483182304, 1n} <> M.Smelt{10n, 10n, 0n, 483182304, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 10n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 220n <> 300n <> 220n <> Nil{}, 3n, False{}})

def pair_5_t384() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 161059744, 1n} <> M.Smelt{10n, 10n, 0n, 161059744, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 332860000, M.Sand{}, 112742888}, 112742888, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 332860000, M.Sand{}, 112742888}, 112742888, 0n} <> M.Belt{M.Two{M.Silicon{}, 493921408, M.Silicon{}, 279173056}, 279173056, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 270n <> 240n <> 270n <> 240n <> Nil{}, 4n, False{}})

def pair_5_t400() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 375808032, 1n} <> M.Smelt{10n, 10n, 0n, 375808032, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 2n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 260n <> 300n <> 260n <> Nil{}, 0n, False{}})

def pair_5_starts() -> {P.init(T.float(pair_5())) == pair_5_t0() : P.Live}:
  {==}

def pair_5_from0() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t0()) == pair_5_t16() : P.Live}:
  {==}

def pair_5_reach16() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t0()) == pair_5_t16() : P.Live}:
  pair_5_from0()

def pair_5_from16() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t16()) == pair_5_t32() : P.Live}:
  {==}

def pair_5_reach32() -> {C.run(~P.Live, ~P.step, 32n, pair_5_t0()) == pair_5_t32() : P.Live}:
  T.run_on(16n, 16n, 32n, pair_5_t0(), pair_5_t16(), pair_5_t32(), {==}, pair_5_reach16(), pair_5_from16())

def pair_5_from32() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t32()) == pair_5_t48() : P.Live}:
  {==}

def pair_5_reach48() -> {C.run(~P.Live, ~P.step, 48n, pair_5_t0()) == pair_5_t48() : P.Live}:
  T.run_on(32n, 16n, 48n, pair_5_t0(), pair_5_t32(), pair_5_t48(), {==}, pair_5_reach32(), pair_5_from32())

def pair_5_from48() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t48()) == pair_5_t64() : P.Live}:
  {==}

def pair_5_reach64() -> {C.run(~P.Live, ~P.step, 64n, pair_5_t0()) == pair_5_t64() : P.Live}:
  T.run_on(48n, 16n, 64n, pair_5_t0(), pair_5_t48(), pair_5_t64(), {==}, pair_5_reach48(), pair_5_from48())

def pair_5_from64() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t64()) == pair_5_t80() : P.Live}:
  {==}

def pair_5_reach80() -> {C.run(~P.Live, ~P.step, 80n, pair_5_t0()) == pair_5_t80() : P.Live}:
  T.run_on(64n, 16n, 80n, pair_5_t0(), pair_5_t64(), pair_5_t80(), {==}, pair_5_reach64(), pair_5_from64())

def pair_5_from80() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t80()) == pair_5_t96() : P.Live}:
  {==}

def pair_5_reach96() -> {C.run(~P.Live, ~P.step, 96n, pair_5_t0()) == pair_5_t96() : P.Live}:
  T.run_on(80n, 16n, 96n, pair_5_t0(), pair_5_t80(), pair_5_t96(), {==}, pair_5_reach80(), pair_5_from80())

def pair_5_from96() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t96()) == pair_5_t112() : P.Live}:
  {==}

def pair_5_reach112() -> {C.run(~P.Live, ~P.step, 112n, pair_5_t0()) == pair_5_t112() : P.Live}:
  T.run_on(96n, 16n, 112n, pair_5_t0(), pair_5_t96(), pair_5_t112(), {==}, pair_5_reach96(), pair_5_from96())

def pair_5_from112() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t112()) == pair_5_t128() : P.Live}:
  {==}

def pair_5_reach128() -> {C.run(~P.Live, ~P.step, 128n, pair_5_t0()) == pair_5_t128() : P.Live}:
  T.run_on(112n, 16n, 128n, pair_5_t0(), pair_5_t112(), pair_5_t128(), {==}, pair_5_reach112(), pair_5_from112())

def pair_5_from128() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t128()) == pair_5_t144() : P.Live}:
  {==}

def pair_5_reach144() -> {C.run(~P.Live, ~P.step, 144n, pair_5_t0()) == pair_5_t144() : P.Live}:
  T.run_on(128n, 16n, 144n, pair_5_t0(), pair_5_t128(), pair_5_t144(), {==}, pair_5_reach128(), pair_5_from128())

def pair_5_from144() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t144()) == pair_5_t160() : P.Live}:
  {==}

def pair_5_reach160() -> {C.run(~P.Live, ~P.step, 160n, pair_5_t0()) == pair_5_t160() : P.Live}:
  T.run_on(144n, 16n, 160n, pair_5_t0(), pair_5_t144(), pair_5_t160(), {==}, pair_5_reach144(), pair_5_from144())

def pair_5_from160() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t160()) == pair_5_t176() : P.Live}:
  {==}

def pair_5_reach176() -> {C.run(~P.Live, ~P.step, 176n, pair_5_t0()) == pair_5_t176() : P.Live}:
  T.run_on(160n, 16n, 176n, pair_5_t0(), pair_5_t160(), pair_5_t176(), {==}, pair_5_reach160(), pair_5_from160())

def pair_5_from176() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t176()) == pair_5_t192() : P.Live}:
  {==}

def pair_5_reach192() -> {C.run(~P.Live, ~P.step, 192n, pair_5_t0()) == pair_5_t192() : P.Live}:
  T.run_on(176n, 16n, 192n, pair_5_t0(), pair_5_t176(), pair_5_t192(), {==}, pair_5_reach176(), pair_5_from176())

def pair_5_from192() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t192()) == pair_5_t208() : P.Live}:
  {==}

def pair_5_reach208() -> {C.run(~P.Live, ~P.step, 208n, pair_5_t0()) == pair_5_t208() : P.Live}:
  T.run_on(192n, 16n, 208n, pair_5_t0(), pair_5_t192(), pair_5_t208(), {==}, pair_5_reach192(), pair_5_from192())

def pair_5_from208() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t208()) == pair_5_t224() : P.Live}:
  {==}

def pair_5_reach224() -> {C.run(~P.Live, ~P.step, 224n, pair_5_t0()) == pair_5_t224() : P.Live}:
  T.run_on(208n, 16n, 224n, pair_5_t0(), pair_5_t208(), pair_5_t224(), {==}, pair_5_reach208(), pair_5_from208())

def pair_5_from224() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t224()) == pair_5_t240() : P.Live}:
  {==}

def pair_5_reach240() -> {C.run(~P.Live, ~P.step, 240n, pair_5_t0()) == pair_5_t240() : P.Live}:
  T.run_on(224n, 16n, 240n, pair_5_t0(), pair_5_t224(), pair_5_t240(), {==}, pair_5_reach224(), pair_5_from224())

def pair_5_from240() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t240()) == pair_5_t256() : P.Live}:
  {==}

def pair_5_reach256() -> {C.run(~P.Live, ~P.step, 256n, pair_5_t0()) == pair_5_t256() : P.Live}:
  T.run_on(240n, 16n, 256n, pair_5_t0(), pair_5_t240(), pair_5_t256(), {==}, pair_5_reach240(), pair_5_from240())

def pair_5_from256() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t256()) == pair_5_t272() : P.Live}:
  {==}

def pair_5_reach272() -> {C.run(~P.Live, ~P.step, 272n, pair_5_t0()) == pair_5_t272() : P.Live}:
  T.run_on(256n, 16n, 272n, pair_5_t0(), pair_5_t256(), pair_5_t272(), {==}, pair_5_reach256(), pair_5_from256())

def pair_5_from272() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t272()) == pair_5_t288() : P.Live}:
  {==}

def pair_5_reach288() -> {C.run(~P.Live, ~P.step, 288n, pair_5_t0()) == pair_5_t288() : P.Live}:
  T.run_on(272n, 16n, 288n, pair_5_t0(), pair_5_t272(), pair_5_t288(), {==}, pair_5_reach272(), pair_5_from272())

def pair_5_from288() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t288()) == pair_5_t304() : P.Live}:
  {==}

def pair_5_reach304() -> {C.run(~P.Live, ~P.step, 304n, pair_5_t0()) == pair_5_t304() : P.Live}:
  T.run_on(288n, 16n, 304n, pair_5_t0(), pair_5_t288(), pair_5_t304(), {==}, pair_5_reach288(), pair_5_from288())

def pair_5_from304() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t304()) == pair_5_t320() : P.Live}:
  {==}

def pair_5_reach320() -> {C.run(~P.Live, ~P.step, 320n, pair_5_t0()) == pair_5_t320() : P.Live}:
  T.run_on(304n, 16n, 320n, pair_5_t0(), pair_5_t304(), pair_5_t320(), {==}, pair_5_reach304(), pair_5_from304())

def pair_5_from320() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t320()) == pair_5_t336() : P.Live}:
  {==}

def pair_5_reach336() -> {C.run(~P.Live, ~P.step, 336n, pair_5_t0()) == pair_5_t336() : P.Live}:
  T.run_on(320n, 16n, 336n, pair_5_t0(), pair_5_t320(), pair_5_t336(), {==}, pair_5_reach320(), pair_5_from320())

def pair_5_from336() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t336()) == pair_5_t352() : P.Live}:
  {==}

def pair_5_reach352() -> {C.run(~P.Live, ~P.step, 352n, pair_5_t0()) == pair_5_t352() : P.Live}:
  T.run_on(336n, 16n, 352n, pair_5_t0(), pair_5_t336(), pair_5_t352(), {==}, pair_5_reach336(), pair_5_from336())

def pair_5_from352() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t352()) == pair_5_t368() : P.Live}:
  {==}

def pair_5_reach368() -> {C.run(~P.Live, ~P.step, 368n, pair_5_t0()) == pair_5_t368() : P.Live}:
  T.run_on(352n, 16n, 368n, pair_5_t0(), pair_5_t352(), pair_5_t368(), {==}, pair_5_reach352(), pair_5_from352())

def pair_5_from368() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t368()) == pair_5_t384() : P.Live}:
  {==}

def pair_5_reach384() -> {C.run(~P.Live, ~P.step, 384n, pair_5_t0()) == pair_5_t384() : P.Live}:
  T.run_on(368n, 16n, 384n, pair_5_t0(), pair_5_t368(), pair_5_t384(), {==}, pair_5_reach368(), pair_5_from368())

def pair_5_from384() -> {C.run(~P.Live, ~P.step, 16n, pair_5_t384()) == pair_5_t400() : P.Live}:
  {==}

def pair_5_reach400() -> {C.run(~P.Live, ~P.step, 400n, pair_5_t0()) == pair_5_t400() : P.Live}:
  T.run_on(384n, 16n, 400n, pair_5_t0(), pair_5_t384(), pair_5_t400(), {==}, pair_5_reach384(), pair_5_from384())

def pair_5_from400() -> {C.run(~P.Live, ~P.step, 13n, pair_5_t400()) == pair_5_t413() : P.Live}:
  {==}

def pair_5_reach413() -> {C.run(~P.Live, ~P.step, 413n, pair_5_t0()) == pair_5_t413() : P.Live}:
  T.run_on(400n, 13n, 413n, pair_5_t0(), pair_5_t400(), pair_5_t413(), {==}, pair_5_reach400(), pair_5_from400())

def pair_5_warm() -> {C.run(~P.Live, ~P.step, 413n, P.init(T.float(pair_5()))) == pair_5_t413() : P.Live}:
  %Equal.sym(P.Live, P.init(T.float(pair_5())), pair_5_t0(), pair_5_starts()) : {C.run(~P.Live, ~P.step, 413n, _) == pair_5_t413() : P.Live}
  pair_5_reach413()

def pair_5_y0_8() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Two{M.Silicon{}, 437549920, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 255n <> 255n <> 255n <> 255n <> Nil{}, 0n, False{}})

def pair_5_y0_16() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.One{M.Silicon{}, 373125504}, 373125504, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 295n <> 295n <> 295n <> 295n <> Nil{}, 3n, False{}})

def pair_5_y0_24() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 523449472}, 523449472, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 275n <> 300n <> 275n <> Nil{}, 1n, False{}})

def pair_5_y0_32() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 7n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 4n, False{}})

def pair_5_y0_40() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 15n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 2n, False{}})

def pair_5_z0() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 2n, False{}})

def pair_5_l0() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 3n, False{}})

def pair_5_go0_0() -> {T.follow(pair_5_quiet(), pair_5_x0()) == Some{pair_5_y0_8()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go0_8() -> {T.follow(pair_5_quiet(), pair_5_y0_8()) == Some{pair_5_y0_16()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go0_16() -> {T.follow(pair_5_quiet(), pair_5_y0_16()) == Some{pair_5_y0_24()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go0_24() -> {T.follow(pair_5_quiet(), pair_5_y0_24()) == Some{pair_5_y0_32()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go0_32() -> {T.follow(pair_5_quiet(), pair_5_y0_32()) == Some{pair_5_y0_40()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_ontime0_32() -> {T.follow(pair_5_left8(), pair_5_y0_32()) == Some{pair_5_z0()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_late0_40() -> {T.follow(pair_5_left1(), pair_5_y0_40()) == Some{pair_5_l0()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_ontime0_24() -> {T.follow(pair_5_left16(), pair_5_y0_24()) == Some{pair_5_z0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left16(), pair_5_quiet(), pair_5_left8(), pair_5_y0_24(), pair_5_y0_32(), pair_5_z0(), {==}, {==}, pair_5_go0_24(), pair_5_ontime0_32())

def pair_5_ontime0_16() -> {T.follow(pair_5_left24(), pair_5_y0_16()) == Some{pair_5_z0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left24(), pair_5_quiet(), pair_5_left16(), pair_5_y0_16(), pair_5_y0_24(), pair_5_z0(), {==}, {==}, pair_5_go0_16(), pair_5_ontime0_24())

def pair_5_ontime0_8() -> {T.follow(pair_5_left32(), pair_5_y0_8()) == Some{pair_5_z0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left32(), pair_5_quiet(), pair_5_left24(), pair_5_y0_8(), pair_5_y0_16(), pair_5_z0(), {==}, {==}, pair_5_go0_8(), pair_5_ontime0_16())

def pair_5_ontime0_0() -> {T.follow(T.plan([0n, 0n], T.crafts(1n, Nil{})), pair_5_x0()) == Some{pair_5_z0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n, 0n], T.crafts(1n, Nil{})), pair_5_quiet(), pair_5_left32(), pair_5_x0(), pair_5_y0_8(), pair_5_z0(), {==}, {==}, pair_5_go0_0(), pair_5_ontime0_8())

def pair_5_late0_32() -> {T.follow(pair_5_left9(), pair_5_y0_32()) == Some{pair_5_l0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left9(), pair_5_quiet(), pair_5_left1(), pair_5_y0_32(), pair_5_y0_40(), pair_5_l0(), {==}, {==}, pair_5_go0_32(), pair_5_late0_40())

def pair_5_late0_24() -> {T.follow(pair_5_left17(), pair_5_y0_24()) == Some{pair_5_l0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left17(), pair_5_quiet(), pair_5_left9(), pair_5_y0_24(), pair_5_y0_32(), pair_5_l0(), {==}, {==}, pair_5_go0_24(), pair_5_late0_32())

def pair_5_late0_16() -> {T.follow(pair_5_left25(), pair_5_y0_16()) == Some{pair_5_l0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left25(), pair_5_quiet(), pair_5_left17(), pair_5_y0_16(), pair_5_y0_24(), pair_5_l0(), {==}, {==}, pair_5_go0_16(), pair_5_late0_24())

def pair_5_late0_8() -> {T.follow(pair_5_left33(), pair_5_y0_8()) == Some{pair_5_l0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left33(), pair_5_quiet(), pair_5_left25(), pair_5_y0_8(), pair_5_y0_16(), pair_5_l0(), {==}, {==}, pair_5_go0_8(), pair_5_late0_16())

def pair_5_late0_0() -> {T.follow(T.plan([0n, 0n], T.late(0n)), pair_5_x0()) == Some{pair_5_l0()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n, 0n], T.late(0n)), pair_5_quiet(), pair_5_left33(), pair_5_x0(), pair_5_y0_8(), pair_5_l0(), {==}, {==}, pair_5_go0_0(), pair_5_late0_8())

def pair_5_y1_8() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Two{M.Silicon{}, 437549920, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 255n <> 255n <> 255n <> 255n <> Nil{}, 4n, False{}})

def pair_5_y1_16() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.One{M.Silicon{}, 373125504}, 373125504, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 295n <> 295n <> 295n <> 295n <> Nil{}, 2n, False{}})

def pair_5_y1_24() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 523449472}, 523449472, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 275n <> 300n <> 275n <> Nil{}, 0n, False{}})

def pair_5_y1_32() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 7n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 3n, False{}})

def pair_5_y1_40() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 15n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 1n, False{}})

def pair_5_z1() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 1n, False{}})

def pair_5_l1() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 2n, False{}})

def pair_5_go1_0() -> {T.follow(pair_5_quiet(), pair_5_x1()) == Some{pair_5_y1_8()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go1_8() -> {T.follow(pair_5_quiet(), pair_5_y1_8()) == Some{pair_5_y1_16()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go1_16() -> {T.follow(pair_5_quiet(), pair_5_y1_16()) == Some{pair_5_y1_24()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go1_24() -> {T.follow(pair_5_quiet(), pair_5_y1_24()) == Some{pair_5_y1_32()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go1_32() -> {T.follow(pair_5_quiet(), pair_5_y1_32()) == Some{pair_5_y1_40()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_ontime1_32() -> {T.follow(pair_5_left8(), pair_5_y1_32()) == Some{pair_5_z1()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_late1_40() -> {T.follow(pair_5_left1(), pair_5_y1_40()) == Some{pair_5_l1()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_ontime1_24() -> {T.follow(pair_5_left16(), pair_5_y1_24()) == Some{pair_5_z1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left16(), pair_5_quiet(), pair_5_left8(), pair_5_y1_24(), pair_5_y1_32(), pair_5_z1(), {==}, {==}, pair_5_go1_24(), pair_5_ontime1_32())

def pair_5_ontime1_16() -> {T.follow(pair_5_left24(), pair_5_y1_16()) == Some{pair_5_z1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left24(), pair_5_quiet(), pair_5_left16(), pair_5_y1_16(), pair_5_y1_24(), pair_5_z1(), {==}, {==}, pair_5_go1_16(), pair_5_ontime1_24())

def pair_5_ontime1_8() -> {T.follow(pair_5_left32(), pair_5_y1_8()) == Some{pair_5_z1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left32(), pair_5_quiet(), pair_5_left24(), pair_5_y1_8(), pair_5_y1_16(), pair_5_z1(), {==}, {==}, pair_5_go1_8(), pair_5_ontime1_16())

def pair_5_ontime1_0() -> {T.follow(T.plan([0n, 0n], T.crafts(1n, Nil{})), pair_5_x1()) == Some{pair_5_z1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n, 0n], T.crafts(1n, Nil{})), pair_5_quiet(), pair_5_left32(), pair_5_x1(), pair_5_y1_8(), pair_5_z1(), {==}, {==}, pair_5_go1_0(), pair_5_ontime1_8())

def pair_5_late1_32() -> {T.follow(pair_5_left9(), pair_5_y1_32()) == Some{pair_5_l1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left9(), pair_5_quiet(), pair_5_left1(), pair_5_y1_32(), pair_5_y1_40(), pair_5_l1(), {==}, {==}, pair_5_go1_32(), pair_5_late1_40())

def pair_5_late1_24() -> {T.follow(pair_5_left17(), pair_5_y1_24()) == Some{pair_5_l1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left17(), pair_5_quiet(), pair_5_left9(), pair_5_y1_24(), pair_5_y1_32(), pair_5_l1(), {==}, {==}, pair_5_go1_24(), pair_5_late1_32())

def pair_5_late1_16() -> {T.follow(pair_5_left25(), pair_5_y1_16()) == Some{pair_5_l1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left25(), pair_5_quiet(), pair_5_left17(), pair_5_y1_16(), pair_5_y1_24(), pair_5_l1(), {==}, {==}, pair_5_go1_16(), pair_5_late1_24())

def pair_5_late1_8() -> {T.follow(pair_5_left33(), pair_5_y1_8()) == Some{pair_5_l1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left33(), pair_5_quiet(), pair_5_left25(), pair_5_y1_8(), pair_5_y1_16(), pair_5_l1(), {==}, {==}, pair_5_go1_8(), pair_5_late1_16())

def pair_5_late1_0() -> {T.follow(T.plan([0n, 0n], T.late(0n)), pair_5_x1()) == Some{pair_5_l1()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n, 0n], T.late(0n)), pair_5_quiet(), pair_5_left33(), pair_5_x1(), pair_5_y1_8(), pair_5_l1(), {==}, {==}, pair_5_go1_0(), pair_5_late1_8())

def pair_5_y2_8() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Two{M.Silicon{}, 437549920, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 255n <> 255n <> 255n <> 255n <> Nil{}, 3n, False{}})

def pair_5_y2_16() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.One{M.Silicon{}, 373125504}, 373125504, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 295n <> 295n <> 295n <> 295n <> Nil{}, 1n, False{}})

def pair_5_y2_24() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 523449472}, 523449472, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 275n <> 300n <> 275n <> Nil{}, 4n, False{}})

def pair_5_y2_32() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 7n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 2n, False{}})

def pair_5_y2_40() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 15n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 0n, False{}})

def pair_5_z2() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 0n, False{}})

def pair_5_l2() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 1n, False{}})

def pair_5_go2_0() -> {T.follow(pair_5_quiet(), pair_5_x2()) == Some{pair_5_y2_8()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go2_8() -> {T.follow(pair_5_quiet(), pair_5_y2_8()) == Some{pair_5_y2_16()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go2_16() -> {T.follow(pair_5_quiet(), pair_5_y2_16()) == Some{pair_5_y2_24()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go2_24() -> {T.follow(pair_5_quiet(), pair_5_y2_24()) == Some{pair_5_y2_32()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go2_32() -> {T.follow(pair_5_quiet(), pair_5_y2_32()) == Some{pair_5_y2_40()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_ontime2_32() -> {T.follow(pair_5_left8(), pair_5_y2_32()) == Some{pair_5_z2()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_late2_40() -> {T.follow(pair_5_left1(), pair_5_y2_40()) == Some{pair_5_l2()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_ontime2_24() -> {T.follow(pair_5_left16(), pair_5_y2_24()) == Some{pair_5_z2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left16(), pair_5_quiet(), pair_5_left8(), pair_5_y2_24(), pair_5_y2_32(), pair_5_z2(), {==}, {==}, pair_5_go2_24(), pair_5_ontime2_32())

def pair_5_ontime2_16() -> {T.follow(pair_5_left24(), pair_5_y2_16()) == Some{pair_5_z2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left24(), pair_5_quiet(), pair_5_left16(), pair_5_y2_16(), pair_5_y2_24(), pair_5_z2(), {==}, {==}, pair_5_go2_16(), pair_5_ontime2_24())

def pair_5_ontime2_8() -> {T.follow(pair_5_left32(), pair_5_y2_8()) == Some{pair_5_z2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left32(), pair_5_quiet(), pair_5_left24(), pair_5_y2_8(), pair_5_y2_16(), pair_5_z2(), {==}, {==}, pair_5_go2_8(), pair_5_ontime2_16())

def pair_5_ontime2_0() -> {T.follow(T.plan([0n, 0n], T.crafts(1n, Nil{})), pair_5_x2()) == Some{pair_5_z2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n, 0n], T.crafts(1n, Nil{})), pair_5_quiet(), pair_5_left32(), pair_5_x2(), pair_5_y2_8(), pair_5_z2(), {==}, {==}, pair_5_go2_0(), pair_5_ontime2_8())

def pair_5_late2_32() -> {T.follow(pair_5_left9(), pair_5_y2_32()) == Some{pair_5_l2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left9(), pair_5_quiet(), pair_5_left1(), pair_5_y2_32(), pair_5_y2_40(), pair_5_l2(), {==}, {==}, pair_5_go2_32(), pair_5_late2_40())

def pair_5_late2_24() -> {T.follow(pair_5_left17(), pair_5_y2_24()) == Some{pair_5_l2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left17(), pair_5_quiet(), pair_5_left9(), pair_5_y2_24(), pair_5_y2_32(), pair_5_l2(), {==}, {==}, pair_5_go2_24(), pair_5_late2_32())

def pair_5_late2_16() -> {T.follow(pair_5_left25(), pair_5_y2_16()) == Some{pair_5_l2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left25(), pair_5_quiet(), pair_5_left17(), pair_5_y2_16(), pair_5_y2_24(), pair_5_l2(), {==}, {==}, pair_5_go2_16(), pair_5_late2_24())

def pair_5_late2_8() -> {T.follow(pair_5_left33(), pair_5_y2_8()) == Some{pair_5_l2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left33(), pair_5_quiet(), pair_5_left25(), pair_5_y2_8(), pair_5_y2_16(), pair_5_l2(), {==}, {==}, pair_5_go2_8(), pair_5_late2_16())

def pair_5_late2_0() -> {T.follow(T.plan([0n, 0n], T.late(0n)), pair_5_x2()) == Some{pair_5_l2()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n, 0n], T.late(0n)), pair_5_quiet(), pair_5_left33(), pair_5_x2(), pair_5_y2_8(), pair_5_l2(), {==}, {==}, pair_5_go2_0(), pair_5_late2_8())

def pair_5_y3_8() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Two{M.Silicon{}, 437549920, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 255n <> 255n <> 255n <> 255n <> Nil{}, 2n, False{}})

def pair_5_y3_16() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.One{M.Silicon{}, 373125504}, 373125504, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 295n <> 295n <> 295n <> 295n <> Nil{}, 0n, False{}})

def pair_5_y3_24() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 523449472}, 523449472, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 275n <> 300n <> 275n <> Nil{}, 3n, False{}})

def pair_5_y3_32() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 7n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 1n, False{}})

def pair_5_y3_40() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 15n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 4n, False{}})

def pair_5_z3() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 4n, False{}})

def pair_5_l3() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 0n, False{}})

def pair_5_go3_0() -> {T.follow(pair_5_quiet(), pair_5_x3()) == Some{pair_5_y3_8()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go3_8() -> {T.follow(pair_5_quiet(), pair_5_y3_8()) == Some{pair_5_y3_16()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go3_16() -> {T.follow(pair_5_quiet(), pair_5_y3_16()) == Some{pair_5_y3_24()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go3_24() -> {T.follow(pair_5_quiet(), pair_5_y3_24()) == Some{pair_5_y3_32()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go3_32() -> {T.follow(pair_5_quiet(), pair_5_y3_32()) == Some{pair_5_y3_40()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_ontime3_32() -> {T.follow(pair_5_left8(), pair_5_y3_32()) == Some{pair_5_z3()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_late3_40() -> {T.follow(pair_5_left1(), pair_5_y3_40()) == Some{pair_5_l3()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_ontime3_24() -> {T.follow(pair_5_left16(), pair_5_y3_24()) == Some{pair_5_z3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left16(), pair_5_quiet(), pair_5_left8(), pair_5_y3_24(), pair_5_y3_32(), pair_5_z3(), {==}, {==}, pair_5_go3_24(), pair_5_ontime3_32())

def pair_5_ontime3_16() -> {T.follow(pair_5_left24(), pair_5_y3_16()) == Some{pair_5_z3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left24(), pair_5_quiet(), pair_5_left16(), pair_5_y3_16(), pair_5_y3_24(), pair_5_z3(), {==}, {==}, pair_5_go3_16(), pair_5_ontime3_24())

def pair_5_ontime3_8() -> {T.follow(pair_5_left32(), pair_5_y3_8()) == Some{pair_5_z3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left32(), pair_5_quiet(), pair_5_left24(), pair_5_y3_8(), pair_5_y3_16(), pair_5_z3(), {==}, {==}, pair_5_go3_8(), pair_5_ontime3_16())

def pair_5_ontime3_0() -> {T.follow(T.plan([0n, 0n], T.crafts(1n, Nil{})), pair_5_x3()) == Some{pair_5_z3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n, 0n], T.crafts(1n, Nil{})), pair_5_quiet(), pair_5_left32(), pair_5_x3(), pair_5_y3_8(), pair_5_z3(), {==}, {==}, pair_5_go3_0(), pair_5_ontime3_8())

def pair_5_late3_32() -> {T.follow(pair_5_left9(), pair_5_y3_32()) == Some{pair_5_l3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left9(), pair_5_quiet(), pair_5_left1(), pair_5_y3_32(), pair_5_y3_40(), pair_5_l3(), {==}, {==}, pair_5_go3_32(), pair_5_late3_40())

def pair_5_late3_24() -> {T.follow(pair_5_left17(), pair_5_y3_24()) == Some{pair_5_l3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left17(), pair_5_quiet(), pair_5_left9(), pair_5_y3_24(), pair_5_y3_32(), pair_5_l3(), {==}, {==}, pair_5_go3_24(), pair_5_late3_32())

def pair_5_late3_16() -> {T.follow(pair_5_left25(), pair_5_y3_16()) == Some{pair_5_l3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left25(), pair_5_quiet(), pair_5_left17(), pair_5_y3_16(), pair_5_y3_24(), pair_5_l3(), {==}, {==}, pair_5_go3_16(), pair_5_late3_24())

def pair_5_late3_8() -> {T.follow(pair_5_left33(), pair_5_y3_8()) == Some{pair_5_l3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left33(), pair_5_quiet(), pair_5_left25(), pair_5_y3_8(), pair_5_y3_16(), pair_5_l3(), {==}, {==}, pair_5_go3_8(), pair_5_late3_16())

def pair_5_late3_0() -> {T.follow(T.plan([0n, 0n], T.late(0n)), pair_5_x3()) == Some{pair_5_l3()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n, 0n], T.late(0n)), pair_5_quiet(), pair_5_left33(), pair_5_x3(), pair_5_y3_8(), pair_5_l3(), {==}, {==}, pair_5_go3_0(), pair_5_late3_8())

def pair_5_y4_8() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Smelt{10n, 9n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Coal{}, 491237024, M.Coal{}, 276488512, M.Coal{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Sand{}, 491237024, M.Sand{}, 276488512, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Two{M.Silicon{}, 437549920, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 255n <> 255n <> 255n <> 255n <> Nil{}, 1n, False{}})

def pair_5_y4_16() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 426812480, M.Sand{}, 206695296}, 206695296, 0n} <> M.Belt{M.One{M.Silicon{}, 373125504}, 373125504, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 295n <> 295n <> 295n <> 295n <> Nil{}, 4n, False{}})

def pair_5_y4_24() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.One{M.Silicon{}, 523449472}, 523449472, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 275n <> 300n <> 275n <> Nil{}, 2n, False{}})

def pair_5_y4_32() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 7n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 0n, False{}})

def pair_5_y4_40() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Smelt{10n, 10n, 0n, 13421773, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 15n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 3n, False{}})

def pair_5_z4() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 3n, False{}})

def pair_5_l4() -> P.Live:
  pair_5_on(P.State{M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Smelt{10n, 9n, 0n, 13421760, 1n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Coal{}, 340913056, M.Coal{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Sand{}, 340913056, M.Sand{}, 126164672}, 126164672, 0n} <> M.Belt{M.Two{M.Silicon{}, 287225952, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 4n, False{}})

def pair_5_go4_0() -> {T.follow(pair_5_quiet(), pair_5_x4()) == Some{pair_5_y4_8()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go4_8() -> {T.follow(pair_5_quiet(), pair_5_y4_8()) == Some{pair_5_y4_16()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go4_16() -> {T.follow(pair_5_quiet(), pair_5_y4_16()) == Some{pair_5_y4_24()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go4_24() -> {T.follow(pair_5_quiet(), pair_5_y4_24()) == Some{pair_5_y4_32()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_go4_32() -> {T.follow(pair_5_quiet(), pair_5_y4_32()) == Some{pair_5_y4_40()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_ontime4_32() -> {T.follow(pair_5_left8(), pair_5_y4_32()) == Some{pair_5_z4()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_late4_40() -> {T.follow(pair_5_left1(), pair_5_y4_40()) == Some{pair_5_l4()} : Maybe<&2, P.Live>}:
  {==}

def pair_5_ontime4_24() -> {T.follow(pair_5_left16(), pair_5_y4_24()) == Some{pair_5_z4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left16(), pair_5_quiet(), pair_5_left8(), pair_5_y4_24(), pair_5_y4_32(), pair_5_z4(), {==}, {==}, pair_5_go4_24(), pair_5_ontime4_32())

def pair_5_ontime4_16() -> {T.follow(pair_5_left24(), pair_5_y4_16()) == Some{pair_5_z4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left24(), pair_5_quiet(), pair_5_left16(), pair_5_y4_16(), pair_5_y4_24(), pair_5_z4(), {==}, {==}, pair_5_go4_16(), pair_5_ontime4_24())

def pair_5_ontime4_8() -> {T.follow(pair_5_left32(), pair_5_y4_8()) == Some{pair_5_z4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left32(), pair_5_quiet(), pair_5_left24(), pair_5_y4_8(), pair_5_y4_16(), pair_5_z4(), {==}, {==}, pair_5_go4_8(), pair_5_ontime4_16())

def pair_5_ontime4_0() -> {T.follow(T.plan([0n, 0n], T.crafts(1n, Nil{})), pair_5_x4()) == Some{pair_5_z4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n, 0n], T.crafts(1n, Nil{})), pair_5_quiet(), pair_5_left32(), pair_5_x4(), pair_5_y4_8(), pair_5_z4(), {==}, {==}, pair_5_go4_0(), pair_5_ontime4_8())

def pair_5_late4_32() -> {T.follow(pair_5_left9(), pair_5_y4_32()) == Some{pair_5_l4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left9(), pair_5_quiet(), pair_5_left1(), pair_5_y4_32(), pair_5_y4_40(), pair_5_l4(), {==}, {==}, pair_5_go4_32(), pair_5_late4_40())

def pair_5_late4_24() -> {T.follow(pair_5_left17(), pair_5_y4_24()) == Some{pair_5_l4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left17(), pair_5_quiet(), pair_5_left9(), pair_5_y4_24(), pair_5_y4_32(), pair_5_l4(), {==}, {==}, pair_5_go4_24(), pair_5_late4_32())

def pair_5_late4_16() -> {T.follow(pair_5_left25(), pair_5_y4_16()) == Some{pair_5_l4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left25(), pair_5_quiet(), pair_5_left17(), pair_5_y4_16(), pair_5_y4_24(), pair_5_l4(), {==}, {==}, pair_5_go4_16(), pair_5_late4_24())

def pair_5_late4_8() -> {T.follow(pair_5_left33(), pair_5_y4_8()) == Some{pair_5_l4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, pair_5_left33(), pair_5_quiet(), pair_5_left25(), pair_5_y4_8(), pair_5_y4_16(), pair_5_l4(), {==}, {==}, pair_5_go4_8(), pair_5_late4_16())

def pair_5_late4_0() -> {T.follow(T.plan([0n, 0n], T.late(0n)), pair_5_x4()) == Some{pair_5_l4()} : Maybe<&2, P.Live>}:
  T.follow_next(8n, T.plan([0n, 0n], T.late(0n)), pair_5_quiet(), pair_5_left33(), pair_5_x4(), pair_5_y4_8(), pair_5_l4(), {==}, {==}, pair_5_go4_0(), pair_5_late4_8())

def pair_5_from5_on() -> +List<P.Live>:
  Nil{}

def pair_5_from4_on() -> +List<P.Live>:
  pair_5_x4() <> pair_5_from5_on()

def pair_5_from3_on() -> +List<P.Live>:
  pair_5_x3() <> pair_5_from4_on()

def pair_5_from2_on() -> +List<P.Live>:
  pair_5_x2() <> pair_5_from3_on()

def pair_5_from1_on() -> +List<P.Live>:
  pair_5_x1() <> pair_5_from2_on()

def pair_5_ontime_from5() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_from5_on(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states())):
  T.loops_none(pair_5_from5_on(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states(), {==})

def pair_5_ontime_from4() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_from4_on(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states())):
  T.loops_go(pair_5_from4_on(), pair_5_x4(), pair_5_from5_on(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states(), pair_5_z4(), {==}, pair_5_ontime4_0(), {==}, pair_5_ontime_from5())

def pair_5_ontime_from3() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_from3_on(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states())):
  T.loops_go(pair_5_from3_on(), pair_5_x3(), pair_5_from4_on(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states(), pair_5_z3(), {==}, pair_5_ontime3_0(), {==}, pair_5_ontime_from4())

def pair_5_ontime_from2() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_from2_on(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states())):
  T.loops_go(pair_5_from2_on(), pair_5_x2(), pair_5_from3_on(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states(), pair_5_z2(), {==}, pair_5_ontime2_0(), {==}, pair_5_ontime_from3())

def pair_5_ontime_from1() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_from1_on(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states())):
  T.loops_go(pair_5_from1_on(), pair_5_x1(), pair_5_from2_on(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states(), pair_5_z1(), {==}, pair_5_ontime1_0(), {==}, pair_5_ontime_from2())

def pair_5_ontime_from0() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_states(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states())):
  T.loops_go(pair_5_states(), pair_5_x0(), pair_5_from1_on(), T.plan([0n, 0n], T.crafts(1n, Nil{})), 2n, pair_5_states(), pair_5_z0(), {==}, pair_5_ontime0_0(), {==}, pair_5_ontime_from1())

def pair_5_late_from5() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_from5_on(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states())):
  T.loops_none(pair_5_from5_on(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states(), {==})

def pair_5_late_from4() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_from4_on(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states())):
  T.loops_go(pair_5_from4_on(), pair_5_x4(), pair_5_from5_on(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states(), pair_5_l4(), {==}, pair_5_late4_0(), {==}, pair_5_late_from5())

def pair_5_late_from3() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_from3_on(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states())):
  T.loops_go(pair_5_from3_on(), pair_5_x3(), pair_5_from4_on(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states(), pair_5_l3(), {==}, pair_5_late3_0(), {==}, pair_5_late_from4())

def pair_5_late_from2() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_from2_on(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states())):
  T.loops_go(pair_5_from2_on(), pair_5_x2(), pair_5_from3_on(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states(), pair_5_l2(), {==}, pair_5_late2_0(), {==}, pair_5_late_from3())

def pair_5_late_from1() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_from1_on(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states())):
  T.loops_go(pair_5_from1_on(), pair_5_x1(), pair_5_from2_on(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states(), pair_5_l1(), {==}, pair_5_late1_0(), {==}, pair_5_late_from2())

def pair_5_late_from0() -> M.Yes(T.loops(~P.Live, ~P.step, ~T.dial, ~T.paint, ~T.in_line, ~P.same_live, pair_5_states(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states())):
  T.loops_go(pair_5_states(), pair_5_x0(), pair_5_from1_on(), T.plan([0n, 0n], T.late(0n)), 2n, pair_5_states(), pair_5_l0(), {==}, pair_5_late0_0(), {==}, pair_5_late_from1())

def pair_5_meets() -> M.Yes(T.quick(pair_5(), 413n, T.Cover{[0n, 0n], 0n, pair_5_states()})):
  T.quick_named(pair_5(), 413n, [0n, 0n], 0n, pair_5_states(), pair_5_t413(), 2n, {==}, pair_5_warm(), {==}, {==}, {==}, {==}, pair_5_ontime_from0(), pair_5_late_from0())

def pair_5_n0() -> V.Tally<P.Live>:
  V.Tally{0n, 0n, 0n, pair_5_nominal(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Belt{M.Empty{}, 536870912, 0n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 6n <> 8n <> 9n <> 10n <> 11n <> 12n <> Nil{}, 0n <> 0n <> 0n <> 0n <> Nil{}, 0n, False{}})}

def pair_5_n16() -> V.Tally<P.Live>:
  V.Tally{0n, 2n, 2n, pair_5_nominal(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.One{M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Belt{M.Empty{}, 536870912, 16n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 6n <> 8n <> 9n <> 10n <> 11n <> 12n <> Nil{}, 20n <> 20n <> 20n <> 20n <> Nil{}, 1n, False{}})}

def pair_5_n32() -> V.Tally<P.Live>:
  V.Tally{0n, 4n, 4n, pair_5_nominal(P.State{M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Smelt{0n, 0n, 0n, 0, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Belt{M.Empty{}, 536870912, 32n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 6n <> 8n <> 9n <> 10n <> 11n <> 12n <> Nil{}, 40n <> 40n <> 40n <> 40n <> Nil{}, 2n, False{}})}

def pair_5_n48() -> V.Tally<P.Live>:
  V.Tally{0n, 8n, 8n, pair_5_nominal(P.State{M.Smelt{1n, 1n, 0n, 0, 0n} <> M.Smelt{1n, 1n, 0n, 0, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Belt{M.Empty{}, 536870912, 48n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 6n <> 8n <> 9n <> 10n <> 11n <> 12n <> Nil{}, 0n <> 0n <> 0n <> 0n <> Nil{}, 3n, False{}})}

def pair_5_n64() -> V.Tally<P.Live>:
  V.Tally{0n, 10n, 10n, pair_5_nominal(P.State{M.Smelt{3n, 3n, 0n, 12, 0n} <> M.Smelt{3n, 3n, 0n, 12, 0n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> Nil{}, 20n <> 20n <> 20n <> 20n <> Nil{}, 4n, False{}})}

def pair_5_n80() -> V.Tally<P.Live>:
  V.Tally{0n, 12n, 12n, pair_5_nominal(P.State{M.Smelt{4n, 4n, 0n, 28, 0n} <> M.Smelt{4n, 4n, 0n, 28, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> Nil{}, 40n <> 40n <> 40n <> 40n <> Nil{}, 0n, False{}})}

def pair_5_n96() -> V.Tally<P.Live>:
  V.Tally{0n, 16n, 16n, pair_5_nominal(P.State{M.Smelt{4n, 3n, 0n, 4, 1n} <> M.Smelt{4n, 3n, 0n, 4, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Two{M.Silicon{}, 362387936, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 0n <> 0n <> 0n <> 0n <> Nil{}, 1n, False{}})}

def pair_5_n112() -> V.Tally<P.Live>:
  V.Tally{1n, 18n, 18n, pair_5_nominal(P.State{M.Smelt{6n, 5n, 0n, 20, 1n} <> M.Smelt{6n, 5n, 0n, 20, 1n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.One{M.Silicon{}, 448287488}, 448287488, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 20n <> 20n <> 20n <> 20n <> Nil{}, 2n, False{}})}

def pair_5_n128() -> V.Tally<P.Live>:
  V.Tally{2n, 20n, 20n, pair_5_nominal(P.State{M.Smelt{7n, 6n, 0n, 36, 1n} <> M.Smelt{7n, 6n, 0n, 36, 1n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Empty{}, 536870912, 11n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 40n <> 40n <> 40n <> 40n <> Nil{}, 3n, False{}})}

def pair_5_n144() -> V.Tally<P.Live>:
  V.Tally{2n, 24n, 24n, pair_5_nominal(P.State{M.Smelt{7n, 5n, 0n, 12, 1n} <> M.Smelt{7n, 5n, 0n, 12, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Two{M.Silicon{}, 512711904, M.Silicon{}, 297963520}, 297963520, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 0n <> 0n <> 0n <> 0n <> Nil{}, 4n, False{}})}

def pair_5_n160() -> V.Tally<P.Live>:
  V.Tally{4n, 26n, 26n, pair_5_nominal(P.State{M.Smelt{9n, 7n, 0n, 28, 1n} <> M.Smelt{9n, 7n, 0n, 28, 1n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 3n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 20n <> 20n <> 20n <> 20n <> Nil{}, 0n, False{}})}

def pair_5_n176() -> V.Tally<P.Live>:
  V.Tally{4n, 28n, 28n, pair_5_nominal(P.State{M.Smelt{9n, 6n, 0n, 4, 1n} <> M.Smelt{9n, 6n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Silicon{}, 362387936, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 40n <> 40n <> 40n <> 40n <> Nil{}, 1n, False{}})}

def pair_5_n192() -> V.Tally<P.Live>:
  V.Tally{5n, 32n, 32n, pair_5_nominal(P.State{M.Smelt{10n, 7n, 0n, 20, 1n} <> M.Smelt{10n, 7n, 0n, 20, 1n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Coal{}, 469762176, M.Coal{}, 244276256, M.Coal{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.One{M.Silicon{}, 448287488}, 448287488, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 0n <> 0n <> 0n <> 0n <> Nil{}, 2n, False{}})}

def pair_5_n208() -> V.Tally<P.Live>:
  V.Tally{6n, 32n, 34n, pair_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 36, 1n} <> M.Smelt{10n, 9n, 0n, 36, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Empty{}, 536870912, 11n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 80n <> 20n <> 80n <> 20n <> Nil{}, 3n, False{}})}

def pair_5_n224() -> V.Tally<P.Live>:
  V.Tally{6n, 34n, 36n, pair_5_nominal(P.State{M.Smelt{10n, 8n, 0n, 12, 1n} <> M.Smelt{10n, 8n, 0n, 12, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Two{M.Silicon{}, 512711904, M.Silicon{}, 297963520}, 297963520, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 100n <> 40n <> 100n <> 40n <> Nil{}, 4n, False{}})}

def pair_5_n240() -> V.Tally<P.Live>:
  V.Tally{8n, 34n, 40n, pair_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 28, 1n} <> M.Smelt{10n, 9n, 0n, 28, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n} <> M.Belt{M.Empty{}, 536870912, 3n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 180n <> 0n <> 180n <> 0n <> Nil{}, 0n, False{}})}

def pair_5_n256() -> V.Tally<P.Live>:
  V.Tally{8n, 34n, 42n, pair_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n} <> M.Belt{M.Two{M.Silicon{}, 362387936, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 260n <> 20n <> 260n <> 20n <> Nil{}, 1n, False{}})}

def pair_5_n272() -> V.Tally<P.Live>:
  V.Tally{9n, 36n, 44n, pair_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 20, 1n} <> M.Smelt{10n, 10n, 0n, 20, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n} <> M.Belt{M.One{M.Silicon{}, 448287488}, 448287488, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 280n <> 40n <> 280n <> 40n <> Nil{}, 2n, False{}})}

def pair_5_n288() -> V.Tally<P.Live>:
  V.Tally{10n, 36n, 46n, pair_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 36, 1n} <> M.Smelt{10n, 10n, 0n, 36, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 11n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 60n <> 300n <> 60n <> Nil{}, 3n, False{}})}

def pair_5_n304() -> V.Tally<P.Live>:
  V.Tally{10n, 38n, 48n, pair_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 12, 1n} <> M.Smelt{10n, 10n, 0n, 12, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 351650496, M.Sand{}, 131533368}, 131533368, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 351650496, M.Sand{}, 131533368}, 131533368, 0n} <> M.Belt{M.Two{M.Silicon{}, 512711904, M.Silicon{}, 297963520}, 297963520, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 275n <> 80n <> 275n <> 80n <> Nil{}, 4n, False{}})}

def pair_5_n320() -> V.Tally<P.Live>:
  V.Tally{12n, 38n, 50n, pair_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 28, 1n} <> M.Smelt{10n, 10n, 0n, 28, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 3n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 100n <> 300n <> 100n <> Nil{}, 0n, False{}})}

def pair_5_n336() -> V.Tally<P.Live>:
  V.Tally{12n, 38n, 50n, pair_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Silicon{}, 362387936, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 180n <> 300n <> 180n <> Nil{}, 1n, False{}})}

def pair_5_n352() -> V.Tally<P.Live>:
  V.Tally{13n, 40n, 54n, pair_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 20, 1n} <> M.Smelt{10n, 10n, 0n, 20, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 501974464, M.Sand{}, 281857216, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 501974464, M.Sand{}, 281857216, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.One{M.Silicon{}, 448287488}, 448287488, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 140n <> 300n <> 140n <> Nil{}, 2n, False{}})}

def pair_5_n368() -> V.Tally<P.Live>:
  V.Tally{14n, 40n, 54n, pair_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 36, 1n} <> M.Smelt{10n, 10n, 0n, 36, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 11n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 220n <> 300n <> 220n <> Nil{}, 3n, False{}})}

def pair_5_n384() -> V.Tally<P.Live>:
  V.Tally{14n, 42n, 56n, pair_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 12, 1n} <> M.Smelt{10n, 10n, 0n, 12, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 351650496, M.Sand{}, 131533368}, 131533368, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Two{M.Sand{}, 351650496, M.Sand{}, 131533368}, 131533368, 0n} <> M.Belt{M.Two{M.Silicon{}, 512711904, M.Silicon{}, 297963520}, 297963520, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 275n <> 240n <> 275n <> 240n <> Nil{}, 4n, False{}})}

def pair_5_n400() -> V.Tally<P.Live>:
  V.Tally{16n, 42n, 58n, pair_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 28, 1n} <> M.Smelt{10n, 10n, 0n, 28, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 3n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 260n <> 300n <> 260n <> Nil{}, 0n, False{}})}

def pair_5_n416() -> V.Tally<P.Live>:
  V.Tally{16n, 42n, 58n, pair_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Silicon{}, 362387936, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 1n, False{}})}

def pair_5_job_starts() -> {pair_5_n0() == V.fresh(P.Live, P.init(P.job(pair_5()))) : V.Tally<P.Live>}:
  {==}

def pair_5_count0() -> {T.tallied(16n, pair_5_n0()) == pair_5_n16() : V.Tally<P.Live>}:
  {==}

def pair_5_upto16() -> {T.tallied(16n, pair_5_n0()) == pair_5_n16() : V.Tally<P.Live>}:
  pair_5_count0()

def pair_5_count16() -> {T.tallied(16n, pair_5_n16()) == pair_5_n32() : V.Tally<P.Live>}:
  {==}

def pair_5_upto32() -> {T.tallied(32n, pair_5_n0()) == pair_5_n32() : V.Tally<P.Live>}:
  T.tally_on(16n, 16n, 32n, pair_5_n0(), pair_5_n16(), pair_5_n32(), {==}, pair_5_upto16(), pair_5_count16())

def pair_5_count32() -> {T.tallied(16n, pair_5_n32()) == pair_5_n48() : V.Tally<P.Live>}:
  {==}

def pair_5_upto48() -> {T.tallied(48n, pair_5_n0()) == pair_5_n48() : V.Tally<P.Live>}:
  T.tally_on(32n, 16n, 48n, pair_5_n0(), pair_5_n32(), pair_5_n48(), {==}, pair_5_upto32(), pair_5_count32())

def pair_5_count48() -> {T.tallied(16n, pair_5_n48()) == pair_5_n64() : V.Tally<P.Live>}:
  {==}

def pair_5_upto64() -> {T.tallied(64n, pair_5_n0()) == pair_5_n64() : V.Tally<P.Live>}:
  T.tally_on(48n, 16n, 64n, pair_5_n0(), pair_5_n48(), pair_5_n64(), {==}, pair_5_upto48(), pair_5_count48())

def pair_5_count64() -> {T.tallied(16n, pair_5_n64()) == pair_5_n80() : V.Tally<P.Live>}:
  {==}

def pair_5_upto80() -> {T.tallied(80n, pair_5_n0()) == pair_5_n80() : V.Tally<P.Live>}:
  T.tally_on(64n, 16n, 80n, pair_5_n0(), pair_5_n64(), pair_5_n80(), {==}, pair_5_upto64(), pair_5_count64())

def pair_5_count80() -> {T.tallied(16n, pair_5_n80()) == pair_5_n96() : V.Tally<P.Live>}:
  {==}

def pair_5_upto96() -> {T.tallied(96n, pair_5_n0()) == pair_5_n96() : V.Tally<P.Live>}:
  T.tally_on(80n, 16n, 96n, pair_5_n0(), pair_5_n80(), pair_5_n96(), {==}, pair_5_upto80(), pair_5_count80())

def pair_5_count96() -> {T.tallied(16n, pair_5_n96()) == pair_5_n112() : V.Tally<P.Live>}:
  {==}

def pair_5_upto112() -> {T.tallied(112n, pair_5_n0()) == pair_5_n112() : V.Tally<P.Live>}:
  T.tally_on(96n, 16n, 112n, pair_5_n0(), pair_5_n96(), pair_5_n112(), {==}, pair_5_upto96(), pair_5_count96())

def pair_5_count112() -> {T.tallied(16n, pair_5_n112()) == pair_5_n128() : V.Tally<P.Live>}:
  {==}

def pair_5_upto128() -> {T.tallied(128n, pair_5_n0()) == pair_5_n128() : V.Tally<P.Live>}:
  T.tally_on(112n, 16n, 128n, pair_5_n0(), pair_5_n112(), pair_5_n128(), {==}, pair_5_upto112(), pair_5_count112())

def pair_5_count128() -> {T.tallied(16n, pair_5_n128()) == pair_5_n144() : V.Tally<P.Live>}:
  {==}

def pair_5_upto144() -> {T.tallied(144n, pair_5_n0()) == pair_5_n144() : V.Tally<P.Live>}:
  T.tally_on(128n, 16n, 144n, pair_5_n0(), pair_5_n128(), pair_5_n144(), {==}, pair_5_upto128(), pair_5_count128())

def pair_5_count144() -> {T.tallied(16n, pair_5_n144()) == pair_5_n160() : V.Tally<P.Live>}:
  {==}

def pair_5_upto160() -> {T.tallied(160n, pair_5_n0()) == pair_5_n160() : V.Tally<P.Live>}:
  T.tally_on(144n, 16n, 160n, pair_5_n0(), pair_5_n144(), pair_5_n160(), {==}, pair_5_upto144(), pair_5_count144())

def pair_5_count160() -> {T.tallied(16n, pair_5_n160()) == pair_5_n176() : V.Tally<P.Live>}:
  {==}

def pair_5_upto176() -> {T.tallied(176n, pair_5_n0()) == pair_5_n176() : V.Tally<P.Live>}:
  T.tally_on(160n, 16n, 176n, pair_5_n0(), pair_5_n160(), pair_5_n176(), {==}, pair_5_upto160(), pair_5_count160())

def pair_5_count176() -> {T.tallied(16n, pair_5_n176()) == pair_5_n192() : V.Tally<P.Live>}:
  {==}

def pair_5_upto192() -> {T.tallied(192n, pair_5_n0()) == pair_5_n192() : V.Tally<P.Live>}:
  T.tally_on(176n, 16n, 192n, pair_5_n0(), pair_5_n176(), pair_5_n192(), {==}, pair_5_upto176(), pair_5_count176())

def pair_5_count192() -> {T.tallied(16n, pair_5_n192()) == pair_5_n208() : V.Tally<P.Live>}:
  {==}

def pair_5_upto208() -> {T.tallied(208n, pair_5_n0()) == pair_5_n208() : V.Tally<P.Live>}:
  T.tally_on(192n, 16n, 208n, pair_5_n0(), pair_5_n192(), pair_5_n208(), {==}, pair_5_upto192(), pair_5_count192())

def pair_5_count208() -> {T.tallied(16n, pair_5_n208()) == pair_5_n224() : V.Tally<P.Live>}:
  {==}

def pair_5_upto224() -> {T.tallied(224n, pair_5_n0()) == pair_5_n224() : V.Tally<P.Live>}:
  T.tally_on(208n, 16n, 224n, pair_5_n0(), pair_5_n208(), pair_5_n224(), {==}, pair_5_upto208(), pair_5_count208())

def pair_5_count224() -> {T.tallied(16n, pair_5_n224()) == pair_5_n240() : V.Tally<P.Live>}:
  {==}

def pair_5_upto240() -> {T.tallied(240n, pair_5_n0()) == pair_5_n240() : V.Tally<P.Live>}:
  T.tally_on(224n, 16n, 240n, pair_5_n0(), pair_5_n224(), pair_5_n240(), {==}, pair_5_upto224(), pair_5_count224())

def pair_5_count240() -> {T.tallied(16n, pair_5_n240()) == pair_5_n256() : V.Tally<P.Live>}:
  {==}

def pair_5_upto256() -> {T.tallied(256n, pair_5_n0()) == pair_5_n256() : V.Tally<P.Live>}:
  T.tally_on(240n, 16n, 256n, pair_5_n0(), pair_5_n240(), pair_5_n256(), {==}, pair_5_upto240(), pair_5_count240())

def pair_5_count256() -> {T.tallied(16n, pair_5_n256()) == pair_5_n272() : V.Tally<P.Live>}:
  {==}

def pair_5_upto272() -> {T.tallied(272n, pair_5_n0()) == pair_5_n272() : V.Tally<P.Live>}:
  T.tally_on(256n, 16n, 272n, pair_5_n0(), pair_5_n256(), pair_5_n272(), {==}, pair_5_upto256(), pair_5_count256())

def pair_5_count272() -> {T.tallied(16n, pair_5_n272()) == pair_5_n288() : V.Tally<P.Live>}:
  {==}

def pair_5_upto288() -> {T.tallied(288n, pair_5_n0()) == pair_5_n288() : V.Tally<P.Live>}:
  T.tally_on(272n, 16n, 288n, pair_5_n0(), pair_5_n272(), pair_5_n288(), {==}, pair_5_upto272(), pair_5_count272())

def pair_5_count288() -> {T.tallied(16n, pair_5_n288()) == pair_5_n304() : V.Tally<P.Live>}:
  {==}

def pair_5_upto304() -> {T.tallied(304n, pair_5_n0()) == pair_5_n304() : V.Tally<P.Live>}:
  T.tally_on(288n, 16n, 304n, pair_5_n0(), pair_5_n288(), pair_5_n304(), {==}, pair_5_upto288(), pair_5_count288())

def pair_5_count304() -> {T.tallied(16n, pair_5_n304()) == pair_5_n320() : V.Tally<P.Live>}:
  {==}

def pair_5_upto320() -> {T.tallied(320n, pair_5_n0()) == pair_5_n320() : V.Tally<P.Live>}:
  T.tally_on(304n, 16n, 320n, pair_5_n0(), pair_5_n304(), pair_5_n320(), {==}, pair_5_upto304(), pair_5_count304())

def pair_5_count320() -> {T.tallied(16n, pair_5_n320()) == pair_5_n336() : V.Tally<P.Live>}:
  {==}

def pair_5_upto336() -> {T.tallied(336n, pair_5_n0()) == pair_5_n336() : V.Tally<P.Live>}:
  T.tally_on(320n, 16n, 336n, pair_5_n0(), pair_5_n320(), pair_5_n336(), {==}, pair_5_upto320(), pair_5_count320())

def pair_5_count336() -> {T.tallied(16n, pair_5_n336()) == pair_5_n352() : V.Tally<P.Live>}:
  {==}

def pair_5_upto352() -> {T.tallied(352n, pair_5_n0()) == pair_5_n352() : V.Tally<P.Live>}:
  T.tally_on(336n, 16n, 352n, pair_5_n0(), pair_5_n336(), pair_5_n352(), {==}, pair_5_upto336(), pair_5_count336())

def pair_5_count352() -> {T.tallied(16n, pair_5_n352()) == pair_5_n368() : V.Tally<P.Live>}:
  {==}

def pair_5_upto368() -> {T.tallied(368n, pair_5_n0()) == pair_5_n368() : V.Tally<P.Live>}:
  T.tally_on(352n, 16n, 368n, pair_5_n0(), pair_5_n352(), pair_5_n368(), {==}, pair_5_upto352(), pair_5_count352())

def pair_5_count368() -> {T.tallied(16n, pair_5_n368()) == pair_5_n384() : V.Tally<P.Live>}:
  {==}

def pair_5_upto384() -> {T.tallied(384n, pair_5_n0()) == pair_5_n384() : V.Tally<P.Live>}:
  T.tally_on(368n, 16n, 384n, pair_5_n0(), pair_5_n368(), pair_5_n384(), {==}, pair_5_upto368(), pair_5_count368())

def pair_5_count384() -> {T.tallied(16n, pair_5_n384()) == pair_5_n400() : V.Tally<P.Live>}:
  {==}

def pair_5_upto400() -> {T.tallied(400n, pair_5_n0()) == pair_5_n400() : V.Tally<P.Live>}:
  T.tally_on(384n, 16n, 400n, pair_5_n0(), pair_5_n384(), pair_5_n400(), {==}, pair_5_upto384(), pair_5_count384())

def pair_5_count400() -> {T.tallied(16n, pair_5_n400()) == pair_5_n416() : V.Tally<P.Live>}:
  {==}

def pair_5_upto416() -> {T.tallied(416n, pair_5_n0()) == pair_5_n416() : V.Tally<P.Live>}:
  T.tally_on(400n, 16n, 416n, pair_5_n0(), pair_5_n400(), pair_5_n416(), {==}, pair_5_upto400(), pair_5_count400())

def pair_5_o0() -> V.Tally<P.Live>:
  V.Tally{0n, 0n, 0n, pair_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Silicon{}, 362387936, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 1n, False{}})}

def pair_5_o16() -> V.Tally<P.Live>:
  V.Tally{1n, 2n, 4n, pair_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 20, 1n} <> M.Smelt{10n, 10n, 0n, 20, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 501974464, M.Sand{}, 281857216, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 501974464, M.Sand{}, 281857216, M.Sand{}, 56371448}, 56371448, 0n} <> M.Belt{M.One{M.Silicon{}, 448287488}, 448287488, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 255n <> 300n <> 255n <> Nil{}, 2n, False{}})}

def pair_5_o32() -> V.Tally<P.Live>:
  V.Tally{2n, 2n, 4n, pair_5_nominal(P.State{M.Smelt{10n, 10n, 0n, 36, 1n} <> M.Smelt{10n, 10n, 0n, 36, 1n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n} <> M.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n} <> M.Belt{M.Empty{}, 536870912, 11n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 3n, False{}})}

def pair_5_o40() -> V.Tally<P.Live>:
  V.Tally{2n, 2n, 4n, pair_5_nominal(P.State{M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Smelt{10n, 9n, 0n, 4, 1n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Coal{}, 416075040, M.Coal{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Sand{}, 416075040, M.Sand{}, 201326592}, 201326592, 0n} <> M.Belt{M.Two{M.Silicon{}, 362387936, M.Silicon{}, 268435456}, 268435456, 0n} <> M.Still{} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Belt{M.Empty{}, 536870912, 60n} <> M.Still{} <> Nil{}, 0n <> 1n <> 2n <> 3n <> 4n <> 5n <> 12n <> 6n <> Nil{}, 300n <> 300n <> 300n <> 300n <> Nil{}, 1n, False{}})}

def pair_5_lap0() -> {T.tallied(16n, pair_5_o0()) == pair_5_o16() : V.Tally<P.Live>}:
  {==}

def pair_5_laps16() -> {T.tallied(16n, pair_5_o0()) == pair_5_o16() : V.Tally<P.Live>}:
  pair_5_lap0()

def pair_5_lap16() -> {T.tallied(16n, pair_5_o16()) == pair_5_o32() : V.Tally<P.Live>}:
  {==}

def pair_5_laps32() -> {T.tallied(32n, pair_5_o0()) == pair_5_o32() : V.Tally<P.Live>}:
  T.tally_on(16n, 16n, 32n, pair_5_o0(), pair_5_o16(), pair_5_o32(), {==}, pair_5_laps16(), pair_5_lap16())

def pair_5_lap32() -> {T.tallied(8n, pair_5_o32()) == pair_5_o40() : V.Tally<P.Live>}:
  {==}

def pair_5_laps40() -> {T.tallied(40n, pair_5_o0()) == pair_5_o40() : V.Tally<P.Live>}:
  T.tally_on(32n, 8n, 40n, pair_5_o0(), pair_5_o32(), pair_5_o40(), {==}, pair_5_laps32(), pair_5_lap32())

def pair_5_request() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{10n, 0n}, R.Rate{10n, 0n}}

def pair_5_again() -> {pair_5_o0() == V.fresh(P.Live, V.state_of(P.Live, pair_5_n416())) : V.Tally<P.Live>}:
  {==}

def pair_5_closes() -> {V.state_of(P.Live, pair_5_o40()) == V.state_of(P.Live, pair_5_n416()) : P.Live}:
  {==}

def pair_5_loop() -> T.Loop(P.init(P.job(pair_5())), 416n, 39n, pair_5_n416(), pair_5_o40()):
  T.loop_from(P.init(P.job(pair_5())), 416n, 39n, pair_5_n0(), pair_5_o0(), pair_5_n416(), pair_5_o40(), pair_5_job_starts(), pair_5_upto416(), pair_5_again(), pair_5_laps40(), pair_5_closes())

def pair_5_runs() -> P.runs(pair_5_request(), pair_5(), 1n):
  T.runs_from(R.Rate{3n, 0n}, R.Rate{10n, 0n}, R.Rate{10n, 0n}, pair_5(), 1n, 416n, 39n, pair_5_n416(), pair_5_o40(), {==}, pair_5_loop(), {==}, {==}, {==})

# P8 for this print.
def pair_5_runs8() -> T.runs8(pair_5_request(), pair_5(), 1n):
  T.quick_runs8(pair_5_request(), pair_5(), 1n, 413n, T.Cover{[0n, 0n], 0n, pair_5_states()}, pair_5_runs(), {==}, pair_5_meets())

# ---- Prints of any blocks, for every luck (TimingBlocks.bend) ----
#
# A program finds the reps, the Nominal loops and the covers. Nothing here is
# trusted: W.quick_runs, W.quick_keeps and W.stops check what comes out.

type BlockHunt is Data:
  BlockHunt{todo: +List<B.Live>, seen: +List<B.Live>}

def b_follow(+x: B.Live, +cs: +List<T.Row>) -> Maybe<&2, B.Live>:
  T.replay(~B.Live, ~B.step, ~Law.dial, ~W.paint, ~W.in_line, cs, True{}, x)

def b_both_ways(a: Maybe<&2, B.Live>, b: Maybe<&2, B.Live>, k: Nat, +x: B.Live, +seen: +List<B.Live>, todo: +List<B.Live>) -> BlockHunt:
  match a b:
    case Some{y} Some{z}:
      +vs = T.zeros(k)
      BlockHunt{W.paint(vs, y) <> W.paint(vs, z) <> todo, x <> seen}
    case _ _:
      BlockHunt{Nil{}, x <> seen}

def b_expand(known: Bool, +x: B.Live, +todo: +List<B.Live>, +seen: +List<B.Live>, +cs: +List<T.Row>, +ds: +List<T.Row>, k: Nat) -> BlockHunt:
  match known:
    case True{}:
      BlockHunt{todo, seen}
    case False{}:
      b_both_ways(b_follow(x, cs), b_follow(x, ds), k, x, seen, todo)

def b_hunt(fuel: Nat, h: BlockHunt, +cs: +List<T.Row>, +ds: +List<T.Row>, +k: Nat) -> +List<B.Live>:
  match fuel h:
    case 0n BlockHunt{todo, seen}:
      seen
    case 1n+f BlockHunt{Nil{}, seen}:
      seen
    case 1n+f BlockHunt{Con{+x, +r}, +seen}:
      b_hunt(f, b_expand(T.among(~B.Live, ~B.same_live, x, seen), x, r, seen, cs, ds, k), cs, ds, k)

def b_sooner(yes: Bool, x: Nat, more: Unit -> Nat) -> Nat:
  match yes:
    case True{}:
      x
    case False{}:
      more(Unit{})

def b_word_at(vs: +List<U32>, i: Nat) -> U32:
  match vs i:
    case Nil{} i:
      0
    case Con{v, r} 0n:
      v
    case Con{v, r} 1n+j:
      b_word_at(r, j)

def b_clocks_at(+x: B.Live) -> +List<U32>:
  T.clocks_in(Law.dial(x))

# The next tick at which smelter i starts a craft.
def b_craft_start(n: Nat, +i: Nat, +x: B.Live, +w: Nat) -> Nat:
  match n:
    case 0n:
      w
    case 1n+m:
      b_sooner(U32.is_lt(b_word_at(b_clocks_at(x), i), 13421760), w, u => b_craft_start(m, i, B.step(x), 1n+w))

# How many ticks clock v is b_behind clock p, if less than n.
def b_behind(n: Nat, +e: Nat, +v: U32, +p: U32) -> Nat:
  match n:
    case 0n:
      999n
    case 1n+m:
      b_sooner(U32.is_eq(v, p), e, u => b_behind(m, 1n+e, T.pace(M.Float{}, v), p))

def b_lags_of(vs: +List<U32>, +p: U32) -> +List<Nat>:
  match vs:
    case Nil{}:
      Nil{}
    case Con{v, r}:
      b_behind(200n, 0n, v, p) <> b_lags_of(r, p)

def b_cover_from(+x: B.Live, +lags: +List<Nat>) -> T.Cover<B.Live>:
  +k = T.size_lags(lags)
  T.Cover{lags, 0n, b_hunt(20000n, BlockHunt{[W.paint(T.zeros(k), x)], Nil{}}, T.plan(lags, T.crafts(1n, Nil{})), T.plan(lags, T.late(0n)), k)}

def cover_at(+x: B.Live, +i: Nat, +w: Nat) -> T.Cover<B.Live>:
  +vs = b_clocks_at(x)
  b_cover_from(x, b_lags_of(vs, b_word_at(vs, i)))

type Found is Data:
  Found{w: Nat, c: T.Cover<B.Live>}

def found_at(+x: B.Live, +i: Nat, +w: Nat, +n: Nat) -> Found:
  Found{n, cover_at(C.run(~B.Live, ~B.step, Nat.sub(n, w), x), i, n)}

def good(+x: B.Live, f: Found) -> Bool:
  match f:
    case Found{w, +c}:
      W.quick(x, w, c)

def sooner_f(yes: Bool, a: Found, more: Unit -> Found) -> Found:
  match yes:
    case True{}:
      a
    case False{}:
      more(Unit{})

# The first of smelters i, i + 1, ... that can lead.
def lead(m: Nat, +i: Nat, +x: B.Live, +y: B.Live, +w: Nat) -> Found:
  match m:
    case 0n:
      Found{0n, T.Cover{Nil{}, 0n, Nil{}}}
    case 1n++p:
      +f = found_at(y, i, w, b_craft_start(50n, i, y, w))
      sooner_f(good(x, f), f, u => lead(p, 1n+i, x, y, w))

def count_words(vs: +List<U32>) -> Nat:
  match vs:
    case Nil{}:
      0n
    case Con{v, r}:
      1n+count_words(r)

def find(+x: B.Live, +w: Nat) -> Found:
  lead(count_words(b_clocks_at(x)), 0n, x, C.run(~B.Live, ~B.step, w, x), w)

def paired(r: Maybe<(Nat & Nat)>, f: Found) -> W.Proof:
  match r f:
    case Some{(i, p)} Found{w, c}:
      W.Proof{i, p, w, c}
    case None{} Found{w, c}:
      W.Proof{0n, 0n, w, c}

def proof(+d: B.Design, +l: B.Luck, +w: Nat) -> W.Proof:
  paired(Rep.search(~B.Live, ~B.step, ~B.same_live, 16n, Law.start(Law.Filed{}, B.Job{d, M.Nominal{}, l})), find(Law.start(Law.Filed{}, B.Job{d, M.Float{}, l}), w))

def proofs(rows: +List<W.Reps>, +d: B.Design, +w: Nat) -> +List<W.Proof>:
  match rows:
    case Nil{}:
      Nil{}
    case Con{W.Reps{cs}, r}:
      proof(d, W.luck_from(cs), w) <> proofs(r, d, w)

# ---- Reps: one for each different block that the orders and starts give ----

def add_rep(old: Bool, c: W.Choice, reps: +List<W.Choice>) -> +List<W.Choice>:
  match old:
    case True{}:
      reps
    case False{}:
      c <> reps

def by_start(rows: +List<B.Row>, +cs: +List<Nat>, +ws: +List<B.Way>, +t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +reps: +List<W.Choice>) -> +List<W.Choice>:
  match rows:
    case Nil{}:
      reps
    case Con{B.Row{+us}, r}:
      by_start(r, cs, ws, t, k, places, on, tray, add_rep(W.hit(t, k, places, on, tray, ws, us, reps), W.Choice{cs, us}, reps))

def by_order(rows: +List<B.Row>, +t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +reps: +List<W.Choice>) -> +List<W.Choice>:
  match rows:
    case Nil{}:
      reps
    case Con{B.Row{+cs}, r}:
      +ws = B.permute(cs, W.near_of(t, places))
      by_order(r, t, k, places, on, tray, by_start(W.starts_if(W.counts(B.block_of(t)), W.len_ways(ws)), cs, ws, t, k, places, on, tray, reps))

def all_reps(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool) -> +List<W.Reps>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      W.Reps{by_order(W.codes_of(W.len_ways(W.near_of(t, places))), t, k, places, on, tray, Nil{})} <> all_reps(r, 1n+k, places, on, tray)

def reps_for(s: B.Site) -> +List<W.Reps>:
  match s:
    case B.Site{+places, feeds, nodes, own}:
      all_reps(places, 0n, places, B.power(places, nodes, own), B.has_tray(places))

# 1 if the quick condition says that the print runs for every luck.
def runs_always(+q: R.Request, +d: B.Design, +w: Nat) -> Nat:
  +repss = reps_for(B.site(d))
  M.ones(W.quick_runs(Law.Filed{}, q, d, 1n, repss, proofs(W.combos(repss), d, w)))

def keeps_with(+q: R.Request, +d: B.Design, +rs: +List<R.Rate>, +w: Nat) -> Nat:
  +e = Law.supplied(d, rs)
  +repss = reps_for(B.site(e))
  M.ones(Law.offers(d, rs, q) && W.quick_keeps(Law.Filed{}, q, d, 1n, [W.Tried{rs, repss, proofs(W.combos(repss), e, w)}]))

def stops_by(r: Maybe<(Nat & Nat)>, +q: R.Request, +d: B.Design, +rs: +List<R.Rate>) -> Nat:
  match r:
    case Some{(i, p)}:
      M.ones(W.stops(Law.Filed{}, q, d, 1n, rs, B.no_luck(), i, p))
    case None{}:
      9n

# 1 if the print makes too little at the rates rs, so that Law.keeps is false.
def stops_at(+q: R.Request, +d: B.Design, +rs: +List<R.Rate>) -> Nat:
  stops_by(Rep.search(~B.Live, ~B.step, ~B.same_live, 20n, Law.start(Law.Filed{}, B.Job{Law.supplied(d, rs), M.Nominal{}, B.no_luck()})), q, d, rs)

# With belts full of coal and sand, the 4x2 and the 6x2 also keep working for n
# copies and every request of at most the full rate: one check settles them all.
def full_belts(+r: R.Rate) -> +List<R.Rate>:
  [r, r]

def part_of(+w: R.Rate) -> R.Request:
  R.Request{w, w, R.scale(2n, w)}

def part_4x2(+w: R.Rate, +n: Nat, +le: R.Le(w, R.scale(n, R.Rate{3n, 1n})),
  one: W.keeps_at(Law.Filed{}, D.p_4x2_ask(), D.p_4x2(), 1n, full_belts(R.Rate{4n, 0n}))) ->
    W.keeps_at(Law.Filed{}, part_of(w), Law.supplied(D.p_4x2(), [w, R.scale(2n, w)]), n, full_belts(R.Rate{4n, 0n})):
  W.keeps_less(Law.Filed{}, D.p_4x2_ask(), part_of(w), D.p_4x2(), Law.supplied(D.p_4x2(), [w, R.scale(2n, w)]), n, full_belts(R.Rate{4n, 0n}), le, {==}, one)

def part_6x2(+w: R.Rate, +n: Nat, +le: R.Le(w, R.scale(n, R.Rate{3n, 0n})),
  one: W.keeps_at(Law.Filed{}, D.p_k2_6x2_ask(), D.p_k2_6x2(), 1n, full_belts(R.Rate{11n, 0n}))) ->
    W.keeps_at(Law.Filed{}, part_of(w), Law.supplied(D.p_k2_6x2(), [w, R.scale(2n, w)]), n, full_belts(R.Rate{11n, 0n})):
  W.keeps_less(Law.Filed{}, D.p_k2_6x2_ask(), part_of(w), D.p_k2_6x2(), Law.supplied(D.p_k2_6x2(), [w, R.scale(2n, w)]), n, full_belts(R.Rate{11n, 0n}), le, {==}, one)

def slack_by(r: Maybe<(Nat & Nat)>, +q: R.Request, +d: B.Design) -> Nat:
  match r:
    case Some{(j, p)}:
      M.ones(W.misses(Law.Filed{}, q, d, 1n, B.no_luck(), W.Slack{j, p}))
    case None{}:
      9n

# 1 if the Float run does too little work at the design's own rates.
def slack_at(+q: R.Request, +d: B.Design) -> Nat:
  slack_by(Rep.search(~B.Live, ~B.step, ~B.same_live, 20n, Law.start(Law.Filed{}, B.Job{d, M.Float{}, B.no_luck()})), q, d)

# The table's print for k = 2 (model/Table.bend on claude/bend-swap).
def p_2x6() -> B.Design:
  B.Design{B.Layout{2n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, G.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, G.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, G.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 2n, G.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 0n, 3n, G.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 3n, G.East{}, None{}, None{}, [G.Link{0n, 0n}]}]},
    [P.Inlet{0n, 2n, G.West{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{0n, 3n, G.West{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{1n, 2n, G.East{}}],
    [G.Link{1n, 3n}]}

def p_2x6_ask() -> R.Request:
  part_of(R.Rate{3n, 0n})

def part_2x6(+w: R.Rate, +n: Nat, +le: R.Le(w, R.scale(n, R.Rate{3n, 0n})),
  one: W.keeps_at(Law.Filed{}, p_2x6_ask(), p_2x6(), 1n, full_belts(R.Rate{11n, 0n}))) ->
    W.keeps_at(Law.Filed{}, part_of(w), Law.supplied(p_2x6(), [w, R.scale(2n, w)]), n, full_belts(R.Rate{11n, 0n})):
  W.keeps_less(Law.Filed{}, p_2x6_ask(), part_of(w), p_2x6(), Law.supplied(p_2x6(), [w, R.scale(2n, w)]), n, full_belts(R.Rate{11n, 0n}), le, {==}, one)

# At half its rate a smelter waits. The 4x2 then repeats every 5,592,400 ticks
# under Float, and does the labour of the request.
def half_4x2() -> Nat:
  M.ones(W.proves(True{}, Law.Filed{}, part_of(R.Rate{3n, 3n}), Law.supplied(D.p_4x2(), [R.Rate{3n, 3n}, R.Rate{3n, 1n}]), 1n, B.no_luck(),
    W.Loops{148n, 79n, 228n, 5592399n}))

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
    expect("for ever: 4x2", 1n, lasting(single(tenths(15n), tenths(30n)), 0n, 600n))
    expect("for ever: 4x2, 5/s on offer", 1n, lasting(single(tenths(50n), tenths(50n)), 0n, 600n))
    expect("for ever: 7x2", 1n, lasting(pair(G.Conveyor{}, tenths(15n), tenths(30n)), 0n, 600n))
    expect("for ever: 7x2, titanium outlet", 1n, lasting(pair(G.Titanium{}, tenths(15n), tenths(30n)), 0n, 600n))
    expect("for ever: 7x2, a tenth more supply", 1n, lasting(pair(G.Conveyor{}, tenths(17n), tenths(33n)), 0n, 20000n))
    expect("for ever: 14x2", 1n, lasting(pairs(G.Conveyor{}, tenths(15n), tenths(30n)), 1n, 600n))
    expect("for ever: coal passing on conveyor at 1.5/s, of 2 orders", 0n, lasting_beside(G.Conveyor{}, tenths(15n)))
    expect("for ever: at 1.6/s", 0n, lasting_beside(G.Conveyor{}, tenths(16n)))
    expect("for ever: at 3/s", 2n, lasting_beside(G.Conveyor{}, tenths(30n)))
    expect("for ever: at 4.5/s", 2n, lasting_beside(G.Conveyor{}, tenths(45n)))
    expect("for ever: on titanium at 1.5/s", 0n, lasting_beside(G.Titanium{}, tenths(15n)))
    expect("for ever: at 3/s", 0n, lasting_beside(G.Titanium{}, tenths(30n)))
    expect("for ever: at 4.5/s", 2n, lasting_beside(G.Titanium{}, tenths(45n)))
    expect("for ever: at 9/s", 2n, lasting_beside(G.Titanium{}, tenths(90n)))
    expect("any blocks: the 4x2 with full belts, every luck", 1n, keeps_with(D.p_4x2_ask(), D.p_4x2(), [R.Rate{4n, 0n}, R.Rate{4n, 0n}], 600n))
    expect("any blocks: the 6x2 with full belts, every luck", 1n, keeps_with(D.p_k2_6x2_ask(), D.p_k2_6x2(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], 1200n))
    expect("any blocks: the 4x2 with a fifth more, every luck", 1n, keeps_with(D.p_4x2_ask(), D.p_4x2(), [R.Rate{9n, 4n}, R.Rate{18n, 4n}], 3000n))
    expect("any blocks: the 6x2 with a fifth more, every luck", 1n, keeps_with(D.p_k2_6x2_ask(), D.p_k2_6x2(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], 3000n))
    expect("any blocks: the 2x6 with full belts, every luck", 1n, keeps_with(p_2x6_ask(), p_2x6(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], 1200n))
    expect("any blocks: the 2x6 with a fifth more, every luck", 1n, keeps_with(p_2x6_ask(), p_2x6(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], 3000n))
    expect("any blocks: the 4x2 at half its rate, one start", 1n, half_4x2())
    expect("any blocks: a coal belt beside a smelter stops at 2 percent more", 1n, stops_at(D.p_k2_cost126_ask(), D.p_k2_cost126(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}]))
    expect("any blocks: under Float as well", 1n, slack_at(D.p_k2_cost126_ask(), Law.supplied(D.p_k2_cost126(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}])))
