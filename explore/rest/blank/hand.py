"""The laws that make.py can't write by following a function's cases. North: forget the bit for north, not the one for east."""
import sys
NORTH = 'north' in sys.argv
PART = {'Track': 5, 'Oven': 4, 'Hub': 1, 'Cross': 1, 'Span': 5, 'Lifter': 3, 'Stack': 3, 'Fixed': 0}
CELL = {'Belt': 3, 'Smelt': 5, 'Held': 7, 'Lanes': 5, 'Stock': 8, 'Lift': 3, 'Tray': 6, 'Still': 0}
con = lambda c, n: f'B.{c}{{{", ".join(f"+a{i}" for i in range(n))}}}'
plain = lambda c, n: con(c, n).replace('+', '')
EP, EC = 'eL_Part(parts)', 'eL_Cell'
SIDES = 'B.Sides{e, False{}, w, s}' if NORTH else 'B.Sides{False{}, n, w, s}'
def side(p, cells, to, dr, f, new):
    ps, cs = (EP, f'{EC}({cells})') if new else ('parts', cells)
    return f'B.accepts({p}, {ps}, {cs}, {to}, B.part_at({ps}, {to}), B.cell_at({cs}, {to}), {dr}, {f}, item)'
DIRS = ['dir', 'B.right(dir)', 'B.left(dir)']; ON = 'B.onward(me, kind, f)'

