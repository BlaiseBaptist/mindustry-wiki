import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Ports.bend as P

# What the luck of a block's neighbour order leaves as it is: the neighbours
# themselves (kept, there), and with them the four sides of a gate or belt (fit_any, side_of).

# ---- Taking the c-th way out of a list ----

def Took(+w: B.Way, m: Maybe<&2, B.Way>, +rest: +List<B.Way>) -> Type:
  match m:
    case None{}:
      Mo.Near(w, rest)
    case Some{+x}:
      {x == w : B.Way} | Mo.Near(w, rest)

def took_later(+w: B.Way, +h: B.Way, m: Maybe<&2, B.Way>, +rest: +List<B.Way>, t: Took(w, m, rest)) -> Took(w, m, Con{h, rest}):
  match m:
    case None{}:
      Inr{t}
    case Some{+x}:
      match t:
        case Inl{e}:
          Inl{e}
        case Inr{n}:
          Inr{Inr{n}}

def took_head(+w: B.Way, +h: B.Way, m: Maybe<&2, B.Way>, +rest: +List<B.Way>, e: {h == w : B.Way}) -> Took(w, m, Con{h, rest}):
  match m:
    case None{}:
      Inl{e}
    case Some{+x}:
      Inr{Inl{e}}

# A way of the list is the one taken or among the others.
def split(+w: B.Way, ws: +List<B.Way>, c: Nat, n: Mo.Near(w, ws)) -> Took(w, B.nth(ws, c), B.drop(ws, c)):
  match ws c:
    case Nil{} c:
      Empty.absurd(Took(w, B.nth(Nil{}, c), B.drop(Nil{}, c)), n)
    case Con{+h, Nil{}} c:
      n
    case Con{+h, Con{+x, +r}} 0n:
      n
    case Con{+h, Con{+x, +r}} 1n++p:
      match n:
        case Inl{e}:
          took_head(w, h, B.nth(Con{x, r}, p), B.drop(Con{x, r}, p), e)
        case Inr{m}:
          took_later(w, h, B.nth(Con{x, r}, p), B.drop(Con{x, r}, p), split(w, Con{x, r}, p, m))

def later_back(+w: B.Way, +h: B.Way, m: Maybe<&2, B.Way>, +rest: +List<B.Way>, +all: +List<B.Way>,
  t: Took(w, m, Con{h, rest}), back: Took(w, m, rest) -> Mo.Near(w, all)) -> Mo.Near(w, Con{h, all}):
  match m:
    case None{}:
      match t:
        case Inl{e}:
          Inl{e}
        case Inr{n}:
          Inr{back(n)}
    case Some{+x}:
      match t:
        case Inl{e}:
          Inr{back(Inl{e})}
        case Inr{Inl{e}}:
          Inl{e}
        case Inr{Inr{n}}:
          Inr{back(Inr{n})}

def merge(+w: B.Way, ws: +List<B.Way>, c: Nat, t: Took(w, B.nth(ws, c), B.drop(ws, c))) -> Mo.Near(w, ws):
  match ws c:
    case Nil{} c:
      t
    case Con{+h, Nil{}} c:
      t
    case Con{+h, Con{+x, +r}} 0n:
      t
    case Con{+h, Con{+x, +r}} 1n++p:
      later_back(w, h, B.nth(Con{x, r}, p), B.drop(Con{x, r}, p), Con{x, r}, t, u => merge(w, Con{x, r}, p, u))

# ---- Any order ----

def put_in(+w: B.Way, m: Maybe<&2, B.Way>, +rest: +List<B.Way>, +all: +List<B.Way>, t: Took(w, m, rest), go: Mo.Near(w, rest) -> Mo.Near(w, all)) ->
    Mo.Near(w, B.cons_way(m, all)):
  match m:
    case None{}:
      go(t)
    case Some{+x}:
      match t:
        case Inl{e}:
          Inl{e}
        case Inr{n}:
          Inr{go(n)}

