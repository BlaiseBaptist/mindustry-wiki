# One whole visit, seen from another block: model/LeakVisit.bend for every kind
# of block, with the visited block put back.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# Whether block x is out of reach of a block of this part. Unloaders are judged by their cell.
def clear(+fix: Bool, p: Maybe<&2, B.Part>, +x: Nat, +parts: +List<B.Part>) -> Bool:
  match p:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      V.beyond(fix, front, x)
    case Some{B.Oven{on, gain, full, near}}:
      V.beside_oven(fix, near, parts, x)
    case Some{B.Hub{near}}:
      V.roads(fix, near, x)
    case Some{B.Cross{near}}:
      V.around(fix, near, x)
    case Some{B.Span{phase, powered, to, open, near}}:
      V.ends(fix, to, near, x)
    case Some{B.Stack{dock, front, near}}:
      V.beyond(fix, front, x) && V.roads(fix, near, x)
    case o:
      True{}

# An unloader in this cell doesn't have x in its list.
def apart(c: B.Cell, +x: Nat) -> Bool:
  match c:
    case B.Lift{timer, last, ps}:
      V.strange(ps, x)
    case o:
      True{}

def moved(r: B.Moved) -> B.Work:
  V.moved_of(r)

def of_relv(r: B.Moved, +fix: Bool, +x: Nat, +w: B.Work, h: V.RelV(fix, x, w, r)) -> V.Rel(fix, x, w, V.moved_of(r)):
  match r:
    case B.Moved{c, v}:
      h

