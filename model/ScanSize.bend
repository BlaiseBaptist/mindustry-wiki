import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as Fi
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./Slope.bend as Slope
import ./Yield.bend as Y

# How many tiles k smelters take, by going through every way to stand them in every box, as
# SharedSize.bend and SmallSize.bend do, but with other conditions on a drawing:
#   free: k of the smelters stand beside a free cell. Proved here from Slope.bend for every design whose
#   share needs k smelters (reach): a smelter that works gets its raw items from a mover beside it.
#   Idle smelters may be there too. This alone gives 36 tiles for seven, with no named fact.
#   settled: the condition of Flow.bend (claude/bend-flow) for designs with exactly k smelters, which
#   stays a named argument.
# The kernel's part for eight smelters is in ScanEight.bend.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- What each smelter needs in the drawing, as in Flow.bend ----

# Another smelter than s that touches c, and one with four free cells about it.
def beside(ts: +List<S.Cell>, +s: S.Cell, +c: S.Cell) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{+t, r}:
      (Bool.not(S.same(t, s)) && S.has(S.ring(t), c)) || beside(r, s, c)

def roomy(ts: +List<S.Cell>, +s: S.Cell, +c: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{+t, r}:
      ((Bool.not(S.same(t, s)) && S.has(S.ring(t), c)) && Nat.is_le(4n, S.len(S.frees(S.ring(t), w, h, ss, v)))) || roomy(r, s, c, w, h, ss, v)

# How many sides of the cell look out of the box.
def outer_sides(+w: Nat, +h: Nat, c: S.Cell) -> Nat:
  match c:
    case S.Cell{+i, +j}:
      Nat.add(Nat.add(PF.bit(Nat.is_le(w, i)), PF.bit(Nat.is_le(i, 1n))), Nat.add(PF.bit(Nat.is_le(h, j)), PF.bit(Nat.is_le(j, 1n))))

# fs: the free cells that the smelter s touches. There is one; a single one touches another
# free cell, or another smelter: then it lies in a corner, or that smelter touches four free cells.
def settled(fs: +List<S.Cell>, +s: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match fs:
    case Nil{}:
      False{}
    case Con{+c, Nil{}}:
      S.some(S.frees(S.around(c), w, h, ss, v)) || ((Nat.is_le(2n, outer_sides(w, h, c)) && beside(ss, s, c)) || roomy(ss, s, c, w, h, ss, v))
    case Con{c, Con{d, r}}:
      True{}

def all_settled(qs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+s, r}:
      settled(S.frees(S.ring(s), w, h, ss, v), s, w, h, ss, v) && all_settled(r, w, h, ss, v)

# What a scan asks of the smelters: at least n of them settled (strict), or beside a free cell.
type Need is Data:
  Need{strict: Bool, n: Nat}

def ready(strict: Bool, +s: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match strict:
    case True{}:
      settled(S.frees(S.ring(s), w, h, ss, v), s, w, h, ss, v)
    case False{}:
      S.some(S.frees(S.ring(s), w, h, ss, v))

def ready_count(qs: +List<S.Cell>, +strict: Bool, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Nat:
  match qs:
    case Nil{}:
      0n
    case Con{+s, r}:
      Nat.add(PF.bit(ready(strict, s, w, h, ss, v)), ready_count(r, strict, w, h, ss, v))

def enough(need: Need, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match need:
    case Need{strict, n}:
      Nat.is_le(n, ready_count(ss, strict, w, h, ss, v))

def all_count(qs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +y: Yes(all_settled(qs, w, h, ss, v))) -> Yes(Nat.is_le(S.len(qs), ready_count(qs, True{}, w, h, ss, v))):
  match qs:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      +b = {settled(S.frees(S.ring(s), w, h, ss, v), s, w, h, ss, v) : Bool}
      A.add_le_add(1n, PF.bit(b), S.len(r), ready_count(r, True{}, w, h, ss, v), PF.bit_i(b, Pl.and_l(b, all_settled(r, w, h, ss, v), y)), all_count(r, w, h, ss, v, Pl.and_r(b, all_settled(r, w, h, ss, v), y)))

# ---- The condition for a design ----

def touch_each(vs: +List<S.Cell>, +tiles: +List<B.Tile>) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      (Bool.not(S.node_in(tiles, v)) || all_settled(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)) && touch_each(r, tiles)

# For every node v of the design, all its smelters are settled.
def touches(d: B.Design) -> Bool:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, ins, os, grid}:
      touch_each(S.cells(S.box_w(tiles), S.box_h(tiles)), tiles)

def count_each(vs: +List<S.Cell>, +need: Need, +tiles: +List<B.Tile>) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      (Bool.not(S.node_in(tiles, v)) || enough(need, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)) && count_each(r, need, tiles)

# For every node v of the design, at least need of its smelters are settled.
def touching(+need: Need, d: B.Design) -> Bool:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, ins, os, grid}:
      count_each(S.cells(S.box_w(tiles), S.box_h(tiles)), need, tiles)

def count_at(vs: +List<S.Cell>, +need: Need, +tiles: +List<B.Tile>, +v: S.Cell, +n: Yes(S.node_in(tiles, v)), y: Yes(S.has(vs, v)), +t: Yes(count_each(vs, need, tiles))) ->
    Yes(enough(need, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  match vs:
    case Nil{}:
      Empty.absurd(Yes(enough(need, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), A.false_true(y))
    case Con{+b, +r}:
      +g = {Bool.not(S.node_in(tiles, b)) || enough(need, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), b) : Bool}
      S.either(S.same(b, v), S.has(r, v), Yes(enough(need, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), y,
        e => S.second(S.node_in(tiles, v), enough(need, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v),
          (%S.same_eq(b, v, e) : {(Bool.not(S.node_in(tiles, _)) || enough(need, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), _)) == True{} : Bool}
           Pl.and_l(g, count_each(r, need, tiles), t)), n),
        e => count_at(r, need, tiles, v, n, e, Pl.and_r(g, count_each(r, need, tiles), t)))

# As many smelters in the drawing as in the design.
def len_gather(cs: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>) -> {Nat.add(S.cnt(cs, us, p, q), S.len(acc)) == S.len(S.gather(cs, us, p, q, acc)) : Nat}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +b = {S.corner_at(us, p, q, c) : Bool}
      Equal.trans(Nat, Nat.add(Nat.add(PF.bit(b), S.cnt(r, us, p, q)), S.len(acc)), Nat.add(S.cnt(r, us, p, q), S.len(S.keep(b, c, acc))), S.len(S.gather(r, us, p, q, S.keep(b, c, acc))),
        S.len_keep(b, c, S.cnt(r, us, p, q), acc), len_gather(r, us, p, q, S.keep(b, c, acc)))

def drawn_len(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles)))) -> Yes(Nat.is_le(PF.smelter_count(tiles), S.len(S.drawing(tiles)))):
  +cs = {S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))) : +List<S.Cell>}
  +us = {B.shift(tiles) : +List<B.Tile>}
  +p = {S.base_x(tiles) : Nat}
  +q = {S.base_y(tiles) : Nat}
  %len_gather(cs, us, p, q, Nil{}) : {Nat.is_le(PF.smelter_count(tiles), _) == True{} : Bool}
  %Equal.sym(Nat, Nat.add(S.cnt(cs, us, p, q), 0n), S.cnt(cs, us, p, q), A.add_zero(S.cnt(cs, us, p, q))) : {Nat.is_le(PF.smelter_count(tiles), _) == True{} : Bool}
  %S.count_shift(tiles) : {Nat.is_le(_, S.cnt(cs, us, p, q)) == True{} : Bool}
  S.cnt_all(us, cs, p, q, a, S.fits_all(tiles, B.bounds(tiles), S.boxed_all(tiles)))

def each_count(vs: +List<S.Cell>, +k: Nat, +tiles: +List<B.Tile>, +l: Yes(Nat.is_le(k, S.len(S.drawing(tiles)))), +t: Yes(touch_each(vs, tiles))) -> Yes(count_each(vs, Need{True{}, k}, tiles)):
  match vs:
    case Nil{}:
      {==}
    case Con{+b, +r}:
      +ss = {S.drawing(tiles) : +List<S.Cell>}
      +w = {S.box_w(tiles) : Nat}
      +h = {S.box_h(tiles) : Nat}
      +g = {Bool.not(S.node_in(tiles, b)) || all_settled(ss, w, h, ss, b) : Bool}
      +c = {Nat.is_le(k, ready_count(ss, True{}, w, h, ss, b)) : Bool}
      Pl.and_i(Bool.not(S.node_in(tiles, b)) || c, count_each(r, Need{True{}, k}, tiles),
        S.either(Bool.not(S.node_in(tiles, b)), all_settled(ss, w, h, ss, b), Yes(Bool.not(S.node_in(tiles, b)) || c), Pl.and_l(g, touch_each(r, tiles), t),
          e => PF.or_l(Bool.not(S.node_in(tiles, b)), c, e),
          e => PF.or_r(Bool.not(S.node_in(tiles, b)), c, A.le_trans(k, S.len(ss), ready_count(ss, True{}, w, h, ss, b), l, all_count(ss, w, h, ss, b, e)))),
        each_count(r, k, tiles, l, Pl.and_r(g, touch_each(r, tiles), t)))

# If all are settled and there are k, at least k are.
def touches_count(+d: B.Design, +q: Rate.Request, +k: Nat, +y: Yes(B.legal(d, q)), +n: Yes(Nat.is_le(k, S.smelters_of(d))), t: Yes(touches(d))) -> Yes(touching(Need{True{}, k}, d)):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      +a = {Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), y)) : Yes(B.apart(PF.ground(tiles, ins, os)))}
      each_count(S.cells(S.box_w(tiles), S.box_h(tiles)), k, tiles,
        A.le_trans(k, PF.smelter_count(tiles), S.len(S.drawing(tiles)), (%PF.smelters_are(tiles) : {Nat.is_le(k, _) == True{} : Bool} n),
          drawn_len(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a))), t)

# ---- Blocks that touch, and their cells: word for word from Flow.bend (claude/bend-flow) ----

