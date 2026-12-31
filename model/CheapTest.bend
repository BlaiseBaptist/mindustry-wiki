import Base
import ../Objective.bend as Obj
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Calm.bend as Calm
import ./Cycle.bend as C
import ./Every.bend as E
import ./Game.bend as Game
import ./Handover.bend as H
import ./Last.bend as Last
import ./LastFamily.bend as Family
import ./LastSplit.bend as Split
import ./LastQuiet.bend as Quiet
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./Service.bend as Service
import ./Slope.bend as Sl
import ./Timing.bend as T

# Five kinds of evidence that a print can't serve a request for more than one smelter a copy. Each is
# a value that a computer can find and a test, `shown`, that looks at it and at the print. If the test
# says yes, the print doesn't meet the official law (shown_fails).

# ---- What is asked ----

# One copy, and more than one smelter can make.
def Needs_two(+q: Rate.Request) -> Data:
  {H.ample(Rate.per_tick(T.wanted_of(q)), 1n, 1n) == False{} : Bool}

def wanted_two(q: Rate.Request, +two: Needs_two(q)) -> H.Wanted(q):
  match q:
    case Rate.Request{Rate.Rate{0n, +p}, +coal, +sand}:
      Empty.absurd(H.Wanted(Rate.Request{Rate.Rate{0n, p}, coal, sand}), A.true_false(two))
    case Rate.Request{Rate.Rate{1n+m, p}, coal, sand}:
      {==}

# ---- Evidence ----

# Starved: raw items reach at most one smelter that has power and a way out for its silicon. Coal and sand
#   aren't told apart here (Slope.usable).
# Unfed: with these marks of what may ever stand where (Handover.certifies), at most one smelter has power,
#   coal, sand and a way out.
# Spills: at full supply and with these neighbor orders, coal or sand leaves the print within so many ticks.
# Escapes: a trail of blocks from an inlet to an outlet that coal or sand runs through before there is any
#   silicon (LastSplit.rushed). It holds for the print in whatever order its tiles stand.
# Stops: the inlets are connected for these rates and guarantee them. The arrivals `run` and then
#   `round` for ever keep that promise, and each round makes at most 1 silicon in 40 ticks.
#   A Haul has one entry for each feed and one more for each rate (Any.on_time); the feeds come first.
type Proof is Data:
  Starved{}
  Unfed{marks: +List<H.Mark>}
  Spills{luck: B.Luck, ticks: Nat}
  Escapes{trail: Split.Trail}
  Stops{luck: B.Luck, rates: +List<Rate.Rate>, run: +List<Any.Haul>, round: +List<Any.Haul>}

def starved(+d: B.Design) -> Bool:
  Nat.is_le(Sl.usable(d), 1n)

def unfed(+d: B.Design, +ms: +List<H.Mark>) -> Bool:
  H.certifies(B.init(B.job(d)), ms) && Nat.is_le(H.makers_in(B.init(B.job(d)), ms), 1n)

def spills(+d: B.Design, +l: B.Luck, +k: Nat) -> Bool:
  Last.faulted(C.run(~B.Live, ~B.step, k, B.init(B.Job{Last.filled(d), M.Nominal{}, l})))

def need(i: M.Item, top: Rate.Rate) -> Rate.Rate:
  match i:
    case M.Coal{}:
      top
    case M.Sand{}:
      Rate.scale(2n, top)
    case M.Silicon{}:
      Rate.Rate{0n, 0n}

# Each rate is one its block carries, and enough for `top` silicon a second.
def rates_do(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +tiles: +List<B.Tile>, +top: Rate.Rate) -> Bool:
  match ins rs:
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      L.takes(B.find(tiles, 0n, x, y), r) && (Rate.is_le(need(item, top), r) && rates_do(rest, more, tiles, top))
    case _ _:
      True{}

def ran(+q: Any.Run, +w: +List<Any.Haul>, +x: Any.Track) -> Any.Track:
  Any.over(~Any.Run, ~Any.Track, ~Any.Haul, ~Any.moved, q, w, x)

def fair(+q: Any.Run, +w: +List<Any.Haul>, +x: Any.Track) -> Bool:
  Any.valid(~Any.Run, ~Any.Track, ~Any.Haul, ~Any.moved, ~Any.on_time, q, w, x)

