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
import ./PyraOut.bend as Ou
import ./Timing.bend as T

# What each visit does to the 4x2 of WeaverOne.bend, in the short form of its state.
# Written by explore/phase/gen_steps.py and fill.py.

def sides() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]

def near(+codes: +List<Nat>) -> +List<B.Way>:
  B.permute(codes, sides())

def parts(+tm: M.Timing, +late: Bool, +codes: +List<Nat>) -> +List<G.Part>:
  On.parts(late, Be.gain(tm), Be.full(tm), near(codes))

@def ENV = +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick
@def P = parts(tm, late, codes)
@def MIX = +a: Nat, +s: Nat, +p: U32, +tn: Nat
@def REST = +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat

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
def rolls_1(@ENV, @MIX, +O: On.Bt, +L: On.Bt, @REST, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Nat, +s2: Nat, +sold2: Nat, +h: {G.roll(Li.load(1n, b), nap, On.slow(), M.one(), @P, t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a, s, p, tn}, On.Bt{b, low, nap}, O, L, x, y, done, rest, sold)) == G.Moved{Li.cell_of(1n, v), On.work(On.Mx{a2, s2, p, tn}, On.Bt{b, low, nap}, O, L, x, y, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, p, tn}, On.Bt{b, low, nap}, O, L, x, y, done, rest, sold)) == On.work(On.Mx{a2, s2, p, tn}, bt(v), O, L, x, y, 1n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(1n, b), nap, On.slow(), M.one(), @P, t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a, s, p, tn}, On.Bt{b, low, nap}, O, L, x, y, done, rest, sold)), G.Moved{Li.cell_of(1n, v), On.work(On.Mx{a2, s2, p, tn}, On.Bt{b, low, nap}, O, L, x, y, done, rest, sold2)}, h) : {G.settle(1n, _) == On.work(On.Mx{a2, s2, p, tn}, bt(v), O, L, x, y, 1n <> done, rest, sold2) : G.Work}
  bt_rest(1n, v, On.cells(On.Mx{a2, s2, p, tn}, On.Bt{b, low, nap}, O, L, x, y), done, rest, sold2, 1n)

def idle_1(@ENV, @MIX, +O: On.Bt, +L: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, x, y, done, rest, sold)) == On.work(On.Mx{a, s, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, L, x, y, 1n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(1n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, x, y, done, rest, sold)}) == On.work(On.Mx{a, s, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, L, x, y, 1n <> done, rest, sold) : G.Work}
  quiet(1n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, x, y), done, rest, sold, g)

def sleep_1(@ENV, @MIX, +O: On.Bt, +L: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, x, y, done, rest, sold)) == On.work(On.Mx{a, s, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, L, x, y, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(1n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, x, y, done, rest, sold)}) == On.work(On.Mx{a, s, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, L, x, y, done, M.swap(rest), sold) : G.Work}
  gone(1n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, p, tn}, On.Bt{Li.P0{}, low, nap}, O, L, x, y), done, rest, sold, g)

# ---- Block 2 ----

# A visit whose roll is known.
def rolls_2(@ENV, @MIX, +S: On.Bt, +O: On.Bt, @REST, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Nat, +s2: Nat, +sold2: Nat, +h: {G.roll(Li.load(0n, b), nap, On.quick(), M.one(), @P, t, On.lane(2n, 0n, Game.East{}), On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{b, low, nap}, x, y, done, rest, sold)) == G.Moved{Li.cell_of(0n, v), On.work(On.Mx{a2, s2, p, tn}, S, O, On.Bt{b, low, nap}, x, y, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 2n, On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{b, low, nap}, x, y, done, rest, sold)) == On.work(On.Mx{a2, s2, p, tn}, S, O, bt(v), x, y, 2n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(0n, b), nap, On.quick(), M.one(), @P, t, On.lane(2n, 0n, Game.East{}), On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{b, low, nap}, x, y, done, rest, sold)), G.Moved{Li.cell_of(0n, v), On.work(On.Mx{a2, s2, p, tn}, S, O, On.Bt{b, low, nap}, x, y, done, rest, sold2)}, h) : {G.settle(2n, _) == On.work(On.Mx{a2, s2, p, tn}, S, O, bt(v), x, y, 2n <> done, rest, sold2) : G.Work}
  bt_rest(2n, v, On.cells(On.Mx{a2, s2, p, tn}, S, O, On.Bt{b, low, nap}, x, y), done, rest, sold2, 0n)

def idle_2(@ENV, @MIX, +S: On.Bt, +O: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 2n, On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, x, y, done, rest, sold)) == On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, 2n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(2n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, x, y, done, rest, sold)}) == On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, 2n <> done, rest, sold) : G.Work}
  quiet(2n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, x, y), done, rest, sold, g)

