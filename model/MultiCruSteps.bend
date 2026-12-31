import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiCruOut.bend as Co
import ./MultiOne.bend as On
import ./MultiSteps.bend as Se
import ./PressClock.bend as Ck
import ./PyraLine.bend as Li
import ./Timing.bend as T

# What a visit of the update loop does to each block of the 3x4 for one crucible
# but the crucible itself (MultiCruOne.bend). Its craft clock is that of the
# graphite press: 90 ticks. Written by explore/multi/gen_cru_steps.py.


def near(+codes: +List<Nat>) -> +List<B.Way>:
  B.permute(codes, Co.sides())

def parts(+tm: M.Timing, +late: Bool, +codes: +List<Nat>) -> +List<G.Part>:
  Cu.parts(late, Ck.gain(tm), Ck.full(tm), near(codes))

def visit(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts(tm, late, codes), i), parts(tm, late, codes), t, i, w)

# ---- The sorters, the node and the sink ----

def still_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt) -> {visit(tm, late, codes, t, 1n, Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, O, z0, z1, z3, 1n <> done, rest, sold) : G.Work}:
  {==}

def still_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt) -> {visit(tm, late, codes, t, 2n, Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, O, z0, z1, z3, 2n <> done, rest, sold) : G.Work}:
  {==}

def still_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt) -> {visit(tm, late, codes, t, 3n, Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, O, z0, z1, z3, 3n <> done, rest, sold) : G.Work}:
  {==}

def still_11(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt) -> {visit(tm, late, codes, t, 11n, Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, O, z0, z1, z3, 11n <> done, rest, sold) : G.Work}:
  {==}

# ---- Belts ----

def lane4() -> B.Lane:
  B.Lane{4n, Some{3n}, Game.South{}}

def rolls_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +m2: Cu.Kt, +sold2: Nat, +h: {G.roll(Li.load(0n, b), nap, On.quick(), M.one(), parts(tm, late, codes), t, lane4(), Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)) == G.Moved{Li.cell_of(0n, v), Cu.work(m2, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 4n, Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m2, Se.bt(v), C, Y, O, z0, z1, z3, 4n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(0n, b), nap, On.quick(), M.one(), parts(tm, late, codes), t, lane4(), Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)), G.Moved{Li.cell_of(0n, v), Cu.work(m2, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold2)}, h) : {G.settle(4n, _) == Cu.work(m2, Se.bt(v), C, Y, O, z0, z1, z3, 4n <> done, rest, sold2) : G.Work}
  Se.bt_rest(4n, v, Cu.cells(m2, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3), done, rest, sold2, 0n)

def idle_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 4n, Cu.work(m, On.Bt{Li.P0{}, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, Y, O, z0, z1, z3, 4n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(4n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Cu.work(m, On.Bt{Li.P0{}, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)}) == Cu.work(m, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, Y, O, z0, z1, z3, 4n <> done, rest, sold) : G.Work}
  Se.quiet(4n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Cu.cells(m, On.Bt{Li.P0{}, low, nap}, C, Y, O, z0, z1, z3), done, rest, sold, g)

def sleep_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 4n, Cu.work(m, On.Bt{Li.P0{}, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, Y, O, z0, z1, z3, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(4n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Cu.work(m, On.Bt{Li.P0{}, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)}) == Cu.work(m, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, Y, O, z0, z1, z3, done, M.swap(rest), sold) : G.Work}
  Se.gone(4n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Cu.cells(m, On.Bt{Li.P0{}, low, nap}, C, Y, O, z0, z1, z3), done, rest, sold, g)

def lane5() -> B.Lane:
  B.Lane{5n, Some{1n}, Game.South{}}

def rolls_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +m2: Cu.Kt, +sold2: Nat, +h: {G.roll(Li.load(1n, b), nap, On.quick(), M.one(), parts(tm, late, codes), t, lane5(), Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold)) == G.Moved{Li.cell_of(1n, v), Cu.work(m2, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 5n, Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m2, S, Se.bt(v), Y, O, z0, z1, z3, 5n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(1n, b), nap, On.quick(), M.one(), parts(tm, late, codes), t, lane5(), Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold)), G.Moved{Li.cell_of(1n, v), Cu.work(m2, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold2)}, h) : {G.settle(5n, _) == Cu.work(m2, S, Se.bt(v), Y, O, z0, z1, z3, 5n <> done, rest, sold2) : G.Work}
  Se.bt_rest(5n, v, Cu.cells(m2, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3), done, rest, sold2, 1n)

def idle_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 5n, Cu.work(m, S, On.Bt{Li.P0{}, low, nap}, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, Y, O, z0, z1, z3, 5n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(5n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Cu.work(m, S, On.Bt{Li.P0{}, low, nap}, Y, O, z0, z1, z3, done, rest, sold)}) == Cu.work(m, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, Y, O, z0, z1, z3, 5n <> done, rest, sold) : G.Work}
  Se.quiet(5n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Cu.cells(m, S, On.Bt{Li.P0{}, low, nap}, Y, O, z0, z1, z3), done, rest, sold, g)

