import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BuiltBig.bend as Bb
import ./FourPrint.bend as Pr
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Swap.bend as Sw
import ./SwapBegin.bend as Be
import ./SwapFeeds.bend as Fe
import ./SwapInit.bend as In
import ./SwapLaw.bend as La
import ./SwapOuter.bend as Ou
import ./SwapSite.bend as Si
import ./SwapParts.bend as Pa
import ./SwapStep.bend as St
import ./Table.bend as Tb

# The 6x4 with its two inlets listed in the other order works in every order in
# which it may be built, at every rate, if the 6x4 does (four_inlets). Each of its
# inlets feeds a phase conveyor outside, at any rate, so the two feeds commute
# (SwapFeeds), and the blocks outside the inlets get each other's numbers.
#
# Inlets are not exchanged in every print here. Two feeds that wake sleeping belts put
# them into the update order one after the other, so there the order of the inlets shows
# in the machine: tests/model/rename_ports.bend has a print of 4x2 where it does after 122
# ticks. No print is known that works with one order of its inlets and not with another.

# The 6x4 with a coal inlet of rate c and a sand inlet of rate s.
def print(+c: Rate.Rate, +s: Rate.Rate) -> B.Design:
  Tb.made(Pr.four(), c, s)

def flipped(d: B.Design) -> B.Design:
  match d:
    case B.Design{layout, ins, outs, grid}:
      B.Design{layout, Sw.at(0n, P.Inlet, ins), outs, grid}

def site(+c: Rate.Rate, +s: Rate.Rate) -> B.Site:
  B.site(print(c, s))

# Its site with the feeds in the other order, the numbers as before.
def crossed(s: B.Site) -> B.Site:
  match s:
    case B.Site{places, feeds, nodes, own}:
      B.Site{places, Sw.at(0n, B.Feed, feeds), nodes, Sw.at(0n, Nat, own)}

def first(+c: Rate.Rate, +s: Rate.Rate) -> B.Site:
  In.e_Site(11n, crossed(site(c, s)))

def site_is(+c: Rate.Rate, +s: Rate.Rate) -> {B.site(flipped(print(c, s))) == In.e_Site(13n, first(c, s)) : B.Site}:
  {==}

def fine_one(+c: Rate.Rate, +s: Rate.Rate) -> M.Yes(Be.fine(11n, B.places_of(crossed(site(c, s))))):
  {==}

def fine_two(+c: Rate.Rate, +s: Rate.Rate) -> M.Yes(Be.fine(13n, B.places_of(first(c, s)))):
  {==}

# ---- The two feeds ----

def pair(+c: Rate.Rate, +s: Rate.Rate) -> Fe.Two:
  Fe.Two{11n, Game.North{}, 13n, Rate.per_tick(c), 12n, Game.North{}, 14n, Rate.per_tick(s), True{}}

def parts_of(x: B.Live) -> +List<B.Part>:
  match x:
    case B.Live{B.Plant{parts, feeds}, s}:
      parts

def state_of(x: B.Live) -> B.State:
  match x:
    case B.Live{m, s}:
      s

def parts(+c: Rate.Rate, +s: Rate.Rate, +t: M.Timing, +l: B.Luck, +p: Bool, +ks: +List<Nat>) -> +List<B.Part>:
  parts_of(Be.going(site(c, s), t, l, p, ks))

def state(+c: Rate.Rate, +s: Rate.Rate, +t: M.Timing, +l: B.Luck, +p: Bool, +ks: +List<Nat>) -> B.State:
  state_of(Be.going(site(c, s), t, l, p, ks))

def one_is(+c: Rate.Rate, +s: Rate.Rate, +t: M.Timing, l: B.Luck, +p: Bool, +ks: +List<Nat>) -> {Fe.one(parts(c, s, t, l, p, ks), pair(c, s), state(c, s, t, l, p, ks)) == Be.going(site(c, s), t, l, p, ks) : B.Live}:
  match l:
    case B.Luck{orders, used}:
      {==}

def two_is(+c: Rate.Rate, +s: Rate.Rate, +t: M.Timing, l: B.Luck, +p: Bool, +ks: +List<Nat>) -> {Fe.two(parts(c, s, t, l, p, ks), pair(c, s), state(c, s, t, l, p, ks)) == Be.going(crossed(site(c, s)), t, l, p, ks) : B.Live}:
  match l:
    case B.Luck{orders, used}:
      {==}

