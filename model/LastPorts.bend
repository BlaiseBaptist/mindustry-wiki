import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastSeat.bend as S
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# No two ports share a side of a tile. Each of them puts a block on one and the same cell outside:
# the next one, if the tile under them is a belt, and the one after it, if it isn't.

def over(ts: +List<B.Tile>, +c: Game.Link) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(M.ones(C.over_link(t, c)), over(r, c))

def over_may(t: Maybe<&2, B.Tile>, +c: Game.Link) -> Nat:
  match t:
    case None{}:
      0n
    case Some{t}:
      M.ones(C.over_link(t, c))

def one_true(b: Bool, h: M.Yes(b)) -> {1n == M.ones(b) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      S.false_yes({1n == 0n : Nat}, h)

def over_app(ts: +List<B.Tile>, +us: +List<B.Tile>, +c: Game.Link) -> {over(List.append(&2, B.Tile, ts, us), c) == Nat.add(over(ts, c), over(us, c)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Nat, over(List.append(&2, B.Tile, r, us), c), Nat.add(over(r, c), over(us, c)), over_app(r, us, c)) : {Nat.add(M.ones(C.over_link(t, c)), _) == Nat.add(Nat.add(M.ones(C.over_link(t, c)), over(r, c)), over(us, c)) : Nat}
      Equal.sym(Nat, Nat.add(Nat.add(M.ones(C.over_link(t, c)), over(r, c)), over(us, c)), Nat.add(M.ones(C.over_link(t, c)), Nat.add(over(r, c), over(us, c))), A.add_assoc(M.ones(C.over_link(t, c)), over(r, c), over(us, c)))

# ---- At most one block covers a cell ----

def both_not(z: Bool, h: M.Yes(z), k: M.Yes(Bool.not(z))) -> Empty:
  match z:
    case True{}:
      M.clash(k)
    case False{}:
      M.clash(h)

def none_two(b: Bool, +z: Bool, +k: M.Yes(Bool.not(z)), f: M.Yes(b) -> M.Yes(z)) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, both_not(z, f({==}), k))
    case False{}:
      {==}

def none_over(ts: +List<B.Tile>, +p: B.Tile, +c: Game.Link, +h: M.Yes(C.over_link(p, c)), +k: M.Yes(B.clear_of(ts, p))) -> {over(ts, c) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +kt = {M.left(Bool.not(B.overlap(p, t)), B.clear_of(r, p), k) : M.Yes(Bool.not(B.overlap(p, t)))}
      %Equal.sym(Bool, C.over_link(t, c), False{}, none_two(C.over_link(t, c), B.overlap(p, t), kt, y => C.not_both_over(p, t, c, h, y))) : {Nat.add(M.ones(_), over(r, c)) == 0n : Nat}
      none_over(r, p, c, h, M.right(Bool.not(B.overlap(p, t)), B.clear_of(r, p), k))

def one_go(b: Bool, +n: Nat, +k: M.Yes(Nat.is_le(n, 1n)), f: M.Yes(b) -> {n == 0n : Nat}) -> M.Yes(Nat.is_le(Nat.add(M.ones(b), n), 1n)):
  match b:
    case True{}:
      %Equal.sym(Nat, n, 0n, f({==})) : M.Yes(Nat.is_le(1n+_, 1n))
      {==}
    case False{}:
      k

def one_over(ts: +List<B.Tile>, +c: Game.Link, +k: M.Yes(B.apart(ts))) -> M.Yes(Nat.is_le(over(ts, c), 1n)):
  match ts:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      one_go(C.over_link(p, c), over(r, c), one_over(r, c, M.right(B.clear_of(r, p), B.apart(r), k)), y => none_over(r, p, c, y, M.left(B.clear_of(r, p), B.apart(r), k)))

# ---- The leads in their order ----

def mark(l: B.Lead, +c: Game.Link) -> Nat:
  match l:
    case B.Lead{i, e, at, d, q}:
      M.ones(C.over_link(B.outside(B.Conveyor{}, at, d, None{}), c))

def marks(ls: +List<B.Lead>, +c: Game.Link) -> Nat:
  match ls:
    case Nil{}:
      0n
    case Con{l, r}:
      Nat.add(mark(l, c), marks(r, c))

def over_backs(ls: +List<B.Lead>, +c: Game.Link) -> {over(B.backs(ls), c) == marks(ls, c) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+i, +e, +at, +d, +q}, +r}:
      Equal.cong(Nat, Nat, x => Nat.add(M.ones(C.over_link(B.outside(B.Conveyor{}, at, d, None{}), c)), x), over(B.backs(r), c), marks(r, c), over_backs(r, c))

def marks_app(ts: +List<B.Lead>, +us: +List<B.Lead>, +c: Game.Link) -> {marks(List.append(&2, B.Lead, ts, us), c) == Nat.add(marks(ts, c), marks(us, c)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Nat, marks(List.append(&2, B.Lead, r, us), c), Nat.add(marks(r, c), marks(us, c)), marks_app(r, us, c)) : {Nat.add(mark(t, c), _) == Nat.add(Nat.add(mark(t, c), marks(r, c)), marks(us, c)) : Nat}
      Equal.sym(Nat, Nat.add(Nat.add(mark(t, c), marks(r, c)), marks(us, c)), Nat.add(mark(t, c), Nat.add(marks(r, c), marks(us, c))), A.add_assoc(mark(t, c), marks(r, c), marks(us, c)))

def keep_two(b: Bool, +l: B.Lead, +xs: +List<B.Lead>, +ys: +List<B.Lead>, +n: Nat, +c: Game.Link, +e: {Nat.add(marks(xs, c), marks(ys, c)) == n : Nat}) ->
    {Nat.add(marks(B.keep(Bool.not(Bool.xor(b, True{})), l, xs), c), marks(B.keep(Bool.not(Bool.xor(b, False{})), l, ys), c)) == Nat.add(mark(l, c), n) : Nat}:
  match b:
    case True{}:
      %e : {Nat.add(Nat.add(mark(l, c), marks(xs, c)), marks(ys, c)) == Nat.add(mark(l, c), _) : Nat}
      A.add_assoc(mark(l, c), marks(xs, c), marks(ys, c))
    case False{}:
      %e : {Nat.add(marks(xs, c), Nat.add(mark(l, c), marks(ys, c))) == Nat.add(mark(l, c), _) : Nat}
      A.add_left_comm(marks(xs, c), mark(l, c), marks(ys, c))

def group_two(ls: +List<B.Lead>, +i: M.Item, +c: Game.Link) -> {Nat.add(marks(B.group(ls, i, True{}), c), marks(B.group(ls, i, False{}), c)) == marks(ls, c) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      keep_two(M.same_item(B.lead_item(l), i), l, B.group(r, i, True{}), B.group(r, i, False{}), marks(r, c), c, group_two(r, i, c))

def over_grouped(+ls: +List<B.Lead>, +c: Game.Link) -> {over(B.backs(B.grouped(ls)), c) == marks(ls, c) : Nat}:
  +a = {B.group(ls, B.first_item(ls), True{}) : +List<B.Lead>}
  +b = {B.group(ls, B.first_item(ls), False{}) : +List<B.Lead>}
  Equal.trans(Nat, over(B.backs(B.grouped(ls)), c), marks(B.grouped(ls), c), marks(ls, c), over_backs(B.grouped(ls), c),
    Equal.trans(Nat, marks(B.grouped(ls), c), Nat.add(marks(a, c), marks(b, c)), marks(ls, c), marks_app(a, b, c), group_two(ls, B.first_item(ls), c)))

# ---- What one inlet puts there ----

def belt_at(s: Maybe<&2, B.Spot>) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{B.Spot{k, B.Tile{b, x, y, r, i, to, ls}}}:
      B.is_belt(b)

def far_out(belt: Bool) -> Nat:
  match belt:
    case True{}:
      1n
    case False{}:
      2n

# The cell outside side s of x, y.
def post(+belt: Bool, +x: Nat, +y: Nat, +s: Game.Rot) -> Game.Link:
  B.ahead(x, y, s, far_out(belt))

def fitted(e: B.Entry, +belt: Bool) -> Bool:
  match e:
    case B.Direct{}:
      belt
    case B.Pushed{b}:
      Nat.is_eq(1n, B.size(b))
    case B.Beamed{b}:
      Bool.not(belt) && Nat.is_eq(1n, B.size(b))

def fit_belt(a: Bool, +b: B.Block, +h: M.Yes(Nat.is_eq(1n, B.size(b)))) -> M.Yes(fitted(B.belt_entry(a, b), True{})):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def fit_bridge(a: Bool, +b: B.Block, +h: M.Yes(Nat.is_eq(1n, B.size(b)))) -> M.Yes(fitted(B.bridge_entry(a, b), False{})):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def fit_of(b: B.Block, +a: Bool, +bare: Bool, +f: Bool) -> M.Yes(fitted(B.entry_of(b, a, bare, f), B.is_belt(b))):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      fit_belt(a, B.Conveyor{}, {==})
    case B.Titanium{}:
      fit_belt(a, B.Titanium{}, {==})
    case B.Armored{}:
      fit_belt(a, B.Armored{}, {==})
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      fit_bridge(bare, B.Bridge{}, {==})
    case B.Phase{}:
      fit_bridge(bare || f, B.Phase{}, {==})
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def fit_kind(s: Maybe<&2, B.Spot>, +d: Game.Rot, +q: Rate.Rate) -> M.Yes(fitted(B.entry_kind(s, d, q), belt_at(s))):
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+b, x, y, +r, i, +to, ls}}}:
      fit_of(b, P.same_rot(r, B.back(d)), B.no_link(to), B.fast(q))

