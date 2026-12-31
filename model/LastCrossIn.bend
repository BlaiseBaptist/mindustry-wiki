import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Flow.bend as Fl
import ./Game.bend as Game
import ./Handover.bend as H
import ./Last.bend as La
import ./LastBoard.bend as K
import ./LastCrossFed.bend as CF
import ./LastCrossLone.bend as CO
import ./LastHere.bend as LH
import ./LastPlace.bend as G
import ./LastRim.bend as D
import ./LastShape.bend as N
import ./LastStand.bend as T
import ./Law.bend as L
import ./Machine.bend as M
import ./NoTight.bend as NT
import ./OneInlet.bend as OI
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./RestJoin.bend as RJ
import ./Served.bend as Sv
import ./SharedSize.bend as SS
import ./Tight.bend as Ti
import ./Yield.bend as Yi

# No listed print of at most 23 tiles with a crossed inlet works. LastCrossFed says it for the ten shapes of 22 tiles; here
# comes what is around it: which inlet is crossed, the size, and the law that RestJoin asks for.

# ---- Which inlet ----

def Hit(+ins: +List<P.Inlet>, +ts: +List<B.Tile>) -> Type:
  &n:Nat -> (&p:P.Inlet -> (C.InAt(ins, n, p) & (M.Yes(H.raw(C.in_item(p))) & M.Yes(C.crossed_at(C.find_at(ts, C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))))))

def hit_next(+a: P.Inlet, +r: +List<P.Inlet>, +ts: +List<B.Tile>, x: Hit(r, ts)) -> Hit(Con{a, r}, ts):
  (+n, x1) = x
  (+p, x2) = x1
  (+e, x3) = x2
  (+rw, c) = x3
  (1n+n, (p, (e, (rw, c))))

def hit(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +tiles: +List<B.Tile>, +b: B.Bounds, +ok: M.Yes(B.inlets_ok(ins, tiles, b)), +h: M.Yes(C.crossed_in(ins, ts))) -> Hit(ins, ts):
  match ins:
    case Nil{}:
      Empty.absurd(Hit(Nil{}, ts), M.clash(h))
    case Con{P.Inlet{+x, +y, +s, +i, +rate}, +r}:
      +k = {B.inlet_at(B.find(tiles, 0n, x, y), b, x, y, s, i, rate) : Bool}
      hit_or(P.Inlet{x, y, s, i, rate}, r, ts, tiles, b, C.inlet_raw(B.find(tiles, 0n, x, y), b, x, y, s, i, rate, M.left(k, B.inlets_ok(r, tiles, b), ok)), M.right(k, B.inlets_ok(r, tiles, b), ok), C.either(C.crossed_at(C.find_at(ts, C.port_cell(x, y), 0n), x, y, s, rate), C.crossed_in(r, ts), h))

def hit_or(+p: P.Inlet, +r: +List<P.Inlet>, +ts: +List<B.Tile>, +tiles: +List<B.Tile>, +b: B.Bounds, +rw: M.Yes(H.raw(C.in_item(p))), +ok: M.Yes(B.inlets_ok(r, tiles, b)), x: M.Yes(C.crossed_at(C.find_at(ts, C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))) | M.Yes(C.crossed_in(r, ts))) -> Hit(Con{p, r}, ts):
  match x:
    case Inl{c}:
      (0n, (p, ({==}, (rw, c))))
    case Inr{+c}:
      hit_next(p, r, ts, hit(r, ts, tiles, b, ok, c))

# ---- The strip ----

