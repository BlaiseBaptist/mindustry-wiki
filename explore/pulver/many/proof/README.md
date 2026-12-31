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

Generators: `gen.sh` (mills.py), `loop.py`, `turns.py`, `tick.py`, `all.py` (Sync, Sold, Toil), `made.py`, `up.py` (Nums, Up, First; needs explore/pulver/proof of
`claude/bend2-pulver` as its argument), `lists.py`. After each run `bal.py FILE.src` and then `chk.sh`.
