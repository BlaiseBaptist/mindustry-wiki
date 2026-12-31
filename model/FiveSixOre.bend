import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveGive.bend as Fg
import ./FiveLift.bend as Li
import ./FivePull.bend as Pu
import ./FiveSix.bend as S
import ./FiveState.bend as F
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as V
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# What the unloader 6 of the print with five smelters does with coal or sand when
# that item has its turn, on numbers: A has room and gets one from the fuller of R
# and H; or R and H share.

def have(+o: En.Ore, +w: F.Who, +z: F.Z) -> Nat:
  Fg.ore(o, F.pot(w, z))

# ---- What it sees of its neighbours ----

def look_a(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +ua: Nat) -> {U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)) == B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, Nat.is_lt(have(o, F.A{}, z), 10n)} : B.Stat}:
  match o:
    case En.Coal{}:
      %Fg.six_coal_a_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 2n, M.Coal{}, S.pa(ua)) == B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, _} : B.Stat}
      {==}
    case En.Sand{}:
      %Fg.six_sand_a_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 2n, M.Sand{}, S.pa(ua)) == B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, _} : B.Stat}
      {==}

def look_r(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +ur: Nat) -> {U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)) == B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)} : B.Stat}:
  match o:
    case En.Coal{}:
      %Fg.six_coal_r_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 2n, M.Coal{}, S.pr(ur)) == B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(En.Coal{}, F.R{}, z)), Li.some(have(En.Coal{}, F.R{}, z)), _} : B.Stat}
      {==}
    case En.Sand{}:
      %Fg.six_sand_r_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 2n, M.Sand{}, S.pr(ur)) == B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(En.Sand{}, F.R{}, z)), Li.some(have(En.Sand{}, F.R{}, z)), _} : B.Stat}
      {==}

def look_h(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +uh: Nat) -> {U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)) == B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)} : B.Stat}:
  match o:
    case En.Coal{}:
      %Fg.six_coal_h_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 2n, M.Coal{}, S.ph(uh)) == B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(En.Coal{}, F.H{}, z)), Li.some(have(En.Coal{}, F.H{}, z)), _} : B.Stat}
      {==}
    case En.Sand{}:
      %Fg.six_sand_h_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 2n, M.Sand{}, S.ph(uh)) == B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(En.Sand{}, F.H{}, z)), Li.some(have(En.Sand{}, F.H{}, z)), _} : B.Stat}
      {==}

# ---- When the item can move ----

# a, r, h: A, R, H take one. gr, gh: R, H have one.
def can6(a: Bool, +gr: Bool, r: Bool, +gh: Bool, h: Bool) -> Bool:
  (a && (gr || gh)) || ((gr && h) || (gh && r))

def stats6(g: S.Order, +a: B.Stat, +r: B.Stat, +h: B.Stat) -> +List<B.Stat>:
  S.three(g, a, r, h)

