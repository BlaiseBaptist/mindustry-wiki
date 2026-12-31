import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorGround.bend as U
import ./FloorPrint.bend as W
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorStill.bend as F
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./PulvDryPart.bend as C
import ./PulvDryStart.bend as S
import ./Rate.bend as Rate

# WHAT STANDS OUTSIDE A PRINT HANDS NOTHING BACK. The belt of an outlet points
# away from every tile of the print (drains_aside); the one inlet hands only to
# the tile it leads to (lead_away). Written from dryOut.src with pre.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- No plastanium conveyor outside ----

def flat_block(b: G.Block) -> Bool:
  Bool.not(G.stack_block(b))

def no_tray(ts: +List<G.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, r}:
      Bool.and(Bool.not(G.tray_tile(Some{t})), no_tray(r))

def tray_app(a: +List<G.Tile>, +b: +List<G.Tile>, +x: Yes(no_tray(a)), +y: Yes(no_tray(b))) -> Yes(no_tray(V.app(a, b))):
  match a:
    case Nil{}:
      y
    case Con{+t, +r}:
      R.and_i(Bool.not(G.tray_tile(Some{t})), no_tray(V.app(r, b)), R.and_l(Bool.not(G.tray_tile(Some{t})), no_tray(r), x), tray_app(r, b, R.and_r(Bool.not(G.tray_tile(Some{t})), no_tray(r), x), y))

def tray_out(b: G.Block, at: Game.Link, rot: Game.Rot, to: Maybe<&2, Game.Link>, y: Yes(flat_block(b))) -> Yes(Bool.not(G.tray_tile(Some{G.outside(b, at, rot, to)}))):
  match at:
    case Game.Link{x, w}:
      y

def entry_flat(e: G.Entry) -> Bool:
  match e:
    case G.Direct{}:
      True{}
    case G.Pushed{b}:
      flat_block(b)
    case G.Beamed{b}:
      flat_block(b)

def belt_flat(al: Bool, b: G.Block, y: Yes(flat_block(b))) -> Yes(entry_flat(G.belt_entry(al, b))):
  match al:
    case True{}:
      {==}
    case False{}:
      y

def bridge_flat(al: Bool, b: G.Block, y: Yes(flat_block(b))) -> Yes(entry_flat(G.bridge_entry(al, b))):
  match al:
    case True{}:
      y
    case False{}:
      {==}

def of_flat(b: G.Block, +al: Bool, +bare: Bool, +fast: Bool) -> Yes(entry_flat(G.entry_of(b, al, bare, fast))):
  match b:
    case G.Conveyor{}:
      belt_flat(al, G.Conveyor{}, {==})
    case G.Titanium{}:
      belt_flat(al, G.Titanium{}, {==})
    case G.Armored{}:
      belt_flat(al, G.Armored{}, {==})
    case G.Phase{}:
      bridge_flat(bare || fast, G.Phase{}, {==})
    case G.Bridge{}:
      bridge_flat(bare, G.Bridge{}, {==})
    case G.Factory{mk}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def kind_flat(s: Maybe<&2, G.Spot>, +from: Game.Rot, +rate: Rate.Rate) -> Yes(entry_flat(G.entry_kind(s, from, rate))):
  match s:
    case None{}:
      {==}
    case Some{G.Spot{k, G.Tile{+b, x, y, +rot, item, +to, links}}}:
      of_flat(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(rate))

# ---- The way of a bridge's link ----

def or_away(yes: Bool, +j: Nat, +d: Game.Rot, +k: Nat, o: Yes(F.off(k, Some{j}))) -> Yes(V.way_ok(B.way_or(yes, B.Way{j, d}), k)):
  match yes:
    case True{}:
      o
    case False{}:
      {==}

def hit_away(s: Maybe<&2, G.Spot>, +b: G.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +k: Nat, o: Yes(F.off(k, G.spot_index(s)))) -> Yes(V.way_ok(G.link_hit(s, b, x, y, tx, ty), k)):
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+j, G.Tile{+qb, +qx, +qy, qrot, qitem, +qto, qlinks}}}:
      or_away(G.same_span(b, qb) && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) &&
        ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), G.reach(b)) &&
        (Nat.is_le(B.dist(y, ty), G.reach(b)) && Bool.not(B.points_at(qto, x, y))))))), j, B.link_dir(x, y, tx, ty), k, o)

# The tile at k doesn't cover x, y.
def bare_at(m: Maybe<&2, G.Tile>, +x: Nat, +y: Nat) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{t}:
      Bool.not(G.covers(t, x, y))

def hit_go(yes: Bool, +j: Nat, +t: G.Tile, f: Unit -> Maybe<&2, G.Spot>, +k: Nat, a: Yes(yes) -> Yes(F.off(k, Some{j})), b: Yes(F.off(k, G.spot_index(f(Unit{}))))) -> Yes(F.off(k, G.spot_index(G.hit(yes, j, t, f)))):
  match yes:
    case True{}:
      a({==})
    case False{}:
      b

