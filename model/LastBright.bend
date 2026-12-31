import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Flow.bend as Fl
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastFire.bend as F
import ./LastHeld.bend as HE
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastSeat.bend as S
import ./LastShape.bend as N
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as Y
import ./LastTreesA.bend as TA
import ./LastTreesB.bend as TB
import ./LastTreesC.bend as TC
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./LastWorks.bend as WO
import ./Machine.bend as M
import ./NodeCell.bend as NC
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Reach.bend as Re
import ./ReachPrint.bend as RP
import ./Served.bend as Se
import ./SharedSize.bend as SS
import ./TapGiven.bend as TG
import ./Yield.bend as Yi

# A node of the print lights each smelter of the strip, and it stands on one of the tiles the trees allow for it.

def lamps(t: N.Ten) -> +List<+List<Nat>>:
  match t:
    case N.ASwap{}:
      TA.lamps()
    case N.BSwap{}:
      TB.lamps()
    case N.CSwap{}:
      TC.lamps()
    case N.BSpin{}:
      TB.lamps()
    case N.ASpin{}:
      TA.lamps()
    case N.ASame{}:
      TA.lamps()
    case N.BSame{}:
      TB.lamps()
    case N.CSame{}:
      TC.lamps()
    case N.BFlip{}:
      TB.lamps()
    case N.AFlip{}:
      TA.lamps()

def as_spot(c: G.Cell) -> SS.Cell:
  match c:
    case G.Cell{i, j}:
      SS.Cell{i, j}

def some_of(js: +List<Nat>, +ls: +List<Nat>) -> Bool:
  match js:
    case Nil{}:
      False{}
    case Con{j, r}:
      G.has_no(ls, j) || some_of(r, ls)

