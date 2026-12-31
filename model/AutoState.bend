import Base
import ./Arith.bend as A
import ./AutoList.bend as Ls
import ./AutoPlan.bend as Pl
import ./AutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./Timing.bend as T

# What holds of a print between two updates of a tick, and how it goes on when
# one block changes.

# ---- Every listed block has updates ----

def known(ks: +List<Sp.Spot>, k: Nat) -> Bool:
  match ks k:
    case Nil{} k:
      False{}
    case Con{x, r} 0n:
      Sp.live(x)
    case Con{x, r} 1n+j:
      known(r, j)

def All(xs: +List<Nat>, +ks: +List<Sp.Spot>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{x, r}:
      M.Both(M.Yes(known(ks, x)), All(r, ks))

def all_head(+x: Nat, +r: +List<Nat>, +ks: +List<Sp.Spot>, h: All(x <> r, ks)) -> M.Yes(known(ks, x)):
  (a, b) = h
  a

def all_tail(+x: Nat, +r: +List<Nat>, +ks: +List<Sp.Spot>, h: All(x <> r, ks)) -> All(r, ks):
  (a, b) = h
  b

def all_reverse(xs: +List<Nat>, +ys: +List<Nat>, +ks: +List<Sp.Spot>, +a: All(xs, ks), +b: All(ys, ks)) -> All(List.reverse.go(&2, Nat, xs, ys), ks):
  match xs:
    case Nil{}:
      b
    case Con{+x, +r}:
      all_reverse(r, x <> ys, ks, all_tail(x, r, ks, a), (all_head(x, r, ks, a), b))

def all_wake(xs: +List<Nat>, +i: Nat, +ks: +List<Sp.Spot>, +a: All(xs, ks), +g: M.Yes(known(ks, i))) -> All(List.append(&2, Nat, xs, [i]), ks):
  match xs:
    case Nil{}:
      (g, Unit{})
    case Con{+x, +r}:
      (all_head(x, r, ks, a), all_wake(r, i, ks, all_tail(x, r, ks, a), g))

def all_swap_go(t: +List<Nat>, +h: Nat, +acc: +List<Nat>, +ks: +List<Sp.Spot>, +a: All(t, ks), +g: M.Yes(known(ks, h)), +b: All(acc, ks)) -> All(M.swap.go(t, h, acc), ks):
  match t:
    case Nil{}:
      (g, all_reverse(acc, Nil{}, ks, b, Unit{}))
    case Con{+x, +r}:
      all_swap_go(r, x, h <> acc, ks, all_tail(x, r, ks, a), all_head(x, r, ks, a), (g, b))

def all_swap(xs: +List<Nat>, +ks: +List<Sp.Spot>, +a: All(xs, ks)) -> All(M.swap(xs), ks):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+h, +t}:
      all_swap_go(t, h, Nil{}, ks, all_tail(h, t, ks, a), all_head(h, t, ks, a), Unit{})

# ---- How much is left to do ----

def nap(c: B.Cell) -> Nat:
  M.ones(B.cell_asleep(c))

def naps(cells: +List<B.Cell>) -> Nat:
  Su.tot(~B.Cell, ~(c => nap(c)), cells)

# n bounds the updates left: one that naps may be woken once more, and an update wakes at most two.
def Size(+n: Nat, +top: Nat, +cells: +List<B.Cell>, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, naps(cells))), n), T.Le(Nat.add(Nat.add(M.len(todo), M.len(done)), naps(cells)), top))

# ---- The blocks ----

type Hall is Data:
  Hall{p: Pl.Plan, parts: +List<B.Part>, olds: +List<B.Cell>, r: Sp.Rule}

def h_p(e: Hall) -> Pl.Plan:
  match e:
    case Hall{p, parts, olds, r}:
      p

def h_parts(e: Hall) -> +List<B.Part>:
  match e:
    case Hall{p, parts, olds, r}:
      parts

