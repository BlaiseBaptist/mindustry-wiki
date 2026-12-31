import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Swap.bend as Sw
import ./SwapBegin.bend as Be
import ./SwapInit.bend as In
import ./SwapLegal.bend as Le
import ./SwapNear.bend as Nr
import ./SwapParts.bend as Pa
import ./SwapRun.bend as Ru
import ./SwapSite.bend as Si
import ./SwapStep.bend as St

# Two neighbours in the file change places: a print that works in every order in
# which it may be built still does (tile_swap). Of the two at most one is a node, and
# the print has no plastanium conveyor.

# ---- Tiles that don't overlap ----

def far_app(qs: +List<B.Tile>, +us: +List<B.Tile>, +p: B.Tile, h: M.Yes(B.clear_of(In.app(qs, us), p))) -> M.Yes(B.clear_of(qs, p)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +g = {h : M.Yes(Bool.not(B.overlap(p, q)) && B.clear_of(In.app(r, us), p))}
      M.joined(Bool.not(B.overlap(p, q)), B.clear_of(r, p), M.left(Bool.not(B.overlap(p, q)), B.clear_of(In.app(r, us), p), g), far_app(r, us, p, M.right(Bool.not(B.overlap(p, q)), B.clear_of(In.app(r, us), p), g)))

def apart_app(ts: +List<B.Tile>, +us: +List<B.Tile>, h: M.Yes(B.apart(In.app(ts, us)))) -> M.Yes(B.apart(ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +g = {h : M.Yes(B.clear_of(In.app(r, us), t) && B.apart(In.app(r, us)))}
      M.joined(B.clear_of(r, t), B.apart(r), far_app(r, us, t, M.left(B.clear_of(In.app(r, us), t), B.apart(In.app(r, us)), g)), apart_app(r, us, M.right(B.clear_of(In.app(r, us), t), B.apart(In.app(r, us)), g)))

def parted_of(z: Nat, ts: +List<B.Tile>, h: M.Yes(B.apart(ts))) -> M.Yes(Nr.parted(z, ts)):
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      M.left(Bool.not(B.overlap(a, b)), B.clear_of(r, a), M.left(B.clear_of(b <> r, a), B.apart(b <> r), h))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      parted_of(z, r, M.right(B.clear_of(r, a), B.apart(r), h))

def parted_shift(z: Nat, ts: +List<B.Tile>) -> {Nr.parted(z, B.shift(ts)) == Nr.parted(z, ts) : Bool}:
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{B.Tile{b, x, y, r, i, t, l}, Nil{}}:
      {==}
    case 0n Con{B.Tile{b, x, y, r, i, t, l}, Con{B.Tile{b2, x2, y2, r2, i2, t2, l2}, rest}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{B.Tile{b, x, y, r, i, t, l}, +rest}:
      parted_shift(z, rest)

def node_shift(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +t: Maybe<&2, Game.Link>, +l: +List<Game.Link>) ->
    {Si.is_one(B.node_of(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(t), B.shift_links(l)})) == Si.is_one(B.node_of(B.Tile{b, x, y, r, i, t, l})) : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def calm_shift(z: Nat, ts: +List<B.Tile>) -> {Si.calm(z, B.shift(ts)) == Si.calm(z, ts) : Bool}:
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{B.Tile{b, x, y, r, i, t, l}, Nil{}}:
      {==}
    case 0n Con{B.Tile{+b, +x, +y, +r, +i, +t, +l}, Con{B.Tile{+b2, +x2, +y2, +r2, +i2, +t2, +l2}, rest}}:
      %node_shift(b, x, y, r, i, t, l) : {Bool.not(Si.is_one(B.node_of(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(t), B.shift_links(l)})) && Si.is_one(B.node_of(B.Tile{b2, 4n+x2, 4n+y2, r2, i2, B.shift_to(t2), B.shift_links(l2)}))) ==
        Bool.not(_ && Si.is_one(B.node_of(B.Tile{b2, x2, y2, r2, i2, t2, l2}))) : Bool}
      %node_shift(b2, x2, y2, r2, i2, t2, l2) : {Bool.not(Si.is_one(B.node_of(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(t), B.shift_links(l)})) && Si.is_one(B.node_of(B.Tile{b2, 4n+x2, 4n+y2, r2, i2, B.shift_to(t2), B.shift_links(l2)}))) ==
        Bool.not(Si.is_one(B.node_of(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(t), B.shift_links(l)})) && _) : Bool}
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{B.Tile{b, x, y, r, i, t, l}, +rest}:
      calm_shift(z, rest)

def fits_shift(z: Nat, ts: +List<B.Tile>) -> {Sw.fits(z, B.Tile, B.shift(ts)) == Sw.fits(z, B.Tile, ts) : Bool}:
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{B.Tile{b, x, y, r, i, t, l}, Nil{}}:
      {==}
    case 0n Con{B.Tile{b, x, y, r, i, t, l}, Con{B.Tile{b2, x2, y2, r2, i2, t2, l2}, rest}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{B.Tile{b, x, y, r, i, t, l}, +rest}:
      fits_shift(z, rest)

# ---- When two tiles of a print may change places ----

# It has both places, of the two at most one is a node, and it has no plastanium.
def fair(+z: Nat, +ts: +List<B.Tile>) -> Bool:
  Sw.fits(z, B.Tile, ts) && (Si.calm(z, ts) && Bool.not(B.has_tray(ts)))

def fair_fits(+z: Nat, +ts: +List<B.Tile>, +h: M.Yes(fair(z, ts))) -> M.Yes(Sw.fits(z, B.Tile, ts)):
  M.left(Sw.fits(z, B.Tile, ts), Si.calm(z, ts) && Bool.not(B.has_tray(ts)), h)

def fair_calm(+z: Nat, +ts: +List<B.Tile>, +h: M.Yes(fair(z, ts))) -> M.Yes(Si.calm(z, ts)):
  M.left(Si.calm(z, ts), Bool.not(B.has_tray(ts)), M.right(Sw.fits(z, B.Tile, ts), Si.calm(z, ts) && Bool.not(B.has_tray(ts)), h))

def fair_no(+z: Nat, +ts: +List<B.Tile>, +h: M.Yes(fair(z, ts))) -> M.Yes(Bool.not(B.has_tray(ts))):
  M.right(Si.calm(z, ts), Bool.not(B.has_tray(ts)), M.right(Sw.fits(z, B.Tile, ts), Si.calm(z, ts) && Bool.not(B.has_tray(ts)), h))

def placed_parted(+z: Nat, d: B.Design, h: M.Yes(B.placed(d))) -> M.Yes(Nr.parted(z, B.shift(B.tiles_of(d)))):
  match d:
    case B.Design{B.Layout{w, k, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +us = In.around(B.leads(ins, ts, B.tlen(ts)), B.drains(outs, ts))
      parted_of(z, ts, apart_app(ts, us, M.right(B.all_modelled(tiles), B.apart(In.app(ts, us)), h)))

def open_fits(+z: Nat, +ts: +List<B.Tile>, +h: M.Yes(fair(z, ts)), p: M.Yes(Nr.parted(z, B.shift(ts)))) -> M.Yes(Pa.fitsL_Tile(z, ts)):
  M.joined(Sw.fits(z, B.Tile, ts), Nr.parted(z, ts), fair_fits(z, ts, h), (%parted_shift(z, ts) : M.Yes(_); p))

def ready_of(+z: Nat, +d: B.Design, +h: M.Yes(fair(z, B.tiles_of(d))), p: M.Yes(Nr.parted(z, B.shift(B.tiles_of(d))))) -> M.Yes(In.ready(z, d)):
  +ts = B.tiles_of(d)
  M.joined(Pa.fitsL_Tile(z, B.shift(ts)), Si.calm(z, B.shift(ts)),
    M.joined(Sw.fits(z, B.Tile, B.shift(ts)), Nr.parted(z, B.shift(ts)), (%Equal.sym(Bool, Sw.fits(z, B.Tile, B.shift(ts)), Sw.fits(z, B.Tile, ts), fits_shift(z, ts)) : M.Yes(_); fair_fits(z, ts, h)), p),
    (%Equal.sym(Bool, Si.calm(z, B.shift(ts)), Si.calm(z, ts), calm_shift(z, ts)) : M.Yes(_); fair_calm(z, ts, h)))

def not_no(b: Bool, e: {b == False{} : Bool}) -> M.Yes(Bool.not(b)):
  %Equal.sym(Bool, b, False{}, e) : M.Yes(Bool.not(_))
  {==}

def fine_of(+z: Nat, d: B.Design, +h: M.Yes(fair(z, B.tiles_of(d))), +y: M.Yes(In.ready(z, d))) -> M.Yes(Be.fine(z, B.places_of(B.site(d)))):
  match d:
    case B.Design{B.Layout{+w, +k, +tiles}, +ins, +outs, +grid}:
      +d2 = {B.Design{B.Layout{w, k, tiles}, ins, outs, grid} : B.Design}
      +ts = B.shift(tiles)
      +us = In.around(B.leads(ins, ts, B.tlen(ts)), B.drains(outs, ts))
      +ps = In.app(ts, us)
      +g = {M.left(Pa.fitsL_Tile(z, ts), Si.calm(z, ts), y) : M.Yes(Pa.fitsL_Tile(z, ts))}
      +f = {M.left(Sw.fits(z, B.Tile, ts), Nr.parted(z, ts), g) : M.Yes(Sw.fits(z, B.Tile, ts))}
      M.joined(Pa.fitsL_Tile(z, ps), Si.calm(z, ps) && Bool.not(B.has_tray(ps)),
        M.joined(Sw.fits(z, B.Tile, ps), Nr.parted(z, ps), In.app_fits(z, ts, us, f), In.app_parted(z, ts, us, f, M.right(Sw.fits(z, B.Tile, ts), Nr.parted(z, ts), g))),
        M.joined(Si.calm(z, ps), Bool.not(B.has_tray(ps)), In.app_calm(z, ts, us, f, M.right(Pa.fitsL_Tile(z, ts), Si.calm(z, ts), y)),
          not_no(B.has_tray(ps), Be.no_tray(d2, Be.off(B.has_tray(tiles), fair_no(z, tiles, h))))))

# ---- The start ----

def begin_at(+z: Nat, +d: B.Design, +t: M.Timing, +l: B.Luck, +ks: +List<Nat>, +y: M.Yes(In.ready(z, d)), +h: M.Yes(Be.fine(z, B.places_of(B.site(d))))) ->
    {L.start(L.Built{ks}, B.Job{In.turned(z, d), t, l}) == St.e_Live(z, L.start(L.Built{St.eL_Nat(z, ks)}, B.Job{d, t, Be.old_luck(z, B.places_of(B.site(d)), l)})) : B.Live}:
  +s = B.site(d)
  +end = St.e_Live(z, Be.going(s, t, Be.old_luck(z, B.places_of(s), l), B.placed(d), St.eL_Nat(z, ks)))
  %Equal.sym(B.Site, B.site(In.turned(z, d)), In.e_Site(z, s), In.site_at(z, d, y)) : {Be.going(_, t, l, B.placed(In.turned(z, d)), ks) == end : B.Live}
  %Equal.sym(Bool, B.placed(In.turned(z, d)), B.placed(d), Be.placed_at(z, d, y)) : {Be.going(In.e_Site(z, s), t, l, _, ks) == end : B.Live}
  Be.going_at(z, s, t, l, B.placed(d), ks, h)

def begin_fits(+z: Nat, +d: B.Design, +t: M.Timing, +l: B.Luck, +ks: +List<Nat>, +h: M.Yes(Be.fine(z, B.places_of(B.site(d))))) -> M.Yes(St.fits_Live(z, L.start(L.Built{ks}, B.Job{d, t, l}))):
  Be.going_fits(z, B.site(d), t, l, B.placed(d), ks, h)

# The old luck that gives what l gives in the new numbers.
def was(+z: Nat, +d: B.Design, +l: B.Luck) -> B.Luck:
  Be.old_luck(z, B.places_of(B.site(d)), l)

# ---- The file's order is one of the built ones ----

def filed_is(s: B.Site, l: B.Luck, +t: M.Timing, +bad: Bool) -> {L.filed_order(B.Live{B.plant_of(s, t, l), B.start(s, l, bad)}) == B.order(B.places_of(s), 0n) : +List<Nat>}:
  match s l:
    case B.Site{ps, fs, nodes, own} B.Luck{orders, used}:
      {==}

def filed(+d: B.Design) -> +List<Nat>:
  B.order(B.places_of(B.site(d)), 0n)

def filed_job(+d: B.Design, +t: M.Timing, +l: B.Luck) -> {L.filed_order(B.init(B.Job{d, t, l})) == filed(d) : +List<Nat>}:
  filed_is(B.site(d), l, t, Bool.not(B.placed(d)) || B.dock_short(B.site(d), l))

def reorder_same(x: B.Live) -> {L.reorder(x, L.filed_order(x)) == x : B.Live}:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      {==}

def start_filed(+d: B.Design, +t: M.Timing, +l: B.Luck) -> {L.start(L.Built{filed(d)}, B.Job{d, t, l}) == L.start(L.Filed{}, B.Job{d, t, l}) : B.Live}:
  %filed_job(d, t, l) : {L.reorder(B.init(B.Job{d, t, l}), _) == B.init(B.Job{d, t, l}) : B.Live}
  reorder_same(B.init(B.Job{d, t, l}))

def start_rates(+d: B.Design, +rs: +List<Rate.Rate>, +t: M.Timing, +l: B.Luck) -> {L.start(L.Built{filed(d)}, B.Job{L.supplied(d, rs), t, l}) == L.start(L.Filed{}, B.Job{L.supplied(d, rs), t, l}) : B.Live}:
  %Le.order_rates(d, rs) : {L.start(L.Built{_}, B.Job{L.supplied(d, rs), t, l}) == L.start(L.Filed{}, B.Job{L.supplied(d, rs), t, l}) : B.Live}
  start_filed(L.supplied(d, rs), t, l)

def ran(+q: Rate.Request, +n: Nat, +x: B.Live, +y: B.Live, +u: B.Live, +v: B.Live, +ex: {x == u : B.Live}, +ey: {y == v : B.Live}, w: L.serves(x, q, n) & L.busy(y, q, n)) -> L.serves(u, q, n) & L.busy(v, q, n):
  (a, b) = w
  ((%ex : L.serves(_, q, n); a), (%ey : L.busy(_, q, n); b))

def kept(+q: Rate.Request, +n: Nat, +x: B.Live, +y: B.Live, +u: B.Live, +v: B.Live, +ex: {x == u : B.Live}, +ey: {y == v : B.Live}, w: L.delivers(x, q, n) & L.busy(y, q, n)) -> L.delivers(u, q, n) & L.busy(v, q, n):
  (a, b) = w
  ((%ex : L.delivers(_, q, n); a), (%ey : L.busy(_, q, n); b))

def ran_e(+z: Nat, +q: Rate.Request, +n: Nat, +x: B.Live, +y: B.Live, +fx: M.Yes(St.fits_Live(z, x)), +fy: M.Yes(St.fits_Live(z, y)), w: L.serves(x, q, n) & L.busy(y, q, n)) -> L.serves(St.e_Live(z, x), q, n) & L.busy(St.e_Live(z, y), q, n):
  (a, b) = w
  (Ru.serves_same(z, x, q, n, fx, a), Ru.busy_same(z, y, q, n, fy, b))

def kept_e(+z: Nat, +q: Rate.Request, +n: Nat, +x: B.Live, +y: B.Live, +fx: M.Yes(St.fits_Live(z, x)), +fy: M.Yes(St.fits_Live(z, y)), w: L.delivers(x, q, n) & L.busy(y, q, n)) -> L.delivers(St.e_Live(z, x), q, n) & L.busy(St.e_Live(z, y), q, n):
  (a, b) = w
  (Ru.silicon_ever(z, x, q, n, fx, a), Ru.busy_same(z, y, q, n, fy, b))

def filed_in(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works_in(L.Built{filed(d)}, q, d, n)) -> L.works_in(L.Filed{}, q, d, n):
  (leg, more) = w
  (r, k) = more
  (leg, (
    +l => ran(q, n, L.start(L.Built{filed(d)}, B.Job{d, M.Nominal{}, l}), L.start(L.Built{filed(d)}, B.Job{d, M.Float{}, l}), L.start(L.Filed{}, B.Job{d, M.Nominal{}, l}), L.start(L.Filed{}, B.Job{d, M.Float{}, l}),
      start_filed(d, M.Nominal{}, l), start_filed(d, M.Float{}, l), r(l)),
    +rs => o => +l => (
      +u = L.supplied(d, rs)
      kept(q, n, L.start(L.Built{filed(d)}, B.Job{u, M.Nominal{}, l}), L.start(L.Built{filed(d)}, B.Job{u, M.Float{}, l}), L.start(L.Filed{}, B.Job{u, M.Nominal{}, l}), L.start(L.Filed{}, B.Job{u, M.Float{}, l}),
        start_rates(d, rs, M.Nominal{}, l), start_rates(d, rs, M.Float{}, l), k(rs, o, l)))))

def self_eq(n: Nat) -> M.Yes(Nat.is_eq(n, n)):
  match n:
    case 0n:
      {==}
    case 1n+p:
      self_eq(p)

def refl_count(ks: +List<Nat>, +all: +List<Nat>) -> M.Yes(L.within(ks, all, all)):
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      M.joined(Nat.is_eq(L.count(all, k), L.count(all, k)), L.within(r, all, all), self_eq(L.count(all, k)), refl_count(r, all))

def by_order(o: L.Order, +q: Rate.Request, +d: B.Design, +n: Nat, w: @+ks:+List<Nat> -> M.Yes(L.shuffled(ks, filed(d))) -> L.works_in(L.Built{ks}, q, d, n), h: M.Yes(L.is_order(o, B.job(d)))) -> L.works_in(o, q, d, n):
  match o:
    case L.Filed{}:
      filed_in(q, d, n, w(filed(d), M.joined(L.within(filed(d), filed(d), filed(d)), L.within(filed(d), filed(d), filed(d)), refl_count(filed(d), filed(d)), refl_count(filed(d), filed(d)))))
    case L.Built{+ks}:
      w(ks, (%filed_job(d, M.Nominal{}, B.no_luck()) : M.Yes(L.shuffled(ks, _)); h))

# In every order given by its numbers is in every order.
def by_lists(+q: Rate.Request, +d: B.Design, +n: Nat, w: @+ks:+List<Nat> -> M.Yes(L.shuffled(ks, filed(d))) -> L.works_in(L.Built{ks}, q, d, n)) -> L.works_built(q, d, n):
  o => h => by_order(o, q, d, n, w, h)

def listed(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works_built(q, d, n), +ks: +List<Nat>, h: M.Yes(L.shuffled(ks, filed(d)))) -> L.works_in(L.Built{ks}, q, d, n):
  w(L.Built{ks}, (%Equal.sym(+List<Nat>, L.filed_order(B.init(B.job(d))), filed(d), filed_job(d, M.Nominal{}, B.no_luck())) : M.Yes(L.shuffled(ks, _)); h))

# ---- One swap ----

def tiles_same(+z: Nat, +d: B.Design, +rs: +List<Rate.Rate>, +h: M.Yes(fair(z, B.tiles_of(d)))) -> M.Yes(fair(z, B.tiles_of(L.supplied(d, rs)))):
  %Equal.sym(+List<B.Tile>, B.tiles_of(L.supplied(d, rs)), B.tiles_of(d), Le.supplied_tiles(d, rs)) : M.Yes(fair(z, _))
  h

def ready_same(+z: Nat, +d: B.Design, +rs: +List<Rate.Rate>, +h: M.Yes(In.ready(z, d))) -> M.Yes(In.ready(z, L.supplied(d, rs))):
  %Equal.sym(+List<B.Tile>, B.tiles_of(L.supplied(d, rs)), B.tiles_of(d), Le.supplied_tiles(d, rs)) : M.Yes(Pa.fitsL_Tile(z, B.shift(_)) && Si.calm(z, B.shift(_)))
  h

def ran_at(+z: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +ks: +List<Nat>, +l: B.Luck, +y: M.Yes(In.ready(z, d)), +fi: M.Yes(Be.fine(z, B.places_of(B.site(d)))),
  w: L.serves(L.start(L.Built{St.eL_Nat(z, ks)}, B.Job{d, M.Nominal{}, was(z, d, l)}), q, n) & L.busy(L.start(L.Built{St.eL_Nat(z, ks)}, B.Job{d, M.Float{}, was(z, d, l)}), q, n)) ->
    L.serves(L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Nominal{}, l}), q, n) & L.busy(L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Float{}, l}), q, n):
  +ko = St.eL_Nat(z, ks)
  +l0 = was(z, d, l)
  ran(q, n, St.e_Live(z, L.start(L.Built{ko}, B.Job{d, M.Nominal{}, l0})), St.e_Live(z, L.start(L.Built{ko}, B.Job{d, M.Float{}, l0})), L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Nominal{}, l}), L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Float{}, l}),
    Equal.sym(B.Live, L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Nominal{}, l}), St.e_Live(z, L.start(L.Built{ko}, B.Job{d, M.Nominal{}, l0})), begin_at(z, d, M.Nominal{}, l, ks, y, fi)),
    Equal.sym(B.Live, L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Float{}, l}), St.e_Live(z, L.start(L.Built{ko}, B.Job{d, M.Float{}, l0})), begin_at(z, d, M.Float{}, l, ks, y, fi)),
    ran_e(z, q, n, L.start(L.Built{ko}, B.Job{d, M.Nominal{}, l0}), L.start(L.Built{ko}, B.Job{d, M.Float{}, l0}), begin_fits(z, d, M.Nominal{}, l0, ko, fi), begin_fits(z, d, M.Float{}, l0, ko, fi), w))

