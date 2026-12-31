import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Swap.bend as Sw
import ./SwapBegin.bend as Be
import ./SwapInit.bend as In
import ./SwapLaw.bend as La
import ./SwapLegal.bend as Le
import ./SwapNear.bend as Nr
import ./SwapOuter.bend as Ou

# A print that works in every order in which it may be built still does with two
# neighbouring outlets of the design changed (outlet_swap). It has no plastanium conveyor.

# ---- The parts of a design's site ----

def tiles(d: B.Design) -> +List<B.Tile>:
  B.shift(B.tiles_of(d))

def leads(+d: B.Design) -> B.Leads:
  B.leads(L.inlets(d), tiles(d), B.tlen(tiles(d)))

def drains(+d: B.Design) -> B.Drains:
  B.drains(Ou.outs_of(d), tiles(d))

def grid(d: B.Design) -> +List<Game.Link>:
  match d:
    case B.Design{layout, ins, outs, grid}:
      grid

def nodes(+d: B.Design) -> +List<Nat>:
  B.grid_nodes(grid(d), tiles(d))

def extras(+d: B.Design) -> +List<B.Tile>:
  B.drain_extra(drains(d))

def voids(+d: B.Design) -> +List<B.Tile>:
  B.voids_of(drains(d))

def site_is(d: B.Design) -> {B.site(d) == Ou.built(tiles(d), leads(d), extras(d), voids(d), nodes(d)) : B.Site}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def two(+z: Nat, +d: B.Design) -> Maybe<&2, Nat>:
  Ou.pair(z, Ou.outs_of(d), tiles(d))

# The site with the two outlets changed.
def after(+z: Nat, +d: B.Design) -> B.Site:
  Ou.built(tiles(d), leads(d), Ou.may_at(two(z, d), extras(d)), Sw.at(z, B.Tile, voids(d)), nodes(d))

def swap_extra(m: Maybe<&2, Nat>, +z: Nat, d: B.Drains) -> {B.drain_extra(Ou.swapped(m, z, d)) == Ou.may_at(m, B.drain_extra(d)) : +List<B.Tile>}:
  match d:
    case B.Drains{es, vs}:
      {==}

def swap_voids(m: Maybe<&2, Nat>, +z: Nat, d: B.Drains) -> {B.voids_of(Ou.swapped(m, z, d)) == Sw.at(z, B.Tile, B.voids_of(d)) : +List<B.Tile>}:
  match d:
    case B.Drains{es, vs}:
      {==}

def fits_extra(m: Maybe<&2, Nat>, +z: Nat, d: B.Drains, h: M.Yes(Ou.swap_fits(m, z, d))) -> M.Yes(Ou.may_fit(m, B.drain_extra(d))):
  match d:
    case B.Drains{+es, +vs}:
      M.left(Ou.may_fit(m, es), Sw.fits(z, B.Tile, vs), h)

def fits_voids(m: Maybe<&2, Nat>, +z: Nat, d: B.Drains, h: M.Yes(Ou.swap_fits(m, z, d))) -> M.Yes(Sw.fits(z, B.Tile, B.voids_of(d))):
  match d:
    case B.Drains{+es, +vs}:
      M.right(Ou.may_fit(m, es), Sw.fits(z, B.Tile, vs), h)

def first(-A: Data, -C: Data, h: M.Both(A, C)) -> A:
  (a, b) = h
  a

def second(-A: Data, -C: Data, h: M.Both(A, C)) -> C:
  (a, b) = h
  b

