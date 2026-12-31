import Base
import ./Arith.bend as A
import ./AutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./Machine.bend as M
import ./Timing.bend as T

# A phase conveyor and its end stay in step (Sp.Ties) when a spot changes.

def get_set(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +y: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}) ->
    {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, y), j) == Some{y} : Maybe<&2, Sp.Spot>}:
  match xs j:
    case Nil{} +i:
      Empty.absurd({List.get(&2, Sp.Spot, Nil{}, i) == Some{y} : Maybe<&2, Sp.Spot>}, Su.none_no(~Sp.Spot, x, e))
    case Con{+h, +r} 0n:
      {==}
    case Con{+h, +r} 1n++i:
      get_set(r, i, x, y, e)

def get_other(xs: +List<Sp.Spot>, j: Nat, b: Nat, +y: Sp.Spot, +ne: M.No(Nat.is_eq(j, b))) ->
    {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, y), b) == List.get(&2, Sp.Spot, xs, b) : Maybe<&2, Sp.Spot>}:
  match xs j b:
    case Nil{} +j b:
      {==}
    case Con{+h, +r} 0n 0n:
      Empty.absurd({List.get(&2, Sp.Spot, y <> r, 0n) == List.get(&2, Sp.Spot, h <> r, 0n) : Maybe<&2, Sp.Spot>}, A.true_false(ne))
    case Con{+h, +r} 0n 1n+b:
      {==}
    case Con{+h, +r} 1n+j 0n:
      {==}
    case Con{+h, +r} 1n++j 1n++b:
      get_other(r, j, b, y, ne)

# What the phase conveyors see of a spot.
def told(x: Sp.Spot) -> Sp.Spot:
  match x:
    case Sp.Link{fresh, item, n, odd, had, far}:
      Sp.Link{fresh, item, n, odd, had, far}
    case Sp.Tail{fresh, item, n, r, h, from}:
      Sp.Tail{fresh, item, n, r, h, from}
    case o:
      Sp.Rest{}

# ---- One spot ----

def tie_seen(x: Sp.Spot, +zs: +List<Sp.Spot>, +k: Nat, h: Sp.Tie(zs, k, x)) -> Sp.Tie(zs, k, told(x)):
  match x:
    case Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      Unit{}
    case Sp.Head{fresh, item, quick, due, c}:
      Unit{}
    case Sp.Drain{fresh, quick, side, due, s}:
      Unit{}
    case Sp.Link{fresh, item, n, odd, had, far}:
      h
    case Sp.Tail{fresh, item, n, r, c, from}:
      h
    case Sp.Idle{fresh}:
      Unit{}
    case Sp.Rest{}:
      Unit{}

def seen_tie(x: Sp.Spot, +zs: +List<Sp.Spot>, +k: Nat, h: Sp.Tie(zs, k, told(x))) -> Sp.Tie(zs, k, x):
  match x:
    case Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      Unit{}
    case Sp.Head{fresh, item, quick, due, c}:
      Unit{}
    case Sp.Drain{fresh, quick, side, due, s}:
      Unit{}
    case Sp.Link{fresh, item, n, odd, had, far}:
      h
    case Sp.Tail{fresh, item, n, r, c, from}:
      h
    case Sp.Idle{fresh}:
      Unit{}
    case Sp.Rest{}:
      Unit{}

def tie_as(+x: Sp.Spot, +y: Sp.Spot, +zs: +List<Sp.Spot>, +k: Nat, +v: {told(x) == told(y) : Sp.Spot}, h: Sp.Tie(zs, k, x)) -> Sp.Tie(zs, k, y):
  seen_tie(y, zs, k, (%v : Sp.Tie(zs, k, _)
    tie_seen(x, zs, k, h)))

# ---- The other end ----

def drawn_seen(x: Sp.Spot, +j: Nat, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, h: Sp.Drawn(j, fresh, item, n, odd, had, Some{x})) -> Sp.Drawn(j, fresh, item, n, odd, had, Some{told(x)}):
  match x:
    case Sp.Melt{a, b, c, d, e, f, g, i, k}:
      h
    case Sp.Head{a, b, c, d, e}:
      h
    case Sp.Drain{a, b, c, d, e}:
      h
    case Sp.Link{a, b, c, d, e, f}:
      h
    case Sp.Tail{a, b, c, d, e, f}:
      h
    case Sp.Idle{a}:
      h
    case Sp.Rest{}:
      h

