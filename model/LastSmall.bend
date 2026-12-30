import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./NoCross.bend as N
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./Timing.bend as T
import ./Yield.bend as Y
import ./Final.bend as F

# The last case with its size. Flow.Last asks that no design with one of ten drawings works if it needs its four
# smelters. A drawing is only where the smelters stand: it says nothing of the box, which may be 11 x 6, so that is
# more than the limit needs. Small asks it for an area of at most 23, and the limit still follows (from_four).

def Small() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> W.Yes(Nat.is_lt(0n, n)) -> W.All_needed(q, d, n) -> L.works(q, d, n) -> W.Yes(S.listed(S.left_22(), S.drawing_of(d))) -> W.Yes(Nat.is_le(PF.area(d), 23n)) -> Empty

def four_go(leak: W.NoLeak(), last: Small(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +big: W.Yes(Nat.is_le(91n, F.units(M.split(q, Nat.sub(n, 1n))))), w: L.works(q, d, n), c: W.Yes(Nat.is_le(24n, PF.area(d))) | W.Yes(Nat.is_lt(PF.area(d), 24n))) -> W.Yes(Nat.is_le(24n, PF.area(d))):
  match c:
    case Inl{y}:
      y
    case Inr{+z0}:
      N.limit_go(q, d, n, want, pn, 3n, big, 5n, {==}, S.left_22(), lg => p => s => hk => +m => z => N.left_for(d, M.split(q, Nat.sub(n, 1n)), 4n, 13n, {==}, S.upto(5n, 19n), W.spare_4(), S.left_22(), W.spare_4_all(), W.spare_4_shut(), lg, p, s, hk, m, z),
        +p => +s => v => W.more_four(q, d, n, p, s, v), leak, al => v => y => last(q, d, n, want, pn, al, v, y, PF.lt_succ_e(PF.area(d), 23n, z0)), w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d))))

# NoCross.from_four with Small in place of Flow.Last.
def from_four(leak: W.NoLeak(), last: Small()) -> W.From(91n, 24n):
  +q => +d => +n => +want => +pn => +big => w => W.area_as(24n, d, four_go(leak, last, q, d, n, want, pn, big, w, A.le_or_gt(24n, PF.area(d))))