def take_out(+w: B.Way, m: Maybe<&2, B.Way>, +rest: +List<B.Way>, +all: +List<B.Way>, n: Mo.Near(w, B.cons_way(m, all)), go: Mo.Near(w, all) -> Mo.Near(w, rest)) ->
    Took(w, m, rest):
  match m:
    case None{}:
      go(n)
    case Some{+x}:
      match n:
        case Inl{e}:
          Inl{e}
        case Inr{k}:
          Inr{go(k)}

# A neighbour stays one in every order.
def there(+w: B.Way, cs: +List<Nat>, +ws: +List<B.Way>, n: Mo.Near(w, ws)) -> Mo.Near(w, B.permute(cs, ws)):
  match cs:
    case Nil{}:
      n
    case Con{+c, +r}:
      put_in(w, B.nth(ws, c), B.drop(ws, c), B.permute(r, B.drop(ws, c)), split(w, ws, c, n), k => there(w, r, B.drop(ws, c), k))

# No other comes in.
def kept(+w: B.Way, cs: +List<Nat>, +ws: +List<B.Way>, n: Mo.Near(w, B.permute(cs, ws))) -> Mo.Near(w, ws):
  match cs:
    case Nil{}:
      n
    case Con{+c, +r}:
      merge(w, ws, c, take_out(w, B.nth(ws, c), B.drop(ws, c), B.permute(r, B.drop(ws, c)), n, k => kept(w, r, B.drop(ws, c), k)))

# ---- The four sides ----

# Every way of ws is where f has it.
def Fit(+f: B.Four, ws: +List<B.Way>) -> Data:
  match ws:
    case Nil{}:
      Unit
    case Con{B.Way{+k, +d}, r}:
      M.Both({B.pick4(f, d) == Some{k} : Maybe<&2, Nat>}, Fit(f, r))

def FitOne(+f: B.Four, m: Maybe<&2, B.Way>) -> Data:
  match m:
    case None{}:
      Unit
    case Some{B.Way{+k, +d}}:
      {B.pick4(f, d) == Some{k} : Maybe<&2, Nat>}

def first(-A: Data, -B: Data, p: M.Both(A, B)) -> A:
  (a, b) = p
  a

def second(-A: Data, -B: Data, p: M.Both(A, B)) -> B:
  (a, b) = p
  b

def fit_nth(+f: B.Four, ws: +List<B.Way>, c: Nat, +h: Fit(f, ws)) -> FitOne(f, B.nth(ws, c)):
  match ws c:
    case Nil{} c:
      Unit{}
    case Con{B.Way{+k, +d}, Nil{}} c:
      first({B.pick4(f, d) == Some{k} : Maybe<&2, Nat>}, Fit(f, Nil{}), h)
    case Con{B.Way{+k, +d}, Con{+x, +r}} 0n:
      first({B.pick4(f, d) == Some{k} : Maybe<&2, Nat>}, Fit(f, Con{x, r}), h)
    case Con{B.Way{+k, +d}, Con{+x, +r}} 1n+p:
      fit_nth(f, Con{x, r}, p, second({B.pick4(f, d) == Some{k} : Maybe<&2, Nat>}, Fit(f, Con{x, r}), h))

def fit_drop(+f: B.Four, ws: +List<B.Way>, c: Nat, +h: Fit(f, ws)) -> Fit(f, B.drop(ws, c)):
  match ws c:
    case Nil{} c:
      Unit{}
    case Con{B.Way{+k, +d}, Nil{}} c:
      Unit{}
    case Con{B.Way{+k, +d}, Con{+x, +r}} 0n:
      second({B.pick4(f, d) == Some{k} : Maybe<&2, Nat>}, Fit(f, Con{x, r}), h)
    case Con{B.Way{+k, +d}, Con{+x, +r}} 1n+p:
      (first({B.pick4(f, d) == Some{k} : Maybe<&2, Nat>}, Fit(f, Con{x, r}), h),
        fit_drop(f, Con{x, r}, p, second({B.pick4(f, d) == Some{k} : Maybe<&2, Nat>}, Fit(f, Con{x, r}), h)))

