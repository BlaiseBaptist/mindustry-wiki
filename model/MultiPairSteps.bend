import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiDuoOne.bend as Du
import ./MultiCruSteps.bend as Sc
import ./MultiPairOne.bend as D
import ./MultiPairTake.bend as Tk
import ./MultiOne.bend as On
import ./MultiSteps.bend as Se
import ./PyraLine.bend as Li
import ./Timing.bend as T

# What a visit of the update loop does to each block of the 6x4 for two multi-presses
# but the presses (MultiPairOne.bend). Written by explore/multi/gen_pair_steps.py.

# The coal in a press, and one more.
def coal(x: D.Kt) -> Nat:
  match x:
    case D.Kt{a, p, tn}:
      a

def add(x: D.Kt) -> D.Kt:
  match x:
    case D.Kt{a, p, tn}:
      D.Kt{1n+a, p, tn}

def visit(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, D.parts(tm, late, na, nb), i), D.parts(tm, late, na, nb), t, i, w)

# ---- The gate, the node and the sinks ----

def still_2(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt) -> {visit(tm, late, na, nb, t, 2n, D.work(a, b, O, Q, C, z, done, rest, sold)) == D.work(a, b, O, Q, C, z, 2n <> done, rest, sold) : G.Work}:
  {==}

def still_3(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt) -> {visit(tm, late, na, nb, t, 3n, D.work(a, b, O, Q, C, z, done, rest, sold)) == D.work(a, b, O, Q, C, z, 3n <> done, rest, sold) : G.Work}:
  {==}

def still_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt) -> {visit(tm, late, na, nb, t, 8n, D.work(a, b, O, Q, C, z, done, rest, sold)) == D.work(a, b, O, Q, C, z, 8n <> done, rest, sold) : G.Work}:
  {==}

def still_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt) -> {visit(tm, late, na, nb, t, 9n, D.work(a, b, O, Q, C, z, done, rest, sold)) == D.work(a, b, O, Q, C, z, 9n <> done, rest, sold) : G.Work}:
  {==}

# ---- Belts ----

def rolls_4(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +Q: On.Bt, +C: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: D.Kt, +b2: D.Kt, +sold2: Nat, +g: {G.roll(Li.load(0n, h), nap, On.slow(), M.one(), D.parts(tm, late, na, nb), t, Du.lane(4n, 8n, Game.North{}), D.work(a, b, On.Bt{h, low, nap}, Q, C, z, done, rest, sold)) == G.Moved{Li.cell_of(0n, v), D.work(a2, b2, On.Bt{h, low, nap}, Q, C, z, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, na, nb, t, 4n, D.work(a, b, On.Bt{h, low, nap}, Q, C, z, done, rest, sold)) == D.work(a2, b2, Se.bt(v), Q, C, z, 4n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(0n, h), nap, On.slow(), M.one(), D.parts(tm, late, na, nb), t, Du.lane(4n, 8n, Game.North{}), D.work(a, b, On.Bt{h, low, nap}, Q, C, z, done, rest, sold)), G.Moved{Li.cell_of(0n, v), D.work(a2, b2, On.Bt{h, low, nap}, Q, C, z, done, rest, sold2)}, g) : {G.settle(4n, _) == D.work(a2, b2, Se.bt(v), Q, C, z, 4n <> done, rest, sold2) : G.Work}
  Se.bt_rest(4n, v, D.cells(a2, b2, On.Bt{h, low, nap}, Q, C, z), done, rest, sold2, 0n)

def idle_4(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +Q: On.Bt, +C: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 4n, D.work(a, b, On.Bt{Li.P0{}, low, nap}, Q, C, z, done, rest, sold)) == D.work(a, b, On.Bt{Li.P0{}, M.one(), 1n+nap}, Q, C, z, 4n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(4n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, On.Bt{Li.P0{}, low, nap}, Q, C, z, done, rest, sold)}) == D.work(a, b, On.Bt{Li.P0{}, M.one(), 1n+nap}, Q, C, z, 4n <> done, rest, sold) : G.Work}
  Se.quiet(4n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, On.Bt{Li.P0{}, low, nap}, Q, C, z), done, rest, sold, g)