def new_site(+z: Nat, d: B.Design, +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d)))) -> {B.site(Ou.let_out(z, d)) == after(z, d) : B.Site}:
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +n = B.tlen(ts)
      +ld = B.leads(ins, ts, n)
      +dr = B.drains(outs, ts)
      +nd = B.grid_nodes(grid, ts)
      +m = Ou.pair(z, outs, ts)
      +end = Ou.built(ts, ld, Ou.may_at(m, B.drain_extra(dr)), Sw.at(z, B.Tile, B.voids_of(dr)), nd)
      %Equal.sym(B.Drains, B.drains(Sw.at(z, P.Outlet, outs), ts), Ou.swapped(m, z, dr),
        first({B.drains(Sw.at(z, P.Outlet, outs), ts) == Ou.swapped(m, z, dr) : B.Drains}, M.Yes(Ou.swap_fits(m, z, dr)), Ou.drains_swap(z, outs, ts, f))) : {Ou.built(ts, ld, B.drain_extra(_), B.voids_of(_), nd) == end : B.Site}
      %Equal.sym(+List<B.Tile>, B.drain_extra(Ou.swapped(m, z, dr)), Ou.may_at(m, B.drain_extra(dr)), swap_extra(m, z, dr)) : {Ou.built(ts, ld, _, B.voids_of(Ou.swapped(m, z, dr)), nd) == end : B.Site}
      %Equal.sym(+List<B.Tile>, B.voids_of(Ou.swapped(m, z, dr)), Sw.at(z, B.Tile, B.voids_of(dr)), swap_voids(m, z, dr)) : {Ou.built(ts, ld, Ou.may_at(m, B.drain_extra(dr)), _, nd) == end : B.Site}
      {==}

# ---- What a swap needs ----

def all_low(+d: B.Design) -> M.Yes(Ou.lows(Ou.base(tiles(d), leads(d)), leads(d), nodes(d))):
  +ts = tiles(d)
  +ld = leads(d)
  +b = Ou.base(ts, ld)
  +n = {A.le_add_r(B.tlen(ts), B.tlen(B.extra_of(ld))) : M.Yes(Nat.is_le(B.tlen(ts), b))}
  M.joined(Ou.leads_fine(b, ld), Ou.low_all(b, nodes(d)), Ou.leads_low(b, L.inlets(d), ts, B.tlen(ts), n, A.le_refl(b)), Ou.grid_low(b, grid(d), ts, n))

# The blocks outside the outlets stand apart.
def apart_tail(as: +List<B.Tile>, +bs: +List<B.Tile>, h: M.Yes(B.apart(In.app(as, bs)))) -> M.Yes(B.apart(bs)):
  match as:
    case Nil{}:
      h
    case Con{+a, +r}:
      apart_tail(r, bs, M.right(B.clear_of(In.app(r, bs), a), B.apart(In.app(r, bs)), h))

def may_parted(m: Maybe<&2, Nat>, +es: +List<B.Tile>, +h: M.Yes(B.apart(es))) -> M.Yes(Ou.may_part(m, es)):
  match m:
    case None{}:
      {==}
    case Some{+j}:
      La.parted_of(j, es, h)

# The number of the pair of outlets, the print's own rates and what they give.
def apt(+z: Nat, +d: B.Design) -> Bool:
  Ou.may_fit(two(z, d), extras(d)) && (Sw.fits(z, B.Tile, voids(d)) && (Ou.may_part(two(z, d), extras(d)) && Nr.parted(z, voids(d))))

def apart_site(+d: B.Design, h: M.Yes(B.placed(d))) -> M.Yes(B.apart(B.places_of(Ou.built(tiles(d), leads(d), extras(d), voids(d), nodes(d))))):
  %site_is(d) : M.Yes(B.apart(B.places_of(_)))
  M.right(B.all_modelled(B.tiles_of(d)), B.apart(B.places_of(B.site(d))), h)

