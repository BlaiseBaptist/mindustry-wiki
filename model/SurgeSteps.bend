import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraOut.bend as Ou
import ./SurgeBeat.bend as Be
import ./SurgeOne.bend as On
import ./Timing.bend as T

# What each visit does to the 5x3 of SurgeOne.bend, in the short form of its state.
# Written by explore/surge/gen/gen_steps.py and fill.py.

def sides() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.West{}}]

def near(+codes: +List<Nat>) -> +List<B.Way>:
  B.permute(codes, sides())

def parts(+tm: M.Timing, +late: Bool, +codes: +List<Nat>) -> +List<G.Part>:
  On.parts(late, Be.gain(tm), Be.full(tm), near(codes))

def visit(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts(tm, late, codes), i), parts(tm, late, codes), t, i, w)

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
def rolls_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +sold2: Nat, +h: {G.roll(Li.load(0n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, nap}, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == G.Moved{Li.cell_of(0n, v), On.work(On.Mx{c1, c2, c3, c4, p, tn}, On.Bt{b, low, nap}, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, nap}, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{c1, c2, c3, c4, p, tn}, bt(v), B2, B3, B4, O, x1, x2, x3, x4, 1n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(0n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b, low, nap}, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)), G.Moved{Li.cell_of(0n, v), On.work(On.Mx{c1, c2, c3, c4, p, tn}, On.Bt{b, low, nap}, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold2)}, h) : {G.settle(1n, _) == On.work(On.Mx{c1, c2, c3, c4, p, tn}, bt(v), B2, B3, B4, O, x1, x2, x3, x4, 1n <> done, rest, sold2) : G.Work}
  bt_rest(1n, v, On.cells(On.Mx{c1, c2, c3, c4, p, tn}, On.Bt{b, low, nap}, B2, B3, B4, O, x1, x2, x3, x4), done, rest, sold2, 0n)

def idle_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.P0{}, low, nap}, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, B2, B3, B4, O, x1, x2, x3, x4, 1n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(1n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.P0{}, low, nap}, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)}) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, B2, B3, B4, O, x1, x2, x3, x4, 1n <> done, rest, sold) : G.Work}
  quiet(1n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.P0{}, low, nap}, B2, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

def sleep_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 1n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.P0{}, low, nap}, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, B2, B3, B4, O, x1, x2, x3, x4, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(1n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.P0{}, low, nap}, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)}) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, B2, B3, B4, O, x1, x2, x3, x4, done, M.swap(rest), sold) : G.Work}
  gone(1n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{Li.P0{}, low, nap}, B2, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

# ---- Block 2 ----

# A visit whose roll is known.
def rolls_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +sold2: Nat, +h: {G.roll(Li.load(1n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(2n, 0n, Game.East{}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, nap}, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == G.Moved{Li.cell_of(1n, v), On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, On.Bt{b, low, nap}, B3, B4, O, x1, x2, x3, x4, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, nap}, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, bt(v), B3, B4, O, x1, x2, x3, x4, 2n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(1n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(2n, 0n, Game.East{}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{b, low, nap}, B3, B4, O, x1, x2, x3, x4, done, rest, sold)), G.Moved{Li.cell_of(1n, v), On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, On.Bt{b, low, nap}, B3, B4, O, x1, x2, x3, x4, done, rest, sold2)}, h) : {G.settle(2n, _) == On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, bt(v), B3, B4, O, x1, x2, x3, x4, 2n <> done, rest, sold2) : G.Work}
  bt_rest(2n, v, On.cells(On.Mx{c1, c2, c3, c4, p, tn}, B1, On.Bt{b, low, nap}, B3, B4, O, x1, x2, x3, x4), done, rest, sold2, 1n)

def idle_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.P0{}, low, nap}, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.P0{}, M.one(), 1n+nap}, B3, B4, O, x1, x2, x3, x4, 2n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(2n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.P0{}, low, nap}, B3, B4, O, x1, x2, x3, x4, done, rest, sold)}) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.P0{}, M.one(), 1n+nap}, B3, B4, O, x1, x2, x3, x4, 2n <> done, rest, sold) : G.Work}
  quiet(2n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.P0{}, low, nap}, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

