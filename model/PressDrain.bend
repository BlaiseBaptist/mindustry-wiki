import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressClock.bend as C
import ./PressExit.bend as E
import ./PressOne.bend as P
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PressSplit.bend as X
import ./PressSums.bend as S
import ./Timing.bend as T
import ./PressPair.bend as Q
import ./PressRank.bend as Ra
import ./PressTrio.bend as Tr

# The turns of the two belts out of the three-press print, of the belt that stays empty and of
# what takes the graphite: what is on them afterwards, as plain functions of what was.
# Written by explore/graphite/proof/drain.py and pre.py.

# What a belt holds after its turn, and what has been sold by then.
type Dr is Data:
  Dr{u: P.Ride, low: U32, sold: Nat}

# c: whether its first item, at y, is at the end. What takes it never refuses.
def out1(c: Bool, +y: U32, +low: U32, +sold: Nat) -> Dr:
  match c:
    case True{}:
      Dr{P.R0{}, low, 1n+sold}
    case False{}:
      Dr{P.R1{y}, y, sold}

def out2(c: Bool, +y: U32, +q: U32, +s: U32, +low: U32, +sold: Nat) -> Dr:
  match c:
    case True{}:
      out1(U32.is_le(M.one(), M.lead(q, s, M.one())), M.lead(q, s, M.one()), low, 1n+sold)
    case False{}:
      Dr{P.R2{y, M.follow(q, y, s, M.one())}, M.lower(y, M.follow(q, y, s, M.one())), sold}

def out3(c: Bool, +y: U32, +q: U32, +z: U32, +s: U32, +low: U32, +sold: Nat) -> Dr:
  match c:
    case True{}:
      out2(U32.is_le(M.one(), M.lead(q, s, M.one())), M.lead(q, s, M.one()), z, s, low, 1n+sold)
    case False{}:
      Dr{P.R3{y, M.follow(q, y, s, M.one()), M.follow(z, M.follow(q, y, s, M.one()), s, M.one())},
        M.lower(M.lower(y, M.follow(q, y, s, M.one())), M.follow(z, M.follow(q, y, s, M.one()), s, M.one())), sold}

def drain(r: P.Ride, +s: U32, +low: U32, +sold: Nat) -> Dr:
  match r:
    case P.R0{}:
      Dr{P.R0{}, low, sold}
    case P.R1{+x}:
      out1(U32.is_le(M.one(), M.lead(x, s, M.one())), M.lead(x, s, M.one()), low, sold)
    case P.R2{+x, +q}:
      out2(U32.is_le(M.one(), M.lead(x, s, M.one())), M.lead(x, s, M.one()), q, s, low, sold)
    case P.R3{+x, +q, +z}:
      out3(U32.is_le(M.one(), M.lead(x, s, M.one())), M.lead(x, s, M.one()), q, z, s, low, sold)

def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)


# ---- Belt 4 ----

def put4(d: Dr, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +rest: +List<Nat>, +done: +List<Nat>) -> G.Work:
  match d:
    case Dr{+u2, +low2, +s2}:
      G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u2, low2, 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 4n <> done, rest, s2, False{}, False{}}

