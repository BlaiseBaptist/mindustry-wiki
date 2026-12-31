import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoFire.bend as Fi
import ./GenAutoSpot.bend as Sp
import ./GenAutoTally.bend as Ta
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# What a tick counts over all blocks, for the line of one item: AutoCount for any recipe.
# here: the item's line. other: the lines of the other items, a list with 0 at the item's own place. yet: the makers still
# to work, did: those that worked, worth: the goods there are.

type Five is Data:
  Five{here: Nat, other: +List<Nat>, yet: Nat, did: Nat, worth: Nat}

# n: how many items there are from i on.
def others(+q: Ta.Of, +xs: +List<C.Spot>, +item: Nat, +m: Nat, n: Nat, +i: Nat) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+r:
      C.when(Bool.not(Nat.is_eq(i, item)), Ta.sum(q, xs, Ta.InLine{i, m})) <> others(q, xs, item, m, r, 1n+i)

def ones_of(+q: Ta.Of, +x: C.Spot, +item: Nat, +m: Nat, n: Nat, +i: Nat) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+r:
      C.when(Bool.not(Nat.is_eq(i, item)), Ta.val(q, Ta.InLine{i, m}, x)) <> ones_of(q, x, item, m, r, 1n+i)

def items_of(q: Ta.Of) -> Nat:
  M.len(G.needs_of(Ta.mk_of(q)))

def five(+q: Ta.Of, +xs: +List<C.Spot>, +item: Nat, +m: Nat) -> Five:
  Five{Ta.sum(q, xs, Ta.InLine{item, m}), others(q, xs, item, m, items_of(q), 0n), Ta.sum(q, xs, Ta.Yet{}), Ta.sum(q, xs, Ta.Did{}), Ta.sum(q, xs, Ta.Worth{})}

# As val, for one spot.
def ones(+q: Ta.Of, +x: C.Spot, +item: Nat, +m: Nat) -> Five:
  Five{Ta.val(q, Ta.InLine{item, m}, x), ones_of(q, x, item, m, items_of(q), 0n), Ta.val(q, Ta.Yet{}, x), Ta.val(q, Ta.Did{}, x), Ta.val(q, Ta.Worth{}, x)}

def adds(a: +List<Nat>, b: +List<Nat>) -> +List<Nat>:
  match a b:
    case Con{x, r} Con{y, s}:
      Nat.add(x, y) <> adds(r, s)
    case _ _:
      Nil{}

def plus(a: Five, b: Five) -> Five:
  match a b:
    case Five{h, o, y, d, w} Five{h2, o2, y2, d2, w2}:
      Five{Nat.add(h, h2), adds(o, o2), Nat.add(y, y2), Nat.add(d, d2), Nat.add(w, w2)}

def five_is(+h: Nat, +o: +List<Nat>, +y: Nat, +d: Nat, +w: Nat, +h2: Nat, +o2: +List<Nat>, +y2: Nat, +d2: Nat, +w2: Nat, +a: {h == h2 : Nat}, +b: {o == o2 : +List<Nat>}, +c: {y == y2 : Nat}, +e: {d == d2 : Nat}, +f: {w == w2 : Nat}) ->
    {Five{h, o, y, d, w} == Five{h2, o2, y2, d2, w2} : Five}:
  %Equal.sym(Nat, h, h2, a) : {Five{_, o, y, d, w} == Five{h2, o2, y2, d2, w2} : Five}
  %Equal.sym(+List<Nat>, o, o2, b) : {Five{h2, _, y, d, w} == Five{h2, o2, y2, d2, w2} : Five}
  %Equal.sym(Nat, y, y2, c) : {Five{h2, o2, _, d, w} == Five{h2, o2, y2, d2, w2} : Five}
  %Equal.sym(Nat, d, d2, e) : {Five{h2, o2, y2, _, w} == Five{h2, o2, y2, d2, w2} : Five}
  %Equal.sym(Nat, w, w2, f) : {Five{h2, o2, y2, d2, _} == Five{h2, o2, y2, d2, w2} : Five}
  {==}

# ---- One spot changes ----

def cons_is(+a: Nat, +b: Nat, +r: +List<Nat>, +s: +List<Nat>, +e: {a == b : Nat}, +f: {r == s : +List<Nat>}) -> {a <> r == b <> s : +List<Nat>}:
  %Equal.sym(Nat, a, b, e) : {_ <> r == b <> s : +List<Nat>}
  %Equal.sym(+List<Nat>, r, s, f) : {b <> _ == b <> s : +List<Nat>}
  {==}

