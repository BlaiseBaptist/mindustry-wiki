import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M

# Case trees on the board of LastBoard that use more than LastCheck.check_sound: coal and sand have one inlet
# each, a node reaches every smelter, no unset unloader taps a smelter at an outlet, and an end gives nothing
# to the side its link comes from. A view with all that lies in one of the boxes the tree names (sort_sound).
# The trees are printed by explore/rest/sort.

type Tree is Data:
  Starve{i: B.Item, q: Nat}
  Twice{i: B.Item, j: Nat, x: Game.Rot, k: Nat, y: Game.Rot}
  Far{q: Nat}
  Tap{j: Nat, x: Game.Rot}
  Rest{n: Nat}
  Cut{j: Nat, q: B.Q, a: Tree, b: Tree}
  Gap{j: Nat, x: Game.Rot, q: B.R, a: Tree, b: Tree}

# ---- An end and the link to it ----

def leads(s: B.Side, t: B.Stop) -> Bool:
  match s t:
    case B.By{j} B.At{k, d, n}:
      Nat.is_eq(j, k)
    case B.Fire{q} B.Oven{p}:
      Nat.is_eq(q, p)
    case _ _:
      False{}

# Some tile links to j in direction b for sure.
def one_from(ms: +List<B.Mask>, +j: Nat, +b: Game.Rot) -> Bool:
  match ms:
    case Nil{}:
      False{}
    case Con{B.Mask{ks, e, n, w, s}, r}:
      B.all(B.From{j, b}, ks) || one_from(r, j, b)

def bar_side(+f: +List<B.Sides>, +ms: +List<B.Mask>, +j: Nat, +t: B.Stop, +x: Game.Rot) -> Bool:
  Bool.not(leads(B.side(f, j, x), t)) || one_from(ms, j, B.back(x))

# a is an end, and each of its sides that leads to t is one its link comes from.
def barred(+f: +List<B.Sides>, +ms: +List<B.Mask>, +t: B.Stop, a: B.Stop) -> Bool:
  match a:
    case B.Oven{q}:
      False{}
    case B.At{+j, d, n}:
      B.all(B.Ends{}, B.kinds(ms, j)) && (bar_side(f, ms, j, t, Game.East{}) && (bar_side(f, ms, j, t, Game.North{}) && (bar_side(f, ms, j, t, Game.West{}) && bar_side(f, ms, j, t, Game.South{}))))

# Coal or sand can't have come to t from a. Of silicon this says nothing.
def bar(i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +t: B.Stop, +a: B.Stop) -> Bool:
  match i:
    case B.Sil{}:
      False{}
    case o:
      barred(f, ms, t, a)

def sift(xs: +List<B.Stop>, +i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +t: B.Stop) -> +List<B.Stop>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{+x, r}:
      B.put(Bool.not(bar(i, f, ms, t, x)), x, sift(r, i, f, ms, t))

def nexts(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +t: B.Stop) -> +List<B.Stop>:
  sift(B.nexts(i, f, ms, t), i, f, ms, t)

def shut(fuel: Nat, w: B.Front, +i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>) -> Bool:
  match fuel w:
    case 0n w:
      False{}
    case 1n+n B.Front{Nil{}, seen}:
      True{}
    case 1n+n B.Front{Con{+t, r}, seen}:
      Bool.not(B.ends(i, f, ms, t)) && shut(n, B.push(nexts(i, f, ms, t), B.Front{r, seen}), i, f, ms)

def shut_from(+i: B.Item, +q: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>) -> Bool:
  shut(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms)

# ---- The other leaves ----

def sure(+q: B.Q, +ks: +List<B.K>) -> Bool:
  B.any(q, ks) && B.all(q, ks)

def sure_port(+q: B.R, +ps: +List<B.Port>) -> Bool:
  B.any_port(q, ps) && B.all_port(q, ps)

def among(xs: +List<Nat>, +q: Nat) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      Nat.is_eq(x, q) || among(r, q)

# Some tile that may be a node reaches smelter q. rs: which smelters a node on each tile reaches.
def lit(rs: +List<+List<Nat>>, ms: +List<B.Mask>, +q: Nat) -> Bool:
  match rs ms:
    case Con{r, rs} Con{B.Mask{ks, e, n, w, s}, t}:
      (B.any(B.Dead{}, ks) && among(r, q)) || lit(rs, t, q)
    case _ _:
      False{}

def touches(s: B.Sides, +q: Nat) -> Bool:
  match s:
    case B.Sides{e, n, w, s}:
      B.is_fire(e, q) || (B.is_fire(n, q) || (B.is_fire(w, q) || B.is_fire(s, q)))

def bit(b: Bool) -> Nat:
  match b:
    case True{}:
      1n
    case False{}:
      0n

# How many tiles at smelter q may be unloaders.
def lifts(f: +List<B.Sides>, ms: +List<B.Mask>, +q: Nat) -> Nat:
  match f ms:
    case Con{s, r} Con{B.Mask{ks, e, n, w, z}, t}:
      Nat.add(bit(touches(s, q) && B.any(B.Unls{}, ks)), lifts(r, t, q))
    case _ _:
      0n

# Tile a may be a plastanium conveyor. The strip shows an idle one as a link to its own tile that points at a
# smelter (no bridge does that), one that loads as a link to the tile beside it, and the one it faces as an end.
def tray_side(s: B.Side, +ms: +List<B.Mask>, +a: Nat, +r: Game.Rot) -> Bool:
  match s:
    case B.Rim{}:
      False{}
    case B.Fire{q}:
      B.any(B.From{a, r}, B.kinds(ms, a))
    case B.By{+b}:
      B.any(B.To{b}, B.kinds(ms, a)) || (B.any(B.Ends{}, B.kinds(ms, a)) && B.any(B.To{a}, B.kinds(ms, b)))

def tray(+f: +List<B.Sides>, +ms: +List<B.Mask>, +a: Nat) -> Bool:
  tray_side(B.side(f, a, Game.East{}), ms, a, Game.East{}) || (tray_side(B.side(f, a, Game.North{}), ms, a, Game.North{}) ||
    (tray_side(B.side(f, a, Game.West{}), ms, a, Game.West{}) || tray_side(B.side(f, a, Game.South{}), ms, a, Game.South{})))

