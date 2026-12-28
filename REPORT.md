FINISHED: P8 is defined, decidable and implies P.runs; a quick condition implies it and the 4x2 and 7x2 meet it. For all blocks and every luck a computable condition implies Law.runs. Law.keeps is proved only at listed supply rates, not at all of them.

**Verdicts seen** (`$BEND <file> --verdict`): `model/Timing.bend`, `model/TimingBlocks.bend`, `model/Law.bend` and `tests/model/timing.bend` each printed ALL PROOFS CHECK. The last took 829 s here, close to the 900 s limit in tests/general-proofs.mjs: raise PROOF_TIMEOUT_MS on a slower machine. Its compiled main (40 expectations) was run in parts, and all of them hold.

**Signatures to rely on** (T = Timing, W = TimingBlocks; every one is proved, no @unsafe, holes or assumed lemmas)
- `T.runs8(q, d, n) = P.runs(q, d, n) & T.busy(T.float(d), q, n)`; `T.runs8_decide(q, d, n)`; `T.runs8_runs(q, d, n, claim) : P.runs(q, d, n)`.
- `T.busy_on(~S, ~step, ~dial, s, q, n)`: over every stretch from the start the smelters do 40 full steps of work per silicon asked, within one constant. It names no block (P9). `T.tireless_busy` and `T.busy_tireless`: at 1.5/s per smelter that is "only a bounded number of smelter-ticks is ever lost". `T.steady_tireless` is unchanged.
- `T.cover_tireless(~S, ~step, ~dial, ~paint, ~tidy, ~same, ~swap, ~read, ~again, ~whole, ~sound, c, s, ok)` for any machine with the four laws. `T.quick_runs8(q, d, n, w, c, r, reach, ok) : T.runs8(q, d, n)` for Ports.
- New in Timing, to assemble a proof the kernel can follow: `loops_none`, `loops_go`, `craft_named`, `quick_named`.
- `W.blocks_swap`, `W.blocks_read`, `W.blocks_again`, `W.blocks_whole`: the four laws for `B.step` and `Law.dial`. They hold for every block in Blocks.bend; no block is an exception.
- `W.quick_tireless(x, w, c, ok)`, `W.quick_busy(x, q, n, w, c, reach, ok) : Law.busy(x, q, n)` for any start x.
- `W.quick_runs_runs(o, q, d, n, repss, fs, ok : W.quick_runs(o, q, d, n, repss, fs)) : Law.runs(o, q, d, n)`, for every order o.
- `W.quick_keeps_at(o, q, d, n, ts, ok : W.quick_keeps(o, q, d, n, ts), rs, h)`: what Law.keeps asks at rs, for each rs in the list ts.
- `W.keeps_if(o, q, d, n, all) : Law.keeps(o, q, d, n)` from the same at every rate on offer (not computable).
- `W.keeps_less(o, q, q2, d, d2, n, rs, le, same, claim : W.keeps_at(o, q, d, 1n, rs)) : W.keeps_at(o, q2, d2, n, rs)`: from one copy at q to n copies at any request of at most n times q.
- `W.labouring_busy(x, q, n, i, p, ok) : Law.busy(x, q, n)`: from a Float loop, also where smelters wait.
- Saying no: `W.stops_fails(o, q, d, n, rs, l, i, p, ok) : Law.keeps(o, q, d, n) -> Empty`; `W.misses_runs` and `W.misses_keeps` do the same for Law.runs and Law.keeps from one bad start, by its Nominal or its Float loop. With `proves_fine` they decide one start at one choice of rates once both loops are known.

**Why the P8 statement is right.** A Float smelter that never waits makes 69,905 silicon in 2,796,201 ticks, so "1.5 per second" is false for every print. Work is counted instead: a tick works if the craft clock takes one full step. A pause that recurs, however rarely, passes every constant; one pause does not. More in model/TIMING.md.

