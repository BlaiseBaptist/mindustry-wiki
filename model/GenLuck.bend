import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Ports.bend as P

# Neighbours in any order (Blocks.Luck): what does not depend on the order. For
# any print.

# ---- What a permuted list holds ----

def swap_in(+y: B.Way, x: Maybe<&2, B.Way>, +h: B.Way, +d: +List<B.Way>, +t: +List<B.Way>, f: Mo.Near(y, B.cons_way(x, d)) -> Mo.Near(y, t),
  i: Mo.Near(y, B.cons_way(x, Con{h, d}))) -> Mo.Near(y, Con{h, t}):
  match x:
    case None{}:
      match i:
        case Inl{e}:
          Inl{e}
        case Inr{j}:
          Inr{f(j)}
    case Some{+z}:
      match i:
        case Inl{e}:
          Inr{f(Inl{e})}
        case Inr{Inl{e}}:
          Inl{e}
        case Inr{Inr{j}}:
          Inr{f(Inr{j})}

def front_in(+y: B.Way, x: Maybe<&2, B.Way>, +h: B.Way, +d: +List<B.Way>, e: {h == y : B.Way}) -> Mo.Near(y, B.cons_way(x, Con{h, d})):
  match x:
    case None{}:
      Inl{e}
    case Some{z}:
      Inr{Inl{e}}

def put_in(+y: B.Way, x: Maybe<&2, B.Way>, +h: B.Way, +d: +List<B.Way>, i: Mo.Near(y, B.cons_way(x, d))) -> Mo.Near(y, B.cons_way(x, Con{h, d})):
  match x:
    case None{}:
      Inr{i}
    case Some{z}:
      match i:
        case Inl{e}:
          Inl{e}
        case Inr{j}:
          Inr{Inr{j}}

def swap_out(+y: B.Way, x: Maybe<&2, B.Way>, +h: B.Way, +d: +List<B.Way>, +t: +List<B.Way>, f: Mo.Near(y, t) -> Mo.Near(y, B.cons_way(x, d)),
  i: Mo.Near(y, Con{h, t})) -> Mo.Near(y, B.cons_way(x, Con{h, d})):
  match i:
    case Inl{e}:
      front_in(y, x, h, d, e)
    case Inr{j}:
      put_in(y, x, h, d, f(j))

def cut_in(+y: B.Way, r: +List<B.Way>, n: Nat, +h: B.Way, i: Mo.Near(y, B.cons_way(B.nth(Con{h, r}, n), B.drop(Con{h, r}, n)))) -> Mo.Near(y, Con{h, r}):
  match r:
    case Nil{}:
      i
    case Con{+h2, +t}:
      match n:
        case 0n:
          i
        case 1n+(+p):
          swap_in(y, B.nth(Con{h2, t}, p), h, B.drop(Con{h2, t}, p), Con{h2, t}, j => cut_in(y, t, p, h2, j), i)

def cut_out(+y: B.Way, r: +List<B.Way>, n: Nat, +h: B.Way, i: Mo.Near(y, Con{h, r})) -> Mo.Near(y, B.cons_way(B.nth(Con{h, r}, n), B.drop(Con{h, r}, n))):
  match r:
    case Nil{}:
      i
    case Con{+h2, +t}:
      match n:
        case 0n:
          i
        case 1n+(+p):
          swap_out(y, B.nth(Con{h2, t}, p), h, B.drop(Con{h2, t}, p), Con{h2, t}, j => cut_out(y, t, p, h2, j), i)

def cons_in(+y: B.Way, x: Maybe<&2, B.Way>, +a: +List<B.Way>, +b: +List<B.Way>, f: Mo.Near(y, a) -> Mo.Near(y, b), i: Mo.Near(y, B.cons_way(x, a))) -> Mo.Near(y, B.cons_way(x, b)):
  match x:
    case None{}:
      f(i)
    case Some{+z}:
      match i:
        case Inl{e}:
          Inl{e}
        case Inr{j}:
          Inr{f(j)}