def sleep_2(@ENV, @MIX, +S: On.Bt, +O: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 2n, On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, x, y, done, rest, sold)) == On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(2n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, x, y, done, rest, sold)}) == On.work(On.Mx{a, s, p, tn}, S, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, done, M.swap(rest), sold) : G.Work}
  gone(2n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, p, tn}, S, O, On.Bt{Li.P0{}, low, nap}, x, y), done, rest, sold, g)

# ---- Block 3 ----

# A visit whose roll is known.
def rolls_3(@ENV, @MIX, +S: On.Bt, +L: On.Bt, @REST, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Nat, +s2: Nat, +sold2: Nat, +h: {G.roll(Li.load(2n, b), nap, On.slow(), M.one(), @P, t, On.lane(3n, 7n, Game.East{}), On.work(On.Mx{a, s, p, tn}, S, On.Bt{b, low, nap}, L, x, y, done, rest, sold)) == G.Moved{Li.cell_of(2n, v), On.work(On.Mx{a2, s2, p, tn}, S, On.Bt{b, low, nap}, L, x, y, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, p, tn}, S, On.Bt{b, low, nap}, L, x, y, done, rest, sold)) == On.work(On.Mx{a2, s2, p, tn}, S, bt(v), L, x, y, 3n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(2n, b), nap, On.slow(), M.one(), @P, t, On.lane(3n, 7n, Game.East{}), On.work(On.Mx{a, s, p, tn}, S, On.Bt{b, low, nap}, L, x, y, done, rest, sold)), G.Moved{Li.cell_of(2n, v), On.work(On.Mx{a2, s2, p, tn}, S, On.Bt{b, low, nap}, L, x, y, done, rest, sold2)}, h) : {G.settle(3n, _) == On.work(On.Mx{a2, s2, p, tn}, S, bt(v), L, x, y, 3n <> done, rest, sold2) : G.Work}
  bt_rest(3n, v, On.cells(On.Mx{a2, s2, p, tn}, S, On.Bt{b, low, nap}, L, x, y), done, rest, sold2, 2n)

def idle_3(@ENV, @MIX, +S: On.Bt, +L: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, x, y, done, rest, sold)) == On.work(On.Mx{a, s, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, L, x, y, 3n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(3n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, x, y, done, rest, sold)}) == On.work(On.Mx{a, s, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, L, x, y, 3n <> done, rest, sold) : G.Work}
  quiet(3n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, x, y), done, rest, sold, g)

