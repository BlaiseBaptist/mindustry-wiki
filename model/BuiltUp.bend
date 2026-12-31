import Base
import ./AnyRuns.bend as Runs
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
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

# The official law for every order in which the blocks may have been built.
# Rule.works takes the order of the tiles in the file. The game updates blocks in
# the order they were built, and that needn't be the order of the file.
#
# AnyRuns, with any other order in place of the file's.

# d in n copies meets the official law for q in whatever order the blocks update,
# those of the print and those outside its ports.
def works_built(+q: R.Request, +d: B.Design, +n: Nat) -> Type:
  @+o:L.Order -> @+ok:M.Yes(L.is_order(o, B.job(d))) -> Rule.works_in(o, q, d, n)

def works_filed(+q: R.Request, +d: B.Design, +n: Nat, w: works_built(q, d, n)) -> Rule.works(q, d, n):
  w(L.Filed{}, {==})

def begin(+p: Tb.Print, +c: R.Rate, +s: R.Rate, +t: M.Timing, +l: B.Luck, +ks: +List<Nat>) -> B.Live:
  L.start(L.Built{ks}, B.Job{Tb.made(p, c, s), t, l})

# AnyUp.AnyUp, from any order ks of the blocks in os.
def AnyBuilt(+p: Tb.Print, +top: R.Rate, +os: +List<Nat>) -> Type:
  @+ks:+List<Nat> -> @+so:M.Yes(L.shuffled(ks, os)) ->
    @+r:R.Rate -> @+some:Tb.positive(r) -> @+le:R.Le(r, top) ->
    @+c:R.Rate -> @+s:R.Rate -> @+h:K.Enough(Tb.base_of(p), r, c, s) ->
    @+gc:R.Rate -> @+gd:R.Rate -> @+g:K.Enough(Tb.base_of(p), r, gc, gd) ->
    @+fit:M.Yes(S.suits(L.inlets(Tb.made(p, c, s)), L.inlets(Tb.made(p, gc, gd)))) -> @+l:B.Luck ->
      Up.SteadyAny(begin(p, c, s, M.Nominal{}, l, ks), begin(p, c, s, M.Float{}, l, ks), r, S.asked(Tb.made(p, gc, gd)))

# os is the order of the tiles in the file, whatever is connected.
def InFile(+p: Tb.Print, +os: +List<Nat>) -> Type:
  @+c:R.Rate -> @+s:R.Rate -> {L.filed_order(B.init(B.job(Tb.made(p, c, s)))) == os : +List<Nat>}

# S.holds, for the design e connected and the design f guaranteed.
def Holds(+ks: +List<Nat>, +q: R.Request, +n: Nat, +l: B.Luck, +e: B.Design, +f: B.Design) -> Type:
  S.holds(L.Built{ks}, q, n, e, S.asked(f), l)

def many(+ks: +List<Nat>, +p: Tb.Print, +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +j: Nat, +l: B.Luck, +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate,
  h: Up.SteadyAny(begin(p, c, s, M.Nominal{}, l, ks), begin(p, c, s, M.Float{}, l, ks), M.share(w, j), S.asked(Tb.made(p, gc, gd)))) ->
    Holds(ks, R.Request{w, cb, sb}, 1n+j, l, Tb.made(p, c, s), Tb.made(p, gc, gd)):
  (a, b) = h
  (Runs.all_make(~B.silicon, w, j, S.asked(Tb.made(p, gc, gd)), begin(p, c, s, M.Nominal{}, l, ks), a),
    Runs.all_work(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, j, S.asked(Tb.made(p, gc, gd)), begin(p, c, s, M.Float{}, l, ks), b))

