import Base
import ./Arith.bend as A
import ./Best.bend as Best
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as P

# Best.TrialBound: every layout that Machine.trial accepts covers a tight box
# of at least 8 tiles and costs at least 66 items.
#
# The trial asks for one node, a smelter, and east-facing belts at three cells
# of the box: (left, bottom), (left, bottom + 1) and (right, bottom), with
# left < right. Each tile is weighed: a smelter 4 tiles and 55 items, a node
# 1 and 8, a belt 1 for each of the three cells it sits on, which is at most
# one. So no tile weighs more than its footprint or its price, and the
# weights add up to at least 4 + 1 + 3 = 8 and 55 + 8 + 3 = 66. Footprints
# don't overlap (Place.separate), so they fit in the box (Place.packed).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# Weights
# -------

# sv for a smelter, nv for a node, 0 for a belt.
def core(t: Game.Tile, +sv: Nat, +nv: Nat) -> Nat:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b:
        case Game.Smelter{}:
          sv
        case Game.Node{}:
          nv
        case Game.Conveyor{}:
          0n
        case Game.Titanium{}:
          0n

def cores(ts: +List<Game.Tile>, +sv: Nat, +nv: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case +t <> us:
      Nat.add(core(t, sv, nv), cores(us, sv, nv))

# A belt on the cell (i, j), in Machine.find's coordinates (shifted by one).
def hit(t: Game.Tile, +i: Nat, +j: Nat) -> Bool:
  match t:
    case Game.Tile{b, +tx, +ty, r, ls}:
      match b:
        case Game.Smelter{}:
          False{}
        case Game.Node{}:
          False{}
        case Game.Conveyor{}:
          Bool.and(M.inside(i, 1n+tx, 1n), M.inside(j, 1n+ty, 1n))
        case Game.Titanium{}:
          Bool.and(M.inside(i, 1n+tx, 1n), M.inside(j, 1n+ty, 1n))

def hits(ts: +List<Game.Tile>, +i: Nat, +j: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case +t <> us:
      Nat.add(P.bit(hit(t, i, j)), hits(us, i, j))

# One tile's weight, for the box with corners left, bottom and right.
def weight(+t: Game.Tile, +sv: Nat, +nv: Nat, +l: Nat, +b: Nat, +r: Nat) -> Nat:
  Nat.add(core(t, sv, nv), Nat.add(P.bit(hit(t, 1n+l, 1n+b)),
    Nat.add(P.bit(hit(t, 1n+l, 2n+b)), P.bit(hit(t, 1n+r, 1n+b)))))

# The weights of all tiles, summed part by part.
def weights(+ts: +List<Game.Tile>, +sv: Nat, +nv: Nat, +l: Nat, +b: Nat, +r: Nat) -> Nat:
  Nat.add(cores(ts, sv, nv), Nat.add(hits(ts, 1n+l, 1n+b),
    Nat.add(hits(ts, 1n+l, 2n+b), hits(ts, 1n+r, 1n+b))))

# Rearranging sums
# ----------------

def swap_in(-a: Nat, -x: Nat, -y: Nat, e: {x == y : Nat}) -> {Nat.add(a, x) == Nat.add(a, y) : Nat}:
  Equal.cong(Nat, Nat, n => Nat.add(a, n), x, y, e)

def regroup(+c: Nat, +x: Nat, +y: Nat, +z: Nat, +cc: Nat, +xx: Nat, +yy: Nat, +zz: Nat) ->
    {Nat.add(Nat.add(c, Nat.add(x, Nat.add(y, z))), Nat.add(cc, Nat.add(xx, Nat.add(yy, zz)))) ==
      Nat.add(Nat.add(c, cc), Nat.add(Nat.add(x, xx), Nat.add(Nat.add(y, yy), Nat.add(z, zz)))) : Nat}:
  Equal.trans(Nat,
    Nat.add(Nat.add(c, Nat.add(x, Nat.add(y, z))), Nat.add(cc, Nat.add(xx, Nat.add(yy, zz)))),
    Nat.add(Nat.add(c, cc), Nat.add(Nat.add(x, Nat.add(y, z)), Nat.add(xx, Nat.add(yy, zz)))),
    Nat.add(Nat.add(c, cc), Nat.add(Nat.add(x, xx), Nat.add(Nat.add(y, yy), Nat.add(z, zz)))),
    P.swap4(c, Nat.add(x, Nat.add(y, z)), cc, Nat.add(xx, Nat.add(yy, zz))),
    swap_in(Nat.add(c, cc), Nat.add(Nat.add(x, Nat.add(y, z)), Nat.add(xx, Nat.add(yy, zz))),
      Nat.add(Nat.add(x, xx), Nat.add(Nat.add(y, yy), Nat.add(z, zz))),
      Equal.trans(Nat,
        Nat.add(Nat.add(x, Nat.add(y, z)), Nat.add(xx, Nat.add(yy, zz))),
        Nat.add(Nat.add(x, xx), Nat.add(Nat.add(y, z), Nat.add(yy, zz))),
        Nat.add(Nat.add(x, xx), Nat.add(Nat.add(y, yy), Nat.add(z, zz))),
        P.swap4(x, Nat.add(y, z), xx, Nat.add(yy, zz)),
        swap_in(Nat.add(x, xx), Nat.add(Nat.add(y, z), Nat.add(yy, zz)),
          Nat.add(Nat.add(y, yy), Nat.add(z, zz)), P.swap4(y, z, yy, zz)))))

law weights_cons:
  for +t: Game.Tile
  for +us: +List<Game.Tile>
  for +sv: Nat
  for +nv: Nat
  for +l: Nat
  for +b: Nat
  for +r: Nat
  {Nat.add(weight(t, sv, nv, l, b, r), weights(us, sv, nv, l, b, r)) == weights(t <> us, sv, nv, l, b, r) : Nat}

def weights_cons(t, us, sv, nv, l, b, r):
  regroup(core(t, sv, nv), P.bit(hit(t, 1n+l, 1n+b)), P.bit(hit(t, 1n+l, 2n+b)), P.bit(hit(t, 1n+r, 1n+b)),
    cores(us, sv, nv), hits(us, 1n+l, 1n+b), hits(us, 1n+l, 2n+b), hits(us, 1n+r, 1n+b))

# A belt sits on at most one of the three cells
# ---------------------------------------------

law inside_one:
  for +a: Nat
  for +f: Nat
  for +e: Yes(M.inside(a, f, 1n))
  {a == f : Nat}

def inside_one(a, f, e):
  A.le_antisym(a, f,
    A.succ_le_of_lt(a, 1n+f,
      %A.add_comm(f, 1n) : Yes(Nat.is_lt(a, _))
      P.and_r(Nat.is_le(f, a), Nat.is_lt(a, Nat.add(f, 1n)), e)),
    P.and_l(Nat.is_le(f, a), Nat.is_lt(a, Nat.add(f, 1n)), e))

def succ_ne(+n: Nat, e: {1n+n == n : Nat}) -> Empty:
  match n:
    case 0n:
      A.succ_zero(0n, e)
    case 1n++p:
      succ_ne(p, A.succ_inj(1n+p, p, e))

def at_x(+i: Nat, +j: Nat, +tx: Nat, +ty: Nat, e: Yes(Bool.and(M.inside(i, 1n+tx, 1n), M.inside(j, 1n+ty, 1n)))) ->
    {i == 1n+tx : Nat}:
  inside_one(i, 1n+tx, P.and_l(M.inside(i, 1n+tx, 1n), M.inside(j, 1n+ty, 1n), e))

def at_y(+i: Nat, +j: Nat, +tx: Nat, +ty: Nat, e: Yes(Bool.and(M.inside(i, 1n+tx, 1n), M.inside(j, 1n+ty, 1n)))) ->
    {j == 1n+ty : Nat}:
  inside_one(j, 1n+ty, P.and_r(M.inside(i, 1n+tx, 1n), M.inside(j, 1n+ty, 1n), e))

# Two of the cells share a column and lie one row apart.
def rows_apart(+b: Nat, +ty: Nat, x: {1n+b == 1n+ty : Nat}, y: {2n+b == 1n+ty : Nat}) -> Empty:
  succ_ne(1n+b, Equal.trans(Nat, 2n+b, 1n+ty, 1n+b, y, Equal.sym(Nat, 1n+b, 1n+ty, x)))

# Two share a row and lie in columns left < right.
def cols_apart(+l: Nat, +r: Nat, +tx: Nat, lt: Yes(Nat.is_lt(l, r)), x: {1n+l == 1n+tx : Nat},
    y: {1n+r == 1n+tx : Nat}) -> Empty:
  A.lt_not_le(l, r, lt,
    A.le_of_eq(r, l, A.succ_inj(r, l, Equal.trans(Nat, 1n+r, 1n+tx, 1n+l, y, Equal.sym(Nat, 1n+l, 1n+tx, x)))))

def one_of(a: Bool, b: Bool, c: Bool, ab: Yes(a) -> Yes(b) -> Empty, ac: Yes(a) -> Yes(c) -> Empty,
    bc: Yes(b) -> Yes(c) -> Empty) -> Yes(Nat.is_le(Nat.add(P.bit(a), Nat.add(P.bit(b), P.bit(c))), 1n)):
  match a b c:
    case False{} False{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} True{} True{}:
      Empty.absurd(Yes(Nat.is_le(2n, 1n)), bc({==}, {==}))
    case True{} False{} False{}:
      {==}
    case True{} False{} True{}:
      Empty.absurd(Yes(Nat.is_le(2n, 1n)), ac({==}, {==}))
    case True{} True{} False{}:
      Empty.absurd(Yes(Nat.is_le(2n, 1n)), ab({==}, {==}))
    case True{} True{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), ab({==}, {==}))

def on(+tx: Nat, +ty: Nat, +i: Nat, +j: Nat) -> Bool:
  Bool.and(M.inside(i, 1n+tx, 1n), M.inside(j, 1n+ty, 1n))

law belt_once:
  for +tx: Nat
  for +ty: Nat
  for +l: Nat
  for +b: Nat
  for +r: Nat
  for lt: Yes(Nat.is_lt(l, r))
  Yes(Nat.is_le(Nat.add(P.bit(on(tx, ty, 1n+l, 1n+b)), Nat.add(P.bit(on(tx, ty, 1n+l, 2n+b)),
    P.bit(on(tx, ty, 1n+r, 1n+b)))), 1n))

def belt_once(tx, ty, l, b, r, lt):
  one_of(on(tx, ty, 1n+l, 1n+b), on(tx, ty, 1n+l, 2n+b), on(tx, ty, 1n+r, 1n+b),
    p => q => rows_apart(b, ty, at_y(1n+l, 1n+b, tx, ty, p), at_y(1n+l, 2n+b, tx, ty, q)),
    p => q => cols_apart(l, r, tx, lt, at_x(1n+l, 1n+b, tx, ty, p), at_x(1n+r, 1n+b, tx, ty, q)),
    p => q => rows_apart(b, ty, at_y(1n+r, 1n+b, tx, ty, q), at_y(1n+l, 2n+b, tx, ty, p)))

# No tile weighs more than its footprint or its price
# ---------------------------------------------------

law tile_area:
  for +t: Game.Tile
  for +l: Nat
  for +b: Nat
  for +r: Nat
  for lt: Yes(Nat.is_lt(l, r))
  Yes(Nat.is_le(weight(t, 4n, 1n, l, b, r), Nat.mul(P.extent(t), P.extent(t))))

def tile_area(t, l, b, r, lt):
  match t:
    case Game.Tile{k, +tx, +ty, rot, ls}:
      match k:
        case Game.Smelter{}:
          {==}
        case Game.Node{}:
          {==}
        case Game.Conveyor{}:
          belt_once(tx, ty, l, b, r, lt)
        case Game.Titanium{}:
          belt_once(tx, ty, l, b, r, lt)

law tile_cost:
  for +t: Game.Tile
  for +l: Nat
  for +b: Nat
  for +r: Nat
  for lt: Yes(Nat.is_lt(l, r))
  Yes(Nat.is_le(weight(t, 55n, 8n, l, b, r), P.price(t)))

def tile_cost(t, l, b, r, lt):
  match t:
    case Game.Tile{k, +tx, +ty, rot, ls}:
      match k:
        case Game.Smelter{}:
          {==}
        case Game.Node{}:
          {==}
        case Game.Conveyor{}:
          belt_once(tx, ty, l, b, r, lt)
        case Game.Titanium{}:
          A.le_trans(weight(Game.Tile{Game.Titanium{}, tx, ty, rot, ls}, 55n, 8n, l, b, r), 1n, 3n,
            belt_once(tx, ty, l, b, r, lt), {==})

law area_weights:
  for ts: +List<Game.Tile>
  for +l: Nat
  for +b: Nat
  for +r: Nat
  for +lt: Yes(Nat.is_lt(l, r))
  Yes(Nat.is_le(weights(ts, 4n, 1n, l, b, r), P.area_sum(ts)))

def area_weights(ts, l, b, r, lt):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %weights_cons(t, us, 4n, 1n, l, b, r) : Yes(Nat.is_le(_, P.area_sum(t <> us)))
      A.add_le_add(weight(t, 4n, 1n, l, b, r), Nat.mul(P.extent(t), P.extent(t)),
        weights(us, 4n, 1n, l, b, r), P.area_sum(us), tile_area(t, l, b, r, lt), area_weights(us, l, b, r, lt))

law cost_weights:
  for ts: +List<Game.Tile>
  for +l: Nat
  for +b: Nat
  for +r: Nat
  for +lt: Yes(Nat.is_lt(l, r))
  Yes(Nat.is_le(weights(ts, 55n, 8n, l, b, r), P.cost_sum(ts)))

def cost_weights(ts, l, b, r, lt):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %weights_cons(t, us, 55n, 8n, l, b, r) : Yes(Nat.is_le(_, P.cost_sum(t <> us)))
      A.add_le_add(weight(t, 55n, 8n, l, b, r), P.price(t),
        weights(us, 55n, 8n, l, b, r), P.cost_sum(us), tile_cost(t, l, b, r, lt), cost_weights(us, l, b, r, lt))

# The weights reach 8 and 66
# --------------------------

law node_core:
  for ts: +List<Game.Tile>
  for +sv: Nat
  for +nv: Nat
  for h: Yes(Nat.is_lt(0n, M.count_nodes(ts)))
  Yes(Nat.is_le(nv, cores(ts, sv, nv)))

def node_core(ts, sv, nv, h):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(nv, 0n)), A.false_true(h))
    case Con{Game.Tile{k, x, y, r, ls}, +us}:
      match k:
        case Game.Node{}:
          A.le_add_r(nv, cores(us, sv, nv))
        case Game.Smelter{}:
          A.le_trans(nv, cores(us, sv, nv), Nat.add(sv, cores(us, sv, nv)),
            node_core(us, sv, nv, h), A.le_add_l(sv, cores(us, sv, nv)))
        case Game.Conveyor{}:
          node_core(us, sv, nv, h)
        case Game.Titanium{}:
          node_core(us, sv, nv, h)

