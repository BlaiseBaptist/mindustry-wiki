import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiCruSteps.bend as Sc
import ./MultiDuoOne.bend as D
import ./MultiDuoTake.bend as Tk
import ./MultiOne.bend as On
import ./MultiSteps.bend as Se
import ./PyraLine.bend as Li
import ./Timing.bend as T

# What a visit of the update loop does to each block of the 6x4 for two crucibles
# but the crucibles (MultiDuoOne.bend). Written by explore/multi/gen_duo_steps.py.

def visit(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, D.parts(tm, late, na, nb), i), D.parts(tm, late, na, nb), t, i, w)

# ---- The gates, the sorter, the node and the sinks ----

def still_2(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt) -> {visit(tm, late, na, nb, t, 2n, D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, Y, z0, z1, z3, 2n <> done, rest, sold) : G.Work}:
  {==}

def still_3(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt) -> {visit(tm, late, na, nb, t, 3n, D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, Y, z0, z1, z3, 3n <> done, rest, sold) : G.Work}:
  {==}

def still_4(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt) -> {visit(tm, late, na, nb, t, 4n, D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, Y, z0, z1, z3, 4n <> done, rest, sold) : G.Work}:
  {==}

def still_5(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt) -> {visit(tm, late, na, nb, t, 5n, D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, Y, z0, z1, z3, 5n <> done, rest, sold) : G.Work}:
  {==}

def still_14(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt) -> {visit(tm, late, na, nb, t, 14n, D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, Y, z0, z1, z3, 14n <> done, rest, sold) : G.Work}:
  {==}

def still_15(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt) -> {visit(tm, late, na, nb, t, 15n, D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, Y, z0, z1, z3, 15n <> done, rest, sold) : G.Work}:
  {==}

# ---- Belts ----

def rolls_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Cu.Kt, +b2: Cu.Kt, +sold2: Nat, +g: {G.roll(Li.load(2n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, D.lane(6n, 14n, Game.North{}), D.work(a, b, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == G.Moved{Li.cell_of(2n, v), D.work(a2, b2, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a2, b2, Se.bt(v), Q, S, C, Y, z0, z1, z3, 6n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(2n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, D.lane(6n, 14n, Game.North{}), D.work(a, b, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold)), G.Moved{Li.cell_of(2n, v), D.work(a2, b2, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold2)}, g) : {G.settle(6n, _) == D.work(a2, b2, Se.bt(v), Q, S, C, Y, z0, z1, z3, 6n <> done, rest, sold2) : G.Work}
  Se.bt_rest(6n, v, D.cells(a2, b2, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3), done, rest, sold2, 2n)

def idle_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, On.Bt{Li.P0{}, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, On.Bt{Li.P0{}, M.one(), 1n+nap}, Q, S, C, Y, z0, z1, z3, 6n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, On.Bt{Li.P0{}, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold)}) == D.work(a, b, On.Bt{Li.P0{}, M.one(), 1n+nap}, Q, S, C, Y, z0, z1, z3, 6n <> done, rest, sold) : G.Work}
  Se.quiet(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, On.Bt{Li.P0{}, low, nap}, Q, S, C, Y, z0, z1, z3), done, rest, sold, g)

def sleep_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, On.Bt{Li.P0{}, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, On.Bt{Li.P0{}, M.one(), 1n+nap}, Q, S, C, Y, z0, z1, z3, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, On.Bt{Li.P0{}, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold)}) == D.work(a, b, On.Bt{Li.P0{}, M.one(), 1n+nap}, Q, S, C, Y, z0, z1, z3, done, M.swap(rest), sold) : G.Work}
  Se.gone(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, On.Bt{Li.P0{}, low, nap}, Q, S, C, Y, z0, z1, z3), done, rest, sold, g)

