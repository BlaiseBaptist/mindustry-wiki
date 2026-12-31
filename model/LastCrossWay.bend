import Base
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Crossed.bend as Cr
import ./Game.bend as Game
import ./LastWalk.bend as X
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Where an item goes outside a print that may have a crossed inlet: into the print only at the port of an inlet that isn't
# crossed; and the item of a crossed inlet gets nowhere unless something of another inlet stands beside its phase conveyor.

# ---- A step of ChainLoad is one of Chain ----

def takes_more(t: B.Tile, +ts: +List<B.Tile>, +o: Game.Rot, +belt: Bool, +item: M.Item, +h: M.Yes(CL.takes(t, ts, o, belt, item))) -> M.Yes(C.takes(t, ts, o, belt, item)):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      match b:
        case B.Smelter{}:
          h
        case B.Node{}:
          h
        case B.Conveyor{}:
          h
        case B.Titanium{}:
          h
        case B.Armored{}:
          h
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          h
        case B.Bridge{}:
          h
        case B.Phase{}:
          h
        case B.Sorter{}:
          h
        case B.Inverted{}:
          h
        case B.Router{}:
          h
        case B.Distributor{}:
          h
        case B.Overflow{}:
          h
        case B.Underflow{}:
          h
        case B.Unloader{}:
          h
        case B.Driver{}:
          h
        case B.Void{}:
          h

def side_more(m: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, a: C.Stop, +j: Nat, +b: C.Stop, +h: M.Yes(CL.by_side(m, p, q, ts, item, a, j, b))) -> M.Yes(C.by_side(m, p, q, ts, item, a, j, b)):
  match m a:
    case None{} a:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Some{+o} C.Stop{+i, +in, +n}:
      +s1 = {C.same_stop(C.arrive(B.block_of(q), j, o, n), b) && C.shallow(b) : Bool}
      +gi = {C.gives(p, ts, i, in, o, item) : Bool}
      +tk = {CL.takes(q, ts, o, B.is_belt(B.block_of(p)), item) : Bool}
      +tm = {C.takes(q, ts, o, B.is_belt(B.block_of(p)), item) : Bool}
      +dr = {C.draws(B.block_of(p), q, item) : Bool}
      M.joined(s1, (gi && tm) || dr, M.left(s1, (gi && tk) || dr, h), C.or_do(gi && tk, dr, M.Yes((gi && tm) || dr), M.right(s1, (gi && tk) || dr, h),
        +z => C.or_l(gi && tm, dr, M.joined(gi, tm, M.left(gi, tk, z), takes_more(q, ts, o, B.is_belt(B.block_of(p)), item, M.right(gi, tk, z)))),
        z => C.or_r(gi && tm, dr, z)))

def hop_more(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +j: Nat, +b: C.Stop, +h: M.Yes(CL.hopped(p, q, ts, item, a, j, b))) -> M.Yes(C.hopped(p, q, ts, item, a, j, b)):
  +r = {C.by_link(B.link_way(ts, p), b) || C.by_stack(p, ts, j, b) : Bool}
  +s = {CL.by_side(B.touching(p, q), p, q, ts, item, a, j, b) : Bool}
  +s2 = {C.by_side(B.touching(p, q), p, q, ts, item, a, j, b) : Bool}
  C.or_do(s, r, M.Yes(s2 || r), h, z => C.or_l(s2, r, side_more(B.touching(p, q), p, q, ts, item, a, j, b, z)), z => C.or_r(s2, r, z))

# ---- A crossed inlet has its phase conveyor outside, and its supply behind that ----

