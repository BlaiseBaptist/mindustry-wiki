import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorGround.bend as U
import ./FloorLimit.bend as Li
import ./FloorMade.bend as D
import ./FloorPrint.bend as P
import ./FloorRim.bend as Ri
import ./FloorRoom.bend as Q
import ./FloorDoors.bend as Dr
import ./FloorRows.bend as Rows
import ./FloorSite.bend as V
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as To
import ./Game.bend as Game
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Wr
import ./Machine.bend as M
import ./PlastScan.bend as Sc
import ./Ports.bend as Po
import ./Rate.bend as R
import ./Timing.bend as T

# HOW MANY TILES A PRINT WITH PIPES NEEDS. The item part alone (FloorTable) may fit in a
# 2x3, one belt beside a compressor and a node. The oil needs a pipe of its own, and that
# makes 2x4 the least box for one (piped). With it the limits for plastanium, for any
# number of compressors: plast_size, plast_floor.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- The pipes as tiles ----

# The tiles of the print, the pipes first.
def all(ps: +List<W.Pipes>, ts: +List<G.Tile>) -> +List<G.Tile>:
  V.app(W.feet(ps), ts)

def shift_app(a: +List<G.Tile>, +b: +List<G.Tile>) -> {G.shift(V.app(a, b)) == V.app(G.shift(a), G.shift(b)) : +List<G.Tile>}:
  match a:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, r}:
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => G.Tile{k, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)} <> z, G.shift(V.app(r, b)), V.app(G.shift(r), G.shift(b)), shift_app(r, b))

def app_app(a: +List<G.Tile>, +b: +List<G.Tile>, +c: +List<G.Tile>) -> {V.app(V.app(a, b), c) == V.app(a, V.app(b, c)) : +List<G.Tile>}:
  match a:
    case Nil{}:
      {==}
    case Con{+t, r}:
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => t <> z, V.app(V.app(r, b), c), V.app(r, V.app(b, c)), app_app(r, b, c))

def lie(ps: +List<W.Pipes>, +ts: +List<G.Tile>, +b: B.Bounds, +h: Yes(U.all_in(ts, b))) -> Yes(U.all_in(all(ps, ts), W.around_all(ps, b))):
  match ps:
    case Nil{}:
      h
    case Con{W.Laid{+k, +x, +y, +rot, +to}, +r}:
      +c = {W.around_all(r, b) : B.Bounds}
      +s = {G.size(W.foot_block(k)) : Nat}
      Q.and_i(U.within(B.widen(c, x, y, s), x, y, s), U.all_in(all(r, ts), B.widen(c, x, y, s)), U.within_new(c, x, y, s), U.all_wider(all(r, ts), c, x, y, s, lie(r, ts, b, h)))

# No pipe is a machine.
def feet_off(ps: +List<W.Pipes>, +ts: +List<G.Tile>, +ex: +List<G.Tile>, +b: B.Bounds) -> {U.picked(all(ps, ts), U.Fed{}, ex, b) == U.picked(ts, U.Fed{}, ex, b) : +List<Q.Sq>}:
  match ps:
    case Nil{}:
      {==}
    case Con{W.Laid{k, +x, +y, +rot, +to}, +r}:
      match k:
        case W.Box{}:
          feet_off(r, ts, ex, b)
        case W.Tank{}:
          feet_off(r, ts, ex, b)
        case W.Conduit{}:
          feet_off(r, ts, ex, b)
        case W.Pulse{}:
          feet_off(r, ts, ex, b)
        case W.Plated{}:
          feet_off(r, ts, ex, b)
        case W.Hub{}:
          feet_off(r, ts, ex, b)
        case W.Cross{}:
          feet_off(r, ts, ex, b)
        case W.Near{}:
          feet_off(r, ts, ex, b)
        case W.Far{}:
          feet_off(r, ts, ex, b)

# ---- Their tiles count ----

def nodes(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +b: B.Bounds) -> Nat:
  Q.area(U.picked(ts, U.Nodes{}, ex, b))

