import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenPhaseLag.bend as Lg
import ./GenAutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./Machine.bend as M
import ./Timing.bend as T

# A phase conveyor and its end stay in step (Sp.Ties) when a spot changes.

def get_set(xs: +List<C.Spot>, j: Nat, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) ->
    {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, j, y), j) == Some{y} : Maybe<&2, C.Spot>}:
  match xs j:
    case Nil{} +i:
      Empty.absurd({List.get(&2, C.Spot, Nil{}, i) == Some{y} : Maybe<&2, C.Spot>}, Su.none_no(~C.Spot, x, e))
    case Con{+h, +r} 0n:
      {==}
    case Con{+h, +r} 1n++i:
      get_set(r, i, x, y, e)

def get_other(xs: +List<C.Spot>, j: Nat, b: Nat, +y: C.Spot, +ne: M.No(Nat.is_eq(j, b))) ->
    {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, j, y), b) == List.get(&2, C.Spot, xs, b) : Maybe<&2, C.Spot>}:
  match xs j b:
    case Nil{} +j b:
      {==}
    case Con{+h, +r} 0n 0n:
      Empty.absurd({List.get(&2, C.Spot, y <> r, 0n) == List.get(&2, C.Spot, h <> r, 0n) : Maybe<&2, C.Spot>}, A.true_false(ne))
    case Con{+h, +r} 0n 1n+b:
      {==}
    case Con{+h, +r} 1n+j 0n:
      {==}
    case Con{+h, +r} 1n++j 1n++b:
      get_other(r, j, b, y, ne)

# What the phase conveyors see of a spot.
def told(x: C.Spot) -> C.Spot:
  match x:
    case C.Link{fresh, item, n, odd, had, far}:
      C.Link{fresh, item, n, odd, had, far}
    case C.Tail{fresh, item, n, r, h, from, froms}:
      C.Tail{fresh, item, n, r, h, from, froms}
    case o:
      C.Rest{}

# ---- One spot ----

def tie_seen(x: C.Spot, +zs: +List<C.Spot>, +k: Nat, h: Sp.Tie(zs, k, x)) -> Sp.Tie(zs, k, told(x)):
  match x:
    case C.Make{fresh, did, out, g, coal, steps, rest}:
      Unit{}
    case C.Head{fresh, item, quick, due, c}:
      Unit{}
    case C.Drain{fresh, quick, side, due, s}:
      Unit{}
    case C.Link{fresh, item, n, odd, had, far}:
      h
    case C.Tail{fresh, item, n, r, c, from, froms}:
      h
    case C.Idle{fresh}:
      Unit{}
    case C.Rest{}:
      Unit{}

def seen_tie(x: C.Spot, +zs: +List<C.Spot>, +k: Nat, h: Sp.Tie(zs, k, told(x))) -> Sp.Tie(zs, k, x):
  match x:
    case C.Make{fresh, did, out, g, coal, steps, rest}:
      Unit{}
    case C.Head{fresh, item, quick, due, c}:
      Unit{}
    case C.Drain{fresh, quick, side, due, s}:
      Unit{}
    case C.Link{fresh, item, n, odd, had, far}:
      h
    case C.Tail{fresh, item, n, r, c, from, froms}:
      h
    case C.Idle{fresh}:
      Unit{}
    case C.Rest{}:
      Unit{}

def tie_as(+x: C.Spot, +y: C.Spot, +zs: +List<C.Spot>, +k: Nat, +v: {told(x) == told(y) : C.Spot}, h: Sp.Tie(zs, k, x)) -> Sp.Tie(zs, k, y):
  seen_tie(y, zs, k, (%v : Sp.Tie(zs, k, _)
    tie_seen(x, zs, k, h)))

# ---- The other end ----

def drawn_seen(x: C.Spot, +j: Nat, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, h: Sp.Drawn(j, fresh, item, n, odd, had, Some{x})) -> Sp.Drawn(j, fresh, item, n, odd, had, Some{told(x)}):
  match x:
    case C.Make{a, b, c, d, e, i, k}:
      h
    case C.Head{a, b, c, d, e}:
      h
    case C.Drain{a, b, c, d, e}:
      h
    case C.Link{a, b, c, d, e, f}:
      h
    case C.Tail{a, b, c, d, e, f, fs}:
      h
    case C.Idle{a}:
      h
    case C.Rest{}:
      h

