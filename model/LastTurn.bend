import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A print runs the same after a quarter turn (east to south, north to east, west to north, south to west), so one run counts for both.
# e_X turns every direction in a value of type X, same_f says that f commutes with it; turn_run at the end is about a run. A block sees only
# straight on, back, left and right. The one exception is a junction, which serves its four sides in a fixed order: flat says there is none.
# Written by explore/rest/turn/make.py.

def no_cross(x: B.Part) -> Bool:
  match x:
    case B.Cross{near}:
      False{}
    case B.Track{a0, a1, a2, a3, a4}:
      True{}
    case B.Oven{a0, a1, a2, a3}:
      True{}
    case B.Hub{a0}:
      True{}
    case B.Span{a0, a1, a2, a3, a4}:
      True{}
    case B.Gate{a0, a1, a2}:
      True{}
    case B.Lifter{a0, a1, a2}:
      True{}
    case B.Stack{a0, a1, a2}:
      True{}
    case B.Sink{}:
      True{}
    case B.Fixed{}:
      True{}

def got_ok(m: Maybe<&2, B.Part>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{x}:
      no_cross(x)

# There is no junction.
def flat(xs: +List<B.Part>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      no_cross(x) && flat(r)

def flat_plant(m: B.Plant) -> Bool:
  match m:
    case B.Plant{parts, feeds}:
      flat(parts)

def flat_live(x: B.Live) -> Bool:
  match x:
    case B.Live{m, s}:
      flat_plant(m)

def ok_get(xs: +List<B.Part>, k: Nat, h: M.Yes(flat(xs))) -> M.Yes(got_ok(List.get(&2, B.Part, xs, k))):
  match xs k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+p:
      {==}
    case Con{+x, +r} 0n:
      M.left(no_cross(x), flat(r), h)
    case Con{+x, +r} 1n+p:
      ok_get(r, p, M.right(no_cross(x), flat(r), h))

def ok_at(+parts: +List<B.Part>, me: Maybe<&2, Nat>, h: M.Yes(flat(parts))) -> M.Yes(got_ok(B.part_at(parts, me))):
  match me:
    case None{}:
      {==}
    case Some{k}:
      ok_get(parts, k, h)

def e_Rot(x: Game.Rot) -> Game.Rot:
  match x:
    case Game.East{}:
      Game.South{}
    case Game.North{}:
      Game.East{}
    case Game.West{}:
      Game.North{}
    case Game.South{}:
      Game.West{}

def same_same_rot(a: Game.Rot, b: Game.Rot) -> {P.same_rot(e_Rot(a), e_Rot(b)) == P.same_rot(a, b) : Bool}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      {==}
    case Game.East{} Game.West{}:
      {==}
    case Game.East{} Game.South{}:
      {==}
    case Game.North{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      {==}
    case Game.North{} Game.South{}:
      {==}
    case Game.West{} Game.East{}:
      {==}
    case Game.West{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      {==}
    case Game.South{} Game.East{}:
      {==}
    case Game.South{} Game.North{}:
      {==}
    case Game.South{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}

def same_meet(+k: Nat, moving: Game.Rot, facing: Game.Rot) -> {M.meet(k, e_Rot(moving), e_Rot(facing)) == M.meet(k, moving, facing) : M.Exit}:
  match moving facing:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      {==}
    case Game.East{} Game.West{}:
      {==}
    case Game.East{} Game.South{}:
      {==}
    case Game.North{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      {==}
    case Game.North{} Game.South{}:
      {==}
    case Game.West{} Game.East{}:
      {==}
    case Game.West{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      {==}
    case Game.South{} Game.East{}:
      {==}
    case Game.South{} Game.North{}:
      {==}
    case Game.South{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}

def same_left(+r: Game.Rot) -> {B.left(e_Rot(r)) == e_Rot(B.left(r)) : Game.Rot}:
  match r:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def same_back(+r: Game.Rot) -> {B.back(e_Rot(r)) == e_Rot(B.back(r)) : Game.Rot}:
  %Equal.sym(Game.Rot, B.left(e_Rot(r)), e_Rot(B.left(r)), same_left(r)) : {B.left(_) == e_Rot(B.back(r)) : Game.Rot}
  same_left(B.left(r))

def same_right(+r: Game.Rot) -> {B.right(e_Rot(r)) == e_Rot(B.right(r)) : Game.Rot}:
  %Equal.sym(Game.Rot, B.left(e_Rot(r)), e_Rot(B.left(r)), same_left(r)) : {B.left(B.left(_)) == e_Rot(B.right(r)) : Game.Rot}
  %Equal.sym(Game.Rot, B.left(e_Rot(B.left(r))), e_Rot(B.left(B.left(r))), same_left(B.left(r))) : {B.left(_) == e_Rot(B.right(r)) : Game.Rot}
  same_left(B.left(B.left(r)))

def e_Partner(x: B.Partner) -> B.Partner:
  match x:
    case B.Partner{to, dir, used}:
      B.Partner{to, e_Rot(dir), used}

def eL_Partner(xs: +List<B.Partner>) -> +List<B.Partner>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Partner(x) <> eL_Partner(r)

def e_Cell(x: B.Cell) -> B.Cell:
  match x:
    case B.Belt{load, low, nap}:
      B.Belt{load, low, nap}
    case B.Smelt{coal, sand, made, progress, turn}:
      B.Smelt{coal, sand, made, progress, turn}
    case B.Held{item, from, gate, age, sand, coal, silicon}:
      B.Held{item, from, gate, age, sand, coal, silicon}
    case B.Lanes{seen, e, n, w, s}:
      B.Lanes{seen, n, w, s, e}
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      B.Stock{sand, coal, silicon, take, turn, buffer, count, had}
    case B.Flips{e, n, w, s}:
      B.Flips{n, w, s, e}
    case B.Lift{timer, last, partners}:
      B.Lift{timer, last, eL_Partner(partners)}
    case B.Tray{last, count, full, cool, warm, turn}:
      B.Tray{last, count, full, cool, warm, turn}
    case B.Still{}:
      B.Still{}

def eL_Cell(xs: +List<B.Cell>) -> +List<B.Cell>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Cell(x) <> eL_Cell(r)

def e_Work(x: B.Work) -> B.Work:
  match x:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      B.Work{eL_Cell(cells), done, todo, sold, wrong, lost}

def same_cells_of(+w: B.Work) -> {B.cells_of(e_Work(w)) == eL_Cell(B.cells_of(w)) : +List<B.Cell>}:
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      {==}

def same_lose(+w: B.Work) -> {B.lose(e_Work(w)) == e_Work(B.lose(w)) : B.Work}:
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      {==}

def e_Way(x: B.Way) -> B.Way:
  match x:
    case B.Way{to, dir}:
      B.Way{to, e_Rot(dir)}

def eL_Way(xs: +List<B.Way>) -> +List<B.Way>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Way(x) <> eL_Way(r)

def e_Four(x: B.Four) -> B.Four:
  match x:
    case B.Four{e, n, w, s}:
      B.Four{n, w, s, e}

def eM_Way(x: Maybe<&2, B.Way>) -> Maybe<&2, B.Way>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Way(y)}

def e_Sides(x: B.Sides) -> B.Sides:
  match x:
    case B.Sides{e, n, w, s}:
      B.Sides{n, w, s, e}

def e_Part(x: B.Part) -> B.Part:
  match x:
    case B.Track{speed, armored, rot, front, aligned}:
      B.Track{speed, armored, e_Rot(rot), front, aligned}
    case B.Oven{powered, gain, full, near}:
      B.Oven{powered, gain, full, eL_Way(near)}
    case B.Hub{near}:
      B.Hub{eL_Way(near)}
    case B.Cross{near}:
      B.Cross{e_Four(near)}
    case B.Span{phase, powered, to, open, near}:
      B.Span{phase, powered, eM_Way(to), e_Sides(open), eL_Way(near)}
    case B.Gate{kind, item, near}:
      B.Gate{kind, item, e_Four(near)}
    case B.Lifter{item, unit, full}:
      B.Lifter{item, unit, full}
    case B.Stack{dock, front, near}:
      B.Stack{dock, front, eL_Way(near)}
    case B.Sink{}:
      B.Sink{}
    case B.Fixed{}:
      B.Fixed{}

def eL_Part(xs: +List<B.Part>) -> +List<B.Part>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Part(x) <> eL_Part(r)

def eM_Part(x: Maybe<&2, B.Part>) -> Maybe<&2, B.Part>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Part(y)}

def get_Part(xs: +List<B.Part>, i: Nat) -> {List.get(&2, B.Part, eL_Part(xs), i) == eM_Part(List.get(&2, B.Part, xs, i)) : Maybe<&2, B.Part>}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+k:
      get_Part(r, k)

def same_part_at(+parts: +List<B.Part>, +i: Maybe<&2, Nat>) -> {B.part_at(eL_Part(parts), i) == eM_Part(B.part_at(parts, i)) : Maybe<&2, B.Part>}:
  match i:
    case None{}:
      {==}
    case Some{+y_1}:
      get_Part(parts, y_1)

def eM_Cell(x: Maybe<&2, B.Cell>) -> Maybe<&2, B.Cell>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Cell(y)}

def get_Cell(xs: +List<B.Cell>, i: Nat) -> {List.get(&2, B.Cell, eL_Cell(xs), i) == eM_Cell(List.get(&2, B.Cell, xs, i)) : Maybe<&2, B.Cell>}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+k:
      get_Cell(r, k)

def same_cell_at(+cells: +List<B.Cell>, +i: Maybe<&2, Nat>) -> {B.cell_at(eL_Cell(cells), i) == eM_Cell(B.cell_at(cells, i)) : Maybe<&2, B.Cell>}:
  match i:
    case None{}:
      {==}
    case Some{+y_1}:
      get_Cell(cells, y_1)

def same_pick4(+f: B.Four, +d: Game.Rot) -> {B.pick4(e_Four(f), e_Rot(d)) == B.pick4(f, d) : Maybe<&2, Nat>}:
  match f:
    case B.Four{+e_1, +n_2, +w_3, +s_4}:
      match d:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}

def same_bit(+f: B.Sides, +d: Game.Rot) -> {B.bit(e_Sides(f), e_Rot(d)) == B.bit(f, d) : Bool}:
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

def same_belted(+l: Maybe<&2, M.Load>, +low: U32) -> {B.belted(l, low) == eM_Cell(B.belted(l, low)) : Maybe<&2, B.Cell>}:
  match l:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_belt_in(+free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32) -> {B.belt_in(free, load, item, y, low) == eM_Cell(B.belt_in(free, load, item, y, low)) : Maybe<&2, B.Cell>}:
  match free:
    case True{}:
      same_belted(M.push(load, item, y), low)
    case False{}:
      {==}

def same_belt_take(+e: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +item: M.Item, +low: U32) -> {B.belt_take(e, armored, belt, load, item, low) == eM_Cell(B.belt_take(e, armored, belt, load, item, low)) : Maybe<&2, B.Cell>}:
  match e:
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}
    case M.Into{+cell_1, +side_2}:
      same_belt_in((M.open(low, side_2) && (Bool.not(armored) || (belt || Bool.not(side_2)))), load, item, M.entry(side_2), low)

def same_guard(+ok: Bool, +c: B.Cell) -> {B.guard(ok, e_Cell(c)) == eM_Cell(B.guard(ok, c)) : Maybe<&2, B.Cell>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def same_oven_take(+coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +item: M.Item) -> {B.oven_take(coal, sand, made, progress, turn, item) == eM_Cell(B.oven_take(coal, sand, made, progress, turn, item)) : Maybe<&2, B.Cell>}:
  match item:
    case M.Coal{}:
      same_guard(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, progress, turn})
    case M.Sand{}:
      same_guard(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, progress, turn})
    case M.Silicon{}:
      {==}

def same_hub_take(+held: Maybe<&2, M.Item>, +f: B.From, +item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> {B.hub_take(held, f, item, sand, coal, silicon) == eM_Cell(B.hub_take(held, f, item, sand, coal, silicon)) : Maybe<&2, B.Cell>}:
  match held:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_cross_take(+near: B.Four, +seen: Bool, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +dir: Game.Rot, +item: M.Item, +tock: Bool) -> {B.cross_take(e_Four(near), seen, n, w, s, e, e_Rot(dir), item, tock) == eM_Cell(B.cross_take(near, seen, e, n, w, s, dir, item, tock)) : Maybe<&2, B.Cell>}:
  match dir:
    case Game.East{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(near), Game.South{}), B.pick4(near, Game.East{}), same_pick4(near, Game.East{})) : {B.guard(B.lane_ok(e, _), B.Lanes{seen, n, w, s, B.add(e, item, B.fresh_age(seen, tock))}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.East{}, item, tock)) : Maybe<&2, B.Cell>}
      same_guard(B.lane_ok(e, B.pick4(near, Game.East{})), B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s})
    case Game.North{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(near), Game.East{}), B.pick4(near, Game.North{}), same_pick4(near, Game.North{})) : {B.guard(B.lane_ok(n, _), B.Lanes{seen, B.add(n, item, B.fresh_age(seen, tock)), w, s, e}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.North{}, item, tock)) : Maybe<&2, B.Cell>}
      same_guard(B.lane_ok(n, B.pick4(near, Game.North{})), B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s})
    case Game.West{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(near), Game.North{}), B.pick4(near, Game.West{}), same_pick4(near, Game.West{})) : {B.guard(B.lane_ok(w, _), B.Lanes{seen, n, B.add(w, item, B.fresh_age(seen, tock)), s, e}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.West{}, item, tock)) : Maybe<&2, B.Cell>}
      same_guard(B.lane_ok(w, B.pick4(near, Game.West{})), B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s})
    case Game.South{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(near), Game.West{}), B.pick4(near, Game.South{}), same_pick4(near, Game.South{})) : {B.guard(B.lane_ok(s, _), B.Lanes{seen, n, w, B.add(s, item, B.fresh_age(seen, tock)), e}) == eM_Cell(B.cross_take(near, seen, e, n, w, s, Game.South{}, item, tock)) : Maybe<&2, B.Cell>}
      same_guard(B.lane_ok(s, B.pick4(near, Game.South{})), B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))})

def same_not_ahead(+to: Maybe<&2, B.Way>, +dir: Game.Rot) -> {B.not_ahead(eM_Way(to), e_Rot(dir)) == B.not_ahead(to, dir) : Bool}:
  match to:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Way{+to_2, +dir_3}:
          %Equal.sym(Game.Rot, B.back(e_Rot(dir)), e_Rot(B.back(dir)), same_back(dir)) : {Bool.not(P.same_rot(_, e_Rot(dir_3))) == B.not_ahead(Some{B.Way{to_2, dir_3}}, dir) : Bool}
          %Equal.sym(Bool, P.same_rot(e_Rot(B.back(dir)), e_Rot(dir_3)), P.same_rot(B.back(dir), dir_3), same_same_rot(B.back(dir), dir_3)) : {Bool.not(_) == B.not_ahead(Some{B.Way{to_2, dir_3}}, dir) : Bool}
          {==}

def same_stock_add(+item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool) -> {B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had) == e_Cell(B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)) : B.Cell}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_span_take(+to: Maybe<&2, B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From, +item: M.Item) -> {B.span_take(eM_Way(to), sand, coal, silicon, take, turn, buffer, count, had, e_Rot(dir), f, item) == eM_Cell(B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item)) : Maybe<&2, B.Cell>}:
  %Equal.sym(Bool, B.not_ahead(eM_Way(to), e_Rot(dir)), B.not_ahead(to, dir), same_not_ahead(to, dir)) : {B.guard((Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || _)), B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)) == eM_Cell(B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item)) : Maybe<&2, B.Cell>}
  %Equal.sym(B.Cell, B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had), e_Cell(B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)), same_stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)) : {B.guard((Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir))), _) == eM_Cell(B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item)) : Maybe<&2, B.Cell>}
  same_guard((Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir))), B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had))

def same_tray_in(+ok: Bool, +item: M.Item, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat) -> {B.tray_in(ok, item, count, cool, warm, turn) == eM_Cell(B.tray_in(ok, item, count, cool, warm, turn)) : Maybe<&2, B.Cell>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def same_tray_take(+dock: B.Dock, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +f: B.From, +item: M.Item) -> {B.tray_take(dock, front, last, count, cool, warm, turn, f, item) == eM_Cell(B.tray_take(dock, front, last, count, cool, warm, turn, f, item)) : Maybe<&2, B.Cell>}:
  same_tray_in((B.loads(dock) && (Nat.is_eq(warm, 0n) && ((Nat.is_eq(count, 0n) || B.is_item(last, item)) && (Nat.is_lt(count, 10n) && Bool.not(B.is_place(front, B.index_of(f))))))), item, count, cool, warm, turn)

def same_take(+part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool) -> {B.take(eM_Part(part), eM_Cell(cell), e_Rot(dir), f, item, tock) == eM_Cell(B.take(part, cell, dir, f, item, tock)) : Maybe<&2, B.Cell>}:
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
                  %Equal.sym(M.Exit, M.meet(0n, e_Rot(dir), e_Rot(rot_4)), M.meet(0n, dir, rot_4), same_meet(0n, dir, rot_4)) : {B.belt_take(_, armored_3, B.belt_of(f), load_8, item, low_9) == eM_Cell(B.take(Some{B.Track{speed_2, armored_3, rot_4, front_5, aligned_6}}, Some{B.Belt{load_8, low_9, nap_10}}, dir, f, item, tock)) : Maybe<&2, B.Cell>}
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

def eM_Rot(x: Maybe<&2, Game.Rot>) -> Maybe<&2, Game.Rot>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Rot(y)}

