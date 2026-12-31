import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenWetRecipes.bend as Ws
import ./Machine.bend as M
import ./MultiOne.bend as On
import ./PyraLine.bend as Li
import ./PyraOut.bend as Ou

# The 3x4 for one multi-press: a graphite goes through the sorter onto the belt
# outside whenever that has room, for every order of the press's neighbours.

def sides() -> +List<B.Way>:
  [B.Way{1n, Game.North{}}, B.Way{2n, Game.North{}}]

# What the sorter says, by whether the belt outside has room.
def sorter_says(b: Li.Pos, +a: Nat, +p: U32, +tn: Nat, +I: On.Bt, +low: U32, +nap: Nat, +z: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>,
  +h: M.Yes(Nat.is_lt(Li.count(b), 3n)), +e: M.Yes(U32.is_le(M.gap(), low))) ->
    {G.wants(On.parts(late, gain, full, near), On.cells(a, p, tn, I, On.Bt{b, low, nap}, z), B.plain(0n), G.only(0n, None{}), B.Way{1n, Game.North{}}) == Some{0n} : Maybe<&2, Nat>}:
  match b I:
    case Li.P0{} On.Bt{+ib, +il, +in}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, e) :
        {G.first_taken(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, False{}, G.taken(G.belt_in(_ && True{}, G.Empty{}, 0n, 0, low)), On.flat())), 0n, u => None{}) == Some{0n} : Maybe<&2, Nat>}
      {==}
    case Li.P1{+x} On.Bt{+ib, +il, +in}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, e) :
        {G.first_taken(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, False{}, G.taken(G.belt_in(_ && True{}, G.One{0n, x}, 0n, 0, low)), On.flat())), 0n, u => None{}) == Some{0n} : Maybe<&2, Nat>}
      {==}
    case Li.P2{+x, +y} On.Bt{+ib, +il, +in}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, e) :
        {G.first_taken(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, False{}, G.taken(G.belt_in(_ && True{}, G.Two{0n, x, 0n, y}, 0n, 0, low)), On.flat())), 0n, u => None{}) == Some{0n} : Maybe<&2, Nat>}
      {==}
    case Li.P3{+x, +y, +v} On.Bt{+ib, +il, +in}:
      Empty.absurd({G.wants(On.parts(late, gain, full, near), On.cells(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P3{x, y, v}, low, nap}, z), B.plain(0n), G.only(0n, None{}), B.Way{1n, Game.North{}}) == Some{0n} : Maybe<&2, Nat>}, M.clash(h))

def all_say(+b: Li.Pos, +a: Nat, +p: U32, +tn: Nat, +I: On.Bt, +low: U32, +nap: Nat, +z: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>,
  +h: M.Yes(Nat.is_lt(Li.count(b), 3n)), +e: M.Yes(U32.is_le(M.gap(), low))) ->
    Ou.Every(On.parts(late, gain, full, near), On.cells(a, p, tn, I, On.Bt{b, low, nap}, z), B.plain(0n), G.only(0n, None{}), 1n, Game.North{}, 0n, sides()):
  (({==}, sorter_says(b, a, p, tn, I, low, nap, z, late, gain, full, near, h, e)), ({==}, Unit{}))

# The press finds the sorter, wherever it starts to look.
def finds(+codes: +List<Nat>, +b: Li.Pos, +a: Nat, +p: U32, +tn: Nat, +turn: Nat, +I: On.Bt, +low: U32, +nap: Nat, +z: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>,
  +h: M.Yes(Nat.is_lt(Li.count(b), 3n)), +e: M.Yes(U32.is_le(M.gap(), low))) ->
    Ou.Finds(G.scan(B.permute(codes, sides()), turn, On.parts(late, gain, full, near), On.cells(a, p, tn, I, On.Bt{b, low, nap}, z), B.plain(0n), G.only(0n, None{})), 1n, Game.North{}, 0n):
  Ou.scan_finds(codes, sides(), turn, On.parts(late, gain, full, near), On.cells(a, p, tn, I, On.Bt{b, low, nap}, z), B.plain(0n), G.only(0n, None{}), 1n, Game.North{}, 0n,
    all_say(b, a, p, tn, I, low, nap, z, late, gain, full, near, h, e), {==})

# ---- The graphite lands ----

def handed(+late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +w: G.Work) -> G.Work:
  +ps = On.parts(late, gain, full, near)
  G.hand(3n, ps, t, Some{1n}, List.get(&2, G.Part, ps, 1n), List.get(&2, G.Cell, G.cells_of(w), 1n), Game.North{}, B.plain(0n), 0n, w)