# Beside a tap: no plastanium conveyor, and a smelter with at most three unloaders.
def calm(s: B.Side, +f: +List<B.Sides>, +ms: +List<B.Mask>) -> Bool:
  match s:
    case B.Rim{}:
      True{}
    case B.Fire{q}:
      Nat.is_le(lifts(f, ms, q), 3n)
    case B.By{a}:
      Bool.not(tray(f, ms, a))

# An unset unloader at a smelter, with an outlet at its side x.
def tap_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +j: Nat, +x: Game.Rot) -> Bool:
  (sure(B.Frees{}, B.kinds(ms, j)) && sure_port(B.Outs{}, B.ports(ms, j, x))) &&
    ((B.some_fire(B.side(f, j, Game.East{})) || (B.some_fire(B.side(f, j, Game.North{})) || (B.some_fire(B.side(f, j, Game.West{})) || B.some_fire(B.side(f, j, Game.South{}))))) &&
      (calm(B.side(f, j, Game.East{}), f, ms) && (calm(B.side(f, j, Game.North{}), f, ms) && (calm(B.side(f, j, Game.West{}), f, ms) && calm(B.side(f, j, Game.South{}), f, ms)))))

def check(t: Tree, +f: +List<B.Sides>, +rs: +List<+List<Nat>>, +ms: +List<B.Mask>, +bs: +List<+List<B.Mask>>) -> Bool:
  match t:
    case Starve{+i, +q}:
      Nat.is_lt(q, 4n) && shut_from(i, q, f, ms)
    case Twice{+i, +j, +x, +k, +y}:
      (sure_port(B.Of{i}, B.ports(ms, j, x)) && sure_port(B.Of{i}, B.ports(ms, k, y))) && Bool.not(Nat.is_eq(j, k) && B.rot(x, y))
    case Far{+q}:
      Nat.is_lt(q, 4n) && Bool.not(lit(rs, ms, q))
    case Tap{j, x}:
      tap_at(f, ms, j, x)
    case Rest{n}:
      B.within(ms, B.box(bs, n))
    case Cut{+j, +q, a, b}:
      check(a, f, rs, B.cut(ms, j, q, True{}), bs) && check(b, f, rs, B.cut(ms, j, q, False{}), bs)
    case Gap{+j, +x, +q, a, b}:
      check(a, f, rs, B.gap(ms, j, x, q, True{}), bs) && check(b, f, rs, B.gap(ms, j, x, q, False{}), bs)

# ---- What a view has to have ----

def Open(+i: B.Item, +f: +List<B.Sides>, +vs: +List<C.View>, +a: B.Stop, +b: B.Stop) -> Type:
  M.Yes(Bool.not(bar(i, f, C.single(vs), a, b)))

# As LastCheck.Walk, and no step goes from an end back to where its link comes from.
def Walk(xs: +List<B.Stop>, +a: B.Stop, +i: B.Item, +f: +List<B.Sides>, +vs: +List<C.View>) -> Type:
  match xs:
    case Nil{}:
      C.Ends(i, f, vs, a)
    case Con{+b, r}:
      (C.Next(i, f, vs, a, b) & Open(i, f, vs, a, b)) & Walk(r, b, i, f, vs)

def Served(+f: +List<B.Sides>, +vs: +List<C.View>, +i: B.Item, +q: Nat) -> Type:
  &xs:+List<B.Stop> -> Walk(xs, B.Oven{q}, i, f, vs)

def Works(+f: +List<B.Sides>, +vs: +List<C.View>) -> Type:
  @+i:B.Item -> @+q:Nat -> M.Yes(Nat.is_lt(q, 4n)) -> Served(f, vs, i, q)

# Coal has one inlet, and sand has one.
def Single(+vs: +List<C.View>) -> Type:
  @+i:B.Item -> @+j:Nat -> @+x:Game.Rot -> @+k:Nat -> @+y:Game.Rot -> M.Yes(C.rim(vs, j, x, B.Of{i})) -> M.Yes(C.rim(vs, k, y, B.Of{i})) -> M.Yes(Nat.is_eq(j, k) && B.rot(x, y))

def Lit(+rs: +List<+List<Nat>>, +vs: +List<C.View>) -> Type:
  @+q:Nat -> M.Yes(Nat.is_lt(q, 4n)) -> M.Yes(lit(rs, C.single(vs), q))

def Untapped(+f: +List<B.Sides>, +vs: +List<C.View>) -> Type:
  @+j:Nat -> @+x:Game.Rot -> M.Yes(Bool.not(tap_at(f, C.single(vs), j, x)))

def Sound(+f: +List<B.Sides>, +rs: +List<+List<Nat>>, +vs: +List<C.View>) -> Type:
  Works(f, vs) & (Single(vs) & (Lit(rs, vs) & Untapped(f, vs)))

# ---- What is sure for the masks is so for the view ----

def one_from_at(vs: +List<C.View>, ms: +List<B.Mask>, +j: Nat, +b: Game.Rot, fit: C.Fits(vs, ms), h: M.Yes(one_from(ms, j, b))) -> M.Yes(one_from(C.single(vs), j, b)):
  match vs ms:
    case Nil{} Nil{}:
      h
    case Nil{} Con{m, t}:
      C.lost_mask(m, t, M.Yes(one_from(Nil{}, j, b)), fit)
    case Con{C.View{k, e, n, w, s}, r} Nil{}:
      Empty.absurd(M.Yes(one_from(C.single(C.View{k, e, n, w, s} <> r), j, b)), fit)
    case Con{C.View{+k, e, n, w, s}, +r} Con{B.Mask{+ks, x, y, z, u}, +t}:
      (g, (h1, (h2, (h3, (h4, more))))) = fit
      C.or_do(B.all(B.From{j, b}, ks), one_from(t, j, b), M.Yes(one_from(C.single(C.View{k, e, n, w, s} <> r), j, b)), h,
        a => C.or_l(B.all(B.From{j, b}, [k]), one_from(C.single(r), j, b), C.all_here(B.From{j, b}, k, C.all_has(ks, k, B.From{j, b}, g, a))),
        a => C.or_r(B.all(B.From{j, b}, [k]), one_from(C.single(r), j, b), one_from_at(r, t, j, b, more, a)))