def sleep_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 5n, Cu.work(m, S, On.Bt{Li.P0{}, low, nap}, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, Y, O, z0, z1, z3, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(5n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Cu.work(m, S, On.Bt{Li.P0{}, low, nap}, Y, O, z0, z1, z3, done, rest, sold)}) == Cu.work(m, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, Y, O, z0, z1, z3, done, M.swap(rest), sold) : G.Work}
  Se.gone(5n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Cu.cells(m, S, On.Bt{Li.P0{}, low, nap}, Y, O, z0, z1, z3), done, rest, sold, g)

def lane6() -> B.Lane:
  B.Lane{6n, Some{3n}, Game.West{}}

def rolls_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +m2: Cu.Kt, +sold2: Nat, +h: {G.roll(Li.load(3n, b), nap, On.quick(), M.one(), parts(tm, late, codes), t, lane6(), Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold)) == G.Moved{Li.cell_of(3n, v), Cu.work(m2, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 6n, Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold)) == Cu.work(m2, S, C, Se.bt(v), O, z0, z1, z3, 6n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(3n, b), nap, On.quick(), M.one(), parts(tm, late, codes), t, lane6(), Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold)), G.Moved{Li.cell_of(3n, v), Cu.work(m2, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold2)}, h) : {G.settle(6n, _) == Cu.work(m2, S, C, Se.bt(v), O, z0, z1, z3, 6n <> done, rest, sold2) : G.Work}
  Se.bt_rest(6n, v, Cu.cells(m2, S, C, On.Bt{b, low, nap}, O, z0, z1, z3), done, rest, sold2, 3n)

def idle_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 6n, Cu.work(m, S, C, On.Bt{Li.P0{}, low, nap}, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, z0, z1, z3, 6n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Cu.work(m, S, C, On.Bt{Li.P0{}, low, nap}, O, z0, z1, z3, done, rest, sold)}) == Cu.work(m, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, z0, z1, z3, 6n <> done, rest, sold) : G.Work}
  Se.quiet(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Cu.cells(m, S, C, On.Bt{Li.P0{}, low, nap}, O, z0, z1, z3), done, rest, sold, g)

def sleep_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 6n, Cu.work(m, S, C, On.Bt{Li.P0{}, low, nap}, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, z0, z1, z3, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Cu.work(m, S, C, On.Bt{Li.P0{}, low, nap}, O, z0, z1, z3, done, rest, sold)}) == Cu.work(m, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, z0, z1, z3, done, M.swap(rest), sold) : G.Work}
  Se.gone(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Cu.cells(m, S, C, On.Bt{Li.P0{}, low, nap}, O, z0, z1, z3), done, rest, sold, g)

def lane7() -> B.Lane:
  B.Lane{7n, Some{11n}, Game.West{}}