# Each place for a block of one tile that is near the smelter at c has its tile on the list.
def seats_lit(ps: +List<G.Seat>, +c: SS.Cell, +ls: +List<Nat>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      (Bool.not(Nat.is_eq(G.size_of(p), 1n) && NC.near(as_spot(G.at_of(p)), c)) || some_of(G.js_of(p), ls)) && seats_lit(r, c, ls)

def lit_ok(t: N.Ten, q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n))) -> M.Yes(seats_lit(G.seats_of(N.frame(t)), WO.spot(t, q), K.lamps(lamps(t), q))):
  match t q:
    case N.ASwap{} 0n:
      {==}
    case N.ASwap{} 1n:
      {==}
    case N.ASwap{} 2n:
      {==}
    case N.ASwap{} 3n:
      {==}
    case N.ASwap{} 4n++m:
      Empty.absurd(M.Yes(seats_lit(G.seats_of(N.frame(N.ASwap{})), WO.spot(N.ASwap{}, 4n+m), K.lamps(lamps(N.ASwap{}), 4n+m))), V.none_below(m, lt))
    case N.BSwap{} 0n:
      {==}
    case N.BSwap{} 1n:
      {==}
    case N.BSwap{} 2n:
      {==}
    case N.BSwap{} 3n:
      {==}
    case N.BSwap{} 4n++m:
      Empty.absurd(M.Yes(seats_lit(G.seats_of(N.frame(N.BSwap{})), WO.spot(N.BSwap{}, 4n+m), K.lamps(lamps(N.BSwap{}), 4n+m))), V.none_below(m, lt))
    case N.CSwap{} 0n:
      {==}
    case N.CSwap{} 1n:
      {==}
    case N.CSwap{} 2n:
      {==}
    case N.CSwap{} 3n:
      {==}
    case N.CSwap{} 4n++m:
      Empty.absurd(M.Yes(seats_lit(G.seats_of(N.frame(N.CSwap{})), WO.spot(N.CSwap{}, 4n+m), K.lamps(lamps(N.CSwap{}), 4n+m))), V.none_below(m, lt))
    case N.BSpin{} 0n:
      {==}
    case N.BSpin{} 1n:
      {==}
    case N.BSpin{} 2n:
      {==}
    case N.BSpin{} 3n:
      {==}
    case N.BSpin{} 4n++m:
      Empty.absurd(M.Yes(seats_lit(G.seats_of(N.frame(N.BSpin{})), WO.spot(N.BSpin{}, 4n+m), K.lamps(lamps(N.BSpin{}), 4n+m))), V.none_below(m, lt))
    case N.ASpin{} 0n:
      {==}
    case N.ASpin{} 1n:
      {==}
    case N.ASpin{} 2n:
      {==}
    case N.ASpin{} 3n:
      {==}
    case N.ASpin{} 4n++m:
      Empty.absurd(M.Yes(seats_lit(G.seats_of(N.frame(N.ASpin{})), WO.spot(N.ASpin{}, 4n+m), K.lamps(lamps(N.ASpin{}), 4n+m))), V.none_below(m, lt))
    case N.ASame{} 0n:
      {==}
    case N.ASame{} 1n:
      {==}
    case N.ASame{} 2n:
      {==}
    case N.ASame{} 3n:
      {==}
    case N.ASame{} 4n++m:
      Empty.absurd(M.Yes(seats_lit(G.seats_of(N.frame(N.ASame{})), WO.spot(N.ASame{}, 4n+m), K.lamps(lamps(N.ASame{}), 4n+m))), V.none_below(m, lt))
    case N.BSame{} 0n:
      {==}
    case N.BSame{} 1n:
      {==}
    case N.BSame{} 2n:
      {==}
    case N.BSame{} 3n:
      {==}
    case N.BSame{} 4n++m:
      Empty.absurd(M.Yes(seats_lit(G.seats_of(N.frame(N.BSame{})), WO.spot(N.BSame{}, 4n+m), K.lamps(lamps(N.BSame{}), 4n+m))), V.none_below(m, lt))
    case N.CSame{} 0n:
      {==}
    case N.CSame{} 1n:
      {==}
    case N.CSame{} 2n:
      {==}
    case N.CSame{} 3n:
      {==}
    case N.CSame{} 4n++m:
      Empty.absurd(M.Yes(seats_lit(G.seats_of(N.frame(N.CSame{})), WO.spot(N.CSame{}, 4n+m), K.lamps(lamps(N.CSame{}), 4n+m))), V.none_below(m, lt))
    case N.BFlip{} 0n:
      {==}
    case N.BFlip{} 1n:
      {==}
    case N.BFlip{} 2n:
      {==}
    case N.BFlip{} 3n:
      {==}
    case N.BFlip{} 4n++m:
      Empty.absurd(M.Yes(seats_lit(G.seats_of(N.frame(N.BFlip{})), WO.spot(N.BFlip{}, 4n+m), K.lamps(lamps(N.BFlip{}), 4n+m))), V.none_below(m, lt))
    case N.AFlip{} 0n:
      {==}
    case N.AFlip{} 1n:
      {==}
    case N.AFlip{} 2n:
      {==}
    case N.AFlip{} 3n:
      {==}
    case N.AFlip{} 4n++m:
      Empty.absurd(M.Yes(seats_lit(G.seats_of(N.frame(N.AFlip{})), WO.spot(N.AFlip{}, 4n+m), K.lamps(lamps(N.AFlip{}), 4n+m))), V.none_below(m, lt))

def lit_got(+b: G.Seat, +c: SS.Cell, +ls: +List<Nat>, +h: M.Yes(Bool.not(Nat.is_eq(G.size_of(b), 1n) && NC.near(as_spot(G.at_of(b)), c)) || some_of(G.js_of(b), ls)), +o: {G.size_of(b) == 1n : Nat}, +n: M.Yes(NC.near(as_spot(G.at_of(b)), c))) -> M.Yes(some_of(G.js_of(b), ls)):
  TG.imply(Nat.is_eq(G.size_of(b), 1n) && NC.near(as_spot(G.at_of(b)), c), some_of(G.js_of(b), ls), h, M.joined(Nat.is_eq(G.size_of(b), 1n), NC.near(as_spot(G.at_of(b)), c), A.is_eq_of_eq(G.size_of(b), 1n, o), n))

