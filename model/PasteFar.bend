import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Machine.bend as M
import ./PasteAny.bend as An
import ./PasteGame.bend as G
import ./PasteLight.bend as Li
import ./PasteNode.bend as No
import ./PastePower.bend as Po
import ./PasteRows.bend as Ro
import ./PasteStar.bend as St

# Facts about a print that is partly built (PasteGame.so_far) and about the list
# of links of its node, for PasteOrder.

# ---- What stands so far ----

def ghosts(ts: +List<B.Tile>, th: +List<Bool>, i: Nat, +v: M.Yes(Li.even(ts, th))) -> {G.at(G.so_far(ts, th), i) == G.ghost(B.bool_at(th, i), G.at(ts, i)) : B.Tile}:
  match ts th i:
    case Nil{} Nil{} 0n:
      {==}
    case Nil{} Nil{} 1n+j:
      {==}
    case Nil{} Con{o, os} j:
      Empty.absurd({G.at(Nil{}, j) == G.ghost(B.bool_at(o <> os, j), G.at(Nil{}, j)) : B.Tile}, M.clash(v))
    case Con{t, r} Nil{} j:
      Empty.absurd({G.at(Nil{}, j) == G.ghost(False{}, G.at(t <> r, j)) : B.Tile}, M.clash(v))
    case Con{t, r} Con{o, os} 0n:
      {==}
    case Con{t, r} Con{o, os} 1n+j:
      ghosts(r, os, j, v)

def so_long(ts: +List<B.Tile>, th: +List<Bool>, +v: M.Yes(Li.even(ts, th))) -> {B.tlen(G.so_far(ts, th)) == B.tlen(ts) : Nat}:
  match ts th:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{o, os}:
      {==}
    case Con{t, +r} Nil{}:
      Empty.absurd({0n == 1n+B.tlen(r) : Nat}, M.clash(v))
    case Con{t, +r} Con{o, +os}:
      A.succ_cong(B.tlen(G.so_far(r, os)), B.tlen(r), so_long(r, os, v))

def ghost_power(o: Bool, t: B.Tile) -> M.Yes(Po.imp(B.has_power(B.block_of(G.ghost(o, t))), o)):
  match o:
    case True{}:
      St.yes_imp(B.has_power(B.block_of(t)))
    case False{}:
      match t:
        case B.Tile{b, x, y, rot, item, to, links}:
          {==}

def ghost_node(o: Bool, t: B.Tile) -> M.Yes(Po.imp(G.is_node_tile(G.ghost(o, t)), o)):
  match o:
    case True{}:
      St.yes_imp(G.is_node_tile(t))
    case False{}:
      match t:
        case B.Tile{b, x, y, rot, item, to, links}:
          {==}

def no_power(a: Bool, b: Bool, +c: Bool) -> M.Yes(Po.imp(a && (b && False{}), c)):
  match a b:
    case False{} _:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}

def near_ghost(o: Bool, t: B.Tile, +q: B.Tile) -> M.Yes(Po.imp(B.near_power(q, G.ghost(o, t)), B.near_power(q, t))):
  match o:
    case True{}:
      Po.imp_self(B.near_power(q, t))
    case False{}:
      match t:
        case B.Tile{+b, +x, +y, +rot, +item, +to, +links}:
          no_power(B.is_side(B.touching(q, B.Tile{B.Void{}, x, y, rot, None{}, None{}, Nil{}})), B.has_power(B.block_of(q)), B.near_power(q, B.Tile{b, x, y, rot, item, to, links}))

def any_ghost(ts: +List<B.Tile>, th: +List<Bool>, +q: B.Tile) -> M.Yes(Po.imp(St.any_near(G.so_far(ts, th), q), St.any_near(ts, q))):
  match ts th:
    case Nil{} _:
      {==}
    case Con{t, r} Nil{}:
      {==}
    case Con{+t, +r} Con{+o, +os}:
      Po.imp_or(B.near_power(q, G.ghost(o, t)), St.any_near(G.so_far(r, os), q), B.near_power(q, t), St.any_near(r, q), near_ghost(o, t, q), any_ghost(r, os, q))