def touched(m: Maybe<&2, Game.Rot>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{d}:
      True{}

# The place u, v is beside the square of size n at x, y.
def edge(+x: Nat, +y: Nat, +n: Nat, +u: Nat, +v: Nat) -> Bool:
  ((Nat.is_eq(1n+u, x) || Nat.is_eq(u, Nat.add(x, n))) && M.inside(v, y, n)) || ((Nat.is_eq(1n+v, y) || Nat.is_eq(v, Nat.add(y, n))) && M.inside(u, x, n))

def edge_of(t: B.Tile, +u: Nat, +v: Nat) -> Bool:
  match t:
    case B.Tile{+b, +x, +y, rot, set, to, ls}:
      edge(x, y, B.size(b), u, v)

# A place under p beside q.
def Beside(-p: B.Tile, -q: B.Tile) -> Type:
  &u: Nat -> (&v: Nat -> (Yes(B.covers(p, u, v)) & Yes(edge_of(q, u, v))))

def self_in(+x: Nat, +n: Nat, +h: Yes(Nat.is_lt(0n, n))) -> Yes(M.inside(x, x, n)):
  Pl.and_i(Nat.is_le(x, x), Nat.is_lt(x, Nat.add(x, n)), A.le_refl(x), Pl.add_pos(x, n, h))

def Meets(-py: Nat, -sp: Nat, -qy: Nat, -sq: Nat) -> Type:
  &v: Nat -> (Yes(M.inside(v, py, sp)) & Yes(M.inside(v, qy, sq)))

def meet_go(+py: Nat, +sp: Nat, +qy: Nat, +sq: Nat, +hp: Yes(Nat.is_lt(0n, sp)), +hq: Yes(Nat.is_lt(0n, sq)), +a: Yes(Nat.is_lt(py, Nat.add(qy, sq))), +b: Yes(Nat.is_lt(qy, Nat.add(py, sp))),
    d: Yes(Nat.is_le(py, qy)) | Yes(Nat.is_lt(qy, py))) -> Meets(py, sp, qy, sq):
  match d:
    case Inl{h}:
      (qy, (Pl.and_i(Nat.is_le(py, qy), Nat.is_lt(qy, Nat.add(py, sp)), h, b), self_in(qy, sq, hq)))
    case Inr{h}:
      (py, (self_in(py, sp, hp), Pl.and_i(Nat.is_le(qy, py), Nat.is_lt(py, Nat.add(qy, sq)), A.lt_le(qy, py, h), a)))

def meet(+py: Nat, +sp: Nat, +qy: Nat, +sq: Nat, +hp: Yes(Nat.is_lt(0n, sp)), +hq: Yes(Nat.is_lt(0n, sq)), +o: Yes(Nat.is_lt(py, Nat.add(qy, sq)) && Nat.is_lt(qy, Nat.add(py, sp)))) -> Meets(py, sp, qy, sq):
  meet_go(py, sp, qy, sq, hp, hq, Pl.and_l(Nat.is_lt(py, Nat.add(qy, sq)), Nat.is_lt(qy, Nat.add(py, sp)), o), Pl.and_r(Nat.is_lt(py, Nat.add(qy, sq)), Nat.is_lt(qy, Nat.add(py, sp)), o), A.le_or_gt(py, qy))

def last_eq(+x: Nat, n: Nat, h: Yes(Nat.is_lt(0n, n))) -> {1n+Nat.add(x, A.pred(n)) == Nat.add(x, n) : Nat}:
  match n:
    case 0n:
      Empty.absurd({1n+Nat.add(x, A.pred(0n)) == Nat.add(x, 0n) : Nat}, A.false_true(h))
    case 1n+m:
      Equal.sym(Nat, Nat.add(x, 1n+m), 1n+Nat.add(x, m), A.add_succ(x, m))

# p ends where q begins, in columns.
def beside_low(+pb: B.Block, +px: Nat, +py: Nat, +pr: Game.Rot, +pi: Maybe<&2, M.Item>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>,
    +qb: B.Block, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>,
    +e: Yes(Nat.is_eq(qx, Nat.add(px, B.size(pb)))), m: Meets(py, B.size(pb), qy, B.size(qb))) -> Beside(B.Tile{pb, px, py, pr, pi, pt, pl}, B.Tile{qb, qx, qy, qr, qi, qt, ql}):
  (+v, r) = m
  (+a, +b) = r
  +u = {Nat.add(px, A.pred(B.size(pb))) : Nat}
  +x1 = {Nat.is_eq(1n+u, qx) || Nat.is_eq(u, Nat.add(qx, B.size(qb))) : Bool}
  (u, (v, (Pl.and_i(M.inside(u, px, B.size(pb)), M.inside(v, py, B.size(pb)), Pl.and_r(M.inside(px, px, B.size(pb)), M.inside(u, px, B.size(pb)), S.last_in(pb, px)), a),
    PF.or_l(x1 && M.inside(v, qy, B.size(qb)), (Nat.is_eq(1n+v, qy) || Nat.is_eq(v, Nat.add(qy, B.size(qb)))) && M.inside(u, qx, B.size(qb)),
      Pl.and_i(x1, M.inside(v, qy, B.size(qb)), PF.or_l(Nat.is_eq(1n+u, qx), Nat.is_eq(u, Nat.add(qx, B.size(qb))),
        A.is_eq_of_eq(1n+u, qx, Equal.trans(Nat, 1n+u, Nat.add(px, B.size(pb)), qx, last_eq(px, B.size(pb), PF.size_pos(pb)), Equal.sym(Nat, qx, Nat.add(px, B.size(pb)), PF.same_nat(qx, Nat.add(px, B.size(pb)), e))))), b)))))

def beside_high(+pb: B.Block, +px: Nat, +py: Nat, +pr: Game.Rot, +pi: Maybe<&2, M.Item>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>,
    +qb: B.Block, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>,
    +e: Yes(Nat.is_eq(Nat.add(qx, B.size(qb)), px)), m: Meets(py, B.size(pb), qy, B.size(qb))) -> Beside(B.Tile{pb, px, py, pr, pi, pt, pl}, B.Tile{qb, qx, qy, qr, qi, qt, ql}):
  (+v, r) = m
  (+a, +b) = r
  +x1 = {Nat.is_eq(1n+px, qx) || Nat.is_eq(px, Nat.add(qx, B.size(qb))) : Bool}
  (px, (v, (Pl.and_i(M.inside(px, px, B.size(pb)), M.inside(v, py, B.size(pb)), self_in(px, B.size(pb), PF.size_pos(pb)), a),
    PF.or_l(x1 && M.inside(v, qy, B.size(qb)), (Nat.is_eq(1n+v, qy) || Nat.is_eq(v, Nat.add(qy, B.size(qb)))) && M.inside(px, qx, B.size(qb)),
      Pl.and_i(x1, M.inside(v, qy, B.size(qb)), PF.or_r(Nat.is_eq(1n+px, qx), Nat.is_eq(px, Nat.add(qx, B.size(qb))),
        A.is_eq_of_eq(px, Nat.add(qx, B.size(qb)), Equal.sym(Nat, Nat.add(qx, B.size(qb)), px, PF.same_nat(Nat.add(qx, B.size(qb)), px, e)))), b)))))

# The same in rows.
def beside_down(+pb: B.Block, +px: Nat, +py: Nat, +pr: Game.Rot, +pi: Maybe<&2, M.Item>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>,
    +qb: B.Block, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>,
    +e: Yes(Nat.is_eq(qy, Nat.add(py, B.size(pb)))), m: Meets(px, B.size(pb), qx, B.size(qb))) -> Beside(B.Tile{pb, px, py, pr, pi, pt, pl}, B.Tile{qb, qx, qy, qr, qi, qt, ql}):
  (+u, r) = m
  (+a, +b) = r
  +v = {Nat.add(py, A.pred(B.size(pb))) : Nat}
  +y1 = {Nat.is_eq(1n+v, qy) || Nat.is_eq(v, Nat.add(qy, B.size(qb))) : Bool}
  (u, (v, (Pl.and_i(M.inside(u, px, B.size(pb)), M.inside(v, py, B.size(pb)), a, Pl.and_r(M.inside(py, py, B.size(pb)), M.inside(v, py, B.size(pb)), S.last_in(pb, py))),
    PF.or_r((Nat.is_eq(1n+u, qx) || Nat.is_eq(u, Nat.add(qx, B.size(qb)))) && M.inside(v, qy, B.size(qb)), y1 && M.inside(u, qx, B.size(qb)),
      Pl.and_i(y1, M.inside(u, qx, B.size(qb)), PF.or_l(Nat.is_eq(1n+v, qy), Nat.is_eq(v, Nat.add(qy, B.size(qb))),
        A.is_eq_of_eq(1n+v, qy, Equal.trans(Nat, 1n+v, Nat.add(py, B.size(pb)), qy, last_eq(py, B.size(pb), PF.size_pos(pb)), Equal.sym(Nat, qy, Nat.add(py, B.size(pb)), PF.same_nat(qy, Nat.add(py, B.size(pb)), e))))), b)))))

def beside_up(+pb: B.Block, +px: Nat, +py: Nat, +pr: Game.Rot, +pi: Maybe<&2, M.Item>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>,
    +qb: B.Block, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>,
    +e: Yes(Nat.is_eq(Nat.add(qy, B.size(qb)), py)), m: Meets(px, B.size(pb), qx, B.size(qb))) -> Beside(B.Tile{pb, px, py, pr, pi, pt, pl}, B.Tile{qb, qx, qy, qr, qi, qt, ql}):
  (+u, r) = m
  (+a, +b) = r
  +y1 = {Nat.is_eq(1n+py, qy) || Nat.is_eq(py, Nat.add(qy, B.size(qb))) : Bool}
  (u, (py, (Pl.and_i(M.inside(u, px, B.size(pb)), M.inside(py, py, B.size(pb)), a, self_in(py, B.size(pb), PF.size_pos(pb))),
    PF.or_r((Nat.is_eq(1n+u, qx) || Nat.is_eq(u, Nat.add(qx, B.size(qb)))) && M.inside(py, qy, B.size(qb)), y1 && M.inside(u, qx, B.size(qb)),
      Pl.and_i(y1, M.inside(u, qx, B.size(qb)), PF.or_r(Nat.is_eq(1n+py, qy), Nat.is_eq(py, Nat.add(qy, B.size(qb))),
        A.is_eq_of_eq(py, Nat.add(qy, B.size(qb)), Equal.sym(Nat, Nat.add(qy, B.size(qb)), py, PF.same_nat(Nat.add(qy, B.size(qb)), py, e)))), b)))))

def by_sides(e: Bool, n: Bool, w: Bool, s: Bool, -Z: Type, h: Yes(touched(M.toward(e, n, w, s))), fe: Yes(e) -> Z, fn: Yes(n) -> Z, fw: Yes(w) -> Z, fs: Yes(s) -> Z) -> Z:
  match e n w s:
    case True{} _ _ _:
      fe({==})
    case False{} True{} _ _:
      fn({==})
    case False{} False{} True{} _:
      fw({==})
    case False{} False{} False{} True{}:
      fs({==})
    case False{} False{} False{} False{}:
      Empty.absurd(Z, A.false_true(h))

def turn_eq(+a: Nat, +b: Nat, h: Yes(Nat.is_eq(a, b))) -> Yes(Nat.is_eq(b, a)):
  A.is_eq_of_eq(b, a, Equal.sym(Nat, a, b, PF.same_nat(a, b, h)))

# q touches p, asked from p.
def touch_to(p: B.Tile, q: B.Tile, +h: Yes(touched(B.touching(p, q)))) -> Beside(p, q):
  match p q:
    case B.Tile{+pb, +px, +py, +pr, +pi, +pt, +pl} B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}:
      +sp = {B.size(pb) : Nat}
      +sq = {B.size(qb) : Nat}
      +ox = {Nat.is_lt(px, Nat.add(qx, sq)) && Nat.is_lt(qx, Nat.add(px, sp)) : Bool}
      +oy = {Nat.is_lt(py, Nat.add(qy, sq)) && Nat.is_lt(qy, Nat.add(py, sp)) : Bool}
      by_sides(oy && Nat.is_eq(qx, Nat.add(px, sp)), ox && Nat.is_eq(qy, Nat.add(py, sp)), oy && Nat.is_eq(Nat.add(qx, sq), px), ox && Nat.is_eq(Nat.add(qy, sq), py),
        Beside(B.Tile{pb, px, py, pr, pi, pt, pl}, B.Tile{qb, qx, qy, qr, qi, qt, ql}), h,
        +y => beside_low(pb, px, py, pr, pi, pt, pl, qb, qx, qy, qr, qi, qt, ql, Pl.and_r(oy, Nat.is_eq(qx, Nat.add(px, sp)), y), meet(py, sp, qy, sq, PF.size_pos(pb), PF.size_pos(qb), Pl.and_l(oy, Nat.is_eq(qx, Nat.add(px, sp)), y))),
        +y => beside_down(pb, px, py, pr, pi, pt, pl, qb, qx, qy, qr, qi, qt, ql, Pl.and_r(ox, Nat.is_eq(qy, Nat.add(py, sp)), y), meet(px, sp, qx, sq, PF.size_pos(pb), PF.size_pos(qb), Pl.and_l(ox, Nat.is_eq(qy, Nat.add(py, sp)), y))),
        +y => beside_high(pb, px, py, pr, pi, pt, pl, qb, qx, qy, qr, qi, qt, ql, Pl.and_r(oy, Nat.is_eq(Nat.add(qx, sq), px), y), meet(py, sp, qy, sq, PF.size_pos(pb), PF.size_pos(qb), Pl.and_l(oy, Nat.is_eq(Nat.add(qx, sq), px), y))),
        +y => beside_up(pb, px, py, pr, pi, pt, pl, qb, qx, qy, qr, qi, qt, ql, Pl.and_r(ox, Nat.is_eq(Nat.add(qy, sq), py), y), meet(px, sp, qx, sq, PF.size_pos(pb), PF.size_pos(qb), Pl.and_l(ox, Nat.is_eq(Nat.add(qy, sq), py), y))))

def TileAt(-ts: +List<B.Tile>, -k: Nat, -t: B.Tile) -> Data:
  {List.get(&2, B.Tile, ts, k) == Some{t} : Maybe<&2, B.Tile>}

def tile_or(m: Maybe<&2, B.Tile>, u: B.Tile) -> B.Tile:
  match m:
    case Some{t}:
      t
    case None{}:
      u

def tile_same(-t: B.Tile, -u: B.Tile, e: {Some{t} == Some{u} : Maybe<&2, B.Tile>}) -> {t == u : B.Tile}:
  Equal.cong(Maybe<&2, B.Tile>, B.Tile, m => tile_or(m, u), Some{t}, Some{u}, e)

def none_some(-t: B.Tile, -Z: Type, e: {None{} == Some{t} : Maybe<&2, B.Tile>}) -> Z:
  Empty.absurd(Z, A.false_true(Equal.cong(Maybe<&2, B.Tile>, Bool, m => PF.some(m), None{}, Some{t}, e)))

def get_nil(k: Nat, -t: B.Tile, -Z: Type, e: TileAt(Nil{}, k, t)) -> Z:
  match k:
    case 0n:
      none_some(t, Z, e)
    case 1n+j:
      none_some(t, Z, e)

def off_get(ts: +List<B.Tile>, k: Nat, +t: B.Tile, +node: Bool, +x: Nat, +y: Nat, +e: TileAt(ts, k, t), +n: Yes(Bool.not(S.is_k(node, t))), +c: Yes(B.covers(t, x, y))) -> Yes(S.off_k(ts, node, x, y)):
  match ts k:
    case Nil{} k:
      get_nil(k, t, Yes(S.off_k(Nil{}, node, x, y)), e)
    case Con{+q, +r} 0n:
      PF.or_l(Bool.not(S.is_k(node, q)) && B.covers(q, x, y), S.off_k(r, node, x, y),
        (%Equal.sym(B.Tile, q, t, tile_same(q, t, e)) : Yes(Bool.not(S.is_k(node, _)) && B.covers(_, x, y)) Pl.and_i(Bool.not(S.is_k(node, t)), B.covers(t, x, y), n, c)))
    case Con{+q, +r} 1n+j:
      PF.or_r(Bool.not(S.is_k(node, q)) && B.covers(q, x, y), S.off_k(r, node, x, y), off_get(r, j, t, node, x, y, e, n, c))

# Every place of the print's own tiles is at 4 or more.
def Four(-x: Nat) -> Type:
  &a: Nat -> {x == 4n+a : Nat}

def four_on(x: Nat, h: Yes(Nat.is_le(4n, x))) -> Four(x):
  match x:
    case 4n+a:
      (a, {==})
    case 0n:
      Empty.absurd(Four(0n), A.false_true(h))
    case 1n:
      Empty.absurd(Four(1n), A.false_true(h))
    case 2n:
      Empty.absurd(Four(2n), A.false_true(h))
    case 3n:
      Empty.absurd(Four(3n), A.false_true(h))

# Where a cell of the drawing is on the site, free of smelters and of the node v.
def Stand(-tiles: +List<B.Tile>, -v: S.Cell, -x: Nat, -y: Nat) -> Type:
  &a: Nat -> (&b: Nat -> ({x == Nat.add(S.base_x(tiles), a) : Nat} & ({y == Nat.add(S.base_y(tiles), b) : Nat} & Yes(S.free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, S.Cell{a, b})))))

def stand_go(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +v: S.Cell, +n: Yes(S.node_in(tiles, v)), +x: Nat, +y: Nat,
    +f0: Yes(S.off_k(tiles, False{}, x, y)), +f1: Yes(S.off_k(tiles, True{}, x, y)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +d: Nat, +e: Nat, +p: {Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), 1n+d) == 1n+x : Nat}, +q: {Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), 1n+e) == 1n+y : Nat}) -> Stand(tiles, v, 4n+x, 4n+y):
  +b = {B.bounds(tiles) : B.Bounds}
  +l = {PF.lo(Pl.X{}, b) : Nat}
  +o = {PF.lo(Pl.Y{}, b) : Nat}
  +r = {PF.hi(Pl.X{}, b) : Nat}
  +t = {PF.hi(Pl.Y{}, b) : Nat}
  +us = {B.shift(tiles) : +List<B.Tile>}
  +c = {S.Cell{1n+d, 1n+e} : S.Cell}
  +ss = {S.drawing(tiles) : +List<S.Cell>}
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +dw = {S.col_le(l, r, x, d, p, S.lt_ends(l, x, r, x1, x2), x2) : Yes(Nat.is_le(1n+d, w))}
  +eh = {S.col_le(o, t, y, e, q, S.lt_ends(o, y, t, y1, y2), y2) : Yes(Nat.is_le(1n+e, h))}
  +g0 = {S.off_site(tiles, l, o, False{}, x, y, 1n+d, 1n+e, p, q, f0) : Yes(S.off_k(us, False{}, Nat.add(3n+l, 1n+d), Nat.add(3n+o, 1n+e)))}
  +g1 = {S.off_site(tiles, l, o, True{}, x, y, 1n+d, 1n+e, p, q, f1) : Yes(S.off_k(us, True{}, Nat.add(3n+l, 1n+d), Nat.add(3n+o, 1n+e)))}
  (1n+d, (1n+e, (Equal.sym(Nat, 3n+Nat.add(l, 1n+d), 4n+x, Equal.cong(Nat, Nat, z => 3n+z, Nat.add(l, 1n+d), 1n+x, p)),
    (Equal.sym(Nat, 3n+Nat.add(o, 1n+e), 4n+y, Equal.cong(Nat, Nat, z => 3n+z, Nat.add(o, 1n+e), 1n+y, q)),
      Pl.and_i(S.in_box(w, h, c), Bool.not(S.taken(ss, c)) && Bool.not(S.same(v, c)),
        Pl.and_i(Nat.is_lt(0n, 1n+d) && Nat.is_le(1n+d, w), Nat.is_lt(0n, 1n+e) && Nat.is_le(1n+e, h), dw, eh),
        Pl.and_i(Bool.not(S.taken(ss, c)), Bool.not(S.same(v, c)),
          Pl.not_i(S.taken(ss, c), m => S.one_kind(us, False{}, Nat.add(3n+l, 1n+d), Nat.add(3n+o, 1n+e), a, S.taken_on(ss, us, 3n+l, 3n+o, 1n+d, 1n+e, S.drawn(tiles), m), g0)),
          Pl.not_i(S.same(v, c), m => S.one_kind(us, True{}, Nat.add(3n+l, 1n+d), Nat.add(3n+o, 1n+e), a,
            (%S.same_eq(v, c, m) : {S.node_in(tiles, _) == True{} : Bool} n), g1))))))))

def stand_cols(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +v: S.Cell, +n: Yes(S.node_in(tiles, v)), +x: Nat, +y: Nat,
    +f0: Yes(S.off_k(tiles, False{}, x, y)), +f1: Yes(S.off_k(tiles, True{}, x, y)),
    +x1: Yes(Nat.is_le(PF.lo(Pl.X{}, B.bounds(tiles)), x)), +x2: Yes(Nat.is_lt(x, PF.hi(Pl.X{}, B.bounds(tiles)))),
    +y1: Yes(Nat.is_le(PF.lo(Pl.Y{}, B.bounds(tiles)), y)), +y2: Yes(Nat.is_lt(y, PF.hi(Pl.Y{}, B.bounds(tiles)))),
    c1: S.At(PF.lo(Pl.X{}, B.bounds(tiles)), x), c2: S.At(PF.lo(Pl.Y{}, B.bounds(tiles)), y)) -> Stand(tiles, v, 4n+x, 4n+y):
  (+d, p) = c1
  (+e, q) = c2
  stand_go(tiles, a, v, n, x, y, f0, f1, x1, x2, y1, y2, d, e, p, q)

