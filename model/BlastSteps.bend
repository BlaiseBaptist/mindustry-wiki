import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./BlastOne.bend as Bl
import ./PyraBeat.bend as Be
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOut.bend as Ou
import ./PyraSteps.bend as Ps
import ./Timing.bend as T

# What each visit does to the 4x2 of BlastOne.bend, in the short form of its state.
# Written by explore/blast/gen_steps.py and fill.py, after PyraSteps.bend.

def sides() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]

def near(+codes: +List<Nat>) -> +List<B.Way>:
  B.permute(codes, sides())

def parts(+tm: M.Timing, +late: Bool, +codes: +List<Nat>) -> +List<G.Part>:
  Bl.parts(late, Be.gain(tm), Be.full(tm), near(codes))


def visit(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts(tm, late, codes), i), parts(tm, late, codes), t, i, w)

# ---- Block 1 ----

# A visit whose roll is known.
def rolls_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +s2: Nat, +c2: Nat, +sold2: Nat, +h: {G.roll(Li.load(0n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, nap}, C, O, x, y, done, rest, sold)) == G.Moved{Li.cell_of(0n, v), Bl.work(Bl.Mx{s2, c2, p, tn}, On.Bt{b, low, nap}, C, O, x, y, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 1n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, nap}, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s2, c2, p, tn}, Ps.bt(v), C, O, x, y, 1n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(0n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, nap}, C, O, x, y, done, rest, sold)), G.Moved{Li.cell_of(0n, v), Bl.work(Bl.Mx{s2, c2, p, tn}, On.Bt{b, low, nap}, C, O, x, y, done, rest, sold2)}, h) : {G.settle(1n, _) == Bl.work(Bl.Mx{s2, c2, p, tn}, Ps.bt(v), C, O, x, y, 1n <> done, rest, sold2) : G.Work}
  Ps.bt_rest(1n, v, Bl.cells(Bl.Mx{s2, c2, p, tn}, On.Bt{b, low, nap}, C, O, x, y), done, rest, sold2, 0n)

def idle_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 1n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, O, x, y, 1n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(1n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, C, O, x, y, done, rest, sold)}) == Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, O, x, y, 1n <> done, rest, sold) : G.Work}
  Ps.quiet(1n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Bl.cells(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, C, O, x, y), done, rest, sold, g)

def sleep_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 1n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, O, x, y, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(1n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, C, O, x, y, done, rest, sold)}) == Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, O, x, y, done, M.swap(rest), sold) : G.Work}
  Ps.gone(1n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Bl.cells(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, low, nap}, C, O, x, y), done, rest, sold, g)

# ---- Block 2 ----

# A visit whose roll is known.
def rolls_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +s2: Nat, +c2: Nat, +sold2: Nat, +h: {G.roll(Li.load(2n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(2n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, nap}, O, x, y, done, rest, sold)) == G.Moved{Li.cell_of(2n, v), Bl.work(Bl.Mx{s2, c2, p, tn}, S, On.Bt{b, low, nap}, O, x, y, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, nap}, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s2, c2, p, tn}, S, Ps.bt(v), O, x, y, 2n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(2n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(2n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, nap}, O, x, y, done, rest, sold)), G.Moved{Li.cell_of(2n, v), Bl.work(Bl.Mx{s2, c2, p, tn}, S, On.Bt{b, low, nap}, O, x, y, done, rest, sold2)}, h) : {G.settle(2n, _) == Bl.work(Bl.Mx{s2, c2, p, tn}, S, Ps.bt(v), O, x, y, 2n <> done, rest, sold2) : G.Work}
  Ps.bt_rest(2n, v, Bl.cells(Bl.Mx{s2, c2, p, tn}, S, On.Bt{b, low, nap}, O, x, y), done, rest, sold2, 2n)

def idle_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x, y, 2n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(2n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, O, x, y, done, rest, sold)}) == Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x, y, 2n <> done, rest, sold) : G.Work}
  Ps.quiet(2n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Bl.cells(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, O, x, y), done, rest, sold, g)

def sleep_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x, y, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(2n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, O, x, y, done, rest, sold)}) == Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x, y, done, M.swap(rest), sold) : G.Work}
  Ps.gone(2n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Bl.cells(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, low, nap}, O, x, y), done, rest, sold, g)

# ---- Block 3 ----

