import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PlastClock.bend as C
import ./PressOrder.bend as O
import ./PlastSums.bend as S
import ./PlastCraft.bend as Cr
import ./PlastIn.bend as Bi
import ./PlastOne.bend as P
import ./PlastOut.bend as Ou
import ./PlastTurns.bend as U
import ./Timing.bend as T

# The feed of the print of PlastOne, before the turns of a tick.
# Written by explore/plast/proof/pre.py from feed.src.



# ---- One titanium onto the belt ----

def load_of(r: P.Ride) -> G.Load:
  match r:
    case P.R0{}:
      G.Empty{}
    case P.R1{p}:
      G.One{0n, p}
    case P.R2{p, q}:
      G.Two{0n, p, 0n, q}
    case P.R3{p, q, z}:
      G.Three{0n, p, 0n, q, 0n, z}

def more(r: P.Ride) -> P.Ride:
  match r:
    case P.R0{}:
      P.R1{0}
    case P.R1{p}:
      P.R2{p, 0}
    case P.R2{p, q}:
      P.R3{p, q, 0}
    case P.R3{p, q, z}:
      P.R3{p, q, z}

def low_at(r: P.Ride, +low: U32) -> U32:
  match r:
    case P.R0{}:
      M.one()
    case P.R1{p}:
      low
    case P.R2{p, q}:
      low
    case P.R3{p, q, z}:
      low

# If the belt is empty then no titanium waits.
def Wet(r: P.Ride, +l: Nat) -> Data:
  match r:
    case P.R0{}:
      {l == 0n : Nat}
    case P.R1{p}:
      Unit
    case P.R2{p, q}:
      Unit
    case P.R3{p, q, z}:
      Unit

def wet_none(r: P.Ride) -> Wet(r, 0n):
  match r:
    case P.R0{}:
      {==}
    case P.R1{p}:
      Unit{}
    case P.R2{p, q}:
      Unit{}
    case P.R3{p, q, z}:
      Unit{}


# What the feed gets done: a titanium more on the belt, or nothing, and then the belt isn't empty.
def Fed(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>) -> Type:
  ({G.give(P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == Some{G.Work{P.cells(a, p, turn, more(r), low_at(r, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P.nap1(r, n1), 60n), 1n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>} & ({P.len(more(r)) == 1n+P.len(r) : Nat} & (@+x:Nat -> Wet(more(r), x)))) | ({G.give(P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>} & (@+x:Nat -> Wet(r, x)))

def feed_r1(c: Bool, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +x: U32, +low1: U32, +n1: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low1) == c : Bool}) -> Fed(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, P.R1{x}, low1, n1, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P.R1{x}), 0n, 0, low1)), P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, P.R1{x}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}
    case True{}:
      Inl{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P.R1{x}), 0n, 0, low1)), P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, P.R1{x}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == Some{G.Work{P.cells(a, p, turn, more(P.R1{x}), low_at(P.R1{x}, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P.nap1(P.R1{x}, n1), 60n), 1n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        (%Equal.sym(Bool, U32.is_le(M.gap(), low1), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, load_of(P.R1{x}), 0n, 0, low1), Nat.is_eq(P.nap1(P.R1{x}, n1), 60n), Some{1n}, G.Work{P.cells(a, p, turn, P.R1{x}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})} == Some{G.Work{P.cells(a, p, turn, more(P.R1{x}), low_at(P.R1{x}, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P.nap1(P.R1{x}, n1), 60n), 1n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        {==})), ({==}, w => Unit{}))}

def feed_r2(c: Bool, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +x: U32, +y: U32, +low1: U32, +n1: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low1) == c : Bool}) -> Fed(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, P.R2{x, y}, low1, n1, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P.R2{x, y}), 0n, 0, low1)), P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, P.R2{x, y}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}
    case True{}:
      Inl{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P.R2{x, y}), 0n, 0, low1)), P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, P.R2{x, y}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == Some{G.Work{P.cells(a, p, turn, more(P.R2{x, y}), low_at(P.R2{x, y}, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P.nap1(P.R2{x, y}, n1), 60n), 1n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        (%Equal.sym(Bool, U32.is_le(M.gap(), low1), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, load_of(P.R2{x, y}), 0n, 0, low1), Nat.is_eq(P.nap1(P.R2{x, y}, n1), 60n), Some{1n}, G.Work{P.cells(a, p, turn, P.R2{x, y}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})} == Some{G.Work{P.cells(a, p, turn, more(P.R2{x, y}), low_at(P.R2{x, y}, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P.nap1(P.R2{x, y}, n1), 60n), 1n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        {==})), ({==}, w => Unit{}))}

def feed_r3(c: Bool, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +x: U32, +y: U32, +z: U32, +low1: U32, +n1: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low1) == c : Bool}) -> Fed(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, P.R3{x, y, z}, low1, n1, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P.R3{x, y, z}), 0n, 0, low1)), P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, P.R3{x, y, z}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}
    case True{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P.R3{x, y, z}), 0n, 0, low1)), P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, P.R3{x, y, z}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}

