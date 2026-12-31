import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BlockPlace.bend as BP
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCanon.bend as KK
import ./LastCarry.bend as CA
import ./LastCheck.bend as V
import ./LastPlace.bend as G
import ./LastPlan.bend as Y
import ./LastPlanned.bend as PL
import ./LastRoles.bend as RO
import ./LastSorted.bend as D
import ./LastView.bend as W
import ./LastWritten.bend as WR
import ./Machine.bend as M

# From the view of a print to its written-out plan, part 1: what one block must be if its kind on the strip is known.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The plan of a list of kinds ----

# The place of a cell in the box, counted from 0.
def spot(c: G.Cell) -> Game.Link:
  match c:
    case G.Cell{i, j}:
      Game.Link{A.pred(i), A.pred(j)}

def spot_no(m: Maybe<&2, G.Cell>) -> Game.Link:
  match m:
    case None{}:
      Game.Link{99n, 99n}
    case Some{c}:
      spot(c)

def slot_at(b: B.Block, c: Game.Link, set: Maybe<&2, Maybe<&2, M.Item>>, to: Maybe<&2, Game.Link>) -> Y.Slot:
  match c:
    case Game.Link{x, y}:
      Y.Slot{b, x, y, set, to}

def gate(under: Bool) -> B.Block:
  match under:
    case True{}:
      B.Underflow{}
    case False{}:
      B.Overflow{}

# The block and the setting that stand for a kind; under says which of the two gates.
def slot_b(k: K.K, under: Bool) -> B.Block:
  match k:
    case K.Inert{}:
      B.Node{}
    case K.Hub{}:
      B.Router{}
    case K.Gate{}:
      gate(under)
    case K.End{}:
      B.Phase{}
    case K.Link{m, d}:
      B.Phase{}
    case K.Sort{False{}, False{}, False{}}:
      B.Sorter{}
    case K.Sort{c, s, x}:
      B.Inverted{}
    case o:
      B.Void{}

def slot_set(k: K.K) -> Maybe<&2, Maybe<&2, M.Item>>:
  match k:
    case K.Sort{False{}, False{}, False{}}:
      Some{None{}}
    case K.Sort{False{}, True{}, True{}}:
      Some{Some{M.Coal{}}}
    case K.Sort{True{}, False{}, True{}}:
      Some{Some{M.Sand{}}}
    case o:
      None{}

# cs: the cells of the strip.
def slot_to(k: K.K, +cs: +List<G.Cell>) -> Maybe<&2, Game.Link>:
  match k:
    case K.Link{m, d}:
      Some{spot_no(List.get(&2, G.Cell, cs, m))}
    case o:
      None{}

# What stands on the cell at c.
def slot_of(+k: K.K, c: Game.Link, under: Bool, +cs: +List<G.Cell>) -> Y.Slot:
  slot_at(slot_b(k, under), c, slot_set(k), slot_to(k, cs))

# The kinds that the plans have.
def is_plan(k: K.K) -> Bool:
  match k:
    case K.Inert{}:
      True{}
    case K.Hub{}:
      True{}
    case K.Gate{}:
      True{}
    case K.End{}:
      True{}
    case K.Link{m, d}:
      True{}
    case K.Sort{c, s, x}:
      True{}
    case o:
      False{}

# Those with a setting that some block has.
def known(k: K.K) -> Bool:
  match k:
    case K.Inert{}:
      True{}
    case K.Hub{}:
      True{}
    case K.Gate{}:
      True{}
    case K.End{}:
      True{}
    case K.Link{m, d}:
      Nat.is_lt(m, 6n)
    case K.Sort{False{}, True{}, True{}}:
      True{}
    case K.Sort{True{}, False{}, True{}}:
      True{}
    case K.Sort{False{}, False{}, False{}}:
      True{}
    case o:
      False{}

def is_under(b: B.Block) -> Bool:
  match b:
    case B.Underflow{}:
      True{}
    case o:
      False{}

# ---- One kind ----

def Is(+sb: B.Block, +set: Maybe<&2, Maybe<&2, M.Item>>, +b: B.Block, +i: Maybe<&2, M.Item>) -> Data:
  Yes(Nat.is_eq(PL.code(b), PL.code(sb)) && PL.set_ok(set, i))

# un is right if the kind is a gate.
def under_ok(k: K.K, b: B.Block, un: Bool) -> Bool:
  match k:
    case K.Gate{}:
      Bool.not(Bool.xor(is_under(b), un))
    case o:
      True{}

# A bridge that is a link or the end of one is a phase conveyor.
def phase_ok(k: K.K, +b: B.Block) -> Bool:
  Bool.not(K.is_span(k)) || (Bool.not(KK.bridges(b)) || RO.is_phase(b))

