import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Timing.bend as T

# Two feeds into two different bridges or phase conveyors commute: a plant that
# takes them in the other order, with the two backlogs exchanged, runs the same for
# ever (flip_tick). A bridge never sleeps, so an item in it moves no block in the
# update order. For belts it is false: tests/model/rename_ports.bend.

# ---- Lists ----

def set_set(xs: +List<B.Cell>, i: Nat, +a: B.Cell, +b: B.Cell) -> {List.set(&2, B.Cell, List.set(&2, B.Cell, xs, i, a), i, b) == List.set(&2, B.Cell, xs, i, b) : +List<B.Cell>}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+i:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{+x, +r} 1n++i:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, t => x <> t, List.set(&2, B.Cell, List.set(&2, B.Cell, r, i, a), i, b), List.set(&2, B.Cell, r, i, b), set_set(r, i, a, b))

def set_turn(xs: +List<B.Cell>, i: Nat, j: Nat, +a: B.Cell, +b: B.Cell, +h: M.Yes(Bool.not(Nat.is_eq(i, j)))) ->
    {List.set(&2, B.Cell, List.set(&2, B.Cell, xs, i, a), j, b) == List.set(&2, B.Cell, List.set(&2, B.Cell, xs, j, b), i, a) : +List<B.Cell>}:
  match xs i j:
    case Nil{} 0n 0n:
      {==}
    case Nil{} 0n 1n+j:
      {==}
    case Nil{} 1n+i 0n:
      {==}
    case Nil{} 1n+i 1n+j:
      {==}
    case Con{+x, +r} 0n 0n:
      Empty.absurd({b <> r == a <> r : +List<B.Cell>}, M.clash(h))
    case Con{x, r} 0n 1n+j:
      {==}
    case Con{x, r} 1n+i 0n:
      {==}
    case Con{+x, +r} 1n++i 1n++j:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, t => x <> t, List.set(&2, B.Cell, List.set(&2, B.Cell, r, i, a), j, b), List.set(&2, B.Cell, List.set(&2, B.Cell, r, j, b), i, a), set_turn(r, i, j, a, b, h))

def get_other(xs: +List<B.Cell>, i: Nat, j: Nat, +a: B.Cell, +h: M.Yes(Bool.not(Nat.is_eq(i, j)))) -> {List.get(&2, B.Cell, List.set(&2, B.Cell, xs, i, a), j) == List.get(&2, B.Cell, xs, j) : Maybe<&2, B.Cell>}:
  match xs i j:
    case Nil{} 0n 0n:
      {==}
    case Nil{} 0n 1n+j:
      {==}
    case Nil{} 1n+i 0n:
      {==}
    case Nil{} 1n+i 1n+j:
      {==}
    case Con{+x, +r} 0n 0n:
      Empty.absurd({Some{a} == Some{x} : Maybe<&2, B.Cell>}, M.clash(h))
    case Con{x, r} 0n 1n+j:
      {==}
    case Con{x, r} 1n+i 0n:
      {==}
    case Con{x, +r} 1n++i 1n++j:
      get_other(r, i, j, a, h)

def put_back(m: Maybe<&2, B.Cell>, xs: +List<B.Cell>, i: Nat) -> +List<B.Cell>:
  match m:
    case None{}:
      xs
    case Some{c}:
      List.set(&2, B.Cell, xs, i, c)

def back_down(m: Maybe<&2, B.Cell>, +x: B.Cell, +r: +List<B.Cell>, +i: Nat, +e: {put_back(m, r, i) == r : +List<B.Cell>}) -> {put_back(m, x <> r, 1n+i) == x <> r : +List<B.Cell>}:
  match m:
    case None{}:
      {==}
    case Some{+c}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, t => x <> t, List.set(&2, B.Cell, r, i, c), r, e)

def set_get(xs: +List<B.Cell>, i: Nat, +c: B.Cell) -> {put_back(List.get(&2, B.Cell, xs, i), xs, i) == xs : +List<B.Cell>}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+i:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{+x, +r} 1n++i:
      back_down(List.get(&2, B.Cell, r, i), x, r, i, set_get(r, i, c))