def update_rel(part: Maybe<&2, B.Part>, c: B.Cell, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(V.open(fix, parts, x)), +t: B.Tick, +i: Nat, +w: B.Work,
  +h: Yes(clear(fix, part, x, parts)), +s: Yes(apart(c, x))) -> V.Rel(fix, x, w, V.moved_of(B.update(part, c, parts, t, i, w))):
  match part:
    case None{}:
      V.rel_refl(fix, x, w)
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          of_relv(B.roll(a0, a2, b0, B.limit(b4, b3, B.cells_of(w)), parts, t, B.Lane{i, b3, b2}, w), fix, x, w, V.roll_rel(a0, fix, x, parts, op, t, B.Lane{i, b3, b2}, a2, b0, B.limit(b4, b3, B.cells_of(w)), w, h))
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_refl(fix, x, w)
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_refl(fix, x, w)
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_refl(fix, x, w)
        case B.Lift{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_refl(fix, x, w)
        case B.Still{}:
          V.rel_refl(fix, x, w)
    case Some{B.Oven{+b0, +b1, +b2, +b3}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          +r = {B.cook(b0 && (B.warm_of(t) && Nat.is_lt(a2, 10n)), a0, a1, a2, a3, a4, b1, b2, parts, t, i, b3, w) : B.Moved}
          of_relv(B.dump(B.fire_of(t), parts, t, i, b3, r), fix, x, w, V.dump_rel(B.fire_of(t), r, fix, x, parts, op, t, i, b3, w, h,
            V.cook_rel(b0 && (B.warm_of(t) && Nat.is_lt(a2, 10n)), a0, a1, fix, x, parts, op, t, a2, a3, a4, b1, b2, i, b3, w, h)))
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_refl(fix, x, w)
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_refl(fix, x, w)
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_refl(fix, x, w)
        case B.Lift{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_refl(fix, x, w)
        case B.Still{}:
          V.rel_refl(fix, x, w)
    case Some{B.Hub{+b0}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          of_relv(B.hub(a0, a1, a2, a3, a4, a5, a6, parts, t, i, b0, w), fix, x, w, V.hub_rel(a0, fix, x, parts, op, t, a1, a2, a3, a4, a5, a6, i, b0, w, h))
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_refl(fix, x, w)
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_refl(fix, x, w)
        case B.Lift{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_refl(fix, x, w)
        case B.Still{}:
          V.rel_refl(fix, x, w)
    case Some{B.Cross{+b0}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_refl(fix, x, w)
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          of_relv(B.cross(a1, a2, a3, a4, parts, t, i, b0, w), fix, x, w, V.cross_rel(fix, x, parts, op, t, a1, a2, a3, a4, i, b0, w, h))
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_refl(fix, x, w)
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_refl(fix, x, w)
        case B.Lift{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_refl(fix, x, w)
        case B.Still{}:
          V.rel_refl(fix, x, w)
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_refl(fix, x, w)
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          of_relv(B.span(b2, b0, b1, b3, b4, a0, a1, a2, a3, a4, a5, a6, a7, parts, t, i, w), fix, x, w, V.span_rel(b2, b0, fix, x, parts, op, t, b1, b3, b4, a0, a1, a2, a3, a4, a5, a6, a7, i, w, h))
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_refl(fix, x, w)
        case B.Lift{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_refl(fix, x, w)
        case B.Still{}:
          V.rel_refl(fix, x, w)
    case Some{B.Gate{+b0, +b1, +b2}}:
      V.rel_refl(fix, x, w)
    case Some{B.Lifter{+b0, +b1, +b2}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_refl(fix, x, w)
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_refl(fix, x, w)
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_refl(fix, x, w)
        case B.Lift{+a0, +a1, +a2}:
          V.lifting_rel(Nat.is_lt(List.length(&2, B.Partner, a2), 2n), U32.is_lt((a0 + b1 : U32), b2), fix, x, parts, op, t, b0, a0, (a0 + b1 : U32), b2, a1, a2, i, w, s)
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_refl(fix, x, w)
        case B.Still{}:
          V.rel_refl(fix, x, w)
    case Some{B.Stack{+b0, +b1, +b2}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_refl(fix, x, w)
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_refl(fix, x, w)
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_refl(fix, x, w)
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_refl(fix, x, w)
        case B.Lift{+a0, +a1, +a2}:
          V.rel_refl(fix, x, w)
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          of_relv(B.hauling(a2 && Nat.is_eq(Nat.sub(a3, 1n), 0n), b0, b1, b2, a0, a1, a2, Nat.sub(a3, 1n), Nat.sub(a4, 1n), a5, parts, t, i, w), fix, x, w,
            V.hauling_rel(a2 && Nat.is_eq(Nat.sub(a3, 1n), 0n), b0, fix, x, parts, op, t, b1, b2, a0, a1, a2, Nat.sub(a3, 1n), Nat.sub(a4, 1n), a5, i, w,
              M.left(V.beyond(fix, b1, x), V.roads(fix, b2, x), h), M.right(V.beyond(fix, b1, x), V.roads(fix, b2, x), h)))
        case B.Still{}:
          V.rel_refl(fix, x, w)
    case Some{B.Sink{}}:
      V.rel_refl(fix, x, w)
    case Some{B.Fixed{}}:
      V.rel_refl(fix, x, w)

# Whether this is an unloader at work.
def lifting(part: Maybe<&2, B.Part>, c: B.Cell) -> Bool:
  match part c:
    case Some{B.Lifter{set, unit, full}} B.Lift{timer, last, ps}:
      True{}
    case _ _:
      False{}

def clear_no(p: Maybe<&2, B.Part>, +x: Nat, +parts: +List<B.Part>) -> Yes(clear(False{}, p, x, parts)):
  match p:
    case None{}:
      {==}
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}}:
      {==}
    case Some{B.Oven{+b0, +b1, +b2, +b3}}:
      {==}
    case Some{B.Hub{+b0}}:
      {==}
    case Some{B.Cross{+b0}}:
      {==}
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}}:
      match b2:
        case None{}:
          {==}
        case Some{B.Way{+to, +dir}}:
          {==}
    case Some{B.Gate{+b0, +b1, +b2}}:
      {==}
    case Some{B.Lifter{+b0, +b1, +b2}}:
      {==}
    case Some{B.Stack{+b0, +b1, +b2}}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

# Whatever a visited block does, another one can only lose one item to an unloader.
def update_drop(part: Maybe<&2, B.Part>, c: B.Cell, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> V.RelD(x, w, V.moved_of(B.update(part, c, parts, t, i, w))):
  match part:
    case None{}:
      V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Track{b0, b1, b2, b3, b4}}, B.Belt{a0, a1, a2}, parts, t, i, w)), update_rel(Some{B.Track{b0, b1, b2, b3, b4}}, B.Belt{a0, a1, a2}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Track{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Track{b0, b1, b2, b3, b4}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Track{b0, b1, b2, b3, b4}}, B.Smelt{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Track{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Track{b0, b1, b2, b3, b4}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, parts, t, i, w)), update_rel(Some{B.Track{b0, b1, b2, b3, b4}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Track{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Track{b0, b1, b2, b3, b4}}, B.Lanes{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Track{b0, b1, b2, b3, b4}}, B.Lanes{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Track{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Track{b0, b1, b2, b3, b4}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, parts, t, i, w)), update_rel(Some{B.Track{b0, b1, b2, b3, b4}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Track{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Track{b0, b1, b2, b3, b4}}, B.Flips{a0, a1, a2, a3}, parts, t, i, w)), update_rel(Some{B.Track{b0, b1, b2, b3, b4}}, B.Flips{a0, a1, a2, a3}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Track{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Lift{+a0, +a1, +a2}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Track{b0, b1, b2, b3, b4}}, B.Tray{a0, a1, a2, a3, a4, a5}, parts, t, i, w)), update_rel(Some{B.Track{b0, b1, b2, b3, b4}}, B.Tray{a0, a1, a2, a3, a4, a5}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Track{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Still{}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Track{b0, b1, b2, b3, b4}}, B.Still{}, parts, t, i, w)), update_rel(Some{B.Track{b0, b1, b2, b3, b4}}, B.Still{}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Track{b0, b1, b2, b3, b4}}, x, parts), {==}))
    case Some{B.Oven{+b0, +b1, +b2, +b3}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Oven{b0, b1, b2, b3}}, B.Belt{a0, a1, a2}, parts, t, i, w)), update_rel(Some{B.Oven{b0, b1, b2, b3}}, B.Belt{a0, a1, a2}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Oven{b0, b1, b2, b3}}, x, parts), {==}))
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Oven{b0, b1, b2, b3}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Oven{b0, b1, b2, b3}}, B.Smelt{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Oven{b0, b1, b2, b3}}, x, parts), {==}))
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Oven{b0, b1, b2, b3}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, parts, t, i, w)), update_rel(Some{B.Oven{b0, b1, b2, b3}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Oven{b0, b1, b2, b3}}, x, parts), {==}))
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Oven{b0, b1, b2, b3}}, B.Lanes{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Oven{b0, b1, b2, b3}}, B.Lanes{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Oven{b0, b1, b2, b3}}, x, parts), {==}))
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Oven{b0, b1, b2, b3}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, parts, t, i, w)), update_rel(Some{B.Oven{b0, b1, b2, b3}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Oven{b0, b1, b2, b3}}, x, parts), {==}))
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Oven{b0, b1, b2, b3}}, B.Flips{a0, a1, a2, a3}, parts, t, i, w)), update_rel(Some{B.Oven{b0, b1, b2, b3}}, B.Flips{a0, a1, a2, a3}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Oven{b0, b1, b2, b3}}, x, parts), {==}))
        case B.Lift{+a0, +a1, +a2}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Oven{b0, b1, b2, b3}}, B.Tray{a0, a1, a2, a3, a4, a5}, parts, t, i, w)), update_rel(Some{B.Oven{b0, b1, b2, b3}}, B.Tray{a0, a1, a2, a3, a4, a5}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Oven{b0, b1, b2, b3}}, x, parts), {==}))
        case B.Still{}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Oven{b0, b1, b2, b3}}, B.Still{}, parts, t, i, w)), update_rel(Some{B.Oven{b0, b1, b2, b3}}, B.Still{}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Oven{b0, b1, b2, b3}}, x, parts), {==}))
    case Some{B.Hub{+b0}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Hub{b0}}, B.Belt{a0, a1, a2}, parts, t, i, w)), update_rel(Some{B.Hub{b0}}, B.Belt{a0, a1, a2}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Hub{b0}}, x, parts), {==}))
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Hub{b0}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Hub{b0}}, B.Smelt{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Hub{b0}}, x, parts), {==}))
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Hub{b0}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, parts, t, i, w)), update_rel(Some{B.Hub{b0}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Hub{b0}}, x, parts), {==}))
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Hub{b0}}, B.Lanes{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Hub{b0}}, B.Lanes{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Hub{b0}}, x, parts), {==}))
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Hub{b0}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, parts, t, i, w)), update_rel(Some{B.Hub{b0}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Hub{b0}}, x, parts), {==}))
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Hub{b0}}, B.Flips{a0, a1, a2, a3}, parts, t, i, w)), update_rel(Some{B.Hub{b0}}, B.Flips{a0, a1, a2, a3}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Hub{b0}}, x, parts), {==}))
        case B.Lift{+a0, +a1, +a2}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Hub{b0}}, B.Tray{a0, a1, a2, a3, a4, a5}, parts, t, i, w)), update_rel(Some{B.Hub{b0}}, B.Tray{a0, a1, a2, a3, a4, a5}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Hub{b0}}, x, parts), {==}))
        case B.Still{}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Hub{b0}}, B.Still{}, parts, t, i, w)), update_rel(Some{B.Hub{b0}}, B.Still{}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Hub{b0}}, x, parts), {==}))
    case Some{B.Cross{+b0}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Cross{b0}}, B.Belt{a0, a1, a2}, parts, t, i, w)), update_rel(Some{B.Cross{b0}}, B.Belt{a0, a1, a2}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Cross{b0}}, x, parts), {==}))
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Cross{b0}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Cross{b0}}, B.Smelt{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Cross{b0}}, x, parts), {==}))
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Cross{b0}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, parts, t, i, w)), update_rel(Some{B.Cross{b0}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Cross{b0}}, x, parts), {==}))
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Cross{b0}}, B.Lanes{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Cross{b0}}, B.Lanes{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Cross{b0}}, x, parts), {==}))
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Cross{b0}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, parts, t, i, w)), update_rel(Some{B.Cross{b0}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Cross{b0}}, x, parts), {==}))
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Cross{b0}}, B.Flips{a0, a1, a2, a3}, parts, t, i, w)), update_rel(Some{B.Cross{b0}}, B.Flips{a0, a1, a2, a3}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Cross{b0}}, x, parts), {==}))
        case B.Lift{+a0, +a1, +a2}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Cross{b0}}, B.Tray{a0, a1, a2, a3, a4, a5}, parts, t, i, w)), update_rel(Some{B.Cross{b0}}, B.Tray{a0, a1, a2, a3, a4, a5}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Cross{b0}}, x, parts), {==}))
        case B.Still{}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Cross{b0}}, B.Still{}, parts, t, i, w)), update_rel(Some{B.Cross{b0}}, B.Still{}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Cross{b0}}, x, parts), {==}))
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Span{b0, b1, b2, b3, b4}}, B.Belt{a0, a1, a2}, parts, t, i, w)), update_rel(Some{B.Span{b0, b1, b2, b3, b4}}, B.Belt{a0, a1, a2}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Span{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Span{b0, b1, b2, b3, b4}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Span{b0, b1, b2, b3, b4}}, B.Smelt{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Span{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Span{b0, b1, b2, b3, b4}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, parts, t, i, w)), update_rel(Some{B.Span{b0, b1, b2, b3, b4}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Span{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Span{b0, b1, b2, b3, b4}}, B.Lanes{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Span{b0, b1, b2, b3, b4}}, B.Lanes{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Span{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Span{b0, b1, b2, b3, b4}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, parts, t, i, w)), update_rel(Some{B.Span{b0, b1, b2, b3, b4}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Span{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Span{b0, b1, b2, b3, b4}}, B.Flips{a0, a1, a2, a3}, parts, t, i, w)), update_rel(Some{B.Span{b0, b1, b2, b3, b4}}, B.Flips{a0, a1, a2, a3}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Span{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Lift{+a0, +a1, +a2}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Span{b0, b1, b2, b3, b4}}, B.Tray{a0, a1, a2, a3, a4, a5}, parts, t, i, w)), update_rel(Some{B.Span{b0, b1, b2, b3, b4}}, B.Tray{a0, a1, a2, a3, a4, a5}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Span{b0, b1, b2, b3, b4}}, x, parts), {==}))
        case B.Still{}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Span{b0, b1, b2, b3, b4}}, B.Still{}, parts, t, i, w)), update_rel(Some{B.Span{b0, b1, b2, b3, b4}}, B.Still{}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Span{b0, b1, b2, b3, b4}}, x, parts), {==}))
    case Some{B.Gate{+b0, +b1, +b2}}:
      V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
    case Some{B.Lifter{+b0, +b1, +b2}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Lift{+a0, +a1, +a2}:
          V.lifting_drop(Nat.is_lt(List.length(&2, B.Partner, a2), 2n), U32.is_lt((a0 + b1 : U32), b2), x, parts, t, b0, a0, (a0 + b1 : U32), b2, a1, a2, i, w)
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Still{}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
    case Some{B.Stack{+b0, +b1, +b2}}:
      match c:
        case B.Belt{+a0, +a1, +a2}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Stack{b0, b1, b2}}, B.Belt{a0, a1, a2}, parts, t, i, w)), update_rel(Some{B.Stack{b0, b1, b2}}, B.Belt{a0, a1, a2}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Stack{b0, b1, b2}}, x, parts), {==}))
        case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Stack{b0, b1, b2}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Stack{b0, b1, b2}}, B.Smelt{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Stack{b0, b1, b2}}, x, parts), {==}))
        case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Stack{b0, b1, b2}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, parts, t, i, w)), update_rel(Some{B.Stack{b0, b1, b2}}, B.Held{a0, a1, a2, a3, a4, a5, a6}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Stack{b0, b1, b2}}, x, parts), {==}))
        case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Stack{b0, b1, b2}}, B.Lanes{a0, a1, a2, a3, a4}, parts, t, i, w)), update_rel(Some{B.Stack{b0, b1, b2}}, B.Lanes{a0, a1, a2, a3, a4}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Stack{b0, b1, b2}}, x, parts), {==}))
        case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Stack{b0, b1, b2}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, parts, t, i, w)), update_rel(Some{B.Stack{b0, b1, b2}}, B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Stack{b0, b1, b2}}, x, parts), {==}))
        case B.Flips{+a0, +a1, +a2, +a3}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Stack{b0, b1, b2}}, B.Flips{a0, a1, a2, a3}, parts, t, i, w)), update_rel(Some{B.Stack{b0, b1, b2}}, B.Flips{a0, a1, a2, a3}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Stack{b0, b1, b2}}, x, parts), {==}))
        case B.Lift{+a0, +a1, +a2}:
          V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
        case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Stack{b0, b1, b2}}, B.Tray{a0, a1, a2, a3, a4, a5}, parts, t, i, w)), update_rel(Some{B.Stack{b0, b1, b2}}, B.Tray{a0, a1, a2, a3, a4, a5}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Stack{b0, b1, b2}}, x, parts), {==}))
        case B.Still{}:
          V.rel_drop(x, w, V.moved_of(B.update(Some{B.Stack{b0, b1, b2}}, B.Still{}, parts, t, i, w)), update_rel(Some{B.Stack{b0, b1, b2}}, B.Still{}, False{}, x, parts, {==}, t, i, w, clear_no(Some{B.Stack{b0, b1, b2}}, x, parts), {==}))
    case Some{B.Sink{}}:
      V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))
    case Some{B.Fixed{}}:
      V.rel_drop(x, w, w, V.rel_refl(False{}, x, w))

