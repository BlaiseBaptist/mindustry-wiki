import Base
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Final.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Rooms3.bend as R3
import ./Rule.bend as Rule
import ./Slope.bend as Sl
import ./Tight.bend as Ti
import ./Top.bend as Top

# Rooms for three and for five smelters under the official law, Rule.works. The only open argument is
# Tight.NoTight, which follows from Flow.NoLeak but asks less.
#
# official, steady and Rooms are those of model/RuleTop.bend (t3/finish-bend-proof, 4d6286b), said here
# again so that this file doesn't need the proofs of the prints that run.

def official(q: Rate.Request, d: B.Design, n: Nat) -> Type:
  +a = q
  +b = d
  +c = n
  Rule.works(a, b, c)

def Rooms(+q: Rate.Request) -> Type:
  F.Rooms(~Sl.top_limit, official, q, Top.plan(q))

def steady_by(+q: Rate.Request, +d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, M.split(q, Nat.sub(n, 1n)))), h: S.keeps_any(L.Filed{}, q, d, n),
  known: S.keeps_any(L.Filed{}, q, d, n) | (S.keeps_any(L.Filed{}, q, d, n) -> Empty)) -> L.works(q, d, n):
  match known:
    case Inl{k}:
      Rule.works_steady(q, d, n, (ok, h), (ok, k))
    case Inr{no}:
      Empty.absurd(L.works(q, d, n), no(h))

def steady(+q: Rate.Request, +d: B.Design, +n: Nat, w: Rule.works(q, d, n)) -> L.works(q, d, n):
  (+ok, h) = w
  steady_by(q, d, n, ok, h, S.any_decided(q, d, n))

def rooms_over(+q: Rate.Request, rooms: Top.Rooms(q)) -> Rooms(q):
  +k => o => +d => w => rooms(k, o, d, steady(q, d, 1n+k, w))

law rooms_three:
  for leak: Ti.NoTight()
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  Rooms(F.ask(a, p, c, s))

def rooms_three(leak, a, p, c, s, need):
  rooms_over(F.ask(a, p, c, s), R3.three_from(Ti.from_three(leak), a, p, c, s, need))

law rooms_five:
  for leak: Ti.NoTight()
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  Rooms(F.ask(a, p, c, s))

def rooms_five(leak, a, p, c, s, need):
  rooms_over(F.ask(a, p, c, s), R3.five_from(Ti.from_five(leak), a, p, c, s, need))