def e_Pick(x: B.Pick) -> B.Pick:
  match x:
    case B.Stay{}:
      B.Stay{}
    case B.Go{turn, flip}:
      B.Go{e_Rot(turn), eM_Rot(flip)}

def same_split(+first: Game.Rot, +okf: Bool, +second: Game.Rot, +oks: Bool, +at: Game.Rot, +flipped: Bool) -> {B.split(e_Rot(first), okf, e_Rot(second), oks, e_Rot(at), flipped) == e_Pick(B.split(first, okf, second, oks, at, flipped)) : B.Pick}:
  match okf:
    case True{}:
      match oks:
        case True{}:
          match flipped:
            case True{}:
              {==}
            case False{}:
              {==}
        case False{}:
          {==}
    case False{}:
      match oks:
        case True{}:
          {==}
        case False{}:
          {==}

def same_or_front(+p: B.Pick, +ok: Bool, +dir: Game.Rot) -> {B.or_front(e_Pick(p), ok, e_Rot(dir)) == e_Pick(B.or_front(p, ok, dir)) : B.Pick}:
  match p:
    case B.Stay{}:
      match ok:
        case True{}:
          {==}
        case False{}:
          {==}
    case B.Go{+turn_1, +flip_2}:
      {==}

def same_plan(+kind: B.Valve, +ahead: Bool, +dir: Game.Rot, +okf: Bool, +oka: Bool, +okb: Bool, +flips: B.Sides) -> {B.plan(kind, ahead, e_Rot(dir), okf, oka, okb, e_Sides(flips)) == e_Pick(B.plan(kind, ahead, dir, okf, oka, okb, flips)) : B.Pick}:
  match kind:
    case B.Sort{}:
      match ahead:
        case True{}:
          same_or_front(B.Stay{}, okf, dir)
        case False{}:
          %Equal.sym(Game.Rot, B.right(e_Rot(dir)), e_Rot(B.right(dir)), same_right(dir)) : {B.split(_, oka, B.left(e_Rot(dir)), okb, e_Rot(dir), B.bit(e_Sides(flips), e_Rot(dir))) == e_Pick(B.plan(B.Sort{}, False{}, dir, okf, oka, okb, flips)) : B.Pick}
          %Equal.sym(Game.Rot, B.left(e_Rot(dir)), e_Rot(B.left(dir)), same_left(dir)) : {B.split(e_Rot(B.right(dir)), oka, _, okb, e_Rot(dir), B.bit(e_Sides(flips), e_Rot(dir))) == e_Pick(B.plan(B.Sort{}, False{}, dir, okf, oka, okb, flips)) : B.Pick}
          %Equal.sym(Bool, B.bit(e_Sides(flips), e_Rot(dir)), B.bit(flips, dir), same_bit(flips, dir)) : {B.split(e_Rot(B.right(dir)), oka, e_Rot(B.left(dir)), okb, e_Rot(dir), _) == e_Pick(B.plan(B.Sort{}, False{}, dir, okf, oka, okb, flips)) : B.Pick}
          same_split(B.right(dir), oka, B.left(dir), okb, dir, B.bit(flips, dir))
    case B.Invert{}:
      match ahead:
        case True{}:
          same_or_front(B.Stay{}, okf, dir)
        case False{}:
          %Equal.sym(Game.Rot, B.right(e_Rot(dir)), e_Rot(B.right(dir)), same_right(dir)) : {B.split(_, oka, B.left(e_Rot(dir)), okb, e_Rot(dir), B.bit(e_Sides(flips), e_Rot(dir))) == e_Pick(B.plan(B.Invert{}, False{}, dir, okf, oka, okb, flips)) : B.Pick}
          %Equal.sym(Game.Rot, B.left(e_Rot(dir)), e_Rot(B.left(dir)), same_left(dir)) : {B.split(e_Rot(B.right(dir)), oka, _, okb, e_Rot(dir), B.bit(e_Sides(flips), e_Rot(dir))) == e_Pick(B.plan(B.Invert{}, False{}, dir, okf, oka, okb, flips)) : B.Pick}
          %Equal.sym(Bool, B.bit(e_Sides(flips), e_Rot(dir)), B.bit(flips, dir), same_bit(flips, dir)) : {B.split(e_Rot(B.right(dir)), oka, e_Rot(B.left(dir)), okb, e_Rot(dir), _) == e_Pick(B.plan(B.Invert{}, False{}, dir, okf, oka, okb, flips)) : B.Pick}
          same_split(B.right(dir), oka, B.left(dir), okb, dir, B.bit(flips, dir))
    case B.Over{}:
      match okf:
        case True{}:
          {==}
        case False{}:
          %Equal.sym(Game.Rot, B.left(e_Rot(dir)), e_Rot(B.left(dir)), same_left(dir)) : {B.split(_, okb, B.right(e_Rot(dir)), oka, B.back(e_Rot(dir)), B.bit(e_Sides(flips), B.back(e_Rot(dir)))) == e_Pick(B.plan(B.Over{}, ahead, dir, False{}, oka, okb, flips)) : B.Pick}
          %Equal.sym(Game.Rot, B.right(e_Rot(dir)), e_Rot(B.right(dir)), same_right(dir)) : {B.split(e_Rot(B.left(dir)), okb, _, oka, B.back(e_Rot(dir)), B.bit(e_Sides(flips), B.back(e_Rot(dir)))) == e_Pick(B.plan(B.Over{}, ahead, dir, False{}, oka, okb, flips)) : B.Pick}
          %Equal.sym(Game.Rot, B.back(e_Rot(dir)), e_Rot(B.back(dir)), same_back(dir)) : {B.split(e_Rot(B.left(dir)), okb, e_Rot(B.right(dir)), oka, _, B.bit(e_Sides(flips), _)) == e_Pick(B.plan(B.Over{}, ahead, dir, False{}, oka, okb, flips)) : B.Pick}
          %Equal.sym(Bool, B.bit(e_Sides(flips), e_Rot(B.back(dir))), B.bit(flips, B.back(dir)), same_bit(flips, B.back(dir))) : {B.split(e_Rot(B.left(dir)), okb, e_Rot(B.right(dir)), oka, e_Rot(B.back(dir)), _) == e_Pick(B.plan(B.Over{}, ahead, dir, False{}, oka, okb, flips)) : B.Pick}
          same_split(B.left(dir), okb, B.right(dir), oka, B.back(dir), B.bit(flips, B.back(dir)))
    case B.Under{}:
      %Equal.sym(Game.Rot, B.left(e_Rot(dir)), e_Rot(B.left(dir)), same_left(dir)) : {B.or_front(B.split(_, okb, B.right(e_Rot(dir)), oka, B.back(e_Rot(dir)), B.bit(e_Sides(flips), B.back(e_Rot(dir)))), okf, e_Rot(dir)) == e_Pick(B.plan(B.Under{}, ahead, dir, okf, oka, okb, flips)) : B.Pick}
      %Equal.sym(Game.Rot, B.right(e_Rot(dir)), e_Rot(B.right(dir)), same_right(dir)) : {B.or_front(B.split(e_Rot(B.left(dir)), okb, _, oka, B.back(e_Rot(dir)), B.bit(e_Sides(flips), B.back(e_Rot(dir)))), okf, e_Rot(dir)) == e_Pick(B.plan(B.Under{}, ahead, dir, okf, oka, okb, flips)) : B.Pick}
      %Equal.sym(Game.Rot, B.back(e_Rot(dir)), e_Rot(B.back(dir)), same_back(dir)) : {B.or_front(B.split(e_Rot(B.left(dir)), okb, e_Rot(B.right(dir)), oka, _, B.bit(e_Sides(flips), _)), okf, e_Rot(dir)) == e_Pick(B.plan(B.Under{}, ahead, dir, okf, oka, okb, flips)) : B.Pick}
      %Equal.sym(Bool, B.bit(e_Sides(flips), e_Rot(B.back(dir))), B.bit(flips, B.back(dir)), same_bit(flips, B.back(dir))) : {B.or_front(B.split(e_Rot(B.left(dir)), okb, e_Rot(B.right(dir)), oka, e_Rot(B.back(dir)), _), okf, e_Rot(dir)) == e_Pick(B.plan(B.Under{}, ahead, dir, okf, oka, okb, flips)) : B.Pick}
      %Equal.sym(B.Pick, B.split(e_Rot(B.left(dir)), okb, e_Rot(B.right(dir)), oka, e_Rot(B.back(dir)), B.bit(flips, B.back(dir))), e_Pick(B.split(B.left(dir), okb, B.right(dir), oka, B.back(dir), B.bit(flips, B.back(dir)))), same_split(B.left(dir), okb, B.right(dir), oka, B.back(dir), B.bit(flips, B.back(dir)))) : {B.or_front(_, okf, e_Rot(dir)) == e_Pick(B.plan(B.Under{}, ahead, dir, okf, oka, okb, flips)) : B.Pick}
      same_or_front(B.split(B.left(dir), okb, B.right(dir), oka, B.back(dir), B.bit(flips, B.back(dir))), okf, dir)

def same_going(+p: B.Pick) -> {B.going(e_Pick(p)) == B.going(p) : Bool}:
  match p:
    case B.Stay{}:
      {==}
    case B.Go{+turn_1, +flip_2}:
      {==}

def same_heading(+p: B.Pick, +dir: Game.Rot) -> {B.heading(e_Pick(p), e_Rot(dir)) == e_Rot(B.heading(p, dir)) : Game.Rot}:
  match p:
    case B.Stay{}:
      {==}
    case B.Go{+turn_1, +flip_2}:
      {==}

def same_target(+near: B.Four, +p: B.Pick) -> {B.target(e_Four(near), e_Pick(p)) == B.target(near, p) : Maybe<&2, Nat>}:
  match p:
    case B.Stay{}:
      {==}
    case B.Go{+turn_1, +flip_2}:
      same_pick4(near, turn_1)

def same_taken(+c: Maybe<&2, B.Cell>) -> {B.taken(eM_Cell(c)) == B.taken(c) : Bool}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_accepts(+fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item) -> {B.accepts(fuel, eL_Part(parts), eL_Cell(cells), me, eM_Part(part), eM_Cell(cell), e_Rot(dir), f, item) == B.accepts(fuel, parts, cells, me, part, cell, dir, f, item) : Bool}:
  match fuel:
    case 0n:
      {==}
    case 1n++n_1:
      match part:
        case None{}:
          %Equal.sym(Maybe<&2, B.Cell>, B.take(None{}, eM_Cell(cell), e_Rot(dir), f, item, False{}), eM_Cell(B.take(None{}, cell, dir, f, item, False{})), same_take(None{}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, None{}, cell, dir, f, item) : Bool}
          same_taken(B.take(None{}, cell, dir, f, item, False{}))
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Track{speed_3, armored_4, e_Rot(rot_5), front_6, aligned_7}}, eM_Cell(cell), e_Rot(dir), f, item, False{}), eM_Cell(B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{})), same_take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{}))
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Oven{powered_8, gain_9, full_10, eL_Way(near_11)}}, eM_Cell(cell), e_Rot(dir), f, item, False{}), eM_Cell(B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{})), same_take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{}))
            case B.Hub{+near_12}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Hub{eL_Way(near_12)}}, eM_Cell(cell), e_Rot(dir), f, item, False{}), eM_Cell(B.take(Some{B.Hub{near_12}}, cell, dir, f, item, False{})), same_take(Some{B.Hub{near_12}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Hub{near_12}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Hub{near_12}}, cell, dir, f, item, False{}))
            case B.Cross{+near_13}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Cross{e_Four(near_13)}}, eM_Cell(cell), e_Rot(dir), f, item, False{}), eM_Cell(B.take(Some{B.Cross{near_13}}, cell, dir, f, item, False{})), same_take(Some{B.Cross{near_13}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Cross{near_13}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Cross{near_13}}, cell, dir, f, item, False{}))
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Span{phase_14, powered_15, eM_Way(to_16), e_Sides(open_17), eL_Way(near_18)}}, eM_Cell(cell), e_Rot(dir), f, item, False{}), eM_Cell(B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, False{})), same_take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item) : Bool}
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
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(near_21), e_Rot(dir)), B.pick4(near_21, dir), same_pick4(near_21, dir)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(cells), _), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, dir)), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), same_part_at(parts, B.pick4(near_21, dir))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, dir), _, B.cell_at(eL_Cell(cells), B.pick4(near_21, dir)), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(cells), B.pick4(near_21, dir)), eM_Cell(B.cell_at(cells, B.pick4(near_21, dir))), same_cell_at(cells, B.pick4(near_21, dir))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(B.cell_at(cells, B.pick4(near_21, dir))), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), same_accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), _, B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Game.Rot, B.right(e_Rot(dir)), e_Rot(B.right(dir)), same_right(dir)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(near_21), e_Rot(B.right(dir))), B.pick4(near_21, B.right(dir)), same_pick4(near_21, B.right(dir))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(cells), _), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), same_part_at(parts, B.pick4(near_21, B.right(dir)))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.right(dir)), _, B.cell_at(eL_Cell(cells), B.pick4(near_21, B.right(dir))), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(cells), B.pick4(near_21, B.right(dir))), eM_Cell(B.cell_at(cells, B.pick4(near_21, B.right(dir)))), same_cell_at(cells, B.pick4(near_21, B.right(dir)))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), eM_Cell(B.cell_at(cells, B.pick4(near_21, B.right(dir)))), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Game.Rot, B.left(e_Rot(dir)), e_Rot(B.left(dir)), same_left(dir)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(cells), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(near_21), e_Rot(B.left(dir))), B.pick4(near_21, B.left(dir)), same_pick4(near_21, B.left(dir))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(cells), _), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), same_part_at(parts, B.pick4(near_21, B.left(dir)))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), _, B.cell_at(eL_Cell(cells), B.pick4(near_21, B.left(dir))), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(cells), B.pick4(near_21, B.left(dir))), eM_Cell(B.cell_at(cells, B.pick4(near_21, B.left(dir)))), same_cell_at(cells, B.pick4(near_21, B.left(dir)))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), eL_Cell(cells), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), eM_Cell(B.cell_at(cells, B.pick4(near_21, B.left(dir)))), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{n_52, w_53, s_54, e_51}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(B.Pick, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), same_plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})) : {(Bool.not(B.third_of(f)) && B.going(_)) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, B.going(e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), same_going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))) : {(Bool.not(B.third_of(f)) && _) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      {==}
                    case B.Lift{+timer_55, +last_56, +partners_57}:
                      {==}
                    case B.Tray{+last_58, +count_59, +full_60, +cool_61, +warm_62, +turn_63}:
                      {==}
                    case B.Still{}:
                      {==}
            case B.Lifter{+item_64, +unit_65, +full_66}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, eM_Cell(cell), e_Rot(dir), f, item, False{}), eM_Cell(B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{})), same_take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{}))
            case B.Stack{+dock_67, +front_68, +near_69}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Stack{dock_67, front_68, eL_Way(near_69)}}, eM_Cell(cell), e_Rot(dir), f, item, False{}), eM_Cell(B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{})), same_take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{}))
            case B.Sink{}:
              {==}
            case B.Fixed{}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Fixed{}}, eM_Cell(cell), e_Rot(dir), f, item, False{}), eM_Cell(B.take(Some{B.Fixed{}}, cell, dir, f, item, False{})), same_take(Some{B.Fixed{}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Fixed{}}, cell, dir, f, item) : Bool}
              same_taken(B.take(Some{B.Fixed{}}, cell, dir, f, item, False{}))

def same_asleep(+c: Maybe<&2, B.Cell>) -> {B.asleep(eM_Cell(c)) == B.asleep(c) : Bool}:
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

def set_Cell(xs: +List<B.Cell>, i: Nat, +v: B.Cell) -> {List.set(&2, B.Cell, eL_Cell(xs), i, e_Cell(v)) == eL_Cell(List.set(&2, B.Cell, xs, i, v)) : +List<B.Cell>}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{+x, +r} 1n++k:
      %set_Cell(r, k, v) : {Con{e_Cell(x), List.set(&2, B.Cell, eL_Cell(r), k, e_Cell(v))} == Con{e_Cell(x), _} : +List<B.Cell>}
      {==}

def same_put(+i: Nat, +c: B.Cell, +woke: Bool, +w: B.Work) -> {B.put(i, e_Cell(c), woke, e_Work(w)) == e_Work(B.put(i, c, woke, w)) : B.Work}:
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      %Equal.sym(+List<B.Cell>, List.set(&2, B.Cell, eL_Cell(cells_1), i, e_Cell(c)), eL_Cell(List.set(&2, B.Cell, cells_1, i, c)), set_Cell(cells_1, i, c)) : {B.Work{_, done_2, M.wake(woke, i, todo_3), sold_4, wrong_5, lost_6} == e_Work(B.put(i, c, woke, B.Work{cells_1, done_2, todo_3, sold_4, wrong_5, lost_6})) : B.Work}
      {==}

