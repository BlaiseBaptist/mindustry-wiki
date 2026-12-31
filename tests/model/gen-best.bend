import Base
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/GenBest.bend as Best
import ../../model/GenBlocks.bend as G
import ../../model/GenCopies.bend as C
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as Up
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# How a session uses GenBest.best_for, with the graphite press. The claim about
# the print and the size limit are arguments here; everything else is computed.

# 2/3 graphite a second.
def press() -> R.Rate:
  Best.speed(Rs.graphite_press())

def press_speed() -> {press() == R.Rate{60n, 89n} : R.Rate}:
  {==}

# 6 tiles for one press, 4 more for each other.
def room(k: Nat) -> Nat:
  Nat.add(2n, Nat.mul(k, 4n))

def room_least(m: Nat) -> Best.Yes(Nat.is_le(room(1n), room(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n+k:
      {==}

# A press with two conveyors on its right: coal comes in above, graphite leaves below.
def print() -> Up.Print:
  Up.Print{6n, 107n, G.Design{G.Layout{3n, 2n, [G.Tile{G.Factory{Rs.graphite_press()}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 2n, 1n, Game.West{}, None{}, None{}, []}, G.Tile{G.Conveyor{}, 2n, 0n, Game.East{}, None{}, None{}, []}]},
    [G.Inlet{2n, 1n, Game.East{}, 1n, R.Rate{4n, 2n}}], [P.Outlet{2n, 0n, Game.East{}}], []}}

def print_placed() -> C.Placed(Rs.graphite(), print()):
  r => {==}

def print_area() -> {Best.area(Up.base_of(print())) == 6n : Nat}:
  {==}

def print_cost() -> {Best.cost(Up.base_of(print())) == 107n : Nat}:
  {==}

# Every request for up to 2/3 graphite a second: one print of one press.
def one_press(claim: Up.AnyUp(Rs.graphite(), print(), press()), size: Best.Size(Rs.graphite(), press(), room), +w: R.Rate, +bs: +List<R.Rate>,
  +want: Up.positive(w), +fit: C.Fits(L.Request{Rs.graphite(), w, bs}), +enough: R.Le(w, R.scale(1n, press())), +need: {Best.makers_for(w, press()) == 1n : Nat}) ->
    Best.Best(L.Request{Rs.graphite(), w, bs}, C.design_of(print(), L.Request{Rs.graphite(), w, bs}, 1n), 1n):
  Best.best_for(~room, ~room_least, press(), {==}, print(), press(), L.Request{Rs.graphite(), w, bs}, ({==}, ({==}, ({==}, {==}))), print_placed(),
    claim, size, 1n, want, fit, enough, 1n, need, {==})

# floor_rooms is a template: the kernel checks it only where it is used, as here.
def press_rooms(+q: L.Request, want: Up.positive(L.wanted_of(q)), size: Best.Size(L.recipe_of(q), press(), room), +best: F.Plan, rooms: Best.Rooms(room, press(), q, best)) ->
    Best.Floor(q, best):
  Best.floor_rooms(~room, press(), {==}, q, want, size, best, rooms)