def ground(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +wo: C.World(tiles, ins, outs), s: N.Shaped(t, tiles)) -> CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)):
  (+bx, dr) = s
  +g = {N.frame(t) : G.Frame}
  +f = {N.foot(t) : +List<K.Sides>}
  +ap = {C.world_apart(tiles, ins, outs, wo) : M.Yes(B.apart(C.ground(tiles, ins, outs)))}
  +b1 = {G.beside_ok(G.seats_of(g), g, f) : Bool}
  +b2 = {G.seats_ok(G.seats_of(g), g, f) : Bool}
  +b3 = {T.ones(G.seats_of(g), G.cells_of(g)) : Bool}
  +b4 = {G.numbered(G.ovens_of(g), G.ovens_of(g), 0n) : Bool}
  +b5 = {D.rims(G.seats_of(g), g, f, 1n+N.wide(t), 1n+N.high(t)) : Bool}
  +l = {M.left(b1 && (b2 && b3), b4 && b5, N.tables_ok(t)) : M.Yes(b1 && (b2 && b3))}
  +r = {M.right(b1 && (b2 && b3), b4 && b5, N.tables_ok(t)) : M.Yes(b4 && b5)}
  ((ap, (M.left(b1, b2 && b3, l), (M.left(b2, b3, M.right(b1, b2 && b3, l)), M.right(b2, b3, M.right(b1, b2 && b3, l))))),
    (M.left(b4, b5, r), ((wo, LH.all_here(tiles, g, N.left_of(tiles), N.low_of(tiles), N.wide(t), N.high(t), N.corners(t), (bx, (C.apart_left(B.shift(tiles), C.rim_of(tiles, ins, outs), ap), (dr, N.table_ok(t)))))),
      (bx, (M.right(b4, b5, r), wo)))))

def by_item(i: M.Item, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +t: N.Ten, +sh: N.Shaped(t, tiles), +wo: C.World(tiles, ins, outs), +co: {B.inlets_of(ins, M.Coal{}) == 1n : Nat}, +sa: {B.inlets_of(ins, M.Sand{}) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +ei: {C.in_item(p) == i : M.Item}, +rw: M.Yes(H.raw(i)), +ts: +List<B.Tile>, +ets: {ts == C.ground(tiles, ins, outs) : +List<B.Tile>}, +cr: M.Yes(C.crossed_at(C.find_at(ts, C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)))) -> Empty:
  match i:
    case M.Coal{}:
      CF.no_cross(w, h, grid, t, tiles, ins, outs, ground(t, tiles, ins, outs, wo, sh), hk, sh, K.Coal{}, K.Sand{}, {==}, {==}, {==}, co, sa, n, p, ep, (%Equal.sym(M.Item, C.in_item(p), M.Coal{}, ei) : M.Yes(M.same_item(_, M.Coal{}))
        {==}), (%ets : M.Yes(C.crossed_at(C.find_at(_, C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)))
          cr))
    case M.Sand{}:
      CF.no_cross(w, h, grid, t, tiles, ins, outs, ground(t, tiles, ins, outs, wo, sh), hk, sh, K.Sand{}, K.Coal{}, {==}, {==}, {==}, sa, co, n, p, ep, (%Equal.sym(M.Item, C.in_item(p), M.Sand{}, ei) : M.Yes(M.same_item(_, M.Sand{}))
        {==}), (%ets : M.Yes(C.crossed_at(C.find_at(_, C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)))
          cr))
    case M.Silicon{}:
      M.clash(rw)

def strip_hit(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +t: N.Ten, +sh: N.Shaped(t, tiles), +wo: C.World(tiles, ins, outs), +one: M.Yes(OI.single(B.Design{B.Layout{w, h, tiles}, ins, outs, grid})), x: Hit(ins, C.ground(tiles, ins, outs))) -> Empty:
  (+n, x1) = x
  (+p, x2) = x1
  (+e, x3) = x2
  (+rw, c) = x3
  +a = {Nat.is_eq(B.inlets_of(ins, M.Coal{}), 1n) : Bool}
  +b = {Nat.is_eq(B.inlets_of(ins, M.Sand{}), 1n) : Bool}
  by_item(C.in_item(p), w, h, tiles, ins, outs, grid, hk, t, sh, wo, C.nat_true(B.inlets_of(ins, M.Coal{}), 1n, M.left(a, b, one)), C.nat_true(B.inlets_of(ins, M.Sand{}), 1n, M.right(a, b, one)), n, p, e, {==}, rw, C.ground(tiles, ins, outs), {==}, c)

def strip_sh(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +wo: C.World(tiles, ins, outs), +one: M.Yes(OI.single(B.Design{B.Layout{w, h, tiles}, ins, outs, grid})), +cr: M.Yes(C.crossed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid})), +t: N.Ten, +sh: N.Shaped(t, tiles)) -> Empty:
  strip_hit(w, h, tiles, ins, outs, grid, hk, t, sh, wo, one, hit(ins, C.ground(tiles, ins, outs), tiles, B.bounds(tiles), C.world_ins(tiles, ins, outs, wo), cr))

