# The cheapest print at the least area

`cheap` goes through all prints of a box with k smelters in the order of their cost and simulates them.
`touch/` is explore/sim2 as a library, plus tiles that aren't decided yet.

    cargo build --release
    cheap lazy K W H HIGH [out.jsonl]     # the main search
    cheap search K W H LOW HIGH [out]     # the older one: list everything, then simulate
    cheap judge FILE...                   # all 42 supply settings, all orders and counters
    cheap sound FILE...                   # the filter against prints that work, with any tiles left open

Variables for `lazy`: `NEED=k` (K smelters, of which k's rate is asked; the others may idle, run slower or have no
power), `ORDER=n` (another placement order), `ALL=1` (everything up to HIGH, not only the cheapest), `STAGES=3`
(short runs only; the finds are judged fully afterwards), `BRUTE=1 LOOSE=1` (no static filter), `NOLEAKS=1`,
`PLAIN=1` (a plain conveyor may be an inlet above 4/s), `NEAR=file FREE=n` (only prints that differ from that one in at
most n tiles), `RANDOM=seed SECONDS=n` (a dive), `THREADS=n`.

## How `lazy` works
A part is a tiling by smelters, the two inlet sides, and for each other tile a type or "open". It is simulated with its
open tiles. The first time a running simulation asks an open tile anything, the run stops and the part is split
by that tile's types; until then the run is the same for all of them. A part that jams, leaks or keeps pausing is refused
with everything it stands for. Unloaders, inlets, links and the neighbours of plastanium conveyors are decided first.
Types that all refuse the asking side stay together. A static flood fill (from explore/sat/small on claude/bend-sat2,
with its repair for plastanium emptied by an unloader) drops parts where not enough smelters can get coal and sand and
get rid of silicon whatever the open tiles become for the money left.

## What it takes for granted
- `sim2`'s rules of the game, Float timing, its feeds (direct, and by belt), titanium outside at outlets from k = 3 on.
- Refusals: one placement order per search, repeated with others (REPORT.md says how many). One order, one supply
  setting that fails is enough, since P11 and P12 ask for all of them.
- "Keeps pausing": more than 10% of a smelter's time lost in ticks 5,000 to 10,000, or more than 1% in the second half
  of 50,000 ticks.
- Power is ideal during the search (that can only let more prints through), and a real node is placed at the end. At least one tile must be free for it.
- Left out because a cheaper print does the same: a block no item gets into, a sorter set to an item that never comes, an
  armored conveyor with nothing at its sides to refuse, a belt that nothing ever leaves (it fills up and stands still),
  two settings of a sorter that treat every arriving item alike (one is tried).
- Mass drivers (375) are too dear. Distributors are included. Coal and sand each have one inlet, as the rules ask for up to k = 10.
