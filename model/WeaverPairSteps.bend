import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./WeaverPair.bend as Pa
import ./WeaverSteps.bend as Se
import ./Timing.bend as T
import ./PyraTable.bend as Ta

# What each visit does to the 4x3 of WeaverPair.bend, in the short form of its state.
# Written by explore/phase/gen_pairsteps.py.

def visit(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, Pa.parts(tm, late, ca, cb), i), Pa.parts(tm, late, ca, cb), t, i, w)

# Whether a weaver works: power (from the second tick on), room for the product, both items.
def able(+late: Bool, +t: B.Tick, +k: Nat, +a: Nat, +s: Nat) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && Nat.is_lt(k, 30n)) && (Nat.is_le(10n, a) && (Nat.is_le(4n, s) && (Nat.is_le(0n, k) && True{})))

# ---- Belt 6 ----

# A visit whose roll is known.
def rolls_6(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +A2: Pa.Mx, +B2: Pa.Mx, +sold2: Nat, +h: {G.roll(Li.load(0n, b), nap, On.quick(), M.one(), Pa.parts(tm, late, ca, cb), t, On.lane(6n, 3n, Game.South{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, nap}, S, O, x, y, done, todo, sold)) == G.Moved{Li.cell_of(0n, v), Pa.work(A2, B2, On.Bt{b, low, nap}, S, O, x, y, done, todo, sold2)} : G.Moved}) ->
    {visit(tm, late, ca, cb, t, 6n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, nap}, S, O, x, y, done, todo, sold)) == Pa.work(A2, B2, Se.bt(v), S, O, x, y, 6n <> done, todo, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(0n, b), nap, On.quick(), M.one(), Pa.parts(tm, late, ca, cb), t, On.lane(6n, 3n, Game.South{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{b, low, nap}, S, O, x, y, done, todo, sold)), G.Moved{Li.cell_of(0n, v), Pa.work(A2, B2, On.Bt{b, low, nap}, S, O, x, y, done, todo, sold2)}, h) : {G.settle(6n, _) == Pa.work(A2, B2, Se.bt(v), S, O, x, y, 6n <> done, todo, sold2) : G.Work}
  Se.bt_rest(6n, v, Pa.cells(A2, B2, On.Bt{b, low, nap}, S, O, x, y), done, todo, sold2, 0n)

def idle_6(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) -> {visit(tm, late, ca, cb, t, 6n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.P0{}, low, nap}, S, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.P0{}, M.one(), 1n+nap}, S, O, x, y, 6n <> done, todo, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.P0{}, low, nap}, S, O, x, y, done, todo, sold)}) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.P0{}, M.one(), 1n+nap}, S, O, x, y, 6n <> done, todo, sold) : G.Work}
  Se.quiet(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pa.cells(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.P0{}, low, nap}, S, O, x, y), done, todo, sold, g)

def sleep_6(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) -> {visit(tm, late, ca, cb, t, 6n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.P0{}, low, nap}, S, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.P0{}, M.one(), 1n+nap}, S, O, x, y, done, M.swap(todo), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.P0{}, low, nap}, S, O, x, y, done, todo, sold)}) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.P0{}, M.one(), 1n+nap}, S, O, x, y, done, M.swap(todo), sold) : G.Work}
  Se.gone(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pa.cells(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, On.Bt{Li.P0{}, low, nap}, S, O, x, y), done, todo, sold, g)

# ---- Belt 7 ----

