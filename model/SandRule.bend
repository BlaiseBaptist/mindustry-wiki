import Base
import ./AnyRuns.bend as Runs
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BuiltUp.bend as Bd
import ./CoalSure.bend as Cs
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./SandSure.bend as Ss
import ./Supply.bend as Supply
import ./SwapLaw.bend as La
import ./SwapRule.bend as Ru
import ./Table.bend as Tb
import ./Yield.bend as Y

# From "keeps up in every building order" (CoalSure, SandSure) to the official law in every
# building order (Rule.works_in), for a print with one inlet of coal and one of sand: with the
# coal inlet listed first (coal_rule) and with the sand inlet first (sand_rule).

# ---- A print with two inlets ----

# Coal comes in at (x, y) from f, sand at (u, v) from g.
type Two is Data:
  Two{area: Nat, cost: Nat, w: Nat, h: Nat, tiles: +List<B.Tile>, x: Nat, y: Nat, f: Game.Rot, u: Nat, v: Nat, g: Game.Rot, outs: +List<P.Outlet>, grid: +List<Game.Link>}

def print(t: Two) -> Tb.Print:
  match t:
    case Two{area, cost, w, h, tiles, x, y, f, u, v, g, outs, grid}:
      Tb.Print{area, cost, B.Design{B.Layout{w, h, tiles}, [P.Inlet{x, y, f, M.Coal{}, R.Rate{0n, 0n}}, P.Inlet{u, v, g, M.Sand{}, R.Rate{0n, 0n}}], outs, grid}}

# The same print with its sand inlet listed first.
def back(t: Two) -> Tb.Print:
  match t:
    case Two{area, cost, w, h, tiles, x, y, f, u, v, g, outs, grid}:
      Tb.Print{area, cost, B.Design{B.Layout{w, h, tiles}, [P.Inlet{u, v, g, M.Sand{}, R.Rate{0n, 0n}}, P.Inlet{x, y, f, M.Coal{}, R.Rate{0n, 0n}}], outs, grid}}

def turn(ins: +List<P.Inlet>) -> +List<P.Inlet>:
  match ins:
    case Con{a, Con{b, r}}:
      b <> (a <> r)
    case r:
      r

def flip(d: B.Design) -> B.Design:
  match d:
    case B.Design{layout, ins, outs, grid}:
      B.Design{layout, turn(ins), outs, grid}

def flip_is(t: Two, +c: R.Rate, +s: R.Rate) -> {flip(Tb.made(print(t), c, s)) == Tb.made(back(t), s, c) : B.Design}:
  match t:
    case Two{+area, +cost, +w, +h, +tiles, +x, +y, +f, +u, +v, +g, +outs, +grid}:
      {==}

def ins_is(t: Two) -> {L.inlets(Tb.base_of(print(t))) == K.two_in(L.inlets(Tb.base_of(print(t)))) : +List<P.Inlet>}:
  match t:
    case Two{+area, +cost, +w, +h, +tiles, +x, +y, +f, +u, +v, +g, +outs, +grid}:
      {==}

# ---- Rates the outside may offer ----

# The rates in the other order. c: the coal inlet's own rate.
def other(rs: +List<R.Rate>, +c: R.Rate) -> +List<R.Rate>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{r, Nil{}}:
      [c, r]
    case Con{r, Con{r2, more}}:
      [r2, r]

def mirror(t: Two, rs: +List<R.Rate>, +c: R.Rate, +s: R.Rate) -> {flip(L.supplied(Tb.made(print(t), c, s), other(rs, c))) == L.supplied(flip(Tb.made(print(t), c, s)), rs) : B.Design}:
  match t rs:
    case Two{+area, +cost, +w, +h, +tiles, +x, +y, +f, +u, +v, +g, +outs, +grid} Nil{}:
      {==}
    case Two{+area, +cost, +w, +h, +tiles, +x, +y, +f, +u, +v, +g, +outs, +grid} Con{r, Nil{}}:
      {==}
    case Two{+area, +cost, +w, +h, +tiles, +x, +y, +f, +u, +v, +g, +outs, +grid} Con{r, Con{r2, more}}:
      {==}

# The coal inlet's block carries c.
def carries(t: Two, +c: R.Rate) -> Bool:
  match t:
    case Two{area, cost, w, h, +tiles, +x, +y, f, u, v, g, outs, grid}:
      L.takes(B.find(tiles, 0n, x, y), c)

def yes_or(a: Bool, +b: Bool, h: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(h))

def rate_self(r: R.Rate) -> M.Yes(R.is_le(r, r)):
  match r:
    case R.Rate{+n, +p}:
      A.le_refl(Nat.mul(n, 1n+p))

# One inlet's own condition.
def fits_in(+old: R.Rate, +r: R.Rate, +u: R.Rate) -> Bool:
  R.is_le(old, r) || R.is_le(u, R.add(r, R.Rate{0n, 0n}))

