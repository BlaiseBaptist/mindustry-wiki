import Base
import ./BlockPlace.bend as BP
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastAnyBuild.bend as X
import ./LastOpen.bend as Open
import ./LastOpenT.bend as OpenT
import ./LastPlan.bend as W
import ./LastPlanned.bend as V
import ./LastSorted.bend as D
import ./LastWritten.bend as N
import ./Machine.bend as M

# The turn bit that a gate or sorter starts with, read off by its place, so that it is the same in whatever order the tiles are listed. A run of a
# plan may ask for such bits, and the plan may be chosen by them.

def Yes(b: Bool) -> Data:
  M.Yes(b)

def same_bit(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} True{}:
      True{}
    case False{} False{}:
      True{}
    case True{} False{}:
      False{}
    case False{} True{}:
      False{}

def bit_true(a: Bool, b: Bool, +h: Yes(same_bit(a, b))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(h))

def bit_refl(a: Bool) -> Yes(same_bit(a, a)):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

# The bit that matters: f False for a drawing along x (LastOpen), True for one along y (LastOpenT).
def half(f: Bool, +r: Game.Rot) -> Bool:
  match f:
    case False{}:
      Open.half(r)
    case True{}:
      OpenT.half(r)

def rot_of(t: B.Tile) -> Game.Rot:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      r

# The rotation stored at a place.
def pick(a: Bool, +r: Game.Rot, +s: Game.Rot) -> Game.Rot:
  match a:
    case True{}:
      r
    case False{}:
      s

def rot_at(ts: +List<B.Tile>, +c: Game.Link) -> Game.Rot:
  match ts:
    case Nil{}:
      Game.East{}
    case Con{+t, r}:
      pick(D.same_spot(D.corner(t), c), rot_of(t), rot_at(r, c))

def good(+f: Bool, +ts0: +List<B.Tile>, +t: B.Tile) -> Bool:
  same_bit(half(f, rot_of(t)), half(f, rot_at(ts0, D.corner(t))))