FIRST = '''# A gate that lets everything through, whatever item it stores.
def set_of(kind: B.Valve, set: Maybe<&2, M.Item>) -> Maybe<&2, M.Item>:
  match kind:
    case B.Sort{}:
      set
    case B.Invert{}:
      set
    case B.Over{}:
      None{}
    case B.Under{}:
      None{}

def e_Part(x: B.Part) -> B.Part:
  match x:
    case B.Gate{+kind, item, near}:
      B.Gate{kind, set_of(kind, item), near}
''' + ''.join(f'    case {plain(c, n)}:\n      {plain(c, n)}\n' for c, n in {**PART, 'Sink': 0}.items()) + '''
def e_Cell(x: B.Cell) -> B.Cell:
  match x:
    case B.Flips{e, n, w, s}:
      @CUT
''' + ''.join(f'    case {plain(c, n)}:\n      {plain(c, n)}\n' for c, n in CELL.items()) + '''
def walled(e: M.Exit) -> Bool:
  match e:
    case M.Wall{}:
      True{}
    case o:
      False{}

# Nothing but a bridge can hand an item, moving in dir, to such a block: none, one that takes nothing, a bridge without a link, or a
# conveyor that comes the other way.
def dull(part: Maybe<&2, B.Part>, +dir: Game.Rot) -> Bool:
  match part:
    case None{}:
      True{}
    case Some{B.Fixed{}}:
      True{}
    case Some{B.Lifter{a, b, c}}:
      True{}
    case Some{B.Span{a, b, None{}, c, d}}:
      True{}
    case Some{B.Track{a, b, rot, c, d}}:
      walled(M.meet(0n, dir, rot))
    case o:
      False{}

def four_ok(+parts: +List<B.Part>, near: B.Four) -> Bool:
  match near:
    case B.Four{e, n, w, s}:
      dull(B.part_at(parts, @P), Game.@DP{}) || dull(B.part_at(parts, @Q), Game.@DQ{})

def part_ok(+parts: +List<B.Part>, x: B.Part) -> Bool:
  match x:
    case B.Gate{kind, item, near}:
      four_ok(parts, near)
''' + ''.join(f'    case {plain(c, n)}:\n      True{{}}\n' for c, n in {**PART, 'Sink': 0}.items()) + '''
def got_ok(+parts: +List<B.Part>, m: Maybe<&2, B.Part>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{x}:
      part_ok(parts, x)

def each_ok(+parts: +List<B.Part>, xs: +List<B.Part>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      part_ok(parts, x) && each_ok(parts, r)

# @WHERE of each gate and sorter stands a dull block.
def even(+parts: +List<B.Part>) -> Bool:
  each_ok(parts, parts)

def even_plant(m: B.Plant) -> Bool:
  match m:
    case B.Plant{parts, feeds}:
      even(parts)

def ok_in(+parts: +List<B.Part>, xs: +List<B.Part>, k: Nat, h: M.Yes(each_ok(parts, xs))) -> M.Yes(got_ok(parts, List.get(&2, B.Part, xs, k))):
  match xs k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+p:
      {==}
    case Con{+x, +r} 0n:
      M.left(part_ok(parts, x), each_ok(parts, r), h)
    case Con{+x, +r} 1n+p:
      ok_in(parts, r, p, M.right(part_ok(parts, x), each_ok(parts, r), h))

def ok_get(+parts: +List<B.Part>, k: Nat, h: M.Yes(even(parts))) -> M.Yes(got_ok(parts, List.get(&2, B.Part, parts, k))):
  ok_in(parts, parts, k, h)

def ok_at(+parts: +List<B.Part>, me: Maybe<&2, Nat>, h: M.Yes(even(parts))) -> M.Yes(got_ok(parts, B.part_at(parts, me))):
  match me:
    case None{}:
      {==}
    case Some{k}:
      ok_get(parts, k, h)
'''
rows = lambda f, d: ''.join(f'    case {f % con(c, n)}:\n      {{}}\n'.replace('{}\n', d + '\n') if False else f'    case {f % con(c, n)}:\n      {d}\n' for c, n in PART.items())
ACC = '''def no_guard(b: Bool, c: B.Cell) -> {B.taken(B.guard(b && False{}, c)) == False{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def wall_no(e: M.Exit, -armored: Bool, -belt: Bool, -load: M.Load, -item: M.Item, -low: U32, h: M.Yes(walled(e))) -> {B.taken(B.belt_take(e, armored, belt, load, item, low)) == False{} : Bool}:
  match e:
    case M.Wall{}:
      {==}
    case M.Into{k, side}:
      Empty.absurd({B.taken(B.belt_take(M.Into{k, side}, armored, belt, load, item, low)) == False{} : Bool}, M.clash(h))
    case M.Sink{}:
      Empty.absurd({B.taken(B.belt_take(M.Sink{}, armored, belt, load, item, low)) == False{} : Bool}, M.clash(h))

# A dull block refuses what a gate or sorter offers.
def dull_no(fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +at: Maybe<&2, Nat>, +kind: B.Valve, +f: B.From, +item: M.Item, h: M.Yes(dull(part, dir))) ->
    {B.accepts(fuel, parts, cells, me, part, cell, dir, B.onward(at, kind, f), item) == False{} : Bool}:
  match fuel:
    case 0n:
      {==}
    case 1n+p:
      match part:
        case None{}:
          {==}
        case Some{B.Fixed{}}:
          {==}
        case Some{B.Lifter{a, b, c}}:
          {==}
        case Some{B.Span{a, b, None{}, c, d}}:
          match cell:
            case None{}:
              {==}
            case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
              no_guard(Nat.is_lt(Nat.add(a0, Nat.add(a1, a2)), 10n), B.stock_add(item, a0, a1, a2, a3, a4, a5, a6, a7))
''' + ''.join(f'            case Some{{{con(c, n)}}}:\n              {{==}}\n' for c, n in {**CELL, 'Flips': 4}.items() if c != 'Stock') + '''        case Some{B.Span{a, b, Some{w}, c, d}}:
          Empty.absurd({B.accepts(1n+p, parts, cells, me, Some{B.Span{a, b, Some{w}, c, d}}, cell, dir, B.onward(at, kind, f), item) == False{} : Bool}, M.clash(h))
''' + ''.join(f'        case Some{{{con(c, n)}}}:\n          Empty.absurd({{B.accepts(1n+p, parts, cells, me, Some{{{plain(c, n)}}}, cell, dir, B.onward(at, kind, f), item) == False{{}} : Bool}}, M.clash(h))\n' for c, n in {**PART, 'Gate': 3, 'Sink': 0}.items() if c not in ('Fixed', 'Lifter', 'Span', 'Track')) + '''        case Some{B.Track{a, +b, rot, c, d}}:
          match cell:
            case None{}:
              {==}
            case Some{B.Belt{load, low, nap}}:
              wall_no(M.meet(0n, dir, rot), b, B.belt_of(B.onward(at, kind, f)), load, item, low, h)
''' + ''.join(f'            case Some{{{con(c, n)}}}:\n              {{==}}\n' for c, n in {**CELL, 'Flips': 4}.items() if c != 'Belt') + f'''
def side_same(p: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item,
    ih: {{B.accepts(p, {EP}, eL_Cell(cells), to, eM_Part(B.part_at(parts, to)), eM_Cell(B.cell_at(cells, to)), dir, f, item) == {side('p','cells','to','dir','f',False)} : Bool}}) ->
    {{{side('p','cells','to','dir','f',True)} == {side('p','cells','to','dir','f',False)} : Bool}}:
  %Equal.sym(Maybe<&2, B.Part>, B.part_at({EP}, to), eM_Part(B.part_at(parts, to)), same_part_at(parts, to)) : {{B.accepts(p, {EP}, eL_Cell(cells), to, _, B.cell_at(eL_Cell(cells), to), dir, f, item) == {side('p','cells','to','dir','f',False)} : Bool}}
  %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(cells), to), eM_Cell(B.cell_at(cells, to)), same_cell_at(cells, to)) : {{B.accepts(p, {EP}, eL_Cell(cells), to, eM_Part(B.part_at(parts, to)), _, dir, f, item) == {side('p','cells','to','dir','f',False)} : Bool}}
  ih

def straight_same(kind: B.Valve, set: Maybe<&2, M.Item>, item: M.Item) -> {{B.straight(kind, set_of(kind, set), item) == B.straight(kind, set, item) : Bool}}:
  match kind:
    case B.Sort{{}}:
      {{==}}
    case B.Invert{{}}:
      {{==}}
    case B.Over{{}}:
      {{==}}
    case B.Under{{}}:
      {{==}}

def going_split(-a: Game.Rot, okf: Bool, -b: Game.Rot, oks: Bool, -at: Game.Rot, x: Bool, y: Bool, ok: Bool, -dir: Game.Rot) ->
    {{B.going(B.or_front(B.split(a, okf, b, oks, at, x), ok, dir)) == B.going(B.or_front(B.split(a, okf, b, oks, at, y), ok, dir)) : Bool}}:
  match okf oks x y:
    case True{{}} True{{}} True{{}} True{{}}:
      {{==}}
    case True{{}} True{{}} True{{}} False{{}}:
      {{==}}
    case True{{}} True{{}} False{{}} True{{}}:
      {{==}}
    case True{{}} True{{}} False{{}} False{{}}:
      {{==}}
    case True{{}} False{{}} x y:
      {{==}}
    case False{{}} True{{}} x y:
      {{==}}
    case False{{}} False{{}} x y:
      {{==}}

def going_front(p: B.Pick, -dir: Game.Rot) -> {{B.going(B.or_front(p, False{{}}, dir)) == B.going(p) : Bool}}:
  match p:
    case B.Stay{{}}:
      {{==}}
    case B.Go{{turn, flip}}:
      {{==}}

def going_bare(+a: Game.Rot, +okf: Bool, +b: Game.Rot, +oks: Bool, +at: Game.Rot, +x: Bool, +y: Bool, +dir: Game.Rot) -> {{B.going(B.split(a, okf, b, oks, at, x)) == B.going(B.split(a, okf, b, oks, at, y)) : Bool}}:
  Equal.trans(Bool, B.going(B.split(a, okf, b, oks, at, x)), B.going(B.or_front(B.split(a, okf, b, oks, at, x), False{{}}, dir)), B.going(B.split(a, okf, b, oks, at, y)),
    Equal.sym(Bool, B.going(B.or_front(B.split(a, okf, b, oks, at, x), False{{}}, dir)), B.going(B.split(a, okf, b, oks, at, x)), going_front(B.split(a, okf, b, oks, at, x), dir)),
    Equal.trans(Bool, B.going(B.or_front(B.split(a, okf, b, oks, at, x), False{{}}, dir)), B.going(B.or_front(B.split(a, okf, b, oks, at, y), False{{}}, dir)), B.going(B.split(a, okf, b, oks, at, y)),
      going_split(a, okf, b, oks, at, x, y, False{{}}, dir), going_front(B.split(a, okf, b, oks, at, y), dir)))

# Whether a gate or sorter takes an item doesn't depend on its turns.
def going_plan(kind: B.Valve, ahead: Bool, +dir: Game.Rot, a: Bool, +r: Bool, +l: Bool, +x: B.Sides, +y: B.Sides) -> {{B.going(B.plan(kind, ahead, dir, a, r, l, x)) == B.going(B.plan(kind, ahead, dir, a, r, l, y)) : Bool}}:
  match kind:
    case B.Over{{}}:
      match a:
        case True{{}}:
          {{==}}
        case False{{}}:
          going_bare(B.left(dir), l, B.right(dir), r, B.back(dir), B.bit(x, B.back(dir)), B.bit(y, B.back(dir)), dir)
    case B.Under{{}}:
      going_split(B.left(dir), l, B.right(dir), r, B.back(dir), B.bit(x, B.back(dir)), B.bit(y, B.back(dir)), a, dir)
''' + ''.join(f'''    case B.{k}{{}}:
      match ahead:
        case True{{}}:
          {{==}}
        case False{{}}:
          going_bare(B.right(dir), r, B.left(dir), l, dir, B.bit(x, dir), B.bit(y, dir), dir)
''' for k in ('Sort', 'Invert'))
def three(p, cells, ty, frame, to, pad):
    """rewrites the three answers in frame % (a, r, l, sides, straight); then the stored item"""
    new = [side(p, cells, f'B.pick4(near, {d})', d, ON, True) for d in DIRS]; old = [side(p, cells, f'B.pick4(near, {d})', d, ON, False) for d in DIRS]; o = ''; cur = new[:]
    st = 'B.straight(kind, set_of(kind, set), item)'
    for i, d in enumerate(DIRS):
        h = cur[:]; h[i] = '_'; tgt = f'B.pick4(near, {d})'
        ih = f'same_accepts({p}, parts, {cells}, {tgt}, B.part_at(parts, {tgt}), B.cell_at({cells}, {tgt}), {d}, {ON}, item, h_parts, ok_at(parts, {tgt}, h_parts))'
        o += f'{pad}%Equal.sym(Bool, {new[i]}, {old[i]}, side_same({p}, parts, {cells}, {tgt}, {d}, {ON}, item, {ih})) : {{{frame(*h, st)} == {to} : {ty}}}\n'; cur[i] = old[i]
    o += f'{pad}%Equal.sym(Bool, {st}, B.straight(kind, set, item), straight_same(kind, set, item)) : {{{frame(*cur, "_")} == {to} : {ty}}}\n'
    return o, old