def bar_side_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +j: Nat, +t: B.Stop, +x: Game.Rot, h: M.Yes(bar_side(f, ms, j, t, x))) -> M.Yes(bar_side(f, C.single(vs), j, t, x)):
  C.or_map(Bool.not(leads(B.side(f, j, x), t)), one_from(ms, j, B.back(x)), Bool.not(leads(B.side(f, j, x), t)), one_from(C.single(vs), j, B.back(x)), h, a => a, a => one_from_at(vs, ms, j, B.back(x), fit, a))

def barred_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +t: B.Stop, a: B.Stop, h: M.Yes(barred(f, ms, t, a))) -> M.Yes(barred(f, C.single(vs), t, a)):
  match a:
    case B.Oven{q}:
      h
    case B.At{+j, d, n}:
      +vz = C.single(vs)
      C.and_map(B.all(B.Ends{}, B.kinds(ms, j)), bar_side(f, ms, j, t, Game.East{}) && (bar_side(f, ms, j, t, Game.North{}) && (bar_side(f, ms, j, t, Game.West{}) && bar_side(f, ms, j, t, Game.South{}))),
        B.all(B.Ends{}, B.kinds(vz, j)), bar_side(f, vz, j, t, Game.East{}) && (bar_side(f, vz, j, t, Game.North{}) && (bar_side(f, vz, j, t, Game.West{}) && bar_side(f, vz, j, t, Game.South{}))), h,
        u => C.all_at(vs, ms, j, B.Ends{}, fit, u),
        +u => C.and_map(bar_side(f, ms, j, t, Game.East{}), bar_side(f, ms, j, t, Game.North{}) && (bar_side(f, ms, j, t, Game.West{}) && bar_side(f, ms, j, t, Game.South{})),
          bar_side(f, vz, j, t, Game.East{}), bar_side(f, vz, j, t, Game.North{}) && (bar_side(f, vz, j, t, Game.West{}) && bar_side(f, vz, j, t, Game.South{})), u,
          v => bar_side_at(f, ms, vs, fit, j, t, Game.East{}, v),
          +v => C.and_map(bar_side(f, ms, j, t, Game.North{}), bar_side(f, ms, j, t, Game.West{}) && bar_side(f, ms, j, t, Game.South{}), bar_side(f, vz, j, t, Game.North{}), bar_side(f, vz, j, t, Game.West{}) && bar_side(f, vz, j, t, Game.South{}), v,
            z => bar_side_at(f, ms, vs, fit, j, t, Game.North{}, z),
            +z => C.and_map(bar_side(f, ms, j, t, Game.West{}), bar_side(f, ms, j, t, Game.South{}), bar_side(f, vz, j, t, Game.West{}), bar_side(f, vz, j, t, Game.South{}), z,
              y => bar_side_at(f, ms, vs, fit, j, t, Game.West{}, y), y => bar_side_at(f, ms, vs, fit, j, t, Game.South{}, y)))))

def bar_at(i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +t: B.Stop, +a: B.Stop, h: M.Yes(bar(i, f, ms, t, a))) -> M.Yes(bar(i, f, C.single(vs), t, a)):
  match i:
    case B.Coal{}:
      barred_at(f, ms, vs, fit, t, a, h)
    case B.Sand{}:
      barred_at(f, ms, vs, fit, t, a, h)
    case B.Sil{}:
      h

def sift_has(xs: +List<B.Stop>, +i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +t: B.Stop, +s: B.Stop, h: M.Yes(B.mem(xs, s)), +no: M.Yes(Bool.not(bar(i, f, ms, t, s)))) -> M.Yes(B.mem(sift(xs, i, f, ms, t), s)):
  match xs:
    case Nil{}:
      h
    case Con{+x, +r}:
      C.or_do(B.same(x, s), B.mem(r, s), M.Yes(B.mem(sift(x <> r, i, f, ms, t), s)), h,
        e => (%Equal.sym(B.Stop, x, s, C.stop_true(x, s, e)) : M.Yes(B.mem(B.put(Bool.not(bar(i, f, ms, t, _)), _, sift(r, i, f, ms, t)), s))
          C.put_here(Bool.not(bar(i, f, ms, t, s)), s, sift(r, i, f, ms, t), no)),
        e => C.put_skip(Bool.not(bar(i, f, ms, t, x)), x, sift(r, i, f, ms, t), s, sift_has(r, i, f, ms, t, s, e, no)))

def next_at(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +a: B.Stop, +b: B.Stop, h: C.Next(i, f, vs, a, b) & Open(i, f, vs, a, b)) -> M.Yes(B.mem(nexts(i, f, ms, a), b)):
  (g, o) = h
  sift_has(B.nexts(i, f, ms, a), i, f, ms, a, b, C.next_at(i, f, ms, vs, fit, a, b, g), C.not_more(bar(i, f, ms, a, b), bar(i, f, C.single(vs), a, b), e => bar_at(i, f, ms, vs, fit, a, b, e), o))

# ---- The search is closed (as in LastCheck, for this file's nexts) ----

# What the search has seen when it stops.
def final(fuel: Nat, w: B.Front, +i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>) -> +List<B.Stop>:
  match fuel w:
    case 0n B.Front{todo, seen}:
      seen
    case 1n+n B.Front{Nil{}, seen}:
      seen
    case 1n+n B.Front{Con{+t, r}, seen}:
      final(n, B.push(nexts(i, f, ms, t), B.Front{r, seen}), i, f, ms)

def Done(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +seen: +List<B.Stop>, +s: B.Stop) -> Type:
  M.Yes(Bool.not(B.ends(i, f, ms, s))) & (@+t:B.Stop -> M.Yes(B.mem(nexts(i, f, ms, s), t)) -> M.Yes(B.mem(seen, t)))

def Kept(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +w: B.Front) -> Type:
  @+s:B.Stop -> M.Yes(B.mem(B.seen_of(w), s)) -> M.Yes(B.mem(C.todo_of(w), s)) | Done(i, f, ms, B.seen_of(w), s)

