import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Choked.bend as K
import ./Crossed.bend as X
import ./Every.bend as E
import ./Game.bend as Game
import ./Handover.bend as H
import ./Law.bend as L
import ./Loads.bend as D
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Timing.bend as T

# A print of one smelter, power nodes and at most two conveyors never makes silicon under the
# flood of Choked.bend: both items have to come over the one conveyor that faces the smelter.

# ---- The roles of a site ----

# us: the print's own tiles, then one conveyor outside that feeds the lane from the side, then rest.

def plain_role(b: B.Block) -> K.Role:
  match b:
    case B.Smelter{}:
      K.Starved{}
    case o:
      K.Idle{}

def plain(ts: +List<B.Tile>) -> +List<K.Role>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      plain_role(B.block_of(t)) <> plain(r)

# Tile i carries both items. tail: the roles after these tiles.
def lane(ts: +List<B.Tile>, i: Nat, +tail: +List<K.Role>) -> +List<K.Role>:
  match ts i:
    case Nil{} j:
      tail
    case Con{t, r} 0n:
      K.Carries{} <> List.append(&2, K.Role, plain(r), tail)
    case Con{t, r} 1n+j:
      plain_role(B.block_of(t)) <> lane(r, j, tail)

def fit(r: K.Role, b: B.Block) -> Bool:
  match r b:
    case K.Carries{} B.Conveyor{}:
      True{}
    case K.Side{} B.Conveyor{}:
      True{}
    case K.Starved{} B.Smelter{}:
      True{}
    case K.Idle{} B.Conveyor{}:
      True{}
    case K.Idle{} B.Node{}:
      True{}
    case K.Idle{} B.Void{}:
      True{}
    case _ _:
      False{}

def fits(rs: +List<K.Role>, ts: +List<B.Tile>) -> Bool:
  match rs ts:
    case Nil{} Nil{}:
      True{}
    case Con{r, rest} Con{t, more}:
      fit(r, B.block_of(t)) && fits(rest, more)
    case _ _:
      False{}

# A smelter, a node or a conveyor.
def cheap(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      True{}
    case B.Node{}:
      True{}
    case B.Conveyor{}:
      True{}
    case o:
      False{}

def all_cheap(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      cheap(B.block_of(t)) && all_cheap(r)

def is_conveyor(b: B.Block) -> Bool:
  match b:
    case B.Conveyor{}:
      True{}
    case o:
      False{}

def cheap_fit(b: B.Block, +h: M.Yes(cheap(b))) -> M.Yes(fit(plain_role(b), b)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Titanium{}), B.Titanium{})), M.clash(h))
    case B.Armored{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Armored{}), B.Armored{})), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Plastanium{}), B.Plastanium{})), M.clash(h))
    case B.Junction{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Junction{}), B.Junction{})), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Bridge{}), B.Bridge{})), M.clash(h))
    case B.Phase{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Phase{}), B.Phase{})), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Sorter{}), B.Sorter{})), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Inverted{}), B.Inverted{})), M.clash(h))
    case B.Router{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Router{}), B.Router{})), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Distributor{}), B.Distributor{})), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Overflow{}), B.Overflow{})), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Underflow{}), B.Underflow{})), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Unloader{}), B.Unloader{})), M.clash(h))
    case B.Driver{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Driver{}), B.Driver{})), M.clash(h))
    case B.Void{}:
      Empty.absurd(M.Yes(fit(plain_role(B.Void{}), B.Void{})), M.clash(h))

def carry_fit(b: B.Block, +h: M.Yes(is_conveyor(b))) -> M.Yes(fit(K.Carries{}, b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Smelter{})), M.clash(h))
    case B.Node{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Node{})), M.clash(h))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Titanium{})), M.clash(h))
    case B.Armored{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Armored{})), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Plastanium{})), M.clash(h))
    case B.Junction{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Junction{})), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Bridge{})), M.clash(h))
    case B.Phase{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Phase{})), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Sorter{})), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Inverted{})), M.clash(h))
    case B.Router{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Router{})), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Distributor{})), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Overflow{})), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Underflow{})), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Unloader{})), M.clash(h))
    case B.Driver{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Driver{})), M.clash(h))
    case B.Void{}:
      Empty.absurd(M.Yes(fit(K.Carries{}, B.Void{})), M.clash(h))

def plain_fits(ts: +List<B.Tile>, +tail: +List<K.Role>, +w: +List<B.Tile>, +h: M.Yes(all_cheap(ts)), +z: M.Yes(fits(tail, w))) ->
    M.Yes(fits(List.append(&2, K.Role, plain(ts), tail), List.append(&2, B.Tile, ts, w))):
  match ts:
    case Nil{}:
      z
    case Con{+t, +r}:
      +b = B.block_of(t)
      M.joined(fit(plain_role(b), b), fits(List.append(&2, K.Role, plain(r), tail), List.append(&2, B.Tile, r, w)),
        cheap_fit(b, M.left(cheap(b), all_cheap(r), h)), plain_fits(r, tail, w, M.right(cheap(b), all_cheap(r), h), z))

def some_or(-A: Data, m: Maybe<&2, A>, d: A) -> A:
  match m:
    case Some{x}:
      x
    case None{}:
      d

def some_is(-A: Data, -a: A, -b: A, e: {Some{a} == Some{b} : Maybe<&2, A>}, +d: A) -> {a == b : A}:
  Equal.cong(Maybe<&2, A>, A, m => some_or(A, m, d), Some{a}, Some{b}, e)

def lane_fits(ts: +List<B.Tile>, i: Nat, +t0: B.Tile, +tail: +List<K.Role>, +w: +List<B.Tile>, +h: M.Yes(all_cheap(ts)), +e: C.At(ts, i, t0), +c: M.Yes(is_conveyor(B.block_of(t0))),
  +z: M.Yes(fits(tail, w))) -> M.Yes(fits(lane(ts, i, tail), List.append(&2, B.Tile, ts, w))):
  match ts i:
    case Nil{} 0n:
      Empty.absurd(M.Yes(fits(lane(Nil{}, 0n, tail), w)), C.no_some(t0, e))
    case Nil{} 1n+j:
      Empty.absurd(M.Yes(fits(lane(Nil{}, 1n+j, tail), w)), C.no_some(t0, C.get_nil(j, t0, e)))
    case Con{+t, +r} 0n:
      M.joined(fit(K.Carries{}, B.block_of(t)), fits(List.append(&2, K.Role, plain(r), tail), List.append(&2, B.Tile, r, w)),
        carry_fit(B.block_of(t), (%Equal.sym(B.Tile, t, t0, C.some_eq(t, t0, e)) : M.Yes(is_conveyor(B.block_of(_))); c)),
        plain_fits(r, tail, w, M.right(cheap(B.block_of(t)), all_cheap(r), h), z))
    case Con{+t, +r} 1n++j:
      +b = B.block_of(t)
      M.joined(fit(plain_role(b), b), fits(lane(r, j, tail), List.append(&2, B.Tile, r, w)),
        cheap_fit(b, M.left(cheap(b), all_cheap(r), h)), lane_fits(r, j, t0, tail, w, M.right(cheap(b), all_cheap(r), h), e, c, z))

# ---- The start ----

