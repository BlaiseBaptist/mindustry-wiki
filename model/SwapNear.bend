import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Swap.bend as Sw
import ./SwapStep.bend as St

# Two neighbours in the file change places: what stands on a tile (find_at), and
# the neighbours of a block (near_at) are the same with the two numbers changed;
# only the neighbours' order may differ. recode gives a code for that order.

# ---- Numbers ----

# i + k, the way a walk through a list counts.
def from(i: Nat, k: Nat) -> Nat:
  match i:
    case 0n:
      k
    case 1n+i:
      from(i, 1n+k)

def from_up(i: Nat, k: Nat) -> {from(i, 1n+k) == 1n+from(i, k) : Nat}:
  match i:
    case 0n:
      {==}
    case 1n+i:
      from_up(i, 1n+k)

def from_zero(i: Nat) -> {from(i, 0n) == i : Nat}:
  match i:
    case 0n:
      {==}
    case 1n++i:
      Equal.trans(Nat, from(i, 1n), 1n+from(i, 0n), 1n+i, from_up(i, 0n), Equal.cong(Nat, Nat, n => 1n+n, from(i, 0n), i, from_zero(i)))

def no_less(k: Nat, h: M.Yes(Nat.is_lt(k, 0n))) -> Empty:
  match k:
    case 0n:
      M.clash(h)
    case 1n+k:
      M.clash(h)

def low(z: Nat, k: Nat, h: M.Yes(Nat.is_lt(k, z))) -> {Sw.no(z, k) == k : Nat}:
  match z k:
    case 0n +k:
      Empty.absurd({Sw.no(0n, k) == k : Nat}, no_less(k, h))
    case 1n+z 0n:
      {==}
    case 1n++z 1n++k:
      Equal.cong(Nat, Nat, n => 1n+n, Sw.no(z, k), k, low(z, k, h))

def high(z: Nat, k: Nat, h: M.Yes(Nat.is_le(2n+z, k))) -> {Sw.no(z, k) == k : Nat}:
  match z k:
    case 0n 0n:
      Empty.absurd({Sw.no(0n, 0n) == 0n : Nat}, M.clash(h))
    case 0n 1n:
      Empty.absurd({Sw.no(0n, 1n) == 1n : Nat}, M.clash(h))
    case 0n 2n+k:
      {==}
    case 1n+z 0n:
      Empty.absurd({Sw.no(1n+z, 0n) == 0n : Nat}, M.clash(h))
    case 1n++z 1n++k:
      Equal.cong(Nat, Nat, n => 1n+n, Sw.no(z, k), k, high(z, k, h))

def first_no(z: Nat) -> {Sw.no(z, z) == 1n+z : Nat}:
  match z:
    case 0n:
      {==}
    case 1n++z:
      Equal.cong(Nat, Nat, n => 1n+n, Sw.no(z, z), 1n+z, first_no(z))

def second_no(z: Nat) -> {Sw.no(z, 1n+z) == z : Nat}:
  match z:
    case 0n:
      {==}
    case 1n++z:
      Equal.cong(Nat, Nat, n => 1n+n, Sw.no(z, 1n+z), z, second_no(z))

# ---- What covers a tile ----

def up_spot(m: Maybe<&2, B.Spot>) -> Maybe<&2, B.Spot>:
  match m:
    case None{}:
      None{}
    case Some{B.Spot{k, t}}:
      Some{B.Spot{1n+k, t}}

def spotted(z: Nat, m: Maybe<&2, B.Spot>) -> Maybe<&2, B.Spot>:
  match m:
    case None{}:
      None{}
    case Some{B.Spot{k, t}}:
      Some{B.Spot{Sw.no(z, k), t}}