def bare_beam(a: Bool) -> {B.bridge_entry(a || True{}, B.Phase{}) == B.Beamed{B.Phase{}} : B.Entry}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def cross_entry(u: B.Tile, +i: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +rate: Rate.Rate, +c: M.Yes(C.crossed_at(Some{B.Spot{i, u}}, x, y, s, rate))) -> {B.entry_kind(Some{B.Spot{i, u}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}:
  match u:
    case B.Tile{b, +tx, +ty, +rot, +set, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Smelter{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Node{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Node{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Conveyor{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Conveyor{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Titanium{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Titanium{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Armored{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Armored{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Plastanium{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Plastanium{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Junction{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Junction{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Bridge{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Bridge{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Phase{}:
          %Equal.sym(Bool, B.fast(rate), True{}, M.left(B.fast(rate), C.aims(to, C.spot_out(x, y, s, C.G2{})), c)) : {B.bridge_entry(B.no_link(to) || _, B.Phase{}) == B.Beamed{B.Phase{}} : B.Entry}
          bare_beam(B.no_link(to))
        case B.Sorter{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Sorter{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Inverted{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Inverted{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Router{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Router{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Distributor{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Distributor{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Overflow{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Overflow{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Underflow{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Underflow{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Unloader{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Unloader{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Driver{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Driver{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))
        case B.Void{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{i, B.Tile{B.Void{}, tx, ty, rot, set, to, ls}}}, s, rate) == B.Beamed{B.Phase{}} : B.Entry}, M.clash(c))

def cross_beam(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, p: P.Inlet, +c: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), st: C.Stand(tiles, ins, outs, C.in_x(p), C.in_y(p), C.in_side(p))) -> {C.entry_in(B.shift(tiles), p) == B.Beamed{B.Phase{}} : B.Entry}:
  match p:
    case P.Inlet{+x, +y, +s, +it, +rate}:
      (+i, h1) = st
      (+u, h2) = h1
      (eu, h3) = h2
      (eg, h4) = h3
      (o, h5) = h4
      (lt, h6) = h5
      (lo, h7) = h6
      (fu, fg) = h7
      %Equal.sym(Maybe<&2, B.Spot>, C.find_at(B.shift(tiles), C.port_cell(x, y), 0n), Some{B.Spot{i, u}}, fu) : {B.entry_kind(_, s, rate) == B.Beamed{B.Phase{}} : B.Entry}
      cross_entry(u, i, x, y, s, rate, (%fg : M.Yes(C.crossed_at(_, x, y, s, rate))
        c))

def cross_gap(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +c: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)))) -> {C.G3{} == C.gap_of(C.entry_in(B.shift(tiles), p)) : C.Gap}:
  %Equal.sym(B.Entry, C.entry_in(B.shift(tiles), p), B.Beamed{B.Phase{}}, cross_beam(tiles, ins, outs, p, c, C.stand_in(tiles, ins, outs, w, n, p, ep))) : {C.G3{} == C.gap_of(_) : C.Gap}
  {==}

# ---- Into the print ----

# The item comes to the stop a of the print at the port of an inlet that isn't crossed.
def Landed(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +a: C.Stop) -> Type:
  &n:Nat -> (&p:P.Inlet -> (C.InAt(ins, n, p) & ({C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == False{} : Bool} & M.Yes(CL.let_in(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.ground(tiles, ins, outs), B.back(C.in_side(p)), item, a)))))

def let_here(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +fr: {C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == False{} : Bool}, +o: M.Yes(C.over_link(u, C.port_cell(C.in_x(p), C.in_y(p)))),
  +s: M.Yes(C.same_stop(C.arrive(B.block_of(u), C.at_of(a), B.back(C.in_side(p)), 0n), a)), +tk: M.Yes(C.is_span(B.block_of(u)) || CL.takes(u, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item))) -> Landed(tiles, ins, outs, item, a):
  (n, (p, (ep, (fr, (%Equal.sym(Maybe<&2, B.Spot>, C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), Some{B.Spot{C.at_of(a), u}}, C.found_at(C.ground(tiles, ins, outs), C.at_of(a), u, C.port_cell(C.in_x(p), C.in_y(p)), C.in_site(tiles, ins, outs, C.at_of(a), u, eu), o, C.world_apart(tiles, ins, outs, w))) : M.Yes(CL.let_in(_, C.ground(tiles, ins, outs), B.back(C.in_side(p)), item, a))
    M.joined(C.same_stop(C.arrive(B.block_of(u), C.at_of(a), B.back(C.in_side(p)), 0n), a), C.is_span(B.block_of(u)) || CL.takes(u, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item), s, tk))))))

def let_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +fr: {C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == False{} : Bool}, h: CL.FromBelt(u, C.ground(tiles, ins, outs), item, 0n, C.at_of(a), a, C.in_x(p), C.in_y(p), C.in_side(p))) -> Landed(tiles, ins, outs, item, a):
  (o, r) = h
  (tk, sa) = r
  let_here(tiles, ins, outs, w, item, a, u, eu, n, p, ep, fr, o, sa, C.or_r(C.is_span(B.block_of(u)), CL.takes(u, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item), tk))

def let_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +fr: {C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == False{} : Bool}, h: C.FromSpan(tiles, ins, outs, u, C.at_of(a), a, C.in_x(p), C.in_y(p))) -> Landed(tiles, ins, outs, item, a):
  (+sp, r) = h
  (sa, r2) = r
  (o, lt) = r2
  let_here(tiles, ins, outs, w, item, a, u, eu, n, p, ep, fr, o, (%Equal.sym(C.Stop, C.arrive(B.block_of(u), C.at_of(a), B.back(C.in_side(p)), 0n), C.body(C.at_of(a)), C.span_arrive(B.block_of(u), sp, C.at_of(a), B.back(C.in_side(p)))) : M.Yes(C.same_stop(_, a))
    sa), C.or_l(C.is_span(B.block_of(u)), CL.takes(u, C.ground(tiles, ins, outs), B.back(C.in_side(p)), True{}, item), sp))

# From a conveyor right outside the inlet.
def land_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), +h: M.Yes(CL.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a)), +cb: M.Yes(C.calm(t, C.Stop{k, d, n1})), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +fr: {C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == False{} : Bool}, +b: B.Block, +kb: M.Yes(B.is_belt(b)), +e: {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}) -> Landed(tiles, ins, outs, item, a):
  +qe = {Equal.sym(B.Tile, C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)), t, e) : {t == C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}}
  +st = {(%e : M.Yes(C.settled(B.block_of(_)))
    (%Equal.sym(B.Block, B.block_of(C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p))), b, C.in_block(b, C.in_x(p), C.in_y(p), C.in_side(p))) : M.Yes(C.settled(_))
      C.kind_a(b, C.belt_kind(b, kb)))) : M.Yes(C.settled(B.block_of(t)))}
  +dn = {Equal.cong(C.Stop, Nat, C.deep_of, C.Stop{k, d, n1}, C.body(k), Equal.sym(C.Stop, C.body(k), C.Stop{k, d, n1}, C.calm_is(t, C.Stop{k, d, n1}, cb, st))) : {n1 == 0n : Nat}}
  let_belt(tiles, ins, outs, w, item, a, u, eu, n, p, ep, fr, (%dn : CL.FromBelt(u, C.ground(tiles, ins, outs), item, _, C.at_of(a), a, C.in_x(p), C.in_y(p), C.in_side(p))
    CL.from_belt(b, kb, C.in_x(p), C.in_y(p), C.in_side(p), u, C.ground(tiles, ins, outs), item, k, d, n1, C.at_of(a), a, (%qe : M.Yes(CL.hopped(_, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a))
      h))))

# A conveyor right outside an inlet: the inlet isn't crossed.
def belt_free(b: Bool, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), g3: {C.G3{} == C.gap_of(C.entry_in(B.shift(tiles), p)) : C.Gap} -> Empty, +eb: {C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == b : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, g3(cross_gap(tiles, ins, outs, w, n, p, ep, eb)))

def no_belt_span(+b: B.Block, +kb: M.Yes(B.is_belt(b)), +e: {b == B.Phase{} : B.Block}) -> Empty:
  M.clash((%e : M.Yes(B.is_belt(_))
    kb))

def shut_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +p: P.Inlet, +t: B.Tile, +c: B.Block, +kc: M.Yes(B.is_belt(c)), +e: {C.in_tile(c, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, z: Cr.Shut(C.ground(tiles, ins, outs), C.in_x(p), C.in_y(p), C.in_side(p), t)) -> {True{} == False{} : Bool}:
  (+et, nz) = z
  Empty.absurd({True{} == False{} : Bool}, no_belt_span(c, kc, Equal.trans(B.Block, c, B.block_of(t), B.Phase{}, (%e : {c == B.block_of(_) : B.Block}
    Equal.sym(B.Block, B.block_of(C.in_tile(c, C.in_x(p), C.in_y(p), C.in_side(p))), c, C.in_block(c, C.in_x(p), C.in_y(p), C.in_side(p)))), (%et : {B.block_of(_) == B.Phase{} : B.Block}
      X.far_span(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p))))))

def ext_free(b: Bool, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +t: B.Tile, +ex: {C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>}, +c: B.Block, +kc: M.Yes(B.is_belt(c)), +e: {C.in_tile(c, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, +eb: {C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == b : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      shut_belt(tiles, ins, outs, p, t, c, kc, e, Cr.shut_at(tiles, ins, outs, w, n, p, ep, t, ex, eb))

# and none of them is a block of the print.
def off_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +j: Nat, +u: B.Tile, +eu: C.At(B.shift(tiles), j, u), z: &o:Game.Rot -> M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), o)))) -> Empty:
  (+o, h) = z
  Cr.rim_no(tiles, ins, outs, w, n, p, ep, C.G2{}, {==}, B.back(o), j, u, eu, (%Equal.sym(Game.Rot, B.back(B.back(o)), o, Cr.back_twice(o)) : M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), _)))
    h))

def side_cell(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -outs: +List<P.Outlet>, +p: P.Inlet, +u: B.Tile, z: Cr.OnSide(B.touching(C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p)), u))) -> &o:Game.Rot -> M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), o))):
  (+o, h) = z
  (o, C.fronts(C.in_side(p), C.G2{}, C.in_x(p), C.in_y(p), o, u, B.Phase{}, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, {==}, h))

# The phase conveyor outside a crossed inlet hands only over its sides,
def shut_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +j: Nat, +v: C.Stop, +u: B.Tile, +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), +p: P.Inlet, z: Cr.Shut(C.ground(tiles, ins, outs), C.in_x(p), C.in_y(p), C.in_side(p), t)) -> &o:Game.Rot -> M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), o))):
  (+et0, nz) = z
  +no = {nz : {B.link_way(C.ground(tiles, ins, outs), C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p))) == None{} : Maybe<&2, B.Way>}}
  +far = {C.far_tile(B.Phase{}, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}
  side_cell(tiles, ins, outs, p, u, Cr.side_some(B.touching(far, u), far, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v,
    Cr.far_sides(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), B.Phase{}, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v, {==}, no, (%Equal.sym(B.Tile, far, t, et0) : M.Yes(C.hopped(_, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v))
      h))))

