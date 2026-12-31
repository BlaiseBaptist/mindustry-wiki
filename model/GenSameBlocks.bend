import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# With the recipe of silicon the machine of GenBlocks.bend is that of
# Blocks.bend, state for state: same_step at the end. e_X turns an old value of
# type X into a new one, and same_f says that the new f does on such values what
# the old one does. Written by explore/recipe/same.py; the laws that need more
# than following the old function's cases are from explore/recipe/parts/same_blocks.bend.

def e_Item(x: M.Item) -> Nat:
  match x:
    case M.Coal{}:
      1n
    case M.Sand{}:
      0n
    case M.Silicon{}:
      2n

def same_same_item(a: M.Item, b: M.Item) -> {Nat.is_eq(e_Item(a), e_Item(b)) == M.same_item(a, b) : Bool}:
  match a b:
    case M.Sand{} M.Sand{}:
      {==}
    case M.Sand{} M.Coal{}:
      {==}
    case M.Sand{} M.Silicon{}:
      {==}
    case M.Coal{} M.Sand{}:
      {==}
    case M.Coal{} M.Coal{}:
      {==}
    case M.Coal{} M.Silicon{}:
      {==}
    case M.Silicon{} M.Sand{}:
      {==}
    case M.Silicon{} M.Coal{}:
      {==}
    case M.Silicon{} M.Silicon{}:
      {==}

def e_Load(x: M.Load) -> G.Load:
  match x:
    case M.Empty{}:
      G.Empty{}
    case M.One{a, p}:
      G.One{e_Item(a), p}
    case M.Two{a, p, b, q}:
      G.Two{e_Item(a), p, e_Item(b), q}
    case M.Three{a, p, b, q, c, r}:
      G.Three{e_Item(a), p, e_Item(b), q, e_Item(c), r}

def eM_Load(x: Maybe<&2, M.Load>) -> Maybe<&2, G.Load>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Load(y)}

def same_push(load: M.Load, item: M.Item, y: U32) -> {G.push(e_Load(load), e_Item(item), y) == eM_Load(M.push(load, item, y)) : Maybe<&2, G.Load>}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{a, p}:
      {==}
    case M.Two{a, p, b, q}:
      {==}
    case M.Three{a, p, b, q, c, r}:
      {==}

def e_Block(x: B.Block) -> G.Block:
  match x:
    case B.Smelter{}:
      G.Factory{Rs.silicon_smelter()}
    case B.Node{}:
      G.Node{}
    case B.Conveyor{}:
      G.Conveyor{}
    case B.Titanium{}:
      G.Titanium{}
    case B.Armored{}:
      G.Armored{}
    case B.Plastanium{}:
      G.Plastanium{}
    case B.Junction{}:
      G.Junction{}
    case B.Bridge{}:
      G.Bridge{}
    case B.Phase{}:
      G.Phase{}
    case B.Sorter{}:
      G.Sorter{}
    case B.Inverted{}:
      G.Inverted{}
    case B.Router{}:
      G.Router{}
    case B.Distributor{}:
      G.Distributor{}
    case B.Overflow{}:
      G.Overflow{}
    case B.Underflow{}:
      G.Underflow{}
    case B.Unloader{}:
      G.Unloader{}
    case B.Driver{}:
      G.Driver{}
    case B.Void{}:
      G.Void{}

def same_size(+b: B.Block) -> {G.size(e_Block(b)) == B.size(b) : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_cost(+b: B.Block) -> {G.cost(e_Block(b)) == B.cost(b) : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def eM_Item(x: Maybe<&2, M.Item>) -> Maybe<&2, Nat>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Item(y)}

def e_Parcel(x: B.Parcel) -> G.Parcel:
  match x:
    case B.Parcel{item, age}:
      G.Parcel{e_Item(item), age}

def eL_Parcel(xs: +List<B.Parcel>) -> +List<G.Parcel>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Parcel(x) <> eL_Parcel(r)

def e_Cell(x: B.Cell) -> G.Cell:
  match x:
    case B.Belt{load, low, nap}:
      G.Belt{e_Load(load), low, nap}
    case B.Smelt{coal, sand, made, progress, turn}:
      G.Craft{Rs.silicon_smelter(), Con{sand, Con{coal, Con{made, Nil{}}}}, progress, turn}
    case B.Held{item, from, gate, age, sand, coal, silicon}:
      G.Held{eM_Item(item), from, gate, age, Con{sand, Con{coal, Con{silicon, Nil{}}}}}
    case B.Lanes{seen, e, n, w, s}:
      G.Lanes{seen, eL_Parcel(e), eL_Parcel(n), eL_Parcel(w), eL_Parcel(s)}
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      G.Stock{Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn, eL_Parcel(buffer), count, had}
    case B.Flips{e, n, w, s}:
      G.Flips{e, n, w, s}
    case B.Lift{timer, last, partners}:
      G.Lift{timer, e_Item(last), partners}
    case B.Tray{last, count, full, cool, warm, turn}:
      G.Tray{eM_Item(last), count, full, cool, warm, turn}
    case B.Still{}:
      G.Still{}

def eL_Cell(xs: +List<B.Cell>) -> +List<G.Cell>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Cell(x) <> eL_Cell(r)

def e_Work(x: B.Work) -> G.Work:
  match x:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      G.Work{eL_Cell(cells), done, todo, sold, wrong, lost}

def same_cells_of(+w: B.Work) -> {G.cells_of(e_Work(w)) == eL_Cell(B.cells_of(w)) : +List<G.Cell>}:
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      {==}

def same_lose(+w: B.Work) -> {G.lose(e_Work(w)) == e_Work(B.lose(w)) : G.Work}:
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      {==}

def e_Part(x: B.Part) -> G.Part:
  match x:
    case B.Track{speed, armored, rot, front, aligned}:
      G.Track{speed, armored, rot, front, aligned}
    case B.Oven{powered, gain, full, near}:
      G.Oven{powered, True{}, gain, full, near}
    case B.Hub{near}:
      G.Hub{near}
    case B.Cross{near}:
      G.Cross{near}
    case B.Span{phase, powered, to, open, near}:
      G.Span{phase, powered, to, open, near}
    case B.Gate{kind, item, near}:
      G.Gate{kind, eM_Item(item), near}
    case B.Lifter{item, unit, full}:
      G.Lifter{eM_Item(item), 3n, G.Grain{30n, 10n, 3n}, unit, full}
    case B.Stack{dock, front, near}:
      G.Stack{dock, front, near}
    case B.Sink{}:
      G.Sink{2n}
    case B.Fixed{}:
      G.Fixed{}

def eL_Part(xs: +List<B.Part>) -> +List<G.Part>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Part(x) <> eL_Part(r)

def eM_Part(x: Maybe<&2, B.Part>) -> Maybe<&2, G.Part>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Part(y)}

def get_Part(xs: +List<B.Part>, i: Nat) -> {List.get(&2, G.Part, eL_Part(xs), i) == eM_Part(List.get(&2, B.Part, xs, i)) : Maybe<&2, G.Part>}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+k:
      get_Part(r, k)

def same_part_at(+parts: +List<B.Part>, +i: Maybe<&2, Nat>) -> {G.part_at(eL_Part(parts), i) == eM_Part(B.part_at(parts, i)) : Maybe<&2, G.Part>}:
  match i:
    case None{}:
      {==}
    case Some{+y_1}:
      get_Part(parts, y_1)

def eM_Cell(x: Maybe<&2, B.Cell>) -> Maybe<&2, G.Cell>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Cell(y)}

def get_Cell(xs: +List<B.Cell>, i: Nat) -> {List.get(&2, G.Cell, eL_Cell(xs), i) == eM_Cell(List.get(&2, B.Cell, xs, i)) : Maybe<&2, G.Cell>}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+k:
      get_Cell(r, k)

def same_cell_at(+cells: +List<B.Cell>, +i: Maybe<&2, Nat>) -> {G.cell_at(eL_Cell(cells), i) == eM_Cell(B.cell_at(cells, i)) : Maybe<&2, G.Cell>}:
  match i:
    case None{}:
      {==}
    case Some{+y_1}:
      get_Cell(cells, y_1)

def same_same_set(+set: Maybe<&2, M.Item>, +item: M.Item) -> {G.same_set(eM_Item(set), e_Item(item)) == B.same_set(set, item) : Bool}:
  match set:
    case None{}:
      {==}
    case Some{+y_1}:
      same_same_item(y_1, item)

def same_qlen(+w: +List<B.Parcel>) -> {G.qlen(eL_Parcel(w)) == B.qlen(w) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Nat, G.qlen(eL_Parcel(r_2)), B.qlen(r_2), same_qlen(r_2)) : {1n+(_) == B.qlen(Con{x_1, r_2}) : Nat}
      {==}

def eML_Parcel(x: Maybe<&2, +List<B.Parcel>>) -> Maybe<&2, +List<G.Parcel>>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{eL_Parcel(y)}

def app_Parcel(xs: +List<B.Parcel>, +ys: +List<B.Parcel>) -> {List.append(&2, G.Parcel, eL_Parcel(xs), eL_Parcel(ys)) == eL_Parcel(List.append(&2, B.Parcel, xs, ys)) : +List<G.Parcel>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %app_Parcel(r, ys) : {Con{e_Parcel(x), List.append(&2, G.Parcel, eL_Parcel(r), eL_Parcel(ys))} == Con{e_Parcel(x), _} : +List<G.Parcel>}
      {==}

def same_queued(+ok: Bool, +q: +List<B.Parcel>, +item: M.Item, +age: Nat) -> {G.queued(ok, eL_Parcel(q), e_Item(item), age) == eML_Parcel(B.queued(ok, q, item, age)) : Maybe<&2, +List<G.Parcel>>}:
  match ok:
    case True{}:
      %Equal.sym(+List<G.Parcel>, List.append(&2, G.Parcel, eL_Parcel(q), Con{G.Parcel{e_Item(item), age}, Nil{}}), eL_Parcel(List.append(&2, B.Parcel, q, Con{B.Parcel{item, age}, Nil{}})), app_Parcel(q, Con{B.Parcel{item, age}, Nil{}})) : {Some{_} == eML_Parcel(B.queued(True{}, q, item, age)) : Maybe<&2, +List<G.Parcel>>}
      {==}
    case False{}:
      {==}

def same_belted(+l: Maybe<&2, M.Load>, +low: U32) -> {G.belted(eM_Load(l), low) == eM_Cell(B.belted(l, low)) : Maybe<&2, G.Cell>}:
  match l:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_belt_in(+free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32) -> {G.belt_in(free, e_Load(load), e_Item(item), y, low) == eM_Cell(B.belt_in(free, load, item, y, low)) : Maybe<&2, G.Cell>}:
  match free:
    case True{}:
      %Equal.sym(Maybe<&2, G.Load>, G.push(e_Load(load), e_Item(item), y), eM_Load(M.push(load, item, y)), same_push(load, item, y)) : {G.belted(_, low) == eM_Cell(B.belt_in(True{}, load, item, y, low)) : Maybe<&2, G.Cell>}
      same_belted(M.push(load, item, y), low)
    case False{}:
      {==}

def same_belt_take(+e: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +item: M.Item, +low: U32) -> {G.belt_take(e, armored, belt, e_Load(load), e_Item(item), low) == eM_Cell(B.belt_take(e, armored, belt, load, item, low)) : Maybe<&2, G.Cell>}:
  match e:
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}
    case M.Into{+cell_1, +side_2}:
      same_belt_in((M.open(low, side_2) && (Bool.not(armored) || (belt || Bool.not(side_2)))), load, item, M.entry(side_2), low)

def same_guard(+ok: Bool, +c: B.Cell) -> {G.guard(ok, e_Cell(c)) == eM_Cell(B.guard(ok, c)) : Maybe<&2, G.Cell>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def same_oven_take(+coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +item: M.Item) -> {G.oven_take(Rs.silicon_smelter(), Con{sand, Con{coal, Con{made, Nil{}}}}, progress, turn, e_Item(item)) == eM_Cell(B.oven_take(coal, sand, made, progress, turn, item)) : Maybe<&2, G.Cell>}:
  match item:
    case M.Coal{}:
      same_guard(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, progress, turn})
    case M.Sand{}:
      same_guard(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, progress, turn})
    case M.Silicon{}:
      {==}

def same_hub_take(+held: Maybe<&2, M.Item>, +f: B.From, +item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> {G.hub_take(eM_Item(held), f, e_Item(item), Con{sand, Con{coal, Con{silicon, Nil{}}}}) == eM_Cell(B.hub_take(held, f, item, sand, coal, silicon)) : Maybe<&2, G.Cell>}:
  match held:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_lane_ok(+q: +List<B.Parcel>, +to: Maybe<&2, Nat>) -> {G.lane_ok(eL_Parcel(q), to) == B.lane_ok(q, to) : Bool}:
  %Equal.sym(Nat, G.qlen(eL_Parcel(q)), B.qlen(q), same_qlen(q)) : {(Nat.is_lt(_, 6n) && B.is_some(to)) == B.lane_ok(q, to) : Bool}
  {==}

def same_add(+q: +List<B.Parcel>, +item: M.Item, +age: Nat) -> {G.add(eL_Parcel(q), e_Item(item), age) == eL_Parcel(B.add(q, item, age)) : +List<G.Parcel>}:
  app_Parcel(q, Con{B.Parcel{item, age}, Nil{}})

def same_cross_take(+near: B.Four, +seen: Bool, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +dir: Game.Rot, +item: M.Item, +tock: Bool) -> {G.cross_take(near, seen, eL_Parcel(e), eL_Parcel(n), eL_Parcel(w), eL_Parcel(s), dir, e_Item(item), tock) == eM_Cell(B.cross_take(near, seen, e, n, w, s, dir, item, tock)) : Maybe<&2, G.Cell>}:
  match dir:
    case Game.East{}:
      %Equal.sym(Bool, G.lane_ok(eL_Parcel(e), B.pick4(near, Game.East{})), B.lane_ok(e, B.pick4(near, Game.East{})), same_lane_ok(e, B.pick4(near, Game.East{}))) : {G.guard(_, G.Lanes{seen, G.add(eL_Parcel(e), e_Item(item), B.fresh_age(seen, tock)), eL_Parcel(n), eL_Parcel(w), eL_Parcel(s)}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.East{}, item, tock)) : Maybe<&2, G.Cell>}
      %Equal.sym(+List<G.Parcel>, G.add(eL_Parcel(e), e_Item(item), B.fresh_age(seen, tock)), eL_Parcel(B.add(e, item, B.fresh_age(seen, tock))), same_add(e, item, B.fresh_age(seen, tock))) : {G.guard(B.lane_ok(e, B.pick4(near, Game.East{})), G.Lanes{seen, _, eL_Parcel(n), eL_Parcel(w), eL_Parcel(s)}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.East{}, item, tock)) : Maybe<&2, G.Cell>}
      same_guard(B.lane_ok(e, B.pick4(near, Game.East{})), B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s})
    case Game.North{}:
      %Equal.sym(Bool, G.lane_ok(eL_Parcel(n), B.pick4(near, Game.North{})), B.lane_ok(n, B.pick4(near, Game.North{})), same_lane_ok(n, B.pick4(near, Game.North{}))) : {G.guard(_, G.Lanes{seen, eL_Parcel(e), G.add(eL_Parcel(n), e_Item(item), B.fresh_age(seen, tock)), eL_Parcel(w), eL_Parcel(s)}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.North{}, item, tock)) : Maybe<&2, G.Cell>}
      %Equal.sym(+List<G.Parcel>, G.add(eL_Parcel(n), e_Item(item), B.fresh_age(seen, tock)), eL_Parcel(B.add(n, item, B.fresh_age(seen, tock))), same_add(n, item, B.fresh_age(seen, tock))) : {G.guard(B.lane_ok(n, B.pick4(near, Game.North{})), G.Lanes{seen, eL_Parcel(e), _, eL_Parcel(w), eL_Parcel(s)}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.North{}, item, tock)) : Maybe<&2, G.Cell>}
      same_guard(B.lane_ok(n, B.pick4(near, Game.North{})), B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s})
    case Game.West{}:
      %Equal.sym(Bool, G.lane_ok(eL_Parcel(w), B.pick4(near, Game.West{})), B.lane_ok(w, B.pick4(near, Game.West{})), same_lane_ok(w, B.pick4(near, Game.West{}))) : {G.guard(_, G.Lanes{seen, eL_Parcel(e), eL_Parcel(n), G.add(eL_Parcel(w), e_Item(item), B.fresh_age(seen, tock)), eL_Parcel(s)}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.West{}, item, tock)) : Maybe<&2, G.Cell>}
      %Equal.sym(+List<G.Parcel>, G.add(eL_Parcel(w), e_Item(item), B.fresh_age(seen, tock)), eL_Parcel(B.add(w, item, B.fresh_age(seen, tock))), same_add(w, item, B.fresh_age(seen, tock))) : {G.guard(B.lane_ok(w, B.pick4(near, Game.West{})), G.Lanes{seen, eL_Parcel(e), eL_Parcel(n), _, eL_Parcel(s)}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.West{}, item, tock)) : Maybe<&2, G.Cell>}
      same_guard(B.lane_ok(w, B.pick4(near, Game.West{})), B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s})
    case Game.South{}:
      %Equal.sym(Bool, G.lane_ok(eL_Parcel(s), B.pick4(near, Game.South{})), B.lane_ok(s, B.pick4(near, Game.South{})), same_lane_ok(s, B.pick4(near, Game.South{}))) : {G.guard(_, G.Lanes{seen, eL_Parcel(e), eL_Parcel(n), eL_Parcel(w), G.add(eL_Parcel(s), e_Item(item), B.fresh_age(seen, tock))}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.South{}, item, tock)) : Maybe<&2, G.Cell>}
      %Equal.sym(+List<G.Parcel>, G.add(eL_Parcel(s), e_Item(item), B.fresh_age(seen, tock)), eL_Parcel(B.add(s, item, B.fresh_age(seen, tock))), same_add(s, item, B.fresh_age(seen, tock))) : {G.guard(B.lane_ok(s, B.pick4(near, Game.South{})), G.Lanes{seen, eL_Parcel(e), eL_Parcel(n), eL_Parcel(w), _}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.South{}, item, tock)) : Maybe<&2, G.Cell>}
      same_guard(B.lane_ok(s, B.pick4(near, Game.South{})), B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))})

def same_stock_add(+item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool) -> {G.Stock{G.more_at(Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(item)), e_Item(take), turn, eL_Parcel(buffer), count, had} == e_Cell(B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)) : G.Cell}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_span_take(+to: Maybe<&2, B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From, +item: M.Item) -> {G.span_take(to, Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn, eL_Parcel(buffer), count, had, dir, f, e_Item(item)) == eM_Cell(B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item)) : Maybe<&2, G.Cell>}:
  %Equal.sym(G.Cell, G.Stock{G.more_at(Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(item)), e_Item(take), turn, eL_Parcel(buffer), count, had}, e_Cell(B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)), same_stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)) : {G.guard((Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir))), _) == eM_Cell(B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item)) : Maybe<&2, G.Cell>}
  same_guard((Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir))), B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had))

def same_is_item(+a: Maybe<&2, M.Item>, +item: M.Item) -> {G.is_item(eM_Item(a), e_Item(item)) == B.is_item(a, item) : Bool}:
  match a:
    case None{}:
      {==}
    case Some{+y_1}:
      same_same_item(y_1, item)

def same_tray_in(+ok: Bool, +item: M.Item, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat) -> {G.tray_in(ok, e_Item(item), count, cool, warm, turn) == eM_Cell(B.tray_in(ok, item, count, cool, warm, turn)) : Maybe<&2, G.Cell>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def same_tray_take(+dock: B.Dock, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +f: B.From, +item: M.Item) -> {G.tray_take(dock, front, eM_Item(last), count, cool, warm, turn, f, e_Item(item)) == eM_Cell(B.tray_take(dock, front, last, count, cool, warm, turn, f, item)) : Maybe<&2, G.Cell>}:
  %Equal.sym(Bool, G.is_item(eM_Item(last), e_Item(item)), B.is_item(last, item), same_is_item(last, item)) : {G.tray_in((B.loads(dock) && (Nat.is_eq(warm, 0n) && ((Nat.is_eq(count, 0n) || _) && (Nat.is_lt(count, 10n) && Bool.not(B.is_place(front, B.index_of(f))))))), e_Item(item), count, cool, warm, turn) == eM_Cell(B.tray_take(dock, front, last, count, cool, warm, turn, f, item)) : Maybe<&2, G.Cell>}
  same_tray_in((B.loads(dock) && (Nat.is_eq(warm, 0n) && ((Nat.is_eq(count, 0n) || B.is_item(last, item)) && (Nat.is_lt(count, 10n) && Bool.not(B.is_place(front, B.index_of(f))))))), item, count, cool, warm, turn)

def same_take(+part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool) -> {G.take(eM_Part(part), eM_Cell(cell), dir, f, e_Item(item), tock) == eM_Cell(B.take(part, cell, dir, f, item, tock)) : Maybe<&2, G.Cell>}:
  match part:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          match cell:
            case None{}:
              {==}
            case Some{+y_7}:
              match y_7:
                case B.Belt{+load_8, +low_9, +nap_10}:
                  same_belt_take(M.meet(0n, dir, rot_4), armored_3, B.belt_of(f), load_8, item, low_9)
                case B.Smelt{+coal_11, +sand_12, +made_13, +progress_14, +turn_15}:
                  {==}
                case B.Held{+item_16, +from_17, +gate_18, +age_19, +sand_20, +coal_21, +silicon_22}:
                  {==}
                case B.Lanes{+seen_23, +e_24, +n_25, +w_26, +s_27}:
                  {==}
                case B.Stock{+sand_28, +coal_29, +silicon_30, +take_31, +turn_32, +buffer_33, +count_34, +had_35}:
                  {==}
                case B.Flips{+e_36, +n_37, +w_38, +s_39}:
                  {==}
                case B.Lift{+timer_40, +last_41, +partners_42}:
                  {==}
                case B.Tray{+last_43, +count_44, +full_45, +cool_46, +warm_47, +turn_48}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Oven{+powered_49, +gain_50, +full_51, +near_52}:
          match cell:
            case None{}:
              {==}
            case Some{+y_53}:
              match y_53:
                case B.Belt{+load_54, +low_55, +nap_56}:
                  {==}
                case B.Smelt{+coal_57, +sand_58, +made_59, +progress_60, +turn_61}:
                  same_oven_take(coal_57, sand_58, made_59, progress_60, turn_61, item)
                case B.Held{+item_62, +from_63, +gate_64, +age_65, +sand_66, +coal_67, +silicon_68}:
                  {==}
                case B.Lanes{+seen_69, +e_70, +n_71, +w_72, +s_73}:
                  {==}
                case B.Stock{+sand_74, +coal_75, +silicon_76, +take_77, +turn_78, +buffer_79, +count_80, +had_81}:
                  {==}
                case B.Flips{+e_82, +n_83, +w_84, +s_85}:
                  {==}
                case B.Lift{+timer_86, +last_87, +partners_88}:
                  {==}
                case B.Tray{+last_89, +count_90, +full_91, +cool_92, +warm_93, +turn_94}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Hub{+near_95}:
          match cell:
            case None{}:
              {==}
            case Some{+y_96}:
              match y_96:
                case B.Belt{+load_97, +low_98, +nap_99}:
                  {==}
                case B.Smelt{+coal_100, +sand_101, +made_102, +progress_103, +turn_104}:
                  {==}
                case B.Held{+item_105, +from_106, +gate_107, +age_108, +sand_109, +coal_110, +silicon_111}:
                  same_hub_take(item_105, f, item, sand_109, coal_110, silicon_111)
                case B.Lanes{+seen_112, +e_113, +n_114, +w_115, +s_116}:
                  {==}
                case B.Stock{+sand_117, +coal_118, +silicon_119, +take_120, +turn_121, +buffer_122, +count_123, +had_124}:
                  {==}
                case B.Flips{+e_125, +n_126, +w_127, +s_128}:
                  {==}
                case B.Lift{+timer_129, +last_130, +partners_131}:
                  {==}
                case B.Tray{+last_132, +count_133, +full_134, +cool_135, +warm_136, +turn_137}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Cross{+near_138}:
          match cell:
            case None{}:
              {==}
            case Some{+y_139}:
              match y_139:
                case B.Belt{+load_140, +low_141, +nap_142}:
                  {==}
                case B.Smelt{+coal_143, +sand_144, +made_145, +progress_146, +turn_147}:
                  {==}
                case B.Held{+item_148, +from_149, +gate_150, +age_151, +sand_152, +coal_153, +silicon_154}:
                  {==}
                case B.Lanes{+seen_155, +e_156, +n_157, +w_158, +s_159}:
                  same_cross_take(near_138, seen_155, e_156, n_157, w_158, s_159, dir, item, tock)
                case B.Stock{+sand_160, +coal_161, +silicon_162, +take_163, +turn_164, +buffer_165, +count_166, +had_167}:
                  {==}
                case B.Flips{+e_168, +n_169, +w_170, +s_171}:
                  {==}
                case B.Lift{+timer_172, +last_173, +partners_174}:
                  {==}
                case B.Tray{+last_175, +count_176, +full_177, +cool_178, +warm_179, +turn_180}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Span{+phase_181, +powered_182, +to_183, +open_184, +near_185}:
          match cell:
            case None{}:
              {==}
            case Some{+y_186}:
              match y_186:
                case B.Belt{+load_187, +low_188, +nap_189}:
                  {==}
                case B.Smelt{+coal_190, +sand_191, +made_192, +progress_193, +turn_194}:
                  {==}
                case B.Held{+item_195, +from_196, +gate_197, +age_198, +sand_199, +coal_200, +silicon_201}:
                  {==}
                case B.Lanes{+seen_202, +e_203, +n_204, +w_205, +s_206}:
                  {==}
                case B.Stock{+sand_207, +coal_208, +silicon_209, +take_210, +turn_211, +buffer_212, +count_213, +had_214}:
                  same_span_take(to_183, sand_207, coal_208, silicon_209, take_210, turn_211, buffer_212, count_213, had_214, dir, f, item)
                case B.Flips{+e_215, +n_216, +w_217, +s_218}:
                  {==}
                case B.Lift{+timer_219, +last_220, +partners_221}:
                  {==}
                case B.Tray{+last_222, +count_223, +full_224, +cool_225, +warm_226, +turn_227}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Gate{+kind_228, +item_229, +near_230}:
          {==}
        case B.Lifter{+item_231, +unit_232, +full_233}:
          {==}
        case B.Stack{+dock_234, +front_235, +near_236}:
          match cell:
            case None{}:
              {==}
            case Some{+y_237}:
              match y_237:
                case B.Belt{+load_238, +low_239, +nap_240}:
                  {==}
                case B.Smelt{+coal_241, +sand_242, +made_243, +progress_244, +turn_245}:
                  {==}
                case B.Held{+item_246, +from_247, +gate_248, +age_249, +sand_250, +coal_251, +silicon_252}:
                  {==}
                case B.Lanes{+seen_253, +e_254, +n_255, +w_256, +s_257}:
                  {==}
                case B.Stock{+sand_258, +coal_259, +silicon_260, +take_261, +turn_262, +buffer_263, +count_264, +had_265}:
                  {==}
                case B.Flips{+e_266, +n_267, +w_268, +s_269}:
                  {==}
                case B.Lift{+timer_270, +last_271, +partners_272}:
                  {==}
                case B.Tray{+last_273, +count_274, +full_275, +cool_276, +warm_277, +turn_278}:
                  same_tray_take(dock_234, front_235, last_273, count_274, cool_276, warm_277, turn_278, f, item)
                case B.Still{}:
                  {==}
        case B.Sink{}:
          {==}
        case B.Fixed{}:
          {==}

def same_straight(+kind: B.Valve, +set: Maybe<&2, M.Item>, +item: M.Item) -> {G.straight(kind, eM_Item(set), e_Item(item)) == B.straight(kind, set, item) : Bool}:
  match kind:
    case B.Sort{}:
      same_same_set(set, item)
    case B.Invert{}:
      %Equal.sym(Bool, G.same_set(eM_Item(set), e_Item(item)), B.same_set(set, item), same_same_set(set, item)) : {Bool.not(_) == B.straight(B.Invert{}, set, item) : Bool}
      {==}
    case B.Over{}:
      {==}
    case B.Under{}:
      {==}

def same_taken(+c: Maybe<&2, B.Cell>) -> {G.taken(eM_Cell(c)) == B.taken(c) : Bool}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_accepts(+fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item) -> {G.accepts(fuel, eL_Part(parts), eL_Cell(cells), me, eM_Part(part), eM_Cell(cell), dir, f, e_Item(item)) == B.accepts(fuel, parts, cells, me, part, cell, dir, f, item) : Bool}:
  match fuel:
    case 0n:
      {==}
    case 1n++n_1:
      match part:
        case None{}:
          %Equal.sym(Maybe<&2, G.Cell>, G.take(None{}, eM_Cell(cell), dir, f, e_Item(item), False{}), eM_Cell(B.take(None{}, cell, dir, f, item, False{})), same_take(None{}, cell, dir, f, item, False{})) : {G.taken(_) == B.accepts(1n+n_1, parts, cells, me, None{}, cell, dir, f, item) : Bool}
          same_taken(B.take(None{}, cell, dir, f, item, False{}))
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, eM_Cell(cell), dir, f, e_Item(item), False{}), eM_Cell(B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{})), same_take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{})) : {G.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{}))
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Oven{powered_8, True{}, gain_9, full_10, near_11}}, eM_Cell(cell), dir, f, e_Item(item), False{}), eM_Cell(B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{})), same_take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{})) : {G.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{}))
            case B.Hub{+near_12}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Hub{near_12}}, eM_Cell(cell), dir, f, e_Item(item), False{}), eM_Cell(B.take(Some{B.Hub{near_12}}, cell, dir, f, item, False{})), same_take(Some{B.Hub{near_12}}, cell, dir, f, item, False{})) : {G.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Hub{near_12}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Hub{near_12}}, cell, dir, f, item, False{}))
            case B.Cross{+near_13}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Cross{near_13}}, eM_Cell(cell), dir, f, e_Item(item), False{}), eM_Cell(B.take(Some{B.Cross{near_13}}, cell, dir, f, item, False{})), same_take(Some{B.Cross{near_13}}, cell, dir, f, item, False{})) : {G.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Cross{near_13}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Cross{near_13}}, cell, dir, f, item, False{}))
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Span{phase_14, powered_15, to_16, open_17, near_18}}, eM_Cell(cell), dir, f, e_Item(item), False{}), eM_Cell(B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, False{})), same_take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, False{})) : {G.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, False{}))
            case B.Gate{+kind_19, +item_20, +near_21}:
              match cell:
                case None{}:
                  {==}
                case Some{+y_22}:
                  match y_22:
                    case B.Belt{+load_23, +low_24, +nap_25}:
                      {==}
                    case B.Smelt{+coal_26, +sand_27, +made_28, +progress_29, +turn_30}:
                      {==}
                    case B.Held{+item_31, +from_32, +gate_33, +age_34, +sand_35, +coal_36, +silicon_37}:
                      {==}
                    case B.Lanes{+seen_38, +e_39, +n_40, +w_41, +s_42}:
                      {==}
                    case B.Stock{+sand_43, +coal_44, +silicon_45, +take_46, +turn_47, +buffer_48, +count_49, +had_50}:
                      {==}
                    case B.Flips{+e_51, +n_52, +w_53, +s_54}:
                      %Equal.sym(Bool, G.straight(kind_19, eM_Item(item_20), e_Item(item)), B.straight(kind_19, item_20, item), same_straight(kind_19, item_20, item)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, _, dir, G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(eL_Cell(cells), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(cells), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(cells), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, G.Part>, G.part_at(eL_Part(parts), B.pick4(near_21, dir)), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), same_part_at(parts, B.pick4(near_21, dir))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, dir), _, G.cell_at(eL_Cell(cells), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(cells), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(cells), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(cells), B.pick4(near_21, dir)), eM_Cell(B.cell_at(cells, B.pick4(near_21, dir))), same_cell_at(cells, B.pick4(near_21, dir))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(cells), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(cells), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(B.cell_at(cells, B.pick4(near_21, dir))), dir, B.onward(me, kind_19, f), e_Item(item)), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), same_accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(cells), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(cells), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, G.Part>, G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), same_part_at(parts, B.pick4(near_21, B.right(dir)))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.right(dir)), _, G.cell_at(eL_Cell(cells), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(cells), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(cells), B.pick4(near_21, B.right(dir))), eM_Cell(B.cell_at(cells, B.pick4(near_21, B.right(dir)))), same_cell_at(cells, B.pick4(near_21, B.right(dir)))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(cells), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), eM_Cell(B.cell_at(cells, B.pick4(near_21, B.right(dir)))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(cells), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, G.Part>, G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), same_part_at(parts, B.pick4(near_21, B.left(dir)))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), _, G.cell_at(eL_Cell(cells), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(cells), B.pick4(near_21, B.left(dir))), eM_Cell(B.cell_at(cells, B.pick4(near_21, B.left(dir)))), same_cell_at(cells, B.pick4(near_21, B.left(dir)))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, G.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), eM_Cell(B.cell_at(cells, B.pick4(near_21, B.left(dir)))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      {==}
                    case B.Lift{+timer_55, +last_56, +partners_57}:
                      {==}
                    case B.Tray{+last_58, +count_59, +full_60, +cool_61, +warm_62, +turn_63}:
                      {==}
                    case B.Still{}:
                      {==}
            case B.Lifter{+item_64, +unit_65, +full_66}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Lifter{eM_Item(item_64), 3n, G.Grain{30n, 10n, 3n}, unit_65, full_66}}, eM_Cell(cell), dir, f, e_Item(item), False{}), eM_Cell(B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{})), same_take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{})) : {G.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{}))
            case B.Stack{+dock_67, +front_68, +near_69}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Stack{dock_67, front_68, near_69}}, eM_Cell(cell), dir, f, e_Item(item), False{}), eM_Cell(B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{})), same_take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{})) : {G.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{}))
            case B.Sink{}:
              {==}
            case B.Fixed{}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Fixed{}}, eM_Cell(cell), dir, f, e_Item(item), False{}), eM_Cell(B.take(Some{B.Fixed{}}, cell, dir, f, item, False{})), same_take(Some{B.Fixed{}}, cell, dir, f, item, False{})) : {G.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Fixed{}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Fixed{}}, cell, dir, f, item, False{}))

def same_asleep(+c: Maybe<&2, B.Cell>) -> {G.asleep(eM_Cell(c)) == B.asleep(c) : Bool}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Belt{+load_2, +low_3, +nap_4}:
          {==}
        case B.Smelt{+coal_5, +sand_6, +made_7, +progress_8, +turn_9}:
          {==}
        case B.Held{+item_10, +from_11, +gate_12, +age_13, +sand_14, +coal_15, +silicon_16}:
          {==}
        case B.Lanes{+seen_17, +e_18, +n_19, +w_20, +s_21}:
          {==}
        case B.Stock{+sand_22, +coal_23, +silicon_24, +take_25, +turn_26, +buffer_27, +count_28, +had_29}:
          {==}
        case B.Flips{+e_30, +n_31, +w_32, +s_33}:
          {==}
        case B.Lift{+timer_34, +last_35, +partners_36}:
          {==}
        case B.Tray{+last_37, +count_38, +full_39, +cool_40, +warm_41, +turn_42}:
          {==}
        case B.Still{}:
          {==}

def set_Cell(xs: +List<B.Cell>, i: Nat, +v: B.Cell) -> {List.set(&2, G.Cell, eL_Cell(xs), i, e_Cell(v)) == eL_Cell(List.set(&2, B.Cell, xs, i, v)) : +List<G.Cell>}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{+x, +r} 1n++k:
      %set_Cell(r, k, v) : {Con{e_Cell(x), List.set(&2, G.Cell, eL_Cell(r), k, e_Cell(v))} == Con{e_Cell(x), _} : +List<G.Cell>}
      {==}

def same_put(+i: Nat, +c: B.Cell, +woke: Bool, +w: B.Work) -> {G.put(i, e_Cell(c), woke, e_Work(w)) == e_Work(B.put(i, c, woke, w)) : G.Work}:
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      %Equal.sym(+List<G.Cell>, List.set(&2, G.Cell, eL_Cell(cells_1), i, e_Cell(c)), eL_Cell(List.set(&2, B.Cell, cells_1, i, c)), set_Cell(cells_1, i, c)) : {G.Work{_, done_2, M.wake(woke, i, todo_3), sold_4, wrong_5, lost_6} == e_Work(B.put(i, c, woke, B.Work{cells_1, done_2, todo_3, sold_4, wrong_5, lost_6})) : G.Work}
      {==}

def same_stored(+got: Maybe<&2, B.Cell>, +woke: Bool, +me: Maybe<&2, Nat>, +w: B.Work) -> {G.stored(eM_Cell(got), woke, me, e_Work(w)) == e_Work(B.stored(got, woke, me, w)) : G.Work}:
  match got:
    case None{}:
      same_lose(w)
    case Some{+y_1}:
      match me:
        case None{}:
          same_lose(w)
        case Some{+y_2}:
          same_put(y_2, y_1, woke, w)

def same_ship(+item: M.Item, +w: B.Work) -> {G.ship(Nat.is_eq(e_Item(item), 2n), e_Work(w)) == e_Work(B.ship(item, w)) : G.Work}:
  match item:
    case M.Coal{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          {==}
    case M.Sand{}:
      match w:
        case B.Work{+cells_7, +done_8, +todo_9, +sold_10, +wrong_11, +lost_12}:
          {==}
    case M.Silicon{}:
      match w:
        case B.Work{+cells_13, +done_14, +todo_15, +sold_16, +wrong_17, +lost_18}:
          {==}

def same_toggle(+f: B.Sides, +d: Game.Rot) -> {G.toggle(f, d) == e_Cell(B.toggle(f, d)) : G.Cell}:
  match f:
    case B.Sides{+e_1, +n_2, +w_3, +s_4}:
      match d:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}

def same_flip(+me: Maybe<&2, Nat>, +p: B.Pick, +f: B.Sides, +w: B.Work) -> {G.flip(me, p, f, e_Work(w)) == e_Work(B.flip(me, p, f, w)) : G.Work}:
  match p:
    case B.Stay{}:
      {==}
    case B.Go{+turn_1, +flip_2}:
      match flip_2:
        case None{}:
          {==}
        case Some{+y_3}:
          %Equal.sym(G.Cell, G.toggle(f, y_3), e_Cell(B.toggle(f, y_3)), same_toggle(f, y_3)) : {G.stored(Some{_}, False{}, me, e_Work(w)) == e_Work(B.flip(me, B.Go{turn_1, Some{y_3}}, f, w)) : G.Work}
          same_stored(Some{B.toggle(f, y_3)}, False{}, me, w)

