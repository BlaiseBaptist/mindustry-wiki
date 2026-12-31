import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# A maker looks for a neighbour that takes what it made, from its turn on and
# round again. In every order of the neighbours it finds one of those that take
# it, if there is one. For any print.

# ---- What every neighbour says ----

# Block `to` takes the item from side dir. No other neighbour takes anything.
def Says(b: Bool, +dir: Game.Rot, +item: Nat, +side: Game.Rot, x: Maybe<&2, Nat>) -> Data:
  match b:
    case True{}:
      M.Both({side == dir : Game.Rot}, {x == Some{item} : Maybe<&2, Nat>})
    case False{}:
      {x == None{} : Maybe<&2, Nat>}

def Told(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, w: B.Way) -> Data:
  match w:
    case B.Way{+k, +side}:
      Says(Nat.is_eq(k, to), dir, item, side, G.wants(parts, cells, f, o, B.Way{k, side}))

def Every(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, ws: +List<B.Way>) -> Data:
  match ws:
    case Nil{}:
      Unit
    case Con{w, r}:
      M.Both(Told(parts, cells, f, o, to, dir, item, w), Every(parts, cells, f, o, to, dir, item, r))

def May(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, w: Maybe<&2, B.Way>) -> Data:
  match w:
    case None{}:
      Unit
    case Some{x}:
      Told(parts, cells, f, o, to, dir, item, x)

def every_nth(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, ws: +List<B.Way>, n: Nat, +a: Every(parts, cells, f, o, to, dir, item, ws)) -> May(parts, cells, f, o, to, dir, item, B.nth(ws, n)):
  match ws n:
    case Nil{} n:
      Unit{}
    case Con{+h, Nil{}} n:
      M.fst(Told(parts, cells, f, o, to, dir, item, h), Unit, a)
    case Con{+h, Con{+x, +r}} 0n:
      M.fst(Told(parts, cells, f, o, to, dir, item, h), Every(parts, cells, f, o, to, dir, item, Con{x, r}), a)
    case Con{+h, Con{+x, +r}} 1n++p:
      every_nth(parts, cells, f, o, to, dir, item, Con{x, r}, p, M.snd(Told(parts, cells, f, o, to, dir, item, h), Every(parts, cells, f, o, to, dir, item, Con{x, r}), a))

def every_drop(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, ws: +List<B.Way>, n: Nat, +a: Every(parts, cells, f, o, to, dir, item, ws)) -> Every(parts, cells, f, o, to, dir, item, B.drop(ws, n)):
  match ws n:
    case Nil{} n:
      Unit{}
    case Con{+h, Nil{}} n:
      Unit{}
    case Con{+h, Con{+x, +r}} 0n:
      M.snd(Told(parts, cells, f, o, to, dir, item, h), Every(parts, cells, f, o, to, dir, item, Con{x, r}), a)
    case Con{+h, Con{+x, +r}} 1n++p:
      (M.fst(Told(parts, cells, f, o, to, dir, item, h), Every(parts, cells, f, o, to, dir, item, Con{x, r}), a), every_drop(parts, cells, f, o, to, dir, item, Con{x, r}, p, M.snd(Told(parts, cells, f, o, to, dir, item, h), Every(parts, cells, f, o, to, dir, item, Con{x, r}), a)))

def every_cons(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +a: May(parts, cells, f, o, to, dir, item, w), +b: Every(parts, cells, f, o, to, dir, item, ws)) -> Every(parts, cells, f, o, to, dir, item, B.cons_way(w, ws)):
  match w:
    case None{}:
      b
    case Some{+x}:
      (a, b)

# A fact about every neighbour is one in every order.
def every_order(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, codes: +List<Nat>, +ws: +List<B.Way>, +a: Every(parts, cells, f, o, to, dir, item, ws)) -> Every(parts, cells, f, o, to, dir, item, B.permute(codes, ws)):
  match codes:
    case Nil{}:
      a
    case Con{+c, +cs}:
      every_cons(parts, cells, f, o, to, dir, item, B.nth(ws, c), B.permute(cs, B.drop(ws, c)), every_nth(parts, cells, f, o, to, dir, item, ws, c, a), every_order(parts, cells, f, o, to, dir, item, cs, B.drop(ws, c), every_drop(parts, cells, f, o, to, dir, item, ws, c, a)))

# ---- One that is there ----

def to_of(w: B.Way) -> Nat:
  match w:
    case B.Way{to, dir}:
      to

def has(ws: +List<B.Way>, +i: Nat) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{w, r}:
      Nat.is_eq(to_of(w), i) || has(r, i)

def is_to(w: Maybe<&2, B.Way>, +i: Nat) -> Bool:
  match w:
    case None{}:
      False{}
    case Some{x}:
      Nat.is_eq(to_of(x), i)

