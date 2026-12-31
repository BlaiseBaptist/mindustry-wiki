import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Last.bend as Last
import ./LastAnyBuild.bend as X

# From a run to the law. A run of a design with open arguments (LastRuns*: r*_leaks) ends in a leak at full supply. Then no design with
# those blocks and ports works in whatever order its blocks and the belts outside are built.

# d leaks k ticks after its start when each inlet brings the most its block carries.
def Leaks(+d: B.Design, +l: B.Luck, +k: Nat) -> Data:
  M.Yes(Last.faulted(C.run(~B.Live, ~B.step, k, B.init(B.Job{Last.filled(d), M.Nominal{}, l}))))

law leak_fails:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +l: B.Luck
  for +k: Nat
  for +four: Last.Needs_four(q, n)
  for +f: Leaks(d, l, k)
  for w: L.works(q, d, n)
  Empty

def leak_fails(q, d, n, l, k, four, f, w):
  Last.run_off(q, d, n, four, l, Last.filled(d), B.init(B.Job{Last.filled(d), M.Nominal{}, l}), k, {==}, {==}, f, w)

# us, vs and os: d's tiles, inlets and outlets in an order chosen for d.
law leak_built:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +us: +List<B.Tile>
  for +vs: +List<P.Inlet>
  for +os: +List<P.Outlet>
  for +l: B.Luck
  for +k: Nat
  for +same: M.Yes(X.rearranged(B.tiles_of(d), us))
  for +ins: M.Yes(X.inlets_mixed(L.inlets(d), vs))
  for +outs: M.Yes(X.outlets_mixed(X.outlets(d), os))
  for +four: Last.Needs_four(q, n)
  for +f: Leaks(X.laid(d, us, vs, os), l, k)
  for b: X.Built(q, d, n)
  Empty

def leak_built(q, d, n, us, vs, os, l, k, same, ins, outs, four, f, b):
  X.one_order_fails(q, d, n, us, vs, os, same, ins, outs, w => leak_fails(q, X.laid(d, us, vs, os), n, l, k, four, f, w), b)
