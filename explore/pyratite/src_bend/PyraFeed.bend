import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraLoop.bend as Lo
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraSteps.bend as Se
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# What the outside brings to the 4x2 of PyraOne.bend at the start of a tick.
# Written by explore/pyratite/gen_feed.py and fill.py.

def fed_in(ok: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  On.gave(ok, w)

def gives_5.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Se.parts(tm, late, codes), t, Some{5n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold)) == fed_in(ok, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.push(b), low, 0n}, C, x, y, z, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{5n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{5n}, Game.East{}, B.supply(7n), 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold)) == Some{On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.push(b), low, 0n}, C, x, y, z, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low), Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{5n}, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold))} == Some{On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.push(b), low, 0n}, C, x, y, z, done, M.wake(Nat.is_eq(n, 60n), 5n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def gives_1.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold)) == fed_in(ok, On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, O, L, C, x, y, z, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Li.taken_or(_, G.Belt{Li.load(1n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low) == Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{1n}, Game.East{}, B.supply(8n), 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold)) == Some{On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, O, L, C, x, y, z, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, b), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{1n}, On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold))} == Some{On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.push(b), low, 0n}, O, L, C, x, y, z, done, M.wake(Nat.is_eq(n, 60n), 1n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

def gives_6.at(ok: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e: {Li.takes(b, low) == ok : Bool},
  +h: {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(Li.takes(b, low), G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}) -> {G.give(Se.parts(tm, late, codes), t, Some{6n}, Game.South{}, B.supply(9n), 2n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold)) == fed_in(ok, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.push(b), low, 0n}, x, y, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)) : Maybe<&2, G.Work>}:
  match ok:
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), None{}, (%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(_, G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h)) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{6n}, Game.South{}, B.supply(9n), 2n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      +h2 = {(%e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(_, G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}; h) : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}}, h2) : {G.sent(G.taken(_), Se.parts(tm, late, codes), t, Some{6n}, Game.South{}, B.supply(9n), 2n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold)) == Some{On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.push(b), low, 0n}, x, y, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}}, h2) : {Some{G.stored(_, Nat.is_eq(n, 60n), Some{6n}, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold))} == Some{On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.push(b), low, 0n}, x, y, z, done, M.wake(Nat.is_eq(n, 60n), 6n, todo), sold)} : Maybe<&2, G.Work>}
      {==}

