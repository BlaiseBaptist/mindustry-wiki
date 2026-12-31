import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# Moves.bend for any recipe, written from it by explore/genphase/moves.py.
#
# What one block's update does to the others, for every plant: laws about
# GenBlocks.step that a print's proof can use instead of a short machine.
#
# A sorter or gate holds nothing, so an item given to one ends in a block
# behind it. Which blocks these can be doesn't change while the print runs:
# `outs` lists them from the plant alone. GenBlocks.accepts says yes exactly if one
# of them takes the item (accepts_is), and Blocks.hand puts it into one of them
# and changes nothing else but the flip bits of the gates it passed (hand_is).

# ---- Where an item can end ----

# part: the block numbered to. dir and from: how the item gets there.
type Door is Data:
  Door{to: Maybe<&2, Nat>, dir: Game.Rot, from: B.From, part: Maybe<&2, G.Part>}

def through(third: Bool, kind: B.Valve, straight: Bool, front: +List<Door>, right: +List<Door>, left: +List<Door>) ->
    +List<Door>:
  match third:
    case True{}:
      Nil{}
    case False{}:
      match kind:
        case B.Over{}:
          List.append(&2, Door, front, List.append(&2, Door, right, left))
        case B.Under{}:
          List.append(&2, Door, front, List.append(&2, Door, right, left))
        case o:
          match straight:
            case True{}:
              front
            case False{}:
              List.append(&2, Door, right, left)

# Where an item can end that is given to block `me` in direction dir.
def outs(fuel: Nat, +parts: +List<G.Part>, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, +dir: Game.Rot, +f: B.From,
  +item: Nat) -> +List<Door>:
  match fuel:
    case 0n:
      Nil{}
    case 1n++p:
      match part:
        case Some{G.Gate{+kind, set, +near}}:
          through(B.third_of(f), kind, G.straight(kind, set, item),
            outs(p, parts, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), dir, B.onward(me, kind, f), item),
            outs(p, parts, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item),
            outs(p, parts, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item))
        case o:
          [Door{me, dir, f, o}]

# Whether the block at the exit takes the item now.
def taker(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, dir: Game.Rot, f: B.From, item: Nat) -> Bool:
  match part:
    case Some{G.Sink{+goal}}:
      True{}
    case o:
      G.taken(G.take(o, cell, dir, f, item, False{}))

def takes(cells: +List<G.Cell>, item: Nat, e: Door) -> Bool:
  match e:
    case Door{to, dir, f, part}:
      taker(part, G.cell_at(cells, to), dir, f, item)

def any(es: +List<Door>, +cells: +List<G.Cell>, +item: Nat) -> Bool:
  match es:
    case Nil{}:
      False{}
    case Con{e, rest}:
      takes(cells, item, e) || any(rest, cells, item)

# ---- Gates hold flip bits ----

def Sound(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>) -> Data:
  match part:
    case Some{G.Gate{kind, set, near}}:
      match cell:
        case Some{G.Flips{e, n, w, s}}:
          Unit
        case o:
          Empty
    case o:
      Unit

def Valves(parts: +List<G.Part>, cells: +List<G.Cell>) -> Data:
  match parts cells:
    case Nil{} cs:
      Unit
    case Con{p, ps} Nil{}:
      M.Both(Sound(Some{p}, None{}), Valves(ps, Nil{}))
    case Con{p, ps} Con{c, cs}:
      M.Both(Sound(Some{p}, Some{c}), Valves(ps, cs))

def sound_none(cell: Maybe<&2, G.Cell>) -> Sound(None{}, cell):
  Unit{}

def sound_get(parts: +List<G.Part>, cells: +List<G.Cell>, k: Nat, +ok: Valves(parts, cells)) ->
    Sound(List.get(&2, G.Part, parts, k), List.get(&2, G.Cell, cells, k)):
  match parts cells k:
    case Nil{} cs k:
      Unit{}
    case Con{+p, +ps} Nil{} 0n:
      M.fst(Sound(Some{p}, None{}), Valves(ps, Nil{}), ok)
    case Con{+p, +ps} Nil{} 1n+j:
      sound_get(ps, Nil{}, j, M.snd(Sound(Some{p}, None{}), Valves(ps, Nil{}), ok))
    case Con{+p, +ps} Con{+c, +cs} 0n:
      M.fst(Sound(Some{p}, Some{c}), Valves(ps, cs), ok)
    case Con{+p, +ps} Con{+c, +cs} 1n+j:
      sound_get(ps, cs, j, M.snd(Sound(Some{p}, Some{c}), Valves(ps, cs), ok))

def sound_at(+parts: +List<G.Part>, +cells: +List<G.Cell>, i: Maybe<&2, Nat>, +ok: Valves(parts, cells)) ->
    Sound(G.part_at(parts, i), G.cell_at(cells, i)):
  match i:
    case None{}:
      Unit{}
    case Some{k}:
      sound_get(parts, cells, k, ok)

# ---- accepts is any ----

def or_assoc(a: Bool, -b: Bool, -c: Bool) -> {Bool.or(Bool.or(a, b), c) == Bool.or(a, Bool.or(b, c)) : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def any_append(es: +List<Door>, +fs: +List<Door>, +cells: +List<G.Cell>, +item: Nat) ->
    {any(List.append(&2, Door, es, fs), cells, item) == Bool.or(any(es, cells, item), any(fs, cells, item)) : Bool}:
  match es:
    case Nil{}:
      {==}
    case Con{+e, +rest}:
      %Equal.sym(Bool, any(List.append(&2, Door, rest, fs), cells, item), Bool.or(any(rest, cells, item), any(fs, cells, item)),
        any_append(rest, fs, cells, item)) :
        {Bool.or(takes(cells, item, e), _) == Bool.or(Bool.or(takes(cells, item, e), any(rest, cells, item)), any(fs, cells, item)) : Bool}
      Equal.sym(Bool, Bool.or(Bool.or(takes(cells, item, e), any(rest, cells, item)), any(fs, cells, item)),
        Bool.or(takes(cells, item, e), Bool.or(any(rest, cells, item), any(fs, cells, item))),
        or_assoc(takes(cells, item, e), any(rest, cells, item), any(fs, cells, item)))

def three_append(+f: +List<Door>, +r: +List<Door>, +l: +List<Door>, +cells: +List<G.Cell>, +item: Nat) ->
    {any(List.append(&2, Door, f, List.append(&2, Door, r, l)), cells, item) ==
      Bool.or(any(f, cells, item), Bool.or(any(r, cells, item), any(l, cells, item))) : Bool}:
  %any_append(r, l, cells, item) :
    {any(List.append(&2, Door, f, List.append(&2, Door, r, l)), cells, item) == Bool.or(any(f, cells, item), _) : Bool}
  any_append(f, List.append(&2, Door, r, l), cells, item)

# split goes somewhere exactly if one side is open.
def split_goes(+d1: Game.Rot, a: Bool, +d2: Game.Rot, b: Bool, +at: Game.Rot, flipped: Bool) ->
    {B.going(B.split(d1, a, d2, b, at, flipped)) == Bool.or(a, b) : Bool}:
  match a b flipped:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} x:
      {==}
    case False{} True{} x:
      {==}
    case False{} False{} x:
      {==}

def front_goes(p: B.Pick, +ok: Bool, +dir: Game.Rot) -> {B.going(B.or_front(p, ok, dir)) == Bool.or(ok, B.going(p)) : Bool}:
  match p ok:
    case B.Stay{} True{}:
      {==}
    case B.Stay{} False{}:
      {==}
    case B.Go{t, f} True{}:
      {==}
    case B.Go{t, f} False{}:
      {==}

