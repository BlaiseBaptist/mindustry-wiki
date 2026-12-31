import Base
import ../../model/Blocks.bend as B
import ../../model/Chain.bend as C
import ../../model/ChainLoad.bend as CL
import ../../model/Flow.bend as Fl
import ../../model/LastColumns.bend as Co
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/OneInlet.bend as OI
import ../../model/PortFacts.bend as PF
import ../../model/Rate.bend as Rate
import ../../model/SharedSize.bend as S
import ../../model/TapGiven.bend as TG
import ../../model/Yield.bend as Y

# What model/LastColumns.bend proves, said again in full. This file fails if a law there changes.

law left:
  for strip: Co.Strip()
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> Fl.All_needed(q, d, n) -> M.Yes(S.listed(S.left_22(), S.drawing_of(d))) -> M.Yes(Nat.is_le(PF.area(d), 23n)) ->
    M.Yes(OI.single(d)) -> M.Yes(Bool.not(C.crossed(d))) -> {TG.tapped(d) == False{} : Bool} -> CL.Worked(q, d, n) -> L.works(q, d, n) -> Empty

def left(strip):
  Co.left_from(strip)

# A claim stronger than L.works: here for the design and for a second one. What refutes it on the strip refutes it.
law stronger:
  for +q: Rate.Request
  for +d: B.Design
  for +e: B.Design
  for +n: Nat
  for +want: Y.Wants(q)
  for +pn: M.Yes(Nat.is_lt(0n, n))
  for +al: Fl.All_needed(q, d, n)
  for +ls: M.Yes(S.listed(S.left_22(), S.drawing_of(d)))
  for +size: M.Yes(Nat.is_le(PF.area(d), 23n))
  for +one: M.Yes(OI.single(d))
  for +nc: M.Yes(Bool.not(C.crossed(d)))
  for +nt: {TG.tapped(d) == False{} : Bool}
  for +wd: CL.Worked(q, d, n)
  for no: Co.OnStrip(d) -> (L.works(q, d, n) & L.works(q, e, n)) -> Empty
  for both: L.works(q, d, n) & L.works(q, e, n)
  Empty

def first(-a: Type, -b: Type, p: a & b) -> a:
  (x, y) = p
  x

def stronger(q, d, e, n, want, pn, al, ls, size, one, nc, nt, wd, no, both):
  Co.refuted(q, d, n, want, pn, al, ls, size, one, nc, nt, wd, L.works(q, d, n) & L.works(q, e, n), p => first(L.works(q, d, n), L.works(q, e, n), p), no, both)