def h_olds(e: Hall) -> +List<B.Cell>:
  match e:
    case Hall{p, parts, olds, r}:
      olds

def h_r(e: Hall) -> Sp.Rule:
  match e:
    case Hall{p, parts, olds, r}:
      r

def Kinds(+e: Hall, +xs: +List<Sp.Spot>) -> Data:
  {Pl.kinds_of(xs) == Pl.p_kinds(h_p(e)) : +List<Sp.Spot>}

def Blocks(+e: Hall, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both(Sp.Good(h_parts(e), xs, cells, h_olds(e), h_r(e), todo, done, 0n), M.Both(Kinds(e, xs), M.Both(Mo.Valves(h_parts(e), cells),
    M.Both(All(todo, Pl.p_kinds(h_p(e))), All(done, Pl.p_kinds(h_p(e)))))))

def b_good(+e: Hall, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +todo: +List<Nat>, +done: +List<Nat>, h: Blocks(e, xs, cells, todo, done)) -> Sp.Good(h_parts(e), xs, cells, h_olds(e), h_r(e), todo, done, 0n):
  (a, r) = h
  a

def b_kinds(+e: Hall, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +todo: +List<Nat>, +done: +List<Nat>, h: Blocks(e, xs, cells, todo, done)) -> Kinds(e, xs):
  (a, r) = h
  (b, q) = r
  b

def b_valves(+e: Hall, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +todo: +List<Nat>, +done: +List<Nat>, h: Blocks(e, xs, cells, todo, done)) -> Mo.Valves(h_parts(e), cells):
  (a, r) = h
  (b, q) = r
  (c, s) = q
  c

def b_todo(+e: Hall, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +todo: +List<Nat>, +done: +List<Nat>, h: Blocks(e, xs, cells, todo, done)) -> All(todo, Pl.p_kinds(h_p(e))):
  (a, r) = h
  (b, q) = r
  (c, s) = q
  (d, f) = s
  d

def b_done(+e: Hall, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +todo: +List<Nat>, +done: +List<Nat>, h: Blocks(e, xs, cells, todo, done)) -> All(done, Pl.p_kinds(h_p(e))):
  (a, r) = h
  (b, q) = r
  (c, s) = q
  (d, f) = s
  f

def kinds_set(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +y: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +k: {Pl.kind(x) == Pl.kind(y) : Sp.Spot}) ->
    {Pl.kinds_of(List.set(&2, Sp.Spot, xs, j, y)) == Pl.kinds_of(xs) : +List<Sp.Spot>}:
  match xs j:
    case Nil{} +i:
      {==}
    case Con{+h, +r} 0n:
      %k : {_ <> Pl.kinds_of(r) == Pl.kind(h) <> Pl.kinds_of(r) : +List<Sp.Spot>}
      %Su.some_is(~Sp.Spot, h, x, e) : {Pl.kind(_) <> Pl.kinds_of(r) == Pl.kind(h) <> Pl.kinds_of(r) : +List<Sp.Spot>}
      {==}
    case Con{+h, +r} 1n++i:
      %Equal.sym(+List<Sp.Spot>, Pl.kinds_of(List.set(&2, Sp.Spot, r, i, y)), Pl.kinds_of(r), kinds_set(r, i, x, y, e, k)) : {Pl.kind(h) <> _ == Pl.kind(h) <> Pl.kinds_of(r) : +List<Sp.Spot>}
      {==}

def kinds_get(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}) -> {List.get(&2, Sp.Spot, Pl.kinds_of(xs), j) == Some{Pl.kind(x)} : Maybe<&2, Sp.Spot>}:
  match xs j:
    case Nil{} +i:
      Empty.absurd({List.get(&2, Sp.Spot, Nil{}, i) == Some{Pl.kind(x)} : Maybe<&2, Sp.Spot>}, Su.none_no(~Sp.Spot, x, e))
    case Con{+h, +r} 0n:
      %Su.some_is(~Sp.Spot, h, x, e) : {Some{Pl.kind(h)} == Some{Pl.kind(_)} : Maybe<&2, Sp.Spot>}
      {==}
    case Con{+h, +r} 1n++i:
      kinds_get(r, i, x, e)

