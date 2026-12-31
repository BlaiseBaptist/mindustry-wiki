import Base
import ./Arith.bend as A
import ./BlockPlace.bend as BP
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastAnyBuild.bend as X
import ./LastPlan.bend as W
import ./LastPlanned.bend as V
import ./LastRoles.bend as R
import ./LastSorted.bend as D
import ./LastWritten.bend as N
import ./Machine.bend as M

# Two plans with the same slots in another order: what LastBuiltTo asks of a print for one holds for the other.

def Yes(b: Bool) -> Data:
  M.Yes(b)

def same_link(a: Maybe<&2, Game.Link>, b: Maybe<&2, Game.Link>) -> Bool:
  match a b:
    case None{} None{}:
      True{}
    case Some{k} Some{l}:
      D.same_spot(k, l)
    case None{} Some{l}:
      False{}
    case Some{k} None{}:
      False{}

def link_true(a: Maybe<&2, Game.Link>, b: Maybe<&2, Game.Link>, +h: Yes(same_link(a, b))) -> {a == b : Maybe<&2, Game.Link>}:
  match a b:
    case None{} None{}:
      {==}
    case Some{+k} Some{+l}:
      Equal.cong(Game.Link, Maybe<&2, Game.Link>, z => Some{z}, k, l, D.spot_true(k, l, h))
    case None{} Some{+l}:
      Empty.absurd({None{} == Some{l} : Maybe<&2, Game.Link>}, M.clash(h))
    case Some{+k} None{}:
      Empty.absurd({Some{k} == None{} : Maybe<&2, Game.Link>}, M.clash(h))

def same_set(a: Maybe<&2, Maybe<&2, M.Item>>, b: Maybe<&2, Maybe<&2, M.Item>>) -> Bool:
  match a b:
    case None{} None{}:
      True{}
    case Some{x} Some{y}:
      X.set_is(x, y)
    case None{} Some{y}:
      False{}
    case Some{x} None{}:
      False{}

def set_true(a: Maybe<&2, Maybe<&2, M.Item>>, b: Maybe<&2, Maybe<&2, M.Item>>, +h: Yes(same_set(a, b))) -> {a == b : Maybe<&2, Maybe<&2, M.Item>>}:
  match a b:
    case None{} None{}:
      {==}
    case Some{+x} Some{+y}:
      Equal.cong(Maybe<&2, M.Item>, Maybe<&2, Maybe<&2, M.Item>>, z => Some{z}, x, y, X.set_true(x, y, h))
    case None{} Some{+x}:
      Empty.absurd({None{} == Some{x} : Maybe<&2, Maybe<&2, M.Item>>}, M.clash(h))
    case Some{+x} None{}:
      Empty.absurd({Some{x} == None{} : Maybe<&2, Maybe<&2, M.Item>>}, M.clash(h))

def slot_is(a: W.Slot, b: W.Slot) -> Bool:
  match a b:
    case W.Slot{b1, x1, y1, s1, t1} W.Slot{b2, x2, y2, s2, t2}:
      Nat.is_eq(V.code(b1), V.code(b2)) && (Nat.is_eq(x1, x2) && (Nat.is_eq(y1, y2) && (same_set(s1, s2) && same_link(t1, t2))))

