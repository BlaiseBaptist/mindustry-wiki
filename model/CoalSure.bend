import Base
import ./AnySupply.bend as S9
import ./AnyUp.bend as Up
import ./Auto.bend as Au
import ./AutoAny.bend as An
import ./AutoDress.bend as Ds
import ./AutoGear.bend as Ge
import ./AutoKeep.bend as Kp
import ./AutoOrder.bend as Ao
import ./AutoPlan.bend as Pl
import ./AutoPorts.bend as Po
import ./AutoPut.bend as Pu
import ./AutoRide.bend as Rd
import ./AutoSpot.bend as Sp
import ./AutoStart.bend as Sa
import ./Behind.bend as H
import ./Blocks.bend as B
import ./BuiltUp.bend as Bd
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Table.bend as Tb
import ./ThreeAny.bend as Th
import ./ThreeRide.bend as Ri
import ./Timing.bend as T

# Written by explore/final46/make_sand.py.
# Auto's law for every order in which the blocks may have been built (sound): a print that
# passes Auto.ok keeps up in all of them.

# d keeps up, built in the order ord, at every rate up to top.
def Keeps(+ord: +List<Nat>, +p: Tb.Print, +top: R.Rate) -> Type:
  @+r:R.Rate -> @+some:Tb.positive(r) -> @+le:R.Le(r, top) ->
    @+c:R.Rate -> @+s:R.Rate -> @+h:K.Enough(Tb.base_of(p), r, c, s) ->
    @+gc:R.Rate -> @+gd:R.Rate -> @+g:K.Enough(Tb.base_of(p), r, gc, gd) ->
    @+fit:M.Yes(S9.suits(L.inlets(Tb.made(p, c, s)), L.inlets(Tb.made(p, gc, gd)))) -> @+l:B.Luck ->
      Up.SteadyAny(Bd.begin(p, c, s, M.Nominal{}, l, ord), Bd.begin(p, c, s, M.Float{}, l, ord), r, S9.asked(Tb.made(p, gc, gd)))

def AnyBuilt(+p: Tb.Print, +top: R.Rate, +os: +List<Nat>) -> Type:
  @+ord:+List<Nat> -> @+so:M.Yes(L.shuffled(ord, os)) -> Keeps(ord, p, top)

law begin_in:
  for +ord: +List<Nat>
  for +p: Tb.Print
  for +places: +List<B.Tile>
  for +feeds: +List<B.Feed>
  for +nodes: +List<Nat>
  for +own: +List<Nat>
  for +t: M.Timing
  for +orders: +List<B.Row>
  for +used: +List<B.Row>
  for +c: R.Rate
  for +s: R.Rate
  for +es: {B.site(Tb.made(p, c, s)) == B.Site{places, K.two_fed(feeds, c, s), nodes, own} : B.Site}
  for +pl: M.Yes(B.placed(Tb.made(p, c, s)))
  for +tr: {B.has_tray(places) == False{} : Bool}
  {B.Live{B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}} == Bd.begin(p, c, s, t, B.Luck{orders, used}, ord) : B.Live}

def begin_in(ord, p, places, feeds, nodes, own, t, orders, used, c, s, es, pl, tr):
  Equal.cong(B.Live, B.Live, x => L.reorder(x, ord), B.Live{B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}}, K.begin(p, c, s, t, B.Luck{orders, used}), Au.begin_is(p, places, feeds, nodes, own, t, orders, used, c, s, es, pl, tr))

# What the check asks, for the order ord.
def good_in(+ord: +List<Nat>, +x: B.Site, +ks: +List<Sp.Spot>, +outs: +List<Nat>, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +k: Nat, +top: Nat) -> Bool:
  match x:
    case B.Site{+places, +feeds, +nodes, +own}:
      Bool.not(B.has_tray(places)) && Kp.checks(places, Ds.bares(places, 0n, places, B.power(places, nodes, own)), Ds.nears(places, places), Pl.kinds_of(ks), ord, outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top)