def same_hand(+fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {G.hand(fuel, eL_Part(parts), t, me, eM_Part(part), eM_Cell(cell), dir, f, e_Item(item), e_Work(w)) == e_Work(B.hand(fuel, parts, t, me, part, cell, dir, f, item, w)) : G.Work}:
  match fuel:
    case 0n:
      same_lose(w)
    case 1n++n_1:
      match part:
        case None{}:
          %Equal.sym(Maybe<&2, G.Cell>, G.take(None{}, eM_Cell(cell), dir, f, e_Item(item), B.tock_of(t)), eM_Cell(B.take(None{}, cell, dir, f, item, B.tock_of(t))), same_take(None{}, cell, dir, f, item, B.tock_of(t))) : {G.stored(_, G.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, None{}, cell, dir, f, item, w)) : G.Work}
          %Equal.sym(Bool, G.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {G.stored(eM_Cell(B.take(None{}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, None{}, cell, dir, f, item, w)) : G.Work}
          same_stored(B.take(None{}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, eM_Cell(cell), dir, f, e_Item(item), B.tock_of(t)), eM_Cell(B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t))) : {G.stored(_, G.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, w)) : G.Work}
              %Equal.sym(Bool, G.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {G.stored(eM_Cell(B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, w)) : G.Work}
              same_stored(B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Oven{powered_8, True{}, gain_9, full_10, near_11}}, eM_Cell(cell), dir, f, e_Item(item), B.tock_of(t)), eM_Cell(B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t))) : {G.stored(_, G.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, w)) : G.Work}
              %Equal.sym(Bool, G.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {G.stored(eM_Cell(B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, w)) : G.Work}
              same_stored(B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Hub{+near_12}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Hub{near_12}}, eM_Cell(cell), dir, f, e_Item(item), B.tock_of(t)), eM_Cell(B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t))) : {G.stored(_, G.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Hub{near_12}}, cell, dir, f, item, w)) : G.Work}
              %Equal.sym(Bool, G.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {G.stored(eM_Cell(B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Hub{near_12}}, cell, dir, f, item, w)) : G.Work}
              same_stored(B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Cross{+near_13}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Cross{near_13}}, eM_Cell(cell), dir, f, e_Item(item), B.tock_of(t)), eM_Cell(B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t))) : {G.stored(_, G.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Cross{near_13}}, cell, dir, f, item, w)) : G.Work}
              %Equal.sym(Bool, G.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {G.stored(eM_Cell(B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Cross{near_13}}, cell, dir, f, item, w)) : G.Work}
              same_stored(B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Span{phase_14, powered_15, to_16, open_17, near_18}}, eM_Cell(cell), dir, f, e_Item(item), B.tock_of(t)), eM_Cell(B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t))) : {G.stored(_, G.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, w)) : G.Work}
              %Equal.sym(Bool, G.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {G.stored(eM_Cell(B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, w)) : G.Work}
              same_stored(B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Gate{+kind_19, +item_20, +near_21}:
              match cell:
                case None{}:
                  same_lose(w)
                case Some{+y_22}:
                  match y_22:
                    case B.Belt{+load_23, +low_24, +nap_25}:
                      same_lose(w)
                    case B.Smelt{+coal_26, +sand_27, +made_28, +progress_29, +turn_30}:
                      same_lose(w)
                    case B.Held{+item_31, +from_32, +gate_33, +age_34, +sand_35, +coal_36, +silicon_37}:
                      same_lose(w)
                    case B.Lanes{+seen_38, +e_39, +n_40, +w_41, +s_42}:
                      same_lose(w)
                    case B.Stock{+sand_43, +coal_44, +silicon_45, +take_46, +turn_47, +buffer_48, +count_49, +had_50}:
                      same_lose(w)
                    case B.Flips{+e_51, +n_52, +w_53, +s_54}:
                      %Equal.sym(Bool, G.straight(kind_19, eM_Item(item_20), e_Item(item)), B.straight(kind_19, item_20, item), same_straight(kind_19, item_20, item)) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, _, dir, G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54})), G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, _, dir, G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, _, dir, G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, _, dir, G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, _, dir, G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, _, dir, G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(G.cells_of(e_Work(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(_, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(_, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(_, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54})), G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(_, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(_, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(_, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(_, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(_, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(_, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(_, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(_, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(_, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(_, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(_, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(_, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, dir), G.part_at(eL_Part(parts), B.pick4(near_21, dir)), G.cell_at(_, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(_, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), _, B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(_, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(Maybe<&2, G.Part>, G.part_at(eL_Part(parts), B.pick4(near_21, dir)), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), same_part_at(parts, B.pick4(near_21, dir))) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54})), G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), same_cell_at(B.cells_of(w), B.pick4(near_21, dir))) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54})), G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(Bool, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), dir, B.onward(me, kind_19, f), e_Item(item)), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), same_accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item)) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54})), G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(Maybe<&2, G.Part>, G.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), same_part_at(parts, B.pick4(near_21, B.right(dir)))) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54})), G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir)))), same_cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir)))) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54})), G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), B.onward(me, kind_19, f), e_Item(item)), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(Bool, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir)))), B.right(dir), B.onward(me, kind_19, f), e_Item(item)), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item)) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54})), G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(Maybe<&2, G.Part>, G.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), same_part_at(parts, B.pick4(near_21, B.left(dir)))) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54})), G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir)))), same_cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir)))) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54})), G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(Bool, G.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir)))), B.left(dir), B.onward(me, kind_19, f), e_Item(item)), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item)) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54})), G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}))), G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(Maybe<&2, G.Part>, G.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), eM_Part(B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), same_part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), _, G.cell_at(G.cells_of(G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(G.Work, G.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(w)), e_Work(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), same_flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), eM_Part(B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), G.cell_at(G.cells_of(_), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), _) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))), eL_Cell(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))), same_cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), eM_Part(B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), G.cell_at(_, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), e_Work(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), eM_Cell(B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), same_cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))) : {G.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), eM_Part(B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), _, B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), e_Item(item), e_Work(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : G.Work}
                      same_hand(n_1, parts, t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))
                    case B.Lift{+timer_55, +last_56, +partners_57}:
                      same_lose(w)
                    case B.Tray{+last_58, +count_59, +full_60, +cool_61, +warm_62, +turn_63}:
                      same_lose(w)
                    case B.Still{}:
                      same_lose(w)
            case B.Lifter{+item_64, +unit_65, +full_66}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Lifter{eM_Item(item_64), 3n, G.Grain{30n, 10n, 3n}, unit_65, full_66}}, eM_Cell(cell), dir, f, e_Item(item), B.tock_of(t)), eM_Cell(B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t))) : {G.stored(_, G.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, w)) : G.Work}
              %Equal.sym(Bool, G.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {G.stored(eM_Cell(B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, w)) : G.Work}
              same_stored(B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Stack{+dock_67, +front_68, +near_69}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Stack{dock_67, front_68, near_69}}, eM_Cell(cell), dir, f, e_Item(item), B.tock_of(t)), eM_Cell(B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t))) : {G.stored(_, G.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, w)) : G.Work}
              %Equal.sym(Bool, G.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {G.stored(eM_Cell(B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, w)) : G.Work}
              same_stored(B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Sink{}:
              same_ship(item, w)
            case B.Fixed{}:
              %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Fixed{}}, eM_Cell(cell), dir, f, e_Item(item), B.tock_of(t)), eM_Cell(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t))) : {G.stored(_, G.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Fixed{}}, cell, dir, f, item, w)) : G.Work}
              %Equal.sym(Bool, G.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {G.stored(eM_Cell(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Fixed{}}, cell, dir, f, item, w)) : G.Work}
              same_stored(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)

def eM_Work(x: Maybe<&2, B.Work>) -> Maybe<&2, G.Work>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Work(y)}

def same_sent(+ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {G.sent(ok, eL_Part(parts), t, to, dir, f, e_Item(item), e_Work(w)) == eM_Work(B.sent(ok, parts, t, to, dir, f, item, w)) : Maybe<&2, G.Work>}:
  match ok:
    case True{}:
      %Equal.sym(Maybe<&2, G.Part>, G.part_at(eL_Part(parts), to), eM_Part(B.part_at(parts, to)), same_part_at(parts, to)) : {Some{G.hand(3n, eL_Part(parts), t, to, _, G.cell_at(G.cells_of(e_Work(w)), to), dir, f, e_Item(item), e_Work(w))} == eM_Work(B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, G.Work>}
      %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {Some{G.hand(3n, eL_Part(parts), t, to, eM_Part(B.part_at(parts, to)), G.cell_at(_, to), dir, f, e_Item(item), e_Work(w))} == eM_Work(B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(B.cells_of(w)), to), eM_Cell(B.cell_at(B.cells_of(w), to)), same_cell_at(B.cells_of(w), to)) : {Some{G.hand(3n, eL_Part(parts), t, to, eM_Part(B.part_at(parts, to)), _, dir, f, e_Item(item), e_Work(w))} == eM_Work(B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, G.Work>}
      %Equal.sym(G.Work, G.hand(3n, eL_Part(parts), t, to, eM_Part(B.part_at(parts, to)), eM_Cell(B.cell_at(B.cells_of(w), to)), dir, f, e_Item(item), e_Work(w)), e_Work(B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w)), same_hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w)) : {Some{_} == eM_Work(B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, G.Work>}
      {==}
    case False{}:
      {==}

def same_give(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {G.give(eL_Part(parts), t, to, dir, f, e_Item(item), e_Work(w)) == eM_Work(B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, G.Work>}:
  %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {G.sent(G.accepts(3n, eL_Part(parts), _, to, G.part_at(eL_Part(parts), to), G.cell_at(_, to), dir, f, e_Item(item)), eL_Part(parts), t, to, dir, f, e_Item(item), e_Work(w)) == eM_Work(B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, G.Work>}
  %Equal.sym(Maybe<&2, G.Part>, G.part_at(eL_Part(parts), to), eM_Part(B.part_at(parts, to)), same_part_at(parts, to)) : {G.sent(G.accepts(3n, eL_Part(parts), eL_Cell(B.cells_of(w)), to, _, G.cell_at(eL_Cell(B.cells_of(w)), to), dir, f, e_Item(item)), eL_Part(parts), t, to, dir, f, e_Item(item), e_Work(w)) == eM_Work(B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, G.Work>}
  %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(B.cells_of(w)), to), eM_Cell(B.cell_at(B.cells_of(w), to)), same_cell_at(B.cells_of(w), to)) : {G.sent(G.accepts(3n, eL_Part(parts), eL_Cell(B.cells_of(w)), to, eM_Part(B.part_at(parts, to)), _, dir, f, e_Item(item)), eL_Part(parts), t, to, dir, f, e_Item(item), e_Work(w)) == eM_Work(B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, G.Work>}
  %Equal.sym(Bool, G.accepts(3n, eL_Part(parts), eL_Cell(B.cells_of(w)), to, eM_Part(B.part_at(parts, to)), eM_Cell(B.cell_at(B.cells_of(w), to)), dir, f, e_Item(item)), B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), same_accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item)) : {G.sent(_, eL_Part(parts), t, to, dir, f, e_Item(item), e_Work(w)) == eM_Work(B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, G.Work>}
  same_sent(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w)

def same_low_of(+c: Maybe<&2, B.Cell>) -> {G.low_of(eM_Cell(c)) == B.low_of(c) : U32}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Belt{+load_2, +low_3, +nap_4}:
          {==}
        case B.Smelt{+coal_5, +sand_6, +made_7, +progress_8, +turn_9}:
          {==}
        case B.Held{+item_10, +from_11, +gate_12, +age_13, +sand_14, +coal_15, +silicon_16}:
          {==}
        case B.Lanes{+seen_17, +e_18, +n_19, +w_20, +s_21}:
          {==}
        case B.Stock{+sand_22, +coal_23, +silicon_24, +take_25, +turn_26, +buffer_27, +count_28, +had_29}:
          {==}
        case B.Flips{+e_30, +n_31, +w_32, +s_33}:
          {==}
        case B.Lift{+timer_34, +last_35, +partners_36}:
          {==}
        case B.Tray{+last_37, +count_38, +full_39, +cool_40, +warm_41, +turn_42}:
          {==}
        case B.Still{}:
          {==}

def same_limit(+aligned: Bool, +front: Maybe<&2, Nat>, +cells: +List<B.Cell>) -> {G.limit(aligned, front, eL_Cell(cells)) == B.limit(aligned, front, cells) : U32}:
  match aligned:
    case True{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(cells), front), eM_Cell(B.cell_at(cells, front)), same_cell_at(cells, front)) : {M.rounded((M.one() - M.above(M.gap(), G.low_of(_)) : U32)) == B.limit(True{}, front, cells) : U32}
      %Equal.sym(U32, G.low_of(eM_Cell(B.cell_at(cells, front))), B.low_of(B.cell_at(cells, front)), same_low_of(B.cell_at(cells, front))) : {M.rounded((M.one() - M.above(M.gap(), _) : U32)) == B.limit(True{}, front, cells) : U32}
      {==}
    case False{}:
      {==}

def same_exits(+end: Bool, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work) -> {G.exits(end, eL_Part(parts), t, ln, e_Item(item), e_Work(w)) == eM_Work(B.exits(end, parts, t, ln, item, w)) : Maybe<&2, G.Work>}:
  match end:
    case True{}:
      match ln:
        case B.Lane{+me_1, +front_2, +rot_3}:
          same_give(parts, t, front_2, rot_3, B.From{me_1, True{}, False{}, False{}, False{}, False{}}, item, w)
    case False{}:
      {==}

def same_leave(+p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work) -> {G.leave(p, eL_Part(parts), t, ln, e_Item(item), e_Work(w)) == eM_Work(B.leave(p, parts, t, ln, item, w)) : Maybe<&2, G.Work>}:
  same_exits(U32.is_le(M.one(), p), parts, t, ln, item, w)

def e_Moved(x: B.Moved) -> G.Moved:
  match x:
    case B.Moved{cell, work}:
      G.Moved{e_Cell(cell), e_Work(work)}

def same_one.go(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work) -> {G.one.go(eM_Work(gone), e_Item(a), p, e_Work(w)) == e_Moved(B.one.go(gone, a, p, w)) : G.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_move1(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {G.move1(e_Item(a), p, eL_Part(parts), t, ln, e_Work(w)) == e_Moved(B.move1(a, p, parts, t, ln, w)) : G.Moved}:
  %Equal.sym(Maybe<&2, G.Work>, G.leave(p, eL_Part(parts), t, ln, e_Item(a), e_Work(w)), eM_Work(B.leave(p, parts, t, ln, a, w)), same_leave(p, parts, t, ln, a, w)) : {G.one.go(_, e_Item(a), p, e_Work(w)) == e_Moved(B.move1(a, p, parts, t, ln, w)) : G.Moved}
  same_one.go(B.leave(p, parts, t, ln, a, w), a, p, w)

def same_two.go(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {G.two.go(eM_Work(gone), e_Item(a), p, e_Item(b), q, speed, lim, eL_Part(parts), t, ln, e_Work(w)) == e_Moved(B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w)) : G.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      same_move1(b, M.lead(q, speed, lim), parts, t, ln, y_1)

def same_move2(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {G.move2(e_Item(a), p, e_Item(b), q, speed, lim, eL_Part(parts), t, ln, e_Work(w)) == e_Moved(B.move2(a, p, b, q, speed, lim, parts, t, ln, w)) : G.Moved}:
  %Equal.sym(Maybe<&2, G.Work>, G.leave(p, eL_Part(parts), t, ln, e_Item(a), e_Work(w)), eM_Work(B.leave(p, parts, t, ln, a, w)), same_leave(p, parts, t, ln, a, w)) : {G.two.go(_, e_Item(a), p, e_Item(b), q, speed, lim, eL_Part(parts), t, ln, e_Work(w)) == e_Moved(B.move2(a, p, b, q, speed, lim, parts, t, ln, w)) : G.Moved}
  same_two.go(B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w)

def same_three.go(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {G.three.go(eM_Work(gone), e_Item(a), p, e_Item(b), q, e_Item(c), r, speed, lim, eL_Part(parts), t, ln, e_Work(w)) == e_Moved(B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w)) : G.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      same_move2(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, y_1)

def same_move3(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {G.move3(e_Item(a), p, e_Item(b), q, e_Item(c), r, speed, lim, eL_Part(parts), t, ln, e_Work(w)) == e_Moved(B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w)) : G.Moved}:
  %Equal.sym(Maybe<&2, G.Work>, G.leave(p, eL_Part(parts), t, ln, e_Item(a), e_Work(w)), eM_Work(B.leave(p, parts, t, ln, a, w)), same_leave(p, parts, t, ln, a, w)) : {G.three.go(_, e_Item(a), p, e_Item(b), q, e_Item(c), r, speed, lim, eL_Part(parts), t, ln, e_Work(w)) == e_Moved(B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w)) : G.Moved}
  same_three.go(B.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w)

def same_roll(+load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {G.roll(e_Load(load), nap, speed, lim, eL_Part(parts), t, ln, e_Work(w)) == e_Moved(B.roll(load, nap, speed, lim, parts, t, ln, w)) : G.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a_1, +p_2}:
      same_move1(a_1, M.lead(p_2, speed, lim), parts, t, ln, w)
    case M.Two{+a_3, +p_4, +b_5, +q_6}:
      same_move2(a_3, M.lead(p_4, speed, lim), b_5, q_6, speed, lim, parts, t, ln, w)
    case M.Three{+a_7, +p_8, +b_9, +q_10, +c_11, +r_12}:
      same_move3(a_7, M.lead(p_8, speed, lim), b_9, q_10, c_11, r_12, speed, lim, parts, t, ln, w)

def e_Offer(x: B.Offer) -> G.Offer:
  match x:
    case B.Offer{sand, coal, silicon, open, skip}:
      G.Offer{G.item_if(sand, 0n, G.item_if(coal, 1n, G.item_if(silicon, 2n, Nil{}))), open, skip}

def same_only(+item: M.Item, +skip: Maybe<&2, Nat>) -> {G.only(e_Item(item), skip) == e_Offer(B.only(item, skip)) : G.Offer}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

# ---- What a neighbour takes ----
def takes_same(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +i: M.Item) ->
    {G.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to}, List.get(&2, G.Part, eL_Part(parts), to), List.get(&2, G.Cell, eL_Cell(cells), to), dir, f, e_Item(i)) ==
      B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, i) : Bool}:
  +ts = {eL_Part(parts) : +List<G.Part>}
  +cs = {eL_Cell(cells) : +List<G.Cell>}
  +end = {B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, i) : Bool}
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, ts, to), eM_Part(List.get(&2, B.Part, parts, to)), get_Part(parts, to)) :
    {G.accepts(3n, ts, cs, Some{to}, _, List.get(&2, G.Cell, cs, to), dir, f, e_Item(i)) == end : Bool}
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cs, to), eM_Cell(List.get(&2, B.Cell, cells, to)), get_Cell(cells, to)) :
    {G.accepts(3n, ts, cs, Some{to}, eM_Part(List.get(&2, B.Part, parts, to)), _, dir, f, e_Item(i)) == end : Bool}
  same_accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, i)

def or_item(yes: Bool, i: M.Item, old: Maybe<&2, M.Item>) -> Maybe<&2, M.Item>:
  match yes:
    case True{}:
      Some{i}
    case False{}:
      old

def first3_is(x: Bool, y: Bool, z: Bool) -> {or_item(x, M.Sand{}, or_item(y, M.Coal{}, or_item(z, M.Silicon{}, None{}))) == B.first3(x, y, z) : Maybe<&2, M.Item>}:
  match x y z:
    case True{} y z:
      {==}
    case False{} True{} z:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

def first_at(ok: Bool, +i: M.Item, +c: Maybe<&2, Nat>, +old: Maybe<&2, M.Item>, +e: {c == eM_Item(old) : Maybe<&2, Nat>}) ->
    {G.first_taken(ok, e_Item(i), u => c) == eM_Item(or_item(ok, i, old)) : Maybe<&2, Nat>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      e

# One item more in front.
def offer_step(a: Bool, +i: M.Item, +rest: +List<Nat>, +old: Maybe<&2, M.Item>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot,
  +e: {G.wanted_one(rest, eL_Part(parts), eL_Cell(cells), f, to, dir) == eM_Item(old) : Maybe<&2, Nat>}) ->
    {G.wanted_one(G.item_if(a, e_Item(i), rest), eL_Part(parts), eL_Cell(cells), f, to, dir) ==
      eM_Item(or_item(a && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, i), i, old)) : Maybe<&2, Nat>}:
  match a:
    case False{}:
      e
    case True{}:
      +ts = {eL_Part(parts) : +List<G.Part>}
      +cs = {eL_Cell(cells) : +List<G.Cell>}
      +x = {B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, i) : Bool}
      +c = {G.wanted_one(rest, ts, cs, f, to, dir) : Maybe<&2, Nat>}
      %Equal.sym(Bool, G.accepts(3n, ts, cs, Some{to}, List.get(&2, G.Part, ts, to), List.get(&2, G.Cell, cs, to), dir, f, e_Item(i)), x, takes_same(parts, cells, f, to, dir, i)) :
        {G.first_taken(_, e_Item(i), u => c) == eM_Item(or_item(x, i, old)) : Maybe<&2, Nat>}
      first_at(x, i, c, old, e)

def wants_ok(ok: Bool, +a: Bool, +b: Bool, +c: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot) ->
    {G.wants_if(ok, G.item_if(a, 0n, G.item_if(b, 1n, G.item_if(c, 2n, []))), eL_Part(parts), eL_Cell(cells), f, to, dir) == eM_Item(B.first3(
      ok && (a && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})),
      ok && (b && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{})),
      ok && (c && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{})))) : Maybe<&2, Nat>}:
  match ok:
    case False{}:
      {==}
    case True{}:
      +x = {a && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{}) : Bool}
      +y = {b && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{}) : Bool}
      +z = {c && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{}) : Bool}
      %first3_is(x, y, z) : {G.wanted_one(G.item_if(a, 0n, G.item_if(b, 1n, G.item_if(c, 2n, []))), eL_Part(parts), eL_Cell(cells), f, to, dir) == eM_Item(_) : Maybe<&2, Nat>}
      offer_step(a, M.Sand{}, G.item_if(b, 1n, G.item_if(c, 2n, [])), or_item(y, M.Coal{}, or_item(z, M.Silicon{}, None{})), parts, cells, f, to, dir,
        offer_step(b, M.Coal{}, G.item_if(c, 2n, []), or_item(z, M.Silicon{}, None{}), parts, cells, f, to, dir,
          offer_step(c, M.Silicon{}, [], None{}, parts, cells, f, to, dir, {==})))

def same_wants(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, o: B.Offer, way: B.Way) ->
    {G.wants(eL_Part(parts), eL_Cell(cells), f, e_Offer(o), way) == eM_Item(B.wants(parts, cells, f, o, way)) : Maybe<&2, Nat>}:
  match o way:
    case B.Offer{+a, +b, +c, +open, +skip} B.Way{+to, +dir}:
      wants_ok(B.bit(open, dir) && Bool.not(B.skipped(skip, to)), a, b, c, parts, cells, f, to, dir)

def same_due(+now: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +way: B.Way) -> {G.due(now, eL_Part(parts), eL_Cell(cells), f, e_Offer(o), way) == eM_Item(B.due(now, parts, cells, f, o, way)) : Maybe<&2, Nat>}:
  match now:
    case True{}:
      same_wants(parts, cells, f, o, way)
    case False{}:
      {==}

def e_Found(x: B.Found) -> G.Found:
  match x:
    case B.Found{k, to, dir, item}:
      G.Found{k, to, dir, e_Item(item)}

def eM_Found(x: Maybe<&2, B.Found>) -> Maybe<&2, G.Found>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Found(y)}

def found_at(x: Maybe<&2, M.Item>, way: B.Way, +k: Nat, +a: Maybe<&2, B.Found>, +c: Maybe<&2, G.Found>, +e: {c == eM_Found(a) : Maybe<&2, G.Found>}) ->
    {G.found(eM_Item(x), way, k, u => c) == eM_Found(B.found(x, way, k, u => a)) : Maybe<&2, G.Found>}:
  match x way:
    case None{} way:
      e
    case Some{i} B.Way{to, dir}:
      {==}

def same_seek(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) ->
    {G.seek(ways, k, turn, late, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) == eM_Found(B.seek(ways, k, turn, late, parts, cells, f, o)) : Maybe<&2, G.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, k), late)) : Bool}
      +more = {G.seek(rest, 1n+k, turn, late, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) : Maybe<&2, G.Found>}
      +old = {B.seek(rest, 1n+k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}
      %Equal.sym(Maybe<&2, Nat>, G.due(b, eL_Part(parts), eL_Cell(cells), f, e_Offer(o), way), eM_Item(B.due(b, parts, cells, f, o, way)), same_due(b, parts, cells, f, o, way)) :
        {G.found(_, way, k, u => more) == eM_Found(B.found(B.due(b, parts, cells, f, o, way), way, k, u => old)) : Maybe<&2, G.Found>}
      found_at(B.due(b, parts, cells, f, o, way), way, k, old, more, same_seek(rest, 1n+k, turn, late, parts, cells, f, o))

def same_or_early(+got: Maybe<&2, B.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) -> {G.or_early(eM_Found(got), ways, turn, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) == eM_Found(B.or_early(got, ways, turn, parts, cells, f, o)) : Maybe<&2, G.Found>}:
  match got:
    case None{}:
      same_seek(ways, 0n, turn, False{}, parts, cells, f, o)
    case Some{+y_1}:
      {==}

def same_scan(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) -> {G.scan(ways, turn, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) == eM_Found(B.scan(ways, turn, parts, cells, f, o)) : Maybe<&2, G.Found>}:
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways, 0n, turn, True{}, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)), eM_Found(B.seek(ways, 0n, turn, True{}, parts, cells, f, o)), same_seek(ways, 0n, turn, True{}, parts, cells, f, o)) : {G.or_early(_, ways, turn, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) == eM_Found(B.scan(ways, turn, parts, cells, f, o)) : Maybe<&2, G.Found>}
  same_or_early(B.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o)

def e_Sent(x: B.Sent) -> G.Sent:
  match x:
    case B.Sent{turn, item, work}:
      G.Sent{turn, e_Item(item), e_Work(work)}

def eM_Sent(x: Maybe<&2, B.Sent>) -> Maybe<&2, G.Sent>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Sent(y)}

def same_emit(+got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work) -> {G.emit(eM_Found(got), eL_Part(parts), t, f, e_Work(w)) == eM_Sent(B.emit(got, parts, t, f, w)) : Maybe<&2, G.Sent>}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, eL_Part(parts), to_3), eM_Part(List.get(&2, B.Part, parts, to_3)), get_Part(parts, to_3)) : {Some{G.Sent{1n+k_2, e_Item(item_5), G.hand(3n, eL_Part(parts), t, Some{to_3}, _, List.get(&2, G.Cell, G.cells_of(e_Work(w)), to_3), dir_4, f, e_Item(item_5), e_Work(w))}} == eM_Sent(B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, G.Sent>}
          %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {Some{G.Sent{1n+k_2, e_Item(item_5), G.hand(3n, eL_Part(parts), t, Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), List.get(&2, G.Cell, _, to_3), dir_4, f, e_Item(item_5), e_Work(w))}} == eM_Sent(B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, G.Sent>}
          %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, eL_Cell(B.cells_of(w)), to_3), eM_Cell(List.get(&2, B.Cell, B.cells_of(w), to_3)), get_Cell(B.cells_of(w), to_3)) : {Some{G.Sent{1n+k_2, e_Item(item_5), G.hand(3n, eL_Part(parts), t, Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), _, dir_4, f, e_Item(item_5), e_Work(w))}} == eM_Sent(B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, G.Sent>}
          %Equal.sym(G.Work, G.hand(3n, eL_Part(parts), t, Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), eM_Cell(List.get(&2, B.Cell, B.cells_of(w), to_3)), dir_4, f, e_Item(item_5), e_Work(w)), e_Work(B.hand(3n, parts, t, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w)), same_hand(3n, parts, t, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w)) : {Some{G.Sent{1n+k_2, e_Item(item_5), _}} == eM_Sent(B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, G.Sent>}
          {==}

def same_unload(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work) -> {G.unload(eL_Part(parts), t, me, near, turn, e_Offer(o), e_Work(w)) == eM_Sent(B.unload(parts, t, me, near, turn, o, w)) : Maybe<&2, G.Sent>}:
  %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {G.emit(G.scan(near, turn, eL_Part(parts), _, B.plain(me), e_Offer(o)), eL_Part(parts), t, B.plain(me), e_Work(w)) == eM_Sent(B.unload(parts, t, me, near, turn, o, w)) : Maybe<&2, G.Sent>}
  %Equal.sym(Maybe<&2, G.Found>, G.scan(near, turn, eL_Part(parts), eL_Cell(B.cells_of(w)), B.plain(me), e_Offer(o)), eM_Found(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o)), same_scan(near, turn, parts, B.cells_of(w), B.plain(me), o)) : {G.emit(_, eL_Part(parts), t, B.plain(me), e_Work(w)) == eM_Sent(B.unload(parts, t, me, near, turn, o, w)) : Maybe<&2, G.Sent>}
  same_emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w)

def same_silicon_only() -> {G.only(2n, None{}) == e_Offer(B.silicon_only()) : G.Offer}:
  same_only(M.Silicon{}, None{})

def same_crafted(+out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work) -> {G.crafted(eM_Sent(out), Rs.silicon_smelter(), Con{sand, Con{coal, Con{made, Nil{}}}}, progress, turn, e_Work(w)) == e_Moved(B.crafted(out, coal, sand, made, progress, turn, w)) : G.Moved}:
  match out:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          {==}

# ---- The smelter ----
def sub_none(n: Nat) -> {n == Nat.sub(n, 0n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      {==}

def le_any(n: Nat) -> {True{} == Nat.is_le(0n, n) : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      {==}

def same_heat(unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {G.heat(unfinished, Rs.silicon_smelter(), [2n+sand, 1n+coal, made], progress, full, turn, eL_Part(parts), t, me, near, e_Work(w)) ==
      e_Moved(B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w)) : G.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      +u = {G.unload(eL_Part(parts), t, me, near, turn, G.only(2n, None{}), e_Work(w)) : Maybe<&2, G.Sent>}
      +old = {B.unload(parts, t, me, near, turn, B.silicon_only(), w) : Maybe<&2, B.Sent>}
      +p = {M.within((progress - full : U32)) : U32}
      +end = {e_Moved(B.crafted(old, coal, sand, made, p, turn, w)) : G.Moved}
      %sub_none(sand) : {G.crafted(u, Rs.silicon_smelter(), [_, Nat.sub(coal, 0n), Nat.sub(made, 0n)], p, turn, e_Work(w)) == end : G.Moved}
      %sub_none(coal) : {G.crafted(u, Rs.silicon_smelter(), [sand, _, Nat.sub(made, 0n)], p, turn, e_Work(w)) == end : G.Moved}
      %sub_none(made) : {G.crafted(u, Rs.silicon_smelter(), [sand, coal, _], p, turn, e_Work(w)) == end : G.Moved}
      %Equal.sym(Maybe<&2, G.Sent>, u, eM_Sent(old), same_unload(parts, t, me, near, turn, B.silicon_only(), w)) :
        {G.crafted(_, Rs.silicon_smelter(), [sand, coal, made], p, turn, e_Work(w)) == end : G.Moved}
      same_crafted(old, coal, sand, made, p, turn, w)

def same_cook(ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {G.cook(ready && G.affords([sand, coal, made], [2n, 1n, 0n]), Rs.silicon_smelter(), [sand, coal, made], progress, turn, gain, full, eL_Part(parts), t, me, near, e_Work(w)) ==
      e_Moved(B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w)) : G.Moved}:
  match ready coal sand:
    case False{} coal sand:
      {==}
    case True{} coal 0n:
      {==}
    case True{} coal 1n:
      {==}
    case True{} 0n 2n++s:
      %le_any(s) : {G.cook(_ && False{}, Rs.silicon_smelter(), [2n+s, 0n, made], progress, turn, gain, full, eL_Part(parts), t, me, near, e_Work(w)) ==
        e_Moved(B.cook(True{}, 0n, 2n+s, made, progress, turn, gain, full, parts, t, me, near, w)) : G.Moved}
      {==}
    case True{} 1n++c 2n++s:
      +end = {e_Moved(B.cook(True{}, 1n+c, 2n+s, made, progress, turn, gain, full, parts, t, me, near, w)) : G.Moved}
      %le_any(s) : {G.cook(_ && (Nat.is_le(0n, c) && (Nat.is_le(0n, made) && True{})), Rs.silicon_smelter(), [2n+s, 1n+c, made], progress, turn, gain, full, eL_Part(parts), t, me, near, e_Work(w)) == end : G.Moved}
      %le_any(c) : {G.cook(_ && (Nat.is_le(0n, made) && True{}), Rs.silicon_smelter(), [2n+s, 1n+c, made], progress, turn, gain, full, eL_Part(parts), t, me, near, e_Work(w)) == end : G.Moved}
      %le_any(made) : {G.cook(_ && True{}, Rs.silicon_smelter(), [2n+s, 1n+c, made], progress, turn, gain, full, eL_Part(parts), t, me, near, e_Work(w)) == end : G.Moved}
      same_heat(U32.is_lt(M.rounded((progress + gain : U32)), full), c, s, made, M.rounded((progress + gain : U32)), full, turn, parts, t, me, near, w)

def same_dumped(out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work) ->
    {G.dumped(eM_Sent(out), Rs.silicon_smelter(), [sand, coal, 1n+made], progress, turn, e_Work(w)) == e_Moved(B.dumped(out, coal, sand, made, progress, turn, w)) : G.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      %sub_none(made) : {G.Moved{G.Craft{Rs.silicon_smelter(), [sand, coal, _], progress, k}, e_Work(v)} == G.Moved{G.Craft{Rs.silicon_smelter(), [sand, coal, made], progress, k}, e_Work(v)} : G.Moved}
      {==}

def same_dump(fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, r: B.Moved) ->
    {G.dump(fire, eL_Part(parts), t, me, near, e_Moved(r)) == e_Moved(B.dump(fire, parts, t, me, near, r)) : G.Moved}:
  match fire r:
    case False{} r:
      {==}
    case True{} B.Moved{B.Smelt{coal, sand, 0n, progress, turn}, w}:
      {==}
    case True{} B.Moved{B.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +w}:
      +old = {B.unload(parts, t, me, near, turn, B.silicon_only(), w) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(eL_Part(parts), t, me, near, turn, G.only(2n, None{}), e_Work(w)), eM_Sent(old), same_unload(parts, t, me, near, turn, B.silicon_only(), w)) :
        {G.dumped(_, Rs.silicon_smelter(), [sand, coal, 1n+made], progress, turn, e_Work(w)) == e_Moved(B.dumped(old, coal, sand, made, progress, turn, w)) : G.Moved}
      same_dumped(old, coal, sand, made, progress, turn, w)
    case True{} B.Moved{B.Belt{a, b, c}, w}:
      {==}
    case True{} B.Moved{B.Held{a, b, c, d, e, f, g}, w}:
      {==}
    case True{} B.Moved{B.Lanes{a, b, c, d, e}, w}:
      {==}
    case True{} B.Moved{B.Stock{a, b, c, d, e, f, g, h}, w}:
      {==}
    case True{} B.Moved{B.Flips{a, b, c, d}, w}:
      {==}
    case True{} B.Moved{B.Lift{a, b, c}, w}:
      {==}
    case True{} B.Moved{B.Tray{a, b, c, d, e, f}, w}:
      {==}
    case True{} B.Moved{B.Still{}, w}:
      {==}

def same_cycle(+item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> {G.nth0(Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(item)) == B.cycle(item, sand, coal, silicon) : Nat}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_emptied(+item: M.Item, +k: Nat, +sand: Nat, +coal: Nat, +silicon: Nat) -> {G.emptied(e_Item(item), k, Con{sand, Con{coal, Con{silicon, Nil{}}}}) == e_Cell(B.emptied(item, k, sand, coal, silicon)) : G.Cell}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_slow(+p: Maybe<&2, B.Part>) -> {G.slow(eM_Part(p)) == B.slow(p) : Bool}:
  match p:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          {==}
        case B.Oven{+powered_7, +gain_8, +full_9, +near_10}:
          {==}
        case B.Hub{+near_11}:
          {==}
        case B.Cross{+near_12}:
          {==}
        case B.Span{+phase_13, +powered_14, +to_15, +open_16, +near_17}:
          {==}
        case B.Gate{+kind_18, +item_19, +near_20}:
          {==}
        case B.Lifter{+item_21, +unit_22, +full_23}:
          {==}
        case B.Stack{+dock_24, +front_25, +near_26}:
          {==}
        case B.Sink{}:
          {==}
        case B.Fixed{}:
          {==}

def same_hub_send(+go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {G.hub_send(go, eL_Part(parts), t, me, e_Item(item), from, gate, age, Con{sand, Con{coal, Con{silicon, Nil{}}}}, k, to, dir, e_Work(w)) == e_Moved(B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : G.Moved}:
  match go:
    case True{}:
      %Equal.sym(G.Cell, G.emptied(e_Item(item), 1n+k, Con{sand, Con{coal, Con{silicon, Nil{}}}}), e_Cell(B.emptied(item, 1n+k, sand, coal, silicon)), same_emptied(item, 1n+k, sand, coal, silicon)) : {G.Moved{_, G.hand(3n, eL_Part(parts), t, Some{to}, List.get(&2, G.Part, eL_Part(parts), to), List.get(&2, G.Cell, G.cells_of(e_Work(w)), to), dir, B.plain(me), e_Item(item), e_Work(w))} == e_Moved(B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : G.Moved}
      %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, eL_Part(parts), to), eM_Part(List.get(&2, B.Part, parts, to)), get_Part(parts, to)) : {G.Moved{e_Cell(B.emptied(item, 1n+k, sand, coal, silicon)), G.hand(3n, eL_Part(parts), t, Some{to}, _, List.get(&2, G.Cell, G.cells_of(e_Work(w)), to), dir, B.plain(me), e_Item(item), e_Work(w))} == e_Moved(B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : G.Moved}
      %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {G.Moved{e_Cell(B.emptied(item, 1n+k, sand, coal, silicon)), G.hand(3n, eL_Part(parts), t, Some{to}, eM_Part(List.get(&2, B.Part, parts, to)), List.get(&2, G.Cell, _, to), dir, B.plain(me), e_Item(item), e_Work(w))} == e_Moved(B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : G.Moved}
      %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, eL_Cell(B.cells_of(w)), to), eM_Cell(List.get(&2, B.Cell, B.cells_of(w), to)), get_Cell(B.cells_of(w), to)) : {G.Moved{e_Cell(B.emptied(item, 1n+k, sand, coal, silicon)), G.hand(3n, eL_Part(parts), t, Some{to}, eM_Part(List.get(&2, B.Part, parts, to)), _, dir, B.plain(me), e_Item(item), e_Work(w))} == e_Moved(B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : G.Moved}
      %Equal.sym(G.Work, G.hand(3n, eL_Part(parts), t, Some{to}, eM_Part(List.get(&2, B.Part, parts, to)), eM_Cell(List.get(&2, B.Cell, B.cells_of(w), to)), dir, B.plain(me), e_Item(item), e_Work(w)), e_Work(B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w)), same_hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w)) : {G.Moved{e_Cell(B.emptied(item, 1n+k, sand, coal, silicon)), _} == e_Moved(B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : G.Moved}
      {==}
    case False{}:
      {==}

def same_hub_go(+got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work) -> {G.hub_go(eM_Found(got), eL_Part(parts), t, me, e_Item(item), from, gate, age, Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Work(w)) == e_Moved(B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w)) : G.Moved}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, eL_Part(parts), to_3), eM_Part(List.get(&2, B.Part, parts, to_3)), get_Part(parts, to_3)) : {G.hub_send((Nat.is_le(8n, age) || Bool.not(G.slow(_))), eL_Part(parts), t, me, e_Item(item), from, gate, age, Con{sand, Con{coal, Con{silicon, Nil{}}}}, k_2, to_3, dir_4, e_Work(w)) == e_Moved(B.hub_go(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, me, item, from, gate, age, sand, coal, silicon, w)) : G.Moved}
          %Equal.sym(Bool, G.slow(eM_Part(List.get(&2, B.Part, parts, to_3))), B.slow(List.get(&2, B.Part, parts, to_3)), same_slow(List.get(&2, B.Part, parts, to_3))) : {G.hub_send((Nat.is_le(8n, age) || Bool.not(_)), eL_Part(parts), t, me, e_Item(item), from, gate, age, Con{sand, Con{coal, Con{silicon, Nil{}}}}, k_2, to_3, dir_4, e_Work(w)) == e_Moved(B.hub_go(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, me, item, from, gate, age, sand, coal, silicon, w)) : G.Moved}
          same_hub_send((Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to_3)))), parts, t, me, item, from, gate, age, sand, coal, silicon, k_2, to_3, dir_4, w)

def same_hub(+held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {G.hub(eM_Item(held), from, gate, age, Con{sand, Con{coal, Con{silicon, Nil{}}}}, eL_Part(parts), t, me, near, e_Work(w)) == e_Moved(B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : G.Moved}:
  match held:
    case None{}:
      {==}
    case Some{+y_1}:
      %Equal.sym(Nat, G.nth0(Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(y_1)), B.cycle(y_1, sand, coal, silicon), same_cycle(y_1, sand, coal, silicon)) : {G.hub_go(G.scan(near, _, eL_Part(parts), G.cells_of(e_Work(w)), B.plain(me), G.only(e_Item(y_1), B.skip_if(gate, from))), eL_Part(parts), t, me, e_Item(y_1), from, gate, Nat.min(8n, 1n+age), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Work(w)) == e_Moved(B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : G.Moved}
      %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {G.hub_go(G.scan(near, B.cycle(y_1, sand, coal, silicon), eL_Part(parts), _, B.plain(me), G.only(e_Item(y_1), B.skip_if(gate, from))), eL_Part(parts), t, me, e_Item(y_1), from, gate, Nat.min(8n, 1n+age), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Work(w)) == e_Moved(B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : G.Moved}
      %Equal.sym(G.Offer, G.only(e_Item(y_1), B.skip_if(gate, from)), e_Offer(B.only(y_1, B.skip_if(gate, from))), same_only(y_1, B.skip_if(gate, from))) : {G.hub_go(G.scan(near, B.cycle(y_1, sand, coal, silicon), eL_Part(parts), eL_Cell(B.cells_of(w)), B.plain(me), _), eL_Part(parts), t, me, e_Item(y_1), from, gate, Nat.min(8n, 1n+age), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Work(w)) == e_Moved(B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : G.Moved}
      %Equal.sym(Maybe<&2, G.Found>, G.scan(near, B.cycle(y_1, sand, coal, silicon), eL_Part(parts), eL_Cell(B.cells_of(w)), B.plain(me), e_Offer(B.only(y_1, B.skip_if(gate, from)))), eM_Found(B.scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from)))), same_scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from)))) : {G.hub_go(_, eL_Part(parts), t, me, e_Item(y_1), from, gate, Nat.min(8n, 1n+age), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Work(w)) == e_Moved(B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : G.Moved}
      same_hub_go(B.scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from))), parts, t, me, y_1, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w)

