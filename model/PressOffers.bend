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

# A press of the three-press print offers a graphite to its neighbours, whatever their order and
# whoever's turn it is. A and B can only give it to the belt out between them, C to nobody.
# Written by explore/graphite/proof/offers.py and pre.py.

type Nb is Data:
  X3{}
  X4{}
  X5{}
  X6{}

# The neighbours of A, B and C, each list in any order.
def way0(x: Nb) -> B.Way:
  match x:
    case X4{}:
      B.Way{4n, Game.East{}}
    case o:
      B.Way{3n, Game.East{}}

def way1(x: Nb) -> B.Way:
  match x:
    case X3{}:
      B.Way{3n, Game.West{}}
    case X4{}:
      B.Way{4n, Game.West{}}
    case X5{}:
      B.Way{5n, Game.East{}}
    case X6{}:
      B.Way{6n, Game.East{}}

def way2(x: Nb) -> B.Way:
  match x:
    case X6{}:
      B.Way{6n, Game.West{}}
    case o:
      B.Way{5n, Game.West{}}

def is4(x: Nb) -> Bool:
  match x:
    case X4{}:
      True{}
    case o:
      False{}

# The belt out is one of them.
def has4(xs: +List<Nb>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      is4(x) || has4(r)

# x takes the graphite if it is the belt and that has room.
def takes(x: Nb, c: Bool) -> Maybe<&2, Nat>:
  match x c:
    case X4{} True{}:
      Some{0n}
    case x c:
      None{}



def open1(c: Bool, +x: U32, +low: U32) -> {G.first_taken(G.taken(G.belt_in(c && True{}, Q.load_of(0n, P.R1{x}), 0n, M.middle(), low)), 0n, w => None{}) == takes(X4{}, Q.lets_in(P.R1{x}, c)) : Maybe<&2, Nat>}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def open2(c: Bool, +x: U32, +y: U32, +low: U32) -> {G.first_taken(G.taken(G.belt_in(c && True{}, Q.load_of(0n, P.R2{x, y}), 0n, M.middle(), low)), 0n, w => None{}) == takes(X4{}, Q.lets_in(P.R2{x, y}, c)) : Maybe<&2, Nat>}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def open3(c: Bool, +x: U32, +y: U32, +z: U32, +low: U32) -> {G.first_taken(G.taken(G.belt_in(c && True{}, Q.load_of(0n, P.R3{x, y, z}), 0n, M.middle(), low)), 0n, w => None{}) == takes(X4{}, Q.lets_in(P.R3{x, y, z}, c)) : Maybe<&2, Nat>}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def there(m: Maybe<&2, G.Found>) -> Bool:
  match m:
    case Some{x}:
      True{}
    case None{}:
      False{}

def no_found(+x: G.Found, e: {None{} == Some{x} : Maybe<&2, G.Found>}) -> Empty:
  M.clash((%e : {False{} == there(_) : Bool}; {==}))

def takes_none(x: Nb, +c: Bool, +not4: {is4(x) == False{} : Bool}) -> {takes(x, c) == None{} : Maybe<&2, Nat>}:
  match x:
    case X4{}:
      Empty.absurd({takes(X4{}, c) == None{} : Maybe<&2, Nat>}, A.true_false(not4))
    case X3{}:
      {==}
    case X5{}:
      {==}
    case X6{}:
      {==}

def shut(x: Nb) -> {takes(x, False{}) == None{} : Maybe<&2, Nat>}:
  match x:
    case X3{}:
      {==}
    case X4{}:
      {==}
    case X5{}:
      {==}
    case X6{}:
      {==}

# Nobody, or the belt.
def Seen(+dir: Game.Rot, +r: Maybe<&2, G.Found>) -> Type:
  {r == None{} : Maybe<&2, G.Found>} | (&j:Nat -> {r == Some{G.Found{j, 4n, dir, 0n}} : Maybe<&2, G.Found>})

# ---- Press A ----

def belt_wants0(u: P.Ride, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X4{})) == takes(X4{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))) : Maybe<&2, Nat>}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{+x}:
      open1(U32.is_lt(M.side_gap(), low4), x, low4)
    case P.R2{+x, +y}:
      open2(U32.is_lt(M.side_gap(), low4), x, y, low4)
    case P.R3{+x, +y, +z}:
      open3(U32.is_lt(M.side_gap(), low4), x, y, z, low4)

