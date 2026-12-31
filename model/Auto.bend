import Base
import ./AnySupply.bend as S9
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./AutoAny.bend as An
import ./AutoDress.bend as Ds
import ./AutoGear.bend as Ge
import ./AutoKeep.bend as Kp
import ./AutoPlan.bend as Pl
import ./AutoPorts.bend as Po
import ./AutoPut.bend as Pu
import ./AutoRide.bend as Rd
import ./AutoSpot.bend as Sp
import ./AutoStart.bend as Sa
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Rate.bend as R
import ./Table.bend as Tb
import ./ThreeAny.bend as Th
import ./ThreeFeed.bend as Tf
import ./ThreeRide.bend as Ri
import ./Timing.bend as T

# A print that passes `ok` keeps up: for every neighbour order, both timings
# and every pattern of arrivals that keeps the guarantee.

# ---- The speeds of the game ----

# A belt is left behind from its start.
def far(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +st: U32, b: Tf.Belt(o, g, s, v, c, j)) -> Dr.Near(o, st, Nat.mul(1n+j, v)):
  (sp, wi) = b
  (a, x) = wi
  A.le_trans(T.val(o), Nat.mul(1n+j, v), Nat.add(T.val(st), Nat.mul(1n+j, v)), a, A.le_add_l(T.val(st), Nat.mul(1n+j, v)))

def gears_by(+ts: M.Timing, +o: U32, +g: U32, +sq: U32, +ss: U32, +mid: U32, +st: U32, +w: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat,
  +e1: {Sp.speed(True{}) == sq : U32}, +e2: {Sp.speed(False{}) == ss : U32}, +e3: {M.entry(True{}) == mid : U32}, +e4: {M.entry(False{}) == st : U32}, +e5: {Ge.side_room() == w : U32}, +e6: {M.gap() == g : U32},
  +q: Ge.Gear(o, g, sq, w, mid, vq, True{}), +s: Ge.Gear(o, g, ss, w, mid, vs, False{})) -> Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, Pu.Sizes{sq, ss, mid, st, w, g}):
  (+bq, q1) = q
  (nq, q2) = q1
  (rq, sq2) = q2
  (+bs, s1) = s
  (ns, s2) = s1
  (rs, ss2) = s2
  (((e1, e2), ((e3, e4), (e5, e6))),
    ((bq, ((nq, far(o, g, sq, vq, 5n, 12n, st, bq)), (sq2, rq))), (bs, ((ns, far(o, g, ss, vs, 12n, 28n, st, bs)), (ss2, rs)))))

def gears(+ts: M.Timing, +m: Nat, +owed: Nat) -> Pu.Gears(Sp.Rule{ts, M.one(), M.gap(), T.val(43003328), T.val(18790450), m, owed, 0n, Sp.Free{}}, Pu.Sizes{43003360, 18790482, M.middle(), 0, Ge.side_room(), M.gap()}):
  gears_by(ts, M.one(), M.gap(), 43003360, 18790482, M.middle(), 0, Ge.side_room(), T.val(43003328), T.val(18790450), m, owed, {==}, {==}, {==}, {==}, {==}, {==}, Ge.quick_gear(), Ge.slow_gear())

# ---- What k smelters can do ----

# 20 a <= 30 k d gives 2 a <= 3 d k.
def full_num(+a: Nat, +d: Nat, +k: Nat, +h: T.Le(Nat.mul(a, 20n), Nat.mul(Nat.mul(30n, k), d))) -> T.Le(Nat.mul(2n, a), Nat.mul(Nat.mul(3n, d), k)):
  +u = {Nat.mul(k, d) : Nat}
  R.le_mul_cancel(Nat.mul(2n, a), Nat.mul(Nat.mul(3n, d), k), 9n,
    (%A.mul_comm(10n, Nat.mul(2n, a)) : T.Le(_, Nat.mul(Nat.mul(Nat.mul(3n, d), k), 10n))
      (%A.mul_comm(10n, Nat.mul(Nat.mul(3n, d), k)) : T.Le(Nat.mul(10n, Nat.mul(2n, a)), _)
        (%Equal.sym(Nat, Nat.mul(Nat.mul(3n, d), k), Nat.mul(3n, Nat.mul(d, k)), A.mul_assoc(3n, d, k)) : T.Le(Nat.mul(10n, Nat.mul(2n, a)), Nat.mul(10n, _))
          (%A.mul_comm(k, d) : T.Le(Nat.mul(10n, Nat.mul(2n, a)), Nat.mul(10n, Nat.mul(3n, _)))
            T.lin(T.Claim{T.Times{10n, T.Times{2n, T.V{0n}}}, T.Times{10n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Times{30n, T.V{1n}}}], [a, u],
              ((%A.mul_comm(a, 20n) : T.Le(_, Nat.mul(30n, u))
                (%A.mul_assoc(30n, k, d) : T.Le(Nat.mul(a, 20n), _)
                  h)), Unit{}), {==}))))))