def same_stored(+got: Maybe<&2, B.Cell>, +woke: Bool, +me: Maybe<&2, Nat>, +w: B.Work) -> {B.stored(eM_Cell(got), woke, me, e_Work(w)) == e_Work(B.stored(got, woke, me, w)) : B.Work}:
  match got:
    case None{}:
      same_lose(w)
    case Some{+y_1}:
      match me:
        case None{}:
          same_lose(w)
        case Some{+y_2}:
          same_put(y_2, y_1, woke, w)

def same_ship(+item: M.Item, +w: B.Work) -> {B.ship(item, e_Work(w)) == e_Work(B.ship(item, w)) : B.Work}:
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

def same_toggle(+f: B.Sides, +d: Game.Rot) -> {B.toggle(e_Sides(f), e_Rot(d)) == e_Cell(B.toggle(f, d)) : B.Cell}:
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

def same_flip(+me: Maybe<&2, Nat>, +p: B.Pick, +f: B.Sides, +w: B.Work) -> {B.flip(me, e_Pick(p), e_Sides(f), e_Work(w)) == e_Work(B.flip(me, p, f, w)) : B.Work}:
  match p:
    case B.Stay{}:
      {==}
    case B.Go{+turn_1, +flip_2}:
      match flip_2:
        case None{}:
          {==}
        case Some{+y_3}:
          %Equal.sym(B.Cell, B.toggle(e_Sides(f), e_Rot(y_3)), e_Cell(B.toggle(f, y_3)), same_toggle(f, y_3)) : {B.stored(Some{_}, False{}, me, e_Work(w)) == e_Work(B.flip(me, B.Go{turn_1, Some{y_3}}, f, w)) : B.Work}
          same_stored(Some{B.toggle(f, y_3)}, False{}, me, w)

def same_hand(+fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {B.hand(fuel, eL_Part(parts), t, me, eM_Part(part), eM_Cell(cell), e_Rot(dir), f, item, e_Work(w)) == e_Work(B.hand(fuel, parts, t, me, part, cell, dir, f, item, w)) : B.Work}:
  match fuel:
    case 0n:
      same_lose(w)
    case 1n++n_1:
      match part:
        case None{}:
          %Equal.sym(Maybe<&2, B.Cell>, B.take(None{}, eM_Cell(cell), e_Rot(dir), f, item, B.tock_of(t)), eM_Cell(B.take(None{}, cell, dir, f, item, B.tock_of(t))), same_take(None{}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, None{}, cell, dir, f, item, w)) : B.Work}
          %Equal.sym(Bool, B.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {B.stored(eM_Cell(B.take(None{}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, None{}, cell, dir, f, item, w)) : B.Work}
          same_stored(B.take(None{}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Track{speed_3, armored_4, e_Rot(rot_5), front_6, aligned_7}}, eM_Cell(cell), e_Rot(dir), f, item, B.tock_of(t)), eM_Cell(B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {B.stored(eM_Cell(B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, w)) : B.Work}
              same_stored(B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Oven{powered_8, gain_9, full_10, eL_Way(near_11)}}, eM_Cell(cell), e_Rot(dir), f, item, B.tock_of(t)), eM_Cell(B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {B.stored(eM_Cell(B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, w)) : B.Work}
              same_stored(B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Hub{+near_12}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Hub{eL_Way(near_12)}}, eM_Cell(cell), e_Rot(dir), f, item, B.tock_of(t)), eM_Cell(B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Hub{near_12}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {B.stored(eM_Cell(B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Hub{near_12}}, cell, dir, f, item, w)) : B.Work}
              same_stored(B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Cross{+near_13}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Cross{e_Four(near_13)}}, eM_Cell(cell), e_Rot(dir), f, item, B.tock_of(t)), eM_Cell(B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Cross{near_13}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {B.stored(eM_Cell(B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Cross{near_13}}, cell, dir, f, item, w)) : B.Work}
              same_stored(B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Span{phase_14, powered_15, eM_Way(to_16), e_Sides(open_17), eL_Way(near_18)}}, eM_Cell(cell), e_Rot(dir), f, item, B.tock_of(t)), eM_Cell(B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {B.stored(eM_Cell(B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, w)) : B.Work}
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
                      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), e_Rot(dir)), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), e_Rot(dir))), B.cell_at(_, B.pick4(e_Four(near_21), e_Rot(dir))), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), e_Rot(dir)), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), e_Rot(dir))), B.cell_at(_, B.pick4(e_Four(near_21), e_Rot(dir))), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), e_Rot(dir)), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), e_Rot(dir))), B.cell_at(_, B.pick4(e_Four(near_21), e_Rot(dir))), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), e_Rot(dir)), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), e_Rot(dir))), B.cell_at(_, B.pick4(e_Four(near_21), e_Rot(dir))), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), e_Rot(dir)), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), e_Rot(dir))), B.cell_at(_, B.pick4(e_Four(near_21), e_Rot(dir))), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), e_Rot(dir)), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), e_Rot(dir))), B.cell_at(_, B.pick4(e_Four(near_21), e_Rot(dir))), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), _, B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(_, B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(near_21), e_Rot(dir)), B.pick4(near_21, dir), same_pick4(near_21, dir)) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, dir)), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), same_part_at(parts, B.pick4(near_21, dir))) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, dir)), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), same_cell_at(B.cells_of(w), B.pick4(near_21, dir))) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), _, e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), e_Rot(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), same_accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item)) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.right(e_Rot(dir)))), B.right(e_Rot(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Game.Rot, B.right(e_Rot(dir)), e_Rot(B.right(dir)), same_right(dir)) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(near_21), e_Rot(B.right(dir))), B.pick4(near_21, B.right(dir)), same_pick4(near_21, B.right(dir))) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), same_part_at(parts, B.pick4(near_21, B.right(dir)))) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir))), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir)))), same_cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir)))) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir)))), e_Rot(B.right(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item)) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir))), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), B.left(e_Rot(dir)))), B.left(e_Rot(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Game.Rot, B.left(e_Rot(dir)), e_Rot(B.left(dir)), same_left(dir)) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _), B.part_at(eL_Part(parts), B.pick4(e_Four(near_21), _)), B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(e_Four(near_21), _)), _, B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(near_21), e_Rot(B.left(dir))), B.pick4(near_21, B.left(dir)), same_pick4(near_21, B.left(dir))) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), _, B.part_at(eL_Part(parts), _), B.cell_at(eL_Cell(B.cells_of(w)), _), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), same_part_at(parts, B.pick4(near_21, B.left(dir)))) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), _, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir))), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir)))), same_cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir)))) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), eL_Cell(B.cells_of(w)), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), eM_Cell(B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir)))), e_Rot(B.left(dir)), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item)) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{n_52, w_53, s_54, e_51})), B.part_at(eL_Part(parts), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{n_52, w_53, s_54, e_51}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{n_52, w_53, s_54, e_51}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{n_52, w_53, s_54, e_51}), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{n_52, w_53, s_54, e_51}), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(B.Pick, B.plan(kind_19, B.straight(kind_19, item_20, item), e_Rot(dir), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{n_52, w_53, s_54, e_51}), e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), same_plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})) : {B.hand(n_1, eL_Part(parts), t, B.target(e_Four(near_21), _), B.part_at(eL_Part(parts), B.target(e_Four(near_21), _)), B.cell_at(B.cells_of(B.flip(me, _, B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(e_Four(near_21), _)), B.heading(_, e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, _, B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, Nat>, B.target(e_Four(near_21), e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), same_target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))) : {B.hand(n_1, eL_Part(parts), t, _, B.part_at(eL_Part(parts), _), B.cell_at(B.cells_of(B.flip(me, e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), _), B.heading(e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), eM_Part(B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), same_part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), _, B.cell_at(B.cells_of(B.flip(me, e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), e_Rot(dir)), B.onward(me, kind_19, f), item, B.flip(me, e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(B.Work, B.flip(me, e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.Sides{n_52, w_53, s_54, e_51}, e_Work(w)), e_Work(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), same_flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), eM_Part(B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), B.cell_at(B.cells_of(_), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), e_Rot(dir)), B.onward(me, kind_19, f), item, _) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))), eL_Cell(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))), same_cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), eM_Part(B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), B.cell_at(_, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), e_Rot(dir)), B.onward(me, kind_19, f), item, e_Work(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), eM_Cell(B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), same_cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), eM_Part(B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), _, B.heading(e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), e_Rot(dir)), B.onward(me, kind_19, f), item, e_Work(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Game.Rot, B.heading(e_Pick(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), e_Rot(dir)), e_Rot(B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir)), same_heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir)) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), eM_Part(B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), eM_Cell(B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), _, B.onward(me, kind_19, f), item, e_Work(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      same_hand(n_1, parts, t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))
                    case B.Lift{+timer_55, +last_56, +partners_57}:
                      same_lose(w)
                    case B.Tray{+last_58, +count_59, +full_60, +cool_61, +warm_62, +turn_63}:
                      same_lose(w)
                    case B.Still{}:
                      same_lose(w)
            case B.Lifter{+item_64, +unit_65, +full_66}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, eM_Cell(cell), e_Rot(dir), f, item, B.tock_of(t)), eM_Cell(B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {B.stored(eM_Cell(B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, w)) : B.Work}
              same_stored(B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Stack{+dock_67, +front_68, +near_69}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Stack{dock_67, front_68, eL_Way(near_69)}}, eM_Cell(cell), e_Rot(dir), f, item, B.tock_of(t)), eM_Cell(B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {B.stored(eM_Cell(B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, w)) : B.Work}
              same_stored(B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)
            case B.Sink{}:
              same_ship(item, w)
            case B.Fixed{}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Fixed{}}, eM_Cell(cell), e_Rot(dir), f, item, B.tock_of(t)), eM_Cell(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t))), same_take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(cell)), me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Fixed{}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(cell)), B.asleep(cell), same_asleep(cell)) : {B.stored(eM_Cell(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t))), _, me, e_Work(w)) == e_Work(B.hand(1n+n_1, parts, t, me, Some{B.Fixed{}}, cell, dir, f, item, w)) : B.Work}
              same_stored(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)

def eM_Work(x: Maybe<&2, B.Work>) -> Maybe<&2, B.Work>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Work(y)}

def same_sent(+ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {B.sent(ok, eL_Part(parts), t, to, e_Rot(dir), f, item, e_Work(w)) == eM_Work(B.sent(ok, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}:
  match ok:
    case True{}:
      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), to), eM_Part(B.part_at(parts, to)), same_part_at(parts, to)) : {Some{B.hand(3n, eL_Part(parts), t, to, _, B.cell_at(B.cells_of(e_Work(w)), to), e_Rot(dir), f, item, e_Work(w))} == eM_Work(B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {Some{B.hand(3n, eL_Part(parts), t, to, eM_Part(B.part_at(parts, to)), B.cell_at(_, to), e_Rot(dir), f, item, e_Work(w))} == eM_Work(B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(B.cells_of(w)), to), eM_Cell(B.cell_at(B.cells_of(w), to)), same_cell_at(B.cells_of(w), to)) : {Some{B.hand(3n, eL_Part(parts), t, to, eM_Part(B.part_at(parts, to)), _, e_Rot(dir), f, item, e_Work(w))} == eM_Work(B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
      %Equal.sym(B.Work, B.hand(3n, eL_Part(parts), t, to, eM_Part(B.part_at(parts, to)), eM_Cell(B.cell_at(B.cells_of(w), to)), e_Rot(dir), f, item, e_Work(w)), e_Work(B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w)), same_hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w)) : {Some{_} == eM_Work(B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
      {==}
    case False{}:
      {==}

def same_give(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {B.give(eL_Part(parts), t, to, e_Rot(dir), f, item, e_Work(w)) == eM_Work(B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}:
  %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {B.sent(B.accepts(3n, eL_Part(parts), _, to, B.part_at(eL_Part(parts), to), B.cell_at(_, to), e_Rot(dir), f, item), eL_Part(parts), t, to, e_Rot(dir), f, item, e_Work(w)) == eM_Work(B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
  %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), to), eM_Part(B.part_at(parts, to)), same_part_at(parts, to)) : {B.sent(B.accepts(3n, eL_Part(parts), eL_Cell(B.cells_of(w)), to, _, B.cell_at(eL_Cell(B.cells_of(w)), to), e_Rot(dir), f, item), eL_Part(parts), t, to, e_Rot(dir), f, item, e_Work(w)) == eM_Work(B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
  %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(B.cells_of(w)), to), eM_Cell(B.cell_at(B.cells_of(w), to)), same_cell_at(B.cells_of(w), to)) : {B.sent(B.accepts(3n, eL_Part(parts), eL_Cell(B.cells_of(w)), to, eM_Part(B.part_at(parts, to)), _, e_Rot(dir), f, item), eL_Part(parts), t, to, e_Rot(dir), f, item, e_Work(w)) == eM_Work(B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
  %Equal.sym(Bool, B.accepts(3n, eL_Part(parts), eL_Cell(B.cells_of(w)), to, eM_Part(B.part_at(parts, to)), eM_Cell(B.cell_at(B.cells_of(w), to)), e_Rot(dir), f, item), B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), same_accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item)) : {B.sent(_, eL_Part(parts), t, to, e_Rot(dir), f, item, e_Work(w)) == eM_Work(B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
  same_sent(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w)

def same_low_of(+c: Maybe<&2, B.Cell>) -> {B.low_of(eM_Cell(c)) == B.low_of(c) : U32}:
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

def same_limit(+aligned: Bool, +front: Maybe<&2, Nat>, +cells: +List<B.Cell>) -> {B.limit(aligned, front, eL_Cell(cells)) == B.limit(aligned, front, cells) : U32}:
  match aligned:
    case True{}:
      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(cells), front), eM_Cell(B.cell_at(cells, front)), same_cell_at(cells, front)) : {M.rounded((M.one() - M.above(M.gap(), B.low_of(_)) : U32)) == B.limit(True{}, front, cells) : U32}
      %Equal.sym(U32, B.low_of(eM_Cell(B.cell_at(cells, front))), B.low_of(B.cell_at(cells, front)), same_low_of(B.cell_at(cells, front))) : {M.rounded((M.one() - M.above(M.gap(), _) : U32)) == B.limit(True{}, front, cells) : U32}
      {==}
    case False{}:
      {==}

def e_Lane(x: B.Lane) -> B.Lane:
  match x:
    case B.Lane{me, front, rot}:
      B.Lane{me, front, e_Rot(rot)}

def same_exits(+end: Bool, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work) -> {B.exits(end, eL_Part(parts), t, e_Lane(ln), item, e_Work(w)) == eM_Work(B.exits(end, parts, t, ln, item, w)) : Maybe<&2, B.Work>}:
  match end:
    case True{}:
      match ln:
        case B.Lane{+me_1, +front_2, +rot_3}:
          same_give(parts, t, front_2, rot_3, B.From{me_1, True{}, False{}, False{}, False{}, False{}}, item, w)
    case False{}:
      {==}

def same_leave(+p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work) -> {B.leave(p, eL_Part(parts), t, e_Lane(ln), item, e_Work(w)) == eM_Work(B.leave(p, parts, t, ln, item, w)) : Maybe<&2, B.Work>}:
  same_exits(U32.is_le(M.one(), p), parts, t, ln, item, w)

def e_Moved(x: B.Moved) -> B.Moved:
  match x:
    case B.Moved{cell, work}:
      B.Moved{e_Cell(cell), e_Work(work)}

def same_one.go(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work) -> {B.one.go(eM_Work(gone), a, p, e_Work(w)) == e_Moved(B.one.go(gone, a, p, w)) : B.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_move1(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.move1(a, p, eL_Part(parts), t, e_Lane(ln), e_Work(w)) == e_Moved(B.move1(a, p, parts, t, ln, w)) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Work>, B.leave(p, eL_Part(parts), t, e_Lane(ln), a, e_Work(w)), eM_Work(B.leave(p, parts, t, ln, a, w)), same_leave(p, parts, t, ln, a, w)) : {B.one.go(_, a, p, e_Work(w)) == e_Moved(B.move1(a, p, parts, t, ln, w)) : B.Moved}
  same_one.go(B.leave(p, parts, t, ln, a, w), a, p, w)

def same_two.go(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.two.go(eM_Work(gone), a, p, b, q, speed, lim, eL_Part(parts), t, e_Lane(ln), e_Work(w)) == e_Moved(B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w)) : B.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      same_move1(b, M.lead(q, speed, lim), parts, t, ln, y_1)

def same_move2(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.move2(a, p, b, q, speed, lim, eL_Part(parts), t, e_Lane(ln), e_Work(w)) == e_Moved(B.move2(a, p, b, q, speed, lim, parts, t, ln, w)) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Work>, B.leave(p, eL_Part(parts), t, e_Lane(ln), a, e_Work(w)), eM_Work(B.leave(p, parts, t, ln, a, w)), same_leave(p, parts, t, ln, a, w)) : {B.two.go(_, a, p, b, q, speed, lim, eL_Part(parts), t, e_Lane(ln), e_Work(w)) == e_Moved(B.move2(a, p, b, q, speed, lim, parts, t, ln, w)) : B.Moved}
  same_two.go(B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w)

def same_three.go(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.three.go(eM_Work(gone), a, p, b, q, c, r, speed, lim, eL_Part(parts), t, e_Lane(ln), e_Work(w)) == e_Moved(B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w)) : B.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      same_move2(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, y_1)

def same_move3(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.move3(a, p, b, q, c, r, speed, lim, eL_Part(parts), t, e_Lane(ln), e_Work(w)) == e_Moved(B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w)) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Work>, B.leave(p, eL_Part(parts), t, e_Lane(ln), a, e_Work(w)), eM_Work(B.leave(p, parts, t, ln, a, w)), same_leave(p, parts, t, ln, a, w)) : {B.three.go(_, a, p, b, q, c, r, speed, lim, eL_Part(parts), t, e_Lane(ln), e_Work(w)) == e_Moved(B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w)) : B.Moved}
  same_three.go(B.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w)

def same_roll(+load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.roll(load, nap, speed, lim, eL_Part(parts), t, e_Lane(ln), e_Work(w)) == e_Moved(B.roll(load, nap, speed, lim, parts, t, ln, w)) : B.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a_1, +p_2}:
      same_move1(a_1, M.lead(p_2, speed, lim), parts, t, ln, w)
    case M.Two{+a_3, +p_4, +b_5, +q_6}:
      same_move2(a_3, M.lead(p_4, speed, lim), b_5, q_6, speed, lim, parts, t, ln, w)
    case M.Three{+a_7, +p_8, +b_9, +q_10, +c_11, +r_12}:
      same_move3(a_7, M.lead(p_8, speed, lim), b_9, q_10, c_11, r_12, speed, lim, parts, t, ln, w)

def same_all_sides() -> {B.all_sides() == e_Sides(B.all_sides()) : B.Sides}:
  {==}

def e_Offer(x: B.Offer) -> B.Offer:
  match x:
    case B.Offer{sand, coal, silicon, open, skip}:
      B.Offer{sand, coal, silicon, e_Sides(open), skip}

def same_only(+item: M.Item, +skip: Maybe<&2, Nat>) -> {B.only(item, skip) == e_Offer(B.only(item, skip)) : B.Offer}:
  match item:
    case M.Coal{}:
      %Equal.sym(B.Sides, B.all_sides(), e_Sides(B.all_sides()), same_all_sides()) : {B.Offer{False{}, True{}, False{}, _, skip} == e_Offer(B.only(M.Coal{}, skip)) : B.Offer}
      {==}
    case M.Sand{}:
      %Equal.sym(B.Sides, B.all_sides(), e_Sides(B.all_sides()), same_all_sides()) : {B.Offer{True{}, False{}, False{}, _, skip} == e_Offer(B.only(M.Sand{}, skip)) : B.Offer}
      {==}
    case M.Silicon{}:
      %Equal.sym(B.Sides, B.all_sides(), e_Sides(B.all_sides()), same_all_sides()) : {B.Offer{False{}, False{}, True{}, _, skip} == e_Offer(B.only(M.Silicon{}, skip)) : B.Offer}
      {==}

def same_wants(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +way: B.Way) -> {B.wants(eL_Part(parts), eL_Cell(cells), f, e_Offer(o), e_Way(way)) == B.wants(parts, cells, f, o, way) : Maybe<&2, M.Item>}:
  match o:
    case B.Offer{+sand_1, +coal_2, +silicon_3, +open_4, +skip_5}:
      match way:
        case B.Way{+to_6, +dir_7}:
          %Equal.sym(Bool, B.bit(e_Sides(open_4), e_Rot(dir_7)), B.bit(open_4, dir_7), same_bit(open_4, dir_7)) : {B.first3(((_ && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, List.get(&2, B.Part, eL_Part(parts), to_6), List.get(&2, B.Cell, eL_Cell(cells), to_6), e_Rot(dir_7), f, M.Sand{}))), ((_ && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, List.get(&2, B.Part, eL_Part(parts), to_6), List.get(&2, B.Cell, eL_Cell(cells), to_6), e_Rot(dir_7), f, M.Coal{}))), ((_ && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, List.get(&2, B.Part, eL_Part(parts), to_6), List.get(&2, B.Cell, eL_Cell(cells), to_6), e_Rot(dir_7), f, M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), to_6), eM_Part(List.get(&2, B.Part, parts, to_6)), get_Part(parts, to_6)) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, _, List.get(&2, B.Cell, eL_Cell(cells), to_6), e_Rot(dir_7), f, M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, _, List.get(&2, B.Cell, eL_Cell(cells), to_6), e_Rot(dir_7), f, M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, _, List.get(&2, B.Cell, eL_Cell(cells), to_6), e_Rot(dir_7), f, M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, eL_Cell(cells), to_6), eM_Cell(List.get(&2, B.Cell, cells, to_6)), get_Cell(cells, to_6)) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), _, e_Rot(dir_7), f, M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), _, e_Rot(dir_7), f, M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), _, e_Rot(dir_7), f, M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), eM_Cell(List.get(&2, B.Cell, cells, to_6)), e_Rot(dir_7), f, M.Sand{}), B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}), same_accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{})) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && _)), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), eM_Cell(List.get(&2, B.Cell, cells, to_6)), e_Rot(dir_7), f, M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), eM_Cell(List.get(&2, B.Cell, cells, to_6)), e_Rot(dir_7), f, M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), eM_Cell(List.get(&2, B.Cell, cells, to_6)), e_Rot(dir_7), f, M.Coal{}), B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{}), same_accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{})) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && _)), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), eM_Cell(List.get(&2, B.Cell, cells, to_6)), e_Rot(dir_7), f, M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), eM_Cell(List.get(&2, B.Cell, cells, to_6)), e_Rot(dir_7), f, M.Silicon{}), B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Silicon{}), same_accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Silicon{})) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && _))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          {==}

