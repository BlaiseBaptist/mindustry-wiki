import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCheck.bend as V
import ./LastGive.bend as I
import ./LastPlace.bend as G
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# What a block of the design takes, its kind takes on the strip, and holds it as the block does.

def back_swap(a: Game.Rot, b: Game.Rot) -> {P.same_rot(a, B.back(b)) == P.same_rot(B.back(a), b) : Bool}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      {==}
    case Game.East{} Game.West{}:
      {==}
    case Game.East{} Game.South{}:
      {==}
    case Game.North{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      {==}
    case Game.North{} Game.South{}:
      {==}
    case Game.West{} Game.East{}:
      {==}
    case Game.West{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      {==}
    case Game.South{} Game.East{}:
      {==}
    case Game.South{} Game.North{}:
      {==}
    case Game.South{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}

# The strip refuses from ahead what the block refuses from ahead.
def back_tn(+t: G.Turn, +r: Game.Rot, +o: Game.Rot) -> {K.rot(G.tn(t, r), K.back(G.tn(t, o))) == P.same_rot(B.back(o), r) : Bool}:
  %Equal.sym(Game.Rot, K.back(G.tn(t, o)), G.tn(t, B.back(o)), I.back_tn(t, o)) : {K.rot(G.tn(t, r), _) == P.same_rot(B.back(o), r) : Bool}
  I.rot_tn(t, r, B.back(o))

def fore_tn(+t: G.Turn, +r: Game.Rot, +o: Game.Rot, h: M.Yes(Bool.not(P.same_rot(o, B.back(r))))) -> M.Yes(Bool.not(K.rot(G.tn(t, r), K.back(G.tn(t, o))))):
  %Equal.sym(Bool, K.rot(G.tn(t, r), K.back(G.tn(t, o))), P.same_rot(B.back(o), r), back_tn(t, r, o)) : M.Yes(Bool.not(_))
  %back_swap(o, r) : M.Yes(Bool.not(_))
  h

# Where the item stands afterwards: sorters and gates, junctions, other blocks.
def at_gate(+t: G.Turn, +j: Nat, +o: Game.Rot, +n: Nat, +i: Nat, +d: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.Stop{j, o, 1n+n}, C.Stop{i, d, m})), +l: M.Yes(Nat.is_le(m, 2n))) -> M.Yes(K.rot(G.tn(t, o), G.tn(t, d)) && (Nat.is_lt(n, 2n) && Nat.is_eq(1n+n, m))):
  +r = {M.right(Nat.is_eq(j, i), P.same_rot(o, d) && Nat.is_eq(1n+n, m), a) : M.Yes(P.same_rot(o, d) && Nat.is_eq(1n+n, m))}
  +e = {M.right(P.same_rot(o, d), Nat.is_eq(1n+n, m), r) : M.Yes(Nat.is_eq(1n+n, m))}
  M.joined(K.rot(G.tn(t, o), G.tn(t, d)), Nat.is_lt(n, 2n) && Nat.is_eq(1n+n, m), I.to_yes(K.rot(G.tn(t, o), G.tn(t, d)), P.same_rot(d, o), I.rot_tn(t, o, d), I.to_yes(P.same_rot(d, o), P.same_rot(o, d), I.rot_flip(d, o), M.left(P.same_rot(o, d), Nat.is_eq(1n+n, m), r))),
    M.joined(Nat.is_lt(n, 2n), Nat.is_eq(1n+n, m), Equal.trans(Bool, Nat.is_lt(n, 2n), Nat.is_le(1n+n, 2n), True{}, A.lt_succ_le(n, 2n), (%Equal.sym(Nat, 1n+n, m, C.nat_true(1n+n, m, e)) : M.Yes(Nat.is_le(_, 2n))
      l)), e))

def is_zero(m: Nat, h: M.Yes(Nat.is_eq(0n, m))) -> M.Yes(K.zero(m)):
  match m:
    case 0n:
      {==}
    case 1n+k:
      h

