import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./FloorDoors.bend as Dr
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorGround.bend as U
import ./FloorLimit.bend as Li
import ./FloorMade.bend as D
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorSlope.bend as Sl
import ./FloorTouch.bend as T
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./Rate.bend as Rate

# A SIZE LIMIT FOR EVERY NUMBER OF MACHINES (size), in the form GenBest.Size
# that the laws about best prints take. It is the larger of two: what a scan of
# all boxes found for 1, 2, 3 .. machines (rows), and what FloorSlope says for
# any number of them.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- The limit ----

# The scan's limit for m machines; past the last row that row's own, as more
# machines need no less.
def row(rows: +List<Nat>, m: Nat) -> Nat:
  match rows m:
    case Nil{} m:
      0n
    case Con{a, r} 0n:
      0n
    case Con{a, Nil{}} 1n+p:
      a
    case Con{a, Con{b, r}} 1n+0n:
      a
    case Con{a, Con{b, r}} 2n+p:
      row(b <> r, 1n+p)

def limit(+rows: +List<Nat>, +u: Nat, +power: Bool, +m: Nat) -> Nat:
  Nat.max(row(rows, m), F.ceil(Sl.quarters(m, 1n+u, R.bit(power)), 3n))

# No box smaller than the rows say has room for i, 1+i .. machines (FloorTouch).
def scanned(rows: +List<Nat>, +j: T.Job, +i: Nat) -> Bool:
  match rows:
    case Nil{}:
      True{}
    case Con{+a, r}:
      Bool.and(T.shut_all(a, a, j, i, a), scanned(r, j, 1n+i))

# ---- For a legal design ----

def max_le(a: Nat, b: Nat, c: Nat, x: Le(a, c), y: Le(b, c)) -> Le(Nat.max(a, b), c):
  match a b c:
    case 0n b c:
      y
    case 1n+p 0n c:
      x
    case 1n+p 1n+q 0n:
      Empty.absurd(Le(1n+Nat.max(p, q), 0n), M.clash(x))
    case 1n+p 1n+q 1n+r:
      max_le(p, q, r, x, y)

def by_rows(rows: +List<Nat>, +i: Nat, m: Nat, +its: +List<Nat>, +q: L.Request, +w: Yes(Nat.is_lt(0n, Rate.num(L.wanted_of(q)))), +iy: Yes(Dr.inputs(its, L.recipe_of(q))), +d: G.Design, +u: Nat, +power: Bool, +z: Yes(Li.alike(G.makers_of(L.recipe_of(q)), 1n+u, power)), +h: Yes(L.legal(d, q)),
  +y: Yes(scanned(rows, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 1n+i)), +t: Le(1n+Nat.add(i, m), V.touched(d))) -> Le(row(rows, 1n+m), U.area(d)):
  match rows m:
    case Nil{} m:
      A.zero_le(U.area(d))
    case Con{+a, Nil{}} +m:
      Dr.ground_doors(its, q, d, u, power, i, a, R.and_l(T.shut_all(a, a, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 1n+i, a), scanned(Nil{}, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 2n+i), y), z, h, A.le_trans(1n+i, 1n+Nat.add(i, m), V.touched(d), A.le_add_r(i, m), t), w, iy)
    case Con{+a, Con{+b, +s}} 0n:
      Dr.ground_doors(its, q, d, u, power, i, a, R.and_l(T.shut_all(a, a, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 1n+i, a), scanned(b <> s, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 2n+i), y), z, h, (%A.add_zero(i) : Le(1n+_, V.touched(d)); t), w, iy)
    case Con{+a, Con{+b, +s}} 1n++p:
      by_rows(b <> s, 1n+i, p, its, q, w, iy, d, u, power, z, h, R.and_r(T.shut_all(a, a, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 1n+i, a), scanned(b <> s, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 2n+i), y), (%A.add_succ(i, p) : Le(1n+_, V.touched(d)); t))

# its: different items that the recipe takes from outside.
# m machines or more of the legal design d touch a carrying block.
law by_touched:
  for +rows: +List<Nat>
  for +m: Nat
  for +its: +List<Nat>
  for +q: L.Request
  for +w: Yes(Nat.is_lt(0n, Rate.num(L.wanted_of(q))))
  for +iy: Yes(Dr.inputs(its, L.recipe_of(q)))
  for +d: G.Design
  for +u: Nat
  for +power: Bool
  for +z: Yes(Li.alike(G.makers_of(L.recipe_of(q)), 1n+u, power))
  for +h: Yes(L.legal(d, q))
  for +y: Yes(scanned(rows, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 1n))
  for +t: Le(1n+m, V.touched(d))
  Le(limit(rows, u, power, 1n+m), U.area(d))