def rolls_7(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Cu.Kt, +b2: Cu.Kt, +sold2: Nat, +g: {G.roll(Li.load(2n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, D.lane(7n, 15n, Game.South{}), D.work(a, b, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold)) == G.Moved{Li.cell_of(2n, v), D.work(a2, b2, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, na, nb, t, 7n, D.work(a, b, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a2, b2, O, Se.bt(v), S, C, Y, z0, z1, z3, 7n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(2n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, D.lane(7n, 15n, Game.South{}), D.work(a, b, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold)), G.Moved{Li.cell_of(2n, v), D.work(a2, b2, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold2)}, g) : {G.settle(7n, _) == D.work(a2, b2, O, Se.bt(v), S, C, Y, z0, z1, z3, 7n <> done, rest, sold2) : G.Work}
  Se.bt_rest(7n, v, D.cells(a2, b2, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3), done, rest, sold2, 2n)

def idle_7(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 7n, D.work(a, b, O, On.Bt{Li.P0{}, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, S, C, Y, z0, z1, z3, 7n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(7n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, On.Bt{Li.P0{}, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold)}) == D.work(a, b, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, S, C, Y, z0, z1, z3, 7n <> done, rest, sold) : G.Work}
  Se.quiet(7n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, On.Bt{Li.P0{}, low, nap}, S, C, Y, z0, z1, z3), done, rest, sold, g)

def sleep_7(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 7n, D.work(a, b, O, On.Bt{Li.P0{}, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, S, C, Y, z0, z1, z3, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(7n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, On.Bt{Li.P0{}, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold)}) == D.work(a, b, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, S, C, Y, z0, z1, z3, done, M.swap(rest), sold) : G.Work}
  Se.gone(7n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, On.Bt{Li.P0{}, low, nap}, S, C, Y, z0, z1, z3), done, rest, sold, g)

def rolls_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Cu.Kt, +b2: Cu.Kt, +sold2: Nat, +g: {G.roll(Li.load(0n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, D.lane(8n, 5n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold)) == G.Moved{Li.cell_of(0n, v), D.work(a2, b2, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, na, nb, t, 8n, D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a2, b2, O, Q, Se.bt(v), C, Y, z0, z1, z3, 8n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(0n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, D.lane(8n, 5n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold)), G.Moved{Li.cell_of(0n, v), D.work(a2, b2, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold2)}, g) : {G.settle(8n, _) == D.work(a2, b2, O, Q, Se.bt(v), C, Y, z0, z1, z3, 8n <> done, rest, sold2) : G.Work}
  Se.bt_rest(8n, v, D.cells(a2, b2, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3), done, rest, sold2, 0n)

def idle_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 8n, D.work(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, Y, z0, z1, z3, 8n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(8n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, C, Y, z0, z1, z3, done, rest, sold)}) == D.work(a, b, O, Q, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, Y, z0, z1, z3, 8n <> done, rest, sold) : G.Work}
  Se.quiet(8n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, C, Y, z0, z1, z3), done, rest, sold, g)

def sleep_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 8n, D.work(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, Y, z0, z1, z3, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(8n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, C, Y, z0, z1, z3, done, rest, sold)}) == D.work(a, b, O, Q, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, Y, z0, z1, z3, done, M.swap(rest), sold) : G.Work}
  Se.gone(8n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, C, Y, z0, z1, z3), done, rest, sold, g)

def rolls_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Cu.Kt, +b2: Cu.Kt, +sold2: Nat, +g: {G.roll(Li.load(1n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, D.lane(9n, 2n, Game.North{}), D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold)) == G.Moved{Li.cell_of(1n, v), D.work(a2, b2, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, na, nb, t, 9n, D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold)) == D.work(a2, b2, O, Q, S, Se.bt(v), Y, z0, z1, z3, 9n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(1n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, D.lane(9n, 2n, Game.North{}), D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold)), G.Moved{Li.cell_of(1n, v), D.work(a2, b2, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold2)}, g) : {G.settle(9n, _) == D.work(a2, b2, O, Q, S, Se.bt(v), Y, z0, z1, z3, 9n <> done, rest, sold2) : G.Work}
  Se.bt_rest(9n, v, D.cells(a2, b2, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3), done, rest, sold2, 1n)

def idle_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 9n, D.work(a, b, O, Q, S, On.Bt{Li.P0{}, low, nap}, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, Y, z0, z1, z3, 9n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(9n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, Q, S, On.Bt{Li.P0{}, low, nap}, Y, z0, z1, z3, done, rest, sold)}) == D.work(a, b, O, Q, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, Y, z0, z1, z3, 9n <> done, rest, sold) : G.Work}
  Se.quiet(9n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, Q, S, On.Bt{Li.P0{}, low, nap}, Y, z0, z1, z3), done, rest, sold, g)