def seat_lit(ps: +List<G.Seat>, +p: G.Seat, +c: SS.Cell, +ls: +List<Nat>, w: S.SeatIn(ps, p), +h: M.Yes(seats_lit(ps, c, ls)), +o: {G.size_of(p) == 1n : Nat}, +n: M.Yes(NC.near(as_spot(G.at_of(p)), c))) -> M.Yes(some_of(G.js_of(p), ls)):
  match ps w:
    case Nil{} w:
      Empty.absurd(M.Yes(some_of(G.js_of(p), ls)), w)
    case Con{+b, +r} Inl{+e}:
      (%e : M.Yes(some_of(G.js_of(_), ls))
        lit_got(b, c, ls, M.left(Bool.not(Nat.is_eq(G.size_of(b), 1n) && NC.near(as_spot(G.at_of(b)), c)) || some_of(G.js_of(b), ls), seats_lit(r, c, ls), h), (%Equal.sym(G.Seat, b, p, e) : {G.size_of(_) == 1n : Nat}
          o), (%Equal.sym(G.Seat, b, p, e) : M.Yes(NC.near(as_spot(G.at_of(_)), c))
          n)))
    case Con{+b, +r} Inr{v}:
      seat_lit(r, p, c, ls, v, M.right(Bool.not(Nat.is_eq(G.size_of(b), 1n) && NC.near(as_spot(G.at_of(b)), c)) || some_of(G.js_of(b), ls), seats_lit(r, c, ls), h), o, n)

# ---- The node ----

def Lit(-ts: +List<B.Tile>, -w: B.Tile) -> Type:
  &k:Nat -> (&u:B.Tile -> (C.At(ts, k, u) & M.Yes(Re.lights(u, w))))

def lit_more(+u: B.Tile, +r: +List<B.Tile>, +w: B.Tile, h: Lit(r, w)) -> Lit(u <> r, w):
  (k, a) = h
  (1n+k, a)

def lit_of(ts: +List<B.Tile>, +w: B.Tile, +h: M.Yes(Re.some_node(ts, w))) -> Lit(ts, w):
  match ts:
    case Nil{}:
      Empty.absurd(Lit(Nil{}, w), M.clash(h))
    case Con{+u, +r}:
      C.or_do(Re.lights(u, w), Re.some_node(r, w), Lit(u <> r, w), h, +z => (0n, (u, ({==}, z))), +z => lit_more(u, r, w, lit_of(r, w, z)))

