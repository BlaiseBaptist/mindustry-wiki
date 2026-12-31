import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiOne.bend as On
import ./MultiOut.bend as Mo
import ./PyraLine.bend as Li
import ./Timing.bend as T

# What a visit of the update loop does to each block of the 3x4 for one
# multi-press but the press itself (MultiOne.bend).
# Written by explore/multi/fill.py from explore/multi/src.


def near(+codes: +List<Nat>) -> +List<B.Way>:
  B.permute(codes, Mo.sides())

def parts(+tm: M.Timing, +late: Bool, +codes: +List<Nat>) -> +List<G.Part>:
  On.parts(late, Ck.gain(tm), Ck.full(tm), near(codes))

def visit(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts(tm, late, codes), i), parts(tm, late, codes), t, i, w)

# Into the done list, or out of the order.
def quiet(+i: Nat, +k: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +h: {G.cell_asleep(k) == False{} : Bool}) ->
    {G.settle(i, G.Moved{k, G.Work{cells, done, rest, sold, False{}, False{}}}) == G.Work{List.set(&2, G.Cell, cells, i, k), Con{i, done}, rest, sold, False{}, False{}} : G.Work}:
  %Equal.sym(Bool, G.cell_asleep(k), False{}, h) : {G.requeue(_, k, i, G.Work{cells, done, rest, sold, False{}, False{}}) == G.Work{List.set(&2, G.Cell, cells, i, k), Con{i, done}, rest, sold, False{}, False{}} : G.Work}
  {==}

def gone(+i: Nat, +k: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +h: {G.cell_asleep(k) == True{} : Bool}) ->
    {G.settle(i, G.Moved{k, G.Work{cells, done, rest, sold, False{}, False{}}}) == G.Work{List.set(&2, G.Cell, cells, i, k), done, M.swap(rest), sold, False{}, False{}} : G.Work}:
  %Equal.sym(Bool, G.cell_asleep(k), True{}, h) : {G.requeue(_, k, i, G.Work{cells, done, rest, sold, False{}, False{}}) == G.Work{List.set(&2, G.Cell, cells, i, k), done, M.swap(rest), sold, False{}, False{}} : G.Work}
  {==}

# ---- The sorter, the node and the sink ----

def still_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +I: On.Bt, +O: On.Bt) -> {visit(tm, late, codes, t, 1n, On.work(a, p, tn, I, O, z, done, rest, sold)) == On.work(a, p, tn, I, O, z, 1n <> done, rest, sold) : G.Work}:
  {==}

def still_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +I: On.Bt, +O: On.Bt) -> {visit(tm, late, codes, t, 2n, On.work(a, p, tn, I, O, z, done, rest, sold)) == On.work(a, p, tn, I, O, z, 2n <> done, rest, sold) : G.Work}:
  {==}

def still_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +I: On.Bt, +O: On.Bt) -> {visit(tm, late, codes, t, 6n, On.work(a, p, tn, I, O, z, done, rest, sold)) == On.work(a, p, tn, I, O, z, 6n <> done, rest, sold) : G.Work}:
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

def lane3() -> B.Lane:
  B.Lane{3n, Some{1n}, Game.South{}}

def lane4() -> B.Lane:
  B.Lane{4n, Some{6n}, Game.West{}}

# A visit whose roll is known.
def rolls_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Nat, +sold2: Nat,
  +h: {G.roll(Li.load(1n, b), nap, On.quick(), M.one(), parts(tm, late, codes), t, lane3(), On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold)) == G.Moved{Li.cell_of(1n, v), On.work(a2, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 3n, On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold)) == On.work(a2, p, tn, bt(v), O, z, 3n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(1n, b), nap, On.quick(), M.one(), parts(tm, late, codes), t, lane3(), On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold)), G.Moved{Li.cell_of(1n, v), On.work(a2, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold2)}, h) :
    {G.settle(3n, _) == On.work(a2, p, tn, bt(v), O, z, 3n <> done, rest, sold2) : G.Work}
  bt_rest(3n, v, On.cells(a2, p, tn, On.Bt{b, low, nap}, O, z), done, rest, sold2, 1n)

