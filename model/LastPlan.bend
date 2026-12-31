import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastCanon.bend as K
import ./LastSoak.bend as W
import ./Law.bend as L
import ./LastSet.bend as S
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A design written out: where each block stands with the box at 0, 0, in the order in which it is built. All else in a print that is built so is
# read off its own tiles.

# set: what must be stored, if anything must; to: where its link leads.
type Slot is Data:
  Slot{block: B.Block, x: Nat, y: Nat, set: Maybe<&2, Maybe<&2, M.Item>>, to: Maybe<&2, Game.Link>}

def turn(ts: +List<B.Tile>) -> Game.Rot:
  match ts:
    case Nil{}:
      Game.East{}
    case Con{B.Tile{b, x, y, r, i, to, ls}, s}:
      r

def store(ts: +List<B.Tile>) -> Maybe<&2, M.Item>:
  match ts:
    case Nil{}:
      None{}
    case Con{B.Tile{b, x, y, r, i, to, ls}, s}:
      i

def tl(ts: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, s}:
      s

def drop(n: Nat, ts: +List<B.Tile>) -> +List<B.Tile>:
  match n:
    case 0n:
      ts
    case 1n+k:
      drop(k, tl(ts))

def set_or(s: Maybe<&2, Maybe<&2, M.Item>>, i: Maybe<&2, M.Item>) -> Maybe<&2, M.Item>:
  match s:
    case None{}:
      i
    case Some{j}:
      j

# The clean copy of the print ts at 0, 0.
def clean(plan: +List<Slot>, +ts: +List<B.Tile>) -> +List<B.Tile>:
  match plan:
    case Nil{}:
      Nil{}
    case Con{Slot{b, x, y, set, to}, p}:
      B.Tile{b, x, y, turn(ts), set_or(set, store(ts)), to, Nil{}} <> clean(p, tl(ts))

# The inlets of the design with the rates of these.
def rate_of(vs: +List<P.Inlet>) -> Rate.Rate:
  match vs:
    case Nil{}:
      Rate.Rate{0n, 0n}
    case Con{P.Inlet{x, y, from, item, rate}, r}:
      rate

def more(vs: +List<P.Inlet>) -> +List<P.Inlet>:
  match vs:
    case Nil{}:
      Nil{}
    case Con{v, r}:
      r

def own(ins: +List<P.Inlet>, +vs: +List<P.Inlet>) -> +List<P.Inlet>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{P.Inlet{x, y, from, item, rate}, r}:
      P.Inlet{x, y, from, item, rate_of(vs)} <> own(r, more(vs))

# ---- Power ----

# Smelters and linked phase conveyors have to have power.
def needs(s: Slot) -> Bool:
  match s:
    case Slot{B.Smelter{}, x, y, set, to}:
      True{}
    case Slot{b, x, y, set, Some{k}}:
      True{}
    case Slot{b, x, y, set, None{}}:
      False{}

def on_of(on: +List<Bool>) -> Bool:
  match on:
    case Nil{}:
      False{}
    case Con{b, r}:
      b

def on_more(on: +List<Bool>) -> +List<Bool>:
  match on:
    case Nil{}:
      Nil{}
    case Con{b, r}:
      r

def on_drop(n: Nat, on: +List<Bool>) -> +List<Bool>:
  match n:
    case 0n:
      on
    case 1n+k:
      on_drop(k, on_more(on))

# The power on, with those lit.
def lit(plan: +List<Slot>, +on: +List<Bool>) -> +List<Bool>:
  match plan:
    case Nil{}:
      on
    case Con{s, p}:
      (needs(s) || on_of(on)) <> lit(p, on_more(on))

# ---- What is shown of each design by its run ----

def luck() -> B.Luck:
  B.Luck{Nil{}, Nil{}}

def copy(+plan: +List<Slot>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>) -> B.Design:
  B.Design{B.Layout{w, h, clean(plan, ts)}, ins, outs, Nil{}}

# In every print built to the plan coal or sand comes to lie behind an outlet.
def Runs(+plan: +List<Slot>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Type:
  @+w:Nat -> @+h:Nat -> @+ts:+List<B.Tile> -> @+on:+List<Bool> -> W.Soaks(K.fresh(copy(plan, ins, outs, w, h, ts), lit(plan, on), luck()))

def Calm(+plan: +List<Slot>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Type:
  @+w:Nat -> @+h:Nat -> @+ts:+List<B.Tile> -> M.Yes(S.calm(copy(plan, ins, outs, w, h, ts)))