def big(+s: Nat, +e: {s == 1n : Nat}, +h: {Nat.is_eq(s, 1n) == False{} : Bool}) -> Empty:
  M.clash(Equal.trans(Bool, False{}, Nat.is_eq(s, 1n), True{}, Equal.sym(Bool, Nat.is_eq(s, 1n), False{}, h), (%Equal.sym(Nat, s, 1n, e) : {Nat.is_eq(_, 1n) == True{} : Bool}
    {==})))

# A plastanium conveyor is none of them.
def no_tray(l: Bool, r: Game.Rot, k: K.K, +kn: Yes(is_plan(k)), +h: Yes(K.has([k], W.tray_if(l, r)))) -> Empty:
  match l k:
    case True{} K.Inert{}:
      M.clash(h)
    case True{} K.Hub{}:
      M.clash(h)
    case True{} K.Gate{}:
      M.clash(h)
    case True{} K.End{}:
      M.clash(h)
    case True{} K.Link{m, Game.East{}}:
      M.clash(h)
    case True{} K.Link{m, Game.North{}}:
      M.clash(h)
    case True{} K.Link{m, Game.West{}}:
      M.clash(h)
    case True{} K.Link{m, Game.South{}}:
      M.clash(h)
    case True{} K.Sort{True{}, True{}, True{}}:
      M.clash(h)
    case True{} K.Sort{True{}, True{}, False{}}:
      M.clash(h)
    case True{} K.Sort{True{}, False{}, True{}}:
      M.clash(h)
    case True{} K.Sort{True{}, False{}, False{}}:
      M.clash(h)
    case True{} K.Sort{False{}, True{}, True{}}:
      M.clash(h)
    case True{} K.Sort{False{}, True{}, False{}}:
      M.clash(h)
    case True{} K.Sort{False{}, False{}, True{}}:
      M.clash(h)
    case True{} K.Sort{False{}, False{}, False{}}:
      M.clash(h)
    case True{} K.Cross{}:
      M.clash(kn)
    case True{} K.Tray{}:
      M.clash(kn)
    case True{} K.Load{r2}:
      M.clash(kn)
    case True{} K.Belt{r2}:
      M.clash(kn)
    case True{} K.Arm{r2}:
      M.clash(kn)
    case True{} K.Unl{c, s, z}:
      M.clash(kn)
    case False{} K.Inert{}:
      M.clash(h)
    case False{} K.Hub{}:
      M.clash(h)
    case False{} K.Gate{}:
      M.clash(h)
    case False{} K.End{}:
      M.clash(h)
    case False{} K.Link{m, Game.East{}}:
      M.clash(h)
    case False{} K.Link{m, Game.North{}}:
      M.clash(h)
    case False{} K.Link{m, Game.West{}}:
      M.clash(h)
    case False{} K.Link{m, Game.South{}}:
      M.clash(h)
    case False{} K.Sort{True{}, True{}, True{}}:
      M.clash(h)
    case False{} K.Sort{True{}, True{}, False{}}:
      M.clash(h)
    case False{} K.Sort{True{}, False{}, True{}}:
      M.clash(h)
    case False{} K.Sort{True{}, False{}, False{}}:
      M.clash(h)
    case False{} K.Sort{False{}, True{}, True{}}:
      M.clash(h)
    case False{} K.Sort{False{}, True{}, False{}}:
      M.clash(h)
    case False{} K.Sort{False{}, False{}, True{}}:
      M.clash(h)
    case False{} K.Sort{False{}, False{}, False{}}:
      M.clash(h)
    case False{} K.Cross{}:
      M.clash(kn)
    case False{} K.Tray{}:
      M.clash(kn)
    case False{} K.Load{r2}:
      M.clash(kn)
    case False{} K.Belt{r2}:
      M.clash(kn)
    case False{} K.Arm{r2}:
      M.clash(kn)
    case False{} K.Unl{c, s, z}:
      M.clash(kn)