# r is at most what k smelters make.
def full(r: R.Rate, +k: Nat, +h: R.Le(r, Tb.rate(Nat.mul(30n, k)))) -> T.Le(H.owed_of(r), Nat.mul(H.per_of(r), k)):
  match r:
    case R.Rate{+a, +p}:
      full_num(a, 1n+p, k, h)

# ---- The start of a run ----

def two_zeros(+feeds: +List<B.Feed>, +c: R.Rate, +s: R.Rate) -> {B.zeros(K.two_fed(feeds, c, s)) == [0n, 0n] : +List<Nat>}:
  {==}

def live_of(+x: B.Site, +t: M.Timing, +l: B.Luck, +bad: Bool) -> B.Live:
  B.Live{B.plant_of(x, t, l), B.start(x, l, bad)}

def live_site(+places: +List<B.Tile>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +t: M.Timing, +orders: +List<B.Row>, +used: +List<B.Row>, +c: R.Rate, +s: R.Rate, +tr: {B.has_tray(places) == False{} : Bool}) ->
    {live_of(B.Site{places, K.two_fed(feeds, c, s), nodes, own}, t, B.Luck{orders, used}, B.dock_short(B.Site{places, K.two_fed(feeds, c, s), nodes, own}, B.Luck{orders, used})) == B.Live{B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}} : B.Live}:
  %Equal.sym(Bool, B.has_tray(places), False{}, tr) : {B.Live{B.Plant{B.trays(_, B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), places, orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, B.short_of(B.docked(_, places, orders))}} == B.Live{B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}} : B.Live}
  {==}

law begin_is:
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
  {B.Live{B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}} == K.begin(p, c, s, t, B.Luck{orders, used}) : B.Live}

def begin_is(p, places, feeds, nodes, own, t, orders, used, c, s, es, pl, tr):
  %Equal.sym(Bool, B.placed(Tb.made(p, c, s)), True{}, pl) : {B.Live{B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}} == live_of(B.site(Tb.made(p, c, s)), t, B.Luck{orders, used}, Bool.not(_) || B.dock_short(B.site(Tb.made(p, c, s)), B.Luck{orders, used})) : B.Live}
  %Equal.sym(B.Site, B.site(Tb.made(p, c, s)), B.Site{places, K.two_fed(feeds, c, s), nodes, own}, es) : {B.Live{B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}} == live_of(_, t, B.Luck{orders, used}, B.dock_short(_, B.Luck{orders, used})) : B.Live}
  Equal.sym(B.Live, live_of(B.Site{places, K.two_fed(feeds, c, s), nodes, own}, t, B.Luck{orders, used}, B.dock_short(B.Site{places, K.two_fed(feeds, c, s), nodes, own}, B.Luck{orders, used})), B.Live{B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}}, live_site(places, feeds, nodes, own, t, orders, used, c, s, tr))

# ---- For one request ----

def aim_of(+places: +List<B.Tile>, +bs: +List<B.Part>, +ns: +List<Pl.Ways>, +ks: +List<Sp.Spot>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +outs: +List<Nat>, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +k: Nat, +top: Nat, +t: M.Timing, +orders: +List<B.Row>, +r: R.Rate, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +z: Pu.Sizes, gc: R.Rate, gd: R.Rate) -> Rd.Aim:
  match gc gd:
    case R.Rate{+a, +p1} R.Rate{+b, +p2}:
      Rd.Aim{Pl.Plan{bs, ns, ks, outs, Pl.Gate{K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), jc, qc}, Pl.Gate{K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), js, qs}, k}, B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), t, o, g, vq, vs, H.per_of(r), H.owed_of(r), jc, qc, js, qs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), z, top, a, Nat.add(p1, Nat.mul(59n, 1n+p1)), b, Nat.add(p2, Nat.mul(59n, 1n+p2))}