law smelter_core:
  for ts: +List<Game.Tile>
  for +sv: Nat
  for +nv: Nat
  for h: Yes(Nat.is_lt(0n, M.count_smelters(ts)))
  Yes(Nat.is_le(sv, cores(ts, sv, nv)))

def smelter_core(ts, sv, nv, h):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(sv, 0n)), A.false_true(h))
    case Con{Game.Tile{k, x, y, r, ls}, +us}:
      match k:
        case Game.Smelter{}:
          A.le_add_r(sv, cores(us, sv, nv))
        case Game.Node{}:
          A.le_trans(sv, cores(us, sv, nv), Nat.add(nv, cores(us, sv, nv)),
            smelter_core(us, sv, nv, h), A.le_add_l(nv, cores(us, sv, nv)))
        case Game.Conveyor{}:
          smelter_core(us, sv, nv, h)
        case Game.Titanium{}:
          smelter_core(us, sv, nv, h)

law both_core:
  for ts: +List<Game.Tile>
  for +sv: Nat
  for +nv: Nat
  for hs: Yes(Nat.is_lt(0n, M.count_smelters(ts)))
  for hn: Yes(Nat.is_lt(0n, M.count_nodes(ts)))
  Yes(Nat.is_le(Nat.add(sv, nv), cores(ts, sv, nv)))