# A visit whose roll is known.
def rolls_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +A2: Pa.Mx, +B2: Pa.Mx, +sold2: Nat, +h: {G.roll(Li.load(1n, b), nap, On.quick(), M.one(), Pa.parts(tm, late, ca, cb), t, On.lane(7n, 4n, Game.South{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, nap}, O, x, y, done, todo, sold)) == G.Moved{Li.cell_of(1n, v), Pa.work(A2, B2, L, On.Bt{b, low, nap}, O, x, y, done, todo, sold2)} : G.Moved}) ->
    {visit(tm, late, ca, cb, t, 7n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, nap}, O, x, y, done, todo, sold)) == Pa.work(A2, B2, L, Se.bt(v), O, x, y, 7n <> done, todo, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(1n, b), nap, On.quick(), M.one(), Pa.parts(tm, late, ca, cb), t, On.lane(7n, 4n, Game.South{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{b, low, nap}, O, x, y, done, todo, sold)), G.Moved{Li.cell_of(1n, v), Pa.work(A2, B2, L, On.Bt{b, low, nap}, O, x, y, done, todo, sold2)}, h) : {G.settle(7n, _) == Pa.work(A2, B2, L, Se.bt(v), O, x, y, 7n <> done, todo, sold2) : G.Work}
  Se.bt_rest(7n, v, Pa.cells(A2, B2, L, On.Bt{b, low, nap}, O, x, y), done, todo, sold2, 1n)

def idle_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) -> {visit(tm, late, ca, cb, t, 7n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.P0{}, low, nap}, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x, y, 7n <> done, todo, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(7n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.P0{}, low, nap}, O, x, y, done, todo, sold)}) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x, y, 7n <> done, todo, sold) : G.Work}
  Se.quiet(7n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pa.cells(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.P0{}, low, nap}, O, x, y), done, todo, sold, g)

def sleep_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) -> {visit(tm, late, ca, cb, t, 7n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.P0{}, low, nap}, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x, y, done, M.swap(todo), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(7n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.P0{}, low, nap}, O, x, y, done, todo, sold)}) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x, y, done, M.swap(todo), sold) : G.Work}
  Se.gone(7n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pa.cells(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, On.Bt{Li.P0{}, low, nap}, O, x, y), done, todo, sold, g)

# ---- Belt 8 ----

# A visit whose roll is known.
def rolls_8(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +A2: Pa.Mx, +B2: Pa.Mx, +sold2: Nat, +h: {G.roll(Li.load(2n, b), nap, On.slow(), M.one(), Pa.parts(tm, late, ca, cb), t, On.lane(8n, 11n, Game.South{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{b, low, nap}, x, y, done, todo, sold)) == G.Moved{Li.cell_of(2n, v), Pa.work(A2, B2, L, S, On.Bt{b, low, nap}, x, y, done, todo, sold2)} : G.Moved}) ->
    {visit(tm, late, ca, cb, t, 8n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{b, low, nap}, x, y, done, todo, sold)) == Pa.work(A2, B2, L, S, Se.bt(v), x, y, 8n <> done, todo, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(2n, b), nap, On.slow(), M.one(), Pa.parts(tm, late, ca, cb), t, On.lane(8n, 11n, Game.South{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{b, low, nap}, x, y, done, todo, sold)), G.Moved{Li.cell_of(2n, v), Pa.work(A2, B2, L, S, On.Bt{b, low, nap}, x, y, done, todo, sold2)}, h) : {G.settle(8n, _) == Pa.work(A2, B2, L, S, Se.bt(v), x, y, 8n <> done, todo, sold2) : G.Work}
  Se.bt_rest(8n, v, Pa.cells(A2, B2, L, S, On.Bt{b, low, nap}, x, y), done, todo, sold2, 2n)

def idle_8(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) -> {visit(tm, late, ca, cb, t, 8n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.P0{}, low, nap}, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, 8n <> done, todo, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(8n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.P0{}, low, nap}, x, y, done, todo, sold)}) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, 8n <> done, todo, sold) : G.Work}
  Se.quiet(8n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pa.cells(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.P0{}, low, nap}, x, y), done, todo, sold, g)

def sleep_8(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) -> {visit(tm, late, ca, cb, t, 8n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.P0{}, low, nap}, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, done, M.swap(todo), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(8n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.P0{}, low, nap}, x, y, done, todo, sold)}) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, done, M.swap(todo), sold) : G.Work}
  Se.gone(8n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pa.cells(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.P0{}, low, nap}, x, y), done, todo, sold, g)

# ---- The belts of the supply, and the blocks without an update ----

def idle_9(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Se.tire(x), 60n) == False{} : Bool}) -> {visit(tm, late, ca, cb, t, 9n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, Se.tire(x), y, 9n <> done, todo, sold) : G.Work}:
  Se.quiet(9n, On.bare(Se.tire(x)), Pa.cells(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y), done, todo, sold, g)