def same_ripe_give(+ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {G.ripe_give(ripe, eL_Part(parts), t, to, dir, f, e_Item(item), e_Work(w)) == eM_Work(B.ripe_give(ripe, parts, t, to, dir, f, item, w)) : Maybe<&2, G.Work>}:
  match ripe:
    case True{}:
      same_give(parts, t, to, dir, f, item, w)
    case False{}:
      {==}

def e_Passed(x: B.Passed) -> G.Passed:
  match x:
    case B.Passed{rest, work}:
      G.Passed{eL_Parcel(rest), e_Work(work)}

def same_lane_go(+got: Maybe<&2, B.Work>, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work) -> {G.lane_go(eM_Work(got), e_Item(item), age, eL_Parcel(rest), e_Work(w)) == e_Passed(B.lane_go(got, item, age, rest, w)) : G.Passed}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_lane(+q: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work) -> {G.lane(eL_Parcel(q), wait, eL_Part(parts), t, to, dir, f, e_Work(w)) == e_Passed(B.lane(q, wait, parts, t, to, dir, f, w)) : G.Passed}:
  match q:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Parcel{+item_3, +age_4}:
          %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(wait, age_4), eL_Part(parts), t, to, dir, f, e_Item(item_3), e_Work(w)), eM_Work(B.ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w)), same_ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w)) : {G.lane_go(_, e_Item(item_3), age_4, eL_Parcel(r_2), e_Work(w)) == e_Passed(B.lane(Con{B.Parcel{item_3, age_4}, r_2}, wait, parts, t, to, dir, f, w)) : G.Passed}
          same_lane_go(B.ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w), item_3, age_4, r_2, w)

def same_older(+q: +List<B.Parcel>, +cap: Nat) -> {G.older(eL_Parcel(q), cap) == eL_Parcel(B.older(q, cap)) : +List<G.Parcel>}:
  match q:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Parcel{+item_3, +age_4}:
          %Equal.sym(+List<G.Parcel>, G.older(eL_Parcel(r_2), cap), eL_Parcel(B.older(r_2, cap)), same_older(r_2, cap)) : {Con{G.Parcel{e_Item(item_3), Nat.min(cap, 1n+age_4)}, _} == eL_Parcel(B.older(Con{B.Parcel{item_3, age_4}, r_2}, cap)) : +List<G.Parcel>}
          {==}

def same_cross_s(+ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick) -> {G.cross_s(e_Passed(ps), eL_Parcel(e), eL_Parcel(n), eL_Parcel(w), t) == e_Moved(B.cross_s(ps, e, n, w, t)) : G.Moved}:
  match ps:
    case B.Passed{+rest_1, +work_2}:
      %Equal.sym(+List<G.Parcel>, G.older(eL_Parcel(e), 26n), eL_Parcel(B.older(e, 26n)), same_older(e, 26n)) : {G.Moved{G.Lanes{B.tock_of(t), _, G.older(eL_Parcel(n), 26n), G.older(eL_Parcel(w), 26n), G.older(eL_Parcel(rest_1), 26n)}, e_Work(work_2)} == e_Moved(B.cross_s(B.Passed{rest_1, work_2}, e, n, w, t)) : G.Moved}
      %Equal.sym(+List<G.Parcel>, G.older(eL_Parcel(n), 26n), eL_Parcel(B.older(n, 26n)), same_older(n, 26n)) : {G.Moved{G.Lanes{B.tock_of(t), eL_Parcel(B.older(e, 26n)), _, G.older(eL_Parcel(w), 26n), G.older(eL_Parcel(rest_1), 26n)}, e_Work(work_2)} == e_Moved(B.cross_s(B.Passed{rest_1, work_2}, e, n, w, t)) : G.Moved}
      %Equal.sym(+List<G.Parcel>, G.older(eL_Parcel(w), 26n), eL_Parcel(B.older(w, 26n)), same_older(w, 26n)) : {G.Moved{G.Lanes{B.tock_of(t), eL_Parcel(B.older(e, 26n)), eL_Parcel(B.older(n, 26n)), _, G.older(eL_Parcel(rest_1), 26n)}, e_Work(work_2)} == e_Moved(B.cross_s(B.Passed{rest_1, work_2}, e, n, w, t)) : G.Moved}
      %Equal.sym(+List<G.Parcel>, G.older(eL_Parcel(rest_1), 26n), eL_Parcel(B.older(rest_1, 26n)), same_older(rest_1, 26n)) : {G.Moved{G.Lanes{B.tock_of(t), eL_Parcel(B.older(e, 26n)), eL_Parcel(B.older(n, 26n)), eL_Parcel(B.older(w, 26n)), _}, e_Work(work_2)} == e_Moved(B.cross_s(B.Passed{rest_1, work_2}, e, n, w, t)) : G.Moved}
      {==}

def same_cross_w(+pw: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> {G.cross_w(e_Passed(pw), eL_Parcel(e), eL_Parcel(n), eL_Parcel(s), eL_Part(parts), t, me, near) == e_Moved(B.cross_w(pw, e, n, s, parts, t, me, near)) : G.Moved}:
  match pw:
    case B.Passed{+rest_1, +work_2}:
      %Equal.sym(G.Passed, G.lane(eL_Parcel(s), 26n, eL_Part(parts), t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), e_Work(work_2)), e_Passed(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2)), same_lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2)) : {G.cross_s(_, eL_Parcel(e), eL_Parcel(n), eL_Parcel(rest_1), t) == e_Moved(B.cross_w(B.Passed{rest_1, work_2}, e, n, s, parts, t, me, near)) : G.Moved}
      same_cross_s(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2), e, n, rest_1, t)

def same_cross_n(+pn: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> {G.cross_n(e_Passed(pn), eL_Parcel(e), eL_Parcel(w), eL_Parcel(s), eL_Part(parts), t, me, near) == e_Moved(B.cross_n(pn, e, w, s, parts, t, me, near)) : G.Moved}:
  match pn:
    case B.Passed{+rest_1, +work_2}:
      %Equal.sym(G.Passed, G.lane(eL_Parcel(w), 26n, eL_Part(parts), t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), e_Work(work_2)), e_Passed(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2)), same_lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2)) : {G.cross_w(_, eL_Parcel(e), eL_Parcel(rest_1), eL_Parcel(s), eL_Part(parts), t, me, near) == e_Moved(B.cross_n(B.Passed{rest_1, work_2}, e, w, s, parts, t, me, near)) : G.Moved}
      same_cross_w(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2), e, rest_1, s, parts, t, me, near)

def same_cross_e(+pe: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> {G.cross_e(e_Passed(pe), eL_Parcel(n), eL_Parcel(w), eL_Parcel(s), eL_Part(parts), t, me, near) == e_Moved(B.cross_e(pe, n, w, s, parts, t, me, near)) : G.Moved}:
  match pe:
    case B.Passed{+rest_1, +work_2}:
      %Equal.sym(G.Passed, G.lane(eL_Parcel(n), 26n, eL_Part(parts), t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), e_Work(work_2)), e_Passed(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2)), same_lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2)) : {G.cross_n(_, eL_Parcel(rest_1), eL_Parcel(w), eL_Parcel(s), eL_Part(parts), t, me, near) == e_Moved(B.cross_e(B.Passed{rest_1, work_2}, n, w, s, parts, t, me, near)) : G.Moved}
      same_cross_n(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2), rest_1, w, s, parts, t, me, near)

def same_cross(+e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work) -> {G.cross(eL_Parcel(e), eL_Parcel(n), eL_Parcel(w), eL_Parcel(s), eL_Part(parts), t, me, near, e_Work(v)) == e_Moved(B.cross(e, n, w, s, parts, t, me, near, v)) : G.Moved}:
  %Equal.sym(G.Passed, G.lane(eL_Parcel(e), 26n, eL_Part(parts), t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), e_Work(v)), e_Passed(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v)), same_lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v)) : {G.cross_e(_, eL_Parcel(n), eL_Parcel(w), eL_Parcel(s), eL_Part(parts), t, me, near) == e_Moved(B.cross(e, n, w, s, parts, t, me, near, v)) : G.Moved}
  same_cross_e(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near)

def e_Taken(x: B.Taken) -> G.Taken:
  match x:
    case B.Taken{item, sand, coal, silicon, take}:
      G.Taken{eM_Item(item), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take)}

# ---- Taking the next item ----
def same_take_sand(sand: Nat, coal: Nat, silicon: Nat) -> {G.take_next(0n, [sand, coal, silicon]) == e_Taken(B.take_sand(sand, coal, silicon)) : G.Taken}:
  match sand coal silicon:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n++si:
      %sub_none(si) : {G.Taken{Some{2n}, [0n, 0n, _], 0n} == G.Taken{Some{2n}, [0n, 0n, si], 0n} : G.Taken}
      {==}
    case 0n 1n++co 0n:
      %sub_none(co) : {G.Taken{Some{1n}, [0n, _, 0n], 2n} == G.Taken{Some{1n}, [0n, co, 0n], 2n} : G.Taken}
      {==}
    case 0n 1n++co 1n++si:
      %sub_none(co) : {G.Taken{Some{1n}, [0n, _, 1n+si], 2n} == G.Taken{Some{1n}, [0n, co, 1n+si], 2n} : G.Taken}
      {==}
    case 1n++sa 0n 0n:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 0n, 0n], 1n} == G.Taken{Some{0n}, [sa, 0n, 0n], 1n} : G.Taken}
      {==}
    case 1n++sa 0n 1n++si:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 0n, 1n+si], 1n} == G.Taken{Some{0n}, [sa, 0n, 1n+si], 1n} : G.Taken}
      {==}
    case 1n++sa 1n++co 0n:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 1n+co, 0n], 1n} == G.Taken{Some{0n}, [sa, 1n+co, 0n], 1n} : G.Taken}
      {==}
    case 1n++sa 1n++co 1n++si:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 1n+co, 1n+si], 1n} == G.Taken{Some{0n}, [sa, 1n+co, 1n+si], 1n} : G.Taken}
      {==}

def same_take_coal(coal: Nat, silicon: Nat, sand: Nat) -> {G.take_next(1n, [sand, coal, silicon]) == e_Taken(B.take_coal(coal, silicon, sand)) : G.Taken}:
  match coal silicon sand:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n++sa:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 0n, 0n], 1n} == G.Taken{Some{0n}, [sa, 0n, 0n], 1n} : G.Taken}
      {==}
    case 0n 1n++si 0n:
      %sub_none(si) : {G.Taken{Some{2n}, [0n, 0n, _], 0n} == G.Taken{Some{2n}, [0n, 0n, si], 0n} : G.Taken}
      {==}
    case 0n 1n++si 1n++sa:
      %sub_none(si) : {G.Taken{Some{2n}, [1n+sa, 0n, _], 0n} == G.Taken{Some{2n}, [1n+sa, 0n, si], 0n} : G.Taken}
      {==}
    case 1n++co 0n 0n:
      %sub_none(co) : {G.Taken{Some{1n}, [0n, _, 0n], 2n} == G.Taken{Some{1n}, [0n, co, 0n], 2n} : G.Taken}
      {==}
    case 1n++co 0n 1n++sa:
      %sub_none(co) : {G.Taken{Some{1n}, [1n+sa, _, 0n], 2n} == G.Taken{Some{1n}, [1n+sa, co, 0n], 2n} : G.Taken}
      {==}
    case 1n++co 1n++si 0n:
      %sub_none(co) : {G.Taken{Some{1n}, [0n, _, 1n+si], 2n} == G.Taken{Some{1n}, [0n, co, 1n+si], 2n} : G.Taken}
      {==}
    case 1n++co 1n++si 1n++sa:
      %sub_none(co) : {G.Taken{Some{1n}, [1n+sa, _, 1n+si], 2n} == G.Taken{Some{1n}, [1n+sa, co, 1n+si], 2n} : G.Taken}
      {==}

def same_take_silicon(silicon: Nat, sand: Nat, coal: Nat) -> {G.take_next(2n, [sand, coal, silicon]) == e_Taken(B.take_silicon(silicon, sand, coal)) : G.Taken}:
  match silicon sand coal:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n++co:
      %sub_none(co) : {G.Taken{Some{1n}, [0n, _, 0n], 2n} == G.Taken{Some{1n}, [0n, co, 0n], 2n} : G.Taken}
      {==}
    case 0n 1n++sa 0n:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 0n, 0n], 1n} == G.Taken{Some{0n}, [sa, 0n, 0n], 1n} : G.Taken}
      {==}
    case 0n 1n++sa 1n++co:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 1n+co, 0n], 1n} == G.Taken{Some{0n}, [sa, 1n+co, 0n], 1n} : G.Taken}
      {==}
    case 1n++si 0n 0n:
      %sub_none(si) : {G.Taken{Some{2n}, [0n, 0n, _], 0n} == G.Taken{Some{2n}, [0n, 0n, si], 0n} : G.Taken}
      {==}
    case 1n++si 0n 1n++co:
      %sub_none(si) : {G.Taken{Some{2n}, [0n, 1n+co, _], 0n} == G.Taken{Some{2n}, [0n, 1n+co, si], 0n} : G.Taken}
      {==}
    case 1n++si 1n++sa 0n:
      %sub_none(si) : {G.Taken{Some{2n}, [1n+sa, 0n, _], 0n} == G.Taken{Some{2n}, [1n+sa, 0n, si], 0n} : G.Taken}
      {==}
    case 1n++si 1n++sa 1n++co:
      %sub_none(si) : {G.Taken{Some{2n}, [1n+sa, 1n+co, _], 0n} == G.Taken{Some{2n}, [1n+sa, 1n+co, si], 0n} : G.Taken}
      {==}

def same_take3(+take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> {G.take_next(e_Item(take), Con{sand, Con{coal, Con{silicon, Nil{}}}}) == e_Taken(B.take3(take, sand, coal, silicon)) : G.Taken}:
  match take:
    case M.Coal{}:
      same_take_coal(coal, silicon, sand)
    case M.Sand{}:
      same_take_sand(sand, coal, silicon)
    case M.Silicon{}:
      same_take_silicon(silicon, sand, coal)

def same_room_take(+room: Bool, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> {G.room_take(room, e_Item(take), Con{sand, Con{coal, Con{silicon, Nil{}}}}) == e_Taken(B.room_take(room, take, sand, coal, silicon)) : G.Taken}:
  match room:
    case True{}:
      same_take3(take, sand, coal, silicon)
    case False{}:
      {==}

def same_pushed(+item: Maybe<&2, M.Item>, +buffer: +List<B.Parcel>) -> {G.pushed(eM_Item(item), eL_Parcel(buffer)) == eL_Parcel(B.pushed(item, buffer)) : +List<G.Parcel>}:
  match item:
    case None{}:
      {==}
    case Some{+y_1}:
      same_add(buffer, y_1, 0n)

def same_bridge_out(+beat: Bool, +q: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {G.bridge_out(beat, eL_Parcel(q), eL_Part(parts), t, me, to, dir, e_Work(w)) == e_Passed(B.bridge_out(beat, q, parts, t, me, to, dir, w)) : G.Passed}:
  match beat:
    case True{}:
      same_lane(q, 74n, parts, t, Some{to}, dir, B.linked(me), w)
    case False{}:
      {==}

def same_bridge_done(+ps: B.Passed, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat) -> {G.bridge_done(e_Passed(ps), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn) == e_Moved(B.bridge_done(ps, sand, coal, silicon, take, turn)) : G.Moved}:
  match ps:
    case B.Passed{+rest_1, +work_2}:
      {==}

def same_bridge(+tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {G.bridge(e_Taken(tk), eL_Parcel(buffer), turn, eL_Part(parts), t, me, to, dir, e_Work(w)) == e_Moved(B.bridge(tk, buffer, turn, parts, t, me, to, dir, w)) : G.Moved}:
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      %Equal.sym(+List<G.Parcel>, G.pushed(eM_Item(item_1), eL_Parcel(buffer)), eL_Parcel(B.pushed(item_1, buffer)), same_pushed(item_1, buffer)) : {G.bridge_done(G.bridge_out(B.beat_of(t), _, eL_Part(parts), t, me, to, dir, e_Work(w)), Con{sand_2, Con{coal_3, Con{silicon_4, Nil{}}}}, e_Item(take_5), turn) == e_Moved(B.bridge(B.Taken{item_1, sand_2, coal_3, silicon_4, take_5}, buffer, turn, parts, t, me, to, dir, w)) : G.Moved}
      %Equal.sym(G.Passed, G.bridge_out(B.beat_of(t), eL_Parcel(B.pushed(item_1, buffer)), eL_Part(parts), t, me, to, dir, e_Work(w)), e_Passed(B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w)), same_bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w)) : {G.bridge_done(_, Con{sand_2, Con{coal_3, Con{silicon_4, Nil{}}}}, e_Item(take_5), turn) == e_Moved(B.bridge(B.Taken{item_1, sand_2, coal_3, silicon_4, take_5}, buffer, turn, parts, t, me, to, dir, w)) : G.Moved}
      same_bridge_done(B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w), sand_2, coal_3, silicon_4, take_5, turn)

def same_phase_back(+got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work) -> {G.phase_back(eM_Work(got), e_Item(i), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn, count, e_Work(w)) == e_Moved(B.phase_back(got, i, sand, coal, silicon, take, turn, count, w)) : G.Moved}:
  match got:
    case None{}:
      %Equal.sym(G.Cell, G.Stock{G.more_at(Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(i)), e_Item(take), turn, Nil{}, count, True{}}, e_Cell(B.stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{})), same_stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{})) : {G.Moved{_, e_Work(w)} == e_Moved(B.phase_back(None{}, i, sand, coal, silicon, take, turn, count, w)) : G.Moved}
      {==}
    case Some{+y_1}:
      {==}

def same_phase_sent(+tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {G.phase_sent(e_Taken(tk), count, turn, eL_Part(parts), t, me, to, dir, e_Work(w)) == e_Moved(B.phase_sent(tk, count, turn, parts, t, me, to, dir, w)) : G.Moved}:
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      match item_1:
        case None{}:
          {==}
        case Some{+y_6}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(eL_Part(parts), t, Some{to}, dir, B.linked(me), e_Item(y_6), e_Work(w)), eM_Work(B.give(parts, t, Some{to}, dir, B.linked(me), y_6, w)), same_give(parts, t, Some{to}, dir, B.linked(me), y_6, w)) : {G.phase_back(_, e_Item(y_6), Con{sand_2, Con{coal_3, Con{silicon_4, Nil{}}}}, e_Item(take_5), turn, count, e_Work(w)) == e_Moved(B.phase_sent(B.Taken{Some{y_6}, sand_2, coal_3, silicon_4, take_5}, count, turn, parts, t, me, to, dir, w)) : G.Moved}
          same_phase_back(B.give(parts, t, Some{to}, dir, B.linked(me), y_6, w), y_6, sand_2, coal_3, silicon_4, take_5, turn, count, w)

def same_phase_go(+now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {G.phase_go(now, count, e_Item(take), Con{sand, Con{coal, Con{silicon, Nil{}}}}, turn, eL_Part(parts), t, me, to, dir, e_Work(w)) == e_Moved(B.phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w)) : G.Moved}:
  match now:
    case True{}:
      %Equal.sym(G.Taken, G.take_next(e_Item(take), Con{sand, Con{coal, Con{silicon, Nil{}}}}), e_Taken(B.take3(take, sand, coal, silicon)), same_take3(take, sand, coal, silicon)) : {G.phase_sent(_, Nat.sub(count, 2n), turn, eL_Part(parts), t, me, to, dir, e_Work(w)) == e_Moved(B.phase_go(True{}, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w)) : G.Moved}
      same_phase_sent(B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w)
    case False{}:
      {==}

def same_stock_less(+item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat) -> {G.stock_less(e_Item(item), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn, eL_Parcel(buffer), count) == e_Cell(B.stock_less(item, sand, coal, silicon, take, turn, buffer, count)) : G.Cell}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_out_go(+s: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +w: B.Work) -> {G.out_go(eM_Sent(s), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn, eL_Parcel(buffer), count, e_Work(w)) == e_Moved(B.out_go(s, sand, coal, silicon, take, turn, buffer, count, w)) : G.Moved}:
  match s:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          %Equal.sym(G.Cell, G.stock_less(e_Item(item_3), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn_2, eL_Parcel(buffer), count), e_Cell(B.stock_less(item_3, sand, coal, silicon, take, turn_2, buffer, count)), same_stock_less(item_3, sand, coal, silicon, take, turn_2, buffer, count)) : {G.Moved{_, e_Work(work_4)} == e_Moved(B.out_go(Some{B.Sent{turn_2, item_3, work_4}}, sand, coal, silicon, take, turn, buffer, count, w)) : G.Moved}
          {==}

def same_hand_out(+sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +open: B.Sides, +near: +List<B.Way>, +w: B.Work) -> {G.hand_out(Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn, eL_Parcel(buffer), count, eL_Part(parts), t, me, open, near, e_Work(w)) == e_Moved(B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : G.Moved}:
  %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {G.out_go(G.emit(G.scan(near, turn, eL_Part(parts), _, B.plain(me), G.Offer{G.item_if(B.has(sand), 0n, G.item_if(B.has(coal), 1n, G.item_if(B.has(silicon), 2n, Nil{}))), open, None{}}), eL_Part(parts), t, B.plain(me), e_Work(w)), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn, eL_Parcel(buffer), count, e_Work(w)) == e_Moved(B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : G.Moved}
  %Equal.sym(Maybe<&2, G.Found>, G.scan(near, turn, eL_Part(parts), eL_Cell(B.cells_of(w)), B.plain(me), G.Offer{G.item_if(B.has(sand), 0n, G.item_if(B.has(coal), 1n, G.item_if(B.has(silicon), 2n, Nil{}))), open, None{}}), eM_Found(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}})), same_scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}})) : {G.out_go(G.emit(_, eL_Part(parts), t, B.plain(me), e_Work(w)), Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn, eL_Parcel(buffer), count, e_Work(w)) == e_Moved(B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : G.Moved}
  %Equal.sym(Maybe<&2, G.Sent>, G.emit(eM_Found(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}})), eL_Part(parts), t, B.plain(me), e_Work(w)), eM_Sent(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w)), same_emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w)) : {G.out_go(_, Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn, eL_Parcel(buffer), count, e_Work(w)) == e_Moved(B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : G.Moved}
  same_out_go(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), sand, coal, silicon, take, turn, buffer, count, w)

def same_span(+to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {G.span(to, phase, powered, open, near, Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(take), turn, eL_Parcel(buffer), count, had, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w)) : G.Moved}:
  match to:
    case None{}:
      same_hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)
    case Some{+y_1}:
      match y_1:
        case B.Way{+to_2, +dir_3}:
          match phase:
            case True{}:
              same_phase_go(Nat.is_le(2n, Nat.add(count, M.ones((B.warm_of(t) && (powered && had))))), Nat.add(count, M.ones((B.warm_of(t) && (powered && had)))), take, sand, coal, silicon, turn, parts, t, me, to_2, dir_3, w)
            case False{}:
              %Equal.sym(Nat, G.qlen(eL_Parcel(buffer)), B.qlen(buffer), same_qlen(buffer)) : {G.bridge(G.room_take(Nat.is_lt(_, 14n), e_Item(take), Con{sand, Con{coal, Con{silicon, Nil{}}}}), G.older(eL_Parcel(buffer), 74n), turn, eL_Part(parts), t, me, to_2, dir_3, e_Work(w)) == e_Moved(B.span(Some{B.Way{to_2, dir_3}}, False{}, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w)) : G.Moved}
              %Equal.sym(G.Taken, G.room_take(Nat.is_lt(B.qlen(buffer), 14n), e_Item(take), Con{sand, Con{coal, Con{silicon, Nil{}}}}), e_Taken(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon)), same_room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon)) : {G.bridge(_, G.older(eL_Parcel(buffer), 74n), turn, eL_Part(parts), t, me, to_2, dir_3, e_Work(w)) == e_Moved(B.span(Some{B.Way{to_2, dir_3}}, False{}, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w)) : G.Moved}
              %Equal.sym(+List<G.Parcel>, G.older(eL_Parcel(buffer), 74n), eL_Parcel(B.older(buffer, 74n)), same_older(buffer, 74n)) : {G.bridge(e_Taken(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon)), _, turn, eL_Part(parts), t, me, to_2, dir_3, e_Work(w)) == e_Moved(B.span(Some{B.Way{to_2, dir_3}}, False{}, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w)) : G.Moved}
              same_bridge(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, to_2, dir_3, w)

def same_pick3(+item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> {G.nth0(Con{sand, Con{coal, Con{silicon, Nil{}}}}, e_Item(item)) == B.pick3(item, sand, coal, silicon) : Nat}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_gives(+c: Maybe<&2, B.Cell>, +item: M.Item) -> {G.gives(eM_Cell(c), e_Item(item)) == B.gives(c, item) : Bool}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Belt{+load_2, +low_3, +nap_4}:
          {==}
        case B.Smelt{+coal_5, +sand_6, +made_7, +progress_8, +turn_9}:
          %Equal.sym(Nat, G.nth0(Con{sand_6, Con{coal_5, Con{made_7, Nil{}}}}, e_Item(item)), B.pick3(item, sand_6, coal_5, made_7), same_pick3(item, sand_6, coal_5, made_7)) : {Bool.not(Nat.is_eq(_, 0n)) == B.gives(Some{B.Smelt{coal_5, sand_6, made_7, progress_8, turn_9}}, item) : Bool}
          {==}
        case B.Held{+item_10, +from_11, +gate_12, +age_13, +sand_14, +coal_15, +silicon_16}:
          {==}
        case B.Lanes{+seen_17, +e_18, +n_19, +w_20, +s_21}:
          {==}
        case B.Stock{+sand_22, +coal_23, +silicon_24, +take_25, +turn_26, +buffer_27, +count_28, +had_29}:
          {==}
        case B.Flips{+e_30, +n_31, +w_32, +s_33}:
          {==}
        case B.Lift{+timer_34, +last_35, +partners_36}:
          {==}
        case B.Tray{+last_37, +count_38, +full_39, +cool_40, +warm_41, +turn_42}:
          {==}
        case B.Still{}:
          {==}

def same_tray_count(+last: Maybe<&2, M.Item>, +count: Nat, +item: M.Item) -> {G.tray_count(eM_Item(last), count, e_Item(item)) == B.tray_count(last, count, item) : Nat}:
  %Equal.sym(Bool, G.is_item(eM_Item(last), e_Item(item)), B.is_item(last, item), same_is_item(last, item)) : {B.count_if(_, count) == B.tray_count(last, count, item) : Nat}
  {==}

def same_gives_at(+p: Maybe<&2, B.Part>, +c: Maybe<&2, B.Cell>, +item: M.Item) -> {G.gives_at(eM_Part(p), eM_Cell(c), e_Item(item)) == B.gives_at(p, c, item) : Bool}:
  match p:
    case None{}:
      same_gives(c, item)
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          same_gives(c, item)
        case B.Oven{+powered_7, +gain_8, +full_9, +near_10}:
          same_gives(c, item)
        case B.Hub{+near_11}:
          same_gives(c, item)
        case B.Cross{+near_12}:
          same_gives(c, item)
        case B.Span{+phase_13, +powered_14, +to_15, +open_16, +near_17}:
          same_gives(c, item)
        case B.Gate{+kind_18, +item_19, +near_20}:
          same_gives(c, item)
        case B.Lifter{+item_21, +unit_22, +full_23}:
          same_gives(c, item)
        case B.Stack{+dock_24, +front_25, +near_26}:
          match c:
            case None{}:
              {==}
            case Some{+y_27}:
              match y_27:
                case B.Belt{+load_28, +low_29, +nap_30}:
                  {==}
                case B.Smelt{+coal_31, +sand_32, +made_33, +progress_34, +turn_35}:
                  {==}
                case B.Held{+item_36, +from_37, +gate_38, +age_39, +sand_40, +coal_41, +silicon_42}:
                  {==}
                case B.Lanes{+seen_43, +e_44, +n_45, +w_46, +s_47}:
                  {==}
                case B.Stock{+sand_48, +coal_49, +silicon_50, +take_51, +turn_52, +buffer_53, +count_54, +had_55}:
                  {==}
                case B.Flips{+e_56, +n_57, +w_58, +s_59}:
                  {==}
                case B.Lift{+timer_60, +last_61, +partners_62}:
                  {==}
                case B.Tray{+last_63, +count_64, +full_65, +cool_66, +warm_67, +turn_68}:
                  %Equal.sym(Nat, G.tray_count(eM_Item(last_63), count_64, e_Item(item)), B.tray_count(last_63, count_64, item), same_tray_count(last_63, count_64, item)) : {(Bool.not(B.loads(dock_24)) && Bool.not(Nat.is_eq(_, 0n))) == B.gives_at(Some{B.Stack{dock_24, front_25, near_26}}, Some{B.Tray{last_63, count_64, full_65, cool_66, warm_67, turn_68}}, item) : Bool}
                  {==}
                case B.Still{}:
                  {==}
        case B.Sink{}:
          same_gives(c, item)
        case B.Fixed{}:
          same_gives(c, item)

def same_belt_count(+l: M.Load, +item: M.Item) -> {G.belt_count(e_Load(l), e_Item(item)) == B.belt_count(l, item) : Nat}:
  match l:
    case M.Empty{}:
      {==}
    case M.One{+a_1, +p_2}:
      %Equal.sym(Bool, Nat.is_eq(e_Item(a_1), e_Item(item)), M.same_item(a_1, item), same_same_item(a_1, item)) : {M.ones(_) == B.belt_count(M.One{a_1, p_2}, item) : Nat}
      {==}
    case M.Two{+a_3, +p_4, +b_5, +q_6}:
      %Equal.sym(Bool, Nat.is_eq(e_Item(a_3), e_Item(item)), M.same_item(a_3, item), same_same_item(a_3, item)) : {Nat.add(M.ones(_), M.ones(Nat.is_eq(e_Item(b_5), e_Item(item)))) == B.belt_count(M.Two{a_3, p_4, b_5, q_6}, item) : Nat}
      %Equal.sym(Bool, Nat.is_eq(e_Item(b_5), e_Item(item)), M.same_item(b_5, item), same_same_item(b_5, item)) : {Nat.add(M.ones(M.same_item(a_3, item)), M.ones(_)) == B.belt_count(M.Two{a_3, p_4, b_5, q_6}, item) : Nat}
      {==}
    case M.Three{+a_7, +p_8, +b_9, +q_10, +c_11, +r_12}:
      %Equal.sym(Bool, Nat.is_eq(e_Item(a_7), e_Item(item)), M.same_item(a_7, item), same_same_item(a_7, item)) : {Nat.add(M.ones(_), Nat.add(M.ones(Nat.is_eq(e_Item(b_9), e_Item(item))), M.ones(Nat.is_eq(e_Item(c_11), e_Item(item))))) == B.belt_count(M.Three{a_7, p_8, b_9, q_10, c_11, r_12}, item) : Nat}
      %Equal.sym(Bool, Nat.is_eq(e_Item(b_9), e_Item(item)), M.same_item(b_9, item), same_same_item(b_9, item)) : {Nat.add(M.ones(M.same_item(a_7, item)), Nat.add(M.ones(_), M.ones(Nat.is_eq(e_Item(c_11), e_Item(item))))) == B.belt_count(M.Three{a_7, p_8, b_9, q_10, c_11, r_12}, item) : Nat}
      %Equal.sym(Bool, Nat.is_eq(e_Item(c_11), e_Item(item)), M.same_item(c_11, item), same_same_item(c_11, item)) : {Nat.add(M.ones(M.same_item(a_7, item)), Nat.add(M.ones(M.same_item(b_9, item)), M.ones(_))) == B.belt_count(M.Three{a_7, p_8, b_9, q_10, c_11, r_12}, item) : Nat}
      {==}

def same_held_count(+held: Maybe<&2, M.Item>, +item: M.Item) -> {G.held_count(eM_Item(held), e_Item(item)) == B.held_count(held, item) : Nat}:
  match held:
    case None{}:
      {==}
    case Some{+y_1}:
      %Equal.sym(Bool, Nat.is_eq(e_Item(y_1), e_Item(item)), M.same_item(y_1, item), same_same_item(y_1, item)) : {M.ones(_) == B.held_count(Some{y_1}, item) : Nat}
      {==}

def same_load_of(+c: Maybe<&2, B.Cell>, +item: M.Item) -> {G.load_of(G.Grain{30n, 10n, 3n}, eM_Cell(c), e_Item(item)) == B.load_of(c, item) : Nat}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Belt{+load_2, +low_3, +nap_4}:
          %Equal.sym(Nat, G.belt_count(e_Load(load_2), e_Item(item)), B.belt_count(load_2, item), same_belt_count(load_2, item)) : {Nat.mul(10n, _) == B.load_of(Some{B.Belt{load_2, low_3, nap_4}}, item) : Nat}
          {==}
        case B.Smelt{+coal_5, +sand_6, +made_7, +progress_8, +turn_9}:
          %Equal.sym(Nat, G.nth0(Con{sand_6, Con{coal_5, Con{made_7, Nil{}}}}, e_Item(item)), B.pick3(item, sand_6, coal_5, made_7), same_pick3(item, sand_6, coal_5, made_7)) : {Nat.mul(3n, _) == B.load_of(Some{B.Smelt{coal_5, sand_6, made_7, progress_8, turn_9}}, item) : Nat}
          {==}
        case B.Held{+item_10, +from_11, +gate_12, +age_13, +sand_14, +coal_15, +silicon_16}:
          %Equal.sym(Nat, G.held_count(eM_Item(item_10), e_Item(item)), B.held_count(item_10, item), same_held_count(item_10, item)) : {Nat.mul(30n, _) == B.load_of(Some{B.Held{item_10, from_11, gate_12, age_13, sand_14, coal_15, silicon_16}}, item) : Nat}
          {==}
        case B.Lanes{+seen_17, +e_18, +n_19, +w_20, +s_21}:
          {==}
        case B.Stock{+sand_22, +coal_23, +silicon_24, +take_25, +turn_26, +buffer_27, +count_28, +had_29}:
          %Equal.sym(Nat, G.nth0(Con{sand_22, Con{coal_23, Con{silicon_24, Nil{}}}}, e_Item(item)), B.pick3(item, sand_22, coal_23, silicon_24), same_pick3(item, sand_22, coal_23, silicon_24)) : {Nat.mul(3n, _) == B.load_of(Some{B.Stock{sand_22, coal_23, silicon_24, take_25, turn_26, buffer_27, count_28, had_29}}, item) : Nat}
          {==}
        case B.Flips{+e_30, +n_31, +w_32, +s_33}:
          {==}
        case B.Lift{+timer_34, +last_35, +partners_36}:
          {==}
        case B.Tray{+last_37, +count_38, +full_39, +cool_40, +warm_41, +turn_42}:
          %Equal.sym(Nat, G.tray_count(eM_Item(last_37), count_38, e_Item(item)), B.tray_count(last_37, count_38, item), same_tray_count(last_37, count_38, item)) : {Nat.mul(3n, _) == B.load_of(Some{B.Tray{last_37, count_38, full_39, cool_40, warm_41, turn_42}}, item) : Nat}
          {==}
        case B.Still{}:
          {==}

def same_stats(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> {G.stats(ps, eL_Part(parts), eL_Cell(cells), me, e_Item(item), G.Grain{30n, 10n, 3n}) == B.stats(ps, parts, cells, me, item) : +List<B.Stat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Partner{+to_3, +dir_4, +used_5}:
          %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, eL_Cell(cells), to_3), eM_Cell(List.get(&2, B.Cell, cells, to_3)), get_Cell(cells, to_3)) : {Con{B.Stat{to_3, dir_4, used_5, G.load_of(G.Grain{30n, 10n, 3n}, _, e_Item(item)), G.gives_at(List.get(&2, G.Part, eL_Part(parts), to_3), _, e_Item(item)), G.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_3}, List.get(&2, G.Part, eL_Part(parts), to_3), _, dir_4, B.plain(me), e_Item(item))}, G.stats(r_2, eL_Part(parts), eL_Cell(cells), me, e_Item(item), G.Grain{30n, 10n, 3n})} == B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item) : +List<B.Stat>}
          %Equal.sym(Nat, G.load_of(G.Grain{30n, 10n, 3n}, eM_Cell(List.get(&2, B.Cell, cells, to_3)), e_Item(item)), B.load_of(List.get(&2, B.Cell, cells, to_3), item), same_load_of(List.get(&2, B.Cell, cells, to_3), item)) : {Con{B.Stat{to_3, dir_4, used_5, _, G.gives_at(List.get(&2, G.Part, eL_Part(parts), to_3), eM_Cell(List.get(&2, B.Cell, cells, to_3)), e_Item(item)), G.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_3}, List.get(&2, G.Part, eL_Part(parts), to_3), eM_Cell(List.get(&2, B.Cell, cells, to_3)), dir_4, B.plain(me), e_Item(item))}, G.stats(r_2, eL_Part(parts), eL_Cell(cells), me, e_Item(item), G.Grain{30n, 10n, 3n})} == B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item) : +List<B.Stat>}
          %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, eL_Part(parts), to_3), eM_Part(List.get(&2, B.Part, parts, to_3)), get_Part(parts, to_3)) : {Con{B.Stat{to_3, dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), G.gives_at(_, eM_Cell(List.get(&2, B.Cell, cells, to_3)), e_Item(item)), G.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_3}, _, eM_Cell(List.get(&2, B.Cell, cells, to_3)), dir_4, B.plain(me), e_Item(item))}, G.stats(r_2, eL_Part(parts), eL_Cell(cells), me, e_Item(item), G.Grain{30n, 10n, 3n})} == B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item) : +List<B.Stat>}
          %Equal.sym(Bool, G.gives_at(eM_Part(List.get(&2, B.Part, parts, to_3)), eM_Cell(List.get(&2, B.Cell, cells, to_3)), e_Item(item)), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), same_gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item)) : {Con{B.Stat{to_3, dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), _, G.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), eM_Cell(List.get(&2, B.Cell, cells, to_3)), dir_4, B.plain(me), e_Item(item))}, G.stats(r_2, eL_Part(parts), eL_Cell(cells), me, e_Item(item), G.Grain{30n, 10n, 3n})} == B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item) : +List<B.Stat>}
          %Equal.sym(Bool, G.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), eM_Cell(List.get(&2, B.Cell, cells, to_3)), dir_4, B.plain(me), e_Item(item)), B.accepts(3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item), same_accepts(3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item)) : {Con{B.Stat{to_3, dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), _}, G.stats(r_2, eL_Part(parts), eL_Cell(cells), me, e_Item(item), G.Grain{30n, 10n, 3n})} == B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item) : +List<B.Stat>}
          %Equal.sym(+List<B.Stat>, G.stats(r_2, eL_Part(parts), eL_Cell(cells), me, e_Item(item), G.Grain{30n, 10n, 3n}), B.stats(r_2, parts, cells, me, item), same_stats(r_2, parts, cells, me, item)) : {Con{B.Stat{to_3, dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), B.accepts(3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item)}, _} == B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item) : +List<B.Stat>}
          {==}

