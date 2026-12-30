FINISHED for this session's half: `leak_run` is proved with no open argument. Tight.NoTight itself still needs session cross's half (`set_up`).

# Session leak: the unloader that lets coal and sand out

## What was asked
The target was first Flow.NoLeak. It was changed to Tight.NoTight (claude/bend2-cross 6e617fa), split at one type, `LeakSetup.Setup`:
this session proves what such a print does in time, session cross that such a print has a Setup. The general NoLeak was not proved.

## Proved (model/LeakRun.bend)
    leak_run(q, d, n, l, s, set: LeakSetup.Setup(d, l, s), want: Y.Wants(q), pn: Yes(0 < n),
             al: Flow.All_needed(q, d, n), w: Law.works(q, d, n)) -> Empty
In words: take a design d, a neighbour order l and named places s that meet Setup. If the request needs all smelters of d,
d doesn't meet Law.works for it. The job is d itself with its own rates, nominal timing, blocks in the file's order.
Rule.works implies Law.works (works_steady), so d doesn't meet Rule.works either.

Setup says: smelter i is reached only by unloader k; k passes everything and stands next to outlet belt o, which leads out at v;
every other smelter beside k has at most two other unloaders; k's other neighbours hold nothing; no inlet enters at i or o;
smelters are empty at the start, and k serves o last.

How the proof goes, by file:
- LeakVisit, LeakStep, LeakSelf, LeakLift, LeakLists: what one block's visit can change in another block.
- LeakMate, LeakPair, LeakCook, LeakMates, LeakGroup: a smelter beside k has no silicon ready when k acts.
- LeakPick, LeakTurn, LeakTurns, LeakHollow, LeakStill, LeakQuiet: when k acts, it moves nothing or puts coal or sand on o.
- LeakSpot, LeakOut: that item moves on at each update of o and leaves, which is a fault.
- LeakPour, LeakNight: inlets' items and the change of tick keep all this.
- LeakDay (`drip_ends`): with an item on o, a fault comes within 30 ticks.
- LeakAges (`ages`): for every number of ticks t, a fault some day, or 40 * silicon made <= t * (smelters - 1) + what the print held at first.
- LeakStop: a print that faults delivers nothing. LeakStart: Setup gives the state before the first tick.

`tests/model/leaksetup.bend`: a legal 6x3 print meets Setup, so Setup isn't empty.
`tests/model/leakrun.bend`: that print can't make 3 silicon a second. It is said of any q and d equal to that request and print:
put in directly, the kernel runs out of fuel, since it evaluates the whole law.

## Verdicts
`bend FILE --verdict` printed ALL PROOFS CHECK on the final text of every model/Leak*.bend file (26 of them) and of both tests.
LeakRun and its test take about two minutes each, because Flow.bend is large.

## Copied from other branches
- model/Flow.bend, unchanged, from claude/bend2-cross 6e617fa (for All_needed and makers_need).
- LeakStop.bend repeats the proofs of model/Strips.bend, claude/bend-strips d46f484 (up to fault_ends). That file needs an older Final.bend.
No file that was already under model/ was changed.

## Tested only
Before the proof, about 630,000 random small prints were run (explore/leak). Every one that moved an item through k leaked.

## Open, for session cross
- `set_up`: a legal print that is Tight.Tighten and meets L.works has some l and s with Setup(d, l, s). Then NoTight follows from leak_run.
- claude/bend2-cross a658543 holds Leak files copied from fecc1f6. LeakTurn and LeakOut changed since (`Fronted` now also says that
  belt o is awake), so take all model/Leak* files from this branch again. LeakSetup's types are the same.