def done_more(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +xs: +List<B.Stop>, +w: B.Front, +s: B.Stop, h: Done(i, f, ms, B.seen_of(w), s)) -> Done(i, f, ms, B.seen_of(B.push(xs, w)), s):
  (a, b) = h
  (a, +t => m => C.push_seen(xs, w, t, b(t, m)))

def kept_next(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +t: B.Stop, +r: +List<B.Stop>, +seen: +List<B.Stop>, +no: M.Yes(Bool.not(B.ends(i, f, ms, t))), k: Kept(i, f, ms, B.Front{t <> r, seen})) -> Kept(i, f, ms, B.push(nexts(i, f, ms, t), B.Front{r, seen})):
  +xs = nexts(i, f, ms, t)
  +w = {B.Front{r, seen} : B.Front}
  +s => h => C.split_or(M.Yes(B.mem(C.todo_of(B.push(xs, w)), s)), M.Yes(B.mem(seen, s)), M.Yes(B.mem(C.todo_of(B.push(xs, w)), s)) | Done(i, f, ms, B.seen_of(B.push(xs, w)), s), C.push_split(xs, w, s, h),
    a => Inl{a},
    a => C.split_or(M.Yes(B.same(t, s) || B.mem(r, s)), Done(i, f, ms, seen, s), M.Yes(B.mem(C.todo_of(B.push(xs, w)), s)) | Done(i, f, ms, B.seen_of(B.push(xs, w)), s), k(s, a),
      b => C.or_do(B.same(t, s), B.mem(r, s), M.Yes(B.mem(C.todo_of(B.push(xs, w)), s)) | Done(i, f, ms, B.seen_of(B.push(xs, w)), s), b,
        e => Inr{(%C.stop_true(t, s, e) : Done(i, f, ms, B.seen_of(B.push(xs, w)), _)
          (no, +u => m => C.push_new(xs, w, u, m)))},
        e => Inl{C.push_todo(xs, w, s, e)}),
      b => Inr{done_more(i, f, ms, xs, w, s, b)}))

def closed(fuel: Nat, w: B.Front, +i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +e: M.Yes(shut(fuel, w, i, f, ms)), k: Kept(i, f, ms, w), +s: B.Stop, h: M.Yes(B.mem(final(fuel, w, i, f, ms), s))) -> Done(i, f, ms, final(fuel, w, i, f, ms), s):
  match fuel w:
    case 0n B.Front{todo, seen}:
      Empty.absurd(Done(i, f, ms, seen, s), M.clash(e))
    case 1n+n B.Front{Nil{}, +seen}:
      C.split_or(M.Yes(False{}), Done(i, f, ms, seen, s), Done(i, f, ms, seen, s), k(s, h), a => Empty.absurd(Done(i, f, ms, seen, s), M.clash(a)), a => a)
    case 1n++n B.Front{Con{+t, +r}, +seen}:
      +w1 = B.push(nexts(i, f, ms, t), B.Front{r, seen})
      closed(n, w1, i, f, ms, M.right(Bool.not(B.ends(i, f, ms, t)), shut(n, w1, i, f, ms), e), kept_next(i, f, ms, t, r, seen, M.left(Bool.not(B.ends(i, f, ms, t)), shut(n, w1, i, f, ms), e), k), s, h)

def final_keeps(fuel: Nat, w: B.Front, +i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +s: B.Stop, h: M.Yes(B.mem(B.seen_of(w), s))) -> M.Yes(B.mem(final(fuel, w, i, f, ms), s)):
  match fuel w:
    case 0n B.Front{todo, seen}:
      h
    case 1n+n B.Front{Nil{}, seen}:
      h
    case 1n+n B.Front{Con{+t, +r}, +seen}:
      final_keeps(n, B.push(nexts(i, f, ms, t), B.Front{r, seen}), i, f, ms, s, C.push_seen(nexts(i, f, ms, t), B.Front{r, seen}, s, h))

def done_next(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +seen: +List<B.Stop>, +s: B.Stop, +t: B.Stop, d: Done(i, f, ms, seen, s), h: M.Yes(B.mem(nexts(i, f, ms, s), t))) -> M.Yes(B.mem(seen, t)):
  (a, b) = d
  b(t, h)

def done_no(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +seen: +List<B.Stop>, +s: B.Stop, d: Done(i, f, ms, seen, s)) -> M.Yes(Bool.not(B.ends(i, f, ms, s))):
  (a, b) = d
  a

# No walk of item i leads from smelter q to an end.
def no_walk(xs: +List<B.Stop>, +a: B.Stop, +i: B.Item, +q: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +e: M.Yes(shut_from(i, q, f, ms)), +h: M.Yes(B.mem(final(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms), a)), w: Walk(xs, a, i, f, vs)) -> Empty:
  match xs:
    case Nil{}:
      C.not_both(B.ends(i, f, ms, a), C.ends_at(i, f, ms, vs, fit, a, w), done_no(i, f, ms, final(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms), a, closed(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms, e, +s => m => Inl{m}, a, h)))
    case Con{+b, +r}:
      (step, rest) = w
      no_walk(r, b, i, q, f, ms, vs, fit, e, done_next(i, f, ms, final(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms), a, b, closed(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms, e, +s => m => Inl{m}, a, h), next_at(i, f, ms, vs, fit, a, b, step)), rest)

def unserved(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +i: B.Item, +q: Nat, e: M.Yes(shut_from(i, q, f, ms)), h: Served(f, vs, i, q)) -> Empty:
  (xs, w) = h
  no_walk(xs, B.Oven{q}, i, q, f, ms, vs, fit, e, final_keeps(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms, B.Oven{q}, C.or_l(B.same(B.Oven{q}, B.Oven{q}), False{}, C.stop_same(B.Oven{q}))), w)

# ---- The other leaves ----

