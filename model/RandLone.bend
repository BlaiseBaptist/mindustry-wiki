import Base
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandBlocks.bend as X
import ./RandSide.bend as S

# How a part of a print runs on its own.
#
# It runs as a print (RandBlocks.run) but for one thing. The game keeps one list of all blocks
# that are updated, for the whole print. When a belt falls asleep it leaves the list, and the last
# block of the list takes its place (Machine.swap). So a belt of one part that falls asleep can
# change the order in which the other part's blocks come. Here the outside says when that
# happens (Stir): a part on its own runs the same, whatever its neighbours' belts do.

# before: how often the last block of the list is moved to the front before the next visit.
# swap: whether that happens too if this visit puts a belt to sleep.
type Stir is Data:
  Stir{before: Nat, swap: Bool}

def shifts(n: Nat, todo: +List<Nat>) -> +List<Nat>:
  match n:
    case 0n:
      todo
    case 1n+k:
      M.swap(shifts(k, todo))

def swap_if(yes: Bool, todo: +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      M.swap(todo)
    case False{}:
      todo

def requeue(gone: Bool, swap: Bool, c: G.Cell, +i: Nat, w: G.Work) -> G.Work:
  match gone w:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      G.Work{S.set(cells, i, c), done, swap_if(swap, todo), sold, wrong, lost}
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      G.Work{S.set(cells, i, c), i <> done, todo, sold, wrong, lost}

def settle(swap: Bool, i: Nat, r: G.Moved) -> G.Work:
  match r:
    case G.Moved{+c, w}:
      requeue(G.cell_asleep(c), swap, c, i, w)

def visit(swap: Bool, item: Maybe<&2, Nat>, cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work) -> G.Work:
  match cell:
    case None{}:
      match w:
        case G.Work{cells, done, todo, sold, wrong, lost}:
          G.Work{cells, i <> done, todo, sold, wrong, True{}}
    case Some{c}:
      settle(swap, i, X.update(item, part, c, parts, t, i, w))

# The visit of the first block in the list.
def turn(swap: Bool, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +t: B.Tick, todo: +List<Nat>, w: G.Work) -> G.Work:
  match todo w:
    case Nil{} w:
      w
    case Con{+i, rest} G.Work{+cells, done, old, sold, wrong, lost}:
      visit(swap, X.item_at(items, i), S.get(cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, rest, sold, wrong, lost})

def todo_of(w: G.Work) -> +List<Nat>:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      todo

# One visit for each stir.
def goes(stirs: +List<Stir>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +t: B.Tick, +w: G.Work) -> G.Work:
  match stirs:
    case Nil{}:
      w
    case Con{Stir{before, swap}, r}:
      goes(r, items, parts, t, turn(swap, items, parts, t, shifts(before, todo_of(w)), w))

def none_left(todo: +List<Nat>) -> Bool:
  match todo:
    case Nil{}:
      True{}
    case Con{i, r}:
      False{}

# No stir too many: each of them had a block to visit.
def used(stirs: +List<Stir>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +t: B.Tick, +w: G.Work) -> Bool:
  match stirs:
    case Nil{}:
      True{}
    case Con{Stir{+before, +swap}, r}:
      Bool.not(none_left(todo_of(w))) && used(r, items, parts, t, turn(swap, items, parts, t, shifts(before, todo_of(w)), w))

# After the last visit. What is left over then would be a fault, as in RandBlocks.run.
def ended(last: Nat, w: G.Work) -> G.Work:
  match w:
    case G.Work{cells, done, +todo, sold, wrong, lost}:
      G.Work{cells, done, shifts(last, todo), sold, wrong, lost || Bool.not(none_left(todo))}

# ---- A whole tick of a part ----

# What a part is between ticks. got: what its own outlets gave in the last tick.
type Half is Data:
  Half{cells: +List<G.Cell>, order: +List<Nat>, levels: +List<Nat>, fault: Bool, got: +List<+List<Nat>>}

# What the outside does in a tick: the stirs, and how often the last block is moved after them.
type Air is Data:
  Air{stirs: +List<Stir>, last: Nat}

def stirs_of(a: Air) -> +List<Stir>:
  match a:
    case Air{stirs, last}:
      stirs

def last_of(a: Air) -> Nat:
  match a:
    case Air{stirs, last}:
      last

def shut_day(l: X.Shelf, order: +List<Nat>, levels: +List<Nat>, fault: Bool) -> Half:
  match l:
    case X.Shelf{got, cells}:
      Half{cells, order, levels, fault, got}

# As RandBlocks.close.
def close(levels: +List<Nat>, w: G.Work, fault: Bool) -> Half:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      shut_day(X.empty_jars(cells), List.reverse.go(&2, Nat, done, todo), levels, fault || (lost || wrong))

def levels_of(p: G.Pour) -> +List<Nat>:
  match p:
    case G.Pour{levels, w}:
      levels

def fault_of(h: Half) -> Bool:
  match h:
    case Half{cells, order, levels, fault, got}:
      fault

# Its own feeds come first, as in the whole print.
def begun(+feeds: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, h: Half) -> G.Pour:
  match h:
    case Half{cells, order, +levels, fault, got}:
      G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})

def visited(a: Air, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +t: B.Tick, +w: G.Work) -> G.Work:
  match a:
    case Air{stirs, last}:
      ended(last, goes(stirs, items, parts, t, w))

# items: what is drawn in this tick. feeds: those of this part.
def tick(+a: Air, +items: +List<Maybe<&2, Nat>>, +feeds: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +h: Half) -> Half:
  +p = begun(feeds, parts, t, h)
  close(levels_of(p), visited(a, items, parts, t, G.work_of(p)), fault_of(h))

# Each stir had a block to visit.
def fits(a: Air, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +t: B.Tick, +w: G.Work) -> Bool:
  match a:
    case Air{stirs, last}:
      used(stirs, items, parts, t, w)

# Are there blocks left over after the last visit?
def over(a: Air, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +t: B.Tick, +w: G.Work) -> Bool:
  match a:
    case Air{stirs, last}:
      Bool.not(none_left(todo_of(goes(stirs, items, parts, t, w))))

def visits(a: Air) -> Nat:
  match a:
    case Air{stirs, last}:
      List.length(&2, Stir, stirs)