def fit_cons(+f: B.Four, m: Maybe<&2, B.Way>, +ws: +List<B.Way>, a: FitOne(f, m), b: Fit(f, ws)) -> Fit(f, B.cons_way(m, ws)):
  match m:
    case None{}:
      b
    case Some{B.Way{+k, +d}}:
      (a, b)

def fit_any(+f: B.Four, cs: +List<Nat>, +ws: +List<B.Way>, +h: Fit(f, ws)) -> Fit(f, B.permute(cs, ws)):
  match cs:
    case Nil{}:
      h
    case Con{+c, +r}:
      fit_cons(f, B.nth(ws, c), B.permute(r, B.drop(ws, c)), fit_nth(f, ws, c, h), fit_any(f, r, B.drop(ws, c), fit_drop(f, ws, c, h)))

def dir_of(w: B.Way) -> Game.Rot:
  match w:
    case B.Way{k, d}:
      d

def there_next(+k: Nat, +d: Game.Rot, +j: Nat, +e: Game.Rot, +r: +List<B.Way>, n: Mo.Near(B.Way{k, d}, Con{B.Way{j, e}, r}), no: {e == d : Game.Rot} -> Empty) ->
    Mo.Near(B.Way{k, d}, r):
  match n:
    case Inl{q}:
      Empty.absurd(Mo.Near(B.Way{k, d}, r), no(Equal.cong(B.Way, Game.Rot, x => dir_of(x), B.Way{j, e}, B.Way{k, d}, q)))
    case Inr{m}:
      m

def Side(+k: Nat, +d: Game.Rot, +r: +List<B.Way>) -> Type:
  Mo.Near(B.Way{k, d}, r) -> {B.pick4(B.four(r), d) == Some{k} : Maybe<&2, Nat>}

def is_east(d: Game.Rot) -> Bool:
  P.same_rot(d, Game.East{})

def is_north(d: Game.Rot) -> Bool:
  P.same_rot(d, Game.North{})

def is_west(d: Game.Rot) -> Bool:
  P.same_rot(d, Game.West{})

