import Base
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidOne.bend as Q0
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as Z
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./PlastSums.bend as S

# The feed with titanium, beside the spore press.
# Written by explore/plastoil/join/join.py from explore/plast/proof/feed.src.

# ---- One titanium onto the belt ----

def load_of(r: P0.Ride) -> G.Load:
  match r:
    case P0.R0{}:
      G.Empty{}
    case P0.R1{p}:
      G.One{0n, p}
    case P0.R2{p, q}:
      G.Two{0n, p, 0n, q}
    case P0.R3{p, q, z}:
      G.Three{0n, p, 0n, q, 0n, z}

def more(r: P0.Ride) -> P0.Ride:
  match r:
    case P0.R0{}:
      P0.R1{0}
    case P0.R1{p}:
      P0.R2{p, 0}
    case P0.R2{p, q}:
      P0.R3{p, q, 0}
    case P0.R3{p, q, z}:
      P0.R3{p, q, z}

def low_at(r: P0.Ride, +low: U32) -> U32:
  match r:
    case P0.R0{}:
      M.one()
    case P0.R1{p}:
      low
    case P0.R2{p, q}:
      low
    case P0.R3{p, q, z}:
      low

# If the belt is empty then no titanium waits.
def Wet(r: P0.Ride, +l: Nat) -> Data:
  match r:
    case P0.R0{}:
      {l == 0n : Nat}
    case P0.R1{p}:
      Unit
    case P0.R2{p, q}:
      Unit
    case P0.R3{p, q, z}:
      Unit

def wet_none(r: P0.Ride) -> Wet(r, 0n):
  match r:
    case P0.R0{}:
      {==}
    case P0.R1{p}:
      Unit{}
    case P0.R2{p, q}:
      Unit{}
    case P0.R3{p, q, z}:
      Unit{}


# What the feed gets done: a titanium more on the belt, or nothing, and then the belt isn't empty.
def Fed(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>) -> Type:
  ({G.give(K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == Some{G.Work{K.cells(zz, qz, a, p, turn, more(r), low_at(r, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P0.nap1(r, n1), 60n), 1n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>} & ({P0.len(more(r)) == 1n+P0.len(r) : Nat} & (@+x:Nat -> Wet(more(r), x)))) | ({G.give(K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>} & (@+x:Nat -> Wet(r, x)))

def feed_r1(c: Bool, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +x: U32, +low1: U32, +n1: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low1) == c : Bool}) -> Fed(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, P0.R1{x}, low1, n1, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P0.R1{x}), 0n, 0, low1)), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, P0.R1{x}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}
    case True{}:
      Inl{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P0.R1{x}), 0n, 0, low1)), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, P0.R1{x}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == Some{G.Work{K.cells(zz, qz, a, p, turn, more(P0.R1{x}), low_at(P0.R1{x}, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P0.nap1(P0.R1{x}, n1), 60n), 1n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        (%Equal.sym(Bool, U32.is_le(M.gap(), low1), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, load_of(P0.R1{x}), 0n, 0, low1), Nat.is_eq(P0.nap1(P0.R1{x}, n1), 60n), Some{1n}, G.Work{K.cells(zz, qz, a, p, turn, P0.R1{x}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})} == Some{G.Work{K.cells(zz, qz, a, p, turn, more(P0.R1{x}), low_at(P0.R1{x}, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P0.nap1(P0.R1{x}, n1), 60n), 1n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        {==})), ({==}, w => Unit{}))}

def feed_r2(c: Bool, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +x: U32, +y: U32, +low1: U32, +n1: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low1) == c : Bool}) -> Fed(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, P0.R2{x, y}, low1, n1, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P0.R2{x, y}), 0n, 0, low1)), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, P0.R2{x, y}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}
    case True{}:
      Inl{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P0.R2{x, y}), 0n, 0, low1)), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, P0.R2{x, y}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == Some{G.Work{K.cells(zz, qz, a, p, turn, more(P0.R2{x, y}), low_at(P0.R2{x, y}, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P0.nap1(P0.R2{x, y}, n1), 60n), 1n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        (%Equal.sym(Bool, U32.is_le(M.gap(), low1), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, load_of(P0.R2{x, y}), 0n, 0, low1), Nat.is_eq(P0.nap1(P0.R2{x, y}, n1), 60n), Some{1n}, G.Work{K.cells(zz, qz, a, p, turn, P0.R2{x, y}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})} == Some{G.Work{K.cells(zz, qz, a, p, turn, more(P0.R2{x, y}), low_at(P0.R2{x, y}, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P0.nap1(P0.R2{x, y}, n1), 60n), 1n, todo), 0n, False{}, False{}}} : Maybe<&2, G.Work>}
        {==})), ({==}, w => Unit{}))}

def feed_r3(c: Bool, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +x: U32, +y: U32, +z: U32, +low1: U32, +n1: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low1) == c : Bool}) -> Fed(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, P0.R3{x, y, z}, low1, n1, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P0.R3{x, y, z}), 0n, 0, low1)), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, P0.R3{x, y, z}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}
    case True{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low1), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(P0.R3{x, y, z}), 0n, 0, low1)), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, P0.R3{x, y, z}, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), w => Unit{})}