def aim_owes(+places: +List<B.Tile>, +bs: +List<B.Part>, +ns: +List<Pl.Ways>, +ks: +List<Sp.Spot>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +outs: +List<Nat>, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +k: Nat, +top: Nat, +t: M.Timing, +orders: +List<B.Row>, +r: R.Rate, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +z: Pu.Sizes, gc: R.Rate, gd: R.Rate) -> {Rd.owes(aim_of(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, t, orders, r, o, g, vq, vs, z, gc, gd)) == H.owed_of(r) : Nat}:
  match gc gd:
    case R.Rate{+a, +p1} R.Rate{+b, +p2}:
      {==}

def aim_part(+places: +List<B.Tile>, +bs: +List<B.Part>, +ns: +List<Pl.Ways>, +ks: +List<Sp.Spot>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +outs: +List<Nat>, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +k: Nat, +top: Nat, +t: M.Timing, +orders: +List<B.Row>, +r: R.Rate, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +z: Pu.Sizes, gc: R.Rate, gd: R.Rate) -> {Rd.part(aim_of(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, t, orders, r, o, g, vq, vs, z, gc, gd)) == H.per_of(r) : Nat}:
  match gc gd:
    case R.Rate{+a, +p1} R.Rate{+b, +p2}:
      {==}

def mind_of(+places: +List<B.Tile>, +ks: +List<Sp.Spot>, +orders: +List<B.Row>, +used: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> Rd.Mind:
  Rd.Mind{B.cells(places, 0n, places, orders, used), B.order(places, 0n), 0n, False{}, 0n, 0n, 0n, 0n, Sa.starts(ks), 0n, 0n, 0n, 0n, R.per_tick(c), R.per_tick(s)}

def settled(+m: B.Plant, +x: B.State, +w: +List<S9.Haul>, +gc: R.Rate, +gd: R.Rate, fair: S9.Fair([R.per_tick(gc), R.per_tick(gd)], w, m, x)) -> M.Both(M.Yes(S9.settles(S9.seen(w, 0n, m, x), R.per_tick(gc), 0n)), M.Yes(S9.settles(S9.seen(w, 1n, m, x), R.per_tick(gd), 0n))):
  Th.both_settled(S9.settles(S9.seen(w, 0n, m, x), R.per_tick(gc), 0n), S9.settles(S9.seen(w, 1n, m, x), R.per_tick(gd), 0n), R.per_tick(gc), R.per_tick(gd), w, m, x, {==}, {==}, fair)

def begins(+places: +List<B.Tile>, +bs: +List<B.Part>, +ns: +List<Pl.Ways>, +ks: +List<Sp.Spot>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +outs: +List<Nat>, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +k: Nat, +top: Nat, +t: M.Timing, +orders: +List<B.Row>, +r: R.Rate, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +z: Pu.Sizes, gc: R.Rate, gd: R.Rate, +used: +List<B.Row>, +c: R.Rate, +s: R.Rate, +w: +List<S9.Haul>, +ge: Pu.Gears(Sp.Rule{t, o, g, vq, vs, H.per_of(r), H.owed_of(r), 0n, Sp.Free{}}, z),
  +eb: {Ds.bares(places, 0n, places, B.power(places, nodes, own)) == bs : +List<B.Part>}, +en: {Ds.nears(places, places) == ns : +List<Pl.Ways>}, +ek: {Pl.kinds_of(ks) == ks : +List<Sp.Spot>},
  +h: M.Yes(Kp.checks(places, bs, ns, ks, B.order(places, 0n), outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top)), +hk: R.Le(r, Tb.rate(Nat.mul(30n, k))), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}),
  set: M.Both(M.Yes(S9.settles(S9.seen(w, 0n, B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}), R.per_tick(gc), 0n)), M.Yes(S9.settles(S9.seen(w, 1n, B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}), R.per_tick(gd), 0n)))) ->
    An.Keep(t, aim_of(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, t, orders, r, o, g, vq, vs, z, gc, gd), mind_of(places, ks, orders, used, c, s), Ri.Ride{w, B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}}):
  match gc gd:
    case R.Rate{+a, +p1} R.Rate{+b, +p2}:
      (x, y) = set
      Kp.keep_new(places, bs, ns, ks, B.order(places, 0n), outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top, t, o, g, vq, vs, H.per_of(r), H.owed_of(r), z, B.power(places, nodes, own), orders, used,
        a, Nat.add(p1, Nat.mul(59n, 1n+p1)), b, Nat.add(p2, Nat.mul(59n, 1n+p2)), R.per_tick(c), R.per_tick(s), w, eb, en, ek, ge, Th.per_some(r), full(r, k, hk), h,
        Th.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 40n), a, Nat.add(p1, Nat.mul(59n, 1n+p1)), S9.seen(w, 0n, B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}), Th.under_one(a, p1, oc), Th.coal_use(r, R.Rate{a, p1}, hc), x),
        Th.side_new(H.owed_of(r), Nat.mul(H.per_of(r), 20n), b, Nat.add(p2, Nat.mul(59n, 1n+p2)), S9.seen(w, 1n, B.Plant{B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}), Th.under_one(b, p2, od), Th.sand_use(r, R.Rate{b, p2}, hd), y))

