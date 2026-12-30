import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./Law.bend as L
import ./Rate.bend as R
import ./RuleRooms3.bend as RR
import ./RuleTop.bend as RT
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesLimit.bend as Sl
import ./SizesLists.bend as Li
import ./SizesRooms.bend as Ro
import ./SizesRooms7.bend as Rs
import ./SizesSeen7.bend as Se
import ./SizesSeen7b.bend as Sb
import ./SizesSeen7c.bend as Sc

# Seven smelters: more than 9 and up to 10.5 silicon a second in one copy.
#
# All of this is for the blocks of model/Blocks.bend, so for the SMALL power node only. The large node is
# not part of these laws.
#
# Works stands for any law that gives Law.works: Law.works itself, or the official Rule.works.

# ---- 36 tiles, with nothing left open ----

law from_seven:
  for -Works: F.Rule()
  for to: F.Stricter(Works)
  Sl.From(Works, 181n, 36n)

def from_seven(Works, to):
  Sl.first_as(Works, to, 6n, 181n, 19n, {==}, 5n, {==}, 7n, 8n, [31n, 32n, 33n, 34n, 35n], {==}, {==}, {==}, Se.seen_7(), Se.more_7(), {==})

# ---- 40 tiles, unless one of 92 drawings on 36 tiles works ----

# Open: none of the drawings of left_36 (32 on 9x4, the same turned, and 28 on 6x6) works with exactly
# seven smelters, all of them needed.
def No_36(-Works: F.Rule()) -> Type:
  Sl.None(Works, 7n, 181n, [36n], Li.left_36())

law from_seven_40:
  for -Works: F.Rule()
  for to: F.Stricter(Works)
  for no: No_36(Works)
  Sl.From(Works, 181n, 40n)

def from_seven_40(Works, to, no):
  Sl.then_as(Works, to, 6n, 181n, 19n, {==}, 37n, 3n, {==}, Nil{}, Nil{}, 7n, 8n, [37n, 38n, 39n], {==}, {==}, {==}, Sc.seen_7_38(), Sc.more_7_38(), {==},
    x => Sl.then_as(Works, x, 6n, 181n, 19n, {==}, 36n, 1n, {==}, Li.left_36(), Nil{}, 7n, 8n, [36n], {==}, {==}, {==}, Sb.seen_7_36(), Sb.more_7_36(), {==}, y => from_seven(Works, y), no, Sl.none_more_nil(Works, 7n, 181n, [36n])),
    Sl.none_nil(Works, 7n, 181n, [37n, 38n, 39n]), Sl.none_more_nil(Works, 7n, 181n, [37n, 38n, 39n]))

# ---- The official law: no print beats the 40 tiles of the table ----

law rooms_seven:
  for no: No_36(RR.official)
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 7n : Nat}
  RT.Rooms(F.ask(a, p, c, s))

def rooms_seven(no, a, p, c, s, need):
  Rs.seven_from(from_seven_40(RR.official, Ro.to_loose(), no), a, p, c, s, need)
