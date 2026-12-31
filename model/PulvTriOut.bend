import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvManyCook.bend as Co
import ./PulvTri.bend as F
import ./PulvManyPair.bend as Pa
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./PyraOut.bend as Ou

# Where the sand of the three pulverizers of PulvTri goes, whatever neighbour is asked first:
# the first two give it through the sorter to belt 8, the third to its own conveyor.
# Written by explore/pulver/proof/pre.py from triOut.src, after PulvManyOut of claude/bend2-pulver2.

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

def found_hand(+f: Maybe<&2, G.Found>, +j: Nat, +to: Nat, +dir: Game.Rot, +ps: +List<G.Part>, +t: B.Tick, +from: B.From, +w: G.Work, +v: G.Work, +h: {f == Some{G.Found{j, to, dir, 0n}} : Maybe<&2, G.Found>},
  +g: {G.hand(3n, ps, t, Some{to}, List.get(&2, G.Part, ps, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, from, 0n, w) == v : G.Work}) -> {G.emit(f, ps, t, from, w) == Some{G.Sent{1n+j, 0n, v}} : Maybe<&2, G.Sent>}:
  %Equal.sym(Maybe<&2, G.Found>, f, Some{G.Found{j, to, dir, 0n}}, h) : {G.emit(_, ps, t, from, w) == Some{G.Sent{1n+j, 0n, v}} : Maybe<&2, G.Sent>}
  Equal.cong(G.Work, Maybe<&2, G.Sent>, y => Some{G.Sent{1n+j, 0n, y}}, G.hand(3n, ps, t, Some{to}, List.get(&2, G.Part, ps, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, from, 0n, w), v, g)

def none_hand(+f: Maybe<&2, G.Found>, +ps: +List<G.Part>, +t: B.Tick, +from: B.From, +w: G.Work, +h: {f == None{} : Maybe<&2, G.Found>}) -> {G.emit(f, ps, t, from, w) == None{} : Maybe<&2, G.Sent>}:
  %Equal.sym(Maybe<&2, G.Found>, f, None{}, h) : {G.emit(_, ps, t, from, w) == None{} : Maybe<&2, G.Sent>}
  {==}


def went_s(+b: Li.Pos, +low: U32, +i: Nat, +c: Bool, +e: {Li.takes(b, low) == c : Bool}) -> {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(i, b), i, 0, low) == Li.taken_or(c, G.Belt{Li.load(i, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}:
  %e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(i, b), i, 0, low) == Li.taken_or(_, G.Belt{Li.load(i, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}
  Li.enter(b, i, low)

def asks0(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +b7: Li.Pos, +l7: U32, +z7: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +tk: B.Tick, +e: {Li.takes(b8, l8) == c : Bool}) -> {G.wants(F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(0n), G.only(0n, None{}), F.way(3n, Game.East{})) == lets(c) : Maybe<&2, Nat>}:
  match c:
    case True{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), l8) && True{}, Li.load(0n, b8), 0n, 0, l8), Li.taken_or(True{}, G.Belt{Li.load(0n, Li.push(b8)), l8, 0n}), went_s(b8, l8, 0n, True{}, e)) : {G.first_taken(B.going(B.plan(B.Sort{}, False{}, Game.East{}, False{}, G.taken(_), False{}, B.Sides{e3, n3, w3, s3})), 0n, u => None{}) == lets(True{}) : Maybe<&2, Nat>}
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), l8) && True{}, Li.load(0n, b8), 0n, 0, l8), Li.taken_or(False{}, G.Belt{Li.load(0n, Li.push(b8)), l8, 0n}), went_s(b8, l8, 0n, False{}, e)) : {G.first_taken(B.going(B.plan(B.Sort{}, False{}, Game.East{}, False{}, G.taken(_), False{}, B.Sides{e3, n3, w3, s3})), 0n, u => None{}) == lets(False{}) : Maybe<&2, Nat>}
      {==}