# Nor is a bridge one of those that are none.
def no_link(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, k: K.K, +kn: Yes(is_plan(k) && Bool.not(K.is_span(k))), +h: Yes(K.has([k], W.link_kind(w, g, lx, ly, ts, n)))) -> Empty:
  match w k:
    case None{} K.Inert{}:
      M.clash(h)
    case None{} K.Hub{}:
      M.clash(h)
    case None{} K.Gate{}:
      M.clash(h)
    case None{} K.End{}:
      M.clash(kn)
    case None{} K.Link{m, e}:
      M.clash(kn)
    case None{} K.Sort{True{}, True{}, True{}}:
      M.clash(h)
    case None{} K.Sort{True{}, True{}, False{}}:
      M.clash(h)
    case None{} K.Sort{True{}, False{}, True{}}:
      M.clash(h)
    case None{} K.Sort{True{}, False{}, False{}}:
      M.clash(h)
    case None{} K.Sort{False{}, True{}, True{}}:
      M.clash(h)
    case None{} K.Sort{False{}, True{}, False{}}:
      M.clash(h)
    case None{} K.Sort{False{}, False{}, True{}}:
      M.clash(h)
    case None{} K.Sort{False{}, False{}, False{}}:
      M.clash(h)
    case None{} K.Cross{}:
      M.clash(kn)
    case None{} K.Tray{}:
      M.clash(kn)
    case None{} K.Load{r2}:
      M.clash(kn)
    case None{} K.Belt{r2}:
      M.clash(kn)
    case None{} K.Arm{r2}:
      M.clash(kn)
    case None{} K.Unl{c, s, z}:
      M.clash(kn)
    case Some{B.Way{i, d}} K.Inert{}:
      M.clash(h)
    case Some{B.Way{i, d}} K.Hub{}:
      M.clash(h)
    case Some{B.Way{i, d}} K.Gate{}:
      M.clash(h)
    case Some{B.Way{i, d}} K.End{}:
      M.clash(kn)
    case Some{B.Way{i, d}} K.Link{m, e}:
      M.clash(kn)
    case Some{B.Way{i, d}} K.Sort{True{}, True{}, True{}}:
      M.clash(h)
    case Some{B.Way{i, d}} K.Sort{True{}, True{}, False{}}:
      M.clash(h)
    case Some{B.Way{i, d}} K.Sort{True{}, False{}, True{}}:
      M.clash(h)
    case Some{B.Way{i, d}} K.Sort{True{}, False{}, False{}}:
      M.clash(h)
    case Some{B.Way{i, d}} K.Sort{False{}, True{}, True{}}:
      M.clash(h)
    case Some{B.Way{i, d}} K.Sort{False{}, True{}, False{}}:
      M.clash(h)
    case Some{B.Way{i, d}} K.Sort{False{}, False{}, True{}}:
      M.clash(h)
    case Some{B.Way{i, d}} K.Sort{False{}, False{}, False{}}:
      M.clash(h)
    case Some{B.Way{i, d}} K.Cross{}:
      M.clash(kn)
    case Some{B.Way{i, d}} K.Tray{}:
      M.clash(kn)
    case Some{B.Way{i, d}} K.Load{r2}:
      M.clash(kn)
    case Some{B.Way{i, d}} K.Belt{r2}:
      M.clash(kn)
    case Some{B.Way{i, d}} K.Arm{r2}:
      M.clash(kn)
    case Some{B.Way{i, d}} K.Unl{c, s, z}:
      M.clash(kn)

def of_inert(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, un: Bool, +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +sz: {B.size(b) == 1n : Nat}, +bu: Yes(under_ok(K.Inert{}, b, un)), +ph: Yes(phase_ok(K.Inert{}, b)), +h: Yes(K.has([K.Inert{}], W.kind(B.Tile{b, x, y, r, i, to, ls}, kk, g, lx, ly, ts, n)))) -> Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), b, i):
  match b i un:
    case B.Smelter{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Smelter{}, i), M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case B.Node{} i un:
      {==}
    case B.Conveyor{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Conveyor{}, i), M.clash(h))
    case B.Titanium{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Titanium{}, i), M.clash(h))
    case B.Armored{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Armored{}, i), M.clash(h))
    case B.Plastanium{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Plastanium{}, i), no_tray(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), K.Inert{}, {==}, h))
    case B.Junction{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Junction{}, i), M.clash(h))
    case B.Bridge{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Bridge{}, i), no_link(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Inert{}, {==}, h))
    case B.Phase{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Phase{}, i), no_link(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Inert{}, {==}, h))
    case B.Sorter{} None{} un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Sorter{}, None{}), M.clash(h))
    case B.Sorter{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Sorter{}, Some{M.Coal{}}), M.clash(h))
    case B.Sorter{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Sorter{}, Some{M.Sand{}}), M.clash(h))
    case B.Sorter{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Sorter{}, Some{M.Silicon{}}), M.clash(h))
    case B.Inverted{} None{} un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Inverted{}, None{}), M.clash(h))
    case B.Inverted{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Inverted{}, Some{M.Coal{}}), M.clash(h))
    case B.Inverted{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Inverted{}, Some{M.Sand{}}), M.clash(h))
    case B.Inverted{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Inverted{}, Some{M.Silicon{}}), M.clash(h))
    case B.Router{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Router{}, i), M.clash(h))
    case B.Distributor{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Distributor{}, i), big(2n, sz, {==}))
    case B.Overflow{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Overflow{}, i), M.clash(h))
    case B.Underflow{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Underflow{}, i), M.clash(h))
    case B.Unloader{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Unloader{}, i), M.clash(h))
    case B.Driver{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Driver{}, i), big(3n, sz, {==}))
    case B.Void{} i un:
      Empty.absurd(Is(slot_b(K.Inert{}, un), slot_set(K.Inert{}), B.Void{}, i), M.clash(Equal.sym(Bool, True{}, False{}, nv)))