def apt_of(+z: Nat, +d: B.Design, +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d))), h: M.Yes(B.placed(d))) -> M.Yes(apt(z, d)):
  +m = two(z, d)
  +dr = drains(d)
  +es = extras(d)
  +vs = voids(d)
  +ld = leads(d)
  +sf = {second({B.drains(Sw.at(z, P.Outlet, Ou.outs_of(d)), tiles(d)) == Ou.swapped(m, z, dr) : B.Drains}, M.Yes(Ou.swap_fits(m, z, dr)), Ou.drains_swap(z, Ou.outs_of(d), tiles(d), f)) : M.Yes(Ou.swap_fits(m, z, dr))}
  +ap = {apart_tail(B.extra_of(ld), In.app(es, In.app(Ou.belts(ld), vs)), apart_tail(tiles(d), In.around(ld, B.Drains{es, vs}), apart_site(d, h))) : M.Yes(B.apart(In.app(es, In.app(Ou.belts(ld), vs))))}
  M.joined(Ou.may_fit(m, es), Sw.fits(z, B.Tile, vs) && (Ou.may_part(m, es) && Nr.parted(z, vs)), fits_extra(m, z, dr, sf),
    M.joined(Sw.fits(z, B.Tile, vs), Ou.may_part(m, es) && Nr.parted(z, vs), fits_voids(m, z, dr, sf),
      M.joined(Ou.may_part(m, es), Nr.parted(z, vs), may_parted(m, es, La.apart_app(es, In.app(Ou.belts(ld), vs), ap)),
        La.parted_of(z, vs, apart_tail(Ou.belts(ld), vs, apart_tail(es, In.app(Ou.belts(ld), vs), ap))))))

def sound_of(+d: B.Design, +h: M.Yes(Bool.not(B.has_tray(B.tiles_of(d))))) -> M.Yes(Ou.sound(B.places_of(Ou.built(tiles(d), leads(d), extras(d), voids(d), nodes(d))))):
  %site_is(d) : M.Yes(Bool.not(B.has_tray(B.places_of(_))))
  La.not_no(B.has_tray(B.places_of(B.site(d))), Be.no_tray(d, Be.off(B.has_tray(B.tiles_of(d)), h)))

# ---- With the outlets changed all is as well placed ----

def pass_apart(m: Maybe<&2, Nat>, +ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +z: Nat, +f: M.Yes(Ou.may_fit(m, es))) ->
    {B.apart(B.places_of(Ou.built(ts, ld, Ou.may_at(m, es), Sw.at(z, B.Tile, vs), nd))) == B.apart(B.places_of(Ou.built(ts, ld, es, vs, nd))) : Bool}:
  match m:
    case None{}:
      %Ou.void_places(ts, ld, es, vs, nd, z) : {B.apart(_) == B.apart(B.places_of(Ou.built(ts, ld, es, vs, nd))) : Bool}
      Be.apart_at(Ou.void_spot(ts, ld, es, z), B.places_of(Ou.built(ts, ld, es, vs, nd)))
    case Some{+j}:
      +v2 = Sw.at(z, B.Tile, vs)
      +mid = B.places_of(Ou.built(ts, ld, es, v2, nd))
      +ps = B.places_of(Ou.built(ts, ld, es, vs, nd))
      %Ou.extra_places(ts, ld, es, v2, nd, j, f) : {B.apart(_) == B.apart(ps) : Bool}
      Equal.trans(Bool, B.apart(Sw.at(Ou.extra_spot(ts, ld, j), B.Tile, mid)), B.apart(mid), B.apart(ps), Be.apart_at(Ou.extra_spot(ts, ld, j), mid),
        (%Ou.void_places(ts, ld, es, vs, nd, z) : {B.apart(_) == B.apart(ps) : Bool}
         Be.apart_at(Ou.void_spot(ts, ld, es, z), ps)))

def same_tiles(+z: Nat, d: B.Design) -> {B.tiles_of(Ou.let_out(z, d)) == B.tiles_of(d) : +List<B.Tile>}:
  match d:
    case B.Design{B.Layout{w, h2, ts}, ins, outs, grid}:
      {==}