def sleep_4(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +Q: On.Bt, +C: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 4n, D.work(a, b, On.Bt{Li.P0{}, low, nap}, Q, C, z, done, rest, sold)) == D.work(a, b, On.Bt{Li.P0{}, M.one(), 1n+nap}, Q, C, z, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(4n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, On.Bt{Li.P0{}, low, nap}, Q, C, z, done, rest, sold)}) == D.work(a, b, On.Bt{Li.P0{}, M.one(), 1n+nap}, Q, C, z, done, M.swap(rest), sold) : G.Work}
  Se.gone(4n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, On.Bt{Li.P0{}, low, nap}, Q, C, z), done, rest, sold, g)

def rolls_5(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +C: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: D.Kt, +b2: D.Kt, +sold2: Nat, +g: {G.roll(Li.load(0n, h), nap, On.slow(), M.one(), D.parts(tm, late, na, nb), t, Du.lane(5n, 9n, Game.South{}), D.work(a, b, O, On.Bt{h, low, nap}, C, z, done, rest, sold)) == G.Moved{Li.cell_of(0n, v), D.work(a2, b2, O, On.Bt{h, low, nap}, C, z, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, na, nb, t, 5n, D.work(a, b, O, On.Bt{h, low, nap}, C, z, done, rest, sold)) == D.work(a2, b2, O, Se.bt(v), C, z, 5n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(0n, h), nap, On.slow(), M.one(), D.parts(tm, late, na, nb), t, Du.lane(5n, 9n, Game.South{}), D.work(a, b, O, On.Bt{h, low, nap}, C, z, done, rest, sold)), G.Moved{Li.cell_of(0n, v), D.work(a2, b2, O, On.Bt{h, low, nap}, C, z, done, rest, sold2)}, g) : {G.settle(5n, _) == D.work(a2, b2, O, Se.bt(v), C, z, 5n <> done, rest, sold2) : G.Work}
  Se.bt_rest(5n, v, D.cells(a2, b2, O, On.Bt{h, low, nap}, C, z), done, rest, sold2, 0n)

def idle_5(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +C: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 5n, D.work(a, b, O, On.Bt{Li.P0{}, low, nap}, C, z, done, rest, sold)) == D.work(a, b, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, z, 5n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(5n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, On.Bt{Li.P0{}, low, nap}, C, z, done, rest, sold)}) == D.work(a, b, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, z, 5n <> done, rest, sold) : G.Work}
  Se.quiet(5n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, On.Bt{Li.P0{}, low, nap}, C, z), done, rest, sold, g)

def sleep_5(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +C: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 5n, D.work(a, b, O, On.Bt{Li.P0{}, low, nap}, C, z, done, rest, sold)) == D.work(a, b, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, z, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(5n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, On.Bt{Li.P0{}, low, nap}, C, z, done, rest, sold)}) == D.work(a, b, O, On.Bt{Li.P0{}, M.one(), 1n+nap}, C, z, done, M.swap(rest), sold) : G.Work}
  Se.gone(5n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, On.Bt{Li.P0{}, low, nap}, C, z), done, rest, sold, g)