def all_good(us: +List<B.Tile>, +f: Bool, +ts0: +List<B.Tile>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case Con{+u, r}:
      good(f, ts0, u) && all_good(r, f, ts0)

# ---- True for the tiles themselves, if no two stand on one place ----

def pick_far(a: Bool, +f: Bool, +t: B.Tile, +u: B.Tile, +r: +List<B.Tile>, +no: Yes(Bool.not(a)), +h: Yes(good(f, r, u))) -> Yes(same_bit(half(f, rot_of(u)), half(f, pick(a, rot_of(t), rot_at(r, D.corner(u)))))):
  match a:
    case True{}:
      Empty.absurd(Yes(same_bit(half(f, rot_of(u)), half(f, rot_of(t)))), M.clash(no))
    case False{}:
      h

def not_or(a: Bool, -b: Bool, +h: Yes(Bool.not(a || b))) -> Yes(Bool.not(a)):
  match a:
    case True{}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case False{}:
      {==}

def not_or2(a: Bool, -b: Bool, +h: Yes(Bool.not(a || b))) -> Yes(Bool.not(b)):
  match a:
    case True{}:
      Empty.absurd(Yes(Bool.not(b)), M.clash(h))
    case False{}:
      h

def good_more(us: +List<B.Tile>, +f: Bool, +t: B.Tile, +r: +List<B.Tile>, +no: Yes(Bool.not(D.among(D.corners(us), D.corner(t)))), +h: Yes(all_good(us, f, r))) -> Yes(all_good(us, f, t <> r)):
  match us:
    case Nil{}:
      {==}
    case Con{+u, +l}:
      +a = {D.same_spot(D.corner(u), D.corner(t)) : Bool}
      +b = {D.among(D.corners(l), D.corner(t)) : Bool}
      +far = {D.not_if(D.same_spot(D.corner(t), D.corner(u)), +y => D.both_ways(a, not_or(a, b, no), D.spot_back(D.corner(t), D.corner(u), y))) : Yes(Bool.not(D.same_spot(D.corner(t), D.corner(u))))}
      M.joined(good(f, t <> r, u), all_good(l, f, t <> r), pick_far(D.same_spot(D.corner(t), D.corner(u)), f, t, u, r, far, M.left(good(f, r, u), all_good(l, f, r), h)),
        good_more(l, f, t, r, not_or2(a, b, no), M.right(good(f, r, u), all_good(l, f, r), h)))

def pick_here(a: Bool, +f: Bool, +t: B.Tile, +s: Game.Rot, +h: Yes(a)) -> Yes(same_bit(half(f, rot_of(t)), half(f, pick(a, rot_of(t), s)))):
  match a:
    case True{}:
      bit_refl(half(f, rot_of(t)))
    case False{}:
      Empty.absurd(Yes(same_bit(half(f, rot_of(t)), half(f, s))), M.clash(h))

def self_good(ts: +List<B.Tile>, +f: Bool, +o: Yes(D.once(D.corners(ts)))) -> Yes(all_good(ts, f, ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +n = {Bool.not(D.among(D.corners(r), D.corner(t))) : Bool}
      M.joined(good(f, t <> r, t), all_good(r, f, t <> r), pick_here(D.same_spot(D.corner(t), D.corner(t)), f, t, rot_at(r, D.corner(t)), D.spot_refl(D.corner(t))),
        good_more(r, f, t, r, M.left(n, D.once(D.corners(r)), o), self_good(r, f, M.right(n, D.once(D.corners(r)), o))))

# ---- And for them in any order (as LastWritten.carried) ----

def back_put(+u: B.Tile, m: Maybe<&2, +List<B.Tile>>, +v: +List<B.Tile>, +e: {X.put(~B.Tile, u, m) == Some{v} : Maybe<&2, +List<B.Tile>>}, +f: Bool, +ts0: +List<B.Tile>, +hv: Yes(all_good(v, f, ts0)), +r: +List<B.Tile>,
    more: @+w:+List<B.Tile> -> @+z:{m == Some{w} : Maybe<&2, +List<B.Tile>>} -> @+k:Yes(all_good(w, f, ts0)) -> Yes(all_good(r, f, ts0))) -> Yes(good(f, ts0, u) && all_good(r, f, ts0)):
  match m:
    case None{}:
      Empty.absurd(Yes(good(f, ts0, u) && all_good(r, f, ts0)), N.none_some(v, e))
    case Some{+w}:
      +q = {(%Equal.sym(+List<B.Tile>, u <> w, v, N.some_list(u <> w, v, e)) : Yes(all_good(_, f, ts0))
        hv) : Yes(good(f, ts0, u) && all_good(w, f, ts0))}
      M.joined(good(f, ts0, u), all_good(r, f, ts0), M.left(good(f, ts0, u), all_good(w, f, ts0), q), more(w, {==}, M.right(good(f, ts0, u), all_good(w, f, ts0), q)))

def back_here(y: Bool, +t: B.Tile, +u: B.Tile, +ye: {X.tile_is(t, u) == y : Bool}, +r: +List<B.Tile>, +m: Maybe<&2, +List<B.Tile>>, +v: +List<B.Tile>, +e: {X.here(~B.Tile, y, u, r, _ => m) == Some{v} : Maybe<&2, +List<B.Tile>>}, +f: Bool, +ts0: +List<B.Tile>,
    +ht: Yes(good(f, ts0, t)), +hv: Yes(all_good(v, f, ts0)), more: @+w:+List<B.Tile> -> @+z:{m == Some{w} : Maybe<&2, +List<B.Tile>>} -> @+k:Yes(all_good(w, f, ts0)) -> Yes(all_good(r, f, ts0))) -> Yes(good(f, ts0, u) && all_good(r, f, ts0)):
  match y:
    case True{}:
      M.joined(good(f, ts0, u), all_good(r, f, ts0), (%X.tile_true(t, u, ye) : Yes(good(f, ts0, _))
        ht), (%Equal.sym(+List<B.Tile>, r, v, N.some_list(r, v, e)) : Yes(all_good(_, f, ts0))
        hv))
    case False{}:
      back_put(u, m, v, e, f, ts0, hv, r, more)

def back(us: +List<B.Tile>, +t: B.Tile, +v: +List<B.Tile>, +e: {X.without(~B.Tile, ~X.tile_is, t, us) == Some{v} : Maybe<&2, +List<B.Tile>>}, +f: Bool, +ts0: +List<B.Tile>, +ht: Yes(good(f, ts0, t)), +hv: Yes(all_good(v, f, ts0))) -> Yes(all_good(us, f, ts0)):
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      back_here(X.tile_is(t, u), t, u, {==}, r, X.without(~B.Tile, ~X.tile_is, t, r), v, e, f, ts0, ht, hv, +w => +z => +k => back(r, t, w, z, f, ts0, ht, k))

def carried_then(m: Maybe<&2, +List<B.Tile>>, +t: B.Tile, +r: +List<B.Tile>, +us: +List<B.Tile>, +e: {X.without(~B.Tile, ~X.tile_is, t, us) == m : Maybe<&2, +List<B.Tile>>}, +h: Yes(X.then(~B.Tile, m, v => X.mixed(~B.Tile, ~X.tile_is, r, v))), +f: Bool, +ts0: +List<B.Tile>, +ht: Yes(good(f, ts0, t)),
    more: @+v:+List<B.Tile> -> @+k:Yes(X.rearranged(r, v)) -> Yes(all_good(v, f, ts0))) -> Yes(all_good(us, f, ts0)):
  match m:
    case None{}:
      Empty.absurd(Yes(all_good(us, f, ts0)), M.clash(h))
    case Some{+v}:
      back(us, t, v, e, f, ts0, ht, more(v, h))

def carried_nil(us: +List<B.Tile>, +h: Yes(X.empty(~B.Tile, us)), +f: Bool, +ts0: +List<B.Tile>) -> Yes(all_good(us, f, ts0)):
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      Empty.absurd(Yes(all_good(u <> r, f, ts0)), M.clash(h))

def carried(ts: +List<B.Tile>, +us: +List<B.Tile>, +h: Yes(X.rearranged(ts, us)), +f: Bool, +ts0: +List<B.Tile>, +g: Yes(all_good(ts, f, ts0))) -> Yes(all_good(us, f, ts0)):
  match ts:
    case Nil{}:
      carried_nil(us, h, f, ts0)
    case Con{+t, +r}:
      carried_then(X.without(~B.Tile, ~X.tile_is, t, us), t, r, us, {==}, h, f, ts0, M.left(good(f, ts0, t), all_good(r, f, ts0), g), +v => +k => carried(r, v, k, f, ts0, M.right(good(f, ts0, t), all_good(r, f, ts0), g)))

# ---- The bits that a run asks for ----

type Bit is Data:
  Bit{at: Game.Link, on: Bool}

# In the print, with the box at dx, dy.
def held(ks: +List<Bit>, +f: Bool, +ts: +List<B.Tile>, +dx: Nat, +dy: Nat) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{Bit{Game.Link{x, y}, b}, r}:
      same_bit(half(f, rot_at(ts, Game.Link{Nat.add(dx, x), Nat.add(dy, y)})), b) && held(r, f, ts, dx, dy)

def if_at(a: Bool, +b: Bool) -> Bool:
  match a:
    case True{}:
      b
    case False{}:
      True{}

# For the block that stands in place x, y of the plan and stores r.
def asks(ks: +List<Bit>, +f: Bool, +x: Nat, +y: Nat, +r: Game.Rot) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{Bit{Game.Link{u, v}, b}, l}:
      if_at(Nat.is_eq(u, x) && Nat.is_eq(v, y), same_bit(half(f, r), b)) && asks(l, f, x, y, r)

# Slot by slot, for tiles in the order of the plan: this computes when the plan is known and the tiles are not.
def turns(plan: +List<W.Slot>, +ks: +List<Bit>, +f: Bool, +ts: +List<B.Tile>) -> Bool:
  match plan:
    case Nil{}:
      True{}
    case Con{W.Slot{b, x, y, set, to}, p}:
      asks(ks, f, x, y, W.turn(ts)) && turns(p, ks, f, W.tl(ts))

def if_do(a: Bool, +b: Bool, h: @+y:Yes(a) -> Yes(b)) -> Yes(if_at(a, b)):
  match a:
    case True{}:
      h({==})
    case False{}:
      {==}

def asks_do(ks: +List<Bit>, +f: Bool, +x: Nat, +y: Nat, +r: Game.Rot, +ts0: +List<B.Tile>, +dx: Nat, +dy: Nat, +g: Yes(same_bit(half(f, r), half(f, rot_at(ts0, Game.Link{Nat.add(dx, x), Nat.add(dy, y)})))), +h: Yes(held(ks, f, ts0, dx, dy))) -> Yes(asks(ks, f, x, y, r)):
  match ks:
    case Nil{}:
      {==}
    case Con{Bit{Game.Link{+u, +v}, +b}, +l}:
      +p = {same_bit(half(f, rot_at(ts0, Game.Link{Nat.add(dx, u), Nat.add(dy, v)})), b) : Bool}
      +q = {held(l, f, ts0, dx, dy) : Bool}
      M.joined(if_at(Nat.is_eq(u, x) && Nat.is_eq(v, y), same_bit(half(f, r), b)), asks(l, f, x, y, r),
        if_do(Nat.is_eq(u, x) && Nat.is_eq(v, y), same_bit(half(f, r), b), +z =>
          (%bit_true(half(f, rot_at(ts0, Game.Link{Nat.add(dx, u), Nat.add(dy, v)})), b, M.left(p, q, h)) : Yes(same_bit(half(f, r), _))
            %Equal.sym(Game.Link, Game.Link{u, v}, Game.Link{x, y}, D.spot_true(Game.Link{u, v}, Game.Link{x, y}, z)) : Yes(same_bit(half(f, r), half(f, rot_at(ts0, BP.move_link(_, dx, dy)))))
            g)),
        asks_do(l, f, x, y, r, ts0, dx, dy, g, M.right(p, q, h)))

# Tiles that stand slot by slot, of a print that starts with those bits.
def turns_do(plan: +List<W.Slot>, us: +List<B.Tile>, +ks: +List<Bit>, +f: Bool, +ts0: +List<B.Tile>, +dx: Nat, +dy: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +c: Yes(N.each(plan, us, dx, dy, e, eto)), +g: Yes(all_good(us, f, ts0)), +h: Yes(held(ks, f, ts0, dx, dy))) -> Yes(turns(plan, ks, f, us)):
  match plan us:
    case Nil{} us:
      {==}
    case Con{s, p} Nil{}:
      Empty.absurd(Yes(turns(s <> p, ks, f, Nil{})), M.clash(c))
    case Con{W.Slot{+b, +x, +y, +set, +to}, +p} Con{B.Tile{+b2, +x2, +y2, +r, +i, +to2, +ls}, +l}:
      +s = {W.Slot{b, x, y, set, to} : W.Slot}
      +t = {B.Tile{b2, x2, y2, r, i, to2, ls} : B.Tile}
      +c1 = {N.is_slot(s, t, dx, dy, e, eto) : Bool}
      +c2 = {N.each(p, l, dx, dy, e, eto) : Bool}
      +g1 = {good(f, ts0, t) : Bool}
      +g2 = {all_good(l, f, ts0) : Bool}
      M.joined(asks(ks, f, x, y, r), turns(p, ks, f, l),
        asks_do(ks, f, x, y, r, ts0, dx, dy, (%N.slot_at(s, t, dx, dy, e, eto, M.left(c1, c2, c)) : Yes(same_bit(half(f, r), half(f, rot_at(ts0, _))))
          M.left(g1, g2, g)), h),
        turns_do(p, l, ks, f, ts0, dx, dy, e, eto, M.right(c1, c2, c), M.right(g1, g2, g), h))

def bit_or(b: Bool) -> {b == False{} : Bool} | {b == True{} : Bool}:
  match b:
    case False{}:
      Inl{{==}}
    case True{}:
      Inr{{==}}

# ---- One of those bits, for the block in slot j and the entry i of the list ----

def bit_at(ks: +List<Bit>, i: Nat) -> Bool:
  match ks i:
    case Nil{} i:
      False{}
    case Con{Bit{at, b}, r} 0n:
      b
    case Con{k, r} 1n+m:
      bit_at(r, m)

def meets_at(ks: +List<Bit>, i: Nat, +x: Nat, +y: Nat) -> Bool:
  match ks i:
    case Nil{} i:
      False{}
    case Con{Bit{Game.Link{u, v}, b}, r} 0n:
      Nat.is_eq(u, x) && Nat.is_eq(v, y)
    case Con{k, r} 1n+m:
      meets_at(r, m, x, y)

def found(plan: +List<W.Slot>, j: Nat, +ks: +List<Bit>, +i: Nat) -> Bool:
  match plan j:
    case Nil{} j:
      False{}
    case Con{W.Slot{b, x, y, set, to}, p} 0n:
      meets_at(ks, i, x, y)
    case Con{s, p} 1n+m:
      found(p, m, ks, i)

def is_at(a: Bool, +b: Bool, +y: Yes(a), +h: Yes(if_at(a, b))) -> Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd(Yes(b), M.clash(y))

def ask_one(ks: +List<Bit>, i: Nat, +f: Bool, +x: Nat, +y: Nat, +r: Game.Rot, +m: Yes(meets_at(ks, i, x, y)), +h: Yes(asks(ks, f, x, y, r))) -> {half(f, r) == bit_at(ks, i) : Bool}:
  match ks i:
    case Nil{} +i:
      Empty.absurd({half(f, r) == False{} : Bool}, M.clash(m))
    case Con{Bit{Game.Link{+u, +v}, +b}, +l} 0n:
      +a = {Nat.is_eq(u, x) && Nat.is_eq(v, y) : Bool}
      bit_true(half(f, r), b, is_at(a, same_bit(half(f, r), b), m, M.left(if_at(a, same_bit(half(f, r), b)), asks(l, f, x, y, r), h)))
    case Con{Bit{Game.Link{+u, +v}, +b}, +l} 1n++k:
      ask_one(l, k, f, x, y, r, m, M.right(if_at(Nat.is_eq(u, x) && Nat.is_eq(v, y), same_bit(half(f, r), b)), asks(l, f, x, y, r), h))

def asked(plan: +List<W.Slot>, j: Nat, +ks: +List<Bit>, +i: Nat, +f: Bool, +ts: +List<B.Tile>, +m: Yes(found(plan, j, ks, i)), +h: Yes(turns(plan, ks, f, ts))) -> {half(f, W.turn(W.drop(j, ts))) == bit_at(ks, i) : Bool}:
  match plan j:
    case Nil{} +j:
      Empty.absurd({half(f, W.turn(W.drop(j, ts))) == bit_at(ks, i) : Bool}, M.clash(m))
    case Con{W.Slot{+b, +x, +y, +set, +to}, +p} 0n:
      ask_one(ks, i, f, x, y, W.turn(ts), m, M.left(asks(ks, f, x, y, W.turn(ts)), turns(p, ks, f, W.tl(ts)), h))
    case Con{W.Slot{+b, +x, +y, +set, +to}, +p} 1n++k:
      asked(p, k, ks, i, f, W.tl(ts), m, M.right(asks(ks, f, x, y, W.turn(ts)), turns(p, ks, f, W.tl(ts)), h))
