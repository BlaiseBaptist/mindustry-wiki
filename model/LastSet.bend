import Base
import ./BlockPlace.bend as BP
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastCanon.bend as K
import ./LastLoose.bend as Z
import ./LastMoved.bend as V
import ./LastPairs.bend as Q
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A print anywhere on the map, with whatever stands in the links that don't count, starts as the clean copy of it at the corner 0, 0.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# ---- What the start asks of the site ----

def dry_spot_up(s: Maybe<&2, B.Spot>, +bx: Bool, +by: Bool) -> {Z.dry_spot(s) == Z.dry_spot(BP.up_spot(s, bx, by)) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, r, i, to, ls}}}:
      {==}

def dry_up(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +bx: Bool, +by: Bool) -> {Z.dry(ins, ts) == Z.dry(BP.up_ins(ins, bx, by), BP.up_tiles(ts, bx, by)) : Bool}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +was = {Z.dry(P.Inlet{x, y, from, item, rate} <> r, ts) : Bool}
      +s = {B.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, B.Spot>}
      %BP.find4_up(ts, 0n, x, y, bx, by) : {was == Z.dry_spot(_) && Z.dry(BP.up_ins(r, bx, by), BP.up_tiles(ts, bx, by)) : Bool}
      %dry_spot_up(s, bx, by) : {was == _ && Z.dry(BP.up_ins(r, bx, by), BP.up_tiles(ts, bx, by)) : Bool}
      %dry_up(r, ts, bx, by) : {was == Z.dry_spot(s) && _ : Bool}
      {==}

def dry_spot_cut(s: Maybe<&2, B.Spot>) -> {Z.dry_spot(s) == Z.dry_spot(Z.cut_spot(s)) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, r, i, to, ls}}}:
      {==}

def dry_cut(ins: +List<P.Inlet>, +ts: +List<B.Tile>) -> {Z.dry(ins, ts) == Z.dry(ins, Z.cuts(ts)) : Bool}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +was = {Z.dry(P.Inlet{x, y, from, item, rate} <> r, ts) : Bool}
      +s = {B.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, B.Spot>}
      %Z.find_cut(ts, 0n, 4n+x, 4n+y) : {was == Z.dry_spot(_) && Z.dry(r, Z.cuts(ts)) : Bool}
      %dry_spot_cut(s) : {was == _ && Z.dry(r, Z.cuts(ts)) : Bool}
      %dry_cut(r, ts) : {was == Z.dry_spot(s) && _ : Bool}
      {==}

def overlap_cut(p: B.Tile, q: B.Tile) -> {B.overlap(p, q) == B.overlap(Z.cut(p), Z.cut(q)) : Bool}:
  match p q:
    case B.Tile{b, x, y, r, i, to, ls} B.Tile{b2, x2, y2, r2, i2, to2, ls2}:
      {==}

def clear_cut(qs: +List<B.Tile>, +p: B.Tile) -> {B.clear_of(qs, p) == B.clear_of(Z.cuts(qs), Z.cut(p)) : Bool}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      %overlap_cut(p, q) : {B.clear_of(q <> r, p) == Bool.not(_) && B.clear_of(Z.cuts(r), Z.cut(p)) : Bool}
      %clear_cut(r, p) : {B.clear_of(q <> r, p) == Bool.not(B.overlap(p, q)) && _ : Bool}
      {==}

def apart_cut(ps: +List<B.Tile>) -> {B.apart(ps) == B.apart(Z.cuts(ps)) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      %clear_cut(r, p) : {B.apart(p <> r) == _ && B.apart(Z.cuts(r)) : Bool}
      %apart_cut(r) : {B.apart(p <> r) == B.clear_of(r, p) && _ : Bool}
      {==}

# No plastanium conveyor, no two blocks on one place, no inlet at a bridge.
def calm(+d: B.Design) -> Bool:
  Bool.not(B.has_tray(B.places_of(B.site(d)))) && (B.apart(B.places_of(B.site(d))) && Z.dry(L.inlets(d), B.shift(B.tiles_of(d))))

def shift_tiles_up(d: B.Design, +bx: Bool, +by: Bool) -> {Z.dry(L.inlets(d), B.shift(B.tiles_of(d))) == Z.dry(L.inlets(BP.up_design(d, bx, by)), B.shift(B.tiles_of(BP.up_design(d, bx, by)))) : Bool}:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, +ins, outs, gr}:
      %BP.shift_up(tiles, bx, by) : {Z.dry(ins, B.shift(tiles)) == Z.dry(BP.up_ins(ins, bx, by), _) : Bool}
      dry_up(ins, B.shift(tiles), bx, by)

