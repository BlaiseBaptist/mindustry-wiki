import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./Supply.bend as Supply
import ./Table.bend as Tb
import ./Timing.bend as T
import ./Yield.bend as Y

# From one claim about one print, AnyUp.AnyUp(p, top), to the official law
# (Rule.works) for every request and any number of copies that is enough. It is
# what KeepUp.copies_run, core_run and row_run are for the older law.
#
# The claim is asked for once.

# ---- One copy's share, and all copies ----

# 60 (n b) (1 g) = 60 b (n g)
def fleet_same(+n: Nat, +b: Nat, +g: Nat) -> {Nat.mul(Nat.mul(60n, Nat.mul(n, b)), Nat.mul(1n, g)) == Nat.mul(Nat.mul(60n, b), Nat.mul(n, g)) : Nat}:
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : {Nat.mul(Nat.mul(60n, Nat.mul(n, b)), _) == Nat.mul(Nat.mul(60n, b), Nat.mul(n, g)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, Nat.mul(n, b)), g), Nat.mul(60n, Nat.mul(Nat.mul(n, b), g)), A.mul_assoc(60n, Nat.mul(n, b), g)) :
    {_ == Nat.mul(Nat.mul(60n, b), Nat.mul(n, g)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, b), Nat.mul(n, g)), Nat.mul(60n, Nat.mul(b, Nat.mul(n, g))), A.mul_assoc(60n, b, Nat.mul(n, g))) :
    {Nat.mul(60n, Nat.mul(Nat.mul(n, b), g)) == _ : Nat}
  Equal.cong(Nat, Nat, v => Nat.mul(60n, v), Nat.mul(Nat.mul(n, b), g), Nat.mul(b, Nat.mul(n, g)), H.inward(n, b, g))

# A copy that makes its share w / n: n copies make w.
def all_make(~out: B.Live -> Nat, w: R.Rate, +j: Nat, +gs: +List<R.Rate>, x: B.Live, h: S.sure_from(~out, R.per_tick(M.share(w, j)), 1n, gs, x)) ->
    S.sure_from(~out, R.per_tick(w), 1n+j, gs, x):
  match w x:
    case R.Rate{+a, +p} B.Live{+m, +s}:
      (+c, all) = h
      (c, +v => fair =>
        %fleet_same(1n+j, 1n+p, S.gained(~out, v, m, s)) : I.covers(Nat.mul(a, S.ticks(v)), Nat.add(_, c))
        all(v, fair))

def all_work(~out: B.Live -> Nat, w: R.Rate, +j: Nat, +gs: +List<R.Rate>, x: B.Live, h: S.sure_from(~out, R.per_tick(T.labour(M.share(w, j))), 1n, gs, x)) ->
    S.sure_from(~out, R.per_tick(T.labour(w)), 1n+j, gs, x):
  match w:
    case R.Rate{+a, +p}:
      all_make(~out, R.Rate{Nat.mul(40n, a), p}, j, gs, x, h)

# ---- Whatever is connected and whatever is guaranteed ----

# S.holds, for the design e connected and the design f guaranteed.
def Holds(+q: R.Request, +n: Nat, +l: B.Luck, +e: B.Design, +f: B.Design) -> Type:
  S.holds(L.Filed{}, q, n, e, S.asked(f), l)

def Suits(+e: B.Design, +f: B.Design) -> Data:
  M.Yes(S.suits(L.inlets(e), L.inlets(f)))

def suits_as(-a: B.Design, -b: B.Design, -c: B.Design, -d: B.Design, x: {a == b : B.Design}, y: {c == d : B.Design}, h: Suits(a, c)) -> Suits(b, d):
  %x : Suits(_, d)
  %y : Suits(a, _)
  h

def many(+p: Tb.Print, +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +j: Nat, +l: B.Luck, +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate,
  h: Up.SteadyAny(K.begin(p, c, s, M.Nominal{}, l), K.begin(p, c, s, M.Float{}, l), M.share(w, j), S.asked(Tb.made(p, gc, gd)))) ->
    Holds(R.Request{w, cb, sb}, 1n+j, l, Tb.made(p, c, s), Tb.made(p, gc, gd)):
  (a, b) = h
  (all_make(~B.silicon, w, j, S.asked(Tb.made(p, gc, gd)), K.begin(p, c, s, M.Nominal{}, l), a),
    all_work(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, j, S.asked(Tb.made(p, gc, gd)), K.begin(p, c, s, M.Float{}, l), b))

