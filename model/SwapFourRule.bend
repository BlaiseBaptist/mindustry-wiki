import Base
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./SwapBegin.bend as Be
import ./SwapFeeds.bend as Fe
import ./SwapFour.bend as Fo
import ./SwapInit.bend as In
import ./SwapLaw.bend as La
import ./SwapRule.bend as Ru
import ./SwapStep.bend as St
import ./SwapSure.bend as Su
import ./SwapTurn.bend as Tu

# SwapFour for the official law, Rule.works: if the 6x4 meets it in every order in which it
# may be built, so does the 6x4 with its two inlets listed in the other order (four_inlets).

# ---- Any places, two feeds ----

def stay_go(+q: Rate.Request, +n: Nat, +x: Rate.Rate, +y: Rate.Rate, +g: B.Live, +h: B.Live, w: Su.Sure(q, n, [x, y], g, h), +ps: +List<B.Part>, +u: Fe.Two, +a: B.State, +qs: +List<B.Part>, +b: B.State, +k: M.Yes(Fe.apt(ps, u)), +j: M.Yes(Fe.apt(qs, u)),
  +ex: {Fe.one(ps, u, a) == g : B.Live}, +ey: {Fe.one(qs, u, b) == h : B.Live}) -> Su.Sure(q, n, [y, x], Fe.two(ps, u, a), Fe.two(qs, u, b)):
  Tu.stay_two(q, n, x, y, u, ps, a, qs, b, k, j, Su.stay(q, n, [x, y], g, h, Fe.one(ps, u, a), Fe.one(qs, u, b), Equal.sym(B.Live, Fe.one(ps, u, a), g, ex), Equal.sym(B.Live, Fe.one(qs, u, b), h, ey), w))

def stay_cross(+q: Rate.Request, +n: Nat, +x: Rate.Rate, +y: Rate.Rate, +ps: +List<B.Tile>, +u: Fe.Two, +nodes: +List<Nat>, +a: Nat, +b: Nat, +p: Bool, +ks: +List<Nat>, g: @+l:B.Luck -> M.Yes(Fe.apt(Fo.parts(Fo.ahead(ps, u, nodes, a, b), M.Nominal{}, l, p, ks), u)), h: @+l:B.Luck -> M.Yes(Fe.apt(Fo.parts(Fo.ahead(ps, u, nodes, a, b), M.Float{}, l, p, ks), u)),
  w: Ru.stays_on(q, n, [x, y], Fo.ahead(ps, u, nodes, a, b), p, ks)) -> Ru.stays_on(q, n, [y, x], Fo.across(ps, u, nodes, a, b), p, ks):
  +l => (
    +s = Fo.ahead(ps, u, nodes, a, b)
    Su.stay(q, n, [y, x], Fe.two(Fo.parts(s, M.Nominal{}, l, p, ks), u, Fo.state(s, M.Nominal{}, l, p, ks)), Fe.two(Fo.parts(s, M.Float{}, l, p, ks), u, Fo.state(s, M.Float{}, l, p, ks)), Be.going(Fo.across(ps, u, nodes, a, b), M.Nominal{}, l, p, ks), Be.going(Fo.across(ps, u, nodes, a, b), M.Float{}, l, p, ks),
      Fo.two_is(ps, u, nodes, a, b, M.Nominal{}, l, p, ks), Fo.two_is(ps, u, nodes, a, b, M.Float{}, l, p, ks),
      stay_go(q, n, x, y, Be.going(s, M.Nominal{}, l, p, ks), Be.going(s, M.Float{}, l, p, ks), w(l), Fo.parts(s, M.Nominal{}, l, p, ks), u, Fo.state(s, M.Nominal{}, l, p, ks), Fo.parts(s, M.Float{}, l, p, ks), Fo.state(s, M.Float{}, l, p, ks), g(l), h(l),
        Fo.one_is(ps, u, nodes, a, b, M.Nominal{}, l, p, ks), Fo.one_is(ps, u, nodes, a, b, M.Float{}, l, p, ks))))

# ---- The 6x4 ----