def at_cross(+t: G.Turn, +j: Nat, +o: Game.Rot, +i: Nat, +d: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.Stop{j, o, 0n}, C.Stop{i, d, m}))) -> M.Yes(K.rot(G.tn(t, o), G.tn(t, d)) && K.zero(m)):
  +r = {M.right(Nat.is_eq(j, i), P.same_rot(o, d) && Nat.is_eq(0n, m), a) : M.Yes(P.same_rot(o, d) && Nat.is_eq(0n, m))}
  M.joined(K.rot(G.tn(t, o), G.tn(t, d)), K.zero(m), I.to_yes(K.rot(G.tn(t, o), G.tn(t, d)), P.same_rot(d, o), I.rot_tn(t, o, d), I.to_yes(P.same_rot(d, o), P.same_rot(o, d), I.rot_flip(d, o), M.left(P.same_rot(o, d), Nat.is_eq(0n, m), r))),
    is_zero(m, M.right(P.same_rot(o, d), Nat.is_eq(0n, m), r)))

def at_rest(+j: Nat, +i: Nat, +d: Game.Rot, m: Nat, +a: M.Yes(C.same_stop(C.Stop{j, Game.East{}, 0n}, C.Stop{i, d, m}))) -> M.Yes(K.east(Game.East{}, m)):
  match m:
    case 0n:
      {==}
    case 1n+k:
      M.right(P.same_rot(Game.East{}, d), False{}, M.right(Nat.is_eq(j, i), P.same_rot(Game.East{}, d) && False{}, a))

def tray_takes(b: Bool, +r: Game.Rot, +x: Game.Rot, +n: Nat, +m: Nat, +port: Bool, h: M.Yes(b), +e: M.Yes(K.east(Game.East{}, m))) -> M.Yes(K.takes(W.tray_if(b, r), x, True{}, port) && K.holds(W.tray_if(b, r), x, n, Game.East{}, m)):
  match b:
    case True{}:
      e
    case False{}:
      Empty.absurd(M.Yes(K.takes(W.tray_if(False{}, r), x, True{}, port) && K.holds(W.tray_if(False{}, r), x, n, Game.East{}, m)), M.clash(h))

def link_takes(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +k: Nat, +o: Game.Rot, +n: Nat, +m: Nat, +h: M.Yes(B.not_ahead(w, o)), +e: M.Yes(K.east(Game.East{}, m))) -> M.Yes(K.ask(K.Take{G.tn(G.turn_of(g), o), n, Game.East{}, m}, W.link_kind(w, g, lx, ly, ts, k))):
  match w:
    case None{}:
      Empty.absurd(M.Yes(K.ask(K.Take{G.tn(G.turn_of(g), o), n, Game.East{}, m}, W.link_kind(None{}, g, lx, ly, ts, k))), M.clash(h))
    case Some{B.Way{+j, +d}}:
      M.joined(Bool.not(K.rot(G.tn(G.turn_of(g), d), K.back(G.tn(G.turn_of(g), o)))), K.east(Game.East{}, m), (%Equal.sym(Bool, K.rot(G.tn(G.turn_of(g), d), K.back(G.tn(G.turn_of(g), o))), P.same_rot(B.back(o), d), back_tn(G.turn_of(g), d, o)) : M.Yes(Bool.not(_))
        h), e)

def link_enters(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +k: Nat, +x: Game.Rot, +m: Nat, +e: M.Yes(K.east(Game.East{}, m))) -> M.Yes(K.ask(K.Enter{x, Game.East{}, m}, W.link_kind(w, g, lx, ly, ts, k))):
  match w:
    case None{}:
      e
    case Some{B.Way{j, d}}:
      e