def self_in(+x: Nat, +n: Nat, +e: M.Yes(Nat.is_eq(1n, n))) -> M.Yes(M.inside(x, x, n)):
  %C.nat_true(1n, n, e) : M.Yes(M.inside(x, x, _))
  M.joined(Nat.is_le(x, x), Nat.is_lt(x, Nat.add(x, 1n)), A.le_refl(x), (%A.add_comm(1n, x) : M.Yes(Nat.is_lt(x, _))
    A.lt_succ(x)))

def stands_on(+b: B.Block, l: Game.Link, +d: Game.Rot, +to: Maybe<&2, Game.Link>, +e: M.Yes(Nat.is_eq(1n, B.size(b)))) -> M.Yes(C.over_link(B.outside(b, l, d, to), l)):
  match l:
    case Game.Link{+x, +y}:
      M.joined(M.inside(x, x, B.size(b)), M.inside(y, y, B.size(b)), self_in(x, B.size(b), e), self_in(y, B.size(b), e))

def led_sum(l: B.Led, +c: Game.Link) -> Nat:
  match l:
    case B.Led{t, m, own}:
      Nat.add(over_may(t, c), mark(m, c))

def led_one(e: B.Entry, belt: Bool, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +d: Game.Rot, +i: M.Item, +q: Rate.Rate, +h: M.Yes(fitted(e, belt))) -> M.Yes(Nat.is_le(1n, led_sum(B.led(e, s, k, x, y, d, i, q), post(belt, x, y, d)))):
  match e belt:
    case B.Direct{} True{}:
      %one_true(C.over_link(B.outside(B.Conveyor{}, B.ahead(x, y, d, 1n), B.back(d), None{}), B.ahead(x, y, d, 1n)), stands_on(B.Conveyor{}, B.ahead(x, y, d, 1n), B.back(d), None{}, {==})) : M.Yes(Nat.is_le(1n, _))
      {==}
    case B.Direct{} False{}:
      S.false_yes(M.Yes(Nat.is_le(1n, led_sum(B.led(B.Direct{}, s, k, x, y, d, i, q), post(False{}, x, y, d)))), h)
    case B.Pushed{+b} True{}:
      %one_true(C.over_link(B.outside(b, B.ahead(x, y, d, 1n), B.back(d), None{}), B.ahead(x, y, d, 1n)), stands_on(b, B.ahead(x, y, d, 1n), B.back(d), None{}, h)) : M.Yes(Nat.is_le(1n, Nat.add(_, M.ones(C.over_link(B.outside(B.Conveyor{}, B.ahead(x, y, d, 2n), B.back(d), None{}), B.ahead(x, y, d, 1n))))))
      A.zero_le(M.ones(C.over_link(B.outside(B.Conveyor{}, B.ahead(x, y, d, 2n), B.back(d), None{}), B.ahead(x, y, d, 1n))))
    case B.Pushed{+b} False{}:
      %one_true(C.over_link(B.outside(B.Conveyor{}, B.ahead(x, y, d, 2n), B.back(d), None{}), B.ahead(x, y, d, 2n)), stands_on(B.Conveyor{}, B.ahead(x, y, d, 2n), B.back(d), None{}, {==})) : M.Yes(Nat.is_le(1n, Nat.add(M.ones(C.over_link(B.outside(b, B.ahead(x, y, d, 1n), B.back(d), None{}), B.ahead(x, y, d, 2n))), _)))
      A.le_add_l(M.ones(C.over_link(B.outside(b, B.ahead(x, y, d, 1n), B.back(d), None{}), B.ahead(x, y, d, 2n))), 1n)
    case B.Beamed{+b} True{}:
      S.false_yes(M.Yes(Nat.is_le(1n, led_sum(B.led(B.Beamed{b}, s, k, x, y, d, i, q), post(True{}, x, y, d)))), h)
    case B.Beamed{+b} False{}:
      %one_true(C.over_link(B.outside(b, B.ahead(x, y, d, 2n), B.back(d), Some{Game.Link{x, y}}), B.ahead(x, y, d, 2n)), stands_on(b, B.ahead(x, y, d, 2n), B.back(d), Some{Game.Link{x, y}}, h)) : M.Yes(Nat.is_le(1n, Nat.add(_, M.ones(C.over_link(B.outside(B.Conveyor{}, B.ahead(x, y, d, 3n), B.back(d), None{}), B.ahead(x, y, d, 2n))))))
      A.zero_le(M.ones(C.over_link(B.outside(B.Conveyor{}, B.ahead(x, y, d, 3n), B.back(d), None{}), B.ahead(x, y, d, 2n))))