def sleep_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 9n, D.work(a, b, O, Q, S, On.Bt{Li.P0{}, low, nap}, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, Y, z0, z1, z3, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(9n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, Q, S, On.Bt{Li.P0{}, low, nap}, Y, z0, z1, z3, done, rest, sold)}) == D.work(a, b, O, Q, S, On.Bt{Li.P0{}, M.one(), 1n+nap}, Y, z0, z1, z3, done, M.swap(rest), sold) : G.Work}
  Se.gone(9n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, Q, S, On.Bt{Li.P0{}, low, nap}, Y, z0, z1, z3), done, rest, sold, g)

def rolls_10(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Cu.Kt, +b2: Cu.Kt, +sold2: Nat, +g: {G.roll(Li.load(3n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, D.lane(10n, 3n, Game.North{}), D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold)) == G.Moved{Li.cell_of(3n, v), D.work(a2, b2, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, na, nb, t, 10n, D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold)) == D.work(a2, b2, O, Q, S, C, Se.bt(v), z0, z1, z3, 10n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(3n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, D.lane(10n, 3n, Game.North{}), D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold)), G.Moved{Li.cell_of(3n, v), D.work(a2, b2, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold2)}, g) : {G.settle(10n, _) == D.work(a2, b2, O, Q, S, C, Se.bt(v), z0, z1, z3, 10n <> done, rest, sold2) : G.Work}
  Se.bt_rest(10n, v, D.cells(a2, b2, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3), done, rest, sold2, 3n)

def idle_10(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 10n, D.work(a, b, O, Q, S, C, On.Bt{Li.P0{}, low, nap}, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, z0, z1, z3, 10n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(10n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, Q, S, C, On.Bt{Li.P0{}, low, nap}, z0, z1, z3, done, rest, sold)}) == D.work(a, b, O, Q, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, z0, z1, z3, 10n <> done, rest, sold) : G.Work}
  Se.quiet(10n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, Q, S, C, On.Bt{Li.P0{}, low, nap}, z0, z1, z3), done, rest, sold, g)

def sleep_10(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 10n, D.work(a, b, O, Q, S, C, On.Bt{Li.P0{}, low, nap}, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, z0, z1, z3, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(10n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, Q, S, C, On.Bt{Li.P0{}, low, nap}, z0, z1, z3, done, rest, sold)}) == D.work(a, b, O, Q, S, C, On.Bt{Li.P0{}, M.one(), 1n+nap}, z0, z1, z3, done, M.swap(rest), sold) : G.Work}
  Se.gone(10n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, Q, S, C, On.Bt{Li.P0{}, low, nap}, z0, z1, z3), done, rest, sold, g)

# ---- The belts the supply stands on ----

def supply_11(c: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +e: {Nat.is_eq(Se.tire(z0), 60n) == c : Bool}) ->
    {visit(tm, late, na, nb, t, 11n, D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, Y, Se.tire(z0), z1, z3, Sc.after(11n, c, done), Se.left_5(c, rest), sold) : G.Work}:
  match c:
    case True{}:
      Se.gone(11n, G.Belt{G.Empty{}, M.one(), Se.tire(z0)}, D.cells(a, b, O, Q, S, C, Y, z0, z1, z3), done, rest, sold, e)
    case False{}:
      Se.quiet(11n, G.Belt{G.Empty{}, M.one(), Se.tire(z0)}, D.cells(a, b, O, Q, S, C, Y, z0, z1, z3), done, rest, sold, e)