# A visit whose roll is known.
def rolls_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +I: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Nat, +sold2: Nat,
  +h: {G.roll(Li.load(0n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, lane4(), On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, rest, sold)) == G.Moved{Li.cell_of(0n, v), On.work(a2, p, tn, I, On.Bt{b, low, nap}, z, done, rest, sold2)} : G.Moved}) ->
    {visit(tm, late, codes, t, 4n, On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, rest, sold)) == On.work(a2, p, tn, I, bt(v), z, 4n <> done, rest, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(0n, b), nap, On.slow(), M.one(), parts(tm, late, codes), t, lane4(), On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, rest, sold)), G.Moved{Li.cell_of(0n, v), On.work(a2, p, tn, I, On.Bt{b, low, nap}, z, done, rest, sold2)}, h) :
    {G.settle(4n, _) == On.work(a2, p, tn, I, bt(v), z, 4n <> done, rest, sold2) : G.Work}
  bt_rest(4n, v, On.cells(a2, p, tn, I, On.Bt{b, low, nap}, z), done, rest, sold2, 0n)

def idle_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 3n, On.work(a, p, tn, On.Bt{Li.P0{}, low, nap}, O, z, done, rest, sold)) == On.work(a, p, tn, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, z, 3n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(3n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(a, p, tn, On.Bt{Li.P0{}, low, nap}, O, z, done, rest, sold)}) == On.work(a, p, tn, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, z, 3n <> done, rest, sold) : G.Work}
  quiet(3n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(a, p, tn, On.Bt{Li.P0{}, low, nap}, O, z), done, rest, sold, g)

def sleep_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 3n, On.work(a, p, tn, On.Bt{Li.P0{}, low, nap}, O, z, done, rest, sold)) == On.work(a, p, tn, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, z, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(3n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(a, p, tn, On.Bt{Li.P0{}, low, nap}, O, z, done, rest, sold)}) == On.work(a, p, tn, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, z, done, M.swap(rest), sold) : G.Work}
  gone(3n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(a, p, tn, On.Bt{Li.P0{}, low, nap}, O, z), done, rest, sold, g)

def idle_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +I: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, codes, t, 4n, On.work(a, p, tn, I, On.Bt{Li.P0{}, low, nap}, z, done, rest, sold)) == On.work(a, p, tn, I, On.Bt{Li.P0{}, M.one(), 1n+nap}, z, 4n <> done, rest, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(4n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(a, p, tn, I, On.Bt{Li.P0{}, low, nap}, z, done, rest, sold)}) == On.work(a, p, tn, I, On.Bt{Li.P0{}, M.one(), 1n+nap}, z, 4n <> done, rest, sold) : G.Work}
  quiet(4n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(a, p, tn, I, On.Bt{Li.P0{}, low, nap}, z), done, rest, sold, g)

def sleep_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +I: On.Bt, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, codes, t, 4n, On.work(a, p, tn, I, On.Bt{Li.P0{}, low, nap}, z, done, rest, sold)) == On.work(a, p, tn, I, On.Bt{Li.P0{}, M.one(), 1n+nap}, z, done, M.swap(rest), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(4n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, On.work(a, p, tn, I, On.Bt{Li.P0{}, low, nap}, z, done, rest, sold)}) == On.work(a, p, tn, I, On.Bt{Li.P0{}, M.one(), 1n+nap}, z, done, M.swap(rest), sold) : G.Work}
  gone(4n, G.Belt{G.Empty{}, M.one(), 1n+nap}, On.cells(a, p, tn, I, On.Bt{Li.P0{}, low, nap}, z), done, rest, sold, g)

# The belt the supply stands on is always empty.
def tire(+nap: Nat) -> Nat:
  M.doze(Nat.is_lt(nap, 60n), nap)

def after_5(c: Bool, +done: +List<Nat>) -> +List<Nat>:
  match c:
    case True{}:
      done
    case False{}:
      5n <> done

def left_5(c: Bool, +rest: +List<Nat>) -> +List<Nat>:
  match c:
    case True{}:
      M.swap(rest)
    case False{}:
      rest

def supply.at(c: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +I: On.Bt, +O: On.Bt, +e: {Nat.is_eq(tire(z), 60n) == c : Bool}) ->
    {visit(tm, late, codes, t, 5n, On.work(a, p, tn, I, O, z, done, rest, sold)) == On.work(a, p, tn, I, O, tire(z), after_5(c, done), left_5(c, rest), sold) : G.Work}:
  match c:
    case True{}:
      gone(5n, G.Belt{G.Empty{}, M.one(), tire(z)}, On.cells(a, p, tn, I, O, z), done, rest, sold, e)
    case False{}:
      quiet(5n, G.Belt{G.Empty{}, M.one(), tire(z)}, On.cells(a, p, tn, I, O, z), done, rest, sold, e)

# ---- The belt that brings the coal ----

def or_true(a: Bool, b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def true_or(a: Bool, +b: Bool, h: M.No(a)) -> M.Yes(Bool.not(a) || b):
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.Yes(b), A.true_false(h))