def shut_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +j: Nat, +v: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), z: Cr.Shut(C.ground(tiles, ins, outs), C.in_x(p), C.in_y(p), C.in_side(p), t)) -> Empty:
  off_side(tiles, ins, outs, w, n, p, ep, j, u, eu, shut_side(tiles, ins, outs, item, k, d, n1, t, j, v, u, h, p, z))

# From a bridge or phase conveyor outside.
def land_span(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), +h: M.Yes(CL.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a)), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +ex: {C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>}, +b: B.Block, +kb: M.Yes(C.is_span(b)), +e: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile},
  c: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))) | {C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)) == False{} : Bool}) -> Landed(tiles, ins, outs, item, a):
  match c:
    case Inl{+cr}:
      Empty.absurd(Landed(tiles, ins, outs, item, a), shut_out(tiles, ins, outs, w, item, k, d, n1, t, C.at_of(a), a, u, eu, hop_more(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a, h), n, p, ep, Cr.shut_at(tiles, ins, outs, w, n, p, ep, t, ex, cr)))
    case Inr{+cr}:
      +sp = C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{})
      +far = {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) : B.Tile}
      +eg = {C.in_site(tiles, ins, outs, C.at_of(a), u, eu) : C.At(C.ground(tiles, ins, outs), C.at_of(a), u)}
      let_span(tiles, ins, outs, w, item, a, u, eu, n, p, ep, cr, C.span_go(tiles, ins, outs, b, C.in_x(p), C.in_y(p), C.in_side(p), u, item, C.at_of(a), a, eg, {==}, C.span_step(sp, b, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, u, C.ground(tiles, ins, outs), item, k, d, n1, C.at_of(a), a, kb,
        (%Equal.sym(B.Tile, far, t, e) : M.Yes(Bool.not(C.no_way(B.link_way(C.ground(tiles, ins, outs), _))))
          C.link_sure(t, C.ground(tiles, ins, outs), C.is_span(B.block_of(t)), {==}, C.far_spans(b, kb, C.in_x(p), C.in_y(p), C.in_side(p), t, e), Cr.linked_by(tiles, ins, outs, w, n, p, ep, t, ex, cr))), (%Equal.sym(B.Tile, far, t, e) : M.Yes(C.hopped(_, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a))
            hop_more(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a, h))), C.stand_in(tiles, ins, outs, w, n, p, ep)))

