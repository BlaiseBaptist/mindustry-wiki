# What the official law says, and what it leaves out

An audit of the laws under [model/](../../model) on commit ebbe1f3. *Proved*: `bend FILE --verdict` printed ALL PROOFS
CHECK. *Tested*: run in our simulator (`explore/sim2`) or in the real v160.9 server (`Run.java`, or sim2's `Compare.java`).

## The plain claim that holds

> For up to 3 silicon a second, no print scores lower, or the same with fewer copies, among prints of silicon smelters,
> power nodes and the distribution blocks of [BLOCKS.md](../../model/BLOCKS.md) that carry their own power node, take every
> item in and give silicon out through distribution blocks of their own, take one item on each belt, aren't sped up from
> outside, and keep up with any supply that is enough, steady or not.

The best are the 4x2 (8 tiles, up to 1.5 a second) and the 2x6 (12 tiles, up to 3).

## The laws in plain English

Rates are fractions. A request is silicon wanted, coal and sand available. The score of n
copies of a box of a tiles is a x n x 1.2^(n-1), lower is better (`Objective.bend`). "Works" below is `Rule.works(q, d, n)`: the design d is legal for one share of n, and in
one copy, from the empty state in the tick after it is built, with the blocks in file order, for every order of every
block's neighbours, every start of the unloaders' counters, both timings (exact, and the game's floats), and every supply
that is at least the guaranteed one, the silicon handed out is never behind the share by more than one fixed number. Each
inlet guarantees its own rate in the design, or what the share still needs beyond the other inlets if that is less. It may
bring anything up to what its block carries, unevenly.

| Law | Says | Only if |
|---|---|---|
| `Rule.works_steady` | what works, works under the older steady law | |
| `RuleNamed.best_one`, `best_two` | the 4x2 (8 tiles) for 0 < w <= 1.5, the 2x6 (12) for 1.5 < w <= 3, one copy: it works, and nothing that works in any number of copies scores lower or the same with fewer copies | coal >= w, sand >= 2w |
| `RuleCertain.certain_one`, `_two`, `files_one`, `_two` | the same without naming the print; the second pair for blueprint files | whole-number form of the same range |
| `RuleCertain3.best_6x3` | the 6x3 (18) for 3 < w <= 4.5 | the same, and `NoLeak` |
| `RuleGenerate.generate_right` | for every request: the answer is a print that works and that nothing beats, cost included, or a proof that nothing works | nothing; the search inside is finite but far too long to run |
| `RuleFiles.generate_right` | the same about files our decoder reads | nothing |
| `RuleLaw.generate`, `every_request` | the shape of `LAWS.generate` for files; for the other requests no file works | something wanted and enough coal and sand; `every_request` nothing |
| `RuleHome.best_of_all` | any answer that works can be improved to one nothing beats | an answer that works |
| `RuleTop.sure`, `top`, `plain` | the table's answer is best, or a gap or a limit | `Run(q)`: the table's print works; `Rooms(q)`: the size limits. Both are arguments, met up to 3 a second in `RuleCertain` |
| `NoCross.rooms_three`, `_four`, `_five` | at least 18, 24, 28 tiles for 3, 4, 5 smelters | `NoLeak`; `Last` for four |
| `Flow.*`, `Rooms3.*` | the size limits step by step, for the older law, so also for this one | as named |
| `LeakRun.leak_run` | a design can't work if a starved smelter stands beside a leaking unloader | `Setup`, a check that evaluates to yes; every smelter needed |
| `Last.last_from` | `Last`, if every one of ten 11x2 drawings is refuted | an argument, `refuted` |

`Best` in `RuleNamed` claims score and copies, **not cost**. A reader who sees "best" will think of cost too: the cost of
the 6x3 and 6x4 that are proved is 192 and 310, and prints of the same size for 185 and 277 are in the table.

## New here: the order of building

`Rule.works` starts from the order of the file, but the game updates blocks in the order they were built. `BuiltUp.works_built`
is the official law for every order of the blocks, belts outside included. Proved, in any number of copies:
`BuiltSmall.one_any_order` (4x2), `two_any_order` (2x6), `BuiltBig.three_any_order` (6x3 of 192), `four_any_order` (6x4 of 310).
`BuiltNamed.best_one_built` and `best_two_built` add that nothing beats the first two. AnyUp's own proofs didn't cover this,
but their bookkeeping never uses the order. *Not* proved: blocks built at different ticks. The model has one clock for all timers, so it
can't even say it (Law.bend, "Not covered"). Tested instead in the real game, `stagger.sh`: see REPORT.md.

## Limits a reader wouldn't guess

Each with the smallest print it leaves out, if one is known. "Costs nothing" means the best print can't change.

**These change the answer**

1. **The node must be in the print** (rule of the task, decided). Outside, a 2x3 of 6 tiles makes 1.5 a second in the real
   game (`prints/k1-2x3-outside-node.json`). The law's best is 8.
2. **Overdrive isn't in the model.** The 2x6 with an overdrive projector and a titanium belt on its outlet makes 4.2 to
   4.47 a second on 16 tiles, where the law's best is 18.
3. **Ports must be distribution blocks of the print.** A smelter fed straight by belts from outside: 2x2, 4 tiles, or
   2x3 with its node, 1.5 a second in the real game (`cases/direct.txt`). DISTRIBUTION.md says so; the law's name doesn't.
4. **One item for each inlet.** With coal and sand mixed on one belt an inverted sorter does all three ports: 2x3, 6 tiles, with
   its node (`cases/mixed.txt`). It holds only at exactly 1 coal to 2 sand: with 1% more coal or less sand it stops for good
   (0 a second after an hour, `cases/mixed-more-coal.txt`). So it breaks the promise about surplus, and leaving it out is fair.
5. **Cost isn't in `Best`**, see above.
6. **Above 10.5 a second: a plain conveyor stands behind an outlet** that is a sorter, gate or unloader. A 7x6 of 42 tiles
   makes 10.35 of 11 with it and 11.0 with a titanium belt. The table has 45.

**These could, but no smaller print is known**

7. One inlet for each item up to 30 a second, and at most 11 a second on a sorter, gate, router, unloader or plastanium conveyor,
   whatever stands outside. It matters when an item needs over 11 a second: sand from 5.5 silicon a second, coal from 11.
   Then sand must arrive by phase conveyor, although a player with titanium belts would take two. Up to 3 a second it costs nothing:
   the smallest smaller boxes, 2x3 and 5x2, leave one free cell beside the node for three ports.
8. Blocks missing from the model: container, vault, incinerator, large node, surge tower, battery, silicon crucible. The game
   wouldn't let them help up to 3 a second, for want of a free cell. An incinerator burns supply, and the law promises only what is
   used. No small print shows a gain, and no search was made with these blocks.
9. Linked mass drivers are refused.
10. Copies are the same print with the same share and their own inlets. A mix of two prints isn't counted: for 1.6 a second
    the claim compares n equal copies. The score doesn't say what a mix would cost.
11. Every neighbour order and counter is demanded, though a player gets one. No smaller print is known that works in some only.
12. Supply and power are there from tick 1, all timers start together. The game loses one tick in 2.8 million to rounding, which is
    why an exact multiple of 1.5 needs the exact timing.
13. "Any file" is any file our decoder reads.

**These cost nothing**

14. Two inlets for one item, own rates [30, 30], 40 used: `Law.enough` accepts [10, 10], half of what's needed, because the exception for
    one low inlet passes the old rate on (Law.bend, `offer`). So a design with those own rates never works. The same layout with own rates
    [30, 10] is legal, and is asked only for each inlet's own rate. In general use [30, ..., 30, rest]. Tests: `both_drop`, `exact_holds`.
15. `AnySupply.suits` asks nothing where an inlet is connected for more than 11 a second and guaranteed less. It asks less of a
    design, so "nothing is better" covers more designs, not fewer. The named prints' proofs don't use the exception.

## Running it

`JAR` is v160.9's server-release.jar, `sim2` the program of `explore/sim2` with the fix for unlinked phase inlets (sim.sh).

    javac -cp $JAR -d C explore/audit/Run.java
    java -cp C:$JAR Run explore/audit/cases/direct.txt 300                            # smelter fed from outside, 1.5
    java -cp C:$JAR Run explore/audit/cases/mixed.txt 3600                            # mixed belt, 1.5; mixed-more-coal: 0
    java -cp C:$JAR Run explore/audit/cases/overdrive.txt 600 overdrive-projector,0,6 # 2x6 with overdrive
    sim2 cases --supply 1 --seconds 10 explore/audit/prints/k1-4x2.json > case.txt    # then
    JAR=$JAR sh explore/audit/stagger.sh case.txt 600 600 1 25                        # 25 random building schedules
    python3 explore/audit/hunt.py sim2 6x3 3 20000 1 4.4                              # random prints
    python3 spoil.py                                                                  # in a scratch copy: writes model/Spoilt*.bend