# ---- What all of them put there ----

def leads_sum(l: B.Leads, +c: Game.Link) -> Nat:
  match l:
    case B.Leads{es, ls, gs}:
      Nat.add(over(es, c), marks(ls, c))

def sum_cons(t: Maybe<&2, B.Tile>, +es: +List<B.Tile>, +c: Game.Link) -> {over(B.cons_tile(t, es), c) == Nat.add(over_may(t, c), over(es, c)) : Nat}:
  match t:
    case None{}:
      {==}
    case Some{t}:
      {==}

def cross_sum(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Nat.add(Nat.add(a, b), Nat.add(c, d)) == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}:
  Equal.trans(Nat, Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.add(Nat.add(a, c), Nat.add(b, d)), A.add_assoc(a, b, Nat.add(c, d)),
    Equal.trans(Nat, Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.add(a, Nat.add(c, Nat.add(b, d))), Nat.add(Nat.add(a, c), Nat.add(b, d)),
      Equal.cong(Nat, Nat, z => Nat.add(a, z), Nat.add(b, Nat.add(c, d)), Nat.add(c, Nat.add(b, d)), A.add_left_comm(b, c, d)),
      Equal.sym(Nat, Nat.add(Nat.add(a, c), Nat.add(b, d)), Nat.add(a, Nat.add(c, Nat.add(b, d))), A.add_assoc(a, c, Nat.add(b, d)))))

