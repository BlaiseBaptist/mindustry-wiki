import Base
import ./Blocks.bend as B
import ./LastAnyBuild.bend as Lb
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./SandRule.bend as Sr
import ./SwapAny.bend as An
import ./SwapBuilt.bend as Sb
import ./SwapOrders.bend as Od
import ./SwapRule.bend as Ru
import ./Table.bend as Tb

# A print with two inlets that meets the official law in every building order, whichever inlet
# is listed first, meets it with its tiles, inlets and outlets in any order (built_rule).

def in_file(+q: R.Request, +d: B.Design, +n: Nat, w: Ru.Ever(q, d, n)) -> Rule.works(q, d, n):
  w(L.Filed{}, {==})

def by_ports(+q: R.Request, +n: Nat, +d: B.Design, +us: +List<B.Tile>, +vs: +List<P.Inlet>, +os: +List<P.Outlet>, +h: M.Yes(Lb.rearranged(B.tiles_of(d), us)), +g: M.Yes(Lb.outlets_mixed(Lb.outlets(d), os)),
  +s: M.Yes(An.neat(d)), +z: M.Yes(An.neat(Sr.flip(d))), +ts: {B.tiles_of(Sr.flip(d)) == B.tiles_of(d) : +List<B.Tile>}, +to: {Lb.outlets(Sr.flip(d)) == Lb.outlets(d) : +List<P.Outlet>}, +tl: {Lb.laid(Sr.flip(d), us, L.inlets(Sr.flip(d)), os) == Lb.laid(d, us, L.inlets(Sr.flip(d)), os) : B.Design},
  v: {vs == L.inlets(d) : +List<P.Inlet>} | {vs == L.inlets(Sr.flip(d)) : +List<P.Inlet>}, w: Ru.Ever(q, d, n), k: Ru.Ever(q, Sr.flip(d), n)) -> Ru.Ever(q, Lb.laid(d, us, vs, os), n):
  match v:
    case Inl{+e}:
      %Equal.sym(+List<P.Inlet>, vs, L.inlets(d), e) : Ru.Ever(q, Lb.laid(d, us, _, os), n)
      Od.any_names(q, d, n, us, os, h, g, s, w)
    case Inr{+e}:
      %Equal.sym(+List<P.Inlet>, vs, L.inlets(Sr.flip(d)), e) : Ru.Ever(q, Lb.laid(d, us, _, os), n)
      %tl : Ru.Ever(q, _, n)
      Od.any_names(q, Sr.flip(d), n, us, os, (%Equal.sym(+List<B.Tile>, B.tiles_of(Sr.flip(d)), B.tiles_of(d), ts) : M.Yes(Lb.rearranged(_, us)); h), (%Equal.sym(+List<P.Outlet>, Lb.outlets(Sr.flip(d)), Lb.outlets(d), to) : M.Yes(Lb.outlets_mixed(_, os)); g), z, k)

# c and s: what the print's own inlets bring.
law built_rule:
  for t: Sr.Two
  for +q: R.Request
  for +n: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +e: M.Yes(An.neat(Tb.made(Sr.print(t), c, s)))
  for +z: M.Yes(An.neat(Sr.flip(Tb.made(Sr.print(t), c, s))))
  for w: Ru.Ever(q, Tb.made(Sr.print(t), c, s), n)
  for k: Ru.Ever(q, Sr.flip(Tb.made(Sr.print(t), c, s)), n)
  Lb.BuiltRule(q, Tb.made(Sr.print(t), c, s), n)

def built_rule(t, q, n, c, s, e, z, w, k):
  match t:
    case Sr.Two{+area, +cost, +wi, +hi, +tiles, +x, +y, +f, +u, +v, +g, +outs, +grid}:
      +d = {Tb.made(Sr.print(Sr.Two{area, cost, wi, hi, tiles, x, y, f, u, v, g, outs, grid}), c, s) : B.Design}
      +us => +h => +vs => +i => +os => +j => in_file(q, Lb.laid(d, us, vs, os), n,
        by_ports(q, n, d, us, vs, os, h, j, e, z, {==}, {==}, {==}, Sb.two_orders(P.Inlet{x, y, f, M.Coal{}, c}, P.Inlet{u, v, g, M.Sand{}, s}, vs, i), w, k))
