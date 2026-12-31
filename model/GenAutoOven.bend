import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenMoves.bend as Mo
import ./Machine.bend as M
import ./Timing.bend as T

# What the update of a maker does (GenBlocks.cook, then dump), in every plant, for every order of its neighbours and
# for any number of items a craft. P(e, n, w): what the print keeps after the maker gave away n items. Oven.bend for
# any recipe.

# The maker: its plant, the tick, its index, its neighbours and its kind.
type Oven is Data:
  Oven{parts: +List<G.Part>, t: B.Tick, me: Nat, near: +List<B.Way>, mk: G.Maker}

def parts_of(x: Oven) -> +List<G.Part>:
  match x:
    case Oven{parts, t, me, near, mk}:
      parts

def tick_of(x: Oven) -> B.Tick:
  match x:
    case Oven{parts, t, me, near, mk}:
      t

def me_of(x: Oven) -> Nat:
  match x:
    case Oven{parts, t, me, near, mk}:
      me

def near_of(x: Oven) -> +List<B.Way>:
  match x:
    case Oven{parts, t, me, near, mk}:
      near

def mk_of(x: Oven) -> G.Maker:
  match x:
    case Oven{parts, t, me, near, mk}:
      mk

def goal_of(x: Oven) -> Nat:
  G.makes_of(mk_of(x))

# v is w with one item of the maker handed to a neighbour.
def Sends(+x: Oven, +w: G.Work, +v: G.Work) -> Type:
  &y:B.Way -> (Mo.Near(y, near_of(x)) &
    Mo.Landing(parts_of(x), tick_of(x), goal_of(x), Mo.beyond(parts_of(x), B.plain(me_of(x)), goal_of(x), y), w, v))

def Stuck(+x: Oven, +w: G.Work) -> Data:
  Mo.Nobody(near_of(x), parts_of(x), G.cells_of(w), B.plain(me_of(x)), goal_of(x))

# ---- Stocks that differ in one place ----

# hs has an entry i, and ks is the same but for that entry.
def Same(hs: +List<Nat>, ks: +List<Nat>, i: Nat) -> Data:
  match hs ks i:
    case Con{x, +r} Con{y, +s} 0n:
      {r == s : +List<Nat>}
    case Con{+x, r} Con{+y, s} 1n+k:
      M.Both({x == y : Nat}, Same(r, s, k))
    case _ _ _:
      Empty

def Has(hs: +List<Nat>, i: Nat) -> Data:
  match hs i:
    case Nil{} i:
      Empty
    case Con{x, r} 0n:
      Unit
    case Con{x, r} 1n+k:
      Has(r, k)

def same_refl(hs: +List<Nat>, i: Nat, h: Has(hs, i)) -> Same(hs, hs, i):
  match hs i:
    case Nil{} +i:
      Empty.absurd(Same(Nil{}, Nil{}, i), h)
    case Con{+x, +r} 0n:
      {==}
    case Con{+x, +r} 1n++k:
      ({==}, same_refl(r, k, h))

def same_trans(hs: +List<Nat>, ks: +List<Nat>, ls: +List<Nat>, i: Nat, a: Same(hs, ks, i), b: Same(ks, ls, i)) -> Same(hs, ls, i):
  match hs ks ls i:
    case Con{+x, +r} Con{+y, +s} Con{+z, +t} 0n:
      Equal.trans(+List<Nat>, r, s, t, a, b)
    case Con{+x, +r} Con{+y, +s} Con{+z, +t} 1n++k:
      (a1, a2) = a
      (b1, b2) = b
      (Equal.trans(Nat, x, y, z, a1, b1), same_trans(r, s, t, k, a2, b2))
    case Con{+x, +r} Con{+y, +s} Nil{} 0n:
      Empty.absurd(Empty, b)
    case Con{+x, +r} Con{+y, +s} Nil{} 1n++k:
      Empty.absurd(Empty, b)
    case Nil{} +ks +ls +i:
      Empty.absurd(Empty, a)
    case Con{+x, +r} Nil{} +ls 0n:
      Empty.absurd(Same(x <> r, ls, 0n), a)
    case Con{+x, +r} Nil{} +ls 1n++k:
      Empty.absurd(Same(x <> r, ls, 1n+k), a)

# It still has the entry.
def same_has(hs: +List<Nat>, ks: +List<Nat>, i: Nat, h: Same(hs, ks, i)) -> Has(ks, i):
  match hs ks i:
    case Con{+x, +r} Con{+y, +s} 0n:
      Unit{}
    case Con{+x, +r} Con{+y, +s} 1n++k:
      (a, b) = h
      same_has(r, s, k, b)
    case Nil{} +ks +i:
      Empty.absurd(Has(ks, i), h)
    case Con{+x, +r} Nil{} 0n:
      Empty.absurd(Empty, h)
    case Con{+x, +r} Nil{} 1n++k:
      Empty.absurd(Empty, h)

def more_deep(+x: Nat, +r: +List<Nat>, +k: Nat, h: M.Both(Same(r, G.more_at(r, k), k), {G.nth0(G.more_at(r, k), k) == 1n+G.nth0(r, k) : Nat})) ->
    M.Both(Same(x <> r, G.more_at(x <> r, 1n+k), 1n+k), {G.nth0(G.more_at(x <> r, 1n+k), 1n+k) == 1n+G.nth0(x <> r, 1n+k) : Nat}):
  (a, b) = h
  (({==}, a), b)