def when_add(b: Bool, +s: Nat, +x: Nat, +t: Nat, +y: Nat, +e: {Nat.add(s, x) == Nat.add(t, y) : Nat}) -> {Nat.add(C.when(b, s), C.when(b, x)) == Nat.add(C.when(b, t), C.when(b, y)) : Nat}:
  match b:
    case True{}:
      e
    case False{}:
      {==}

def others_set(+q: Ta.Of, +xs: +List<C.Spot>, +j: Nat, +x: C.Spot, +y: C.Spot, +item: Nat, +m: Nat, n: Nat, +i: Nat, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) ->
    {adds(others(q, List.set(&2, C.Spot, xs, j, y), item, m, n, i), ones_of(q, x, item, m, n, i)) == adds(others(q, xs, item, m, n, i), ones_of(q, y, item, m, n, i)) : +List<Nat>}:
  match n:
    case 0n:
      {==}
    case 1n++r:
      +ys = {List.set(&2, C.Spot, xs, j, y) : +List<C.Spot>}
      +b = {Bool.not(Nat.is_eq(i, item)) : Bool}
      +k = {Ta.InLine{i, m} : Ta.Sel}
      cons_is(Nat.add(C.when(b, Ta.sum(q, ys, k)), C.when(b, Ta.val(q, k, x))), Nat.add(C.when(b, Ta.sum(q, xs, k)), C.when(b, Ta.val(q, k, y))),
        adds(others(q, ys, item, m, r, 1n+i), ones_of(q, x, item, m, r, 1n+i)), adds(others(q, xs, item, m, r, 1n+i), ones_of(q, y, item, m, r, 1n+i)),
        when_add(b, Ta.sum(q, ys, k), Ta.val(q, k, x), Ta.sum(q, xs, k), Ta.val(q, k, y), Ta.sum_set(q, xs, j, k, x, y, e)), others_set(q, xs, j, x, y, item, m, r, 1n+i, e))

law five_set:
  for +q: Ta.Of
  for +xs: +List<C.Spot>
  for +j: Nat
  for +x: C.Spot
  for +y: C.Spot
  for +item: Nat
  for +m: Nat
  for +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}
  {plus(five(q, List.set(&2, C.Spot, xs, j, y), item, m), ones(q, x, item, m)) == plus(five(q, xs, item, m), ones(q, y, item, m)) : Five}

def five_set(q, xs, j, x, y, item, m, e):
  +ys = {List.set(&2, C.Spot, xs, j, y) : +List<C.Spot>}
  +n = {items_of(q) : Nat}
  five_is(Nat.add(Ta.sum(q, ys, Ta.InLine{item, m}), Ta.val(q, Ta.InLine{item, m}, x)), adds(others(q, ys, item, m, n, 0n), ones_of(q, x, item, m, n, 0n)), Nat.add(Ta.sum(q, ys, Ta.Yet{}), Ta.val(q, Ta.Yet{}, x)),
    Nat.add(Ta.sum(q, ys, Ta.Did{}), Ta.val(q, Ta.Did{}, x)), Nat.add(Ta.sum(q, ys, Ta.Worth{}), Ta.val(q, Ta.Worth{}, x)),
    Nat.add(Ta.sum(q, xs, Ta.InLine{item, m}), Ta.val(q, Ta.InLine{item, m}, y)), adds(others(q, xs, item, m, n, 0n), ones_of(q, y, item, m, n, 0n)), Nat.add(Ta.sum(q, xs, Ta.Yet{}), Ta.val(q, Ta.Yet{}, y)),
    Nat.add(Ta.sum(q, xs, Ta.Did{}), Ta.val(q, Ta.Did{}, y)), Nat.add(Ta.sum(q, xs, Ta.Worth{}), Ta.val(q, Ta.Worth{}, y)),
    Ta.sum_set(q, xs, j, Ta.InLine{item, m}, x, y, e), others_set(q, xs, j, x, y, item, m, n, 0n, e), Ta.sum_set(q, xs, j, Ta.Yet{}, x, y, e), Ta.sum_set(q, xs, j, Ta.Did{}, x, y, e), Ta.sum_set(q, xs, j, Ta.Worth{}, x, y, e))

# A change that the other items don't see: the lists of ones are the same.
def when_same(b: Bool, +q: Ta.Of, +xs: +List<C.Spot>, +j: Nat, +k: Ta.Sel, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +v: {C.when(b, Ta.val(q, k, x)) == C.when(b, Ta.val(q, k, y)) : Nat}) ->
    {C.when(b, Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k)) == C.when(b, Ta.sum(q, xs, k)) : Nat}:
  match b:
    case True{}:
      Ta.sum_same(q, xs, j, k, x, y, e, v)
    case False{}:
      {==}