def kept_at(+z: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +ks: +List<Nat>, +l: B.Luck, +y: M.Yes(In.ready(z, d)), +fi: M.Yes(Be.fine(z, B.places_of(B.site(d)))),
  w: L.delivers(L.start(L.Built{St.eL_Nat(z, ks)}, B.Job{d, M.Nominal{}, was(z, d, l)}), q, n) & L.busy(L.start(L.Built{St.eL_Nat(z, ks)}, B.Job{d, M.Float{}, was(z, d, l)}), q, n)) ->
    L.delivers(L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Nominal{}, l}), q, n) & L.busy(L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Float{}, l}), q, n):
  +ko = St.eL_Nat(z, ks)
  +l0 = was(z, d, l)
  kept(q, n, St.e_Live(z, L.start(L.Built{ko}, B.Job{d, M.Nominal{}, l0})), St.e_Live(z, L.start(L.Built{ko}, B.Job{d, M.Float{}, l0})), L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Nominal{}, l}), L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Float{}, l}),
    Equal.sym(B.Live, L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Nominal{}, l}), St.e_Live(z, L.start(L.Built{ko}, B.Job{d, M.Nominal{}, l0})), begin_at(z, d, M.Nominal{}, l, ks, y, fi)),
    Equal.sym(B.Live, L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Float{}, l}), St.e_Live(z, L.start(L.Built{ko}, B.Job{d, M.Float{}, l0})), begin_at(z, d, M.Float{}, l, ks, y, fi)),
    kept_e(z, q, n, L.start(L.Built{ko}, B.Job{d, M.Nominal{}, l0}), L.start(L.Built{ko}, B.Job{d, M.Float{}, l0}), begin_fits(z, d, M.Nominal{}, l0, ko, fi), begin_fits(z, d, M.Float{}, l0, ko, fi), w))