def g3_not(+g: C.Gap, +e: {g == C.G1{} : C.Gap}, +f: {C.G3{} == g : C.Gap}) -> Empty:
  M.clash(Equal.cong(C.Gap, Bool, C.is_g1, C.G3{}, C.G1{}, Equal.trans(C.Gap, C.G3{}, g, C.G1{}, f, e)))

# From a supply.
def land_sup(g: C.Gap, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), +h: M.Yes(CL.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a)), +cb: M.Yes(C.calm(t, C.Stop{k, d, n1})), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +eg: {C.gap_of(C.entry_in(B.shift(tiles), p)) == g : C.Gap}, +e: {C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), g) == t : B.Tile},
  +o: M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), g), B.back(C.in_side(p)))))) -> Landed(tiles, ins, outs, item, a):
  match g:
    case C.G1{}:
      land_belt(tiles, ins, outs, w, item, k, d, n1, t, a, u, eu, h, cb, n, p, ep, belt_free(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)), tiles, ins, outs, w, n, p, ep, +f => g3_not(C.gap_of(C.entry_in(B.shift(tiles), p)), eg, f), {==}), B.Conveyor{}, {==}, e)
    case C.G2{}:
      Empty.absurd(Landed(tiles, ins, outs, item, a), Cr.rim_no(tiles, ins, outs, w, n, p, ep, C.G2{}, {==}, C.in_side(p), C.at_of(a), u, eu, o))
    case C.G3{}:
      Empty.absurd(Landed(tiles, ins, outs, item, a), Cr.rim_no(tiles, ins, outs, w, n, p, ep, C.G3{}, {==}, C.in_side(p), C.at_of(a), u, eu, o))