def first(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      x

def after(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

law others_same:
  for +q: Ta.Of
  for +xs: +List<C.Spot>
  for +j: Nat
  for +x: C.Spot
  for +y: C.Spot
  for +item: Nat
  for +m: Nat
  for n: Nat
  for +i: Nat
  for +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}
  for +v: {ones_of(q, x, item, m, n, i) == ones_of(q, y, item, m, n, i) : +List<Nat>}
  {others(q, List.set(&2, C.Spot, xs, j, y), item, m, n, i) == others(q, xs, item, m, n, i) : +List<Nat>}

def others_same(q, xs, j, x, y, item, m, n, i, e, v):
  match n:
    case 0n:
      {==}
    case 1n++r:
      +ys = {List.set(&2, C.Spot, xs, j, y) : +List<C.Spot>}
      +b = {Bool.not(Nat.is_eq(i, item)) : Bool}
      +k = {Ta.InLine{i, m} : Ta.Sel}
      cons_is(C.when(b, Ta.sum(q, ys, k)), C.when(b, Ta.sum(q, xs, k)), others(q, ys, item, m, r, 1n+i), others(q, xs, item, m, r, 1n+i),
        when_same(b, q, xs, j, k, x, y, e, Equal.cong(+List<Nat>, Nat, z => first(z), ones_of(q, x, item, m, 1n+r, i), ones_of(q, y, item, m, 1n+r, i), v)),
        others_same(q, xs, j, x, y, item, m, r, 1n+i, e, Equal.cong(+List<Nat>, +List<Nat>, z => after(z), ones_of(q, x, item, m, 1n+r, i), ones_of(q, y, item, m, 1n+r, i), v)))

# ---- If the spot itself counts for n more ----

def here_of(a: Five) -> Nat:
  match a:
    case Five{h, o, y, d, w}:
      h

def more_here(+n: Nat, a: Five) -> Five:
  match a:
    case Five{h, o, y, d, w}:
      Five{Nat.add(h, n), o, y, d, w}

def more_worth(+n: Nat, a: Five) -> Five:
  match a:
    case Five{h, o, y, d, w}:
      Five{h, o, y, d, Nat.add(w, n)}

def sum_more(+q: Ta.Of, +xs: +List<C.Spot>, +j: Nat, +k: Ta.Sel, +x: C.Spot, +y: C.Spot, +n: Nat, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +v: {Ta.val(q, k, y) == Nat.add(n, Ta.val(q, k, x)) : Nat}) ->
    {Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k) == Nat.add(Ta.sum(q, xs, k), n) : Nat}:
  Ta.drop_same(Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k), Nat.add(Ta.sum(q, xs, k), n), Ta.val(q, k, x),
    Equal.trans(Nat, Nat.add(Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k), Ta.val(q, k, x)), Nat.add(Ta.sum(q, xs, k), Ta.val(q, k, y)), Nat.add(Nat.add(Ta.sum(q, xs, k), n), Ta.val(q, k, x)), Ta.sum_set(q, xs, j, k, x, y, e),
      (%Equal.sym(Nat, Ta.val(q, k, y), Nat.add(n, Ta.val(q, k, x)), v) : {Nat.add(Ta.sum(q, xs, k), _) == Nat.add(Nat.add(Ta.sum(q, xs, k), n), Ta.val(q, k, x)) : Nat}
        Equal.sym(Nat, Nat.add(Nat.add(Ta.sum(q, xs, k), n), Ta.val(q, k, x)), Nat.add(Ta.sum(q, xs, k), Nat.add(n, Ta.val(q, k, x))), A.add_assoc(Ta.sum(q, xs, k), n, Ta.val(q, k, x))))))

# ---- One more in a list ----

# There is a place j in it: the maker has room of the needs, and needs something there.
def more_there(held: +List<Nat>, ns: +List<Nat>, j: Nat, +i: Nat, +goal: Nat, +cap: Nat, +h: Sp.Room(held, ns, i, goal, cap), +u: M.Yes(G.needed(G.nth0(ns, j)))) -> {G.nth0(G.more_at(held, j), j) == 1n+G.nth0(held, j) : Nat}:
  match held ns j:
    case Con{+x, +r} Con{+n, +s} 0n:
      {==}
    case Con{+x, +r} Con{+n, +s} 1n++k:
      more_there(r, s, k, 1n+i, goal, cap, M.snd(M.Yes(Nat.is_eq(i, goal) || Nat.is_le(x, Nat.mul(cap, M.ones(Nat.is_le(1n, n))))), Sp.Room(r, s, 1n+i, goal, cap), h), u)
    case Nil{} Nil{} +j:
      Empty.absurd({G.nth0(G.more_at(Nil{}, j), j) == 1n+G.nth0(Nil{}, j) : Nat}, M.clash(u))
    case Nil{} Con{+n, +s} +j:
      Empty.absurd({G.nth0(G.more_at(Nil{}, j), j) == 1n+G.nth0(Nil{}, j) : Nat}, h)
    case Con{+x, +r} Nil{} +j:
      Empty.absurd({G.nth0(G.more_at(x <> r, j), j) == 1n+G.nth0(x <> r, j) : Nat}, h)