# ---- The visited block is put back ----

def cnt_head(b: Bool, +x: Nat, +a: Nat, +r: +List<Nat>, e: {Nat.is_eq(a, x) == b : Bool}) -> {V.cnt(a <> r, x) == Nat.add(M.ones(b), V.cnt(r, x)) : Nat}:
  %e : {V.cnt(a <> r, x) == Nat.add(M.ones(_), V.cnt(r, x)) : Nat}
  {==}

def add_swap(+a: Nat, +b: Nat, +c: Nat) -> {Nat.add(a, Nat.add(b, c)) == Nat.add(b, Nat.add(a, c)) : Nat}:
  Equal.trans(Nat, Nat.add(a, Nat.add(b, c)), Nat.add(Nat.add(a, b), c), Nat.add(b, Nat.add(a, c)),
    Equal.sym(Nat, Nat.add(Nat.add(a, b), c), Nat.add(a, Nat.add(b, c)), A.add_assoc(a, b, c)),
    Equal.trans(Nat, Nat.add(Nat.add(a, b), c), Nat.add(Nat.add(b, a), c), Nat.add(b, Nat.add(a, c)),
      Equal.cong(Nat, Nat, n => Nat.add(n, c), Nat.add(a, b), Nat.add(b, a), A.add_comm(a, b)), A.add_assoc(b, a, c)))

