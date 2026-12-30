import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOut.bend as Ou
import ./Timing.bend as T

# What each visit does to the 4x2 of PyraOne.bend, in the short form of its state.
# Written by explore/pyratite/fill.py from explore/pyratite/src_bend.

def sides() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]

def near(+codes: +List<Nat>) -> +List<B.Way>:
  B.permute(codes, sides())

def parts(+tm: M.Timing, +late: Bool, +codes: +List<Nat>) -> +List<G.Part>:
  On.parts(late, Be.gain(tm), Be.full(tm), near(codes))

@def ENV = +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick
@def P = parts(tm, late, codes)
@def MIX = +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat
@def REST = +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat

def visit(@ENV, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, @P, i), @P, t, i, w)

# ---- Into the done list, or out of the order ----

def quiet(+i: Nat, +k: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +h: {G.cell_asleep(k) == False{} : Bool}) ->
    {G.settle(i, G.Moved{k, G.Work{cells, done, rest, sold, False{}, False{}}}) == G.Work{List.set(&2, G.Cell, cells, i, k), Con{i, done}, rest, sold, False{}, False{}} : G.Work}:
  %Equal.sym(Bool, G.cell_asleep(k), False{}, h) : {G.requeue(_, k, i, G.Work{cells, done, rest, sold, False{}, False{}}) == G.Work{List.set(&2, G.Cell, cells, i, k), Con{i, done}, rest, sold, False{}, False{}} : G.Work}
  {==}

def gone(+i: Nat, +k: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +h: {G.cell_asleep(k) == True{} : Bool}) ->
    {G.settle(i, G.Moved{k, G.Work{cells, done, rest, sold, False{}, False{}}}) == G.Work{List.set(&2, G.Cell, cells, i, k), done, M.swap(rest), sold, False{}, False{}} : G.Work}:
  %Equal.sym(Bool, G.cell_asleep(k), True{}, h) : {G.requeue(_, k, i, G.Work{cells, done, rest, sold, False{}, False{}}) == G.Work{List.set(&2, G.Cell, cells, i, k), done, M.swap(rest), sold, False{}, False{}} : G.Work}
  {==}

# ---- Belts ----

def bt(s: Li.Slid) -> On.Bt:
  match s:
    case Li.Slid{b, low, g}:
      On.Bt{b, low, 0n}

def bt_cell(+i: Nat, s: Li.Slid) -> {Li.cell_of(i, s) == On.belt(i, bt(s)) : G.Cell}:
  match s:
    case Li.Slid{b, low, g}:
      {==}

def bt_awake(+i: Nat, s: Li.Slid) -> {G.cell_asleep(On.belt(i, bt(s))) == False{} : Bool}:
  match s:
    case Li.Slid{b, low, g}:
      {==}

def bt_rest(+i: Nat, +v: Li.Slid, +cells: +List<G.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +item: Nat) ->
    {G.settle(i, G.Moved{Li.cell_of(item, v), G.Work{cells, done, rest, sold, False{}, False{}}}) == G.Work{List.set(&2, G.Cell, cells, i, On.belt(item, bt(v))), Con{i, done}, rest, sold, False{}, False{}} : G.Work}:
  %Equal.sym(G.Cell, Li.cell_of(item, v), On.belt(item, bt(v)), bt_cell(item, v)) : {G.settle(i, G.Moved{_, G.Work{cells, done, rest, sold, False{}, False{}}}) == G.Work{List.set(&2, G.Cell, cells, i, On.belt(item, bt(v))), Con{i, done}, rest, sold, False{}, False{}} : G.Work}
  quiet(i, On.belt(item, bt(v)), cells, done, rest, sold, bt_awake(item, v))

# ---- Block 1 ----