def or_comm(a: Bool, b: Bool) -> {Bool.or(a, b) == Bool.or(b, a) : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def or_false(a: Bool) -> {Bool.or(a, False{}) == a : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

# split(left, right) against front, right, left.
def sides_goes(+dir: Game.Rot, +a: Bool, +b: Bool, +at: Game.Rot, +flipped: Bool) ->
    {B.going(B.split(B.left(dir), b, B.right(dir), a, at, flipped)) == Bool.or(a, b) : Bool}:
  Equal.trans(Bool, B.going(B.split(B.left(dir), b, B.right(dir), a, at, flipped)), Bool.or(b, a), Bool.or(a, b),
    split_goes(B.left(dir), b, B.right(dir), a, at, flipped), or_comm(b, a))

def over_goes(+ahead: Bool, +dir: Game.Rot, f: Bool, +a: Bool, +b: Bool, +flips: B.Sides) ->
    {B.going(B.plan(B.Over{}, ahead, dir, f, a, b, flips)) == Bool.or(f, Bool.or(a, b)) : Bool}:
  match f:
    case True{}:
      {==}
    case False{}:
      sides_goes(dir, a, b, B.back(dir), B.bit(flips, B.back(dir)))

def under_goes(+ahead: Bool, +dir: Game.Rot, +f: Bool, +a: Bool, +b: Bool, +flips: B.Sides) ->
    {B.going(B.plan(B.Under{}, ahead, dir, f, a, b, flips)) == Bool.or(f, Bool.or(a, b)) : Bool}:
  +s = {B.split(B.left(dir), b, B.right(dir), a, B.back(dir), B.bit(flips, B.back(dir))) : B.Pick}
  %sides_goes(dir, a, b, B.back(dir), B.bit(flips, B.back(dir))) : {B.going(B.or_front(s, f, dir)) == Bool.or(f, _) : Bool}
  front_goes(s, f, dir)

def sort_goes(ahead: Bool, +dir: Game.Rot, +f: Bool, +a: Bool, +b: Bool, +flips: B.Sides, +fs: +List<Door>, +rs: +List<Door>, +ls: +List<Door>,
  +cells: +List<G.Cell>, +item: Nat, ef: {f == any(fs, cells, item) : Bool}, ea: {a == any(rs, cells, item) : Bool},
  eb: {b == any(ls, cells, item) : Bool}) ->
    {B.going(B.plan(B.Sort{}, ahead, dir, f, a, b, flips)) == any(through(False{}, B.Sort{}, ahead, fs, rs, ls), cells, item) : Bool}:
  match ahead:
    case True{}:
      %ef : {B.going(B.or_front(B.Stay{}, f, dir)) == _ : Bool}
      Equal.trans(Bool, B.going(B.or_front(B.Stay{}, f, dir)), Bool.or(f, False{}), f, front_goes(B.Stay{}, f, dir), or_false(f))
    case False{}:
      %Equal.sym(Bool, any(List.append(&2, Door, rs, ls), cells, item), Bool.or(any(rs, cells, item), any(ls, cells, item)), any_append(rs, ls, cells, item)) :
        {B.going(B.split(B.right(dir), a, B.left(dir), b, dir, B.bit(flips, dir))) == _ : Bool}
      %ea : {B.going(B.split(B.right(dir), a, B.left(dir), b, dir, B.bit(flips, dir))) == Bool.or(_, any(ls, cells, item)) : Bool}
      %eb : {B.going(B.split(B.right(dir), a, B.left(dir), b, dir, B.bit(flips, dir))) == Bool.or(a, _) : Bool}
      split_goes(B.right(dir), a, B.left(dir), b, dir, B.bit(flips, dir))

def invert_goes(ahead: Bool, +dir: Game.Rot, +f: Bool, +a: Bool, +b: Bool, +flips: B.Sides, +fs: +List<Door>, +rs: +List<Door>, +ls: +List<Door>,
  +cells: +List<G.Cell>, +item: Nat, ef: {f == any(fs, cells, item) : Bool}, ea: {a == any(rs, cells, item) : Bool},
  eb: {b == any(ls, cells, item) : Bool}) ->
    {B.going(B.plan(B.Invert{}, ahead, dir, f, a, b, flips)) == any(through(False{}, B.Invert{}, ahead, fs, rs, ls), cells, item) : Bool}:
  match ahead:
    case True{}:
      %ef : {B.going(B.or_front(B.Stay{}, f, dir)) == _ : Bool}
      Equal.trans(Bool, B.going(B.or_front(B.Stay{}, f, dir)), Bool.or(f, False{}), f, front_goes(B.Stay{}, f, dir), or_false(f))
    case False{}:
      %Equal.sym(Bool, any(List.append(&2, Door, rs, ls), cells, item), Bool.or(any(rs, cells, item), any(ls, cells, item)), any_append(rs, ls, cells, item)) :
        {B.going(B.split(B.right(dir), a, B.left(dir), b, dir, B.bit(flips, dir))) == _ : Bool}
      %ea : {B.going(B.split(B.right(dir), a, B.left(dir), b, dir, B.bit(flips, dir))) == Bool.or(_, any(ls, cells, item)) : Bool}
      %eb : {B.going(B.split(B.right(dir), a, B.left(dir), b, dir, B.bit(flips, dir))) == Bool.or(a, _) : Bool}
      split_goes(B.right(dir), a, B.left(dir), b, dir, B.bit(flips, dir))

def plan_goes(third: Bool, kind: B.Valve, +ahead: Bool, +dir: Game.Rot, +f: Bool, +a: Bool, +b: Bool, +flips: B.Sides,
  +fs: +List<Door>, +rs: +List<Door>, +ls: +List<Door>, +cells: +List<G.Cell>, +item: Nat,
  ef: {f == any(fs, cells, item) : Bool}, ea: {a == any(rs, cells, item) : Bool}, eb: {b == any(ls, cells, item) : Bool}) ->
    {Bool.and(Bool.not(third), B.going(B.plan(kind, ahead, dir, f, a, b, flips))) ==
      any(through(third, kind, ahead, fs, rs, ls), cells, item) : Bool}:
  match third kind:
    case True{} k:
      {==}
    case False{} B.Sort{}:
      sort_goes(ahead, dir, f, a, b, flips, fs, rs, ls, cells, item, ef, ea, eb)
    case False{} B.Invert{}:
      invert_goes(ahead, dir, f, a, b, flips, fs, rs, ls, cells, item, ef, ea, eb)
    case False{} B.Over{}:
      %Equal.sym(Bool, any(List.append(&2, Door, fs, List.append(&2, Door, rs, ls)), cells, item),
        Bool.or(any(fs, cells, item), Bool.or(any(rs, cells, item), any(ls, cells, item))), three_append(fs, rs, ls, cells, item)) :
        {B.going(B.plan(B.Over{}, ahead, dir, f, a, b, flips)) == _ : Bool}
      %ef : {B.going(B.plan(B.Over{}, ahead, dir, f, a, b, flips)) == Bool.or(_, Bool.or(any(rs, cells, item), any(ls, cells, item))) : Bool}
      %ea : {B.going(B.plan(B.Over{}, ahead, dir, f, a, b, flips)) == Bool.or(f, Bool.or(_, any(ls, cells, item))) : Bool}
      %eb : {B.going(B.plan(B.Over{}, ahead, dir, f, a, b, flips)) == Bool.or(f, Bool.or(a, _)) : Bool}
      over_goes(ahead, dir, f, a, b, flips)
    case False{} B.Under{}:
      %Equal.sym(Bool, any(List.append(&2, Door, fs, List.append(&2, Door, rs, ls)), cells, item),
        Bool.or(any(fs, cells, item), Bool.or(any(rs, cells, item), any(ls, cells, item))), three_append(fs, rs, ls, cells, item)) :
        {B.going(B.plan(B.Under{}, ahead, dir, f, a, b, flips)) == _ : Bool}
      %ef : {B.going(B.plan(B.Under{}, ahead, dir, f, a, b, flips)) == Bool.or(_, Bool.or(any(rs, cells, item), any(ls, cells, item))) : Bool}
      %ea : {B.going(B.plan(B.Under{}, ahead, dir, f, a, b, flips)) == Bool.or(f, Bool.or(_, any(ls, cells, item))) : Bool}
      %eb : {B.going(B.plan(B.Under{}, ahead, dir, f, a, b, flips)) == Bool.or(f, Bool.or(a, _)) : Bool}
      under_goes(ahead, dir, f, a, b, flips)

# A block that is no gate: the list is the block itself.
def itself(+part: Maybe<&2, G.Part>, +cells: +List<G.Cell>, +me: Maybe<&2, Nat>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From,
  +item: Nat, +c: {cell == G.cell_at(cells, me) : Maybe<&2, G.Cell>}) ->
    {G.taken(G.take(part, cell, dir, f, item, False{})) ==
      Bool.or(G.taken(G.take(part, G.cell_at(cells, me), dir, f, item, False{})), False{}) : Bool}:
  %c : {G.taken(G.take(part, cell, dir, f, item, False{})) == Bool.or(G.taken(G.take(part, _, dir, f, item, False{})), False{}) : Bool}
  Equal.sym(Bool, Bool.or(G.taken(G.take(part, cell, dir, f, item, False{})), False{}), G.taken(G.take(part, cell, dir, f, item, False{})),
    or_false(G.taken(G.take(part, cell, dir, f, item, False{}))))

law accepts_is:
  for fuel: Nat
  for part: Maybe<&2, G.Part>
  for cell: Maybe<&2, G.Cell>
  for +parts: +List<G.Part>
  for +cells: +List<G.Cell>
  for +me: Maybe<&2, Nat>
  for +dir: Game.Rot
  for +f: B.From
  for +item: Nat
  for +ok: Valves(parts, cells)
  for +s: Sound(part, cell)
  for +c: {cell == G.cell_at(cells, me) : Maybe<&2, G.Cell>}
  {G.accepts(fuel, parts, cells, me, part, cell, dir, f, item) == any(outs(fuel, parts, me, part, dir, f, item), cells, item) : Bool}

def accepts_is(fuel, part, cell, parts, cells, me, dir, f, item, ok, s, c):
  match fuel part cell:
    case 0n p q:
      {==}
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Flips{+e, +no, +w, +so}}:
      +up = {B.onward(me, kind, f) : B.From}
      plan_goes(B.third_of(f), kind, G.straight(kind, set, item), dir,
        G.accepts(n, parts, cells, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(cells, B.pick4(near, dir)), dir, up, item),
        G.accepts(n, parts, cells, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))),
          G.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), up, item),
        G.accepts(n, parts, cells, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))),
          G.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), up, item),
        B.Sides{e, no, w, so},
        outs(n, parts, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), dir, up, item),
        outs(n, parts, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), B.right(dir), up, item),
        outs(n, parts, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), B.left(dir), up, item),
        cells, item,
        accepts_is(n, G.part_at(parts, B.pick4(near, dir)), G.cell_at(cells, B.pick4(near, dir)), parts, cells, B.pick4(near, dir), dir, up, item,
          ok, sound_at(parts, cells, B.pick4(near, dir), ok), {==}),
        accepts_is(n, G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cells, B.pick4(near, B.right(dir))), parts, cells,
          B.pick4(near, B.right(dir)), B.right(dir), up, item, ok, sound_at(parts, cells, B.pick4(near, B.right(dir)), ok), {==}),
        accepts_is(n, G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cells, B.pick4(near, B.left(dir))), parts, cells,
          B.pick4(near, B.left(dir)), B.left(dir), up, item, ok, sound_at(parts, cells, B.pick4(near, B.left(dir)), ok), {==}))
    case 1n++n Some{G.Gate{+kind, +set, +near}} None{}:
      Empty.absurd({False{} == any(outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), cells, item) : Bool}, s)
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Belt{l, lo, na}}:
      Empty.absurd({False{} == any(outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), cells, item) : Bool}, s)
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Craft{x1, x2, x4, x5}}:
      Empty.absurd({False{} == any(outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), cells, item) : Bool}, s)
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Held{x1, x2, x3, x4, x5}}:
      Empty.absurd({False{} == any(outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), cells, item) : Bool}, s)
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Lanes{x1, x2, x3, x4, x5}}:
      Empty.absurd({False{} == any(outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), cells, item) : Bool}, s)
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Stock{x1, x4, x5, x6, x7, x8}}:
      Empty.absurd({False{} == any(outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), cells, item) : Bool}, s)
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Lift{x1, x2, x3}}:
      Empty.absurd({False{} == any(outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), cells, item) : Bool}, s)
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Tray{x1, x2, x3, x4, x5, x6}}:
      Empty.absurd({False{} == any(outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), cells, item) : Bool}, s)
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Still{}}:
      Empty.absurd({False{} == any(outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), cells, item) : Bool}, s)
    case 1n+n Some{G.Sink{+goal}} q:
      {==}
    case 1n+n Some{G.Track{+y0, +y1, +y2, +y3, +y4}} +q:
      itself(Some{G.Track{y0, y1, y2, y3, y4}}, cells, me, q, dir, f, item, c)
    case 1n+n Some{G.Oven{+y0, +y1l, +y1, +y2, +y3}} +q:
      itself(Some{G.Oven{y0, y1l, y1, y2, y3}}, cells, me, q, dir, f, item, c)
    case 1n+n Some{G.Hub{+y0}} +q:
      itself(Some{G.Hub{y0}}, cells, me, q, dir, f, item, c)
    case 1n+n Some{G.Cross{+y0}} +q:
      itself(Some{G.Cross{y0}}, cells, me, q, dir, f, item, c)
    case 1n+n Some{G.Span{+y0, +y1, +y2, +y3, +y4}} +q:
      itself(Some{G.Span{y0, y1, y2, y3, y4}}, cells, me, q, dir, f, item, c)
    case 1n+n Some{G.Lifter{+y0, +y1k, +y1g, +y1, +y2}} +q:
      itself(Some{G.Lifter{y0, y1k, y1g, y1, y2}}, cells, me, q, dir, f, item, c)
    case 1n+n Some{G.Stack{+y0, +y1, +y2}} +q:
      itself(Some{G.Stack{y0, y1, y2}}, cells, me, q, dir, f, item, c)
    case 1n+n Some{G.Fixed{}} +q:
      itself(Some{G.Fixed{}}, cells, me, q, dir, f, item, c)
    case 1n+n None{} +q:
      itself(None{}, cells, me, q, dir, f, item, c)

# ---- Only flip bits differ ----

def Alike(p: G.Part, c: G.Cell, d: G.Cell) -> Data:
  match p:
    case G.Gate{+kind, +set, +near}:
      M.Both(Sound(Some{G.Gate{kind, set, near}}, Some{c}), Sound(Some{G.Gate{kind, set, near}}, Some{d}))
    case o:
      {c == d : G.Cell}

def Flipped(parts: +List<G.Part>, cs: +List<G.Cell>, ds: +List<G.Cell>) -> Data:
  match parts cs ds:
    case Nil{} cs ds:
      {cs == ds : +List<G.Cell>}
    case Con{p, ps} Nil{} Nil{}:
      Unit
    case Con{p, ps} Con{c, cs} Con{d, ds}:
      M.Both(Alike(p, c, d), Flipped(ps, cs, ds))
    case _ _ _:
      Empty

def alike_refl(p: G.Part, +c: G.Cell, +s: Sound(Some{p}, Some{c})) -> Alike(p, c, c):
  match p:
    case G.Gate{kind, set, near}:
      (s, s)
    case G.Sink{+goal}:
      {==}
    case G.Track{y0, y1, y2, y3, y4}:
      {==}
    case G.Oven{y0, y1l, y1, y2, y3}:
      {==}
    case G.Hub{y0}:
      {==}
    case G.Cross{y0}:
      {==}
    case G.Span{y0, y1, y2, y3, y4}:
      {==}
    case G.Lifter{y0, y1k, y1g, y1, y2}:
      {==}
    case G.Stack{y0, y1, y2}:
      {==}
    case G.Fixed{}:
      {==}

def flipped_refl(parts: +List<G.Part>, cs: +List<G.Cell>, +ok: Valves(parts, cs)) -> Flipped(parts, cs, cs):
  match parts cs:
    case Nil{} cs:
      {==}
    case Con{p, ps} Nil{}:
      Unit{}
    case Con{+p, +ps} Con{+c, +cs}:
      (alike_refl(p, c, M.fst(Sound(Some{p}, Some{c}), Valves(ps, cs), ok)),
        flipped_refl(ps, cs, M.snd(Sound(Some{p}, Some{c}), Valves(ps, cs), ok)))

def alike_trans(p: G.Part, +c: G.Cell, +d: G.Cell, +e: G.Cell, +a: Alike(p, c, d), +b: Alike(p, d, e)) -> Alike(p, c, e):
  match p:
    case G.Gate{+kind, +set, +near}:
      +p = {Some{G.Gate{kind, set, near}} : Maybe<&2, G.Part>}
      (M.fst(Sound(p, Some{c}), Sound(p, Some{d}), a), M.snd(Sound(p, Some{d}), Sound(p, Some{e}), b))
    case G.Sink{+goal}:
      Equal.trans(G.Cell, c, d, e, a, b)
    case G.Track{y0, y1, y2, y3, y4}:
      Equal.trans(G.Cell, c, d, e, a, b)
    case G.Oven{y0, y1l, y1, y2, y3}:
      Equal.trans(G.Cell, c, d, e, a, b)
    case G.Hub{y0}:
      Equal.trans(G.Cell, c, d, e, a, b)
    case G.Cross{y0}:
      Equal.trans(G.Cell, c, d, e, a, b)
    case G.Span{y0, y1, y2, y3, y4}:
      Equal.trans(G.Cell, c, d, e, a, b)
    case G.Lifter{y0, y1k, y1g, y1, y2}:
      Equal.trans(G.Cell, c, d, e, a, b)
    case G.Stack{y0, y1, y2}:
      Equal.trans(G.Cell, c, d, e, a, b)
    case G.Fixed{}:
      Equal.trans(G.Cell, c, d, e, a, b)

