import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Final.bend as F
import ./Game.bend as Game
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Timing.bend as T

# Why four smelters in a box of 11x2 don't work: every candidate either lets
# coal or sand out, or holds a block that never passes anything on.
#
# Leaks. Coal or sand at an outlet is a fault, a fault never ends, and a print
# with a fault delivers nothing. L.works asks for every neighbour order and for
# every supply an inlet's block can carry. So one run of finitely many ticks, in
# an order and at a supply of our choice, that ends in a fault refutes a design
# for every request, every number of copies and every rate of its own inlets.

# ---- A fault never ends ----

def faulted(x: B.Live) -> Bool:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      fault

def stays(p: B.Pour, clock: Nat, m: B.Plant) -> M.Yes(faulted(B.after(m, B.close(p, clock, True{})))):
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}:
      {==}

def nothing(p: B.Pour, clock: Nat) -> {M.silicon_in(B.report_of(B.close(p, clock, True{}))) == 0n : Nat}:
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}:
      {==}

def still_faulted(x: B.Live, +e: M.Yes(faulted(x))) -> M.Yes(faulted(B.step(x))):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +p = B.ran(parts, t, B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))
      %Equal.sym(Bool, fault, True{}, e) : M.Yes(faulted(B.after(B.Plant{parts, feeds}, B.close(p, now, _))))
      stays(p, now, B.Plant{parts, feeds})

def none_sold(x: B.Live, +e: M.Yes(faulted(x))) -> {B.silicon(x) == 0n : Nat}:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +p = B.ran(parts, t, B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))
      %Equal.sym(Bool, fault, True{}, e) : {M.silicon_in(B.report_of(B.close(p, now, _))) == 0n : Nat}
      nothing(p, now)

def dead(t: Nat, +x: B.Live, +e: M.Yes(faulted(x))) -> {C.made(~B.Live, ~B.step, ~B.silicon, t, x) == 0n : Nat}:
  match t:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, B.silicon(x), 0n, none_sold(x, e)) : {Nat.add(_, C.made(~B.Live, ~B.step, ~B.silicon, p, B.step(x))) == 0n : Nat}
      dead(p, B.step(x), still_faulted(x, e))

def zero_le(n: Nat) -> T.Le(0n, n):
  match n:
    case 0n:
      {==}
    case 1n+p:
      {==}

# After a fault at tick k, no horizon has more than the first k ticks made.
def capped(k: Nat, t: Nat, +x: B.Live, +e: M.Yes(faulted(C.run(~B.Live, ~B.step, k, x)))) ->
    T.Le(C.made(~B.Live, ~B.step, ~B.silicon, t, x), C.made(~B.Live, ~B.step, ~B.silicon, k, x)):
  match k t:
    case 0n +t:
      %Equal.sym(Nat, C.made(~B.Live, ~B.step, ~B.silicon, t, x), 0n, dead(t, x, e)) : T.Le(_, 0n)
      {==}
    case 1n++j 0n:
      zero_le(C.made(~B.Live, ~B.step, ~B.silicon, 1n+j, x))
    case 1n++j 1n++u:
      A.add_le_add_l(B.silicon(x), C.made(~B.Live, ~B.step, ~B.silicon, u, B.step(x)), C.made(~B.Live, ~B.step, ~B.silicon, j, B.step(x)), capped(j, u, B.step(x), e))

def not_zero(n: Nat, a: M.Yes(Nat.is_lt(0n, n)), b: M.Yes(Nat.is_le(n, 0n))) -> Empty:
  match n:
    case 0n:
      M.clash(a)
    case 1n+p:
      M.clash(b)

# No rate above 0 is kept up by a machine that faults at some tick k.
def fault_stops(+x: B.Live, +r: Rate.Rate, +n: Nat, +k: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), +e: M.Yes(faulted(C.run(~B.Live, ~B.step, k, x))),
    claim: C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), x)) -> Empty:
  (+c, all) = claim
  +dn = Nat.mul(Rate.den(r), n)
  +top = Nat.add(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, k, x)), c)
  not_zero(Rate.num(r), want, H.slope(Nat.is_le(Rate.num(r), 0n), Rate.num(r), 0n, top, {==},
    +t => A.le_trans(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x)), c), top,
      T.as_le(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x)), c), all(t)),
      A.add_le_add_r(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x)), Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, k, x)), c,
        A.mul_le_mul_l(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x), C.made(~B.Live, ~B.step, ~B.silicon, k, x), capped(k, t, x, e))))))