def seen_drawn(x: C.Spot, +j: Nat, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, h: Sp.Drawn(j, fresh, item, n, odd, had, Some{told(x)})) -> Sp.Drawn(j, fresh, item, n, odd, had, Some{x}):
  match x:
    case C.Make{a, b, c, d, e, i, k}:
      h
    case C.Head{a, b, c, d, e}:
      h
    case C.Drain{a, b, c, d, e}:
      h
    case C.Link{a, b, c, d, e, f}:
      h
    case C.Tail{a, b, c, d, e, f, fs}:
      h
    case C.Idle{a}:
      h
    case C.Rest{}:
      h

def pulls_seen(x: C.Spot, +j: Nat, +item: Nat, h: Sp.Pulls(j, item, Some{x})) -> Sp.Pulls(j, item, Some{told(x)}):
  match x:
    case C.Make{a, b, c, d, e, i, k}:
      h
    case C.Head{a, b, c, d, e}:
      h
    case C.Drain{a, b, c, d, e}:
      h
    case C.Link{a, b, c, d, e, f}:
      h
    case C.Tail{a, b, c, d, e, f, fs}:
      h
    case C.Idle{a}:
      h
    case C.Rest{}:
      h

def seen_pulls(x: C.Spot, +j: Nat, +item: Nat, h: Sp.Pulls(j, item, Some{told(x)})) -> Sp.Pulls(j, item, Some{x}):
  match x:
    case C.Make{a, b, c, d, e, i, k}:
      h
    case C.Head{a, b, c, d, e}:
      h
    case C.Drain{a, b, c, d, e}:
      h
    case C.Link{a, b, c, d, e, f}:
      h
    case C.Tail{a, b, c, d, e, f, fs}:
      h
    case C.Idle{a}:
      h
    case C.Rest{}:
      h

# What a link or an end asks of the block k.
type Ask is Data:
  Draw{j: Nat, fresh: Bool, item: Nat, n: Nat, odd: Bool, had: Bool}
  Pull{j: Nat, item: Nat}

def Asks(q: Ask, y: Maybe<&2, C.Spot>) -> Data:
  match q:
    case Draw{+j, +fresh, +item, +n, +odd, +had}:
      Sp.Drawn(j, fresh, item, n, odd, had, y)
    case Pull{+j, +item}:
      Sp.Pulls(j, item, y)

# The spot at i is put in place of another. What is asked of it holds of the new one.
def asks_set(q: Bool, +zs: +List<C.Spot>, +i: Nat, +k: Nat, +x: C.Spot, +y: C.Spot, +a: Ask, +is0: {Nat.is_eq(i, k) == q : Bool}, +get: {List.get(&2, C.Spot, zs, i) == Some{x} : Maybe<&2, C.Spot>},
  to: {Nat.is_eq(i, k) == True{} : Bool} -> Asks(a, Some{x}) -> Asks(a, Some{y}), h: Asks(a, List.get(&2, C.Spot, zs, k))) -> Asks(a, List.get(&2, C.Spot, List.set(&2, C.Spot, zs, i, y), k)):
  match q:
    case False{}:
      %Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, List.set(&2, C.Spot, zs, i, y), k), List.get(&2, C.Spot, zs, k), get_other(zs, i, k, y, is0)) : Asks(a, _)
      h
    case True{}:
      +e = {A.eq_of_is_eq(i, k, is0) : {i == k : Nat}}
      %e : Asks(a, List.get(&2, C.Spot, List.set(&2, C.Spot, zs, i, y), _))
      %Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, List.set(&2, C.Spot, zs, i, y), i), Some{y}, get_set(zs, i, x, y, get)) : Asks(a, _)
      to(is0, (%get : Asks(a, _)
        %Equal.sym(Nat, i, k, e) : Asks(a, List.get(&2, C.Spot, zs, _))
        h))

# What a link asks of its end, new or old, when the end is there with k items.
def Meets(y: Maybe<&2, C.Spot>, +end: Bool, +k: Nat, +r: Nat) -> Data:
  match y:
    case Some{C.Link{+fresh, +it, +n, +odd, +had, +far}}:
      T.Le(Lg.lag_of(Nat.is_lt(n, 10n), Lg.lag(fresh, had, odd, Lg.is_full(k), end)), r)
    case o:
      Empty