def hand0(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +b7: Li.Pos, +l7: U32, +z7: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Li.takes(b8, l8) == True{} : Bool}) -> {G.hand(3n, F.parts(t, sp, s2, c0, c1, c2), tk, Some{3n}, List.get(&2, G.Part, F.parts(t, sp, s2, c0, c1, c2), 3n), List.get(&2, G.Cell, F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), 3n), Game.East{}, B.plain(0n), 0n, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold)) == F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold) : G.Work}:
  %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), l8) && True{}, Li.load(0n, b8), 0n, 0, l8), Some{G.Belt{Li.load(0n, Li.push(b8)), l8, 0n}}, went_s(b8, l8, 0n, True{}, e)) : {Ga.pass(F.parts(t, sp, s2, c0, c1, c2), tk, 3n, B.Sort{}, B.Four{Some{1n}, Some{7n}, Some{0n}, Some{8n}}, B.Sides{e3, n3, w3, s3}, Game.East{}, B.plain(0n), 0n, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold), B.plan(B.Sort{}, False{}, Game.East{}, False{}, G.taken(_), False{}, B.Sides{e3, n3, w3, s3})) == F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold) : G.Work}
  %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), l8) && True{}, Li.load(0n, b8), 0n, 0, l8), Some{G.Belt{Li.load(0n, Li.push(b8)), l8, 0n}}, went_s(b8, l8, 0n, True{}, e)) : {G.stored(_, Nat.is_eq(z8, 60n), Some{8n}, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold)) == F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold) : G.Work}
  {==}

def exit0.yes(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +b7: Li.Pos, +l7: U32, +z7: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +turn: Nat, +e: {Li.takes(b8, l8) == True{} : Bool}, found: Ou.Finds(G.scan(B.permute(c0, F.near0()), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(0n), G.only(0n, None{})), 3n, Game.East{}, 0n)) -> Co.Sends(True{}, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold), G.unload(F.parts(t, sp, s2, c0, c1, c2), tk, 0n, B.permute(c0, F.near0()), turn, G.only(0n, None{}), F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold))):
  (+j, +h) = found
  (1n+j, found_hand(G.scan(B.permute(c0, F.near0()), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(0n), G.only(0n, None{})), j, 3n, Game.East{}, F.parts(t, sp, s2, c0, c1, c2), tk, B.plain(0n), F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold), F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold), h, hand0(t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, done, todo, sold, e)))

def exit0.at(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +b7: Li.Pos, +l7: U32, +z7: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +turn: Nat, +e: {Li.takes(b8, l8) == c : Bool}) -> Co.Sends(c, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold), G.unload(F.parts(t, sp, s2, c0, c1, c2), tk, 0n, B.permute(c0, F.near0()), turn, G.only(0n, None{}), F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold))):
  match c:
    case True{}:
      exit0.yes(t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, done, todo, sold, turn, e, Ou.scan_finds(c0, F.near0(), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(0n), G.only(0n, None{}), 3n, Game.East{}, 0n, (({==}, asks0(True{}, t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, e)), ({==}, Unit{})), {==}))
    case False{}:
      none_hand(G.scan(B.permute(c0, F.near0()), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(0n), G.only(0n, None{})), F.parts(t, sp, s2, c0, c1, c2), tk, B.plain(0n), F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold), scan_none(c0, F.near0(), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(0n), G.only(0n, None{}), Game.East{}, 0n,
        (asks0(False{}, t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, e), ({==}, Unit{})), (asks0(False{}, t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, e), ({==}, Unit{}))))

def asks1(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +b7: Li.Pos, +l7: U32, +z7: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +tk: B.Tick, +e: {Li.takes(b8, l8) == c : Bool}) -> {G.wants(F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(1n), G.only(0n, None{}), F.way(3n, Game.West{})) == lets(c) : Maybe<&2, Nat>}:
  match c:
    case True{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), l8) && True{}, Li.load(0n, b8), 0n, 0, l8), Li.taken_or(True{}, G.Belt{Li.load(0n, Li.push(b8)), l8, 0n}), went_s(b8, l8, 0n, True{}, e)) : {G.first_taken(B.going(B.plan(B.Sort{}, False{}, Game.West{}, False{}, False{}, G.taken(_), B.Sides{e3, n3, w3, s3})), 0n, u => None{}) == lets(True{}) : Maybe<&2, Nat>}
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), l8) && True{}, Li.load(0n, b8), 0n, 0, l8), Li.taken_or(False{}, G.Belt{Li.load(0n, Li.push(b8)), l8, 0n}), went_s(b8, l8, 0n, False{}, e)) : {G.first_taken(B.going(B.plan(B.Sort{}, False{}, Game.West{}, False{}, False{}, G.taken(_), B.Sides{e3, n3, w3, s3})), 0n, u => None{}) == lets(False{}) : Maybe<&2, Nat>}
      {==}

