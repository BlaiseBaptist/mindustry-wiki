import Base
import ../../model/Cycle.bend as C
import ../../model/Game.bend as G
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Repeat.bend as Rep
import ../../model/Service.bend as V

# Checked by --verdict: the first silicon of the working print leaves on tick
# 137, and the reversed print never delivers. Running this file compiles main,
# which makes the long runs and exits with an error if any count is off.

# The print of tests/helpers/silicon-print.mjs, with a choice of output belt.
def print4x2(out: G.Rot, links: +List<G.Link>) -> +List<G.Tile>:
  [G.Tile{G.Smelter{}, 1n, 0n, G.East{}, []}, G.Tile{G.Conveyor{}, 0n, 0n, G.East{}, []},
    G.Tile{G.Conveyor{}, 0n, 1n, G.East{}, []}, G.Tile{G.Conveyor{}, 3n, 0n, out, []},
    G.Tile{G.Node{}, 3n, 1n, G.East{}, links}]

# w/2 silicon, 1.5 coal and 3 sand per second.
def ask(w: Nat) -> R.Request:
  R.Request{R.Rate{w, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def good(t: M.Timing) -> M.Job:
  M.Job{G.Layout{4n, 2n, print4x2(G.East{}, [G.Link{1n, 0n}])}, ask(3n), t}

def reversed(t: M.Timing) -> M.Job:
  M.Job{G.Layout{4n, 2n, print4x2(G.West{}, [G.Link{1n, 0n}])}, ask(3n), t}

# The reversed belt hidden behind an intact exit.
def blocked(t: M.Timing) -> M.Job:
  M.Job{G.Layout{5n, 2n, List.append(&2, G.Tile, print4x2(G.West{}, [G.Link{1n, 0n}]),
    [G.Tile{G.Conveyor{}, 4n, 0n, G.East{}, []}])}, ask(3n), t}

def machine() -> M.Machine:
  M.Machine{[M.Oven{True{}, 13421773, 536870912, [M.Into{3n, False{}}]},
    M.Track{18790482, M.Into{0n, False{}}, False{}}, M.Track{18790482, M.Into{0n, False{}}, False{}},
    M.Track{18790482, M.Sink{}, False{}}, M.Fixed{}, M.Track{18790482, M.Wall{}, False{}},
    M.Track{18790482, M.Wall{}, False{}}, M.Fixed{}],
    M.Feed{Some{1n}, R.Rate{3n, 119n}}, M.Feed{Some{2n}, R.Rate{3n, 59n}}}

def built() -> {M.compile(good(M.Float{})) == machine() : M.Machine}:
  {==}

# ---- The working print, tick by tick ----

def ran(n: Nat, t: V.Tally<M.Live>) -> V.Tally<M.Live>:
  V.count(~M.Live, ~M.beat, n, t)

def ran_add(a: Nat, +b: Nat, +t: V.Tally<M.Live>) ->
    {ran(Nat.add(a, b), t) == ran(b, ran(a, t)) : V.Tally<M.Live>}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      ran_add(p, b, V.tock(~M.Live, ~M.beat, t))

# One evaluation of 137 ticks is more than the kernel's fuel, so go in pieces.
# c is a + b, kept apart so that no check compares two whole runs.
def onward(+a: Nat, +b: Nat, -c: Nat, +t: V.Tally<M.Live>, +u: V.Tally<M.Live>, -v: V.Tally<M.Live>,
  sum: {Nat.add(a, b) == c : Nat}, first: {ran(a, t) == u : V.Tally<M.Live>},
  then: {ran(b, u) == v : V.Tally<M.Live>}) -> {ran(c, t) == v : V.Tally<M.Live>}:
  %sum : {ran(_, t) == v : V.Tally<M.Live>}
  Equal.trans(V.Tally<M.Live>, ran(Nat.add(a, b), t), ran(b, ran(a, t)), v, ran_add(a, b, t),
    (%Equal.sym(V.Tally<M.Live>, ran(a, t), u, first) : {ran(b, _) == v : V.Tally<M.Live>}; then))

def at0() -> V.Tally<M.Live>:
  V.fresh(M.Live, M.init(good(M.Float{})))

def at8() -> V.Tally<M.Live>:
  V.Tally{0n, 0n, 0n, M.Live{machine(),
    M.State{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 24n, 24n, 3n, False{}}}}

def at16() -> V.Tally<M.Live>:
  V.Tally{0n, 0n, 0n, M.Live{machine(),
    M.State{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 48n, 48n, 1n, False{}}}}

def at24() -> V.Tally<M.Live>:
  V.Tally{0n, 0n, 1n, M.Live{machine(),
    M.State{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 72n, 12n, 4n, False{}}}}

def at32() -> V.Tally<M.Live>:
  V.Tally{0n, 0n, 1n, M.Live{machine(),
    M.State{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.One{M.Sand{}, 244276256}, 244276256, 0n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 96n, 36n, 2n, False{}}}}

def at40() -> V.Tally<M.Live>:
  V.Tally{0n, 1n, 2n, M.Live{machine(),
    M.State{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 18790482}, 18790482, 0n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 0n, 0n, 0n, False{}}}}

def at48() -> V.Tally<M.Live>:
  V.Tally{0n, 1n, 2n, M.Live{machine(),
    M.State{[M.Smelt{0n, 1n, 0n, 0, 0n}, M.Belt{M.One{M.Coal{}, 169114336}, 169114336, 0n}, M.Belt{M.One{M.Sand{}, 169114336}, 169114336, 0n}, M.Belt{M.Empty{}, 536870912, 48n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 48n}, M.Belt{M.Empty{}, 536870912, 48n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 24n, 24n, 3n, False{}}}}

def at56() -> V.Tally<M.Live>:
  V.Tally{0n, 1n, 2n, M.Live{machine(),
    M.State{[M.Smelt{0n, 1n, 0n, 0, 0n}, M.Belt{M.One{M.Coal{}, 319438208}, 319438208, 0n}, M.Belt{M.One{M.Sand{}, 319438208}, 319438208, 0n}, M.Belt{M.Empty{}, 536870912, 56n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 56n}, M.Belt{M.Empty{}, 536870912, 56n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 48n, 48n, 1n, False{}}}}

def at64() -> V.Tally<M.Live>:
  V.Tally{0n, 1n, 3n, M.Live{machine(),
    M.State{[M.Smelt{0n, 1n, 0n, 0, 0n}, M.Belt{M.One{M.Coal{}, 469762176}, 469762176, 0n}, M.Belt{M.Two{M.Sand{}, 469762176, M.Sand{}, 93952408}, 93952408, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 72n, 12n, 4n, False{}}}}

def at72() -> V.Tally<M.Live>:
  V.Tally{0n, 1n, 3n, M.Live{machine(),
    M.State{[M.Smelt{1n, 2n, 0n, 53687092, 0n}, M.Belt{M.Empty{}, 536870912, 4n}, M.Belt{M.One{M.Sand{}, 244276256}, 244276256, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 96n, 36n, 2n, False{}}}}

def at80() -> V.Tally<M.Live>:
  V.Tally{0n, 2n, 4n, M.Live{machine(),
    M.State{[M.Smelt{1n, 2n, 0n, 161061296, 0n}, M.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 18790482}, 18790482, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 0n, 0n, 0n, False{}}}}

def at88() -> V.Tally<M.Live>:
  V.Tally{0n, 2n, 4n, M.Live{machine(),
    M.State{[M.Smelt{1n, 3n, 0n, 268435488, 0n}, M.Belt{M.One{M.Coal{}, 169114336}, 169114336, 0n}, M.Belt{M.One{M.Sand{}, 169114336}, 169114336, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 24n, 24n, 3n, False{}}}}

def at96() -> V.Tally<M.Live>:
  V.Tally{0n, 2n, 4n, M.Live{machine(),
    M.State{[M.Smelt{1n, 3n, 0n, 375809568, 0n}, M.Belt{M.One{M.Coal{}, 319438208}, 319438208, 0n}, M.Belt{M.One{M.Sand{}, 319438208}, 319438208, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 48n, 48n, 1n, False{}}}}

def at104() -> V.Tally<M.Live>:
  V.Tally{0n, 2n, 5n, M.Live{machine(),
    M.State{[M.Smelt{1n, 3n, 0n, 483183648, 0n}, M.Belt{M.One{M.Coal{}, 469762176}, 469762176, 0n}, M.Belt{M.Two{M.Sand{}, 469762176, M.Sand{}, 93952408}, 93952408, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 72n, 12n, 4n, False{}}}}

def at112() -> V.Tally<M.Live>:
  V.Tally{0n, 2n, 5n, M.Live{machine(),
    M.State{[M.Smelt{1n, 2n, 0n, 53686884, 1n}, M.Belt{M.Empty{}, 536870912, 4n}, M.Belt{M.One{M.Sand{}, 244276256}, 244276256, 0n}, M.Belt{M.One{M.Silicon{}, 75161928}, 75161928, 0n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n, 3n], 96n, 36n, 2n, False{}}}}

def at120() -> V.Tally<M.Live>:
  V.Tally{0n, 3n, 6n, M.Live{machine(),
    M.State{[M.Smelt{1n, 2n, 0n, 161061088, 1n}, M.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 18790482}, 18790482, 0n}, M.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n, 3n], 0n, 0n, 0n, False{}}}}

def at128() -> V.Tally<M.Live>:
  V.Tally{0n, 3n, 6n, M.Live{machine(),
    M.State{[M.Smelt{1n, 3n, 0n, 268435296, 1n}, M.Belt{M.One{M.Coal{}, 169114336}, 169114336, 0n}, M.Belt{M.One{M.Sand{}, 169114336}, 169114336, 0n}, M.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n, 3n], 24n, 24n, 3n, False{}}}}

def at136() -> V.Tally<M.Live>:
  V.Tally{0n, 3n, 6n, M.Live{machine(),
    M.State{[M.Smelt{1n, 3n, 0n, 375809376, 1n}, M.Belt{M.One{M.Coal{}, 319438208}, 319438208, 0n}, M.Belt{M.One{M.Sand{}, 319438208}, 319438208, 0n}, M.Belt{M.One{M.Silicon{}, 526133664}, 526133664, 0n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n, 3n], 48n, 48n, 1n, False{}}}}

def at137() -> V.Tally<M.Live>:
  V.Tally{1n, 3n, 6n, M.Live{machine(),
    M.State{[M.Smelt{1n, 3n, 0n, 389231136, 1n}, M.Belt{M.One{M.Coal{}, 338228704}, 338228704, 0n}, M.Belt{M.One{M.Sand{}, 338228704}, 338228704, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n, 3n], 51n, 51n, 2n, False{}}}}

def reach8() -> {ran(8n, at0()) == at8() : V.Tally<M.Live>}:
  onward(0n, 8n, 8n, at0(), at0(), at8(), {==}, {==}, {==})

def reach16() -> {ran(16n, at0()) == at16() : V.Tally<M.Live>}:
  onward(8n, 8n, 16n, at0(), at8(), at16(), {==}, reach8(), {==})

def reach24() -> {ran(24n, at0()) == at24() : V.Tally<M.Live>}:
  onward(16n, 8n, 24n, at0(), at16(), at24(), {==}, reach16(), {==})

def reach32() -> {ran(32n, at0()) == at32() : V.Tally<M.Live>}:
  onward(24n, 8n, 32n, at0(), at24(), at32(), {==}, reach24(), {==})

def reach40() -> {ran(40n, at0()) == at40() : V.Tally<M.Live>}:
  onward(32n, 8n, 40n, at0(), at32(), at40(), {==}, reach32(), {==})

def reach48() -> {ran(48n, at0()) == at48() : V.Tally<M.Live>}:
  onward(40n, 8n, 48n, at0(), at40(), at48(), {==}, reach40(), {==})

def reach56() -> {ran(56n, at0()) == at56() : V.Tally<M.Live>}:
  onward(48n, 8n, 56n, at0(), at48(), at56(), {==}, reach48(), {==})

def reach64() -> {ran(64n, at0()) == at64() : V.Tally<M.Live>}:
  onward(56n, 8n, 64n, at0(), at56(), at64(), {==}, reach56(), {==})

def reach72() -> {ran(72n, at0()) == at72() : V.Tally<M.Live>}:
  onward(64n, 8n, 72n, at0(), at64(), at72(), {==}, reach64(), {==})

def reach80() -> {ran(80n, at0()) == at80() : V.Tally<M.Live>}:
  onward(72n, 8n, 80n, at0(), at72(), at80(), {==}, reach72(), {==})

def reach88() -> {ran(88n, at0()) == at88() : V.Tally<M.Live>}:
  onward(80n, 8n, 88n, at0(), at80(), at88(), {==}, reach80(), {==})

def reach96() -> {ran(96n, at0()) == at96() : V.Tally<M.Live>}:
  onward(88n, 8n, 96n, at0(), at88(), at96(), {==}, reach88(), {==})

def reach104() -> {ran(104n, at0()) == at104() : V.Tally<M.Live>}:
  onward(96n, 8n, 104n, at0(), at96(), at104(), {==}, reach96(), {==})

def reach112() -> {ran(112n, at0()) == at112() : V.Tally<M.Live>}:
  onward(104n, 8n, 112n, at0(), at104(), at112(), {==}, reach104(), {==})

def reach120() -> {ran(120n, at0()) == at120() : V.Tally<M.Live>}:
  onward(112n, 8n, 120n, at0(), at112(), at120(), {==}, reach112(), {==})

def reach128() -> {ran(128n, at0()) == at128() : V.Tally<M.Live>}:
  onward(120n, 8n, 128n, at0(), at120(), at128(), {==}, reach120(), {==})

def reach136() -> {ran(136n, at0()) == at136() : V.Tally<M.Live>}:
  onward(128n, 8n, 136n, at0(), at128(), at136(), {==}, reach128(), {==})

def reach137() -> {ran(137n, at0()) == at137() : V.Tally<M.Live>}:
  onward(136n, 1n, 137n, at0(), at136(), at137(), {==}, reach136(), {==})

# Nothing in 136 ticks, then one silicon.
def none_yet() -> {V.silicon_of(M.Live, ran(136n, at0())) == 0n : Nat}:
  %Equal.sym(V.Tally<M.Live>, ran(136n, at0()), at136(), reach136()) : {V.silicon_of(M.Live, _) == 0n : Nat}
  {==}

def first_silicon() -> {V.silicon_of(M.Live, ran(137n, at0())) == 1n : Nat}:
  %Equal.sym(V.Tally<M.Live>, ran(137n, at0()), at137(), reach137()) : {V.silicon_of(M.Live, _) == 1n : Nat}
  {==}

# ---- Prints that must fail ----

def accepted() -> {M.trial(M.layout_of(good(M.Float{}))) == True{} : Bool}:
  {==}

def refused() -> {M.faulty(M.init(reversed(M.Float{}))) == True{} : Bool}:
  {==}

# Over every horizon. main also runs its belts with the trial's gate removed.
def reversed_none(n: Nat) ->
    {C.made(~M.Live, ~M.step, ~M.silicon, n, M.init(reversed(M.Float{}))) == 0n : Nat}:
  M.faulted_makes_none(n, M.init(reversed(M.Float{})), refused())

# The trial's gate accepts this one, so only its belts can fail it.
def blocked_accepted() -> {M.trial(M.layout_of(blocked(M.Float{}))) == True{} : Bool}:
  {==}

# Three copies sharing 1.5 coal/s get 0.5 each.
def shared() -> {R.is_eq(M.share(R.Rate{3n, 1n}, 2n), R.Rate{1n, 1n}) == True{} : Bool}:
  {==}

# ---- Power ----

def lone(x: Nat, links: +List<G.Link>) -> +List<G.Tile>:
  [G.Tile{G.Smelter{}, 0n, 0n, G.East{}, []}, G.Tile{G.Node{}, x, 0n, G.East{}, links}]

def lit(+tiles: +List<G.Tile>) -> Bool:
  M.powered(M.grid(tiles, tiles), 0n, 0n)

def touching() -> {lit(lone(2n, [])) == True{} : Bool}:
  {==}

def apart() -> {lit(lone(3n, [])) == False{} : Bool}:
  {==}

def linked() -> {lit(lone(3n, [G.Link{0n, 0n}])) == True{} : Bool}:
  {==}

# The same link twice removes it.
def toggled() -> {lit(lone(3n, [G.Link{0n, 0n}, G.Link{0n, 0n}])) == False{} : Bool}:
  {==}

# The range is 6 tiles from the node's centre to the smelter's edge, exclusive.
def in_reach() -> {lit(lone(7n, [G.Link{0n, 0n}])) == True{} : Bool}:
  {==}

def too_far() -> {lit(lone(8n, [G.Link{0n, 0n}])) == False{} : Bool}:
  {==}

def to_nothing() -> {lit(lone(3n, [G.Link{5n, 5n}])) == False{} : Bool}:
  {==}

# ---- Long runs, compiled ----

def made(n: Nat, x: M.Live) -> Nat:
  V.silicon_of(M.Live, ran(n, V.fresh(M.Live, x)))

def later_made(n: Nat, t: V.Tally<M.Live>) -> Nat:
  match t:
    case V.Tally{a, b, c, x}:
      made(n, x)

# Ignore the trial's opinion of the layout.
def ungated(x: M.Live) -> M.Live:
  match x:
    case M.Live{m, M.State{cells, order, coal, sand, clock, fault}}:
      M.Live{m, M.State{cells, order, coal, sand, clock, False{}}}

def answer(+j: M.Job, +r: R.Request) -> Nat:
  M.ones(V.verdict(M.serves(j, r, 1n), M.decide(j, r, 1n)))

def start_of(-j: M.Job, c: Rep.cycle(~M.Live, ~M.step, M.init(j))) -> Nat:
  (i, p, pos, e) = c
  i

def length_of(-j: M.Job, c: Rep.cycle(~M.Live, ~M.step, M.init(j))) -> Nat:
  (i, p, pos, e) = c
  p

def expect.if(ok: Bool, +name: String, +want: Nat, +got: Nat) -> IO(Unit):
  match ok:
    case True{}:
      IO.print(name ++ ": " ++ Nat.show(got))
    case False{}:
      IO.die(Unit, 1, name ++ ": expected " ++ Nat.show(want) ++ ", got " ++ Nat.show(got))

def expect(+name: String, +want: Nat, +got: Nat) -> IO(Unit):
  expect.if(Nat.is_eq(want, got), name, want, got)

def main() -> IO(Unit):
  do IO<Unit>:
    expect("silicon in the trial's second 300 s", 450n,
      later_made(18000n, ran(18000n, V.fresh(M.Live, M.init(good(M.Float{}))))))
    expect("reversed output, gate removed, 600 s", 0n, made(36000n, ungated(M.init(reversed(M.Float{})))))
    expect("blocked output, 600 s", 0n, made(36000n, M.init(blocked(M.Float{}))))
    expect("nominal timing, first repeated tick", 108n, start_of(good(M.Nominal{}), M.repeat(good(M.Nominal{}))))
    expect("nominal timing, period", 40n, length_of(good(M.Nominal{}), M.repeat(good(M.Nominal{}))))
    expect("nominal timing serves 1.5/s", 1n, answer(good(M.Nominal{}), ask(3n)))
    expect("nominal timing serves 2/s", 0n, answer(good(M.Nominal{}), ask(4n)))
    expect("nominal timing, reversed, serves 1.5/s", 0n, answer(reversed(M.Nominal{}), ask(3n)))
    expect("nominal timing, blocked, serves 1.5/s", 0n, answer(blocked(M.Nominal{}), ask(3n)))
