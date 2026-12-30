import Base
import ../../model/Blocks.bend as B
import ../../model/CheapParts.bend as Parts
import ../../model/CheapTest.bend as Test
import ../../model/Cycle.bend as C
import ../../model/Game.bend as Game
import ../../model/Last.bend as Last
import ../../model/Handover.bend as H
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule

# Evidence against two small prints of two smelters, each for every request over 1.5 and up to 3 a second.

def tile(b: B.Block, x: Nat, y: Nat, rot: Game.Rot) -> B.Tile:
  B.Tile{b, x, y, rot, None{}, None{}, []}

# A node that powers the smelters at 0, 0 and 2, 1.
def node(x: Nat, y: Nat) -> B.Tile:
  B.Tile{B.Node{}, x, y, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 1n}]}

def inlet(x: Nat, y: Nat, from: Game.Rot, i: M.Item) -> P.Inlet:
  P.Inlet{x, y, from, i, R.Rate{0n, 0n}}

# A titanium conveyor brings both to a router, and the router stands at the outlet: cost 124.
def spill() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      tile(B.Smelter{}, 0n, 0n, Game.East{}),
      tile(B.Smelter{}, 2n, 1n, Game.East{}),
      node(3n, 0n),
      tile(B.Titanium{}, 0n, 2n, Game.East{}),
      tile(B.Router{}, 1n, 2n, Game.East{})]},
    [inlet(0n, 2n, Game.North{}, M.Coal{}), inlet(0n, 2n, Game.West{}, M.Sand{})],
    [P.Outlet{1n, 2n, Game.North{}}],
    [Game.Link{3n, 0n}]}

# Each smelter gets one of the two items: nothing is ever made. Cost 121.
def parted() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      tile(B.Smelter{}, 0n, 0n, Game.East{}),
      tile(B.Smelter{}, 2n, 1n, Game.East{}),
      node(3n, 0n),
      tile(B.Conveyor{}, 0n, 2n, Game.South{}),
      tile(B.Conveyor{}, 1n, 2n, Game.East{}),
      tile(B.Conveyor{}, 2n, 0n, Game.South{})]},
    [inlet(0n, 2n, Game.North{}, M.Coal{}), inlet(1n, 2n, Game.North{}, M.Sand{})],
    [P.Outlet{2n, 0n, Game.South{}}],
    [Game.Link{3n, 0n}]}

def three() -> R.Rate:
  R.Rate{3n, 0n}

def few() -> {Parts.others(B.tiles_of(spill())) == 6n : Nat}:
  {==}

# ---- The run of spill in stages ----
# Written by explore/cheap/stages.py: the kernel runs out of fuel on the whole run.

def full() -> B.Design:
  B.Design{B.Layout{4n, 3n, [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 1n}]}, B.Tile{B.Titanium{}, 0n, 2n, Game.East{}, None{}, None{}, []}, B.Tile{B.Router{}, 1n, 2n, Game.East{}, None{}, None{}, []}]}, [P.Inlet{0n, 2n, Game.North{}, M.Coal{}, R.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, R.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.North{}}], [Game.Link{3n, 0n}]}

def site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 7n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{6n, 5n}]}, B.Tile{B.Titanium{}, 4n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Router{}, 5n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 4n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 5n, 7n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 4n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 3n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Void{}, 5n, 8n, Game.North{}, None{}, None{}, []}], [B.Feed{Some{5n}, Game.South{}, 7n, M.Coal{}, R.Rate{11n, 59n}}, B.Feed{Some{3n}, Game.East{}, 8n, M.Sand{}, R.Rate{11n, 59n}}], [2n], []}

def plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.East{}, Some{4n}, False{}}, B.Hub{[B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.North{}}]}, B.Track{43003360, False{}, Game.South{}, Some{3n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{9n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{5n}, True{}}, B.Track{18790482, False{}, Game.East{}, Some{3n}, True{}}, B.Sink{}], [B.Feed{Some{5n}, Game.South{}, 7n, M.Coal{}, R.Rate{11n, 59n}}, B.Feed{Some{3n}, Game.East{}, 8n, M.Sand{}, R.Rate{11n, 59n}}]}

