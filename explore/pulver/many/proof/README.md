# Sources of the PulvMany proofs

`chk.sh gen` writes `model/PulvMany*.bend` from the `.src` files here (with `pre.py`), `chk.sh NAME...` also checks the files named with `--verdict`.

Copied unchanged into `model/`: `PyraLine, PyraTable, PyraBelt, PyraSlow, PyraOut, PyraGate, PyraOrder, PyraTurns` from `claude/bend2-pyratite` 436eac09,
`PulvClock, PulvGate, PressRound` from `claude/bend2-pulver` 6c970b08.

For any print with pulverizers in pairs:
- `PulvManySums`: how far the work of m pulverizers behind one titanium belt lags what is asked for. No machine in it, and nothing about how gates share.
- `PulvManyPair`: two pulverizers that share one plain conveyor out: at most one sand is ever kept, and no craft ends on it.
- `PulvManyBelt`: an item adds at most 5 (titanium) or 12 (plain) visits to the wait for room at the entry. `PulvManyLists`: the two belts have that.
- `PulvManyCook.pulverizer_turn`: all that a pulverizer's turn can do. The print has to say only where a sand goes.
- `PulvManyRoll.belt_turn`: all that a belt's turn can do.

For the 4x2 with four pulverizers (`tests/fixtures/banks/pulver/k4-4x2.json`), in the order of the proof:
- `PulvManyFour`: the plant and its states. `PulvManyMade.begins_ready`: the compiled print is that plant, for every order of neighbours.
- `PulvManyTurns, PulvManyOrder`: who still has a turn in this tick. `PulvManyBooks`: how the scrap sums change. `PulvManyState.Good`: all that is known inside a tick.
- `PulvManyOut, PulvManyExits, PulvManyMill, PulvManyMills, PulvManyMove0` to `3`: a pulverizer's turn keeps Good. `PulvManySand, PulvManyScrap, PulvManyTake`: a belt's turn does.
  `PulvManyIdle`: so do the blocks that do nothing. `PulvManyLoop.loop`: so do all turns of a tick.
- `PulvManyFeed`: the supply before the turns. `PulvManyTick.tick_ok`: from the evening of a tick to the next. `PulvManySync`: the clock and what the supply owes.
- `PulvManySold.runs, PulvManyToil.runs`: all ticks, the sand under Nominal and the work under Float timing. `PulvManyNums`: from ticks of work to items a second.
- `PulvManyUp, PulvManyFirst.four_pulverizers`: AnyUp up to 6 sand a second. `PulvManyUse.copies_of_four`: the same in any number of copies, as GenLaw.works.
- `PulvManyNeed.needs_four`: more than 4.5 and up to 6 a second needs four pulverizers. `PulvManyFloor`: what no answer can score below. `PulvManyBest.best_four, file_four`: the best answer and its blueprint file,
  with one open argument, `NoSeven` (no print of 7 tiles does it). `near_four, file_works`: what holds without it.

Copied unchanged for the best answer: `Floor*` and `KilnSize` from `claude/bend2-floor` 16ff6b50, `GenFile, GenFiles, GenPlace` from `t3/finish-bend-proof` 4c045fc3,
`PulvNeed` from `claude/bend2-pulver` ff2a86b6.

`NoSeven`, why it should hold: the box is 7x1 (7 is prime). Four pulverizers must work, a node takes a tile, so two carrying blocks A and B are left. In a row each
touches two tiles, so each has two pulverizers of its own. Scrap has one inlet (P10), say at A. B gets scrap only over a bridge or phase conveyor that starts at A, since
pulverizers hand on sand only, and a linked start gives nothing to its own neighbours. So two of the four never get scrap. In Bend this needs "a machine that never
gets one raw item makes nothing" (FloorFence.no_raw on claude/bend2-floor a1a6190d) and rules for a row. The finder agrees: none of the 138 candidates in
explore/pulver/finder/k4.tsv of claude/bend2-pulver keeps up at 4.5 a second.

Generators: `gen.sh` (mills.py), `loop.py`, `turns.py`, `tick.py`, `all.py` (Sync, Sold, Toil), `made.py`, `up.py` (Nums, Up, First; needs explore/pulver/proof of
`claude/bend2-pulver` as its argument), `lists.py`. After each run `bal.py FILE.src` and then `chk.sh`.