def rolls_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: D.Kt, +b2: D.Kt, +sold2: Nat, +g: {G.roll(Li.load(1n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, Du.lane(6n, 2n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold)) == G.Moved{Li.cell_of(1n, v), D.work(a2, b2, O, Q, On.Bt{h, low, nap}, z, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold)) == D.work(a2, b2, O, Q, Se.bt(v), z, 6n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(1n, h), nap, On.quick(), M.one(), D.parts(tm, late, na, nb), t, Du.lane(6n, 2n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold)), G.Moved{Li.cell_of(1n, v), D.work(a2, b2, O, Q, On.Bt{h, low, nap}, z, done, rest, sold2)}, g) : {G.settle(6n, _) == D.work(a2, b2, O, Q, Se.bt(v), z, 6n <> done, rest, sold2) : G.Work}
  Se.bt_rest(6n, v, D.cells(a2, b2, O, Q, On.Bt{h, low, nap}, z), done, rest, sold2, 1n)

def idle_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, z, done, rest, sold)) == D.work(a, b, O, Q, On.Bt{Li.P0{}, M.one(), 1n+nap}, z, 6n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, z, done, rest, sold)}) == D.work(a, b, O, Q, On.Bt{Li.P0{}, M.one(), 1n+nap}, z, 6n <> done, rest, sold) : G.Work}
  Se.quiet(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, z), done, rest, sold, g)

def sleep_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, z, done, rest, sold)) == D.work(a, b, O, Q, On.Bt{Li.P0{}, M.one(), 1n+nap}, z, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, D.work(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, z, done, rest, sold)}) == D.work(a, b, O, Q, On.Bt{Li.P0{}, M.one(), 1n+nap}, z, done, M.swap(rest), sold) : G.Work}
  Se.gone(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, D.cells(a, b, O, Q, On.Bt{Li.P0{}, low, nap}, z), done, rest, sold, g)

# ---- The belts the supply stands on ----

def supply_7(c: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +e: {Nat.is_eq(Se.tire(z), 60n) == c : Bool}) ->
    {visit(tm, late, na, nb, t, 7n, D.work(a, b, O, Q, C, z, done, rest, sold)) == D.work(a, b, O, Q, C, Se.tire(z), Sc.after(7n, c, done), Se.left_5(c, rest), sold) : G.Work}:
  match c:
    case True{}:
      Se.gone(7n, G.Belt{G.Empty{}, M.one(), Se.tire(z)}, D.cells(a, b, O, Q, C, z), done, rest, sold, e)
    case False{}:
      Se.quiet(7n, G.Belt{G.Empty{}, M.one(), Se.tire(z)}, D.cells(a, b, O, Q, C, z), done, rest, sold, e)

# ---- The belts that bring coal ----

def goes_4(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +Q: On.Bt, +C: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.slow())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.slow())))) ->
    {visit(tm, late, na, nb, t, 4n, D.work(a, b, On.Bt{h, low, nap}, Q, C, z, done, rest, sold)) == D.work(a, b, Se.bt(Li.pass(h, On.slow())), Q, C, z, 4n <> done, rest, 1n+sold) : G.Work}:
  rolls_4(tm, late, na, nb, t, a, b, z, done, rest, sold, Q, C, h, low, nap, Li.pass(h, On.slow()), a, b, 1n+sold,
    Li.roll_pass(h, 0n, nap, On.slow(), D.parts(tm, late, na, nb), t, Du.lane(4n, 8n, Game.North{}), D.work(a, b, On.Bt{h, low, nap}, Q, C, z, done, rest, sold), D.work(a, b, On.Bt{h, low, nap}, Q, C, z, done, rest, 1n+sold), n, two, g, {==}))

def stays_4(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +Q: On.Bt, +C: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.No(Li.at_end(h, On.slow()))) ->
    {visit(tm, late, na, nb, t, 4n, D.work(a, b, On.Bt{h, low, nap}, Q, C, z, done, rest, sold)) == D.work(a, b, Se.bt(Li.stay(h, On.slow())), Q, C, z, 4n <> done, rest, sold) : G.Work}:
  rolls_4(tm, late, na, nb, t, a, b, z, done, rest, sold, Q, C, h, low, nap, Li.stay(h, On.slow()), a, b, sold,
    Li.roll_stay(h, 0n, nap, On.slow(), D.parts(tm, late, na, nb), t, Du.lane(4n, 8n, Game.North{}), D.work(a, b, On.Bt{h, low, nap}, Q, C, z, done, rest, sold), n, Se.true_or(Li.at_end(h, On.slow()), Bool.not(Li.is_given(Li.offer(0n, D.parts(tm, late, na, nb), t, Du.lane(4n, 8n, Game.North{}), D.work(a, b, On.Bt{h, low, nap}, Q, C, z, done, rest, sold)))), g)))