# rs and gs are any two offers (Law.offers), each inlet on its own.
def at_offers(+ks: +List<Nat>, +os: +List<Nat>, +so: M.Yes(L.shuffled(ks, os)), +p: Tb.Print, +top: R.Rate, claim: AnyBuilt(p, top, os), +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +j: Nat,
  +some: Tb.positive(M.share(w, j)), +le: R.Le(M.share(w, j), top), +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck,
  h: K.Offered(Tb.base_of(p), M.share(w, j), rs), g: K.Offered(Tb.base_of(p), M.share(w, j), gs),
  fit: Runs.Suits(L.supplied(Tb.made(p, M.share(w, j), R.scale(2n, M.share(w, j))), rs), L.supplied(Tb.made(p, M.share(w, j), R.scale(2n, M.share(w, j))), gs))) ->
    Holds(ks, R.Request{w, cb, sb}, 1n+j, l, L.supplied(Tb.made(p, M.share(w, j), R.scale(2n, M.share(w, j))), rs),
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
  %Equal.sym(B.Design, L.supplied(d, rs), Tb.made(p, c, s), e) : Holds(ks, q, 1n+j, l, _, L.supplied(d, gs))
  %Equal.sym(B.Design, L.supplied(d, gs), Tb.made(p, gc, gd), f) : Holds(ks, q, 1n+j, l, Tb.made(p, c, s), _)
  many(ks, p, w, cb, sb, j, l, c, s, gc, gd,
    claim(ks, so, r, some, le, c, s, en, gc, gd, em,
      Runs.suits_as(L.supplied(d, rs), Tb.made(p, c, s), L.supplied(d, gs), Tb.made(p, gc, gd), e, f, fit), l))

# AnySupply.keeps_any, with the number of copies beyond the first on its own.
def KeepsBy(+ks: +List<Nat>, +q: R.Request, +d: B.Design, +n: Nat, +m: Nat) -> Type:
  @rs:+List<R.Rate> -> @gs:+List<R.Rate> ->
    M.Yes(L.offers(d, rs, M.split(q, m))) -> M.Yes(L.offers(d, gs, M.split(q, m))) ->
    M.Yes(S.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))) -> @l:B.Luck ->
      S.holds(L.Built{ks}, q, n, L.supplied(d, rs), S.asked(L.supplied(d, gs)), l)

def keeps_copies(+ks: +List<Nat>, +os: +List<Nat>, +so: M.Yes(L.shuffled(ks, os)), +p: Tb.Print, +top: R.Rate, claim: AnyBuilt(p, top, os), +ins: {L.inlets(Tb.base_of(p)) == K.two_in(L.inlets(Tb.base_of(p))) : +List<P.Inlet>},
  +caps: K.Caps(p, top), +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +j: Nat, +want: Y.Wants(R.Request{w, cb, sb}), +le: R.Le(M.share(w, j), top)) ->
    KeepsBy(ks, R.Request{w, cb, sb}, Tb.made(p, M.share(w, j), R.scale(2n, M.share(w, j))), 1n+j, j):
  +r = {M.share(w, j) : R.Rate}
  +rs => +gs => +ok => +og => +fit => +l =>
    at_offers(ks, os, so, p, top, claim, w, cb, sb, j, Tb.shared_pos(w, j, want), le, rs, gs, l,
      K.offered(Tb.base_of(p), r, M.share(cb, j), M.share(sb, j), rs, ins, K.cap_coal(p, top, r, le, caps), K.cap_sand(p, top, r, le, caps), ok),
      K.offered(Tb.base_of(p), r, M.share(cb, j), M.share(sb, j), gs, ins, K.cap_coal(p, top, r, le, caps), K.cap_sand(p, top, r, le, caps), og), fit)