def same_more(hs: +List<Nat>, i: Nat, h: Has(hs, i)) -> M.Both(Same(hs, G.more_at(hs, i), i), {G.nth0(G.more_at(hs, i), i) == 1n+G.nth0(hs, i) : Nat}):
  match hs i:
    case Nil{} +i:
      Empty.absurd(M.Both(Same(Nil{}, G.more_at(Nil{}, i), i), {G.nth0(G.more_at(Nil{}, i), i) == 1n+G.nth0(Nil{}, i) : Nat}), h)
    case Con{+x, +r} 0n:
      ({==}, {==})
    case Con{+x, +r} 1n++k:
      more_deep(x, r, k, same_more(r, k, h))

def less_deep(+x: Nat, +r: +List<Nat>, +k: Nat, h: M.Both(Same(r, G.less_at(r, k), k), {G.nth0(G.less_at(r, k), k) == Nat.sub(G.nth0(r, k), 1n) : Nat})) ->
    M.Both(Same(x <> r, G.less_at(x <> r, 1n+k), 1n+k), {G.nth0(G.less_at(x <> r, 1n+k), 1n+k) == Nat.sub(G.nth0(x <> r, 1n+k), 1n) : Nat}):
  (a, b) = h
  (({==}, a), b)

# The other entries are the same.
def same_less(hs: +List<Nat>, i: Nat, h: Has(hs, i)) -> M.Both(Same(hs, G.less_at(hs, i), i), {G.nth0(G.less_at(hs, i), i) == Nat.sub(G.nth0(hs, i), 1n) : Nat}):
  match hs i:
    case Nil{} +i:
      Empty.absurd(M.Both(Same(Nil{}, G.less_at(Nil{}, i), i), {G.nth0(G.less_at(Nil{}, i), i) == Nat.sub(G.nth0(Nil{}, i), 1n) : Nat}), h)
    case Con{+x, +r} 0n:
      ({==}, {==})
    case Con{+x, +r} 1n++k:
      less_deep(x, r, k, same_less(r, k, h))

def same_nth(hs: +List<Nat>, ks: +List<Nat>, i: Nat, j: Nat, h: Same(hs, ks, i), +ne: M.No(Nat.is_eq(j, i))) -> {G.nth0(ks, j) == G.nth0(hs, j) : Nat}:
  match hs ks i j:
    case Con{+x, +r} Con{+y, +s} 0n 0n:
      Empty.absurd({y == x : Nat}, A.true_false(ne))
    case Con{+x, +r} Con{+y, +s} 0n 1n++j:
      Equal.cong(+List<Nat>, Nat, z => G.nth0(z, j), s, r, Equal.sym(+List<Nat>, r, s, h))
    case Con{+x, +r} Con{+y, +s} 1n++k 0n:
      (a, b) = h
      Equal.sym(Nat, x, y, a)
    case Con{+x, +r} Con{+y, +s} 1n++k 1n++j:
      (a, b) = h
      same_nth(r, s, k, j, b, ne)
    case Nil{} +ks +i +j:
      Empty.absurd({G.nth0(ks, j) == G.nth0(Nil{}, j) : Nat}, h)
    case Con{+x, +r} Nil{} 0n +j:
      Empty.absurd({G.nth0(Nil{}, j) == G.nth0(x <> r, j) : Nat}, h)
    case Con{+x, +r} Nil{} 1n++k +j:
      Empty.absurd({G.nth0(Nil{}, j) == G.nth0(x <> r, j) : Nat}, h)

# ---- Items made and given away ----

# b: the stock before, with x items made since. g of the maker's items are gone, h is left.
def Gone(+x: Oven, +b: +List<Nat>, +more: Nat, +g: Nat, +h: +List<Nat>) -> Data:
  M.Both(Same(b, h, goal_of(x)), {Nat.add(G.nth0(h, goal_of(x)), g) == Nat.add(G.nth0(b, goal_of(x)), more) : Nat})

# Why no more went: one did, or none waits, or nobody takes one.
def Over(+x: Oven, +g: Nat, +h: +List<Nat>, +w: G.Work) -> Data:
  Either<&2, &2, T.Le(1n, g), Either<&2, &2, {G.nth0(h, goal_of(x)) == 0n : Nat}, Stuck(x, w)>>

# n: offers to come. With none left it is over.
def Till(n: Nat, +x: Oven, +g: Nat, +h: +List<Nat>, +w: G.Work) -> Data:
  match n:
    case 0n:
      Over(x, g, h, w)
    case 1n+k:
      Unit

def till(n: Nat, +x: Oven, +g: Nat, +h: +List<Nat>, +w: G.Work, o: Over(x, g, h, w)) -> Till(n, x, g, h, w):
  match n:
    case 0n:
      o
    case 1n+k:
      Unit{}

# A maker that made or offered items: q is its clock, more what it made.
def Gave(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven, +e: E, +b: +List<Nat>, +more: Nat, +q: U32, n: Nat, r: G.Moved) -> Type:
  match r:
    case G.Moved{G.Craft{+k, +h, +p, +turn}, +w}:
      {k == mk_of(at(e)) : G.Maker} & ({p == q : U32} & (&g:Nat -> (P(e, g, w) & (Gone(at(e), b, more, g, h) & Till(n, at(e), g, h, w)))))
    case o:
      Empty