def e_Chosen(x: B.Chosen) -> G.Chosen:
  match x:
    case B.Chosen{item, stats}:
      G.Chosen{e_Item(item), stats}

def eM_Chosen(x: Maybe<&2, B.Chosen>) -> Maybe<&2, G.Chosen>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Chosen(y)}

def same_chosen(+yes: Bool, +item: M.Item, +ss: +List<B.Stat>) -> {G.chosen(yes, e_Item(item), ss) == eM_Chosen(B.chosen(yes, item, ss)) : Maybe<&2, G.Chosen>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def same_try(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> {G.try(ps, eL_Part(parts), eL_Cell(cells), me, e_Item(item), G.Grain{30n, 10n, 3n}) == eM_Chosen(B.try(ps, parts, cells, me, item)) : Maybe<&2, G.Chosen>}:
  %Equal.sym(+List<B.Stat>, G.stats(ps, eL_Part(parts), eL_Cell(cells), me, e_Item(item), G.Grain{30n, 10n, 3n}), B.stats(ps, parts, cells, me, item), same_stats(ps, parts, cells, me, item)) : {G.chosen(B.distinct(_, False{}, False{}), e_Item(item), _) == eM_Chosen(B.try(ps, parts, cells, me, item)) : Maybe<&2, G.Chosen>}
  same_chosen(B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{}), item, B.stats(ps, parts, cells, me, item))

def same_after_item(+i: M.Item) -> {G.wrapped(e_Item(i), 3n) == e_Item(B.after_item(i)) : Nat}:
  match i:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def chosen3(a: Maybe<&2, B.Chosen>, b: Maybe<&2, B.Chosen>, c: Maybe<&2, B.Chosen>) ->
    {G.or_try(eM_Chosen(a), u => G.or_try(eM_Chosen(b), v => G.or_try(eM_Chosen(c), w => None{}))) == eM_Chosen(B.or_try(a, u => B.or_try(b, v => c))) : Maybe<&2, G.Chosen>}:
  match a b c:
    case Some{x} b c:
      {==}
    case None{} Some{x} c:
      {==}
    case None{} None{} Some{x}:
      {==}
    case None{} None{} None{}:
      {==}

def try3(+x: M.Item, +y: M.Item, +z: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) ->
    {G.or_try(G.try(ps, eL_Part(parts), eL_Cell(cells), me, e_Item(x), G.Grain{30n, 10n, 3n}), u =>
      G.or_try(G.try(ps, eL_Part(parts), eL_Cell(cells), me, e_Item(y), G.Grain{30n, 10n, 3n}), v =>
        G.or_try(G.try(ps, eL_Part(parts), eL_Cell(cells), me, e_Item(z), G.Grain{30n, 10n, 3n}), w => None{}))) ==
      eM_Chosen(B.or_try(B.try(ps, parts, cells, me, x), u => B.or_try(B.try(ps, parts, cells, me, y), v => B.try(ps, parts, cells, me, z)))) : Maybe<&2, G.Chosen>}:
  +ts = {eL_Part(parts) : +List<G.Part>}
  +cs = {eL_Cell(cells) : +List<G.Cell>}
  +g = {G.Grain{30n, 10n, 3n} : G.Grain}
  +a = {B.try(ps, parts, cells, me, x) : Maybe<&2, B.Chosen>}
  +b = {B.try(ps, parts, cells, me, y) : Maybe<&2, B.Chosen>}
  +c = {B.try(ps, parts, cells, me, z) : Maybe<&2, B.Chosen>}
  +nb = {G.try(ps, ts, cs, me, e_Item(y), g) : Maybe<&2, G.Chosen>}
  +nc = {G.try(ps, ts, cs, me, e_Item(z), g) : Maybe<&2, G.Chosen>}
  +end = {eM_Chosen(B.or_try(a, u => B.or_try(b, v => c))) : Maybe<&2, G.Chosen>}
  %Equal.sym(Maybe<&2, G.Chosen>, G.try(ps, ts, cs, me, e_Item(x), g), eM_Chosen(a), same_try(ps, parts, cells, me, x)) :
    {G.or_try(_, u => G.or_try(nb, v => G.or_try(nc, w => None{}))) == end : Maybe<&2, G.Chosen>}
  %Equal.sym(Maybe<&2, G.Chosen>, nb, eM_Chosen(b), same_try(ps, parts, cells, me, y)) :
    {G.or_try(eM_Chosen(a), u => G.or_try(_, v => G.or_try(nc, w => None{}))) == end : Maybe<&2, G.Chosen>}
  %Equal.sym(Maybe<&2, G.Chosen>, nc, eM_Chosen(c), same_try(ps, parts, cells, me, z)) :
    {G.or_try(eM_Chosen(a), u => G.or_try(eM_Chosen(b), v => G.or_try(_, w => None{}))) == end : Maybe<&2, G.Chosen>}
  chosen3(a, b, c)

def same_choose(set: Maybe<&2, M.Item>, last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) ->
    {G.choose(eM_Item(set), e_Item(last), 3n, ps, eL_Part(parts), eL_Cell(cells), me, G.Grain{30n, 10n, 3n}) == eM_Chosen(B.choose(set, last, ps, parts, cells, me)) : Maybe<&2, G.Chosen>}:
  match set last:
    case Some{+i} last:
      same_try(ps, parts, cells, me, i)
    case None{} M.Sand{}:
      try3(M.Coal{}, M.Silicon{}, M.Sand{}, ps, parts, cells, me)
    case None{} M.Coal{}:
      try3(M.Silicon{}, M.Sand{}, M.Coal{}, ps, parts, cells, me)
    case None{} M.Silicon{}:
      try3(M.Sand{}, M.Coal{}, M.Silicon{}, ps, parts, cells, me)

def same_key(+load: Nat, +gives: Bool, +takes: Bool) -> {G.key(30n, load, gives, takes) == B.key(load, gives, takes) : Nat}:
  {==}

def same_before(+a: B.Stat, +b: B.Stat) -> {G.before(30n, a, b) == B.before(a, b) : Bool}:
  match a:
    case B.Stat{+to_1, +dir_2, +used_3, +load_4, +gives_5, +takes_6}:
      match b:
        case B.Stat{+to_7, +dir_8, +used_9, +load_10, +gives_11, +takes_12}:
          %Equal.sym(Nat, G.key(30n, load_4, gives_5, takes_6), B.key(load_4, gives_5, takes_6), same_key(load_4, gives_5, takes_6)) : {(Nat.is_lt(_, G.key(30n, load_10, gives_11, takes_12)) || (Nat.is_eq(_, G.key(30n, load_10, gives_11, takes_12)) && Nat.is_lt(used_9, used_3))) == B.before(B.Stat{to_1, dir_2, used_3, load_4, gives_5, takes_6}, B.Stat{to_7, dir_8, used_9, load_10, gives_11, takes_12}) : Bool}
          %Equal.sym(Nat, G.key(30n, load_10, gives_11, takes_12), B.key(load_10, gives_11, takes_12), same_key(load_10, gives_11, takes_12)) : {(Nat.is_lt(B.key(load_4, gives_5, takes_6), _) || (Nat.is_eq(B.key(load_4, gives_5, takes_6), _) && Nat.is_lt(used_9, used_3))) == B.before(B.Stat{to_1, dir_2, used_3, load_4, gives_5, takes_6}, B.Stat{to_7, dir_8, used_9, load_10, gives_11, takes_12}) : Bool}
          {==}

def ins_ext(yes: Bool, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, +a: +List<B.Stat>, +b: +List<B.Stat>, +h: {a == b : +List<B.Stat>}) ->
    {B.ins(yes, x, e, rest, u => a) == B.ins(yes, x, e, rest, u => b) : +List<B.Stat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      Equal.cong(+List<B.Stat>, +List<B.Stat>, z => e <> z, a, b, h)

def same_insert(+x: B.Stat, sorted: +List<B.Stat>) -> {G.insert(30n, x, sorted) == B.insert(x, sorted) : +List<B.Stat>}:
  match sorted:
    case Nil{}:
      {==}
    case Con{+e, +rest}:
      +a = {G.insert(30n, x, rest) : +List<B.Stat>}
      +b = {B.insert(x, rest) : +List<B.Stat>}
      %Equal.sym(Bool, G.before(30n, x, e), B.before(x, e), same_before(x, e)) :
        {B.ins(_, x, e, rest, u => a) == B.ins(B.before(x, e), x, e, rest, u => b) : +List<B.Stat>}
      ins_ext(B.before(x, e), x, e, rest, a, b, same_insert(x, rest))

def same_sort(+ss: +List<B.Stat>, +acc: +List<B.Stat>) -> {G.sort(30n, ss, acc) == B.sort(ss, acc) : +List<B.Stat>}:
  match ss:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(+List<B.Stat>, G.insert(30n, x_1, acc), B.insert(x_1, acc), same_insert(x_1, acc)) : {G.sort(30n, r_2, _) == B.sort(Con{x_1, r_2}, acc) : +List<B.Stat>}
      same_sort(r_2, B.insert(x_1, acc))

def same_less_one(+c: Maybe<&2, B.Cell>, +item: M.Item) -> {G.less_one(eM_Cell(c), e_Item(item)) == eM_Cell(B.less_one(c, item)) : Maybe<&2, G.Cell>}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Belt{+load_2, +low_3, +nap_4}:
          {==}
        case B.Smelt{+coal_5, +sand_6, +made_7, +progress_8, +turn_9}:
          match item:
            case M.Coal{}:
              {==}
            case M.Sand{}:
              {==}
            case M.Silicon{}:
              {==}
        case B.Held{+item_10, +from_11, +gate_12, +age_13, +sand_14, +coal_15, +silicon_16}:
          {==}
        case B.Lanes{+seen_17, +e_18, +n_19, +w_20, +s_21}:
          {==}
        case B.Stock{+sand_22, +coal_23, +silicon_24, +take_25, +turn_26, +buffer_27, +count_28, +had_29}:
          {==}
        case B.Flips{+e_30, +n_31, +w_32, +s_33}:
          {==}
        case B.Lift{+timer_34, +last_35, +partners_36}:
          {==}
        case B.Tray{+last_37, +count_38, +full_39, +cool_40, +warm_41, +turn_42}:
          {==}
        case B.Still{}:
          {==}

def same_lifted(+got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work) -> {G.lifted(eM_Work(got), from, to, e_Item(item), sorted, now, full, e_Work(w)) == e_Moved(B.lifted(got, from, to, item, sorted, now, full, w)) : G.Moved}:
  match got:
    case None{}:
      %Equal.sym(G.Work, G.lose(e_Work(w)), e_Work(B.lose(w)), same_lose(w)) : {G.Moved{G.Lift{M.lower(now, full), e_Item(item), B.ranks(B.kept(sorted, None{}, None{}))}, _} == e_Moved(B.lifted(None{}, from, to, item, sorted, now, full, w)) : G.Moved}
      {==}
    case Some{+y_1}:
      %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(y_1)), eL_Cell(B.cells_of(y_1)), same_cells_of(y_1)) : {G.Moved{G.Lift{(now - full : U32), e_Item(item), B.ranks(B.kept(sorted, Some{from}, Some{to}))}, G.stored(G.less_one(G.cell_at(_, Some{from}), e_Item(item)), False{}, Some{from}, e_Work(y_1))} == e_Moved(B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : G.Moved}
      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(B.cells_of(y_1)), Some{from}), eM_Cell(B.cell_at(B.cells_of(y_1), Some{from})), same_cell_at(B.cells_of(y_1), Some{from})) : {G.Moved{G.Lift{(now - full : U32), e_Item(item), B.ranks(B.kept(sorted, Some{from}, Some{to}))}, G.stored(G.less_one(_, e_Item(item)), False{}, Some{from}, e_Work(y_1))} == e_Moved(B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : G.Moved}
      %Equal.sym(Maybe<&2, G.Cell>, G.less_one(eM_Cell(B.cell_at(B.cells_of(y_1), Some{from})), e_Item(item)), eM_Cell(B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item)), same_less_one(B.cell_at(B.cells_of(y_1), Some{from}), item)) : {G.Moved{G.Lift{(now - full : U32), e_Item(item), B.ranks(B.kept(sorted, Some{from}, Some{to}))}, G.stored(_, False{}, Some{from}, e_Work(y_1))} == e_Moved(B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : G.Moved}
      %Equal.sym(G.Work, G.stored(eM_Cell(B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item)), False{}, Some{from}, e_Work(y_1)), e_Work(B.stored(B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item), False{}, Some{from}, y_1)), same_stored(B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item), False{}, Some{from}, y_1)) : {G.Moved{G.Lift{(now - full : U32), e_Item(item), B.ranks(B.kept(sorted, Some{from}, Some{to}))}, _} == e_Moved(B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : G.Moved}
      {==}

def same_moving(+yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {G.moving(yes, to, dir, from, e_Item(item), sorted, now, full, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w)) : G.Moved}:
  match yes:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(eL_Part(parts), t, Some{to}, dir, B.plain(me), e_Item(item), e_Work(w)), eM_Work(B.give(parts, t, Some{to}, dir, B.plain(me), item, w)), same_give(parts, t, Some{to}, dir, B.plain(me), item, w)) : {G.lifted(_, from, to, e_Item(item), sorted, now, full, e_Work(w)) == e_Moved(B.moving(True{}, to, dir, from, item, sorted, now, full, parts, t, me, w)) : G.Moved}
      same_lifted(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w)
    case False{}:
      {==}

def same_move(+to: Maybe<&2, B.Stat>, +from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {G.move(to, from, e_Item(item), sorted, now, full, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.move(to, from, item, sorted, now, full, parts, t, me, w)) : G.Moved}:
  match to:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Stat{+to_2, +dir_3, +used_4, +load_5, +gives_6, +takes_7}:
          match from:
            case None{}:
              {==}
            case Some{+y_8}:
              match y_8:
                case B.Stat{+to_9, +dir_10, +used_11, +load_12, +gives_13, +takes_14}:
                  same_moving((Bool.not(Nat.is_eq(load_12, load_5)) || Bool.not(takes_14)), to_2, dir_3, to_9, item, sorted, now, full, parts, t, me, w)

def same_sorted_move(+item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {G.sorted_move(e_Item(item), sorted, now, full, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.sorted_move(item, sorted, now, full, parts, t, me, w)) : G.Moved}:
  same_move(B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, parts, t, me, w)

def same_act(+c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {G.act(eM_Chosen(c), G.Grain{30n, 10n, 3n}, now, full, e_Item(last), ps, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.act(c, now, full, last, ps, parts, t, me, w)) : G.Moved}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Chosen{+item_2, +stats_3}:
          %Equal.sym(+List<B.Stat>, G.sort(30n, B.bump(stats_3), Nil{}), B.sort(B.bump(stats_3), Nil{}), same_sort(B.bump(stats_3), Nil{})) : {G.sorted_move(e_Item(item_2), _, now, full, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.act(Some{B.Chosen{item_2, stats_3}}, now, full, last, ps, parts, t, me, w)) : G.Moved}
          same_sorted_move(item_2, B.sort(B.bump(stats_3), Nil{}), now, full, parts, t, me, w)

def same_lifting(+few: Bool, +wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {G.lifting(few, wait, eM_Item(set), 3n, G.Grain{30n, 10n, 3n}, timer, now, full, e_Item(last), ps, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w)) : G.Moved}:
  match few:
    case True{}:
      {==}
    case False{}:
      match wait:
        case True{}:
          {==}
        case False{}:
          %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {G.act(G.choose(eM_Item(set), e_Item(last), 3n, ps, eL_Part(parts), _, me, G.Grain{30n, 10n, 3n}), G.Grain{30n, 10n, 3n}, now, full, e_Item(last), ps, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.lifting(False{}, False{}, set, timer, now, full, last, ps, parts, t, me, w)) : G.Moved}
          %Equal.sym(Maybe<&2, G.Chosen>, G.choose(eM_Item(set), e_Item(last), 3n, ps, eL_Part(parts), eL_Cell(B.cells_of(w)), me, G.Grain{30n, 10n, 3n}), eM_Chosen(B.choose(set, last, ps, parts, B.cells_of(w), me)), same_choose(set, last, ps, parts, B.cells_of(w), me)) : {G.act(_, G.Grain{30n, 10n, 3n}, now, full, e_Item(last), ps, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.lifting(False{}, False{}, set, timer, now, full, last, ps, parts, t, me, w)) : G.Moved}
          same_act(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w)

def same_lifter(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {G.lifter(eM_Item(set), 3n, G.Grain{30n, 10n, 3n}, unit, full, timer, e_Item(last), ps, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.lifter(set, unit, full, timer, last, ps, parts, t, me, w)) : G.Moved}:
  same_lifting(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((timer + unit : U32), full), set, timer, (timer + unit : U32), full, last, ps, parts, t, me, w)

def same_tray_offer(+last: Maybe<&2, M.Item>) -> {G.tray_offer(eM_Item(last)) == e_Offer(B.tray_offer(last)) : G.Offer}:
  match last:
    case None{}:
      {==}
    case Some{+y_1}:
      same_only(y_1, None{})

def tray_done_at(done: Bool, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +k: Nat, +v: B.Work,
  h: {G.pour_out(p, eM_Item(last), c, k, eL_Part(parts), t, i, near, e_Work(v)) == e_Moved(B.pour_out(p, last, c, k, parts, t, i, near, v)) : G.Moved}) ->
    {G.tray_done(done, k, e_Work(v), n => w => G.pour_out(p, eM_Item(last), c, n, eL_Part(parts), t, i, near, w)) ==
      e_Moved(B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w))) : G.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      h

def poured_at(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>,
  h: @+k:Nat -> @+v:B.Work -> {G.pour_out(p, eM_Item(last), Nat.sub(count, 1n), k, eL_Part(parts), t, i, near, e_Work(v)) == e_Moved(B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)) : G.Moved}) ->
    {G.poured(eM_Sent(out), eM_Item(last), count, turn, e_Work(w), n => x => G.pour_out(p, eM_Item(last), Nat.sub(count, 1n), n, eL_Part(parts), t, i, near, x)) ==
      e_Moved(B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x))) : G.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      tray_done_at(Nat.is_eq(count, 1n), p, last, Nat.sub(count, 1n), parts, t, i, near, k, v, h(k, v))

def same_pour_out(fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {G.pour_out(fuel, eM_Item(last), count, turn, eL_Part(parts), t, i, near, e_Work(w)) == e_Moved(B.pour_out(fuel, last, count, turn, parts, t, i, near, w)) : G.Moved}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      +old = {B.unload(parts, t, i, near, turn, B.tray_offer(last), w) : Maybe<&2, B.Sent>}
      +ts = {eL_Part(parts) : +List<G.Part>}
      +end = {e_Moved(B.poured(old, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x))) : G.Moved}
      %Equal.sym(G.Offer, G.tray_offer(eM_Item(last)), e_Offer(B.tray_offer(last)), same_tray_offer(last)) :
        {G.poured(G.unload(ts, t, i, near, turn, _, e_Work(w)), eM_Item(last), count, turn, e_Work(w), n => x => G.pour_out(p, eM_Item(last), Nat.sub(count, 1n), n, ts, t, i, near, x)) == end : G.Moved}
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(ts, t, i, near, turn, e_Offer(B.tray_offer(last)), e_Work(w)), eM_Sent(old), same_unload(parts, t, i, near, turn, B.tray_offer(last), w)) :
        {G.poured(_, eM_Item(last), count, turn, e_Work(w), n => x => G.pour_out(p, eM_Item(last), Nat.sub(count, 1n), n, ts, t, i, near, x)) == end : G.Moved}
      poured_at(old, p, last, count, turn, w, parts, t, i, near, +k => +v => same_pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))

def same_pass_to(+front: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work) -> {G.pass_to(front, eM_Part(part), eM_Cell(cell), eM_Item(last), count, warm, turn, e_Work(w)) == e_Moved(B.pass_to(front, part, cell, last, count, warm, turn, w)) : G.Moved}:
  match front:
    case None{}:
      {==}
    case Some{+y_1}:
      match part:
        case None{}:
          {==}
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              {==}
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              {==}
            case B.Hub{+near_12}:
              {==}
            case B.Cross{+near_13}:
              {==}
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              {==}
            case B.Gate{+kind_19, +item_20, +near_21}:
              {==}
            case B.Lifter{+item_22, +unit_23, +full_24}:
              {==}
            case B.Stack{+dock_25, +front_26, +near_27}:
              match cell:
                case None{}:
                  {==}
                case Some{+y_28}:
                  match y_28:
                    case B.Belt{+load_29, +low_30, +nap_31}:
                      {==}
                    case B.Smelt{+coal_32, +sand_33, +made_34, +progress_35, +turn_36}:
                      {==}
                    case B.Held{+item_37, +from_38, +gate_39, +age_40, +sand_41, +coal_42, +silicon_43}:
                      {==}
                    case B.Lanes{+seen_44, +e_45, +n_46, +w_47, +s_48}:
                      {==}
                    case B.Stock{+sand_49, +coal_50, +silicon_51, +take_52, +turn_53, +buffer_54, +count_55, +had_56}:
                      {==}
                    case B.Flips{+e_57, +n_58, +w_59, +s_60}:
                      {==}
                    case B.Lift{+timer_61, +last_62, +partners_63}:
                      {==}
                    case B.Tray{+last_64, +count_65, +full_66, +cool_67, +warm_68, +turn_69}:
                      match full_66:
                        case True{}:
                          {==}
                        case False{}:
                          %Equal.sym(G.Work, G.put(y_1, G.Tray{eM_Item(last), Nat.add(count_65, count), True{}, 16n, 0n, turn_69}, False{}, e_Work(w)), e_Work(B.put(y_1, B.Tray{last, Nat.add(count_65, count), True{}, 16n, 0n, turn_69}, False{}, w)), same_put(y_1, B.Tray{last, Nat.add(count_65, count), True{}, 16n, 0n, turn_69}, False{}, w)) : {G.Moved{G.Tray{eM_Item(last), 0n, False{}, 30n, 15n, turn}, _} == e_Moved(B.pass_to(Some{y_1}, Some{B.Stack{dock_25, front_26, near_27}}, Some{B.Tray{last_64, count_65, False{}, cool_67, warm_68, turn_69}}, last, count, warm, turn, w)) : G.Moved}
                          {==}
                    case B.Still{}:
                      {==}
            case B.Sink{}:
              {==}
            case B.Fixed{}:
              {==}

def same_pass_on(+go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work) -> {G.pass_on(go, front, eM_Item(last), count, warm, turn, eL_Part(parts), e_Work(w)) == e_Moved(B.pass_on(go, front, last, count, warm, turn, parts, w)) : G.Moved}:
  match go:
    case True{}:
      %Equal.sym(Maybe<&2, G.Part>, G.part_at(eL_Part(parts), front), eM_Part(B.part_at(parts, front)), same_part_at(parts, front)) : {G.pass_to(front, _, G.cell_at(G.cells_of(e_Work(w)), front), eM_Item(last), count, warm, turn, e_Work(w)) == e_Moved(B.pass_on(True{}, front, last, count, warm, turn, parts, w)) : G.Moved}
      %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {G.pass_to(front, eM_Part(B.part_at(parts, front)), G.cell_at(_, front), eM_Item(last), count, warm, turn, e_Work(w)) == e_Moved(B.pass_on(True{}, front, last, count, warm, turn, parts, w)) : G.Moved}
      %Equal.sym(Maybe<&2, G.Cell>, G.cell_at(eL_Cell(B.cells_of(w)), front), eM_Cell(B.cell_at(B.cells_of(w), front)), same_cell_at(B.cells_of(w), front)) : {G.pass_to(front, eM_Part(B.part_at(parts, front)), _, eM_Item(last), count, warm, turn, e_Work(w)) == e_Moved(B.pass_on(True{}, front, last, count, warm, turn, parts, w)) : G.Moved}
      same_pass_to(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w)
    case False{}:
      {==}

def same_hauling(+go: Bool, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {G.hauling(go, dock, front, near, eM_Item(last), count, full, cool, warm, turn, eL_Part(parts), t, i, e_Work(w)) == e_Moved(B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)) : G.Moved}:
  match go:
    case True{}:
      match dock:
        case B.Hauls{}:
          same_pass_on(True{}, front, last, count, warm, turn, parts, w)
        case B.Loads{}:
          same_pass_on(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w)
        case B.Unloads{}:
          same_pour_out(count, last, count, turn, parts, t, i, near, w)
    case False{}:
      {==}

def same_haul(+dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {G.haul(dock, front, near, eM_Item(last), count, full, cool, warm, turn, eL_Part(parts), t, i, e_Work(w)) == e_Moved(B.haul(dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)) : G.Moved}:
  same_hauling((full && Nat.is_eq(cool, 0n)), dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)

def same_update(+part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {G.update(eM_Part(part), e_Cell(c), eL_Part(parts), t, i, e_Work(w)) == e_Moved(B.update(part, c, parts, t, i, w)) : G.Moved}:
  match part:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          match c:
            case B.Belt{+load_7, +low_8, +nap_9}:
              %Equal.sym(+List<G.Cell>, G.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {G.roll(e_Load(load_7), nap_9, speed_2, G.limit(aligned_6, front_5, _), eL_Part(parts), t, B.Lane{i, front_5, rot_4}, e_Work(w)) == e_Moved(B.update(Some{B.Track{speed_2, armored_3, rot_4, front_5, aligned_6}}, B.Belt{load_7, low_8, nap_9}, parts, t, i, w)) : G.Moved}
              %Equal.sym(U32, G.limit(aligned_6, front_5, eL_Cell(B.cells_of(w))), B.limit(aligned_6, front_5, B.cells_of(w)), same_limit(aligned_6, front_5, B.cells_of(w))) : {G.roll(e_Load(load_7), nap_9, speed_2, _, eL_Part(parts), t, B.Lane{i, front_5, rot_4}, e_Work(w)) == e_Moved(B.update(Some{B.Track{speed_2, armored_3, rot_4, front_5, aligned_6}}, B.Belt{load_7, low_8, nap_9}, parts, t, i, w)) : G.Moved}
              same_roll(load_7, nap_9, speed_2, B.limit(aligned_6, front_5, B.cells_of(w)), parts, t, B.Lane{i, front_5, rot_4}, w)
            case B.Smelt{+coal_10, +sand_11, +made_12, +progress_13, +turn_14}:
              {==}
            case B.Held{+item_15, +from_16, +gate_17, +age_18, +sand_19, +coal_20, +silicon_21}:
              {==}
            case B.Lanes{+seen_22, +e_23, +n_24, +w_25, +s_26}:
              {==}
            case B.Stock{+sand_27, +coal_28, +silicon_29, +take_30, +turn_31, +buffer_32, +count_33, +had_34}:
              {==}
            case B.Flips{+e_35, +n_36, +w_37, +s_38}:
              {==}
            case B.Lift{+timer_39, +last_40, +partners_41}:
              {==}
            case B.Tray{+last_42, +count_43, +full_44, +cool_45, +warm_46, +turn_47}:
              {==}
            case B.Still{}:
              {==}
        case B.Oven{+powered_48, +gain_49, +full_50, +near_51}:
          match c:
            case B.Belt{+load_52, +low_53, +nap_54}:
              {==}
            case B.Smelt{+coal_55, +sand_56, +made_57, +progress_58, +turn_59}:
              %Equal.sym(G.Moved, G.cook(((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))) && G.affords(Con{sand_56, Con{coal_55, Con{made_57, Nil{}}}}, Con{2n, Con{1n, Con{0n, Nil{}}}})), Rs.silicon_smelter(), Con{sand_56, Con{coal_55, Con{made_57, Nil{}}}}, progress_58, turn_59, gain_49, full_50, eL_Part(parts), t, i, near_51, e_Work(w)), e_Moved(B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w)), same_cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w)) : {G.dump(B.fire_of(t), eL_Part(parts), t, i, near_51, _) == e_Moved(B.update(Some{B.Oven{powered_48, gain_49, full_50, near_51}}, B.Smelt{coal_55, sand_56, made_57, progress_58, turn_59}, parts, t, i, w)) : G.Moved}
              same_dump(B.fire_of(t), parts, t, i, near_51, B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w))
            case B.Held{+item_60, +from_61, +gate_62, +age_63, +sand_64, +coal_65, +silicon_66}:
              {==}
            case B.Lanes{+seen_67, +e_68, +n_69, +w_70, +s_71}:
              {==}
            case B.Stock{+sand_72, +coal_73, +silicon_74, +take_75, +turn_76, +buffer_77, +count_78, +had_79}:
              {==}
            case B.Flips{+e_80, +n_81, +w_82, +s_83}:
              {==}
            case B.Lift{+timer_84, +last_85, +partners_86}:
              {==}
            case B.Tray{+last_87, +count_88, +full_89, +cool_90, +warm_91, +turn_92}:
              {==}
            case B.Still{}:
              {==}
        case B.Hub{+near_93}:
          match c:
            case B.Belt{+load_94, +low_95, +nap_96}:
              {==}
            case B.Smelt{+coal_97, +sand_98, +made_99, +progress_100, +turn_101}:
              {==}
            case B.Held{+item_102, +from_103, +gate_104, +age_105, +sand_106, +coal_107, +silicon_108}:
              same_hub(item_102, from_103, gate_104, age_105, sand_106, coal_107, silicon_108, parts, t, i, near_93, w)
            case B.Lanes{+seen_109, +e_110, +n_111, +w_112, +s_113}:
              {==}
            case B.Stock{+sand_114, +coal_115, +silicon_116, +take_117, +turn_118, +buffer_119, +count_120, +had_121}:
              {==}
            case B.Flips{+e_122, +n_123, +w_124, +s_125}:
              {==}
            case B.Lift{+timer_126, +last_127, +partners_128}:
              {==}
            case B.Tray{+last_129, +count_130, +full_131, +cool_132, +warm_133, +turn_134}:
              {==}
            case B.Still{}:
              {==}
        case B.Cross{+near_135}:
          match c:
            case B.Belt{+load_136, +low_137, +nap_138}:
              {==}
            case B.Smelt{+coal_139, +sand_140, +made_141, +progress_142, +turn_143}:
              {==}
            case B.Held{+item_144, +from_145, +gate_146, +age_147, +sand_148, +coal_149, +silicon_150}:
              {==}
            case B.Lanes{+seen_151, +e_152, +n_153, +w_154, +s_155}:
              same_cross(e_152, n_153, w_154, s_155, parts, t, i, near_135, w)
            case B.Stock{+sand_156, +coal_157, +silicon_158, +take_159, +turn_160, +buffer_161, +count_162, +had_163}:
              {==}
            case B.Flips{+e_164, +n_165, +w_166, +s_167}:
              {==}
            case B.Lift{+timer_168, +last_169, +partners_170}:
              {==}
            case B.Tray{+last_171, +count_172, +full_173, +cool_174, +warm_175, +turn_176}:
              {==}
            case B.Still{}:
              {==}
        case B.Span{+phase_177, +powered_178, +to_179, +open_180, +near_181}:
          match c:
            case B.Belt{+load_182, +low_183, +nap_184}:
              {==}
            case B.Smelt{+coal_185, +sand_186, +made_187, +progress_188, +turn_189}:
              {==}
            case B.Held{+item_190, +from_191, +gate_192, +age_193, +sand_194, +coal_195, +silicon_196}:
              {==}
            case B.Lanes{+seen_197, +e_198, +n_199, +w_200, +s_201}:
              {==}
            case B.Stock{+sand_202, +coal_203, +silicon_204, +take_205, +turn_206, +buffer_207, +count_208, +had_209}:
              same_span(to_179, phase_177, powered_178, open_180, near_181, sand_202, coal_203, silicon_204, take_205, turn_206, buffer_207, count_208, had_209, parts, t, i, w)
            case B.Flips{+e_210, +n_211, +w_212, +s_213}:
              {==}
            case B.Lift{+timer_214, +last_215, +partners_216}:
              {==}
            case B.Tray{+last_217, +count_218, +full_219, +cool_220, +warm_221, +turn_222}:
              {==}
            case B.Still{}:
              {==}
        case B.Gate{+kind_223, +item_224, +near_225}:
          {==}
        case B.Lifter{+item_226, +unit_227, +full_228}:
          match c:
            case B.Belt{+load_229, +low_230, +nap_231}:
              {==}
            case B.Smelt{+coal_232, +sand_233, +made_234, +progress_235, +turn_236}:
              {==}
            case B.Held{+item_237, +from_238, +gate_239, +age_240, +sand_241, +coal_242, +silicon_243}:
              {==}
            case B.Lanes{+seen_244, +e_245, +n_246, +w_247, +s_248}:
              {==}
            case B.Stock{+sand_249, +coal_250, +silicon_251, +take_252, +turn_253, +buffer_254, +count_255, +had_256}:
              {==}
            case B.Flips{+e_257, +n_258, +w_259, +s_260}:
              {==}
            case B.Lift{+timer_261, +last_262, +partners_263}:
              same_lifter(item_226, unit_227, full_228, timer_261, last_262, partners_263, parts, t, i, w)
            case B.Tray{+last_264, +count_265, +full_266, +cool_267, +warm_268, +turn_269}:
              {==}
            case B.Still{}:
              {==}
        case B.Stack{+dock_270, +front_271, +near_272}:
          match c:
            case B.Belt{+load_273, +low_274, +nap_275}:
              {==}
            case B.Smelt{+coal_276, +sand_277, +made_278, +progress_279, +turn_280}:
              {==}
            case B.Held{+item_281, +from_282, +gate_283, +age_284, +sand_285, +coal_286, +silicon_287}:
              {==}
            case B.Lanes{+seen_288, +e_289, +n_290, +w_291, +s_292}:
              {==}
            case B.Stock{+sand_293, +coal_294, +silicon_295, +take_296, +turn_297, +buffer_298, +count_299, +had_300}:
              {==}
            case B.Flips{+e_301, +n_302, +w_303, +s_304}:
              {==}
            case B.Lift{+timer_305, +last_306, +partners_307}:
              {==}
            case B.Tray{+last_308, +count_309, +full_310, +cool_311, +warm_312, +turn_313}:
              same_haul(dock_270, front_271, near_272, last_308, count_309, full_310, Nat.sub(cool_311, 1n), Nat.sub(warm_312, 1n), turn_313, parts, t, i, w)
            case B.Still{}:
              {==}
        case B.Sink{}:
          {==}
        case B.Fixed{}:
          {==}