def strip_go(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +wo: C.World(tiles, ins, outs), +one: M.Yes(OI.single(B.Design{B.Layout{w, h, tiles}, ins, outs, grid})), +cr: M.Yes(C.crossed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid})), s: N.Shape(tiles)) -> Empty:
  (+t, sh) = s
  strip_sh(w, h, tiles, ins, outs, grid, hk, wo, one, cr, t, sh)

def strip(d: B.Design, +r: Rate.Request, +lg: M.Yes(B.legal(d, r)), +hk: M.Yes(Nat.is_le(SS.smelters_of(d), CL.makers(d))), +one: M.Yes(OI.single(d)), +cr: M.Yes(C.crossed(d)), +e: M.Yes(SS.listed(SS.left_22(), SS.drawing_of(d))), +ar: {PF.area(d) == 22n : Nat}) -> Empty:
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      strip_go(w, h, tiles, ins, outs, grid, hk, C.world_of(w, h, tiles, ins, outs, grid, r, lg), one, cr, N.shape_of(tiles, ar, e))

# ---- The size. The next few are LastColumns' own; copied, since that file brings all the trees with it. ----

def sizes() -> +List<Nat>:
  [19n, 20n, 21n, 23n]

def size_of(a: Nat, +lo: M.Yes(Nat.is_le(19n, a)), +hi: M.Yes(Nat.is_le(a, 23n))) -> M.Yes(B.has_nat(sizes(), a)) | {a == 22n : Nat}:
  match a:
    case 0n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 0n)) | {0n == 22n : Nat}, M.clash(lo))
    case 1n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 1n)) | {1n == 22n : Nat}, M.clash(lo))
    case 2n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 2n)) | {2n == 22n : Nat}, M.clash(lo))
    case 3n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 3n)) | {3n == 22n : Nat}, M.clash(lo))
    case 4n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 4n)) | {4n == 22n : Nat}, M.clash(lo))
    case 5n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 5n)) | {5n == 22n : Nat}, M.clash(lo))
    case 6n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 6n)) | {6n == 22n : Nat}, M.clash(lo))
    case 7n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 7n)) | {7n == 22n : Nat}, M.clash(lo))
    case 8n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 8n)) | {8n == 22n : Nat}, M.clash(lo))
    case 9n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 9n)) | {9n == 22n : Nat}, M.clash(lo))
    case 10n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 10n)) | {10n == 22n : Nat}, M.clash(lo))
    case 11n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 11n)) | {11n == 22n : Nat}, M.clash(lo))
    case 12n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 12n)) | {12n == 22n : Nat}, M.clash(lo))
    case 13n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 13n)) | {13n == 22n : Nat}, M.clash(lo))
    case 14n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 14n)) | {14n == 22n : Nat}, M.clash(lo))
    case 15n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 15n)) | {15n == 22n : Nat}, M.clash(lo))
    case 16n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 16n)) | {16n == 22n : Nat}, M.clash(lo))
    case 17n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 17n)) | {17n == 22n : Nat}, M.clash(lo))
    case 18n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 18n)) | {18n == 22n : Nat}, M.clash(lo))
    case 19n:
      Inl{{==}}
    case 20n:
      Inl{{==}}
    case 21n:
      Inl{{==}}
    case 22n:
      Inr{{==}}
    case 23n:
      Inl{{==}}
    case 24n++m:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 24n+m)) | {24n+m == 22n : Nat}, M.clash(hi))

def clean() -> SS.Clean(13n, 4n, False{}, sizes(), Fl.spare_4()):
  {==}