def calm_up(+d: B.Design, +bx: Bool, +by: Bool) -> {calm(d) == calm(BP.up_design(d, bx, by)) : Bool}:
  +ps = {B.places_of(B.site(d)) : +List<B.Tile>}
  %shift_tiles_up(d, bx, by) : {calm(d) == Bool.not(B.has_tray(B.places_of(B.site(BP.up_design(d, bx, by))))) && (B.apart(B.places_of(B.site(BP.up_design(d, bx, by)))) && _) : Bool}
  +y = {Z.dry(L.inlets(d), B.shift(B.tiles_of(d))) : Bool}
  %BP.site_up(d, bx, by) : {calm(d) == Bool.not(B.has_tray(B.places_of(_))) && (B.apart(B.places_of(_)) && y) : Bool}
  %BP.places_up(B.site(d), bx, by) : {calm(d) == Bool.not(B.has_tray(_)) && (B.apart(_) && y) : Bool}
  %BP.has_tray_up(ps, bx, by) : {calm(d) == Bool.not(_) && (B.apart(BP.up_tiles(ps, bx, by)) && y) : Bool}
  %BP.apart_up(ps, bx, by) : {calm(d) == Bool.not(B.has_tray(ps)) && (_ && y) : Bool}
  {==}

def calm_move(dx: Nat, dy: Nat, +d: B.Design) -> {calm(d) == calm(BP.move(d, dx, dy)) : Bool}:
  match dx dy:
    case 0n 0n:
      %Equal.sym(B.Design, BP.move(d, 0n, 0n), d, BP.z_design(d)) : {calm(d) == calm(_) : Bool}
      {==}
    case 0n 1n++p:
      %BP.y_design(d, p) : {calm(d) == calm(_) : Bool}
      Equal.trans(Bool, calm(d), calm(BP.move(d, 0n, p)), calm(BP.up_design(BP.move(d, 0n, p), False{}, True{})), calm_move(0n, p, d), calm_up(BP.move(d, 0n, p), False{}, True{}))
    case 1n++p +dy:
      %BP.x_design(d, p, dy) : {calm(d) == calm(_) : Bool}
      Equal.trans(Bool, calm(d), calm(BP.move(d, p, dy)), calm(BP.up_design(BP.move(d, p, dy), True{}, False{})), calm_move(p, dy, d), calm_up(BP.move(d, p, dy), True{}, False{}))

# ---- The start ----

def dock_calm(b: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +n: Yes(Bool.not(b))) -> Yes(Bool.not(B.short_of(B.docked(b, ps, os)))):
  match b:
    case True{}:
      Empty.absurd(Yes(Bool.not(B.short_of(B.docked(True{}, ps, os)))), M.clash(n))
    case False{}:
      {==}

def dock_free(s: B.Site, +l: B.Luck, +n: Yes(Bool.not(B.has_tray(B.places_of(s))))) -> Yes(Bool.not(B.dock_short(s, l))):
  match s:
    case B.Site{+ps, feeds, nodes, own}:
      dock_calm(B.has_tray(ps), ps, B.orders_of(l), n)

# Two prints with the same blocks and ports and the same linked pairs, the second one calm: both start alike, and the first can start.
def Same(+f: B.Design, +u: B.Design, +on: +List<Bool>, +l: B.Luck) -> Data:
  M.Both(Yes(K.stands(f, l)), {K.fresh(f, on, l) == K.fresh(u, on, l) : B.Live})