def steady_one(+places: +List<B.Tile>, +bs: +List<B.Part>, +ns: +List<Pl.Ways>, +ks: +List<Sp.Spot>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +outs: +List<Nat>, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +k: Nat, +top: Nat, +orders: +List<B.Row>, +r: R.Rate, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +z: Pu.Sizes, +gc: R.Rate, +gd: R.Rate, +used: +List<B.Row>, +c: R.Rate, +s: R.Rate, +g1: Pu.Gears(Sp.Rule{M.Nominal{}, o, g, vq, vs, H.per_of(r), H.owed_of(r), 0n, Sp.Free{}}, z), +g2: Pu.Gears(Sp.Rule{M.Float{}, o, g, vq, vs, H.per_of(r), H.owed_of(r), 0n, Sp.Free{}}, z),
  +eb: {Ds.bares(places, 0n, places, B.power(places, nodes, own)) == bs : +List<B.Part>}, +en: {Ds.nears(places, places) == ns : +List<Pl.Ways>}, +ek: {Pl.kinds_of(ks) == ks : +List<Sp.Spot>},
  +h: M.Yes(Kp.checks(places, bs, ns, ks, B.order(places, 0n), outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top)), +hk: R.Le(r, Tb.rate(Nat.mul(30n, k))), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n})) ->
    Up.SteadyAny(B.Live{B.Plant{B.parts(places, 0n, places, M.Nominal{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}}, B.Live{B.Plant{B.parts(places, 0n, places, M.Float{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}}, r, [R.per_tick(gc), R.per_tick(gd)]):
  An.steady_by(r, [R.per_tick(gc), R.per_tick(gd)], aim_of(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Nominal{}, orders, r, o, g, vq, vs, z, gc, gd), mind_of(places, ks, orders, used, c, s), B.Plant{B.parts(places, 0n, places, M.Nominal{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}, aim_of(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Float{}, orders, r, o, g, vq, vs, z, gc, gd), mind_of(places, ks, orders, used, c, s), B.Plant{B.parts(places, 0n, places, M.Float{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}},
    aim_owes(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Nominal{}, orders, r, o, g, vq, vs, z, gc, gd), aim_part(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Nominal{}, orders, r, o, g, vq, vs, z, gc, gd), aim_owes(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Float{}, orders, r, o, g, vq, vs, z, gc, gd), aim_part(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Float{}, orders, r, o, g, vq, vs, z, gc, gd),
    +w => fair => begins(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Nominal{}, orders, r, o, g, vq, vs, z, gc, gd, used, c, s, w, g1, eb, en, ek, h, hk, hc, hd, oc, od, settled(B.Plant{B.parts(places, 0n, places, M.Nominal{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}, w, gc, gd, fair)),
    +w => fair => begins(places, bs, ns, ks, feeds, nodes, own, outs, jc, qc, js, qs, k, top, M.Float{}, orders, r, o, g, vq, vs, z, gc, gd, used, c, s, w, g2, eb, en, ek, h, hk, hc, hd, oc, od, settled(B.Plant{B.parts(places, 0n, places, M.Float{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}, w, gc, gd, fair)))

# ---- The print ----

# The checks of a print whose site is worked out. ks: what each block is for,
# outs: the outlets' belts, jc and js: the first belts of coal and of sand.
def good_site(+x: B.Site, +ks: +List<Sp.Spot>, +outs: +List<Nat>, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +k: Nat, +top: Nat) -> Bool:
  match x:
    case B.Site{+places, +feeds, +nodes, +own}:
      Bool.not(B.has_tray(places)) && Kp.checks(places, Ds.bares(places, 0n, places, B.power(places, nodes, own)), Ds.nears(places, places), Pl.kinds_of(ks), B.order(places, 0n), outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top)

# The whole check. For a print given in full it is worked out to True.
def ok(+p: Tb.Print, +ks: +List<Sp.Spot>, +outs: +List<Nat>, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +k: Nat, +top: Nat) -> Bool:
  (Po.ports_ok(Tb.base_of(p)) && (B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) && (R.is_le(Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n}) && R.is_le(Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n})))) &&
    good_site(B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})), ks, outs, jc, qc, js, qs, k, top)

law sound_site:
  for +p: Tb.Print
  for +places: +List<B.Tile>
  for +feeds: +List<B.Feed>
  for +nodes: +List<Nat>
  for +own: +List<Nat>
  for +ks: +List<Sp.Spot>
  for +outs: +List<Nat>
  for +jc: Nat
  for +qc: Pl.Lip
  for +js: Nat
  for +qs: Pl.Lip
  for +k: Nat
  for +top: Nat
  for +e0: {B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) == B.Site{places, feeds, nodes, own} : B.Site}
  for +hp: M.Yes(Po.ports_ok(Tb.base_of(p)))
  for +hq: M.Yes(B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})))
  for +c1: R.Le(Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n})
  for +c2: R.Le(Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n})
  for +hg: M.Yes(good_site(B.Site{places, feeds, nodes, own}, ks, outs, jc, qc, js, qs, k, top))
  Up.AnyUp(p, Tb.rate(Nat.mul(30n, k)))