def hit_up(yes: Bool, +k: Nat, +t: B.Tile, +a: Maybe<&2, B.Spot>, +b: Maybe<&2, B.Spot>, e: {a == up_spot(b) : Maybe<&2, B.Spot>}) ->
    {B.hit(yes, 1n+k, t, u => a) == up_spot(B.hit(yes, k, t, u => b)) : Maybe<&2, B.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def find_up(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) -> {B.find(ts, 1n+k, x, y) == up_spot(B.find(ts, k, x, y)) : Maybe<&2, B.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      hit_up(B.covers(t, x, y), k, t, B.find(r, 2n+k, x, y), B.find(r, 1n+k, x, y), find_up(r, 1n+k, x, y))

# The two that change places don't overlap.
def parted(z: Nat, ts: +List<B.Tile>) -> Bool:
  match z ts:
    case 0n Con{a, Con{b, r}}:
      Bool.not(B.overlap(a, b))
    case 0n ts:
      True{}
    case 1n+z Nil{}:
      True{}
    case 1n+z Con{a, r}:
      parted(z, r)

def side_meets(+x: Nat, +p: Nat, +s: Nat, +q: Nat, +r: Nat, +a: M.Yes(M.inside(x, p, s)), +b: M.Yes(M.inside(x, q, r))) ->
    M.Yes(Nat.is_lt(p, Nat.add(q, r)) && Nat.is_lt(q, Nat.add(p, s))):
  M.joined(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)),
    A.le_lt_trans(p, x, Nat.add(q, r), M.left(Nat.is_le(p, x), Nat.is_lt(x, Nat.add(p, s)), a), M.right(Nat.is_le(q, x), Nat.is_lt(x, Nat.add(q, r)), b)),
    A.le_lt_trans(q, x, Nat.add(p, s), M.left(Nat.is_le(q, x), Nat.is_lt(x, Nat.add(q, r)), b), M.right(Nat.is_le(p, x), Nat.is_lt(x, Nat.add(p, s)), a)))

# Two blocks that cover the same tile overlap.
def both_cover(t: B.Tile, u: B.Tile, +x: Nat, +y: Nat, +a: M.Yes(B.covers(t, x, y)), +b: M.Yes(B.covers(u, x, y))) -> M.Yes(B.overlap(t, u)):
  match t u:
    case B.Tile{+pb, +px, +py, pr, pi, pt, pl} B.Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
      +ax = M.inside(x, px, B.size(pb))
      +ay = M.inside(y, py, B.size(pb))
      +bx = M.inside(x, qx, B.size(qb))
      +by = M.inside(y, qy, B.size(qb))
      M.joined(Nat.is_lt(px, Nat.add(qx, B.size(qb))) && Nat.is_lt(qx, Nat.add(px, B.size(pb))), Nat.is_lt(py, Nat.add(qy, B.size(qb))) && Nat.is_lt(qy, Nat.add(py, B.size(pb))),
        side_meets(x, px, B.size(pb), qx, B.size(qb), M.left(ax, ay, a), M.left(bx, by, b)),
        side_meets(y, py, B.size(pb), qy, B.size(qb), M.right(ax, ay, a), M.right(bx, by, b)))