# Place i is in the list.
def wide(m: Maybe<&2, B.Cell>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{c}:
      True{}

def get_set(xs: +List<B.Cell>, i: Nat, +c: B.Cell, +h: M.Yes(wide(List.get(&2, B.Cell, xs, i)))) -> {List.get(&2, B.Cell, List.set(&2, B.Cell, xs, i, c), i) == Some{c} : Maybe<&2, B.Cell>}:
  match xs i:
    case Nil{} 0n:
      Empty.absurd({None{} == Some{c} : Maybe<&2, B.Cell>}, M.clash(h))
    case Nil{} 1n+i:
      Empty.absurd({None{} == Some{c} : Maybe<&2, B.Cell>}, M.clash(h))
    case Con{x, r} 0n:
      {==}
    case Con{x, +r} 1n++i:
      get_set(r, i, c, h)

# ---- One item handed to a bridge ----

def write(+i: Nat, m: Maybe<&2, B.Cell>, w: B.Work) -> B.Work:
  match m w:
    case None{} w:
      w
    case Some{c} B.Work{cells, done, todo, sold, wrong, lost}:
      B.Work{List.set(&2, B.Cell, cells, i, c), done, todo, sold, wrong, lost}

def lift(+i: Nat, +w: B.Work, m: Maybe<&2, B.Cell>) -> Maybe<&2, B.Work>:
  match m:
    case None{}:
      None{}
    case Some{c}:
      Some{write(i, Some{c}, w)}

def is_span(part: Maybe<&2, B.Part>) -> Bool:
  match part:
    case Some{B.Span{phase, powered, to, open, near}}:
      True{}
    case o:
      False{}

def tock_same(m: Maybe<&2, B.Cell>, +p0: Bool, +p1: Bool, +p2: Maybe<&2, B.Way>, +p3: B.Sides, +p4: +List<B.Way>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool) -> {B.take(Some{B.Span{p0, p1, p2, p3, p4}}, m, dir, f, item, tock) == B.take(Some{B.Span{p0, p1, p2, p3, p4}}, m, dir, f, item, False{}) : Maybe<&2, B.Cell>}:
  match m:
    case None{}:
      {==}
    case Some{B.Belt{+c0, +c1, +c2}}:
      {==}
    case Some{B.Smelt{+c0, +c1, +c2, +c3, +c4}}:
      {==}
    case Some{B.Held{+c0, +c1, +c2, +c3, +c4, +c5, +c6}}:
      {==}
    case Some{B.Lanes{+c0, +c1, +c2, +c3, +c4}}:
      {==}
    case Some{B.Stock{+c0, +c1, +c2, +c3, +c4, +c5, +c6, +c7}}:
      {==}
    case Some{B.Flips{+c0, +c1, +c2, +c3}}:
      {==}
    case Some{B.Lift{+c0, +c1, +c2}}:
      {==}
    case Some{B.Tray{+c0, +c1, +c2, +c3, +c4, +c5}}:
      {==}
    case Some{B.Still{}}:
      {==}

def none_some(-X: Data, +c: B.Cell, e: {None{} == Some{c} : Maybe<&2, B.Cell>}) -> X:
  Empty.absurd(X, M.clash(Equal.cong(Maybe<&2, B.Cell>, Bool, m => wide(m), None{}, Some{c}, e)))

def awake(m: Maybe<&2, B.Cell>, +p0: Bool, +p1: Bool, +p2: Maybe<&2, B.Way>, +p3: B.Sides, +p4: +List<B.Way>, +dir: Game.Rot, +f: B.From, +item: M.Item, +c: B.Cell, +e: {B.take(Some{B.Span{p0, p1, p2, p3, p4}}, m, dir, f, item, False{}) == Some{c} : Maybe<&2, B.Cell>}) -> M.Both({B.asleep(m) == False{} : Bool}, M.Yes(wide(m))):
  match m:
    case None{}:
      none_some(M.Both({False{} == False{} : Bool}, M.Yes(False{})), c, e)
    case Some{B.Belt{+c0, +c1, +c2}}:
      none_some(M.Both({B.asleep(Some{B.Belt{c0, c1, c2}}) == False{} : Bool}, M.Yes(True{})), c, e)
    case Some{B.Smelt{+c0, +c1, +c2, +c3, +c4}}:
      none_some(M.Both({B.asleep(Some{B.Smelt{c0, c1, c2, c3, c4}}) == False{} : Bool}, M.Yes(True{})), c, e)
    case Some{B.Held{+c0, +c1, +c2, +c3, +c4, +c5, +c6}}:
      none_some(M.Both({B.asleep(Some{B.Held{c0, c1, c2, c3, c4, c5, c6}}) == False{} : Bool}, M.Yes(True{})), c, e)
    case Some{B.Lanes{+c0, +c1, +c2, +c3, +c4}}:
      none_some(M.Both({B.asleep(Some{B.Lanes{c0, c1, c2, c3, c4}}) == False{} : Bool}, M.Yes(True{})), c, e)
    case Some{B.Stock{+c0, +c1, +c2, +c3, +c4, +c5, +c6, +c7}}:
      ({==}, {==})
    case Some{B.Flips{+c0, +c1, +c2, +c3}}:
      none_some(M.Both({B.asleep(Some{B.Flips{c0, c1, c2, c3}}) == False{} : Bool}, M.Yes(True{})), c, e)
    case Some{B.Lift{+c0, +c1, +c2}}:
      none_some(M.Both({B.asleep(Some{B.Lift{c0, c1, c2}}) == False{} : Bool}, M.Yes(True{})), c, e)
    case Some{B.Tray{+c0, +c1, +c2, +c3, +c4, +c5}}:
      none_some(M.Both({B.asleep(Some{B.Tray{c0, c1, c2, c3, c4, c5}}) == False{} : Bool}, M.Yes(True{})), c, e)
    case Some{B.Still{}}:
      none_some(M.Both({B.asleep(Some{B.Still{}}) == False{} : Bool}, M.Yes(True{})), c, e)

def put_is(+i: Nat, +c: B.Cell, w: B.Work) -> {B.put(i, c, False{}, w) == write(i, Some{c}, w) : B.Work}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def left(-X: Data, -Y: Data, h: M.Both(X, Y)) -> X:
  (a, b) = h
  a

def right(-X: Data, -Y: Data, h: M.Both(X, Y)) -> Y:
  (a, b) = h
  b

def sent_is(g: Maybe<&2, B.Cell>, +m: Maybe<&2, B.Cell>, +p0: Bool, +p1: Bool, +p2: Maybe<&2, B.Way>, +p3: B.Sides, +p4: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work,
  +ep: {B.part_at(parts, Some{i}) == Some{B.Span{p0, p1, p2, p3, p4}} : Maybe<&2, B.Part>}, +ec: {B.cell_at(B.cells_of(w), Some{i}) == m : Maybe<&2, B.Cell>}, +eg: {B.take(Some{B.Span{p0, p1, p2, p3, p4}}, m, dir, f, item, False{}) == g : Maybe<&2, B.Cell>}) ->
    {B.sent(B.taken(g), parts, t, Some{i}, dir, f, item, w) == lift(i, w, g) : Maybe<&2, B.Work>}:
  match g:
    case None{}:
      {==}
    case Some{+c}:
      +a = {awake(m, p0, p1, p2, p3, p4, dir, f, item, c, eg) : M.Both({B.asleep(m) == False{} : Bool}, M.Yes(wide(m)))}
      +end = write(i, Some{c}, w)
      %Equal.sym(Maybe<&2, B.Part>, B.part_at(parts, Some{i}), Some{B.Span{p0, p1, p2, p3, p4}}, ep) : {Some{B.hand(3n, parts, t, Some{i}, _, B.cell_at(B.cells_of(w), Some{i}), dir, f, item, w)} == Some{end} : Maybe<&2, B.Work>}
      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(w), Some{i}), m, ec) : {Some{B.stored(B.take(Some{B.Span{p0, p1, p2, p3, p4}}, _, dir, f, item, B.tock_of(t)), B.asleep(_), Some{i}, w)} == Some{end} : Maybe<&2, B.Work>}
      %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Span{p0, p1, p2, p3, p4}}, m, dir, f, item, B.tock_of(t)), B.take(Some{B.Span{p0, p1, p2, p3, p4}}, m, dir, f, item, False{}), tock_same(m, p0, p1, p2, p3, p4, dir, f, item, B.tock_of(t))) : {Some{B.stored(_, B.asleep(m), Some{i}, w)} == Some{end} : Maybe<&2, B.Work>}
      %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Span{p0, p1, p2, p3, p4}}, m, dir, f, item, False{}), Some{c}, eg) : {Some{B.stored(_, B.asleep(m), Some{i}, w)} == Some{end} : Maybe<&2, B.Work>}
      %Equal.sym(Bool, B.asleep(m), False{}, left({B.asleep(m) == False{} : Bool}, M.Yes(wide(m)), a)) : {Some{B.stored(Some{c}, _, Some{i}, w)} == Some{end} : Maybe<&2, B.Work>}
      Equal.cong(B.Work, Maybe<&2, B.Work>, v => Some{v}, B.put(i, c, False{}, w), end, put_is(i, c, w))