# How a spot may change for the others to stay in step.
def Turns(+zs: +List<C.Spot>, x: C.Spot, y: C.Spot) -> Data:
  match x y:
    case C.Link{fresh, +item, n, odd, had, +far} C.Link{fresh2, +item2, n2, odd2, had2, +far2}:
      M.Both({item == item2 : Nat}, {far == far2 : Nat})
    case C.Tail{fresh, +item, n, r, h, +from, +froms} C.Tail{+fresh2, +item2, +n2, +r2, h2, +from2, +from2s}:
      M.Both({item == item2 : Nat}, M.Both({from == from2 : Nat}, Meets(List.get(&2, C.Spot, zs, from), fresh2, n2, r2)))
    case +x +y:
      {told(x) == told(y) : C.Spot}

def Owner(+zs: +List<C.Spot>, q: Ask) -> Data:
  match q:
    case Draw{+j, +fresh, +item, +n, +odd, +had}:
      Sigma<&2, &2, Nat, +far => {List.get(&2, C.Spot, zs, j) == Some{C.Link{fresh, item, n, odd, had, far}} : Maybe<&2, C.Spot>}>
    case Pull{j, item}:
      Unit

def asks_seen(a: Ask, +x: C.Spot, +y: C.Spot, +v: {told(x) == told(y) : C.Spot}, h: Asks(a, Some{x})) -> Asks(a, Some{y}):
  match a:
    case Draw{+j, +fresh, +item, +n, +odd, +had}:
      seen_drawn(y, j, fresh, item, n, odd, had, (%v : Sp.Drawn(j, fresh, item, n, odd, had, Some{_})
        drawn_seen(x, j, fresh, item, n, odd, had, h)))
    case Pull{+j, +item}:
      seen_pulls(y, j, item, (%v : Sp.Pulls(j, item, Some{_})
        pulls_seen(x, j, item, h)))