def sleep_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 2n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.P0{}, low, nap}, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.P0{}, M.one(), 1n+nap}, B3, B4, O, x1, x2, x3, x4, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(2n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.P0{}, low, nap}, B3, B4, O, x1, x2, x3, x4, done, rest, sold)}) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.P0{}, M.one(), 1n+nap}, B3, B4, O, x1, x2, x3, x4, done, M.swap(rest), sold) : G.Work}
  gone(2n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, On.Bt{Li.P0{}, low, nap}, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

# ---- Block 3 ----

# A visit whose roll is known.
def rolls_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +sold2: Nat, +h: {G.roll(Li.load(2n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(3n, 0n, Game.West{}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, nap}, B4, O, x1, x2, x3, x4, done, rest, sold)) == G.Moved{Li.cell_of(2n, v), On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, On.Bt{b, low, nap}, B4, O, x1, x2, x3, x4, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, nap}, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, bt(v), B4, O, x1, x2, x3, x4, 3n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(2n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(3n, 0n, Game.West{}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{b, low, nap}, B4, O, x1, x2, x3, x4, done, rest, sold)), G.Moved{Li.cell_of(2n, v), On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, On.Bt{b, low, nap}, B4, O, x1, x2, x3, x4, done, rest, sold2)}, h) : {G.settle(3n, _) == On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, bt(v), B4, O, x1, x2, x3, x4, 3n <> done, rest, sold2) : G.Work}
  bt_rest(3n, v, On.cells(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, On.Bt{b, low, nap}, B4, O, x1, x2, x3, x4), done, rest, sold2, 2n)

def idle_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.P0{}, low, nap}, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.P0{}, M.one(), 1n+nap}, B4, O, x1, x2, x3, x4, 3n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(3n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.P0{}, low, nap}, B4, O, x1, x2, x3, x4, done, rest, sold)}) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.P0{}, M.one(), 1n+nap}, B4, O, x1, x2, x3, x4, 3n <> done, rest, sold) : G.Work}
  quiet(3n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.P0{}, low, nap}, B4, O, x1, x2, x3, x4), done, rest, sold, g)

def sleep_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 3n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.P0{}, low, nap}, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.P0{}, M.one(), 1n+nap}, B4, O, x1, x2, x3, x4, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(3n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.P0{}, low, nap}, B4, O, x1, x2, x3, x4, done, rest, sold)}) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.P0{}, M.one(), 1n+nap}, B4, O, x1, x2, x3, x4, done, M.swap(rest), sold) : G.Work}
  gone(3n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, On.Bt{Li.P0{}, low, nap}, B4, O, x1, x2, x3, x4), done, rest, sold, g)

# ---- Block 4 ----

# A visit whose roll is known.
def rolls_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +sold2: Nat, +h: {G.roll(Li.load(3n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(4n, 0n, Game.West{}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, nap}, O, x1, x2, x3, x4, done, rest, sold)) == G.Moved{Li.cell_of(3n, v), On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, B3, On.Bt{b, low, nap}, O, x1, x2, x3, x4, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 4n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, nap}, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, B3, bt(v), O, x1, x2, x3, x4, 4n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(3n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(4n, 0n, Game.West{}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{b, low, nap}, O, x1, x2, x3, x4, done, rest, sold)), G.Moved{Li.cell_of(3n, v), On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, B3, On.Bt{b, low, nap}, O, x1, x2, x3, x4, done, rest, sold2)}, h) : {G.settle(4n, _) == On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, B3, bt(v), O, x1, x2, x3, x4, 4n <> done, rest, sold2) : G.Work}
  bt_rest(4n, v, On.cells(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, B3, On.Bt{b, low, nap}, O, x1, x2, x3, x4), done, rest, sold2, 3n)

def idle_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 4n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.P0{}, low, nap}, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x1, x2, x3, x4, 4n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(4n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.P0{}, low, nap}, O, x1, x2, x3, x4, done, rest, sold)}) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x1, x2, x3, x4, 4n <> done, rest, sold) : G.Work}
  quiet(4n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.P0{}, low, nap}, O, x1, x2, x3, x4), done, rest, sold, g)

