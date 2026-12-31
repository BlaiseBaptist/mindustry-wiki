"""python3 explore/genphase/ends.py: writes model/GenPhaseEnd.bend and model/GenPhaseLink.bend from model/PhaseEnd.bend and model/PhaseLink.bend."""
import re
from port import ROOT, port

HEAD = '''# What the end of a phase conveyor without a link does in an update (GenBlocks.hand_out), for
# any recipe, every plant and every order of its neighbours: the end holds one kind of item, its
# link comes in from the side q, and it has no neighbour there. Written from PhaseEnd.bend by
# explore/genphase/ends.py.

# The item at the place at, in a recipe with more items behind it.
type Ore is Data:
  Ore{at: Nat, more: Nat}

def item(o: Ore) -> Nat:
  match o:
    case Ore{at, more}:
      at

# How many items the recipe has.
def kinds(o: Ore) -> Nat:
  match o:
    case Ore{at, more}:
      Nat.add(at, 1n+more)

# What a block holds that has n of the item at the place i and nothing else.
def row(i: Nat, n: Nat, more: Nat) -> +List<Nat>:
  match i:
    case 0n:
      n <> G.zeros0(more)
    case 1n+j:
      0n <> row(j, n, more)

def held(o: Ore, n: Nat) -> +List<Nat>:
  match o:
    case Ore{at, more}:
      row(at, n, more)

# An end or a link that holds n of the item.
def stock(o: Ore, n: Nat, take: Nat, turn: Nat, count: Nat, had: Bool) -> G.Cell:
  G.Stock{held(o, n), take, turn, Nil{}, count, had}

# All sides but q.
def open_but(q: Game.Rot) -> B.Sides:
  match q:
    case Game.East{}:
      B.Sides{False{}, True{}, True{}, True{}}
    case Game.North{}:
      B.Sides{True{}, False{}, True{}, True{}}
    case Game.West{}:
      B.Sides{True{}, True{}, False{}, True{}}
    case Game.South{}:
      B.Sides{True{}, True{}, True{}, False{}}

def offer(o: Ore, q: Game.Rot) -> G.Offer:
  G.Offer{[item(o)], open_but(q), None{}}

def nothing(q: Game.Rot) -> G.Offer:
  G.Offer{Nil{}, open_but(q), None{}}

# ---- What it holds ----

def none_held(m: Nat, +k: Nat) -> {G.held_items(G.zeros0(m), k) == Nil{} : +List<Nat>}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      none_held(p, 1n+k)

def row_none(i: Nat, +more: Nat, +k: Nat) -> {G.held_items(row(i, 0n, more), k) == Nil{} : +List<Nat>}:
  match i:
    case 0n:
      none_held(more, 1n+k)
    case 1n+j:
      row_none(j, more, 1n+k)

def row_some(i: Nat, +n: Nat, +more: Nat, +k: Nat) -> {G.held_items(row(i, 1n+n, more), k) == [Nat.add(k, i)] : +List<Nat>}:
  match i:
    case 0n:
      %Equal.sym(+List<Nat>, G.held_items(G.zeros0(more), 1n+k), Nil{}, none_held(more, 1n+k)) : {Con{k, _} == [Nat.add(k, 0n)] : +List<Nat>}
      %Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : {[k] == [_] : +List<Nat>}
      {==}
    case 1n++j:
      %Equal.sym(Nat, Nat.add(k, 1n+j), 1n+Nat.add(k, j), A.add_succ(k, j)) : {G.held_items(row(j, 1n+n, more), 1n+k) == [_] : +List<Nat>}
      row_some(j, n, more, 1n+k)

def row_less(i: Nat, +n: Nat, +more: Nat) -> {G.less_at(row(i, 1n+n, more), i) == row(i, n, more) : +List<Nat>}:
  match i:
    case 0n:
      %Equal.sym(Nat, Nat.sub(1n+n, 1n), n, sub_one(n)) : {Con{_, G.zeros0(more)} == Con{n, G.zeros0(more)} : +List<Nat>}
      {==}
    case 1n+j:
      Equal.cong(+List<Nat>, +List<Nat>, x => Con{0n, x}, G.less_at(row(j, 1n+n, more), j), row(j, n, more), row_less(j, n, more))

def row_more(i: Nat, +n: Nat, +more: Nat) -> {G.more_at(row(i, n, more), i) == row(i, 1n+n, more) : +List<Nat>}:
  match i:
    case 0n:
      {==}
    case 1n+j:
      Equal.cong(+List<Nat>, +List<Nat>, x => Con{0n, x}, G.more_at(row(j, n, more), j), row(j, 1n+n, more), row_more(j, n, more))

def held_less(o: Ore, +n: Nat) -> {G.less_at(held(o, 1n+n), item(o)) == held(o, n) : +List<Nat>}:
  match o:
    case Ore{at, +more}:
      row_less(at, n, more)

def held_more(o: Ore, +n: Nat) -> {G.more_at(held(o, n), item(o)) == held(o, 1n+n) : +List<Nat>}:
  match o:
    case Ore{at, +more}:
      row_more(at, n, more)

def held_none(o: Ore) -> {G.held_items(held(o, 0n), 0n) == Nil{} : +List<Nat>}:
  match o:
    case Ore{at, +more}:
      row_none(at, more, 0n)

def held_some(o: Ore, +n: Nat) -> {G.held_items(held(o, 1n+n), 0n) == [item(o)] : +List<Nat>}:
  match o:
    case Ore{at, +more}:
      row_some(at, n, more, 0n)

def sum_is(+x: Nat, r: +List<Nat>) -> {G.sum(Con{x, r}) == Nat.add(x, G.sum(r)) : Nat}:
  match r:
    case Nil{}:
      Equal.sym(Nat, Nat.add(x, 0n), x, A.add_zero(x))
    case Con{y, t}:
      {==}

def sum_none(m: Nat) -> {G.sum(G.zeros0(m)) == 0n : Nat}:
  match m:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, G.sum(Con{0n, G.zeros0(p)}), Nat.add(0n, G.sum(G.zeros0(p))), sum_is(0n, G.zeros0(p))) : {_ == 0n : Nat}
      sum_none(p)

def sum_row(i: Nat, +n: Nat, +more: Nat) -> {G.sum(row(i, n, more)) == n : Nat}:
  match i:
    case 0n:
      %Equal.sym(Nat, G.sum(Con{n, G.zeros0(more)}), Nat.add(n, G.sum(G.zeros0(more))), sum_is(n, G.zeros0(more))) : {_ == n : Nat}
      %Equal.sym(Nat, G.sum(G.zeros0(more)), 0n, sum_none(more)) : {Nat.add(n, _) == n : Nat}
      A.add_zero(n)
    case 1n++j:
      %Equal.sym(Nat, G.sum(Con{0n, row(j, n, more)}), Nat.add(0n, G.sum(row(j, n, more))), sum_is(0n, row(j, n, more))) : {_ == n : Nat}
      sum_row(j, n, more)

# How many it holds in all.
def held_sum(o: Ore, +n: Nat) -> {G.sum(held(o, n)) == n : Nat}:
  match o:
    case Ore{at, +more}:
      sum_row(at, n, more)

'''
UPDATE = '''def out(o: Ore, s: Maybe<&2, G.Sent>, n: Nat, take: Nat, turn: Nat, count: Nat, w: G.Work) -> G.Moved:
  G.out_go(s, held(o, n), take, turn, Nil{}, count, w)

def out_none(+o: Ore, +n: Nat, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work) ->
    {out(o, None{}, n, take, turn, count, w) == G.Moved{stock(o, n, take, turn, count, False{}), w} : G.Moved}:
  {==}

def out_some(+o: Ore, +u: Nat, +v: G.Work, +k: Nat, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work) ->
    {out(o, Some{G.Sent{u, item(o), v}}, 1n+k, take, turn, count, w) == G.Moved{stock(o, k, take, u, count, False{}), v} : G.Moved}:
  Equal.cong(+List<Nat>, G.Moved, x => G.Moved{G.Stock{x, take, u, Nil{}, count, False{}}, v}, G.less_at(held(o, 1n+k), item(o)), held(o, k), held_less(o, k))

'''
HANDS = '''def hands(o: Ore, n: Nat, take: Nat, +turn: Nat, count: Nat, +q: Game.Rot, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, +w: G.Work) -> G.Moved:
  G.hand_out(held(o, n), take, turn, Nil{}, count, parts, t, me, open_but(q), near, w)

def hands_some(+o: Ore, +k: Nat, +take: Nat, +turn: Nat, +count: Nat, +q: Game.Rot, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work) ->
    {out(o, G.emit(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), offer(o, q)), parts, t, B.plain(me), w), 1n+k, take, turn, count, w) ==
      hands(o, 1n+k, take, turn, count, q, parts, t, me, near, w) : G.Moved}:
  %held_some(o, k) : {out(o, G.emit(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), G.Offer{_, open_but(q), None{}}), parts, t, B.plain(me), w), 1n+k, take, turn, count, w) ==
      hands(o, 1n+k, take, turn, count, q, parts, t, me, near, w) : G.Moved}
  {==}

def hands_zero(+o: Ore, +take: Nat, +turn: Nat, +count: Nat, +q: Game.Rot, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work) ->
    {out(o, G.emit(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), nothing(q)), parts, t, B.plain(me), w), 0n, take, turn, count, w) ==
      hands(o, 0n, take, turn, count, q, parts, t, me, near, w) : G.Moved}:
  %held_none(o) : {out(o, G.emit(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), G.Offer{_, open_but(q), None{}}), parts, t, B.plain(me), w), 0n, take, turn, count, w) ==
      hands(o, 0n, take, turn, count, q, parts, t, me, near, w) : G.Moved}
  {==}

'''
ROT = ['East', 'North', 'West', 'South']
def wants_same():
    s = '''def wants_same(+o: Ore, +to: Nat, dir: Game.Rot, q: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +h: M.Yes(Bool.not(P.same_rot(dir, q)))) ->
    {G.wants(parts, cells, f, offer(o, q), B.Way{to, dir}) == G.wants(parts, cells, f, G.only(item(o), None{}), B.Way{to, dir}) : Maybe<&2, Nat>}:
  match dir q:
'''
    for a in ROT:
        for b in ROT:
            s += f'    case Game.{a}{{}} Game.{b}{{}}:\n      '
            s += '{==}\n' if a != b else f'Empty.absurd({{G.wants(parts, cells, f, offer(o, Game.{b}{{}}), B.Way{{to, Game.{a}{{}}}}) == G.wants(parts, cells, f, G.only(item(o), None{{}}), B.Way{{to, Game.{a}{{}}}}) : Maybe<&2, Nat>}}, A.false_true(h))\n'
    return s + '\n'