def ports(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +b: B.Bounds) -> Nat:
  Q.area(U.picked(ts, U.Ports{}, ex, b))

def one_more(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +h: T.Le(Nat.add(a, b), Nat.add(c, d))) -> T.Le(Nat.add(a, b), Nat.add(Nat.add(1n, c), d)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [a, b, c, d], (h, Unit{}), {==})

def four_more(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +h: T.Le(Nat.add(a, b), Nat.add(c, d))) -> T.Le(Nat.add(a, b), Nat.add(Nat.add(4n, c), d)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{4n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [a, b, c, d], (h, Unit{}), {==})

def nine_more(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +h: T.Le(Nat.add(a, b), Nat.add(c, d))) -> T.Le(Nat.add(a, b), Nat.add(c, Nat.add(9n, d))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.K{9n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [a, b, c, d], (h, Unit{}), {==})

def flat(b: B.Bounds, +k: G.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +r: +List<Q.Sq>) -> {Q.area(U.sq(b, G.Tile{k, x, y, rot, None{}, None{}, []}) <> r) == Nat.add(Nat.mul(G.size(k), G.size(k)), Q.area(r)) : Nat}:
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      {==}

def no_less(ps: +List<W.Pipes>, +ts: +List<G.Tile>, +ex: +List<G.Tile>, +b: B.Bounds) -> Le(Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(nodes(all(ps, ts), ex, b), ports(all(ps, ts), ex, b))):
  match ps:
    case Nil{}:
      A.le_refl(Nat.add(nodes(ts, ex, b), ports(ts, ex, b)))
    case Con{W.Laid{k, +x, +y, +rot, +to}, +r}:
      match k:
        case W.Box{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Large{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(4n, nodes(all(r, ts), ex, b)), flat(b, G.Large{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); four_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Tank{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Driver{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Ports{}, ex, b)), Nat.add(9n, ports(all(r, ts), ex, b)), flat(b, G.Driver{}, x, y, rot, U.picked(all(r, ts), U.Ports{}, ex, b))) : Le(Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(nodes(all(r, ts), ex, b), _)); nine_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Conduit{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); one_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Pulse{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); one_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Plated{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); one_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Hub{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); one_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Cross{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); one_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Near{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); one_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Far{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); one_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))

def first_more(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +h: T.Le(Nat.add(a, b), Nat.add(c, d))) -> T.Le(Nat.add(1n, Nat.add(a, b)), Nat.add(Nat.add(1n, c), d)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [a, b, c, d], (h, Unit{}), {==})

def first_four(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +h: T.Le(Nat.add(a, b), Nat.add(c, d))) -> T.Le(Nat.add(1n, Nat.add(a, b)), Nat.add(Nat.add(4n, c), d)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Plus{T.K{4n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [a, b, c, d], (h, Unit{}), {==})

def first_nine(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +h: T.Le(Nat.add(a, b), Nat.add(c, d))) -> T.Le(Nat.add(1n, Nat.add(a, b)), Nat.add(c, Nat.add(9n, d))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.K{9n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [a, b, c, d], (h, Unit{}), {==})

def some_pipe(ps: +List<W.Pipes>) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      True{}

# With a pipe there is a tile more.
def pipe_more(ps: +List<W.Pipes>, +ts: +List<G.Tile>, +ex: +List<G.Tile>, +b: B.Bounds, one: Yes(some_pipe(ps))) -> Le(1n+Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(nodes(all(ps, ts), ex, b), ports(all(ps, ts), ex, b))):
  match ps:
    case Nil{}:
      Empty.absurd(Le(1n+Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(nodes(ts, ex, b), ports(ts, ex, b))), M.clash(one))
    case Con{W.Laid{k, +x, +y, +rot, +to}, +r}:
      match k:
        case W.Box{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Large{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(4n, nodes(all(r, ts), ex, b)), flat(b, G.Large{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(1n+Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); first_four(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Tank{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Driver{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Ports{}, ex, b)), Nat.add(9n, ports(all(r, ts), ex, b)), flat(b, G.Driver{}, x, y, rot, U.picked(all(r, ts), U.Ports{}, ex, b))) : Le(1n+Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(nodes(all(r, ts), ex, b), _)); first_nine(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Conduit{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(1n+Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); first_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Pulse{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(1n+Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); first_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Plated{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(1n+Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); first_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Hub{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(1n+Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); first_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Cross{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(1n+Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); first_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Near{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(1n+Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); first_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))
        case W.Far{}:
          (%Equal.sym(Nat, Q.area(U.sq(b, G.Tile{G.Node{}, x, y, rot, None{}, None{}, []}) <> U.picked(all(r, ts), U.Nodes{}, ex, b)), Nat.add(1n, nodes(all(r, ts), ex, b)), flat(b, G.Node{}, x, y, rot, U.picked(all(r, ts), U.Nodes{}, ex, b))) : Le(1n+Nat.add(nodes(ts, ex, b), ports(ts, ex, b)), Nat.add(_, ports(all(r, ts), ex, b))); first_more(nodes(ts, ex, b), ports(ts, ex, b), nodes(all(r, ts), ex, b), ports(all(r, ts), ex, b), no_less(r, ts, ex, b)))

# ---- Squares ----

def join_area(a: +List<Q.Sq>, +c: +List<Q.Sq>) -> {Q.area(Q.join(a, c)) == Nat.add(Q.area(a), Q.area(c)) : Nat}:
  match a:
    case Nil{}:
      {==}
    case Con{Q.Sq{x, y, +s}, r}:
      Equal.trans(Nat, Nat.add(Nat.mul(s, s), Q.area(Q.join(r, c))), Nat.add(Nat.mul(s, s), Nat.add(Q.area(r), Q.area(c))), Nat.add(Nat.add(Nat.mul(s, s), Q.area(r)), Q.area(c)),
        Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(s, s), z), Q.area(Q.join(r, c)), Nat.add(Q.area(r), Q.area(c)), join_area(r, c)),
        Equal.sym(Nat, Nat.add(Nat.add(Nat.mul(s, s), Q.area(r)), Q.area(c)), Nat.add(Nat.mul(s, s), Nat.add(Q.area(r), Q.area(c))), A.add_assoc(Nat.mul(s, s), Q.area(r), Q.area(c))))

def len_squares(gs: +List<To.Cell>, +s: Nat) -> {Q.len(To.squares(gs, s)) == To.len(gs) : Nat}:
  match gs:
    case Nil{}:
      {==}
    case Con{g, r}:
      Equal.cong(Nat, Nat, z => 1n+z, Q.len(To.squares(r, s)), To.len(r), len_squares(r, s))

def side_same(b: B.Bounds, c: B.Bounds, t: G.Tile, +r: +List<Q.Sq>, +q: +List<Q.Sq>, e: {Q.area(r) == Q.area(q) : Nat}) -> {Q.area(U.sq(b, t) <> r) == Q.area(U.sq(c, t) <> q) : Nat}:
  match b c t:
    case B.Bounds{x0, y0, x1, y1} B.Bounds{p0, q0, p1, q1} G.Tile{+k, x, y, rot, item, to, links}:
      Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(G.size(k), G.size(k)), z), Q.area(r), Q.area(q), e)

def add_same(yes: Bool, +b: B.Bounds, +c: B.Bounds, +t: G.Tile, +r: +List<Q.Sq>, +q: +List<Q.Sq>, e: {Q.area(r) == Q.area(q) : Nat}) -> {Q.area(U.add_if(yes, U.sq(b, t), r)) == Q.area(U.add_if(yes, U.sq(c, t), q)) : Nat}:
  match yes:
    case True{}:
      side_same(b, c, t, r, q, e)
    case False{}:
      e

# How much the tiles of a kind take is the same from any corner.
def area_same(ts: +List<G.Tile>, +k: U.Sort, +ex: +List<G.Tile>, +b: B.Bounds, +c: B.Bounds) -> {Q.area(U.picked(ts, k, ex, b)) == Q.area(U.picked(ts, k, ex, c)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      add_same(U.takes(k, t, ex), b, c, t, U.picked(r, k, ex, b), U.picked(r, k, ex, c), area_same(r, k, ex, b, c))

def gate_area(outs: +List<Po.Outlet>, +b: B.Bounds, +os: +List<Q.Sq>, s: Yes(B.some_outlet(outs)), g: Yes(P.out_gates(outs, b, os))) -> Le(1n, Q.area(os)):
  match outs:
    case Nil{}:
      Empty.absurd(Le(1n, Q.area(os)), M.clash(s))
    case Con{Po.Outlet{+x, +y, +dir}, +r}:
      To.held_area(os, Ri.cell(b, x, y), Q.and_r(B.looks_out(b, x, y, dir), To.held(os, Ri.cell(b, x, y)), Q.and_l(P.gate(b, os, x, y, dir), P.out_gates(r, b, os), g)))

# ---- The least box ----

def three(+a: Nat, +c: Nat, +d: Nat, +h: T.Le(1n, a), +i: T.Le(1n, c), +j: T.Le(Nat.add(1n, Nat.add(a, c)), d)) -> T.Le(3n, d):
  T.lin(T.Claim{T.K{3n}, T.V{0n}}, [T.Claim{T.K{1n}, T.V{1n}}, T.Claim{T.K{1n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{0n}}], [d, a, c], (h, (i, (j, Unit{}))), {==})

# With a pipe, a design in which 1+n machines of side 1+u touch a carrying block takes
# as many tiles as those machines and three more need.
law piped:
  for q: L.Request
  for d: G.Design
  for +ps: +List<W.Pipes>
  for +u: Nat
  for +n: Nat
  for +a: Nat
  for +c: Q.None_below(a, u, 1n+n, 3n)
  for +z: Yes(Li.alike(G.makers_of(L.recipe_of(q)), 1n+u, True{}))
  for +h: Yes(L.legal(d, q))
  for +m: Yes(Nat.is_le(1n+n, V.touched(d)))
  for +some: Yes(some_pipe(ps))
  for +free: Yes(G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), G.places_of(G.site(d)))))
  Le(a, F.area_of(W.around_all(ps, L.bounds(G.tiles_of(d)))))

def piped(q, d, ps, u, n, a, c, z, h, m, some, free):
  match q d:
    case L.Request{+rr, +ww, +bb} G.Design{G.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +q = {L.Request{rr, ww, bb} : L.Request}
      +d = {G.Design{G.Layout{lw, lh, ts}, ins, outs, grid} : G.Design}
      +b = {L.bounds(ts) : B.Bounds}
      +e = {W.around_all(ps, b) : B.Bounds}
      +ex = {V.app(G.shift(ts), V.around(ins, outs, G.shift(ts))) : +List<G.Tile>}
      +fs = {U.picked(ts, U.Fed{}, ex, e) : +List<Q.Sq>}
      +ns = {U.picked(all(ps, ts), U.Nodes{}, ex, e) : +List<Q.Sq>}
      +os = {U.picked(all(ps, ts), U.Ports{}, ex, e) : +List<Q.Sq>}
      +gs = {Li.spots(ts, ex, b) : +List<To.Cell>}
      +ge = {Li.spots(ts, ex, e) : +List<To.Cell>}
      +i = {U.in_bounds(ts) : Yes(U.all_in(ts, b))}
      +j = {lie(ps, ts, b, i) : Yes(U.all_in(all(ps, ts), e))}
      +kp = {L.all_known(ts, rr) && G.placed(d) : Bool}
      +po = {L.ports_ok(d, q) : Bool}
      +su = {L.supplied_ok(G.kinds_of(rr), 0n, ins, q) : Bool}
      +k = {M.left(L.all_known(ts, rr), G.placed(d), M.left(kp, po && su, h)) : Yes(L.all_known(ts, rr))}
      +p0 = {M.left(po, su, M.right(kp, po && su, h)) : Yes(po)}
      +c7 = {Po.distinct(grid) && L.all_nodes(grid, ts) : Bool}
      +c6 = {B.some_link(grid) || Bool.not(L.needs_power(ts)) : Bool}
      +c5 = {L.outlets_ok(outs, ts, b) : Bool}
      +c4 = {L.inlets_ok(ins, rr, ts, b) : Bool}
      +c3 = {B.some_outlet(outs) : Bool}
      +c2 = {Nat.is_lt(0n, L.makers(ts)) : Bool}
      +p1 = {M.right(B.box_ok(b), c2 && (c3 && (c4 && (c5 && (c6 && c7)))), p0) : Yes(c2 && (c3 && (c4 && (c5 && (c6 && c7)))))}
      +p2 = {M.right(c2, c3 && (c4 && (c5 && (c6 && c7))), p1) : Yes(c3 && (c4 && (c5 && (c6 && c7))))}
      +p3 = {M.right(c3, c4 && (c5 && (c6 && c7)), p2) : Yes(c4 && (c5 && (c6 && c7)))}
      +p4 = {M.right(c4, c5 && (c6 && c7), p3) : Yes(c5 && (c6 && c7))}
      +p5 = {M.right(c5, c6 && c7, p4) : Yes(c6 && c7)}
      +nd = {M.right(Po.distinct(grid), L.all_nodes(grid, ts), M.right(c6, c7, p5)) : Yes(L.all_nodes(grid, ts))}
      +ln = {(%Li.counted(ts, ex, b) : Yes(Nat.is_le(1n+n, _)); m) : Yes(Nat.is_le(1n+n, To.len(gs)))}
      +le = {(%Li.counted(ts, ex, e) : Yes(Nat.is_le(1n+n, _)); m) : Yes(Nat.is_le(1n+n, To.len(ge)))}
      +tp = {Li.has_tap(True{}, L.needs_power(ts), grid, ts, ex, b, i, Li.some_power(ts, ex, b, rr, 1n+u, True{}, z, k, A.lt_of_succ_le(0n, To.len(gs), A.le_trans(1n, 1n+n, To.len(gs), A.zero_le(n), ln))), M.left(c6, c7, p5), nd) : Yes(Bool.or(Bool.not(True{}), To.held(U.picked(ts, U.Nodes{}, ex, b), Li.tap_at(grid, b))))}
      +an = {(%area_same(ts, U.Nodes{}, ex, b, e) : Le(1n, _); Li.node_area(True{}, U.picked(ts, U.Nodes{}, ex, b), Li.tap_at(grid, b), tp)) : Le(1n, nodes(ts, ex, e))}
      +ao = {(%area_same(ts, U.Ports{}, ex, b, e) : Le(1n, _); gate_area(outs, b, U.picked(ts, U.Ports{}, ex, b), M.left(c3, c4 && (c5 && (c6 && c7)), p2), P.out_gates_ok(outs, ts, ex, b, i, M.left(c5, c6 && c7, p4)))) : Le(1n, ports(ts, ex, e))}
      +more = {(%Equal.sym(Nat, Q.area(Q.join(ns, os)), Nat.add(Q.area(ns), Q.area(os)), join_area(ns, os)) : Le(3n, _);
        three(nodes(ts, ex, e), ports(ts, ex, e), Nat.add(Q.area(ns), Q.area(os)), an, ao, pipe_more(ps, ts, ex, e, some))) : Le(3n, Q.area(Q.join(ns, os)))}
      +sf = {G.shift(W.feet(ps)) : +List<G.Tile>}
      +fr = {(%Equal.sym(+List<G.Tile>, G.shift(V.app(W.feet(ps), ts)), V.app(sf, G.shift(ts)), shift_app(W.feet(ps), ts)) : Yes(G.apart(_));
        Li.apart_app(V.app(sf, G.shift(ts)), V.around(ins, outs, G.shift(ts)),
          (%Equal.sym(+List<G.Tile>, V.app(V.app(sf, G.shift(ts)), V.around(ins, outs, G.shift(ts))), V.app(sf, ex), app_app(sf, G.shift(ts), V.around(ins, outs, G.shift(ts)))) : Yes(G.apart(_)); free))) : Yes(G.apart(G.shift(all(ps, ts))))}
      +ap = {(%feet_off(ps, ts, ex, e) : Yes(Q.apart(Q.join(_, Q.join(ns, os)))); U.print_apart(e, all(ps, ts), ex, j, fr)) : Yes(Q.apart(Q.join(fs, Q.join(ns, os))))}
      +lf = {(%feet_off(ps, ts, ex, e) : Yes(Q.inside(_, U.wide(e), U.high(e))); U.picked_lies(all(ps, ts), U.Fed{}, ex, e, j)) : Yes(Q.inside(fs, U.wide(e), U.high(e)))}
      +li = {U.join_lies(fs, Q.join(ns, os), U.wide(e), U.high(e), lf, U.join_lies(ns, os, U.wide(e), U.high(e), U.picked_lies(all(ps, ts), U.Nodes{}, ex, e, j), U.picked_lies(all(ps, ts), U.Ports{}, ex, e, j))) : Yes(Q.inside(Q.join(fs, Q.join(ns, os)), U.wide(e), U.high(e)))}
      +sm = {Li.same_squares(ts, ex, e, rr, 1n+u, True{}, z, k) : {fs == To.squares(ge, 1n+u) : +List<Q.Sq>}}
      %Ta.area_same(e) : Le(a, _)
      Q.least(fs, Q.join(ns, os), U.wide(e), U.high(e), u, n, 3n, a, c, ap, li,
        (%Equal.sym(+List<Q.Sq>, fs, To.squares(ge, 1n+u), sm) : Yes(Q.all_side(_, 1n+u)); To.sides(ge, 1n+u)),
        (%Equal.sym(+List<Q.Sq>, fs, To.squares(ge, 1n+u), sm) : Yes(Nat.is_le(1n+n, Q.len(_))); (%Equal.sym(Nat, Q.len(To.squares(ge, 1n+u)), To.len(ge), len_squares(ge, 1n+u)) : Yes(Nat.is_le(1n+n, _)); le)), more)

# ---- Plastanium ----

# 2x2 with power: one plastanium in 60 ticks.
def compressor() -> FF.Orb:
  FF.Orb{1n, 1n, 60n, 536870912}

def dry_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit([6n, 12n, 16n, 20n, 26n, 30n], 1n, True{}, m)

# The least box for the work of m compressors.
def limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit([8n, 12n, 16n, 20n, 26n, 30n], 1n, True{}, m)

def limits() -> {[limit(1n), limit(2n), limit(3n), limit(4n), limit(5n), limit(6n), limit(7n), limit(8n)] == [8n, 12n, 16n, 20n, 26n, 30n, 31n, 35n] : +List<Nat>}:
  {==}

def single() -> Yes(X.single(Wr.plastanium(), compressor())):
  {==}

def even() -> Yes(O.even(compressor())):
  {==}

def clock() -> Yes(FF.clock(compressor())):
  {==}

def stepped() -> Yes(V.one_step(Wr.plastanium())):
  {==}

def same_kind() -> Yes(Li.alike(G.makers_of(Wr.plastanium()), 2n, True{})):
  {==}

# The item part alone: Ta.by_need, with the number of ports given as po.
def by_need(+m: Nat, +po: Nat, +pe: {po == 1n+Dr.len_of([0n]) : Nat}, +y: Yes(Ta.scanned([6n, 12n, 16n, 20n, 26n, 30n], To.Job{1n, True{}, po, False{}}, 1n)), +q: L.Request, +w: Yes(Nat.is_lt(0n, R.num(L.wanted_of(q)))),
  +iy: Yes(Dr.inputs([0n], L.recipe_of(q))), +z: Yes(Li.alike(G.makers_of(L.recipe_of(q)), 2n, True{})), +d: G.Design, +h: Yes(L.legal(d, q)), +p: Yes(Nat.is_lt(0n, m)), +t: Le(m, V.touched(d))) -> Le(Ta.limit([6n, 12n, 16n, 20n, 26n, 30n], 1n, True{}, m), Best.area(d)):
  Ta.by_need(m, [6n, 12n, 16n, 20n, 26n, 30n], [0n], q, w, iy, d, 1n, True{}, z, h, (%pe : Yes(Ta.scanned([6n, 12n, 16n, 20n, 26n, 30n], To.Job{1n, True{}, _, False{}}, 1n)); y), p, t)

# No source without a pipe.
def pipes_there(ps: +List<W.Pipes>, ss: +List<W.Source>, +tiles: +List<G.Tile>, +b: B.Bounds, h: Yes(W.drinks_ok(Wr.plastanium_drinks(), ss, ps, tiles, b))) -> Yes(some_pipe(ps)):
  match ps ss:
    case Nil{} Nil{}:
      h
    case Nil{} Con{W.Source{x, y, from, rate}, r}:
      h
    case Con{p, r} ss:
      {==}

def laid_out(d: G.Design, +ps: +List<W.Pipes>, +ss: +List<W.Source>, +b: B.Bounds, +h: Yes(W.in_order(d, ps, ss, Wr.plastanium_drinks(), b))) ->
    M.Both(Yes(G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), G.places_of(G.site(d))))), Yes(some_pipe(ps))):
  match d:
    case +d:
      +a = {B.box_ok(b) && W.ports_out(d, b) : Bool}
      +f = {G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), G.places_of(G.site(d)))) : Bool}
      +l = {W.links_ok(ps, ps) : Bool}
      +k = {W.drinks_ok(Wr.plastanium_drinks(), ss, ps, G.tiles_of(d), b) : Bool}
      +r = {M.right(a, (f && l) && k, h) : Yes((f && l) && k)}
      (M.left(f, l, M.left(f && l, k, r)), pipes_there(ps, ss, G.tiles_of(d), b, M.right(f && l, k, r)))

def by_count(m: Nat, +w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +ps: +List<W.Pipes>, +ss: +List<W.Source>, +h: Yes(L.legal(d, L.Request{Wr.plastanium(), w, bs})), +t: Le(m, V.touched(d)),
  +o: Yes(W.in_order(d, ps, ss, Wr.plastanium_drinks(), W.around_all(ps, L.bounds(G.tiles_of(d))))), x: Le(dry_limit(m), F.area_of(W.around_all(ps, L.bounds(G.tiles_of(d)))))) -> Le(limit(m), F.area_of(W.around_all(ps, L.bounds(G.tiles_of(d))))):
  match m:
    case 0n:
      x
    case 1n:
      +y = {laid_out(d, ps, ss, W.around_all(ps, L.bounds(G.tiles_of(d))), o) : M.Both(Yes(G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), G.places_of(G.site(d))))), Yes(some_pipe(ps)))}
      piped(L.Request{Wr.plastanium(), w, bs}, d, ps, 1n, 0n, 8n, {==}, same_kind(), h, t,
        M.snd(Yes(G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), G.places_of(G.site(d))))), Yes(some_pipe(ps)), y),
        M.fst(Yes(G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), G.places_of(G.site(d))))), Yes(some_pipe(ps)), y))
    case 2n+p:
      x