def gone_more_go(+x: Oven, +b: +List<Nat>, +more: Nat, +g: Nat, +h: +List<Nat>, +sm: Same(b, h, goal_of(x)), +e: {Nat.add(G.nth0(h, goal_of(x)), g) == Nat.add(G.nth0(b, goal_of(x)), more) : Nat},
  m: M.Both(Same(h, G.more_at(h, goal_of(x)), goal_of(x)), {G.nth0(G.more_at(h, goal_of(x)), goal_of(x)) == 1n+G.nth0(h, goal_of(x)) : Nat})) -> Gone(x, b, 1n+more, g, G.more_at(h, goal_of(x))):
  (+c, +d) = m
  (same_trans(b, h, G.more_at(h, goal_of(x)), goal_of(x), sm, c),
    %Equal.sym(Nat, G.nth0(G.more_at(h, goal_of(x)), goal_of(x)), 1n+G.nth0(h, goal_of(x)), d) : {Nat.add(_, g) == Nat.add(G.nth0(b, goal_of(x)), 1n+more) : Nat}
    %Equal.sym(Nat, Nat.add(G.nth0(b, goal_of(x)), 1n+more), 1n+Nat.add(G.nth0(b, goal_of(x)), more), A.add_succ(G.nth0(b, goal_of(x)), more)) : {1n+Nat.add(G.nth0(h, goal_of(x)), g) == _ : Nat}
    Equal.cong(Nat, Nat, z => 1n+z, Nat.add(G.nth0(h, goal_of(x)), g), Nat.add(G.nth0(b, goal_of(x)), more), e))

def gone_more(+x: Oven, +b: +List<Nat>, +more: Nat, +g: Nat, +h: +List<Nat>, a: Gone(x, b, more, g, h)) -> Gone(x, b, 1n+more, g, G.more_at(h, goal_of(x))):
  (+sm, +e) = a
  gone_more_go(x, b, more, g, h, sm, e, same_more(h, goal_of(x), same_has(b, h, goal_of(x), sm)))

# Made and handed on at once.
def gone_next(+x: Oven, +b: +List<Nat>, +more: Nat, +g: Nat, +h: +List<Nat>, a: Gone(x, b, more, g, h)) -> Gone(x, b, 1n+more, 1n+g, h):
  (+sm, +e) = a
  (sm, %Equal.sym(Nat, Nat.add(G.nth0(b, goal_of(x)), 1n+more), 1n+Nat.add(G.nth0(b, goal_of(x)), more), A.add_succ(G.nth0(b, goal_of(x)), more)) : {Nat.add(G.nth0(h, goal_of(x)), 1n+g) == _ : Nat}
    %Equal.sym(Nat, Nat.add(G.nth0(h, goal_of(x)), 1n+g), 1n+Nat.add(G.nth0(h, goal_of(x)), g), A.add_succ(G.nth0(h, goal_of(x)), g)) : {_ == 1n+Nat.add(G.nth0(b, goal_of(x)), more) : Nat}
    Equal.cong(Nat, Nat, z => 1n+z, Nat.add(G.nth0(h, goal_of(x)), g), Nat.add(G.nth0(b, goal_of(x)), more), e))

def crafted_is(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  +e: E, +b: +List<Nat>, +more: Nat, +q: U32, +n: Nat, +h: +List<Nat>, +turn: Nat, +g: Nat, +w: G.Work, +i: P(e, g, w), +a: Gone(at(e), b, more, g, h), +got: Maybe<&2, G.Sent>, u: Mo.Unloaded(near_of(at(e)), parts_of(at(e)), tick_of(at(e)), B.plain(me_of(at(e))), goal_of(at(e)), w, got)) ->
    Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.crafted(got, mk_of(at(e)), h, q, turn, w)):
  match u:
    case Inl{x}:
      (none, dry) = x
      %Equal.sym(Maybe<&2, G.Sent>, got, None{}, none) : Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.crafted(_, mk_of(at(e)), h, q, turn, w))
      ({==}, ({==}, (g, (i, (gone_more(at(e), b, more, g, h, a), till(n, at(e), g, G.more_at(h, goal_of(at(e))), w, Inr{Inr{dry}}))))))
    case Inr{x}:
      (+k, x1) = x
      (+v, x2) = x1
      (+y, x3) = x2
      (some, x4) = x3
      (near, l) = x4
      %Equal.sym(Maybe<&2, G.Sent>, got, Some{G.Sent{k, goal_of(at(e)), v}}, some) : Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.crafted(_, mk_of(at(e)), h, q, turn, w))
      ({==}, ({==}, (1n+g, (pass(e, g, w, v, i, (y, (near, l))), (gone_next(at(e), b, more, g, h, a), till(n, at(e), 1n+g, h, v, Inl{A.le_add_r(1n, g)}))))))

def once(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  +e: E, +b: +List<Nat>, +more: Nat, +q: U32, +n: Nat, r: G.Moved, m: Gave(~E, ~P, ~at, e, b, more, q, 1n+n, r)) ->
    Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.offload_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), r)):
  match r:
    case G.Moved{G.Craft{+k, +h, +p, +turn}, +w}:
      (+ek, m1) = m
      (+ep, m2) = m1
      (+g, m3) = m2
      (+i, m4) = m3
      (+a, tl) = m4
      %Equal.sym(G.Maker, k, mk_of(at(e)), ek) : Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.crafted(G.unload(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), turn, G.only(G.makes_of(_), None{}), w), _, h, p, turn, w))
      %Equal.sym(U32, p, q, ep) : Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.crafted(G.unload(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), turn, G.only(goal_of(at(e)), None{}), w), mk_of(at(e)), h, _, turn, w))
      crafted_is(~E, ~P, ~at, ~valves, ~pass, e, b, more, q, n, h, turn, g, w, i, a, G.unload(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), turn, G.only(goal_of(at(e)), None{}), w), Mo.unload_is(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), turn, goal_of(at(e)), w, valves(e, g, w, i)))
    case G.Moved{G.Belt{+z0, +z1, +z2}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.offload_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Belt{z0, z1, z2}, w})), m)
    case G.Moved{G.Held{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.offload_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Held{z0, z1, z2, z3, z4}, w})), m)
    case G.Moved{G.Lanes{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.offload_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Lanes{z0, z1, z2, z3, z4}, w})), m)
    case G.Moved{G.Stock{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.offload_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Stock{z0, z1, z2, z3, z4, z5}, w})), m)
    case G.Moved{G.Flips{+z0, +z1, +z2, +z3}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.offload_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Flips{z0, z1, z2, z3}, w})), m)
    case G.Moved{G.Lift{+z0, +z1, +z2}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.offload_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Lift{z0, z1, z2}, w})), m)
    case G.Moved{G.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.offload_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Tray{z0, z1, z2, z3, z4, z5}, w})), m)
    case G.Moved{G.Still{}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, 1n+more, q, n, G.offload_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Still{}, w})), m)