def wants_none():
    s = '''def wants_none(+to: Nat, dir: Game.Rot, q: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From) ->
    {G.wants(parts, cells, f, nothing(q), B.Way{to, dir}) == None{} : Maybe<&2, Nat>}:
  match dir q:
'''
    return s + ''.join(f'    case Game.{a}{{}} Game.{b}{{}}:\n      {{==}}\n' for a in ROT for b in ROT) + '\n'

def with_side(s, n):
    """q before the argument parts of every call of n."""
    for m in reversed(list(re.finditer(rf'(?<!def )(?<![\w.]){n}\(', s))):
        i, depth = m.end(), 0
        while depth or not s.startswith('parts, ', i):
            depth += {'(': 1, '{': 1, ')': -1, '}': -1}.get(s[i], 0)
            i += 1
        s = s[:i] + 'q, ' + s[i:]
    return s

def swap(s, name, new, end):
    a = s.index(f'def {name}('); return s[:a] + new + s[s.index(end, a):]

s = port((ROOT / 'model/PhaseEnd.bend').read_text(), [('Moves', 'GenMoves'), ('Luck', 'GenLuck')])
s = s[:s.index('# What the end of')] + HEAD + s[s.index('# ---- No neighbour in the south'):]
sub = s[s.index('def sub_one'):s.index('def out_some')]
s = s.replace(sub, ''); s = s.replace('# ---- What it holds ----\n\n', '# ---- What it holds ----\n\n' + sub)
s = s.replace('No neighbour in the south', 'No neighbour on a side')
s = swap(s, 'wants_same', wants_same(), 'def due_same')
s = swap(s, 'out', UPDATE, 'def out_is'); s = swap(s, 'hands', HANDS, 'law hands_is')
# the side q goes along
a = s.index('def due_same'); h, b = s[:a], s[a:]
b = b.replace('Game.South{}', 'q').replace('offer(o)', 'offer(o, q)').replace('nothing()', 'nothing(q)')
for n in 'due_same seek_same early_same scan_same due_none seek_none scan_none'.split():
    b = re.sub(rf'(def {n}\([^\n]*?)(, \+parts: )', r'\1, +q: Game.Rot\2', b)
    b = with_side(b, n)
