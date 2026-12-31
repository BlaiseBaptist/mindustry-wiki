import Base
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastBoarded.bend as BO
import ./LastBright.bend as BR
import ./LastCheck.bend as V
import ./LastClean.bend as CN
import ./LastFits.bend as Fi
import ./LastGood.bend as GO
import ./LastShape.bend as N
import ./LastSort.bend as S
import ./LastStep.bend as E
import ./LastStrip.bend as Q
import ./LastViewsA.bend as DA
import ./LastViewsAAll.bend as VA
import ./LastViewsB.bend as DB
import ./LastViewsBAll.bend as VB
import ./LastViewsC.bend as DC
import ./LastViewsCAll.bend as VC
import ./LastWorks.bend as WO
import ./Machine.bend as M
import ./OneInlet.bend as OI
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./TapGiven.bend as TG

# The view of a print that serves four needed smelters is on a short list: one kind of block on each of the six free tiles
# and one port on each of their outer sides, 336 views for drawing B, 48 for C, none for A.

# The list for each of the ten drawings.
def boxes(t: N.Ten) -> +List<+List<K.Mask>>:
  match t:
    case N.ASwap{}:
      DA.boxes()
    case N.BSwap{}:
      DB.boxes()
    case N.CSwap{}:
      DC.boxes()
    case N.BSpin{}:
      DB.boxes()
    case N.ASpin{}:
      DA.boxes()
    case N.ASame{}:
      DA.boxes()
    case N.BSame{}:
      DB.boxes()
    case N.CSame{}:
      DC.boxes()
    case N.BFlip{}:
      DB.boxes()
    case N.AFlip{}:
      DA.boxes()

def listed(t: N.Ten, +vs: +List<V.View>, +fit: V.Fits(vs, Fi.full(t)), +go: M.Yes(V.good(N.foot(t), BR.lamps(t), vs)), y: S.Both(N.foot(t), vs)) -> V.Boxed(vs, boxes(t)):
  match t:
    case N.ASwap{}:
      VA.listed(vs, fit, go, y)
    case N.BSwap{}:
      VB.listed(vs, fit, go, y)
    case N.CSwap{}:
      VC.listed(vs, fit, go, y)
    case N.BSpin{}:
      VB.listed(vs, fit, go, y)
    case N.ASpin{}:
      VA.listed(vs, fit, go, y)
    case N.ASame{}:
      VA.listed(vs, fit, go, y)
    case N.BSame{}:
      VB.listed(vs, fit, go, y)
    case N.CSame{}:
      VC.listed(vs, fit, go, y)
    case N.BFlip{}:
      VB.listed(vs, fit, go, y)
    case N.AFlip{}:
      VA.listed(vs, fit, go, y)

def feeds(+t: N.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +n: Nat, +sh: N.Shaped(t, tiles), +al: C.All(tiles, ins, outs), +a: WO.Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n)) -> S.Feeds(N.foot(t), E.view(N.env(t, tiles, ins, outs))):
  +i => +no => +rw => +lt => CN.works(q, n, t, w, h, tiles, ins, outs, grid, sh, al, a, i, no, lt)

# A shaped print that serves four needed smelters, with one inlet for coal and one for sand and no tap: its view is on the list.
law listed_view:
  for +t: N.Ten
  for +w: Nat
  for +h: Nat
  for +tiles: +List<B.Tile>
  for +ins: +List<P.Inlet>
  for +outs: +List<P.Outlet>
  for +grid: +List<Game.Link>
  for +q: Rate.Request
  for +n: Nat
  for +sh: N.Shaped(t, tiles)
  for +al: C.All(tiles, ins, outs)
  for +a: WO.Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n)
  for +one: M.Yes(OI.single(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))
  for +nt: {TG.tapped(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}) == False{} : Bool}
  V.Boxed(E.view(N.env(t, tiles, ins, outs)), boxes(t))

def listed_view(t, w, h, tiles, ins, outs, grid, q, n, sh, al, a, one, nt):
  +v = {N.env(t, tiles, ins, outs) : E.Env}
  +g = {N.ground(t, tiles, ins, outs, al, sh) : Q.Ground(v, 1n+N.wide(t), 1n+N.high(t))}
  listed(t, E.view(v), BO.fits(t, tiles, ins, outs, g, C.world(tiles, ins, outs, al)), GO.good(t, w, h, tiles, ins, outs, grid, q, n, sh, al, a, one, nt),
    (WO.works(q, n, t, w, h, tiles, ins, outs, grid, sh, al, a), feeds(t, w, h, tiles, ins, outs, grid, q, n, sh, al, a)))
