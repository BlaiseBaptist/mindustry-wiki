import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./SurgeOne.bend as On
import ./SurgePair.bend as Pa

# What the smelters of the 6x4 of SurgePair.bend take of what the four belts offer.
# Written by explore/surge/gen/gen_pair.py.

# The first one if it has room, else the second.
def either(one: Bool, two: Bool, v: G.Work, w: G.Work) -> Maybe<&2, G.Work>:
  match one:
    case True{}:
      Some{v}
    case False{}:
      On.gave(two, w)

def offer_8(c0: Nat, c1: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +cb_: Li.Pos, +cbw: U32, +cbn: Nat, +lb_: Li.Pos, +lbw: U32, +lbn: Nat, +ib_: Li.Pos, +ibw: U32, +ibn: Nat, +sb_: Li.Pos, +sbw: U32, +sbn: Nat, +vb_: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) ->
    {Li.offer(0n, Pa.parts(tm, late, ca, cb), t, On.lane(8n, 3n, Game.North{}), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold)) == either(Nat.is_lt(c0, 20n), Nat.is_lt(c1, 20n), Pa.work(Pa.Mx{1n+c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{1n+c1, a1, d1, s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold)) : Maybe<&2, G.Work>}:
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
    case 10n +c1:
      {==}
    case 11n +c1:
      {==}
    case 12n +c1:
      {==}
    case 13n +c1:
      {==}
    case 14n +c1:
      {==}
    case 15n +c1:
      {==}
    case 16n +c1:
      {==}
    case 17n +c1:
      {==}
    case 18n +c1:
      {==}
    case 19n +c1:
      {==}
    case 20n 0n:
      {==}
    case 20n 1n:
      {==}
    case 20n 2n:
      {==}
    case 20n 3n:
      {==}
    case 20n 4n:
      {==}
    case 20n 5n:
      {==}
    case 20n 6n:
      {==}
    case 20n 7n:
      {==}
    case 20n 8n:
      {==}
    case 20n 9n:
      {==}
    case 20n 10n:
      {==}
    case 20n 11n:
      {==}
    case 20n 12n:
      {==}
    case 20n 13n:
      {==}
    case 20n 14n:
      {==}
    case 20n 15n:
      {==}
    case 20n 16n:
      {==}
    case 20n 17n:
      {==}
    case 20n 18n:
      {==}
    case 20n 19n:
      {==}
    case 20n 20n:
      {==}
    case 20n 21n++k_:
      {==}
    case 21n++j_ 0n:
      {==}
    case 21n++j_ 1n:
      {==}
    case 21n++j_ 2n:
      {==}
    case 21n++j_ 3n:
      {==}
    case 21n++j_ 4n:
      {==}
    case 21n++j_ 5n:
      {==}
    case 21n++j_ 6n:
      {==}
    case 21n++j_ 7n:
      {==}
    case 21n++j_ 8n:
      {==}
    case 21n++j_ 9n:
      {==}
    case 21n++j_ 10n:
      {==}
    case 21n++j_ 11n:
      {==}
    case 21n++j_ 12n:
      {==}
    case 21n++j_ 13n:
      {==}
    case 21n++j_ 14n:
      {==}
    case 21n++j_ 15n:
      {==}
    case 21n++j_ 16n:
      {==}
    case 21n++j_ 17n:
      {==}
    case 21n++j_ 18n:
      {==}
    case 21n++j_ 19n:
      {==}
    case 21n++j_ 20n:
      {==}
    case 21n++j_ 21n++k_:
      {==}

def offer_9(a0: Nat, a1: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +cb_: Li.Pos, +cbw: U32, +cbn: Nat, +lb_: Li.Pos, +lbw: U32, +lbn: Nat, +ib_: Li.Pos, +ibw: U32, +ibn: Nat, +sb_: Li.Pos, +sbw: U32, +sbn: Nat, +vb_: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) ->
    {Li.offer(1n, Pa.parts(tm, late, ca, cb), t, On.lane(9n, 4n, Game.South{}), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold)) == either(Nat.is_lt(a0, 20n), Nat.is_lt(a1, 20n), Pa.work(Pa.Mx{c0, 1n+a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, 1n+a1, d1, s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold)) : Maybe<&2, G.Work>}:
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
    case 20n 0n:
      {==}
    case 20n 1n:
      {==}
    case 20n 2n:
      {==}
    case 20n 3n:
      {==}
    case 20n 4n:
      {==}
    case 20n 5n:
      {==}
    case 20n 6n:
      {==}
    case 20n 7n:
      {==}
    case 20n 8n:
      {==}
    case 20n 9n:
      {==}
    case 20n 10n:
      {==}
    case 20n 11n:
      {==}
    case 20n 12n:
      {==}
    case 20n 13n:
      {==}
    case 20n 14n:
      {==}
    case 20n 15n:
      {==}
    case 20n 16n:
      {==}
    case 20n 17n:
      {==}
    case 20n 18n:
      {==}
    case 20n 19n:
      {==}
    case 20n 20n:
      {==}
    case 20n 21n++k_:
      {==}
    case 21n++j_ 0n:
      {==}
    case 21n++j_ 1n:
      {==}
    case 21n++j_ 2n:
      {==}
    case 21n++j_ 3n:
      {==}
    case 21n++j_ 4n:
      {==}
    case 21n++j_ 5n:
      {==}
    case 21n++j_ 6n:
      {==}
    case 21n++j_ 7n:
      {==}
    case 21n++j_ 8n:
      {==}
    case 21n++j_ 9n:
      {==}
    case 21n++j_ 10n:
      {==}
    case 21n++j_ 11n:
      {==}
    case 21n++j_ 12n:
      {==}
    case 21n++j_ 13n:
      {==}
    case 21n++j_ 14n:
      {==}
    case 21n++j_ 15n:
      {==}
    case 21n++j_ 16n:
      {==}
    case 21n++j_ 17n:
      {==}
    case 21n++j_ 18n:
      {==}
    case 21n++j_ 19n:
      {==}
    case 21n++j_ 20n:
      {==}
    case 21n++j_ 21n++k_:
      {==}

def offer_7(d0: Nat, d1: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +cb_: Li.Pos, +cbw: U32, +cbn: Nat, +lb_: Li.Pos, +lbw: U32, +lbn: Nat, +ib_: Li.Pos, +ibw: U32, +ibn: Nat, +sb_: Li.Pos, +sbw: U32, +sbn: Nat, +vb_: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) ->
    {Li.offer(2n, Pa.parts(tm, late, ca, cb), t, On.lane(7n, 3n, Game.West{}), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold)) == either(Nat.is_lt(d0, 20n), Nat.is_lt(d1, 20n), Pa.work(Pa.Mx{c0, a0, 1n+d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, 1n+d1, s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold)) : Maybe<&2, G.Work>}:
  match d0 d1:
    case 0n +d1:
      {==}
    case 1n +d1:
      {==}
    case 2n +d1:
      {==}
    case 3n +d1:
      {==}
    case 4n +d1:
      {==}
    case 5n +d1:
      {==}
    case 6n +d1:
      {==}
    case 7n +d1:
      {==}
    case 8n +d1:
      {==}
    case 9n +d1:
      {==}
    case 10n +d1:
      {==}
    case 11n +d1:
      {==}
    case 12n +d1:
      {==}
    case 13n +d1:
      {==}
    case 14n +d1:
      {==}
    case 15n +d1:
      {==}
    case 16n +d1:
      {==}
    case 17n +d1:
      {==}
    case 18n +d1:
      {==}
    case 19n +d1:
      {==}
    case 20n 0n:
      {==}
    case 20n 1n:
      {==}
    case 20n 2n:
      {==}
    case 20n 3n:
      {==}
    case 20n 4n:
      {==}
    case 20n 5n:
      {==}
    case 20n 6n:
      {==}
    case 20n 7n:
      {==}
    case 20n 8n:
      {==}
    case 20n 9n:
      {==}
    case 20n 10n:
      {==}
    case 20n 11n:
      {==}
    case 20n 12n:
      {==}
    case 20n 13n:
      {==}
    case 20n 14n:
      {==}
    case 20n 15n:
      {==}
    case 20n 16n:
      {==}
    case 20n 17n:
      {==}
    case 20n 18n:
      {==}
    case 20n 19n:
      {==}
    case 20n 20n:
      {==}
    case 20n 21n++k_:
      {==}
    case 21n++j_ 0n:
      {==}
    case 21n++j_ 1n:
      {==}
    case 21n++j_ 2n:
      {==}
    case 21n++j_ 3n:
      {==}
    case 21n++j_ 4n:
      {==}
    case 21n++j_ 5n:
      {==}
    case 21n++j_ 6n:
      {==}
    case 21n++j_ 7n:
      {==}
    case 21n++j_ 8n:
      {==}
    case 21n++j_ 9n:
      {==}
    case 21n++j_ 10n:
      {==}
    case 21n++j_ 11n:
      {==}
    case 21n++j_ 12n:
      {==}
    case 21n++j_ 13n:
      {==}
    case 21n++j_ 14n:
      {==}
    case 21n++j_ 15n:
      {==}
    case 21n++j_ 16n:
      {==}
    case 21n++j_ 17n:
      {==}
    case 21n++j_ 18n:
      {==}
    case 21n++j_ 19n:
      {==}
    case 21n++j_ 20n:
      {==}
    case 21n++j_ 21n++k_:
      {==}

def offer_10(s1: Nat, s0: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +c0: Nat, +a0: Nat, +d0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +cb_: Li.Pos, +cbw: U32, +cbn: Nat, +lb_: Li.Pos, +lbw: U32, +lbn: Nat, +ib_: Li.Pos, +ibw: U32, +ibn: Nat, +sb_: Li.Pos, +sbw: U32, +sbn: Nat, +vb_: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) ->
    {Li.offer(3n, Pa.parts(tm, late, ca, cb), t, On.lane(10n, 2n, Game.North{}), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold)) == either(Nat.is_lt(s1, 20n), Nat.is_lt(s0, 20n), Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, 1n+s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold), Pa.work(Pa.Mx{c0, a0, d0, 1n+s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, On.Bt{cb_, cbw, cbn}, On.Bt{lb_, lbw, lbn}, On.Bt{ib_, ibw, ibn}, On.Bt{sb_, sbw, sbn}, On.Bt{vb_, vbw, vbn}, x, y, z, j, done, todo, sold)) : Maybe<&2, G.Work>}:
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
    case 20n 0n:
      {==}
    case 20n 1n:
      {==}
    case 20n 2n:
      {==}
    case 20n 3n:
      {==}
    case 20n 4n:
      {==}
    case 20n 5n:
      {==}
    case 20n 6n:
      {==}
    case 20n 7n:
      {==}
    case 20n 8n:
      {==}
    case 20n 9n:
      {==}
    case 20n 10n:
      {==}
    case 20n 11n:
      {==}
    case 20n 12n:
      {==}
    case 20n 13n:
      {==}
    case 20n 14n:
      {==}
    case 20n 15n:
      {==}
    case 20n 16n:
      {==}
    case 20n 17n:
      {==}
    case 20n 18n:
      {==}
    case 20n 19n:
      {==}
    case 20n 20n:
      {==}
    case 20n 21n++k_:
      {==}
    case 21n++j_ 0n:
      {==}
    case 21n++j_ 1n:
      {==}
    case 21n++j_ 2n:
      {==}
    case 21n++j_ 3n:
      {==}
    case 21n++j_ 4n:
      {==}
    case 21n++j_ 5n:
      {==}
    case 21n++j_ 6n:
      {==}
    case 21n++j_ 7n:
      {==}
    case 21n++j_ 8n:
      {==}
    case 21n++j_ 9n:
      {==}
    case 21n++j_ 10n:
      {==}
    case 21n++j_ 11n:
      {==}
    case 21n++j_ 12n:
      {==}
    case 21n++j_ 13n:
      {==}
    case 21n++j_ 14n:
      {==}
    case 21n++j_ 15n:
      {==}
    case 21n++j_ 16n:
      {==}
    case 21n++j_ 17n:
      {==}
    case 21n++j_ 18n:
      {==}
    case 21n++j_ 19n:
      {==}
    case 21n++j_ 20n:
      {==}
    case 21n++j_ 21n++k_:
      {==}