def placed_out(+z: Nat, +d: B.Design, +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d))), +a: M.Yes(apt(z, d))) -> {B.placed(Ou.let_out(z, d)) == B.placed(d) : Bool}:
  +m = two(z, d)
  +more = Sw.fits(z, B.Tile, voids(d)) && (Ou.may_part(m, extras(d)) && Nr.parted(z, voids(d)))
  +old = Ou.built(tiles(d), leads(d), extras(d), voids(d), nodes(d))
  %Equal.sym(B.Site, B.site(Ou.let_out(z, d)), after(z, d), new_site(z, d, f)) : {(B.all_modelled(B.tiles_of(Ou.let_out(z, d))) && B.apart(B.places_of(_))) == B.placed(d) : Bool}
  %Equal.sym(+List<B.Tile>, B.tiles_of(Ou.let_out(z, d)), B.tiles_of(d), same_tiles(z, d)) : {(B.all_modelled(_) && B.apart(B.places_of(after(z, d)))) == B.placed(d) : Bool}
  %Equal.sym(B.Site, B.site(d), old, site_is(d)) : {(B.all_modelled(B.tiles_of(d)) && B.apart(B.places_of(after(z, d)))) == (B.all_modelled(B.tiles_of(d)) && B.apart(B.places_of(_))) : Bool}
  Equal.cong(Bool, Bool, t => B.all_modelled(B.tiles_of(d)) && t, B.apart(B.places_of(after(z, d))), B.apart(B.places_of(old)), pass_apart(m, tiles(d), leads(d), extras(d), voids(d), nodes(d), z, M.left(Ou.may_fit(m, extras(d)), more, a)))

def ports_out(+z: Nat, d: B.Design, q: Rate.Request) -> {B.ports_ok(Ou.let_out(z, d), q) == B.ports_ok(d, q) : Bool}:
  match d q:
    case B.Design{B.Layout{w, k, +ts}, +ins, +outs, +grid} Rate.Request{wanted, +c, +s}:
      Ou.rules_at(z, ts, ins, outs, grid, c, s)

def same_inlets(+z: Nat, d: B.Design) -> {L.inlets(Ou.let_out(z, d)) == L.inlets(d) : +List<P.Inlet>}:
  match d:
    case B.Design{B.Layout{w, h2, ts}, ins, outs, grid}:
      {==}

def legal_out(+z: Nat, +d: B.Design, +q: Rate.Request, +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d))), +a: M.Yes(apt(z, d))) -> {L.legal(Ou.let_out(z, d), q) == L.legal(d, q) : Bool}:
  +c = L.use(q, M.Coal{})
  +s = L.use(q, M.Sand{})
  +e = Ou.let_out(z, d)
  %Equal.sym(+List<P.Inlet>, L.inlets(e), L.inlets(d), same_inlets(z, d)) : {((B.placed(e) && B.ports_ok(e, q)) && (L.enough(_, M.Coal{}, c) && L.enough(_, M.Sand{}, s))) == L.legal(d, q) : Bool}
  %Equal.sym(Bool, B.placed(e), B.placed(d), placed_out(z, d, f, a)) : {((_ && B.ports_ok(e, q)) && (L.enough(L.inlets(d), M.Coal{}, c) && L.enough(L.inlets(d), M.Sand{}, s))) == L.legal(d, q) : Bool}
  %Equal.sym(Bool, B.ports_ok(e, q), B.ports_ok(d, q), ports_out(z, d, q)) : {((B.placed(d) && _) && (L.enough(L.inlets(d), M.Coal{}, c) && L.enough(L.inlets(d), M.Sand{}, s))) == L.legal(d, q) : Bool}
  {==}

def offers_out(+z: Nat, d: B.Design, +rs: +List<Rate.Rate>, +q: Rate.Request) -> {L.offers(Ou.let_out(z, d), rs, q) == L.offers(d, rs, q) : Bool}:
  match d:
    case B.Design{B.Layout{w, h2, ts}, ins, outs, grid}:
      {==}

def supplied_out(+z: Nat, d: B.Design, +rs: +List<Rate.Rate>) -> {L.supplied(Ou.let_out(z, d), rs) == Ou.let_out(z, L.supplied(d, rs)) : B.Design}:
  match d:
    case B.Design{B.Layout{w, h2, ts}, ins, outs, grid}:
      {==}