def wants0(x: Nb, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(x)) == takes(x, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))) : Maybe<&2, Nat>}:
  match x:
    case X4{}:
      belt_wants0(u, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)
    case X3{}:
      {==}
    case X5{}:
      {==}
    case X6{}:
      {==}

def ways0(xs: +List<Nb>) -> +List<B.Way>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      way0(x) <> ways0(r)

# With no room on the belt, nobody.
def none_now0(now: Bool, +x: Nb, +rest: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == False{} : Bool}, +more: {G.seek(ways0(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})) == None{} : Maybe<&2, G.Found>}) -> {G.found(G.due(now, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(x)), way0(x), k, w => G.seek(ways0(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))) == None{} : Maybe<&2, G.Found>}:
  match now:
    case False{}:
      more
    case True{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(x)), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(x)), takes(x, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants0(x, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), (%Equal.sym(Bool, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), False{}, ec) : {takes(x, _) == None{} : Maybe<&2, Nat>}; shut(x)))) : {G.found(_, way0(x), k, w => G.seek(ways0(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))) == None{} : Maybe<&2, G.Found>}
      more

def none0(xs: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == False{} : Bool}) -> {G.seek(ways0(xs), k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})) == None{} : Maybe<&2, G.Found>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +rest}:
      none_now0(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, rest, k, turn, late, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec, none0(rest, 1n+k, turn, late, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec))