def hand1(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +b7: Li.Pos, +l7: U32, +z7: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Li.takes(b8, l8) == True{} : Bool}) -> {G.hand(3n, F.parts(t, sp, s2, c0, c1, c2), tk, Some{3n}, List.get(&2, G.Part, F.parts(t, sp, s2, c0, c1, c2), 3n), List.get(&2, G.Cell, F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), 3n), Game.West{}, B.plain(1n), 0n, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold)) == F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold) : G.Work}:
  %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), l8) && True{}, Li.load(0n, b8), 0n, 0, l8), Some{G.Belt{Li.load(0n, Li.push(b8)), l8, 0n}}, went_s(b8, l8, 0n, True{}, e)) : {Ga.pass(F.parts(t, sp, s2, c0, c1, c2), tk, 3n, B.Sort{}, B.Four{Some{1n}, Some{7n}, Some{0n}, Some{8n}}, B.Sides{e3, n3, w3, s3}, Game.West{}, B.plain(1n), 0n, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold), B.plan(B.Sort{}, False{}, Game.West{}, False{}, False{}, G.taken(_), B.Sides{e3, n3, w3, s3})) == F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold) : G.Work}
  %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), l8) && True{}, Li.load(0n, b8), 0n, 0, l8), Some{G.Belt{Li.load(0n, Li.push(b8)), l8, 0n}}, went_s(b8, l8, 0n, True{}, e)) : {G.stored(_, Nat.is_eq(z8, 60n), Some{8n}, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold)) == F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold) : G.Work}
  {==}

def exit1.yes(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +b7: Li.Pos, +l7: U32, +z7: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +turn: Nat, +e: {Li.takes(b8, l8) == True{} : Bool}, found: Ou.Finds(G.scan(B.permute(c1, F.near1()), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(1n), G.only(0n, None{})), 3n, Game.West{}, 0n)) -> Co.Sends(True{}, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold), G.unload(F.parts(t, sp, s2, c0, c1, c2), tk, 1n, B.permute(c1, F.near1()), turn, G.only(0n, None{}), F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold))):
  (+j, +h) = found
  (1n+j, found_hand(G.scan(B.permute(c1, F.near1()), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(1n), G.only(0n, None{})), j, 3n, Game.West{}, F.parts(t, sp, s2, c0, c1, c2), tk, B.plain(1n), F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold), F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold), h, hand1(t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, done, todo, sold, e)))

def exit1.at(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +b7: Li.Pos, +l7: U32, +z7: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +turn: Nat, +e: {Li.takes(b8, l8) == c : Bool}) -> Co.Sends(c, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{Li.push(b8), l8, 0n}, nb, done, M.wake(Nat.is_eq(z8, 60n), 8n, todo), sold), G.unload(F.parts(t, sp, s2, c0, c1, c2), tk, 1n, B.permute(c1, F.near1()), turn, G.only(0n, None{}), F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold))):
  match c:
    case True{}:
      exit1.yes(t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, done, todo, sold, turn, e, Ou.scan_finds(c1, F.near1(), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(1n), G.only(0n, None{}), 3n, Game.West{}, 0n, (({==}, asks1(True{}, t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, e)), ({==}, Unit{})), {==}))
    case False{}:
      none_hand(G.scan(B.permute(c1, F.near1()), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(1n), G.only(0n, None{})), F.parts(t, sp, s2, c0, c1, c2), tk, B.plain(1n), F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb, done, todo, sold), scan_none(c1, F.near1(), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{b7, l7, z7}, F.Band{b8, l8, z8}, nb), B.plain(1n), G.only(0n, None{}), Game.West{}, 0n,
        (asks1(False{}, t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, e), ({==}, Unit{})), (asks1(False{}, t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, e), ({==}, Unit{}))))

# ---- For whole states ----

def full(x: F.Band) -> Bool:
  match x:
    case F.Band{b, low, nap}:
      Li.takes(b, low)

# A sand more on the belt.
def more(x: F.Band) -> F.Band:
  match x:
    case F.Band{b, low, nap}:
      F.Band{Li.push(b), low, 0n}

def naps(x: F.Band) -> Bool:
  match x:
    case F.Band{b, low, nap}:
      Nat.is_eq(nap, 60n)