def node_kind(b: B.Block, +n: M.Yes(B.is_node(b)), +v: E.Env, +k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>) -> M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{b, x, y, r, it, to, ls}, k))):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Smelter{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Conveyor{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Titanium{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Titanium{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Armored{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Armored{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Plastanium{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Junction{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Junction{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Bridge{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Bridge{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Phase{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Phase{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Sorter{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Sorter{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Inverted{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Inverted{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Router{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Router{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Distributor{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Distributor{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Overflow{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Overflow{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Underflow{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Underflow{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Unloader{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Unloader{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Driver{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Driver{}, x, y, r, it, to, ls}, k))), M.clash(n))
    case B.Void{}:
      Empty.absurd(M.Yes(K.ask(K.Dead{}, E.kind(v, B.Tile{B.Void{}, x, y, r, it, to, ls}, k))), M.clash(n))

def node_one(b: B.Block, +n: M.Yes(B.is_node(b))) -> {B.size(b) == 1n : Nat}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.size(B.Smelter{}) == 1n : Nat}, M.clash(n))
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      Empty.absurd({B.size(B.Conveyor{}) == 1n : Nat}, M.clash(n))
    case B.Titanium{}:
      Empty.absurd({B.size(B.Titanium{}) == 1n : Nat}, M.clash(n))
    case B.Armored{}:
      Empty.absurd({B.size(B.Armored{}) == 1n : Nat}, M.clash(n))
    case B.Plastanium{}:
      Empty.absurd({B.size(B.Plastanium{}) == 1n : Nat}, M.clash(n))
    case B.Junction{}:
      Empty.absurd({B.size(B.Junction{}) == 1n : Nat}, M.clash(n))
    case B.Bridge{}:
      Empty.absurd({B.size(B.Bridge{}) == 1n : Nat}, M.clash(n))
    case B.Phase{}:
      Empty.absurd({B.size(B.Phase{}) == 1n : Nat}, M.clash(n))
    case B.Sorter{}:
      Empty.absurd({B.size(B.Sorter{}) == 1n : Nat}, M.clash(n))
    case B.Inverted{}:
      Empty.absurd({B.size(B.Inverted{}) == 1n : Nat}, M.clash(n))
    case B.Router{}:
      Empty.absurd({B.size(B.Router{}) == 1n : Nat}, M.clash(n))
    case B.Distributor{}:
      Empty.absurd({B.size(B.Distributor{}) == 1n : Nat}, M.clash(n))
    case B.Overflow{}:
      Empty.absurd({B.size(B.Overflow{}) == 1n : Nat}, M.clash(n))
    case B.Underflow{}:
      Empty.absurd({B.size(B.Underflow{}) == 1n : Nat}, M.clash(n))
    case B.Unloader{}:
      Empty.absurd({B.size(B.Unloader{}) == 1n : Nat}, M.clash(n))
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == 1n : Nat}, M.clash(n))
    case B.Void{}:
      Empty.absurd({B.size(B.Void{}) == 1n : Nat}, M.clash(n))

def node_void(b: B.Block, +n: M.Yes(B.is_node(b))) -> {C.is_void(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      Empty.absurd({C.is_void(B.Smelter{}) == False{} : Bool}, M.clash(n))
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      Empty.absurd({C.is_void(B.Conveyor{}) == False{} : Bool}, M.clash(n))
    case B.Titanium{}:
      Empty.absurd({C.is_void(B.Titanium{}) == False{} : Bool}, M.clash(n))
    case B.Armored{}:
      Empty.absurd({C.is_void(B.Armored{}) == False{} : Bool}, M.clash(n))
    case B.Plastanium{}:
      Empty.absurd({C.is_void(B.Plastanium{}) == False{} : Bool}, M.clash(n))
    case B.Junction{}:
      Empty.absurd({C.is_void(B.Junction{}) == False{} : Bool}, M.clash(n))
    case B.Bridge{}:
      Empty.absurd({C.is_void(B.Bridge{}) == False{} : Bool}, M.clash(n))
    case B.Phase{}:
      Empty.absurd({C.is_void(B.Phase{}) == False{} : Bool}, M.clash(n))
    case B.Sorter{}:
      Empty.absurd({C.is_void(B.Sorter{}) == False{} : Bool}, M.clash(n))
    case B.Inverted{}:
      Empty.absurd({C.is_void(B.Inverted{}) == False{} : Bool}, M.clash(n))
    case B.Router{}:
      Empty.absurd({C.is_void(B.Router{}) == False{} : Bool}, M.clash(n))
    case B.Distributor{}:
      Empty.absurd({C.is_void(B.Distributor{}) == False{} : Bool}, M.clash(n))
    case B.Overflow{}:
      Empty.absurd({C.is_void(B.Overflow{}) == False{} : Bool}, M.clash(n))
    case B.Underflow{}:
      Empty.absurd({C.is_void(B.Underflow{}) == False{} : Bool}, M.clash(n))
    case B.Unloader{}:
      Empty.absurd({C.is_void(B.Unloader{}) == False{} : Bool}, M.clash(n))
    case B.Driver{}:
      Empty.absurd({C.is_void(B.Driver{}) == False{} : Bool}, M.clash(n))
    case B.Void{}:
      Empty.absurd({C.is_void(B.Void{}) == False{} : Bool}, M.clash(n))

def node_oven(b: B.Block, +n: M.Yes(B.is_node(b))) -> {W.is_oven(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      Empty.absurd({W.is_oven(B.Smelter{}) == False{} : Bool}, M.clash(n))
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      Empty.absurd({W.is_oven(B.Conveyor{}) == False{} : Bool}, M.clash(n))
    case B.Titanium{}:
      Empty.absurd({W.is_oven(B.Titanium{}) == False{} : Bool}, M.clash(n))
    case B.Armored{}:
      Empty.absurd({W.is_oven(B.Armored{}) == False{} : Bool}, M.clash(n))
    case B.Plastanium{}:
      Empty.absurd({W.is_oven(B.Plastanium{}) == False{} : Bool}, M.clash(n))
    case B.Junction{}:
      Empty.absurd({W.is_oven(B.Junction{}) == False{} : Bool}, M.clash(n))
    case B.Bridge{}:
      Empty.absurd({W.is_oven(B.Bridge{}) == False{} : Bool}, M.clash(n))
    case B.Phase{}:
      Empty.absurd({W.is_oven(B.Phase{}) == False{} : Bool}, M.clash(n))
    case B.Sorter{}:
      Empty.absurd({W.is_oven(B.Sorter{}) == False{} : Bool}, M.clash(n))
    case B.Inverted{}:
      Empty.absurd({W.is_oven(B.Inverted{}) == False{} : Bool}, M.clash(n))
    case B.Router{}:
      Empty.absurd({W.is_oven(B.Router{}) == False{} : Bool}, M.clash(n))
    case B.Distributor{}:
      Empty.absurd({W.is_oven(B.Distributor{}) == False{} : Bool}, M.clash(n))
    case B.Overflow{}:
      Empty.absurd({W.is_oven(B.Overflow{}) == False{} : Bool}, M.clash(n))
    case B.Underflow{}:
      Empty.absurd({W.is_oven(B.Underflow{}) == False{} : Bool}, M.clash(n))
    case B.Unloader{}:
      Empty.absurd({W.is_oven(B.Unloader{}) == False{} : Bool}, M.clash(n))
    case B.Driver{}:
      Empty.absurd({W.is_oven(B.Driver{}) == False{} : Bool}, M.clash(n))
    case B.Void{}:
      Empty.absurd({W.is_oven(B.Void{}) == False{} : Bool}, M.clash(n))

# The block lights the smelter: on cells, its place is near the smelter's.
def near_at(u: B.Tile, +w: B.Tile, +lx: Nat, +ly: Nat, +a: G.Cell, +c: SS.Cell, +h: M.Yes(Re.lights(u, w)), s: T.Sits(u, lx, ly, a), +co: M.Yes(SS.corner(w, 3n+lx, 3n+ly, c))) -> M.Yes(NC.near(as_spot(a), c)):
  match u a c:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls} G.Cell{+i, +j} SS.Cell{+g, +l}:
      (+ex, ey) = s
      +nd = {M.left(B.is_node(b), B.laser(B.Tile{b, x, y, r, it, to, ls}, w) || PF.side(B.Tile{b, x, y, r, it, to, ls}, w), h) : M.Yes(B.is_node(b))}
      NC.corner_lit(w, 3n+lx, 3n+ly, i, j, g, l, co, (%NC.node_block(b, nd) : M.Yes(Re.lights(NC.plain(_, Nat.add(3n+lx, i), Nat.add(3n+ly, j)), w))
        (%ex : M.Yes(Re.lights(NC.plain(b, _, Nat.add(3n+ly, j)), w))
          (%ey : M.Yes(Re.lights(NC.plain(b, x, _), w))
            NC.lit_plain(b, x, y, r, it, to, ls, w, h)))))

def not_first(a: Bool, -b: Bool, +h: M.Yes(a)) -> M.Yes(Bool.not(Bool.not(a) && b)):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(Bool.not(b)), M.clash(h))

def not_second(a: Bool, -b: Bool, h: M.Yes(Bool.not(b))) -> M.Yes(Bool.not(Bool.not(a) && b)):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def bright_one(ls: +List<Nat>, +j: Nat, +vs: +List<V.View>, +d: M.Yes(K.any(K.Dead{}, K.kinds(V.single(vs), j))), +h: G.Yes(G.has_no(ls, j))) -> M.Yes(Bool.not(K.dark(ls, V.single(vs)))):
  match ls:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{+i, +r}:
      +a = {K.any(K.Dead{}, K.kinds(V.single(vs), i)) : Bool}
      C.or_do(Nat.is_eq(i, j), G.has_no(r, j), M.Yes(Bool.not(Bool.not(a) && K.dark(r, V.single(vs)))), h, +z => not_first(a, K.dark(r, V.single(vs)), (%Equal.sym(Nat, i, j, C.nat_true(i, j, z)) : M.Yes(K.any(K.Dead{}, K.kinds(V.single(vs), _)))
        d)), +z => not_second(a, K.dark(r, V.single(vs)), bright_one(r, j, vs, d, z)))

def not_dark(js: +List<Nat>, +ls: +List<Nat>, +vs: +List<V.View>, +k: K.K, +a: R.Are(js, vs, k), +d: M.Yes(K.ask(K.Dead{}, k)), +h: M.Yes(some_of(js, ls))) -> M.Yes(Bool.not(K.dark(ls, V.single(vs)))):
  match js:
    case Nil{}:
      Empty.absurd(M.Yes(Bool.not(K.dark(ls, V.single(vs)))), M.clash(h))
    case Con{+j, +r}:
      C.or_do(G.has_no(ls, j), some_of(r, ls), M.Yes(Bool.not(K.dark(ls, V.single(vs)))), h, +z => bright_one(ls, j, vs, HE.any_one(K.Dead{}, vs, j, k, R.are_at(j <> r, vs, k, j, a, S.or_a(Nat.is_eq(j, j), G.has_no(r, j), A.is_eq_refl(j))), d), z),
        +z => not_dark(r, ls, vs, k, X.snd(R.Is(vs, j, k), R.Are(r, vs, k), a), d, z))

def dead_tile(u: B.Tile, +v: E.Env, +k: Nat, +n: M.Yes(B.is_node(B.block_of(u)))) -> M.Yes(K.ask(K.Dead{}, E.kind(v, u, k))):
  match u:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      node_kind(b, n, v, k, x, y, r, it, to, ls)

def lit_seat(+t: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t) : G.Frame}, +fa: E.Facts(v), +q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n)), +k: Nat, +u: B.Tile, +w: B.Tile, +h: M.Yes(Re.lights(u, w)), +co: M.Yes(SS.corner(w, 3n+E.left(v), 3n+E.low(v), WO.spot(t, q))), +s: Nat, +p: G.Seat, +st: E.Seated(v, k, u, s, p)) -> M.Yes(Bool.not(K.dark(K.lamps(lamps(t), q), V.single(E.view(v))))):
  +nd = {M.left(PF.nd(u), B.laser(u, w) || PF.side(u, w), h) : M.Yes(B.is_node(B.block_of(u)))}
  not_dark(G.js_of(p), K.lamps(lamps(t), q), E.view(v), E.kind(v, u, k), E.are_of(v, fa, k, u, s, p, st), dead_tile(u, v, k, nd),
    seat_lit(G.seats_of(E.frame(v)), p, WO.spot(t, q), K.lamps(lamps(t), q), E.s_in(v, k, u, s, p, st), (%Equal.sym(G.Frame, E.frame(v), N.frame(t), fr) : M.Yes(seats_lit(G.seats_of(_), WO.spot(t, q), K.lamps(lamps(t), q)))
      lit_ok(t, q, lt)), Equal.trans(Nat, G.size_of(p), B.size(B.block_of(u)), 1n, Equal.sym(Nat, B.size(B.block_of(u)), G.size_of(p), E.s_size(v, k, u, s, p, st)), node_one(B.block_of(u), nd)),
      near_at(u, w, E.left(v), E.low(v), G.at_of(p), WO.spot(t, q), h, E.s_sits(v, k, u, s, p, st), co)))

def lit_found(+t: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t) : G.Frame}, +fa: E.Facts(v), +q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n)), +k: Nat, +u: B.Tile, +w: B.Tile, +own: M.Yes(Nat.is_lt(k, E.own(v))), +h: M.Yes(Re.lights(u, w)), +co: M.Yes(SS.corner(w, 3n+E.left(v), 3n+E.low(v), WO.spot(t, q))), z: X.Spot, +go: X.Good(v, k, u, z)) -> M.Yes(Bool.not(K.dark(K.lamps(lamps(t), q), V.single(E.view(v))))):
  match z:
    case X.Sit{+s, +p}:
      lit_seat(t, v, fr, fa, q, lt, k, u, w, h, co, s, p, go)
    case X.Oven{+a, +c}:
      Empty.absurd(M.Yes(Bool.not(K.dark(K.lamps(lamps(t), q), V.single(E.view(v))))), Z.both(W.is_oven(B.block_of(u)), F.f_is(v, k, u, a, c, go), node_oven(B.block_of(u), M.left(PF.nd(u), B.laser(u, w) || PF.side(u, w), h))))
    case X.Out{+b, +x, +y, +s, +a, +d, +e, +f}:
      Empty.absurd(M.Yes(Bool.not(K.dark(K.lamps(lamps(t), q), V.single(E.view(v))))), Z.both(Nat.is_lt(k, E.own(v)), own, X.o_lt(v, k, u, b, x, y, s, a, d, e, f, go)))

def lit_open(+t: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t) : G.Frame}, +fa: E.Facts(v), +q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n)), +k: Nat, +u: B.Tile, +w: B.Tile, +own: M.Yes(Nat.is_lt(k, E.own(v))), +h: M.Yes(Re.lights(u, w)), +co: M.Yes(SS.corner(w, 3n+E.left(v), 3n+E.low(v), WO.spot(t, q))), f: Z.Found(v, k, u)) -> M.Yes(Bool.not(K.dark(K.lamps(lamps(t), q), V.single(E.view(v))))):
  (+z, go) = f
  lit_found(t, v, fr, fa, q, lt, k, u, w, own, h, co, z, go)

def lit_go(+t: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t) : G.Frame}, +fa: E.Facts(v), +la: Z.Laid(v), +q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n)), +w: B.Tile, +co: M.Yes(SS.corner(w, 3n+E.left(v), 3n+E.low(v), WO.spot(t, q))), +k: Nat, +u: B.Tile, +e: C.At(B.shift(E.tiles_of(v)), k, u), +h: M.Yes(Re.lights(u, w))) -> M.Yes(Bool.not(K.dark(K.lamps(lamps(t), q), V.single(E.view(v))))):
  +own = {C.at_short(B.shift(E.tiles_of(v)), k, u, e) : M.Yes(Nat.is_lt(k, E.own(v)))}
  lit_open(t, v, fr, fa, q, lt, k, u, w, own, h, co, Z.own_found(v, la, k, u, C.at_left(B.shift(E.tiles_of(v)), k, Y.rest_of(v), u, e), own, node_void(B.block_of(u), M.left(PF.nd(u), B.laser(u, w) || PF.side(u, w), h))))

def lit_at(+t: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t) : G.Frame}, +fa: E.Facts(v), +la: Z.Laid(v), +q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n)), +w: B.Tile, +co: M.Yes(SS.corner(w, 3n+E.left(v), 3n+E.low(v), WO.spot(t, q))), l: Lit(B.shift(E.tiles_of(v)), w)) -> M.Yes(Bool.not(K.dark(K.lamps(lamps(t), q), V.single(E.view(v))))):
  (+k, l1) = l
  (+u, l2) = l1
  (+e, h0) = l2
  lit_go(t, v, fr, fa, la, q, lt, w, co, k, u, e, h0)

def corner_sm(w: B.Tile, +p: Nat, +q: Nat, c: SS.Cell, +co: M.Yes(SS.corner(w, p, q, c))) -> M.Yes(PF.sm(w)):
  match w c:
    case B.Tile{+b, +x, +y, r, i, to, ls} SS.Cell{+g, +l}:
      M.left(PF.smelts(b), Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)), co)