# Every neighbour in the new order is one of ws, and every one of ws is there.
def from_order(+y: B.Way, cs: +List<Nat>, ws: +List<B.Way>, i: Mo.Near(y, B.permute(cs, ws))) -> Mo.Near(y, ws):
  match cs:
    case Nil{}:
      i
    case Con{+c, +r}:
      match ws:
        case Nil{}:
          from_order(y, r, Nil{}, i)
        case Con{+h, +t}:
          cut_in(y, t, c, h, cons_in(y, B.nth(Con{h, t}, c), B.permute(r, B.drop(Con{h, t}, c)), B.drop(Con{h, t}, c),
            j => from_order(y, r, B.drop(Con{h, t}, c), j), i))

def in_order(+y: B.Way, cs: +List<Nat>, ws: +List<B.Way>, i: Mo.Near(y, ws)) -> Mo.Near(y, B.permute(cs, ws)):
  match cs:
    case Nil{}:
      i
    case Con{+c, +r}:
      match ws:
        case Nil{}:
          in_order(y, r, Nil{}, i)
        case Con{+h, +t}:
          cons_in(y, B.nth(Con{h, t}, c), B.drop(Con{h, t}, c), B.permute(r, B.drop(Con{h, t}, c)),
            j => in_order(y, r, B.drop(Con{h, t}, c), j), cut_out(y, t, c, h, i))

# If nobody takes the item, a given neighbour doesn't.
def not_one(+y: B.Way, ways: +List<B.Way>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +item: Nat, i: Mo.Near(y, ways),
  +no: Mo.Nobody(ways, parts, cells, f, item)) -> {Mo.would(parts, cells, f, item, y) == False{} : Bool}:
  match ways:
    case Nil{}:
      Empty.absurd({Mo.would(parts, cells, f, item, y) == False{} : Bool}, i)
    case Con{+x, +r}:
      match i:
        case Inl{e}:
          %e : {Mo.would(parts, cells, f, item, _) == False{} : Bool}
          M.fst({Mo.would(parts, cells, f, item, x) == False{} : Bool}, Mo.Nobody(r, parts, cells, f, item), no)
        case Inr{j}:
          not_one(y, r, parts, cells, f, item, j, M.snd({Mo.would(parts, cells, f, item, x) == False{} : Bool}, Mo.Nobody(r, parts, cells, f, item), no))

# ---- A gate's four sides ----

# From model/TwoRuns.bend (session two): the sides are the same in every order,
# if no two neighbours are on the same side.

def has_dir(ws: +List<B.Way>, +d: Game.Rot) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{B.Way{k, e}, r}:
      P.same_rot(e, d) || has_dir(r, d)

# No two neighbours on one side.
def spread(ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{k, d}, +r}:
      Bool.not(has_dir(r, d)) && spread(r)

def set_swap(x: B.Four, d: Game.Rot, e: Game.Rot, +j: Nat, +k: Nat, h: M.Yes(Bool.not(P.same_rot(e, d)))) ->
    {B.set4(B.set4(x, d, j), e, k) == B.set4(B.set4(x, e, k), d, j) : B.Four}:
  match x:
    case B.Four{a, b, c, f}:
      match d:
        case Game.East{}:
          match e:
            case Game.East{}:
              Empty.absurd({B.set4(B.set4(B.Four{a, b, c, f}, Game.East{}, j), Game.East{}, k) == B.set4(B.set4(B.Four{a, b, c, f}, Game.East{}, k), Game.East{}, j) : B.Four}, M.clash(h))
            case Game.North{}:
              {==}
            case Game.West{}:
              {==}
            case Game.South{}:
              {==}
        case Game.North{}:
          match e:
            case Game.East{}:
              {==}
            case Game.North{}:
              Empty.absurd({B.set4(B.set4(B.Four{a, b, c, f}, Game.North{}, j), Game.North{}, k) == B.set4(B.set4(B.Four{a, b, c, f}, Game.North{}, k), Game.North{}, j) : B.Four}, M.clash(h))
            case Game.West{}:
              {==}
            case Game.South{}:
              {==}
        case Game.West{}:
          match e:
            case Game.East{}:
              {==}
            case Game.North{}:
              {==}
            case Game.West{}:
              Empty.absurd({B.set4(B.set4(B.Four{a, b, c, f}, Game.West{}, j), Game.West{}, k) == B.set4(B.set4(B.Four{a, b, c, f}, Game.West{}, k), Game.West{}, j) : B.Four}, M.clash(h))
            case Game.South{}:
              {==}
        case Game.South{}:
          match e:
            case Game.East{}:
              {==}
            case Game.North{}:
              {==}
            case Game.West{}:
              {==}
            case Game.South{}:
              Empty.absurd({B.set4(B.set4(B.Four{a, b, c, f}, Game.South{}, j), Game.South{}, k) == B.set4(B.set4(B.Four{a, b, c, f}, Game.South{}, k), Game.South{}, j) : B.Four}, M.clash(h))