def sold(+q: Any.Run, +w: +List<Any.Haul>, +x: Any.Track) -> Nat:
  Any.yields(~Any.Run, ~Any.Track, ~Any.Haul, ~Any.moved, ~(k => h => y => Any.makes(~B.silicon, k, h, y)), q, w, x)

def slow(+g: Nat, +z: Nat) -> Bool:
  Nat.is_le(Nat.mul(40n, g), z) && Nat.is_lt(0n, z)

def rounds(+q: Any.Run, +y: Any.Track, +v: +List<Any.Haul>) -> Bool:
  fair(q, v, y) && (Any.same_track(ran(q, v, y), y) && slow(sold(q, v, y), Any.size(~Any.Haul, v)))

def stops_from(+q: Any.Run, +x: Any.Track, +w: +List<Any.Haul>, +v: +List<Any.Haul>) -> Bool:
  fair(q, w, x) && rounds(q, ran(q, w, x), v)

def stops_live(x: B.Live, +gs: +List<Rate.Rate>, +k: Nat, +w: +List<Any.Haul>, +v: +List<Any.Haul>) -> Bool:
  match x:
    case B.Live{B.Plant{+parts, +fs}, +s}:
      stops_from(Any.Run{B.Plant{parts, fs}, gs, Nat.add(Any.feed_count(fs), Any.rate_count(gs)), k}, Any.Track{s, Any.nothing(gs)}, w, v)

def job(+d: B.Design, +rs: +List<Rate.Rate>, +l: B.Luck) -> B.Job:
  B.Job{L.supplied(d, rs), M.Nominal{}, l}

def stops(+d: B.Design, +l: B.Luck, +rs: +List<Rate.Rate>, +w: +List<Any.Haul>, +v: +List<Any.Haul>) -> Bool:
  stops_live(B.init(job(d, rs, l)), Any.asked(L.supplied(d, rs)), Calm.wide(job(d, rs, l)), w, v)

# The evidence p holds for the print d, for requests up to top.
def shown(p: Proof, +top: Rate.Rate, +d: B.Design) -> Bool:
  match p:
    case Starved{}:
      starved(d)
    case Unfed{ms}:
      unfed(d, ms)
    case Spills{l, k}:
      spills(d, l, k)
    case Escapes{+t}:
      Split.rushed(d, t)
    case Stops{+l, +rs, +w, +v}:
      rates_do(L.inlets(d), rs, B.tiles_of(d), top) && stops(d, l, rs, w, v)

# ---- Starved ----

def marks_fail(+q: Rate.Request, +d: B.Design, +two: Needs_two(q), +ok: M.Yes(B.legal(d, M.split(q, 0n))), +ms: +List<H.Mark>, +ce: M.Yes(H.certifies(B.init(B.job(d)), ms)),
    +e: M.Yes(Nat.is_le(H.makers_in(B.init(B.job(d)), ms), 1n)), h: Any.keeps_any(L.Filed{}, q, d, 1n)) -> Empty:
  +r = Rate.per_tick(T.wanted_of(q))
  Last.not_both(H.ample(r, 1n, 1n), Last.more_ample(r, 1n, H.makers_in(B.init(B.job(d)), ms), 1n, e,
    H.delivers_ample(B.init(B.job(d)), ms, r, 1n, ce,
      Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, B.init(B.job(d)), 1n, H.works_delivers(q, d, 1n, (ok, l => Any.any_runs(L.Filed{}, q, d, 1n, ok, h, l)))))), two)

def starved_fails(+q: Rate.Request, +d: B.Design, +two: Needs_two(q), +ok: M.Yes(B.legal(d, M.split(q, 0n))), +e: M.Yes(starved(d)), h: Any.keeps_any(L.Filed{}, q, d, 1n)) -> Empty:
  marks_fail(q, d, two, ok, Sl.marks(d), Sl.certified(d, M.split(q, 0n), ok), e, h)

def unfed_fails(+q: Rate.Request, +d: B.Design, +two: Needs_two(q), +ok: M.Yes(B.legal(d, M.split(q, 0n))), +ms: +List<H.Mark>, +e: M.Yes(unfed(d, ms)), h: Any.keeps_any(L.Filed{}, q, d, 1n)) -> Empty:
  +c = H.certifies(B.init(B.job(d)), ms)
  +m = Nat.is_le(H.makers_in(B.init(B.job(d)), ms), 1n)
  marks_fail(q, d, two, ok, ms, M.left(c, m, e), M.right(c, m, e), h)

# ---- Spills ----