def rolls_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +m2: Cu.Kt, +sold2: Nat, +h: {G.roll(Li.load(2n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, lane7(), Cu.work(m, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, sold)) == G.Moved{Li.cell_of(2n, v), Cu.work(m2, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 7n, Cu.work(m, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, sold)) == Cu.work(m2, S, C, Y, Se.bt(v), z0, z1, z3, 7n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(2n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, lane7(), Cu.work(m, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, sold)), G.Moved{Li.cell_of(2n, v), Cu.work(m2, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, sold2)}, h) : {G.settle(7n, _) == Cu.work(m2, S, C, Y, Se.bt(v), z0, z1, z3, 7n <> done, rest, sold2) : G.Work}
  Se.bt_rest(7n, v, Cu.cells(m2, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3), done, rest, sold2, 2n)

def idle_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 7n, Cu.work(m, S, C, Y, On.Bt{Li.P0{}, low, nap}, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, On.Bt{Li.P0{}, M.one(), 1n+nap}, z0, z1, z3, 7n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(7n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Cu.work(m, S, C, Y, On.Bt{Li.P0{}, low, nap}, z0, z1, z3, done, rest, sold)}) == Cu.work(m, S, C, Y, On.Bt{Li.P0{}, M.one(), 1n+nap}, z0, z1, z3, 7n <> done, rest, sold) : G.Work}
  Se.quiet(7n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Cu.cells(m, S, C, Y, On.Bt{Li.P0{}, low, nap}, z0, z1, z3), done, rest, sold, g)

def sleep_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 7n, Cu.work(m, S, C, Y, On.Bt{Li.P0{}, low, nap}, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, On.Bt{Li.P0{}, M.one(), 1n+nap}, z0, z1, z3, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(7n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Cu.work(m, S, C, Y, On.Bt{Li.P0{}, low, nap}, z0, z1, z3, done, rest, sold)}) == Cu.work(m, S, C, Y, On.Bt{Li.P0{}, M.one(), 1n+nap}, z0, z1, z3, done, M.swap(rest), sold) : G.Work}
  Se.gone(7n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Cu.cells(m, S, C, Y, On.Bt{Li.P0{}, low, nap}, z0, z1, z3), done, rest, sold, g)

# ---- The belts the supply stands on ----

def after(+i: Nat, c: Bool, +done: +List<Nat>) -> +List<Nat>:
  match c:
    case True{}:
      done
    case False{}:
      Con{i, done}

def supply_8(c: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +e: {Nat.is_eq(Se.tire(z0), 60n) == c : Bool}) ->
    {visit(tm, late, codes, t, 8n, Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, O, Se.tire(z0), z1, z3, after(8n, c, done), Se.left_5(c, rest), sold) : G.Work}:
  match c:
    case True{}:
      Se.gone(8n, G.Belt{G.Empty{}, M.one(), Se.tire(z0)}, Cu.cells(m, S, C, Y, O, z0, z1, z3), done, rest, sold, e)
    case False{}:
      Se.quiet(8n, G.Belt{G.Empty{}, M.one(), Se.tire(z0)}, Cu.cells(m, S, C, Y, O, z0, z1, z3), done, rest, sold, e)

def supply_9(c: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +e: {Nat.is_eq(Se.tire(z1), 60n) == c : Bool}) ->
    {visit(tm, late, codes, t, 9n, Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, O, z0, Se.tire(z1), z3, after(9n, c, done), Se.left_5(c, rest), sold) : G.Work}:
  match c:
    case True{}:
      Se.gone(9n, G.Belt{G.Empty{}, M.one(), Se.tire(z1)}, Cu.cells(m, S, C, Y, O, z0, z1, z3), done, rest, sold, e)
    case False{}:
      Se.quiet(9n, G.Belt{G.Empty{}, M.one(), Se.tire(z1)}, Cu.cells(m, S, C, Y, O, z0, z1, z3), done, rest, sold, e)

def supply_10(c: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +e: {Nat.is_eq(Se.tire(z3), 60n) == c : Bool}) ->
    {visit(tm, late, codes, t, 10n, Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, O, z0, z1, Se.tire(z3), after(10n, c, done), Se.left_5(c, rest), sold) : G.Work}:
  match c:
    case True{}:
      Se.gone(10n, G.Belt{G.Empty{}, M.one(), Se.tire(z3)}, Cu.cells(m, S, C, Y, O, z0, z1, z3), done, rest, sold, e)
    case False{}:
      Se.quiet(10n, G.Belt{G.Empty{}, M.one(), Se.tire(z3)}, Cu.cells(m, S, C, Y, O, z0, z1, z3), done, rest, sold, e)

# ---- The belts that bring sand, coal and pyratite ----

def add_to(k: Nat, m: Cu.Kt) -> Cu.Kt:
  match k m:
    case 0n Cu.Kt{s, c, k2, y, p, tn}:
      Cu.Kt{1n+s, c, k2, y, p, tn}
    case 1n Cu.Kt{s, c, k2, y, p, tn}:
      Cu.Kt{s, 1n+c, k2, y, p, tn}
    case 2n+j Cu.Kt{s, c, k2, y, p, tn}:
      Cu.Kt{s, c, k2, 1n+y, p, tn}

def has(k: Nat, m: Cu.Kt) -> Nat:
  match k m:
    case 0n Cu.Kt{s, c, k2, y, p, tn}:
      s
    case 1n Cu.Kt{s, c, k2, y, p, tn}:
      c
    case 2n+j Cu.Kt{s, c, k2, y, p, tn}:
      y

def in_4(room: Bool, m: Cu.Kt, S: On.Bt, C: On.Bt, Y: On.Bt, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(has(0n, m), 30n) == room : Bool}) ->
    {Li.offer(0n, parts(tm, late, codes), t, lane4(), Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == On.gave(room, Cu.work(add_to(0n, m), S, C, Y, O, z0, z1, z3, done, rest, sold)) : Maybe<&2, G.Work>}:
  match m S C Y:
    case Cu.Kt{+s, +c, +k, +y, +p, +tn} On.Bt{+Sb, +Sl, +Sn} On.Bt{+Cb, +Cl, +Cn} On.Bt{+Yb, +Yl, +Yn}:
      Cu.in_sand(room, s, c, k, y, p, tn, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, O, z0, z1, z3, done, rest, sold, late, Ck.gain(tm), Ck.full(tm), near(codes), t, e)

def stays_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.No(Li.at_end(b, On.quick()))) ->
    {visit(tm, late, codes, t, 4n, Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, Se.bt(Li.stay(b, On.quick())), C, Y, O, z0, z1, z3, 4n <> done, rest, sold) : G.Work}:
  rolls_4(tm, late, codes, t, m, z0, z1, z3, done, rest, sold, C, Y, O, b, low, nap, Li.stay(b, On.quick()), m, sold,
    Li.roll_stay(b, 0n, nap, On.quick(), parts(tm, late, codes), t, lane4(), Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold), n, Se.true_or(Li.at_end(b, On.quick()), Bool.not(Li.is_given(Li.offer(0n, parts(tm, late, codes), t, lane4(), Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)))), h)))

