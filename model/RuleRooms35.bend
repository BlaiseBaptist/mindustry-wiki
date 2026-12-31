import Base
import ./Final.bend as F
import ./Flow.bend as Flow
import ./NoTight.bend as No
import ./Rate.bend as Rate
import ./Rooms3.bend as R3
import ./RuleRooms3.bend as RR
import ./Tight.bend as Ti
import ./Top.bend as Top

# Rooms for three and for five smelters with no open argument, under Rule.works (the official law) and
# under Law.works. For four smelters Flow.Last is still open.

law rooms_three:
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  RR.Rooms(F.ask(a, p, c, s))

def rooms_three(a, p, c, s, need):
  RR.rooms_three(No.no_tight_holds, a, p, c, s, need)

law rooms_five:
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  RR.Rooms(F.ask(a, p, c, s))

def rooms_five(a, p, c, s, need):
  RR.rooms_five(No.no_tight_holds, a, p, c, s, need)

law law_three:
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def law_three(a, p, c, s, need):
  R3.three_from(Ti.from_three(No.no_tight_holds), a, p, c, s, need)

law law_five:
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def law_five(a, p, c, s, need):
  R3.five_from(Ti.from_five(No.no_tight_holds), a, p, c, s, need)

law rooms_four:
  for last: Flow.Last()
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  RR.Rooms(F.ask(a, p, c, s))

def rooms_four(last, a, p, c, s, need):
  RR.rooms_over(F.ask(a, p, c, s), R3.four_from(Ti.from_four(No.no_tight_holds, last), a, p, c, s, need))