def find_later(ts: +List<G.Tile>, +j: Nat, +x: Nat, +y: Nat, +k: Nat, +l: Yes(Nat.is_lt(k, j))) -> Yes(F.off(k, G.spot_index(G.find(ts, j, x, y)))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      hit_go(G.covers(t, x, y), j, t, z => G.find(r, 1n+j, x, y), k, z => V.later(j, k, l), find_later(r, 1n+j, x, y, k, A.lt_trans(k, j, 1n+j, l, A.lt_succ(j))))

def find_not(ts: +List<G.Tile>, +j: Nat, k: Nat, +x: Nat, +y: Nat, +u: Yes(bare_at(List.get(&2, G.Tile, ts, k), x, y))) -> Yes(F.off(Nat.add(k, j), G.spot_index(G.find(ts, j, x, y)))):
  match ts k:
    case Nil{} k:
      {==}
    case Con{+t, +r} 0n:
      hit_go(G.covers(t, x, y), j, t, z => G.find(r, 1n+j, x, y), j, z => Empty.absurd(Yes(F.off(j, Some{j})), R.not_both(G.covers(t, x, y), z, u)), find_later(r, 1n+j, x, y, j, A.lt_succ(j)))
    case Con{+t, +r} 1n++i:
      hit_go(G.covers(t, x, y), j, t, z => G.find(r, 1n+j, x, y), 1n+Nat.add(i, j), z => V.sooner(i, j),
        (%A.add_succ(i, j) : Yes(F.off(_, G.spot_index(G.find(r, 1n+j, x, y)))); find_not(r, 1n+j, i, x, y, u)))

def not_found(+ts: +List<G.Tile>, +k: Nat, +x: Nat, +y: Nat, +u: Yes(bare_at(List.get(&2, G.Tile, ts, k), x, y))) -> Yes(F.off(k, G.spot_index(G.find(ts, 0n, x, y)))):
  %A.add_zero(k) : Yes(F.off(_, G.spot_index(G.find(ts, 0n, x, y))))
  find_not(ts, 0n, k, x, y, u)

# ---- Lists of tiles that hand nothing to k ----

# Their links go elsewhere.
def links_ok(es: +List<G.Tile>, +ps: +List<G.Tile>, +k: Nat) -> Bool:
  match es:
    case Nil{}:
      True{}
    case Con{+t, r}:
      Bool.and(V.way_ok(G.link_way(ps, t), k), links_ok(r, ps, k))

# They don't touch tk, or are belts that point elsewhere.
def aside(es: +List<G.Tile>, +tk: G.Tile) -> Bool:
  match es:
    case Nil{}:
      True{}
    case Con{+t, r}:
      Bool.and(Bool.or(V.off_tile(t, tk), C.points_off(t, tk)), aside(r, tk))

def links_app(a: +List<G.Tile>, +b: +List<G.Tile>, +ps: +List<G.Tile>, +k: Nat, +x: Yes(links_ok(a, ps, k)), +y: Yes(links_ok(b, ps, k))) -> Yes(links_ok(V.app(a, b), ps, k)):
  match a:
    case Nil{}:
      y
    case Con{+t, +r}:
      +w = {V.way_ok(G.link_way(ps, t), k) : Bool}
      R.and_i(w, links_ok(V.app(r, b), ps, k), R.and_l(w, links_ok(r, ps, k), x), links_app(r, b, ps, k, R.and_r(w, links_ok(r, ps, k), x), y))

def aside_app(a: +List<G.Tile>, +b: +List<G.Tile>, +tk: G.Tile, +x: Yes(aside(a, tk)), +y: Yes(aside(b, tk))) -> Yes(aside(V.app(a, b), tk)):
  match a:
    case Nil{}:
      y
    case Con{+t, +r}:
      +w = {Bool.or(V.off_tile(t, tk), C.points_off(t, tk)) : Bool}
      R.and_i(w, aside(V.app(r, b), tk), R.and_l(w, aside(r, tk), x), aside_app(r, b, tk, R.and_r(w, aside(r, tk), x), y))

def clear_aside(es: +List<G.Tile>, +tk: G.Tile, +y: Yes(V.clear(es, tk))) -> Yes(aside(es, tk)):
  match es:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +w = {V.off_tile(t, tk) : Bool}
      R.and_i(Bool.or(w, C.points_off(t, tk)), aside(r, tk), T.or_l(w, C.points_off(t, tk), R.and_l(w, V.clear(r, tk), y)), clear_aside(r, tk, R.and_r(w, V.clear(r, tk), y)))

# A tile without a link.
def bare_link(+ps: +List<G.Tile>, +b: G.Block, at: Game.Link, +rot: Game.Rot, +k: Nat) -> Yes(V.way_ok(G.link_way(ps, G.outside(b, at, rot, None{})), k)):
  match at:
    case Game.Link{x, y}:
      {==}

# ---- The belts behind the inlets ----

def backs_links(ls: +List<G.Lead>, +ps: +List<G.Tile>, +k: Nat) -> Yes(links_ok(G.backs(ls), ps, k)):
  match ls:
    case Nil{}:
      {==}
    case Con{G.Lead{item, entry, +at, +dir, rate}, +r}:
      R.and_i(V.way_ok(G.link_way(ps, G.outside(G.Conveyor{}, at, dir, None{})), k), links_ok(G.backs(r), ps, k), bare_link(ps, G.Conveyor{}, at, dir, k), backs_links(r, ps, k))

def backs_tray(ls: +List<G.Lead>) -> Yes(no_tray(G.backs(ls))):
  match ls:
    case Nil{}:
      {==}
    case Con{G.Lead{item, entry, +at, +dir, rate}, +r}:
      R.and_i(Bool.not(G.tray_tile(Some{G.outside(G.Conveyor{}, at, dir, None{})})), no_tray(G.backs(r)), tray_out(G.Conveyor{}, at, dir, None{}, {==}), backs_tray(r))

# ---- The outlets ----

def more_plain(+b: G.Block, +at: Game.Link, +rot: Game.Rot, +r: +List<G.Tile>, +ps: +List<G.Tile>, +k: Nat, +f: Yes(flat_block(b)), +y: Yes(Bool.and(links_ok(r, ps, k), no_tray(r)))) -> Yes(Bool.and(links_ok(G.outside(b, at, rot, None{}) <> r, ps, k), no_tray(G.outside(b, at, rot, None{}) <> r))):
  +t = {G.outside(b, at, rot, None{}) : G.Tile}
  +w = {V.way_ok(G.link_way(ps, t), k) : Bool}
  +n = {Bool.not(G.tray_tile(Some{t})) : Bool}
  R.and_i(Bool.and(w, links_ok(r, ps, k)), Bool.and(n, no_tray(r)), R.and_i(w, links_ok(r, ps, k), bare_link(ps, b, at, rot, k), R.and_l(links_ok(r, ps, k), no_tray(r), y)), R.and_i(n, no_tray(r), tray_out(b, at, rot, None{}, f), R.and_r(links_ok(r, ps, k), no_tray(r), y)))

def drain_plain(direct: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, rest: G.Drains, +ps: +List<G.Tile>, +k: Nat, z: M.Both(Yes(Bool.and(links_ok(G.drain_extra(rest), ps, k), no_tray(G.drain_extra(rest)))), Yes(Bool.and(links_ok(G.voids_of(rest), ps, k), no_tray(G.voids_of(rest)))))) ->
    M.Both(Yes(Bool.and(links_ok(G.drain_extra(G.drain(direct, x, y, dir, rest)), ps, k), no_tray(G.drain_extra(G.drain(direct, x, y, dir, rest))))), Yes(Bool.and(links_ok(G.voids_of(G.drain(direct, x, y, dir, rest)), ps, k), no_tray(G.voids_of(G.drain(direct, x, y, dir, rest)))))):
  match direct rest:
    case True{} G.Drains{+es, +vs}:
      (+a, +b) = z
      (a, more_plain(G.Void{}, B.ahead(x, y, dir, 1n), dir, vs, ps, k, {==}, b))
    case False{} G.Drains{+es, +vs}:
      (+a, +b) = z
      (more_plain(G.Conveyor{}, B.ahead(x, y, dir, 1n), dir, es, ps, k, {==}, a), more_plain(G.Void{}, B.ahead(x, y, dir, 2n), dir, vs, ps, k, {==}, b))

def drains_plain(outs: +List<P.Outlet>, +ts: +List<G.Tile>, +ps: +List<G.Tile>, +k: Nat) -> M.Both(Yes(Bool.and(links_ok(G.drain_extra(G.drains(outs, ts)), ps, k), no_tray(G.drain_extra(G.drains(outs, ts))))), Yes(Bool.and(links_ok(G.voids_of(G.drains(outs, ts)), ps, k), no_tray(G.voids_of(G.drains(outs, ts)))))):
  match outs:
    case Nil{}:
      ({==}, {==})
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      drain_plain(G.faces_out(G.find(ts, 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, G.drains(rest, ts), ps, k, drains_plain(rest, ts, ps, k))

# The way from q to a tile p, given only that p isn't further out.
def not_e(a: Nat, b: Nat, y: Yes(Nat.is_lt(a, b))) -> Yes(Bool.not(Nat.is_eq(a, b))):
  match a b:
    case a 0n:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(a, 0n))), A.not_lt_zero(a, y))
    case 0n 1n+q:
      {==}
    case 1n+p 1n+q:
      not_e(p, q, y)