def node_of(+d: B.Design, +i: Nat, +ti: B.Tile, s: Se.Served(d, i, ti)) -> M.Yes(Re.some_node(RP.tiles_in(d), ti)):
  (a, b) = s
  b

def asked_go(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Yi.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +nc: M.Yes(Bool.not(C.crossed(d))), +wd: CL.Worked(q, d, n), +i: Nat, +ti: B.Tile, +ei: Fl.TileAt(RP.tiles_in(d), i, ti), +si: M.Yes(PF.sm(ti))) -> M.Yes(Re.some_node(RP.tiles_in(d), ti)):
  node_of(d, i, ti, Se.served_open(q, d, n, want, pn, al, nc, wd, i, ti, ei, si))

def asked_node(+q: Rate.Request, +d: B.Design, +n: Nat, a: WO.Asked(q, d, n), +i: Nat, +ti: B.Tile, +ei: Fl.TileAt(RP.tiles_in(d), i, ti), +si: M.Yes(PF.sm(ti))) -> M.Yes(Re.some_node(RP.tiles_in(d), ti)):
  (+want, a1) = a
  (+pn, a2) = a1
  (+al, a3) = a2
  (+nc, wd) = a3
  asked_go(q, d, n, want, pn, al, nc, wd, i, ti, ei, si)