def exits0(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +tk: B.Tick) -> Co.Exits(t, tk, F.parts(t, sp, s2, c0, c1, c2), 0n, B.permute(c0, F.near0()), F.work(m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, done, todo, sold), F.work(m0, m1, m2, ks, fs, lf, bc, bi, more(bs), nb, done, M.wake(naps(bs), 8n, todo), sold), full(bs)):
  match m0 m1 m2 fs bi bs:
    case F.Mill{+a0, +p0, +t0} F.Mill{+a1, +p1, +t1} F.Mill{+a2, +p2, +t2} B.Sides{+e3, +n3, +w3, +s3} F.Band{+b7, +l7, +z7} F.Band{+b8, +l8, +z8}:
      +turn => exit0.at(Li.takes(b8, l8), t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, done, todo, sold, turn, {==})

def exits1(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +tk: B.Tick) -> Co.Exits(t, tk, F.parts(t, sp, s2, c0, c1, c2), 1n, B.permute(c1, F.near1()), F.work(m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, done, todo, sold), F.work(m0, m1, m2, ks, fs, lf, bc, bi, more(bs), nb, done, M.wake(naps(bs), 8n, todo), sold), full(bs)):
  match m0 m1 m2 fs bi bs:
    case F.Mill{+a0, +p0, +t0} F.Mill{+a1, +p1, +t1} F.Mill{+a2, +p2, +t2} B.Sides{+e3, +n3, +w3, +s3} F.Band{+b7, +l7, +z7} F.Band{+b8, +l8, +z8}:
      +turn => exit1.at(Li.takes(b8, l8), t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk, done, todo, sold, turn, {==})

# The third gives its sand to conveyor 5 from the side if that is empty.
def exit2.yes(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +nc: Nat, +bi: F.Band, +bs: F.Band, +nb: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +tk: B.Tick, +turn: Nat, found: Ou.Finds(G.scan(B.permute(c2, F.near2()), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(m0, m1, m2, ks, fs, lf, F.Band{Li.P0{}, M.one(), nc}, bi, bs, nb), B.plain(2n), G.only(0n, None{})), 5n, Game.East{}, 0n)) -> Co.Sends(True{}, F.work(m0, m1, m2, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Nat.is_eq(nc, 60n), 5n, todo), sold), G.unload(F.parts(t, sp, s2, c0, c1, c2), tk, 2n, B.permute(c2, F.near2()), turn, G.only(0n, None{}), F.work(m0, m1, m2, ks, fs, lf, F.Band{Li.P0{}, M.one(), nc}, bi, bs, nb, done, todo, sold))):
  (+j, +h) = found
  (1n+j, found_hand(G.scan(B.permute(c2, F.near2()), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(m0, m1, m2, ks, fs, lf, F.Band{Li.P0{}, M.one(), nc}, bi, bs, nb), B.plain(2n), G.only(0n, None{})), j, 5n, Game.East{}, F.parts(t, sp, s2, c0, c1, c2), tk, B.plain(2n), F.work(m0, m1, m2, ks, fs, lf, F.Band{Li.P0{}, M.one(), nc}, bi, bs, nb, done, todo, sold), F.work(m0, m1, m2, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Nat.is_eq(nc, 60n), 5n, todo), sold), h, {==}))

def exits2(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +nc: Nat, +bi: F.Band, +bs: F.Band, +nb: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +tk: B.Tick) -> Co.Exits(t, tk, F.parts(t, sp, s2, c0, c1, c2), 2n, B.permute(c2, F.near2()), F.work(m0, m1, m2, ks, fs, lf, F.Band{Li.P0{}, M.one(), nc}, bi, bs, nb, done, todo, sold), F.work(m0, m1, m2, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Nat.is_eq(nc, 60n), 5n, todo), sold), True{}):
  +turn => exit2.yes(t, sp, s2, c0, c1, c2, m0, m1, m2, ks, fs, lf, nc, bi, bs, nb, done, todo, sold, tk, turn, Ou.scan_finds(c2, F.near2(), turn, F.parts(t, sp, s2, c0, c1, c2), F.cells(m0, m1, m2, ks, fs, lf, F.Band{Li.P0{}, M.one(), nc}, bi, bs, nb), B.plain(2n), G.only(0n, None{}), 5n, Game.East{}, 0n, ({==}, (({==}, {==}), Unit{})), {==}))