def same_due(+now: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +way: B.Way) -> {B.due(now, eL_Part(parts), eL_Cell(cells), f, e_Offer(o), e_Way(way)) == B.due(now, parts, cells, f, o, way) : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      same_wants(parts, cells, f, o, way)
    case False{}:
      {==}

def e_Found(x: B.Found) -> B.Found:
  match x:
    case B.Found{k, to, dir, item}:
      B.Found{k, to, e_Rot(dir), item}

def eM_Found(x: Maybe<&2, B.Found>) -> Maybe<&2, B.Found>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Found(y)}

def found_at(item: Maybe<&2, M.Item>, way: B.Way, +k: Nat, +old: Maybe<&2, B.Found>, +new: Maybe<&2, B.Found>, +e: {new == eM_Found(old) : Maybe<&2, B.Found>}) ->
    {B.found(item, e_Way(way), k, u => new) == eM_Found(B.found(item, way, k, u => old)) : Maybe<&2, B.Found>}:
  match item:
    case None{}:
      e
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          {==}

def same_seek(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) ->
    {B.seek(eL_Way(ways), k, turn, late, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) == eM_Found(B.seek(ways, k, turn, late, parts, cells, f, o)) : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, k), late)) : Bool}
      +more = {B.seek(eL_Way(rest), 1n+k, turn, late, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) : Maybe<&2, B.Found>}
      +old = {B.seek(rest, 1n+k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}
      %Equal.sym(Maybe<&2, M.Item>, B.due(b, eL_Part(parts), eL_Cell(cells), f, e_Offer(o), e_Way(way)), B.due(b, parts, cells, f, o, way), same_due(b, parts, cells, f, o, way)) :
        {B.found(_, e_Way(way), k, u => more) == eM_Found(B.found(B.due(b, parts, cells, f, o, way), way, k, u => old)) : Maybe<&2, B.Found>}
      found_at(B.due(b, parts, cells, f, o, way), way, k, old, more, same_seek(rest, 1n+k, turn, late, parts, cells, f, o))

def same_or_early(+got: Maybe<&2, B.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) -> {B.or_early(eM_Found(got), eL_Way(ways), turn, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) == eM_Found(B.or_early(got, ways, turn, parts, cells, f, o)) : Maybe<&2, B.Found>}:
  match got:
    case None{}:
      same_seek(ways, 0n, turn, False{}, parts, cells, f, o)
    case Some{+y_1}:
      {==}

def same_scan(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) -> {B.scan(eL_Way(ways), turn, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) == eM_Found(B.scan(ways, turn, parts, cells, f, o)) : Maybe<&2, B.Found>}:
  %Equal.sym(Maybe<&2, B.Found>, B.seek(eL_Way(ways), 0n, turn, True{}, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)), eM_Found(B.seek(ways, 0n, turn, True{}, parts, cells, f, o)), same_seek(ways, 0n, turn, True{}, parts, cells, f, o)) : {B.or_early(_, eL_Way(ways), turn, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) == eM_Found(B.scan(ways, turn, parts, cells, f, o)) : Maybe<&2, B.Found>}
  same_or_early(B.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o)

def e_Sent(x: B.Sent) -> B.Sent:
  match x:
    case B.Sent{turn, item, work}:
      B.Sent{turn, item, e_Work(work)}

def eM_Sent(x: Maybe<&2, B.Sent>) -> Maybe<&2, B.Sent>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Sent(y)}

def same_emit(+got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work) -> {B.emit(eM_Found(got), eL_Part(parts), t, f, e_Work(w)) == eM_Sent(B.emit(got, parts, t, f, w)) : Maybe<&2, B.Sent>}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), to_3), eM_Part(List.get(&2, B.Part, parts, to_3)), get_Part(parts, to_3)) : {Some{B.Sent{1n+k_2, item_5, B.hand(3n, eL_Part(parts), t, Some{to_3}, _, List.get(&2, B.Cell, B.cells_of(e_Work(w)), to_3), e_Rot(dir_4), f, item_5, e_Work(w))}} == eM_Sent(B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, B.Sent>}
          %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {Some{B.Sent{1n+k_2, item_5, B.hand(3n, eL_Part(parts), t, Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), List.get(&2, B.Cell, _, to_3), e_Rot(dir_4), f, item_5, e_Work(w))}} == eM_Sent(B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, B.Sent>}
          %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, eL_Cell(B.cells_of(w)), to_3), eM_Cell(List.get(&2, B.Cell, B.cells_of(w), to_3)), get_Cell(B.cells_of(w), to_3)) : {Some{B.Sent{1n+k_2, item_5, B.hand(3n, eL_Part(parts), t, Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), _, e_Rot(dir_4), f, item_5, e_Work(w))}} == eM_Sent(B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, B.Sent>}
          %Equal.sym(B.Work, B.hand(3n, eL_Part(parts), t, Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), eM_Cell(List.get(&2, B.Cell, B.cells_of(w), to_3)), e_Rot(dir_4), f, item_5, e_Work(w)), e_Work(B.hand(3n, parts, t, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w)), same_hand(3n, parts, t, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w)) : {Some{B.Sent{1n+k_2, item_5, _}} == eM_Sent(B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, B.Sent>}
          {==}

def same_unload(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work) -> {B.unload(eL_Part(parts), t, me, eL_Way(near), turn, e_Offer(o), e_Work(w)) == eM_Sent(B.unload(parts, t, me, near, turn, o, w)) : Maybe<&2, B.Sent>}:
  %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {B.emit(B.scan(eL_Way(near), turn, eL_Part(parts), _, B.plain(me), e_Offer(o)), eL_Part(parts), t, B.plain(me), e_Work(w)) == eM_Sent(B.unload(parts, t, me, near, turn, o, w)) : Maybe<&2, B.Sent>}
  %Equal.sym(Maybe<&2, B.Found>, B.scan(eL_Way(near), turn, eL_Part(parts), eL_Cell(B.cells_of(w)), B.plain(me), e_Offer(o)), eM_Found(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o)), same_scan(near, turn, parts, B.cells_of(w), B.plain(me), o)) : {B.emit(_, eL_Part(parts), t, B.plain(me), e_Work(w)) == eM_Sent(B.unload(parts, t, me, near, turn, o, w)) : Maybe<&2, B.Sent>}
  same_emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w)

def same_silicon_only() -> {B.silicon_only() == e_Offer(B.silicon_only()) : B.Offer}:
  same_only(M.Silicon{}, None{})

def same_crafted(+out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work) -> {B.crafted(eM_Sent(out), coal, sand, made, progress, turn, e_Work(w)) == e_Moved(B.crafted(out, coal, sand, made, progress, turn, w)) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          {==}

def same_heat(+unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {B.heat(unfinished, coal, sand, made, progress, full, turn, eL_Part(parts), t, me, eL_Way(near), e_Work(w)) == e_Moved(B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w)) : B.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(B.Offer, B.silicon_only(), e_Offer(B.silicon_only()), same_silicon_only()) : {B.crafted(B.unload(eL_Part(parts), t, me, eL_Way(near), turn, _, e_Work(w)), coal, sand, made, M.within((progress - full : U32)), turn, e_Work(w)) == e_Moved(B.heat(False{}, coal, sand, made, progress, full, turn, parts, t, me, near, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(eL_Part(parts), t, me, eL_Way(near), turn, e_Offer(B.silicon_only()), e_Work(w)), eM_Sent(B.unload(parts, t, me, near, turn, B.silicon_only(), w)), same_unload(parts, t, me, near, turn, B.silicon_only(), w)) : {B.crafted(_, coal, sand, made, M.within((progress - full : U32)), turn, e_Work(w)) == e_Moved(B.heat(False{}, coal, sand, made, progress, full, turn, parts, t, me, near, w)) : B.Moved}
      same_crafted(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, M.within((progress - full : U32)), turn, w)

def same_cook(+ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {B.cook(ready, coal, sand, made, progress, turn, gain, full, eL_Part(parts), t, me, eL_Way(near), e_Work(w)) == e_Moved(B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w)) : B.Moved}:
  match ready:
    case True{}:
      match coal:
        case 0n:
          {==}
        case 1n++n_1:
          match sand:
            case 0n:
              {==}
            case 1n++n_2:
              match n_2:
                case 0n:
                  {==}
                case 1n++n_4:
                  same_heat(U32.is_lt(M.rounded((progress + gain : U32)), full), n_1, n_4, made, M.rounded((progress + gain : U32)), full, turn, parts, t, me, near, w)
    case False{}:
      {==}

def same_dumped(+out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work) -> {B.dumped(eM_Sent(out), coal, sand, made, progress, turn, e_Work(w)) == e_Moved(B.dumped(out, coal, sand, made, progress, turn, w)) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          {==}

def same_dump(+fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: B.Moved) -> {B.dump(fire, eL_Part(parts), t, me, eL_Way(near), e_Moved(r)) == e_Moved(B.dump(fire, parts, t, me, near, r)) : B.Moved}:
  match fire:
    case True{}:
      match r:
        case B.Moved{+cell_1, +work_2}:
          match cell_1:
            case B.Belt{+load_3, +low_4, +nap_5}:
              {==}
            case B.Smelt{+coal_6, +sand_7, +made_8, +progress_9, +turn_10}:
              match made_8:
                case 0n:
                  {==}
                case 1n++n_11:
                  %Equal.sym(B.Offer, B.silicon_only(), e_Offer(B.silicon_only()), same_silicon_only()) : {B.dumped(B.unload(eL_Part(parts), t, me, eL_Way(near), turn_10, _, e_Work(work_2)), coal_6, sand_7, n_11, progress_9, turn_10, e_Work(work_2)) == e_Moved(B.dump(True{}, parts, t, me, near, B.Moved{B.Smelt{coal_6, sand_7, 1n+n_11, progress_9, turn_10}, work_2})) : B.Moved}
                  %Equal.sym(Maybe<&2, B.Sent>, B.unload(eL_Part(parts), t, me, eL_Way(near), turn_10, e_Offer(B.silicon_only()), e_Work(work_2)), eM_Sent(B.unload(parts, t, me, near, turn_10, B.silicon_only(), work_2)), same_unload(parts, t, me, near, turn_10, B.silicon_only(), work_2)) : {B.dumped(_, coal_6, sand_7, n_11, progress_9, turn_10, e_Work(work_2)) == e_Moved(B.dump(True{}, parts, t, me, near, B.Moved{B.Smelt{coal_6, sand_7, 1n+n_11, progress_9, turn_10}, work_2})) : B.Moved}
                  same_dumped(B.unload(parts, t, me, near, turn_10, B.silicon_only(), work_2), coal_6, sand_7, n_11, progress_9, turn_10, work_2)
            case B.Held{+item_12, +from_13, +gate_14, +age_15, +sand_16, +coal_17, +silicon_18}:
              {==}
            case B.Lanes{+seen_19, +e_20, +n_21, +w_22, +s_23}:
              {==}
            case B.Stock{+sand_24, +coal_25, +silicon_26, +take_27, +turn_28, +buffer_29, +count_30, +had_31}:
              {==}
            case B.Flips{+e_32, +n_33, +w_34, +s_35}:
              {==}
            case B.Lift{+timer_36, +last_37, +partners_38}:
              {==}
            case B.Tray{+last_39, +count_40, +full_41, +cool_42, +warm_43, +turn_44}:
              {==}
            case B.Still{}:
              {==}
    case False{}:
      {==}

def same_emptied(+item: M.Item, +k: Nat, +sand: Nat, +coal: Nat, +silicon: Nat) -> {B.emptied(item, k, sand, coal, silicon) == e_Cell(B.emptied(item, k, sand, coal, silicon)) : B.Cell}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_slow(+p: Maybe<&2, B.Part>) -> {B.slow(eM_Part(p)) == B.slow(p) : Bool}:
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

def same_hub_send(+go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {B.hub_send(go, eL_Part(parts), t, me, item, from, gate, age, sand, coal, silicon, k, to, e_Rot(dir), e_Work(w)) == e_Moved(B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}:
  match go:
    case True{}:
      %Equal.sym(B.Cell, B.emptied(item, 1n+k, sand, coal, silicon), e_Cell(B.emptied(item, 1n+k, sand, coal, silicon)), same_emptied(item, 1n+k, sand, coal, silicon)) : {B.Moved{_, B.hand(3n, eL_Part(parts), t, Some{to}, List.get(&2, B.Part, eL_Part(parts), to), List.get(&2, B.Cell, B.cells_of(e_Work(w)), to), e_Rot(dir), B.plain(me), item, e_Work(w))} == e_Moved(B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), to), eM_Part(List.get(&2, B.Part, parts, to)), get_Part(parts, to)) : {B.Moved{e_Cell(B.emptied(item, 1n+k, sand, coal, silicon)), B.hand(3n, eL_Part(parts), t, Some{to}, _, List.get(&2, B.Cell, B.cells_of(e_Work(w)), to), e_Rot(dir), B.plain(me), item, e_Work(w))} == e_Moved(B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}
      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {B.Moved{e_Cell(B.emptied(item, 1n+k, sand, coal, silicon)), B.hand(3n, eL_Part(parts), t, Some{to}, eM_Part(List.get(&2, B.Part, parts, to)), List.get(&2, B.Cell, _, to), e_Rot(dir), B.plain(me), item, e_Work(w))} == e_Moved(B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, eL_Cell(B.cells_of(w)), to), eM_Cell(List.get(&2, B.Cell, B.cells_of(w), to)), get_Cell(B.cells_of(w), to)) : {B.Moved{e_Cell(B.emptied(item, 1n+k, sand, coal, silicon)), B.hand(3n, eL_Part(parts), t, Some{to}, eM_Part(List.get(&2, B.Part, parts, to)), _, e_Rot(dir), B.plain(me), item, e_Work(w))} == e_Moved(B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}
      %Equal.sym(B.Work, B.hand(3n, eL_Part(parts), t, Some{to}, eM_Part(List.get(&2, B.Part, parts, to)), eM_Cell(List.get(&2, B.Cell, B.cells_of(w), to)), e_Rot(dir), B.plain(me), item, e_Work(w)), e_Work(B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w)), same_hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w)) : {B.Moved{e_Cell(B.emptied(item, 1n+k, sand, coal, silicon)), _} == e_Moved(B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}
      {==}
    case False{}:
      {==}

def same_hub_go(+got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work) -> {B.hub_go(eM_Found(got), eL_Part(parts), t, me, item, from, gate, age, sand, coal, silicon, e_Work(w)) == e_Moved(B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w)) : B.Moved}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), to_3), eM_Part(List.get(&2, B.Part, parts, to_3)), get_Part(parts, to_3)) : {B.hub_send((Nat.is_le(8n, age) || Bool.not(B.slow(_))), eL_Part(parts), t, me, item, from, gate, age, sand, coal, silicon, k_2, to_3, e_Rot(dir_4), e_Work(w)) == e_Moved(B.hub_go(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, me, item, from, gate, age, sand, coal, silicon, w)) : B.Moved}
          %Equal.sym(Bool, B.slow(eM_Part(List.get(&2, B.Part, parts, to_3))), B.slow(List.get(&2, B.Part, parts, to_3)), same_slow(List.get(&2, B.Part, parts, to_3))) : {B.hub_send((Nat.is_le(8n, age) || Bool.not(_)), eL_Part(parts), t, me, item, from, gate, age, sand, coal, silicon, k_2, to_3, e_Rot(dir_4), e_Work(w)) == e_Moved(B.hub_go(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, me, item, from, gate, age, sand, coal, silicon, w)) : B.Moved}
          same_hub_send((Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to_3)))), parts, t, me, item, from, gate, age, sand, coal, silicon, k_2, to_3, dir_4, w)