def feeds(r: P0.Ride, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +low1: U32, +n1: Nat, +todo: +List<Nat>) -> Fed(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, r, low1, n1, todo):
  match r:
    case P0.R0{}:
      Inl{({==}, ({==}, w => Unit{}))}
    case P0.R1{+x}:
      feed_r1(U32.is_le(M.gap(), low1), zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, x, low1, n1, todo, {==})
    case P0.R2{+x, +y}:
      feed_r2(U32.is_le(M.gap(), low1), zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, x, y, low1, n1, todo, {==})
    case P0.R3{+x, +y, +z}:
      feed_r3(U32.is_le(M.gap(), low1), zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, x, y, z, low1, n1, todo, {==})

# ---- As often as it goes ----

def Poured(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +d: Nat, +e: Nat, +f0: Nat, +f2: Nat, +g: Nat, +f: G.Fill) -> Type:
  &lv:Nat -> &ct:Nat -> &r:P0.Ride -> &low1:U32 -> &n1:Nat -> &todo:+List<Nat> -> &f1:Nat -> {f == G.Fill{lv, ct, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}} : G.Fill} & M.Both(V.Five(qz, cz0, cz1, todo, Nil{}, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2), M.Both(S.Stock(k, g, lv, a, left, d, P0.len(r), e, 1n, 1n), M.Both(P0.Riding(o1, v, r, e), Wet(r, lv))))


def riding_more(r: P0.Ride, +s: U32, +o1: U32, +gp: U32, +v: Nat, +e: Nat, +gear: P0.Gear(s, o1, gp, v), rid: P0.Riding(o1, v, r, e)) -> P0.Riding(o1, v, more(r), e):
  match r:
    case P0.R0{}:
      (D.k10(), (%Equal.sym(Nat, e, 29n, rid) : D.Near(o1, 0, Nat.mul(_, v))
        P0.anywhere(s, o1, gp, v, 0, gear)))
    case P0.R1{+p}:
      (rid, D.k10())
    case P0.R2{+p, +q}:
      (x, y) = rid
      (x, (y, D.k10()))
    case P0.R3{+p, +q, +z}:
      rid

def awake_more(r: P0.Ride) -> {P0.nap1(more(r), 0n) == 0n : Nat}:
  match r:
    case P0.R0{}:
      {==}
    case P0.R1{p}:
      {==}
    case P0.R2{p, q}:
      {==}
    case P0.R3{p, q, z}:
      {==}

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

def round_got(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +d: Nat, +e: Nat, +f0: Nat, +f2: Nat, +g: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +n: Nat, +lv: Nat, +ct: Nat, +f1: Nat, +gear: P0.Gear(s, o1, gp, v), +five: V.Five(qz, cz0, cz1, todo, Nil{}, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2), +st: S.Stock(k, g, 1n+lv, a, left, d, P0.len(r), e, 1n, 1n),
  +rid: P0.Riding(o1, v, r, e), got: Fed(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, r, low1, n1, todo), then: @+lv:Nat -> @+ct:Nat -> @+r:P0.Ride -> @+low1:U32 -> @+n1:Nat -> @+todo:+List<Nat> -> @+f1:Nat -> @+five:V.Five(qz, cz0, cz1, todo, Nil{}, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2) -> @+st:S.Stock(k, g, lv, a, left, d, P0.len(r), e, 1n, 1n) -> @+rid:P0.Riding(o1, v, r, e) -> @+wet:Wet(r, lv) -> Poured(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, 6n, 1n, 0n, G.Fill{lv, ct, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}}))) -> Poured(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, 6n, 1n, 0n, G.fed(G.give(K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}), 1n+lv, 1n, ct, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (its, both) = g0
      (longer, wet) = both
      %Equal.sym(Maybe<&2, G.Work>, G.give(K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}), Some{G.Work{K.cells(zz, qz, a, p, turn, more(r), low_at(r, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P0.nap1(r, n1), 60n), 1n, todo), 0n, False{}, False{}}}, its) : Poured(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, 6n, 1n, 0n, G.fed(_, 1n+lv, 1n, ct, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})))
      %Equal.sym(Nat, Nat.sub(lv, 0n), lv, sub_zero(lv)) : Poured(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, 6n, 1n, 0n, G.Fill{_, 1n+ct, G.Work{K.cells(zz, qz, a, p, turn, more(r), low_at(r, low1), 0n, u, low2, n2, n3), Nil{}, M.wake(Nat.is_eq(P0.nap1(r, n1), 60n), 1n, todo), 0n, False{}, False{}}}))
      then(lv, 1n+ct, more(r), low_at(r, low1), 0n, M.wake(Nat.is_eq(P0.nap1(r, n1), 60n), 1n, todo), L.count(M.wake(Nat.is_eq(P0.nap1(r, n1), 60n), 1n, todo), 1n),
        (%Equal.sym(Nat, P0.nap1(more(r), 0n), 0n, awake_more(r)) : V.Five(qz, cz0, cz1, M.wake(Nat.is_eq(P0.nap1(r, n1), 60n), 1n, todo), Nil{}, _, P0.nap2(u, n2), n3, f0, L.count(M.wake(Nat.is_eq(P0.nap1(r, n1), 60n), 1n, todo), 1n), f2)
          V.five_woke1(qz, cz0, cz1, todo, Nil{}, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, five)),
        (%Equal.sym(Nat, P0.len(more(r)), 1n+P0.len(r), longer) : S.Stock(k, g, lv, a, left, d, _, e, 1n, 1n)
          S.stock_load(k, g, lv, a, left, d, P0.len(r), e, 1n, 1n, st)),
        riding_more(r, s, o1, gp, v, e, gear, rid), wet(lv))
    case Inr{g1}:
      (its, wet) = g1
      %Equal.sym(Maybe<&2, G.Work>, G.give(K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}), None{}, its) : Poured(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, 6n, 1n, 0n, G.fed(_, 1n+lv, 1n, ct, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})))
      then(1n+lv, ct, r, low1, n1, todo, f1, five, st, rid, wet(1n+lv))