def seen_drawn(x: Sp.Spot, +j: Nat, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, h: Sp.Drawn(j, fresh, item, n, odd, had, Some{told(x)})) -> Sp.Drawn(j, fresh, item, n, odd, had, Some{x}):
  match x:
    case Sp.Melt{a, b, c, d, e, f, g, i, k}:
      h
    case Sp.Head{a, b, c, d, e}:
      h
    case Sp.Drain{a, b, c, d, e}:
      h
    case Sp.Link{a, b, c, d, e, f}:
      h
    case Sp.Tail{a, b, c, d, e, f}:
      h
    case Sp.Idle{a}:
      h
    case Sp.Rest{}:
      h

def pulls_seen(x: Sp.Spot, +j: Nat, +item: M.Item, h: Sp.Pulls(j, item, Some{x})) -> Sp.Pulls(j, item, Some{told(x)}):
  match x:
    case Sp.Melt{a, b, c, d, e, f, g, i, k}:
      h
    case Sp.Head{a, b, c, d, e}:
      h
    case Sp.Drain{a, b, c, d, e}:
      h
    case Sp.Link{a, b, c, d, e, f}:
      h
    case Sp.Tail{a, b, c, d, e, f}:
      h
    case Sp.Idle{a}:
      h
    case Sp.Rest{}:
      h

def seen_pulls(x: Sp.Spot, +j: Nat, +item: M.Item, h: Sp.Pulls(j, item, Some{told(x)})) -> Sp.Pulls(j, item, Some{x}):
  match x:
    case Sp.Melt{a, b, c, d, e, f, g, i, k}:
      h
    case Sp.Head{a, b, c, d, e}:
      h
    case Sp.Drain{a, b, c, d, e}:
      h
    case Sp.Link{a, b, c, d, e, f}:
      h
    case Sp.Tail{a, b, c, d, e, f}:
      h
    case Sp.Idle{a}:
      h
    case Sp.Rest{}:
      h

# What a link or an end asks of the block k.
type Ask is Data:
  Draw{j: Nat, fresh: Bool, item: M.Item, n: Nat, odd: Bool, had: Bool}
  Pull{j: Nat, item: M.Item}

def Asks(q: Ask, y: Maybe<&2, Sp.Spot>) -> Data:
  match q:
    case Draw{+j, +fresh, +item, +n, +odd, +had}:
      Sp.Drawn(j, fresh, item, n, odd, had, y)
    case Pull{+j, +item}:
      Sp.Pulls(j, item, y)

# The spot at i is put in place of another. What is asked of it holds of the new one.
def asks_set(q: Bool, +zs: +List<Sp.Spot>, +i: Nat, +k: Nat, +x: Sp.Spot, +y: Sp.Spot, +a: Ask, +is0: {Nat.is_eq(i, k) == q : Bool}, +get: {List.get(&2, Sp.Spot, zs, i) == Some{x} : Maybe<&2, Sp.Spot>},
  to: {Nat.is_eq(i, k) == True{} : Bool} -> Asks(a, Some{x}) -> Asks(a, Some{y}), h: Asks(a, List.get(&2, Sp.Spot, zs, k))) -> Asks(a, List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, zs, i, y), k)):
  match q:
    case False{}:
      %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, zs, i, y), k), List.get(&2, Sp.Spot, zs, k), get_other(zs, i, k, y, is0)) : Asks(a, _)
      h
    case True{}:
      +e = {A.eq_of_is_eq(i, k, is0) : {i == k : Nat}}
      %e : Asks(a, List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, zs, i, y), _))
      %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, zs, i, y), i), Some{y}, get_set(zs, i, x, y, get)) : Asks(a, _)
      to(is0, (%get : Asks(a, _)
        %Equal.sym(Nat, i, k, e) : Asks(a, List.get(&2, Sp.Spot, zs, _))
        h))

# What a link asks of its end, new or old, when the end is there with k items.
def Meets(y: Maybe<&2, Sp.Spot>, +end: Bool, +k: Nat, +r: Nat) -> Data:
  match y:
    case Some{Sp.Link{+fresh, +it, +n, +odd, +had, +far}}:
      T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(fresh, had, odd, Sp.is_full(k), end)), r)
    case o:
      Empty