def dist6(g: S.Order, a: Bool, gr: Bool, r: Bool, gh: Bool, h: Bool, +ua: Nat, +ur: Nat, +uh: Nat, +lr: Nat, +lh: Nat) ->
    {B.distinct(stats6(g, B.Stat{1n, Game.West{}, ua, 0n, False{}, a}, B.Stat{3n, Game.East{}, ur, lr, gr, r}, B.Stat{5n, Game.North{}, uh, lh, gh, h}), False{}, False{}) == can6(a, gr, r, gh, h) : Bool}:
  match g a gr r gh h:
    case S.ARH{} True{} True{} True{} True{} True{}:
      {==}
    case S.ARH{} True{} True{} True{} True{} False{}:
      {==}
    case S.ARH{} True{} True{} True{} False{} True{}:
      {==}
    case S.ARH{} True{} True{} True{} False{} False{}:
      {==}
    case S.ARH{} True{} True{} False{} True{} True{}:
      {==}
    case S.ARH{} True{} True{} False{} True{} False{}:
      {==}
    case S.ARH{} True{} True{} False{} False{} True{}:
      {==}
    case S.ARH{} True{} True{} False{} False{} False{}:
      {==}
    case S.ARH{} True{} False{} True{} True{} True{}:
      {==}
    case S.ARH{} True{} False{} True{} True{} False{}:
      {==}
    case S.ARH{} True{} False{} True{} False{} True{}:
      {==}
    case S.ARH{} True{} False{} True{} False{} False{}:
      {==}
    case S.ARH{} True{} False{} False{} True{} True{}:
      {==}
    case S.ARH{} True{} False{} False{} True{} False{}:
      {==}
    case S.ARH{} True{} False{} False{} False{} True{}:
      {==}
    case S.ARH{} True{} False{} False{} False{} False{}:
      {==}
    case S.ARH{} False{} True{} True{} True{} True{}:
      {==}
    case S.ARH{} False{} True{} True{} True{} False{}:
      {==}
    case S.ARH{} False{} True{} True{} False{} True{}:
      {==}
    case S.ARH{} False{} True{} True{} False{} False{}:
      {==}
    case S.ARH{} False{} True{} False{} True{} True{}:
      {==}
    case S.ARH{} False{} True{} False{} True{} False{}:
      {==}
    case S.ARH{} False{} True{} False{} False{} True{}:
      {==}
    case S.ARH{} False{} True{} False{} False{} False{}:
      {==}
    case S.ARH{} False{} False{} True{} True{} True{}:
      {==}
    case S.ARH{} False{} False{} True{} True{} False{}:
      {==}
    case S.ARH{} False{} False{} True{} False{} True{}:
      {==}
    case S.ARH{} False{} False{} True{} False{} False{}:
      {==}
    case S.ARH{} False{} False{} False{} True{} True{}:
      {==}
    case S.ARH{} False{} False{} False{} True{} False{}:
      {==}
    case S.ARH{} False{} False{} False{} False{} True{}:
      {==}
    case S.ARH{} False{} False{} False{} False{} False{}:
      {==}
    case S.AHR{} True{} True{} True{} True{} True{}:
      {==}
    case S.AHR{} True{} True{} True{} True{} False{}:
      {==}
    case S.AHR{} True{} True{} True{} False{} True{}:
      {==}
    case S.AHR{} True{} True{} True{} False{} False{}:
      {==}
    case S.AHR{} True{} True{} False{} True{} True{}:
      {==}
    case S.AHR{} True{} True{} False{} True{} False{}:
      {==}
    case S.AHR{} True{} True{} False{} False{} True{}:
      {==}
    case S.AHR{} True{} True{} False{} False{} False{}:
      {==}
    case S.AHR{} True{} False{} True{} True{} True{}:
      {==}
    case S.AHR{} True{} False{} True{} True{} False{}:
      {==}
    case S.AHR{} True{} False{} True{} False{} True{}:
      {==}
    case S.AHR{} True{} False{} True{} False{} False{}:
      {==}
    case S.AHR{} True{} False{} False{} True{} True{}:
      {==}
    case S.AHR{} True{} False{} False{} True{} False{}:
      {==}
    case S.AHR{} True{} False{} False{} False{} True{}:
      {==}
    case S.AHR{} True{} False{} False{} False{} False{}:
      {==}
    case S.AHR{} False{} True{} True{} True{} True{}:
      {==}
    case S.AHR{} False{} True{} True{} True{} False{}:
      {==}
    case S.AHR{} False{} True{} True{} False{} True{}:
      {==}
    case S.AHR{} False{} True{} True{} False{} False{}:
      {==}
    case S.AHR{} False{} True{} False{} True{} True{}:
      {==}
    case S.AHR{} False{} True{} False{} True{} False{}:
      {==}
    case S.AHR{} False{} True{} False{} False{} True{}:
      {==}
    case S.AHR{} False{} True{} False{} False{} False{}:
      {==}
    case S.AHR{} False{} False{} True{} True{} True{}:
      {==}
    case S.AHR{} False{} False{} True{} True{} False{}:
      {==}
    case S.AHR{} False{} False{} True{} False{} True{}:
      {==}
    case S.AHR{} False{} False{} True{} False{} False{}:
      {==}
    case S.AHR{} False{} False{} False{} True{} True{}:
      {==}
    case S.AHR{} False{} False{} False{} True{} False{}:
      {==}
    case S.AHR{} False{} False{} False{} False{} True{}:
      {==}
    case S.AHR{} False{} False{} False{} False{} False{}:
      {==}
    case S.RAH{} True{} True{} True{} True{} True{}:
      {==}
    case S.RAH{} True{} True{} True{} True{} False{}:
      {==}
    case S.RAH{} True{} True{} True{} False{} True{}:
      {==}
    case S.RAH{} True{} True{} True{} False{} False{}:
      {==}
    case S.RAH{} True{} True{} False{} True{} True{}:
      {==}
    case S.RAH{} True{} True{} False{} True{} False{}:
      {==}
    case S.RAH{} True{} True{} False{} False{} True{}:
      {==}
    case S.RAH{} True{} True{} False{} False{} False{}:
      {==}
    case S.RAH{} True{} False{} True{} True{} True{}:
      {==}
    case S.RAH{} True{} False{} True{} True{} False{}:
      {==}
    case S.RAH{} True{} False{} True{} False{} True{}:
      {==}
    case S.RAH{} True{} False{} True{} False{} False{}:
      {==}
    case S.RAH{} True{} False{} False{} True{} True{}:
      {==}
    case S.RAH{} True{} False{} False{} True{} False{}:
      {==}
    case S.RAH{} True{} False{} False{} False{} True{}:
      {==}
    case S.RAH{} True{} False{} False{} False{} False{}:
      {==}
    case S.RAH{} False{} True{} True{} True{} True{}:
      {==}
    case S.RAH{} False{} True{} True{} True{} False{}:
      {==}
    case S.RAH{} False{} True{} True{} False{} True{}:
      {==}
    case S.RAH{} False{} True{} True{} False{} False{}:
      {==}
    case S.RAH{} False{} True{} False{} True{} True{}:
      {==}
    case S.RAH{} False{} True{} False{} True{} False{}:
      {==}
    case S.RAH{} False{} True{} False{} False{} True{}:
      {==}
    case S.RAH{} False{} True{} False{} False{} False{}:
      {==}
    case S.RAH{} False{} False{} True{} True{} True{}:
      {==}
    case S.RAH{} False{} False{} True{} True{} False{}:
      {==}
    case S.RAH{} False{} False{} True{} False{} True{}:
      {==}
    case S.RAH{} False{} False{} True{} False{} False{}:
      {==}
    case S.RAH{} False{} False{} False{} True{} True{}:
      {==}
    case S.RAH{} False{} False{} False{} True{} False{}:
      {==}
    case S.RAH{} False{} False{} False{} False{} True{}:
      {==}
    case S.RAH{} False{} False{} False{} False{} False{}:
      {==}
    case S.RHA{} True{} True{} True{} True{} True{}:
      {==}
    case S.RHA{} True{} True{} True{} True{} False{}:
      {==}
    case S.RHA{} True{} True{} True{} False{} True{}:
      {==}
    case S.RHA{} True{} True{} True{} False{} False{}:
      {==}
    case S.RHA{} True{} True{} False{} True{} True{}:
      {==}
    case S.RHA{} True{} True{} False{} True{} False{}:
      {==}
    case S.RHA{} True{} True{} False{} False{} True{}:
      {==}
    case S.RHA{} True{} True{} False{} False{} False{}:
      {==}
    case S.RHA{} True{} False{} True{} True{} True{}:
      {==}
    case S.RHA{} True{} False{} True{} True{} False{}:
      {==}
    case S.RHA{} True{} False{} True{} False{} True{}:
      {==}
    case S.RHA{} True{} False{} True{} False{} False{}:
      {==}
    case S.RHA{} True{} False{} False{} True{} True{}:
      {==}
    case S.RHA{} True{} False{} False{} True{} False{}:
      {==}
    case S.RHA{} True{} False{} False{} False{} True{}:
      {==}
    case S.RHA{} True{} False{} False{} False{} False{}:
      {==}
    case S.RHA{} False{} True{} True{} True{} True{}:
      {==}
    case S.RHA{} False{} True{} True{} True{} False{}:
      {==}
    case S.RHA{} False{} True{} True{} False{} True{}:
      {==}
    case S.RHA{} False{} True{} True{} False{} False{}:
      {==}
    case S.RHA{} False{} True{} False{} True{} True{}:
      {==}
    case S.RHA{} False{} True{} False{} True{} False{}:
      {==}
    case S.RHA{} False{} True{} False{} False{} True{}:
      {==}
    case S.RHA{} False{} True{} False{} False{} False{}:
      {==}
    case S.RHA{} False{} False{} True{} True{} True{}:
      {==}
    case S.RHA{} False{} False{} True{} True{} False{}:
      {==}
    case S.RHA{} False{} False{} True{} False{} True{}:
      {==}
    case S.RHA{} False{} False{} True{} False{} False{}:
      {==}
    case S.RHA{} False{} False{} False{} True{} True{}:
      {==}
    case S.RHA{} False{} False{} False{} True{} False{}:
      {==}
    case S.RHA{} False{} False{} False{} False{} True{}:
      {==}
    case S.RHA{} False{} False{} False{} False{} False{}:
      {==}
    case S.HAR{} True{} True{} True{} True{} True{}:
      {==}
    case S.HAR{} True{} True{} True{} True{} False{}:
      {==}
    case S.HAR{} True{} True{} True{} False{} True{}:
      {==}
    case S.HAR{} True{} True{} True{} False{} False{}:
      {==}
    case S.HAR{} True{} True{} False{} True{} True{}:
      {==}
    case S.HAR{} True{} True{} False{} True{} False{}:
      {==}
    case S.HAR{} True{} True{} False{} False{} True{}:
      {==}
    case S.HAR{} True{} True{} False{} False{} False{}:
      {==}
    case S.HAR{} True{} False{} True{} True{} True{}:
      {==}
    case S.HAR{} True{} False{} True{} True{} False{}:
      {==}
    case S.HAR{} True{} False{} True{} False{} True{}:
      {==}
    case S.HAR{} True{} False{} True{} False{} False{}:
      {==}
    case S.HAR{} True{} False{} False{} True{} True{}:
      {==}
    case S.HAR{} True{} False{} False{} True{} False{}:
      {==}
    case S.HAR{} True{} False{} False{} False{} True{}:
      {==}
    case S.HAR{} True{} False{} False{} False{} False{}:
      {==}
    case S.HAR{} False{} True{} True{} True{} True{}:
      {==}
    case S.HAR{} False{} True{} True{} True{} False{}:
      {==}
    case S.HAR{} False{} True{} True{} False{} True{}:
      {==}
    case S.HAR{} False{} True{} True{} False{} False{}:
      {==}
    case S.HAR{} False{} True{} False{} True{} True{}:
      {==}
    case S.HAR{} False{} True{} False{} True{} False{}:
      {==}
    case S.HAR{} False{} True{} False{} False{} True{}:
      {==}
    case S.HAR{} False{} True{} False{} False{} False{}:
      {==}
    case S.HAR{} False{} False{} True{} True{} True{}:
      {==}
    case S.HAR{} False{} False{} True{} True{} False{}:
      {==}
    case S.HAR{} False{} False{} True{} False{} True{}:
      {==}
    case S.HAR{} False{} False{} True{} False{} False{}:
      {==}
    case S.HAR{} False{} False{} False{} True{} True{}:
      {==}
    case S.HAR{} False{} False{} False{} True{} False{}:
      {==}
    case S.HAR{} False{} False{} False{} False{} True{}:
      {==}
    case S.HAR{} False{} False{} False{} False{} False{}:
      {==}
    case S.HRA{} True{} True{} True{} True{} True{}:
      {==}
    case S.HRA{} True{} True{} True{} True{} False{}:
      {==}
    case S.HRA{} True{} True{} True{} False{} True{}:
      {==}
    case S.HRA{} True{} True{} True{} False{} False{}:
      {==}
    case S.HRA{} True{} True{} False{} True{} True{}:
      {==}
    case S.HRA{} True{} True{} False{} True{} False{}:
      {==}
    case S.HRA{} True{} True{} False{} False{} True{}:
      {==}
    case S.HRA{} True{} True{} False{} False{} False{}:
      {==}
    case S.HRA{} True{} False{} True{} True{} True{}:
      {==}
    case S.HRA{} True{} False{} True{} True{} False{}:
      {==}
    case S.HRA{} True{} False{} True{} False{} True{}:
      {==}
    case S.HRA{} True{} False{} True{} False{} False{}:
      {==}
    case S.HRA{} True{} False{} False{} True{} True{}:
      {==}
    case S.HRA{} True{} False{} False{} True{} False{}:
      {==}
    case S.HRA{} True{} False{} False{} False{} True{}:
      {==}
    case S.HRA{} True{} False{} False{} False{} False{}:
      {==}
    case S.HRA{} False{} True{} True{} True{} True{}:
      {==}
    case S.HRA{} False{} True{} True{} True{} False{}:
      {==}
    case S.HRA{} False{} True{} True{} False{} True{}:
      {==}
    case S.HRA{} False{} True{} True{} False{} False{}:
      {==}
    case S.HRA{} False{} True{} False{} True{} True{}:
      {==}
    case S.HRA{} False{} True{} False{} True{} False{}:
      {==}
    case S.HRA{} False{} True{} False{} False{} True{}:
      {==}
    case S.HRA{} False{} True{} False{} False{} False{}:
      {==}
    case S.HRA{} False{} False{} True{} True{} True{}:
      {==}
    case S.HRA{} False{} False{} True{} True{} False{}:
      {==}
    case S.HRA{} False{} False{} True{} False{} True{}:
      {==}
    case S.HRA{} False{} False{} True{} False{} False{}:
      {==}
    case S.HRA{} False{} False{} False{} True{} True{}:
      {==}
    case S.HRA{} False{} False{} False{} True{} False{}:
      {==}
    case S.HRA{} False{} False{} False{} False{} True{}:
      {==}
    case S.HRA{} False{} False{} False{} False{} False{}:
      {==}

