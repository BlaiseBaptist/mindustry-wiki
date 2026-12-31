import Base
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./Swap.bend as Sw
import ./SwapBegin.bend as Be
import ./SwapInit.bend as In
import ./SwapLaw.bend as La
import ./SwapLegal.bend as Le
import ./SwapNear.bend as Nr
import ./SwapOuter.bend as Ou
import ./SwapOutlet.bend as Out
import ./SwapParts.bend as Pa
import ./SwapSite.bend as Si
import ./SwapStep.bend as St
import ./SwapSure.bend as Su

# Two neighbouring tiles of the file change places (tile_swap), or two neighbouring
# outlets (outlet_swap): a print that meets the official law, Rule.works, in every order
# in which it may be built still does. SwapLaw and SwapOutlet say this of Law.works.
# Written by explore/final46/make_rule.py.

# BuiltUp.works_built, said again so that this file doesn't need the prints that run.
def Ever(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @+o:L.Order -> @+ok:M.Yes(L.is_order(o, B.job(d))) -> Rule.works_in(o, q, d, n)

# ---- An order given by its numbers is enough ----

def filed_in(+q: Rate.Request, +d: B.Design, +n: Nat, w: Rule.works_in(L.Built{La.filed(d)}, q, d, n)) -> Rule.works_in(L.Filed{}, q, d, n):
  (leg, k) = w
  +o = {L.Built{La.filed(d)} : L.Order}
  (leg, +rs => +gs => a => b => c => +l => (
    +u = L.supplied(d, rs)
    Su.stay(q, n, S.asked(L.supplied(d, gs)), L.start(o, B.Job{u, M.Nominal{}, l}), L.start(o, B.Job{u, M.Float{}, l}), L.start(L.Filed{}, B.Job{u, M.Nominal{}, l}), L.start(L.Filed{}, B.Job{u, M.Float{}, l}),
      La.start_rates(d, rs, M.Nominal{}, l), La.start_rates(d, rs, M.Float{}, l), k(rs, gs, a, b, c, l))))

def by_order(o: L.Order, +q: Rate.Request, +d: B.Design, +n: Nat, w: @+ks:+List<Nat> -> M.Yes(L.shuffled(ks, La.filed(d))) -> Rule.works_in(L.Built{ks}, q, d, n), h: M.Yes(L.is_order(o, B.job(d)))) -> Rule.works_in(o, q, d, n):
  match o:
    case L.Filed{}:
      filed_in(q, d, n, w(La.filed(d), M.joined(L.within(La.filed(d), La.filed(d), La.filed(d)), L.within(La.filed(d), La.filed(d), La.filed(d)), La.refl_count(La.filed(d), La.filed(d)), La.refl_count(La.filed(d), La.filed(d)))))
    case L.Built{+ks}:
      w(ks, (%La.filed_job(d, M.Nominal{}, B.no_luck()) : M.Yes(L.shuffled(ks, _)); h))

def by_lists(+q: Rate.Request, +d: B.Design, +n: Nat, w: @+ks:+List<Nat> -> M.Yes(L.shuffled(ks, La.filed(d))) -> Rule.works_in(L.Built{ks}, q, d, n)) -> Ever(q, d, n):
  +o => +h => by_order(o, q, d, n, w, h)

def listed(+q: Rate.Request, +d: B.Design, +n: Nat, w: Ever(q, d, n), +ks: +List<Nat>, h: M.Yes(L.shuffled(ks, La.filed(d)))) -> Rule.works_in(L.Built{ks}, q, d, n):
  w(L.Built{ks}, (%Equal.sym(+List<Nat>, L.filed_order(B.init(B.job(d))), La.filed(d), La.filed_job(d, M.Nominal{}, B.no_luck())) : M.Yes(L.shuffled(ks, _)); h))

# ---- Two tiles ----

def rates_e(+z: Nat, fs: +List<B.Feed>) -> {S.feed_rates(St.eL_Feed(z, fs)) == S.feed_rates(fs) : +List<Rate.Rate>}:
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{entry, dir, back, item, +rate}, +r}:
      Equal.cong(+List<Rate.Rate>, +List<Rate.Rate>, t => rate <> t, S.feed_rates(St.eL_Feed(z, r)), S.feed_rates(r), rates_e(z, r))