def sleep_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 4n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.P0{}, low, nap}, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x1, x2, x3, x4, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(4n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.P0{}, low, nap}, O, x1, x2, x3, x4, done, rest, sold)}) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x1, x2, x3, x4, done, M.swap(rest), sold) : G.Work}
  gone(4n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, On.Bt{Li.P0{}, low, nap}, O, x1, x2, x3, x4), done, rest, sold, g)

# ---- Block 5 ----

# A visit whose roll is known.
def rolls_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +sold2: Nat, +h: {G.roll(Li.load(4n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(5n, 11n, Game.East{}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{b, low, nap}, x1, x2, x3, x4, done, rest, sold)) == G.Moved{Li.cell_of(4n, v), On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, B3, B4, On.Bt{b, low, nap}, x1, x2, x3, x4, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 5n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{b, low, nap}, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, B3, B4, bt(v), x1, x2, x3, x4, 5n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(4n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(5n, 11n, Game.East{}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{b, low, nap}, x1, x2, x3, x4, done, rest, sold)), G.Moved{Li.cell_of(4n, v), On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, B3, B4, On.Bt{b, low, nap}, x1, x2, x3, x4, done, rest, sold2)}, h) : {G.settle(5n, _) == On.work(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, B3, B4, bt(v), x1, x2, x3, x4, 5n <> done, rest, sold2) : G.Work}
  bt_rest(5n, v, On.cells(On.Mx{c1, c2, c3, c4, p, tn}, B1, B2, B3, B4, On.Bt{b, low, nap}, x1, x2, x3, x4), done, rest, sold2, 4n)

def idle_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 5n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, low, nap}, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), 1n+nap}, x1, x2, x3, x4, 5n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(5n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, low, nap}, x1, x2, x3, x4, done, rest, sold)}) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), 1n+nap}, x1, x2, x3, x4, 5n <> done, rest, sold) : G.Work}
  quiet(5n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, low, nap}, x1, x2, x3, x4), done, rest, sold, g)

def sleep_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 5n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, low, nap}, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), 1n+nap}, x1, x2, x3, x4, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(5n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, low, nap}, x1, x2, x3, x4, done, rest, sold)}) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), 1n+nap}, x1, x2, x3, x4, done, M.swap(rest), sold) : G.Work}
  gone(5n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, low, nap}, x1, x2, x3, x4), done, rest, sold, g)

# ---- The supply's belts: always empty ----

def tire(+nap: Nat) -> Nat:
  M.doze(Nat.is_lt(nap, 60n), nap)

def idle_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(tire(x1), 60n) == False{} : Bool}) -> {visit(tm, late, codes, t, 7n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, tire(x1), x2, x3, x4, 7n <> done, rest, sold) : G.Work}:
  quiet(7n, On.bare(tire(x1)), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

def sleep_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(tire(x1), 60n) == True{} : Bool}) -> {visit(tm, late, codes, t, 7n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, tire(x1), x2, x3, x4, done, M.swap(rest), sold) : G.Work}:
  gone(7n, On.bare(tire(x1)), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

def idle_8(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(tire(x2), 60n) == False{} : Bool}) -> {visit(tm, late, codes, t, 8n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, tire(x2), x3, x4, 8n <> done, rest, sold) : G.Work}:
  quiet(8n, On.bare(tire(x2)), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

def sleep_8(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(tire(x2), 60n) == True{} : Bool}) -> {visit(tm, late, codes, t, 8n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, tire(x2), x3, x4, done, M.swap(rest), sold) : G.Work}:
  gone(8n, On.bare(tire(x2)), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

def idle_9(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(tire(x3), 60n) == False{} : Bool}) -> {visit(tm, late, codes, t, 9n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, tire(x3), x4, 9n <> done, rest, sold) : G.Work}:
  quiet(9n, On.bare(tire(x3)), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

def sleep_9(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(tire(x3), 60n) == True{} : Bool}) -> {visit(tm, late, codes, t, 9n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, tire(x3), x4, done, M.swap(rest), sold) : G.Work}:
  gone(9n, On.bare(tire(x3)), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

def idle_10(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(tire(x4), 60n) == False{} : Bool}) -> {visit(tm, late, codes, t, 10n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, tire(x4), 10n <> done, rest, sold) : G.Work}:
  quiet(10n, On.bare(tire(x4)), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

def sleep_10(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(tire(x4), 60n) == True{} : Bool}) -> {visit(tm, late, codes, t, 10n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, tire(x4), done, M.swap(rest), sold) : G.Work}:
  gone(10n, On.bare(tire(x4)), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4), done, rest, sold, g)

