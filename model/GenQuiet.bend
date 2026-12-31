import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# PasteQuiet of claude/bend2-paste (99a01bc) for GenBlocks. Power does nothing for a
# phase conveyor without a link: such an end only hands on what comes in. A
# bridge conveyor needs none. So a print whose unlinked ends get power from a link
# that the game adds runs as before.
#
# quiet takes the power from those. There is one lemma for each function of
# GenBlocks.bend that sees the parts: f_quiet says that f does the same with quiet
# parts. explore/recipe/paste/quiet.py wrote them from the text of GenBlocks.bend, and
# the checker checks each. The last one, tick_quiet, is about a whole tick.

def leads(to: Maybe<&2, B.Way>) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{w}:
      True{}

# Power counts for this end.
def counts(phase: Bool, to: Maybe<&2, B.Way>) -> Bool:
  match phase:
    case True{}:
      leads(to)
    case False{}:
      False{}

def quiet(p: G.Part) -> G.Part:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      G.Track{speed, armored, rot, front, aligned}
    case G.Oven{powered, late, gain, full, near}:
      G.Oven{powered, late, gain, full, near}
    case G.Hub{near}:
      G.Hub{near}
    case G.Cross{near}:
      G.Cross{near}
    case G.Span{+phase, powered, +to, open, near}:
      G.Span{phase, counts(phase, to) && powered, to, open, near}
    case G.Gate{kind, item, near}:
      G.Gate{kind, item, near}
    case G.Lifter{item, kinds, grain, unit, full}:
      G.Lifter{item, kinds, grain, unit, full}
    case G.Stack{dock, front, near}:
      G.Stack{dock, front, near}
    case G.Sink{goal}:
      G.Sink{goal}
    case G.Fixed{}:
      G.Fixed{}

def quiets(ps: +List<G.Part>) -> +List<G.Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      quiet(p) <> quiets(r)

def quietm(p: Maybe<&2, G.Part>) -> Maybe<&2, G.Part>:
  match p:
    case None{}:
      None{}
    case Some{x}:
      Some{quiet(x)}

def get_quiet(ps: +List<G.Part>, k: Nat) ->
    {List.get(&2, G.Part, quiets(ps), k) == quietm(List.get(&2, G.Part, ps, k)) : Maybe<&2, G.Part>}:
  match ps:
    case Nil{}:
      {==}
    case Con{p, r}:
      match k:
        case 0n:
          {==}
        case 1n+j:
          get_quiet(r, j)

def part_at_quiet(ps: +List<G.Part>, i: Maybe<&2, Nat>) ->
    {G.part_at(quiets(ps), i) == quietm(G.part_at(ps, i)) : Maybe<&2, G.Part>}:
  match i:
    case None{}:
      {==}
    case Some{k}:
      get_quiet(ps, k)

def length_quiet(ps: +List<G.Part>) -> {List.length(&2, G.Part, quiets(ps)) == List.length(&2, G.Part, ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{p, r}:
      %length_quiet(r) : {1n+List.length(&2, G.Part, quiets(r)) == 1n+_ : Nat}
      {==}

# ---- The functions of GenBlocks.bend, one by one ----

def take_quiet(+part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool) ->
    {G.take(quietm(part), cell, dir, f, item, tock) == G.take(part, cell, dir, f, item, tock) : Maybe<&2, G.Cell>}:
  match part:
    case None{}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}}:
      {==}
    case Some{G.Hub{near}}:
      {==}
    case Some{G.Cross{near}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}}:
      match cell:
        case None{}:
          {==}
        case Some{G.Belt{load, low, nap}}:
          {==}
        case Some{G.Craft{k, held, progress, turn}}:
          {==}
        case Some{G.Held{held, from, gate, age, turns}}:
          {==}
        case Some{G.Lanes{seen, e, n, w, s}}:
          {==}
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          {==}
        case Some{G.Flips{e, n, w, s}}:
          {==}
        case Some{G.Lift{timer, last, partners}}:
          {==}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Gate{kind, set, near}}:
      {==}
    case Some{G.Lifter{set, kinds, grain, unit, full}}:
      {==}
    case Some{G.Stack{dock, front, near}}:
      {==}
    case Some{G.Sink{goal}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

def accepts_quiet(+fuel: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Maybe<&2, Nat>, +part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat) ->
    {G.accepts(fuel, quiets(parts), cells, me, quietm(part), cell, dir, f, item) == G.accepts(fuel, parts, cells, me, part, cell, dir, f, item) : Bool}:
  match fuel:
    case 0n:
      {==}
    case 1n+p:
      match part:
        case Some{G.Gate{+kind, +set, +near}}:
          match cell:
            case Some{G.Flips{+e, +n, +w, +s}}:
              %accepts_quiet(p, parts, cells, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w, s}}, dir, f, item) == Bool.not(B.third_of(f)) && B.going(B.plan(kind, G.straight(kind, set, item), dir, _, G.accepts(p, parts, cells, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, cells, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s})) : Bool}
              %part_at_quiet(parts, B.pick4(near, dir)) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w, s}}, dir, f, item) == Bool.not(B.third_of(f)) && B.going(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), cells, B.pick4(near, dir), _, G.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, cells, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, cells, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s})) : Bool}
              %accepts_quiet(p, parts, cells, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w, s}}, dir, f, item) == Bool.not(B.third_of(f)) && B.going(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), cells, B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, G.accepts(p, parts, cells, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s})) : Bool}
              %part_at_quiet(parts, B.pick4(near, B.right(dir))) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w, s}}, dir, f, item) == Bool.not(B.third_of(f)) && B.going(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), cells, B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), cells, B.pick4(near, B.right(dir)), _, G.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, cells, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s})) : Bool}
              %accepts_quiet(p, parts, cells, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w, s}}, dir, f, item) == Bool.not(B.third_of(f)) && B.going(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), cells, B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), cells, B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w, s})) : Bool}
              %part_at_quiet(parts, B.pick4(near, B.left(dir))) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w, s}}, dir, f, item) == Bool.not(B.third_of(f)) && B.going(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), cells, B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), cells, B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), cells, B.pick4(near, B.left(dir)), _, G.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s})) : Bool}
              {==}
            case None{}:
              {==}
            case Some{G.Belt{+load1, +low1, +nap1}}:
              {==}
            case Some{G.Craft{+maker2, +held2, +progress2, +turn2}}:
              {==}
            case Some{G.Held{+item3, +from3, +gate3, +age3, +turns3}}:
              {==}
            case Some{G.Lanes{+seen4, +e4, +n4, +w4, +s4}}:
              {==}
            case Some{G.Stock{+held5, +take5, +turn5, +buffer5, +count5, +had5}}:
              {==}
            case Some{G.Lift{+timer6, +last6, +partners6}}:
              {==}
            case Some{G.Tray{+last7, +count7, +full7, +cool7, +warm7, +turn7}}:
              {==}
            case Some{G.Still{}}:
              {==}
        case Some{G.Sink{+goal}}:
          {==}
        case None{}:
          %take_quiet(None{}, cell, dir, f, item, False{}) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(None{}), cell, dir, f, item) == G.taken(_) : Bool}
          {==}
        case Some{G.Track{+speed9, +armored9, +rot9, +front9, +aligned9}}:
          %take_quiet(Some{G.Track{speed9, armored9, rot9, front9, aligned9}}, cell, dir, f, item, False{}) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Track{speed9, armored9, rot9, front9, aligned9}}), cell, dir, f, item) == G.taken(_) : Bool}
          {==}
        case Some{G.Oven{+powered10, +late10, +gain10, +full10, +near10}}:
          %take_quiet(Some{G.Oven{powered10, late10, gain10, full10, near10}}, cell, dir, f, item, False{}) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Oven{powered10, late10, gain10, full10, near10}}), cell, dir, f, item) == G.taken(_) : Bool}
          {==}
        case Some{G.Hub{+near11}}:
          %take_quiet(Some{G.Hub{near11}}, cell, dir, f, item, False{}) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Hub{near11}}), cell, dir, f, item) == G.taken(_) : Bool}
          {==}
        case Some{G.Cross{+near12}}:
          %take_quiet(Some{G.Cross{near12}}, cell, dir, f, item, False{}) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Cross{near12}}), cell, dir, f, item) == G.taken(_) : Bool}
          {==}
        case Some{G.Span{+phase13, +powered13, +to13, +open13, +near13}}:
          %take_quiet(Some{G.Span{phase13, powered13, to13, open13, near13}}, cell, dir, f, item, False{}) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Span{phase13, powered13, to13, open13, near13}}), cell, dir, f, item) == G.taken(_) : Bool}
          {==}
        case Some{G.Lifter{+item14, +kinds14, +grain14, +unit14, +full14}}:
          %take_quiet(Some{G.Lifter{item14, kinds14, grain14, unit14, full14}}, cell, dir, f, item, False{}) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Lifter{item14, kinds14, grain14, unit14, full14}}), cell, dir, f, item) == G.taken(_) : Bool}
          {==}
        case Some{G.Stack{+dock15, +front15, +near15}}:
          %take_quiet(Some{G.Stack{dock15, front15, near15}}, cell, dir, f, item, False{}) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Stack{dock15, front15, near15}}), cell, dir, f, item) == G.taken(_) : Bool}
          {==}
        case Some{G.Fixed{}}:
          %take_quiet(Some{G.Fixed{}}, cell, dir, f, item, False{}) : {G.accepts(1n+p, quiets(parts), cells, me, quietm(Some{G.Fixed{}}), cell, dir, f, item) == G.taken(_) : Bool}
          {==}