def sure_at(vs: +List<C.View>, ms: +List<B.Mask>, j: Nat, +q: B.Q, fit: C.Fits(vs, ms), +h: M.Yes(sure(q, B.kinds(ms, j)))) -> M.Yes(sure(q, B.kinds(C.single(vs), j))):
  match vs ms j:
    case Nil{} Nil{} j:
      h
    case Nil{} Con{m, t} j:
      C.lost_mask(m, t, M.Yes(sure(q, B.kinds(Nil{}, j))), fit)
    case Con{C.View{k, e, n, w, s}, r} Nil{} j:
      Empty.absurd(M.Yes(sure(q, B.kinds(C.single(C.View{k, e, n, w, s} <> r), j))), fit)
    case Con{C.View{+k, e, n, w, s}, r} Con{B.Mask{+ks, x, y, z, u}, t} 0n:
      (g, rest) = fit
      +a = C.all_has(ks, k, q, g, M.right(B.any(q, ks), B.all(q, ks), h))
      M.joined(B.any(q, [k]), B.all(q, [k]), C.or_l(B.ask(q, k), False{}, a), C.all_here(q, k, a))
    case Con{C.View{k, e, n, w, s}, r} Con{B.Mask{ks, x, y, z, u}, t} 1n+i:
      (g, (h1, (h2, (h3, (h4, more))))) = fit
      sure_at(r, t, i, q, more, h)

def port_sure(v: C.View, x: Game.Rot, +q: B.R, -r: +List<C.View>, a: M.Yes(B.all_port(q, B.ports(C.single(v <> r), 0n, x)))) -> M.Yes(B.ask_port(q, C.port_in(v, x))):
  match v x:
    case C.View{k, +e, n, w, s} Game.East{}:
      M.left(B.ask_port(q, e), True{}, a)
    case C.View{k, e, +n, w, s} Game.North{}:
      M.left(B.ask_port(q, n), True{}, a)
    case C.View{k, e, n, +w, s} Game.West{}:
      M.left(B.ask_port(q, w), True{}, a)
    case C.View{k, e, n, w, +s} Game.South{}:
      M.left(B.ask_port(q, s), True{}, a)

def rim_at(vs: +List<C.View>, ms: +List<B.Mask>, j: Nat, +x: Game.Rot, +q: B.R, +fit: C.Fits(vs, ms), +h: M.Yes(sure_port(q, B.ports(ms, j, x)))) -> M.Yes(C.rim(vs, j, x, q)):
  match vs ms j:
    case Nil{} Nil{} j:
      M.left(False{}, True{}, h)
    case Nil{} Con{m, t} j:
      C.lost_mask(m, t, M.Yes(C.rim(Nil{}, j, x, q)), fit)
    case Con{+v, r} Nil{} j:
      C.lost(v, r, M.Yes(C.rim(v <> r, j, x, q)), fit)
    case Con{+v, +r} Con{+m, +t} 0n:
      port_sure(v, x, q, r, C.all_port_at(v <> r, m <> t, 0n, x, q, fit, M.right(B.any_port(q, B.port_of(m, x)), B.all_port(q, B.port_of(m, x)), h)))
    case Con{+v, +r} Con{+m, +t} 1n++i:
      rim_at(r, t, i, x, q, C.fits_tail(v, r, m, t, fit), h)

def port_one(+q: B.R, +p: B.Port, +a: M.Yes(B.ask_port(q, p))) -> M.Yes(sure_port(q, [p])):
  M.joined(B.any_port(q, [p]), B.all_port(q, [p]), C.or_l(B.ask_port(q, p), False{}, a), C.all_port_one(q, p, a))

def one_port(-k: B.K, e: B.Port, n: B.Port, w: B.Port, s: B.Port, x: Game.Rot, +q: B.R, -r: +List<C.View>, a: M.Yes(B.ask_port(q, C.port_in(C.View{k, e, n, w, s}, x)))) -> M.Yes(sure_port(q, B.ports(C.single(C.View{k, e, n, w, s} <> r), 0n, x))):
  match x:
    case Game.East{}:
      port_one(q, e, a)
    case Game.North{}:
      port_one(q, n, a)
    case Game.West{}:
      port_one(q, w, a)
    case Game.South{}:
      port_one(q, s, a)

def port_at(vs: +List<C.View>, ms: +List<B.Mask>, j: Nat, +x: Game.Rot, +q: B.R, +fit: C.Fits(vs, ms), +h: M.Yes(sure_port(q, B.ports(ms, j, x)))) -> M.Yes(sure_port(q, B.ports(C.single(vs), j, x))):
  match vs ms j:
    case Nil{} Nil{} j:
      h
    case Nil{} Con{m, t} j:
      C.lost_mask(m, t, M.Yes(sure_port(q, B.ports(Nil{}, j, x))), fit)
    case Con{+v, r} Nil{} j:
      C.lost(v, r, M.Yes(sure_port(q, B.ports(C.single(v <> r), j, x))), fit)
    case Con{C.View{+k, +e, +n, +w, +s}, +r} Con{+m, +t} 0n:
      one_port(k, e, n, w, s, x, q, r, rim_at(C.View{k, e, n, w, s} <> r, m <> t, 0n, x, q, fit, h))
    case Con{C.View{+k, +e, +n, +w, +s}, +r} Con{+m, +t} 1n++i:
      port_at(r, t, i, x, q, C.fits_tail(C.View{k, e, n, w, s}, r, m, t, fit), h)

def once(+vs: +List<C.View>, +ms: +List<B.Mask>, +fit: C.Fits(vs, ms), +i: B.Item, +j: Nat, +x: Game.Rot, +k: Nat, +y: Game.Rot, s: Single(vs), +h: M.Yes((sure_port(B.Of{i}, B.ports(ms, j, x)) && sure_port(B.Of{i}, B.ports(ms, k, y))) && Bool.not(Nat.is_eq(j, k) && B.rot(x, y)))) -> Empty:
  +a = sure_port(B.Of{i}, B.ports(ms, j, x))
  +b = sure_port(B.Of{i}, B.ports(ms, k, y))
  +c = Nat.is_eq(j, k) && B.rot(x, y)
  +ab = M.left(a && b, Bool.not(c), h)
  C.not_both(c, s(i, j, x, k, y, rim_at(vs, ms, j, x, B.Of{i}, fit, M.left(a, b, ab)), rim_at(vs, ms, k, y, B.Of{i}, fit, M.right(a, b, ab))), M.right(a && b, Bool.not(c), h))