def after(a: Nat, p: U32, tn: Nat, I: On.Bt, O: On.Bt, z: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  match O:
    case On.Bt{+b, +low, +nap}:
      On.work(a, p, tn, I, On.Bt{Li.push(b), low, 0n}, z, done, M.wake(Nat.is_eq(nap, 60n), 4n, todo), sold)

def lands(b: Li.Pos, +a: Nat, +p: U32, +tn: Nat, +I: On.Bt, +low: U32, +nap: Nat, +z: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick,
  +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +h: M.Yes(Nat.is_lt(Li.count(b), 3n)), +e: M.Yes(U32.is_le(M.gap(), low))) ->
    {handed(late, gain, full, near, t, On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, todo, sold)) == after(a, p, tn, I, On.Bt{b, low, nap}, z, done, todo, sold) : G.Work}:
  match b I:
    case Li.P0{} On.Bt{+ib, +il, +in}:
      +w = {On.work(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P0{}, low, nap}, z, done, todo, sold) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, e) :
        {(pk => G.hand(2n, On.parts(late, gain, full, near), t, B.target(On.round(), pk), G.part_at(On.parts(late, gain, full, near), B.target(On.round(), pk)), G.cell_at(G.cells_of(G.flip(Some{1n}, pk, On.flat(), w)), B.target(On.round(), pk)), B.heading(pk, Game.North{}), B.onward(Some{1n}, B.Sort{}, B.plain(0n)), 0n, G.flip(Some{1n}, pk, On.flat(), w)))(B.plan(B.Sort{}, False{}, Game.North{}, False{}, False{}, G.taken(G.belt_in(_ && True{}, G.Empty{}, 0n, 0, low)), On.flat())) == after(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P0{}, low, nap}, z, done, todo, sold) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, e) :
        {G.stored(G.belt_in(_ && True{}, G.Empty{}, 0n, 0, low), Nat.is_eq(nap, 60n), Some{4n}, w) == after(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P0{}, low, nap}, z, done, todo, sold) : G.Work}
      {==}
    case Li.P1{+x} On.Bt{+ib, +il, +in}:
      +w = {On.work(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P1{x}, low, nap}, z, done, todo, sold) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, e) :
        {(pk => G.hand(2n, On.parts(late, gain, full, near), t, B.target(On.round(), pk), G.part_at(On.parts(late, gain, full, near), B.target(On.round(), pk)), G.cell_at(G.cells_of(G.flip(Some{1n}, pk, On.flat(), w)), B.target(On.round(), pk)), B.heading(pk, Game.North{}), B.onward(Some{1n}, B.Sort{}, B.plain(0n)), 0n, G.flip(Some{1n}, pk, On.flat(), w)))(B.plan(B.Sort{}, False{}, Game.North{}, False{}, False{}, G.taken(G.belt_in(_ && True{}, G.One{0n, x}, 0n, 0, low)), On.flat())) == after(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P1{x}, low, nap}, z, done, todo, sold) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, e) :
        {G.stored(G.belt_in(_ && True{}, G.One{0n, x}, 0n, 0, low), Nat.is_eq(nap, 60n), Some{4n}, w) == after(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P1{x}, low, nap}, z, done, todo, sold) : G.Work}
      {==}
    case Li.P2{+x, +y} On.Bt{+ib, +il, +in}:
      +w = {On.work(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P2{x, y}, low, nap}, z, done, todo, sold) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, e) :
        {(pk => G.hand(2n, On.parts(late, gain, full, near), t, B.target(On.round(), pk), G.part_at(On.parts(late, gain, full, near), B.target(On.round(), pk)), G.cell_at(G.cells_of(G.flip(Some{1n}, pk, On.flat(), w)), B.target(On.round(), pk)), B.heading(pk, Game.North{}), B.onward(Some{1n}, B.Sort{}, B.plain(0n)), 0n, G.flip(Some{1n}, pk, On.flat(), w)))(B.plan(B.Sort{}, False{}, Game.North{}, False{}, False{}, G.taken(G.belt_in(_ && True{}, G.Two{0n, x, 0n, y}, 0n, 0, low)), On.flat())) == after(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P2{x, y}, low, nap}, z, done, todo, sold) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, e) :
        {G.stored(G.belt_in(_ && True{}, G.Two{0n, x, 0n, y}, 0n, 0, low), Nat.is_eq(nap, 60n), Some{4n}, w) == after(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P2{x, y}, low, nap}, z, done, todo, sold) : G.Work}
      {==}
    case Li.P3{+x, +y, +v} On.Bt{+ib, +il, +in}:
      Empty.absurd({handed(late, gain, full, near, t, On.work(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P3{x, y, v}, low, nap}, z, done, todo, sold)) == after(a, p, tn, On.Bt{ib, il, in}, On.Bt{Li.P3{x, y, v}, low, nap}, z, done, todo, sold) : G.Work}, M.clash(h))