def at0() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 3n, 4n, 5n, 6n, 7n, 8n, 9n], [0n, 0n], 0n, False{}, False{}}

def at8() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.One{M.Sand{}, 129010080}, 129010080, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Belt{M.One{M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Still{}], [0n, 1n, 3n, 4n, 5n, 6n, 7n, 8n, 9n], [28n, 28n], 8n, True{}, False{}}

def at16() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 473036960, M.Sand{}, 258020160}, 258020160, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Belt{M.Two{M.Coal{}, 473036960, M.Coal{}, 258020160}, 258020160, 0n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Still{}], [0n, 1n, 3n, 4n, 5n, 6n, 7n, 8n, 9n], [56n, 56n], 16n, True{}, False{}}

def at24() -> B.State:
  B.State{[B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 0n, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Still{}], [0n, 1n, 3n, 4n, 5n, 6n, 7n, 8n, 9n], [84n, 24n], 4n, True{}, False{}}

def at32() -> B.State:
  B.State{[B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 473036960, M.Sand{}, 215016800}, 215016800, 0n}, B.Held{None{}, 0n, False{}, 0n, 4n, 0n, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.One{M.Sand{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Still{}], [0n, 1n, 3n, 4n, 5n, 6n, 7n, 8n, 9n], [172n, 52n], 12n, True{}, False{}}

def at40() -> B.State:
  B.State{[B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 86006720}, 86006720, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 0n, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.One{M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}], [0n, 1n, 3n, 4n, 5n, 6n, 7n, 8n, 9n], [260n, 20n], 0n, True{}, False{}}

def at48() -> B.State:
  B.State{[B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Held{None{}, 0n, False{}, 0n, 4n, 0n, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 375809696, M.Sand{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 48n}, B.Belt{M.Empty{}, 536870912, 48n}, B.Still{}], [0n, 1n, 3n, 4n, 5n, 6n, 7n, 8n, 9n], [300n, 48n], 8n, True{}, False{}}

def at56() -> B.State:
  B.State{[B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 0n, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 526133664, M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 56n}, B.Belt{M.Empty{}, 536870912, 56n}, B.Still{}], [0n, 1n, 3n, 4n, 5n, 6n, 7n, 8n, 9n], [300n, 16n], 16n, True{}, False{}}

def is_full() -> {Last.filled(spill()) == full() : B.Design}:
  {==}

def begun() -> {B.init(B.Job{full(), M.Nominal{}, B.no_luck()}) == B.Live{plant(), at0()} : B.Live}:
  Last.begun(full(), B.no_luck(), site(), plant(), at0(), {==}, {==}, {==}, {==}, {==})

def from56() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 8n, B.Live{plant(), at56()}))):
  {==}

def from48() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, 8n), B.Live{plant(), at48()}))):
  Last.onward(8n, 8n, B.Live{plant(), at48()}, B.Live{plant(), at56()}, {==}, from56())

def from40() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, 8n)), B.Live{plant(), at40()}))):
  Last.onward(8n, Nat.add(8n, 8n), B.Live{plant(), at40()}, B.Live{plant(), at48()}, {==}, from48())

def from32() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n))), B.Live{plant(), at32()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, 8n)), B.Live{plant(), at32()}, B.Live{plant(), at40()}, {==}, from40())

def from24() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n)))), B.Live{plant(), at24()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n))), B.Live{plant(), at24()}, B.Live{plant(), at32()}, {==}, from32())

def from16() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n))))), B.Live{plant(), at16()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n)))), B.Live{plant(), at16()}, B.Live{plant(), at24()}, {==}, from24())

def from8() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n)))))), B.Live{plant(), at8()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n))))), B.Live{plant(), at8()}, B.Live{plant(), at16()}, {==}, from16())

def from0() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n))))))), B.Live{plant(), at0()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n)))))), B.Live{plant(), at0()}, B.Live{plant(), at8()}, {==}, from8())

def ticks() -> Nat:
  Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n)))))))

