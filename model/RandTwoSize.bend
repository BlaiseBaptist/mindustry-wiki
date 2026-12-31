import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenLiquids.bend as W
import ./KilnSize.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./RandLaw.bend as L
import ./RandRecipes.bend as Rs
import ./RandSize.bend as Z
import ./Rate.bend as R

# TWO SEPARATORS NEED 12 TILES. Both, a power node, a pipe for the slag and a block at an outlet
# are 11 tiles, and no box of 11 tiles or fewer has room for them.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def swap_no(a: Bool, b: Bool, h: No(a && b)) -> No(b && a):
  match a b:
    case True{} True{}:
      h
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# ---- Two machines apart ----

# The two tiles from a on and those from b on have one in common.
def meet(+a: Nat, +b: Nat) -> Bool:
  Nat.is_lt(a, 2n+b) && Nat.is_lt(b, 2n+a)

def Common(+a: Nat, +b: Nat) -> Data:
  Sigma<&2, &2, Nat, z => M.Both(Yes(M.inside(z, a, 2n)), Yes(M.inside(z, b, 2n)))>

def common_up(+a: Nat, +b: Nat, c: Common(a, b)) -> Common(1n+a, 1n+b):
  (z, h) = c
  (1n+z, h)

def common(a: Nat, b: Nat, h: Yes(meet(a, b))) -> Common(a, b):
  match a b:
    case 0n 0n:
      (0n, ({==}, {==}))
    case 0n 1n:
      (1n, ({==}, {==}))
    case 0n 2n++b:
      Empty.absurd(Common(0n, 2n+b), A.not_lt_zero(b, h))
    case 1n 0n:
      (1n, ({==}, {==}))
    case 2n++a 0n:
      Empty.absurd(Common(2n+a, 0n), A.not_lt_zero(a, K.left(Nat.is_lt(a, 0n), Nat.is_lt(0n, 4n+a), h)))
    case 1n++a 1n++b:
      common_up(a, b, common(a, b, h))

def apart_at(+kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat) -> Bool:
  meet(kx, lx) && meet(ky, ly)

def Two(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, kx => Sigma<&2, &2, Nat, ky => Sigma<&2, &2, Nat, lx => Sigma<&2, &2, Nat, ly =>
    M.Both(M.Both(Yes(Z.stands(2n, ts, kx, ky)), Yes(Z.stands(2n, ts, lx, ly))), No(apart_at(kx, ky, lx, ly)))>>>>

def two_later(+t: G.Tile, +r: +List<G.Tile>, w: Two(r)) -> Two(t <> r):
  (+kx, a) = w
  (+ky, b) = a
  (+lx, c) = b
  (+ly, d) = c
  (e, f) = d
  (g, h) = e
  (kx, (ky, (lx, (ly, ((K.or_in(K.isa(0n, t) && Z.foot(2n, t, kx, ky), Z.stands(2n, r, kx, ky), g), K.or_in(K.isa(0n, t) && Z.foot(2n, t, lx, ly), Z.stands(2n, r, lx, ly), h)), f)))))

def twice(a: Nat, b: Nat, p: Le(1n, a), q: Le(1n, b), h: Le(Nat.add(a, b), 1n)) -> Empty:
  match a b:
    case 0n b:
      M.clash(p)
    case 1n+a 0n:
      M.clash(q)
    case 1n 1n+b:
      M.clash(h)
    case 2n+a 1n+b:
      M.clash(h)

def one_yes(b: Bool, h: Yes(b)) -> Le(1n, M.ones(b)):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Le(1n, 0n), M.clash(h))

def one_more(b: Bool, h: Le(1n, Nat.add(M.ones(b), 0n))) -> Le(1n, M.ones(b)):
  match b:
    case True{}:
      {==}
    case False{}:
      h

def clash_at(t: G.Tile, +r: +List<G.Tile>, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +h: Yes(G.apart(G.shift(t <> r))), +ist: Yes(K.isa(0n, t) && Z.foot(2n, t, kx, ky)), +k: Yes(Z.stands(2n, r, lx, ly)), cx: Common(kx, lx), cy: Common(ky, ly)) -> Empty:
  match t:
    case G.Tile{+blk, +p, +q, +rot, +item, +to, +links}:
      (+x, a) = cx
      (+ax, bx) = a
      (+y, b) = cy
      (+ay, by) = b
      +one = {G.Tile{blk, p, q, rot, item, to, links} : G.Tile}
      +mv = {G.Tile{blk, 4n+p, 4n+q, rot, item, B.shift_to(to), B.shift_links(links)} : G.Tile}
      twice(M.ones(G.covers(mv, 4n+x, 4n+y)), K.cov(G.shift(r), 4n+x, 4n+y),
        one_more(G.covers(mv, 4n+x, 4n+y), K.has_cov(0n, [mv], 4n+x, 4n+y, K.has_moved(0n, [one], x, y,
          Z.under(2n, [one], kx, ky, x, y, K.or_a(K.isa(0n, one) && Z.foot(2n, one, kx, ky), False{}, ist), K.both(M.inside(x, kx, 2n), M.inside(y, ky, 2n), ax, ay))))),
        K.has_cov(0n, G.shift(r), 4n+x, 4n+y, K.has_moved(0n, r, x, y, Z.under(2n, r, lx, ly, x, y, k, K.both(M.inside(x, lx, 2n), M.inside(y, ly, 2n), bx, by)))), K.one_there(mv <> G.shift(r), 4n+x, 4n+y, h))

# The machine t and another one behind it, which can't share a tile.
def two_here(+t: G.Tile, +r: +List<G.Tile>, +kx: Nat, +ky: Nat, +h: Yes(G.apart(G.shift(t <> r))), +ist: Yes(K.isa(0n, t) && Z.foot(2n, t, kx, ky)), f: Z.Fed(2n, r)) -> Two(t <> r):
  (+lx, a) = f
  (+ly, b) = a
  (pw, +k) = b
  (kx, (ky, (lx, (ly, ((K.or_a(K.isa(0n, t) && Z.foot(2n, t, kx, ky), Z.stands(2n, r, kx, ky), ist), K.or_in(K.isa(0n, t) && Z.foot(2n, t, lx, ly), Z.stands(2n, r, lx, ly), k)),
    K.never(apart_at(kx, ky, lx, ly), +e => clash_at(t, r, kx, ky, lx, ly, h, ist, k, common(kx, lx, K.left(meet(kx, lx), meet(ky, ly), e)), common(ky, ly, K.right(meet(kx, lx), meet(ky, ly), e))))))))) 

