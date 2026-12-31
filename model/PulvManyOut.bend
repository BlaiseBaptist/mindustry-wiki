import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvManyCook.bend as Co
import ./PulvManyFour.bend as F
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./PyraOut.bend as Ou

# Where the sand of the four pulverizers of PulvManyFour goes, whatever neighbour
# is asked first: the two below give it to the belt to the south, the two above to
# the one to the north. Written by explore/pulver/many/proof/pre.py from ManyOut.src.

# Nothing is found if whatever is found is block 98 and is block 99
# (nowhere, neither and scan_none are from PyraPairOut of claude/bend2-pyratite).
def nowhere(x: Maybe<&2, G.Found>, +dir: Game.Rot, +item: Nat, +a: Ou.Fine(x, 98n, dir, item), +b: Ou.Fine(x, 99n, dir, item)) -> {x == None{} : Maybe<&2, G.Found>}:
  match x:
    case None{}:
      {==}
    case Some{G.Found{+k, +t, +d, +i}}:
      (+h, r) = a
      (+g, s) = b
      Empty.absurd({Some{G.Found{k, t, d, i}} == None{} : Maybe<&2, G.Found>}, M.clash((%Equal.trans(Nat, 98n, t, 99n, Equal.sym(Nat, t, 98n, h), g) : {Nat.is_eq(98n, _) == True{} : Bool}; {==})))

def neither(+x: Maybe<&2, G.Found>, +ws: +List<B.Way>, +turn: Nat, +ps: +List<G.Part>, +cs: +List<G.Cell>, +f: B.From, +o: G.Offer, +h: {x == None{} : Maybe<&2, G.Found>}, +g: {G.seek(ws, 0n, turn, False{}, ps, cs, f, o) == None{} : Maybe<&2, G.Found>}) ->
    {G.or_early(x, ws, turn, ps, cs, f, o) == None{} : Maybe<&2, G.Found>}:
  %Equal.sym(Maybe<&2, G.Found>, x, None{}, h) : {G.or_early(_, ws, turn, ps, cs, f, o) == None{} : Maybe<&2, G.Found>}
  g

def scan_none(+codes: +List<Nat>, +ws: +List<B.Way>, +turn: Nat, +ps: +List<G.Part>, +cs: +List<G.Cell>, +f: B.From, +o: G.Offer, +dir: Game.Rot, +item: Nat,
  +a: Ou.Every(ps, cs, f, o, 98n, dir, item, ws), +b: Ou.Every(ps, cs, f, o, 99n, dir, item, ws)) -> {G.scan(B.permute(codes, ws), turn, ps, cs, f, o) == None{} : Maybe<&2, G.Found>}:
  +va = {Ou.every_order(ps, cs, f, o, 98n, dir, item, codes, ws, a) : Ou.Every(ps, cs, f, o, 98n, dir, item, B.permute(codes, ws))}
  +vb = {Ou.every_order(ps, cs, f, o, 99n, dir, item, codes, ws, b) : Ou.Every(ps, cs, f, o, 99n, dir, item, B.permute(codes, ws))}
  neither(G.seek(B.permute(codes, ws), 0n, turn, True{}, ps, cs, f, o), B.permute(codes, ws), turn, ps, cs, f, o,
    nowhere(G.seek(B.permute(codes, ws), 0n, turn, True{}, ps, cs, f, o), dir, item, Ou.seek_fine(B.permute(codes, ws), 0n, turn, True{}, ps, cs, f, o, 98n, dir, item, va), Ou.seek_fine(B.permute(codes, ws), 0n, turn, True{}, ps, cs, f, o, 99n, dir, item, vb)),
    nowhere(G.seek(B.permute(codes, ws), 0n, turn, False{}, ps, cs, f, o), dir, item, Ou.seek_fine(B.permute(codes, ws), 0n, turn, False{}, ps, cs, f, o, 98n, dir, item, va), Ou.seek_fine(B.permute(codes, ws), 0n, turn, False{}, ps, cs, f, o, 99n, dir, item, vb)))

def lets(c: Bool) -> Maybe<&2, Nat>:
  match c:
    case True{}:
      Some{0n}
    case False{}:
      None{}

# The way a sand has through the second gate: as PyraGate.pass, for one hand less.
def pass2(+ps: +List<G.Part>, +t: B.Tick, +me: Nat, +kind: B.Valve, +near: B.Four, +sides: B.Sides, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +pk: B.Pick) -> G.Work:
  +v = {G.flip(Some{me}, pk, sides, w) : G.Work}
  G.hand(1n, ps, t, B.target(near, pk), G.part_at(ps, B.target(near, pk)), G.cell_at(G.cells_of(v), B.target(near, pk)), B.heading(pk, dir), B.onward(Some{me}, kind, f), item, v)

def found_hand(+f: Maybe<&2, G.Found>, +j: Nat, +to: Nat, +dir: Game.Rot, +ps: +List<G.Part>, +t: B.Tick, +from: B.From, +w: G.Work, +v: G.Work, +h: {f == Some{G.Found{j, to, dir, 0n}} : Maybe<&2, G.Found>},
  +g: {G.hand(3n, ps, t, Some{to}, List.get(&2, G.Part, ps, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, from, 0n, w) == v : G.Work}) -> {G.emit(f, ps, t, from, w) == Some{G.Sent{1n+j, 0n, v}} : Maybe<&2, G.Sent>}:
  %Equal.sym(Maybe<&2, G.Found>, f, Some{G.Found{j, to, dir, 0n}}, h) : {G.emit(_, ps, t, from, w) == Some{G.Sent{1n+j, 0n, v}} : Maybe<&2, G.Sent>}
  Equal.cong(G.Work, Maybe<&2, G.Sent>, y => Some{G.Sent{1n+j, 0n, y}}, G.hand(3n, ps, t, Some{to}, List.get(&2, G.Part, ps, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, from, 0n, w), v, g)

def none_hand(+f: Maybe<&2, G.Found>, +ps: +List<G.Part>, +t: B.Tick, +from: B.From, +w: G.Work, +h: {f == None{} : Maybe<&2, G.Found>}) -> {G.emit(f, ps, t, from, w) == None{} : Maybe<&2, G.Sent>}:
  %Equal.sym(Maybe<&2, G.Found>, f, None{}, h) : {G.emit(_, ps, t, from, w) == None{} : Maybe<&2, G.Sent>}
  {==}

# In the names: 0 and 1 are the pulverizers below, 2 and 3 those above.

def went_s(+b: Li.Pos, +low: U32, +i: Nat, +c: Bool, +e: {Li.takes(b, low) == c : Bool}) -> {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(i, b), i, 0, low) == Li.taken_or(c, G.Belt{Li.load(i, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}:
  %e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(i, b), i, 0, low) == Li.taken_or(_, G.Belt{Li.load(i, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}
  Li.enter(b, i, low)