def cnt_rev(xs: +List<Nat>, +ys: +List<Nat>, +x: Nat) -> {V.cnt(List.reverse.go(&2, Nat, xs, ys), x) == Nat.add(V.cnt(xs, x), V.cnt(ys, x)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, V.cnt(List.reverse.go(&2, Nat, t, h <> ys), x), Nat.add(V.cnt(t, x), Nat.add(M.ones(Nat.is_eq(h, x)), V.cnt(ys, x))),
        Nat.add(Nat.add(M.ones(Nat.is_eq(h, x)), V.cnt(t, x)), V.cnt(ys, x)), cnt_rev(t, h <> ys, x),
        Equal.trans(Nat, Nat.add(V.cnt(t, x), Nat.add(M.ones(Nat.is_eq(h, x)), V.cnt(ys, x))), Nat.add(M.ones(Nat.is_eq(h, x)), Nat.add(V.cnt(t, x), V.cnt(ys, x))),
          Nat.add(Nat.add(M.ones(Nat.is_eq(h, x)), V.cnt(t, x)), V.cnt(ys, x)), add_swap(V.cnt(t, x), M.ones(Nat.is_eq(h, x)), V.cnt(ys, x)),
          Equal.sym(Nat, Nat.add(Nat.add(M.ones(Nat.is_eq(h, x)), V.cnt(t, x)), V.cnt(ys, x)), Nat.add(M.ones(Nat.is_eq(h, x)), Nat.add(V.cnt(t, x), V.cnt(ys, x))),
            A.add_assoc(M.ones(Nat.is_eq(h, x)), V.cnt(t, x), V.cnt(ys, x)))))

def cnt_go(t: +List<Nat>, +h: Nat, +acc: +List<Nat>, +x: Nat) -> {V.cnt(M.swap.go(t, h, acc), x) == Nat.add(M.ones(Nat.is_eq(h, x)), Nat.add(V.cnt(t, x), V.cnt(acc, x))) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(Nat.is_eq(h, x)), n), V.cnt(List.reverse(&2, Nat, acc), x), V.cnt(acc, x),
        Equal.trans(Nat, V.cnt(List.reverse(&2, Nat, acc), x), Nat.add(V.cnt(acc, x), 0n), V.cnt(acc, x), cnt_rev(acc, Nil{}, x), A.add_zero(V.cnt(acc, x))))
    case Con{+y, +r}:
      +q = {M.ones(Nat.is_eq(y, x)) : Nat}
      +p = {M.ones(Nat.is_eq(h, x)) : Nat}
      Equal.trans(Nat, V.cnt(M.swap.go(r, y, h <> acc), x), Nat.add(q, Nat.add(V.cnt(r, x), Nat.add(p, V.cnt(acc, x)))), Nat.add(p, Nat.add(Nat.add(q, V.cnt(r, x)), V.cnt(acc, x))),
        cnt_go(r, y, h <> acc, x),
        Equal.trans(Nat, Nat.add(q, Nat.add(V.cnt(r, x), Nat.add(p, V.cnt(acc, x)))), Nat.add(q, Nat.add(p, Nat.add(V.cnt(r, x), V.cnt(acc, x)))),
          Nat.add(p, Nat.add(Nat.add(q, V.cnt(r, x)), V.cnt(acc, x))),
          Equal.cong(Nat, Nat, n => Nat.add(q, n), Nat.add(V.cnt(r, x), Nat.add(p, V.cnt(acc, x))), Nat.add(p, Nat.add(V.cnt(r, x), V.cnt(acc, x))), add_swap(V.cnt(r, x), p, V.cnt(acc, x))),
          Equal.trans(Nat, Nat.add(q, Nat.add(p, Nat.add(V.cnt(r, x), V.cnt(acc, x)))), Nat.add(p, Nat.add(q, Nat.add(V.cnt(r, x), V.cnt(acc, x)))),
            Nat.add(p, Nat.add(Nat.add(q, V.cnt(r, x)), V.cnt(acc, x))), add_swap(q, p, Nat.add(V.cnt(r, x), V.cnt(acc, x))),
            Equal.cong(Nat, Nat, n => Nat.add(p, n), Nat.add(q, Nat.add(V.cnt(r, x), V.cnt(acc, x))), Nat.add(Nat.add(q, V.cnt(r, x)), V.cnt(acc, x)),
              Equal.sym(Nat, Nat.add(Nat.add(q, V.cnt(r, x)), V.cnt(acc, x)), Nat.add(q, Nat.add(V.cnt(r, x), V.cnt(acc, x))), A.add_assoc(q, V.cnt(r, x), V.cnt(acc, x)))))))