def flipped_trans(parts: +List<G.Part>, cs: +List<G.Cell>, ds: +List<G.Cell>, es: +List<G.Cell>, +a: Flipped(parts, cs, ds),
  +b: Flipped(parts, ds, es)) -> Flipped(parts, cs, es):
  match parts cs ds es:
    case Nil{} +cs +ds +es:
      Equal.trans(+List<G.Cell>, cs, ds, es, a, b)
    case Con{+p, +ps} Con{+c, +cs} Con{+d, +ds} Con{+e, +es}:
      (alike_trans(p, c, d, e, M.fst(Alike(p, c, d), Flipped(ps, cs, ds), a), M.fst(Alike(p, d, e), Flipped(ps, ds, es), b)),
        flipped_trans(ps, cs, ds, es, M.snd(Alike(p, c, d), Flipped(ps, cs, ds), a), M.snd(Alike(p, d, e), Flipped(ps, ds, es), b)))
    case Con{p, ps} Nil{} Nil{} Nil{}:
      Unit{}
    case Con{p, ps} Nil{} Nil{} Con{e, es}:
      b
    case Con{p, ps} Nil{} Con{d, ds} Nil{}:
      Unit{}
    case Con{+p, +ps} Nil{} Con{d, ds} Con{+e, +es}:
      Empty.absurd(Flipped(Con{p, ps}, Nil{}, Con{e, es}), a)
    case Con{p, ps} Con{c, cs} Nil{} Nil{}:
      a
    case Con{+p, +ps} Con{+c, +cs} Nil{} Con{+e, +es}:
      Empty.absurd(Flipped(Con{p, ps}, Con{c, cs}, Con{e, es}), a)
    case Con{p, ps} Con{c, cs} Con{d, ds} Nil{}:
      b

def alike_sound(p: G.Part, +c: G.Cell, +d: G.Cell, +a: Alike(p, c, d)) -> Sound(Some{p}, Some{d}):
  match p:
    case G.Gate{+kind, +set, +near}:
      M.snd(Sound(Some{G.Gate{kind, set, near}}, Some{c}), Sound(Some{G.Gate{kind, set, near}}, Some{d}), a)
    case G.Sink{+goal}:
      Unit{}
    case G.Track{y0, y1, y2, y3, y4}:
      Unit{}
    case G.Oven{y0, y1l, y1, y2, y3}:
      Unit{}
    case G.Hub{y0}:
      Unit{}
    case G.Cross{y0}:
      Unit{}
    case G.Span{y0, y1, y2, y3, y4}:
      Unit{}
    case G.Lifter{y0, y1k, y1g, y1, y2}:
      Unit{}
    case G.Stack{y0, y1, y2}:
      Unit{}
    case G.Fixed{}:
      Unit{}

def flipped_valves(parts: +List<G.Part>, cs: +List<G.Cell>, ds: +List<G.Cell>, +ok: Valves(parts, cs), +a: Flipped(parts, cs, ds)) ->
    Valves(parts, ds):
  match parts cs ds:
    case Nil{} cs ds:
      Unit{}
    case Con{+p, +ps} Nil{} Nil{}:
      ok
    case Con{+p, +ps} Nil{} Con{+d, +ds}:
      Empty.absurd(Valves(Con{p, ps}, Con{d, ds}), a)
    case Con{+p, +ps} Con{+c, +cs} Nil{}:
      Empty.absurd(Valves(Con{p, ps}, Nil{}), a)
    case Con{+p, +ps} Con{+c, +cs} Con{+d, +ds}:
      (alike_sound(p, c, d, M.fst(Alike(p, c, d), Flipped(ps, cs, ds), a)),
        flipped_valves(ps, cs, ds, M.snd(Sound(Some{p}, Some{c}), Valves(ps, cs), ok), M.snd(Alike(p, c, d), Flipped(ps, cs, ds), a)))

# A block that is no gate has the same cell.
def plain(part: Maybe<&2, G.Part>) -> Bool:
  match part:
    case Some{G.Gate{kind, set, near}}:
      False{}
    case o:
      True{}

def alike_same(p: G.Part, +c: G.Cell, +d: G.Cell, +a: Alike(p, c, d), +pl: M.Yes(plain(Some{p}))) ->
    {Some{c} == Some{d} : Maybe<&2, G.Cell>}:
  match p:
    case G.Gate{kind, set, near}:
      Empty.absurd({Some{c} == Some{d} : Maybe<&2, G.Cell>}, A.false_true(pl))
    case G.Sink{+goal}:
      Equal.cong(G.Cell, Maybe<&2, G.Cell>, x => Some{x}, c, d, a)
    case G.Track{y0, y1, y2, y3, y4}:
      Equal.cong(G.Cell, Maybe<&2, G.Cell>, x => Some{x}, c, d, a)
    case G.Oven{y0, y1l, y1, y2, y3}:
      Equal.cong(G.Cell, Maybe<&2, G.Cell>, x => Some{x}, c, d, a)
    case G.Hub{y0}:
      Equal.cong(G.Cell, Maybe<&2, G.Cell>, x => Some{x}, c, d, a)
    case G.Cross{y0}:
      Equal.cong(G.Cell, Maybe<&2, G.Cell>, x => Some{x}, c, d, a)
    case G.Span{y0, y1, y2, y3, y4}:
      Equal.cong(G.Cell, Maybe<&2, G.Cell>, x => Some{x}, c, d, a)
    case G.Lifter{y0, y1k, y1g, y1, y2}:
      Equal.cong(G.Cell, Maybe<&2, G.Cell>, x => Some{x}, c, d, a)
    case G.Stack{y0, y1, y2}:
      Equal.cong(G.Cell, Maybe<&2, G.Cell>, x => Some{x}, c, d, a)
    case G.Fixed{}:
      Equal.cong(G.Cell, Maybe<&2, G.Cell>, x => Some{x}, c, d, a)

def flipped_get(parts: +List<G.Part>, cs: +List<G.Cell>, ds: +List<G.Cell>, k: Nat, +a: Flipped(parts, cs, ds),
  +pl: M.Yes(plain(List.get(&2, G.Part, parts, k)))) ->
    {List.get(&2, G.Cell, cs, k) == List.get(&2, G.Cell, ds, k) : Maybe<&2, G.Cell>}:
  match parts cs ds k:
    case Nil{} +cs +ds +k:
      Equal.cong(+List<G.Cell>, Maybe<&2, G.Cell>, x => List.get(&2, G.Cell, x, k), cs, ds, a)
    case Con{p, ps} Nil{} Nil{} k:
      {==}
    case Con{p, ps} Nil{} Con{+d, +ds} +k:
      Empty.absurd({List.get(&2, G.Cell, Nil{}, k) == List.get(&2, G.Cell, Con{d, ds}, k) : Maybe<&2, G.Cell>}, a)
    case Con{p, ps} Con{+c, +cs} Nil{} +k:
      Empty.absurd({List.get(&2, G.Cell, Con{c, cs}, k) == List.get(&2, G.Cell, Nil{}, k) : Maybe<&2, G.Cell>}, a)
    case Con{+p, +ps} Con{+c, +cs} Con{+d, +ds} 0n:
      alike_same(p, c, d, M.fst(Alike(p, c, d), Flipped(ps, cs, ds), a), pl)
    case Con{+p, +ps} Con{+c, +cs} Con{+d, +ds} 1n+j:
      flipped_get(ps, cs, ds, j, M.snd(Alike(p, c, d), Flipped(ps, cs, ds), a), pl)

def flipped_at(+parts: +List<G.Part>, +cs: +List<G.Cell>, +ds: +List<G.Cell>, i: Maybe<&2, Nat>, +a: Flipped(parts, cs, ds),
  +pl: M.Yes(plain(G.part_at(parts, i)))) -> {G.cell_at(cs, i) == G.cell_at(ds, i) : Maybe<&2, G.Cell>}:
  match i:
    case None{}:
      {==}
    case Some{k}:
      flipped_get(parts, cs, ds, k, a, pl)

def toggled(s: B.Sides, d: Game.Rot, p: G.Part) -> Sound(Some{p}, Some{G.toggle(s, d)}):
  match s d p:
    case B.Sides{e, n, w, so} Game.East{} G.Gate{kind, set, near}:
      Unit{}
    case B.Sides{e, n, w, so} Game.North{} G.Gate{kind, set, near}:
      Unit{}
    case B.Sides{e, n, w, so} Game.West{} G.Gate{kind, set, near}:
      Unit{}
    case B.Sides{e, n, w, so} Game.South{} G.Gate{kind, set, near}:
      Unit{}
    case s d G.Sink{+goal}:
      Unit{}
    case s d G.Track{y0, y1, y2, y3, y4}:
      Unit{}
    case s d G.Oven{y0, y1l, y1, y2, y3}:
      Unit{}
    case s d G.Hub{y0}:
      Unit{}
    case s d G.Cross{y0}:
      Unit{}
    case s d G.Span{y0, y1, y2, y3, y4}:
      Unit{}
    case s d G.Lifter{y0, y1k, y1g, y1, y2}:
      Unit{}
    case s d G.Stack{y0, y1, y2}:
      Unit{}
    case s d G.Fixed{}:
      Unit{}

# Flip bits put into a gate.
def alike_flip(p: G.Part, +c: G.Cell, +s: B.Sides, +d: Game.Rot, +ok: Sound(Some{p}, Some{c}), +g: {plain(Some{p}) == False{} : Bool}) ->
    Alike(p, c, G.toggle(s, d)):
  match p:
    case G.Gate{+kind, +set, +near}:
      (ok, toggled(s, d, G.Gate{kind, set, near}))
    case G.Sink{+goal}:
      Empty.absurd({c == G.toggle(s, d) : G.Cell}, A.true_false(g))
    case G.Track{y0, y1, y2, y3, y4}:
      Empty.absurd({c == G.toggle(s, d) : G.Cell}, A.true_false(g))
    case G.Oven{y0, y1l, y1, y2, y3}:
      Empty.absurd({c == G.toggle(s, d) : G.Cell}, A.true_false(g))
    case G.Hub{y0}:
      Empty.absurd({c == G.toggle(s, d) : G.Cell}, A.true_false(g))
    case G.Cross{y0}:
      Empty.absurd({c == G.toggle(s, d) : G.Cell}, A.true_false(g))
    case G.Span{y0, y1, y2, y3, y4}:
      Empty.absurd({c == G.toggle(s, d) : G.Cell}, A.true_false(g))
    case G.Lifter{y0, y1k, y1g, y1, y2}:
      Empty.absurd({c == G.toggle(s, d) : G.Cell}, A.true_false(g))
    case G.Stack{y0, y1, y2}:
      Empty.absurd({c == G.toggle(s, d) : G.Cell}, A.true_false(g))
    case G.Fixed{}:
      Empty.absurd({c == G.toggle(s, d) : G.Cell}, A.true_false(g))

def flipped_set(parts: +List<G.Part>, cs: +List<G.Cell>, k: Nat, +s: B.Sides, +d: Game.Rot, +ok: Valves(parts, cs),
  +g: {plain(List.get(&2, G.Part, parts, k)) == False{} : Bool}) -> Flipped(parts, cs, List.set(&2, G.Cell, cs, k, G.toggle(s, d))):
  match parts cs k:
    case Nil{} +cs +k:
      Empty.absurd({cs == List.set(&2, G.Cell, cs, k, G.toggle(s, d)) : +List<G.Cell>}, A.true_false(g))
    case Con{p, ps} Nil{} k:
      Unit{}
    case Con{+p, +ps} Con{+c, +cs} 0n:
      (alike_flip(p, c, s, d, M.fst(Sound(Some{p}, Some{c}), Valves(ps, cs), ok), g),
        flipped_refl(ps, cs, M.snd(Sound(Some{p}, Some{c}), Valves(ps, cs), ok)))
    case Con{+p, +ps} Con{+c, +cs} 1n+j:
      (alike_refl(p, c, M.fst(Sound(Some{p}, Some{c}), Valves(ps, cs), ok)),
        flipped_set(ps, cs, j, s, d, M.snd(Sound(Some{p}, Some{c}), Valves(ps, cs), ok), g))