def none_left() -> M.Yes(Ti.shut_all(Fl.spare_4(), 13n, sizes(), Nil{})):
  {==}

def tight_of(+d: B.Design, x: Fl.Bits(Ti.Tighten(d), SS.listed(Nil{}, SS.drawing_of(d)))) -> Ti.Tighten(d):
  match x:
    case Inl{t}:
      t
    case Inr{e}:
      Empty.absurd(Ti.Tighten(d), M.clash(e))

def pos(a: Nat, +h: M.Yes(Nat.is_le(4n, a))) -> M.Yes(Nat.is_lt(0n, a)):
  match a:
    case 0n:
      h
    case 1n++m:
      {==}

def by_size(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Yi.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(SS.listed(SS.left_22(), SS.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +cr: M.Yes(C.crossed(d)), +lg: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hk: M.Yes(Nat.is_le(SS.smelters_of(d), CL.makers(d))), +p: M.Yes(Nat.is_le(4n, PF.powered(d))), x: M.Yes(B.has_nat(sizes(), PF.area(d))) | {PF.area(d) == 22n : Nat}) -> Ti.Tighten(d):
  match x:
    case Inl{+m}:
      tight_of(d, Ti.left_for(d, M.split(q, Nat.sub(n, 1n)), 4n, 13n, {==}, sizes(), Fl.spare_4(), Nil{}, clean(), none_left(), lg, pos(PF.powered(d), p), La.four_stand(d, e), hk, m, A.le_trans(PF.area(d), 23n, 27n, size, {==})))
    case Inr{+ar}:
      Empty.absurd(Ti.Tighten(d), strip(d, M.split(q, Nat.sub(n, 1n)), lg, hk, one, cr, e, ar))

def tighter_go(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Yi.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(SS.listed(SS.left_22(), SS.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +cr: M.Yes(C.crossed(d)), +lg: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hk: M.Yes(Nat.is_le(SS.smelters_of(d), CL.makers(d)))) -> Ti.Tighten(d):
  +p = {A.le_trans(4n, CL.makers(d), PF.powered(d), A.le_trans(4n, SS.smelters_of(d), CL.makers(d), La.four_stand(d, e), hk), Fl.makers_pf(d)) : M.Yes(Nat.is_le(4n, PF.powered(d)))}
  by_size(q, d, n, want, pn, al, e, size, one, cr, lg, hk, p, size_of(PF.area(d), SS.at_least(M.split(q, Nat.sub(n, 1n)), d, 4n, {==}, p, lg), size))

# ---- The law ----

# Such a print could be made smaller.
def tighter(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Yi.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(SS.listed(SS.left_22(), SS.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +cr: M.Yes(C.crossed(d)), wd: CL.Worked(q, d, n)) -> Ti.Tighten(d):
  (+lg, am) = wd
  tighter_go(q, d, n, want, pn, al, e, size, one, cr, lg, Sv.enough(q, d, n, CL.makers(d), want, pn, al, am))

def fit_go(b: Bool, +q: Rate.Request, +d: B.Design, +n: Nat, +want: Yi.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(SS.listed(SS.left_22(), SS.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +cr: M.Yes(C.crossed(d)), +h: {RJ.fit(q, d, n) == b : Bool}, w: L.works(q, d, n)) -> Empty:
  match b:
    case True{}:
      NT.no_tight_holds()(q, d, n, want, pn, al, w, tighter(q, d, n, want, pn, al, e, size, one, cr, RJ.of_fit(q, d, n, h)))
    case False{}:
      M.clash((%h : M.Yes(_)
        RJ.fit_of(q, d, n, CL.worked(q, d, n, w))))

def crossed_at_all(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Yi.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(SS.listed(SS.left_22(), SS.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +cr: M.Yes(C.crossed(d)), w: L.works(q, d, n)) -> Empty:
  fit_go(RJ.fit(q, d, n), q, d, n, want, pn, al, e, size, one, cr, {==}, w)

def crossed() -> RJ.Crossed():
  q => d => n => want => pn => al => e => size => one => cr => w => crossed_at_all(q, d, n, want, pn, al, e, size, one, cr, w)