# A visit whose roll is known.
def rolls_1(@ENV, @MIX, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Nat, +s2: Nat, +c2: Nat, +sold2: Nat, +h: {G.roll(Li.load(1n, b), nap, On.slow(), M.one(), @P, t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, nap}, O, L, C, x, y, z, done, rest, sold)) == G.Moved{Li.cell_of(1n, v), On.work(On.Mx{a2, s2, c2, p, tn}, On.Bt{b, low, nap}, O, L, C, x, y, z, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, nap}, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a2, s2, c2, p, tn}, bt(v), O, L, C, x, y, z, 1n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(1n, b), nap, On.slow(), M.one(), @P, t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, nap}, O, L, C, x, y, z, done, rest, sold)), G.Moved{Li.cell_of(1n, v), On.work(On.Mx{a2, s2, c2, p, tn}, On.Bt{b, low, nap}, O, L, C, x, y, z, done, rest, sold2)}, h) : {G.settle(1n, _) == On.work(On.Mx{a2, s2, c2, p, tn}, bt(v), O, L, C, x, y, z, 1n <> done, rest, sold2) : G.Work}
  bt_rest(1n, v, On.cells(On.Mx{a2, s2, c2, p, tn}, On.Bt{b, low, nap}, O, L, C, x, y, z), done, rest, sold2, 1n)

def idle_1(@ENV, @MIX, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, L, C, x, y, z, 1n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(1n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, C, x, y, z, done, rest, sold)}) == On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, L, C, x, y, z, 1n <> done, rest, sold) : G.Work}
  quiet(1n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, C, x, y, z), done, rest, sold, g)

def sleep_1(@ENV, @MIX, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, L, C, x, y, z, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(1n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, C, x, y, z, done, rest, sold)}) == On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, L, C, x, y, z, done, M.swap(rest), sold) : G.Work}
  gone(1n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, C, x, y, z), done, rest, sold, g)

# ---- Block 5 ----

# A visit whose roll is known.
def rolls_5(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +C: On.Bt, @REST, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Nat, +s2: Nat, +c2: Nat, +sold2: Nat, +h: {G.roll(Li.load(0n, b), nap, On.quick(), M.one(), @P, t, On.lane(5n, 2n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, nap}, C, x, y, z, done, rest, sold)) == G.Moved{Li.cell_of(0n, v), On.work(On.Mx{a2, s2, c2, p, tn}, S, O, On.Bt{b, low, nap}, C, x, y, z, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 5n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, nap}, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a2, s2, c2, p, tn}, S, O, bt(v), C, x, y, z, 5n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(0n, b), nap, On.quick(), M.one(), @P, t, On.lane(5n, 2n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, nap}, C, x, y, z, done, rest, sold)), G.Moved{Li.cell_of(0n, v), On.work(On.Mx{a2, s2, c2, p, tn}, S, O, On.Bt{b, low, nap}, C, x, y, z, done, rest, sold2)}, h) : {G.settle(5n, _) == On.work(On.Mx{a2, s2, c2, p, tn}, S, O, bt(v), C, x, y, z, 5n <> done, rest, sold2) : G.Work}
  bt_rest(5n, v, On.cells(On.Mx{a2, s2, c2, p, tn}, S, O, On.Bt{b, low, nap}, C, x, y, z), done, rest, sold2, 0n)

def idle_5(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +C: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 5n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, x, y, z, 5n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(5n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, C, x, y, z, done, rest, sold)}) == On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, x, y, z, 5n <> done, rest, sold) : G.Work}
  quiet(5n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, C, x, y, z), done, rest, sold, g)

def sleep_5(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +C: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 5n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, x, y, z, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(5n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, C, x, y, z, done, rest, sold)}) == On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, x, y, z, done, M.swap(rest), sold) : G.Work}
  gone(5n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, C, x, y, z), done, rest, sold, g)

# ---- Block 6 ----

# A visit whose roll is known.
def rolls_6(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, @REST, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Nat, +s2: Nat, +c2: Nat, +sold2: Nat, +h: {G.roll(Li.load(2n, b), nap, On.quick(), M.one(), @P, t, On.lane(6n, 2n, Game.South{}), On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, nap}, x, y, z, done, rest, sold)) == G.Moved{Li.cell_of(2n, v), On.work(On.Mx{a2, s2, c2, p, tn}, S, O, L, On.Bt{b, low, nap}, x, y, z, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 6n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, nap}, x, y, z, done, rest, sold)) == On.work(On.Mx{a2, s2, c2, p, tn}, S, O, L, bt(v), x, y, z, 6n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(2n, b), nap, On.quick(), M.one(), @P, t, On.lane(6n, 2n, Game.South{}), On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, nap}, x, y, z, done, rest, sold)), G.Moved{Li.cell_of(2n, v), On.work(On.Mx{a2, s2, c2, p, tn}, S, O, L, On.Bt{b, low, nap}, x, y, z, done, rest, sold2)}, h) : {G.settle(6n, _) == On.work(On.Mx{a2, s2, c2, p, tn}, S, O, L, bt(v), x, y, z, 6n <> done, rest, sold2) : G.Work}
  bt_rest(6n, v, On.cells(On.Mx{a2, s2, c2, p, tn}, S, O, L, On.Bt{b, low, nap}, x, y, z), done, rest, sold2, 2n)

