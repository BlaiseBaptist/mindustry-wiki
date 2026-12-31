import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCarry.bend as R
import ./LastCheck.bend as C
import ./Machine.bend as M

# Case trees on the board of LastBoard that end in a list of boxes and never in a trail: a view that serves all four
# smelters, and is `good`, lies in a box of the list (views_sound). LastCheck.check_sound ends in a trail or a box.
# They use one thing more than LastCheck.Works: into a smelter, a bridge end hands nothing to the side its link comes from (Clean).
# explore/rest/sort prints the trees.

type Tree is Data:
  Starve{i: B.Item, q: Nat}
  Tap{j: Nat}
  Lone{j: Nat}
  Dark{q: Nat}
  Rest{n: Nat}
  Cut{j: Nat, q: B.Q, a: Tree, b: Tree}
  Gap{j: Nat, x: Game.Rot, q: B.R, a: Tree, b: Tree}
  Sole{j: Nat, x: Game.Rot, i: B.Item, a: Tree, b: Tree}

# ---- An end and the link to it ----

# Some tile links to j in direction b for sure.
def one_from(ms: +List<B.Mask>, +j: Nat, +b: Game.Rot) -> Bool:
  match ms:
    case Nil{}:
      False{}
    case Con{B.Mask{ks, e, n, w, s}, r}:
      B.all(B.From{j, b}, ks) || one_from(r, j, b)

# j is an end, and its link comes from side x. On the strip a link to the bridge outside an inlet looks like one to the
# inlet's tile; where the side opposite x is no edge it can't be one of those.
def bar(+f: +List<B.Sides>, +ms: +List<B.Mask>, +j: Nat, +x: Game.Rot) -> Bool:
  B.all(B.Ends{}, B.kinds(ms, j)) && (Bool.not(B.is_rim(B.side(f, j, B.back(x)))) && one_from(ms, j, B.back(x)))

def unless(b: Bool, s: B.Side) -> B.Side:
  match b:
    case True{}:
      B.Rim{}
    case False{}:
      s

# The strip without the sides that `bar` shuts.
def hide(g: +List<B.Sides>, +f: +List<B.Sides>, +ms: +List<B.Mask>, +a: Nat) -> +List<B.Sides>:
  match g:
    case Nil{}:
      Nil{}
    case Con{B.Sides{e, n, w, s}, r}:
      B.Sides{unless(bar(f, ms, a, Game.East{}), e), unless(bar(f, ms, a, Game.North{}), n), unless(bar(f, ms, a, Game.West{}), w), unless(bar(f, ms, a, Game.South{}), s)} <> hide(r, f, ms, 1n+a)

# From where item i can come to a stop; g: the strip without the barred sides, which counts for a step into a smelter.
def steps(+i: B.Item, +f: +List<B.Sides>, +g: +List<B.Sides>, +ms: +List<B.Mask>, t: B.Stop) -> +List<B.Stop>:
  match t:
    case B.Oven{+q}:
      B.feeders(g, ms, 0n, i, q)
    case B.At{+j, +d, +n}:
      B.nexts(i, f, ms, B.At{j, d, n})

# As LastBoard.shut.
def stuck(fuel: Nat, w: B.Front, +i: B.Item, +f: +List<B.Sides>, +g: +List<B.Sides>, +ms: +List<B.Mask>) -> Bool:
  match fuel w:
    case 0n w:
      False{}
    case 1n+n B.Front{Nil{}, seen}:
      True{}
    case 1n+n B.Front{Con{+t, r}, seen}:
      Bool.not(B.ends(i, f, ms, t)) && stuck(n, B.push(steps(i, f, g, ms, t), B.Front{r, seen}), i, f, g, ms)

def front(+q: Nat) -> B.Front:
  B.Front{[B.Oven{q}], [B.Oven{q}]}

# The strip with the sides of the smelters that can hand over an item.
def bared(+f: +List<B.Sides>, +ms: +List<B.Mask>) -> +List<B.Sides>:
  hide(f, f, ms, 0n)

def starved(i: B.Item, +q: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>) -> Bool:
  match i:
    case B.Sil{}:
      B.shut_from(B.Sil{}, q, f, ms)
    case B.Coal{}:
      stuck(80n, front(q), B.Coal{}, f, bared(f, ms), ms)
    case B.Sand{}:
      stuck(80n, front(q), B.Sand{}, f, bared(f, ms), ms)