# ---- Finishing one more ----

def fin_even(ts: +List<B.Tile>, th: +List<Bool>, k: Nat, +v: M.Yes(Li.even(ts, th))) -> M.Yes(Li.even(ts, G.finished(th, k))):
  match ts th k:
    case Nil{} Nil{} _:
      {==}
    case Nil{} Con{o, os} j:
      Empty.absurd(M.Yes(Li.even(Nil{}, G.finished(o <> os, j))), M.clash(v))
    case Con{t, r} Nil{} j:
      Empty.absurd(M.Yes(False{}), M.clash(v))
    case Con{t, r} Con{o, os} 0n:
      v
    case Con{t, r} Con{o, os} 1n+j:
      fin_even(r, os, j, v)

def fin_here(ts: +List<B.Tile>, th: +List<Bool>, k: Nat, +v: M.Yes(Li.even(ts, th)), +l: M.Yes(Nat.is_lt(k, B.tlen(ts)))) -> M.Yes(B.bool_at(G.finished(th, k), k)):
  match ts th k:
    case Nil{} Nil{} 0n:
      Empty.absurd(M.Yes(False{}), M.clash(l))
    case Nil{} Nil{} 1n+j:
      Empty.absurd(M.Yes(False{}), M.clash(l))
    case Nil{} Con{o, os} j:
      Empty.absurd(M.Yes(B.bool_at(G.finished(o <> os, j), j)), M.clash(v))
    case Con{t, r} Nil{} j:
      Empty.absurd(M.Yes(False{}), M.clash(v))
    case Con{t, r} Con{o, os} 0n:
      {==}
    case Con{t, r} Con{o, os} 1n+j:
      fin_here(r, os, j, v, l)

def fin_other(th: +List<Bool>, k: Nat, j: Nat, +n: {Nat.is_eq(k, j) == False{} : Bool}) -> {B.bool_at(G.finished(th, k), j) == B.bool_at(th, j) : Bool}:
  match th k j:
    case Nil{} _ _:
      {==}
    case Con{o, os} 0n 0n:
      Empty.absurd({True{} == o : Bool}, A.true_false(n))
    case Con{o, os} 0n 1n+i:
      {==}
    case Con{o, os} 1n+h 0n:
      {==}
    case Con{o, os} 1n+h 1n+i:
      fin_other(os, h, i, n)

# ---- What a link finds ----

def corner(t: B.Tile, +x: Nat, +y: Nat) -> Bool:
  match t:
    case B.Tile{b, tx, ty, rot, item, to, links}:
      Bool.and(Nat.is_eq(tx, x), Nat.is_eq(ty, y))

# The link to x, y is to the lower left tile of building j, counted from k, and
# no building before it covers that.
def hits(qs: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, j: Nat) -> Bool:
  match qs j:
    case Nil{} _:
      False{}
    case Con{t, r} 0n:
      corner(t, x, y)
    case Con{t, r} 1n+i:
      Bool.and(Bool.not(B.covers(t, x, y)), hits(r, 1n+k, x, y, i))

def lt_more(+x: Nat, +t: Nat, +a: Nat, +b: Nat, +c: Bool, +e: {Nat.is_lt(x, Nat.add(t, a)) == c : Bool}, +l: M.Yes(Nat.is_le(Nat.add(t, a), Nat.add(t, b)))) -> M.Yes(Po.imp(c, Nat.is_lt(x, Nat.add(t, b)))):
  match c:
    case True{}:
      A.lt_le_trans(x, Nat.add(t, a), Nat.add(t, b), e, l)
    case False{}:
      {==}

def le_shift(t: Nat, +a: Nat, +b: Nat, +l: M.Yes(Nat.is_le(a, b))) -> M.Yes(Nat.is_le(Nat.add(t, a), Nat.add(t, b))):
  match t:
    case 0n:
      l
    case 1n+s:
      le_shift(s, a, b, l)

