import Base
import ./Blocks.bend as B
import ./ChainBeat.bend as Be
import ./ChainBits.bend as Lo
import ./ChainGlassPlant.bend as Pl
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOut.bend as Ou

# What each visit does to the 4x2 of ChainGlassPlant.bend, in the short form of its state.
# Written by explore/chains2/gen/gen_steps.py.

# ---- A search that finds nothing ----

def None_of(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, w: B.Way) -> Data:
  {G.wants(parts, cells, f, o, w) == None{} : Maybe<&2, Nat>}

def Nones(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, ws: +List<B.Way>) -> Data:
  match ws:
    case Nil{}:
      Unit
    case Con{w, r}:
      M.Both(None_of(parts, cells, f, o, w), Nones(parts, cells, f, o, r))

def None_may(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, w: Maybe<&2, B.Way>) -> Data:
  match w:
    case None{}:
      Unit
    case Some{x}:
      None_of(parts, cells, f, o, x)

def nones_nth(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, ws: +List<B.Way>, n: Nat, +a: Nones(parts, cells, f, o, ws)) -> None_may(parts, cells, f, o, B.nth(ws, n)):
  match ws n:
    case Nil{} n:
      Unit{}
    case Con{+h, Nil{}} n:
      M.fst(None_of(parts, cells, f, o, h), Unit, a)
    case Con{+h, Con{+x, +r}} 0n:
      M.fst(None_of(parts, cells, f, o, h), Nones(parts, cells, f, o, Con{x, r}), a)
    case Con{+h, Con{+x, +r}} 1n++p:
      nones_nth(parts, cells, f, o, Con{x, r}, p, M.snd(None_of(parts, cells, f, o, h), Nones(parts, cells, f, o, Con{x, r}), a))

def nones_drop(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, ws: +List<B.Way>, n: Nat, +a: Nones(parts, cells, f, o, ws)) -> Nones(parts, cells, f, o, B.drop(ws, n)):
  match ws n:
    case Nil{} n:
      Unit{}
    case Con{+h, Nil{}} n:
      Unit{}
    case Con{+h, Con{+x, +r}} 0n:
      M.snd(None_of(parts, cells, f, o, h), Nones(parts, cells, f, o, Con{x, r}), a)
    case Con{+h, Con{+x, +r}} 1n++p:
      (M.fst(None_of(parts, cells, f, o, h), Nones(parts, cells, f, o, Con{x, r}), a), nones_drop(parts, cells, f, o, Con{x, r}, p, M.snd(None_of(parts, cells, f, o, h), Nones(parts, cells, f, o, Con{x, r}), a)))

def nones_cons(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +a: None_may(parts, cells, f, o, w), +b: Nones(parts, cells, f, o, ws)) -> Nones(parts, cells, f, o, B.cons_way(w, ws)):
  match w:
    case None{}:
      b
    case Some{+x}:
      (a, b)

def nones_order(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, codes: +List<Nat>, +ws: +List<B.Way>, +a: Nones(parts, cells, f, o, ws)) -> Nones(parts, cells, f, o, B.permute(codes, ws)):
  match codes:
    case Nil{}:
      a
    case Con{+c, +cs}:
      nones_cons(parts, cells, f, o, B.nth(ws, c), B.permute(cs, B.drop(ws, c)), nones_nth(parts, cells, f, o, ws, c, a), nones_order(parts, cells, f, o, cs, B.drop(ws, c), nones_drop(parts, cells, f, o, ws, c, a)))

def due_none(now: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +w: B.Way, +h: None_of(parts, cells, f, o, w)) -> {G.due(now, parts, cells, f, o, w) == None{} : Maybe<&2, Nat>}:
  match now:
    case True{}:
      h
    case False{}:
      {==}

def seek_none(ws: +List<B.Way>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +turn: Nat, +late: Bool, +a: Nones(parts, cells, f, o, ws)) -> {G.seek(ws, k, turn, late, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}:
  match ws:
    case Nil{}:
      {==}
    case Con{+w, +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, w), None{}, due_none(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, w, M.fst(None_of(parts, cells, f, o, w), Nones(parts, cells, f, o, r), a))) :
        {G.found(_, w, k, u => G.seek(r, 1n+k, turn, late, parts, cells, f, o)) == None{} : Maybe<&2, G.Found>}
      seek_none(r, parts, cells, f, o, 1n+k, turn, late, M.snd(None_of(parts, cells, f, o, w), Nones(parts, cells, f, o, r), a))

# If no neighbour takes the item the search finds none, in every order.
def scan_none(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +codes: +List<Nat>, +ws: +List<B.Way>, +turn: Nat, +a: Nones(parts, cells, f, o, ws)) -> {G.scan(B.permute(codes, ws), turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}:
  +b = {nones_order(parts, cells, f, o, codes, ws, a) : Nones(parts, cells, f, o, B.permute(codes, ws))}
  %Equal.sym(Maybe<&2, G.Found>, G.seek(B.permute(codes, ws), 0n, turn, True{}, parts, cells, f, o), None{}, seek_none(B.permute(codes, ws), parts, cells, f, o, 0n, turn, True{}, b)) :
    {G.or_early(_, B.permute(codes, ws), turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}
  seek_none(B.permute(codes, ws), parts, cells, f, o, 0n, turn, False{}, b)

# ---- The machine ----

def sides_p() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}, B.Way{2n, Game.South{}}]