def of_hub(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, un: Bool, +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +sz: {B.size(b) == 1n : Nat}, +bu: Yes(under_ok(K.Hub{}, b, un)), +ph: Yes(phase_ok(K.Hub{}, b)), +h: Yes(K.has([K.Hub{}], W.kind(B.Tile{b, x, y, r, i, to, ls}, kk, g, lx, ly, ts, n)))) -> Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), b, i):
  match b i un:
    case B.Smelter{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Smelter{}, i), M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case B.Node{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Node{}, i), M.clash(h))
    case B.Conveyor{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Conveyor{}, i), M.clash(h))
    case B.Titanium{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Titanium{}, i), M.clash(h))
    case B.Armored{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Armored{}, i), M.clash(h))
    case B.Plastanium{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Plastanium{}, i), no_tray(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), K.Hub{}, {==}, h))
    case B.Junction{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Junction{}, i), M.clash(h))
    case B.Bridge{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Bridge{}, i), no_link(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Hub{}, {==}, h))
    case B.Phase{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Phase{}, i), no_link(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Hub{}, {==}, h))
    case B.Sorter{} None{} un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Sorter{}, None{}), M.clash(h))
    case B.Sorter{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Sorter{}, Some{M.Coal{}}), M.clash(h))
    case B.Sorter{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Sorter{}, Some{M.Sand{}}), M.clash(h))
    case B.Sorter{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Sorter{}, Some{M.Silicon{}}), M.clash(h))
    case B.Inverted{} None{} un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Inverted{}, None{}), M.clash(h))
    case B.Inverted{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Inverted{}, Some{M.Coal{}}), M.clash(h))
    case B.Inverted{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Inverted{}, Some{M.Sand{}}), M.clash(h))
    case B.Inverted{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Inverted{}, Some{M.Silicon{}}), M.clash(h))
    case B.Router{} i un:
      {==}
    case B.Distributor{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Distributor{}, i), big(2n, sz, {==}))
    case B.Overflow{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Overflow{}, i), M.clash(h))
    case B.Underflow{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Underflow{}, i), M.clash(h))
    case B.Unloader{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Unloader{}, i), M.clash(h))
    case B.Driver{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Driver{}, i), big(3n, sz, {==}))
    case B.Void{} i un:
      Empty.absurd(Is(slot_b(K.Hub{}, un), slot_set(K.Hub{}), B.Void{}, i), M.clash(Equal.sym(Bool, True{}, False{}, nv)))