def not_true(b: Bool, h: M.Yes(b), n: M.Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      M.clash(n)
    case False{}:
      M.clash(h)

def deep(m: Maybe<&2, B.Spot>) -> {up_spot(up_spot(m)) == spotted(0n, up_spot(up_spot(m))) : Maybe<&2, B.Spot>}:
  match m:
    case None{}:
      {==}
    case Some{B.Spot{k, t}}:
      {==}

def two_hits(ca: Bool, cb: Bool, +a: B.Tile, +b: B.Tile, +n: Maybe<&2, B.Spot>, h: M.Yes(ca) -> M.Yes(cb) -> Empty, e: {n == spotted(0n, n) : Maybe<&2, B.Spot>}) ->
    {B.hit(cb, 0n, b, u => B.hit(ca, 1n, a, v => n)) == spotted(0n, B.hit(ca, 0n, a, u => B.hit(cb, 1n, b, v => n))) : Maybe<&2, B.Spot>}:
  match ca cb:
    case True{} True{}:
      Empty.absurd({Some{B.Spot{0n, b}} == Some{B.Spot{1n, a}} : Maybe<&2, B.Spot>}, h({==}, {==}))
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      e

def next_spot(z: Nat, m: Maybe<&2, B.Spot>) -> {up_spot(spotted(z, m)) == spotted(1n+z, up_spot(m)) : Maybe<&2, B.Spot>}:
  match m:
    case None{}:
      {==}
    case Some{B.Spot{k, t}}:
      {==}

def hit_next(yes: Bool, +z: Nat, +t: B.Tile, +a: Maybe<&2, B.Spot>, +b: Maybe<&2, B.Spot>, e: {a == spotted(1n+z, b) : Maybe<&2, B.Spot>}) ->
    {B.hit(yes, 0n, t, u => a) == spotted(1n+z, B.hit(yes, 0n, t, u => b)) : Maybe<&2, B.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def deep_find(+r: +List<B.Tile>, +x: Nat, +y: Nat) -> {B.find(r, 2n, x, y) == up_spot(up_spot(B.find(r, 0n, x, y))) : Maybe<&2, B.Spot>}:
  Equal.trans(Maybe<&2, B.Spot>, B.find(r, 2n, x, y), up_spot(B.find(r, 1n, x, y)), up_spot(up_spot(B.find(r, 0n, x, y))), find_up(r, 1n, x, y),
    Equal.cong(Maybe<&2, B.Spot>, Maybe<&2, B.Spot>, m => up_spot(m), B.find(r, 1n, x, y), up_spot(B.find(r, 0n, x, y)), find_up(r, 0n, x, y)))

law find_at:
  for z: Nat
  for ts: +List<B.Tile>
  for +x: Nat
  for +y: Nat
  for +f: M.Yes(Sw.fits(z, B.Tile, ts))
  for +p: M.Yes(parted(z, ts))
  {B.find(Sw.at(z, B.Tile, ts), 0n, x, y) == spotted(z, B.find(ts, 0n, x, y)) : Maybe<&2, B.Spot>}

def find_at(z, ts, x, y, f, p):
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{+a, Nil{}}:
      Empty.absurd({B.find([a], 0n, x, y) == spotted(0n, B.find([a], 0n, x, y)) : Maybe<&2, B.Spot>}, M.clash(f))
    case 0n Con{+a, Con{+b, +r}}:
      two_hits(B.covers(a, x, y), B.covers(b, x, y), a, b, B.find(r, 2n, x, y), h => g => not_true(B.overlap(a, b), both_cover(a, b, x, y, h, g), p),
        (%Equal.sym(Maybe<&2, B.Spot>, B.find(r, 2n, x, y), up_spot(up_spot(B.find(r, 0n, x, y))), deep_find(r, x, y)) : {_ == spotted(0n, _) : Maybe<&2, B.Spot>}
         deep(B.find(r, 0n, x, y))))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      hit_next(B.covers(a, x, y), z, a, B.find(Sw.at(z, B.Tile, r), 1n, x, y), B.find(r, 1n, x, y),
        Equal.trans(Maybe<&2, B.Spot>, B.find(Sw.at(z, B.Tile, r), 1n, x, y), up_spot(B.find(Sw.at(z, B.Tile, r), 0n, x, y)), spotted(1n+z, B.find(r, 1n, x, y)),
          find_up(Sw.at(z, B.Tile, r), 0n, x, y),
          (%Equal.sym(Maybe<&2, B.Spot>, B.find(Sw.at(z, B.Tile, r), 0n, x, y), spotted(z, B.find(r, 0n, x, y)), find_at(z, r, x, y, f, p)) :
             {up_spot(_) == spotted(1n+z, B.find(r, 1n, x, y)) : Maybe<&2, B.Spot>}
           %Equal.sym(Maybe<&2, B.Spot>, B.find(r, 1n, x, y), up_spot(B.find(r, 0n, x, y)), find_up(r, 0n, x, y)) :
             {up_spot(spotted(z, B.find(r, 0n, x, y))) == spotted(1n+z, _) : Maybe<&2, B.Spot>}
           next_spot(z, B.find(r, 0n, x, y)))))

# ---- Neighbours ----

def ups(ws: +List<B.Way>) -> +List<B.Way>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{B.Way{k, d}, r}:
      B.Way{1n+k, d} <> ups(r)

def way_up(m: Maybe<&2, Game.Rot>, +k: Nat, +a: +List<B.Way>, +b: +List<B.Way>, e: {a == ups(b) : +List<B.Way>}) ->
    {B.way_if(m, 1n+k, a) == ups(B.way_if(m, k, b)) : +List<B.Way>}:
  match m:
    case None{}:
      e
    case Some{+d}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => B.Way{1n+k, d} <> t, a, ups(b), e)

def near_up(qs: +List<B.Tile>, +k: Nat, +p: B.Tile) -> {B.near(qs, 1n+k, p) == ups(B.near(qs, k, p)) : +List<B.Way>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      way_up(B.touching(p, q), k, B.near(r, 2n+k, p), B.near(r, 1n+k, p), near_up(r, 1n+k, p))

# Two neighbours of a list change places, or none.
def atm(m: Maybe<&2, Nat>, ws: +List<B.Way>) -> +List<B.Way>:
  match m:
    case None{}:
      ws
    case Some{j}:
      Sw.at(j, B.Way, ws)

def both(a: Maybe<&2, Game.Rot>, b: Maybe<&2, Game.Rot>) -> Maybe<&2, Nat>:
  match a b:
    case Some{x} Some{y}:
      Some{0n}
    case _ _:
      None{}

def past(a: Maybe<&2, Game.Rot>, m: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match a m:
    case _ None{}:
      None{}
    case None{} Some{j}:
      Some{j}
    case Some{d} Some{j}:
      Some{1n+j}

# Where in p's list of neighbours the two stand that change places, if both touch p.
def spot(z: Nat, qs: +List<B.Tile>, +p: B.Tile) -> Maybe<&2, Nat>:
  match z qs:
    case 0n Con{a, Con{b, r}}:
      both(B.touching(p, a), B.touching(p, b))
    case 0n qs:
      None{}
    case 1n+z Nil{}:
      None{}
    case 1n+z Con{a, r}:
      past(B.touching(p, a), spot(z, r, p))

def ups_deep(ws: +List<B.Way>) -> {ups(ups(ws)) == St.eL_Way(0n, ups(ups(ws))) : +List<B.Way>}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+k, +d}, +r}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => B.Way{2n+k, d} <> t, ups(ups(r)), St.eL_Way(0n, ups(ups(r))), ups_deep(r))

