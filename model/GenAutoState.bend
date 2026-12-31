import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoInv.bend as In
import ./GenAutoOk.bend as Ok
import ./GenBlocks.bend as G
import ./GenAutoList.bend as Ls
import ./GenAutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./GenAutoTally.bend as Ta
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Order.bend as Or
import ./Timing.bend as T

# What holds of a print between two updates of a tick, and how it goes on when
# one block changes.

# ---- Every listed block has updates ----

def known(ks: +List<C.Spot>, k: Nat) -> Bool:
  match ks k:
    case Nil{} k:
      False{}
    case Con{x, r} 0n:
      Sp.live(x)
    case Con{x, r} 1n+j:
      known(r, j)

def All(xs: +List<Nat>, +ks: +List<C.Spot>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{x, r}:
      M.Both(M.Yes(known(ks, x)), All(r, ks))

def all_head(+x: Nat, +r: +List<Nat>, +ks: +List<C.Spot>, h: All(x <> r, ks)) -> M.Yes(known(ks, x)):
  (a, b) = h
  a

def all_tail(+x: Nat, +r: +List<Nat>, +ks: +List<C.Spot>, h: All(x <> r, ks)) -> All(r, ks):
  (a, b) = h
  b

def all_reverse(xs: +List<Nat>, +ys: +List<Nat>, +ks: +List<C.Spot>, +a: All(xs, ks), +b: All(ys, ks)) -> All(List.reverse.go(&2, Nat, xs, ys), ks):
  match xs:
    case Nil{}:
      b
    case Con{+x, +r}:
      all_reverse(r, x <> ys, ks, all_tail(x, r, ks, a), (all_head(x, r, ks, a), b))

def all_wake(xs: +List<Nat>, +i: Nat, +ks: +List<C.Spot>, +a: All(xs, ks), +g: M.Yes(known(ks, i))) -> All(List.append(&2, Nat, xs, [i]), ks):
  match xs:
    case Nil{}:
      (g, Unit{})
    case Con{+x, +r}:
      (all_head(x, r, ks, a), all_wake(r, i, ks, all_tail(x, r, ks, a), g))

def all_swap_go(t: +List<Nat>, +h: Nat, +acc: +List<Nat>, +ks: +List<C.Spot>, +a: All(t, ks), +g: M.Yes(known(ks, h)), +b: All(acc, ks)) -> All(M.swap.go(t, h, acc), ks):
  match t:
    case Nil{}:
      (g, all_reverse(acc, Nil{}, ks, b, Unit{}))
    case Con{+x, +r}:
      all_swap_go(r, x, h <> acc, ks, all_tail(x, r, ks, a), all_head(x, r, ks, a), (g, b))

def all_swap(xs: +List<Nat>, +ks: +List<C.Spot>, +a: All(xs, ks)) -> All(M.swap(xs), ks):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+h, +t}:
      all_swap_go(t, h, Nil{}, ks, all_tail(h, t, ks, a), all_head(h, t, ks, a), Unit{})

# ---- The blocks ----

def p_kinds(p: Ok.Plan) -> +List<C.Spot>:
  match p:
    case Ok.Plan{mk, bare, near, spots, outs, k, short}:
      spots

def p_outs(p: Ok.Plan) -> +List<Nat>:
  match p:
    case Ok.Plan{mk, bare, near, spots, outs, k, short}:
      outs

def p_k(p: Ok.Plan) -> Nat:
  match p:
    case Ok.Plan{mk, bare, near, spots, outs, k, short}:
      k

# parts: with the neighbour orders of this run. olds: the cells when the tick began. How much is left to do: In.Size.
type Hall is Data:
  Hall{p: Ok.Plan, parts: +List<G.Part>, olds: +List<G.Cell>, r: Sp.Rule}

def h_p(e: Hall) -> Ok.Plan:
  match e:
    case Hall{p, parts, olds, r}:
      p

def h_parts(e: Hall) -> +List<G.Part>:
  match e:
    case Hall{p, parts, olds, r}:
      parts

