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
# both timings and every order: with no room for coal, and with coal halves that say nothing, or that can't hold.

def nothing(+x: Sm.Spot) -> Nat:
  0n

def plain(x: Sm.Spot) -> Data:
  Unit

def never(x: Sm.Spot) -> Data:
  T.Le(1n, 0n)

def start(+f: Du.Fix, +m: Nat, +owed: Nat, +h: Sm.Feed, +p: Sm.Par(J.new_spot(f, m, owed, h)), +fed: Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h)) -> M.Both(Unit, T.Le(0n, Nat.mul(120n, m))):
  (Unit{}, A.zero_le(Nat.mul(120n, m)))

def visit(+x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +c: T.Le(1n, 0n), +s: Sg.Sand(~nothing, 0n, x), +v: Sm.Visit(ev, x)) -> M.Both(T.Le(1n, 0n), Sg.Promise(~nothing, 0n, ev, x)):
  Empty.absurd(M.Both(T.Le(1n, 0n), Sg.Promise(~nothing, 0n, ev, x)), M.clash(c))

def turn(+x: Sm.Spot, +h: Sm.Feed, +p: Sm.Par(x), +c: T.Le(1n, 0n), +s: Sg.Sand(~nothing, 0n, x), +t: Sm.Turn(x, h)) -> M.Both(T.Le(1n, 0n), Tn.Rise(~nothing, 0n, x, h)):
  Empty.absurd(M.Both(T.Le(1n, 0n), Tn.Rise(~nothing, 0n, x, h)), M.clash(c))

def used_visit(+x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +s: Sg.Sand(~nothing, 0n, x), +v: Sm.Visit(ev, x), +g: Sg.Promise(~nothing, 0n, ev, x)) -> Sg.Sand(~nothing, 0n, Sm.visited(ev, x)):
  Sg.sand_visits(~nothing, 0n, x, ev, p, s, v, g)

def used_turn(+x: Sm.Spot, +h: Sm.Feed, +p: Sm.Par(x), +i: Sg.Sand(~nothing, 0n, x), +t: Sm.Turn(x, h), +g: Tn.Rise(~nothing, 0n, x, h)) -> Sg.Sand(~nothing, 0n, Sm.turned(x, h)):
  Tn.sand_turns(~nothing, 0n, x, h, p, i, t, g)

def used_start(+f: Du.Fix, +m: Nat, +owed: Nat, +h: Sm.Feed, +p: Sm.Par(J.new_spot(f, m, owed, h)), +fed: Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h)) -> Sg.Sand(~nothing, 0n, J.new_spot(f, m, owed, h)):
  Ss.sand_starts(~nothing, 0n, f, m, owed, h, p, fed, A.zero_le(Nat.mul(120n, m)))

def used_bounds(+x: Sm.Spot, +p: Sm.Par(x), +s: Sg.Sand(~nothing, 0n, x)) -> T.Le(Sm.s_lag(x), Nat.mul(1230n, Sm.s_m(x))):
  Sg.bounds(~nothing, 0n, x, p, s)

def used_half_start(+f: Du.Fix, +m: Nat, +owed: Nat, +h: Sm.Feed, +p: Sm.Par(J.new_spot(f, m, owed, h)), +fed: Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h)) -> J.Half(~plain, ~nothing, ~0n, J.new_spot(f, m, owed, h)):
  J.half_starts(~plain, ~nothing, ~0n, ~start, f, m, owed, h, p, fed)

def used_both_visits(+x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +i: J.Half(~never, ~nothing, ~0n, x), +v: Sm.Visit(ev, x)) -> M.Both(J.Half(~never, ~nothing, ~0n, Sm.visited(ev, x)), J.Fine(~never, ~nothing, ~0n, ev, x)):
  J.both_visits(~never, ~nothing, ~0n, ~visit, x, ev, p, i, i, v)

def used_half_turn(+x: Sm.Spot, +h: Sm.Feed, +p: Sm.Par(x), +i: J.Half(~never, ~nothing, ~0n, x), +t: Sm.Turn(x, h)) -> J.Half(~never, ~nothing, ~0n, Sm.turned(x, h)):
  J.half_turns(~never, ~nothing, ~0n, ~turn, x, h, p, i, t)

def used_half_bounds(+x: Sm.Spot, +p: Sm.Par(x), +i: J.Half(~plain, ~nothing, ~0n, x)) -> T.Le(Sm.s_lag(x), Nat.mul(1230n, Sm.s_m(x))):
  J.half_bounds(~plain, ~nothing, ~0n, x, p, i)
