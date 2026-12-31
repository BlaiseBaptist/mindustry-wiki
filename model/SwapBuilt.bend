import Base
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./BuiltBig.bend as Bb
import ./BuiltUp.bend as Bd
import ./FourPrint.bend as Pr
import ./Game.bend as Game
import ./LastAnyBuild.bend as Lb
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./Supply.bend as Supply
import ./SwapAny.bend as An
import ./SwapFour.bend as Fo
import ./Table.bend as Tb
import ./Yield.bend as Y

# The 6x4 with four smelters has cross's law LastAnyBuild.Built, for every request it is for
# (four_built): it works in whatever order its blocks are built and its file is written.
# Tiles and outlets: SwapAny; the two inlets: SwapFour. For other prints the order of
# the inlets is open (see SwapAny).

def lawful_in(+o: L.Order, +q: Rate.Request, +d: B.Design, +n: Nat, w: Rule.works_in(o, q, d, n), again: Rule.works_in(o, q, d, n)) -> L.works_in(o, q, d, n):
  (+ok, h) = w
  (+_, k) = again
  +legal = {Rule.by_blocks(q, d, n, ok) : M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n))))}
  (ok, (S.any_runs(o, q, d, n, legal, h), S.any_keeps(o, q, d, n, legal, k)))

# Rule's law gives Law's in every order. The proof is asked for twice, as in Rule.works_steady.
def lawful(+q: Rate.Request, +d: B.Design, +n: Nat, w: Bd.works_built(q, d, n), again: Bd.works_built(q, d, n)) -> L.works_built(q, d, n):
  +o => +ok => lawful_in(o, q, d, n, w(o, ok), again(o, ok))

def four(+q: Rate.Request, +n: Nat) -> B.Design:
  Tb.design_of(Pr.four(), q, n)

def coal(+q: Rate.Request, +n: Nat) -> Rate.Rate:
  L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{})

def sand(+q: Rate.Request, +n: Nat) -> Rate.Rate:
  L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{})

law four_works:
  for +q: Rate.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, 120n))
  L.works_built(q, four(q, n), n)

def four_works(q, n, want, fit, enough):
  match q:
    case Rate.Request{+w, +c, +s}:
      (+x, +y) = fit
      +r = {Rate.Request{w, c, s} : Rate.Request}
      lawful(r, four(r, n), n, Bb.four_any_order(r, n, want, (x, y), enough), Bb.four_any_order(r, n, want, (x, y), enough))

def Orders(+a: P.Inlet, +b: P.Inlet, +us: +List<P.Inlet>) -> Type:
  {us == [a, b] : +List<P.Inlet>} | {us == [b, a] : +List<P.Inlet>}

def last_nil(+b: P.Inlet, t: +List<P.Inlet>, h: M.Yes(Lb.empty(~P.Inlet, t))) -> {b <> t == [b] : +List<P.Inlet>}:
  match t:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Empty.absurd({b <> x <> r == [b] : +List<P.Inlet>}, M.clash(h))

def last_no(m: Maybe<&2, +List<P.Inlet>>, +b: P.Inlet, +c: P.Inlet, +t: +List<P.Inlet>, h: M.Yes(Lb.then(~P.Inlet, Lb.put(~P.Inlet, c, m), v => Lb.empty(~P.Inlet, v)))) -> {c <> t == [b] : +List<P.Inlet>}:
  match m:
    case None{}:
      Empty.absurd({c <> t == [b] : +List<P.Inlet>}, M.clash(h))
    case Some{w}:
      Empty.absurd({c <> t == [b] : +List<P.Inlet>}, M.clash(h))