def check(t: Tree, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +bs: +List<+List<B.Mask>>) -> Bool:
  match t:
    case Starve{+i, +q}:
      Nat.is_lt(q, 4n) && starved(i, q, f, ms)
    case Tap{+j}:
      Nat.is_lt(j, 6n) && B.tapped(f, ms, j)
    case Lone{j}:
      B.lone(f, ms, j)
    case Dark{+q}:
      Nat.is_lt(q, 4n) && B.dark(B.lamps(ls, q), ms)
    case Rest{n}:
      B.within(ms, B.box(bs, n))
    case Cut{+j, +q, a, b}:
      check(a, f, ls, B.cut(ms, j, q, True{}), bs) && check(b, f, ls, B.cut(ms, j, q, False{}), bs)
    case Gap{+j, +x, +q, a, b}:
      check(a, f, ls, B.gap(ms, j, x, q, True{}), bs) && check(b, f, ls, B.gap(ms, j, x, q, False{}), bs)
    case Sole{+j, +x, +i, a, b}:
      B.raw(i) && (check(a, f, ls, B.sole(ms, j, x, i), bs) && check(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs))

# ---- What a view has to have ----

# A step from tile j into smelter q, or from anywhere to a tile: into a smelter it goes through a side that isn't barred.
def Open(+i: B.Item, +f: +List<B.Sides>, +vs: +List<C.View>, a: B.Stop, b: B.Stop) -> Type:
  match a b:
    case B.Oven{+q} B.At{+j, +d, +n}:
      &x:Game.Rot -> ({B.side(f, j, x) == B.Fire{q} : B.Side} & (M.Yes(C.tile(vs, j, B.Give{i, d, n, x})) & M.Yes(Bool.not(bar(f, C.single(vs), j, x)))))
    case B.Oven{q} B.Oven{r}:
      Unit
    case B.At{j, d, n} b:
      Unit

def Clean(i: B.Item, +f: +List<B.Sides>, +vs: +List<C.View>, +a: B.Stop, +b: B.Stop) -> Type:
  match i:
    case B.Coal{}:
      Open(B.Coal{}, f, vs, a, b)
    case B.Sand{}:
      Open(B.Sand{}, f, vs, a, b)
    case B.Sil{}:
      Unit

def clean_raw(i: B.Item, +f: +List<B.Sides>, +vs: +List<C.View>, +a: B.Stop, +b: B.Stop, +rw: M.Yes(B.raw(i)), l: Clean(i, f, vs, a, b)) -> Open(i, f, vs, a, b):
  match i:
    case B.Coal{}:
      l
    case B.Sand{}:
      l
    case B.Sil{}:
      Empty.absurd(Open(B.Sil{}, f, vs, a, b), M.clash(rw))

# As LastCheck.Walk, and each step is clean.
def Way(xs: +List<B.Stop>, +a: B.Stop, +i: B.Item, +f: +List<B.Sides>, +vs: +List<C.View>) -> Type:
  match xs:
    case Nil{}:
      C.Ends(i, f, vs, a)
    case Con{+b, r}:
      (C.Next(i, f, vs, a, b) & Clean(i, f, vs, a, b)) & Way(r, b, i, f, vs)

# Smelter q gets item i.
def Fed(+i: B.Item, +f: +List<B.Sides>, +vs: +List<C.View>, +q: Nat) -> Type:
  &xs:+List<B.Stop> -> Way(xs, B.Oven{q}, i, f, vs)

def Feeds(+f: +List<B.Sides>, +vs: +List<C.View>) -> Type:
  @+i:B.Item -> @+q:Nat -> M.Yes(B.raw(i)) -> M.Yes(Nat.is_lt(q, 4n)) -> Fed(i, f, vs, q)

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