def ups_next(+z: Nat, ws: +List<B.Way>) -> {ups(St.eL_Way(z, ws)) == St.eL_Way(1n+z, ups(ws)) : +List<B.Way>}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+k, +d}, +r}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => B.Way{1n+Sw.no(z, k), d} <> t, ups(St.eL_Way(z, r)), St.eL_Way(1n+z, ups(r)), ups_next(z, r))

def ups_at(j: Nat, ws: +List<B.Way>) -> {ups(Sw.at(j, B.Way, ws)) == Sw.at(j, B.Way, ups(ws)) : +List<B.Way>}:
  match j ws:
    case 0n Nil{}:
      {==}
    case 0n Con{B.Way{k, d}, Nil{}}:
      {==}
    case 0n Con{B.Way{k, d}, Con{B.Way{l, e}, r}}:
      {==}
    case 1n+j Nil{}:
      {==}
    case 1n++j Con{B.Way{+k, +d}, +r}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => B.Way{1n+k, d} <> t, ups(Sw.at(j, B.Way, r)), Sw.at(j, B.Way, ups(r)), ups_at(j, r))

def ups_atm(m: Maybe<&2, Nat>, +ws: +List<B.Way>) -> {ups(atm(m, ws)) == atm(m, ups(ws)) : +List<B.Way>}:
  match m:
    case None{}:
      {==}
    case Some{j}:
      ups_at(j, ws)

def two_ways(a: Maybe<&2, Game.Rot>, b: Maybe<&2, Game.Rot>, +n: +List<B.Way>, +e: {n == St.eL_Way(0n, n) : +List<B.Way>}) ->
    {B.way_if(b, 0n, B.way_if(a, 1n, n)) == St.eL_Way(0n, atm(both(a, b), B.way_if(a, 0n, B.way_if(b, 1n, n)))) : +List<B.Way>}:
  match a b:
    case None{} None{}:
      e
    case None{} Some{+y}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => B.Way{0n, y} <> t, n, St.eL_Way(0n, n), e)
    case Some{+x} None{}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => B.Way{1n, x} <> t, n, St.eL_Way(0n, n), e)
    case Some{+x} Some{+y}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => B.Way{0n, y} <> B.Way{1n, x} <> t, n, St.eL_Way(0n, n), e)

def way_next(a: Maybe<&2, Game.Rot>, m: Maybe<&2, Nat>, +z: Nat, +ws: +List<B.Way>) ->
    {B.way_if(a, 0n, St.eL_Way(1n+z, atm(m, ws))) == St.eL_Way(1n+z, atm(past(a, m), B.way_if(a, 0n, ws))) : +List<B.Way>}:
  match a m:
    case None{} None{}:
      {==}
    case None{} Some{j}:
      {==}
    case Some{d} None{}:
      {==}
    case Some{d} Some{j}:
      {==}

def deep_near(+r: +List<B.Tile>, +p: B.Tile) -> {B.near(r, 2n, p) == ups(ups(B.near(r, 0n, p))) : +List<B.Way>}:
  Equal.trans(+List<B.Way>, B.near(r, 2n, p), ups(B.near(r, 1n, p)), ups(ups(B.near(r, 0n, p))), near_up(r, 1n, p),
    Equal.cong(+List<B.Way>, +List<B.Way>, m => ups(m), B.near(r, 1n, p), ups(B.near(r, 0n, p)), near_up(r, 0n, p)))

law near_at:
  for z: Nat
  for qs: +List<B.Tile>
  for +p: B.Tile
  for +f: M.Yes(Sw.fits(z, B.Tile, qs))
  {B.near(Sw.at(z, B.Tile, qs), 0n, p) == St.eL_Way(z, atm(spot(z, qs, p), B.near(qs, 0n, p))) : +List<B.Way>}