def slot_true(a: W.Slot, b: W.Slot, +h: Yes(slot_is(a, b))) -> {a == b : W.Slot}:
  match a b:
    case W.Slot{+b1, +x1, +y1, +s1, +t1} W.Slot{+b2, +x2, +y2, +s2, +t2}:
      +c = {Nat.is_eq(V.code(b1), V.code(b2)) : Bool}
      +x = {Nat.is_eq(x1, x2) : Bool}
      +y = {Nat.is_eq(y1, y2) : Bool}
      +s = {same_set(s1, s2) : Bool}
      +t = {same_link(t1, t2) : Bool}
      +h2 = {M.right(c, x && (y && (s && t)), h) : Yes(x && (y && (s && t)))}
      +h3 = {M.right(x, y && (s && t), h2) : Yes(y && (s && t))}
      +h4 = {M.right(y, s && t, h3) : Yes(s && t)}
      %V.block_true(b1, b2, M.left(c, x && (y && (s && t)), h)) : {W.Slot{b1, x1, y1, s1, t1} == W.Slot{_, x2, y2, s2, t2} : W.Slot}
      %A.eq_of_is_eq(x1, x2, M.left(x, y && (s && t), h2)) : {W.Slot{b1, x1, y1, s1, t1} == W.Slot{b1, _, y2, s2, t2} : W.Slot}
      %A.eq_of_is_eq(y1, y2, M.left(y, s && t, h3)) : {W.Slot{b1, x1, y1, s1, t1} == W.Slot{b1, x1, _, s2, t2} : W.Slot}
      %set_true(s1, s2, M.left(s, t, h4)) : {W.Slot{b1, x1, y1, s1, t1} == W.Slot{b1, x1, y1, _, t2} : W.Slot}
      %link_true(t1, t2, M.right(s, t, h4)) : {W.Slot{b1, x1, y1, s1, t1} == W.Slot{b1, x1, y1, s1, _} : W.Slot}
      {==}

def has(q: +List<W.Slot>, +s: W.Slot) -> Bool:
  match q:
    case Nil{}:
      False{}
    case Con{t, r}:
      slot_is(s, t) || has(r, s)

# Every slot of p is one of q's.
def sub(p: +List<W.Slot>, +q: +List<W.Slot>) -> Bool:
  match p:
    case Nil{}:
      True{}
    case Con{s, r}:
      has(q, s) && sub(r, q)

# ---- The tiles ----

def some_has(q: +List<W.Slot>, +s: W.Slot, +t: B.Tile, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +i: Yes(has(q, s)), +h: Yes(N.is_slot(s, t, dx, dy, c, eto))) -> Yes(N.some_slot(q, t, dx, dy, c, eto)):
  match q:
    case Nil{}:
      Empty.absurd(Yes(False{}), M.clash(i))
    case Con{+u, +r}:
      +a = {N.is_slot(u, t, dx, dy, c, eto) : Bool}
      +b = {N.some_slot(r, t, dx, dy, c, eto) : Bool}
      D.or_do(slot_is(s, u), has(r, s), Yes(a || b), i,
        +y => D.or_l(a, b, (%slot_true(s, u, y) : Yes(N.is_slot(_, t, dx, dy, c, eto))
          h)),
        +y => D.or_r(a, b, some_has(r, s, t, dx, dy, c, eto, y, h)))

def some_sub(p: +List<W.Slot>, +q: +List<W.Slot>, +t: B.Tile, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +i: Yes(sub(p, q)), +h: Yes(N.some_slot(p, t, dx, dy, c, eto))) -> Yes(N.some_slot(q, t, dx, dy, c, eto)):
  match p:
    case Nil{}:
      Empty.absurd(Yes(N.some_slot(q, t, dx, dy, c, eto)), M.clash(h))
    case Con{+s, +r}:
      D.or_do(N.is_slot(s, t, dx, dy, c, eto), N.some_slot(r, t, dx, dy, c, eto), Yes(N.some_slot(q, t, dx, dy, c, eto)), h,
        +y => some_has(q, s, t, dx, dy, c, eto, M.left(has(q, s), sub(r, q), i), y),
        +y => some_sub(r, q, t, dx, dy, c, eto, M.right(has(q, s), sub(r, q), i), y))