def in_order(+ord: +List<Nat>, x: B.Site, +ks: +List<Sp.Spot>, +outs: +List<Nat>, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +k: Nat, +top: Nat, +n: Nat, +nl: M.Listed(n, B.order(B.places_of(x), 0n)), +so: M.Yes(L.shuffled(ord, B.order(B.places_of(x), 0n))), +h: M.Yes(Au.good_site(x, ks, outs, jc, qc, js, qs, k, top))) -> M.Yes(good_in(ord, x, ks, outs, jc, qc, js, qs, k, top)):
  match x:
    case B.Site{+places, +feeds, +nodes, +own}:
      +t = Bool.not(B.has_tray(places))
      M.joined(t, Kp.checks(places, Ds.bares(places, 0n, places, B.power(places, nodes, own)), Ds.nears(places, places), Pl.kinds_of(ks), ord, outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top), M.left(t, Kp.checks(places, Ds.bares(places, 0n, places, B.power(places, nodes, own)), Ds.nears(places, places), Pl.kinds_of(ks), B.order(places, 0n), outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top), h), Ao.checks_in(places, Ds.bares(places, 0n, places, B.power(places, nodes, own)), Ds.nears(places, places), Pl.kinds_of(ks), outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top, B.order(places, 0n), ord, n, nl, so, M.right(t, Kp.checks(places, Ds.bares(places, 0n, places, B.power(places, nodes, own)), Ds.nears(places, places), Pl.kinds_of(ks), B.order(places, 0n), outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top), h)))

def mind_of(+ord: +List<Nat>, +places: +List<B.Tile>, +ks: +List<Sp.Spot>, +orders: +List<B.Row>, +used: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> Rd.Mind:
  Rd.Mind{B.cells(places, 0n, places, orders, used), ord, 0n, False{}, 0n, 0n, 0n, 0n, Sa.starts(ks), 0n, 0n, 0n, 0n, R.per_tick(c), R.per_tick(s)}

def begins(+ord: +List<Nat>, +places: +List<B.Tile>, +bs: +List<B.Part>, +ns: +List<Pl.Ways>, +ks: +List<Sp.Spot>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +outs: +List<Nat>, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +k: Nat, +top: Nat, +t: M.Timing, +orders: +List<B.Row>, +r: R.Rate, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +z: Pu.Sizes, gc: R.Rate, gd: R.Rate, +used: +List<B.Row>, +c: R.Rate, +s: R.Rate, +w: +List<S9.Haul>, +ge: Pu.Gears(Sp.Rule{t, o, g, vq, vs, H.per_of(r), H.owed_of(r), 0n, Sp.Free{}}, z),
  +eb: {Ds.bares(places, 0n, places, B.power(places, nodes, own)) == bs : +List<B.Part>}, +en: {Ds.nears(places, places) == ns : +List<Pl.Ways>}, +ek: {Pl.kinds_of(ks) == ks : +List<Sp.Spot>},
  +h: M.Yes(Kp.checks(places, bs, ns, ks, ord, outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top)), +hk: R.Le(r, Tb.rate(Nat.mul(30n, k))), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}),
  set: M.Both(M.Yes(S9.settles(S9.seen(w, 0n, B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}), R.per_tick(gc), 0n)), M.Yes(S9.settles(S9.seen(w, 1n, B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}), R.per_tick(gd), 0n)))) ->
    An.Keep(t, Au.aim_of(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, t, orders, r, o, g, vq, vs, z, gc, gd), mind_of(ord, places, ks, orders, used, c, s), Ri.Ride{w, B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}}):
  match gc gd:
    case R.Rate{+a, +p1} R.Rate{+b, +p2}:
      (x, y) = set
      Kp.keep_new(places, bs, ns, ks, ord, outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top, t, o, g, vq, vs, H.per_of(r), H.owed_of(r), z, B.power(places, nodes, own), orders, used,
        a, Nat.add(p1, Nat.mul(59n, 1n+p1)), b, Nat.add(p2, Nat.mul(59n, 1n+p2)), R.per_tick(c), R.per_tick(s), w, eb, en, ek, ge, Th.per_some(r), Au.full(r, k, hk), h,
        Th.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 40n), a, Nat.add(p1, Nat.mul(59n, 1n+p1)), S9.seen(w, 0n, B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}), Th.under_one(a, p1, oc), Th.coal_use(r, R.Rate{a, p1}, hc), x),
        Th.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 20n), b, Nat.add(p2, Nat.mul(59n, 1n+p2)), S9.seen(w, 1n, B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}), Th.under_one(b, p2, od), Th.sand_use(r, R.Rate{b, p2}, hd), y))