def not_or_l(a: Bool, b: Bool, h: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(a)):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def not_or_r(a: Bool, b: Bool, h: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(b)):
  match a:
    case True{}:
      Empty.absurd(M.Yes(Bool.not(b)), M.clash(h))
    case False{}:
      h

def not_or(a: Bool, b: Bool, h: M.Yes(Bool.not(a)), i: M.Yes(Bool.not(b))) -> M.Yes(Bool.not(a || b)):
  match a:
    case True{}:
      h
    case False{}:
      i

def and_yes(a: Bool, b: Bool, h: M.Yes(a), i: M.Yes(b)) -> M.Yes(a && b):
  match a:
    case True{}:
      i
    case False{}:
      h

def dir_of(w: Maybe<&2, B.Way>, +d: Game.Rot) -> Bool:
  match w:
    case None{}:
      False{}
    case Some{B.Way{k, e}}:
      P.same_rot(e, d)

def nth_dir(r: +List<B.Way>, n: Nat, +k: Nat, +e: Game.Rot, +d: Game.Rot, +h: M.Yes(Bool.not(has_dir(B.Way{k, e} <> r, d)))) ->
    M.Yes(Bool.not(dir_of(B.nth(B.Way{k, e} <> r, n), d))):
  match r:
    case Nil{}:
      not_or_l(P.same_rot(e, d), False{}, h)
    case Con{B.Way{+k2, +e2}, +r2}:
      match n:
        case 0n:
          not_or_l(P.same_rot(e, d), has_dir(B.Way{k2, e2} <> r2, d), h)
        case 1n+p:
          nth_dir(r2, p, k2, e2, d, not_or_r(P.same_rot(e, d), has_dir(B.Way{k2, e2} <> r2, d), h))

def drop_dir(r: +List<B.Way>, n: Nat, +k: Nat, +e: Game.Rot, +d: Game.Rot, +h: M.Yes(Bool.not(has_dir(B.Way{k, e} <> r, d)))) ->
    M.Yes(Bool.not(has_dir(B.drop(B.Way{k, e} <> r, n), d))):
  match r:
    case Nil{}:
      {==}
    case Con{B.Way{+k2, +e2}, +r2}:
      match n:
        case 0n:
          not_or_r(P.same_rot(e, d), has_dir(B.Way{k2, e2} <> r2, d), h)
        case 1n+(+p):
          not_or(P.same_rot(e, d), has_dir(B.drop(B.Way{k2, e2} <> r2, p), d),
            not_or_l(P.same_rot(e, d), has_dir(B.Way{k2, e2} <> r2, d), h),
            drop_dir(r2, p, k2, e2, d, not_or_r(P.same_rot(e, d), has_dir(B.Way{k2, e2} <> r2, d), h)))