def goes_5(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +C: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.slow())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.slow())))) ->
    {visit(tm, late, na, nb, t, 5n, D.work(a, b, O, On.Bt{h, low, nap}, C, z, done, rest, sold)) == D.work(a, b, O, Se.bt(Li.pass(h, On.slow())), C, z, 5n <> done, rest, 1n+sold) : G.Work}:
  rolls_5(tm, late, na, nb, t, a, b, z, done, rest, sold, O, C, h, low, nap, Li.pass(h, On.slow()), a, b, 1n+sold,
    Li.roll_pass(h, 0n, nap, On.slow(), D.parts(tm, late, na, nb), t, Du.lane(5n, 9n, Game.South{}), D.work(a, b, O, On.Bt{h, low, nap}, C, z, done, rest, sold), D.work(a, b, O, On.Bt{h, low, nap}, C, z, done, rest, 1n+sold), n, two, g, {==}))

def stays_5(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +C: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.No(Li.at_end(h, On.slow()))) ->
    {visit(tm, late, na, nb, t, 5n, D.work(a, b, O, On.Bt{h, low, nap}, C, z, done, rest, sold)) == D.work(a, b, O, Se.bt(Li.stay(h, On.slow())), C, z, 5n <> done, rest, sold) : G.Work}:
  rolls_5(tm, late, na, nb, t, a, b, z, done, rest, sold, O, C, h, low, nap, Li.stay(h, On.slow()), a, b, sold,
    Li.roll_stay(h, 0n, nap, On.slow(), D.parts(tm, late, na, nb), t, Du.lane(5n, 9n, Game.South{}), D.work(a, b, O, On.Bt{h, low, nap}, C, z, done, rest, sold), n, Se.true_or(Li.at_end(h, On.slow()), Bool.not(Li.is_given(Li.offer(0n, D.parts(tm, late, na, nb), t, Du.lane(5n, 9n, Game.South{}), D.work(a, b, O, On.Bt{h, low, nap}, C, z, done, rest, sold)))), g)))

def in_6(r1: Bool, r2: Bool, a: D.Kt, b: D.Kt, O: On.Bt, Q: On.Bt, C: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat,
  +e1: {Nat.is_lt(coal(a), 20n) == r1 : Bool}, +e2: {Nat.is_lt(coal(b), 20n) == r2 : Bool}) -> {Li.offer(1n, D.parts(tm, late, na, nb), t, Du.lane(6n, 2n, Game.South{}), D.work(a, b, O, Q, C, z, done, rest, sold)) == Du.either(r1, r2, D.work(add(a), b, O, Q, C, z, done, rest, sold), D.work(a, add(b), O, Q, C, z, done, rest, sold)) : Maybe<&2, G.Work>}:
  match r1 r2 a b O Q C:
    case +r1 +r2 D.Kt{+aa, +ap, +at} D.Kt{+ba, +bp, +bt} On.Bt{+h0, +l0, +n0} On.Bt{+h1, +l1, +n1} On.Bt{+h2, +l2, +n2}:
      Tk.offer(r1, r2, tm, late, na, nb, aa, ap, at, ba, bp, bt, h0, l0, n0, h1, l1, n1, h2, l2, n2, z, done, rest, sold, t, e1, e2)