def steady_one(+ord: +List<Nat>, +places: +List<B.Tile>, +bs: +List<B.Part>, +ns: +List<Pl.Ways>, +ks: +List<Sp.Spot>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +outs: +List<Nat>, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +k: Nat, +top: Nat, +orders: +List<B.Row>, +r: R.Rate, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +z: Pu.Sizes, +gc: R.Rate, +gd: R.Rate, +used: +List<B.Row>, +c: R.Rate, +s: R.Rate, +g1: Pu.Gears(Sp.Rule{M.Nominal{}, o, g, vq, vs, H.per_of(r), H.owed_of(r), 0n, Sp.Free{}}, z), +g2: Pu.Gears(Sp.Rule{M.Float{}, o, g, vq, vs, H.per_of(r), H.owed_of(r), 0n, Sp.Free{}}, z),
  +eb: {Ds.bares(places, 0n, places, B.power(places, nodes, own)) == bs : +List<B.Part>}, +en: {Ds.nears(places, places) == ns : +List<Pl.Ways>}, +ek: {Pl.kinds_of(ks) == ks : +List<Sp.Spot>},
  +h: M.Yes(Kp.checks(places, bs, ns, ks, ord, outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top)), +hk: R.Le(r, Tb.rate(Nat.mul(30n, k))), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n})) ->
    Up.SteadyAny(B.Live{B.Plant{B.parts(places, 0n, places, M.Nominal{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}}, B.Live{B.Plant{B.parts(places, 0n, places, M.Float{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}}, r, [R.per_tick(gc), R.per_tick(gd)]):
  An.steady_by(r, [R.per_tick(gc), R.per_tick(gd)], Au.aim_of(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Nominal{}, orders, r, o, g, vq, vs, z, gc, gd), mind_of(ord, places, ks, orders, used, c, s), B.Plant{B.parts(places, 0n, places, M.Nominal{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}, Au.aim_of(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Float{}, orders, r, o, g, vq, vs, z, gc, gd), mind_of(ord, places, ks, orders, used, c, s), B.Plant{B.parts(places, 0n, places, M.Float{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}},
    Au.aim_owes(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Nominal{}, orders, r, o, g, vq, vs, z, gc, gd), Au.aim_part(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Nominal{}, orders, r, o, g, vq, vs, z, gc, gd), Au.aim_owes(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Float{}, orders, r, o, g, vq, vs, z, gc, gd), Au.aim_part(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Float{}, orders, r, o, g, vq, vs, z, gc, gd),
    +w => fair => begins(ord, places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Nominal{}, orders, r, o, g, vq, vs, z, gc, gd, used, c, s, w, g1, eb, en, ek, h, hk, hc, hd, oc, od, Au.settled(B.Plant{B.parts(places, 0n, places, M.Nominal{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}, w, gc, gd, fair)),
    +w => fair => begins(ord, places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Float{}, orders, r, o, g, vq, vs, z, gc, gd, used, c, s, w, g2, eb, en, ek, h, hk, hc, hd, oc, od, Au.settled(B.Plant{B.parts(places, 0n, places, M.Float{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}, w, gc, gd, fair)))

law sound_site:
  for +ord: +List<Nat>
  for +p: Tb.Print
  for +places: +List<B.Tile>
  for +feeds: +List<B.Feed>
  for +nodes: +List<Nat>
  for +own: +List<Nat>
  for +ks: +List<Sp.Spot>
  for +outs: +List<Nat>
  for +jc: Nat
  for +qc: Bool
  for +js: Nat
  for +qs: Bool
  for +k: Nat
  for +top: Nat
  for +e0: {B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) == B.Site{places, feeds, nodes, own} : B.Site}
  for +hp: M.Yes(Po.ports_ok(Tb.base_of(p)))
  for +hq: M.Yes(B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})))
  for +c1: R.Le(Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n})
  for +c2: R.Le(Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n})
  for +hg: M.Yes(good_in(ord, B.Site{places, feeds, nodes, own}, ks, outs, jc, qc, js, qs, k, top))
  Keeps(ord, p, Tb.rate(Nat.mul(30n, k)))

def for_luck(+ord: +List<Nat>, l: B.Luck, +p: Tb.Print, +places: +List<B.Tile>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +ks: +List<Sp.Spot>, +outs: +List<Nat>, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +k: Nat, +top: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +z: Pu.Sizes, +r: R.Rate, +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, +g1: Pu.Gears(Sp.Rule{M.Nominal{}, o, g, vq, vs, H.per_of(r), H.owed_of(r), 0n, Sp.Free{}}, z), +g2: Pu.Gears(Sp.Rule{M.Float{}, o, g, vq, vs, H.per_of(r), H.owed_of(r), 0n, Sp.Free{}}, z),
  +e0: {B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) == B.Site{places, feeds, nodes, own} : B.Site}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +hq: M.Yes(B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))), +hg: M.Yes(good_in(ord, B.Site{places, feeds, nodes, own}, ks, outs, jc, qc, js, qs, k, top)),
  +hk: R.Le(r, Tb.rate(Nat.mul(30n, k))), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n})) -> Up.SteadyAny(Bd.begin(p, c, s, M.Nominal{}, l, ord), Bd.begin(p, c, s, M.Float{}, l, ord), r, S9.asked(Tb.made(p, gc, gd))):
  match l:
    case B.Luck{+orders, +used}:
      +bs = {Ds.bares(places, 0n, places, B.power(places, nodes, own)) : +List<B.Part>}
      +ns = {Ds.nears(places, places) : +List<Pl.Ways>}
      +kz = {Pl.kinds_of(ks) : +List<Sp.Spot>}
      +es = {Au.site_at(p, places, feeds, nodes, own, e0, hp, c, s) : {B.site(Tb.made(p, c, s)) == B.Site{places, K.two_fed(feeds, c, s), nodes, own} : B.Site}}
      +pl = {Po.placed_same(Tb.base_of(p), c, s, hp, hq) : M.Yes(B.placed(Tb.made(p, c, s)))}
      +tr = {Au.tray_no(B.has_tray(places), M.left(Bool.not(B.has_tray(places)), Kp.checks(places, bs, ns, kz, ord, outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top), hg)) : {B.has_tray(places) == False{} : Bool}}
      Th.any_as(B.Live{B.Plant{B.parts(places, 0n, places, M.Nominal{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}}, B.Live{B.Plant{B.parts(places, 0n, places, M.Float{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), ord, [0n, 0n], 0n, False{}, False{}}}, Bd.begin(p, c, s, M.Nominal{}, B.Luck{orders, used}, ord), Bd.begin(p, c, s, M.Float{}, B.Luck{orders, used}, ord), r, [R.per_tick(gc), R.per_tick(gd)], S9.asked(Tb.made(p, gc, gd)),
        begin_in(ord, p, places, feeds, nodes, own, M.Nominal{}, orders, used, c, s, es, pl, tr), begin_in(ord, p, places, feeds, nodes, own, M.Float{}, orders, used, c, s, es, pl, tr), Au.asks(p, places, feeds, nodes, own, gc, gd, Au.site_at(p, places, feeds, nodes, own, e0, hp, gc, gd)),
        steady_one(ord, places, bs, ns, kz, feeds, nodes, own, outs, jc, qc, js, qs, k, top, orders, r, o, g, vq, vs, z, gc, gd, used, c, s, g1, g2, {==}, {==}, Sa.kinds_twice(ks), M.right(Bool.not(B.has_tray(places)), Kp.checks(places, bs, ns, kz, ord, outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top), hg), hk, hc, hd, oc, od))

def for_enough(+ord: +List<Nat>, +p: Tb.Print, +places: +List<B.Tile>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +ks: +List<Sp.Spot>, +outs: +List<Nat>, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +k: Nat, +top: Nat, +e0: {B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) == B.Site{places, feeds, nodes, own} : B.Site}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +hq: M.Yes(B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))), +c1: R.Le(Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n}), +c2: R.Le(Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n}),
  +hg: M.Yes(good_in(ord, B.Site{places, feeds, nodes, own}, ks, outs, jc, qc, js, qs, k, top)), +r: R.Rate, +le: R.Le(r, Tb.rate(Nat.mul(30n, k))), +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, +l: B.Luck, g: K.Enough(Tb.base_of(p), r, gc, gd)) -> Up.SteadyAny(Bd.begin(p, c, s, M.Nominal{}, l, ord), Bd.begin(p, c, s, M.Float{}, l, ord), r, S9.asked(Tb.made(p, gc, gd))):
  (x, y) = g
  (a, b) = x
  (d, e) = y
  for_luck(ord, l, p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, M.one(), M.gap(), T.val(43003328), T.val(18790450), Pu.Sizes{43003360, 18790482, M.middle(), 0, Ge.side_room(), M.gap()}, r, c, s, gc, gd, Au.gears(M.Nominal{}, H.per_of(r), H.owed_of(r)), Au.gears(M.Float{}, H.per_of(r), H.owed_of(r)),
    e0, hp, hq, hg, le, a, b, R.trans(gc, Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n}, d, c1), R.trans(gd, Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n}, e, c2))

