FINISHED

# Handover: where items can go

Branch `claude/bend-handover`, with the snapshot 4020251 merged. `model/Law.bend`, `model/Blocks.bend` and `tests/model/law.bend` are the snapshot's, unchanged.
New: `model/Handover.bend`, `tests/model/handover.bend`. No @unsafe, hole or assumed lemma; no law takes another session's result as an argument.

`--verdict` after the merge printed `ALL PROOFS CHECK` for each of `model/Handover.bend`, `tests/model/handover.bend`, `model/Law.bend`, `model/Blocks.bend`, `tests/model/law.bend`, `tests/model/blocks.bend`.
`model/Best.bend` (not mine) printed `SOME PROOFS FAIL`, as it did before the merge, so `fed_enough` states its `Enough` afresh.

## Laws (proved in Bend; H = Handover, B = Blocks, L = Law, M = Machine)
Marks say per block (per lane of a junction) which items may ever stand there and whether silicon there is stuck. `certifies(x, ms)` is a Bool: the start fits the marks, and no feed, handover, unloading or craft leads out of them. It is the step relation, as a closure test.

    marks(x: B.Live) -> +List<Mark>      # found by search, then checked by certifies
    makers(+d: B.Design) -> Nat          # smelters with power, coal and sand marked, silicon not stuck
    certified(+d) = certifies(B.init(B.job(d)), marks(B.init(B.job(d))))
    reachable(+d: B.Design) -> Bool      # not certified(d), or makers(d) > 0
    fed_enough(+q, +d, +n) -> Bool       # not certified(d), or num * 40 <= den * n * makers(d), num/den = silicon wanted a tick
    works_reachable(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n), +want: Wanted(q)) -> M.Yes(reachable(d))
    works_fed_enough(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n)) -> M.Yes(fed_enough(q, d, n))
    works_ample(+q, +d, +n, w: L.works(q, d, n), +ms: +List<Mark>, +ok: M.Yes(certifies(B.init(B.job(d)), ms)))
      -> M.Yes(ample(Rate.per_tick(T.wanted_of(q)), n, makers_in(B.init(B.job(d)), ms)))
    job_marked(+j: B.Job, +ms: +List<Mark>, +n: Nat, +ok: M.Yes(certifies(B.init(j), ms))) -> Marked(C.run(~B.Live, ~B.step, n, B.init(j)), ms)

`job_marked` is for any job: either timing, every luck. The `works_*` laws use only the Nominal run without luck; dropping a design needs no more.
Refusals, for any cells: `refuses`, `head_on`, `armored_side`, `unlinked`, `link_side`, `no_silicon`, `unloader_takes_nothing`, `node_takes_nothing`, each giving `Refused(parts, cells, me, part, cell, dir, f, item)`, that is `B.accepts(3n, ..) == False{}`.
`parts_local(ts, +k, +places, +timing, +on, +orders) -> M.Yes(all_local(B.parts(ts, k, places, timing, on, orders), ts, places))`: blocks are wired only to blocks that touch them.

Computed by the kernel: 4x2 is certified with 1 maker, also under Float; it fails `reachable` with no sand, no outlet or no power. Only run: all 16 designs of `tests/model/law.bend` are certified, and the filed k-smelter prints (k = 1 to 10) give exactly k makers.

## The facts the searches use
| fact | status |
|---|---|
| Items move only to a touching block, along a link, or through at most two sorters or gates in a row | proved (`job_marked`, `parts_local`); touching is not proved for plastanium's own wiring |
| A node holds and passes nothing; an unloader accepts nothing | proved |
| A smelter takes no silicon and hands out only silicon; only unloaders take its coal and sand | proved |
| A conveyor refuses head-on and gives only to its front; an armored one takes from a side only from a conveyor | proved |
| Junction straight on; sorter and gate directions; router to every side | proved, as the most they can do |
| Linked bridge: gives only along its link, refuses from the link's side. Unlinked end: takes only from links, gives to no side a link comes in from | proved |
| Every needed smelter gets coal and sand from inlets and its silicon can leave | proved as a count: n copies need n * makers(d) large enough. Per smelter: without a mark for coal it never holds coal |
| port_search: an unloader takes only from smelters | false: also from plastanium that is not loading (`B.gives_at`). explore/sat/small has this right |
| port_search: an inlet up to 11/s is never a bridge end, so an unlinked end can only be the outlet | false: `p_bridge_end` and `bridged` are legal, fed by a bridge outside |
| port_search: an inlet above 11/s is a phase conveyor end | false: a linked phase conveyor is legal too (`quick_legal`) |
| FloorSmall `routed`: with three movers, items go to each running smelter by touching tiles | open, doubtful: in `bridged` (6x2) coal comes by link, no touching route. It makes 90 in 3600 ticks under Nominal, then 0 under Float (run only), so it doesn't work |
| Coal or sand surely gets out at some outlets (`leaks`, `pumps`, `supplied`; bridge end or unloader as outlet) | open: needs a proof that items do arrive |
| FLOOR.md `helped` (a running smelter has a block that hands it items beside it) | follows on paper from the rows above; not stated in Bend |
| FLOOR.md `served` (more sand than it takes back), `ported`, `lit`, `limited` | open here: rates, the port rules and power, not handovers |

So port_search's "none" results don't cover those three kinds of print. I didn't rerun it.

## Gaps
- `certified(d)` is not proved for every d. Where it fails, `reachable` and `fed_enough` are True and exclude nothing: safe, but weaker.
- A chain is given as marks closed under steps, not as a list of blocks. That `marks` finds the least marks is not proved.
- Marks are computed per job. That marks for one luck hold for every luck is not proved; `job_marked` needs `certifies` for each.
- The laws bound the number of makers; they don't say that a design with enough of them works.
