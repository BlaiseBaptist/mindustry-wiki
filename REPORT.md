# Compose (claude/bend-compose) - handed over, not final

Files: model/Compose.bend, tests/model/compose.bend. Branch merged with
t3/bend-laws-snapshot 8e0130c so that it imports model/Ports.bend.
`$BEND model/Compose.bend --verdict` printed `ALL PROOFS CHECK` (5 s).
No @unsafe, no holes, no assumed lemmas.

## Proved (kernel-checked), stated for Ports.tick
A side is a mask g : List<Bool> plus p : Bool. Index i is on side bit i of g
(missing bits count as False). A feed goes with the side of the belt it
fills; a feed with no belt goes with side False. kfeeds(g, p, fs) and
klevels(g, p, fs, ls) are a side's feeds and backlogs. alone(g, p, fs, s) is
the same cells, keep(g, p, order), klevels, clock and fault.

    tick_rel(parts, fs, g, s, a, b, H: GRel(g, fs, s, a, b),
      fair: Yes(fair_tick(parts, fs, g, s)),
      ct: Yes(closed(g, True, parts)), cf: Yes(closed(g, False, parts)))
      -> TickRel(g, fs, P.tick(Plant{parts, fs}, s),
           P.tick(Plant{parts, kfeeds(g, True, fs)}, a), P.tick(Plant{parts, kfeeds(g, False, fs)}, b))
    tick_at(n, parts, fs, g, s, a, b, H, fair: Yes(fair_n(1+n, parts, fs, g, s)), ct, cf)
      -> TickRel at tick n (after tick_n(n, ...) on all three)
    alone_rel(g, fs, s) -> GRel(g, fs, s, alone(g, True, fs, s), alone(g, False, fs, s))
    run_rel(...)  the same for one M.run (the update loop)

GRel: each side has the whole's cells where it is, keep(g, p, order), its
feeds' backlogs, the same clock, and fault_whole == fault_a || fault_b.
TickRel: GRel again after the tick; coal == plus(coal_a, coal_b); sand ==
plus(sand_a, sand_b); silicon == deliver(fault_whole', silicon_a + silicon_b).
So silicon adds up unless a side faults; a fault in either side zeroes the
whole (fault_whole' == fault_a' || fault_b'). closed: no belt or smelter of a
side has an exit into the other side. fair_tick is computed on the whole
alone. Each time a belt of side p falls asleep with T still to update, it
requires keep(g, p, swap T) == swap(keep(g, p, T)) and
keep(g, not p, swap T) == keep(g, not p, T). It also requires the loop to end
before its fuel. This is exactly when the shared order keeps each side's own
order. Sides can nest (apply the theorem again inside a side), but no k-row
corollary is written.

## The unconditional claim is false (kernel-checked in tests/model/compose.bend)
Parts: the 4x2 print plus a lone belt 4 that nothing feeds. Order
[1,4,0,2,3]. Ticks 0..58 are fair, and tick_at(58) is applied there. At
tick 59 belt 4 falls asleep and swaps the outlet belt ahead of the smelter.
At tick 134 the whole delivers 1 silicon and the sides alone deliver 0 + 0;
side True delivers its 1 at tick 135. Computed natively: over all 120 orders,
24 differ, all with belt 4 in the first two places.
Verdict on the tests: an earlier run printed ALL PROOFS CHECK for every fact
except the stack instance `stack_58` ("out of fuel" in the kernel). It was cut
to `stack_10`, and that last run was still going when this was pushed: the
current file is NOT yet verified. Run `$BEND tests/model/compose.bend
--verdict`. If stack_10 also runs out of fuel, delete it.

## Gap that matters for "a stack of k rows needs one row's proof"
In a compiled legal 2-row stack (tests: `stack`, 16 parts), fair holds for
ticks 0..58 (kernel). At tick 59 the feeder belts and the idle outlet belts
fall asleep and the last entry (the upper sink) moves, so fair fails. It
fails at that one tick only, in 2000 ticks. Native computation shows the
counters still add up every tick for 2000 ticks (computed, not proved). Not
done: a relation that holds up to the positions of inert entries (sinks,
asleep feeders). Simply ignoring sinks does not work, because a row alone
swaps its own sink; the condition would have to look at the sides' own runs.
Also not proved: relabelling, i.e. that a side run within the big index space
equals the row compiled alone (P.init of the row design).

## What I was about to try
1. Finish the tests verdict (above).
2. A weaker fairness condition modulo inert entries (Fixed parts, never-fed
   Wall belts), checked on all three runs.
3. A relabelling lemma for the k-row corollary.