def keeps_many(+ks: +List<Nat>, +os: +List<Nat>, +so: M.Yes(L.shuffled(ks, os)), +p: Tb.Print, +top: R.Rate, claim: AnyBuilt(p, top, os), +ins: {L.inlets(Tb.base_of(p)) == K.two_in(L.inlets(Tb.base_of(p))) : +List<P.Inlet>},
  +caps: K.Caps(p, top), +w: R.Rate, +cb: R.Rate, +sb: R.Rate, n: Nat, +want: Y.Wants(R.Request{w, cb, sb}), +shared: K.Shared(R.Request{w, cb, sb}, n, top)) ->
    S.keeps_any(L.Built{ks}, R.Request{w, cb, sb}, Tb.design_of(p, R.Request{w, cb, sb}, n), n):
  match n:
    case 0n:
      Empty.absurd(S.keeps_any(L.Built{ks}, R.Request{w, cb, sb}, Tb.design_of(p, R.Request{w, cb, sb}, 0n), 0n), K.no_copy(w, top, want, shared))
    case 1n++j:
      %Equal.sym(Nat, Nat.sub(1n+j, 1n), j, Tb.pred_of(j)) :
        KeepsBy(ks, R.Request{w, cb, sb}, Tb.made(p, M.share(w, _), R.scale(2n, M.share(w, _))), 1n+j, _)
      keeps_copies(ks, os, so, p, top, claim, ins, caps, w, cb, sb, j, want, K.share_top(w, top, j, shared))

def by_order(+u: Nat, +m: Nat, +p: Tb.Print, +os: +List<Nat>, g: Tb.Core(u, m, p), again: Tb.Core(u, m, p), third: Tb.Core(u, m, p), last: Tb.Core(u, m, p),
  filed: Up.AnyUp(p, Tb.rate(u)), built: AnyBuilt(p, Tb.rate(u), os), names: InFile(p, os), two: K.TwoPorts(p), more: K.TwoPorts(p),
  +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +n: Nat, +want: Y.Wants(R.Request{w, cb, sb}), fit: Supply.Fits(R.Request{w, cb, sb}), +enough: Tb.Covers(R.Request{w, cb, sb}, Nat.mul(n, u)),
  o: L.Order, +ok: M.Yes(L.is_order(o, B.job(Tb.design_of(p, R.Request{w, cb, sb}, n))))) -> Rule.works_in(o, R.Request{w, cb, sb}, Tb.design_of(p, R.Request{w, cb, sb}, n), n):
  match o:
    case L.Filed{}:
      Runs.core_any(u, m, p, g, again, filed, two, R.Request{w, cb, sb}, n, want, fit, enough)
    case L.Built{+ks}:
      +r = {M.share(w, Nat.sub(n, 1n)) : R.Rate}
      +so = {(%names(r, R.scale(2n, r)) : M.Yes(L.shuffled(ks, _)); ok) : M.Yes(L.shuffled(ks, os))}
      (Tb.legal_core(u, m, p, third, R.Request{w, cb, sb}, n, want, fit, enough),
        keeps_many(ks, os, so, p, Tb.rate(u), built, Runs.first_port(p, more), K.caps_core(u, m, p, last), w, cb, sb, n, want, K.shared_enough(R.Request{w, cb, sb}, n, u, want, enough)))

# AnyRuns.core_any, for every order.
law core_built:
  for +u: Nat
  for +m: Nat
  for +p: Tb.Print
  for +os: +List<Nat>
  for g: Tb.Core(u, m, p)
  for again: Tb.Core(u, m, p)
  for third: Tb.Core(u, m, p)
  for last: Tb.Core(u, m, p)
  for filed: Up.AnyUp(p, Tb.rate(u))
  for built: AnyBuilt(p, Tb.rate(u), os)
  for names: InFile(p, os)
  for two: K.TwoPorts(p)
  for more: K.TwoPorts(p)
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, u))
  works_built(q, Tb.design_of(p, q, n), n)

def core_built(u, m, p, os, g, again, third, last, filed, built, names, two, more, q, n, want, fit, enough):
  match q:
    case R.Request{+w, +cb, +sb}:
      +o => +ok => by_order(u, m, p, os, g, again, third, last, filed, built, names, two, more, w, cb, sb, n, want, fit, enough, o, ok)