def idle_6(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 6n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, low, nap}, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, z, 6n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, low, nap}, x, y, z, done, rest, sold)}) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, z, 6n <> done, rest, sold) : G.Work}
  quiet(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, low, nap}, x, y, z), done, rest, sold, g)

def sleep_6(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 6n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, low, nap}, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, z, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, low, nap}, x, y, z, done, rest, sold)}) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, z, done, M.swap(rest), sold) : G.Work}
  gone(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, low, nap}, x, y, z), done, rest, sold, g)

# ---- Block 3 ----

# A visit whose roll is known.
def rolls_3(@ENV, @MIX, +S: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Nat, +s2: Nat, +c2: Nat, +sold2: Nat, +h: {G.roll(Li.load(3n, b), nap, On.slow(), M.one(), @P, t, On.lane(3n, 10n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, nap}, L, C, x, y, z, done, rest, sold)) == G.Moved{Li.cell_of(3n, v), On.work(On.Mx{a2, s2, c2, p, tn}, S, On.Bt{b, low, nap}, L, C, x, y, z, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, nap}, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a2, s2, c2, p, tn}, S, bt(v), L, C, x, y, z, 3n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(3n, b), nap, On.slow(), M.one(), @P, t, On.lane(3n, 10n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, nap}, L, C, x, y, z, done, rest, sold)), G.Moved{Li.cell_of(3n, v), On.work(On.Mx{a2, s2, c2, p, tn}, S, On.Bt{b, low, nap}, L, C, x, y, z, done, rest, sold2)}, h) : {G.settle(3n, _) == On.work(On.Mx{a2, s2, c2, p, tn}, S, bt(v), L, C, x, y, z, 3n <> done, rest, sold2) : G.Work}
  bt_rest(3n, v, On.cells(On.Mx{a2, s2, c2, p, tn}, S, On.Bt{b, low, nap}, L, C, x, y, z), done, rest, sold2, 3n)

def idle_3(@ENV, @MIX, +S: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, L, C, x, y, z, 3n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(3n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, C, x, y, z, done, rest, sold)}) == On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, L, C, x, y, z, 3n <> done, rest, sold) : G.Work}
  quiet(3n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, C, x, y, z), done, rest, sold, g)

def sleep_3(@ENV, @MIX, +S: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, L, C, x, y, z, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(3n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, C, x, y, z, done, rest, sold)}) == On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, L, C, x, y, z, done, M.swap(rest), sold) : G.Work}
  gone(3n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, C, x, y, z), done, rest, sold, g)

# ---- The supply's belts: always empty ----

def tire(+nap: Nat) -> Nat:
  M.doze(Nat.is_lt(nap, 60n), nap)

