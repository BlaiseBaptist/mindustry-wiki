import Base
import ./Final.bend as F
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenCrowd.bend as Cr
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./KilnAny.bend as Any
import ./KilnBest.bend as Best
import ./Machine.bend as M
import ./Rate.bend as R

# The best metaglass print (KilnBest) pasted: it still works, among any other blocks
# and with all links that the game adds. No open argument. The example to copy for
# another recipe: powered and paste_ok are calculations, the rest is what best_print
# gave.

def second(-A: Type, -B: Type, z: A & B) -> A:
  (a, b) = z
  a

def works_of(+q: L.Request, +d: G.Design, +n: Nat, k: X.Best(q, d, n)) -> L.works(q, d, n):
  (pos, rest) = k
  second(L.works(q, d, n), X.Floor(q, F.Plan{X.area(d), n}), rest)

law kiln_pasted:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(Best.ask(w, bs))
  for +le: R.Le(w, Best.one())
  Cr.works_pasted(Best.ask(w, bs), C.design_of(Any.chosen(), Best.ask(w, bs), 1n), 1n)

def kiln_pasted(w, bs, want, fit, le):
  +q = Best.ask(w, bs)
  +d = C.design_of(Any.chosen(), q, 1n)
  Cr.pasted_print(q, d, 1n, {==}, {==}, works_of(q, d, 1n, Best.one_kiln(w, bs, want, fit, le)))