def draw_end(+zs: +List<C.Spot>, +j: Nat, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +from: Nat, +far: Nat, +end: Bool, +k: Nat, +r: Nat, +e: {from == j : Nat},
  +get: {List.get(&2, C.Spot, zs, j) == Some{C.Link{fresh, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, h: Meets(List.get(&2, C.Spot, zs, from), end, k, r)) -> Meets(Some{C.Link{fresh, item, n, odd, had, far}}, end, k, r):
  %get : Meets(_, end, k, r)
  %e : Meets(List.get(&2, C.Spot, zs, _), end, k, r)
  h

def asks_turn(x: C.Spot, y: C.Spot, a: Ask, +zs: +List<C.Spot>, +t: Turns(zs, x, y), o: Owner(zs, a), h: Asks(a, Some{x})) -> Asks(a, Some{y}):
  match x y a:
    case C.Link{fresh, +item, n, odd, had, +far} C.Link{fresh2, +item2, n2, odd2, had2, +far2} Draw{+j, +f, +it, +m, +od, +ha}:
      h
    case C.Link{fresh, +item, n, odd, had, +far} C.Link{fresh2, +item2, n2, odd2, had2, +far2} Pull{+j, +it}:
      (a, b) = t
      (c, d) = h
      ((%a : {_ == it : Nat}
        c), (%b : {_ == j : Nat}
        d))
    case C.Tail{fresh, +item, n, r, u, +from, +froms} C.Tail{+fresh2, +item2, +n2, +r2, u2, +from2, +from2s} Draw{+j, +f, +it, +m, +od, +ha}:
      (a, b) = t
      (c, d) = b
      (+far, get) = o
      (e, g) = h
      (+i, k) = g
      ((%a : {_ == it : Nat}
        e), ((%c : {_ == j : Nat}
        i), draw_end(zs, j, f, it, m, od, ha, from, far, fresh2, n2, r2, i, get, d)))
    case C.Tail{fresh, +item, n, r, u, +from, +froms} C.Tail{+fresh2, +item2, +n2, +r2, u2, +from2, +from2s} Pull{+j, +it}:
      h
    case C.Make{+x0, +x1, +x2, +x3, +x4, +x7, +x8} +y +a:
      asks_seen(a, C.Make{x0, x1, x2, x3, x4, x7, x8}, y, t, h)
    case C.Head{+x0, +x1, +x2, +x3, +x4} +y +a:
      asks_seen(a, C.Head{x0, x1, x2, x3, x4}, y, t, h)
    case C.Drain{+x0, +x1, +x2, +x3, +x4} +y +a:
      asks_seen(a, C.Drain{x0, x1, x2, x3, x4}, y, t, h)
    case C.Link{+x0, +x1, +x2, +x3, +x4, +x5} C.Make{+y0, +y1, +y2, +y3, +y4, +y7, +y8} +a:
      asks_seen(a, C.Link{x0, x1, x2, x3, x4, x5}, C.Make{y0, y1, y2, y3, y4, y7, y8}, t, h)
    case C.Link{+x0, +x1, +x2, +x3, +x4, +x5} C.Head{+y0, +y1, +y2, +y3, +y4} +a:
      asks_seen(a, C.Link{x0, x1, x2, x3, x4, x5}, C.Head{y0, y1, y2, y3, y4}, t, h)
    case C.Link{+x0, +x1, +x2, +x3, +x4, +x5} C.Drain{+y0, +y1, +y2, +y3, +y4} +a:
      asks_seen(a, C.Link{x0, x1, x2, x3, x4, x5}, C.Drain{y0, y1, y2, y3, y4}, t, h)
    case C.Link{+x0, +x1, +x2, +x3, +x4, +x5} C.Tail{+y0, +y1, +y2, +y3, +y4, +y5, +y5s} +a:
      asks_seen(a, C.Link{x0, x1, x2, x3, x4, x5}, C.Tail{y0, y1, y2, y3, y4, y5, y5s}, t, h)
    case C.Link{+x0, +x1, +x2, +x3, +x4, +x5} C.Idle{+y0} +a:
      asks_seen(a, C.Link{x0, x1, x2, x3, x4, x5}, C.Idle{y0}, t, h)
    case C.Link{+x0, +x1, +x2, +x3, +x4, +x5} C.Rest{} +a:
      asks_seen(a, C.Link{x0, x1, x2, x3, x4, x5}, C.Rest{}, t, h)
    case C.Tail{+x0, +x1, +x2, +x3, +x4, +x5, +x5s} C.Make{+y0, +y1, +y2, +y3, +y4, +y7, +y8} +a:
      asks_seen(a, C.Tail{x0, x1, x2, x3, x4, x5, x5s}, C.Make{y0, y1, y2, y3, y4, y7, y8}, t, h)
    case C.Tail{+x0, +x1, +x2, +x3, +x4, +x5, +x5s} C.Head{+y0, +y1, +y2, +y3, +y4} +a:
      asks_seen(a, C.Tail{x0, x1, x2, x3, x4, x5, x5s}, C.Head{y0, y1, y2, y3, y4}, t, h)
    case C.Tail{+x0, +x1, +x2, +x3, +x4, +x5, +x5s} C.Drain{+y0, +y1, +y2, +y3, +y4} +a:
      asks_seen(a, C.Tail{x0, x1, x2, x3, x4, x5, x5s}, C.Drain{y0, y1, y2, y3, y4}, t, h)
    case C.Tail{+x0, +x1, +x2, +x3, +x4, +x5, +x5s} C.Link{+y0, +y1, +y2, +y3, +y4, +y5} +a:
      asks_seen(a, C.Tail{x0, x1, x2, x3, x4, x5, x5s}, C.Link{y0, y1, y2, y3, y4, y5}, t, h)
    case C.Tail{+x0, +x1, +x2, +x3, +x4, +x5, +x5s} C.Idle{+y0} +a:
      asks_seen(a, C.Tail{x0, x1, x2, x3, x4, x5, x5s}, C.Idle{y0}, t, h)
    case C.Tail{+x0, +x1, +x2, +x3, +x4, +x5, +x5s} C.Rest{} +a:
      asks_seen(a, C.Tail{x0, x1, x2, x3, x4, x5, x5s}, C.Rest{}, t, h)
    case C.Idle{+x0} +y +a:
      asks_seen(a, C.Idle{x0}, y, t, h)
    case C.Rest{} +y +a:
      asks_seen(a, C.Rest{}, y, t, h)

# ---- The rest of a list from its place k on ----

def From(k: Nat, zs: +List<C.Spot>, +xs: +List<C.Spot>) -> Data:
  match k zs:
    case 0n +zs:
      {zs == xs : +List<C.Spot>}
    case 1n+k Nil{}:
      Empty
    case 1n+k Con{x, r}:
      From(k, r, xs)

def from_head(zs: +List<C.Spot>, k: Nat, +x: C.Spot, +r: +List<C.Spot>, h: From(k, zs, x <> r)) -> {List.get(&2, C.Spot, zs, k) == Some{x} : Maybe<&2, C.Spot>}:
  match zs k:
    case +zs 0n:
      %Equal.sym(+List<C.Spot>, zs, x <> r, h) : {List.get(&2, C.Spot, _, 0n) == Some{x} : Maybe<&2, C.Spot>}
      {==}
    case Nil{} 1n+k:
      Empty.absurd({List.get(&2, C.Spot, Nil{}, 1n+k) == Some{x} : Maybe<&2, C.Spot>}, h)
    case Con{+y, +t} 1n++k:
      from_head(t, k, x, r, h)

def from_tail(zs: +List<C.Spot>, k: Nat, +x: C.Spot, +r: +List<C.Spot>, h: From(k, zs, x <> r)) -> From(1n+k, zs, r):
  match zs k:
    case +zs 0n:
      %Equal.sym(+List<C.Spot>, zs, x <> r, h) : From(1n, _, r)
      {==}
    case Nil{} 1n+k:
      h
    case Con{+y, +t} 1n++k:
      from_tail(t, k, x, r, h)

# ---- All of them ----

def tie_to(x: C.Spot, +zs: +List<C.Spot>, +k: Nat, +i: Nat, +a: C.Spot, +b: C.Spot, +get: {List.get(&2, C.Spot, zs, i) == Some{a} : Maybe<&2, C.Spot>}, +t: Turns(zs, a, b),
  +here: {List.get(&2, C.Spot, zs, k) == Some{x} : Maybe<&2, C.Spot>}, h: Sp.Tie(zs, k, x)) -> Sp.Tie(List.set(&2, C.Spot, zs, i, b), k, x):
  match x:
    case C.Link{+fresh, +item, +n, +odd, +had, +far}:
      asks_set(Nat.is_eq(i, far), zs, i, far, a, b, Draw{k, fresh, item, n, odd, had}, {==}, get, q => u => asks_turn(a, b, Draw{k, fresh, item, n, odd, had}, zs, t, (far, here), u), h)
    case C.Tail{+fresh, +item, +n, +r, +c, +from, +froms}:
      asks_set(Nat.is_eq(i, from), zs, i, from, a, b, Pull{k, item}, {==}, get, q => u => asks_turn(a, b, Pull{k, item}, zs, t, Unit{}, u), h)
    case C.Make{a0, a1, a2, a3, a4, a7, a8}:
      Unit{}
    case C.Head{a0, a1, a2, a3, a4}:
      Unit{}
    case C.Drain{a0, a1, a2, a3, a4}:
      Unit{}
    case C.Idle{a0}:
      Unit{}
    case C.Rest{}:
      Unit{}

# Block i turns from a to b, for all that ask of it.
def ties_to(xs: +List<C.Spot>, +zs: +List<C.Spot>, +k: Nat, +i: Nat, +a: C.Spot, +b: C.Spot, +get: {List.get(&2, C.Spot, zs, i) == Some{a} : Maybe<&2, C.Spot>}, +t: Turns(zs, a, b), +fr: From(k, zs, xs), h: Sp.Ties(xs, zs, k)) -> Sp.Ties(xs, List.set(&2, C.Spot, zs, i, b), k):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (u, v) = h
      (tie_to(x, zs, k, i, a, b, get, t, from_head(zs, k, x, r, fr), u), ties_to(r, zs, 1n+k, i, a, b, get, t, from_tail(zs, k, x, r, fr), v))

# And for itself.
def ties_put(xs: +List<C.Spot>, i: Nat, +zs: +List<C.Spot>, +k: Nat, +n: Nat, +b: C.Spot, +e: {Nat.add(i, k) == n : Nat}, +own: Sp.Tie(zs, n, b), h: Sp.Ties(xs, zs, k)) -> Sp.Ties(List.set(&2, C.Spot, xs, i, b), zs, k):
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

def ties_get(xs: +List<C.Spot>, j: Nat, +zs: +List<C.Spot>, +k: Nat, +n: Nat, +x: C.Spot, +e: {Nat.add(j, k) == n : Nat}, +get: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, h: Sp.Ties(xs, zs, k)) -> Sp.Tie(zs, n, x):
  match xs j:
    case Nil{} +i:
      Empty.absurd(Sp.Tie(zs, n, x), Su.none_no(~C.Spot, x, get))
    case Con{+y, +r} 0n:
      (u, v) = h
      %e : Sp.Tie(zs, _, x)
      %Su.some_is(~C.Spot, y, x, get) : Sp.Tie(zs, k, _)
      u
    case Con{+y, +r} 1n++i:
      (u, v) = h
      ties_get(r, i, zs, 1n+k, n, x, Equal.trans(Nat, Nat.add(i, 1n+k), 1n+Nat.add(i, k), n, A.add_succ(i, k), e), get, v)

def tie_same(x: C.Spot, +zs: +List<C.Spot>, +k: Nat, +i: Nat, +a: C.Spot, +b: C.Spot, +get: {List.get(&2, C.Spot, zs, i) == Some{a} : Maybe<&2, C.Spot>}, +v: {told(a) == told(b) : C.Spot}, h: Sp.Tie(zs, k, x)) -> Sp.Tie(List.set(&2, C.Spot, zs, i, b), k, x):
  match x:
    case C.Link{+fresh, +item, +n, +odd, +had, +far}:
      asks_set(Nat.is_eq(i, far), zs, i, far, a, b, Draw{k, fresh, item, n, odd, had}, {==}, get, q => u => asks_seen(Draw{k, fresh, item, n, odd, had}, a, b, v, u), h)
    case C.Tail{+fresh, +item, +n, +r, +c, +from, +froms}:
      asks_set(Nat.is_eq(i, from), zs, i, from, a, b, Pull{k, item}, {==}, get, q => u => asks_seen(Pull{k, item}, a, b, v, u), h)
    case C.Make{a0, a1, a2, a3, a4, a7, a8}:
      Unit{}
    case C.Head{a0, a1, a2, a3, a4}:
      Unit{}
    case C.Drain{a0, a1, a2, a3, a4}:
      Unit{}
    case C.Idle{a0}:
      Unit{}
    case C.Rest{}:
      Unit{}

def ties_same_to(xs: +List<C.Spot>, +zs: +List<C.Spot>, +k: Nat, +i: Nat, +a: C.Spot, +b: C.Spot, +get: {List.get(&2, C.Spot, zs, i) == Some{a} : Maybe<&2, C.Spot>}, +v: {told(a) == told(b) : C.Spot}, h: Sp.Ties(xs, zs, k)) -> Sp.Ties(xs, List.set(&2, C.Spot, zs, i, b), k):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (c, d) = h
      (tie_same(x, zs, k, i, a, b, get, v, c), ties_same_to(r, zs, 1n+k, i, a, b, get, v, d))

def tie_at(+xs: +List<C.Spot>, +j: Nat, +x: C.Spot, +get: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +h: Sp.Ties(xs, xs, 0n)) -> Sp.Tie(xs, j, x):
  ties_get(xs, j, xs, 0n, j, x, A.add_zero(j), get, h)

# own: what the new spot asks of the others, as they are.
def ties_turn(+xs: +List<C.Spot>, +i: Nat, +a: C.Spot, +b: C.Spot, +get: {List.get(&2, C.Spot, xs, i) == Some{a} : Maybe<&2, C.Spot>}, +t: Turns(xs, a, b), +own: Sp.Tie(List.set(&2, C.Spot, xs, i, b), i, b), +h: Sp.Ties(xs, xs, 0n)) ->
    Sp.Ties(List.set(&2, C.Spot, xs, i, b), List.set(&2, C.Spot, xs, i, b), 0n):
  ties_put(xs, i, List.set(&2, C.Spot, xs, i, b), 0n, i, b, A.add_zero(i), own, ties_to(xs, xs, 0n, i, a, b, get, t, {==}, h))

# A change nobody sees.
def ties_same(+xs: +List<C.Spot>, +i: Nat, +a: C.Spot, +b: C.Spot, +get: {List.get(&2, C.Spot, xs, i) == Some{a} : Maybe<&2, C.Spot>}, +v: {told(a) == told(b) : C.Spot}, +h: Sp.Ties(xs, xs, 0n)) ->
    Sp.Ties(List.set(&2, C.Spot, xs, i, b), List.set(&2, C.Spot, xs, i, b), 0n):
  +u = {ties_same_to(xs, xs, 0n, i, a, b, get, v, h) : Sp.Ties(xs, List.set(&2, C.Spot, xs, i, b), 0n)}
  ties_put(xs, i, List.set(&2, C.Spot, xs, i, b), 0n, i, b, A.add_zero(i), tie_as(a, b, List.set(&2, C.Spot, xs, i, b), i, v, ties_get(xs, i, List.set(&2, C.Spot, xs, i, b), 0n, i, a, A.add_zero(i), get, u)), u)
