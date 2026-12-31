import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCheck.bend as V
import ./LastPlace.bend as G
import ./LastSeat.bend as S
import ./Machine.bend as M

# One step of a trail on the strip, put before or behind the rest of it.

# From this stop the trail of item i goes on to its end.
def Srv(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop) -> Type:
  &xs:+List<K.Stop> -> V.Walk(xs, a, i, f, vs)

# The item gets from stop a to stop b: coal and sand that reach a reach b; silicon that leaves from b leaves from a.
def Carry(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +b: K.Stop) -> Type:
  match i:
    case K.Coal{}:
      Srv(K.Coal{}, f, vs, a) -> Srv(K.Coal{}, f, vs, b)
    case K.Sand{}:
      Srv(K.Sand{}, f, vs, a) -> Srv(K.Sand{}, f, vs, b)
    case K.Sil{}:
      Srv(K.Sil{}, f, vs, b) -> Srv(K.Sil{}, f, vs, a)

def longer(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +b: K.Stop, n: V.Next(i, f, vs, a, b), s: Srv(i, f, vs, b)) -> Srv(i, f, vs, a):
  (+xs, w) = s
  (b <> xs, (n, w))

def stay(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop) -> Carry(i, f, vs, a, a):
  match i:
    case K.Coal{}:
      s => s
    case K.Sand{}:
      s => s
    case K.Sil{}:
      s => s

def and_on(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +b: K.Stop, +c: K.Stop, x: Carry(i, f, vs, a, b), y: Carry(i, f, vs, b, c)) -> Carry(i, f, vs, a, c):
  match i:
    case K.Coal{}:
      s => y(x(s))
    case K.Sand{}:
      s => y(x(s))
    case K.Sil{}:
      s => x(y(s))

def hop(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e: Game.Rot, +m: Nat, h: V.Hop(f, vs, i, j, d, n, k, e, m)) -> Carry(i, f, vs, K.At{j, d, n}, K.At{k, e, m}):
  match i:
    case K.Coal{}:
      s => longer(K.Coal{}, f, vs, K.At{k, e, m}, K.At{j, d, n}, h, s)
    case K.Sand{}:
      s => longer(K.Sand{}, f, vs, K.At{k, e, m}, K.At{j, d, n}, h, s)
    case K.Sil{}:
      s => longer(K.Sil{}, f, vs, K.At{j, d, n}, K.At{k, e, m}, h, s)

# ---- What stands on the tiles ----

def look(vs: +List<V.View>, j: Nat) -> Maybe<&2, K.K>:
  match vs j:
    case Nil{} j:
      None{}
    case Con{V.View{k, e, n, w, s}, r} 0n:
      Some{k}
    case Con{v, r} 1n+i:
      look(r, i)

def Is(-vs: +List<V.View>, -j: Nat, -k: K.K) -> Data:
  {look(vs, j) == Some{k} : Maybe<&2, K.K>}

def k_or(m: Maybe<&2, K.K>) -> K.K:
  match m:
    case None{}:
      K.Inert{}
    case Some{k}:
      k

def some_k(+k: K.K, +l: K.K, e: {Some{k} == Some{l} : Maybe<&2, K.K>}) -> {k == l : K.K}:
  Equal.cong(Maybe<&2, K.K>, K.K, k_or, Some{k}, Some{l}, e)