def size_go(+a: Nat, +p: Nat, +bs: +List<R.Rate>, +there: +List<R.Rate>, d: W.Wet, n: Nat, +want: Yes(Nat.is_lt(0n, a)), pn: Yes(Nat.is_lt(0n, n)), h: W.works(W.Order{L.Request{Wr.plastanium(), R.Rate{a, p}, bs}, Wr.plastanium_drinks(), there}, d, n)) ->
    Le(limit(Best.makers_for(M.share(R.Rate{a, p}, Nat.sub(n, 1n)), Ta.speed(compressor()))), Wet.area(d)):
  match d n:
    case d 0n:
      Empty.absurd(Le(limit(Best.makers_for(M.share(R.Rate{a, p}, 0n), Ta.speed(compressor()))), Wet.area(d)), M.clash(pn))
    case W.Wet{+d, +ps, +ss} 1n++k:
      (+pl, items) = h
      (+le, kp) = items
      +q = {L.Request{Wr.plastanium(), R.Rate{a, p}, bs} : L.Request}
      +b = {W.around_all(ps, L.bounds(G.tiles_of(d))) : B.Bounds}
      +t = {(%Equal.sym(Nat, Nat.sub(1n+k, 1n), k, F.less_one(k)) : Le(Best.makers_for(M.share(R.Rate{a, p}, _), Ta.speed(compressor())), V.touched(d));
         Ta.whole(a, p, k, compressor(), V.touched(d), {==}, Ta.touched_enough(q, d, 1n+k, compressor(), single(), stepped(), even(), clock(), (le, kp)))) : Le(Best.makers_for(M.share(R.Rate{a, p}, Nat.sub(1n+k, 1n)), Ta.speed(compressor())), V.touched(d))}
      +dry = {by_need(Best.makers_for(M.share(R.Rate{a, p}, Nat.sub(1n+k, 1n)), Ta.speed(compressor())), 2n, {==}, Sc.from_1(), L.split(q, Nat.sub(1n+k, 1n)), want, {==}, same_kind(), d, le,
        Best.some_maker(M.share(R.Rate{a, p}, Nat.sub(1n+k, 1n)), Ta.speed(compressor()), want), t) : Le(dry_limit(Best.makers_for(M.share(R.Rate{a, p}, Nat.sub(1n+k, 1n)), Ta.speed(compressor()))), Best.area(d))}
      +ord = {M.left(W.in_order(d, ps, ss, Wr.plastanium_drinks(), b), W.enough(Wr.plastanium_drinks(), ss, there, M.share(R.Rate{a, p}, Nat.sub(1n+k, 1n)), Nat.sub(1n+k, 1n)), pl) : Yes(W.in_order(d, ps, ss, Wr.plastanium_drinks(), b))}
      by_count(Best.makers_for(M.share(R.Rate{a, p}, Nat.sub(1n+k, 1n)), Ta.speed(compressor())), M.share(R.Rate{a, p}, Nat.sub(1n+k, 1n)), L.shares(bs, Nat.sub(1n+k, 1n)), d, ps, ss, le,
        t,
        ord, A.le_trans(dry_limit(Best.makers_for(M.share(R.Rate{a, p}, Nat.sub(1n+k, 1n)), Ta.speed(compressor()))), Best.area(d), F.area_of(b), dry, Wet.dry_area(W.Wet{d, ps, ss})))