def both_core(ts, sv, nv, hs, hn):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(Nat.add(sv, nv), 0n)), A.false_true(hs))
    case Con{Game.Tile{k, x, y, r, ls}, +us}:
      match k:
        case Game.Smelter{}:
          A.add_le_add_l(sv, nv, cores(us, sv, nv), node_core(us, sv, nv, hn))
        case Game.Node{}:
          %A.add_comm(nv, sv) : Yes(Nat.is_le(_, Nat.add(nv, cores(us, sv, nv))))
          A.add_le_add_l(nv, sv, cores(us, sv, nv), smelter_core(us, sv, nv, hs))
        case Game.Conveyor{}:
          both_core(us, sv, nv, hs, hn)
        case Game.Titanium{}:
          both_core(us, sv, nv, hs, hn)

# What Machine.find finds on a cell, hits counts.
def found_at(c: Bool, +k: Game.Block, +rot: Game.Rot, +tx: Nat, +ty: Nat, +ls: +List<Game.Link>,
    +us: +List<Game.Tile>, +n: Nat, +i: Nat, +j: Nat,
    e: {Bool.and(M.inside(i, 1n+tx, Game.size(k)), M.inside(j, 1n+ty, Game.size(k))) == c : Bool},
    h: Yes(Maybe.is_some(&2, Nat, M.port_of(M.find.if(c, M.Spot{n, k, 1n+tx, 1n+ty, rot},
      u => M.find(us, 1n+n, i, j))))),
    ih: Yes(Maybe.is_some(&2, Nat, M.port_of(M.find(us, 1n+n, i, j)))) -> Yes(Nat.is_lt(0n, hits(us, i, j)))) ->
    Yes(Nat.is_lt(0n, hits(Game.Tile{k, tx, ty, rot, ls} <> us, i, j))):
  match c:
    case False{}:
      A.lt_le_trans(0n, hits(us, i, j), Nat.add(P.bit(hit(Game.Tile{k, tx, ty, rot, ls}, i, j)), hits(us, i, j)),
        ih(h), A.le_add_l(P.bit(hit(Game.Tile{k, tx, ty, rot, ls}, i, j)), hits(us, i, j)))
    case True{}:
      match k:
        case Game.Smelter{}:
          Empty.absurd(Yes(Nat.is_lt(0n, Nat.add(0n, hits(us, i, j)))), A.false_true(h))
        case Game.Node{}:
          Empty.absurd(Yes(Nat.is_lt(0n, Nat.add(0n, hits(us, i, j)))), A.false_true(h))
        case Game.Conveyor{}:
          %Equal.sym(Bool, Bool.and(M.inside(i, 1n+tx, 1n), M.inside(j, 1n+ty, 1n)), True{}, e) :
            Yes(Nat.is_lt(0n, Nat.add(P.bit(_), hits(us, i, j))))
          {==}
        case Game.Titanium{}:
          %Equal.sym(Bool, Bool.and(M.inside(i, 1n+tx, 1n), M.inside(j, 1n+ty, 1n)), True{}, e) :
            Yes(Nat.is_lt(0n, Nat.add(P.bit(_), hits(us, i, j))))
          {==}

