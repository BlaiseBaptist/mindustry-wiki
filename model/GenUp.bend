import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Rate.bend as R

# The claim about one print from which the official law (GenLaw.works) follows
# for every request: AnyUp.AnyUp for any recipe and any number of inlets. Only
# statements here, nothing is proved.

# A print, its area and its cost. The rates at the inlets of base don't matter.
type Print is Data:
  Print{area: Nat, cost: Nat, base: G.Design}

def base_of(p: Print) -> G.Design:
  match p:
    case Print{area, cost, base}:
      base

def positive(r: R.Rate) -> Data:
  M.Yes(Nat.is_lt(0n, R.num(r)))

# One copy that is asked for r of the goal a second.
def asks(+rec: G.Recipe, +r: R.Rate) -> L.Request:
  L.Request{rec, r, Nil{}}

# What the block at an inlet carries.
def carried(s: Maybe<&2, G.Spot>) -> R.Rate:
  match s:
    case None{}:
      R.Rate{0n, 0n}
    case Some{G.Spot{k, G.Tile{b, x, y, rot, item, to, links}}}:
      L.carries(b)

# rs: one rate for each inlet, at least what r uses of its item and at most what
# its block carries. This is for prints with one inlet for each item.
def Enough(ins: +List<G.Inlet>, +rs: +List<R.Rate>, +rec: G.Recipe, +r: R.Rate, +tiles: +List<G.Tile>) -> Data:
  match ins rs:
    case Nil{} Nil{}:
      Unit
    case Con{G.Inlet{+x, +y, from, +item, old}, rest} Con{+c, more}:
      M.Both(M.Both(R.Le(L.use(asks(rec, r), item), c), R.Le(c, carried(G.find(tiles, 0n, x, y)))), Enough(rest, more, rec, r, tiles))
    case _ _:
      {True{} == False{} : Bool}

# The start of a print whose inlets are connected for the rates rs.
def begin(+rec: G.Recipe, +p: Print, +rs: +List<R.Rate>, +t: M.Timing, +l: B.Luck) -> G.Live:
  L.start(G.Job{rec, L.supplied(base_of(p), rs), t, l})

# The print keeps up at every rate r up to top. rs: what the inlets are connected
# for. gs: what they guarantee. For all arrivals that keep the guarantee the
# goal under Nominal timing, and under Float the goal or the makers' work (as
# GenLaw.Floats says), are never behind by more than one constant.
def AnyUp(+rec: G.Recipe, +p: Print, +top: R.Rate) -> Type:
  @+r:R.Rate -> @+some:positive(r) -> @+le:R.Le(r, top) ->
    @+rs:+List<R.Rate> -> @+h:Enough(L.inlets(base_of(p)), rs, rec, r, G.tiles_of(base_of(p))) ->
    @+gs:+List<R.Rate> -> @+g:Enough(L.inlets(base_of(p)), gs, rec, r, G.tiles_of(base_of(p))) ->
    @+fit:M.Yes(L.suits(L.inlets(L.supplied(base_of(p), rs)), L.inlets(L.supplied(base_of(p), gs)))) -> @+l:B.Luck ->
      L.Steady(rec, r, 1n, L.asked(L.supplied(base_of(p), gs)), begin(rec, p, rs, M.Nominal{}, l), begin(rec, p, rs, M.Float{}, l))