def away_EN(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.North{}, k), Game.East{}) == B.pick4(f, Game.East{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def away_EW(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.West{}, k), Game.East{}) == B.pick4(f, Game.East{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def away_ES(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.South{}, k), Game.East{}) == B.pick4(f, Game.East{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def set_E(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.East{}, k), Game.East{}) == Some{k} : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def away_NE(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.East{}, k), Game.North{}) == B.pick4(f, Game.North{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def away_NW(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.West{}, k), Game.North{}) == B.pick4(f, Game.North{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def away_NS(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.South{}, k), Game.North{}) == B.pick4(f, Game.North{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def set_N(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.North{}, k), Game.North{}) == Some{k} : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def away_WE(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.East{}, k), Game.West{}) == B.pick4(f, Game.West{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def away_WN(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.North{}, k), Game.West{}) == B.pick4(f, Game.West{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def away_WS(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.South{}, k), Game.West{}) == B.pick4(f, Game.West{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def set_W(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.West{}, k), Game.West{}) == Some{k} : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def away_SE(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.East{}, k), Game.South{}) == B.pick4(f, Game.South{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def away_SN(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.North{}, k), Game.South{}) == B.pick4(f, Game.South{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def away_SW(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.West{}, k), Game.South{}) == B.pick4(f, Game.South{}) : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def set_S(f: B.Four, -k: Nat) -> {B.pick4(B.set4(f, Game.South{}, k), Game.South{}) == Some{k} : Maybe<&2, Nat>}:
  match f:
    case B.Four{e, n, w, s}:
      {==}

def side_step(+f: B.Four, +g: B.Four, d: Game.Rot, +k: Nat, +j: Nat, e: Game.Rot, +r: +List<B.Way>, +has: {B.pick4(f, d) == Some{k} : Maybe<&2, Nat>},
  +fit: {B.pick4(f, e) == Some{j} : Maybe<&2, Nat>}, n: Mo.Near(B.Way{k, d}, Con{B.Way{j, e}, r}), +same: {B.four(r) == g : B.Four}, next: Side(k, d, r)) ->
    {B.pick4(B.set4(g, e, j), d) == Some{k} : Maybe<&2, Nat>}:
  match d e:
    case Game.East{} Game.East{}:
      Equal.trans(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.East{}, j), Game.East{}), Some{j}, Some{k}, set_E(g, j),
        Equal.trans(Maybe<&2, Nat>, Some{j}, B.pick4(f, Game.East{}), Some{k}, Equal.sym(Maybe<&2, Nat>, B.pick4(f, Game.East{}), Some{j}, fit), has))
    case Game.East{} Game.North{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.North{}, j), Game.East{}), B.pick4(g, Game.East{}), away_EN(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.East{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.East{}, j, Game.North{}, r, n, q => A.true_false(Equal.cong(Game.Rot, Bool, x => is_north(x), Game.North{}, Game.East{}, q))))
    case Game.East{} Game.West{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.West{}, j), Game.East{}), B.pick4(g, Game.East{}), away_EW(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.East{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.East{}, j, Game.West{}, r, n, q => A.true_false(Equal.cong(Game.Rot, Bool, x => is_west(x), Game.West{}, Game.East{}, q))))
    case Game.East{} Game.South{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.South{}, j), Game.East{}), B.pick4(g, Game.East{}), away_ES(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.East{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.East{}, j, Game.South{}, r, n, q => A.false_true(Equal.cong(Game.Rot, Bool, x => is_east(x), Game.South{}, Game.East{}, q))))
    case Game.North{} Game.East{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.East{}, j), Game.North{}), B.pick4(g, Game.North{}), away_NE(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.North{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.North{}, j, Game.East{}, r, n, q => A.true_false(Equal.cong(Game.Rot, Bool, x => is_east(x), Game.East{}, Game.North{}, q))))
    case Game.North{} Game.North{}:
      Equal.trans(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.North{}, j), Game.North{}), Some{j}, Some{k}, set_N(g, j),
        Equal.trans(Maybe<&2, Nat>, Some{j}, B.pick4(f, Game.North{}), Some{k}, Equal.sym(Maybe<&2, Nat>, B.pick4(f, Game.North{}), Some{j}, fit), has))
    case Game.North{} Game.West{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.West{}, j), Game.North{}), B.pick4(g, Game.North{}), away_NW(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.North{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.North{}, j, Game.West{}, r, n, q => A.true_false(Equal.cong(Game.Rot, Bool, x => is_west(x), Game.West{}, Game.North{}, q))))
    case Game.North{} Game.South{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.South{}, j), Game.North{}), B.pick4(g, Game.North{}), away_NS(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.North{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.North{}, j, Game.South{}, r, n, q => A.false_true(Equal.cong(Game.Rot, Bool, x => is_north(x), Game.South{}, Game.North{}, q))))
    case Game.West{} Game.East{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.East{}, j), Game.West{}), B.pick4(g, Game.West{}), away_WE(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.West{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.West{}, j, Game.East{}, r, n, q => A.true_false(Equal.cong(Game.Rot, Bool, x => is_east(x), Game.East{}, Game.West{}, q))))
    case Game.West{} Game.North{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.North{}, j), Game.West{}), B.pick4(g, Game.West{}), away_WN(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.West{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.West{}, j, Game.North{}, r, n, q => A.true_false(Equal.cong(Game.Rot, Bool, x => is_north(x), Game.North{}, Game.West{}, q))))
    case Game.West{} Game.West{}:
      Equal.trans(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.West{}, j), Game.West{}), Some{j}, Some{k}, set_W(g, j),
        Equal.trans(Maybe<&2, Nat>, Some{j}, B.pick4(f, Game.West{}), Some{k}, Equal.sym(Maybe<&2, Nat>, B.pick4(f, Game.West{}), Some{j}, fit), has))
    case Game.West{} Game.South{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.South{}, j), Game.West{}), B.pick4(g, Game.West{}), away_WS(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.West{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.West{}, j, Game.South{}, r, n, q => A.false_true(Equal.cong(Game.Rot, Bool, x => is_west(x), Game.South{}, Game.West{}, q))))
    case Game.South{} Game.East{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.East{}, j), Game.South{}), B.pick4(g, Game.South{}), away_SE(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.South{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.South{}, j, Game.East{}, r, n, q => A.true_false(Equal.cong(Game.Rot, Bool, x => is_east(x), Game.East{}, Game.South{}, q))))
    case Game.South{} Game.North{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.North{}, j), Game.South{}), B.pick4(g, Game.South{}), away_SN(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.South{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.South{}, j, Game.North{}, r, n, q => A.true_false(Equal.cong(Game.Rot, Bool, x => is_north(x), Game.North{}, Game.South{}, q))))
    case Game.South{} Game.West{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.West{}, j), Game.South{}), B.pick4(g, Game.South{}), away_SW(g, j)) : {_ == Some{k} : Maybe<&2, Nat>}
      %same : {B.pick4(_, Game.South{}) == Some{k} : Maybe<&2, Nat>}
      next(there_next(k, Game.South{}, j, Game.West{}, r, n, q => A.true_false(Equal.cong(Game.Rot, Bool, x => is_west(x), Game.West{}, Game.South{}, q))))
    case Game.South{} Game.South{}:
      Equal.trans(Maybe<&2, Nat>, B.pick4(B.set4(g, Game.South{}, j), Game.South{}), Some{j}, Some{k}, set_S(g, j),
        Equal.trans(Maybe<&2, Nat>, Some{j}, B.pick4(f, Game.South{}), Some{k}, Equal.sym(Maybe<&2, Nat>, B.pick4(f, Game.South{}), Some{j}, fit), has))