def same_hub(+held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {B.hub(held, from, gate, age, sand, coal, silicon, eL_Part(parts), t, me, eL_Way(near), e_Work(w)) == e_Moved(B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : B.Moved}:
  match held:
    case None{}:
      {==}
    case Some{+y_1}:
      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {B.hub_go(B.scan(eL_Way(near), B.cycle(y_1, sand, coal, silicon), eL_Part(parts), _, B.plain(me), B.only(y_1, B.skip_if(gate, from))), eL_Part(parts), t, me, y_1, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, e_Work(w)) == e_Moved(B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : B.Moved}
      %Equal.sym(B.Offer, B.only(y_1, B.skip_if(gate, from)), e_Offer(B.only(y_1, B.skip_if(gate, from))), same_only(y_1, B.skip_if(gate, from))) : {B.hub_go(B.scan(eL_Way(near), B.cycle(y_1, sand, coal, silicon), eL_Part(parts), eL_Cell(B.cells_of(w)), B.plain(me), _), eL_Part(parts), t, me, y_1, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, e_Work(w)) == e_Moved(B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Found>, B.scan(eL_Way(near), B.cycle(y_1, sand, coal, silicon), eL_Part(parts), eL_Cell(B.cells_of(w)), B.plain(me), e_Offer(B.only(y_1, B.skip_if(gate, from)))), eM_Found(B.scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from)))), same_scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from)))) : {B.hub_go(_, eL_Part(parts), t, me, y_1, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, e_Work(w)) == e_Moved(B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : B.Moved}
      same_hub_go(B.scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from))), parts, t, me, y_1, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w)

def same_ripe_give(+ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {B.ripe_give(ripe, eL_Part(parts), t, to, e_Rot(dir), f, item, e_Work(w)) == eM_Work(B.ripe_give(ripe, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}:
  match ripe:
    case True{}:
      same_give(parts, t, to, dir, f, item, w)
    case False{}:
      {==}

def e_Passed(x: B.Passed) -> B.Passed:
  match x:
    case B.Passed{rest, work}:
      B.Passed{rest, e_Work(work)}

def same_lane_go(+got: Maybe<&2, B.Work>, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work) -> {B.lane_go(eM_Work(got), item, age, rest, e_Work(w)) == e_Passed(B.lane_go(got, item, age, rest, w)) : B.Passed}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_lane(+q: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work) -> {B.lane(q, wait, eL_Part(parts), t, to, e_Rot(dir), f, e_Work(w)) == e_Passed(B.lane(q, wait, parts, t, to, dir, f, w)) : B.Passed}:
  match q:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Parcel{+item_3, +age_4}:
          %Equal.sym(Maybe<&2, B.Work>, B.ripe_give(Nat.is_le(wait, age_4), eL_Part(parts), t, to, e_Rot(dir), f, item_3, e_Work(w)), eM_Work(B.ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w)), same_ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w)) : {B.lane_go(_, item_3, age_4, r_2, e_Work(w)) == e_Passed(B.lane(Con{B.Parcel{item_3, age_4}, r_2}, wait, parts, t, to, dir, f, w)) : B.Passed}
          same_lane_go(B.ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w), item_3, age_4, r_2, w)

def same_bridge_out(+beat: Bool, +q: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {B.bridge_out(beat, q, eL_Part(parts), t, me, to, e_Rot(dir), e_Work(w)) == e_Passed(B.bridge_out(beat, q, parts, t, me, to, dir, w)) : B.Passed}:
  match beat:
    case True{}:
      same_lane(q, 74n, parts, t, Some{to}, dir, B.linked(me), w)
    case False{}:
      {==}

def same_bridge_done(+ps: B.Passed, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat) -> {B.bridge_done(e_Passed(ps), sand, coal, silicon, take, turn) == e_Moved(B.bridge_done(ps, sand, coal, silicon, take, turn)) : B.Moved}:
  match ps:
    case B.Passed{+rest_1, +work_2}:
      {==}

def same_bridge(+tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {B.bridge(tk, buffer, turn, eL_Part(parts), t, me, to, e_Rot(dir), e_Work(w)) == e_Moved(B.bridge(tk, buffer, turn, parts, t, me, to, dir, w)) : B.Moved}:
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      %Equal.sym(B.Passed, B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), eL_Part(parts), t, me, to, e_Rot(dir), e_Work(w)), e_Passed(B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w)), same_bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w)) : {B.bridge_done(_, sand_2, coal_3, silicon_4, take_5, turn) == e_Moved(B.bridge(B.Taken{item_1, sand_2, coal_3, silicon_4, take_5}, buffer, turn, parts, t, me, to, dir, w)) : B.Moved}
      same_bridge_done(B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w), sand_2, coal_3, silicon_4, take_5, turn)

def same_phase_back(+got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work) -> {B.phase_back(eM_Work(got), i, sand, coal, silicon, take, turn, count, e_Work(w)) == e_Moved(B.phase_back(got, i, sand, coal, silicon, take, turn, count, w)) : B.Moved}:
  match got:
    case None{}:
      %Equal.sym(B.Cell, B.stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{}), e_Cell(B.stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{})), same_stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{})) : {B.Moved{_, e_Work(w)} == e_Moved(B.phase_back(None{}, i, sand, coal, silicon, take, turn, count, w)) : B.Moved}
      {==}
    case Some{+y_1}:
      {==}

def same_phase_sent(+tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {B.phase_sent(tk, count, turn, eL_Part(parts), t, me, to, e_Rot(dir), e_Work(w)) == e_Moved(B.phase_sent(tk, count, turn, parts, t, me, to, dir, w)) : B.Moved}:
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      match item_1:
        case None{}:
          {==}
        case Some{+y_6}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(eL_Part(parts), t, Some{to}, e_Rot(dir), B.linked(me), y_6, e_Work(w)), eM_Work(B.give(parts, t, Some{to}, dir, B.linked(me), y_6, w)), same_give(parts, t, Some{to}, dir, B.linked(me), y_6, w)) : {B.phase_back(_, y_6, sand_2, coal_3, silicon_4, take_5, turn, count, e_Work(w)) == e_Moved(B.phase_sent(B.Taken{Some{y_6}, sand_2, coal_3, silicon_4, take_5}, count, turn, parts, t, me, to, dir, w)) : B.Moved}
          same_phase_back(B.give(parts, t, Some{to}, dir, B.linked(me), y_6, w), y_6, sand_2, coal_3, silicon_4, take_5, turn, count, w)

def same_phase_go(+now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {B.phase_go(now, count, take, sand, coal, silicon, turn, eL_Part(parts), t, me, to, e_Rot(dir), e_Work(w)) == e_Moved(B.phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w)) : B.Moved}:
  match now:
    case True{}:
      same_phase_sent(B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w)
    case False{}:
      {==}

def same_stock_less(+item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat) -> {B.stock_less(item, sand, coal, silicon, take, turn, buffer, count) == e_Cell(B.stock_less(item, sand, coal, silicon, take, turn, buffer, count)) : B.Cell}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_out_go(+s: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +w: B.Work) -> {B.out_go(eM_Sent(s), sand, coal, silicon, take, turn, buffer, count, e_Work(w)) == e_Moved(B.out_go(s, sand, coal, silicon, take, turn, buffer, count, w)) : B.Moved}:
  match s:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          %Equal.sym(B.Cell, B.stock_less(item_3, sand, coal, silicon, take, turn_2, buffer, count), e_Cell(B.stock_less(item_3, sand, coal, silicon, take, turn_2, buffer, count)), same_stock_less(item_3, sand, coal, silicon, take, turn_2, buffer, count)) : {B.Moved{_, e_Work(work_4)} == e_Moved(B.out_go(Some{B.Sent{turn_2, item_3, work_4}}, sand, coal, silicon, take, turn, buffer, count, w)) : B.Moved}
          {==}

def same_hand_out(+sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +open: B.Sides, +near: +List<B.Way>, +w: B.Work) -> {B.hand_out(sand, coal, silicon, take, turn, buffer, count, eL_Part(parts), t, me, e_Sides(open), eL_Way(near), e_Work(w)) == e_Moved(B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : B.Moved}:
  %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {B.out_go(B.emit(B.scan(eL_Way(near), turn, eL_Part(parts), _, B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), e_Sides(open), None{}}), eL_Part(parts), t, B.plain(me), e_Work(w)), sand, coal, silicon, take, turn, buffer, count, e_Work(w)) == e_Moved(B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : B.Moved}
  %Equal.sym(Maybe<&2, B.Found>, B.scan(eL_Way(near), turn, eL_Part(parts), eL_Cell(B.cells_of(w)), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), e_Sides(open), None{}}), eM_Found(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}})), same_scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}})) : {B.out_go(B.emit(_, eL_Part(parts), t, B.plain(me), e_Work(w)), sand, coal, silicon, take, turn, buffer, count, e_Work(w)) == e_Moved(B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : B.Moved}
  %Equal.sym(Maybe<&2, B.Sent>, B.emit(eM_Found(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}})), eL_Part(parts), t, B.plain(me), e_Work(w)), eM_Sent(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w)), same_emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w)) : {B.out_go(_, sand, coal, silicon, take, turn, buffer, count, e_Work(w)) == e_Moved(B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : B.Moved}
  same_out_go(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), sand, coal, silicon, take, turn, buffer, count, w)

def same_span(+to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.span(eM_Way(to), phase, powered, e_Sides(open), eL_Way(near), sand, coal, silicon, take, turn, buffer, count, had, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w)) : B.Moved}:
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
              same_bridge(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, to_2, dir_3, w)

def same_gives(+c: Maybe<&2, B.Cell>, +item: M.Item) -> {B.gives(eM_Cell(c), item) == B.gives(c, item) : Bool}:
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

def same_gives_at(+p: Maybe<&2, B.Part>, +c: Maybe<&2, B.Cell>, +item: M.Item) -> {B.gives_at(eM_Part(p), eM_Cell(c), item) == B.gives_at(p, c, item) : Bool}:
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
                  {==}
                case B.Still{}:
                  {==}
        case B.Sink{}:
          same_gives(c, item)
        case B.Fixed{}:
          same_gives(c, item)

def same_load_of(+c: Maybe<&2, B.Cell>, +item: M.Item) -> {B.load_of(eM_Cell(c), item) == B.load_of(c, item) : Nat}:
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

def e_Stat(x: B.Stat) -> B.Stat:
  match x:
    case B.Stat{to, dir, used, load, gives, takes}:
      B.Stat{to, e_Rot(dir), used, load, gives, takes}

def eL_Stat(xs: +List<B.Stat>) -> +List<B.Stat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Stat(x) <> eL_Stat(r)