def sleep_3(@ENV, @MIX, +S: On.Bt, +L: On.Bt, @REST, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, x, y, done, rest, sold)) == On.work(On.Mx{a, s, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, L, x, y, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(3n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(On.Mx{a, s, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, x, y, done, rest, sold)}) == On.work(On.Mx{a, s, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, L, x, y, done, M.swap(rest), sold) : G.Work}
  gone(3n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(On.Mx{a, s, p, tn}, S, On.Bt{Li.P0{}, low, nap}, L, x, y), done, rest, sold, g)

# ---- The supply's belts: always empty ----

def tire(+nap: Nat) -> Nat:
  M.doze(Nat.is_lt(nap, 60n), nap)

@def ALL = +S: On.Bt, +O: On.Bt, +L: On.Bt, @REST
@def MX = On.Mx{a, s, p, tn}
@def W = On.work(@MX, S, O, L, x, y, done, rest, sold)

def idle_5(@ENV, @MIX, @ALL, +g: {Nat.is_eq(tire(x), 60n) == False{} : Bool}) -> {visit(tm, late, codes, t, 5n, @W) == On.work(@MX, S, O, L, tire(x), y, 5n <> done, rest, sold) : G.Work}:
  quiet(5n, On.bare(tire(x)), On.cells(@MX, S, O, L, x, y), done, rest, sold, g)

def sleep_5(@ENV, @MIX, @ALL, +g: {Nat.is_eq(tire(x), 60n) == True{} : Bool}) -> {visit(tm, late, codes, t, 5n, @W) == On.work(@MX, S, O, L, tire(x), y, done, M.swap(rest), sold) : G.Work}:
  gone(5n, On.bare(tire(x)), On.cells(@MX, S, O, L, x, y), done, rest, sold, g)

def idle_6(@ENV, @MIX, @ALL, +g: {Nat.is_eq(tire(y), 60n) == False{} : Bool}) -> {visit(tm, late, codes, t, 6n, @W) == On.work(@MX, S, O, L, x, tire(y), 6n <> done, rest, sold) : G.Work}:
  quiet(6n, On.bare(tire(y)), On.cells(@MX, S, O, L, x, y), done, rest, sold, g)

def sleep_6(@ENV, @MIX, @ALL, +g: {Nat.is_eq(tire(y), 60n) == True{} : Bool}) -> {visit(tm, late, codes, t, 6n, @W) == On.work(@MX, S, O, L, x, tire(y), done, M.swap(rest), sold) : G.Work}:
  gone(6n, On.bare(tire(y)), On.cells(@MX, S, O, L, x, y), done, rest, sold, g)

# ---- Blocks without an update ----

def still_4(@ENV, @MIX, @ALL) -> {visit(tm, late, codes, t, 4n, @W) == On.work(@MX, S, O, L, x, y, 4n <> done, rest, sold) : G.Work}:
  {==}

def still_7(@ENV, @MIX, @ALL) -> {visit(tm, late, codes, t, 7n, @W) == On.work(@MX, S, O, L, x, y, 7n <> done, rest, sold) : G.Work}:
  {==}

# ---- The weaver ----

@def NEAR = near(codes)
@def ARGS = Rs.phase_weaver(), [a, s, 0n]

# Whether the weaver works: power (from the second tick on) and both items.
def ready(+late: Bool, +t: B.Tick, +a: Nat, +s: Nat) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && True{}) && (Nat.is_le(10n, a) && (Nat.is_le(4n, s) && True{}))

def dump_none(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +near: +List<B.Way>, @MIX, +w: G.Work) ->
    {G.dump(fire, parts, t, 0n, near, G.Moved{On.mix(@MX), w}) == G.Moved{On.mix(@MX), w} : G.Moved}:
  match fire:
    case True{}:
      {==}
    case False{}:
      {==}

# Whatever cook gives, if the store of phase fabric is empty then.
@def COOK = G.cook(ready(late, t, a, s), @ARGS, p, tn, Be.gain(tm), Be.full(tm), @P, t, 0n, @NEAR, @W)
@def M2 = On.Mx{a2, s2, p2, tn2}
@def W2 = On.work(@MX, S, O2, L, x, y, done, todo, sold)
@def END = On.work(@M2, S, O2, L, x, y, 0n <> done, todo, sold)
def mixed(@ENV, @MIX, @ALL, +a2: Nat, +s2: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +todo: +List<Nat>, +h: {@COOK == G.Moved{On.mix(@M2), @W2} : G.Moved}) ->
    {visit(tm, late, codes, t, 0n, @W) == @END : G.Work}:
  %Equal.sym(G.Moved, @COOK, G.Moved{On.mix(@M2), @W2}, h) : {G.settle(0n, G.dump(B.fire_of(t), @P, t, 0n, @NEAR, _)) == @END : G.Work}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), @P, t, 0n, @NEAR, G.Moved{On.mix(@M2), @W2}), G.Moved{On.mix(@M2), @W2}, dump_none(B.fire_of(t), @P, t, @NEAR, a2, s2, p2, tn2, @W2)) : {G.settle(0n, _) == @END : G.Work}
  {==}

@def C3 = Be.gain(tm), Be.full(tm), @P, t, 0n, @NEAR, @W
def mix_rest(@ENV, @MIX, @ALL, +r: {ready(late, t, a, s) == False{} : Bool}) -> {visit(tm, late, codes, t, 0n, @W) == On.work(@MX, S, O, L, x, y, 0n <> done, rest, sold) : G.Work}:
  mixed(tm, late, codes, t, a, s, p, tn, S, O, L, x, y, done, rest, sold, a, s, p, tn, O, rest,
    (%Equal.sym(Bool, ready(late, t, a, s), False{}, r) : {G.cook(_, @ARGS, p, tn, @C3) == G.Moved{On.mix(@MX), @W} : G.Moved}; {==}))

@def PN = M.lower(Be.after(tm, p), Be.whole())
@def MN = On.Mx{a, s, @PN, tn}
def mix_on(@ENV, @MIX, @ALL, +r: {ready(late, t, a, s) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 0n, @W) == On.work(@MN, S, O, L, x, y, 0n <> done, rest, sold) : G.Work}:
  mixed(tm, late, codes, t, a, s, p, tn, S, O, L, x, y, done, rest, sold, a, s, @PN, tn, O, rest,
    (%Equal.sym(Bool, ready(late, t, a, s), True{}, r) : {G.cook(_, @ARGS, p, tn, @C3) == G.Moved{On.mix(@MN), @W} : G.Moved};
     %Equal.sym(Bool, U32.is_lt(Be.after(tm, p), Be.full(tm)), True{}, e) : {G.heat(_, @ARGS, Be.after(tm, p), Be.full(tm), tn, @P, t, 0n, @NEAR, @W) == G.Moved{On.mix(@MN), @W} : G.Moved}; {==}))

