import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./PyraOut.bend as Ou
import ./Timing.bend as T
import ./WeaverPair.bend as Pa

# What the weavers of the 4x3 of WeaverPair.bend take of what the three belts offer.
# Written by explore/phase/gen_pair.py.

# The first one if it has room, else the second.
def either(one: Bool, two: Bool, v: G.Work, w: G.Work) -> Maybe<&2, G.Work>:
  match one:
    case True{}:
      Some{v}
    case False{}:
      On.gave(two, w)

def offer_6(a0: Nat, a1: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +lb: Li.Pos, +lbw: U32, +lbn: Nat, +sb: Li.Pos, +sbw: U32, +sbn: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) ->
    {Li.offer(0n, Pa.parts(tm, late, ca, cb), t, On.lane(6n, 3n, Game.South{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)) == either(Nat.is_lt(a0, 30n), Nat.is_lt(a1, 30n), Pa.work(Pa.Mx{1n+a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{1n+a1, s1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)) : Maybe<&2, G.Work>}:
  match a0 a1:
    case 0n +a1:
      {==}
    case 1n +a1:
      {==}
    case 2n +a1:
      {==}
    case 3n +a1:
      {==}
    case 4n +a1:
      {==}
    case 5n +a1:
      {==}
    case 6n +a1:
      {==}
    case 7n +a1:
      {==}
    case 8n +a1:
      {==}
    case 9n +a1:
      {==}
    case 10n +a1:
      {==}
    case 11n +a1:
      {==}
    case 12n +a1:
      {==}
    case 13n +a1:
      {==}
    case 14n +a1:
      {==}
    case 15n +a1:
      {==}
    case 16n +a1:
      {==}
    case 17n +a1:
      {==}
    case 18n +a1:
      {==}
    case 19n +a1:
      {==}
    case 20n +a1:
      {==}
    case 21n +a1:
      {==}
    case 22n +a1:
      {==}
    case 23n +a1:
      {==}
    case 24n +a1:
      {==}
    case 25n +a1:
      {==}
    case 26n +a1:
      {==}
    case 27n +a1:
      {==}
    case 28n +a1:
      {==}
    case 29n +a1:
      {==}
    case 30n 0n:
      {==}
    case 30n 1n:
      {==}
    case 30n 2n:
      {==}
    case 30n 3n:
      {==}
    case 30n 4n:
      {==}
    case 30n 5n:
      {==}
    case 30n 6n:
      {==}
    case 30n 7n:
      {==}
    case 30n 8n:
      {==}
    case 30n 9n:
      {==}
    case 30n 10n:
      {==}
    case 30n 11n:
      {==}
    case 30n 12n:
      {==}
    case 30n 13n:
      {==}
    case 30n 14n:
      {==}
    case 30n 15n:
      {==}
    case 30n 16n:
      {==}
    case 30n 17n:
      {==}
    case 30n 18n:
      {==}
    case 30n 19n:
      {==}
    case 30n 20n:
      {==}
    case 30n 21n:
      {==}
    case 30n 22n:
      {==}
    case 30n 23n:
      {==}
    case 30n 24n:
      {==}
    case 30n 25n:
      {==}
    case 30n 26n:
      {==}
    case 30n 27n:
      {==}
    case 30n 28n:
      {==}
    case 30n 29n:
      {==}
    case 30n 30n:
      {==}
    case 30n 31n++k:
      {==}
    case 31n++j 0n:
      {==}
    case 31n++j 1n:
      {==}
    case 31n++j 2n:
      {==}
    case 31n++j 3n:
      {==}
    case 31n++j 4n:
      {==}
    case 31n++j 5n:
      {==}
    case 31n++j 6n:
      {==}
    case 31n++j 7n:
      {==}
    case 31n++j 8n:
      {==}
    case 31n++j 9n:
      {==}
    case 31n++j 10n:
      {==}
    case 31n++j 11n:
      {==}
    case 31n++j 12n:
      {==}
    case 31n++j 13n:
      {==}
    case 31n++j 14n:
      {==}
    case 31n++j 15n:
      {==}
    case 31n++j 16n:
      {==}
    case 31n++j 17n:
      {==}
    case 31n++j 18n:
      {==}
    case 31n++j 19n:
      {==}
    case 31n++j 20n:
      {==}
    case 31n++j 21n:
      {==}
    case 31n++j 22n:
      {==}
    case 31n++j 23n:
      {==}
    case 31n++j 24n:
      {==}
    case 31n++j 25n:
      {==}
    case 31n++j 26n:
      {==}
    case 31n++j 27n:
      {==}
    case 31n++j 28n:
      {==}
    case 31n++j 29n:
      {==}
    case 31n++j 30n:
      {==}
    case 31n++j 31n++k:
      {==}

def offer_7(s1: Nat, s0: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +lb: Li.Pos, +lbw: U32, +lbn: Nat, +sb: Li.Pos, +sbw: U32, +sbn: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) ->
    {Li.offer(1n, Pa.parts(tm, late, ca, cb), t, On.lane(7n, 4n, Game.South{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)) == either(Nat.is_lt(s1, 30n), Nat.is_lt(s0, 30n), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, 1n+s1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold), Pa.work(Pa.Mx{a0, 1n+s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)) : Maybe<&2, G.Work>}:
  match s1 s0:
    case 0n +s0:
      {==}
    case 1n +s0:
      {==}
    case 2n +s0:
      {==}
    case 3n +s0:
      {==}
    case 4n +s0:
      {==}
    case 5n +s0:
      {==}
    case 6n +s0:
      {==}
    case 7n +s0:
      {==}
    case 8n +s0:
      {==}
    case 9n +s0:
      {==}
    case 10n +s0:
      {==}
    case 11n +s0:
      {==}
    case 12n +s0:
      {==}
    case 13n +s0:
      {==}
    case 14n +s0:
      {==}
    case 15n +s0:
      {==}
    case 16n +s0:
      {==}
    case 17n +s0:
      {==}
    case 18n +s0:
      {==}
    case 19n +s0:
      {==}
    case 20n +s0:
      {==}
    case 21n +s0:
      {==}
    case 22n +s0:
      {==}
    case 23n +s0:
      {==}
    case 24n +s0:
      {==}
    case 25n +s0:
      {==}
    case 26n +s0:
      {==}
    case 27n +s0:
      {==}
    case 28n +s0:
      {==}
    case 29n +s0:
      {==}
    case 30n 0n:
      {==}
    case 30n 1n:
      {==}
    case 30n 2n:
      {==}
    case 30n 3n:
      {==}
    case 30n 4n:
      {==}
    case 30n 5n:
      {==}
    case 30n 6n:
      {==}
    case 30n 7n:
      {==}
    case 30n 8n:
      {==}
    case 30n 9n:
      {==}
    case 30n 10n:
      {==}
    case 30n 11n:
      {==}
    case 30n 12n:
      {==}
    case 30n 13n:
      {==}
    case 30n 14n:
      {==}
    case 30n 15n:
      {==}
    case 30n 16n:
      {==}
    case 30n 17n:
      {==}
    case 30n 18n:
      {==}
    case 30n 19n:
      {==}
    case 30n 20n:
      {==}
    case 30n 21n:
      {==}
    case 30n 22n:
      {==}
    case 30n 23n:
      {==}
    case 30n 24n:
      {==}
    case 30n 25n:
      {==}
    case 30n 26n:
      {==}
    case 30n 27n:
      {==}
    case 30n 28n:
      {==}
    case 30n 29n:
      {==}
    case 30n 30n:
      {==}
    case 30n 31n++k:
      {==}
    case 31n++j 0n:
      {==}
    case 31n++j 1n:
      {==}
    case 31n++j 2n:
      {==}
    case 31n++j 3n:
      {==}
    case 31n++j 4n:
      {==}
    case 31n++j 5n:
      {==}
    case 31n++j 6n:
      {==}
    case 31n++j 7n:
      {==}
    case 31n++j 8n:
      {==}
    case 31n++j 9n:
      {==}
    case 31n++j 10n:
      {==}
    case 31n++j 11n:
      {==}
    case 31n++j 12n:
      {==}
    case 31n++j 13n:
      {==}
    case 31n++j 14n:
      {==}
    case 31n++j 15n:
      {==}
    case 31n++j 16n:
      {==}
    case 31n++j 17n:
      {==}
    case 31n++j 18n:
      {==}
    case 31n++j 19n:
      {==}
    case 31n++j 20n:
      {==}
    case 31n++j 21n:
      {==}
    case 31n++j 22n:
      {==}
    case 31n++j 23n:
      {==}
    case 31n++j 24n:
      {==}
    case 31n++j 25n:
      {==}
    case 31n++j 26n:
      {==}
    case 31n++j 27n:
      {==}
    case 31n++j 28n:
      {==}
    case 31n++j 29n:
      {==}
    case 31n++j 30n:
      {==}
    case 31n++j 31n++k:
      {==}