def idle_7(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +g: {Nat.is_eq(tire(x), 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 7n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, tire(x), y, z, 7n <> done, rest, sold) : G.Work}:
  quiet(7n, On.bare(tire(x)), On.cells(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z), done, rest, sold, g)

def sleep_7(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +g: {Nat.is_eq(tire(x), 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 7n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, tire(x), y, z, done, M.swap(rest), sold) : G.Work}:
  gone(7n, On.bare(tire(x)), On.cells(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z), done, rest, sold, g)

def idle_8(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +g: {Nat.is_eq(tire(y), 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 8n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, tire(y), z, 8n <> done, rest, sold) : G.Work}:
  quiet(8n, On.bare(tire(y)), On.cells(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z), done, rest, sold, g)

def sleep_8(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +g: {Nat.is_eq(tire(y), 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 8n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, tire(y), z, done, M.swap(rest), sold) : G.Work}:
  gone(8n, On.bare(tire(y)), On.cells(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z), done, rest, sold, g)

def idle_9(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +g: {Nat.is_eq(tire(z), 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 9n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, tire(z), 9n <> done, rest, sold) : G.Work}:
  quiet(9n, On.bare(tire(z)), On.cells(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z), done, rest, sold, g)

def sleep_9(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST, +g: {Nat.is_eq(tire(z), 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 9n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, tire(z), done, M.swap(rest), sold) : G.Work}:
  gone(9n, On.bare(tire(z)), On.cells(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z), done, rest, sold, g)

# ---- Blocks without an update ----

def still_2(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST) -> {visit(tm, late, codes, t, 2n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, 2n <> done, rest, sold) : G.Work}:
  {==}

def still_4(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST) -> {visit(tm, late, codes, t, 4n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, 4n <> done, rest, sold) : G.Work}:
  {==}

def still_10(@ENV, @MIX, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST) -> {visit(tm, late, codes, t, 10n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, rest, sold)) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, 10n <> done, rest, sold) : G.Work}:
  {==}

# ---- The mixer ----

@def ALL = +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, @REST
@def W = On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, rest, sold)
@def NEAR = near(codes)

# Whether the mixer works: power (from the second tick on) and all three items.
def ready(+late: Bool, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && True{}) && (Nat.is_le(2n, a) && (Nat.is_le(2n, s) && (Nat.is_le(1n, c) && True{})))

def dump_none(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +near: +List<B.Way>, @MIX, +w: G.Work) ->
    {G.dump(fire, parts, t, 0n, near, G.Moved{On.mix(On.Mx{a, s, c, p, tn}), w}) == G.Moved{On.mix(On.Mx{a, s, c, p, tn}), w} : G.Moved}:
  match fire:
    case True{}:
      {==}
    case False{}:
      {==}

# Whatever cook gives, if the store of pyratite is empty then.
def mixed(@ENV, @MIX, @ALL, +a2: Nat, +s2: Nat, +c2: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +todo: +List<Nat>,
  +h: {G.cook(ready(late, t, a, s, c), Rs.pyratite_mixer(), [a, s, c, 0n], p, tn, Be.gain(tm), Be.full(tm), @P, t, 0n, @NEAR, @W) == G.Moved{On.mix(On.Mx{a2, s2, c2, p2, tn2}), On.work(On.Mx{a, s, c, p, tn}, S, O2, L, C, x, y, z, done, todo, sold)} : G.Moved}) ->
    {visit(tm, late, codes, t, 0n, @W) == On.work(On.Mx{a2, s2, c2, p2, tn2}, S, O2, L, C, x, y, z, 0n <> done, todo, sold) : G.Work}:
  %Equal.sym(G.Moved, G.cook(ready(late, t, a, s, c), Rs.pyratite_mixer(), [a, s, c, 0n], p, tn, Be.gain(tm), Be.full(tm), @P, t, 0n, @NEAR, @W), G.Moved{On.mix(On.Mx{a2, s2, c2, p2, tn2}), On.work(On.Mx{a, s, c, p, tn}, S, O2, L, C, x, y, z, done, todo, sold)}, h) :
    {G.settle(0n, G.dump(B.fire_of(t), @P, t, 0n, @NEAR, _)) == On.work(On.Mx{a2, s2, c2, p2, tn2}, S, O2, L, C, x, y, z, 0n <> done, todo, sold) : G.Work}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), @P, t, 0n, @NEAR, G.Moved{On.mix(On.Mx{a2, s2, c2, p2, tn2}), On.work(On.Mx{a, s, c, p, tn}, S, O2, L, C, x, y, z, done, todo, sold)}), G.Moved{On.mix(On.Mx{a2, s2, c2, p2, tn2}), On.work(On.Mx{a, s, c, p, tn}, S, O2, L, C, x, y, z, done, todo, sold)},
      dump_none(B.fire_of(t), @P, t, @NEAR, a2, s2, c2, p2, tn2, On.work(On.Mx{a, s, c, p, tn}, S, O2, L, C, x, y, z, done, todo, sold))) :
    {G.settle(0n, _) == On.work(On.Mx{a2, s2, c2, p2, tn2}, S, O2, L, C, x, y, z, 0n <> done, todo, sold) : G.Work}
  {==}