def hand_quiet(+fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) ->
    {G.hand(fuel, quiets(parts), t, me, quietm(part), cell, dir, f, item, w) == G.hand(fuel, parts, t, me, part, cell, dir, f, item, w) : G.Work}:
  match fuel:
    case 0n:
      {==}
    case 1n+p:
      match part:
        case Some{G.Gate{+kind, +set, +near}}:
          match cell:
            case Some{G.Flips{+e, +n, +w2, +s}}:
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, dir)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), _, G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.right(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.left(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, dir)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), _, G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.right(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.left(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, dir)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), _, G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.right(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.left(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, dir)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), _, G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.right(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.left(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, dir)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), _, G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.right(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.left(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, dir)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), _, G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.right(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %accepts_quiet(p, parts, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %part_at_quiet(parts, B.pick4(near, B.left(dir))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), _, G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              %hand_quiet(p, parts, t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), G.part_at(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == _ : G.Work}
              %part_at_quiet(parts, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Gate{kind, set, near}}), Some{G.Flips{e, n, w2, s}}, dir, f, item, w) == G.hand(p, quiets(parts), t, B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), _, G.cell_at(G.cells_of(G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, G.flip(me, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, dir), G.part_at(quiets(parts), B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(quiets(parts), B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, quiets(parts), G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(quiets(parts), B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : G.Work}
              {==}
            case None{}:
              {==}
            case Some{G.Belt{+load17, +low17, +nap17}}:
              {==}
            case Some{G.Craft{+maker18, +held18, +progress18, +turn18}}:
              {==}
            case Some{G.Held{+item19, +from19, +gate19, +age19, +turns19}}:
              {==}
            case Some{G.Lanes{+seen20, +e20, +n20, +w20, +s20}}:
              {==}
            case Some{G.Stock{+held21, +take21, +turn21, +buffer21, +count21, +had21}}:
              {==}
            case Some{G.Lift{+timer22, +last22, +partners22}}:
              {==}
            case Some{G.Tray{+last23, +count23, +full23, +cool23, +warm23, +turn23}}:
              {==}
            case Some{G.Still{}}:
              {==}
        case Some{G.Sink{+goal}}:
          {==}
        case None{}:
          %take_quiet(None{}, cell, dir, f, item, B.tock_of(t)) : {G.hand(1n+p, quiets(parts), t, me, quietm(None{}), cell, dir, f, item, w) == G.stored(_, G.asleep(cell), me, w) : G.Work}
          {==}
        case Some{G.Track{+speed25, +armored25, +rot25, +front25, +aligned25}}:
          %take_quiet(Some{G.Track{speed25, armored25, rot25, front25, aligned25}}, cell, dir, f, item, B.tock_of(t)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Track{speed25, armored25, rot25, front25, aligned25}}), cell, dir, f, item, w) == G.stored(_, G.asleep(cell), me, w) : G.Work}
          {==}
        case Some{G.Oven{+powered26, +late26, +gain26, +full26, +near26}}:
          %take_quiet(Some{G.Oven{powered26, late26, gain26, full26, near26}}, cell, dir, f, item, B.tock_of(t)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Oven{powered26, late26, gain26, full26, near26}}), cell, dir, f, item, w) == G.stored(_, G.asleep(cell), me, w) : G.Work}
          {==}
        case Some{G.Hub{+near27}}:
          %take_quiet(Some{G.Hub{near27}}, cell, dir, f, item, B.tock_of(t)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Hub{near27}}), cell, dir, f, item, w) == G.stored(_, G.asleep(cell), me, w) : G.Work}
          {==}
        case Some{G.Cross{+near28}}:
          %take_quiet(Some{G.Cross{near28}}, cell, dir, f, item, B.tock_of(t)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Cross{near28}}), cell, dir, f, item, w) == G.stored(_, G.asleep(cell), me, w) : G.Work}
          {==}
        case Some{G.Span{+phase29, +powered29, +to29, +open29, +near29}}:
          %take_quiet(Some{G.Span{phase29, powered29, to29, open29, near29}}, cell, dir, f, item, B.tock_of(t)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Span{phase29, powered29, to29, open29, near29}}), cell, dir, f, item, w) == G.stored(_, G.asleep(cell), me, w) : G.Work}
          {==}
        case Some{G.Lifter{+item30, +kinds30, +grain30, +unit30, +full30}}:
          %take_quiet(Some{G.Lifter{item30, kinds30, grain30, unit30, full30}}, cell, dir, f, item, B.tock_of(t)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Lifter{item30, kinds30, grain30, unit30, full30}}), cell, dir, f, item, w) == G.stored(_, G.asleep(cell), me, w) : G.Work}
          {==}
        case Some{G.Stack{+dock31, +front31, +near31}}:
          %take_quiet(Some{G.Stack{dock31, front31, near31}}, cell, dir, f, item, B.tock_of(t)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Stack{dock31, front31, near31}}), cell, dir, f, item, w) == G.stored(_, G.asleep(cell), me, w) : G.Work}
          {==}
        case Some{G.Fixed{}}:
          %take_quiet(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)) : {G.hand(1n+p, quiets(parts), t, me, quietm(Some{G.Fixed{}}), cell, dir, f, item, w) == G.stored(_, G.asleep(cell), me, w) : G.Work}
          {==}

