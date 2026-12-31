import Base
import ../../model/Blocks.bend as B
import ../../model/Final.bend as F
import ../../model/Flow.bend as Flow
import ../../model/Law.bend as L
import ../../model/LeakGiven.bend as Gi
import ../../model/LeakSetup.bend as Se
import ../../model/Machine.bend as M
import ../../model/NoTight.bend as No
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule
import ../../model/RuleRooms35.bend as RR
import ../../model/Slope.bend as Sl
import ../../model/Tight.bend as Ti
import ../../model/Top.bend as Top
import ../../model/Yield.bend as Y

# What LeakGiven, NoTight and RuleRooms35 prove, said again in full. This file fails if a law there
# changes.

def official(q: R.Request, d: B.Design, n: Nat) -> Type:
  +a = q
  +b = d
  +c = n
  Rule.works(a, b, c)

def Found(+d: B.Design) -> Type:
  &l: B.Luck -> (&s: Se.Spots -> Se.Setup(d, l, s))

law found:
  for +d: B.Design
  for +q: R.Request
  for +lg: M.Yes(B.legal(d, q))
  for h: Ti.Tighten(d)
  Found(d)

def found(d, q, lg, h):
  Gi.set_up(d, q, lg, h)

law none:
  for +q: R.Request
  for +d: B.Design
  for +n: Nat
  for +want: Y.Wants(q)
  for +pn: M.Yes(Nat.is_lt(0n, n))
  for +al: Flow.All_needed(q, d, n)
  for w: L.works(q, d, n)
  for t: Ti.Tighten(d)
  Empty

def none(q, d, n, want, pn, al, w, t):
  No.no_tight_holds(q)(d)(n)(want)(pn)(al)(w)(t)

law official_three:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  F.Rooms(~Sl.top_limit, official, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s)))

def official_three(a, p, c, s, need):
  RR.rooms_three(a, p, c, s, need)

law official_five:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  F.Rooms(~Sl.top_limit, official, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s)))

def official_five(a, p, c, s, need):
  RR.rooms_five(a, p, c, s, need)

law steady_three:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def steady_three(a, p, c, s, need):
  RR.law_three(a, p, c, s, need)

law steady_five:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def steady_five(a, p, c, s, need):
  RR.law_five(a, p, c, s, need)