def fault_ends(+x: B.Live, +r: Rate.Rate, +n: Nat, +k: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), +e: M.Yes(faulted(C.run(~B.Live, ~B.step, k, x))),
    d: Service.delivers(~B.Live, ~B.step, ~B.silicon, r, x, n)) -> Empty:
  fault_stops(x, r, n, k, want, e, Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, x, n, d))

# ---- Full supply is always allowed ----

# What the outside may bring at most: what the inlet's block carries.
def most(s: Maybe<&2, B.Spot>) -> Rate.Rate:
  match s:
    case None{}:
      Rate.Rate{0n, 0n}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      B.carries(b)

def tops(ins: +List<P.Inlet>, +tiles: +List<B.Tile>) -> +List<Rate.Rate>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      most(B.find(tiles, 0n, x, y)) <> tops(rest, tiles)

# The design with every inlet at that rate.
def filled(+d: B.Design) -> B.Design:
  L.supplied(d, tops(L.inlets(d), B.tiles_of(d)))

def takes_most(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, +e: M.Yes(B.inlet_at(s, b, x, y, from, item, rate))) ->
    M.Yes(L.takes(s, most(s)) && Rate.is_le(rate, most(s))):
  match s:
    case None{}:
      Empty.absurd(M.Yes(False{}), M.clash(e))
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, rot, set, to, links}}}:
      M.joined(Rate.is_le(B.carries(blk), B.carries(blk)), Rate.is_le(rate, B.carries(blk)),
        A.le_refl(Nat.mul(Rate.num(B.carries(blk)), Rate.den(B.carries(blk)))),
        M.right(B.is_input(item), Rate.is_le(rate, B.carries(blk)),
          M.right(B.looks_out(b, x, y, from), B.is_input(item) && Rate.is_le(rate, B.carries(blk)),
            M.right(B.is_port(blk), B.looks_out(b, x, y, from) && (B.is_input(item) && Rate.is_le(rate, B.carries(blk))), e))))

def or_left(a: Bool, -b: Bool, e: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(e))

def offers_most(ins: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +b: B.Bounds, +e: M.Yes(B.inlets_ok(ins, tiles, b))) ->
    M.Yes(L.offer(ins, tops(ins, tiles), before, tiles, q)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest}:
      +s = B.find(tiles, 0n, x, y)
      +r = most(s)
      +both = takes_most(s, b, x, y, from, item, old, M.left(B.inlet_at(s, b, x, y, from, item, old), B.inlets_ok(rest, tiles, b), e))
      +spare = Rate.is_le(L.use(q, item), P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest), item))
      +more = L.offer(rest, tops(rest, tiles), P.Inlet{x, y, from, item, old} <> before, tiles, q)
      M.joined(L.takes(s, r), (Rate.is_le(old, r) || spare) && more, M.left(L.takes(s, r), Rate.is_le(old, r), both),
        M.joined(Rate.is_le(old, r) || spare, more, or_left(Rate.is_le(old, r), spare, M.right(L.takes(s, r), Rate.is_le(old, r), both)),
          offers_most(rest, P.Inlet{x, y, from, item, old} <> before, tiles, q, b,
            M.right(B.inlet_at(s, b, x, y, from, item, old), B.inlets_ok(rest, tiles, b), e))))

def inlets_legal(d: B.Design, q: Rate.Request, +e: M.Yes(B.ports_ok(d, q))) -> M.Yes(B.inlets_ok(L.inlets(d), B.tiles_of(d), B.bounds(B.tiles_of(d)))):
  match d q:
    case B.Design{B.Layout{w, h, +tiles}, +ins, +outs, +grid} Rate.Request{wanted, +coal, +sand}:
      +b = B.bounds(tiles)
      +t5 = {Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) &&
        (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) &&
        (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))) : Bool}
      +t4 = {B.inlets_ok(ins, tiles, b) && (B.outlets_ok(outs, tiles, b) && t5) : Bool}
      M.left(B.inlets_ok(ins, tiles, b), B.outlets_ok(outs, tiles, b) && t5,
        M.right(B.some_outlet(outs), t4, M.right(Nat.is_lt(0n, B.smelters(tiles)), B.some_outlet(outs) && t4,
          M.right(B.box_ok(b), Nat.is_lt(0n, B.smelters(tiles)) && (B.some_outlet(outs) && t4), e))))

