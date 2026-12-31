import Base
import ../../model/Arith.bend as A
import ../../model/FiveDusk.bend as Du
import ../../model/FiveFacts.bend as Ff
import ../../model/FiveNew.bend as Nw
import ../../model/FiveSandGlueJoin.bend as J
import ../../model/FiveSandGlueSand.bend as Sg
import ../../model/FiveSandGlueStart.bend as Ss
import ../../model/FiveSandGlueTurn.bend as Tn
import ../../model/FiveSeam.bend as Sm
import ../../model/FiveState.bend as F
import ../../model/Machine.bend as M
import ../../model/Timing.bend as T

# The kernel looks at a law with ~ only where it is used. So each law of the sand half is used here once, for every print,
# both timings and every order: with no room for coal, and at dd = 0; FiveSandGlueJoin does the same for the laws with coal.

def used_visit(+x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +s: Sg.Sand(~J.nothing, 0n, x), +v: Sm.Visit(ev, x), +g: Sg.Promise(~J.nothing, 0n, ev, x)) -> Sg.Sand(~J.nothing, 0n, Sm.visited(ev, x)):
  Sg.sand_visits(~J.nothing, 0n, x, ev, p, s, v, g)

def used_turn(+x: Sm.Spot, +h: Sm.Feed, +p: Sm.Par(x), +i: Sg.Sand(~J.nothing, 0n, x), +t: Sm.Turn(x, h), +g: Tn.Rise(~J.nothing, 0n, x, h)) -> Sg.Sand(~J.nothing, 0n, Sm.turned(x, h)):
  Tn.sand_turns(~J.nothing, 0n, x, h, p, i, t, g)

def used_start(+f: Du.Fix, +m: Nat, +owed: Nat, +h: Sm.Feed, +p: Sm.Par(J.new_spot(f, m, owed, h)), +fed: Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h)) -> Sg.Sand(~J.nothing, 0n, J.new_spot(f, m, owed, h)):
  Ss.sand_starts(~J.nothing, 0n, f, m, owed, h, p, fed, A.zero_le(Nat.mul(120n, m)))

def used_bounds(+x: Sm.Spot, +p: Sm.Par(x), +s: Sg.Sand(~J.nothing, 0n, x)) -> T.Le(Sm.s_lag(x), Nat.mul(1230n, Sm.s_m(x))):
  Sg.bounds(~J.nothing, 0n, x, p, s)
