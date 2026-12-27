import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M
import ./Msch.bend as Msch
import ./Place.bend as P
import ./Rate.bend as R
import ./Runs.bend as Runs
import ./Same.bend as Same
import ./Service.bend as V

# A first blueprint for every request: copies of the 4x2 print of
# tests/model/machine.bend. See REPORT.md for what is proved and what is not.

# The print
# ---------

# Smelter, coal and sand belts on its west side, the exit belt and the node.
def print() -> Game.Layout:
  Game.Layout{4n, 2n, [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []}, Game.Tile{Game.Conveyor{}, 0n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.East{}, []},
    Game.Tile{Game.Node{}, 3n, 1n, Game.East{}, [Game.Link{1n, 0n}]}]}

def print_valid() -> {Msch.valid(print()) == True{} : Bool}:
  {==}

def print_w() -> {P.w(print()) == 4n : Nat}:
  {==}

def print_h() -> {P.h(print()) == 2n : Nat}:
  {==}

def print_items() -> {P.items(print()) == 66n : Nat}:
  {==}

def print_trial() -> {M.trial(print()) == True{} : Bool}:
  {==}

# The canonical feed: one copy, 1.5 coal and 3 sand per second
# ------------------------------------------------------------

def canon_q() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def canon_job() -> M.Job:
  Runs.job(canon_q(), print(), 1n)

def canon() -> M.Machine:
  M.compile(canon_job())

# Ticks 0 to 108, then a loop of 40 ticks that makes one silicon. The states
# were printed by a compiled run; the kernel checks each step of 8 ticks.
def st8() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 24n, 24n, 3n, False{}}}

def st16() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 48n, 48n, 1n, False{}}}

def st24() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 72n, 12n, 4n, False{}}}

def st32() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.One{M.Sand{}, 244276256}, 244276256, 0n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 96n, 36n, 2n, False{}}}

def st40() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 18790482}, 18790482, 0n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 0n, 0n, 0n, False{}}}

def st48() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{0n, 1n, 0n, 0, 0n}, M.Belt{M.One{M.Coal{}, 169114336}, 169114336, 0n}, M.Belt{M.One{M.Sand{}, 169114336}, 169114336, 0n}, M.Belt{M.Empty{}, 536870912, 48n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 48n}, M.Belt{M.Empty{}, 536870912, 48n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 24n, 24n, 3n, False{}}}

def st56() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{0n, 1n, 0n, 0, 0n}, M.Belt{M.One{M.Coal{}, 319438208}, 319438208, 0n}, M.Belt{M.One{M.Sand{}, 319438208}, 319438208, 0n}, M.Belt{M.Empty{}, 536870912, 56n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 56n}, M.Belt{M.Empty{}, 536870912, 56n}, M.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n], 48n, 48n, 1n, False{}}}

def st64() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{0n, 1n, 0n, 0, 0n}, M.Belt{M.One{M.Coal{}, 469762176}, 469762176, 0n}, M.Belt{M.Two{M.Sand{}, 469762176, M.Sand{}, 93952408}, 93952408, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 72n, 12n, 4n, False{}}}

def st72() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{1n, 2n, 0n, 4, 0n}, M.Belt{M.Empty{}, 536870912, 4n}, M.Belt{M.One{M.Sand{}, 244276256}, 244276256, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 96n, 36n, 2n, False{}}}

def st80() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{1n, 2n, 0n, 12, 0n}, M.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 18790482}, 18790482, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 0n, 0n, 0n, False{}}}

def st88() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{1n, 3n, 0n, 20, 0n}, M.Belt{M.One{M.Coal{}, 169114336}, 169114336, 0n}, M.Belt{M.One{M.Sand{}, 169114336}, 169114336, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 24n, 24n, 3n, False{}}}

def st96() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{1n, 3n, 0n, 28, 0n}, M.Belt{M.One{M.Coal{}, 319438208}, 319438208, 0n}, M.Belt{M.One{M.Sand{}, 319438208}, 319438208, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 48n, 48n, 1n, False{}}}

def st104() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{1n, 3n, 0n, 36, 0n}, M.Belt{M.One{M.Coal{}, 469762176}, 469762176, 0n}, M.Belt{M.Two{M.Sand{}, 469762176, M.Sand{}, 93952408}, 93952408, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n], 72n, 12n, 4n, False{}}}

def st108() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{1n, 2n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.One{M.Sand{}, 169114336}, 169114336, 0n}, M.Belt{M.One{M.Silicon{}, 18790482}, 18790482, 0n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n, 3n], 84n, 24n, 3n, False{}}}