def sleep_9(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Se.tire(x), 60n) == True{} : Bool}) -> {visit(tm, late, ca, cb, t, 9n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, Se.tire(x), y, done, M.swap(todo), sold) : G.Work}:
  Se.gone(9n, On.bare(Se.tire(x)), Pa.cells(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y), done, todo, sold, g)

def idle_10(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Se.tire(y), 60n) == False{} : Bool}) -> {visit(tm, late, ca, cb, t, 10n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, Se.tire(y), 10n <> done, todo, sold) : G.Work}:
  Se.quiet(10n, On.bare(Se.tire(y)), Pa.cells(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y), done, todo, sold, g)

def sleep_10(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Se.tire(y), 60n) == True{} : Bool}) -> {visit(tm, late, ca, cb, t, 10n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, Se.tire(y), done, M.swap(todo), sold) : G.Work}:
  Se.gone(10n, On.bare(Se.tire(y)), Pa.cells(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y), done, todo, sold, g)

def still_2(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {visit(tm, late, ca, cb, t, 2n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, 2n <> done, todo, sold) : G.Work}:
  {==}

def still_3(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {visit(tm, late, ca, cb, t, 3n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, 3n <> done, todo, sold) : G.Work}:
  {==}

def still_4(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {visit(tm, late, ca, cb, t, 4n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, 4n <> done, todo, sold) : G.Work}:
  {==}

def still_5(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {visit(tm, late, ca, cb, t, 5n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, 5n <> done, todo, sold) : G.Work}:
  {==}

def still_11(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {visit(tm, late, ca, cb, t, 11n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, 11n <> done, todo, sold) : G.Work}:
  {==}

# ---- Mixer A ----

# Its step without the offers from the store. rd: power, both items and room.
def cook_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> G.Moved:
  G.cook(able(late, t, k0, a0, s0), Rs.phase_weaver(), [a0, s0, k0], p0, tn0, Be.gain(tm), Be.full(tm), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold))

def rest_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {able(late, t, k0, a0, s0) == False{} : Bool}) -> {cook_a(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold) == G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, tn0}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)} : G.Moved}:
  %Equal.sym(Bool, able(late, t, k0, a0, s0), False{}, r) : {G.cook(_, Rs.phase_weaver(), [a0, s0, k0], p0, tn0, Be.gain(tm), Be.full(tm), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, tn0}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)} : G.Moved}
  {==}

def work_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {able(late, t, k0, a0, s0) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p0), Be.full(tm)) == True{} : Bool}) -> {cook_a(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold) == G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, M.lower(Be.after(tm, p0), Be.whole()), tn0}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)} : G.Moved}:
  %Equal.sym(Bool, able(late, t, k0, a0, s0), True{}, r) : {G.cook(_, Rs.phase_weaver(), [a0, s0, k0], p0, tn0, Be.gain(tm), Be.full(tm), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, M.lower(Be.after(tm, p0), Be.whole()), tn0}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)} : G.Moved}
  %Equal.sym(Bool, U32.is_lt(Be.after(tm, p0), Be.full(tm)), True{}, e) : {G.heat(_, Rs.phase_weaver(), [a0, s0, k0], Be.after(tm, p0), Be.full(tm), tn0, Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, M.lower(Be.after(tm, p0), Be.whole()), tn0}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)} : G.Moved}
  {==}