def give_is(part: Maybe<&2, B.Part>, +m: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h: M.Yes(is_span(part)),
  +ep: {B.part_at(parts, Some{i}) == part : Maybe<&2, B.Part>}, +ec: {B.cell_at(B.cells_of(w), Some{i}) == m : Maybe<&2, B.Cell>}) -> {B.give(parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(part, m, dir, f, item, False{})) : Maybe<&2, B.Work>}:
  match part:
    case None{}:
      Empty.absurd({B.give(parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(None{}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}, M.clash(h))
    case Some{B.Track{+p0, +p1, +p2, +p3, +p4}}:
      Empty.absurd({B.give(parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(Some{B.Track{p0, p1, p2, p3, p4}}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}, M.clash(h))
    case Some{B.Oven{+p0, +p1, +p2, +p3}}:
      Empty.absurd({B.give(parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(Some{B.Oven{p0, p1, p2, p3}}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}, M.clash(h))
    case Some{B.Hub{+p0}}:
      Empty.absurd({B.give(parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(Some{B.Hub{p0}}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}, M.clash(h))
    case Some{B.Cross{+p0}}:
      Empty.absurd({B.give(parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(Some{B.Cross{p0}}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}, M.clash(h))
    case Some{B.Span{+p0, +p1, +p2, +p3, +p4}}:
      %Equal.sym(Maybe<&2, B.Part>, B.part_at(parts, Some{i}), Some{B.Span{p0, p1, p2, p3, p4}}, ep) : {B.sent(B.accepts(3n, parts, B.cells_of(w), Some{i}, _, B.cell_at(B.cells_of(w), Some{i}), dir, f, item), parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(Some{B.Span{p0, p1, p2, p3, p4}}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}
      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(w), Some{i}), m, ec) : {B.sent(B.taken(B.take(Some{B.Span{p0, p1, p2, p3, p4}}, _, dir, f, item, False{})), parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(Some{B.Span{p0, p1, p2, p3, p4}}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}
      sent_is(B.take(Some{B.Span{p0, p1, p2, p3, p4}}, m, dir, f, item, False{}), m, p0, p1, p2, p3, p4, parts, t, i, dir, f, item, w, ep, ec, {==})
    case Some{B.Gate{+p0, +p1, +p2}}:
      Empty.absurd({B.give(parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(Some{B.Gate{p0, p1, p2}}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}, M.clash(h))
    case Some{B.Lifter{+p0, +p1, +p2}}:
      Empty.absurd({B.give(parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(Some{B.Lifter{p0, p1, p2}}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}, M.clash(h))
    case Some{B.Stack{+p0, +p1, +p2}}:
      Empty.absurd({B.give(parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(Some{B.Stack{p0, p1, p2}}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}, M.clash(h))
    case Some{B.Sink{}}:
      Empty.absurd({B.give(parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(Some{B.Sink{}}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}, M.clash(h))
    case Some{B.Fixed{}}:
      Empty.absurd({B.give(parts, t, Some{i}, dir, f, item, w) == lift(i, w, B.take(Some{B.Fixed{}}, m, dir, f, item, False{})) : Maybe<&2, B.Work>}, M.clash(h))

def took_wide(part: Maybe<&2, B.Part>, +m: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +c: B.Cell, +h: M.Yes(is_span(part)), +e: {B.take(part, m, dir, f, item, False{}) == Some{c} : Maybe<&2, B.Cell>}) -> M.Yes(wide(m)):
  match part:
    case None{}:
      Empty.absurd(M.Yes(wide(m)), M.clash(h))
    case Some{B.Track{+p0, +p1, +p2, +p3, +p4}}:
      Empty.absurd(M.Yes(wide(m)), M.clash(h))
    case Some{B.Oven{+p0, +p1, +p2, +p3}}:
      Empty.absurd(M.Yes(wide(m)), M.clash(h))
    case Some{B.Hub{+p0}}:
      Empty.absurd(M.Yes(wide(m)), M.clash(h))
    case Some{B.Cross{+p0}}:
      Empty.absurd(M.Yes(wide(m)), M.clash(h))
    case Some{B.Span{+p0, +p1, +p2, +p3, +p4}}:
      right({B.asleep(m) == False{} : Bool}, M.Yes(wide(m)), awake(m, p0, p1, p2, p3, p4, dir, f, item, c, e))
    case Some{B.Gate{+p0, +p1, +p2}}:
      Empty.absurd(M.Yes(wide(m)), M.clash(h))
    case Some{B.Lifter{+p0, +p1, +p2}}:
      Empty.absurd(M.Yes(wide(m)), M.clash(h))
    case Some{B.Stack{+p0, +p1, +p2}}:
      Empty.absurd(M.Yes(wide(m)), M.clash(h))
    case Some{B.Sink{}}:
      Empty.absurd(M.Yes(wide(m)), M.clash(h))
    case Some{B.Fixed{}}:
      Empty.absurd(M.Yes(wide(m)), M.clash(h))

# ---- One feed in a tick ----

# A feed's backlog, how many items it placed, and the cell it feeds.
type Soak is Data:
  Soak{level: Nat, count: Nat, cell: Maybe<&2, B.Cell>}

def asked(ripe: Bool, got: Maybe<&2, B.Cell>) -> Maybe<&2, B.Cell>:
  match ripe:
    case True{}:
      got
    case False{}:
      None{}

def grown(got: Maybe<&2, B.Cell>, level: Nat, unit: Nat, count: Nat, m: Maybe<&2, B.Cell>) -> Soak:
  match got:
    case None{}:
      Soak{level, count, m}
    case Some{c}:
      Soak{Nat.sub(level, unit), 1n+count, Some{c}}

def soak(n: Nat, +part: Maybe<&2, B.Part>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, s: Soak) -> Soak:
  match n:
    case 0n:
      s
    case 1n+p:
      match s:
        case Soak{+level, count, +m}:
          soak(p, part, dir, back, unit, item, grown(asked(Nat.is_le(unit, level), B.take(part, m, dir, B.supply(back), item, False{})), level, unit, count, m))

def dress(+i: Nat, +w: B.Work, s: Soak) -> B.Fill:
  match s:
    case Soak{level, count, m}:
      B.Fill{level, count, write(i, m, w)}

def ripe_is(ripe: Bool, +part: Maybe<&2, B.Part>, +m: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h: M.Yes(is_span(part)),
  +ep: {B.part_at(parts, Some{i}) == part : Maybe<&2, B.Part>}, +ec: {B.cell_at(B.cells_of(w), Some{i}) == m : Maybe<&2, B.Cell>}) ->
    {B.ripe_give(ripe, parts, t, Some{i}, dir, f, item, w) == lift(i, w, asked(ripe, B.take(part, m, dir, f, item, False{}))) : Maybe<&2, B.Work>}:
  match ripe:
    case True{}:
      give_is(part, m, parts, t, i, dir, f, item, w, h, ep, ec)
    case False{}:
      {==}

def asked_some(ripe: Bool, +g: Maybe<&2, B.Cell>, +c: B.Cell, e: {asked(ripe, g) == Some{c} : Maybe<&2, B.Cell>}) -> {g == Some{c} : Maybe<&2, B.Cell>}:
  match ripe:
    case True{}:
      e
    case False{}:
      none_some({g == Some{c} : Maybe<&2, B.Cell>}, c, e)

def write_write(+i: Nat, m: Maybe<&2, B.Cell>, +c: B.Cell, w: B.Work) -> {write(i, Some{c}, write(i, m, w)) == write(i, Some{c}, w) : B.Work}:
  match m w:
    case None{} w:
      {==}
    case Some{+a} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      Equal.cong(+List<B.Cell>, B.Work, x => B.Work{x, done, todo, sold, wrong, lost}, List.set(&2, B.Cell, List.set(&2, B.Cell, cells, i, a), i, c), List.set(&2, B.Cell, cells, i, c), set_set(cells, i, a, c))

def written(+i: Nat, +c: B.Cell, w: B.Work, +h: M.Yes(wide(B.cell_at(B.cells_of(w), Some{i})))) -> {B.cell_at(B.cells_of(write(i, Some{c}, w)), Some{i}) == Some{c} : Maybe<&2, B.Cell>}:
  match w:
    case B.Work{+cells, done, todo, sold, wrong, lost}:
      get_set(cells, i, c, h)

def fill_go(got: Maybe<&2, B.Cell>, +p: Nat, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +level: Nat, +count: Nat, +m: Maybe<&2, B.Cell>, +w: B.Work,
  +ec: {B.cell_at(B.cells_of(write(i, m, w)), Some{i}) == m : Maybe<&2, B.Cell>}, some: @+c:B.Cell -> {got == Some{c} : Maybe<&2, B.Cell>} -> M.Yes(wide(m)),
  more: @+l:Nat -> @+k:Nat -> @+n:Maybe<&2, B.Cell> -> {B.cell_at(B.cells_of(write(i, n, w)), Some{i}) == n : Maybe<&2, B.Cell>} ->
    {B.fill.go(p, parts, t, Some{i}, dir, back, unit, item, B.Fill{l, k, write(i, n, w)}) == dress(i, w, soak(p, part, dir, back, unit, item, Soak{l, k, n})) : B.Fill}) ->
    {B.fill.go(p, parts, t, Some{i}, dir, back, unit, item, B.fed(lift(i, write(i, m, w), got), level, unit, count, write(i, m, w))) == dress(i, w, soak(p, part, dir, back, unit, item, grown(got, level, unit, count, m))) : B.Fill}:
  match got:
    case None{}:
      more(level, count, m, ec)
    case Some{+c}:
      +v = write(i, m, w)
      +in = {(%Equal.sym(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(v), Some{i}), m, ec) : M.Yes(wide(_)); some(c, {==})) : M.Yes(wide(B.cell_at(B.cells_of(v), Some{i})))}
      +one = {(%write_write(i, m, c, w) : {B.cell_at(B.cells_of(_), Some{i}) == Some{c} : Maybe<&2, B.Cell>}; written(i, c, v, in)) : {B.cell_at(B.cells_of(write(i, Some{c}, w)), Some{i}) == Some{c} : Maybe<&2, B.Cell>}}
      %Equal.sym(B.Work, write(i, Some{c}, v), write(i, Some{c}, w), write_write(i, m, c, w)) :
        {B.fill.go(p, parts, t, Some{i}, dir, back, unit, item, B.Fill{Nat.sub(level, unit), 1n+count, _}) == dress(i, w, soak(p, part, dir, back, unit, item, Soak{Nat.sub(level, unit), 1n+count, Some{c}})) : B.Fill}
      more(Nat.sub(level, unit), 1n+count, Some{c}, one)

def fill_is(n: Nat, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +level: Nat, +count: Nat, +m: Maybe<&2, B.Cell>, +w: B.Work, +h: M.Yes(is_span(part)),
  +ep: {B.part_at(parts, Some{i}) == part : Maybe<&2, B.Part>}, +ec: {B.cell_at(B.cells_of(write(i, m, w)), Some{i}) == m : Maybe<&2, B.Cell>}) ->
    {B.fill.go(n, parts, t, Some{i}, dir, back, unit, item, B.Fill{level, count, write(i, m, w)}) == dress(i, w, soak(n, part, dir, back, unit, item, Soak{level, count, m})) : B.Fill}:
  match n:
    case 0n:
      {==}
    case 1n++p:
      +v = write(i, m, w)
      +ripe = Nat.is_le(unit, level)
      +g = B.take(part, m, dir, B.supply(back), item, False{})
      %Equal.sym(Maybe<&2, B.Work>, B.ripe_give(ripe, parts, t, Some{i}, dir, B.supply(back), item, v), lift(i, v, asked(ripe, g)), ripe_is(ripe, part, m, parts, t, i, dir, B.supply(back), item, v, h, ep, ec)) :
        {B.fill.go(p, parts, t, Some{i}, dir, back, unit, item, B.fed(_, level, unit, count, v)) == dress(i, w, soak(p, part, dir, back, unit, item, grown(asked(ripe, g), level, unit, count, m))) : B.Fill}
      fill_go(asked(ripe, g), p, part, parts, t, i, dir, back, unit, item, level, count, m, w, ec, +c => e => took_wide(part, m, dir, B.supply(back), item, c, h, asked_some(ripe, g, c, e)),
        +l => +k => +q => +f => fill_is(p, part, parts, t, i, dir, back, unit, item, l, k, q, w, h, ep, f))

def self_go(m: Maybe<&2, B.Cell>, +i: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +e: {put_back(m, cells, i) == cells : +List<B.Cell>}) ->
    {write(i, m, B.Work{cells, done, todo, sold, wrong, lost}) == B.Work{cells, done, todo, sold, wrong, lost} : B.Work}:
  match m:
    case None{}:
      {==}
    case Some{+c}:
      Equal.cong(+List<B.Cell>, B.Work, x => B.Work{x, done, todo, sold, wrong, lost}, List.set(&2, B.Cell, cells, i, c), cells, e)

def write_self(+i: Nat, w: B.Work) -> {write(i, B.cell_at(B.cells_of(w), Some{i}), w) == w : B.Work}:
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      self_go(List.get(&2, B.Cell, cells, i), i, cells, done, todo, sold, wrong, lost, set_get(cells, i, B.Still{}))

def capped(unit: Nat, s: Soak) -> Soak:
  match s:
    case Soak{level, count, m}:
      Soak{Nat.min(level, Nat.mul(5n, unit)), count, m}

def capped_is(+unit: Nat, +i: Nat, +w: B.Work, s: Soak) -> {B.capped(unit, dress(i, w, s)) == dress(i, w, capped(unit, s)) : B.Fill}:
  match s:
    case Soak{level, count, m}:
      {==}

# What a feed into cell m of the block part does in a tick.
def drunk(+part: Maybe<&2, B.Part>, +dir: Game.Rot, +back: Nat, +item: M.Item, +rate: Rate.Rate, +level: Nat, +m: Maybe<&2, B.Cell>) -> Soak:
  capped(Rate.den(rate), soak(6n, part, dir, back, Rate.den(rate), item, Soak{Nat.add(Rate.num(rate), level), 0n, m}))

def feed_is(+parts: +List<B.Part>, +t: B.Tick, +i: Nat, +dir: Game.Rot, +back: Nat, +item: M.Item, +rate: Rate.Rate, +level: Nat, +w: B.Work, +h: M.Yes(is_span(B.part_at(parts, Some{i})))) ->
    {B.fill(B.Feed{Some{i}, dir, back, item, rate}, parts, t, level, w) == dress(i, w, drunk(B.part_at(parts, Some{i}), dir, back, item, rate, level, B.cell_at(B.cells_of(w), Some{i}))) : B.Fill}:
  +m = B.cell_at(B.cells_of(w), Some{i})
  +u = Rate.den(rate)
  +part = B.part_at(parts, Some{i})
  +s = soak(6n, part, dir, back, u, item, Soak{Nat.add(Rate.num(rate), level), 0n, m})
  +ew = {write_self(i, w) : {write(i, m, w) == w : B.Work}}
  +ec = {(%Equal.sym(B.Work, write(i, m, w), w, ew) : {B.cell_at(B.cells_of(_), Some{i}) == m : Maybe<&2, B.Cell>}; {==}) : {B.cell_at(B.cells_of(write(i, m, w)), Some{i}) == m : Maybe<&2, B.Cell>}}
  +go = {(%ew : {B.fill.go(6n, parts, t, Some{i}, dir, back, u, item, B.Fill{Nat.add(Rate.num(rate), level), 0n, _}) == dress(i, w, s) : B.Fill}
    fill_is(6n, part, parts, t, i, dir, back, u, item, Nat.add(Rate.num(rate), level), 0n, m, w, h, {==}, ec)) : {B.fill.go(6n, parts, t, Some{i}, dir, back, u, item, B.Fill{Nat.add(Rate.num(rate), level), 0n, w}) == dress(i, w, s) : B.Fill}}
  %Equal.sym(B.Fill, B.fill.go(6n, parts, t, Some{i}, dir, back, u, item, B.Fill{Nat.add(Rate.num(rate), level), 0n, w}), dress(i, w, s), go) : {B.capped(u, _) == dress(i, w, capped(u, s)) : B.Fill}
  capped_is(u, i, w, s)

# ---- Two feeds ----

def write_turn(+i: Nat, +j: Nat, m: Maybe<&2, B.Cell>, n: Maybe<&2, B.Cell>, w: B.Work, +h: M.Yes(Bool.not(Nat.is_eq(i, j)))) -> {write(j, n, write(i, m, w)) == write(i, m, write(j, n, w)) : B.Work}:
  match m n w:
    case None{} None{} w:
      {==}
    case None{} Some{b} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case Some{a} None{} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case Some{+a} Some{+b} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      Equal.cong(+List<B.Cell>, B.Work, x => B.Work{x, done, todo, sold, wrong, lost}, List.set(&2, B.Cell, List.set(&2, B.Cell, cells, i, a), j, b), List.set(&2, B.Cell, List.set(&2, B.Cell, cells, j, b), i, a), set_turn(cells, i, j, a, b, h))

def read_other(+i: Nat, +j: Nat, m: Maybe<&2, B.Cell>, w: B.Work, +h: M.Yes(Bool.not(Nat.is_eq(i, j)))) -> {B.cell_at(B.cells_of(write(i, m, w)), Some{j}) == B.cell_at(B.cells_of(w), Some{j}) : Maybe<&2, B.Cell>}:
  match m w:
    case None{} w:
      {==}
    case Some{+a} B.Work{+cells, done, todo, sold, wrong, lost}:
      get_other(cells, i, j, a, h)

# Both feeds' backlogs and counts, coal's and sand's.
def sum(coal_first: Bool, +i: Nat, +j: Nat, a: Soak, b: Soak, +w: B.Work) -> B.Pour:
  match coal_first a b:
    case True{} Soak{l, c, m} Soak{k, s, n}:
      B.Pour{[l, k], P.plus(c, 0n), P.plus(s, 0n), write(j, n, write(i, m, w))}
    case False{} Soak{l, s, m} Soak{k, c, n}:
      B.Pour{[l, k], P.plus(c, 0n), P.plus(s, 0n), write(j, n, write(i, m, w))}

def kind(coal: Bool) -> M.Item:
  match coal:
    case True{}:
      M.Coal{}
    case False{}:
      M.Sand{}

def work_in(+i: Nat, s: Soak, +w: B.Work) -> B.Work:
  match s:
    case Soak{level, count, m}:
      write(i, m, w)

def work_first(k: Bool, +i: Nat, s: Soak, +w: B.Work) -> {B.work_of(B.absorb(dress(i, w, s), B.Pour{Nil{}, 0n, 0n, w}, kind(k))) == work_in(i, s, w) : B.Work}:
  match k s:
    case True{} Soak{level, count, m}:
      {==}
    case False{} Soak{level, count, m}:
      {==}

def absorbed(k: Bool, +i: Nat, +j: Nat, a: Soak, b: Soak, +w: B.Work) -> {B.absorb(dress(j, work_in(i, a, w), b), B.absorb(dress(i, w, a), B.Pour{Nil{}, 0n, 0n, w}, kind(k)), kind(Bool.not(k))) == sum(k, i, j, a, b, w) : B.Pour}:
  match k a b:
    case True{} Soak{l, c, m} Soak{k2, s, n}:
      {==}
    case False{} Soak{l, c, m} Soak{k2, s, n}:
      {==}

def in_other(+i: Nat, +j: Nat, s: Soak, +w: B.Work, +h: M.Yes(Bool.not(Nat.is_eq(i, j)))) -> {B.cell_at(B.cells_of(work_in(i, s, w)), Some{j}) == B.cell_at(B.cells_of(w), Some{j}) : Maybe<&2, B.Cell>}:
  match s:
    case Soak{level, count, +m}:
      read_other(i, j, m, w, h)

law pour_is:
  for +k: Bool
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +i: Nat
  for +d: Game.Rot
  for +b: Nat
  for +r: Rate.Rate
  for +j: Nat
  for +e: Game.Rot
  for +c: Nat
  for +s: Rate.Rate
  for +levels: +List<Nat>
  for +w: B.Work
  for +h: M.Yes(Bool.not(Nat.is_eq(i, j)))
  for +hi: M.Yes(is_span(B.part_at(parts, Some{i})))
  for +hj: M.Yes(is_span(B.part_at(parts, Some{j})))
  {B.pour([B.Feed{Some{i}, d, b, kind(k), r}, B.Feed{Some{j}, e, c, kind(Bool.not(k)), s}], parts, t, levels, B.Pour{Nil{}, 0n, 0n, w}) ==
    sum(k, i, j, drunk(B.part_at(parts, Some{i}), d, b, kind(k), r, P.head0(levels), B.cell_at(B.cells_of(w), Some{i})), drunk(B.part_at(parts, Some{j}), e, c, kind(Bool.not(k)), s, P.head0(P.tail0(levels)), B.cell_at(B.cells_of(w), Some{j})), w) : B.Pour}

def pour_is(k, parts, t, i, d, b, r, j, e, c, s, levels, w, h, hi, hj):
  +z = {B.Pour{Nil{}, 0n, 0n, w} : B.Pour}
  +f = {B.Feed{Some{i}, d, b, kind(k), r} : B.Feed}
  +g = {B.Feed{Some{j}, e, c, kind(Bool.not(k)), s} : B.Feed}
  +l2 = P.head0(P.tail0(levels))
  +x = drunk(B.part_at(parts, Some{i}), d, b, kind(k), r, P.head0(levels), B.cell_at(B.cells_of(w), Some{i}))
  +end = sum(k, i, j, x, drunk(B.part_at(parts, Some{j}), e, c, kind(Bool.not(k)), s, l2, B.cell_at(B.cells_of(w), Some{j})), w)
  +v = work_in(i, x, w)
  %Equal.sym(B.Fill, B.fill(f, parts, t, P.head0(levels), w), dress(i, w, x), feed_is(parts, t, i, d, b, kind(k), r, P.head0(levels), w, hi)) :
    {B.absorb(B.fill(g, parts, t, l2, B.work_of(B.absorb(_, z, kind(k)))), B.absorb(_, z, kind(k)), kind(Bool.not(k))) == end : B.Pour}
  %Equal.sym(B.Work, B.work_of(B.absorb(dress(i, w, x), z, kind(k))), v, work_first(k, i, x, w)) :
    {B.absorb(B.fill(g, parts, t, l2, _), B.absorb(dress(i, w, x), z, kind(k)), kind(Bool.not(k))) == end : B.Pour}
  %Equal.sym(B.Fill, B.fill(g, parts, t, l2, v), dress(j, v, drunk(B.part_at(parts, Some{j}), e, c, kind(Bool.not(k)), s, l2, B.cell_at(B.cells_of(v), Some{j}))), feed_is(parts, t, j, e, c, kind(Bool.not(k)), s, l2, v, hj)) :
    {B.absorb(_, B.absorb(dress(i, w, x), z, kind(k)), kind(Bool.not(k))) == end : B.Pour}
  %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(v), Some{j}), B.cell_at(B.cells_of(w), Some{j}), in_other(i, j, x, w, h)) :
    {B.absorb(dress(j, v, drunk(B.part_at(parts, Some{j}), e, c, kind(Bool.not(k)), s, l2, _)), B.absorb(dress(i, w, x), z, kind(k)), kind(Bool.not(k))) == end : B.Pour}
  absorbed(k, i, j, x, drunk(B.part_at(parts, Some{j}), e, c, kind(Bool.not(k)), s, l2, B.cell_at(B.cells_of(w), Some{j})), w)

# ---- The plant with its two feeds in the other order ----

def turn(ls: +List<Nat>) -> +List<Nat>:
  +l = ls
  [P.head0(P.tail0(l)), P.head0(l)]

def turn_pour(p: B.Pour) -> B.Pour:
  match p:
    case B.Pour{levels, coal, sand, w}:
      B.Pour{turn(levels), coal, sand, w}

def turn_state(s: B.State) -> B.State:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      B.State{cells, order, turn(levels), clock, warm, fault}

def turn_after(r: B.After) -> B.After:
  match r:
    case B.After{s, report}:
      B.After{turn_state(s), report}

def sum_turn(k: Bool, +i: Nat, +j: Nat, a: Soak, b: Soak, +w: B.Work, +h: M.Yes(Bool.not(Nat.is_eq(i, j)))) -> {sum(Bool.not(k), j, i, b, a, w) == turn_pour(sum(k, i, j, a, b, w)) : B.Pour}:
  match k a b:
    case True{} Soak{+l, +c, +m} Soak{+q, +s, +n}:
      Equal.cong(B.Work, B.Pour, v => B.Pour{[q, l], P.plus(c, 0n), P.plus(s, 0n), v}, write(i, m, write(j, n, w)), write(j, n, write(i, m, w)), Equal.sym(B.Work, write(j, n, write(i, m, w)), write(i, m, write(j, n, w)), write_turn(i, j, m, n, w, h)))
    case False{} Soak{+l, +s, +m} Soak{+q, +c, +n}:
      Equal.cong(B.Work, B.Pour, v => B.Pour{[q, l], P.plus(c, 0n), P.plus(s, 0n), v}, write(i, m, write(j, n, w)), write(j, n, write(i, m, w)), Equal.sym(B.Work, write(j, n, write(i, m, w)), write(i, m, write(j, n, w)), write_turn(i, j, m, n, w, h)))

def close_go(w: B.Work, +levels: +List<Nat>, +coal: Nat, +sand: Nat, +clock: Nat, +fault: Bool) -> {B.close(B.Pour{turn(levels), coal, sand, w}, clock, fault) == turn_after(B.close(B.Pour{levels, coal, sand, w}, clock, fault)) : B.After}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def close_turn(p: B.Pour, +parts: +List<B.Part>, +t: B.Tick, +clock: Nat, +fault: Bool) -> {B.close(B.ran(parts, t, turn_pour(p)), clock, fault) == turn_after(B.close(B.ran(parts, t, p), clock, fault)) : B.After}:
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      close_go(B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, w), levels, coal, sand, clock, fault)

# A coal feed and a sand feed, into two different bridges or phase conveyors.
def inlet(+i: Nat, +d: Game.Rot, +b: Nat, +k: Bool, +r: Rate.Rate) -> B.Feed:
  B.Feed{Some{i}, d, b, kind(k), r}

# The two of them: places, directions, supply belts, the first one's item, rates.
type Two is Data:
  Two{i: Nat, d: Game.Rot, b: Nat, r: Rate.Rate, j: Nat, e: Game.Rot, c: Nat, s: Rate.Rate, k: Bool}

def feeds(u: Two) -> +List<B.Feed>:
  match u:
    case Two{i, d, b, r, j, e, c, s, +k}:
      [inlet(i, d, b, k, r), inlet(j, e, c, Bool.not(k), s)]

def other(u: Two) -> +List<B.Feed>:
  match u:
    case Two{i, d, b, r, j, e, c, s, +k}:
      [inlet(j, e, c, Bool.not(k), s), inlet(i, d, b, k, r)]

def apt(+parts: +List<B.Part>, u: Two) -> Bool:
  match u:
    case Two{+i, d, b, r, +j, e, c, s, k}:
      Bool.not(Nat.is_eq(i, j)) && (is_span(B.part_at(parts, Some{i})) && is_span(B.part_at(parts, Some{j})))

def eq_turn(i: Nat, j: Nat) -> {Nat.is_eq(i, j) == Nat.is_eq(j, i) : Bool}:
  match i j:
    case 0n 0n:
      {==}
    case 0n 1n+j:
      {==}
    case 1n+i 0n:
      {==}
    case 1n++i 1n++j:
      eq_turn(i, j)

def not_turn(+i: Nat, +j: Nat, h: M.Yes(Bool.not(Nat.is_eq(i, j)))) -> M.Yes(Bool.not(Nat.is_eq(j, i))):
  %eq_turn(i, j) : M.Yes(Bool.not(_))
  h

def not_not(k: Bool) -> {Bool.not(Bool.not(k)) == k : Bool}:
  match k:
    case True{}:
      {==}
    case False{}:
      {==}

def flip_pour(+parts: +List<B.Part>, +t: B.Tick, u: Two, +levels: +List<Nat>, +w: B.Work, +h: M.Yes(apt(parts, u))) ->
    {B.pour(other(u), parts, t, turn(levels), B.Pour{Nil{}, 0n, 0n, w}) == turn_pour(B.pour(feeds(u), parts, t, levels, B.Pour{Nil{}, 0n, 0n, w})) : B.Pour}:
  match u:
    case Two{+i, +d, +b, +r, +j, +e, +c, +s, +k}:
      +pi = B.part_at(parts, Some{i})
      +pj = B.part_at(parts, Some{j})
      +ne = {M.left(Bool.not(Nat.is_eq(i, j)), is_span(pi) && is_span(pj), h) : M.Yes(Bool.not(Nat.is_eq(i, j)))}
      +sp = {M.right(Bool.not(Nat.is_eq(i, j)), is_span(pi) && is_span(pj), h) : M.Yes(is_span(pi) && is_span(pj))}
      +hi = {M.left(is_span(pi), is_span(pj), sp) : M.Yes(is_span(pi))}
      +hj = {M.right(is_span(pi), is_span(pj), sp) : M.Yes(is_span(pj))}
      +z = {B.Pour{Nil{}, 0n, 0n, w} : B.Pour}
      +x = drunk(pi, d, b, kind(k), r, P.head0(levels), B.cell_at(B.cells_of(w), Some{i}))
      +y = drunk(pj, e, c, kind(Bool.not(k)), s, P.head0(P.tail0(levels)), B.cell_at(B.cells_of(w), Some{j}))
      %Equal.sym(B.Pour, B.pour(feeds(Two{i, d, b, r, j, e, c, s, k}), parts, t, levels, z), sum(k, i, j, x, y, w), pour_is(k, parts, t, i, d, b, r, j, e, c, s, levels, w, ne, hi, hj)) :
        {B.pour(other(Two{i, d, b, r, j, e, c, s, k}), parts, t, turn(levels), z) == turn_pour(_) : B.Pour}
      %sum_turn(k, i, j, x, y, w, ne) : {B.pour(other(Two{i, d, b, r, j, e, c, s, k}), parts, t, turn(levels), z) == _ : B.Pour}
      (%not_not(k) : {B.pour([inlet(j, e, c, Bool.not(k), s), inlet(i, d, b, _, r)], parts, t, turn(levels), z) == sum(Bool.not(k), j, i, y, drunk(pi, d, b, kind(_), r, P.head0(levels), B.cell_at(B.cells_of(w), Some{i})), w) : B.Pour}
       pour_is(Bool.not(k), parts, t, j, e, c, s, i, d, b, r, turn(levels), w, not_turn(i, j, ne), hj, hi))

# One tick of the plant with the feeds in the other order.
def flip_tick(+parts: +List<B.Part>, +u: Two, s: B.State, +h: M.Yes(apt(parts, u))) -> {B.tick(B.Plant{parts, other(u)}, turn_state(s)) == turn_after(B.tick(B.Plant{parts, feeds(u)}, s)) : B.After}:
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +w = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      %Equal.sym(B.Pour, B.pour(other(u), parts, t, turn(levels), B.Pour{Nil{}, 0n, 0n, w}), turn_pour(B.pour(feeds(u), parts, t, levels, B.Pour{Nil{}, 0n, 0n, w})), flip_pour(parts, t, u, levels, w, h)) :
        {B.close(B.ran(parts, t, _), now, fault) == turn_after(B.close(B.ran(parts, t, B.pour(feeds(u), parts, t, levels, B.Pour{Nil{}, 0n, 0n, w})), now, fault)) : B.After}
      close_turn(B.pour(feeds(u), parts, t, levels, B.Pour{Nil{}, 0n, 0n, w}), parts, t, now, fault)

# ---- For ever ----

def one(+parts: +List<B.Part>, +u: Two, +s: B.State) -> B.Live:
  B.Live{B.Plant{parts, feeds(u)}, s}

def two(+parts: +List<B.Part>, +u: Two, +s: B.State) -> B.Live:
  B.Live{B.Plant{parts, other(u)}, turn_state(s)}

def state_of(r: B.After) -> B.State:
  match r:
    case B.After{s, report}:
      s

def after_is(+m: B.Plant, r: B.After) -> {B.after(m, r) == B.Live{m, state_of(r)} : B.Live}:
  match r:
    case B.After{s, report}:
      {==}

def turned_state(r: B.After) -> {state_of(turn_after(r)) == turn_state(state_of(r)) : B.State}:
  match r:
    case B.After{s, report}:
      {==}

def later(+parts: +List<B.Part>, +u: Two, +s: B.State) -> B.State:
  state_of(B.tick(B.Plant{parts, feeds(u)}, s))

def step_one(+parts: +List<B.Part>, +u: Two, +s: B.State) -> {B.step(one(parts, u, s)) == one(parts, u, later(parts, u, s)) : B.Live}:
  after_is(B.Plant{parts, feeds(u)}, B.tick(B.Plant{parts, feeds(u)}, s))

def step_two(+parts: +List<B.Part>, +u: Two, +s: B.State, +h: M.Yes(apt(parts, u))) -> {B.step(two(parts, u, s)) == two(parts, u, later(parts, u, s)) : B.Live}:
  +m = {B.Plant{parts, other(u)} : B.Plant}
  +r = B.tick(B.Plant{parts, feeds(u)}, s)
  Equal.trans(B.Live, B.after(m, B.tick(m, turn_state(s))), B.Live{m, state_of(B.tick(m, turn_state(s)))}, B.Live{m, turn_state(state_of(r))}, after_is(m, B.tick(m, turn_state(s))),
    (%Equal.sym(B.After, B.tick(m, turn_state(s)), turn_after(r), flip_tick(parts, u, s, h)) : {B.Live{m, state_of(_)} == B.Live{m, turn_state(state_of(r))} : B.Live}
     Equal.cong(B.State, B.Live, v => B.Live{m, v}, state_of(turn_after(r)), turn_state(state_of(r)), turned_state(r))))

def report_turn(r: B.After) -> {B.report_of(turn_after(r)) == B.report_of(r) : M.Report}:
  match r:
    case B.After{s, report}:
      {==}

def report_same(+parts: +List<B.Part>, +u: Two, +s: B.State, +h: M.Yes(apt(parts, u))) -> {B.report(two(parts, u, s)) == B.report(one(parts, u, s)) : M.Report}:
  +r = B.tick(B.Plant{parts, feeds(u)}, s)
  %Equal.sym(B.After, B.tick(B.Plant{parts, other(u)}, turn_state(s)), turn_after(r), flip_tick(parts, u, s, h)) : {B.report_of(_) == B.report_of(r) : M.Report}
  report_turn(r)

def silicon_same(+parts: +List<B.Part>, +u: Two, +s: B.State, +h: M.Yes(apt(parts, u))) -> {B.silicon(two(parts, u, s)) == B.silicon(one(parts, u, s)) : Nat}:
  Equal.cong(M.Report, Nat, r => M.silicon_in(r), B.report(two(parts, u, s)), B.report(one(parts, u, s)), report_same(parts, u, s, h))

def coal_same(+parts: +List<B.Part>, +u: Two, +s: B.State, +h: M.Yes(apt(parts, u))) -> {B.coal(two(parts, u, s)) == B.coal(one(parts, u, s)) : Nat}:
  Equal.cong(M.Report, Nat, r => M.coal_in(r), B.report(two(parts, u, s)), B.report(one(parts, u, s)), report_same(parts, u, s, h))

def sand_same(+parts: +List<B.Part>, +u: Two, +s: B.State, +h: M.Yes(apt(parts, u))) -> {B.sand(two(parts, u, s)) == B.sand(one(parts, u, s)) : Nat}:
  Equal.cong(M.Report, Nat, r => M.sand_in(r), B.report(two(parts, u, s)), B.report(one(parts, u, s)), report_same(parts, u, s, h))

def dial_turn(+m: B.Plant, +n: B.Plant, s: B.State) -> {L.dial(B.Live{m, turn_state(s)}) == L.dial(B.Live{n, s}) : T.Dial}:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      {==}

def work_same(+parts: +List<B.Part>, +u: Two, +s: B.State, +h: M.Yes(apt(parts, u))) -> {T.work_on(~B.Live, ~B.step, ~L.dial, two(parts, u, s)) == T.work_on(~B.Live, ~B.step, ~L.dial, one(parts, u, s)) : Nat}:
  +p = {B.Plant{parts, feeds(u)} : B.Plant}
  +q = {B.Plant{parts, other(u)} : B.Plant}
  +n = later(parts, u, s)
  +end = T.between(M.Float{}, L.dial(one(parts, u, s)), L.dial(B.step(one(parts, u, s))))
  %Equal.sym(B.Live, B.step(two(parts, u, s)), two(parts, u, n), step_two(parts, u, s, h)) : {T.between(M.Float{}, L.dial(two(parts, u, s)), L.dial(_)) == end : Nat}
  %Equal.sym(B.Live, B.step(one(parts, u, s)), one(parts, u, n), step_one(parts, u, s)) : {T.between(M.Float{}, L.dial(two(parts, u, s)), L.dial(two(parts, u, n))) == T.between(M.Float{}, L.dial(one(parts, u, s)), L.dial(_)) : Nat}
  %Equal.sym(T.Dial, L.dial(two(parts, u, s)), L.dial(one(parts, u, s)), dial_turn(q, p, s)) : {T.between(M.Float{}, _, L.dial(two(parts, u, n))) == T.between(M.Float{}, L.dial(one(parts, u, s)), L.dial(one(parts, u, n))) : Nat}
  Equal.cong(T.Dial, Nat, x => T.between(M.Float{}, L.dial(one(parts, u, s)), x), L.dial(two(parts, u, n)), L.dial(one(parts, u, n)), dial_turn(q, p, n))

def toil(x: B.Live) -> Nat:
  T.work_on(~B.Live, ~B.step, ~L.dial, x)

def toil_same(+parts: +List<B.Part>, +u: Two, +s: B.State, +h: M.Yes(apt(parts, u))) -> {toil(two(parts, u, s)) == toil(one(parts, u, s)) : Nat}:
  work_same(parts, u, s, h)

def made_same(~out: B.Live -> Nat, ~same: @+parts:+List<B.Part> -> @+u:Two -> @+s:B.State -> @+h:M.Yes(apt(parts, u)) -> {out(two(parts, u, s)) == out(one(parts, u, s)) : Nat}, t: Nat, +parts: +List<B.Part>, +u: Two, +s: B.State, +h: M.Yes(apt(parts, u))) ->
    {C.made(~B.Live, ~B.step, ~out, t, two(parts, u, s)) == C.made(~B.Live, ~B.step, ~out, t, one(parts, u, s)) : Nat}:
  match t:
    case 0n:
      {==}
    case 1n++p:
      +n = later(parts, u, s)
      %Equal.sym(B.Live, B.step(two(parts, u, s)), two(parts, u, n), step_two(parts, u, s, h)) :
        {Nat.add(out(two(parts, u, s)), C.made(~B.Live, ~B.step, ~out, p, _)) == Nat.add(out(one(parts, u, s)), C.made(~B.Live, ~B.step, ~out, p, B.step(one(parts, u, s)))) : Nat}
      %Equal.sym(B.Live, B.step(one(parts, u, s)), one(parts, u, n), step_one(parts, u, s)) :
        {Nat.add(out(two(parts, u, s)), C.made(~B.Live, ~B.step, ~out, p, two(parts, u, n))) == Nat.add(out(one(parts, u, s)), C.made(~B.Live, ~B.step, ~out, p, _)) : Nat}
      %Equal.sym(Nat, out(two(parts, u, s)), out(one(parts, u, s)), same(parts, u, s, h)) : {Nat.add(_, C.made(~B.Live, ~B.step, ~out, p, two(parts, u, n))) == Nat.add(out(one(parts, u, s)), C.made(~B.Live, ~B.step, ~out, p, one(parts, u, n))) : Nat}
      Equal.cong(Nat, Nat, n2 => Nat.add(out(one(parts, u, s)), n2), C.made(~B.Live, ~B.step, ~out, p, two(parts, u, n)), C.made(~B.Live, ~B.step, ~out, p, one(parts, u, n)), made_same(~out, ~same, p, parts, u, n, h))

def fleet_same(~out: B.Live -> Nat, ~same: @+parts:+List<B.Part> -> @+u:Two -> @+s:B.State -> @+h:M.Yes(apt(parts, u)) -> {out(two(parts, u, s)) == out(one(parts, u, s)) : Nat}, +t: Nat, +n: Nat, +parts: +List<B.Part>, +u: Two, +s: B.State, +h: M.Yes(apt(parts, u))) ->
    {Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, two(parts, u, s))) == Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, one(parts, u, s))) : Nat}:
  %Equal.sym(Nat, Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, two(parts, u, s))), Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, two(parts, u, s))), Service.copies_made(~B.Live, ~B.step, ~out, t, n, two(parts, u, s))) :
    {_ == Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, one(parts, u, s))) : Nat}
  %Equal.sym(Nat, Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, one(parts, u, s))), Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, one(parts, u, s))), Service.copies_made(~B.Live, ~B.step, ~out, t, n, one(parts, u, s))) :
    {Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, two(parts, u, s))) == _ : Nat}
  Equal.cong(Nat, Nat, k => Nat.mul(n, k), C.made(~B.Live, ~B.step, ~out, t, two(parts, u, s)), C.made(~B.Live, ~B.step, ~out, t, one(parts, u, s)), made_same(~out, ~same, t, parts, u, s, h))