def two_in(ts: +List<G.Tile>, +kn: Yes(GL.all_known(ts, Rs.separating())), +some: Yes(Nat.is_lt(1n, GL.makers(ts))), +h: Yes(G.apart(G.shift(ts)))) -> Two(ts):
  match ts:
    case Nil{}:
      Empty.absurd(Two(Nil{}), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      +z = {Z.separator_size(k, K.left(GL.one_of([Rs.separator()], k), GL.set_ok(item, Rs.separating()), K.left(GL.one_of([Rs.separator()], k) && GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn))) : M.Both({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k)))}
      two_here(G.Tile{G.Factory{k}, x, y, rot, item, to, links}, r, x, y, h,
        K.both(Nat.is_eq(G.maker_size(k), 2n), Nat.is_eq(x, x) && Nat.is_eq(y, y), K.eq_yes(G.maker_size(k), 2n, M.fst({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k)), z)), K.both(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y))),
        Z.separator_in(r, K.right(GL.one_of([Rs.separator()], k) && GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Node{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Node{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Large{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Large{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Conveyor{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Titanium{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Armored{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Armored{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Plastanium{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Junction{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Junction{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Bridge{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Phase{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Phase{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Sorter{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Inverted{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Router{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Router{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Distributor{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Overflow{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Underflow{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Unloader{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Driver{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Driver{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Void{}, x, y, rot, item, to, links}, r, two_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some, K.right(G.clear_of(G.shift(r), G.Tile{G.Void{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), h)))

# ---- One side of the box ----

# From l on there is room for k and more.
def le_sub(l: Nat, r: Nat, +k: Nat, h: Le(Nat.add(l, k), r)) -> Le(k, Nat.sub(r, l)):
  match l r:
    case 0n 0n:
      h
    case 0n 1n+r:
      h
    case 1n+l 0n:
      Empty.absurd(Le(k, Nat.sub(0n, 1n+l)), M.clash(h))
    case 1n+l 1n+r:
      le_sub(l, r, k, h)

def sub_le(l: Nat, r: Nat, +k: Nat, h: Le(Nat.sub(r, l), k)) -> Le(r, Nat.add(l, k)):
  match l r:
    case 0n 0n:
      h
    case 0n 1n+r:
      h
    case 1n+l 0n:
      {==}
    case 1n+l 1n+r:
      sub_le(l, r, k, h)

def In(+l: Nat, +r: Nat, +x: Nat) -> Data:
  Yes(Nat.is_le(l, x) && Nat.is_lt(x, r))

# In five columns with two machines side by side one column is left.
def same_zero(kx: Nat, lx: Nat, px: Nat, qx: Nat, +a: Yes(Nat.is_lt(1n+kx, 5n)), +b: Yes(Nat.is_lt(1n+lx, 5n)), +c: No(meet(kx, lx)), +p: Yes(Nat.is_lt(px, 5n)), +q: Yes(Nat.is_lt(qx, 5n)),
  +p1: No(M.inside(px, kx, 2n)), +p2: No(M.inside(px, lx, 2n)), +q1: No(M.inside(qx, kx, 2n)), +q2: No(M.inside(qx, lx, 2n))) -> {px == qx : Nat}:
  match kx lx px qx:
    case 0n 0n px qx:
      Empty.absurd({px == qx : Nat}, A.true_false(c))
    case 0n 1n px qx:
      Empty.absurd({px == qx : Nat}, A.true_false(c))
    case 0n 2n 0n qx:
      Empty.absurd({0n == qx : Nat}, A.true_false(p1))
    case 0n 2n 1n qx:
      Empty.absurd({1n == qx : Nat}, A.true_false(p1))
    case 0n 2n 2n qx:
      Empty.absurd({2n == qx : Nat}, A.true_false(p2))
    case 0n 2n 3n qx:
      Empty.absurd({3n == qx : Nat}, A.true_false(p2))
    case 0n 2n 4n 0n:
      Empty.absurd({4n == 0n : Nat}, A.true_false(q1))
    case 0n 2n 4n 1n:
      Empty.absurd({4n == 1n : Nat}, A.true_false(q1))
    case 0n 2n 4n 2n:
      Empty.absurd({4n == 2n : Nat}, A.true_false(q2))
    case 0n 2n 4n 3n:
      Empty.absurd({4n == 3n : Nat}, A.true_false(q2))
    case 0n 2n 4n 4n:
      {==}
    case 0n 2n 4n 5n++j:
      Empty.absurd({4n == 5n+j : Nat}, A.not_lt_zero(j, q))
    case 0n 2n 5n++j qx:
      Empty.absurd({5n+j == qx : Nat}, A.not_lt_zero(j, p))
    case 0n 3n 0n qx:
      Empty.absurd({0n == qx : Nat}, A.true_false(p1))
    case 0n 3n 1n qx:
      Empty.absurd({1n == qx : Nat}, A.true_false(p1))
    case 0n 3n 2n 0n:
      Empty.absurd({2n == 0n : Nat}, A.true_false(q1))
    case 0n 3n 2n 1n:
      Empty.absurd({2n == 1n : Nat}, A.true_false(q1))
    case 0n 3n 2n 2n:
      {==}
    case 0n 3n 2n 3n:
      Empty.absurd({2n == 3n : Nat}, A.true_false(q2))
    case 0n 3n 2n 4n:
      Empty.absurd({2n == 4n : Nat}, A.true_false(q2))
    case 0n 3n 2n 5n++j:
      Empty.absurd({2n == 5n+j : Nat}, A.not_lt_zero(j, q))
    case 0n 3n 3n qx:
      Empty.absurd({3n == qx : Nat}, A.true_false(p2))
    case 0n 3n 4n qx:
      Empty.absurd({4n == qx : Nat}, A.true_false(p2))
    case 0n 3n 5n++j qx:
      Empty.absurd({5n+j == qx : Nat}, A.not_lt_zero(j, p))
    case 0n 4n++j px qx:
      Empty.absurd({px == qx : Nat}, A.not_lt_zero(j, b))
    case 1n 0n px qx:
      Empty.absurd({px == qx : Nat}, A.true_false(c))
    case 1n 1n px qx:
      Empty.absurd({px == qx : Nat}, A.true_false(c))
    case 1n 2n px qx:
      Empty.absurd({px == qx : Nat}, A.true_false(c))
    case 1n 3n 0n 0n:
      {==}
    case 1n 3n 0n 1n:
      Empty.absurd({0n == 1n : Nat}, A.true_false(q1))
    case 1n 3n 0n 2n:
      Empty.absurd({0n == 2n : Nat}, A.true_false(q1))
    case 1n 3n 0n 3n:
      Empty.absurd({0n == 3n : Nat}, A.true_false(q2))
    case 1n 3n 0n 4n:
      Empty.absurd({0n == 4n : Nat}, A.true_false(q2))
    case 1n 3n 0n 5n++j:
      Empty.absurd({0n == 5n+j : Nat}, A.not_lt_zero(j, q))
    case 1n 3n 1n qx:
      Empty.absurd({1n == qx : Nat}, A.true_false(p1))
    case 1n 3n 2n qx:
      Empty.absurd({2n == qx : Nat}, A.true_false(p1))
    case 1n 3n 3n qx:
      Empty.absurd({3n == qx : Nat}, A.true_false(p2))
    case 1n 3n 4n qx:
      Empty.absurd({4n == qx : Nat}, A.true_false(p2))
    case 1n 3n 5n++j qx:
      Empty.absurd({5n+j == qx : Nat}, A.not_lt_zero(j, p))
    case 1n 4n++j px qx:
      Empty.absurd({px == qx : Nat}, A.not_lt_zero(j, b))
    case 2n 0n 0n qx:
      Empty.absurd({0n == qx : Nat}, A.true_false(p2))
    case 2n 0n 1n qx:
      Empty.absurd({1n == qx : Nat}, A.true_false(p2))
    case 2n 0n 2n qx:
      Empty.absurd({2n == qx : Nat}, A.true_false(p1))
    case 2n 0n 3n qx:
      Empty.absurd({3n == qx : Nat}, A.true_false(p1))
    case 2n 0n 4n 0n:
      Empty.absurd({4n == 0n : Nat}, A.true_false(q2))
    case 2n 0n 4n 1n:
      Empty.absurd({4n == 1n : Nat}, A.true_false(q2))
    case 2n 0n 4n 2n:
      Empty.absurd({4n == 2n : Nat}, A.true_false(q1))
    case 2n 0n 4n 3n:
      Empty.absurd({4n == 3n : Nat}, A.true_false(q1))
    case 2n 0n 4n 4n:
      {==}
    case 2n 0n 4n 5n++j:
      Empty.absurd({4n == 5n+j : Nat}, A.not_lt_zero(j, q))
    case 2n 0n 5n++j qx:
      Empty.absurd({5n+j == qx : Nat}, A.not_lt_zero(j, p))
    case 2n 1n px qx:
      Empty.absurd({px == qx : Nat}, A.true_false(c))
    case 2n 2n px qx:
      Empty.absurd({px == qx : Nat}, A.true_false(c))
    case 2n 3n px qx:
      Empty.absurd({px == qx : Nat}, A.true_false(c))
    case 2n 4n++j px qx:
      Empty.absurd({px == qx : Nat}, A.not_lt_zero(j, b))
    case 3n 0n 0n qx:
      Empty.absurd({0n == qx : Nat}, A.true_false(p2))
    case 3n 0n 1n qx:
      Empty.absurd({1n == qx : Nat}, A.true_false(p2))
    case 3n 0n 2n 0n:
      Empty.absurd({2n == 0n : Nat}, A.true_false(q2))
    case 3n 0n 2n 1n:
      Empty.absurd({2n == 1n : Nat}, A.true_false(q2))
    case 3n 0n 2n 2n:
      {==}
    case 3n 0n 2n 3n:
      Empty.absurd({2n == 3n : Nat}, A.true_false(q1))
    case 3n 0n 2n 4n:
      Empty.absurd({2n == 4n : Nat}, A.true_false(q1))
    case 3n 0n 2n 5n++j:
      Empty.absurd({2n == 5n+j : Nat}, A.not_lt_zero(j, q))
    case 3n 0n 3n qx:
      Empty.absurd({3n == qx : Nat}, A.true_false(p1))
    case 3n 0n 4n qx:
      Empty.absurd({4n == qx : Nat}, A.true_false(p1))
    case 3n 0n 5n++j qx:
      Empty.absurd({5n+j == qx : Nat}, A.not_lt_zero(j, p))
    case 3n 1n 0n 0n:
      {==}
    case 3n 1n 0n 1n:
      Empty.absurd({0n == 1n : Nat}, A.true_false(q2))
    case 3n 1n 0n 2n:
      Empty.absurd({0n == 2n : Nat}, A.true_false(q2))
    case 3n 1n 0n 3n:
      Empty.absurd({0n == 3n : Nat}, A.true_false(q1))
    case 3n 1n 0n 4n:
      Empty.absurd({0n == 4n : Nat}, A.true_false(q1))
    case 3n 1n 0n 5n++j:
      Empty.absurd({0n == 5n+j : Nat}, A.not_lt_zero(j, q))
    case 3n 1n 1n qx:
      Empty.absurd({1n == qx : Nat}, A.true_false(p2))
    case 3n 1n 2n qx:
      Empty.absurd({2n == qx : Nat}, A.true_false(p2))
    case 3n 1n 3n qx:
      Empty.absurd({3n == qx : Nat}, A.true_false(p1))
    case 3n 1n 4n qx:
      Empty.absurd({4n == qx : Nat}, A.true_false(p1))
    case 3n 1n 5n++j qx:
      Empty.absurd({5n+j == qx : Nat}, A.not_lt_zero(j, p))
    case 3n 2n px qx:
      Empty.absurd({px == qx : Nat}, A.true_false(c))
    case 3n 3n px qx:
      Empty.absurd({px == qx : Nat}, A.true_false(c))
    case 3n 4n++j px qx:
      Empty.absurd({px == qx : Nat}, A.not_lt_zero(j, b))
    case 4n++j lx px qx:
      Empty.absurd({px == qx : Nat}, A.not_lt_zero(j, a))

def same_x(l: Nat, +kx: Nat, +lx: Nat, +px: Nat, +qx: Nat, +a0: Le(l, kx), +a: Yes(Nat.is_lt(1n+kx, Nat.add(l, 5n))), +b0: Le(l, lx), +b: Yes(Nat.is_lt(1n+lx, Nat.add(l, 5n))), +c: No(meet(kx, lx)),
  +p0: Le(l, px), +p: Yes(Nat.is_lt(px, Nat.add(l, 5n))), +q0: Le(l, qx), +q: Yes(Nat.is_lt(qx, Nat.add(l, 5n))),
  +p1: No(M.inside(px, kx, 2n)), +p2: No(M.inside(px, lx, 2n)), +q1: No(M.inside(qx, kx, 2n)), +q2: No(M.inside(qx, lx, 2n))) -> {px == qx : Nat}:
  match l kx lx px qx:
    case 0n kx lx px qx:
      same_zero(kx, lx, px, qx, a, b, c, p, q, p1, p2, q1, q2)
    case 1n+l 0n lx px qx:
      Empty.absurd({px == qx : Nat}, M.clash(a0))
    case 1n+l 1n+kx 0n px qx:
      Empty.absurd({px == qx : Nat}, M.clash(b0))
    case 1n+l 1n+kx 1n+lx 0n qx:
      Empty.absurd({0n == qx : Nat}, M.clash(p0))
    case 1n+l 1n+kx 1n+lx 1n++px 0n:
      Empty.absurd({1n+px == 0n : Nat}, M.clash(q0))
    case 1n+l 1n+kx 1n+lx 1n++px 1n++qx:
      Equal.cong(Nat, Nat, n => 1n+n, px, qx, same_x(l, kx, lx, px, qx, a0, a, b0, b, c, p0, p, q0, q, p1, p2, q1, q2))

# Three different rows don't fit in two.
def three_rows(d: Nat, +g: Nat, +u: Nat, +v: Nat, +g0: Le(d, g), +g1: Yes(Nat.is_lt(g, Nat.add(d, 2n))), +u0: Le(d, u), +u1: Yes(Nat.is_lt(u, Nat.add(d, 2n))), +v0: Le(d, v), +v1: Yes(Nat.is_lt(v, Nat.add(d, 2n))),
  +gu: No(Nat.is_eq(u, g)), +gv: No(Nat.is_eq(v, g)), +uv: No(Nat.is_eq(v, u))) -> Empty:
  match d g u v:
    case 0n 0n 0n v:
      A.true_false(gu)
    case 0n 0n 1n 0n:
      A.true_false(gv)
    case 0n 0n 1n 1n:
      A.true_false(uv)
    case 0n 0n 1n 2n++j:
      A.not_lt_zero(j, v1)
    case 0n 0n 2n++j v:
      A.not_lt_zero(j, u1)
    case 0n 1n 0n 0n:
      A.true_false(uv)
    case 0n 1n 0n 1n:
      A.true_false(gv)
    case 0n 1n 0n 2n++j:
      A.not_lt_zero(j, v1)
    case 0n 1n 1n v:
      A.true_false(gu)
    case 0n 1n 2n++j v:
      A.not_lt_zero(j, u1)
    case 0n 2n++j u v:
      A.not_lt_zero(j, g1)
    case 1n+d 0n u v:
      M.clash(g0)
    case 1n+d 1n+g 0n v:
      M.clash(u0)
    case 1n+d 1n+g 1n+u 0n:
      M.clash(v0)
    case 1n+d 1n+g 1n+u 1n+v:
      three_rows(d, g, u, v, g0, g1, u0, u1, v0, v1, gu, gv, uv)

def in_lo(+l: Nat, +r: Nat, +x: Nat, h: In(l, r, x)) -> Le(l, x):
  K.left(Nat.is_le(l, x), Nat.is_lt(x, r), h)

def in_hi(+l: Nat, +r: Nat, +x: Nat, h: In(l, r, x)) -> Yes(Nat.is_lt(x, r)):
  K.right(Nat.is_le(l, x), Nat.is_lt(x, r), h)

# Side by side they take four columns.
def four(+l: Nat, +r: Nat, +kx: Nat, +lx: Nat, +a: Le(l, kx), +b: Le(2n+lx, r), h: Le(2n+kx, lx)) -> Le(4n, Nat.sub(r, l)):
  le_sub(l, r, 4n, (%A.add_comm(4n, l) : Le(_, r); A.le_trans(4n+l, 2n+lx, r, A.le_trans(2n+l, 2n+kx, lx, a, h), b)))

def four_of(+l: Nat, +r: Nat, +kx: Nat, +lx: Nat, +a: Le(l, kx), +a2: Le(2n+kx, r), +b: Le(l, lx), +b2: Le(2n+lx, r), +c: No(meet(kx, lx)), o: Yes(Nat.is_lt(kx, 2n+lx)) | Yes(Nat.is_le(2n+lx, kx)), q: Yes(Nat.is_lt(lx, 2n+kx)) | Yes(Nat.is_le(2n+kx, lx))) -> Le(4n, Nat.sub(r, l)):
  match o q:
    case Inr{x} q:
      four(l, r, lx, kx, b, a2, x)
    case Inl{x} Inr{y}:
      four(l, r, kx, lx, a, b2, y)
    case Inl{x} Inl{y}:
      Empty.absurd(Le(4n, Nat.sub(r, l)), K.yes_no(meet(kx, lx), K.both(Nat.is_lt(kx, 2n+lx), Nat.is_lt(lx, 2n+kx), x, y), c))

# w times h is under 12: with 4 or more of w there are at most 2 of h, with 2 or more of h at most 5 of w.
def capped(+w: Nat, +h: Nat, +m: Nat, +k: Nat, +big: Le(12n, Nat.mul(m, 1n+k)), +a: Le(m, w), +small: Yes(Nat.is_lt(Nat.mul(w, h), 12n)), o: Yes(Nat.is_le(h, k)) | Yes(Nat.is_lt(k, h))) -> Le(h, k):
  match o:
    case Inl{x}:
      x
    case Inr{x}:
      +all = {A.le_trans(12n, Nat.mul(m, 1n+k), Nat.mul(w, h), big, A.le_trans(Nat.mul(m, 1n+k), Nat.mul(w, 1n+k), Nat.mul(w, h), A.mul_le_mul_r(m, w, 1n+k, a), A.mul_le_mul_l(w, 1n+k, h, A.succ_le_of_lt(k, h, x)))) : Le(12n, Nat.mul(w, h))}
      Empty.absurd(Le(h, k), A.true_false(Equal.trans(Bool, True{}, Nat.is_lt(12n, 12n), False{}, Equal.sym(Bool, Nat.is_lt(12n, 12n), True{}, A.le_lt_trans(12n, Nat.mul(w, h), 12n, all, small)), {==})))

# A place outside a machine and in its rows is outside its columns.
def beside(+x: Nat, +y: Nat, +kx: Nat, +ky: Nat, +h: No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n)), +i: Yes(M.inside(y, ky, 2n))) -> No(M.inside(x, kx, 2n)):
  K.never(M.inside(x, kx, 2n), e => K.yes_no(M.inside(x, kx, 2n) && M.inside(y, ky, 2n), K.both(M.inside(x, kx, 2n), M.inside(y, ky, 2n), e, i), h))

# Two rows high: each row of the box is one of the machine's.
def row_in(+d: Nat, +t: Nat, +ky: Nat, +y: Nat, +two: Le(t, Nat.add(d, 2n)), +a: Le(d, ky), +b: Le(2n+ky, t), +y0: Le(d, y), +y1: Yes(Nat.is_lt(y, t))) -> Yes(M.inside(y, ky, 2n)):
  +ld = {(%A.add_comm(d, 2n) : Le(2n+ky, _); A.le_trans(2n+ky, t, Nat.add(d, 2n), b, two)) : Le(2n+ky, 2n+d)}
  K.both(Nat.is_le(ky, y), Nat.is_lt(y, Nat.add(ky, 2n)), A.le_trans(ky, d, y, ld, y0),
    A.lt_le_trans(y, t, Nat.add(ky, 2n), y1, A.le_trans(t, Nat.add(d, 2n), Nat.add(ky, 2n), two, A.add_le_add_r(d, ky, 2n, a))))

def Out(+kx: Nat, +ky: Nat, +x: Nat, +y: Nat) -> Data:
  No(M.inside(x, kx, 2n) && M.inside(y, ky, 2n))

def apart_y(+gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +o: No(Nat.is_eq(x, gx) && Nat.is_eq(y, gy)), +e: {gx == x : Nat}) -> No(Nat.is_eq(y, gy)):
  K.never(Nat.is_eq(y, gy), i => K.yes_no(Nat.is_eq(x, gx) && Nat.is_eq(y, gy), K.both(Nat.is_eq(x, gx), Nat.is_eq(y, gy), (%e : Yes(Nat.is_eq(_, gx)); A.is_eq_refl(gx)), i), o))

# Two machines side by side, and three more places, in a box l to r and d to t of fewer than
# 12 tiles.
def side(+l: Nat, +r: Nat, +d: Nat, +t: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +ux: Nat, +uy: Nat, +vx: Nat, +vy: Nat, +small: Yes(Nat.is_lt(Nat.mul(Nat.sub(r, l), Nat.sub(t, d)), 12n)), +c: No(meet(kx, lx)),
  +k0: Le(l, kx), +k1: Le(2n+kx, r), +k2: Le(d, ky), +k3: Le(2n+ky, t), +l0: Le(l, lx), +l1: Le(2n+lx, r), +l2: Le(d, ly), +l3: Le(2n+ly, t),
  +g: M.Both(In(l, r, gx), In(d, t, gy)), +u: M.Both(In(l, r, ux), In(d, t, uy)), +v: M.Both(In(l, r, vx), In(d, t, vy)),
  +gk: Out(kx, ky, gx, gy), +gl: Out(lx, ly, gx, gy), +uk: Out(kx, ky, ux, uy), +ul: Out(lx, ly, ux, uy), +vk: Out(kx, ky, vx, vy), +vl: Out(lx, ly, vx, vy),
  +gu: K.Off(gx, gy, ux, uy), +gv: K.Off(gx, gy, vx, vy), +uv: K.Off(ux, uy, vx, vy)) -> Empty:
  +w = {Nat.sub(r, l) : Nat}
  +h = {Nat.sub(t, d) : Nat}
  +wide = {four_of(l, r, kx, lx, k0, k1, l0, l1, c, A.lt_or_ge(kx, 2n+lx), A.lt_or_ge(lx, 2n+kx)) : Le(4n, w)}
  +tall = {le_sub(d, t, 2n, (%A.add_comm(2n, d) : Le(_, t); A.le_trans(2n+d, 2n+ky, t, k2, k3))) : Le(2n, h)}
  +low = {sub_le(d, t, 2n, capped(w, h, 4n, 2n, {==}, wide, small, A.le_or_gt(h, 2n))) : Le(t, Nat.add(d, 2n))}
  +narrow = {sub_le(l, r, 5n, capped(h, w, 2n, 5n, {==}, tall, (%A.mul_comm(w, h) : Yes(Nat.is_lt(_, 12n)); small), A.le_or_gt(w, 5n))) : Le(r, Nat.add(l, 5n))}
  +ka = {A.lt_le_trans(1n+kx, r, Nat.add(l, 5n), A.lt_of_succ_le(1n+kx, r, k1), narrow) : Yes(Nat.is_lt(1n+kx, Nat.add(l, 5n)))}
  +la = {A.lt_le_trans(1n+lx, r, Nat.add(l, 5n), A.lt_of_succ_le(1n+lx, r, l1), narrow) : Yes(Nat.is_lt(1n+lx, Nat.add(l, 5n)))}
  +gX = {M.fst(In(l, r, gx), In(d, t, gy), g) : In(l, r, gx)}
  +gY = {M.snd(In(l, r, gx), In(d, t, gy), g) : In(d, t, gy)}
  +g1 = {A.lt_le_trans(gx, r, Nat.add(l, 5n), in_hi(l, r, gx, gX), narrow) : Yes(Nat.is_lt(gx, Nat.add(l, 5n)))}
  +ga = {beside(gx, gy, kx, ky, gk, row_in(d, t, ky, gy, low, k2, k3, in_lo(d, t, gy, gY), in_hi(d, t, gy, gY))) : No(M.inside(gx, kx, 2n))}
  +gb = {beside(gx, gy, lx, ly, gl, row_in(d, t, ly, gy, low, l2, l3, in_lo(d, t, gy, gY), in_hi(d, t, gy, gY))) : No(M.inside(gx, lx, 2n))}
  +gh = {A.lt_le_trans(gy, t, Nat.add(d, 2n), in_hi(d, t, gy, gY), low) : Yes(Nat.is_lt(gy, Nat.add(d, 2n)))}
  +uX = {M.fst(In(l, r, ux), In(d, t, uy), u) : In(l, r, ux)}
  +uY = {M.snd(In(l, r, ux), In(d, t, uy), u) : In(d, t, uy)}
  +u1 = {A.lt_le_trans(ux, r, Nat.add(l, 5n), in_hi(l, r, ux, uX), narrow) : Yes(Nat.is_lt(ux, Nat.add(l, 5n)))}
  +ua = {beside(ux, uy, kx, ky, uk, row_in(d, t, ky, uy, low, k2, k3, in_lo(d, t, uy, uY), in_hi(d, t, uy, uY))) : No(M.inside(ux, kx, 2n))}
  +ub = {beside(ux, uy, lx, ly, ul, row_in(d, t, ly, uy, low, l2, l3, in_lo(d, t, uy, uY), in_hi(d, t, uy, uY))) : No(M.inside(ux, lx, 2n))}
  +uh = {A.lt_le_trans(uy, t, Nat.add(d, 2n), in_hi(d, t, uy, uY), low) : Yes(Nat.is_lt(uy, Nat.add(d, 2n)))}
  +vX = {M.fst(In(l, r, vx), In(d, t, vy), v) : In(l, r, vx)}
  +vY = {M.snd(In(l, r, vx), In(d, t, vy), v) : In(d, t, vy)}
  +v1 = {A.lt_le_trans(vx, r, Nat.add(l, 5n), in_hi(l, r, vx, vX), narrow) : Yes(Nat.is_lt(vx, Nat.add(l, 5n)))}
  +va = {beside(vx, vy, kx, ky, vk, row_in(d, t, ky, vy, low, k2, k3, in_lo(d, t, vy, vY), in_hi(d, t, vy, vY))) : No(M.inside(vx, kx, 2n))}
  +vb = {beside(vx, vy, lx, ly, vl, row_in(d, t, ly, vy, low, l2, l3, in_lo(d, t, vy, vY), in_hi(d, t, vy, vY))) : No(M.inside(vx, lx, 2n))}
  +vh = {A.lt_le_trans(vy, t, Nat.add(d, 2n), in_hi(d, t, vy, vY), low) : Yes(Nat.is_lt(vy, Nat.add(d, 2n)))}
  three_rows(d, gy, uy, vy, in_lo(d, t, gy, gY), gh, in_lo(d, t, uy, uY), uh, in_lo(d, t, vy, vY), vh,
    apart_y(gx, gy, ux, uy, gu, same_x(l, kx, lx, gx, ux, k0, ka, l0, la, c, in_lo(l, r, gx, gX), g1, in_lo(l, r, ux, uX), u1, ga, gb, ua, ub)),
    apart_y(gx, gy, vx, vy, gv, same_x(l, kx, lx, gx, vx, k0, ka, l0, la, c, in_lo(l, r, gx, gX), g1, in_lo(l, r, vx, vX), v1, ga, gb, va, vb)),
    apart_y(ux, uy, vx, vy, uv, same_x(l, kx, lx, ux, vx, k0, ka, l0, la, c, in_lo(l, r, ux, uX), u1, in_lo(l, r, vx, vX), v1, ua, ub, va, vb)))

def turned(+gx: Nat, +gy: Nat, +x: Nat, +y: Nat, h: K.Off(gx, gy, x, y)) -> K.Off(gy, gx, y, x):
  swap_no(Nat.is_eq(x, gx), Nat.is_eq(y, gy), h)

def turn_out(+kx: Nat, +ky: Nat, +x: Nat, +y: Nat, h: Out(kx, ky, x, y)) -> Out(ky, kx, y, x):
  swap_no(M.inside(x, kx, 2n), M.inside(y, ky, 2n), h)

def flip(+l: Nat, +r: Nat, +d: Nat, +t: Nat, +x: Nat, +y: Nat, h: M.Both(In(l, r, x), In(d, t, y))) -> M.Both(In(d, t, y), In(l, r, x)):
  (a, b) = h
  (b, a)

def which(a: Bool, b: Bool, h: No(a && b)) -> No(a) | No(b):
  match a:
    case True{}:
      Inr{h}
    case False{}:
      Inl{{==}}

# A cell of the box: across and up.
def split(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +x: Nat, +y: Nat, +h: Yes(K.cell_in(B.Bounds{l, d, r, t}, x, y))) -> M.Both(In(l, r, x), In(d, t, y)):
  (K.left(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(d, y) && Nat.is_lt(y, t), h), K.right(Nat.is_le(l, x) && Nat.is_lt(x, r), Nat.is_le(d, y) && Nat.is_lt(y, t), h))

# A machine of the box: its first tile and its last.
def Whole(+l: Nat, +r: Nat, +d: Nat, +t: Nat, +kx: Nat, +ky: Nat) -> Data:
  M.Both(M.Both(Le(l, kx), Le(2n+kx, r)), M.Both(Le(d, ky), Le(2n+ky, t)))

def whole(+l: Nat, +r: Nat, +d: Nat, +t: Nat, +kx: Nat, +ky: Nat, a: M.Both(In(l, r, kx), In(d, t, ky)), b: M.Both(In(l, r, 1n+kx), In(d, t, 1n+ky))) -> Whole(l, r, d, t, kx, ky):
  (p, q) = a
  (u, v) = b
  ((in_lo(l, r, kx, p), A.succ_le_of_lt(1n+kx, r, in_hi(l, r, 1n+kx, u))), (in_lo(d, t, ky, q), A.succ_le_of_lt(1n+ky, t, in_hi(d, t, 1n+ky, v))))

def by_side(+l: Nat, +r: Nat, +d: Nat, +t: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +ux: Nat, +uy: Nat, +vx: Nat, +vy: Nat, +small: Yes(Nat.is_lt(Nat.mul(Nat.sub(r, l), Nat.sub(t, d)), 12n)),
  k: Whole(l, r, d, t, kx, ky), m: Whole(l, r, d, t, lx, ly), o: No(meet(kx, lx)) | No(meet(ky, ly)),
  +g: M.Both(In(l, r, gx), In(d, t, gy)), +u: M.Both(In(l, r, ux), In(d, t, uy)), +v: M.Both(In(l, r, vx), In(d, t, vy)),
  +gk: Out(kx, ky, gx, gy), +gl: Out(lx, ly, gx, gy), +uk: Out(kx, ky, ux, uy), +ul: Out(lx, ly, ux, uy), +vk: Out(kx, ky, vx, vy), +vl: Out(lx, ly, vx, vy),
  +gu: K.Off(gx, gy, ux, uy), +gv: K.Off(gx, gy, vx, vy), +uv: K.Off(ux, uy, vx, vy)) -> Empty:
  (ka, kb) = k
  (k0, k1) = ka
  (k2, k3) = kb
  (ma, mb) = m
  (l0, l1) = ma
  (l2, l3) = mb
  match o:
    case Inl{c}:
      side(l, r, d, t, kx, ky, lx, ly, gx, gy, ux, uy, vx, vy, small, c, k0, k1, k2, k3, l0, l1, l2, l3, g, u, v, gk, gl, uk, ul, vk, vl, gu, gv, uv)
    case Inr{c}:
      side(d, t, l, r, ky, kx, ly, lx, gy, gx, uy, ux, vy, vx, (%A.mul_comm(Nat.sub(r, l), Nat.sub(t, d)) : Yes(Nat.is_lt(_, 12n)); small), c, k2, k3, k0, k1, l2, l3, l0, l1,
        flip(l, r, d, t, gx, gy, g), flip(l, r, d, t, ux, uy, u), flip(l, r, d, t, vx, vy, v),
        turn_out(kx, ky, gx, gy, gk), turn_out(lx, ly, gx, gy, gl), turn_out(kx, ky, ux, uy, uk), turn_out(lx, ly, ux, uy, ul), turn_out(kx, ky, vx, vy, vk), turn_out(lx, ly, vx, vy, vl),
        turned(gx, gy, ux, uy, gu), turned(gx, gy, vx, vy, gv), turned(ux, uy, vx, vy, uv))

def no_room(c: B.Bounds, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +ux: Nat, +uy: Nat, +vx: Nat, +vy: Nat, +small: Yes(Nat.is_lt(F.area_of(c), 12n)), +off: No(apart_at(kx, ky, lx, ly)),
  +k: Yes(K.cell_in(c, kx, ky)), +k1: Yes(K.cell_in(c, 1n+kx, 1n+ky)), +m: Yes(K.cell_in(c, lx, ly)), +m1: Yes(K.cell_in(c, 1n+lx, 1n+ly)),
  +g: Yes(K.cell_in(c, gx, gy)), +u: Yes(K.cell_in(c, ux, uy)), +v: Yes(K.cell_in(c, vx, vy)),
  +gk: Out(kx, ky, gx, gy), +gl: Out(lx, ly, gx, gy), +uk: Out(kx, ky, ux, uy), +ul: Out(lx, ly, ux, uy), +vk: Out(kx, ky, vx, vy), +vl: Out(lx, ly, vx, vy),
  +gu: K.Off(gx, gy, ux, uy), +gv: K.Off(gx, gy, vx, vy), +uv: K.Off(ux, uy, vx, vy)) -> Empty:
  match c:
    case B.Bounds{+l, +d, +r, +t}:
      by_side(l, r, d, t, kx, ky, lx, ly, gx, gy, ux, uy, vx, vy, small,
        whole(l, r, d, t, kx, ky, split(l, d, r, t, kx, ky, k), split(l, d, r, t, 1n+kx, 1n+ky, k1)), whole(l, r, d, t, lx, ly, split(l, d, r, t, lx, ly, m), split(l, d, r, t, 1n+lx, 1n+ly, m1)), which(meet(kx, lx), meet(ky, ly), off),
        split(l, d, r, t, gx, gy, g), split(l, d, r, t, ux, uy, u), split(l, d, r, t, vx, vy, v), gk, gl, uk, ul, vk, vl, gu, gv, uv)

# ---- For a print ----

def first_cell(+ps: +List<W.Pipes>, +ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +k: Yes(Z.stands(2n, ts, kx, ky))) -> Yes(K.cell_in(W.around_all(ps, GL.bounds(ts)), kx, ky)):
  Z.around_in(ps, GL.bounds(ts), kx, ky, K.in_box(0n, ts, kx, ky, Z.under(2n, ts, kx, ky, kx, ky, k, K.both(M.inside(kx, kx, 2n), M.inside(ky, ky, 2n), K.first_in(kx), K.first_in(ky)))))

def last_cell(+ps: +List<W.Pipes>, +ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +k: Yes(Z.stands(2n, ts, kx, ky))) -> Yes(K.cell_in(W.around_all(ps, GL.bounds(ts)), 1n+kx, 1n+ky)):
  Z.around_in(ps, GL.bounds(ts), 1n+kx, 1n+ky, K.in_box(0n, ts, 1n+kx, 1n+ky, Z.under(2n, ts, kx, ky, 1n+kx, 1n+ky, k, K.both(M.inside(1n+kx, kx, 2n), M.inside(1n+ky, ky, 2n), K.corner_in(kx), K.corner_in(ky)))))

def block_out(+j: Nat, +ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, +ap: Yes(G.apart(G.shift(ts))), +a: Yes(Nat.is_lt(0n, j)), +b: Yes(Nat.is_lt(j, 3n)), +k: Yes(Z.stands(2n, ts, kx, ky)), +h: Yes(K.has(j, ts, x, y))) -> Out(kx, ky, x, y):
  K.never(M.inside(x, kx, 2n) && M.inside(y, ky, 2n), i => K.not_there(0n, j, ts, x, y, ap, a, b, Z.under(2n, ts, kx, ky, x, y, k, i), h))

def pipe_out(+ps: +List<W.Pipes>, +ts: +List<G.Tile>, +zs: +List<G.Tile>, +kx: Nat, +ky: Nat, +vx: Nat, +vy: Nat, +h: Yes(G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), List.append(&2, G.Tile, G.shift(ts), zs)))),
  +v: Le(1n, K.cover(G.shift(W.feet(ps)), Game.Link{4n+vx, 4n+vy})), +k: Yes(Z.stands(2n, ts, kx, ky))) -> Out(kx, ky, vx, vy):
  K.never(M.inside(vx, kx, 2n) && M.inside(vy, ky, 2n), i => Z.dry_there(0n, ps, ts, zs, vx, vy, h, v, Z.under(2n, ts, kx, ky, vx, vy, k, i)))

def crowded(+ps: +List<W.Pipes>, +ts: +List<G.Tile>, +zs: +List<G.Tile>, two: Two(ts), nd: Z.Node(ts), gv: Z.Gives(ts), pp: Z.Piped(ps, GL.bounds(ts)),
  +h: Yes(G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), List.append(&2, G.Tile, G.shift(ts), zs)))), +small: Yes(Nat.is_lt(F.area_of(W.around_all(ps, GL.bounds(ts))), 12n))) -> Empty:
  (+kx, t1) = two
  (+ky, t2) = t1
  (+lx, t3) = t2
  (+ly, t4) = t3
  (+km, off) = t4
  (+gx, n1) = nd
  (+gy, +g) = n1
  (+ux, o1) = gv
  (+uy, +u) = o1
  (+vx, v1) = pp
  (+vy, v2) = v1
  (+vin, +v) = v2
  +k = {M.fst(Yes(Z.stands(2n, ts, kx, ky)), Yes(Z.stands(2n, ts, lx, ly)), km) : Yes(Z.stands(2n, ts, kx, ky))}
  +m = {M.snd(Yes(Z.stands(2n, ts, kx, ky)), Yes(Z.stands(2n, ts, lx, ly)), km) : Yes(Z.stands(2n, ts, lx, ly))}
  +b = {GL.bounds(ts) : B.Bounds}
  +c = {W.around_all(ps, b) : B.Bounds}
  +ap = {K.apart_front(G.shift(ts), zs, Z.apart_back(G.shift(W.feet(ps)), List.append(&2, G.Tile, G.shift(ts), zs), h)) : Yes(G.apart(G.shift(ts)))}
  no_room(c, kx, ky, lx, ly, gx, gy, ux, uy, vx, vy, small, off,
    first_cell(ps, ts, kx, ky, k), last_cell(ps, ts, kx, ky, k), first_cell(ps, ts, lx, ly, m), last_cell(ps, ts, lx, ly, m),
    Z.around_in(ps, b, gx, gy, K.in_box(1n, ts, gx, gy, g)), Z.around_in(ps, b, ux, uy, K.in_box(2n, ts, ux, uy, u)), vin,
    block_out(1n, ts, kx, ky, gx, gy, ap, {==}, {==}, k, g), block_out(1n, ts, lx, ly, gx, gy, ap, {==}, {==}, m, g),
    block_out(2n, ts, kx, ky, ux, uy, ap, {==}, {==}, k, u), block_out(2n, ts, lx, ly, ux, uy, ap, {==}, {==}, m, u),
    pipe_out(ps, ts, zs, kx, ky, vx, vy, h, v, k), pipe_out(ps, ts, zs, lx, ly, vx, vy, h, v, m),
    Z.off(1n, 2n, ts, gx, gy, ux, uy, ap, {==}, {==}, g, u), Z.off_pipe(1n, ps, ts, zs, gx, gy, vx, vy, h, v, g), Z.off_pipe(2n, ps, ts, zs, ux, uy, vx, vy, h, v, u))

def twelve_go(+ps: +List<W.Pipes>, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, k: Z.Kept(Rs.separating(), ps, ts, ins, outs, grid), +some: Yes(Nat.is_lt(1n, GL.makers(ts))), +small: Yes(Nat.is_lt(F.area_of(W.around_all(ps, GL.bounds(ts))), 12n))) -> Empty:
  (a, k1) = k
  (+kn, mk) = a
  (b, k2) = k1
  (so, ok) = b
  (c, d) = k2
  (pw, nd) = c
  (+h, pp) = d
  crowded(ps, ts, Z.rest_of(ts, ins, outs, grid), two_in(ts, kn, some, K.apart_front(G.shift(ts), Z.rest_of(ts, ins, outs, grid), Z.apart_back(G.shift(W.feet(ps)), List.append(&2, G.Tile, G.shift(ts), Z.rest_of(ts, ins, outs, grid)), h))), Z.node(2n, ts, grid, Z.separator_in(ts, kn, mk), pw, nd), Z.gives(outs, ts, so, ok), Z.piped(ps, GL.bounds(ts), pp), h, small)

# EVERY PRINT WITH TWO SEPARATORS OR MORE HAS 12 TILES OR MORE: for every goal and sorting, every
# request and any number of copies, with small and large power nodes.
law two_separators:
  for +goal: Maybe<&2, Nat>
  for +want: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for p: L.Plan
  for +n: Nat
  for +h: Yes(L.legal(L.Ask{Rs.separating(), [Rs.separator_mix()], Rs.separator_drinks(), goal, want, bs, there}, p, n))
  for +some: Yes(Nat.is_lt(1n, GL.makers(G.tiles_of(L.dry(p)))))
  Le(12n, Z.area(p))

def two_separators(goal, want, bs, there, p, n, h, some):
  match p:
    case L.Plan{W.Wet{G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}, +ps, +ss}, +sorts}:
      +w = {W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss} : W.Wet}
      +a = {L.Ask{Rs.separating(), [Rs.separator_mix()], Rs.separator_drinks(), goal, want, bs, there} : L.Ask}
      +dry = {GL.legal(L.dry(L.Plan{w, sorts}), GL.split(L.request(a), Nat.sub(n, 1n))) : Bool}
      +h1 = {K.right(L.marked(a, L.Plan{w, sorts}), W.plumbed(L.order(a), w, n) && dry, h) : Yes(W.plumbed(L.order(a), w, n) && dry)}
      Z.ended12(Nat.is_le(12n, F.area_of(W.around_all(ps, GL.bounds(ts)))), F.area_of(W.around_all(ps, GL.bounds(ts))), {==}, small =>
        twelve_go(ps, ts, ins, outs, grid, Z.kept(Rs.separating(), M.share(want, Nat.sub(n, 1n)), GL.shares(bs, Nat.sub(n, 1n)), ps, ss, wide, high, ts, ins, outs, grid, 1n, R.Rate{7n, 2n}, [12n], [],
          K.right(W.plumbed(L.order(a), w, n), dry, h1),
          K.left(W.laid(Rs.separator_drinks(), w), W.enough(Rs.separator_drinks(), ss, there, M.share(want, Nat.sub(n, 1n)), Nat.sub(n, 1n)), K.left(W.plumbed(L.order(a), w, n), dry, h1))), some, small))