def still_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat) -> {visit(tm, late, codes, t, 6n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, 6n <> done, rest, sold) : G.Work}:
  {==}

def still_11(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat) -> {visit(tm, late, codes, t, 11n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, 11n <> done, rest, sold) : G.Work}:
  {==}

# ---- The smelter ----

# Whether it works: power (from the second tick on) and all four items.
def ready(+late: Bool, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && True{}) && (Nat.is_le(3n, a1) && (Nat.is_le(4n, a2) && (Nat.is_le(2n, a3) && (Nat.is_le(3n, a4) && True{}))))

def dump_none(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +near: +List<B.Way>, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +w: G.Work) -> {G.dump(fire, parts, t, 0n, near, G.Moved{On.mix(On.Mx{a1, a2, a3, a4, p, tn}), w}) == G.Moved{On.mix(On.Mx{a1, a2, a3, a4, p, tn}), w} : G.Moved}:
  match fire:
    case True{}:
      {==}
    case False{}:
      {==}

# Whatever cook gives, if the store of surge alloy is empty then.
def mixed(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +todo: +List<Nat>,
  +h: {G.cook(ready(late, t, a1, a2, a3, a4), Rs.surge_smelter(), [a1, a2, a3, a4, 0n], p, tn, Be.gain(tm), Be.full(tm), parts(tm, late, codes), t, 0n, near(codes), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == G.Moved{On.mix(On.Mx{n1, n2, n3, n4, p2, tn2}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O2, x1, x2, x3, x4, done, todo, sold)} : G.Moved}) -> {visit(tm, late, codes, t, 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{n1, n2, n3, n4, p2, tn2}, B1, B2, B3, B4, O2, x1, x2, x3, x4, 0n <> done, todo, sold) : G.Work}:
  %Equal.sym(G.Moved, G.cook(ready(late, t, a1, a2, a3, a4), Rs.surge_smelter(), [a1, a2, a3, a4, 0n], p, tn, Be.gain(tm), Be.full(tm), parts(tm, late, codes), t, 0n, near(codes), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)), G.Moved{On.mix(On.Mx{n1, n2, n3, n4, p2, tn2}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O2, x1, x2, x3, x4, done, todo, sold)}, h) : {G.settle(0n, G.dump(B.fire_of(t), parts(tm, late, codes), t, 0n, near(codes), _)) == On.work(On.Mx{n1, n2, n3, n4, p2, tn2}, B1, B2, B3, B4, O2, x1, x2, x3, x4, 0n <> done, todo, sold) : G.Work}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), parts(tm, late, codes), t, 0n, near(codes), G.Moved{On.mix(On.Mx{n1, n2, n3, n4, p2, tn2}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O2, x1, x2, x3, x4, done, todo, sold)}), G.Moved{On.mix(On.Mx{n1, n2, n3, n4, p2, tn2}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O2, x1, x2, x3, x4, done, todo, sold)}, dump_none(B.fire_of(t), parts(tm, late, codes), t, near(codes), n1, n2, n3, n4, p2, tn2, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O2, x1, x2, x3, x4, done, todo, sold))) : {G.settle(0n, _) == On.work(On.Mx{n1, n2, n3, n4, p2, tn2}, B1, B2, B3, B4, O2, x1, x2, x3, x4, 0n <> done, todo, sold) : G.Work}
  {==}