def all_sub(ts: +List<B.Tile>, +p: +List<W.Slot>, +q: +List<W.Slot>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +i: Yes(sub(p, q)), +h: Yes(N.all_slots(ts, p, dx, dy, c, eto))) -> Yes(N.all_slots(ts, q, dx, dy, c, eto)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +a = {N.some_slot(p, t, dx, dy, c, eto) : Bool}
      +b = {N.all_slots(r, p, dx, dy, c, eto) : Bool}
      M.joined(N.some_slot(q, t, dx, dy, c, eto), N.all_slots(r, q, dx, dy, c, eto), some_sub(p, q, t, dx, dy, c, eto, i, M.left(a, b, h)), all_sub(r, p, q, dx, dy, c, eto, i, M.right(a, b, h)))

# ---- The places ----

def corner_has(q: +List<W.Slot>, +s: W.Slot, +dx: Nat, +dy: Nat, +cs: +List<Game.Link>, +i: Yes(has(q, s)), +h: Yes(D.all_among(N.corners(q, dx, dy), cs))) -> Yes(D.among(cs, N.slot_corner(s, dx, dy))):
  match q:
    case Nil{}:
      Empty.absurd(Yes(D.among(cs, N.slot_corner(s, dx, dy))), M.clash(i))
    case Con{+u, +r}:
      +h2 = {(%N.corners_is(u, r, dx, dy) : Yes(D.all_among(_, cs))
        h) : Yes(D.among(cs, N.slot_corner(u, dx, dy)) && D.all_among(N.corners(r, dx, dy), cs))}
      +a = {D.among(cs, N.slot_corner(u, dx, dy)) : Bool}
      +b = {D.all_among(N.corners(r, dx, dy), cs) : Bool}
      D.or_do(slot_is(s, u), has(r, s), Yes(D.among(cs, N.slot_corner(s, dx, dy))), i,
        +y => (%Equal.sym(W.Slot, s, u, slot_true(s, u, y)) : Yes(D.among(cs, N.slot_corner(_, dx, dy)))
          M.left(a, b, h2)),
        +y => corner_has(r, s, dx, dy, cs, y, M.right(a, b, h2)))

def corners_sub(p: +List<W.Slot>, +q: +List<W.Slot>, +dx: Nat, +dy: Nat, +cs: +List<Game.Link>, +i: Yes(sub(p, q)), +h: Yes(D.all_among(N.corners(q, dx, dy), cs))) -> Yes(D.all_among(N.corners(p, dx, dy), cs)):
  match p:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      %Equal.sym(+List<Game.Link>, N.corners(s <> r, dx, dy), N.slot_corner(s, dx, dy) <> N.corners(r, dx, dy), N.corners_is(s, r, dx, dy)) : Yes(D.all_among(_, cs))
      M.joined(D.among(cs, N.slot_corner(s, dx, dy)), D.all_among(N.corners(r, dx, dy), cs), corner_has(q, s, dx, dy, cs, M.left(has(q, s), sub(r, q), i), h), corners_sub(r, q, dx, dy, cs, M.right(has(q, s), sub(r, q), i), h))

# ---- Where links start ----

def starts_in(s: W.Slot, +r: +List<W.Slot>, +dx: Nat, +dy: Nat, +k: Game.Link, +h: Yes(D.among(V.starts(r, dx, dy), k))) -> Yes(D.among(V.starts(s <> r, dx, dy), k)):
  match s:
    case W.Slot{b, x, y, set, None{}}:
      h
    case W.Slot{b, +x, +y, set, Some{j}}:
      D.or_r(D.same_spot(Game.Link{Nat.add(dx, x), Nat.add(dy, y)}, k), D.among(V.starts(r, dx, dy), k), h)

def start_has(q: +List<W.Slot>, +b: B.Block, +x: Nat, +y: Nat, +set: Maybe<&2, Maybe<&2, M.Item>>, +j: Game.Link, +dx: Nat, +dy: Nat, +k: Game.Link, +i: Yes(has(q, W.Slot{b, x, y, set, Some{j}})), +h: Yes(D.same_spot(Game.Link{Nat.add(dx, x), Nat.add(dy, y)}, k))) -> Yes(D.among(V.starts(q, dx, dy), k)):
  match q:
    case Nil{}:
      Empty.absurd(Yes(False{}), M.clash(i))
    case Con{+u, +r}:
      +s = {W.Slot{b, x, y, set, Some{j}} : W.Slot}
      D.or_do(slot_is(s, u), has(r, s), Yes(D.among(V.starts(u <> r, dx, dy), k)), i,
        +z => (%slot_true(s, u, z) : Yes(D.among(V.starts(_ <> r, dx, dy), k))
          D.or_l(D.same_spot(Game.Link{Nat.add(dx, x), Nat.add(dy, y)}, k), D.among(V.starts(r, dx, dy), k), h)),
        +z => starts_in(u, r, dx, dy, k, start_has(r, b, x, y, set, j, dx, dy, k, z, h)))

def start_one(s: W.Slot, +r: +List<W.Slot>, +q: +List<W.Slot>, +dx: Nat, +dy: Nat, +k: Game.Link, +i: Yes(has(q, s)), +h: Yes(D.among(V.starts(s <> r, dx, dy), k)), more: @+z:Yes(D.among(V.starts(r, dx, dy), k)) -> Yes(D.among(V.starts(q, dx, dy), k))) -> Yes(D.among(V.starts(q, dx, dy), k)):
  match s:
    case W.Slot{b, x, y, set, None{}}:
      more(h)
    case W.Slot{+b, +x, +y, +set, Some{+j}}:
      D.or_do(D.same_spot(Game.Link{Nat.add(dx, x), Nat.add(dy, y)}, k), D.among(V.starts(r, dx, dy), k), Yes(D.among(V.starts(q, dx, dy), k)), h,
        +z => start_has(q, b, x, y, set, j, dx, dy, k, i, z), +z => more(z))

def starts_sub(p: +List<W.Slot>, +q: +List<W.Slot>, +dx: Nat, +dy: Nat, +k: Game.Link, +i: Yes(sub(p, q)), +h: Yes(D.among(V.starts(p, dx, dy), k))) -> Yes(D.among(V.starts(q, dx, dy), k)):
  match p:
    case Nil{}:
      Empty.absurd(Yes(D.among(V.starts(q, dx, dy), k)), M.clash(h))
    case Con{+s, +r}:
      start_one(s, r, q, dx, dy, k, M.left(has(q, s), sub(r, q), i), h, +z => starts_sub(r, q, dx, dy, k, M.right(has(q, s), sub(r, q), i), z))

def aims_sub(+p: +List<W.Slot>, +q: +List<W.Slot>, +dx: Nat, +dy: Nat, eto: Maybe<&2, Game.Link>, +i: Yes(sub(p, q)), +h: Yes(R.aims(V.starts(q, dx, dy), eto))) -> Yes(R.aims(V.starts(p, dx, dy), eto)):
  match eto:
    case None{}:
      {==}
    case Some{+k}:
      D.not_if(D.among(V.starts(p, dx, dy), k), +z => D.both_ways(D.among(V.starts(q, dx, dy), k), h, starts_sub(p, q, dx, dy, k, i, z)))

# The same for LastPlanned.safe, which also lets the link lead askew.
def safe_sub(+p: +List<W.Slot>, +q: +List<W.Slot>, +dx: Nat, +dy: Nat, e: Game.Link, +eto: Maybe<&2, Game.Link>, +i: Yes(sub(p, q)), +h: Yes(V.safe(V.starts(q, dx, dy), e, eto))) -> Yes(V.safe(V.starts(p, dx, dy), e, eto)):
  match e:
    case Game.Link{+x, +y}:
      +k = {Game.Link{x, y} : Game.Link}
      +a = {V.askew(x, y, eto) : Bool}
      +g = {R.aims(V.starts(p, dx, dy), eto) : Bool}
      +n = {Bool.not(D.among(V.starts(p, dx, dy), k)) : Bool}
      +m = {Bool.not(D.among(V.starts(q, dx, dy), k)) : Bool}
      D.or_do(R.aims(V.starts(q, dx, dy), eto), a && m, Yes(g || (a && n)), h,
        +z => D.or_l(g, a && n, aims_sub(p, q, dx, dy, eto, i, z)),
        +z => D.or_r(g, a && n, M.joined(a, n, M.left(a, m, z), aims_sub(p, q, dx, dy, Some{k}, i, M.right(a, m, z)))))