def offers_full(+d: B.Design, +q: Rate.Request, +e: M.Yes(B.legal(d, q))) -> M.Yes(L.offers(d, tops(L.inlets(d), B.tiles_of(d)), q)):
  offers_most(L.inlets(d), Nil{}, B.tiles_of(d), q, B.bounds(B.tiles_of(d)), inlets_legal(d, q, M.right(B.placed(d), B.ports_ok(d, q), e)))

# ---- Leaks refute a design ----

def first_of(-X: Type, -Y: Type, p: X & Y) -> X:
  (a, b) = p
  a

def kept(+q: Rate.Request, +d: B.Design, +n: Nat, +rs: +List<Rate.Rate>, +ok: M.Yes(L.offers(d, rs, M.split(q, Nat.sub(n, 1n)))), +l: B.Luck, w: L.works(q, d, n)) ->
    Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), n):
  (legal, more) = w
  (own, any) = more
  first_of(Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), n),
    L.busy(B.init(B.Job{L.supplied(d, rs), M.Float{}, l}), q, n), any(rs, ok, l))

# A design that works never faults, at any supply it may be offered and in any neighbour order.
def works_clean(+q: Rate.Request, +d: B.Design, +n: Nat, +want: H.Wanted(q), +rs: +List<Rate.Rate>, +ok: M.Yes(L.offers(d, rs, M.split(q, Nat.sub(n, 1n)))), +l: B.Luck, +k: Nat,
    +e: M.Yes(faulted(C.run(~B.Live, ~B.step, k, B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l})))), w: L.works(q, d, n)) -> Empty:
  fault_ends(B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), Rate.per_tick(T.wanted_of(q)), n, k, H.wanted_tick(T.wanted_of(q), want), e, kept(q, d, n, rs, ok, l, w))

# Whether the design faults within k ticks at full supply, with luck l.
def leaks(+d: B.Design, +l: B.Luck, +k: Nat) -> Bool:
  faulted(C.run(~B.Live, ~B.step, k, B.init(B.Job{filled(d), M.Nominal{}, l})))

def leak_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +want: H.Wanted(q), +l: B.Luck, +k: Nat, +e: M.Yes(leaks(d, l, k)), w: L.works(q, d, n)) -> Empty:
  (+legal, more) = w
  works_clean(q, d, n, want, tops(L.inlets(d), B.tiles_of(d)), offers_full(d, M.split(q, Nat.sub(n, 1n)),
    M.left(B.legal(d, M.split(q, Nat.sub(n, 1n))), L.enough(L.inlets(d), M.Coal{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{})), legal)),
    l, k, e, (legal, more))

# ---- Blocks that pass nothing on ----

# q asks n copies for more than three smelters each can make.
def Needs_four(+q: Rate.Request, +n: Nat) -> Data:
  {H.ample(Rate.per_tick(T.wanted_of(q)), n, 3n) == False{} : Bool}

def more_ample(+r: Rate.Rate, +n: Nat, +u: Nat, +v: Nat, +a: M.Yes(Nat.is_le(u, v)), +e: M.Yes(H.ample(r, n, u))) -> M.Yes(H.ample(r, n, v)):
  A.le_trans(Nat.mul(Rate.num(r), 40n), Nat.mul(Nat.mul(Rate.den(r), n), u), Nat.mul(Nat.mul(Rate.den(r), n), v), e,
    A.mul_le_mul_l(Nat.mul(Rate.den(r), n), u, v, a))

# At most three smelters can ever get coal and sand and be rid of their silicon.
def starved(+d: B.Design) -> Bool:
  H.certified(d) && Nat.is_le(H.makers(d), 3n)

def starved_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +e: M.Yes(starved(d)), w: L.works(q, d, n)) -> Empty:
  +r = Rate.per_tick(T.wanted_of(q))
  M.clash(Equal.trans(Bool, False{}, H.ample(r, n, 3n), True{}, Equal.sym(Bool, H.ample(r, n, 3n), False{}, four),
    more_ample(r, n, H.makers(d), 3n, M.right(H.certified(d), Nat.is_le(H.makers(d), 3n), e),
      H.works_ample(q, d, n, w, H.marks(B.init(B.job(d))), M.left(H.certified(d), Nat.is_le(H.makers(d), 3n), e)))))

# ---- Both tests as one ----

def not_both(b: Bool, e: M.Yes(b), f: {b == False{} : Bool}) -> Empty:
  match b:
    case True{}:
      A.true_false(f)
    case False{}:
      M.clash(e)