def bar_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +j: Nat, +x: Game.Rot, +h: M.Yes(bar(f, ms, j, x))) -> M.Yes(bar(f, C.single(vs), j, x)):
  C.and_map(B.all(B.Ends{}, B.kinds(ms, j)), Bool.not(B.is_rim(B.side(f, j, B.back(x)))) && one_from(ms, j, B.back(x)), B.all(B.Ends{}, B.kinds(C.single(vs), j)), Bool.not(B.is_rim(B.side(f, j, B.back(x)))) && one_from(C.single(vs), j, B.back(x)), h, e => C.all_at(vs, ms, j, B.Ends{}, fit, e),
    +e => C.and_map(Bool.not(B.is_rim(B.side(f, j, B.back(x)))), one_from(ms, j, B.back(x)), Bool.not(B.is_rim(B.side(f, j, B.back(x)))), one_from(C.single(vs), j, B.back(x)), e, g => g, g => one_from_at(vs, ms, j, B.back(x), fit, g)))

def bar_no(b: Bool, -f: +List<B.Sides>, -vs: +List<C.View>, -j: Nat, -x: Game.Rot, h: M.Yes(b) -> M.Yes(bar(f, C.single(vs), j, x)), n: M.Yes(Bool.not(bar(f, C.single(vs), j, x)))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, C.not_both(bar(f, C.single(vs), j, x), h({==}), n))
    case False{}:
      {==}

def hide_at(g: +List<B.Sides>, +f: +List<B.Sides>, +ms: +List<B.Mask>, +a: Nat, k: Nat, x: Game.Rot, +c: Nat, +e: {c == Nat.add(k, a) : Nat}, +no: {bar(f, ms, c, x) == False{} : Bool}) -> {B.side(g, k, x) == B.side(hide(g, f, ms, a), k, x) : B.Side}:
  match g k x:
    case Nil{} k x:
      {==}
    case Con{B.Sides{+e1, +n1, +w1, +s1}, r} 0n Game.East{}:
      +h = {(%e : {bar(f, ms, _, Game.East{}) == False{} : Bool}
        no) : {bar(f, ms, a, Game.East{}) == False{} : Bool}}
      %Equal.sym(Bool, bar(f, ms, a, Game.East{}), False{}, h) : {e1 == unless(_, e1) : B.Side}
      {==}
    case Con{B.Sides{+e1, +n1, +w1, +s1}, r} 0n Game.North{}:
      +h = {(%e : {bar(f, ms, _, Game.North{}) == False{} : Bool}
        no) : {bar(f, ms, a, Game.North{}) == False{} : Bool}}
      %Equal.sym(Bool, bar(f, ms, a, Game.North{}), False{}, h) : {n1 == unless(_, n1) : B.Side}
      {==}
    case Con{B.Sides{+e1, +n1, +w1, +s1}, r} 0n Game.West{}:
      +h = {(%e : {bar(f, ms, _, Game.West{}) == False{} : Bool}
        no) : {bar(f, ms, a, Game.West{}) == False{} : Bool}}
      %Equal.sym(Bool, bar(f, ms, a, Game.West{}), False{}, h) : {w1 == unless(_, w1) : B.Side}
      {==}
    case Con{B.Sides{+e1, +n1, +w1, +s1}, r} 0n Game.South{}:
      +h = {(%e : {bar(f, ms, _, Game.South{}) == False{} : Bool}
        no) : {bar(f, ms, a, Game.South{}) == False{} : Bool}}
      %Equal.sym(Bool, bar(f, ms, a, Game.South{}), False{}, h) : {s1 == unless(_, s1) : B.Side}
      {==}
    case Con{B.Sides{e1, n1, w1, s1}, r} 1n++m x:
      hide_at(r, f, ms, 1n+a, m, x, c, Equal.trans(Nat, c, 1n+Nat.add(m, a), Nat.add(m, 1n+a), e, Equal.sym(Nat, Nat.add(m, 1n+a), 1n+Nat.add(m, a), A.add_succ(m, a))), no)

def no_ovens(i: B.Item, +f: +List<B.Sides>, +vs: +List<C.View>, +q: Nat, +r: Nat, +rw: M.Yes(B.raw(i)), h: C.Next(i, f, vs, B.Oven{q}, B.Oven{r})) -> Empty:
  match i:
    case B.Coal{}:
      h
    case B.Sand{}:
      h
    case B.Sil{}:
      M.clash(rw)