def goes_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.Yes(Li.at_end(b, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(b, On.quick()))), +e: M.Yes(Nat.is_lt(has(0n, m), 30n))) ->
    {visit(tm, late, codes, t, 4n, Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(add_to(0n, m), Se.bt(Li.pass(b, On.quick())), C, Y, O, z0, z1, z3, 4n <> done, rest, sold) : G.Work}:
  rolls_4(tm, late, codes, t, m, z0, z1, z3, done, rest, sold, C, Y, O, b, low, nap, Li.pass(b, On.quick()), add_to(0n, m), sold,
    Li.roll_pass(b, 0n, nap, On.quick(), parts(tm, late, codes), t, lane4(), Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold), Cu.work(add_to(0n, m), On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold), n, two, h,
      in_4(True{}, m, On.Bt{b, low, nap}, C, Y, tm, late, codes, t, O, z0, z1, z3, done, rest, sold, e)))

def waits_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +e: M.No(Nat.is_lt(has(0n, m), 30n))) ->
    {visit(tm, late, codes, t, 4n, Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, Se.bt(Li.stay(b, On.quick())), C, Y, O, z0, z1, z3, 4n <> done, rest, sold) : G.Work}:
  rolls_4(tm, late, codes, t, m, z0, z1, z3, done, rest, sold, C, Y, O, b, low, nap, Li.stay(b, On.quick()), m, sold,
    Li.roll_stay(b, 0n, nap, On.quick(), parts(tm, late, codes), t, lane4(), Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold), n, Se.or_true(Bool.not(Li.at_end(b, On.quick())), Bool.not(Li.is_given(Li.offer(0n, parts(tm, late, codes), t, lane4(), Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)))),
      (%Equal.sym(Maybe<&2, G.Work>, Li.offer(0n, parts(tm, late, codes), t, lane4(), Cu.work(m, On.Bt{b, low, nap}, C, Y, O, z0, z1, z3, done, rest, sold)), None{}, in_4(False{}, m, On.Bt{b, low, nap}, C, Y, tm, late, codes, t, O, z0, z1, z3, done, rest, sold, e)) : M.Yes(Bool.not(Li.is_given(_)))
        {==}))))