def same_cell_asleep(+c: B.Cell) -> {G.cell_asleep(e_Cell(c)) == B.cell_asleep(c) : Bool}:
  match c:
    case B.Belt{+load_1, +low_2, +nap_3}:
      {==}
    case B.Smelt{+coal_4, +sand_5, +made_6, +progress_7, +turn_8}:
      {==}
    case B.Held{+item_9, +from_10, +gate_11, +age_12, +sand_13, +coal_14, +silicon_15}:
      {==}
    case B.Lanes{+seen_16, +e_17, +n_18, +w_19, +s_20}:
      {==}
    case B.Stock{+sand_21, +coal_22, +silicon_23, +take_24, +turn_25, +buffer_26, +count_27, +had_28}:
      {==}
    case B.Flips{+e_29, +n_30, +w_31, +s_32}:
      {==}
    case B.Lift{+timer_33, +last_34, +partners_35}:
      {==}
    case B.Tray{+last_36, +count_37, +full_38, +cool_39, +warm_40, +turn_41}:
      {==}
    case B.Still{}:
      {==}

def same_requeue(+gone: Bool, +c: B.Cell, +i: Nat, +w: B.Work) -> {G.requeue(gone, e_Cell(c), i, e_Work(w)) == e_Work(B.requeue(gone, c, i, w)) : G.Work}:
  match gone:
    case True{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          %Equal.sym(+List<G.Cell>, List.set(&2, G.Cell, eL_Cell(cells_1), i, e_Cell(c)), eL_Cell(List.set(&2, B.Cell, cells_1, i, c)), set_Cell(cells_1, i, c)) : {G.Work{_, done_2, M.swap(todo_3), sold_4, wrong_5, lost_6} == e_Work(B.requeue(True{}, c, i, B.Work{cells_1, done_2, todo_3, sold_4, wrong_5, lost_6})) : G.Work}
          {==}
    case False{}:
      match w:
        case B.Work{+cells_7, +done_8, +todo_9, +sold_10, +wrong_11, +lost_12}:
          %Equal.sym(+List<G.Cell>, List.set(&2, G.Cell, eL_Cell(cells_7), i, e_Cell(c)), eL_Cell(List.set(&2, B.Cell, cells_7, i, c)), set_Cell(cells_7, i, c)) : {G.Work{_, Con{i, done_8}, todo_9, sold_10, wrong_11, lost_12} == e_Work(B.requeue(False{}, c, i, B.Work{cells_7, done_8, todo_9, sold_10, wrong_11, lost_12})) : G.Work}
          {==}

def same_settle(+i: Nat, +r: B.Moved) -> {G.settle(i, e_Moved(r)) == e_Work(B.settle(i, r)) : G.Work}:
  match r:
    case B.Moved{+cell_1, +work_2}:
      %Equal.sym(Bool, G.cell_asleep(e_Cell(cell_1)), B.cell_asleep(cell_1), same_cell_asleep(cell_1)) : {G.requeue(_, e_Cell(cell_1), i, e_Work(work_2)) == e_Work(B.settle(i, B.Moved{cell_1, work_2})) : G.Work}
      same_requeue(B.cell_asleep(cell_1), cell_1, i, work_2)

def same_visit(+cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {G.visit(eM_Cell(cell), eM_Part(part), eL_Part(parts), t, i, e_Work(w)) == e_Work(B.visit(cell, part, parts, t, i, w)) : G.Work}:
  match cell:
    case None{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          {==}
    case Some{+y_7}:
      %Equal.sym(G.Moved, G.update(eM_Part(part), e_Cell(y_7), eL_Part(parts), t, i, e_Work(w)), e_Moved(B.update(part, y_7, parts, t, i, w)), same_update(part, y_7, parts, t, i, w)) : {G.settle(i, _) == e_Work(B.visit(Some{y_7}, part, parts, t, i, w)) : G.Work}
      same_settle(i, B.update(part, y_7, parts, t, i, w))

def same_run(+fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work) -> {G.run(fuel, eL_Part(parts), t, e_Work(w)) == e_Work(B.run(fuel, parts, t, w)) : G.Work}:
  match fuel:
    case 0n:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          match todo_3:
            case Nil{}:
              {==}
            case Con{+x_7, +r_8}:
              {==}
    case 1n++n_9:
      match w:
        case B.Work{+cells_10, +done_11, +todo_12, +sold_13, +wrong_14, +lost_15}:
          match todo_12:
            case Nil{}:
              {==}
            case Con{+x_16, +r_17}:
              %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, eL_Cell(cells_10), x_16), eM_Cell(List.get(&2, B.Cell, cells_10, x_16)), get_Cell(cells_10, x_16)) : {G.run(n_9, eL_Part(parts), t, G.visit(_, List.get(&2, G.Part, eL_Part(parts), x_16), eL_Part(parts), t, x_16, G.Work{eL_Cell(cells_10), done_11, r_17, sold_13, wrong_14, lost_15})) == e_Work(B.run(1n+n_9, parts, t, B.Work{cells_10, done_11, Con{x_16, r_17}, sold_13, wrong_14, lost_15})) : G.Work}
              %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, eL_Part(parts), x_16), eM_Part(List.get(&2, B.Part, parts, x_16)), get_Part(parts, x_16)) : {G.run(n_9, eL_Part(parts), t, G.visit(eM_Cell(List.get(&2, B.Cell, cells_10, x_16)), _, eL_Part(parts), t, x_16, G.Work{eL_Cell(cells_10), done_11, r_17, sold_13, wrong_14, lost_15})) == e_Work(B.run(1n+n_9, parts, t, B.Work{cells_10, done_11, Con{x_16, r_17}, sold_13, wrong_14, lost_15})) : G.Work}
              %Equal.sym(G.Work, G.visit(eM_Cell(List.get(&2, B.Cell, cells_10, x_16)), eM_Part(List.get(&2, B.Part, parts, x_16)), eL_Part(parts), t, x_16, G.Work{eL_Cell(cells_10), done_11, r_17, sold_13, wrong_14, lost_15}), e_Work(B.visit(List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15})), same_visit(List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15})) : {G.run(n_9, eL_Part(parts), t, _) == e_Work(B.run(1n+n_9, parts, t, B.Work{cells_10, done_11, Con{x_16, r_17}, sold_13, wrong_14, lost_15})) : G.Work}
              same_run(n_9, parts, t, B.visit(List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15}))

def e_Fill(x: B.Fill) -> G.Fill:
  match x:
    case B.Fill{level, count, work}:
      G.Fill{level, count, e_Work(work)}

def same_fed(+took: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work) -> {G.fed(eM_Work(took), level, unit, count, e_Work(w)) == e_Fill(B.fed(took, level, unit, count, w)) : G.Fill}:
  match took:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_fill.go(+n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +f: B.Fill) -> {G.fill.go(n, eL_Part(parts), t, entry, dir, back, unit, e_Item(item), e_Fill(f)) == e_Fill(B.fill.go(n, parts, t, entry, dir, back, unit, item, f)) : G.Fill}:
  match n:
    case 0n:
      {==}
    case 1n++n_1:
      match f:
        case B.Fill{+level_2, +count_3, +work_4}:
          %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(unit, level_2), eL_Part(parts), t, entry, dir, B.supply(back), e_Item(item), e_Work(work_4)), eM_Work(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4)), same_ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4)) : {G.fill.go(n_1, eL_Part(parts), t, entry, dir, back, unit, e_Item(item), G.fed(_, level_2, unit, count_3, e_Work(work_4))) == e_Fill(B.fill.go(1n+n_1, parts, t, entry, dir, back, unit, item, B.Fill{level_2, count_3, work_4})) : G.Fill}
          %Equal.sym(G.Fill, G.fed(eM_Work(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4)), level_2, unit, count_3, e_Work(work_4)), e_Fill(B.fed(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4)), same_fed(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4)) : {G.fill.go(n_1, eL_Part(parts), t, entry, dir, back, unit, e_Item(item), _) == e_Fill(B.fill.go(1n+n_1, parts, t, entry, dir, back, unit, item, B.Fill{level_2, count_3, work_4})) : G.Fill}
          same_fill.go(n_1, parts, t, entry, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4))

def same_capped(+unit: Nat, +f: B.Fill) -> {G.capped(unit, e_Fill(f)) == e_Fill(B.capped(unit, f)) : G.Fill}:
  match f:
    case B.Fill{+level_1, +count_2, +work_3}:
      {==}

def e_Feed(x: B.Feed) -> G.Feed:
  match x:
    case B.Feed{entry, dir, back, item, rate}:
      G.Feed{entry, dir, back, e_Item(item), rate}

def same_fill(+f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work) -> {G.fill(e_Feed(f), eL_Part(parts), t, level, e_Work(w)) == e_Fill(B.fill(f, parts, t, level, w)) : G.Fill}:
  match f:
    case B.Feed{+entry_1, +dir_2, +back_3, +item_4, +rate_5}:
      %Equal.sym(G.Fill, G.fill.go(6n, eL_Part(parts), t, entry_1, dir_2, back_3, Rate.den(rate_5), e_Item(item_4), G.Fill{Nat.add(Rate.num(rate_5), level), 0n, e_Work(w)}), e_Fill(B.fill.go(6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w})), same_fill.go(6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w})) : {G.capped(Rate.den(rate_5), _) == e_Fill(B.fill(B.Feed{entry_1, dir_2, back_3, item_4, rate_5}, parts, t, level, w)) : G.Fill}
      same_capped(Rate.den(rate_5), B.fill.go(6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w}))

def e_Pour(x: B.Pour) -> G.Pour:
  match x:
    case B.Pour{levels, coal, sand, work}:
      G.Pour{levels, e_Work(work)}

def same_absorb(+f: B.Fill, +acc: B.Pour, +item: M.Item) -> {G.absorb(e_Fill(f), e_Pour(acc)) == e_Pour(B.absorb(f, acc, item)) : G.Pour}:
  match f:
    case B.Fill{+level_1, +count_2, +work_3}:
      match acc:
        case B.Pour{+levels_4, +coal_5, +sand_6, +work_7}:
          match item:
            case M.Coal{}:
              {==}
            case M.Sand{}:
              {==}
            case M.Silicon{}:
              {==}

def same_work_of(+p: B.Pour) -> {G.work_of(e_Pour(p)) == e_Work(B.work_of(p)) : G.Work}:
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      {==}

def eL_Feed(xs: +List<B.Feed>) -> +List<G.Feed>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Feed(x) <> eL_Feed(r)

def same_pour(+feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour) -> {G.pour(eL_Feed(feeds), eL_Part(parts), t, levels, e_Pour(acc)) == e_Pour(B.pour(feeds, parts, t, levels, acc)) : G.Pour}:
  match feeds:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(G.Work, G.work_of(e_Pour(acc)), e_Work(B.work_of(acc)), same_work_of(acc)) : {G.pour(eL_Feed(r_2), eL_Part(parts), t, P.tail0(levels), G.absorb(G.fill(e_Feed(x_1), eL_Part(parts), t, P.head0(levels), _), e_Pour(acc))) == e_Pour(B.pour(Con{x_1, r_2}, parts, t, levels, acc)) : G.Pour}
      %Equal.sym(G.Fill, G.fill(e_Feed(x_1), eL_Part(parts), t, P.head0(levels), e_Work(B.work_of(acc))), e_Fill(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc))), same_fill(x_1, parts, t, P.head0(levels), B.work_of(acc))) : {G.pour(eL_Feed(r_2), eL_Part(parts), t, P.tail0(levels), G.absorb(_, e_Pour(acc))) == e_Pour(B.pour(Con{x_1, r_2}, parts, t, levels, acc)) : G.Pour}
      %Equal.sym(G.Pour, G.absorb(e_Fill(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc))), e_Pour(acc)), e_Pour(B.absorb(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1))), same_absorb(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1))) : {G.pour(eL_Feed(r_2), eL_Part(parts), t, P.tail0(levels), _) == e_Pour(B.pour(Con{x_1, r_2}, parts, t, levels, acc)) : G.Pour}
      same_pour(r_2, parts, t, P.tail0(levels), B.absorb(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1)))

def e_State(x: B.State) -> G.State:
  match x:
    case B.State{cells, order, levels, clock, warm, fault}:
      G.State{eL_Cell(cells), order, levels, clock, warm, fault}

def e_After(x: B.After) -> G.After:
  match x:
    case B.After{state, report}:
      G.After{e_State(state), M.silicon_in(report)}

def same_finish(+fault: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +sold: Nat, +coal_in: Nat, +sand_in: Nat) -> {G.finish(fault, eL_Cell(cells), order, levels, clock, sold) == e_After(B.finish(fault, cells, order, levels, clock, sold, coal_in, sand_in)) : G.After}:
  {==}

def same_close(+p: B.Pour, +clock: Nat, +fault: Bool) -> {G.close(e_Pour(p), clock, fault) == e_After(B.close(p, clock, fault)) : G.After}:
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      match work_4:
        case B.Work{+cells_5, +done_6, +todo_7, +sold_8, +wrong_9, +lost_10}:
          same_finish((fault || (lost_10 || wrong_9)), cells_5, List.reverse.go(&2, Nat, done_6, todo_7), levels_1, clock, sold_8, coal_2, sand_3)

def len_Part(xs: +List<B.Part>) -> {List.length(&2, G.Part, eL_Part(xs)) == List.length(&2, B.Part, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %len_Part(r) : {1n+List.length(&2, G.Part, eL_Part(r)) == 1n+_ : Nat}
      {==}

def same_ran(+parts: +List<B.Part>, +t: B.Tick, +p: B.Pour) -> {G.ran(eL_Part(parts), t, e_Pour(p)) == e_Pour(B.ran(parts, t, p)) : G.Pour}:
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      %Equal.sym(Nat, List.length(&2, G.Part, eL_Part(parts)), List.length(&2, B.Part, parts), len_Part(parts)) : {G.Pour{levels_1, G.run(Nat.mul(4n, _), eL_Part(parts), t, e_Work(work_4))} == e_Pour(B.ran(parts, t, B.Pour{levels_1, coal_2, sand_3, work_4})) : G.Pour}
      %Equal.sym(G.Work, G.run(Nat.mul(4n, List.length(&2, B.Part, parts)), eL_Part(parts), t, e_Work(work_4)), e_Work(B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, work_4)), same_run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, work_4)) : {G.Pour{levels_1, _} == e_Pour(B.ran(parts, t, B.Pour{levels_1, coal_2, sand_3, work_4})) : G.Pour}
      {==}

def e_Plant(x: B.Plant) -> G.Plant:
  match x:
    case B.Plant{parts, feeds}:
      G.Plant{eL_Part(parts), eL_Feed(feeds), 0n}

def same_tick(+m: B.Plant, +s: B.State) -> {G.tick(e_Plant(m), e_State(s)) == e_After(B.tick(m, s)) : G.After}:
  match m:
    case B.Plant{+parts_1, +feeds_2}:
      match s:
        case B.State{+cells_3, +order_4, +levels_5, +clock_6, +warm_7, +fault_8}:
          %Equal.sym(G.Pour, G.pour(eL_Feed(feeds_2), eL_Part(parts_1), B.tick_of(B.later(clock_6), warm_7), levels_5, G.Pour{Nil{}, G.Work{eL_Cell(cells_3), Nil{}, order_4, 0n, False{}, False{}}}), e_Pour(B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}})), same_pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}})) : {G.close(G.ran(eL_Part(parts_1), B.tick_of(B.later(clock_6), warm_7), _), B.later(clock_6), fault_8) == e_After(B.tick(B.Plant{parts_1, feeds_2}, B.State{cells_3, order_4, levels_5, clock_6, warm_7, fault_8})) : G.After}
          %Equal.sym(G.Pour, G.ran(eL_Part(parts_1), B.tick_of(B.later(clock_6), warm_7), e_Pour(B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}))), e_Pour(B.ran(parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}))), same_ran(parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}))) : {G.close(_, B.later(clock_6), fault_8) == e_After(B.tick(B.Plant{parts_1, feeds_2}, B.State{cells_3, order_4, levels_5, clock_6, warm_7, fault_8})) : G.After}
          same_close(B.ran(parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}})), B.later(clock_6), fault_8)

def same_is_belt(+b: B.Block) -> {G.is_belt(e_Block(b)) == B.is_belt(b) : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_is_node(+b: B.Block) -> {G.is_node(e_Block(b)) == B.is_node(b) : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_uses_power(+b: B.Block) -> {G.uses_power(e_Block(b)) == B.uses_power(b) : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_updates(+b: B.Block) -> {G.updates(e_Block(b)) == B.updates(b) : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def e_Tile(x: B.Tile) -> G.Tile:
  match x:
    case B.Tile{block, x, y, rot, item, to, links}:
      G.Tile{e_Block(block), x, y, rot, eM_Item(item), to, links}

def eL_Tile(xs: +List<B.Tile>) -> +List<G.Tile>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Tile(x) <> eL_Tile(r)

def same_shift(+ts: +List<B.Tile>) -> {G.shift(eL_Tile(ts)) == eL_Tile(B.shift(ts)) : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Tile{+block_3, +x_4, +y_5, +rot_6, +item_7, +to_8, +links_9}:
          %Equal.sym(+List<G.Tile>, G.shift(eL_Tile(r_2)), eL_Tile(B.shift(r_2)), same_shift(r_2)) : {Con{G.Tile{e_Block(block_3), 4n+x_4, 4n+y_5, rot_6, eM_Item(item_7), B.shift_to(to_8), B.shift_links(links_9)}, _} == eL_Tile(B.shift(Con{B.Tile{block_3, x_4, y_5, rot_6, item_7, to_8, links_9}, r_2})) : +List<G.Tile>}
          {==}

def same_covers(+t: B.Tile, +x: Nat, +y: Nat) -> {G.covers(e_Tile(t), x, y) == B.covers(t, x, y) : Bool}:
  match t:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      %Equal.sym(Nat, G.size(e_Block(block_1)), B.size(block_1), same_size(block_1)) : {(M.inside(x, x_2, _) && M.inside(y, y_3, _)) == B.covers(B.Tile{block_1, x_2, y_3, rot_4, item_5, to_6, links_7}, x, y) : Bool}
      {==}

def e_Spot(x: B.Spot) -> G.Spot:
  match x:
    case B.Spot{index, tile}:
      G.Spot{index, e_Tile(tile)}

def eM_Spot(x: Maybe<&2, B.Spot>) -> Maybe<&2, G.Spot>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Spot(y)}

def hit_at(yes: Bool, +k: Nat, +t: B.Tile, +a: Maybe<&2, B.Spot>, +c: Maybe<&2, G.Spot>, +e: {c == eM_Spot(a) : Maybe<&2, G.Spot>}) ->
    {G.hit(yes, k, e_Tile(t), u => c) == eM_Spot(B.hit(yes, k, t, u => a)) : Maybe<&2, G.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def same_find(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) -> {G.find(eL_Tile(ts), k, x, y) == eM_Spot(B.find(ts, k, x, y)) : Maybe<&2, G.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +c = {G.find(eL_Tile(rest), 1n+k, x, y) : Maybe<&2, G.Spot>}
      +a = {B.find(rest, 1n+k, x, y) : Maybe<&2, B.Spot>}
      %Equal.sym(Bool, G.covers(e_Tile(t), x, y), B.covers(t, x, y), same_covers(t, x, y)) :
        {G.hit(_, k, e_Tile(t), u => c) == eM_Spot(B.hit(B.covers(t, x, y), k, t, u => a)) : Maybe<&2, G.Spot>}
      hit_at(B.covers(t, x, y), k, t, a, c, same_find(rest, 1n+k, x, y))

def same_outside(+b: B.Block, +at: Game.Link, +rot: Game.Rot, +to: Maybe<&2, Game.Link>) -> {G.outside(e_Block(b), at, rot, to) == e_Tile(B.outside(b, at, rot, to)) : G.Tile}:
  match at:
    case Game.Link{+x_1, +y_2}:
      {==}

def e_Entry(x: B.Entry) -> G.Entry:
  match x:
    case B.Direct{}:
      G.Direct{}
    case B.Pushed{b}:
      G.Pushed{e_Block(b)}
    case B.Beamed{b}:
      G.Beamed{e_Block(b)}

def same_belt_entry(+aligned: Bool, +b: B.Block) -> {G.belt_entry(aligned, e_Block(b)) == e_Entry(B.belt_entry(aligned, b)) : G.Entry}:
  match aligned:
    case True{}:
      {==}
    case False{}:
      {==}

def same_bridge_entry(+beam: Bool, +b: B.Block) -> {G.bridge_entry(beam, e_Block(b)) == e_Entry(B.bridge_entry(beam, b)) : G.Entry}:
  match beam:
    case True{}:
      {==}
    case False{}:
      {==}

def same_entry_of(+b: B.Block, +aligned: Bool, +bare: Bool, +fast: Bool) -> {G.entry_of(e_Block(b), aligned, bare, fast) == e_Entry(B.entry_of(b, aligned, bare, fast)) : G.Entry}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      same_belt_entry(aligned, B.Conveyor{})
    case B.Titanium{}:
      same_belt_entry(aligned, B.Titanium{})
    case B.Armored{}:
      same_belt_entry(aligned, B.Armored{})
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      same_bridge_entry(bare, B.Bridge{})
    case B.Phase{}:
      same_bridge_entry((bare || fast), B.Phase{})
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_entry_kind(+s: Maybe<&2, B.Spot>, +from: Game.Rot, +rate: Rate.Rate) -> {G.entry_kind(eM_Spot(s), from, rate) == e_Entry(B.entry_kind(s, from, rate)) : G.Entry}:
  match s:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Spot{+index_2, +tile_3}:
          match tile_3:
            case B.Tile{+block_4, +x_5, +y_6, +rot_7, +item_8, +to_9, +links_10}:
              same_entry_of(block_4, P.same_rot(rot_7, B.back(from)), B.no_link(to_9), B.fast(rate))

def same_spot_index(+s: Maybe<&2, B.Spot>) -> {G.spot_index(eM_Spot(s)) == B.spot_index(s) : Maybe<&2, Nat>}:
  match s:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Spot{+index_2, +tile_3}:
          {==}

def same_is_phase(+b: B.Block) -> {G.is_phase(e_Block(b)) == B.is_phase(b) : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def eM_Tile(x: Maybe<&2, B.Tile>) -> Maybe<&2, G.Tile>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Tile(y)}

def e_Lead(x: B.Lead) -> G.Lead:
  match x:
    case B.Lead{item, entry, at, dir, rate}:
      G.Lead{e_Item(item), entry, at, dir, rate}

def e_Led(x: B.Led) -> G.Led:
  match x:
    case B.Led{extra, lead, own}:
      G.Led{eM_Tile(extra), e_Lead(lead), own}

def same_led(+e: B.Entry, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate) -> {G.led(e_Entry(e), eM_Spot(s), k, x, y, from, e_Item(item), rate) == e_Led(B.led(e, s, k, x, y, from, item, rate)) : G.Led}:
  match e:
    case B.Direct{}:
      %Equal.sym(Maybe<&2, Nat>, G.spot_index(eM_Spot(s)), B.spot_index(s), same_spot_index(s)) : {G.Led{None{}, G.Lead{e_Item(item), _, B.ahead(x, y, from, 1n), B.back(from), rate}, False{}} == e_Led(B.led(B.Direct{}, s, k, x, y, from, item, rate)) : G.Led}
      {==}
    case B.Pushed{+b_1}:
      %Equal.sym(G.Tile, G.outside(e_Block(b_1), B.ahead(x, y, from, 1n), B.back(from), None{}), e_Tile(B.outside(b_1, B.ahead(x, y, from, 1n), B.back(from), None{})), same_outside(b_1, B.ahead(x, y, from, 1n), B.back(from), None{})) : {G.Led{Some{_}, G.Lead{e_Item(item), Some{k}, B.ahead(x, y, from, 2n), B.back(from), rate}, False{}} == e_Led(B.led(B.Pushed{b_1}, s, k, x, y, from, item, rate)) : G.Led}
      {==}
    case B.Beamed{+b_2}:
      %Equal.sym(G.Tile, G.outside(e_Block(b_2), B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}}), e_Tile(B.outside(b_2, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}})), same_outside(b_2, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}})) : {G.Led{Some{_}, G.Lead{e_Item(item), Some{k}, B.ahead(x, y, from, 3n), B.back(from), rate}, G.is_phase(e_Block(b_2))} == e_Led(B.led(B.Beamed{b_2}, s, k, x, y, from, item, rate)) : G.Led}
      %Equal.sym(Bool, G.is_phase(e_Block(b_2)), B.is_phase(b_2), same_is_phase(b_2)) : {G.Led{Some{e_Tile(B.outside(b_2, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}}))}, G.Lead{e_Item(item), Some{k}, B.ahead(x, y, from, 3n), B.back(from), rate}, _} == e_Led(B.led(B.Beamed{b_2}, s, k, x, y, from, item, rate)) : G.Led}
      {==}

def same_next(+l: B.Led, +k: Nat) -> {G.next(e_Led(l), k) == B.next(l, k) : Nat}:
  match l:
    case B.Led{+extra_1, +lead_2, +own_3}:
      match extra_1:
        case None{}:
          {==}
        case Some{+y_4}:
          {==}

def same_cons_tile(+t: Maybe<&2, B.Tile>, +ts: +List<B.Tile>) -> {G.cons_tile(eM_Tile(t), eL_Tile(ts)) == eL_Tile(B.cons_tile(t, ts)) : +List<G.Tile>}:
  match t:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def eL_Lead(xs: +List<B.Lead>) -> +List<G.Lead>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Lead(x) <> eL_Lead(r)

def e_Leads(x: B.Leads) -> G.Leads:
  match x:
    case B.Leads{extra, leads, grid}:
      G.Leads{eL_Tile(extra), eL_Lead(leads), grid}

def same_join(+l: B.Led, +k: Nat, +rest: B.Leads) -> {G.join(e_Led(l), k, e_Leads(rest)) == e_Leads(B.join(l, k, rest)) : G.Leads}:
  match l:
    case B.Led{+extra_1, +lead_2, +own_3}:
      match rest:
        case B.Leads{+extra_4, +leads_5, +grid_6}:
          %Equal.sym(+List<G.Tile>, G.cons_tile(eM_Tile(extra_1), eL_Tile(extra_4)), eL_Tile(B.cons_tile(extra_1, extra_4)), same_cons_tile(extra_1, extra_4)) : {G.Leads{_, Con{e_Lead(lead_2), eL_Lead(leads_5)}, B.cons_if(own_3, k, grid_6)} == e_Leads(B.join(B.Led{extra_1, lead_2, own_3}, k, B.Leads{extra_4, leads_5, grid_6})) : G.Leads}
          {==}

def e_Inlet(x: P.Inlet) -> G.Inlet:
  match x:
    case P.Inlet{x, y, from, item, rate}:
      G.Inlet{x, y, from, e_Item(item), rate}

def eL_Inlet(xs: +List<P.Inlet>) -> +List<G.Inlet>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Inlet(x) <> eL_Inlet(r)

def same_leads(+ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +k: Nat) -> {G.leads(eL_Inlet(ins), eL_Tile(tiles), k) == e_Leads(B.leads(ins, tiles, k)) : G.Leads}:
  match ins:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case P.Inlet{+x_3, +y_4, +from_5, +item_6, +rate_7}:
          %Equal.sym(Maybe<&2, G.Spot>, G.find(eL_Tile(tiles), 0n, 4n+x_3, 4n+y_4), eM_Spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4)), same_find(tiles, 0n, 4n+x_3, 4n+y_4)) : {G.join(G.led(G.entry_kind(_, from_5, rate_7), _, k, 4n+x_3, 4n+y_4, from_5, e_Item(item_6), rate_7), k, G.leads(eL_Inlet(r_2), eL_Tile(tiles), G.next(G.led(G.entry_kind(_, from_5, rate_7), _, k, 4n+x_3, 4n+y_4, from_5, e_Item(item_6), rate_7), k))) == e_Leads(B.leads(Con{P.Inlet{x_3, y_4, from_5, item_6, rate_7}, r_2}, tiles, k)) : G.Leads}
          %Equal.sym(G.Entry, G.entry_kind(eM_Spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4)), from_5, rate_7), e_Entry(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7)), same_entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7)) : {G.join(G.led(_, eM_Spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4)), k, 4n+x_3, 4n+y_4, from_5, e_Item(item_6), rate_7), k, G.leads(eL_Inlet(r_2), eL_Tile(tiles), G.next(G.led(_, eM_Spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4)), k, 4n+x_3, 4n+y_4, from_5, e_Item(item_6), rate_7), k))) == e_Leads(B.leads(Con{P.Inlet{x_3, y_4, from_5, item_6, rate_7}, r_2}, tiles, k)) : G.Leads}
          %Equal.sym(G.Led, G.led(e_Entry(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7)), eM_Spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4)), k, 4n+x_3, 4n+y_4, from_5, e_Item(item_6), rate_7), e_Led(B.led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7)), same_led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7)) : {G.join(_, k, G.leads(eL_Inlet(r_2), eL_Tile(tiles), G.next(_, k))) == e_Leads(B.leads(Con{P.Inlet{x_3, y_4, from_5, item_6, rate_7}, r_2}, tiles, k)) : G.Leads}
          %Equal.sym(Nat, G.next(e_Led(B.led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7)), k), B.next(B.led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7), k), same_next(B.led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7), k)) : {G.join(e_Led(B.led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7)), k, G.leads(eL_Inlet(r_2), eL_Tile(tiles), _)) == e_Leads(B.leads(Con{P.Inlet{x_3, y_4, from_5, item_6, rate_7}, r_2}, tiles, k)) : G.Leads}
          %Equal.sym(G.Leads, G.leads(eL_Inlet(r_2), eL_Tile(tiles), B.next(B.led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7), k)), e_Leads(B.leads(r_2, tiles, B.next(B.led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7), k))), same_leads(r_2, tiles, B.next(B.led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7), k))) : {G.join(e_Led(B.led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7)), k, _) == e_Leads(B.leads(Con{P.Inlet{x_3, y_4, from_5, item_6, rate_7}, r_2}, tiles, k)) : G.Leads}
          same_join(B.led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7), k, B.leads(r_2, tiles, B.next(B.led(B.entry_kind(B.find(tiles, 0n, 4n+x_3, 4n+y_4), from_5, rate_7), B.find(tiles, 0n, 4n+x_3, 4n+y_4), k, 4n+x_3, 4n+y_4, from_5, item_6, rate_7), k)))

def same_extra_of(+l: B.Leads) -> {G.extra_of(e_Leads(l)) == eL_Tile(B.extra_of(l)) : +List<G.Tile>}:
  match l:
    case B.Leads{+extra_1, +leads_2, +grid_3}:
      {==}

def same_leads_of(+l: B.Leads) -> {G.leads_of(e_Leads(l)) == eL_Lead(B.leads_of(l)) : +List<G.Lead>}:
  match l:
    case B.Leads{+extra_1, +leads_2, +grid_3}:
      {==}

def same_grid_of(+l: B.Leads) -> {G.grid_of(e_Leads(l)) == B.grid_of(l) : +List<Nat>}:
  match l:
    case B.Leads{+extra_1, +leads_2, +grid_3}:
      {==}

def same_faces_out(+s: Maybe<&2, B.Spot>, +dir: Game.Rot) -> {G.faces_out(eM_Spot(s), dir) == B.faces_out(s, dir) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Spot{+index_2, +tile_3}:
          match tile_3:
            case B.Tile{+block_4, +x_5, +y_6, +rot_7, +item_8, +to_9, +links_10}:
              %Equal.sym(Bool, G.is_belt(e_Block(block_4)), B.is_belt(block_4), same_is_belt(block_4)) : {(_ && P.same_rot(rot_7, dir)) == B.faces_out(Some{B.Spot{index_2, B.Tile{block_4, x_5, y_6, rot_7, item_8, to_9, links_10}}}, dir) : Bool}
              {==}

def e_Drains(x: B.Drains) -> G.Drains:
  match x:
    case B.Drains{extra, voids}:
      G.Drains{eL_Tile(extra), eL_Tile(voids)}

def same_drain(+direct: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, +rest: B.Drains) -> {G.drain(direct, x, y, dir, e_Drains(rest)) == e_Drains(B.drain(direct, x, y, dir, rest)) : G.Drains}:
  match direct:
    case True{}:
      match rest:
        case B.Drains{+extra_1, +voids_2}:
          %Equal.sym(G.Tile, G.outside(G.Void{}, B.ahead(x, y, dir, 1n), dir, None{}), e_Tile(B.outside(B.Void{}, B.ahead(x, y, dir, 1n), dir, None{})), same_outside(B.Void{}, B.ahead(x, y, dir, 1n), dir, None{})) : {G.Drains{eL_Tile(extra_1), Con{_, eL_Tile(voids_2)}} == e_Drains(B.drain(True{}, x, y, dir, B.Drains{extra_1, voids_2})) : G.Drains}
          {==}
    case False{}:
      match rest:
        case B.Drains{+extra_3, +voids_4}:
          %Equal.sym(G.Tile, G.outside(G.Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{}), e_Tile(B.outside(B.Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{})), same_outside(B.Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{})) : {G.Drains{Con{_, eL_Tile(extra_3)}, Con{G.outside(G.Void{}, B.ahead(x, y, dir, 2n), dir, None{}), eL_Tile(voids_4)}} == e_Drains(B.drain(False{}, x, y, dir, B.Drains{extra_3, voids_4})) : G.Drains}
          %Equal.sym(G.Tile, G.outside(G.Void{}, B.ahead(x, y, dir, 2n), dir, None{}), e_Tile(B.outside(B.Void{}, B.ahead(x, y, dir, 2n), dir, None{})), same_outside(B.Void{}, B.ahead(x, y, dir, 2n), dir, None{})) : {G.Drains{Con{e_Tile(B.outside(B.Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{})), eL_Tile(extra_3)}, Con{_, eL_Tile(voids_4)}} == e_Drains(B.drain(False{}, x, y, dir, B.Drains{extra_3, voids_4})) : G.Drains}
          {==}

def same_drains(+outs: +List<P.Outlet>, +tiles: +List<B.Tile>) -> {G.drains(outs, eL_Tile(tiles)) == e_Drains(B.drains(outs, tiles)) : G.Drains}:
  match outs:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case P.Outlet{+x_3, +y_4, +dir_5}:
          %Equal.sym(Maybe<&2, G.Spot>, G.find(eL_Tile(tiles), 0n, 4n+x_3, 4n+y_4), eM_Spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4)), same_find(tiles, 0n, 4n+x_3, 4n+y_4)) : {G.drain(G.faces_out(_, dir_5), 4n+x_3, 4n+y_4, dir_5, G.drains(r_2, eL_Tile(tiles))) == e_Drains(B.drains(Con{P.Outlet{x_3, y_4, dir_5}, r_2}, tiles)) : G.Drains}
          %Equal.sym(Bool, G.faces_out(eM_Spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4)), dir_5), B.faces_out(B.find(tiles, 0n, 4n+x_3, 4n+y_4), dir_5), same_faces_out(B.find(tiles, 0n, 4n+x_3, 4n+y_4), dir_5)) : {G.drain(_, 4n+x_3, 4n+y_4, dir_5, G.drains(r_2, eL_Tile(tiles))) == e_Drains(B.drains(Con{P.Outlet{x_3, y_4, dir_5}, r_2}, tiles)) : G.Drains}
          %Equal.sym(G.Drains, G.drains(r_2, eL_Tile(tiles)), e_Drains(B.drains(r_2, tiles)), same_drains(r_2, tiles)) : {G.drain(B.faces_out(B.find(tiles, 0n, 4n+x_3, 4n+y_4), dir_5), 4n+x_3, 4n+y_4, dir_5, _) == e_Drains(B.drains(Con{P.Outlet{x_3, y_4, dir_5}, r_2}, tiles)) : G.Drains}
          same_drain(B.faces_out(B.find(tiles, 0n, 4n+x_3, 4n+y_4), dir_5), 4n+x_3, 4n+y_4, dir_5, B.drains(r_2, tiles))

def same_drain_extra(+d: B.Drains) -> {G.drain_extra(e_Drains(d)) == eL_Tile(B.drain_extra(d)) : +List<G.Tile>}:
  match d:
    case B.Drains{+extra_1, +voids_2}:
      {==}

def same_voids_of(+d: B.Drains) -> {G.voids_of(e_Drains(d)) == eL_Tile(B.voids_of(d)) : +List<G.Tile>}:
  match d:
    case B.Drains{+extra_1, +voids_2}:
      {==}

def same_keep(+yes: Bool, +l: B.Lead, +rest: +List<B.Lead>) -> {G.keep(yes, e_Lead(l), eL_Lead(rest)) == eL_Lead(B.keep(yes, l, rest)) : +List<G.Lead>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def same_lead_item(+l: B.Lead) -> {G.lead_item(e_Lead(l)) == e_Item(B.lead_item(l)) : Nat}:
  match l:
    case B.Lead{+item_1, +entry_2, +at_3, +dir_4, +rate_5}:
      {==}

def same_group(+ls: +List<B.Lead>, +item: M.Item, +want: Bool) -> {G.group(eL_Lead(ls), e_Item(item), want) == eL_Lead(B.group(ls, item, want)) : +List<G.Lead>}:
  match ls:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Nat, G.lead_item(e_Lead(x_1)), e_Item(B.lead_item(x_1)), same_lead_item(x_1)) : {G.keep(Bool.not(Bool.xor(Nat.is_eq(_, e_Item(item)), want)), e_Lead(x_1), G.group(eL_Lead(r_2), e_Item(item), want)) == eL_Lead(B.group(Con{x_1, r_2}, item, want)) : +List<G.Lead>}
      %Equal.sym(Bool, Nat.is_eq(e_Item(B.lead_item(x_1)), e_Item(item)), M.same_item(B.lead_item(x_1), item), same_same_item(B.lead_item(x_1), item)) : {G.keep(Bool.not(Bool.xor(_, want)), e_Lead(x_1), G.group(eL_Lead(r_2), e_Item(item), want)) == eL_Lead(B.group(Con{x_1, r_2}, item, want)) : +List<G.Lead>}
      %Equal.sym(+List<G.Lead>, G.group(eL_Lead(r_2), e_Item(item), want), eL_Lead(B.group(r_2, item, want)), same_group(r_2, item, want)) : {G.keep(Bool.not(Bool.xor(M.same_item(B.lead_item(x_1), item), want)), e_Lead(x_1), _) == eL_Lead(B.group(Con{x_1, r_2}, item, want)) : +List<G.Lead>}
      same_keep(Bool.not(Bool.xor(M.same_item(B.lead_item(x_1), item), want)), x_1, B.group(r_2, item, want))