OLD = lambda p, cells: [side(p, cells, f'B.pick4(near, {d})', d, ON, False) for d in DIRS]
acc_old = f'B.accepts(1n+p, parts, cells, me, Some{{B.Gate{{kind, set, near}}}}, Some{{B.Flips{{e, n, w, s}}}}, dir, f, item)'
_o, _old = three('p', 'cells', 'Bool', lambda a, r, l, st: f'Bool.not(B.third_of(f)) && B.going(B.plan(kind, {st}, dir, {a}, {r}, {l}, {SIDES}))', acc_old, ' '*14)
ACC += f'''
def same_accepts(fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +h_parts: M.Yes(even(parts)), +h: M.Yes(got_ok(parts, part))) ->
    {{B.accepts(fuel, {EP}, eL_Cell(cells), me, eM_Part(part), eM_Cell(cell), dir, f, item) == B.accepts(fuel, parts, cells, me, part, cell, dir, f, item) : Bool}}:
  match fuel:
    case 0n:
      {{==}}
    case 1n++p:
      match part:
        case None{{}}:
          {{==}}
        case Some{{B.Gate{{+kind, +set, +near}}}}:
          match cell:
            case Some{{B.Flips{{+e, +n, +w, +s}}}}:
{_o}              Equal.cong(Bool, Bool, z => Bool.not(B.third_of(f)) && z, B.going(B.plan(kind, B.straight(kind, set, item), dir, {", ".join(_old)}, {SIDES})),
                B.going(B.plan(kind, B.straight(kind, set, item), dir, {", ".join(_old)}, B.Sides{{e, n, w, s}})),
                going_plan(kind, B.straight(kind, set, item), dir, {", ".join(_old)}, {SIDES}, B.Sides{{e, n, w, s}}))
            case None{{}}:
              {{==}}
''' + ''.join(f'            case Some{{{con(c, n)}}}:\n              {{==}}\n' for c, n in CELL.items()) + '''        case Some{B.Sink{}}:
          {==}
''' + ''.join(f'''        case Some{{{con(c, n)}}}:
          Equal.cong(Maybe<&2, B.Cell>, Bool, z => B.taken(z), B.take(Some{{{plain(c, n)}}}, eM_Cell(cell), dir, f, item, False{{}}), eM_Cell(B.take(Some{{{plain(c, n)}}}, cell, dir, f, item, False{{}})), same_take(Some{{{plain(c, n)}}}, cell, dir, f, item, False{{}}))
'''.replace('Equal.cong(', 'taken_same(').replace('Maybe<&2, B.Cell>, Bool, z => B.taken(z), ', '') if False else f'''        case Some{{{con(c, n)}}}:
          taken_same(Some{{{plain(c, n)}}}, cell, dir, f, item)
''' for c, n in PART.items())
ACC = ACC.replace('\ndef same_accepts(', '''
def taken_same(+o: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item) ->
    {B.taken(B.take(eM_Part(o), eM_Cell(cell), dir, f, item, False{})) == B.taken(B.take(o, cell, dir, f, item, False{})) : Bool}:
  %Equal.sym(Maybe<&2, B.Cell>, B.take(eM_Part(o), eM_Cell(cell), dir, f, item, False{}), eM_Cell(B.take(o, cell, dir, f, item, False{})), same_take(o, cell, dir, f, item, False{})) : {B.taken(_) == B.taken(B.take(o, cell, dir, f, item, False{})) : Bool}
  same_taken(B.take(o, cell, dir, f, item, False{}))

def same_accepts(''', 1)

