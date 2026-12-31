import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./Machine.bend as M
import ./RandLaw.bend as L
import ./RandMixedOne.bend as One
import ./RandOne.bend as O
import ./RandRecipes.bend as Rs
import ./RandSize.bend as Z
import ./Rate.bend as R

# The best answer for one machine. The score is GenBest's: tiles times copies times
# 1.2^(copies - 1), then fewer copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# p in n copies serves a, and nothing that serves a scores lower, or the same with fewer
# copies.
def Best(+a: L.Ask, +p: L.Plan, +n: Nat) -> Type:
  Yes(Nat.is_lt(0n, n)) & (L.works(a, p, n) & (@+e:L.Plan -> @+c:Nat -> Yes(Nat.is_lt(0n, c)) -> L.works(a, e, c) -> F.Beats(F.Plan{Z.area(p), n}, F.Plan{Z.area(e), c})))

def separators(+goal: Maybe<&2, Nat>, +want: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>) -> L.Ask:
  L.Ask{Rs.separating(), [Rs.separator_mix()], Rs.separator_drinks(), goal, want, bs, there}

def disassemblers(+goal: Maybe<&2, Nat>, +want: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>) -> L.Ask:
  L.Ask{Rs.disassembling(), [Rs.disassembler_mix()], Rs.disassembler_drinks(), goal, want, bs, there}

def legal_of(-X: Data, -Y: Type, z: X & Y) -> X:
  (x, y) = z
  x

# One copy of the least number of tiles s beats all that have s tiles or more.
def least(+s: Nat, +b: Nat, c: Nat, pc: Yes(Nat.is_lt(0n, c)), h: Yes(Nat.is_le(s, b))) -> F.Beats(F.Plan{s, 1n}, F.Plan{b, c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{s, 1n}, F.Plan{b, 0n}), M.clash(pc))
    case 1n++k:
      F.beats_trans(F.Plan{s, 1n}, F.Plan{s, 1n+k}, F.Plan{b, 1n+k}, F.more(s, 1n, 1n+k, A.zero_le(k)), F.bigger(s, b, 1n+k, h))

# A print of 8 tiles that serves a request for separators is the best answer to it.
law eight_best:
  for +goal: Maybe<&2, Nat>
  for +want: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +p: L.Plan
  for +size: {Z.area(p) == 8n : Nat}
  for w: L.works(separators(goal, want, bs, there), p, 1n)
  Best(separators(goal, want, bs, there), p, 1n)

def eight_best(goal, want, bs, there, p, size, w):
  ({==}, (w, +e => +c => pc => h => %Equal.sym(Nat, Z.area(p), 8n, size) : F.Beats(F.Plan{_, 1n}, F.Plan{Z.area(e), c})
    least(8n, Z.area(e), c, pc, Z.eight(goal, want, bs, there, e, c, legal_of(Yes(L.legal(separators(goal, want, bs, there), e, c)), L.keeps(separators(goal, want, bs, there), e, c), h)))))

# The same for disassemblers and 12 tiles.
law twelve_best:
  for +goal: Maybe<&2, Nat>
  for +want: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +p: L.Plan
  for +size: {Z.area(p) == 12n : Nat}
  for w: L.works(disassemblers(goal, want, bs, there), p, 1n)
  Best(disassemblers(goal, want, bs, there), p, 1n)

def twelve_best(goal, want, bs, there, p, size, w):
  ({==}, (w, +e => +c => pc => h => %Equal.sym(Nat, Z.area(p), 12n, size) : F.Beats(F.Plan{_, 1n}, F.Plan{Z.area(e), c})
    least(12n, Z.area(e), c, pc, Z.twelve(goal, want, bs, there, e, c, legal_of(Yes(L.legal(disassemblers(goal, want, bs, there), e, c)), L.keeps(disassemblers(goal, want, bs, there), e, c), h)))))

# ONE SEPARATOR AT FULL SPEED, OUTLETS MIXED: the 4x2 is the best print there is.
law mixed_best:
  Best(O.ask(None{}), One.plan(), 1n)

def mixed_best():
  eight_best(None{}, R.Rate{12n, 6n}, [], [R.Rate{4n, 0n}], One.plan(), {==}, One.mixed_one())