def has_k(m: Maybe<&2, K.K>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{k}:
      True{}

def no_k(-k: K.K, -Z: Type, e: {None{} == Some{k} : Maybe<&2, K.K>}) -> Z:
  S.false_yes(Z, (%e : {has_k(None{}) == has_k(_) : Bool}
    {==}))

# The tile answers as the kind on it.
def asks(vs: +List<V.View>, j: Nat, +k: K.K, +q: K.Q, e: Is(vs, j, k), h: M.Yes(K.ask(q, k))) -> M.Yes(V.tile(vs, j, q)):
  match vs j:
    case Nil{} j:
      no_k(k, M.Yes(V.tile(Nil{}, j, q)), e)
    case Con{V.View{+l, x, n, w, s}, r} 0n:
      (%Equal.sym(K.K, l, k, some_k(l, k, e)) : M.Yes(K.ask(q, _))
        h)
    case Con{v, r} 1n+i:
      asks(r, i, k, q, e, h)

# All tiles of a seat are of kind k.
def Are(js: +List<Nat>, +vs: +List<V.View>, +k: K.K) -> Data:
  match js:
    case Nil{}:
      Unit
    case Con{+j, r}:
      M.Both(Is(vs, j, k), Are(r, vs, k))

def are_at(js: +List<Nat>, +vs: +List<V.View>, +k: K.K, +j: Nat, +a: Are(js, vs, k), +h: G.Yes(G.has_no(js, j))) -> Is(vs, j, k):
  match js:
    case Nil{}:
      S.false_yes(Is(vs, j, k), h)
    case Con{+i, +r}:
      S.either(Nat.is_eq(i, j), G.has_no(r, j), Is(vs, j, k), h, +e => (%S.num_true(i, j, e) : Is(vs, _, k)
        S.fst(Is(vs, i, k), Are(r, vs, k), a)), +e => are_at(r, vs, k, j, S.snd(Is(vs, i, k), Are(r, vs, k), a), e))

# ---- A block that hands an item to a neighbour ----

def back_back(x: Game.Rot) -> {K.back(K.back(x)) == x : Game.Rot}:
  match x:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

# Tile j has k on its side x, and hands the item there.
def near(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e: Game.Rot, +m: Nat, +x: Game.Rot, +p: K.K, +q: K.K, +s: {K.side(f, j, x) == K.By{k} : K.Side}, +t: {K.side(f, k, K.back(x)) == K.By{j} : K.Side},
    +ip: Is(vs, j, p), +iq: Is(vs, k, q), +g: M.Yes(K.ask(K.Give{i, d, n, x}, p)), +h: M.Yes(K.ask(K.Take{x, n, e, m}, q))) -> Carry(i, f, vs, K.At{j, d, n}, K.At{k, e, m}):
  +b = {Equal.sym(Game.Rot, K.back(K.back(x)), x, back_back(x)) : {x == K.back(K.back(x)) : Game.Rot}}
  hop(i, f, vs, j, d, n, k, e, m, Inl{(K.back(x), (t, ((%b : {K.side(f, j, _) == K.By{k} : K.Side}
    s), ((%b : M.Yes(V.tile(vs, j, K.Give{i, d, n, _}))
      asks(vs, j, p, K.Give{i, d, n, x}, ip, g)), (%b : M.Yes(V.tile(vs, k, K.Take{_, n, e, m}))
        asks(vs, k, q, K.Take{x, n, e, m}, iq, h))))))})

# Tile j is a plastanium conveyor and hands its stack to k.
def slide(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +k: Nat, +e: Game.Rot, +x: Game.Rot, +p: K.K, +s: {K.side(f, j, x) == K.By{k} : K.Side}, +t: {K.side(f, k, K.back(x)) == K.By{j} : K.Side}, +ip: Is(vs, j, p), +ht: M.Yes(K.ask(K.Trays{}, p))) ->
    Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, e, 0n}):
  +b = {Equal.sym(Game.Rot, K.back(K.back(x)), x, back_back(x)) : {x == K.back(K.back(x)) : Game.Rot}}
  hop(i, f, vs, j, Game.East{}, 0n, k, e, 0n, Inr{Inl{(K.back(x), (t, ((%b : {K.side(f, j, _) == K.By{k} : K.Side}
    s), ({==}, ({==}, asks(vs, j, p, K.Trays{}, ip, ht))))))}})

def jump(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +k: Nat, +d: Game.Rot, +q: K.K, +ip: Is(vs, j, K.Link{k, d}), +iq: Is(vs, k, q), +h: M.Yes(K.ask(K.Spans{}, q))) -> Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}):
  hop(i, f, vs, j, Game.East{}, 0n, k, Game.East{}, 0n, Inr{Inr{({==}, ({==}, (asks(vs, j, K.Link{k, d}, K.To{k}, ip, S.num_same(k)), asks(vs, k, q, K.Spans{}, iq, h))))}})

# ---- Within a seat: a distributor is four routers ----

# Tile k has j at its side: an item gets from the one router to the other.
def two(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +k: Nat, +x: Game.Rot, +ip: Is(vs, j, K.Hub{}), +iq: Is(vs, k, K.Hub{}), +h: G.Yes(G.mutual(f, x, j, k))) -> Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}):
  +a = {G.is_side(K.side(f, j, x), K.By{k}) : Bool}
  +b = {G.is_side(K.side(f, k, K.back(x)), K.By{j}) : Bool}
  near(i, f, vs, j, Game.East{}, 0n, k, Game.East{}, 0n, x, K.Hub{}, K.Hub{}, S.side_true(K.side(f, j, x), K.By{k}, S.both_l(a, b, h)), S.side_true(K.side(f, k, K.back(x)), K.By{j}, S.both_r(a, b, h)), ip, iq, {==}, {==})

def two_near(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +k: Nat, +ip: Is(vs, j, K.Hub{}), +iq: Is(vs, k, K.Hub{}), +h: G.Yes(G.near_two(f, j, k))) -> Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}):
  S.either(G.mutual(f, Game.East{}, j, k) || G.mutual(f, Game.North{}, j, k), G.mutual(f, Game.West{}, j, k) || G.mutual(f, Game.South{}, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), h,
    +a => S.either(G.mutual(f, Game.East{}, j, k), G.mutual(f, Game.North{}, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), a, +b => two(i, f, vs, j, k, Game.East{}, ip, iq, b), +b => two(i, f, vs, j, k, Game.North{}, ip, iq, b)),
    +a => S.either(G.mutual(f, Game.West{}, j, k), G.mutual(f, Game.South{}, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), a, +b => two(i, f, vs, j, k, Game.West{}, ip, iq, b), +b => two(i, f, vs, j, k, Game.South{}, ip, iq, b)))