def mix_rest(@ENV, @MIX, @ALL, +r: {ready(late, t, a, s, c) == False{} : Bool}) -> {visit(tm, late, codes, t, 0n, @W) == On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, 0n <> done, rest, sold) : G.Work}:
  mixed(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, rest, sold, a, s, c, p, tn, O, rest,
    (%Equal.sym(Bool, ready(late, t, a, s, c), False{}, r) : {G.cook(_, Rs.pyratite_mixer(), [a, s, c, 0n], p, tn, Be.gain(tm), Be.full(tm), @P, t, 0n, @NEAR, @W) == G.Moved{On.mix(On.Mx{a, s, c, p, tn}), @W} : G.Moved}; {==}))

def mix_on(@ENV, @MIX, @ALL, +r: {ready(late, t, a, s, c) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 0n, @W) == On.work(On.Mx{a, s, c, M.lower(Be.after(tm, p), Be.whole()), tn}, S, O, L, C, x, y, z, 0n <> done, rest, sold) : G.Work}:
  mixed(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, rest, sold, a, s, c, M.lower(Be.after(tm, p), Be.whole()), tn, O, rest,
    (%Equal.sym(Bool, ready(late, t, a, s, c), True{}, r) : {G.cook(_, Rs.pyratite_mixer(), [a, s, c, 0n], p, tn, Be.gain(tm), Be.full(tm), @P, t, 0n, @NEAR, @W) == G.Moved{On.mix(On.Mx{a, s, c, M.lower(Be.after(tm, p), Be.whole()), tn}), @W} : G.Moved};
     %Equal.sym(Bool, U32.is_lt(Be.after(tm, p), Be.full(tm)), True{}, e) : {G.heat(_, Rs.pyratite_mixer(), [a, s, c, 0n], Be.after(tm, p), Be.full(tm), tn, @P, t, 0n, @NEAR, @W) == G.Moved{On.mix(On.Mx{a, s, c, M.lower(Be.after(tm, p), Be.whole()), tn}), @W} : G.Moved}; {==}))

# ---- The end of a craft ----

@def EMP = On.Bt{Li.P0{}, M.one(), on}
@def WE = On.work(On.Mx{a, s, c, p, tn}, S, @EMP, L, C, x, y, z, done, rest, sold)
@def GOT = On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P1{0}, M.one(), 0n}, L, C, x, y, z, done, M.wake(Nat.is_eq(on, 60n), 3n, rest), sold)
@def SCAN = G.scan(@NEAR, tn, @P, On.cells(On.Mx{a, s, c, p, tn}, S, @EMP, L, C, x, y, z), B.plain(0n), G.only(3n, None{}))

def asks(@ENV, @MIX, +sb: Li.Pos, +sl: U32, +sn: Nat, +lb: Li.Pos, +ll: U32, +ln: Nat, +C: On.Bt, +on: Nat, +x: Nat, +y: Nat, +z: Nat) ->
    Ou.Every(@P, On.cells(On.Mx{a, s, c, p, tn}, On.Bt{sb, sl, sn}, @EMP, On.Bt{lb, ll, ln}, C, x, y, z), B.plain(0n), G.only(3n, None{}), 3n, Game.East{}, 3n, sides()):
  ({==}, ({==}, (({==}, {==}), ({==}, Unit{}))))

def asks_all(@ENV, @MIX, S: On.Bt, L: On.Bt, +C: On.Bt, +on: Nat, +x: Nat, +y: Nat, +z: Nat) ->
    Ou.Every(@P, On.cells(On.Mx{a, s, c, p, tn}, S, @EMP, L, C, x, y, z), B.plain(0n), G.only(3n, None{}), 3n, Game.East{}, 3n, sides()):
  match S L:
    case On.Bt{+sb, +sl, +sn} On.Bt{+lb, +ll, +ln}:
      asks(tm, late, codes, t, a, s, c, p, tn, sb, sl, sn, lb, ll, ln, C, on, x, y, z)