def join_sum(l: B.Led, +k: Nat, r: B.Leads, +c: Game.Link) -> {leads_sum(B.join(l, k, r), c) == Nat.add(led_sum(l, c), leads_sum(r, c)) : Nat}:
  match l r:
    case B.Led{+t, +m, +own} B.Leads{+es, +ls, +gs}:
      %Equal.sym(Nat, over(B.cons_tile(t, es), c), Nat.add(over_may(t, c), over(es, c)), sum_cons(t, es, c)) : {Nat.add(_, Nat.add(mark(m, c), marks(ls, c))) == Nat.add(Nat.add(over_may(t, c), mark(m, c)), Nat.add(over(es, c), marks(ls, c))) : Nat}
      cross_sum(over_may(t, c), over(es, c), mark(m, c), marks(ls, c))

# The inlets, and the outlets, at side s of the site place x, y.
def ins_here(ins: +List<P.Inlet>, +x: Nat, +y: Nat, +s: Game.Rot) -> Nat:
  match ins:
    case Nil{}:
      0n
    case Con{P.Inlet{u, v, d, i, q}, r}:
      Nat.add(M.ones(W.port_here(x, y, s, u, v, d)), ins_here(r, x, y, s))

def outs_here(os: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot) -> Nat:
  match os:
    case Nil{}:
      0n
    case Con{P.Outlet{u, v, d}, r}:
      Nat.add(M.ones(W.port_here(x, y, s, u, v, d)), outs_here(r, x, y, s))

