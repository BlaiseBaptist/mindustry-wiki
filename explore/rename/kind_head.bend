import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A tick never changes which cells are smelters. ks says for each place whether a
# smelter's cell stands there; keep_f says that f leaves it so, kind_f that the cell
# f returns is of the kind it got. keep_step at the end is about a tick.
# Written by explore/rename/make_kind.py from the keep laws of SwapStep.bend; what
# it adds by hand is in kind_head.bend.

def smelt(c: B.Cell) -> Bool:
  match c:
    case B.Smelt{a, b, m, p, t}:
      True{}
    case c:
      False{}

def same(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} True{}:
      True{}
    case False{} False{}:
      True{}
    case a b:
      False{}

# The kinds of the cells are ks.
def fitsL_Cell(ks: +List<Bool>, cells: +List<B.Cell>) -> Bool:
  match ks cells:
    case Nil{} Nil{}:
      True{}
    case Con{k, r} Con{c, s}:
      same(k, smelt(c)) && fitsL_Cell(r, s)
    case ks cells:
      False{}

# Place i, if there is one, is of kind b.
def at(ks: +List<Bool>, i: Nat, b: Bool) -> Bool:
  match ks i:
    case Nil{} i:
      True{}
    case Con{k, r} 0n:
      same(k, b)
    case Con{k, r} 1n+i:
      at(r, i, b)

def spot(ks: +List<Bool>, me: Maybe<&2, Nat>, b: Bool) -> Bool:
  match me:
    case None{}:
      True{}
    case Some{i}:
      at(ks, i, b)

def own(ks: +List<Bool>, me: Maybe<&2, Nat>, got: Maybe<&2, B.Cell>) -> Bool:
  match got:
    case None{}:
      True{}
    case Some{c}:
      spot(ks, me, smelt(c))

def off(m: Maybe<&2, Nat>, +ks: +List<Bool>) -> M.Yes(own(ks, m, None{})):
  {==}

def own_get(ks: +List<Bool>, xs: +List<B.Cell>, i: Nat, h: M.Yes(fitsL_Cell(ks, xs))) -> M.Yes(own(ks, Some{i}, List.get(&2, B.Cell, xs, i))):
  match ks xs i:
    case Nil{} Nil{} 0n:
      {==}
    case Nil{} Nil{} 1n+i:
      {==}
    case Nil{} Con{+c, +s} +i:
      Empty.absurd(M.Yes(own(Nil{}, Some{i}, List.get(&2, B.Cell, c <> s, i))), M.clash(h))
    case Con{+k, +r} Nil{} +i:
      Empty.absurd(M.Yes(own(k <> r, Some{i}, List.get(&2, B.Cell, Nil{}, i))), M.clash(h))
    case Con{+k, +r} Con{+c, +s} 0n:
      M.left(same(k, smelt(c)), fitsL_Cell(r, s), h)
    case Con{+k, +r} Con{+c, +s} 1n++i:
      own_down(List.get(&2, B.Cell, s, i), k, r, i, own_get(r, s, i, M.right(same(k, smelt(c)), fitsL_Cell(r, s), h)))

def own_down(got: Maybe<&2, B.Cell>, +k: Bool, +r: +List<Bool>, +i: Nat, h: M.Yes(own(r, Some{i}, got))) -> M.Yes(own(k <> r, Some{1n+i}, got)):
  match got:
    case None{}:
      {==}
    case Some{c}:
      h

def own_at(+ks: +List<Bool>, +xs: +List<B.Cell>, me: Maybe<&2, Nat>, +h: M.Yes(fitsL_Cell(ks, xs))) -> M.Yes(own(ks, me, B.cell_at(xs, me))):
  match me:
    case None{}:
      {==}
    case Some{i}:
      own_get(ks, xs, i, h)

def set_fits(ks: +List<Bool>, xs: +List<B.Cell>, i: Nat, +c: B.Cell, h: M.Yes(fitsL_Cell(ks, xs)), a: M.Yes(at(ks, i, smelt(c)))) -> M.Yes(fitsL_Cell(ks, List.set(&2, B.Cell, xs, i, c))):
  match ks xs i:
    case Nil{} Nil{} 0n:
      {==}
    case Nil{} Nil{} 1n+i:
      {==}
    case Nil{} Con{+d, +s} +i:
      Empty.absurd(M.Yes(fitsL_Cell(Nil{}, List.set(&2, B.Cell, d <> s, i, c))), M.clash(h))
    case Con{+k, +r} Nil{} +i:
      Empty.absurd(M.Yes(fitsL_Cell(k <> r, List.set(&2, B.Cell, Nil{}, i, c))), M.clash(h))
    case Con{+k, +r} Con{+d, +s} 0n:
      M.joined(same(k, smelt(c)), fitsL_Cell(r, s), a, M.right(same(k, smelt(d)), fitsL_Cell(r, s), h))
    case Con{+k, +r} Con{+d, +s} 1n++i:
      +g = {h : M.Yes(same(k, smelt(d)) && fitsL_Cell(r, s))}
      M.joined(same(k, smelt(d)), fitsL_Cell(r, List.set(&2, B.Cell, s, i, c)), M.left(same(k, smelt(d)), fitsL_Cell(r, s), g), set_fits(r, s, i, c, M.right(same(k, smelt(d)), fitsL_Cell(r, s), g), a))