law swap_in:
  for +z: Nat
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +ks: +List<Nat>
  for +h: M.Yes(fair(z, B.tiles_of(d)))
  for +y: M.Yes(In.ready(z, d))
  for +g: M.Yes(Pa.fitsL_Tile(z, B.tiles_of(d)))
  for w: L.works_in(L.Built{St.eL_Nat(z, ks)}, q, d, n)
  L.works_in(L.Built{ks}, q, In.turned(z, d), n)

def swap_in(z, q, d, n, ks, h, y, g, w):
  (leg, more) = w
  (r, k) = more
  +e = In.turned(z, d)
  +i = M.split(q, Nat.sub(n, 1n))
  +ko = St.eL_Nat(z, ks)
  +fi = {fine_of(z, d, h, y) : M.Yes(Be.fine(z, B.places_of(B.site(d))))}
  ((%Equal.sym(Bool, L.legal(e, i), L.legal(d, i), Le.legal_at(z, d, i, y, g)) : M.Yes(_); leg), (
    +l => ran_at(z, q, d, n, ks, l, y, fi, r(was(z, d, l))),
    +rs => o => +l => (
      +u = L.supplied(d, rs)
      +yu = {ready_same(z, d, rs, y) : M.Yes(In.ready(z, u))}
      %Equal.sym(B.Design, L.supplied(e, rs), In.turned(z, u), Le.supplied_turned(z, d, rs)) : L.delivers(L.start(L.Built{ks}, B.Job{_, M.Nominal{}, l}), q, n) & L.busy(L.start(L.Built{ks}, B.Job{_, M.Float{}, l}), q, n)
      kept_at(z, q, u, n, ks, l, yu, fine_of(z, u, tiles_same(z, d, rs, h), yu), k(rs, (%Le.offers_at(z, d, rs, i, g) : M.Yes(_); o), was(z, u, l))))))