def offloads(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  n: Nat, +e: E, +b: +List<Nat>, +more: Nat, +q: U32, +r: G.Moved, m: Gave(~E, ~P, ~at, e, b, more, q, n, r)) ->
    Gave(~E, ~P, ~at, e, b, Nat.add(n, more), q, 0n, G.offload(n, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), r)):
  match n:
    case 0n:
      m
    case 1n++k:
      %A.add_succ(k, more) : Gave(~E, ~P, ~at, e, b, _, q, 0n, G.offload(k, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.offload_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), r)))
      offloads(~E, ~P, ~at, ~valves, ~pass, k, e, b, 1n+more, q, G.offload_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), r), once(~E, ~P, ~at, ~valves, ~pass, e, b, more, q, k, r, m))

# ---- An offer from the store ----

def off_zero(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+k:
      {==}

def gone_less_go(+x: Oven, +b: +List<Nat>, +more: Nat, +g: Nat, +h: +List<Nat>, +k: Nat, +iz: {G.nth0(h, goal_of(x)) == 1n+k : Nat}, +sm: Same(b, h, goal_of(x)), +e: {Nat.add(G.nth0(h, goal_of(x)), g) == Nat.add(G.nth0(b, goal_of(x)), more) : Nat},
  m: M.Both(Same(h, G.less_at(h, goal_of(x)), goal_of(x)), {G.nth0(G.less_at(h, goal_of(x)), goal_of(x)) == Nat.sub(G.nth0(h, goal_of(x)), 1n) : Nat})) -> Gone(x, b, more, 1n+g, G.less_at(h, goal_of(x))):
  (+c, +d) = m
  +f = {Equal.trans(Nat, G.nth0(G.less_at(h, goal_of(x)), goal_of(x)), Nat.sub(G.nth0(h, goal_of(x)), 1n), k, d, (%Equal.sym(Nat, G.nth0(h, goal_of(x)), 1n+k, iz) : {Nat.sub(_, 1n) == k : Nat}
    off_zero(k))) : {G.nth0(G.less_at(h, goal_of(x)), goal_of(x)) == k : Nat}}
  (same_trans(b, h, G.less_at(h, goal_of(x)), goal_of(x), sm, c),
    %Equal.sym(Nat, G.nth0(G.less_at(h, goal_of(x)), goal_of(x)), k, f) : {Nat.add(_, 1n+g) == Nat.add(G.nth0(b, goal_of(x)), more) : Nat}
    %e : {Nat.add(k, 1n+g) == _ : Nat}
    %Equal.sym(Nat, G.nth0(h, goal_of(x)), 1n+k, iz) : {Nat.add(k, 1n+g) == Nat.add(_, g) : Nat}
    A.add_succ(k, g))

def gone_less(+x: Oven, +b: +List<Nat>, +more: Nat, +g: Nat, +h: +List<Nat>, +k: Nat, +iz: {G.nth0(h, goal_of(x)) == 1n+k : Nat}, a: Gone(x, b, more, g, h)) -> Gone(x, b, more, 1n+g, G.less_at(h, goal_of(x))):
  (+sm, +e) = a
  gone_less_go(x, b, more, g, h, k, iz, sm, e, same_less(h, goal_of(x), same_has(b, h, goal_of(x), sm)))

def dumped_is(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  +e: E, +b: +List<Nat>, +more: Nat, +q: U32, +n: Nat, +h: +List<Nat>, +k: Nat, +iz: {G.nth0(h, goal_of(at(e))) == 1n+k : Nat}, +turn: Nat, +g: Nat, +w: G.Work, +i: P(e, g, w), +a: Gone(at(e), b, more, g, h), +got: Maybe<&2, G.Sent>, u: Mo.Unloaded(near_of(at(e)), parts_of(at(e)), tick_of(at(e)), B.plain(me_of(at(e))), goal_of(at(e)), w, got)) ->
    Gave(~E, ~P, ~at, e, b, more, q, n, G.dumped(got, mk_of(at(e)), h, q, turn, w)):
  match u:
    case Inl{x}:
      (none, dry) = x
      %Equal.sym(Maybe<&2, G.Sent>, got, None{}, none) : Gave(~E, ~P, ~at, e, b, more, q, n, G.dumped(_, mk_of(at(e)), h, q, turn, w))
      ({==}, ({==}, (g, (i, (a, till(n, at(e), g, h, w, Inr{Inr{dry}}))))))
    case Inr{x}:
      (+j, x1) = x
      (+v, x2) = x1
      (+y, x3) = x2
      (some, x4) = x3
      (near, l) = x4
      %Equal.sym(Maybe<&2, G.Sent>, got, Some{G.Sent{j, goal_of(at(e)), v}}, some) : Gave(~E, ~P, ~at, e, b, more, q, n, G.dumped(_, mk_of(at(e)), h, q, turn, w))
      ({==}, ({==}, (1n+g, (pass(e, g, w, v, i, (y, (near, l))), (gone_less(at(e), b, more, g, h, k, iz, a), till(n, at(e), 1n+g, G.less_at(h, goal_of(at(e))), v, Inl{A.le_add_r(1n, g)}))))))

def dump_go(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  +e: E, +b: +List<Nat>, +more: Nat, +q: U32, +n: Nat, +h: +List<Nat>, made: Nat, +iz: {G.nth0(h, goal_of(at(e))) == made : Nat}, +turn: Nat, +g: Nat, +w: G.Work, +i: P(e, g, w), +a: Gone(at(e), b, more, g, h)) ->
    Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_if(G.needed(made), mk_of(at(e)), h, q, turn, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), w)):
  match made:
    case 0n:
      ({==}, ({==}, (g, (i, (a, till(n, at(e), g, h, w, Inr{Inl{iz}}))))))
    case 1n++k:
      dumped_is(~E, ~P, ~at, ~valves, ~pass, e, b, more, q, n, h, k, iz, turn, g, w, i, a, G.unload(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), turn, G.only(goal_of(at(e)), None{}), w), Mo.unload_is(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), turn, goal_of(at(e)), w, valves(e, g, w, i)))