def sides_b() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]

# np, nb: the neighbours of P and B in the order of the luck.
def parts(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>) -> +List<G.Part>:
  Pl.parts(late, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.gain(tm, Rs.kiln_in_metaglass_from_scrap()), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), B.permute(np, sides_p()), B.permute(nb, sides_b()))


def visit(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts(tm, late, np, nb), i), parts(tm, late, np, nb), t, i, w)

# ---- Block 5 ----

# A visit whose roll is known.
def rolls_L(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +q2: Nat, +a2: Nat, +sold2: Nat, +h: {G.roll(Li.load(3n, b), nap, On.quick(), M.one(), parts(tm, late, np, nb), t, On.lane(5n, 2n, Game.North{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, nap}, D, O, x0, x1, done, todo, sold)) == G.Moved{Li.cell_of(3n, v), Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, On.Bt{b, low, nap}, D, O, x0, x1, done, todo, sold2)} : G.Moved}) ->
    {visit(tm, late, np, nb, t, 5n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, nap}, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, Lo.bt(v), D, O, x0, x1, 5n <> done, todo, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(3n, b), nap, On.quick(), M.one(), parts(tm, late, np, nb), t, On.lane(5n, 2n, Game.North{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{b, low, nap}, D, O, x0, x1, done, todo, sold)), G.Moved{Li.cell_of(3n, v), Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, On.Bt{b, low, nap}, D, O, x0, x1, done, todo, sold2)}, h) : {G.settle(5n, _) == Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, Lo.bt(v), D, O, x0, x1, 5n <> done, todo, sold2) : G.Work}
  Lo.bt_rest(5n, v, Pl.cells(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, On.Bt{b, low, nap}, D, O, x0, x1), done, todo, sold2, 3n)

def idle_L(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, np, nb, t, 5n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, low, nap}, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, M.one(), 1n+nap}, D, O, x0, x1, 5n <> done, todo, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(5n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, low, nap}, D, O, x0, x1, done, todo, sold)}) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, M.one(), 1n+nap}, D, O, x0, x1, 5n <> done, todo, sold) : G.Work}
  Lo.quiet(5n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, low, nap}, D, O, x0, x1), done, todo, sold, g)

def sleep_L(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, np, nb, t, 5n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, low, nap}, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, M.one(), 1n+nap}, D, O, x0, x1, done, M.swap(todo), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(5n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, low, nap}, D, O, x0, x1, done, todo, sold)}) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, M.one(), 1n+nap}, D, O, x0, x1, done, M.swap(todo), sold) : G.Work}
  Lo.gone(5n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{Li.P0{}, low, nap}, D, O, x0, x1), done, todo, sold, g)

# ---- Block 6 ----

# A visit whose roll is known.
def rolls_D(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +q2: Nat, +a2: Nat, +sold2: Nat, +h: {G.roll(Li.load(0n, b), nap, On.quick(), M.one(), parts(tm, late, np, nb), t, On.lane(6n, 3n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, nap}, O, x0, x1, done, todo, sold)) == G.Moved{Li.cell_of(0n, v), Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, L, On.Bt{b, low, nap}, O, x0, x1, done, todo, sold2)} : G.Moved}) ->
    {visit(tm, late, np, nb, t, 6n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, nap}, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, L, Lo.bt(v), O, x0, x1, 6n <> done, todo, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(0n, b), nap, On.quick(), M.one(), parts(tm, late, np, nb), t, On.lane(6n, 3n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{b, low, nap}, O, x0, x1, done, todo, sold)), G.Moved{Li.cell_of(0n, v), Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, L, On.Bt{b, low, nap}, O, x0, x1, done, todo, sold2)}, h) : {G.settle(6n, _) == Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, L, Lo.bt(v), O, x0, x1, 6n <> done, todo, sold2) : G.Work}
  Lo.bt_rest(6n, v, Pl.cells(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, L, On.Bt{b, low, nap}, O, x0, x1), done, todo, sold2, 0n)

def idle_D(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, np, nb, t, 6n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, low, nap}, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x0, x1, 6n <> done, todo, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, low, nap}, O, x0, x1, done, todo, sold)}) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x0, x1, 6n <> done, todo, sold) : G.Work}
  Lo.quiet(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, low, nap}, O, x0, x1), done, todo, sold, g)

def sleep_D(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, np, nb, t, 6n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, low, nap}, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x0, x1, done, M.swap(todo), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(6n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, low, nap}, O, x0, x1, done, todo, sold)}) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, M.one(), 1n+nap}, O, x0, x1, done, M.swap(todo), sold) : G.Work}
  Lo.gone(6n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{Li.P0{}, low, nap}, O, x0, x1), done, todo, sold, g)