def lit_at(rs: +List<+List<Nat>>, vs: +List<C.View>, ms: +List<B.Mask>, +q: Nat, fit: C.Fits(vs, ms), h: M.Yes(lit(rs, C.single(vs), q))) -> M.Yes(lit(rs, ms, q)):
  match rs vs ms:
    case Nil{} vs ms:
      Empty.absurd(M.Yes(lit(Nil{}, ms, q)), M.clash(h))
    case Con{p, rs} Nil{} ms:
      Empty.absurd(M.Yes(lit(p <> rs, ms, q)), M.clash(h))
    case Con{p, rs} Con{+v, r} Nil{}:
      C.lost(v, r, M.Yes(lit(p <> rs, Nil{}, q)), fit)
    case Con{+p, +rs} Con{C.View{+k, e, n, w, s}, +r} Con{B.Mask{+ks, x, y, z, u}, +t}:
      (g, (h1, (h2, (h3, (h4, more))))) = fit
      C.or_do(B.any(B.Dead{}, [k]) && among(p, q), lit(rs, C.single(r), q), M.Yes((B.any(B.Dead{}, ks) && among(p, q)) || lit(rs, t, q)), h,
        +a => C.or_l(B.any(B.Dead{}, ks) && among(p, q), lit(rs, t, q), M.joined(B.any(B.Dead{}, ks), among(p, q), C.one_any(ks, k, B.Dead{}, g, M.left(B.any(B.Dead{}, [k]), among(p, q), a)), M.right(B.any(B.Dead{}, [k]), among(p, q), a))),
        a => C.or_r(B.any(B.Dead{}, ks) && among(p, q), lit(rs, t, q), lit_at(rs, r, t, q, more, a)))

# ---- A tap ----

def any_of(vs: +List<C.View>, ms: +List<B.Mask>, j: Nat, +q: B.Q, fit: C.Fits(vs, ms), h: M.Yes(B.any(q, B.kinds(C.single(vs), j)))) -> M.Yes(B.any(q, B.kinds(ms, j))):
  match vs ms j:
    case Nil{} ms j:
      Empty.absurd(M.Yes(B.any(q, B.kinds(ms, j))), M.clash(h))
    case Con{+v, r} Nil{} j:
      C.lost(v, r, M.Yes(B.any(q, B.kinds(Nil{}, j))), fit)
    case Con{C.View{+k, e, n, w, s}, r} Con{B.Mask{+ks, x, y, z, u}, t} 0n:
      (g, rest) = fit
      C.one_any(ks, k, q, g, h)
    case Con{C.View{k, e, n, w, s}, r} Con{B.Mask{ks, x, y, z, u}, t} 1n+i:
      (g, (h1, (h2, (h3, (h4, more))))) = fit
      any_of(r, t, i, q, more, h)

def tray_side_of(s: B.Side, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +a: Nat, +r: Game.Rot, h: M.Yes(tray_side(s, C.single(vs), a, r))) -> M.Yes(tray_side(s, ms, a, r)):
  match s:
    case B.Rim{}:
      h
    case B.Fire{q}:
      any_of(vs, ms, a, B.From{a, r}, fit, h)
    case B.By{+b}:
      +vz = C.single(vs)
      C.or_map(B.any(B.To{b}, B.kinds(vz, a)), B.any(B.Ends{}, B.kinds(vz, a)) && B.any(B.To{a}, B.kinds(vz, b)), B.any(B.To{b}, B.kinds(ms, a)), B.any(B.Ends{}, B.kinds(ms, a)) && B.any(B.To{a}, B.kinds(ms, b)), h,
        u => any_of(vs, ms, a, B.To{b}, fit, u),
        +u => C.and_map(B.any(B.Ends{}, B.kinds(vz, a)), B.any(B.To{a}, B.kinds(vz, b)), B.any(B.Ends{}, B.kinds(ms, a)), B.any(B.To{a}, B.kinds(ms, b)), u,
          v => any_of(vs, ms, a, B.Ends{}, fit, v), v => any_of(vs, ms, b, B.To{a}, fit, v)))

def tray_of(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +a: Nat, h: M.Yes(tray(f, C.single(vs), a))) -> M.Yes(tray(f, ms, a)):
  +vz = C.single(vs)
  +e = B.side(f, a, Game.East{})
  +n = B.side(f, a, Game.North{})
  +w = B.side(f, a, Game.West{})
  +s = B.side(f, a, Game.South{})
  C.or_map(tray_side(e, vz, a, Game.East{}), tray_side(n, vz, a, Game.North{}) || (tray_side(w, vz, a, Game.West{}) || tray_side(s, vz, a, Game.South{})),
    tray_side(e, ms, a, Game.East{}), tray_side(n, ms, a, Game.North{}) || (tray_side(w, ms, a, Game.West{}) || tray_side(s, ms, a, Game.South{})), h,
    u => tray_side_of(e, ms, vs, fit, a, Game.East{}, u),
    u => C.or_map(tray_side(n, vz, a, Game.North{}), tray_side(w, vz, a, Game.West{}) || tray_side(s, vz, a, Game.South{}), tray_side(n, ms, a, Game.North{}), tray_side(w, ms, a, Game.West{}) || tray_side(s, ms, a, Game.South{}), u,
      v => tray_side_of(n, ms, vs, fit, a, Game.North{}, v),
      v => C.or_map(tray_side(w, vz, a, Game.West{}), tray_side(s, vz, a, Game.South{}), tray_side(w, ms, a, Game.West{}), tray_side(s, ms, a, Game.South{}), v,
        z => tray_side_of(w, ms, vs, fit, a, Game.West{}, z), z => tray_side_of(s, ms, vs, fit, a, Game.South{}, z))))

def bit_le(a: Bool, b: Bool, f: M.Yes(a) -> M.Yes(b)) -> M.Yes(Nat.is_le(bit(a), bit(b))):
  match a b:
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      f({==})