def or_right(a: Bool, +b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def or_left(a: Bool, +b: Bool, h: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(h))

def or_turn(b: Bool, a: Bool, +c: Bool, h: M.Yes(b || c)) -> M.Yes(b || (a || c)):
  match b a:
    case True{} a:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      h

def self(a: Bool) -> M.Yes(Bool.not(a || False{}) || (a || False{})):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def self2(a: Bool, b: Bool) -> M.Yes(Bool.not(a || b) || (a || b)):
  match a b:
    case True{} b:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def has_cut.on(c: Bool, e: Bool, b: Bool, +d: Bool, rest: M.Yes(Bool.not(e) || (b || d))) -> M.Yes(Bool.not(c || e) || (b || (c || d))):
  match c e b:
    case True{} e True{}:
      {==}
    case True{} e False{}:
      {==}
    case False{} True{} b:
      rest
    case False{} False{} b:
      {==}

def has_cut(ws: +List<B.Way>, n: Nat, +i: Nat) -> M.Yes(Bool.not(has(ws, i)) || (is_to(B.nth(ws, n), i) || has(B.drop(ws, n), i))):
  match ws n:
    case Nil{} n:
      {==}
    case Con{+w, Nil{}} n:
      self(Nat.is_eq(to_of(w), i))
    case Con{+w, Con{+x, +r}} 0n:
      self2(Nat.is_eq(to_of(w), i), has(Con{x, r}, i))
    case Con{+w, Con{+x, +r}} 1n++p:
      has_cut.on(Nat.is_eq(to_of(w), i), has(Con{x, r}, i), is_to(B.nth(Con{x, r}, p), i), has(B.drop(Con{x, r}, p), i), has_cut(Con{x, r}, p, i))

def imply(a: Bool, +b: Bool, h: M.Yes(Bool.not(a) || b), y: M.Yes(a)) -> M.Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(y))