# ---- Block 7 ----

# A visit whose roll is known.
def rolls_O(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +q2: Nat, +a2: Nat, +sold2: Nat, +h: {G.roll(Li.load(1n, b), nap, On.slow(), M.one(), parts(tm, late, np, nb), t, On.lane(7n, 10n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{b, low, nap}, x0, x1, done, todo, sold)) == G.Moved{Li.cell_of(1n, v), Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, L, D, On.Bt{b, low, nap}, x0, x1, done, todo, sold2)} : G.Moved}) ->
    {visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{b, low, nap}, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, L, D, Lo.bt(v), x0, x1, 7n <> done, todo, sold2) : G.Work}:
  %Equal.sym(G.Moved, G.roll(Li.load(1n, b), nap, On.slow(), M.one(), parts(tm, late, np, nb), t, On.lane(7n, 10n, Game.West{}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{b, low, nap}, x0, x1, done, todo, sold)), G.Moved{Li.cell_of(1n, v), Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, L, D, On.Bt{b, low, nap}, x0, x1, done, todo, sold2)}, h) : {G.settle(7n, _) == Pl.work(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, L, D, Lo.bt(v), x0, x1, 7n <> done, todo, sold2) : G.Work}
  Lo.bt_rest(7n, v, Pl.cells(Pl.Mp{q2, y, pP, tP}, Pl.Mb{a2, e, pB, tB}, L, D, On.Bt{b, low, nap}, x0, x1), done, todo, sold2, 1n)

def idle_O(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == False{} : Bool}) ->
    {visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, low, nap}, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), 1n+nap}, x0, x1, 7n <> done, todo, sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(7n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, low, nap}, x0, x1, done, todo, sold)}) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), 1n+nap}, x0, x1, 7n <> done, todo, sold) : G.Work}
  Lo.quiet(7n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, low, nap}, x0, x1), done, todo, sold, g)

def sleep_O(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +low: U32, +nap: Nat, +h: {Nat.is_lt(nap, 60n) == True{} : Bool}, +g: {Nat.is_eq(1n+nap, 60n) == True{} : Bool}) ->
    {visit(tm, late, np, nb, t, 7n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, low, nap}, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), 1n+nap}, x0, x1, done, M.swap(todo), sold) : G.Work}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, h) : {G.settle(7n, G.Moved{G.Belt{G.Empty{}, M.one(), M.doze(_, nap)}, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, low, nap}, x0, x1, done, todo, sold)}) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), 1n+nap}, x0, x1, done, M.swap(todo), sold) : G.Work}
  Lo.gone(7n, G.Belt{G.Empty{}, M.one(), 1n+nap}, Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, low, nap}, x0, x1), done, todo, sold, g)

# ---- The supply's belts: always empty ----

def idle_x0(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Lo.tire(x0), 60n) == False{} : Bool}) -> {visit(tm, late, np, nb, t, 8n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, Lo.tire(x0), x1, 8n <> done, todo, sold) : G.Work}:
  Lo.quiet(8n, On.bare(Lo.tire(x0)), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), done, todo, sold, g)

def sleep_x0(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Lo.tire(x0), 60n) == True{} : Bool}) -> {visit(tm, late, np, nb, t, 8n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, Lo.tire(x0), x1, done, M.swap(todo), sold) : G.Work}:
  Lo.gone(8n, On.bare(Lo.tire(x0)), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), done, todo, sold, g)

def idle_x1(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Lo.tire(x1), 60n) == False{} : Bool}) -> {visit(tm, late, np, nb, t, 9n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, Lo.tire(x1), 9n <> done, todo, sold) : G.Work}:
  Lo.quiet(9n, On.bare(Lo.tire(x1)), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), done, todo, sold, g)

def sleep_x1(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(Lo.tire(x1), 60n) == True{} : Bool}) -> {visit(tm, late, np, nb, t, 9n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, Lo.tire(x1), done, M.swap(todo), sold) : G.Work}:
  Lo.gone(9n, On.bare(Lo.tire(x1)), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), done, todo, sold, g)

# ---- Blocks without an update ----