def offer(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  +e: E, +b: +List<Nat>, +more: Nat, +q: U32, +n: Nat, r: G.Moved, m: Gave(~E, ~P, ~at, e, b, more, q, 1n+n, r)) ->
    Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), r)):
  match r:
    case G.Moved{G.Craft{+k, +h, +p, +turn}, +w}:
      (+ek, m1) = m
      (+ep, m2) = m1
      (+g, m3) = m2
      (+i, m4) = m3
      (+a, tl) = m4
      %Equal.sym(G.Maker, k, mk_of(at(e)), ek) : Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_if(G.needed(G.nth0(h, G.makes_of(_))), _, h, p, turn, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), w))
      %Equal.sym(U32, p, q, ep) : Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_if(G.needed(G.nth0(h, goal_of(at(e)))), mk_of(at(e)), h, _, turn, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), w))
      dump_go(~E, ~P, ~at, ~valves, ~pass, e, b, more, q, n, h, G.nth0(h, goal_of(at(e))), {==}, turn, g, w, i, a)
    case G.Moved{G.Belt{+z0, +z1, +z2}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Belt{z0, z1, z2}, w})), m)
    case G.Moved{G.Held{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Held{z0, z1, z2, z3, z4}, w})), m)
    case G.Moved{G.Lanes{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Lanes{z0, z1, z2, z3, z4}, w})), m)
    case G.Moved{G.Stock{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Stock{z0, z1, z2, z3, z4, z5}, w})), m)
    case G.Moved{G.Flips{+z0, +z1, +z2, +z3}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Flips{z0, z1, z2, z3}, w})), m)
    case G.Moved{G.Lift{+z0, +z1, +z2}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Lift{z0, z1, z2}, w})), m)
    case G.Moved{G.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Tray{z0, z1, z2, z3, z4, z5}, w})), m)
    case G.Moved{G.Still{}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, n, G.dump_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Still{}, w})), m)

def offers(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  n: Nat, +e: E, +b: +List<Nat>, +more: Nat, +q: U32, +r: G.Moved, m: Gave(~E, ~P, ~at, e, b, more, q, n, r)) ->
    Gave(~E, ~P, ~at, e, b, more, q, 0n, G.dump_all(n, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), r)):
  match n:
    case 0n:
      m
    case 1n++k:
      offers(~E, ~P, ~at, ~valves, ~pass, k, e, b, more, q, G.dump_one(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), r), offer(~E, ~P, ~at, ~valves, ~pass, e, b, more, q, k, r, m))

# ---- The 5-tick timer ----

# Without offers it need not be over: then it isn't the tick for them.
def Rests(fire: Bool, +x: Oven, +g: Nat, +h: +List<Nat>, +w: G.Work) -> Data:
  match fire:
    case True{}:
      Over(x, g, h, w)
    case False{}:
      Unit

def Done(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven, +e: E, +fire: Bool, +b: +List<Nat>, +more: Nat, +q: U32, r: G.Moved) -> Type:
  match r:
    case G.Moved{G.Craft{+k, +h, +p, +turn}, +w}:
      {k == mk_of(at(e)) : G.Maker} & ({p == q : U32} & (&g:Nat -> (P(e, g, w) & (Gone(at(e), b, more, g, h) & Rests(fire, at(e), g, h, w)))))
    case o:
      Empty

def done_yes(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven, +e: E, +b: +List<Nat>, +more: Nat, +q: U32, r: G.Moved, m: Gave(~E, ~P, ~at, e, b, more, q, 0n, r)) -> Done(~E, ~P, ~at, e, True{}, b, more, q, r):
  match r:
    case G.Moved{G.Craft{+k, +h, +p, +turn}, +w}:
      (ek, m1) = m
      (ep, m2) = m1
      (+g, m3) = m2
      (+i, m4) = m3
      (+a, tl) = m4
      (ek, (ep, (g, (i, (a, tl)))))
    case G.Moved{G.Belt{+z0, +z1, +z2}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, True{}, b, more, q, G.Moved{G.Belt{z0, z1, z2}, w}), m)
    case G.Moved{G.Held{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, True{}, b, more, q, G.Moved{G.Held{z0, z1, z2, z3, z4}, w}), m)
    case G.Moved{G.Lanes{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, True{}, b, more, q, G.Moved{G.Lanes{z0, z1, z2, z3, z4}, w}), m)
    case G.Moved{G.Stock{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, True{}, b, more, q, G.Moved{G.Stock{z0, z1, z2, z3, z4, z5}, w}), m)
    case G.Moved{G.Flips{+z0, +z1, +z2, +z3}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, True{}, b, more, q, G.Moved{G.Flips{z0, z1, z2, z3}, w}), m)
    case G.Moved{G.Lift{+z0, +z1, +z2}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, True{}, b, more, q, G.Moved{G.Lift{z0, z1, z2}, w}), m)
    case G.Moved{G.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, True{}, b, more, q, G.Moved{G.Tray{z0, z1, z2, z3, z4, z5}, w}), m)
    case G.Moved{G.Still{}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, True{}, b, more, q, G.Moved{G.Still{}, w}), m)