def spills_fails(+q: Rate.Request, +d: B.Design, +two: Needs_two(q), +ok: M.Yes(B.legal(d, M.split(q, 0n))), +l: B.Luck, +k: Nat, +e: M.Yes(spills(d, l, k)), h: Any.keeps_any(L.Filed{}, q, d, 1n)) -> Empty:
  +rs = Last.tops(L.inlets(d), B.tiles_of(d))
  +r = Rate.per_tick(T.wanted_of(q))
  Last.fault_ends(B.init(B.Job{Last.filled(d), M.Nominal{}, l}), r, 1n, k, H.wanted_tick(T.wanted_of(q), wanted_two(q, two)), e,
    Last.first_of(Service.delivers(~B.Live, ~B.step, ~B.silicon, r, B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), 1n),
      L.busy(B.init(B.Job{L.supplied(d, rs), M.Float{}, l}), q, 1n),
      Any.any_keeps(L.Filed{}, q, d, 1n, ok, h, rs, Last.offers_full(d, M.split(q, 0n), ok), l)))

# ---- Escapes ----

def escapes_fails(+q: Rate.Request, +d: B.Design, +two: Needs_two(q), +ok: M.Yes(L.legal(d, M.split(q, 0n))), +t: Split.Trail, +e: M.Yes(Split.rushed(d, t)), h: Any.keeps_any(L.Filed{}, q, d, 1n)) -> Empty:
  +rs = Last.tops(L.inlets(d), B.tiles_of(d))
  +l = Split.luck_of(t)
  +r = Rate.per_tick(T.wanted_of(q))
  +y = {Rule.by_blocks(q, d, 1n, ok) : M.Yes(B.legal(d, M.split(q, 0n)))}
  +raw = {Family.raw_supplied(d, rs, Family.inlets_fine(M.split(q, 0n), d, ok)) : M.Yes(Quiet.all_raw(Family.site_feeds(B.site(Last.filled(d)))))}
  Last.fault_ends(B.init(Split.job_of(d, l)), r, 1n, 100n, H.wanted_tick(T.wanted_of(q), wanted_two(q, two)), Family.family_faults(d, t, raw, e),
    Last.first_of(Service.delivers(~B.Live, ~B.step, ~B.silicon, r, B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), 1n),
      L.busy(B.init(B.Job{L.supplied(d, rs), M.Float{}, l}), q, 1n),
      Any.any_keeps(L.Filed{}, q, d, 1n, y, h, rs, Last.offers_full(d, M.split(q, 0n), y), l)))

# ---- Stops ----

# The use of q is at most what `need` asks for.
def Upto(+q: Rate.Request, +top: Rate.Rate) -> Data:
  Rate.Le(T.wanted_of(q), top)

def use_need(q: Rate.Request, i: M.Item, +top: Rate.Rate, +u: Upto(q, top)) -> Rate.Le(L.use(M.split(q, 0n), i), need(i, top)):
  match q i:
    case Rate.Request{+w, c, s} M.Coal{}:
      E.share_small(w, top, 0n, u)
    case Rate.Request{+w, c, s} M.Sand{}:
      Rate.scale_mono(2n, M.share(w, 0n), top, E.share_small(w, top, 0n, u))
    case Rate.Request{+w, c, s} M.Silicon{}:
      {==}

def or_right(a: Bool, +b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

# An inlet of rate r and others bring at least r.
def one_total(+i: M.Item, +x: Nat, +y: Nat, +from: Game.Rot, +r: Rate.Rate, +more: +List<P.Inlet>) -> Rate.Le(r, P.total(P.Inlet{x, y, from, i, r} <> more, i)):
  +t = P.total(more, i)
  %Equal.sym(Rate.Rate, P.counted(M.same_item(i, i), r, t), Rate.add(r, t), E.hit_total(i, r, t)) : Rate.Le(r, _)
  %E.add_none(r) : Rate.Le(_, Rate.add(r, t))
  Rate.add_mono(r, r, E.none(), t, Rate.refl(r), E.none_least(t))

def rates_offer(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +top: Rate.Rate, +u: Upto(q, top), +e: M.Yes(rates_do(ins, rs, tiles, top))) ->
    M.Yes(L.offer(ins, rs, before, tiles, M.split(q, 0n))):
  match ins rs:
    case Nil{} rs:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      +t = L.takes(B.find(tiles, 0n, x, y), r)
      +n = Rate.is_le(need(item, top), r)
      +z = rates_do(rest, more, tiles, top)
      +own = {P.Inlet{x, y, from, item, old} : P.Inlet}
      +all = {P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest) : +List<P.Inlet>}
      +use = L.use(M.split(q, 0n), item)
      +a = Rate.is_le(old, r)
      +b = Rate.is_le(use, P.total(all, item))
      +c = L.offer(rest, more, own <> before, tiles, M.split(q, 0n))
      +e2 = {M.right(t, n && z, e) : M.Yes(n && z)}
      M.joined(t, (a || b) && c, M.left(t, n && z, e), M.joined(a || b, c,
        or_right(a, b, Rate.trans(use, need(item, top), P.total(all, item), use_need(q, item, top, u),
          Rate.trans(need(item, top), r, P.total(all, item), M.left(n, z, e2), one_total(item, x, y, from, r, List.append(&2, P.Inlet, before, rest))))),
        rates_offer(rest, more, own <> before, tiles, q, top, u, M.right(n, z, e2))))