def supply_12(c: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +e: {Nat.is_eq(Se.tire(z1), 60n) == c : Bool}) ->
    {visit(tm, late, na, nb, t, 12n, D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, Y, z0, Se.tire(z1), z3, Sc.after(12n, c, done), Se.left_5(c, rest), sold) : G.Work}:
  match c:
    case True{}:
      Se.gone(12n, G.Belt{G.Empty{}, M.one(), Se.tire(z1)}, D.cells(a, b, O, Q, S, C, Y, z0, z1, z3), done, rest, sold, e)
    case False{}:
      Se.quiet(12n, G.Belt{G.Empty{}, M.one(), Se.tire(z1)}, D.cells(a, b, O, Q, S, C, Y, z0, z1, z3), done, rest, sold, e)

def supply_13(c: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +e: {Nat.is_eq(Se.tire(z3), 60n) == c : Bool}) ->
    {visit(tm, late, na, nb, t, 13n, D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, Y, z0, z1, Se.tire(z3), Sc.after(13n, c, done), Se.left_5(c, rest), sold) : G.Work}:
  match c:
    case True{}:
      Se.gone(13n, G.Belt{G.Empty{}, M.one(), Se.tire(z3)}, D.cells(a, b, O, Q, S, C, Y, z0, z1, z3), done, rest, sold, e)
    case False{}:
      Se.quiet(13n, G.Belt{G.Empty{}, M.one(), Se.tire(z3)}, D.cells(a, b, O, Q, S, C, Y, z0, z1, z3), done, rest, sold, e)

# ---- The belts that bring sand, coal and pyratite ----

def goes_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.quick())))) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, Se.bt(Li.pass(h, On.quick())), Q, S, C, Y, z0, z1, z3, 6n <> done, rest, 1n+sold) : G.Work}:
  rolls_6(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, Q, S, C, Y, h, low, nap, Li.pass(h, On.quick()), a, b, 1n+sold,
    Li.roll_pass(h, 2n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(6n, 14n, Game.North{}), D.work(a, b, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold), D.work(a, b, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, 1n+sold), n, two, g, {==}))

def stays_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.No(Li.at_end(h, On.quick()))) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, Se.bt(Li.stay(h, On.quick())), Q, S, C, Y, z0, z1, z3, 6n <> done, rest, sold) : G.Work}:
  rolls_6(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, Q, S, C, Y, h, low, nap, Li.stay(h, On.quick()), a, b, sold,
    Li.roll_stay(h, 2n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(6n, 14n, Game.North{}), D.work(a, b, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold), n, Se.true_or(Li.at_end(h, On.quick()), Bool.not(Li.is_given(Li.offer(2n, D.parts(tm, late, na, nb), t, D.lane(6n, 14n, Game.North{}), D.work(a, b, On.Bt{h, low, nap}, Q, S, C, Y, z0, z1, z3, done, rest, sold)))), g)))