def sound_site(ord, p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, e0, hp, hq, c1, c2, hg):
  +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    for_enough(ord, p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, e0, hp, hq, c1, c2, hg, r, le, c, s, gc, gd, l, g)

def sound_go(+ord: +List<Nat>, x: B.Site, +p: Tb.Print, +ks: +List<Sp.Spot>, +outs: +List<Nat>, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +k: Nat, +top: Nat, +e0: {B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) == x : B.Site}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +hq: M.Yes(B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))), +c1: R.Le(Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n}), +c2: R.Le(Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n}),
  +hg: M.Yes(good_in(ord, x, ks, outs, jc, qc, js, qs, k, top))) -> Keeps(ord, p, Tb.rate(Nat.mul(30n, k))):
  match x:
    case B.Site{+places, +feeds, +nodes, +own}:
      sound_site(ord, p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, e0, hp, hq, c1, c2, hg)

# os: the order of the file, n: a number above all of its blocks' numbers.
law sound:
  for +p: Tb.Print
  for +ks: +List<Sp.Spot>
  for +outs: +List<Nat>
  for +jc: Nat
  for +qc: Bool
  for +js: Nat
  for +qs: Bool
  for +k: Nat
  for +top: Nat
  for +os: +List<Nat>
  for +n: Nat
  for +nl: M.Listed(n, os)
  for +eo: {B.order(B.places_of(B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))), 0n) == os : +List<Nat>}
  for +h: M.Yes(Au.ok(p, ks, outs, jc, qc, js, qs, k, top))
  AnyBuilt(p, Tb.rate(Nat.mul(30n, k)), os)