# A clean step is among the steps.
def step_at(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), a: B.Stop, b: B.Stop, h: C.Next(i, f, vs, a, b), l: Open(i, f, vs, a, b), +rw: M.Yes(B.raw(i))) -> M.Yes(B.mem(steps(i, f, bared(f, ms), ms, a), b)):
  match a b:
    case B.At{+k, +e, +m} +b:
      C.next_at(i, f, ms, vs, fit, B.At{k, e, m}, b, h)
    case B.Oven{+q} B.Oven{+r}:
      Empty.absurd(M.Yes(B.mem(steps(i, f, bared(f, ms), ms, B.Oven{q}), B.Oven{r})), no_ovens(i, f, vs, q, r, rw, h))
    case B.Oven{+q} B.At{+j, +d, +n}:
      (+x, l1) = l
      (+s, l2) = l1
      (+g, no) = l2
      +nb = {bar_no(bar(f, ms, j, x), f, vs, j, x, h => bar_at(f, ms, vs, fit, j, x, h), no) : {bar(f, ms, j, x) == False{} : Bool}}
      +ez = {Equal.sym(Nat, Nat.add(j, 0n), j, A.add_zero(j)) : {j == Nat.add(j, 0n) : Nat}}
      C.feeders_at(bared(f, ms), ms, 0n, i, q, j, x, j, B.At{j, d, n}, ez, Equal.trans(B.Side, B.side(bared(f, ms), j, x), B.side(f, j, x), B.Fire{q}, Equal.sym(B.Side, B.side(f, j, x), B.side(bared(f, ms), j, x), hide_at(f, f, ms, 0n, j, x, j, ez, nb)), s),
        +y => +r => yy => C.feeder_at(y, B.kinds(ms, j), j, i, x, r, d, n, C.tile_low(vs, j, i, d, n, x, g), yy, C.any_at(vs, ms, j, B.Give{i, d, n, x}, fit, g)))

# ---- The search is complete (LastCheck, with `steps` for `nexts`) ----

def final(fuel: Nat, w: B.Front, +i: B.Item, +f: +List<B.Sides>, +g: +List<B.Sides>, +ms: +List<B.Mask>) -> +List<B.Stop>:
  match fuel w:
    case 0n B.Front{todo, seen}:
      seen
    case 1n+n B.Front{Nil{}, seen}:
      seen
    case 1n+n B.Front{Con{+t, r}, seen}:
      final(n, B.push(steps(i, f, g, ms, t), B.Front{r, seen}), i, f, g, ms)

def Done(+i: B.Item, +f: +List<B.Sides>, +g: +List<B.Sides>, +ms: +List<B.Mask>, +seen: +List<B.Stop>, +s: B.Stop) -> Type:
  M.Yes(Bool.not(B.ends(i, f, ms, s))) & (@+t:B.Stop -> M.Yes(B.mem(steps(i, f, g, ms, s), t)) -> M.Yes(B.mem(seen, t)))

def Kept(+i: B.Item, +f: +List<B.Sides>, +g: +List<B.Sides>, +ms: +List<B.Mask>, +w: B.Front) -> Type:
  @+s:B.Stop -> M.Yes(B.mem(B.seen_of(w), s)) -> M.Yes(B.mem(C.todo_of(w), s)) | Done(i, f, g, ms, B.seen_of(w), s)

def done_more(+i: B.Item, +f: +List<B.Sides>, +g: +List<B.Sides>, +ms: +List<B.Mask>, +xs: +List<B.Stop>, +w: B.Front, +s: B.Stop, h: Done(i, f, g, ms, B.seen_of(w), s)) -> Done(i, f, g, ms, B.seen_of(B.push(xs, w)), s):
  (a, b) = h
  (a, +t => m => C.push_seen(xs, w, t, b(t, m)))