def apt_is(+c: Rate.Rate, +s: Rate.Rate, +t: M.Timing, l: B.Luck, +p: Bool, +ks: +List<Nat>) -> M.Yes(Fe.apt(parts(c, s, t, l, p, ks), pair(c, s))):
  match l:
    case B.Luck{orders, used}:
      {==}

def ran_two(+q: Rate.Request, +n: Nat, +x: B.Live, +y: B.Live, w: L.serves(x, q, n) & L.busy(y, q, n), +ps: +List<B.Part>, +u: Fe.Two, +a: B.State, +qs: +List<B.Part>, +b: B.State, +h: M.Yes(Fe.apt(ps, u)), +g: M.Yes(Fe.apt(qs, u)),
  +ex: {Fe.one(ps, u, a) == x : B.Live}, +ey: {Fe.one(qs, u, b) == y : B.Live}) -> L.serves(Fe.two(ps, u, a), q, n) & L.busy(Fe.two(qs, u, b), q, n):
  (v, z) = w
  (Fe.serves_same(ps, u, a, q, n, h, (%Equal.sym(B.Live, Fe.one(ps, u, a), x, ex) : L.serves(_, q, n); v)), Fe.busy_same(qs, u, b, q, n, g, (%Equal.sym(B.Live, Fe.one(qs, u, b), y, ey) : L.busy(_, q, n); z)))

def ran_cross(+q: Rate.Request, +n: Nat, +c: Rate.Rate, +s: Rate.Rate, +p: Bool, +ks: +List<Nat>, w: Ou.runs_on(q, n, site(c, s), p, ks)) -> Ou.runs_on(q, n, crossed(site(c, s)), p, ks):
  +l => La.ran(q, n, Fe.two(parts(c, s, M.Nominal{}, l, p, ks), pair(c, s), state(c, s, M.Nominal{}, l, p, ks)), Fe.two(parts(c, s, M.Float{}, l, p, ks), pair(c, s), state(c, s, M.Float{}, l, p, ks)), Be.going(crossed(site(c, s)), M.Nominal{}, l, p, ks), Be.going(crossed(site(c, s)), M.Float{}, l, p, ks), two_is(c, s, M.Nominal{}, l, p, ks), two_is(c, s, M.Float{}, l, p, ks),
    ran_two(q, n, Be.going(site(c, s), M.Nominal{}, l, p, ks), Be.going(site(c, s), M.Float{}, l, p, ks), w(l), parts(c, s, M.Nominal{}, l, p, ks), pair(c, s), state(c, s, M.Nominal{}, l, p, ks), parts(c, s, M.Float{}, l, p, ks), state(c, s, M.Float{}, l, p, ks), apt_is(c, s, M.Nominal{}, l, p, ks), apt_is(c, s, M.Float{}, l, p, ks),
      one_is(c, s, M.Nominal{}, l, p, ks), one_is(c, s, M.Float{}, l, p, ks)))

def ran_new(+q: Rate.Request, +n: Nat, +c: Rate.Rate, +s: Rate.Rate, +ks: +List<Nat>, w: Ou.runs_on(q, n, site(c, s), B.placed(print(c, s)), St.eL_Nat(11n, St.eL_Nat(13n, ks)))) ->
    Ou.runs_on(q, n, B.site(flipped(print(c, s))), B.placed(flipped(print(c, s))), ks):
  Ou.ran_site(13n, q, n, first(c, s), B.placed(print(c, s)), ks, fine_two(c, s), Ou.ran_site(11n, q, n, crossed(site(c, s)), B.placed(print(c, s)), St.eL_Nat(13n, ks), fine_one(c, s), ran_cross(q, n, c, s, B.placed(print(c, s)), St.eL_Nat(11n, St.eL_Nat(13n, ks)), w)))