def if_one(b: Bool, +n: Nat, f: M.Yes(b) -> M.Yes(Nat.is_le(1n, n))) -> M.Yes(Nat.is_le(M.ones(b), n)):
  match b:
    case True{}:
      f({==})
    case False{}:
      A.zero_le(n)

def in_here(+us: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +u: Nat, +v: Nat, +d: Game.Rot, +i: M.Item, +q: Rate.Rate, +h: M.Yes(W.port_here(x, y, s, u, v, d))) ->
    M.Yes(Nat.is_le(1n, led_sum(B.led(B.entry_kind(B.find(us, 0n, 4n+u, 4n+v), d, q), B.find(us, 0n, 4n+u, 4n+v), k, 4n+u, 4n+v, d, i, q), post(belt_at(B.find(us, 0n, x, y)), x, y, s)))):
  +hh = {M.right(P.same_rot(s, d), Nat.is_eq(4n+u, x) && Nat.is_eq(4n+v, y), h) : M.Yes(Nat.is_eq(4n+u, x) && Nat.is_eq(4n+v, y))}
  +l = {B.led(B.entry_kind(B.find(us, 0n, 4n+u, 4n+v), d, q), B.find(us, 0n, 4n+u, 4n+v), k, 4n+u, 4n+v, d, i, q) : B.Led}
  %C.nat_true(4n+u, x, M.left(Nat.is_eq(4n+u, x), Nat.is_eq(4n+v, y), hh)) : M.Yes(Nat.is_le(1n, led_sum(l, post(belt_at(B.find(us, 0n, _, y)), _, y, s))))
  %C.nat_true(4n+v, y, M.right(Nat.is_eq(4n+u, x), Nat.is_eq(4n+v, y), hh)) : M.Yes(Nat.is_le(1n, led_sum(l, post(belt_at(B.find(us, 0n, 4n+u, _)), 4n+u, _, s))))
  %Equal.sym(Game.Rot, s, d, C.rot_true(s, d, M.left(P.same_rot(s, d), Nat.is_eq(4n+u, x) && Nat.is_eq(4n+v, y), h))) : M.Yes(Nat.is_le(1n, led_sum(l, post(belt_at(B.find(us, 0n, 4n+u, 4n+v)), 4n+u, 4n+v, _))))
  led_one(B.entry_kind(B.find(us, 0n, 4n+u, 4n+v), d, q), belt_at(B.find(us, 0n, 4n+u, 4n+v)), B.find(us, 0n, 4n+u, 4n+v), k, 4n+u, 4n+v, d, i, q, fit_kind(B.find(us, 0n, 4n+u, 4n+v), d, q))

def ins_sum(ins: +List<P.Inlet>, +us: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +s: Game.Rot) -> M.Yes(Nat.is_le(ins_here(ins, x, y, s), leads_sum(B.leads(ins, us, k), post(belt_at(B.find(us, 0n, x, y)), x, y, s)))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+u, +v, +d, +i, +q}, +r}:
      +c = {post(belt_at(B.find(us, 0n, x, y)), x, y, s) : Game.Link}
      +l = {B.led(B.entry_kind(B.find(us, 0n, 4n+u, 4n+v), d, q), B.find(us, 0n, 4n+u, 4n+v), k, 4n+u, 4n+v, d, i, q) : B.Led}
      +m = {B.leads(r, us, B.next(l, k)) : B.Leads}
      %Equal.sym(Nat, leads_sum(B.join(l, k, m), c), Nat.add(led_sum(l, c), leads_sum(m, c)), join_sum(l, k, m, c)) : M.Yes(Nat.is_le(Nat.add(M.ones(W.port_here(x, y, s, u, v, d)), ins_here(r, x, y, s)), _))
      A.add_le_add(M.ones(W.port_here(x, y, s, u, v, d)), led_sum(l, c), ins_here(r, x, y, s), leads_sum(m, c), if_one(W.port_here(x, y, s, u, v, d), led_sum(l, c), h => in_here(us, k, x, y, s, u, v, d, i, q, h)), ins_sum(r, us, B.next(l, k), x, y, s))