# ---- At other rates the numbers are the same ----

def flags_len(ts: +List<B.Tile>) -> {List.length(&2, Bool, Le.flags(ts)) == B.tlen(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, Bool, Le.flags(r)), B.tlen(r), flags_len(r))

def len_same(+as: +List<B.Tile>, +bs: +List<B.Tile>, +e: {Le.flags(as) == Le.flags(bs) : +List<Bool>}) -> {B.tlen(as) == B.tlen(bs) : Nat}:
  %flags_len(as) : {_ == B.tlen(bs) : Nat}
  %flags_len(bs) : {List.length(&2, Bool, Le.flags(as)) == _ : Nat}
  Equal.cong(+List<Bool>, Nat, f => List.length(&2, Bool, f), Le.flags(as), Le.flags(bs), e)

def back_len(+u: B.Leads, +v: B.Leads, +e: {Le.items(B.leads_of(u)) == Le.items(B.leads_of(v)) : +List<M.Item>}) -> {B.tlen(Ou.belts(u)) == B.tlen(Ou.belts(v)) : Nat}:
  len_same(Ou.belts(u), Ou.belts(v), Equal.trans(+List<Bool>, Le.flags(Ou.belts(u)), Le.gathered(Le.items(B.leads_of(u))), Le.flags(Ou.belts(v)), Le.backs_flags(B.leads_of(u)),
    Equal.trans(+List<Bool>, Le.gathered(Le.items(B.leads_of(u))), Le.gathered(Le.items(B.leads_of(v))), Le.flags(Ou.belts(v)), Equal.cong(+List<M.Item>, +List<Bool>, k => Le.gathered(k), Le.items(B.leads_of(u)), Le.items(B.leads_of(v)), e),
      Equal.sym(+List<Bool>, Le.flags(Ou.belts(v)), Le.gathered(Le.items(B.leads_of(v))), Le.backs_flags(B.leads_of(v))))))

# The old numbers of an order of the new design's blocks.
def back(+z: Nat, +d: B.Design, +ks: +List<Nat>) -> +List<Nat>:
  Ou.back_of(two(z, d), tiles(d), leads(d), extras(d), z, ks)

def back_rates(+z: Nat, d: B.Design, +rs: +List<Rate.Rate>, +ks: +List<Nat>) -> {back(z, L.supplied(d, rs), ks) == back(z, d, ks) : +List<Nat>}:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +n = B.tlen(ts)
      +u = B.leads(L.refit(ins, rs), ts, n)
      +v = B.leads(ins, ts, n)
      +m = Ou.pair(z, outs, ts)
      +o = B.tlen(B.drain_extra(B.drains(outs, ts)))
      +r = {Le.rated(ins, rs, ts, n, n) : M.Both({Le.flags(B.extra_of(u)) == Le.flags(B.extra_of(v)) : +List<Bool>}, {Le.items(B.leads_of(u)) == Le.items(B.leads_of(v)) : +List<M.Item>})}
      %len_same(B.extra_of(u), B.extra_of(v), first({Le.flags(B.extra_of(u)) == Le.flags(B.extra_of(v)) : +List<Bool>}, {Le.items(B.leads_of(u)) == Le.items(B.leads_of(v)) : +List<M.Item>}, r)) :
        {Ou.back(m, n, B.tlen(B.extra_of(u)), o, B.tlen(Ou.belts(u)), z, ks) == Ou.back(m, n, _, o, B.tlen(Ou.belts(v)), z, ks) : +List<Nat>}
      %back_len(u, v, second({Le.flags(B.extra_of(u)) == Le.flags(B.extra_of(v)) : +List<Bool>}, {Le.items(B.leads_of(u)) == Le.items(B.leads_of(v)) : +List<M.Item>}, r)) :
        {Ou.back(m, n, B.tlen(B.extra_of(u)), o, B.tlen(Ou.belts(u)), z, ks) == Ou.back(m, n, B.tlen(B.extra_of(u)), o, _, z, ks) : +List<Nat>}
      {==}