def stay_new(+q: Rate.Request, +n: Nat, +x: Rate.Rate, +y: Rate.Rate, +c: Rate.Rate, +s: Rate.Rate, +ks: +List<Nat>, w: Ru.stays_on(q, n, [x, y], Fo.site(c, s), B.placed(Fo.print(c, s)), Fo.old(ks))) ->
    Ru.stays_on(q, n, [y, x], B.site(Fo.flipped(Fo.print(c, s))), B.placed(Fo.flipped(Fo.print(c, s))), ks):
  +ko = Fo.old(ks)
  +gs = {[y, x] : +List<Rate.Rate>}
  %Equal.sym(B.Site, B.site(Fo.flipped(Fo.print(c, s))), In.e_Site(13n, Fo.first(c, s)), Fo.site_is(c, s)) : Ru.stays_on(q, n, gs, _, B.placed(Fo.flipped(Fo.print(c, s))), ks)
  %Fo.placed_is(c, s) : Ru.stays_on(q, n, gs, In.e_Site(13n, Fo.first(c, s)), _, ks)
  Ru.stay_site(13n, q, n, gs, Fo.first(c, s), B.placed(Fo.print(c, s)), ks, Fo.fine_two(c, s), Ru.stay_site(11n, q, n, gs, Fo.crossed(Fo.site(c, s)), B.placed(Fo.print(c, s)), St.eL_Nat(13n, ks), Fo.fine_one(c, s),
    (%Fo.across_is(c, s) : Ru.stays_on(q, n, gs, _, B.placed(Fo.print(c, s)), ko)
     stay_cross(q, n, x, y, Fo.lots(c, s), Fo.pair(c, s), Fo.wired(Fo.site(c, s)), 11n, 12n, B.placed(Fo.print(c, s)), ko, +l => Fo.apt_is(c, s, M.Nominal{}, l, B.placed(Fo.print(c, s)), ko), +l => Fo.apt_is(c, s, M.Float{}, l, B.placed(Fo.print(c, s)), ko),
      (%Equal.sym(B.Site, Fo.ahead(Fo.lots(c, s), Fo.pair(c, s), Fo.wired(Fo.site(c, s)), 11n, 12n), Fo.site(c, s), Fo.ahead_is(c, s)) : Ru.stays_on(q, n, [x, y], _, B.placed(Fo.print(c, s)), ko); w)))))

# ---- Rates the outside may offer ----

# Entry one or two of rs, or the print's own rate d where rs is too short.
def head_or(rs: +List<Rate.Rate>, d: Rate.Rate) -> Rate.Rate:
  match rs:
    case Nil{}:
      d
    case Con{r, more}:
      r

def next_or(rs: +List<Rate.Rate>, d: Rate.Rate) -> Rate.Rate:
  match rs:
    case Nil{}:
      d
    case Con{r, more}:
      head_or(more, d)

def new_at(rs: +List<Rate.Rate>, +c: Rate.Rate, +s: Rate.Rate) -> {L.supplied(Fo.flipped(Fo.print(c, s)), rs) == Fo.flipped(Fo.print(next_or(rs, c), head_or(rs, s))) : B.Design}:
  match rs:
    case Nil{}:
      {==}
    case Con{r, Nil{}}:
      {==}
    case Con{r, Con{r2, more}}:
      {==}

def old_at(rs: +List<Rate.Rate>, +c: Rate.Rate, +s: Rate.Rate) -> {L.supplied(Fo.print(c, s), Fo.other(rs, c)) == Fo.print(next_or(rs, c), head_or(rs, s)) : B.Design}:
  match rs:
    case Nil{}:
      {==}
    case Con{r, Nil{}}:
      {==}
    case Con{r, Con{r2, more}}:
      {==}

def asked_old(+c: Rate.Rate, +s: Rate.Rate) -> {S.asked(Fo.print(c, s)) == [Rate.per_tick(c), Rate.per_tick(s)] : +List<Rate.Rate>}:
  {==}

def asked_new(+c: Rate.Rate, +s: Rate.Rate) -> {S.asked(Fo.flipped(Fo.print(c, s))) == [Rate.per_tick(s), Rate.per_tick(c)] : +List<Rate.Rate>}:
  {==}

def and_back(+a: Bool, +b: Bool, h: M.Yes(b && (a && True{}))) -> M.Yes(a && (b && True{})):
  +k = {h : M.Yes(b && (a && True{}))}
  M.joined(a, b && True{}, M.left(a, True{}, M.right(b, a && True{}, k)), M.joined(b, True{}, M.left(b, a && True{}, k), {==}))

# r is slow, or g is at least 11 a second.
def suit(+r: Rate.Rate, +g: Rate.Rate) -> Bool:
  Bool.not(B.fast(r)) || Rate.is_le(S.eleven(), g)

def suits_new(+c: Rate.Rate, +s: Rate.Rate, +e: Rate.Rate, +g: Rate.Rate, h: M.Yes(S.suits(L.inlets(Fo.flipped(Fo.print(c, s))), L.inlets(Fo.flipped(Fo.print(e, g)))))) -> M.Yes(S.suits(L.inlets(Fo.print(c, s)), L.inlets(Fo.print(e, g)))):
  and_back(suit(c, e), suit(s, g), h)

def suits_back(+rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, +c: Rate.Rate, +s: Rate.Rate, h: M.Yes(S.suits(L.inlets(L.supplied(Fo.flipped(Fo.print(c, s)), rs)), L.inlets(L.supplied(Fo.flipped(Fo.print(c, s)), gs))))) ->
    M.Yes(S.suits(L.inlets(L.supplied(Fo.print(c, s), Fo.other(rs, c))), L.inlets(L.supplied(Fo.print(c, s), Fo.other(gs, c))))):
  +d = Fo.print(c, s)
  +x = Fo.print(next_or(rs, c), head_or(rs, s))
  +y = Fo.print(next_or(gs, c), head_or(gs, s))
  %Equal.sym(B.Design, L.supplied(d, Fo.other(rs, c)), x, old_at(rs, c, s)) : M.Yes(S.suits(L.inlets(_), L.inlets(L.supplied(d, Fo.other(gs, c)))))
  %Equal.sym(B.Design, L.supplied(d, Fo.other(gs, c)), y, old_at(gs, c, s)) : M.Yes(S.suits(L.inlets(x), L.inlets(_)))
  suits_new(next_or(rs, c), head_or(rs, s), next_or(gs, c), head_or(gs, s),
    (%new_at(rs, c, s) : M.Yes(S.suits(L.inlets(_), L.inlets(Fo.flipped(y))))
     (%new_at(gs, c, s) : M.Yes(S.suits(L.inlets(L.supplied(Fo.flipped(d), rs)), L.inlets(_))); h)))