def kept_two(+q: Rate.Request, +n: Nat, +x: B.Live, +y: B.Live, w: L.delivers(x, q, n) & L.busy(y, q, n), +ps: +List<B.Part>, +u: Fe.Two, +a: B.State, +qs: +List<B.Part>, +b: B.State, +h: M.Yes(Fe.apt(ps, u)), +g: M.Yes(Fe.apt(qs, u)),
  +ex: {Fe.one(ps, u, a) == x : B.Live}, +ey: {Fe.one(qs, u, b) == y : B.Live}) -> L.delivers(Fe.two(ps, u, a), q, n) & L.busy(Fe.two(qs, u, b), q, n):
  (v, z) = w
  (Fe.silicon_ever(ps, u, a, q, n, h, (%Equal.sym(B.Live, Fe.one(ps, u, a), x, ex) : L.delivers(_, q, n); v)), Fe.busy_same(qs, u, b, q, n, g, (%Equal.sym(B.Live, Fe.one(qs, u, b), y, ey) : L.busy(_, q, n); z)))

def kept_cross(+q: Rate.Request, +n: Nat, +c: Rate.Rate, +s: Rate.Rate, +p: Bool, +ks: +List<Nat>, w: Ou.keeps_on(q, n, site(c, s), p, ks)) -> Ou.keeps_on(q, n, crossed(site(c, s)), p, ks):
  +l => La.kept(q, n, Fe.two(parts(c, s, M.Nominal{}, l, p, ks), pair(c, s), state(c, s, M.Nominal{}, l, p, ks)), Fe.two(parts(c, s, M.Float{}, l, p, ks), pair(c, s), state(c, s, M.Float{}, l, p, ks)), Be.going(crossed(site(c, s)), M.Nominal{}, l, p, ks), Be.going(crossed(site(c, s)), M.Float{}, l, p, ks), two_is(c, s, M.Nominal{}, l, p, ks), two_is(c, s, M.Float{}, l, p, ks),
    kept_two(q, n, Be.going(site(c, s), M.Nominal{}, l, p, ks), Be.going(site(c, s), M.Float{}, l, p, ks), w(l), parts(c, s, M.Nominal{}, l, p, ks), pair(c, s), state(c, s, M.Nominal{}, l, p, ks), parts(c, s, M.Float{}, l, p, ks), state(c, s, M.Float{}, l, p, ks), apt_is(c, s, M.Nominal{}, l, p, ks), apt_is(c, s, M.Float{}, l, p, ks),
      one_is(c, s, M.Nominal{}, l, p, ks), one_is(c, s, M.Float{}, l, p, ks)))

def kept_new(+q: Rate.Request, +n: Nat, +c: Rate.Rate, +s: Rate.Rate, +ks: +List<Nat>, w: Ou.keeps_on(q, n, site(c, s), B.placed(print(c, s)), St.eL_Nat(11n, St.eL_Nat(13n, ks)))) ->
    Ou.keeps_on(q, n, B.site(flipped(print(c, s))), B.placed(flipped(print(c, s))), ks):
  Ou.kept_site(13n, q, n, first(c, s), B.placed(print(c, s)), ks, fine_two(c, s), Ou.kept_site(11n, q, n, crossed(site(c, s)), B.placed(print(c, s)), St.eL_Nat(13n, ks), fine_one(c, s), kept_cross(q, n, c, s, B.placed(print(c, s)), St.eL_Nat(11n, St.eL_Nat(13n, ks)), w)))

# ---- The law's parts ----

def old(+ks: +List<Nat>) -> +List<Nat>:
  St.eL_Nat(11n, St.eL_Nat(13n, ks))

def shuffled_back(+c: Rate.Rate, +s: Rate.Rate, +ks: +List<Nat>, +h: M.Yes(L.shuffled(ks, La.filed(flipped(print(c, s)))))) -> M.Yes(L.shuffled(old(ks), La.filed(print(c, s)))):
  In.shuffled_at(11n, B.places_of(crossed(site(c, s))), St.eL_Nat(13n, ks), Ou.fine_fits(11n, B.places_of(crossed(site(c, s))), fine_one(c, s)),
    In.shuffled_at(13n, B.places_of(first(c, s)), ks, Ou.fine_fits(13n, B.places_of(first(c, s)), fine_two(c, s)), h))

def cap() -> Rate.Rate:
  B.carries(B.Phase{})