def lifts_le(f: +List<B.Sides>, vs: +List<C.View>, ms: +List<B.Mask>, +q: Nat, fit: C.Fits(vs, ms)) -> M.Yes(Nat.is_le(lifts(f, C.single(vs), q), lifts(f, ms, q))):
  match f vs ms:
    case Nil{} vs ms:
      {==}
    case Con{s, r} Nil{} Nil{}:
      {==}
    case Con{+s, +r} Nil{} Con{+m, +t}:
      C.lost_mask(m, t, M.Yes(Nat.is_le(0n, lifts(s <> r, m <> t, q))), fit)
    case Con{s, r} Con{+v, t} Nil{}:
      C.lost(v, t, M.Yes(Nat.is_le(lifts(s <> r, C.single(v <> t), q), 0n)), fit)
    case Con{+s, +r} Con{C.View{+k, e, n, w, z}, +t} Con{B.Mask{+ks, x, y, zz, u}, +l}:
      (g, (h1, (h2, (h3, (h4, more))))) = fit
      A.add_le_add(bit(touches(s, q) && B.any(B.Unls{}, [k])), bit(touches(s, q) && B.any(B.Unls{}, ks)), lifts(r, C.single(t), q), lifts(r, l, q),
        bit_le(touches(s, q) && B.any(B.Unls{}, [k]), touches(s, q) && B.any(B.Unls{}, ks), +a => C.and_map(touches(s, q), B.any(B.Unls{}, [k]), touches(s, q), B.any(B.Unls{}, ks), a, b => b, b => C.one_any(ks, k, B.Unls{}, g, b))),
        lifts_le(r, t, l, q, more))

def calm_at(s: B.Side, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), h: M.Yes(calm(s, f, ms))) -> M.Yes(calm(s, f, C.single(vs))):
  match s:
    case B.Rim{}:
      h
    case B.Fire{+q}:
      A.le_trans(lifts(f, C.single(vs), q), lifts(f, ms, q), 3n, lifts_le(f, vs, ms, q, fit), h)
    case B.By{+a}:
      C.not_more(tray(f, C.single(vs), a), tray(f, ms, a), u => tray_of(f, ms, vs, fit, a, u), h)

def tapped_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +j: Nat, +x: Game.Rot, +h: M.Yes(tap_at(f, ms, j, x))) -> M.Yes(tap_at(f, C.single(vs), j, x)):
  +vz = C.single(vs)
  +e = B.side(f, j, Game.East{})
  +n = B.side(f, j, Game.North{})
  +w = B.side(f, j, Game.West{})
  +s = B.side(f, j, Game.South{})
  +hot = B.some_fire(e) || (B.some_fire(n) || (B.some_fire(w) || B.some_fire(s)))
  C.and_map(sure(B.Frees{}, B.kinds(ms, j)) && sure_port(B.Outs{}, B.ports(ms, j, x)), hot && (calm(e, f, ms) && (calm(n, f, ms) && (calm(w, f, ms) && calm(s, f, ms)))),
    sure(B.Frees{}, B.kinds(vz, j)) && sure_port(B.Outs{}, B.ports(vz, j, x)), hot && (calm(e, f, vz) && (calm(n, f, vz) && (calm(w, f, vz) && calm(s, f, vz)))), h,
    +u => C.and_map(sure(B.Frees{}, B.kinds(ms, j)), sure_port(B.Outs{}, B.ports(ms, j, x)), sure(B.Frees{}, B.kinds(vz, j)), sure_port(B.Outs{}, B.ports(vz, j, x)), u,
      v => sure_at(vs, ms, j, B.Frees{}, fit, v), v => port_at(vs, ms, j, x, B.Outs{}, fit, v)),
    +u => C.and_map(hot, calm(e, f, ms) && (calm(n, f, ms) && (calm(w, f, ms) && calm(s, f, ms))), hot, calm(e, f, vz) && (calm(n, f, vz) && (calm(w, f, vz) && calm(s, f, vz))), u, v => v,
      +v => C.and_map(calm(e, f, ms), calm(n, f, ms) && (calm(w, f, ms) && calm(s, f, ms)), calm(e, f, vz), calm(n, f, vz) && (calm(w, f, vz) && calm(s, f, vz)), v, z => calm_at(e, f, ms, vs, fit, z),
        +z => C.and_map(calm(n, f, ms), calm(w, f, ms) && calm(s, f, ms), calm(n, f, vz), calm(w, f, vz) && calm(s, f, vz), z, y => calm_at(n, f, ms, vs, fit, y),
          +y => C.and_map(calm(w, f, ms), calm(s, f, ms), calm(w, f, vz), calm(s, f, vz), y, o => calm_at(w, f, ms, vs, fit, o), o => calm_at(s, f, ms, vs, fit, o))))))

# ---- A checked tree ----

def tap_no(+f: +List<B.Sides>, +rs: +List<+List<Nat>>, +vs: +List<C.View>, +ms: +List<B.Mask>, +fit: C.Fits(vs, ms), +j: Nat, +x: Game.Rot, +e: M.Yes(tap_at(f, ms, j, x)), all: Sound(f, rs, vs)) -> Empty:
  (w, (s, (l, u))) = all
  C.not_both(tap_at(f, C.single(vs), j, x), tapped_at(f, ms, vs, fit, j, x, e), u(j, x))

def far_no(+f: +List<B.Sides>, +rs: +List<+List<Nat>>, +vs: +List<C.View>, +ms: +List<B.Mask>, +fit: C.Fits(vs, ms), +q: Nat, +e: M.Yes(Nat.is_lt(q, 4n) && Bool.not(lit(rs, ms, q))), all: Sound(f, rs, vs)) -> Empty:
  (w, (s, (l, u))) = all
  C.not_both(lit(rs, ms, q), lit_at(rs, vs, ms, q, fit, l(q, M.left(Nat.is_lt(q, 4n), Bool.not(lit(rs, ms, q)), e))), M.right(Nat.is_lt(q, 4n), Bool.not(lit(rs, ms, q)), e))

def starve_no(+f: +List<B.Sides>, +rs: +List<+List<Nat>>, +vs: +List<C.View>, +ms: +List<B.Mask>, +fit: C.Fits(vs, ms), +i: B.Item, +q: Nat, +e: M.Yes(Nat.is_lt(q, 4n) && shut_from(i, q, f, ms)), all: Sound(f, rs, vs)) -> Empty:
  (w, (s, (l, u))) = all
  unserved(f, ms, vs, fit, i, q, M.right(Nat.is_lt(q, 4n), shut_from(i, q, f, ms), e), w(i, q, M.left(Nat.is_lt(q, 4n), shut_from(i, q, f, ms), e)))