law found:
  for ts: +List<Game.Tile>
  for +n: Nat
  for +i: Nat
  for +j: Nat
  for h: Yes(Maybe.is_some(&2, Nat, M.port_of(M.find(ts, n, i, j))))
  Yes(Nat.is_lt(0n, hits(ts, i, j)))

def found(ts, n, i, j, h):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_lt(0n, 0n)), A.false_true(h))
    case Con{Game.Tile{+k, +tx, +ty, +rot, +ls}, +us}:
      found_at(Bool.and(M.inside(i, 1n+tx, Game.size(k)), M.inside(j, 1n+ty, Game.size(k))),
        k, rot, tx, ty, ls, us, n, i, j, {==}, h, g => found(us, 1n+n, i, j, g))

def one_le(+x: Nat, h: Yes(Nat.is_lt(0n, x))) -> Yes(Nat.is_le(1n, x)):
  A.succ_le_of_lt(0n, x, h)

# The weights of a trial's tiles, for any of its boxes.
def heavy(+sv: Nat, +nv: Nat, +l: Nat, +b: Nat, +r: Nat, +ts: +List<Game.Tile>,
    hs: Yes(Nat.is_lt(0n, M.count_smelters(ts))), hn: Yes(Nat.is_lt(0n, M.count_nodes(ts))),
    p1: Yes(M.is_port(ts, l, b)), p2: Yes(M.is_port(ts, l, 1n+b)), p3: Yes(M.is_port(ts, r, b))) ->
    Yes(Nat.is_le(Nat.add(Nat.add(sv, nv), 3n), weights(ts, sv, nv, l, b, r))):
  A.add_le_add(Nat.add(sv, nv), cores(ts, sv, nv), 3n,
    Nat.add(hits(ts, 1n+l, 1n+b), Nat.add(hits(ts, 1n+l, 2n+b), hits(ts, 1n+r, 1n+b))),
    both_core(ts, sv, nv, hs, hn),
    A.add_le_add(1n, hits(ts, 1n+l, 1n+b), 2n, Nat.add(hits(ts, 1n+l, 2n+b), hits(ts, 1n+r, 1n+b)),
      one_le(hits(ts, 1n+l, 1n+b), found(ts, 0n, 1n+l, 1n+b, p1)),
      A.add_le_add(1n, hits(ts, 1n+l, 2n+b), 1n, hits(ts, 1n+r, 1n+b),
        one_le(hits(ts, 1n+l, 2n+b), found(ts, 0n, 1n+l, 2n+b, p2)),
        one_le(hits(ts, 1n+r, 1n+b), found(ts, 0n, 1n+r, 1n+b, p3)))))