def more_else(held: +List<Nat>, j: Nat, i: Nat, +ne: M.No(Nat.is_eq(j, i))) -> {G.nth0(G.more_at(held, j), i) == G.nth0(held, i) : Nat}:
  match held j i:
    case Nil{} +j +i:
      {==}
    case Con{+x, +r} 0n 0n:
      Empty.absurd({1n+x == x : Nat}, A.true_false(ne))
    case Con{+x, +r} 0n 1n++k:
      {==}
    case Con{+x, +r} 1n++k 0n:
      {==}
    case Con{+x, +r} 1n++k 1n++l:
      more_else(r, k, l, ne)

# The goal isn't among the needs, so an item that is needed is another one.
def not_goal(q: Bool, +ns: +List<Nat>, +item: Nat, +goal: Nat, +is0: {Nat.is_eq(item, goal) == q : Bool}, +z: {G.nth0(ns, goal) == 0n : Nat}, +u: M.Yes(G.needed(G.nth0(ns, item)))) -> M.No(q):
  match q:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), M.clash((%z : M.Yes(G.needed(_))
        %A.eq_of_is_eq(item, goal, is0) : M.Yes(G.needed(G.nth0(ns, _)))
        u)))

# ---- An item for a maker ----

# t: what an item counts. m: how fine credit is counted.
def held_more(+m: Nat, +t: Nat, +n: Nat, +r: Nat) -> {Nat.mul(m, Nat.add(Nat.mul(t, 1n+n), r)) == Nat.add(Nat.mul(m, t), Nat.mul(m, Nat.add(Nat.mul(t, n), r))) : Nat}:
  %Equal.sym(Nat, Nat.mul(t, 1n+n), Nat.add(t, Nat.mul(t, n)), A.mul_succ(t, n)) : {Nat.mul(m, Nat.add(_, r)) == Nat.add(Nat.mul(m, t), Nat.mul(m, Nat.add(Nat.mul(t, n), r))) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(t, Nat.mul(t, n)), r), Nat.add(t, Nat.add(Nat.mul(t, n), r)), A.add_assoc(t, Nat.mul(t, n), r)) : {Nat.mul(m, _) == Nat.add(Nat.mul(m, t), Nat.mul(m, Nat.add(Nat.mul(t, n), r))) : Nat}
  A.mul_add(m, t, Nat.add(Nat.mul(t, n), r))