# How a spot may change for the others to stay in step.
def Turns(+zs: +List<Sp.Spot>, x: Sp.Spot, y: Sp.Spot) -> Data:
  match x y:
    case Sp.Link{fresh, +item, n, odd, had, +far} Sp.Link{fresh2, +item2, n2, odd2, had2, +far2}:
      M.Both({item == item2 : M.Item}, {far == far2 : Nat})
    case Sp.Tail{fresh, +item, n, r, h, +from} Sp.Tail{+fresh2, +item2, +n2, +r2, h2, +from2}:
      M.Both({item == item2 : M.Item}, M.Both({from == from2 : Nat}, Meets(List.get(&2, Sp.Spot, zs, from), fresh2, n2, r2)))
    case +x +y:
      {told(x) == told(y) : Sp.Spot}

def Owner(+zs: +List<Sp.Spot>, q: Ask) -> Data:
  match q:
    case Draw{+j, +fresh, +item, +n, +odd, +had}:
      Sigma<&2, &2, Nat, +far => {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{fresh, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}>
    case Pull{j, item}:
      Unit

def asks_seen(a: Ask, +x: Sp.Spot, +y: Sp.Spot, +v: {told(x) == told(y) : Sp.Spot}, h: Asks(a, Some{x})) -> Asks(a, Some{y}):
  match a:
    case Draw{+j, +fresh, +item, +n, +odd, +had}:
      seen_drawn(y, j, fresh, item, n, odd, had, (%v : Sp.Drawn(j, fresh, item, n, odd, had, Some{_})
        drawn_seen(x, j, fresh, item, n, odd, had, h)))
    case Pull{+j, +item}:
      seen_pulls(y, j, item, (%v : Sp.Pulls(j, item, Some{_})
        pulls_seen(x, j, item, h)))

def draw_end(+zs: +List<Sp.Spot>, +j: Nat, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +from: Nat, +far: Nat, +end: Bool, +k: Nat, +r: Nat, +e: {from == j : Nat},
  +get: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Link{fresh, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}, h: Meets(List.get(&2, Sp.Spot, zs, from), end, k, r)) -> Meets(Some{Sp.Link{fresh, item, n, odd, had, far}}, end, k, r):
  %get : Meets(_, end, k, r)
  %e : Meets(List.get(&2, Sp.Spot, zs, _), end, k, r)
  h

def asks_turn(x: Sp.Spot, y: Sp.Spot, a: Ask, +zs: +List<Sp.Spot>, +t: Turns(zs, x, y), o: Owner(zs, a), h: Asks(a, Some{x})) -> Asks(a, Some{y}):
  match x y a:
    case Sp.Link{fresh, +item, n, odd, had, +far} Sp.Link{fresh2, +item2, n2, odd2, had2, +far2} Draw{+j, +f, +it, +m, +od, +ha}:
      h
    case Sp.Link{fresh, +item, n, odd, had, +far} Sp.Link{fresh2, +item2, n2, odd2, had2, +far2} Pull{+j, +it}:
      (a, b) = t
      (c, d) = h
      ((%a : {_ == it : M.Item}
        c), (%b : {_ == j : Nat}
        d))
    case Sp.Tail{fresh, +item, n, r, u, +from} Sp.Tail{+fresh2, +item2, +n2, +r2, u2, +from2} Draw{+j, +f, +it, +m, +od, +ha}:
      (a, b) = t
      (c, d) = b
      (+far, get) = o
      (e, g) = h
      (+i, k) = g
      ((%a : {_ == it : M.Item}
        e), ((%c : {_ == j : Nat}
        i), draw_end(zs, j, f, it, m, od, ha, from, far, fresh2, n2, r2, i, get, d)))
    case Sp.Tail{fresh, +item, n, r, u, +from} Sp.Tail{+fresh2, +item2, +n2, +r2, u2, +from2} Pull{+j, +it}:
      h
    case Sp.Melt{+x0, +x1, +x2, +x3, +x4, +x5, +x6, +x7, +x8} +y +a:
      asks_seen(a, Sp.Melt{x0, x1, x2, x3, x4, x5, x6, x7, x8}, y, t, h)
    case Sp.Head{+x0, +x1, +x2, +x3, +x4} +y +a:
      asks_seen(a, Sp.Head{x0, x1, x2, x3, x4}, y, t, h)
    case Sp.Drain{+x0, +x1, +x2, +x3, +x4} +y +a:
      asks_seen(a, Sp.Drain{x0, x1, x2, x3, x4}, y, t, h)
    case Sp.Link{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Melt{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7, +y8} +a:
      asks_seen(a, Sp.Link{x0, x1, x2, x3, x4, x5}, Sp.Melt{y0, y1, y2, y3, y4, y5, y6, y7, y8}, t, h)
    case Sp.Link{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Head{+y0, +y1, +y2, +y3, +y4} +a:
      asks_seen(a, Sp.Link{x0, x1, x2, x3, x4, x5}, Sp.Head{y0, y1, y2, y3, y4}, t, h)
    case Sp.Link{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Drain{+y0, +y1, +y2, +y3, +y4} +a:
      asks_seen(a, Sp.Link{x0, x1, x2, x3, x4, x5}, Sp.Drain{y0, y1, y2, y3, y4}, t, h)
    case Sp.Link{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Tail{+y0, +y1, +y2, +y3, +y4, +y5} +a:
      asks_seen(a, Sp.Link{x0, x1, x2, x3, x4, x5}, Sp.Tail{y0, y1, y2, y3, y4, y5}, t, h)
    case Sp.Link{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Idle{+y0} +a:
      asks_seen(a, Sp.Link{x0, x1, x2, x3, x4, x5}, Sp.Idle{y0}, t, h)
    case Sp.Link{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Rest{} +a:
      asks_seen(a, Sp.Link{x0, x1, x2, x3, x4, x5}, Sp.Rest{}, t, h)
    case Sp.Tail{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Melt{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7, +y8} +a:
      asks_seen(a, Sp.Tail{x0, x1, x2, x3, x4, x5}, Sp.Melt{y0, y1, y2, y3, y4, y5, y6, y7, y8}, t, h)
    case Sp.Tail{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Head{+y0, +y1, +y2, +y3, +y4} +a:
      asks_seen(a, Sp.Tail{x0, x1, x2, x3, x4, x5}, Sp.Head{y0, y1, y2, y3, y4}, t, h)
    case Sp.Tail{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Drain{+y0, +y1, +y2, +y3, +y4} +a:
      asks_seen(a, Sp.Tail{x0, x1, x2, x3, x4, x5}, Sp.Drain{y0, y1, y2, y3, y4}, t, h)
    case Sp.Tail{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Link{+y0, +y1, +y2, +y3, +y4, +y5} +a:
      asks_seen(a, Sp.Tail{x0, x1, x2, x3, x4, x5}, Sp.Link{y0, y1, y2, y3, y4, y5}, t, h)
    case Sp.Tail{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Idle{+y0} +a:
      asks_seen(a, Sp.Tail{x0, x1, x2, x3, x4, x5}, Sp.Idle{y0}, t, h)
    case Sp.Tail{+x0, +x1, +x2, +x3, +x4, +x5} Sp.Rest{} +a:
      asks_seen(a, Sp.Tail{x0, x1, x2, x3, x4, x5}, Sp.Rest{}, t, h)
    case Sp.Idle{+x0} +y +a:
      asks_seen(a, Sp.Idle{x0}, y, t, h)
    case Sp.Rest{} +y +a:
      asks_seen(a, Sp.Rest{}, y, t, h)

# ---- The rest of a list from its place k on ----

def From(k: Nat, zs: +List<Sp.Spot>, +xs: +List<Sp.Spot>) -> Data:
  match k zs:
    case 0n +zs:
      {zs == xs : +List<Sp.Spot>}
    case 1n+k Nil{}:
      Empty
    case 1n+k Con{x, r}:
      From(k, r, xs)

def from_head(zs: +List<Sp.Spot>, k: Nat, +x: Sp.Spot, +r: +List<Sp.Spot>, h: From(k, zs, x <> r)) -> {List.get(&2, Sp.Spot, zs, k) == Some{x} : Maybe<&2, Sp.Spot>}:
  match zs k:
    case +zs 0n:
      %Equal.sym(+List<Sp.Spot>, zs, x <> r, h) : {List.get(&2, Sp.Spot, _, 0n) == Some{x} : Maybe<&2, Sp.Spot>}
      {==}
    case Nil{} 1n+k:
      Empty.absurd({List.get(&2, Sp.Spot, Nil{}, 1n+k) == Some{x} : Maybe<&2, Sp.Spot>}, h)
    case Con{+y, +t} 1n++k:
      from_head(t, k, x, r, h)

def from_tail(zs: +List<Sp.Spot>, k: Nat, +x: Sp.Spot, +r: +List<Sp.Spot>, h: From(k, zs, x <> r)) -> From(1n+k, zs, r):
  match zs k:
    case +zs 0n:
      %Equal.sym(+List<Sp.Spot>, zs, x <> r, h) : From(1n, _, r)
      {==}
    case Nil{} 1n+k:
      h
    case Con{+y, +t} 1n++k:
      from_tail(t, k, x, r, h)

# ---- All of them ----

def tie_to(x: Sp.Spot, +zs: +List<Sp.Spot>, +k: Nat, +i: Nat, +a: Sp.Spot, +b: Sp.Spot, +get: {List.get(&2, Sp.Spot, zs, i) == Some{a} : Maybe<&2, Sp.Spot>}, +t: Turns(zs, a, b),
  +here: {List.get(&2, Sp.Spot, zs, k) == Some{x} : Maybe<&2, Sp.Spot>}, h: Sp.Tie(zs, k, x)) -> Sp.Tie(List.set(&2, Sp.Spot, zs, i, b), k, x):
  match x:
    case Sp.Link{+fresh, +item, +n, +odd, +had, +far}:
      asks_set(Nat.is_eq(i, far), zs, i, far, a, b, Draw{k, fresh, item, n, odd, had}, {==}, get, q => u => asks_turn(a, b, Draw{k, fresh, item, n, odd, had}, zs, t, (far, here), u), h)
    case Sp.Tail{+fresh, +item, +n, +r, +c, +from}:
      asks_set(Nat.is_eq(i, from), zs, i, from, a, b, Pull{k, item}, {==}, get, q => u => asks_turn(a, b, Pull{k, item}, zs, t, Unit{}, u), h)
    case Sp.Melt{a0, a1, a2, a3, a4, a5, a6, a7, a8}:
      Unit{}
    case Sp.Head{a0, a1, a2, a3, a4}:
      Unit{}
    case Sp.Drain{a0, a1, a2, a3, a4}:
      Unit{}
    case Sp.Idle{a0}:
      Unit{}
    case Sp.Rest{}:
      Unit{}

# Block i turns from a to b, for all that ask of it.
def ties_to(xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +k: Nat, +i: Nat, +a: Sp.Spot, +b: Sp.Spot, +get: {List.get(&2, Sp.Spot, zs, i) == Some{a} : Maybe<&2, Sp.Spot>}, +t: Turns(zs, a, b), +fr: From(k, zs, xs), h: Sp.Ties(xs, zs, k)) -> Sp.Ties(xs, List.set(&2, Sp.Spot, zs, i, b), k):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (u, v) = h
      (tie_to(x, zs, k, i, a, b, get, t, from_head(zs, k, x, r, fr), u), ties_to(r, zs, 1n+k, i, a, b, get, t, from_tail(zs, k, x, r, fr), v))

# And for itself.
def ties_put(xs: +List<Sp.Spot>, i: Nat, +zs: +List<Sp.Spot>, +k: Nat, +n: Nat, +b: Sp.Spot, +e: {Nat.add(i, k) == n : Nat}, +own: Sp.Tie(zs, n, b), h: Sp.Ties(xs, zs, k)) -> Sp.Ties(List.set(&2, Sp.Spot, xs, i, b), zs, k):
  match xs i:
    case Nil{} +i:
      Unit{}
    case Con{+x, +r} 0n:
      (u, v) = h
      ((%Equal.sym(Nat, k, n, e) : Sp.Tie(zs, _, b)
        own), v)
    case Con{+x, +r} 1n++j:
      (u, v) = h
      (u, ties_put(r, j, zs, 1n+k, n, b, Equal.trans(Nat, Nat.add(j, 1n+k), 1n+Nat.add(j, k), n, A.add_succ(j, k), e), own, v))

def ties_get(xs: +List<Sp.Spot>, j: Nat, +zs: +List<Sp.Spot>, +k: Nat, +n: Nat, +x: Sp.Spot, +e: {Nat.add(j, k) == n : Nat}, +get: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, h: Sp.Ties(xs, zs, k)) -> Sp.Tie(zs, n, x):
  match xs j:
    case Nil{} +i:
      Empty.absurd(Sp.Tie(zs, n, x), Su.none_no(~Sp.Spot, x, get))
    case Con{+y, +r} 0n:
      (u, v) = h
      %e : Sp.Tie(zs, _, x)
      %Su.some_is(~Sp.Spot, y, x, get) : Sp.Tie(zs, k, _)
      u
    case Con{+y, +r} 1n++i:
      (u, v) = h
      ties_get(r, i, zs, 1n+k, n, x, Equal.trans(Nat, Nat.add(i, 1n+k), 1n+Nat.add(i, k), n, A.add_succ(i, k), e), get, v)

def tie_same(x: Sp.Spot, +zs: +List<Sp.Spot>, +k: Nat, +i: Nat, +a: Sp.Spot, +b: Sp.Spot, +get: {List.get(&2, Sp.Spot, zs, i) == Some{a} : Maybe<&2, Sp.Spot>}, +v: {told(a) == told(b) : Sp.Spot}, h: Sp.Tie(zs, k, x)) -> Sp.Tie(List.set(&2, Sp.Spot, zs, i, b), k, x):
  match x:
    case Sp.Link{+fresh, +item, +n, +odd, +had, +far}:
      asks_set(Nat.is_eq(i, far), zs, i, far, a, b, Draw{k, fresh, item, n, odd, had}, {==}, get, q => u => asks_seen(Draw{k, fresh, item, n, odd, had}, a, b, v, u), h)
    case Sp.Tail{+fresh, +item, +n, +r, +c, +from}:
      asks_set(Nat.is_eq(i, from), zs, i, from, a, b, Pull{k, item}, {==}, get, q => u => asks_seen(Pull{k, item}, a, b, v, u), h)
    case Sp.Melt{a0, a1, a2, a3, a4, a5, a6, a7, a8}:
      Unit{}
    case Sp.Head{a0, a1, a2, a3, a4}:
      Unit{}
    case Sp.Drain{a0, a1, a2, a3, a4}:
      Unit{}
    case Sp.Idle{a0}:
      Unit{}
    case Sp.Rest{}:
      Unit{}

def ties_same_to(xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +k: Nat, +i: Nat, +a: Sp.Spot, +b: Sp.Spot, +get: {List.get(&2, Sp.Spot, zs, i) == Some{a} : Maybe<&2, Sp.Spot>}, +v: {told(a) == told(b) : Sp.Spot}, h: Sp.Ties(xs, zs, k)) -> Sp.Ties(xs, List.set(&2, Sp.Spot, zs, i, b), k):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (c, d) = h
      (tie_same(x, zs, k, i, a, b, get, v, c), ties_same_to(r, zs, 1n+k, i, a, b, get, v, d))

def tie_at(+xs: +List<Sp.Spot>, +j: Nat, +x: Sp.Spot, +get: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +h: Sp.Ties(xs, xs, 0n)) -> Sp.Tie(xs, j, x):
  ties_get(xs, j, xs, 0n, j, x, A.add_zero(j), get, h)

# own: what the new spot asks of the others, as they are.
def ties_turn(+xs: +List<Sp.Spot>, +i: Nat, +a: Sp.Spot, +b: Sp.Spot, +get: {List.get(&2, Sp.Spot, xs, i) == Some{a} : Maybe<&2, Sp.Spot>}, +t: Turns(xs, a, b), +own: Sp.Tie(List.set(&2, Sp.Spot, xs, i, b), i, b), +h: Sp.Ties(xs, xs, 0n)) ->
    Sp.Ties(List.set(&2, Sp.Spot, xs, i, b), List.set(&2, Sp.Spot, xs, i, b), 0n):
  ties_put(xs, i, List.set(&2, Sp.Spot, xs, i, b), 0n, i, b, A.add_zero(i), own, ties_to(xs, xs, 0n, i, a, b, get, t, {==}, h))

# A change nobody sees.
def ties_same(+xs: +List<Sp.Spot>, +i: Nat, +a: Sp.Spot, +b: Sp.Spot, +get: {List.get(&2, Sp.Spot, xs, i) == Some{a} : Maybe<&2, Sp.Spot>}, +v: {told(a) == told(b) : Sp.Spot}, +h: Sp.Ties(xs, xs, 0n)) ->
    Sp.Ties(List.set(&2, Sp.Spot, xs, i, b), List.set(&2, Sp.Spot, xs, i, b), 0n):
  +u = {ties_same_to(xs, xs, 0n, i, a, b, get, v, h) : Sp.Ties(xs, List.set(&2, Sp.Spot, xs, i, b), 0n)}
  ties_put(xs, i, List.set(&2, Sp.Spot, xs, i, b), 0n, i, b, A.add_zero(i), tie_as(a, b, List.set(&2, Sp.Spot, xs, i, b), i, v, ties_get(xs, i, List.set(&2, Sp.Spot, xs, i, b), 0n, i, a, A.add_zero(i), get, u)), u)