def feeds(r: P.Ride, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +low1: U32, +n1: Nat, +todo: +List<Nat>) -> Fed(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, r, low1, n1, todo):
  match r:
    case P.R0{}:
      Inl{({==}, ({==}, w => Unit{}))}
    case P.R1{+x}:
      feed_r1(U32.is_le(M.gap(), low1), t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, x, low1, n1, todo, {==})
    case P.R2{+x, +y}:
      feed_r2(U32.is_le(M.gap(), low1), t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, x, y, low1, n1, todo, {==})
    case P.R3{+x, +y, +z}:
      feed_r3(U32.is_le(M.gap(), low1), t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, x, y, z, low1, n1, todo, {==})

# ---- As often as it goes ----

def Poured(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +d: Nat, +e: Nat, +f0: Nat, +f2: Nat, +g: Nat, +f: G.Fill) -> Type:
  &lv:Nat -> &ct:Nat -> &r:P.Ride -> &low1:U32 -> &n1:Nat -> &todo:+List<Nat> -> &f1:Nat -> {f == G.Fill{lv, ct, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}} : G.Fill} & M.Both(U.Five(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), M.Both(S.Stock(k, g, lv, a, left, d, P.len(r), e, 1n, 1n), M.Both(P.Riding(o1, v, r, e), Wet(r, lv))))


def riding_more(r: P.Ride, +s: U32, +o1: U32, +gp: U32, +v: Nat, +e: Nat, +gear: P.Gear(s, o1, gp, v), rid: P.Riding(o1, v, r, e)) -> P.Riding(o1, v, more(r), e):
  match r:
    case P.R0{}:
      (D.k10(), (%Equal.sym(Nat, e, 29n, rid) : D.Near(o1, 0, Nat.mul(_, v))
        P.anywhere(s, o1, gp, v, 0, gear)))
    case P.R1{+p}:
      (rid, D.k10())
    case P.R2{+p, +q}:
      (x, y) = rid
      (x, (y, D.k10()))
    case P.R3{+p, +q, +z}:
      rid

def awake_more(r: P.Ride) -> {P.nap1(more(r), 0n) == 0n : Nat}:
  match r:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      {==}

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

def round_got(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +d: Nat, +e: Nat, +f0: Nat, +f2: Nat, +g: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +n: Nat, +lv: Nat, +ct: Nat, +f1: Nat, +gear: P.Gear(s, o1, gp, v), +five: U.Five(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), +st: S.Stock(k, g, 1n+lv, a, left, d, P.len(r), e, 1n, 1n),
  +rid: P.Riding(o1, v, r, e), got: Fed(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, r, low1, n1, todo), then: @+lv:Nat -> @+ct:Nat -> @+r:P.Ride -> @+low1:U32 -> @+n1:Nat -> @+todo:+List<Nat> -> @+f1:Nat -> @+five:U.Five(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2) -> @+st:S.Stock(k, g, lv, a, left, d, P.len(r), e, 1n, 1n) -> @+rid:P.Riding(o1, v, r, e) -> @+wet:Wet(r, lv) -> Poured(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, 4n, 1n, 0n, G.Fill{lv, ct, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}}))) -> Poured(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, 4n, 1n, 0n, G.fed(G.give(P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}), 1n+lv, 1n, ct, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (its, both) = g0
      (longer, wet) = both
      %Equal.sym(Maybe<&2, G.Work>, G.give(P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}), Some{G.Work{P.cells(a, p, turn, more(r), low_at(r, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P.nap1(r, n1), 60n), 1n, todo), 0n, False{}, False{}}}, its) : Poured(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, 4n, 1n, 0n, G.fed(_, 1n+lv, 1n, ct, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})))
      %Equal.sym(Nat, Nat.sub(lv, 0n), lv, sub_zero(lv)) : Poured(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, 4n, 1n, 0n, G.Fill{_, 1n+ct, G.Work{P.cells(a, p, turn, more(r), low_at(r, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P.nap1(r, n1), 60n), 1n, todo), 0n, False{}, False{}}}))
      then(lv, 1n+ct, more(r), low_at(r, low1), 0n, M.wake(Nat.is_eq(P.nap1(r, n1), 60n), 1n, todo), L.count(M.wake(Nat.is_eq(P.nap1(r, n1), 60n), 1n, todo), 1n),
        (%Equal.sym(Nat, P.nap1(more(r), 0n), 0n, awake_more(r)) : U.Five(M.wake(Nat.is_eq(P.nap1(r, n1), 60n), 1n, todo), Nil{}, _, P.nap2(u, n2), n3, f0, L.count(M.wake(Nat.is_eq(P.nap1(r, n1), 60n), 1n, todo), 1n), f2)
          U.five_woke1(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five)),
        (%Equal.sym(Nat, P.len(more(r)), 1n+P.len(r), longer) : S.Stock(k, g, lv, a, left, d, _, e, 1n, 1n)
          S.stock_load(k, g, lv, a, left, d, P.len(r), e, 1n, 1n, st)),
        riding_more(r, s, o1, gp, v, e, gear, rid), wet(lv))
    case Inr{g1}:
      (its, wet) = g1
      %Equal.sym(Maybe<&2, G.Work>, G.give(P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}), None{}, its) : Poured(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, 4n, 1n, 0n, G.fed(_, 1n+lv, 1n, ct, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})))
      then(1n+lv, ct, r, low1, n1, todo, f1, five, st, rid, wet(1n+lv))