def lit_sm(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +grid: +List<Game.Link>, +qr: Rate.Request, +n: Nat, +a: WO.Asked(qr, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n)), +k: Nat, +u: B.Tile, +e: C.At(B.shift(tiles), k, u), +co: M.Yes(SS.corner(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, q)))) -> M.Yes(Bool.not(K.dark(K.lamps(lamps(t), q), V.single(E.view(N.env(t, tiles, ins, outs)))))):
  lit_at(t, N.env(t, tiles, ins, outs), {==}, fa, la, q, lt, u, co, lit_of(B.shift(tiles), u, asked_node(qr, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n, a, k, u, e, corner_sm(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, q), co))))

def lit_st(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +grid: +List<Game.Link>, +qr: Rate.Request, +n: Nat, +a: WO.Asked(qr, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n)), s: WO.Stands(B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, q))) -> M.Yes(Bool.not(K.dark(K.lamps(lamps(t), q), V.single(E.view(N.env(t, tiles, ins, outs)))))):
  (+k, s1) = s
  (+u, s2) = s1
  (+e, co0) = s2
  lit_sm(t, tiles, ins, outs, w, h, grid, qr, n, a, fa, la, q, lt, k, u, e, co0)

# Smelter q of the strip has a node on one of its tiles.
def lit(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +grid: +List<Game.Link>, +qr: Rate.Request, +n: Nat, +a: WO.Asked(qr, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +sh: N.Shaped(t, tiles), +q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n))) -> M.Yes(Bool.not(K.dark(K.lamps(lamps(t), q), V.single(E.view(N.env(t, tiles, ins, outs)))))):
  +c = {WO.spot(t, q) : SS.Cell}
  lit_st(t, tiles, ins, outs, w, h, grid, qr, n, a, fa, la, q, lt, WO.stands(B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), c, WO.every_has(N.corners(t), B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), c, WO.spot_in(t, q, lt), WO.shaped_every(t, tiles, sh))))

def bright(m: Nat, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +grid: +List<Game.Link>, +qr: Rate.Request, +n: Nat, +a: WO.Asked(qr, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +sh: N.Shaped(t, tiles), +le: M.Yes(Nat.is_le(m, 4n))) -> M.Yes(V.bright(lamps(t), V.single(E.view(N.env(t, tiles, ins, outs))), m)):
  match m:
    case 0n:
      {==}
    case 1n++k:
      +lt = {A.lt_of_succ_le(k, 4n, le) : M.Yes(Nat.is_lt(k, 4n))}
      M.joined(Bool.not(K.dark(K.lamps(lamps(t), k), V.single(E.view(N.env(t, tiles, ins, outs))))), V.bright(lamps(t), V.single(E.view(N.env(t, tiles, ins, outs))), k), lit(t, tiles, ins, outs, w, h, grid, qr, n, a, fa, la, sh, k, lt), bright(k, t, tiles, ins, outs, w, h, grid, qr, n, a, fa, la, sh, A.le_trans(k, 1n+k, 4n, A.le_succ(k), le)))