def keep_back(+q: Rate.Request, +n: Nat, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, +c: Rate.Rate, +s: Rate.Rate, +ks: +List<Nat>,
  w: Ru.stays_on(q, n, S.asked(L.supplied(Fo.print(c, s), Fo.other(gs, c))), B.site(L.supplied(Fo.print(c, s), Fo.other(rs, c))), B.placed(L.supplied(Fo.print(c, s), Fo.other(rs, c))), Fo.old(ks))) ->
    Ru.stays_on(q, n, S.asked(L.supplied(Fo.flipped(Fo.print(c, s)), gs)), B.site(L.supplied(Fo.flipped(Fo.print(c, s)), rs)), B.placed(L.supplied(Fo.flipped(Fo.print(c, s)), rs)), ks):
  +d = Fo.print(c, s)
  +a = next_or(rs, c)
  +b = head_or(rs, s)
  +e = next_or(gs, c)
  +g = head_or(gs, s)
  %Equal.sym(B.Design, L.supplied(Fo.flipped(d), gs), Fo.flipped(Fo.print(e, g)), new_at(gs, c, s)) : Ru.stays_on(q, n, S.asked(_), B.site(L.supplied(Fo.flipped(d), rs)), B.placed(L.supplied(Fo.flipped(d), rs)), ks)
  %Equal.sym(B.Design, L.supplied(Fo.flipped(d), rs), Fo.flipped(Fo.print(a, b)), new_at(rs, c, s)) : Ru.stays_on(q, n, S.asked(Fo.flipped(Fo.print(e, g))), B.site(_), B.placed(_), ks)
  %Equal.sym(+List<Rate.Rate>, S.asked(Fo.flipped(Fo.print(e, g))), [Rate.per_tick(g), Rate.per_tick(e)], asked_new(e, g)) : Ru.stays_on(q, n, _, B.site(Fo.flipped(Fo.print(a, b))), B.placed(Fo.flipped(Fo.print(a, b))), ks)
  stay_new(q, n, Rate.per_tick(e), Rate.per_tick(g), a, b, ks,
    (%asked_old(e, g) : Ru.stays_on(q, n, _, B.site(Fo.print(a, b)), B.placed(Fo.print(a, b)), Fo.old(ks))
     (%old_at(gs, c, s) : Ru.stays_on(q, n, S.asked(_), B.site(Fo.print(a, b)), B.placed(Fo.print(a, b)), Fo.old(ks))
      (%old_at(rs, c, s) : Ru.stays_on(q, n, S.asked(L.supplied(d, Fo.other(gs, c))), B.site(_), B.placed(_), Fo.old(ks)); w))))

def flip_in(+q: Rate.Request, +c: Rate.Rate, +s: Rate.Rate, +n: Nat, +ks: +List<Nat>, w: Rule.works_in(L.Built{Fo.old(ks)}, q, Fo.print(c, s), n)) -> Rule.works_in(L.Built{ks}, q, Fo.flipped(Fo.print(c, s)), n):
  (+leg, k) = w
  +i = M.split(q, Nat.sub(n, 1n))
  +cc = {Fo.coal_carried(c, s, i, leg) : M.Yes(Rate.is_le(c, Fo.cap()))}
  ((%Equal.sym(Bool, L.legal(Fo.flipped(Fo.print(c, s)), i), L.legal(Fo.print(c, s), i), Fo.legal_is(c, s, i)) : M.Yes(_); leg),
    +rs => +gs => o => p => t => keep_back(q, n, rs, gs, c, s, ks, k(Fo.other(rs, c), Fo.other(gs, c), Fo.offers_back(rs, c, s, i, cc, o), Fo.offers_back(gs, c, s, i, cc, p), suits_back(rs, gs, c, s, t))))

# The 6x4 with its inlets in the other order, at the rates c and s.
law four_inlets:
  for +q: Rate.Request
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +n: Nat
  for b: Ru.Ever(q, Fo.print(c, s), n)
  Ru.Ever(q, Fo.flipped(Fo.print(c, s)), n)

def four_inlets(q, c, s, n, b):
  Ru.by_lists(q, Fo.flipped(Fo.print(c, s)), n, +ks => +h => flip_in(q, c, s, n, ks, Ru.listed(q, Fo.print(c, s), n, b, Fo.old(ks), Fo.shuffled_back(c, s, ks, h))))