def coal_stays(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.No(Li.at_end(b, On.quick()))) ->
    {visit(tm, late, codes, t, 3n, On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold)) == On.work(a, p, tn, bt(Li.stay(b, On.quick())), O, z, 3n <> done, rest, sold) : G.Work}:
  rolls_3(tm, late, codes, t, a, p, tn, z, done, rest, sold, O, b, low, nap, Li.stay(b, On.quick()), a, sold,
    Li.roll_stay(b, 1n, nap, On.quick(), parts(tm, late, codes), t, lane3(), On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold), n,
      true_or(Li.at_end(b, On.quick()), Bool.not(Li.is_given(Li.offer(1n, parts(tm, late, codes), t, lane3(), On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold)))), h)))

def coal_goes(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.Yes(Li.at_end(b, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(b, On.quick()))), +e: M.Yes(Nat.is_lt(a, 20n))) ->
    {visit(tm, late, codes, t, 3n, On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold)) == On.work(1n+a, p, tn, bt(Li.pass(b, On.quick())), O, z, 3n <> done, rest, sold) : G.Work}:
  rolls_3(tm, late, codes, t, a, p, tn, z, done, rest, sold, O, b, low, nap, Li.pass(b, On.quick()), 1n+a, sold,
    Li.roll_pass(b, 1n, nap, On.quick(), parts(tm, late, codes), t, lane3(), On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold), On.work(1n+a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold), n, two, h,
      On.coal_in(True{}, a, p, tn, On.Bt{b, low, nap}, O, z, late, Ck.gain(tm), Ck.full(tm), near(codes), t, done, rest, sold, e)))

def coal_waits(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +O: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +e: M.No(Nat.is_lt(a, 20n))) ->
    {visit(tm, late, codes, t, 3n, On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold)) == On.work(a, p, tn, bt(Li.stay(b, On.quick())), O, z, 3n <> done, rest, sold) : G.Work}:
  rolls_3(tm, late, codes, t, a, p, tn, z, done, rest, sold, O, b, low, nap, Li.stay(b, On.quick()), a, sold,
    Li.roll_stay(b, 1n, nap, On.quick(), parts(tm, late, codes), t, lane3(), On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold), n,
      or_true(Bool.not(Li.at_end(b, On.quick())), Bool.not(Li.is_given(Li.offer(1n, parts(tm, late, codes), t, lane3(), On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold)))),
        (%Equal.sym(Maybe<&2, G.Work>, Li.offer(1n, parts(tm, late, codes), t, lane3(), On.work(a, p, tn, On.Bt{b, low, nap}, O, z, done, rest, sold)), None{},
            On.coal_in(False{}, a, p, tn, On.Bt{b, low, nap}, O, z, late, Ck.gain(tm), Ck.full(tm), near(codes), t, done, rest, sold, e)) : M.Yes(Bool.not(Li.is_given(_)))
          {==}))))

# ---- The belt that takes the graphite: whatever comes to its end is out ----

def stone_stays(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +I: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.No(Li.at_end(b, On.slow()))) ->
    {visit(tm, late, codes, t, 4n, On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, rest, sold)) == On.work(a, p, tn, I, bt(Li.stay(b, On.slow())), z, 4n <> done, rest, sold) : G.Work}:
  rolls_4(tm, late, codes, t, a, p, tn, z, done, rest, sold, I, b, low, nap, Li.stay(b, On.slow()), a, sold,
    Li.roll_stay(b, 0n, nap, On.slow(), parts(tm, late, codes), t, lane4(), On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, rest, sold), n,
      true_or(Li.at_end(b, On.slow()), Bool.not(Li.is_given(Li.offer(0n, parts(tm, late, codes), t, lane4(), On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, rest, sold)))), h)))

def stone_goes(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +I: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.Yes(Li.at_end(b, On.slow())), +two: M.No(U32.is_le(M.one(), Li.second(b, On.slow())))) ->
    {visit(tm, late, codes, t, 4n, On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, rest, sold)) == On.work(a, p, tn, I, bt(Li.pass(b, On.slow())), z, 4n <> done, rest, 1n+sold) : G.Work}:
  rolls_4(tm, late, codes, t, a, p, tn, z, done, rest, sold, I, b, low, nap, Li.pass(b, On.slow()), a, 1n+sold,
    Li.roll_pass(b, 0n, nap, On.slow(), parts(tm, late, codes), t, lane4(), On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, rest, sold), On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, rest, 1n+sold), n, two, h, {==}))