def two_over(ms: +List<Nat>, +i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +k: Nat, +ip: Is(vs, j, K.Hub{}), +iq: Is(vs, k, K.Hub{}), +a: Are(ms, vs, K.Hub{}), +h: G.Yes(G.over_two(ms, f, j, k))) -> Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}):
  match ms:
    case Nil{}:
      S.false_yes(Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), h)
    case Con{+m, +r}:
      +im = {S.fst(Is(vs, m, K.Hub{}), Are(r, vs, K.Hub{}), a) : Is(vs, m, K.Hub{})}
      S.either(G.near_two(f, j, m) && G.near_two(f, m, k), G.over_two(r, f, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), h,
        +b => and_on(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{m, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}, two_near(i, f, vs, j, m, ip, im, S.both_l(G.near_two(f, j, m), G.near_two(f, m, k), b)), two_near(i, f, vs, m, k, im, iq, S.both_r(G.near_two(f, j, m), G.near_two(f, m, k), b))),
        +b => two_over(r, i, f, vs, j, k, ip, iq, S.snd(Is(vs, m, K.Hub{}), Are(r, vs, K.Hub{}), a), b))

def path_to(ks: +List<Nat>, +js: +List<Nat>, +f: +List<K.Sides>, +j: Nat, +k: Nat, +h: G.Yes(G.paths_from(ks, js, f, j)), +m: G.Yes(G.has_no(ks, k))) -> G.Yes(Nat.is_eq(j, k) || (G.near_two(f, j, k) || G.over_two(js, f, j, k))):
  match ks:
    case Nil{}:
      S.false_yes(G.Yes(Nat.is_eq(j, k) || (G.near_two(f, j, k) || G.over_two(js, f, j, k))), m)
    case Con{+u, +r}:
      +a = {Nat.is_eq(j, u) || (G.near_two(f, j, u) || G.over_two(js, f, j, u)) : Bool}
      S.either(Nat.is_eq(u, k), G.has_no(r, k), G.Yes(Nat.is_eq(j, k) || (G.near_two(f, j, k) || G.over_two(js, f, j, k))), m,
        +e => (%S.num_true(u, k, e) : G.Yes(Nat.is_eq(j, _) || (G.near_two(f, j, _) || G.over_two(js, f, j, _)))
          S.both_l(a, G.paths_from(r, js, f, j), h)), +e => path_to(r, js, f, j, k, S.both_r(a, G.paths_from(r, js, f, j), h), e))

def path_from(hs: +List<Nat>, +js: +List<Nat>, +f: +List<K.Sides>, +j: Nat, +h: G.Yes(G.paths(hs, js, f)), +m: G.Yes(G.has_no(hs, j))) -> G.Yes(G.paths_from(js, js, f, j)):
  match hs:
    case Nil{}:
      S.false_yes(G.Yes(G.paths_from(js, js, f, j)), m)
    case Con{+u, +r}:
      S.either(Nat.is_eq(u, j), G.has_no(r, j), G.Yes(G.paths_from(js, js, f, j)), m,
        +e => (%S.num_true(u, j, e) : G.Yes(G.paths_from(js, js, f, _))
          S.both_l(G.paths_from(js, js, f, u), G.paths(r, js, f), h)), +e => path_from(r, js, f, j, S.both_r(G.paths_from(js, js, f, u), G.paths(r, js, f), h), e))

# An item gets from each router of a distributor to each other.
def hubs(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +js: +List<Nat>, +j: Nat, +k: Nat, +a: Are(js, vs, K.Hub{}), +h: G.Yes(G.paths(js, js, f)), +mj: G.Yes(G.has_no(js, j)), +mk: G.Yes(G.has_no(js, k))) -> Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}):
  +ip = {are_at(js, vs, K.Hub{}, j, a, mj) : Is(vs, j, K.Hub{})}
  +iq = {are_at(js, vs, K.Hub{}, k, a, mk) : Is(vs, k, K.Hub{})}
  S.either(Nat.is_eq(j, k), G.near_two(f, j, k) || G.over_two(js, f, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), path_to(js, js, f, j, k, path_from(js, js, f, j, h, mj), mk),
    +e => (%S.num_true(j, k, e) : Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{_, Game.East{}, 0n})
      stay(i, f, vs, K.At{j, Game.East{}, 0n})),
    +e => S.either(G.near_two(f, j, k), G.over_two(js, f, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), e, +b => two_near(i, f, vs, j, k, ip, iq, b), +b => two_over(js, i, f, vs, j, k, ip, iq, a, b)))
