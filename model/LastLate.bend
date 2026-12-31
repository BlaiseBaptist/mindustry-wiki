import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Last.bend as Last
import ./LastFrame.bend as W
import ./LastLead.bend as V
import ./LastQuiet.bend as Q
import ./LastSplit.bend as S
import ./LastTick.bend as Z
import ./LastTrail.bend as X
import ./LastWay.bend as Y
import ./Machine.bend as M

# A run need not go on until coal or sand is out. From a state that was reached by running it is enough that
# - before tick 40, some block of a trail holds an item and is in time (trail_out), or
# - at any tick, a belt that faces the outside's sink holds coal or sand (belt_out).
# What the other blocks do from there on, and in which order, doesn't matter.

# Block i holds an item and hands it on within 1 + k updates to the first of `more`, and so on to the outlet, in d ticks.
# n ticks are over.
def leading(+i: Nat, +k: Nat, +more: +List<Nat>, +far: Nat, +d: Nat, +n: Nat, +parts: +List<B.Part>, +x: B.State) -> Bool:
  +w = Z.work_at(x)
  V.placed(V.Awaits{}, X.full(parts, Y.part_of(parts, i), i, k), i, w) && (Y.later(more, far, parts, w) && (S.leads(i <> more, far, parts) && (S.distinct(i <> more) && (Y.in_time(True{}, Y.cost(k, more, far, parts), d) &&
    (Y.last_count(more, k, X.count(parts, Y.pace(more, far), Y.part_of(parts, i))) && (Z.warm_at(x) && (Q.quiet(n, parts, w) && X.gated(List.length(&2, B.Part, parts), parts, w))))))))

# What the days ahead ask of the print and of its inlet ix. first: the block that inlet gives to; any inlet will do.
def ready(+parts: +List<B.Part>, +feeds: +List<B.Feed>, +ix: Nat, +first: Nat, +far: Nat) -> Bool:
  Q.evens(parts) && (Q.all_raw(feeds) && (S.fed_first(List.get(&2, B.Feed, feeds, ix), parts, Nat.sub(39n, S.waits([first], far, parts)), first) && S.due_by(Nat.sub(39n, S.waits([first], far, parts)), Z.rate_at(List.get(&2, B.Feed, feeds, ix)))))

law lead_dawns:
  for +i: Nat
  for +k: Nat
  for +more: +List<Nat>
  for +path: +List<Nat>
  for +far: Nat
  for +d: Nat
  for +n: Nat
  for +ix: Nat
  for +parts: +List<B.Part>
  for +feeds: +List<B.Feed>
  for +x: B.State
  for +h: M.Yes(leading(i, k, more, far, d, n, parts, x))
  Z.Dawns(path, far, d, n, Z.rate_at(List.get(&2, B.Feed, feeds, ix)), ix, parts, x)

def lead_dawns(i, k, more, path, far, d, n, ix, parts, feeds, x, h):
  +w = Z.work_at(x)
  +b1 = V.placed(V.Awaits{}, X.full(parts, Y.part_of(parts, i), i, k), i, w)
  +b2 = Y.later(more, far, parts, w)
  +b3 = S.leads(i <> more, far, parts)
  +b4 = S.distinct(i <> more)
  +b5 = Y.in_time(True{}, Y.cost(k, more, far, parts), d)
  +b6 = Y.last_count(more, k, X.count(parts, Y.pace(more, far), Y.part_of(parts, i)))
  +b7 = Z.warm_at(x)
  +b8 = Q.quiet(n, parts, w)
  +b9 = X.gated(List.length(&2, B.Part, parts), parts, w)
  +r8 = {b8 && b9 : Bool}
  +r7 = {b7 && r8 : Bool}
  +r6 = {b6 && r7 : Bool}
  +r5 = {b5 && r6 : Bool}
  +r4 = {b4 && r5 : Bool}
  +r3 = {b3 && r4 : Bool}
  +r2 = {b2 && r3 : Bool}
  +h2 = {M.right(b1, r2, h) : M.Yes(r2)}
  +h3 = {M.right(b2, r3, h2) : M.Yes(r3)}
  +h4 = {M.right(b3, r4, h3) : M.Yes(r4)}
  +h5 = {M.right(b4, r5, h4) : M.Yes(r5)}
  +h6 = {M.right(b5, r6, h5) : M.Yes(r6)}
  +h7 = {M.right(b6, r7, h6) : M.Yes(r7)}
  +h8 = {M.right(b7, r8, h7) : M.Yes(r8)}
  (Y.Leads{True{}, i, k, more}, ((M.left(b1, r2, h), (M.left(b2, r3, h2), (M.left(b3, r4, h3), (M.left(b4, r5, h4), (M.left(b5, r6, h5), (M.left(b6, r7, h6), M.left(b7, r8, h7))))))),
    (M.left(b8, b9, h8), M.right(b8, b9, h8))))

# After d more ticks, and as many as the last belt needs, the print is at fault.
law trail_out:
  for +i: Nat
  for +k: Nat
  for +more: +List<Nat>
  for +far: Nat
  for +d: Nat
  for +n: Nat
  for +ix: Nat
  for +first: Nat
  for +parts: +List<B.Part>
  for +feeds: +List<B.Feed>
  for +x: B.State
  for +en: {Nat.add(d, 1n+n) == 40n : Nat}
  for +ok: M.Yes(ready(parts, feeds, ix, first, far))
  for +h: M.Yes(leading(i, k, more, far, d, n, parts, x))
  M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(d, 1n+far), B.Live{B.Plant{parts, feeds}, x})))

def trail_out(i, k, more, far, d, n, ix, first, parts, feeds, x, en, ok, h):
  +t = Nat.sub(39n, S.waits([first], far, parts))
  +f = List.get(&2, B.Feed, feeds, ix)
  +c1 = Q.evens(parts)
  +c2 = Q.all_raw(feeds)
  +c3 = S.fed_first(f, parts, t, first)
  +c4 = S.due_by(t, Z.rate_at(f))
  +o2 = {M.right(c1, c2 && (c3 && c4), ok) : M.Yes(c2 && (c3 && c4))}
  +o3 = {M.right(c2, c3 && c4, o2) : M.Yes(c3 && c4)}
  Z.days(d, x, [first], far, n, ix, parts, feeds, en, M.left(c1, c2 && (c3 && c4), ok), M.left(c2, c3 && c4, o2), M.left(c3, c4, o3), M.right(c3, c4, o3), lead_dawns(i, k, more, [first], far, d, n, ix, parts, feeds, x, h))