def small_in(b: B.Block, +x: Nat, +t: Nat) -> M.Yes(Po.imp(Nat.is_lt(x, Nat.add(t, 1n)), Nat.is_lt(x, Nat.add(t, B.size(b))))):
  match b:
    case B.Smelter{}:
      lt_more(x, t, 1n, 2n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 2n, {==}))
    case B.Node{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Conveyor{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Titanium{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Armored{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Plastanium{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Junction{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Bridge{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Phase{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Sorter{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Inverted{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Router{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Distributor{}:
      lt_more(x, t, 1n, 2n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 2n, {==}))
    case B.Overflow{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Underflow{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Unloader{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))
    case B.Driver{}:
      lt_more(x, t, 1n, 3n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 3n, {==}))
    case B.Void{}:
      lt_more(x, t, 1n, 1n, Nat.is_lt(x, Nat.add(t, 1n)), {==}, le_shift(t, 1n, 1n, {==}))

def ghost_covers(o: Bool, t: B.Tile, +x: Nat, +y: Nat) -> M.Yes(Po.imp(B.covers(G.ghost(o, t), x, y), B.covers(t, x, y))):
  match o:
    case True{}:
      Po.imp_self(B.covers(t, x, y))
    case False{}:
      match t:
        case B.Tile{+b, +tx, +ty, rot, item, to, links}:
          Po.imp_and(M.inside(x, tx, 1n), M.inside(y, ty, 1n), M.inside(x, tx, B.size(b)), M.inside(y, ty, B.size(b)),
            Po.imp_and(Nat.is_le(tx, x), Nat.is_lt(x, Nat.add(tx, 1n)), Nat.is_le(tx, x), Nat.is_lt(x, Nat.add(tx, B.size(b))), Po.imp_self(Nat.is_le(tx, x)), small_in(b, x, tx)),
            Po.imp_and(Nat.is_le(ty, y), Nat.is_lt(y, Nat.add(ty, 1n)), Nat.is_le(ty, y), Nat.is_lt(y, Nat.add(ty, B.size(b))), Po.imp_self(Nat.is_le(ty, y)), small_in(b, y, ty)))

def contra(a: Bool, +b: Bool, h: M.Yes(Po.imp(a, b)), n: M.Yes(Bool.not(b))) -> {a == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(Equal.trans(Bool, True{}, b, False{}, Equal.sym(Bool, b, True{}, h), Ro.not_false(b, n))))
    case False{}:
      {==}

def base_in(b: B.Block, +t: Nat) -> M.Yes(M.inside(t, t, B.size(b))):
  Po.both(Nat.is_le(t, t), Nat.is_lt(t, Nat.add(t, B.size(b))), A.le_refl(t),
    Ro.apply(Nat.is_lt(t, Nat.add(t, 1n)), Nat.is_lt(t, Nat.add(t, B.size(b))), small_in(b, t, t), (%Equal.sym(Nat, Nat.add(t, 1n), 1n+Nat.add(t, 0n), A.add_succ(t, 0n)) : M.Yes(Nat.is_lt(t, _))
      %Equal.sym(Nat, Nat.add(t, 0n), t, A.add_zero(t)) : M.Yes(Nat.is_lt(t, 1n+_))
      A.lt_succ(t))))

def corner_in(t: B.Tile, +x: Nat, +y: Nat, +h: M.Yes(corner(t, x, y))) -> M.Yes(B.covers(t, x, y)):
  match t:
    case B.Tile{+b, +tx, +ty, rot, item, to, links}:
      %A.eq_of_is_eq(tx, x, M.left(Nat.is_eq(tx, x), Nat.is_eq(ty, y), h)) : M.Yes(M.inside(_, tx, B.size(b)) && M.inside(y, ty, B.size(b)))
      %A.eq_of_is_eq(ty, y, M.right(Nat.is_eq(tx, x), Nat.is_eq(ty, y), h)) : M.Yes(M.inside(tx, tx, B.size(b)) && M.inside(_, ty, B.size(b)))
      Po.both(M.inside(tx, tx, B.size(b)), M.inside(ty, ty, B.size(b)), base_in(b, tx), base_in(b, ty))

def ghost_corner(o: Bool, t: B.Tile, +x: Nat, +y: Nat, +h: M.Yes(corner(t, x, y))) -> M.Yes(corner(G.ghost(o, t), x, y)):
  match o:
    case True{}:
      h
    case False{}:
      match t:
        case B.Tile{b, tx, ty, rot, item, to, links}:
          h

def hit_yes(c: Bool, +k: Nat, +t: B.Tile, -f: Maybe<&2, B.Spot>, +e: M.Yes(c)) -> {B.hit(c, k, t, u => f) == Some{B.Spot{k, t}} : Maybe<&2, B.Spot>}:
  match c:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({f == Some{B.Spot{k, t}} : Maybe<&2, B.Spot>}, M.clash(e))

def hit_no(c: Bool, +k: Nat, +t: B.Tile, -f: Maybe<&2, B.Spot>, +e: {c == False{} : Bool}) -> {B.hit(c, k, t, u => f) == f : Maybe<&2, B.Spot>}:
  match c:
    case True{}:
      Empty.absurd({Some{B.Spot{k, t}} == f : Maybe<&2, B.Spot>}, A.true_false(e))
    case False{}:
      {==}

def finds(qs: +List<B.Tile>, th: +List<Bool>, +k: Nat, +x: Nat, +y: Nat, j: Nat, +v: M.Yes(Li.even(qs, th)), +h: M.Yes(hits(qs, k, x, y, j))) ->
    {B.find(G.so_far(qs, th), k, x, y) == Some{B.Spot{Nat.add(j, k), G.at(G.so_far(qs, th), j)}} : Maybe<&2, B.Spot>}:
  match qs th j:
    case Nil{} _ i:
      Empty.absurd({None{} == Some{B.Spot{Nat.add(i, k), G.at(Nil{}, i)}} : Maybe<&2, B.Spot>}, M.clash(h))
    case Con{t, r} Nil{} i:
      Empty.absurd({None{} == Some{B.Spot{Nat.add(i, k), G.at(Nil{}, i)}} : Maybe<&2, B.Spot>}, M.clash(v))
    case Con{+t, +r} Con{+o, +os} 0n:
      +g = G.ghost(o, t)
      hit_yes(B.covers(g, x, y), k, g, B.find(G.so_far(r, os), 1n+k, x, y), corner_in(g, x, y, ghost_corner(o, t, x, y, h)))
    case Con{+t, +r} Con{+o, +os} 1n++i:
      +g = G.ghost(o, t)
      +n = Bool.not(B.covers(t, x, y))
      +m = hits(r, 1n+k, x, y, i)
      %Equal.sym(Maybe<&2, B.Spot>, B.hit(B.covers(g, x, y), k, g, u => B.find(G.so_far(r, os), 1n+k, x, y)), B.find(G.so_far(r, os), 1n+k, x, y),
        hit_no(B.covers(g, x, y), k, g, B.find(G.so_far(r, os), 1n+k, x, y), contra(B.covers(g, x, y), B.covers(t, x, y), ghost_covers(o, t, x, y), M.left(n, m, h)))) :
        {_ == Some{B.Spot{1n+Nat.add(i, k), G.at(G.so_far(r, os), i)}} : Maybe<&2, B.Spot>}
      %A.add_succ(i, k) : {B.find(G.so_far(r, os), 1n+k, x, y) == Some{B.Spot{_, G.at(G.so_far(r, os), i)}} : Maybe<&2, B.Spot>}
      finds(r, os, 1n+k, x, y, i, v, M.right(n, m, h))