def start_spot(r: K.Role, b: B.Block, +k: D.Kit, +rot: Game.Rot, +ws: +List<B.Way>, +used: +List<Nat>, +h: M.Yes(fit(r, b)),
  +hb: M.Yes(K.belt_ok(k, K.Before{}, B.Belt{M.Empty{}, M.one(), 0n})), +ho: M.Yes(K.oven_ok(k, B.Smelt{0n, 0n, 0n, 0, 0n}))) -> M.Yes(K.spot(k, K.Before{}, K.hush(r), B.fresh(b, rot, ws, used))):
  match r b:
    case K.Carries{} B.Smelter{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Smelter{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Node{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Node{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Conveyor{}:
      hb
    case K.Carries{} B.Titanium{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Titanium{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Armored{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Armored{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Plastanium{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Plastanium{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Junction{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Junction{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Bridge{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Bridge{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Phase{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Phase{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Sorter{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Sorter{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Inverted{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Inverted{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Router{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Router{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Distributor{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Distributor{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Overflow{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Overflow{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Underflow{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Underflow{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Unloader{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Unloader{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Driver{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Driver{}, rot, ws, used))), M.clash(h))
    case K.Carries{} B.Void{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Carries{}), B.fresh(B.Void{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Smelter{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Smelter{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Node{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Node{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Conveyor{}:
      {==}
    case K.Side{} B.Titanium{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Titanium{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Armored{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Armored{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Plastanium{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Plastanium{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Junction{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Junction{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Bridge{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Bridge{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Phase{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Phase{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Sorter{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Sorter{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Inverted{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Inverted{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Router{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Router{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Distributor{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Distributor{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Overflow{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Overflow{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Underflow{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Underflow{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Unloader{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Unloader{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Driver{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Driver{}, rot, ws, used))), M.clash(h))
    case K.Side{} B.Void{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Side{}), B.fresh(B.Void{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Smelter{}:
      ho
    case K.Starved{} B.Node{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Node{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Conveyor{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Conveyor{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Titanium{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Titanium{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Armored{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Armored{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Plastanium{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Plastanium{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Junction{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Junction{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Bridge{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Bridge{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Phase{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Phase{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Sorter{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Sorter{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Inverted{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Inverted{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Router{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Router{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Distributor{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Distributor{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Overflow{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Overflow{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Underflow{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Underflow{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Unloader{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Unloader{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Driver{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Driver{}, rot, ws, used))), M.clash(h))
    case K.Starved{} B.Void{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Starved{}), B.fresh(B.Void{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Smelter{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Smelter{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Node{}:
      {==}
    case K.Idle{} B.Conveyor{}:
      {==}
    case K.Idle{} B.Titanium{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Titanium{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Armored{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Armored{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Plastanium{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Plastanium{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Junction{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Junction{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Bridge{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Bridge{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Phase{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Phase{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Sorter{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Sorter{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Inverted{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Inverted{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Router{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Router{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Distributor{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Distributor{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Overflow{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Overflow{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Underflow{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Underflow{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Unloader{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Unloader{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Driver{}:
      Empty.absurd(M.Yes(K.spot(k, K.Before{}, K.hush(K.Idle{}), B.fresh(B.Driver{}, rot, ws, used))), M.clash(h))
    case K.Idle{} B.Void{}:
      {==}

def start_spots(rs: +List<K.Role>, ps: +List<B.Tile>, +i: Nat, +k: D.Kit, +places: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>, +h: M.Yes(fits(rs, ps)),
  +hb: M.Yes(K.belt_ok(k, K.Before{}, B.Belt{M.Empty{}, M.one(), 0n})), +ho: M.Yes(K.oven_ok(k, B.Smelt{0n, 0n, 0n, 0, 0n}))) ->
    M.Yes(K.spots(K.hushed(rs), B.cells(ps, i, places, orders, used), k, K.Before{})):
  match rs ps:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+t, +w}:
      Empty.absurd(M.Yes(K.spots(Nil{}, B.cells(t <> w, i, places, orders, used), k, K.Before{})), M.clash(h))
    case Con{+r, +rest} Nil{}:
      Empty.absurd(M.Yes(K.spots(K.hush(r) <> K.hushed(rest), Nil{}, k, K.Before{})), M.clash(h))
    case Con{+r, +rest} Con{+t, +w}:
      +b = B.block_of(t)
      +ws = B.permute(B.row_at(orders, i), B.near(places, 0n, t))
      +u = B.row_at(used, i)
      M.joined(K.spot(k, K.Before{}, K.hush(r), B.fresh(b, B.rot_of(t), ws, u)), K.spots(K.hushed(rest), B.cells(w, 1n+i, places, orders, used), k, K.Before{}),
        start_spot(r, b, k, B.rot_of(t), ws, u, M.left(fit(r, b), fits(rest, w), h), hb, ho), start_spots(rest, w, 1n+i, k, places, orders, used, M.right(fit(r, b), fits(rest, w), h), hb, ho))

# The lane is in the order once.
def step_on(+ro: +List<K.Role>, +i: Nat, +ks: +List<Nat>, +n: Nat, +r: K.Role, +e: {K.role(ro, i) == Some{r} : Maybe<&2, K.Role>}, +s: {K.belts(ro, ks) == n : Nat}) ->
    {K.belts(ro, i <> ks) == Nat.add(M.ones(K.is_belt(Some{r})), n) : Nat}:
  %Equal.sym(Maybe<&2, K.Role>, K.role(ro, i), Some{r}, e) : {Nat.add(M.ones(K.is_belt(_)), K.belts(ro, ks)) == Nat.add(M.ones(K.is_belt(Some{r})), n) : Nat}
  %Equal.sym(Nat, K.belts(ro, ks), n, s) : {Nat.add(M.ones(K.is_belt(Some{r})), _) == Nat.add(M.ones(K.is_belt(Some{r})), n) : Nat}
  {==}

def tick_on(r: K.Role, b: B.Block, +ro: +List<K.Role>, +i: Nat, +ks: +List<Nat>, +n: Nat, +h: M.Yes(fit(r, b)), +e: {K.role(ro, i) == Some{r} : Maybe<&2, K.Role>}, +s: {K.belts(ro, ks) == n : Nat}) ->
    {K.belts(ro, B.cons_nat(B.updates(b), i, ks)) == Nat.add(M.ones(K.is_belt(Some{r})), n) : Nat}:
  match r b:
    case K.Carries{} B.Smelter{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Smelter{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Node{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Node{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Conveyor{}:
      step_on(ro, i, ks, n, K.Carries{}, e, s)
    case K.Carries{} B.Titanium{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Titanium{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Armored{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Armored{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Plastanium{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Plastanium{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Junction{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Junction{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Bridge{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Bridge{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Phase{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Phase{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Sorter{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Sorter{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Inverted{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Inverted{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Router{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Router{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Distributor{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Distributor{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Overflow{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Overflow{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Underflow{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Underflow{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Unloader{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Unloader{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Driver{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Driver{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Carries{} B.Void{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Void{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Carries{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Smelter{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Smelter{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Node{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Node{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Conveyor{}:
      step_on(ro, i, ks, n, K.Side{}, e, s)
    case K.Side{} B.Titanium{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Titanium{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Armored{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Armored{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Plastanium{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Plastanium{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Junction{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Junction{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Bridge{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Bridge{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Phase{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Phase{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Sorter{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Sorter{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Inverted{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Inverted{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Router{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Router{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Distributor{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Distributor{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Overflow{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Overflow{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Underflow{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Underflow{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Unloader{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Unloader{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Driver{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Driver{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Side{} B.Void{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Void{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Side{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Smelter{}:
      step_on(ro, i, ks, n, K.Starved{}, e, s)
    case K.Starved{} B.Node{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Node{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Conveyor{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Conveyor{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Titanium{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Titanium{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Armored{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Armored{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Plastanium{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Plastanium{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Junction{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Junction{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Bridge{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Bridge{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Phase{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Phase{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Sorter{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Sorter{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Inverted{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Inverted{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Router{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Router{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Distributor{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Distributor{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Overflow{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Overflow{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Underflow{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Underflow{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Unloader{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Unloader{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Driver{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Driver{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Starved{} B.Void{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Void{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Starved{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Smelter{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Smelter{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Node{}:
      s
    case K.Idle{} B.Conveyor{}:
      step_on(ro, i, ks, n, K.Idle{}, e, s)
    case K.Idle{} B.Titanium{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Titanium{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Armored{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Armored{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Plastanium{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Plastanium{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Junction{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Junction{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Bridge{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Bridge{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Phase{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Phase{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Sorter{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Sorter{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Inverted{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Inverted{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Router{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Router{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Distributor{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Distributor{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Overflow{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Overflow{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Underflow{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Underflow{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Unloader{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Unloader{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Driver{}:
      Empty.absurd({K.belts(ro, B.cons_nat(B.updates(B.Driver{}), i, ks)) == Nat.add(M.ones(K.is_belt(Some{K.Idle{}})), n) : Nat}, M.clash(h))
    case K.Idle{} B.Void{}:
      step_on(ro, i, ks, n, K.Idle{}, e, s)

def past(i: Nat, ro: +List<K.Role>) -> +List<K.Role>:
  match i:
    case 0n:
      ro
    case 1n+j:
      match ro:
        case Nil{}:
          Nil{}
        case Con{r, rest}:
          past(j, rest)

def first_role(ro: +List<K.Role>) -> Maybe<&2, K.Role>:
  match ro:
    case Nil{}:
      None{}
    case Con{r, rest}:
      Some{r}

def less_role(ro: +List<K.Role>) -> +List<K.Role>:
  match ro:
    case Nil{}:
      Nil{}
    case Con{r, rest}:
      rest

def past_first(ro: +List<K.Role>, i: Nat) -> {K.role(ro, i) == first_role(past(i, ro)) : Maybe<&2, K.Role>}:
  match ro i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{r, rest} 0n:
      {==}
    case Con{r, rest} 1n+j:
      past_first(rest, j)

def past_nil(i: Nat) -> {past(i, Nil{}) == Nil{} : +List<K.Role>}:
  match i:
    case 0n:
      {==}
    case 1n+j:
      {==}

def past_less(ro: +List<K.Role>, i: Nat) -> {past(1n+i, ro) == less_role(past(i, ro)) : +List<K.Role>}:
  match ro i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{r, rest} 0n:
      {==}
    case Con{r, rest} 1n+j:
      past_less(rest, j)

def here(+ro: +List<K.Role>, +i: Nat, +r: K.Role, +rest: +List<K.Role>, +e: {past(i, ro) == r <> rest : +List<K.Role>}) -> {K.role(ro, i) == Some{r} : Maybe<&2, K.Role>}:
  Equal.trans(Maybe<&2, K.Role>, K.role(ro, i), first_role(past(i, ro)), Some{r}, past_first(ro, i), Equal.cong(+List<K.Role>, Maybe<&2, K.Role>, first_role, past(i, ro), r <> rest, e))

def after(+ro: +List<K.Role>, +i: Nat, +r: K.Role, +rest: +List<K.Role>, +e: {past(i, ro) == r <> rest : +List<K.Role>}) -> {past(1n+i, ro) == rest : +List<K.Role>}:
  Equal.trans(+List<K.Role>, past(1n+i, ro), less_role(past(i, ro)), rest, past_less(ro, i), Equal.cong(+List<K.Role>, +List<K.Role>, less_role, past(i, ro), r <> rest, e))

def order_once(rs: +List<K.Role>, ps: +List<B.Tile>, +i: Nat, +ro: +List<K.Role>, +h: M.Yes(fits(rs, ps)), +at: {past(i, ro) == rs : +List<K.Role>}) ->
    {K.belts(ro, B.order(ps, i)) == K.carriers(rs) : Nat}:
  match rs ps:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+t, +w}:
      Empty.absurd({K.belts(ro, B.order(t <> w, i)) == 0n : Nat}, M.clash(h))
    case Con{+r, +rest} Nil{}:
      Empty.absurd({0n == K.carriers(r <> rest) : Nat}, M.clash(h))
    case Con{+r, +rest} Con{+t, +w}:
      +b = B.block_of(t)
      tick_on(r, b, ro, i, B.order(w, 1n+i), K.carriers(rest), M.left(fit(r, b), fits(rest, w), h), here(ro, i, r, rest, at),
        order_once(rest, w, 1n+i, ro, M.right(fit(r, b), fits(rest, w), h), after(ro, i, r, rest, at)))


# ---- The parts ----

def is_plain(r: K.Role) -> Bool:
  match r:
    case K.Starved{}:
      True{}
    case K.Idle{}:
      True{}
    case o:
      False{}

def row_none(k: Nat) -> {B.row_at(Nil{}, k) == Nil{} : +List<Nat>}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      {==}

# The part of tile t, the k-th.
def part_here(+t: B.Tile, +places: +List<B.Tile>, +k: Nat, +on: Bool) -> B.Part:
  B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, M.Nominal{}, places, k, on, B.near(places, 0n, t))

def plain_part(r: K.Role, b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +t: B.Tile, +places: +List<B.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +ro: +List<K.Role>, +k: D.Kit,
  +p: M.Yes(is_plain(r)), +h: M.Yes(fit(r, b))) -> M.Yes(K.part_ok(ro, k, r, B.part_of(b, rot, item, t, M.Nominal{}, places, i, on, ws))):
  match r b:
    case K.Carries{} B.Smelter{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Smelter{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Node{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Node{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Conveyor{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Conveyor{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Titanium{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Titanium{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Armored{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Armored{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Plastanium{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Plastanium{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Junction{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Junction{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Bridge{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Bridge{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Phase{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Phase{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Sorter{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Sorter{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Inverted{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Inverted{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Router{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Router{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Distributor{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Distributor{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Overflow{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Overflow{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Underflow{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Underflow{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Unloader{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Unloader{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Driver{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Driver{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Carries{} B.Void{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Carries{}, B.part_of(B.Void{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Smelter{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Smelter{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Node{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Node{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Conveyor{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Conveyor{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Titanium{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Titanium{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Armored{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Armored{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Plastanium{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Plastanium{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Junction{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Junction{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Bridge{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Bridge{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Phase{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Phase{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Sorter{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Sorter{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Inverted{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Inverted{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Router{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Router{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Distributor{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Distributor{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Overflow{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Overflow{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Underflow{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Underflow{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Unloader{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Unloader{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Driver{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Driver{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Side{} B.Void{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Side{}, B.part_of(B.Void{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(p))
    case K.Starved{} B.Smelter{}:
      {==}
    case K.Starved{} B.Node{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Node{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Conveyor{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Conveyor{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Titanium{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Titanium{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Armored{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Armored{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Plastanium{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Plastanium{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Junction{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Junction{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Bridge{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Bridge{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Phase{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Phase{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Sorter{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Sorter{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Inverted{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Inverted{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Router{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Router{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Distributor{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Distributor{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Overflow{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Overflow{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Underflow{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Underflow{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Unloader{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Unloader{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Driver{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Driver{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Starved{} B.Void{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Starved{}, B.part_of(B.Void{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Smelter{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Smelter{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Node{}:
      {==}
    case K.Idle{} B.Conveyor{}:
      {==}
    case K.Idle{} B.Titanium{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Titanium{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Armored{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Armored{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Plastanium{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Plastanium{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Junction{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Junction{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Bridge{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Bridge{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Phase{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Phase{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Sorter{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Sorter{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Inverted{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Inverted{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Router{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Router{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Distributor{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Distributor{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Overflow{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Overflow{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Underflow{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Underflow{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Unloader{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Unloader{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Driver{}:
      Empty.absurd(M.Yes(K.part_ok(ro, k, K.Idle{}, B.part_of(B.Driver{}, rot, item, t, M.Nominal{}, places, i, on, ws))), M.clash(h))
    case K.Idle{} B.Void{}:
      {==}

def role_plain(b: B.Block) -> M.Yes(is_plain(plain_role(b))):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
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
      {==}
    case B.Phase{}:
      {==}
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

def all_plain(rs: +List<K.Role>) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      is_plain(r) && all_plain(rest)

def head_is(+r: K.Role, +t: B.Tile, +places: +List<B.Tile>, +k: Nat, +on: Bool, +ro: +List<K.Role>, +kit: D.Kit, +h: M.Yes(K.part_ok(ro, kit, r, part_here(t, places, k, on)))) ->
    M.Yes(K.part_ok(ro, kit, r, B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, M.Nominal{}, places, k, on, B.permute(B.row_at(Nil{}, k), B.near(places, 0n, t))))):
  %Equal.sym(+List<Nat>, B.row_at(Nil{}, k), Nil{}, row_none(k)) : M.Yes(K.part_ok(ro, kit, r, B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, M.Nominal{}, places, k, on, B.permute(_, B.near(places, 0n, t)))))
  h

def plain_parts(rs: +List<K.Role>, ps: +List<B.Tile>, +i: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +ro: +List<K.Role>, +k: D.Kit, +p: M.Yes(all_plain(rs)), +h: M.Yes(fits(rs, ps))) ->
    M.Yes(K.parts_ok(rs, B.parts(ps, i, places, M.Nominal{}, on, Nil{}), ro, k)):
  match rs ps:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+t, +w}:
      Empty.absurd(M.Yes(K.parts_ok(Nil{}, B.parts(t <> w, i, places, M.Nominal{}, on, Nil{}), ro, k)), M.clash(h))
    case Con{+r, +rest} Nil{}:
      Empty.absurd(M.Yes(K.parts_ok(r <> rest, Nil{}, ro, k)), M.clash(h))
    case Con{+r, +rest} Con{+t, +w}:
      +b = B.block_of(t)
      +o = B.bool_at(on, i)
      M.joined(K.part_ok(ro, k, r, B.part_of(b, B.rot_of(t), B.set_of(t), t, M.Nominal{}, places, i, o, B.permute(B.row_at(Nil{}, i), B.near(places, 0n, t)))),
        K.parts_ok(rest, B.parts(w, 1n+i, places, M.Nominal{}, on, Nil{}), ro, k),
        head_is(r, t, places, i, o, ro, k, plain_part(r, b, B.rot_of(t), B.set_of(t), t, places, i, o, B.near(places, 0n, t), ro, k, M.left(is_plain(r), all_plain(rest), p), M.left(fit(r, b), fits(rest, w), h))),
        plain_parts(rest, w, 1n+i, places, on, ro, k, M.right(is_plain(r), all_plain(rest), p), M.right(fit(r, b), fits(rest, w), h)))

def join_plain(ts: +List<B.Tile>, +tail: +List<K.Role>, +w: +List<B.Tile>, +i: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +ro: +List<K.Role>, +k: D.Kit, +h: M.Yes(all_cheap(ts)),
  z: @+j:Nat -> M.Yes(K.parts_ok(tail, B.parts(w, j, places, M.Nominal{}, on, Nil{}), ro, k))) ->
    M.Yes(K.parts_ok(List.append(&2, K.Role, plain(ts), tail), B.parts(List.append(&2, B.Tile, ts, w), i, places, M.Nominal{}, on, Nil{}), ro, k)):
  match ts:
    case Nil{}:
      z(i)
    case Con{+t, +r}:
      +b = B.block_of(t)
      +o = B.bool_at(on, i)
      M.joined(K.part_ok(ro, k, plain_role(b), B.part_of(b, B.rot_of(t), B.set_of(t), t, M.Nominal{}, places, i, o, B.permute(B.row_at(Nil{}, i), B.near(places, 0n, t)))),
        K.parts_ok(List.append(&2, K.Role, plain(r), tail), B.parts(List.append(&2, B.Tile, r, w), 1n+i, places, M.Nominal{}, on, Nil{}), ro, k),
        head_is(plain_role(b), t, places, i, o, ro, k, plain_part(plain_role(b), b, B.rot_of(t), B.set_of(t), t, places, i, o, B.near(places, 0n, t), ro, k, role_plain(b), cheap_fit(b, M.left(cheap(b), all_cheap(r), h)))),
        join_plain(r, tail, w, 1n+i, places, on, ro, k, M.right(cheap(b), all_cheap(r), h), z))

def lane_parts(ts: +List<B.Tile>, i: Nat, +t0: B.Tile, +tail: +List<K.Role>, +w: +List<B.Tile>, +n: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +ro: +List<K.Role>, +k: D.Kit, +h: M.Yes(all_cheap(ts)),
  +e: C.At(ts, i, t0), c: @+j:Nat -> @+o:Bool -> M.Yes(K.part_ok(ro, k, K.Carries{}, part_here(t0, places, j, o))),
  z: @+j:Nat -> M.Yes(K.parts_ok(tail, B.parts(w, j, places, M.Nominal{}, on, Nil{}), ro, k))) ->
    M.Yes(K.parts_ok(lane(ts, i, tail), B.parts(List.append(&2, B.Tile, ts, w), n, places, M.Nominal{}, on, Nil{}), ro, k)):
  match ts i:
    case Nil{} 0n:
      Empty.absurd(M.Yes(K.parts_ok(tail, B.parts(w, n, places, M.Nominal{}, on, Nil{}), ro, k)), C.no_some(t0, e))
    case Nil{} 1n+j:
      Empty.absurd(M.Yes(K.parts_ok(tail, B.parts(w, n, places, M.Nominal{}, on, Nil{}), ro, k)), C.no_some(t0, C.get_nil(j, t0, e)))
    case Con{+t, +r} 0n:
      +b = B.block_of(t)
      +o = B.bool_at(on, n)
      M.joined(K.part_ok(ro, k, K.Carries{}, B.part_of(b, B.rot_of(t), B.set_of(t), t, M.Nominal{}, places, n, o, B.permute(B.row_at(Nil{}, n), B.near(places, 0n, t)))),
        K.parts_ok(List.append(&2, K.Role, plain(r), tail), B.parts(List.append(&2, B.Tile, r, w), 1n+n, places, M.Nominal{}, on, Nil{}), ro, k),
        head_is(K.Carries{}, t, places, n, o, ro, k, (%Equal.sym(B.Tile, t, t0, C.some_eq(t, t0, e)) : M.Yes(K.part_ok(ro, k, K.Carries{}, part_here(_, places, n, o))); c(n, o))),
        join_plain(r, tail, w, 1n+n, places, on, ro, k, M.right(cheap(b), all_cheap(r), h), z))
    case Con{+t, +r} 1n++j:
      +b = B.block_of(t)
      +o = B.bool_at(on, n)
      M.joined(K.part_ok(ro, k, plain_role(b), B.part_of(b, B.rot_of(t), B.set_of(t), t, M.Nominal{}, places, n, o, B.permute(B.row_at(Nil{}, n), B.near(places, 0n, t)))),
        K.parts_ok(lane(r, j, tail), B.parts(List.append(&2, B.Tile, r, w), 1n+n, places, M.Nominal{}, on, Nil{}), ro, k),
        head_is(plain_role(b), t, places, n, o, ro, k, plain_part(plain_role(b), b, B.rot_of(t), B.set_of(t), t, places, n, o, B.near(places, 0n, t), ro, k, role_plain(b), cheap_fit(b, M.left(cheap(b), all_cheap(r), h)))),
        lane_parts(r, j, t0, tail, w, 1n+n, places, on, ro, k, M.right(cheap(b), all_cheap(r), h), e, c, z))

# ---- Which role is where ----

def smelter_fit(r: K.Role, b: B.Block, +o: M.Yes(C.is_oven_block(b)), +h: M.Yes(fit(r, b))) -> {r == K.Starved{} : K.Role}:
  match r b:
    case K.Carries{} B.Smelter{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(h))
    case K.Carries{} B.Node{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Conveyor{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Titanium{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Armored{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Plastanium{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Junction{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Bridge{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Phase{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Sorter{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Inverted{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Router{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Distributor{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Overflow{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Underflow{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Unloader{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Driver{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Carries{} B.Void{}:
      Empty.absurd({K.Carries{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Smelter{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(h))
    case K.Side{} B.Node{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Conveyor{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Titanium{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Armored{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Plastanium{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Junction{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Bridge{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Phase{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Sorter{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Inverted{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Router{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Distributor{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Overflow{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Underflow{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Unloader{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Driver{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Side{} B.Void{}:
      Empty.absurd({K.Side{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Smelter{}:
      {==}
    case K.Starved{} B.Node{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Conveyor{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Titanium{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Armored{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Plastanium{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Junction{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Bridge{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Phase{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Sorter{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Inverted{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Router{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Distributor{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Overflow{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Underflow{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Unloader{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Driver{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Starved{} B.Void{}:
      Empty.absurd({K.Starved{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Smelter{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(h))
    case K.Idle{} B.Node{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Conveyor{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Titanium{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Armored{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Plastanium{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Junction{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Bridge{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Phase{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Sorter{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Inverted{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Router{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Distributor{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Overflow{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Underflow{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Unloader{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Driver{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))
    case K.Idle{} B.Void{}:
      Empty.absurd({K.Idle{} == K.Starved{} : K.Role}, M.clash(o))

def smelter_role(rs: +List<K.Role>, ts: +List<B.Tile>, j: Nat, +s: B.Tile, +h: M.Yes(fits(rs, ts)), +e: C.At(ts, j, s), +o: M.Yes(C.is_oven_block(B.block_of(s)))) -> {K.role(rs, j) == Some{K.Starved{}} : Maybe<&2, K.Role>}:
  match rs ts j:
    case Nil{} Nil{} 0n:
      Empty.absurd({K.role(Nil{}, 0n) == Some{K.Starved{}} : Maybe<&2, K.Role>}, C.no_some(s, e))
    case Nil{} Nil{} 1n+i:
      Empty.absurd({K.role(Nil{}, 1n+i) == Some{K.Starved{}} : Maybe<&2, K.Role>}, C.no_some(s, C.get_nil(i, s, e)))
    case Nil{} Con{t, w} i:
      Empty.absurd({K.role(Nil{}, i) == Some{K.Starved{}} : Maybe<&2, K.Role>}, M.clash(h))
    case Con{r, rest} Nil{} i:
      Empty.absurd({K.role(r <> rest, i) == Some{K.Starved{}} : Maybe<&2, K.Role>}, M.clash(h))
    case Con{+r, +rest} Con{+t, +w} 0n:
      Equal.cong(K.Role, Maybe<&2, K.Role>, x => Some{x}, r, K.Starved{}, smelter_fit(r, B.block_of(t),
        (%Equal.sym(B.Tile, t, s, C.some_eq(t, s, e)) : M.Yes(C.is_oven_block(B.block_of(_))); o), M.left(fit(r, B.block_of(t)), fits(rest, w), h)))
    case Con{+r, +rest} Con{+t, +w} 1n++i:
      smelter_role(rest, w, i, s, M.right(fit(r, B.block_of(t)), fits(rest, w), h), e, o)

def lane_role(ts: +List<B.Tile>, i: Nat, +tail: +List<K.Role>, +t0: B.Tile, +e: C.At(ts, i, t0)) -> {K.role(lane(ts, i, tail), i) == Some{K.Carries{}} : Maybe<&2, K.Role>}:
  match ts i:
    case Nil{} 0n:
      Empty.absurd({K.role(tail, 0n) == Some{K.Carries{}} : Maybe<&2, K.Role>}, C.no_some(t0, e))
    case Nil{} 1n++j:
      Empty.absurd({K.role(tail, 1n+j) == Some{K.Carries{}} : Maybe<&2, K.Role>}, C.no_some(t0, C.get_nil(j, t0, e)))
    case Con{t, r} 0n:
      {==}
    case Con{t, +r} 1n++j:
      lane_role(r, j, tail, t0, e)

def after_plain(ts: +List<B.Tile>, +tail: +List<K.Role>) -> {K.role(List.append(&2, K.Role, plain(ts), tail), B.tlen(ts)) == K.role(tail, 0n) : Maybe<&2, K.Role>}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      after_plain(r, tail)

def after_lane(ts: +List<B.Tile>, i: Nat, +tail: +List<K.Role>, +t0: B.Tile, +e: C.At(ts, i, t0)) -> {K.role(lane(ts, i, tail), B.tlen(ts)) == K.role(tail, 0n) : Maybe<&2, K.Role>}:
  match ts i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{t, r} 0n:
      after_plain(r, tail)
    case Con{t, r} 1n++j:
      after_lane(r, j, tail, t0, e)

def plain_no(b: B.Block) -> {K.is_belt(Some{plain_role(b)}) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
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
      {==}
    case B.Phase{}:
      {==}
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

def plain_none(ts: +List<B.Tile>, +tail: +List<K.Role>) -> {K.carriers(List.append(&2, K.Role, plain(ts), tail)) == K.carriers(tail) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Bool, K.is_belt(Some{plain_role(B.block_of(t))}), False{}, plain_no(B.block_of(t))) : {Nat.add(M.ones(_), K.carriers(List.append(&2, K.Role, plain(r), tail))) == K.carriers(tail) : Nat}
      plain_none(r, tail)

def lane_one(ts: +List<B.Tile>, i: Nat, +tail: +List<K.Role>, +t0: B.Tile, +e: C.At(ts, i, t0), +no: {K.carriers(tail) == 0n : Nat}) -> {K.carriers(lane(ts, i, tail)) == 1n : Nat}:
  match ts i:
    case Nil{} 0n:
      Empty.absurd({K.carriers(tail) == 1n : Nat}, C.no_some(t0, e))
    case Nil{} 1n+j:
      Empty.absurd({K.carriers(tail) == 1n : Nat}, C.no_some(t0, C.get_nil(j, t0, e)))
    case Con{t, +r} 0n:
      Equal.cong(Nat, Nat, n => 1n+n, K.carriers(List.append(&2, K.Role, plain(r), tail)), 0n, Equal.trans(Nat, K.carriers(List.append(&2, K.Role, plain(r), tail)), K.carriers(tail), 0n, plain_none(r, tail), no))
    case Con{+t, +r} 1n++j:
      %Equal.sym(Bool, K.is_belt(Some{plain_role(B.block_of(t))}), False{}, plain_no(B.block_of(t))) : {Nat.add(M.ones(_), K.carriers(lane(r, j, tail))) == 1n : Nat}
      lane_one(r, j, tail, t0, e, no)


# ---- Such a site is choked ----

def no_tray(b: B.Block, r: K.Role, +h: M.Yes(fit(r, b))) -> {B.stack_block(b) == False{} : Bool}:
  match b r:
    case B.Smelter{} r:
      {==}
    case B.Node{} r:
      {==}
    case B.Conveyor{} r:
      {==}
    case B.Titanium{} r:
      {==}
    case B.Armored{} r:
      {==}
    case B.Plastanium{} K.Carries{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case B.Plastanium{} K.Side{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case B.Plastanium{} K.Starved{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case B.Plastanium{} K.Idle{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case B.Junction{} r:
      {==}
    case B.Bridge{} r:
      {==}
    case B.Phase{} r:
      {==}
    case B.Sorter{} r:
      {==}
    case B.Inverted{} r:
      {==}
    case B.Router{} r:
      {==}
    case B.Distributor{} r:
      {==}
    case B.Overflow{} r:
      {==}
    case B.Underflow{} r:
      {==}
    case B.Unloader{} r:
      {==}
    case B.Driver{} r:
      {==}
    case B.Void{} r:
      {==}

def tray_of(t: B.Tile) -> {B.tray_tile(Some{t}) == B.stack_block(B.block_of(t)) : Bool}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def trayless(rs: +List<K.Role>, ts: +List<B.Tile>, +h: M.Yes(fits(rs, ts))) -> {B.has_tray(ts) == False{} : Bool}:
  match rs ts:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+t, +w}:
      Empty.absurd({B.has_tray(t <> w) == False{} : Bool}, M.clash(h))
    case Con{r, rest} Nil{}:
      {==}
    case Con{+r, +rest} Con{+t, +w}:
      %Equal.sym(Bool, B.tray_tile(Some{t}), False{}, Equal.trans(Bool, B.tray_tile(Some{t}), B.stack_block(B.block_of(t)), False{}, tray_of(t), no_tray(B.block_of(t), r, M.left(fit(r, B.block_of(t)), fits(rest, w), h)))) :
        {(_ || B.has_tray(w)) == False{} : Bool}
      trayless(rest, w, M.right(fit(r, B.block_of(t)), fits(rest, w), h))

def start_belt(a: M.Item, +r: Game.Rot, +c: M.Yes(H.raw(a))) -> M.Yes(K.belt_ok(D.Kit{D.Flow{a, True{}}, r}, K.Before{}, B.Belt{M.Empty{}, M.one(), 0n})):
  match a:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      Empty.absurd(M.Yes(K.belt_ok(D.Kit{D.Flow{M.Silicon{}, True{}}, r}, K.Before{}, B.Belt{M.Empty{}, M.one(), 0n})), M.clash(c))

def start_oven(a: M.Item, +r: Game.Rot, +c: M.Yes(H.raw(a))) -> M.Yes(K.oven_ok(D.Kit{D.Flow{a, True{}}, r}, B.Smelt{0n, 0n, 0n, 0, 0n})):
  match a:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      Empty.absurd(M.Yes(K.oven_ok(D.Kit{D.Flow{M.Silicon{}, True{}}, r}, B.Smelt{0n, 0n, 0n, 0, 0n})), M.clash(c))

# The roles of the site: the lane i in us, the side conveyor, the rest.
def cast(+us: +List<B.Tile>, +i: Nat, +rest: +List<B.Tile>) -> +List<K.Role>:
  lane(us, i, K.Side{} <> plain(rest))

def whole(+us: +List<B.Tile>, +x: B.Tile, +rest: +List<B.Tile>) -> +List<B.Tile>:
  List.append(&2, B.Tile, us, x <> rest)

def plain_all(ts: +List<B.Tile>) -> M.Yes(all_plain(plain(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      M.joined(is_plain(plain_role(B.block_of(t))), all_plain(plain(r)), role_plain(B.block_of(t)), plain_all(r))

def plain_zero(ts: +List<B.Tile>) -> {K.carriers(plain(ts)) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Bool, K.is_belt(Some{plain_role(B.block_of(t))}), False{}, plain_no(B.block_of(t))) : {Nat.add(M.ones(_), K.carriers(plain(r))) == 0n : Nat}
      plain_zero(r)

def begun(+ts: +List<B.Tile>, +fs: +List<B.Feed>, +fault: Bool) -> B.State:
  B.State{B.cells(ts, 0n, ts, Nil{}, Nil{}), B.order(ts, 0n), B.zeros(fs), 0n, False{}, fault}

def begun_ready(fault: Bool, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +ro: +List<K.Role>, +a: M.Item, +r: Game.Rot, +c: M.Yes(H.raw(a)), +h: M.Yes(fits(ro, ts)), +one: {K.carriers(ro) == 1n : Nat}) ->
    K.Ready(K.hushed(ro), D.Kit{D.Flow{a, True{}}, r}, K.Before{}, begun(ts, fs, fault)):
  match fault:
    case True{}:
      Unit{}
    case False{}:
      (start_spots(ro, ts, 0n, D.Kit{D.Flow{a, True{}}, r}, ts, Nil{}, Nil{}, h, start_belt(a, r, c), start_oven(a, r, c)),
        (%K.belts_hush(ro, B.order(ts, 0n)) : {_ == 1n : Nat}; Equal.trans(Nat, K.belts(ro, B.order(ts, 0n)), K.carriers(ro), 1n, order_once(ro, ts, 0n, ro, h, {==}), one)))

def side_fit(b: B.Block, +h: M.Yes(is_conveyor(b))) -> M.Yes(fit(K.Side{}, b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Smelter{})), M.clash(h))
    case B.Node{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Node{})), M.clash(h))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Titanium{})), M.clash(h))
    case B.Armored{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Armored{})), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Plastanium{})), M.clash(h))
    case B.Junction{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Junction{})), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Bridge{})), M.clash(h))
    case B.Phase{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Phase{})), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Sorter{})), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Inverted{})), M.clash(h))
    case B.Router{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Router{})), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Distributor{})), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Overflow{})), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Underflow{})), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Unloader{})), M.clash(h))
    case B.Driver{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Driver{})), M.clash(h))
    case B.Void{}:
      Empty.absurd(M.Yes(fit(K.Side{}, B.Void{})), M.clash(h))

def stuck_site(+us: +List<B.Tile>, +i: Nat, +t0: B.Tile, +x: B.Tile, +rest: +List<B.Tile>, +fs: +List<B.Feed>, +on: +List<Bool>, +a: M.Item, +r: Game.Rot, +fault: Bool, +raw: M.Yes(H.raw(a)),
  +ch: M.Yes(all_cheap(us)), +e: C.At(us, i, t0), +cv: M.Yes(is_conveyor(B.block_of(t0))), +xv: M.Yes(is_conveyor(B.block_of(x))), +rv: M.Yes(fits(plain(rest), rest)),
  c: @+j:Nat -> @+o:Bool -> M.Yes(K.part_ok(cast(us, i, rest), D.Kit{D.Flow{a, False{}}, r}, K.Carries{}, part_here(t0, whole(us, x, rest), j, o))),
  sd: @+j:Nat -> @+o:Bool -> M.Yes(K.part_ok(cast(us, i, rest), D.Kit{D.Flow{a, False{}}, r}, K.Side{}, part_here(x, whole(us, x, rest), j, o))),
  +fe: M.Yes(K.fine_feeds(fs, cast(us, i, rest), D.Kit{D.Flow{a, False{}}, r})), +ba: M.Yes(K.any_back(fs, cast(us, i, rest), D.Kit{D.Flow{a, False{}}, r}))) ->
    K.Stuck(cast(us, i, rest), a, r, B.parts(whole(us, x, rest), 0n, whole(us, x, rest), M.Nominal{}, on, Nil{}), fs, begun(whole(us, x, rest), fs, fault)):
  +ts = whole(us, x, rest)
  +ro = cast(us, i, rest)
  +k = {D.Kit{D.Flow{a, False{}}, r} : D.Kit}
  +tail = {K.Side{} <> plain(rest) : +List<K.Role>}
  +tf = {M.joined(fit(K.Side{}, B.block_of(x)), fits(plain(rest), rest), side_fit(B.block_of(x), xv), rv) : M.Yes(fits(tail, x <> rest))}
  +fi = {lane_fits(us, i, t0, tail, x <> rest, ch, e, cv, tf) : M.Yes(fits(ro, ts))}
  +one = {lane_one(us, i, tail, t0, e, plain_zero(rest)) : {K.carriers(ro) == 1n : Nat}}
  (lane_parts(us, i, t0, tail, x <> rest, 0n, ts, on, ro, k, ch, e, c,
      +j => M.joined(K.part_ok(ro, k, K.Side{}, B.part_of(B.block_of(x), B.rot_of(x), B.set_of(x), x, M.Nominal{}, ts, j, B.bool_at(on, j), B.permute(B.row_at(Nil{}, j), B.near(ts, 0n, x)))),
        K.parts_ok(plain(rest), B.parts(rest, 1n+j, ts, M.Nominal{}, on, Nil{}), ro, k),
        head_is(K.Side{}, x, ts, j, B.bool_at(on, j), ro, k, sd(j, B.bool_at(on, j))),
        plain_parts(plain(rest), rest, 1n+j, ts, on, ro, k, plain_all(rest), rv))),
    ((%Equal.sym(Nat, K.carriers(ro), 1n, one) : M.Yes(Nat.is_le(_, 1n)); {==}),
      (fe, (ba, ({==}, begun_ready(fault, ts, fs, ro, a, r, raw, fi, one))))))

# ---- It breaks the promise ----

def Keeps(+r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, s: B.Site, +fault: Bool) -> Type:
  match s:
    case B.Site{+places, +feeds, +nodes, +own}:
      S.sure(~B.silicon, r, n, gs, B.plant_of(B.Site{places, feeds, nodes, own}, M.Nominal{}, B.no_luck()), B.start(B.Site{places, feeds, nodes, own}, B.no_luck(), fault))

def stuck_unsure(+c: Nat, +p: Rate.Rate, +n: Nat, +fs: +List<B.Feed>, +parts: +List<B.Part>, +s: B.State, +ro: +List<K.Role>, +a: M.Item, +r: Game.Rot, li: K.Lists(a), g: K.Stuck(ro, a, r, parts, fs, s),
  +sel: M.Yes(K.seldom(fs)), +some: M.Yes(Nat.is_le(1n, Rate.num(p))),
  f: @+w:+List<S.Haul> -> S.Fair(S.feed_rates(fs), w, B.Plant{parts, fs}, s) -> I.covers(Nat.mul(Rate.num(p), S.ticks(w)), Nat.add(Nat.mul(Rate.den(p), Nat.mul(n, S.gained(~B.silicon, w, B.Plant{parts, fs}, s))), c))) -> Empty:
  +k = {D.Kit{D.Flow{a, False{}}, r} : D.Kit}
  +w = K.rush(c, fs, ro, k)
  K.never_paid(Rate.num(p), Rate.den(p), n, c, S.ticks(w), S.gained(~B.silicon, w, B.Plant{parts, fs}, s), K.stuck_dry(c, ro, a, r, parts, fs, s, li, g),
    Equal.cong(Nat, Nat, z => 1n+z, S.ticks(K.flood(c, fs)), c, Equal.sym(Nat, c, S.ticks(K.flood(c, fs)), K.flood_ticks(c, fs))), some, f(w, K.rush_fair(c, fs, ro, k, B.Plant{parts, fs}, s, sel)))

def sure_broken(+p: Rate.Rate, +n: Nat, +fs: +List<B.Feed>, +parts: +List<B.Part>, +s: B.State, +ro: +List<K.Role>, +a: M.Item, +r: Game.Rot, li: K.Lists(a), g: K.Stuck(ro, a, r, parts, fs, s),
  +sel: M.Yes(K.seldom(fs)), +some: M.Yes(Nat.is_le(1n, Rate.num(p))), h: S.sure(~B.silicon, p, n, S.feed_rates(fs), B.Plant{parts, fs}, s)) -> Empty:
  (+c, f) = h
  stuck_unsure(c, p, n, fs, parts, s, ro, a, r, li, g, sel, some, f)

def promised(+q: Rate.Request, +d: B.Design, +n: Nat, h: S.keeps_any(L.Filed{}, q, d, n)) -> S.holds(L.Filed{}, q, n, d, S.asked(d), B.no_luck()):
  +g = M.split(q, Nat.sub(n, 1n))
  %S.none_supplied(d) : S.holds(L.Filed{}, q, n, _, S.asked(_), B.no_luck())
  h(Nil{}, Nil{}, S.none_offered(d, g), S.none_offered(d, g), S.suits_self(L.inlets(L.supplied(d, Nil{}))), B.no_luck())

def site_unsure(+p: Rate.Rate, +n: Nat, +ts: +List<B.Tile>, +fs: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +fault: Bool, +ro: +List<K.Role>, +a: M.Item, +r: Game.Rot, li: K.Lists(a),
  g: K.Stuck(ro, a, r, B.parts(ts, 0n, ts, M.Nominal{}, B.power(ts, nodes, own), Nil{}), fs, begun(ts, fs, fault)), +nt: {B.has_tray(ts) == False{} : Bool}, +sel: M.Yes(K.seldom(fs)), +some: M.Yes(Nat.is_le(1n, Rate.num(p))),
  h: Keeps(p, n, S.feed_rates(fs), B.Site{ts, fs, nodes, own}, fault)) -> Empty:
  +ps = B.parts(ts, 0n, ts, M.Nominal{}, B.power(ts, nodes, own), Nil{})
  sure_broken(p, n, fs, ps, begun(ts, fs, fault), ro, a, r, li, g, sel, some,
    (%nt : S.sure(~B.silicon, p, n, S.feed_rates(fs), B.Plant{B.trays(_, ps, ts, Nil{}), fs}, begun(ts, fs, fault)); h))


# ---- What a cheap print can hold ----

def weight(b: B.Block) -> Nat:
  match b:
    case B.Smelter{}:
      0n
    case B.Node{}:
      0n
    case B.Conveyor{}:
      1n
    case o:
      3n

def extra(ts: +List<B.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(weight(B.block_of(t)), extra(r))

def is_node(b: B.Block) -> Bool:
  match b:
    case B.Node{}:
      True{}
    case o:
      False{}

def any_smelter(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      C.is_oven_block(B.block_of(t)) || any_smelter(r)

def any_node(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      is_node(B.block_of(t)) || any_node(r)

def need(s: Bool, n: Bool) -> Nat:
  match s n:
    case True{} True{}:
      63n
    case True{} False{}:
      55n
    case False{} True{}:
      8n
    case False{} False{}:
      0n

def is_driver(b: B.Block) -> Bool:
  match b:
    case B.Driver{}:
      True{}
    case o:
      False{}

def need_step(b: B.Block, s: Bool, n: Bool, +h: M.Yes(B.modelled(b) || is_driver(b))) -> M.Yes(Nat.is_le(Nat.add(need(C.is_oven_block(b) || s, is_node(b) || n), weight(b)), Nat.add(B.cost(b), need(s, n)))):
  match b s n:
    case B.Smelter{} True{} True{}:
      {==}
    case B.Smelter{} True{} False{}:
      {==}
    case B.Smelter{} False{} True{}:
      {==}
    case B.Smelter{} False{} False{}:
      {==}
    case B.Node{} True{} True{}:
      {==}
    case B.Node{} True{} False{}:
      {==}
    case B.Node{} False{} True{}:
      {==}
    case B.Node{} False{} False{}:
      {==}
    case B.Conveyor{} True{} True{}:
      {==}
    case B.Conveyor{} True{} False{}:
      {==}
    case B.Conveyor{} False{} True{}:
      {==}
    case B.Conveyor{} False{} False{}:
      {==}
    case B.Titanium{} True{} True{}:
      {==}
    case B.Titanium{} True{} False{}:
      {==}
    case B.Titanium{} False{} True{}:
      {==}
    case B.Titanium{} False{} False{}:
      {==}
    case B.Armored{} True{} True{}:
      {==}
    case B.Armored{} True{} False{}:
      {==}
    case B.Armored{} False{} True{}:
      {==}
    case B.Armored{} False{} False{}:
      {==}
    case B.Plastanium{} True{} True{}:
      {==}
    case B.Plastanium{} True{} False{}:
      {==}
    case B.Plastanium{} False{} True{}:
      {==}
    case B.Plastanium{} False{} False{}:
      {==}
    case B.Junction{} True{} True{}:
      {==}
    case B.Junction{} True{} False{}:
      {==}
    case B.Junction{} False{} True{}:
      {==}
    case B.Junction{} False{} False{}:
      {==}
    case B.Bridge{} True{} True{}:
      {==}
    case B.Bridge{} True{} False{}:
      {==}
    case B.Bridge{} False{} True{}:
      {==}
    case B.Bridge{} False{} False{}:
      {==}
    case B.Phase{} True{} True{}:
      {==}
    case B.Phase{} True{} False{}:
      {==}
    case B.Phase{} False{} True{}:
      {==}
    case B.Phase{} False{} False{}:
      {==}
    case B.Sorter{} True{} True{}:
      {==}
    case B.Sorter{} True{} False{}:
      {==}
    case B.Sorter{} False{} True{}:
      {==}
    case B.Sorter{} False{} False{}:
      {==}
    case B.Inverted{} True{} True{}:
      {==}
    case B.Inverted{} True{} False{}:
      {==}
    case B.Inverted{} False{} True{}:
      {==}
    case B.Inverted{} False{} False{}:
      {==}
    case B.Router{} True{} True{}:
      {==}
    case B.Router{} True{} False{}:
      {==}
    case B.Router{} False{} True{}:
      {==}
    case B.Router{} False{} False{}:
      {==}
    case B.Distributor{} True{} True{}:
      {==}
    case B.Distributor{} True{} False{}:
      {==}
    case B.Distributor{} False{} True{}:
      {==}
    case B.Distributor{} False{} False{}:
      {==}
    case B.Overflow{} True{} True{}:
      {==}
    case B.Overflow{} True{} False{}:
      {==}
    case B.Overflow{} False{} True{}:
      {==}
    case B.Overflow{} False{} False{}:
      {==}
    case B.Underflow{} True{} True{}:
      {==}
    case B.Underflow{} True{} False{}:
      {==}
    case B.Underflow{} False{} True{}:
      {==}
    case B.Underflow{} False{} False{}:
      {==}
    case B.Unloader{} True{} True{}:
      {==}
    case B.Unloader{} True{} False{}:
      {==}
    case B.Unloader{} False{} True{}:
      {==}
    case B.Unloader{} False{} False{}:
      {==}
    case B.Driver{} True{} True{}:
      {==}
    case B.Driver{} True{} False{}:
      {==}
    case B.Driver{} False{} True{}:
      {==}
    case B.Driver{} False{} False{}:
      {==}
    case B.Void{} True{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(Nat.add(need(C.is_oven_block(B.Void{}) || True{}, is_node(B.Void{}) || True{}), weight(B.Void{})), Nat.add(B.cost(B.Void{}), need(True{}, True{})))), M.clash(h))
    case B.Void{} True{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(Nat.add(need(C.is_oven_block(B.Void{}) || True{}, is_node(B.Void{}) || False{}), weight(B.Void{})), Nat.add(B.cost(B.Void{}), need(True{}, False{})))), M.clash(h))
    case B.Void{} False{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(Nat.add(need(C.is_oven_block(B.Void{}) || False{}, is_node(B.Void{}) || True{}), weight(B.Void{})), Nat.add(B.cost(B.Void{}), need(False{}, True{})))), M.clash(h))
    case B.Void{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(Nat.add(need(C.is_oven_block(B.Void{}) || False{}, is_node(B.Void{}) || False{}), weight(B.Void{})), Nat.add(B.cost(B.Void{}), need(False{}, False{})))), M.clash(h))

def paid_step(+u: Nat, +w: Nat, +e: Nat, +c: Nat, +v: Nat, +i: Nat, +h: M.Yes(Nat.is_le(Nat.add(u, w), Nat.add(c, v))), +g: M.Yes(Nat.is_le(Nat.add(v, e), i))) -> M.Yes(Nat.is_le(Nat.add(u, Nat.add(w, e)), Nat.add(c, i))):
  %A.add_assoc(u, w, e) : M.Yes(Nat.is_le(_, Nat.add(c, i)))
  A.le_trans(Nat.add(Nat.add(u, w), e), Nat.add(Nat.add(c, v), e), Nat.add(c, i), A.add_le_add_r(Nat.add(u, w), Nat.add(c, v), e, h),
    (%Equal.sym(Nat, Nat.add(Nat.add(c, v), e), Nat.add(c, Nat.add(v, e)), A.add_assoc(c, v, e)) : M.Yes(Nat.is_le(_, Nat.add(c, i)));
     A.add_le_add_l(c, Nat.add(v, e), i, g)))

def unlinked_driver(b: B.Block, to: Maybe<&2, Game.Link>, +h: M.Yes(B.modelled(b) || B.unlinked(b, to))) -> M.Yes(B.modelled(b) || is_driver(b)):
  match b to:
    case B.Smelter{} to:
      {==}
    case B.Node{} to:
      {==}
    case B.Conveyor{} to:
      {==}
    case B.Titanium{} to:
      {==}
    case B.Armored{} to:
      {==}
    case B.Plastanium{} to:
      {==}
    case B.Junction{} to:
      {==}
    case B.Bridge{} to:
      {==}
    case B.Phase{} to:
      {==}
    case B.Sorter{} to:
      {==}
    case B.Inverted{} to:
      {==}
    case B.Router{} to:
      {==}
    case B.Distributor{} to:
      {==}
    case B.Overflow{} to:
      {==}
    case B.Underflow{} to:
      {==}
    case B.Unloader{} to:
      {==}
    case B.Driver{} to:
      {==}
    case B.Void{} None{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{} Some{l}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

def paid(ts: +List<B.Tile>, +h: M.Yes(B.all_modelled(ts))) -> M.Yes(Nat.is_le(Nat.add(need(any_smelter(ts), any_node(ts)), extra(ts)), E.items(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +item, +to, +ls}, +r}:
      +m = B.modelled(b) || B.unlinked(b, to)
      +s = any_smelter(r)
      +n = any_node(r)
      paid_step(need(C.is_oven_block(b) || s, is_node(b) || n), weight(b), extra(r), B.cost(b), need(s, n), E.items(r),
        need_step(b, s, n, unlinked_driver(b, to, M.left(m, B.all_modelled(r), h))), paid(r, M.right(m, B.all_modelled(r), h)))

def cheap_of(b: B.Block, +e: Nat, +h: M.Yes(Nat.is_le(Nat.add(weight(b), e), 2n))) -> M.Yes(cheap(b)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd(M.Yes(cheap(B.Titanium{})), M.clash(h))
    case B.Armored{}:
      Empty.absurd(M.Yes(cheap(B.Armored{})), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(cheap(B.Plastanium{})), M.clash(h))
    case B.Junction{}:
      Empty.absurd(M.Yes(cheap(B.Junction{})), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(M.Yes(cheap(B.Bridge{})), M.clash(h))
    case B.Phase{}:
      Empty.absurd(M.Yes(cheap(B.Phase{})), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(M.Yes(cheap(B.Sorter{})), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(M.Yes(cheap(B.Inverted{})), M.clash(h))
    case B.Router{}:
      Empty.absurd(M.Yes(cheap(B.Router{})), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(M.Yes(cheap(B.Distributor{})), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(M.Yes(cheap(B.Overflow{})), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(M.Yes(cheap(B.Underflow{})), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(M.Yes(cheap(B.Unloader{})), M.clash(h))
    case B.Driver{}:
      Empty.absurd(M.Yes(cheap(B.Driver{})), M.clash(h))
    case B.Void{}:
      Empty.absurd(M.Yes(cheap(B.Void{})), M.clash(h))

def light(ts: +List<B.Tile>, +h: M.Yes(Nat.is_le(extra(ts), 2n))) -> M.Yes(all_cheap(ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +b = B.block_of(t)
      M.joined(cheap(b), all_cheap(r), cheap_of(b, extra(r), h), light(r, A.le_trans(extra(r), Nat.add(weight(b), extra(r)), 2n, A.le_add_l(weight(b), extra(r)), h)))

def shift_same(ts: +List<B.Tile>) -> {extra(B.shift(ts)) == extra(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, x, y, rot, item, to, ls}, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(weight(b), z), extra(B.shift(r)), extra(r), shift_same(r))

# ---- No three conveyors ----

def belt_weight(b: B.Block, +h: M.Yes(is_conveyor(b))) -> {weight(b) == 1n : Nat}:
  match b:
    case B.Smelter{}:
      Empty.absurd({weight(B.Smelter{}) == 1n : Nat}, M.clash(h))
    case B.Node{}:
      Empty.absurd({weight(B.Node{}) == 1n : Nat}, M.clash(h))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd({weight(B.Titanium{}) == 1n : Nat}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({weight(B.Armored{}) == 1n : Nat}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({weight(B.Plastanium{}) == 1n : Nat}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({weight(B.Junction{}) == 1n : Nat}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({weight(B.Bridge{}) == 1n : Nat}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({weight(B.Phase{}) == 1n : Nat}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({weight(B.Sorter{}) == 1n : Nat}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({weight(B.Inverted{}) == 1n : Nat}, M.clash(h))
    case B.Router{}:
      Empty.absurd({weight(B.Router{}) == 1n : Nat}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({weight(B.Distributor{}) == 1n : Nat}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({weight(B.Overflow{}) == 1n : Nat}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({weight(B.Underflow{}) == 1n : Nat}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({weight(B.Unloader{}) == 1n : Nat}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({weight(B.Driver{}) == 1n : Nat}, M.clash(h))
    case B.Void{}:
      Empty.absurd({weight(B.Void{}) == 1n : Nat}, M.clash(h))

def head_belt(+t: B.Tile, +r: +List<B.Tile>, +u: B.Tile, +e: C.At(t <> r, 0n, u), +c: M.Yes(is_conveyor(B.block_of(u)))) -> {weight(B.block_of(t)) == 1n : Nat}:
  belt_weight(B.block_of(t), (%Equal.sym(B.Tile, t, u, C.some_eq(t, u, e)) : M.Yes(is_conveyor(B.block_of(_))); c))

def heavier(+w: Nat, +n: Nat, +e: Nat, +h: {w == 1n : Nat}, +g: M.Yes(Nat.is_le(n, e))) -> M.Yes(Nat.is_le(1n+n, Nat.add(w, e))):
  %Equal.sym(Nat, w, 1n, h) : M.Yes(Nat.is_le(1n+n, Nat.add(_, e)))
  g

def skip(+w: Nat, +n: Nat, +e: Nat, +g: M.Yes(Nat.is_le(n, e))) -> M.Yes(Nat.is_le(n, Nat.add(w, e))):
  A.le_trans(n, e, Nat.add(w, e), g, A.le_add_l(w, e))

def none_at(i: Nat, -t: B.Tile, e: C.At(Nil{}, i, t)) -> Empty:
  match i:
    case 0n:
      C.no_some(t, e)
    case 1n+j:
      C.no_some(t, e)

def one_belt(ts: +List<B.Tile>, i: Nat, +a: B.Tile, +ea: C.At(ts, i, a), +ca: M.Yes(is_conveyor(B.block_of(a)))) -> M.Yes(Nat.is_le(1n, extra(ts))):
  match ts i:
    case Nil{} +i:
      Empty.absurd(M.Yes(Nat.is_le(1n, 0n)), none_at(i, a, ea))
    case Con{+t, +r} 0n:
      heavier(weight(B.block_of(t)), 0n, extra(r), head_belt(t, r, a, ea, ca), A.zero_le(extra(r)))
    case Con{+t, +r} 1n++i:
      skip(weight(B.block_of(t)), 1n, extra(r), one_belt(r, i, a, ea, ca))

def two_belts(ts: +List<B.Tile>, i: Nat, j: Nat, +a: B.Tile, +b: B.Tile, +n: M.No(Nat.is_eq(i, j)), +ea: C.At(ts, i, a), +ca: M.Yes(is_conveyor(B.block_of(a))), +eb: C.At(ts, j, b), +cb: M.Yes(is_conveyor(B.block_of(b)))) ->
    M.Yes(Nat.is_le(2n, extra(ts))):
  match ts i j:
    case Nil{} +i j:
      Empty.absurd(M.Yes(Nat.is_le(2n, 0n)), none_at(i, a, ea))
    case Con{+t, +r} 0n 0n:
      Empty.absurd(M.Yes(Nat.is_le(2n, extra(t <> r))), A.true_false(n))
    case Con{+t, +r} 0n 1n++j:
      heavier(weight(B.block_of(t)), 1n, extra(r), head_belt(t, r, a, ea, ca), one_belt(r, j, b, eb, cb))
    case Con{+t, +r} 1n++i 0n:
      heavier(weight(B.block_of(t)), 1n, extra(r), head_belt(t, r, b, eb, cb), one_belt(r, i, a, ea, ca))
    case Con{+t, +r} 1n++i 1n++j:
      skip(weight(B.block_of(t)), 2n, extra(r), two_belts(r, i, j, a, b, n, ea, ca, eb, cb))

def three_belts(ts: +List<B.Tile>, i: Nat, j: Nat, k: Nat, +a: B.Tile, +b: B.Tile, +c: B.Tile, +n: M.No(Nat.is_eq(i, j)), +o: M.No(Nat.is_eq(i, k)), +p: M.No(Nat.is_eq(j, k)),
  +ea: C.At(ts, i, a), +ca: M.Yes(is_conveyor(B.block_of(a))), +eb: C.At(ts, j, b), +cb: M.Yes(is_conveyor(B.block_of(b))), +ec: C.At(ts, k, c), +cc: M.Yes(is_conveyor(B.block_of(c)))) -> M.Yes(Nat.is_le(3n, extra(ts))):
  match ts i j k:
    case Nil{} +i j k:
      Empty.absurd(M.Yes(Nat.is_le(3n, 0n)), none_at(i, a, ea))
    case Con{+t, +r} 0n 0n k:
      Empty.absurd(M.Yes(Nat.is_le(3n, extra(t <> r))), A.true_false(n))
    case Con{+t, +r} 0n 1n+j 0n:
      Empty.absurd(M.Yes(Nat.is_le(3n, extra(t <> r))), A.true_false(o))
    case Con{+t, +r} 0n 1n++j 1n++k:
      heavier(weight(B.block_of(t)), 2n, extra(r), head_belt(t, r, a, ea, ca), two_belts(r, j, k, b, c, p, eb, cb, ec, cc))
    case Con{+t, +r} 1n+i 0n 0n:
      Empty.absurd(M.Yes(Nat.is_le(3n, extra(t <> r))), A.true_false(p))
    case Con{+t, +r} 1n++i 0n 1n++k:
      heavier(weight(B.block_of(t)), 2n, extra(r), head_belt(t, r, b, eb, cb), two_belts(r, i, k, a, c, o, ea, ca, ec, cc))
    case Con{+t, +r} 1n++i 1n++j 0n:
      heavier(weight(B.block_of(t)), 2n, extra(r), head_belt(t, r, c, ec, cc), two_belts(r, i, j, a, b, n, ea, ca, eb, cb))
    case Con{+t, +r} 1n++i 1n++j 1n++k:
      skip(weight(B.block_of(t)), 3n, extra(r), three_belts(r, i, j, k, a, b, c, n, o, p, ea, ca, eb, cb, ec, cc))

# ---- A print has a node and a smelter ----

def or_first(a: Bool, -b: Bool, h: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(h))

def or_second(a: Bool, -b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def node_tile(t: B.Tile, k: Nat, +h: M.Yes(B.is_some(B.is_node_spot(Some{B.Spot{k, t}})))) -> M.Yes(is_node(B.block_of(t))):
  match t:
    case B.Tile{b, x, y, rot, item, to, ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Titanium{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Armored{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Plastanium{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Junction{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Bridge{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Phase{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Sorter{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Inverted{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Router{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Distributor{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Overflow{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Underflow{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Unloader{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Driver{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))
        case B.Void{}:
          Empty.absurd(M.Yes(False{}), M.clash(h))

def node_hit(b: Bool, +k: Nat, +t: B.Tile, +r: +List<B.Tile>, +x: Nat, +y: Nat, +h: M.Yes(B.is_some(B.is_node_spot(B.hit(b, k, t, u => B.find(r, 1n+k, x, y))))), g: M.Yes(B.is_some(B.is_node_spot(B.find(r, 1n+k, x, y)))) -> M.Yes(any_node(r))) ->
    M.Yes(is_node(B.block_of(t)) || any_node(r)):
  match b:
    case True{}:
      or_first(is_node(B.block_of(t)), any_node(r), node_tile(t, k, h))
    case False{}:
      or_second(is_node(B.block_of(t)), any_node(r), g(h))

def node_found(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +h: M.Yes(B.is_some(B.is_node_spot(B.find(ts, k, x, y))))) -> M.Yes(any_node(ts)):
  match ts:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{+t, +r}:
      node_hit(B.covers(t, x, y), k, t, r, x, y, h, g => node_found(r, 1n+k, x, y, g))

def grid_node(gs: +List<Game.Link>, +ts: +List<B.Tile>, +s: M.Yes(B.some_link(gs)), +h: M.Yes(B.all_nodes(gs, ts))) -> M.Yes(any_node(ts)):
  match gs:
    case Nil{}:
      Empty.absurd(M.Yes(any_node(ts)), M.clash(s))
    case Con{Game.Link{+x, +y}, +r}:
      node_found(ts, 0n, x, y, M.left(B.is_some(B.is_node_spot(B.find(ts, 0n, x, y))), B.all_nodes(r, ts), h))

def some_smelter(ts: +List<B.Tile>, +h: M.Yes(Nat.is_lt(0n, B.smelters(ts)))) -> M.Yes(any_smelter(ts)):
  match ts:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{B.Tile{b, x, y, rot, item, to, ls}, +r}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          some_smelter(r, h)
        case B.Conveyor{}:
          some_smelter(r, h)
        case B.Titanium{}:
          some_smelter(r, h)
        case B.Armored{}:
          some_smelter(r, h)
        case B.Plastanium{}:
          some_smelter(r, h)
        case B.Junction{}:
          some_smelter(r, h)
        case B.Bridge{}:
          some_smelter(r, h)
        case B.Phase{}:
          some_smelter(r, h)
        case B.Sorter{}:
          some_smelter(r, h)
        case B.Inverted{}:
          some_smelter(r, h)
        case B.Router{}:
          some_smelter(r, h)
        case B.Distributor{}:
          some_smelter(r, h)
        case B.Overflow{}:
          some_smelter(r, h)
        case B.Underflow{}:
          some_smelter(r, h)
        case B.Unloader{}:
          some_smelter(r, h)
        case B.Driver{}:
          some_smelter(r, h)
        case B.Void{}:
          some_smelter(r, h)

def slim_at(s: Bool, n: Bool, +e: Nat, +hs: M.Yes(s), +hn: M.Yes(n), +h: M.Yes(Nat.is_le(Nat.add(need(s, n), e), 65n))) -> M.Yes(Nat.is_le(e, 2n)):
  match s n:
    case True{} True{}:
      h
    case True{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(e, 2n)), M.clash(hn))
    case False{} n:
      Empty.absurd(M.Yes(Nat.is_le(e, 2n)), M.clash(hs))

# At most 65 for a print with a smelter and a node.
def slim(+ts: +List<B.Tile>, +m: M.Yes(B.all_modelled(ts)), +s: M.Yes(any_smelter(ts)), +n: M.Yes(any_node(ts)), +c: M.Yes(Nat.is_le(E.items(ts), 65n))) -> M.Yes(Nat.is_le(extra(ts), 2n)):
  slim_at(any_smelter(ts), any_node(ts), extra(ts), s, n, A.le_trans(Nat.add(need(any_smelter(ts), any_node(ts)), extra(ts)), E.items(ts), 65n, paid(ts, m), c))


# ---- What a block faces ----

def is_some(m: Maybe<&2, Nat>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{k}:
      True{}

def pick_set(f: B.Four, e: Game.Rot, +k: Nat, d: Game.Rot, +h: M.Yes(P.same_rot(e, d) || is_some(B.pick4(f, d)))) -> M.Yes(is_some(B.pick4(B.set4(f, e, k), d))):
  match f e d:
    case B.Four{a, b, c, f} Game.East{} Game.East{}:
      {==}
    case B.Four{a, b, c, f} Game.East{} Game.North{}:
      h
    case B.Four{a, b, c, f} Game.East{} Game.West{}:
      h
    case B.Four{a, b, c, f} Game.East{} Game.South{}:
      h
    case B.Four{a, b, c, f} Game.North{} Game.East{}:
      h
    case B.Four{a, b, c, f} Game.North{} Game.North{}:
      {==}
    case B.Four{a, b, c, f} Game.North{} Game.West{}:
      h
    case B.Four{a, b, c, f} Game.North{} Game.South{}:
      h
    case B.Four{a, b, c, f} Game.West{} Game.East{}:
      h
    case B.Four{a, b, c, f} Game.West{} Game.North{}:
      h
    case B.Four{a, b, c, f} Game.West{} Game.West{}:
      {==}
    case B.Four{a, b, c, f} Game.West{} Game.South{}:
      h
    case B.Four{a, b, c, f} Game.South{} Game.East{}:
      h
    case B.Four{a, b, c, f} Game.South{} Game.North{}:
      h
    case B.Four{a, b, c, f} Game.South{} Game.West{}:
      h
    case B.Four{a, b, c, f} Game.South{} Game.South{}:
      {==}

def pick_way(m: Maybe<&2, Game.Rot>, +k: Nat, +ws: +List<B.Way>, +d: Game.Rot, h: M.Yes(H.on_side(m, d) || is_some(B.pick4(B.four(ws), d)))) -> M.Yes(is_some(B.pick4(B.four(B.way_if(m, k, ws)), d))):
  match m:
    case None{}:
      h
    case Some{e}:
      pick_set(B.four(ws), e, k, d, h)

def near_hit(ts: +List<B.Tile>, j: Nat, +k: Nat, +p: B.Tile, +q: B.Tile, +d: Game.Rot, +e: C.At(ts, j, q), +h: M.Yes(H.on_side(B.touching(p, q), d))) -> M.Yes(is_some(B.pick4(B.four(B.near(ts, k, p)), d))):
  match ts j:
    case Nil{} +j:
      Empty.absurd(M.Yes(is_some(B.pick4(B.four(Nil{}), d))), none_at(j, q, e))
    case Con{+t, +r} 0n:
      pick_way(B.touching(p, t), k, B.near(r, 1n+k, p), d, or_first(H.on_side(B.touching(p, t), d), is_some(B.pick4(B.four(B.near(r, 1n+k, p)), d)),
        (%Equal.sym(B.Tile, t, q, C.some_eq(t, q, e)) : M.Yes(H.on_side(B.touching(p, _), d)); h)))
    case Con{+t, +r} 1n++j:
      pick_way(B.touching(p, t), k, B.near(r, 1n+k, p), d, or_second(H.on_side(B.touching(p, t), d), is_some(B.pick4(B.four(B.near(r, 1n+k, p)), d)), near_hit(r, j, 1n+k, p, q, d, e, h)))

def nat_eq(+i: Nat, +j: Nat, +e: {i == j : Nat}) -> {Some{i} == Some{j} : Maybe<&2, Nat>}:
  Equal.cong(Nat, Maybe<&2, Nat>, x => Some{x}, i, j, e)

def met_at(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +i: Nat, +j: Nat, +q: B.Tile, +a: Nat, +b: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +d: Game.Rot, +ap: M.Yes(B.apart(ts)),
  +e: C.At(ts, j, q), +h: M.Yes(H.on_side(B.touching(B.Tile{B.Conveyor{}, 1n+a, 1n+b, rot, set, to, ls}, q), d)), +g: {List.get(&2, B.Tile, ts, i) == m : Maybe<&2, B.Tile>}, +s: M.Yes(H.touches(m, B.Tile{B.Conveyor{}, 1n+a, 1n+b, rot, set, to, ls}, d))) -> {i == j : Nat}:
  match m:
    case None{}:
      Empty.absurd({i == j : Nat}, M.clash(s))
    case Some{+u}:
      C.one_block(ts, i, j, u, q, C.cell_by(1n+a, 1n+b, d), g, e, C.front_of(u, d, B.Conveyor{}, a, b, rot, set, to, ls, {==}, s), C.front_of(q, d, B.Conveyor{}, a, b, rot, set, to, ls, {==}, h), ap)

def front_go(m: Maybe<&2, Nat>, +ts: +List<B.Tile>, +j: Nat, +q: B.Tile, +a: Nat, +b: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +d: Game.Rot, +ap: M.Yes(B.apart(ts)),
  +e: C.At(ts, j, q), +h: M.Yes(H.on_side(B.touching(B.Tile{B.Conveyor{}, 1n+a, 1n+b, rot, set, to, ls}, q), d)), +s: M.Yes(is_some(m)), +o: M.Yes(H.side_ok(m, d, ts, B.Tile{B.Conveyor{}, 1n+a, 1n+b, rot, set, to, ls}))) -> {m == Some{j} : Maybe<&2, Nat>}:
  match m:
    case None{}:
      Empty.absurd({None{} == Some{j} : Maybe<&2, Nat>}, M.clash(s))
    case Some{+i}:
      nat_eq(i, j, met_at(List.get(&2, B.Tile, ts, i), ts, i, j, q, a, b, rot, set, to, ls, d, ap, e, h, {==}, o))

# The conveyor touches q on side d: that is what it finds there.
def front_is(+ts: +List<B.Tile>, +j: Nat, +q: B.Tile, +a: Nat, +b: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +d: Game.Rot, +ap: M.Yes(B.apart(ts)),
  +e: C.At(ts, j, q), +h: M.Yes(H.on_side(B.touching(B.Tile{B.Conveyor{}, 1n+a, 1n+b, rot, set, to, ls}, q), d))) ->
    {B.pick4(B.four(B.near(ts, 0n, B.Tile{B.Conveyor{}, 1n+a, 1n+b, rot, set, to, ls})), d) == Some{j} : Maybe<&2, Nat>}:
  +p = {B.Tile{B.Conveyor{}, 1n+a, 1n+b, rot, set, to, ls} : B.Tile}
  front_go(B.pick4(B.four(B.near(ts, 0n, p)), d), ts, j, q, a, b, rot, set, to, ls, d, ap, e, h, near_hit(ts, j, 0n, p, q, d, e, h), C.near_side(ts, p, d))

# ---- Two single tiles side by side ----

def beside1(+px: Nat, +py: Nat, +qx: Nat, +qy: Nat) -> Maybe<&2, Game.Rot>:
  +ox = Nat.is_lt(px, 1n+qx) && Nat.is_lt(qx, 1n+px)
  +oy = Nat.is_lt(py, 1n+qy) && Nat.is_lt(qy, 1n+py)
  M.toward(oy && Nat.is_eq(qx, 1n+px), ox && Nat.is_eq(qy, 1n+py), oy && Nat.is_eq(1n+qx, px), ox && Nat.is_eq(1n+qy, py))

def sides_of(+px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +pu: Nat, +pv: Nat, +qu: Nat, +qv: Nat) -> Maybe<&2, Game.Rot>:
  +ox = Nat.is_lt(px, qu) && Nat.is_lt(qx, pu)
  +oy = Nat.is_lt(py, qv) && Nat.is_lt(qy, pv)
  M.toward(oy && Nat.is_eq(qx, pu), ox && Nat.is_eq(qy, pv), oy && Nat.is_eq(qu, px), ox && Nat.is_eq(qv, py))

def side_eq(+px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +pu: Nat, +pv: Nat, +qu: Nat, +qv: Nat, +a: {1n+px == pu : Nat}, +b: {1n+py == pv : Nat}, +c: {1n+qx == qu : Nat}, +d: {1n+qy == qv : Nat}) ->
    {beside1(px, py, qx, qy) == sides_of(px, py, qx, qy, pu, pv, qu, qv) : Maybe<&2, Game.Rot>}:
  %a : {beside1(px, py, qx, qy) == sides_of(px, py, qx, qy, _, pv, qu, qv) : Maybe<&2, Game.Rot>}
  %b : {beside1(px, py, qx, qy) == sides_of(px, py, qx, qy, 1n+px, _, qu, qv) : Maybe<&2, Game.Rot>}
  %c : {beside1(px, py, qx, qy) == sides_of(px, py, qx, qy, 1n+px, 1n+py, _, qv) : Maybe<&2, Game.Rot>}
  %d : {beside1(px, py, qx, qy) == sides_of(px, py, qx, qy, 1n+px, 1n+py, 1n+qx, _) : Maybe<&2, Game.Rot>}
  {==}

def beside_is(+px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +pr: Game.Rot, +ps: Maybe<&2, M.Item>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +qr: Game.Rot, +qs: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>) ->
    {beside1(px, py, qx, qy) == B.touching(B.Tile{B.Conveyor{}, px, py, pr, ps, pt, pl}, B.Tile{B.Conveyor{}, qx, qy, qr, qs, qt, ql}) : Maybe<&2, Game.Rot>}:
  side_eq(px, py, qx, qy, Nat.add(px, 1n), Nat.add(py, 1n), Nat.add(qx, 1n), Nat.add(qy, 1n), A.add_comm(1n, px), A.add_comm(1n, py), A.add_comm(1n, qx), A.add_comm(1n, qy))

# The tile outside on side s of a cell, against the cell.
def outer_side(s: Game.Rot, +x: Nat, +y: Nat) -> Maybe<&2, Game.Rot>:
  match s:
    case Game.East{}:
      beside1(1n+x, y, x, y)
    case Game.North{}:
      beside1(x, 1n+y, x, y)
    case Game.West{}:
      beside1(x, y, 1n+x, y)
    case Game.South{}:
      beside1(x, y, x, 1n+y)

def out_at(s: Game.Rot, +x: Nat, +y: Nat) -> M.Yes(H.on_side(outer_side(s, x, y), B.back(s))):
  match s x y:
    case Game.East{} 0n 0n:
      {==}
    case Game.East{} 0n 1n++v:
      out_at(Game.East{}, 0n, v)
    case Game.East{} 1n++u +y:
      out_at(Game.East{}, u, y)
    case Game.North{} 0n 0n:
      {==}
    case Game.North{} 0n 1n++v:
      out_at(Game.North{}, 0n, v)
    case Game.North{} 1n++u +y:
      out_at(Game.North{}, u, y)
    case Game.West{} 0n 0n:
      {==}
    case Game.West{} 0n 1n++v:
      out_at(Game.West{}, 0n, v)
    case Game.West{} 1n++u +y:
      out_at(Game.West{}, u, y)
    case Game.South{} 0n 0n:
      {==}
    case Game.South{} 0n 1n++v:
      out_at(Game.South{}, 0n, v)
    case Game.South{} 1n++u +y:
      out_at(Game.South{}, u, y)

# The belt outside an inlet, seen from the belt inside.
def outer_faces(s: Game.Rot, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>) ->
    M.Yes(H.on_side(B.touching(B.outside(B.Conveyor{}, B.ahead(4n+x, 4n+y, s, 1n), B.back(s), None{}), B.Tile{B.Conveyor{}, 4n+x, 4n+y, rot, set, to, ls}), B.back(s))):
  match s:
    case Game.East{}:
      %beside_is(5n+x, 4n+y, 4n+x, 4n+y, Game.West{}, None{}, None{}, Nil{}, rot, set, to, ls) : M.Yes(H.on_side(_, Game.West{}))
      out_at(Game.East{}, x, y)
    case Game.North{}:
      %beside_is(4n+x, 5n+y, 4n+x, 4n+y, Game.South{}, None{}, None{}, Nil{}, rot, set, to, ls) : M.Yes(H.on_side(_, Game.South{}))
      out_at(Game.North{}, x, y)
    case Game.West{}:
      %beside_is(3n+x, 4n+y, 4n+x, 4n+y, Game.East{}, None{}, None{}, Nil{}, rot, set, to, ls) : M.Yes(H.on_side(_, Game.East{}))
      out_at(Game.West{}, x, y)
    case Game.South{}:
      %beside_is(4n+x, 3n+y, 4n+x, 4n+y, Game.North{}, None{}, None{}, Nil{}, rot, set, to, ls) : M.Yes(H.on_side(_, Game.North{}))
      out_at(Game.South{}, x, y)

# ---- The edge of the box ----

# A port looks out: the cell in front is not in the box.
def out_no(b: B.Bounds, +x: Nat, +y: Nat, s: Game.Rot, +o: M.Yes(B.looks_out(b, x, y, s)), +h: M.Yes(C.in_box(b, C.step_link(C.port_cell(x, y), s)))) -> Empty:
  match b s:
    case B.Bounds{+l, +lo, +r, +t} Game.East{}:
      A.lt_not_le(1n+x, r, M.right(Nat.is_le(l, 1n+x), Nat.is_lt(1n+x, r), M.left(Nat.is_le(l, 1n+x) && Nat.is_lt(1n+x, r), Nat.is_le(lo, y) && Nat.is_lt(y, t), h)), o)
    case B.Bounds{+l, +lo, +r, +t} Game.North{}:
      A.lt_not_le(1n+y, t, M.right(Nat.is_le(lo, 1n+y), Nat.is_lt(1n+y, t), M.right(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(lo, 1n+y) && Nat.is_lt(1n+y, t), h)), o)
    case B.Bounds{+l, +lo, +r, +t} Game.West{}:
      K.over(l, A.le_trans(1n+l, x, l, M.left(Nat.is_le(1n+l, x), Nat.is_lt(3n+x, 4n+r), M.left(Nat.is_le(1n+l, x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(lo, y) && Nat.is_lt(y, t), h)), o))
    case B.Bounds{+l, +lo, +r, +t} Game.South{}:
      K.over(lo, A.le_trans(1n+lo, y, lo, M.left(Nat.is_le(1n+lo, y), Nat.is_lt(3n+y, 4n+t), M.right(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(1n+lo, y) && Nat.is_lt(3n+y, 4n+t), h)), o))

# With ports out of both ends of a cell, two cells side by side don't fit in the box.
def thin(+l: Nat, +r: Nat, +x: Nat, +u: Nat, +a: M.Yes(Nat.is_le(r, 1n+x)), +b: M.Yes(Nat.is_le(x, l)), +c: M.Yes(Nat.is_le(4n+l, u)), +d: M.Yes(Nat.is_lt(1n+u, 4n+r))) -> Empty:
  A.lt_not_le(1n+u, 4n+r, d, A.le_trans(4n+r, 5n+x, 1n+u, a, A.le_trans(5n+x, 5n+l, 1n+u, b, c)))

def cell_x(+b: Nat, +lo: Nat, +r: Nat, +t: Nat, +u: Nat, +v: Nat, +h: M.Yes(C.in_box(B.Bounds{b, lo, r, t}, Game.Link{u, v}))) -> M.Yes(Nat.is_le(4n+b, u) && Nat.is_lt(u, 4n+r)):
  M.left(Nat.is_le(4n+b, u) && Nat.is_lt(u, 4n+r), Nat.is_le(4n+lo, v) && Nat.is_lt(v, 4n+t), h)

def cell_y(+b: Nat, +lo: Nat, +r: Nat, +t: Nat, +u: Nat, +v: Nat, +h: M.Yes(C.in_box(B.Bounds{b, lo, r, t}, Game.Link{u, v}))) -> M.Yes(Nat.is_le(4n+lo, v) && Nat.is_lt(v, 4n+t)):
  M.right(Nat.is_le(4n+b, u) && Nat.is_lt(u, 4n+r), Nat.is_le(4n+lo, v) && Nat.is_lt(v, 4n+t), h)

def narrow(b: B.Bounds, +x: Nat, +y: Nat, s: Game.Rot, +u: Nat, +v: Nat, +o: M.Yes(B.looks_out(b, x, y, s)), +p: M.Yes(B.looks_out(b, x, y, B.back(s))), +h: M.Yes(C.in_box(b, Game.Link{u, v})),
  +hx: M.Yes(C.in_box(b, Game.Link{1n+u, v})), +hy: M.Yes(C.in_box(b, Game.Link{u, 1n+v}))) -> Empty:
  match b s:
    case B.Bounds{+l, +lo, +r, +t} Game.East{}:
      thin(l, r, x, u, o, p, M.left(Nat.is_le(4n+l, u), Nat.is_lt(u, 4n+r), cell_x(l, lo, r, t, u, v, h)), M.right(Nat.is_le(4n+l, 1n+u), Nat.is_lt(1n+u, 4n+r), cell_x(l, lo, r, t, 1n+u, v, hx)))
    case B.Bounds{+l, +lo, +r, +t} Game.North{}:
      thin(lo, t, y, v, o, p, M.left(Nat.is_le(4n+lo, v), Nat.is_lt(v, 4n+t), cell_y(l, lo, r, t, u, v, h)), M.right(Nat.is_le(4n+lo, 1n+v), Nat.is_lt(1n+v, 4n+t), cell_y(l, lo, r, t, u, 1n+v, hy)))
    case B.Bounds{+l, +lo, +r, +t} Game.West{}:
      thin(l, r, x, u, p, o, M.left(Nat.is_le(4n+l, u), Nat.is_lt(u, 4n+r), cell_x(l, lo, r, t, u, v, h)), M.right(Nat.is_le(4n+l, 1n+u), Nat.is_lt(1n+u, 4n+r), cell_x(l, lo, r, t, 1n+u, v, hx)))
    case B.Bounds{+l, +lo, +r, +t} Game.South{}:
      thin(lo, t, y, v, p, o, M.left(Nat.is_le(4n+lo, v), Nat.is_lt(v, 4n+t), cell_y(l, lo, r, t, u, v, h)), M.right(Nat.is_le(4n+lo, 1n+v), Nat.is_lt(1n+v, 4n+t), cell_y(l, lo, r, t, u, 1n+v, hy)))


# ---- The lists of the smelter ----

def tile_up(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, ls}:
      B.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(ls)}

def spot_up(m: Maybe<&2, B.Spot>) -> Maybe<&2, B.Spot>:
  match m:
    case None{}:
      None{}
    case Some{B.Spot{k, t}}:
      Some{B.Spot{k, tile_up(t)}}

def hit_up(b: Bool, +k: Nat, +t: B.Tile, +r: +List<B.Tile>, +x: Nat, +y: Nat, h: {B.find(B.shift(r), 1n+k, 4n+x, 4n+y) == spot_up(B.find(r, 1n+k, x, y)) : Maybe<&2, B.Spot>}) ->
    {B.hit(b, k, tile_up(t), u => B.find(B.shift(r), 1n+k, 4n+x, 4n+y)) == spot_up(B.hit(b, k, t, u => B.find(r, 1n+k, x, y))) : Maybe<&2, B.Spot>}:
  match b:
    case True{}:
      {==}
    case False{}:
      h

def find_up(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) -> {B.find(B.shift(ts), k, 4n+x, 4n+y) == spot_up(B.find(ts, k, x, y)) : Maybe<&2, B.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +tx, +ty, +rot, +item, +to, +ls}, +r}:
      hit_up(B.covers(B.Tile{b, tx, ty, rot, item, to, ls}, x, y), k, B.Tile{b, tx, ty, rot, item, to, ls}, r, x, y, find_up(r, 1n+k, x, y))

def cheap_up(ts: +List<B.Tile>, +h: M.Yes(all_cheap(ts))) -> M.Yes(all_cheap(B.shift(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, x, y, rot, item, to, ls}, +r}:
      M.joined(cheap(b), all_cheap(B.shift(r)), M.left(cheap(b), all_cheap(r), h), cheap_up(r, M.right(cheap(b), all_cheap(r), h)))

def cheap_at(ts: +List<B.Tile>, i: Nat, +t: B.Tile, +h: M.Yes(all_cheap(ts)), +e: C.At(ts, i, t)) -> M.Yes(cheap(B.block_of(t))):
  match ts i:
    case Nil{} +i:
      Empty.absurd(M.Yes(cheap(B.block_of(t))), none_at(i, t, e))
    case Con{+u, +r} 0n:
      %C.some_eq(u, t, e) : M.Yes(cheap(B.block_of(_)))
      M.left(cheap(B.block_of(u)), all_cheap(r), h)
    case Con{+u, +r} 1n++j:
      cheap_at(r, j, t, M.right(cheap(B.block_of(u)), all_cheap(r), h), e)

def cheap_phase(b: B.Block, +h: M.Yes(cheap(b))) -> {B.is_phase(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd({B.is_phase(B.Titanium{}) == False{} : Bool}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.is_phase(B.Armored{}) == False{} : Bool}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.is_phase(B.Plastanium{}) == False{} : Bool}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.is_phase(B.Junction{}) == False{} : Bool}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.is_phase(B.Bridge{}) == False{} : Bool}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.is_phase(B.Phase{}) == False{} : Bool}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.is_phase(B.Sorter{}) == False{} : Bool}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.is_phase(B.Inverted{}) == False{} : Bool}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.is_phase(B.Router{}) == False{} : Bool}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.is_phase(B.Distributor{}) == False{} : Bool}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.is_phase(B.Overflow{}) == False{} : Bool}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.is_phase(B.Underflow{}) == False{} : Bool}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.is_phase(B.Unloader{}) == False{} : Bool}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({B.is_phase(B.Driver{}) == False{} : Bool}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.is_phase(B.Void{}) == False{} : Bool}, M.clash(h))

def is_spot(m: Maybe<&2, B.Spot>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{s}:
      True{}

def tile_plain(t: B.Tile, +k: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +rate: Rate.Rate, +h: M.Yes(cheap(B.block_of(t)))) -> {C.crossed_at(Some{B.Spot{k, t}}, x, y, s, rate) == False{} : Bool}:
  match t:
    case B.Tile{+b, tx, ty, rot, item, +to, ls}:
      %Equal.sym(Bool, B.is_phase(b), False{}, cheap_phase(b, h)) : {(_ && (B.fast(rate) && C.aims(to, C.spot_out(x, y, s, C.G2{})))) == False{} : Bool}
      {==}

def hit_plain(b: Bool, +k: Nat, +t: B.Tile, +us: +List<B.Tile>, +w: +List<B.Tile>, +u: Nat, +v: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +rate: Rate.Rate, +h: M.Yes(cheap(B.block_of(t))),
  +f: M.Yes(is_spot(B.hit(b, k, t, z => B.find(us, 1n+k, u, v)))), g: M.Yes(is_spot(B.find(us, 1n+k, u, v))) -> {C.crossed_at(B.find(List.append(&2, B.Tile, us, w), 1n+k, u, v), x, y, s, rate) == False{} : Bool}) ->
    {C.crossed_at(B.hit(b, k, t, z => B.find(List.append(&2, B.Tile, us, w), 1n+k, u, v)), x, y, s, rate) == False{} : Bool}:
  match b:
    case True{}:
      tile_plain(t, k, x, y, s, rate, h)
    case False{}:
      g(f)

def port_plain(us: +List<B.Tile>, +k: Nat, +w: +List<B.Tile>, +u: Nat, +v: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +rate: Rate.Rate, +h: M.Yes(all_cheap(us)), +f: M.Yes(is_spot(B.find(us, k, u, v)))) ->
    {C.crossed_at(B.find(List.append(&2, B.Tile, us, w), k, u, v), x, y, s, rate) == False{} : Bool}:
  match us:
    case Nil{}:
      Empty.absurd({C.crossed_at(B.find(w, k, u, v), x, y, s, rate) == False{} : Bool}, M.clash(f))
    case Con{+t, +r}:
      hit_plain(B.covers(t, u, v), k, t, r, w, u, v, x, y, s, rate, M.left(cheap(B.block_of(t)), all_cheap(r), h), f, g => port_plain(r, 1n+k, w, u, v, x, y, s, rate, M.right(cheap(B.block_of(t)), all_cheap(r), h), g))

def spot_there(m: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +s: Game.Rot, +i: M.Item, +rate: Rate.Rate, +h: M.Yes(B.inlet_at(m, b, x, y, s, i, rate))) -> M.Yes(is_spot(spot_up(m))):
  match m:
    case None{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Some{B.Spot{k, t}}:
      {==}

def no_cross(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +w: +List<B.Tile>, +b: B.Bounds, +h: M.Yes(all_cheap(tiles)), +ok: M.Yes(B.inlets_ok(ins, tiles, b))) -> M.No(C.crossed_in(ins, List.append(&2, B.Tile, B.shift(tiles), w))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +s, +i, +rate}, +r}:
      +ts = List.append(&2, B.Tile, B.shift(tiles), w)
      %Equal.sym(Bool, C.crossed_at(C.find_at(ts, C.port_cell(x, y), 0n), x, y, s, rate), False{}, port_plain(B.shift(tiles), 0n, w, 4n+x, 4n+y, x, y, s, rate, cheap_up(tiles, h),
        (%Equal.sym(Maybe<&2, B.Spot>, B.find(B.shift(tiles), 0n, 4n+x, 4n+y), spot_up(B.find(tiles, 0n, x, y)), find_up(tiles, 0n, x, y)) : M.Yes(is_spot(_));
          spot_there(B.find(tiles, 0n, x, y), b, x, y, s, i, rate, M.left(B.inlet_at(B.find(tiles, 0n, x, y), b, x, y, s, i, rate), B.inlets_ok(r, tiles, b), ok))))) : M.No(_ || C.crossed_in(r, ts))
      no_cross(r, tiles, w, b, h, M.right(B.inlet_at(B.find(tiles, 0n, x, y), b, x, y, s, i, rate), B.inlets_ok(r, tiles, b), ok))

def leap_go(c: Bool, +o: Bool, +a: Bool, +e: Bool, +h: M.No(c || o), g: M.No(o) -> M.No(e)) -> M.No((c && a) || e):
  match c:
    case True{}:
      Empty.absurd(M.No(a || e), A.true_false(h))
    case False{}:
      g(h)

def no_leap(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +i: Nat, +q: B.Tile, +h: M.No(C.crossed_in(ins, ts))) -> M.No(X.leap_in(ins, ts, i, q)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +s, +it, +rate}, +r}:
      leap_go(C.crossed_at(C.find_at(ts, C.port_cell(x, y), 0n), x, y, s, rate), C.crossed_in(r, ts),
        (X.is_here(C.find_at(ts, C.port_cell(x, y), 0n), i) || X.is_here(C.find_at(ts, C.spot_out(x, y, s, C.G2{}), 0n), i)) && X.beside(q, C.port_cell(x, y)), X.leap_in(r, ts, i, q), h, g => no_leap(r, ts, i, q, g))

def no_leaps(m: Maybe<&2, B.Tile>, +ins: +List<P.Inlet>, +ts: +List<B.Tile>, +i: Nat, +h: M.No(C.crossed_in(ins, ts))) -> M.No(X.leaps(ins, ts, i, m)):
  match m:
    case None{}:
      {==}
    case Some{+q}:
      no_leap(ins, ts, i, q, h)

# Block p hands the item to block q.
def Hands(+ts: +List<B.Tile>, +item: M.Item, +p: Nat, +q: Nat) -> Data:
  M.Yes(C.joined_at(List.get(&2, B.Tile, ts, p), List.get(&2, B.Tile, ts, q), ts, item, p, q))

def or_none(a: Bool, +b: Bool, +n: M.No(b), +h: M.Yes(a || b)) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), A.false_true(Equal.trans(Bool, False{}, b, True{}, Equal.sym(Bool, b, False{}, n), h)))

def hand_of(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +n: Nat, +item: M.Item, +p: Nat, +q: Nat, +c: M.No(C.crossed_in(ins, ts)), +h: M.Yes(X.hands2(ins, ts, n, item, p, q))) -> Hands(ts, item, p, q):
  +j = C.joined_at(List.get(&2, B.Tile, ts, p), List.get(&2, B.Tile, ts, q), ts, item, p, q)
  +l = X.leaps(ins, ts, p, List.get(&2, B.Tile, ts, q))
  or_none(j, l, no_leaps(List.get(&2, B.Tile, ts, q), ins, ts, p, c), M.left(j || l, C.suits(C.letter(p, n, ts), C.letter(q, n, ts)), h))

def hand_tiles(+ts: +List<B.Tile>, +item: M.Item, +p: Nat, +q: Nat, +t: B.Tile, +u: B.Tile, +et: C.At(ts, p, t), +eu: C.At(ts, q, u), +h: Hands(ts, item, p, q)) -> M.Yes(C.joins(t, u, ts, item, p, q)):
  %et : M.Yes(C.joined_at(_, Some{u}, ts, item, p, q))
  %eu : M.Yes(C.joined_at(List.get(&2, B.Tile, ts, p), _, ts, item, p, q))
  h

def is_quiet(b: B.Block) -> Bool:
  match b:
    case B.Conveyor{}:
      True{}
    case B.Void{}:
      True{}
    case o:
      False{}

def no_draw(b: B.Block, q: B.Tile, +item: M.Item, +k: M.Yes(is_quiet(b))) -> M.No(C.draws(b, q, item)):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.No(C.draws(B.Smelter{}, q, item)), M.clash(k))
    case B.Node{}:
      Empty.absurd(M.No(C.draws(B.Node{}, q, item)), M.clash(k))
    case B.Conveyor{}:
      match q:
        case B.Tile{qb, x, y, rot, set, to, ls}:
          match qb:
            case B.Smelter{}:
              {==}
            case B.Node{}:
              {==}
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
              {==}
            case B.Phase{}:
              {==}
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
    case B.Titanium{}:
      Empty.absurd(M.No(C.draws(B.Titanium{}, q, item)), M.clash(k))
    case B.Armored{}:
      Empty.absurd(M.No(C.draws(B.Armored{}, q, item)), M.clash(k))
    case B.Plastanium{}:
      Empty.absurd(M.No(C.draws(B.Plastanium{}, q, item)), M.clash(k))
    case B.Junction{}:
      Empty.absurd(M.No(C.draws(B.Junction{}, q, item)), M.clash(k))
    case B.Bridge{}:
      Empty.absurd(M.No(C.draws(B.Bridge{}, q, item)), M.clash(k))
    case B.Phase{}:
      Empty.absurd(M.No(C.draws(B.Phase{}, q, item)), M.clash(k))
    case B.Sorter{}:
      Empty.absurd(M.No(C.draws(B.Sorter{}, q, item)), M.clash(k))
    case B.Inverted{}:
      Empty.absurd(M.No(C.draws(B.Inverted{}, q, item)), M.clash(k))
    case B.Router{}:
      Empty.absurd(M.No(C.draws(B.Router{}, q, item)), M.clash(k))
    case B.Distributor{}:
      Empty.absurd(M.No(C.draws(B.Distributor{}, q, item)), M.clash(k))
    case B.Overflow{}:
      Empty.absurd(M.No(C.draws(B.Overflow{}, q, item)), M.clash(k))
    case B.Underflow{}:
      Empty.absurd(M.No(C.draws(B.Underflow{}, q, item)), M.clash(k))
    case B.Unloader{}:
      Empty.absurd(M.No(C.draws(B.Unloader{}, q, item)), M.clash(k))
    case B.Driver{}:
      Empty.absurd(M.No(C.draws(B.Driver{}, q, item)), M.clash(k))
    case B.Void{}:
      match q:
        case B.Tile{qb, x, y, rot, set, to, ls}:
          match qb:
            case B.Smelter{}:
              {==}
            case B.Node{}:
              {==}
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
              {==}
            case B.Phase{}:
              {==}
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

def no_hit(m: Maybe<&2, B.Spot>, +x: Nat, +y: Nat, +u: Nat, +v: Nat) -> {B.link_hit(m, B.Conveyor{}, x, y, u, v) == None{} : Maybe<&2, B.Way>}:
  match m:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, qx, qy, r, i, to, ls}}}:
      {==}

def unlinked_conveyor(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>) -> {B.link_way(ts, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}) == None{} : Maybe<&2, B.Way>}:
  match to:
    case None{}:
      {==}
    case Some{Game.Link{+u, +v}}:
      no_hit(B.find(ts, 0n, u, v), x, y, u, v)

def or_four(a: Bool, +h: M.Yes(a || (a || (a || a)))) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def meets_front(m: Maybe<&2, Game.Rot>, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat,
  +h: M.Yes(C.meets(m, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, q, ts, item, i))) -> M.Yes(H.on_side(m, rot)):
  match m:
    case None{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Some{+out}:
      +p = {B.Tile{B.Conveyor{}, x, y, rot, set, to, ls} : B.Tile}
      +g = C.gives_some(p, ts, i, out, item)
      +k = C.takes(q, ts, out, True{}, item)
      or_four(P.same_rot(out, rot), M.left(g, k, or_none(g && k, C.draws(B.Conveyor{}, q, item), no_draw(B.Conveyor{}, q, item, {==}), h)))

# A conveyor that hands on touches what it faces.
def faces(+x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +j: Nat,
  +h: M.Yes(C.joins(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, q, ts, item, i, j))) -> M.Yes(H.on_side(B.touching(B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, q), rot)):
  +p = {B.Tile{B.Conveyor{}, x, y, rot, set, to, ls} : B.Tile}
  +m = C.meets(B.touching(p, q), p, q, ts, item, i)
  meets_front(B.touching(p, q), x, y, rot, set, to, ls, q, ts, item, i,
    or_none(m, C.linked_to(B.link_way(ts, p), j) || False{}, (%Equal.sym(Maybe<&2, B.Way>, B.link_way(ts, p), None{}, unlinked_conveyor(ts, x, y, rot, set, to, ls)) : M.No(C.linked_to(_, j) || False{}); {==}), h))

def meets_void(m: Maybe<&2, Game.Rot>, +x: Nat, +y: Nat, +rot: Game.Rot, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +h: M.Yes(C.meets(m, B.Tile{B.Void{}, x, y, rot, None{}, None{}, Nil{}}, q, ts, item, i))) -> Empty:
  match m:
    case None{}:
      M.clash(h)
    case Some{+out}:
      A.false_true(Equal.trans(Bool, False{}, C.draws(B.Void{}, q, item), True{}, Equal.sym(Bool, C.draws(B.Void{}, q, item), False{}, no_draw(B.Void{}, q, item, {==})), h))

# The sink behind an outlet hands nothing on.
def void_no(+x: Nat, +y: Nat, +rot: Game.Rot, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +j: Nat, +h: M.Yes(C.joins(B.Tile{B.Void{}, x, y, rot, None{}, None{}, Nil{}}, q, ts, item, i, j))) -> Empty:
  +p = {B.Tile{B.Void{}, x, y, rot, None{}, None{}, Nil{}} : B.Tile}
  meets_void(B.touching(p, q), x, y, rot, q, ts, item, i, or_none(C.meets(B.touching(p, q), p, q, ts, item, i), False{}, {==}, h))


# ---- One conveyor for both ----

def mine(a: C.Letter) -> Bool:
  match a:
    case C.Mover{}:
      True{}
    case C.Oven{}:
      True{}
    case C.Far{}:
      False{}
    case C.Idle{}:
      False{}

def left_get(us: +List<B.Tile>, +w: +List<B.Tile>, k: Nat, +h: M.Yes(Nat.is_lt(k, B.tlen(us)))) -> {List.get(&2, B.Tile, List.append(&2, B.Tile, us, w), k) == List.get(&2, B.Tile, us, k) : Maybe<&2, B.Tile>}:
  match us k:
    case Nil{} 0n:
      Empty.absurd({List.get(&2, B.Tile, w, 0n) == List.get(&2, B.Tile, Nil{}, 0n) : Maybe<&2, B.Tile>}, M.clash(h))
    case Nil{} 1n++j:
      Empty.absurd({List.get(&2, B.Tile, w, 1n+j) == List.get(&2, B.Tile, Nil{}, 1n+j) : Maybe<&2, B.Tile>}, M.clash(h))
    case Con{t, r} 0n:
      {==}
    case Con{t, +r} 1n++j:
      left_get(r, w, j, h)

def far_not(m: Maybe<&2, B.Tile>, +l: C.Letter, +o: M.Yes(mine(l)), +e: {C.letter_in(False{}, m) == l : C.Letter}) -> Empty:
  match m:
    case None{}:
      M.clash(Equal.trans(Bool, False{}, mine(l), True{}, Equal.cong(C.Letter, Bool, mine, C.Idle{}, l, e), o))
    case Some{t}:
      M.clash(Equal.trans(Bool, False{}, mine(l), True{}, Equal.cong(C.Letter, Bool, mine, C.Far{}, l, e), o))

def Lettered(+us: +List<B.Tile>, +k: Nat, +l: C.Letter) -> Type:
  &t:B.Tile -> (C.At(us, k, t) & {C.block_letter(B.block_of(t)) == l : C.Letter})

def near_letter(m: Maybe<&2, B.Tile>, +us: +List<B.Tile>, +k: Nat, +l: C.Letter, +o: M.Yes(mine(l)), +g: {List.get(&2, B.Tile, us, k) == m : Maybe<&2, B.Tile>}, +e: {C.letter_in(True{}, m) == l : C.Letter}) -> Lettered(us, k, l):
  match m:
    case None{}:
      Empty.absurd(Lettered(us, k, l), M.clash(Equal.trans(Bool, False{}, mine(l), True{}, Equal.cong(C.Letter, Bool, mine, C.Idle{}, l, e), o)))
    case Some{+t}:
      (t, (g, e))

def lettered_go(b: Bool, +us: +List<B.Tile>, +w: +List<B.Tile>, +k: Nat, +l: C.Letter, +o: M.Yes(mine(l)), +lt: {Nat.is_lt(k, B.tlen(us)) == b : Bool}, +e: {C.letter_in(b, List.get(&2, B.Tile, List.append(&2, B.Tile, us, w), k)) == l : C.Letter}) -> Lettered(us, k, l):
  match b:
    case True{}:
      near_letter(List.get(&2, B.Tile, us, k), us, k, l, o, {==}, (%left_get(us, w, k, lt) : {C.letter_in(True{}, _) == l : C.Letter}; e))
    case False{}:
      Empty.absurd(Lettered(us, k, l), far_not(List.get(&2, B.Tile, List.append(&2, B.Tile, us, w), k), l, o, e))

# The letter Mover or Oven names one of the print's own tiles.
def lettered(+us: +List<B.Tile>, +w: +List<B.Tile>, +k: Nat, +l: C.Letter, +o: M.Yes(mine(l)), +e: {C.letter(k, B.tlen(us), List.append(&2, B.Tile, us, w)) == l : C.Letter}) -> Lettered(us, k, l):
  lettered_go(Nat.is_lt(k, B.tlen(us)), us, w, k, l, o, {==}, e)

def oven_letter(l: C.Letter) -> Bool:
  match l:
    case C.Oven{}:
      True{}
    case o:
      False{}

def moves(b: B.Block, +c: M.Yes(cheap(b)), +e: {C.block_letter(b) == C.Mover{} : C.Letter}) -> M.Yes(is_conveyor(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Yes(is_conveyor(B.Smelter{})), M.clash(Equal.cong(C.Letter, Bool, x => C.is_mover(x), C.Oven{}, C.Mover{}, e)))
    case B.Node{}:
      Empty.absurd(M.Yes(is_conveyor(B.Node{})), M.clash(Equal.cong(C.Letter, Bool, x => C.is_mover(x), C.Idle{}, C.Mover{}, e)))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd(M.Yes(is_conveyor(B.Titanium{})), M.clash(c))
    case B.Armored{}:
      Empty.absurd(M.Yes(is_conveyor(B.Armored{})), M.clash(c))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(is_conveyor(B.Plastanium{})), M.clash(c))
    case B.Junction{}:
      Empty.absurd(M.Yes(is_conveyor(B.Junction{})), M.clash(c))
    case B.Bridge{}:
      Empty.absurd(M.Yes(is_conveyor(B.Bridge{})), M.clash(c))
    case B.Phase{}:
      Empty.absurd(M.Yes(is_conveyor(B.Phase{})), M.clash(c))
    case B.Sorter{}:
      Empty.absurd(M.Yes(is_conveyor(B.Sorter{})), M.clash(c))
    case B.Inverted{}:
      Empty.absurd(M.Yes(is_conveyor(B.Inverted{})), M.clash(c))
    case B.Router{}:
      Empty.absurd(M.Yes(is_conveyor(B.Router{})), M.clash(c))
    case B.Distributor{}:
      Empty.absurd(M.Yes(is_conveyor(B.Distributor{})), M.clash(c))
    case B.Overflow{}:
      Empty.absurd(M.Yes(is_conveyor(B.Overflow{})), M.clash(c))
    case B.Underflow{}:
      Empty.absurd(M.Yes(is_conveyor(B.Underflow{})), M.clash(c))
    case B.Unloader{}:
      Empty.absurd(M.Yes(is_conveyor(B.Unloader{})), M.clash(c))
    case B.Driver{}:
      Empty.absurd(M.Yes(is_conveyor(B.Driver{})), M.clash(c))
    case B.Void{}:
      Empty.absurd(M.Yes(is_conveyor(B.Void{})), M.clash(c))

def ovens(b: B.Block, +c: M.Yes(cheap(b)), +e: {C.block_letter(b) == C.Oven{} : C.Letter}) -> M.Yes(C.is_oven_block(b)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Node{})), M.clash(Equal.cong(C.Letter, Bool, x => oven_letter(x), C.Idle{}, C.Oven{}, e)))
    case B.Conveyor{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Conveyor{})), M.clash(Equal.cong(C.Letter, Bool, x => oven_letter(x), C.Mover{}, C.Oven{}, e)))
    case B.Titanium{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Titanium{})), M.clash(c))
    case B.Armored{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Armored{})), M.clash(c))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Plastanium{})), M.clash(c))
    case B.Junction{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Junction{})), M.clash(c))
    case B.Bridge{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Bridge{})), M.clash(c))
    case B.Phase{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Phase{})), M.clash(c))
    case B.Sorter{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Sorter{})), M.clash(c))
    case B.Inverted{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Inverted{})), M.clash(c))
    case B.Router{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Router{})), M.clash(c))
    case B.Distributor{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Distributor{})), M.clash(c))
    case B.Overflow{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Overflow{})), M.clash(c))
    case B.Underflow{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Underflow{})), M.clash(c))
    case B.Unloader{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Unloader{})), M.clash(c))
    case B.Driver{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Driver{})), M.clash(c))
    case B.Void{}:
      Empty.absurd(M.Yes(C.is_oven_block(B.Void{})), M.clash(c))

def letter_own(+us: +List<B.Tile>, +w: +List<B.Tile>, +k: Nat, +t: B.Tile, +e: C.At(us, k, t)) -> {C.letter(k, B.tlen(us), List.append(&2, B.Tile, us, w)) == C.block_letter(B.block_of(t)) : C.Letter}:
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, List.append(&2, B.Tile, us, w), k), Some{t}, C.at_left(us, k, w, t, e)) : {C.letter_in(Nat.is_lt(k, B.tlen(us)), _) == C.block_letter(B.block_of(t)) : C.Letter}
  %Equal.sym(Bool, Nat.is_lt(k, B.tlen(us)), True{}, C.at_short(us, k, t, e)) : {C.letter_in(_, Some{t}) == C.block_letter(B.block_of(t)) : C.Letter}
  {==}

def is_conv(b: B.Block, +h: M.Yes(is_conveyor(b))) -> {b == B.Conveyor{} : B.Block}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.Smelter{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Node{}:
      Empty.absurd({B.Node{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd({B.Titanium{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.Armored{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.Plastanium{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.Junction{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.Bridge{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.Phase{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.Sorter{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.Inverted{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.Router{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.Distributor{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.Overflow{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.Underflow{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.Unloader{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({B.Driver{} == B.Conveyor{} : B.Block}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.Void{} == B.Conveyor{} : B.Block}, M.clash(h))

def is_oven(b: B.Block, +h: M.Yes(C.is_oven_block(b))) -> {b == B.Smelter{} : B.Block}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({B.Node{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({B.Conveyor{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({B.Titanium{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.Armored{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.Plastanium{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.Junction{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.Bridge{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.Phase{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.Sorter{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.Inverted{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.Router{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.Distributor{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.Overflow{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.Underflow{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.Unloader{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({B.Driver{} == B.Smelter{} : B.Block}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.Void{} == B.Smelter{} : B.Block}, M.clash(h))

# The print's own tiles us and what is around: apart, cheap and at most two conveyors.
def Room(+us: +List<B.Tile>, +w: +List<B.Tile>) -> Data:
  M.Both(M.Yes(B.apart(List.append(&2, B.Tile, us, w))), M.Both(M.Yes(all_cheap(us)), M.Yes(Nat.is_le(extra(us), 2n))))

type Way is Data:
  Way{a: Nat, b: Nat, rot: Game.Rot, set: Maybe<&2, M.Item>, to: Maybe<&2, Game.Link>, ls: +List<Game.Link>, at: Nat, x: Nat, y: Nat, r: Game.Rot}

def way_belt(z: Way) -> B.Tile:
  match z:
    case Way{a, b, rot, set, to, ls, at, x, y, r}:
      B.Tile{B.Conveyor{}, 1n+a, 1n+b, rot, set, to, ls}

def way_sink(z: Way) -> B.Tile:
  match z:
    case Way{a, b, rot, set, to, ls, at, x, y, r}:
      B.Tile{B.Void{}, x, y, r, None{}, None{}, Nil{}}

def way_at(z: Way) -> Nat:
  match z:
    case Way{a, b, rot, set, to, ls, at, x, y, r}:
      at

def way_cell(z: Way) -> Game.Link:
  match z:
    case Way{+a, +b, rot, set, to, ls, at, x, y, r}:
      C.cell_by(1n+a, 1n+b, rot)

# The own conveyor o faces a sink.
def Exit(+us: +List<B.Tile>, +w: +List<B.Tile>, +o: Nat, +z: Way) -> Data:
  M.Both(C.At(us, o, way_belt(z)), M.Both(C.At(List.append(&2, B.Tile, us, w), way_at(z), way_sink(z)), M.Yes(C.over_link(way_sink(z), way_cell(z)))))

def exit_hits(+us: +List<B.Tile>, +w: +List<B.Tile>, +o: Nat, z: Way, +rm: Room(us, w), +ex: Exit(us, w, o, z), +item: M.Item, +k: Nat, +u: B.Tile, +eu: C.At(List.append(&2, B.Tile, us, w), k, u), +h: Hands(List.append(&2, B.Tile, us, w), item, o, k)) -> {u == way_sink(z) : B.Tile}:
  match z:
    case Way{+a, +b, +rot, +set, +to, +ls, +at, +x, +y, +r}:
      (+ap, more) = rm
      (+eo, rest) = ex
      (+ev, +ov) = rest
      +ts = List.append(&2, B.Tile, us, w)
      +p = {B.Tile{B.Conveyor{}, 1n+a, 1n+b, rot, set, to, ls} : B.Tile}
      +v = {B.Tile{B.Void{}, x, y, r, None{}, None{}, Nil{}} : B.Tile}
      +cell = C.cell_by(1n+a, 1n+b, rot)
      +i = {C.one_block(ts, k, at, u, v, cell, eu, ev, C.front_of(u, rot, B.Conveyor{}, a, b, rot, set, to, ls, {==}, faces(1n+a, 1n+b, rot, set, to, ls, u, ts, item, o, k, hand_tiles(ts, item, o, k, p, u, C.at_left(us, o, w, p, eo), eu, h))), ov, ap) : {k == at : Nat}}
      C.at_same(ts, at, u, v, (%i : C.At(ts, _, u); eu), ev)

def not_sink(z: Way, +u: B.Tile, +c: M.Yes(cheap(B.block_of(u))), +e: {u == way_sink(z) : B.Tile}) -> Empty:
  match z:
    case Way{a, b, rot, set, to, ls, at, x, y, r}:
      M.clash((%e : M.Yes(cheap(B.block_of(_))); c))

# The conveyor of the outlet hands to no block of the print.
def exit_no(+us: +List<B.Tile>, +w: +List<B.Tile>, +o: Nat, +z: Way, +rm: Room(us, w), +ex: Exit(us, w, o, z), +item: M.Item, +k: Nat, +u: B.Tile, +eu: C.At(us, k, u), +h: Hands(List.append(&2, B.Tile, us, w), item, o, k)) -> Empty:
  (+ap, more) = rm
  (+ch, xt) = more
  not_sink(z, u, cheap_at(us, k, u, ch, eu), exit_hits(us, w, o, z, rm, ex, item, k, u, C.at_left(us, k, w, u, eu), h))

def sink_no(z: Way, +ts: +List<B.Tile>, +item: M.Item, +k: Nat, +j: Nat, +u: B.Tile, +q: B.Tile, +eu: C.At(ts, k, u), +eq: C.At(ts, j, q), +e: {u == way_sink(z) : B.Tile}, +h: Hands(ts, item, k, j)) -> Empty:
  match z:
    case Way{a, b, rot, set, to, ls, at, +x, +y, +r}:
      void_no(x, y, r, q, ts, item, k, j, (%e : M.Yes(C.joins(_, q, ts, item, k, j)); hand_tiles(ts, item, k, j, u, q, eu, eq, h)))

def way_conv(z: Way) -> M.Yes(is_conveyor(B.block_of(way_belt(z)))):
  match z:
    case Way{a, b, rot, set, to, ls, at, x, y, r}:
      {==}

# No third conveyor beside the one at the outlet.
def no_third(+us: +List<B.Tile>, +w: +List<B.Tile>, +o: Nat, +z: Way, +rm: Room(us, w), +ex: Exit(us, w, o, z), +i: Nat, +j: Nat, +t: B.Tile, +u: B.Tile, +a: M.No(Nat.is_eq(i, j)), +b: M.No(Nat.is_eq(i, o)), +c: M.No(Nat.is_eq(j, o)),
  +et: C.At(us, i, t), +ct: M.Yes(is_conveyor(B.block_of(t))), +eu: C.At(us, j, u), +cu: M.Yes(is_conveyor(B.block_of(u)))) -> Empty:
  (+ap, more) = rm
  (+ch, +xt) = more
  (+eo, rest) = ex
  K.over(2n, A.le_trans(3n, extra(us), 2n, three_belts(us, i, j, o, t, u, way_belt(z), a, b, c, et, ct, eu, cu, eo, way_conv(z)), xt))

def sold(item: M.Item, +h: M.Yes(H.raw(item))) -> M.No(M.same_item(item, M.Silicon{})):
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      Empty.absurd(M.No(True{}), M.clash(h))

def oven_no_hit(m: Maybe<&2, B.Spot>, +x: Nat, +y: Nat, +u: Nat, +v: Nat) -> {B.link_hit(m, B.Smelter{}, x, y, u, v) == None{} : Maybe<&2, B.Way>}:
  match m:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, qx, qy, r, i, to, ls}}}:
      {==}

def oven_unlinked(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>) -> {B.link_way(ts, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}) == None{} : Maybe<&2, B.Way>}:
  match to:
    case None{}:
      {==}
    case Some{Game.Link{+u, +v}}:
      oven_no_hit(B.find(ts, 0n, u, v), x, y, u, v)

def conv_draw(q: B.Tile, +item: M.Item, +c: M.Yes(is_conveyor(B.block_of(q)))) -> M.No(C.draws(B.Smelter{}, q, item)):
  match q:
    case B.Tile{+qb, x, y, rot, +set, to, ls}:
      %Equal.sym(B.Block, qb, B.Conveyor{}, is_conv(qb, c)) : M.No(C.drawn_by(_, B.Smelter{}, set, item))
      {==}

def meets_oven(m: Maybe<&2, Game.Rot>, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +r: M.Yes(H.raw(item)), +c: M.Yes(is_conveyor(B.block_of(q))),
  +h: M.Yes(C.meets(m, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, q, ts, item, i))) -> Empty:
  match m:
    case None{}:
      M.clash(h)
    case Some{+out}:
      +s = M.same_item(item, M.Silicon{})
      +k = C.takes(q, ts, out, False{}, item)
      +d = C.draws(B.Smelter{}, q, item)
      A.false_true(Equal.trans(Bool, False{}, s, True{}, Equal.sym(Bool, s, False{}, sold(item, r)), or_four(s, M.left(s || (s || (s || s)), k, or_none((s || (s || (s || s))) && k, d, conv_draw(q, item, c), h)))))

# A smelter hands no coal and no sand to a conveyor.
def oven_no(u: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +j: Nat, +o: M.Yes(C.is_oven_block(B.block_of(u))), +r: M.Yes(H.raw(item)), +c: M.Yes(is_conveyor(B.block_of(q))), +h: M.Yes(C.joins(u, q, ts, item, i, j))) -> Empty:
  match u:
    case B.Tile{+ub, +x, +y, +rot, +set, +to, +ls}:
      +p = {B.Tile{B.Smelter{}, x, y, rot, set, to, ls} : B.Tile}
      +m = C.meets(B.touching(p, q), p, q, ts, item, i)
      meets_oven(B.touching(p, q), x, y, rot, set, to, ls, q, ts, item, i, r, c,
        or_none(m, C.linked_to(B.link_way(ts, p), j) || False{}, (%Equal.sym(Maybe<&2, B.Way>, B.link_way(ts, p), None{}, oven_unlinked(ts, x, y, rot, set, to, ls)) : M.No(C.linked_to(_, j) || False{}); {==}),
          (%is_oven(ub, o) : M.Yes(C.joins(B.Tile{_, x, y, rot, set, to, ls}, q, ts, item, i, j)); h)))

# ---- Along a list ----

def suits_oven(l: C.Letter, +h: M.Yes(C.suits(l, C.Oven{}))) -> {l == C.Mover{} : C.Letter}:
  match l:
    case C.Mover{}:
      {==}
    case C.Oven{}:
      Empty.absurd({C.Oven{} == C.Mover{} : C.Letter}, M.clash(h))
    case C.Far{}:
      Empty.absurd({C.Far{} == C.Mover{} : C.Letter}, M.clash(h))
    case C.Idle{}:
      Empty.absurd({C.Idle{} == C.Mover{} : C.Letter}, M.clash(h))

def suits_far(l: C.Letter, +h: M.Yes(C.suits(l, C.Far{}))) -> {l == C.Mover{} : C.Letter}:
  match l:
    case C.Mover{}:
      {==}
    case C.Oven{}:
      Empty.absurd({C.Oven{} == C.Mover{} : C.Letter}, M.clash(h))
    case C.Far{}:
      Empty.absurd({C.Far{} == C.Mover{} : C.Letter}, M.clash(h))
    case C.Idle{}:
      Empty.absurd({C.Idle{} == C.Mover{} : C.Letter}, M.clash(h))

# An own mover c that hands to block k (the tile u): it is not a, so it is the outlet's.
def mover_exit(b: Bool, +us: +List<B.Tile>, +w: +List<B.Tile>, +o: Nat, +z: Way, +rm: Room(us, w), +ex: Exit(us, w, o, z), +a: Nat, +ta: B.Tile, +ea: C.At(us, a, ta), +ca: M.Yes(is_conveyor(B.block_of(ta))), +ao: M.No(Nat.is_eq(a, o)),
  +c: Nat, +item: M.Item, +k: Nat, +u: B.Tile, +eu: C.At(List.append(&2, B.Tile, us, w), k, u), +n: M.No(Nat.is_eq(c, a)), +h: Hands(List.append(&2, B.Tile, us, w), item, c, k), +e: {Nat.is_eq(c, o) == b : Bool}, y: Lettered(us, c, C.Mover{})) -> {u == way_sink(z) : B.Tile}:
  match b:
    case True{}:
      exit_hits(us, w, o, z, rm, ex, item, k, u, eu, (%A.eq_of_is_eq(c, o, e) : Hands(List.append(&2, B.Tile, us, w), item, _, k); h))
    case False{}:
      (ap, more) = rm
      (+ch, xt) = more
      (+t, r) = y
      (+et, +l) = r
      Empty.absurd({u == way_sink(z) : B.Tile}, no_third(us, w, o, z, (ap, (ch, xt)), ex, c, a, t, ta, n, e, ao, et, moves(B.block_of(t), cheap_at(us, c, t, ch, et), l), ea, ca))


def not_no(b: Bool, +h: M.Yes(Bool.not(b))) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), M.clash(h))
    case False{}:
      {==}

def no_left(a: Bool, +b: Bool, +h: M.No(a || b)) -> M.No(a):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def no_right(a: Bool, +b: Bool, +h: M.No(a || b)) -> M.No(b):
  match a:
    case True{}:
      Empty.absurd(M.No(b), A.true_false(h))
    case False{}:
      h

def Good(+us: +List<B.Tile>, +w: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +ks: +List<Nat>) -> Data:
  M.Yes(X.good2(ks, False{}, ins, outs, List.append(&2, B.Tile, us, w), B.tlen(us), item))

def far_letter(l: C.Letter) -> Bool:
  match l:
    case C.Far{}:
      True{}
    case o:
      False{}

def Found(+m: Maybe<&2, B.Tile>) -> Type:
  &t:B.Tile -> ({m == Some{t} : Maybe<&2, B.Tile>} & M.Yes(True{}))

def idle_far(n: Bool, +g: {C.letter_in(n, None{}) == C.Far{} : C.Letter}) -> Empty:
  match n:
    case True{}:
      M.clash(Equal.cong(C.Letter, Bool, x => far_letter(x), C.Idle{}, C.Far{}, g))
    case False{}:
      M.clash(Equal.cong(C.Letter, Bool, x => far_letter(x), C.Idle{}, C.Far{}, g))

def tile_of(m: Maybe<&2, B.Tile>, +n: Bool, +l: C.Letter, +g: {C.letter_in(n, m) == C.Far{} : C.Letter}) -> Found(m):
  match m:
    case None{}:
      Empty.absurd(Found(None{}), idle_far(n, g))
    case Some{+t}:
      (t, ({==}, {==}))

def far_end(+us: +List<B.Tile>, +w: +List<B.Tile>, +o: Nat, +z: Way, +rm: Room(us, w), +ex: Exit(us, w, o, z), +a: Nat, +ta: B.Tile, +ea: C.At(us, a, ta), +ca: M.Yes(is_conveyor(B.block_of(ta))), +ao: M.No(Nat.is_eq(a, o)),
  +item: M.Item, +c: Nat, +e: Nat, +na: M.No(Nat.is_eq(e, a)), +hc: Hands(List.append(&2, B.Tile, us, w), item, c, a), +he: Hands(List.append(&2, B.Tile, us, w), item, e, c), y: Lettered(us, e, C.Mover{}),
  t: Found(List.get(&2, B.Tile, List.append(&2, B.Tile, us, w), c))) -> Empty:
  (+tc, q) = t
  (+ec, u) = q
  +ts = List.append(&2, B.Tile, us, w)
  sink_no(z, ts, item, c, a, tc, ta, ec, C.at_left(us, a, w, ta, ea), mover_exit(Nat.is_eq(e, o), us, w, o, z, rm, ex, a, ta, ea, ca, ao, e, item, c, tc, ec, na, he, {==}, y), hc)

def conv_cheap(b: B.Block, +h: M.Yes(is_conveyor(b))) -> M.Yes(cheap(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Yes(cheap(B.Smelter{})), M.clash(h))
    case B.Node{}:
      Empty.absurd(M.Yes(cheap(B.Node{})), M.clash(h))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd(M.Yes(cheap(B.Titanium{})), M.clash(h))
    case B.Armored{}:
      Empty.absurd(M.Yes(cheap(B.Armored{})), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(cheap(B.Plastanium{})), M.clash(h))
    case B.Junction{}:
      Empty.absurd(M.Yes(cheap(B.Junction{})), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(M.Yes(cheap(B.Bridge{})), M.clash(h))
    case B.Phase{}:
      Empty.absurd(M.Yes(cheap(B.Phase{})), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(M.Yes(cheap(B.Sorter{})), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(M.Yes(cheap(B.Inverted{})), M.clash(h))
    case B.Router{}:
      Empty.absurd(M.Yes(cheap(B.Router{})), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(M.Yes(cheap(B.Distributor{})), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(M.Yes(cheap(B.Overflow{})), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(M.Yes(cheap(B.Underflow{})), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(M.Yes(cheap(B.Unloader{})), M.clash(h))
    case B.Driver{}:
      Empty.absurd(M.Yes(cheap(B.Driver{})), M.clash(h))
    case B.Void{}:
      Empty.absurd(M.Yes(cheap(B.Void{})), M.clash(h))

def from_oven(+us: +List<B.Tile>, +w: +List<B.Tile>, +a: Nat, +ta: B.Tile, +ea: C.At(us, a, ta), +ca: M.Yes(is_conveyor(B.block_of(ta))), +item: M.Item, +r: M.Yes(H.raw(item)), +c: Nat, +hc: Hands(List.append(&2, B.Tile, us, w), item, c, a),
  +rm: Room(us, w), y: Lettered(us, c, C.Oven{})) -> Empty:
  (+ap, more) = rm
  (+ch, +xt) = more
  (+t, q) = y
  (+et, +l) = q
  +ts = List.append(&2, B.Tile, us, w)
  oven_no(t, ta, ts, item, c, a, ovens(B.block_of(t), cheap_at(us, c, t, ch, et), l), r, ca, hand_tiles(ts, item, c, a, t, ta, C.at_left(us, c, w, t, et), C.at_left(us, a, w, ta, ea), hc))

# Nothing hands an item to the conveyor a, if a is not the outlet's.
def tail_dead(l: C.Letter, s: +List<Nat>, +us: +List<B.Tile>, +w: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +o: Nat, +z: Way, +rm: Room(us, w), +ex: Exit(us, w, o, z), +cr: M.No(C.crossed_in(ins, List.append(&2, B.Tile, us, w))),
  +a: Nat, +ta: B.Tile, +ea: C.At(us, a, ta), +ca: M.Yes(is_conveyor(B.block_of(ta))), +ao: M.No(Nat.is_eq(a, o)), +item: M.Item, +r: M.Yes(H.raw(item)), +c: Nat,
  +na: M.No(C.among(c <> s, a)), +hc: Hands(List.append(&2, B.Tile, us, w), item, c, a), +g: Good(us, w, ins, outs, item, c <> s), +el: {C.letter(c, B.tlen(us), List.append(&2, B.Tile, us, w)) == l : C.Letter}) -> Empty:
  match l s:
    case C.Mover{} s:
      not_sink(z, ta, conv_cheap(B.block_of(ta), ca), mover_exit(Nat.is_eq(c, o), us, w, o, z, rm, ex, a, ta, ea, ca, ao, c, item, a, ta, C.at_left(us, a, w, ta, ea), no_left(Nat.is_eq(c, a), C.among(s, a), na), hc, {==},
        lettered(us, w, c, C.Mover{}, {==}, el)))
    case C.Oven{} s:
      from_oven(us, w, a, ta, ea, ca, item, r, c, hc, rm, lettered(us, w, c, C.Oven{}, {==}, el))
    case C.Far{} Nil{}:
      +ts = List.append(&2, B.Tile, us, w)
      M.clash((%el : M.Yes(C.is_mover(_)); M.right(X.port2(False{}, ins, outs, ts, item, c), C.is_mover(C.letter(c, B.tlen(us), ts)), g)))
    case C.Far{} Con{+e, +q}:
      +ts = List.append(&2, B.Tile, us, w)
      +n = B.tlen(us)
      +h2 = {M.left(X.hands2(ins, ts, n, item, e, c), C.alive(C.letter(c, n, ts)), M.left(X.hands2(ins, ts, n, item, e, c) && C.alive(C.letter(c, n, ts)), Bool.not(C.among(e <> q, c)) && X.good2(e <> q, False{}, ins, outs, ts, n, item), g)) : M.Yes(X.hands2(ins, ts, n, item, e, c))}
      far_end(us, w, o, z, rm, ex, a, ta, ea, ca, ao, item, c, e, no_left(Nat.is_eq(e, a), C.among(q, a), no_right(Nat.is_eq(c, a), C.among(e <> q, a), na)), hc, hand_of(ins, ts, n, item, e, c, cr, h2),
        lettered(us, w, e, C.Mover{}, {==}, suits_far(C.letter(e, n, ts), (%el : M.Yes(C.suits(C.letter(e, n, ts), _)); M.right(X.meets2(ins, ts, item, e, c), C.suits(C.letter(e, n, ts), C.letter(c, n, ts)), h2)))),
        tile_of(List.get(&2, B.Tile, ts, c), Nat.is_lt(c, n), C.Far{}, el))
    case C.Idle{} Nil{}:
      +ts = List.append(&2, B.Tile, us, w)
      M.clash((%el : M.Yes(C.is_mover(_)); M.right(X.port2(False{}, ins, outs, ts, item, c), C.is_mover(C.letter(c, B.tlen(us), ts)), g)))
    case C.Idle{} Con{+e, +q}:
      +ts = List.append(&2, B.Tile, us, w)
      +n = B.tlen(us)
      M.clash((%el : M.Yes(C.alive(_)); M.right(X.hands2(ins, ts, n, item, e, c), C.alive(C.letter(c, n, ts)), M.left(X.hands2(ins, ts, n, item, e, c) && C.alive(C.letter(c, n, ts)), Bool.not(C.among(e <> q, c)) && X.good2(e <> q, False{}, ins, outs, ts, n, item), g))))

# The conveyor that brings the item to the smelter i: it stands on an inlet for it.
def Brings(+us: +List<B.Tile>, +w: +List<B.Tile>, +ins: +List<P.Inlet>, +o: Nat, +item: M.Item, +i: Nat) -> Type:
  &a:Nat -> (&t:B.Tile -> (C.At(us, a, t) & (M.Yes(is_conveyor(B.block_of(t))) & (M.No(Nat.is_eq(a, o)) & (Hands(List.append(&2, B.Tile, us, w), item, a, i) & M.Yes(C.in_block_at(ins, List.append(&2, B.Tile, us, w), item, a)))))))

def brings_go(r: +List<Nat>, b: Bool, +us: +List<B.Tile>, +w: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +o: Nat, +z: Way, +rm: Room(us, w), +ex: Exit(us, w, o, z), +cr: M.No(C.crossed_in(ins, List.append(&2, B.Tile, us, w))),
  +item: M.Item, +ir: M.Yes(H.raw(item)), +i: Nat, +si: B.Tile, +es: C.At(us, i, si), +a: Nat, +h: Hands(List.append(&2, B.Tile, us, w), item, a, i), +g: Good(us, w, ins, outs, item, a <> r), +eb: {Nat.is_eq(a, o) == b : Bool}, y: Lettered(us, a, C.Mover{})) -> Brings(us, w, ins, o, item, i):
  match r b:
    case r True{}:
      Empty.absurd(Brings(us, w, ins, o, item, i), exit_no(us, w, o, z, rm, ex, item, i, si, es, (%A.eq_of_is_eq(a, o, eb) : Hands(List.append(&2, B.Tile, us, w), item, _, i); h)))
    case Nil{} False{}:
      (ap, more) = rm
      (+ch, xt) = more
      (+t, q) = y
      (+et, +l) = q
      +ts = List.append(&2, B.Tile, us, w)
      (a, (t, (et, (moves(B.block_of(t), cheap_at(us, a, t, ch, et), l), (eb, (h, M.left(C.in_block_at(ins, ts, item, a), C.is_mover(C.letter(a, B.tlen(us), ts)), g)))))))
    case Con{+c, +s} False{}:
      (+ap, more) = rm
      (+ch, +xt) = more
      (+t, q) = y
      (+et, +l) = q
      +ts = List.append(&2, B.Tile, us, w)
      +n = B.tlen(us)
      +h2 = X.hands2(ins, ts, n, item, c, a) && C.alive(C.letter(a, n, ts))
      +k2 = Bool.not(C.among(c <> s, a)) && X.good2(c <> s, False{}, ins, outs, ts, n, item)
      Empty.absurd(Brings(us, w, ins, o, item, i), tail_dead(C.letter(c, n, ts), s, us, w, ins, outs, o, z, (ap, (ch, xt)), ex, cr, a, t, et, moves(B.block_of(t), cheap_at(us, a, t, ch, et), l), eb, item, ir, c,
        not_no(C.among(c <> s, a), M.left(Bool.not(C.among(c <> s, a)), X.good2(c <> s, False{}, ins, outs, ts, n, item), M.right(h2, k2, g))),
        hand_of(ins, ts, n, item, c, a, cr, M.left(X.hands2(ins, ts, n, item, c, a), C.alive(C.letter(a, n, ts)), M.left(h2, k2, g))),
        M.right(Bool.not(C.among(c <> s, a)), X.good2(c <> s, False{}, ins, outs, ts, n, item), M.right(h2, k2, g)), {==}))

def oven_letters(+us: +List<B.Tile>, +w: +List<B.Tile>, +i: Nat, +si: B.Tile, +es: C.At(us, i, si), +os: M.Yes(C.is_oven_block(B.block_of(si)))) -> {C.letter(i, B.tlen(us), List.append(&2, B.Tile, us, w)) == C.Oven{} : C.Letter}:
  Equal.trans(C.Letter, C.letter(i, B.tlen(us), List.append(&2, B.Tile, us, w)), C.block_letter(B.block_of(si)), C.Oven{}, letter_own(us, w, i, si, es), Equal.cong(B.Block, C.Letter, C.block_letter, B.block_of(si), B.Smelter{}, is_oven(B.block_of(si), os)))

def brings(ks: +List<Nat>, +us: +List<B.Tile>, +w: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +o: Nat, +z: Way, +rm: Room(us, w), +ex: Exit(us, w, o, z), +cr: M.No(C.crossed_in(ins, List.append(&2, B.Tile, us, w))),
  +item: M.Item, +ir: M.Yes(H.raw(item)), +i: Nat, +si: B.Tile, +es: C.At(us, i, si), +os: M.Yes(C.is_oven_block(B.block_of(si))), +g: Good(us, w, ins, outs, item, i <> ks)) -> Brings(us, w, ins, o, item, i):
  match ks:
    case Nil{}:
      +ts = List.append(&2, B.Tile, us, w)
      Empty.absurd(Brings(us, w, ins, o, item, i), M.clash((%oven_letters(us, w, i, si, es, os) : M.Yes(C.is_mover(_)); M.right(X.port2(False{}, ins, outs, ts, item, i), C.is_mover(C.letter(i, B.tlen(us), ts)), g))))
    case Con{+a, +r}:
      +ts = List.append(&2, B.Tile, us, w)
      +n = B.tlen(us)
      +h2 = X.hands2(ins, ts, n, item, a, i) && C.alive(C.letter(i, n, ts))
      +k2 = Bool.not(C.among(a <> r, i)) && X.good2(a <> r, False{}, ins, outs, ts, n, item)
      +h = {M.left(X.hands2(ins, ts, n, item, a, i), C.alive(C.letter(i, n, ts)), M.left(h2, k2, g)) : M.Yes(X.hands2(ins, ts, n, item, a, i))}
      brings_go(r, Nat.is_eq(a, o), us, w, ins, outs, o, z, rm, ex, cr, item, ir, i, si, es, a, hand_of(ins, ts, n, item, a, i, cr, h), M.right(Bool.not(C.among(a <> r, i)), X.good2(a <> r, False{}, ins, outs, ts, n, item), M.right(h2, k2, g)), {==},
        lettered(us, w, a, C.Mover{}, {==}, suits_oven(C.letter(a, n, ts), (%oven_letters(us, w, i, si, es, os) : M.Yes(C.suits(C.letter(a, n, ts), _)); M.right(X.meets2(ins, ts, item, a, i), C.suits(C.letter(a, n, ts), C.letter(i, n, ts)), h)))))


# ---- What stands outside ----

# The sinks: all the outlets of a cheap print are conveyors that point out.
def Sinks(+x: B.Drains) -> Data:
  M.Both({B.drain_extra(x) == Nil{} : +List<B.Tile>}, M.Yes(fits(plain(B.voids_of(x)), B.voids_of(x))))

def void_fit(l: Game.Link, +s: Game.Rot, +vs: +List<B.Tile>, +h: M.Yes(fits(plain(vs), vs))) -> M.Yes(fits(plain(B.outside(B.Void{}, l, s, None{}) <> vs), B.outside(B.Void{}, l, s, None{}) <> vs)):
  match l:
    case Game.Link{x, y}:
      h

def drain_on(b: Bool, x: B.Drains, +u: Nat, +v: Nat, +s: Game.Rot, +h: M.Yes(b), +z: Sinks(x)) -> Sinks(B.drain(b, u, v, s, x)):
  match b x:
    case True{} B.Drains{+es, +vs}:
      (+e, +f) = z
      (e, void_fit(B.ahead(u, v, s, 1n), s, vs, f))
    case False{} +x:
      Empty.absurd(Sinks(B.drain(False{}, u, v, s, x)), M.clash(h))

def port_belt(b: B.Block, +c: M.Yes(cheap(b)), +p: M.Yes(B.is_port(b))) -> M.Yes(is_conveyor(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Yes(is_conveyor(B.Smelter{})), M.clash(p))
    case B.Node{}:
      Empty.absurd(M.Yes(is_conveyor(B.Node{})), M.clash(p))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd(M.Yes(is_conveyor(B.Titanium{})), M.clash(c))
    case B.Armored{}:
      Empty.absurd(M.Yes(is_conveyor(B.Armored{})), M.clash(c))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(is_conveyor(B.Plastanium{})), M.clash(c))
    case B.Junction{}:
      Empty.absurd(M.Yes(is_conveyor(B.Junction{})), M.clash(c))
    case B.Bridge{}:
      Empty.absurd(M.Yes(is_conveyor(B.Bridge{})), M.clash(c))
    case B.Phase{}:
      Empty.absurd(M.Yes(is_conveyor(B.Phase{})), M.clash(c))
    case B.Sorter{}:
      Empty.absurd(M.Yes(is_conveyor(B.Sorter{})), M.clash(c))
    case B.Inverted{}:
      Empty.absurd(M.Yes(is_conveyor(B.Inverted{})), M.clash(c))
    case B.Router{}:
      Empty.absurd(M.Yes(is_conveyor(B.Router{})), M.clash(c))
    case B.Distributor{}:
      Empty.absurd(M.Yes(is_conveyor(B.Distributor{})), M.clash(c))
    case B.Overflow{}:
      Empty.absurd(M.Yes(is_conveyor(B.Overflow{})), M.clash(c))
    case B.Underflow{}:
      Empty.absurd(M.Yes(is_conveyor(B.Underflow{})), M.clash(c))
    case B.Unloader{}:
      Empty.absurd(M.Yes(is_conveyor(B.Unloader{})), M.clash(c))
    case B.Driver{}:
      Empty.absurd(M.Yes(is_conveyor(B.Driver{})), M.clash(c))
    case B.Void{}:
      Empty.absurd(M.Yes(is_conveyor(B.Void{})), M.clash(c))

def belt_no(b: B.Block, +c: M.Yes(is_conveyor(b))) -> {B.is_belt(b) == True{} : Bool}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.is_belt(B.Smelter{}) == True{} : Bool}, M.clash(c))
    case B.Node{}:
      Empty.absurd({B.is_belt(B.Node{}) == True{} : Bool}, M.clash(c))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd({B.is_belt(B.Titanium{}) == True{} : Bool}, M.clash(c))
    case B.Armored{}:
      Empty.absurd({B.is_belt(B.Armored{}) == True{} : Bool}, M.clash(c))
    case B.Plastanium{}:
      Empty.absurd({B.is_belt(B.Plastanium{}) == True{} : Bool}, M.clash(c))
    case B.Junction{}:
      Empty.absurd({B.is_belt(B.Junction{}) == True{} : Bool}, M.clash(c))
    case B.Bridge{}:
      Empty.absurd({B.is_belt(B.Bridge{}) == True{} : Bool}, M.clash(c))
    case B.Phase{}:
      Empty.absurd({B.is_belt(B.Phase{}) == True{} : Bool}, M.clash(c))
    case B.Sorter{}:
      Empty.absurd({B.is_belt(B.Sorter{}) == True{} : Bool}, M.clash(c))
    case B.Inverted{}:
      Empty.absurd({B.is_belt(B.Inverted{}) == True{} : Bool}, M.clash(c))
    case B.Router{}:
      Empty.absurd({B.is_belt(B.Router{}) == True{} : Bool}, M.clash(c))
    case B.Distributor{}:
      Empty.absurd({B.is_belt(B.Distributor{}) == True{} : Bool}, M.clash(c))
    case B.Overflow{}:
      Empty.absurd({B.is_belt(B.Overflow{}) == True{} : Bool}, M.clash(c))
    case B.Underflow{}:
      Empty.absurd({B.is_belt(B.Underflow{}) == True{} : Bool}, M.clash(c))
    case B.Unloader{}:
      Empty.absurd({B.is_belt(B.Unloader{}) == True{} : Bool}, M.clash(c))
    case B.Driver{}:
      Empty.absurd({B.is_belt(B.Driver{}) == True{} : Bool}, M.clash(c))
    case B.Void{}:
      Empty.absurd({B.is_belt(B.Void{}) == True{} : Bool}, M.clash(c))

def spot_cheap(m: Maybe<&2, B.Spot>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{B.Spot{k, t}}:
      cheap(B.block_of(t))

def cheap_hit(b: Bool, +k: Nat, +t: B.Tile, +r: +List<B.Tile>, +x: Nat, +y: Nat, +c: M.Yes(cheap(B.block_of(t))), h: M.Yes(spot_cheap(B.find(r, 1n+k, x, y)))) -> M.Yes(spot_cheap(B.hit(b, k, t, u => B.find(r, 1n+k, x, y)))):
  match b:
    case True{}:
      c
    case False{}:
      h

def found_cheap(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +h: M.Yes(all_cheap(ts))) -> M.Yes(spot_cheap(B.find(ts, k, x, y))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      cheap_hit(B.covers(t, x, y), k, t, r, x, y, M.left(cheap(B.block_of(t)), all_cheap(r), h), found_cheap(r, 1n+k, x, y, M.right(cheap(B.block_of(t)), all_cheap(r), h)))

# What an inlet or outlet of a cheap print stands on.
def out_belt(m: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +s: Game.Rot, +c: M.Yes(spot_cheap(m)), +h: M.Yes(B.outlet_at(m, b, x, y, s))) -> M.Yes(B.faces_out(spot_up(m), s)):
  match m:
    case None{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, +rot, set, to, ls}}}:
      +e = {belt_no(blk, port_belt(blk, c, M.left(B.is_port(blk), B.looks_out(b, x, y, s) && (Bool.not(B.is_belt(blk)) || P.same_rot(rot, s)), h))) : {B.is_belt(blk) == True{} : Bool}}
      %Equal.sym(Bool, B.is_belt(blk), True{}, e) : M.Yes(_ && P.same_rot(rot, s))
      (%e : M.Yes(Bool.not(_) || P.same_rot(rot, s)); M.right(B.looks_out(b, x, y, s), Bool.not(B.is_belt(blk)) || P.same_rot(rot, s), M.right(B.is_port(blk), B.looks_out(b, x, y, s) && (Bool.not(B.is_belt(blk)) || P.same_rot(rot, s)), h)))

def all_out(outs: +List<P.Outlet>, +tiles: +List<B.Tile>, +b: B.Bounds, +c: M.Yes(all_cheap(tiles)), +ok: M.Yes(B.outlets_ok(outs, tiles, b))) -> Sinks(B.drains(outs, B.shift(tiles))):
  match outs:
    case Nil{}:
      ({==}, {==})
    case Con{P.Outlet{+x, +y, +s}, +r}:
      +m = B.find(tiles, 0n, x, y)
      drain_on(B.faces_out(B.find(B.shift(tiles), 0n, 4n+x, 4n+y), s), B.drains(r, B.shift(tiles)), 4n+x, 4n+y, s,
        (%Equal.sym(Maybe<&2, B.Spot>, B.find(B.shift(tiles), 0n, 4n+x, 4n+y), spot_up(m), find_up(tiles, 0n, x, y)) : M.Yes(B.faces_out(_, s));
          out_belt(m, b, x, y, s, found_cheap(tiles, 0n, x, y, c), M.left(B.outlet_at(m, b, x, y, s), B.outlets_ok(r, tiles, b), ok))),
        all_out(r, tiles, b, c, M.right(B.outlet_at(m, b, x, y, s), B.outlets_ok(r, tiles, b), ok)))

# ---- Two inlets on one conveyor ----

# s: the side of the second inlet; the first comes from behind.
def Beside(+s: Game.Rot, +r: Game.Rot) -> Data:
  M.Both(M.No(P.same_rot(r, B.back(s))), M.Yes(K.sideways(M.meet(0n, B.back(s), r))))

def outer(+x: Nat, +y: Nat, +s: Game.Rot) -> B.Tile:
  B.outside(B.Conveyor{}, B.ahead(4n+x, 4n+y, s, 1n), B.back(s), None{})

def behind_lead(+a: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +i: M.Item, +q: Rate.Rate) -> B.Lead:
  B.Lead{i, Some{a}, B.ahead(4n+x, 4n+y, B.back(r), 1n), B.back(B.back(r)), q}

def beside_lead(+n: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +i: M.Item, +q: Rate.Rate) -> B.Lead:
  B.Lead{i, Some{n}, B.ahead(4n+x, 4n+y, s, 2n), B.back(s), q}

def lead_two(+m: Maybe<&2, B.Spot>, +x: Nat, +y: Nat, +s1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +s2: Game.Rot, +i2: M.Item, +q2: Rate.Rate, +k: Nat) -> B.Leads:
  +l = B.led(B.entry_kind(m, s1, q1), m, k, 4n+x, 4n+y, s1, i1, q1)
  +j = B.next(l, k)
  +o = B.led(B.entry_kind(m, s2, q2), m, j, 4n+x, 4n+y, s2, i2, q2)
  B.join(l, k, B.join(o, j, B.Leads{Nil{}, Nil{}, Nil{}}))

def two_behind(r: Game.Rot, s: Game.Rot, +a: Nat, +x: Nat, +y: Nat, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +i1: M.Item, +q1: Rate.Rate, +i2: M.Item, +q2: Rate.Rate, +k: Nat, +h: Beside(s, r)) ->
    {lead_two(Some{B.Spot{a, B.Tile{B.Conveyor{}, 4n+x, 4n+y, r, set, to, ls}}}, x, y, B.back(r), i1, q1, s, i2, q2, k) == B.Leads{outer(x, y, s) <> Nil{}, behind_lead(a, x, y, r, i1, q1) <> (beside_lead(k, x, y, s, i2, q2) <> Nil{}), Nil{}} : B.Leads}:
  match r s:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      {==}
    case Game.East{} Game.West{}:
      (+u, +v) = h
      Empty.absurd({lead_two(Some{B.Spot{a, B.Tile{B.Conveyor{}, 4n+x, 4n+y, Game.East{}, set, to, ls}}}, x, y, B.back(Game.East{}), i1, q1, Game.West{}, i2, q2, k) == B.Leads{outer(x, y, Game.West{}) <> Nil{}, behind_lead(a, x, y, Game.East{}, i1, q1) <> (beside_lead(k, x, y, Game.West{}, i2, q2) <> Nil{}), Nil{}} : B.Leads}, A.true_false(u))
    case Game.East{} Game.South{}:
      {==}
    case Game.North{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      {==}
    case Game.North{} Game.South{}:
      (+u, +v) = h
      Empty.absurd({lead_two(Some{B.Spot{a, B.Tile{B.Conveyor{}, 4n+x, 4n+y, Game.North{}, set, to, ls}}}, x, y, B.back(Game.North{}), i1, q1, Game.South{}, i2, q2, k) == B.Leads{outer(x, y, Game.South{}) <> Nil{}, behind_lead(a, x, y, Game.North{}, i1, q1) <> (beside_lead(k, x, y, Game.South{}, i2, q2) <> Nil{}), Nil{}} : B.Leads}, A.true_false(u))
    case Game.West{} Game.East{}:
      (+u, +v) = h
      Empty.absurd({lead_two(Some{B.Spot{a, B.Tile{B.Conveyor{}, 4n+x, 4n+y, Game.West{}, set, to, ls}}}, x, y, B.back(Game.West{}), i1, q1, Game.East{}, i2, q2, k) == B.Leads{outer(x, y, Game.East{}) <> Nil{}, behind_lead(a, x, y, Game.West{}, i1, q1) <> (beside_lead(k, x, y, Game.East{}, i2, q2) <> Nil{}), Nil{}} : B.Leads}, A.true_false(u))
    case Game.West{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      {==}
    case Game.South{} Game.East{}:
      {==}
    case Game.South{} Game.North{}:
      (+u, +v) = h
      Empty.absurd({lead_two(Some{B.Spot{a, B.Tile{B.Conveyor{}, 4n+x, 4n+y, Game.South{}, set, to, ls}}}, x, y, B.back(Game.South{}), i1, q1, Game.North{}, i2, q2, k) == B.Leads{outer(x, y, Game.North{}) <> Nil{}, behind_lead(a, x, y, Game.South{}, i1, q1) <> (beside_lead(k, x, y, Game.North{}, i2, q2) <> Nil{}), Nil{}} : B.Leads}, A.true_false(u))
    case Game.South{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}

def two_beside(r: Game.Rot, s: Game.Rot, +a: Nat, +x: Nat, +y: Nat, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +i1: M.Item, +q1: Rate.Rate, +i2: M.Item, +q2: Rate.Rate, +k: Nat, +h: Beside(s, r)) ->
    {lead_two(Some{B.Spot{a, B.Tile{B.Conveyor{}, 4n+x, 4n+y, r, set, to, ls}}}, x, y, s, i2, q2, B.back(r), i1, q1, k) == B.Leads{outer(x, y, s) <> Nil{}, beside_lead(k, x, y, s, i2, q2) <> (behind_lead(a, x, y, r, i1, q1) <> Nil{}), Nil{}} : B.Leads}:
  match r s:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      {==}
    case Game.East{} Game.West{}:
      (+u, +v) = h
      Empty.absurd({lead_two(Some{B.Spot{a, B.Tile{B.Conveyor{}, 4n+x, 4n+y, Game.East{}, set, to, ls}}}, x, y, Game.West{}, i2, q2, B.back(Game.East{}), i1, q1, k) == B.Leads{outer(x, y, Game.West{}) <> Nil{}, beside_lead(k, x, y, Game.West{}, i2, q2) <> (behind_lead(a, x, y, Game.East{}, i1, q1) <> Nil{}), Nil{}} : B.Leads}, A.true_false(u))
    case Game.East{} Game.South{}:
      {==}
    case Game.North{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      {==}
    case Game.North{} Game.South{}:
      (+u, +v) = h
      Empty.absurd({lead_two(Some{B.Spot{a, B.Tile{B.Conveyor{}, 4n+x, 4n+y, Game.North{}, set, to, ls}}}, x, y, Game.South{}, i2, q2, B.back(Game.North{}), i1, q1, k) == B.Leads{outer(x, y, Game.South{}) <> Nil{}, beside_lead(k, x, y, Game.South{}, i2, q2) <> (behind_lead(a, x, y, Game.North{}, i1, q1) <> Nil{}), Nil{}} : B.Leads}, A.true_false(u))
    case Game.West{} Game.East{}:
      (+u, +v) = h
      Empty.absurd({lead_two(Some{B.Spot{a, B.Tile{B.Conveyor{}, 4n+x, 4n+y, Game.West{}, set, to, ls}}}, x, y, Game.East{}, i2, q2, B.back(Game.West{}), i1, q1, k) == B.Leads{outer(x, y, Game.East{}) <> Nil{}, beside_lead(k, x, y, Game.East{}, i2, q2) <> (behind_lead(a, x, y, Game.West{}, i1, q1) <> Nil{}), Nil{}} : B.Leads}, A.true_false(u))
    case Game.West{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      {==}
    case Game.South{} Game.East{}:
      {==}
    case Game.South{} Game.North{}:
      (+u, +v) = h
      Empty.absurd({lead_two(Some{B.Spot{a, B.Tile{B.Conveyor{}, 4n+x, 4n+y, Game.South{}, set, to, ls}}}, x, y, Game.North{}, i2, q2, B.back(Game.South{}), i1, q1, k) == B.Leads{outer(x, y, Game.North{}) <> Nil{}, beside_lead(k, x, y, Game.North{}, i2, q2) <> (behind_lead(a, x, y, Game.South{}, i1, q1) <> Nil{}), Nil{}} : B.Leads}, A.true_false(u))
    case Game.South{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}

def feed_slow(+q: Rate.Rate) -> Data:
  M.Yes(K.seldom_rate(Rate.per_tick(q)))

def slow_room(+p: Nat) -> M.Yes(Nat.is_le(Nat.mul(4n, 1n+p), Nat.add(p, Nat.mul(59n, 1n+p)))):
  A.le_trans(Nat.mul(4n, 1n+p), Nat.mul(59n, 1n+p), Nat.add(p, Nat.mul(59n, 1n+p)), A.mul_le_mul_r(4n, 59n, 1n+p, {==}), A.le_add_l(p, Nat.mul(59n, 1n+p)))

# Four items a second are fewer than one in a tick.
def slow_enough(q: Rate.Rate, +h: M.Yes(Rate.is_le(q, B.carries(B.Conveyor{})))) -> feed_slow(q):
  match q:
    case Rate.Rate{+n, +p}:
      +b = {1n+p : Nat}
      A.le_trans(n, Nat.mul(4n, b), Nat.add(p, Nat.mul(59n, b)), (%A.mul_one(n) : M.Yes(Nat.is_le(_, Nat.mul(4n, b))); h), slow_room(p))



# ---- The site of two inlets on one conveyor ----

def belt_tile(+x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>) -> B.Tile:
  B.Tile{B.Conveyor{}, 4n+x, 4n+y, r, set, to, ls}

def two_places(+us: +List<B.Tile>, +x: B.Tile, +ls: +List<B.Lead>, +dr: B.Drains) -> +List<B.Tile>:
  whole(us, x, List.append(&2, B.Tile, B.backs(ls), B.voids_of(dr)))

def two_feeds(+us: +List<B.Tile>, +ls: +List<B.Lead>) -> +List<B.Feed>:
  B.feeds_of(ls, Nat.add(B.tlen(us), 1n))

def two_site(+us: +List<B.Tile>, +x: B.Tile, +ls: +List<B.Lead>, +dr: B.Drains, +grid: +List<Game.Link>) -> B.Site:
  B.Site{two_places(us, x, ls, dr), two_feeds(us, ls), B.grid_nodes(grid, us), Nil{}}

def site_at(+us: +List<B.Tile>, +ld: B.Leads, +gs: +List<B.Lead>, +de: +List<B.Tile>, +dr: B.Drains, +grid: +List<Game.Link>) -> B.Site:
  B.Site{List.append(&2, B.Tile, us, List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, de, List.append(&2, B.Tile, B.backs(gs), B.voids_of(dr))))),
    B.feeds_of(gs, Nat.add(B.tlen(us), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(de)))), B.grid_nodes(grid, us), B.grid_of(ld)}

def site_two(+us: +List<B.Tile>, +ld: B.Leads, +x: B.Tile, +ls: +List<B.Lead>, +dr: B.Drains, +grid: +List<Game.Link>, +el: {ld == B.Leads{x <> Nil{}, ls, Nil{}} : B.Leads}, +eg: {B.grouped(ls) == ls : +List<B.Lead>}, +ed: {B.drain_extra(dr) == Nil{} : +List<B.Tile>}) ->
    {two_site(us, x, ls, dr, grid) == B.site_of(us, ld, dr, grid) : B.Site}:
  %Equal.sym(B.Leads, ld, B.Leads{x <> Nil{}, ls, Nil{}}, el) : {two_site(us, x, ls, dr, grid) == B.site_of(us, _, dr, grid) : B.Site}
  %Equal.sym(+List<B.Lead>, B.grouped(ls), ls, eg) : {two_site(us, x, ls, dr, grid) == site_at(us, B.Leads{x <> Nil{}, ls, Nil{}}, _, B.drain_extra(dr), dr, grid) : B.Site}
  %Equal.sym(+List<B.Tile>, B.drain_extra(dr), Nil{}, ed) : {two_site(us, x, ls, dr, grid) == site_at(us, B.Leads{x <> Nil{}, ls, Nil{}}, ls, _, dr, grid) : B.Site}
  {==}

def odd(+a: M.Item, +b: M.Item) -> Data:
  M.No(M.same_item(b, a))

def grouped_two(i: M.Item, j: M.Item, +e: Maybe<&2, Nat>, +l: Game.Link, +d: Game.Rot, +q: Rate.Rate, +f: Maybe<&2, Nat>, +m: Game.Link, +c: Game.Rot, +p: Rate.Rate, +o: odd(i, j)) ->
    {B.grouped(B.Lead{i, e, l, d, q} <> (B.Lead{j, f, m, c, p} <> Nil{})) == B.Lead{i, e, l, d, q} <> (B.Lead{j, f, m, c, p} <> Nil{}) : +List<B.Lead>}:
  match i j:
    case M.Coal{} M.Coal{}:
      Empty.absurd({B.grouped(B.Lead{M.Coal{}, e, l, d, q} <> (B.Lead{M.Coal{}, f, m, c, p} <> Nil{})) == B.Lead{M.Coal{}, e, l, d, q} <> (B.Lead{M.Coal{}, f, m, c, p} <> Nil{}) : +List<B.Lead>}, A.true_false(o))
    case M.Coal{} M.Sand{}:
      {==}
    case M.Coal{} M.Silicon{}:
      {==}
    case M.Sand{} M.Coal{}:
      {==}
    case M.Sand{} M.Sand{}:
      Empty.absurd({B.grouped(B.Lead{M.Sand{}, e, l, d, q} <> (B.Lead{M.Sand{}, f, m, c, p} <> Nil{})) == B.Lead{M.Sand{}, e, l, d, q} <> (B.Lead{M.Sand{}, f, m, c, p} <> Nil{}) : +List<B.Lead>}, A.true_false(o))
    case M.Sand{} M.Silicon{}:
      {==}
    case M.Silicon{} M.Coal{}:
      {==}
    case M.Silicon{} M.Sand{}:
      {==}
    case M.Silicon{} M.Silicon{}:
      Empty.absurd({B.grouped(B.Lead{M.Silicon{}, e, l, d, q} <> (B.Lead{M.Silicon{}, f, m, c, p} <> Nil{})) == B.Lead{M.Silicon{}, e, l, d, q} <> (B.Lead{M.Silicon{}, f, m, c, p} <> Nil{}) : +List<B.Lead>}, A.true_false(o))

def KeepsSite(+p: Rate.Rate, +n: Nat, +fault: Bool, +s: B.Site) -> Type:
  Keeps(p, n, S.feed_rates(S.site_feeds(s)), s, fault)

def front_part(+ts: +List<B.Tile>, +a: Nat, +b: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +i: Nat, +q: B.Tile, +j: Nat, +o: Bool,
  +ap: M.Yes(B.apart(ts)), +e: C.At(ts, i, q), +h: M.Yes(H.on_side(B.touching(B.Tile{B.Conveyor{}, 1n+a, 1n+b, r, set, to, ls}, q), r))) ->
    {B.Track{18790482, False{}, r, Some{i}, B.belt_facing(Some{q}, r)} == part_here(B.Tile{B.Conveyor{}, 1n+a, 1n+b, r, set, to, ls}, ts, j, o) : B.Part}:
  +t = {B.Tile{B.Conveyor{}, 1n+a, 1n+b, r, set, to, ls} : B.Tile}
  %Equal.sym(+List<Nat>, B.row_at(Nil{}, j), Nil{}, row_none(j)) : {B.Track{18790482, False{}, r, Some{i}, B.belt_facing(Some{q}, r)} == B.part_of(B.Conveyor{}, r, set, t, M.Nominal{}, ts, j, o, B.permute(_, B.near(ts, 0n, t))) : B.Part}
  %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.near(ts, 0n, t)), r), Some{i}, front_is(ts, i, q, a, b, r, set, to, ls, r, ap, e, h)) : {B.Track{18790482, False{}, r, Some{i}, B.belt_facing(Some{q}, r)} == B.track(18790482, False{}, r, _, ts) : B.Part}
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, i), Some{q}, e) : {B.Track{18790482, False{}, r, Some{i}, B.belt_facing(Some{q}, r)} == B.Track{18790482, False{}, r, Some{i}, B.belt_facing(_, r)} : B.Part}
  {==}

def oven_facing(q: B.Tile, +r: Game.Rot, +o: M.Yes(C.is_oven_block(B.block_of(q)))) -> {B.belt_facing(Some{q}, r) == False{} : Bool}:
  match q:
    case B.Tile{+b, x, y, rot, set, to, ls}:
      %Equal.sym(B.Block, b, B.Smelter{}, is_oven(b, o)) : {B.is_belt(_) && P.same_rot(rot, r) == False{} : Bool}
      {==}

# The conveyor of the two inlets, in front of the smelter i.
def carry_part(+ts: +List<B.Tile>, +ro: +List<K.Role>, +a: Nat, +b: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +i: Nat, +q: B.Tile, +item: M.Item, +j: Nat, +o: Bool,
  +ap: M.Yes(B.apart(ts)), +e: C.At(ts, i, q), +h: M.Yes(H.on_side(B.touching(B.Tile{B.Conveyor{}, 1n+a, 1n+b, r, set, to, ls}, q), r)), +ov: M.Yes(C.is_oven_block(B.block_of(q))), +ri: {K.role(ro, i) == Some{K.Starved{}} : Maybe<&2, K.Role>}) ->
    M.Yes(K.part_ok(ro, D.Kit{D.Flow{item, False{}}, r}, K.Carries{}, part_here(B.Tile{B.Conveyor{}, 1n+a, 1n+b, r, set, to, ls}, ts, j, o))):
  %front_part(ts, a, b, r, set, to, ls, i, q, j, o, ap, e, h) : M.Yes(K.part_ok(ro, D.Kit{D.Flow{item, False{}}, r}, K.Carries{}, _))
  %Equal.sym(Bool, B.belt_facing(Some{q}, r), False{}, oven_facing(q, r, ov)) : M.Yes(K.part_ok(ro, D.Kit{D.Flow{item, False{}}, r}, K.Carries{}, B.Track{18790482, False{}, r, Some{i}, _}))
  %Equal.sym(Maybe<&2, K.Role>, K.role(ro, i), Some{K.Starved{}}, ri) : M.Yes(B.same_rot(r, r) && K.is_oven(_))
  M.joined(B.same_rot(r, r), True{}, B.rot_same(r), {==})

# The conveyor outside, that hands to the one in front of the smelter from the side.
def side_part(+ts: +List<B.Tile>, +ro: +List<K.Role>, +a: Nat, +b: Nat, +d: Game.Rot, +r: Game.Rot, +i: Nat, +q: B.Tile, +item: M.Item, +j: Nat, +o: Bool,
  +ap: M.Yes(B.apart(ts)), +e: C.At(ts, i, q), +h: M.Yes(H.on_side(B.touching(B.Tile{B.Conveyor{}, 1n+a, 1n+b, d, None{}, None{}, Nil{}}, q), d)), +ri: {K.role(ro, i) == Some{K.Carries{}} : Maybe<&2, K.Role>}, +s: M.Yes(K.sideways(M.meet(0n, d, r)))) ->
    M.Yes(K.part_ok(ro, D.Kit{D.Flow{item, False{}}, r}, K.Side{}, part_here(B.Tile{B.Conveyor{}, 1n+a, 1n+b, d, None{}, None{}, Nil{}}, ts, j, o))):
  %front_part(ts, a, b, d, None{}, None{}, Nil{}, i, q, j, o, ap, e, h) : M.Yes(K.part_ok(ro, D.Kit{D.Flow{item, False{}}, r}, K.Side{}, _))
  %Equal.sym(Maybe<&2, K.Role>, K.role(ro, i), Some{K.Carries{}}, ri) : M.Yes(K.is_belt(_) && K.sideways(M.meet(0n, d, r)))
  s

def outer_part(+ts: +List<B.Tile>, +ro: +List<K.Role>, +x: Nat, +y: Nat, s: Game.Rot, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +i: Nat, +item: M.Item, +j: Nat, +o: Bool,
  +ap: M.Yes(B.apart(ts)), +e: C.At(ts, i, belt_tile(x, y, r, set, to, ls)), +ri: {K.role(ro, i) == Some{K.Carries{}} : Maybe<&2, K.Role>}, +h: Beside(s, r)) ->
    M.Yes(K.part_ok(ro, D.Kit{D.Flow{item, False{}}, r}, K.Side{}, part_here(outer(x, y, s), ts, j, o))):
  match s:
    case Game.East{}:
      (_, +w) = h
      side_part(ts, ro, 4n+x, 3n+y, Game.West{}, r, i, belt_tile(x, y, r, set, to, ls), item, j, o, ap, e, outer_faces(Game.East{}, x, y, r, set, to, ls), ri, w)
    case Game.North{}:
      (_, +w) = h
      side_part(ts, ro, 3n+x, 4n+y, Game.South{}, r, i, belt_tile(x, y, r, set, to, ls), item, j, o, ap, e, outer_faces(Game.North{}, x, y, r, set, to, ls), ri, w)
    case Game.West{}:
      (_, +w) = h
      side_part(ts, ro, 2n+x, 3n+y, Game.East{}, r, i, belt_tile(x, y, r, set, to, ls), item, j, o, ap, e, outer_faces(Game.West{}, x, y, r, set, to, ls), ri, w)
    case Game.South{}:
      (_, +w) = h
      side_part(ts, ro, 3n+x, 2n+y, Game.North{}, r, i, belt_tile(x, y, r, set, to, ls), item, j, o, ap, e, outer_faces(Game.South{}, x, y, r, set, to, ls), ri, w)

def outer_belt(+x: Nat, +y: Nat, s: Game.Rot) -> M.Yes(is_conveyor(B.block_of(outer(x, y, s)))):
  match s:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def lead_spot(l: B.Lead) -> Game.Link:
  match l:
    case B.Lead{i, e, at, d, q}:
      at

def lead_way(l: B.Lead) -> Game.Rot:
  match l:
    case B.Lead{i, e, at, d, q}:
      d

def back_fit(l: B.Lead, +vs: +List<B.Tile>, +h: M.Yes(fits(plain(vs), vs))) -> M.Yes(fits(plain(B.outside(B.Conveyor{}, lead_spot(l), lead_way(l), None{}) <> vs), B.outside(B.Conveyor{}, lead_spot(l), lead_way(l), None{}) <> vs)):
  match l:
    case B.Lead{i, e, Game.Link{x, y}, d, q}:
      h

def backs_fit(ls: +List<B.Lead>, +vs: +List<B.Tile>, +h: M.Yes(fits(plain(vs), vs))) -> M.Yes(fits(plain(List.append(&2, B.Tile, B.backs(ls), vs)), List.append(&2, B.Tile, B.backs(ls), vs))):
  match ls:
    case Nil{}:
      h
    case Con{B.Lead{+i, +e, +l, +d, +q}, +r}:
      back_fit(B.Lead{i, e, l, d, q}, List.append(&2, B.Tile, B.backs(r), vs), backs_fit(r, vs, h))

# What the feeds have to be: one from behind the conveyor with the item, all others from the side.
def Floods(+fs: +List<B.Feed>, +ro: +List<K.Role>, +item: M.Item, +r: Game.Rot) -> Data:
  M.Both(M.Yes(K.fine_feeds(fs, ro, D.Kit{D.Flow{item, False{}}, r})), M.Both(M.Yes(K.any_back(fs, ro, D.Kit{D.Flow{item, False{}}, r})), M.Yes(K.seldom(fs))))

def pair_unsure(+p: Rate.Rate, +n: Nat, +us: +List<B.Tile>, +a: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ks: +List<Game.Link>, +s: Game.Rot, +i: Nat, +q: B.Tile, +ls: +List<B.Lead>, +dr: B.Drains, +grid: +List<Game.Link>, +item: M.Item, +fault: Bool,
  +raw: M.Yes(H.raw(item)), +ch: M.Yes(all_cheap(us)), +ea: C.At(us, a, belt_tile(x, y, r, set, to, ks)), +eq: C.At(us, i, q), +ov: M.Yes(C.is_oven_block(B.block_of(q))), +h: M.Yes(H.on_side(B.touching(belt_tile(x, y, r, set, to, ks), q), r)), +bs: Beside(s, r),
  +vf: M.Yes(fits(plain(B.voids_of(dr)), B.voids_of(dr))), +ap: M.Yes(B.apart(two_places(us, outer(x, y, s), ls, dr))),
  +fl: Floods(two_feeds(us, ls), cast(us, a, List.append(&2, B.Tile, B.backs(ls), B.voids_of(dr))), item, r), li: K.Lists(item), +some: M.Yes(Nat.is_le(1n, Rate.num(p))), k: KeepsSite(p, n, fault, two_site(us, outer(x, y, s), ls, dr, grid))) -> Empty:
  (+fe, more) = fl
  (+ba, +se) = more
  +rest = {List.append(&2, B.Tile, B.backs(ls), B.voids_of(dr)) : +List<B.Tile>}
  +xo = {outer(x, y, s) : B.Tile}
  +t0 = {belt_tile(x, y, r, set, to, ks) : B.Tile}
  +ro = {cast(us, a, rest) : +List<K.Role>}
  +ts = {whole(us, xo, rest) : +List<B.Tile>}
  +fs = {two_feeds(us, ls) : +List<B.Feed>}
  +nodes = {B.grid_nodes(grid, us) : +List<Nat>}
  +xv = {outer_belt(x, y, s) : M.Yes(is_conveyor(B.block_of(xo)))}
  +rv = {backs_fit(ls, B.voids_of(dr), vf) : M.Yes(fits(plain(rest), rest))}
  +fi = {lane_fits(us, a, t0, K.Side{} <> plain(rest), xo <> rest, ch, ea, {==}, M.joined(fit(K.Side{}, B.block_of(xo)), fits(plain(rest), rest), side_fit(B.block_of(xo), xv), rv)) : M.Yes(fits(ro, ts))}
  +qe = {C.at_left(us, i, xo <> rest, q, eq) : C.At(ts, i, q)}
  +te = {C.at_left(us, a, xo <> rest, t0, ea) : C.At(ts, a, t0)}
  site_unsure(p, n, ts, fs, nodes, Nil{}, fault, ro, item, r, li,
    stuck_site(us, a, t0, xo, rest, fs, B.power(ts, nodes, Nil{}), item, r, fault, raw, ch, ea, {==}, xv, rv,
      +j => +o => carry_part(ts, ro, 3n+x, 3n+y, r, set, to, ks, i, q, item, j, o, ap, qe, h, ov, smelter_role(ro, ts, i, q, fi, qe, ov)),
      +j => +o => outer_part(ts, ro, x, y, s, r, set, to, ks, a, item, j, o, ap, te, lane_role(us, a, K.Side{} <> plain(rest), t0, ea), bs), fe, ba),
    trayless(ro, ts, fi), se, some, k)

# ---- The two feeds ----

def back_back(r: Game.Rot) -> M.Yes(B.same_rot(B.back(B.back(r)), r)):
  match r:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def behind_ok(+ro: +List<K.Role>, +a: Nat, +r: Game.Rot, +k: Nat, +item: M.Item, +q: Rate.Rate, +ra: {K.role(ro, a) == Some{K.Carries{}} : Maybe<&2, K.Role>}) -> M.Yes(K.back_feed(ro, D.Kit{D.Flow{item, False{}}, r}, B.Feed{Some{a}, B.back(B.back(r)), k, item, q})):
  %Equal.sym(Maybe<&2, K.Role>, K.role(ro, a), Some{K.Carries{}}, ra) : M.Yes(K.is_belt(_) && (B.same_rot(B.back(B.back(r)), r) && M.same_item(item, item)))
  M.joined(B.same_rot(B.back(B.back(r)), r), M.same_item(item, item), back_back(r), M.item_same(item))

def beside_ok(+ro: +List<K.Role>, +n: Nat, +d: Game.Rot, +k: Nat, +item: M.Item, +q: Rate.Rate, +rn: {K.role(ro, n) == Some{K.Side{}} : Maybe<&2, K.Role>}) -> M.Yes(K.side_feed(ro, B.Feed{Some{n}, d, k, item, q})):
  %Equal.sym(Maybe<&2, K.Role>, K.role(ro, n), Some{K.Side{}}, rn) : M.Yes(K.is_side(_))
  {==}

def floods_first(+us: +List<B.Tile>, +ro: +List<K.Role>, +a: Nat, +n: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +s: Game.Rot, +i: M.Item, +q: Rate.Rate, +j: M.Item, +p: Rate.Rate, +ra: {K.role(ro, a) == Some{K.Carries{}} : Maybe<&2, K.Role>}, +rn: {K.role(ro, n) == Some{K.Side{}} : Maybe<&2, K.Role>}, +sq: feed_slow(q), +sp: feed_slow(p)) ->
    Floods(two_feeds(us, behind_lead(a, x, y, r, i, q) <> (beside_lead(n, x, y, s, j, p) <> Nil{})), ro, i, r):
  +z = Nat.add(B.tlen(us), 1n)
  +k = {D.Kit{D.Flow{i, False{}}, r} : D.Kit}
  +f = {B.Feed{Some{a}, B.back(B.back(r)), z, i, Rate.per_tick(q)} : B.Feed}
  +g = {B.Feed{Some{n}, B.back(s), 1n+z, j, Rate.per_tick(p)} : B.Feed}
  +bk = {behind_ok(ro, a, r, z, i, Rate.per_tick(q), ra) : M.Yes(K.back_feed(ro, k, f))}
  (M.joined(K.fine_feed(ro, k, f), K.fine_feed(ro, k, g) && True{}, or_first(K.back_feed(ro, k, f), K.side_feed(ro, f), bk),
      M.joined(K.fine_feed(ro, k, g), True{}, or_second(K.back_feed(ro, k, g), K.side_feed(ro, g), beside_ok(ro, n, B.back(s), 1n+z, j, Rate.per_tick(p), rn)), {==})),
    (or_first(K.back_feed(ro, k, f), K.back_feed(ro, k, g) || False{}, bk),
      M.joined(K.seldom_rate(Rate.per_tick(q)), K.seldom_rate(Rate.per_tick(p)) && True{}, sq, M.joined(K.seldom_rate(Rate.per_tick(p)), True{}, sp, {==}))))

def floods_second(+us: +List<B.Tile>, +ro: +List<K.Role>, +a: Nat, +n: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +s: Game.Rot, +i: M.Item, +q: Rate.Rate, +j: M.Item, +p: Rate.Rate, +ra: {K.role(ro, a) == Some{K.Carries{}} : Maybe<&2, K.Role>}, +rn: {K.role(ro, n) == Some{K.Side{}} : Maybe<&2, K.Role>}, +sq: feed_slow(q), +sp: feed_slow(p)) ->
    Floods(two_feeds(us, beside_lead(n, x, y, s, j, p) <> (behind_lead(a, x, y, r, i, q) <> Nil{})), ro, i, r):
  +z = Nat.add(B.tlen(us), 1n)
  +k = {D.Kit{D.Flow{i, False{}}, r} : D.Kit}
  +f = {B.Feed{Some{a}, B.back(B.back(r)), 1n+z, i, Rate.per_tick(q)} : B.Feed}
  +g = {B.Feed{Some{n}, B.back(s), z, j, Rate.per_tick(p)} : B.Feed}
  +bk = {behind_ok(ro, a, r, 1n+z, i, Rate.per_tick(q), ra) : M.Yes(K.back_feed(ro, k, f))}
  (M.joined(K.fine_feed(ro, k, g), K.fine_feed(ro, k, f) && True{}, or_second(K.back_feed(ro, k, g), K.side_feed(ro, g), beside_ok(ro, n, B.back(s), z, j, Rate.per_tick(p), rn)),
      M.joined(K.fine_feed(ro, k, f), True{}, or_first(K.back_feed(ro, k, f), K.side_feed(ro, f), bk), {==})),
    (or_second(K.back_feed(ro, k, g), K.back_feed(ro, k, f) || False{}, or_first(K.back_feed(ro, k, f), False{}, bk)),
      M.joined(K.seldom_rate(Rate.per_tick(p)), K.seldom_rate(Rate.per_tick(q)) && True{}, sp, M.joined(K.seldom_rate(Rate.per_tick(q)), True{}, sq, {==}))))


# ---- Joined with a design ----

def lead_use(+us: +List<B.Tile>, +x: Nat, +y: Nat, +s1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +s2: Game.Rot, +i2: M.Item, +q2: Rate.Rate, +sp: B.Spot, +e: {B.find(us, 0n, 4n+x, 4n+y) == Some{sp} : Maybe<&2, B.Spot>}) ->
    {B.leads(P.Inlet{x, y, s1, i1, q1} <> (P.Inlet{x, y, s2, i2, q2} <> Nil{}), us, B.tlen(us)) == lead_two(Some{sp}, x, y, s1, i1, q1, s2, i2, q2, B.tlen(us)) : B.Leads}:
  %e : {B.leads(P.Inlet{x, y, s1, i1, q1} <> (P.Inlet{x, y, s2, i2, q2} <> Nil{}), us, B.tlen(us)) == lead_two(_, x, y, s1, i1, q1, s2, i2, q2, B.tlen(us)) : B.Leads}
  {==}

# The conveyor a of the print, in front of the smelter i.
def Lane(+us: +List<B.Tile>, +a: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ks: +List<Game.Link>, +i: Nat, +q: B.Tile) -> Data:
  M.Both(M.Yes(all_cheap(us)), M.Both(C.At(us, a, belt_tile(x, y, r, set, to, ks)), M.Both(C.At(us, i, q), M.Both(M.Yes(C.is_oven_block(B.block_of(q))), M.Both(M.Yes(H.on_side(B.touching(belt_tile(x, y, r, set, to, ks), q), r)),
    {B.find(us, 0n, 4n+x, 4n+y) == Some{B.Spot{a, belt_tile(x, y, r, set, to, ks)}} : Maybe<&2, B.Spot>})))))

def done_with(+p: Rate.Rate, +n: Nat, +us: +List<B.Tile>, +a: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ks: +List<Game.Link>, +s: Game.Rot, +i: Nat, +q: B.Tile, +ls: +List<B.Lead>, +ld: B.Leads, +dr: B.Drains, +grid: +List<Game.Link>, +item: M.Item, +fault: Bool,
  +raw: M.Yes(H.raw(item)), +la: Lane(us, a, x, y, r, set, to, ks, i, q), +bs: Beside(s, r), +sk: Sinks(dr), +el: {ld == B.Leads{outer(x, y, s) <> Nil{}, ls, Nil{}} : B.Leads}, +eg: {B.grouped(ls) == ls : +List<B.Lead>},
  +ap: M.Yes(B.apart(B.places_of(B.site_of(us, ld, dr, grid)))), +fl: Floods(two_feeds(us, ls), cast(us, a, List.append(&2, B.Tile, B.backs(ls), B.voids_of(dr))), item, r), li: K.Lists(item), +some: M.Yes(Nat.is_le(1n, Rate.num(p))), k: KeepsSite(p, n, fault, B.site_of(us, ld, dr, grid))) -> Empty:
  (+ch, m1) = la
  (+ea, m2) = m1
  (+eq, m3) = m2
  (+ov, m4) = m3
  (+hs, fd) = m4
  (+ed, +vf) = sk
  +st = {Equal.sym(B.Site, two_site(us, outer(x, y, s), ls, dr, grid), B.site_of(us, ld, dr, grid), site_two(us, ld, outer(x, y, s), ls, dr, grid, el, eg, ed)) : {B.site_of(us, ld, dr, grid) == two_site(us, outer(x, y, s), ls, dr, grid) : B.Site}}
  pair_unsure(p, n, us, a, x, y, r, set, to, ks, s, i, q, ls, dr, grid, item, fault, raw, ch, ea, eq, ov, hs, bs, vf,
    (%st : M.Yes(B.apart(B.places_of(_))); ap), fl, li, some, (%st : KeepsSite(p, n, fault, _); k))

def roles_at(+us: +List<B.Tile>, +a: Nat, +t: B.Tile, +rest: +List<B.Tile>, +e: C.At(us, a, t)) -> M.Both({K.role(cast(us, a, rest), a) == Some{K.Carries{}} : Maybe<&2, K.Role>}, {K.role(cast(us, a, rest), B.tlen(us)) == Some{K.Side{}} : Maybe<&2, K.Role>}):
  (lane_role(us, a, K.Side{} <> plain(rest), t, e), after_lane(us, a, K.Side{} <> plain(rest), t, e))

def done_first(+p: Rate.Rate, +n: Nat, +us: +List<B.Tile>, +a: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ks: +List<Game.Link>, +s: Game.Rot, +i: Nat, +q: B.Tile, +dr: B.Drains, +grid: +List<Game.Link>, +v: M.Item, +w: M.Item, +qv: Rate.Rate, +qw: Rate.Rate, +fault: Bool,
  +raw: M.Yes(H.raw(v)), +od: odd(v, w), +sv: feed_slow(qv), +sw: feed_slow(qw), +la: Lane(us, a, x, y, r, set, to, ks, i, q), +bs: Beside(s, r), +sk: Sinks(dr),
  +ap: M.Yes(B.apart(B.places_of(B.site_of(us, B.leads(P.Inlet{x, y, B.back(r), v, qv} <> (P.Inlet{x, y, s, w, qw} <> Nil{}), us, B.tlen(us)), dr, grid)))), li: K.Lists(v), +some: M.Yes(Nat.is_le(1n, Rate.num(p))),
  k: KeepsSite(p, n, fault, B.site_of(us, B.leads(P.Inlet{x, y, B.back(r), v, qv} <> (P.Inlet{x, y, s, w, qw} <> Nil{}), us, B.tlen(us)), dr, grid))) -> Empty:
  (+ch, m1) = la
  (+ea, m2) = m1
  (+eq, m3) = m2
  (+ov, m4) = m3
  (+hs, +fd) = m4
  +t0 = {belt_tile(x, y, r, set, to, ks) : B.Tile}
  +ld = {B.leads(P.Inlet{x, y, B.back(r), v, qv} <> (P.Inlet{x, y, s, w, qw} <> Nil{}), us, B.tlen(us)) : B.Leads}
  +l1 = {behind_lead(a, x, y, r, v, qv) : B.Lead}
  +l2 = {beside_lead(B.tlen(us), x, y, s, w, qw) : B.Lead}
  +ls = {l1 <> (l2 <> Nil{}) : +List<B.Lead>}
  +rest = {List.append(&2, B.Tile, B.backs(ls), B.voids_of(dr)) : +List<B.Tile>}
  +ro = {cast(us, a, rest) : +List<K.Role>}
  +tl = {K.Side{} <> plain(rest) : +List<K.Role>}
  done_with(p, n, us, a, x, y, r, set, to, ks, s, i, q, ls, ld, dr, grid, v, fault, raw, (ch, (ea, (eq, (ov, (hs, fd))))), bs, sk,
    Equal.trans(B.Leads, ld, lead_two(Some{B.Spot{a, t0}}, x, y, B.back(r), v, qv, s, w, qw, B.tlen(us)), B.Leads{outer(x, y, s) <> Nil{}, ls, Nil{}},
      lead_use(us, x, y, B.back(r), v, qv, s, w, qw, B.Spot{a, t0}, fd), two_behind(r, s, a, x, y, set, to, ks, v, qv, w, qw, B.tlen(us), bs)),
    grouped_two(v, w, Some{a}, B.ahead(4n+x, 4n+y, B.back(r), 1n), B.back(B.back(r)), qv, Some{B.tlen(us)}, B.ahead(4n+x, 4n+y, s, 2n), B.back(s), qw, od),
    ap, floods_first(us, ro, a, B.tlen(us), x, y, r, s, v, qv, w, qw, lane_role(us, a, tl, t0, ea), after_lane(us, a, tl, t0, ea), sv, sw), li, some, k)

def done_second(+p: Rate.Rate, +n: Nat, +us: +List<B.Tile>, +a: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ks: +List<Game.Link>, +s: Game.Rot, +i: Nat, +q: B.Tile, +dr: B.Drains, +grid: +List<Game.Link>, +v: M.Item, +w: M.Item, +qv: Rate.Rate, +qw: Rate.Rate, +fault: Bool,
  +raw: M.Yes(H.raw(v)), +od: odd(w, v), +sv: feed_slow(qv), +sw: feed_slow(qw), +la: Lane(us, a, x, y, r, set, to, ks, i, q), +bs: Beside(s, r), +sk: Sinks(dr),
  +ap: M.Yes(B.apart(B.places_of(B.site_of(us, B.leads(P.Inlet{x, y, s, w, qw} <> (P.Inlet{x, y, B.back(r), v, qv} <> Nil{}), us, B.tlen(us)), dr, grid)))), li: K.Lists(v), +some: M.Yes(Nat.is_le(1n, Rate.num(p))),
  k: KeepsSite(p, n, fault, B.site_of(us, B.leads(P.Inlet{x, y, s, w, qw} <> (P.Inlet{x, y, B.back(r), v, qv} <> Nil{}), us, B.tlen(us)), dr, grid))) -> Empty:
  (+ch, m1) = la
  (+ea, m2) = m1
  (+eq, m3) = m2
  (+ov, m4) = m3
  (+hs, +fd) = m4
  +t0 = {belt_tile(x, y, r, set, to, ks) : B.Tile}
  +ld = {B.leads(P.Inlet{x, y, s, w, qw} <> (P.Inlet{x, y, B.back(r), v, qv} <> Nil{}), us, B.tlen(us)) : B.Leads}
  +l1 = {behind_lead(a, x, y, r, v, qv) : B.Lead}
  +l2 = {beside_lead(B.tlen(us), x, y, s, w, qw) : B.Lead}
  +ls = {l2 <> (l1 <> Nil{}) : +List<B.Lead>}
  +rest = {List.append(&2, B.Tile, B.backs(ls), B.voids_of(dr)) : +List<B.Tile>}
  +ro = {cast(us, a, rest) : +List<K.Role>}
  +tl = {K.Side{} <> plain(rest) : +List<K.Role>}
  done_with(p, n, us, a, x, y, r, set, to, ks, s, i, q, ls, ld, dr, grid, v, fault, raw, (ch, (ea, (eq, (ov, (hs, fd))))), bs, sk,
    Equal.trans(B.Leads, ld, lead_two(Some{B.Spot{a, t0}}, x, y, s, w, qw, B.back(r), v, qv, B.tlen(us)), B.Leads{outer(x, y, s) <> Nil{}, ls, Nil{}},
      lead_use(us, x, y, s, w, qw, B.back(r), v, qv, B.Spot{a, t0}, fd), two_beside(r, s, a, x, y, set, to, ks, v, qv, w, qw, B.tlen(us), bs)),
    grouped_two(w, v, Some{B.tlen(us)}, B.ahead(4n+x, 4n+y, s, 2n), B.back(s), qw, Some{a}, B.ahead(4n+x, 4n+y, B.back(r), 1n), B.back(B.back(r)), qv, od),
    ap, floods_second(us, ro, a, B.tlen(us), x, y, r, s, v, qv, w, qw, lane_role(us, a, tl, t0, ea), after_lane(us, a, tl, t0, ea), sv, sw), li, some, k)

# ---- From which sides ----

def Sided(+r: Game.Rot, +s: Game.Rot, +t: Game.Rot) -> Type:
  ({s == B.back(r) : Game.Rot} & Beside(t, r)) | ({t == B.back(r) : Game.Rot} & Beside(s, r))

def sided(r: Game.Rot, s: Game.Rot, t: Game.Rot, +a: M.No(P.same_rot(s, r)), +b: M.No(P.same_rot(t, r)), +c: M.No(P.same_rot(s, t)), +d: M.No(P.same_rot(s, B.back(t)))) -> Sided(r, s, t):
  match r s t:
    case Game.East{} Game.East{} Game.East{}:
      Empty.absurd(Sided(Game.East{}, Game.East{}, Game.East{}), A.true_false(a))
    case Game.East{} Game.East{} Game.North{}:
      Empty.absurd(Sided(Game.East{}, Game.East{}, Game.North{}), A.true_false(a))
    case Game.East{} Game.East{} Game.West{}:
      Empty.absurd(Sided(Game.East{}, Game.East{}, Game.West{}), A.true_false(a))
    case Game.East{} Game.East{} Game.South{}:
      Empty.absurd(Sided(Game.East{}, Game.East{}, Game.South{}), A.true_false(a))
    case Game.East{} Game.North{} Game.East{}:
      Empty.absurd(Sided(Game.East{}, Game.North{}, Game.East{}), A.true_false(b))
    case Game.East{} Game.North{} Game.North{}:
      Empty.absurd(Sided(Game.East{}, Game.North{}, Game.North{}), A.true_false(c))
    case Game.East{} Game.North{} Game.West{}:
      Inr{({==}, ({==}, {==}))}
    case Game.East{} Game.North{} Game.South{}:
      Empty.absurd(Sided(Game.East{}, Game.North{}, Game.South{}), A.true_false(d))
    case Game.East{} Game.West{} Game.East{}:
      Empty.absurd(Sided(Game.East{}, Game.West{}, Game.East{}), A.true_false(b))
    case Game.East{} Game.West{} Game.North{}:
      Inl{({==}, ({==}, {==}))}
    case Game.East{} Game.West{} Game.West{}:
      Empty.absurd(Sided(Game.East{}, Game.West{}, Game.West{}), A.true_false(c))
    case Game.East{} Game.West{} Game.South{}:
      Inl{({==}, ({==}, {==}))}
    case Game.East{} Game.South{} Game.East{}:
      Empty.absurd(Sided(Game.East{}, Game.South{}, Game.East{}), A.true_false(b))
    case Game.East{} Game.South{} Game.North{}:
      Empty.absurd(Sided(Game.East{}, Game.South{}, Game.North{}), A.true_false(d))
    case Game.East{} Game.South{} Game.West{}:
      Inr{({==}, ({==}, {==}))}
    case Game.East{} Game.South{} Game.South{}:
      Empty.absurd(Sided(Game.East{}, Game.South{}, Game.South{}), A.true_false(c))
    case Game.North{} Game.East{} Game.East{}:
      Empty.absurd(Sided(Game.North{}, Game.East{}, Game.East{}), A.true_false(c))
    case Game.North{} Game.East{} Game.North{}:
      Empty.absurd(Sided(Game.North{}, Game.East{}, Game.North{}), A.true_false(b))
    case Game.North{} Game.East{} Game.West{}:
      Empty.absurd(Sided(Game.North{}, Game.East{}, Game.West{}), A.true_false(d))
    case Game.North{} Game.East{} Game.South{}:
      Inr{({==}, ({==}, {==}))}
    case Game.North{} Game.North{} Game.East{}:
      Empty.absurd(Sided(Game.North{}, Game.North{}, Game.East{}), A.true_false(a))
    case Game.North{} Game.North{} Game.North{}:
      Empty.absurd(Sided(Game.North{}, Game.North{}, Game.North{}), A.true_false(a))
    case Game.North{} Game.North{} Game.West{}:
      Empty.absurd(Sided(Game.North{}, Game.North{}, Game.West{}), A.true_false(a))
    case Game.North{} Game.North{} Game.South{}:
      Empty.absurd(Sided(Game.North{}, Game.North{}, Game.South{}), A.true_false(a))
    case Game.North{} Game.West{} Game.East{}:
      Empty.absurd(Sided(Game.North{}, Game.West{}, Game.East{}), A.true_false(d))
    case Game.North{} Game.West{} Game.North{}:
      Empty.absurd(Sided(Game.North{}, Game.West{}, Game.North{}), A.true_false(b))
    case Game.North{} Game.West{} Game.West{}:
      Empty.absurd(Sided(Game.North{}, Game.West{}, Game.West{}), A.true_false(c))
    case Game.North{} Game.West{} Game.South{}:
      Inr{({==}, ({==}, {==}))}
    case Game.North{} Game.South{} Game.East{}:
      Inl{({==}, ({==}, {==}))}
    case Game.North{} Game.South{} Game.North{}:
      Empty.absurd(Sided(Game.North{}, Game.South{}, Game.North{}), A.true_false(b))
    case Game.North{} Game.South{} Game.West{}:
      Inl{({==}, ({==}, {==}))}
    case Game.North{} Game.South{} Game.South{}:
      Empty.absurd(Sided(Game.North{}, Game.South{}, Game.South{}), A.true_false(c))
    case Game.West{} Game.East{} Game.East{}:
      Empty.absurd(Sided(Game.West{}, Game.East{}, Game.East{}), A.true_false(c))
    case Game.West{} Game.East{} Game.North{}:
      Inl{({==}, ({==}, {==}))}
    case Game.West{} Game.East{} Game.West{}:
      Empty.absurd(Sided(Game.West{}, Game.East{}, Game.West{}), A.true_false(b))
    case Game.West{} Game.East{} Game.South{}:
      Inl{({==}, ({==}, {==}))}
    case Game.West{} Game.North{} Game.East{}:
      Inr{({==}, ({==}, {==}))}
    case Game.West{} Game.North{} Game.North{}:
      Empty.absurd(Sided(Game.West{}, Game.North{}, Game.North{}), A.true_false(c))
    case Game.West{} Game.North{} Game.West{}:
      Empty.absurd(Sided(Game.West{}, Game.North{}, Game.West{}), A.true_false(b))
    case Game.West{} Game.North{} Game.South{}:
      Empty.absurd(Sided(Game.West{}, Game.North{}, Game.South{}), A.true_false(d))
    case Game.West{} Game.West{} Game.East{}:
      Empty.absurd(Sided(Game.West{}, Game.West{}, Game.East{}), A.true_false(a))
    case Game.West{} Game.West{} Game.North{}:
      Empty.absurd(Sided(Game.West{}, Game.West{}, Game.North{}), A.true_false(a))
    case Game.West{} Game.West{} Game.West{}:
      Empty.absurd(Sided(Game.West{}, Game.West{}, Game.West{}), A.true_false(a))
    case Game.West{} Game.West{} Game.South{}:
      Empty.absurd(Sided(Game.West{}, Game.West{}, Game.South{}), A.true_false(a))
    case Game.West{} Game.South{} Game.East{}:
      Inr{({==}, ({==}, {==}))}
    case Game.West{} Game.South{} Game.North{}:
      Empty.absurd(Sided(Game.West{}, Game.South{}, Game.North{}), A.true_false(d))
    case Game.West{} Game.South{} Game.West{}:
      Empty.absurd(Sided(Game.West{}, Game.South{}, Game.West{}), A.true_false(b))
    case Game.West{} Game.South{} Game.South{}:
      Empty.absurd(Sided(Game.West{}, Game.South{}, Game.South{}), A.true_false(c))
    case Game.South{} Game.East{} Game.East{}:
      Empty.absurd(Sided(Game.South{}, Game.East{}, Game.East{}), A.true_false(c))
    case Game.South{} Game.East{} Game.North{}:
      Inr{({==}, ({==}, {==}))}
    case Game.South{} Game.East{} Game.West{}:
      Empty.absurd(Sided(Game.South{}, Game.East{}, Game.West{}), A.true_false(d))
    case Game.South{} Game.East{} Game.South{}:
      Empty.absurd(Sided(Game.South{}, Game.East{}, Game.South{}), A.true_false(b))
    case Game.South{} Game.North{} Game.East{}:
      Inl{({==}, ({==}, {==}))}
    case Game.South{} Game.North{} Game.North{}:
      Empty.absurd(Sided(Game.South{}, Game.North{}, Game.North{}), A.true_false(c))
    case Game.South{} Game.North{} Game.West{}:
      Inl{({==}, ({==}, {==}))}
    case Game.South{} Game.North{} Game.South{}:
      Empty.absurd(Sided(Game.South{}, Game.North{}, Game.South{}), A.true_false(b))
    case Game.South{} Game.West{} Game.East{}:
      Empty.absurd(Sided(Game.South{}, Game.West{}, Game.East{}), A.true_false(d))
    case Game.South{} Game.West{} Game.North{}:
      Inr{({==}, ({==}, {==}))}
    case Game.South{} Game.West{} Game.West{}:
      Empty.absurd(Sided(Game.South{}, Game.West{}, Game.West{}), A.true_false(c))
    case Game.South{} Game.West{} Game.South{}:
      Empty.absurd(Sided(Game.South{}, Game.West{}, Game.South{}), A.true_false(b))
    case Game.South{} Game.South{} Game.East{}:
      Empty.absurd(Sided(Game.South{}, Game.South{}, Game.East{}), A.true_false(a))
    case Game.South{} Game.South{} Game.North{}:
      Empty.absurd(Sided(Game.South{}, Game.South{}, Game.North{}), A.true_false(a))
    case Game.South{} Game.South{} Game.West{}:
      Empty.absurd(Sided(Game.South{}, Game.South{}, Game.West{}), A.true_false(a))
    case Game.South{} Game.South{} Game.South{}:
      Empty.absurd(Sided(Game.South{}, Game.South{}, Game.South{}), A.true_false(a))

def no_rot(b: Bool, +x: Game.Rot, +y: Game.Rot, +e: {P.same_rot(x, y) == b : Bool}, f: {x == y : Game.Rot} -> Empty) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), f(C.rot_true(x, y, e)))
    case False{}:
      {==}

def under_next(u: Nat, x: Nat, +h: M.Yes(Nat.is_lt(u, 1n+x))) -> M.Yes(Nat.is_le(u, x)):
  match u x:
    case 0n x:
      A.zero_le(x)
    case 1n+k 0n:
      Empty.absurd(M.Yes(Nat.is_le(1n+k, 0n)), A.not_lt_zero(k, h))
    case 1n+k 1n+z:
      under_next(k, z, h)

def inside_one(+u: Nat, +x: Nat, +h: M.Yes(M.inside(u, x, 1n))) -> {x == u : Nat}:
  A.le_antisym(x, u, M.left(Nat.is_le(x, u), Nat.is_lt(u, Nat.add(x, 1n)), h), under_next(u, x, (%Equal.sym(Nat, 1n+x, Nat.add(x, 1n), A.add_comm(1n, x)) : M.Yes(Nat.is_lt(u, _));
    M.right(Nat.is_le(x, u), Nat.is_lt(u, Nat.add(x, 1n)), h))))

# A port on a conveyor a.
def On(+us: +List<B.Tile>, +b: B.Bounds, +a: Nat, +t: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot) -> Data:
  M.Both(M.Yes(C.over_link(t, C.port_cell(x, y))), M.Both(M.Yes(B.looks_out(b, x, y, s)), {B.find(us, 0n, 4n+x, 4n+y) == Some{B.Spot{a, t}} : Maybe<&2, B.Spot>}))

def corner(+x: Nat, +k: Nat, +h: M.Yes(Nat.is_lt(k, 2n))) -> M.Yes(M.inside(Nat.add(k, x), x, 2n)):
  M.joined(Nat.is_le(x, Nat.add(k, x)), Nat.is_lt(Nat.add(k, x), Nat.add(x, 2n)), A.le_add_l(k, x), (%Equal.sym(Nat, Nat.add(x, 2n), Nat.add(2n, x), A.add_comm(x, 2n)) : M.Yes(Nat.is_lt(Nat.add(k, x), _)); A.add_lt_add_r(k, 2n, x, h)))

# The smelter q and ports out of both ends of one cell don't fit in the box.
def no_ends(q: B.Tile, +tiles: +List<B.Tile>, +i: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +e: C.At(B.shift(tiles), i, q), +ov: M.Yes(C.is_oven_block(B.block_of(q))), +o: M.Yes(B.looks_out(B.bounds(tiles), x, y, s)), +p: M.Yes(B.looks_out(B.bounds(tiles), x, y, B.back(s)))) -> Empty:
  match q:
    case B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}:
      +z = {B.Tile{B.Smelter{}, qx, qy, qr, qi, qt, ql} : B.Tile}
      +ez = {(%is_oven(qb, ov) : C.At(B.shift(tiles), i, B.Tile{_, qx, qy, qr, qi, qt, ql}); e) : C.At(B.shift(tiles), i, z)}
      +x0 = {corner(qx, 0n, {==}) : M.Yes(M.inside(qx, qx, 2n))}
      +y0 = {corner(qy, 0n, {==}) : M.Yes(M.inside(qy, qy, 2n))}
      narrow(B.bounds(tiles), x, y, s, qx, qy, o, p, C.boxed(tiles, i, z, Game.Link{qx, qy}, ez, M.joined(M.inside(qx, qx, 2n), M.inside(qy, qy, 2n), x0, y0)),
        C.boxed(tiles, i, z, Game.Link{1n+qx, qy}, ez, M.joined(M.inside(1n+qx, qx, 2n), M.inside(qy, qy, 2n), corner(qx, 1n, {==}), y0)),
        C.boxed(tiles, i, z, Game.Link{qx, 1n+qy}, ez, M.joined(M.inside(qx, qx, 2n), M.inside(1n+qy, qy, 2n), x0, corner(qy, 1n, {==}))))

# No inlet where the smelter is.
def not_front(+tiles: +List<B.Tile>, +i: Nat, +q: B.Tile, +x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ks: +List<Game.Link>, +s: Game.Rot, +e: C.At(B.shift(tiles), i, q), +o: M.Yes(B.looks_out(B.bounds(tiles), x, y, s)),
  +h: M.Yes(H.on_side(B.touching(belt_tile(x, y, r, set, to, ks), q), r)), +g: {s == r : Game.Rot}) -> Empty:
  out_no(B.bounds(tiles), x, y, r, (%g : M.Yes(B.looks_out(B.bounds(tiles), x, y, _)); o),
    C.boxed(tiles, i, q, C.cell_by(4n+x, 4n+y, r), e, C.front_of(q, r, B.Conveyor{}, 3n+x, 3n+y, r, set, to, ks, {==}, h)))


# ---- A pair of inlets on the conveyor of the smelter breaks every promise ----

def Closed() -> Type:
  @+a:M.Item -> M.Yes(H.raw(a)) -> K.Lists(a)

def pair_of(+x: Nat, +y: Nat, +s1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +u: Nat, +v: Nat, +s2: Game.Rot, +i2: M.Item, +q2: Rate.Rate) -> +List<P.Inlet>:
  P.Inlet{x, y, s1, i1, q1} <> (P.Inlet{u, v, s2, i2, q2} <> Nil{})

def pair_site(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) -> B.Site:
  B.site_of(us, B.leads(ins, us, B.tlen(us)), B.drains(outs, us), grid)

def two_sided(+tiles: +List<B.Tile>, +outs: +List<P.Outlet>, +x: Nat, +y: Nat, +s1: Game.Rot, i1: M.Item, +q1: Rate.Rate, +s2: Game.Rot, i2: M.Item, +q2: Rate.Rate, +o: odd(i1, i2), +r1: M.Yes(H.raw(i1)), +r2: M.Yes(H.raw(i2)),
  +ap: M.Yes(B.apart(C.ground(tiles, pair_of(x, y, s1, i1, q1, x, y, s2, i2, q2), outs))), +g: {s1 == s2 : Game.Rot}) -> Empty:
  match i1 i2:
    case M.Coal{} M.Coal{}:
      A.true_false(o)
    case M.Coal{} M.Sand{}:
      +ps = pair_of(x, y, s1, M.Coal{}, q1, x, y, s2, M.Sand{}, q2)
      PF.two_in(tiles, ps, outs, ap, P.Inlet{x, y, s1, M.Coal{}, q1}, P.Inlet{x, y, s2, M.Sand{}, q2}, Inl{{==}}, Inr{Inl{{==}}}, {==}, {==}, PF.mark(B.shift(tiles), x, y, s2),
        PF.same_mark(B.shift(tiles), x, y, s2, x, y, s1, {==}, {==}, g), PF.same_mark(B.shift(tiles), x, y, s2, x, y, s2, {==}, {==}, {==}))
    case M.Coal{} M.Silicon{}:
      M.clash(r2)
    case M.Sand{} M.Coal{}:
      +ps = pair_of(x, y, s1, M.Sand{}, q1, x, y, s2, M.Coal{}, q2)
      PF.two_in(tiles, ps, outs, ap, P.Inlet{x, y, s2, M.Coal{}, q2}, P.Inlet{x, y, s1, M.Sand{}, q1}, Inr{Inl{{==}}}, Inl{{==}}, {==}, {==}, PF.mark(B.shift(tiles), x, y, s2),
        PF.same_mark(B.shift(tiles), x, y, s2, x, y, s2, {==}, {==}, {==}), PF.same_mark(B.shift(tiles), x, y, s2, x, y, s1, {==}, {==}, g))
    case M.Sand{} M.Sand{}:
      A.true_false(o)
    case M.Sand{} M.Silicon{}:
      M.clash(r2)
    case M.Silicon{} i2:
      M.clash(r1)

# What is known of the two inlets.
def Duo(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +s1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +u: Nat, +v: Nat, +s2: Game.Rot, +i2: M.Item, +q2: Rate.Rate) -> Data:
  M.Both(M.Yes(B.looks_out(B.bounds(tiles), x, y, s1)), M.Both(M.Yes(B.looks_out(B.bounds(tiles), u, v, s2)), M.Both(M.Yes(H.raw(i1)), M.Both(M.Yes(H.raw(i2)), M.Both(odd(i1, i2), M.Both(feed_slow(q1), feed_slow(q2)))))))

def odd_back(i: M.Item, j: M.Item, +o: odd(i, j)) -> odd(j, i):
  match i j:
    case M.Coal{} M.Coal{}:
      o
    case M.Coal{} M.Sand{}:
      {==}
    case M.Coal{} M.Silicon{}:
      {==}
    case M.Sand{} M.Coal{}:
      {==}
    case M.Sand{} M.Sand{}:
      o
    case M.Sand{} M.Silicon{}:
      {==}
    case M.Silicon{} M.Coal{}:
      {==}
    case M.Silicon{} M.Sand{}:
      {==}
    case M.Silicon{} M.Silicon{}:
      o

def by_side(+p: Rate.Rate, +n: Nat, +fault: Bool, +tiles: +List<B.Tile>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ks: +List<Game.Link>, +i: Nat, +q: B.Tile,
  +s1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +s2: Game.Rot, +i2: M.Item, +q2: Rate.Rate, +la: Lane(B.shift(tiles), a, x, y, r, set, to, ks, i, q), +pr: Duo(tiles, x, y, s1, i1, q1, x, y, s2, i2, q2), +sk: Sinks(B.drains(outs, B.shift(tiles))),
  +ap: M.Yes(B.apart(B.places_of(pair_site(B.shift(tiles), pair_of(x, y, s1, i1, q1, x, y, s2, i2, q2), outs, grid)))), li: Closed(), +some: M.Yes(Nat.is_le(1n, Rate.num(p))),
  k: KeepsSite(p, n, fault, pair_site(B.shift(tiles), pair_of(x, y, s1, i1, q1, x, y, s2, i2, q2), outs, grid)), z: Sided(r, s1, s2)) -> Empty:
  (o1, m1) = pr
  (o2, m2) = m1
  (+r1, m3) = m2
  (+r2, m4) = m3
  (+od, m5) = m4
  (+w1, +w2) = m5
  match z:
    case Inl{z}:
      (+e, bs) = z
      +us = B.shift(tiles)
      done_first(p, n, us, a, x, y, r, set, to, ks, s2, i, q, B.drains(outs, us), grid, i1, i2, q1, q2, fault, r1, od, w1, w2, la, bs, sk,
        (%e : M.Yes(B.apart(B.places_of(pair_site(us, pair_of(x, y, _, i1, q1, x, y, s2, i2, q2), outs, grid)))); ap), li(i1, r1), some,
        (%e : KeepsSite(p, n, fault, pair_site(us, pair_of(x, y, _, i1, q1, x, y, s2, i2, q2), outs, grid)); k))
    case Inr{z}:
      (+e, bs) = z
      +us = B.shift(tiles)
      done_second(p, n, us, a, x, y, r, set, to, ks, s1, i, q, B.drains(outs, us), grid, i2, i1, q2, q1, fault, r2, od, w2, w1, la, bs, sk,
        (%e : M.Yes(B.apart(B.places_of(pair_site(us, pair_of(x, y, s1, i1, q1, x, y, _, i2, q2), outs, grid)))); ap), li(i2, r2), some,
        (%e : KeepsSite(p, n, fault, pair_site(us, pair_of(x, y, s1, i1, q1, x, y, _, i2, q2), outs, grid)); k))

def settle(+p: Rate.Rate, +n: Nat, +fault: Bool, +tiles: +List<B.Tile>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ks: +List<Game.Link>, +i: Nat, +q: B.Tile,
  +s1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +s2: Game.Rot, +i2: M.Item, +q2: Rate.Rate, +la: Lane(B.shift(tiles), a, x, y, r, set, to, ks, i, q), +pr: Duo(tiles, x, y, s1, i1, q1, x, y, s2, i2, q2), +sk: Sinks(B.drains(outs, B.shift(tiles))),
  +ap: M.Yes(B.apart(B.places_of(pair_site(B.shift(tiles), pair_of(x, y, s1, i1, q1, x, y, s2, i2, q2), outs, grid)))), li: Closed(), +some: M.Yes(Nat.is_le(1n, Rate.num(p))),
  k: KeepsSite(p, n, fault, pair_site(B.shift(tiles), pair_of(x, y, s1, i1, q1, x, y, s2, i2, q2), outs, grid))) -> Empty:
  (ch, l1) = la
  (ea, l2) = l1
  (+eq, l3) = l2
  (+ov, l4) = l3
  (+hs, fd) = l4
  (+o1, m1) = pr
  (+o2, m2) = m1
  (+r1, m3) = m2
  (+r2, m4) = m3
  (+od, m5) = m4
  by_side(p, n, fault, tiles, outs, grid, a, x, y, r, set, to, ks, i, q, s1, i1, q1, s2, i2, q2, la, pr, sk, ap, li, some, k,
    sided(r, s1, s2, no_rot(P.same_rot(s1, r), s1, r, {==}, +g => not_front(tiles, i, q, x, y, r, set, to, ks, s1, eq, o1, hs, g)),
      no_rot(P.same_rot(s2, r), s2, r, {==}, +g => not_front(tiles, i, q, x, y, r, set, to, ks, s2, eq, o2, hs, g)),
      no_rot(P.same_rot(s1, s2), s1, s2, {==}, +g => two_sided(tiles, outs, x, y, s1, i1, q1, s2, i2, q2, od, r1, r2, ap, g)),
      no_rot(P.same_rot(s1, B.back(s2)), s1, B.back(s2), {==}, +g => no_ends(q, tiles, i, x, y, s2, eq, ov, o2, (%g : M.Yes(B.looks_out(B.bounds(tiles), x, y, _)); o1)))))

# ---- Both ports are on that conveyor ----

def four_less(a: Nat) -> Nat:
  match a:
    case 4n+b:
      b
    case o:
      0n

def way_to(t: B.Tile) -> Maybe<&2, Game.Link>:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      to

def way_links(t: B.Tile) -> +List<Game.Link>:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      ls

def cover_x(+t: B.Tile, +x: Nat, +y: Nat, +e: M.Yes(is_conveyor(B.block_of(t))), +h: M.Yes(C.over_link(t, C.port_cell(x, y)))) -> {t == belt_tile(x, y, B.rot_of(t), B.set_of(t), way_to(t), way_links(t)) : B.Tile}:
  match t:
    case B.Tile{+b, +tx, +ty, +r, +set, +to, +ls}:
      +hh = {(%is_conv(b, e) : M.Yes(M.inside(4n+x, tx, B.size(_)) && M.inside(4n+y, ty, B.size(_))); h) : M.Yes(M.inside(4n+x, tx, 1n) && M.inside(4n+y, ty, 1n))}
      %is_conv(b, e) : {B.Tile{b, tx, ty, r, set, to, ls} == B.Tile{_, 4n+x, 4n+y, r, set, to, ls} : B.Tile}
      %inside_one(4n+x, tx, M.left(M.inside(4n+x, tx, 1n), M.inside(4n+y, ty, 1n), hh)) : {B.Tile{b, tx, ty, r, set, to, ls} == B.Tile{b, _, 4n+y, r, set, to, ls} : B.Tile}
      %inside_one(4n+y, ty, M.right(M.inside(4n+x, tx, 1n), M.inside(4n+y, ty, 1n), hh)) : {B.Tile{b, tx, ty, r, set, to, ls} == B.Tile{b, tx, _, r, set, to, ls} : B.Tile}
      {==}

def tile_x(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      four_less(x)

def tile_y(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      four_less(y)

def settle_go(+p: Rate.Rate, +n: Nat, +fault: Bool, +tiles: +List<B.Tile>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Nat, +t: B.Tile, +i: Nat, +q: B.Tile,
  +x: Nat, +y: Nat, +s1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +u: Nat, +v: Nat, +s2: Game.Rot, +i2: M.Item, +q2: Rate.Rate, +ch: M.Yes(all_cheap(B.shift(tiles))), +ea: C.At(B.shift(tiles), a, t), +cv: M.Yes(is_conveyor(B.block_of(t))), +eq: C.At(B.shift(tiles), i, q), +ov: M.Yes(C.is_oven_block(B.block_of(q))),
  +hs: M.Yes(H.on_side(B.touching(t, q), B.rot_of(t))), +c1: On(B.shift(tiles), B.bounds(tiles), a, t, x, y, s1), +c2: On(B.shift(tiles), B.bounds(tiles), a, t, u, v, s2), +pr: Duo(tiles, x, y, s1, i1, q1, u, v, s2, i2, q2), +sk: Sinks(B.drains(outs, B.shift(tiles))),
  +ap: M.Yes(B.apart(B.places_of(pair_site(B.shift(tiles), pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs, grid)))), li: Closed(), +some: M.Yes(Nat.is_le(1n, Rate.num(p))),
  k: KeepsSite(p, n, fault, pair_site(B.shift(tiles), pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs, grid))) -> Empty:
  (+v1, d1) = c1
  (l1, +f1) = d1
  (+v2, d2) = c2
  +us = B.shift(tiles)
  +r = B.rot_of(t)
  +set = B.set_of(t)
  +to = way_to(t)
  +ks = way_links(t)
  +e1 = {cover_x(t, x, y, cv, v1) : {t == belt_tile(x, y, r, set, to, ks) : B.Tile}}
  +e2 = {cover_x(t, u, v, cv, v2) : {t == belt_tile(u, v, r, set, to, ks) : B.Tile}}
  +eb = {Equal.trans(B.Tile, belt_tile(u, v, r, set, to, ks), t, belt_tile(x, y, r, set, to, ks), Equal.sym(B.Tile, t, belt_tile(u, v, r, set, to, ks), e2), e1) : {belt_tile(u, v, r, set, to, ks) == belt_tile(x, y, r, set, to, ks) : B.Tile}}
  +ex = {Equal.cong(B.Tile, Nat, tile_x, belt_tile(u, v, r, set, to, ks), belt_tile(x, y, r, set, to, ks), eb) : {u == x : Nat}}
  +ey = {Equal.cong(B.Tile, Nat, tile_y, belt_tile(u, v, r, set, to, ks), belt_tile(x, y, r, set, to, ks), eb) : {v == y : Nat}}
  settle(p, n, fault, tiles, outs, grid, a, x, y, r, set, to, ks, i, q, s1, i1, q1, s2, i2, q2,
    (ch, ((%e1 : C.At(us, a, _); ea), (eq, (ov, ((%e1 : M.Yes(H.on_side(B.touching(_, q), r)); hs), (%e1 : {B.find(us, 0n, 4n+x, 4n+y) == Some{B.Spot{a, _}} : Maybe<&2, B.Spot>}; f1)))))),
    (%ex : Duo(tiles, x, y, s1, i1, q1, _, y, s2, i2, q2); %ey : Duo(tiles, x, y, s1, i1, q1, u, _, s2, i2, q2); pr), sk,
    (%ex : M.Yes(B.apart(B.places_of(pair_site(us, pair_of(x, y, s1, i1, q1, _, y, s2, i2, q2), outs, grid)))); %ey : M.Yes(B.apart(B.places_of(pair_site(us, pair_of(x, y, s1, i1, q1, u, _, s2, i2, q2), outs, grid)))); ap), li, some,
    (%ex : KeepsSite(p, n, fault, pair_site(us, pair_of(x, y, s1, i1, q1, _, y, s2, i2, q2), outs, grid)); %ey : KeepsSite(p, n, fault, pair_site(us, pair_of(x, y, s1, i1, q1, u, _, s2, i2, q2), outs, grid)); k))


# ---- What the law says of an inlet ----

def input_raw(i: M.Item, +h: M.Yes(B.is_input(i))) -> M.Yes(H.raw(i)):
  match i:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      h

def raw_from(-A: Data, -B: Data, p: M.Both(A, B)) -> A:
  (a, b) = p
  a

def slow_from(-A: Data, -B: Data, p: M.Both(A, B)) -> B:
  (a, b) = p
  b

def port_known(m: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +s: Game.Rot, +i: M.Item, +q: Rate.Rate, +c: M.Yes(spot_cheap(m)), +h: M.Yes(B.inlet_at(m, b, x, y, s, i, q))) -> M.Both(M.Yes(H.raw(i)), feed_slow(q)):
  match m:
    case None{}:
      Empty.absurd(M.Both(M.Yes(H.raw(i)), feed_slow(q)), M.clash(h))
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, rot, set, to, ls}}}:
      +o = B.looks_out(b, x, y, s)
      +r = Rate.is_le(q, B.carries(blk))
      +cv = {port_belt(blk, c, M.left(B.is_port(blk), o && (B.is_input(i) && r), h)) : M.Yes(is_conveyor(blk))}
      +h2 = {M.right(o, B.is_input(i) && r, M.right(B.is_port(blk), o && (B.is_input(i) && r), h)) : M.Yes(B.is_input(i) && r)}
      (input_raw(i, M.left(B.is_input(i), r, h2)), slow_enough(q, (%is_conv(blk, cv) : M.Yes(Rate.is_le(q, B.carries(_))); M.right(B.is_input(i), r, h2))))

def raw_count(i: M.Item, +c: Nat, +s: Nat, +h: M.Yes(H.raw(i))) -> {Nat.add(Nat.add(M.ones(M.same_item(i, M.Coal{})), c), Nat.add(M.ones(M.same_item(i, M.Sand{})), s)) == 1n+Nat.add(c, s) : Nat}:
  match i:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      Equal.trans(Nat, Nat.add(c, 1n+s), Nat.add(1n+s, c), 1n+Nat.add(c, s), A.add_comm(c, 1n+s), Equal.cong(Nat, Nat, z => 1n+z, Nat.add(s, c), Nat.add(c, s), A.add_comm(s, c)))
    case M.Silicon{}:
      Empty.absurd({Nat.add(c, s) == 1n+Nat.add(c, s) : Nat}, M.clash(h))

# Every inlet is for coal or for sand.
def ins_count(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +b: B.Bounds, +c: M.Yes(all_cheap(tiles)), +ok: M.Yes(B.inlets_ok(ins, tiles, b))) ->
    {Nat.add(B.inlets_of(ins, M.Coal{}), B.inlets_of(ins, M.Sand{})) == List.length(&2, P.Inlet, ins) : Nat}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +s, +i, +q}, +r}:
      +m = B.find(tiles, 0n, x, y)
      +cc = B.inlets_of(r, M.Coal{})
      +cs = B.inlets_of(r, M.Sand{})
      Equal.trans(Nat, Nat.add(Nat.add(M.ones(M.same_item(i, M.Coal{})), cc), Nat.add(M.ones(M.same_item(i, M.Sand{})), cs)), 1n+Nat.add(cc, cs), 1n+List.length(&2, P.Inlet, r),
        raw_count(i, cc, cs, raw_from(M.Yes(H.raw(i)), feed_slow(q), port_known(m, b, x, y, s, i, q, found_cheap(tiles, 0n, x, y, c), M.left(B.inlet_at(m, b, x, y, s, i, q), B.inlets_ok(r, tiles, b), ok)))),
        Equal.cong(Nat, Nat, z => 1n+z, Nat.add(cc, cs), List.length(&2, P.Inlet, r), ins_count(r, tiles, b, c, M.right(B.inlet_at(m, b, x, y, s, i, q), B.inlets_ok(r, tiles, b), ok))))

def two_long(+ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +b: B.Bounds, +c: M.Yes(all_cheap(tiles)), +ok: M.Yes(B.inlets_ok(ins, tiles, b)), +cc: {B.inlets_of(ins, M.Coal{}) == 1n : Nat}, +cs: {B.inlets_of(ins, M.Sand{}) == 1n : Nat}) -> {List.length(&2, P.Inlet, ins) == 2n : Nat}:
  %ins_count(ins, tiles, b, c, ok) : {_ == 2n : Nat}
  %Equal.sym(Nat, B.inlets_of(ins, M.Coal{}), 1n, cc) : {Nat.add(_, B.inlets_of(ins, M.Sand{})) == 2n : Nat}
  %Equal.sym(Nat, B.inlets_of(ins, M.Sand{}), 1n, cs) : {Nat.add(1n, _) == 2n : Nat}
  {==}

# ---- An inlet that hands to block a ----

def at_index(+m: Maybe<&2, B.Spot>, +k: Nat, +t: B.Tile, +ts: +List<B.Tile>, +d: Game.Rot, +item: M.Item, +a: Nat, +e: {m == Some{B.Spot{k, t}} : Maybe<&2, B.Spot>}, +h: M.Yes(C.in_here(m, ts, d, item, a))) -> {k == a : Nat}:
  +z = C.is_span(B.block_of(t)) || C.takes(t, ts, d, True{}, item)
  A.eq_of_is_eq(k, a, M.left(Nat.is_eq(k, a), z, (%e : M.Yes(C.in_here(_, ts, d, item, a)); h)))

def on_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot, +item: M.Item, +a: Nat, +t: B.Tile, +ea: C.At(B.shift(tiles), a, t),
  +h: M.Yes(C.in_here(B.find(C.ground(tiles, ins, outs), 0n, 4n+x, 4n+y), C.ground(tiles, ins, outs), B.back(s), item, a)), st: C.Stand(tiles, ins, outs, x, y, s)) -> On(B.shift(tiles), B.bounds(tiles), a, t, x, y, s):
  (+k, h1) = st
  (+u, h2) = h1
  (+eu, h3) = h2
  (eg, h4) = h3
  (+cv, h5) = h4
  (lt, h6) = h5
  (+lo, h7) = h6
  (+fu, fg) = h7
  +us = B.shift(tiles)
  +ka = {at_index(B.find(C.ground(tiles, ins, outs), 0n, 4n+x, 4n+y), k, u, C.ground(tiles, ins, outs), B.back(s), item, a, fg, h) : {k == a : Nat}}
  +ut = {C.at_same(us, a, u, t, (%ka : C.At(us, _, u); eu), ea) : {u == t : B.Tile}}
  ((%ut : M.Yes(C.over_link(_, C.port_cell(x, y))); cv), (lo, (%ut : {B.find(us, 0n, 4n+x, 4n+y) == Some{B.Spot{a, _}} : Maybe<&2, B.Spot>}; %ka : {B.find(us, 0n, 4n+x, 4n+y) == Some{B.Spot{_, u}} : Maybe<&2, B.Spot>}; fu)))

# ---- The way out ----

def way_out(s: Game.Rot, +x: Nat, +y: Nat, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +at: Nat) -> Way:
  match s:
    case Game.East{}:
      Way{3n+x, 3n+y, Game.East{}, set, to, ls, at, 5n+x, 4n+y, Game.East{}}
    case Game.North{}:
      Way{3n+x, 3n+y, Game.North{}, set, to, ls, at, 4n+x, 5n+y, Game.North{}}
    case Game.West{}:
      Way{3n+x, 3n+y, Game.West{}, set, to, ls, at, 3n+x, 4n+y, Game.West{}}
    case Game.South{}:
      Way{3n+x, 3n+y, Game.South{}, set, to, ls, at, 4n+x, 3n+y, Game.South{}}

def sink_at(+x: Nat, +y: Nat, +s: Game.Rot) -> B.Tile:
  B.outside(B.Void{}, B.ahead(4n+x, 4n+y, s, 1n), s, None{})

def inside_self(+u: Nat) -> M.Yes(M.inside(u, u, 1n)):
  M.joined(Nat.is_le(u, u), Nat.is_lt(u, Nat.add(u, 1n)), A.le_refl(u), (%A.add_comm(1n, u) : M.Yes(Nat.is_lt(u, _)); A.lt_succ(u)))

def exit_of(s: Game.Rot, +us: +List<B.Tile>, +w: +List<B.Tile>, +o: Nat, +x: Nat, +y: Nat, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +at: Nat, +eo: C.At(us, o, belt_tile(x, y, s, set, to, ls)), +ev: C.At(List.append(&2, B.Tile, us, w), at, sink_at(x, y, s))) ->
    Exit(us, w, o, way_out(s, x, y, set, to, ls, at)):
  match s:
    case Game.East{}:
      (eo, (ev, M.joined(M.inside(5n+x, 5n+x, 1n), M.inside(4n+y, 4n+y, 1n), inside_self(5n+x), inside_self(4n+y))))
    case Game.North{}:
      (eo, (ev, M.joined(M.inside(4n+x, 4n+x, 1n), M.inside(5n+y, 5n+y, 1n), inside_self(4n+x), inside_self(5n+y))))
    case Game.West{}:
      (eo, (ev, M.joined(M.inside(3n+x, 3n+x, 1n), M.inside(4n+y, 4n+y, 1n), inside_self(3n+x), inside_self(4n+y))))
    case Game.South{}:
      (eo, (ev, M.joined(M.inside(4n+x, 4n+x, 1n), M.inside(3n+y, 3n+y, 1n), inside_self(4n+x), inside_self(3n+y))))

def first_sink(b: Bool, x: B.Drains, +u: Nat, +v: Nat, +s: Game.Rot, +h: M.Yes(b)) -> C.At(B.voids_of(B.drain(b, u, v, s, x)), 0n, B.outside(B.Void{}, B.ahead(u, v, s, 1n), s, None{})):
  match b x:
    case True{} B.Drains{es, vs}:
      {==}
    case False{} x:
      Empty.absurd(C.At(B.voids_of(B.drain(False{}, u, v, s, x)), 0n, B.outside(B.Void{}, B.ahead(u, v, s, 1n), s, None{})), M.clash(h))

def rim(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> +List<B.Tile>:
  List.append(&2, B.Tile, C.extras(tiles, ins), List.append(&2, B.Tile, C.drawn_out(tiles, outs), List.append(&2, B.Tile, B.backs(C.back_leads(tiles, ins)), C.sinks(tiles, outs))))

def sink_index(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Nat:
  Nat.add(B.tlen(B.shift(tiles)), Nat.add(B.tlen(C.extras(tiles, ins)), Nat.add(B.tlen(C.drawn_out(tiles, outs)), Nat.add(B.tlen(B.backs(C.back_leads(tiles, ins))), 0n))))

def sink_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +v: B.Tile, +e: C.At(C.sinks(tiles, outs), 0n, v)) -> C.At(List.append(&2, B.Tile, B.shift(tiles), rim(tiles, ins, outs)), sink_index(tiles, ins, outs), v):
  +ex = C.extras(tiles, ins)
  +de = C.drawn_out(tiles, outs)
  +bk = B.backs(C.back_leads(tiles, ins))
  +vs = C.sinks(tiles, outs)
  +k1 = Nat.add(B.tlen(bk), 0n)
  +k2 = Nat.add(B.tlen(de), k1)
  C.at_right(B.shift(tiles), rim(tiles, ins, outs), Nat.add(B.tlen(ex), k2), v,
    C.at_right(ex, List.append(&2, B.Tile, de, List.append(&2, B.Tile, bk, vs)), k2, v, C.at_right(de, List.append(&2, B.Tile, bk, vs), k1, v, C.at_right(bk, vs, 0n, v, e))))

def WayOut(+us: +List<B.Tile>, +w: +List<B.Tile>) -> Type:
  &o:Nat -> (&z:Way -> (Exit(us, w, o, z) & M.Yes(True{})))

def points_out(+t: B.Tile, +k: Nat, +s: Game.Rot, +h: M.Yes(B.faces_out(Some{B.Spot{k, t}}, s))) -> {B.rot_of(t) == s : Game.Rot}:
  match t:
    case B.Tile{+b, x, y, +r, set, to, ls}:
      C.rot_true(r, s, M.right(B.is_belt(b), P.same_rot(r, s), h))

def belt_cheap(b: B.Block, +c: M.Yes(cheap(b)), +h: M.Yes(B.is_belt(b))) -> M.Yes(is_conveyor(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Yes(is_conveyor(B.Smelter{})), M.clash(h))
    case B.Node{}:
      Empty.absurd(M.Yes(is_conveyor(B.Node{})), M.clash(h))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      Empty.absurd(M.Yes(is_conveyor(B.Titanium{})), M.clash(c))
    case B.Armored{}:
      Empty.absurd(M.Yes(is_conveyor(B.Armored{})), M.clash(c))
    case B.Plastanium{}:
      Empty.absurd(M.Yes(is_conveyor(B.Plastanium{})), M.clash(c))
    case B.Junction{}:
      Empty.absurd(M.Yes(is_conveyor(B.Junction{})), M.clash(c))
    case B.Bridge{}:
      Empty.absurd(M.Yes(is_conveyor(B.Bridge{})), M.clash(c))
    case B.Phase{}:
      Empty.absurd(M.Yes(is_conveyor(B.Phase{})), M.clash(c))
    case B.Sorter{}:
      Empty.absurd(M.Yes(is_conveyor(B.Sorter{})), M.clash(c))
    case B.Inverted{}:
      Empty.absurd(M.Yes(is_conveyor(B.Inverted{})), M.clash(c))
    case B.Router{}:
      Empty.absurd(M.Yes(is_conveyor(B.Router{})), M.clash(c))
    case B.Distributor{}:
      Empty.absurd(M.Yes(is_conveyor(B.Distributor{})), M.clash(c))
    case B.Overflow{}:
      Empty.absurd(M.Yes(is_conveyor(B.Overflow{})), M.clash(c))
    case B.Underflow{}:
      Empty.absurd(M.Yes(is_conveyor(B.Underflow{})), M.clash(c))
    case B.Unloader{}:
      Empty.absurd(M.Yes(is_conveyor(B.Unloader{})), M.clash(c))
    case B.Driver{}:
      Empty.absurd(M.Yes(is_conveyor(B.Driver{})), M.clash(c))
    case B.Void{}:
      Empty.absurd(M.Yes(is_conveyor(B.Void{})), M.clash(c))

def belt_of_port(t: B.Tile, +k: Nat, +s: Game.Rot, +c: M.Yes(cheap(B.block_of(t))), +h: M.Yes(B.faces_out(Some{B.Spot{k, t}}, s))) -> M.Yes(is_conveyor(B.block_of(t))):
  match t:
    case B.Tile{+b, x, y, +r, set, to, ls}:
      belt_cheap(b, c, M.left(B.is_belt(b), P.same_rot(r, s), h))

def way_from(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +x: Nat, +y: Nat, +s: Game.Rot, +more: +List<P.Outlet>, +ch: M.Yes(all_cheap(tiles)), +ok: M.Yes(B.outlets_ok(P.Outlet{x, y, s} <> more, tiles, B.bounds(tiles))),
  st: C.Stand(tiles, ins, P.Outlet{x, y, s} <> more, x, y, s)) -> WayOut(B.shift(tiles), rim(tiles, ins, P.Outlet{x, y, s} <> more)):
  (+o, h1) = st
  (+t, h2) = h1
  (+eo, h3) = h2
  (eg, h4) = h3
  (+cv, h5) = h4
  (lt, h6) = h5
  (lo, h7) = h6
  (+fu, fg) = h7
  +us = B.shift(tiles)
  +outs = {P.Outlet{x, y, s} <> more : +List<P.Outlet>}
  +m = B.find(tiles, 0n, x, y)
  +f = {(%Equal.sym(Maybe<&2, B.Spot>, B.find(us, 0n, 4n+x, 4n+y), spot_up(m), find_up(tiles, 0n, x, y)) : M.Yes(B.faces_out(_, s));
    out_belt(m, B.bounds(tiles), x, y, s, found_cheap(tiles, 0n, x, y, ch), M.left(B.outlet_at(m, B.bounds(tiles), x, y, s), B.outlets_ok(more, tiles, B.bounds(tiles)), ok))) : M.Yes(B.faces_out(B.find(us, 0n, 4n+x, 4n+y), s))}
  +ft = {(%fu : M.Yes(B.faces_out(_, s)); f) : M.Yes(B.faces_out(Some{B.Spot{o, t}}, s))}
  +bc = {belt_of_port(t, o, s, cheap_at(us, o, t, cheap_up(tiles, ch), eo), ft) : M.Yes(is_conveyor(B.block_of(t)))}
  +at = {sink_index(tiles, ins, outs) : Nat}
  +e1 = {cover_x(t, x, y, bc, cv) : {t == belt_tile(x, y, B.rot_of(t), B.set_of(t), way_to(t), way_links(t)) : B.Tile}}
  (o, (way_out(s, x, y, B.set_of(t), way_to(t), way_links(t), at),
    (exit_of(s, us, rim(tiles, ins, outs), o, x, y, B.set_of(t), way_to(t), way_links(t), at,
      (%points_out(t, o, s, ft) : C.At(us, o, belt_tile(x, y, _, B.set_of(t), way_to(t), way_links(t))); %e1 : C.At(us, o, _); eo),
      sink_in(tiles, ins, outs, sink_at(x, y, s), first_sink(B.faces_out(B.find(us, 0n, 4n+x, 4n+y), s), B.drains(more, us), 4n+x, 4n+y, s, f))), {==})))

def way_there(outs: +List<P.Outlet>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +ch: M.Yes(all_cheap(tiles)), +w: C.World(tiles, ins, outs), +so: M.Yes(B.some_outlet(outs))) -> WayOut(B.shift(tiles), rim(tiles, ins, outs)):
  match outs:
    case Nil{}:
      Empty.absurd(WayOut(B.shift(tiles), rim(tiles, ins, Nil{})), M.clash(so))
    case Con{P.Outlet{+x, +y, +s}, +r}:
      +os = {P.Outlet{x, y, s} <> r : +List<P.Outlet>}
      way_from(tiles, ins, x, y, s, r, ch, C.world_outs(tiles, ins, os, w), C.stand_out(tiles, ins, os, w, 0n, P.Outlet{x, y, s}, {==}))


# ---- One conveyor for coal and for sand ----

def SameLane(+us: +List<B.Tile>, +w: +List<B.Tile>, +ins: +List<P.Inlet>, +i: Nat) -> Type:
  &a:Nat -> (&t:B.Tile -> (C.At(us, a, t) & (M.Yes(is_conveyor(B.block_of(t))) & (Hands(List.append(&2, B.Tile, us, w), M.Coal{}, a, i) &
    (M.Yes(C.in_block_at(ins, List.append(&2, B.Tile, us, w), M.Coal{}, a)) & M.Yes(C.in_block_at(ins, List.append(&2, B.Tile, us, w), M.Sand{}, a)))))))

def same_go(b: Bool, +us: +List<B.Tile>, +w: +List<B.Tile>, +ins: +List<P.Inlet>, +i: Nat, +o: Nat, +z: Way, +rm: Room(us, w), +ex: Exit(us, w, o, z), +a: Nat, +t: B.Tile, +c: Nat, +u: B.Tile, +e: {Nat.is_eq(a, c) == b : Bool},
  +et: C.At(us, a, t), +ct: M.Yes(is_conveyor(B.block_of(t))), +ao: M.No(Nat.is_eq(a, o)), +h: Hands(List.append(&2, B.Tile, us, w), M.Coal{}, a, i), +ia: M.Yes(C.in_block_at(ins, List.append(&2, B.Tile, us, w), M.Coal{}, a)),
  +eu: C.At(us, c, u), +cu: M.Yes(is_conveyor(B.block_of(u))), +co: M.No(Nat.is_eq(c, o)), +ic: M.Yes(C.in_block_at(ins, List.append(&2, B.Tile, us, w), M.Sand{}, c))) -> SameLane(us, w, ins, i):
  match b:
    case True{}:
      (a, (t, (et, (ct, (h, (ia, (%Equal.sym(Nat, a, c, A.eq_of_is_eq(a, c, e)) : M.Yes(C.in_block_at(ins, List.append(&2, B.Tile, us, w), M.Sand{}, _)); ic)))))))
    case False{}:
      Empty.absurd(SameLane(us, w, ins, i), no_third(us, w, o, z, rm, ex, a, c, t, u, e, ao, co, et, ct, eu, cu))

def same_lane(+us: +List<B.Tile>, +w: +List<B.Tile>, +ins: +List<P.Inlet>, +i: Nat, +o: Nat, +z: Way, +rm: Room(us, w), +ex: Exit(us, w, o, z), x: Brings(us, w, ins, o, M.Coal{}, i), y: Brings(us, w, ins, o, M.Sand{}, i)) -> SameLane(us, w, ins, i):
  (+a, x1) = x
  (+t, x2) = x1
  (+et, x3) = x2
  (+ct, x4) = x3
  (+ao, x5) = x4
  (+h, ia) = x5
  (+c, y1) = y
  (+u, y2) = y1
  (+eu, y3) = y2
  (+cu, y4) = y3
  (+co, y5) = y4
  (g, ic) = y5
  same_go(Nat.is_eq(a, c), us, w, ins, i, o, z, rm, ex, a, t, c, u, {==}, et, ct, ao, h, ia, eu, cu, co, ic)

def head_at(+ks: +List<Nat>, +i: Nat, +us: +List<B.Tile>, +w: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +h: M.Yes(C.heads(ks, i) && X.good2(ks, False{}, ins, outs, List.append(&2, B.Tile, us, w), B.tlen(us), item)), -Z: Type,
  go: @+r:+List<Nat> -> Good(us, w, ins, outs, item, i <> r) -> Z) -> Z:
  match ks:
    case Nil{}:
      Empty.absurd(Z, M.clash(h))
    case Con{+j, +r}:
      +g = X.good2(j <> r, False{}, ins, outs, List.append(&2, B.Tile, us, w), B.tlen(us), item)
      go(r)((%A.eq_of_is_eq(j, i, M.left(Nat.is_eq(j, i), g, h)) : Good(us, w, ins, outs, item, _ <> r); M.right(Nat.is_eq(j, i), g, h)))

def ListOf(+us: +List<B.Tile>, +w: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +i: Nat) -> Type:
  &ks:+List<Nat> -> M.Yes(C.heads(ks, i) && X.good2(ks, False{}, ins, outs, List.append(&2, B.Tile, us, w), B.tlen(us), item))

def bring_list(+us: +List<B.Tile>, +w: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +o: Nat, +z: Way, +rm: Room(us, w), +ex: Exit(us, w, o, z), +cr: M.No(C.crossed_in(ins, List.append(&2, B.Tile, us, w))),
  +item: M.Item, +ir: M.Yes(H.raw(item)), +i: Nat, +si: B.Tile, +es: C.At(us, i, si), +os: M.Yes(C.is_oven_block(B.block_of(si))), l: ListOf(us, w, ins, outs, item, i)) -> Brings(us, w, ins, o, item, i):
  (+ks, h) = l
  head_at(ks, i, us, w, ins, outs, item, h, Brings(us, w, ins, o, item, i), +r => g => brings(r, us, w, ins, outs, o, z, rm, ex, cr, item, ir, i, si, es, os, g))

# ---- From the ports to the pair ----

def fst_or(a: Bool, +h: M.Yes(a || False{})) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def duo_of(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +s1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +u: Nat, +v: Nat, +s2: Game.Rot, +i2: M.Item, +q2: Rate.Rate, +ct: M.Yes(all_cheap(tiles)),
  +ok: M.Yes(B.inlets_ok(pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), tiles, B.bounds(tiles))), +l1: M.Yes(B.looks_out(B.bounds(tiles), x, y, s1)), +l2: M.Yes(B.looks_out(B.bounds(tiles), u, v, s2)), +od: odd(i1, i2)) -> Duo(tiles, x, y, s1, i1, q1, u, v, s2, i2, q2):
  +b = B.bounds(tiles)
  +m1 = B.find(tiles, 0n, x, y)
  +m2 = B.find(tiles, 0n, u, v)
  +a1 = B.inlet_at(m1, b, x, y, s1, i1, q1)
  +a2 = B.inlet_at(m2, b, u, v, s2, i2, q2)
  +k1 = {port_known(m1, b, x, y, s1, i1, q1, found_cheap(tiles, 0n, x, y, ct), M.left(a1, a2 && True{}, ok)) : M.Both(M.Yes(H.raw(i1)), feed_slow(q1))}
  +k2 = {port_known(m2, b, u, v, s2, i2, q2, found_cheap(tiles, 0n, u, v, ct), M.left(a2, True{}, M.right(a1, a2 && True{}, ok))) : M.Both(M.Yes(H.raw(i2)), feed_slow(q2))}
  (l1, (l2, (raw_from(M.Yes(H.raw(i1)), feed_slow(q1), k1), (raw_from(M.Yes(H.raw(i2)), feed_slow(q2), k2), (od, (slow_from(M.Yes(H.raw(i1)), feed_slow(q1), k1), slow_from(M.Yes(H.raw(i2)), feed_slow(q2), k2)))))))

def look_of(+us: +List<B.Tile>, +b: B.Bounds, +a: Nat, +t: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot, c: On(us, b, a, t, x, y, s)) -> M.Yes(B.looks_out(b, x, y, s)):
  (v, d) = c
  (l, f) = d
  l

def ports_pair(+p: Rate.Rate, +n: Nat, +fault: Bool, +tiles: +List<B.Tile>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Nat, +t: B.Tile, +i: Nat, +q: B.Tile,
  +x: Nat, +y: Nat, +s1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +u: Nat, +v: Nat, +s2: Game.Rot, +i2: M.Item, +q2: Rate.Rate, +od: odd(i1, i2), +ct: M.Yes(all_cheap(tiles)), +ea: C.At(B.shift(tiles), a, t), +cv: M.Yes(is_conveyor(B.block_of(t))), +eq: C.At(B.shift(tiles), i, q), +ov: M.Yes(C.is_oven_block(B.block_of(q))),
  +hs: M.Yes(H.on_side(B.touching(t, q), B.rot_of(t))), +w: C.World(tiles, pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs), +sk: Sinks(B.drains(outs, B.shift(tiles))),
  +h1: M.Yes(C.in_here(B.find(C.ground(tiles, pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs), 0n, 4n+x, 4n+y), C.ground(tiles, pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs), B.back(s1), i1, a)),
  +h2: M.Yes(C.in_here(B.find(C.ground(tiles, pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs), 0n, 4n+u, 4n+v), C.ground(tiles, pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs), B.back(s2), i2, a)),
  li: Closed(), +some: M.Yes(Nat.is_le(1n, Rate.num(p))), k: KeepsSite(p, n, fault, pair_site(B.shift(tiles), pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs, grid))) -> Empty:
  +ins = {pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2) : +List<P.Inlet>}
  +us = B.shift(tiles)
  +b = B.bounds(tiles)
  +c1 = {on_of(tiles, ins, outs, x, y, s1, i1, a, t, ea, h1, C.stand_in(tiles, ins, outs, w, 0n, P.Inlet{x, y, s1, i1, q1}, {==})) : On(us, b, a, t, x, y, s1)}
  +c2 = {on_of(tiles, ins, outs, u, v, s2, i2, a, t, ea, h2, C.stand_in(tiles, ins, outs, w, 1n, P.Inlet{u, v, s2, i2, q2}, {==})) : On(us, b, a, t, u, v, s2)}
  settle_go(p, n, fault, tiles, outs, grid, a, t, i, q, x, y, s1, i1, q1, u, v, s2, i2, q2, cheap_up(tiles, ct), ea, cv, eq, ov, hs, c1, c2,
    duo_of(tiles, x, y, s1, i1, q1, u, v, s2, i2, q2, ct, C.world_ins(tiles, ins, outs, w), look_of(us, b, a, t, x, y, s1, c1), look_of(us, b, a, t, u, v, s2, c2), od), sk,
    C.world_apart(tiles, ins, outs, w), li, some, k)

def by_items(+p: Rate.Rate, +n: Nat, +fault: Bool, +tiles: +List<B.Tile>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Nat, +t: B.Tile, +i: Nat, +q: B.Tile,
  +x: Nat, +y: Nat, +s1: Game.Rot, i1: M.Item, +q1: Rate.Rate, +u: Nat, +v: Nat, +s2: Game.Rot, i2: M.Item, +q2: Rate.Rate, +ct: M.Yes(all_cheap(tiles)), +ea: C.At(B.shift(tiles), a, t), +cv: M.Yes(is_conveyor(B.block_of(t))), +eq: C.At(B.shift(tiles), i, q), +ov: M.Yes(C.is_oven_block(B.block_of(q))),
  +hs: M.Yes(H.on_side(B.touching(t, q), B.rot_of(t))), +w: C.World(tiles, pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs), +sk: Sinks(B.drains(outs, B.shift(tiles))),
  +hc: M.Yes(C.in_block_at(pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), C.ground(tiles, pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs), M.Coal{}, a)),
  +hd: M.Yes(C.in_block_at(pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), C.ground(tiles, pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs), M.Sand{}, a)),
  li: Closed(), +some: M.Yes(Nat.is_le(1n, Rate.num(p))), k: KeepsSite(p, n, fault, pair_site(B.shift(tiles), pair_of(x, y, s1, i1, q1, u, v, s2, i2, q2), outs, grid))) -> Empty:
  match i1 i2:
    case M.Coal{} M.Coal{}:
      M.clash(hd)
    case M.Coal{} M.Sand{}:
      +ts = C.ground(tiles, pair_of(x, y, s1, M.Coal{}, q1, u, v, s2, M.Sand{}, q2), outs)
      ports_pair(p, n, fault, tiles, outs, grid, a, t, i, q, x, y, s1, M.Coal{}, q1, u, v, s2, M.Sand{}, q2, {==}, ct, ea, cv, eq, ov, hs, w, sk, fst_or(C.in_here(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s1), M.Coal{}, a), hc), fst_or(C.in_here(B.find(ts, 0n, 4n+u, 4n+v), ts, B.back(s2), M.Sand{}, a), hd), li, some, k)
    case M.Coal{} M.Silicon{}:
      M.clash(hd)
    case M.Sand{} M.Coal{}:
      +ts = C.ground(tiles, pair_of(x, y, s1, M.Sand{}, q1, u, v, s2, M.Coal{}, q2), outs)
      ports_pair(p, n, fault, tiles, outs, grid, a, t, i, q, x, y, s1, M.Sand{}, q1, u, v, s2, M.Coal{}, q2, {==}, ct, ea, cv, eq, ov, hs, w, sk, fst_or(C.in_here(B.find(ts, 0n, 4n+x, 4n+y), ts, B.back(s1), M.Sand{}, a), hd), fst_or(C.in_here(B.find(ts, 0n, 4n+u, 4n+v), ts, B.back(s2), M.Coal{}, a), hc), li, some, k)
    case M.Sand{} M.Sand{}:
      M.clash(hc)
    case M.Sand{} M.Silicon{}:
      M.clash(hc)
    case M.Silicon{} M.Coal{}:
      M.clash(hd)
    case M.Silicon{} M.Sand{}:
      M.clash(hc)
    case M.Silicon{} M.Silicon{}:
      M.clash(hc)


# ---- The whole design ----

def faces_tile(+t: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +j: Nat, +c: M.Yes(is_conveyor(B.block_of(t))), +h: M.Yes(C.joins(t, q, ts, item, i, j))) -> M.Yes(H.on_side(B.touching(t, q), B.rot_of(t))):
  match t:
    case B.Tile{+b, +x, +y, +r, +set, +to, +ls}:
      %Equal.sym(B.Block, b, B.Conveyor{}, is_conv(b, c)) : M.Yes(H.on_side(B.touching(B.Tile{_, x, y, r, set, to, ls}, q), r))
      faces(x, y, r, set, to, ls, q, ts, item, i, j, (%is_conv(b, c) : M.Yes(C.joins(B.Tile{_, x, y, r, set, to, ls}, q, ts, item, i, j)); h))

def by_ins(ins: +List<P.Inlet>, +p: Rate.Rate, +n: Nat, +fault: Bool, +tiles: +List<B.Tile>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +q: B.Tile, +two: {List.length(&2, P.Inlet, ins) == 2n : Nat}, +ct: M.Yes(all_cheap(tiles)),
  +eq: C.At(B.shift(tiles), i, q), +ov: M.Yes(C.is_oven_block(B.block_of(q))), +w: C.World(tiles, ins, outs), +sk: Sinks(B.drains(outs, B.shift(tiles))), +a: Nat, +t: B.Tile, +ea: C.At(B.shift(tiles), a, t), +cv: M.Yes(is_conveyor(B.block_of(t))),
  +hs: M.Yes(H.on_side(B.touching(t, q), B.rot_of(t))), +hc: M.Yes(C.in_block_at(ins, C.ground(tiles, ins, outs), M.Coal{}, a)), +hd: M.Yes(C.in_block_at(ins, C.ground(tiles, ins, outs), M.Sand{}, a)),
  li: Closed(), +some: M.Yes(Nat.is_le(1n, Rate.num(p))), k: KeepsSite(p, n, fault, pair_site(B.shift(tiles), ins, outs, grid))) -> Empty:
  match ins:
    case Nil{}:
      M.clash(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 2n), 0n, 2n, two))
    case Con{x, Nil{}}:
      M.clash(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 2n), 1n, 2n, two))
    case Con{P.Inlet{+x, +y, +s1, +i1, +q1}, Con{P.Inlet{+u, +v, +s2, +i2, +q2}, Nil{}}}:
      by_items(p, n, fault, tiles, outs, grid, a, t, i, q, x, y, s1, i1, q1, u, v, s2, i2, q2, ct, ea, cv, eq, ov, hs, w, sk, hc, hd, li, some, k)
    case Con{x, Con{y, Con{z, +r}}}:
      M.clash(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 2n), 3n+List.length(&2, P.Inlet, r), 2n, two))

def by_lane(+p: Rate.Rate, +n: Nat, +fault: Bool, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +q: B.Tile, +two: {List.length(&2, P.Inlet, ins) == 2n : Nat}, +ct: M.Yes(all_cheap(tiles)),
  +eq: C.At(B.shift(tiles), i, q), +ov: M.Yes(C.is_oven_block(B.block_of(q))), +w: C.World(tiles, ins, outs), +sk: Sinks(B.drains(outs, B.shift(tiles))), li: Closed(), +some: M.Yes(Nat.is_le(1n, Rate.num(p))), l: SameLane(B.shift(tiles), rim(tiles, ins, outs), ins, i),
  k: KeepsSite(p, n, fault, pair_site(B.shift(tiles), ins, outs, grid))) -> Empty:
  (+a, l1) = l
  (+t, l2) = l1
  (+ea, l3) = l2
  (+cv, l4) = l3
  (+h, l5) = l4
  (+hc, hd) = l5
  +us = B.shift(tiles)
  +w0 = rim(tiles, ins, outs)
  +ts = {C.ground(tiles, ins, outs) : +List<B.Tile>}
  by_ins(ins, p, n, fault, tiles, outs, grid, i, q, two, ct, eq, ov, w, sk, a, t, ea, cv,
    faces_tile(t, q, ts, M.Coal{}, a, i, cv, hand_tiles(ts, M.Coal{}, a, i, t, q, C.at_left(us, a, w0, t, ea), C.at_left(us, i, w0, q, eq), h)), hc, hd, li, some, k)

def by_way(+p: Rate.Rate, +n: Nat, +fault: Bool, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +q: B.Tile, +two: {List.length(&2, P.Inlet, ins) == 2n : Nat}, +ct: M.Yes(all_cheap(tiles)), +xt: M.Yes(Nat.is_le(extra(tiles), 2n)),
  +eq: C.At(B.shift(tiles), i, q), +ov: M.Yes(C.is_oven_block(B.block_of(q))), +w: C.World(tiles, ins, outs), li: Closed(), +some: M.Yes(Nat.is_le(1n, Rate.num(p))),
  lc: ListOf(B.shift(tiles), rim(tiles, ins, outs), ins, outs, M.Coal{}, i), ls: ListOf(B.shift(tiles), rim(tiles, ins, outs), ins, outs, M.Sand{}, i), x: WayOut(B.shift(tiles), rim(tiles, ins, outs)),
  k: KeepsSite(p, n, fault, pair_site(B.shift(tiles), ins, outs, grid))) -> Empty:
  (+o, x1) = x
  (+z, x2) = x1
  (+ex, x3) = x2
  +us = B.shift(tiles)
  +w0 = {rim(tiles, ins, outs) : +List<B.Tile>}
  +rm = {(C.world_apart(tiles, ins, outs, w), (cheap_up(tiles, ct), (%Equal.sym(Nat, extra(us), extra(tiles), shift_same(tiles)) : M.Yes(Nat.is_le(_, 2n)); xt))) : Room(us, w0)}
  +cr = {no_cross(ins, tiles, w0, B.bounds(tiles), ct, C.world_ins(tiles, ins, outs, w)) : M.No(C.crossed_in(ins, List.append(&2, B.Tile, us, w0)))}
  by_lane(p, n, fault, tiles, ins, outs, grid, i, q, two, ct, eq, ov, w, all_out(outs, tiles, B.bounds(tiles), ct, C.world_outs(tiles, ins, outs, w)), li, some,
    same_lane(us, w0, ins, i, o, z, rm, ex, bring_list(us, w0, ins, outs, o, z, rm, ex, cr, M.Coal{}, {==}, i, q, eq, ov, lc), bring_list(us, w0, ins, outs, o, z, rm, ex, cr, M.Sand{}, {==}, i, q, eq, ov, ls)), k)

# ---- A smelter that runs ----

def MakerAt(+d: B.Design) -> Type:
  &i:Nat -> (M.Yes(C.maker(d, i)) & M.Yes(True{}))

def maker_go(b: Bool, +d: B.Design, +i: Nat, +e: {C.maker(d, i) == b : Bool}, +h: M.Yes(Nat.is_lt(0n, Nat.add(M.ones(b), C.count(d, i)))), more: M.Yes(Nat.is_lt(0n, C.count(d, i))) -> MakerAt(d)) -> MakerAt(d):
  match b:
    case True{}:
      (i, (e, {==}))
    case False{}:
      more(h)

def maker_in(+d: B.Design, n: Nat, +h: M.Yes(Nat.is_lt(0n, C.count(d, n)))) -> MakerAt(d):
  match n:
    case 0n:
      Empty.absurd(MakerAt(d), M.clash(h))
    case 1n++i:
      maker_go(C.maker(d, i), d, i, {==}, h, g => maker_in(d, i, g))

def some_makers(+q: Rate.Request, +d: B.Design, +n: Nat, +lg: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +want: H.Wanted(q), h: S.keeps_any(L.Filed{}, q, d, n)) -> M.Yes(Nat.is_lt(0n, C.makers(d))):
  +r = Rate.per_tick(T.wanted_of(q))
  +x = B.init(B.job(d))
  +ms = C.design_marks(d)
  C.one_maker(q, d, n, want, C.ample_up(r, n, H.makers_in(x, ms), C.makers(d),
    H.delivers_ample(x, ms, r, n, C.legal_certified(d, M.split(q, Nat.sub(n, 1n)), lg), Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, x, n, H.works_delivers(q, d, n, (lg, l => S.any_runs(L.Filed{}, q, d, n, lg, h, l))))), C.makers_pay(d)))

# ---- From the law ----

def OwnList(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +i: Nat) -> Type:
  &ks:+List<Nat> -> M.Yes(C.heads(ks, i) && X.good2(ks, False{}, ins, outs, C.ground(tiles, ins, outs), List.length(&2, B.Tile, tiles), item))

def list_as(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +i: Nat, l: OwnList(tiles, ins, outs, item, i)) ->
    ListOf(B.shift(tiles), rim(tiles, ins, outs), ins, outs, item, i):
  (+ks, h) = l
  (ks, (%Equal.sym(Nat, B.tlen(B.shift(tiles)), List.length(&2, B.Tile, tiles), C.shift_len(tiles)) : M.Yes(C.heads(ks, i) && X.good2(ks, False{}, ins, outs, C.ground(tiles, ins, outs), _, item)); h))

# The parts of the law that are needed.
def Bare(+tiles: +List<B.Tile>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) -> Data:
  M.Both(M.Yes(Nat.is_lt(0n, B.smelters(tiles))), M.Both(M.Yes(B.some_outlet(outs)), M.Both(M.Yes(B.some_link(grid)), M.Yes(B.all_nodes(grid, tiles)))))

def bare_of(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, q: Rate.Request, +lg: M.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, q))) -> Bare(tiles, outs, grid):
  match q:
    case Rate.Request{+wa, +cb, +sb}:
      +b = B.bounds(tiles)
      +d0 = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
      +u2 = P.distinct(grid) && B.all_nodes(grid, tiles)
      +u1 = B.some_link(grid) && u2
      +c4 = B.minimal(B.inlets_of(ins, M.Sand{}), sb)
      +c3 = B.minimal(B.inlets_of(ins, M.Coal{}), cb)
      +c2 = Rate.is_le(P.total(ins, M.Sand{}), sb)
      +c1 = Rate.is_le(P.total(ins, M.Coal{}), cb)
      +t6 = c1 && (c2 && (c3 && (c4 && u1)))
      +oo = B.outlets_ok(outs, tiles, b)
      +io = B.inlets_ok(ins, tiles, b)
      +so = B.some_outlet(outs)
      +sm = Nat.is_lt(0n, B.smelters(tiles))
      +t3 = so && (io && (oo && t6))
      +y1 = {M.right(B.box_ok(b), sm && t3, M.right(B.placed(d0), B.box_ok(b) && (sm && t3), lg)) : M.Yes(sm && t3)}
      +y2 = {M.right(sm, t3, y1) : M.Yes(t3)}
      +y3 = {M.right(oo, t6, M.right(io, oo && t6, M.right(so, io && (oo && t6), y2))) : M.Yes(t6)}
      +y4 = {M.right(c4, u1, M.right(c3, c4 && u1, M.right(c2, c3 && (c4 && u1), M.right(c1, c2 && (c3 && (c4 && u1)), y3)))) : M.Yes(u1)}
      (M.left(sm, t3, y1), (M.left(so, io && (oo && t6), y2), (M.left(B.some_link(grid), u2, y4), M.right(P.distinct(grid), B.all_nodes(grid, tiles), M.right(B.some_link(grid), u2, y4)))))

def SureNominal(+q: Rate.Request, +n: Nat, +d: B.Design) -> Type:
  S.sure_from(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, S.asked(d), L.start(L.Filed{}, B.Job{d, M.Nominal{}, B.no_luck()}))

def by_trail(+q: Rate.Request, +n: Nat, +wd: Nat, +ht: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +two: {List.length(&2, P.Inlet, ins) == 2n : Nat}, +ct: M.Yes(all_cheap(tiles)), +xt: M.Yes(Nat.is_le(extra(tiles), 2n)),
  +w: C.World(tiles, ins, outs), +so: M.Yes(B.some_outlet(outs)), li: Closed(), +some: M.Yes(Nat.is_le(1n, Rate.num(Rate.per_tick(T.wanted_of(q))))),
  k: SureNominal(q, n, B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}), +i: Nat, +mi: M.Yes(C.maker(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}, i)), ls: X.Lists(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}, i), tr: C.Trailed(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}, i)) -> Empty:
  (lc, l2) = ls
  (ld, lo) = l2
  (a, r) = tr
  (+cs, tc) = a
  +d0 = {B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid} : B.Design}
  +lt = {C.maker_lit(d0, i, mi) : M.Yes(C.lit(List.get(&2, B.Part, C.parts(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}), i)))}
  C.stands(cs, tiles, ins, outs, M.Coal{}, C.body(i), tc, Empty, +t => +e =>
    by_way(Rate.per_tick(T.wanted_of(q)), n, Bool.not(B.placed(d0)) || B.dock_short(B.site(d0), B.no_luck()), tiles, ins, outs, grid, i, t, two, ct, xt,
      X.own_oven(wd, ht, tiles, ins, outs, grid, w, i, t, e, lt), C.maker_oven(wd, ht, tiles, ins, outs, grid, i, t, e, lt), w, li, some,
      list_as(tiles, ins, outs, M.Coal{}, i, lc), list_as(tiles, ins, outs, M.Sand{}, i, ld), way_there(outs, tiles, ins, ct, w, so), k))

def by_maker(+q: Rate.Request, +n: Nat, +wd: Nat, +ht: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +s: Rate.Request, +two: {List.length(&2, P.Inlet, ins) == 2n : Nat}, +ct: M.Yes(all_cheap(tiles)), +xt: M.Yes(Nat.is_le(extra(tiles), 2n)),
  +w: C.World(tiles, ins, outs), +lg: M.Yes(B.legal(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}, s)), +so: M.Yes(B.some_outlet(outs)), li: Closed(), +some: M.Yes(Nat.is_le(1n, Rate.num(Rate.per_tick(T.wanted_of(q))))),
  k: S.holds(L.Filed{}, q, n, B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}, S.asked(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}), B.no_luck()), m: MakerAt(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid})) -> Empty:
  (k1, k2) = k
  (+i, m1) = m
  (+mi, m2) = m1
  +d0 = {B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid} : B.Design}
  by_trail(q, n, wd, ht, tiles, ins, outs, grid, two, ct, xt, w, so, li, some, k1, i, mi, X.lists_legal(d0, s, i, lg, mi), C.trailed(d0, i, mi))

def small_of(+q: Rate.Request) -> Data:
  M.Both(Rate.Le(L.use(q, M.Coal{}), E.thirty()), Rate.Le(L.use(q, M.Sand{}), E.thirty()))

def one_of(+ins: +List<P.Inlet>, +i: M.Item, +u: Rate.Rate, +h: M.Yes(L.enough(ins, i, u)), +z: Rate.Le(u, E.thirty())) -> {B.inlets_of(ins, i) == 1n : Nat}:
  +a = Rate.is_le(u, P.total(ins, i))
  +b = B.minimal(B.inlets_of(ins, i), u)
  +c = Nat.is_le(L.slack(ins, i), 1n)
  E.one_inlet(B.inlets_of(ins, i), u, M.left(b, c, M.right(a, b && c, h)), z)

def by_bare(+q: Rate.Request, +n: Nat, +wd: Nat, +ht: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +s: Rate.Request, +lg: M.Yes(B.legal(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}, s)),
  +cc: {B.inlets_of(ins, M.Coal{}) == 1n : Nat}, +cs: {B.inlets_of(ins, M.Sand{}) == 1n : Nat}, +c: M.Yes(Nat.is_le(E.items(tiles), 65n)), +w: C.World(tiles, ins, outs), b: Bare(tiles, outs, grid), li: Closed(), +lt: M.Yes(Nat.is_lt(0n, Rate.num(Rate.per_tick(T.wanted_of(q))))),
  k: S.holds(L.Filed{}, q, n, B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}, S.asked(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}), B.no_luck()), m: MakerAt(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid})) -> Empty:
  (+sm, b1) = b
  (+so, b2) = b1
  (+sl, an) = b2
  +xt = {slim(tiles, C.world_model(tiles, ins, outs, w), some_smelter(tiles, sm), grid_node(grid, tiles, sl, an), c) : M.Yes(Nat.is_le(extra(tiles), 2n))}
  +ct = {light(tiles, xt) : M.Yes(all_cheap(tiles))}
  by_maker(q, n, wd, ht, tiles, ins, outs, grid, s, two_long(ins, tiles, B.bounds(tiles), ct, C.world_ins(tiles, ins, outs, w), cc, cs), ct, xt, w, lg, so, li,
    (%A.lt_succ_le(0n, Rate.num(Rate.per_tick(T.wanted_of(q)))) : {_ == True{} : Bool}; lt), k, m)

def by_made(b: Bool, +q: Rate.Request, +n: Nat, +wd: Nat, +ht: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +e: {Nat.is_lt(0n, C.makers(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid})) == b : Bool},
  +lg: M.Yes(B.legal(B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}, M.split(q, Nat.sub(n, 1n)))), +cc: {B.inlets_of(ins, M.Coal{}) == 1n : Nat}, +cs: {B.inlets_of(ins, M.Sand{}) == 1n : Nat}, +c: M.Yes(Nat.is_le(E.items(tiles), 65n)), +want: H.Wanted(q), li: Closed(),
  h: S.keeps_any(L.Filed{}, q, B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid}, n)) -> Empty:
  match b:
    case True{}:
      +d0 = {B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid} : B.Design}
      +r = {M.split(q, Nat.sub(n, 1n)) : Rate.Request}
      by_bare(q, n, wd, ht, tiles, ins, outs, grid, r, lg, cc, cs, c, C.world_of(wd, ht, tiles, ins, outs, grid, r, lg), bare_of(wd, ht, tiles, ins, outs, grid, r, lg), li, H.wanted_tick(T.wanted_of(q), want), promised(q, d0, n, h), maker_in(d0, C.own(d0), e))
    case False{}:
      +d0 = {B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid} : B.Design}
      A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(0n, C.makers(d0)), True{}, Equal.sym(Bool, Nat.is_lt(0n, C.makers(d0)), False{}, e), some_makers(q, d0, n, lg, want, h)))

# A design whose blocks cost at most 65 breaks every promise of silicon, if one inlet for coal and
# one for sand are enough. li: the loads of the conveyor are closed (LoadsClosed.bend).
law cramped:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +lg: M.Yes(L.legal(d, M.split(q, Nat.sub(n, 1n))))
  for +z: small_of(M.split(q, Nat.sub(n, 1n)))
  for +c: M.Yes(Nat.is_le(E.cost(d), 65n))
  for +want: H.Wanted(q)
  for li: Closed()
  for h: S.keeps_any(L.Filed{}, q, d, n)
  Empty

def cramped(q, d, n, lg, z, c, want, li, h):
  match d:
    case B.Design{B.Layout{+wd, +ht, +tiles}, +ins, +outs, +grid}:
      (+z1, +z2) = z
      +d0 = {B.Design{B.Layout{wd, ht, tiles}, ins, outs, grid} : B.Design}
      +s = {M.split(q, Nat.sub(n, 1n)) : Rate.Request}
      +ec = L.enough(ins, M.Coal{}, L.use(s, M.Coal{}))
      +es = L.enough(ins, M.Sand{}, L.use(s, M.Sand{}))
      +bl = {M.left(B.legal(d0, s), ec && es, lg) : M.Yes(B.legal(d0, s))}
      +en = {M.right(B.legal(d0, s), ec && es, lg) : M.Yes(ec && es)}
      by_made(Nat.is_lt(0n, C.makers(d0)), q, n, wd, ht, tiles, ins, outs, grid, {==}, bl, one_of(ins, M.Coal{}, L.use(s, M.Coal{}), M.left(ec, es, en), z1), one_of(ins, M.Sand{}, L.use(s, M.Sand{}), M.right(ec, es, en), z2), c, want, li, h)

