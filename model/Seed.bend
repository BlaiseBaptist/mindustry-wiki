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

# Scaling the feed counters
# -------------------------
#
# A feed of rate num/den keeps its backlog in units of 1/den. Multiplying num,
# den and the backlog by the same k >= 1 changes no decision of the tick, so
# the two machines make the same silicon at every tick. This carries the
# canonical cycle to every request whose copies get the same feed per tick.

def cmp_add(k: Nat, +x: Nat, +y: Nat) -> {Nat.cmp(Nat.add(k, x), Nat.add(k, y)) == Nat.cmp(x, y) : Cmp}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      cmp_add(p, x, y)

def cmp_mul(a: Nat, b: Nat, +j: Nat) -> {Nat.cmp(Nat.mul(a, 1n+j), Nat.mul(b, 1n+j)) == Nat.cmp(a, b) : Cmp}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      {==}
    case 1n+p 0n:
      {==}
    case 1n++p 1n++q:
      Equal.trans(Cmp, Nat.cmp(Nat.add(j, Nat.mul(p, 1n+j)), Nat.add(j, Nat.mul(q, 1n+j))),
        Nat.cmp(Nat.mul(p, 1n+j), Nat.mul(q, 1n+j)), Nat.cmp(p, q),
        cmp_add(j, Nat.mul(p, 1n+j), Nat.mul(q, 1n+j)), cmp_mul(p, q, j))

def le_mul(+a: Nat, +b: Nat, +j: Nat) -> {Nat.is_le(Nat.mul(a, 1n+j), Nat.mul(b, 1n+j)) == Nat.is_le(a, b) : Bool}:
  Equal.cong(Cmp, Bool, c => Cmp.is_le(c), Nat.cmp(Nat.mul(a, 1n+j), Nat.mul(b, 1n+j)), Nat.cmp(a, b), cmp_mul(a, b, j))