def st116() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{1n, 2n, 0n, 8, 1n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.One{M.Sand{}, 319438208}, 319438208, 0n}, M.Belt{M.One{M.Silicon{}, 169114336}, 169114336, 0n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n, 3n], 108n, 48n, 1n, False{}}}

def st124() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{1n, 2n, 0n, 16, 1n}, M.Belt{M.One{M.Coal{}, 93952408}, 93952408, 0n}, M.Belt{M.Two{M.Sand{}, 469762176, M.Sand{}, 93952408}, 93952408, 0n}, M.Belt{M.One{M.Silicon{}, 319438208}, 319438208, 0n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n, 3n], 12n, 12n, 4n, False{}}}

def st132() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{1n, 3n, 0n, 24, 1n}, M.Belt{M.One{M.Coal{}, 244276256}, 244276256, 0n}, M.Belt{M.One{M.Sand{}, 244276256}, 244276256, 0n}, M.Belt{M.One{M.Silicon{}, 469762176}, 469762176, 0n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n, 3n], 36n, 36n, 2n, False{}}}

def st140() -> M.Live:
  M.Live{canon(), M.State{[M.Smelt{1n, 3n, 0n, 32, 1n}, M.Belt{M.One{M.Coal{}, 394600192}, 394600192, 0n}, M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 18790482}, 18790482, 0n}, M.Belt{M.Empty{}, 536870912, 4n}, M.Still{}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Still{}], [0n, 1n, 2n, 7n, 3n], 60n, 0n, 0n, False{}}}

def go8() -> {C.run(~M.Live, ~M.step, 8n, M.init(canon_job())) == st8() : M.Live}:
  {==}

def go16() -> {C.run(~M.Live, ~M.step, 8n, st8()) == st16() : M.Live}:
  {==}

def go24() -> {C.run(~M.Live, ~M.step, 8n, st16()) == st24() : M.Live}:
  {==}

def go32() -> {C.run(~M.Live, ~M.step, 8n, st24()) == st32() : M.Live}:
  {==}

def go40() -> {C.run(~M.Live, ~M.step, 8n, st32()) == st40() : M.Live}:
  {==}

def go48() -> {C.run(~M.Live, ~M.step, 8n, st40()) == st48() : M.Live}:
  {==}

def go56() -> {C.run(~M.Live, ~M.step, 8n, st48()) == st56() : M.Live}:
  {==}

def go64() -> {C.run(~M.Live, ~M.step, 8n, st56()) == st64() : M.Live}:
  {==}

def go72() -> {C.run(~M.Live, ~M.step, 8n, st64()) == st72() : M.Live}:
  {==}

def go80() -> {C.run(~M.Live, ~M.step, 8n, st72()) == st80() : M.Live}:
  {==}

def go88() -> {C.run(~M.Live, ~M.step, 8n, st80()) == st88() : M.Live}:
  {==}

def go96() -> {C.run(~M.Live, ~M.step, 8n, st88()) == st96() : M.Live}:
  {==}

def go104() -> {C.run(~M.Live, ~M.step, 8n, st96()) == st104() : M.Live}:
  {==}

def go108() -> {C.run(~M.Live, ~M.step, 4n, st104()) == st108() : M.Live}:
  {==}

def go116() -> {C.run(~M.Live, ~M.step, 8n, st108()) == st116() : M.Live}:
  {==}

def go124() -> {C.run(~M.Live, ~M.step, 8n, st116()) == st124() : M.Live}:
  {==}

def go132() -> {C.run(~M.Live, ~M.step, 8n, st124()) == st132() : M.Live}:
  {==}

def go140() -> {C.run(~M.Live, ~M.step, 8n, st132()) == st140() : M.Live}:
  {==}

def go148() -> {C.run(~M.Live, ~M.step, 8n, st140()) == st108() : M.Live}:
  {==}

def mk108() -> {C.made(~M.Live, ~M.step, ~M.silicon, 8n, st108()) == 0n : Nat}:
  {==}

def mk116() -> {C.made(~M.Live, ~M.step, ~M.silicon, 8n, st116()) == 0n : Nat}:
  {==}

def mk124() -> {C.made(~M.Live, ~M.step, ~M.silicon, 8n, st124()) == 0n : Nat}:
  {==}

def mk132() -> {C.made(~M.Live, ~M.step, ~M.silicon, 8n, st132()) == 1n : Nat}:
  {==}

def mk140() -> {C.made(~M.Live, ~M.step, ~M.silicon, 8n, st140()) == 0n : Nat}:
  {==}