def apt_rates(+z: Nat, d: B.Design, +rs: +List<Rate.Rate>, h: M.Yes(apt(z, d))) -> M.Yes(apt(z, L.supplied(d, rs))):
  match d:
    case B.Design{B.Layout{w, k, tiles}, ins, outs, grid}:
      h

def fits_rates(+z: Nat, d: B.Design, +rs: +List<Rate.Rate>, h: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d)))) -> M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(L.supplied(d, rs)))):
  match d:
    case B.Design{B.Layout{w, h2, ts}, ins, outs, grid}:
      h

def tray_rates(d: B.Design, +rs: +List<Rate.Rate>, h: M.Yes(Bool.not(B.has_tray(B.tiles_of(d))))) -> M.Yes(Bool.not(B.has_tray(B.tiles_of(L.supplied(d, rs))))):
  match d:
    case B.Design{B.Layout{w, k, tiles}, ins, outs, grid}:
      h

# ---- One swap ----

def ran_out(+z: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +ks: +List<Nat>, +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d))), +a: M.Yes(apt(z, d)), +t: M.Yes(Bool.not(B.has_tray(B.tiles_of(d)))),
  w: Ou.runs_on(q, n, B.site(d), B.placed(d), back(z, d, ks))) -> Ou.runs_on(q, n, B.site(Ou.let_out(z, d)), B.placed(Ou.let_out(z, d)), ks):
  +m = two(z, d)
  +es = extras(d)
  +vs = voids(d)
  +a2 = {M.right(Ou.may_fit(m, es), Sw.fits(z, B.Tile, vs) && (Ou.may_part(m, es) && Nr.parted(z, vs)), a) : M.Yes(Sw.fits(z, B.Tile, vs) && (Ou.may_part(m, es) && Nr.parted(z, vs)))}
  +a3 = {M.right(Sw.fits(z, B.Tile, vs), Ou.may_part(m, es) && Nr.parted(z, vs), a2) : M.Yes(Ou.may_part(m, es) && Nr.parted(z, vs))}
  +fe = {M.left(Ou.may_fit(m, es), Sw.fits(z, B.Tile, vs) && (Ou.may_part(m, es) && Nr.parted(z, vs)), a) : M.Yes(Ou.may_fit(m, es))}
  +fv = {M.left(Sw.fits(z, B.Tile, vs), Ou.may_part(m, es) && Nr.parted(z, vs), a2) : M.Yes(Sw.fits(z, B.Tile, vs))}
  +pe = {M.left(Ou.may_part(m, es), Nr.parted(z, vs), a3) : M.Yes(Ou.may_part(m, es))}
  +pv = {M.right(Ou.may_part(m, es), Nr.parted(z, vs), a3) : M.Yes(Nr.parted(z, vs))}
  +fr = {Ou.drains_free(Ou.outs_of(d), tiles(d)) : M.Both(M.Yes(Ou.free(es)), M.Yes(Ou.free(vs)))}
  %Equal.sym(B.Site, B.site(Ou.let_out(z, d)), after(z, d), new_site(z, d, f)) : Ou.runs_on(q, n, _, B.placed(Ou.let_out(z, d)), ks)
  %Equal.sym(Bool, B.placed(Ou.let_out(z, d)), B.placed(d), placed_out(z, d, f, a)) : Ou.runs_on(q, n, after(z, d), _, ks)
  Ou.pass_ran(m, q, n, B.placed(d), tiles(d), leads(d), es, vs, nodes(d), z, ks, sound_of(d, t), all_low(d), fe, fv, second(M.Yes(Ou.free(es)), M.Yes(Ou.free(vs)), fr), pv, first(M.Yes(Ou.free(es)), M.Yes(Ou.free(vs)), fr), pe,
    (%site_is(d) : Ou.runs_on(q, n, _, B.placed(d), back(z, d, ks)); w))