# The craft ends. got: what its offer to the neighbours gave.
def over_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {able(late, t, k0, a0, s0) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p0), Be.full(tm)) == False{} : Bool}, +got: Maybe<&2, G.Sent>, +h: {G.unload(Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), tn0, G.only(2n, None{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == got : Maybe<&2, G.Sent>}) ->
    {cook_a(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold) == G.crafted(got, Rs.phase_weaver(), [Nat.sub(a0, 10n), Nat.sub(s0, 4n), k0], M.lower((Be.after(tm, p0) - Be.full(tm) : U32), Be.whole()), tn0, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) : G.Moved}:
  +Z = {G.crafted(got, Rs.phase_weaver(), [Nat.sub(a0, 10n), Nat.sub(s0, 4n), k0], M.lower((Be.after(tm, p0) - Be.full(tm) : U32), Be.whole()), tn0, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) : G.Moved}
  %Equal.sym(Bool, able(late, t, k0, a0, s0), True{}, r) : {G.cook(_, Rs.phase_weaver(), [a0, s0, k0], p0, tn0, Be.gain(tm), Be.full(tm), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Z : G.Moved}
  %Equal.sym(Bool, U32.is_lt(Be.after(tm, p0), Be.full(tm)), False{}, e) : {G.heat(_, Rs.phase_weaver(), [a0, s0, k0], Be.after(tm, p0), Be.full(tm), tn0, Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Z : G.Moved}
  %Ta.sub_none(k0) : {G.heat(False{}, Rs.phase_weaver(), [a0, s0, k0], Be.after(tm, p0), Be.full(tm), tn0, Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.crafted(got, Rs.phase_weaver(), [Nat.sub(a0, 10n), Nat.sub(s0, 4n), _], M.lower((Be.after(tm, p0) - Be.full(tm) : U32), Be.whole()), tn0, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) : G.Moved}
  %h : {G.crafted(G.unload(Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), tn0, G.only(2n, None{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)), Rs.phase_weaver(), [Nat.sub(a0, 10n), Nat.sub(s0, 4n), Nat.sub(k0, 0n)], M.lower((Be.after(tm, p0) - Be.full(tm) : U32), Be.whole()), tn0, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.crafted(_, Rs.phase_weaver(), [Nat.sub(a0, 10n), Nat.sub(s0, 4n), Nat.sub(k0, 0n)], M.lower((Be.after(tm, p0) - Be.full(tm) : U32), Be.whole()), tn0, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) : G.Moved}
  {==}

# The whole visit: the step, then an offer from the store every fifth tick.
def visit_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {visit(tm, late, ca, cb, t, 0n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.settle(0n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), cook_a(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold))) : G.Work}:
  {==}

# ---- Mixer B ----

# Its step without the offers from the store. rd: power, both items and room.
def cook_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> G.Moved:
  G.cook(able(late, t, k1, a1, s1), Rs.phase_weaver(), [a1, s1, k1], p1, tn1, Be.gain(tm), Be.full(tm), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold))

def rest_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {able(late, t, k1, a1, s1) == False{} : Bool}) -> {cook_b(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold) == G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)} : G.Moved}:
  %Equal.sym(Bool, able(late, t, k1, a1, s1), False{}, r) : {G.cook(_, Rs.phase_weaver(), [a1, s1, k1], p1, tn1, Be.gain(tm), Be.full(tm), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)} : G.Moved}
  {==}

def work_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {able(late, t, k1, a1, s1) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p1), Be.full(tm)) == True{} : Bool}) -> {cook_b(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold) == G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, M.lower(Be.after(tm, p1), Be.whole()), tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)} : G.Moved}:
  %Equal.sym(Bool, able(late, t, k1, a1, s1), True{}, r) : {G.cook(_, Rs.phase_weaver(), [a1, s1, k1], p1, tn1, Be.gain(tm), Be.full(tm), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, M.lower(Be.after(tm, p1), Be.whole()), tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)} : G.Moved}
  %Equal.sym(Bool, U32.is_lt(Be.after(tm, p1), Be.full(tm)), True{}, e) : {G.heat(_, Rs.phase_weaver(), [a1, s1, k1], Be.after(tm, p1), Be.full(tm), tn1, Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, M.lower(Be.after(tm, p1), Be.whole()), tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)} : G.Moved}
  {==}