# A visit whose roll is known.
def rolls_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +s2: Nat, +c2: Nat, +sold2: Nat, +h: {G.roll(Li.load(1n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(3n, 7n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, nap}, x, y, done, rest, sold)) == G.Moved{Li.cell_of(1n, v), Bl.work(Bl.Mx{s2, c2, p, tn}, S, C, On.Bt{b, low, nap}, x, y, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, nap}, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s2, c2, p, tn}, S, C, Ps.bt(v), x, y, 3n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(1n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, On.lane(3n, 7n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, nap}, x, y, done, rest, sold)), G.Moved{Li.cell_of(1n, v), Bl.work(Bl.Mx{s2, c2, p, tn}, S, C, On.Bt{b, low, nap}, x, y, done, rest, sold2)}, h) : {G.settle(3n, _) == Bl.work(Bl.Mx{s2, c2, p, tn}, S, C, Ps.bt(v), x, y, 3n <> done, rest, sold2) : G.Work}
  Ps.bt_rest(3n, v, Bl.cells(Bl.Mx{s2, c2, p, tn}, S, C, On.Bt{b, low, nap}, x, y), done, rest, sold2, 1n)

def idle_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, low, nap}, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, 3n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(3n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, low, nap}, x, y, done, rest, sold)}) == Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, 3n <> done, rest, sold) : G.Work}
  Ps.quiet(3n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Bl.cells(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, low, nap}, x, y), done, rest, sold, g)

def sleep_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, low, nap}, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(3n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, low, nap}, x, y, done, rest, sold)}) == Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, x, y, done, M.swap(rest), sold) : G.Work}
  Ps.gone(3n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Bl.cells(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, low, nap}, x, y), done, rest, sold, g)

# ---- The supply's belts: always empty ----

def idle_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Ps.tire(x), 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 5n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, Ps.tire(x), y, 5n <> done, rest, sold) : G.Work}:
  Ps.quiet(5n, On.bare(Ps.tire(x)), Bl.cells(Bl.Mx{s, c, p, tn}, S, C, O, x, y), done, rest, sold, g)

def sleep_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Ps.tire(x), 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 5n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, Ps.tire(x), y, done, M.swap(rest), sold) : G.Work}:
  Ps.gone(5n, On.bare(Ps.tire(x)), Bl.cells(Bl.Mx{s, c, p, tn}, S, C, O, x, y), done, rest, sold, g)

def idle_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Ps.tire(y), 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 6n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, Ps.tire(y), 6n <> done, rest, sold) : G.Work}:
  Ps.quiet(6n, On.bare(Ps.tire(y)), Bl.cells(Bl.Mx{s, c, p, tn}, S, C, O, x, y), done, rest, sold, g)

def sleep_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Ps.tire(y), 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 6n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, Ps.tire(y), done, M.swap(rest), sold) : G.Work}:
  Ps.gone(6n, On.bare(Ps.tire(y)), Bl.cells(Bl.Mx{s, c, p, tn}, S, C, O, x, y), done, rest, sold, g)

# ---- Blocks without an update ----

def still_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat) -> {visit(tm, late, codes, t, 4n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, 4n <> done, rest, sold) : G.Work}:
  {==}

def still_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat) -> {visit(tm, late, codes, t, 7n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, 7n <> done, rest, sold) : G.Work}:
  {==}

# ---- The mixer ----


# Whether the mixer works: power (from the second tick on) and both items.
def ready(+late: Bool, +t: B.Tick, +s: Nat, +c: Nat) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && True{}) && (Nat.is_le(1n, s) && (Nat.is_le(0n, 0n) && (Nat.is_le(1n, c) && True{})))

def dump_none(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +near: +List<B.Way>, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +w: G.Work) ->
    {G.dump(fire, parts, t, 0n, near, G.Moved{Bl.mix(Bl.Mx{s, c, p, tn}), w}) == G.Moved{Bl.mix(Bl.Mx{s, c, p, tn}), w} : G.Moved}:
  match fire:
    case True{}:
      {==}
    case False{}:
      {==}