def same_first_item(+ls: +List<B.Lead>) -> {G.first_item(eL_Lead(ls)) == e_Item(B.first_item(ls)) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      same_lead_item(x_1)

def app_Lead(xs: +List<B.Lead>, +ys: +List<B.Lead>) -> {List.append(&2, G.Lead, eL_Lead(xs), eL_Lead(ys)) == eL_Lead(List.append(&2, B.Lead, xs, ys)) : +List<G.Lead>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %app_Lead(r, ys) : {Con{e_Lead(x), List.append(&2, G.Lead, eL_Lead(r), eL_Lead(ys))} == Con{e_Lead(x), _} : +List<G.Lead>}
      {==}

def same_grouped(+ls: +List<B.Lead>) -> {G.grouped(eL_Lead(ls)) == eL_Lead(B.grouped(ls)) : +List<G.Lead>}:
  %Equal.sym(Nat, G.first_item(eL_Lead(ls)), e_Item(B.first_item(ls)), same_first_item(ls)) : {List.append(&2, G.Lead, G.group(eL_Lead(ls), _, True{}), G.group(eL_Lead(ls), _, False{})) == eL_Lead(B.grouped(ls)) : +List<G.Lead>}
  %Equal.sym(+List<G.Lead>, G.group(eL_Lead(ls), e_Item(B.first_item(ls)), True{}), eL_Lead(B.group(ls, B.first_item(ls), True{})), same_group(ls, B.first_item(ls), True{})) : {List.append(&2, G.Lead, _, G.group(eL_Lead(ls), e_Item(B.first_item(ls)), False{})) == eL_Lead(B.grouped(ls)) : +List<G.Lead>}
  %Equal.sym(+List<G.Lead>, G.group(eL_Lead(ls), e_Item(B.first_item(ls)), False{}), eL_Lead(B.group(ls, B.first_item(ls), False{})), same_group(ls, B.first_item(ls), False{})) : {List.append(&2, G.Lead, eL_Lead(B.group(ls, B.first_item(ls), True{})), _) == eL_Lead(B.grouped(ls)) : +List<G.Lead>}
  app_Lead(B.group(ls, B.first_item(ls), True{}), B.group(ls, B.first_item(ls), False{}))

def same_backs(+ls: +List<B.Lead>) -> {G.backs(eL_Lead(ls)) == eL_Tile(B.backs(ls)) : +List<G.Tile>}:
  match ls:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Lead{+item_3, +entry_4, +at_5, +dir_6, +rate_7}:
          %Equal.sym(G.Tile, G.outside(G.Conveyor{}, at_5, dir_6, None{}), e_Tile(B.outside(B.Conveyor{}, at_5, dir_6, None{})), same_outside(B.Conveyor{}, at_5, dir_6, None{})) : {Con{_, G.backs(eL_Lead(r_2))} == eL_Tile(B.backs(Con{B.Lead{item_3, entry_4, at_5, dir_6, rate_7}, r_2})) : +List<G.Tile>}
          %Equal.sym(+List<G.Tile>, G.backs(eL_Lead(r_2)), eL_Tile(B.backs(r_2)), same_backs(r_2)) : {Con{e_Tile(B.outside(B.Conveyor{}, at_5, dir_6, None{})), _} == eL_Tile(B.backs(Con{B.Lead{item_3, entry_4, at_5, dir_6, rate_7}, r_2})) : +List<G.Tile>}
          {==}

def same_feeds_of(+ls: +List<B.Lead>, +k: Nat) -> {G.feeds_of(eL_Lead(ls), k) == eL_Feed(B.feeds_of(ls, k)) : +List<G.Feed>}:
  match ls:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Lead{+item_3, +entry_4, +at_5, +dir_6, +rate_7}:
          %Equal.sym(+List<G.Feed>, G.feeds_of(eL_Lead(r_2), 1n+k), eL_Feed(B.feeds_of(r_2, 1n+k)), same_feeds_of(r_2, 1n+k)) : {Con{G.Feed{entry_4, dir_6, k, e_Item(item_3), Rate.per_tick(rate_7)}, _} == eL_Feed(B.feeds_of(Con{B.Lead{item_3, entry_4, at_5, dir_6, rate_7}, r_2}, k)) : +List<G.Feed>}
          {==}

def same_is_node_spot(+s: Maybe<&2, B.Spot>) -> {G.is_node_spot(eM_Spot(s)) == B.is_node_spot(s) : Maybe<&2, Nat>}:
  match s:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Spot{+index_2, +tile_3}:
          match tile_3:
            case B.Tile{+block_4, +x_5, +y_6, +rot_7, +item_8, +to_9, +links_10}:
              match block_4:
                case B.Smelter{}:
                  {==}
                case B.Node{}:
                  {==}
                case B.Conveyor{}:
                  {==}
                case B.Titanium{}:
                  {==}
                case B.Armored{}:
                  {==}
                case B.Plastanium{}:
                  {==}
                case B.Junction{}:
                  {==}
                case B.Bridge{}:
                  {==}
                case B.Phase{}:
                  {==}
                case B.Sorter{}:
                  {==}
                case B.Inverted{}:
                  {==}
                case B.Router{}:
                  {==}
                case B.Distributor{}:
                  {==}
                case B.Overflow{}:
                  {==}
                case B.Underflow{}:
                  {==}
                case B.Unloader{}:
                  {==}
                case B.Driver{}:
                  {==}
                case B.Void{}:
                  {==}

def same_grid_nodes(+gs: +List<Game.Link>, +tiles: +List<B.Tile>) -> {G.grid_nodes(gs, eL_Tile(tiles)) == B.grid_nodes(gs, tiles) : +List<Nat>}:
  match gs:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case Game.Link{+x_3, +y_4}:
          %Equal.sym(Maybe<&2, G.Spot>, G.find(eL_Tile(tiles), 0n, 4n+x_3, 4n+y_4), eM_Spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4)), same_find(tiles, 0n, 4n+x_3, 4n+y_4)) : {B.cons_some(G.is_node_spot(_), G.grid_nodes(r_2, eL_Tile(tiles))) == B.grid_nodes(Con{Game.Link{x_3, y_4}, r_2}, tiles) : +List<Nat>}
          %Equal.sym(Maybe<&2, Nat>, G.is_node_spot(eM_Spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4))), B.is_node_spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4)), same_is_node_spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4))) : {B.cons_some(_, G.grid_nodes(r_2, eL_Tile(tiles))) == B.grid_nodes(Con{Game.Link{x_3, y_4}, r_2}, tiles) : +List<Nat>}
          %Equal.sym(+List<Nat>, G.grid_nodes(r_2, eL_Tile(tiles)), B.grid_nodes(r_2, tiles), same_grid_nodes(r_2, tiles)) : {B.cons_some(B.is_node_spot(B.find(tiles, 0n, 4n+x_3, 4n+y_4)), _) == B.grid_nodes(Con{Game.Link{x_3, y_4}, r_2}, tiles) : +List<Nat>}
          {==}

def len_Tile(xs: +List<B.Tile>) -> {List.length(&2, G.Tile, eL_Tile(xs)) == List.length(&2, B.Tile, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %len_Tile(r) : {1n+List.length(&2, G.Tile, eL_Tile(r)) == 1n+_ : Nat}
      {==}

def same_tlen(+ts: +List<B.Tile>) -> {G.tlen(eL_Tile(ts)) == B.tlen(ts) : Nat}:
  len_Tile(ts)

def e_Site(x: B.Site) -> G.Site:
  match x:
    case B.Site{places, feeds, nodes, own}:
      G.Site{eL_Tile(places), eL_Feed(feeds), nodes, own}

def app_Tile(xs: +List<B.Tile>, +ys: +List<B.Tile>) -> {List.append(&2, G.Tile, eL_Tile(xs), eL_Tile(ys)) == eL_Tile(List.append(&2, B.Tile, xs, ys)) : +List<G.Tile>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %app_Tile(r, ys) : {Con{e_Tile(x), List.append(&2, G.Tile, eL_Tile(r), eL_Tile(ys))} == Con{e_Tile(x), _} : +List<G.Tile>}
      {==}

def same_site_of(+ts: +List<B.Tile>, +ld: B.Leads, +dr: B.Drains, +grid: +List<Game.Link>) -> {G.site_of(eL_Tile(ts), e_Leads(ld), e_Drains(dr), grid) == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}:
  %Equal.sym(+List<G.Tile>, G.extra_of(e_Leads(ld)), eL_Tile(B.extra_of(ld)), same_extra_of(ld)) : {G.Site{List.append(&2, G.Tile, eL_Tile(ts), List.append(&2, G.Tile, _, List.append(&2, G.Tile, G.drain_extra(e_Drains(dr)), List.append(&2, G.Tile, G.backs(G.grouped(G.leads_of(e_Leads(ld)))), G.voids_of(e_Drains(dr)))))), G.feeds_of(G.grouped(G.leads_of(e_Leads(ld))), Nat.add(G.tlen(eL_Tile(ts)), Nat.add(G.tlen(_), G.tlen(G.drain_extra(e_Drains(dr)))))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<G.Tile>, G.drain_extra(e_Drains(dr)), eL_Tile(B.drain_extra(dr)), same_drain_extra(dr)) : {G.Site{List.append(&2, G.Tile, eL_Tile(ts), List.append(&2, G.Tile, eL_Tile(B.extra_of(ld)), List.append(&2, G.Tile, _, List.append(&2, G.Tile, G.backs(G.grouped(G.leads_of(e_Leads(ld)))), G.voids_of(e_Drains(dr)))))), G.feeds_of(G.grouped(G.leads_of(e_Leads(ld))), Nat.add(G.tlen(eL_Tile(ts)), Nat.add(G.tlen(eL_Tile(B.extra_of(ld))), G.tlen(_)))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<G.Lead>, G.leads_of(e_Leads(ld)), eL_Lead(B.leads_of(ld)), same_leads_of(ld)) : {G.Site{List.append(&2, G.Tile, eL_Tile(ts), List.append(&2, G.Tile, eL_Tile(B.extra_of(ld)), List.append(&2, G.Tile, eL_Tile(B.drain_extra(dr)), List.append(&2, G.Tile, G.backs(G.grouped(_)), G.voids_of(e_Drains(dr)))))), G.feeds_of(G.grouped(_), Nat.add(G.tlen(eL_Tile(ts)), Nat.add(G.tlen(eL_Tile(B.extra_of(ld))), G.tlen(eL_Tile(B.drain_extra(dr)))))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<G.Lead>, G.grouped(eL_Lead(B.leads_of(ld))), eL_Lead(B.grouped(B.leads_of(ld))), same_grouped(B.leads_of(ld))) : {G.Site{List.append(&2, G.Tile, eL_Tile(ts), List.append(&2, G.Tile, eL_Tile(B.extra_of(ld)), List.append(&2, G.Tile, eL_Tile(B.drain_extra(dr)), List.append(&2, G.Tile, G.backs(_), G.voids_of(e_Drains(dr)))))), G.feeds_of(_, Nat.add(G.tlen(eL_Tile(ts)), Nat.add(G.tlen(eL_Tile(B.extra_of(ld))), G.tlen(eL_Tile(B.drain_extra(dr)))))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<G.Tile>, G.backs(eL_Lead(B.grouped(B.leads_of(ld)))), eL_Tile(B.backs(B.grouped(B.leads_of(ld)))), same_backs(B.grouped(B.leads_of(ld)))) : {G.Site{List.append(&2, G.Tile, eL_Tile(ts), List.append(&2, G.Tile, eL_Tile(B.extra_of(ld)), List.append(&2, G.Tile, eL_Tile(B.drain_extra(dr)), List.append(&2, G.Tile, _, G.voids_of(e_Drains(dr)))))), G.feeds_of(eL_Lead(B.grouped(B.leads_of(ld))), Nat.add(G.tlen(eL_Tile(ts)), Nat.add(G.tlen(eL_Tile(B.extra_of(ld))), G.tlen(eL_Tile(B.drain_extra(dr)))))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<G.Tile>, G.voids_of(e_Drains(dr)), eL_Tile(B.voids_of(dr)), same_voids_of(dr)) : {G.Site{List.append(&2, G.Tile, eL_Tile(ts), List.append(&2, G.Tile, eL_Tile(B.extra_of(ld)), List.append(&2, G.Tile, eL_Tile(B.drain_extra(dr)), List.append(&2, G.Tile, eL_Tile(B.backs(B.grouped(B.leads_of(ld)))), _)))), G.feeds_of(eL_Lead(B.grouped(B.leads_of(ld))), Nat.add(G.tlen(eL_Tile(ts)), Nat.add(G.tlen(eL_Tile(B.extra_of(ld))), G.tlen(eL_Tile(B.drain_extra(dr)))))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<G.Tile>, List.append(&2, G.Tile, eL_Tile(B.backs(B.grouped(B.leads_of(ld)))), eL_Tile(B.voids_of(dr))), eL_Tile(List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))), app_Tile(B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))) : {G.Site{List.append(&2, G.Tile, eL_Tile(ts), List.append(&2, G.Tile, eL_Tile(B.extra_of(ld)), List.append(&2, G.Tile, eL_Tile(B.drain_extra(dr)), _))), G.feeds_of(eL_Lead(B.grouped(B.leads_of(ld))), Nat.add(G.tlen(eL_Tile(ts)), Nat.add(G.tlen(eL_Tile(B.extra_of(ld))), G.tlen(eL_Tile(B.drain_extra(dr)))))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<G.Tile>, List.append(&2, G.Tile, eL_Tile(B.drain_extra(dr)), eL_Tile(List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))), eL_Tile(List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))), app_Tile(B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))) : {G.Site{List.append(&2, G.Tile, eL_Tile(ts), List.append(&2, G.Tile, eL_Tile(B.extra_of(ld)), _)), G.feeds_of(eL_Lead(B.grouped(B.leads_of(ld))), Nat.add(G.tlen(eL_Tile(ts)), Nat.add(G.tlen(eL_Tile(B.extra_of(ld))), G.tlen(eL_Tile(B.drain_extra(dr)))))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<G.Tile>, List.append(&2, G.Tile, eL_Tile(B.extra_of(ld)), eL_Tile(List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))))), eL_Tile(List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))))), app_Tile(B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))))) : {G.Site{List.append(&2, G.Tile, eL_Tile(ts), _), G.feeds_of(eL_Lead(B.grouped(B.leads_of(ld))), Nat.add(G.tlen(eL_Tile(ts)), Nat.add(G.tlen(eL_Tile(B.extra_of(ld))), G.tlen(eL_Tile(B.drain_extra(dr)))))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<G.Tile>, List.append(&2, G.Tile, eL_Tile(ts), eL_Tile(List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))))), eL_Tile(List.append(&2, B.Tile, ts, List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))))), app_Tile(ts, List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))))) : {G.Site{_, G.feeds_of(eL_Lead(B.grouped(B.leads_of(ld))), Nat.add(G.tlen(eL_Tile(ts)), Nat.add(G.tlen(eL_Tile(B.extra_of(ld))), G.tlen(eL_Tile(B.drain_extra(dr)))))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(Nat, G.tlen(eL_Tile(ts)), B.tlen(ts), same_tlen(ts)) : {G.Site{eL_Tile(List.append(&2, B.Tile, ts, List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))))), G.feeds_of(eL_Lead(B.grouped(B.leads_of(ld))), Nat.add(_, Nat.add(G.tlen(eL_Tile(B.extra_of(ld))), G.tlen(eL_Tile(B.drain_extra(dr)))))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(Nat, G.tlen(eL_Tile(B.extra_of(ld))), B.tlen(B.extra_of(ld)), same_tlen(B.extra_of(ld))) : {G.Site{eL_Tile(List.append(&2, B.Tile, ts, List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))))), G.feeds_of(eL_Lead(B.grouped(B.leads_of(ld))), Nat.add(B.tlen(ts), Nat.add(_, G.tlen(eL_Tile(B.drain_extra(dr)))))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(Nat, G.tlen(eL_Tile(B.drain_extra(dr))), B.tlen(B.drain_extra(dr)), same_tlen(B.drain_extra(dr))) : {G.Site{eL_Tile(List.append(&2, B.Tile, ts, List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))))), G.feeds_of(eL_Lead(B.grouped(B.leads_of(ld))), Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), _))), G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<G.Feed>, G.feeds_of(eL_Lead(B.grouped(B.leads_of(ld))), Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr))))), eL_Feed(B.feeds_of(B.grouped(B.leads_of(ld)), Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr)))))), same_feeds_of(B.grouped(B.leads_of(ld)), Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr)))))) : {G.Site{eL_Tile(List.append(&2, B.Tile, ts, List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))))), _, G.grid_nodes(grid, eL_Tile(ts)), G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<Nat>, G.grid_nodes(grid, eL_Tile(ts)), B.grid_nodes(grid, ts), same_grid_nodes(grid, ts)) : {G.Site{eL_Tile(List.append(&2, B.Tile, ts, List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))))), eL_Feed(B.feeds_of(B.grouped(B.leads_of(ld)), Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr)))))), _, G.grid_of(e_Leads(ld))} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  %Equal.sym(+List<Nat>, G.grid_of(e_Leads(ld)), B.grid_of(ld), same_grid_of(ld)) : {G.Site{eL_Tile(List.append(&2, B.Tile, ts, List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)))))), eL_Feed(B.feeds_of(B.grouped(B.leads_of(ld)), Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr)))))), B.grid_nodes(grid, ts), _} == e_Site(B.site_of(ts, ld, dr, grid)) : G.Site}
  {==}

def e_Layout(x: B.Layout) -> G.Layout:
  match x:
    case B.Layout{width, height, tiles}:
      G.Layout{width, height, eL_Tile(tiles)}

def e_Design(x: B.Design) -> G.Design:
  match x:
    case B.Design{layout, inlets, outlets, grid}:
      G.Design{e_Layout(layout), eL_Inlet(inlets), outlets, grid}

def same_site(+d: B.Design) -> {G.site(e_Design(d)) == e_Site(B.site(d)) : G.Site}:
  match d:
    case B.Design{+layout_1, +inlets_2, +outlets_3, +grid_4}:
      match layout_1:
        case B.Layout{+width_5, +height_6, +tiles_7}:
          %Equal.sym(+List<G.Tile>, G.shift(eL_Tile(tiles_7)), eL_Tile(B.shift(tiles_7)), same_shift(tiles_7)) : {G.site_of(_, G.leads(eL_Inlet(inlets_2), _, G.tlen(_)), G.drains(outlets_3, _), grid_4) == e_Site(B.site(B.Design{B.Layout{width_5, height_6, tiles_7}, inlets_2, outlets_3, grid_4})) : G.Site}
          %Equal.sym(Nat, G.tlen(eL_Tile(B.shift(tiles_7))), B.tlen(B.shift(tiles_7)), same_tlen(B.shift(tiles_7))) : {G.site_of(eL_Tile(B.shift(tiles_7)), G.leads(eL_Inlet(inlets_2), eL_Tile(B.shift(tiles_7)), _), G.drains(outlets_3, eL_Tile(B.shift(tiles_7))), grid_4) == e_Site(B.site(B.Design{B.Layout{width_5, height_6, tiles_7}, inlets_2, outlets_3, grid_4})) : G.Site}
          %Equal.sym(G.Leads, G.leads(eL_Inlet(inlets_2), eL_Tile(B.shift(tiles_7)), B.tlen(B.shift(tiles_7))), e_Leads(B.leads(inlets_2, B.shift(tiles_7), B.tlen(B.shift(tiles_7)))), same_leads(inlets_2, B.shift(tiles_7), B.tlen(B.shift(tiles_7)))) : {G.site_of(eL_Tile(B.shift(tiles_7)), _, G.drains(outlets_3, eL_Tile(B.shift(tiles_7))), grid_4) == e_Site(B.site(B.Design{B.Layout{width_5, height_6, tiles_7}, inlets_2, outlets_3, grid_4})) : G.Site}
          %Equal.sym(G.Drains, G.drains(outlets_3, eL_Tile(B.shift(tiles_7))), e_Drains(B.drains(outlets_3, B.shift(tiles_7))), same_drains(outlets_3, B.shift(tiles_7))) : {G.site_of(eL_Tile(B.shift(tiles_7)), e_Leads(B.leads(inlets_2, B.shift(tiles_7), B.tlen(B.shift(tiles_7)))), _, grid_4) == e_Site(B.site(B.Design{B.Layout{width_5, height_6, tiles_7}, inlets_2, outlets_3, grid_4})) : G.Site}
          same_site_of(B.shift(tiles_7), B.leads(inlets_2, B.shift(tiles_7), B.tlen(B.shift(tiles_7))), B.drains(outlets_3, B.shift(tiles_7)), grid_4)

def same_touching(+p: B.Tile, +q: B.Tile) -> {G.touching(e_Tile(p), e_Tile(q)) == B.touching(p, q) : Maybe<&2, Game.Rot>}:
  match p:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      match q:
        case B.Tile{+block_8, +x_9, +y_10, +rot_11, +item_12, +to_13, +links_14}:
          %Equal.sym(Nat, G.size(e_Block(block_8)), B.size(block_8), same_size(block_8)) : {M.toward(((Nat.is_lt(y_3, Nat.add(y_10, _)) && Nat.is_lt(y_10, Nat.add(y_3, G.size(e_Block(block_1))))) && Nat.is_eq(x_9, Nat.add(x_2, G.size(e_Block(block_1))))), ((Nat.is_lt(x_2, Nat.add(x_9, _)) && Nat.is_lt(x_9, Nat.add(x_2, G.size(e_Block(block_1))))) && Nat.is_eq(y_10, Nat.add(y_3, G.size(e_Block(block_1))))), ((Nat.is_lt(y_3, Nat.add(y_10, _)) && Nat.is_lt(y_10, Nat.add(y_3, G.size(e_Block(block_1))))) && Nat.is_eq(Nat.add(x_9, _), x_2)), ((Nat.is_lt(x_2, Nat.add(x_9, _)) && Nat.is_lt(x_9, Nat.add(x_2, G.size(e_Block(block_1))))) && Nat.is_eq(Nat.add(y_10, _), y_3))) == B.touching(B.Tile{block_1, x_2, y_3, rot_4, item_5, to_6, links_7}, B.Tile{block_8, x_9, y_10, rot_11, item_12, to_13, links_14}) : Maybe<&2, Game.Rot>}
          %Equal.sym(Nat, G.size(e_Block(block_1)), B.size(block_1), same_size(block_1)) : {M.toward(((Nat.is_lt(y_3, Nat.add(y_10, B.size(block_8))) && Nat.is_lt(y_10, Nat.add(y_3, _))) && Nat.is_eq(x_9, Nat.add(x_2, _))), ((Nat.is_lt(x_2, Nat.add(x_9, B.size(block_8))) && Nat.is_lt(x_9, Nat.add(x_2, _))) && Nat.is_eq(y_10, Nat.add(y_3, _))), ((Nat.is_lt(y_3, Nat.add(y_10, B.size(block_8))) && Nat.is_lt(y_10, Nat.add(y_3, _))) && Nat.is_eq(Nat.add(x_9, B.size(block_8)), x_2)), ((Nat.is_lt(x_2, Nat.add(x_9, B.size(block_8))) && Nat.is_lt(x_9, Nat.add(x_2, _))) && Nat.is_eq(Nat.add(y_10, B.size(block_8)), y_3))) == B.touching(B.Tile{block_1, x_2, y_3, rot_4, item_5, to_6, links_7}, B.Tile{block_8, x_9, y_10, rot_11, item_12, to_13, links_14}) : Maybe<&2, Game.Rot>}
          {==}

def same_near(+qs: +List<B.Tile>, +k: Nat, +p: B.Tile) -> {G.near(eL_Tile(qs), k, e_Tile(p)) == B.near(qs, k, p) : +List<B.Way>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Maybe<&2, Game.Rot>, G.touching(e_Tile(p), e_Tile(x_1)), B.touching(p, x_1), same_touching(p, x_1)) : {B.way_if(_, k, G.near(eL_Tile(r_2), 1n+k, e_Tile(p))) == B.near(Con{x_1, r_2}, k, p) : +List<B.Way>}
      %Equal.sym(+List<B.Way>, G.near(eL_Tile(r_2), 1n+k, e_Tile(p)), B.near(r_2, 1n+k, p), same_near(r_2, 1n+k, p)) : {B.way_if(B.touching(p, x_1), k, _) == B.near(Con{x_1, r_2}, k, p) : +List<B.Way>}
      {==}

def same_same_span(+a: B.Block, +b: B.Block) -> {G.same_span(e_Block(a), e_Block(b)) == B.same_span(a, b) : Bool}:
  match a:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}
    case B.Phase{}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_reach(+b: B.Block) -> {G.reach(e_Block(b)) == B.reach(b) : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_link_hit(+s: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) -> {G.link_hit(eM_Spot(s), e_Block(b), x, y, tx, ty) == B.link_hit(s, b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  match s:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Spot{+index_2, +tile_3}:
          match tile_3:
            case B.Tile{+block_4, +x_5, +y_6, +rot_7, +item_8, +to_9, +links_10}:
              %Equal.sym(Bool, G.same_span(e_Block(b), e_Block(block_4)), B.same_span(b, block_4), same_same_span(b, block_4)) : {B.way_or((_ && (Nat.is_eq(x_5, tx) && (Nat.is_eq(y_6, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), G.reach(e_Block(b))) && (Nat.is_le(B.dist(y, ty), G.reach(e_Block(b))) && Bool.not(B.points_at(to_9, x, y)))))))), B.Way{index_2, B.link_dir(x, y, tx, ty)}) == B.link_hit(Some{B.Spot{index_2, B.Tile{block_4, x_5, y_6, rot_7, item_8, to_9, links_10}}}, b, x, y, tx, ty) : Maybe<&2, B.Way>}
              %Equal.sym(Nat, G.reach(e_Block(b)), B.reach(b), same_reach(b)) : {B.way_or((B.same_span(b, block_4) && (Nat.is_eq(x_5, tx) && (Nat.is_eq(y_6, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), _) && (Nat.is_le(B.dist(y, ty), _) && Bool.not(B.points_at(to_9, x, y)))))))), B.Way{index_2, B.link_dir(x, y, tx, ty)}) == B.link_hit(Some{B.Spot{index_2, B.Tile{block_4, x_5, y_6, rot_7, item_8, to_9, links_10}}}, b, x, y, tx, ty) : Maybe<&2, B.Way>}
              {==}

def same_link_way(+places: +List<B.Tile>, +t: B.Tile) -> {G.link_way(eL_Tile(places), e_Tile(t)) == B.link_way(places, t) : Maybe<&2, B.Way>}:
  match t:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      match to_6:
        case None{}:
          {==}
        case Some{+y_8}:
          match y_8:
            case Game.Link{+x_9, +y_10}:
              %Equal.sym(Maybe<&2, G.Spot>, G.find(eL_Tile(places), 0n, x_9, y_10), eM_Spot(B.find(places, 0n, x_9, y_10)), same_find(places, 0n, x_9, y_10)) : {G.link_hit(_, e_Block(block_1), x_2, y_3, x_9, y_10) == B.link_way(places, B.Tile{block_1, x_2, y_3, rot_4, item_5, Some{Game.Link{x_9, y_10}}, links_7}) : Maybe<&2, B.Way>}
              same_link_hit(B.find(places, 0n, x_9, y_10), block_1, x_2, y_3, x_9, y_10)

def same_any_comes(+ps: +List<B.Tile>, +places: +List<B.Tile>, +i: Nat, +d: Game.Rot) -> {G.any_comes(eL_Tile(ps), eL_Tile(places), i, d) == B.any_comes(ps, places, i, d) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Maybe<&2, B.Way>, G.link_way(eL_Tile(places), e_Tile(x_1)), B.link_way(places, x_1), same_link_way(places, x_1)) : {(B.comes(_, i, d) || G.any_comes(eL_Tile(r_2), eL_Tile(places), i, d)) == B.any_comes(Con{x_1, r_2}, places, i, d) : Bool}
      %Equal.sym(Bool, G.any_comes(eL_Tile(r_2), eL_Tile(places), i, d), B.any_comes(r_2, places, i, d), same_any_comes(r_2, places, i, d)) : {(B.comes(B.link_way(places, x_1), i, d) || _) == B.any_comes(Con{x_1, r_2}, places, i, d) : Bool}
      {==}

def same_open_sides(+places: +List<B.Tile>, +i: Nat) -> {G.open_sides(eL_Tile(places), i) == B.open_sides(places, i) : B.Sides}:
  %Equal.sym(Bool, G.any_comes(eL_Tile(places), eL_Tile(places), i, Game.East{}), B.any_comes(places, places, i, Game.East{}), same_any_comes(places, places, i, Game.East{})) : {B.Sides{Bool.not(_), Bool.not(G.any_comes(eL_Tile(places), eL_Tile(places), i, Game.North{})), Bool.not(G.any_comes(eL_Tile(places), eL_Tile(places), i, Game.West{})), Bool.not(G.any_comes(eL_Tile(places), eL_Tile(places), i, Game.South{}))} == B.open_sides(places, i) : B.Sides}
  %Equal.sym(Bool, G.any_comes(eL_Tile(places), eL_Tile(places), i, Game.North{}), B.any_comes(places, places, i, Game.North{}), same_any_comes(places, places, i, Game.North{})) : {B.Sides{Bool.not(B.any_comes(places, places, i, Game.East{})), Bool.not(_), Bool.not(G.any_comes(eL_Tile(places), eL_Tile(places), i, Game.West{})), Bool.not(G.any_comes(eL_Tile(places), eL_Tile(places), i, Game.South{}))} == B.open_sides(places, i) : B.Sides}
  %Equal.sym(Bool, G.any_comes(eL_Tile(places), eL_Tile(places), i, Game.West{}), B.any_comes(places, places, i, Game.West{}), same_any_comes(places, places, i, Game.West{})) : {B.Sides{Bool.not(B.any_comes(places, places, i, Game.East{})), Bool.not(B.any_comes(places, places, i, Game.North{})), Bool.not(_), Bool.not(G.any_comes(eL_Tile(places), eL_Tile(places), i, Game.South{}))} == B.open_sides(places, i) : B.Sides}
  %Equal.sym(Bool, G.any_comes(eL_Tile(places), eL_Tile(places), i, Game.South{}), B.any_comes(places, places, i, Game.South{}), same_any_comes(places, places, i, Game.South{})) : {B.Sides{Bool.not(B.any_comes(places, places, i, Game.East{})), Bool.not(B.any_comes(places, places, i, Game.North{})), Bool.not(B.any_comes(places, places, i, Game.West{})), Bool.not(_)} == B.open_sides(places, i) : B.Sides}
  {==}

def same_block_of(+t: B.Tile) -> {G.block_of(e_Tile(t)) == e_Block(B.block_of(t)) : G.Block}:
  match t:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      {==}

# ---- Nodes ----
def range_is(b: B.Block) -> {G.range2(e_Block(b)) == 144n : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def slots_is(b: B.Block) -> {G.slots(e_Block(b)) == 10n : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_laser(+node: B.Tile, +other: B.Tile) -> {G.laser(e_Tile(node), e_Tile(other)) == B.laser(node, other) : Bool}:
  match node:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      match other:
        case B.Tile{+block_8, +x_9, +y_10, +rot_11, +item_12, +to_13, +links_14}:
          %Equal.sym(Nat, G.size(e_Block(block_1)), B.size(block_1), same_size(block_1)) : {Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, x_2), _), x_9, G.size(e_Block(block_8)))), B.square(B.gap(Nat.add(Nat.mul(2n, y_3), _), y_10, G.size(e_Block(block_8))))), G.range2(e_Block(block_1))) == B.laser(B.Tile{block_1, x_2, y_3, rot_4, item_5, to_6, links_7}, B.Tile{block_8, x_9, y_10, rot_11, item_12, to_13, links_14}) : Bool}
          %Equal.sym(Nat, G.size(e_Block(block_8)), B.size(block_8), same_size(block_8)) : {Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, x_2), B.size(block_1)), x_9, _)), B.square(B.gap(Nat.add(Nat.mul(2n, y_3), B.size(block_1)), y_10, _))), G.range2(e_Block(block_1))) == B.laser(B.Tile{block_1, x_2, y_3, rot_4, item_5, to_6, links_7}, B.Tile{block_8, x_9, y_10, rot_11, item_12, to_13, links_14}) : Bool}
          %Equal.sym(Nat, G.range2(e_Block(block_1)), 144n, range_is(block_1)) : {Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, x_2), B.size(block_1)), x_9, B.size(block_8))), B.square(B.gap(Nat.add(Nat.mul(2n, y_3), B.size(block_1)), y_10, B.size(block_8)))), _) == B.laser(B.Tile{block_1, x_2, y_3, rot_4, item_5, to_6, links_7}, B.Tile{block_8, x_9, y_10, rot_11, item_12, to_13, links_14}) : Bool}
          {==}

def same_has_power(+b: B.Block) -> {G.has_power(e_Block(b)) == B.has_power(b) : Bool}:
  %Equal.sym(Bool, G.uses_power(e_Block(b)), B.uses_power(b), same_uses_power(b)) : {(_ || G.is_node(e_Block(b))) == B.has_power(b) : Bool}
  %Equal.sym(Bool, G.is_node(e_Block(b)), B.is_node(b), same_is_node(b)) : {(B.uses_power(b) || _) == B.has_power(b) : Bool}
  {==}

def same_own_tile(+t: B.Tile, +tx: Nat, +ty: Nat) -> {G.own_tile(e_Tile(t), tx, ty) == B.own_tile(t, tx, ty) : Bool}:
  match t:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      match block_1:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def same_relink(+hit: Maybe<&2, B.Spot>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +tx: Nat, +ty: Nat) -> {G.relink(eM_Spot(hit), rs, a, e_Tile(pa), tx, ty) == B.relink(hit, rs, a, pa, tx, ty) : +List<B.Row>}:
  match hit:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Spot{+index_2, +tile_3}:
          %Equal.sym(Bool, G.own_tile(e_Tile(tile_3), tx, ty), B.own_tile(tile_3, tx, ty), same_own_tile(tile_3, tx, ty)) : {B.toggle_go((_ && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (G.has_power(G.block_of(e_Tile(tile_3))) && ((G.laser(e_Tile(pa), e_Tile(tile_3)) || (G.is_node(G.block_of(e_Tile(tile_3))) && G.laser(e_Tile(tile_3), e_Tile(pa)))) && ((Bool.not(G.is_node(G.block_of(e_Tile(tile_3)))) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), G.slots(G.block_of(e_Tile(tile_3)))) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), G.slots(G.block_of(e_Tile(pa)))))))), rs, a, index_2) == B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty) : +List<B.Row>}
          %Equal.sym(G.Block, G.block_of(e_Tile(tile_3)), e_Block(B.block_of(tile_3)), same_block_of(tile_3)) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (G.has_power(_) && ((G.laser(e_Tile(pa), e_Tile(tile_3)) || (G.is_node(_) && G.laser(e_Tile(tile_3), e_Tile(pa)))) && ((Bool.not(G.is_node(_)) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), G.slots(_)) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), G.slots(G.block_of(e_Tile(pa)))))))), rs, a, index_2) == B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty) : +List<B.Row>}
          %Equal.sym(Bool, G.has_power(e_Block(B.block_of(tile_3))), B.has_power(B.block_of(tile_3)), same_has_power(B.block_of(tile_3))) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (_ && ((G.laser(e_Tile(pa), e_Tile(tile_3)) || (G.is_node(e_Block(B.block_of(tile_3))) && G.laser(e_Tile(tile_3), e_Tile(pa)))) && ((Bool.not(G.is_node(e_Block(B.block_of(tile_3)))) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), G.slots(e_Block(B.block_of(tile_3)))) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), G.slots(G.block_of(e_Tile(pa)))))))), rs, a, index_2) == B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty) : +List<B.Row>}
          %Equal.sym(Bool, G.laser(e_Tile(pa), e_Tile(tile_3)), B.laser(pa, tile_3), same_laser(pa, tile_3)) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((_ || (G.is_node(e_Block(B.block_of(tile_3))) && G.laser(e_Tile(tile_3), e_Tile(pa)))) && ((Bool.not(G.is_node(e_Block(B.block_of(tile_3)))) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), G.slots(e_Block(B.block_of(tile_3)))) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), G.slots(G.block_of(e_Tile(pa)))))))), rs, a, index_2) == B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty) : +List<B.Row>}
          %Equal.sym(Bool, G.is_node(e_Block(B.block_of(tile_3))), B.is_node(B.block_of(tile_3)), same_is_node(B.block_of(tile_3))) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (_ && G.laser(e_Tile(tile_3), e_Tile(pa)))) && ((Bool.not(_) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), G.slots(e_Block(B.block_of(tile_3)))) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), G.slots(G.block_of(e_Tile(pa)))))))), rs, a, index_2) == B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty) : +List<B.Row>}
          %Equal.sym(Bool, G.laser(e_Tile(tile_3), e_Tile(pa)), B.laser(tile_3, pa), same_laser(tile_3, pa)) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && _)) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), G.slots(e_Block(B.block_of(tile_3)))) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), G.slots(G.block_of(e_Tile(pa)))))))), rs, a, index_2) == B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty) : +List<B.Row>}
          %Equal.sym(Nat, G.slots(e_Block(B.block_of(tile_3))), 10n, slots_is(B.block_of(tile_3))) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), _) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), G.slots(G.block_of(e_Tile(pa)))))))), rs, a, index_2) == B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty) : +List<B.Row>}
          %Equal.sym(G.Block, G.block_of(e_Tile(pa)), e_Block(B.block_of(pa)), same_block_of(pa)) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), 10n) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), G.slots(_)))))), rs, a, index_2) == B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty) : +List<B.Row>}
          %Equal.sym(Nat, G.slots(e_Block(B.block_of(pa))), 10n, slots_is(B.block_of(pa))) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), 10n) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), _))))), rs, a, index_2) == B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty) : +List<B.Row>}
          {==}