def sound(p, ks, outs, jc, qc, js, qs, k, top, os, n, nl, eo, h):
  +ord => +so => (
    +x = B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))
    +a1 = Po.ports_ok(Tb.base_of(p))
    +a2 = B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))
    +a3 = R.is_le(Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n})
    +a4 = R.is_le(Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n})
    +gs = Au.good_site(x, ks, outs, jc, qc, js, qs, k, top)
    +u = {M.left(a1 && (a2 && (a3 && a4)), gs, h) : M.Yes(a1 && (a2 && (a3 && a4)))}
    +v = {M.right(a1, a2 && (a3 && a4), u) : M.Yes(a2 && (a3 && a4))}
    +y = {M.right(a2, a3 && a4, v) : M.Yes(a3 && a4)}
    sound_go(ord, x, p, ks, outs, jc, qc, js, qs, k, top, {==}, M.left(a1, a2 && (a3 && a4), u), M.left(a2, a3 && a4, v), M.left(a3, a4, y), M.right(a3, a4, y),
      in_order(ord, x, ks, outs, jc, qc, js, qs, k, top, n,
        (%Equal.sym(+List<Nat>, B.order(B.places_of(x), 0n), os, eo) : M.Listed(n, _); nl),
        (%Equal.sym(+List<Nat>, B.order(B.places_of(x), 0n), os, eo) : M.Yes(L.shuffled(ord, _)); so),
        M.right(a1 && (a2 && (a3 && a4)), gs, h))))