def first_6(+r2: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.quick()))), +e1: {Nat.is_lt(coal(a), 20n) == True{} : Bool}, +e2: {Nat.is_lt(coal(b), 20n) == r2 : Bool}) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold)) == D.work(add(a), b, O, Q, Se.bt(Li.pass(h, On.quick())), z, 6n <> done, rest, sold) : G.Work}:
  rolls_6(tm, late, na, nb, t, a, b, z, done, rest, sold, O, Q, h, low, nap, Li.pass(h, On.quick()), add(a), b, sold,
    Li.roll_pass(h, 1n, nap, On.quick(), D.parts(tm, late, na, nb), t, Du.lane(6n, 2n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold), D.work(add(a), b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold), n, two, g, in_6(True{}, r2, a, b, O, Q, On.Bt{h, low, nap}, tm, late, na, nb, t, z, done, rest, sold, e1, e2)))

def second_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.Yes(Li.at_end(h, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(h, On.quick()))), +e1: {Nat.is_lt(coal(a), 20n) == False{} : Bool}, +e2: {Nat.is_lt(coal(b), 20n) == True{} : Bool}) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold)) == D.work(a, add(b), O, Q, Se.bt(Li.pass(h, On.quick())), z, 6n <> done, rest, sold) : G.Work}:
  rolls_6(tm, late, na, nb, t, a, b, z, done, rest, sold, O, Q, h, low, nap, Li.pass(h, On.quick()), a, add(b), sold,
    Li.roll_pass(h, 1n, nap, On.quick(), D.parts(tm, late, na, nb), t, Du.lane(6n, 2n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold), D.work(a, add(b), O, Q, On.Bt{h, low, nap}, z, done, rest, sold), n, two, g, in_6(False{}, True{}, a, b, O, Q, On.Bt{h, low, nap}, tm, late, na, nb, t, z, done, rest, sold, e1, e2)))

def waits_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +e1: {Nat.is_lt(coal(a), 20n) == False{} : Bool}, +e2: {Nat.is_lt(coal(b), 20n) == False{} : Bool}) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold)) == D.work(a, b, O, Q, Se.bt(Li.stay(h, On.quick())), z, 6n <> done, rest, sold) : G.Work}:
  rolls_6(tm, late, na, nb, t, a, b, z, done, rest, sold, O, Q, h, low, nap, Li.stay(h, On.quick()), a, b, sold,
    Li.roll_stay(h, 1n, nap, On.quick(), D.parts(tm, late, na, nb), t, Du.lane(6n, 2n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold), n, Se.or_true(Bool.not(Li.at_end(h, On.quick())), Bool.not(Li.is_given(Li.offer(1n, D.parts(tm, late, na, nb), t, Du.lane(6n, 2n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold)))),
      (%Equal.sym(Maybe<&2, G.Work>, Li.offer(1n, D.parts(tm, late, na, nb), t, Du.lane(6n, 2n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold)), None{}, in_6(False{}, False{}, a, b, O, Q, On.Bt{h, low, nap}, tm, late, na, nb, t, z, done, rest, sold, e1, e2)) : M.Yes(Bool.not(Li.is_given(_)))
        {==}))))

def stays_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: D.Kt, +b: D.Kt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +Q: On.Bt, +h: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(h)), +g: M.No(Li.at_end(h, On.quick()))) ->
    {visit(tm, late, na, nb, t, 6n, D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold)) == D.work(a, b, O, Q, Se.bt(Li.stay(h, On.quick())), z, 6n <> done, rest, sold) : G.Work}:
  rolls_6(tm, late, na, nb, t, a, b, z, done, rest, sold, O, Q, h, low, nap, Li.stay(h, On.quick()), a, b, sold,
    Li.roll_stay(h, 1n, nap, On.quick(), D.parts(tm, late, na, nb), t, Du.lane(6n, 2n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold), n, Se.true_or(Li.at_end(h, On.quick()), Bool.not(Li.is_given(Li.offer(1n, D.parts(tm, late, na, nb), t, Du.lane(6n, 2n, Game.South{}), D.work(a, b, O, Q, On.Bt{h, low, nap}, z, done, rest, sold)))), g)))