def not_g(a: Nat, b: Nat, y: Yes(Nat.is_lt(b, a))) -> Yes(Bool.not(Nat.is_eq(a, b))):
  match a b:
    case 0n +b:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(0n, b))), A.not_lt_zero(b, y))
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      not_g(p, q, y)

def by_dir(d: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool) -> Bool:
  match d:
    case Game.East{}:
      e
    case Game.North{}:
      n
    case Game.West{}:
      w
    case Game.South{}:
      s

def toward_not(d: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool, y: Yes(Bool.not(by_dir(d, e, n, w, s)))) -> Yes(Bool.not(C.rot_is(M.toward(e, n, w, s), d))):
  match d e n w s:
    case Game.East{} True{} True{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, True{}, True{}), Game.East{}))), M.clash(y))
    case Game.East{} True{} True{} True{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, True{}, False{}), Game.East{}))), M.clash(y))
    case Game.East{} True{} True{} False{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, False{}, True{}), Game.East{}))), M.clash(y))
    case Game.East{} True{} True{} False{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, False{}, False{}), Game.East{}))), M.clash(y))
    case Game.East{} True{} False{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, False{}, True{}, True{}), Game.East{}))), M.clash(y))
    case Game.East{} True{} False{} True{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, False{}, True{}, False{}), Game.East{}))), M.clash(y))
    case Game.East{} True{} False{} False{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, False{}, False{}, True{}), Game.East{}))), M.clash(y))
    case Game.East{} True{} False{} False{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, False{}, False{}, False{}), Game.East{}))), M.clash(y))
    case Game.East{} False{} True{} True{} True{}:
      {==}
    case Game.East{} False{} True{} True{} False{}:
      {==}
    case Game.East{} False{} True{} False{} True{}:
      {==}
    case Game.East{} False{} True{} False{} False{}:
      {==}
    case Game.East{} False{} False{} True{} True{}:
      {==}
    case Game.East{} False{} False{} True{} False{}:
      {==}
    case Game.East{} False{} False{} False{} True{}:
      {==}
    case Game.East{} False{} False{} False{} False{}:
      {==}
    case Game.North{} True{} True{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, True{}, True{}), Game.North{}))), M.clash(y))
    case Game.North{} True{} True{} True{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, True{}, False{}), Game.North{}))), M.clash(y))
    case Game.North{} True{} True{} False{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, False{}, True{}), Game.North{}))), M.clash(y))
    case Game.North{} True{} True{} False{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, False{}, False{}), Game.North{}))), M.clash(y))
    case Game.North{} True{} False{} True{} True{}:
      {==}
    case Game.North{} True{} False{} True{} False{}:
      {==}
    case Game.North{} True{} False{} False{} True{}:
      {==}
    case Game.North{} True{} False{} False{} False{}:
      {==}
    case Game.North{} False{} True{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, True{}, True{}, True{}), Game.North{}))), M.clash(y))
    case Game.North{} False{} True{} True{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, True{}, True{}, False{}), Game.North{}))), M.clash(y))
    case Game.North{} False{} True{} False{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, True{}, False{}, True{}), Game.North{}))), M.clash(y))
    case Game.North{} False{} True{} False{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, True{}, False{}, False{}), Game.North{}))), M.clash(y))
    case Game.North{} False{} False{} True{} True{}:
      {==}
    case Game.North{} False{} False{} True{} False{}:
      {==}
    case Game.North{} False{} False{} False{} True{}:
      {==}
    case Game.North{} False{} False{} False{} False{}:
      {==}
    case Game.West{} True{} True{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, True{}, True{}), Game.West{}))), M.clash(y))
    case Game.West{} True{} True{} True{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, True{}, False{}), Game.West{}))), M.clash(y))
    case Game.West{} True{} True{} False{} True{}:
      {==}
    case Game.West{} True{} True{} False{} False{}:
      {==}
    case Game.West{} True{} False{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, False{}, True{}, True{}), Game.West{}))), M.clash(y))
    case Game.West{} True{} False{} True{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, False{}, True{}, False{}), Game.West{}))), M.clash(y))
    case Game.West{} True{} False{} False{} True{}:
      {==}
    case Game.West{} True{} False{} False{} False{}:
      {==}
    case Game.West{} False{} True{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, True{}, True{}, True{}), Game.West{}))), M.clash(y))
    case Game.West{} False{} True{} True{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, True{}, True{}, False{}), Game.West{}))), M.clash(y))
    case Game.West{} False{} True{} False{} True{}:
      {==}
    case Game.West{} False{} True{} False{} False{}:
      {==}
    case Game.West{} False{} False{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, False{}, True{}, True{}), Game.West{}))), M.clash(y))
    case Game.West{} False{} False{} True{} False{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, False{}, True{}, False{}), Game.West{}))), M.clash(y))
    case Game.West{} False{} False{} False{} True{}:
      {==}
    case Game.West{} False{} False{} False{} False{}:
      {==}
    case Game.South{} True{} True{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, True{}, True{}), Game.South{}))), M.clash(y))
    case Game.South{} True{} True{} True{} False{}:
      {==}
    case Game.South{} True{} True{} False{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, True{}, False{}, True{}), Game.South{}))), M.clash(y))
    case Game.South{} True{} True{} False{} False{}:
      {==}
    case Game.South{} True{} False{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, False{}, True{}, True{}), Game.South{}))), M.clash(y))
    case Game.South{} True{} False{} True{} False{}:
      {==}
    case Game.South{} True{} False{} False{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(True{}, False{}, False{}, True{}), Game.South{}))), M.clash(y))
    case Game.South{} True{} False{} False{} False{}:
      {==}
    case Game.South{} False{} True{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, True{}, True{}, True{}), Game.South{}))), M.clash(y))
    case Game.South{} False{} True{} True{} False{}:
      {==}
    case Game.South{} False{} True{} False{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, True{}, False{}, True{}), Game.South{}))), M.clash(y))
    case Game.South{} False{} True{} False{} False{}:
      {==}
    case Game.South{} False{} False{} True{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, False{}, True{}, True{}), Game.South{}))), M.clash(y))
    case Game.South{} False{} False{} True{} False{}:
      {==}
    case Game.South{} False{} False{} False{} True{}:
      Empty.absurd(Yes(Bool.not(C.rot_is(M.toward(False{}, False{}, False{}, True{}), Game.South{}))), M.clash(y))
    case Game.South{} False{} False{} False{} False{}:
      {==}