def by_touched(rows, m, its, q, w, iy, d, u, power, z, h, y, t):
  max_le(row(rows, 1n+m), F.ceil(Sl.quarters(1n+m, 1n+u, R.bit(power)), 3n), U.area(d),
    by_rows(rows, 0n, m, its, q, w, iy, d, u, power, z, h, y, t),
    F.ceil_least(Sl.quarters(1n+m, 1n+u, R.bit(power)), 3n, U.area(d), Li.ground_slope(q, d, u, power, m, z, h, t)))

# ---- How many machines a request needs ----

# What one machine of kind k makes a second.
def speed(+k: FF.Orb) -> Rate.Rate:
  Rate.Rate{Nat.mul(60n, D.count(k)), A.pred(D.ticks(k))}

def turn(+sx: Nat, +y: Nat, +k: Nat, +c: Nat, +u: Nat) -> {Nat.mul(Nat.mul(sx, y), Nat.mul(k, Nat.mul(c, u))) == Nat.mul(u, Nat.mul(Nat.mul(sx, c), Nat.mul(k, y))) : Nat}:
  +g = {Nat.mul(sx, Nat.mul(c, Nat.mul(k, Nat.mul(y, u)))) : Nat}
  +a1 = {A.mul_assoc(sx, y, Nat.mul(k, Nat.mul(c, u))) : {Nat.mul(Nat.mul(sx, y), Nat.mul(k, Nat.mul(c, u))) == Nat.mul(sx, Nat.mul(y, Nat.mul(k, Nat.mul(c, u)))) : Nat}}
  +a2 = {Equal.trans(Nat, Nat.mul(y, Nat.mul(k, Nat.mul(c, u))), Nat.mul(k, Nat.mul(y, Nat.mul(c, u))), Nat.mul(k, Nat.mul(c, Nat.mul(y, u))), X.turn3(y, k, Nat.mul(c, u)),
    Equal.cong(Nat, Nat, z => Nat.mul(k, z), Nat.mul(y, Nat.mul(c, u)), Nat.mul(c, Nat.mul(y, u)), X.turn3(y, c, u))) : {Nat.mul(y, Nat.mul(k, Nat.mul(c, u))) == Nat.mul(k, Nat.mul(c, Nat.mul(y, u))) : Nat}}
  +a3 = {Equal.trans(Nat, Nat.mul(y, Nat.mul(k, Nat.mul(c, u))), Nat.mul(k, Nat.mul(c, Nat.mul(y, u))), Nat.mul(c, Nat.mul(k, Nat.mul(y, u))), a2, X.turn3(k, c, Nat.mul(y, u))) : {Nat.mul(y, Nat.mul(k, Nat.mul(c, u))) == Nat.mul(c, Nat.mul(k, Nat.mul(y, u))) : Nat}}
  +l = {Equal.trans(Nat, Nat.mul(Nat.mul(sx, y), Nat.mul(k, Nat.mul(c, u))), Nat.mul(sx, Nat.mul(y, Nat.mul(k, Nat.mul(c, u)))), g, a1, Equal.cong(Nat, Nat, z => Nat.mul(sx, z), Nat.mul(y, Nat.mul(k, Nat.mul(c, u))), Nat.mul(c, Nat.mul(k, Nat.mul(y, u))), a3)) :
    {Nat.mul(Nat.mul(sx, y), Nat.mul(k, Nat.mul(c, u))) == g : Nat}}
  +b1 = {A.mul_comm(u, Nat.mul(Nat.mul(sx, c), Nat.mul(k, y))) : {Nat.mul(u, Nat.mul(Nat.mul(sx, c), Nat.mul(k, y))) == Nat.mul(Nat.mul(Nat.mul(sx, c), Nat.mul(k, y)), u) : Nat}}
  +b2 = {A.mul_assoc(Nat.mul(sx, c), Nat.mul(k, y), u) : {Nat.mul(Nat.mul(Nat.mul(sx, c), Nat.mul(k, y)), u) == Nat.mul(Nat.mul(sx, c), Nat.mul(Nat.mul(k, y), u)) : Nat}}
  +b3 = {A.mul_assoc(sx, c, Nat.mul(Nat.mul(k, y), u)) : {Nat.mul(Nat.mul(sx, c), Nat.mul(Nat.mul(k, y), u)) == Nat.mul(sx, Nat.mul(c, Nat.mul(Nat.mul(k, y), u))) : Nat}}
  +b4 = {Equal.cong(Nat, Nat, z => Nat.mul(sx, Nat.mul(c, z)), Nat.mul(Nat.mul(k, y), u), Nat.mul(k, Nat.mul(y, u)), A.mul_assoc(k, y, u)) : {Nat.mul(sx, Nat.mul(c, Nat.mul(Nat.mul(k, y), u))) == g : Nat}}
  +r = {Equal.trans(Nat, Nat.mul(u, Nat.mul(Nat.mul(sx, c), Nat.mul(k, y))), Nat.mul(Nat.mul(Nat.mul(sx, c), Nat.mul(k, y)), u), g, b1,
    Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(sx, c), Nat.mul(k, y)), u), Nat.mul(Nat.mul(sx, c), Nat.mul(Nat.mul(k, y), u)), g, b2,
      Equal.trans(Nat, Nat.mul(Nat.mul(sx, c), Nat.mul(Nat.mul(k, y), u)), Nat.mul(sx, Nat.mul(c, Nat.mul(Nat.mul(k, y), u))), g, b3, b4))) : {Nat.mul(u, Nat.mul(Nat.mul(sx, c), Nat.mul(k, y))) == g : Nat}}
  Equal.trans(Nat, Nat.mul(Nat.mul(sx, y), Nat.mul(k, Nat.mul(c, u))), g, Nat.mul(u, Nat.mul(Nat.mul(sx, c), Nat.mul(k, y))), l, Equal.sym(Nat, Nat.mul(u, Nat.mul(Nat.mul(sx, c), Nat.mul(k, y))), g, r))