# 40 g <= z and d < 40 n give d g < n z, for a round of z > 0 ticks.
def slow_less(z: Nat, +n: Nat, +d: Nat, +g: Nat, +some: M.Yes(Nat.is_lt(0n, z)), +a: M.Yes(Nat.is_le(Nat.mul(40n, g), z)), +b: M.Yes(Nat.is_lt(d, Nat.mul(n, 40n)))) -> M.Yes(Nat.is_lt(Nat.mul(d, g), Nat.mul(n, z))):
  match z:
    case 0n:
      Empty.absurd(M.Yes(Nat.is_lt(Nat.mul(d, g), Nat.mul(n, 0n))), M.clash(some))
    case 1n++y:
      +u = {1n+y : Nat}
      Obj.cancel_lt(Nat.mul(d, g), Nat.mul(n, u), 40n,
        (%Equal.sym(Nat, Nat.mul(Nat.mul(d, g), 40n), Nat.mul(d, Nat.mul(g, 40n)), A.mul_assoc(d, g, 40n)) : M.Yes(Nat.is_lt(_, Nat.mul(Nat.mul(n, u), 40n)))
         %A.mul_comm(40n, g) : M.Yes(Nat.is_lt(Nat.mul(d, _), Nat.mul(Nat.mul(n, u), 40n)))
         A.le_lt_trans(Nat.mul(d, Nat.mul(40n, g)), Nat.mul(d, u), Nat.mul(Nat.mul(n, u), 40n), A.mul_le_mul_l(d, Nat.mul(40n, g), u, a),
           (%A.mul_comm(u, d) : M.Yes(Nat.is_lt(_, Nat.mul(Nat.mul(n, u), 40n)))
            %A.mul_comm(40n, Nat.mul(n, u)) : M.Yes(Nat.is_lt(Nat.mul(u, d), _))
            %A.mul_assoc(40n, n, u) : M.Yes(Nat.is_lt(Nat.mul(u, d), _))
            %A.mul_comm(u, Nat.mul(40n, n)) : M.Yes(Nat.is_lt(Nat.mul(u, d), _))
            %A.mul_comm(n, 40n) : M.Yes(Nat.is_lt(Nat.mul(u, d), Nat.mul(u, _)))
            A.mul_lt_mul_l(y, d, Nat.mul(n, 40n), b)))))

def too_many(+n: Nat, +d: Nat, +two: {Nat.is_le(Nat.mul(n, 40n), Nat.mul(d, 1n)) == False{} : Bool}) -> M.Yes(Nat.is_lt(d, Nat.mul(n, 40n))):
  %A.mul_one(d) : M.Yes(Nat.is_lt(_, Nat.mul(n, 40n)))
  A.lt_of_le_false(Nat.mul(n, 40n), Nat.mul(d, 1n), two)