def fed_twice(+feeds: +List<B.Feed>, +c: R.Rate, +s: R.Rate, +c2: R.Rate, +s2: R.Rate) -> {K.two_fed(K.two_fed(feeds, c, s), c2, s2) == K.two_fed(feeds, c2, s2) : +List<B.Feed>}:
  {==}

# The site for the rates c and s.
def site_at(+p: Tb.Print, +places: +List<B.Tile>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +e0: {B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) == B.Site{places, feeds, nodes, own} : B.Site}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +c: R.Rate, +s: R.Rate) -> {B.site(Tb.made(p, c, s)) == B.Site{places, K.two_fed(feeds, c, s), nodes, own} : B.Site}:
  %e0 : {B.site(Tb.made(p, c, s)) == Po.refed(_, c, s) : B.Site}
  Po.site_is(Tb.base_of(p), c, s, hp)

def tray_no(b: Bool, +h: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{}:
      {==}

def asks(+p: Tb.Print, +places: +List<B.Tile>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +gc: R.Rate, +gd: R.Rate, +e: {B.site(Tb.made(p, gc, gd)) == B.Site{places, K.two_fed(feeds, gc, gd), nodes, own} : B.Site}) -> {[R.per_tick(gc), R.per_tick(gd)] == S9.asked(Tb.made(p, gc, gd)) : +List<R.Rate>}:
  %Equal.sym(B.Site, B.site(Tb.made(p, gc, gd)), B.Site{places, K.two_fed(feeds, gc, gd), nodes, own}, e) : {[R.per_tick(gc), R.per_tick(gd)] == S9.feed_rates(S9.site_feeds(_)) : +List<R.Rate>}
  {==}

def for_luck(l: B.Luck, +p: Tb.Print, +places: +List<B.Tile>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +ks: +List<Sp.Spot>, +outs: +List<Nat>, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +k: Nat, +top: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +z: Pu.Sizes, +r: R.Rate, +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, +g1: Pu.Gears(Sp.Rule{M.Nominal{}, o, g, vq, vs, H.per_of(r), H.owed_of(r), 0n, Sp.Free{}}, z), +g2: Pu.Gears(Sp.Rule{M.Float{}, o, g, vq, vs, H.per_of(r), H.owed_of(r), 0n, Sp.Free{}}, z),
  +e0: {B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) == B.Site{places, feeds, nodes, own} : B.Site}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +hq: M.Yes(B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))), +hg: M.Yes(good_site(B.Site{places, feeds, nodes, own}, ks, outs, jc, qc, js, qs, k, top)),
  +hk: R.Le(r, Tb.rate(Nat.mul(30n, k))), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n})) -> Up.SteadyAny(K.begin(p, c, s, M.Nominal{}, l), K.begin(p, c, s, M.Float{}, l), r, S9.asked(Tb.made(p, gc, gd))):
  match l:
    case B.Luck{+orders, +used}:
      +bs = {Ds.bares(places, 0n, places, B.power(places, nodes, own)) : +List<B.Part>}
      +ns = {Ds.nears(places, places) : +List<Pl.Ways>}
      +kz = {Pl.kinds_of(ks) : +List<Sp.Spot>}
      +es = {site_at(p, places, feeds, nodes, own, e0, hp, c, s) : {B.site(Tb.made(p, c, s)) == B.Site{places, K.two_fed(feeds, c, s), nodes, own} : B.Site}}
      +pl = {Po.placed_same(Tb.base_of(p), c, s, hp, hq) : M.Yes(B.placed(Tb.made(p, c, s)))}
      +tr = {tray_no(B.has_tray(places), M.left(Bool.not(B.has_tray(places)), Kp.checks(places, bs, ns, kz, B.order(places, 0n), outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top), hg)) : {B.has_tray(places) == False{} : Bool}}
      Th.any_as(B.Live{B.Plant{B.parts(places, 0n, places, M.Nominal{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}}, B.Live{B.Plant{B.parts(places, 0n, places, M.Float{}, B.power(places, nodes, own), orders), K.two_fed(feeds, c, s)}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), [0n, 0n], 0n, False{}, False{}}}, K.begin(p, c, s, M.Nominal{}, B.Luck{orders, used}), K.begin(p, c, s, M.Float{}, B.Luck{orders, used}), r, [R.per_tick(gc), R.per_tick(gd)], S9.asked(Tb.made(p, gc, gd)),
        begin_is(p, places, feeds, nodes, own, M.Nominal{}, orders, used, c, s, es, pl, tr), begin_is(p, places, feeds, nodes, own, M.Float{}, orders, used, c, s, es, pl, tr), asks(p, places, feeds, nodes, own, gc, gd, site_at(p, places, feeds, nodes, own, e0, hp, gc, gd)),
        steady_one(places, bs, ns, kz, feeds, nodes, own, outs, jc, qc, js, qs, k, top, orders, r, o, g, vq, vs, z, gc, gd, used, c, s, g1, g2, {==}, {==}, Sa.kinds_twice(ks), M.right(Bool.not(B.has_tray(places)), Kp.checks(places, bs, ns, kz, B.order(places, 0n), outs, K.entry_of(K.first_fed(feeds)), K.dir_of(K.first_fed(feeds)), K.back_of(K.first_fed(feeds)), K.entry_of(K.first_fed(K.after_fed(feeds))), K.dir_of(K.first_fed(K.after_fed(feeds))), K.back_of(K.first_fed(K.after_fed(feeds))), jc, qc, js, qs, k, top), hg), hk, hc, hd, oc, od))