# Whole machines: what each of n copies must make takes no more than u.
def whole(+a: Nat, +p: Nat, +e: Nat, k: FF.Orb, +u: Nat, some: Yes(Bool.and(Nat.is_lt(0n, D.count(k)), Nat.is_lt(0n, D.ticks(k)))), y: X.Fits(Rate.per_tick(Rate.Rate{a, p}), 1n+e, k, u)) ->
    Le(Best.makers_for(M.share(Rate.Rate{a, p}, e), speed(k)), u):
  match k:
    case FF.Orb{goal, 1n++c, 1n++t, whole}:
      F.ceil_least(Nat.mul(a, 1n+t), A.pred(Nat.mul(Nat.mul(60n, 1n+c), Nat.mul(1n+e, 1n+p))), u,
        (%turn(60n, 1n+p, 1n+e, 1n+c, u) : Le(Nat.mul(a, 1n+t), _); y))
    case FF.Orb{goal, 0n, +t, whole}:
      Empty.absurd(Le(Best.makers_for(M.share(Rate.Rate{a, p}, e), speed(FF.Orb{goal, 0n, t, whole})), u), M.clash(some))
    case FF.Orb{goal, 1n++c, 0n, whole}:
      Empty.absurd(Le(Best.makers_for(M.share(Rate.Rate{a, p}, e), speed(FF.Orb{goal, 1n+c, 0n, whole})), u), M.clash(some))