# The listed blocks are in the plant and are no gates.
def Here(+parts: +List<G.Part>, +to: Maybe<&2, Nat>, +part: Maybe<&2, G.Part>) -> Data:
  M.Both({G.part_at(parts, to) == part : Maybe<&2, G.Part>}, M.Yes(plain(part)))

def Real(+parts: +List<G.Part>, es: +List<Door>) -> Data:
  match es:
    case Nil{}:
      Unit
    case Con{Door{+to, dir, f, +part}, rest}:
      M.Both(Here(parts, to, part), Real(parts, rest))

def real_append(+parts: +List<G.Part>, es: +List<Door>, +fs: +List<Door>, +a: Real(parts, es), +b: Real(parts, fs)) ->
    Real(parts, List.append(&2, Door, es, fs)):
  match es:
    case Nil{}:
      b
    case Con{Door{+to, dir, f, +part}, +rest}:
      (M.fst(Here(parts, to, part), Real(parts, rest), a), real_append(parts, rest, fs, M.snd(Here(parts, to, part), Real(parts, rest), a), b))

def real_through(third: Bool, kind: B.Valve, straight: Bool, +parts: +List<G.Part>, +f: +List<Door>, +r: +List<Door>, +l: +List<Door>,
  +a: Real(parts, f), +b: Real(parts, r), +c: Real(parts, l)) -> Real(parts, through(third, kind, straight, f, r, l)):
  match third kind straight:
    case True{} k s:
      Unit{}
    case False{} B.Over{} s:
      real_append(parts, f, List.append(&2, Door, r, l), a, real_append(parts, r, l, b, c))
    case False{} B.Under{} s:
      real_append(parts, f, List.append(&2, Door, r, l), a, real_append(parts, r, l, b, c))
    case False{} B.Sort{} True{}:
      a
    case False{} B.Sort{} False{}:
      real_append(parts, r, l, b, c)
    case False{} B.Invert{} True{}:
      a
    case False{} B.Invert{} False{}:
      real_append(parts, r, l, b, c)

def outs_real(fuel: Nat, part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat,
  +q: {G.part_at(parts, me) == part : Maybe<&2, G.Part>}) -> Real(parts, outs(fuel, parts, me, part, dir, f, item)):
  match fuel part:
    case 0n p:
      Unit{}
    case 1n++n Some{G.Gate{+kind, +set, +near}}:
      +up = {B.onward(me, kind, f) : B.From}
      real_through(B.third_of(f), kind, G.straight(kind, set, item), parts,
        outs(n, parts, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), dir, up, item),
        outs(n, parts, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), B.right(dir), up, item),
        outs(n, parts, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), B.left(dir), up, item),
        outs_real(n, G.part_at(parts, B.pick4(near, dir)), parts, B.pick4(near, dir), dir, up, item, {==}),
        outs_real(n, G.part_at(parts, B.pick4(near, B.right(dir))), parts, B.pick4(near, B.right(dir)), B.right(dir), up, item, {==}),
        outs_real(n, G.part_at(parts, B.pick4(near, B.left(dir))), parts, B.pick4(near, B.left(dir)), B.left(dir), up, item, {==}))
    case 1n+n None{}:
      ((q, {==}), Unit{})
    case 1n+n Some{G.Sink{+goal}}:
      ((q, {==}), Unit{})
    case 1n+n Some{G.Track{y0, y1, y2, y3, y4}}:
      ((q, {==}), Unit{})
    case 1n+n Some{G.Oven{y0, y1l, y1, y2, y3}}:
      ((q, {==}), Unit{})
    case 1n+n Some{G.Hub{y0}}:
      ((q, {==}), Unit{})
    case 1n+n Some{G.Cross{y0}}:
      ((q, {==}), Unit{})
    case 1n+n Some{G.Span{y0, y1, y2, y3, y4}}:
      ((q, {==}), Unit{})
    case 1n+n Some{G.Lifter{y0, y1k, y1g, y1, y2}}:
      ((q, {==}), Unit{})
    case 1n+n Some{G.Stack{y0, y1, y2}}:
      ((q, {==}), Unit{})
    case 1n+n Some{G.Fixed{}}:
      ((q, {==}), Unit{})

def plain_there(+parts: +List<G.Part>, +to: Maybe<&2, Nat>, +part: Maybe<&2, G.Part>,
  +q: {G.part_at(parts, to) == part : Maybe<&2, G.Part>}, +pl: M.Yes(plain(part))) -> M.Yes(plain(G.part_at(parts, to))):
  %Equal.sym(Maybe<&2, G.Part>, G.part_at(parts, to), part, q) : M.Yes(plain(_))
  pl

def takes_same(e: Door, +parts: +List<G.Part>, +cs: +List<G.Cell>, +ds: +List<G.Cell>, +item: Nat, +a: Flipped(parts, cs, ds),
  +r: Real(parts, [e])) -> {takes(cs, item, e) == takes(ds, item, e) : Bool}:
  match e:
    case Door{+to, +dir, +f, +part}:
      +o = {M.fst(Here(parts, to, part), Unit, r) : Here(parts, to, part)}
      +q = {M.fst({G.part_at(parts, to) == part : Maybe<&2, G.Part>}, M.Yes(plain(part)), o) : {G.part_at(parts, to) == part : Maybe<&2, G.Part>}}
      +pl = {M.snd({G.part_at(parts, to) == part : Maybe<&2, G.Part>}, M.Yes(plain(part)), o) : M.Yes(plain(part))}
      Equal.cong(Maybe<&2, G.Cell>, Bool, x => taker(part, x, dir, f, item), G.cell_at(cs, to), G.cell_at(ds, to),
        flipped_at(parts, cs, ds, to, a, plain_there(parts, to, part, q, pl)))

def real_head(+parts: +List<G.Part>, e: Door, +rest: +List<Door>, +r: Real(parts, Con{e, rest})) -> Real(parts, [e]):
  match e:
    case Door{+to, dir, f, +part}:
      (M.fst(Here(parts, to, part), Real(parts, rest), r), Unit{})

def real_tail(+parts: +List<G.Part>, e: Door, +rest: +List<Door>, +r: Real(parts, Con{e, rest})) -> Real(parts, rest):
  match e:
    case Door{+to, dir, f, +part}:
      M.snd(Here(parts, to, part), Real(parts, rest), r)

def any_same(es: +List<Door>, +parts: +List<G.Part>, +cs: +List<G.Cell>, +ds: +List<G.Cell>, +item: Nat, +a: Flipped(parts, cs, ds),
  +r: Real(parts, es)) -> {any(es, cs, item) == any(es, ds, item) : Bool}:
  match es:
    case Nil{}:
      {==}
    case Con{+e, +rest}:
      %takes_same(e, parts, cs, ds, item, a, real_head(parts, e, rest, r)) :
        {Bool.or(takes(cs, item, e), any(rest, cs, item)) == Bool.or(_, any(rest, ds, item)) : Bool}
      %any_same(rest, parts, cs, ds, item, a, real_tail(parts, e, rest, r)) :
        {Bool.or(takes(cs, item, e), any(rest, cs, item)) == Bool.or(takes(cs, item, e), _) : Bool}
      {==}

# ---- hand puts the item into one listed block ----

def In(+e: Door, es: +List<Door>) -> Type:
  match es:
    case Nil{}:
      Empty
    case Con{x, rest}:
      {x == e : Door} | In(e, rest)

def in_left(+e: Door, es: +List<Door>, +fs: +List<Door>, i: In(e, es)) -> In(e, List.append(&2, Door, es, fs)):
  match es:
    case Nil{}:
      Empty.absurd(In(e, fs), i)
    case Con{+x, +rest}:
      match i:
        case Inl{q}:
          Inl{q}
        case Inr{j}:
          Inr{in_left(e, rest, fs, j)}

def in_right(+e: Door, es: +List<Door>, +fs: +List<Door>, i: In(e, fs)) -> In(e, List.append(&2, Door, es, fs)):
  match es:
    case Nil{}:
      i
    case Con{+x, +rest}:
      Inr{in_right(e, rest, fs, i)}

def recell(w: G.Work, ds: +List<G.Cell>) -> G.Work:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      G.Work{ds, done, todo, sold, wrong, lost}

# The item goes into the block at the door.
def arrive(part: Maybe<&2, G.Part>, to: Maybe<&2, Nat>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, w: G.Work) -> G.Work:
  match part:
    case Some{G.Sink{+goal}}:
      G.ship(Nat.is_eq(item, goal), w)
    case o:
      G.stored(G.take(o, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), to, w)

def land(e: Door, +item: Nat, +t: B.Tick, +w: G.Work) -> G.Work:
  match e:
    case Door{+to, dir, f, part}:
      arrive(part, to, G.cell_at(G.cells_of(w), to), dir, f, item, t, w)

# out is w after some flips and one landing.
def Landing(+parts: +List<G.Part>, +t: B.Tick, +item: Nat, +es: +List<Door>, +w: G.Work, +out: G.Work) -> Type:
  &ds:+List<G.Cell> -> &e:Door -> (Flipped(parts, G.cells_of(w), ds) & (In(e, es) &
    ({takes(G.cells_of(w), item, e) == True{} : Bool} & {out == land(e, item, t, recell(w, ds)) : G.Work})))

def cells_same(w: G.Work) -> {recell(w, G.cells_of(w)) == w : G.Work}:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def cells_new(w: G.Work, -ds: +List<G.Cell>) -> {G.cells_of(recell(w, ds)) == ds : +List<G.Cell>}:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def cells_twice(w: G.Work, -ds: +List<G.Cell>, -es: +List<G.Cell>) -> {recell(recell(w, ds), es) == recell(w, es) : G.Work}:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def or_true(+a: Bool, h: {Bool.or(a, False{}) == True{} : Bool}) -> {a == True{} : Bool}:
  %or_false(a) : {_ == True{} : Bool}
  h

# A block that is no gate.
def landed(+part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work,
  +ok: Valves(parts, G.cells_of(w)), +go: {taker(part, G.cell_at(G.cells_of(w), me), dir, f, item) == True{} : Bool}) ->
    Landing(parts, t, item, [Door{me, dir, f, part}], w, arrive(part, me, G.cell_at(G.cells_of(w), me), dir, f, item, t, w)):
  (G.cells_of(w), (Door{me, dir, f, part}, (flipped_refl(parts, G.cells_of(w), ok), (Inl{{==}}, (go,
    (%Equal.sym(G.Work, recell(w, G.cells_of(w)), w, cells_same(w)) :
      {arrive(part, me, G.cell_at(G.cells_of(w), me), dir, f, item, t, w) == land(Door{me, dir, f, part}, item, t, _) : G.Work}
    {==}))))))

# The way a gate picks: one that is open, and all behind it is on the list.
def Leads(+fs: +List<Door>, +es: +List<Door>) -> Type:
  @+e:Door -> In(e, fs) -> In(e, es)

def Chosen(+p: B.Pick, +dir: Game.Rot, +f: Bool, +a: Bool, +b: Bool, +fs: +List<Door>, +rs: +List<Door>, +ls: +List<Door>, +es: +List<Door>) ->
    Type:
  &fl:Maybe<&2, Game.Rot> ->
    (({p == B.Go{dir, fl} : B.Pick} & ({f == True{} : Bool} & Leads(fs, es))) |
      (({p == B.Go{B.right(dir), fl} : B.Pick} & ({a == True{} : Bool} & Leads(rs, es))) |
        ({p == B.Go{B.left(dir), fl} : B.Pick} & ({b == True{} : Bool} & Leads(ls, es)))))

def all3(fs: +List<Door>, rs: +List<Door>, ls: +List<Door>) -> +List<Door>:
  List.append(&2, Door, fs, List.append(&2, Door, rs, ls))

def lead_f(+fs: +List<Door>, +rs: +List<Door>, +ls: +List<Door>) -> Leads(fs, all3(fs, rs, ls)):
  +e => i => in_left(e, fs, List.append(&2, Door, rs, ls), i)