# Block k takes item i that moves in o, and holds it at the stop: so does its kind.
def takes_ok(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +i: K.Item, +o: Game.Rot, +n: Nat, +belt: Bool, +j: Nat, +v: Nat, +d: Game.Rot, +e: Nat, +no: {W.is_oven(B.block_of(t)) == False{} : Bool}, +nv: {C.is_void(B.block_of(t)) == False{} : Bool}, +c: M.Yes(C.can(B.block_of(t), t, ts, k, W.item_of(i))), +l: M.Yes(Nat.is_le(e, 2n)),
    +a: M.Yes(C.same_stop(C.arrive(B.block_of(t), j, o, n), C.Stop{v, d, e})), +h: M.Yes(CL.takes(t, ts, o, belt, W.item_of(i)))) -> M.Yes(K.ask(K.Take{G.tn(G.turn_of(g), o), n, W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), e}, W.kind(t, k, g, lx, ly, ts, m))):
  match t:
    case B.Tile{b, +x, +y, +r, +s, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(M.Yes(K.ask(K.Take{G.tn(G.turn_of(g), o), n, W.dir_if(W.steers(B.Smelter{}), G.tn(G.turn_of(g), d)), e}, W.kind(B.Tile{B.Smelter{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(Equal.sym(Bool, True{}, False{}, no)))
        case B.Node{}:
          Empty.absurd(M.Yes(K.ask(K.Take{G.tn(G.turn_of(g), o), n, W.dir_if(W.steers(B.Node{}), G.tn(G.turn_of(g), d)), e}, W.kind(B.Tile{B.Node{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(h))
        case B.Conveyor{}:
          M.joined(Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o)))), K.east(Game.East{}, e), fore_tn(G.turn_of(g), r, o, h), at_rest(j, v, d, e, a))
        case B.Titanium{}:
          M.joined(Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o)))), K.east(Game.East{}, e), fore_tn(G.turn_of(g), r, o, h), at_rest(j, v, d, e, a))
        case B.Armored{}:
          M.joined(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)) || Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o)))), K.east(Game.East{}, e), C.or_do(P.same_rot(o, r), belt && Bool.not(P.same_rot(o, B.back(r))), M.Yes(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)) || Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o))))), h,
            +y1 => C.or_l(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o)))), I.to_yes(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), P.same_rot(o, r), I.rot_tn(G.turn_of(g), r, o), y1)),
            +y1 => C.or_r(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o)))), fore_tn(G.turn_of(g), r, o, M.right(belt, Bool.not(P.same_rot(o, B.back(r))), y1)))), at_rest(j, v, d, e, a))
        case B.Plastanium{}:
          tray_takes(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o), n, e, False{}, h, at_rest(j, v, d, e, a))
        case B.Junction{}:
          at_cross(G.turn_of(g), j, o, v, d, e, a)
        case B.Bridge{}:
          link_takes(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, s, to, ls}), g, lx, ly, ts, m, o, n, e, h, at_rest(j, v, d, e, a))
        case B.Phase{}:
          link_takes(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, s, to, ls}), g, lx, ly, ts, m, o, n, e, h, at_rest(j, v, d, e, a))
        case B.Sorter{}:
          at_gate(G.turn_of(g), j, o, n, v, d, e, a, l)
        case B.Inverted{}:
          at_gate(G.turn_of(g), j, o, n, v, d, e, a, l)
        case B.Router{}:
          at_rest(j, v, d, e, a)
        case B.Distributor{}:
          at_rest(j, v, d, e, a)
        case B.Overflow{}:
          at_gate(G.turn_of(g), j, o, n, v, d, e, a, l)
        case B.Underflow{}:
          at_gate(G.turn_of(g), j, o, n, v, d, e, a, l)
        case B.Unloader{}:
          Empty.absurd(M.Yes(K.ask(K.Take{G.tn(G.turn_of(g), o), n, W.dir_if(W.steers(B.Unloader{}), G.tn(G.turn_of(g), d)), e}, W.kind(B.Tile{B.Unloader{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(h))
        case B.Driver{}:
          Empty.absurd(M.Yes(K.ask(K.Take{G.tn(G.turn_of(g), o), n, W.dir_if(W.steers(B.Driver{}), G.tn(G.turn_of(g), d)), e}, W.kind(B.Tile{B.Driver{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(h))
        case B.Void{}:
          Empty.absurd(M.Yes(K.ask(K.Take{G.tn(G.turn_of(g), o), n, W.dir_if(W.steers(B.Void{}), G.tn(G.turn_of(g), d)), e}, W.kind(B.Tile{B.Void{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(Equal.sym(Bool, True{}, False{}, nv)))

# Block k takes item i that moves in o from an inlet, and holds it at the stop: so does its kind.
def enters_ok(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +i: K.Item, +o: Game.Rot, +j: Nat, +v: Nat, +d: Game.Rot, +e: Nat, +no: {W.is_oven(B.block_of(t)) == False{} : Bool}, +nv: {C.is_void(B.block_of(t)) == False{} : Bool}, +c: M.Yes(C.can(B.block_of(t), t, ts, k, W.item_of(i))), +l: M.Yes(Nat.is_le(e, 2n)),
    +a: M.Yes(C.same_stop(C.arrive(B.block_of(t), j, o, 0n), C.Stop{v, d, e})), +h: M.Yes(C.is_span(B.block_of(t)) || CL.takes(t, ts, o, True{}, W.item_of(i)))) -> M.Yes(K.ask(K.Enter{G.tn(G.turn_of(g), o), W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), e}, W.kind(t, k, g, lx, ly, ts, m))):
  match t:
    case B.Tile{b, +x, +y, +r, +s, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(M.Yes(K.ask(K.Enter{G.tn(G.turn_of(g), o), W.dir_if(W.steers(B.Smelter{}), G.tn(G.turn_of(g), d)), e}, W.kind(B.Tile{B.Smelter{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(Equal.sym(Bool, True{}, False{}, no)))
        case B.Node{}:
          Empty.absurd(M.Yes(K.ask(K.Enter{G.tn(G.turn_of(g), o), W.dir_if(W.steers(B.Node{}), G.tn(G.turn_of(g), d)), e}, W.kind(B.Tile{B.Node{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(h))
        case B.Conveyor{}:
          M.joined(Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o)))), K.east(Game.East{}, e), fore_tn(G.turn_of(g), r, o, h), at_rest(j, v, d, e, a))
        case B.Titanium{}:
          M.joined(Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o)))), K.east(Game.East{}, e), fore_tn(G.turn_of(g), r, o, h), at_rest(j, v, d, e, a))
        case B.Armored{}:
          M.joined(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)) || Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o)))), K.east(Game.East{}, e), C.or_do(P.same_rot(o, r), True{} && Bool.not(P.same_rot(o, B.back(r))), M.Yes(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)) || Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o))))), h,
            +y1 => C.or_l(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o)))), I.to_yes(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), P.same_rot(o, r), I.rot_tn(G.turn_of(g), r, o), y1)),
            +y1 => C.or_r(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), Bool.not(K.rot(G.tn(G.turn_of(g), r), K.back(G.tn(G.turn_of(g), o)))), fore_tn(G.turn_of(g), r, o, M.right(True{}, Bool.not(P.same_rot(o, B.back(r))), y1)))), at_rest(j, v, d, e, a))
        case B.Plastanium{}:
          tray_takes(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o), 0n, e, True{}, h, at_rest(j, v, d, e, a))
        case B.Junction{}:
          at_cross(G.turn_of(g), j, o, v, d, e, a)
        case B.Bridge{}:
          link_enters(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, s, to, ls}), g, lx, ly, ts, m, G.tn(G.turn_of(g), o), e, at_rest(j, v, d, e, a))
        case B.Phase{}:
          link_enters(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, s, to, ls}), g, lx, ly, ts, m, G.tn(G.turn_of(g), o), e, at_rest(j, v, d, e, a))
        case B.Sorter{}:
          at_gate(G.turn_of(g), j, o, 0n, v, d, e, a, l)
        case B.Inverted{}:
          at_gate(G.turn_of(g), j, o, 0n, v, d, e, a, l)
        case B.Router{}:
          at_rest(j, v, d, e, a)
        case B.Distributor{}:
          at_rest(j, v, d, e, a)
        case B.Overflow{}:
          at_gate(G.turn_of(g), j, o, 0n, v, d, e, a, l)
        case B.Underflow{}:
          at_gate(G.turn_of(g), j, o, 0n, v, d, e, a, l)
        case B.Unloader{}:
          Empty.absurd(M.Yes(K.ask(K.Enter{G.tn(G.turn_of(g), o), W.dir_if(W.steers(B.Unloader{}), G.tn(G.turn_of(g), d)), e}, W.kind(B.Tile{B.Unloader{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(h))
        case B.Driver{}:
          Empty.absurd(M.Yes(K.ask(K.Enter{G.tn(G.turn_of(g), o), W.dir_if(W.steers(B.Driver{}), G.tn(G.turn_of(g), d)), e}, W.kind(B.Tile{B.Driver{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(h))
        case B.Void{}:
          Empty.absurd(M.Yes(K.ask(K.Enter{G.tn(G.turn_of(g), o), W.dir_if(W.steers(B.Void{}), G.tn(G.turn_of(g), d)), e}, W.kind(B.Tile{B.Void{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(Equal.sym(Bool, True{}, False{}, nv)))