def stand_in(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +v: S.Cell, +n: Yes(S.node_in(tiles, v)), +x: Nat, +y: Nat,
    +f0: Yes(S.off_k(tiles, False{}, x, y)), +f1: Yes(S.off_k(tiles, True{}, x, y)), m: S.Inside(B.bounds(tiles), x, y)) -> Stand(tiles, v, 4n+x, 4n+y):
  (gx, gy) = m
  (+x1, x2) = gx
  (+y1, y2) = gy
  stand_cols(tiles, a, v, n, x, y, f0, f1, x1, x2, y1, y2, S.at_col(PF.lo(Pl.X{}, B.bounds(tiles)), x, x1), S.at_col(PF.lo(Pl.Y{}, B.bounds(tiles)), y, y1))

def four_le(+b: Nat, +x: Nat, +n: Nat, y: Yes(M.inside(x, 4n+b, n))) -> Yes(Nat.is_le(4n, x)):
  A.le_trans(4n, 4n+b, x, A.zero_le(b), Pl.and_l(Nat.is_le(4n+b, x), Nat.is_lt(x, Nat.add(4n+b, n)), y))

def off_four(ts: +List<B.Tile>, +node: Bool, +x: Nat, +y: Nat, h: Yes(S.off_k(B.shift(ts), node, x, y))) -> Yes(Nat.is_le(4n, x) && Nat.is_le(4n, y)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(4n, x) && Nat.is_le(4n, y)), A.false_true(h))
    case Con{B.Tile{+b, +tx, +ty, +r, +i, +o, +ls}, +rest}:
      +n = {B.size(b) : Nat}
      +t = {B.Tile{b, 4n+tx, 4n+ty, r, i, B.shift_to(o), B.shift_links(ls)} : B.Tile}
      +cx = {M.inside(x, 4n+tx, n) : Bool}
      +cy = {M.inside(y, 4n+ty, n) : Bool}
      S.either(Bool.not(S.is_k(node, t)) && (cx && cy), S.off_k(B.shift(rest), node, x, y), Yes(Nat.is_le(4n, x) && Nat.is_le(4n, y)), h,
        +z => Pl.and_i(Nat.is_le(4n, x), Nat.is_le(4n, y), four_le(tx, x, n, Pl.and_l(cx, cy, Pl.and_r(Bool.not(S.is_k(node, t)), cx && cy, z))), four_le(ty, y, n, Pl.and_r(cx, cy, Pl.and_r(Bool.not(S.is_k(node, t)), cx && cy, z)))),
        z => off_four(rest, node, x, y, z))

def low_off(+tiles: +List<B.Tile>, +node: Bool, +x: Nat, +y: Nat, +p: Nat, +q: Nat, +ex: {x == 4n+p : Nat}, +ey: {y == 4n+q : Nat}, +f: Yes(S.off_k(B.shift(tiles), node, x, y))) -> Yes(S.off_k(tiles, node, p, q)):
  PF.to(S.off_k(B.shift(tiles), node, 4n+p, 4n+q), S.off_k(tiles, node, p, q), S.off_shift(tiles, node, p, q),
    (%ex : Yes(S.off_k(B.shift(tiles), node, _, 4n+q)) %ey : Yes(S.off_k(B.shift(tiles), node, x, _)) f))

def stand_at(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +v: S.Cell, +n: Yes(S.node_in(tiles, v)), +x: Nat, +y: Nat,
    +f0: Yes(S.off_k(B.shift(tiles), False{}, x, y)), +f1: Yes(S.off_k(B.shift(tiles), True{}, x, y)), +p: Nat, +q: Nat, +ex: {x == 4n+p : Nat}, +ey: {y == 4n+q : Nat}) -> Stand(tiles, v, x, y):
  +g0 = {low_off(tiles, False{}, x, y, p, q, ex, ey, f0) : Yes(S.off_k(tiles, False{}, p, q))}
  +g1 = {low_off(tiles, True{}, x, y, p, q, ex, ey, f1) : Yes(S.off_k(tiles, True{}, p, q))}
  %Equal.sym(Nat, x, 4n+p, ex) : Stand(tiles, v, _, y)
  %Equal.sym(Nat, y, 4n+q, ey) : Stand(tiles, v, 4n+p, _)
  stand_in(tiles, a, v, n, p, q, g0, g1, S.in_parts(B.bounds(tiles), p, q, S.und_in(tiles, B.bounds(tiles), p, q, S.boxed_all(tiles), S.off_und(tiles, False{}, p, q, g0))))

def stand_low(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +v: S.Cell, +n: Yes(S.node_in(tiles, v)), +x: Nat, +y: Nat,
    +f0: Yes(S.off_k(B.shift(tiles), False{}, x, y)), +f1: Yes(S.off_k(B.shift(tiles), True{}, x, y)), fx: Four(x), fy: Four(y)) -> Stand(tiles, v, x, y):
  (+p, ex) = fx
  (+q, ey) = fy
  stand_at(tiles, a, v, n, x, y, f0, f1, p, q, ex, ey)

# A place under one of the print's own blocks that is no smelter and no node.
def stand(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +v: S.Cell, +n: Yes(S.node_in(tiles, v)), +k: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), k, t),
    +s: Yes(Bool.not(PF.sm(t))), +o: Yes(Bool.not(PF.nd(t))), +x: Nat, +y: Nat, +c: Yes(B.covers(t, x, y))) -> Stand(tiles, v, x, y):
  +us = {B.shift(tiles) : +List<B.Tile>}
  +f0 = {off_get(us, k, t, False{}, x, y, e, s, c) : Yes(S.off_k(us, False{}, x, y))}
  +f1 = {off_get(us, k, t, True{}, x, y, e, o, c) : Yes(S.off_k(us, True{}, x, y))}
  +r = {off_four(tiles, False{}, x, y, f0) : Yes(Nat.is_le(4n, x) && Nat.is_le(4n, y))}
  stand_low(tiles, a, v, n, x, y, f0, f1, four_on(x, Pl.and_l(Nat.is_le(4n, x), Nat.is_le(4n, y), r)), four_on(y, Pl.and_r(Nat.is_le(4n, x), Nat.is_le(4n, y), r)))

def off_base(+p: Nat, +a: Nat, +b: Nat, h: Yes(Nat.is_eq(Nat.add(p, a), Nat.add(p, b)))) -> {a == b : Nat}:
  A.add_cancel_l(p, a, b, PF.same_nat(Nat.add(p, a), Nat.add(p, b), h))

def up_two(-c: Nat, -j: Nat, h: {c == j : Nat} | {c == 1n+j : Nat}) -> {1n+c == 1n+j : Nat} | {1n+c == 2n+j : Nat}:
  match h:
    case Inl{e}:
      Inl{Equal.cong(Nat, Nat, z => 1n+z, c, j, e)}
    case Inr{e}:
      Inr{Equal.cong(Nat, Nat, z => 1n+z, c, 1n+j, e)}

def two_in(+a: Nat, +i: Nat, y: Yes(Nat.is_le(i, a)), z: Yes(Nat.is_lt(a, Nat.add(i, 2n)))) -> {a == i : Nat} | {a == 1n+i : Nat}:
  match a i:
    case 0n 0n:
      Inl{{==}}
    case 1n 0n:
      Inr{{==}}
    case 2n+c 0n:
      Empty.absurd({2n+c == 0n : Nat} | {2n+c == 1n : Nat}, A.not_lt_zero(c, z))
    case 0n 1n+j:
      Empty.absurd({0n == 1n+j : Nat} | {0n == 2n+j : Nat}, A.false_true(y))
    case 1n++c 1n++j:
      up_two(c, j, two_in(c, j, y, z))

def drop_in(p: Nat, +a: Nat, +i: Nat, +n: Nat, h: Yes(M.inside(Nat.add(p, a), Nat.add(p, i), n))) -> Yes(M.inside(a, i, n)):
  match p:
    case 0n:
      h
    case 1n+r:
      drop_in(r, a, i, n, h)

# The eight cells of a ring, by side and place.
def Sides(-lo: Nat, -hi: Nat, -a: Nat) -> Type:
  {a == lo : Nat} | {a == hi : Nat}

def side_of(+p: Nat, +a: Nat, +i: Nat, +n: Nat, +h: Yes(Nat.is_eq(1n+Nat.add(p, a), Nat.add(p, i)) || Nat.is_eq(Nat.add(p, a), Nat.add(Nat.add(p, i), n)))) -> Sides(A.pred(i), Nat.add(n, i), a):
  S.either(Nat.is_eq(1n+Nat.add(p, a), Nat.add(p, i)), Nat.is_eq(Nat.add(p, a), Nat.add(Nat.add(p, i), n)), Sides(A.pred(i), Nat.add(n, i), a), h,
    y => Inl{Equal.sym(Nat, A.pred(i), a, Equal.cong(Nat, Nat, z => A.pred(z), i, 1n+a, off_base(p, i, 1n+a,
      (%Equal.sym(Nat, Nat.add(p, 1n+a), 1n+Nat.add(p, a), A.add_succ(p, a)) : Yes(Nat.is_eq(Nat.add(p, i), _)) turn_eq(1n+Nat.add(p, a), Nat.add(p, i), y)))))},
    y => Inr{off_base(p, a, Nat.add(n, i), (%Equal.sym(Nat, Nat.add(n, i), Nat.add(i, n), A.add_comm(n, i)) : Yes(Nat.is_eq(Nat.add(p, a), Nat.add(p, _)))
      %A.add_assoc(p, i, n) : Yes(Nat.is_eq(Nat.add(p, a), _)) y))})

def same_self(a: S.Cell) -> Yes(S.same(a, a)):
  match a:
    case S.Cell{+i, +j}:
      Pl.and_i(Nat.is_eq(i, i), Nat.is_eq(j, j), A.is_eq_refl(i), A.is_eq_refl(j))

def has_put(-c: S.Cell, +a: S.Cell, -r: +List<S.Cell>, h: {c == a : S.Cell}) -> Yes(S.has(c <> r, a)):
  %Equal.sym(S.Cell, c, a, h) : Yes(S.same(_, a) || S.has(r, a))
  PF.or_l(S.same(a, a), S.has(r, a), same_self(a))

def cell_eq(-a: Nat, -b: Nat, -i: Nat, -j: Nat, x: {a == i : Nat}, y: {b == j : Nat}) -> {S.Cell{i, j} == S.Cell{a, b} : S.Cell}:
  %x : {S.Cell{_, j} == S.Cell{a, b} : S.Cell}
  %y : {S.Cell{a, _} == S.Cell{a, b} : S.Cell}
  {==}

def has_next(+b: S.Cell, +r: +List<S.Cell>, +c: S.Cell, h: Yes(S.has(r, c))) -> Yes(S.has(b <> r, c)):
  PF.or_r(S.same(b, c), S.has(r, c), h)

def ring_x(+i: Nat, +j: Nat, +a: Nat, +b: Nat, sx: Sides(A.pred(i), 2n+i, a), sy: {b == j : Nat} | {b == 1n+j : Nat}) -> Yes(S.has(S.ring(S.Cell{i, j}), S.Cell{a, b})):
  match sx sy:
    case Inl{x} Inl{y}:
      has_put(S.Cell{A.pred(i), j}, S.Cell{a, b}, (S.Cell{A.pred(i), 1n+j} <> (S.Cell{2n+i, j} <> (S.Cell{2n+i, 1n+j} <> [S.Cell{i, A.pred(j)}, S.Cell{1n+i, A.pred(j)}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}]))), cell_eq(a, b, A.pred(i), j, x, y))
    case Inl{x} Inr{y}:
      has_next(S.Cell{A.pred(i), j}, (S.Cell{A.pred(i), 1n+j} <> (S.Cell{2n+i, j} <> (S.Cell{2n+i, 1n+j} <> [S.Cell{i, A.pred(j)}, S.Cell{1n+i, A.pred(j)}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}]))), S.Cell{a, b}, has_put(S.Cell{A.pred(i), 1n+j}, S.Cell{a, b}, (S.Cell{2n+i, j} <> (S.Cell{2n+i, 1n+j} <> [S.Cell{i, A.pred(j)}, S.Cell{1n+i, A.pred(j)}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}])), cell_eq(a, b, A.pred(i), 1n+j, x, y)))
    case Inr{x} Inl{y}:
      has_next(S.Cell{A.pred(i), j}, (S.Cell{A.pred(i), 1n+j} <> (S.Cell{2n+i, j} <> (S.Cell{2n+i, 1n+j} <> [S.Cell{i, A.pred(j)}, S.Cell{1n+i, A.pred(j)}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}]))), S.Cell{a, b}, has_next(S.Cell{A.pred(i), 1n+j}, (S.Cell{2n+i, j} <> (S.Cell{2n+i, 1n+j} <> [S.Cell{i, A.pred(j)}, S.Cell{1n+i, A.pred(j)}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}])), S.Cell{a, b}, has_put(S.Cell{2n+i, j}, S.Cell{a, b}, (S.Cell{2n+i, 1n+j} <> [S.Cell{i, A.pred(j)}, S.Cell{1n+i, A.pred(j)}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}]), cell_eq(a, b, 2n+i, j, x, y))))
    case Inr{x} Inr{y}:
      has_next(S.Cell{A.pred(i), j}, (S.Cell{A.pred(i), 1n+j} <> (S.Cell{2n+i, j} <> (S.Cell{2n+i, 1n+j} <> [S.Cell{i, A.pred(j)}, S.Cell{1n+i, A.pred(j)}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}]))), S.Cell{a, b}, has_next(S.Cell{A.pred(i), 1n+j}, (S.Cell{2n+i, j} <> (S.Cell{2n+i, 1n+j} <> [S.Cell{i, A.pred(j)}, S.Cell{1n+i, A.pred(j)}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}])), S.Cell{a, b}, has_next(S.Cell{2n+i, j}, (S.Cell{2n+i, 1n+j} <> [S.Cell{i, A.pred(j)}, S.Cell{1n+i, A.pred(j)}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}]), S.Cell{a, b}, has_put(S.Cell{2n+i, 1n+j}, S.Cell{a, b}, [S.Cell{i, A.pred(j)}, S.Cell{1n+i, A.pred(j)}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}], cell_eq(a, b, 2n+i, 1n+j, x, y)))))

def ring_y4(+i: Nat, +o: Nat, +t: Nat, +a: Nat, +b: Nat, sy: Sides(o, t, b), sx: {a == i : Nat} | {a == 1n+i : Nat}) -> Yes(S.has([S.Cell{i, o}, S.Cell{1n+i, o}, S.Cell{i, t}, S.Cell{1n+i, t}], S.Cell{a, b})):
  match sy sx:
    case Inl{y} Inl{x}:
      has_put(S.Cell{i, o}, S.Cell{a, b}, (S.Cell{1n+i, o} <> (S.Cell{i, t} <> [S.Cell{1n+i, t}])), cell_eq(a, b, i, o, x, y))
    case Inl{y} Inr{x}:
      has_next(S.Cell{i, o}, (S.Cell{1n+i, o} <> (S.Cell{i, t} <> [S.Cell{1n+i, t}])), S.Cell{a, b}, has_put(S.Cell{1n+i, o}, S.Cell{a, b}, (S.Cell{i, t} <> [S.Cell{1n+i, t}]), cell_eq(a, b, 1n+i, o, x, y)))
    case Inr{y} Inl{x}:
      has_next(S.Cell{i, o}, (S.Cell{1n+i, o} <> (S.Cell{i, t} <> [S.Cell{1n+i, t}])), S.Cell{a, b}, has_next(S.Cell{1n+i, o}, (S.Cell{i, t} <> [S.Cell{1n+i, t}]), S.Cell{a, b}, has_put(S.Cell{i, t}, S.Cell{a, b}, [S.Cell{1n+i, t}], cell_eq(a, b, i, t, x, y))))
    case Inr{y} Inr{x}:
      has_next(S.Cell{i, o}, (S.Cell{1n+i, o} <> (S.Cell{i, t} <> [S.Cell{1n+i, t}])), S.Cell{a, b}, has_next(S.Cell{1n+i, o}, (S.Cell{i, t} <> [S.Cell{1n+i, t}]), S.Cell{a, b}, has_next(S.Cell{i, t}, [S.Cell{1n+i, t}], S.Cell{a, b}, has_put(S.Cell{1n+i, t}, S.Cell{a, b}, Nil{}, cell_eq(a, b, 1n+i, t, x, y)))))