def last_go(same: Bool, +b: P.Inlet, +c: P.Inlet, +t: +List<P.Inlet>, +e: {Lb.inlet_is(b, c) == same : Bool}, h: M.Yes(Lb.then(~P.Inlet, Lb.here(~P.Inlet, same, c, t, _ => Lb.without(~P.Inlet, ~Lb.inlet_is, b, t)), v => Lb.empty(~P.Inlet, v)))) -> {c <> t == [b] : +List<P.Inlet>}:
  match same:
    case True{}:
      %An.inlet_true(b, c, e) : {_ <> t == [b] : +List<P.Inlet>}
      last_nil(b, t, h)
    case False{}:
      last_no(Lb.without(~P.Inlet, ~Lb.inlet_is, b, t), b, c, t, h)

# r is just b.
def last_is(+b: P.Inlet, r: +List<P.Inlet>, h: M.Yes(Lb.mixed(~P.Inlet, ~Lb.inlet_is, [b], r))) -> {r == [b] : +List<P.Inlet>}:
  match r:
    case Nil{}:
      Empty.absurd({Nil{} == [b] : +List<P.Inlet>}, M.clash(h))
    case Con{+c, +t}:
      last_go(Lb.inlet_is(b, c), b, c, t, {==}, h)

def second_in(+a: P.Inlet, l: +List<P.Inlet>) -> +List<P.Inlet>:
  match l:
    case Nil{}:
      [a]
    case Con{x, r}:
      x <> a <> r

def tail_none(l: +List<P.Inlet>) -> Bool:
  match l:
    case Con{x, Con{y, r}}:
      False{}
    case o:
      True{}

def second_no(m: Maybe<&2, +List<P.Inlet>>, +a: P.Inlet, +b: P.Inlet, +u: P.Inlet, +c: P.Inlet, +t: +List<P.Inlet>, h: M.Yes(Lb.then(~P.Inlet, Lb.put(~P.Inlet, u, Lb.put(~P.Inlet, c, m)), v => Lb.mixed(~P.Inlet, ~Lb.inlet_is, [b], v)))) -> {u <> c <> t == [b, a] : +List<P.Inlet>}:
  match m:
    case None{}:
      Empty.absurd({u <> c <> t == [b, a] : +List<P.Inlet>}, M.clash(h))
    case Some{+w}:
      Empty.absurd({u <> c <> t == [b, a] : +List<P.Inlet>}, M.clash(Equal.cong(+List<P.Inlet>, Bool, l => tail_none(l), u <> c <> w, [b], last_is(b, u <> c <> w, h))))

def second_go(same: Bool, +a: P.Inlet, +b: P.Inlet, +u: P.Inlet, +c: P.Inlet, +t: +List<P.Inlet>, +e: {Lb.inlet_is(a, c) == same : Bool},
  h: M.Yes(Lb.then(~P.Inlet, Lb.put(~P.Inlet, u, Lb.here(~P.Inlet, same, c, t, _ => Lb.without(~P.Inlet, ~Lb.inlet_is, a, t))), v => Lb.mixed(~P.Inlet, ~Lb.inlet_is, [b], v)))) -> {u <> c <> t == [b, a] : +List<P.Inlet>}:
  match same:
    case True{}:
      %An.inlet_true(a, c, e) : {u <> _ <> t == [b, a] : +List<P.Inlet>}
      Equal.cong(+List<P.Inlet>, +List<P.Inlet>, l => second_in(a, l), u <> t, [b], last_is(b, u <> t, h))
    case False{}:
      second_no(Lb.without(~P.Inlet, ~Lb.inlet_is, a, t), a, b, u, c, t, h)

def two_second(r: +List<P.Inlet>, +a: P.Inlet, +b: P.Inlet, +u: P.Inlet, h: M.Yes(Lb.then(~P.Inlet, Lb.put(~P.Inlet, u, Lb.without(~P.Inlet, ~Lb.inlet_is, a, r)), v => Lb.mixed(~P.Inlet, ~Lb.inlet_is, [b], v)))) -> Orders(a, b, u <> r):
  match r:
    case Nil{}:
      Empty.absurd(Orders(a, b, [u]), M.clash(h))
    case Con{+c, +t}:
      Inr{second_go(Lb.inlet_is(a, c), a, b, u, c, t, {==}, h)}