def eq_turn(a: Nat, b: Nat) -> {Nat.is_eq(a, b) == Nat.is_eq(b, a) : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      {==}
    case 1n+x 0n:
      {==}
    case 1n+x 1n+y:
      eq_turn(x, y)

def when_else(b: Bool, +mk: G.Maker, +m: Nat, +held: +List<Nat>, +rest: Nat, +item: Nat, +i: Nat, +is0: {Nat.is_eq(i, item) == b : Bool}) ->
    {C.when(Bool.not(b), Nat.mul(m, Ta.stock(mk, i, held, rest))) == C.when(Bool.not(b), Nat.mul(m, Ta.stock(mk, i, G.more_at(held, item), rest))) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Nat, G.nth0(G.more_at(held, item), i), G.nth0(held, i), more_else(held, item, i, Equal.trans(Bool, Nat.is_eq(item, i), Nat.is_eq(i, item), False{}, eq_turn(item, i), is0))) :
        {Nat.mul(m, Ta.stock(mk, i, held, rest)) == Nat.mul(m, Nat.add(Nat.mul(G.ticks_of(mk), _), Nat.mul(C.need(mk, i), rest))) : Nat}
      {==}

# The other items see nothing of it.
def ones_more(+mk: G.Maker, +short: Nat, +item: Nat, +m: Nat, n: Nat, +i: Nat, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat) ->
    {ones_of(Ta.Of{mk, short}, C.Make{fresh, did, out, g, held, steps, rest}, item, m, n, i) == ones_of(Ta.Of{mk, short}, Fi.more(item, fresh, did, out, g, held, steps, rest), item, m, n, i) : +List<Nat>}:
  match n:
    case 0n:
      {==}
    case 1n++r:
      cons_is(C.when(Bool.not(Nat.is_eq(i, item)), Nat.mul(m, Ta.stock(mk, i, held, rest))), C.when(Bool.not(Nat.is_eq(i, item)), Nat.mul(m, Ta.stock(mk, i, G.more_at(held, item), rest))),
        ones_of(Ta.Of{mk, short}, C.Make{fresh, did, out, g, held, steps, rest}, item, m, r, 1n+i), ones_of(Ta.Of{mk, short}, Fi.more(item, fresh, did, out, g, held, steps, rest), item, m, r, 1n+i),
        when_else(Nat.is_eq(i, item), mk, m, held, rest, item, i, {==}), ones_more(mk, short, item, m, r, 1n+i, fresh, did, out, g, held, steps, rest))

# has: the list has a place for the item (more_there). ne: it isn't the goal (not_goal).
law five_fire:
  for q: Ta.Of
  for +xs: +List<C.Spot>
  for +j: Nat
  for +item: Nat
  for +m: Nat
  for +fresh: Bool
  for +did: Bool
  for +out: Nat
  for +g: Nat
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +has: {G.nth0(G.more_at(held, item), item) == 1n+G.nth0(held, item) : Nat}
  for +ne: M.No(Nat.is_eq(item, G.makes_of(Ta.mk_of(q))))
  for +e: {List.get(&2, C.Spot, xs, j) == Some{C.Make{fresh, did, out, g, held, steps, rest}} : Maybe<&2, C.Spot>}
  {five(q, List.set(&2, C.Spot, xs, j, Fi.more(item, fresh, did, out, g, held, steps, rest)), item, m) == more_here(Nat.mul(m, G.ticks_of(Ta.mk_of(q))), five(q, xs, item, m)) : Five}

def five_fire(q, xs, j, item, m, fresh, did, out, g, held, steps, rest, has, ne, e):
  match q:
    case Ta.Of{+mk, +short}:
      +o = {Ta.Of{mk, short} : Ta.Of}
      +x = {C.Make{fresh, did, out, g, held, steps, rest} : C.Spot}
      +y = {Fi.more(item, fresh, did, out, g, held, steps, rest) : C.Spot}
      +ys = {List.set(&2, C.Spot, xs, j, y) : +List<C.Spot>}
      +n = {M.len(G.needs_of(mk)) : Nat}
      +t = {G.ticks_of(mk) : Nat}
      five_is(Ta.sum(o, ys, Ta.InLine{item, m}), others(o, ys, item, m, n, 0n), Ta.sum(o, ys, Ta.Yet{}), Ta.sum(o, ys, Ta.Did{}), Ta.sum(o, ys, Ta.Worth{}),
        Nat.add(Ta.sum(o, xs, Ta.InLine{item, m}), Nat.mul(m, t)), others(o, xs, item, m, n, 0n), Ta.sum(o, xs, Ta.Yet{}), Ta.sum(o, xs, Ta.Did{}), Ta.sum(o, xs, Ta.Worth{}),
        sum_more(o, xs, j, Ta.InLine{item, m}, x, y, Nat.mul(m, t), e,
          (%Equal.sym(Nat, G.nth0(G.more_at(held, item), item), 1n+G.nth0(held, item), has) : {Nat.mul(m, Nat.add(Nat.mul(t, _), Nat.mul(C.need(mk, item), rest))) == Nat.add(Nat.mul(m, t), Nat.mul(m, Nat.add(Nat.mul(t, G.nth0(held, item)), Nat.mul(C.need(mk, item), rest)))) : Nat}
            held_more(m, t, G.nth0(held, item), Nat.mul(C.need(mk, item), rest)))),
        others_same(o, xs, j, x, y, item, m, n, 0n, e, ones_more(mk, short, item, m, n, 0n, fresh, did, out, g, held, steps, rest)),
        Ta.sum_same(o, xs, j, Ta.Yet{}, x, y, e, {==}), Ta.sum_same(o, xs, j, Ta.Did{}, x, y, e, {==}),
        Ta.sum_same(o, xs, j, Ta.Worth{}, x, y, e,
          (%Equal.sym(Nat, G.nth0(G.more_at(held, item), G.makes_of(mk)), G.nth0(held, G.makes_of(mk)), more_else(held, item, G.makes_of(mk), ne)) :
            {Nat.add(Nat.mul(t, G.nth0(held, G.makes_of(mk))), Nat.mul(G.count_of(mk), steps)) == Nat.add(Nat.mul(t, _), Nat.mul(G.count_of(mk), steps)) : Nat}
            {==})))