# A neighbour before the step counts one more.
def less(x: B.Stat) -> B.Stat:
  match x:
    case B.Stat{to, dir, used, load, gives, takes}:
      B.Stat{to, dir, A.pred(used), load, gives, takes}

def Can6(+o: En.Ore, +z: F.Z) -> Bool:
  can6(Nat.is_lt(have(o, F.A{}, z), 10n), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n))

def stats_is(g: S.Order, +o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +ua: Nat, +ur: Nat, +uh: Nat) -> {B.stats(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o)) == stats6(g, less(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), less(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), less(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))) : +List<B.Stat>}:
  match g:
    case S.ARH{}:
      {==}
    case S.AHR{}:
      {==}
    case S.RAH{}:
      {==}
    case S.RHA{}:
      {==}
    case S.HAR{}:
      {==}
    case S.HRA{}:
      {==}

law can_is:
  for +o: En.Ore
  for +g: S.Order
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +ua: Nat
  for +ur: Nat
  for +uh: Nat
  {U.can(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o)) == Can6(o, z) : Bool}

def can_is(o, g, t, l, b, z, ua, ur, uh):
  %Equal.sym(+List<B.Stat>, B.stats(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, En.item(o)), stats6(g, less(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua))), less(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), less(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), stats_is(g, o, t, l, b, z, ua, ur, uh)) :
    {B.distinct(_, False{}, False{}) == Can6(o, z) : Bool}
  %Equal.sym(B.Stat, U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pa(ua)), B.Stat{1n, Game.West{}, 1n+ua, 0n, False{}, Nat.is_lt(have(o, F.A{}, z), 10n)}, look_a(o, t, l, b, z, ua)) : {B.distinct(stats6(g, less(_), less(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur))), less(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), False{}, False{}) == Can6(o, z) : Bool}
  %Equal.sym(B.Stat, U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.pr(ur)), B.Stat{3n, Game.East{}, 1n+ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}, look_r(o, t, l, b, z, ur)) : {B.distinct(stats6(g, B.Stat{1n, Game.West{}, ua, 0n, False{}, Nat.is_lt(have(o, F.A{}, z), 10n)}, less(_), less(U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)))), False{}, False{}) == Can6(o, z) : Bool}
  %Equal.sym(B.Stat, U.look(P.parts(t, l), F.cells(b, z), 2n, En.item(o), S.ph(uh)), B.Stat{5n, Game.North{}, 1n+uh, Nat.mul(3n, have(o, F.H{}, z)), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n)}, look_h(o, t, l, b, z, uh)) : {B.distinct(stats6(g, B.Stat{1n, Game.West{}, ua, 0n, False{}, Nat.is_lt(have(o, F.A{}, z), 10n)}, B.Stat{3n, Game.East{}, ur, Nat.mul(3n, have(o, F.R{}, z)), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n)}, less(_)), False{}, False{}) == Can6(o, z) : Bool}
  dist6(g, Nat.is_lt(have(o, F.A{}, z), 10n), Li.some(have(o, F.R{}, z)), Nat.is_lt(have(o, F.R{}, z), 10n), Li.some(have(o, F.H{}, z)), Nat.is_lt(have(o, F.H{}, z), 10n), ua, ur, uh, Nat.mul(3n, have(o, F.R{}, z)), Nat.mul(3n, have(o, F.H{}, z)))