def near_at(z, qs, p, f):
  match z qs:
    case 0n Nil{}:
      {==}
    case 0n Con{+a, Nil{}}:
      Empty.absurd({B.near([a], 0n, p) == St.eL_Way(0n, B.near([a], 0n, p)) : +List<B.Way>}, M.clash(f))
    case 0n Con{+a, Con{+b, +r}}:
      two_ways(B.touching(p, a), B.touching(p, b), B.near(r, 2n, p),
        (%Equal.sym(+List<B.Way>, B.near(r, 2n, p), ups(ups(B.near(r, 0n, p))), deep_near(r, p)) : {_ == St.eL_Way(0n, _) : +List<B.Way>}
         ups_deep(B.near(r, 0n, p))))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      +m = spot(z, r, p)
      +n = B.near(r, 0n, p)
      %Equal.sym(+List<B.Way>, B.near(Sw.at(z, B.Tile, r), 1n, p), ups(B.near(Sw.at(z, B.Tile, r), 0n, p)), near_up(Sw.at(z, B.Tile, r), 0n, p)) :
        {B.way_if(B.touching(p, a), 0n, _) == St.eL_Way(1n+z, atm(past(B.touching(p, a), m), B.way_if(B.touching(p, a), 0n, B.near(r, 1n, p)))) : +List<B.Way>}
      %Equal.sym(+List<B.Way>, B.near(Sw.at(z, B.Tile, r), 0n, p), St.eL_Way(z, atm(m, n)), near_at(z, r, p, f)) :
        {B.way_if(B.touching(p, a), 0n, ups(_)) == St.eL_Way(1n+z, atm(past(B.touching(p, a), m), B.way_if(B.touching(p, a), 0n, B.near(r, 1n, p)))) : +List<B.Way>}
      %Equal.sym(+List<B.Way>, B.near(r, 1n, p), ups(n), near_up(r, 0n, p)) :
        {B.way_if(B.touching(p, a), 0n, ups(St.eL_Way(z, atm(m, n)))) == St.eL_Way(1n+z, atm(past(B.touching(p, a), m), B.way_if(B.touching(p, a), 0n, _))) : +List<B.Way>}
      %Equal.sym(+List<B.Way>, ups(St.eL_Way(z, atm(m, n))), St.eL_Way(1n+z, ups(atm(m, n))), ups_next(z, atm(m, n))) :
        {B.way_if(B.touching(p, a), 0n, _) == St.eL_Way(1n+z, atm(past(B.touching(p, a), m), B.way_if(B.touching(p, a), 0n, ups(n)))) : +List<B.Way>}
      %Equal.sym(+List<B.Way>, ups(atm(m, n)), atm(m, ups(n)), ups_atm(m, n)) :
        {B.way_if(B.touching(p, a), 0n, St.eL_Way(1n+z, _)) == St.eL_Way(1n+z, atm(past(B.touching(p, a), m), B.way_if(B.touching(p, a), 0n, ups(n)))) : +List<B.Way>}
      way_next(B.touching(p, a), m, z, ups(n))

# ---- A code for the other order ----

def nth_map(+z: Nat, ws: +List<B.Way>, c: Nat) -> {B.nth(St.eL_Way(z, ws), c) == St.eM_Way(z, B.nth(ws, c)) : Maybe<&2, B.Way>}:
  match ws c:
    case Nil{} c:
      {==}
    case Con{h, Nil{}} c:
      {==}
    case Con{h, Con{g, t}} 0n:
      {==}
    case Con{h, Con{+g, +t}} 1n+p:
      nth_map(z, g <> t, p)

def drop_map(+z: Nat, ws: +List<B.Way>, c: Nat) -> {B.drop(St.eL_Way(z, ws), c) == St.eL_Way(z, B.drop(ws, c)) : +List<B.Way>}:
  match ws c:
    case Nil{} c:
      {==}
    case Con{h, Nil{}} c:
      {==}
    case Con{h, Con{g, t}} 0n:
      {==}
    case Con{+h, Con{+g, +t}} 1n++p:
      Equal.cong(+List<B.Way>, +List<B.Way>, r => St.e_Way(z, h) <> r, B.drop(St.eL_Way(z, g <> t), p), St.eL_Way(z, B.drop(g <> t, p)), drop_map(z, g <> t, p))

def cons_map(+z: Nat, w: Maybe<&2, B.Way>, +ws: +List<B.Way>) -> {B.cons_way(St.eM_Way(z, w), St.eL_Way(z, ws)) == St.eL_Way(z, B.cons_way(w, ws)) : +List<B.Way>}:
  match w:
    case None{}:
      {==}
    case Some{x}:
      {==}