def land_in_belt(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), +h: M.Yes(CL.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a)), +cb: M.Yes(C.calm(t, C.Stop{k, d, n1})), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +ex: {C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>}, +b: B.Block, +kb: M.Yes(B.is_belt(b)), +e: {C.in_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}) -> Landed(tiles, ins, outs, item, a):
  land_belt(tiles, ins, outs, w, item, k, d, n1, t, a, u, eu, h, cb, n, p, ep, ext_free(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)), tiles, ins, outs, w, n, p, ep, t, ex, b, kb, e, {==}), b, kb, e)

def land_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), +h: M.Yes(CL.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a)), +cb: M.Yes(C.calm(t, C.Stop{k, d, n1})), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +ex: {C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>}, x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), t)) -> Landed(tiles, ins, outs, item, a):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (kb, e) = z1
      land_in_belt(tiles, ins, outs, w, item, k, d, n1, t, a, u, eu, h, cb, n, p, ep, ex, b, kb, e)
    case Inr{z}:
      (+b, z1) = z
      (kb, e) = z1
      land_span(tiles, ins, outs, w, item, k, d, n1, t, et, a, u, eu, h, n, p, ep, ex, b, kb, e, C.bool_or(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))))

# Behind an outlet there is only a void, and that isn't in the print.
def dead_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +j: Nat, +v: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), x: Cr.Dead(outs, C.ground(tiles, ins, outs), t)) -> Empty:
  match x:
    case Inl{z}:
      C.own_sink(tiles, ins, outs, w, j, u, eu, C.from_out_belt(tiles, ins, outs, w, t, z, item, k, d, n1, j, v, u, C.in_site(tiles, ins, outs, j, u, eu), h))
    case Inr{z}:
      C.from_void(t, C.ground(tiles, ins, outs), outs, z, item, k, d, n1, j, v, u, h)

def land_led(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), +h: M.Yes(CL.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a)), +cb: M.Yes(C.calm(t, C.Stop{k, d, n1})), +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +ex: {C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>}) -> Landed(tiles, ins, outs, item, a):
  land_ext(tiles, ins, outs, w, item, k, d, n1, t, et, a, u, eu, h, cb, n, p, ep, ex, C.ext_ways(p, B.shift(tiles), t, ex))

# From outside into the print.
def lands_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), k, t), +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), +h: M.Yes(CL.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a)), +cb: M.Yes(C.calm(t, C.Stop{k, d, n1})), x: Cr.Rest(tiles, ins, outs, k, t)) -> Landed(tiles, ins, outs, item, a):
  match x:
    case Inl{(lt, (+n, (+p, (+ep, ex))))}:
      land_led(tiles, ins, outs, w, item, k, d, n1, t, et, a, u, eu, h, cb, n, p, ep, ex)
    case Inr{Inl{z}}:
      Empty.absurd(Landed(tiles, ins, outs, item, a), dead_in(tiles, ins, outs, w, item, k, d, n1, t, C.at_of(a), a, u, eu, hop_more(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a, h), z))
    case Inr{Inr{(hi, (+n, (+p, (+ep, (+e, ah)))))}}:
      +g = {C.gap_of(C.entry_in(B.shift(tiles), p)) : C.Gap}
      land_sup(g, tiles, ins, outs, w, item, k, d, n1, t, a, u, eu, h, cb, n, p, ep, {==}, e, C.ahead_belt(C.in_x(p), C.in_y(p), C.in_side(p), g, B.back(C.in_side(p)), u, C.ground(tiles, ins, outs), item, k, d, n1, C.at_of(a), a, (%Equal.sym(B.Tile, C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), g), t, e) : M.Yes(C.hopped(_, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a))
        hop_more(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a, h))))