def same_stats(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> {B.stats(eL_Partner(ps), eL_Part(parts), eL_Cell(cells), me, item) == eL_Stat(B.stats(ps, parts, cells, me, item)) : +List<B.Stat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Partner{+to_3, +dir_4, +used_5}:
          %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, eL_Cell(cells), to_3), eM_Cell(List.get(&2, B.Cell, cells, to_3)), get_Cell(cells, to_3)) : {Con{B.Stat{to_3, e_Rot(dir_4), used_5, B.load_of(_, item), B.gives_at(List.get(&2, B.Part, eL_Part(parts), to_3), _, item), B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_3}, List.get(&2, B.Part, eL_Part(parts), to_3), _, e_Rot(dir_4), B.plain(me), item)}, B.stats(eL_Partner(r_2), eL_Part(parts), eL_Cell(cells), me, item)} == eL_Stat(B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          %Equal.sym(Nat, B.load_of(eM_Cell(List.get(&2, B.Cell, cells, to_3)), item), B.load_of(List.get(&2, B.Cell, cells, to_3), item), same_load_of(List.get(&2, B.Cell, cells, to_3), item)) : {Con{B.Stat{to_3, e_Rot(dir_4), used_5, _, B.gives_at(List.get(&2, B.Part, eL_Part(parts), to_3), eM_Cell(List.get(&2, B.Cell, cells, to_3)), item), B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_3}, List.get(&2, B.Part, eL_Part(parts), to_3), eM_Cell(List.get(&2, B.Cell, cells, to_3)), e_Rot(dir_4), B.plain(me), item)}, B.stats(eL_Partner(r_2), eL_Part(parts), eL_Cell(cells), me, item)} == eL_Stat(B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), to_3), eM_Part(List.get(&2, B.Part, parts, to_3)), get_Part(parts, to_3)) : {Con{B.Stat{to_3, e_Rot(dir_4), used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(_, eM_Cell(List.get(&2, B.Cell, cells, to_3)), item), B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_3}, _, eM_Cell(List.get(&2, B.Cell, cells, to_3)), e_Rot(dir_4), B.plain(me), item)}, B.stats(eL_Partner(r_2), eL_Part(parts), eL_Cell(cells), me, item)} == eL_Stat(B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          %Equal.sym(Bool, B.gives_at(eM_Part(List.get(&2, B.Part, parts, to_3)), eM_Cell(List.get(&2, B.Cell, cells, to_3)), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), same_gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item)) : {Con{B.Stat{to_3, e_Rot(dir_4), used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), _, B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), eM_Cell(List.get(&2, B.Cell, cells, to_3)), e_Rot(dir_4), B.plain(me), item)}, B.stats(eL_Partner(r_2), eL_Part(parts), eL_Cell(cells), me, item)} == eL_Stat(B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), eM_Cell(List.get(&2, B.Cell, cells, to_3)), e_Rot(dir_4), B.plain(me), item), B.accepts(3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item), same_accepts(3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item)) : {Con{B.Stat{to_3, e_Rot(dir_4), used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), _}, B.stats(eL_Partner(r_2), eL_Part(parts), eL_Cell(cells), me, item)} == eL_Stat(B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          %Equal.sym(+List<B.Stat>, B.stats(eL_Partner(r_2), eL_Part(parts), eL_Cell(cells), me, item), eL_Stat(B.stats(r_2, parts, cells, me, item)), same_stats(r_2, parts, cells, me, item)) : {Con{B.Stat{to_3, e_Rot(dir_4), used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), B.accepts(3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item)}, _} == eL_Stat(B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          {==}

def same_distinct(+ss: +List<B.Stat>, +giver: Bool, +taker: Bool) -> {B.distinct(eL_Stat(ss), giver, taker) == B.distinct(ss, giver, taker) : Bool}:
  match ss:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Stat{+to_3, +dir_4, +used_5, +load_6, +gives_7, +takes_8}:
          %Equal.sym(Bool, B.distinct(eL_Stat(r_2), (giver || gives_7), (taker || takes_8)), B.distinct(r_2, (giver || gives_7), (taker || takes_8)), same_distinct(r_2, (giver || gives_7), (taker || takes_8))) : {(((giver && takes_8) || (taker && gives_7)) || _) == B.distinct(Con{B.Stat{to_3, dir_4, used_5, load_6, gives_7, takes_8}, r_2}, giver, taker) : Bool}
          {==}

def e_Chosen(x: B.Chosen) -> B.Chosen:
  match x:
    case B.Chosen{item, stats}:
      B.Chosen{item, eL_Stat(stats)}

def eM_Chosen(x: Maybe<&2, B.Chosen>) -> Maybe<&2, B.Chosen>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Chosen(y)}

def same_chosen(+yes: Bool, +item: M.Item, +ss: +List<B.Stat>) -> {B.chosen(yes, item, eL_Stat(ss)) == eM_Chosen(B.chosen(yes, item, ss)) : Maybe<&2, B.Chosen>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def same_try(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> {B.try(eL_Partner(ps), eL_Part(parts), eL_Cell(cells), me, item) == eM_Chosen(B.try(ps, parts, cells, me, item)) : Maybe<&2, B.Chosen>}:
  %Equal.sym(+List<B.Stat>, B.stats(eL_Partner(ps), eL_Part(parts), eL_Cell(cells), me, item), eL_Stat(B.stats(ps, parts, cells, me, item)), same_stats(ps, parts, cells, me, item)) : {B.chosen(B.distinct(_, False{}, False{}), item, _) == eM_Chosen(B.try(ps, parts, cells, me, item)) : Maybe<&2, B.Chosen>}
  %Equal.sym(Bool, B.distinct(eL_Stat(B.stats(ps, parts, cells, me, item)), False{}, False{}), B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{}), same_distinct(B.stats(ps, parts, cells, me, item), False{}, False{})) : {B.chosen(_, item, eL_Stat(B.stats(ps, parts, cells, me, item))) == eM_Chosen(B.try(ps, parts, cells, me, item)) : Maybe<&2, B.Chosen>}
  same_chosen(B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{}), item, B.stats(ps, parts, cells, me, item))

def chosen3(a: Maybe<&2, B.Chosen>, b: Maybe<&2, B.Chosen>, c: Maybe<&2, B.Chosen>) ->
    {B.or_try(eM_Chosen(a), u => B.or_try(eM_Chosen(b), v => eM_Chosen(c))) == eM_Chosen(B.or_try(a, u => B.or_try(b, v => c))) : Maybe<&2, B.Chosen>}:
  match a b:
    case Some{x} b:
      {==}
    case None{} Some{x}:
      {==}
    case None{} None{}:
      {==}

def same_choose(set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) ->
    {B.choose(set, last, eL_Partner(ps), eL_Part(parts), eL_Cell(cells), me) == eM_Chosen(B.choose(set, last, ps, parts, cells, me)) : Maybe<&2, B.Chosen>}:
  match set:
    case Some{+i}:
      same_try(ps, parts, cells, me, i)
    case None{}:
      +x = {B.after_item(last) : M.Item}
      +y = {B.after_item(B.after_item(last)) : M.Item}
      +a = {B.try(ps, parts, cells, me, x) : Maybe<&2, B.Chosen>}
      +b = {B.try(ps, parts, cells, me, y) : Maybe<&2, B.Chosen>}
      +c = {B.try(ps, parts, cells, me, last) : Maybe<&2, B.Chosen>}
      +nb = {B.try(eL_Partner(ps), eL_Part(parts), eL_Cell(cells), me, y) : Maybe<&2, B.Chosen>}
      +nc = {B.try(eL_Partner(ps), eL_Part(parts), eL_Cell(cells), me, last) : Maybe<&2, B.Chosen>}
      +end = {eM_Chosen(B.or_try(a, u => B.or_try(b, v => c))) : Maybe<&2, B.Chosen>}
      %Equal.sym(Maybe<&2, B.Chosen>, B.try(eL_Partner(ps), eL_Part(parts), eL_Cell(cells), me, x), eM_Chosen(a), same_try(ps, parts, cells, me, x)) :
        {B.or_try(_, u => B.or_try(nb, v => nc)) == end : Maybe<&2, B.Chosen>}
      %Equal.sym(Maybe<&2, B.Chosen>, nb, eM_Chosen(b), same_try(ps, parts, cells, me, y)) :
        {B.or_try(eM_Chosen(a), u => B.or_try(_, v => nc)) == end : Maybe<&2, B.Chosen>}
      %Equal.sym(Maybe<&2, B.Chosen>, nc, eM_Chosen(c), same_try(ps, parts, cells, me, last)) :
        {B.or_try(eM_Chosen(a), u => B.or_try(eM_Chosen(b), v => _)) == end : Maybe<&2, B.Chosen>}
      chosen3(a, b, c)

def same_bump(+ss: +List<B.Stat>) -> {B.bump(eL_Stat(ss)) == eL_Stat(B.bump(ss)) : +List<B.Stat>}:
  match ss:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Stat{+to_3, +dir_4, +used_5, +load_6, +gives_7, +takes_8}:
          %Equal.sym(+List<B.Stat>, B.bump(eL_Stat(r_2)), eL_Stat(B.bump(r_2)), same_bump(r_2)) : {Con{B.Stat{to_3, e_Rot(dir_4), 1n+used_5, load_6, gives_7, takes_8}, _} == eL_Stat(B.bump(Con{B.Stat{to_3, dir_4, used_5, load_6, gives_7, takes_8}, r_2})) : +List<B.Stat>}
          {==}

def same_before(+a: B.Stat, +b: B.Stat) -> {B.before(e_Stat(a), e_Stat(b)) == B.before(a, b) : Bool}:
  match a:
    case B.Stat{+to_1, +dir_2, +used_3, +load_4, +gives_5, +takes_6}:
      match b:
        case B.Stat{+to_7, +dir_8, +used_9, +load_10, +gives_11, +takes_12}:
          {==}

def ins_at(yes: Bool, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, +a: +List<B.Stat>, +b: +List<B.Stat>, h: {a == eL_Stat(b) : +List<B.Stat>}) ->
    {B.ins(yes, e_Stat(x), e_Stat(e), eL_Stat(rest), u => a) == eL_Stat(B.ins(yes, x, e, rest, u => b)) : +List<B.Stat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      Equal.cong(+List<B.Stat>, +List<B.Stat>, t => e_Stat(e) <> t, a, eL_Stat(b), h)

def same_insert(+x: B.Stat, sorted: +List<B.Stat>) -> {B.insert(e_Stat(x), eL_Stat(sorted)) == eL_Stat(B.insert(x, sorted)) : +List<B.Stat>}:
  match sorted:
    case Nil{}:
      {==}
    case Con{+e, +rest}:
      +a = {B.insert(e_Stat(x), eL_Stat(rest)) : +List<B.Stat>}
      +b = {B.insert(x, rest) : +List<B.Stat>}
      %Equal.sym(Bool, B.before(e_Stat(x), e_Stat(e)), B.before(x, e), same_before(x, e)) :
        {B.ins(_, e_Stat(x), e_Stat(e), eL_Stat(rest), u => a) == eL_Stat(B.ins(B.before(x, e), x, e, rest, u => b)) : +List<B.Stat>}
      ins_at(B.before(x, e), x, e, rest, a, b, same_insert(x, rest))

def same_sort(+ss: +List<B.Stat>, +acc: +List<B.Stat>) -> {B.sort(eL_Stat(ss), eL_Stat(acc)) == eL_Stat(B.sort(ss, acc)) : +List<B.Stat>}:
  match ss:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(+List<B.Stat>, B.insert(e_Stat(x_1), eL_Stat(acc)), eL_Stat(B.insert(x_1, acc)), same_insert(x_1, acc)) : {B.sort(eL_Stat(r_2), _) == eL_Stat(B.sort(Con{x_1, r_2}, acc)) : +List<B.Stat>}
      same_sort(r_2, B.insert(x_1, acc))

def same_takes_of(+s: B.Stat) -> {B.takes_of(e_Stat(s)) == B.takes_of(s) : Bool}:
  match s:
    case B.Stat{+to_1, +dir_2, +used_3, +load_4, +gives_5, +takes_6}:
      {==}

def same_gives_of(+s: B.Stat) -> {B.gives_of(e_Stat(s)) == B.gives_of(s) : Bool}:
  match s:
    case B.Stat{+to_1, +dir_2, +used_3, +load_4, +gives_5, +takes_6}:
      {==}

def eM_Stat(x: Maybe<&2, B.Stat>) -> Maybe<&2, B.Stat>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Stat(y)}

def first_at(yes: Bool, +s: B.Stat, +a: Maybe<&2, B.Stat>, +b: Maybe<&2, B.Stat>, h: {a == eM_Stat(b) : Maybe<&2, B.Stat>}) ->
    {B.first_if(yes, e_Stat(s), u => a) == eM_Stat(B.first_if(yes, s, u => b)) : Maybe<&2, B.Stat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      h

def same_first_taker(ss: +List<B.Stat>) -> {B.first_taker(eL_Stat(ss)) == eM_Stat(B.first_taker(ss)) : Maybe<&2, B.Stat>}:
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +rest}:
      +a = {B.first_taker(eL_Stat(rest)) : Maybe<&2, B.Stat>}
      +b = {B.first_taker(rest) : Maybe<&2, B.Stat>}
      %Equal.sym(Bool, B.takes_of(e_Stat(s)), B.takes_of(s), same_takes_of(s)) :
        {B.first_if(_, e_Stat(s), u => a) == eM_Stat(B.first_if(B.takes_of(s), s, u => b)) : Maybe<&2, B.Stat>}
      first_at(B.takes_of(s), s, a, b, same_first_taker(rest))

def same_last_if(+later: Maybe<&2, B.Stat>, +yes: Bool, +s: B.Stat) -> {B.last_if(eM_Stat(later), yes, e_Stat(s)) == eM_Stat(B.last_if(later, yes, s)) : Maybe<&2, B.Stat>}:
  match later:
    case None{}:
      match yes:
        case True{}:
          {==}
        case False{}:
          {==}
    case Some{+y_1}:
      {==}

def same_last_giver(+ss: +List<B.Stat>) -> {B.last_giver(eL_Stat(ss)) == eM_Stat(B.last_giver(ss)) : Maybe<&2, B.Stat>}:
  match ss:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Maybe<&2, B.Stat>, B.last_giver(eL_Stat(r_2)), eM_Stat(B.last_giver(r_2)), same_last_giver(r_2)) : {B.last_if(_, B.gives_of(e_Stat(x_1)), e_Stat(x_1)) == eM_Stat(B.last_giver(Con{x_1, r_2})) : Maybe<&2, B.Stat>}
      %Equal.sym(Bool, B.gives_of(e_Stat(x_1)), B.gives_of(x_1), same_gives_of(x_1)) : {B.last_if(eM_Stat(B.last_giver(r_2)), _, e_Stat(x_1)) == eM_Stat(B.last_giver(Con{x_1, r_2})) : Maybe<&2, B.Stat>}
      same_last_if(B.last_giver(r_2), B.gives_of(x_1), x_1)

def same_kept(+ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>) -> {B.kept(eL_Stat(ss), a, b) == eL_Partner(B.kept(ss, a, b)) : +List<B.Partner>}:
  match ss:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Stat{+to_3, +dir_4, +used_5, +load_6, +gives_7, +takes_8}:
          %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(r_2), a, b), eL_Partner(B.kept(r_2, a, b)), same_kept(r_2, a, b)) : {Con{B.Partner{to_3, e_Rot(dir_4), B.zero_if((B.is_at(a, to_3) || B.is_at(b, to_3)), used_5)}, _} == eL_Partner(B.kept(Con{B.Stat{to_3, dir_4, used_5, load_6, gives_7, takes_8}, r_2}, a, b)) : +List<B.Partner>}
          {==}