def and_not(a: Bool, b: Bool, y: Yes(Bool.not(b))) -> Yes(Bool.not(Bool.and(a, b))):
  match a:
    case True{}:
      y
    case False{}:
      {==}

def plus(c: Nat) -> Yes(Nat.is_lt(c, Nat.add(c, 1n))):
  match c:
    case 0n:
      {==}
    case 1n+p:
      plus(p)

def less_add(v: Nat, +s: Nat, +p: Yes(Nat.is_lt(0n, s))) -> Yes(Nat.is_lt(v, Nat.add(v, s))):
  match v:
    case 0n:
      p
    case 1n+k:
      less_add(k, s, p)

def ahead_not(+k: G.Block, +p: Nat, +q: Nat, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, b: B.Bounds, +x: Nat, +y: Nat, d: Game.Rot, +i: Yes(U.within(b, p, q, G.size(k))), +pt: Yes(Nat.is_lt(0n, G.size(k))), +o: Yes(B.looks_out(b, x, y, d))) ->
    Yes(Bool.not(C.rot_is(G.touching(G.outside(G.Conveyor{}, B.ahead(4n+x, 4n+y, d, 1n), d, None{}), U.moved(G.Tile{k, p, q, rot, it, to, ls})), d))):
  match b d:
    case B.Bounds{+x0, +y0, +x1, +y1} Game.East{}:
      +s = {G.size(k) : Nat}
      +a1 = {Nat.is_le(x0, p) : Bool}
      +a2 = {Nat.is_le(Nat.add(p, s), x1) : Bool}
      +a3 = {Nat.is_le(y0, q) : Bool}
      +a4 = {Nat.is_le(Nat.add(q, s), y1) : Bool}
      +h1 = {R.and_l(a1, a2, R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a1)}
      +h2 = {R.and_r(a1, a2, R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a2)}
      +h3 = {R.and_l(a3, a4, R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a3)}
      +h4 = {R.and_r(a3, a4, R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a4)}
      toward_not(Game.East{}, Bool.and(Bool.and(Nat.is_lt(4n+y, Nat.add(4n+q, s)), Nat.is_lt(4n+q, Nat.add(4n+y, 1n))), Nat.is_eq(4n+p, Nat.add(5n+x, 1n))), Bool.and(Bool.and(Nat.is_lt(5n+x, Nat.add(4n+p, s)), Nat.is_lt(4n+p, Nat.add(5n+x, 1n))), Nat.is_eq(4n+q, Nat.add(4n+y, 1n))), Bool.and(Bool.and(Nat.is_lt(4n+y, Nat.add(4n+q, s)), Nat.is_lt(4n+q, Nat.add(4n+y, 1n))), Nat.is_eq(Nat.add(4n+p, s), 5n+x)), Bool.and(Bool.and(Nat.is_lt(5n+x, Nat.add(4n+p, s)), Nat.is_lt(4n+p, Nat.add(5n+x, 1n))), Nat.is_eq(Nat.add(4n+q, s), 4n+y)), and_not(Bool.and(Nat.is_lt(4n+y, Nat.add(4n+q, s)), Nat.is_lt(4n+q, Nat.add(4n+y, 1n))), Nat.is_eq(4n+p, Nat.add(5n+x, 1n)), not_e(p, Nat.add(1n+x, 1n), A.lt_trans(p, 1n+x, Nat.add(1n+x, 1n), A.lt_le_trans(p, x1, 1n+x, A.lt_le_trans(p, Nat.add(p, s), x1, less_add(p, s, pt), h2), o), plus(x)))))
    case B.Bounds{+x0, +y0, +x1, +y1} Game.North{}:
      +s = {G.size(k) : Nat}
      +a1 = {Nat.is_le(x0, p) : Bool}
      +a2 = {Nat.is_le(Nat.add(p, s), x1) : Bool}
      +a3 = {Nat.is_le(y0, q) : Bool}
      +a4 = {Nat.is_le(Nat.add(q, s), y1) : Bool}
      +h1 = {R.and_l(a1, a2, R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a1)}
      +h2 = {R.and_r(a1, a2, R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a2)}
      +h3 = {R.and_l(a3, a4, R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a3)}
      +h4 = {R.and_r(a3, a4, R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a4)}
      toward_not(Game.North{}, Bool.and(Bool.and(Nat.is_lt(5n+y, Nat.add(4n+q, s)), Nat.is_lt(4n+q, Nat.add(5n+y, 1n))), Nat.is_eq(4n+p, Nat.add(4n+x, 1n))), Bool.and(Bool.and(Nat.is_lt(4n+x, Nat.add(4n+p, s)), Nat.is_lt(4n+p, Nat.add(4n+x, 1n))), Nat.is_eq(4n+q, Nat.add(5n+y, 1n))), Bool.and(Bool.and(Nat.is_lt(5n+y, Nat.add(4n+q, s)), Nat.is_lt(4n+q, Nat.add(5n+y, 1n))), Nat.is_eq(Nat.add(4n+p, s), 4n+x)), Bool.and(Bool.and(Nat.is_lt(4n+x, Nat.add(4n+p, s)), Nat.is_lt(4n+p, Nat.add(4n+x, 1n))), Nat.is_eq(Nat.add(4n+q, s), 5n+y)), and_not(Bool.and(Nat.is_lt(4n+x, Nat.add(4n+p, s)), Nat.is_lt(4n+p, Nat.add(4n+x, 1n))), Nat.is_eq(4n+q, Nat.add(5n+y, 1n)), not_e(q, Nat.add(1n+y, 1n), A.lt_trans(q, 1n+y, Nat.add(1n+y, 1n), A.lt_le_trans(q, y1, 1n+y, A.lt_le_trans(q, Nat.add(q, s), y1, less_add(q, s, pt), h4), o), plus(y)))))
    case B.Bounds{+x0, +y0, +x1, +y1} Game.West{}:
      +s = {G.size(k) : Nat}
      +a1 = {Nat.is_le(x0, p) : Bool}
      +a2 = {Nat.is_le(Nat.add(p, s), x1) : Bool}
      +a3 = {Nat.is_le(y0, q) : Bool}
      +a4 = {Nat.is_le(Nat.add(q, s), y1) : Bool}
      +h1 = {R.and_l(a1, a2, R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a1)}
      +h2 = {R.and_r(a1, a2, R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a2)}
      +h3 = {R.and_l(a3, a4, R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a3)}
      +h4 = {R.and_r(a3, a4, R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a4)}
      toward_not(Game.West{}, Bool.and(Bool.and(Nat.is_lt(4n+y, Nat.add(4n+q, s)), Nat.is_lt(4n+q, Nat.add(4n+y, 1n))), Nat.is_eq(4n+p, Nat.add(3n+x, 1n))), Bool.and(Bool.and(Nat.is_lt(3n+x, Nat.add(4n+p, s)), Nat.is_lt(4n+p, Nat.add(3n+x, 1n))), Nat.is_eq(4n+q, Nat.add(4n+y, 1n))), Bool.and(Bool.and(Nat.is_lt(4n+y, Nat.add(4n+q, s)), Nat.is_lt(4n+q, Nat.add(4n+y, 1n))), Nat.is_eq(Nat.add(4n+p, s), 3n+x)), Bool.and(Bool.and(Nat.is_lt(3n+x, Nat.add(4n+p, s)), Nat.is_lt(4n+p, Nat.add(3n+x, 1n))), Nat.is_eq(Nat.add(4n+q, s), 4n+y)), and_not(Bool.and(Nat.is_lt(4n+y, Nat.add(4n+q, s)), Nat.is_lt(4n+q, Nat.add(4n+y, 1n))), Nat.is_eq(Nat.add(4n+p, s), 3n+x), not_g(1n+Nat.add(p, s), x, A.le_lt_trans(x, Nat.add(p, s), 1n+Nat.add(p, s), A.le_trans(x, p, Nat.add(p, s), A.le_trans(x, x0, p, o, h1), A.le_add_r(p, s)), A.lt_succ(Nat.add(p, s))))))
    case B.Bounds{+x0, +y0, +x1, +y1} Game.South{}:
      +s = {G.size(k) : Nat}
      +a1 = {Nat.is_le(x0, p) : Bool}
      +a2 = {Nat.is_le(Nat.add(p, s), x1) : Bool}
      +a3 = {Nat.is_le(y0, q) : Bool}
      +a4 = {Nat.is_le(Nat.add(q, s), y1) : Bool}
      +h1 = {R.and_l(a1, a2, R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a1)}
      +h2 = {R.and_r(a1, a2, R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a2)}
      +h3 = {R.and_l(a3, a4, R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a3)}
      +h4 = {R.and_r(a3, a4, R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), i)) : Yes(a4)}
      toward_not(Game.South{}, Bool.and(Bool.and(Nat.is_lt(3n+y, Nat.add(4n+q, s)), Nat.is_lt(4n+q, Nat.add(3n+y, 1n))), Nat.is_eq(4n+p, Nat.add(4n+x, 1n))), Bool.and(Bool.and(Nat.is_lt(4n+x, Nat.add(4n+p, s)), Nat.is_lt(4n+p, Nat.add(4n+x, 1n))), Nat.is_eq(4n+q, Nat.add(3n+y, 1n))), Bool.and(Bool.and(Nat.is_lt(3n+y, Nat.add(4n+q, s)), Nat.is_lt(4n+q, Nat.add(3n+y, 1n))), Nat.is_eq(Nat.add(4n+p, s), 4n+x)), Bool.and(Bool.and(Nat.is_lt(4n+x, Nat.add(4n+p, s)), Nat.is_lt(4n+p, Nat.add(4n+x, 1n))), Nat.is_eq(Nat.add(4n+q, s), 3n+y)), and_not(Bool.and(Nat.is_lt(4n+x, Nat.add(4n+p, s)), Nat.is_lt(4n+p, Nat.add(4n+x, 1n))), Nat.is_eq(Nat.add(4n+q, s), 3n+y), not_g(1n+Nat.add(q, s), y, A.le_lt_trans(y, Nat.add(q, s), 1n+Nat.add(q, s), A.le_trans(y, q, Nat.add(q, s), A.le_trans(y, y0, q, o, h3), A.le_add_r(q, s)), A.lt_succ(Nat.add(q, s))))))