# ---- The end of a craft ----

@def EMP = On.Bt{Li.P0{}, M.one(), on}
@def FULL = On.Bt{Li.P1{0}, M.one(), 0n}
@def WE = On.work(@MX, S, @EMP, L, x, y, done, rest, sold)
@def WOKE = M.wake(Nat.is_eq(on, 60n), 3n, rest)
@def GOT = On.work(@MX, S, @FULL, L, x, y, done, @WOKE, sold)
@def ASK = B.plain(0n), G.only(2n, None{})
@def TO = 3n, Game.East{}, 2n
@def SCAN = G.scan(@NEAR, tn, @P, On.cells(@MX, S, @EMP, L, x, y), @ASK)

def asks(@ENV, @MIX, +sb: Li.Pos, +sl: U32, +sn: Nat, +lb: Li.Pos, +ll: U32, +ln: Nat, +on: Nat, +x: Nat, +y: Nat) ->
    Ou.Every(@P, On.cells(@MX, On.Bt{sb, sl, sn}, @EMP, On.Bt{lb, ll, ln}, x, y), @ASK, @TO, sides()):
  ({==}, ({==}, (({==}, {==}), ({==}, Unit{}))))

def asks_all(@ENV, @MIX, S: On.Bt, L: On.Bt, +on: Nat, +x: Nat, +y: Nat) -> Ou.Every(@P, On.cells(@MX, S, @EMP, L, x, y), @ASK, @TO, sides()):
  match S L:
    case On.Bt{+sb, +sl, +sn} On.Bt{+lb, +ll, +ln}:
      asks(tm, late, codes, t, a, s, p, tn, sb, sl, sn, lb, ll, ln, on, x, y)

@def PO = M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())
@def MO = On.Mx{Nat.sub(a, 10n), Nat.sub(s, 4n), @PO, 1n+k}
@def OUTS = +S: On.Bt, +on: Nat, +L: On.Bt, @REST
@def OVER = {visit(tm, late, codes, t, 0n, @WE) == On.work(@MO, S, @FULL, L, x, y, 0n <> done, @WOKE, sold) : G.Work}
@def RE = +r: {ready(late, t, a, s) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}
@def CE = Be.gain(tm), Be.full(tm), @P, t, 0n, @NEAR, @WE

def mix_over.at(@ENV, @MIX, @OUTS, @RE, +k: Nat, +h: {@SCAN == Some{G.Found{k, @TO}} : Maybe<&2, G.Found>}) -> @OVER:
  mixed(tm, late, codes, t, a, s, p, tn, S, @EMP, L, x, y, done, rest, sold, Nat.sub(a, 10n), Nat.sub(s, 4n), @PO, 1n+k, @FULL, @WOKE,
    (%Equal.sym(Bool, ready(late, t, a, s), True{}, r) : {G.cook(_, @ARGS, p, tn, @CE) == G.Moved{On.mix(@MO), @GOT} : G.Moved};
     %Equal.sym(Bool, U32.is_lt(Be.after(tm, p), Be.full(tm)), False{}, e) : {G.heat(_, @ARGS, Be.after(tm, p), Be.full(tm), tn, @P, t, 0n, @NEAR, @WE) == G.Moved{On.mix(@MO), @GOT} : G.Moved};
     %Equal.sym(Maybe<&2, G.Found>, @SCAN, Some{G.Found{k, @TO}}, h) :
       {G.crafted(G.emit(_, @P, t, B.plain(0n), @WE), Rs.phase_weaver(), [Nat.sub(a, 10n), Nat.sub(s, 4n), 0n], @PO, tn, @WE) == G.Moved{On.mix(@MO), @GOT} : G.Moved};
     {==}))

@def ALLA = tm, late, codes, t, a, s, p, tn, S, on, L, x, y, done, rest, sold
def Over(@ENV, @MIX, @OUTS) -> Data:
  Sigma<&2, &2, Nat, k => @OVER>

def mix_over.go(@ENV, @MIX, @OUTS, @RE, f: Ou.Finds(@SCAN, @TO)) -> Over(@ALLA):
  (+k, +h) = f
  (k, mix_over.at(@ALLA, r, e, k, h))

# The craft's end: the item goes to the outlet belt in every order of the neighbours.
def mix_over(@ENV, @MIX, @OUTS, @RE) -> Over(@ALLA):
  mix_over.go(@ALLA, r, e, Ou.scan_finds(codes, sides(), tn, @P, On.cells(@MX, S, @EMP, L, x, y), @ASK, @TO, asks_all(tm, late, codes, t, a, s, p, tn, S, L, on, x, y), {==}))