def lead_r(+fs: +List<Door>, +rs: +List<Door>, +ls: +List<Door>) -> Leads(rs, all3(fs, rs, ls)):
  +e => i => in_right(e, fs, List.append(&2, Door, rs, ls), in_left(e, rs, ls, i))

def lead_l(+fs: +List<Door>, +rs: +List<Door>, +ls: +List<Door>) -> Leads(ls, all3(fs, rs, ls)):
  +e => i => in_right(e, fs, List.append(&2, Door, rs, ls), in_right(e, rs, ls, i))

def over_both(x: Bool, +dir: Game.Rot, +at: Game.Rot, +f: Bool, +fs: +List<Door>, +rs: +List<Door>, +ls: +List<Door>) ->
    Chosen(B.split(B.left(dir), True{}, B.right(dir), True{}, at, x), dir, f, True{}, True{}, fs, rs, ls, all3(fs, rs, ls)):
  match x:
    case False{}:
      (Some{at}, Inr{Inr{({==}, ({==}, lead_l(fs, rs, ls)))}})
    case True{}:
      (Some{at}, Inr{Inl{({==}, ({==}, lead_r(fs, rs, ls)))}})

def under_both(x: Bool, +dir: Game.Rot, +at: Game.Rot, +f: Bool, +fs: +List<Door>, +rs: +List<Door>, +ls: +List<Door>) ->
    Chosen(B.or_front(B.split(B.left(dir), True{}, B.right(dir), True{}, at, x), f, dir), dir, f, True{}, True{}, fs, rs, ls, all3(fs, rs, ls)):
  match x:
    case False{}:
      (Some{at}, Inr{Inr{({==}, ({==}, lead_l(fs, rs, ls)))}})
    case True{}:
      (Some{at}, Inr{Inl{({==}, ({==}, lead_r(fs, rs, ls)))}})

def sort_both(x: Bool, +dir: Game.Rot, +at: Game.Rot, +f: Bool, +fs: +List<Door>, +rs: +List<Door>, +ls: +List<Door>) ->
    Chosen(B.split(B.right(dir), True{}, B.left(dir), True{}, at, x), dir, f, True{}, True{}, fs, rs, ls, List.append(&2, Door, rs, ls)):
  match x:
    case False{}:
      (Some{at}, Inr{Inl{({==}, ({==}, +e => i => in_left(e, rs, ls, i)))}})
    case True{}:
      (Some{at}, Inr{Inr{({==}, ({==}, +e => i => in_right(e, rs, ls, i)))}})

def chosen(third: Bool, kind: B.Valve, +ahead: Bool, f: Bool, a: Bool, b: Bool, +dir: Game.Rot, +flips: B.Sides, +fs: +List<Door>,
  +rs: +List<Door>, +ls: +List<Door>,
  +go: {Bool.and(Bool.not(third), B.going(B.plan(kind, ahead, dir, f, a, b, flips))) == True{} : Bool}) ->
    Chosen(B.plan(kind, ahead, dir, f, a, b, flips), dir, f, a, b, fs, rs, ls, through(third, kind, ahead, fs, rs, ls)):
  match third kind ahead f a b:
    case True{} +k +h +f +a +b:
      Empty.absurd(Chosen(B.plan(k, h, dir, f, a, b, flips), dir, f, a, b, fs, rs, ls, Nil{}), A.false_true(go))
    case False{} B.Over{} h True{} a b:
      (None{}, Inl{({==}, ({==}, lead_f(fs, rs, ls)))})
    case False{} B.Over{} h False{} True{} True{}:
      over_both(B.bit(flips, B.back(dir)), dir, B.back(dir), False{}, fs, rs, ls)
    case False{} B.Over{} h False{} True{} False{}:
      (None{}, Inr{Inl{({==}, ({==}, lead_r(fs, rs, ls)))}})
    case False{} B.Over{} h False{} False{} True{}:
      (None{}, Inr{Inr{({==}, ({==}, lead_l(fs, rs, ls)))}})
    case False{} B.Over{} +h False{} False{} False{}:
      Empty.absurd(Chosen(B.plan(B.Over{}, h, dir, False{}, False{}, False{}, flips), dir, False{}, False{}, False{}, fs, rs, ls, all3(fs, rs, ls)), A.false_true(go))
    case False{} B.Under{} h +f True{} True{}:
      under_both(B.bit(flips, B.back(dir)), dir, B.back(dir), f, fs, rs, ls)
    case False{} B.Under{} h f True{} False{}:
      (None{}, Inr{Inl{({==}, ({==}, lead_r(fs, rs, ls)))}})
    case False{} B.Under{} h f False{} True{}:
      (None{}, Inr{Inr{({==}, ({==}, lead_l(fs, rs, ls)))}})
    case False{} B.Under{} h True{} False{} False{}:
      (None{}, Inl{({==}, ({==}, lead_f(fs, rs, ls)))})
    case False{} B.Under{} +h False{} False{} False{}:
      Empty.absurd(Chosen(B.plan(B.Under{}, h, dir, False{}, False{}, False{}, flips), dir, False{}, False{}, False{}, fs, rs, ls, all3(fs, rs, ls)), A.false_true(go))
    case False{} B.Sort{} True{} True{} a b:
      (None{}, Inl{({==}, ({==}, +e => i => i))})
    case False{} B.Sort{} True{} False{} +a +b:
      Empty.absurd(Chosen(B.plan(B.Sort{}, True{}, dir, False{}, a, b, flips), dir, False{}, a, b, fs, rs, ls, fs), A.false_true(go))
    case False{} B.Sort{} False{} +f True{} True{}:
      sort_both(B.bit(flips, dir), dir, dir, f, fs, rs, ls)
    case False{} B.Sort{} False{} f True{} False{}:
      (None{}, Inr{Inl{({==}, ({==}, +e => i => in_left(e, rs, ls, i)))}})
    case False{} B.Sort{} False{} f False{} True{}:
      (None{}, Inr{Inr{({==}, ({==}, +e => i => in_right(e, rs, ls, i)))}})
    case False{} B.Sort{} False{} +f False{} False{}:
      Empty.absurd(Chosen(B.plan(B.Sort{}, False{}, dir, f, False{}, False{}, flips), dir, f, False{}, False{}, fs, rs, ls, List.append(&2, Door, rs, ls)), A.false_true(go))
    case False{} B.Invert{} True{} True{} a b:
      (None{}, Inl{({==}, ({==}, +e => i => i))})
    case False{} B.Invert{} True{} False{} +a +b:
      Empty.absurd(Chosen(B.plan(B.Invert{}, True{}, dir, False{}, a, b, flips), dir, False{}, a, b, fs, rs, ls, fs), A.false_true(go))
    case False{} B.Invert{} False{} +f True{} True{}:
      sort_both(B.bit(flips, dir), dir, dir, f, fs, rs, ls)
    case False{} B.Invert{} False{} f True{} False{}:
      (None{}, Inr{Inl{({==}, ({==}, +e => i => in_left(e, rs, ls, i)))}})
    case False{} B.Invert{} False{} f False{} True{}:
      (None{}, Inr{Inr{({==}, ({==}, +e => i => in_right(e, rs, ls, i)))}})
    case False{} B.Invert{} False{} +f False{} False{}:
      Empty.absurd(Chosen(B.plan(B.Invert{}, False{}, dir, f, False{}, False{}, flips), dir, f, False{}, False{}, fs, rs, ls, List.append(&2, Door, rs, ls)), A.false_true(go))

def real_in(+e: Door, es: +List<Door>, +parts: +List<G.Part>, +r: Real(parts, es), i: In(e, es)) -> Real(parts, [e]):
  match es:
    case Nil{}:
      Empty.absurd(Real(parts, [e]), i)
    case Con{+x, +rest}:
      match i:
        case Inl{q}:
          %q : Real(parts, [_])
          real_head(parts, x, rest, r)
        case Inr{j}:
          real_in(e, rest, parts, real_tail(parts, x, rest, r), j)

# What flipping the gate at me does to the cells.
def Flip(+parts: +List<G.Part>, +me: Maybe<&2, Nat>, +p: B.Pick, +flips: B.Sides, +w: G.Work) -> Type:
  &ds:+List<G.Cell> -> (Flipped(parts, G.cells_of(w), ds) & {G.flip(me, p, flips, w) == recell(w, ds) : G.Work})

def flip_is(me: Maybe<&2, Nat>, fl: Maybe<&2, Game.Rot>, +parts: +List<G.Part>, +turn: Game.Rot, +flips: B.Sides, +cells: +List<G.Cell>,
  +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +ok: Valves(parts, cells),
  +g: {plain(G.part_at(parts, me)) == False{} : Bool}) ->
    Flip(parts, me, B.Go{turn, fl}, flips, G.Work{cells, done, todo, sold, wrong, lost}):
  match me fl:
    case None{} +fl:
      Empty.absurd(Flip(parts, None{}, B.Go{turn, fl}, flips, G.Work{cells, done, todo, sold, wrong, lost}), A.true_false(g))
    case Some{k} None{}:
      (cells, (flipped_refl(parts, cells, ok), {==}))
    case Some{+k} Some{+d}:
      (List.set(&2, G.Cell, cells, k, G.toggle(flips, d)), (flipped_set(parts, cells, k, flips, d, ok, g), {==}))

# hand at a gate, once the pick is known.
def hop(+n: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +near: B.Four, +dir: Game.Rot, +up: B.From, +item: Nat,
  +w: G.Work, +flips: B.Sides, +p: B.Pick) -> G.Work:
  +v = G.flip(me, p, flips, w)
  G.hand(n, parts, t, B.target(near, p), G.part_at(parts, B.target(near, p)), G.cell_at(G.cells_of(v), B.target(near, p)),
    B.heading(p, dir), up, item, v)

def in_next(+e: Door, +x: Door, +rest: +List<Door>, p: In(e, rest) & In(e, rest)) -> In(e, Con{x, rest}) & In(e, Con{x, rest}):
  (a, b) = p
  (Inr{a}, Inr{b})

def in_two(+e: Door, es: +List<Door>, i: In(e, es)) -> In(e, es) & In(e, es):
  match es:
    case Nil{}:
      Empty.absurd(In(e, Nil{}) & In(e, Nil{}), i)
    case Con{+x, +rest}:
      match i:
        case Inl{+q}:
          (Inl{q}, Inl{q})
        case Inr{j}:
          in_next(e, x, rest, in_two(e, rest, j))

def seen(+parts: +List<G.Part>, +t: B.Tick, +item: Nat, +es: +List<Door>, +cells: +List<G.Cell>, +ds: +List<G.Cell>, +es2: +List<G.Cell>,
  +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +out: G.Work, +e: Door,
  +fd: Flipped(parts, cells, ds), +f2: Flipped(parts, ds, es2), +real: Real(parts, es), i: In(e, es) & In(e, es),
  go: {takes(ds, item, e) == True{} : Bool}, q: {out == land(e, item, t, G.Work{es2, done, todo, sold, wrong, lost}) : G.Work}) ->
    Landing(parts, t, item, es, G.Work{cells, done, todo, sold, wrong, lost}, out):
  (j, k) = i
  (es2, (e, (flipped_trans(parts, cells, ds, es2, fd, f2), (j,
    (Equal.trans(Bool, takes(cells, item, e), takes(ds, item, e), True{},
      takes_same(e, parts, cells, ds, item, fd, real_in(e, es, parts, real, k)), go), q)))))

# A landing after flips is a landing, seen from the list further up.
def lift(+parts: +List<G.Part>, +t: B.Tick, +item: Nat, +fs: +List<Door>, +es: +List<Door>, +cells: +List<G.Cell>, +ds: +List<G.Cell>,
  +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +out: G.Work,
  +fd: Flipped(parts, cells, ds), +real: Real(parts, es), up: Leads(fs, es),
  l: Landing(parts, t, item, fs, G.Work{ds, done, todo, sold, wrong, lost}, out)) ->
    Landing(parts, t, item, es, G.Work{cells, done, todo, sold, wrong, lost}, out):
  (+es2, r0) = l
  (+e, r1) = r0
  (+f2, r2) = r1
  (i, r3) = r2
  (go, q) = r3
  seen(parts, t, item, es, cells, ds, es2, done, todo, sold, wrong, lost, out, e, fd, f2, real, in_two(e, es, up(e, i)), go, q)