def for_enough(+p: Tb.Print, +places: +List<B.Tile>, +feeds: +List<B.Feed>, +nodes: +List<Nat>, +own: +List<Nat>, +ks: +List<Sp.Spot>, +outs: +List<Nat>, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +k: Nat, +top: Nat, +e0: {B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) == B.Site{places, feeds, nodes, own} : B.Site}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +hq: M.Yes(B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))), +c1: R.Le(Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n}), +c2: R.Le(Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n}),
  +hg: M.Yes(good_site(B.Site{places, feeds, nodes, own}, ks, outs, jc, qc, js, qs, k, top)), +r: R.Rate, +le: R.Le(r, Tb.rate(Nat.mul(30n, k))), +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, +l: B.Luck, g: K.Enough(Tb.base_of(p), r, gc, gd)) -> Up.SteadyAny(K.begin(p, c, s, M.Nominal{}, l), K.begin(p, c, s, M.Float{}, l), r, S9.asked(Tb.made(p, gc, gd))):
  (x, y) = g
  (a, b) = x
  (d, e) = y
  for_luck(l, p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, M.one(), M.gap(), T.val(43003328), T.val(18790450), Pu.Sizes{43003360, 18790482, M.middle(), 0, Ge.side_room(), M.gap()}, r, c, s, gc, gd, gears(M.Nominal{}, H.per_of(r), H.owed_of(r)), gears(M.Float{}, H.per_of(r), H.owed_of(r)),
    e0, hp, hq, hg, le, a, b, R.trans(gc, Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n}, d, c1), R.trans(gd, Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n}, e, c2))