def needs_wanted(q: Rate.Request, +n: Nat, four: Needs_four(q, n)) -> H.Wanted(q):
  match q:
    case Rate.Request{Rate.Rate{0n, +p}, +coal, +sand}:
      +top = Nat.mul(Nat.mul(Rate.den(Rate.per_tick(Rate.Rate{0n, p})), n), 3n)
      Empty.absurd(H.Wanted(Rate.Request{Rate.Rate{0n, p}, coal, sand}), not_both(Nat.is_le(0n, top), zero_le(top), four))
    case Rate.Request{Rate.Rate{1n+m, p}, coal, sand}:
      {==}

def fails(+d: B.Design, +l: B.Luck, +k: Nat) -> Bool:
  leaks(d, l, k) || starved(d)

def either(a: Bool, -b: Bool, -W: Type, w: W, e: M.Yes(a || b), f: M.Yes(a) -> W -> Empty, g: M.Yes(b) -> W -> Empty) -> Empty:
  match a:
    case True{}:
      f({==}, w)
    case False{}:
      g(e, w)

# A design that fails the test for one luck and one number of ticks serves no request that needs
# four smelters a copy, whatever its inlets' rates are.
def fails_four(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +l: B.Luck, +k: Nat, +e: M.Yes(fails(d, l, k)), w: L.works(q, d, n)) -> Empty:
  either(leaks(d, l, k), starved(d), L.works(q, d, n), w, e, +y => v => leak_fails(q, d, n, needs_wanted(q, n, four), l, k, y, v), +y => v => starved_fails(q, d, n, four, y, v))

# ---- Runs in pieces ----
# The kernel can't carry a whole run in one step, so a run is cut at states written out in full.

def begun(+d: B.Design, +l: B.Luck, +s: B.Site, +p: B.Plant, +x: B.State, e: {B.site(d) == s : B.Site}, +ok: M.Yes(B.all_modelled(B.tiles_of(d)) && B.apart(B.places_of(s))),
    +docks: {B.dock_short(s, l) == False{} : Bool}, +plant: {B.plant_of(s, M.Nominal{}, l) == p : B.Plant}, +state: {B.start(s, l, False{}) == x : B.State}) ->
    {B.init(B.Job{d, M.Nominal{}, l}) == B.Live{p, x} : B.Live}:
  +y = B.all_modelled(B.tiles_of(d))
  %Equal.sym(B.Site, B.site(d), s, e) : {B.Live{B.plant_of(_, M.Nominal{}, l), B.start(_, l, Bool.not(y && B.apart(B.places_of(_))) || B.dock_short(_, l))} == B.Live{p, x} : B.Live}
  %Equal.sym(Bool, y && B.apart(B.places_of(s)), True{}, ok) : {B.Live{B.plant_of(s, M.Nominal{}, l), B.start(s, l, Bool.not(_) || B.dock_short(s, l))} == B.Live{p, x} : B.Live}
  %Equal.sym(Bool, B.dock_short(s, l), False{}, docks) : {B.Live{B.plant_of(s, M.Nominal{}, l), B.start(s, l, _)} == B.Live{p, x} : B.Live}
  %plant : {B.Live{B.plant_of(s, M.Nominal{}, l), B.start(s, l, False{})} == B.Live{_, x} : B.Live}
  %state : {B.Live{B.plant_of(s, M.Nominal{}, l), B.start(s, l, False{})} == B.Live{B.plant_of(s, M.Nominal{}, l), _} : B.Live}
  {==}

# a ticks from x lead to y, and b more to a fault.
def onward(+a: Nat, +b: Nat, +x: B.Live, +y: B.Live, e: {C.run(~B.Live, ~B.step, a, x) == y : B.Live}, f: M.Yes(faulted(C.run(~B.Live, ~B.step, b, y)))) ->
    M.Yes(faulted(C.run(~B.Live, ~B.step, Nat.add(a, b), x))):
  %Equal.sym(B.Live, C.run(~B.Live, ~B.step, Nat.add(a, b), x), C.run(~B.Live, ~B.step, b, C.run(~B.Live, ~B.step, a, x)), C.run_add(~B.Live, ~B.step, a, b, x)) : M.Yes(faulted(_))
  %Equal.sym(B.Live, C.run(~B.Live, ~B.step, a, x), y, e) : M.Yes(faulted(C.run(~B.Live, ~B.step, b, _)))
  f