def offers_back(t: Two, rs: +List<R.Rate>, +c: R.Rate, +s: R.Rate, +q: R.Request, +k: M.Yes(carries(t, c)), +h: M.Yes(L.offers(flip(Tb.made(print(t), c, s)), rs, q))) -> M.Yes(L.offers(Tb.made(print(t), c, s), other(rs, c), q)):
  match t rs:
    case Two{+area, +cost, +w, +h2, +tiles, +x, +y, +f, +u, +v, +g, +outs, +grid} Nil{}:
      {==}
    case Two{+area, +cost, +w, +h2, +tiles, +x, +y, +f, +u, +v, +g, +outs, +grid} Con{+r, Nil{}}:
      +o = L.takes(B.find(tiles, 0n, u, v), r) && (fits_in(s, r, L.use(q, M.Sand{})) && True{})
      M.joined(L.takes(B.find(tiles, 0n, x, y), c), fits_in(c, c, L.use(q, M.Coal{})) && o, k, M.joined(fits_in(c, c, L.use(q, M.Coal{})), o, yes_or(R.is_le(c, c), R.is_le(L.use(q, M.Coal{}), R.add(c, R.Rate{0n, 0n})), rate_self(c)), h))
    case Two{+area, +cost, +w, +h2, +tiles, +x, +y, +f, +u, +v, +g, +outs, +grid} Con{+r, Con{+r2, more}}:
      +a = L.takes(B.find(tiles, 0n, u, v), r)
      +b = fits_in(s, r, L.use(q, M.Sand{}))
      +e = L.takes(B.find(tiles, 0n, x, y), r2)
      +i = fits_in(c, r2, L.use(q, M.Coal{}))
      +h3 = {M.right(a, b && (e && (i && True{})), h) : M.Yes(b && (e && (i && True{})))}
      +h4 = {M.right(b, e && (i && True{}), h3) : M.Yes(e && (i && True{}))}
      M.joined(e, i && (a && (b && True{})), M.left(e, i && True{}, h4), M.joined(i, a && (b && True{}), M.left(i, True{}, M.right(e, i && True{}, h4)),
        M.joined(a, b && True{}, M.left(a, b && (e && (i && True{})), h), M.joined(b, True{}, M.left(b, e && (i && True{}), h3), {==}))))

# What rs brings to the print with its sand inlet first: c of coal and s of sand.
def Offered(+t: Two, +r: R.Rate, +rs: +List<R.Rate>) -> Type:
  &c:R.Rate -> &s:R.Rate ->
    ({L.supplied(flip(Tb.made(print(t), r, R.scale(2n, r))), rs) == Tb.made(back(t), s, c) : B.Design} & Ss.Enough(Tb.base_of(back(t)), r, c, s))

def enough_back(t: Two, +r: R.Rate, +c: R.Rate, +s: R.Rate, h: K.Enough(Tb.base_of(print(t)), r, c, s)) -> Ss.Enough(Tb.base_of(back(t)), r, c, s):
  match t:
    case Two{+area, +cost, +w, +h2, +tiles, +x, +y, +f, +u, +v, +g, +outs, +grid}:
      h

def turned(+t: Two, +r: R.Rate, +rs: +List<R.Rate>, h: K.Offered(Tb.base_of(print(t)), r, other(rs, r))) -> Offered(t, r, rs):
  (+c, h1) = h
  (+s, h2) = h1
  (+e, +en) = h2
  +d = {Tb.made(print(t), r, R.scale(2n, r)) : B.Design}
  (c, (s, (Equal.trans(B.Design, L.supplied(flip(d), rs), flip(L.supplied(d, other(rs, r))), Tb.made(back(t), s, c), Equal.sym(B.Design, flip(L.supplied(d, other(rs, r))), L.supplied(flip(d), rs), mirror(t, rs, r, R.scale(2n, r))),
      Equal.trans(B.Design, flip(L.supplied(d, other(rs, r))), flip(Tb.made(print(t), c, s)), Tb.made(back(t), s, c), Equal.cong(B.Design, B.Design, z => flip(z), L.supplied(d, other(rs, r)), Tb.made(print(t), c, s), e), flip_is(t, c, s))),
    enough_back(t, r, c, s, en))))

# ---- Any number of copies ----