def kept_next(+i: B.Item, +f: +List<B.Sides>, +g: +List<B.Sides>, +ms: +List<B.Mask>, +t: B.Stop, +r: +List<B.Stop>, +seen: +List<B.Stop>, +no: M.Yes(Bool.not(B.ends(i, f, ms, t))), k: Kept(i, f, g, ms, B.Front{t <> r, seen})) -> Kept(i, f, g, ms, B.push(steps(i, f, g, ms, t), B.Front{r, seen})):
  +xs = steps(i, f, g, ms, t)
  +w = {B.Front{r, seen} : B.Front}
  +s => h => C.split_or(M.Yes(B.mem(C.todo_of(B.push(xs, w)), s)), M.Yes(B.mem(seen, s)), M.Yes(B.mem(C.todo_of(B.push(xs, w)), s)) | Done(i, f, g, ms, B.seen_of(B.push(xs, w)), s), C.push_split(xs, w, s, h),
    a => Inl{a},
    a => C.split_or(M.Yes(B.same(t, s) || B.mem(r, s)), Done(i, f, g, ms, seen, s), M.Yes(B.mem(C.todo_of(B.push(xs, w)), s)) | Done(i, f, g, ms, B.seen_of(B.push(xs, w)), s), k(s, a),
      b => C.or_do(B.same(t, s), B.mem(r, s), M.Yes(B.mem(C.todo_of(B.push(xs, w)), s)) | Done(i, f, g, ms, B.seen_of(B.push(xs, w)), s), b,
        e => Inr{(%C.stop_true(t, s, e) : Done(i, f, g, ms, B.seen_of(B.push(xs, w)), _)
          (no, +u => m => C.push_new(xs, w, u, m)))},
        e => Inl{C.push_todo(xs, w, s, e)}),
      b => Inr{done_more(i, f, g, ms, xs, w, s, b)}))

def closed(fuel: Nat, w: B.Front, +i: B.Item, +f: +List<B.Sides>, +g: +List<B.Sides>, +ms: +List<B.Mask>, +e: M.Yes(stuck(fuel, w, i, f, g, ms)), k: Kept(i, f, g, ms, w), +s: B.Stop, h: M.Yes(B.mem(final(fuel, w, i, f, g, ms), s))) -> Done(i, f, g, ms, final(fuel, w, i, f, g, ms), s):
  match fuel w:
    case 0n B.Front{todo, seen}:
      Empty.absurd(Done(i, f, g, ms, seen, s), M.clash(e))
    case 1n+n B.Front{Nil{}, +seen}:
      C.split_or(M.Yes(False{}), Done(i, f, g, ms, seen, s), Done(i, f, g, ms, seen, s), k(s, h), a => Empty.absurd(Done(i, f, g, ms, seen, s), M.clash(a)), a => a)
    case 1n++n B.Front{Con{+t, +r}, +seen}:
      +w1 = B.push(steps(i, f, g, ms, t), B.Front{r, seen})
      closed(n, w1, i, f, g, ms, M.right(Bool.not(B.ends(i, f, ms, t)), stuck(n, w1, i, f, g, ms), e), kept_next(i, f, g, ms, t, r, seen, M.left(Bool.not(B.ends(i, f, ms, t)), stuck(n, w1, i, f, g, ms), e), k), s, h)

def final_keeps(fuel: Nat, w: B.Front, +i: B.Item, +f: +List<B.Sides>, +g: +List<B.Sides>, +ms: +List<B.Mask>, +s: B.Stop, h: M.Yes(B.mem(B.seen_of(w), s))) -> M.Yes(B.mem(final(fuel, w, i, f, g, ms), s)):
  match fuel w:
    case 0n B.Front{todo, seen}:
      h
    case 1n+n B.Front{Nil{}, seen}:
      h
    case 1n+n B.Front{Con{+t, +r}, +seen}:
      final_keeps(n, B.push(steps(i, f, g, ms, t), B.Front{r, seen}), i, f, g, ms, s, C.push_seen(steps(i, f, g, ms, t), B.Front{r, seen}, s, h))

def done_next(+i: B.Item, +f: +List<B.Sides>, +g: +List<B.Sides>, +ms: +List<B.Mask>, +seen: +List<B.Stop>, +s: B.Stop, +t: B.Stop, d: Done(i, f, g, ms, seen, s), h: M.Yes(B.mem(steps(i, f, g, ms, s), t))) -> M.Yes(B.mem(seen, t)):
  (a, b) = d
  b(t, h)

def done_no(+i: B.Item, +f: +List<B.Sides>, +g: +List<B.Sides>, +ms: +List<B.Mask>, +seen: +List<B.Stop>, +s: B.Stop, d: Done(i, f, g, ms, seen, s)) -> M.Yes(Bool.not(B.ends(i, f, ms, s))):
  (a, b) = d
  a