def size_rate(w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, +d: W.Wet, +n: Nat, want: Up.positive(w), pn: Yes(Nat.is_lt(0n, n)), h: W.works(W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, d, n)) ->
    Le(limit(Best.makers_for(M.share(w, Nat.sub(n, 1n)), Ta.speed(compressor()))), Wet.area(d)):
  match w:
    case R.Rate{+a, +p}:
      size_go(a, p, bs, there, d, n, want, pn, h)

# THE SIZE LIMIT. A copy that must do the work of m compressors covers at least limit(m)
# tiles, whatever it is built of, large power nodes and all pipes included.
law plast_size:
  Wet.Size(Wr.plastanium(), Wr.plastanium_drinks(), Ta.speed(compressor()), m => limit(m))

def plast_size():
  +w => +bs => +there => +d => +n => want => pn => h => size_rate(w, bs, there, d, n, want, pn, h)

def least(m: Nat) -> Le(limit(1n), limit(1n+m)):
  Rows.rises(m, [8n, 12n, 16n, 20n, 26n, 30n], 1n, True{}, {==})

# What no answer to an order scores under, over all numbers of copies.
law plast_floor:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for want: Up.positive(w)
  Wet.Floor(W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, F.lowest(~(m => limit(m)), Best.makers_for(w, Ta.speed(compressor()))))

def plast_floor(w, bs, there, want):
  Wet.floor(~(m => limit(m)), ~(m => least(m)), Ta.speed(compressor()), {==}, W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, want, plast_size())
