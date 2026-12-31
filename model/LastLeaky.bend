import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastBoarded.bend as BO
import ./LastBright.bend as BR
import ./LastCheck.bend as V
import ./LastFits.bend as Fi
import ./LastGood.bend as GO
import ./LastShape.bend as N
import ./LastStep.bend as E
import ./LastStripTrail.bend as Q
import ./LastTreesAAll.bend as TA
import ./LastTreesBAll.bend as TB
import ./LastTreesCAll.bend as TC
import ./LastView.bend as W
import ./LastWorks.bend as WO
import ./Law.bend as L
import ./Machine.bend as M
import ./OneInlet.bend as OI
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./TapGiven.bend as TG

# The view of the print is one that the trees close: coal or sand has a trail from its inlet to an outlet.

def closed(t: N.Ten, +vs: +List<V.View>, +fit: V.Fits(vs, Fi.full(t)), +go: M.Yes(V.good(N.foot(t), BR.lamps(t), vs)), w1: V.Works(N.foot(t), vs), w2: V.Works(N.foot(t), vs), w3: V.Works(N.foot(t), vs)) -> V.Leaky(N.foot(t), vs):
  match t:
    case N.ASwap{}:
      TA.closed(vs, fit, go, w1, w2, w3)
    case N.BSwap{}:
      TB.closed(vs, fit, go, w1, w2, w3)
    case N.CSwap{}:
      TC.closed(vs, fit, go, w1, w2, w3)
    case N.BSpin{}:
      TB.closed(vs, fit, go, w1, w2, w3)
    case N.ASpin{}:
      TA.closed(vs, fit, go, w1, w2, w3)
    case N.ASame{}:
      TA.closed(vs, fit, go, w1, w2, w3)
    case N.BSame{}:
      TB.closed(vs, fit, go, w1, w2, w3)
    case N.CSame{}:
      TC.closed(vs, fit, go, w1, w2, w3)
    case N.BFlip{}:
      TB.closed(vs, fit, go, w1, w2, w3)
    case N.AFlip{}:
      TA.closed(vs, fit, go, w1, w2, w3)

# A shaped print that serves four needed smelters, with one inlet for coal and one for sand and no tap, has a trail on the
# strip: coal or sand goes from its inlet to an outlet.
def leaky(+t: N.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +n: Nat, +sh: N.Shaped(t, tiles), +al: C.All(tiles, ins, outs), +a: WO.Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +one: M.Yes(OI.single(B.Design{B.Layout{w, h, tiles}, ins, outs, grid})), +nt: {TG.tapped(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}) == False{} : Bool}) -> V.Leaky(N.foot(t), E.view(N.env(t, tiles, ins, outs))):
  +v = {N.env(t, tiles, ins, outs) : E.Env}
  +g = {N.ground(t, tiles, ins, outs, al, sh) : Q.Ground(v, 1n+N.wide(t), 1n+N.high(t))}
  closed(t, E.view(v), BO.fits(t, tiles, ins, outs, g, C.world(tiles, ins, outs, al)), GO.good(t, w, h, tiles, ins, outs, grid, q, n, sh, al, a, one, nt),
    WO.works(q, n, t, w, h, tiles, ins, outs, grid, sh, al, a), WO.works(q, n, t, w, h, tiles, ins, outs, grid, sh, al, a), WO.works(q, n, t, w, h, tiles, ins, outs, grid, sh, al, a))