def Floor(-ts: +List<Game.Tile>) -> Type:
  Yes(Nat.is_le(8n, P.area_sum(ts))) & Yes(Nat.is_le(66n, P.cost_sum(ts)))

def boxed(x: M.Box, +ts: +List<Game.Tile>, +hs: Yes(Nat.is_lt(0n, M.count_smelters(ts))),
    +hn: Yes(Nat.is_lt(0n, M.count_nodes(ts))), +p: Yes(M.ports(ts, x))) -> Floor(ts):
  match x:
    case M.Box{+l, +b, +r}:
      +lt = P.and_l(Nat.is_lt(l, r), Bool.and(M.is_port(ts, l, b), Bool.and(M.is_port(ts, l, 1n+b), M.is_port(ts, r, b))), p)
      +ps = P.and_r(Nat.is_lt(l, r), Bool.and(M.is_port(ts, l, b), Bool.and(M.is_port(ts, l, 1n+b), M.is_port(ts, r, b))), p)
      +p1 = P.and_l(M.is_port(ts, l, b), Bool.and(M.is_port(ts, l, 1n+b), M.is_port(ts, r, b)), ps)
      +qs = P.and_r(M.is_port(ts, l, b), Bool.and(M.is_port(ts, l, 1n+b), M.is_port(ts, r, b)), ps)
      +p2 = P.and_l(M.is_port(ts, l, 1n+b), M.is_port(ts, r, b), qs)
      +p3 = P.and_r(M.is_port(ts, l, 1n+b), M.is_port(ts, r, b), qs)
      (A.le_trans(8n, weights(ts, 4n, 1n, l, b, r), P.area_sum(ts),
          heavy(4n, 1n, l, b, r, ts, hs, hn, p1, p2, p3), area_weights(ts, l, b, r, lt)),
        A.le_trans(66n, weights(ts, 55n, 8n, l, b, r), P.cost_sum(ts),
          heavy(55n, 8n, l, b, r, ts, hs, hn, p1, p2, p3), cost_weights(ts, l, b, r, lt)))