# Whatever cook gives, if the store of blast compound is empty then.
def mixed(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +s2: Nat, +c2: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +todo: +List<Nat>,
  +h: {G.cook(ready(late, t, s, c), Rs.blast_mixer(), [s, 0n, c], p, tn, Be.gain(tm), Be.full(tm), parts(tm, late, codes), t, 0n, near(codes), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == G.Moved{Bl.mix(Bl.Mx{s2, c2, p2, tn2}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O2, x, y, done, todo, sold)} : G.Moved}) ->
    {visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s2, c2, p2, tn2}, S, C, O2, x, y, 0n <> done, todo, sold) : G.Work}:
  %Equal.sym(G.Moved, G.cook(ready(late, t, s, c), Rs.blast_mixer(), [s, 0n, c], p, tn, Be.gain(tm), Be.full(tm), parts(tm, late, codes), t, 0n, near(codes), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)), G.Moved{Bl.mix(Bl.Mx{s2, c2, p2, tn2}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O2, x, y, done, todo, sold)}, h) :
    {G.settle(0n, G.dump(B.fire_of(t), parts(tm, late, codes), t, 0n, near(codes), _)) == Bl.work(Bl.Mx{s2, c2, p2, tn2}, S, C, O2, x, y, 0n <> done, todo, sold) : G.Work}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), parts(tm, late, codes), t, 0n, near(codes), G.Moved{Bl.mix(Bl.Mx{s2, c2, p2, tn2}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O2, x, y, done, todo, sold)}), G.Moved{Bl.mix(Bl.Mx{s2, c2, p2, tn2}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O2, x, y, done, todo, sold)},
      dump_none(B.fire_of(t), parts(tm, late, codes), t, near(codes), s2, c2, p2, tn2, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O2, x, y, done, todo, sold))) :
    {G.settle(0n, _) == Bl.work(Bl.Mx{s2, c2, p2, tn2}, S, C, O2, x, y, 0n <> done, todo, sold) : G.Work}
  {==}

def mix_rest(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r: {ready(late, t, s, c) == False{} : Bool}) -> {visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, 0n <> done, rest, sold) : G.Work}:
  mixed(tm, late, codes, t, s, c, p, tn, S, C, O, x, y, done, rest, sold, s, c, p, tn, O, rest,
    (%Equal.sym(Bool, ready(late, t, s, c), False{}, r) : {G.cook(_, Rs.blast_mixer(), [s, 0n, c], p, tn, Be.gain(tm), Be.full(tm), parts(tm, late, codes), t, 0n, near(codes), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == G.Moved{Bl.mix(Bl.Mx{s, c, p, tn}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)} : G.Moved}; {==}))

def mix_on(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r: {ready(late, t, s, c) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == Bl.work(Bl.Mx{s, c, M.lower(Be.after(tm, p), Be.whole()), tn}, S, C, O, x, y, 0n <> done, rest, sold) : G.Work}:
  mixed(tm, late, codes, t, s, c, p, tn, S, C, O, x, y, done, rest, sold, s, c, M.lower(Be.after(tm, p), Be.whole()), tn, O, rest,
    (%Equal.sym(Bool, ready(late, t, s, c), True{}, r) : {G.cook(_, Rs.blast_mixer(), [s, 0n, c], p, tn, Be.gain(tm), Be.full(tm), parts(tm, late, codes), t, 0n, near(codes), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == G.Moved{Bl.mix(Bl.Mx{s, c, M.lower(Be.after(tm, p), Be.whole()), tn}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)} : G.Moved};
     %Equal.sym(Bool, U32.is_lt(Be.after(tm, p), Be.full(tm)), True{}, e) : {G.heat(_, Rs.blast_mixer(), [s, 0n, c], Be.after(tm, p), Be.full(tm), tn, parts(tm, late, codes), t, 0n, near(codes), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)) == G.Moved{Bl.mix(Bl.Mx{s, c, M.lower(Be.after(tm, p), Be.whole()), tn}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)} : G.Moved}; {==}))

# ---- The end of a craft ----


def asks(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +sb: Li.Pos, +sl: U32, +sn: Nat, +lb: Li.Pos, +ll: U32, +ln: Nat, +on: Nat, +x: Nat, +y: Nat) ->
    Ou.Every(parts(tm, late, codes), Bl.cells(Bl.Mx{s, c, p, tn}, On.Bt{sb, sl, sn}, On.Bt{lb, ll, ln}, On.Bt{Li.P0{}, M.one(), on}, x, y), B.plain(0n), G.only(1n, None{}), 3n, Game.East{}, 1n, sides()):
  ({==}, ({==}, (({==}, {==}), ({==}, Unit{}))))

def asks_all(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, S: On.Bt, C: On.Bt, +on: Nat, +x: Nat, +y: Nat) ->
    Ou.Every(parts(tm, late, codes), Bl.cells(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y), B.plain(0n), G.only(1n, None{}), 3n, Game.East{}, 1n, sides()):
  match S C:
    case On.Bt{+sb, +sl, +sn} On.Bt{+lb, +ll, +ln}:
      asks(tm, late, codes, t, s, c, p, tn, sb, sl, sn, lb, ll, ln, on, x, y)


def mix_over.at(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +on: Nat, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r: {ready(late, t, s, c) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, +k: Nat, +h: {G.scan(near(codes), tn, parts(tm, late, codes), Bl.cells(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y), B.plain(0n), G.only(1n, None{})) == Some{G.Found{k, 3n, Game.East{}, 1n}} : Maybe<&2, G.Found>}) ->
    {visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y, done, rest, sold)) == Bl.work(Bl.Mx{Nat.sub(s, 1n), Nat.sub(c, 1n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k}, S, C, On.Bt{Li.P1{0}, M.one(), 0n}, x, y, 0n <> done, M.wake(Nat.is_eq(on, 60n), 3n, rest), sold) : G.Work}:
  mixed(tm, late, codes, t, s, c, p, tn, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y, done, rest, sold, Nat.sub(s, 1n), Nat.sub(c, 1n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k, On.Bt{Li.P1{0}, M.one(), 0n}, M.wake(Nat.is_eq(on, 60n), 3n, rest),
    (%Equal.sym(Bool, ready(late, t, s, c), True{}, r) : {G.cook(_, Rs.blast_mixer(), [s, 0n, c], p, tn, Be.gain(tm), Be.full(tm), parts(tm, late, codes), t, 0n, near(codes), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y, done, rest, sold)) == G.Moved{Bl.mix(Bl.Mx{Nat.sub(s, 1n), Nat.sub(c, 1n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P1{0}, M.one(), 0n}, x, y, done, M.wake(Nat.is_eq(on, 60n), 3n, rest), sold)} : G.Moved};
     %Equal.sym(Bool, U32.is_lt(Be.after(tm, p), Be.full(tm)), False{}, e) : {G.heat(_, Rs.blast_mixer(), [s, 0n, c], Be.after(tm, p), Be.full(tm), tn, parts(tm, late, codes), t, 0n, near(codes), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y, done, rest, sold)) == G.Moved{Bl.mix(Bl.Mx{Nat.sub(s, 1n), Nat.sub(c, 1n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P1{0}, M.one(), 0n}, x, y, done, M.wake(Nat.is_eq(on, 60n), 3n, rest), sold)} : G.Moved};
     %Equal.sym(Maybe<&2, G.Found>, G.scan(near(codes), tn, parts(tm, late, codes), Bl.cells(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y), B.plain(0n), G.only(1n, None{})), Some{G.Found{k, 3n, Game.East{}, 1n}}, h) :
       {G.crafted(G.emit(_, parts(tm, late, codes), t, B.plain(0n), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y, done, rest, sold)), Rs.blast_mixer(), [Nat.sub(s, 1n), 0n, Nat.sub(c, 1n)], M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), tn, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y, done, rest, sold)) == G.Moved{Bl.mix(Bl.Mx{Nat.sub(s, 1n), Nat.sub(c, 1n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P1{0}, M.one(), 0n}, x, y, done, M.wake(Nat.is_eq(on, 60n), 3n, rest), sold)} : G.Moved};
     {==}))

def Over(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +on: Nat, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat) -> Data:
  Sigma<&2, &2, Nat, k => {visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y, done, rest, sold)) == Bl.work(Bl.Mx{Nat.sub(s, 1n), Nat.sub(c, 1n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k}, S, C, On.Bt{Li.P1{0}, M.one(), 0n}, x, y, 0n <> done, M.wake(Nat.is_eq(on, 60n), 3n, rest), sold) : G.Work}>