def goes_7(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.quick())))) ->
    {visit(tm, late, na, nb, t, 7n, D.work(a, b, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Se.bt(Li.pass(h, On.quick())), S, C, Y, z0, z1, z3, 7n <> done, rest, 1n+sold) : G.Work}:
  rolls_7(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, S, C, Y, h, low, nap, Li.pass(h, On.quick()), a, b, 1n+sold,
    Li.roll_pass(h, 2n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(7n, 15n, Game.South{}), D.work(a, b, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold), D.work(a, b, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3, done, rest, 1n+sold), n, two, g, {==}))

def stays_7(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.No(Li.at_end(h, On.quick()))) ->
    {visit(tm, late, na, nb, t, 7n, D.work(a, b, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Se.bt(Li.stay(h, On.quick())), S, C, Y, z0, z1, z3, 7n <> done, rest, sold) : G.Work}:
  rolls_7(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, S, C, Y, h, low, nap, Li.stay(h, On.quick()), a, b, sold,
    Li.roll_stay(h, 2n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(7n, 15n, Game.South{}), D.work(a, b, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold), n, Se.true_or(Li.at_end(h, On.quick()), Bool.not(Li.is_given(Li.offer(2n, D.parts(tm, late, na, nb), t, D.lane(7n, 15n, Game.South{}), D.work(a, b, O, On.Bt{h, low, nap}, S, C, Y, z0, z1, z3, done, rest, sold)))), g)))

def in_8(r1: Bool, r2: Bool, a: Cu.Kt, b: Cu.Kt, O: On.Bt, Q: On.Bt, S: On.Bt, C: On.Bt, Y: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat,
  +e1: {Nat.is_lt(Sc.has(0n, a), 30n) == r1 : Bool}, +e2: {Nat.is_lt(Sc.has(0n, b), 30n) == r2 : Bool}) -> {Li.offer(0n, D.parts(tm, late, na, nb), t, D.lane(8n, 5n, Game.South{}), D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.either(r1, r2, D.work(Sc.add_to(0n, a), b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold), D.work(a, Sc.add_to(0n, b), O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) : Maybe<&2, G.Work>}:
  match r1 r2 a b O Q S C Y:
    case +r1 +r2 Cu.Kt{+as, +ac, +ak, +ay, +ap, +at} Cu.Kt{+bs, +bc, +bk, +by, +bp, +bt} On.Bt{+h0, +l0, +n0} On.Bt{+h1, +l1, +n1} On.Bt{+h2, +l2, +n2} On.Bt{+h3, +l3, +n3} On.Bt{+h4, +l4, +n4}:
      Tk.offer_8(r1, r2, tm, late, na, nb, t, as, ac, ak, ay, ap, at, bs, bc, bk, by, bp, bt, h0, l0, n0, h1, l1, n1, h2, l2, n2, h3, l3, n3, h4, l4, n4, z0, z1, z3, done, rest, sold, e1, e2)

def first_8(+r2: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.quick()))), +e1: {Nat.is_lt(Sc.has(0n, a), 30n) == True{} : Bool}, +e2: {Nat.is_lt(Sc.has(0n, b), 30n) == r2 : Bool}) ->
    {visit(tm, late, na, nb, t, 8n, D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold)) == D.work(Sc.add_to(0n, a), b, O, Q, Se.bt(Li.pass(h, On.quick())), C, Y, z0, z1, z3, 8n <> done, rest, sold) : G.Work}:
  rolls_8(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, C, Y, h, low, nap, Li.pass(h, On.quick()), Sc.add_to(0n, a), b, sold,
    Li.roll_pass(h, 0n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(8n, 5n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold), D.work(Sc.add_to(0n, a), b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold), n, two, g, in_8(True{}, r2, a, b, O, Q, On.Bt{h, low, nap}, C, Y, tm, late, na, nb, t, z0, z1, z3, done, rest, sold, e1, e2)))

def second_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.quick()))), +e1: {Nat.is_lt(Sc.has(0n, a), 30n) == False{} : Bool}, +e2: {Nat.is_lt(Sc.has(0n, b), 30n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 8n, D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, Sc.add_to(0n, b), O, Q, Se.bt(Li.pass(h, On.quick())), C, Y, z0, z1, z3, 8n <> done, rest, sold) : G.Work}:
  rolls_8(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, C, Y, h, low, nap, Li.pass(h, On.quick()), a, Sc.add_to(0n, b), sold,
    Li.roll_pass(h, 0n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(8n, 5n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold), D.work(a, Sc.add_to(0n, b), O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold), n, two, g, in_8(False{}, True{}, a, b, O, Q, On.Bt{h, low, nap}, C, Y, tm, late, na, nb, t, z0, z1, z3, done, rest, sold, e1, e2)))

def waits_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +e1: {Nat.is_lt(Sc.has(0n, a), 30n) == False{} : Bool}, +e2: {Nat.is_lt(Sc.has(0n, b), 30n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 8n, D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, Se.bt(Li.stay(h, On.quick())), C, Y, z0, z1, z3, 8n <> done, rest, sold) : G.Work}:
  rolls_8(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, C, Y, h, low, nap, Li.stay(h, On.quick()), a, b, sold,
    Li.roll_stay(h, 0n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(8n, 5n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold), n, Se.or_true(Bool.not(Li.at_end(h, On.quick())), Bool.not(Li.is_given(Li.offer(0n, D.parts(tm, late, na, nb), t, D.lane(8n, 5n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold)))),
      (%Equal.sym(Maybe<&2, G.Work>, Li.offer(0n, D.parts(tm, late, na, nb), t, D.lane(8n, 5n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold)), None{}, in_8(False{}, False{}, a, b, O, Q, On.Bt{h, low, nap}, C, Y, tm, late, na, nb, t, z0, z1, z3, done, rest, sold, e1, e2)) : M.Yes(Bool.not(Li.is_given(_)))
        {==}))))