law hand_is:
  for fuel: Nat
  for part: Maybe<&2, G.Part>
  for cell: Maybe<&2, G.Cell>
  for w: G.Work
  for +parts: +List<G.Part>
  for +t: B.Tick
  for +me: Maybe<&2, Nat>
  for +dir: Game.Rot
  for +f: B.From
  for +item: Nat
  for +ok: Valves(parts, G.cells_of(w))
  for +q: {G.part_at(parts, me) == part : Maybe<&2, G.Part>}
  for +c: {cell == G.cell_at(G.cells_of(w), me) : Maybe<&2, G.Cell>}
  for +go: {G.accepts(fuel, parts, G.cells_of(w), me, part, cell, dir, f, item) == True{} : Bool}
  Landing(parts, t, item, outs(fuel, parts, me, part, dir, f, item), w, G.hand(fuel, parts, t, me, part, cell, dir, f, item, w))

# The item leaves the gate towards d, whose block takes it (by ih, the claim one gate further).
def hopped(+n: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +near: B.Four, +dir: Game.Rot, +d: Game.Rot, +fl: Maybe<&2, Game.Rot>,
  +up: B.From, +item: Nat, +flips: B.Sides, +p: B.Pick, +cells: +List<G.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat,
  +wrong: Bool, +lost: Bool, +es: +List<Door>, +ok: Valves(parts, cells), +real: Real(parts, es),
  +pq: {p == B.Go{d, fl} : B.Pick},
  +acc: {G.accepts(n, parts, cells, B.pick4(near, d), G.part_at(parts, B.pick4(near, d)), G.cell_at(cells, B.pick4(near, d)), d, up, item) == True{} : Bool},
  leads: Leads(outs(n, parts, B.pick4(near, d), G.part_at(parts, B.pick4(near, d)), d, up, item), es),
  fp: Flip(parts, me, B.Go{d, fl}, flips, G.Work{cells, done, todo, sold, wrong, lost}),
  ih: @+ds:+List<G.Cell> -> @+vd:Valves(parts, ds) ->
    @+go:{G.accepts(n, parts, ds, B.pick4(near, d), G.part_at(parts, B.pick4(near, d)), G.cell_at(ds, B.pick4(near, d)), d, up, item) == True{} : Bool} ->
    Landing(parts, t, item, outs(n, parts, B.pick4(near, d), G.part_at(parts, B.pick4(near, d)), d, up, item),
      G.Work{ds, done, todo, sold, wrong, lost},
      G.hand(n, parts, t, B.pick4(near, d), G.part_at(parts, B.pick4(near, d)), G.cell_at(ds, B.pick4(near, d)), d, up, item,
        G.Work{ds, done, todo, sold, wrong, lost}))) ->
    Landing(parts, t, item, es, G.Work{cells, done, todo, sold, wrong, lost},
      hop(n, parts, t, me, near, dir, up, item, G.Work{cells, done, todo, sold, wrong, lost}, flips, p)):
  (+ds, r) = fp
  (+fd, fq) = r
  +to = {B.pick4(near, d) : Maybe<&2, Nat>}
  +os = {outs(n, parts, to, G.part_at(parts, to), d, up, item) : +List<Door>}
  +w0 = {G.Work{cells, done, todo, sold, wrong, lost} : G.Work}
  +w1 = {G.Work{ds, done, todo, sold, wrong, lost} : G.Work}
  +vd = {flipped_valves(parts, cells, ds, ok, fd) : Valves(parts, ds)}
  %Equal.sym(B.Pick, p, B.Go{d, fl}, pq) : Landing(parts, t, item, es, w0, hop(n, parts, t, me, near, dir, up, item, w0, flips, _))
  %Equal.sym(G.Work, G.flip(me, B.Go{d, fl}, flips, w0), w1, fq) :
    Landing(parts, t, item, es, w0, G.hand(n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(_), to), d, up, item, _))
  lift(parts, t, item, os, es, cells, ds, done, todo, sold, wrong, lost,
    G.hand(n, parts, t, to, G.part_at(parts, to), G.cell_at(ds, to), d, up, item, w1), fd, real, leads,
    ih(ds, vd,
      Equal.trans(Bool, G.accepts(n, parts, ds, to, G.part_at(parts, to), G.cell_at(ds, to), d, up, item), any(os, ds, item), True{},
        accepts_is(n, G.part_at(parts, to), G.cell_at(ds, to), parts, ds, to, d, up, item, vd, sound_at(parts, ds, to, vd), {==}),
        Equal.trans(Bool, any(os, ds, item), any(os, cells, item), True{},
          Equal.sym(Bool, any(os, cells, item), any(os, ds, item),
            any_same(os, parts, cells, ds, item, fd, outs_real(n, G.part_at(parts, to), parts, to, d, up, item, {==}))),
          Equal.trans(Bool, any(os, cells, item), G.accepts(n, parts, cells, to, G.part_at(parts, to), G.cell_at(cells, to), d, up, item), True{},
            Equal.sym(Bool, G.accepts(n, parts, cells, to, G.part_at(parts, to), G.cell_at(cells, to), d, up, item), any(os, cells, item),
              accepts_is(n, G.part_at(parts, to), G.cell_at(cells, to), parts, cells, to, d, up, item, ok, sound_at(parts, cells, to, ok), {==})),
            acc)))))

def hop_one(+n: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +near: B.Four, +dir: Game.Rot, +d: Game.Rot, +up: B.From, +item: Nat,
  +flips: B.Sides, +p: B.Pick, +cells: +List<G.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +es: +List<Door>, +ok: Valves(parts, cells), +real: Real(parts, es), +g: {plain(G.part_at(parts, me)) == False{} : Bool},
  +fl: Maybe<&2, Game.Rot>, c: ({p == B.Go{d, fl} : B.Pick} & ({G.accepts(n, parts, cells, B.pick4(near, d), G.part_at(parts, B.pick4(near, d)), G.cell_at(cells, B.pick4(near, d)), d, up, item) == True{} : Bool} & Leads(outs(n, parts, B.pick4(near, d), G.part_at(parts, B.pick4(near, d)), d, up, item), es))),
  ih: @+ds:+List<G.Cell> -> @+vd:Valves(parts, ds) ->
    @+go:{G.accepts(n, parts, ds, B.pick4(near, d), G.part_at(parts, B.pick4(near, d)), G.cell_at(ds, B.pick4(near, d)), d, up, item) == True{} : Bool} ->
    Landing(parts, t, item, outs(n, parts, B.pick4(near, d), G.part_at(parts, B.pick4(near, d)), d, up, item), G.Work{ds, done, todo, sold, wrong, lost},
      G.hand(n, parts, t, B.pick4(near, d), G.part_at(parts, B.pick4(near, d)), G.cell_at(ds, B.pick4(near, d)), d, up, item,
        G.Work{ds, done, todo, sold, wrong, lost}))) ->
    Landing(parts, t, item, es, G.Work{cells, done, todo, sold, wrong, lost},
      hop(n, parts, t, me, near, dir, up, item, G.Work{cells, done, todo, sold, wrong, lost}, flips, p)):
  (pq, r) = c
  (acc, leads) = r
  hopped(n, parts, t, me, near, dir, d, fl, up, item, flips, p, cells, done, todo, sold, wrong, lost, es, ok, real, pq, acc, leads,
    flip_is(me, fl, parts, d, flips, cells, done, todo, sold, wrong, lost, ok, g), ih)

def hop_case(+n: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +near: B.Four, +dir: Game.Rot, +up: B.From, +item: Nat,
  +flips: B.Sides, +p: B.Pick, +cells: +List<G.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +es: +List<Door>, +ok: Valves(parts, cells), +real: Real(parts, es), +g: {plain(G.part_at(parts, me)) == False{} : Bool},
  +fl: Maybe<&2, Game.Rot>, c: ({p == B.Go{dir, fl} : B.Pick} & ({G.accepts(n, parts, cells, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(cells, B.pick4(near, dir)), dir, up, item) == True{} : Bool} & Leads(outs(n, parts, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), dir, up, item), es))) | (({p == B.Go{B.right(dir), fl} : B.Pick} & ({G.accepts(n, parts, cells, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), up, item) == True{} : Bool} & Leads(outs(n, parts, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), B.right(dir), up, item), es))) | ({p == B.Go{B.left(dir), fl} : B.Pick} & ({G.accepts(n, parts, cells, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), up, item) == True{} : Bool} & Leads(outs(n, parts, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), B.left(dir), up, item), es)))),
  ihf: @+ds:+List<G.Cell> -> @+vd:Valves(parts, ds) ->
    @+go:{G.accepts(n, parts, ds, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(ds, B.pick4(near, dir)), dir, up, item) == True{} : Bool} ->
    Landing(parts, t, item, outs(n, parts, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), dir, up, item), G.Work{ds, done, todo, sold, wrong, lost},
      G.hand(n, parts, t, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(ds, B.pick4(near, dir)), dir, up, item,
        G.Work{ds, done, todo, sold, wrong, lost})),
  ihr: @+ds:+List<G.Cell> -> @+vd:Valves(parts, ds) ->
    @+go:{G.accepts(n, parts, ds, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(ds, B.pick4(near, B.right(dir))), B.right(dir), up, item) == True{} : Bool} ->
    Landing(parts, t, item, outs(n, parts, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), B.right(dir), up, item), G.Work{ds, done, todo, sold, wrong, lost},
      G.hand(n, parts, t, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(ds, B.pick4(near, B.right(dir))), B.right(dir), up, item,
        G.Work{ds, done, todo, sold, wrong, lost})),
  ihl: @+ds:+List<G.Cell> -> @+vd:Valves(parts, ds) ->
    @+go:{G.accepts(n, parts, ds, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(ds, B.pick4(near, B.left(dir))), B.left(dir), up, item) == True{} : Bool} ->
    Landing(parts, t, item, outs(n, parts, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), B.left(dir), up, item), G.Work{ds, done, todo, sold, wrong, lost},
      G.hand(n, parts, t, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(ds, B.pick4(near, B.left(dir))), B.left(dir), up, item,
        G.Work{ds, done, todo, sold, wrong, lost}))) ->
    Landing(parts, t, item, es, G.Work{cells, done, todo, sold, wrong, lost},
      hop(n, parts, t, me, near, dir, up, item, G.Work{cells, done, todo, sold, wrong, lost}, flips, p)):
  match c:
    case Inl{x}:
      hop_one(n, parts, t, me, near, dir, dir, up, item, flips, p, cells, done, todo, sold, wrong, lost, es, ok, real, g, fl, x, ihf)
    case Inr{Inl{x}}:
      hop_one(n, parts, t, me, near, dir, B.right(dir), up, item, flips, p, cells, done, todo, sold, wrong, lost, es, ok, real, g, fl, x, ihr)
    case Inr{Inr{x}}:
      hop_one(n, parts, t, me, near, dir, B.left(dir), up, item, flips, p, cells, done, todo, sold, wrong, lost, es, ok, real, g, fl, x, ihl)

def hop_any(+n: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +near: B.Four, +dir: Game.Rot, +up: B.From, +item: Nat,
  +flips: B.Sides, +p: B.Pick, +cells: +List<G.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +es: +List<Door>, +ok: Valves(parts, cells), +real: Real(parts, es), +g: {plain(G.part_at(parts, me)) == False{} : Bool},
  ch: Chosen(p, dir, G.accepts(n, parts, cells, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(cells, B.pick4(near, dir)), dir, up, item), G.accepts(n, parts, cells, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), up, item), G.accepts(n, parts, cells, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), up, item), outs(n, parts, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), dir, up, item), outs(n, parts, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), B.right(dir), up, item), outs(n, parts, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), B.left(dir), up, item), es),
  ihf: @+ds:+List<G.Cell> -> @+vd:Valves(parts, ds) ->
    @+go:{G.accepts(n, parts, ds, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(ds, B.pick4(near, dir)), dir, up, item) == True{} : Bool} ->
    Landing(parts, t, item, outs(n, parts, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), dir, up, item), G.Work{ds, done, todo, sold, wrong, lost},
      G.hand(n, parts, t, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(ds, B.pick4(near, dir)), dir, up, item,
        G.Work{ds, done, todo, sold, wrong, lost})),
  ihr: @+ds:+List<G.Cell> -> @+vd:Valves(parts, ds) ->
    @+go:{G.accepts(n, parts, ds, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(ds, B.pick4(near, B.right(dir))), B.right(dir), up, item) == True{} : Bool} ->
    Landing(parts, t, item, outs(n, parts, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), B.right(dir), up, item), G.Work{ds, done, todo, sold, wrong, lost},
      G.hand(n, parts, t, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(ds, B.pick4(near, B.right(dir))), B.right(dir), up, item,
        G.Work{ds, done, todo, sold, wrong, lost})),
  ihl: @+ds:+List<G.Cell> -> @+vd:Valves(parts, ds) ->
    @+go:{G.accepts(n, parts, ds, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(ds, B.pick4(near, B.left(dir))), B.left(dir), up, item) == True{} : Bool} ->
    Landing(parts, t, item, outs(n, parts, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), B.left(dir), up, item), G.Work{ds, done, todo, sold, wrong, lost},
      G.hand(n, parts, t, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(ds, B.pick4(near, B.left(dir))), B.left(dir), up, item,
        G.Work{ds, done, todo, sold, wrong, lost}))) ->
    Landing(parts, t, item, es, G.Work{cells, done, todo, sold, wrong, lost},
      hop(n, parts, t, me, near, dir, up, item, G.Work{cells, done, todo, sold, wrong, lost}, flips, p)):
  (+fl, c) = ch
  hop_case(n, parts, t, me, near, dir, up, item, flips, p, cells, done, todo, sold, wrong, lost, es, ok, real, g, fl, c, ihf, ihr, ihl)