def mix_over.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +on: Nat, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r: {ready(late, t, s, c) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, f: Ou.Finds(G.scan(near(codes), tn, parts(tm, late, codes), Bl.cells(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y), B.plain(0n), G.only(1n, None{})), 3n, Game.East{}, 1n)) -> Over(tm, late, codes, t, s, c, p, tn, S, C, on, x, y, done, rest, sold):
  (+k, +h) = f
  (k, mix_over.at(tm, late, codes, t, s, c, p, tn, S, C, on, x, y, done, rest, sold, r, e, k, h))

# The craft's end: the item goes to the outlet belt in every order of the neighbours.
def mix_over(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +on: Nat, +x: Nat, +y: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r: {ready(late, t, s, c) == True{} : Bool}, +e: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}) -> Over(tm, late, codes, t, s, c, p, tn, S, C, on, x, y, done, rest, sold):
  mix_over.go(tm, late, codes, t, s, c, p, tn, S, C, on, x, y, done, rest, sold, r, e,
    Ou.scan_finds(codes, sides(), tn, parts(tm, late, codes), Bl.cells(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), on}, x, y), B.plain(0n), G.only(1n, None{}), 3n, Game.East{}, 1n, asks_all(tm, late, codes, t, s, c, p, tn, S, C, on, x, y), {==}))