def mix_rest(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r: {ready(late, t, a1, a2, a3, a4) == False{} : Bool}) -> {visit(tm, late, codes, t, 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, 0n <> done, rest, sold) : G.Work}:
  mixed(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold, a1, a2, a3, a4, p, tn, O, rest, (%Equal.sym(Bool, ready(late, t, a1, a2, a3, a4), False{}, r) : {G.cook(_, Rs.surge_smelter(), [a1, a2, a3, a4, 0n], p, tn, Be.gain(tm), Be.full(tm), parts(tm, late, codes), t, 0n, near(codes), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == G.Moved{On.mix(On.Mx{a1, a2, a3, a4, p, tn}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)} : G.Moved}; {==}))

def mix_on(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r: {ready(late, t, a1, a2, a3, a4) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == True{} : Bool}) -> {visit(tm, late, codes, t, 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{a1, a2, a3, a4, M.lower(Be.after(tm, p), Be.whole()), tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, 0n <> done, rest, sold) : G.Work}:
  mixed(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold, a1, a2, a3, a4, M.lower(Be.after(tm, p), Be.whole()), tn, O, rest,
    (%Equal.sym(Bool, ready(late, t, a1, a2, a3, a4), True{}, r) : {G.cook(_, Rs.surge_smelter(), [a1, a2, a3, a4, 0n], p, tn, Be.gain(tm), Be.full(tm), parts(tm, late, codes), t, 0n, near(codes), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == G.Moved{On.mix(On.Mx{a1, a2, a3, a4, M.lower(Be.after(tm, p), Be.whole()), tn}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)} : G.Moved};
     %Equal.sym(Bool, U32.is_lt(Be.after(tm, p), Be.full(tm)), True{}, e) : {G.heat(_, Rs.surge_smelter(), [a1, a2, a3, a4, 0n], Be.after(tm, p), Be.full(tm), tn, parts(tm, late, codes), t, 0n, near(codes), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)) == G.Moved{On.mix(On.Mx{a1, a2, a3, a4, M.lower(Be.after(tm, p), Be.whole()), tn}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, rest, sold)} : G.Moved}; {==}))

# ---- The end of a craft ----

def asks(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +b1: Li.Pos, +l1: U32, +n1: Nat, +b2: Li.Pos, +l2: U32, +n2: Nat, +b3: Li.Pos, +l3: U32, +n3: Nat, +b4: Li.Pos, +l4: U32, +n4: Nat, +on: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat) -> Ou.Every(parts(tm, late, codes), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, On.Bt{b1, l1, n1}, On.Bt{b2, l2, n2}, On.Bt{b3, l3, n3}, On.Bt{b4, l4, n4}, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4), B.plain(0n), G.only(4n, None{}), 5n, Game.East{}, 4n, sides()):
  ({==}, ({==}, ({==}, ({==}, (({==}, {==}), ({==}, Unit{}))))))

def asks_all(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, B1: On.Bt, B2: On.Bt, B3: On.Bt, B4: On.Bt, +on: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat) -> Ou.Every(parts(tm, late, codes), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4), B.plain(0n), G.only(4n, None{}), 5n, Game.East{}, 4n, sides()):
  match B1 B2 B3 B4:
    case On.Bt{+b1, +l1, +n1} On.Bt{+b2, +l2, +n2} On.Bt{+b3, +l3, +n3} On.Bt{+b4, +l4, +n4}:
      asks(tm, late, codes, t, a1, a2, a3, a4, p, tn, b1, l1, n1, b2, l2, n2, b3, l3, n3, b4, l4, n4, on, x1, x2, x3, x4)