def kind_live(x: Sp.Spot) -> {Sp.live(Pl.kind(x)) == Sp.live(x) : Bool}:
  match x:
    case Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      {==}
    case Sp.Drain{fresh, quick, side, due, s}:
      {==}
    case Sp.Head{fresh, item, quick, due, h}:
      {==}
    case Sp.Idle{fresh}:
      {==}
    case Sp.Link{fresh, lit, lk, odd, had, far}:
      {==}
    case Sp.Tail{fresh, lit, lk, lr, lh, from}:
      {==}
    case Sp.Rest{}:
      {==}

def known_at(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +l: M.Yes(Sp.live(x))) -> M.Yes(known(Pl.kinds_of(xs), j)):
  match xs j:
    case Nil{} +i:
      Empty.absurd(M.Yes(known(Nil{}, i)), Su.none_no(~Sp.Spot, x, e))
    case Con{+h, +r} 0n:
      %Equal.sym(Bool, Sp.live(Pl.kind(h)), Sp.live(h), kind_live(h)) : M.Yes(_)
      %Equal.sym(Sp.Spot, h, x, Su.some_is(~Sp.Spot, h, x, e)) : M.Yes(Sp.live(_))
      l
    case Con{+h, +r} 1n++i:
      known_at(r, i, x, e, l)