def permute_map(+z: Nat, cs: +List<Nat>, +ws: +List<B.Way>) -> {B.permute(cs, St.eL_Way(z, ws)) == St.eL_Way(z, B.permute(cs, ws)) : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      %Equal.sym(Maybe<&2, B.Way>, B.nth(St.eL_Way(z, ws), c), St.eM_Way(z, B.nth(ws, c)), nth_map(z, ws, c)) :
        {B.cons_way(_, B.permute(r, B.drop(St.eL_Way(z, ws), c))) == St.eL_Way(z, B.cons_way(B.nth(ws, c), B.permute(r, B.drop(ws, c)))) : +List<B.Way>}
      %Equal.sym(+List<B.Way>, B.drop(St.eL_Way(z, ws), c), St.eL_Way(z, B.drop(ws, c)), drop_map(z, ws, c)) :
        {B.cons_way(St.eM_Way(z, B.nth(ws, c)), B.permute(r, _)) == St.eL_Way(z, B.cons_way(B.nth(ws, c), B.permute(r, B.drop(ws, c)))) : +List<B.Way>}
      %Equal.sym(+List<B.Way>, B.permute(r, St.eL_Way(z, B.drop(ws, c))), St.eL_Way(z, B.permute(r, B.drop(ws, c))), permute_map(z, r, B.drop(ws, c))) :
        {B.cons_way(St.eM_Way(z, B.nth(ws, c)), _) == St.eL_Way(z, B.cons_way(B.nth(ws, c), B.permute(r, B.drop(ws, c)))) : +List<B.Way>}
      cons_map(z, B.nth(ws, c), B.permute(r, B.drop(ws, c)))

# code: which one of ws is the one that c names once places j and j + 1 are changed.
# left: where the two then stand in what is left, if both are.
type Pick is Data:
  Pick{code: Nat, left: Maybe<&2, Nat>}

def deeper(p: Pick) -> Pick:
  match p:
    case Pick{c, None{}}:
      Pick{1n+c, None{}}
    case Pick{c, Some{j}}:
      Pick{1n+c, Some{1n+j}}

def pick(j: Nat, ws: +List<B.Way>, c: Nat) -> Pick:
  match j ws c:
    case 0n Con{a, Con{b, r}} 0n:
      Pick{1n, None{}}
    case 0n Con{a, Con{b, r}} 1n:
      Pick{0n, None{}}
    case 0n Con{a, Con{b, Nil{}}} 2n+k:
      Pick{0n, None{}}
    case 0n Con{a, Con{b, Con{x, s}}} 2n+k:
      Pick{2n+k, Some{0n}}
    case 1n+i Con{a, Con{b, r}} 0n:
      Pick{0n, Some{i}}
    case 1n+i Con{a, Con{b, r}} 1n+k:
      deeper(pick(i, b <> r, k))
    case j ws c:
      Pick{c, None{}}

def code(p: Pick) -> Nat:
  match p:
    case Pick{c, m}:
      c

def left(p: Pick) -> Maybe<&2, Nat>:
  match p:
    case Pick{c, m}:
      m

def some(ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{a, r}:
      True{}

def at_none(j: Nat) -> {Sw.at(j, B.Way, Nil{}) == Nil{} : +List<B.Way>}:
  match j:
    case 0n:
      {==}
    case 1n+j:
      {==}

def at_some(j: Nat, +b: B.Way, r: +List<B.Way>) -> M.Yes(some(Sw.at(j, B.Way, b <> r))):
  match j r:
    case 0n Nil{}:
      {==}
    case 0n Con{x, s}:
      {==}
    case 1n+j r:
      {==}

def nth_zero(a: B.Way, ws: +List<B.Way>) -> {B.nth(a <> ws, 0n) == Some{a} : Maybe<&2, B.Way>}:
  match ws:
    case Nil{}:
      {==}
    case Con{b, r}:
      {==}

def drop_zero(a: B.Way, ws: +List<B.Way>) -> {B.drop(a <> ws, 0n) == ws : +List<B.Way>}:
  match ws:
    case Nil{}:
      {==}
    case Con{b, r}:
      {==}

def nth_more(+a: B.Way, ws: +List<B.Way>, +k: Nat, h: M.Yes(some(ws))) -> {B.nth(a <> ws, 1n+k) == B.nth(ws, k) : Maybe<&2, B.Way>}:
  match ws:
    case Nil{}:
      Empty.absurd({B.nth([a], 1n+k) == B.nth(Nil{}, k) : Maybe<&2, B.Way>}, M.clash(h))
    case Con{b, r}:
      {==}

def drop_more(+a: B.Way, ws: +List<B.Way>, +k: Nat, h: M.Yes(some(ws))) -> {B.drop(a <> ws, 1n+k) == a <> B.drop(ws, k) : +List<B.Way>}:
  match ws:
    case Nil{}:
      Empty.absurd({B.drop([a], 1n+k) == a <> B.drop(Nil{}, k) : +List<B.Way>}, M.clash(h))
    case Con{b, r}:
      {==}

def nth_deeper(p: Pick, +a: B.Way, +b: B.Way, +r: +List<B.Way>) -> {B.nth(b <> r, code(p)) == B.nth(a <> b <> r, code(deeper(p))) : Maybe<&2, B.Way>}:
  match p:
    case Pick{c, None{}}:
      {==}
    case Pick{c, Some{j}}:
      {==}

def drop_deeper(p: Pick, +a: B.Way, +b: B.Way, +r: +List<B.Way>) ->
    {a <> atm(left(p), B.drop(b <> r, code(p))) == atm(left(deeper(p)), B.drop(a <> b <> r, code(deeper(p)))) : +List<B.Way>}:
  match p:
    case Pick{c, None{}}:
      {==}
    case Pick{c, Some{j}}:
      {==}

def pick_nth(j: Nat, ws: +List<B.Way>, c: Nat) -> {B.nth(Sw.at(j, B.Way, ws), c) == B.nth(ws, code(pick(j, ws, c))) : Maybe<&2, B.Way>}:
  match j ws c:
    case 0n Nil{} c:
      {==}
    case 1n+j Nil{} c:
      {==}
    case 0n Con{a, Nil{}} c:
      {==}
    case 1n+j Con{+a, Nil{}} +c:
      %Equal.sym(+List<B.Way>, Sw.at(j, B.Way, Nil{}), Nil{}, at_none(j)) : {B.nth(a <> _, c) == Some{a} : Maybe<&2, B.Way>}
      {==}
    case 0n Con{a, Con{b, Nil{}}} 0n:
      {==}
    case 0n Con{a, Con{b, Con{x, s}}} 0n:
      {==}
    case 0n Con{a, Con{b, Nil{}}} 1n:
      {==}
    case 0n Con{a, Con{b, Con{x, s}}} 1n:
      {==}
    case 0n Con{a, Con{b, Nil{}}} 2n+k:
      {==}
    case 0n Con{a, Con{b, Con{x, s}}} 2n+k:
      {==}
    case 1n+j Con{+a, Con{+b, +r}} 0n:
      nth_zero(a, Sw.at(j, B.Way, b <> r))
    case 1n++j Con{+a, Con{+b, +r}} 1n++k:
      Equal.trans(Maybe<&2, B.Way>, B.nth(a <> Sw.at(j, B.Way, b <> r), 1n+k), B.nth(Sw.at(j, B.Way, b <> r), k), B.nth(a <> b <> r, code(deeper(pick(j, b <> r, k)))),
        nth_more(a, Sw.at(j, B.Way, b <> r), k, at_some(j, b, r)),
        Equal.trans(Maybe<&2, B.Way>, B.nth(Sw.at(j, B.Way, b <> r), k), B.nth(b <> r, code(pick(j, b <> r, k))), B.nth(a <> b <> r, code(deeper(pick(j, b <> r, k)))),
          pick_nth(j, b <> r, k), nth_deeper(pick(j, b <> r, k), a, b, r)))

def pick_drop(j: Nat, ws: +List<B.Way>, c: Nat) ->
    {B.drop(Sw.at(j, B.Way, ws), c) == atm(left(pick(j, ws, c)), B.drop(ws, code(pick(j, ws, c)))) : +List<B.Way>}:
  match j ws c:
    case 0n Nil{} c:
      {==}
    case 1n+j Nil{} c:
      {==}
    case 0n Con{a, Nil{}} c:
      {==}
    case 1n+j Con{+a, Nil{}} +c:
      %Equal.sym(+List<B.Way>, Sw.at(j, B.Way, Nil{}), Nil{}, at_none(j)) : {B.drop(a <> _, c) == Nil{} : +List<B.Way>}
      {==}
    case 0n Con{a, Con{b, Nil{}}} 0n:
      {==}
    case 0n Con{a, Con{b, Con{x, s}}} 0n:
      {==}
    case 0n Con{a, Con{b, Nil{}}} 1n:
      {==}
    case 0n Con{a, Con{b, Con{x, s}}} 1n:
      {==}
    case 0n Con{a, Con{b, Nil{}}} 2n+k:
      {==}
    case 0n Con{a, Con{b, Con{x, s}}} 2n+k:
      {==}
    case 1n+j Con{+a, Con{+b, +r}} 0n:
      drop_zero(a, Sw.at(j, B.Way, b <> r))
    case 1n++j Con{+a, Con{+b, +r}} 1n++k:
      +p = pick(j, b <> r, k)
      Equal.trans(+List<B.Way>, B.drop(a <> Sw.at(j, B.Way, b <> r), 1n+k), a <> B.drop(Sw.at(j, B.Way, b <> r), k), atm(left(deeper(p)), B.drop(a <> b <> r, code(deeper(p)))),
        drop_more(a, Sw.at(j, B.Way, b <> r), k, at_some(j, b, r)),
        Equal.trans(+List<B.Way>, a <> B.drop(Sw.at(j, B.Way, b <> r), k), a <> atm(left(p), B.drop(b <> r, code(p))), atm(left(deeper(p)), B.drop(a <> b <> r, code(deeper(p)))),
          Equal.cong(+List<B.Way>, +List<B.Way>, t => a <> t, B.drop(Sw.at(j, B.Way, b <> r), k), atm(left(p), B.drop(b <> r, code(p))), pick_drop(j, b <> r, k)),
          drop_deeper(p, a, b, r)))

# The code of the change itself.
def turn(j: Nat) -> +List<Nat>:
  match j:
    case 0n:
      [1n]
    case 1n+j:
      0n <> turn(j)

def permute_none(cs: +List<Nat>) -> {B.permute(cs, Nil{}) == Nil{} : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{c, r}:
      permute_none(r)

def turned(j: Nat, ws: +List<B.Way>) -> {B.permute(turn(j), ws) == Sw.at(j, B.Way, ws) : +List<B.Way>}:
  match j ws:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{a, Con{b, Nil{}}}:
      {==}
    case 0n Con{a, Con{b, Con{x, s}}}:
      {==}
    case 1n+j Nil{}:
      permute_none(turn(j))
    case 1n++j Con{+a, Nil{}}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => a <> t, B.permute(turn(j), Nil{}), Sw.at(j, B.Way, Nil{}), turned(j, Nil{}))
    case 1n++j Con{+a, Con{+b, +r}}:
      Equal.cong(+List<B.Way>, +List<B.Way>, t => a <> t, B.permute(turn(j), b <> r), Sw.at(j, B.Way, b <> r), turned(j, b <> r))

def recode(cs: +List<Nat>, m: Maybe<&2, Nat>, +ws: +List<B.Way>) -> +List<Nat>:
  match cs m:
    case cs None{}:
      cs
    case Nil{} Some{j}:
      turn(j)
    case Con{+c, r} Some{+j}:
      +p = pick(j, ws, c)
      code(p) <> recode(r, left(p), B.drop(ws, code(p)))

law recoded:
  for cs: +List<Nat>
  for m: Maybe<&2, Nat>
  for +ws: +List<B.Way>
  {B.permute(cs, atm(m, ws)) == B.permute(recode(cs, m, ws), ws) : +List<B.Way>}

def recoded(cs, m, ws):
  match cs m:
    case Nil{} None{}:
      {==}
    case Con{c, r} None{}:
      {==}
    case Nil{} Some{+j}:
      Equal.sym(+List<B.Way>, B.permute(turn(j), ws), Sw.at(j, B.Way, ws), turned(j, ws))
    case Con{+c, +r} Some{+j}:
      +p = pick(j, ws, c)
      +w = B.drop(ws, code(p))
      %Equal.sym(Maybe<&2, B.Way>, B.nth(Sw.at(j, B.Way, ws), c), B.nth(ws, code(p)), pick_nth(j, ws, c)) :
        {B.cons_way(_, B.permute(r, B.drop(Sw.at(j, B.Way, ws), c))) == B.cons_way(B.nth(ws, code(p)), B.permute(recode(r, left(p), w), w)) : +List<B.Way>}
      %Equal.sym(+List<B.Way>, B.drop(Sw.at(j, B.Way, ws), c), atm(left(p), w), pick_drop(j, ws, c)) :
        {B.cons_way(B.nth(ws, code(p)), B.permute(r, _)) == B.cons_way(B.nth(ws, code(p)), B.permute(recode(r, left(p), w), w)) : +List<B.Way>}
      %recoded(r, left(p), w) : {B.cons_way(B.nth(ws, code(p)), B.permute(r, atm(left(p), w))) == B.cons_way(B.nth(ws, code(p)), _) : +List<B.Way>}
      {==}
