import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SizesKind.bend as K

# The role of a tile for SizesKind.bend, and that it may do there all that Chain.bend lets the tile do.
# Written by explore/sizes/gen_role.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def span_role(w: Maybe<&2, B.Way>) -> K.Role:
  match w:
    case None{}:
      K.End{}
    case Some{B.Way{k, d}}:
      K.Link{d}

def role_of(t: B.Tile, +ts: +List<B.Tile>) -> K.Role:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          K.Oven{}
        case B.Node{}:
          K.Idle{}
        case B.Bridge{}:
          span_role(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}))
        case B.Phase{}:
          span_role(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}))
        case B.Unloader{}:
          K.Lift{}
        case o:
          K.Any{}

# ---- Handing on ----

def gives_ok(raw: Bool, k: K.Role) -> Bool:
  match k:
    case K.Oven{}:
      Bool.not(raw)
    case K.Any{}:
      True{}
    case K.Lift{}:
      True{}
    case K.End{}:
      True{}
    case o:
      False{}

def span_gives(w: Maybe<&2, B.Way>, +raw: Bool, +r: Bool, h: Yes(C.no_way(w) && r)) -> Yes(gives_ok(raw, span_role(w))):
  match w:
    case None{}:
      {==}
    case Some{B.Way{k, d}}:
      Empty.absurd(Yes(False{}), A.false_true(h))

def item_out(item: M.Item, h: Yes(M.same_item(item, M.Silicon{}))) -> Yes(Bool.not(H.raw(item))):
  match item:
    case M.Coal{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case M.Sand{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case M.Silicon{}:
      {==}

def gives_go(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +k: Nat, +in: Game.Rot, +out: Game.Rot, +item: M.Item, h: Yes(C.gives(B.Tile{b, x, y, rot, set, to, ls}, ts, k, in, out, item))) -> Yes(gives_ok(H.raw(item), role_of(B.Tile{b, x, y, rot, set, to, ls}, ts))):
  match b:
    case B.Smelter{}:
      item_out(item, h)
    case B.Node{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      span_gives(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}), H.raw(item), B.bit(B.open_sides(ts, k), out), h)
    case B.Phase{}:
      span_gives(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}), H.raw(item), B.bit(B.open_sides(ts, k), out), h)
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def gives_role(t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +in: Game.Rot, +out: Game.Rot, +item: M.Item, h: Yes(C.gives(t, ts, k, in, out, item))) -> Yes(gives_ok(H.raw(item), role_of(t, ts))):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      gives_go(b, x, y, rot, set, to, ls, ts, k, in, out, item, h)

# ---- Taking ----