def one_in(lv: Nat) -> {Nat.is_le(1n, 1n+lv) == True{} : Bool}:
  match lv:
    case 0n:
      {==}
    case 1n+x:
      {==}

def round(lv: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +d: Nat, +e: Nat, +f0: Nat, +f2: Nat, +g: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +n: Nat, +ct: Nat, +f1: Nat, +gear: P.Gear(s, o1, gp, v), +five: U.Five(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), +st: S.Stock(k, g, lv, a, left, d, P.len(r), e, 1n, 1n),
  +rid: P.Riding(o1, v, r, e), then: @+lv:Nat -> @+ct:Nat -> @+r:P.Ride -> @+low1:U32 -> @+n1:Nat -> @+todo:+List<Nat> -> @+f1:Nat -> @+five:U.Five(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2) -> @+st:S.Stock(k, g, lv, a, left, d, P.len(r), e, 1n, 1n) -> @+rid:P.Riding(o1, v, r, e) -> @+wet:Wet(r, lv) -> Poured(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, 4n, 1n, 0n, G.Fill{lv, ct, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}}))) -> Poured(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(1n+n, P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, 4n, 1n, 0n, G.Fill{lv, ct, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}})):
  match lv:
    case 0n:
      then(0n, ct, r, low1, n1, todo, f1, five, st, rid, wet_none(r))
    case 1n++x:
      %Equal.sym(Bool, Nat.is_le(1n, 1n+x), True{}, one_in(x)) : Poured(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, 4n, 1n, 0n, G.fed(G.ripe_give(_, P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, B.supply(4n), 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}), 1n+x, 1n, ct, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})))
      round_got(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, r, low1, n1, todo, n, x, ct, f1, gear, five, st, rid, feeds(r, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, low1, n1, todo), then)

def rounds(n: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +d: Nat, +e: Nat, +f0: Nat, +f2: Nat, +g: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +lv: Nat, +ct: Nat, +f1: Nat, +gear: P.Gear(s, o1, gp, v), +five: U.Five(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), +st: S.Stock(k, g, lv, a, left, d, P.len(r), e, 1n, 1n),
  +rid: P.Riding(o1, v, r, e), +wet: Wet(r, lv)) -> Poured(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, 4n, 1n, 0n, G.Fill{lv, ct, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}})):
  match n:
    case 0n:
      (lv, (ct, (r, (low1, (n1, (todo, (f1, ({==}, (five, (st, (rid, wet)))))))))))
    case 1n++m:
      round(lv, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, r, low1, n1, todo, m, ct, f1, gear, five, st, rid,
        +l2 => +c2 => +r2 => +w2 => +m2 => +t2 => +k2 => +h1 => +h2 => +h3 => +h4 => rounds(m, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, r2, w2, m2, t2, l2, c2, k2, gear, h1, h2, h3, h4))

# All six rounds.
def fills(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +d: Nat, +e: Nat, +f0: Nat, +f2: Nat, +g: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +lv: Nat, +f1: Nat, +gear: P.Gear(s, o1, gp, v), +five: U.Five(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), +st: S.Stock(k, g, lv, a, left, d, P.len(r), e, 1n, 1n),
  +rid: P.Riding(o1, v, r, e)) -> Poured(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(6n, P.parts(t, o, s, f3, al), tk, Some{1n}, Game.North{}, 4n, 1n, 0n, G.Fill{lv, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}})):
  round(lv, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, r, low1, n1, todo, 5n, 0n, f1, gear, five, st, rid,
    +l2 => +c2 => +r2 => +w2 => +m2 => +t2 => +k2 => +h1 => +h2 => +h3 => +h4 => rounds(5n, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, r2, w2, m2, t2, l2, c2, k2, gear, h1, h2, h3, h4))