def two_first(same: Bool, +a: P.Inlet, +b: P.Inlet, +u: P.Inlet, +r: +List<P.Inlet>, +e: {Lb.inlet_is(a, u) == same : Bool},
  h: M.Yes(Lb.then(~P.Inlet, Lb.here(~P.Inlet, same, u, r, _ => Lb.without(~P.Inlet, ~Lb.inlet_is, a, r)), v => Lb.mixed(~P.Inlet, ~Lb.inlet_is, [b], v)))) -> Orders(a, b, u <> r):
  match same:
    case True{}:
      Inl{(%An.inlet_true(a, u, e) : {_ <> r == [a, b] : +List<P.Inlet>}; Equal.cong(+List<P.Inlet>, +List<P.Inlet>, t => a <> t, r, [b], last_is(b, r, h)))}
    case False{}:
      two_second(r, a, b, u, h)

# Two entries have two orders.
def two_orders(+a: P.Inlet, +b: P.Inlet, us: +List<P.Inlet>, +h: M.Yes(Lb.inlets_mixed([a, b], us))) -> {us == [a, b] : +List<P.Inlet>} | {us == [b, a] : +List<P.Inlet>}:
  match us:
    case Nil{}:
      Empty.absurd({Nil{} == [a, b] : +List<P.Inlet>} | {Nil{} == [b, a] : +List<P.Inlet>}, M.clash(h))
    case Con{+u, +r}:
      two_first(Lb.inlet_is(a, u), a, b, u, r, {==}, h)

def by_ports(+q: Rate.Request, +n: Nat, +c: Rate.Rate, +s: Rate.Rate, +us: +List<B.Tile>, +vs: +List<P.Inlet>, +os: +List<P.Outlet>, +h: M.Yes(Lb.rearranged(B.tiles_of(Fo.print(c, s)), us)), +g: M.Yes(Lb.outlets_mixed(Lb.outlets(Fo.print(c, s)), os)),
  v: {vs == L.inlets(Fo.print(c, s)) : +List<P.Inlet>} | {vs == L.inlets(Fo.flipped(Fo.print(c, s))) : +List<P.Inlet>}, w: L.works_built(q, Fo.print(c, s), n)) -> L.works_built(q, Lb.laid(Fo.print(c, s), us, vs, os), n):
  match v:
    case Inl{+e}:
      %Equal.sym(+List<P.Inlet>, vs, L.inlets(Fo.print(c, s)), e) : L.works_built(q, Lb.laid(Fo.print(c, s), us, _, os), n)
      An.any_names(q, Fo.print(c, s), n, us, os, h, g, {==}, w)
    case Inr{+e}:
      %Equal.sym(+List<P.Inlet>, vs, L.inlets(Fo.flipped(Fo.print(c, s))), e) : L.works_built(q, Lb.laid(Fo.print(c, s), us, _, os), n)
      An.any_names(q, Fo.flipped(Fo.print(c, s)), n, us, os, h, g, {==}, Fo.four_inlets(q, c, s, n, w))

# The 6x4 with four smelters, in n copies that together make enough: it works in whatever order
# its blocks and those outside its ports are built, and in whatever order the file lists its
# tiles, its inlets and its outlets.
law four_built:
  for +q: Rate.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, 120n))
  Lb.Built(q, Tb.design_of(Pr.four(), q, n), n)

def four_built(q, n, want, fit, enough):
  +us => +h => +vs => +i => +os => +g => L.built_works(q, Lb.laid(four(q, n), us, vs, os), n,
    by_ports(q, n, coal(q, n), sand(q, n), us, vs, os, h, g, two_orders(P.Inlet{2n, 0n, Game.South{}, M.Coal{}, coal(q, n)}, P.Inlet{3n, 0n, Game.South{}, M.Sand{}, sand(q, n)}, vs, i), four_works(q, n, want, fit, enough)))