def same_node_links(+ks: +List<Game.Link>, +places: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile) -> {G.node_links(ks, eL_Tile(places), rs, a, e_Tile(pa)) == B.node_links(ks, places, rs, a, pa) : +List<B.Row>}:
  match ks:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case Game.Link{+x_3, +y_4}:
          %Equal.sym(Maybe<&2, G.Spot>, G.find(eL_Tile(places), 0n, x_3, y_4), eM_Spot(B.find(places, 0n, x_3, y_4)), same_find(places, 0n, x_3, y_4)) : {G.node_links(r_2, eL_Tile(places), G.relink(_, rs, a, e_Tile(pa), x_3, y_4), a, e_Tile(pa)) == B.node_links(Con{Game.Link{x_3, y_4}, r_2}, places, rs, a, pa) : +List<B.Row>}
          %Equal.sym(+List<B.Row>, G.relink(eM_Spot(B.find(places, 0n, x_3, y_4)), rs, a, e_Tile(pa), x_3, y_4), B.relink(B.find(places, 0n, x_3, y_4), rs, a, pa, x_3, y_4), same_relink(B.find(places, 0n, x_3, y_4), rs, a, pa, x_3, y_4)) : {G.node_links(r_2, eL_Tile(places), _, a, e_Tile(pa)) == B.node_links(Con{Game.Link{x_3, y_4}, r_2}, places, rs, a, pa) : +List<B.Row>}
          same_node_links(r_2, places, B.relink(B.find(places, 0n, x_3, y_4), rs, a, pa, x_3, y_4), a, pa)

def same_node_of(+t: B.Tile) -> {G.node_of(e_Tile(t)) == B.node_of(t) : Maybe<&2, +List<Game.Link>>}:
  match t:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      match block_1:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def same_wire_one(+ks: Maybe<&2, +List<Game.Link>>, +places: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +t: B.Tile) -> {G.wire_one(ks, eL_Tile(places), rs, k, e_Tile(t)) == B.wire_one(ks, places, rs, k, t) : +List<B.Row>}:
  match ks:
    case None{}:
      {==}
    case Some{+y_1}:
      same_node_links(y_1, places, B.clear(B.row_at(rs, k), rs, k), k, t)

def same_wire(+ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +rs: +List<B.Row>) -> {G.wire(eL_Tile(ps), k, eL_Tile(places), rs) == B.wire(ps, k, places, rs) : +List<B.Row>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Maybe<&2, +List<Game.Link>>, G.node_of(e_Tile(x_1)), B.node_of(x_1), same_node_of(x_1)) : {G.wire(eL_Tile(r_2), 1n+k, eL_Tile(places), G.wire_one(_, eL_Tile(places), rs, k, e_Tile(x_1))) == B.wire(Con{x_1, r_2}, k, places, rs) : +List<B.Row>}
      %Equal.sym(+List<B.Row>, G.wire_one(B.node_of(x_1), eL_Tile(places), rs, k, e_Tile(x_1)), B.wire_one(B.node_of(x_1), places, rs, k, x_1), same_wire_one(B.node_of(x_1), places, rs, k, x_1)) : {G.wire(eL_Tile(r_2), 1n+k, eL_Tile(places), _) == B.wire(Con{x_1, r_2}, k, places, rs) : +List<B.Row>}
      same_wire(r_2, 1n+k, places, B.wire_one(B.node_of(x_1), places, rs, k, x_1))

def same_no_rows(+ps: +List<B.Tile>) -> {G.no_rows(eL_Tile(ps)) == B.no_rows(ps) : +List<B.Row>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(+List<B.Row>, G.no_rows(eL_Tile(r_2)), B.no_rows(r_2), same_no_rows(r_2)) : {Con{B.Row{Nil{}}, _} == B.no_rows(Con{x_1, r_2}) : +List<B.Row>}
      {==}

def same_near_power(+p: B.Tile, +q: B.Tile) -> {G.near_power(e_Tile(p), e_Tile(q)) == B.near_power(p, q) : Bool}:
  %Equal.sym(Maybe<&2, Game.Rot>, G.touching(e_Tile(p), e_Tile(q)), B.touching(p, q), same_touching(p, q)) : {(B.is_side(_) && (G.has_power(G.block_of(e_Tile(p))) && (G.has_power(G.block_of(e_Tile(q))) && (G.is_node(G.block_of(e_Tile(p))) || G.is_node(G.block_of(e_Tile(q))))))) == B.near_power(p, q) : Bool}
  %Equal.sym(G.Block, G.block_of(e_Tile(p)), e_Block(B.block_of(p)), same_block_of(p)) : {(B.is_side(B.touching(p, q)) && (G.has_power(_) && (G.has_power(G.block_of(e_Tile(q))) && (G.is_node(_) || G.is_node(G.block_of(e_Tile(q))))))) == B.near_power(p, q) : Bool}
  %Equal.sym(Bool, G.has_power(e_Block(B.block_of(p))), B.has_power(B.block_of(p)), same_has_power(B.block_of(p))) : {(B.is_side(B.touching(p, q)) && (_ && (G.has_power(G.block_of(e_Tile(q))) && (G.is_node(e_Block(B.block_of(p))) || G.is_node(G.block_of(e_Tile(q))))))) == B.near_power(p, q) : Bool}
  %Equal.sym(G.Block, G.block_of(e_Tile(q)), e_Block(B.block_of(q)), same_block_of(q)) : {(B.is_side(B.touching(p, q)) && (B.has_power(B.block_of(p)) && (G.has_power(_) && (G.is_node(e_Block(B.block_of(p))) || G.is_node(_))))) == B.near_power(p, q) : Bool}
  %Equal.sym(Bool, G.has_power(e_Block(B.block_of(q))), B.has_power(B.block_of(q)), same_has_power(B.block_of(q))) : {(B.is_side(B.touching(p, q)) && (B.has_power(B.block_of(p)) && (_ && (G.is_node(e_Block(B.block_of(p))) || G.is_node(e_Block(B.block_of(q))))))) == B.near_power(p, q) : Bool}
  %Equal.sym(Bool, G.is_node(e_Block(B.block_of(p))), B.is_node(B.block_of(p)), same_is_node(B.block_of(p))) : {(B.is_side(B.touching(p, q)) && (B.has_power(B.block_of(p)) && (B.has_power(B.block_of(q)) && (_ || G.is_node(e_Block(B.block_of(q))))))) == B.near_power(p, q) : Bool}
  %Equal.sym(Bool, G.is_node(e_Block(B.block_of(q))), B.is_node(B.block_of(q)), same_is_node(B.block_of(q))) : {(B.is_side(B.touching(p, q)) && (B.has_power(B.block_of(p)) && (B.has_power(B.block_of(q)) && (B.is_node(B.block_of(p)) || _)))) == B.near_power(p, q) : Bool}
  {==}

def same_any_on(+ps: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +pi: B.Tile, +mine: +List<Nat>) -> {G.any_on(eL_Tile(ps), on, k, e_Tile(pi), mine) == B.any_on(ps, on, k, pi, mine) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match on:
        case Nil{}:
          {==}
        case Con{+x_3, +r_4}:
          %Equal.sym(Bool, G.near_power(e_Tile(pi), e_Tile(x_1)), B.near_power(pi, x_1), same_near_power(pi, x_1)) : {((x_3 && (B.has_nat(mine, k) || _)) || G.any_on(eL_Tile(r_2), r_4, 1n+k, e_Tile(pi), mine)) == B.any_on(Con{x_1, r_2}, Con{x_3, r_4}, k, pi, mine) : Bool}
          %Equal.sym(Bool, G.any_on(eL_Tile(r_2), r_4, 1n+k, e_Tile(pi), mine), B.any_on(r_2, r_4, 1n+k, pi, mine), same_any_on(r_2, r_4, 1n+k, pi, mine)) : {((x_3 && (B.has_nat(mine, k) || B.near_power(pi, x_1))) || _) == B.any_on(Con{x_1, r_2}, Con{x_3, r_4}, k, pi, mine) : Bool}
          {==}

def same_round(+ps: +List<B.Tile>, +old: +List<Bool>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>) -> {G.round(eL_Tile(ps), old, k, eL_Tile(places), on, rs) == B.round(ps, old, k, places, on, rs) : +List<Bool>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match old:
        case Nil{}:
          {==}
        case Con{+x_3, +r_4}:
          %Equal.sym(Bool, G.any_on(eL_Tile(places), on, 0n, e_Tile(x_1), B.row_at(rs, k)), B.any_on(places, on, 0n, x_1, B.row_at(rs, k)), same_any_on(places, on, 0n, x_1, B.row_at(rs, k))) : {Con{(x_3 || _), G.round(eL_Tile(r_2), r_4, 1n+k, eL_Tile(places), on, rs)} == B.round(Con{x_1, r_2}, Con{x_3, r_4}, k, places, on, rs) : +List<Bool>}
          %Equal.sym(+List<Bool>, G.round(eL_Tile(r_2), r_4, 1n+k, eL_Tile(places), on, rs), B.round(r_2, r_4, 1n+k, places, on, rs), same_round(r_2, r_4, 1n+k, places, on, rs)) : {Con{(x_3 || B.any_on(places, on, 0n, x_1, B.row_at(rs, k))), _} == B.round(Con{x_1, r_2}, Con{x_3, r_4}, k, places, on, rs) : +List<Bool>}
          {==}

def same_spread(+fuel: Nat, +places: +List<B.Tile>, +rs: +List<B.Row>, +on: +List<Bool>) -> {G.spread(fuel, eL_Tile(places), rs, on) == B.spread(fuel, places, rs, on) : +List<Bool>}:
  match fuel:
    case 0n:
      {==}
    case 1n++n_1:
      %Equal.sym(+List<Bool>, G.round(eL_Tile(places), on, 0n, eL_Tile(places), on, rs), B.round(places, on, 0n, places, on, rs), same_round(places, on, 0n, places, on, rs)) : {G.spread(n_1, eL_Tile(places), rs, _) == B.spread(1n+n_1, places, rs, on) : +List<Bool>}
      same_spread(n_1, places, rs, B.round(places, on, 0n, places, on, rs))

def same_members(+ps: +List<B.Tile>) -> {G.members(eL_Tile(ps)) == B.members(ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(G.Block, G.block_of(e_Tile(x_1)), e_Block(B.block_of(x_1)), same_block_of(x_1)) : {Nat.add(M.ones(G.has_power(_)), G.members(eL_Tile(r_2))) == B.members(Con{x_1, r_2}) : Nat}
      %Equal.sym(Bool, G.has_power(e_Block(B.block_of(x_1))), B.has_power(B.block_of(x_1)), same_has_power(B.block_of(x_1))) : {Nat.add(M.ones(_), G.members(eL_Tile(r_2))) == B.members(Con{x_1, r_2}) : Nat}
      %Equal.sym(Nat, G.members(eL_Tile(r_2)), B.members(r_2), same_members(r_2)) : {Nat.add(M.ones(B.has_power(B.block_of(x_1))), _) == B.members(Con{x_1, r_2}) : Nat}
      {==}

def same_lit_first(+ps: +List<B.Tile>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) -> {G.lit_first(eL_Tile(ps), k, nodes, own, rs) == B.lit_first(ps, k, nodes, own, rs) : +List<Bool>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(G.Block, G.block_of(e_Tile(x_1)), e_Block(B.block_of(x_1)), same_block_of(x_1)) : {Con{((B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), G.slots(_))) || B.has_nat(own, k)), G.lit_first(eL_Tile(r_2), 1n+k, nodes, own, rs)} == B.lit_first(Con{x_1, r_2}, k, nodes, own, rs) : +List<Bool>}
      %Equal.sym(Nat, G.slots(e_Block(B.block_of(x_1))), 10n, slots_is(B.block_of(x_1))) : {Con{((B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), _)) || B.has_nat(own, k)), G.lit_first(eL_Tile(r_2), 1n+k, nodes, own, rs)} == B.lit_first(Con{x_1, r_2}, k, nodes, own, rs) : +List<Bool>}
      %Equal.sym(+List<Bool>, G.lit_first(eL_Tile(r_2), 1n+k, nodes, own, rs), B.lit_first(r_2, 1n+k, nodes, own, rs), same_lit_first(r_2, 1n+k, nodes, own, rs)) : {Con{((B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), 10n)) || B.has_nat(own, k)), _} == B.lit_first(Con{x_1, r_2}, k, nodes, own, rs) : +List<Bool>}
      {==}

def same_power(+places: +List<B.Tile>, +nodes: +List<Nat>, +own: +List<Nat>) -> {G.power(eL_Tile(places), nodes, own) == B.power(places, nodes, own) : +List<Bool>}:
  %Equal.sym(Nat, G.members(eL_Tile(places)), B.members(places), same_members(places)) : {G.spread(_, eL_Tile(places), G.wire(eL_Tile(places), 0n, eL_Tile(places), G.no_rows(eL_Tile(places))), G.lit_first(eL_Tile(places), 0n, nodes, own, G.wire(eL_Tile(places), 0n, eL_Tile(places), G.no_rows(eL_Tile(places))))) == B.power(places, nodes, own) : +List<Bool>}
  %Equal.sym(+List<B.Row>, G.no_rows(eL_Tile(places)), B.no_rows(places), same_no_rows(places)) : {G.spread(B.members(places), eL_Tile(places), G.wire(eL_Tile(places), 0n, eL_Tile(places), _), G.lit_first(eL_Tile(places), 0n, nodes, own, G.wire(eL_Tile(places), 0n, eL_Tile(places), _))) == B.power(places, nodes, own) : +List<Bool>}
  %Equal.sym(+List<B.Row>, G.wire(eL_Tile(places), 0n, eL_Tile(places), B.no_rows(places)), B.wire(places, 0n, places, B.no_rows(places)), same_wire(places, 0n, places, B.no_rows(places))) : {G.spread(B.members(places), eL_Tile(places), _, G.lit_first(eL_Tile(places), 0n, nodes, own, _)) == B.power(places, nodes, own) : +List<Bool>}
  %Equal.sym(+List<Bool>, G.lit_first(eL_Tile(places), 0n, nodes, own, B.wire(places, 0n, places, B.no_rows(places))), B.lit_first(places, 0n, nodes, own, B.wire(places, 0n, places, B.no_rows(places))), same_lit_first(places, 0n, nodes, own, B.wire(places, 0n, places, B.no_rows(places)))) : {G.spread(B.members(places), eL_Tile(places), B.wire(places, 0n, places, B.no_rows(places)), _) == B.power(places, nodes, own) : +List<Bool>}
  same_spread(B.members(places), places, B.wire(places, 0n, places, B.no_rows(places)), B.lit_first(places, 0n, nodes, own, B.wire(places, 0n, places, B.no_rows(places))))

def same_belt_facing(+t: Maybe<&2, B.Tile>, +rot: Game.Rot) -> {G.belt_facing(eM_Tile(t), rot) == B.belt_facing(t, rot) : Bool}:
  match t:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Tile{+block_2, +x_3, +y_4, +rot_5, +item_6, +to_7, +links_8}:
          %Equal.sym(Bool, G.is_belt(e_Block(block_2)), B.is_belt(block_2), same_is_belt(block_2)) : {(_ && P.same_rot(rot_5, rot)) == B.belt_facing(Some{B.Tile{block_2, x_3, y_4, rot_5, item_6, to_7, links_8}}, rot) : Bool}
          {==}

def get_Tile(xs: +List<B.Tile>, i: Nat) -> {List.get(&2, G.Tile, eL_Tile(xs), i) == eM_Tile(List.get(&2, B.Tile, xs, i)) : Maybe<&2, G.Tile>}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+k:
      get_Tile(r, k)

def same_tile_at(+places: +List<B.Tile>, +i: Maybe<&2, Nat>) -> {G.tile_at(eL_Tile(places), i) == eM_Tile(B.tile_at(places, i)) : Maybe<&2, G.Tile>}:
  match i:
    case None{}:
      {==}
    case Some{+y_1}:
      get_Tile(places, y_1)

def same_track(+speed: U32, +armored: Bool, +rot: Game.Rot, +front: Maybe<&2, Nat>, +places: +List<B.Tile>) -> {G.track(speed, armored, rot, front, eL_Tile(places)) == e_Part(B.track(speed, armored, rot, front, places)) : G.Part}:
  %Equal.sym(Maybe<&2, G.Tile>, G.tile_at(eL_Tile(places), front), eM_Tile(B.tile_at(places, front)), same_tile_at(places, front)) : {G.Track{speed, armored, rot, front, G.belt_facing(_, rot)} == e_Part(B.track(speed, armored, rot, front, places)) : G.Part}
  %Equal.sym(Bool, G.belt_facing(eM_Tile(B.tile_at(places, front)), rot), B.belt_facing(B.tile_at(places, front), rot), same_belt_facing(B.tile_at(places, front), rot)) : {G.Track{speed, armored, rot, front, _} == e_Part(B.track(speed, armored, rot, front, places)) : G.Part}
  {==}

def same_oven(+t: M.Timing, +on: Bool, +ws: +List<B.Way>) -> {G.oven(t, Rs.silicon_smelter(), on, ws) == e_Part(B.oven(t, on, ws)) : G.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def same_lifter_part(+t: M.Timing, +item: Maybe<&2, M.Item>) -> {G.lifter_part(t, eM_Item(item), Rs.silicon()) == e_Part(B.lifter_part(t, item)) : G.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def same_part_of(+b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +t: B.Tile, +timing: M.Timing, +places: +List<B.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>) -> {G.part_of(e_Block(b), rot, eM_Item(item), e_Tile(t), Rs.silicon(), timing, eL_Tile(places), i, on, ws) == e_Part(B.part_of(b, rot, item, t, timing, places, i, on, ws)) : G.Part}:
  match b:
    case B.Smelter{}:
      same_oven(timing, on, ws)
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      same_track(18790482, False{}, rot, B.pick4(B.four(ws), rot), places)
    case B.Titanium{}:
      same_track(43003360, False{}, rot, B.pick4(B.four(ws), rot), places)
    case B.Armored{}:
      same_track(43003360, True{}, rot, B.pick4(B.four(ws), rot), places)
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      %Equal.sym(Maybe<&2, B.Way>, G.link_way(eL_Tile(places), e_Tile(t)), B.link_way(places, t), same_link_way(places, t)) : {G.Span{False{}, on, _, G.open_sides(eL_Tile(places), i), ws} == e_Part(B.part_of(B.Bridge{}, rot, item, t, timing, places, i, on, ws)) : G.Part}
      %Equal.sym(B.Sides, G.open_sides(eL_Tile(places), i), B.open_sides(places, i), same_open_sides(places, i)) : {G.Span{False{}, on, B.link_way(places, t), _, ws} == e_Part(B.part_of(B.Bridge{}, rot, item, t, timing, places, i, on, ws)) : G.Part}
      {==}
    case B.Phase{}:
      %Equal.sym(Maybe<&2, B.Way>, G.link_way(eL_Tile(places), e_Tile(t)), B.link_way(places, t), same_link_way(places, t)) : {G.Span{True{}, on, _, G.open_sides(eL_Tile(places), i), ws} == e_Part(B.part_of(B.Phase{}, rot, item, t, timing, places, i, on, ws)) : G.Part}
      %Equal.sym(B.Sides, G.open_sides(eL_Tile(places), i), B.open_sides(places, i), same_open_sides(places, i)) : {G.Span{True{}, on, B.link_way(places, t), _, ws} == e_Part(B.part_of(B.Phase{}, rot, item, t, timing, places, i, on, ws)) : G.Part}
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      same_lifter_part(timing, item)
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_rot_of(+t: B.Tile) -> {G.rot_of(e_Tile(t)) == B.rot_of(t) : Game.Rot}:
  match t:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      {==}

def same_set_of(+t: B.Tile) -> {G.set_of(e_Tile(t)) == eM_Item(B.set_of(t)) : Maybe<&2, Nat>}:
  match t:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      {==}

def same_parts(+ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +timing: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) -> {G.parts(eL_Tile(ps), k, Rs.silicon(), eL_Tile(places), timing, on, orders) == eL_Part(B.parts(ps, k, places, timing, on, orders)) : +List<G.Part>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(G.Block, G.block_of(e_Tile(x_1)), e_Block(B.block_of(x_1)), same_block_of(x_1)) : {Con{G.part_of(_, G.rot_of(e_Tile(x_1)), G.set_of(e_Tile(x_1)), e_Tile(x_1), Rs.silicon(), timing, eL_Tile(places), k, B.bool_at(on, k), B.permute(B.row_at(orders, k), G.near(eL_Tile(places), 0n, e_Tile(x_1)))), G.parts(eL_Tile(r_2), 1n+k, Rs.silicon(), eL_Tile(places), timing, on, orders)} == eL_Part(B.parts(Con{x_1, r_2}, k, places, timing, on, orders)) : +List<G.Part>}
      %Equal.sym(Game.Rot, G.rot_of(e_Tile(x_1)), B.rot_of(x_1), same_rot_of(x_1)) : {Con{G.part_of(e_Block(B.block_of(x_1)), _, G.set_of(e_Tile(x_1)), e_Tile(x_1), Rs.silicon(), timing, eL_Tile(places), k, B.bool_at(on, k), B.permute(B.row_at(orders, k), G.near(eL_Tile(places), 0n, e_Tile(x_1)))), G.parts(eL_Tile(r_2), 1n+k, Rs.silicon(), eL_Tile(places), timing, on, orders)} == eL_Part(B.parts(Con{x_1, r_2}, k, places, timing, on, orders)) : +List<G.Part>}
      %Equal.sym(Maybe<&2, Nat>, G.set_of(e_Tile(x_1)), eM_Item(B.set_of(x_1)), same_set_of(x_1)) : {Con{G.part_of(e_Block(B.block_of(x_1)), B.rot_of(x_1), _, e_Tile(x_1), Rs.silicon(), timing, eL_Tile(places), k, B.bool_at(on, k), B.permute(B.row_at(orders, k), G.near(eL_Tile(places), 0n, e_Tile(x_1)))), G.parts(eL_Tile(r_2), 1n+k, Rs.silicon(), eL_Tile(places), timing, on, orders)} == eL_Part(B.parts(Con{x_1, r_2}, k, places, timing, on, orders)) : +List<G.Part>}
      %Equal.sym(+List<B.Way>, G.near(eL_Tile(places), 0n, e_Tile(x_1)), B.near(places, 0n, x_1), same_near(places, 0n, x_1)) : {Con{G.part_of(e_Block(B.block_of(x_1)), B.rot_of(x_1), eM_Item(B.set_of(x_1)), e_Tile(x_1), Rs.silicon(), timing, eL_Tile(places), k, B.bool_at(on, k), B.permute(B.row_at(orders, k), _)), G.parts(eL_Tile(r_2), 1n+k, Rs.silicon(), eL_Tile(places), timing, on, orders)} == eL_Part(B.parts(Con{x_1, r_2}, k, places, timing, on, orders)) : +List<G.Part>}
      %Equal.sym(G.Part, G.part_of(e_Block(B.block_of(x_1)), B.rot_of(x_1), eM_Item(B.set_of(x_1)), e_Tile(x_1), Rs.silicon(), timing, eL_Tile(places), k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(places, 0n, x_1))), e_Part(B.part_of(B.block_of(x_1), B.rot_of(x_1), B.set_of(x_1), x_1, timing, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(places, 0n, x_1)))), same_part_of(B.block_of(x_1), B.rot_of(x_1), B.set_of(x_1), x_1, timing, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(places, 0n, x_1)))) : {Con{_, G.parts(eL_Tile(r_2), 1n+k, Rs.silicon(), eL_Tile(places), timing, on, orders)} == eL_Part(B.parts(Con{x_1, r_2}, k, places, timing, on, orders)) : +List<G.Part>}
      %Equal.sym(+List<G.Part>, G.parts(eL_Tile(r_2), 1n+k, Rs.silicon(), eL_Tile(places), timing, on, orders), eL_Part(B.parts(r_2, 1n+k, places, timing, on, orders)), same_parts(r_2, 1n+k, places, timing, on, orders)) : {Con{e_Part(B.part_of(B.block_of(x_1), B.rot_of(x_1), B.set_of(x_1), x_1, timing, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(places, 0n, x_1)))), _} == eL_Part(B.parts(Con{x_1, r_2}, k, places, timing, on, orders)) : +List<G.Part>}
      {==}