# The same with the machines that touch a carrying block.
def touched_enough(+q: L.Request, +d: G.Design, +n: Nat, +k: FF.Orb, +sg: Yes(X.single(L.recipe_of(q), k)), +one: Yes(V.one_step(L.recipe_of(q))), +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), h: L.works(q, d, n)) ->
    X.Fits(Rate.per_tick(L.wanted_of(q)), n, k, V.touched(d)):
  (+le, kp) = h
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +g = {G.goal_of(L.recipe_of(q)) : Nat}
  +bu = {N.busy_of(X.begin(q, d, l), g) : Nat}
  +rt = {Rate.per_tick(L.wanted_of(q)) : Rate.Rate}
  +c = {D.count(k) : Nat}
  A.le_trans(Nat.mul(Rate.num(rt), D.ticks(k)), Nat.mul(Rate.den(rt), Nat.mul(n, Nat.mul(c, bu))), Nat.mul(Rate.den(rt), Nat.mul(n, Nat.mul(c, V.touched(d)))),
    X.enough(q, d, n, l, g, k, sg, ev, ck, (le, kp)),
    A.mul_le_mul_l(Rate.den(rt), Nat.mul(n, Nat.mul(c, bu)), Nat.mul(n, Nat.mul(c, V.touched(d))), A.mul_le_mul_l(n, Nat.mul(c, bu), Nat.mul(c, V.touched(d)), A.mul_le_mul_l(c, bu, V.touched(d),
      V.busy_touched(L.recipe_of(q), d, M.Nominal{}, l, one, (%X.split_same(q, Nat.sub(n, 1n)) : Yes(L.all_known(G.tiles_of(d), _)); X.known_of(L.split(q, Nat.sub(n, 1n)), d, le)))))))

# ---- The size limit ----

def area_same(b: B.Bounds) -> {Nat.mul(U.wide(b), U.high(b)) == F.area_of(b) : Nat}:
  match b:
    case B.Bounds{x0, y0, x1, y1}:
      {==}

def by_need(m: Nat, +rows: +List<Nat>, +its: +List<Nat>, +q: L.Request, +w: Yes(Nat.is_lt(0n, Rate.num(L.wanted_of(q)))), +iy: Yes(Dr.inputs(its, L.recipe_of(q))), +d: G.Design, +u: Nat, +power: Bool, +z: Yes(Li.alike(G.makers_of(L.recipe_of(q)), 1n+u, power)), +h: Yes(L.legal(d, q)),
  +y: Yes(scanned(rows, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 1n)), p: Yes(Nat.is_lt(0n, m)), t: Le(m, V.touched(d))) -> Le(limit(rows, u, power, m), Best.area(d)):
  match m:
    case 0n:
      Empty.absurd(Le(limit(rows, u, power, 0n), Best.area(d)), M.clash(p))
    case 1n++j:
      %area_same(L.bounds(G.tiles_of(d))) : Le(limit(rows, u, power, 1n+j), _)
      by_touched(rows, j, its, q, w, iy, d, u, power, z, h, y, t)

def fast(k: FF.Orb, y: Yes(Bool.and(Nat.is_lt(0n, D.count(k)), Nat.is_lt(0n, D.ticks(k))))) -> Up.positive(speed(k)):
  match k:
    case FF.Orb{goal, 1n+c, t, whole}:
      {==}
    case FF.Orb{goal, 0n, +t, whole}:
      Empty.absurd(Up.positive(speed(FF.Orb{goal, 0n, t, whole})), M.clash(y))

def size_go(+r: G.Recipe, +a: Nat, +p: Nat, +bs: +List<Rate.Rate>, +d: G.Design, n: Nat, +k: FF.Orb, +rows: +List<Nat>, +its: +List<Nat>, +iy: Yes(Dr.inputs(its, r)), +u: Nat, +power: Bool, +sg: Yes(X.single(r, k)), +one: Yes(V.one_step(r)), +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)),
  +some: Yes(Bool.and(Nat.is_lt(0n, D.count(k)), Nat.is_lt(0n, D.ticks(k)))), +z: Yes(Li.alike(G.makers_of(r), 1n+u, power)), +y: Yes(scanned(rows, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 1n)),
  +want: Yes(Nat.is_lt(0n, a)), pn: Yes(Nat.is_lt(0n, n)), h: L.works(L.Request{r, Rate.Rate{a, p}, bs}, d, n)) -> Le(limit(rows, u, power, Best.makers_for(M.share(Rate.Rate{a, p}, Nat.sub(n, 1n)), speed(k))), Best.area(d)):
  match n:
    case 0n:
      Empty.absurd(Le(limit(rows, u, power, Best.makers_for(M.share(Rate.Rate{a, p}, 0n), speed(k))), Best.area(d)), M.clash(pn))
    case 1n++e:
      (+le, kp) = h
      +q = {L.Request{r, Rate.Rate{a, p}, bs} : L.Request}
      +w2 = {M.share(Rate.Rate{a, p}, e) : Rate.Rate}
      %Equal.sym(Nat, Nat.sub(1n+e, 1n), e, F.less_one(e)) : Le(limit(rows, u, power, Best.makers_for(M.share(Rate.Rate{a, p}, _), speed(k))), Best.area(d))
      by_need(Best.makers_for(w2, speed(k)), rows, its, L.split(q, Nat.sub(1n+e, 1n)), want, iy, d, u, power, z, le, y,
        Best.some_maker(w2, speed(k), want),
        whole(a, p, e, k, V.touched(d), some, touched_enough(q, d, 1n+e, k, sg, one, ev, ck, (le, kp))))