def delivers_same(~out: B.Live -> Nat, ~same: @+parts:+List<B.Part> -> @+u:Two -> @+s:B.State -> @+h:M.Yes(apt(parts, u)) -> {out(two(parts, u, s)) == out(one(parts, u, s)) : Nat}, +r: Rate.Rate, +n: Nat, +parts: +List<B.Part>, +u: Two, +s: B.State, +h: M.Yes(apt(parts, u)),
  w: Service.delivers(~B.Live, ~B.step, ~out, r, one(parts, u, s), n)) -> Service.delivers(~B.Live, ~B.step, ~out, r, two(parts, u, s), n):
  (+c, all) = w
  (c, +t => (%Equal.sym(Nat, Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, two(parts, u, s))), Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, one(parts, u, s))), fleet_same(~out, ~same, t, n, parts, u, s, h)) :
    I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Rate.den(r), _), c)); all(t)))

def draws_same(~out: B.Live -> Nat, ~same: @+parts:+List<B.Part> -> @+u:Two -> @+s:B.State -> @+h:M.Yes(apt(parts, u)) -> {out(two(parts, u, s)) == out(one(parts, u, s)) : Nat}, +r: Rate.Rate, +n: Nat, +parts: +List<B.Part>, +u: Two, +s: B.State, +h: M.Yes(apt(parts, u)),
  w: Service.draws(~B.Live, ~B.step, ~out, r, one(parts, u, s), n)) -> Service.draws(~B.Live, ~B.step, ~out, r, two(parts, u, s), n):
  (+c, all) = w
  (c, +t => (%Equal.sym(Nat, Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, two(parts, u, s))), Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, one(parts, u, s))), fleet_same(~out, ~same, t, n, parts, u, s, h)) :
    I.covers(Nat.mul(Rate.den(r), _), Nat.add(Nat.mul(Rate.num(r), t), c)); all(t)))