def still_2(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {visit(tm, late, np, nb, t, 2n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, 2n <> done, todo, sold) : G.Work}:
  {==}

def still_3(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {visit(tm, late, np, nb, t, 3n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, 3n <> done, todo, sold) : G.Work}:
  {==}

def still_4(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {visit(tm, late, np, nb, t, 4n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, 4n <> done, todo, sold) : G.Work}:
  {==}

def still_10(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {visit(tm, late, np, nb, t, 10n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, 10n <> done, todo, sold) : G.Work}:
  {==}

# ---- P gives sand to B ----

def ready_p(+late: Bool, +t: B.Tick, +y: Nat, +q: Nat) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && Nat.is_lt(y, 10n)) && (Nat.is_le(0n, y) && (Nat.is_le(1n, q) && True{}))

def ready_b(+late: Bool, +t: B.Tick, +a: Nat, +e: Nat) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && True{}) && (Nat.is_le(1n, a) && (Nat.is_le(1n, e) && True{}))

def asks_yes(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +lb: Li.Pos, +ll: U32, +ln: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +h: {Nat.is_lt(e, 10n) == True{} : Bool}) -> Ou.Every(parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{lb, ll, ln}, D, O, x0, x1), B.plain(0n), G.only(2n, None{}), 1n, Game.East{}, 2n, sides_p()):
  (({==}, (%Equal.sym(Bool, Nat.is_lt(e, 10n), True{}, h) : {G.first_taken(G.taken(G.guard(_, G.Craft{Rs.kiln_in_metaglass_from_scrap(), [a, 0n, 1n+e, 0n], pB, tB})), 2n, u => None{}) == Some{2n} : Maybe<&2, Nat>}; {==})), ({==}, Unit{}))

def asks_no(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +lb: Li.Pos, +ll: U32, +ln: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +h: {Nat.is_lt(e, 10n) == False{} : Bool}) -> Nones(parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, On.Bt{lb, ll, ln}, D, O, x0, x1), B.plain(0n), G.only(2n, None{}), sides_p()):
  ((%Equal.sym(Bool, Nat.is_lt(e, 10n), False{}, h) : {G.first_taken(G.taken(G.guard(_, G.Craft{Rs.kiln_in_metaglass_from_scrap(), [a, 0n, 1n+e, 0n], pB, tB})), 2n, u => None{}) == None{} : Maybe<&2, Nat>}; {==}), ({==}, Unit{}))

def asks_yes_all(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +h: {Nat.is_lt(e, 10n) == True{} : Bool}) -> Ou.Every(parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{}), 1n, Game.East{}, 2n, sides_p()):
  match L:
    case On.Bt{+lb, +ll, +ln}:
      asks_yes(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, lb, ll, ln, D, O, x0, x1, h)

def asks_no_all(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +h: {Nat.is_lt(e, 10n) == False{} : Bool}) -> Nones(parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{}), sides_p()):
  match L:
    case On.Bt{+lb, +ll, +ln}:
      asks_no(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, lb, ll, ln, D, O, x0, x1, h)

# B takes one more sand if it holds less than 10.
def in_b(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +h: {Nat.is_lt(e, 10n) == True{} : Bool}) ->
    {G.emit(Some{G.Found{i, 1n, Game.East{}, 2n}}, parts(tm, late, np, nb), t, B.plain(0n), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Some{G.Sent{1n+i, 2n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}} : Maybe<&2, G.Sent>}:
  %Equal.sym(Bool, Nat.is_lt(e, 10n), True{}, h) :
    {Some{G.Sent{1n+i, 2n, G.stored(G.guard(_, G.Craft{Rs.kiln_in_metaglass_from_scrap(), [a, 0n, 1n+e, 0n], pB, tB}), False{}, Some{1n}, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))}} == Some{G.Sent{1n+i, 2n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}} : Maybe<&2, G.Sent>}
  {==}

# The visit from its two halves.
def visit_p(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +q2: Nat, +y2: Nat, +p2: U32, +t2: Nat, +e2: Nat, +y3: Nat, +t3: Nat, +e3: Nat,
  +h: {G.cook(ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{q2, y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e2, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved},
  +g: {G.dump(B.fire_of(t), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e2, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, y3, p2, t3}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e3, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}) ->
    {visit(tm, late, np, nb, t, 0n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q2, y3, p2, t3}, Pl.Mb{a, e3, pB, tB}, L, D, O, x0, x1, 0n <> done, todo, sold) : G.Work}:
  %Equal.sym(G.Moved, G.cook(ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), G.Moved{Pl.mix_p(Pl.Mp{q2, y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e2, pB, tB}, L, D, O, x0, x1, done, todo, sold)}, h) : {G.settle(0n, G.dump(B.fire_of(t), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), _)) == Pl.work(Pl.Mp{q2, y3, p2, t3}, Pl.Mb{a, e3, pB, tB}, L, D, O, x0, x1, 0n <> done, todo, sold) : G.Work}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e2, pB, tB}, L, D, O, x0, x1, done, todo, sold)}), G.Moved{Pl.mix_p(Pl.Mp{q2, y3, p2, t3}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e3, pB, tB}, L, D, O, x0, x1, done, todo, sold)}, g) : {G.settle(0n, _) == Pl.work(Pl.Mp{q2, y3, p2, t3}, Pl.Mb{a, e3, pB, tB}, L, D, O, x0, x1, 0n <> done, todo, sold) : G.Work}
  {==}

def less_none(y: Nat) -> {Nat.sub(y, 0n) == y : Nat}:
  match y:
    case 0n:
      {==}
    case 1n+q:
      {==}

