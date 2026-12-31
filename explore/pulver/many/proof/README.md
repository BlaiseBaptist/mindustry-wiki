# Sources of the PulvMany proofs

`chk.sh gen` writes `model/PulvMany*.bend` from the `.src` files here (with `pre.py`), `chk.sh NAME...` also checks the files named with `--verdict`.

Copied unchanged into `model/`: `PyraLine, PyraTable, PyraBelt, PyraSlow, PyraOut, PyraGate, PyraOrder, PyraTurns` from `claude/bend2-pyratite` 436eac09,
`PulvClock, PressRound` from `claude/bend2-pulver` 6c970b08.

For any print with pulverizers in pairs:
- `PulvManySums`: how far the work of m pulverizers behind one titanium belt lags what is asked for. No machine in it, and nothing about how gates share.
- `PulvManyPair`: two pulverizers that share one plain conveyor out: at most one sand is ever kept, and no craft ends on it.
- `PulvManyBelt`: an item adds at most 5 (titanium) or 12 (plain) visits to the wait for room at the entry. `PulvManyLists`: the two belts have that.
- `PulvManyCook.pulverizer_turn`: all that a pulverizer's turn can do. The print has to say only where a sand goes.
- `PulvManyRoll.belt_turn`: all that a belt's turn can do.