def one_in(lv: Nat) -> {Nat.is_le(1n, 1n+lv) == True{} : Bool}:
  match lv:
    case 0n:
      {==}
    case 1n+x:
      {==}

def round(lv: Nat, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +d: Nat, +e: Nat, +f0: Nat, +f2: Nat, +g: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +n: Nat, +ct: Nat, +f1: Nat, +gear: P0.Gear(s, o1, gp, v), +five: V.Five(qz, cz0, cz1, todo, Nil{}, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2), +st: S.Stock(k, g, lv, a, left, d, P0.len(r), e, 1n, 1n),
  +rid: P0.Riding(o1, v, r, e), then: @+lv:Nat -> @+ct:Nat -> @+r:P0.Ride -> @+low1:U32 -> @+n1:Nat -> @+todo:+List<Nat> -> @+f1:Nat -> @+five:V.Five(qz, cz0, cz1, todo, Nil{}, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2) -> @+st:S.Stock(k, g, lv, a, left, d, P0.len(r), e, 1n, 1n) -> @+rid:P0.Riding(o1, v, r, e) -> @+wet:Wet(r, lv) -> Poured(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, 6n, 1n, 0n, G.Fill{lv, ct, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}}))) -> Poured(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(1n+n, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, 6n, 1n, 0n, G.Fill{lv, ct, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}})):
  match lv:
    case 0n:
      then(0n, ct, r, low1, n1, todo, f1, five, st, rid, wet_none(r))
    case 1n++x:
      %Equal.sym(Bool, Nat.is_le(1n, 1n+x), True{}, one_in(x)) : Poured(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, 6n, 1n, 0n, G.fed(G.ripe_give(_, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, B.supply(6n), 0n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}), 1n+x, 1n, ct, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})))
      round_got(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, r, low1, n1, todo, n, x, ct, f1, gear, five, st, rid, feeds(r, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, low1, n1, todo), then)

def rounds(n: Nat, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +d: Nat, +e: Nat, +f0: Nat, +f2: Nat, +g: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +lv: Nat, +ct: Nat, +f1: Nat, +gear: P0.Gear(s, o1, gp, v), +five: V.Five(qz, cz0, cz1, todo, Nil{}, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2), +st: S.Stock(k, g, lv, a, left, d, P0.len(r), e, 1n, 1n),
  +rid: P0.Riding(o1, v, r, e), +wet: Wet(r, lv)) -> Poured(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(n, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, 6n, 1n, 0n, G.Fill{lv, ct, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}})):
  match n:
    case 0n:
      (lv, (ct, (r, (low1, (n1, (todo, (f1, ({==}, (five, (st, (rid, wet)))))))))))
    case 1n++m:
      round(lv, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, r, low1, n1, todo, m, ct, f1, gear, five, st, rid,
        +l2 => +c2 => +r2 => +w2 => +m2 => +t2 => +k2 => +h1 => +h2 => +h3 => +h4 => rounds(m, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, r2, w2, m2, t2, l2, c2, k2, gear, h1, h2, h3, h4))

# All six rounds.
def fills(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +d: Nat, +e: Nat, +f0: Nat, +f2: Nat, +g: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +lv: Nat, +f1: Nat, +gear: P0.Gear(s, o1, gp, v), +five: V.Five(qz, cz0, cz1, todo, Nil{}, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2), +st: S.Stock(k, g, lv, a, left, d, P0.len(r), e, 1n, 1n),
  +rid: P0.Riding(o1, v, r, e)) -> Poured(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, G.fill.go(6n, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, Some{1n}, Game.South{}, 6n, 1n, 0n, G.Fill{lv, 0n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}})):
  round(lv, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, r, low1, n1, todo, 5n, 0n, f1, gear, five, st, rid,
    +l2 => +c2 => +r2 => +w2 => +m2 => +t2 => +k2 => +h1 => +h2 => +h3 => +h4 => rounds(5n, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, g, r2, w2, m2, t2, l2, c2, k2, gear, h1, h2, h3, h4))