def stays_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.No(Li.at_end(h, On.quick()))) ->
    {visit(tm, late, na, nb, t, 8n, D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, Se.bt(Li.stay(h, On.quick())), C, Y, z0, z1, z3, 8n <> done, rest, sold) : G.Work}:
  rolls_8(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, C, Y, h, low, nap, Li.stay(h, On.quick()), a, b, sold,
    Li.roll_stay(h, 0n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(8n, 5n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold), n, Se.true_or(Li.at_end(h, On.quick()), Bool.not(Li.is_given(Li.offer(0n, D.parts(tm, late, na, nb), t, D.lane(8n, 5n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, C, Y, z0, z1, z3, done, rest, sold)))), g)))

def in_9(r1: Bool, r2: Bool, a: Cu.Kt, b: Cu.Kt, O: On.Bt, Q: On.Bt, S: On.Bt, C: On.Bt, Y: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat,
  +e1: {Nat.is_lt(Sc.has(1n, b), 30n) == r1 : Bool}, +e2: {Nat.is_lt(Sc.has(1n, a), 30n) == r2 : Bool}) -> {Li.offer(1n, D.parts(tm, late, na, nb), t, D.lane(9n, 2n, Game.North{}), D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.either(r1, r2, D.work(a, Sc.add_to(1n, b), O, Q, S, C, Y, z0, z1, z3, done, rest, sold), D.work(Sc.add_to(1n, a), b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) : Maybe<&2, G.Work>}:
  match r1 r2 a b O Q S C Y:
    case +r1 +r2 Cu.Kt{+as, +ac, +ak, +ay, +ap, +at} Cu.Kt{+bs, +bc, +bk, +by, +bp, +bt} On.Bt{+h0, +l0, +n0} On.Bt{+h1, +l1, +n1} On.Bt{+h2, +l2, +n2} On.Bt{+h3, +l3, +n3} On.Bt{+h4, +l4, +n4}:
      Tk.offer_9(r1, r2, tm, late, na, nb, t, as, ac, ak, ay, ap, at, bs, bc, bk, by, bp, bt, h0, l0, n0, h1, l1, n1, h2, l2, n2, h3, l3, n3, h4, l4, n4, z0, z1, z3, done, rest, sold, e1, e2)

def first_9(+r2: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.quick()))), +e1: {Nat.is_lt(Sc.has(1n, b), 30n) == True{} : Bool}, +e2: {Nat.is_lt(Sc.has(1n, a), 30n) == r2 : Bool}) ->
    {visit(tm, late, na, nb, t, 9n, D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold)) == D.work(a, Sc.add_to(1n, b), O, Q, S, Se.bt(Li.pass(h, On.quick())), Y, z0, z1, z3, 9n <> done, rest, sold) : G.Work}:
  rolls_9(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, S, Y, h, low, nap, Li.pass(h, On.quick()), a, Sc.add_to(1n, b), sold,
    Li.roll_pass(h, 1n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(9n, 2n, Game.North{}), D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold), D.work(a, Sc.add_to(1n, b), O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold), n, two, g, in_9(True{}, r2, a, b, O, Q, S, On.Bt{h, low, nap}, Y, tm, late, na, nb, t, z0, z1, z3, done, rest, sold, e1, e2)))

def second_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.quick()))), +e1: {Nat.is_lt(Sc.has(1n, b), 30n) == False{} : Bool}, +e2: {Nat.is_lt(Sc.has(1n, a), 30n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 9n, D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold)) == D.work(Sc.add_to(1n, a), b, O, Q, S, Se.bt(Li.pass(h, On.quick())), Y, z0, z1, z3, 9n <> done, rest, sold) : G.Work}:
  rolls_9(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, S, Y, h, low, nap, Li.pass(h, On.quick()), Sc.add_to(1n, a), b, sold,
    Li.roll_pass(h, 1n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(9n, 2n, Game.North{}), D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold), D.work(Sc.add_to(1n, a), b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold), n, two, g, in_9(False{}, True{}, a, b, O, Q, S, On.Bt{h, low, nap}, Y, tm, late, na, nb, t, z0, z1, z3, done, rest, sold, e1, e2)))