def one_node(+ts: +List<Game.Tile>, +one: Yes(Nat.is_eq(M.count_nodes(ts), 1n))) ->
    Yes(Nat.is_lt(0n, M.count_nodes(ts))):
  %Equal.sym(Nat, M.count_nodes(ts), 1n, A.eq_of_is_eq(M.count_nodes(ts), 1n, one)) : Yes(Nat.is_lt(0n, _))
  {==}

law trial_floor:
  for +ts: +List<Game.Tile>
  for +e: Yes(M.trial.tiles(ts))
  Floor(ts)

def trial_floor(ts, e):
  +one = P.and_l(Nat.is_eq(M.count_nodes(ts), 1n),
    Bool.and(Nat.is_lt(0n, M.count_smelters(ts)), M.ports(ts, M.box_of(ts))), e)
  +rest = P.and_r(Nat.is_eq(M.count_nodes(ts), 1n),
    Bool.and(Nat.is_lt(0n, M.count_smelters(ts)), M.ports(ts, M.box_of(ts))), e)
  hn = one_node(ts, one)
  boxed(M.box_of(ts), ts,
    P.and_l(Nat.is_lt(0n, M.count_smelters(ts)), M.ports(ts, M.box_of(ts)), rest), hn,
    P.and_r(Nat.is_lt(0n, M.count_smelters(ts)), M.ports(ts, M.box_of(ts)), rest))