def cnt_swap(todo: +List<Nat>, +x: Nat) -> {V.cnt(M.swap(todo), x) == V.cnt(todo, x) : Nat}:
  match todo:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, V.cnt(M.swap.go(t, h, Nil{}), x), Nat.add(M.ones(Nat.is_eq(h, x)), Nat.add(V.cnt(t, x), 0n)), Nat.add(M.ones(Nat.is_eq(h, x)), V.cnt(t, x)),
        cnt_go(t, h, Nil{}, x), Equal.cong(Nat, Nat, n => Nat.add(M.ones(Nat.is_eq(h, x)), n), Nat.add(V.cnt(t, x), 0n), V.cnt(t, x), A.add_zero(V.cnt(t, x))))

# What stays of block x, but for its cell, when another one is visited.
def Passed(+x: Nat, +w: B.Work, +v: B.Work) -> Data:
  M.Both(M.Both({V.cnt(V.done_of(v), x) == V.cnt(V.done_of(w), x) : Nat}, {V.left(x, v) == V.left(x, w) : Nat}), V.Stays(V.failed(w), V.failed(v)))

def passed_trans(+x: Nat, +w: B.Work, +v: B.Work, +u: B.Work, a: Passed(x, w, v), b: Passed(x, v, u)) -> Passed(x, w, u):
  ((a1, a2), a3) = a
  ((b1, b2), b3) = b
  ((Equal.trans(Nat, V.cnt(V.done_of(u), x), V.cnt(V.done_of(v), x), V.cnt(V.done_of(w), x), b1, a1), Equal.trans(Nat, V.left(x, u), V.left(x, v), V.left(x, w), b2, a2)),
    V.stays_trans(V.failed(w), V.failed(v), V.failed(u), a3, b3))