def same(a: Bool) -> M.Yes(Bool.not(a) || a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def split3(a: Bool, b: Bool, +d: Bool, +v: Bool, h: M.Yes(Bool.not(a) || (b || d)), f: M.Yes(Bool.not(d) || v)) -> M.Yes(Bool.not(a) || (b || v)):
  match a b:
    case False{} b:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      imply(d, v, f, h)

def has_cons(w: Maybe<&2, B.Way>, +vs: +List<B.Way>, +i: Nat) -> {has(B.cons_way(w, vs), i) == (is_to(w, i) || has(vs, i)) : Bool}:
  match w:
    case None{}:
      {==}
    case Some{x}:
      {==}

# It is there in every order.
def has_order(codes: +List<Nat>, +ws: +List<B.Way>, +i: Nat) -> M.Yes(Bool.not(has(ws, i)) || has(B.permute(codes, ws), i)):
  match codes:
    case Nil{}:
      same(has(ws, i))
    case Con{+c, +cs}:
      %Equal.sym(Bool, has(B.cons_way(B.nth(ws, c), B.permute(cs, B.drop(ws, c))), i), is_to(B.nth(ws, c), i) || has(B.permute(cs, B.drop(ws, c)), i), has_cons(B.nth(ws, c), B.permute(cs, B.drop(ws, c)), i)) :
        M.Yes(Bool.not(has(ws, i)) || _)
      split3(has(ws, i), is_to(B.nth(ws, c), i), has(B.drop(ws, c), i), has(B.permute(cs, B.drop(ws, c)), i), has_cut(ws, c, i), has_order(cs, B.drop(ws, c), i))

# ---- The search ----

def nat_eq(a: Nat, b: Nat, e: M.Yes(Nat.is_eq(a, b))) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n++q:
      Empty.absurd({0n == 1n+q : Nat}, M.clash(e))
    case 1n++p 0n:
      Empty.absurd({1n+p == 0n : Nat}, M.clash(e))
    case 1n++p 1n++q:
      Equal.cong(Nat, Nat, x => 1n+x, p, q, nat_eq(p, q, e))

# What the search finds: nothing, or that neighbour.
def Fine(x: Maybe<&2, G.Found>, +to: Nat, +dir: Game.Rot, +item: Nat) -> Data:
  match x:
    case None{}:
      Unit
    case Some{G.Found{k, t, d, i}}:
      M.Both({t == to : Nat}, M.Both({d == dir : Game.Rot}, {i == item : Nat}))

def some(x: Maybe<&2, G.Found>) -> Bool:
  match x:
    case None{}:
      False{}
    case Some{y}:
      True{}

def fine_one(c: Bool, now: Bool, +k: Nat, +side: Game.Rot, +j: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, rest: Unit -> Maybe<&2, G.Found>,
  +e: {Nat.is_eq(k, to) == c : Bool}, +a: Says(c, dir, item, side, G.wants(parts, cells, f, o, B.Way{k, side})), +b: Fine(rest(Unit{}), to, dir, item)) ->
    Fine(G.found(G.due(now, parts, cells, f, o, B.Way{k, side}), B.Way{k, side}, j, rest), to, dir, item):
  match c now:
    case c False{}:
      b
    case True{} True{}:
      (+h, +w) = a
      %Equal.sym(Maybe<&2, Nat>, G.wants(parts, cells, f, o, B.Way{k, side}), Some{item}, w) : Fine(G.found(_, B.Way{k, side}, j, rest), to, dir, item)
      (nat_eq(k, to, e), (h, {==}))
    case False{} True{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(parts, cells, f, o, B.Way{k, side}), None{}, a) : Fine(G.found(_, B.Way{k, side}, j, rest), to, dir, item)
      b

def seek_fine(ws: +List<B.Way>, +j: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, +a: Every(parts, cells, f, o, to, dir, item, ws)) ->
    Fine(G.seek(ws, j, turn, late, parts, cells, f, o), to, dir, item):
  match ws:
    case Nil{}:
      Unit{}
    case Con{B.Way{+k, +side}, +r}:
      fine_one(Nat.is_eq(k, to), Bool.not(Bool.xor(Nat.is_le(turn, j), late)), k, side, j, parts, cells, f, o, to, dir, item, u => G.seek(r, 1n+j, turn, late, parts, cells, f, o), {==},
        M.fst(Told(parts, cells, f, o, to, dir, item, B.Way{k, side}), Every(parts, cells, f, o, to, dir, item, r), a),
        seek_fine(r, 1n+j, turn, late, parts, cells, f, o, to, dir, item, M.snd(Told(parts, cells, f, o, to, dir, item, B.Way{k, side}), Every(parts, cells, f, o, to, dir, item, r), a)))

# One of the two rounds comes to the neighbour.
def some_one(c: Bool, past: Bool, +e: Bool, +k: Nat, +side: Game.Rot, +j: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, rest: Unit -> Maybe<&2, G.Found>, more: Unit -> Maybe<&2, G.Found>,
  +a: Says(c, dir, item, side, G.wants(parts, cells, f, o, B.Way{k, side})), +b: M.Yes(Bool.not(e) || (some(rest(Unit{})) || some(more(Unit{}))))) ->
    M.Yes(Bool.not(c || e) || (some(G.found(G.due(Bool.not(Bool.xor(past, True{})), parts, cells, f, o, B.Way{k, side}), B.Way{k, side}, j, rest)) ||
      some(G.found(G.due(Bool.not(Bool.xor(past, False{})), parts, cells, f, o, B.Way{k, side}), B.Way{k, side}, j, more)))):
  match c past:
    case True{} True{}:
      (h, +w) = a
      %Equal.sym(Maybe<&2, Nat>, G.wants(parts, cells, f, o, B.Way{k, side}), Some{item}, w) : M.Yes(some(G.found(_, B.Way{k, side}, j, rest)) || some(more(Unit{})))
      {==}
    case True{} False{}:
      (h, +w) = a
      %Equal.sym(Maybe<&2, Nat>, G.wants(parts, cells, f, o, B.Way{k, side}), Some{item}, w) : M.Yes(some(rest(Unit{})) || some(G.found(_, B.Way{k, side}, j, more)))
      or_right(some(rest(Unit{})), True{}, {==})
    case False{} True{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(parts, cells, f, o, B.Way{k, side}), None{}, a) : M.Yes(Bool.not(e) || (some(G.found(_, B.Way{k, side}, j, rest)) || some(more(Unit{}))))
      b
    case False{} False{}:
      %Equal.sym(Maybe<&2, Nat>, G.wants(parts, cells, f, o, B.Way{k, side}), None{}, a) : M.Yes(Bool.not(e) || (some(rest(Unit{})) || some(G.found(_, B.Way{k, side}, j, more))))
      b

def seek_some(ws: +List<B.Way>, +j: Nat, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, +a: Every(parts, cells, f, o, to, dir, item, ws)) ->
    M.Yes(Bool.not(has(ws, to)) || (some(G.seek(ws, j, turn, True{}, parts, cells, f, o)) || some(G.seek(ws, j, turn, False{}, parts, cells, f, o)))):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+k, +side}, +r}:
      some_one(Nat.is_eq(k, to), Nat.is_le(turn, j), has(r, to), k, side, j, parts, cells, f, o, to, dir, item,
        u => G.seek(r, 1n+j, turn, True{}, parts, cells, f, o), u => G.seek(r, 1n+j, turn, False{}, parts, cells, f, o),
        M.fst(Told(parts, cells, f, o, to, dir, item, B.Way{k, side}), Every(parts, cells, f, o, to, dir, item, r), a),
        seek_some(r, 1n+j, turn, parts, cells, f, o, to, dir, item, M.snd(Told(parts, cells, f, o, to, dir, item, B.Way{k, side}), Every(parts, cells, f, o, to, dir, item, r), a)))

