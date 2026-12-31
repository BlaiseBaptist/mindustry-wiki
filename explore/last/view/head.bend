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