def drop_spread(r: +List<B.Way>, n: Nat, +k: Nat, +e: Game.Rot, +h: M.Yes(spread(B.Way{k, e} <> r))) ->
    M.Yes(spread(B.drop(B.Way{k, e} <> r, n))):
  match r:
    case Nil{}:
      {==}
    case Con{B.Way{+k2, +e2}, +r2}:
      match n:
        case 0n:
          M.right(Bool.not(has_dir(B.Way{k2, e2} <> r2, e)), spread(B.Way{k2, e2} <> r2), h)
        case 1n+(+p):
          and_yes(Bool.not(has_dir(B.drop(B.Way{k2, e2} <> r2, p), e)), spread(B.drop(B.Way{k2, e2} <> r2, p)),
            drop_dir(r2, p, k2, e2, e, M.left(Bool.not(has_dir(B.Way{k2, e2} <> r2, e)), spread(B.Way{k2, e2} <> r2), h)), drop_spread(r2, p, k2, e2, M.right(Bool.not(has_dir(B.Way{k2, e2} <> r2, e)), spread(B.Way{k2, e2} <> r2), h)))

def pull(x: Maybe<&2, B.Way>, +k: Nat, +e: Game.Rot, +ds: +List<B.Way>, +rs: +List<B.Way>,
  h: M.Yes(Bool.not(dir_of(x, e))), +i: {B.four(B.cons_way(x, ds)) == B.four(rs) : B.Four}) ->
    {B.four(B.cons_way(x, B.Way{k, e} <> ds)) == B.set4(B.four(rs), e, k) : B.Four}:
  match x:
    case None{}:
      Equal.cong(B.Four, B.Four, y => B.set4(y, e, k), B.four(ds), B.four(rs), i)
    case Some{B.Way{+j, +d}}:
      %i : {B.set4(B.set4(B.four(ds), e, k), d, j) == B.set4(_, e, k) : B.Four}
      set_swap(B.four(ds), e, d, k, j, h)

def pulled(r: +List<B.Way>, n: Nat, +k: Nat, +e: Game.Rot, +h: M.Yes(spread(B.Way{k, e} <> r))) ->
    {B.four(B.cons_way(B.nth(B.Way{k, e} <> r, n), B.drop(B.Way{k, e} <> r, n))) == B.four(B.Way{k, e} <> r) : B.Four}:
  match r:
    case Nil{}:
      {==}
    case Con{B.Way{+k2, +e2}, +r2}:
      match n:
        case 0n:
          {==}
        case 1n+(+p):
          pull(B.nth(B.Way{k2, e2} <> r2, p), k, e, B.drop(B.Way{k2, e2} <> r2, p), B.Way{k2, e2} <> r2,
            nth_dir(r2, p, k2, e2, e, M.left(Bool.not(has_dir(B.Way{k2, e2} <> r2, e)), spread(B.Way{k2, e2} <> r2), h)),
            pulled(r2, p, k2, e2, M.right(Bool.not(has_dir(B.Way{k2, e2} <> r2, e)), spread(B.Way{k2, e2} <> r2), h)))

def four_cons(x: Maybe<&2, B.Way>, +a: +List<B.Way>, +b: +List<B.Way>, i: {B.four(a) == B.four(b) : B.Four}) ->
    {B.four(B.cons_way(x, a)) == B.four(B.cons_way(x, b)) : B.Four}:
  match x:
    case None{}:
      i
    case Some{B.Way{+j, +d}}:
      Equal.cong(B.Four, B.Four, y => B.set4(y, d, j), B.four(a), B.four(b), i)

def sides_same(cs: +List<Nat>, ws: +List<B.Way>, +h: M.Yes(spread(ws))) -> {B.four(B.permute(cs, ws)) == B.four(ws) : B.Four}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      match ws:
        case Nil{}:
          sides_same(r, Nil{}, h)
        case Con{B.Way{+k, +e}, +t}:
          Equal.trans(B.Four, B.four(B.cons_way(B.nth(B.Way{k, e} <> t, c), B.permute(r, B.drop(B.Way{k, e} <> t, c)))),
            B.four(B.cons_way(B.nth(B.Way{k, e} <> t, c), B.drop(B.Way{k, e} <> t, c))), B.four(B.Way{k, e} <> t),
            four_cons(B.nth(B.Way{k, e} <> t, c), B.permute(r, B.drop(B.Way{k, e} <> t, c)), B.drop(B.Way{k, e} <> t, c),
              sides_same(r, B.drop(B.Way{k, e} <> t, c), drop_spread(t, c, k, e, h))),
            pulled(t, c, k, e, h))