def feeds_e(+z: Nat, s: B.Site) -> {S.feed_rates(S.site_feeds(In.e_Site(z, s))) == S.feed_rates(S.site_feeds(s)) : +List<Rate.Rate>}:
  match s:
    case B.Site{ps, +fs, nodes, own}:
      rates_e(z, fs)

def asked_at(+z: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +y: M.Yes(In.ready(z, d))) -> {S.asked(L.supplied(In.turned(z, d), gs)) == S.asked(L.supplied(d, gs)) : +List<Rate.Rate>}:
  +v = L.supplied(d, gs)
  %Equal.sym(B.Design, L.supplied(In.turned(z, d), gs), In.turned(z, v), Le.supplied_turned(z, d, gs)) : {S.asked(_) == S.asked(v) : +List<Rate.Rate>}
  %Equal.sym(B.Site, B.site(In.turned(z, v)), In.e_Site(z, B.site(v)), In.site_at(z, v, La.ready_same(z, d, gs, y))) : {S.feed_rates(S.site_feeds(_)) == S.asked(v) : +List<Rate.Rate>}
  feeds_e(z, B.site(v))

def inlets_turned(+z: Nat, d: B.Design, +rs: +List<Rate.Rate>) -> {L.inlets(L.supplied(In.turned(z, d), rs)) == L.inlets(L.supplied(d, rs)) : +List<P.Inlet>}:
  match d:
    case B.Design{B.Layout{w, h, ts}, ins, outs, grid}:
      {==}

def suits_at(+z: Nat, +d: B.Design, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, h: M.Yes(S.suits(L.inlets(L.supplied(In.turned(z, d), rs)), L.inlets(L.supplied(In.turned(z, d), gs))))) -> M.Yes(S.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))):
  %inlets_turned(z, d, rs) : M.Yes(S.suits(_, L.inlets(L.supplied(d, gs))))
  %inlets_turned(z, d, gs) : M.Yes(S.suits(L.inlets(L.supplied(In.turned(z, d), rs)), _))
  h

def stay_at(+z: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +gs: +List<Rate.Rate>, +ks: +List<Nat>, +l: B.Luck, +y: M.Yes(In.ready(z, d)), +fi: M.Yes(Be.fine(z, B.places_of(B.site(d)))),
  w: Su.Sure(q, n, gs, L.start(L.Built{St.eL_Nat(z, ks)}, B.Job{d, M.Nominal{}, La.was(z, d, l)}), L.start(L.Built{St.eL_Nat(z, ks)}, B.Job{d, M.Float{}, La.was(z, d, l)}))) ->
    Su.Sure(q, n, gs, L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Nominal{}, l}), L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Float{}, l})):
  +o = {L.Built{St.eL_Nat(z, ks)} : L.Order}
  +l0 = La.was(z, d, l)
  +x = L.start(o, B.Job{d, M.Nominal{}, l0})
  +v = L.start(o, B.Job{d, M.Float{}, l0})
  Su.stay(q, n, gs, St.e_Live(z, x), St.e_Live(z, v), L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Nominal{}, l}), L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Float{}, l}),
    Equal.sym(B.Live, L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Nominal{}, l}), St.e_Live(z, x), La.begin_at(z, d, M.Nominal{}, l, ks, y, fi)),
    Equal.sym(B.Live, L.start(L.Built{ks}, B.Job{In.turned(z, d), M.Float{}, l}), St.e_Live(z, v), La.begin_at(z, d, M.Float{}, l, ks, y, fi)),
    Su.stay_e(z, q, n, gs, x, v, La.begin_fits(z, d, M.Nominal{}, l0, St.eL_Nat(z, ks), fi), La.begin_fits(z, d, M.Float{}, l0, St.eL_Nat(z, ks), fi), w))