def ring_y(+i: Nat, +j: Nat, +a: Nat, +b: Nat, sy: Sides(A.pred(j), 2n+j, b), sx: {a == i : Nat} | {a == 1n+i : Nat}) -> Yes(S.has(S.ring(S.Cell{i, j}), S.Cell{a, b})):
  +l = {A.pred(i) : Nat}
  +o = {A.pred(j) : Nat}
  +c = {S.Cell{a, b} : S.Cell}
  +r4 = {[S.Cell{i, o}, S.Cell{1n+i, o}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}] : +List<S.Cell>}
  +r3 = {S.Cell{2n+i, 1n+j} <> r4 : +List<S.Cell>}
  +r2 = {S.Cell{2n+i, j} <> r3 : +List<S.Cell>}
  +r1 = {S.Cell{l, 1n+j} <> r2 : +List<S.Cell>}
  has_next(S.Cell{l, j}, r1, c, has_next(S.Cell{l, 1n+j}, r2, c, has_next(S.Cell{2n+i, j}, r3, c, has_next(S.Cell{2n+i, 1n+j}, r4, c,
    ring_y4(i, o, 2n+j, a, b, sy, sx)))))

def two_of(+a: Nat, +i: Nat, +h: Yes(M.inside(a, i, 2n))) -> {a == i : Nat} | {a == 1n+i : Nat}:
  two_in(a, i, Pl.and_l(Nat.is_le(i, a), Nat.is_lt(a, Nat.add(i, 2n)), h), Pl.and_r(Nat.is_le(i, a), Nat.is_lt(a, Nat.add(i, 2n)), h))

# A place beside the smelter whose corner is the cell i, j.
def in_ring(+p: Nat, +q: Nat, +i: Nat, +j: Nat, +a: Nat, +b: Nat, h: Yes(edge(Nat.add(p, i), Nat.add(q, j), 2n, Nat.add(p, a), Nat.add(q, b)))) -> Yes(S.has(S.ring(S.Cell{i, j}), S.Cell{a, b})):
  +x = {Nat.add(p, i) : Nat}
  +y = {Nat.add(q, j) : Nat}
  +u = {Nat.add(p, a) : Nat}
  +v = {Nat.add(q, b) : Nat}
  +sx = {Nat.is_eq(1n+u, x) || Nat.is_eq(u, Nat.add(x, 2n)) : Bool}
  +sy = {Nat.is_eq(1n+v, y) || Nat.is_eq(v, Nat.add(y, 2n)) : Bool}
  S.either(sx && M.inside(v, y, 2n), sy && M.inside(u, x, 2n), Yes(S.has(S.ring(S.Cell{i, j}), S.Cell{a, b})), h,
    +z => ring_x(i, j, a, b, side_of(p, a, i, 2n, Pl.and_l(sx, M.inside(v, y, 2n), z)), two_of(b, j, drop_in(q, b, j, 2n, Pl.and_r(sx, M.inside(v, y, 2n), z)))),
    +z => ring_y(i, j, a, b, side_of(q, b, j, 2n, Pl.and_l(sy, M.inside(u, x, 2n), z)), two_of(a, i, drop_in(p, a, i, 2n, Pl.and_r(sy, M.inside(u, x, 2n), z)))))

def kept(b: Bool, +c: S.Cell, +r: +List<S.Cell>, +d: S.Cell, e: Yes(S.same(c, d)), y: Yes(b)) -> Yes(S.has(S.keep(b, c, r), d)):
  match b:
    case True{}:
      PF.or_l(S.same(c, d), S.has(r, d), e)
    case False{}:
      Empty.absurd(Yes(S.has(r, d)), A.false_true(y))

def kept_rest(b: Bool, +c: S.Cell, +r: +List<S.Cell>, +d: S.Cell, y: Yes(S.has(r, d))) -> Yes(S.has(S.keep(b, c, r), d)):
  match b:
    case True{}:
      has_next(c, r, d, y)
    case False{}:
      y

def free_has(cs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +c: S.Cell, y: Yes(S.has(cs, c)), +g: Yes(S.free(w, h, ss, v, c))) -> Yes(S.has(S.frees(cs, w, h, ss, v), c)):
  match cs:
    case Nil{}:
      y
    case Con{+b, +r}:
      +rest = {S.frees(r, w, h, ss, v) : +List<S.Cell>}
      S.either(S.same(b, c), S.has(r, c), Yes(S.has(S.keep(S.free(w, h, ss, v, b), b, rest), c)), y,
        +e => kept(S.free(w, h, ss, v, b), b, rest, c, e, (%Equal.sym(S.Cell, b, c, S.same_eq(b, c, e)) : Yes(S.free(w, h, ss, v, _)) g)),
        e => kept_rest(S.free(w, h, ss, v, b), b, rest, c, free_has(r, w, h, ss, v, c, e, g)))

def Cornered(-cs: +List<S.Cell>, -t: B.Tile, -p: Nat, -q: Nat) -> Type:
  &c: S.Cell -> (Yes(S.has(cs, c)) & Yes(S.corner(t, p, q, c)))

def cornered_next(+b: S.Cell, +r: +List<S.Cell>, -t: B.Tile, -p: Nat, -q: Nat, h: Cornered(r, t, p, q)) -> Cornered(b <> r, t, p, q):
  (+c, a) = h
  (y, z) = a
  (c, (has_next(b, r, c, y), z))

def seat_cell(cs: +List<S.Cell>, +t: B.Tile, +p: Nat, +q: Nat, h: Yes(S.seated(cs, t, p, q))) -> Cornered(cs, t, p, q):
  match cs:
    case Nil{}:
      Empty.absurd(Cornered(Nil{}, t, p, q), A.false_true(h))
    case Con{+b, +r}:
      S.either(S.corner(t, p, q, b), S.seated(r, t, p, q), Cornered(b <> r, t, p, q), h,
        z => (b, (has_put(b, b, r, {==}), z)), z => cornered_next(b, r, t, p, q, seat_cell(r, t, p, q, z)))

def len_add(xs: +List<B.Tile>, +ys: +List<B.Tile>, k: Nat, +h: Yes(Nat.is_lt(k, List.length(&2, B.Tile, xs)))) -> {List.get(&2, B.Tile, List.append(&2, B.Tile, xs, ys), k) == List.get(&2, B.Tile, xs, k) : Maybe<&2, B.Tile>}:
  match xs k:
    case Nil{} k:
      Empty.absurd({List.get(&2, B.Tile, ys, k) == List.get(&2, B.Tile, Nil{}, k) : Maybe<&2, B.Tile>}, A.not_lt_zero(k, h))
    case Con{+x, +r} 0n:
      {==}
    case Con{+x, +r} 1n++j:
      len_add(r, ys, j, h)

def sm_two(b: B.Block, h: Yes(PF.smelts(b))) -> {B.size(b) == 2n : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({B.size(B.Node{}) == 2n : Nat}, A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd({B.size(B.Conveyor{}) == 2n : Nat}, A.false_true(h))
    case B.Titanium{}:
      Empty.absurd({B.size(B.Titanium{}) == 2n : Nat}, A.false_true(h))
    case B.Armored{}:
      Empty.absurd({B.size(B.Armored{}) == 2n : Nat}, A.false_true(h))
    case B.Plastanium{}:
      Empty.absurd({B.size(B.Plastanium{}) == 2n : Nat}, A.false_true(h))
    case B.Junction{}:
      Empty.absurd({B.size(B.Junction{}) == 2n : Nat}, A.false_true(h))
    case B.Bridge{}:
      Empty.absurd({B.size(B.Bridge{}) == 2n : Nat}, A.false_true(h))
    case B.Phase{}:
      Empty.absurd({B.size(B.Phase{}) == 2n : Nat}, A.false_true(h))
    case B.Sorter{}:
      Empty.absurd({B.size(B.Sorter{}) == 2n : Nat}, A.false_true(h))
    case B.Inverted{}:
      Empty.absurd({B.size(B.Inverted{}) == 2n : Nat}, A.false_true(h))
    case B.Router{}:
      Empty.absurd({B.size(B.Router{}) == 2n : Nat}, A.false_true(h))
    case B.Distributor{}:
      Empty.absurd({B.size(B.Distributor{}) == 2n : Nat}, A.false_true(h))
    case B.Overflow{}:
      Empty.absurd({B.size(B.Overflow{}) == 2n : Nat}, A.false_true(h))
    case B.Underflow{}:
      Empty.absurd({B.size(B.Underflow{}) == 2n : Nat}, A.false_true(h))
    case B.Unloader{}:
      Empty.absurd({B.size(B.Unloader{}) == 2n : Nat}, A.false_true(h))
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == 2n : Nat}, A.false_true(h))
    case B.Void{}:
      Empty.absurd({B.size(B.Void{}) == 2n : Nat}, A.false_true(h))

# The corner of ti as numbers.
def edge_at(t: B.Tile, +p: Nat, +q: Nat, +g: Nat, +l: Nat, +u: Nat, +w: Nat, +k: Yes(S.corner(t, p, q, S.Cell{g, l})), h: Yes(edge_of(t, u, w))) -> Yes(edge(Nat.add(p, g), Nat.add(q, l), 2n, u, w)):
  match t:
    case B.Tile{+b, +x, +y, r, s, o, ls}:
      +e = {Pl.and_r(PF.smelts(b), Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)), k) : Yes(Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)))}
      %PF.same_nat(x, Nat.add(p, g), Pl.and_l(Nat.is_eq(x, Nat.add(p, g)), Nat.is_eq(y, Nat.add(q, l)), e)) : Yes(edge(_, Nat.add(q, l), 2n, u, w))
      %PF.same_nat(y, Nat.add(q, l), Pl.and_r(Nat.is_eq(x, Nat.add(p, g)), Nat.is_eq(y, Nat.add(q, l)), e)) : Yes(edge(x, _, 2n, u, w))
      %sm_two(b, Pl.and_l(PF.smelts(b), Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)), k)) : Yes(edge(x, y, _, u, w))
      h

# ---- Every smelter that works touches a free cell ----

# Where the smelter with corner c may have its movers: a free cell about it.
def wet(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +c: S.Cell) -> Bool:
  S.some(S.frees(S.ring(c), w, h, ss, v))

def has_some(cs: +List<S.Cell>, -c: S.Cell, y: Yes(S.has(cs, c))) -> Yes(S.some(cs)):
  match cs:
    case Nil{}:
      y
    case Con{b, r}:
      {==}

def wet_at(+tiles: +List<B.Tile>, +v: S.Cell, +t: B.Tile, d: S.Cell, +cd: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d)), +u: Nat, +w: Nat, +e: Yes(edge_of(t, u, w)), h: Stand(tiles, v, u, w)) ->
    Yes(wet(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, d)):
  match d:
    case S.Cell{+g, +l}:
      (+x, h1) = h
      (+y, h2) = h1
      (+ex, h3) = h2
      (+ey, f) = h3
      has_some(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{x, y},
        free_has(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, S.Cell{x, y}, in_ring(S.base_x(tiles), S.base_y(tiles), g, l, x, y,
          (%ex : Yes(edge(Nat.add(S.base_x(tiles), g), Nat.add(S.base_y(tiles), l), 2n, _, Nat.add(S.base_y(tiles), y))) %ey : Yes(edge(Nat.add(S.base_x(tiles), g), Nat.add(S.base_y(tiles), l), 2n, u, _)) edge_at(t, S.base_x(tiles), S.base_y(tiles), g, l, u, w, cd, e))), f))

# q is a mover of the print beside the smelter t.
def wet_near(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +v: S.Cell, +nv: Yes(S.node_in(tiles, v)), +t: B.Tile, +d: S.Cell, +cd: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d)),
    +m: Nat, +q: B.Tile, +eq: TileAt(B.shift(tiles), m, q), +ns: Yes(Bool.not(PF.sm(q))), +nn: Yes(Bool.not(PF.nd(q))), h: Beside(q, t)) -> Yes(wet(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, d)):
  (+u, h1) = h
  (+w, h2) = h1
  (+c, e) = h2
  wet_at(tiles, v, t, d, cd, u, w, e, stand(tiles, a, v, nv, m, q, eq, ns, nn, u, w, c))

def side_touched(m: Maybe<&2, Game.Rot>, y: Yes(B.is_side(m))) -> Yes(touched(m)):
  match m:
    case None{}:
      y
    case Some{d}:
      {==}