# Over variables, so that the kernel doesn't run anything here.
def in_stages(+d: B.Design, +l: B.Luck, +f: B.Design, +x: B.Live, +k: Nat, a: {Last.filled(d) == f : B.Design}, b: {B.init(B.Job{f, M.Nominal{}, l}) == x : B.Live}, h: M.Yes(Last.faulted(C.run(~B.Live, ~B.step, k, x)))) -> M.Yes(Test.spills(d, l, k)):
  %Equal.sym(B.Design, Last.filled(d), f, a) : M.Yes(Last.faulted(C.run(~B.Live, ~B.step, k, B.init(B.Job{_, M.Nominal{}, l}))))
  %Equal.sym(B.Live, B.init(B.Job{f, M.Nominal{}, l}), x, b) : M.Yes(Last.faulted(C.run(~B.Live, ~B.step, k, _)))
  h

def spill_shown() -> M.Yes(Test.spills(spill(), B.no_luck(), ticks())):
  in_stages(spill(), B.no_luck(), full(), B.Live{plant(), at0()}, ticks(), is_full(), begun(), from0())

def spill_fails(+q: R.Request, +two: Test.Needs_two(q), +u: Test.Upto(q, three()), +d: B.Design, +same: {d == spill() : B.Design}, w: Rule.works(q, d, 1n)) -> Empty:
  Test.shown_fails(Test.Spills{B.no_luck(), ticks()}, q, d, three(), two, u, (%Equal.sym(B.Design, d, spill(), same) : M.Yes(Test.spills(_, B.no_luck(), ticks())); spill_shown()), w)

# ---- The marks of parted, written out ----

def two_site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 7n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{6n, 5n}]}, B.Tile{B.Conveyor{}, 4n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 5n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 4n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 5n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 4n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 5n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 6n, 3n, Game.South{}, None{}, None{}, []}], [B.Feed{Some{3n}, Game.South{}, 7n, M.Coal{}, R.Rate{0n, 59n}}, B.Feed{Some{6n}, Game.South{}, 8n, M.Sand{}, R.Rate{0n, 59n}}], [2n], []}

def two_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.North{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.South{}}]}, B.Fixed{}, B.Track{18790482, False{}, Game.South{}, Some{0n}, False{}}, B.Track{18790482, False{}, Game.East{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{9n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{4n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{3n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{6n}, True{}}, B.Sink{}], [B.Feed{Some{3n}, Game.South{}, 7n, M.Coal{}, R.Rate{0n, 59n}}, B.Feed{Some{6n}, Game.South{}, 8n, M.Sand{}, R.Rate{0n, 59n}}]}

def two_start() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 3n, 4n, 5n, 6n, 7n, 8n, 9n], [0n, 0n], 0n, False{}, False{}}

def two_marks() -> +List<H.Mark>:
  [H.Mark{H.Kinds{True{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]

def two_begun() -> {B.init(B.job(parted())) == B.Live{two_plant(), two_start()} : B.Live}:
  Last.begun(parted(), B.no_luck(), two_site(), two_plant(), two_start(), {==}, {==}, {==}, {==}, {==})

def two_fit() -> M.Yes(H.certifies(B.Live{two_plant(), two_start()}, two_marks()) && Nat.is_le(H.makers_in(B.Live{two_plant(), two_start()}, two_marks()), 1n)):
  {==}

def parted_shown() -> M.Yes(Test.unfed(parted(), two_marks())):
  %Equal.sym(B.Live, B.init(B.job(parted())), B.Live{two_plant(), two_start()}, two_begun()) : M.Yes(H.certifies(_, two_marks()) && Nat.is_le(H.makers_in(_, two_marks()), 1n))
  two_fit()

def parted_fails(+q: R.Request, +two: Test.Needs_two(q), +u: Test.Upto(q, three()), +d: B.Design, +same: {d == parted() : B.Design}, w: Rule.works(q, d, 1n)) -> Empty:
  Test.shown_fails(Test.Unfed{two_marks()}, q, d, three(), two, u, (%Equal.sym(B.Design, d, parted(), same) : M.Yes(Test.unfed(_, two_marks())); parted_shown()), w)