def gate_there(+parts: +List<G.Part>, +me: Maybe<&2, Nat>, +kind: B.Valve, +set: Maybe<&2, Nat>, +near: B.Four,
  q: {G.part_at(parts, me) == Some{G.Gate{kind, set, near}} : Maybe<&2, G.Part>}) -> {plain(G.part_at(parts, me)) == False{} : Bool}:
  %Equal.sym(Maybe<&2, G.Part>, G.part_at(parts, me), Some{G.Gate{kind, set, near}}, q) : {plain(_) == False{} : Bool}
  {==}

# At a block that is no gate.
def hand_end(+n: Nat, +part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +dir: Game.Rot,
  +f: B.From, +item: Nat, +w: G.Work, +ok: Valves(parts, G.cells_of(w)), +c: {cell == G.cell_at(G.cells_of(w), me) : Maybe<&2, G.Cell>},
  +go: {taker(part, cell, dir, f, item) == True{} : Bool}) ->
    Landing(parts, t, item, [Door{me, dir, f, part}], w, arrive(part, me, cell, dir, f, item, t, w)):
  %Equal.sym(Maybe<&2, G.Cell>, cell, G.cell_at(G.cells_of(w), me), c) : Landing(parts, t, item, [Door{me, dir, f, part}], w, arrive(part, me, _, dir, f, item, t, w))
  landed(part, parts, t, me, dir, f, item, w, ok,
    (%c : {taker(part, _, dir, f, item) == True{} : Bool}
     go))

def hand_is(fuel, part, cell, w, parts, t, me, dir, f, item, ok, q, c, go):
  match fuel part cell w:
    case 0n +p +x +w:
      Empty.absurd(Landing(parts, t, item, Nil{}, w, G.hand(0n, parts, t, me, p, x, dir, f, item, w)), A.false_true(go))
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Flips{+e, +no, +we, +so}} G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      +up = {B.onward(me, kind, f) : B.From}
      +flips = {B.Sides{e, no, we, so} : B.Sides}
      +st = {G.straight(kind, set, item) : Bool}
      hop_any(n, parts, t, me, near, dir, up, item, flips, B.plan(kind, st, dir, G.accepts(n, parts, cells, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(cells, B.pick4(near, dir)), dir, up, item), G.accepts(n, parts, cells, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), up, item), G.accepts(n, parts, cells, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), up, item), flips),
        cells, done, todo, sold, wrong, lost, outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), ok,
        outs_real(1n+n, Some{G.Gate{kind, set, near}}, parts, me, dir, f, item, q), gate_there(parts, me, kind, set, near, q),
        chosen(B.third_of(f), kind, st, G.accepts(n, parts, cells, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(cells, B.pick4(near, dir)), dir, up, item), G.accepts(n, parts, cells, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), up, item), G.accepts(n, parts, cells, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), up, item), dir, flips, outs(n, parts, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), dir, up, item), outs(n, parts, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), B.right(dir), up, item), outs(n, parts, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), B.left(dir), up, item), go),
        +ds => +vd => +gg => hand_is(n, G.part_at(parts, B.pick4(near, dir)), G.cell_at(ds, B.pick4(near, dir)), G.Work{ds, done, todo, sold, wrong, lost},
            parts, t, B.pick4(near, dir), dir, up, item, vd, {==}, {==}, gg),
        +ds => +vd => +gg => hand_is(n, G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(ds, B.pick4(near, B.right(dir))), G.Work{ds, done, todo, sold, wrong, lost},
            parts, t, B.pick4(near, B.right(dir)), B.right(dir), up, item, vd, {==}, {==}, gg),
        +ds => +vd => +gg => hand_is(n, G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(ds, B.pick4(near, B.left(dir))), G.Work{ds, done, todo, sold, wrong, lost},
            parts, t, B.pick4(near, B.left(dir)), B.left(dir), up, item, vd, {==}, {==}, gg))
    case 1n++n Some{G.Gate{+kind, +set, +near}} None{} +w:
      Empty.absurd(Landing(parts, t, item, outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), w, G.hand(1n+n, parts, t, me, Some{G.Gate{kind, set, near}}, None{}, dir, f, item, w)), A.false_true(go))
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Belt{+y0, +y1, +y2}} +w:
      Empty.absurd(Landing(parts, t, item, outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), w, G.hand(1n+n, parts, t, me, Some{G.Gate{kind, set, near}}, Some{G.Belt{y0, y1, y2}}, dir, f, item, w)), A.false_true(go))
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Craft{+y0, +y1, +y3, +y4}} +w:
      Empty.absurd(Landing(parts, t, item, outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), w, G.hand(1n+n, parts, t, me, Some{G.Gate{kind, set, near}}, Some{G.Craft{y0, y1, y3, y4}}, dir, f, item, w)), A.false_true(go))
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Held{+y0, +y1, +y2, +y3, +y4}} +w:
      Empty.absurd(Landing(parts, t, item, outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), w, G.hand(1n+n, parts, t, me, Some{G.Gate{kind, set, near}}, Some{G.Held{y0, y1, y2, y3, y4}}, dir, f, item, w)), A.false_true(go))
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Lanes{+y0, +y1, +y2, +y3, +y4}} +w:
      Empty.absurd(Landing(parts, t, item, outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), w, G.hand(1n+n, parts, t, me, Some{G.Gate{kind, set, near}}, Some{G.Lanes{y0, y1, y2, y3, y4}}, dir, f, item, w)), A.false_true(go))
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Stock{+y0, +y3, +y4, +y5, +y6, +y7}} +w:
      Empty.absurd(Landing(parts, t, item, outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), w, G.hand(1n+n, parts, t, me, Some{G.Gate{kind, set, near}}, Some{G.Stock{y0, y3, y4, y5, y6, y7}}, dir, f, item, w)), A.false_true(go))
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Lift{+y0, +y1, +y2}} +w:
      Empty.absurd(Landing(parts, t, item, outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), w, G.hand(1n+n, parts, t, me, Some{G.Gate{kind, set, near}}, Some{G.Lift{y0, y1, y2}}, dir, f, item, w)), A.false_true(go))
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Tray{+y0, +y1, +y2, +y3, +y4, +y5}} +w:
      Empty.absurd(Landing(parts, t, item, outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), w, G.hand(1n+n, parts, t, me, Some{G.Gate{kind, set, near}}, Some{G.Tray{y0, y1, y2, y3, y4, y5}}, dir, f, item, w)), A.false_true(go))
    case 1n++n Some{G.Gate{+kind, +set, +near}} Some{G.Still{}} +w:
      Empty.absurd(Landing(parts, t, item, outs(1n+n, parts, me, Some{G.Gate{kind, set, near}}, dir, f, item), w, G.hand(1n+n, parts, t, me, Some{G.Gate{kind, set, near}}, Some{G.Still{}}, dir, f, item, w)), A.false_true(go))
    case 1n++n Some{G.Sink{+goal}} +x +w:
      hand_end(n, Some{G.Sink{goal}}, x, parts, t, me, dir, f, item, w, ok, c, go)
    case 1n++n Some{G.Track{+y0, +y1, +y2, +y3, +y4}} +x +w:
      hand_end(n, Some{G.Track{y0, y1, y2, y3, y4}}, x, parts, t, me, dir, f, item, w, ok, c, go)
    case 1n++n Some{G.Oven{+y0, +y1l, +y1, +y2, +y3}} +x +w:
      hand_end(n, Some{G.Oven{y0, y1l, y1, y2, y3}}, x, parts, t, me, dir, f, item, w, ok, c, go)
    case 1n++n Some{G.Hub{+y0}} +x +w:
      hand_end(n, Some{G.Hub{y0}}, x, parts, t, me, dir, f, item, w, ok, c, go)
    case 1n++n Some{G.Cross{+y0}} +x +w:
      hand_end(n, Some{G.Cross{y0}}, x, parts, t, me, dir, f, item, w, ok, c, go)
    case 1n++n Some{G.Span{+y0, +y1, +y2, +y3, +y4}} +x +w:
      hand_end(n, Some{G.Span{y0, y1, y2, y3, y4}}, x, parts, t, me, dir, f, item, w, ok, c, go)
    case 1n++n Some{G.Lifter{+y0, +y1k, +y1g, +y1, +y2}} +x +w:
      hand_end(n, Some{G.Lifter{y0, y1k, y1g, y1, y2}}, x, parts, t, me, dir, f, item, w, ok, c, go)
    case 1n++n Some{G.Stack{+y0, +y1, +y2}} +x +w:
      hand_end(n, Some{G.Stack{y0, y1, y2}}, x, parts, t, me, dir, f, item, w, ok, c, go)
    case 1n++n Some{G.Fixed{}} +x +w:
      hand_end(n, Some{G.Fixed{}}, x, parts, t, me, dir, f, item, w, ok, c, go)
    case 1n++n None{} +x +w:
      hand_end(n, None{}, x, parts, t, me, dir, f, item, w, ok, c, go)

# ---- Giving ----

# give is refused if nothing listed takes the item, and else a landing.
def Given(+parts: +List<G.Part>, +t: B.Tick, +item: Nat, +es: +List<Door>, +w: G.Work, +got: Maybe<&2, G.Work>) -> Type:
  ({got == None{} : Maybe<&2, G.Work>} & {any(es, G.cells_of(w), item) == False{} : Bool}) |
    (&v:G.Work -> ({got == Some{v} : Maybe<&2, G.Work>} & Landing(parts, t, item, es, w, v)))

def sent_is(ok: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work,
  +v: Valves(parts, G.cells_of(w)),
  +a: {G.accepts(3n, parts, G.cells_of(w), to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item) == ok : Bool}) ->
    Given(parts, t, item, outs(3n, parts, to, G.part_at(parts, to), dir, f, item), w, G.sent(ok, parts, t, to, dir, f, item, w)):
  match ok:
    case True{}:
      Inr{(G.hand(3n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item, w), ({==},
        hand_is(3n, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), w, parts, t, to, dir, f, item, v, {==}, {==}, a)))}
    case False{}:
      Inl{({==}, (%accepts_is(3n, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), parts, G.cells_of(w), to, dir, f, item, v,
          sound_at(parts, G.cells_of(w), to, v), {==}) : {_ == False{} : Bool}
        a))}

law give_is:
  for +parts: +List<G.Part>
  for +t: B.Tick
  for +to: Maybe<&2, Nat>
  for +dir: Game.Rot
  for +f: B.From
  for +item: Nat
  for +w: G.Work
  for +v: Valves(parts, G.cells_of(w))
  Given(parts, t, item, outs(3n, parts, to, G.part_at(parts, to), dir, f, item), w, G.give(parts, t, to, dir, f, item, w))

def give_is(parts, t, to, dir, f, item, w, v):
  sent_is(G.accepts(3n, parts, G.cells_of(w), to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item),
    parts, t, to, dir, f, item, w, v, {==})

# ---- Offering one item to the neighbours in turn ----

def would(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +item: Nat, w: B.Way) -> Bool:
  match w:
    case B.Way{+to, +dir}:
      G.accepts(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), dir, f, item)

def if_so(b: Bool, item: Nat) -> Maybe<&2, Nat>:
  match b:
    case True{}:
      Some{item}
    case False{}:
      None{}