# leaks, from the start written out as x.
def leaks_from(+d: B.Design, +l: B.Luck, +k: Nat, +full: B.Design, +x: B.Live, a: {filled(d) == full : B.Design}, b: {B.init(B.Job{full, M.Nominal{}, l}) == x : B.Live},
    f: M.Yes(faulted(C.run(~B.Live, ~B.step, k, x)))) -> M.Yes(leaks(d, l, k)):
  %Equal.sym(B.Design, filled(d), full, a) : M.Yes(faulted(C.run(~B.Live, ~B.step, k, B.init(B.Job{_, M.Nominal{}, l}))))
  %Equal.sym(B.Live, B.init(B.Job{full, M.Nominal{}, l}), x, b) : M.Yes(faulted(C.run(~B.Live, ~B.step, k, _)))
  f

# The same for a print whose smelters are cut off: ms are the marks of Handover, written out.
def full_kept(+q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, w: L.works(q, d, n)) ->
    Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), B.init(B.Job{filled(d), M.Nominal{}, l}), n):
  (+legal, more) = w
  +s = M.split(q, Nat.sub(n, 1n))
  kept(q, d, n, tops(L.inlets(d), B.tiles_of(d)), offers_full(d, s,
    M.left(B.legal(d, s), L.enough(L.inlets(d), M.Coal{}, L.use(s, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(s, M.Sand{})), legal)), l, (legal, more))

def cut_off(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +l: B.Luck, +full: B.Design, +x: B.Live, +ms: +List<H.Mark>,
    a: {filled(d) == full : B.Design}, b: {B.init(B.Job{full, M.Nominal{}, l}) == x : B.Live}, +ok: M.Yes(H.certifies(x, ms)), +few: M.Yes(Nat.is_le(H.makers_in(x, ms), 3n)), w: L.works(q, d, n)) -> Empty:
  +r = Rate.per_tick(T.wanted_of(q))
  not_both(H.ample(r, n, 3n), more_ample(r, n, H.makers_in(x, ms), 3n, few, H.delivers_ample(x, ms, r, n, ok, Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, x, n,
    (%b : Service.delivers(~B.Live, ~B.step, ~B.silicon, r, _, n)
     %a : Service.delivers(~B.Live, ~B.step, ~B.silicon, r, B.init(B.Job{_, M.Nominal{}, l}), n)
     full_kept(q, d, n, l, w))))), four)

# ---- In units ----
# A share of at least 31 units of 0.15 silicon a second (Final.units) needs four smelters.

def both_double(+a: Nat, +pp: Nat, +kk: Nat) ->
    {Nat.mul(Nat.mul(Nat.mul(30n, kk), Nat.mul(3n, pp)), 2n) == Nat.mul(Nat.mul(Nat.mul(60n, pp), kk), 3n) : Nat}:
  +z = Nat.mul(pp, kk)
  +l1 = {Equal.trans(Nat, Nat.mul(Nat.mul(30n, kk), Nat.mul(3n, pp)), Nat.mul(30n, Nat.mul(kk, Nat.mul(3n, pp))), Nat.mul(90n, z), A.mul_assoc(30n, kk, Nat.mul(3n, pp)),
    (%Equal.sym(Nat, Nat.mul(kk, Nat.mul(3n, pp)), Nat.mul(3n, Nat.mul(kk, pp)), Rate.mul_left(kk, 3n, pp)) : {Nat.mul(30n, _) == Nat.mul(90n, z) : Nat}
     %A.mul_comm(pp, kk) : {Nat.mul(30n, Nat.mul(3n, _)) == Nat.mul(90n, z) : Nat}
     Equal.sym(Nat, Nat.mul(90n, z), Nat.mul(30n, Nat.mul(3n, z)), A.mul_assoc(30n, 3n, z)))) :
    {Nat.mul(Nat.mul(30n, kk), Nat.mul(3n, pp)) == Nat.mul(90n, z) : Nat}}
  %Equal.sym(Nat, Nat.mul(Nat.mul(30n, kk), Nat.mul(3n, pp)), Nat.mul(90n, z), l1) : {Nat.mul(_, 2n) == Nat.mul(Nat.mul(Nat.mul(60n, pp), kk), 3n) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, pp), kk), Nat.mul(60n, z), A.mul_assoc(60n, pp, kk)) : {Nat.mul(Nat.mul(90n, z), 2n) == Nat.mul(_, 3n) : Nat}
  %A.mul_comm(2n, Nat.mul(90n, z)) : {_ == Nat.mul(Nat.mul(60n, z), 3n) : Nat}
  %A.mul_comm(3n, Nat.mul(60n, z)) : {Nat.mul(2n, Nat.mul(90n, z)) == _ : Nat}
  Equal.trans(Nat, Nat.mul(2n, Nat.mul(90n, z)), Nat.mul(180n, z), Nat.mul(3n, Nat.mul(60n, z)),
    Equal.sym(Nat, Nat.mul(180n, z), Nat.mul(2n, Nat.mul(90n, z)), A.mul_assoc(2n, 90n, z)), A.mul_assoc(3n, 60n, z))