AT = SIDES.replace('w,', 'w2,'); AE = 'B.Sides{e, n, w2, s}'
HAND = '''# ---- Handing on ----

def not_@LOW(d: Game.Rot) -> Bool:
  match d:
    case Game.@UP{}:
      False{}
    case Game.@OTHER{}:
      True{}
    case Game.West{}:
      True{}
    case Game.South{}:
      True{}

# The turn that a gate or sorter looks at, for an item on its way to dir.
def side_of(kind: B.Valve, dir: Game.Rot) -> Game.Rot:
  match kind:
    case B.Over{}:
      B.back(dir)
    case B.Under{}:
      B.back(dir)
    case B.Sort{}:
      dir
    case B.Invert{}:
      dir

def fine(kind: B.Valve, dir: Game.Rot, r: Bool, l: Bool) -> Bool:
  not_@LOW(side_of(kind, dir)) || Bool.not(r && l)

# It doesn't turn the forgotten bit.
def calm(p: B.Pick) -> Bool:
  match p:
    case B.Stay{}:
      True{}
    case B.Go{turn, None{}}:
      True{}
    case B.Go{turn, Some{d}}:
      not_@LOW(d)

def split_same(at: Game.Rot, -a: Game.Rot, okf: Bool, -b: Game.Rot, oks: Bool, -e: Bool, -n: Bool, -w2: Bool, -s: Bool, h: M.Yes(not_@LOW(at) || Bool.not(okf && oks))) ->
    {B.split(a, okf, b, oks, at, B.bit(@F, at)) == B.split(a, okf, b, oks, at, B.bit(@E, at)) : B.Pick}:
  match at:
    case Game.@UP{}:
      match okf oks:
        case True{} True{}:
          Empty.absurd({B.split(a, True{}, b, True{}, Game.@UP{}, B.bit(@F, Game.@UP{})) == B.split(a, True{}, b, True{}, Game.@UP{}, B.bit(@E, Game.@UP{})) : B.Pick}, M.clash(h))
        case True{} False{}:
          {==}
        case False{} True{}:
          {==}
        case False{} False{}:
          {==}
    case Game.@OTHER{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def split_calm(-a: Game.Rot, okf: Bool, -b: Game.Rot, oks: Bool, +at: Game.Rot, x: Bool, h: M.Yes(not_@LOW(at) || Bool.not(okf && oks))) -> M.Yes(calm(B.split(a, okf, b, oks, at, x))):
  match okf oks x:
    case True{} True{} True{}:
      off(not_@LOW(at), h)
    case True{} True{} False{}:
      off(not_@LOW(at), h)
    case True{} False{} x:
      {==}
    case False{} True{} x:
      {==}
    case False{} False{} x:
      {==}

def calm_front(p: B.Pick, ok: Bool, -dir: Game.Rot, h: M.Yes(calm(p))) -> M.Yes(calm(B.or_front(p, ok, dir))):
  match p ok:
    case B.Stay{} True{}:
      {==}
    case B.Stay{} False{}:
      {==}
    case B.Go{turn, flip} ok:
      h

def turn_about(a: Bool, r: Bool, l: Bool, h: M.Yes(a || Bool.not(r && l))) -> M.Yes(a || Bool.not(l && r)):
  match a r l:
    case True{} r l:
      {==}
    case False{} True{} True{}:
      h
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

def plan_same(kind: B.Valve, ahead: Bool, +dir: Game.Rot, a: Bool, +r: Bool, +l: Bool, +e: Bool, +n: Bool, +w2: Bool, +s: Bool, h: M.Yes(fine(kind, dir, r, l))) ->
    {B.plan(kind, ahead, dir, a, r, l, @F) == B.plan(kind, ahead, dir, a, r, l, @E) : B.Pick}:
  match kind:
    case B.Over{}:
      match a:
        case True{}:
          {==}
        case False{}:
          split_same(B.back(dir), B.left(dir), l, B.right(dir), r, e, n, w2, s, turn_about(not_@LOW(B.back(dir)), r, l, h))
    case B.Under{}:
      Equal.cong(B.Pick, B.Pick, z => B.or_front(z, a, dir), B.split(B.left(dir), l, B.right(dir), r, B.back(dir), B.bit(@F, B.back(dir))), B.split(B.left(dir), l, B.right(dir), r, B.back(dir), B.bit(@E, B.back(dir))),
        split_same(B.back(dir), B.left(dir), l, B.right(dir), r, e, n, w2, s, turn_about(not_@LOW(B.back(dir)), r, l, h)))
@SORT1
def plan_calm(kind: B.Valve, ahead: Bool, +dir: Game.Rot, a: Bool, +r: Bool, +l: Bool, +x: B.Sides, h: M.Yes(fine(kind, dir, r, l))) -> M.Yes(calm(B.plan(kind, ahead, dir, a, r, l, x))):
  match kind:
    case B.Over{}:
      match a:
        case True{}:
          {==}
        case False{}:
          split_calm(B.left(dir), l, B.right(dir), r, B.back(dir), B.bit(x, B.back(dir)), turn_about(not_@LOW(B.back(dir)), r, l, h))
    case B.Under{}:
      calm_front(B.split(B.left(dir), l, B.right(dir), r, B.back(dir), B.bit(x, B.back(dir))), a, dir, split_calm(B.left(dir), l, B.right(dir), r, B.back(dir), B.bit(x, B.back(dir)), turn_about(not_@LOW(B.back(dir)), r, l, h)))
@SORT2
def flip_same(+me: Maybe<&2, Nat>, p: B.Pick, +e: Bool, +n: Bool, +w2: Bool, +s: Bool, +w: B.Work, h: M.Yes(calm(p))) -> {B.flip(me, p, @F, e_Work(w)) == e_Work(B.flip(me, p, @E, w)) : B.Work}:
  match p:
    case B.Stay{}:
      {==}
    case B.Go{turn, None{}}:
      {==}
    case B.Go{turn, Some{d}}:
      match d:
        case Game.@UP{}:
          Empty.absurd({B.flip(me, B.Go{turn, Some{Game.@UP{}}}, @F, e_Work(w)) == e_Work(B.flip(me, B.Go{turn, Some{Game.@UP{}}}, @E, w)) : B.Work}, M.clash(h))
        case Game.@OTHER{}:
          same_stored(Some{B.Flips{@TOGGLE, w2, s}}, False{}, me, w)
        case Game.West{}:
          same_stored(Some{B.Flips{e, n, Bool.not(w2), s}}, False{}, me, w)
        case Game.South{}:
          same_stored(Some{B.Flips{e, n, w2, Bool.not(s)}}, False{}, me, w)

def one_not(-a: Bool, b: Bool, e: {a == False{} : Bool}) -> M.Yes(Bool.not(a && b)):
  %Equal.sym(Bool, a, False{}, e) : M.Yes(Bool.not(_ && b))
  {==}

def two_not(a: Bool, -b: Bool, e: {b == False{} : Bool}) -> M.Yes(Bool.not(a && b)):
  match a:
    case True{}:
      %Equal.sym(Bool, b, False{}, e) : M.Yes(Bool.not(_))
      {==}
    case False{}:
      {==}

'''
HAND = HAND.replace('@SORT1', ''.join(f'''    case B.{k}{{}}:
      match ahead:
        case True{{}}:
          {{==}}
        case False{{}}:
          split_same(dir, B.right(dir), r, B.left(dir), l, e, n, w2, s, h)
''' for k in ('Sort', 'Invert'))).replace('@SORT2', ''.join(f'''    case B.{k}{{}}:
      match ahead:
        case True{{}}:
          calm_front(B.Stay{{}}, a, dir, {{==}})
        case False{{}}:
          split_calm(B.right(dir), r, B.left(dir), l, dir, B.bit(x, dir), h)
''' for k in ('Sort', 'Invert'))).replace('@F', AT).replace('@E', AE)
HAND = HAND.replace('def split_calm(', '''def off(a: Bool, h: M.Yes(a || False{})) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def split_calm(''', 1)
# fine at the gate: r = right(dir), l = left(dir)
NS = {'East': ('South', 'North'), 'West': ('North', 'South'), 'North': ('East', 'West'), 'South': ('West', 'East')}   # right, left
BUSY = ('South', 'North') if NORTH else ('West', 'East')   # the way through a gate and a sorter that asks for the bit
PAIR = ('East', 'West') if NORTH else ('North', 'South')
FOUR = dict(East='e', North='n', West='w', South='s')
def acc(to, d): return f'B.accepts(p, parts, cells, {to}, B.part_at(parts, {to}), B.cell_at(cells, {to}), Game.{d}{{}}, {ON}, item)'
def fine_rows():
    o = ''
    for k in ('Over', 'Under', 'Sort', 'Invert'):
        o += f'    case B.{k}{{}}:\n      match dir:\n'
        for d in ('East', 'North', 'West', 'South'):
            o += f'        case Game.{d}{{}}:\n'
            if d != BUSY[k not in ('Over', 'Under')]: o += '          {==}\n'; continue
            r, l = NS[d]; R = acc(FOUR[r], r).replace('kind,', f'B.{k}{{}},'); L = acc(FOUR[l], l).replace('kind,', f'B.{k}{{}},')
            no = lambda dd, hh: f'dull_no(p, parts, cells, {FOUR[dd]}, B.part_at(parts, {FOUR[dd]}), B.cell_at(cells, {FOUR[dd]}), Game.{dd}{{}}, me, B.{k}{{}}, f, item, {hh})'
            byr, byl = f'v => one_not({R}, {L}, {no(r, "v")})', f'v => two_not({R}, {L}, {no(l, "v")})'
            n, s = (byr, byl) if r == PAIR[0] else (byl, byr)
            o += f'          either(dull(B.part_at(parts, {FOUR[PAIR[0]]}), Game.{PAIR[0]}{{}}), dull(B.part_at(parts, {FOUR[PAIR[1]]}), Game.{PAIR[1]}{{}}), M.Yes(Bool.not({R} && {L})), h, {n}, {s})\n'
    return o