def done_no(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven, +e: E, +b: +List<Nat>, +more: Nat, +q: U32, r: G.Moved, m: Gave(~E, ~P, ~at, e, b, more, q, 1n, r)) -> Done(~E, ~P, ~at, e, False{}, b, more, q, r):
  match r:
    case G.Moved{G.Craft{+k, +h, +p, +turn}, +w}:
      (ek, m1) = m
      (ep, m2) = m1
      (+g, m3) = m2
      (+i, m4) = m3
      (+a, tl) = m4
      (ek, (ep, (g, (i, (a, Unit{})))))
    case G.Moved{G.Belt{+z0, +z1, +z2}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, False{}, b, more, q, G.Moved{G.Belt{z0, z1, z2}, w}), m)
    case G.Moved{G.Held{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, False{}, b, more, q, G.Moved{G.Held{z0, z1, z2, z3, z4}, w}), m)
    case G.Moved{G.Lanes{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, False{}, b, more, q, G.Moved{G.Lanes{z0, z1, z2, z3, z4}, w}), m)
    case G.Moved{G.Stock{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, False{}, b, more, q, G.Moved{G.Stock{z0, z1, z2, z3, z4, z5}, w}), m)
    case G.Moved{G.Flips{+z0, +z1, +z2, +z3}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, False{}, b, more, q, G.Moved{G.Flips{z0, z1, z2, z3}, w}), m)
    case G.Moved{G.Lift{+z0, +z1, +z2}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, False{}, b, more, q, G.Moved{G.Lift{z0, z1, z2}, w}), m)
    case G.Moved{G.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, False{}, b, more, q, G.Moved{G.Tray{z0, z1, z2, z3, z4, z5}, w}), m)
    case G.Moved{G.Still{}, +w}:
      Empty.absurd(Done(~E, ~P, ~at, e, False{}, b, more, q, G.Moved{G.Still{}, w}), m)

def more_left(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven, +e: E, +b: +List<Nat>, +more: Nat, +q: U32, +c: Nat, r: G.Moved, m: Gave(~E, ~P, ~at, e, b, more, q, 1n, r)) -> Gave(~E, ~P, ~at, e, b, more, q, 1n+c, r):
  match r:
    case G.Moved{G.Craft{+k, +h, +p, +turn}, +w}:
      (ek, m1) = m
      (ep, m2) = m1
      (+g, m3) = m2
      (+i, m4) = m3
      (+a, tl) = m4
      (ek, (ep, (g, (i, (a, Unit{})))))
    case G.Moved{G.Belt{+z0, +z1, +z2}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n+c, G.Moved{G.Belt{z0, z1, z2}, w}), m)
    case G.Moved{G.Held{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n+c, G.Moved{G.Held{z0, z1, z2, z3, z4}, w}), m)
    case G.Moved{G.Lanes{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n+c, G.Moved{G.Lanes{z0, z1, z2, z3, z4}, w}), m)
    case G.Moved{G.Stock{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n+c, G.Moved{G.Stock{z0, z1, z2, z3, z4, z5}, w}), m)
    case G.Moved{G.Flips{+z0, +z1, +z2, +z3}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n+c, G.Moved{G.Flips{z0, z1, z2, z3}, w}), m)
    case G.Moved{G.Lift{+z0, +z1, +z2}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n+c, G.Moved{G.Lift{z0, z1, z2}, w}), m)
    case G.Moved{G.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n+c, G.Moved{G.Tray{z0, z1, z2, z3, z4, z5}, w}), m)
    case G.Moved{G.Still{}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n+c, G.Moved{G.Still{}, w}), m)

# more: 0 or the count of a craft, whose offers are over.
def dump_is(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  fire: Bool, +e: E, +b: +List<Nat>, +more: Nat, +q: U32, +c: Nat, +r: G.Moved, +rc: {G.moved_count(r) == 1n+c : Nat}, m: Gave(~E, ~P, ~at, e, b, more, q, 1n, r)) ->
    Done(~E, ~P, ~at, e, fire, b, more, q, G.dump(fire, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), r)):
  match fire:
    case True{}:
      %Equal.sym(Nat, G.moved_count(r), 1n+c, rc) : Done(~E, ~P, ~at, e, True{}, b, more, q, G.dump_all(_, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), r))
      done_yes(~E, ~P, ~at, e, b, more, q, G.dump_all(1n+c, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), r), offers(~E, ~P, ~at, ~valves, ~pass, 1n+c, e, b, more, q, r, more_left(~E, ~P, ~at, e, b, more, q, c, r, m)))
    case False{}:
      done_no(~E, ~P, ~at, e, b, more, q, r, m)

# ---- The whole update ----