def refused0(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +xs: +List<Nb>, +turn: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == False{} : Bool}) -> {G.unload(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, 0n, ways0(xs), turn, G.only(0n, None{}), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Sent>}:
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways0(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), None{}, none0(xs, 0n, turn, True{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec)) :
    {G.emit(G.or_early(_, ways0(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.plain(0n), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Sent>}
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways0(xs), 0n, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), None{}, none0(xs, 0n, turn, False{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec)) :
    {G.emit(_, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.plain(0n), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Sent>}
  {==}

# With room, the belt or nobody, each time round.
def some_now0(now: Bool, x: Nb, +rest: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}, more: Seen(Game.East{}, G.seek(ways0(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})))) -> Seen(Game.East{}, G.found(G.due(now, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(x)), way0(x), k, w => G.seek(ways0(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})))):
  match now x:
    case False{} +x:
      more
    case True{} X4{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X4{})), Some{0n}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X4{})), takes(X4{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), Some{0n}, wants0(X4{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), (%Equal.sym(Bool, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), True{}, ec) : {takes(X4{}, _) == Some{0n} : Maybe<&2, Nat>}; {==}))) : Seen(Game.East{}, G.found(_, way0(X4{}), k, w => G.seek(ways0(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))))
      Inr{(k, {==})}
    case True{} X3{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X3{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X3{})), takes(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants0(X3{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Seen(Game.East{}, G.found(_, way0(X3{}), k, w => G.seek(ways0(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))))
      more
    case True{} X5{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X5{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X5{})), takes(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants0(X5{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Seen(Game.East{}, G.found(_, way0(X5{}), k, w => G.seek(ways0(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))))
      more
    case True{} X6{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X6{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X6{})), takes(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants0(X6{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Seen(Game.East{}, G.found(_, way0(X6{}), k, w => G.seek(ways0(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))))
      more

def some0(xs: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}) -> Seen(Game.East{}, G.seek(ways0(xs), k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))):
  match xs:
    case Nil{}:
      Inl{{==}}
    case Con{+x, +rest}:
      some_now0(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, rest, k, turn, late, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec, some0(rest, 1n+k, turn, late, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec))

# In one of the two rounds it is found.
def Either0(+a: Maybe<&2, G.Found>, +c: Maybe<&2, G.Found>) -> Type:
  (&j:Nat -> {a == Some{G.Found{j, 4n, Game.East{}, 0n}} : Maybe<&2, G.Found>}) | (&j:Nat -> {c == Some{G.Found{j, 4n, Game.East{}, 0n}} : Maybe<&2, G.Found>})

def either_now0(at: Bool, x: Nb, +rest: +List<Nb>, +k: Nat, +turn: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}, +has: {is4(x) || has4(rest) == True{} : Bool}, later: @+h:{has4(rest) == True{} : Bool} -> Either0(G.seek(ways0(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), G.seek(ways0(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})))) ->
    Either0(G.found(G.due(Bool.not(Bool.xor(at, True{})), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(x)), way0(x), k, w => G.seek(ways0(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))), G.found(G.due(Bool.not(Bool.xor(at, False{})), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(x)), way0(x), k, w => G.seek(ways0(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})))):
  match at x:
    case True{} X4{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X4{})), Some{0n}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X4{})), takes(X4{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), Some{0n}, wants0(X4{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), (%Equal.sym(Bool, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), True{}, ec) : {takes(X4{}, _) == Some{0n} : Maybe<&2, Nat>}; {==}))) : Either0(G.found(_, way0(X4{}), k, w => G.seek(ways0(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))), G.seek(ways0(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})))
      Inl{(k, {==})}
    case False{} X4{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X4{})), Some{0n}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X4{})), takes(X4{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), Some{0n}, wants0(X4{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), (%Equal.sym(Bool, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), True{}, ec) : {takes(X4{}, _) == Some{0n} : Maybe<&2, Nat>}; {==}))) : Either0(G.seek(ways0(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), G.found(_, way0(X4{}), k, w => G.seek(ways0(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))))
      Inr{(k, {==})}
    case True{} X3{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X3{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X3{})), takes(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants0(X3{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either0(G.found(_, way0(X3{}), k, w => G.seek(ways0(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))), G.seek(ways0(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})))
      later(has)
    case False{} X3{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X3{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X3{})), takes(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants0(X3{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either0(G.seek(ways0(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), G.found(_, way0(X3{}), k, w => G.seek(ways0(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))))
      later(has)
    case True{} X5{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X5{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X5{})), takes(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants0(X5{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either0(G.found(_, way0(X5{}), k, w => G.seek(ways0(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))), G.seek(ways0(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})))
      later(has)
    case False{} X5{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X5{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X5{})), takes(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants0(X5{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either0(G.seek(ways0(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), G.found(_, way0(X5{}), k, w => G.seek(ways0(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))))
      later(has)
    case True{} X6{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X6{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X6{})), takes(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants0(X6{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either0(G.found(_, way0(X6{}), k, w => G.seek(ways0(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))), G.seek(ways0(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})))
      later(has)
    case False{} X6{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X6{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}), way0(X6{})), takes(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants0(X6{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either0(G.seek(ways0(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), G.found(_, way0(X6{}), k, w => G.seek(ways0(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))))
      later(has)

def either0(xs: +List<Nb>, +k: Nat, +turn: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}, +has: {has4(xs) == True{} : Bool}) -> Either0(G.seek(ways0(xs), k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), G.seek(ways0(xs), k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))):
  match xs:
    case Nil{}:
      Empty.absurd(Either0(None{}, None{}), M.clash(has))
    case Con{+x, +rest}:
      either_now0(Nat.is_le(turn, k), x, rest, k, turn, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec, has, +h => either0(rest, 1n+k, turn, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec, h))

def found_by0(+xs: +List<Nb>, +turn: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, late: Seen(Game.East{}, G.seek(ways0(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{}))), both: Either0(G.seek(ways0(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), G.seek(ways0(xs), 0n, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})))) -> &j:Nat -> {G.scan(ways0(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})) == Some{G.Found{j, 4n, Game.East{}, 0n}} : Maybe<&2, G.Found>}:
  match late both:
    case Inr{q} both:
      (+j, its) = q
      %Equal.sym(Maybe<&2, G.Found>, G.seek(ways0(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), Some{G.Found{j, 4n, Game.East{}, 0n}}, its) : &j:Nat -> {G.or_early(_, ways0(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})) == Some{G.Found{j, 4n, Game.East{}, 0n}} : Maybe<&2, G.Found>}
      (j, {==})
    case Inl{none} Inr{q}:
      %Equal.sym(Maybe<&2, G.Found>, G.seek(ways0(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), None{}, none) : &j:Nat -> {G.or_early(_, ways0(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})) == Some{G.Found{j, 4n, Game.East{}, 0n}} : Maybe<&2, G.Found>}
      q
    case Inl{none} Inl{q}:
      (+j, its) = q
      Empty.absurd(&j:Nat -> {G.scan(ways0(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})) == Some{G.Found{j, 4n, Game.East{}, 0n}} : Maybe<&2, G.Found>}, no_found(G.Found{j, 4n, Game.East{}, 0n}, Equal.trans(Maybe<&2, G.Found>, None{}, G.seek(ways0(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), Some{G.Found{j, 4n, Game.East{}, 0n}}, Equal.sym(Maybe<&2, G.Found>, G.seek(ways0(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), None{}, none), its)))

def lies0_1(c: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +x: U32, +yes: {c == True{} : Bool}) ->
    {G.stored(G.belt_in(c && True{}, G.One{0n, x}, 0n, M.middle(), low4), False{}, Some{4n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R1{x}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(P.R1{x}, M.middle()), low4, 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}} : G.Work}:
  match c:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({G.stored(G.belt_in(False{}, G.One{0n, x}, 0n, M.middle(), low4), False{}, Some{4n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R1{x}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(P.R1{x}, M.middle()), low4, 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}} : G.Work}, M.clash(yes))

def lies0_2(c: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +x: U32, +y: U32, +yes: {c == True{} : Bool}) ->
    {G.stored(G.belt_in(c && True{}, G.Two{0n, x, 0n, y}, 0n, M.middle(), low4), False{}, Some{4n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R2{x, y}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(P.R2{x, y}, M.middle()), low4, 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}} : G.Work}:
  match c:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({G.stored(G.belt_in(False{}, G.Two{0n, x, 0n, y}, 0n, M.middle(), low4), False{}, Some{4n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R2{x, y}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(P.R2{x, y}, M.middle()), low4, 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}} : G.Work}, M.clash(yes))

def lies0(u: P.Ride, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}) -> {G.hand(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{4n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{4n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{4n}), Game.East{}, B.plain(0n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(u, M.middle()), Q.low_of(u, low4), 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, M.wake(Nat.is_eq(Q.nap_of(u, n4), 60n), 4n, rest), sold, False{}, False{}} : G.Work}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{+x}:
      lies0_1(U32.is_lt(M.side_gap(), low4), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, x, ec)
    case P.R2{+x, +y}:
      lies0_2(U32.is_lt(M.side_gap(), low4), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, x, y, ec)
    case P.R3{+x, +y, +z}:
      Empty.absurd({G.hand(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{4n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{4n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R3{x, y, z}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{4n}), Game.East{}, B.plain(0n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R3{x, y, z}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(P.R3{x, y, z}, M.middle()), Q.low_of(P.R3{x, y, z}, low4), 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, M.wake(Nat.is_eq(Q.nap_of(P.R3{x, y, z}, n4), 60n), 4n, rest), sold, False{}, False{}} : G.Work}, M.clash(ec))

def laid_at0(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +xs: +List<Nb>, +turn: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}, got: &j:Nat -> {G.scan(ways0(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})) == Some{G.Found{j, 4n, Game.East{}, 0n}} : Maybe<&2, G.Found>}) ->
    &j:Nat -> {G.unload(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, 0n, ways0(xs), turn, G.only(0n, None{}), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Sent{1n+j, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(u, M.middle()), Q.low_of(u, low4), 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, M.wake(Nat.is_eq(Q.nap_of(u, n4), 60n), 4n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}:
  (+j, its) = got
  (j, (%Equal.sym(Maybe<&2, G.Found>, G.scan(ways0(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(0n), G.only(0n, None{})), Some{G.Found{j, 4n, Game.East{}, 0n}}, its) : {G.emit(_, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.plain(0n), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Sent{1n+j, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(u, M.middle()), Q.low_of(u, low4), 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, M.wake(Nat.is_eq(Q.nap_of(u, n4), 60n), 4n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
    %lies0(u, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, ec) : {Some{G.Sent{1n+j, 0n, G.hand(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{4n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{4n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{4n}), Game.East{}, B.plain(0n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})}} == Some{G.Sent{1n+j, 0n, _}} : Maybe<&2, G.Sent>}
    {==}))

# IT LIES ON THE BELT.
def laid0(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +xs: +List<Nb>, +turn: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}, +has: {has4(xs) == True{} : Bool}) ->
    &j:Nat -> {G.unload(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, 0n, ways0(xs), turn, G.only(0n, None{}), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Sent{1n+j, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(u, M.middle()), Q.low_of(u, low4), 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, M.wake(Nat.is_eq(Q.nap_of(u, n4), 60n), 4n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}:
  laid_at0(t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, xs, turn, tk, rest, done, sold, ec, found_by0(xs, turn, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, some0(xs, 0n, turn, True{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec), either0(xs, 0n, turn, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec, has)))

# ---- Press B ----

def belt_wants1(u: P.Ride, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X4{})) == takes(X4{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))) : Maybe<&2, Nat>}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{+x}:
      open1(U32.is_lt(M.side_gap(), low4), x, low4)
    case P.R2{+x, +y}:
      open2(U32.is_lt(M.side_gap(), low4), x, y, low4)
    case P.R3{+x, +y, +z}:
      open3(U32.is_lt(M.side_gap(), low4), x, y, z, low4)

def wants1(x: Nb, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(x)) == takes(x, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))) : Maybe<&2, Nat>}:
  match x:
    case X4{}:
      belt_wants1(u, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)
    case X3{}:
      {==}
    case X5{}:
      {==}
    case X6{}:
      {==}

def ways1(xs: +List<Nb>) -> +List<B.Way>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      way1(x) <> ways1(r)

# With no room on the belt, nobody.
def none_now1(now: Bool, +x: Nb, +rest: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == False{} : Bool}, +more: {G.seek(ways1(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})) == None{} : Maybe<&2, G.Found>}) -> {G.found(G.due(now, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(x)), way1(x), k, w => G.seek(ways1(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))) == None{} : Maybe<&2, G.Found>}:
  match now:
    case False{}:
      more
    case True{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(x)), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(x)), takes(x, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants1(x, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), (%Equal.sym(Bool, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), False{}, ec) : {takes(x, _) == None{} : Maybe<&2, Nat>}; shut(x)))) : {G.found(_, way1(x), k, w => G.seek(ways1(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))) == None{} : Maybe<&2, G.Found>}
      more

def none1(xs: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == False{} : Bool}) -> {G.seek(ways1(xs), k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})) == None{} : Maybe<&2, G.Found>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +rest}:
      none_now1(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, rest, k, turn, late, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec, none1(rest, 1n+k, turn, late, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec))

def refused1(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +xs: +List<Nb>, +turn: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == False{} : Bool}) -> {G.unload(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, 1n, ways1(xs), turn, G.only(0n, None{}), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Sent>}:
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways1(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), None{}, none1(xs, 0n, turn, True{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec)) :
    {G.emit(G.or_early(_, ways1(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.plain(1n), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Sent>}
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways1(xs), 0n, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), None{}, none1(xs, 0n, turn, False{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec)) :
    {G.emit(_, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.plain(1n), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Sent>}
  {==}

# With room, the belt or nobody, each time round.
def some_now1(now: Bool, x: Nb, +rest: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}, more: Seen(Game.West{}, G.seek(ways1(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})))) -> Seen(Game.West{}, G.found(G.due(now, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(x)), way1(x), k, w => G.seek(ways1(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})))):
  match now x:
    case False{} +x:
      more
    case True{} X4{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X4{})), Some{0n}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X4{})), takes(X4{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), Some{0n}, wants1(X4{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), (%Equal.sym(Bool, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), True{}, ec) : {takes(X4{}, _) == Some{0n} : Maybe<&2, Nat>}; {==}))) : Seen(Game.West{}, G.found(_, way1(X4{}), k, w => G.seek(ways1(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))))
      Inr{(k, {==})}
    case True{} X3{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X3{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X3{})), takes(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants1(X3{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Seen(Game.West{}, G.found(_, way1(X3{}), k, w => G.seek(ways1(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))))
      more
    case True{} X5{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X5{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X5{})), takes(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants1(X5{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Seen(Game.West{}, G.found(_, way1(X5{}), k, w => G.seek(ways1(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))))
      more
    case True{} X6{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X6{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X6{})), takes(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants1(X6{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Seen(Game.West{}, G.found(_, way1(X6{}), k, w => G.seek(ways1(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))))
      more

def some1(xs: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}) -> Seen(Game.West{}, G.seek(ways1(xs), k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))):
  match xs:
    case Nil{}:
      Inl{{==}}
    case Con{+x, +rest}:
      some_now1(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, rest, k, turn, late, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec, some1(rest, 1n+k, turn, late, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec))

# In one of the two rounds it is found.
def Either1(+a: Maybe<&2, G.Found>, +c: Maybe<&2, G.Found>) -> Type:
  (&j:Nat -> {a == Some{G.Found{j, 4n, Game.West{}, 0n}} : Maybe<&2, G.Found>}) | (&j:Nat -> {c == Some{G.Found{j, 4n, Game.West{}, 0n}} : Maybe<&2, G.Found>})

def either_now1(at: Bool, x: Nb, +rest: +List<Nb>, +k: Nat, +turn: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}, +has: {is4(x) || has4(rest) == True{} : Bool}, later: @+h:{has4(rest) == True{} : Bool} -> Either1(G.seek(ways1(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), G.seek(ways1(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})))) ->
    Either1(G.found(G.due(Bool.not(Bool.xor(at, True{})), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(x)), way1(x), k, w => G.seek(ways1(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))), G.found(G.due(Bool.not(Bool.xor(at, False{})), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(x)), way1(x), k, w => G.seek(ways1(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})))):
  match at x:
    case True{} X4{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X4{})), Some{0n}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X4{})), takes(X4{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), Some{0n}, wants1(X4{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), (%Equal.sym(Bool, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), True{}, ec) : {takes(X4{}, _) == Some{0n} : Maybe<&2, Nat>}; {==}))) : Either1(G.found(_, way1(X4{}), k, w => G.seek(ways1(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))), G.seek(ways1(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})))
      Inl{(k, {==})}
    case False{} X4{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X4{})), Some{0n}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X4{})), takes(X4{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), Some{0n}, wants1(X4{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), (%Equal.sym(Bool, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), True{}, ec) : {takes(X4{}, _) == Some{0n} : Maybe<&2, Nat>}; {==}))) : Either1(G.seek(ways1(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), G.found(_, way1(X4{}), k, w => G.seek(ways1(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))))
      Inr{(k, {==})}
    case True{} X3{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X3{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X3{})), takes(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants1(X3{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either1(G.found(_, way1(X3{}), k, w => G.seek(ways1(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))), G.seek(ways1(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})))
      later(has)
    case False{} X3{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X3{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X3{})), takes(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants1(X3{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X3{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either1(G.seek(ways1(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), G.found(_, way1(X3{}), k, w => G.seek(ways1(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))))
      later(has)
    case True{} X5{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X5{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X5{})), takes(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants1(X5{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either1(G.found(_, way1(X5{}), k, w => G.seek(ways1(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))), G.seek(ways1(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})))
      later(has)
    case False{} X5{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X5{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X5{})), takes(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants1(X5{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X5{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either1(G.seek(ways1(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), G.found(_, way1(X5{}), k, w => G.seek(ways1(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))))
      later(has)
    case True{} X6{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X6{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X6{})), takes(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants1(X6{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either1(G.found(_, way1(X6{}), k, w => G.seek(ways1(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))), G.seek(ways1(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})))
      later(has)
    case False{} X6{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X6{})), None{}, Equal.trans(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}), way1(X6{})), takes(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4))), None{}, wants1(X6{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), takes_none(X6{}, Q.lets_in(u, U32.is_lt(M.side_gap(), low4)), {==}))) : Either1(G.seek(ways1(rest), 1n+k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), G.found(_, way1(X6{}), k, w => G.seek(ways1(rest), 1n+k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))))
      later(has)

def either1(xs: +List<Nb>, +k: Nat, +turn: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}, +has: {has4(xs) == True{} : Bool}) -> Either1(G.seek(ways1(xs), k, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), G.seek(ways1(xs), k, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))):
  match xs:
    case Nil{}:
      Empty.absurd(Either1(None{}, None{}), M.clash(has))
    case Con{+x, +rest}:
      either_now1(Nat.is_le(turn, k), x, rest, k, turn, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec, has, +h => either1(rest, 1n+k, turn, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec, h))

def found_by1(+xs: +List<Nb>, +turn: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, late: Seen(Game.West{}, G.seek(ways1(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{}))), both: Either1(G.seek(ways1(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), G.seek(ways1(xs), 0n, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})))) -> &j:Nat -> {G.scan(ways1(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})) == Some{G.Found{j, 4n, Game.West{}, 0n}} : Maybe<&2, G.Found>}:
  match late both:
    case Inr{q} both:
      (+j, its) = q
      %Equal.sym(Maybe<&2, G.Found>, G.seek(ways1(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), Some{G.Found{j, 4n, Game.West{}, 0n}}, its) : &j:Nat -> {G.or_early(_, ways1(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})) == Some{G.Found{j, 4n, Game.West{}, 0n}} : Maybe<&2, G.Found>}
      (j, {==})
    case Inl{none} Inr{q}:
      %Equal.sym(Maybe<&2, G.Found>, G.seek(ways1(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), None{}, none) : &j:Nat -> {G.or_early(_, ways1(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})) == Some{G.Found{j, 4n, Game.West{}, 0n}} : Maybe<&2, G.Found>}
      q
    case Inl{none} Inl{q}:
      (+j, its) = q
      Empty.absurd(&j:Nat -> {G.scan(ways1(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})) == Some{G.Found{j, 4n, Game.West{}, 0n}} : Maybe<&2, G.Found>}, no_found(G.Found{j, 4n, Game.West{}, 0n}, Equal.trans(Maybe<&2, G.Found>, None{}, G.seek(ways1(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), Some{G.Found{j, 4n, Game.West{}, 0n}}, Equal.sym(Maybe<&2, G.Found>, G.seek(ways1(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), None{}, none), its)))

def lies1_1(c: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +x: U32, +yes: {c == True{} : Bool}) ->
    {G.stored(G.belt_in(c && True{}, G.One{0n, x}, 0n, M.middle(), low4), False{}, Some{4n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R1{x}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(P.R1{x}, M.middle()), low4, 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}} : G.Work}:
  match c:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({G.stored(G.belt_in(False{}, G.One{0n, x}, 0n, M.middle(), low4), False{}, Some{4n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R1{x}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(P.R1{x}, M.middle()), low4, 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}} : G.Work}, M.clash(yes))

def lies1_2(c: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +x: U32, +y: U32, +yes: {c == True{} : Bool}) ->
    {G.stored(G.belt_in(c && True{}, G.Two{0n, x, 0n, y}, 0n, M.middle(), low4), False{}, Some{4n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R2{x, y}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(P.R2{x, y}, M.middle()), low4, 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}} : G.Work}:
  match c:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({G.stored(G.belt_in(False{}, G.Two{0n, x, 0n, y}, 0n, M.middle(), low4), False{}, Some{4n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R2{x, y}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(P.R2{x, y}, M.middle()), low4, 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}} : G.Work}, M.clash(yes))

def lies1(u: P.Ride, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}) -> {G.hand(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{4n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{4n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{4n}), Game.West{}, B.plain(1n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(u, M.middle()), Q.low_of(u, low4), 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, M.wake(Nat.is_eq(Q.nap_of(u, n4), 60n), 4n, rest), sold, False{}, False{}} : G.Work}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{+x}:
      lies1_1(U32.is_lt(M.side_gap(), low4), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, x, ec)
    case P.R2{+x, +y}:
      lies1_2(U32.is_lt(M.side_gap(), low4), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, x, y, ec)
    case P.R3{+x, +y, +z}:
      Empty.absurd({G.hand(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{4n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{4n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R3{x, y, z}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{4n}), Game.West{}, B.plain(1n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, P.R3{x, y, z}, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(P.R3{x, y, z}, M.middle()), Q.low_of(P.R3{x, y, z}, low4), 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, M.wake(Nat.is_eq(Q.nap_of(P.R3{x, y, z}, n4), 60n), 4n, rest), sold, False{}, False{}} : G.Work}, M.clash(ec))

def laid_at1(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +xs: +List<Nb>, +turn: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}, got: &j:Nat -> {G.scan(ways1(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})) == Some{G.Found{j, 4n, Game.West{}, 0n}} : Maybe<&2, G.Found>}) ->
    &j:Nat -> {G.unload(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, 1n, ways1(xs), turn, G.only(0n, None{}), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Sent{1n+j, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(u, M.middle()), Q.low_of(u, low4), 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, M.wake(Nat.is_eq(Q.nap_of(u, n4), 60n), 4n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}:
  (+j, its) = got
  (j, (%Equal.sym(Maybe<&2, G.Found>, G.scan(ways1(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(1n), G.only(0n, None{})), Some{G.Found{j, 4n, Game.West{}, 0n}}, its) : {G.emit(_, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.plain(1n), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Sent{1n+j, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(u, M.middle()), Q.low_of(u, low4), 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, M.wake(Nat.is_eq(Q.nap_of(u, n4), 60n), 4n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
    %lies1(u, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, ec) : {Some{G.Sent{1n+j, 0n, G.hand(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{4n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{4n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{4n}), Game.West{}, B.plain(1n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})}} == Some{G.Sent{1n+j, 0n, _}} : Maybe<&2, G.Sent>}
    {==}))

# IT LIES ON THE BELT.
def laid1(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +xs: +List<Nb>, +turn: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low4)) == True{} : Bool}, +has: {has4(xs) == True{} : Bool}) ->
    &j:Nat -> {G.unload(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, 1n, ways1(xs), turn, G.only(0n, None{}), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Sent{1n+j, 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, Q.more(u, M.middle()), Q.low_of(u, low4), 0n, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, M.wake(Nat.is_eq(Q.nap_of(u, n4), 60n), 4n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}:
  laid_at1(t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, xs, turn, tk, rest, done, sold, ec, found_by1(xs, turn, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, some1(xs, 0n, turn, True{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec), either1(xs, 0n, turn, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, ec, has)))

# ---- Press C ----

def wants2(x: Nb, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(2n), G.only(0n, None{}), way2(x)) == None{} : Maybe<&2, Nat>}:
  match x:
    case X4{}:
      {==}
    case X3{}:
      {==}
    case X5{}:
      {==}
    case X6{}:
      {==}

def ways2(xs: +List<Nb>) -> +List<B.Way>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      way2(x) <> ways2(r)

# With no room on the belt, nobody.
def none_now2(now: Bool, +x: Nb, +rest: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +more: {G.seek(ways2(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(2n), G.only(0n, None{})) == None{} : Maybe<&2, G.Found>}) -> {G.found(G.due(now, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(2n), G.only(0n, None{}), way2(x)), way2(x), k, w => G.seek(ways2(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(2n), G.only(0n, None{}))) == None{} : Maybe<&2, G.Found>}:
  match now:
    case False{}:
      more
    case True{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(2n), G.only(0n, None{}), way2(x)), None{}, wants2(x, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)) : {G.found(_, way2(x), k, w => G.seek(ways2(rest), 1n+k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(2n), G.only(0n, None{}))) == None{} : Maybe<&2, G.Found>}
      more

def none2(xs: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.seek(ways2(xs), k, turn, late, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(2n), G.only(0n, None{})) == None{} : Maybe<&2, G.Found>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +rest}:
      none_now2(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, rest, k, turn, late, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, none2(rest, 1n+k, turn, late, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9))

def refused2(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +xs: +List<Nb>, +turn: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> {G.unload(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, 2n, ways2(xs), turn, G.only(0n, None{}), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Sent>}:
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways2(xs), 0n, turn, True{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(2n), G.only(0n, None{})), None{}, none2(xs, 0n, turn, True{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)) :
    {G.emit(G.or_early(_, ways2(xs), turn, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(2n), G.only(0n, None{})), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.plain(2n), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Sent>}
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways2(xs), 0n, turn, False{}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), B.plain(2n), G.only(0n, None{})), None{}, none2(xs, 0n, turn, False{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)) :
    {G.emit(_, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.plain(2n), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Sent>}
  {==}