def Same(+x: Nat, +w: B.Work, +v: B.Work) -> Data:
  M.Both({V.cell(B.cells_of(v), x) == V.cell(B.cells_of(w), x) : Maybe<&2, B.Cell>}, Passed(x, w, v))

def requeue_other(gone: Bool, +c: B.Cell, +i: Nat, w: B.Work, +x: Nat, +e: No(Nat.is_eq(i, x))) -> Same(x, w, B.requeue(gone, c, i, w)):
  match gone w:
    case True{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      +g = {V.get_other(cells, i, x, c, e) : {V.cell(List.set(&2, B.Cell, cells, i, c), x) == V.cell(cells, x) : Maybe<&2, B.Cell>}}
      (g, (({==}, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(List.set(&2, B.Cell, cells, i, c), x), V.cell(cells, x), g) :
          {Nat.add(V.cnt(M.swap(todo), x), M.ones(B.asleep(_))) == Nat.add(V.cnt(todo, x), V.nap(cells, x)) : Nat}
        Equal.cong(Nat, Nat, n => Nat.add(n, V.nap(cells, x)), V.cnt(M.swap(todo), x), V.cnt(todo, x), cnt_swap(todo, x)))), V.stays_refl(lost || wrong)))
    case False{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      +g = {V.get_other(cells, i, x, c, e) : {V.cell(List.set(&2, B.Cell, cells, i, c), x) == V.cell(cells, x) : Maybe<&2, B.Cell>}}
      (g, (((%Equal.sym(Bool, Nat.is_eq(i, x), False{}, e) : {Nat.add(M.ones(_), V.cnt(done, x)) == V.cnt(done, x) : Nat}
          {==}), (%Equal.sym(Maybe<&2, B.Cell>, V.cell(List.set(&2, B.Cell, cells, i, c), x), V.cell(cells, x), g) :
          {Nat.add(V.cnt(todo, x), M.ones(B.asleep(_))) == Nat.add(V.cnt(todo, x), V.nap(cells, x)) : Nat}
        {==})), V.stays_refl(lost || wrong)))

def settle_other(+i: Nat, r: B.Moved, +x: Nat, +e: No(Nat.is_eq(i, x))) -> Same(x, V.moved_of(r), B.settle(i, r)):
  match r:
    case B.Moved{+c, +w}:
      requeue_other(B.cell_asleep(c), c, i, w, x, e)

def rel_passed(+fix: Bool, +x: Nat, +w: B.Work, +v: B.Work, r: V.Rel(fix, x, w, v)) -> Passed(x, w, v):
  ((a, b), (c, d)) = r
  ((Equal.cong(+List<Nat>, Nat, xs => V.cnt(xs, x), V.done_of(v), V.done_of(w), a), b), d)

def dropped_passed(+x: Nat, +w: B.Work, +v: B.Work, r: V.RelD(x, w, v)) -> Passed(x, w, v):
  ((a, b), (c, d)) = r
  ((Equal.cong(+List<Nat>, Nat, xs => V.cnt(xs, x), V.done_of(v), V.done_of(w), a), b), d)

def keep_same(+fix: Bool, +a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>, +c: Maybe<&2, B.Cell>, +e: {c == b : Maybe<&2, B.Cell>}, k: V.Keep(fix, a, b)) -> V.Keep(fix, a, c):
  %Equal.sym(Maybe<&2, B.Cell>, c, b, e) : V.Keep(fix, a, _)
  k

def drop_same(+a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>, +c: Maybe<&2, B.Cell>, +e: {c == b : Maybe<&2, B.Cell>}, k: V.Dropped(a, b)) -> V.Dropped(a, c):
  %Equal.sym(Maybe<&2, B.Cell>, c, b, e) : V.Dropped(a, _)
  k

def Other(+fix: Bool, +x: Nat, +w: B.Work, +v: B.Work) -> Data:
  M.Both(V.Keep(fix, V.cell(B.cells_of(w), x), V.cell(B.cells_of(v), x)), Passed(x, w, v))

def OtherD(+x: Nat, +w: B.Work, +v: B.Work) -> Data:
  M.Both(V.Dropped(V.cell(B.cells_of(w), x), V.cell(B.cells_of(v), x)), Passed(x, w, v))

def rel_keep(+fix: Bool, +x: Nat, +w: B.Work, +v: B.Work, r: V.Rel(fix, x, w, v)) -> V.Keep(fix, V.cell(B.cells_of(w), x), V.cell(B.cells_of(v), x)):
  ((a, b), (c, d)) = r
  c

def reld_drop(+x: Nat, +w: B.Work, +v: B.Work, r: V.RelD(x, w, v)) -> V.Dropped(V.cell(B.cells_of(w), x), V.cell(B.cells_of(v), x)):
  ((a, b), (c, d)) = r
  c

def then_same(+fix: Bool, +x: Nat, +w: B.Work, +v: B.Work, +u: B.Work, +r: V.Rel(fix, x, w, v), s: Same(x, v, u)) -> Other(fix, x, w, u):
  (e, p) = s
  (keep_same(fix, V.cell(B.cells_of(w), x), V.cell(B.cells_of(v), x), V.cell(B.cells_of(u), x), e, rel_keep(fix, x, w, v, r)), passed_trans(x, w, v, u, rel_passed(fix, x, w, v, r), p))

def then_drop(+x: Nat, +w: B.Work, +v: B.Work, +u: B.Work, +r: V.RelD(x, w, v), s: Same(x, v, u)) -> OtherD(x, w, u):
  (e, p) = s
  (drop_same(V.cell(B.cells_of(w), x), V.cell(B.cells_of(v), x), V.cell(B.cells_of(u), x), e, reld_drop(x, w, v, r)), passed_trans(x, w, v, u, dropped_passed(x, w, v, r), p))

def apart_m(c: Maybe<&2, B.Cell>, +x: Nat) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      apart(d, x)

def stays_true(b: Bool, +c: Bool, e: Yes(c)) -> V.Stays(b, c):
  match b:
    case True{}:
      e
    case False{}:
      Unit{}

def missing_other(+fix: Bool, +x: Nat, +i: Nat, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, w: B.Work, +e: No(Nat.is_eq(i, x))) -> Other(fix, x, w, B.visit(None{}, part, parts, t, i, w)):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (V.keep_refl(fix, V.cell(cells, x)), (((%Equal.sym(Bool, Nat.is_eq(i, x), False{}, e) : {Nat.add(M.ones(_), V.cnt(done, x)) == V.cnt(done, x) : Nat}
        {==}), {==}), stays_true(lost || wrong, True{}, {==})))

# A visit to another block that x is out of reach of.
def visit_rel(c: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(V.open(fix, parts, x)), +t: B.Tick, +i: Nat, +w: B.Work,
  +e: No(Nat.is_eq(i, x)), +h: Yes(clear(fix, part, x, parts)), +s: Yes(apart_m(c, x))) -> Other(fix, x, w, B.visit(c, part, parts, t, i, w)):
  match c:
    case None{}:
      missing_other(fix, x, i, part, parts, t, w, e)
    case Some{+d}:
      +r = {B.update(part, d, parts, t, i, w) : B.Moved}
      then_same(fix, x, w, V.moved_of(r), B.settle(i, r), update_rel(part, d, fix, x, parts, op, t, i, w, h, s), settle_other(i, r, x, e))

def other_drop(+x: Nat, +w: B.Work, +v: B.Work, o: Other(False{}, x, w, v)) -> OtherD(x, w, v):
  ((a, bc), d) = o
  ((V.fuller_thinner(V.core(V.cell(B.cells_of(w), x)), V.core(V.cell(B.cells_of(v), x)), a), bc), d)

# A visit to any other block.
def visit_drop(c: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +e: No(Nat.is_eq(i, x))) -> OtherD(x, w, B.visit(c, part, parts, t, i, w)):
  match c:
    case None{}:
      other_drop(x, w, B.visit(None{}, part, parts, t, i, w), missing_other(False{}, x, i, part, parts, t, w, e))
    case Some{+d}:
      +r = {B.update(part, d, parts, t, i, w) : B.Moved}
      then_drop(x, w, V.moved_of(r), B.settle(i, r), update_drop(part, d, x, parts, t, i, w), settle_other(i, r, x, e))

# ---- The visited block itself ----

def settled(+i: Nat, +c: B.Cell, +v: B.Work) -> Data:
  M.Both({V.cell(B.cells_of(v), i) == Some{c} : Maybe<&2, B.Cell>}, {Nat.add(V.cnt(V.done_of(v), i), V.left(i, v)) == 1n : Nat})