# The craft ends. got: what its offer to the neighbours gave.
def over_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {able(late, t, k1, a1, s1) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p1), Be.full(tm)) == False{} : Bool}, +got: Maybe<&2, G.Sent>, +h: {G.unload(Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), tn1, G.only(2n, None{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == got : Maybe<&2, G.Sent>}) ->
    {cook_b(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold) == G.crafted(got, Rs.phase_weaver(), [Nat.sub(a1, 10n), Nat.sub(s1, 4n), k1], M.lower((Be.after(tm, p1) - Be.full(tm) : U32), Be.whole()), tn1, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) : G.Moved}:
  +Z = {G.crafted(got, Rs.phase_weaver(), [Nat.sub(a1, 10n), Nat.sub(s1, 4n), k1], M.lower((Be.after(tm, p1) - Be.full(tm) : U32), Be.whole()), tn1, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) : G.Moved}
  %Equal.sym(Bool, able(late, t, k1, a1, s1), True{}, r) : {G.cook(_, Rs.phase_weaver(), [a1, s1, k1], p1, tn1, Be.gain(tm), Be.full(tm), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Z : G.Moved}
  %Equal.sym(Bool, U32.is_lt(Be.after(tm, p1), Be.full(tm)), False{}, e) : {G.heat(_, Rs.phase_weaver(), [a1, s1, k1], Be.after(tm, p1), Be.full(tm), tn1, Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == Z : G.Moved}
  %Ta.sub_none(k1) : {G.heat(False{}, Rs.phase_weaver(), [a1, s1, k1], Be.after(tm, p1), Be.full(tm), tn1, Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.crafted(got, Rs.phase_weaver(), [Nat.sub(a1, 10n), Nat.sub(s1, 4n), _], M.lower((Be.after(tm, p1) - Be.full(tm) : U32), Be.whole()), tn1, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) : G.Moved}
  %h : {G.crafted(G.unload(Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), tn1, G.only(2n, None{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)), Rs.phase_weaver(), [Nat.sub(a1, 10n), Nat.sub(s1, 4n), Nat.sub(k1, 0n)], M.lower((Be.after(tm, p1) - Be.full(tm) : U32), Be.whole()), tn1, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.crafted(_, Rs.phase_weaver(), [Nat.sub(a1, 10n), Nat.sub(s1, 4n), Nat.sub(k1, 0n)], M.lower((Be.after(tm, p1) - Be.full(tm) : U32), Be.whole()), tn1, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) : G.Moved}
  {==}

# The whole visit: the step, then an offer from the store every fifth tick.
def visit_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {visit(tm, late, ca, cb, t, 1n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)) == G.settle(1n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), cook_b(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold))) : G.Work}:
  {==}

# ---- Offers from the store ----

def no_dump(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +a: Nat, +s: Nat, +k: Nat, +p: U32, +tn: Nat, +w: G.Work, +h: {Bool.not(fire) || Nat.is_eq(k, 0n) == True{} : Bool}) ->
    {G.dump(fire, parts, t, me, near, G.Moved{Pa.mix(Pa.Mx{a, s, k, p, tn}), w}) == G.Moved{Pa.mix(Pa.Mx{a, s, k, p, tn}), w} : G.Moved}:
  match fire k:
    case False{} k:
      {==}
    case True{} 0n:
      {==}
    case True{} 1n++j:
      Empty.absurd({G.dump(True{}, parts, t, me, near, G.Moved{Pa.mix(Pa.Mx{a, s, 1n+j, p, tn}), w}) == G.Moved{Pa.mix(Pa.Mx{a, s, 1n+j, p, tn}), w} : G.Moved}, M.clash(h))

def dumps(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +a: Nat, +s: Nat, +k: Nat, +p: U32, +tn: Nat, +w: G.Work, +got: Maybe<&2, G.Sent>, +h: {G.unload(parts, t, me, near, tn, G.only(2n, None{}), w) == got : Maybe<&2, G.Sent>}) ->
    {G.dump(True{}, parts, t, me, near, G.Moved{Pa.mix(Pa.Mx{a, s, 1n+k, p, tn}), w}) == G.dumped(got, Rs.phase_weaver(), [a, s, 1n+k], p, tn, w) : G.Moved}:
  %h : {G.dumped(G.unload(parts, t, me, near, tn, G.only(2n, None{}), w), Rs.phase_weaver(), [a, s, 1n+k], p, tn, w) == G.dumped(_, Rs.phase_weaver(), [a, s, 1n+k], p, tn, w) : G.Moved}
  {==}