# The law
# -------

def boxes(+l: Game.Layout, +sep: Yes(P.separate(P.tiles(l))), f: Floor(P.tiles(l))) ->
    Yes(Nat.is_le(8n, Nat.mul(P.w(l), P.h(l)))) & Yes(Nat.is_le(66n, P.items(l))):
  (area, cost) = f
  (A.le_trans(8n, P.area_sum(P.tiles(l)), Nat.mul(P.w(l), P.h(l)), area, P.packed(P.tiles(l), sep)), cost)

def bound_go(+l: Game.Layout, +e: Yes(M.trial(l))) ->
    Yes(Nat.is_le(8n, Nat.mul(P.w(l), P.h(l)))) & Yes(Nat.is_le(66n, P.items(l))):
  +pl = P.and_l(P.placeable(l), M.trial.tiles(P.tiles(l)), e)
  sep = P.and_r(Nat.is_le(P.h(l), Game.max_side()), P.separate(P.tiles(l)),
    P.and_r(Nat.is_le(P.w(l), Game.max_side()), Bool.and(Nat.is_le(P.h(l), Game.max_side()), P.separate(P.tiles(l))),
      P.and_r(P.filled(P.tiles(l)), Bool.and(Nat.is_le(P.w(l), Game.max_side()),
        Bool.and(Nat.is_le(P.h(l), Game.max_side()), P.separate(P.tiles(l)))), pl)))
  boxes(l, sep, trial_floor(P.tiles(l), P.and_r(P.placeable(l), M.trial.tiles(P.tiles(l)), e)))

# Best.TrialBound, proved.
def bound() -> Best.TrialBound():
  +l => +e => bound_go(l, e)
