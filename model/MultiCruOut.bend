import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiOne.bend as On
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./PyraOut.bend as Ou

# The 3x4 for one silicon crucible: a silicon that is offered goes through the sorter
# for coal onto the belt outside if that takes it, else nowhere, for every order of
# the crucible's neighbours. scan_none and what it needs are from PyraPairOut.bend of
# claude/bend2-pyratite (36161215). Written by explore/multi/fill.py.

def nowhere(x: Maybe<&2, G.Found>, +dir: Game.Rot, +item: Nat, +a: Ou.Fine(x, 98n, dir, item), +b: Ou.Fine(x, 99n, dir, item)) -> {x == None{} : Maybe<&2, G.Found>}:
  match x:
    case None{}:
      {==}
    case Some{G.Found{+k, +t, +d, +i}}:
      (+h, r) = a
      (+g, s) = b
      Empty.absurd({Some{G.Found{k, t, d, i}} == None{} : Maybe<&2, G.Found>}, M.clash((%Equal.trans(Nat, 98n, t, 99n, Equal.sym(Nat, t, 98n, h), g) : {Nat.is_eq(98n, _) == True{} : Bool}; {==})))

def neither(+x: Maybe<&2, G.Found>, +ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +h: {x == None{} : Maybe<&2, G.Found>}, +g: {G.seek(ws, 0n, turn, False{}, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}) ->
    {G.or_early(x, ws, turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}:
  %Equal.sym(Maybe<&2, G.Found>, x, None{}, h) : {G.or_early(_, ws, turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}
  g

def scan_none(+codes: +List<Nat>, +ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +dir: Game.Rot, +item: Nat,
  +a: Ou.Every(parts, cells, f, o, 98n, dir, item, ws), +b: Ou.Every(parts, cells, f, o, 99n, dir, item, ws)) -> {G.scan(B.permute(codes, ws), turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}:
  +va = {Ou.every_order(parts, cells, f, o, 98n, dir, item, codes, ws, a) : Ou.Every(parts, cells, f, o, 98n, dir, item, B.permute(codes, ws))}
  +vb = {Ou.every_order(parts, cells, f, o, 99n, dir, item, codes, ws, b) : Ou.Every(parts, cells, f, o, 99n, dir, item, B.permute(codes, ws))}
  neither(G.seek(B.permute(codes, ws), 0n, turn, True{}, parts, cells, f, o), B.permute(codes, ws), turn, parts, cells, f, o,
    nowhere(G.seek(B.permute(codes, ws), 0n, turn, True{}, parts, cells, f, o), dir, item, Ou.seek_fine(B.permute(codes, ws), 0n, turn, True{}, parts, cells, f, o, 98n, dir, item, va), Ou.seek_fine(B.permute(codes, ws), 0n, turn, True{}, parts, cells, f, o, 99n, dir, item, vb)),
    nowhere(G.seek(B.permute(codes, ws), 0n, turn, False{}, parts, cells, f, o), dir, item, Ou.seek_fine(B.permute(codes, ws), 0n, turn, False{}, parts, cells, f, o, 98n, dir, item, va), Ou.seek_fine(B.permute(codes, ws), 0n, turn, False{}, parts, cells, f, o, 99n, dir, item, vb)))

def belt_open(+b: Li.Pos, +low: U32, +c: Bool, +e: {Li.takes(b, low) == c : Bool}) -> {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(c, G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}:
  %e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(_, G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}
  Li.enter(b, 2n, low)


def sides() -> +List<B.Way>:
  [B.Way{1n, Game.North{}}, B.Way{2n, Game.North{}}, B.Way{3n, Game.North{}}]

def one_or(c: Bool) -> Maybe<&2, Nat>:
  match c:
    case True{}:
      Some{2n}
    case False{}:
      None{}

# The sorter for coal takes a silicon if the belt outside does.
def says(c: Bool, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +m: Cu.Kt, +Sb: Li.Pos, +Sl: U32, +Sn: Nat, +Cb: Li.Pos, +Cl: U32, +Cn: Nat, +Yb: Li.Pos, +Yl: U32, +Yn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +e: {Li.takes(b, low) == c : Bool}) -> {G.wants(Cu.parts(late, gain, full, near), Cu.cells(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3), B.plain(0n), G.only(2n, None{}), B.Way{1n, Game.North{}}) == one_or(c) : Maybe<&2, Nat>}:
  match c m:
    case True{} Cu.Kt{+s, +c0, +k, +y, +p, +tn}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}}, belt_open(b, low, True{}, e)) :
        {G.first_taken(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, False{}, G.taken(_), On.flat())), 2n, u => None{}) == Some{2n} : Maybe<&2, Nat>}
      {==}
    case False{} Cu.Kt{+s, +c0, +k, +y, +p, +tn}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), None{}, belt_open(b, low, False{}, e)) :
        {G.first_taken(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, False{}, G.taken(_), On.flat())), 2n, u => None{}) == None{} : Maybe<&2, Nat>}
      {==}