def waits_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +e1: {Nat.is_lt(Sc.has(1n, b), 30n) == False{} : Bool}, +e2: {Nat.is_lt(Sc.has(1n, a), 30n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 9n, D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, Se.bt(Li.stay(h, On.quick())), Y, z0, z1, z3, 9n <> done, rest, sold) : G.Work}:
  rolls_9(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, S, Y, h, low, nap, Li.stay(h, On.quick()), a, b, sold,
    Li.roll_stay(h, 1n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(9n, 2n, Game.North{}), D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold), n, Se.or_true(Bool.not(Li.at_end(h, On.quick())), Bool.not(Li.is_given(Li.offer(1n, D.parts(tm, late, na, nb), t, D.lane(9n, 2n, Game.North{}), D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold)))),
      (%Equal.sym(Maybe<&2, G.Work>, Li.offer(1n, D.parts(tm, late, na, nb), t, D.lane(9n, 2n, Game.North{}), D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold)), None{}, in_9(False{}, False{}, a, b, O, Q, S, On.Bt{h, low, nap}, Y, tm, late, na, nb, t, z0, z1, z3, done, rest, sold, e1, e2)) : M.Yes(Bool.not(Li.is_given(_)))
        {==}))))

def stays_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.No(Li.at_end(h, On.quick()))) ->
    {visit(tm, late, na, nb, t, 9n, D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, Se.bt(Li.stay(h, On.quick())), Y, z0, z1, z3, 9n <> done, rest, sold) : G.Work}:
  rolls_9(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, S, Y, h, low, nap, Li.stay(h, On.quick()), a, b, sold,
    Li.roll_stay(h, 1n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(9n, 2n, Game.North{}), D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold), n, Se.true_or(Li.at_end(h, On.quick()), Bool.not(Li.is_given(Li.offer(1n, D.parts(tm, late, na, nb), t, D.lane(9n, 2n, Game.North{}), D.work(a, b, O, Q, S, On.Bt{h, low, nap}, Y, z0, z1, z3, done, rest, sold)))), g)))

def in_10(r1: Bool, r2: Bool, a: Cu.Kt, b: Cu.Kt, O: On.Bt, Q: On.Bt, S: On.Bt, C: On.Bt, Y: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat,
  +e1: {Nat.is_lt(Sc.has(2n, a), 30n) == r1 : Bool}, +e2: {Nat.is_lt(Sc.has(2n, b), 30n) == r2 : Bool}) -> {Li.offer(3n, D.parts(tm, late, na, nb), t, D.lane(10n, 3n, Game.North{}), D.work(a, b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) == D.either(r1, r2, D.work(Sc.add_to(2n, a), b, O, Q, S, C, Y, z0, z1, z3, done, rest, sold), D.work(a, Sc.add_to(2n, b), O, Q, S, C, Y, z0, z1, z3, done, rest, sold)) : Maybe<&2, G.Work>}:
  match r1 r2 a b O Q S C Y:
    case +r1 +r2 Cu.Kt{+as, +ac, +ak, +ay, +ap, +at} Cu.Kt{+bs, +bc, +bk, +by, +bp, +bt} On.Bt{+h0, +l0, +n0} On.Bt{+h1, +l1, +n1} On.Bt{+h2, +l2, +n2} On.Bt{+h3, +l3, +n3} On.Bt{+h4, +l4, +n4}:
      Tk.offer_10(r1, r2, tm, late, na, nb, t, as, ac, ak, ay, ap, at, bs, bc, bk, by, bp, bt, h0, l0, n0, h1, l1, n1, h2, l2, n2, h3, l3, n3, h4, l4, n4, z0, z1, z3, done, rest, sold, e1, e2)

def first_10(+r2: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.quick()))), +e1: {Nat.is_lt(Sc.has(2n, a), 30n) == True{} : Bool}, +e2: {Nat.is_lt(Sc.has(2n, b), 30n) == r2 : Bool}) ->
    {visit(tm, late, na, nb, t, 10n, D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold)) == D.work(Sc.add_to(2n, a), b, O, Q, S, C, Se.bt(Li.pass(h, On.quick())), z0, z1, z3, 10n <> done, rest, sold) : G.Work}:
  rolls_10(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, S, C, h, low, nap, Li.pass(h, On.quick()), Sc.add_to(2n, a), b, sold,
    Li.roll_pass(h, 3n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(10n, 3n, Game.North{}), D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold), D.work(Sc.add_to(2n, a), b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold), n, two, g, in_10(True{}, r2, a, b, O, Q, S, C, On.Bt{h, low, nap}, tm, late, na, nb, t, z0, z1, z3, done, rest, sold, e1, e2)))