# ---- The outlets ----

def drains_sum(d: B.Drains, +c: Game.Link) -> Nat:
  match d:
    case B.Drains{es, vs}:
      Nat.add(over(es, c), over(vs, c))

# What one outlet puts there.
def drain_sum(direct: Bool, +x: Nat, +y: Nat, +d: Game.Rot, +c: Game.Link) -> Nat:
  match direct:
    case True{}:
      M.ones(C.over_link(B.outside(B.Void{}, B.ahead(x, y, d, 1n), d, None{}), c))
    case False{}:
      Nat.add(M.ones(C.over_link(B.outside(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}), c)), M.ones(C.over_link(B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{}), c)))

def drain_add(direct: Bool, +x: Nat, +y: Nat, +d: Game.Rot, r: B.Drains, +c: Game.Link) -> {drains_sum(B.drain(direct, x, y, d, r), c) == Nat.add(drain_sum(direct, x, y, d, c), drains_sum(r, c)) : Nat}:
  match direct r:
    case True{} B.Drains{+es, +vs}:
      A.add_left_comm(over(es, c), M.ones(C.over_link(B.outside(B.Void{}, B.ahead(x, y, d, 1n), d, None{}), c)), over(vs, c))
    case False{} B.Drains{+es, +vs}:
      cross_sum(M.ones(C.over_link(B.outside(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}), c)), over(es, c), M.ones(C.over_link(B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{}), c)), over(vs, c))

def drain_one(direct: Bool, belt: Bool, +x: Nat, +y: Nat, +d: Game.Rot, +h: M.Yes(Bool.not(direct) || belt)) -> M.Yes(Nat.is_le(1n, drain_sum(direct, x, y, d, post(belt, x, y, d)))):
  match direct belt:
    case True{} True{}:
      %one_true(C.over_link(B.outside(B.Void{}, B.ahead(x, y, d, 1n), d, None{}), B.ahead(x, y, d, 1n)), stands_on(B.Void{}, B.ahead(x, y, d, 1n), d, None{}, {==})) : M.Yes(Nat.is_le(1n, _))
      {==}
    case True{} False{}:
      S.false_yes(M.Yes(Nat.is_le(1n, drain_sum(True{}, x, y, d, post(False{}, x, y, d)))), h)
    case False{} True{}:
      %one_true(C.over_link(B.outside(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}), B.ahead(x, y, d, 1n)), stands_on(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}, {==})) : M.Yes(Nat.is_le(1n, Nat.add(_, M.ones(C.over_link(B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{}), B.ahead(x, y, d, 1n))))))
      A.zero_le(M.ones(C.over_link(B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{}), B.ahead(x, y, d, 1n))))
    case False{} False{}:
      %one_true(C.over_link(B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{}), B.ahead(x, y, d, 2n)), stands_on(B.Void{}, B.ahead(x, y, d, 2n), d, None{}, {==})) : M.Yes(Nat.is_le(1n, Nat.add(M.ones(C.over_link(B.outside(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}), B.ahead(x, y, d, 2n))), _)))
      A.le_add_l(M.ones(C.over_link(B.outside(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}), B.ahead(x, y, d, 2n))), 1n)

def not_and(a: Bool, +b: Bool) -> M.Yes(Bool.not(a && b) || a):
  match a:
    case True{}:
      C.or_r(Bool.not(b), True{}, {==})
    case False{}:
      {==}

def out_belt(s: Maybe<&2, B.Spot>, +d: Game.Rot) -> M.Yes(Bool.not(B.faces_out(s, d)) || belt_at(s)):
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+b, x, y, +r, i, to, ls}}}:
      not_and(B.is_belt(b), P.same_rot(r, d))