# What the press's search and the landing come to.
def Went(+x: Maybe<&2, G.Sent>, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, j => {x == Some{G.Sent{j, 0n, w}} : Maybe<&2, G.Sent>}>

def went(x: Maybe<&2, G.Found>, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +w: G.Work, +v: G.Work, f: Ou.Finds(x, 1n, Game.North{}, 0n),
  +l: {handed(late, gain, full, near, t, w) == v : G.Work}) -> Went(G.emit(x, On.parts(late, gain, full, near), t, B.plain(0n), w), v):
  (+k, +e) = f
  %Equal.sym(Maybe<&2, G.Found>, x, Some{G.Found{k, 1n, Game.North{}, 0n}}, e) : Went(G.emit(_, On.parts(late, gain, full, near), t, B.plain(0n), w), v)
  (1n+k, Equal.cong(G.Work, Maybe<&2, G.Sent>, y => Some{G.Sent{1n+k, 0n, y}}, handed(late, gain, full, near, t, w), v, l))

# A GRAPHITE LEAVES THE PRESS AT ONCE when the belt outside has room, for every
# order of the neighbours (codes) and wherever the press starts to look (turn).
law one_out:
  for +codes: +List<Nat>
  for +turn: Nat
  for +b: Li.Pos
  for +low: U32
  for +nap: Nat
  for +a: Nat
  for +p: U32
  for +tn: Nat
  for +I: On.Bt
  for +z: Nat
  for +late: Bool
  for +gain: U32
  for +full: U32
  for +near: +List<B.Way>
  for +t: B.Tick
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +h: M.Yes(Nat.is_lt(Li.count(b), 3n))
  for +e: M.Yes(U32.is_le(M.gap(), low))
  Went(G.unload(On.parts(late, gain, full, near), t, 0n, B.permute(codes, sides()), turn, G.only(0n, None{}), On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, todo, sold)),
    after(a, p, tn, I, On.Bt{b, low, nap}, z, done, todo, sold))

def one_out(codes, turn, b, low, nap, a, p, tn, I, z, late, gain, full, near, t, done, todo, sold, h, e):
  went(G.scan(B.permute(codes, sides()), turn, On.parts(late, gain, full, near), On.cells(a, p, tn, I, On.Bt{b, low, nap}, z), B.plain(0n), G.only(0n, None{})),
    late, gain, full, near, t, On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, todo, sold), after(a, p, tn, I, On.Bt{b, low, nap}, z, done, todo, sold),
    finds(codes, b, a, p, tn, turn, I, low, nap, z, late, gain, full, near, h, e), lands(b, a, p, tn, I, low, nap, z, late, gain, full, near, t, done, todo, sold, h, e))

# ---- The end of a craft ----

def two_of(O: On.Bt) -> On.Bt:
  match O:
    case On.Bt{b, low, nap}:
      On.Bt{Li.push(Li.push(b)), low, 0n}

# Both graphite are on the belt; a belt that slept is woken, once.
def both(a: Nat, p: U32, tn: Nat, I: On.Bt, O: On.Bt, z: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  match O:
    case On.Bt{+b, +low, +nap}:
      On.work(a, p, tn, I, On.Bt{Li.push(Li.push(b)), low, 0n}, z, done, M.wake(Nat.is_eq(nap, 60n), 4n, todo), sold)

def second(b: Li.Pos, h: M.Yes(Nat.is_lt(Li.count(b), 2n))) -> M.Yes(Nat.is_lt(Li.count(Li.push(b)), 3n)):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{x}:
      {==}
    case Li.P2{x, y}:
      Empty.absurd(M.Yes(Nat.is_lt(Li.count(Li.push(Li.P2{x, y})), 3n)), M.clash(h))
    case Li.P3{x, y, v}:
      Empty.absurd(M.Yes(Nat.is_lt(Li.count(Li.push(Li.P3{x, y, v})), 3n)), M.clash(h))

def first(b: Li.Pos, h: M.Yes(Nat.is_lt(Li.count(b), 2n))) -> M.Yes(Nat.is_lt(Li.count(b), 3n)):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{x}:
      {==}
    case Li.P2{x, y}:
      {==}
    case Li.P3{x, y, v}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(h))