def at_offers(+ks: +List<Nat>, +os: +List<Nat>, +so: M.Yes(L.shuffled(ks, os)), +t: Two, +top: R.Rate, claim: Ss.AnyBuilt(back(t), top, os), +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +j: Nat,
  +some: Tb.positive(M.share(w, j)), +le: R.Le(M.share(w, j), top), +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck,
  h: Offered(t, M.share(w, j), rs), g: Offered(t, M.share(w, j), gs),
  fit: Runs.Suits(L.supplied(flip(Tb.made(print(t), M.share(w, j), R.scale(2n, M.share(w, j)))), rs), L.supplied(flip(Tb.made(print(t), M.share(w, j), R.scale(2n, M.share(w, j)))), gs))) ->
    Bd.Holds(ks, R.Request{w, cb, sb}, 1n+j, l, L.supplied(flip(Tb.made(print(t), M.share(w, j), R.scale(2n, M.share(w, j)))), rs),
      L.supplied(flip(Tb.made(print(t), M.share(w, j), R.scale(2n, M.share(w, j)))), gs)):
  (+c, h1) = h
  (+s, h2) = h1
  (+e, +en) = h2
  (+gc, g1) = g
  (+gd, g2) = g1
  (+f, +em) = g2
  +r = {M.share(w, j) : R.Rate}
  +p = {back(t) : Tb.Print}
  +d = {flip(Tb.made(print(t), r, R.scale(2n, r))) : B.Design}
  +q = {R.Request{w, cb, sb} : R.Request}
  %Equal.sym(B.Design, L.supplied(d, rs), Tb.made(p, s, c), e) : Bd.Holds(ks, q, 1n+j, l, _, L.supplied(d, gs))
  %Equal.sym(B.Design, L.supplied(d, gs), Tb.made(p, gd, gc), f) : Bd.Holds(ks, q, 1n+j, l, Tb.made(p, s, c), _)
  Bd.many(ks, p, w, cb, sb, j, l, s, c, gd, gc,
    claim(ks, so, r, some, le, c, s, en, gc, gd, em,
      Runs.suits_as(L.supplied(d, rs), Tb.made(p, s, c), L.supplied(d, gs), Tb.made(p, gd, gc), e, f, fit), l))

def keeps_copies(+ks: +List<Nat>, +os: +List<Nat>, +so: M.Yes(L.shuffled(ks, os)), +t: Two, +top: R.Rate, claim: Ss.AnyBuilt(back(t), top, os),
  +caps: K.Caps(print(t), top), +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +j: Nat, +want: Y.Wants(R.Request{w, cb, sb}), +le: R.Le(M.share(w, j), top), +k: M.Yes(carries(t, M.share(w, j)))) ->
    Bd.KeepsBy(ks, R.Request{w, cb, sb}, flip(Tb.made(print(t), M.share(w, j), R.scale(2n, M.share(w, j)))), 1n+j, j):
  +r = {M.share(w, j) : R.Rate}
  +p = {print(t) : Tb.Print}
  +i = {R.Request{M.share(w, j), M.share(cb, j), M.share(sb, j)} : R.Request}
  +rs => +gs => +ok => +og => +fit => +l =>
    at_offers(ks, os, so, t, top, claim, w, cb, sb, j, Tb.shared_pos(w, j, want), le, rs, gs, l,
      turned(t, r, rs, K.offered(Tb.base_of(p), r, M.share(cb, j), M.share(sb, j), other(rs, r), ins_is(t), K.cap_coal(p, top, r, le, caps), K.cap_sand(p, top, r, le, caps), offers_back(t, rs, r, R.scale(2n, r), i, k, ok))),
      turned(t, r, gs, K.offered(Tb.base_of(p), r, M.share(cb, j), M.share(sb, j), other(gs, r), ins_is(t), K.cap_coal(p, top, r, le, caps), K.cap_sand(p, top, r, le, caps), offers_back(t, gs, r, R.scale(2n, r), i, k, og))), fit)

# The coal inlet's block carries all that its cap says.
def Carries(+t: Two) -> Type:
  @+r:R.Rate -> @+h:R.Le(r, Tb.first_cap(Tb.base_of(print(t)))) -> M.Yes(carries(t, r))

def keeps_many(+ks: +List<Nat>, +os: +List<Nat>, +so: M.Yes(L.shuffled(ks, os)), +t: Two, +top: R.Rate, claim: Ss.AnyBuilt(back(t), top, os), car: Carries(t),
  +caps: K.Caps(print(t), top), +w: R.Rate, +cb: R.Rate, +sb: R.Rate, n: Nat, +want: Y.Wants(R.Request{w, cb, sb}), +shared: K.Shared(R.Request{w, cb, sb}, n, top)) ->
    S.keeps_any(L.Built{ks}, R.Request{w, cb, sb}, flip(Tb.design_of(print(t), R.Request{w, cb, sb}, n)), n):
  match n:
    case 0n:
      Empty.absurd(S.keeps_any(L.Built{ks}, R.Request{w, cb, sb}, flip(Tb.design_of(print(t), R.Request{w, cb, sb}, 0n)), 0n), K.no_copy(w, top, want, shared))
    case 1n++j:
      +le = {K.share_top(w, top, j, shared) : R.Le(M.share(w, j), top)}
      %Equal.sym(Nat, Nat.sub(1n+j, 1n), j, Tb.pred_of(j)) :
        Bd.KeepsBy(ks, R.Request{w, cb, sb}, flip(Tb.made(print(t), M.share(w, _), R.scale(2n, M.share(w, _)))), 1n+j, _)
      keeps_copies(ks, os, so, t, top, claim, caps, w, cb, sb, j, want, le, car(M.share(w, j), K.cap_coal(print(t), top, M.share(w, j), le, caps)))