def chain(a: Nat, -b: Nat, -c: Nat, +s: M.Live, -u: M.Live, -v: M.Live, sum: {Nat.add(a, b) == c : Nat},
  x: {C.run(~M.Live, ~M.step, a, s) == u : M.Live}, y: {C.run(~M.Live, ~M.step, b, u) == v : M.Live}) ->
    {C.run(~M.Live, ~M.step, c, s) == v : M.Live}:
  %sum : {C.run(~M.Live, ~M.step, _, s) == v : M.Live}
  Equal.trans(M.Live, C.run(~M.Live, ~M.step, Nat.add(a, b), s), C.run(~M.Live, ~M.step, b, C.run(~M.Live, ~M.step, a, s)), v,
    C.run_add(~M.Live, ~M.step, a, b, s),
    (%Equal.sym(M.Live, C.run(~M.Live, ~M.step, a, s), u, x) : {C.run(~M.Live, ~M.step, b, _) == v : M.Live}; y))

def mchain(a: Nat, -b: Nat, -c: Nat, +s: M.Live, -u: M.Live, -ma: Nat, -mb: Nat, sum: {Nat.add(a, b) == c : Nat},
  x: {C.run(~M.Live, ~M.step, a, s) == u : M.Live}, ya: {C.made(~M.Live, ~M.step, ~M.silicon, a, s) == ma : Nat},
  yb: {C.made(~M.Live, ~M.step, ~M.silicon, b, u) == mb : Nat}) ->
    {C.made(~M.Live, ~M.step, ~M.silicon, c, s) == Nat.add(ma, mb) : Nat}:
  %sum : {C.made(~M.Live, ~M.step, ~M.silicon, _, s) == Nat.add(ma, mb) : Nat}
  %Equal.sym(Nat, C.made(~M.Live, ~M.step, ~M.silicon, Nat.add(a, b), s),
    Nat.add(C.made(~M.Live, ~M.step, ~M.silicon, a, s), C.made(~M.Live, ~M.step, ~M.silicon, b, C.run(~M.Live, ~M.step, a, s))),
    C.made_add(~M.Live, ~M.step, ~M.silicon, a, b, s)) : {_ == Nat.add(ma, mb) : Nat}
  %Equal.sym(M.Live, C.run(~M.Live, ~M.step, a, s), u, x) :
    {Nat.add(C.made(~M.Live, ~M.step, ~M.silicon, a, s), C.made(~M.Live, ~M.step, ~M.silicon, b, _)) == Nat.add(ma, mb) : Nat}
  %Equal.sym(Nat, C.made(~M.Live, ~M.step, ~M.silicon, a, s), ma, ya) :
    {Nat.add(_, C.made(~M.Live, ~M.step, ~M.silicon, b, u)) == Nat.add(ma, mb) : Nat}
  %Equal.sym(Nat, C.made(~M.Live, ~M.step, ~M.silicon, b, u), mb, yb) : {Nat.add(ma, _) == Nat.add(ma, mb) : Nat}
  {==}

def reach8() -> {C.run(~M.Live, ~M.step, 8n, M.init(canon_job())) == st8() : M.Live}:
  go8()

def reach16() -> {C.run(~M.Live, ~M.step, 16n, M.init(canon_job())) == st16() : M.Live}:
  chain(8n, 8n, 16n, M.init(canon_job()), st8(), st16(), {==}, reach8(), go16())

def reach24() -> {C.run(~M.Live, ~M.step, 24n, M.init(canon_job())) == st24() : M.Live}:
  chain(16n, 8n, 24n, M.init(canon_job()), st16(), st24(), {==}, reach16(), go24())

def reach32() -> {C.run(~M.Live, ~M.step, 32n, M.init(canon_job())) == st32() : M.Live}:
  chain(24n, 8n, 32n, M.init(canon_job()), st24(), st32(), {==}, reach24(), go32())

def reach40() -> {C.run(~M.Live, ~M.step, 40n, M.init(canon_job())) == st40() : M.Live}:
  chain(32n, 8n, 40n, M.init(canon_job()), st32(), st40(), {==}, reach32(), go40())

def reach48() -> {C.run(~M.Live, ~M.step, 48n, M.init(canon_job())) == st48() : M.Live}:
  chain(40n, 8n, 48n, M.init(canon_job()), st40(), st48(), {==}, reach40(), go48())

def reach56() -> {C.run(~M.Live, ~M.step, 56n, M.init(canon_job())) == st56() : M.Live}:
  chain(48n, 8n, 56n, M.init(canon_job()), st48(), st56(), {==}, reach48(), go56())

def reach64() -> {C.run(~M.Live, ~M.step, 64n, M.init(canon_job())) == st64() : M.Live}:
  chain(56n, 8n, 64n, M.init(canon_job()), st56(), st64(), {==}, reach56(), go64())

def reach72() -> {C.run(~M.Live, ~M.step, 72n, M.init(canon_job())) == st72() : M.Live}:
  chain(64n, 8n, 72n, M.init(canon_job()), st64(), st72(), {==}, reach64(), go72())