def out_here(+us: +List<B.Tile>, +x: Nat, +y: Nat, +s: Game.Rot, +u: Nat, +v: Nat, +d: Game.Rot, +h: M.Yes(W.port_here(x, y, s, u, v, d))) ->
    M.Yes(Nat.is_le(1n, drain_sum(B.faces_out(B.find(us, 0n, 4n+u, 4n+v), d), 4n+u, 4n+v, d, post(belt_at(B.find(us, 0n, x, y)), x, y, s)))):
  +hh = {M.right(P.same_rot(s, d), Nat.is_eq(4n+u, x) && Nat.is_eq(4n+v, y), h) : M.Yes(Nat.is_eq(4n+u, x) && Nat.is_eq(4n+v, y))}
  +f = {B.faces_out(B.find(us, 0n, 4n+u, 4n+v), d) : Bool}
  %C.nat_true(4n+u, x, M.left(Nat.is_eq(4n+u, x), Nat.is_eq(4n+v, y), hh)) : M.Yes(Nat.is_le(1n, drain_sum(f, 4n+u, 4n+v, d, post(belt_at(B.find(us, 0n, _, y)), _, y, s))))
  %C.nat_true(4n+v, y, M.right(Nat.is_eq(4n+u, x), Nat.is_eq(4n+v, y), hh)) : M.Yes(Nat.is_le(1n, drain_sum(f, 4n+u, 4n+v, d, post(belt_at(B.find(us, 0n, 4n+u, _)), 4n+u, _, s))))
  %Equal.sym(Game.Rot, s, d, C.rot_true(s, d, M.left(P.same_rot(s, d), Nat.is_eq(4n+u, x) && Nat.is_eq(4n+v, y), h))) : M.Yes(Nat.is_le(1n, drain_sum(f, 4n+u, 4n+v, d, post(belt_at(B.find(us, 0n, 4n+u, 4n+v)), 4n+u, 4n+v, _))))
  drain_one(f, belt_at(B.find(us, 0n, 4n+u, 4n+v)), 4n+u, 4n+v, d, out_belt(B.find(us, 0n, 4n+u, 4n+v), d))

def outs_sum(os: +List<P.Outlet>, +us: +List<B.Tile>, +x: Nat, +y: Nat, +s: Game.Rot) -> M.Yes(Nat.is_le(outs_here(os, x, y, s), drains_sum(B.drains(os, us), post(belt_at(B.find(us, 0n, x, y)), x, y, s)))):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+u, +v, +d}, +r}:
      +c = {post(belt_at(B.find(us, 0n, x, y)), x, y, s) : Game.Link}
      +f = {B.faces_out(B.find(us, 0n, 4n+u, 4n+v), d) : Bool}
      +m = {B.drains(r, us) : B.Drains}
      %Equal.sym(Nat, drains_sum(B.drain(f, 4n+u, 4n+v, d, m), c), Nat.add(drain_sum(f, 4n+u, 4n+v, d, c), drains_sum(m, c)), drain_add(f, 4n+u, 4n+v, d, m, c)) : M.Yes(Nat.is_le(Nat.add(M.ones(W.port_here(x, y, s, u, v, d)), outs_here(r, x, y, s)), _))
      A.add_le_add(M.ones(W.port_here(x, y, s, u, v, d)), drain_sum(f, 4n+u, 4n+v, d, c), outs_here(r, x, y, s), drains_sum(m, c), if_one(W.port_here(x, y, s, u, v, d), drain_sum(f, 4n+u, 4n+v, d, c), h => out_here(us, x, y, s, u, v, d, h)), outs_sum(r, us, x, y, s))

# ---- At most one port ----

def drains_two(d: B.Drains, +c: Game.Link) -> {drains_sum(d, c) == Nat.add(over(B.drain_extra(d), c), over(B.voids_of(d), c)) : Nat}:
  match d:
    case B.Drains{es, vs}:
      {==}

def leads_two(l: B.Leads, +c: Game.Link) -> {leads_sum(l, c) == Nat.add(over(B.extra_of(l), c), marks(B.leads_of(l), c)) : Nat}:
  match l:
    case B.Leads{es, ls, gs}:
      {==}

def four_sum(+e: Nat, +d: Nat, +k: Nat, +s: Nat) -> {Nat.add(Nat.add(e, k), Nat.add(d, s)) == Nat.add(e, Nat.add(d, Nat.add(k, s))) : Nat}:
  Equal.trans(Nat, Nat.add(Nat.add(e, k), Nat.add(d, s)), Nat.add(e, Nat.add(k, Nat.add(d, s))), Nat.add(e, Nat.add(d, Nat.add(k, s))), A.add_assoc(e, k, Nat.add(d, s)),
    Equal.cong(Nat, Nat, z => Nat.add(e, z), Nat.add(k, Nat.add(d, s)), Nat.add(d, Nat.add(k, s)), A.add_left_comm(k, d, s)))