# The block on side d, in any order of the neighbours.
def side_of(+f: B.Four, +d: Game.Rot, +k: Nat, ws: +List<B.Way>, +fit: Fit(f, ws), +has: {B.pick4(f, d) == Some{k} : Maybe<&2, Nat>}, n: Mo.Near(B.Way{k, d}, ws)) ->
    {B.pick4(B.four(ws), d) == Some{k} : Maybe<&2, Nat>}:
  match ws:
    case Nil{}:
      Empty.absurd({B.pick4(B.four(Nil{}), d) == Some{k} : Maybe<&2, Nat>}, n)
    case Con{B.Way{+j, +e}, +r}:
      side_step(f, B.four(r), d, k, j, e, r, has, first({B.pick4(f, e) == Some{j} : Maybe<&2, Nat>}, Fit(f, r), fit), n, {==},
        m => side_of(f, d, k, r, second({B.pick4(f, e) == Some{j} : Maybe<&2, Nat>}, Fit(f, r), fit), has, m))

# All four sides.
def four_of(+g: B.Four, +e: Nat, +n: Nat, +w: Nat, +s: Nat, a: {B.pick4(g, Game.East{}) == Some{e} : Maybe<&2, Nat>}, b: {B.pick4(g, Game.North{}) == Some{n} : Maybe<&2, Nat>},
  c: {B.pick4(g, Game.West{}) == Some{w} : Maybe<&2, Nat>}, d: {B.pick4(g, Game.South{}) == Some{s} : Maybe<&2, Nat>}) ->
    {g == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}:
  match g:
    case B.Four{+x, +y, +z, +t}:
      %Equal.sym(Maybe<&2, Nat>, x, Some{e}, a) : {B.Four{_, y, z, t} == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}
      %Equal.sym(Maybe<&2, Nat>, y, Some{n}, b) : {B.Four{Some{e}, _, z, t} == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}
      %Equal.sym(Maybe<&2, Nat>, z, Some{w}, c) : {B.Four{Some{e}, Some{n}, _, t} == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}
      %Equal.sym(Maybe<&2, Nat>, t, Some{s}, d) : {B.Four{Some{e}, Some{n}, Some{w}, _} == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}
      {==}