# rs and gs are any two offers (Law.offers), each inlet on its own.
def at_offers(+p: Tb.Print, +top: R.Rate, claim: Up.AnyUp(p, top), +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +j: Nat,
  +some: Tb.positive(M.share(w, j)), +le: R.Le(M.share(w, j), top), +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck,
  h: K.Offered(Tb.base_of(p), M.share(w, j), rs), g: K.Offered(Tb.base_of(p), M.share(w, j), gs),
  fit: Suits(L.supplied(Tb.made(p, M.share(w, j), R.scale(2n, M.share(w, j))), rs), L.supplied(Tb.made(p, M.share(w, j), R.scale(2n, M.share(w, j))), gs))) ->
    Holds(R.Request{w, cb, sb}, 1n+j, l, L.supplied(Tb.made(p, M.share(w, j), R.scale(2n, M.share(w, j))), rs),
      L.supplied(Tb.made(p, M.share(w, j), R.scale(2n, M.share(w, j))), gs)):
  (+c, h1) = h
  (+s, h2) = h1
  (+e, +en) = h2
  (+gc, g1) = g
  (+gd, g2) = g1
  (+f, +em) = g2
  +r = {M.share(w, j) : R.Rate}
  +d = {Tb.made(p, r, R.scale(2n, r)) : B.Design}
  +q = {R.Request{w, cb, sb} : R.Request}
  %Equal.sym(B.Design, L.supplied(d, rs), Tb.made(p, c, s), e) : Holds(q, 1n+j, l, _, L.supplied(d, gs))
  %Equal.sym(B.Design, L.supplied(d, gs), Tb.made(p, gc, gd), f) : Holds(q, 1n+j, l, Tb.made(p, c, s), _)
  many(p, w, cb, sb, j, l, c, s, gc, gd,
    claim(r, some, le, c, s, en, gc, gd, em,
      suits_as(L.supplied(d, rs), Tb.made(p, c, s), L.supplied(d, gs), Tb.made(p, gc, gd), e, f, fit), l))

# AnySupply.keeps_any, with the number of copies beyond the first on its own.
def KeepsBy(+q: R.Request, +d: B.Design, +n: Nat, +m: Nat) -> Type:
  @rs:+List<R.Rate> -> @gs:+List<R.Rate> ->
    M.Yes(L.offers(d, rs, M.split(q, m))) -> M.Yes(L.offers(d, gs, M.split(q, m))) ->
    M.Yes(S.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))) -> @l:B.Luck ->
      S.holds(L.Filed{}, q, n, L.supplied(d, rs), S.asked(L.supplied(d, gs)), l)

def keeps_copies(+p: Tb.Print, +top: R.Rate, claim: Up.AnyUp(p, top), +ins: {L.inlets(Tb.base_of(p)) == K.two_in(L.inlets(Tb.base_of(p))) : +List<P.Inlet>},
  +caps: K.Caps(p, top), +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +j: Nat, +want: Y.Wants(R.Request{w, cb, sb}), +le: R.Le(M.share(w, j), top)) ->
    KeepsBy(R.Request{w, cb, sb}, Tb.made(p, M.share(w, j), R.scale(2n, M.share(w, j))), 1n+j, j):
  +r = {M.share(w, j) : R.Rate}
  +rs => +gs => +ok => +og => +fit => +l =>
    at_offers(p, top, claim, w, cb, sb, j, Tb.shared_pos(w, j, want), le, rs, gs, l,
      K.offered(Tb.base_of(p), r, M.share(cb, j), M.share(sb, j), rs, ins, K.cap_coal(p, top, r, le, caps), K.cap_sand(p, top, r, le, caps), ok),
      K.offered(Tb.base_of(p), r, M.share(cb, j), M.share(sb, j), gs, ins, K.cap_coal(p, top, r, le, caps), K.cap_sand(p, top, r, le, caps), og), fit)

