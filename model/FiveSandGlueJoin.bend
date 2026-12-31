import Base
import ./Arith.bend as A
import ./FiveDusk.bend as Du
import ./FiveFacts.bend as Ff
import ./FiveNew.bend as Nw
import ./FiveSandGlueSand.bend as Sg
import ./FiveSandGlueStart.bend as Ss
import ./FiveSandGlueTurn.bend as Tn
import ./FiveSeam.bend as Sm
import ./FiveState.bend as F
import ./Machine.bend as M
import ./Timing.bend as T

# The sand half in the shape that FiveRide.ride asks for, for any coal half that shows the four laws below.
# Half stands for both halves there: what coal keeps and FiveSandGlueSand.Sand together. So coal may use the invariant of sand everywhere.
# Coal: what the coal half keeps. room: how many parts of lag coal still has in hand. dd: ticks that sand leaves to coal
# on top of FiveSand's 1025.

def Half(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, +x: Sm.Spot) -> Data:
  M.Both(Coal(x), Sg.Sand(~room, dd, x))

def Fine(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, +ev: Ff.Ev, +x: Sm.Spot) -> Data:
  M.Both(Coal(Sm.visited(ev, x)), Sg.Promise(~room, dd, ev, x))

# ---- What the coal half has to show ----

def new_spot(+f: Du.Fix, +m: Nat, +owed: Nat, +h: Sm.Feed) -> Sm.Spot:
  Sm.begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)

# The empty print after the first feeds.
def CoalStart(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat) -> Type:
  @+f:Du.Fix -> @+m:Nat -> @+owed:Nat -> @+h:Sm.Feed -> @+p:Sm.Par(new_spot(f, m, owed, h)) ->
    @+fed:Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h) -> M.Both(Coal(new_spot(f, m, owed, h)), T.Le(room(new_spot(f, m, owed, h)), Nat.mul(120n, m)))

# A visit. The invariant of sand may be used too.
def CoalVisit(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat) -> Type:
  @+x:Sm.Spot -> @+ev:Ff.Ev -> @+p:Sm.Par(x) -> @+c:Coal(x) -> @+s:Sg.Sand(~room, dd, x) -> @+v:Sm.Visit(ev, x) -> M.Both(Coal(Sm.visited(ev, x)), Sg.Promise(~room, dd, ev, x))

# The feeds and the change to the next tick.
def CoalTurn(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat) -> Type:
  @+x:Sm.Spot -> @+h:Sm.Feed -> @+p:Sm.Par(x) -> @+c:Coal(x) -> @+s:Sg.Sand(~room, dd, x) -> @+t:Sm.Turn(x, h) -> M.Both(Coal(Sm.turned(x, h)), Tn.Rise(~room, dd, x, h))

# ---- The arguments of FiveRide.ride ----

def coal_of(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, +x: Sm.Spot, +i: Half(~Coal, ~room, ~dd, x)) -> Coal(x):
  M.fst(Coal(x), Sg.Sand(~room, dd, x), i)

def sand_of(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, +x: Sm.Spot, +i: Half(~Coal, ~room, ~dd, x)) -> Sg.Sand(~room, dd, x):
  M.snd(Coal(x), Sg.Sand(~room, dd, x), i)

def start_with(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, +f: Du.Fix, +m: Nat, +owed: Nat, +h: Sm.Feed, +p: Sm.Par(new_spot(f, m, owed, h)),
    +fed: Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h), +k: M.Both(Coal(new_spot(f, m, owed, h)), T.Le(room(new_spot(f, m, owed, h)), Nat.mul(120n, m)))) -> Half(~Coal, ~room, ~dd, new_spot(f, m, owed, h)):
  (+c, +r) = k
  (c, Ss.sand_starts(~room, dd, f, m, owed, h, p, fed, r))

# Starts(~Half)
def half_starts(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, ~cs: CoalStart(~Coal, ~room), +f: Du.Fix, +m: Nat, +owed: Nat, +h: Sm.Feed, +p: Sm.Par(new_spot(f, m, owed, h)),
    +fed: Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h)) -> Half(~Coal, ~room, ~dd, new_spot(f, m, owed, h)):
  start_with(~Coal, ~room, ~dd, f, m, owed, h, p, fed, cs(f, m, owed, h, p, fed))

# SandVisits(~Half, ~Fine)
def half_visits(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, +x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +s: Half(~Coal, ~room, ~dd, x), +v: Sm.Visit(ev, x), +g: Fine(~Coal, ~room, ~dd, ev, x)) -> Half(~Coal, ~room, ~dd, Sm.visited(ev, x)):
  (M.fst(Coal(Sm.visited(ev, x)), Sg.Promise(~room, dd, ev, x), g), Sg.sand_visits(~room, dd, x, ev, p, sand_of(~Coal, ~room, ~dd, x, s), v, M.snd(Coal(Sm.visited(ev, x)), Sg.Promise(~room, dd, ev, x), g)))

# CoalVisits(~Half, ~Half, ~Fine)
def visit_with(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, +x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +s: Half(~Coal, ~room, ~dd, x), +v: Sm.Visit(ev, x), +g: Fine(~Coal, ~room, ~dd, ev, x)) -> M.Both(Half(~Coal, ~room, ~dd, Sm.visited(ev, x)), Fine(~Coal, ~room, ~dd, ev, x)):
  (half_visits(~Coal, ~room, ~dd, x, ev, p, s, v, g), g)