def out_aside(+d: Game.Rot, at: Game.Link, +t: G.Tile, +y: Yes(Bool.not(C.rot_is(G.touching(G.outside(G.Conveyor{}, at, d, None{}), t), d)))) -> Yes(Bool.or(V.off_tile(G.outside(G.Conveyor{}, at, d, None{}), t), C.points_off(G.outside(G.Conveyor{}, at, d, None{}), t))):
  match at:
    case Game.Link{+x, +w}:
      T.or_r(V.off_tile(G.outside(G.Conveyor{}, Game.Link{x, w}, d, None{}), t), C.points_off(G.outside(G.Conveyor{}, Game.Link{x, w}, d, None{}), t), y)

def drain_aside(direct: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, rest: G.Drains, +t: G.Tile, +n: Yes(Bool.not(C.rot_is(G.touching(G.outside(G.Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{}), t), dir))), +a: Yes(aside(G.drain_extra(rest), t)), +b: Yes(aside(G.voids_of(rest), t))) ->
    M.Both(Yes(aside(G.drain_extra(G.drain(direct, x, y, dir, rest)), t)), Yes(aside(G.voids_of(G.drain(direct, x, y, dir, rest)), t))):
  match direct rest:
    case True{} G.Drains{+es, +vs}:
      +v = {G.outside(G.Void{}, B.ahead(x, y, dir, 1n), dir, None{}) : G.Tile}
      (a, R.and_i(Bool.or(V.off_tile(v, t), C.points_off(v, t)), aside(vs, t), T.or_l(V.off_tile(v, t), C.points_off(v, t), W.void_clear(B.ahead(x, y, dir, 1n), dir, t)), b))
    case False{} G.Drains{+es, +vs}:
      +v = {G.outside(G.Void{}, B.ahead(x, y, dir, 2n), dir, None{}) : G.Tile}
      +c = {G.outside(G.Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{}) : G.Tile}
      (R.and_i(Bool.or(V.off_tile(c, t), C.points_off(c, t)), aside(es, t), out_aside(dir, B.ahead(x, y, dir, 1n), t, n), a),
        R.and_i(Bool.or(V.off_tile(v, t), C.points_off(v, t)), aside(vs, t), T.or_l(V.off_tile(v, t), C.points_off(v, t), W.void_clear(B.ahead(x, y, dir, 2n), dir, t)), b))