# The port rules but for what a phase conveyor carries.
def rest(+ins: +List<P.Inlet>, +cb: Rate.Rate, +sb: Rate.Rate) -> Bool:
  Rate.is_le(P.total(ins, M.Coal{}), cb) && (Rate.is_le(P.total(ins, M.Sand{}), sb) && (B.minimal(B.inlets_of(ins, M.Coal{}), cb) && (B.minimal(B.inlets_of(ins, M.Sand{}), sb) && True{})))

def rule(+c: Rate.Rate, +s: Rate.Rate, q: Rate.Request) -> Bool:
  match q:
    case Rate.Request{wanted, +cb, +sb}:
      rest(L.inlets(print(c, s)), cb, sb)

def two_and(a: Bool, b: Bool, +r: Bool) -> {((b && (a && True{})) && r) == ((a && (b && True{})) && r) : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def ports_old(+c: Rate.Rate, +s: Rate.Rate, q: Rate.Request) -> {B.ports_ok(print(c, s), q) == ((Rate.is_le(c, cap()) && (Rate.is_le(s, cap()) && True{})) && rule(c, s, q)) : Bool}:
  match q:
    case Rate.Request{wanted, cb, sb}:
      {==}

def ports_new(+c: Rate.Rate, +s: Rate.Rate, q: Rate.Request) -> {B.ports_ok(flipped(print(c, s)), q) == ((Rate.is_le(s, cap()) && (Rate.is_le(c, cap()) && True{})) && rule(c, s, q)) : Bool}:
  match q:
    case Rate.Request{wanted, cb, sb}:
      {==}

def ports_same(+c: Rate.Rate, +s: Rate.Rate, +q: Rate.Request) -> {B.ports_ok(flipped(print(c, s)), q) == B.ports_ok(print(c, s), q) : Bool}:
  +a = Rate.is_le(c, cap())
  +b = Rate.is_le(s, cap())
  +r = rule(c, s, q)
  Equal.trans(Bool, B.ports_ok(flipped(print(c, s)), q), (b && (a && True{})) && r, B.ports_ok(print(c, s), q), ports_new(c, s, q),
    Equal.trans(Bool, (b && (a && True{})) && r, (a && (b && True{})) && r, B.ports_ok(print(c, s), q), two_and(a, b, r), Equal.sym(Bool, B.ports_ok(print(c, s), q), (a && (b && True{})) && r, ports_old(c, s, q))))

def used(+ins: +List<P.Inlet>, +q: Rate.Request) -> Bool:
  L.enough(ins, M.Coal{}, L.use(q, M.Coal{})) && L.enough(ins, M.Sand{}, L.use(q, M.Sand{}))

def legal_is(+c: Rate.Rate, +s: Rate.Rate, +q: Rate.Request) -> {L.legal(flipped(print(c, s)), q) == L.legal(print(c, s), q) : Bool}:
  %Equal.sym(Bool, B.ports_ok(flipped(print(c, s)), q), B.ports_ok(print(c, s), q), ports_same(c, s, q)) : {((B.placed(flipped(print(c, s))) && _) && used(L.inlets(flipped(print(c, s))), q)) == L.legal(print(c, s), q) : Bool}
  {==}

# The coal inlet's own rate is one its block carries.
def coal_carried(+c: Rate.Rate, +s: Rate.Rate, +q: Rate.Request, h: M.Yes(L.legal(print(c, s), q))) -> M.Yes(Rate.is_le(c, cap())):
  +a = Rate.is_le(c, cap())
  +b = Rate.is_le(s, cap())
  M.left(a, b && True{}, M.left(a && (b && True{}), rule(c, s, q), (%ports_old(c, s, q) : M.Yes(_);
    M.right(B.placed(print(c, s)), B.ports_ok(print(c, s), q), M.left(B.legal(print(c, s), q), used(L.inlets(print(c, s)), q), h)))))

# ---- Rates the outside may offer ----

# The rates in the other order.
def other(rs: +List<Rate.Rate>, +c: Rate.Rate) -> +List<Rate.Rate>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{r, Nil{}}:
      [c, r]
    case Con{r, Con{r2, more}}:
      [r2, r]

def yes_or(a: Bool, +b: Bool, h: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(h))

def rate_self(r: Rate.Rate) -> M.Yes(Rate.is_le(r, r)):
  match r:
    case Rate.Rate{+n, +p}:
      A.le_refl(Nat.mul(n, 1n+p))

# One inlet's own condition.
def fits_in(+old: Rate.Rate, +r: Rate.Rate, +u: Rate.Rate) -> Bool:
  Rate.is_le(old, r) || Rate.is_le(u, Rate.add(r, Rate.Rate{0n, 0n}))

def offers_back(rs: +List<Rate.Rate>, +c: Rate.Rate, +s: Rate.Rate, +q: Rate.Request, +k: M.Yes(Rate.is_le(c, cap())), +h: M.Yes(L.offers(flipped(print(c, s)), rs, q))) -> M.Yes(L.offers(print(c, s), other(rs, c), q)):
  match rs:
    case Nil{}:
      {==}
    case Con{+r, Nil{}}:
      +o = Rate.is_le(r, cap()) && (fits_in(s, r, L.use(q, M.Sand{})) && True{})
      M.joined(Rate.is_le(c, cap()), fits_in(c, c, L.use(q, M.Coal{})) && o, k, M.joined(fits_in(c, c, L.use(q, M.Coal{})), o, yes_or(Rate.is_le(c, c), Rate.is_le(L.use(q, M.Coal{}), Rate.add(c, Rate.Rate{0n, 0n})), rate_self(c)), h))
    case Con{+r, Con{+r2, more}}:
      +a = Rate.is_le(r, cap())
      +b = fits_in(s, r, L.use(q, M.Sand{}))
      +e = Rate.is_le(r2, cap())
      +g = fits_in(c, r2, L.use(q, M.Coal{}))
      +h2 = {M.right(a, b && (e && (g && True{})), h) : M.Yes(b && (e && (g && True{})))}
      +h3 = {M.right(b, e && (g && True{}), h2) : M.Yes(e && (g && True{}))}
      M.joined(e, g && (a && (b && True{})), M.left(e, g && True{}, h3), M.joined(g, a && (b && True{}), M.left(g, True{}, M.right(e, g && True{}, h3)),
        M.joined(a, b && True{}, M.left(a, b && (e && (g && True{})), h), M.joined(b, True{}, M.left(b, e && (g && True{}), h2), {==}))))

def keep_back(rs: +List<Rate.Rate>, +c: Rate.Rate, +s: Rate.Rate, +q: Rate.Request, +n: Nat, +ks: +List<Nat>,
  w: Ou.keeps_on(q, n, B.site(L.supplied(print(c, s), other(rs, c))), B.placed(L.supplied(print(c, s), other(rs, c))), old(ks))) ->
    Ou.keeps_on(q, n, B.site(L.supplied(flipped(print(c, s)), rs)), B.placed(L.supplied(flipped(print(c, s)), rs)), ks):
  match rs:
    case Nil{}:
      kept_new(q, n, c, s, ks, w)
    case Con{+r, Nil{}}:
      kept_new(q, n, c, r, ks, w)
    case Con{+r, Con{+r2, more}}:
      kept_new(q, n, r2, r, ks, w)

def flip_in(+q: Rate.Request, +c: Rate.Rate, +s: Rate.Rate, +n: Nat, +ks: +List<Nat>, w: L.works_in(L.Built{old(ks)}, q, print(c, s), n)) -> L.works_in(L.Built{ks}, q, flipped(print(c, s)), n):
  (+leg, more) = w
  (r, k) = more
  +i = M.split(q, Nat.sub(n, 1n))
  ((%Equal.sym(Bool, L.legal(flipped(print(c, s)), i), L.legal(print(c, s), i), legal_is(c, s, i)) : M.Yes(_); leg), (
    ran_new(q, n, c, s, ks, r),
    +rs => o => keep_back(rs, c, s, q, n, ks, k(other(rs, c), offers_back(rs, c, s, i, coal_carried(c, s, i, leg), o)))))

# The 6x4 with its inlets in the other order, at the rates c and s.
law four_inlets:
  for +q: Rate.Request
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +n: Nat
  for b: L.works_built(q, print(c, s), n)
  L.works_built(q, flipped(print(c, s)), n)

def four_inlets(q, c, s, n, b):
  La.by_lists(q, flipped(print(c, s)), n, +ks => +h => flip_in(q, c, s, n, ks, La.listed(q, print(c, s), n, b, old(ks), shuffled_back(c, s, ks, h))))