def Finds(x: Maybe<&2, G.Found>, +to: Nat, +dir: Game.Rot, +item: Nat) -> Data:
  Sigma<&2, &2, Nat, k => {x == Some{G.Found{k, to, dir, item}} : Maybe<&2, G.Found>}>

def found_eq(+k: Nat, +t: Nat, +d: Game.Rot, +i: Nat, +to: Nat, +dir: Game.Rot, +item: Nat, +h: {t == to : Nat}, +h2: {d == dir : Game.Rot}, +h3: {i == item : Nat}) ->
    {Some{G.Found{k, t, d, i}} == Some{G.Found{k, to, dir, item}} : Maybe<&2, G.Found>}:
  %h : {Some{G.Found{k, t, d, i}} == Some{G.Found{k, _, dir, item}} : Maybe<&2, G.Found>}
  %h2 : {Some{G.Found{k, t, d, i}} == Some{G.Found{k, t, _, item}} : Maybe<&2, G.Found>}
  %h3 : {Some{G.Found{k, t, d, i}} == Some{G.Found{k, t, d, _}} : Maybe<&2, G.Found>}
  {==}

def found_is(x: Maybe<&2, G.Found>, +to: Nat, +dir: Game.Rot, +item: Nat, +a: Fine(x, to, dir, item), +b: M.Yes(some(x))) -> Finds(x, to, dir, item):
  match x:
    case None{}:
      Empty.absurd(Finds(None{}, to, dir, item), M.clash(b))
    case Some{G.Found{+k, +t, +d, +i}}:
      (+h, q) = a
      (+h2, +h3) = q
      (k, found_eq(k, t, d, i, to, dir, item, h, h2, h3))

def or_finds(x: Maybe<&2, G.Found>, +ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, +a: Fine(x, to, dir, item),
  +b: Fine(G.seek(ws, 0n, turn, False{}, parts, cells, f, o), to, dir, item), +h: M.Yes(some(x) || some(G.seek(ws, 0n, turn, False{}, parts, cells, f, o)))) ->
    Finds(G.or_early(x, ws, turn, parts, cells, f, o), to, dir, item):
  match x:
    case Some{+y}:
      found_is(Some{y}, to, dir, item, a, {==})
    case None{}:
      found_is(G.seek(ws, 0n, turn, False{}, parts, cells, f, o), to, dir, item, b, h)

def scan_finds.at(+vs: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +to: Nat, +dir: Game.Rot, +item: Nat, +b: Every(parts, cells, f, o, to, dir, item, vs), +g: M.Yes(has(vs, to))) -> Finds(G.scan(vs, turn, parts, cells, f, o), to, dir, item):
  or_finds(G.seek(vs, 0n, turn, True{}, parts, cells, f, o), vs, turn, parts, cells, f, o, to, dir, item, seek_fine(vs, 0n, turn, True{}, parts, cells, f, o, to, dir, item, b), seek_fine(vs, 0n, turn, False{}, parts, cells, f, o, to, dir, item, b),
    imply(has(vs, to), some(G.seek(vs, 0n, turn, True{}, parts, cells, f, o)) || some(G.seek(vs, 0n, turn, False{}, parts, cells, f, o)), seek_some(vs, 0n, turn, parts, cells, f, o, to, dir, item, b), g))

# The search finds the neighbour that takes the item, whatever the order (codes) and the turn.
law scan_finds:
  for +codes: +List<Nat>
  for +ws: +List<B.Way>
  for +turn: Nat
  for +parts: +List<G.Part>
  for +cells: +List<G.Cell>
  for +f: B.From
  for +o: G.Offer
  for +to: Nat
  for +dir: Game.Rot
  for +item: Nat
  for +a: Every(parts, cells, f, o, to, dir, item, ws)
  for +h: M.Yes(has(ws, to))
  Finds(G.scan(B.permute(codes, ws), turn, parts, cells, f, o), to, dir, item)

def scan_finds(codes, ws, turn, parts, cells, f, o, to, dir, item, a, h):
  scan_finds.at(B.permute(codes, ws), turn, parts, cells, f, o, to, dir, item, every_order(parts, cells, f, o, to, dir, item, codes, ws, a), imply(has(ws, to), has(B.permute(codes, ws), to), has_order(codes, ws, to), h))
