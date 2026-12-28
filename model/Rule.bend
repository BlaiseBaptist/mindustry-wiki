import Base
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as Rate

# The official law for a silicon print, since 28 December 2026: legal, and it
# keeps its request however unevenly coal and sand arrive, as long as they don't
# fall behind the guaranteed rate (AnySupply.keeps_any).
#
# It takes the place of Law.works, which asks for steady supplies only. The
# proofs that a print runs (FourRuns, TwoRuns), Certain and Top are still about
# Law.works: no print is proved to meet `works` below yet. Limits carry over,
# since a design that meets `works` meets Law.works too (works_steady).

def works_in(+o: L.Order, +q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(L.legal(d, M.split(q, Nat.sub(n, 1n)))) & S.keeps_any(o, q, d, n)

# The blocks update in the file's order.
def works(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  works_in(L.Filed{}, q, d, n)

def by_blocks(+q: Rate.Request, +d: B.Design, +n: Nat, ok: M.Yes(L.legal(d, M.split(q, Nat.sub(n, 1n))))) ->
    M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))):
  M.left(B.legal(d, M.split(q, Nat.sub(n, 1n))),
    L.enough(L.inlets(d), M.Coal{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{})) &&
      L.enough(L.inlets(d), M.Sand{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{})), ok)

# The fact that a design meets the law is asked for twice, since Bend lets a
# proof use it only once: for Law.runs and for Law.keeps.
law works_steady:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for w: works(q, d, n)
  for again: works(q, d, n)
  L.works(q, d, n)

def works_steady(q, d, n, w, again):
  (+ok, h) = w
  (+_, k) = again
  +legal = {by_blocks(q, d, n, ok) : M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n))))}
  (ok, (S.any_runs(L.Filed{}, q, d, n, legal, h), S.any_keeps(L.Filed{}, q, d, n, legal, k)))