# A node hands nothing out.
def node_mute(b: B.Block, +d: B.Dock, +w: Maybe<&2, B.Way>, y: Yes(B.is_node(b))) -> {Slope.role(b, d, w) == Slope.Dead{} : Slope.Role}:
  match b:
    case B.Node{}:
      {==}
    case B.Smelter{}:
      Empty.absurd({Slope.role(B.Smelter{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Conveyor{}:
      Empty.absurd({Slope.role(B.Conveyor{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Titanium{}:
      Empty.absurd({Slope.role(B.Titanium{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Armored{}:
      Empty.absurd({Slope.role(B.Armored{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Plastanium{}:
      Empty.absurd({Slope.role(B.Plastanium{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Junction{}:
      Empty.absurd({Slope.role(B.Junction{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Bridge{}:
      Empty.absurd({Slope.role(B.Bridge{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Phase{}:
      Empty.absurd({Slope.role(B.Phase{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Sorter{}:
      Empty.absurd({Slope.role(B.Sorter{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Inverted{}:
      Empty.absurd({Slope.role(B.Inverted{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Router{}:
      Empty.absurd({Slope.role(B.Router{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Distributor{}:
      Empty.absurd({Slope.role(B.Distributor{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Overflow{}:
      Empty.absurd({Slope.role(B.Overflow{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Underflow{}:
      Empty.absurd({Slope.role(B.Underflow{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Unloader{}:
      Empty.absurd({Slope.role(B.Unloader{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Driver{}:
      Empty.absurd({Slope.role(B.Driver{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))
    case B.Void{}:
      Empty.absurd({Slope.role(B.Void{}, d, w) == Slope.Dead{} : Slope.Role}, A.false_true(y))

def node_dead(m: Slope.Site, +i: Nat, +p: B.Tile, y: Yes(PF.nd(p))) -> {Slope.kd(m, i, p) == Slope.Dead{} : Slope.Role}:
  match m:
    case Slope.Site{+all, ds}:
      node_mute(B.block_of(p), B.dock_at(ds, Some{i}), B.link_way(all, p), y)

def dead_aside(m: Maybe<&2, Game.Rot>, -r: Game.Rot, -o: B.Sides, -kq: Slope.Role, -rq: Game.Rot, -u: Bool, y: Yes(Slope.aside(m, Slope.Dead{}, r, o, kq, rq, u))) -> Empty:
  match m:
    case None{}:
      A.false_true(y)
    case Some{d}:
      A.false_true(y)

def no_node(+m: Slope.Site, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, nb: Yes(Slope.beamed(Slope.link(m, p), j)) -> Empty, +y: Yes(PF.nd(p)),
    h: Yes(Slope.aside(B.touching(p, q), Slope.kd(m, i, p), B.rot_of(p), Slope.open_at(m, i), Slope.kd(m, j, q), B.rot_of(q), Slope.is_unl(B.block_of(q)))) | Yes(Slope.beamed(Slope.link(m, p), j))) -> Empty:
  match h:
    case Inl{z}:
      dead_aside(B.touching(p, q), B.rot_of(p), Slope.open_at(m, i), Slope.kd(m, j, q), B.rot_of(q), Slope.is_unl(B.block_of(q)),
        (%node_dead(m, i, p, y) : Yes(Slope.aside(B.touching(p, q), _, B.rot_of(p), Slope.open_at(m, i), Slope.kd(m, j, q), B.rot_of(q), Slope.is_unl(B.block_of(q)))) z))
    case Inr{z}:
      nb(z)

def no_span(b: B.Block, y: Yes(PF.smelts(b)), z: Yes(Slope.is_span(b))) -> Empty:
  match b:
    case B.Smelter{}:
      A.false_true(z)
    case B.Node{}:
      A.false_true(y)
    case B.Conveyor{}:
      A.false_true(y)
    case B.Titanium{}:
      A.false_true(y)
    case B.Armored{}:
      A.false_true(y)
    case B.Plastanium{}:
      A.false_true(y)
    case B.Junction{}:
      A.false_true(y)
    case B.Bridge{}:
      A.false_true(y)
    case B.Phase{}:
      A.false_true(y)
    case B.Sorter{}:
      A.false_true(y)
    case B.Inverted{}:
      A.false_true(y)
    case B.Router{}:
      A.false_true(y)
    case B.Distributor{}:
      A.false_true(y)
    case B.Overflow{}:
      A.false_true(y)
    case B.Underflow{}:
      A.false_true(y)
    case B.Unloader{}:
      A.false_true(y)
    case B.Driver{}:
      A.false_true(y)
    case B.Void{}:
      A.false_true(y)

def no_smelt(+m: Slope.Site, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, +sq: Yes(PF.sm(q)), y: Yes(Bool.not(Slope.is_oven(Slope.kd(m, i, p)) && Slope.is_oven(Slope.kd(m, j, q)))), z: Yes(PF.sm(p))) -> Empty:
  Pl.not_yes(Slope.is_oven(Slope.kd(m, i, p)) && Slope.is_oven(Slope.kd(m, j, q)), y,
    Pl.and_i(Slope.is_oven(Slope.kd(m, i, p)), Slope.is_oven(Slope.kd(m, j, q)),
      (%Equal.sym(Slope.Role, Slope.kd(m, i, p), Slope.Oven{}, Slope.sm_kd(m, i, p, z)) : Yes(Slope.is_oven(_)) {==}),
      (%Equal.sym(Slope.Role, Slope.kd(m, j, q), Slope.Oven{}, Slope.sm_kd(m, j, q, sq)) : Yes(Slope.is_oven(_)) {==})))

# A smelter gets no items over a bridge.
def no_beam(+m: Slope.Site, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, +b: Slope.Here(Slope.all_of(m), j, q), +sq: Yes(PF.sm(q)), z: Yes(Slope.beamed(Slope.link(m, p), j))) -> Empty:
  no_span(B.block_of(q), sq, Pl.and_r(Slope.is_span(B.block_of(p)), Slope.is_span(B.block_of(q)), Slope.link_span(m, p, j, q, b, z)))

# Blocks outside the print touch no smelter.
def in_pre(b: Bool, +ts: +List<B.Tile>, +us: +List<B.Tile>, +o: Yes(Slope.lones(us, ts)), +i: Nat, +p: B.Tile, +a: Slope.Here(PF.plus(ts, us), i, p), +j: Nat, +q: B.Tile, +h: Slope.Here(PF.plus(ts, us), j, q), +sq: Yes(PF.sm(q)),
    +y: Yes(PF.side(p, q)), +e: {Nat.is_lt(i, B.tlen(ts)) == b : Bool}) -> TileAt(ts, i, p):
  match b:
    case True{}:
      Equal.trans(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, i), List.get(&2, B.Tile, PF.plus(ts, us), i), Some{p},
        Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, PF.plus(ts, us), i), List.get(&2, B.Tile, ts, i), len_add(ts, us, i, e)), a)
    case False{}:
      Empty.absurd(TileAt(ts, i, p), Slope.no_touch(ts, us, p, j, q, h, o, Slope.late(ts, us, ts, i, p, a, o, Slope.not_lt(i, B.tlen(ts), e)), sq, y))

# The mover that brings the smelter t its raw items.
def wet_by(+tiles: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +xs: +List<Nat>, +cc: Nat, +a: Yes(B.apart(B.shift(tiles))), +o: Yes(Slope.lones(us, B.shift(tiles))), +v: S.Cell, +nv: Yes(S.node_in(tiles, v)),
    +k: Nat, +t: B.Tile, +h: Slope.Here(PF.plus(B.shift(tiles), us), k, t), +st: Yes(PF.sm(t)), +d: S.Cell, +cd: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d)),
    +i: Nat, +p: B.Tile, +b: Slope.Here(PF.plus(B.shift(tiles), us), i, p), +y: Yes(Slope.edge(True{}, Slope.Site{PF.plus(B.shift(tiles), us), ds}, i, p, k, t))) -> Yes(wet(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, d)):
  +m = {Slope.Site{PF.plus(B.shift(tiles), us), ds} : Slope.Site}
  +hd = {Pl.and_l(Slope.hands(m, i, p, k, t), Bool.not(Slope.is_oven(Slope.kd(m, i, p)) && Slope.is_oven(Slope.kd(m, k, t))), y) : Yes(Slope.hands(m, i, p, k, t))}
  +no = {Pl.and_r(Slope.hands(m, i, p, k, t), Bool.not(Slope.is_oven(Slope.kd(m, i, p)) && Slope.is_oven(Slope.kd(m, k, t))), y) : Yes(Bool.not(Slope.is_oven(Slope.kd(m, i, p)) && Slope.is_oven(Slope.kd(m, k, t))))}
  +sd = {Slope.hands_side(m, i, p, k, t, Slope.hands_or(m, i, p, k, t, hd), z => no_beam(m, i, p, k, t, h, st, z)) : Yes(PF.side(p, t))}
  wet_near(tiles, a, v, nv, t, d, cd, i, p, in_pre(Nat.is_lt(i, B.tlen(B.shift(tiles))), B.shift(tiles), us, o, i, p, b, k, t, h, st, sd, {==}),
    Pl.not_i(PF.sm(p), z => no_smelt(m, i, p, k, t, st, no, z)),
    Pl.not_i(PF.nd(p), +z => no_node(m, i, p, k, t, x => no_beam(m, i, p, k, t, h, st, x), z, Slope.hands_or(m, i, p, k, t, hd))),
    touch_to(p, t, side_touched(B.touching(p, t), sd)))

def wet_found(+tiles: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +xs: +List<Nat>, +cc: Nat, +a: Yes(B.apart(B.shift(tiles))), +o: Yes(Slope.lones(us, B.shift(tiles))), +v: S.Cell, +nv: Yes(S.node_in(tiles, v)),
    +k: Nat, +t: B.Tile, +h: Slope.Here(PF.plus(B.shift(tiles), us), k, t), +st: Yes(PF.sm(t)), +d: S.Cell, +cd: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d)),
    f: Slope.Found(~Slope.Goal, ~Slope.leads, Slope.Goal{True{}, Slope.Site{PF.plus(B.shift(tiles), us), ds}, xs, cc, k, t}, PF.plus(B.shift(tiles), us))) -> Yes(wet(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, d)):
  (+i, f1) = f
  (+p, f2) = f1
  (+b, y) = f2
  wet_by(tiles, us, ds, xs, cc, a, o, v, nv, k, t, h, st, d, cd, i, p, b, Slope.leads_edge(True{}, Slope.Site{PF.plus(B.shift(tiles), us), ds}, xs, cc, k, t, i, p, y))

# A smelter that raw items reach stands beside a free cell, wherever the node v is.
def wet_keen(+tiles: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +xs: +List<Nat>, +cr: Nat, +gr: Slope.Grown(True{}, Slope.Site{PF.plus(B.shift(tiles), us), ds}, B.tlen(B.shift(tiles)), xs, cr),
    +a: Yes(B.apart(B.shift(tiles))), +o: Yes(Slope.lones(us, B.shift(tiles))), +v: S.Cell, +nv: Yes(S.node_in(tiles, v)),
    +k: Nat, +t: B.Tile, +h: Slope.Here(PF.plus(B.shift(tiles), us), k, t), +st: Yes(PF.sm(t)), +r: Yes(Slope.pos(Slope.rk(xs, k))), +d: S.Cell, +cd: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d))) -> Yes(wet(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, d)):
  +all = {PF.plus(B.shift(tiles), us) : +List<B.Tile>}
  +m = {Slope.Site{all, ds} : Slope.Site}
  +g = {Slope.Goal{True{}, m, xs, Slope.rk(xs, k), k, t} : Slope.Goal}
  wet_found(tiles, us, ds, xs, Slope.rk(xs, k), a, o, v, nv, k, t, h, st, d, cd,
    Slope.some_e(~Slope.Goal, ~Slope.leads, g, all, all, 0n, {==},
      (%Slope.pick_some(~Slope.Goal, ~Slope.leads, g, all, 0n) : Yes(_)
       Slope.rooted_e(True{}, m, B.tlen(B.shift(tiles)), xs, cr, gr, k, t, h, r, Slope.keen_seed(B.shift(tiles), us, ds, k, t, h, o, st)))))

# ---- Counting them ----

def wets(cs: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{+c, r}:
      Nat.add(PF.bit(S.corner_at(us, p, q, c) && wet(w, h, ss, v, c)), wets(r, us, p, q, w, h, ss, v))

def wets1(cs: +List<S.Cell>, +t: B.Tile, +p: Nat, +q: Nat, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{+c, r}:
      Nat.add(PF.bit(S.corner(t, p, q, c) && wet(w, h, ss, v, c)), wets1(r, t, p, q, w, h, ss, v))

def bit_two(a: Bool, b: Bool, e: Bool, no: Yes(a) -> Yes(b) -> Empty) -> Yes(Nat.is_le(Nat.add(PF.bit(a && e), PF.bit(b && e)), PF.bit((a || b) && e))):
  match a b e:
    case True{} True{} e:
      Empty.absurd(Yes(Nat.is_le(Nat.add(PF.bit(e), PF.bit(e)), PF.bit(e))), no({==}, {==}))
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} e:
      {==}

def wets_add(cs: +List<S.Cell>, +t: B.Tile, +r: +List<B.Tile>, +p: Nat, +q: Nat, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +a: Yes(B.clear_of(r, t))) ->
    Yes(Nat.is_le(Nat.add(wets1(cs, t, p, q, w, h, ss, v), wets(cs, r, p, q, w, h, ss, v)), wets(cs, t <> r, p, q, w, h, ss, v))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +rest}:
      +x = {S.corner(t, p, q, c) : Bool}
      +z = {S.corner_at(r, p, q, c) : Bool}
      +e = {wet(w, h, ss, v, c) : Bool}
      %Pl.swap4(PF.bit(x && e), PF.bit(z && e), wets1(rest, t, p, q, w, h, ss, v), wets(rest, r, p, q, w, h, ss, v)) : Yes(Nat.is_le(_, wets(c <> rest, t <> r, p, q, w, h, ss, v)))
      A.add_le_add(Nat.add(PF.bit(x && e), PF.bit(z && e)), PF.bit((x || z) && e), Nat.add(wets1(rest, t, p, q, w, h, ss, v), wets(rest, r, p, q, w, h, ss, v)), wets(rest, t <> r, p, q, w, h, ss, v),
        bit_two(x, z, e, m => n => S.apart_corner(c, t, r, p, q, a, m, n)), wets_add(rest, t, r, p, q, w, h, ss, v, a))

def wets_one(cs: +List<S.Cell>, +t: B.Tile, +p: Nat, +q: Nat, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +c: S.Cell, y: Yes(S.has(cs, c)), +k: Yes(S.corner(t, p, q, c)), +e: Yes(wet(w, h, ss, v, c))) ->
    Yes(Nat.is_le(1n, wets1(cs, t, p, q, w, h, ss, v))):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(y))
    case Con{+b, +r}:
      +x = {S.corner(t, p, q, b) && wet(w, h, ss, v, b) : Bool}
      S.either(S.same(b, c), S.has(r, c), Yes(Nat.is_le(1n, wets1(b <> r, t, p, q, w, h, ss, v))), y,
        z => PF.le_sum(PF.bit(x), wets1(r, t, p, q, w, h, ss, v), 1n, Inl{PF.bit_i(x,
          (%Equal.sym(S.Cell, b, c, S.same_eq(b, c, z)) : Yes(S.corner(t, p, q, _) && wet(w, h, ss, v, _)) Pl.and_i(S.corner(t, p, q, c), wet(w, h, ss, v, c), k, e)))}),
        z => PF.le_sum(PF.bit(x), wets1(r, t, p, q, w, h, ss, v), 1n, Inr{wets_one(r, t, p, q, w, h, ss, v, c, z, k, e)}))

# One smelter that works has its place among them.
def keen_one(+tiles: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +on: +List<Bool>, +xs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Slope.Grown(True{}, Slope.Site{PF.plus(B.shift(tiles), us), ds}, B.tlen(B.shift(tiles)), xs, cr),
    +a: Yes(B.apart(B.shift(tiles))), +o: Yes(Slope.lones(us, B.shift(tiles))), +v: S.Cell, +nv: Yes(S.node_in(tiles, v)), +cs: +List<S.Cell>,
    +k: Nat, +t: B.Tile, +h: Slope.Here(PF.plus(B.shift(tiles), us), k, t), +y: Yes(Slope.keen(Slope.Crew{on, xs, ls}, k, t)), c: Cornered(cs, t, S.base_x(tiles), S.base_y(tiles))) ->
    Yes(Nat.is_le(1n, wets1(cs, t, S.base_x(tiles), S.base_y(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))):
  (+d, e) = c
  (hd, +kd) = e
  +b1 = {B.bool_at(on, k) && PF.sm(t) : Bool}
  +b2 = {Slope.pos(Slope.rk(xs, k)) && Slope.pos(Slope.rk(ls, k)) : Bool}
  wets_one(cs, t, S.base_x(tiles), S.base_y(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, d, hd, kd,
    wet_keen(tiles, us, ds, xs, cr, gr, a, o, v, nv, k, t, h, Pl.and_r(B.bool_at(on, k), PF.sm(t), Pl.and_l(b1, b2, y)),
      Pl.and_l(Slope.pos(Slope.rk(xs, k)), Slope.pos(Slope.rk(ls, k)), Pl.and_r(b1, b2, y)), d, kd))

def keen_sm(+on: +List<Bool>, +xs: +List<Nat>, +ls: +List<Nat>, +k: Nat, +t: B.Tile, y: Yes(Slope.keen(Slope.Crew{on, xs, ls}, k, t))) -> Yes(PF.sm(t)):
  Pl.and_r(B.bool_at(on, k), PF.sm(t), Pl.and_l(B.bool_at(on, k) && PF.sm(t), Slope.pos(Slope.rk(xs, k)) && Slope.pos(Slope.rk(ls, k)), y))

# None of the blocks outside.
def keens_out(+ts: +List<B.Tile>, +us: +List<B.Tile>, +o: Yes(Slope.lones(us, ts)), +on: +List<Bool>, +xs: +List<Nat>, +ls: +List<Nat>, ks: +List<B.Tile>, +k: Nat, +l: Yes(Nat.is_le(B.tlen(ts), k)),
    +s: {PF.from(PF.plus(ts, us), k) == ks : +List<B.Tile>}) -> Yes(Nat.is_le(Slope.sum(~Slope.Crew, ~Slope.keens, Slope.Crew{on, xs, ls}, ks, k), 0n)):
  match ks:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      A.add_le_add(Slope.keens(Slope.Crew{on, xs, ls}, k, t), 0n, Slope.sum(~Slope.Crew, ~Slope.keens, Slope.Crew{on, xs, ls}, r, 1n+k), 0n,
        PF.bit_le(Slope.keen(Slope.Crew{on, xs, ls}, k, t), 0n, y => Empty.absurd(Yes(Nat.is_le(1n, 0n)),
          A.lt_not_le(k, B.tlen(ts), Slope.in_print(Nat.is_lt(k, B.tlen(ts)), ts, us, k, t, PF.here(PF.plus(ts, us), k, t, r, s), o, keen_sm(on, xs, ls, k, t, y), {==}), l))),
        keens_out(ts, us, o, on, xs, ls, r, 1n+k, A.le_trans(B.tlen(ts), k, 1n+k, l, A.le_succ(k)), PF.next(PF.plus(ts, us), k, t, r, s)))

# js: the blocks of the print from k on.
def keens_wet(+tiles: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +on: +List<Bool>, +xs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Slope.Grown(True{}, Slope.Site{PF.plus(B.shift(tiles), us), ds}, B.tlen(B.shift(tiles)), xs, cr),
    +a: Yes(B.apart(B.shift(tiles))), +o: Yes(Slope.lones(us, B.shift(tiles))), +v: S.Cell, +nv: Yes(S.node_in(tiles, v)), +cs: +List<S.Cell>,
    js: +List<B.Tile>, +k: Nat, +s: {PF.from(PF.plus(B.shift(tiles), us), k) == PF.plus(js, us) : +List<B.Tile>}, +l: Yes(Nat.is_le(B.tlen(B.shift(tiles)), Nat.add(B.tlen(js), k))),
    +aj: Yes(B.apart(js)), +f: Yes(S.fits(js, cs, S.base_x(tiles), S.base_y(tiles)))) ->
    Yes(Nat.is_le(Slope.sum(~Slope.Crew, ~Slope.keens, Slope.Crew{on, xs, ls}, PF.plus(js, us), k), wets(cs, js, S.base_x(tiles), S.base_y(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))):
  match js:
    case Nil{}:
      A.le_trans(Slope.sum(~Slope.Crew, ~Slope.keens, Slope.Crew{on, xs, ls}, us, k), 0n, wets(cs, Nil{}, S.base_x(tiles), S.base_y(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v),
        keens_out(B.shift(tiles), us, o, on, xs, ls, us, k, l, s), A.zero_le(wets(cs, Nil{}, S.base_x(tiles), S.base_y(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))
    case Con{+t, +r}:
      +p = {S.base_x(tiles) : Nat}
      +q = {S.base_y(tiles) : Nat}
      +w = {S.box_w(tiles) : Nat}
      +h = {S.box_h(tiles) : Nat}
      +ss = {S.drawing(tiles) : +List<S.Cell>}
      +g = {Bool.not(PF.sm(t)) || S.seated(cs, t, p, q) : Bool}
      A.le_trans(Slope.sum(~Slope.Crew, ~Slope.keens, Slope.Crew{on, xs, ls}, t <> PF.plus(r, us), k), Nat.add(wets1(cs, t, p, q, w, h, ss, v), wets(cs, r, p, q, w, h, ss, v)), wets(cs, t <> r, p, q, w, h, ss, v),
        A.add_le_add(Slope.keens(Slope.Crew{on, xs, ls}, k, t), wets1(cs, t, p, q, w, h, ss, v), Slope.sum(~Slope.Crew, ~Slope.keens, Slope.Crew{on, xs, ls}, PF.plus(r, us), 1n+k), wets(cs, r, p, q, w, h, ss, v),
          PF.bit_le(Slope.keen(Slope.Crew{on, xs, ls}, k, t), wets1(cs, t, p, q, w, h, ss, v), +y =>
            keen_one(tiles, us, ds, on, xs, ls, cr, gr, a, o, v, nv, cs, k, t, PF.here(PF.plus(B.shift(tiles), us), k, t, PF.plus(r, us), s), y,
              seat_cell(cs, t, p, q, S.second(PF.sm(t), S.seated(cs, t, p, q), Pl.and_l(g, S.fits(r, cs, p, q), f), keen_sm(on, xs, ls, k, t, y))))),
          keens_wet(tiles, us, ds, on, xs, ls, cr, gr, a, o, v, nv, cs, r, 1n+k, PF.next(PF.plus(B.shift(tiles), us), k, t, PF.plus(r, us), s),
            (%Equal.sym(Nat, Nat.add(B.tlen(r), 1n+k), 1n+Nat.add(B.tlen(r), k), A.add_succ(B.tlen(r), k)) : Yes(Nat.is_le(B.tlen(B.shift(tiles)), _)) l),
            Pl.and_r(B.clear_of(r, t), B.apart(r), aj), Pl.and_r(g, S.fits(r, cs, p, q), f))),
        wets_add(cs, t, r, p, q, w, h, ss, v, Pl.and_l(B.clear_of(r, t), B.apart(r), aj)))

# The same count over the drawing.
def wets_keep(b: Bool, +c: S.Cell, +n: Nat, +acc: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) ->
    {Nat.add(Nat.add(PF.bit(b && wet(w, h, ss, v, c)), n), ready_count(acc, False{}, w, h, ss, v)) == Nat.add(n, ready_count(S.keep(b, c, acc), False{}, w, h, ss, v)) : Nat}:
  match b:
    case True{}:
      +x = {PF.bit(wet(w, h, ss, v, c)) : Nat}
      +y = {ready_count(acc, False{}, w, h, ss, v) : Nat}
      %A.add_assoc(n, x, y) : {Nat.add(Nat.add(x, n), y) == _ : Nat}
      %A.add_comm(n, x) : {Nat.add(_, y) == Nat.add(Nat.add(n, x), y) : Nat}
      {==}
    case False{}:
      {==}

def wets_gather(cs: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) ->
    {Nat.add(wets(cs, us, p, q, w, h, ss, v), ready_count(acc, False{}, w, h, ss, v)) == ready_count(S.gather(cs, us, p, q, acc), False{}, w, h, ss, v) : Nat}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +b = {S.corner_at(us, p, q, c) : Bool}
      Equal.trans(Nat, Nat.add(Nat.add(PF.bit(b && wet(w, h, ss, v, c)), wets(r, us, p, q, w, h, ss, v)), ready_count(acc, False{}, w, h, ss, v)),
        Nat.add(wets(r, us, p, q, w, h, ss, v), ready_count(S.keep(b, c, acc), False{}, w, h, ss, v)), ready_count(S.gather(r, us, p, q, S.keep(b, c, acc)), False{}, w, h, ss, v),
        wets_keep(b, c, wets(r, us, p, q, w, h, ss, v), acc, w, h, ss, v), wets_gather(r, us, p, q, S.keep(b, c, acc), w, h, ss, v))

def node_or(n: Bool, -Z: Type, a: Yes(n) -> Z, b: Yes(Bool.not(n)) -> Z) -> Z:
  match n:
    case True{}:
      a({==})
    case False{}:
      b({==})

def reach_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Yes(B.apart(B.shift(tiles))), +o: Yes(Slope.lones(PF.outer(ins, os, B.shift(tiles)), B.shift(tiles))),
    +cr: Nat, +gr: Slope.Grown(True{}, Slope.site0(tiles, ins, os), B.tlen(B.shift(tiles)), Slope.raws(tiles, ins, os), cr), +v: S.Cell, +nv: Yes(S.node_in(tiles, v))) ->
    Yes(Nat.is_le(Slope.count0(tiles, ins, os, grid), ready_count(S.drawing(tiles), False{}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))):
  +cs = {S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))) : +List<S.Cell>}
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +us = {PF.outer(ins, os, ts) : +List<B.Tile>}
  +p = {S.base_x(tiles) : Nat}
  +q = {S.base_y(tiles) : Nat}
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +ss = {S.drawing(tiles) : +List<S.Cell>}
  %wets_gather(cs, ts, p, q, Nil{}, w, h, ss, v) : Yes(Nat.is_le(Slope.count0(tiles, ins, os, grid), _))
  %Equal.sym(Nat, Nat.add(wets(cs, ts, p, q, w, h, ss, v), 0n), wets(cs, ts, p, q, w, h, ss, v), A.add_zero(wets(cs, ts, p, q, w, h, ss, v))) : Yes(Nat.is_le(Slope.count0(tiles, ins, os, grid), _))
  keens_wet(tiles, us, Slope.docks0(PF.plus(ts, us), Nil{}), Slope.power0(tiles, ins, os, grid), Slope.raws(tiles, ins, os), Slope.outs(tiles, ins, os), cr, gr, a, o, v, nv, cs, ts, 0n, {==},
    (%Equal.sym(Nat, Nat.add(B.tlen(ts), 0n), B.tlen(ts), A.add_zero(B.tlen(ts))) : Yes(Nat.is_le(B.tlen(ts), _)) A.le_refl(B.tlen(ts))),
    a, S.fits_all(tiles, B.bounds(tiles), S.boxed_all(tiles)))

def reach_each(vs: +List<S.Cell>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Yes(B.apart(B.shift(tiles))), +o: Yes(Slope.lones(PF.outer(ins, os, B.shift(tiles)), B.shift(tiles))),
    +cr: Nat, +gr: Slope.Grown(True{}, Slope.site0(tiles, ins, os), B.tlen(B.shift(tiles)), Slope.raws(tiles, ins, os), cr), +k: Nat, +l: Yes(Nat.is_le(k, Slope.count0(tiles, ins, os, grid)))) ->
    Yes(count_each(vs, Need{False{}, k}, tiles)):
  match vs:
    case Nil{}:
      {==}
    case Con{+b, +r}:
      +n = {S.node_in(tiles, b) : Bool}
      +e = {enough(Need{False{}, k}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), b) : Bool}
      Pl.and_i(Bool.not(n) || e, count_each(r, Need{False{}, k}, tiles),
        node_or(n, Yes(Bool.not(n) || e),
          y => PF.or_r(Bool.not(n), e, A.le_trans(k, Slope.count0(tiles, ins, os, grid), ready_count(S.drawing(tiles), False{}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), b), l, reach_at(tiles, ins, os, grid, a, o, cr, gr, b, y))),
          y => PF.or_l(Bool.not(n), e, y)),
        reach_each(r, tiles, ins, os, grid, a, o, cr, gr, k, l))

def reach_grown(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Yes(B.apart(B.shift(tiles))), +o: Yes(Slope.lones(PF.outer(ins, os, B.shift(tiles)), B.shift(tiles))),
    +k: Nat, +l: Yes(Nat.is_le(k, Slope.count0(tiles, ins, os, grid))), f: Slope.Forest(True{}, Slope.site0(tiles, ins, os), B.tlen(B.shift(tiles)), Slope.raws(tiles, ins, os))) ->
    Yes(count_each(S.cells(S.box_w(tiles), S.box_h(tiles)), Need{False{}, k}, tiles)):
  (cr, gr) = f
  reach_each(S.cells(S.box_w(tiles), S.box_h(tiles)), tiles, ins, os, grid, a, o, cr, gr, k, l)

def reach_facts(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Yes(B.apart(B.shift(tiles))),
    +k: Nat, +l: Yes(Nat.is_le(k, Slope.count0(tiles, ins, os, grid))), f: S.Facts(tiles, ins, os)) -> Yes(count_each(S.cells(S.box_w(tiles), S.box_h(tiles)), Need{False{}, k}, tiles)):
  (+sm, f1) = f
  (so, f2) = f1
  (ok, f3) = f2
  (ov, f4) = f3
  reach_grown(tiles, ins, os, grid, a, Slope.outer_lone(ins, os, tiles, Slope.inlets_seen(ins, tiles, a, ok), Slope.outlets_seen(os, tiles, a, ov)), k, l,
    Slope.forest(True{}, Slope.site0(tiles, ins, os), B.tlen(B.shift(tiles))))

# In a legal design at least as many smelters touch a free cell as work: nothing else is assumed.
def reach(+d: B.Design, +q: Rate.Request, +k: Nat, +y: Yes(B.legal(d, q)), +l: Yes(Nat.is_le(k, Slope.usable(d)))) -> Yes(touching(Need{False{}, k}, d)):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      +a = {Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), y)) : Yes(B.apart(PF.ground(tiles, ins, os)))}
      reach_facts(tiles, ins, os, grid, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), k,
        A.le_trans(k, Slope.usable(e), Slope.count0(tiles, ins, os, grid), l, Slope.usable_le(w, h, tiles, ins, os, grid)),
        S.facts(w, h, tiles, ins, os, grid, q, Pl.and_r(B.placed(e), B.ports_ok(e, q), y)))

# ---- The scan ----

def good(+need: Need, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  Nat.is_le(2n, S.len(S.rims(S.cells(w, h), w, h, ss, v))) && enough(need, w, h, ss, v)

def none_good(vs: +List<S.Cell>, +need: Need, +w: Nat, +h: Nat, +ss: +List<S.Cell>) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      (S.taken(ss, v) || Bool.not(good(need, w, h, ss, v))) && none_good(r, need, w, h, ss)

# In the box no node leaves two free rim cells and enough such smelters, or the drawing is spare.
def leaf(+need: Need, +w: Nat, +h: Nat, +spare: +List<S.Drawing>, +ss: +List<S.Cell>) -> Bool:
  none_good(S.cells(w, h), need, w, h, ss) || S.listed(spare, ss)

def scan(cs: +List<S.Cell>, +k: Nat, +need: Need, +w: Nat, +h: Nat, +spare: +List<S.Drawing>, +acc: +List<S.Cell>) -> Bool:
  match cs:
    case Nil{}:
      Bool.not(Nat.is_le(k, S.len(acc))) || leaf(need, w, h, spare, acc)
    case Con{+c, +r}:
      Bool.not(Nat.is_le(k, Nat.add(1n+S.len(r), S.len(acc)))) ||
        (scan(r, k, need, w, h, spare, acc) && (S.crosses(acc, c) || scan(r, k, need, w, h, spare, c <> acc)))

def box_clean(b: S.Cell, +areas: +List<Nat>, +k: Nat, +need: Need, +spare: +List<S.Drawing>) -> Bool:
  match b:
    case S.Cell{+w, +h}:
      Bool.not(B.has_nat(areas, Nat.mul(w, h))) || scan(S.cells(A.pred(w), A.pred(h)), k, need, w, h, spare, Nil{})

def boxes(bs: +List<S.Cell>, +areas: +List<Nat>, +k: Nat, +need: Need, +spare: +List<S.Drawing>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{+b, r}:
      box_clean(b, areas, k, need, spare) && boxes(r, areas, k, need, spare)

# In every box of these areas, k smelters, so many of them as it needs, a node and two ports only fit as in the spare drawings.
def Clean(+top: Nat, +k: Nat, +need: Need, +areas: +List<Nat>, +spare: +List<S.Drawing>) -> Data:
  Yes(boxes(S.cells(top, top), areas, k, need, spare))

# ---- The scan covers every legal design ----

def none_at(vs: +List<S.Cell>, +need: Need, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, y: Yes(S.has(vs, v)), +n: Yes(none_good(vs, need, w, h, ss))) ->
    Yes(S.taken(ss, v) || Bool.not(good(need, w, h, ss, v))):
  match vs:
    case Nil{}:
      Empty.absurd(Yes(S.taken(ss, v) || Bool.not(good(need, w, h, ss, v))), A.false_true(y))
    case Con{+b, +r}:
      +g = {S.taken(ss, b) || Bool.not(good(need, w, h, ss, b)) : Bool}
      S.either(S.same(b, v), S.has(r, v), Yes(S.taken(ss, v) || Bool.not(good(need, w, h, ss, v))), y,
        e => (%S.same_eq(b, v, e) : {(S.taken(ss, _) || Bool.not(good(need, w, h, ss, _))) == True{} : Bool} Pl.and_l(g, none_good(r, need, w, h, ss), n)),
        e => none_at(r, need, w, h, ss, v, e, Pl.and_r(g, none_good(r, need, w, h, ss), n)))

def scan_step(b: Bool, +c: S.Cell, +r: +List<S.Cell>, +k: Nat, +need: Need, +w: Nat, +h: Nat, +spare: +List<S.Drawing>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>,
    +e: {S.corner_at(us, p, q, c) == b : Bool}, +y: Yes(scan(r, k, need, w, h, spare, acc) && (S.crosses(acc, c) || scan(r, k, need, w, h, spare, c <> acc))),
    no: Yes(b) -> Yes(S.crosses(acc, c)) -> Empty) -> Yes(scan(r, k, need, w, h, spare, S.keep(b, c, acc))):
  match b:
    case True{}:
      PF.or_no(S.crosses(acc, c), scan(r, k, need, w, h, spare, c <> acc), Pl.not_i(S.crosses(acc, c), no({==})),
        Pl.and_r(scan(r, k, need, w, h, spare, acc), S.crosses(acc, c) || scan(r, k, need, w, h, spare, c <> acc), y))
    case False{}:
      Pl.and_l(scan(r, k, need, w, h, spare, acc), S.crosses(acc, c) || scan(r, k, need, w, h, spare, c <> acc), y)

def scan_sound(cs: +List<S.Cell>, +k: Nat, +need: Need, +w: Nat, +h: Nat, +spare: +List<S.Drawing>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>,
    +a: Yes(B.apart(us)), +e: Yes(S.every(acc, us, p, q)), +y: Yes(scan(cs, k, need, w, h, spare, acc)), +n: Yes(Nat.is_le(k, Nat.add(S.cnt(cs, us, p, q), S.len(acc))))) ->
    Yes(leaf(need, w, h, spare, S.gather(cs, us, p, q, acc))):
  match cs:
    case Nil{}:
      S.second(Nat.is_le(k, S.len(acc)), leaf(need, w, h, spare, acc), y, n)
    case Con{+c, +r}:
      +b = {S.corner_at(us, p, q, c) : Bool}
      +rest = {scan(r, k, need, w, h, spare, acc) && (S.crosses(acc, c) || scan(r, k, need, w, h, spare, c <> acc)) : Bool}
      scan_sound(r, k, need, w, h, spare, us, p, q, S.keep(b, c, acc), a, S.every_keep(b, c, acc, us, p, q, {==}, e),
        scan_step(b, c, r, k, need, w, h, spare, us, p, q, acc, {==},
          S.second(Nat.is_le(k, Nat.add(1n+S.len(r), S.len(acc))), rest, y, A.le_trans(k, Nat.add(S.cnt(c <> r, us, p, q), S.len(acc)), Nat.add(1n+S.len(r), S.len(acc)), n,
            A.add_le_add_r(S.cnt(c <> r, us, p, q), 1n+S.len(r), S.len(acc), S.cnt_le(c <> r, us, p, q)))),
          z => x => S.cell_cross(c, acc, us, p, q, a, e, z, x)),
        (%S.len_keep(b, c, S.cnt(r, us, p, q), acc) : {Nat.is_le(k, _) == True{} : Bool} n))

def boxes_at(bs: +List<S.Cell>, +areas: +List<Nat>, +k: Nat, +need: Need, +spare: +List<S.Drawing>, +w: Nat, +h: Nat, y: Yes(S.has(bs, S.Cell{w, h})),
    +m: Yes(B.has_nat(areas, Nat.mul(w, h))), +n: Yes(boxes(bs, areas, k, need, spare))) -> Yes(scan(S.cells(A.pred(w), A.pred(h)), k, need, w, h, spare, Nil{})):
  match bs:
    case Nil{}:
      Empty.absurd(Yes(scan(S.cells(A.pred(w), A.pred(h)), k, need, w, h, spare, Nil{})), A.false_true(y))
    case Con{+b, +r}:
      S.either(S.same(b, S.Cell{w, h}), S.has(r, S.Cell{w, h}), Yes(scan(S.cells(A.pred(w), A.pred(h)), k, need, w, h, spare, Nil{})), y,
        e => S.second(B.has_nat(areas, Nat.mul(w, h)), scan(S.cells(A.pred(w), A.pred(h)), k, need, w, h, spare, Nil{}),
          (%S.same_eq(b, S.Cell{w, h}, e) : {box_clean(_, areas, k, need, spare) == True{} : Bool} Pl.and_l(box_clean(b, areas, k, need, spare), boxes(r, areas, k, need, spare), n)), m),
        e => boxes_at(r, areas, k, need, spare, w, h, e, m, Pl.and_r(box_clean(b, areas, k, need, spare), boxes(r, areas, k, need, spare), n)))

# A box at least 2 wide of up to 2 top + 1 tiles has no side over top.
def side_small(+top: Nat, +w: Nat, +h: Nat, +y: Yes(Nat.is_le(Nat.mul(w, h), 1n+Nat.mul(top, 2n))), +k: Yes(Nat.is_le(2n, h)), d: Yes(Nat.is_le(w, top)) | Yes(Nat.is_lt(top, w))) -> Yes(Nat.is_le(w, top)):
  match d:
    case Inl{z}:
      z
    case Inr{z}:
      Empty.absurd(Yes(Nat.is_le(w, top)), A.lt_not_le(1n+Nat.mul(top, 2n), 2n+Nat.mul(top, 2n), A.lt_succ(1n+Nat.mul(top, 2n)),
        A.le_trans(2n+Nat.mul(top, 2n), Nat.mul(w, h), 1n+Nat.mul(top, 2n), A.mul_le_mul(1n+top, w, 2n, h, A.succ_le_of_lt(top, w, z), k), y)))

def box_met(+tiles: +List<B.Tile>, +top: Nat, +areas: +List<Nat>, +k: Nat, +need: Need, +spare: +List<S.Drawing>, c: Clean(top, k, need, areas, spare),
    +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +a: Yes(B.apart(B.shift(tiles))), +n: Yes(Nat.is_le(k, PF.smelter_count(tiles))),
    +m: Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 1n+Nat.mul(top, 2n)))) -> Yes(leaf(need, S.box_w(tiles), S.box_h(tiles), spare, S.drawing(tiles))):
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +b = {B.bounds(tiles) : B.Bounds}
  +us = {B.shift(tiles) : +List<B.Tile>}
  +cs = {S.cells(A.pred(w), A.pred(h)) : +List<S.Cell>}
  +w2 = {S.two_side(b, Pl.X{}, wx) : Yes(Nat.is_le(2n, w))}
  +h2 = {S.two_side(b, Pl.Y{}, wy) : Yes(Nat.is_le(2n, h))}
  +ar = {(%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {Nat.is_le(_, 1n+Nat.mul(top, 2n)) == True{} : Bool} z) : Yes(Nat.is_le(Nat.mul(w, h), 1n+Nat.mul(top, 2n)))}
  scan_sound(cs, k, need, w, h, spare, us, S.base_x(tiles), S.base_y(tiles), Nil{}, a, {==},
    boxes_at(S.cells(top, top), areas, k, need, spare, w, h,
      S.in_cells(top, top, w, h, A.lt_le_trans(0n, 2n, w, {==}, w2), side_small(top, w, h, ar, h2, A.le_or_gt(w, top)), A.lt_le_trans(0n, 2n, h, {==}, h2),
        side_small(top, h, w, (%A.mul_comm(w, h) : {Nat.is_le(_, 1n+Nat.mul(top, 2n)) == True{} : Bool} ar), w2, A.le_or_gt(h, top))),
      (%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {B.has_nat(areas, _) == True{} : Bool} m), c),
    (%Equal.sym(Nat, Nat.add(S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), 0n), S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), A.add_zero(S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)))) :
       {Nat.is_le(k, _) == True{} : Bool}
     A.le_trans(k, PF.smelter_count(us), S.cnt(cs, us, S.base_x(tiles), S.base_y(tiles)), (%Equal.sym(Nat, PF.smelter_count(us), PF.smelter_count(tiles), S.count_shift(tiles)) : {Nat.is_le(k, _) == True{} : Bool} n),
       S.cnt_all(us, cs, S.base_x(tiles), S.base_y(tiles), a, S.fits_all(tiles, b, S.boxed_all(tiles))))))

def met(+tiles: +List<B.Tile>, +need: Need, +spare: +List<S.Drawing>, +v: S.Cell, +n: Yes(S.node_in(tiles, v)), +i: Yes(S.has(S.cells(S.box_w(tiles), S.box_h(tiles)), v)),
    +a: Yes(B.apart(B.shift(tiles))), +two: Yes(Nat.is_le(2n, S.len(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))),
    +t: Yes(count_each(S.cells(S.box_w(tiles), S.box_h(tiles)), need, tiles)), y: Yes(leaf(need, S.box_w(tiles), S.box_h(tiles), spare, S.drawing(tiles)))) -> Yes(S.listed(spare, S.drawing(tiles))):
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +ss = {S.drawing(tiles) : +List<S.Cell>}
  +cs = {S.cells(w, h) : +List<S.Cell>}
  PF.or_no(none_good(cs, need, w, h, ss), S.listed(spare, ss), Pl.not_i(none_good(cs, need, w, h, ss), +z =>
    S.either(S.taken(ss, v), Bool.not(good(need, w, h, ss, v)), Empty, none_at(cs, need, w, h, ss, v, i, z), m => S.node_free(tiles, v, a, n, m),
      m => Pl.not_yes(good(need, w, h, ss, v), m, Pl.and_i(Nat.is_le(2n, S.len(S.rims(cs, w, h, ss, v))), enough(need, w, h, ss, v), two, count_at(cs, need, tiles, v, n, i, t))))), y)

def met_ports(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +top: Nat, +areas: +List<Nat>, +k: Nat, +need: Need, +spare: +List<S.Drawing>, c: Clean(top, k, need, areas, spare),
    +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +n: Yes(Nat.is_le(k, PF.smelter_count(tiles))), +m: Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 1n+Nat.mul(top, 2n))),
    +t: Yes(count_each(S.cells(S.box_w(tiles), S.box_h(tiles)), need, tiles)), v: S.NodeCell(tiles),
    +so: Yes(B.some_outlet(os)), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +cc: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +cs: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))) -> Yes(S.listed(spare, S.drawing(tiles))):
  (+u, r) = v
  (+i, j) = r
  +g = {PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a) : Yes(B.apart(B.shift(tiles)))}
  met(tiles, need, spare, u, i, j, g, S.rims_all(tiles, ins, os, u, a, i, wx, wy, so, ok, ov, cc, cs), t, box_met(tiles, top, areas, k, need, spare, c, wx, wy, g, n, m, z))

def met_facts(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +top: Nat, +areas: +List<Nat>, +k: Nat, +need: Need, +spare: +List<S.Drawing>, c: Clean(top, k, need, areas, spare),
    +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +n: Yes(Nat.is_le(k, PF.smelter_count(tiles))), +m: Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 1n+Nat.mul(top, 2n))),
    +t: Yes(count_each(S.cells(S.box_w(tiles), S.box_h(tiles)), need, tiles)), v: S.NodeCell(tiles), f: S.Facts(tiles, ins, os)) -> Yes(S.listed(spare, S.drawing(tiles))):
  (+sm, f1) = f
  (so, f2) = f1
  (ok, f3) = f2
  (ov, f4) = f3
  (cc, cs) = f4
  met_ports(tiles, ins, os, top, areas, k, need, spare, c, a, S.wide_two(tiles, Pl.X{}, sm), S.wide_two(tiles, Pl.Y{}, sm), n, m, z, t, v, so, ok, ov, cc, cs)

# A legal design with k smelters or more, one of these areas and enough such smelters is a spare drawing.
def legal_met(+d: B.Design, +q: Rate.Request, +top: Nat, +areas: +List<Nat>, +k: Nat, +need: Need, +spare: +List<S.Drawing>, c: Clean(top, k, need, areas, spare),
    +y: Yes(B.legal(d, q)), +p: Yes(Nat.is_lt(0n, PF.powered(d))), +n: Yes(Nat.is_le(k, S.smelters_of(d))), +m: Yes(B.has_nat(areas, PF.area(d))),
    +z: Yes(Nat.is_le(PF.area(d), 1n+Nat.mul(top, 2n))), +t: Yes(touching(need, d))) -> Yes(S.listed(spare, S.drawing_of(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      +a = {Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), y)) : Yes(B.apart(PF.ground(tiles, ins, os)))}
      met_facts(tiles, ins, os, top, areas, k, need, spare, c, a, (%PF.smelters_are(tiles) : {Nat.is_le(k, _) == True{} : Bool} n), m, z, t,
        S.node_cell(tiles, S.node_find(tiles, S.node_some(w, h, tiles, ins, os, grid, a, p))), S.facts(w, h, tiles, ins, os, grid, q, Pl.and_r(B.placed(e), B.ports_ok(e, q), y)))

# ---- The least area ----

# Asked only of a design with exactly k smelters.
def fine(+k: Nat, +d: B.Design) -> Bool:
  Bool.not(Nat.is_eq(S.smelters_of(d), k)) || touches(d)

# No legal design of these areas is a spare drawing. top: for boxes of up to 2 top + 1 tiles.
def Shut(-top: Nat, -areas: +List<Nat>, -spare: +List<S.Drawing>) -> Type:
  @c:Rate.Request -> @d:B.Design -> Yes(B.legal(d, c)) -> Yes(Nat.is_lt(0n, PF.powered(d))) -> Yes(B.has_nat(areas, PF.area(d))) -> Yes(Nat.is_le(PF.area(d), 1n+Nat.mul(top, 2n))) ->
    Yes(S.listed(spare, S.drawing_of(d))) -> Empty

# The len areas from 4 k + 3 on.
def span(+k: Nat, +len: Nat) -> +List<Nat>:
  S.upto(len, Nat.add(Nat.mul(4n, k), 3n))

def goal(+k: Nat, +len: Nat) -> Nat:
  Nat.add(Nat.add(Nat.mul(4n, k), 3n), len)

# What the kernel has seen of these areas. Free: no k smelters or more fit with k of them beside a free cell.
def Free(+top: Nat, +k: Nat, +len: Nat) -> Data:
  Clean(top, k, Need{False{}, k}, span(k, len), Nil{})

# Bound: k settled smelters fit in no way but the spare ones, which are shut, and k + 1 or more, k of them beside a free cell, in none.
def Bound(+top: Nat, +k: Nat, +len: Nat, +spare: +List<S.Drawing>) -> Type:
  Clean(top, k, Need{True{}, k}, span(k, len), spare) & (Clean(top, 1n+k, Need{False{}, k}, span(k, len), Nil{}) & Shut(top, span(k, len), spare))

# u smelters work, k or more.
def by_free(+c: Rate.Request, +d: B.Design, +top: Nat, +k: Nat, +len: Nat, see: Free(top, k, len), +o: Yes(Nat.is_le(1n, k)), +z: Yes(Nat.is_le(goal(k, len), 2n+Nat.mul(top, 2n))),
    +u: Yes(Nat.is_le(k, Slope.usable(d))), +y: Yes(B.legal(d, c)), e: Yes(Nat.is_le(goal(k, len), PF.area(d))) | Yes(Nat.is_lt(PF.area(d), goal(k, len)))) -> Yes(Nat.is_le(goal(k, len), PF.area(d))):
  match e:
    case Inl{r}:
      r
    case Inr{+r}:
      +p = {A.le_trans(k, Slope.usable(d), PF.powered(d), u, Slope.usable_powered(d)) : Yes(Nat.is_le(k, PF.powered(d)))}
      Empty.absurd(Yes(Nat.is_le(goal(k, len), PF.area(d))), S.none_left(d,
        legal_met(d, c, top, span(k, len), k, Need{False{}, k}, Nil{}, see, y, A.lt_le_trans(0n, 1n, PF.powered(d), {==}, A.le_trans(1n, k, PF.powered(d), o, p)),
          A.le_trans(k, PF.powered(d), S.smelters_of(d), p, S.powered_some(d)), S.upto_has(len, Nat.add(Nat.mul(4n, k), 3n), PF.area(d), S.at_least(c, d, k, o, p, y), r),
          PF.lt_succ_e(PF.area(d), 1n+Nat.mul(top, 2n), A.lt_le_trans(PF.area(d), goal(k, len), 2n+Nat.mul(top, 2n), r, z)), reach(d, c, k, y, u))))

def bound_go(+c: Rate.Request, +d: B.Design, +top: Nat, +k: Nat, +areas: +List<Nat>, +spare: +List<S.Drawing>, c1: Clean(top, k, Need{True{}, k}, areas, spare), c2: Clean(top, 1n+k, Need{False{}, k}, areas, Nil{}),
    c3: Shut(top, areas, spare), +y: Yes(B.legal(d, c)), +p: Yes(Nat.is_lt(0n, PF.powered(d))), +s: Yes(Nat.is_le(k, S.smelters_of(d))), +u: Yes(Nat.is_le(k, Slope.usable(d))),
    +m: Yes(B.has_nat(areas, PF.area(d))), +z: Yes(Nat.is_le(PF.area(d), 1n+Nat.mul(top, 2n))), +t: Yes(fine(k, d)),
    e: Yes(Nat.is_le(1n+k, S.smelters_of(d))) | Yes(Nat.is_lt(S.smelters_of(d), 1n+k))) -> Empty:
  match e:
    case Inl{g}:
      S.none_left(d, legal_met(d, c, top, areas, 1n+k, Need{False{}, k}, Nil{}, c2, y, p, g, m, z, reach(d, c, k, y, u)))
    case Inr{g}:
      c3(c, d, y, p, m, z,
        legal_met(d, c, top, areas, k, Need{True{}, k}, spare, c1, y, p, s, m, z, touches_count(d, c, k, y, s,
          S.second(Nat.is_eq(S.smelters_of(d), k), touches(d), t, A.is_eq_of_eq(S.smelters_of(d), k, A.le_antisym(S.smelters_of(d), k, PF.lt_succ_e(S.smelters_of(d), k, g), s))))))

def by_bound(+c: Rate.Request, +d: B.Design, +top: Nat, +k: Nat, +len: Nat, +spare: +List<S.Drawing>, +o: Yes(Nat.is_le(1n, k)), +z: Yes(Nat.is_le(goal(k, len), 2n+Nat.mul(top, 2n))),
    +u: Yes(Nat.is_le(k, Slope.usable(d))), +y: Yes(B.legal(d, c)), +t: Yes(fine(k, d)), e: Yes(Nat.is_le(goal(k, len), PF.area(d))) | Yes(Nat.is_lt(PF.area(d), goal(k, len))), see: Bound(top, k, len, spare)) ->
    Yes(Nat.is_le(goal(k, len), PF.area(d))):
  match e:
    case Inl{r}:
      r
    case Inr{+r}:
      (c1, cs) = see
      (c2, c3) = cs
      +p = {A.le_trans(k, Slope.usable(d), PF.powered(d), u, Slope.usable_powered(d)) : Yes(Nat.is_le(k, PF.powered(d)))}
      Empty.absurd(Yes(Nat.is_le(goal(k, len), PF.area(d))),
        bound_go(c, d, top, k, span(k, len), spare, c1, c2, c3, y, A.lt_le_trans(0n, 1n, PF.powered(d), {==}, A.le_trans(1n, k, PF.powered(d), o, p)),
          A.le_trans(k, PF.powered(d), S.smelters_of(d), p, S.powered_some(d)), u,
          S.upto_has(len, Nat.add(Nat.mul(4n, k), 3n), PF.area(d), S.at_least(c, d, k, o, p, y), r),
          PF.lt_succ_e(PF.area(d), 1n+Nat.mul(top, 2n), A.lt_le_trans(PF.area(d), goal(k, len), 2n+Nat.mul(top, 2n), r, z)), t, A.le_or_gt(1n+k, S.smelters_of(d))))

# ---- By what one copy is asked for ----

# As in SmallSize.bend: a copy whose share needs j smelters takes a tiles.
def Room(+j: Nat, +a: Nat) -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> {Fi.share_needs(q, n) == j : Nat} ->
    L.works(q, d, n) -> Yes(Nat.is_le(a, Fi.area(d)))

def eq_le(+a: Nat, +b: Nat, +e: {a == b : Nat}) -> Yes(Nat.is_le(b, a)):
  %e : Yes(Nat.is_le(_, a))
  A.le_refl(a)


# Top.From word for word: a copy asked for u units of 0.15 silicon a second or more takes a tiles.
def From(+u: Nat, +a: Nat) -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> Yes(Nat.is_le(u, Fi.units(M.split(q, Nat.sub(n, 1n))))) ->
    L.works(q, d, n) -> Yes(Nat.is_le(a, Fi.area(d)))

def more_than(+j: Nat, +m: Nat, +y: Yes(Nat.is_le(1n+Nat.mul(j, 10n), Nat.mul(m, 10n))), e: Yes(Nat.is_le(1n+j, m)) | Yes(Nat.is_lt(m, 1n+j))) -> Yes(Nat.is_le(1n+j, m)):
  match e:
    case Inl{g}:
      g
    case Inr{g}:
      Empty.absurd(Yes(Nat.is_le(1n+j, m)), A.lt_not_le(Nat.mul(j, 10n), 1n+Nat.mul(j, 10n), A.lt_succ(Nat.mul(j, 10n)),
        A.le_trans(1n+Nat.mul(j, 10n), Nat.mul(m, 10n), Nat.mul(j, 10n), y, Rate.le_mul_right(10n, m, j, PF.lt_succ_e(m, j, g)))))

# Ten units are a smelter, so more than 10 j units need more than j smelters.
def units_need(r: Rate.Request, +j: Nat, want: Y.Wants(r), u: Yes(Nat.is_le(1n+Nat.mul(j, 10n), Fi.units(r)))) -> Yes(Nat.is_le(1n+j, Fi.needed(r))):
  match r:
    case Rate.Request{Rate.Rate{0n, +p}, +cb, +sb}:
      Empty.absurd(Yes(Nat.is_le(1n+j, Fi.needed(Rate.Request{Rate.Rate{0n, p}, cb, sb}))), A.false_true(want))
    case Rate.Request{Rate.Rate{1n++a, +p}, +cb, +sb}:
      +U = {Fi.units(Fi.ask(a, p, cb, sb)) : Nat}
      +N = {Fi.ceil(U, 9n) : Nat}
      %Equal.sym(Nat, Fi.needed(Fi.ask(a, p, cb, sb)), N, Fi.needed_units(a, p, cb, sb)) : {Nat.is_le(1n+j, _) == True{} : Bool}
      more_than(j, N, A.le_trans(1n+Nat.mul(j, 10n), U, Nat.mul(N, 10n), u, Fi.ceil_enough(U, 9n)), A.le_or_gt(1n+j, N))

def free_go(+q: Rate.Request, +d: B.Design, +n: Nat, +top: Nat, +k: Nat, +len: Nat, see: Free(top, k, len), +o: Yes(Nat.is_le(1n, k)), +z: Yes(Nat.is_le(goal(k, len), 2n+Nat.mul(top, 2n))),
    want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), +u: Yes(Nat.is_le(k, Fi.share_needs(q, n))), b: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) & Y.Enough(q, Nat.mul(n, Slope.usable(d)))) -> Yes(Nat.is_le(goal(k, len), Fi.area(d))):
  (y, h) = b
  %Fi.area_same(d) : Yes(Nat.is_le(goal(k, len), _))
  by_free(M.split(q, Nat.sub(n, 1n)), d, top, k, len, see, o, z, A.le_trans(k, Fi.share_needs(q, n), Slope.usable(d), u, Slope.share_most(q, n, Slope.usable(d), want, pn, h)), y,
    A.le_or_gt(goal(k, len), PF.area(d)))

# A working design whose share needs k smelters or more. Nothing is assumed.
def free_works(+q: Rate.Request, +d: B.Design, +n: Nat, +top: Nat, +k: Nat, +len: Nat, see: Free(top, k, len), +o: Yes(Nat.is_le(1n, k)), +z: Yes(Nat.is_le(goal(k, len), 2n+Nat.mul(top, 2n))),
    want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), +u: Yes(Nat.is_le(k, Fi.share_needs(q, n))), w: L.works(q, d, n)) -> Yes(Nat.is_le(goal(k, len), Fi.area(d))):
  free_go(q, d, n, top, k, len, see, o, z, want, pn, u, Slope.both_go(q, d, n, L.works_works1(q, d, n, w)))

# ---- With the named flow fact ----

# A working design that holds exactly the k smelters its share needs is settled (session shared proves it in Flow.bend).
def Touching(+k: Nat) -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> {Fi.share_needs(q, n) == k : Nat} -> {S.smelters_of(d) == k : Nat} ->
    L.works(q, d, n) -> Yes(touches(d))

def bound_lit(+q: Rate.Request, +d: B.Design, +n: Nat, +top: Nat, +k: Nat, +len: Nat, +spare: +List<S.Drawing>, see: Bound(top, k, len, spare), +o: Yes(Nat.is_le(1n, k)), +z: Yes(Nat.is_le(goal(k, len), 2n+Nat.mul(top, 2n))),
    want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), +u: Yes(Nat.is_le(k, Fi.share_needs(q, n))), +t: Yes(fine(k, d)), b: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) & Y.Enough(q, Nat.mul(n, Slope.usable(d)))) ->
    Yes(Nat.is_le(goal(k, len), Fi.area(d))):
  (y, h) = b
  %Fi.area_same(d) : Yes(Nat.is_le(goal(k, len), _))
  by_bound(M.split(q, Nat.sub(n, 1n)), d, top, k, len, spare, o, z, A.le_trans(k, Fi.share_needs(q, n), Slope.usable(d), u, Slope.share_most(q, n, Slope.usable(d), want, pn, h)), y, t,
    A.le_or_gt(goal(k, len), PF.area(d)), see)

def told(b: Bool, -t: Bool, no: Yes(Bool.not(Bool.not(b) || t))) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), A.false_true(no))

# The share needs no more smelters than have power.
def share_lit(+q: Rate.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), h: Y.Enough(q, Nat.mul(n, Slope.usable(d)))) ->
    Yes(Nat.is_le(Fi.share_needs(q, n), PF.powered(d))):
  A.le_trans(Fi.share_needs(q, n), Slope.usable(d), PF.powered(d), Slope.share_most(q, n, Slope.usable(d), want, pn, h), Slope.usable_powered(d))

# A design of k smelters can't do for a share that needs more.
def too_few(+q: Rate.Request, +d: B.Design, +n: Nat, +k: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), +u: Yes(Nat.is_le(k, Fi.share_needs(q, n))),
    +s: {S.smelters_of(d) == k : Nat}, b: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) & Y.Enough(q, Nat.mul(n, Slope.usable(d)))) -> {Fi.share_needs(q, n) == k : Nat}:
  (y, h) = b
  A.le_antisym(Fi.share_needs(q, n), k,
    (%s : {Nat.is_le(Fi.share_needs(q, n), _) == True{} : Bool}
     A.le_trans(Fi.share_needs(q, n), PF.powered(d), S.smelters_of(d), share_lit(q, d, n, want, pn, h), S.powered_some(d))), u)

def asked_go(+q: Rate.Request, +d: B.Design, +n: Nat, +k: Nat, touch: Touching(k), +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +u: Yes(Nat.is_le(k, Fi.share_needs(q, n))),
    +no: Yes(Bool.not(fine(k, d))), +s: {S.smelters_of(d) == k : Nat}, w: L.works(q, d, n), e: Yes(Nat.is_eq(Fi.share_needs(q, n), k)) | Yes(Bool.not(Nat.is_eq(Fi.share_needs(q, n), k)))) -> Empty:
  match e:
    case Inl{y}:
      Pl.not_yes(fine(k, d), no, PF.or_r(Bool.not(Nat.is_eq(S.smelters_of(d), k)), touches(d), touch(q, d, n, want, pn, A.eq_of_is_eq(Fi.share_needs(q, n), k, y), s, w)))
    case Inr{y}:
      Pl.not_yes(Nat.is_eq(Fi.share_needs(q, n), k), y, A.is_eq_of_eq(Fi.share_needs(q, n), k, too_few(q, d, n, k, want, pn, u, s, Slope.both_go(q, d, n, L.works_works1(q, d, n, w)))))

# touch is only used to refute that the smelters are not settled, as L.works can be used once.
def asked_fine(+q: Rate.Request, +d: B.Design, +n: Nat, +k: Nat, touch: Touching(k), +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +u: Yes(Nat.is_le(k, Fi.share_needs(q, n))),
    +no: Yes(Bool.not(fine(k, d))), w: L.works(q, d, n), e: Yes(Nat.is_eq(Fi.share_needs(q, n), k)) | Yes(Bool.not(Nat.is_eq(Fi.share_needs(q, n), k)))) -> Empty:
  +s = {A.eq_of_is_eq(S.smelters_of(d), k, told(Nat.is_eq(S.smelters_of(d), k), touches(d), no)) : {S.smelters_of(d) == k : Nat}}
  asked_go(q, d, n, k, touch, want, pn, u, no, s, w, e)

def bound_go2(+q: Rate.Request, +d: B.Design, +n: Nat, +top: Nat, +k: Nat, +len: Nat, +spare: +List<S.Drawing>, touch: Touching(k), see: Bound(top, k, len, spare), +o: Yes(Nat.is_le(1n, k)), +z: Yes(Nat.is_le(goal(k, len), 2n+Nat.mul(top, 2n))),
    +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +u: Yes(Nat.is_le(k, Fi.share_needs(q, n))), w: L.works(q, d, n), b: Yes(fine(k, d)) | Yes(Bool.not(fine(k, d)))) -> Yes(Nat.is_le(goal(k, len), Fi.area(d))):
  match b:
    case Inl{t}:
      bound_lit(q, d, n, top, k, len, spare, see, o, z, want, pn, u, t, Slope.both_go(q, d, n, L.works_works1(q, d, n, w)))
    case Inr{no}:
      Empty.absurd(Yes(Nat.is_le(goal(k, len), Fi.area(d))), asked_fine(q, d, n, k, touch, want, pn, u, no, w, Pl.decide(Nat.is_eq(Fi.share_needs(q, n), k))))

# A working design whose share needs k smelters or more, if the flow fact holds.
def bound_works(+q: Rate.Request, +d: B.Design, +n: Nat, +top: Nat, +k: Nat, +len: Nat, +spare: +List<S.Drawing>, touch: Touching(k), see: Bound(top, k, len, spare), +o: Yes(Nat.is_le(1n, k)), +z: Yes(Nat.is_le(goal(k, len), 2n+Nat.mul(top, 2n))),
    +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +u: Yes(Nat.is_le(k, Fi.share_needs(q, n))), w: L.works(q, d, n)) -> Yes(Nat.is_le(goal(k, len), Fi.area(d))):
  bound_go2(q, d, n, top, k, len, spare, touch, see, o, z, want, pn, u, w, Pl.decide(fine(k, d)))

# ---- The kernel goes through the boxes: six and seven ----

def seen_seven() -> Free(19n, 7n, 5n):
  {==}

# A copy whose share needs seven smelters takes 36 tiles. Nothing is assumed.
def room_seven() -> Room(7n, 36n):
  +q => d => +n => want => pn => e => w => free_works(q, d, n, 19n, 7n, 5n, seen_seven(), {==}, {==}, want, pn, eq_le(Fi.share_needs(q, n), 7n, e), w)

def from_seven() -> From(61n, 36n):
  +q => d => +n => +want => pn => u => w =>
    free_works(q, d, n, 19n, 7n, 5n, seen_seven(), {==}, {==}, want, pn, units_need(M.split(q, Nat.sub(n, 1n)), 6n, Slope.split_wants(q, Nat.sub(n, 1n), want), u), w)

# For five and six the same condition gives 26 and 30: at 26 it leaves the 13x2 box, at 30 the 15x2 and the 6x5.
def seen_five() -> Free(19n, 5n, 3n):
  {==}

def room_five_free() -> Room(5n, 26n):
  +q => d => +n => want => pn => e => w => free_works(q, d, n, 19n, 5n, 3n, seen_five(), {==}, {==}, want, pn, eq_le(Fi.share_needs(q, n), 5n, e), w)

def from_five_free() -> From(41n, 26n):
  +q => d => +n => +want => pn => u => w =>
    free_works(q, d, n, 19n, 5n, 3n, seen_five(), {==}, {==}, want, pn, units_need(M.split(q, Nat.sub(n, 1n)), 4n, Slope.split_wants(q, Nat.sub(n, 1n), want), u), w)

def seen_six_free() -> Free(19n, 6n, 3n):
  {==}

def room_six_free() -> Room(6n, 30n):
  +q => d => +n => want => pn => e => w => free_works(q, d, n, 19n, 6n, 3n, seen_six_free(), {==}, {==}, want, pn, eq_le(Fi.share_needs(q, n), 6n, e), w)

def from_six_free() -> From(51n, 30n):
  +q => d => +n => +want => pn => u => w =>
    free_works(q, d, n, 19n, 6n, 3n, seen_six_free(), {==}, {==}, want, pn, units_need(M.split(q, Nat.sub(n, 1n)), 5n, Slope.split_wants(q, Nat.sub(n, 1n), want), u), w)