def of_gate(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, un: Bool, +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +sz: {B.size(b) == 1n : Nat}, +bu: Yes(under_ok(K.Gate{}, b, un)), +ph: Yes(phase_ok(K.Gate{}, b)), +h: Yes(K.has([K.Gate{}], W.kind(B.Tile{b, x, y, r, i, to, ls}, kk, g, lx, ly, ts, n)))) -> Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), b, i):
  match b i un:
    case B.Smelter{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Smelter{}, i), M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case B.Node{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Node{}, i), M.clash(h))
    case B.Conveyor{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Conveyor{}, i), M.clash(h))
    case B.Titanium{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Titanium{}, i), M.clash(h))
    case B.Armored{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Armored{}, i), M.clash(h))
    case B.Plastanium{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Plastanium{}, i), no_tray(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), K.Gate{}, {==}, h))
    case B.Junction{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Junction{}, i), M.clash(h))
    case B.Bridge{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Bridge{}, i), no_link(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Gate{}, {==}, h))
    case B.Phase{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Phase{}, i), no_link(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Gate{}, {==}, h))
    case B.Sorter{} None{} un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Sorter{}, None{}), M.clash(h))
    case B.Sorter{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Sorter{}, Some{M.Coal{}}), M.clash(h))
    case B.Sorter{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Sorter{}, Some{M.Sand{}}), M.clash(h))
    case B.Sorter{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Sorter{}, Some{M.Silicon{}}), M.clash(h))
    case B.Inverted{} None{} un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Inverted{}, None{}), M.clash(h))
    case B.Inverted{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Inverted{}, Some{M.Coal{}}), M.clash(h))
    case B.Inverted{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Inverted{}, Some{M.Sand{}}), M.clash(h))
    case B.Inverted{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Inverted{}, Some{M.Silicon{}}), M.clash(h))
    case B.Router{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Router{}, i), M.clash(h))
    case B.Distributor{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Distributor{}, i), big(2n, sz, {==}))
    case B.Overflow{} i True{}:
      Empty.absurd(Is(slot_b(K.Gate{}, True{}), slot_set(K.Gate{}), B.Overflow{}, i), M.clash(bu))
    case B.Overflow{} i False{}:
      {==}
    case B.Underflow{} i True{}:
      {==}
    case B.Underflow{} i False{}:
      Empty.absurd(Is(slot_b(K.Gate{}, False{}), slot_set(K.Gate{}), B.Underflow{}, i), M.clash(bu))
    case B.Unloader{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Unloader{}, i), M.clash(h))
    case B.Driver{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Driver{}, i), big(3n, sz, {==}))
    case B.Void{} i un:
      Empty.absurd(Is(slot_b(K.Gate{}, un), slot_set(K.Gate{}), B.Void{}, i), M.clash(Equal.sym(Bool, True{}, False{}, nv)))

def of_end(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, un: Bool, +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +sz: {B.size(b) == 1n : Nat}, +bu: Yes(under_ok(K.End{}, b, un)), +ph: Yes(phase_ok(K.End{}, b)), +h: Yes(K.has([K.End{}], W.kind(B.Tile{b, x, y, r, i, to, ls}, kk, g, lx, ly, ts, n)))) -> Is(slot_b(K.End{}, un), slot_set(K.End{}), b, i):
  match b i un:
    case B.Smelter{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Smelter{}, i), M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case B.Node{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Node{}, i), M.clash(h))
    case B.Conveyor{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Conveyor{}, i), M.clash(h))
    case B.Titanium{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Titanium{}, i), M.clash(h))
    case B.Armored{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Armored{}, i), M.clash(h))
    case B.Plastanium{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Plastanium{}, i), no_tray(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), K.End{}, {==}, h))
    case B.Junction{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Junction{}, i), M.clash(h))
    case B.Bridge{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Bridge{}, i), M.clash(ph))
    case B.Phase{} i un:
      {==}
    case B.Sorter{} None{} un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Sorter{}, None{}), M.clash(h))
    case B.Sorter{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Sorter{}, Some{M.Coal{}}), M.clash(h))
    case B.Sorter{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Sorter{}, Some{M.Sand{}}), M.clash(h))
    case B.Sorter{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Sorter{}, Some{M.Silicon{}}), M.clash(h))
    case B.Inverted{} None{} un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Inverted{}, None{}), M.clash(h))
    case B.Inverted{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Inverted{}, Some{M.Coal{}}), M.clash(h))
    case B.Inverted{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Inverted{}, Some{M.Sand{}}), M.clash(h))
    case B.Inverted{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Inverted{}, Some{M.Silicon{}}), M.clash(h))
    case B.Router{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Router{}, i), M.clash(h))
    case B.Distributor{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Distributor{}, i), big(2n, sz, {==}))
    case B.Overflow{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Overflow{}, i), M.clash(h))
    case B.Underflow{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Underflow{}, i), M.clash(h))
    case B.Unloader{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Unloader{}, i), M.clash(h))
    case B.Driver{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Driver{}, i), big(3n, sz, {==}))
    case B.Void{} i un:
      Empty.absurd(Is(slot_b(K.End{}, un), slot_set(K.End{}), B.Void{}, i), M.clash(Equal.sym(Bool, True{}, False{}, nv)))