def cook_rest(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {ready_p(late, t, y, q) == False{} : Bool}) -> {G.cook(ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{q, y, pP, tP}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}:
  %Equal.sym(Bool, ready_p(late, t, y, q), False{}, r) : {G.cook(_, Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{q, y, pP, tP}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}
  {==}

def cook_on(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {ready_p(late, t, y, q) == True{} : Bool}, +u: {U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())) == True{} : Bool}) -> {G.cook(ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{q, y, M.lower(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), tP}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}:
  %Equal.sym(Bool, ready_p(late, t, y, q), True{}, r) : {G.cook(_, Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{q, y, M.lower(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), tP}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}
  %Equal.sym(Bool, U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())), True{}, u) : {G.heat(_, Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), tP, parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{q, y, M.lower(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), tP}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}
  {==}

def cook_gives.at(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {ready_p(late, t, y, q) == True{} : Bool}, +u: {U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())) == False{} : Bool}, +h: {Nat.is_lt(e, 10n) == True{} : Bool}, f: Ou.Finds(G.scan(B.permute(np, sides_p()), tP, parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{})), 1n, Game.East{}, 2n)) ->
    Sigma<&2, &2, Nat, k => {G.cook(ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), y, M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}>:
  (+k, +qf) = f
  (k, (
  %less_none(y) : {G.cook(ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), _, M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved};
  %Equal.sym(Bool, ready_p(late, t, y, q), True{}, r) : {G.cook(_, Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), Nat.sub(y, 0n), M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved};
  %Equal.sym(Bool, U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())), False{}, u) : {G.heat(_, Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), tP, parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), Nat.sub(y, 0n), M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved};
  %Equal.sym(Maybe<&2, G.Found>, G.scan(B.permute(np, sides_p()), tP, parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{})), Some{G.Found{k, 1n, Game.East{}, 2n}}, qf) : {G.crafted(G.emit(_, parts(tm, late, np, nb), t, B.plain(0n), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, Nat.sub(y, 0n), Nat.sub(q, 1n)], M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), tP, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), Nat.sub(y, 0n), M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved};
  %Equal.sym(Maybe<&2, G.Sent>, G.emit(Some{G.Found{k, 1n, Game.East{}, 2n}}, parts(tm, late, np, nb), t, B.plain(0n), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), Some{G.Sent{1n+k, 2n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}}, in_b(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, k, h)) : {G.crafted(_, Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, Nat.sub(y, 0n), Nat.sub(q, 1n)], M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), tP, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), Nat.sub(y, 0n), M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved};
  {==}))

# A craft ends and B takes the sand, in every order of the neighbours.
def cook_gives(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {ready_p(late, t, y, q) == True{} : Bool}, +u: {U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())) == False{} : Bool}, +h: {Nat.is_lt(e, 10n) == True{} : Bool}) ->
    Sigma<&2, &2, Nat, k => {G.cook(ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), y, M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}>:
  cook_gives.at(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, r, u, h, Ou.scan_finds(np, sides_p(), tP, parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{}), 1n, Game.East{}, 2n, asks_yes_all(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, h), {==}))