def no_way(xs: +List<B.Stop>, +a: B.Stop, +i: B.Item, +q: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +rw: M.Yes(B.raw(i)), +e: M.Yes(stuck(80n, front(q), i, f, bared(f, ms), ms)), +h: M.Yes(B.mem(final(80n, front(q), i, f, bared(f, ms), ms), a)), y: Way(xs, a, i, f, vs)) -> Empty:
  match xs:
    case Nil{}:
      C.not_both(B.ends(i, f, ms, a), C.ends_at(i, f, ms, vs, fit, a, y), done_no(i, f, bared(f, ms), ms, final(80n, front(q), i, f, bared(f, ms), ms), a, closed(80n, front(q), i, f, bared(f, ms), ms, e, +s => m => Inl{m}, a, h)))
    case Con{+b, +r}:
      (st, rest) = y
      (x, l) = st
      no_way(r, b, i, q, f, ms, vs, fit, rw, e, done_next(i, f, bared(f, ms), ms, final(80n, front(q), i, f, bared(f, ms), ms), a, b, closed(80n, front(q), i, f, bared(f, ms), ms, e, +s => m => Inl{m}, a, h), step_at(i, f, ms, vs, fit, a, b, x, clean_raw(i, f, vs, a, b, rw, l), rw)), rest)

def unfed(+i: B.Item, +q: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +rw: M.Yes(B.raw(i)), +e: M.Yes(stuck(80n, front(q), i, f, bared(f, ms), ms)), h: Fed(i, f, vs, q)) -> Empty:
  (+xs, w) = h
  no_way(xs, B.Oven{q}, i, q, f, ms, vs, fit, rw, e, final_keeps(80n, front(q), i, f, bared(f, ms), ms, B.Oven{q}, C.or_l(B.same(B.Oven{q}, B.Oven{q}), False{}, C.stop_same(B.Oven{q}))), w)

def starve_no(i: B.Item, +q: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +lt: M.Yes(Nat.is_lt(q, 4n)), +e: M.Yes(starved(i, q, f, ms)), works: C.Works(f, vs), feeds: Feeds(f, vs)) -> Empty:
  match i:
    case B.Sil{}:
      C.unserved(f, ms, vs, fit, B.Sil{}, q, e, works(B.Sil{}, q, lt))
    case B.Coal{}:
      unfed(B.Coal{}, q, f, ms, vs, fit, {==}, e, feeds(B.Coal{}, q, {==}, lt))
    case B.Sand{}:
      unfed(B.Sand{}, q, f, ms, vs, fit, {==}, e, feeds(B.Sand{}, q, {==}, lt))

def Both(+f: +List<B.Sides>, +vs: +List<C.View>) -> Type:
  C.Works(f, vs) & Feeds(f, vs)

def starve_both(+i: B.Item, +q: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<C.View>, +fit: C.Fits(vs, ms), +e: M.Yes(Nat.is_lt(q, 4n) && starved(i, q, f, ms)), y: Both(f, vs)) -> Empty:
  (a, b) = y
  starve_no(i, q, f, ms, vs, fit, M.left(Nat.is_lt(q, 4n), starved(i, q, f, ms), e), M.right(Nat.is_lt(q, 4n), starved(i, q, f, ms), e), a, b)

# A box of the list, and what the view has to have again, for the next tree.
def Found(+f: +List<B.Sides>, +vs: +List<C.View>, +bs: +List<+List<B.Mask>>) -> Type:
  C.Boxed(vs, bs) & Both(f, vs)

law views_sound:
  for t: Tree
  for +f: +List<B.Sides>
  for +ls: +List<+List<Nat>>
  for +ms: +List<B.Mask>
  for +bs: +List<+List<B.Mask>>
  for +vs: +List<C.View>
  for +fit: C.Fits(vs, ms)
  for +e: M.Yes(check(t, f, ls, ms, bs))
  for +good: M.Yes(C.good(f, ls, vs))
  for y: Both(f, vs)
  Found(f, vs, bs)