def sound_site(p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, e0, hp, hq, c1, c2, hg):
  +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    for_enough(p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, e0, hp, hq, c1, c2, hg, r, le, c, s, gc, gd, l, g)

# A checked print keeps up at every rate its smelters can make.
law sound:
  for +p: Tb.Print
  for +ks: +List<Sp.Spot>
  for +outs: +List<Nat>
  for +jc: Nat
  for +qc: Pl.Lip
  for +js: Nat
  for +qs: Pl.Lip
  for +k: Nat
  for +top: Nat
  for +h: M.Yes(ok(p, ks, outs, jc, qc, js, qs, k, top))
  Up.AnyUp(p, Tb.rate(Nat.mul(30n, k)))

def sound_go(x: B.Site, +p: Tb.Print, +ks: +List<Sp.Spot>, +outs: +List<Nat>, +jc: Nat, +qc: Pl.Lip, +js: Nat, +qs: Pl.Lip, +k: Nat, +top: Nat, +e0: {B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) == x : B.Site}, +hp: M.Yes(Po.ports_ok(Tb.base_of(p))), +hq: M.Yes(B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n}))), +c1: R.Le(Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n}), +c2: R.Le(Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n}),
  +hg: M.Yes(good_site(x, ks, outs, jc, qc, js, qs, k, top))) -> Up.AnyUp(p, Tb.rate(Nat.mul(30n, k))):
  match x:
    case B.Site{+places, +feeds, +nodes, +own}:
      sound_site(p, places, feeds, nodes, own, ks, outs, jc, qc, js, qs, k, top, e0, hp, hq, c1, c2, hg)

def sound(p, ks, outs, jc, qc, js, qs, k, top, h):
  +a1 = {Po.ports_ok(Tb.base_of(p)) : Bool}
  +a2 = {B.placed(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})) : Bool}
  +a3 = {R.is_le(Tb.first_cap(Tb.base_of(p)), R.Rate{30n, 0n}) : Bool}
  +a4 = {R.is_le(Tb.second_cap(Tb.base_of(p)), R.Rate{30n, 0n}) : Bool}
  +gs = {good_site(B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})), ks, outs, jc, qc, js, qs, k, top) : Bool}
  +u = {M.left(a1 && (a2 && (a3 && a4)), gs, h) : M.Yes(a1 && (a2 && (a3 && a4)))}
  +v = {M.right(a1, a2 && (a3 && a4), u) : M.Yes(a2 && (a3 && a4))}
  +y = {M.right(a2, a3 && a4, v) : M.Yes(a3 && a4)}
  sound_go(B.site(Tb.made(p, R.Rate{0n, 0n}, R.Rate{0n, 0n})), p, ks, outs, jc, qc, js, qs, k, top, {==}, M.left(a1, a2 && (a3 && a4), u), M.left(a2, a3 && a4, v), M.left(a3, a4, y), M.right(a3, a4, y), M.right(a1 && (a2 && (a3 && a4)), gs, h))