def of_link(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +m: Nat, +d: Game.Rot, un: Bool, +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +sz: {B.size(b) == 1n : Nat}, +bu: Yes(under_ok(K.Link{m, d}, b, un)), +ph: Yes(phase_ok(K.Link{m, d}, b)), +h: Yes(K.has([K.Link{m, d}], W.kind(B.Tile{b, x, y, r, i, to, ls}, kk, g, lx, ly, ts, n)))) -> Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), b, i):
  match b i un:
    case B.Smelter{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Smelter{}, i), M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case B.Node{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Node{}, i), M.clash(h))
    case B.Conveyor{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Conveyor{}, i), M.clash(h))
    case B.Titanium{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Titanium{}, i), M.clash(h))
    case B.Armored{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Armored{}, i), M.clash(h))
    case B.Plastanium{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Plastanium{}, i), no_tray(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), K.Link{m, d}, {==}, h))
    case B.Junction{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Junction{}, i), M.clash(h))
    case B.Bridge{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Bridge{}, i), M.clash(ph))
    case B.Phase{} i un:
      {==}
    case B.Sorter{} None{} un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Sorter{}, None{}), M.clash(h))
    case B.Sorter{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Sorter{}, Some{M.Coal{}}), M.clash(h))
    case B.Sorter{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Sorter{}, Some{M.Sand{}}), M.clash(h))
    case B.Sorter{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Sorter{}, Some{M.Silicon{}}), M.clash(h))
    case B.Inverted{} None{} un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Inverted{}, None{}), M.clash(h))
    case B.Inverted{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Inverted{}, Some{M.Coal{}}), M.clash(h))
    case B.Inverted{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Inverted{}, Some{M.Sand{}}), M.clash(h))
    case B.Inverted{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Inverted{}, Some{M.Silicon{}}), M.clash(h))
    case B.Router{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Router{}, i), M.clash(h))
    case B.Distributor{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Distributor{}, i), big(2n, sz, {==}))
    case B.Overflow{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Overflow{}, i), M.clash(h))
    case B.Underflow{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Underflow{}, i), M.clash(h))
    case B.Unloader{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Unloader{}, i), M.clash(h))
    case B.Driver{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Driver{}, i), big(3n, sz, {==}))
    case B.Void{} i un:
      Empty.absurd(Is(slot_b(K.Link{m, d}, un), slot_set(K.Link{m, d}), B.Void{}, i), M.clash(Equal.sym(Bool, True{}, False{}, nv)))

def of_sort_ftt(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, un: Bool, +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +sz: {B.size(b) == 1n : Nat}, +bu: Yes(under_ok(K.Sort{False{}, True{}, True{}}, b, un)), +ph: Yes(phase_ok(K.Sort{False{}, True{}, True{}}, b)), +h: Yes(K.has([K.Sort{False{}, True{}, True{}}], W.kind(B.Tile{b, x, y, r, i, to, ls}, kk, g, lx, ly, ts, n)))) -> Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), b, i):
  match b i un:
    case B.Smelter{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Smelter{}, i), M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case B.Node{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Node{}, i), M.clash(h))
    case B.Conveyor{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Conveyor{}, i), M.clash(h))
    case B.Titanium{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Titanium{}, i), M.clash(h))
    case B.Armored{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Armored{}, i), M.clash(h))
    case B.Plastanium{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Plastanium{}, i), no_tray(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), K.Sort{False{}, True{}, True{}}, {==}, h))
    case B.Junction{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Junction{}, i), M.clash(h))
    case B.Bridge{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Bridge{}, i), no_link(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Sort{False{}, True{}, True{}}, {==}, h))
    case B.Phase{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Phase{}, i), no_link(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Sort{False{}, True{}, True{}}, {==}, h))
    case B.Sorter{} None{} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Sorter{}, None{}), M.clash(h))
    case B.Sorter{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Sorter{}, Some{M.Coal{}}), M.clash(h))
    case B.Sorter{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Sorter{}, Some{M.Sand{}}), M.clash(h))
    case B.Sorter{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Sorter{}, Some{M.Silicon{}}), M.clash(h))
    case B.Inverted{} None{} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Inverted{}, None{}), M.clash(h))
    case B.Inverted{} Some{M.Coal{}} un:
      {==}
    case B.Inverted{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Inverted{}, Some{M.Sand{}}), M.clash(h))
    case B.Inverted{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Inverted{}, Some{M.Silicon{}}), M.clash(h))
    case B.Router{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Router{}, i), M.clash(h))
    case B.Distributor{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Distributor{}, i), big(2n, sz, {==}))
    case B.Overflow{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Overflow{}, i), M.clash(h))
    case B.Underflow{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Underflow{}, i), M.clash(h))
    case B.Unloader{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Unloader{}, i), M.clash(h))
    case B.Driver{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Driver{}, i), big(3n, sz, {==}))
    case B.Void{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, True{}}, un), slot_set(K.Sort{False{}, True{}, True{}}), B.Void{}, i), M.clash(Equal.sym(Bool, True{}, False{}, nv)))