def order_back(+z: Nat, +d: B.Design, +ks: +List<Nat>, +y: M.Yes(In.ready(z, d)), +fi: M.Yes(Be.fine(z, B.places_of(B.site(d)))), +h: M.Yes(L.shuffled(ks, filed(In.turned(z, d))))) -> M.Yes(L.shuffled(St.eL_Nat(z, ks), filed(d))):
  +ps = B.places_of(B.site(d))
  In.shuffled_at(z, ps, ks, Si.fit_of(z, ps, M.left(Pa.fitsL_Tile(z, ps), Si.calm(z, ps) && Bool.not(B.has_tray(ps)), fi)),
    (%Be.places_at(z, d, y) : M.Yes(L.shuffled(ks, B.order(_, 0n))); h))

def works_placed(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n)) -> M.Yes(B.placed(d)):
  (leg, more) = w
  +i = M.split(q, Nat.sub(n, 1n))
  M.left(B.placed(d), B.ports_ok(d, i), M.left(B.legal(d, i), L.enough(L.inlets(d), M.Coal{}, L.use(i, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(i, M.Sand{})), leg))

# A print that works in every order in which it may be built still does with two
# neighbouring tiles of the file changed.
law tile_swap:
  for +z: Nat
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +h: M.Yes(fair(z, B.tiles_of(d)))
  for +w: M.Yes(B.placed(d))
  for b: L.works_built(q, d, n)
  L.works_built(q, In.turned(z, d), n)

def tile_swap(z, q, d, n, h, w, b):
  +p = {placed_parted(z, d, w) : M.Yes(Nr.parted(z, B.shift(B.tiles_of(d))))}
  +y = {ready_of(z, d, h, p) : M.Yes(In.ready(z, d))}
  +fi = {fine_of(z, d, h, y) : M.Yes(Be.fine(z, B.places_of(B.site(d))))}
  by_lists(q, In.turned(z, d), n, +ks => +s => swap_in(z, q, d, n, ks, h, y, open_fits(z, B.tiles_of(d), h, p), listed(q, d, n, b, St.eL_Nat(z, ks), order_back(z, d, ks, y, fi, s))))