def turned(d: Game.Rot, e: Game.Rot, h: Yes(Bool.not(P.same_rot(B.back(d), e)))) -> Yes(Bool.not(P.same_rot(d, B.back(e)))):
  match d e:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      {==}
    case Game.East{} Game.West{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case Game.East{} Game.South{}:
      {==}
    case Game.North{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      {==}
    case Game.North{} Game.South{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case Game.West{} Game.East{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case Game.West{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      {==}
    case Game.South{} Game.East{}:
      {==}
    case Game.South{} Game.North{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case Game.South{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}

def span_takes(w: Maybe<&2, B.Way>, +raw: Bool, +d: Game.Rot, h: Yes(B.not_ahead(w, d))) -> Yes(K.feeds(raw, False{}, d, span_role(w))):
  match w:
    case None{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case Some{B.Way{k, +e}}:
      turned(d, e, h)

def or_none(b: Bool, h: Yes(b)) -> Yes(b || False{}):
  match b:
    case True{}:
      {==}
    case False{}:
      h

def takes_go(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +d: Game.Rot, +belt: Bool, +item: M.Item, h: Yes(C.takes(B.Tile{b, x, y, rot, set, to, ls}, ts, d, belt, item))) -> Yes(K.feeds(H.raw(item), False{}, d, role_of(B.Tile{b, x, y, rot, set, to, ls}, ts))):
  match b:
    case B.Smelter{}:
      or_none(H.raw(item), h)
    case B.Node{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      span_takes(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}), H.raw(item), d, h)
    case B.Phase{}:
      span_takes(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}), H.raw(item), d, h)
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def takes_role(t: B.Tile, +ts: +List<B.Tile>, +d: Game.Rot, +belt: Bool, +item: M.Item, h: Yes(C.takes(t, ts, d, belt, item))) -> Yes(K.feeds(H.raw(item), False{}, d, role_of(t, ts))):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      takes_go(b, x, y, rot, set, to, ls, ts, d, belt, item, h)

# ---- Both together ----

def pair_go(raw: Bool, a: K.Role, +d: Game.Rot, b: K.Role, g: Yes(gives_ok(raw, a)), h: Yes(K.feeds(raw, False{}, d, b))) -> Yes(K.beside(raw, a, d, b)):
  match raw a b:
    case True{} K.Open{} K.Open{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Open{})), A.false_true(g))
    case True{} K.Open{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Idle{})), A.false_true(g))
    case True{} K.Open{} K.Oven{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Oven{})), A.false_true(g))
    case True{} K.Open{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Lift{})), A.false_true(g))
    case True{} K.Open{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.End{})), A.false_true(g))
    case True{} K.Open{} K.Link{e}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Link{e})), A.false_true(g))
    case True{} K.Open{} K.Any{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Any{})), A.false_true(g))
    case True{} K.Idle{} K.Open{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Open{})), A.false_true(g))
    case True{} K.Idle{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Idle{})), A.false_true(g))
    case True{} K.Idle{} K.Oven{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Oven{})), A.false_true(g))
    case True{} K.Idle{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Lift{})), A.false_true(g))
    case True{} K.Idle{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.End{})), A.false_true(g))
    case True{} K.Idle{} K.Link{e}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Link{e})), A.false_true(g))
    case True{} K.Idle{} K.Any{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Any{})), A.false_true(g))
    case True{} K.Oven{} K.Open{}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.Open{})), A.false_true(g))
    case True{} K.Oven{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.Idle{})), A.false_true(g))
    case True{} K.Oven{} K.Oven{}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.Oven{})), A.false_true(g))
    case True{} K.Oven{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.Lift{})), A.false_true(g))
    case True{} K.Oven{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.End{})), A.false_true(g))
    case True{} K.Oven{} K.Link{e}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.Link{e})), A.false_true(g))
    case True{} K.Oven{} K.Any{}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.Any{})), A.false_true(g))
    case True{} K.Lift{} K.Open{}:
      {==}
    case True{} K.Lift{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Lift{}, d, K.Idle{})), A.false_true(h))
    case True{} K.Lift{} K.Oven{}:
      {==}
    case True{} K.Lift{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Lift{}, d, K.Lift{})), A.false_true(h))
    case True{} K.Lift{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Lift{}, d, K.End{})), A.false_true(h))
    case True{} K.Lift{} K.Link{e}:
      h
    case True{} K.Lift{} K.Any{}:
      {==}
    case True{} K.End{} K.Open{}:
      {==}
    case True{} K.End{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.End{}, d, K.Idle{})), A.false_true(h))
    case True{} K.End{} K.Oven{}:
      {==}
    case True{} K.End{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.End{}, d, K.Lift{})), A.false_true(h))
    case True{} K.End{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.End{}, d, K.End{})), A.false_true(h))
    case True{} K.End{} K.Link{e}:
      h
    case True{} K.End{} K.Any{}:
      {==}
    case True{} K.Link{c} K.Open{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Open{})), A.false_true(g))
    case True{} K.Link{c} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Idle{})), A.false_true(g))
    case True{} K.Link{c} K.Oven{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Oven{})), A.false_true(g))
    case True{} K.Link{c} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Lift{})), A.false_true(g))
    case True{} K.Link{c} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.End{})), A.false_true(g))
    case True{} K.Link{c} K.Link{e}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Link{e})), A.false_true(g))
    case True{} K.Link{c} K.Any{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Any{})), A.false_true(g))
    case True{} K.Any{} K.Open{}:
      {==}
    case True{} K.Any{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Any{}, d, K.Idle{})), A.false_true(h))
    case True{} K.Any{} K.Oven{}:
      {==}
    case True{} K.Any{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Any{}, d, K.Lift{})), A.false_true(h))
    case True{} K.Any{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Any{}, d, K.End{})), A.false_true(h))
    case True{} K.Any{} K.Link{e}:
      {==}
    case True{} K.Any{} K.Any{}:
      {==}
    case False{} K.Open{} K.Open{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Open{})), A.false_true(g))
    case False{} K.Open{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Idle{})), A.false_true(g))
    case False{} K.Open{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Oven{})), A.false_true(g))
    case False{} K.Open{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Lift{})), A.false_true(g))
    case False{} K.Open{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.End{})), A.false_true(g))
    case False{} K.Open{} K.Link{e}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Link{e})), A.false_true(g))
    case False{} K.Open{} K.Any{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Any{})), A.false_true(g))
    case False{} K.Idle{} K.Open{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Open{})), A.false_true(g))
    case False{} K.Idle{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Idle{})), A.false_true(g))
    case False{} K.Idle{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Oven{})), A.false_true(g))
    case False{} K.Idle{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Lift{})), A.false_true(g))
    case False{} K.Idle{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.End{})), A.false_true(g))
    case False{} K.Idle{} K.Link{e}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Link{e})), A.false_true(g))
    case False{} K.Idle{} K.Any{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Any{})), A.false_true(g))
    case False{} K.Oven{} K.Open{}:
      {==}
    case False{} K.Oven{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Oven{}, d, K.Idle{})), A.false_true(h))
    case False{} K.Oven{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Oven{}, d, K.Oven{})), A.false_true(h))
    case False{} K.Oven{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Oven{}, d, K.Lift{})), A.false_true(h))
    case False{} K.Oven{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Oven{}, d, K.End{})), A.false_true(h))
    case False{} K.Oven{} K.Link{e}:
      h
    case False{} K.Oven{} K.Any{}:
      {==}
    case False{} K.Lift{} K.Open{}:
      {==}
    case False{} K.Lift{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Lift{}, d, K.Idle{})), A.false_true(h))
    case False{} K.Lift{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Lift{}, d, K.Oven{})), A.false_true(h))
    case False{} K.Lift{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Lift{}, d, K.Lift{})), A.false_true(h))
    case False{} K.Lift{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Lift{}, d, K.End{})), A.false_true(h))
    case False{} K.Lift{} K.Link{e}:
      h
    case False{} K.Lift{} K.Any{}:
      {==}
    case False{} K.End{} K.Open{}:
      {==}
    case False{} K.End{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.End{}, d, K.Idle{})), A.false_true(h))
    case False{} K.End{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.End{}, d, K.Oven{})), A.false_true(h))
    case False{} K.End{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.End{}, d, K.Lift{})), A.false_true(h))
    case False{} K.End{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.End{}, d, K.End{})), A.false_true(h))
    case False{} K.End{} K.Link{e}:
      h
    case False{} K.End{} K.Any{}:
      {==}
    case False{} K.Link{c} K.Open{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Open{})), A.false_true(g))
    case False{} K.Link{c} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Idle{})), A.false_true(g))
    case False{} K.Link{c} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Oven{})), A.false_true(g))
    case False{} K.Link{c} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Lift{})), A.false_true(g))
    case False{} K.Link{c} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.End{})), A.false_true(g))
    case False{} K.Link{c} K.Link{e}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Link{e})), A.false_true(g))
    case False{} K.Link{c} K.Any{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Any{})), A.false_true(g))
    case False{} K.Any{} K.Open{}:
      {==}
    case False{} K.Any{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Any{}, d, K.Idle{})), A.false_true(h))
    case False{} K.Any{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Any{}, d, K.Oven{})), A.false_true(h))
    case False{} K.Any{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Any{}, d, K.Lift{})), A.false_true(h))
    case False{} K.Any{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Any{}, d, K.End{})), A.false_true(h))
    case False{} K.Any{} K.Link{e}:
      {==}
    case False{} K.Any{} K.Any{}:
      {==}