def h_olds(e: Hall) -> +List<G.Cell>:
  match e:
    case Hall{p, parts, olds, r}:
      olds

def h_r(e: Hall) -> Sp.Rule:
  match e:
    case Hall{p, parts, olds, r}:
      r

# The constants of the sums (GenAutoTally).
def h_q(e: Hall) -> Ta.Of:
  match e:
    case Hall{p, parts, olds, +r}:
      Ta.Of{Sp.r_mk(r), Sp.r_short(r)}

def Kinds(+e: Hall, +xs: +List<C.Spot>) -> Data:
  {In.kinds_of(xs) == p_kinds(h_p(e)) : +List<C.Spot>}

def Blocks(+e: Hall, +xs: +List<C.Spot>, +cells: +List<G.Cell>, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both(Sp.Good(h_parts(e), xs, cells, h_olds(e), h_r(e), todo, done, 0n), M.Both(Kinds(e, xs), M.Both(Mo.Valves(h_parts(e), cells),
    M.Both(All(todo, p_kinds(h_p(e))), All(done, p_kinds(h_p(e)))))))

def b_good(+e: Hall, +xs: +List<C.Spot>, +cells: +List<G.Cell>, +todo: +List<Nat>, +done: +List<Nat>, h: Blocks(e, xs, cells, todo, done)) -> Sp.Good(h_parts(e), xs, cells, h_olds(e), h_r(e), todo, done, 0n):
  (a, r) = h
  a

def b_kinds(+e: Hall, +xs: +List<C.Spot>, +cells: +List<G.Cell>, +todo: +List<Nat>, +done: +List<Nat>, h: Blocks(e, xs, cells, todo, done)) -> Kinds(e, xs):
  (a, r) = h
  (b, q) = r
  b

def b_valves(+e: Hall, +xs: +List<C.Spot>, +cells: +List<G.Cell>, +todo: +List<Nat>, +done: +List<Nat>, h: Blocks(e, xs, cells, todo, done)) -> Mo.Valves(h_parts(e), cells):
  (a, r) = h
  (b, q) = r
  (c, s) = q
  c

def b_todo(+e: Hall, +xs: +List<C.Spot>, +cells: +List<G.Cell>, +todo: +List<Nat>, +done: +List<Nat>, h: Blocks(e, xs, cells, todo, done)) -> All(todo, p_kinds(h_p(e))):
  (a, r) = h
  (b, q) = r
  (c, s) = q
  (d, f) = s
  d

def b_done(+e: Hall, +xs: +List<C.Spot>, +cells: +List<G.Cell>, +todo: +List<Nat>, +done: +List<Nat>, h: Blocks(e, xs, cells, todo, done)) -> All(done, p_kinds(h_p(e))):
  (a, r) = h
  (b, q) = r
  (c, s) = q
  (d, f) = s
  f

def kinds_set(xs: +List<C.Spot>, j: Nat, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +k: {In.kind(x) == In.kind(y) : C.Spot}) ->
    {In.kinds_of(List.set(&2, C.Spot, xs, j, y)) == In.kinds_of(xs) : +List<C.Spot>}:
  match xs j:
    case Nil{} +i:
      {==}
    case Con{+h, +r} 0n:
      %k : {_ <> In.kinds_of(r) == In.kind(h) <> In.kinds_of(r) : +List<C.Spot>}
      %Su.some_is(~C.Spot, h, x, e) : {In.kind(_) <> In.kinds_of(r) == In.kind(h) <> In.kinds_of(r) : +List<C.Spot>}
      {==}
    case Con{+h, +r} 1n++i:
      %Equal.sym(+List<C.Spot>, In.kinds_of(List.set(&2, C.Spot, r, i, y)), In.kinds_of(r), kinds_set(r, i, x, y, e, k)) : {In.kind(h) <> _ == In.kind(h) <> In.kinds_of(r) : +List<C.Spot>}
      {==}

def kinds_get(xs: +List<C.Spot>, j: Nat, +x: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) -> {List.get(&2, C.Spot, In.kinds_of(xs), j) == Some{In.kind(x)} : Maybe<&2, C.Spot>}:
  match xs j:
    case Nil{} +i:
      Empty.absurd({List.get(&2, C.Spot, Nil{}, i) == Some{In.kind(x)} : Maybe<&2, C.Spot>}, Su.none_no(~C.Spot, x, e))
    case Con{+h, +r} 0n:
      %Su.some_is(~C.Spot, h, x, e) : {Some{In.kind(h)} == Some{In.kind(_)} : Maybe<&2, C.Spot>}
      {==}
    case Con{+h, +r} 1n++i:
      kinds_get(r, i, x, e)

def kind_live(x: C.Spot) -> {Sp.live(In.kind(x)) == Sp.live(x) : Bool}:
  match x:
    case C.Make{fresh, did, out, g, coal, steps, rest}:
      {==}
    case C.Drain{fresh, quick, side, due, s}:
      {==}
    case C.Head{fresh, item, quick, due, h}:
      {==}
    case C.Idle{fresh}:
      {==}
    case C.Link{fresh, lit, lk, odd, had, far}:
      {==}
    case C.Tail{fresh, lit, lk, lr, lh, from, froms}:
      {==}
    case C.Rest{}:
      {==}

def known_at(xs: +List<C.Spot>, j: Nat, +x: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +l: M.Yes(Sp.live(x))) -> M.Yes(known(In.kinds_of(xs), j)):
  match xs j:
    case Nil{} +i:
      Empty.absurd(M.Yes(known(Nil{}, i)), Su.none_no(~C.Spot, x, e))
    case Con{+h, +r} 0n:
      %Equal.sym(Bool, Sp.live(In.kind(h)), Sp.live(h), kind_live(h)) : M.Yes(_)
      %Equal.sym(C.Spot, h, x, Su.some_is(~C.Spot, h, x, e)) : M.Yes(Sp.live(_))
      l
    case Con{+h, +r} 1n++i:
      known_at(r, i, x, e, l)

# A listed block has a spot that is live.
def Lives(+xs: +List<C.Spot>, +j: Nat) -> Data:
  Sigma<&2, &2, C.Spot, +x => M.Both({List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, M.Yes(Sp.live(x)))>

def known_get(xs: +List<C.Spot>, j: Nat, +h: M.Yes(known(In.kinds_of(xs), j))) -> Lives(xs, j):
  match xs j:
    case Nil{} +i:
      Empty.absurd(Lives(Nil{}, i), M.clash(h))
    case Con{+x, +r} 0n:
      (x, ({==}, (%kind_live(x) : M.Yes(_)
        h)))
    case Con{+x, +r} 1n++i:
      known_get(r, i, h)

def sound_plain(p: G.Part, +d: G.Cell, +h: M.Yes(Mo.plain(Some{p}))) -> Mo.Sound(Some{p}, Some{d}):
  match p:
    case G.Gate{+kind, +set, +near}:
      Empty.absurd(Mo.Sound(Some{G.Gate{kind, set, near}}, Some{d}), M.clash(h))
    case G.Sink{+goal}:
      Unit{}
    case G.Track{y0, y1, y2, y3, y4}:
      Unit{}
    case G.Oven{y0, y1l, y1, y2, y3}:
      Unit{}
    case G.Hub{y0}:
      Unit{}
    case G.Cross{y0}:
      Unit{}
    case G.Span{y0, y1, y2, y3, y4}:
      Unit{}
    case G.Lifter{y0, y1k, y1g, y1, y2}:
      Unit{}
    case G.Stack{y0, y1, y2}:
      Unit{}
    case G.Fixed{}:
      Unit{}

def valves_set(parts: +List<G.Part>, cells: +List<G.Cell>, j: Nat, +p: G.Part, +d: G.Cell, +e: {List.get(&2, G.Part, parts, j) == Some{p} : Maybe<&2, G.Part>}, +pl: M.Yes(Mo.plain(Some{p})), +h: Mo.Valves(parts, cells)) -> Mo.Valves(parts, List.set(&2, G.Cell, cells, j, d)):
  match parts cells j:
    case Nil{} cs +i:
      Unit{}
    case Con{+q, +ps} Nil{} +i:
      h
    case Con{+q, +ps} Con{+c, +cs} 0n:
      (a, b) = h
      (sound_plain(q, d, (%Equal.sym(G.Part, q, p, Su.some_is(~G.Part, q, p, e)) : M.Yes(Mo.plain(Some{_}))
        pl)), b)
    case Con{+q, +ps} Con{+c, +cs} 1n++i:
      (a, b) = h
      (a, valves_set(ps, cs, i, p, d, e, pl, b))

# One block changes: its spot and its cell, and its place in the lists.
law blocks_set:
  for +e: Hall
  for +xs: +List<C.Spot>
  for +cells: +List<G.Cell>
  for h: Ls.Shift
  for +j: Nat
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +p: G.Part
  for +c0: G.Cell
  for +x: C.Spot
  for +y: C.Spot
  for +d: G.Cell
  for +get: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}
  for +gp: {List.get(&2, G.Part, h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}
  for +go: {List.get(&2, G.Cell, h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>}
  for +pl: M.Yes(Mo.plain(Some{p}))
  for +same: {In.kind(x) == In.kind(y) : C.Spot}
  for +l: M.Yes(Sp.live(x))
  for +fit: Sp.Fit(h_r(e), p, y, d, c0)
  for +queue: Sp.Queue(j, y, d, Ls.todo1(h, j, todo), Ls.done1(h, j, done))
  for +all: Blocks(e, xs, cells, Ls.todo0(h, j, todo), done)
  Blocks(e, List.set(&2, C.Spot, xs, j, y), List.set(&2, G.Cell, cells, j, d), Ls.todo1(h, j, todo), Ls.done1(h, j, done))

def all_todo(h: Ls.Shift, +j: Nat, +todo: +List<Nat>, +ks: +List<C.Spot>, +kn: M.Yes(known(ks, j)), +a: All(Ls.todo0(h, j, todo), ks)) -> All(Ls.todo1(h, j, todo), ks):
  match h:
    case Ls.Keep{}:
      a
    case Ls.Wake{}:
      all_wake(todo, j, ks, a, kn)
    case Ls.Pop{}:
      all_tail(j, todo, ks, a)
    case Ls.Nap{}:
      all_swap(todo, ks, all_tail(j, todo, ks, a))

def all_done(h: Ls.Shift, +j: Nat, +done: +List<Nat>, +ks: +List<C.Spot>, +kn: M.Yes(known(ks, j)), +a: All(done, ks)) -> All(Ls.done1(h, j, done), ks):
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
        known_at(xs, j, x, get, l)) : M.Yes(known(p_kinds(h_p(e)), j))}
      (Ls.good_set(h_parts(e), xs, cells, h_olds(e), j, h_r(e), h, j, todo, done, 0n, p, c0, y, d, A.add_zero(j), b_good(e, xs, cells, Ls.todo0(h, j, todo), done, all), gp, go, fit, queue),
        (Equal.trans(+List<C.Spot>, In.kinds_of(List.set(&2, C.Spot, xs, j, y)), In.kinds_of(xs), p_kinds(h_p(e)), kinds_set(xs, j, x, y, get, same), ks),
          (valves_set(h_parts(e), cells, j, p, d, gp, pl, b_valves(e, xs, cells, Ls.todo0(h, j, todo), done, all)),
            (all_todo(h, j, todo, p_kinds(h_p(e)), kn, b_todo(e, xs, cells, Ls.todo0(h, j, todo), done, all)),
              all_done(h, j, done, p_kinds(h_p(e)), kn, b_done(e, xs, cells, Ls.todo0(h, j, todo), done, all))))))