# A craft ends and B is full: the sand waits in P.
def cook_keeps(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {ready_p(late, t, y, q) == True{} : Bool}, +u: {U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())) == False{} : Bool}, +h: {Nat.is_lt(e, 10n) == False{} : Bool}) -> {G.cook(ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), 1n+y, M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), tP}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}:
  %less_none(y) : {G.cook(ready_p(late, t, y, q), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), 1n+_, M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), tP}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}
  %Equal.sym(Bool, ready_p(late, t, y, q), True{}, r) : {G.cook(_, Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], pP, tP, Be.gain(tm, Rs.pulverizer_in_metaglass_from_scrap()), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), 1n+Nat.sub(y, 0n), M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), tP}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}
  %Equal.sym(Bool, U32.is_lt(Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap())), False{}, u) : {G.heat(_, Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP), Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()), tP, parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), 1n+Nat.sub(y, 0n), M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), tP}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}
  %Equal.sym(Maybe<&2, G.Found>, G.scan(B.permute(np, sides_p()), tP, parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{})), None{}, scan_none(parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{}), np, sides_p(), tP, asks_no_all(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, h))) : {G.crafted(G.emit(_, parts(tm, late, np, nb), t, B.plain(0n), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, Nat.sub(y, 0n), Nat.sub(q, 1n)], M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), tP, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{Nat.sub(q, 1n), 1n+Nat.sub(y, 0n), M.lower((Be.next(tm, Rs.pulverizer_in_metaglass_from_scrap(), pP) - Be.full(tm, Rs.pulverizer_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.pulverizer_in_metaglass_from_scrap())), tP}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}
  {==}

# Every fifth tick P offers what waits in it.
def dump_calm(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +q2: Nat, +y2: Nat, +p2: U32, +t2: Nat, +f: {B.fire_of(t) == False{} : Bool}) -> {G.dump(B.fire_of(t), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}:
  %Equal.sym(Bool, B.fire_of(t), False{}, f) : {G.dump(_, parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}
  {==}

def dump_empty.at(f: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +q2: Nat, +y2: Nat, +p2: U32, +t2: Nat) -> {G.dump(f, parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, 0n, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, 0n, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}:
  match f:
    case True{}:
      {==}
    case False{}:
      {==}

def dump_empty(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +q2: Nat, +y2: Nat, +p2: U32, +t2: Nat) -> {G.dump(B.fire_of(t), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, 0n, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, 0n, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}:
  dump_empty.at(B.fire_of(t), tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, q2, y2, p2, t2)

def dump_gives.at(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +q2: Nat, +y2: Nat, +p2: U32, +t2: Nat, +f: {B.fire_of(t) == True{} : Bool}, +h: {Nat.is_lt(e, 10n) == True{} : Bool}, g: Ou.Finds(G.scan(B.permute(np, sides_p()), t2, parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{})), 1n, Game.East{}, 2n)) ->
    Sigma<&2, &2, Nat, k => {G.dump(B.fire_of(t), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, 1n+y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, y2, p2, 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}>:
  (+k, +qf) = g
  (k, (
  %less_none(y2) : {G.dump(B.fire_of(t), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, 1n+y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, _, p2, 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved};
  %Equal.sym(Bool, B.fire_of(t), True{}, f) : {G.dump(_, parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, 1n+y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, Nat.sub(y2, 0n), p2, 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved};
  %Equal.sym(Maybe<&2, G.Found>, G.scan(B.permute(np, sides_p()), t2, parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{})), Some{G.Found{k, 1n, Game.East{}, 2n}}, qf) : {G.dumped(G.emit(_, parts(tm, late, np, nb), t, B.plain(0n), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, 1n+y2, q2], p2, t2, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{q2, Nat.sub(y2, 0n), p2, 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved};
  %Equal.sym(Maybe<&2, G.Sent>, G.emit(Some{G.Found{k, 1n, Game.East{}, 2n}}, parts(tm, late, np, nb), t, B.plain(0n), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), Some{G.Sent{1n+k, 2n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}}, in_b(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, k, h)) : {G.dumped(_, Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, 1n+y2, q2], p2, t2, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{q2, Nat.sub(y2, 0n), p2, 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved};
  {==}))

def dump_gives(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +q2: Nat, +y2: Nat, +p2: U32, +t2: Nat, +f: {B.fire_of(t) == True{} : Bool}, +h: {Nat.is_lt(e, 10n) == True{} : Bool}) ->
    Sigma<&2, &2, Nat, k => {G.dump(B.fire_of(t), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, 1n+y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, y2, p2, 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, 1n+e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}>:
  dump_gives.at(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, q2, y2, p2, t2, f, h, Ou.scan_finds(np, sides_p(), t2, parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{}), 1n, Game.East{}, 2n, asks_yes_all(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, h), {==}))

def dump_keeps(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +q2: Nat, +y2: Nat, +p2: U32, +t2: Nat, +f: {B.fire_of(t) == True{} : Bool}, +h: {Nat.is_lt(e, 10n) == False{} : Bool}) -> {G.dump(B.fire_of(t), parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, 1n+y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, 1n+y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}:
  %Equal.sym(Bool, B.fire_of(t), True{}, f) : {G.dump(_, parts(tm, late, np, nb), t, 0n, B.permute(np, sides_p()), G.Moved{Pl.mix_p(Pl.Mp{q2, 1n+y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)}) == G.Moved{Pl.mix_p(Pl.Mp{q2, 1n+y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}
  %Equal.sym(Maybe<&2, G.Found>, G.scan(B.permute(np, sides_p()), t2, parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{})), None{}, scan_none(parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1), B.plain(0n), G.only(2n, None{}), np, sides_p(), t2, asks_no_all(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, h))) : {G.dumped(G.emit(_, parts(tm, late, np, nb), t, B.plain(0n), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, 1n+y2, q2], p2, t2, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_p(Pl.Mp{q2, 1n+y2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}
  {==}

# ---- B gives metaglass to the outlet belt ----

def dump_none(fire: Bool, +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a2: Nat, +e2: Nat, +p2: U32, +t2: Nat, +w: G.Work) -> {G.dump(fire, parts(tm, late, np, nb), t, 1n, B.permute(nb, sides_b()), G.Moved{Pl.mix_b(Pl.Mb{a2, e2, p2, t2}), w}) == G.Moved{Pl.mix_b(Pl.Mb{a2, e2, p2, t2}), w} : G.Moved}:
  match fire:
    case True{}:
      {==}
    case False{}:
      {==}

def mixed_b(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +a2: Nat, +e2: Nat, +p2: U32, +t2: Nat, +O2: On.Bt, +todo2: +List<Nat>, +h: {G.cook(ready_b(late, t, a, e), Rs.kiln_in_metaglass_from_scrap(), [a, 0n, e, 0n], pB, tB, Be.gain(tm, Rs.kiln_in_metaglass_from_scrap()), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 1n, B.permute(nb, sides_b()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_b(Pl.Mb{a2, e2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O2, x0, x1, done, todo2, sold)} : G.Moved}) -> {visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a2, e2, p2, t2}, L, D, O2, x0, x1, 1n <> done, todo2, sold) : G.Work}:
  %Equal.sym(G.Moved, G.cook(ready_b(late, t, a, e), Rs.kiln_in_metaglass_from_scrap(), [a, 0n, e, 0n], pB, tB, Be.gain(tm, Rs.kiln_in_metaglass_from_scrap()), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 1n, B.permute(nb, sides_b()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), G.Moved{Pl.mix_b(Pl.Mb{a2, e2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O2, x0, x1, done, todo2, sold)}, h) : {G.settle(1n, G.dump(B.fire_of(t), parts(tm, late, np, nb), t, 1n, B.permute(nb, sides_b()), _)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a2, e2, p2, t2}, L, D, O2, x0, x1, 1n <> done, todo2, sold) : G.Work}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), parts(tm, late, np, nb), t, 1n, B.permute(nb, sides_b()), G.Moved{Pl.mix_b(Pl.Mb{a2, e2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O2, x0, x1, done, todo2, sold)}), G.Moved{Pl.mix_b(Pl.Mb{a2, e2, p2, t2}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O2, x0, x1, done, todo2, sold)}, dump_none(B.fire_of(t), tm, late, np, nb, t, a2, e2, p2, t2, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O2, x0, x1, done, todo2, sold))) : {G.settle(1n, _) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a2, e2, p2, t2}, L, D, O2, x0, x1, 1n <> done, todo2, sold) : G.Work}
  {==}

def rest_b(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {ready_b(late, t, a, e) == False{} : Bool}) -> {visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, 1n <> done, todo, sold) : G.Work}:
  mixed_b(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, a, e, pB, tB, O, todo, (%Equal.sym(Bool, ready_b(late, t, a, e), False{}, r) : {G.cook(_, Rs.kiln_in_metaglass_from_scrap(), [a, 0n, e, 0n], pB, tB, Be.gain(tm, Rs.kiln_in_metaglass_from_scrap()), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 1n, B.permute(nb, sides_b()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_b(Pl.Mb{a, e, pB, tB}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}; {==}))

def on_b(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {ready_b(late, t, a, e) == True{} : Bool}, +u: {U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())) == True{} : Bool}) -> {visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, M.lower(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), G.whole_of(Rs.kiln_in_metaglass_from_scrap())), tB}, L, D, O, x0, x1, 1n <> done, todo, sold) : G.Work}:
  mixed_b(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, O, x0, x1, done, todo, sold, a, e, M.lower(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), G.whole_of(Rs.kiln_in_metaglass_from_scrap())), tB, O, todo, (%Equal.sym(Bool, ready_b(late, t, a, e), True{}, r) : {G.cook(_, Rs.kiln_in_metaglass_from_scrap(), [a, 0n, e, 0n], pB, tB, Be.gain(tm, Rs.kiln_in_metaglass_from_scrap()), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 1n, B.permute(nb, sides_b()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_b(Pl.Mb{a, e, M.lower(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), G.whole_of(Rs.kiln_in_metaglass_from_scrap())), tB}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}; %Equal.sym(Bool, U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())), True{}, u) : {G.heat(_, Rs.kiln_in_metaglass_from_scrap(), [a, 0n, e, 0n], Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), tB, parts(tm, late, np, nb), t, 1n, B.permute(nb, sides_b()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_b(Pl.Mb{a, e, M.lower(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), G.whole_of(Rs.kiln_in_metaglass_from_scrap())), tB}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : G.Moved}; {==}))

def asks_b(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +db: Li.Pos, +dl: U32, +dn: Nat, +on: Nat, +x0: Nat, +x1: Nat) -> Ou.Every(parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, On.Bt{db, dl, dn}, On.Bt{Li.P0{}, M.one(), on}, x0, x1), B.plain(1n), G.only(1n, None{}), 2n, Game.West{}, 1n, sides_b()):
  ({==}, (({==}, {==}), ({==}, ({==}, Unit{}))))

def asks_b_all(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, D: On.Bt, +on: Nat, +x0: Nat, +x1: Nat) -> Ou.Every(parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), on}, x0, x1), B.plain(1n), G.only(1n, None{}), 2n, Game.West{}, 1n, sides_b()):
  match D:
    case On.Bt{+db, +dl, +dn}:
      asks_b(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, db, dl, dn, on, x0, x1)

def over_b.at(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +on: Nat, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {ready_b(late, t, a, e) == True{} : Bool}, +u: {U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())) == False{} : Bool}, f: Ou.Finds(G.scan(B.permute(nb, sides_b()), tB, parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), on}, x0, x1), B.plain(1n), G.only(1n, None{})), 2n, Game.West{}, 1n)) -> Sigma<&2, &2, Nat, k => {visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), on}, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{Nat.sub(a, 1n), Nat.sub(e, 1n), M.lower((Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB) - Be.full(tm, Rs.kiln_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.kiln_in_metaglass_from_scrap())), 1n+k}, L, D, On.Bt{Li.P1{0}, M.one(), 0n}, x0, x1, 1n <> done, M.wake(Nat.is_eq(on, 60n), 7n, todo), sold) : G.Work}>:
  (+k, +qf) = f
  (k, mixed_b(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, On.Bt{Li.P0{}, M.one(), on}, x0, x1, done, todo, sold, Nat.sub(a, 1n), Nat.sub(e, 1n), M.lower((Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB) - Be.full(tm, Rs.kiln_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.kiln_in_metaglass_from_scrap())), 1n+k, On.Bt{Li.P1{0}, M.one(), 0n}, M.wake(Nat.is_eq(on, 60n), 7n, todo), (
  %Equal.sym(Bool, ready_b(late, t, a, e), True{}, r) : {G.cook(_, Rs.kiln_in_metaglass_from_scrap(), [a, 0n, e, 0n], pB, tB, Be.gain(tm, Rs.kiln_in_metaglass_from_scrap()), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), parts(tm, late, np, nb), t, 1n, B.permute(nb, sides_b()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), on}, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_b(Pl.Mb{Nat.sub(a, 1n), Nat.sub(e, 1n), M.lower((Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB) - Be.full(tm, Rs.kiln_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.kiln_in_metaglass_from_scrap())), 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{0}, M.one(), 0n}, x0, x1, done, M.wake(Nat.is_eq(on, 60n), 7n, todo), sold)} : G.Moved};
  %Equal.sym(Bool, U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())), False{}, u) : {G.heat(_, Rs.kiln_in_metaglass_from_scrap(), [a, 0n, e, 0n], Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap()), tB, parts(tm, late, np, nb), t, 1n, B.permute(nb, sides_b()), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), on}, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_b(Pl.Mb{Nat.sub(a, 1n), Nat.sub(e, 1n), M.lower((Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB) - Be.full(tm, Rs.kiln_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.kiln_in_metaglass_from_scrap())), 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{0}, M.one(), 0n}, x0, x1, done, M.wake(Nat.is_eq(on, 60n), 7n, todo), sold)} : G.Moved};
  %Equal.sym(Maybe<&2, G.Found>, G.scan(B.permute(nb, sides_b()), tB, parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), on}, x0, x1), B.plain(1n), G.only(1n, None{})), Some{G.Found{k, 2n, Game.West{}, 1n}}, qf) : {G.crafted(G.emit(_, parts(tm, late, np, nb), t, B.plain(1n), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), on}, x0, x1, done, todo, sold)), Rs.kiln_in_metaglass_from_scrap(), [Nat.sub(a, 1n), 0n, Nat.sub(e, 1n), 0n], M.lower((Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB) - Be.full(tm, Rs.kiln_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.kiln_in_metaglass_from_scrap())), tB, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), on}, x0, x1, done, todo, sold)) == G.Moved{Pl.mix_b(Pl.Mb{Nat.sub(a, 1n), Nat.sub(e, 1n), M.lower((Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB) - Be.full(tm, Rs.kiln_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.kiln_in_metaglass_from_scrap())), 1n+k}), Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P1{0}, M.one(), 0n}, x0, x1, done, M.wake(Nat.is_eq(on, 60n), 7n, todo), sold)} : G.Moved};
  {==})))