def kept_out(+z: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +ks: +List<Nat>, +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d))), +a: M.Yes(apt(z, d)), +t: M.Yes(Bool.not(B.has_tray(B.tiles_of(d)))),
  w: Ou.keeps_on(q, n, B.site(d), B.placed(d), back(z, d, ks))) -> Ou.keeps_on(q, n, B.site(Ou.let_out(z, d)), B.placed(Ou.let_out(z, d)), ks):
  +m = two(z, d)
  +es = extras(d)
  +vs = voids(d)
  +a2 = {M.right(Ou.may_fit(m, es), Sw.fits(z, B.Tile, vs) && (Ou.may_part(m, es) && Nr.parted(z, vs)), a) : M.Yes(Sw.fits(z, B.Tile, vs) && (Ou.may_part(m, es) && Nr.parted(z, vs)))}
  +a3 = {M.right(Sw.fits(z, B.Tile, vs), Ou.may_part(m, es) && Nr.parted(z, vs), a2) : M.Yes(Ou.may_part(m, es) && Nr.parted(z, vs))}
  +fe = {M.left(Ou.may_fit(m, es), Sw.fits(z, B.Tile, vs) && (Ou.may_part(m, es) && Nr.parted(z, vs)), a) : M.Yes(Ou.may_fit(m, es))}
  +fv = {M.left(Sw.fits(z, B.Tile, vs), Ou.may_part(m, es) && Nr.parted(z, vs), a2) : M.Yes(Sw.fits(z, B.Tile, vs))}
  +pe = {M.left(Ou.may_part(m, es), Nr.parted(z, vs), a3) : M.Yes(Ou.may_part(m, es))}
  +pv = {M.right(Ou.may_part(m, es), Nr.parted(z, vs), a3) : M.Yes(Nr.parted(z, vs))}
  +fr = {Ou.drains_free(Ou.outs_of(d), tiles(d)) : M.Both(M.Yes(Ou.free(es)), M.Yes(Ou.free(vs)))}
  %Equal.sym(B.Site, B.site(Ou.let_out(z, d)), after(z, d), new_site(z, d, f)) : Ou.keeps_on(q, n, _, B.placed(Ou.let_out(z, d)), ks)
  %Equal.sym(Bool, B.placed(Ou.let_out(z, d)), B.placed(d), placed_out(z, d, f, a)) : Ou.keeps_on(q, n, after(z, d), _, ks)
  Ou.pass_kept(m, q, n, B.placed(d), tiles(d), leads(d), es, vs, nodes(d), z, ks, sound_of(d, t), all_low(d), fe, fv, second(M.Yes(Ou.free(es)), M.Yes(Ou.free(vs)), fr), pv, first(M.Yes(Ou.free(es)), M.Yes(Ou.free(vs)), fr), pe,
    (%site_is(d) : Ou.keeps_on(q, n, _, B.placed(d), back(z, d, ks)); w))

law swap_out:
  for +z: Nat
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +ks: +List<Nat>
  for +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d)))
  for +a: M.Yes(apt(z, d))
  for +t: M.Yes(Bool.not(B.has_tray(B.tiles_of(d))))
  for w: L.works_in(L.Built{back(z, d, ks)}, q, d, n)
  L.works_in(L.Built{ks}, q, Ou.let_out(z, d), n)

def swap_out(z, q, d, n, ks, f, a, t, w):
  (leg, more) = w
  (r, k) = more
  +i = M.split(q, Nat.sub(n, 1n))
  +e = Ou.let_out(z, d)
  ((%Equal.sym(Bool, L.legal(e, i), L.legal(d, i), legal_out(z, d, i, f, a)) : M.Yes(_); leg), (
    ran_out(z, q, d, n, ks, f, a, t, r),
    +rs => o => (
      +u = L.supplied(d, rs)
      (%Equal.sym(B.Design, L.supplied(e, rs), Ou.let_out(z, u), supplied_out(z, d, rs)) : Ou.keeps_on(q, n, B.site(_), B.placed(_), ks)
       kept_out(z, q, u, n, ks, fits_rates(z, d, rs, f), apt_rates(z, d, rs, a), tray_rates(d, rs, t),
        (%Equal.sym(+List<Nat>, back(z, u, ks), back(z, d, ks), back_rates(z, d, rs, ks)) : Ou.keeps_on(q, n, B.site(u), B.placed(u), _)
         k(rs, (%offers_out(z, d, rs, i) : M.Yes(_); o))))))))

