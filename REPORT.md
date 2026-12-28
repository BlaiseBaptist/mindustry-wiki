FINISHED - stopped early on instruction; the row theorem is NOT proved
# Compose, continued (claude/bend-compose2)
Final push of this session. Stopped because rule P9 (more blocks) makes rows of 7x2
prints no longer the target, and another session is finishing the general law.
Files: model/Compose.bend, tests/model/compose.bend (the test file is unchanged from
claude/bend-compose, head 4bc7b8c). No @unsafe, no holes, no assumed lemmas.
Each of these printed `ALL PROOFS CHECK` with `$BEND <file> --verdict`:
model/Compose.bend, tests/model/compose.bend, tests/model/pair.bend.

## Proved, from the earlier branch (two sides, whole ticks; unchanged)
    tick_rel, tick_at, alone_rel, run_rel
While `fair_tick` holds, coal, sand and silicon of the whole are the sums of the two
sides (a fault on either side makes the whole deliver 0). The claim without an order
condition is false: kernel-checked example in tests/model/compose.bend, tick 134.
Limit: fair_tick fails at tick 59 in the checked 2-row stack, so this gives no row result.

## Proved here (any number of groups, ONE UPDATE of the loop only)
A list g gives each index its group; group p is a small machine numbered from 0, and
idx(g, p, k) is its k-th index in the whole. New section at the end of Compose.bend:
    update_put(part, c, fire, g, p, w, x) ->
      {putV(g,p,w, M.update(part,c,fire,x)) == M.update(repO(g,p,part), c, fire, put(g,p,w,x))}
    pfill_put(f, level, g, p, w, x) ->
      {putF(g,p,w, P.fill(f,level,x)) == P.fill(ref(g,p,f), level, put(g,p,w,x))}
    visit_eq(g, p, i, co, po, q, c0, fire, w, xc, h, ec, ep) ->
      {M.settle(i, putV(g,p,w, M.update(q,c0,fire,blank(xc)))) == M.visit(co,po,i,fire,w)}
    grp.turn(o, g, PW, mode, O0, fire, ms, p, ps, f, k, <whole's work>, <group's work>,
      eo, hv: Yes(calm_visit(mode, o, List.get(ps,k), fire, xc, ks)), hp, hc, ht, hd, em, hl, hi, ga, tl) ->
      Inv(g, PW, mode, O0, <whole after M.visit of idx(g,p,k)>, <ms, group p after its own M.visit of k>)
Inv: every group has the whole's cells, its own part of both order lists, no wrong or
lost item, and the whole's sold count is the sum of the groups' (sumS).
The modes are the order condition, read off each group alone except `tight`:
- Loose: no belt falls asleep in the tick; any order.
- Frozen: none falls asleep and none wakes; the order comes back unchanged.
- Tight: none wakes, a belt falls asleep only as the last entry of its own group, and
  the whole's order satisfies `tight` (each group's last entries come after all repeats).
Whether this is the exact (weakest) condition is not proved: it is only sufficient.

## Not proved
- The loop, tick and n-tick theorems for many groups. The loop induction was written but
  never checked, so it is not in the file; the feeds and P.tick were not started.
- Any row theorem: nothing here says m 7x2 pairs (or with a 4x2) make k * 1.5/s, for
  Nominal or Float. Exactly 1.5/s under Float would be false (about 1.4999995).

## Useful if someone continues
- Idle belts fall asleep at tick 59, which needs Tight. For `tight` to hold there, list
  all outlet belts after all other tiles, then feeders and sinks, each its own group.
- Computed in the kernel (probe, not in the tests): the row of m pairs compiles for m = 4
  and 18; P.legal passes for m = 4 (7.6 s) and timed out at 110 s for m = 18, because
  Rate.add multiplies denominators. m = 18 is the most that fits in 128 tiles.
- Not re-derived for P9: Ports.bend here still has only the old block list.