# A craft ends: the item goes through the sorter onto the outlet belt, in every order of the neighbours.
def over_b(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +on: Nat, +x0: Nat, +x1: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: {ready_b(late, t, a, e) == True{} : Bool}, +u: {U32.is_lt(Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB), Be.full(tm, Rs.kiln_in_metaglass_from_scrap())) == False{} : Bool}) -> Sigma<&2, &2, Nat, k => {visit(tm, late, np, nb, t, 1n, Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), on}, x0, x1, done, todo, sold)) == Pl.work(Pl.Mp{q, y, pP, tP}, Pl.Mb{Nat.sub(a, 1n), Nat.sub(e, 1n), M.lower((Be.next(tm, Rs.kiln_in_metaglass_from_scrap(), pB) - Be.full(tm, Rs.kiln_in_metaglass_from_scrap()) : U32), G.whole_of(Rs.kiln_in_metaglass_from_scrap())), 1n+k}, L, D, On.Bt{Li.P1{0}, M.one(), 0n}, x0, x1, 1n <> done, M.wake(Nat.is_eq(on, 60n), 7n, todo), sold) : G.Work}>:
  over_b.at(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, on, x0, x1, done, todo, sold, r, u, Ou.scan_finds(nb, sides_b(), tB, parts(tm, late, np, nb), Pl.cells(Pl.Mp{q, y, pP, tP}, Pl.Mb{a, e, pB, tB}, L, D, On.Bt{Li.P0{}, M.one(), on}, x0, x1), B.plain(1n), G.only(1n, None{}), 2n, Game.West{}, 1n, asks_b_all(tm, late, np, nb, t, q, y, pP, tP, a, e, pB, tB, L, D, on, x0, x1), {==}))