def moved_is(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven, +e: E, +b: +List<Nat>, +more: Nat, +q: U32, +n: Nat, r: G.Moved, m: Gave(~E, ~P, ~at, e, b, more, q, n, r)) -> {G.moved_count(r) == G.count_of(mk_of(at(e))) : Nat}:
  match r:
    case G.Moved{G.Craft{+k, +h, +p, +turn}, +w}:
      (ek, m1) = m
      Equal.cong(G.Maker, Nat, z => G.count_of(z), k, mk_of(at(e)), ek)
    case G.Moved{G.Belt{+z0, +z1, +z2}, +w}:
      Empty.absurd({G.moved_count(G.Moved{G.Belt{z0, z1, z2}, w}) == G.count_of(mk_of(at(e))) : Nat}, m)
    case G.Moved{G.Held{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd({G.moved_count(G.Moved{G.Held{z0, z1, z2, z3, z4}, w}) == G.count_of(mk_of(at(e))) : Nat}, m)
    case G.Moved{G.Lanes{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd({G.moved_count(G.Moved{G.Lanes{z0, z1, z2, z3, z4}, w}) == G.count_of(mk_of(at(e))) : Nat}, m)
    case G.Moved{G.Stock{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd({G.moved_count(G.Moved{G.Stock{z0, z1, z2, z3, z4, z5}, w}) == G.count_of(mk_of(at(e))) : Nat}, m)
    case G.Moved{G.Flips{+z0, +z1, +z2, +z3}, +w}:
      Empty.absurd({G.moved_count(G.Moved{G.Flips{z0, z1, z2, z3}, w}) == G.count_of(mk_of(at(e))) : Nat}, m)
    case G.Moved{G.Lift{+z0, +z1, +z2}, +w}:
      Empty.absurd({G.moved_count(G.Moved{G.Lift{z0, z1, z2}, w}) == G.count_of(mk_of(at(e))) : Nat}, m)
    case G.Moved{G.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd({G.moved_count(G.Moved{G.Tray{z0, z1, z2, z3, z4, z5}, w}) == G.count_of(mk_of(at(e))) : Nat}, m)
    case G.Moved{G.Still{}, +w}:
      Empty.absurd({G.moved_count(G.Moved{G.Still{}, w}) == G.count_of(mk_of(at(e))) : Nat}, m)

# Idle: it had no work and its stock is as it was. On: it worked. Over: it worked, a craft ended, and what that made is counted.
def Ran(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven, +e: E, +fire: Bool, +ready: Bool, +held: +List<Nat>, +p: U32, +gain: U32, +full: U32, r: G.Moved) -> Type:
  ({ready == False{} : Bool} & Done(~E, ~P, ~at, e, fire, held, 0n, p, r)) |
    (({ready == True{} : Bool} & ({U32.is_lt(M.rounded((p + gain : U32)), full) == True{} : Bool} & Done(~E, ~P, ~at, e, fire, held, 0n, M.lower(M.rounded((p + gain : U32)), G.whole_of(mk_of(at(e)))), r))) |
      ({ready == True{} : Bool} & ({U32.is_lt(M.rounded((p + gain : U32)), full) == False{} : Bool} & Done(~E, ~P, ~at, e, fire, G.paid(held, G.needs_of(mk_of(at(e)))), G.count_of(mk_of(at(e))), M.lower((M.rounded((p + gain : U32)) - full : U32), G.whole_of(mk_of(at(e)))), r))))

# Before the first of 1 + c offers.
def fresh_any(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven,
  +e: E, +b: +List<Nat>, +q: U32, +c: Nat, +turn: Nat, +w: G.Work, +has: Has(b, goal_of(at(e))), +i: P(e, 0n, w)) -> Gave(~E, ~P, ~at, e, b, 0n, q, 1n+c, G.Moved{G.Craft{mk_of(at(e)), b, q, turn}, w}):
  ({==}, ({==}, (0n, (i, ((same_refl(b, goal_of(at(e)), has), {==}), Unit{})))))

# All items of a craft, made of the stock b.
def made_all(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  +e: E, +b: +List<Nat>, +q: U32, +turn: Nat, +w: G.Work, +c: Nat, +ct: {G.count_of(mk_of(at(e))) == 1n+c : Nat}, +has: Has(b, goal_of(at(e))), +i: P(e, 0n, w)) ->
    Gave(~E, ~P, ~at, e, b, G.count_of(mk_of(at(e))), q, 0n, G.offload(G.count_of(mk_of(at(e))), parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Craft{mk_of(at(e)), b, q, turn}, w})):
  %Equal.sym(Nat, G.count_of(mk_of(at(e))), 1n+c, ct) : Gave(~E, ~P, ~at, e, b, _, q, 0n, G.offload(_, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Craft{mk_of(at(e)), b, q, turn}, w}))
  %A.add_zero(1n+c) : Gave(~E, ~P, ~at, e, b, _, q, 0n, G.offload(1n+c, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.Moved{G.Craft{mk_of(at(e)), b, q, turn}, w}))
  offloads(~E, ~P, ~at, ~valves, ~pass, 1n+c, e, b, 0n, q, G.Moved{G.Craft{mk_of(at(e)), b, q, turn}, w}, fresh_any(~E, ~P, ~at, e, b, q, c, turn, w, has, i))

def loose(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven, +e: E, +b: +List<Nat>, +more: Nat, +q: U32, r: G.Moved, m: Gave(~E, ~P, ~at, e, b, more, q, 0n, r)) -> Gave(~E, ~P, ~at, e, b, more, q, 1n, r):
  match r:
    case G.Moved{G.Craft{+k, +h, +p, +turn}, +w}:
      (ek, m1) = m
      (ep, m2) = m1
      (+g, m3) = m2
      (+i, m4) = m3
      (+a, tl) = m4
      (ek, (ep, (g, (i, (a, Unit{})))))
    case G.Moved{G.Belt{+z0, +z1, +z2}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n, G.Moved{G.Belt{z0, z1, z2}, w}), m)
    case G.Moved{G.Held{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n, G.Moved{G.Held{z0, z1, z2, z3, z4}, w}), m)
    case G.Moved{G.Lanes{+z0, +z1, +z2, +z3, +z4}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n, G.Moved{G.Lanes{z0, z1, z2, z3, z4}, w}), m)
    case G.Moved{G.Stock{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n, G.Moved{G.Stock{z0, z1, z2, z3, z4, z5}, w}), m)
    case G.Moved{G.Flips{+z0, +z1, +z2, +z3}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n, G.Moved{G.Flips{z0, z1, z2, z3}, w}), m)
    case G.Moved{G.Lift{+z0, +z1, +z2}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n, G.Moved{G.Lift{z0, z1, z2}, w}), m)
    case G.Moved{G.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n, G.Moved{G.Tray{z0, z1, z2, z3, z4, z5}, w}), m)
    case G.Moved{G.Still{}, +w}:
      Empty.absurd(Gave(~E, ~P, ~at, e, b, more, q, 1n, G.Moved{G.Still{}, w}), m)