# ---- Drawing from a smelter or a stack, and stacks ----

def drawn_lift(raw: Bool, +d: Game.Rot) -> Yes(K.beside(raw, K.Oven{}, d, K.Lift{})):
  {==}

def any_lift(raw: Bool) -> Yes(True{}):
  {==}

def draws_from(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +set2: Maybe<&2, M.Item>, +item: M.Item, h: Yes(C.drawn_by(B.Unloader{}, b, set2, item))) -> Yes(K.beside(raw, role_of(B.Tile{b, x, y, rot, set, to, ls}, ts), d, K.Lift{})):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Titanium{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Armored{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Plastanium{}:
      any_lift(raw)
    case B.Junction{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Bridge{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Phase{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Sorter{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Inverted{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Router{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Distributor{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Overflow{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Underflow{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Unloader{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Driver{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Driver{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))
    case B.Void{}:
      Empty.absurd(Yes(K.beside(raw, role_of(B.Tile{B.Void{}, x, y, rot, set, to, ls}, ts), d, K.Lift{})), A.false_true(h))

def draws_tile(p: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +set: Maybe<&2, M.Item>, +item: M.Item, h: Yes(C.drawn_by(B.Unloader{}, B.block_of(p), set, item))) -> Yes(K.beside(raw, role_of(p, ts), d, K.Lift{})):
  match p:
    case B.Tile{b, +x, +y, +rot, +s, +to, +ls}:
      draws_from(b, x, y, rot, s, to, ls, ts, raw, d, set, item, h)

def draws_go(by: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +item: M.Item, h: Yes(C.draws(B.block_of(p), B.Tile{by, x, y, rot, set, to, ls}, item))) -> Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{by, x, y, rot, set, to, ls}, ts))):
  match by:
    case B.Smelter{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Node{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Titanium{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Armored{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Plastanium{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Junction{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Bridge{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Phase{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Sorter{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Inverted{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Router{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Distributor{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Overflow{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Underflow{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Unloader{}:
      draws_tile(p, ts, raw, d, set, item, h)
    case B.Driver{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Driver{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Void{}:
      Empty.absurd(Yes(K.beside(raw, role_of(p, ts), d, role_of(B.Tile{B.Void{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))

def draws_role(+p: B.Tile, q: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +item: M.Item, h: Yes(C.draws(B.block_of(p), q, item))) -> Yes(K.beside(raw, role_of(p, ts), d, role_of(q, ts))):
  match q:
    case B.Tile{by, +x, +y, +rot, +set, +to, +ls}:
      draws_go(by, x, y, rot, set, to, ls, p, ts, raw, d, item, h)

# Not a node.
def live(k: K.Role) -> Bool:
  match k:
    case K.Idle{}:
      False{}
    case o:
      True{}

def full_any(raw: Bool, d: Game.Rot, b: K.Role, h: Yes(live(b))) -> Yes(K.beside(raw, K.Any{}, d, b)):
  match raw b:
    case True{} K.Open{}:
      {==}
    case True{} K.Idle{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case True{} K.Oven{}:
      {==}
    case True{} K.Lift{}:
      {==}
    case True{} K.End{}:
      {==}
    case True{} K.Link{e}:
      {==}
    case True{} K.Any{}:
      {==}
    case False{} K.Open{}:
      {==}
    case False{} K.Idle{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case False{} K.Oven{}:
      {==}
    case False{} K.Lift{}:
      {==}
    case False{} K.End{}:
      {==}
    case False{} K.Link{e}:
      {==}
    case False{} K.Any{}:
      {==}

def tray_go(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, h: Yes(B.stack_block(b))) -> {role_of(B.Tile{b, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}:
  match b:
    case B.Smelter{}:
      Empty.absurd({role_of(B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Node{}:
      Empty.absurd({role_of(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd({role_of(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Titanium{}:
      Empty.absurd({role_of(B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Armored{}:
      Empty.absurd({role_of(B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      Empty.absurd({role_of(B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Bridge{}:
      Empty.absurd({role_of(B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Phase{}:
      Empty.absurd({role_of(B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Sorter{}:
      Empty.absurd({role_of(B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Inverted{}:
      Empty.absurd({role_of(B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Router{}:
      Empty.absurd({role_of(B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Distributor{}:
      Empty.absurd({role_of(B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Overflow{}:
      Empty.absurd({role_of(B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Underflow{}:
      Empty.absurd({role_of(B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Unloader{}:
      Empty.absurd({role_of(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Driver{}:
      Empty.absurd({role_of(B.Tile{B.Driver{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Void{}:
      Empty.absurd({role_of(B.Tile{B.Void{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))

def tray_role(t: B.Tile, +ts: +List<B.Tile>, h: Yes(B.stack_block(B.block_of(t)))) -> {role_of(t, ts) == K.Any{} : K.Role}:
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      tray_go(b, x, y, rot, set, to, ls, ts, h)

# ---- At the ports ----

def out_role(raw: Bool, k: K.Role, r: Yes(Bool.not(raw)), s: Yes(live(k)), n: {k == K.Oven{} : K.Role} -> Empty, h: Yes(gives_ok(raw, k))) -> Yes(K.lets_out(k)):
  match k:
    case K.Open{}:
      {==}
    case K.Idle{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case K.Oven{}:
      Empty.absurd(Yes(False{}), n({==}))
    case K.Lift{}:
      {==}
    case K.End{}:
      {==}
    case K.Link{e}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case K.Any{}:
      {==}

def in_role(raw: Bool, d: Game.Rot, k: K.Role, n: {k == K.Oven{} : K.Role} -> Empty, h: Yes(K.feeds(raw, False{}, d, k))) -> Yes(K.lets_in(k)):
  match k:
    case K.Open{}:
      {==}
    case K.Idle{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case K.Oven{}:
      Empty.absurd(Yes(False{}), n({==}))
    case K.Lift{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case K.End{}:
      {==}
    case K.Link{e}:
      {==}
    case K.Any{}:
      {==}

def span_spans(w: Maybe<&2, B.Way>) -> Yes(K.spans(span_role(w))):
  match w:
    case None{}:
      {==}
    case Some{B.Way{k, d}}:
      {==}

def spans_go(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, h: Yes(C.is_span(b))) -> Yes(K.spans(role_of(B.Tile{b, x, y, rot, set, to, ls}, ts))):
  match b:
    case B.Smelter{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Node{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Titanium{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Armored{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Plastanium{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Junction{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Bridge{}:
      span_spans(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}))
    case B.Phase{}:
      span_spans(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}))
    case B.Sorter{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Inverted{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Router{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Distributor{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Overflow{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Underflow{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Unloader{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Driver{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Driver{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))
    case B.Void{}:
      Empty.absurd(Yes(K.spans(role_of(B.Tile{B.Void{}, x, y, rot, set, to, ls}, ts))), A.false_true(h))

def spans_role(t: B.Tile, +ts: +List<B.Tile>, h: Yes(C.is_span(B.block_of(t)))) -> Yes(K.spans(role_of(t, ts))):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      spans_go(b, x, y, rot, set, to, ls, ts, h)

def link_role_go(w: Maybe<&2, B.Way>, +k: Nat, +d: Game.Rot, e: {w == Some{B.Way{k, d}} : Maybe<&2, B.Way>}) -> {span_role(w) == K.Link{d} : K.Role}:
  Equal.cong(Maybe<&2, B.Way>, K.Role, z => span_role(z), w, Some{B.Way{k, d}}, e)

def links_go(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +k: Nat, +d: Game.Rot, s: Yes(C.is_span(b)), e: {B.link_way(ts, B.Tile{b, x, y, rot, set, to, ls}) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}) -> {role_of(B.Tile{b, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}:
  match b:
    case B.Smelter{}:
      Empty.absurd({role_of(B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Node{}:
      Empty.absurd({role_of(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Conveyor{}:
      Empty.absurd({role_of(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Titanium{}:
      Empty.absurd({role_of(B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Armored{}:
      Empty.absurd({role_of(B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Plastanium{}:
      Empty.absurd({role_of(B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Junction{}:
      Empty.absurd({role_of(B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Bridge{}:
      link_role_go(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}), k, d, e)
    case B.Phase{}:
      link_role_go(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}), k, d, e)
    case B.Sorter{}:
      Empty.absurd({role_of(B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Inverted{}:
      Empty.absurd({role_of(B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Router{}:
      Empty.absurd({role_of(B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Distributor{}:
      Empty.absurd({role_of(B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Overflow{}:
      Empty.absurd({role_of(B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Underflow{}:
      Empty.absurd({role_of(B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Unloader{}:
      Empty.absurd({role_of(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Driver{}:
      Empty.absurd({role_of(B.Tile{B.Driver{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))
    case B.Void{}:
      Empty.absurd({role_of(B.Tile{B.Void{}, x, y, rot, set, to, ls}, ts) == K.Link{d} : K.Role}, A.false_true(s))

def link_role(t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +d: Game.Rot, s: Yes(C.is_span(B.block_of(t))), e: {B.link_way(ts, t) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}) -> {role_of(t, ts) == K.Link{d} : K.Role}:
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      links_go(b, x, y, rot, set, to, ls, ts, k, d, s, e)

# ---- What stands on a free cell ----

def free_role(k: K.Role) -> K.Role:
  match k:
    case K.Open{}:
      K.Any{}
    case K.Idle{}:
      K.Any{}
    case K.Oven{}:
      K.Any{}
    case o:
      o

def span_free(w: Maybe<&2, B.Way>) -> {free_role(span_role(w)) == span_role(w) : K.Role}:
  match w:
    case None{}:
      {==}
    case Some{B.Way{k, d}}:
      {==}

def free_go(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, s: Yes(Bool.not(PF.smelts(b))), n: Yes(Bool.not(B.is_node(b)))) -> {free_role(role_of(B.Tile{b, x, y, rot, set, to, ls}, ts)) == role_of(B.Tile{b, x, y, rot, set, to, ls}, ts) : K.Role}:
  match b:
    case B.Smelter{}:
      Empty.absurd({free_role(role_of(B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ts)) == role_of(B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ts) : K.Role}, A.false_true(s))
    case B.Node{}:
      Empty.absurd({free_role(role_of(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts)) == role_of(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts) : K.Role}, A.false_true(n))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      span_free(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}))
    case B.Phase{}:
      span_free(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}))
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def free_same(t: B.Tile, +ts: +List<B.Tile>, s: Yes(Bool.not(PF.sm(t))), n: Yes(Bool.not(PF.nd(t)))) -> {free_role(role_of(t, ts)) == role_of(t, ts) : K.Role}:
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      free_go(b, x, y, rot, set, to, ls, ts, s, n)

def sm_go(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, h: Yes(PF.smelts(b))) -> {role_of(B.Tile{b, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({role_of(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd({role_of(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Titanium{}:
      Empty.absurd({role_of(B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Armored{}:
      Empty.absurd({role_of(B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Plastanium{}:
      Empty.absurd({role_of(B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Junction{}:
      Empty.absurd({role_of(B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Bridge{}:
      Empty.absurd({role_of(B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Phase{}:
      Empty.absurd({role_of(B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Sorter{}:
      Empty.absurd({role_of(B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Inverted{}:
      Empty.absurd({role_of(B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Router{}:
      Empty.absurd({role_of(B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Distributor{}:
      Empty.absurd({role_of(B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Overflow{}:
      Empty.absurd({role_of(B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Underflow{}:
      Empty.absurd({role_of(B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Unloader{}:
      Empty.absurd({role_of(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Driver{}:
      Empty.absurd({role_of(B.Tile{B.Driver{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))
    case B.Void{}:
      Empty.absurd({role_of(B.Tile{B.Void{}, x, y, rot, set, to, ls}, ts) == K.Oven{} : K.Role}, A.false_true(h))

def sm_role(t: B.Tile, +ts: +List<B.Tile>, h: Yes(PF.sm(t))) -> {role_of(t, ts) == K.Oven{} : K.Role}:
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      sm_go(b, x, y, rot, set, to, ls, ts, h)

def sizes(b: B.Block) -> {B.size(b) == 1n : Nat} | ({B.size(b) == 2n : Nat} | {B.size(b) == 3n : Nat}):
  match b:
    case B.Smelter{}:
      Inr{Inl{{==}}}
    case B.Node{}:
      Inl{{==}}
    case B.Conveyor{}:
      Inl{{==}}
    case B.Titanium{}:
      Inl{{==}}
    case B.Armored{}:
      Inl{{==}}
    case B.Plastanium{}:
      Inl{{==}}
    case B.Junction{}:
      Inl{{==}}
    case B.Bridge{}:
      Inl{{==}}
    case B.Phase{}:
      Inl{{==}}
    case B.Sorter{}:
      Inl{{==}}
    case B.Inverted{}:
      Inl{{==}}
    case B.Router{}:
      Inl{{==}}
    case B.Distributor{}:
      Inr{Inl{{==}}}
    case B.Overflow{}:
      Inl{{==}}
    case B.Underflow{}:
      Inl{{==}}
    case B.Unloader{}:
      Inl{{==}}
    case B.Driver{}:
      Inr{Inr{{==}}}
    case B.Void{}:
      Inl{{==}}

def sm_size(b: B.Block, h: Yes(PF.smelts(b))) -> {B.size(b) == 2n : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({B.size(B.Node{}) == 2n : Nat}, A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd({B.size(B.Conveyor{}) == 2n : Nat}, A.false_true(h))
    case B.Titanium{}:
      Empty.absurd({B.size(B.Titanium{}) == 2n : Nat}, A.false_true(h))
    case B.Armored{}:
      Empty.absurd({B.size(B.Armored{}) == 2n : Nat}, A.false_true(h))
    case B.Plastanium{}:
      Empty.absurd({B.size(B.Plastanium{}) == 2n : Nat}, A.false_true(h))
    case B.Junction{}:
      Empty.absurd({B.size(B.Junction{}) == 2n : Nat}, A.false_true(h))
    case B.Bridge{}:
      Empty.absurd({B.size(B.Bridge{}) == 2n : Nat}, A.false_true(h))
    case B.Phase{}:
      Empty.absurd({B.size(B.Phase{}) == 2n : Nat}, A.false_true(h))
    case B.Sorter{}:
      Empty.absurd({B.size(B.Sorter{}) == 2n : Nat}, A.false_true(h))
    case B.Inverted{}:
      Empty.absurd({B.size(B.Inverted{}) == 2n : Nat}, A.false_true(h))
    case B.Router{}:
      Empty.absurd({B.size(B.Router{}) == 2n : Nat}, A.false_true(h))
    case B.Distributor{}:
      Empty.absurd({B.size(B.Distributor{}) == 2n : Nat}, A.false_true(h))
    case B.Overflow{}:
      Empty.absurd({B.size(B.Overflow{}) == 2n : Nat}, A.false_true(h))
    case B.Underflow{}:
      Empty.absurd({B.size(B.Underflow{}) == 2n : Nat}, A.false_true(h))
    case B.Unloader{}:
      Empty.absurd({B.size(B.Unloader{}) == 2n : Nat}, A.false_true(h))
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == 2n : Nat}, A.false_true(h))
    case B.Void{}:
      Empty.absurd({B.size(B.Void{}) == 2n : Nat}, A.false_true(h))

def two_go(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, s: Yes(Bool.not(PF.smelts(b))), h: Yes(Nat.is_eq(B.size(b), 2n))) -> {role_of(B.Tile{b, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}:
  match b:
    case B.Smelter{}:
      Empty.absurd({role_of(B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(s))
    case B.Node{}:
      Empty.absurd({role_of(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd({role_of(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Titanium{}:
      Empty.absurd({role_of(B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Armored{}:
      Empty.absurd({role_of(B.Tile{B.Armored{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Plastanium{}:
      Empty.absurd({role_of(B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Junction{}:
      Empty.absurd({role_of(B.Tile{B.Junction{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Bridge{}:
      Empty.absurd({role_of(B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Phase{}:
      Empty.absurd({role_of(B.Tile{B.Phase{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Sorter{}:
      Empty.absurd({role_of(B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Inverted{}:
      Empty.absurd({role_of(B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Router{}:
      Empty.absurd({role_of(B.Tile{B.Router{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      Empty.absurd({role_of(B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Underflow{}:
      Empty.absurd({role_of(B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Unloader{}:
      Empty.absurd({role_of(B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Driver{}:
      Empty.absurd({role_of(B.Tile{B.Driver{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))
    case B.Void{}:
      Empty.absurd({role_of(B.Tile{B.Void{}, x, y, rot, set, to, ls}, ts) == K.Any{} : K.Role}, A.false_true(h))

def two_role(t: B.Tile, +ts: +List<B.Tile>, s: Yes(Bool.not(PF.sm(t))), h: Yes(Nat.is_eq(B.size(B.block_of(t)), 2n))) -> {role_of(t, ts) == K.Any{} : K.Role}:
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      two_go(b, x, y, rot, set, to, ls, ts, s, h)