# The two parts of the arrivals as one loop.
def loop_of(+q: Any.Run, +x: Any.Track, +w: +List<Any.Haul>, +v: +List<Any.Haul>, +n: Nat, +d: Nat, +e: M.Yes(stops_from(q, x, w, v)), +b: M.Yes(Nat.is_lt(d, Nat.mul(n, 40n)))) -> Any.TrackLoop(~B.silicon, q, x, n, d):
  +y = ran(q, w, x)
  +g = sold(q, v, y)
  +z = Any.size(~Any.Haul, v)
  +f1 = fair(q, w, x)
  +f2 = fair(q, v, y)
  +sm = Any.same_track(ran(q, v, y), y)
  +le = Nat.is_le(Nat.mul(40n, g), z)
  +lt = Nat.is_lt(0n, z)
  +e2 = {M.right(f1, rounds(q, y, v), e) : M.Yes(f2 && (sm && (le && lt)))}
  +e3 = {M.right(f2, sm && (le && lt), e2) : M.Yes(sm && (le && lt))}
  +e4 = {M.right(sm, le && lt, e3) : M.Yes(le && lt)}
  (w, v, (Any.valid_join(~Any.Run, ~Any.Track, ~Any.Haul, ~Any.moved, ~Any.on_time, q, w, v, x, M.left(f1, rounds(q, y, v), e), M.left(f2, sm && (le && lt), e2)),
    (Any.track_exact(ran(q, v, y), y, M.left(sm, le && lt, e3)), slow_less(z, n, d, g, M.right(le, lt, e4), M.left(le, lt, e4), b))))

def loop_live(x: B.Live, +r: Rate.Rate, +gs: +List<Rate.Rate>, +k: Nat, +w: +List<Any.Haul>, +v: +List<Any.Haul>, +two: {H.ample(r, 1n, 1n) == False{} : Bool}, +e: M.Yes(stops_live(x, gs, k, w, v))) -> Any.slow_loop(~B.silicon, r, 1n, gs, k, x):
  match x:
    case B.Live{B.Plant{+parts, +fs}, +s}:
      loop_of(Any.Run{B.Plant{parts, fs}, gs, Nat.add(Any.feed_count(fs), Any.rate_count(gs)), k}, Any.Track{s, Any.nothing(gs)}, w, v, Rate.num(r), Nat.mul(Rate.den(r), 1n), e,
        too_many(Rate.num(r), Nat.mul(Rate.den(r), 1n), two))

def stops_fails(+q: Rate.Request, +d: B.Design, +top: Rate.Rate, +two: Needs_two(q), +u: Upto(q, top), +l: B.Luck, +rs: +List<Rate.Rate>, +w: +List<Any.Haul>, +v: +List<Any.Haul>,
    +e: M.Yes(rates_do(L.inlets(d), rs, B.tiles_of(d), top) && stops(d, l, rs, w, v)), h: Any.keeps_any(L.Filed{}, q, d, 1n)) -> Empty:
  +a = rates_do(L.inlets(d), rs, B.tiles_of(d), top)
  +o = L.offers(d, rs, M.split(q, 0n))
  +ok = {rates_offer(L.inlets(d), rs, Nil{}, B.tiles_of(d), q, top, u, M.left(a, stops(d, l, rs, w, v), e)) : M.Yes(o)}
  +su = Any.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, rs)))
  Any.fails_not(q, d, 1n, (rs, (rs, (M.joined(o, o && su, ok, M.joined(o, su, ok, Any.suits_self(L.inlets(L.supplied(d, rs))))),
    (l, Inl{loop_live(B.init(job(d, rs, l)), Rate.per_tick(T.wanted_of(q)), Any.asked(L.supplied(d, rs)), Calm.wide(job(d, rs, l)), w, v, two, M.right(a, stops(d, l, rs, w, v), e))})))), h)

# ---- The law ----

# A print for which some evidence holds keeps no request that is up to top and needs two smelters.
law shown_fails:
  for p: Proof
  for +q: Rate.Request
  for +d: B.Design
  for +top: Rate.Rate
  for +two: Needs_two(q)
  for +u: Upto(q, top)
  for +e: M.Yes(shown(p, top, d))
  for w: Rule.works(q, d, 1n)
  Empty

def shown_fails(p, q, d, top, two, u, e, w):
  match p:
    case Starved{}:
      (+ok, h) = w
      starved_fails(q, d, two, Rule.by_blocks(q, d, 1n, ok), e, h)
    case Unfed{+ms}:
      (+ok, h) = w
      unfed_fails(q, d, two, Rule.by_blocks(q, d, 1n, ok), ms, e, h)
    case Spills{+l, +k}:
      (+ok, h) = w
      spills_fails(q, d, two, Rule.by_blocks(q, d, 1n, ok), l, k, e, h)
    case Escapes{+t}:
      (+ok, h) = w
      escapes_fails(q, d, two, ok, t, e, h)
    case Stops{+l, +rs, +r, +v}:
      (ok, h) = w
      stops_fails(q, d, top, two, u, l, rs, r, v, e, h)