def same_print(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gr: +List<Game.Link>, +gr2: +List<Game.Link>, +on: +List<Bool>, +l: B.Luck,
    +c: Yes(calm(B.Design{B.Layout{w, h, us}, ins, outs, gr2})), +mo: Yes(B.all_modelled(ts)), +e: {Z.cuts(ts) == Z.cuts(us) : +List<B.Tile>},
    +pr: {Z.pairs(B.Design{B.Layout{w, h, ts}, ins, outs, gr}) == Z.pairs(B.Design{B.Layout{w, h, us}, ins, outs, gr2}) : +List<Maybe<&2, B.Way>>}) ->
    Same(B.Design{B.Layout{w, h, ts}, ins, outs, gr}, B.Design{B.Layout{w, h, us}, ins, outs, gr2}, on, l):
  +f = {B.Design{B.Layout{w, h, ts}, ins, outs, gr} : B.Design}
  +u = {B.Design{B.Layout{w, h, us}, ins, outs, gr2} : B.Design}
  +pu = {B.places_of(B.site(u)) : +List<B.Tile>}
  +pf = {B.places_of(B.site(f)) : +List<B.Tile>}
  +c1 = {M.left(Bool.not(B.has_tray(pu)), B.apart(pu) && Z.dry(ins, B.shift(us)), c) : Yes(Bool.not(B.has_tray(pu)))}
  +c2 = {M.right(Bool.not(B.has_tray(pu)), B.apart(pu) && Z.dry(ins, B.shift(us)), c) : Yes(B.apart(pu) && Z.dry(ins, B.shift(us)))}
  +ap = {M.left(B.apart(pu), Z.dry(ins, B.shift(us)), c2) : Yes(B.apart(pu))}
  +yu = {M.right(B.apart(pu), Z.dry(ins, B.shift(us)), c2) : Yes(Z.dry(ins, B.shift(us)))}
  +cy = {Equal.trans(+List<B.Tile>, Z.cuts(B.shift(ts)), B.shift(Z.cuts(ts)), Z.cuts(B.shift(us)), Z.shift_cut(ts),
    Equal.trans(+List<B.Tile>, B.shift(Z.cuts(ts)), B.shift(Z.cuts(us)), Z.cuts(B.shift(us)), Equal.cong(+List<B.Tile>, +List<B.Tile>, z => B.shift(z), Z.cuts(ts), Z.cuts(us), e),
      Equal.sym(+List<B.Tile>, Z.cuts(B.shift(us)), B.shift(Z.cuts(us)), Z.shift_cut(us)))) : {Z.cuts(B.shift(ts)) == Z.cuts(B.shift(us)) : +List<B.Tile>}}
  +yf = {Equal.trans(Bool, Z.dry(ins, B.shift(ts)), Z.dry(ins, Z.cuts(B.shift(ts))), True{}, dry_cut(ins, B.shift(ts)),
    Equal.trans(Bool, Z.dry(ins, Z.cuts(B.shift(ts))), Z.dry(ins, Z.cuts(B.shift(us))), True{}, Equal.cong(+List<B.Tile>, Bool, z => Z.dry(ins, z), Z.cuts(B.shift(ts)), Z.cuts(B.shift(us)), cy),
      Equal.trans(Bool, Z.dry(ins, Z.cuts(B.shift(us))), Z.dry(ins, B.shift(us)), True{}, Equal.sym(Bool, Z.dry(ins, B.shift(us)), Z.dry(ins, Z.cuts(B.shift(us))), dry_cut(ins, B.shift(us))), yu))) : Yes(Z.dry(ins, B.shift(ts)))}
  +g = {Z.ground_of(B.shift(Z.cuts(us)), ins, outs) : +List<B.Tile>}
  +gu = {Z.places_cut(w, h, us, ins, outs, gr2, yu) : {Z.cuts(pu) == g : +List<B.Tile>}}
  +gf = {Equal.trans(+List<B.Tile>, Z.cuts(pf), Z.ground_of(B.shift(Z.cuts(ts)), ins, outs), Z.cuts(pu), Z.places_cut(w, h, ts, ins, outs, gr, yf),
    Equal.trans(+List<B.Tile>, Z.ground_of(B.shift(Z.cuts(ts)), ins, outs), g, Z.cuts(pu), Equal.cong(+List<B.Tile>, +List<B.Tile>, z => Z.ground_of(B.shift(z), ins, outs), Z.cuts(ts), Z.cuts(us), e),
      Equal.sym(+List<B.Tile>, Z.cuts(pu), g, gu))) : {Z.cuts(pf) == Z.cuts(pu) : +List<B.Tile>}}
  +tr = {Equal.trans(Bool, B.has_tray(pf), B.has_tray(Z.cuts(pf)), B.has_tray(pu), Z.has_tray_cut(pf),
    Equal.trans(Bool, B.has_tray(Z.cuts(pf)), B.has_tray(Z.cuts(pu)), B.has_tray(pu), Equal.cong(+List<B.Tile>, Bool, z => B.has_tray(z), Z.cuts(pf), Z.cuts(pu), gf),
      Equal.sym(Bool, B.has_tray(pu), B.has_tray(Z.cuts(pu)), Z.has_tray_cut(pu)))) : {B.has_tray(pf) == B.has_tray(pu) : Bool}}
  +af = {Equal.trans(Bool, B.apart(pf), B.apart(Z.cuts(pf)), True{}, apart_cut(pf),
    Equal.trans(Bool, B.apart(Z.cuts(pf)), B.apart(Z.cuts(pu)), True{}, Equal.cong(+List<B.Tile>, Bool, z => B.apart(z), Z.cuts(pf), Z.cuts(pu), gf),
      Equal.trans(Bool, B.apart(Z.cuts(pu)), B.apart(pu), True{}, Equal.sym(Bool, B.apart(pu), B.apart(Z.cuts(pu)), apart_cut(pu)), ap))) : Yes(B.apart(pf))}
  +nf = {Equal.trans(Bool, Bool.not(B.has_tray(pf)), Bool.not(B.has_tray(pu)), True{}, Equal.cong(Bool, Bool, z => Bool.not(z), B.has_tray(pf), B.has_tray(pu), tr), c1) : Yes(Bool.not(B.has_tray(pf)))}
  +no = {Equal.trans(Bool, B.has_tray(g), B.has_tray(Z.cuts(pu)), False{}, Equal.cong(+List<B.Tile>, Bool, z => B.has_tray(z), g, Z.cuts(pu), Equal.sym(+List<B.Tile>, Z.cuts(pu), g, gu)),
    Equal.trans(Bool, B.has_tray(Z.cuts(pu)), B.has_tray(pu), False{}, Equal.sym(Bool, B.has_tray(pu), B.has_tray(Z.cuts(pu)), Z.has_tray_cut(pu)), K.no_true(B.has_tray(pu), c1))) : {B.has_tray(g) == False{} : Bool}}
  (M.joined(B.all_modelled(ts) && B.apart(pf), Bool.not(B.dock_short(B.site(f), l)), M.joined(B.all_modelled(ts), B.apart(pf), mo, af), dock_free(B.site(f), l, nf)),
    Z.same_start(w, h, ts, us, ins, outs, gr, gr2, on, l, yf, yu, no, e, pr))