def mix_over.at(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +on: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r: {ready(late, t, a1, a2, a3, a4) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, +k: Nat, +h: {G.scan(near(codes), tn, parts(tm, late, codes), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4), B.plain(0n), G.only(4n, None{})) == Some{G.Found{k, 5n, Game.East{}, 4n}} : Maybe<&2, G.Found>}) -> {visit(tm, late, codes, t, 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{Nat.sub(a1, 3n), Nat.sub(a2, 4n), Nat.sub(a3, 2n), Nat.sub(a4, 3n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k}, B1, B2, B3, B4, On.Bt{Li.P1{0}, M.one(), 0n}, x1, x2, x3, x4, 0n <> done, M.wake(Nat.is_eq(on, 60n), 5n, rest), sold) : G.Work}:
  mixed(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4, done, rest, sold, Nat.sub(a1, 3n), Nat.sub(a2, 4n), Nat.sub(a3, 2n), Nat.sub(a4, 3n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k, On.Bt{Li.P1{0}, M.one(), 0n}, M.wake(Nat.is_eq(on, 60n), 5n, rest),
    (%Equal.sym(Bool, ready(late, t, a1, a2, a3, a4), True{}, r) : {G.cook(_, Rs.surge_smelter(), [a1, a2, a3, a4, 0n], p, tn, Be.gain(tm), Be.full(tm), parts(tm, late, codes), t, 0n, near(codes), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4, done, rest, sold)) == G.Moved{On.mix(On.Mx{Nat.sub(a1, 3n), Nat.sub(a2, 4n), Nat.sub(a3, 2n), Nat.sub(a4, 3n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P1{0}, M.one(), 0n}, x1, x2, x3, x4, done, M.wake(Nat.is_eq(on, 60n), 5n, rest), sold)} : G.Moved};
     %Equal.sym(Bool, U32.is_lt(Be.after(tm, p), Be.full(tm)), False{}, e) : {G.heat(_, Rs.surge_smelter(), [a1, a2, a3, a4, 0n], Be.after(tm, p), Be.full(tm), tn, parts(tm, late, codes), t, 0n, near(codes), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4, done, rest, sold)) == G.Moved{On.mix(On.Mx{Nat.sub(a1, 3n), Nat.sub(a2, 4n), Nat.sub(a3, 2n), Nat.sub(a4, 3n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P1{0}, M.one(), 0n}, x1, x2, x3, x4, done, M.wake(Nat.is_eq(on, 60n), 5n, rest), sold)} : G.Moved};
     %Equal.sym(Maybe<&2, G.Found>, G.scan(near(codes), tn, parts(tm, late, codes), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4), B.plain(0n), G.only(4n, None{})), Some{G.Found{k, 5n, Game.East{}, 4n}}, h) :
       {G.crafted(G.emit(_, parts(tm, late, codes), t, B.plain(0n), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4, done, rest, sold)), Rs.surge_smelter(), [Nat.sub(a1, 3n), Nat.sub(a2, 4n), Nat.sub(a3, 2n), Nat.sub(a4, 3n), 0n], M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), tn, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4, done, rest, sold)) == G.Moved{On.mix(On.Mx{Nat.sub(a1, 3n), Nat.sub(a2, 4n), Nat.sub(a3, 2n), Nat.sub(a4, 3n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k}), On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P1{0}, M.one(), 0n}, x1, x2, x3, x4, done, M.wake(Nat.is_eq(on, 60n), 5n, rest), sold)} : G.Moved};
     {==}))

def Over(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +on: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat) -> Data:
  Sigma<&2, &2, Nat, k => {visit(tm, late, codes, t, 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4, done, rest, sold)) == On.work(On.Mx{Nat.sub(a1, 3n), Nat.sub(a2, 4n), Nat.sub(a3, 2n), Nat.sub(a4, 3n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k}, B1, B2, B3, B4, On.Bt{Li.P1{0}, M.one(), 0n}, x1, x2, x3, x4, 0n <> done, M.wake(Nat.is_eq(on, 60n), 5n, rest), sold) : G.Work}>

def mix_over.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +on: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r: {ready(late, t, a1, a2, a3, a4) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, f: Ou.Finds(G.scan(near(codes), tn, parts(tm, late, codes), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4), B.plain(0n), G.only(4n, None{})), 5n, Game.East{}, 4n)) -> Over(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, on, x1, x2, x3, x4, done, rest, sold):
  (+k, +h) = f
  (k, mix_over.at(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, on, x1, x2, x3, x4, done, rest, sold, r, e, k, h))

# The craft's end: the item goes to the outlet belt in every order of the neighbours.
def mix_over(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +on: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r: {ready(late, t, a1, a2, a3, a4) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}) -> Over(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, on, x1, x2, x3, x4, done, rest, sold):
  mix_over.go(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, on, x1, x2, x3, x4, done, rest, sold, r, e,
    Ou.scan_finds(codes, sides(), tn, parts(tm, late, codes), On.cells(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, On.Bt{Li.P0{}, M.one(), on}, x1, x2, x3, x4), B.plain(0n), G.only(4n, None{}), 5n, Game.East{}, 4n, asks_all(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, on, x1, x2, x3, x4), {==}))