# THE BELT OF AN OUTLET POINTS AWAY from every tile t of the box.
def drains_aside(outs: +List<P.Outlet>, +ts: +List<G.Tile>, +ts0: +List<G.Tile>, +b: B.Bounds, +k: G.Block, +p: Nat, +q: Nat, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +i: Yes(U.within(b, p, q, G.size(k))), +pt: Yes(Nat.is_lt(0n, G.size(k))), +h: Yes(L.outlets_ok(outs, ts0, b))) ->
    M.Both(Yes(aside(G.drain_extra(G.drains(outs, ts)), U.moved(G.Tile{k, p, q, rot, it, to, ls}))), Yes(aside(G.voids_of(G.drains(outs, ts)), U.moved(G.Tile{k, p, q, rot, it, to, ls})))):
  match outs:
    case Nil{}:
      ({==}, {==})
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      +t = {U.moved(G.Tile{k, p, q, rot, it, to, ls}) : G.Tile}
      +o1 = {L.outlet_at(G.find(ts0, 0n, x, y), b, x, y, dir) : Bool}
      +ds = {G.drains(rest, ts) : G.Drains}
      +z = {drains_aside(rest, ts, ts0, b, k, p, q, rot, it, to, ls, i, pt, M.right(o1, L.outlets_ok(rest, ts0, b), h)) : M.Both(Yes(aside(G.drain_extra(ds), t)), Yes(aside(G.voids_of(ds), t)))}
      +lk = {M.fst(Yes(B.looks_out(b, x, y, dir)), Yes(W.spot_is(U.Ports{}, G.find(ts0, 0n, x, y), ts0)), W.out_at(G.find(ts0, 0n, x, y), b, x, y, dir, ts0, M.left(o1, L.outlets_ok(rest, ts0, b), h))) : Yes(B.looks_out(b, x, y, dir))}
      drain_aside(G.faces_out(G.find(ts, 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, ds, t, ahead_not(k, p, q, rot, it, to, ls, b, x, y, dir, i, pt, lk),
        M.fst(Yes(aside(G.drain_extra(ds), t)), Yes(aside(G.voids_of(ds), t)), z), M.snd(Yes(aside(G.drain_extra(ds), t)), Yes(aside(G.voids_of(ds), t)), z))

# ---- The one inlet ----

def pair(+a: Bool, +b: Bool, x: Yes(a), y: Yes(b)) -> Yes(Bool.and(Bool.and(a, True{}), Bool.and(b, True{}))):
  R.and_i(Bool.and(a, True{}), Bool.and(b, True{}), R.and_i(a, True{}, x, {==}), R.and_i(b, True{}, y, {==}))

def beam_link(+b: G.Block, at: Game.Link, +rot: Game.Rot, +x: Nat, +y: Nat, +ps: +List<G.Tile>, +k: Nat, +o: Yes(F.off(k, G.spot_index(G.find(ps, 0n, x, y))))) -> Yes(V.way_ok(G.link_way(ps, G.outside(b, at, rot, Some{Game.Link{x, y}})), k)):
  match at:
    case Game.Link{+p, +q}:
      hit_away(G.find(ps, 0n, x, y), b, p, q, x, y, k, o)

def led_link(e: G.Entry, +s: Maybe<&2, G.Spot>, +k0: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +ps: +List<G.Tile>, +k: Nat, +o: Yes(F.off(k, G.spot_index(G.find(ps, 0n, x, y)))), +fl: Yes(entry_flat(e))) ->
    Yes(Bool.and(links_ok(G.cons_tile(V.extra_led(G.led(e, s, k0, x, y, from, item, rate)), Nil{}), ps, k), no_tray(G.cons_tile(V.extra_led(G.led(e, s, k0, x, y, from, item, rate)), Nil{})))):
  match e:
    case G.Direct{}:
      {==}
    case G.Pushed{+b}:
      +w = {G.outside(b, B.ahead(x, y, from, 1n), B.back(from), None{}) : G.Tile}
      pair(V.way_ok(G.link_way(ps, w), k), Bool.not(G.tray_tile(Some{w})), bare_link(ps, b, B.ahead(x, y, from, 1n), B.back(from), k), tray_out(b, B.ahead(x, y, from, 1n), B.back(from), None{}, fl))
    case G.Beamed{+b}:
      +w = {G.outside(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}}) : G.Tile}
      pair(V.way_ok(G.link_way(ps, w), k), Bool.not(G.tray_tile(Some{w})), beam_link(b, B.ahead(x, y, from, 2n), B.back(from), x, y, ps, k, o), tray_out(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}}, fl))