def in_5(room: Bool, m: Cu.Kt, S: On.Bt, C: On.Bt, Y: On.Bt, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(has(1n, m), 30n) == room : Bool}) ->
    {Li.offer(1n, parts(tm, late, codes), t, lane5(), Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == On.gave(room, Cu.work(add_to(1n, m), S, C, Y, O, z0, z1, z3, done, rest, sold)) : Maybe<&2, G.Work>}:
  match m S C Y:
    case Cu.Kt{+s, +c, +k, +y, +p, +tn} On.Bt{+Sb, +Sl, +Sn} On.Bt{+Cb, +Cl, +Cn} On.Bt{+Yb, +Yl, +Yn}:
      Cu.in_coal(room, s, c, k, y, p, tn, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, O, z0, z1, z3, done, rest, sold, late, Ck.gain(tm), Ck.full(tm), near(codes), t, e)

def stays_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.No(Li.at_end(b, On.quick()))) ->
    {visit(tm, late, codes, t, 5n, Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, Se.bt(Li.stay(b, On.quick())), Y, O, z0, z1, z3, 5n <> done, rest, sold) : G.Work}:
  rolls_5(tm, late, codes, t, m, z0, z1, z3, done, rest, sold, S, Y, O, b, low, nap, Li.stay(b, On.quick()), m, sold,
    Li.roll_stay(b, 1n, nap, On.quick(), parts(tm, late, codes), t, lane5(), Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold), n, Se.true_or(Li.at_end(b, On.quick()), Bool.not(Li.is_given(Li.offer(1n, parts(tm, late, codes), t, lane5(), Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold)))), h)))

def goes_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.Yes(Li.at_end(b, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(b, On.quick()))), +e: M.Yes(Nat.is_lt(has(1n, m), 30n))) ->
    {visit(tm, late, codes, t, 5n, Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(add_to(1n, m), S, Se.bt(Li.pass(b, On.quick())), Y, O, z0, z1, z3, 5n <> done, rest, sold) : G.Work}:
  rolls_5(tm, late, codes, t, m, z0, z1, z3, done, rest, sold, S, Y, O, b, low, nap, Li.pass(b, On.quick()), add_to(1n, m), sold,
    Li.roll_pass(b, 1n, nap, On.quick(), parts(tm, late, codes), t, lane5(), Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold), Cu.work(add_to(1n, m), S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold), n, two, h,
      in_5(True{}, m, S, On.Bt{b, low, nap}, Y, tm, late, codes, t, O, z0, z1, z3, done, rest, sold, e)))

def waits_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +e: M.No(Nat.is_lt(has(1n, m), 30n))) ->
    {visit(tm, late, codes, t, 5n, Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, Se.bt(Li.stay(b, On.quick())), Y, O, z0, z1, z3, 5n <> done, rest, sold) : G.Work}:
  rolls_5(tm, late, codes, t, m, z0, z1, z3, done, rest, sold, S, Y, O, b, low, nap, Li.stay(b, On.quick()), m, sold,
    Li.roll_stay(b, 1n, nap, On.quick(), parts(tm, late, codes), t, lane5(), Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold), n, Se.or_true(Bool.not(Li.at_end(b, On.quick())), Bool.not(Li.is_given(Li.offer(1n, parts(tm, late, codes), t, lane5(), Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold)))),
      (%Equal.sym(Maybe<&2, G.Work>, Li.offer(1n, parts(tm, late, codes), t, lane5(), Cu.work(m, S, On.Bt{b, low, nap}, Y, O, z0, z1, z3, done, rest, sold)), None{}, in_5(False{}, m, S, On.Bt{b, low, nap}, Y, tm, late, codes, t, O, z0, z1, z3, done, rest, sold, e)) : M.Yes(Bool.not(Li.is_given(_)))
        {==}))))

def in_6(room: Bool, m: Cu.Kt, S: On.Bt, C: On.Bt, Y: On.Bt, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(has(3n, m), 30n) == room : Bool}) ->
    {Li.offer(3n, parts(tm, late, codes), t, lane6(), Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == On.gave(room, Cu.work(add_to(3n, m), S, C, Y, O, z0, z1, z3, done, rest, sold)) : Maybe<&2, G.Work>}:
  match m S C Y:
    case Cu.Kt{+s, +c, +k, +y, +p, +tn} On.Bt{+Sb, +Sl, +Sn} On.Bt{+Cb, +Cl, +Cn} On.Bt{+Yb, +Yl, +Yn}:
      Cu.in_pyra(room, s, c, k, y, p, tn, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, O, z0, z1, z3, done, rest, sold, late, Ck.gain(tm), Ck.full(tm), near(codes), t, e)

def stays_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.No(Li.at_end(b, On.quick()))) ->
    {visit(tm, late, codes, t, 6n, Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Se.bt(Li.stay(b, On.quick())), O, z0, z1, z3, 6n <> done, rest, sold) : G.Work}:
  rolls_6(tm, late, codes, t, m, z0, z1, z3, done, rest, sold, S, C, O, b, low, nap, Li.stay(b, On.quick()), m, sold,
    Li.roll_stay(b, 3n, nap, On.quick(), parts(tm, late, codes), t, lane6(), Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold), n, Se.true_or(Li.at_end(b, On.quick()), Bool.not(Li.is_given(Li.offer(3n, parts(tm, late, codes), t, lane6(), Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold)))), h)))