def same_below(+ps: +List<B.Partner>, +u: Nat) -> {B.below(eL_Partner(ps), u) == B.below(ps, u) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Partner{+to_3, +dir_4, +used_5}:
          %Equal.sym(Nat, B.below(eL_Partner(r_2), u), B.below(r_2, u), same_below(r_2, u)) : {Nat.add(M.ones(Nat.is_lt(used_5, u)), _) == B.below(Con{B.Partner{to_3, dir_4, used_5}, r_2}, u) : Nat}
          {==}

def same_ranks.go(+ps: +List<B.Partner>, +all: +List<B.Partner>) -> {B.ranks.go(eL_Partner(ps), eL_Partner(all)) == eL_Partner(B.ranks.go(ps, all)) : +List<B.Partner>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Partner{+to_3, +dir_4, +used_5}:
          %Equal.sym(Nat, B.below(eL_Partner(all), used_5), B.below(all, used_5), same_below(all, used_5)) : {Con{B.Partner{to_3, e_Rot(dir_4), _}, B.ranks.go(eL_Partner(r_2), eL_Partner(all))} == eL_Partner(B.ranks.go(Con{B.Partner{to_3, dir_4, used_5}, r_2}, all)) : +List<B.Partner>}
          %Equal.sym(+List<B.Partner>, B.ranks.go(eL_Partner(r_2), eL_Partner(all)), eL_Partner(B.ranks.go(r_2, all)), same_ranks.go(r_2, all)) : {Con{B.Partner{to_3, e_Rot(dir_4), B.below(all, used_5)}, _} == eL_Partner(B.ranks.go(Con{B.Partner{to_3, dir_4, used_5}, r_2}, all)) : +List<B.Partner>}
          {==}

def same_ranks(+ps: +List<B.Partner>) -> {B.ranks(eL_Partner(ps)) == eL_Partner(B.ranks(ps)) : +List<B.Partner>}:
  same_ranks.go(ps, ps)

def same_less_one(+c: Maybe<&2, B.Cell>, +item: M.Item) -> {B.less_one(eM_Cell(c), item) == eM_Cell(B.less_one(c, item)) : Maybe<&2, B.Cell>}:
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

def same_lifted(+got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work) -> {B.lifted(eM_Work(got), from, to, item, eL_Stat(sorted), now, full, e_Work(w)) == e_Moved(B.lifted(got, from, to, item, sorted, now, full, w)) : B.Moved}:
  match got:
    case None{}:
      %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(sorted), None{}, None{}), eL_Partner(B.kept(sorted, None{}, None{})), same_kept(sorted, None{}, None{})) : {B.Moved{B.Lift{M.lower(now, full), item, B.ranks(_)}, B.lose(e_Work(w))} == e_Moved(B.lifted(None{}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(+List<B.Partner>, B.ranks(eL_Partner(B.kept(sorted, None{}, None{}))), eL_Partner(B.ranks(B.kept(sorted, None{}, None{}))), same_ranks(B.kept(sorted, None{}, None{}))) : {B.Moved{B.Lift{M.lower(now, full), item, _}, B.lose(e_Work(w))} == e_Moved(B.lifted(None{}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(B.Work, B.lose(e_Work(w)), e_Work(B.lose(w)), same_lose(w)) : {B.Moved{B.Lift{M.lower(now, full), item, eL_Partner(B.ranks(B.kept(sorted, None{}, None{})))}, _} == e_Moved(B.lifted(None{}, from, to, item, sorted, now, full, w)) : B.Moved}
      {==}
    case Some{+y_1}:
      %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(sorted), Some{from}, Some{to}), eL_Partner(B.kept(sorted, Some{from}, Some{to})), same_kept(sorted, Some{from}, Some{to})) : {B.Moved{B.Lift{(now - full : U32), item, B.ranks(_)}, B.stored(B.less_one(B.cell_at(B.cells_of(e_Work(y_1)), Some{from}), item), False{}, Some{from}, e_Work(y_1))} == e_Moved(B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(+List<B.Partner>, B.ranks(eL_Partner(B.kept(sorted, Some{from}, Some{to}))), eL_Partner(B.ranks(B.kept(sorted, Some{from}, Some{to}))), same_ranks(B.kept(sorted, Some{from}, Some{to}))) : {B.Moved{B.Lift{(now - full : U32), item, _}, B.stored(B.less_one(B.cell_at(B.cells_of(e_Work(y_1)), Some{from}), item), False{}, Some{from}, e_Work(y_1))} == e_Moved(B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(y_1)), eL_Cell(B.cells_of(y_1)), same_cells_of(y_1)) : {B.Moved{B.Lift{(now - full : U32), item, eL_Partner(B.ranks(B.kept(sorted, Some{from}, Some{to})))}, B.stored(B.less_one(B.cell_at(_, Some{from}), item), False{}, Some{from}, e_Work(y_1))} == e_Moved(B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(B.cells_of(y_1)), Some{from}), eM_Cell(B.cell_at(B.cells_of(y_1), Some{from})), same_cell_at(B.cells_of(y_1), Some{from})) : {B.Moved{B.Lift{(now - full : U32), item, eL_Partner(B.ranks(B.kept(sorted, Some{from}, Some{to})))}, B.stored(B.less_one(_, item), False{}, Some{from}, e_Work(y_1))} == e_Moved(B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Cell>, B.less_one(eM_Cell(B.cell_at(B.cells_of(y_1), Some{from})), item), eM_Cell(B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item)), same_less_one(B.cell_at(B.cells_of(y_1), Some{from}), item)) : {B.Moved{B.Lift{(now - full : U32), item, eL_Partner(B.ranks(B.kept(sorted, Some{from}, Some{to})))}, B.stored(_, False{}, Some{from}, e_Work(y_1))} == e_Moved(B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(B.Work, B.stored(eM_Cell(B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item)), False{}, Some{from}, e_Work(y_1)), e_Work(B.stored(B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item), False{}, Some{from}, y_1)), same_stored(B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item), False{}, Some{from}, y_1)) : {B.Moved{B.Lift{(now - full : U32), item, eL_Partner(B.ranks(B.kept(sorted, Some{from}, Some{to})))}, _} == e_Moved(B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      {==}

def same_moving(+yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.moving(yes, to, e_Rot(dir), from, item, eL_Stat(sorted), now, full, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}:
  match yes:
    case True{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(eL_Part(parts), t, Some{to}, e_Rot(dir), B.plain(me), item, e_Work(w)), eM_Work(B.give(parts, t, Some{to}, dir, B.plain(me), item, w)), same_give(parts, t, Some{to}, dir, B.plain(me), item, w)) : {B.lifted(_, from, to, item, eL_Stat(sorted), now, full, e_Work(w)) == e_Moved(B.moving(True{}, to, dir, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}
      same_lifted(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w)
    case False{}:
      %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(sorted), None{}, None{}), eL_Partner(B.kept(sorted, None{}, None{})), same_kept(sorted, None{}, None{})) : {B.Moved{B.Lift{M.lower(now, full), item, B.ranks(_)}, e_Work(w)} == e_Moved(B.moving(False{}, to, dir, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}
      %Equal.sym(+List<B.Partner>, B.ranks(eL_Partner(B.kept(sorted, None{}, None{}))), eL_Partner(B.ranks(B.kept(sorted, None{}, None{}))), same_ranks(B.kept(sorted, None{}, None{}))) : {B.Moved{B.Lift{M.lower(now, full), item, _}, e_Work(w)} == e_Moved(B.moving(False{}, to, dir, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}
      {==}

def same_move(+to: Maybe<&2, B.Stat>, +from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.move(eM_Stat(to), eM_Stat(from), item, eL_Stat(sorted), now, full, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.move(to, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}:
  match to:
    case None{}:
      %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(sorted), None{}, None{}), eL_Partner(B.kept(sorted, None{}, None{})), same_kept(sorted, None{}, None{})) : {B.Moved{B.Lift{M.lower(now, full), item, B.ranks(_)}, e_Work(w)} == e_Moved(B.move(None{}, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}
      %Equal.sym(+List<B.Partner>, B.ranks(eL_Partner(B.kept(sorted, None{}, None{}))), eL_Partner(B.ranks(B.kept(sorted, None{}, None{}))), same_ranks(B.kept(sorted, None{}, None{}))) : {B.Moved{B.Lift{M.lower(now, full), item, _}, e_Work(w)} == e_Moved(B.move(None{}, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Stat{+to_2, +dir_3, +used_4, +load_5, +gives_6, +takes_7}:
          match from:
            case None{}:
              %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(sorted), None{}, None{}), eL_Partner(B.kept(sorted, None{}, None{})), same_kept(sorted, None{}, None{})) : {B.Moved{B.Lift{M.lower(now, full), item, B.ranks(_)}, e_Work(w)} == e_Moved(B.move(Some{B.Stat{to_2, dir_3, used_4, load_5, gives_6, takes_7}}, None{}, item, sorted, now, full, parts, t, me, w)) : B.Moved}
              %Equal.sym(+List<B.Partner>, B.ranks(eL_Partner(B.kept(sorted, None{}, None{}))), eL_Partner(B.ranks(B.kept(sorted, None{}, None{}))), same_ranks(B.kept(sorted, None{}, None{}))) : {B.Moved{B.Lift{M.lower(now, full), item, _}, e_Work(w)} == e_Moved(B.move(Some{B.Stat{to_2, dir_3, used_4, load_5, gives_6, takes_7}}, None{}, item, sorted, now, full, parts, t, me, w)) : B.Moved}
              {==}
            case Some{+y_8}:
              match y_8:
                case B.Stat{+to_9, +dir_10, +used_11, +load_12, +gives_13, +takes_14}:
                  same_moving((Bool.not(Nat.is_eq(load_12, load_5)) || Bool.not(takes_14)), to_2, dir_3, to_9, item, sorted, now, full, parts, t, me, w)

def same_sorted_move(+item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.sorted_move(item, eL_Stat(sorted), now, full, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.sorted_move(item, sorted, now, full, parts, t, me, w)) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Stat>, B.first_taker(eL_Stat(sorted)), eM_Stat(B.first_taker(sorted)), same_first_taker(sorted)) : {B.move(_, B.last_giver(eL_Stat(sorted)), item, eL_Stat(sorted), now, full, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.sorted_move(item, sorted, now, full, parts, t, me, w)) : B.Moved}
  %Equal.sym(Maybe<&2, B.Stat>, B.last_giver(eL_Stat(sorted)), eM_Stat(B.last_giver(sorted)), same_last_giver(sorted)) : {B.move(eM_Stat(B.first_taker(sorted)), _, item, eL_Stat(sorted), now, full, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.sorted_move(item, sorted, now, full, parts, t, me, w)) : B.Moved}
  same_move(B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, parts, t, me, w)

def same_act(+c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.act(eM_Chosen(c), now, full, last, eL_Partner(ps), eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.act(c, now, full, last, ps, parts, t, me, w)) : B.Moved}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Chosen{+item_2, +stats_3}:
          %Equal.sym(+List<B.Stat>, B.bump(eL_Stat(stats_3)), eL_Stat(B.bump(stats_3)), same_bump(stats_3)) : {B.sorted_move(item_2, B.sort(_, Nil{}), now, full, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.act(Some{B.Chosen{item_2, stats_3}}, now, full, last, ps, parts, t, me, w)) : B.Moved}
          %Equal.sym(+List<B.Stat>, B.sort(eL_Stat(B.bump(stats_3)), Nil{}), eL_Stat(B.sort(B.bump(stats_3), Nil{})), same_sort(B.bump(stats_3), Nil{})) : {B.sorted_move(item_2, _, now, full, eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.act(Some{B.Chosen{item_2, stats_3}}, now, full, last, ps, parts, t, me, w)) : B.Moved}
          same_sorted_move(item_2, B.sort(B.bump(stats_3), Nil{}), now, full, parts, t, me, w)

def same_lifting(+few: Bool, +wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.lifting(few, wait, set, timer, now, full, last, eL_Partner(ps), eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w)) : B.Moved}:
  match few:
    case True{}:
      {==}
    case False{}:
      match wait:
        case True{}:
          {==}
        case False{}:
          %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {B.act(B.choose(set, last, eL_Partner(ps), eL_Part(parts), _, me), now, full, last, eL_Partner(ps), eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.lifting(False{}, False{}, set, timer, now, full, last, ps, parts, t, me, w)) : B.Moved}
          %Equal.sym(Maybe<&2, B.Chosen>, B.choose(set, last, eL_Partner(ps), eL_Part(parts), eL_Cell(B.cells_of(w)), me), eM_Chosen(B.choose(set, last, ps, parts, B.cells_of(w), me)), same_choose(set, last, ps, parts, B.cells_of(w), me)) : {B.act(_, now, full, last, eL_Partner(ps), eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.lifting(False{}, False{}, set, timer, now, full, last, ps, parts, t, me, w)) : B.Moved}
          same_act(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w)

def len_Partner(xs: +List<B.Partner>) -> {List.length(&2, B.Partner, eL_Partner(xs)) == List.length(&2, B.Partner, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %len_Partner(r) : {1n+List.length(&2, B.Partner, eL_Partner(r)) == 1n+_ : Nat}
      {==}

def same_lifter(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.lifter(set, unit, full, timer, last, eL_Partner(ps), eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.lifter(set, unit, full, timer, last, ps, parts, t, me, w)) : B.Moved}:
  %Equal.sym(Nat, List.length(&2, B.Partner, eL_Partner(ps)), List.length(&2, B.Partner, ps), len_Partner(ps)) : {B.lifting(Nat.is_lt(_, 2n), U32.is_lt((timer + unit : U32), full), set, timer, (timer + unit : U32), full, last, eL_Partner(ps), eL_Part(parts), t, me, e_Work(w)) == e_Moved(B.lifter(set, unit, full, timer, last, ps, parts, t, me, w)) : B.Moved}
  same_lifting(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((timer + unit : U32), full), set, timer, (timer + unit : U32), full, last, ps, parts, t, me, w)

def same_tray_offer(+last: Maybe<&2, M.Item>) -> {B.tray_offer(last) == e_Offer(B.tray_offer(last)) : B.Offer}:
  match last:
    case None{}:
      %Equal.sym(B.Sides, B.all_sides(), e_Sides(B.all_sides()), same_all_sides()) : {B.Offer{False{}, False{}, False{}, _, None{}} == e_Offer(B.tray_offer(None{})) : B.Offer}
      {==}
    case Some{+y_1}:
      same_only(y_1, None{})

def tray_done_at(done: Bool, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +k: Nat, +v: B.Work,
  h: {B.pour_out(p, last, c, k, eL_Part(parts), t, i, eL_Way(near), e_Work(v)) == e_Moved(B.pour_out(p, last, c, k, parts, t, i, near, v)) : B.Moved}) ->
    {B.tray_done(done, k, e_Work(v), n => w => B.pour_out(p, last, c, n, eL_Part(parts), t, i, eL_Way(near), w)) ==
      e_Moved(B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w))) : B.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      h

def poured_at(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>,
  h: @+k:Nat -> @+v:B.Work -> {B.pour_out(p, last, Nat.sub(count, 1n), k, eL_Part(parts), t, i, eL_Way(near), e_Work(v)) == e_Moved(B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)) : B.Moved}) ->
    {B.poured(eM_Sent(out), last, count, turn, e_Work(w), n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, eL_Part(parts), t, i, eL_Way(near), x)) ==
      e_Moved(B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x))) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      tray_done_at(Nat.is_eq(count, 1n), p, last, Nat.sub(count, 1n), parts, t, i, near, k, v, h(k, v))

def same_pour_out(fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {B.pour_out(fuel, last, count, turn, eL_Part(parts), t, i, eL_Way(near), e_Work(w)) == e_Moved(B.pour_out(fuel, last, count, turn, parts, t, i, near, w)) : B.Moved}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      +old = {B.unload(parts, t, i, near, turn, B.tray_offer(last), w) : Maybe<&2, B.Sent>}
      +ts = {eL_Part(parts) : +List<B.Part>}
      +end = {e_Moved(B.poured(old, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x))) : B.Moved}
      %Equal.sym(B.Offer, B.tray_offer(last), e_Offer(B.tray_offer(last)), same_tray_offer(last)) :
        {B.poured(B.unload(ts, t, i, eL_Way(near), turn, _, e_Work(w)), last, count, turn, e_Work(w), n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, ts, t, i, eL_Way(near), x)) == end : B.Moved}
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(ts, t, i, eL_Way(near), turn, e_Offer(B.tray_offer(last)), e_Work(w)), eM_Sent(old), same_unload(parts, t, i, near, turn, B.tray_offer(last), w)) :
        {B.poured(_, last, count, turn, e_Work(w), n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, ts, t, i, eL_Way(near), x)) == end : B.Moved}
      poured_at(old, p, last, count, turn, w, parts, t, i, near,
        +k => +v => same_pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))

def same_pass_to(+front: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work) -> {B.pass_to(front, eM_Part(part), eM_Cell(cell), last, count, warm, turn, e_Work(w)) == e_Moved(B.pass_to(front, part, cell, last, count, warm, turn, w)) : B.Moved}:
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
                          %Equal.sym(B.Work, B.put(y_1, B.Tray{last, Nat.add(count_65, count), True{}, 16n, 0n, turn_69}, False{}, e_Work(w)), e_Work(B.put(y_1, B.Tray{last, Nat.add(count_65, count), True{}, 16n, 0n, turn_69}, False{}, w)), same_put(y_1, B.Tray{last, Nat.add(count_65, count), True{}, 16n, 0n, turn_69}, False{}, w)) : {B.Moved{B.Tray{last, 0n, False{}, 30n, 15n, turn}, _} == e_Moved(B.pass_to(Some{y_1}, Some{B.Stack{dock_25, front_26, near_27}}, Some{B.Tray{last_64, count_65, False{}, cool_67, warm_68, turn_69}}, last, count, warm, turn, w)) : B.Moved}
                          {==}
                    case B.Still{}:
                      {==}
            case B.Sink{}:
              {==}
            case B.Fixed{}:
              {==}

def same_pass_on(+go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work) -> {B.pass_on(go, front, last, count, warm, turn, eL_Part(parts), e_Work(w)) == e_Moved(B.pass_on(go, front, last, count, warm, turn, parts, w)) : B.Moved}:
  match go:
    case True{}:
      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), front), eM_Part(B.part_at(parts, front)), same_part_at(parts, front)) : {B.pass_to(front, _, B.cell_at(B.cells_of(e_Work(w)), front), last, count, warm, turn, e_Work(w)) == e_Moved(B.pass_on(True{}, front, last, count, warm, turn, parts, w)) : B.Moved}
      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {B.pass_to(front, eM_Part(B.part_at(parts, front)), B.cell_at(_, front), last, count, warm, turn, e_Work(w)) == e_Moved(B.pass_on(True{}, front, last, count, warm, turn, parts, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(B.cells_of(w)), front), eM_Cell(B.cell_at(B.cells_of(w), front)), same_cell_at(B.cells_of(w), front)) : {B.pass_to(front, eM_Part(B.part_at(parts, front)), _, last, count, warm, turn, e_Work(w)) == e_Moved(B.pass_on(True{}, front, last, count, warm, turn, parts, w)) : B.Moved}
      same_pass_to(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w)
    case False{}:
      {==}

def same_hauling(+go: Bool, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {B.hauling(go, dock, front, eL_Way(near), last, count, full, cool, warm, turn, eL_Part(parts), t, i, e_Work(w)) == e_Moved(B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)) : B.Moved}:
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

def same_haul(+dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {B.haul(dock, front, eL_Way(near), last, count, full, cool, warm, turn, eL_Part(parts), t, i, e_Work(w)) == e_Moved(B.haul(dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)) : B.Moved}:
  same_hauling((full && Nat.is_eq(cool, 0n)), dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)

def same_update(+part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_part: M.Yes(got_ok(part)), +h_parts: M.Yes(flat(parts))) -> {B.update(eM_Part(part), e_Cell(c), eL_Part(parts), t, i, e_Work(w)) == e_Moved(B.update(part, c, parts, t, i, w)) : B.Moved}:
  match part:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          match c:
            case B.Belt{+load_7, +low_8, +nap_9}:
              %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(w)), eL_Cell(B.cells_of(w)), same_cells_of(w)) : {B.roll(load_7, nap_9, speed_2, B.limit(aligned_6, front_5, _), eL_Part(parts), t, B.Lane{i, front_5, e_Rot(rot_4)}, e_Work(w)) == e_Moved(B.update(Some{B.Track{speed_2, armored_3, rot_4, front_5, aligned_6}}, B.Belt{load_7, low_8, nap_9}, parts, t, i, w)) : B.Moved}
              %Equal.sym(U32, B.limit(aligned_6, front_5, eL_Cell(B.cells_of(w))), B.limit(aligned_6, front_5, B.cells_of(w)), same_limit(aligned_6, front_5, B.cells_of(w))) : {B.roll(load_7, nap_9, speed_2, _, eL_Part(parts), t, B.Lane{i, front_5, e_Rot(rot_4)}, e_Work(w)) == e_Moved(B.update(Some{B.Track{speed_2, armored_3, rot_4, front_5, aligned_6}}, B.Belt{load_7, low_8, nap_9}, parts, t, i, w)) : B.Moved}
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
              %Equal.sym(B.Moved, B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, eL_Part(parts), t, i, eL_Way(near_51), e_Work(w)), e_Moved(B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w)), same_cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w)) : {B.dump(B.fire_of(t), eL_Part(parts), t, i, eL_Way(near_51), _) == e_Moved(B.update(Some{B.Oven{powered_48, gain_49, full_50, near_51}}, B.Smelt{coal_55, sand_56, made_57, progress_58, turn_59}, parts, t, i, w)) : B.Moved}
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
              Empty.absurd({B.update(eM_Part(Some{B.Cross{near_135}}), e_Cell(B.Lanes{seen_151, e_152, n_153, w_154, s_155}), eL_Part(parts), t, i, e_Work(w)) == e_Moved(B.update(Some{B.Cross{near_135}}, B.Lanes{seen_151, e_152, n_153, w_154, s_155}, parts, t, i, w)) : B.Moved}, M.clash(h_part))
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

def same_cell_asleep(+c: B.Cell) -> {B.cell_asleep(e_Cell(c)) == B.cell_asleep(c) : Bool}:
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

def same_requeue(+gone: Bool, +c: B.Cell, +i: Nat, +w: B.Work) -> {B.requeue(gone, e_Cell(c), i, e_Work(w)) == e_Work(B.requeue(gone, c, i, w)) : B.Work}:
  match gone:
    case True{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          %Equal.sym(+List<B.Cell>, List.set(&2, B.Cell, eL_Cell(cells_1), i, e_Cell(c)), eL_Cell(List.set(&2, B.Cell, cells_1, i, c)), set_Cell(cells_1, i, c)) : {B.Work{_, done_2, M.swap(todo_3), sold_4, wrong_5, lost_6} == e_Work(B.requeue(True{}, c, i, B.Work{cells_1, done_2, todo_3, sold_4, wrong_5, lost_6})) : B.Work}
          {==}
    case False{}:
      match w:
        case B.Work{+cells_7, +done_8, +todo_9, +sold_10, +wrong_11, +lost_12}:
          %Equal.sym(+List<B.Cell>, List.set(&2, B.Cell, eL_Cell(cells_7), i, e_Cell(c)), eL_Cell(List.set(&2, B.Cell, cells_7, i, c)), set_Cell(cells_7, i, c)) : {B.Work{_, Con{i, done_8}, todo_9, sold_10, wrong_11, lost_12} == e_Work(B.requeue(False{}, c, i, B.Work{cells_7, done_8, todo_9, sold_10, wrong_11, lost_12})) : B.Work}
          {==}

def same_settle(+i: Nat, +r: B.Moved) -> {B.settle(i, e_Moved(r)) == e_Work(B.settle(i, r)) : B.Work}:
  match r:
    case B.Moved{+cell_1, +work_2}:
      %Equal.sym(Bool, B.cell_asleep(e_Cell(cell_1)), B.cell_asleep(cell_1), same_cell_asleep(cell_1)) : {B.requeue(_, e_Cell(cell_1), i, e_Work(work_2)) == e_Work(B.settle(i, B.Moved{cell_1, work_2})) : B.Work}
      same_requeue(B.cell_asleep(cell_1), cell_1, i, work_2)

def same_visit(+cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_part: M.Yes(got_ok(part)), +h_parts: M.Yes(flat(parts))) -> {B.visit(eM_Cell(cell), eM_Part(part), eL_Part(parts), t, i, e_Work(w)) == e_Work(B.visit(cell, part, parts, t, i, w)) : B.Work}:
  match cell:
    case None{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          {==}
    case Some{+y_7}:
      %Equal.sym(B.Moved, B.update(eM_Part(part), e_Cell(y_7), eL_Part(parts), t, i, e_Work(w)), e_Moved(B.update(part, y_7, parts, t, i, w)), same_update(part, y_7, parts, t, i, w, h_part, h_parts)) : {B.settle(i, _) == e_Work(B.visit(Some{y_7}, part, parts, t, i, w)) : B.Work}
      same_settle(i, B.update(part, y_7, parts, t, i, w))

def same_run(+fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +h_parts: M.Yes(flat(parts))) -> {B.run(fuel, eL_Part(parts), t, e_Work(w)) == e_Work(B.run(fuel, parts, t, w)) : B.Work}:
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
              %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, eL_Cell(cells_10), x_16), eM_Cell(List.get(&2, B.Cell, cells_10, x_16)), get_Cell(cells_10, x_16)) : {B.run(n_9, eL_Part(parts), t, B.visit(_, List.get(&2, B.Part, eL_Part(parts), x_16), eL_Part(parts), t, x_16, B.Work{eL_Cell(cells_10), done_11, r_17, sold_13, wrong_14, lost_15})) == e_Work(B.run(1n+n_9, parts, t, B.Work{cells_10, done_11, Con{x_16, r_17}, sold_13, wrong_14, lost_15})) : B.Work}
              %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), x_16), eM_Part(List.get(&2, B.Part, parts, x_16)), get_Part(parts, x_16)) : {B.run(n_9, eL_Part(parts), t, B.visit(eM_Cell(List.get(&2, B.Cell, cells_10, x_16)), _, eL_Part(parts), t, x_16, B.Work{eL_Cell(cells_10), done_11, r_17, sold_13, wrong_14, lost_15})) == e_Work(B.run(1n+n_9, parts, t, B.Work{cells_10, done_11, Con{x_16, r_17}, sold_13, wrong_14, lost_15})) : B.Work}
              %Equal.sym(B.Work, B.visit(eM_Cell(List.get(&2, B.Cell, cells_10, x_16)), eM_Part(List.get(&2, B.Part, parts, x_16)), eL_Part(parts), t, x_16, B.Work{eL_Cell(cells_10), done_11, r_17, sold_13, wrong_14, lost_15}), e_Work(B.visit(List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15})), same_visit(List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15}, ok_get(parts, x_16, h_parts), h_parts)) : {B.run(n_9, eL_Part(parts), t, _) == e_Work(B.run(1n+n_9, parts, t, B.Work{cells_10, done_11, Con{x_16, r_17}, sold_13, wrong_14, lost_15})) : B.Work}
              same_run(n_9, parts, t, B.visit(List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15}), h_parts)