def heated(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  b: Bool, +e: E, +fire: Bool, +c: Nat, +ct: {G.count_of(mk_of(at(e))) == 1n+c : Nat}, +held: +List<Nat>, +p: U32, +gain: U32, +full: U32, +turn: Nat, +w: G.Work,
  +has: Has(held, goal_of(at(e))), +had: Has(G.paid(held, G.needs_of(mk_of(at(e)))), goal_of(at(e))), +i: P(e, 0n, w), +en: {U32.is_lt(M.rounded((p + gain : U32)), full) == b : Bool}) ->
    Ran(~E, ~P, ~at, e, fire, True{}, held, p, gain, full, G.dump(fire, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.heat(b, mk_of(at(e)), held, M.rounded((p + gain : U32)), full, turn, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), w))):
  match b:
    case True{}:
      Inr{Inl{({==}, (en, dump_is(~E, ~P, ~at, ~valves, ~pass, fire, e, held, 0n, M.lower(M.rounded((p + gain : U32)), G.whole_of(mk_of(at(e)))), c, G.Moved{G.Craft{mk_of(at(e)), held, M.lower(M.rounded((p + gain : U32)), G.whole_of(mk_of(at(e)))), turn}, w}, ct, fresh_any(~E, ~P, ~at, e, held, M.lower(M.rounded((p + gain : U32)), G.whole_of(mk_of(at(e)))), 0n, turn, w, has, i))))}}
    case False{}:
      +r = {G.heat(False{}, mk_of(at(e)), held, M.rounded((p + gain : U32)), full, turn, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), w) : G.Moved}
      Inr{Inr{({==}, (en, dump_is(~E, ~P, ~at, ~valves, ~pass, fire, e, G.paid(held, G.needs_of(mk_of(at(e)))), G.count_of(mk_of(at(e))), M.lower((M.rounded((p + gain : U32)) - full : U32), G.whole_of(mk_of(at(e)))), c, r,
        Equal.trans(Nat, G.moved_count(r), G.count_of(mk_of(at(e))), 1n+c, moved_is(~E, ~P, ~at, e, G.paid(held, G.needs_of(mk_of(at(e)))), G.count_of(mk_of(at(e))), M.lower((M.rounded((p + gain : U32)) - full : U32), G.whole_of(mk_of(at(e)))), 0n, r, made_all(~E, ~P, ~at, ~valves, ~pass, e, G.paid(held, G.needs_of(mk_of(at(e)))), M.lower((M.rounded((p + gain : U32)) - full : U32), G.whole_of(mk_of(at(e)))), turn, w, c, ct, had, i)), ct),
        loose(~E, ~P, ~at, e, G.paid(held, G.needs_of(mk_of(at(e)))), G.count_of(mk_of(at(e))), M.lower((M.rounded((p + gain : U32)) - full : U32), G.whole_of(mk_of(at(e)))), r, made_all(~E, ~P, ~at, ~valves, ~pass, e, G.paid(held, G.needs_of(mk_of(at(e)))), M.lower((M.rounded((p + gain : U32)) - full : U32), G.whole_of(mk_of(at(e)))), turn, w, c, ct, had, i)))))}}

law update_is:
  for ~E: Data
  for ~P: E -> Nat -> G.Work -> Data
  for ~at: E -> Oven
  for ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w))
  for ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v)
  for ready: Bool
  for +e: E
  for +fire: Bool
  for +c: Nat
  for +ct: {G.count_of(mk_of(at(e))) == 1n+c : Nat}
  for +held: +List<Nat>
  for +p: U32
  for +gain: U32
  for +full: U32
  for +turn: Nat
  for +w: G.Work
  for +has: Has(held, goal_of(at(e)))
  for +had: Has(G.paid(held, G.needs_of(mk_of(at(e)))), goal_of(at(e)))
  for +i: P(e, 0n, w)
  Ran(~E, ~P, ~at, e, fire, ready, held, p, gain, full, G.dump(fire, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), G.cook(ready, mk_of(at(e)), held, p, turn, gain, full, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), w)))

def update_is(E, P, at, valves, pass, ready, e, fire, c, ct, held, p, gain, full, turn, w, has, had, i):
  match ready:
    case False{}:
      Inl{({==}, dump_is(~E, ~P, ~at, ~valves, ~pass, fire, e, held, 0n, p, c, G.Moved{G.Craft{mk_of(at(e)), held, p, turn}, w}, ct, fresh_any(~E, ~P, ~at, e, held, p, 0n, turn, w, has, i)))}
    case True{}:
      heated(~E, ~P, ~at, ~valves, ~pass, U32.is_lt(M.rounded((p + gain : U32)), full), e, fire, c, ct, held, p, gain, full, turn, w, has, had, i, {==})
