import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BuiltFour.bend as B4
import ./BuiltUp.bend as Bd
import ./Certain.bend as C
import ./Final.bend as F
import ./FourPrint.bend as Pr
import ./FourSmelters.bend as Fs
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./LastAnyBuild.bend as Lb
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./RuleCertain4.bend as Four
import ./RuleNamed.bend as N
import ./RuleStep.bend as Step
import ./Supply.bend as Supply
import ./SwapFour.bend as Fo
import ./SwapFourRule.bend as Fr
import ./SwapOrders.bend as Od
import ./SwapPair.bend as Sb
import ./SwapRule.bend as Ru
import ./Table.bend as Tb
import ./Yield.bend as Y

# The 6x4 with four smelters meets the official law, Rule.works, in whatever order the file
# lists its tiles, its inlets and its outlets (four_rule), and so does the one of
# RuleCertain4 at every rate above 4.5 and up to 6 silicon a second (six_rule).

# In every building order, as in BuiltBig.bend, which needs the runs of the 6x3 as well.

def four_in_file() -> Bd.InFile(Pr.four(), B4.filed()):
  +c => +s => Equal.cong(B.Live, +List<Nat>, x => L.filed_order(x), K.begin(Pr.four(), c, s, M.Nominal{}, B.no_luck()), Fs.live0(M.Nominal{}, B.no_luck(), c, s), Equal.sym(B.Live, Fs.live0(M.Nominal{}, B.no_luck(), c, s), K.begin(Pr.four(), c, s, M.Nominal{}, B.no_luck()), Fs.begin_is(M.Nominal{}, B.no_luck(), c, s)))

# The 6x4 with four, in n copies that together make enough: it
# meets the official law in whatever order its blocks and those outside its
# ports were built.
law four_any_order:
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, 120n))
  Bd.works_built(q, Tb.design_of(Pr.four(), q, n), n)

def four_any_order(q, n, want, fit, enough):
  Bd.core_built(120n, 4n, Pr.four(), B4.filed(), Tb.core_of(4n, Pr.four(), Pr.good()), Tb.core_of(4n, Pr.four(), Pr.good()), Tb.core_of(4n, Pr.four(), Pr.good()), Tb.core_of(4n, Pr.four(), Pr.good()), Fs.four_any(), B4.built_four(), four_in_file(), Pr.ports(), Pr.ports(), q, n, want, fit, enough)

def four(+q: R.Request, +n: Nat) -> B.Design:
  Tb.design_of(Pr.four(), q, n)

def coal(+q: R.Request, +n: Nat) -> R.Rate:
  L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{})

def sand(+q: R.Request, +n: Nat) -> R.Rate:
  L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{})

def by_ports(+q: R.Request, +n: Nat, +c: R.Rate, +s: R.Rate, +us: +List<B.Tile>, +vs: +List<P.Inlet>, +os: +List<P.Outlet>, +h: M.Yes(Lb.rearranged(B.tiles_of(Fo.print(c, s)), us)), +g: M.Yes(Lb.outlets_mixed(Lb.outlets(Fo.print(c, s)), os)),
  v: {vs == L.inlets(Fo.print(c, s)) : +List<P.Inlet>} | {vs == L.inlets(Fo.flipped(Fo.print(c, s))) : +List<P.Inlet>}, w: Ru.Ever(q, Fo.print(c, s), n)) -> Ru.Ever(q, Lb.laid(Fo.print(c, s), us, vs, os), n):
  match v:
    case Inl{+e}:
      %Equal.sym(+List<P.Inlet>, vs, L.inlets(Fo.print(c, s)), e) : Ru.Ever(q, Lb.laid(Fo.print(c, s), us, _, os), n)
      Od.any_names(q, Fo.print(c, s), n, us, os, h, g, {==}, w)
    case Inr{+e}:
      %Equal.sym(+List<P.Inlet>, vs, L.inlets(Fo.flipped(Fo.print(c, s))), e) : Ru.Ever(q, Lb.laid(Fo.print(c, s), us, _, os), n)
      Od.any_names(q, Fo.flipped(Fo.print(c, s)), n, us, os, h, g, {==}, Fr.four_inlets(q, c, s, n, w))

def in_file(+q: R.Request, +d: B.Design, +n: Nat, w: Ru.Ever(q, d, n)) -> Rule.works(q, d, n):
  w(L.Filed{}, {==})

# In n copies that together make enough.
law four_rule:
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, 120n))
  Lb.BuiltRule(q, Tb.design_of(Pr.four(), q, n), n)

def four_rule(q, n, want, fit, enough):
  match q:
    case R.Request{+w, +cb, +sb}:
      (+x, +y) = fit
      +r = {R.Request{w, cb, sb} : R.Request}
      +us => +h => +vs => +i => +os => +g => in_file(r, Lb.laid(four(r, n), us, vs, os), n,
        by_ports(r, n, coal(r, n), sand(r, n), us, vs, os, h, g, Sb.two_orders(P.Inlet{2n, 0n, Game.South{}, M.Coal{}, coal(r, n)}, P.Inlet{3n, 0n, Game.South{}, M.Sand{}, sand(r, n)}, vs, i), four_any_order(r, n, want, (x, y), enough)))

def covered(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}) -> Tb.Covers(F.ask(a, p, c, s), Nat.mul(1n, 120n)):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = F.units(q)
  +e = {C.units_are(a, p, c, s, 4n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 4n : Nat}}
  Step.once(1n, q, 120n, N.one_enough(u, 119n, F.units_pos(q, {==}), C.upto(4n, u, e)), Tb.times_enough(120n, q, {==}, {==}))

# At w silicon a second, 9/2 < w <= 6, with c coal and s sand a second to be had, both enough:
# the 6x4 keeps up, whichever of its blocks was placed first.
law six_rule:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Lb.BuiltRule(R.Request{w, c, s}, Four.six_by_four(w), 1n)

def six_rule(w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(Lb.BuiltRule(R.Request{R.Rate{0n, p}, c, s}, Four.six_by_four(R.Rate{0n, p}), 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      +v = {R.Rate{1n+a, p} : R.Rate}
      +q = {F.ask(a, p, c, s) : R.Request}
      %Equal.sym(B.Design, Four.six_by_four(v), Tb.design_of(Pr.four(), q, 1n), N.one_copy(Pr.four(), v, c, s)) : Lb.BuiltRule(q, _, 1n)
      four_rule(q, 1n, {==}, (coal, sand), covered(a, p, c, s, N.smelters(a, p, c, s, 3n, more, R.trans(v, R.Rate{6n, 0n}, R.Rate{12n, 1n}, le, {==}))))