def order_out(+z: Nat, +d: B.Design, +ks: +List<Nat>, +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d))), +a: M.Yes(apt(z, d)), +t: M.Yes(Bool.not(B.has_tray(B.tiles_of(d)))), +h: M.Yes(L.shuffled(ks, La.filed(Ou.let_out(z, d))))) ->
    M.Yes(L.shuffled(back(z, d, ks), La.filed(d))):
  +m = two(z, d)
  +es = extras(d)
  +vs = voids(d)
  +a2 = {M.right(Ou.may_fit(m, es), Sw.fits(z, B.Tile, vs) && (Ou.may_part(m, es) && Nr.parted(z, vs)), a) : M.Yes(Sw.fits(z, B.Tile, vs) && (Ou.may_part(m, es) && Nr.parted(z, vs)))}
  +a3 = {M.right(Sw.fits(z, B.Tile, vs), Ou.may_part(m, es) && Nr.parted(z, vs), a2) : M.Yes(Ou.may_part(m, es) && Nr.parted(z, vs))}
  +fe = {M.left(Ou.may_fit(m, es), Sw.fits(z, B.Tile, vs) && (Ou.may_part(m, es) && Nr.parted(z, vs)), a) : M.Yes(Ou.may_fit(m, es))}
  +fv = {M.left(Sw.fits(z, B.Tile, vs), Ou.may_part(m, es) && Nr.parted(z, vs), a2) : M.Yes(Sw.fits(z, B.Tile, vs))}
  +pe = {M.left(Ou.may_part(m, es), Nr.parted(z, vs), a3) : M.Yes(Ou.may_part(m, es))}
  +pv = {M.right(Ou.may_part(m, es), Nr.parted(z, vs), a3) : M.Yes(Nr.parted(z, vs))}
  %Equal.sym(B.Site, B.site(d), Ou.built(tiles(d), leads(d), es, vs, nodes(d)), site_is(d)) : M.Yes(L.shuffled(back(z, d, ks), B.order(B.places_of(_), 0n)))
  Ou.pass_order(m, tiles(d), leads(d), es, vs, nodes(d), z, ks, sound_of(d, t), fe, fv, second(M.Yes(Ou.free(es)), M.Yes(Ou.free(vs)), Ou.drains_free(Ou.outs_of(d), tiles(d))), pv, first(M.Yes(Ou.free(es)), M.Yes(Ou.free(vs)), Ou.drains_free(Ou.outs_of(d), tiles(d))), pe,
    (%new_site(z, d, f) : M.Yes(L.shuffled(ks, B.order(B.places_of(_), 0n))); h))

# A print that works in every order in which it may be built still does with two
# neighbouring outlets changed.
law outlet_swap:
  for +z: Nat
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d)))
  for +t: M.Yes(Bool.not(B.has_tray(B.tiles_of(d))))
  for +w: M.Yes(B.placed(d))
  for b: L.works_built(q, d, n)
  L.works_built(q, Ou.let_out(z, d), n)

def outlet_swap(z, q, d, n, f, t, w, b):
  +a = {apt_of(z, d, f, w) : M.Yes(apt(z, d))}
  La.by_lists(q, Ou.let_out(z, d), n, +ks => +s => swap_out(z, q, d, n, ks, f, a, t, La.listed(q, d, n, b, back(z, d, ks), order_out(z, d, ks, f, a, t, s))))