b = b.replace('wants_same(o, to, dir, parts', 'wants_same(o, to, dir, q, parts').replace('wants_none(to, dir, parts', 'wants_none(to, dir, q, parts')
b = swap(b, 'wants_none', wants_none(), 'def due_none')
c = b.index('law hands_is'); d = b[c:]
d = d.replace('  for +parts:', '  for +q: Game.Rot\n  for +parts:').replace('turn, count, parts, t, me, near, w)', 'turn, count, q, parts, t, me, near, w)').replace('def hands_is(o, n, take, turn, count, parts', 'def hands_is(o, n, take, turn, count, q, parts')
d = d.replace('count, near, w, v, h)', 'count, near, w, v, h)').replace('turn, count, q, parts, t, me, near, w), Mo', 'turn, count, parts, t, me, near, w), Mo')
s = h + b[:c] + d
(ROOT / 'model/GenPhaseEnd.bend').write_text(s)

LINK = '''# What a linked phase conveyor that holds one kind of item does in an update (GenBlocks.phase_go),
# for any recipe and every plant: nothing on the tick it waits, and on the other it sends an item
# over the link, or its end refuses. Written from PhaseLink.bend by explore/genphase/ends.py.

# ---- Which item it takes next ----

def next_none(m: Nat, +k: Nat, +start: Nat, +late: Bool) -> {G.next_held(G.zeros0(m), k, start, late) == None{} : Maybe<&2, Nat>}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      next_none(p, 1n+k, start, late)

def next_empty(i: Nat, +more: Nat, +k: Nat, +start: Nat, +late: Bool) -> {G.next_held(En.row(i, 0n, more), k, start, late) == None{} : Maybe<&2, Nat>}:
  match i:
    case 0n:
      next_none(more, 1n+k, start, late)
    case 1n+j:
      next_empty(j, more, 1n+k, start, late)

def when(b: Bool, i: Nat) -> Maybe<&2, Nat>:
  match b:
    case True{}:
      Some{i}
    case False{}:
      None{}

def held_when(b: Bool, +k: Nat, -rest: Unit -> Maybe<&2, Nat>, e: {rest(Unit{}) == None{} : Maybe<&2, Nat>}) -> {G.held_or(b, k, rest) == when(b, k) : Maybe<&2, Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      e

def next_full(i: Nat, +n: Nat, +more: Nat, +k: Nat, +start: Nat, +late: Bool) ->
    {G.next_held(En.row(i, 1n+n, more), k, start, late) == when(Bool.not(Bool.xor(Nat.is_le(start, Nat.add(k, i)), late)), Nat.add(k, i)) : Maybe<&2, Nat>}:
  match i:
    case 0n:
      %Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : {G.next_held(En.row(0n, 1n+n, more), k, start, late) == when(Bool.not(Bool.xor(Nat.is_le(start, _), late)), _) : Maybe<&2, Nat>}
      held_when(Bool.not(Bool.xor(Nat.is_le(start, k), late)), k, u => G.next_held(G.zeros0(more), 1n+k, start, late), next_none(more, 1n+k, start, late))
    case 1n++j:
      %Equal.sym(Nat, Nat.add(k, 1n+j), 1n+Nat.add(k, j), A.add_succ(k, j)) :
        {G.next_held(En.row(j, 1n+n, more), 1n+k, start, late) == when(Bool.not(Bool.xor(Nat.is_le(start, _), late)), _) : Maybe<&2, Nat>}
      next_full(j, n, more, 1n+k, start, late)

def one_of(b: Bool, +i: Nat, +xs: +List<Nat>, +take: Nat, e: {G.next_held(xs, 0n, take, False{}) == when(Bool.not(Bool.xor(b, False{})), i) : Maybe<&2, Nat>}) ->
    {G.or_before(when(Bool.not(Bool.xor(b, True{})), i), xs, take) == Some{i} : Maybe<&2, Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      e

def length_none(m: Nat) -> {List.length(&2, Nat, G.zeros0(m)) == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, x => 1n+x, List.length(&2, Nat, G.zeros0(p)), p, length_none(p))

def length_row(i: Nat, +n: Nat, +more: Nat) -> {List.length(&2, Nat, En.row(i, n, more)) == Nat.add(i, 1n+more) : Nat}:
  match i:
    case 0n:
      Equal.cong(Nat, Nat, x => 1n+x, List.length(&2, Nat, G.zeros0(more)), more, length_none(more))
    case 1n+j:
      Equal.cong(Nat, Nat, x => 1n+x, List.length(&2, Nat, En.row(j, n, more)), Nat.add(j, 1n+more), length_row(j, n, more))

# The item taken next, once this one was taken.
def past(o: En.Ore) -> Nat:
  match o:
    case En.Ore{+at, more}:
      G.wrapped(at, Nat.add(at, 1n+more))

def takes_none(o: En.Ore, +take: Nat) -> {G.take_next(take, En.held(o, 0n)) == G.Taken{None{}, En.held(o, 0n), take} : G.Taken}:
  match o:
    case En.Ore{+at, +more}:
      +xs = {En.row(at, 0n, more) : +List<Nat>}
      %Equal.sym(Maybe<&2, Nat>, G.next_held(xs, 0n, take, True{}), None{}, next_empty(at, more, 0n, take, True{})) :
        {G.taken_at(G.or_before(_, xs, take), xs, take) == G.Taken{None{}, xs, take} : G.Taken}
      %Equal.sym(Maybe<&2, Nat>, G.next_held(xs, 0n, take, False{}), None{}, next_empty(at, more, 0n, take, False{})) :
        {G.taken_at(_, xs, take) == G.Taken{None{}, xs, take} : G.Taken}
      {==}

def takes_some(o: En.Ore, +k: Nat, +take: Nat) -> {G.take_next(take, En.held(o, 1n+k)) == G.Taken{Some{En.item(o)}, En.held(o, k), past(o)} : G.Taken}:
  match o:
    case En.Ore{+at, +more}:
      +xs = {En.row(at, 1n+k, more) : +List<Nat>}
      +end = {G.Taken{Some{at}, En.row(at, k, more), G.wrapped(at, Nat.add(at, 1n+more))} : G.Taken}
      %Equal.sym(Maybe<&2, Nat>, G.next_held(xs, 0n, take, True{}), when(Bool.not(Bool.xor(Nat.is_le(take, at), True{})), at), next_full(at, k, more, 0n, take, True{})) :
        {G.taken_at(G.or_before(_, xs, take), xs, take) == end : G.Taken}
      %Equal.sym(Maybe<&2, Nat>, G.or_before(when(Bool.not(Bool.xor(Nat.is_le(take, at), True{})), at), xs, take), Some{at},
          one_of(Nat.is_le(take, at), at, xs, take, next_full(at, k, more, 0n, take, False{}))) :
        {G.taken_at(_, xs, take) == end : G.Taken}
      %Equal.sym(+List<Nat>, G.less_at(xs, at), En.row(at, k, more), En.row_less(at, k, more)) : {G.Taken{Some{at}, _, G.wrapped(at, List.length(&2, Nat, xs))} == end : G.Taken}
      %Equal.sym(Nat, List.length(&2, Nat, xs), Nat.add(at, 1n+more), length_row(at, 1n+k, more)) : {G.Taken{Some{at}, En.row(at, k, more), G.wrapped(at, _)} == end : G.Taken}
      {==}

# ---- The update ----

def links(now: Bool, o: En.Ore, n: Nat, take: Nat, turn: Nat, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, me: Nat, to: Nat, dir: Game.Rot, w: G.Work) -> G.Moved:
  G.phase_go(now, count, take, En.held(o, n), turn, parts, t, me, to, dir, w)

'''
BACK = '''def back(got: Maybe<&2, G.Work>, +o: En.Ore, k: Nat, tk: Nat, turn: Nat, count: Nat, w: G.Work) -> G.Moved:
  G.phase_back(got, En.item(o), En.held(o, k), tk, turn, count, w)

def back_none(+o: En.Ore, +k: Nat, +tk: Nat, +turn: Nat, +count: Nat, +w: G.Work) ->
    {back(None{}, o, k, tk, turn, count, w) == G.Moved{En.stock(o, 1n+k, tk, turn, count, True{}), w} : G.Moved}:
  Equal.cong(+List<Nat>, G.Moved, x => G.Moved{G.Stock{x, tk, turn, Nil{}, count, True{}}, w}, G.more_at(En.held(o, k), En.item(o)), En.held(o, 1n+k), En.held_more(o, k))

def back_some(+o: En.Ore, +v: G.Work, +k: Nat, +tk: Nat, +turn: Nat, +count: Nat, +w: G.Work) ->
    {back(Some{v}, o, k, tk, turn, count, w) == G.Moved{En.stock(o, k, tk, turn, count, True{}), v} : G.Moved}:
  {==}

'''
GO = '''def go_none(+o: En.Ore, +take: Nat, +turn: Nat, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    {links(True{}, o, 0n, take, turn, count, parts, t, me, to, dir, w) == G.Moved{En.stock(o, 0n, take, turn, Nat.sub(count, 2n), True{}), w} : G.Moved}:
  %Equal.sym(G.Taken, G.take_next(take, En.held(o, 0n)), G.Taken{None{}, En.held(o, 0n), take}, takes_none(o, take)) :
    {G.phase_sent(_, Nat.sub(count, 2n), turn, parts, t, me, to, dir, w) == G.Moved{En.stock(o, 0n, take, turn, Nat.sub(count, 2n), True{}), w} : G.Moved}
  {==}

def go_some(+o: En.Ore, +take: Nat, +k: Nat, +turn: Nat, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    {links(True{}, o, 1n+k, take, turn, count, parts, t, me, to, dir, w) ==
      back(G.give(parts, t, Some{to}, dir, B.linked(me), En.item(o), w), o, k, past(o), turn, Nat.sub(count, 2n), w) : G.Moved}:
  %Equal.sym(G.Taken, G.take_next(take, En.held(o, 1n+k)), G.Taken{Some{En.item(o)}, En.held(o, k), past(o)}, takes_some(o, k, take)) :
    {G.phase_sent(_, Nat.sub(count, 2n), turn, parts, t, me, to, dir, w) ==
      back(G.give(parts, t, Some{to}, dir, B.linked(me), En.item(o), w), o, k, past(o), turn, Nat.sub(count, 2n), w) : G.Moved}
  {==}

def waits(+o: En.Ore, +n: Nat, +take: Nat, +turn: Nat, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    {links(False{}, o, n, take, turn, count, parts, t, me, to, dir, w) == G.Moved{En.stock(o, n, take, turn, count, True{}), w} : G.Moved}:
  {==}

'''
s = port((ROOT / 'model/PhaseLink.bend').read_text(), [('Moves', 'GenMoves'), ('PhaseEnd', 'GenPhaseEnd')]).replace('import Base\n', 'import Base\nimport ./Arith.bend as A\n')
s = s[:s.index('# What a linked')] + LINK + s[s.index('def door('):]
s = swap(s, 'back', BACK, 'def back_is')
s = s[:s.index('def after(')] + GO + s[s.index('law sends_is'):].replace('(after(take), Inl', '(take, Inl')
(ROOT / 'model/GenPhaseLink.bend').write_text(s)