def e_Fill(x: B.Fill) -> B.Fill:
  match x:
    case B.Fill{level, count, work}:
      B.Fill{level, count, e_Work(work)}

def same_fed(+took: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work) -> {B.fed(eM_Work(took), level, unit, count, e_Work(w)) == e_Fill(B.fed(took, level, unit, count, w)) : B.Fill}:
  match took:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_fill.go(+n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +f: B.Fill) -> {B.fill.go(n, eL_Part(parts), t, entry, e_Rot(dir), back, unit, item, e_Fill(f)) == e_Fill(B.fill.go(n, parts, t, entry, dir, back, unit, item, f)) : B.Fill}:
  match n:
    case 0n:
      {==}
    case 1n++n_1:
      match f:
        case B.Fill{+level_2, +count_3, +work_4}:
          %Equal.sym(Maybe<&2, B.Work>, B.ripe_give(Nat.is_le(unit, level_2), eL_Part(parts), t, entry, e_Rot(dir), B.supply(back), item, e_Work(work_4)), eM_Work(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4)), same_ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4)) : {B.fill.go(n_1, eL_Part(parts), t, entry, e_Rot(dir), back, unit, item, B.fed(_, level_2, unit, count_3, e_Work(work_4))) == e_Fill(B.fill.go(1n+n_1, parts, t, entry, dir, back, unit, item, B.Fill{level_2, count_3, work_4})) : B.Fill}
          %Equal.sym(B.Fill, B.fed(eM_Work(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4)), level_2, unit, count_3, e_Work(work_4)), e_Fill(B.fed(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4)), same_fed(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4)) : {B.fill.go(n_1, eL_Part(parts), t, entry, e_Rot(dir), back, unit, item, _) == e_Fill(B.fill.go(1n+n_1, parts, t, entry, dir, back, unit, item, B.Fill{level_2, count_3, work_4})) : B.Fill}
          same_fill.go(n_1, parts, t, entry, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4))

def same_capped(+unit: Nat, +f: B.Fill) -> {B.capped(unit, e_Fill(f)) == e_Fill(B.capped(unit, f)) : B.Fill}:
  match f:
    case B.Fill{+level_1, +count_2, +work_3}:
      {==}

def e_Feed(x: B.Feed) -> B.Feed:
  match x:
    case B.Feed{entry, dir, back, item, rate}:
      B.Feed{entry, e_Rot(dir), back, item, rate}

def same_fill(+f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work) -> {B.fill(e_Feed(f), eL_Part(parts), t, level, e_Work(w)) == e_Fill(B.fill(f, parts, t, level, w)) : B.Fill}:
  match f:
    case B.Feed{+entry_1, +dir_2, +back_3, +item_4, +rate_5}:
      %Equal.sym(B.Fill, B.fill.go(6n, eL_Part(parts), t, entry_1, e_Rot(dir_2), back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, e_Work(w)}), e_Fill(B.fill.go(6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w})), same_fill.go(6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w})) : {B.capped(Rate.den(rate_5), _) == e_Fill(B.fill(B.Feed{entry_1, dir_2, back_3, item_4, rate_5}, parts, t, level, w)) : B.Fill}
      same_capped(Rate.den(rate_5), B.fill.go(6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w}))

def e_Pour(x: B.Pour) -> B.Pour:
  match x:
    case B.Pour{levels, coal, sand, work}:
      B.Pour{levels, coal, sand, e_Work(work)}

def same_absorb(+f: B.Fill, +acc: B.Pour, +item: M.Item) -> {B.absorb(e_Fill(f), e_Pour(acc), item) == e_Pour(B.absorb(f, acc, item)) : B.Pour}:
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

def same_work_of(+p: B.Pour) -> {B.work_of(e_Pour(p)) == e_Work(B.work_of(p)) : B.Work}:
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      {==}

def same_item_of(+f: B.Feed) -> {B.item_of(e_Feed(f)) == B.item_of(f) : M.Item}:
  match f:
    case B.Feed{+entry_1, +dir_2, +back_3, +item_4, +rate_5}:
      {==}

def eL_Feed(xs: +List<B.Feed>) -> +List<B.Feed>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Feed(x) <> eL_Feed(r)

def same_pour(+feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour) -> {B.pour(eL_Feed(feeds), eL_Part(parts), t, levels, e_Pour(acc)) == e_Pour(B.pour(feeds, parts, t, levels, acc)) : B.Pour}:
  match feeds:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(B.Work, B.work_of(e_Pour(acc)), e_Work(B.work_of(acc)), same_work_of(acc)) : {B.pour(eL_Feed(r_2), eL_Part(parts), t, P.tail0(levels), B.absorb(B.fill(e_Feed(x_1), eL_Part(parts), t, P.head0(levels), _), e_Pour(acc), B.item_of(e_Feed(x_1)))) == e_Pour(B.pour(Con{x_1, r_2}, parts, t, levels, acc)) : B.Pour}
      %Equal.sym(B.Fill, B.fill(e_Feed(x_1), eL_Part(parts), t, P.head0(levels), e_Work(B.work_of(acc))), e_Fill(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc))), same_fill(x_1, parts, t, P.head0(levels), B.work_of(acc))) : {B.pour(eL_Feed(r_2), eL_Part(parts), t, P.tail0(levels), B.absorb(_, e_Pour(acc), B.item_of(e_Feed(x_1)))) == e_Pour(B.pour(Con{x_1, r_2}, parts, t, levels, acc)) : B.Pour}
      %Equal.sym(M.Item, B.item_of(e_Feed(x_1)), B.item_of(x_1), same_item_of(x_1)) : {B.pour(eL_Feed(r_2), eL_Part(parts), t, P.tail0(levels), B.absorb(e_Fill(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc))), e_Pour(acc), _)) == e_Pour(B.pour(Con{x_1, r_2}, parts, t, levels, acc)) : B.Pour}
      %Equal.sym(B.Pour, B.absorb(e_Fill(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc))), e_Pour(acc), B.item_of(x_1)), e_Pour(B.absorb(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1))), same_absorb(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1))) : {B.pour(eL_Feed(r_2), eL_Part(parts), t, P.tail0(levels), _) == e_Pour(B.pour(Con{x_1, r_2}, parts, t, levels, acc)) : B.Pour}
      same_pour(r_2, parts, t, P.tail0(levels), B.absorb(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1)))

def e_State(x: B.State) -> B.State:
  match x:
    case B.State{cells, order, levels, clock, warm, fault}:
      B.State{eL_Cell(cells), order, levels, clock, warm, fault}

def e_After(x: B.After) -> B.After:
  match x:
    case B.After{state, report}:
      B.After{e_State(state), report}

def same_finish(+fault: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +sold: Nat, +coal_in: Nat, +sand_in: Nat) -> {B.finish(fault, eL_Cell(cells), order, levels, clock, sold, coal_in, sand_in) == e_After(B.finish(fault, cells, order, levels, clock, sold, coal_in, sand_in)) : B.After}:
  {==}

def same_close(+p: B.Pour, +clock: Nat, +fault: Bool) -> {B.close(e_Pour(p), clock, fault) == e_After(B.close(p, clock, fault)) : B.After}:
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      match work_4:
        case B.Work{+cells_5, +done_6, +todo_7, +sold_8, +wrong_9, +lost_10}:
          same_finish((fault || (lost_10 || wrong_9)), cells_5, List.reverse.go(&2, Nat, done_6, todo_7), levels_1, clock, sold_8, coal_2, sand_3)

def len_Part(xs: +List<B.Part>) -> {List.length(&2, B.Part, eL_Part(xs)) == List.length(&2, B.Part, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %len_Part(r) : {1n+List.length(&2, B.Part, eL_Part(r)) == 1n+_ : Nat}
      {==}

def same_ran(+parts: +List<B.Part>, +t: B.Tick, +p: B.Pour, +h_parts: M.Yes(flat(parts))) -> {B.ran(eL_Part(parts), t, e_Pour(p)) == e_Pour(B.ran(parts, t, p)) : B.Pour}:
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      %Equal.sym(Nat, List.length(&2, B.Part, eL_Part(parts)), List.length(&2, B.Part, parts), len_Part(parts)) : {B.Pour{levels_1, coal_2, sand_3, B.run(Nat.mul(4n, _), eL_Part(parts), t, e_Work(work_4))} == e_Pour(B.ran(parts, t, B.Pour{levels_1, coal_2, sand_3, work_4})) : B.Pour}
      %Equal.sym(B.Work, B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), eL_Part(parts), t, e_Work(work_4)), e_Work(B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, work_4)), same_run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, work_4, h_parts)) : {B.Pour{levels_1, coal_2, sand_3, _} == e_Pour(B.ran(parts, t, B.Pour{levels_1, coal_2, sand_3, work_4})) : B.Pour}
      {==}

def e_Plant(x: B.Plant) -> B.Plant:
  match x:
    case B.Plant{parts, feeds}:
      B.Plant{eL_Part(parts), eL_Feed(feeds)}

def same_tick(+m: B.Plant, +s: B.State, +h_m: M.Yes(flat_plant(m))) -> {B.tick(e_Plant(m), e_State(s)) == e_After(B.tick(m, s)) : B.After}:
  match m:
    case B.Plant{+parts_1, +feeds_2}:
      match s:
        case B.State{+cells_3, +order_4, +levels_5, +clock_6, +warm_7, +fault_8}:
          %Equal.sym(B.Pour, B.pour(eL_Feed(feeds_2), eL_Part(parts_1), B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{eL_Cell(cells_3), Nil{}, order_4, 0n, False{}, False{}}}), e_Pour(B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}})), same_pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}})) : {B.close(B.ran(eL_Part(parts_1), B.tick_of(B.later(clock_6), warm_7), _), B.later(clock_6), fault_8) == e_After(B.tick(B.Plant{parts_1, feeds_2}, B.State{cells_3, order_4, levels_5, clock_6, warm_7, fault_8})) : B.After}
          %Equal.sym(B.Pour, B.ran(eL_Part(parts_1), B.tick_of(B.later(clock_6), warm_7), e_Pour(B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}))), e_Pour(B.ran(parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}))), same_ran(parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}), h_m)) : {B.close(_, B.later(clock_6), fault_8) == e_After(B.tick(B.Plant{parts_1, feeds_2}, B.State{cells_3, order_4, levels_5, clock_6, warm_7, fault_8})) : B.After}
          same_close(B.ran(parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}})), B.later(clock_6), fault_8)

def e_Live(x: B.Live) -> B.Live:
  match x:
    case B.Live{plant, state}:
      B.Live{e_Plant(plant), e_State(state)}

def after_same(+m: B.Plant, r: B.After) -> {B.after(e_Plant(m), e_After(r)) == e_Live(B.after(m, r)) : B.Live}:
  match r:
    case B.After{s, report}:
      {==}

# A tick after the turn is the turned tick.
law same_step:
  for x: B.Live
  for +h: M.Yes(flat_live(x))
  {B.step(e_Live(x)) == e_Live(B.step(x)) : B.Live}

def same_step(x, h):
  match x:
    case B.Live{+m, +s}:
      %Equal.sym(B.After, B.tick(e_Plant(m), e_State(s)), e_After(B.tick(m, s)), same_tick(m, s, h)) : {B.after(e_Plant(m), _) == e_Live(B.after(m, B.tick(m, s))) : B.Live}
      after_same(m, B.tick(m, s))

def after_flat(+m: B.Plant, r: B.After, h: M.Yes(flat_plant(m))) -> M.Yes(flat_live(B.after(m, r))):
  match r:
    case B.After{s, report}:
      h

def step_flat(x: B.Live, h: M.Yes(flat_live(x))) -> M.Yes(flat_live(B.step(x))):
  match x:
    case B.Live{+m, +s}:
      after_flat(m, B.tick(m, s), h)

law turn_run:
  for k: Nat
  for +x: B.Live
  for +h: M.Yes(flat_live(x))
  {C.run(~B.Live, ~B.step, k, e_Live(x)) == e_Live(C.run(~B.Live, ~B.step, k, x)) : B.Live}

def turn_run(k, x, h):
  match k:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(B.Live, B.step(e_Live(x)), e_Live(B.step(x)), same_step(x, h)) : {C.run(~B.Live, ~B.step, p, _) == e_Live(C.run(~B.Live, ~B.step, p, B.step(x))) : B.Live}
      turn_run(p, B.step(x), step_flat(x, h))