**Proved by the kernel:** all of the above, and `single_5_runs8`, `pair_5_runs8`: the 4x2 and 7x2 of Ports.bend meet runs8 with 5 coal and 5 sand per second on offer per inlet.

**Computed** (compiled Bend evaluates the condition; not kernel proofs)
- At exact rates: 4x2, 7x2, 14x2 never wait (Ports). `quick_runs` holds for the 4x2 over all 24 starts the 2x6 (cost 127) over all 4 and the 6x2 over all 4 (Blocks). The 4x2 and 2x6 have the tiles and rates of rows 1 and 2 of model/Table.bend on claude/bend-swap 02110fc.
- `quick_keeps`, every luck: 4x2, 2x6 and 6x2 at a fifth more and at full belts; 4x2 with one belt full and the other exact.
- `stops`: explore/law/k2-cost126.json at 2% more. So its Law.keeps is false.
- Half of the full rate, where smelters wait: each of the 24 starts of the 4x2 (loop of 5,592,400 ticks) and the 4 starts each of the 2x6 and the 6x2 (11,184,800).
- Finding a cover is a search, not trusted. "No cover found" refutes nothing.

**Which requests of a table row this settles.** At full belts: every request the row serves, in any number of copies, for k = 1 and 2 (what Law.keeps asks at those rates). At its own rates (Law.runs): the full rate for one copy, k = 1 and 2, and half of it. Every other request below the full rate is open for Law.runs, and so is every rate in between for Law.keeps. For k = 3 and up nothing is settled. So no `Runs(k, q)` is proved.

**Can Law.keeps be decided for all rates?** Not settled; details in the last section of model/TIMING.md. No short list of rates is enough: k2-cost126 works at some rates between 3 and 3.15 coal/s and jams for ever at others, closely interleaved. I found no proof that it can be decided and none that it can't. Proposal: let the supply be any arrivals that keep up with the use, instead of one constant rate. That is a finite graph.

**P12** is covered by proof, not by sampled orders: every order and counter start gives the same start state as one in a finite, checked list (`W.start_same`). The list is a product over blocks: 24 for the 4x2, 4 for the 2x6 and the 6x2, 576 for the 4x3 and 103,680 for the 6x3 (both not run).

**Real-game results.** All side results agree: stops at 1.6 (plain) and 1.5, 1.6, 3 (titanium); works at 3, 4.5 (plain) and 4.5, 9 (titanium), both tile orders; coal and sand on one belt stops at a tenth more; 7x2 and 14x2 work.
- Not tested: 7x3 k = 3 and 3x9 k = 4 have no fixture.
- To report: plain conveyor at 1.5 coal/s works for 20 minutes, but in a C++ copy of the model (not in the repo) it jams after 44,739,299 ticks, about 207 hours. P8 says for ever, so it is refused; no cover is found.

**Gaps**
1. **P11 / Law.keeps for all rates is not proved for any print.** The rates are infinitely many. Just above exact use the belts fill arbitrarily slowly, so no finite list of runs covers them. `quick_keeps` covers exactly the rates in its list. So no print here has a proof of `Law.works`.
2. At exact rates the covers (about 1,000 states for the 4x2) are too large for the kernel, so those are only computed. No block print has a kernel proof.
3. Requests below the full rate: a loop settles one request at one choice of rates. A computable condition for all of them needs a bound on how far the smelters fall behind. Behind.bend (claude/bend-three 7ea1828) turns such a bound into Law.runs and Law.keeps, but takes the bound as given. My check computes no such bound, so I did not build on it.
4. The 7x2 and 14x2 fixtures use more inlets than P10 allows.
5. The game's source was not read for this; the tick is as given in Ports.bend and Blocks.bend.
6. All timers start together, as Law.bend says.

**Files beyond the task's three**, on the coordinator's instruction: model/TimingBlocks.bend (its `*_dye` lemmas were written by a program), and merges of claude/bend-fable-flow and t3/bend-laws-snapshot (4020251). Blocks.bend and Law.bend are unmodified.