cw = 'B.cells_of(w)'
fr = lambda a, r, l, st: f'B.plan(kind, {st}, dir, {a}, {r}, {l}, {AT})'
def hframe(pk, fl, pt=None, ct=None):
    tg = f'B.target(near, {pk})'
    return f'B.hand(p, {EP}, t, {tg}, {pt or f"B.part_at({EP}, {tg})"}, {ct or f"B.cell_at(B.cells_of({fl}), {tg})"}, B.heading({pk}, dir), {ON}, item, {fl})'
hold = f'e_Work(B.hand(1n+p, parts, t, me, Some{{B.Gate{{kind, set, near}}}}, Some{{B.Flips{{e, n, w2, s}}}}, dir, f, item, w))'
def hand_gate(pad):
    f1 = lambda a, r, l, st: (lambda pk: hframe(pk, f'B.flip(me, {pk}, {AT}, e_Work(w))'))(fr(a, r, l, st))
    old = OLD('p', cw); st = 'B.straight(kind, set, item)'
    # the cells of the changed work are the changed cells, by cases on w
    o, _ = three('p', cw, 'B.Work', f1, hold, pad)
    p0 = fr(*old, st); p1 = f'B.plan(kind, {st}, dir, {old[0]}, {old[1]}, {old[2]}, {AE})'
    o += f'{pad}+pk = {{{p1} : B.Pick}}\n{pad}+ok = {{gate_fine(kind, dir, p, parts, {cw}, near, me, f, item, h) : M.Yes(fine(kind, dir, {old[1]}, {old[2]}))}}\n'
    o += f'{pad}%Equal.sym(B.Pick, {p0}, pk, plan_same(kind, {st}, dir, {old[0]}, {old[1]}, {old[2]}, e, n, w2, s, ok)) : {{{hframe("_", f"B.flip(me, _, {AT}, e_Work(w))")} == {hold} : B.Work}}\n'
    o += f'{pad}+v = {{B.flip(me, pk, {AE}, w) : B.Work}}\n{pad}+to = {{B.target(near, pk) : Maybe<&2, Nat>}}\n'
    o += f'{pad}%Equal.sym(B.Work, B.flip(me, pk, {AT}, e_Work(w)), e_Work(v), flip_same(me, pk, e, n, w2, s, w, plan_calm(kind, {st}, dir, {old[0]}, {old[1]}, {old[2]}, {AE}, ok))) : {{{hframe("pk", "_")} == {hold} : B.Work}}\n'
    o += f'{pad}%Equal.sym(Maybe<&2, B.Part>, B.part_at({EP}, to), eM_Part(B.part_at(parts, to)), same_part_at(parts, to)) : {{{hframe("pk", "e_Work(v)", pt="_")} == {hold} : B.Work}}\n'
    o += f'{pad}%Equal.sym(+List<B.Cell>, B.cells_of(e_Work(v)), eL_Cell(B.cells_of(v)), same_cells_of(v)) : {{{hframe("pk", "e_Work(v)", pt="eM_Part(B.part_at(parts, to))", ct="B.cell_at(_, to)")} == {hold} : B.Work}}\n'
    o += f'{pad}%Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(B.cells_of(v)), to), eM_Cell(B.cell_at(B.cells_of(v), to)), same_cell_at(B.cells_of(v), to)) : {{{hframe("pk", "e_Work(v)", pt="eM_Part(B.part_at(parts, to))", ct="_")} == {hold} : B.Work}}\n'
    o += f'{pad}same_hand(p, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(v), to), B.heading(pk, dir), {ON}, item, v, h_parts, ok_at(parts, to, h_parts))\n'
    return o