def reach80() -> {C.run(~M.Live, ~M.step, 80n, M.init(canon_job())) == st80() : M.Live}:
  chain(72n, 8n, 80n, M.init(canon_job()), st72(), st80(), {==}, reach72(), go80())

def reach88() -> {C.run(~M.Live, ~M.step, 88n, M.init(canon_job())) == st88() : M.Live}:
  chain(80n, 8n, 88n, M.init(canon_job()), st80(), st88(), {==}, reach80(), go88())

def reach96() -> {C.run(~M.Live, ~M.step, 96n, M.init(canon_job())) == st96() : M.Live}:
  chain(88n, 8n, 96n, M.init(canon_job()), st88(), st96(), {==}, reach88(), go96())

def reach104() -> {C.run(~M.Live, ~M.step, 104n, M.init(canon_job())) == st104() : M.Live}:
  chain(96n, 8n, 104n, M.init(canon_job()), st96(), st104(), {==}, reach96(), go104())

def reach108() -> {C.run(~M.Live, ~M.step, 108n, M.init(canon_job())) == st108() : M.Live}:
  chain(104n, 4n, 108n, M.init(canon_job()), st104(), st108(), {==}, reach104(), go108())

def reach() -> {C.run(~M.Live, ~M.step, 108n, M.init(canon_job())) == st108() : M.Live}:
  reach108()

def loop8() -> {C.run(~M.Live, ~M.step, 8n, st108()) == st116() : M.Live}:
  go116()

def loop16() -> {C.run(~M.Live, ~M.step, 16n, st108()) == st124() : M.Live}:
  chain(8n, 8n, 16n, st108(), st116(), st124(), {==}, loop8(), go124())

def loop24() -> {C.run(~M.Live, ~M.step, 24n, st108()) == st132() : M.Live}:
  chain(16n, 8n, 24n, st108(), st124(), st132(), {==}, loop16(), go132())

def loop32() -> {C.run(~M.Live, ~M.step, 32n, st108()) == st140() : M.Live}:
  chain(24n, 8n, 32n, st108(), st132(), st140(), {==}, loop24(), go140())

def loop() -> {C.run(~M.Live, ~M.step, 40n, st108()) == st108() : M.Live}:
  chain(32n, 8n, 40n, st108(), st140(), st108(), {==}, loop32(), go148())

def loop_made() -> {C.made(~M.Live, ~M.step, ~M.silicon, 40n, st108()) == 1n : Nat}:
  mchain(8n, 32n, 40n, st108(), st116(), 0n, 1n, {==}, go116(), mk108(),
   mchain(8n, 24n, 32n, st116(), st124(), 0n, 1n, {==}, go124(), mk116(),
    mchain(8n, 16n, 24n, st124(), st132(), 0n, 1n, {==}, go132(), mk124(),
     mchain(8n, 8n, 16n, st132(), st140(), 1n, 0n, {==}, go140(), mk132(), mk140()))))

def seen() -> {C.run(~M.Live, ~M.step, 108n, M.init(canon_job())) ==
    C.run(~M.Live, ~M.step, Nat.add(108n, 40n), M.init(canon_job())) : M.Live}:
  Equal.trans(M.Live, C.run(~M.Live, ~M.step, 108n, M.init(canon_job())), st108(),
    C.run(~M.Live, ~M.step, Nat.add(108n, 40n), M.init(canon_job())), reach(),
    Equal.sym(M.Live, C.run(~M.Live, ~M.step, Nat.add(108n, 40n), M.init(canon_job())), st108(),
      chain(108n, 40n, Nat.add(108n, 40n), M.init(canon_job()), st108(), st108(), {==}, reach(), loop())))

# One copy on the canonical feed makes a silicon every 40 ticks, for ever.
def canon_rate() -> C.sustained(~M.Live, ~M.step, ~M.silicon, 1n, 40n, M.init(canon_job())):
  C.keeps_rate(~M.Live, ~M.step, ~M.silicon, 1n, 40n, 108n, 40n, M.init(canon_job()), Unit{}, seen(),
    (%Equal.sym(M.Live, C.run(~M.Live, ~M.step, 108n, M.init(canon_job())), st108(), reach()) :
       I.covers(Nat.mul(1n, 40n), Nat.mul(40n, C.made(~M.Live, ~M.step, ~M.silicon, 40n, _)))
     %Equal.sym(Nat, C.made(~M.Live, ~M.step, ~M.silicon, 40n, st108()), 1n, loop_made()) :
       I.covers(Nat.mul(1n, 40n), Nat.mul(40n, _))
     C.le_refl(40n)))