# The sorter for sand takes none.
def other(+late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +m: Cu.Kt, +Sb: Li.Pos, +Sl: U32, +Sn: Nat, +Cb: Li.Pos, +Cl: U32, +Cn: Nat, +Yb: Li.Pos, +Yl: U32, +Yn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat) -> {G.wants(Cu.parts(late, gain, full, near), Cu.cells(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3), B.plain(0n), G.only(2n, None{}), B.Way{3n, Game.North{}}) == None{} : Maybe<&2, Nat>}:
  match m:
    case Cu.Kt{+s, +c0, +k, +y, +p, +tn}:
      {==}

# It lands on the belt outside.
def lands(+late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +m: Cu.Kt, +Sb: Li.Pos, +Sl: U32, +Sn: Nat, +Cb: Li.Pos, +Cl: U32, +Cn: Nat, +Yb: Li.Pos, +Yl: U32, +Yn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +t: B.Tick, +e: {Li.takes(b, low) == True{} : Bool}) ->
    {G.hand(3n, Cu.parts(late, gain, full, near), t, Some{1n}, List.get(&2, G.Part, Cu.parts(late, gain, full, near), 1n), List.get(&2, G.Cell, Cu.cells(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3), 1n), Game.North{}, B.plain(0n), 2n, Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)) == Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold) : G.Work}:
  match m:
    case Cu.Kt{+s, +c0, +k, +y, +p, +tn}:
      +m = {Cu.Kt{s, c0, k, y, p, tn} : Cu.Kt}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}}, belt_open(b, low, True{}, e)) :
        {Ga.pass(Cu.parts(late, gain, full, near), t, 1n, B.Sort{}, Cu.round1(), On.flat(), Game.North{}, B.plain(0n), 2n, Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold), B.plan(B.Sort{}, False{}, Game.North{}, False{}, False{}, G.taken(_), On.flat())) == Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold) : G.Work}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low), Some{G.Belt{Li.load(2n, Li.push(b)), low, 0n}}, belt_open(b, low, True{}, e)) :
        {G.stored(_, Nat.is_eq(nap, 60n), Some{7n}, Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)) == Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold) : G.Work}
      {==}

def Gone(c: Bool, +v: G.Work, +got: Maybe<&2, G.Sent>) -> Data:
  match c:
    case True{}:
      Sigma<&2, &2, Nat, j => {got == Some{G.Sent{j, 2n, v}} : Maybe<&2, G.Sent>}>
    case False{}:
      {got == None{} : Maybe<&2, G.Sent>}