def size_rate(w: Rate.Rate, +r: G.Recipe, +bs: +List<Rate.Rate>, +d: G.Design, +n: Nat, +k: FF.Orb, +rows: +List<Nat>, +its: +List<Nat>, +iy: Yes(Dr.inputs(its, r)), +u: Nat, +power: Bool, +sg: Yes(X.single(r, k)), +one: Yes(V.one_step(r)), +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)),
  +some: Yes(Bool.and(Nat.is_lt(0n, D.count(k)), Nat.is_lt(0n, D.ticks(k)))), +z: Yes(Li.alike(G.makers_of(r), 1n+u, power)), +y: Yes(scanned(rows, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 1n)),
  want: Up.positive(w), pn: Yes(Nat.is_lt(0n, n)), h: L.works(L.Request{r, w, bs}, d, n)) -> Le(limit(rows, u, power, Best.makers_for(M.share(w, Nat.sub(n, 1n)), speed(k))), Best.area(d)):
  match w:
    case Rate.Rate{+a, +p}:
      size_go(r, a, p, bs, d, n, k, rows, its, iy, u, power, sg, one, ev, ck, some, z, y, want, pn, h)

# THE SIZE LIMIT. r: a recipe with one kind of machine, k, 1+u wide, with or
# without power. its: the items from
# outside. All arguments but r, k, rows, its, u and power are {==}.
law size:
  for +r: G.Recipe
  for +k: FF.Orb
  for +rows: +List<Nat>
  for +its: +List<Nat>
  for +iy: Yes(Dr.inputs(its, r))
  for +u: Nat
  for +power: Bool
  for +sg: Yes(X.single(r, k))
  for +one: Yes(V.one_step(r))
  for +ev: Yes(O.even(k))
  for +ck: Yes(FF.clock(k))
  for +some: Yes(Bool.and(Nat.is_lt(0n, D.count(k)), Nat.is_lt(0n, D.ticks(k))))
  for +z: Yes(Li.alike(G.makers_of(r), 1n+u, power))
  for +y: Yes(scanned(rows, T.Job{u, power, 1n+Dr.len_of(its), False{}}, 1n))
  Best.Size(r, speed(k), m => limit(rows, u, power, m))

def size(r, k, rows, its, iy, u, power, sg, one, ev, ck, some, z, y):
  +w => +bs => +d => +n => want => pn => h => size_rate(w, r, bs, d, n, k, rows, its, iy, u, power, sg, one, ev, ck, some, z, y, want, pn, h)

# The same with the number of ports given as po, so that the kernel can compare
# the scan's type with y's as it is written, without going through the scan again.
law size_ports:
  for +r: G.Recipe
  for +k: FF.Orb
  for +rows: +List<Nat>
  for +its: +List<Nat>
  for +iy: Yes(Dr.inputs(its, r))
  for +po: Nat
  for +pe: {po == 1n+Dr.len_of(its) : Nat}
  for +u: Nat
  for +power: Bool
  for +sg: Yes(X.single(r, k))
  for +one: Yes(V.one_step(r))
  for +ev: Yes(O.even(k))
  for +ck: Yes(FF.clock(k))
  for +some: Yes(Bool.and(Nat.is_lt(0n, D.count(k)), Nat.is_lt(0n, D.ticks(k))))
  for +z: Yes(Li.alike(G.makers_of(r), 1n+u, power))
  for +y: Yes(scanned(rows, T.Job{u, power, po, False{}}, 1n))
  Best.Size(r, speed(k), m => limit(rows, u, power, m))

def size_ports(r, k, rows, its, iy, po, pe, u, power, sg, one, ev, ck, some, z, y):
  size(r, k, rows, its, iy, u, power, sg, one, ev, ck, some, z, (%pe : Yes(scanned(rows, T.Job{u, power, _, False{}}, 1n)); y))