def views_sound(t, f, ls, ms, bs, vs, fit, e, good, y):
  match t:
    case Starve{+i, +q}:
      Empty.absurd(Found(f, vs, bs), starve_both(i, q, f, ms, vs, fit, e, y))
    case Tap{+j}:
      Empty.absurd(Found(f, vs, bs), C.no_tap(f, ls, ms, vs, fit, j, e, good))
    case Lone{+j}:
      Empty.absurd(Found(f, vs, bs), C.no_lone(f, ls, ms, vs, fit, j, e, good))
    case Dark{+q}:
      Empty.absurd(Found(f, vs, bs), C.no_dark(f, ls, ms, vs, fit, q, e, good))
    case Rest{+n}:
      ((n, C.within_fits(vs, ms, B.box(bs, n), e, fit)), y)
    case Cut{+j, +q, +a, +b}:
      C.split_with(C.Fits(vs, B.cut(ms, j, q, True{})), C.Fits(vs, B.cut(ms, j, q, False{})), Found(f, vs, bs), Both(f, vs), C.two_ways(z => C.Fits(vs, B.cut(ms, j, q, z)), C.tile(vs, j, q), C.cut_fits(vs, ms, j, q, fit)), y,
        +g => r => views_sound(a, f, ls, B.cut(ms, j, q, True{}), bs, vs, g, M.left(check(a, f, ls, B.cut(ms, j, q, True{}), bs), check(b, f, ls, B.cut(ms, j, q, False{}), bs), e), good, r),
        +g => r => views_sound(b, f, ls, B.cut(ms, j, q, False{}), bs, vs, g, M.right(check(a, f, ls, B.cut(ms, j, q, True{}), bs), check(b, f, ls, B.cut(ms, j, q, False{}), bs), e), good, r))
    case Gap{+j, +x, +q, +a, +b}:
      C.split_with(C.Fits(vs, B.gap(ms, j, x, q, True{})), C.Fits(vs, B.gap(ms, j, x, q, False{})), Found(f, vs, bs), Both(f, vs), C.two_ways(z => C.Fits(vs, B.gap(ms, j, x, q, z)), C.rim(vs, j, x, q), C.gap_fits(vs, ms, j, x, q, fit)), y,
        +g => r => views_sound(a, f, ls, B.gap(ms, j, x, q, True{}), bs, vs, g, M.left(check(a, f, ls, B.gap(ms, j, x, q, True{}), bs), check(b, f, ls, B.gap(ms, j, x, q, False{}), bs), e), good, r),
        +g => r => views_sound(b, f, ls, B.gap(ms, j, x, q, False{}), bs, vs, g, M.right(check(a, f, ls, B.gap(ms, j, x, q, True{}), bs), check(b, f, ls, B.gap(ms, j, x, q, False{}), bs), e), good, r))
    case Sole{+j, +x, +i, +a, +b}:
      C.split_with(C.Fits(vs, B.sole(ms, j, x, i)), C.Fits(vs, B.gap(ms, j, x, B.Of{i}, False{})), Found(f, vs, bs), Both(f, vs), C.sole_or(C.rim(vs, j, x, B.Of{i}), vs, ms, j, x, i, fit, {==}, C.good_one(i, f, ls, vs, M.left(B.raw(i), check(a, f, ls, B.sole(ms, j, x, i), bs) && check(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs), e), good), C.gap_fits(vs, ms, j, x, B.Of{i}, fit)), y,
        +g => r => views_sound(a, f, ls, B.sole(ms, j, x, i), bs, vs, g, M.left(check(a, f, ls, B.sole(ms, j, x, i), bs), check(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs), M.right(B.raw(i), check(a, f, ls, B.sole(ms, j, x, i), bs) && check(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs), e)), good, r),
        +g => r => views_sound(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs, vs, g, M.right(check(a, f, ls, B.sole(ms, j, x, i), bs), check(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs), M.right(B.raw(i), check(a, f, ls, B.sole(ms, j, x, i), bs) && check(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs), e)), good, r))

def then(-g: Type, +f: +List<B.Sides>, +vs: +List<C.View>, +bs: +List<+List<B.Mask>>, h: Found(f, vs, bs), k: @n:Nat -> C.Fits(vs, B.box(bs, n)) -> Both(f, vs) -> g) -> g:
  (a, y) = h
  (n, x) = a
  k(n, x, y)

# A view is never empty, so no number past the end of a list of boxes stands for a box.
def past(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, vs: +List<C.View>, good: M.Yes(C.good(f, ls, vs)), h: C.Fits(vs, Nil{})) -> Empty:
  match vs:
    case Nil{}:
      M.clash(good)
    case Con{C.View{k, e, n, w, s}, r}:
      h