# An item offered alone.
def one_first(a: Bool, +item: Nat) -> {G.first_taken(a, item, u => None{}) == if_so(a, item) : Maybe<&2, Nat>}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def wants_is(+item: Nat, way: B.Way, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From) ->
    {G.wants(parts, cells, f, G.only(item, None{}), way) == if_so(would(parts, cells, f, item, way), item) : Maybe<&2, Nat>}:
  match way:
    case B.Way{+to, Game.East{}}:
      one_first(would(parts, cells, f, item, B.Way{to, Game.East{}}), item)
    case B.Way{+to, Game.North{}}:
      one_first(would(parts, cells, f, item, B.Way{to, Game.North{}}), item)
    case B.Way{+to, Game.West{}}:
      one_first(would(parts, cells, f, item, B.Way{to, Game.West{}}), item)
    case B.Way{+to, Game.South{}}:
      one_first(would(parts, cells, f, item, B.Way{to, Game.South{}}), item)

def Near(+w: B.Way, ways: +List<B.Way>) -> Type:
  match ways:
    case Nil{}:
      Empty
    case Con{x, rest}:
      {x == w : B.Way} | Near(w, rest)

def turned(+k: Nat, +turn: Nat, +late: Bool) -> Bool:
  Bool.not(Bool.xor(Nat.is_le(turn, k), late))

def Dry(asked: Bool, yes: Bool) -> Data:
  match asked:
    case True{}:
      {yes == False{} : Bool}
    case False{}:
      Unit

# All neighbours that were asked refuse.
def Refused(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +item: Nat) -> Data:
  match ways:
    case Nil{}:
      Unit
    case Con{w, rest}:
      M.Both(Dry(turned(k, turn, late), would(parts, cells, f, item, w)), Refused(rest, 1n+k, turn, late, parts, cells, f, item))

def Seek(+ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +item: Nat,
  got: Maybe<&2, G.Found>) -> Type:
  match got:
    case None{}:
      Refused(ways, k, turn, late, parts, cells, f, item)
    case Some{G.Found{j, +to, +dir, i}}:
      {i == item : Nat} & ({would(parts, cells, f, item, B.Way{to, dir}) == True{} : Bool} & Near(B.Way{to, dir}, ways))

def seek_more(got: Maybe<&2, G.Found>, +w: B.Way, +rest: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>,
  +f: B.From, +item: Nat, +dry: Dry(turned(k, turn, late), would(parts, cells, f, item, w)),
  s: Seek(rest, 1n+k, turn, late, parts, cells, f, item, got)) -> Seek(Con{w, rest}, k, turn, late, parts, cells, f, item, got):
  match got:
    case None{}:
      (dry, s)
    case Some{G.Found{j, to, dir, i}}:
      (a, r) = s
      (b, n) = r
      (a, (b, Inr{n}))

def asked_for(asked: Bool, yes: Bool, item: Nat) -> Maybe<&2, Nat>:
  match asked:
    case True{}:
      if_so(yes, item)
    case False{}:
      None{}

def due_is(now: Bool, +w: B.Way, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +item: Nat) ->
    {G.due(now, parts, cells, f, G.only(item, None{}), w) == asked_for(now, would(parts, cells, f, item, w), item) : Maybe<&2, Nat>}:
  match now:
    case True{}:
      wants_is(item, w, parts, cells, f)
    case False{}:
      {==}

# One neighbour: asked says whether it is its turn, yes what it answers.
def seek_one(asked: Bool, yes: Bool, w: B.Way, +rest: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>,
  +f: B.From, +item: Nat, +ea: {turned(k, turn, late) == asked : Bool}, +ey: {would(parts, cells, f, item, w) == yes : Bool},
  s: Seek(rest, 1n+k, turn, late, parts, cells, f, item, G.seek(rest, 1n+k, turn, late, parts, cells, f, G.only(item, None{})))) ->
    Seek(Con{w, rest}, k, turn, late, parts, cells, f, item,
      G.found(asked_for(asked, yes, item), w, k, u => G.seek(rest, 1n+k, turn, late, parts, cells, f, G.only(item, None{})))):
  match asked yes w:
    case True{} True{} B.Way{+to, +dir}:
      ({==}, (ey, Inl{{==}}))
    case True{} False{} +w:
      seek_more(G.seek(rest, 1n+k, turn, late, parts, cells, f, G.only(item, None{})), w, rest, k, turn, late, parts, cells, f, item,
        (%Equal.sym(Bool, turned(k, turn, late), True{}, ea) : Dry(_, would(parts, cells, f, item, w))
          ey), s)
    case False{} y +w:
      seek_more(G.seek(rest, 1n+k, turn, late, parts, cells, f, G.only(item, None{})), w, rest, k, turn, late, parts, cells, f, item,
        (%Equal.sym(Bool, turned(k, turn, late), False{}, ea) : Dry(_, would(parts, cells, f, item, w))
          Unit{}), s)

def seek_is(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +item: Nat) ->
    Seek(ways, k, turn, late, parts, cells, f, item, G.seek(ways, k, turn, late, parts, cells, f, G.only(item, None{}))):
  match ways:
    case Nil{}:
      Unit{}
    case Con{+w, +rest}:
      %Equal.sym(Maybe<&2, Nat>, G.due(turned(k, turn, late), parts, cells, f, G.only(item, None{}), w),
        asked_for(turned(k, turn, late), would(parts, cells, f, item, w), item), due_is(turned(k, turn, late), w, parts, cells, f, item)) :
        Seek(Con{w, rest}, k, turn, late, parts, cells, f, item,
          G.found(_, w, k, u => G.seek(rest, 1n+k, turn, late, parts, cells, f, G.only(item, None{}))))
      seek_one(turned(k, turn, late), would(parts, cells, f, item, w), w, rest, k, turn, late, parts, cells, f, item, {==}, {==},
        seek_is(rest, 1n+k, turn, late, parts, cells, f, item))

# Nobody takes it.
def Nobody(ways: +List<B.Way>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +item: Nat) -> Data:
  match ways:
    case Nil{}:
      Unit
    case Con{w, rest}:
      M.Both({would(parts, cells, f, item, w) == False{} : Bool}, Nobody(rest, parts, cells, f, item))

def dry_both(le: Bool, +yes: Bool, +a: Dry(Bool.not(Bool.xor(le, True{})), yes), +b: Dry(Bool.not(Bool.xor(le, False{})), yes)) ->
    {yes == False{} : Bool}:
  match le:
    case True{}:
      a
    case False{}:
      b

def nobody(ways: +List<B.Way>, +k: Nat, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +item: Nat,
  +a: Refused(ways, k, turn, True{}, parts, cells, f, item), +b: Refused(ways, k, turn, False{}, parts, cells, f, item)) ->
    Nobody(ways, parts, cells, f, item):
  match ways:
    case Nil{}:
      Unit{}
    case Con{+w, +rest}:
      +y = {would(parts, cells, f, item, w) : Bool}
      (dry_both(Nat.is_le(turn, k), y,
          M.fst(Dry(turned(k, turn, True{}), y), Refused(rest, 1n+k, turn, True{}, parts, cells, f, item), a),
          M.fst(Dry(turned(k, turn, False{}), y), Refused(rest, 1n+k, turn, False{}, parts, cells, f, item), b)),
        nobody(rest, 1n+k, turn, parts, cells, f, item,
          M.snd(Dry(turned(k, turn, True{}), y), Refused(rest, 1n+k, turn, True{}, parts, cells, f, item), a),
          M.snd(Dry(turned(k, turn, False{}), y), Refused(rest, 1n+k, turn, False{}, parts, cells, f, item), b)))

def Scan(+ways: +List<B.Way>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +item: Nat, got: Maybe<&2, G.Found>) -> Type:
  match got:
    case None{}:
      Nobody(ways, parts, cells, f, item)
    case Some{G.Found{j, +to, +dir, i}}:
      {i == item : Nat} & ({would(parts, cells, f, item, B.Way{to, dir}) == True{} : Bool} & Near(B.Way{to, dir}, ways))

def scan_early(got: Maybe<&2, G.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +item: Nat,
  +a: Refused(ways, 0n, turn, True{}, parts, cells, f, item), s: Seek(ways, 0n, turn, False{}, parts, cells, f, item, got)) ->
    Scan(ways, parts, cells, f, item, got):
  match got:
    case None{}:
      nobody(ways, 0n, turn, parts, cells, f, item, a, s)
    case Some{G.Found{j, to, dir, i}}:
      s

def scan_go(got: Maybe<&2, G.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +item: Nat,
  s: Seek(ways, 0n, turn, True{}, parts, cells, f, item, got)) ->
    Scan(ways, parts, cells, f, item, G.or_early(got, ways, turn, parts, cells, f, G.only(item, None{}))):
  match got:
    case None{}:
      scan_early(G.seek(ways, 0n, turn, False{}, parts, cells, f, G.only(item, None{})), ways, turn, parts, cells, f, item, s,
        seek_is(ways, 0n, turn, False{}, parts, cells, f, item))
    case Some{G.Found{j, to, dir, i}}:
      s

law scan_is:
  for +ways: +List<B.Way>
  for +turn: Nat
  for +parts: +List<G.Part>
  for +cells: +List<G.Cell>
  for +f: B.From
  for +item: Nat
  Scan(ways, parts, cells, f, item, G.scan(ways, turn, parts, cells, f, G.only(item, None{})))

def scan_is(ways, turn, parts, cells, f, item):
  scan_go(G.seek(ways, 0n, turn, True{}, parts, cells, f, G.only(item, None{})), ways, turn, parts, cells, f, item,
    seek_is(ways, 0n, turn, True{}, parts, cells, f, item))

# Where the item can end that is given to a neighbour.
def beyond(+parts: +List<G.Part>, +f: B.From, +item: Nat, w: B.Way) -> +List<Door>:
  match w:
    case B.Way{+to, dir}:
      outs(3n, parts, Some{to}, List.get(&2, G.Part, parts, to), dir, f, item)

# unload: nobody takes it, or it lands beyond one neighbour.
def Unloaded(+near: +List<B.Way>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +item: Nat, +w: G.Work, +got: Maybe<&2, G.Sent>) -> Type:
  ({got == None{} : Maybe<&2, G.Sent>} & Nobody(near, parts, G.cells_of(w), f, item)) |
    (&k:Nat -> &v:G.Work -> &y:B.Way -> ({got == Some{G.Sent{k, item, v}} : Maybe<&2, G.Sent>} &
      (Near(y, near) & Landing(parts, t, item, beyond(parts, f, item, y), w, v))))

def emitted(+near: +List<B.Way>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +item: Nat, +w: G.Work,
  +v: Valves(parts, G.cells_of(w)), +j: Nat, +to: Nat, +dir: Game.Rot, +i: Nat, +q: {i == item : Nat},
  +go: {would(parts, G.cells_of(w), f, item, B.Way{to, dir}) == True{} : Bool}, n: Near(B.Way{to, dir}, near)) ->
    Unloaded(near, parts, t, f, item, w, G.emit(Some{G.Found{j, to, dir, i}}, parts, t, f, w)):
  %Equal.sym(Nat, i, item, q) : Unloaded(near, parts, t, f, item, w, G.emit(Some{G.Found{j, to, dir, _}}, parts, t, f, w))
  Inr{(1n+j, (G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w),
    (B.Way{to, dir}, ({==}, (n,
      hand_is(3n, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), w, parts, t, Some{to}, dir, f, item, v, {==}, {==}, go))))))}

def emit_is(got: Maybe<&2, G.Found>, +near: +List<B.Way>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +item: Nat, +w: G.Work,
  +v: Valves(parts, G.cells_of(w)), s: Scan(near, parts, G.cells_of(w), f, item, got)) ->
    Unloaded(near, parts, t, f, item, w, G.emit(got, parts, t, f, w)):
  match got:
    case None{}:
      Inl{({==}, s)}
    case Some{G.Found{+j, +to, +dir, +i}}:
      (q, r) = s
      (go, n) = r
      emitted(near, parts, t, f, item, w, v, j, to, dir, i, q, go, n)

law unload_is:
  for +parts: +List<G.Part>
  for +t: B.Tick
  for +me: Nat
  for +near: +List<B.Way>
  for +turn: Nat
  for +item: Nat
  for +w: G.Work
  for +v: Valves(parts, G.cells_of(w))
  Unloaded(near, parts, t, B.plain(me), item, w, G.unload(parts, t, me, near, turn, G.only(item, None{}), w))

def unload_is(parts, t, me, near, turn, item, w, v):
  emit_is(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), G.only(item, None{})), near, parts, t, B.plain(me), item, w, v,
    scan_is(near, turn, parts, G.cells_of(w), B.plain(me), item))
