import Base
import ./BlastChainAny.bend as Any
import ./BlastChainBest.bend as Be
import ./BlastChainBoth.bend as Bo
import ./GenBest.bend as X
import ./GenCopies.bend as C
import ./GenUp.bend as U
import ./Rate.bend as R

# THE BEST ANSWER FOR BLAST COMPOUND THAT MAKES ITS OWN PYRATITE, with nothing left open. w: the
# rate that is asked for, up to 3/4 a second; bs: what there is of coal, lead, sand and
# spore pods. One copy of the 4x3 (12 tiles, tests/fixtures/banks/blast/chain1-4x3.json) works, and no
# design in any number of copies that works scores less, or the same with fewer copies.
law best_chain:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(Bo.ask(w, bs))
  for +le: R.Le(w, R.Rate{3n, 3n})
  X.Best(Bo.ask(w, bs), C.design_of(Be.chain(), Bo.ask(w, bs), 1n), 1n)

def best_chain(w, bs, want, fit, le):
  Be.one_and_one(Any.chain_any(), w, bs, want, fit, le)