# A listed block has a spot that is live.
def Lives(+xs: +List<Sp.Spot>, +j: Nat) -> Data:
  Sigma<&2, &2, Sp.Spot, +x => M.Both({List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, M.Yes(Sp.live(x)))>

def known_get(xs: +List<Sp.Spot>, j: Nat, +h: M.Yes(known(Pl.kinds_of(xs), j))) -> Lives(xs, j):
  match xs j:
    case Nil{} +i:
      Empty.absurd(Lives(Nil{}, i), M.clash(h))
    case Con{+x, +r} 0n:
      (x, ({==}, (%kind_live(x) : M.Yes(_)
        h)))
    case Con{+x, +r} 1n++i:
      known_get(r, i, h)

def sound_plain(p: B.Part, +d: B.Cell, +h: M.Yes(Mo.plain(Some{p}))) -> Mo.Sound(Some{p}, Some{d}):
  match p:
    case B.Gate{+kind, +set, +near}:
      Empty.absurd(Mo.Sound(Some{B.Gate{kind, set, near}}, Some{d}), M.clash(h))
    case B.Sink{}:
      Unit{}
    case B.Track{y0, y1, y2, y3, y4}:
      Unit{}
    case B.Oven{y0, y1, y2, y3}:
      Unit{}
    case B.Hub{y0}:
      Unit{}
    case B.Cross{y0}:
      Unit{}
    case B.Span{y0, y1, y2, y3, y4}:
      Unit{}
    case B.Lifter{y0, y1, y2}:
      Unit{}
    case B.Stack{y0, y1, y2}:
      Unit{}
    case B.Fixed{}:
      Unit{}

def valves_set(parts: +List<B.Part>, cells: +List<B.Cell>, j: Nat, +p: B.Part, +d: B.Cell, +e: {List.get(&2, B.Part, parts, j) == Some{p} : Maybe<&2, B.Part>}, +pl: M.Yes(Mo.plain(Some{p})), +h: Mo.Valves(parts, cells)) -> Mo.Valves(parts, List.set(&2, B.Cell, cells, j, d)):
  match parts cells j:
    case Nil{} cs +i:
      Unit{}
    case Con{+q, +ps} Nil{} +i:
      h
    case Con{+q, +ps} Con{+c, +cs} 0n:
      (a, b) = h
      (sound_plain(q, d, (%Equal.sym(B.Part, q, p, Su.some_is(~B.Part, q, p, e)) : M.Yes(Mo.plain(Some{_}))
        pl)), b)
    case Con{+q, +ps} Con{+c, +cs} 1n++i:
      (a, b) = h
      (a, valves_set(ps, cs, i, p, d, e, pl, b))

# One block changes: its spot and its cell, and its place in the lists.
law blocks_set:
  for +e: Hall
  for +xs: +List<Sp.Spot>
  for +cells: +List<B.Cell>
  for h: Ls.Shift
  for +j: Nat
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +p: B.Part
  for +c0: B.Cell
  for +x: Sp.Spot
  for +y: Sp.Spot
  for +d: B.Cell
  for +get: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}
  for +go: {List.get(&2, B.Cell, h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>}
  for +pl: M.Yes(Mo.plain(Some{p}))
  for +same: {Pl.kind(x) == Pl.kind(y) : Sp.Spot}
  for +l: M.Yes(Sp.live(x))
  for +fit: Sp.Fit(h_r(e), p, y, d, c0)
  for +queue: Sp.Queue(j, y, d, Ls.todo1(h, j, todo), Ls.done1(h, j, done))
  for +all: Blocks(e, xs, cells, Ls.todo0(h, j, todo), done)
  Blocks(e, List.set(&2, Sp.Spot, xs, j, y), List.set(&2, B.Cell, cells, j, d), Ls.todo1(h, j, todo), Ls.done1(h, j, done))

def all_todo(h: Ls.Shift, +j: Nat, +todo: +List<Nat>, +ks: +List<Sp.Spot>, +kn: M.Yes(known(ks, j)), +a: All(Ls.todo0(h, j, todo), ks)) -> All(Ls.todo1(h, j, todo), ks):
  match h:
    case Ls.Keep{}:
      a
    case Ls.Wake{}:
      all_wake(todo, j, ks, a, kn)
    case Ls.Pop{}:
      all_tail(j, todo, ks, a)
    case Ls.Nap{}:
      all_swap(todo, ks, all_tail(j, todo, ks, a))

def all_done(h: Ls.Shift, +j: Nat, +done: +List<Nat>, +ks: +List<Sp.Spot>, +kn: M.Yes(known(ks, j)), +a: All(done, ks)) -> All(Ls.done1(h, j, done), ks):
  match h:
    case Ls.Keep{}:
      a
    case Ls.Wake{}:
      a
    case Ls.Pop{}:
      (kn, a)
    case Ls.Nap{}:
      a

def blocks_set(e, xs, cells, h, j, todo, done, p, c0, x, y, d, get, gp, go, pl, same, l, fit, queue, all):
  match h:
    case +h:
      +ks = {b_kinds(e, xs, cells, Ls.todo0(h, j, todo), done, all) : Kinds(e, xs)}
      +kn = {(%ks : M.Yes(known(_, j))
        known_at(xs, j, x, get, l)) : M.Yes(known(Pl.p_kinds(h_p(e)), j))}
      (Ls.good_set(h_parts(e), xs, cells, h_olds(e), j, h_r(e), h, j, todo, done, 0n, p, c0, y, d, A.add_zero(j), b_good(e, xs, cells, Ls.todo0(h, j, todo), done, all), gp, go, fit, queue),
        (Equal.trans(+List<Sp.Spot>, Pl.kinds_of(List.set(&2, Sp.Spot, xs, j, y)), Pl.kinds_of(xs), Pl.p_kinds(h_p(e)), kinds_set(xs, j, x, y, get, same), ks),
          (valves_set(h_parts(e), cells, j, p, d, gp, pl, b_valves(e, xs, cells, Ls.todo0(h, j, todo), done, all)),
            (all_todo(h, j, todo, Pl.p_kinds(h_p(e)), kn, b_todo(e, xs, cells, Ls.todo0(h, j, todo), done, all)),
              all_done(h, j, done, Pl.p_kinds(h_p(e)), kn, b_done(e, xs, cells, Ls.todo0(h, j, todo), done, all))))))