def over_ground(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +c: Game.Link) ->
    {over(C.ground(tiles, ins, outs), c) == Nat.add(over(B.shift(tiles), c), Nat.add(leads_sum(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))), c), drains_sum(B.drains(outs, B.shift(tiles)), c))) : Nat}:
  +us = {B.shift(tiles) : +List<B.Tile>}
  +e = {C.extras(tiles, ins) : +List<B.Tile>}
  +d = {C.drawn_out(tiles, outs) : +List<B.Tile>}
  +k = {B.backs(C.back_leads(tiles, ins)) : +List<B.Tile>}
  +s = {C.sinks(tiles, outs) : +List<B.Tile>}
  +l = {B.leads(ins, us, B.tlen(us)) : B.Leads}
  +r = {B.drains(outs, us) : B.Drains}
  %Equal.sym(Nat, drains_sum(r, c), Nat.add(over(d, c), over(s, c)), drains_two(r, c)) : {over(C.ground(tiles, ins, outs), c) == Nat.add(over(us, c), Nat.add(leads_sum(l, c), _)) : Nat}
  %Equal.sym(Nat, leads_sum(l, c), Nat.add(over(e, c), marks(B.leads_of(l), c)), leads_two(l, c)) : {over(C.ground(tiles, ins, outs), c) == Nat.add(over(us, c), Nat.add(_, Nat.add(over(d, c), over(s, c)))) : Nat}
  %over_grouped(B.leads_of(l), c) : {over(C.ground(tiles, ins, outs), c) == Nat.add(over(us, c), Nat.add(Nat.add(over(e, c), _), Nat.add(over(d, c), over(s, c)))) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(over(e, c), over(k, c)), Nat.add(over(d, c), over(s, c))), Nat.add(over(e, c), Nat.add(over(d, c), Nat.add(over(k, c), over(s, c)))), four_sum(over(e, c), over(d, c), over(k, c), over(s, c))) : {over(C.ground(tiles, ins, outs), c) == Nat.add(over(us, c), _) : Nat}
  %over_app(k, s, c) : {over(C.ground(tiles, ins, outs), c) == Nat.add(over(us, c), Nat.add(over(e, c), Nat.add(over(d, c), _))) : Nat}
  %over_app(d, List.append(&2, B.Tile, k, s), c) : {over(C.ground(tiles, ins, outs), c) == Nat.add(over(us, c), Nat.add(over(e, c), _)) : Nat}
  %over_app(e, List.append(&2, B.Tile, d, List.append(&2, B.Tile, k, s)), c) : {over(C.ground(tiles, ins, outs), c) == Nat.add(over(us, c), _) : Nat}
  over_app(us, List.append(&2, B.Tile, e, List.append(&2, B.Tile, d, List.append(&2, B.Tile, k, s))), c)

def one_port(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +x: Nat, +y: Nat, +s: Game.Rot) -> M.Yes(Nat.is_le(Nat.add(ins_here(ins, x, y, s), outs_here(outs, x, y, s)), 1n)):
  +us = {B.shift(tiles) : +List<B.Tile>}
  +c = {post(belt_at(B.find(us, 0n, x, y)), x, y, s) : Game.Link}
  +a = {leads_sum(B.leads(ins, us, B.tlen(us)), c) : Nat}
  +b = {drains_sum(B.drains(outs, us), c) : Nat}
  +n = {Nat.add(ins_here(ins, x, y, s), outs_here(outs, x, y, s)) : Nat}
  A.le_trans(n, Nat.add(a, b), 1n, A.add_le_add(ins_here(ins, x, y, s), a, outs_here(outs, x, y, s), b, ins_sum(ins, us, B.tlen(us), x, y, s), outs_sum(outs, us, x, y, s)),
    A.le_trans(Nat.add(a, b), Nat.add(over(us, c), Nat.add(a, b)), 1n, A.le_add_l(over(us, c), Nat.add(a, b)),
      (%over_ground(tiles, ins, outs, c) : M.Yes(Nat.is_le(_, 1n))
        one_over(C.ground(tiles, ins, outs), c, C.world_apart(tiles, ins, outs, w)))))