def keeps_many(+p: Tb.Print, +top: R.Rate, claim: Up.AnyUp(p, top), +ins: {L.inlets(Tb.base_of(p)) == K.two_in(L.inlets(Tb.base_of(p))) : +List<P.Inlet>},
  +caps: K.Caps(p, top), +w: R.Rate, +cb: R.Rate, +sb: R.Rate, n: Nat, +want: Y.Wants(R.Request{w, cb, sb}), +shared: K.Shared(R.Request{w, cb, sb}, n, top)) ->
    S.keeps_any(L.Filed{}, R.Request{w, cb, sb}, Tb.design_of(p, R.Request{w, cb, sb}, n), n):
  match n:
    case 0n:
      Empty.absurd(S.keeps_any(L.Filed{}, R.Request{w, cb, sb}, Tb.design_of(p, R.Request{w, cb, sb}, 0n), 0n), K.no_copy(w, top, want, shared))
    case 1n++j:
      %Equal.sym(Nat, Nat.sub(1n+j, 1n), j, Tb.pred_of(j)) :
        KeepsBy(R.Request{w, cb, sb}, Tb.made(p, M.share(w, _), R.scale(2n, M.share(w, _))), 1n+j, _)
      keeps_copies(p, top, claim, ins, caps, w, cb, sb, j, want, K.share_top(w, top, j, shared))

def first_port(p: Tb.Print, two: K.TwoPorts(p)) -> {L.inlets(Tb.base_of(p)) == K.two_in(L.inlets(Tb.base_of(p))) : +List<P.Inlet>}:
  (ins, fed) = two
  ins

# Any print with two ports, any largest rate its inlets carry, any number of
# copies that shares the request down to that rate or less.
law copies_any:
  for +p: Tb.Print
  for +top: R.Rate
  for claim: Up.AnyUp(p, top)
  for two: K.TwoPorts(p)
  for +caps: K.Caps(p, top)
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for +shared: K.Shared(q, n, top)
  S.keeps_any(L.Filed{}, q, Tb.design_of(p, q, n), n)

def copies_any(p, top, claim, two, caps, q, n, want, shared):
  match q:
    case R.Request{+w, +cb, +sb}:
      keeps_many(p, top, claim, first_port(p, two), caps, w, cb, sb, n, want, shared)

# ---- The official law ----

# Any print with Core that keeps up to its largest rate, u units: it meets the
# law in every number of copies that makes enough. Core is asked for twice,
# since it can be used only once: for legal and for what the inlets carry.
law core_any:
  for +u: Nat
  for +m: Nat
  for +p: Tb.Print
  for g: Tb.Core(u, m, p)
  for again: Tb.Core(u, m, p)
  for claim: Up.AnyUp(p, Tb.rate(u))
  for two: K.TwoPorts(p)
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, u))
  Rule.works(q, Tb.design_of(p, q, n), n)

def core_any(u, m, p, g, again, claim, two, q, n, want, fit, enough):
  (Tb.legal_core(u, m, p, g, q, n, want, fit, enough),
    copies_any(p, Tb.rate(u), claim, two, K.caps_core(u, m, p, again), q, n, want, K.shared_enough(q, n, u, want, enough)))

# The table's row k, in any number of copies that makes enough.
law row_many:
  for +k: Nat
  for claim: Up.AnyUp(Tb.chosen(k), Tb.rate(Tb.units_at(k)))
  for +q: R.Request
  for +n: Nat
  for +ok: M.Yes(Tb.listed(k))
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, Tb.units_at(k)))
  Rule.works(q, Tb.design(k, q, n), n)

def row_many(k, claim, q, n, ok, want, fit, enough):
  core_any(Tb.units_at(k), Tb.smelters_at(k), Tb.chosen(k), Tb.core(k, ok), Tb.core(k, ok), claim, K.ports(k, ok), q, n, want, fit, enough)

# In the number of copies the table takes.
law row_any:
  for +k: Nat
  for claim: Up.AnyUp(Tb.chosen(k), Tb.rate(Tb.units_at(k)))
  for +q: R.Request
  for +ok: M.Yes(Tb.listed(k))
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  Rule.works(q, Tb.design(k, q, Tb.copies(k, q)), Tb.copies(k, q))

def row_any(k, claim, q, ok, want, fit):
  row_many(k, claim, q, Tb.copies(k, q), ok, want, fit, Tb.copies_enough(k, q, ok, want))