def of_sort_tft(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, un: Bool, +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +sz: {B.size(b) == 1n : Nat}, +bu: Yes(under_ok(K.Sort{True{}, False{}, True{}}, b, un)), +ph: Yes(phase_ok(K.Sort{True{}, False{}, True{}}, b)), +h: Yes(K.has([K.Sort{True{}, False{}, True{}}], W.kind(B.Tile{b, x, y, r, i, to, ls}, kk, g, lx, ly, ts, n)))) -> Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), b, i):
  match b i un:
    case B.Smelter{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Smelter{}, i), M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case B.Node{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Node{}, i), M.clash(h))
    case B.Conveyor{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Conveyor{}, i), M.clash(h))
    case B.Titanium{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Titanium{}, i), M.clash(h))
    case B.Armored{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Armored{}, i), M.clash(h))
    case B.Plastanium{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Plastanium{}, i), no_tray(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), K.Sort{True{}, False{}, True{}}, {==}, h))
    case B.Junction{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Junction{}, i), M.clash(h))
    case B.Bridge{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Bridge{}, i), no_link(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Sort{True{}, False{}, True{}}, {==}, h))
    case B.Phase{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Phase{}, i), no_link(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Sort{True{}, False{}, True{}}, {==}, h))
    case B.Sorter{} None{} un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Sorter{}, None{}), M.clash(h))
    case B.Sorter{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Sorter{}, Some{M.Coal{}}), M.clash(h))
    case B.Sorter{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Sorter{}, Some{M.Sand{}}), M.clash(h))
    case B.Sorter{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Sorter{}, Some{M.Silicon{}}), M.clash(h))
    case B.Inverted{} None{} un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Inverted{}, None{}), M.clash(h))
    case B.Inverted{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Inverted{}, Some{M.Coal{}}), M.clash(h))
    case B.Inverted{} Some{M.Sand{}} un:
      {==}
    case B.Inverted{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Inverted{}, Some{M.Silicon{}}), M.clash(h))
    case B.Router{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Router{}, i), M.clash(h))
    case B.Distributor{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Distributor{}, i), big(2n, sz, {==}))
    case B.Overflow{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Overflow{}, i), M.clash(h))
    case B.Underflow{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Underflow{}, i), M.clash(h))
    case B.Unloader{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Unloader{}, i), M.clash(h))
    case B.Driver{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Driver{}, i), big(3n, sz, {==}))
    case B.Void{} i un:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, True{}}, un), slot_set(K.Sort{True{}, False{}, True{}}), B.Void{}, i), M.clash(Equal.sym(Bool, True{}, False{}, nv)))

def of_sort_fff(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, un: Bool, +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +sz: {B.size(b) == 1n : Nat}, +bu: Yes(under_ok(K.Sort{False{}, False{}, False{}}, b, un)), +ph: Yes(phase_ok(K.Sort{False{}, False{}, False{}}, b)), +h: Yes(K.has([K.Sort{False{}, False{}, False{}}], W.kind(B.Tile{b, x, y, r, i, to, ls}, kk, g, lx, ly, ts, n)))) -> Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), b, i):
  match b i un:
    case B.Smelter{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Smelter{}, i), M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case B.Node{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Node{}, i), M.clash(h))
    case B.Conveyor{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Conveyor{}, i), M.clash(h))
    case B.Titanium{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Titanium{}, i), M.clash(h))
    case B.Armored{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Armored{}, i), M.clash(h))
    case B.Plastanium{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Plastanium{}, i), no_tray(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), K.Sort{False{}, False{}, False{}}, {==}, h))
    case B.Junction{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Junction{}, i), M.clash(h))
    case B.Bridge{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Bridge{}, i), no_link(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Sort{False{}, False{}, False{}}, {==}, h))
    case B.Phase{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Phase{}, i), no_link(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, i, to, ls}), g, lx, ly, ts, n, K.Sort{False{}, False{}, False{}}, {==}, h))
    case B.Sorter{} None{} un:
      {==}
    case B.Sorter{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Sorter{}, Some{M.Coal{}}), M.clash(h))
    case B.Sorter{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Sorter{}, Some{M.Sand{}}), M.clash(h))
    case B.Sorter{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Sorter{}, Some{M.Silicon{}}), M.clash(h))
    case B.Inverted{} None{} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Inverted{}, None{}), M.clash(h))
    case B.Inverted{} Some{M.Coal{}} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Inverted{}, Some{M.Coal{}}), M.clash(h))
    case B.Inverted{} Some{M.Sand{}} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Inverted{}, Some{M.Sand{}}), M.clash(h))
    case B.Inverted{} Some{M.Silicon{}} un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Inverted{}, Some{M.Silicon{}}), M.clash(h))
    case B.Router{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Router{}, i), M.clash(h))
    case B.Distributor{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Distributor{}, i), big(2n, sz, {==}))
    case B.Overflow{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Overflow{}, i), M.clash(h))
    case B.Underflow{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Underflow{}, i), M.clash(h))
    case B.Unloader{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Unloader{}, i), M.clash(h))
    case B.Driver{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Driver{}, i), big(3n, sz, {==}))
    case B.Void{} i un:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, False{}}, un), slot_set(K.Sort{False{}, False{}, False{}}), B.Void{}, i), M.clash(Equal.sym(Bool, True{}, False{}, nv)))