# The press holds c coal and no graphite, at progress r; w is the rest.
def Ends(+x: G.Moved, +c: Nat, +r: U32, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, j => {x == G.Moved{G.Craft{Ws.multi_press(), [0n, c], r, j}, w} : G.Moved}>

def goes(+a: Nat, +p: U32, +k: Nat, x: Maybe<&2, G.Sent>, +w: G.Work, +v: G.Work, s: Went(x, v)) ->
    Ends(G.crafted(x, Ws.multi_press(), [0n, a], p, k, w), a, p, v):
  (+j, +e) = s
  (j, (%Equal.sym(Maybe<&2, G.Sent>, x, Some{G.Sent{j, 0n, v}}, e) : {G.crafted(_, Ws.multi_press(), [0n, a], p, k, w) == G.Moved{G.Craft{Ws.multi_press(), [0n, a], p, j}, v} : G.Moved}
    {==}))

def twice(+ps: +List<G.Part>, +ws: +List<B.Way>, +t: B.Tick, +c: Nat, +r: U32, +x: G.Moved, +w1: G.Work, +w2: G.Work, one: Ends(G.offload_one(ps, t, 0n, ws, x), c, r, w1),
  two: @+j:Nat -> Ends(G.offload_one(ps, t, 0n, ws, G.Moved{G.Craft{Ws.multi_press(), [0n, c], r, j}, w1}), c, r, w2)) -> Ends(G.offload(2n, ps, t, 0n, ws, x), c, r, w2):
  (+j, +e) = one
  %Equal.sym(G.Moved, G.offload_one(ps, t, 0n, ws, x), G.Moved{G.Craft{Ws.multi_press(), [0n, c], r, j}, w1}, e) : Ends(G.offload_one(ps, t, 0n, ws, _), c, r, w2)
  two(j)

# WHEN A CRAFT ENDS both graphite leave at once, if the belt outside holds one at
# most and that is far enough on. c, r: the press's coal and progress after it.
law two_out:
  for +codes: +List<Nat>
  for +turn: Nat
  for +c: Nat
  for +r: U32
  for +b: Li.Pos
  for +low: U32
  for +nap: Nat
  for +a: Nat
  for +p: U32
  for +tn: Nat
  for +I: On.Bt
  for +z: Nat
  for +late: Bool
  for +gain: U32
  for +full: U32
  for +near: +List<B.Way>
  for +t: B.Tick
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +h: M.Yes(Nat.is_lt(Li.count(b), 2n))
  for +e: M.Yes(U32.is_le(M.gap(), low))
  Ends(G.offload(2n, On.parts(late, gain, full, near), t, 0n, B.permute(codes, sides()), G.Moved{G.Craft{Ws.multi_press(), [0n, c], r, turn}, On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, todo, sold)}),
    c, r, both(a, p, tn, I, On.Bt{b, low, nap}, z, done, todo, sold))

def two_out(codes, turn, c, r, b, low, nap, a, p, tn, I, z, late, gain, full, near, t, done, todo, sold, h, e):
  +ps = {On.parts(late, gain, full, near) : +List<G.Part>}
  +ws = {B.permute(codes, sides()) : +List<B.Way>}
  +w0 = {On.work(a, p, tn, I, On.Bt{b, low, nap}, z, done, todo, sold) : G.Work}
  +w1 = {after(a, p, tn, I, On.Bt{b, low, nap}, z, done, todo, sold) : G.Work}
  +w2 = {both(a, p, tn, I, On.Bt{b, low, nap}, z, done, todo, sold) : G.Work}
  twice(ps, ws, t, c, r, G.Moved{G.Craft{Ws.multi_press(), [0n, c], r, turn}, w0}, w1, w2,
    goes(c, r, turn, G.unload(ps, t, 0n, ws, turn, G.only(0n, None{}), w0), w0, w1,
      one_out(codes, turn, b, low, nap, a, p, tn, I, z, late, gain, full, near, t, done, todo, sold, first(b, h), e)),
    j => goes(c, r, j, G.unload(ps, t, 0n, ws, j, G.only(0n, None{}), w1), w1, w2,
      one_out(codes, j, Li.push(b), low, 0n, a, p, tn, I, z, late, gain, full, near, t, done, M.wake(Nat.is_eq(nap, 60n), 4n, todo), sold, second(b, h), e)))