def swap_in(+z: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +ks: +List<Nat>, +h: M.Yes(La.fair(z, B.tiles_of(d))), +y: M.Yes(In.ready(z, d)), +g: M.Yes(Pa.fitsL_Tile(z, B.tiles_of(d))), w: Rule.works_in(L.Built{St.eL_Nat(z, ks)}, q, d, n)) ->
    Rule.works_in(L.Built{ks}, q, In.turned(z, d), n):
  (leg, k) = w
  +e = In.turned(z, d)
  +i = M.split(q, Nat.sub(n, 1n))
  ((%Equal.sym(Bool, L.legal(e, i), L.legal(d, i), Le.legal_at(z, d, i, y, g)) : M.Yes(_); leg), +rs => +gs => a => b => c => +l => (
    +u = L.supplied(d, rs)
    +yu = {La.ready_same(z, d, rs, y) : M.Yes(In.ready(z, u))}
    +fu = {La.fine_of(z, u, La.tiles_same(z, d, rs, h), yu) : M.Yes(Be.fine(z, B.places_of(B.site(u))))}
    %Equal.sym(+List<Rate.Rate>, S.asked(L.supplied(e, gs)), S.asked(L.supplied(d, gs)), asked_at(z, d, gs, y)) : Su.Sure(q, n, _, L.start(L.Built{ks}, B.Job{L.supplied(e, rs), M.Nominal{}, l}), L.start(L.Built{ks}, B.Job{L.supplied(e, rs), M.Float{}, l}))
    %Equal.sym(B.Design, L.supplied(e, rs), In.turned(z, u), Le.supplied_turned(z, d, rs)) : Su.Sure(q, n, S.asked(L.supplied(d, gs)), L.start(L.Built{ks}, B.Job{_, M.Nominal{}, l}), L.start(L.Built{ks}, B.Job{_, M.Float{}, l}))
    stay_at(z, q, u, n, S.asked(L.supplied(d, gs)), ks, l, yu, fu,
      k(rs, gs, (%Le.offers_at(z, d, rs, i, g) : M.Yes(_); a), (%Le.offers_at(z, d, gs, i, g) : M.Yes(_); b), suits_at(z, d, rs, gs, c), La.was(z, u, l)))))

# A print that meets the official law in every order in which it may be built still does
# with two neighbouring tiles of the file changed.
law tile_swap:
  for +z: Nat
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +h: M.Yes(La.fair(z, B.tiles_of(d)))
  for +w: M.Yes(B.placed(d))
  for b: Ever(q, d, n)
  Ever(q, In.turned(z, d), n)

def tile_swap(z, q, d, n, h, w, b):
  +p = {La.placed_parted(z, d, w) : M.Yes(Nr.parted(z, B.shift(B.tiles_of(d))))}
  +y = {La.ready_of(z, d, h, p) : M.Yes(In.ready(z, d))}
  +fi = {La.fine_of(z, d, h, y) : M.Yes(Be.fine(z, B.places_of(B.site(d))))}
  by_lists(q, In.turned(z, d), n, +ks => +s => swap_in(z, q, d, n, ks, h, y, La.open_fits(z, B.tiles_of(d), h, p), listed(q, d, n, b, St.eL_Nat(z, ks), La.order_back(z, d, ks, y, fi, s))))

# ---- Two outlets ----

def stays_on(+q: Rate.Request, +n: Nat, +gs: +List<Rate.Rate>, +s: B.Site, +p: Bool, +ks: +List<Nat>) -> Type:
  @l:B.Luck -> Su.Sure(q, n, gs, Be.going(s, M.Nominal{}, l, p, ks), Be.going(s, M.Float{}, l, p, ks))
