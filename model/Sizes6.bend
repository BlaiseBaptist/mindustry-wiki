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
import ./SizesRooms6.bend as Rs
import ./SizesSeen6.bend as Se
import ./SizesSeen6b.bend as Sb

# Six smelters: more than 7.5 and up to 9 silicon a second in one copy.
#
# All of this is for the blocks of model/Blocks.bend, so for the SMALL power node only. The large node is
# not part of these laws.
#
# Works stands for any law that gives Law.works: Law.works itself, or the official Rule.works.

# ---- 32 tiles, with nothing left open ----

law from_six:
  for -Works: F.Rule()
  for to: F.Stricter(Works)
  Sl.From(Works, 151n, 32n)

def from_six(Works, to):
  Sl.first_as(Works, to, 5n, 151n, 19n, {==}, 5n, {==}, 6n, 7n, [27n, 28n, 29n, 30n, 31n], {==}, {==}, {==}, Se.seen_6(), Se.more_6(), {==})

# ---- 34 tiles, unless one of 96 drawings on 32 tiles works ----

# Open: none of the drawings of left_32 (one on 16x2, 47 on 8x4, and the same turned) works with exactly
# six smelters, all of them needed, for u units or more. From 161 units on (more than 8 silicon a second)
# no print is known. At 160 units there is one that passes long runs, so u = 160 would probably be false.
def No_32(-Works: F.Rule(), +u: Nat) -> Type:
  Sl.None(Works, 6n, u, [32n, 33n], Li.left_32())

law from_six_34:
  for -Works: F.Rule()
  for to: F.Stricter(Works)
  for +u: Nat
  for +hu: D.Yes(Nat.is_le(151n, u))
  for no: No_32(Works, u)
  Sl.From(Works, u, 34n)

def lift(-Works: F.Rule(), +a: Nat, +u: Nat, +hu: D.Yes(Nat.is_le(151n, u)), f: Sl.From(Works, 151n, a)) -> Sl.From(Works, u, a):
  +q => +d => +n => want => pn => lo => w => f(q, d, n, want, pn, A.le_trans(151n, u, Sl.share(q, n), hu, lo), w)

def from_six_34(Works, to, u, hu, no):
  Sl.then_as(Works, to, 5n, u, 19n, {==}, 32n, 2n, {==}, Li.left_32(), Nil{}, 6n, 7n, [32n, 33n], {==}, {==}, {==}, Se.seen_6_32(), Se.more_6_32(), hu, x => lift(Works, 32n, u, hu, from_six(Works, x)),
    no, Sl.none_more_nil(Works, 6n, u, [32n, 33n]))

# ---- 35 tiles, unless one of 50 drawings on 17x2 works as well ----

# Open: none of the drawings of left_34 (21 on 17x2, and the same turned) works with exactly six smelters.
def No_34(-Works: F.Rule(), +u: Nat) -> Type:
  Sl.None(Works, 6n, u, [34n], Li.left_34())

# Open: none of the drawings of more_34 (4 on 17x2, and the same turned) works with seven smelters.
def No_34_more(-Works: F.Rule(), +u: Nat) -> Type:
  Sl.None_more(Works, 6n, u, [34n], Li.more_34())

law from_six_35:
  for -Works: F.Rule()
  for to: F.Stricter(Works)
  for +u: Nat
  for +hu: D.Yes(Nat.is_le(151n, u))
  for no_32: No_32(Works, u)
  for no_34: No_34(Works, u)
  for no_34_more: No_34_more(Works, u)
  Sl.From(Works, u, 35n)

def from_six_35(Works, to, u, hu, no_32, no_34, no_34_more):
  Sl.then_as(Works, to, 5n, u, 19n, {==}, 34n, 1n, {==}, Li.left_34(), Li.more_34(), 6n, 7n, [34n], {==}, {==}, {==}, Sb.seen_6_34(), Sb.more_6_34(), hu, x => from_six_34(Works, x, u, hu, no_32), no_34, no_34_more)

# ---- The official law: what the table has is not beaten ----

# More than 7.5 and up to 7.95 silicon a second: no print beats the 32 tiles. Nothing is open.
law rooms_six:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 6n : Nat}
  for +hi: D.Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 159n))
  RT.Rooms(F.ask(a, p, c, s))

def rooms_six(a, p, c, s, need, hi):
  Rs.six_32(from_six(RR.official, Ro.to_loose()), a, p, c, s, need, hi)

# More than 8 and up to 9: no print beats the 35 tiles, given the three open arguments for the official law.
law rooms_six_35:
  for no_32: No_32(RR.official, 161n)
  for no_34: No_34(RR.official, 161n)
  for no_34_more: No_34_more(RR.official, 161n)
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 6n : Nat}
  for +lo: D.Yes(Nat.is_le(161n, F.units(F.ask(a, p, c, s))))
  for +hi: D.Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 180n))
  RT.Rooms(F.ask(a, p, c, s))

def rooms_six_35(no_32, no_34, no_34_more, a, p, c, s, need, lo, hi):
  Rs.six_from(161n, from_six_35(RR.official, Ro.to_loose(), 161n, {==}, no_32, no_34, no_34_more), a, p, c, s, need, lo, hi)
