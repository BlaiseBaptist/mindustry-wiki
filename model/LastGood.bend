import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastBright.bend as BR
import ./LastCheck.bend as V
import ./LastHeld.bend as HE
import ./LastInlets.bend as IN
import ./LastLone.bend as LO
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastShape.bend as N
import ./LastStep.bend as E
import ./LastTap.bend as TP
import ./LastStripTrail.bend as Q
import ./LastView.bend as W
import ./LastWorks.bend as WO
import ./Law.bend as L
import ./Machine.bend as M
import ./OneInlet.bend as OI
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./TapGiven.bend as TG

# What the case trees ask of the view of a print beside the walks (LastCheck.good) holds.

def bit_most(b: Bool) -> M.Yes(Nat.is_le(K.bit(b), 1n)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def one_view(+i: K.Item, +rw: M.Yes(K.raw(i)), +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +one: {B.inlets_of(ins, W.item_of(i)) == 1n : Nat}) -> M.Yes(Nat.is_le(V.inlets(E.view(N.env(t, tiles, ins, outs)), i), 1n)):
  +v = {N.env(t, tiles, ins, outs) : E.Env}
  +b = {IN.on(G.cells_of(N.frame(t)), IN.pick(ins, W.item_of(i)), N.left_of(tiles), N.low_of(tiles)) : Bool}
  A.le_trans(V.inlets(E.view(v), i), K.bit(b), 1n, IN.count(G.cells_of(N.frame(t)), i, rw, N.frame(t), N.left_of(tiles), N.low_of(tiles), E.site(v), E.own(v), ins, outs, one, IN.cells_once(t)), bit_most(b))

def tame(m: Nat, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +grid: +List<Game.Link>, +sh: N.Shaped(t, tiles), +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +nt: {TG.tapped(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}) == False{} : Bool}, +le: M.Yes(Nat.is_le(m, 6n))) -> M.Yes(V.tame(N.foot(t), V.single(E.view(N.env(t, tiles, ins, outs))), m)):
  match m:
    case 0n:
      {==}
    case 1n++k:
      +f = {N.foot(t) : +List<K.Sides>}
      +ms = {V.single(E.view(N.env(t, tiles, ins, outs))) : +List<K.Mask>}
      +lt = {A.lt_of_succ_le(k, 6n, le) : M.Yes(Nat.is_lt(k, 6n))}
      M.joined(Bool.not(K.tapped(f, ms, k)) && Bool.not(K.lone(f, ms, k)), V.tame(f, ms, k), M.joined(Bool.not(K.tapped(f, ms, k)), Bool.not(K.lone(f, ms, k)),
          LO.yes_no(K.tapped(f, ms, k), +y => Z.both(TG.tapped(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), TP.tap_print(t, tiles, ins, outs, w, h, grid, sh, fa, la, k, lt, y), nt)), LO.lone_no(t, N.env(t, tiles, ins, outs), {==}, fa, la, k)),
        tame(k, t, tiles, ins, outs, w, h, grid, sh, fa, la, nt, A.le_trans(k, 1n+k, 6n, A.le_succ(k), le)))

def some(t: N.Ten, -tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -outs: +List<P.Outlet>) -> M.Yes(V.some(E.view(N.env(t, tiles, ins, outs)))):
  match t:
    case N.ASwap{}:
      {==}
    case N.BSwap{}:
      {==}
    case N.CSwap{}:
      {==}
    case N.BSpin{}:
      {==}
    case N.ASpin{}:
      {==}
    case N.ASame{}:
      {==}
    case N.BSame{}:
      {==}
    case N.CSame{}:
      {==}
    case N.BFlip{}:
      {==}
    case N.AFlip{}:
      {==}

def good(+t: N.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +n: Nat, +sh: N.Shaped(t, tiles), +al: C.All(tiles, ins, outs), +a: WO.Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +one: M.Yes(OI.single(B.Design{B.Layout{w, h, tiles}, ins, outs, grid})), +nt: {TG.tapped(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}) == False{} : Bool}) -> M.Yes(V.good(N.foot(t), BR.lamps(t), E.view(N.env(t, tiles, ins, outs)))):
  +v = {N.env(t, tiles, ins, outs) : E.Env}
  +g = {N.ground(t, tiles, ins, outs, al, sh) : Q.Ground(v, 1n+N.wide(t), 1n+N.high(t))}
  +fa = {Q.g_facts(v, 1n+N.wide(t), 1n+N.high(t), g) : E.Facts(v)}
  +la = {Q.g_laid(v, 1n+N.wide(t), 1n+N.high(t), g) : Z.Laid(v)}
  +vs = {E.view(v) : +List<V.View>}
  +f = {N.foot(t) : +List<K.Sides>}
  +b1 = {V.tame(f, V.single(vs), 6n) : Bool}
  +b2 = {V.bright(BR.lamps(t), V.single(vs), 4n) : Bool}
  +b3 = {Nat.is_le(V.inlets(vs, K.Coal{}), 1n) : Bool}
  +b4 = {Nat.is_le(V.inlets(vs, K.Sand{}), 1n) : Bool}
  +c1 = {Nat.is_eq(B.inlets_of(ins, M.Coal{}), 1n) : Bool}
  +c2 = {Nat.is_eq(B.inlets_of(ins, M.Sand{}), 1n) : Bool}
  M.joined(V.some(vs), (b1 && b2) && (b3 && b4), some(t, tiles, ins, outs), M.joined(b1 && b2, b3 && b4,
    M.joined(b1, b2, tame(6n, t, tiles, ins, outs, w, h, grid, sh, fa, la, nt, {==}), BR.bright(4n, t, tiles, ins, outs, w, h, grid, q, n, a, fa, la, sh, {==})),
    M.joined(b3, b4, one_view(K.Coal{}, {==}, t, tiles, ins, outs, C.nat_true(B.inlets_of(ins, M.Coal{}), 1n, M.left(c1, c2, one))), one_view(K.Sand{}, {==}, t, tiles, ins, outs, C.nat_true(B.inlets_of(ins, M.Sand{}), 1n, M.right(c1, c2, one))))))

