import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastGive.bend as I
import ./LastHop.bend as J
import ./LastPlace.bend as G
import ./LastSeat.bend as S
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastTake.bend as U
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# Inlets and outlets: a side of the design at the edge of the box is a free side on the strip.

# ---- The cells under a seat ----

def next_x(c: G.Cell) -> G.Cell:
  match c:
    case G.Cell{i, j}:
      G.Cell{1n+i, j}

def next_y(c: G.Cell) -> G.Cell:
  match c:
    case G.Cell{i, j}:
      G.Cell{i, 1n+j}

# On side s the box ends; it is w wide and h high.
def edge(+w: Nat, +h: Nat, c: G.Cell, s: Game.Rot) -> Bool:
  match c s:
    case G.Cell{i, j} Game.East{}:
      Nat.is_le(w, i)
    case G.Cell{i, j} Game.North{}:
      Nat.is_le(h, j)
    case G.Cell{i, j} Game.West{}:
      Nat.is_le(i, 1n)
    case G.Cell{i, j} Game.South{}:
      Nat.is_le(j, 1n)

def open_side(+g: G.Frame, +f: +List<K.Sides>, +w: Nat, +h: Nat, +c: G.Cell, +s: Game.Rot) -> Bool:
  Bool.not(edge(w, h, c, s)) || G.is_side(K.side(f, G.number_of(G.cells_of(g), c), G.tn(G.turn_of(g), s)), K.Rim{})

def rim_cell(+js: +List<Nat>, +g: G.Frame, +f: +List<K.Sides>, +w: Nat, +h: Nat, +c: G.Cell) -> Bool:
  G.has_no(js, G.number_of(G.cells_of(g), c)) && ((open_side(g, f, w, h, c, Game.East{}) && open_side(g, f, w, h, c, Game.North{})) && (open_side(g, f, w, h, c, Game.West{}) && open_side(g, f, w, h, c, Game.South{})))

def rim_seat(s: Nat, +c: G.Cell, +js: +List<Nat>, +g: G.Frame, +f: +List<K.Sides>, +w: Nat, +h: Nat) -> Bool:
  match s:
    case 1n:
      rim_cell(js, g, f, w, h, c)
    case 2n:
      (rim_cell(js, g, f, w, h, c) && rim_cell(js, g, f, w, h, next_x(c))) && (rim_cell(js, g, f, w, h, next_y(c)) && rim_cell(js, g, f, w, h, next_x(next_y(c))))
    case n:
      False{}

def rims(ps: +List<G.Seat>, +g: G.Frame, +f: +List<K.Sides>, +w: Nat, +h: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      rim_seat(G.size_of(p), G.at_of(p), G.js_of(p), g, f, w, h) && rims(r, g, f, w, h)

def rims_at(ps: +List<G.Seat>, +p: G.Seat, +g: G.Frame, +f: +List<K.Sides>, +w: Nat, +h: Nat, m: S.SeatIn(ps, p), +y: G.Yes(rims(ps, g, f, w, h))) -> G.Yes(rim_seat(G.size_of(p), G.at_of(p), G.js_of(p), g, f, w, h)):
  match ps m:
    case Nil{} m:
      Empty.absurd(G.Yes(rim_seat(G.size_of(p), G.at_of(p), G.js_of(p), g, f, w, h)), m)
    case Con{+q, +r} Inl{e}:
      (%e : G.Yes(rim_seat(G.size_of(_), G.at_of(_), G.js_of(_), g, f, w, h))
        S.both_l(rim_seat(G.size_of(q), G.at_of(q), G.js_of(q), g, f, w, h), rims(r, g, f, w, h), y))
    case Con{+q, +r} Inr{k}:
      rims_at(r, p, g, f, w, h, k, S.both_r(rim_seat(G.size_of(q), G.at_of(q), G.js_of(q), g, f, w, h), rims(r, g, f, w, h), y))

def side_pick(+g: G.Frame, +f: +List<K.Sides>, +w: Nat, +h: Nat, +c: G.Cell, s: Game.Rot, +e: G.Yes(open_side(g, f, w, h, c, Game.East{})), +n: G.Yes(open_side(g, f, w, h, c, Game.North{})), +a: G.Yes(open_side(g, f, w, h, c, Game.West{})), +b: G.Yes(open_side(g, f, w, h, c, Game.South{}))) -> G.Yes(open_side(g, f, w, h, c, s)):
  match s:
    case Game.East{}:
      e
    case Game.North{}:
      n
    case Game.West{}:
      a
    case Game.South{}:
      b

def side_at(+g: G.Frame, +f: +List<K.Sides>, +w: Nat, +h: Nat, +c: G.Cell, s: Game.Rot, +y: G.Yes((open_side(g, f, w, h, c, Game.East{}) && open_side(g, f, w, h, c, Game.North{})) && (open_side(g, f, w, h, c, Game.West{}) && open_side(g, f, w, h, c, Game.South{})))) -> G.Yes(open_side(g, f, w, h, c, s)):
  +e = {open_side(g, f, w, h, c, Game.East{}) : Bool}
  +n = {open_side(g, f, w, h, c, Game.North{}) : Bool}
  +a = {open_side(g, f, w, h, c, Game.West{}) : Bool}
  +b = {open_side(g, f, w, h, c, Game.South{}) : Bool}
  side_pick(g, f, w, h, c, s, S.both_l(e, n, S.both_l(e && n, a && b, y)), S.both_r(e, n, S.both_l(e && n, a && b, y)), S.both_l(a, b, S.both_r(e && n, a && b, y)), S.both_r(a, b, S.both_r(e && n, a && b, y)))

# ---- A place of the site on a seat ----

def one_in(l: Nat, +u: Nat, +h: M.Yes(M.inside(u, l, 1n))) -> {u == l : Nat}:
  match l u:
    case 0n 0n:
      {==}
    case 0n 1n+(+k):
      Empty.absurd({1n+k == 0n : Nat}, A.not_lt_zero(k, h))
    case 1n+m 0n:
      S.false_yes({0n == 1n+m : Nat}, h)
    case 1n+(+m) 1n+(+k):
      Equal.cong(Nat, Nat, x => 1n+x, k, m, one_in(m, k, h))

def two_up(+k: Nat, +m: Nat, h: {k == m : Nat} | {k == 1n+m : Nat}) -> {1n+k == 1n+m : Nat} | {1n+k == 2n+m : Nat}:
  match h:
    case Inl{e}:
      Inl{Equal.cong(Nat, Nat, x => 1n+x, k, m, e)}
    case Inr{e}:
      Inr{Equal.cong(Nat, Nat, x => 1n+x, k, 1n+m, e)}

def two_in(l: Nat, +u: Nat, +h: M.Yes(M.inside(u, l, 2n))) -> {u == l : Nat} | {u == 1n+l : Nat}:
  match l u:
    case 0n 0n:
      Inl{{==}}
    case 0n 1n:
      Inr{{==}}
    case 0n 2n+(+k):
      Empty.absurd({2n+k == 0n : Nat} | {2n+k == 1n : Nat}, A.not_lt_zero(k, h))
    case 1n+m 0n:
      S.false_yes({0n == 1n+m : Nat} | {0n == 2n+m : Nat}, h)
    case 1n+(+m) 1n+(+k):
      two_up(k, m, two_in(m, k, h))