def sub_add(k: Nat, +x: Nat, +y: Nat) -> {Nat.sub(Nat.add(k, x), Nat.add(k, y)) == Nat.sub(x, y) : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      sub_add(p, x, y)

def sub_mul(a: Nat, b: Nat, +j: Nat) -> {Nat.sub(Nat.mul(a, 1n+j), Nat.mul(b, 1n+j)) == Nat.mul(Nat.sub(a, b), 1n+j) : Nat}:
  match a b:
    case 0n b:
      {==}
    case 1n+p 0n:
      {==}
    case 1n++p 1n++q:
      Equal.trans(Nat, Nat.sub(Nat.add(j, Nat.mul(p, 1n+j)), Nat.add(j, Nat.mul(q, 1n+j))),
        Nat.sub(Nat.mul(p, 1n+j), Nat.mul(q, 1n+j)), Nat.mul(Nat.sub(p, q), 1n+j),
        sub_add(j, Nat.mul(p, 1n+j), Nat.mul(q, 1n+j)), sub_mul(p, q, j))

def min_add(k: Nat, +x: Nat, +y: Nat) -> {Nat.min(Nat.add(k, x), Nat.add(k, y)) == Nat.add(k, Nat.min(x, y)) : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      A.succ_cong(Nat.min(Nat.add(p, x), Nat.add(p, y)), Nat.add(p, Nat.min(x, y)), min_add(p, x, y))

def min_mul(a: Nat, b: Nat, +j: Nat) -> {Nat.min(Nat.mul(a, 1n+j), Nat.mul(b, 1n+j)) == Nat.mul(Nat.min(a, b), 1n+j) : Nat}:
  match a b:
    case 0n b:
      {==}
    case 1n+p 0n:
      {==}
    case 1n++p 1n++q:
      A.succ_cong(Nat.min(Nat.add(j, Nat.mul(p, 1n+j)), Nat.add(j, Nat.mul(q, 1n+j))),
        Nat.add(j, Nat.mul(Nat.min(p, q), 1n+j)),
        Equal.trans(Nat, Nat.min(Nat.add(j, Nat.mul(p, 1n+j)), Nat.add(j, Nat.mul(q, 1n+j))),
          Nat.add(j, Nat.min(Nat.mul(p, 1n+j), Nat.mul(q, 1n+j))), Nat.add(j, Nat.mul(Nat.min(p, q), 1n+j)),
          min_add(j, Nat.mul(p, 1n+j), Nat.mul(q, 1n+j)),
          Equal.cong(Nat, Nat, x => Nat.add(j, x), Nat.min(Nat.mul(p, 1n+j), Nat.mul(q, 1n+j)),
            Nat.mul(Nat.min(p, q), 1n+j), min_mul(p, q, j))))

def sfill(+k: Nat, f: M.Fill) -> M.Fill:
  match f:
    case M.Fill{l, c, w}:
      M.Fill{Nat.mul(l, k), c, w}

def fed_scale(m: Maybe<&2, M.Work>, +l: Nat, +u: Nat, c: Nat, w: M.Work, +j: Nat) ->
    {M.fed(m, Nat.mul(l, 1n+j), Nat.mul(u, 1n+j), c, w) == sfill(1n+j, M.fed(m, l, u, c, w)) : M.Fill}:
  match m:
    case Some{v}:
      Equal.cong(Nat, M.Fill, x => M.Fill{x, 1n+c, v}, Nat.sub(Nat.mul(l, 1n+j), Nat.mul(u, 1n+j)),
        Nat.mul(Nat.sub(l, u), 1n+j), sub_mul(l, u, j))
    case None{}:
      {==}

def go_scale(n: Nat, +port: Nat, +u: Nat, +item: M.Item, f: M.Fill, +j: Nat) ->
    {M.fill.go(n, port, Nat.mul(u, 1n+j), item, sfill(1n+j, f)) == sfill(1n+j, M.fill.go(n, port, u, item, f)) : M.Fill}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match f:
        case M.Fill{+l, +c, +w}:
          %Equal.sym(Bool, Nat.is_le(Nat.mul(u, 1n+j), Nat.mul(l, 1n+j)), Nat.is_le(u, l), le_mul(u, l, j)) :
            {M.fill.go(p, port, Nat.mul(u, 1n+j), item, M.fed(M.exits(_, M.Into{port, False{}}, item, w),
              Nat.mul(l, 1n+j), Nat.mul(u, 1n+j), c, w)) ==
             sfill(1n+j, M.fill.go(p, port, u, item, M.fed(M.exits(Nat.is_le(u, l), M.Into{port, False{}}, item, w),
              l, u, c, w))) : M.Fill}
          %Equal.sym(M.Fill, M.fed(M.exits(Nat.is_le(u, l), M.Into{port, False{}}, item, w), Nat.mul(l, 1n+j), Nat.mul(u, 1n+j), c, w),
            sfill(1n+j, M.fed(M.exits(Nat.is_le(u, l), M.Into{port, False{}}, item, w), l, u, c, w)),
            fed_scale(M.exits(Nat.is_le(u, l), M.Into{port, False{}}, item, w), l, u, c, w, j)) :
            {M.fill.go(p, port, Nat.mul(u, 1n+j), item, _) ==
             sfill(1n+j, M.fill.go(p, port, u, item, M.fed(M.exits(Nat.is_le(u, l), M.Into{port, False{}}, item, w),
              l, u, c, w))) : M.Fill}
          go_scale(p, port, u, item, M.fed(M.exits(Nat.is_le(u, l), M.Into{port, False{}}, item, w), l, u, c, w), j)

def capped_scale(+u: Nat, f: M.Fill, +j: Nat) ->
    {M.capped(Nat.mul(u, 1n+j), sfill(1n+j, f)) == sfill(1n+j, M.capped(u, f)) : M.Fill}:
  match f:
    case M.Fill{+l, c, w}:
      %Equal.sym(Nat, Nat.mul(5n, Nat.mul(u, 1n+j)), Nat.mul(Nat.mul(5n, u), 1n+j),
        Equal.sym(Nat, Nat.mul(Nat.mul(5n, u), 1n+j), Nat.mul(5n, Nat.mul(u, 1n+j)), A.mul_assoc(5n, u, 1n+j))) :
        {M.Fill{Nat.min(Nat.mul(l, 1n+j), _), c, w} == M.Fill{Nat.mul(Nat.min(l, Nat.mul(5n, u)), 1n+j), c, w} : M.Fill}
      Equal.cong(Nat, M.Fill, x => M.Fill{x, c, w}, Nat.min(Nat.mul(l, 1n+j), Nat.mul(Nat.mul(5n, u), 1n+j)),
        Nat.mul(Nat.min(l, Nat.mul(5n, u)), 1n+j), min_mul(l, Nat.mul(5n, u), j))

# The feed's rate is num/(1 + pred); the scaled one is num2/(1 + pred2).
def fill_scale(+port: Nat, +num: Nat, +pred: Nat, -num2: Nat, -pred2: Nat, +j: Nat,
  e1: {num2 == Nat.mul(num, 1n+j) : Nat}, e2: {1n+pred2 == Nat.mul(1n+pred, 1n+j) : Nat},
  +item: M.Item, +level: Nat, +w: M.Work) ->
    {M.fill(M.Feed{Some{port}, R.Rate{num2, pred2}}, item, Nat.mul(level, 1n+j), w) ==
     sfill(1n+j, M.fill(M.Feed{Some{port}, R.Rate{num, pred}}, item, level, w)) : M.Fill}:
  %Equal.sym(Nat, 1n+pred2, Nat.mul(1n+pred, 1n+j), e2) :
    {M.capped(_, M.fill.go(3n, port, _, item, M.Fill{Nat.add(num2, Nat.mul(level, 1n+j)), 0n, w})) ==
     sfill(1n+j, M.capped(1n+pred, M.fill.go(3n, port, 1n+pred, item, M.Fill{Nat.add(num, level), 0n, w}))) : M.Fill}
  %Equal.sym(Nat, num2, Nat.mul(num, 1n+j), e1) :
    {M.capped(Nat.mul(1n+pred, 1n+j), M.fill.go(3n, port, Nat.mul(1n+pred, 1n+j), item,
       M.Fill{Nat.add(_, Nat.mul(level, 1n+j)), 0n, w})) ==
     sfill(1n+j, M.capped(1n+pred, M.fill.go(3n, port, 1n+pred, item, M.Fill{Nat.add(num, level), 0n, w}))) : M.Fill}
  %A.add_mul(num, level, 1n+j) :
    {M.capped(Nat.mul(1n+pred, 1n+j), M.fill.go(3n, port, Nat.mul(1n+pred, 1n+j), item, M.Fill{_, 0n, w})) ==
     sfill(1n+j, M.capped(1n+pred, M.fill.go(3n, port, 1n+pred, item, M.Fill{Nat.add(num, level), 0n, w}))) : M.Fill}
  %Equal.sym(M.Fill, M.fill.go(3n, port, Nat.mul(1n+pred, 1n+j), item, sfill(1n+j, M.Fill{Nat.add(num, level), 0n, w})),
    sfill(1n+j, M.fill.go(3n, port, 1n+pred, item, M.Fill{Nat.add(num, level), 0n, w})),
    go_scale(3n, port, 1n+pred, item, M.Fill{Nat.add(num, level), 0n, w}, j)) :
    {M.capped(Nat.mul(1n+pred, 1n+j), _) ==
     sfill(1n+j, M.capped(1n+pred, M.fill.go(3n, port, 1n+pred, item, M.Fill{Nat.add(num, level), 0n, w}))) : M.Fill}
  capped_scale(1n+pred, M.fill.go(3n, port, 1n+pred, item, M.Fill{Nat.add(num, level), 0n, w}), j)

def lstate(+kc: Nat, +ks: Nat, s: M.State) -> M.State:
  match s:
    case M.State{cells, order, c, sd, clock, f}:
      M.State{cells, order, Nat.mul(c, kc), Nat.mul(sd, ks), clock, f}

def lafter(+kc: Nat, +ks: Nat, r: M.After) -> M.After:
  match r:
    case M.After{s, rep}:
      M.After{lstate(kc, ks, s), rep}

def close_scale(+parts: +List<M.Part>, +pc: Nat, +ps: Nat, -rc: R.Rate, -rs: R.Rate, -rc2: R.Rate, -rs2: R.Rate,
  w: M.Work, +c: Nat, +ci: Nat, +sd: Nat, +si: Nat, +clock: Nat, +fault: Bool, +kc: Nat, +ks: Nat) ->
    {M.close(M.Machine{parts, M.Feed{Some{pc}, rc2}, M.Feed{Some{ps}, rs2}}, w, Nat.mul(c, kc), ci, Nat.mul(sd, ks), si, clock, fault) ==
     lafter(kc, ks, M.close(M.Machine{parts, M.Feed{Some{pc}, rc}, M.Feed{Some{ps}, rs}}, w, c, ci, sd, si, clock, fault)) : M.After}:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def with_sand_scale(+parts: +List<M.Part>, +pc: Nat, +ps: Nat, -rc: R.Rate, -rs: R.Rate, -rc2: R.Rate, -rs2: R.Rate,
  g: M.Fill, +c: Nat, +ci: Nat, +clock: Nat, +fault: Bool, +kc: Nat, +ks: Nat) ->
    {M.with_sand(M.Machine{parts, M.Feed{Some{pc}, rc2}, M.Feed{Some{ps}, rs2}}, sfill(ks, g), Nat.mul(c, kc), ci, clock, fault) ==
     lafter(kc, ks, M.with_sand(M.Machine{parts, M.Feed{Some{pc}, rc}, M.Feed{Some{ps}, rs}}, g, c, ci, clock, fault)) : M.After}:
  match g:
    case M.Fill{sl, sc, w}:
      close_scale(parts, pc, ps, rc, rs, rc2, rs2,
        M.run(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w), c, ci, sl, sc, clock, fault, kc, ks)

def with_coal_scale(+parts: +List<M.Part>, +pc: Nat, +ps: Nat, -rc: R.Rate, +sn: Nat, +sp: Nat, -rc2: R.Rate,
  -sn2: Nat, -sp2: Nat, +js: Nat, +es1: {sn2 == Nat.mul(sn, 1n+js) : Nat}, +es2: {1n+sp2 == Nat.mul(1n+sp, 1n+js) : Nat},
  f: M.Fill, +sd: Nat, +clock: Nat, +fault: Bool, +kc: Nat) ->
    {M.with_coal(M.Machine{parts, M.Feed{Some{pc}, rc2}, M.Feed{Some{ps}, R.Rate{sn2, sp2}}}, sfill(kc, f),
       Nat.mul(sd, 1n+js), clock, fault) ==
     lafter(kc, 1n+js, M.with_coal(M.Machine{parts, M.Feed{Some{pc}, rc}, M.Feed{Some{ps}, R.Rate{sn, sp}}}, f, sd, clock, fault)) : M.After}:
  match f:
    case M.Fill{l, cc, +w}:
      %Equal.sym(M.Fill, M.fill(M.Feed{Some{ps}, R.Rate{sn2, sp2}}, M.Sand{}, Nat.mul(sd, 1n+js), w),
        sfill(1n+js, M.fill(M.Feed{Some{ps}, R.Rate{sn, sp}}, M.Sand{}, sd, w)),
        fill_scale(ps, sn, sp, sn2, sp2, js, es1, es2, M.Sand{}, sd, w)) :
        {M.with_sand(M.Machine{parts, M.Feed{Some{pc}, rc2}, M.Feed{Some{ps}, R.Rate{sn2, sp2}}}, _, Nat.mul(l, kc), cc, clock, fault) ==
         lafter(kc, 1n+js, M.with_sand(M.Machine{parts, M.Feed{Some{pc}, rc}, M.Feed{Some{ps}, R.Rate{sn, sp}}},
           M.fill(M.Feed{Some{ps}, R.Rate{sn, sp}}, M.Sand{}, sd, w), l, cc, clock, fault)) : M.After}
      with_sand_scale(parts, pc, ps, rc, R.Rate{sn, sp}, rc2, R.Rate{sn2, sp2},
        M.fill(M.Feed{Some{ps}, R.Rate{sn, sp}}, M.Sand{}, sd, w), l, cc, clock, fault, kc, 1n+js)

# All the numbers of a scaled pair of machines.
type Scale is Data:
  Scale{parts: +List<M.Part>, pc: Nat, ps: Nat, cn: Nat, cp: Nat, sn: Nat, sp: Nat,
    cn2: Nat, cp2: Nat, sn2: Nat, sp2: Nat, jc: Nat, js: Nat}

def m1(x: Scale) -> M.Machine:
  match x:
    case Scale{parts, pc, ps, cn, cp, sn, sp, cn2, cp2, sn2, sp2, jc, js}:
      M.Machine{parts, M.Feed{Some{pc}, R.Rate{cn, cp}}, M.Feed{Some{ps}, R.Rate{sn, sp}}}

def m2(x: Scale) -> M.Machine:
  match x:
    case Scale{parts, pc, ps, cn, cp, sn, sp, cn2, cp2, sn2, sp2, jc, js}:
      M.Machine{parts, M.Feed{Some{pc}, R.Rate{cn2, cp2}}, M.Feed{Some{ps}, R.Rate{sn2, sp2}}}

def kc(x: Scale) -> Nat:
  match x:
    case Scale{parts, pc, ps, cn, cp, sn, sp, cn2, cp2, sn2, sp2, jc, js}:
      1n+jc

def ks(x: Scale) -> Nat:
  match x:
    case Scale{parts, pc, ps, cn, cp, sn, sp, cn2, cp2, sn2, sp2, jc, js}:
      1n+js

def Scaled(x: Scale) -> Type:
  match x:
    case Scale{parts, pc, ps, cn, cp, sn, sp, cn2, cp2, sn2, sp2, jc, js}:
      {cn2 == Nat.mul(cn, 1n+jc) : Nat} & {1n+cp2 == Nat.mul(1n+cp, 1n+jc) : Nat} &
      ({sn2 == Nat.mul(sn, 1n+js) : Nat} & {1n+sp2 == Nat.mul(1n+sp, 1n+js) : Nat})

def tick_scale(x: Scale, ok: Scaled(x), s: M.State) ->
    {M.tick(m2(x), lstate(kc(x), ks(x), s)) == lafter(kc(x), ks(x), M.tick(m1(x), s)) : M.After}:
  match x:
    case Scale{+parts, +pc, +ps, +cn, +cp, +sn, +sp, cn2, cp2, sn2, sp2, +jc, +js}:
      (ec1, ec2, (es1, es2)) = ok
      match s:
        case M.State{+cells, +order, +c, +sd, +clock, +fault}:
          %Equal.sym(M.Fill, M.fill(M.Feed{Some{pc}, R.Rate{cn2, cp2}}, M.Coal{}, Nat.mul(c, 1n+jc),
              M.Work{cells, Nil{}, order, 0n, False{}, False{}}),
            sfill(1n+jc, M.fill(M.Feed{Some{pc}, R.Rate{cn, cp}}, M.Coal{}, c, M.Work{cells, Nil{}, order, 0n, False{}, False{}})),
            fill_scale(pc, cn, cp, cn2, cp2, jc, ec1, ec2, M.Coal{}, c, M.Work{cells, Nil{}, order, 0n, False{}, False{}})) :
            {M.with_coal(M.Machine{parts, M.Feed{Some{pc}, R.Rate{cn2, cp2}}, M.Feed{Some{ps}, R.Rate{sn2, sp2}}}, _,
               Nat.mul(sd, 1n+js), M.later(clock), fault) ==
             lafter(1n+jc, 1n+js, M.tick(M.Machine{parts, M.Feed{Some{pc}, R.Rate{cn, cp}}, M.Feed{Some{ps}, R.Rate{sn, sp}}},
               M.State{cells, order, c, sd, clock, fault})) : M.After}
          with_coal_scale(parts, pc, ps, R.Rate{cn, cp}, sn, sp, R.Rate{cn2, cp2}, sn2, sp2, js, es1, es2,
            M.fill(M.Feed{Some{pc}, R.Rate{cn, cp}}, M.Coal{}, c, M.Work{cells, Nil{}, order, 0n, False{}, False{}}),
            sd, M.later(clock), fault, 1n+jc)

def report_lift(+a: Nat, +b: Nat, r: M.After) -> {M.report_of(lafter(a, b, r)) == M.report_of(r) : M.Report}:
  match r:
    case M.After{s, rep}:
      {==}

# The scaled machine makes what the first one makes, over every horizon.
def made_after(t: Nat, r: M.After, +parts: +List<M.Part>, +pc: Nat, +ps: Nat, +cn: Nat, +cp: Nat, +sn: Nat, +sp: Nat,
  +cn2: Nat, +cp2: Nat, +sn2: Nat, +sp2: Nat, +jc: Nat, +js: Nat,
  +ec1: {cn2 == Nat.mul(cn, 1n+jc) : Nat}, +ec2: {1n+cp2 == Nat.mul(1n+cp, 1n+jc) : Nat},
  +es1: {sn2 == Nat.mul(sn, 1n+js) : Nat}, +es2: {1n+sp2 == Nat.mul(1n+sp, 1n+js) : Nat}) ->
    {C.made(~M.Live, ~M.step, ~M.silicon, t,
       M.after(m2(Scale{parts, pc, ps, cn, cp, sn, sp, cn2, cp2, sn2, sp2, jc, js}), lafter(1n+jc, 1n+js, r))) ==
     C.made(~M.Live, ~M.step, ~M.silicon, t, M.after(m1(Scale{parts, pc, ps, cn, cp, sn, sp, cn2, cp2, sn2, sp2, jc, js}), r)) : Nat}:
  match t:
    case 0n:
      {==}
    case 1n+p:
      match r:
        case M.After{+s, rep}:
          +x = {Scale{parts, pc, ps, cn, cp, sn, sp, cn2, cp2, sn2, sp2, jc, js} : Scale}
          %Equal.sym(M.After, M.tick(m2(x), lstate(1n+jc, 1n+js, s)), lafter(1n+jc, 1n+js, M.tick(m1(x), s)),
            tick_scale(x, (ec1, ec2, (es1, es2)), s)) :
            {Nat.add(M.silicon_in(M.report_of(_)), C.made(~M.Live, ~M.step, ~M.silicon, p, M.after(m2(x), _))) ==
             Nat.add(M.silicon_in(M.report_of(M.tick(m1(x), s))),
               C.made(~M.Live, ~M.step, ~M.silicon, p, M.after(m1(x), M.tick(m1(x), s)))) : Nat}
          %Equal.sym(M.Report, M.report_of(lafter(1n+jc, 1n+js, M.tick(m1(x), s))), M.report_of(M.tick(m1(x), s)),
            report_lift(1n+jc, 1n+js, M.tick(m1(x), s))) :
            {Nat.add(M.silicon_in(_),
               C.made(~M.Live, ~M.step, ~M.silicon, p, M.after(m2(x), lafter(1n+jc, 1n+js, M.tick(m1(x), s))))) ==
             Nat.add(M.silicon_in(M.report_of(M.tick(m1(x), s))),
               C.made(~M.Live, ~M.step, ~M.silicon, p, M.after(m1(x), M.tick(m1(x), s)))) : Nat}
          Equal.cong(Nat, Nat, y => Nat.add(M.silicon_in(M.report_of(M.tick(m1(x), s))), y),
            C.made(~M.Live, ~M.step, ~M.silicon, p, M.after(m2(x), lafter(1n+jc, 1n+js, M.tick(m1(x), s)))),
            C.made(~M.Live, ~M.step, ~M.silicon, p, M.after(m1(x), M.tick(m1(x), s))),
            made_after(p, M.tick(m1(x), s), parts, pc, ps, cn, cp, sn, sp, cn2, cp2, sn2, sp2, jc, js, ec1, ec2, es1, es2))