def same_flips_of(+rot: Game.Rot) -> {G.flips_of(rot) == e_Cell(B.flips_of(rot)) : G.Cell}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def same_fresh(+b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +used: +List<Nat>) -> {G.fresh(e_Block(b), rot, Rs.silicon(), ws, used) == e_Cell(B.fresh(b, rot, ws, used)) : G.Cell}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      same_flips_of(rot)
    case B.Inverted{}:
      same_flips_of(rot)
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      same_flips_of(rot)
    case B.Underflow{}:
      same_flips_of(rot)
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_cells(+ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> {G.cells(eL_Tile(ps), k, Rs.silicon(), eL_Tile(places), orders, used) == eL_Cell(B.cells(ps, k, places, orders, used)) : +List<G.Cell>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(G.Block, G.block_of(e_Tile(x_1)), e_Block(B.block_of(x_1)), same_block_of(x_1)) : {Con{G.fresh(_, G.rot_of(e_Tile(x_1)), Rs.silicon(), B.permute(B.row_at(orders, k), G.near(eL_Tile(places), 0n, e_Tile(x_1))), B.row_at(used, k)), G.cells(eL_Tile(r_2), 1n+k, Rs.silicon(), eL_Tile(places), orders, used)} == eL_Cell(B.cells(Con{x_1, r_2}, k, places, orders, used)) : +List<G.Cell>}
      %Equal.sym(Game.Rot, G.rot_of(e_Tile(x_1)), B.rot_of(x_1), same_rot_of(x_1)) : {Con{G.fresh(e_Block(B.block_of(x_1)), _, Rs.silicon(), B.permute(B.row_at(orders, k), G.near(eL_Tile(places), 0n, e_Tile(x_1))), B.row_at(used, k)), G.cells(eL_Tile(r_2), 1n+k, Rs.silicon(), eL_Tile(places), orders, used)} == eL_Cell(B.cells(Con{x_1, r_2}, k, places, orders, used)) : +List<G.Cell>}
      %Equal.sym(+List<B.Way>, G.near(eL_Tile(places), 0n, e_Tile(x_1)), B.near(places, 0n, x_1), same_near(places, 0n, x_1)) : {Con{G.fresh(e_Block(B.block_of(x_1)), B.rot_of(x_1), Rs.silicon(), B.permute(B.row_at(orders, k), _), B.row_at(used, k)), G.cells(eL_Tile(r_2), 1n+k, Rs.silicon(), eL_Tile(places), orders, used)} == eL_Cell(B.cells(Con{x_1, r_2}, k, places, orders, used)) : +List<G.Cell>}
      %Equal.sym(G.Cell, G.fresh(e_Block(B.block_of(x_1)), B.rot_of(x_1), Rs.silicon(), B.permute(B.row_at(orders, k), B.near(places, 0n, x_1)), B.row_at(used, k)), e_Cell(B.fresh(B.block_of(x_1), B.rot_of(x_1), B.permute(B.row_at(orders, k), B.near(places, 0n, x_1)), B.row_at(used, k))), same_fresh(B.block_of(x_1), B.rot_of(x_1), B.permute(B.row_at(orders, k), B.near(places, 0n, x_1)), B.row_at(used, k))) : {Con{_, G.cells(eL_Tile(r_2), 1n+k, Rs.silicon(), eL_Tile(places), orders, used)} == eL_Cell(B.cells(Con{x_1, r_2}, k, places, orders, used)) : +List<G.Cell>}
      %Equal.sym(+List<G.Cell>, G.cells(eL_Tile(r_2), 1n+k, Rs.silicon(), eL_Tile(places), orders, used), eL_Cell(B.cells(r_2, 1n+k, places, orders, used)), same_cells(r_2, 1n+k, places, orders, used)) : {Con{e_Cell(B.fresh(B.block_of(x_1), B.rot_of(x_1), B.permute(B.row_at(orders, k), B.near(places, 0n, x_1)), B.row_at(used, k))), _} == eL_Cell(B.cells(Con{x_1, r_2}, k, places, orders, used)) : +List<G.Cell>}
      {==}

def same_order(+ps: +List<B.Tile>, +k: Nat) -> {G.order(eL_Tile(ps), k) == B.order(ps, k) : +List<Nat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(G.Block, G.block_of(e_Tile(x_1)), e_Block(B.block_of(x_1)), same_block_of(x_1)) : {B.cons_nat(G.updates(_), k, G.order(eL_Tile(r_2), 1n+k)) == B.order(Con{x_1, r_2}, k) : +List<Nat>}
      %Equal.sym(Bool, G.updates(e_Block(B.block_of(x_1))), B.updates(B.block_of(x_1)), same_updates(B.block_of(x_1))) : {B.cons_nat(_, k, G.order(eL_Tile(r_2), 1n+k)) == B.order(Con{x_1, r_2}, k) : +List<Nat>}
      %Equal.sym(+List<Nat>, G.order(eL_Tile(r_2), 1n+k), B.order(r_2, 1n+k), same_order(r_2, 1n+k)) : {B.cons_nat(B.updates(B.block_of(x_1)), k, _) == B.order(Con{x_1, r_2}, k) : +List<Nat>}
      {==}

def same_zeros(+feeds: +List<B.Feed>) -> {G.zeros(eL_Feed(feeds)) == B.zeros(feeds) : +List<Nat>}:
  match feeds:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(+List<Nat>, G.zeros(eL_Feed(r_2)), B.zeros(r_2), same_zeros(r_2)) : {Con{0n, _} == B.zeros(Con{x_1, r_2}) : +List<Nat>}
      {==}

def same_overlap(+p: B.Tile, +q: B.Tile) -> {G.overlap(e_Tile(p), e_Tile(q)) == B.overlap(p, q) : Bool}:
  match p:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      match q:
        case B.Tile{+block_8, +x_9, +y_10, +rot_11, +item_12, +to_13, +links_14}:
          %Equal.sym(Nat, G.size(e_Block(block_8)), B.size(block_8), same_size(block_8)) : {((Nat.is_lt(x_2, Nat.add(x_9, _)) && Nat.is_lt(x_9, Nat.add(x_2, G.size(e_Block(block_1))))) && (Nat.is_lt(y_3, Nat.add(y_10, _)) && Nat.is_lt(y_10, Nat.add(y_3, G.size(e_Block(block_1)))))) == B.overlap(B.Tile{block_1, x_2, y_3, rot_4, item_5, to_6, links_7}, B.Tile{block_8, x_9, y_10, rot_11, item_12, to_13, links_14}) : Bool}
          %Equal.sym(Nat, G.size(e_Block(block_1)), B.size(block_1), same_size(block_1)) : {((Nat.is_lt(x_2, Nat.add(x_9, B.size(block_8))) && Nat.is_lt(x_9, Nat.add(x_2, _))) && (Nat.is_lt(y_3, Nat.add(y_10, B.size(block_8))) && Nat.is_lt(y_10, Nat.add(y_3, _)))) == B.overlap(B.Tile{block_1, x_2, y_3, rot_4, item_5, to_6, links_7}, B.Tile{block_8, x_9, y_10, rot_11, item_12, to_13, links_14}) : Bool}
          {==}

def same_clear_of(+qs: +List<B.Tile>, +p: B.Tile) -> {G.clear_of(eL_Tile(qs), e_Tile(p)) == B.clear_of(qs, p) : Bool}:
  match qs:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Bool, G.overlap(e_Tile(p), e_Tile(x_1)), B.overlap(p, x_1), same_overlap(p, x_1)) : {(Bool.not(_) && G.clear_of(eL_Tile(r_2), e_Tile(p))) == B.clear_of(Con{x_1, r_2}, p) : Bool}
      %Equal.sym(Bool, G.clear_of(eL_Tile(r_2), e_Tile(p)), B.clear_of(r_2, p), same_clear_of(r_2, p)) : {(Bool.not(B.overlap(p, x_1)) && _) == B.clear_of(Con{x_1, r_2}, p) : Bool}
      {==}

def same_apart(+ps: +List<B.Tile>) -> {G.apart(eL_Tile(ps)) == B.apart(ps) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Bool, G.clear_of(eL_Tile(r_2), e_Tile(x_1)), B.clear_of(r_2, x_1), same_clear_of(r_2, x_1)) : {(_ && G.apart(eL_Tile(r_2))) == B.apart(Con{x_1, r_2}) : Bool}
      %Equal.sym(Bool, G.apart(eL_Tile(r_2)), B.apart(r_2), same_apart(r_2)) : {(B.clear_of(r_2, x_1) && _) == B.apart(Con{x_1, r_2}) : Bool}
      {==}

def same_modelled(+b: B.Block) -> {G.modelled(e_Block(b)) == B.modelled(b) : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_unlinked(+b: B.Block, +to: Maybe<&2, Game.Link>) -> {G.unlinked(e_Block(b), to) == B.unlinked(b, to) : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      match to:
        case None{}:
          {==}
        case Some{+y_1}:
          {==}
    case B.Void{}:
      {==}

def same_idle_driver(+t: B.Tile) -> {G.idle_driver(e_Tile(t)) == B.idle_driver(t) : Bool}:
  match t:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      same_unlinked(block_1, to_6)

def same_all_modelled(+ts: +List<B.Tile>) -> {G.all_modelled(eL_Tile(ts)) == B.all_modelled(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(G.Block, G.block_of(e_Tile(x_1)), e_Block(B.block_of(x_1)), same_block_of(x_1)) : {((G.modelled(_) || G.idle_driver(e_Tile(x_1))) && G.all_modelled(eL_Tile(r_2))) == B.all_modelled(Con{x_1, r_2}) : Bool}
      %Equal.sym(Bool, G.modelled(e_Block(B.block_of(x_1))), B.modelled(B.block_of(x_1)), same_modelled(B.block_of(x_1))) : {((_ || G.idle_driver(e_Tile(x_1))) && G.all_modelled(eL_Tile(r_2))) == B.all_modelled(Con{x_1, r_2}) : Bool}
      %Equal.sym(Bool, G.idle_driver(e_Tile(x_1)), B.idle_driver(x_1), same_idle_driver(x_1)) : {((B.modelled(B.block_of(x_1)) || _) && G.all_modelled(eL_Tile(r_2))) == B.all_modelled(Con{x_1, r_2}) : Bool}
      %Equal.sym(Bool, G.all_modelled(eL_Tile(r_2)), B.all_modelled(r_2), same_all_modelled(r_2)) : {((B.modelled(B.block_of(x_1)) || B.idle_driver(x_1)) && _) == B.all_modelled(Con{x_1, r_2}) : Bool}
      {==}

def same_tiles_of(+d: B.Design) -> {G.tiles_of(e_Design(d)) == eL_Tile(B.tiles_of(d)) : +List<G.Tile>}:
  match d:
    case B.Design{+layout_1, +inlets_2, +outlets_3, +grid_4}:
      match layout_1:
        case B.Layout{+width_5, +height_6, +tiles_7}:
          {==}

def same_places_of(+s: B.Site) -> {G.places_of(e_Site(s)) == eL_Tile(B.places_of(s)) : +List<G.Tile>}:
  match s:
    case B.Site{+places_1, +feeds_2, +nodes_3, +own_4}:
      {==}

def same_placed(+d: B.Design) -> {G.placed(e_Design(d)) == B.placed(d) : Bool}:
  %Equal.sym(+List<G.Tile>, G.tiles_of(e_Design(d)), eL_Tile(B.tiles_of(d)), same_tiles_of(d)) : {(G.all_modelled(_) && G.apart(G.places_of(G.site(e_Design(d))))) == B.placed(d) : Bool}
  %Equal.sym(Bool, G.all_modelled(eL_Tile(B.tiles_of(d))), B.all_modelled(B.tiles_of(d)), same_all_modelled(B.tiles_of(d))) : {(_ && G.apart(G.places_of(G.site(e_Design(d))))) == B.placed(d) : Bool}
  %Equal.sym(G.Site, G.site(e_Design(d)), e_Site(B.site(d)), same_site(d)) : {(B.all_modelled(B.tiles_of(d)) && G.apart(G.places_of(_))) == B.placed(d) : Bool}
  %Equal.sym(+List<G.Tile>, G.places_of(e_Site(B.site(d))), eL_Tile(B.places_of(B.site(d))), same_places_of(B.site(d))) : {(B.all_modelled(B.tiles_of(d)) && G.apart(_)) == B.placed(d) : Bool}
  %Equal.sym(Bool, G.apart(eL_Tile(B.places_of(B.site(d)))), B.apart(B.places_of(B.site(d))), same_apart(B.places_of(B.site(d)))) : {(B.all_modelled(B.tiles_of(d)) && _) == B.placed(d) : Bool}
  {==}

def same_rings(+ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>) -> {G.rings(eL_Tile(ps), k, eL_Tile(places), orders) == B.rings(ps, k, places, orders) : +List<B.Ring>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(+List<B.Way>, G.near(eL_Tile(places), 0n, e_Tile(x_1)), B.near(places, 0n, x_1), same_near(places, 0n, x_1)) : {Con{B.Ring{B.permute(B.row_at(orders, k), _)}, G.rings(eL_Tile(r_2), 1n+k, eL_Tile(places), orders)} == B.rings(Con{x_1, r_2}, k, places, orders) : +List<B.Ring>}
      %Equal.sym(+List<B.Ring>, G.rings(eL_Tile(r_2), 1n+k, eL_Tile(places), orders), B.rings(r_2, 1n+k, places, orders), same_rings(r_2, 1n+k, places, orders)) : {Con{B.Ring{B.permute(B.row_at(orders, k), B.near(places, 0n, x_1))}, _} == B.rings(Con{x_1, r_2}, k, places, orders) : +List<B.Ring>}
      {==}

def same_stack_block(+b: B.Block) -> {G.stack_block(e_Block(b)) == B.stack_block(b) : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def same_tray_tile(+t: Maybe<&2, B.Tile>) -> {G.tray_tile(eM_Tile(t)) == B.tray_tile(t) : Bool}:
  match t:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Tile{+block_2, +x_3, +y_4, +rot_5, +item_6, +to_7, +links_8}:
          same_stack_block(block_2)

def same_is_tray(+places: +List<B.Tile>, +k: Maybe<&2, Nat>) -> {G.is_tray(eL_Tile(places), k) == B.is_tray(places, k) : Bool}:
  %Equal.sym(Maybe<&2, G.Tile>, G.tile_at(eL_Tile(places), k), eM_Tile(B.tile_at(places, k)), same_tile_at(places, k)) : {G.tray_tile(_) == B.is_tray(places, k) : Bool}
  same_tray_tile(B.tile_at(places, k))

def same_rot_get(+t: Maybe<&2, B.Tile>) -> {G.rot_get(eM_Tile(t)) == B.rot_get(t) : Game.Rot}:
  match t:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Tile{+block_2, +x_3, +y_4, +rot_5, +item_6, +to_7, +links_8}:
          {==}

def same_rot_at(+places: +List<B.Tile>, +k: Maybe<&2, Nat>) -> {G.rot_at(eL_Tile(places), k) == B.rot_at(places, k) : Game.Rot}:
  %Equal.sym(Maybe<&2, G.Tile>, G.tile_at(eL_Tile(places), k), eM_Tile(B.tile_at(places, k)), same_tile_at(places, k)) : {G.rot_get(_) == B.rot_at(places, k) : Game.Rot}
  same_rot_get(B.tile_at(places, k))

def same_blend_back(+places: +List<B.Tile>, +docks: +List<B.Dock>, +o: Maybe<&2, Nat>, +rot: Game.Rot) -> {G.blend_back(eL_Tile(places), docks, o, rot) == B.blend_back(places, docks, o, rot) : Bool}:
  %Equal.sym(Bool, G.is_tray(eL_Tile(places), o), B.is_tray(places, o), same_is_tray(places, o)) : {(_ && (B.unloads(B.dock_at(docks, o)) || B.turned(G.rot_at(eL_Tile(places), o), rot))) == B.blend_back(places, docks, o, rot) : Bool}
  %Equal.sym(Game.Rot, G.rot_at(eL_Tile(places), o), B.rot_at(places, o), same_rot_at(places, o)) : {(B.is_tray(places, o) && (B.unloads(B.dock_at(docks, o)) || B.turned(_, rot))) == B.blend_back(places, docks, o, rot) : Bool}
  {==}

def same_blend_side(+places: +List<B.Tile>, +docks: +List<B.Dock>, +o: Maybe<&2, Nat>, +side: Game.Rot) -> {G.blend_side(eL_Tile(places), docks, o, side) == B.blend_side(places, docks, o, side) : Bool}:
  %Equal.sym(Bool, G.is_tray(eL_Tile(places), o), B.is_tray(places, o), same_is_tray(places, o)) : {(_ && (Bool.not(B.unloads(B.dock_at(docks, o))) && B.turned(G.rot_at(eL_Tile(places), o), B.back(side)))) == B.blend_side(places, docks, o, side) : Bool}
  %Equal.sym(Game.Rot, G.rot_at(eL_Tile(places), o), B.rot_at(places, o), same_rot_at(places, o)) : {(B.is_tray(places, o) && (Bool.not(B.unloads(B.dock_at(docks, o))) && B.turned(_, B.back(side)))) == B.blend_side(places, docks, o, side) : Bool}
  {==}

def same_faced(+ws: +List<B.Way>, +places: +List<B.Tile>, +placed: Nat) -> {G.faced(ws, eL_Tile(places), placed) == B.faced(ws, places, placed) : Bool}:
  match ws:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Way{+to_3, +dir_4}:
          %Equal.sym(Bool, G.is_tray(eL_Tile(places), Some{to_3}), B.is_tray(places, Some{to_3}), same_is_tray(places, Some{to_3})) : {((Nat.is_lt(to_3, placed) && (_ && B.turned(G.rot_at(eL_Tile(places), Some{to_3}), B.back(dir_4)))) || G.faced(r_2, eL_Tile(places), placed)) == B.faced(Con{B.Way{to_3, dir_4}, r_2}, places, placed) : Bool}
          %Equal.sym(Game.Rot, G.rot_at(eL_Tile(places), Some{to_3}), B.rot_at(places, Some{to_3}), same_rot_at(places, Some{to_3})) : {((Nat.is_lt(to_3, placed) && (B.is_tray(places, Some{to_3}) && B.turned(_, B.back(dir_4)))) || G.faced(r_2, eL_Tile(places), placed)) == B.faced(Con{B.Way{to_3, dir_4}, r_2}, places, placed) : Bool}
          %Equal.sym(Bool, G.faced(r_2, eL_Tile(places), placed), B.faced(r_2, places, placed), same_faced(r_2, places, placed)) : {((Nat.is_lt(to_3, placed) && (B.is_tray(places, Some{to_3}) && B.turned(B.rot_at(places, Some{to_3}), B.back(dir_4)))) || _) == B.faced(Con{B.Way{to_3, dir_4}, r_2}, places, placed) : Bool}
          {==}

def same_new_dock(+places: +List<B.Tile>, +ws: +List<B.Way>, +rot: Game.Rot, +placed: Nat, +docks: +List<B.Dock>) -> {G.new_dock(eL_Tile(places), ws, rot, placed, docks) == B.new_dock(places, ws, rot, placed, docks) : B.Dock}:
  %Equal.sym(Bool, G.blend_side(eL_Tile(places), docks, B.beside(ws, B.right(rot), placed), B.right(rot)), B.blend_side(places, docks, B.beside(ws, B.right(rot), placed), B.right(rot)), same_blend_side(places, docks, B.beside(ws, B.right(rot), placed), B.right(rot))) : {B.choose_dock((Bool.not(_) && Bool.not(G.blend_side(eL_Tile(places), docks, B.beside(ws, B.left(rot), placed), B.left(rot)))), G.is_tray(eL_Tile(places), B.beside(ws, rot, placed)), G.blend_back(eL_Tile(places), docks, B.beside(ws, B.back(rot), placed), rot), ((Bool.not(G.blend_back(eL_Tile(places), docks, B.beside(ws, B.back(rot), placed), rot)) || (G.is_tray(eL_Tile(places), B.beside(ws, B.back(rot), placed)) && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(G.faced(ws, eL_Tile(places), placed)))) == B.new_dock(places, ws, rot, placed, docks) : B.Dock}
  %Equal.sym(Bool, G.blend_side(eL_Tile(places), docks, B.beside(ws, B.left(rot), placed), B.left(rot)), B.blend_side(places, docks, B.beside(ws, B.left(rot), placed), B.left(rot)), same_blend_side(places, docks, B.beside(ws, B.left(rot), placed), B.left(rot))) : {B.choose_dock((Bool.not(B.blend_side(places, docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(_)), G.is_tray(eL_Tile(places), B.beside(ws, rot, placed)), G.blend_back(eL_Tile(places), docks, B.beside(ws, B.back(rot), placed), rot), ((Bool.not(G.blend_back(eL_Tile(places), docks, B.beside(ws, B.back(rot), placed), rot)) || (G.is_tray(eL_Tile(places), B.beside(ws, B.back(rot), placed)) && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(G.faced(ws, eL_Tile(places), placed)))) == B.new_dock(places, ws, rot, placed, docks) : B.Dock}
  %Equal.sym(Bool, G.is_tray(eL_Tile(places), B.beside(ws, rot, placed)), B.is_tray(places, B.beside(ws, rot, placed)), same_is_tray(places, B.beside(ws, rot, placed))) : {B.choose_dock((Bool.not(B.blend_side(places, docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(B.blend_side(places, docks, B.beside(ws, B.left(rot), placed), B.left(rot)))), _, G.blend_back(eL_Tile(places), docks, B.beside(ws, B.back(rot), placed), rot), ((Bool.not(G.blend_back(eL_Tile(places), docks, B.beside(ws, B.back(rot), placed), rot)) || (G.is_tray(eL_Tile(places), B.beside(ws, B.back(rot), placed)) && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(G.faced(ws, eL_Tile(places), placed)))) == B.new_dock(places, ws, rot, placed, docks) : B.Dock}
  %Equal.sym(Bool, G.blend_back(eL_Tile(places), docks, B.beside(ws, B.back(rot), placed), rot), B.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot), same_blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot)) : {B.choose_dock((Bool.not(B.blend_side(places, docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(B.blend_side(places, docks, B.beside(ws, B.left(rot), placed), B.left(rot)))), B.is_tray(places, B.beside(ws, rot, placed)), _, ((Bool.not(_) || (G.is_tray(eL_Tile(places), B.beside(ws, B.back(rot), placed)) && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(G.faced(ws, eL_Tile(places), placed)))) == B.new_dock(places, ws, rot, placed, docks) : B.Dock}
  %Equal.sym(Bool, G.is_tray(eL_Tile(places), B.beside(ws, B.back(rot), placed)), B.is_tray(places, B.beside(ws, B.back(rot), placed)), same_is_tray(places, B.beside(ws, B.back(rot), placed))) : {B.choose_dock((Bool.not(B.blend_side(places, docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(B.blend_side(places, docks, B.beside(ws, B.left(rot), placed), B.left(rot)))), B.is_tray(places, B.beside(ws, rot, placed)), B.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot), ((Bool.not(B.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot)) || (_ && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(G.faced(ws, eL_Tile(places), placed)))) == B.new_dock(places, ws, rot, placed, docks) : B.Dock}
  %Equal.sym(Bool, G.faced(ws, eL_Tile(places), placed), B.faced(ws, places, placed), same_faced(ws, places, placed)) : {B.choose_dock((Bool.not(B.blend_side(places, docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(B.blend_side(places, docks, B.beside(ws, B.left(rot), placed), B.left(rot)))), B.is_tray(places, B.beside(ws, rot, placed)), B.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot), ((Bool.not(B.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot)) || (B.is_tray(places, B.beside(ws, B.back(rot), placed)) && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(_))) == B.new_dock(places, ws, rot, placed, docks) : B.Dock}
  {==}

def same_enter(+tray: Bool, +to: Nat, +places: +List<B.Tile>, +rings: +List<B.Ring>, +placed: Nat, +stack: +List<B.Frame>, +net: B.Net) -> {G.enter(tray, to, eL_Tile(places), rings, placed, stack, net) == B.enter(tray, to, places, rings, placed, stack, net) : B.Walk}:
  match tray:
    case True{}:
      %Equal.sym(Game.Rot, G.rot_at(eL_Tile(places), Some{to}), B.rot_at(places, Some{to}), same_rot_at(places, Some{to})) : {B.entered(Bool.not(B.same_docks(G.new_dock(eL_Tile(places), B.ring_at(rings, to), _, placed, B.docks_of(net)), B.dock_at(B.docks_of(net), Some{to}))), to, G.new_dock(eL_Tile(places), B.ring_at(rings, to), _, placed, B.docks_of(net)), B.ring_at(rings, to), stack, net) == B.enter(True{}, to, places, rings, placed, stack, net) : B.Walk}
      %Equal.sym(B.Dock, G.new_dock(eL_Tile(places), B.ring_at(rings, to), B.rot_at(places, Some{to}), placed, B.docks_of(net)), B.new_dock(places, B.ring_at(rings, to), B.rot_at(places, Some{to}), placed, B.docks_of(net)), same_new_dock(places, B.ring_at(rings, to), B.rot_at(places, Some{to}), placed, B.docks_of(net))) : {B.entered(Bool.not(B.same_docks(_, B.dock_at(B.docks_of(net), Some{to}))), to, _, B.ring_at(rings, to), stack, net) == B.enter(True{}, to, places, rings, placed, stack, net) : B.Walk}
      {==}
    case False{}:
      {==}

def same_call_on(+ok: Bool, +to: Nat, +places: +List<B.Tile>, +rings: +List<B.Ring>, +placed: Nat, +stack: +List<B.Frame>, +net: B.Net) -> {G.call_on(ok, to, eL_Tile(places), rings, placed, stack, net) == B.call_on(ok, to, places, rings, placed, stack, net) : B.Walk}:
  match ok:
    case True{}:
      same_enter(True{}, to, places, rings, placed, stack, net)
    case False{}:
      {==}

def same_told(+to: Nat, +places: +List<B.Tile>, +placed: Nat, +net: B.Net) -> {G.told(to, eL_Tile(places), placed, net) == B.told(to, places, placed, net) : Bool}:
  %Equal.sym(Bool, G.is_tray(eL_Tile(places), Some{to}), B.is_tray(places, Some{to}), same_is_tray(places, Some{to})) : {(Nat.is_lt(to, placed) && (_ && Bool.not((B.bool_at(B.busy_of(net), to) && Bool.not(B.unloads(B.dock_at(B.docks_of(net), Some{to}))))))) == B.told(to, places, placed, net) : Bool}
  {==}

def same_walk(+fuel: Nat, +stack: +List<B.Frame>, +places: +List<B.Tile>, +rings: +List<B.Ring>, +placed: Nat, +net: B.Net) -> {G.walk(fuel, stack, eL_Tile(places), rings, placed, net) == B.walk(fuel, stack, places, rings, placed, net) : B.Net}:
  match fuel:
    case 0n:
      match stack:
        case Nil{}:
          {==}
        case Con{+x_1, +r_2}:
          {==}
    case 1n++n_3:
      match stack:
        case Nil{}:
          {==}
        case Con{+x_4, +r_5}:
          match x_4:
            case B.Frame{+at_6, +todo_7}:
              match todo_7:
                case Nil{}:
                  same_walk(n_3, r_5, places, rings, placed, B.set_busy(net, at_6, False{}))
                case Con{+x_8, +r_9}:
                  match x_8:
                    case B.Way{+to_10, +dir_11}:
                      %Equal.sym(Bool, G.told(to_10, eL_Tile(places), placed, net), B.told(to_10, places, placed, net), same_told(to_10, places, placed, net)) : {G.walk(n_3, B.stack_of(G.call_on(_, to_10, eL_Tile(places), rings, placed, Con{B.Frame{at_6, r_9}, r_5}, net)), eL_Tile(places), rings, placed, B.net_of(G.call_on(_, to_10, eL_Tile(places), rings, placed, Con{B.Frame{at_6, r_9}, r_5}, net))) == B.walk(1n+n_3, Con{B.Frame{at_6, Con{B.Way{to_10, dir_11}, r_9}}, r_5}, places, rings, placed, net) : B.Net}
                      %Equal.sym(B.Walk, G.call_on(B.told(to_10, places, placed, net), to_10, eL_Tile(places), rings, placed, Con{B.Frame{at_6, r_9}, r_5}, net), B.call_on(B.told(to_10, places, placed, net), to_10, places, rings, placed, Con{B.Frame{at_6, r_9}, r_5}, net), same_call_on(B.told(to_10, places, placed, net), to_10, places, rings, placed, Con{B.Frame{at_6, r_9}, r_5}, net)) : {G.walk(n_3, B.stack_of(_), eL_Tile(places), rings, placed, B.net_of(_)) == B.walk(1n+n_3, Con{B.Frame{at_6, Con{B.Way{to_10, dir_11}, r_9}}, r_5}, places, rings, placed, net) : B.Net}
                      same_walk(n_3, B.stack_of(B.call_on(B.told(to_10, places, placed, net), to_10, places, rings, placed, Con{B.Frame{at_6, r_9}, r_5}, net)), places, rings, placed, B.net_of(B.call_on(B.told(to_10, places, placed, net), to_10, places, rings, placed, Con{B.Frame{at_6, r_9}, r_5}, net)))

def same_lay(+ps: +List<B.Tile>, +i: Nat, +places: +List<B.Tile>, +rings: +List<B.Ring>, +fuel: Nat, +net: B.Net) -> {G.lay(eL_Tile(ps), i, eL_Tile(places), rings, fuel, net) == B.lay(ps, i, places, rings, fuel, net) : B.Net}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(B.Net, G.walk(fuel, Con{B.Frame{i, Con{B.Way{i, Game.East{}}, B.ring_at(rings, i)}}, Nil{}}, eL_Tile(places), rings, 1n+i, net), B.walk(fuel, Con{B.Frame{i, Con{B.Way{i, Game.East{}}, B.ring_at(rings, i)}}, Nil{}}, places, rings, 1n+i, net), same_walk(fuel, Con{B.Frame{i, Con{B.Way{i, Game.East{}}, B.ring_at(rings, i)}}, Nil{}}, places, rings, 1n+i, net)) : {G.lay(eL_Tile(r_2), 1n+i, eL_Tile(places), rings, fuel, _) == B.lay(Con{x_1, r_2}, i, places, rings, fuel, net) : B.Net}
      same_lay(r_2, 1n+i, places, rings, fuel, B.walk(fuel, Con{B.Frame{i, Con{B.Way{i, Game.East{}}, B.ring_at(rings, i)}}, Nil{}}, places, rings, 1n+i, net))

def same_has_tray(+ps: +List<B.Tile>) -> {G.has_tray(eL_Tile(ps)) == B.has_tray(ps) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Bool, G.tray_tile(Some{e_Tile(x_1)}), B.tray_tile(Some{x_1}), same_tray_tile(Some{x_1})) : {(_ || G.has_tray(eL_Tile(r_2))) == B.has_tray(Con{x_1, r_2}) : Bool}
      %Equal.sym(Bool, G.has_tray(eL_Tile(r_2)), B.has_tray(r_2), same_has_tray(r_2)) : {(B.tray_tile(Some{x_1}) || _) == B.has_tray(Con{x_1, r_2}) : Bool}
      {==}

def same_hauls(+ps: +List<B.Tile>) -> {G.hauls(eL_Tile(ps)) == B.hauls(ps) : +List<B.Dock>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(+List<B.Dock>, G.hauls(eL_Tile(r_2)), B.hauls(r_2), same_hauls(r_2)) : {Con{B.Hauls{}, _} == B.hauls(Con{x_1, r_2}) : +List<B.Dock>}
      {==}

def same_idle(+ps: +List<B.Tile>) -> {G.idle(eL_Tile(ps)) == B.idle(ps) : +List<Bool>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(+List<Bool>, G.idle(eL_Tile(r_2)), B.idle(r_2), same_idle(r_2)) : {Con{False{}, _} == B.idle(Con{x_1, r_2}) : +List<Bool>}
      {==}

def same_docked(+any: Bool, +places: +List<B.Tile>, +orders: +List<B.Row>) -> {G.docked(any, eL_Tile(places), orders) == B.docked(any, places, orders) : B.Net}:
  match any:
    case True{}:
      %Equal.sym(+List<B.Ring>, G.rings(eL_Tile(places), 0n, eL_Tile(places), orders), B.rings(places, 0n, places, orders), same_rings(places, 0n, places, orders)) : {G.lay(eL_Tile(places), 0n, eL_Tile(places), _, Nat.mul(64n, 1n+G.tlen(eL_Tile(places))), B.Net{G.hauls(eL_Tile(places)), G.idle(eL_Tile(places)), False{}}) == B.docked(True{}, places, orders) : B.Net}
      %Equal.sym(Nat, G.tlen(eL_Tile(places)), B.tlen(places), same_tlen(places)) : {G.lay(eL_Tile(places), 0n, eL_Tile(places), B.rings(places, 0n, places, orders), Nat.mul(64n, 1n+(_)), B.Net{G.hauls(eL_Tile(places)), G.idle(eL_Tile(places)), False{}}) == B.docked(True{}, places, orders) : B.Net}
      %Equal.sym(+List<B.Dock>, G.hauls(eL_Tile(places)), B.hauls(places), same_hauls(places)) : {G.lay(eL_Tile(places), 0n, eL_Tile(places), B.rings(places, 0n, places, orders), Nat.mul(64n, 1n+B.tlen(places)), B.Net{_, G.idle(eL_Tile(places)), False{}}) == B.docked(True{}, places, orders) : B.Net}
      %Equal.sym(+List<Bool>, G.idle(eL_Tile(places)), B.idle(places), same_idle(places)) : {G.lay(eL_Tile(places), 0n, eL_Tile(places), B.rings(places, 0n, places, orders), Nat.mul(64n, 1n+B.tlen(places)), B.Net{B.hauls(places), _, False{}}) == B.docked(True{}, places, orders) : B.Net}
      same_lay(places, 0n, places, B.rings(places, 0n, places, orders), Nat.mul(64n, 1n+B.tlen(places)), B.Net{B.hauls(places), B.idle(places), False{}})
    case False{}:
      {==}

def same_docks(+places: +List<B.Tile>, +orders: +List<B.Row>) -> {G.docks(eL_Tile(places), orders) == B.docks(places, orders) : B.Net}:
  %Equal.sym(Bool, G.has_tray(eL_Tile(places)), B.has_tray(places), same_has_tray(places)) : {G.docked(_, eL_Tile(places), orders) == B.docks(places, orders) : B.Net}
  same_docked(B.has_tray(places), places, orders)

def same_stacked(+tray: Bool, +p: B.Part, +dock: B.Dock, +front: Maybe<&2, Nat>, +ws: +List<B.Way>) -> {G.stacked(tray, e_Part(p), dock, front, ws) == e_Part(B.stacked(tray, p, dock, front, ws)) : G.Part}:
  match tray:
    case True{}:
      {==}
    case False{}:
      {==}

def same_stacks(+ps: +List<B.Part>, +k: Nat, +places: +List<B.Tile>, +rings: +List<B.Ring>, +ds: +List<B.Dock>) -> {G.stacks(eL_Part(ps), k, eL_Tile(places), rings, ds) == eL_Part(B.stacks(ps, k, places, rings, ds)) : +List<G.Part>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Bool, G.is_tray(eL_Tile(places), Some{k}), B.is_tray(places, Some{k}), same_is_tray(places, Some{k})) : {Con{G.stacked(_, e_Part(x_1), B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), G.rot_at(eL_Tile(places), Some{k})), B.ring_at(rings, k)), G.stacks(eL_Part(r_2), 1n+k, eL_Tile(places), rings, ds)} == eL_Part(B.stacks(Con{x_1, r_2}, k, places, rings, ds)) : +List<G.Part>}
      %Equal.sym(Game.Rot, G.rot_at(eL_Tile(places), Some{k}), B.rot_at(places, Some{k}), same_rot_at(places, Some{k})) : {Con{G.stacked(B.is_tray(places, Some{k}), e_Part(x_1), B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), _), B.ring_at(rings, k)), G.stacks(eL_Part(r_2), 1n+k, eL_Tile(places), rings, ds)} == eL_Part(B.stacks(Con{x_1, r_2}, k, places, rings, ds)) : +List<G.Part>}
      %Equal.sym(G.Part, G.stacked(B.is_tray(places, Some{k}), e_Part(x_1), B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), B.rot_at(places, Some{k})), B.ring_at(rings, k)), e_Part(B.stacked(B.is_tray(places, Some{k}), x_1, B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), B.rot_at(places, Some{k})), B.ring_at(rings, k))), same_stacked(B.is_tray(places, Some{k}), x_1, B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), B.rot_at(places, Some{k})), B.ring_at(rings, k))) : {Con{_, G.stacks(eL_Part(r_2), 1n+k, eL_Tile(places), rings, ds)} == eL_Part(B.stacks(Con{x_1, r_2}, k, places, rings, ds)) : +List<G.Part>}
      %Equal.sym(+List<G.Part>, G.stacks(eL_Part(r_2), 1n+k, eL_Tile(places), rings, ds), eL_Part(B.stacks(r_2, 1n+k, places, rings, ds)), same_stacks(r_2, 1n+k, places, rings, ds)) : {Con{e_Part(B.stacked(B.is_tray(places, Some{k}), x_1, B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), B.rot_at(places, Some{k})), B.ring_at(rings, k))), _} == eL_Part(B.stacks(Con{x_1, r_2}, k, places, rings, ds)) : +List<G.Part>}
      {==}

def same_trays(+any: Bool, +ps: +List<B.Part>, +places: +List<B.Tile>, +orders: +List<B.Row>) -> {G.trays(any, eL_Part(ps), eL_Tile(places), orders) == eL_Part(B.trays(any, ps, places, orders)) : +List<G.Part>}:
  match any:
    case True{}:
      %Equal.sym(+List<B.Ring>, G.rings(eL_Tile(places), 0n, eL_Tile(places), orders), B.rings(places, 0n, places, orders), same_rings(places, 0n, places, orders)) : {G.stacks(eL_Part(ps), 0n, eL_Tile(places), _, B.docks_of(G.docks(eL_Tile(places), orders))) == eL_Part(B.trays(True{}, ps, places, orders)) : +List<G.Part>}
      %Equal.sym(B.Net, G.docks(eL_Tile(places), orders), B.docks(places, orders), same_docks(places, orders)) : {G.stacks(eL_Part(ps), 0n, eL_Tile(places), B.rings(places, 0n, places, orders), B.docks_of(_)) == eL_Part(B.trays(True{}, ps, places, orders)) : +List<G.Part>}
      same_stacks(ps, 0n, places, B.rings(places, 0n, places, orders), B.docks_of(B.docks(places, orders)))
    case False{}:
      {==}

def same_plant_of(+s: B.Site, +timing: M.Timing, +luck: B.Luck) -> {G.plant_of(Rs.silicon(), e_Site(s), timing, luck) == e_Plant(B.plant_of(s, timing, luck)) : G.Plant}:
  match s:
    case B.Site{+places_1, +feeds_2, +nodes_3, +own_4}:
      match luck:
        case B.Luck{+orders_5, +used_6}:
          %Equal.sym(Bool, G.has_tray(eL_Tile(places_1)), B.has_tray(places_1), same_has_tray(places_1)) : {G.Plant{G.trays(_, G.parts(eL_Tile(places_1), 0n, Rs.silicon(), eL_Tile(places_1), timing, G.power(eL_Tile(places_1), nodes_3, own_4), orders_5), eL_Tile(places_1), orders_5), eL_Feed(feeds_2), 0n} == e_Plant(B.plant_of(B.Site{places_1, feeds_2, nodes_3, own_4}, timing, B.Luck{orders_5, used_6})) : G.Plant}
          %Equal.sym(+List<Bool>, G.power(eL_Tile(places_1), nodes_3, own_4), B.power(places_1, nodes_3, own_4), same_power(places_1, nodes_3, own_4)) : {G.Plant{G.trays(B.has_tray(places_1), G.parts(eL_Tile(places_1), 0n, Rs.silicon(), eL_Tile(places_1), timing, _, orders_5), eL_Tile(places_1), orders_5), eL_Feed(feeds_2), 0n} == e_Plant(B.plant_of(B.Site{places_1, feeds_2, nodes_3, own_4}, timing, B.Luck{orders_5, used_6})) : G.Plant}
          %Equal.sym(+List<G.Part>, G.parts(eL_Tile(places_1), 0n, Rs.silicon(), eL_Tile(places_1), timing, B.power(places_1, nodes_3, own_4), orders_5), eL_Part(B.parts(places_1, 0n, places_1, timing, B.power(places_1, nodes_3, own_4), orders_5)), same_parts(places_1, 0n, places_1, timing, B.power(places_1, nodes_3, own_4), orders_5)) : {G.Plant{G.trays(B.has_tray(places_1), _, eL_Tile(places_1), orders_5), eL_Feed(feeds_2), 0n} == e_Plant(B.plant_of(B.Site{places_1, feeds_2, nodes_3, own_4}, timing, B.Luck{orders_5, used_6})) : G.Plant}
          %Equal.sym(+List<G.Part>, G.trays(B.has_tray(places_1), eL_Part(B.parts(places_1, 0n, places_1, timing, B.power(places_1, nodes_3, own_4), orders_5)), eL_Tile(places_1), orders_5), eL_Part(B.trays(B.has_tray(places_1), B.parts(places_1, 0n, places_1, timing, B.power(places_1, nodes_3, own_4), orders_5), places_1, orders_5)), same_trays(B.has_tray(places_1), B.parts(places_1, 0n, places_1, timing, B.power(places_1, nodes_3, own_4), orders_5), places_1, orders_5)) : {G.Plant{_, eL_Feed(feeds_2), 0n} == e_Plant(B.plant_of(B.Site{places_1, feeds_2, nodes_3, own_4}, timing, B.Luck{orders_5, used_6})) : G.Plant}
          {==}

def same_dock_short(+s: B.Site, +l: B.Luck) -> {G.dock_short(e_Site(s), l) == B.dock_short(s, l) : Bool}:
  %Equal.sym(+List<G.Tile>, G.places_of(e_Site(s)), eL_Tile(B.places_of(s)), same_places_of(s)) : {B.short_of(G.docks(_, B.orders_of(l))) == B.dock_short(s, l) : Bool}
  %Equal.sym(B.Net, G.docks(eL_Tile(B.places_of(s)), B.orders_of(l)), B.docks(B.places_of(s), B.orders_of(l)), same_docks(B.places_of(s), B.orders_of(l))) : {B.short_of(_) == B.dock_short(s, l) : Bool}
  {==}

def e_Job(x: B.Job) -> G.Job:
  match x:
    case B.Job{design, timing, luck}:
      G.Job{Rs.silicon(), e_Design(design), timing, luck}

def same_compile(+j: B.Job) -> {G.compile(e_Job(j)) == e_Plant(B.compile(j)) : G.Plant}:
  match j:
    case B.Job{+design_1, +timing_2, +luck_3}:
      %Equal.sym(G.Site, G.site(e_Design(design_1)), e_Site(B.site(design_1)), same_site(design_1)) : {G.plant_of(Rs.silicon(), _, timing_2, luck_3) == e_Plant(B.compile(B.Job{design_1, timing_2, luck_3})) : G.Plant}
      same_plant_of(B.site(design_1), timing_2, luck_3)

def same_start(+s: B.Site, +luck: B.Luck, +fault: Bool) -> {G.start(Rs.silicon(), e_Site(s), luck, fault) == e_State(B.start(s, luck, fault)) : G.State}:
  match s:
    case B.Site{+places_1, +feeds_2, +nodes_3, +own_4}:
      match luck:
        case B.Luck{+orders_5, +used_6}:
          %Equal.sym(+List<G.Cell>, G.cells(eL_Tile(places_1), 0n, Rs.silicon(), eL_Tile(places_1), orders_5, used_6), eL_Cell(B.cells(places_1, 0n, places_1, orders_5, used_6)), same_cells(places_1, 0n, places_1, orders_5, used_6)) : {G.State{_, G.order(eL_Tile(places_1), 0n), G.zeros(eL_Feed(feeds_2)), 0n, False{}, fault} == e_State(B.start(B.Site{places_1, feeds_2, nodes_3, own_4}, B.Luck{orders_5, used_6}, fault)) : G.State}
          %Equal.sym(+List<Nat>, G.order(eL_Tile(places_1), 0n), B.order(places_1, 0n), same_order(places_1, 0n)) : {G.State{eL_Cell(B.cells(places_1, 0n, places_1, orders_5, used_6)), _, G.zeros(eL_Feed(feeds_2)), 0n, False{}, fault} == e_State(B.start(B.Site{places_1, feeds_2, nodes_3, own_4}, B.Luck{orders_5, used_6}, fault)) : G.State}
          %Equal.sym(+List<Nat>, G.zeros(eL_Feed(feeds_2)), B.zeros(feeds_2), same_zeros(feeds_2)) : {G.State{eL_Cell(B.cells(places_1, 0n, places_1, orders_5, used_6)), B.order(places_1, 0n), _, 0n, False{}, fault} == e_State(B.start(B.Site{places_1, feeds_2, nodes_3, own_4}, B.Luck{orders_5, used_6}, fault)) : G.State}
          {==}

def same_design_of(+j: B.Job) -> {G.design_of(e_Job(j)) == e_Design(B.design_of(j)) : G.Design}:
  match j:
    case B.Job{+design_1, +timing_2, +luck_3}:
      {==}

def same_luck_of(+j: B.Job) -> {G.luck_of(e_Job(j)) == B.luck_of(j) : B.Luck}:
  match j:
    case B.Job{+design_1, +timing_2, +luck_3}:
      {==}

def e_Live(x: B.Live) -> G.Live:
  match x:
    case B.Live{plant, state}:
      G.Live{e_Plant(plant), e_State(state)}

def same_init(+j: B.Job) -> {G.init(e_Job(j)) == e_Live(B.init(j)) : G.Live}:
  match j:
    case B.Job{+design_1, +timing_2, +luck_3}:
      %Equal.sym(G.Plant, G.compile(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3}), e_Plant(B.compile(B.Job{design_1, timing_2, luck_3})), same_compile(B.Job{design_1, timing_2, luck_3})) : {G.Live{_, G.start(Rs.silicon(), G.site(G.design_of(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3})), G.luck_of(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3}), (Bool.not(G.placed(G.design_of(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3}))) || G.dock_short(G.site(G.design_of(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3})), G.luck_of(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3}))))} == e_Live(B.init(B.Job{design_1, timing_2, luck_3})) : G.Live}
      %Equal.sym(G.Design, G.design_of(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3}), e_Design(B.design_of(B.Job{design_1, timing_2, luck_3})), same_design_of(B.Job{design_1, timing_2, luck_3})) : {G.Live{e_Plant(B.compile(B.Job{design_1, timing_2, luck_3})), G.start(Rs.silicon(), G.site(_), G.luck_of(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3}), (Bool.not(G.placed(_)) || G.dock_short(G.site(_), G.luck_of(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3}))))} == e_Live(B.init(B.Job{design_1, timing_2, luck_3})) : G.Live}
      %Equal.sym(G.Site, G.site(e_Design(B.design_of(B.Job{design_1, timing_2, luck_3}))), e_Site(B.site(B.design_of(B.Job{design_1, timing_2, luck_3}))), same_site(B.design_of(B.Job{design_1, timing_2, luck_3}))) : {G.Live{e_Plant(B.compile(B.Job{design_1, timing_2, luck_3})), G.start(Rs.silicon(), _, G.luck_of(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3}), (Bool.not(G.placed(e_Design(B.design_of(B.Job{design_1, timing_2, luck_3})))) || G.dock_short(_, G.luck_of(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3}))))} == e_Live(B.init(B.Job{design_1, timing_2, luck_3})) : G.Live}
      %Equal.sym(B.Luck, G.luck_of(G.Job{Rs.silicon(), e_Design(design_1), timing_2, luck_3}), B.luck_of(B.Job{design_1, timing_2, luck_3}), same_luck_of(B.Job{design_1, timing_2, luck_3})) : {G.Live{e_Plant(B.compile(B.Job{design_1, timing_2, luck_3})), G.start(Rs.silicon(), e_Site(B.site(B.design_of(B.Job{design_1, timing_2, luck_3}))), _, (Bool.not(G.placed(e_Design(B.design_of(B.Job{design_1, timing_2, luck_3})))) || G.dock_short(e_Site(B.site(B.design_of(B.Job{design_1, timing_2, luck_3}))), _)))} == e_Live(B.init(B.Job{design_1, timing_2, luck_3})) : G.Live}
      %Equal.sym(Bool, G.placed(e_Design(B.design_of(B.Job{design_1, timing_2, luck_3}))), B.placed(B.design_of(B.Job{design_1, timing_2, luck_3})), same_placed(B.design_of(B.Job{design_1, timing_2, luck_3}))) : {G.Live{e_Plant(B.compile(B.Job{design_1, timing_2, luck_3})), G.start(Rs.silicon(), e_Site(B.site(B.design_of(B.Job{design_1, timing_2, luck_3}))), B.luck_of(B.Job{design_1, timing_2, luck_3}), (Bool.not(_) || G.dock_short(e_Site(B.site(B.design_of(B.Job{design_1, timing_2, luck_3}))), B.luck_of(B.Job{design_1, timing_2, luck_3}))))} == e_Live(B.init(B.Job{design_1, timing_2, luck_3})) : G.Live}
      %Equal.sym(Bool, G.dock_short(e_Site(B.site(B.design_of(B.Job{design_1, timing_2, luck_3}))), B.luck_of(B.Job{design_1, timing_2, luck_3})), B.dock_short(B.site(B.design_of(B.Job{design_1, timing_2, luck_3})), B.luck_of(B.Job{design_1, timing_2, luck_3})), same_dock_short(B.site(B.design_of(B.Job{design_1, timing_2, luck_3})), B.luck_of(B.Job{design_1, timing_2, luck_3}))) : {G.Live{e_Plant(B.compile(B.Job{design_1, timing_2, luck_3})), G.start(Rs.silicon(), e_Site(B.site(B.design_of(B.Job{design_1, timing_2, luck_3}))), B.luck_of(B.Job{design_1, timing_2, luck_3}), (Bool.not(B.placed(B.design_of(B.Job{design_1, timing_2, luck_3}))) || _))} == e_Live(B.init(B.Job{design_1, timing_2, luck_3})) : G.Live}
      %Equal.sym(G.State, G.start(Rs.silicon(), e_Site(B.site(B.design_of(B.Job{design_1, timing_2, luck_3}))), B.luck_of(B.Job{design_1, timing_2, luck_3}), (Bool.not(B.placed(B.design_of(B.Job{design_1, timing_2, luck_3}))) || B.dock_short(B.site(B.design_of(B.Job{design_1, timing_2, luck_3})), B.luck_of(B.Job{design_1, timing_2, luck_3})))), e_State(B.start(B.site(B.design_of(B.Job{design_1, timing_2, luck_3})), B.luck_of(B.Job{design_1, timing_2, luck_3}), (Bool.not(B.placed(B.design_of(B.Job{design_1, timing_2, luck_3}))) || B.dock_short(B.site(B.design_of(B.Job{design_1, timing_2, luck_3})), B.luck_of(B.Job{design_1, timing_2, luck_3}))))), same_start(B.site(B.design_of(B.Job{design_1, timing_2, luck_3})), B.luck_of(B.Job{design_1, timing_2, luck_3}), (Bool.not(B.placed(B.design_of(B.Job{design_1, timing_2, luck_3}))) || B.dock_short(B.site(B.design_of(B.Job{design_1, timing_2, luck_3})), B.luck_of(B.Job{design_1, timing_2, luck_3}))))) : {G.Live{e_Plant(B.compile(B.Job{design_1, timing_2, luck_3})), _} == e_Live(B.init(B.Job{design_1, timing_2, luck_3})) : G.Live}
      {==}

def same_after(+m: B.Plant, +r: B.After) -> {G.after(e_Plant(m), e_After(r)) == e_Live(B.after(m, r)) : G.Live}:
  match r:
    case B.After{+state_1, +report_2}:
      {==}

def same_step(+x: B.Live) -> {G.step(e_Live(x)) == e_Live(B.step(x)) : G.Live}:
  match x:
    case B.Live{+plant_1, +state_2}:
      %Equal.sym(G.After, G.tick(e_Plant(plant_1), e_State(state_2)), e_After(B.tick(plant_1, state_2)), same_tick(plant_1, state_2)) : {G.after(e_Plant(plant_1), _) == e_Live(B.step(B.Live{plant_1, state_2})) : G.Live}
      same_after(plant_1, B.tick(plant_1, state_2))