# ---- The cells that take, less_one and toggle return ----

def is_kind(got: Maybe<&2, B.Cell>, b: Bool) -> Bool:
  match got:
    case None{}:
      True{}
    case Some{c}:
      same(smelt(c), b)

def same_true(a: Bool, b: Bool, h: M.Yes(same(a, b))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(h))

def own_kind(got: Maybe<&2, B.Cell>, +b: Bool, +ks: +List<Bool>, +me: Maybe<&2, Nat>, k: M.Yes(is_kind(got, b)), a: M.Yes(spot(ks, me, b))) -> M.Yes(own(ks, me, got)):
  match got:
    case None{}:
      {==}
    case Some{+c}:
      %Equal.sym(Bool, smelt(c), b, same_true(smelt(c), b, k)) : M.Yes(spot(ks, me, _))
      a

def guard_kind(ok: Bool, +c: B.Cell, +b: Bool, h: M.Yes(same(smelt(c), b))) -> M.Yes(is_kind(B.guard(ok, c), b)):
  match ok:
    case True{}:
      h
    case False{}:
      {==}

def belted_kind(l: Maybe<&2, M.Load>, +low: U32) -> M.Yes(is_kind(B.belted(l, low), False{})):
  match l:
    case None{}:
      {==}
    case Some{v}:
      {==}

def belt_in_kind(free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32) -> M.Yes(is_kind(B.belt_in(free, load, item, y, low), False{})):
  match free:
    case False{}:
      {==}
    case True{}:
      belted_kind(M.push(load, item, y), low)

def belt_kind(e: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +item: M.Item, +low: U32) -> M.Yes(is_kind(B.belt_take(e, armored, belt, load, item, low), False{})):
  match e:
    case M.Into{k, +side}:
      belt_in_kind(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, item, M.entry(side), low)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def oven_kind(+coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, item: M.Item) -> M.Yes(is_kind(B.oven_take(coal, sand, made, progress, turn, item), True{})):
  match item:
    case M.Coal{}:
      guard_kind(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, progress, turn}, True{}, {==})
    case M.Sand{}:
      guard_kind(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, progress, turn}, True{}, {==})
    case M.Silicon{}:
      {==}

def hub_kind(held: Maybe<&2, M.Item>, +f: B.From, +item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> M.Yes(is_kind(B.hub_take(held, f, item, sand, coal, silicon), False{})):
  match held:
    case None{}:
      {==}
    case Some{i}:
      {==}

def cross_kind(+near: B.Four, +seen: Bool, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, dir: Game.Rot, +item: M.Item, +tock: Bool) ->
    M.Yes(is_kind(B.cross_take(near, seen, e, n, w, s, dir, item, tock), False{})):
  match dir:
    case Game.East{}:
      guard_kind(B.lane_ok(e, B.pick4(near, Game.East{})), B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s}, False{}, {==})
    case Game.North{}:
      guard_kind(B.lane_ok(n, B.pick4(near, Game.North{})), B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s}, False{}, {==})
    case Game.West{}:
      guard_kind(B.lane_ok(w, B.pick4(near, Game.West{})), B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s}, False{}, {==})
    case Game.South{}:
      guard_kind(B.lane_ok(s, B.pick4(near, Game.South{})), B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))}, False{}, {==})

def stock_kind(item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool) -> M.Yes(same(smelt(B.stock_add(item, sand, coal, silicon, tk, turn, buffer, count, had)), False{})):
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def span_kind(+to: Maybe<&2, B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From, +item: M.Item) ->
    M.Yes(is_kind(B.span_take(to, sand, coal, silicon, tk, turn, buffer, count, had, dir, f, item), False{})):
  guard_kind(Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir)), B.stock_add(item, sand, coal, silicon, tk, turn, buffer, count, had), False{},
    stock_kind(item, sand, coal, silicon, tk, turn, buffer, count, had))

def tray_kind(ok: Bool, +item: M.Item, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat) -> M.Yes(is_kind(B.tray_in(ok, item, count, cool, warm, turn), False{})):
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

@TAKE@

@LESS@

def toggle_kind(f: B.Sides, d: Game.Rot) -> {smelt(B.toggle(f, d)) == False{} : Bool}:
  match f d:
    case B.Sides{e, n, w, s} Game.East{}:
      {==}
    case B.Sides{e, n, w, s} Game.North{}:
      {==}
    case B.Sides{e, n, w, s} Game.West{}:
      {==}
    case B.Sides{e, n, w, s} Game.South{}:
      {==}

def emptied_kind(item: M.Item, +k: Nat, +sand: Nat, +coal: Nat, +silicon: Nat) -> {smelt(B.emptied(item, k, sand, coal, silicon)) == False{} : Bool}:
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def less_kind(item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat) -> {smelt(B.stock_less(item, sand, coal, silicon, tk, turn, buffer, count)) == False{} : Bool}:
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def moved(r: B.Moved) -> B.Cell:
  match r:
    case B.Moved{c, w}:
      c