def second_10(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.quick()))), +e1: {Nat.is_lt(Sc.has(2n, a), 30n) == False{} : Bool}, +e2: {Nat.is_lt(Sc.has(2n, b), 30n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 10n, D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold)) == D.work(a, Sc.add_to(2n, b), O, Q, S, C, Se.bt(Li.pass(h, On.quick())), z0, z1, z3, 10n <> done, rest, sold) : G.Work}:
  rolls_10(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, S, C, h, low, nap, Li.pass(h, On.quick()), a, Sc.add_to(2n, b), sold,
    Li.roll_pass(h, 3n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(10n, 3n, Game.North{}), D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold), D.work(a, Sc.add_to(2n, b), O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold), n, two, g, in_10(False{}, True{}, a, b, O, Q, S, C, On.Bt{h, low, nap}, tm, late, na, nb, t, z0, z1, z3, done, rest, sold, e1, e2)))

def waits_10(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +e1: {Nat.is_lt(Sc.has(2n, a), 30n) == False{} : Bool}, +e2: {Nat.is_lt(Sc.has(2n, b), 30n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 10n, D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, Se.bt(Li.stay(h, On.quick())), z0, z1, z3, 10n <> done, rest, sold) : G.Work}:
  rolls_10(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, S, C, h, low, nap, Li.stay(h, On.quick()), a, b, sold,
    Li.roll_stay(h, 3n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(10n, 3n, Game.North{}), D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold), n, Se.or_true(Bool.not(Li.at_end(h, On.quick())), Bool.not(Li.is_given(Li.offer(3n, D.parts(tm, late, na, nb), t, D.lane(10n, 3n, Game.North{}), D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold)))),
      (%Equal.sym(Maybe<&2, G.Work>, Li.offer(3n, D.parts(tm, late, na, nb), t, D.lane(10n, 3n, Game.North{}), D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold)), None{}, in_10(False{}, False{}, a, b, O, Q, S, C, On.Bt{h, low, nap}, tm, late, na, nb, t, z0, z1, z3, done, rest, sold, e1, e2)) : M.Yes(Bool.not(Li.is_given(_)))
        {==}))))

def stays_10(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.No(Li.at_end(h, On.quick()))) ->
    {visit(tm, late, na, nb, t, 10n, D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold)) == D.work(a, b, O, Q, S, C, Se.bt(Li.stay(h, On.quick())), z0, z1, z3, 10n <> done, rest, sold) : G.Work}:
  rolls_10(tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold, O, Q, S, C, h, low, nap, Li.stay(h, On.quick()), a, b, sold,
    Li.roll_stay(h, 3n, nap, On.quick(), D.parts(tm, late, na, nb), t, D.lane(10n, 3n, Game.North{}), D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold), n, Se.true_or(Li.at_end(h, On.quick()), Bool.not(Li.is_given(Li.offer(3n, D.parts(tm, late, na, nb), t, D.lane(10n, 3n, Game.North{}), D.work(a, b, O, Q, S, C, On.Bt{h, low, nap}, z0, z1, z3, done, rest, sold)))), g)))