def sent_quiet(+ok: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) ->
    {G.sent(ok, quiets(parts), t, to, dir, f, item, w) == G.sent(ok, parts, t, to, dir, f, item, w) : Maybe<&2, G.Work>}:
  match ok:
    case True{}:
      %hand_quiet(3n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item, w) : {G.sent(True{}, quiets(parts), t, to, dir, f, item, w) == Some{_} : Maybe<&2, G.Work>}
      %part_at_quiet(parts, to) : {G.sent(True{}, quiets(parts), t, to, dir, f, item, w) == Some{G.hand(3n, quiets(parts), t, to, _, G.cell_at(G.cells_of(w), to), dir, f, item, w)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      {==}

def give_quiet(+parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) ->
    {G.give(quiets(parts), t, to, dir, f, item, w) == G.give(parts, t, to, dir, f, item, w) : Maybe<&2, G.Work>}:
  %accepts_quiet(3n, parts, G.cells_of(w), to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item) : {G.give(quiets(parts), t, to, dir, f, item, w) == G.sent(_, parts, t, to, dir, f, item, w) : Maybe<&2, G.Work>}
  %part_at_quiet(parts, to) : {G.give(quiets(parts), t, to, dir, f, item, w) == G.sent(G.accepts(3n, quiets(parts), G.cells_of(w), to, _, G.cell_at(G.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w) : Maybe<&2, G.Work>}
  %sent_quiet(G.accepts(3n, quiets(parts), G.cells_of(w), to, G.part_at(quiets(parts), to), G.cell_at(G.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w) : {G.give(quiets(parts), t, to, dir, f, item, w) == _ : Maybe<&2, G.Work>}
  {==}

def exits_quiet(+end: Bool, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +item: Nat, +w: G.Work) ->
    {G.exits(end, quiets(parts), t, ln, item, w) == G.exits(end, parts, t, ln, item, w) : Maybe<&2, G.Work>}:
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          %give_quiet(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w) : {G.exits(True{}, quiets(parts), t, B.Lane{me, front, rot}, item, w) == _ : Maybe<&2, G.Work>}
          {==}
    case False{}:
      {==}

def leave_quiet(+p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +item: Nat, +w: G.Work) ->
    {G.leave(p, quiets(parts), t, ln, item, w) == G.leave(p, parts, t, ln, item, w) : Maybe<&2, G.Work>}:
  %exits_quiet(U32.is_le(M.one(), p), parts, t, ln, item, w) : {G.leave(p, quiets(parts), t, ln, item, w) == _ : Maybe<&2, G.Work>}
  {==}

def move1_quiet(+a: Nat, +p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work) ->
    {G.move1(a, p, quiets(parts), t, ln, w) == G.move1(a, p, parts, t, ln, w) : G.Moved}:
  %leave_quiet(p, parts, t, ln, a, w) : {G.move1(a, p, quiets(parts), t, ln, w) == G.one.go(_, a, p, w) : G.Moved}
  {==}

def two.go_quiet(+gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work) ->
    {G.two.go(gone, a, p, b, q, speed, lim, quiets(parts), t, ln, w) == G.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w) : G.Moved}:
  match gone:
    case Some{+v}:
      %move1_quiet(b, M.lead(q, speed, lim), parts, t, ln, v) : {G.two.go(Some{v}, a, p, b, q, speed, lim, quiets(parts), t, ln, w) == _ : G.Moved}
      {==}
    case None{}:
      {==}

def move2_quiet(+a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work) ->
    {G.move2(a, p, b, q, speed, lim, quiets(parts), t, ln, w) == G.move2(a, p, b, q, speed, lim, parts, t, ln, w) : G.Moved}:
  %leave_quiet(p, parts, t, ln, a, w) : {G.move2(a, p, b, q, speed, lim, quiets(parts), t, ln, w) == G.two.go(_, a, p, b, q, speed, lim, parts, t, ln, w) : G.Moved}
  %two.go_quiet(G.leave(p, quiets(parts), t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w) : {G.move2(a, p, b, q, speed, lim, quiets(parts), t, ln, w) == _ : G.Moved}
  {==}

def three.go_quiet(+gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work) ->
    {G.three.go(gone, a, p, b, q, c, r, speed, lim, quiets(parts), t, ln, w) == G.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w) : G.Moved}:
  match gone:
    case Some{+v}:
      %move2_quiet(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v) : {G.three.go(Some{v}, a, p, b, q, c, r, speed, lim, quiets(parts), t, ln, w) == _ : G.Moved}
      {==}
    case None{}:
      {==}

def move3_quiet(+a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work) ->
    {G.move3(a, p, b, q, c, r, speed, lim, quiets(parts), t, ln, w) == G.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w) : G.Moved}:
  %leave_quiet(p, parts, t, ln, a, w) : {G.move3(a, p, b, q, c, r, speed, lim, quiets(parts), t, ln, w) == G.three.go(_, a, p, b, q, c, r, speed, lim, parts, t, ln, w) : G.Moved}
  %three.go_quiet(G.leave(p, quiets(parts), t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w) : {G.move3(a, p, b, q, c, r, speed, lim, quiets(parts), t, ln, w) == _ : G.Moved}
  {==}

def roll_quiet(+load: G.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work) ->
    {G.roll(load, nap, speed, lim, quiets(parts), t, ln, w) == G.roll(load, nap, speed, lim, parts, t, ln, w) : G.Moved}:
  match load:
    case G.Empty{}:
      {==}
    case G.One{+a, +p}:
      %move1_quiet(a, M.lead(p, speed, lim), parts, t, ln, w) : {G.roll(G.One{a, p}, nap, speed, lim, quiets(parts), t, ln, w) == _ : G.Moved}
      {==}
    case G.Two{+a, +p, +b, +q}:
      %move2_quiet(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w) : {G.roll(G.Two{a, p, b, q}, nap, speed, lim, quiets(parts), t, ln, w) == _ : G.Moved}
      {==}
    case G.Three{+a, +p, +b, +q, +c, +r}:
      %move3_quiet(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w) : {G.roll(G.Three{a, p, b, q, c, r}, nap, speed, lim, quiets(parts), t, ln, w) == _ : G.Moved}
      {==}

def first_taken_quiet(+yes: Bool, +i: Nat, -f: Unit -> Maybe<&2, Nat>, -g: Unit -> Maybe<&2, Nat>,
  e: {f(Unit{}) == g(Unit{}) : Maybe<&2, Nat>}) -> {G.first_taken(yes, i, f) == G.first_taken(yes, i, g) : Maybe<&2, Nat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def wanted_one_quiet(+items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot) ->
    {G.wanted_one(items, quiets(parts), cells, f, to, dir) == G.wanted_one(items, parts, cells, f, to, dir) : Maybe<&2, Nat>}:
  match items:
    case Nil{}:
      {==}
    case Con{+i, +rest}:
      +c = List.get(&2, G.Cell, cells, to)
      +was = G.wanted_one(i <> rest, quiets(parts), cells, f, to, dir)
      %accepts_quiet(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), c, dir, f, i) :
        {was == G.first_taken(_, i, u => G.wanted_one(rest, parts, cells, f, to, dir)) : Maybe<&2, Nat>}
      %get_quiet(parts, to) : {was == G.first_taken(G.accepts(3n, quiets(parts), cells, Some{to}, _, c, dir, f, i), i,
        u => G.wanted_one(rest, parts, cells, f, to, dir)) : Maybe<&2, Nat>}
      first_taken_quiet(G.accepts(3n, quiets(parts), cells, Some{to}, List.get(&2, G.Part, quiets(parts), to), c, dir, f, i), i,
        u => G.wanted_one(rest, quiets(parts), cells, f, to, dir), u => G.wanted_one(rest, parts, cells, f, to, dir),
        wanted_one_quiet(rest, parts, cells, f, to, dir))

def wants_if_quiet(+ok: Bool, +items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot) ->
    {G.wants_if(ok, items, quiets(parts), cells, f, to, dir) == G.wants_if(ok, items, parts, cells, f, to, dir) : Maybe<&2, Nat>}:
  match ok:
    case True{}:
      %wanted_one_quiet(items, parts, cells, f, to, dir) : {G.wants_if(True{}, items, quiets(parts), cells, f, to, dir) == _ : Maybe<&2, Nat>}
      {==}
    case False{}:
      {==}

def wants_quiet(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +way: B.Way) ->
    {G.wants(quiets(parts), cells, f, o, way) == G.wants(parts, cells, f, o, way) : Maybe<&2, Nat>}:
  match o:
    case G.Offer{+items, +open, +skip}:
      match way:
        case B.Way{+to, +dir}:
          %wants_if_quiet(B.bit(open, dir) && Bool.not(B.skipped(skip, to)), items, parts, cells, f, to, dir) : {G.wants(quiets(parts), cells, f, G.Offer{items, open, skip}, B.Way{to, dir}) == _ : Maybe<&2, Nat>}
          {==}

def due_quiet(+now: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +way: B.Way) ->
    {G.due(now, quiets(parts), cells, f, o, way) == G.due(now, parts, cells, f, o, way) : Maybe<&2, Nat>}:
  match now:
    case True{}:
      %wants_quiet(parts, cells, f, o, way) : {G.due(True{}, quiets(parts), cells, f, o, way) == _ : Maybe<&2, Nat>}
      {==}
    case False{}:
      {==}

def found_quiet(+item: Maybe<&2, Nat>, +way: B.Way, +k: Nat, -f: Unit -> Maybe<&2, G.Found>, -g: Unit -> Maybe<&2, G.Found>,
  e: {f(Unit{}) == g(Unit{}) : Maybe<&2, G.Found>}) -> {G.found(item, way, k, f) == G.found(item, way, k, g) : Maybe<&2, G.Found>}:
  match item:
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          {==}
    case None{}:
      e

def seek_quiet(+ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer) ->
    {G.seek(ways, k, turn, late, quiets(parts), cells, f, o) == G.seek(ways, k, turn, late, parts, cells, f, o) : Maybe<&2, G.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +now = Bool.not(Bool.xor(Nat.is_le(turn, k), late))
      %due_quiet(now, parts, cells, f, o, way) :
        {G.seek(way <> rest, k, turn, late, quiets(parts), cells, f, o) == G.found(_, way, k, u => G.seek(rest, 1n+k, turn, late, parts, cells, f, o)) : Maybe<&2, G.Found>}
      found_quiet(G.due(now, quiets(parts), cells, f, o, way), way, k, u => G.seek(rest, 1n+k, turn, late, quiets(parts), cells, f, o),
        u => G.seek(rest, 1n+k, turn, late, parts, cells, f, o), seek_quiet(rest, 1n+k, turn, late, parts, cells, f, o))

def or_early_quiet(+got: Maybe<&2, G.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer) ->
    {G.or_early(got, ways, turn, quiets(parts), cells, f, o) == G.or_early(got, ways, turn, parts, cells, f, o) : Maybe<&2, G.Found>}:
  match got:
    case Some{+x}:
      {==}
    case None{}:
      %seek_quiet(ways, 0n, turn, False{}, parts, cells, f, o) : {G.or_early(None{}, ways, turn, quiets(parts), cells, f, o) == _ : Maybe<&2, G.Found>}
      {==}

def scan_quiet(+ways: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer) ->
    {G.scan(ways, turn, quiets(parts), cells, f, o) == G.scan(ways, turn, parts, cells, f, o) : Maybe<&2, G.Found>}:
  %seek_quiet(ways, 0n, turn, True{}, parts, cells, f, o) : {G.scan(ways, turn, quiets(parts), cells, f, o) == G.or_early(_, ways, turn, parts, cells, f, o) : Maybe<&2, G.Found>}
  %or_early_quiet(G.seek(ways, 0n, turn, True{}, quiets(parts), cells, f, o), ways, turn, parts, cells, f, o) : {G.scan(ways, turn, quiets(parts), cells, f, o) == _ : Maybe<&2, G.Found>}
  {==}

def emit_quiet(+got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +w: G.Work) ->
    {G.emit(got, quiets(parts), t, f, w) == G.emit(got, parts, t, f, w) : Maybe<&2, G.Sent>}:
  match got:
    case None{}:
      {==}
    case Some{G.Found{+k, +to, +dir, +item}}:
      %hand_quiet(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w) : {G.emit(Some{G.Found{k, to, dir, item}}, quiets(parts), t, f, w) == Some{G.Sent{1n+k, item, _}} : Maybe<&2, G.Sent>}
      %get_quiet(parts, to) : {G.emit(Some{G.Found{k, to, dir, item}}, quiets(parts), t, f, w) == Some{G.Sent{1n+k, item, G.hand(3n, quiets(parts), t, Some{to}, _, List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w)}} : Maybe<&2, G.Sent>}
      {==}

def unload_quiet(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: G.Offer, +w: G.Work) ->
    {G.unload(quiets(parts), t, me, near, turn, o, w) == G.unload(parts, t, me, near, turn, o, w) : Maybe<&2, G.Sent>}:
  %scan_quiet(near, turn, parts, G.cells_of(w), B.plain(me), o) : {G.unload(quiets(parts), t, me, near, turn, o, w) == G.emit(_, parts, t, B.plain(me), w) : Maybe<&2, G.Sent>}
  %emit_quiet(G.scan(near, turn, quiets(parts), G.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w) : {G.unload(quiets(parts), t, me, near, turn, o, w) == _ : Maybe<&2, G.Sent>}
  {==}

def offload_one_quiet(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: G.Moved) ->
    {G.offload_one(quiets(parts), t, me, near, r) == G.offload_one(parts, t, me, near, r) : G.Moved}:
  match r:
    case G.Moved{G.Craft{+k, +held, +progress, +turn}, +w}:
      %unload_quiet(parts, t, me, near, turn, G.only(G.makes_of(k), None{}), w) : {G.offload_one(quiets(parts), t, me, near, G.Moved{G.Craft{k, held, progress, turn}, w}) == G.crafted(_, k, held, progress, turn, w) : G.Moved}
      {==}
    case G.Moved{G.Belt{+load, +low, +nap}, +v}:
      {==}
    case G.Moved{G.Held{+item, +from, +gate, +age, +turns}, +v}:
      {==}
    case G.Moved{G.Lanes{+seen, +e, +n, +w, +s}, +v}:
      {==}
    case G.Moved{G.Stock{+held, +take, +turn, +buffer, +count, +had}, +v}:
      {==}
    case G.Moved{G.Flips{+e, +n, +w, +s}, +v}:
      {==}
    case G.Moved{G.Lift{+timer, +last, +partners}, +v}:
      {==}
    case G.Moved{G.Tray{+last, +count, +full, +cool, +warm, +turn}, +v}:
      {==}
    case G.Moved{G.Still{}, +v}:
      {==}

def offload_quiet(+n: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: G.Moved) ->
    {G.offload(n, quiets(parts), t, me, near, r) == G.offload(n, parts, t, me, near, r) : G.Moved}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      %offload_one_quiet(parts, t, me, near, r) : {G.offload(1n+m, quiets(parts), t, me, near, r) == G.offload(m, parts, t, me, near, _) : G.Moved}
      %offload_quiet(m, parts, t, me, near, G.offload_one(quiets(parts), t, me, near, r)) : {G.offload(1n+m, quiets(parts), t, me, near, r) == _ : G.Moved}
      {==}

def heat_quiet(+unfinished: Bool, +k: G.Maker, +held: +List<Nat>, +progress: U32, +full: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work) ->
    {G.heat(unfinished, k, held, progress, full, turn, quiets(parts), t, me, near, w) == G.heat(unfinished, k, held, progress, full, turn, parts, t, me, near, w) : G.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %offload_quiet(G.count_of(k), parts, t, me, near, G.Moved{G.Craft{k, G.paid(held, G.needs_of(k)), M.lower((progress - full : U32), G.whole_of(k)), turn}, w}) : {G.heat(False{}, k, held, progress, full, turn, quiets(parts), t, me, near, w) == _ : G.Moved}
      {==}

def cook_quiet(+ready: Bool, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work) ->
    {G.cook(ready, k, held, progress, turn, gain, full, quiets(parts), t, me, near, w) == G.cook(ready, k, held, progress, turn, gain, full, parts, t, me, near, w) : G.Moved}:
  match ready:
    case True{}:
      %heat_quiet(U32.is_lt(M.rounded((progress + gain : U32)), full), k, held, M.rounded((progress + gain : U32)), full, turn, parts, t, me, near, w) : {G.cook(True{}, k, held, progress, turn, gain, full, quiets(parts), t, me, near, w) == _ : G.Moved}
      {==}
    case False{}:
      {==}

def dump_if_quiet(+some: Bool, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work) ->
    {G.dump_if(some, k, held, progress, turn, quiets(parts), t, me, near, w) == G.dump_if(some, k, held, progress, turn, parts, t, me, near, w) : G.Moved}:
  match some:
    case True{}:
      %unload_quiet(parts, t, me, near, turn, G.only(G.makes_of(k), None{}), w) : {G.dump_if(True{}, k, held, progress, turn, quiets(parts), t, me, near, w) == G.dumped(_, k, held, progress, turn, w) : G.Moved}
      {==}
    case False{}:
      {==}

def dump_one_quiet(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: G.Moved) ->
    {G.dump_one(quiets(parts), t, me, near, r) == G.dump_one(parts, t, me, near, r) : G.Moved}:
  match r:
    case G.Moved{G.Craft{+k, +held, +progress, +turn}, +w}:
      %dump_if_quiet(G.needed(G.nth0(held, G.makes_of(k))), k, held, progress, turn, parts, t, me, near, w) : {G.dump_one(quiets(parts), t, me, near, G.Moved{G.Craft{k, held, progress, turn}, w}) == _ : G.Moved}
      {==}
    case G.Moved{G.Belt{+load, +low, +nap}, +v}:
      {==}
    case G.Moved{G.Held{+item, +from, +gate, +age, +turns}, +v}:
      {==}
    case G.Moved{G.Lanes{+seen, +e, +n, +w, +s}, +v}:
      {==}
    case G.Moved{G.Stock{+held, +take, +turn, +buffer, +count, +had}, +v}:
      {==}
    case G.Moved{G.Flips{+e, +n, +w, +s}, +v}:
      {==}
    case G.Moved{G.Lift{+timer, +last, +partners}, +v}:
      {==}
    case G.Moved{G.Tray{+last, +count, +full, +cool, +warm, +turn}, +v}:
      {==}
    case G.Moved{G.Still{}, +v}:
      {==}

def dump_all_quiet(+n: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: G.Moved) ->
    {G.dump_all(n, quiets(parts), t, me, near, r) == G.dump_all(n, parts, t, me, near, r) : G.Moved}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      %dump_one_quiet(parts, t, me, near, r) : {G.dump_all(1n+m, quiets(parts), t, me, near, r) == G.dump_all(m, parts, t, me, near, _) : G.Moved}
      %dump_all_quiet(m, parts, t, me, near, G.dump_one(quiets(parts), t, me, near, r)) : {G.dump_all(1n+m, quiets(parts), t, me, near, r) == _ : G.Moved}
      {==}

def dump_quiet(+fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: G.Moved) ->
    {G.dump(fire, quiets(parts), t, me, near, r) == G.dump(fire, parts, t, me, near, r) : G.Moved}:
  match fire:
    case False{}:
      {==}
    case True{}:
      %dump_all_quiet(G.moved_count(r), parts, t, me, near, r) : {G.dump(True{}, quiets(parts), t, me, near, r) == _ : G.Moved}
      {==}

def slow_quiet(+p: Maybe<&2, G.Part>) ->
    {G.slow(quietm(p)) == G.slow(p) : Bool}:
  match p:
    case Some{G.Hub{+near}}:
      {==}
    case Some{G.Gate{+kind, +item, +near}}:
      {==}
    case None{}:
      {==}
    case Some{G.Track{+speed33, +armored33, +rot33, +front33, +aligned33}}:
      {==}
    case Some{G.Oven{+powered34, +late34, +gain34, +full34, +near34}}:
      {==}
    case Some{G.Cross{+near35}}:
      {==}
    case Some{G.Span{+phase36, +powered36, +to36, +open36, +near36}}:
      {==}
    case Some{G.Lifter{+item37, +kinds37, +grain37, +unit37, +full37}}:
      {==}
    case Some{G.Stack{+dock38, +front38, +near38}}:
      {==}
    case Some{G.Sink{+goal39}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

def hub_send_quiet(+go: Bool, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +k: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    {G.hub_send(go, quiets(parts), t, me, item, from, gate, age, turns, k, to, dir, w) == G.hub_send(go, parts, t, me, item, from, gate, age, turns, k, to, dir, w) : G.Moved}:
  match go:
    case True{}:
      %hand_quiet(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(me), item, w) : {G.hub_send(True{}, quiets(parts), t, me, item, from, gate, age, turns, k, to, dir, w) == G.Moved{G.emptied(item, 1n+k, turns), _} : G.Moved}
      %get_quiet(parts, to) : {G.hub_send(True{}, quiets(parts), t, me, item, from, gate, age, turns, k, to, dir, w) == G.Moved{G.emptied(item, 1n+k, turns), G.hand(3n, quiets(parts), t, Some{to}, _, List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(me), item, w)} : G.Moved}
      {==}
    case False{}:
      {==}

def hub_go_quiet(+got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +w: G.Work) ->
    {G.hub_go(got, quiets(parts), t, me, item, from, gate, age, turns, w) == G.hub_go(got, parts, t, me, item, from, gate, age, turns, w) : G.Moved}:
  match got:
    case None{}:
      {==}
    case Some{G.Found{+k, +to, +dir, +it}}:
      %slow_quiet(List.get(&2, G.Part, parts, to)) : {G.hub_go(Some{G.Found{k, to, dir, it}}, quiets(parts), t, me, item, from, gate, age, turns, w) == G.hub_send(Nat.is_le(8n, age) || Bool.not(_), parts, t, me, item, from, gate, age, turns, k, to, dir, w) : G.Moved}
      %get_quiet(parts, to) : {G.hub_go(Some{G.Found{k, to, dir, it}}, quiets(parts), t, me, item, from, gate, age, turns, w) == G.hub_send(Nat.is_le(8n, age) || Bool.not(G.slow(_)), parts, t, me, item, from, gate, age, turns, k, to, dir, w) : G.Moved}
      %hub_send_quiet(Nat.is_le(8n, age) || Bool.not(G.slow(List.get(&2, G.Part, quiets(parts), to))), parts, t, me, item, from, gate, age, turns, k, to, dir, w) : {G.hub_go(Some{G.Found{k, to, dir, it}}, quiets(parts), t, me, item, from, gate, age, turns, w) == _ : G.Moved}
      {==}

def hub_quiet(+held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work) ->
    {G.hub(held, from, gate, age, turns, quiets(parts), t, me, near, w) == G.hub(held, from, gate, age, turns, parts, t, me, near, w) : G.Moved}:
  match held:
    case None{}:
      {==}
    case Some{+i}:
      %scan_quiet(near, G.nth0(turns, i), parts, G.cells_of(w), B.plain(me), G.only(i, B.skip_if(gate, from))) : {G.hub(Some{i}, from, gate, age, turns, quiets(parts), t, me, near, w) == G.hub_go(_, parts, t, me, i, from, gate, Nat.min(8n, 1n+age), turns, w) : G.Moved}
      %hub_go_quiet(G.scan(near, G.nth0(turns, i), quiets(parts), G.cells_of(w), B.plain(me), G.only(i, B.skip_if(gate, from))), parts, t, me, i, from, gate, Nat.min(8n, 1n+age), turns, w) : {G.hub(Some{i}, from, gate, age, turns, quiets(parts), t, me, near, w) == _ : G.Moved}
      {==}

def ripe_give_quiet(+ripe: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) ->
    {G.ripe_give(ripe, quiets(parts), t, to, dir, f, item, w) == G.ripe_give(ripe, parts, t, to, dir, f, item, w) : Maybe<&2, G.Work>}:
  match ripe:
    case True{}:
      %give_quiet(parts, t, to, dir, f, item, w) : {G.ripe_give(True{}, quiets(parts), t, to, dir, f, item, w) == _ : Maybe<&2, G.Work>}
      {==}
    case False{}:
      {==}

def lane_quiet(+q: +List<G.Parcel>, +wait: Nat, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: G.Work) ->
    {G.lane(q, wait, quiets(parts), t, to, dir, f, w) == G.lane(q, wait, parts, t, to, dir, f, w) : G.Passed}:
  match q:
    case Nil{}:
      {==}
    case Con{G.Parcel{+item, +age}, +rest}:
      %ripe_give_quiet(Nat.is_le(wait, age), parts, t, to, dir, f, item, w) : {G.lane(Con{G.Parcel{item, age}, rest}, wait, quiets(parts), t, to, dir, f, w) == G.lane_go(_, item, age, rest, w) : G.Passed}
      {==}

def cross_w_quiet(+pw: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: B.Four) ->
    {G.cross_w(pw, e, n, s, quiets(parts), t, me, near) == G.cross_w(pw, e, n, s, parts, t, me, near) : G.Moved}:
  match pw:
    case G.Passed{+w, +v}:
      %lane_quiet(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v) : {G.cross_w(G.Passed{w, v}, e, n, s, quiets(parts), t, me, near) == G.cross_s(_, e, n, w, t) : G.Moved}
      {==}

def cross_n_quiet(+pn: G.Passed, +e: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: B.Four) ->
    {G.cross_n(pn, e, w, s, quiets(parts), t, me, near) == G.cross_n(pn, e, w, s, parts, t, me, near) : G.Moved}:
  match pn:
    case G.Passed{+n, +v}:
      %lane_quiet(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v) : {G.cross_n(G.Passed{n, v}, e, w, s, quiets(parts), t, me, near) == G.cross_w(_, e, n, s, parts, t, me, near) : G.Moved}
      %cross_w_quiet(G.lane(w, 26n, quiets(parts), t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v), e, n, s, parts, t, me, near) : {G.cross_n(G.Passed{n, v}, e, w, s, quiets(parts), t, me, near) == _ : G.Moved}
      {==}

def cross_e_quiet(+pe: G.Passed, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: B.Four) ->
    {G.cross_e(pe, n, w, s, quiets(parts), t, me, near) == G.cross_e(pe, n, w, s, parts, t, me, near) : G.Moved}:
  match pe:
    case G.Passed{+e, +v}:
      %lane_quiet(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v) : {G.cross_e(G.Passed{e, v}, n, w, s, quiets(parts), t, me, near) == G.cross_n(_, e, w, s, parts, t, me, near) : G.Moved}
      %cross_n_quiet(G.lane(n, 26n, quiets(parts), t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v), e, w, s, parts, t, me, near) : {G.cross_e(G.Passed{e, v}, n, w, s, quiets(parts), t, me, near) == _ : G.Moved}
      {==}

def cross_quiet(+e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +v: G.Work) ->
    {G.cross(e, n, w, s, quiets(parts), t, me, near, v) == G.cross(e, n, w, s, parts, t, me, near, v) : G.Moved}:
  %lane_quiet(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v) : {G.cross(e, n, w, s, quiets(parts), t, me, near, v) == G.cross_e(_, n, w, s, parts, t, me, near) : G.Moved}
  %cross_e_quiet(G.lane(e, 26n, quiets(parts), t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near) : {G.cross(e, n, w, s, quiets(parts), t, me, near, v) == _ : G.Moved}
  {==}

def bridge_out_quiet(+beat: Bool, +q: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    {G.bridge_out(beat, q, quiets(parts), t, me, to, dir, w) == G.bridge_out(beat, q, parts, t, me, to, dir, w) : G.Passed}:
  match beat:
    case True{}:
      %lane_quiet(q, 74n, parts, t, Some{to}, dir, B.linked(me), w) : {G.bridge_out(True{}, q, quiets(parts), t, me, to, dir, w) == _ : G.Passed}
      {==}
    case False{}:
      {==}

def bridge_quiet(+tk: G.Taken, +buffer: +List<G.Parcel>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    {G.bridge(tk, buffer, turn, quiets(parts), t, me, to, dir, w) == G.bridge(tk, buffer, turn, parts, t, me, to, dir, w) : G.Moved}:
  match tk:
    case G.Taken{+item, +held, +take}:
      %bridge_out_quiet(B.beat_of(t), G.pushed(item, buffer), parts, t, me, to, dir, w) : {G.bridge(G.Taken{item, held, take}, buffer, turn, quiets(parts), t, me, to, dir, w) == G.bridge_done(_, held, take, turn) : G.Moved}
      {==}

def phase_sent_quiet(+tk: G.Taken, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    {G.phase_sent(tk, count, turn, quiets(parts), t, me, to, dir, w) == G.phase_sent(tk, count, turn, parts, t, me, to, dir, w) : G.Moved}:
  match tk:
    case G.Taken{+item, +held, +take}:
      match item:
        case None{}:
          {==}
        case Some{+i}:
          %give_quiet(parts, t, Some{to}, dir, B.linked(me), i, w) : {G.phase_sent(G.Taken{item, held, take}, count, turn, quiets(parts), t, me, to, dir, w) == G.phase_back(_, i, held, take, turn, count, w) : G.Moved}
          {==}

def phase_go_quiet(+now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    {G.phase_go(now, count, take, held, turn, quiets(parts), t, me, to, dir, w) == G.phase_go(now, count, take, held, turn, parts, t, me, to, dir, w) : G.Moved}:
  match now:
    case False{}:
      {==}
    case True{}:
      %phase_sent_quiet(G.take_next(take, held), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w) : {G.phase_go(True{}, count, take, held, turn, quiets(parts), t, me, to, dir, w) == _ : G.Moved}
      {==}

def hand_out_quiet(+held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work) ->
    {G.hand_out(held, take, turn, buffer, count, quiets(parts), t, me, open, near, w) == G.hand_out(held, take, turn, buffer, count, parts, t, me, open, near, w) : G.Moved}:
  %scan_quiet(near, turn, parts, G.cells_of(w), B.plain(me), G.Offer{G.held_items(held, 0n), open, None{}}) : {G.hand_out(held, take, turn, buffer, count, quiets(parts), t, me, open, near, w) == G.out_go(G.emit(_, parts, t, B.plain(me), w), held, take, turn, buffer, count, w) : G.Moved}
  %emit_quiet(G.scan(near, turn, quiets(parts), G.cells_of(w), B.plain(me), G.Offer{G.held_items(held, 0n), open, None{}}), parts, t, B.plain(me), w) : {G.hand_out(held, take, turn, buffer, count, quiets(parts), t, me, open, near, w) == G.out_go(_, held, take, turn, buffer, count, w) : G.Moved}
  {==}

def span_quiet(+to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>,
  +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +w: G.Work) ->
    {G.span(to, phase, counts(phase, to) && powered, open, near, held, take, turn, buffer, count, had, quiets(parts), t, me, w) ==
      G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, me, w) : G.Moved}:
  match to:
    case None{}:
      hand_out_quiet(held, take, turn, buffer, count, parts, t, me, open, near, w)
    case Some{B.Way{+k, +d}}:
      match phase:
        case False{}:
          bridge_quiet(G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, parts, t, me, k, d, w)
        case True{}:
          phase_go_quiet(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))),
            Nat.add(count, M.ones(B.warm_of(t) && (powered && had))), take, held, turn, parts, t, me, k, d, w)

def gives_at_quiet(+p: Maybe<&2, G.Part>, +c: Maybe<&2, G.Cell>, +item: Nat) ->
    {G.gives_at(quietm(p), c, item) == G.gives_at(p, c, item) : Bool}:
  match p:
    case Some{G.Stack{+dock, +front, +near}}:
      match c:
        case Some{G.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          {==}
        case None{}:
          {==}
        case Some{G.Belt{+load41, +low41, +nap41}}:
          {==}
        case Some{G.Craft{+maker42, +held42, +progress42, +turn42}}:
          {==}
        case Some{G.Held{+item43, +from43, +gate43, +age43, +turns43}}:
          {==}
        case Some{G.Lanes{+seen44, +e44, +n44, +w44, +s44}}:
          {==}
        case Some{G.Stock{+held45, +take45, +turn45, +buffer45, +count45, +had45}}:
          {==}
        case Some{G.Flips{+e46, +n46, +w46, +s46}}:
          {==}
        case Some{G.Lift{+timer47, +last47, +partners47}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case None{}:
      {==}
    case Some{G.Track{+speed49, +armored49, +rot49, +front49, +aligned49}}:
      {==}
    case Some{G.Oven{+powered50, +late50, +gain50, +full50, +near50}}:
      {==}
    case Some{G.Hub{+near51}}:
      {==}
    case Some{G.Cross{+near52}}:
      {==}
    case Some{G.Span{+phase53, +powered53, +to53, +open53, +near53}}:
      {==}
    case Some{G.Gate{+kind54, +item54, +near54}}:
      {==}
    case Some{G.Lifter{+item55, +kinds55, +grain55, +unit55, +full55}}:
      {==}
    case Some{G.Sink{+goal56}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

def stats_quiet(+ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +g: G.Grain) ->
    {G.stats(ps, quiets(parts), cells, me, item, g) == G.stats(ps, parts, cells, me, item, g) : +List<B.Stat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +rest}:
      %gives_at_quiet(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), item) : {G.stats(Con{B.Partner{to, dir, used}, rest}, quiets(parts), cells, me, item, g) == B.Stat{to, dir, used, G.load_of(g, List.get(&2, G.Cell, cells, to), item), _, G.accepts(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), dir, B.plain(me), item)} <> G.stats(rest, parts, cells, me, item, g) : +List<B.Stat>}
      %get_quiet(parts, to) : {G.stats(Con{B.Partner{to, dir, used}, rest}, quiets(parts), cells, me, item, g) == B.Stat{to, dir, used, G.load_of(g, List.get(&2, G.Cell, cells, to), item), G.gives_at(_, List.get(&2, G.Cell, cells, to), item), G.accepts(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), dir, B.plain(me), item)} <> G.stats(rest, parts, cells, me, item, g) : +List<B.Stat>}
      %accepts_quiet(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), dir, B.plain(me), item) : {G.stats(Con{B.Partner{to, dir, used}, rest}, quiets(parts), cells, me, item, g) == B.Stat{to, dir, used, G.load_of(g, List.get(&2, G.Cell, cells, to), item), G.gives_at(List.get(&2, G.Part, quiets(parts), to), List.get(&2, G.Cell, cells, to), item), _} <> G.stats(rest, parts, cells, me, item, g) : +List<B.Stat>}
      %get_quiet(parts, to) : {G.stats(Con{B.Partner{to, dir, used}, rest}, quiets(parts), cells, me, item, g) == B.Stat{to, dir, used, G.load_of(g, List.get(&2, G.Cell, cells, to), item), G.gives_at(List.get(&2, G.Part, quiets(parts), to), List.get(&2, G.Cell, cells, to), item), G.accepts(3n, quiets(parts), cells, Some{to}, _, List.get(&2, G.Cell, cells, to), dir, B.plain(me), item)} <> G.stats(rest, parts, cells, me, item, g) : +List<B.Stat>}
      %stats_quiet(rest, parts, cells, me, item, g) : {G.stats(Con{B.Partner{to, dir, used}, rest}, quiets(parts), cells, me, item, g) == B.Stat{to, dir, used, G.load_of(g, List.get(&2, G.Cell, cells, to), item), G.gives_at(List.get(&2, G.Part, quiets(parts), to), List.get(&2, G.Cell, cells, to), item), G.accepts(3n, quiets(parts), cells, Some{to}, List.get(&2, G.Part, quiets(parts), to), List.get(&2, G.Cell, cells, to), dir, B.plain(me), item)} <> _ : +List<B.Stat>}
      {==}

def try_quiet(+ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +g: G.Grain) ->
    {G.try(ps, quiets(parts), cells, me, item, g) == G.try(ps, parts, cells, me, item, g) : Maybe<&2, G.Chosen>}:
  %stats_quiet(ps, parts, cells, me, item, g) : {G.try(ps, quiets(parts), cells, me, item, g) == G.chosen(B.distinct(_, False{}, False{}), item, G.stats(ps, parts, cells, me, item, g)) : Maybe<&2, G.Chosen>}
  %stats_quiet(ps, parts, cells, me, item, g) : {G.try(ps, quiets(parts), cells, me, item, g) == G.chosen(B.distinct(G.stats(ps, quiets(parts), cells, me, item, g), False{}, False{}), item, _) : Maybe<&2, G.Chosen>}
  {==}

def or_try_quiet(+a: Maybe<&2, G.Chosen>, -f: Unit -> Maybe<&2, G.Chosen>, -g: Unit -> Maybe<&2, G.Chosen>,
  e: {f(Unit{}) == g(Unit{}) : Maybe<&2, G.Chosen>}) -> {G.or_try(a, f) == G.or_try(a, g) : Maybe<&2, G.Chosen>}:
  match a:
    case Some{c}:
      {==}
    case None{}:
      e

def seek_item_quiet(+n: Nat, +i: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +g: G.Grain) ->
    {G.seek_item(n, i, kinds, ps, quiets(parts), cells, me, g) == G.seek_item(n, i, kinds, ps, parts, cells, me, g) : Maybe<&2, G.Chosen>}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      +j = G.wrapped(i, kinds)
      %try_quiet(ps, parts, cells, me, i, g) : {G.seek_item(1n+m, i, kinds, ps, quiets(parts), cells, me, g) ==
        G.or_try(_, u => G.seek_item(m, j, kinds, ps, parts, cells, me, g)) : Maybe<&2, G.Chosen>}
      or_try_quiet(G.try(ps, quiets(parts), cells, me, i, g), u => G.seek_item(m, j, kinds, ps, quiets(parts), cells, me, g),
        u => G.seek_item(m, j, kinds, ps, parts, cells, me, g), seek_item_quiet(m, j, kinds, ps, parts, cells, me, g))

def choose_quiet(+set: Maybe<&2, Nat>, +last: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +g: G.Grain) ->
    {G.choose(set, last, kinds, ps, quiets(parts), cells, me, g) == G.choose(set, last, kinds, ps, parts, cells, me, g) : Maybe<&2, G.Chosen>}:
  match set:
    case Some{+item}:
      %try_quiet(ps, parts, cells, me, item, g) : {G.choose(Some{item}, last, kinds, ps, quiets(parts), cells, me, g) == _ : Maybe<&2, G.Chosen>}
      {==}
    case None{}:
      %seek_item_quiet(kinds, G.wrapped(last, kinds), kinds, ps, parts, cells, me, g) : {G.choose(None{}, last, kinds, ps, quiets(parts), cells, me, g) == _ : Maybe<&2, G.Chosen>}
      {==}

def moving_quiet(+yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +w: G.Work) ->
    {G.moving(yes, to, dir, from, item, sorted, now, full, quiets(parts), t, me, w) == G.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w) : G.Moved}:
  match yes:
    case True{}:
      %give_quiet(parts, t, Some{to}, dir, B.plain(me), item, w) : {G.moving(True{}, to, dir, from, item, sorted, now, full, quiets(parts), t, me, w) == G.lifted(_, from, to, item, sorted, now, full, w) : G.Moved}
      {==}
    case False{}:
      {==}

def move_quiet(+to: Maybe<&2, B.Stat>, +from: Maybe<&2, B.Stat>, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +w: G.Work) ->
    {G.move(to, from, item, sorted, now, full, quiets(parts), t, me, w) == G.move(to, from, item, sorted, now, full, parts, t, me, w) : G.Moved}:
  match to from:
    case Some{B.Stat{+tk, +td, +tu, +tl, +tg, +tt}} Some{B.Stat{+fk, +fd, +fu, +fl, +fg, +ft}}:
      %moving_quiet(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, now, full, parts, t, me, w) : {G.move(Some{B.Stat{tk, td, tu, tl, tg, tt}}, Some{B.Stat{fk, fd, fu, fl, fg, ft}}, item, sorted, now, full, quiets(parts), t, me, w) == _ : G.Moved}
      {==}
    case None{} +y:
      {==}
    case Some{B.Stat{+tk, +td, +tu, +tl, +tg, +tt}} None{}:
      {==}

def sorted_move_quiet(+item: Nat, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +w: G.Work) ->
    {G.sorted_move(item, sorted, now, full, quiets(parts), t, me, w) == G.sorted_move(item, sorted, now, full, parts, t, me, w) : G.Moved}:
  %move_quiet(B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, parts, t, me, w) : {G.sorted_move(item, sorted, now, full, quiets(parts), t, me, w) == _ : G.Moved}
  {==}

def act_quiet(+c: Maybe<&2, G.Chosen>, +g: G.Grain, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +w: G.Work) ->
    {G.act(c, g, now, full, last, ps, quiets(parts), t, me, w) == G.act(c, g, now, full, last, ps, parts, t, me, w) : G.Moved}:
  match c:
    case None{}:
      {==}
    case Some{G.Chosen{+item, +ss}}:
      %sorted_move_quiet(item, G.sort(G.full_of(g), B.bump(ss), Nil{}), now, full, parts, t, me, w) : {G.act(Some{G.Chosen{item, ss}}, g, now, full, last, ps, quiets(parts), t, me, w) == _ : G.Moved}
      {==}

def lifting_quiet(+few: Bool, +wait: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +g: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +w: G.Work) ->
    {G.lifting(few, wait, set, kinds, g, timer, now, full, last, ps, quiets(parts), t, me, w) == G.lifting(few, wait, set, kinds, g, timer, now, full, last, ps, parts, t, me, w) : G.Moved}:
  match few wait:
    case True{} _:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      %choose_quiet(set, last, kinds, ps, parts, G.cells_of(w), me, g) : {G.lifting(False{}, False{}, set, kinds, g, timer, now, full, last, ps, quiets(parts), t, me, w) == G.act(_, g, now, full, last, ps, parts, t, me, w) : G.Moved}
      %act_quiet(G.choose(set, last, kinds, ps, quiets(parts), G.cells_of(w), me, g), g, now, full, last, ps, parts, t, me, w) : {G.lifting(False{}, False{}, set, kinds, g, timer, now, full, last, ps, quiets(parts), t, me, w) == _ : G.Moved}
      {==}

def lifter_quiet(+set: Maybe<&2, Nat>, +kinds: Nat, +g: G.Grain, +unit: U32, +full: U32, +timer: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +w: G.Work) ->
    {G.lifter(set, kinds, g, unit, full, timer, last, ps, quiets(parts), t, me, w) == G.lifter(set, kinds, g, unit, full, timer, last, ps, parts, t, me, w) : G.Moved}:
  %lifting_quiet(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((timer + unit : U32), full), set, kinds, g, timer, (timer + unit : U32), full, last, ps, parts, t, me, w) : {G.lifter(set, kinds, g, unit, full, timer, last, ps, quiets(parts), t, me, w) == _ : G.Moved}
  {==}

def done_quiet(+done: Bool, +k: Nat, +v: G.Work, -f: Nat -> G.Work -> G.Moved, -g: Nat -> G.Work -> G.Moved,
  e: {f(k, v) == g(k, v) : G.Moved}) -> {G.tray_done(done, k, v, f) == G.tray_done(done, k, v, g) : G.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      e

def poured_quiet(+out: Maybe<&2, G.Sent>, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +w: G.Work, -f: Nat -> G.Work -> G.Moved,
  -g: Nat -> G.Work -> G.Moved, e: @k:Nat -> @v:G.Work -> {f(k, v) == g(k, v) : G.Moved}) ->
    {G.poured(out, last, count, turn, w, f) == G.poured(out, last, count, turn, w, g) : G.Moved}:
  match out:
    case None{}:
      {==}
    case Some{G.Sent{+k, item, +v}}:
      done_quiet(Nat.is_eq(count, 1n), k, v, f, g, e(k, v))

def pour_out_quiet(+fuel: Nat, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work) ->
    {G.pour_out(fuel, last, count, turn, quiets(parts), t, i, near, w) == G.pour_out(fuel, last, count, turn, parts, t, i, near, w) : G.Moved}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      %unload_quiet(parts, t, i, near, turn, G.tray_offer(last), w) : {G.pour_out(1n+p, last, count, turn, quiets(parts), t, i, near, w) ==
        G.poured(_, last, count, turn, w, k => v => G.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)) : G.Moved}
      poured_quiet(G.unload(quiets(parts), t, i, near, turn, G.tray_offer(last), w), last, count, turn, w,
        k => v => G.pour_out(p, last, Nat.sub(count, 1n), k, quiets(parts), t, i, near, v),
        k => v => G.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v),
        +k => +v => pour_out_quiet(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))

def pass_to_quiet(+front: Maybe<&2, Nat>, +part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +w: G.Work) ->
    {G.pass_to(front, quietm(part), cell, last, count, warm, turn, w) == G.pass_to(front, part, cell, last, count, warm, turn, w) : G.Moved}:
  match front:
    case None{}:
      {==}
    case Some{+k}:
      match part:
        case Some{G.Stack{+d2, +f2, +n2}}:
          match cell:
            case Some{G.Tray{+l2, +c2, +full2, +cool2, +warm2, +t2}}:
              match full2:
                case True{}:
                  {==}
                case False{}:
                  {==}
            case None{}:
              {==}
            case Some{G.Belt{+load58, +low58, +nap58}}:
              {==}
            case Some{G.Craft{+maker59, +held59, +progress59, +turn59}}:
              {==}
            case Some{G.Held{+item60, +from60, +gate60, +age60, +turns60}}:
              {==}
            case Some{G.Lanes{+seen61, +e61, +n61, +w61, +s61}}:
              {==}
            case Some{G.Stock{+held62, +take62, +turn62, +buffer62, +count62, +had62}}:
              {==}
            case Some{G.Flips{+e63, +n63, +w63, +s63}}:
              {==}
            case Some{G.Lift{+timer64, +last64, +partners64}}:
              {==}
            case Some{G.Still{}}:
              {==}
        case None{}:
          {==}
        case Some{G.Track{+speed66, +armored66, +rot66, +front66, +aligned66}}:
          {==}
        case Some{G.Oven{+powered67, +late67, +gain67, +full67, +near67}}:
          {==}
        case Some{G.Hub{+near68}}:
          {==}
        case Some{G.Cross{+near69}}:
          {==}
        case Some{G.Span{+phase70, +powered70, +to70, +open70, +near70}}:
          {==}
        case Some{G.Gate{+kind71, +item71, +near71}}:
          {==}
        case Some{G.Lifter{+item72, +kinds72, +grain72, +unit72, +full72}}:
          {==}
        case Some{G.Sink{+goal73}}:
          {==}
        case Some{G.Fixed{}}:
          {==}

def pass_on_quiet(+go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +w: G.Work) ->
    {G.pass_on(go, front, last, count, warm, turn, quiets(parts), w) == G.pass_on(go, front, last, count, warm, turn, parts, w) : G.Moved}:
  match go:
    case False{}:
      {==}
    case True{}:
      %pass_to_quiet(front, G.part_at(parts, front), G.cell_at(G.cells_of(w), front), last, count, warm, turn, w) : {G.pass_on(True{}, front, last, count, warm, turn, quiets(parts), w) == _ : G.Moved}
      %part_at_quiet(parts, front) : {G.pass_on(True{}, front, last, count, warm, turn, quiets(parts), w) == G.pass_to(front, _, G.cell_at(G.cells_of(w), front), last, count, warm, turn, w) : G.Moved}
      {==}

def hauling_quiet(+go: Bool, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work) ->
    {G.hauling(go, dock, front, near, last, count, full, cool, warm, turn, quiets(parts), t, i, w) == G.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w) : G.Moved}:
  match go:
    case False{}:
      {==}
    case True{}:
      match dock:
        case B.Unloads{}:
          %pour_out_quiet(count, last, count, turn, parts, t, i, near, w) : {G.hauling(True{}, B.Unloads{}, front, near, last, count, full, cool, warm, turn, quiets(parts), t, i, w) == _ : G.Moved}
          {==}
        case B.Loads{}:
          %pass_on_quiet(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w) : {G.hauling(True{}, B.Loads{}, front, near, last, count, full, cool, warm, turn, quiets(parts), t, i, w) == _ : G.Moved}
          {==}
        case B.Hauls{}:
          %pass_on_quiet(True{}, front, last, count, warm, turn, parts, w) : {G.hauling(True{}, B.Hauls{}, front, near, last, count, full, cool, warm, turn, quiets(parts), t, i, w) == _ : G.Moved}
          {==}

def haul_quiet(+dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work) ->
    {G.haul(dock, front, near, last, count, full, cool, warm, turn, quiets(parts), t, i, w) == G.haul(dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w) : G.Moved}:
  %hauling_quiet(full && Nat.is_eq(cool, 0n), dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w) : {G.haul(dock, front, near, last, count, full, cool, warm, turn, quiets(parts), t, i, w) == _ : G.Moved}
  {==}

def update_quiet(+part: Maybe<&2, G.Part>, +c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work) ->
    {G.update(quietm(part), c, quiets(parts), t, i, w) == G.update(part, c, parts, t, i, w) : G.Moved}:
  match part:
    case Some{G.Track{+speed, +armored, +rot, +front, +aligned}}:
      match c:
        case G.Belt{+load, +low, +nap}:
          %roll_quiet(load, nap, speed, G.limit(aligned, front, G.cells_of(w)), parts, t, B.Lane{i, front, rot}, w) : {G.update(quietm(Some{G.Track{speed, armored, rot, front, aligned}}), G.Belt{load, low, nap}, quiets(parts), t, i, w) == _ : G.Moved}
          {==}
        case G.Craft{+maker75, +held75, +progress75, +turn75}:
          {==}
        case G.Held{+item76, +from76, +gate76, +age76, +turns76}:
          {==}
        case G.Lanes{+seen77, +e77, +n77, +w77, +s77}:
          {==}
        case G.Stock{+held78, +take78, +turn78, +buffer78, +count78, +had78}:
          {==}
        case G.Flips{+e79, +n79, +w79, +s79}:
          {==}
        case G.Lift{+timer80, +last80, +partners80}:
          {==}
        case G.Tray{+last81, +count81, +full81, +cool81, +warm81, +turn81}:
          {==}
        case G.Still{}:
          {==}
    case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
      match c:
        case G.Craft{+k, +held, +progress, +turn}:
          %cook_quiet((powered && ((Bool.not(late) || B.warm_of(t)) && G.has_room(k, G.nth0(held, G.makes_of(k))))) && G.affords(held, G.needs_of(k)), k, held, progress, turn, gain, full, parts, t, i, near, w) : {G.update(quietm(Some{G.Oven{powered, late, gain, full, near}}), G.Craft{k, held, progress, turn}, quiets(parts), t, i, w) == G.dump(B.fire_of(t), parts, t, i, near, _) : G.Moved}
          %dump_quiet(B.fire_of(t), parts, t, i, near, G.cook((powered && ((Bool.not(late) || B.warm_of(t)) && G.has_room(k, G.nth0(held, G.makes_of(k))))) && G.affords(held, G.needs_of(k)), k, held, progress, turn, gain, full, quiets(parts), t, i, near, w)) : {G.update(quietm(Some{G.Oven{powered, late, gain, full, near}}), G.Craft{k, held, progress, turn}, quiets(parts), t, i, w) == _ : G.Moved}
          {==}
        case G.Belt{+load83, +low83, +nap83}:
          {==}
        case G.Held{+item84, +from84, +gate84, +age84, +turns84}:
          {==}
        case G.Lanes{+seen85, +e85, +n85, +w85, +s85}:
          {==}
        case G.Stock{+held86, +take86, +turn86, +buffer86, +count86, +had86}:
          {==}
        case G.Flips{+e87, +n87, +w87, +s87}:
          {==}
        case G.Lift{+timer88, +last88, +partners88}:
          {==}
        case G.Tray{+last89, +count89, +full89, +cool89, +warm89, +turn89}:
          {==}
        case G.Still{}:
          {==}
    case Some{G.Hub{+near}}:
      match c:
        case G.Held{+held, +from, +gate, +age, +turns}:
          %hub_quiet(held, from, gate, age, turns, parts, t, i, near, w) : {G.update(quietm(Some{G.Hub{near}}), G.Held{held, from, gate, age, turns}, quiets(parts), t, i, w) == _ : G.Moved}
          {==}
        case G.Belt{+load91, +low91, +nap91}:
          {==}
        case G.Craft{+maker92, +held92, +progress92, +turn92}:
          {==}
        case G.Lanes{+seen93, +e93, +n93, +w93, +s93}:
          {==}
        case G.Stock{+held94, +take94, +turn94, +buffer94, +count94, +had94}:
          {==}
        case G.Flips{+e95, +n95, +w95, +s95}:
          {==}
        case G.Lift{+timer96, +last96, +partners96}:
          {==}
        case G.Tray{+last97, +count97, +full97, +cool97, +warm97, +turn97}:
          {==}
        case G.Still{}:
          {==}
    case Some{G.Cross{+near}}:
      match c:
        case G.Lanes{+seen, +e, +n, +w2, +s}:
          %cross_quiet(e, n, w2, s, parts, t, i, near, w) : {G.update(quietm(Some{G.Cross{near}}), G.Lanes{seen, e, n, w2, s}, quiets(parts), t, i, w) == _ : G.Moved}
          {==}
        case G.Belt{+load99, +low99, +nap99}:
          {==}
        case G.Craft{+maker100, +held100, +progress100, +turn100}:
          {==}
        case G.Held{+item101, +from101, +gate101, +age101, +turns101}:
          {==}
        case G.Stock{+held102, +take102, +turn102, +buffer102, +count102, +had102}:
          {==}
        case G.Flips{+e103, +n103, +w103, +s103}:
          {==}
        case G.Lift{+timer104, +last104, +partners104}:
          {==}
        case G.Tray{+last105, +count105, +full105, +cool105, +warm105, +turn105}:
          {==}
        case G.Still{}:
          {==}
    case Some{G.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case G.Stock{+held, +take, +turn, +buffer, +count, +had}:
          %span_quiet(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w) : {G.update(quietm(Some{G.Span{phase, powered, to, open, near}}), G.Stock{held, take, turn, buffer, count, had}, quiets(parts), t, i, w) == _ : G.Moved}
          {==}
        case G.Belt{+load107, +low107, +nap107}:
          {==}
        case G.Craft{+maker108, +held108, +progress108, +turn108}:
          {==}
        case G.Held{+item109, +from109, +gate109, +age109, +turns109}:
          {==}
        case G.Lanes{+seen110, +e110, +n110, +w110, +s110}:
          {==}
        case G.Flips{+e111, +n111, +w111, +s111}:
          {==}
        case G.Lift{+timer112, +last112, +partners112}:
          {==}
        case G.Tray{+last113, +count113, +full113, +cool113, +warm113, +turn113}:
          {==}
        case G.Still{}:
          {==}
    case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
      match c:
        case G.Lift{+timer, +last, +ps}:
          %lifter_quiet(set, kinds, grain, unit, full, timer, last, ps, parts, t, i, w) : {G.update(quietm(Some{G.Lifter{set, kinds, grain, unit, full}}), G.Lift{timer, last, ps}, quiets(parts), t, i, w) == _ : G.Moved}
          {==}
        case G.Belt{+load115, +low115, +nap115}:
          {==}
        case G.Craft{+maker116, +held116, +progress116, +turn116}:
          {==}
        case G.Held{+item117, +from117, +gate117, +age117, +turns117}:
          {==}
        case G.Lanes{+seen118, +e118, +n118, +w118, +s118}:
          {==}
        case G.Stock{+held119, +take119, +turn119, +buffer119, +count119, +had119}:
          {==}
        case G.Flips{+e120, +n120, +w120, +s120}:
          {==}
        case G.Tray{+last121, +count121, +full121, +cool121, +warm121, +turn121}:
          {==}
        case G.Still{}:
          {==}
    case Some{G.Stack{+dock, +front, +near}}:
      match c:
        case G.Tray{+last, +count, +full, +cool, +warm, +turn}:
          %haul_quiet(dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, parts, t, i, w) : {G.update(quietm(Some{G.Stack{dock, front, near}}), G.Tray{last, count, full, cool, warm, turn}, quiets(parts), t, i, w) == _ : G.Moved}
          {==}
        case G.Belt{+load123, +low123, +nap123}:
          {==}
        case G.Craft{+maker124, +held124, +progress124, +turn124}:
          {==}
        case G.Held{+item125, +from125, +gate125, +age125, +turns125}:
          {==}
        case G.Lanes{+seen126, +e126, +n126, +w126, +s126}:
          {==}
        case G.Stock{+held127, +take127, +turn127, +buffer127, +count127, +had127}:
          {==}
        case G.Flips{+e128, +n128, +w128, +s128}:
          {==}
        case G.Lift{+timer129, +last129, +partners129}:
          {==}
        case G.Still{}:
          {==}
    case None{}:
      {==}
    case Some{G.Gate{+kind131, +item131, +near131}}:
      {==}
    case Some{G.Sink{+goal132}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

def visit_quiet(+cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work) ->
    {G.visit(cell, quietm(part), quiets(parts), t, i, w) == G.visit(cell, part, parts, t, i, w) : G.Work}:
  match cell:
    case None{}:
      match w:
        case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          {==}
    case Some{+c}:
      %update_quiet(part, c, parts, t, i, w) : {G.visit(Some{c}, quietm(part), quiets(parts), t, i, w) == G.settle(i, _) : G.Work}
      {==}

def run_quiet(+fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, +w: G.Work) ->
    {G.run(fuel, quiets(parts), t, w) == G.run(fuel, parts, t, w) : G.Work}:
  match fuel:
    case 0n:
      match w:
        case G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
          {==}
        case G.Work{+cells, +done, Con{+i, +todo}, +sold, +wrong, +lost}:
          {==}
    case 1n+f:
      match w:
        case G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
          {==}
        case G.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          %visit_quiet(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, rest, sold, wrong, lost}) : {G.run(1n+f, quiets(parts), t, G.Work{cells, done, Con{i, rest}, sold, wrong, lost}) == G.run(f, parts, t, _) : G.Work}
          %get_quiet(parts, i) : {G.run(1n+f, quiets(parts), t, G.Work{cells, done, Con{i, rest}, sold, wrong, lost}) == G.run(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), _, quiets(parts), t, i, G.Work{cells, done, rest, sold, wrong, lost})) : G.Work}
          %run_quiet(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, quiets(parts), i), quiets(parts), t, i, G.Work{cells, done, rest, sold, wrong, lost})) : {G.run(1n+f, quiets(parts), t, G.Work{cells, done, Con{i, rest}, sold, wrong, lost}) == _ : G.Work}
          {==}

def fill.go_quiet(+n: Nat, +parts: +List<G.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: Nat, +f: G.Fill) ->
    {G.fill.go(n, quiets(parts), t, entry, dir, back, unit, item, f) == G.fill.go(n, parts, t, entry, dir, back, unit, item, f) : G.Fill}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match f:
        case G.Fill{+level, +count, +w}:
          %ripe_give_quiet(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : {G.fill.go(1n+p, quiets(parts), t, entry, dir, back, unit, item, G.Fill{level, count, w}) == G.fill.go(p, parts, t, entry, dir, back, unit, item, G.fed(_, level, unit, count, w)) : G.Fill}
          %fill.go_quiet(p, parts, t, entry, dir, back, unit, item, G.fed(G.ripe_give(Nat.is_le(unit, level), quiets(parts), t, entry, dir, B.supply(back), item, w), level, unit, count, w)) : {G.fill.go(1n+p, quiets(parts), t, entry, dir, back, unit, item, G.Fill{level, count, w}) == _ : G.Fill}
          {==}

def fill_quiet(+f: G.Feed, +parts: +List<G.Part>, +t: B.Tick, +level: Nat, +w: G.Work) ->
    {G.fill(f, quiets(parts), t, level, w) == G.fill(f, parts, t, level, w) : G.Fill}:
  match f:
    case G.Feed{+entry, +dir, +back, +item, +rate}:
      %fill.go_quiet(6n, parts, t, entry, dir, back, Rate.den(rate), item, G.Fill{Nat.add(Rate.num(rate), level), 0n, w}) : {G.fill(G.Feed{entry, dir, back, item, rate}, quiets(parts), t, level, w) == G.capped(Rate.den(rate), _) : G.Fill}
      {==}

def pour_quiet(+feeds: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour) ->
    {G.pour(feeds, quiets(parts), t, levels, acc) == G.pour(feeds, parts, t, levels, acc) : G.Pour}:
  match feeds:
    case Nil{}:
      {==}
    case Con{+f, +rest}:
      %fill_quiet(f, parts, t, P.head0(levels), G.work_of(acc)) : {G.pour(Con{f, rest}, quiets(parts), t, levels, acc) == G.pour(rest, parts, t, P.tail0(levels), G.absorb(_, acc)) : G.Pour}
      %pour_quiet(rest, parts, t, P.tail0(levels), G.absorb(G.fill(f, quiets(parts), t, P.head0(levels), G.work_of(acc)), acc)) : {G.pour(Con{f, rest}, quiets(parts), t, levels, acc) == _ : G.Pour}
      {==}

def ran_quiet(+parts: +List<G.Part>, +t: B.Tick, +p: G.Pour) ->
    {G.ran(quiets(parts), t, p) == G.ran(parts, t, p) : G.Pour}:
  match p:
    case G.Pour{+levels, +w}:
      %length_quiet(parts) : {G.ran(quiets(parts), t, G.Pour{levels, w}) == G.Pour{levels, G.run(Nat.mul(4n, _), parts, t, w)} : G.Pour}
      %run_quiet(Nat.mul(4n, List.length(&2, G.Part, quiets(parts))), parts, t, w) : {G.ran(quiets(parts), t, G.Pour{levels, w}) == G.Pour{levels, _} : G.Pour}
      {==}

# ---- A whole tick ----

def still_plant(m: G.Plant) -> G.Plant:
  match m:
    case G.Plant{parts, feeds, gauge}:
      G.Plant{quiets(parts), feeds, gauge}

def tick_quiet(+m: G.Plant, +s: G.State) -> {G.tick(still_plant(m), s) == G.tick(m, s) : G.After}:
  match m:
    case G.Plant{+parts, +feeds, +gauge}:
      match s:
        case G.State{+cells, +order, +levels, +clock, +warm, +fault}:
          +now = B.later(clock)
          +t = B.tick_of(now, warm)
          +w = {G.Work{cells, Nil{}, order, 0n, False{}, False{}} : G.Work}
          +was = G.tick(G.Plant{quiets(parts), feeds, gauge}, G.State{cells, order, levels, clock, warm, fault})
          %pour_quiet(feeds, parts, t, levels, G.Pour{Nil{}, w}) : {was == G.close(G.ran(parts, t, _), now, fault) : G.After}
          %ran_quiet(parts, t, G.pour(feeds, quiets(parts), t, levels, G.Pour{Nil{}, w})) : {was == G.close(_, now, fault) : G.After}
          {==}