def three_do(+a: Nat, +p: Nat, +c: Rate.Rate, +s: Rate.Rate, +k: Nat, +e: M.Yes(H.ample(Rate.per_tick(Rate.Rate{1n+a, p}), 1n+k, 3n))) ->
    M.Yes(Nat.is_le(F.units(M.split(F.ask(a, p, c, s), Nat.sub(1n+k, 1n))), 30n)):
  +top = Nat.mul(Nat.mul(30n, 1n+k), Nat.mul(3n, 1n+p))
  %Equal.sym(Nat, F.units(M.split(F.ask(a, p, c, s), Nat.sub(1n+k, 1n))), F.ceil(F.units(F.ask(a, p, c, s)), k), F.share_units(a, p, c, s, k)) : M.Yes(Nat.is_le(_, 30n))
  F.ceil_least(F.units(F.ask(a, p, c, s)), k, 30n, F.ceil_least(Nat.mul(1n+a, 20n), F.thrice(p), Nat.mul(30n, 1n+k),
    Rate.le_mul_cancel(Nat.mul(1n+a, 20n), top, 1n,
      (%Equal.sym(Nat, Nat.mul(Nat.mul(1n+a, 20n), 2n), Nat.mul(1n+a, 40n), A.mul_assoc(1n+a, 20n, 2n)) : M.Yes(Nat.is_le(_, Nat.mul(top, 2n)))
       %Equal.sym(Nat, Nat.mul(top, 2n), Nat.mul(Nat.mul(Nat.mul(60n, 1n+p), 1n+k), 3n), both_double(a, 1n+p, 1n+k)) : M.Yes(Nat.is_le(Nat.mul(1n+a, 40n), _))
       e))))

def no_if(b: Bool, f: @+e:M.Yes(b) -> Empty) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, f({==}))
    case False{}:
      {==}

def share_four(+q: Rate.Request, +n: Nat, +want: H.Wanted(q), +pos: M.Yes(Nat.is_lt(0n, n)), +u: M.Yes(Nat.is_le(31n, F.units(M.split(q, Nat.sub(n, 1n)))))) -> Needs_four(q, n):
  match q n:
    case Rate.Request{Rate.Rate{0n, +p}, +c, +s} +n:
      Empty.absurd(Needs_four(Rate.Request{Rate.Rate{0n, p}, c, s}, n), M.clash(want))
    case Rate.Request{Rate.Rate{1n++a, +p}, +c, +s} 0n:
      Empty.absurd(Needs_four(F.ask(a, p, c, s), 0n), M.clash(pos))
    case Rate.Request{Rate.Rate{1n++a, +p}, +c, +s} 1n++k:
      no_if(H.ample(Rate.per_tick(Rate.Rate{1n+a, p}), 1n+k, 3n), +e =>
        M.clash(A.le_trans(31n, F.units(M.split(F.ask(a, p, c, s), Nat.sub(1n+k, 1n))), 30n, u, three_do(a, p, c, s, k, e))))

# ---- What is left of SharedSize's `last` ----
# A test for one design that the kernel can carry out: a luck and a number of ticks for `fails`.

type Trial is Data:
  Trial{luck: B.Luck, ticks: Nat}

def tried(+d: B.Design, t: Trial) -> Bool:
  match t:
    case Trial{+l, +k}:
      fails(d, l, k)

def try_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), t: Trial, +e: M.Yes(tried(d, t)), w: L.works(q, d, n)) -> Empty:
  match t:
    case Trial{+l, +k}:
      fails_four(q, d, n, four, l, k, e, w)

# `last` says that no design with a drawing of SharedSize.left_22 works. A test for each such design is
# all it still needs, for each share of at least 31 units.
def last_by(+q: Rate.Request, +d: B.Design, +n: Nat, +want: H.Wanted(q), +pos: M.Yes(Nat.is_lt(0n, n)),
    +u: M.Yes(Nat.is_le(31n, F.units(M.split(q, Nat.sub(n, 1n))))), +t: Trial, +e: M.Yes(tried(d, t)), w: L.works(q, d, n)) -> Empty:
  try_fails(q, d, n, share_four(q, n, want, pos, u), t, e, w)