def both_visits(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, ~cv: CoalVisit(~Coal, ~room, ~dd), +x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +c: Half(~Coal, ~room, ~dd, x), +s: Half(~Coal, ~room, ~dd, x), +v: Sm.Visit(ev, x)) ->
    M.Both(Half(~Coal, ~room, ~dd, Sm.visited(ev, x)), Fine(~Coal, ~room, ~dd, ev, x)):
  visit_with(~Coal, ~room, ~dd, x, ev, p, s, v, cv(x, ev, p, coal_of(~Coal, ~room, ~dd, x, c), sand_of(~Coal, ~room, ~dd, x, s), v))

def turn_with(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, +x: Sm.Spot, +h: Sm.Feed, +p: Sm.Par(x), +s: Sg.Sand(~room, dd, x), +t: Sm.Turn(x, h), +k: M.Both(Coal(Sm.turned(x, h)), Tn.Rise(~room, dd, x, h))) ->
    Half(~Coal, ~room, ~dd, Sm.turned(x, h)):
  (+c, +g) = k
  (c, Tn.sand_turns(~room, dd, x, h, p, s, t, g))

# Turns(~Half)
def half_turns(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, ~ct: CoalTurn(~Coal, ~room, ~dd), +x: Sm.Spot, +h: Sm.Feed, +p: Sm.Par(x), +i: Half(~Coal, ~room, ~dd, x), +t: Sm.Turn(x, h)) -> Half(~Coal, ~room, ~dd, Sm.turned(x, h)):
  turn_with(~Coal, ~room, ~dd, x, h, p, sand_of(~Coal, ~room, ~dd, x, i), t, ct(x, h, p, coal_of(~Coal, ~room, ~dd, x, i), sand_of(~Coal, ~room, ~dd, x, i), t))

# Bounds(~Half), with dd ticks more.
def half_bounds(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, +x: Sm.Spot, +p: Sm.Par(x), +i: Half(~Coal, ~room, ~dd, x)) -> T.Le(Sm.s_lag(x), Nat.mul(Nat.add(1230n, dd), Sm.s_m(x))):
  Sg.bounds(~room, dd, x, p, sand_of(~Coal, ~room, ~dd, x, i))

# ---- Each law used once ----
# The kernel looks at a law with ~ only where it is used. So here are coal halves that say nothing (plain) or can't hold (never), with no room.

def nothing(x: Sm.Spot) -> Nat:
  0n

def plain(x: Sm.Spot) -> Data:
  Unit

def never(x: Sm.Spot) -> Data:
  T.Le(1n, 0n)

def plain_start(+f: Du.Fix, +m: Nat, +owed: Nat, +h: Sm.Feed, +p: Sm.Par(new_spot(f, m, owed, h)), +fed: Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h)) -> M.Both(Unit, T.Le(0n, Nat.mul(120n, m))):
  (Unit{}, A.zero_le(Nat.mul(120n, m)))

def never_visit(+x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +c: T.Le(1n, 0n), +s: Sg.Sand(~nothing, 0n, x), +v: Sm.Visit(ev, x)) -> M.Both(T.Le(1n, 0n), Sg.Promise(~nothing, 0n, ev, x)):
  Empty.absurd(M.Both(T.Le(1n, 0n), Sg.Promise(~nothing, 0n, ev, x)), M.clash(c))

def never_turn(+x: Sm.Spot, +h: Sm.Feed, +p: Sm.Par(x), +c: T.Le(1n, 0n), +s: Sg.Sand(~nothing, 0n, x), +t: Sm.Turn(x, h)) -> M.Both(T.Le(1n, 0n), Tn.Rise(~nothing, 0n, x, h)):
  Empty.absurd(M.Both(T.Le(1n, 0n), Tn.Rise(~nothing, 0n, x, h)), M.clash(c))

def used_half_start(+f: Du.Fix, +m: Nat, +owed: Nat, +h: Sm.Feed, +p: Sm.Par(new_spot(f, m, owed, h)), +fed: Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h)) -> Half(~plain, ~nothing, ~0n, new_spot(f, m, owed, h)):
  half_starts(~plain, ~nothing, ~0n, ~plain_start, f, m, owed, h, p, fed)

def used_both_visits(+x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +i: Half(~never, ~nothing, ~0n, x), +v: Sm.Visit(ev, x)) -> M.Both(Half(~never, ~nothing, ~0n, Sm.visited(ev, x)), Fine(~never, ~nothing, ~0n, ev, x)):
  both_visits(~never, ~nothing, ~0n, ~never_visit, x, ev, p, i, i, v)

def used_half_turn(+x: Sm.Spot, +h: Sm.Feed, +p: Sm.Par(x), +i: Half(~never, ~nothing, ~0n, x), +t: Sm.Turn(x, h)) -> Half(~never, ~nothing, ~0n, Sm.turned(x, h)):
  half_turns(~never, ~nothing, ~0n, ~never_turn, x, h, p, i, t)

def used_half_bounds(+x: Sm.Spot, +p: Sm.Par(x), +i: Half(~plain, ~nothing, ~0n, x)) -> T.Le(Sm.s_lag(x), Nat.mul(1230n, Sm.s_m(x))):
  half_bounds(~plain, ~nothing, ~0n, x, p, i)