def went(+x: Maybe<&2, G.Found>, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +m: Cu.Kt, +Sb: Li.Pos, +Sl: U32, +Sn: Nat, +Cb: Li.Pos, +Cl: U32, +Cn: Nat, +Yb: Li.Pos, +Yl: U32, +Yn: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +t: B.Tick, +e: {Li.takes(b, low) == True{} : Bool}, f: Ou.Finds(x, 1n, Game.North{}, 2n)) -> Gone(True{}, Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold), G.emit(x, Cu.parts(late, gain, full, near), t, B.plain(0n), Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold))):
  (+j, +h) = f
  %Equal.sym(Maybe<&2, G.Found>, x, Some{G.Found{j, 1n, Game.North{}, 2n}}, h) : Gone(True{}, Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold), G.emit(_, Cu.parts(late, gain, full, near), t, B.plain(0n), Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)))
  (1n+j, Equal.cong(G.Work, Maybe<&2, G.Sent>, v => Some{G.Sent{1n+j, 2n, v}}, G.hand(3n, Cu.parts(late, gain, full, near), t, Some{1n}, List.get(&2, G.Part, Cu.parts(late, gain, full, near), 1n), List.get(&2, G.Cell, Cu.cells(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3), 1n), Game.North{}, B.plain(0n), 2n, Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)), Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold), lands(late, gain, full, near, m, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, b, low, nap, z0, z1, z3, done, todo, sold, t, e)))

# WHAT AN OFFER OF THE CRUCIBLE DOES, for every order of its neighbours (codes) and
# wherever it starts to look (turn). c: whether the belt outside takes an item.
law offered:
  for c: Bool
  for +codes: +List<Nat>
  for +turn: Nat
  for +late: Bool
  for +gain: U32
  for +full: U32
  for +near: +List<B.Way>
  for +m: Cu.Kt
  for +Sb: Li.Pos
  for +Sl: U32
  for +Sn: Nat
  for +Cb: Li.Pos
  for +Cl: U32
  for +Cn: Nat
  for +Yb: Li.Pos
  for +Yl: U32
  for +Yn: Nat
  for +b: Li.Pos
  for +low: U32
  for +nap: Nat
  for +z0: Nat
  for +z1: Nat
  for +z3: Nat
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +t: B.Tick
  for +e: {Li.takes(b, low) == c : Bool}
  Gone(c, Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{Li.push(b), low, 0n}, z0, z1, z3, done, M.wake(Nat.is_eq(nap, 60n), 7n, todo), sold), G.unload(Cu.parts(late, gain, full, near), t, 0n, B.permute(codes, sides()), turn, G.only(2n, None{}), Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)))

def offered(c, codes, turn, late, gain, full, near, m, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, b, low, nap, z0, z1, z3, done, todo, sold, t, e):
  match c:
    case True{}:
      went(G.scan(B.permute(codes, sides()), turn, Cu.parts(late, gain, full, near), Cu.cells(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3), B.plain(0n), G.only(2n, None{})), late, gain, full, near, m, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, b, low, nap, z0, z1, z3, done, todo, sold, t, e,
        Ou.scan_finds(codes, sides(), turn, Cu.parts(late, gain, full, near), Cu.cells(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3), B.plain(0n), G.only(2n, None{}), 1n, Game.North{}, 2n, (({==}, says(True{}, late, gain, full, near, m, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, b, low, nap, z0, z1, z3, e)), ({==}, (other(late, gain, full, near, m, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, b, low, nap, z0, z1, z3), Unit{}))), {==}))
    case False{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(B.permute(codes, sides()), turn, Cu.parts(late, gain, full, near), Cu.cells(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3), B.plain(0n), G.only(2n, None{})), None{},
        scan_none(codes, sides(), turn, Cu.parts(late, gain, full, near), Cu.cells(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3), B.plain(0n), G.only(2n, None{}), Game.North{}, 2n, (says(False{}, late, gain, full, near, m, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, b, low, nap, z0, z1, z3, e), ({==}, (other(late, gain, full, near, m, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, b, low, nap, z0, z1, z3), Unit{}))), (says(False{}, late, gain, full, near, m, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, b, low, nap, z0, z1, z3, e), ({==}, (other(late, gain, full, near, m, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, b, low, nap, z0, z1, z3), Unit{}))))) :
        {G.emit(_, Cu.parts(late, gain, full, near), t, B.plain(0n), Cu.work(m, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, On.Bt{b, low, nap}, z0, z1, z3, done, todo, sold)) == None{} : Maybe<&2, G.Sent>}
      {==}