def twice_no(+f: +List<B.Sides>, +rs: +List<+List<Nat>>, +vs: +List<C.View>, +ms: +List<B.Mask>, +fit: C.Fits(vs, ms), +i: B.Item, +j: Nat, +x: Game.Rot, +k: Nat, +y: Game.Rot, +e: M.Yes((sure_port(B.Of{i}, B.ports(ms, j, x)) && sure_port(B.Of{i}, B.ports(ms, k, y))) && Bool.not(Nat.is_eq(j, k) && B.rot(x, y))), all: Sound(f, rs, vs)) -> Empty:
  (w, (s, (l, u))) = all
  once(vs, ms, fit, i, j, x, k, y, s, e)

law sort_sound:
  for t: Tree
  for +f: +List<B.Sides>
  for +rs: +List<+List<Nat>>
  for +ms: +List<B.Mask>
  for +bs: +List<+List<B.Mask>>
  for +vs: +List<C.View>
  for +fit: C.Fits(vs, ms)
  for +e: M.Yes(check(t, f, rs, ms, bs))
  for all: Sound(f, rs, vs)
  C.Boxed(vs, bs)

def sort_sound(t, f, rs, ms, bs, vs, fit, e, all):
  match t:
    case Starve{+i, +q}:
      Empty.absurd(C.Boxed(vs, bs), starve_no(f, rs, vs, ms, fit, i, q, e, all))
    case Twice{+i, +j, +x, +k, +y}:
      Empty.absurd(C.Boxed(vs, bs), twice_no(f, rs, vs, ms, fit, i, j, x, k, y, e, all))
    case Far{+q}:
      Empty.absurd(C.Boxed(vs, bs), far_no(f, rs, vs, ms, fit, q, e, all))
    case Tap{+j, +x}:
      Empty.absurd(C.Boxed(vs, bs), tap_no(f, rs, vs, ms, fit, j, x, e, all))
    case Rest{+n}:
      (n, C.within_fits(vs, ms, B.box(bs, n), e, fit))
    case Cut{+j, +q, +a, +b}:
      C.split_with(C.Fits(vs, B.cut(ms, j, q, True{})), C.Fits(vs, B.cut(ms, j, q, False{})), C.Boxed(vs, bs), Sound(f, rs, vs), C.two_ways(z => C.Fits(vs, B.cut(ms, j, q, z)), C.tile(vs, j, q), C.cut_fits(vs, ms, j, q, fit)), all,
        g => r => sort_sound(a, f, rs, B.cut(ms, j, q, True{}), bs, vs, g, M.left(check(a, f, rs, B.cut(ms, j, q, True{}), bs), check(b, f, rs, B.cut(ms, j, q, False{}), bs), e), r),
        g => r => sort_sound(b, f, rs, B.cut(ms, j, q, False{}), bs, vs, g, M.right(check(a, f, rs, B.cut(ms, j, q, True{}), bs), check(b, f, rs, B.cut(ms, j, q, False{}), bs), e), r))
    case Gap{+j, +x, +q, +a, +b}:
      C.split_with(C.Fits(vs, B.gap(ms, j, x, q, True{})), C.Fits(vs, B.gap(ms, j, x, q, False{})), C.Boxed(vs, bs), Sound(f, rs, vs), C.two_ways(z => C.Fits(vs, B.gap(ms, j, x, q, z)), C.rim(vs, j, x, q), C.gap_fits(vs, ms, j, x, q, fit)), all,
        g => r => sort_sound(a, f, rs, B.gap(ms, j, x, q, True{}), bs, vs, g, M.left(check(a, f, rs, B.gap(ms, j, x, q, True{}), bs), check(b, f, rs, B.gap(ms, j, x, q, False{}), bs), e), r),
        g => r => sort_sound(b, f, rs, B.gap(ms, j, x, q, False{}), bs, vs, g, M.right(check(a, f, rs, B.gap(ms, j, x, q, True{}), bs), check(b, f, rs, B.gap(ms, j, x, q, False{}), bs), e), r))

# ---- A large tree in parts (for the printed files) ----

def cut_ok(+j: Nat, +q: B.Q, +a: Tree, +b: Tree, +f: +List<B.Sides>, +rs: +List<+List<Nat>>, +ms: +List<B.Mask>, +bs: +List<+List<B.Mask>>, +x: +List<B.Mask>, +y: +List<B.Mask>, ex: {x == B.cut(ms, j, q, True{}) : +List<B.Mask>}, ey: {y == B.cut(ms, j, q, False{}) : +List<B.Mask>},
    ha: M.Yes(check(a, f, rs, x, bs)), hb: M.Yes(check(b, f, rs, y, bs))) -> M.Yes(check(Cut{j, q, a, b}, f, rs, ms, bs)):
  M.joined(check(a, f, rs, B.cut(ms, j, q, True{}), bs), check(b, f, rs, B.cut(ms, j, q, False{}), bs), (%ex : M.Yes(check(a, f, rs, _, bs))
    ha), (%ey : M.Yes(check(b, f, rs, _, bs))
    hb))

def gap_ok(+j: Nat, +r: Game.Rot, +q: B.R, +a: Tree, +b: Tree, +f: +List<B.Sides>, +rs: +List<+List<Nat>>, +ms: +List<B.Mask>, +bs: +List<+List<B.Mask>>, +x: +List<B.Mask>, +y: +List<B.Mask>, ex: {x == B.gap(ms, j, r, q, True{}) : +List<B.Mask>}, ey: {y == B.gap(ms, j, r, q, False{}) : +List<B.Mask>},
    ha: M.Yes(check(a, f, rs, x, bs)), hb: M.Yes(check(b, f, rs, y, bs))) -> M.Yes(check(Gap{j, r, q, a, b}, f, rs, ms, bs)):
  M.joined(check(a, f, rs, B.gap(ms, j, r, q, True{}), bs), check(b, f, rs, B.gap(ms, j, r, q, False{}), bs), (%ex : M.Yes(check(a, f, rs, _, bs))
    ha), (%ey : M.Yes(check(b, f, rs, _, bs))
    hb))