HAND += f'''def either(a: Bool, -b: Bool, -P: Type, h: M.Yes(a || b), x: M.Yes(a) -> P, y: M.Yes(b) -> P) -> P:
  match a:
    case True{{}}:
      x({{==}})
    case False{{}}:
      y(h)

def gate_fine(kind: B.Valve, dir: Game.Rot, +p: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, near: B.Four, +me: Maybe<&2, Nat>, +f: B.From, +item: M.Item, h: M.Yes(four_ok(parts, near))) ->
    M.Yes(fine(kind, dir, {OLD('p', 'cells')[1]}, {OLD('p', 'cells')[2]})):
  match near:
    case B.Four{{+e, +n, +w, +s}}:
      gate_go(kind, dir, p, parts, cells, e, n, w, s, me, f, item, h)

def same_hand(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_parts: M.Yes(even(parts)), +h: M.Yes(got_ok(parts, part))) ->
    {{B.hand(fuel, {EP}, t, me, eM_Part(part), eM_Cell(cell), dir, f, item, e_Work(w)) == e_Work(B.hand(fuel, parts, t, me, part, cell, dir, f, item, w)) : B.Work}}:
  match fuel:
    case 0n:
      same_lose(w)
    case 1n++p:
      match part:
        case Some{{B.Gate{{+kind, +set, +near}}}}:
          match cell:
            case Some{{B.Flips{{+e, +n, +w2, +s}}}}:
              %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell({cw}), same_cells_of(w)) : {{@LONG == {hold} : B.Work}}
{hand_gate(" "*14)}            case None{{}}:
              same_lose(w)
''' + ''.join(f'            case Some{{{con(c, n)}}}:\n              same_lose(w)\n' for c, n in CELL.items()) + '''        case Some{B.Sink{}}:
          same_ship(item, w)
        case None{}:
          store_same(None{}, cell, t, me, dir, f, item, w)
''' + ''.join(f'''        case Some{{{con(c, n)}}}:
          store_same(Some{{{plain(c, n)}}}, cell, t, me, dir, f, item, w)
''' for c, n in PART.items())
long_ = (lambda pk: hframe(pk, f'B.flip(me, {pk}, {AT}, e_Work(w))'))(fr(*[side('p', '@@', f'B.pick4(near, {d})', d, ON, True).replace('eL_Cell(@@)', '_') for d in DIRS], 'B.straight(kind, set_of(kind, set), item)'))
HAND = HAND.replace('@LONG', long_)
k_go = lambda txt: txt
HAND = HAND.replace('def gate_fine(', f'''def gate_go(kind: B.Valve, dir: Game.Rot, +p: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +e: Maybe<&2, Nat>, +n: Maybe<&2, Nat>, +w: Maybe<&2, Nat>, +s: Maybe<&2, Nat>, +me: Maybe<&2, Nat>, +f: B.From, +item: M.Item, h: M.Yes(dull(B.part_at(parts, {FOUR[PAIR[0]]}), Game.{PAIR[0]}{{}}) || dull(B.part_at(parts, {FOUR[PAIR[1]]}), Game.{PAIR[1]}{{}}))) ->
    M.Yes(fine(kind, dir, {OLD('p', 'cells')[1].replace('near', 'B.Four{e, n, w, s}')}, {OLD('p', 'cells')[2].replace('near', 'B.Four{e, n, w, s}')})):
  match kind:
{fine_rows()}
def gate_fine(''', 1).replace('def same_hand(', f'''def store_same(+o: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +t: B.Tick, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) ->
    {{B.stored(B.take(eM_Part(o), eM_Cell(cell), dir, f, item, B.tock_of(t)), B.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.stored(B.take(o, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)) : B.Work}}:
  +end = {{e_Work(B.stored(B.take(o, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)) : B.Work}}
  %Equal.sym(Maybe<&2, B.Cell>, B.take(eM_Part(o), eM_Cell(cell), dir, f, item, B.tock_of(t)), eM_Cell(B.take(o, cell, dir, f, item, B.tock_of(t))), same_take(o, cell, dir, f, item, B.tock_of(t))) : {{B.stored(_, B.asleep(eM_Cell(cell)), me, e_Work(w)) == end : B.Work}}
  %Equal.sym(Bool, B.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {{B.stored(eM_Cell(B.take(o, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == end : B.Work}}
  same_stored(B.take(o, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)

def same_hand(''', 1)