def goes_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.Yes(Li.at_end(b, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(b, On.quick()))), +e: M.Yes(Nat.is_lt(has(3n, m), 30n))) ->
    {visit(tm, late, codes, t, 6n, Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold)) == Cu.work(add_to(3n, m), S, C, Se.bt(Li.pass(b, On.quick())), O, z0, z1, z3, 6n <> done, rest, sold) : G.Work}:
  rolls_6(tm, late, codes, t, m, z0, z1, z3, done, rest, sold, S, C, O, b, low, nap, Li.pass(b, On.quick()), add_to(3n, m), sold,
    Li.roll_pass(b, 3n, nap, On.quick(), parts(tm, late, codes), t, lane6(), Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold), Cu.work(add_to(3n, m), S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold), n, two, h,
      in_6(True{}, m, S, C, On.Bt{b, low, nap}, tm, late, codes, t, O, z0, z1, z3, done, rest, sold, e)))

def waits_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +e: M.No(Nat.is_lt(has(3n, m), 30n))) ->
    {visit(tm, late, codes, t, 6n, Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Se.bt(Li.stay(b, On.quick())), O, z0, z1, z3, 6n <> done, rest, sold) : G.Work}:
  rolls_6(tm, late, codes, t, m, z0, z1, z3, done, rest, sold, S, C, O, b, low, nap, Li.stay(b, On.quick()), m, sold,
    Li.roll_stay(b, 3n, nap, On.quick(), parts(tm, late, codes), t, lane6(), Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold), n, Se.or_true(Bool.not(Li.at_end(b, On.quick())), Bool.not(Li.is_given(Li.offer(3n, parts(tm, late, codes), t, lane6(), Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold)))),
      (%Equal.sym(Maybe<&2, G.Work>, Li.offer(3n, parts(tm, late, codes), t, lane6(), Cu.work(m, S, C, On.Bt{b, low, nap}, O, z0, z1, z3, done, rest, sold)), None{}, in_6(False{}, m, S, C, On.Bt{b, low, nap}, tm, late, codes, t, O, z0, z1, z3, done, rest, sold, e)) : M.Yes(Bool.not(Li.is_given(_)))
        {==}))))

# ---- The belt that takes the silicon: whatever comes to its end is out ----

def stays_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.No(Li.at_end(b, On.slow()))) ->
    {visit(tm, late, codes, t, 7n, Cu.work(m, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, Se.bt(Li.stay(b, On.slow())), z0, z1, z3, 7n <> done, rest, sold) : G.Work}:
  rolls_7(tm, late, codes, t, m, z0, z1, z3, done, rest, sold, S, C, Y, b, low, nap, Li.stay(b, On.slow()), m, sold,
    Li.roll_stay(b, 2n, nap, On.slow(), parts(tm, late, codes), t, lane7(), Cu.work(m, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, sold), n, Se.true_or(Li.at_end(b, On.slow()), Bool.not(Li.is_given(Li.offer(2n, parts(tm, late, codes), t, lane7(), Cu.work(m, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, sold)))), h)))

def goes_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.Yes(Li.at_end(b, On.slow())), +two: M.No(U32.is_le(M.one(), Li.second(b, On.slow())))) ->
    {visit(tm, late, codes, t, 7n, Cu.work(m, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, Se.bt(Li.pass(b, On.slow())), z0, z1, z3, 7n <> done, rest, 1n+sold) : G.Work}:
  rolls_7(tm, late, codes, t, m, z0, z1, z3, done, rest, sold, S, C, Y, b, low, nap, Li.pass(b, On.slow()), m, 1n+sold,
    Li.roll_pass(b, 2n, nap, On.slow(), parts(tm, late, codes), t, lane7(), Cu.work(m, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, sold), Cu.work(m, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, 1n+sold), n, two, h, {==}))