# ---- The law ----

# The print's own order of blocks is os, at any rates.
def InOrder(+p: Tb.Print, +os: +List<Nat>) -> Type:
  @+a:R.Rate -> @+b:R.Rate -> {La.filed(Tb.made(p, a, b)) == os : +List<Nat>}

# Its port rules don't ask which inlet is listed first.
def Fair(+t: Two) -> Type:
  @+c:R.Rate -> @+s:R.Rate -> @+q:R.Request -> {L.legal(Tb.made(back(t), s, c), q) == L.legal(Tb.made(print(t), c, s), q) : Bool}

# A print whose coal inlet is listed first, in n copies that together make enough.
law coal_rule:
  for +u: Nat
  for +m: Nat
  for +t: Two
  for +os: +List<Nat>
  for core: Tb.Core(u, m, print(t))
  for last: Tb.Core(u, m, print(t))
  for claim: Cs.AnyBuilt(print(t), Tb.rate(u), os)
  for names: InOrder(print(t), os)
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, u))
  Ru.Ever(q, Tb.design_of(print(t), q, n), n)

def coal_rule(u, m, t, os, core, last, claim, names, q, n, want, fit, enough):
  match q:
    case R.Request{+w, +cb, +sb}:
      +r = {M.share(w, Nat.sub(n, 1n)) : R.Rate}
      Ru.by_lists(R.Request{w, cb, sb}, Tb.design_of(print(t), R.Request{w, cb, sb}, n), n, +ks => +ok => (
        +so = {(%names(r, R.scale(2n, r)) : M.Yes(L.shuffled(ks, _)); ok) : M.Yes(L.shuffled(ks, os))}
        (Tb.legal_core(u, m, print(t), core, R.Request{w, cb, sb}, n, want, fit, enough),
          Bd.keeps_many(ks, os, so, print(t), Tb.rate(u), claim, ins_is(t), K.caps_core(u, m, print(t), last), w, cb, sb, n, want, K.shared_enough(R.Request{w, cb, sb}, n, u, want, enough)))))

# The same print with its sand inlet listed first.
law sand_rule:
  for +u: Nat
  for +m: Nat
  for +t: Two
  for +os: +List<Nat>
  for core: Tb.Core(u, m, print(t))
  for last: Tb.Core(u, m, print(t))
  for claim: Ss.AnyBuilt(back(t), Tb.rate(u), os)
  for names: InOrder(back(t), os)
  for car: Carries(t)
  for fair: Fair(t)
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, u))
  Ru.Ever(q, flip(Tb.design_of(print(t), q, n)), n)

def sand_rule(u, m, t, os, core, last, claim, names, car, fair, q, n, want, fit, enough):
  match q:
    case R.Request{+w, +cb, +sb}:
      +r = {M.share(w, Nat.sub(n, 1n)) : R.Rate}
      +d = {flip(Tb.made(print(t), r, R.scale(2n, r))) : B.Design}
      +i = {M.split(R.Request{w, cb, sb}, Nat.sub(n, 1n)) : R.Request}
      +e = {flip_is(t, r, R.scale(2n, r)) : {d == Tb.made(back(t), R.scale(2n, r), r) : B.Design}}
      Ru.by_lists(R.Request{w, cb, sb}, d, n, +ks => +ok => (
        +so = {(%names(R.scale(2n, r), r) : M.Yes(L.shuffled(ks, _)); (%e : M.Yes(L.shuffled(ks, La.filed(_))); ok)) : M.Yes(L.shuffled(ks, os))}
        ((%Equal.sym(B.Design, d, Tb.made(back(t), R.scale(2n, r), r), e) : M.Yes(L.legal(_, i))
          (%Equal.sym(Bool, L.legal(Tb.made(back(t), R.scale(2n, r), r), i), L.legal(Tb.made(print(t), r, R.scale(2n, r)), i), fair(r, R.scale(2n, r), i)) : M.Yes(_)
           Tb.legal_core(u, m, print(t), core, R.Request{w, cb, sb}, n, want, fit, enough))),
          keeps_many(ks, os, so, t, Tb.rate(u), claim, car, K.caps_core(u, m, print(t), last), w, cb, sb, n, want, K.shared_enough(R.Request{w, cb, sb}, n, u, want, enough)))))