SEEK = '''def found_at(item: Maybe<&2, M.Item>, way: B.Way, +k: Nat, +old: Maybe<&2, B.Found>, +new: Maybe<&2, B.Found>, +e: {new == old : Maybe<&2, B.Found>}) ->
    {B.found(item, way, k, u => new) == B.found(item, way, k, u => old) : Maybe<&2, B.Found>}:
  match item:
    case None{}:
      e
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          {==}

def same_seek(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +h_parts: M.Yes(even(parts))) ->
    {B.seek(ways, k, turn, late, eL_Part(parts), eL_Cell(cells), f, o) == B.seek(ways, k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, k), late)) : Bool}
      +more = {B.seek(rest, 1n+k, turn, late, eL_Part(parts), eL_Cell(cells), f, o) : Maybe<&2, B.Found>}
      +old = {B.seek(rest, 1n+k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}
      %Equal.sym(Maybe<&2, M.Item>, B.due(b, eL_Part(parts), eL_Cell(cells), f, o, way), B.due(b, parts, cells, f, o, way), same_due(b, parts, cells, f, o, way, h_parts)) :
        {B.found(_, way, k, u => more) == B.found(B.due(b, parts, cells, f, o, way), way, k, u => old) : Maybe<&2, B.Found>}
      found_at(B.due(b, parts, cells, f, o, way), way, k, old, more, same_seek(rest, 1n+k, turn, late, parts, cells, f, o, h_parts))
'''
P0, P1 = 'ps, eL_Part(parts), eL_Cell(cells), me', 'ps, parts, cells, me'; X, Y = 'B.after_item(last)', 'B.after_item(B.after_item(last))'; TM = 'Maybe<&2, B.Chosen>'
CHOOSE = f'''def same_choose(set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +h_parts: M.Yes(even(parts))) ->
    {{B.choose(set, last, {P0}) == B.choose(set, last, {P1}) : {TM}}}:
  match set:
    case Some{{+i}}:
      same_try({P1}, i, h_parts)
    case None{{}}:
      +end = {{B.choose(None{{}}, last, {P1}) : {TM}}}
      %Equal.sym({TM}, B.try({P0}, {X}), B.try({P1}, {X}), same_try({P1}, {X}, h_parts)) : {{B.or_try(_, u => B.or_try(B.try({P0}, {Y}), v => B.try({P0}, last))) == end : {TM}}}
      %Equal.sym({TM}, B.try({P0}, {Y}), B.try({P1}, {Y}), same_try({P1}, {Y}, h_parts)) : {{B.or_try(B.try({P1}, {X}), u => B.or_try(_, v => B.try({P0}, last))) == end : {TM}}}
      %Equal.sym({TM}, B.try({P0}, last), B.try({P1}, last), same_try({P1}, last, h_parts)) : {{B.or_try(B.try({P1}, {X}), u => B.or_try(B.try({P1}, {Y}), v => _)) == end : {TM}}}
      {{==}}
'''
POUR = '''def tray_done_at(done: Bool, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +k: Nat, +v: B.Work,
  h: {B.pour_out(p, last, c, k, eL_Part(parts), t, i, near, e_Work(v)) == e_Moved(B.pour_out(p, last, c, k, parts, t, i, near, v)) : B.Moved}) ->
    {B.tray_done(done, k, e_Work(v), n => w => B.pour_out(p, last, c, n, eL_Part(parts), t, i, near, w)) == e_Moved(B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w))) : B.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      h

def poured_at(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>,
  h: @+k:Nat -> @+v:B.Work -> {B.pour_out(p, last, Nat.sub(count, 1n), k, eL_Part(parts), t, i, near, e_Work(v)) == e_Moved(B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)) : B.Moved}) ->
    {B.poured(eM_Sent(out), last, count, turn, e_Work(w), n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, eL_Part(parts), t, i, near, x)) ==
      e_Moved(B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x))) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      tray_done_at(Nat.is_eq(count, 1n), p, last, Nat.sub(count, 1n), parts, t, i, near, k, v, h(k, v))

def same_pour_out(fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work, +h_parts: M.Yes(even(parts))) ->
    {B.pour_out(fuel, last, count, turn, eL_Part(parts), t, i, near, e_Work(w)) == e_Moved(B.pour_out(fuel, last, count, turn, parts, t, i, near, w)) : B.Moved}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      +old = {B.unload(parts, t, i, near, turn, B.tray_offer(last), w) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(eL_Part(parts), t, i, near, turn, B.tray_offer(last), e_Work(w)), eM_Sent(old), same_unload(parts, t, i, near, turn, B.tray_offer(last), w, h_parts)) :
        {B.poured(_, last, count, turn, e_Work(w), n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, eL_Part(parts), t, i, near, x)) == e_Moved(B.poured(old, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x))) : B.Moved}
      poured_at(old, p, last, count, turn, w, parts, t, i, near, +k => +v => same_pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v, h_parts))
'''
STEP = '''# A tick after forgetting is the tick, with the same things forgotten.
law same_step:
  for x: B.Live
  for +h: M.Yes(even_live(x))
  {B.step(e_Live(x)) == e_Live(B.step(x)) : B.Live}

def same_step(x, h):
  match x:
    case B.Live{+m, +s}:
      %Equal.sym(B.After, B.tick(e_Plant(m), e_State(s)), e_After(B.tick(m, s)), same_tick(m, s, h)) : {B.after(e_Plant(m), _) == e_Live(B.after(m, B.tick(m, s))) : B.Live}
      after_same(m, B.tick(m, s))

def after_even(+m: B.Plant, r: B.After, h: M.Yes(even_plant(m))) -> M.Yes(even_live(B.after(m, r))):
  match r:
    case B.After{s, report}:
      h

def step_even(x: B.Live, h: M.Yes(even_live(x))) -> M.Yes(even_live(B.step(x))):
  match x:
    case B.Live{+m, +s}:
      after_even(m, B.tick(m, s), h)

law forget_run:
  for k: Nat
  for +x: B.Live
  for +h: M.Yes(even_live(x))
  {C.run(~B.Live, ~B.step, k, e_Live(x)) == e_Live(C.run(~B.Live, ~B.step, k, x)) : B.Live}

def forget_run(k, x, h):
  match k:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(B.Live, B.step(e_Live(x)), e_Live(B.step(x)), same_step(x, h)) : {C.run(~B.Live, ~B.step, p, _) == e_Live(C.run(~B.Live, ~B.step, p, B.step(x))) : B.Live}
      forget_run(p, B.step(x), step_even(x, h))
'''
STEP0 = '''def even_live(x: B.Live) -> Bool:
  match x:
    case B.Live{m, s}:
      even_plant(m)

def after_same(+m: B.Plant, r: B.After) -> {B.after(e_Plant(m), e_After(r)) == e_Live(B.after(m, r)) : B.Live}:
  match r:
    case B.After{s, report}:
      {==}

'''

MARKS = {'@LOW': ('east', 'north'), '@UP': ('East', 'North'), '@OTHER': ('North', 'East'), '@CUT': ('B.Flips{False{}, n, w, s}', 'B.Flips{e, False{}, w, s}'), '@TOGGLE': ('e, Bool.not(n)', 'Bool.not(e), n'),
         '@WHERE': ('North or south', 'East or west'), '@P': ('n', 'e'), '@Q': ('s', 'w'), '@DP': ('North', 'East'), '@DQ': ('South', 'West')}
def marked(t):
    for k, v in MARKS.items(): t = t.replace(k, v[NORTH])
    return t
FIRST, ACC, HAND = marked(FIRST), marked(ACC), marked(HAND)