def serves_same(+parts: +List<B.Part>, +u: Two, +s: B.State, q: Rate.Request, +n: Nat, +h: M.Yes(apt(parts, u)), w: L.serves(one(parts, u, s), q, n)) -> L.serves(two(parts, u, s), q, n):
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      (a, r) = w
      (b, c) = r
      (delivers_same(~B.silicon, ~silicon_same, Rate.per_tick(wanted), n, parts, u, s, h, a),
        (draws_same(~B.coal, ~coal_same, Rate.per_tick(coal), n, parts, u, s, h, b), draws_same(~B.sand, ~sand_same, Rate.per_tick(sand), n, parts, u, s, h, c)))

def busy_same(+parts: +List<B.Part>, +u: Two, +s: B.State, +q: Rate.Request, +n: Nat, +h: M.Yes(apt(parts, u)), w: L.busy(one(parts, u, s), q, n)) -> L.busy(two(parts, u, s), q, n):
  delivers_same(~toil, ~toil_same, Rate.per_tick(T.labour(T.wanted_of(q))), n, parts, u, s, h, w)

def silicon_ever(+parts: +List<B.Part>, +u: Two, +s: B.State, +q: Rate.Request, +n: Nat, +h: M.Yes(apt(parts, u)), w: L.delivers(one(parts, u, s), q, n)) -> L.delivers(two(parts, u, s), q, n):
  delivers_same(~B.silicon, ~silicon_same, Rate.per_tick(T.wanted_of(q)), n, parts, u, s, h, w)
