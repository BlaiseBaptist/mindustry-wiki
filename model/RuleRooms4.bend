import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Final.bend as F
import ./Flow.bend as W
import ./Handover.bend as H
import ./LastSmall.bend as Sm
import ./Law.bend as L
import ./Machine.bend as M
import ./NoTight.bend as No
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Rate.bend as Rate
import ./Rooms3.bend as R3
import ./RuleRooms3.bend as RR
import ./SharedSize.bend as S
import ./Tight.bend as Ti
import ./Timing.bend as T
import ./Top.bend as Top
import ./Yield.bend as Y

# Rooms for four smelters, with one open argument: LastSmall.Small. It is Flow.Last for prints of at most 23 tiles.
# RuleRooms35.rooms_four asks for Flow.Last itself, which says nothing of the size of the box and so asks too much.

def four_go(last: Sm.Small(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: W.Yes(Nat.is_lt(0n, n)), +big: W.Yes(Nat.is_le(91n, F.units(M.split(q, Nat.sub(n, 1n))))), w: L.works(q, d, n), c: W.Yes(Nat.is_le(24n, PF.area(d))) | W.Yes(Nat.is_lt(PF.area(d), 24n))) -> W.Yes(Nat.is_le(24n, PF.area(d))):
  match c:
    case Inl{y}:
      y
    case Inr{+z0}:
      Ti.limit_go(q, d, n, want, pn, 3n, big, 5n, {==}, S.left_22(), lg => p => s => hk => +m => z => Ti.left_for(d, M.split(q, Nat.sub(n, 1n)), 4n, 13n, {==}, S.upto(5n, 19n), W.spare_4(), S.left_22(), W.spare_4_all(), Ti.tight_4(), lg, p, s, hk, m, z),
        +p => +s => v => W.more_four(q, d, n, p, s, v), No.no_tight_holds, al => v => y => last(q, d, n, want, pn, al, v, y, PF.lt_succ_e(PF.area(d), 23n, z0)), w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d))))

# A print whose share is more than three smelters' has at least 24 tiles.
def from_four(last: Sm.Small()) -> W.From(91n, 24n):
  +q => +d => +n => +want => +pn => +big => w => W.area_as(24n, d, four_go(last, q, d, n, want, pn, big, w, A.le_or_gt(24n, PF.area(d))))

# Under Law.works.
law law_four:
  for last: Sm.Small()
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def law_four(last, a, p, c, s, need):
  R3.four_from(from_four(last), a, p, c, s, need)

# Under Rule.works, the official law.
law rooms_four:
  for last: Sm.Small()
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  RR.Rooms(F.ask(a, p, c, s))

def rooms_four(last, a, p, c, s, need):
  RR.rooms_over(F.ask(a, p, c, s), R3.four_from(from_four(last), a, p, c, s, need))
