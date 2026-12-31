import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOut.bend as Ou
import ./Timing.bend as T
import ./PyraPair.bend as Pa

# What the mixers of the 4x3 of PyraPair.bend take of what the three belts offer.
# Written by explore/pyratite/gen_pair.py.

# The first one if it has room, else the second.
def either(one: Bool, two: Bool, v: G.Work, w: G.Work) -> Maybe<&2, G.Work>:
  match one:
    case True{}:
      Some{v}
    case False{}:
      On.gave(two, w)

def offer_6(a0: Nat, a1: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +lb: Li.Pos, +lbw: U32, +lbn: Nat, +sb: Li.Pos, +sbw: U32, +sbn: Nat, +qb: Li.Pos, +qbw: U32, +qbn: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) ->
    {Li.offer(0n, Pa.parts(tm, late, ca, cb), t, On.lane(6n, 3n, Game.South{}), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{qb, qbw, qbn}, On.Bt{vb, vbw, vbn}, x, y, z, done, todo, sold)) == either(Nat.is_lt(a0, 10n), Nat.is_lt(a1, 10n), Pa.work(Pa.Mx{1n+a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{qb, qbw, qbn}, On.Bt{vb, vbw, vbn}, x, y, z, done, todo, sold), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{1n+a1, s1, c1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{qb, qbw, qbn}, On.Bt{vb, vbw, vbn}, x, y, z, done, todo, sold)) : Maybe<&2, G.Work>}:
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
    case 10n 0n:
      {==}
    case 10n 1n:
      {==}
    case 10n 2n:
      {==}
    case 10n 3n:
      {==}
    case 10n 4n:
      {==}
    case 10n 5n:
      {==}
    case 10n 6n:
      {==}
    case 10n 7n:
      {==}
    case 10n 8n:
      {==}
    case 10n 9n:
      {==}
    case 10n 10n:
      {==}
    case 10n 11n++k:
      {==}
    case 11n++j 0n:
      {==}
    case 11n++j 1n:
      {==}
    case 11n++j 2n:
      {==}
    case 11n++j 3n:
      {==}
    case 11n++j 4n:
      {==}
    case 11n++j 5n:
      {==}
    case 11n++j 6n:
      {==}
    case 11n++j 7n:
      {==}
    case 11n++j 8n:
      {==}
    case 11n++j 9n:
      {==}
    case 11n++j 10n:
      {==}
    case 11n++j 11n++k:
      {==}

def offer_7(s1: Nat, s0: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +lb: Li.Pos, +lbw: U32, +lbn: Nat, +sb: Li.Pos, +sbw: U32, +sbn: Nat, +qb: Li.Pos, +qbw: U32, +qbn: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) ->
    {Li.offer(1n, Pa.parts(tm, late, ca, cb), t, On.lane(7n, 4n, Game.South{}), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{qb, qbw, qbn}, On.Bt{vb, vbw, vbn}, x, y, z, done, todo, sold)) == either(Nat.is_lt(s1, 10n), Nat.is_lt(s0, 10n), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, 1n+s1, c1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{qb, qbw, qbn}, On.Bt{vb, vbw, vbn}, x, y, z, done, todo, sold), Pa.work(Pa.Mx{a0, 1n+s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{qb, qbw, qbn}, On.Bt{vb, vbw, vbn}, x, y, z, done, todo, sold)) : Maybe<&2, G.Work>}:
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
    case 10n 0n:
      {==}
    case 10n 1n:
      {==}
    case 10n 2n:
      {==}
    case 10n 3n:
      {==}
    case 10n 4n:
      {==}
    case 10n 5n:
      {==}
    case 10n 6n:
      {==}
    case 10n 7n:
      {==}
    case 10n 8n:
      {==}
    case 10n 9n:
      {==}
    case 10n 10n:
      {==}
    case 10n 11n++k:
      {==}
    case 11n++j 0n:
      {==}
    case 11n++j 1n:
      {==}
    case 11n++j 2n:
      {==}
    case 11n++j 3n:
      {==}
    case 11n++j 4n:
      {==}
    case 11n++j 5n:
      {==}
    case 11n++j 6n:
      {==}
    case 11n++j 7n:
      {==}
    case 11n++j 8n:
      {==}
    case 11n++j 9n:
      {==}
    case 11n++j 10n:
      {==}
    case 11n++j 11n++k:
      {==}

def offer_8(c0: Nat, c1: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +lb: Li.Pos, +lbw: U32, +lbn: Nat, +sb: Li.Pos, +sbw: U32, +sbn: Nat, +qb: Li.Pos, +qbw: U32, +qbn: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) ->
    {Li.offer(2n, Pa.parts(tm, late, ca, cb), t, On.lane(8n, 3n, Game.East{}), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{qb, qbw, qbn}, On.Bt{vb, vbw, vbn}, x, y, z, done, todo, sold)) == either(Nat.is_lt(c0, 10n), Nat.is_lt(c1, 10n), Pa.work(Pa.Mx{a0, s0, 1n+c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{qb, qbw, qbn}, On.Bt{vb, vbw, vbn}, x, y, z, done, todo, sold), Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, 1n+c1, k1, p1, tn1}, On.Bt{lb, lbw, lbn}, On.Bt{sb, sbw, sbn}, On.Bt{qb, qbw, qbn}, On.Bt{vb, vbw, vbn}, x, y, z, done, todo, sold)) : Maybe<&2, G.Work>}:
  match c0 c1:
    case 0n +c1:
      {==}
    case 1n +c1:
      {==}
    case 2n +c1:
      {==}
    case 3n +c1:
      {==}
    case 4n +c1:
      {==}
    case 5n +c1:
      {==}
    case 6n +c1:
      {==}
    case 7n +c1:
      {==}
    case 8n +c1:
      {==}
    case 9n +c1:
      {==}
    case 10n 0n:
      {==}
    case 10n 1n:
      {==}
    case 10n 2n:
      {==}
    case 10n 3n:
      {==}
    case 10n 4n:
      {==}
    case 10n 5n:
      {==}
    case 10n 6n:
      {==}
    case 10n 7n:
      {==}
    case 10n 8n:
      {==}
    case 10n 9n:
      {==}
    case 10n 10n:
      {==}
    case 10n 11n++k:
      {==}
    case 11n++j 0n:
      {==}
    case 11n++j 1n:
      {==}
    case 11n++j 2n:
      {==}
    case 11n++j 3n:
      {==}
    case 11n++j 4n:
      {==}
    case 11n++j 5n:
      {==}
    case 11n++j 6n:
      {==}
    case 11n++j 7n:
      {==}
    case 11n++j 8n:
      {==}
    case 11n++j 9n:
      {==}
    case 11n++j 10n:
      {==}
    case 11n++j 11n++k:
      {==}