def one4(c: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +u: P.Ride, +y: U32) ->
    {G.settle(4n, G.one.go(G.exits(c, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{4n, Some{10n}, Game.South{}}, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}), 0n, y, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put4(out1(c, y, low4, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done) : G.Work}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def two4(c: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +u: P.Ride, +y: U32, +q: U32) ->
    {G.settle(4n, G.two.go(G.exits(c, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{4n, Some{10n}, Game.South{}}, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}), 0n, y, 0n, q, s, M.one(), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{4n, Some{10n}, Game.South{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put4(out2(c, y, q, s, low4, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done) : G.Work}:
  match c:
    case True{}:
      one4(U32.is_le(M.one(), M.lead(q, s, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, 1n+sold, u, M.lead(q, s, M.one()))
    case False{}:
      {==}

def three4(c: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +u: P.Ride, +y: U32, +q: U32, +z: U32) ->
    {G.settle(4n, G.three.go(G.exits(c, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{4n, Some{10n}, Game.South{}}, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}), 0n, y, 0n, q, 0n, z, s, M.one(), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{4n, Some{10n}, Game.South{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put4(out3(c, y, q, z, s, low4, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done) : G.Work}:
  match c:
    case True{}:
      two4(U32.is_le(M.one(), M.lead(q, s, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, 1n+sold, u, M.lead(q, s, M.one()), z)
    case False{}:
      {==}

# With nothing on it, it may fall asleep.
def after4(u: P.Ride, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> G.Work:
  match u:
    case P.R0{}:
      G.requeue(Nat.is_eq(dozed(n4), 60n), G.Belt{G.Empty{}, M.one(), dozed(n4)}, 4n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R0{}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})
    case P.R1{+x}:
      put4(drain(P.R1{x}, s, low4, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done)
    case P.R2{+x, +q}:
      put4(drain(P.R2{x, q}, s, low4, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done)
    case P.R3{+x, +q, +z}:
      put4(drain(P.R3{x, q, z}, s, low4, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done)

def turn4(u: P.Ride, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) ->
    {G.visit(Some{Q.belt(0n, u, low4, n4)}, Some{G.Track{s, False{}, Game.South{}, Some{10n}, False{}}}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, 4n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == after4(u, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, t, wa, wb, wc, s, sf, f9, al, rest, done, sold) : G.Work}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{+x}:
      one4(U32.is_le(M.one(), M.lead(x, s, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, P.R1{x}, M.lead(x, s, M.one()))
    case P.R2{+x, +q}:
      two4(U32.is_le(M.one(), M.lead(x, s, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, P.R2{x, q}, M.lead(x, s, M.one()), q)
    case P.R3{+x, +q, +z}:
      three4(U32.is_le(M.one(), M.lead(x, s, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, P.R3{x, q, z}, M.lead(x, s, M.one()), q, z)

# ---- Belt 8 ----

def put8(d: Dr, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +low8: U32, +n8: Nat, +n9: Nat, +rest: +List<Nat>, +done: +List<Nat>) -> G.Work:
  match d:
    case Dr{+u2, +low2, +s2}:
      G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, u2, low2, 0n, n9), 8n <> done, rest, s2, False{}, False{}}

def one8(c: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +u: P.Ride, +y: U32) ->
    {G.settle(8n, G.one.go(G.exits(c, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{8n, Some{11n}, Game.South{}}, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, u, low8, n8, n9), done, rest, sold, False{}, False{}}), 0n, y, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, u, low8, n8, n9), done, rest, sold, False{}, False{}})) == put8(out1(c, y, low8, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, rest, done) : G.Work}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def two8(c: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +u: P.Ride, +y: U32, +q: U32) ->
    {G.settle(8n, G.two.go(G.exits(c, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{8n, Some{11n}, Game.South{}}, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, u, low8, n8, n9), done, rest, sold, False{}, False{}}), 0n, y, 0n, q, s, M.one(), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{8n, Some{11n}, Game.South{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, u, low8, n8, n9), done, rest, sold, False{}, False{}})) == put8(out2(c, y, q, s, low8, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, rest, done) : G.Work}:
  match c:
    case True{}:
      one8(U32.is_le(M.one(), M.lead(q, s, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, tk, rest, done, 1n+sold, u, M.lead(q, s, M.one()))
    case False{}:
      {==}

def three8(c: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +u: P.Ride, +y: U32, +q: U32, +z: U32) ->
    {G.settle(8n, G.three.go(G.exits(c, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{8n, Some{11n}, Game.South{}}, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, u, low8, n8, n9), done, rest, sold, False{}, False{}}), 0n, y, 0n, q, 0n, z, s, M.one(), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{8n, Some{11n}, Game.South{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, u, low8, n8, n9), done, rest, sold, False{}, False{}})) == put8(out3(c, y, q, z, s, low8, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, rest, done) : G.Work}:
  match c:
    case True{}:
      two8(U32.is_le(M.one(), M.lead(q, s, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, tk, rest, done, 1n+sold, u, M.lead(q, s, M.one()), z)
    case False{}:
      {==}

# With nothing on it, it may fall asleep.
def after8(u: P.Ride, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +low8: U32, +n8: Nat, +n9: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> G.Work:
  match u:
    case P.R0{}:
      G.requeue(Nat.is_eq(dozed(n8), 60n), G.Belt{G.Empty{}, M.one(), dozed(n8)}, 8n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R0{}, low8, n8, n9), done, rest, sold, False{}, False{}})
    case P.R1{+x}:
      put8(drain(P.R1{x}, s, low8, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, rest, done)
    case P.R2{+x, +q}:
      put8(drain(P.R2{x, q}, s, low8, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, rest, done)
    case P.R3{+x, +q, +z}:
      put8(drain(P.R3{x, q, z}, s, low8, sold), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, rest, done)

def turn8(u: P.Ride, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) ->
    {G.visit(Some{Q.belt(0n, u, low8, n8)}, Some{G.Track{s, False{}, Game.South{}, Some{11n}, False{}}}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, 8n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, u, low8, n8, n9), done, rest, sold, False{}, False{}}) == after8(u, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, t, wa, wb, wc, s, sf, f9, al, rest, done, sold) : G.Work}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{+x}:
      one8(U32.is_le(M.one(), M.lead(x, s, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, tk, rest, done, sold, P.R1{x}, M.lead(x, s, M.one()))
    case P.R2{+x, +q}:
      two8(U32.is_le(M.one(), M.lead(x, s, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, tk, rest, done, sold, P.R2{x, q}, M.lead(x, s, M.one()), q)
    case P.R3{+x, +q, +z}:
      three8(U32.is_le(M.one(), M.lead(x, s, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, tk, rest, done, sold, P.R3{x, q, z}, M.lead(x, s, M.one()), q, z)

