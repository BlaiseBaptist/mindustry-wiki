import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# An item given to a sorter or gate: what happens, said by where it goes. For any print.

# Whether the block at side d takes an item that comes through the gate.
def acc(+parts: +List<G.Part>, +w: G.Work, +me: Nat, +kind: B.Valve, +near: B.Four, +f: B.From, +item: Nat, +d: Game.Rot) -> Bool:
  G.accepts(2n, parts, G.cells_of(w), B.pick4(near, d), G.part_at(parts, B.pick4(near, d)), G.cell_at(G.cells_of(w), B.pick4(near, d)), d, B.onward(Some{me}, kind, f), item)

def picked(+parts: +List<G.Part>, +w: G.Work, +me: Nat, +kind: B.Valve, +set: Maybe<&2, Nat>, +near: B.Four, +sides: B.Sides, +dir: Game.Rot, +f: B.From, +item: Nat) -> B.Pick:
  B.plan(kind, G.straight(kind, set, item), dir, acc(parts, w, me, kind, near, f, item, dir),
    acc(parts, w, me, kind, near, f, item, B.right(dir)), acc(parts, w, me, kind, near, f, item, B.left(dir)), sides)

def pass(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +kind: B.Valve, +near: B.Four, +sides: B.Sides, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +pk: B.Pick) -> G.Work:
  +v = {G.flip(Some{me}, pk, sides, w) : G.Work}
  G.hand(2n, parts, t, B.target(near, pk), G.part_at(parts, B.target(near, pk)), G.cell_at(G.cells_of(v), B.target(near, pk)), B.heading(pk, dir), B.onward(Some{me}, kind, f), item, v)

def via(pk: B.Pick, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +kind: B.Valve, +near: B.Four, +sides: B.Sides, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) -> Maybe<&2, G.Work>:
  match pk:
    case B.Stay{}:
      None{}
    case B.Go{+turn, +flip}:
      Some{pass(parts, t, me, kind, near, sides, dir, f, item, w, B.Go{turn, flip})}

def held(ok: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match ok:
    case True{}:
      Some{w}
    case False{}:
      None{}

def flips(s: B.Sides) -> Maybe<&2, G.Cell>:
  match s:
    case B.Sides{e, n, w, s2}:
      Some{G.Flips{e, n, w, s2}}

law gate_gives:
  for sides: B.Sides
  for +pk: B.Pick
  for +parts: +List<G.Part>
  for +t: B.Tick
  for +me: Nat
  for +kind: B.Valve
  for +set: Maybe<&2, Nat>
  for +near: B.Four
  for +dir: Game.Rot
  for +f: B.From
  for +item: Nat
  for +w: G.Work
  for +e: {picked(parts, w, me, kind, set, near, sides, dir, f, item) == pk : B.Pick}
  for +e3: {B.third_of(f) == False{} : Bool}
  for +ep: {G.part_at(parts, Some{me}) == Some{G.Gate{kind, set, near}} : Maybe<&2, G.Part>}
  for +ec: {G.cell_at(G.cells_of(w), Some{me}) == flips(sides) : Maybe<&2, G.Cell>}
  {G.give(parts, t, Some{me}, dir, f, item, w) == via(pk, parts, t, me, kind, near, sides, dir, f, item, w) : Maybe<&2, G.Work>}

def ready(third: Bool, +pk: B.Pick, h: {third == False{} : Bool}) -> {(Bool.not(third) && B.going(pk)) == B.going(pk) : Bool}:
  match third:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({False{} == B.going(pk) : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, h)))

def sent_via(pk: B.Pick, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +kind: B.Valve, +near: B.Four, +sides: B.Sides, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) ->
    {held(B.going(pk), pass(parts, t, me, kind, near, sides, dir, f, item, w, pk)) == via(pk, parts, t, me, kind, near, sides, dir, f, item, w) : Maybe<&2, G.Work>}:
  match pk:
    case B.Stay{}:
      {==}
    case B.Go{+turn, +flip}:
      {==}

def sent_held(ok: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) ->
    {G.sent(ok, parts, t, to, dir, f, item, w) == held(ok, G.hand(3n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item, w)) : Maybe<&2, G.Work>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def gate_gives(sides, pk, parts, t, me, kind, set, near, dir, f, item, w, e, e3, ep, ec):
  match sides:
    case B.Sides{+e1, +e2, +e4, +e5}:
      +c = {G.accepts(3n, parts, G.cells_of(w), Some{me}, G.part_at(parts, Some{me}), G.cell_at(G.cells_of(w), Some{me}), dir, f, item) : Bool}
      +V = {via(pk, parts, t, me, kind, near, B.Sides{e1, e2, e4, e5}, dir, f, item, w) : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Work>, G.sent(c, parts, t, Some{me}, dir, f, item, w), held(c, G.hand(3n, parts, t, Some{me}, G.part_at(parts, Some{me}), G.cell_at(G.cells_of(w), Some{me}), dir, f, item, w)), sent_held(c, parts, t, Some{me}, dir, f, item, w)) :
        {_ == V : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Part>, G.part_at(parts, Some{me}), Some{G.Gate{kind, set, near}}, ep) :
        {held(G.accepts(3n, parts, G.cells_of(w), Some{me}, _, G.cell_at(G.cells_of(w), Some{me}), dir, f, item), G.hand(3n, parts, t, Some{me}, _, G.cell_at(G.cells_of(w), Some{me}), dir, f, item, w)) == V : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), Some{me}), flips(B.Sides{e1, e2, e4, e5}), ec) :
        {held(G.accepts(3n, parts, G.cells_of(w), Some{me}, Some{G.Gate{kind, set, near}}, _, dir, f, item), G.hand(3n, parts, t, Some{me}, Some{G.Gate{kind, set, near}}, _, dir, f, item, w)) == V : Maybe<&2, G.Work>}
      %Equal.sym(B.Pick, picked(parts, w, me, kind, set, near, B.Sides{e1, e2, e4, e5}, dir, f, item), pk, e) :
        {held(Bool.not(B.third_of(f)) && B.going(_), pass(parts, t, me, kind, near, B.Sides{e1, e2, e4, e5}, dir, f, item, w, _)) == V : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Bool.not(B.third_of(f)) && B.going(pk), B.going(pk), ready(B.third_of(f), pk, e3)) :
        {held(_, pass(parts, t, me, kind, near, B.Sides{e1, e2, e4, e5}, dir, f, item, w, pk)) == V : Maybe<&2, G.Work>}
      sent_via(pk, parts, t, me, kind, near, B.Sides{e1, e2, e4, e5}, dir, f, item, w)