# All of them.
def kind_is(k: K.K, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +un: Bool, +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +sz: {B.size(b) == 1n : Nat}, +kn: Yes(known(k)), +bu: Yes(under_ok(k, b, un)), +ph: Yes(phase_ok(k, b)), +h: Yes(K.has([k], W.kind(B.Tile{b, x, y, r, i, to, ls}, kk, g, lx, ly, ts, n)))) -> Is(slot_b(k, un), slot_set(k), b, i):
  match k:
    case K.Inert{}:
      of_inert(b, x, y, r, i, to, ls, kk, g, lx, ly, ts, n, un, no, nv, sz, bu, ph, h)
    case K.Hub{}:
      of_hub(b, x, y, r, i, to, ls, kk, g, lx, ly, ts, n, un, no, nv, sz, bu, ph, h)
    case K.Gate{}:
      of_gate(b, x, y, r, i, to, ls, kk, g, lx, ly, ts, n, un, no, nv, sz, bu, ph, h)
    case K.End{}:
      of_end(b, x, y, r, i, to, ls, kk, g, lx, ly, ts, n, un, no, nv, sz, bu, ph, h)
    case K.Link{+m, +d}:
      of_link(b, x, y, r, i, to, ls, kk, g, lx, ly, ts, n, m, d, un, no, nv, sz, bu, ph, h)
    case K.Sort{False{}, True{}, True{}}:
      of_sort_ftt(b, x, y, r, i, to, ls, kk, g, lx, ly, ts, n, un, no, nv, sz, bu, ph, h)
    case K.Sort{True{}, False{}, True{}}:
      of_sort_tft(b, x, y, r, i, to, ls, kk, g, lx, ly, ts, n, un, no, nv, sz, bu, ph, h)
    case K.Sort{False{}, False{}, False{}}:
      of_sort_fff(b, x, y, r, i, to, ls, kk, g, lx, ly, ts, n, un, no, nv, sz, bu, ph, h)
    case K.Sort{True{}, True{}, True{}}:
      Empty.absurd(Is(slot_b(K.Sort{True{}, True{}, True{}}, un), slot_set(K.Sort{True{}, True{}, True{}}), b, i), M.clash(kn))
    case K.Sort{True{}, True{}, False{}}:
      Empty.absurd(Is(slot_b(K.Sort{True{}, True{}, False{}}, un), slot_set(K.Sort{True{}, True{}, False{}}), b, i), M.clash(kn))
    case K.Sort{True{}, False{}, False{}}:
      Empty.absurd(Is(slot_b(K.Sort{True{}, False{}, False{}}, un), slot_set(K.Sort{True{}, False{}, False{}}), b, i), M.clash(kn))
    case K.Sort{False{}, True{}, False{}}:
      Empty.absurd(Is(slot_b(K.Sort{False{}, True{}, False{}}, un), slot_set(K.Sort{False{}, True{}, False{}}), b, i), M.clash(kn))
    case K.Sort{False{}, False{}, True{}}:
      Empty.absurd(Is(slot_b(K.Sort{False{}, False{}, True{}}, un), slot_set(K.Sort{False{}, False{}, True{}}), b, i), M.clash(kn))
    case K.Cross{}:
      Empty.absurd(Is(slot_b(K.Cross{}, un), slot_set(K.Cross{}), b, i), M.clash(kn))
    case K.Tray{}:
      Empty.absurd(Is(slot_b(K.Tray{}, un), slot_set(K.Tray{}), b, i), M.clash(kn))
    case K.Load{r2}:
      Empty.absurd(Is(slot_b(K.Load{r2}, un), slot_set(K.Load{r2}), b, i), M.clash(kn))
    case K.Belt{r2}:
      Empty.absurd(Is(slot_b(K.Belt{r2}, un), slot_set(K.Belt{r2}), b, i), M.clash(kn))
    case K.Arm{r2}:
      Empty.absurd(Is(slot_b(K.Arm{r2}, un), slot_set(K.Arm{r2}), b, i), M.clash(kn))
    case K.Unl{c, s, z}:
      Empty.absurd(Is(slot_b(K.Unl{c, s, z}, un), slot_set(K.Unl{c, s, z}), b, i), M.clash(kn))