@def PO = M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())
@def MO = On.Mx{Nat.sub(a, 2n), Nat.sub(s, 2n), Nat.sub(c, 1n), @PO, 1n+k}
@def OUTS = +S: On.Bt, +on: Nat, +L: On.Bt, +C: On.Bt, @REST

def mix_over.at(@ENV, @MIX, @OUTS, +r: {ready(late, t, a, s, c) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, +k: Nat, +h: {@SCAN == Some{G.Found{k, 3n, Game.East{}, 3n}} : Maybe<&2, G.Found>}) ->
    {visit(tm, late, codes, t, 0n, @WE) == On.work(@MO, S, On.Bt{Li.P1{0}, M.one(), 0n}, L, C, x, y, z, 0n <> done, M.wake(Nat.is_eq(on, 60n), 3n, rest), sold) : G.Work}:
  mixed(tm, late, codes, t, a, s, c, p, tn, S, @EMP, L, C, x, y, z, done, rest, sold, Nat.sub(a, 2n), Nat.sub(s, 2n), Nat.sub(c, 1n), @PO, 1n+k, On.Bt{Li.P1{0}, M.one(), 0n}, M.wake(Nat.is_eq(on, 60n), 3n, rest),
    (%Equal.sym(Bool, ready(late, t, a, s, c), True{}, r) : {G.cook(_, Rs.pyratite_mixer(), [a, s, c, 0n], p, tn, Be.gain(tm), Be.full(tm), @P, t, 0n, @NEAR, @WE) == G.Moved{On.mix(@MO), @GOT} : G.Moved};
     %Equal.sym(Bool, U32.is_lt(Be.after(tm, p), Be.full(tm)), False{}, e) : {G.heat(_, Rs.pyratite_mixer(), [a, s, c, 0n], Be.after(tm, p), Be.full(tm), tn, @P, t, 0n, @NEAR, @WE) == G.Moved{On.mix(@MO), @GOT} : G.Moved};
     %Equal.sym(Maybe<&2, G.Found>, @SCAN, Some{G.Found{k, 3n, Game.East{}, 3n}}, h) :
       {G.crafted(G.emit(_, @P, t, B.plain(0n), @WE), Rs.pyratite_mixer(), [Nat.sub(a, 2n), Nat.sub(s, 2n), Nat.sub(c, 1n), 0n], @PO, tn, @WE) == G.Moved{On.mix(@MO), @GOT} : G.Moved};
     {==}))

def Over(@ENV, @MIX, @OUTS) -> Data:
  Sigma<&2, &2, Nat, k => {visit(tm, late, codes, t, 0n, @WE) == On.work(@MO, S, On.Bt{Li.P1{0}, M.one(), 0n}, L, C, x, y, z, 0n <> done, M.wake(Nat.is_eq(on, 60n), 3n, rest), sold) : G.Work}>

def mix_over.go(@ENV, @MIX, @OUTS, +r: {ready(late, t, a, s, c) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, f: Ou.Finds(@SCAN, 3n, Game.East{}, 3n)) -> Over(tm, late, codes, t, a, s, c, p, tn, S, on, L, C, x, y, z, done, rest, sold):
  (+k, +h) = f
  (k, mix_over.at(tm, late, codes, t, a, s, c, p, tn, S, on, L, C, x, y, z, done, rest, sold, r, e, k, h))

# The craft's end: the item goes to the outlet belt in every order of the neighbours.
def mix_over(@ENV, @MIX, @OUTS, +r: {ready(late, t, a, s, c) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}) -> Over(tm, late, codes, t, a, s, c, p, tn, S, on, L, C, x, y, z, done, rest, sold):
  mix_over.go(tm, late, codes, t, a, s, c, p, tn, S, on, L, C, x, y, z, done, rest, sold, r, e,
    Ou.scan_finds(codes, sides(), tn, @P, On.cells(On.Mx{a, s, c, p, tn}, S, @EMP, L, C, x, y, z), B.plain(0n), G.only(3n, None{}), 3n, Game.East{}, 3n, asks_all(tm, late, codes, t, a, s, c, p, tn, S, L, C, on, x, y, z), {==}))