def one_extra(l: G.Led, k0: Nat) -> {G.extra_of(G.join(l, k0, G.Leads{Nil{}, Nil{}, Nil{}})) == G.cons_tile(V.extra_led(l), Nil{}) : +List<G.Tile>}:
  match l:
    case G.Led{extra, lead, own}:
      {==}

def lead_links(+x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +ts: +List<G.Tile>, +k0: Nat, +ps: +List<G.Tile>, +k: Nat, +o: Yes(F.off(k, G.spot_index(G.find(ps, 0n, 4n+x, 4n+y))))) ->
    Yes(Bool.and(links_ok(G.extra_of(G.leads([G.Inlet{x, y, from, item, rate}], ts, k0)), ps, k), no_tray(G.extra_of(G.leads([G.Inlet{x, y, from, item, rate}], ts, k0))))):
  +sp = {G.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, G.Spot>}
  +e = {G.entry_kind(sp, from, rate) : G.Entry}
  +d = {G.led(e, sp, k0, 4n+x, 4n+y, from, item, rate) : G.Led}
  %Equal.sym(+List<G.Tile>, G.extra_of(G.join(d, k0, G.Leads{Nil{}, Nil{}, Nil{}})), G.cons_tile(V.extra_led(d), Nil{}), one_extra(d, k0)) : Yes(Bool.and(links_ok(_, ps, k), no_tray(_)))
  led_link(e, sp, k0, 4n+x, 4n+y, from, item, rate, ps, k, o, kind_flat(sp, from, rate))

# It leads to no other tile k of the print ts.
def lead_away(+x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +ts: +List<G.Tile>, +k0: Nat, +k: Nat, +o: Yes(F.off(k, G.spot_index(G.find(ts, 0n, 4n+x, 4n+y)))), +l: Yes(Nat.is_lt(k, k0))) ->
    Yes(V.leads_off(G.leads_of(G.leads([G.Inlet{x, y, from, item, rate}], ts, k0)), k)):
  +sp = {G.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, G.Spot>}
  +e = {G.entry_kind(sp, from, rate) : G.Entry}
  +d = {G.led(e, sp, k0, 4n+x, 4n+y, from, item, rate) : G.Led}
  V.join_off(d, k0, G.Leads{Nil{}, Nil{}, Nil{}}, k, V.led_any(e, sp, k0, 4n+x, 4n+y, from, item, rate, k, o, l), {==})
