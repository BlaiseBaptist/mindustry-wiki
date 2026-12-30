import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Chain.bend as C
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./Timing.bend as T
import ./Yield.bend as Y

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- With exactly as many smelters as are needed, each is a maker ----

# A part with power that crafts is a smelter's.
def lit_smelts(b: B.Block, any: Bool, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat,
    h: Yes(C.lit(Some{C.full_part(any, ts, on, k, B.Tile{b, x, y, rot, set, to, ls})}))) -> Yes(PF.smelts(b)):
  match b any:
    case B.Smelter{} True{}:
      {==}
    case B.Smelter{} False{}:
      {==}
    case B.Node{} True{}:
      h
    case B.Node{} False{}:
      h
    case B.Conveyor{} True{}:
      h
    case B.Conveyor{} False{}:
      h
    case B.Titanium{} True{}:
      h
    case B.Titanium{} False{}:
      h
    case B.Armored{} True{}:
      h
    case B.Armored{} False{}:
      h
    case B.Plastanium{} True{}:
      h
    case B.Plastanium{} False{}:
      h
    case B.Junction{} True{}:
      h
    case B.Junction{} False{}:
      h
    case B.Bridge{} True{}:
      h
    case B.Bridge{} False{}:
      h
    case B.Phase{} True{}:
      h
    case B.Phase{} False{}:
      h
    case B.Sorter{} True{}:
      h
    case B.Sorter{} False{}:
      h
    case B.Inverted{} True{}:
      h
    case B.Inverted{} False{}:
      h
    case B.Router{} True{}:
      h
    case B.Router{} False{}:
      h
    case B.Distributor{} True{}:
      h
    case B.Distributor{} False{}:
      h
    case B.Overflow{} True{}:
      h
    case B.Overflow{} False{}:
      h
    case B.Underflow{} True{}:
      h
    case B.Underflow{} False{}:
      h
    case B.Unloader{} True{}:
      h
    case B.Unloader{} False{}:
      h
    case B.Driver{} True{}:
      h
    case B.Driver{} False{}:
      h
    case B.Void{} True{}:
      h
    case B.Void{} False{}:
      h

def sm_at(ts: +List<B.Tile>, +i: Nat) -> Bool:
  PF.sm_of(List.get(&2, B.Tile, ts, i))

def lit_tile(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +on: +List<Bool>, +i: Nat, +e: {List.get(&2, B.Tile, ts, i) == m : Maybe<&2, B.Tile>},
    h: Yes(C.lit(List.get(&2, B.Part, C.site_parts(ts, on), i)))) -> Yes(PF.sm_of(m)):
  match m:
    case None{}:
      %C.fulls_none(ts, i, B.has_tray(ts), 0n, ts, on, e) : Yes(C.lit(_))
      %C.fulls_are(B.has_tray(ts), ts, on) : Yes(C.lit(List.get(&2, B.Part, _, i)))
      h
    case Some{B.Tile{+b, +x, +y, +rot, +set, +to, +ls}}:
      +t = {B.Tile{b, x, y, rot, set, to, ls} : B.Tile}
      lit_smelts(b, B.has_tray(ts), x, y, rot, set, to, ls, ts, on, i, (%C.part_here(ts, on, i, t, e) : Yes(C.lit(_)) h))

# A maker is a smelter.
def maker_sm(d: B.Design, +i: Nat, +h: Yes(C.maker(d, i))) -> Yes(sm_at(C.places(d), i)):
  match d:
    case B.Design{B.Layout{+w, +hi, +tiles}, +ins, +outs, +grid}:
      +us = B.shift(tiles)
      +ts = {PF.ground(tiles, ins, outs) : +List<B.Tile>}
      +on = B.power(ts, B.grid_nodes(grid, us), B.grid_of(B.leads(ins, us, B.tlen(us))))
      +e = {B.Design{B.Layout{w, hi, tiles}, ins, outs, grid} : B.Design}
      lit_tile(List.get(&2, B.Tile, ts, i), ts, on, i, {==}, M.left(C.lit(List.get(&2, B.Part, C.parts(e), i)), C.has(C.reach(False{}, C.feeds(e), C.places(e), M.Coal{}), C.body(i)) &&
        (C.has(C.reach(False{}, C.feeds(e), C.places(e), M.Sand{}), C.body(i)) && C.has(C.reach(True{}, Nil{}, C.places(e), M.Silicon{}), C.body(i))), h))

# How many of the first n tiles are smelters.
def sms(ts: +List<B.Tile>, n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n++i:
      +us = ts
      Nat.add(M.ones(sm_at(us, i)), sms(us, i))

def ones_le(a: Bool, b: Bool, h: Yes(a) -> Yes(b)) -> T.Le(M.ones(a), M.ones(b)):
  match a b:
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(T.Le(M.ones(True{}), M.ones(False{})), A.false_true(h({==})))

def count_sms(+d: B.Design, n: Nat) -> T.Le(C.count(d, n), sms(C.places(d), n)):
  match n:
    case 0n:
      {==}
    case 1n++i:
      A.add_le_add(M.ones(C.maker(d, i)), M.ones(sm_at(C.places(d), i)), C.count(d, i), sms(C.places(d), i), ones_le(C.maker(d, i), sm_at(C.places(d), i), +h => maker_sm(d, i, h)), count_sms(d, i))

def sms_cons(+t: B.Tile, +r: +List<B.Tile>, n: Nat) -> {sms(t <> r, 1n+n) == Nat.add(M.ones(PF.sm(t)), sms(r, n)) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++i:
      Equal.trans(Nat, sms(t <> r, 2n+i), Nat.add(M.ones(sm_at(r, i)), Nat.add(M.ones(PF.sm(t)), sms(r, i))), Nat.add(M.ones(PF.sm(t)), Nat.add(M.ones(sm_at(r, i)), sms(r, i))),
        Equal.cong(Nat, Nat, z => Nat.add(M.ones(sm_at(r, i)), z), sms(t <> r, 1n+i), Nat.add(M.ones(PF.sm(t)), sms(r, i)), sms_cons(t, r, i)),
        A.add_left_comm(M.ones(sm_at(r, i)), M.ones(PF.sm(t)), sms(r, i)))

def ones_bit(b: Bool) -> {M.ones(b) == PF.bit(b) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def sms_all(us: +List<B.Tile>, +out: +List<B.Tile>) -> {sms(List.append(&2, B.Tile, us, out), List.length(&2, B.Tile, us)) == PF.smelter_count(us) : Nat}:
  match us:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +l = List.append(&2, B.Tile, r, out)
      %Equal.sym(Nat, sms(t <> l, 1n+List.length(&2, B.Tile, r)), Nat.add(M.ones(PF.sm(t)), sms(l, List.length(&2, B.Tile, r))), sms_cons(t, l, List.length(&2, B.Tile, r))) : {_ == PF.smelter_count(t <> r) : Nat}
      %ones_bit(PF.sm(t)) : {Nat.add(M.ones(PF.sm(t)), sms(l, List.length(&2, B.Tile, r))) == Nat.add(_, PF.smelter_count(r)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(M.ones(PF.sm(t)), z), sms(l, List.length(&2, B.Tile, r)), PF.smelter_count(r), sms_all(r, out))

def sms_own(d: B.Design) -> {sms(C.places(d), C.own(d)) == S.smelters_of(d) : Nat}:
  match d:
    case B.Design{B.Layout{+w, +hi, +tiles}, +ins, +outs, +grid}:
      +us = B.shift(tiles)
      +ts = {PF.ground(tiles, ins, outs) : +List<B.Tile>}
      %Equal.sym(Nat, B.smelters(tiles), PF.smelter_count(tiles), PF.smelters_are(tiles)) : {sms(ts, List.length(&2, B.Tile, tiles)) == _ : Nat}
      %S.count_shift(tiles) : {sms(ts, List.length(&2, B.Tile, tiles)) == _ : Nat}
      %C.shift_len(tiles) : {sms(ts, _) == PF.smelter_count(us) : Nat}
      sms_all(us, PF.outer(ins, outs, us))

# From sums to each term.
def tight(a: Bool, b: Bool, +x: Nat, +y: Nat, le: Yes(a) -> Yes(b), +lo: T.Le(x, y), h: T.Le(Nat.add(M.ones(b), y), Nat.add(M.ones(a), x))) -> (Yes(b) -> Yes(a)) & T.Le(y, x):
  match a b:
    case True{} True{}:
      (+z => {==}, h)
    case False{} False{}:
      (+z => z, h)
    case True{} False{}:
      Empty.absurd((Yes(False{}) -> Yes(True{})) & T.Le(y, x), A.false_true(le({==})))
    case False{} True{}:
      Empty.absurd((Yes(True{}) -> Yes(False{})) & T.Le(y, x), A.lt_not_le(y, 1n+y, A.lt_succ(y), A.le_trans(1n+y, x, y, h, lo)))

def up_one(-i: Nat, -n: Nat, h: {i == n : Nat} | Yes(Nat.is_lt(i, n))) -> {1n+i == 1n+n : Nat} | Yes(Nat.is_lt(1n+i, 1n+n)):
  match h:
    case Inl{e}:
      Inl{Equal.cong(Nat, Nat, z => 1n+z, i, n, e)}
    case Inr{l}:
      Inr{l}

def lt_split(+i: Nat, +n: Nat, h: Yes(Nat.is_lt(i, 1n+n))) -> {i == n : Nat} | Yes(Nat.is_lt(i, n)):
  match i n:
    case 0n 0n:
      Inl{{==}}
    case 0n 1n+m:
      Inr{{==}}
    case 1n+j 0n:
      Empty.absurd({1n+j == 0n : Nat} | Yes(False{}), A.not_lt_zero(j, h))
    case 1n++j 1n++m:
      up_one(j, m, lt_split(j, m, h))

def each_step(+d: B.Design, +m: Nat, +i: Nat, t: (Yes(sm_at(C.places(d), m)) -> Yes(C.maker(d, m))) & T.Le(sms(C.places(d), m), C.count(d, m)), +s: Yes(sm_at(C.places(d), i)),
    l: {i == m : Nat} | Yes(Nat.is_lt(i, m)), more: T.Le(sms(C.places(d), m), C.count(d, m)) -> Yes(Nat.is_lt(i, m)) -> Yes(C.maker(d, i))) -> Yes(C.maker(d, i)):
  match t l:
    case (f, g) Inl{+e}:
      %Equal.sym(Nat, i, m, e) : Yes(C.maker(d, _))
      f((%e : Yes(sm_at(C.places(d), _)) s))
    case (f, g) Inr{y}:
      more(g, y)

def each_maker(+d: B.Design, n: Nat, +i: Nat, +h: T.Le(sms(C.places(d), n), C.count(d, n)), +l: Yes(Nat.is_lt(i, n)), +s: Yes(sm_at(C.places(d), i))) -> Yes(C.maker(d, i)):
  match n:
    case 0n:
      Empty.absurd(Yes(C.maker(d, i)), A.not_lt_zero(i, l))
    case 1n++m:
      each_step(d, m, i, tight(C.maker(d, m), sm_at(C.places(d), m), C.count(d, m), sms(C.places(d), m), +z => maker_sm(d, m, z), count_sms(d, m), h), s, lt_split(i, m, l), +x => +y => each_maker(d, m, i, x, y, s))

# As many makers as smelters: each smelter is one.
def all_makers(+d: B.Design, +h: Yes(Nat.is_le(S.smelters_of(d), C.makers(d))), +i: Nat, +l: Yes(Nat.is_lt(i, C.own(d))), +s: Yes(sm_at(C.places(d), i))) -> Yes(C.maker(d, i)):
  each_maker(d, C.own(d), i, (%Equal.sym(Nat, sms(C.places(d), C.own(d)), S.smelters_of(d), sms_own(d)) : T.Le(_, C.count(d, C.own(d))) h), l, s)

# ---- Blocks that touch ----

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

def swap_and(a: Bool, b: Bool, h: Yes(a && b)) -> Yes(b && a):
  S.flip(a, b, h)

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

# The same, asked from q.
def touch_from(p: B.Tile, q: B.Tile, +h: Yes(touched(B.touching(q, p)))) -> Beside(p, q):
  match p q:
    case B.Tile{+pb, +px, +py, +pr, +pi, +pt, +pl} B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}:
      +sp = {B.size(pb) : Nat}
      +sq = {B.size(qb) : Nat}
      +ox = {Nat.is_lt(qx, Nat.add(px, sp)) && Nat.is_lt(px, Nat.add(qx, sq)) : Bool}
      +oy = {Nat.is_lt(qy, Nat.add(py, sp)) && Nat.is_lt(py, Nat.add(qy, sq)) : Bool}
      by_sides(oy && Nat.is_eq(px, Nat.add(qx, sq)), ox && Nat.is_eq(py, Nat.add(qy, sq)), oy && Nat.is_eq(Nat.add(px, sp), qx), ox && Nat.is_eq(Nat.add(py, sp), qy),
        Beside(B.Tile{pb, px, py, pr, pi, pt, pl}, B.Tile{qb, qx, qy, qr, qi, qt, ql}), h,
        +y => beside_high(pb, px, py, pr, pi, pt, pl, qb, qx, qy, qr, qi, qt, ql, turn_eq(px, Nat.add(qx, sq), Pl.and_r(oy, Nat.is_eq(px, Nat.add(qx, sq)), y)), meet(py, sp, qy, sq, PF.size_pos(pb), PF.size_pos(qb), swap_and(Nat.is_lt(qy, Nat.add(py, sp)), Nat.is_lt(py, Nat.add(qy, sq)), Pl.and_l(oy, Nat.is_eq(px, Nat.add(qx, sq)), y)))),
        +y => beside_up(pb, px, py, pr, pi, pt, pl, qb, qx, qy, qr, qi, qt, ql, turn_eq(py, Nat.add(qy, sq), Pl.and_r(ox, Nat.is_eq(py, Nat.add(qy, sq)), y)), meet(px, sp, qx, sq, PF.size_pos(pb), PF.size_pos(qb), swap_and(Nat.is_lt(qx, Nat.add(px, sp)), Nat.is_lt(px, Nat.add(qx, sq)), Pl.and_l(ox, Nat.is_eq(py, Nat.add(qy, sq)), y)))),
        +y => beside_low(pb, px, py, pr, pi, pt, pl, qb, qx, qy, qr, qi, qt, ql, turn_eq(Nat.add(px, sp), qx, Pl.and_r(oy, Nat.is_eq(Nat.add(px, sp), qx), y)), meet(py, sp, qy, sq, PF.size_pos(pb), PF.size_pos(qb), swap_and(Nat.is_lt(qy, Nat.add(py, sp)), Nat.is_lt(py, Nat.add(qy, sq)), Pl.and_l(oy, Nat.is_eq(Nat.add(px, sp), qx), y)))),
        +y => beside_down(pb, px, py, pr, pi, pt, pl, qb, qx, qy, qr, qi, qt, ql, turn_eq(Nat.add(py, sp), qy, Pl.and_r(ox, Nat.is_eq(Nat.add(py, sp), qy), y)), meet(px, sp, qx, sq, PF.size_pos(pb), PF.size_pos(qb), swap_and(Nat.is_lt(qx, Nat.add(px, sp)), Nat.is_lt(px, Nat.add(qx, sq)), Pl.and_l(ox, Nat.is_eq(Nat.add(py, sp), qy), y)))))

# ---- From places on the site to cells of the drawing ----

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

def on_get(ts: +List<B.Tile>, k: Nat, +t: B.Tile, +node: Bool, +x: Nat, +y: Nat, +e: TileAt(ts, k, t), +n: Yes(S.is_k(node, t)), +c: Yes(B.covers(t, x, y))) -> Yes(S.on_k(ts, node, x, y)):
  match ts k:
    case Nil{} k:
      get_nil(k, t, Yes(S.on_k(Nil{}, node, x, y)), e)
    case Con{+q, +r} 0n:
      PF.or_l(S.is_k(node, q) && B.covers(q, x, y), S.on_k(r, node, x, y),
        (%Equal.sym(B.Tile, q, t, tile_same(q, t, e)) : Yes(S.is_k(node, _) && B.covers(_, x, y)) Pl.and_i(S.is_k(node, t), B.covers(t, x, y), n, c)))
    case Con{+q, +r} 1n+j:
      PF.or_r(S.is_k(node, q) && B.covers(q, x, y), S.on_k(r, node, x, y), on_get(r, j, t, node, x, y, e, n, c))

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

# ---- Cells beside a cell or a smelter ----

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

def around_in(+i: Nat, +j: Nat, +a: Nat, +b: Nat, d: (Sides(A.pred(i), 1n+i, a) & {b == j : Nat}) | (Sides(A.pred(j), 1n+j, b) & {a == i : Nat})) -> Yes(S.has(S.around(S.Cell{i, j}), S.Cell{a, b})):
  match d:
    case Inl{(Inl{x}, y)}:
      has_put(S.Cell{A.pred(i), j}, S.Cell{a, b}, (S.Cell{1n+i, j} <> (S.Cell{i, A.pred(j)} <> [S.Cell{i, 1n+j}])), cell_eq(a, b, A.pred(i), j, x, y))
    case Inl{(Inr{x}, y)}:
      has_next(S.Cell{A.pred(i), j}, (S.Cell{1n+i, j} <> (S.Cell{i, A.pred(j)} <> [S.Cell{i, 1n+j}])), S.Cell{a, b}, has_put(S.Cell{1n+i, j}, S.Cell{a, b}, (S.Cell{i, A.pred(j)} <> [S.Cell{i, 1n+j}]), cell_eq(a, b, 1n+i, j, x, y)))
    case Inr{(Inl{y}, x)}:
      has_next(S.Cell{A.pred(i), j}, (S.Cell{1n+i, j} <> (S.Cell{i, A.pred(j)} <> [S.Cell{i, 1n+j}])), S.Cell{a, b}, has_next(S.Cell{1n+i, j}, (S.Cell{i, A.pred(j)} <> [S.Cell{i, 1n+j}]), S.Cell{a, b}, has_put(S.Cell{i, A.pred(j)}, S.Cell{a, b}, [S.Cell{i, 1n+j}], cell_eq(a, b, i, A.pred(j), x, y))))
    case Inr{(Inr{y}, x)}:
      has_next(S.Cell{A.pred(i), j}, (S.Cell{1n+i, j} <> (S.Cell{i, A.pred(j)} <> [S.Cell{i, 1n+j}])), S.Cell{a, b}, has_next(S.Cell{1n+i, j}, (S.Cell{i, A.pred(j)} <> [S.Cell{i, 1n+j}]), S.Cell{a, b}, has_next(S.Cell{i, A.pred(j)}, [S.Cell{i, 1n+j}], S.Cell{a, b}, has_put(S.Cell{i, 1n+j}, S.Cell{a, b}, Nil{}, cell_eq(a, b, i, 1n+j, x, y)))))

def two_of(+a: Nat, +i: Nat, +h: Yes(M.inside(a, i, 2n))) -> {a == i : Nat} | {a == 1n+i : Nat}:
  two_in(a, i, Pl.and_l(Nat.is_le(i, a), Nat.is_lt(a, Nat.add(i, 2n)), h), Pl.and_r(Nat.is_le(i, a), Nat.is_lt(a, Nat.add(i, 2n)), h))

def one_of(+a: Nat, +i: Nat, +h: Yes(M.inside(a, i, 1n))) -> {a == i : Nat}:
  A.le_antisym(a, i, PF.lt_succ_e(a, i, (%PF.add_one(i) : Yes(Nat.is_lt(a, _)) Pl.and_r(Nat.is_le(i, a), Nat.is_lt(a, Nat.add(i, 1n)), h))), Pl.and_l(Nat.is_le(i, a), Nat.is_lt(a, Nat.add(i, 1n)), h))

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

# A place beside a cell.
def in_around(+p: Nat, +q: Nat, +i: Nat, +j: Nat, +a: Nat, +b: Nat, h: Yes(edge(Nat.add(p, i), Nat.add(q, j), 1n, Nat.add(p, a), Nat.add(q, b)))) -> Yes(S.has(S.around(S.Cell{i, j}), S.Cell{a, b})):
  +x = {Nat.add(p, i) : Nat}
  +y = {Nat.add(q, j) : Nat}
  +u = {Nat.add(p, a) : Nat}
  +v = {Nat.add(q, b) : Nat}
  +sx = {Nat.is_eq(1n+u, x) || Nat.is_eq(u, Nat.add(x, 1n)) : Bool}
  +sy = {Nat.is_eq(1n+v, y) || Nat.is_eq(v, Nat.add(y, 1n)) : Bool}
  S.either(sx && M.inside(v, y, 1n), sy && M.inside(u, x, 1n), Yes(S.has(S.around(S.Cell{i, j}), S.Cell{a, b})), h,
    +z => around_in(i, j, a, b, Inl{(side_of(p, a, i, 1n, Pl.and_l(sx, M.inside(v, y, 1n), z)), one_of(b, j, drop_in(q, b, j, 1n, Pl.and_r(sx, M.inside(v, y, 1n), z))))}),
    +z => around_in(i, j, a, b, Inr{(side_of(q, b, j, 1n, Pl.and_l(sy, M.inside(u, x, 1n), z)), one_of(a, i, drop_in(p, a, i, 1n, Pl.and_r(sy, M.inside(u, x, 1n), z))))}))

# ---- Free cells of a ring ----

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

# ---- What each smelter needs in the drawing ----

# Another smelter than s that touches c.
def beside(ts: +List<S.Cell>, +s: S.Cell, +c: S.Cell) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{+t, r}:
      (Bool.not(S.same(t, s)) && S.has(S.ring(t), c)) || beside(r, s, c)

# How many sides of the cell look out of the box.
def outer_sides(+w: Nat, +h: Nat, c: S.Cell) -> Nat:
  match c:
    case S.Cell{+i, +j}:
      Nat.add(Nat.add(PF.bit(Nat.is_le(w, i)), PF.bit(Nat.is_le(i, 1n))), Nat.add(PF.bit(Nat.is_le(h, j)), PF.bit(Nat.is_le(j, 1n))))

# fs: the free cells that the smelter s touches. There is one; a single one touches another
# free cell, or lies in a corner of the box and touches another smelter.
def settled(fs: +List<S.Cell>, +s: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match fs:
    case Nil{}:
      False{}
    case Con{+c, Nil{}}:
      S.some(S.frees(S.around(c), w, h, ss, v)) || (Nat.is_le(2n, outer_sides(w, h, c)) && beside(ss, s, c))
    case Con{c, Con{d, r}}:
      True{}

def all_settled(qs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+s, r}:
      settled(S.frees(S.ring(s), w, h, ss, v), s, w, h, ss, v) && all_settled(r, w, h, ss, v)

# ---- Smelters and their cells ----

def Placed(-us: +List<B.Tile>, -p: Nat, -q: Nat, -c: S.Cell) -> Type:
  &k: Nat -> (&t: B.Tile -> (TileAt(us, k, t) & Yes(S.corner(t, p, q, c))))

def placed_next(-u: B.Tile, -r: +List<B.Tile>, -p: Nat, -q: Nat, -c: S.Cell, h: Placed(r, p, q, c)) -> Placed(u <> r, p, q, c):
  (k, a) = h
  (t, b) = a
  (1n+k, (t, b))

# The tile of a corner.
def corner_tile(us: +List<B.Tile>, +p: Nat, +q: Nat, +c: S.Cell, h: Yes(S.corner_at(us, p, q, c))) -> Placed(us, p, q, c):
  match us:
    case Nil{}:
      Empty.absurd(Placed(Nil{}, p, q, c), A.false_true(h))
    case Con{+t, +r}:
      S.either(S.corner(t, p, q, c), S.corner_at(r, p, q, c), Placed(t <> r, p, q, c), h,
        z => (0n, (t, ({==}, z))), z => placed_next(t, r, p, q, c, corner_tile(r, p, q, c, z)))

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

def fits_at(us: +List<B.Tile>, k: Nat, +cs: +List<S.Cell>, +p: Nat, +q: Nat, +t: B.Tile, +e: TileAt(us, k, t), +s: Yes(PF.sm(t)), +f: Yes(S.fits(us, cs, p, q))) -> Yes(S.seated(cs, t, p, q)):
  match us k:
    case Nil{} k:
      get_nil(k, t, Yes(S.seated(cs, t, p, q)), e)
    case Con{+u, +r} 0n:
      S.second(PF.sm(t), S.seated(cs, t, p, q),
        (%tile_same(u, t, e) : Yes(Bool.not(PF.sm(_)) || S.seated(cs, _, p, q)) Pl.and_l(Bool.not(PF.sm(u)) || S.seated(cs, u, p, q), S.fits(r, cs, p, q), f)), s)
    case Con{+u, +r} 1n+j:
      fits_at(r, j, cs, p, q, t, e, s, Pl.and_r(Bool.not(PF.sm(u)) || S.seated(cs, u, p, q), S.fits(r, cs, p, q), f))

def corner_get(us: +List<B.Tile>, k: Nat, +t: B.Tile, +p: Nat, +q: Nat, +c: S.Cell, +e: TileAt(us, k, t), +h: Yes(S.corner(t, p, q, c))) -> Yes(S.corner_at(us, p, q, c)):
  match us k:
    case Nil{} k:
      get_nil(k, t, Yes(False{}), e)
    case Con{+u, +r} 0n:
      PF.or_l(S.corner(u, p, q, c), S.corner_at(r, p, q, c), (%Equal.sym(B.Tile, u, t, tile_same(u, t, e)) : Yes(S.corner(_, p, q, c)) h))
    case Con{+u, +r} 1n+j:
      PF.or_r(S.corner(u, p, q, c), S.corner_at(r, p, q, c), corner_get(r, j, t, p, q, c, e, h))

def gather_has(cs: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>, +c: S.Cell, +k: Yes(S.corner_at(us, p, q, c)), h: Yes(S.has(cs, c) || S.has(acc, c))) -> Yes(S.has(S.gather(cs, us, p, q, acc), c)):
  match cs:
    case Nil{}:
      h
    case Con{+b, +r}:
      +next = {S.keep(S.corner_at(us, p, q, b), b, acc) : +List<S.Cell>}
      gather_has(r, us, p, q, next, c, k, S.either(S.same(b, c) || S.has(r, c), S.has(acc, c), Yes(S.has(r, c) || S.has(next, c)), h,
        +z => S.either(S.same(b, c), S.has(r, c), Yes(S.has(r, c) || S.has(next, c)), z,
          +e => PF.or_r(S.has(r, c), S.has(next, c), kept(S.corner_at(us, p, q, b), b, acc, c, e, (%Equal.sym(S.Cell, b, c, S.same_eq(b, c, e)) : Yes(S.corner_at(us, p, q, _)) k))),
          z => PF.or_l(S.has(r, c), S.has(next, c), z)),
        z => PF.or_r(S.has(r, c), S.has(next, c), kept_rest(S.corner_at(us, p, q, b), b, acc, c, z))))

def drawn_put(+tiles: +List<B.Tile>, +k: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), k, t), +c: S.Cell, +y: Yes(S.has(S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))), c)), +z: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), c))) ->
    Cornered(S.drawing(tiles), t, S.base_x(tiles), S.base_y(tiles)):
  +cs = {S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))) : +List<S.Cell>}
  +p = {S.base_x(tiles) : Nat}
  +q = {S.base_y(tiles) : Nat}
  (c, (gather_has(cs, B.shift(tiles), p, q, Nil{}, c, corner_get(B.shift(tiles), k, t, p, q, c, e, z), PF.or_l(S.has(cs, c), False{}, y)), z))

def drawn_go(+tiles: +List<B.Tile>, +k: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), k, t), h: Cornered(S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))), t, S.base_x(tiles), S.base_y(tiles))) ->
    Cornered(S.drawing(tiles), t, S.base_x(tiles), S.base_y(tiles)):
  (+c, a) = h
  (+y, z) = a
  drawn_put(tiles, k, t, e, c, y, z)

# A smelter of the print is in its drawing.
def drawn_tile(+tiles: +List<B.Tile>, +k: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), k, t), +s: Yes(PF.sm(t))) -> Cornered(S.drawing(tiles), t, S.base_x(tiles), S.base_y(tiles)):
  +cs = {S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))) : +List<S.Cell>}
  drawn_go(tiles, k, t, e, seat_cell(cs, t, S.base_x(tiles), S.base_y(tiles),
    fits_at(B.shift(tiles), k, cs, S.base_x(tiles), S.base_y(tiles), t, e, s, S.fits_all(tiles, B.bounds(tiles), S.boxed_all(tiles)))))

# ---- One block on a place ----

def covers_get(us: +List<B.Tile>, k: Nat, +t: B.Tile, +x: Nat, +y: Nat, +e: TileAt(us, k, t), +c: Yes(B.covers(t, x, y))) -> Yes(Nat.is_le(1n, PF.cover(us, x, y))):
  match us k:
    case Nil{} k:
      get_nil(k, t, Yes(Nat.is_le(1n, 0n)), e)
    case Con{+u, +r} 0n:
      PF.le_sum(PF.bit(B.covers(u, x, y)), PF.cover(r, x, y), 1n, Inl{PF.bit_i(B.covers(u, x, y), (%Equal.sym(B.Tile, u, t, tile_same(u, t, e)) : Yes(B.covers(_, x, y)) c))})
    case Con{+u, +r} 1n+j:
      PF.le_sum(PF.bit(B.covers(u, x, y)), PF.cover(r, x, y), 1n, Inr{covers_get(r, j, t, x, y, e, c)})

def cover_two(+u: B.Tile, +r: +List<B.Tile>, +x: Nat, +y: Nat, +a: Yes(B.apart(u <> r)), +c: Yes(B.covers(u, x, y)), +m: Yes(Nat.is_le(1n, PF.cover(r, x, y)))) -> Empty:
  PF.two_one(PF.cover(u <> r, x, y), A.add_le_add(1n, PF.bit(B.covers(u, x, y)), 1n, PF.cover(r, x, y), PF.bit_i(B.covers(u, x, y), c), m), PF.cover_one(u <> r, x, y, a))

# Two blocks on one place are the same block.
def one_index(us: +List<B.Tile>, i: Nat, j: Nat, +t: B.Tile, +s: B.Tile, +x: Nat, +y: Nat, +a: Yes(B.apart(us)), +e: TileAt(us, i, t), +f: TileAt(us, j, s), +c: Yes(B.covers(t, x, y)), +d: Yes(B.covers(s, x, y))) -> {i == j : Nat}:
  match us i j:
    case Nil{} i j:
      get_nil(i, t, {i == j : Nat}, e)
    case Con{+u, +r} 0n 0n:
      {==}
    case Con{+u, +r} 0n 1n+m:
      Empty.absurd({0n == 1n+m : Nat}, cover_two(u, r, x, y, a, (%Equal.sym(B.Tile, u, t, tile_same(u, t, e)) : Yes(B.covers(_, x, y)) c), covers_get(r, m, s, x, y, f, d)))
    case Con{+u, +r} 1n+n 0n:
      Empty.absurd({1n+n == 0n : Nat}, cover_two(u, r, x, y, a, (%Equal.sym(B.Tile, u, s, tile_same(u, s, f)) : Yes(B.covers(_, x, y)) d), covers_get(r, n, t, x, y, e, c)))
    case Con{+u, +r} 1n+n 1n+m:
      Equal.cong(Nat, Nat, z => 1n+z, n, m, one_index(r, n, m, t, s, x, y, Pl.and_r(B.clear_of(r, u), B.apart(r), a), e, f, c, d))

# ---- The print's own blocks and those outside ----

def len_add(xs: +List<B.Tile>, +ys: +List<B.Tile>, k: Nat, +h: Yes(Nat.is_lt(k, List.length(&2, B.Tile, xs)))) -> {List.get(&2, B.Tile, List.append(&2, B.Tile, xs, ys), k) == List.get(&2, B.Tile, xs, k) : Maybe<&2, B.Tile>}:
  match xs k:
    case Nil{} k:
      Empty.absurd({List.get(&2, B.Tile, ys, k) == List.get(&2, B.Tile, Nil{}, k) : Maybe<&2, B.Tile>}, A.not_lt_zero(k, h))
    case Con{+x, +r} 0n:
      {==}
    case Con{+x, +r} 1n++j:
      len_add(r, ys, j, h)

# What is not among the first is among the rest.
def len_past(xs: +List<B.Tile>, +ys: +List<B.Tile>, k: Nat, -t: B.Tile, +h: Yes(Bool.not(Nat.is_lt(k, List.length(&2, B.Tile, xs)))), e: TileAt(List.append(&2, B.Tile, xs, ys), k, t)) -> &j: Nat -> TileAt(ys, j, t):
  match xs k:
    case Nil{} k:
      (k, e)
    case Con{+x, +r} 0n:
      Empty.absurd(&j: Nat -> TileAt(ys, j, t), A.false_true(h))
    case Con{+x, +r} 1n++j:
      len_past(r, ys, j, t, h, e)

# Two tiles or more from the box, on the site.
def far(b: B.Bounds, +x: Nat, +y: Nat) -> Bool:
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      (Nat.is_le(5n+r, x) || Nat.is_le(2n+x, 4n+l)) || (Nat.is_le(5n+t, y) || Nat.is_le(2n+y, 4n+o))

def far_link(b: B.Bounds, k: Game.Link) -> Bool:
  match k:
    case Game.Link{x, y}:
      far(b, x, y)

def far_tile(b: B.Bounds, t: B.Tile) -> Bool:
  match t:
    case B.Tile{c, x, y, r, i, o, ls}:
      Bool.not(C.is_span(c)) || far(b, x, y)

def all_far(ts: +List<B.Tile>, +b: B.Bounds) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      far_tile(b, t) && all_far(r, b)

def far_get(ts: +List<B.Tile>, k: Nat, +t: B.Tile, +b: B.Bounds, +e: TileAt(ts, k, t), +h: Yes(all_far(ts, b))) -> Yes(far_tile(b, t)):
  match ts k:
    case Nil{} k:
      get_nil(k, t, Yes(far_tile(b, t)), e)
    case Con{+u, +r} 0n:
      %tile_same(u, t, e) : Yes(far_tile(b, _))
      Pl.and_l(far_tile(b, u), all_far(r, b), h)
    case Con{+u, +r} 1n+j:
      far_get(r, j, t, b, e, Pl.and_r(far_tile(b, u), all_far(r, b), h))

def far_plus(ts: +List<B.Tile>, +us: +List<B.Tile>, +b: B.Bounds, +x: Yes(all_far(ts, b)), +y: Yes(all_far(us, b))) -> Yes(all_far(PF.plus(ts, us), b)):
  match ts:
    case Nil{}:
      y
    case Con{+t, +r}:
      Pl.and_i(far_tile(b, t), all_far(PF.plus(r, us), b), Pl.and_l(far_tile(b, t), all_far(r, b), x), far_plus(r, us, b, Pl.and_r(far_tile(b, t), all_far(r, b), x), y))

# The place two tiles out from a port is that far.
def far_ahead(b: B.Bounds, +x: Nat, +y: Nat, d: Game.Rot, +h: Yes(B.looks_out(b, x, y, d))) -> Yes(far_link(b, B.ahead(4n+x, 4n+y, d, 2n))):
  match b d:
    case B.Bounds{+l, +o, +r, +t} Game.East{}:
      PF.or_l(Nat.is_le(5n+r, 6n+x) || Nat.is_le(8n+x, 4n+l), Nat.is_le(5n+t, 4n+y) || Nat.is_le(6n+y, 4n+o), PF.or_l(Nat.is_le(5n+r, 6n+x), Nat.is_le(8n+x, 4n+l), h))
    case B.Bounds{+l, +o, +r, +t} Game.North{}:
      PF.or_r(Nat.is_le(5n+r, 4n+x) || Nat.is_le(6n+x, 4n+l), Nat.is_le(5n+t, 6n+y) || Nat.is_le(8n+y, 4n+o), PF.or_l(Nat.is_le(5n+t, 6n+y), Nat.is_le(8n+y, 4n+o), h))
    case B.Bounds{+l, +o, +r, +t} Game.West{}:
      PF.or_l(Nat.is_le(5n+r, 2n+x) || Nat.is_le(4n+x, 4n+l), Nat.is_le(5n+t, 4n+y) || Nat.is_le(6n+y, 4n+o), PF.or_r(Nat.is_le(5n+r, 2n+x), Nat.is_le(4n+x, 4n+l), h))
    case B.Bounds{+l, +o, +r, +t} Game.South{}:
      PF.or_r(Nat.is_le(5n+r, 4n+x) || Nat.is_le(6n+x, 4n+l), Nat.is_le(5n+t, 2n+y) || Nat.is_le(4n+y, 4n+o), PF.or_r(Nat.is_le(5n+t, 2n+y), Nat.is_le(4n+y, 4n+o), h))

def plain_entry(e: B.Entry) -> Bool:
  match e:
    case B.Direct{}:
      True{}
    case B.Pushed{b}:
      Bool.not(C.is_span(b))
    case B.Beamed{b}:
      True{}

def belt_plain(a: Bool, +b: B.Block, y: Yes(Bool.not(C.is_span(b)))) -> Yes(plain_entry(B.belt_entry(a, b))):
  match a:
    case True{}:
      {==}
    case False{}:
      y

def bridge_plain(a: Bool, -b: B.Block) -> Yes(plain_entry(B.bridge_entry(a, b))):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def kind_plain(b: B.Block, +a: Bool, +w: Bool, +f: Bool) -> Yes(plain_entry(B.entry_of(b, a, w, f))):
  match b:
    case B.Conveyor{}:
      belt_plain(a, B.Conveyor{}, {==})
    case B.Titanium{}:
      belt_plain(a, B.Titanium{}, {==})
    case B.Armored{}:
      belt_plain(a, B.Armored{}, {==})
    case B.Phase{}:
      bridge_plain(w || f, B.Phase{})
    case B.Bridge{}:
      bridge_plain(w, B.Bridge{})
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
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

def spot_plain(s: Maybe<&2, B.Spot>, d: Game.Rot, q: Rate.Rate) -> Yes(plain_entry(B.entry_kind(s, d, q))):
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, r, i, o, ls}}}:
      kind_plain(b, P.same_rot(r, B.back(d)), B.no_link(o), B.fast(q))

def far_maybe(m: Maybe<&2, B.Tile>, b: B.Bounds) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{t}:
      far_tile(b, t)

def outside_far(+b: B.Block, at: Game.Link, r: Game.Rot, o: Maybe<&2, Game.Link>, +c: B.Bounds, h: Yes(Bool.not(C.is_span(b)) || far_link(c, at))) -> Yes(far_tile(c, B.outside(b, at, r, o))):
  match at:
    case Game.Link{x, y}:
      h

def led_far(e: B.Entry, -s: Maybe<&2, B.Spot>, -k: Nat, +x: Nat, +y: Nat, +d: Game.Rot, -i: M.Item, -q: Rate.Rate, +c: B.Bounds, h: Yes(plain_entry(e)), +l: Yes(B.looks_out(c, x, y, d))) ->
    Yes(far_maybe(PF.led_extra(B.led(e, s, k, 4n+x, 4n+y, d, i, q)), c)):
  match e:
    case B.Direct{}:
      {==}
    case B.Pushed{+b}:
      outside_far(b, B.ahead(4n+x, 4n+y, d, 1n), B.back(d), None{}, c, PF.or_l(Bool.not(C.is_span(b)), far_link(c, B.ahead(4n+x, 4n+y, d, 1n)), h))
    case B.Beamed{+b}:
      outside_far(b, B.ahead(4n+x, 4n+y, d, 2n), B.back(d), Some{Game.Link{4n+x, 4n+y}}, c, PF.or_r(Bool.not(C.is_span(b)), far_link(c, B.ahead(4n+x, 4n+y, d, 2n)), far_ahead(c, x, y, d, l)))

def far_cons(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +c: B.Bounds, a: Yes(far_maybe(m, c)), b: Yes(all_far(ts, c))) -> Yes(all_far(B.cons_tile(m, ts), c)):
  match m:
    case None{}:
      b
    case Some{+t}:
      Pl.and_i(far_tile(c, t), all_far(ts, c), a, b)

def extra_far(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +us: +List<B.Tile>, +k: Nat, +b: B.Bounds, +ok: Yes(B.inlets_ok(ins, tiles, b))) -> Yes(all_far(B.extra_of(B.leads(ins, us, k)), b)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +d, +i, +q}, +r}:
      +l = {PF.lead1(us, k, x, y, d, i, q) : B.Led}
      +g = {B.inlet_at(B.find(tiles, 0n, x, y), b, x, y, d, i, q) : Bool}
      %Equal.sym(+List<B.Tile>, B.extra_of(B.join(l, k, B.leads(r, us, B.next(l, k)))), B.cons_tile(PF.led_extra(l), B.extra_of(B.leads(r, us, B.next(l, k)))),
        PF.join_extra(l, k, B.leads(r, us, B.next(l, k)))) : Yes(all_far(_, b))
      far_cons(PF.led_extra(l), B.extra_of(B.leads(r, us, B.next(l, k))), b,
        led_far(B.entry_kind(B.find(us, 0n, 4n+x, 4n+y), d, q), B.find(us, 0n, 4n+x, 4n+y), k, x, y, d, i, q, b, spot_plain(B.find(us, 0n, 4n+x, 4n+y), d, q),
          S.in_looks(B.find(tiles, 0n, x, y), b, x, y, d, i, q, Pl.and_l(g, B.inlets_ok(r, tiles, b), ok))),
        extra_far(r, tiles, us, B.next(l, k), b, Pl.and_r(g, B.inlets_ok(r, tiles, b), ok)))

def belt_far(at: Game.Link, r: Game.Rot, +c: B.Bounds) -> Yes(far_tile(c, B.outside(B.Conveyor{}, at, r, None{}))):
  match at:
    case Game.Link{x, y}:
      {==}

def void_far(at: Game.Link, r: Game.Rot, +c: B.Bounds) -> Yes(far_tile(c, B.outside(B.Void{}, at, r, None{}))):
  match at:
    case Game.Link{x, y}:
      {==}

def drain_far(b: Bool, +x: Nat, +y: Nat, +d: Game.Rot, r: B.Drains, +c: B.Bounds, a: Yes(all_far(B.drain_extra(r), c))) -> Yes(all_far(B.drain_extra(B.drain(b, x, y, d, r)), c)):
  match b r:
    case True{} B.Drains{es, vs}:
      a
    case False{} B.Drains{+es, vs}:
      Pl.and_i(far_tile(c, B.outside(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{})), all_far(es, c), belt_far(B.ahead(x, y, d, 1n), d, c), a)

def sinks_far(b: Bool, +x: Nat, +y: Nat, +d: Game.Rot, r: B.Drains, +c: B.Bounds, a: Yes(all_far(B.voids_of(r), c))) -> Yes(all_far(B.voids_of(B.drain(b, x, y, d, r)), c)):
  match b r:
    case True{} B.Drains{es, +vs}:
      Pl.and_i(far_tile(c, B.outside(B.Void{}, B.ahead(x, y, d, 1n), d, None{})), all_far(vs, c), void_far(B.ahead(x, y, d, 1n), d, c), a)
    case False{} B.Drains{es, +vs}:
      Pl.and_i(far_tile(c, B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{})), all_far(vs, c), void_far(B.ahead(x, y, d, 2n), d, c), a)

def drains_far(os: +List<P.Outlet>, +ts: +List<B.Tile>, +c: B.Bounds) -> Yes(all_far(B.drain_extra(B.drains(os, ts)), c)):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +d}, +r}:
      drain_far(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), d), 4n+x, 4n+y, d, B.drains(r, ts), c, drains_far(r, ts, c))

def voids_far(os: +List<P.Outlet>, +ts: +List<B.Tile>, +c: B.Bounds) -> Yes(all_far(B.voids_of(B.drains(os, ts)), c)):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +d}, +r}:
      sinks_far(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), d), 4n+x, 4n+y, d, B.drains(r, ts), c, voids_far(r, ts, c))

def backs_far(ls: +List<B.Lead>, +c: B.Bounds) -> Yes(all_far(B.backs(ls), c)):
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{i, e, +at, +d, q}, +r}:
      Pl.and_i(far_tile(c, B.outside(B.Conveyor{}, at, d, None{})), all_far(B.backs(r), c), belt_far(at, d, c), backs_far(r, c))

# Every bridge and phase conveyor outside stands two tiles from the box.
def outer_far(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +b: B.Bounds, +ok: Yes(B.inlets_ok(ins, tiles, b))) -> Yes(all_far(PF.outer(ins, os, B.shift(tiles)), b)):
  +us = {B.shift(tiles) : +List<B.Tile>}
  +bs = {B.backs(B.grouped(B.leads_of(B.leads(ins, us, B.tlen(us))))) : +List<B.Tile>}
  +vs = {B.voids_of(B.drains(os, us)) : +List<B.Tile>}
  +ds = {B.drain_extra(B.drains(os, us)) : +List<B.Tile>}
  far_plus(B.extra_of(B.leads(ins, us, B.tlen(us))), PF.plus(ds, PF.plus(bs, vs)), b, extra_far(ins, tiles, us, B.tlen(us), b, ok),
    far_plus(ds, PF.plus(bs, vs), b, drains_far(os, us, b), far_plus(bs, vs, b, backs_far(B.grouped(B.leads_of(B.leads(ins, us, B.tlen(us)))), b), voids_far(os, us, b))))

# A place under one of the print's own blocks, in the box.
def Homes(-b: B.Bounds, -x: Nat, -y: Nat) -> Type:
  &p: Nat -> (&q: Nat -> ({x == 4n+p : Nat} & ({y == 4n+q : Nat} & Yes(S.in_bounds(b, p, q)))))

def home_kind(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, +p: Nat, +q: Nat, +ex: {x == 4n+p : Nat}, +ey: {y == 4n+q : Nat}, d: Yes(S.on_k(B.shift(tiles), False{}, x, y)) | Yes(S.off_k(B.shift(tiles), False{}, x, y))) -> Yes(S.und(tiles, p, q)):
  match d:
    case Inl{h}:
      S.on_und(tiles, False{}, p, q, PF.to(S.on_k(B.shift(tiles), False{}, 4n+p, 4n+q), S.on_k(tiles, False{}, p, q), S.on_shift(tiles, False{}, p, q),
        (%ex : Yes(S.on_k(B.shift(tiles), False{}, _, 4n+q)) %ey : Yes(S.on_k(B.shift(tiles), False{}, x, _)) h)))
    case Inr{h}:
      S.off_und(tiles, False{}, p, q, low_off(tiles, False{}, x, y, p, q, ex, ey, h))

def on_four(ts: +List<B.Tile>, +node: Bool, +x: Nat, +y: Nat, h: Yes(S.on_k(B.shift(ts), node, x, y))) -> Yes(Nat.is_le(4n, x) && Nat.is_le(4n, y)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(4n, x) && Nat.is_le(4n, y)), A.false_true(h))
    case Con{B.Tile{+b, +tx, +ty, +r, +i, +o, +ls}, +rest}:
      +n = {B.size(b) : Nat}
      +t = {B.Tile{b, 4n+tx, 4n+ty, r, i, B.shift_to(o), B.shift_links(ls)} : B.Tile}
      +cx = {M.inside(x, 4n+tx, n) : Bool}
      +cy = {M.inside(y, 4n+ty, n) : Bool}
      S.either(S.is_k(node, t) && (cx && cy), S.on_k(B.shift(rest), node, x, y), Yes(Nat.is_le(4n, x) && Nat.is_le(4n, y)), h,
        +z => Pl.and_i(Nat.is_le(4n, x), Nat.is_le(4n, y), four_le(tx, x, n, Pl.and_l(cx, cy, Pl.and_r(S.is_k(node, t), cx && cy, z))), four_le(ty, y, n, Pl.and_r(cx, cy, Pl.and_r(S.is_k(node, t), cx && cy, z)))),
        z => on_four(rest, node, x, y, z))

def which(+us: +List<B.Tile>, +k: Nat, +t: B.Tile, +e: TileAt(us, k, t), +x: Nat, +y: Nat, +c: Yes(B.covers(t, x, y)), d: Yes(PF.sm(t)) | Yes(Bool.not(PF.sm(t)))) -> Yes(S.on_k(us, False{}, x, y)) | Yes(S.off_k(us, False{}, x, y)):
  match d:
    case Inl{h}:
      Inl{on_get(us, k, t, False{}, x, y, e, h, c)}
    case Inr{h}:
      Inr{off_get(us, k, t, False{}, x, y, e, h, c)}

def which_four(+tiles: +List<B.Tile>, +x: Nat, +y: Nat, d: Yes(S.on_k(B.shift(tiles), False{}, x, y)) | Yes(S.off_k(B.shift(tiles), False{}, x, y))) -> Yes(Nat.is_le(4n, x) && Nat.is_le(4n, y)):
  match d:
    case Inl{h}:
      on_four(tiles, False{}, x, y, h)
    case Inr{h}:
      off_four(tiles, False{}, x, y, h)

def home_at(+tiles: +List<B.Tile>, +k: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), k, t), +x: Nat, +y: Nat, +c: Yes(B.covers(t, x, y)), +p: Nat, +q: Nat, +ex: {x == 4n+p : Nat}, +ey: {y == 4n+q : Nat}) -> Homes(B.bounds(tiles), x, y):
  (p, (q, (ex, (ey, S.und_in(tiles, B.bounds(tiles), p, q, S.boxed_all(tiles), home_kind(tiles, x, y, p, q, ex, ey, which(B.shift(tiles), k, t, e, x, y, c, Pl.decide(PF.sm(t)))))))))

def home_go(+tiles: +List<B.Tile>, +k: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), k, t), +x: Nat, +y: Nat, +c: Yes(B.covers(t, x, y)), fx: Four(x), fy: Four(y)) -> Homes(B.bounds(tiles), x, y):
  (+p, ex) = fx
  (+q, ey) = fy
  home_at(tiles, k, t, e, x, y, c, p, q, ex, ey)

def home(+tiles: +List<B.Tile>, +k: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), k, t), +x: Nat, +y: Nat, +c: Yes(B.covers(t, x, y))) -> Homes(B.bounds(tiles), x, y):
  +r = {which_four(tiles, x, y, which(B.shift(tiles), k, t, e, x, y, c, Pl.decide(PF.sm(t)))) : Yes(Nat.is_le(4n, x) && Nat.is_le(4n, y))}
  home_go(tiles, k, t, e, x, y, c, four_on(x, Pl.and_l(Nat.is_le(4n, x), Nat.is_le(4n, y), r)), four_on(y, Pl.and_r(Nat.is_le(4n, x), Nat.is_le(4n, y), r)))

# Beside a single tile is at most one off, both ways.
def Near(-u: Nat, -x: Nat) -> Type:
  Yes(Nat.is_le(x, 1n+u)) & Yes(Nat.is_le(u, 1n+x))

def near_low(+u: Nat) -> Near(u, 1n+u):
  (A.le_refl(u), A.le_trans(u, 1n+u, 2n+u, A.le_succ(u), A.le_succ(1n+u)))

def near_high(+x: Nat) -> Near(1n+x, x):
  (A.le_trans(x, 1n+x, 2n+x, A.le_succ(x), A.le_succ(1n+x)), A.le_refl(x))

def near_here(+u: Nat) -> Near(u, u):
  (A.le_succ(u), A.le_succ(u))

def one_off(+u: Nat, +x: Nat, h: Yes(Nat.is_eq(1n+u, x) || Nat.is_eq(u, Nat.add(x, 1n)))) -> Near(u, x):
  S.either(Nat.is_eq(1n+u, x), Nat.is_eq(u, Nat.add(x, 1n)), Near(u, x), h,
    +e => (%PF.same_nat(1n+u, x, e) : Near(u, _) near_low(u)),
    +e => (%Equal.sym(Nat, u, Nat.add(x, 1n), PF.same_nat(u, Nat.add(x, 1n), e)) : Near(_, x)
      %Equal.sym(Nat, Nat.add(x, 1n), 1n+x, PF.add_one(x)) : Near(_, x)
      near_high(x)))

def no_off(+u: Nat, +x: Nat, +h: Yes(M.inside(u, x, 1n))) -> Near(u, x):
  %one_of(u, x, h) : Near(u, _)
  near_here(u)

def both_off(-x: Nat, -y: Nat, -u: Nat, -v: Nat, a: Near(u, x), b: Near(v, y)) ->
    Near(u, x) & Near(v, y):
  (a, b)

def edge_off(+x: Nat, +y: Nat, +u: Nat, +v: Nat, +h: Yes(edge(x, y, 1n, u, v))) -> Near(u, x) & Near(v, y):
  +sx = {Nat.is_eq(1n+u, x) || Nat.is_eq(u, Nat.add(x, 1n)) : Bool}
  +sy = {Nat.is_eq(1n+v, y) || Nat.is_eq(v, Nat.add(y, 1n)) : Bool}
  S.either(sx && M.inside(v, y, 1n), sy && M.inside(u, x, 1n), Near(u, x) & Near(v, y), h,
    +z => both_off(x, y, u, v, one_off(u, x, Pl.and_l(sx, M.inside(v, y, 1n), z)), no_off(v, y, Pl.and_r(sx, M.inside(v, y, 1n), z))),
    +z => both_off(x, y, u, v, no_off(u, x, Pl.and_r(sy, M.inside(u, x, 1n), z)), one_off(v, y, Pl.and_l(sy, M.inside(u, x, 1n), z))))

def far_axis(+x: Nat, +p: Nat, +l: Nat, +r: Nat, +a: Yes(Nat.is_le(x, 5n+p)), +b: Yes(Nat.is_le(4n+p, 1n+x)), +c: Yes(Nat.is_le(l, p)), +d: Yes(Nat.is_lt(p, r)), h: Yes(Nat.is_le(5n+r, x) || Nat.is_le(2n+x, 4n+l))) -> Empty:
  S.either(Nat.is_le(5n+r, x), Nat.is_le(2n+x, 4n+l), Empty, h,
    z => A.lt_not_le(p, r, d, A.le_trans(5n+r, x, 5n+p, z, a)),
    z => A.lt_not_le(x, 1n+x, A.lt_succ(x), A.le_trans(2n+x, 4n+l, 1n+x, z, A.le_trans(4n+l, 4n+p, 1n+x, c, b))))

def far_clash(b: B.Bounds, +x: Nat, +y: Nat, +p: Nat, +q: Nat, +a1: Yes(Nat.is_le(x, 5n+p)), +a2: Yes(Nat.is_le(4n+p, 1n+x)), +b1: Yes(Nat.is_le(y, 5n+q)), +b2: Yes(Nat.is_le(4n+q, 1n+y)), +i: Yes(S.in_bounds(b, p, q)), +h: Yes(far(b, x, y))) -> Empty:
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      +i1 = {Pl.and_l(Nat.is_le(l, p) && Nat.is_lt(p, r), Nat.is_le(o, q) && Nat.is_lt(q, t), i) : Yes(Nat.is_le(l, p) && Nat.is_lt(p, r))}
      +i2 = {Pl.and_r(Nat.is_le(l, p) && Nat.is_lt(p, r), Nat.is_le(o, q) && Nat.is_lt(q, t), i) : Yes(Nat.is_le(o, q) && Nat.is_lt(q, t))}
      S.either(Nat.is_le(5n+r, x) || Nat.is_le(2n+x, 4n+l), Nat.is_le(5n+t, y) || Nat.is_le(2n+y, 4n+o), Empty, h,
        z => far_axis(x, p, l, r, a1, a2, Pl.and_l(Nat.is_le(l, p), Nat.is_lt(p, r), i1), Pl.and_r(Nat.is_le(l, p), Nat.is_lt(p, r), i1), z),
        z => far_axis(y, q, o, t, b1, b2, Pl.and_l(Nat.is_le(o, q), Nat.is_lt(q, t), i2), Pl.and_r(Nat.is_le(o, q), Nat.is_lt(q, t), i2), z))

def off_clash(+b: B.Bounds, +x: Nat, +y: Nat, +u: Nat, +v: Nat, +h: Yes(far(b, x, y)), m: Homes(b, u, v), o: Near(u, x) & Near(v, y)) -> Empty:
  (+p, m1) = m
  (+q, m2) = m1
  (+ex, m3) = m2
  (+ey, i) = m3
  (o1, o2) = o
  (a1, a2) = o1
  (b1, b2) = o2
  far_clash(b, x, y, p, q, (%ex : Yes(Nat.is_le(x, 1n+_)) a1), (%ex : Yes(Nat.is_le(_, 1n+x)) a2), (%ey : Yes(Nat.is_le(y, 1n+_)) b1), (%ey : Yes(Nat.is_le(_, 1n+y)) b2), i, h)

def span_one(b: B.Block, h: Yes(C.is_span(b))) -> {B.size(b) == 1n : Nat}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.size(B.Smelter{}) == 1n : Nat}, A.false_true(h))
    case B.Node{}:
      Empty.absurd({B.size(B.Node{}) == 1n : Nat}, A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd({B.size(B.Conveyor{}) == 1n : Nat}, A.false_true(h))
    case B.Titanium{}:
      Empty.absurd({B.size(B.Titanium{}) == 1n : Nat}, A.false_true(h))
    case B.Armored{}:
      Empty.absurd({B.size(B.Armored{}) == 1n : Nat}, A.false_true(h))
    case B.Plastanium{}:
      Empty.absurd({B.size(B.Plastanium{}) == 1n : Nat}, A.false_true(h))
    case B.Junction{}:
      Empty.absurd({B.size(B.Junction{}) == 1n : Nat}, A.false_true(h))
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      Empty.absurd({B.size(B.Sorter{}) == 1n : Nat}, A.false_true(h))
    case B.Inverted{}:
      Empty.absurd({B.size(B.Inverted{}) == 1n : Nat}, A.false_true(h))
    case B.Router{}:
      Empty.absurd({B.size(B.Router{}) == 1n : Nat}, A.false_true(h))
    case B.Distributor{}:
      Empty.absurd({B.size(B.Distributor{}) == 1n : Nat}, A.false_true(h))
    case B.Overflow{}:
      Empty.absurd({B.size(B.Overflow{}) == 1n : Nat}, A.false_true(h))
    case B.Underflow{}:
      Empty.absurd({B.size(B.Underflow{}) == 1n : Nat}, A.false_true(h))
    case B.Unloader{}:
      Empty.absurd({B.size(B.Unloader{}) == 1n : Nat}, A.false_true(h))
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == 1n : Nat}, A.false_true(h))
    case B.Void{}:
      Empty.absurd({B.size(B.Void{}) == 1n : Nat}, A.false_true(h))

# So none of them touches one of the print's own.
def apart_far(+tiles: +List<B.Tile>, +k: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), k, t), o: B.Tile, +s: Yes(C.is_span(B.block_of(o))), +f: Yes(far_tile(B.bounds(tiles), o)), h: Beside(t, o)) -> Empty:
  match o:
    case B.Tile{+c, +x, +y, +r, +i, +to, +ls}:
      (+u, a) = h
      (+v, b) = a
      (+g, z) = b
      off_clash(B.bounds(tiles), x, y, u, v, S.second(C.is_span(c), far(B.bounds(tiles), x, y), f, s), home(tiles, k, t, e, u, v, g),
        edge_off(x, y, u, v, (%span_one(c, s) : Yes(edge(x, y, _, u, v)) z)))

# ---- What one step says ----

def is_unl(b: B.Block) -> Bool:
  match b:
    case B.Unloader{}:
      True{}
    case o:
      False{}

def tile_uniq(-ts: +List<B.Tile>, -k: Nat, +t: B.Tile, +u: B.Tile, e: TileAt(ts, k, t), f: TileAt(ts, k, u)) -> {t == u : B.Tile}:
  tile_same(t, u, Equal.trans(Maybe<&2, B.Tile>, Some{t}, List.get(&2, B.Tile, ts, k), Some{u}, Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), Some{t}, e), f))

# A smelter gives no coal and no sand, a node nothing.
def sm_gives(t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +in: Game.Rot, +out: Game.Rot, item: M.Item, r: Yes(H.raw(item)), s: Yes(PF.sm(t)), h: Yes(C.gives(t, ts, k, in, out, item))) -> Empty:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          match item:
            case M.Coal{}:
              A.false_true(h)
            case M.Sand{}:
              A.false_true(h)
            case M.Silicon{}:
              A.false_true(r)
        case B.Node{}:
          A.false_true(s)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          A.false_true(s)
        case B.Phase{}:
          A.false_true(s)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

def nd_gives(t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +in: Game.Rot, +out: Game.Rot, +item: M.Item, s: Yes(PF.nd(t)), h: Yes(C.gives(t, ts, k, in, out, item))) -> Empty:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          A.false_true(s)
        case B.Node{}:
          A.false_true(h)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          A.false_true(s)
        case B.Phase{}:
          A.false_true(s)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

# A smelter takes no silicon, a node nothing.
def sm_takes(t: B.Tile, +ts: +List<B.Tile>, +dir: Game.Rot, +belt: Bool, s: Yes(PF.sm(t)), h: Yes(C.takes(t, ts, dir, belt, M.Silicon{}))) -> Empty:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          A.false_true(h)
        case B.Node{}:
          A.false_true(s)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          A.false_true(s)
        case B.Phase{}:
          A.false_true(s)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

def nd_takes(t: B.Tile, +ts: +List<B.Tile>, +dir: Game.Rot, +belt: Bool, +item: M.Item, s: Yes(PF.nd(t)), h: Yes(C.takes(t, ts, dir, belt, item))) -> Empty:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          A.false_true(s)
        case B.Node{}:
          A.false_true(h)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          A.false_true(s)
        case B.Phase{}:
          A.false_true(s)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

# A bridge that gives to its sides links to none, one that takes from its sides links on.
def span_gives(t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +in: Game.Rot, +out: Game.Rot, +item: M.Item, s: Yes(C.is_span(B.block_of(t))), h: Yes(C.gives(t, ts, k, in, out, item))) -> Yes(C.no_way(B.link_way(ts, t))):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Node{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Node{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Conveyor{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Titanium{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Armored{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Armored{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Plastanium{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Junction{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Junction{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Bridge{}:
          Pl.and_l(C.no_way(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls})), B.bit(B.open_sides(ts, k), out), h)
        case B.Phase{}:
          Pl.and_l(C.no_way(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls})), B.bit(B.open_sides(ts, k), out), h)
        case B.Sorter{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Sorter{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Inverted{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Inverted{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Router{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Router{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Distributor{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Overflow{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Overflow{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Underflow{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Underflow{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Unloader{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Driver{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Driver{}, x, y, rot, set, to, ls}))), A.false_true(s))
        case B.Void{}:
          Empty.absurd(Yes(C.no_way(B.link_way(ts, B.Tile{B.Void{}, x, y, rot, set, to, ls}))), A.false_true(s))

def ahead_way(m: Maybe<&2, B.Way>, +dir: Game.Rot, h: Yes(B.not_ahead(m, dir)), n: Yes(C.no_way(m))) -> Empty:
  match m:
    case None{}:
      A.false_true(h)
    case Some{w}:
      A.false_true(n)

def span_takes(t: B.Tile, +ts: +List<B.Tile>, +dir: Game.Rot, +belt: Bool, +item: M.Item, s: Yes(C.is_span(B.block_of(t))), h: Yes(C.takes(t, ts, dir, belt, item)), n: Yes(C.no_way(B.link_way(ts, t)))) -> Empty:
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      match b:
        case B.Smelter{}:
          A.false_true(s)
        case B.Node{}:
          A.false_true(s)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          ahead_way(B.link_way(ts, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}), dir, h, n)
        case B.Phase{}:
          ahead_way(B.link_way(ts, B.Tile{B.Phase{}, x, y, rot, set, to, ls}), dir, h, n)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

# What draws: an unloader that lets the item, out of a smelter or a plastanium conveyor.
def Draws(-from: B.Block, -t: B.Tile, -item: M.Item) -> Type:
  Yes(is_unl(B.block_of(t))) & (Yes(H.lets(B.set_of(t), item)) & Yes(PF.smelts(from) || B.stack_block(from)))

def draws_from(from: B.Block, -x: Nat, -y: Nat, -rot: Game.Rot, -set: Maybe<&2, M.Item>, -to: Maybe<&2, Game.Link>, -ls: +List<Game.Link>, -item: M.Item, h: Yes(C.drawn_by(B.Unloader{}, from, set, item))) ->
    Draws(from, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item):
  match from:
    case B.Smelter{}:
      ({==}, (h, {==}))
    case B.Node{}:
      Empty.absurd(Draws(B.Node{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd(Draws(B.Conveyor{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Titanium{}:
      Empty.absurd(Draws(B.Titanium{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Armored{}:
      Empty.absurd(Draws(B.Armored{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Plastanium{}:
      ({==}, (h, {==}))
    case B.Junction{}:
      Empty.absurd(Draws(B.Junction{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Bridge{}:
      Empty.absurd(Draws(B.Bridge{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Phase{}:
      Empty.absurd(Draws(B.Phase{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Sorter{}:
      Empty.absurd(Draws(B.Sorter{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Inverted{}:
      Empty.absurd(Draws(B.Inverted{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Router{}:
      Empty.absurd(Draws(B.Router{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Distributor{}:
      Empty.absurd(Draws(B.Distributor{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Overflow{}:
      Empty.absurd(Draws(B.Overflow{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Underflow{}:
      Empty.absurd(Draws(B.Underflow{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Unloader{}:
      Empty.absurd(Draws(B.Unloader{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Driver{}:
      Empty.absurd(Draws(B.Driver{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))
    case B.Void{}:
      Empty.absurd(Draws(B.Void{}, B.Tile{B.Unloader{}, x, y, rot, set, to, ls}, item), A.false_true(h))

def draws_how(+from: B.Block, t: B.Tile, -item: M.Item, h: Yes(C.draws(from, t, item))) -> Draws(from, t, item):
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Draws(from, B.Tile{B.Smelter{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Draws(from, B.Tile{B.Node{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Draws(from, B.Tile{B.Conveyor{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Draws(from, B.Tile{B.Titanium{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Draws(from, B.Tile{B.Armored{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Draws(from, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Draws(from, B.Tile{B.Junction{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Draws(from, B.Tile{B.Bridge{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Draws(from, B.Tile{B.Phase{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Draws(from, B.Tile{B.Sorter{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Draws(from, B.Tile{B.Inverted{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Draws(from, B.Tile{B.Router{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Draws(from, B.Tile{B.Distributor{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Draws(from, B.Tile{B.Overflow{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Draws(from, B.Tile{B.Underflow{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Unloader{}:
          draws_from(from, x, y, rot, set, to, ls, item, h)
        case B.Driver{}:
          Empty.absurd(Draws(from, B.Tile{B.Driver{}, x, y, rot, set, to, ls}, item), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Draws(from, B.Tile{B.Void{}, x, y, rot, set, to, ls}, item), A.false_true(h))

def sm_unl(t: B.Tile, s: Yes(PF.sm(t)), h: Yes(is_unl(B.block_of(t)))) -> Empty:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          A.false_true(h)
        case B.Node{}:
          A.false_true(s)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          A.false_true(s)
        case B.Phase{}:
          A.false_true(s)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

def nd_unl(t: B.Tile, s: Yes(PF.nd(t)), h: Yes(is_unl(B.block_of(t)))) -> Empty:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          A.false_true(s)
        case B.Node{}:
          A.false_true(h)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          A.false_true(s)
        case B.Phase{}:
          A.false_true(s)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

# Smelters, nodes, bridges and plastanium conveyors are different blocks.
def sm_stack(t: B.Tile, s: Yes(PF.sm(t)), h: Yes(B.stack_block(B.block_of(t)))) -> Empty:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          A.false_true(h)
        case B.Node{}:
          A.false_true(s)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          A.false_true(s)
        case B.Phase{}:
          A.false_true(s)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

def sm_span(t: B.Tile, s: Yes(PF.sm(t)), h: Yes(C.is_span(B.block_of(t)))) -> Empty:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          A.false_true(h)
        case B.Node{}:
          A.false_true(s)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          A.false_true(s)
        case B.Phase{}:
          A.false_true(s)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

def nd_stack(t: B.Tile, s: Yes(PF.nd(t)), h: Yes(B.stack_block(B.block_of(t)))) -> Empty:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          A.false_true(s)
        case B.Node{}:
          A.false_true(h)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          A.false_true(s)
        case B.Phase{}:
          A.false_true(s)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

def nd_span(t: B.Tile, s: Yes(PF.nd(t)), h: Yes(C.is_span(B.block_of(t)))) -> Empty:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          A.false_true(s)
        case B.Node{}:
          A.false_true(h)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          A.false_true(s)
        case B.Phase{}:
          A.false_true(s)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

def nd_source(t: B.Tile, s: Yes(PF.nd(t)), h: Yes(PF.smelts(B.block_of(t)) || B.stack_block(B.block_of(t)))) -> Empty:
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          A.false_true(s)
        case B.Node{}:
          A.false_true(h)
        case B.Conveyor{}:
          A.false_true(s)
        case B.Titanium{}:
          A.false_true(s)
        case B.Armored{}:
          A.false_true(s)
        case B.Plastanium{}:
          A.false_true(s)
        case B.Junction{}:
          A.false_true(s)
        case B.Bridge{}:
          A.false_true(s)
        case B.Phase{}:
          A.false_true(s)
        case B.Sorter{}:
          A.false_true(s)
        case B.Inverted{}:
          A.false_true(s)
        case B.Router{}:
          A.false_true(s)
        case B.Distributor{}:
          A.false_true(s)
        case B.Overflow{}:
          A.false_true(s)
        case B.Underflow{}:
          A.false_true(s)
        case B.Unloader{}:
          A.false_true(s)
        case B.Driver{}:
          A.false_true(s)
        case B.Void{}:
          A.false_true(s)

def sm_kind(t: B.Tile, h: Yes(PF.smelts(B.block_of(t)))) -> Yes(PF.sm(t)):
  match t:
    case B.Tile{b, x, y, rot, set, to, ls}:
      h

# A link starts at a bridge.
def span_first(a: B.Block, b: B.Block, h: Yes(B.same_span(a, b))) -> Yes(C.is_span(a)):
  match a:
    case B.Smelter{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Node{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Conveyor{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Titanium{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Armored{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Plastanium{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Junction{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Inverted{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Router{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Distributor{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Overflow{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Underflow{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Unloader{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Driver{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
    case B.Void{}:
      match b:
        case B.Smelter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Node{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Conveyor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Titanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Armored{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Plastanium{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Junction{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Bridge{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Phase{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Sorter{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Inverted{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Router{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Distributor{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Overflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Underflow{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Unloader{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Driver{}:
          Empty.absurd(Yes(False{}), A.false_true(h))
        case B.Void{}:
          Empty.absurd(Yes(False{}), A.false_true(h))

def hit_span(s: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +j: Nat, +d: Game.Rot, +e: {B.link_hit(s, b, x, y, tx, ty) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Yes(C.is_span(b)):
  match s:
    case None{}:
      Empty.absurd(Yes(C.is_span(b)), C.no_way_some(B.Way{j, d}, e))
    case Some{B.Spot{+k, B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}}}:
      +more = {Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qt, x, y)))))) : Bool}
      span_first(b, qb, Pl.and_l(B.same_span(b, qb), more, C.way_yes(B.same_span(b, qb) && more, B.Way{k, B.link_dir(x, y, tx, ty)}, j, d, e)))

def way_span(+ts: +List<B.Tile>, t: B.Tile, +j: Nat, +d: Game.Rot, +e: {B.link_way(ts, t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Yes(C.is_span(B.block_of(t))):
  match t:
    case B.Tile{+b, x, y, rot, item, None{}, links}:
      Empty.absurd(Yes(C.is_span(b)), C.no_way_some(B.Way{j, d}, e))
    case B.Tile{+b, +x, +y, rot, item, Some{Game.Link{+tx, +ty}}, links}:
      hit_span(B.find(ts, 0n, tx, ty), b, x, y, tx, ty, j, d, e)

# How an item gets from the block p to the block q.
def Side(-p: B.Tile, -q: B.Tile, -ts: +List<B.Tile>, -item: M.Item, -i: Nat) -> Type:
  Yes(touched(B.touching(p, q))) & ((&in: Game.Rot -> (&out: Game.Rot -> (Yes(C.gives(p, ts, i, in, out, item)) & Yes(C.takes(q, ts, out, B.is_belt(B.block_of(p)), item))))) | Yes(C.draws(B.block_of(p), q, item)))

def How(-p: B.Tile, -q: B.Tile, -ts: +List<B.Tile>, -item: M.Item, -i: Nat) -> Type:
  Side(p, q, ts, item, i) | ((Yes(C.is_span(B.block_of(p))) & Yes(C.is_span(B.block_of(q)))) | (Yes(B.stack_block(B.block_of(p))) & Yes(touched(B.touching(p, q)))))

def side_parts(+i: Nat, +in: Game.Rot, +out: Game.Rot, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item,
    h: Yes((C.gives(p, ts, i, in, out, item) && C.takes(q, ts, out, B.is_belt(B.block_of(p)), item)) || C.draws(B.block_of(p), q, item))) ->
    (&in: Game.Rot -> (&out: Game.Rot -> (Yes(C.gives(p, ts, i, in, out, item)) & Yes(C.takes(q, ts, out, B.is_belt(B.block_of(p)), item))))) | Yes(C.draws(B.block_of(p), q, item)):
  +g = {C.gives(p, ts, i, in, out, item) : Bool}
  +t = {C.takes(q, ts, out, B.is_belt(B.block_of(p)), item) : Bool}
  S.either(g && t, C.draws(B.block_of(p), q, item),
    (&in: Game.Rot -> (&out: Game.Rot -> (Yes(C.gives(p, ts, i, in, out, item)) & Yes(C.takes(q, ts, out, B.is_belt(B.block_of(p)), item))))) | Yes(C.draws(B.block_of(p), q, item)), h,
    +z => Inl{(in, (out, (Pl.and_l(g, t, z), Pl.and_r(g, t, z))))}, z => Inr{z})

def side_how(m: Maybe<&2, Game.Rot>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, a: C.Stop, +j: Nat, +b: C.Stop, +e: {B.touching(p, q) == m : Maybe<&2, Game.Rot>}, h: Yes(C.by_side(m, p, q, ts, item, a, j, b))) ->
    Side(p, q, ts, item, C.at_of(a)):
  match m a:
    case None{} C.Stop{+i, +in, +n}:
      Empty.absurd(Side(p, q, ts, item, i), A.false_true(h))
    case Some{+out} C.Stop{+i, +in, +n}:
      ((%Equal.sym(Maybe<&2, Game.Rot>, B.touching(p, q), Some{out}, e) : Yes(touched(_)) {==}),
        side_parts(i, in, out, p, q, ts, item, Pl.and_r(C.same_stop(C.arrive(B.block_of(q), j, out, n), b) && C.shallow(b),
          (C.gives(p, ts, i, in, out, item) && C.takes(q, ts, out, B.is_belt(B.block_of(p)), item)) || C.draws(B.block_of(p), q, item), h)))

def link_how(m: Maybe<&2, B.Way>, +p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, b: C.Stop, +e: {B.link_way(ts, p) == m : Maybe<&2, B.Way>}, +eq: TileAt(ts, C.at_of(b), q), h: Yes(C.by_link(m, b))) ->
    Yes(C.is_span(B.block_of(p))) & Yes(C.is_span(B.block_of(q))):
  match m b:
    case None{} C.Stop{+j, +dir, +n}:
      Empty.absurd(Yes(C.is_span(B.block_of(p))) & Yes(C.is_span(B.block_of(q))), A.false_true(h))
    case Some{B.Way{+k, +d}} C.Stop{+j, +dir, +n}:
      (way_span(ts, p, k, d, e),
        (%eq : Yes(C.span_at(_))
         %PF.same_nat(k, j, Pl.and_l(Nat.is_eq(k, j), P.same_rot(Game.East{}, dir) && Nat.is_eq(0n, n), h)) : Yes(C.span_at(List.get(&2, B.Tile, ts, _)))
          C.link_target(ts, p, k, d, e)))

def on_touched(m: Maybe<&2, Game.Rot>, -d: Game.Rot, h: Yes(H.on_side(m, d))) -> Yes(touched(m)):
  match m:
    case None{}:
      h
    case Some{e}:
      {==}

def front_touch(m: Maybe<&2, Nat>, +j: Nat, +d: Game.Rot, +ts: +List<B.Tile>, +p: B.Tile, +q: B.Tile, +eq: TileAt(ts, j, q), +h: Yes(B.is_place(m, j)), +s: Yes(H.side_ok(m, d, ts, p))) -> Yes(touched(B.touching(p, q))):
  match m:
    case None{}:
      Empty.absurd(Yes(touched(B.touching(p, q))), A.false_true(h))
    case Some{+k}:
      on_touched(B.touching(p, q), d, (%eq : Yes(H.touches(_, p, d)) %PF.same_nat(k, j, h) : Yes(H.touches(List.get(&2, B.Tile, ts, _), p, d)) s))

def stack_how(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +j: Nat, +b: C.Stop, +eq: TileAt(ts, j, q), +h: Yes(C.by_stack(p, ts, j, b))) -> Yes(B.stack_block(B.block_of(p))) & Yes(touched(B.touching(p, q))):
  +l = {Pl.and_l(B.stack_block(B.block_of(p)) && B.is_place(C.ahead_of(ts, p), j), C.same_stop(C.Stop{j, Game.East{}, 0n}, b), h) : Yes(B.stack_block(B.block_of(p)) && B.is_place(C.ahead_of(ts, p), j))}
  (Pl.and_l(B.stack_block(B.block_of(p)), B.is_place(C.ahead_of(ts, p), j), l),
    front_touch(C.ahead_of(ts, p), j, B.rot_of(p), ts, p, q, eq, Pl.and_r(B.stack_block(B.block_of(p)), B.is_place(C.ahead_of(ts, p), j), l),
      H.four_ok(B.near(ts, 0n, p), B.rot_of(p), ts, p, H.near_touches(ts, p))))

def hop_how(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop, +eq: TileAt(ts, C.at_of(b), q), +h: Yes(C.hop(Some{p}, Some{q}, ts, item, a, C.at_of(b), b))) -> How(p, q, ts, item, C.at_of(a)):
  +l = {C.by_link(B.link_way(ts, p), b) : Bool}
  +s = {C.by_stack(p, ts, C.at_of(b), b) : Bool}
  +f = {C.by_side(B.touching(p, q), p, q, ts, item, a, C.at_of(b), b) : Bool}
  S.either(f, l || s, How(p, q, ts, item, C.at_of(a)), h,
    z => Inl{side_how(B.touching(p, q), p, q, ts, item, a, C.at_of(b), b, {==}, z)},
    +z => Inr{S.either(l, s, (Yes(C.is_span(B.block_of(p))) & Yes(C.is_span(B.block_of(q)))) | (Yes(B.stack_block(B.block_of(p))) & Yes(touched(B.touching(p, q)))), z,
      y => Inl{link_how(B.link_way(ts, p), p, q, ts, b, {==}, eq, y)}, y => Inr{stack_how(p, q, ts, C.at_of(b), b, eq, y)})})

def Moves(-ts: +List<B.Tile>, -item: M.Item, -a: C.Stop, -b: C.Stop) -> Type:
  &p: B.Tile -> (&q: B.Tile -> (TileAt(ts, C.at_of(a), p) & (TileAt(ts, C.at_of(b), q) & How(p, q, ts, item, C.at_of(a)))))

def moves_go(m: Maybe<&2, B.Tile>, o: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop, +e: {List.get(&2, B.Tile, ts, C.at_of(a)) == m : Maybe<&2, B.Tile>},
    +f: {List.get(&2, B.Tile, ts, C.at_of(b)) == o : Maybe<&2, B.Tile>}, +h: Yes(C.hop(m, o, ts, item, a, C.at_of(b), b))) -> Moves(ts, item, a, b):
  match m o:
    case None{} None{}:
      Empty.absurd(Moves(ts, item, a, b), A.false_true(h))
    case None{} Some{q}:
      Empty.absurd(Moves(ts, item, a, b), A.false_true(h))
    case Some{p} None{}:
      Empty.absurd(Moves(ts, item, a, b), A.false_true(h))
    case Some{+p} Some{+q}:
      (p, (q, (e, (f, hop_how(p, q, ts, item, a, b, f, h)))))

def moves(+ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop, +h: Yes(C.step(ts, item, a, b))) -> Moves(ts, item, a, b):
  +c = {C.carries(ts, item, a) && C.carries(ts, item, b) : Bool}
  moves_go(List.get(&2, B.Tile, ts, C.at_of(a)), List.get(&2, B.Tile, ts, C.at_of(b)), ts, item, a, b, {==}, {==},
    Pl.and_r(c, C.hop(List.get(&2, B.Tile, ts, C.at_of(a)), List.get(&2, B.Tile, ts, C.at_of(b)), ts, item, a, C.at_of(b), b), h))

# ---- The two walks ----
# d: the design; ts its places. i: a smelter; k: the only block of the print, or bridge outside,
# that touches it and is no smelter and no node. Around k are only smelters and nodes.

def inside(+j: Nat, +n: Nat, +q: B.Tile) -> Bool:
  Nat.is_lt(j, n) || C.is_span(B.block_of(q))

def meets(+p: B.Tile, +q: B.Tile) -> Bool:
  touched(B.touching(p, q)) || touched(B.touching(q, p))

def plain(+q: B.Tile) -> Bool:
  PF.sm(q) || PF.nd(q)

# Every block of the print, or bridge outside, that touches t is a smelter or a node.
def hush(qs: +List<B.Tile>, +j: Nat, +n: Nat, +t: B.Tile) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+q, r}:
      (Bool.not(inside(j, n, q) && meets(q, t)) || plain(q)) && hush(r, 1n+j, n, t)

# Or it is block k.
def alone(qs: +List<B.Tile>, +j: Nat, +n: Nat, +t: B.Tile, +k: Nat) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+q, r}:
      (Bool.not(inside(j, n, q) && meets(q, t)) || (plain(q) || Nat.is_eq(j, k))) && alone(r, 1n+j, n, t, k)

def hush_get(qs: +List<B.Tile>, m: Nat, +j: Nat, +n: Nat, +t: B.Tile, +q: B.Tile, +e: TileAt(qs, m, q), +h: Yes(hush(qs, j, n, t)), y: Yes(inside(Nat.add(m, j), n, q) && meets(q, t))) -> Yes(plain(q)):
  match qs m:
    case Nil{} m:
      get_nil(m, q, Yes(plain(q)), e)
    case Con{+u, +r} 0n:
      S.second(inside(j, n, q) && meets(q, t), plain(q),
        (%tile_same(u, q, e) : Yes(Bool.not(inside(j, n, _) && meets(_, t)) || plain(_)) Pl.and_l(Bool.not(inside(j, n, u) && meets(u, t)) || plain(u), hush(r, 1n+j, n, t), h)), y)
    case Con{+u, +r} 1n++l:
      hush_get(r, l, 1n+j, n, t, q, e, Pl.and_r(Bool.not(inside(j, n, u) && meets(u, t)) || plain(u), hush(r, 1n+j, n, t), h),
        (%Equal.sym(Nat, Nat.add(l, 1n+j), 1n+Nat.add(l, j), A.add_succ(l, j)) : Yes(inside(_, n, q) && meets(q, t)) y))

def alone_get(qs: +List<B.Tile>, m: Nat, +j: Nat, +n: Nat, +t: B.Tile, +k: Nat, +q: B.Tile, +e: TileAt(qs, m, q), +h: Yes(alone(qs, j, n, t, k)), y: Yes(inside(Nat.add(m, j), n, q) && meets(q, t))) -> Yes(plain(q) || Nat.is_eq(Nat.add(m, j), k)):
  match qs m:
    case Nil{} m:
      get_nil(m, q, Yes(plain(q) || Nat.is_eq(Nat.add(m, j), k)), e)
    case Con{+u, +r} 0n:
      S.second(inside(j, n, q) && meets(q, t), plain(q) || Nat.is_eq(j, k),
        (%tile_same(u, q, e) : Yes(Bool.not(inside(j, n, _) && meets(_, t)) || (plain(_) || Nat.is_eq(j, k))) Pl.and_l(Bool.not(inside(j, n, u) && meets(u, t)) || (plain(u) || Nat.is_eq(j, k)), alone(r, 1n+j, n, t, k), h)), y)
    case Con{+u, +r} 1n++l:
      %A.add_succ(l, j) : Yes(plain(q) || Nat.is_eq(_, k))
      alone_get(r, l, 1n+j, n, t, k, q, e, Pl.and_r(Bool.not(inside(j, n, u) && meets(u, t)) || (plain(u) || Nat.is_eq(j, k)), alone(r, 1n+j, n, t, k), h),
        (%Equal.sym(Nat, Nat.add(l, 1n+j), 1n+Nat.add(l, j), A.add_succ(l, j)) : Yes(inside(_, n, q) && meets(q, t)) y))

def hush_at(+ts: +List<B.Tile>, +m: Nat, +n: Nat, +t: B.Tile, +q: B.Tile, +e: TileAt(ts, m, q), +h: Yes(hush(ts, 0n, n, t)), +a: Yes(inside(m, n, q)), +b: Yes(meets(q, t))) -> Yes(plain(q)):
  hush_get(ts, m, 0n, n, t, q, e, h, (%Equal.sym(Nat, Nat.add(m, 0n), m, A.add_zero(m)) : Yes(inside(_, n, q) && meets(q, t)) Pl.and_i(inside(m, n, q), meets(q, t), a, b)))

def alone_at(+ts: +List<B.Tile>, +m: Nat, +n: Nat, +t: B.Tile, +k: Nat, +q: B.Tile, +e: TileAt(ts, m, q), +h: Yes(alone(ts, 0n, n, t, k)), +a: Yes(inside(m, n, q)), +b: Yes(meets(q, t))) -> Yes(plain(q) || Nat.is_eq(m, k)):
  %A.add_zero(m) : Yes(plain(q) || Nat.is_eq(_, k))
  alone_get(ts, m, 0n, n, t, k, q, e, h, (%Equal.sym(Nat, Nat.add(m, 0n), m, A.add_zero(m)) : Yes(inside(_, n, q) && meets(q, t)) Pl.and_i(inside(m, n, q), meets(q, t), a, b)))

# Neither smelter nor node: then it is k.
def only_k(+q: B.Tile, +m: Nat, +k: Nat, h: Yes(plain(q) || Nat.is_eq(m, k)), s: Yes(PF.sm(q)) -> Empty, o: Yes(PF.nd(q)) -> Empty) -> {m == k : Nat}:
  S.either(PF.sm(q) || PF.nd(q), Nat.is_eq(m, k), {m == k : Nat}, h,
    z => Empty.absurd({m == k : Nat}, S.either(PF.sm(q), PF.nd(q), Empty, z, s, o)), +z => PF.same_nat(m, k, z))

def AtIn(-i: Nat, -k: Nat, -a: C.Stop) -> Type:
  {C.at_of(a) == i : Nat} | {C.at_of(a) == k : Nat}

# A smelter other than i that touches tk.
def Other(-ts: +List<B.Tile>, -n: Nat, -i: Nat, -tk: B.Tile) -> Type:
  &j: Nat -> (&t: B.Tile -> (TileAt(ts, j, t) & (Yes(PF.sm(t)) & (Yes(Bool.not(Nat.is_eq(j, i))) & (Yes(meets(t, tk)) & Yes(inside(j, n, t)))))))

# tk is an unloader that draws the item from such a smelter.
def Taps(-ts: +List<B.Tile>, -n: Nat, -i: Nat, -tk: B.Tile, -item: M.Item) -> Type:
  Yes(is_unl(B.block_of(tk))) & (Yes(H.lets(B.set_of(tk), item)) & Other(ts, n, i, tk))

def Press(-ts: +List<B.Tile>, -n: Nat, -i: Nat, -tk: B.Tile) -> Type:
  Yes(B.stack_block(B.block_of(tk))) & Other(ts, n, i, tk)

def no_span(+t: B.Tile, -r: Type, n: Yes(Bool.not(C.is_span(B.block_of(t)))), y: Yes(C.is_span(B.block_of(t)))) -> r:
  Empty.absurd(r, Pl.not_yes(C.is_span(B.block_of(t)), n, y))

def meets_l(+p: B.Tile, +q: B.Tile, h: Yes(touched(B.touching(p, q)))) -> Yes(meets(p, q)):
  PF.or_l(touched(B.touching(p, q)), touched(B.touching(q, p)), h)

def meets_r(+p: B.Tile, +q: B.Tile, h: Yes(touched(B.touching(q, p)))) -> Yes(meets(p, q)):
  PF.or_r(touched(B.touching(p, q)), touched(B.touching(q, p)), h)

def Gives(-p: B.Tile, -q: B.Tile, -ts: +List<B.Tile>, -item: M.Item, -m: Nat) -> Type:
  &in: Game.Rot -> (&out: Game.Rot -> (Yes(C.gives(p, ts, m, in, out, item)) & Yes(C.takes(q, ts, out, B.is_belt(B.block_of(p)), item))))

def g_sm(+p: B.Tile, -q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +m: Nat, r: Yes(H.raw(item)), g: Gives(p, q, ts, item, m), s: Yes(PF.sm(p))) -> Empty:
  (+in, a) = g
  (+out, b) = a
  (x, y) = b
  sm_gives(p, ts, m, in, out, item, r, s, x)

def g_nd(+p: B.Tile, -q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +m: Nat, g: Gives(p, q, ts, item, m), s: Yes(PF.nd(p))) -> Empty:
  (+in, a) = g
  (+out, b) = a
  (x, y) = b
  nd_gives(p, ts, m, in, out, item, s, x)

def t_sm(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, -m: Nat, g: Gives(p, q, ts, M.Silicon{}, m), s: Yes(PF.sm(q))) -> Empty:
  (+in, a) = g
  (+out, b) = a
  (x, y) = b
  sm_takes(q, ts, out, B.is_belt(B.block_of(p)), s, y)

def t_nd(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, -m: Nat, g: Gives(p, q, ts, item, m), s: Yes(PF.nd(q))) -> Empty:
  (+in, a) = g
  (+out, b) = a
  (x, y) = b
  nd_takes(q, ts, out, B.is_belt(B.block_of(p)), item, s, y)

def dr_unl(-from: B.Block, -t: B.Tile, -item: M.Item, x: Draws(from, t, item)) -> Yes(is_unl(B.block_of(t))):
  (u, r) = x
  u

def dr_src(-from: B.Block, -t: B.Tile, -item: M.Item, x: Draws(from, t, item)) -> Yes(PF.smelts(from) || B.stack_block(from)):
  (u, r) = x
  (l, s) = r
  s

def dr_lets(-from: B.Block, -t: B.Tile, -item: M.Item, x: Draws(from, t, item)) -> Yes(H.lets(B.set_of(t), item)):
  (u, r) = x
  (l, s) = r
  l

def d_unl(+from: B.Block, +t: B.Tile, -item: M.Item, h: Yes(C.draws(from, t, item))) -> Yes(is_unl(B.block_of(t))):
  dr_unl(from, t, item, draws_how(from, t, item, h))

def d_src(+from: B.Block, +t: B.Tile, -item: M.Item, h: Yes(C.draws(from, t, item))) -> Yes(PF.smelts(from) || B.stack_block(from)):
  dr_src(from, t, item, draws_how(from, t, item, h))

def d_lets(+from: B.Block, +t: B.Tile, -item: M.Item, h: Yes(C.draws(from, t, item))) -> Yes(H.lets(B.set_of(t), item)):
  dr_lets(from, t, item, draws_how(from, t, item, h))

def raw_i3(+p: B.Tile, +m: Nat, +k: Nat, -ti: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +r: Yes(H.raw(item)), o: Yes(plain(p) || Nat.is_eq(m, k)), g: Gives(p, ti, ts, item, m)) -> {m == k : Nat}:
  (+in, a) = g
  (+out, b) = a
  (+x, y) = b
  only_k(p, m, k, o, s => sm_gives(p, ts, m, in, out, item, r, s, x), s => nd_gives(p, ts, m, in, out, item, s, x))

def raw_i2(+p: B.Tile, +m: Nat, +k: Nat, o: Yes(plain(p) || Nat.is_eq(m, k)), +ti: B.Tile, +si: Yes(PF.sm(ti)), +ts: +List<B.Tile>, +item: M.Item, +r: Yes(H.raw(item)), w: Gives(p, ti, ts, item, m) | Yes(C.draws(B.block_of(p), ti, item))) -> {m == k : Nat}:
  match w:
    case Inl{g}:
      raw_i3(p, m, k, ti, ts, item, r, o, g)
    case Inr{g}:
      Empty.absurd({m == k : Nat}, sm_unl(ti, si, d_unl(B.block_of(p), ti, item, g)))

# Raw items, backwards: before the smelter i comes k.
def raw_i(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +al: Yes(alone(ts, 0n, n, ti, k)), +hu: Yes(hush(ts, 0n, n, tk)), +item: M.Item, +r: Yes(H.raw(item)), +m: Nat, +p: B.Tile, +ep: TileAt(ts, m, p), +ip: Yes(inside(m, n, p)), h: How(p, ti, ts, item, m)) -> {m == k : Nat}:
  match h:
    case Inl{x}:
      (+t, w) = x
      raw_i2(p, m, k, alone_at(ts, m, n, ti, k, p, ep, al, ip, meets_l(p, ti, t)), ti, si, ts, item, r, w)
    case Inr{Inl{x}}:
      (a, b) = x
      Empty.absurd({m == k : Nat}, sm_span(ti, si, b))
    case Inr{Inr{x}}:
      (+a, t) = x
      only_k(p, m, k, alone_at(ts, m, n, ti, k, p, ep, al, ip, meets_l(p, ti, t)), s => sm_stack(p, s, a), s => nd_stack(p, s, a))

def others(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +tk: B.Tile, +b: C.Stop, +p: B.Tile, +ep: TileAt(ts, C.at_of(b), p), +ip: Yes(inside(C.at_of(b), n, p)), +s: Yes(PF.sm(p)), +t: Yes(meets(p, tk)), d: Yes(Nat.is_eq(C.at_of(b), i)) | Yes(Bool.not(Nat.is_eq(C.at_of(b), i)))) -> AtIn(i, k, b) | Other(ts, n, i, tk):
  match d:
    case Inl{e}:
      Inl{Inl{PF.same_nat(C.at_of(b), i, e)}}
    case Inr{e}:
      Inr{(C.at_of(b), (p, (ep, (s, (e, (t, ip))))))}

def tap_go(-ts: +List<B.Tile>, -n: Nat, -i: Nat, -k: Nat, -tk: B.Tile, -b: C.Stop, -item: M.Item, u: Yes(is_unl(B.block_of(tk))), l: Yes(H.lets(B.set_of(tk), item)), o: AtIn(i, k, b) | Other(ts, n, i, tk)) -> AtIn(i, k, b) | Taps(ts, n, i, tk, item):
  match o:
    case Inl{a}:
      Inl{a}
    case Inr{a}:
      Inr{(u, (l, a))}

def press_go(-ts: +List<B.Tile>, -n: Nat, -i: Nat, -k: Nat, -tk: B.Tile, -b: C.Stop, u: Yes(B.stack_block(B.block_of(tk))), o: AtIn(i, k, b) | Other(ts, n, i, tk)) -> AtIn(i, k, b) | Press(ts, n, i, tk):
  match o:
    case Inl{a}:
      Inl{a}
    case Inr{a}:
      Inr{(u, a)}

# And before k comes i, or another smelter that the unloader k draws from.
def raw_k2(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +al: Yes(alone(ts, 0n, n, ti, k)), +hu: Yes(hush(ts, 0n, n, tk)), +item: M.Item, +r: Yes(H.raw(item)), +b: C.Stop, +p: B.Tile, +ep: TileAt(ts, C.at_of(b), p), +ip: Yes(inside(C.at_of(b), n, p)), +t: Yes(meets(p, tk)), pl: Yes(PF.sm(p)) | Yes(PF.nd(p)),
    w: Gives(p, tk, ts, item, C.at_of(b)) | Yes(C.draws(B.block_of(p), tk, item))) -> AtIn(i, k, b) | Taps(ts, n, i, tk, item):
  match pl w:
    case Inl{s} Inl{g}:
      Empty.absurd(AtIn(i, k, b) | Taps(ts, n, i, tk, item), g_sm(p, tk, ts, item, C.at_of(b), r, g, s))
    case Inr{s} Inl{g}:
      Empty.absurd(AtIn(i, k, b) | Taps(ts, n, i, tk, item), g_nd(p, tk, ts, item, C.at_of(b), g, s))
    case Inr{s} Inr{g}:
      Empty.absurd(AtIn(i, k, b) | Taps(ts, n, i, tk, item), nd_source(p, s, d_src(B.block_of(p), tk, item, g)))
    case Inl{+s} Inr{+g}:
      tap_go(ts, n, i, k, tk, b, item, d_unl(B.block_of(p), tk, item, g), d_lets(B.block_of(p), tk, item, g), others(ts, n, i, k, tk, b, p, ep, ip, s, t, Pl.decide(Nat.is_eq(C.at_of(b), i))))

def is_plain(+q: B.Tile, h: Yes(plain(q))) -> Yes(PF.sm(q)) | Yes(PF.nd(q)):
  S.either(PF.sm(q), PF.nd(q), Yes(PF.sm(q)) | Yes(PF.nd(q)), h, z => Inl{z}, z => Inr{z})

def no_stack(+q: B.Tile, a: Yes(B.stack_block(B.block_of(q))), h: Yes(PF.sm(q)) | Yes(PF.nd(q))) -> Empty:
  match h:
    case Inl{s}:
      sm_stack(q, s, a)
    case Inr{s}:
      nd_stack(q, s, a)

def raw_k(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +al: Yes(alone(ts, 0n, n, ti, k)), +hu: Yes(hush(ts, 0n, n, tk)), +item: M.Item, +r: Yes(H.raw(item)), +b: C.Stop, +p: B.Tile, +ep: TileAt(ts, C.at_of(b), p), +ip: Yes(inside(C.at_of(b), n, p)), h: How(p, tk, ts, item, C.at_of(b))) -> AtIn(i, k, b) | Taps(ts, n, i, tk, item):
  match h:
    case Inl{x}:
      (+t, w) = x
      raw_k2(ts, n, i, k, ti, tk, ei, ek, si, nk, al, hu, item, r, b, p, ep, ip, meets_l(p, tk, t), is_plain(p, hush_at(ts, C.at_of(b), n, tk, p, ep, hu, ip, meets_l(p, tk, t))), w)
    case Inr{Inl{x}}:
      (a, y) = x
      no_span(tk, AtIn(i, k, b) | Taps(ts, n, i, tk, item), nk, y)
    case Inr{Inr{x}}:
      (a, t) = x
      Empty.absurd(AtIn(i, k, b) | Taps(ts, n, i, tk, item), no_stack(p, a, is_plain(p, hush_at(ts, C.at_of(b), n, tk, p, ep, hu, ip, meets_l(p, tk, t)))))

# The block of a stop of the list is the print's, or a bridge outside.
def stay_head(a: C.Stop, +r: +List<C.Stop>, +ts: +List<B.Tile>, +n: Nat, +q: B.Tile, +e: TileAt(ts, C.at_of(a), q), +h: Yes(C.stays(a <> r, ts, n))) -> Yes(inside(C.at_of(a), n, q)):
  match a:
    case C.Stop{+i, d, m}:
      %e : Yes(Nat.is_lt(i, n) || C.span_at(_))
      Pl.and_l(Nat.is_lt(i, n) || C.span_at(List.get(&2, B.Tile, ts, i)), C.stays(r, ts, n), h)

def stay_tail(a: C.Stop, +r: +List<C.Stop>, +ts: +List<B.Tile>, +n: Nat, +h: Yes(C.stays(a <> r, ts, n))) -> Yes(C.stays(r, ts, n)):
  match a:
    case C.Stop{+i, d, m}:
      Pl.and_r(Nat.is_lt(i, n) || C.span_at(List.get(&2, B.Tile, ts, i)), C.stays(r, ts, n), h)

def tile_is(+ts: +List<B.Tile>, +a: Nat, +i: Nat, +t: B.Tile, +u: B.Tile, e: {a == i : Nat}, +f: TileAt(ts, a, u), +g: TileAt(ts, i, t)) -> {u == t : B.Tile}:
  tile_uniq(ts, i, u, t, (%e : TileAt(ts, _, u) f), g)

def raw_step2(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +al: Yes(alone(ts, 0n, n, ti, k)), +hu: Yes(hush(ts, 0n, n, tk)), +item: M.Item, +r: Yes(H.raw(item)), +a: C.Stop, +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, ts, n)), +p: B.Tile, +q: B.Tile, +ep: TileAt(ts, C.at_of(b), p), +eq: TileAt(ts, C.at_of(a), q), at: AtIn(i, k, a),
    h: How(p, q, ts, item, C.at_of(b))) -> AtIn(i, k, b) | Taps(ts, n, i, tk, item):
  match at:
    case Inl{e}:
      Inl{Inr{raw_i(ts, n, i, k, ti, tk, ei, ek, si, nk, al, hu, item, r, C.at_of(b), p, ep, stay_head(b, rest, ts, n, p, ep, st), (%tile_is(ts, C.at_of(a), i, ti, q, e, eq, ei) : How(p, _, ts, item, C.at_of(b)) h))}}
    case Inr{e}:
      raw_k(ts, n, i, k, ti, tk, ei, ek, si, nk, al, hu, item, r, b, p, ep, stay_head(b, rest, ts, n, p, ep, st), (%tile_is(ts, C.at_of(a), k, tk, q, e, eq, ek) : How(p, _, ts, item, C.at_of(b)) h))

def raw_step(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +al: Yes(alone(ts, 0n, n, ti, k)), +hu: Yes(hush(ts, 0n, n, tk)), +item: M.Item, +r: Yes(H.raw(item)), +a: C.Stop, +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, ts, n)), at: AtIn(i, k, a), m: Moves(ts, item, b, a)) -> AtIn(i, k, b) | Taps(ts, n, i, tk, item):
  (+p, m1) = m
  (+q, m2) = m1
  (+ep, m3) = m2
  (+eq, h) = m3
  raw_step2(ts, n, i, k, ti, tk, ei, ek, si, nk, al, hu, item, r, a, b, rest, st, p, q, ep, eq, at, h)

# Where the coal, or the sand, for i comes from.
def Fed(-ts: +List<B.Tile>, -ins: +List<P.Inlet>, -n: Nat, -i: Nat, -k: Nat, -tk: B.Tile, -item: M.Item) -> Type:
  (&a: C.Stop -> (AtIn(i, k, a) & Yes(C.enters(ins, ts, item, a)))) | Taps(ts, n, i, tk, item)

def ends_in(a: Maybe<&2, C.Stop>, +ins: +List<P.Inlet>, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{a}:
      C.enters(ins, ts, item, a)

def ends_out(a: Maybe<&2, C.Stop>, +os: +List<P.Outlet>, +ts: +List<B.Tile>) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{a}:
      C.leaves(os, ts, a)

def raw_next(-ts: +List<B.Tile>, -ins: +List<P.Inlet>, -n: Nat, -i: Nat, -k: Nat, -tk: B.Tile, -item: M.Item, -b: C.Stop, o: AtIn(i, k, b) | Taps(ts, n, i, tk, item), f: AtIn(i, k, b) -> Fed(ts, ins, n, i, k, tk, item)) -> Fed(ts, ins, n, i, k, tk, item):
  match o:
    case Inl{a}:
      f(a)
    case Inr{a}:
      Inr{a}

def raw_walk(xs: +List<C.Stop>, +a: C.Stop, +ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +al: Yes(alone(ts, 0n, n, ti, k)), +hu: Yes(hush(ts, 0n, n, tk)), +item: M.Item, +r: Yes(H.raw(item)), +ins: +List<P.Inlet>, at: AtIn(i, k, a),
    +rt: Yes(C.route(a <> xs, False{}, ts, item)), +en: Yes(ends_in(C.last(a <> xs), ins, ts, item)), +st: Yes(C.stays(a <> xs, ts, n))) -> Fed(ts, ins, n, i, k, tk, item):
  match xs:
    case Nil{}:
      Inl{(a, (at, en))}
    case Con{+b, +rest}:
      +t = {stay_tail(a, b <> rest, ts, n, st) : Yes(C.stays(b <> rest, ts, n))}
      raw_next(ts, ins, n, i, k, tk, item, b, raw_step(ts, n, i, k, ti, tk, ei, ek, si, nk, al, hu, item, r, a, b, rest, t, at, moves(ts, item, b, a, Pl.and_l(C.step(ts, item, b, a), C.route(b <> rest, False{}, ts, item), rt))),
        z => raw_walk(rest, b, ts, n, i, k, ti, tk, ei, ek, si, nk, al, hu, item, r, ins, z, Pl.and_r(C.step(ts, item, b, a), C.route(b <> rest, False{}, ts, item), rt), en, t))

# ---- Silicon, forwards ----

def sil_i3(+ti: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, -i: Nat, +m: Nat, +k: Nat, o: Yes(plain(q) || Nat.is_eq(m, k)), g: Gives(ti, q, ts, M.Silicon{}, i)) -> {m == k : Nat}:
  (+in, a) = g
  (+out, b) = a
  (x, +y) = b
  only_k(q, m, k, o, s => sm_takes(q, ts, out, B.is_belt(B.block_of(ti)), s, y), s => nd_takes(q, ts, out, B.is_belt(B.block_of(ti)), M.Silicon{}, s, y))

def sil_i2(+ti: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, -i: Nat, +m: Nat, +k: Nat, o: Yes(plain(q) || Nat.is_eq(m, k)), w: Gives(ti, q, ts, M.Silicon{}, i) | Yes(C.draws(B.block_of(ti), q, M.Silicon{}))) -> {m == k : Nat}:
  match w:
    case Inl{g}:
      sil_i3(ti, q, ts, i, m, k, o, g)
    case Inr{+g}:
      only_k(q, m, k, o, s => sm_unl(q, s, d_unl(B.block_of(ti), q, M.Silicon{}, g)), s => nd_unl(q, s, d_unl(B.block_of(ti), q, M.Silicon{}, g)))

def sil_i(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +al: Yes(alone(ts, 0n, n, ti, k)), +hu: Yes(hush(ts, 0n, n, tk)), +m: Nat, +q: B.Tile, +eq: TileAt(ts, m, q), +iq: Yes(inside(m, n, q)), h: How(ti, q, ts, M.Silicon{}, i)) -> {m == k : Nat}:
  match h:
    case Inl{x}:
      (+t, w) = x
      +o = {alone_at(ts, m, n, ti, k, q, eq, al, iq, meets_r(q, ti, t)) : Yes(plain(q) || Nat.is_eq(m, k))}
      sil_i2(ti, q, ts, i, m, k, o, w)
    case Inr{Inl{x}}:
      (a, b) = x
      Empty.absurd({m == k : Nat}, sm_span(ti, si, a))
    case Inr{Inr{x}}:
      (a, t) = x
      Empty.absurd({m == k : Nat}, sm_stack(ti, si, a))

def dead_side(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +m: Nat, +s: Yes(PF.nd(p)), w: Gives(p, q, ts, item, m) | Yes(C.draws(B.block_of(p), q, item))) -> Empty:
  match w:
    case Inl{g}:
      g_nd(p, q, ts, item, m, g, s)
    case Inr{+g}:
      nd_source(p, s, d_src(B.block_of(p), q, item, g))

def dead_end(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +m: Nat, +s: Yes(PF.nd(p)), h: How(p, q, ts, item, m)) -> Empty:
  match h:
    case Inl{x}:
      (t, w) = x
      dead_side(p, q, ts, item, m, s, w)
    case Inr{Inl{x}}:
      (a, b) = x
      nd_span(p, s, a)
    case Inr{Inr{x}}:
      (a, t) = x
      nd_stack(p, s, a)

# Where silicon can be: at i, at k, or stuck in a node.
def Where(-ts: +List<B.Tile>, -i: Nat, -k: Nat, -a: C.Stop) -> Type:
  AtIn(i, k, a) | (&t: B.Tile -> (TileAt(ts, C.at_of(a), t) & Yes(PF.nd(t))))

def Next(-ts: +List<B.Tile>, -n: Nat, -i: Nat, -k: Nat, -tk: B.Tile, -b: C.Stop) -> Type:
  Where(ts, i, k, b) | Press(ts, n, i, tk)

def next_of(-ts: +List<B.Tile>, -n: Nat, -i: Nat, -k: Nat, -tk: B.Tile, -b: C.Stop, o: AtIn(i, k, b) | Press(ts, n, i, tk)) -> Next(ts, n, i, k, tk, b):
  match o:
    case Inl{a}:
      Inl{Inl{a}}
    case Inr{a}:
      Inr{a}

def not_plain(+p: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, -m: Nat, w: Gives(p, q, ts, M.Silicon{}, m) | Yes(C.draws(B.block_of(p), q, M.Silicon{})), h: Yes(PF.sm(q)) | Yes(PF.nd(q))) -> Empty:
  match w h:
    case Inl{g} Inl{s}:
      t_sm(p, q, ts, m, g, s)
    case Inl{g} Inr{s}:
      t_nd(p, q, ts, M.Silicon{}, m, g, s)
    case Inr{g} Inl{s}:
      sm_unl(q, s, d_unl(B.block_of(p), q, M.Silicon{}, g))
    case Inr{g} Inr{s}:
      nd_unl(q, s, d_unl(B.block_of(p), q, M.Silicon{}, g))

def sil_push(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +tk: B.Tile, +b: C.Stop, +q: B.Tile, +eq: TileAt(ts, C.at_of(b), q), +iq: Yes(inside(C.at_of(b), n, q)), +a: Yes(B.stack_block(B.block_of(tk))), +t: Yes(meets(q, tk)), h: Yes(PF.sm(q)) | Yes(PF.nd(q))) -> Next(ts, n, i, k, tk, b):
  match h:
    case Inl{s}:
      next_of(ts, n, i, k, tk, b, press_go(ts, n, i, k, tk, b, a, others(ts, n, i, k, tk, b, q, eq, iq, s, t, Pl.decide(Nat.is_eq(C.at_of(b), i)))))
    case Inr{s}:
      Inl{Inr{(q, (eq, s))}}

def sil_ks(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +tk: B.Tile, +hu: Yes(hush(ts, 0n, n, tk)), +b: C.Stop, +q: B.Tile, +eq: TileAt(ts, C.at_of(b), q), +iq: Yes(inside(C.at_of(b), n, q)), +a: Yes(B.stack_block(B.block_of(tk))), +t: Yes(touched(B.touching(tk, q)))) -> Next(ts, n, i, k, tk, b):
  sil_push(ts, n, i, k, tk, b, q, eq, iq, a, meets_r(q, tk, t), is_plain(q, hush_at(ts, C.at_of(b), n, tk, q, eq, hu, iq, meets_r(q, tk, t))))

def sil_k(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +al: Yes(alone(ts, 0n, n, ti, k)), +hu: Yes(hush(ts, 0n, n, tk)), +b: C.Stop, +q: B.Tile, +eq: TileAt(ts, C.at_of(b), q), +iq: Yes(inside(C.at_of(b), n, q)), h: How(tk, q, ts, M.Silicon{}, k)) -> Next(ts, n, i, k, tk, b):
  match h:
    case Inl{x}:
      (+t, w) = x
      Empty.absurd(Next(ts, n, i, k, tk, b), not_plain(tk, q, ts, k, w, is_plain(q, hush_at(ts, C.at_of(b), n, tk, q, eq, hu, iq, meets_r(q, tk, t)))))
    case Inr{Inl{x}}:
      (a, y) = x
      no_span(tk, Next(ts, n, i, k, tk, b), nk, a)
    case Inr{Inr{x}}:
      (+a, t) = x
      sil_ks(ts, n, i, k, tk, hu, b, q, eq, iq, a, t)

def stuck(+ts: +List<B.Tile>, +a: C.Stop, +p: B.Tile, +q: B.Tile, +ep: TileAt(ts, C.at_of(a), p), x: (&t: B.Tile -> (TileAt(ts, C.at_of(a), t) & Yes(PF.nd(t)))), h: How(p, q, ts, M.Silicon{}, C.at_of(a))) -> Empty:
  (+t, y) = x
  (+e, +s) = y
  dead_end(p, q, ts, M.Silicon{}, C.at_of(a), (%tile_uniq(ts, C.at_of(a), t, p, e, ep) : Yes(PF.nd(_)) s), h)

def sil_step2(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +al: Yes(alone(ts, 0n, n, ti, k)), +hu: Yes(hush(ts, 0n, n, tk)), +a: C.Stop, +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, ts, n)), +p: B.Tile, +q: B.Tile, +ep: TileAt(ts, C.at_of(a), p), +eq: TileAt(ts, C.at_of(b), q), at: Where(ts, i, k, a),
    h: How(p, q, ts, M.Silicon{}, C.at_of(a))) -> Next(ts, n, i, k, tk, b):
  match at:
    case Inl{Inl{+e}}:
      Inl{Inl{Inr{sil_i(ts, n, i, k, ti, tk, ei, ek, si, nk, al, hu, C.at_of(b), q, eq, stay_head(b, rest, ts, n, q, eq, st), (%tile_is(ts, C.at_of(a), i, ti, p, e, ep, ei) : How(_, q, ts, M.Silicon{}, i) %e : How(p, q, ts, M.Silicon{}, _) h))}}}
    case Inl{Inr{+e}}:
      sil_k(ts, n, i, k, ti, tk, ei, ek, si, nk, al, hu, b, q, eq, stay_head(b, rest, ts, n, q, eq, st), (%tile_is(ts, C.at_of(a), k, tk, p, e, ep, ek) : How(_, q, ts, M.Silicon{}, k) %e : How(p, q, ts, M.Silicon{}, _) h))
    case Inr{x}:
      Empty.absurd(Next(ts, n, i, k, tk, b), stuck(ts, a, p, q, ep, x, h))

def sil_step(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +al: Yes(alone(ts, 0n, n, ti, k)), +hu: Yes(hush(ts, 0n, n, tk)), +a: C.Stop, +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, ts, n)), at: Where(ts, i, k, a), m: Moves(ts, M.Silicon{}, a, b)) -> Next(ts, n, i, k, tk, b):
  (+p, m1) = m
  (+q, m2) = m1
  (+ep, m3) = m2
  (+eq, h) = m3
  sil_step2(ts, n, i, k, ti, tk, ei, ek, si, nk, al, hu, a, b, rest, st, p, q, ep, eq, at, h)

# No silicon leaves at a node.
def out_nd(+k: Nat, +i: Nat, +u: B.Tile, +t: B.Tile, +ts: +List<B.Tile>, +dir: Game.Rot, +in: Game.Rot, +o: Yes(PF.nd(t)), +e: TileAt(ts, i, t), +sp: TileAt(ts, k, u), +h: Yes(Nat.is_eq(k, i) && C.gives(u, ts, k, in, dir, M.Silicon{}))) -> Empty:
  +j = {PF.same_nat(k, i, Pl.and_l(Nat.is_eq(k, i), C.gives(u, ts, k, in, dir, M.Silicon{}), h)) : {k == i : Nat}}
  nd_gives(u, ts, k, in, dir, M.Silicon{}, (%Equal.sym(B.Tile, u, t, tile_is(ts, k, i, t, u, j, sp, e)) : Yes(PF.nd(_)) o), Pl.and_r(Nat.is_eq(k, i), C.gives(u, ts, k, in, dir, M.Silicon{}), h))

def out_no(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +dir: Game.Rot, a: C.Stop, +t: B.Tile, +e: TileAt(ts, C.at_of(a), t), +o: Yes(PF.nd(t)), +sp: C.Spotted(ts, s), h: Yes(C.let_out(s, ts, dir, a))) -> Empty:
  match s a:
    case None{} C.Stop{i, in, n}:
      A.false_true(h)
    case Some{B.Spot{+k, +u}} C.Stop{+i, +in, +n}:
      out_nd(k, i, u, t, ts, dir, in, o, e, sp, h)

def leaves_no(os: +List<P.Outlet>, +ts: +List<B.Tile>, +a: C.Stop, +t: B.Tile, +e: TileAt(ts, C.at_of(a), t), +o: Yes(PF.nd(t)), h: Yes(C.leaves(os, ts, a))) -> Empty:
  match os:
    case Nil{}:
      A.false_true(h)
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      S.either(C.let_out(B.find(ts, 0n, 4n+x, 4n+y), ts, dir, a), C.leaves(r, ts, a), Empty, h,
        z => out_no(B.find(ts, 0n, 4n+x, 4n+y), ts, dir, a, t, e, o, C.spotted(ts, 0n, ts, 4n+x, 4n+y, {==}), z), z => leaves_no(r, ts, a, t, e, o, z))

# Where the silicon of i goes.
def Gone(-ts: +List<B.Tile>, -os: +List<P.Outlet>, -n: Nat, -i: Nat, -k: Nat, -tk: B.Tile) -> Type:
  (&a: C.Stop -> (AtIn(i, k, a) & Yes(C.leaves(os, ts, a)))) | Press(ts, n, i, tk)

def last_dead(+ts: +List<B.Tile>, +os: +List<P.Outlet>, +a: C.Stop, x: (&t: B.Tile -> (TileAt(ts, C.at_of(a), t) & Yes(PF.nd(t)))), +en: Yes(C.leaves(os, ts, a))) -> Empty:
  (+t, y) = x
  (e, o) = y
  leaves_no(os, ts, a, t, e, o, en)

def gone_last(+ts: +List<B.Tile>, +os: +List<P.Outlet>, -n: Nat, -i: Nat, -k: Nat, -tk: B.Tile, +a: C.Stop, at: Where(ts, i, k, a), +en: Yes(C.leaves(os, ts, a))) -> Gone(ts, os, n, i, k, tk):
  match at:
    case Inl{x}:
      Inl{(a, (x, en))}
    case Inr{x}:
      Empty.absurd(Gone(ts, os, n, i, k, tk), last_dead(ts, os, a, x, en))

def sil_next(-ts: +List<B.Tile>, -os: +List<P.Outlet>, -n: Nat, -i: Nat, -k: Nat, -tk: B.Tile, -b: C.Stop, o: Next(ts, n, i, k, tk, b), f: Where(ts, i, k, b) -> Gone(ts, os, n, i, k, tk)) -> Gone(ts, os, n, i, k, tk):
  match o:
    case Inl{a}:
      f(a)
    case Inr{a}:
      Inr{a}

def sil_walk(xs: +List<C.Stop>, +a: C.Stop, +ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +al: Yes(alone(ts, 0n, n, ti, k)), +hu: Yes(hush(ts, 0n, n, tk)), +os: +List<P.Outlet>, at: Where(ts, i, k, a),
    +rt: Yes(C.route(a <> xs, True{}, ts, M.Silicon{})), +en: Yes(ends_out(C.last(a <> xs), os, ts)), +st: Yes(C.stays(a <> xs, ts, n))) -> Gone(ts, os, n, i, k, tk):
  match xs:
    case Nil{}:
      gone_last(ts, os, n, i, k, tk, a, at, en)
    case Con{+b, +rest}:
      +t = {stay_tail(a, b <> rest, ts, n, st) : Yes(C.stays(b <> rest, ts, n))}
      sil_next(ts, os, n, i, k, tk, b, sil_step(ts, n, i, k, ti, tk, ei, ek, si, nk, al, hu, a, b, rest, t, at, moves(ts, M.Silicon{}, a, b, Pl.and_l(C.step(ts, M.Silicon{}, a, b), C.route(b <> rest, True{}, ts, M.Silicon{}), rt))),
        z => sil_walk(rest, b, ts, n, i, k, ti, tk, ei, ek, si, nk, al, hu, os, z, Pl.and_r(C.step(ts, M.Silicon{}, a, b), C.route(b <> rest, True{}, ts, M.Silicon{}), rt), en, t))

# ---- The block beside i is no bridge ----
# A bridge gives to its sides only if it links to none, and takes from them only if it does.

def Ends(-ts: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -i: Nat, -item: M.Item) -> Type:
  (&a: C.Stop -> ({C.at_of(a) == i : Nat} & Yes(C.enters(ins, ts, item, a)))) | (&a: C.Stop -> ({C.at_of(a) == i : Nat} & Yes(C.leaves(os, ts, a))))

# With a bridge tk next to i, coal comes by it, so it links to none.
def way_i3(+p: B.Tile, +m: Nat, +k: Nat, -ti: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +r: Yes(H.raw(item)), o: Yes(plain(p) || Nat.is_eq(m, k)), +ep: TileAt(ts, m, p), +tk: B.Tile, +ek: TileAt(ts, k, tk), +sk: Yes(C.is_span(B.block_of(tk))), g: Gives(p, ti, ts, item, m)) -> Yes(C.no_way(B.link_way(ts, tk))):
  (+in, a) = g
  (+out, b) = a
  (+x, y) = b
  +e = {only_k(p, m, k, o, s => sm_gives(p, ts, m, in, out, item, r, s, x), s => nd_gives(p, ts, m, in, out, item, s, x)) : {m == k : Nat}}
  +t = {tile_is(ts, m, k, tk, p, e, ep, ek) : {p == tk : B.Tile}}
  span_gives(tk, ts, m, in, out, item, sk, (%t : Yes(C.gives(_, ts, m, in, out, item)) x))

def way_i2(+p: B.Tile, +m: Nat, +k: Nat, +ti: B.Tile, +si: Yes(PF.sm(ti)), +ts: +List<B.Tile>, +item: M.Item, +r: Yes(H.raw(item)), o: Yes(plain(p) || Nat.is_eq(m, k)), +ep: TileAt(ts, m, p), +tk: B.Tile, +ek: TileAt(ts, k, tk), +sk: Yes(C.is_span(B.block_of(tk))),
    w: Gives(p, ti, ts, item, m) | Yes(C.draws(B.block_of(p), ti, item))) -> Yes(C.no_way(B.link_way(ts, tk))):
  match w:
    case Inl{g}:
      way_i3(p, m, k, ti, ts, item, r, o, ep, tk, ek, sk, g)
    case Inr{g}:
      Empty.absurd(Yes(C.no_way(B.link_way(ts, tk))), sm_unl(ti, si, d_unl(B.block_of(p), ti, item, g)))

def span_stack(b: B.Block, h: Yes(C.is_span(b)), s: Yes(B.stack_block(b))) -> Empty:
  match b:
    case B.Smelter{}:
      A.false_true(h)
    case B.Node{}:
      A.false_true(h)
    case B.Conveyor{}:
      A.false_true(h)
    case B.Titanium{}:
      A.false_true(h)
    case B.Armored{}:
      A.false_true(h)
    case B.Plastanium{}:
      A.false_true(h)
    case B.Junction{}:
      A.false_true(h)
    case B.Bridge{}:
      A.false_true(s)
    case B.Phase{}:
      A.false_true(s)
    case B.Sorter{}:
      A.false_true(h)
    case B.Inverted{}:
      A.false_true(h)
    case B.Router{}:
      A.false_true(h)
    case B.Distributor{}:
      A.false_true(h)
    case B.Overflow{}:
      A.false_true(h)
    case B.Underflow{}:
      A.false_true(h)
    case B.Unloader{}:
      A.false_true(h)
    case B.Driver{}:
      A.false_true(h)
    case B.Void{}:
      A.false_true(h)

def way_i(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +sk: Yes(C.is_span(B.block_of(tk))), +al: Yes(alone(ts, 0n, n, ti, k)), +item: M.Item, +r: Yes(H.raw(item)), +m: Nat, +p: B.Tile, +ep: TileAt(ts, m, p), +ip: Yes(inside(m, n, p)), h: How(p, ti, ts, item, m)) -> Yes(C.no_way(B.link_way(ts, tk))):
  match h:
    case Inl{x}:
      (+t, w) = x
      way_i2(p, m, k, ti, si, ts, item, r, alone_at(ts, m, n, ti, k, p, ep, al, ip, meets_l(p, ti, t)), ep, tk, ek, sk, w)
    case Inr{Inl{x}}:
      (a, b) = x
      Empty.absurd(Yes(C.no_way(B.link_way(ts, tk))), sm_span(ti, si, b))
    case Inr{Inr{x}}:
      (+a, t) = x
      Empty.absurd(Yes(C.no_way(B.link_way(ts, tk))), span_stack(B.block_of(tk), sk,
        (%tile_is(ts, m, k, tk, p, only_k(p, m, k, alone_at(ts, m, n, ti, k, p, ep, al, ip, meets_l(p, ti, t)), s => sm_stack(p, s, a), s => nd_stack(p, s, a)), ep, ek) : Yes(B.stack_block(B.block_of(_))) a)))

def in_i3(+ti: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, -i: Nat, +m: Nat, +k: Nat, o: Yes(plain(q) || Nat.is_eq(m, k)), +eq: TileAt(ts, m, q), +tk: B.Tile, +ek: TileAt(ts, k, tk), +sk: Yes(C.is_span(B.block_of(tk))), +nw: Yes(C.no_way(B.link_way(ts, tk))), g: Gives(ti, q, ts, M.Silicon{}, i)) -> Empty:
  (+in, a) = g
  (+out, b) = a
  (x, +y) = b
  +e = {only_k(q, m, k, o, s => sm_takes(q, ts, out, B.is_belt(B.block_of(ti)), s, y), s => nd_takes(q, ts, out, B.is_belt(B.block_of(ti)), M.Silicon{}, s, y)) : {m == k : Nat}}
  span_takes(tk, ts, out, B.is_belt(B.block_of(ti)), M.Silicon{}, sk, (%tile_is(ts, m, k, tk, q, e, eq, ek) : Yes(C.takes(_, ts, out, B.is_belt(B.block_of(ti)), M.Silicon{})) y), nw)

def span_unl(b: B.Block, h: Yes(C.is_span(b)), s: Yes(is_unl(b))) -> Empty:
  match b:
    case B.Smelter{}:
      A.false_true(h)
    case B.Node{}:
      A.false_true(h)
    case B.Conveyor{}:
      A.false_true(h)
    case B.Titanium{}:
      A.false_true(h)
    case B.Armored{}:
      A.false_true(h)
    case B.Plastanium{}:
      A.false_true(h)
    case B.Junction{}:
      A.false_true(h)
    case B.Bridge{}:
      A.false_true(s)
    case B.Phase{}:
      A.false_true(s)
    case B.Sorter{}:
      A.false_true(h)
    case B.Inverted{}:
      A.false_true(h)
    case B.Router{}:
      A.false_true(h)
    case B.Distributor{}:
      A.false_true(h)
    case B.Overflow{}:
      A.false_true(h)
    case B.Underflow{}:
      A.false_true(h)
    case B.Unloader{}:
      A.false_true(h)
    case B.Driver{}:
      A.false_true(h)
    case B.Void{}:
      A.false_true(h)

def in_i2(+ti: B.Tile, +q: B.Tile, +ts: +List<B.Tile>, -i: Nat, +m: Nat, +k: Nat, o: Yes(plain(q) || Nat.is_eq(m, k)), +eq: TileAt(ts, m, q), +tk: B.Tile, +ek: TileAt(ts, k, tk), +sk: Yes(C.is_span(B.block_of(tk))), +nw: Yes(C.no_way(B.link_way(ts, tk))), w: Gives(ti, q, ts, M.Silicon{}, i) | Yes(C.draws(B.block_of(ti), q, M.Silicon{}))) -> Empty:
  match w:
    case Inl{g}:
      in_i3(ti, q, ts, i, m, k, o, eq, tk, ek, sk, nw, g)
    case Inr{+g}:
      +e = {only_k(q, m, k, o, s => sm_unl(q, s, d_unl(B.block_of(ti), q, M.Silicon{}, g)), s => nd_unl(q, s, d_unl(B.block_of(ti), q, M.Silicon{}, g))) : {m == k : Nat}}
      span_unl(B.block_of(tk), sk, (%tile_is(ts, m, k, tk, q, e, eq, ek) : Yes(is_unl(B.block_of(_))) d_unl(B.block_of(ti), q, M.Silicon{}, g)))

def in_i(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +sk: Yes(C.is_span(B.block_of(tk))), +al: Yes(alone(ts, 0n, n, ti, k)), +nw: Yes(C.no_way(B.link_way(ts, tk))), +m: Nat, +q: B.Tile, +eq: TileAt(ts, m, q), +iq: Yes(inside(m, n, q)), h: How(ti, q, ts, M.Silicon{}, i)) -> Empty:
  match h:
    case Inl{x}:
      (+t, w) = x
      in_i2(ti, q, ts, i, m, k, alone_at(ts, m, n, ti, k, q, eq, al, iq, meets_r(q, ti, t)), eq, tk, ek, sk, nw, w)
    case Inr{Inl{x}}:
      (a, b) = x
      sm_span(ti, si, a)
    case Inr{Inr{x}}:
      (a, t) = x
      sm_stack(ti, si, a)

def way_m(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +sk: Yes(C.is_span(B.block_of(tk))), +al: Yes(alone(ts, 0n, n, ti, k)), +item: M.Item, +r: Yes(H.raw(item)), +a: C.Stop, +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, ts, n)), +e: {C.at_of(a) == i : Nat}, m: Moves(ts, item, b, a)) -> Yes(C.no_way(B.link_way(ts, tk))):
  (+p, m1) = m
  (+q, m2) = m1
  (+ep, m3) = m2
  (+eq, h) = m3
  way_i(ts, n, i, k, ti, tk, ei, ek, si, sk, al, item, r, C.at_of(b), p, ep, stay_head(b, rest, ts, n, p, ep, st), (%tile_is(ts, C.at_of(a), i, ti, q, e, eq, ei) : How(p, _, ts, item, C.at_of(b)) h))

def in_m(+ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +sk: Yes(C.is_span(B.block_of(tk))), +al: Yes(alone(ts, 0n, n, ti, k)), +nw: Yes(C.no_way(B.link_way(ts, tk))), +a: C.Stop, +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, ts, n)), +e: {C.at_of(a) == i : Nat}, m: Moves(ts, M.Silicon{}, a, b)) -> Empty:
  (+p, m1) = m
  (+q, m2) = m1
  (+ep, m3) = m2
  (+eq, h) = m3
  in_i(ts, n, i, k, ti, tk, ei, ek, si, sk, al, nw, C.at_of(b), q, eq, stay_head(b, rest, ts, n, q, eq, st), (%tile_is(ts, C.at_of(a), i, ti, p, e, ep, ei) : How(_, q, ts, M.Silicon{}, i) %e : How(p, q, ts, M.Silicon{}, _) h))

# Both lists start at i. tk is no bridge, or a list ends right at i.
def out_bridge(ys: +List<C.Stop>, +c: C.Stop, +ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +sk: Yes(C.is_span(B.block_of(tk))), +al: Yes(alone(ts, 0n, n, ti, k)), +nw: Yes(C.no_way(B.link_way(ts, tk))), +os: +List<P.Outlet>, +e: {C.at_of(c) == i : Nat},
    +rt: Yes(C.route(c <> ys, True{}, ts, M.Silicon{})), +en: Yes(ends_out(C.last(c <> ys), os, ts)), +st: Yes(C.stays(c <> ys, ts, n))) -> (&a: C.Stop -> ({C.at_of(a) == i : Nat} & Yes(C.leaves(os, ts, a)))):
  match ys:
    case Nil{}:
      (c, (e, en))
    case Con{+b, +rest}:
      Empty.absurd(&a: C.Stop -> ({C.at_of(a) == i : Nat} & Yes(C.leaves(os, ts, a))),
        in_m(ts, n, i, k, ti, tk, ei, ek, si, sk, al, nw, c, b, rest, stay_tail(c, b <> rest, ts, n, st), e, moves(ts, M.Silicon{}, c, b, Pl.and_l(C.step(ts, M.Silicon{}, c, b), C.route(b <> rest, True{}, ts, M.Silicon{}), rt))))

def bridge_ends(xs: +List<C.Stop>, +a: C.Stop, +ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +ti: B.Tile, +tk: B.Tile, +ei: TileAt(ts, i, ti), +ek: TileAt(ts, k, tk), +si: Yes(PF.sm(ti)), +sk: Yes(C.is_span(B.block_of(tk))), +al: Yes(alone(ts, 0n, n, ti, k)), +item: M.Item, +r: Yes(H.raw(item)), +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +e: {C.at_of(a) == i : Nat},
    +rt: Yes(C.route(a <> xs, False{}, ts, item)), +en: Yes(ends_in(C.last(a <> xs), ins, ts, item)), +st: Yes(C.stays(a <> xs, ts, n)),
    +ys: +List<C.Stop>, +c: C.Stop, +e2: {C.at_of(c) == i : Nat}, +rt2: Yes(C.route(c <> ys, True{}, ts, M.Silicon{})), +en2: Yes(ends_out(C.last(c <> ys), os, ts)), +st2: Yes(C.stays(c <> ys, ts, n))) -> Ends(ts, ins, os, i, item):
  match xs:
    case Nil{}:
      Inl{(a, (e, en))}
    case Con{+b, +rest}:
      Inr{out_bridge(ys, c, ts, n, i, k, ti, tk, ei, ek, si, sk, al, way_m(ts, n, i, k, ti, tk, ei, ek, si, sk, al, item, r, a, b, rest, stay_tail(a, b <> rest, ts, n, st), e, moves(ts, item, b, a, Pl.and_l(C.step(ts, item, b, a), C.route(b <> rest, False{}, ts, item), rt))),
        os, e2, rt2, en2, st2)}

# ---- The blocks around a smelter with one free cell ----

def or_not(a: Bool, -b: Bool, h: Yes(a || b), n: Yes(Bool.not(a))) -> Yes(b):
  match a:
    case True{}:
      Empty.absurd(Yes(b), A.false_true(n))
    case False{}:
      h

# A block of the list is the print's, or a bridge among those outside.
def own_or(+us: +List<B.Tile>, +ou: +List<B.Tile>, +m: Nat, +q: B.Tile, +e: TileAt(PF.plus(us, ou), m, q), +h: Yes(inside(m, List.length(&2, B.Tile, us), q)), d: Yes(Nat.is_lt(m, List.length(&2, B.Tile, us))) | Yes(Bool.not(Nat.is_lt(m, List.length(&2, B.Tile, us))))) ->
    TileAt(us, m, q) | (Yes(C.is_span(B.block_of(q))) & (&j: Nat -> TileAt(ou, j, q))):
  match d:
    case Inl{z}:
      Inl{Equal.trans(Maybe<&2, B.Tile>, List.get(&2, B.Tile, us, m), List.get(&2, B.Tile, PF.plus(us, ou), m), Some{q}, Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, PF.plus(us, ou), m), List.get(&2, B.Tile, us, m), len_add(us, ou, m, z)), e)}
    case Inr{+z}:
      Inr{(or_not(Nat.is_lt(m, List.length(&2, B.Tile, us)), C.is_span(B.block_of(q)), h, z), len_past(us, ou, m, q, z, e))}

def beside_of(+p: B.Tile, +q: B.Tile, h: Yes(meets(p, q))) -> Beside(p, q):
  S.either(touched(B.touching(p, q)), touched(B.touching(q, p)), Beside(p, q), h, +z => touch_to(p, q, z), +z => touch_from(p, q, z))

def meets_swap(+p: B.Tile, +q: B.Tile, h: Yes(meets(p, q))) -> Yes(meets(q, p)):
  S.either(touched(B.touching(p, q)), touched(B.touching(q, p)), Yes(meets(q, p)), h, z => meets_r(q, p, z), z => meets_l(q, p, z))

# One that touches a block of the print is the print's.
def outer_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +h: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), h, t), +q: B.Tile, +w: Yes(meets(t, q)),
    z: Yes(C.is_span(B.block_of(q))) & (&j: Nat -> TileAt(PF.outer(ins, os, B.shift(tiles)), j, q))) -> Empty:
  (+s, y) = z
  (+j, f) = y
  apart_far(tiles, h, t, e, q, s, far_get(PF.outer(ins, os, B.shift(tiles)), j, q, B.bounds(tiles), f, outer_far(tiles, ins, os, B.bounds(tiles), ok)), beside_of(t, q, w))

def inner_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +h: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), h, t), +m: Nat, +q: B.Tile, +w: Yes(meets(t, q)),
    o: TileAt(B.shift(tiles), m, q) | (Yes(C.is_span(B.block_of(q))) & (&j: Nat -> TileAt(PF.outer(ins, os, B.shift(tiles)), j, q)))) -> TileAt(B.shift(tiles), m, q):
  match o:
    case Inl{z}:
      z
    case Inr{z}:
      Empty.absurd(TileAt(B.shift(tiles), m, q), outer_no(tiles, ins, os, ok, h, t, e, q, w, z))

def inner(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +h: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), h, t), +m: Nat, +q: B.Tile, +w: Yes(meets(t, q)),
    +f: TileAt(PF.ground(tiles, ins, os), m, q), +y: Yes(inside(m, List.length(&2, B.Tile, B.shift(tiles)), q))) -> TileAt(B.shift(tiles), m, q):
  inner_go(tiles, ins, os, ok, h, t, e, m, q, w, own_or(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), m, q, f, y, Pl.decide(Nat.is_lt(m, List.length(&2, B.Tile, B.shift(tiles))))))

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

def one_cell(+c: S.Cell, +d: S.Cell, h: Yes(S.has([c], d))) -> {c == d : S.Cell}:
  S.either(S.same(c, d), False{}, {c == d : S.Cell}, h, +z => S.same_eq(c, d, z), z => Empty.absurd({c == d : S.Cell}, A.false_true(z)))

def not_plain_sm(+q: B.Tile, +h: Yes(Bool.not(plain(q)))) -> Yes(Bool.not(PF.sm(q))):
  Pl.not_i(PF.sm(q), z => Pl.not_yes(plain(q), h, PF.or_l(PF.sm(q), PF.nd(q), z)))

def not_plain_nd(+q: B.Tile, +h: Yes(Bool.not(plain(q)))) -> Yes(Bool.not(PF.nd(q))):
  Pl.not_i(PF.nd(q), z => Pl.not_yes(plain(q), h, PF.or_r(PF.sm(q), PF.nd(q), z)))

# A free cell of the ring is the one cell.
def ring_one(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +p: Nat, +q: Nat, +e: Yes(edge(Nat.add(S.base_x(tiles), g), Nat.add(S.base_y(tiles), l), 2n, Nat.add(S.base_x(tiles), p), Nat.add(S.base_y(tiles), q))), +f: Yes(S.free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, S.Cell{p, q}))) ->
    {S.Cell{cx, cy} == S.Cell{p, q} : S.Cell}:
  one_cell(S.Cell{cx, cy}, S.Cell{p, q}, (%fr : Yes(S.has(_, S.Cell{p, q}))
    free_has(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, S.Cell{p, q}, in_ring(S.base_x(tiles), S.base_y(tiles), g, l, p, q, e), f)))

def covers_cell(+tiles: +List<B.Tile>, +t: B.Tile, c: S.Cell) -> Bool:
  match c:
    case S.Cell{x, y}:
      B.covers(t, Nat.add(S.base_x(tiles), x), Nat.add(S.base_y(tiles), y))

# The corner of ti as numbers.
def edge_at(t: B.Tile, +p: Nat, +q: Nat, +g: Nat, +l: Nat, +u: Nat, +w: Nat, +k: Yes(S.corner(t, p, q, S.Cell{g, l})), h: Yes(edge_of(t, u, w))) -> Yes(edge(Nat.add(p, g), Nat.add(q, l), 2n, u, w)):
  match t:
    case B.Tile{+b, +x, +y, r, s, o, ls}:
      +e = {Pl.and_r(PF.smelts(b), Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)), k) : Yes(Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)))}
      %PF.same_nat(x, Nat.add(p, g), Pl.and_l(Nat.is_eq(x, Nat.add(p, g)), Nat.is_eq(y, Nat.add(q, l)), e)) : Yes(edge(_, Nat.add(q, l), 2n, u, w))
      %PF.same_nat(y, Nat.add(q, l), Pl.and_r(Nat.is_eq(x, Nat.add(p, g)), Nat.is_eq(y, Nat.add(q, l)), e)) : Yes(edge(x, _, 2n, u, w))
      %sm_two(b, Pl.and_l(PF.smelts(b), Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)), k)) : Yes(edge(x, y, _, u, w))
      h

def on_cell2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +q: B.Tile, +u: Nat, +w: Nat, +c: Yes(B.covers(q, u, w)), +e: Yes(edge(Nat.add(S.base_x(tiles), g), Nat.add(S.base_y(tiles), l), 2n, u, w)), h: Stand(tiles, v, u, w)) -> Yes(covers_cell(tiles, q, S.Cell{cx, cy})):
  (+x, h1) = h
  (+y, h2) = h1
  (+ex, h3) = h2
  (+ey, f) = h3
  %Equal.sym(S.Cell, S.Cell{cx, cy}, S.Cell{x, y}, ring_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, x, y, (%ex : Yes(edge(Nat.add(S.base_x(tiles), g), Nat.add(S.base_y(tiles), l), 2n, _, Nat.add(S.base_y(tiles), y))) %ey : Yes(edge(Nat.add(S.base_x(tiles), g), Nat.add(S.base_y(tiles), l), 2n, u, _)) e), f)) : Yes(covers_cell(tiles, q, _))
  (%ex : Yes(B.covers(q, _, Nat.add(S.base_y(tiles), y))) %ey : Yes(B.covers(q, u, _)) c)

def on_cell1(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +m: Nat, +q: B.Tile, +eq: TileAt(B.shift(tiles), m, q), +n: Yes(Bool.not(plain(q))), h: Beside(q, ti)) -> Yes(covers_cell(tiles, q, S.Cell{cx, cy})):
  (+u, h1) = h
  (+w, h2) = h1
  (+c, e) = h2
  on_cell2(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, q, u, w, c, edge_at(ti, S.base_x(tiles), S.base_y(tiles), g, l, u, w, kc, e),
    stand(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), v, nv, m, q, eq, not_plain_sm(q, n), not_plain_nd(q, n), u, w, c))

# What touches i and is no smelter and no node stands on its free cell.
def on_cell(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +m: Nat, +q: B.Tile, +f: TileAt(PF.ground(tiles, ins, os), m, q), +y: Yes(inside(m, List.length(&2, B.Tile, B.shift(tiles)), q)), +w: Yes(meets(q, ti)), +n: Yes(Bool.not(plain(q)))) -> Yes(covers_cell(tiles, q, S.Cell{cx, cy})):
  on_cell1(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, m, q, inner(tiles, ins, os, ok, i, ti, ei, m, q, meets_swap(q, ti, w), f, y), n, beside_of(q, ti, w))

# No free cell lies around the one cell.
def none_free(+cs: +List<S.Cell>, +c: S.Cell, h: Yes(S.has(cs, c)), n: Yes(Bool.not(S.some(cs)))) -> Empty:
  match cs:
    case Nil{}:
      A.false_true(h)
    case Con{x, r}:
      A.false_true(n)

def around_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +p: Nat, +q: Nat, +e: Yes(edge(Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), 1n, Nat.add(S.base_x(tiles), p), Nat.add(S.base_y(tiles), q))), +f: Yes(S.free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, S.Cell{p, q}))) -> Empty:
  none_free(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{p, q},
    free_has(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, S.Cell{p, q}, in_around(S.base_x(tiles), S.base_y(tiles), cx, cy, p, q, e), f), no)

# So no block stands beside that cell but smelters and the node.
def lone2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +u: Nat, +w: Nat, +e: Yes(edge(Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), 1n, u, w)), h: Stand(tiles, v, u, w)) -> Empty:
  (+x, h1) = h
  (+y, h2) = h1
  (+ex, h3) = h2
  (+ey, f) = h3
  around_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, x, y, (%ex : Yes(edge(Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), 1n, _, Nat.add(S.base_y(tiles), y))) %ey : Yes(edge(Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), 1n, u, _)) e), f)

def lone(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +m: Nat, +q: B.Tile, +eq: TileAt(B.shift(tiles), m, q), +n: Yes(Bool.not(plain(q))), +u: Nat, +w: Nat, +c: Yes(B.covers(q, u, w)), +e: Yes(edge(Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), 1n, u, w))) -> Empty:
  lone2(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, u, w, e, stand(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), v, nv, m, q, eq, not_plain_sm(q, n), not_plain_nd(q, n), u, w, c))

# ---- The block on the one cell ----

def next_edge(+x: Nat, +y: Nat) -> Yes(edge(x, y, 1n, 1n+x, y)):
  PF.or_l((Nat.is_eq(2n+x, x) || Nat.is_eq(1n+x, Nat.add(x, 1n))) && M.inside(y, y, 1n), (Nat.is_eq(1n+y, y) || Nat.is_eq(y, Nat.add(y, 1n))) && M.inside(1n+x, x, 1n),
    Pl.and_i(Nat.is_eq(2n+x, x) || Nat.is_eq(1n+x, Nat.add(x, 1n)), M.inside(y, y, 1n),
      PF.or_r(Nat.is_eq(2n+x, x), Nat.is_eq(1n+x, Nat.add(x, 1n)), (%Equal.sym(Nat, Nat.add(x, 1n), 1n+x, PF.add_one(x)) : Yes(Nat.is_eq(1n+x, _)) C.nat_same(1n+x))), self_in(y, 1n, {==})))

def back_edge(+x: Nat, +y: Nat) -> Yes(edge(1n+x, y, 1n, x, y)):
  PF.or_l((Nat.is_eq(1n+x, 1n+x) || Nat.is_eq(x, Nat.add(1n+x, 1n))) && M.inside(y, y, 1n), (Nat.is_eq(1n+y, y) || Nat.is_eq(y, Nat.add(y, 1n))) && M.inside(x, 1n+x, 1n),
    Pl.and_i(Nat.is_eq(1n+x, 1n+x) || Nat.is_eq(x, Nat.add(1n+x, 1n)), M.inside(y, y, 1n), PF.or_l(Nat.is_eq(1n+x, 1n+x), Nat.is_eq(x, Nat.add(1n+x, 1n)), C.nat_same(1n+x)), self_in(y, 1n, {==})))

# In a block two tiles wide each tile has another beside it.
def Twin(-x: Nat, -n: Nat, -u: Nat) -> Type:
  Yes(M.inside(2n+u, x, n)) | Yes(M.inside(u, x, n))

def twin(+x: Nat, +n: Nat, +u: Nat, +w: Yes(Nat.is_le(2n, n)), +h: Yes(M.inside(1n+u, x, n)), d: Yes(Nat.is_lt(2n+u, Nat.add(x, n))) | Yes(Nat.is_le(Nat.add(x, n), 2n+u))) -> Twin(x, n, u):
  match d:
    case Inl{z}:
      Inl{Pl.and_i(Nat.is_le(x, 2n+u), Nat.is_lt(2n+u, Nat.add(x, n)), A.le_trans(x, 1n+u, 2n+u, Pl.and_l(Nat.is_le(x, 1n+u), Nat.is_lt(1n+u, Nat.add(x, n)), h), A.le_succ(1n+u)), z)}
    case Inr{+z}:
      Inr{Pl.and_i(Nat.is_le(x, u), Nat.is_lt(u, Nat.add(x, n)),
        A.le_trans(2n+x, Nat.add(x, n), 2n+u, (%A.add_comm(x, 2n) : Yes(Nat.is_le(_, Nat.add(x, n))) A.add_le_add(x, x, 2n, n, A.le_refl(x), w)), z),
        A.lt_trans(u, 1n+u, Nat.add(x, n), A.lt_succ(u), Pl.and_r(Nat.is_le(x, 1n+u), Nat.is_lt(1n+u, Nat.add(x, n)), h)))}

def wide_no2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +m: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +eq: TileAt(B.shift(tiles), m, B.Tile{b, x, y, r, it, to, ls}), +n: Yes(Bool.not(plain(B.Tile{b, x, y, r, it, to, ls}))),
    +u: Nat, +ux: {1n+u == Nat.add(S.base_x(tiles), cx) : Nat}, +iy: Yes(M.inside(Nat.add(S.base_y(tiles), cy), y, B.size(b))), t: Twin(x, B.size(b), u)) -> Empty:
  match t:
    case Inl{z}:
      lone(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, m, B.Tile{b, x, y, r, it, to, ls}, eq, n, 2n+u, Nat.add(S.base_y(tiles), cy), Pl.and_i(M.inside(2n+u, x, B.size(b)), M.inside(Nat.add(S.base_y(tiles), cy), y, B.size(b)), z, iy), (%ux : Yes(edge(_, Nat.add(S.base_y(tiles), cy), 1n, 2n+u, Nat.add(S.base_y(tiles), cy))) next_edge(1n+u, Nat.add(S.base_y(tiles), cy))))
    case Inr{z}:
      lone(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, m, B.Tile{b, x, y, r, it, to, ls}, eq, n, u, Nat.add(S.base_y(tiles), cy), Pl.and_i(M.inside(u, x, B.size(b)), M.inside(Nat.add(S.base_y(tiles), cy), y, B.size(b)), z, iy), (%ux : Yes(edge(_, Nat.add(S.base_y(tiles), cy), 1n, u, Nat.add(S.base_y(tiles), cy))) back_edge(u, Nat.add(S.base_y(tiles), cy))))

def wide_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +m: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +eq: TileAt(B.shift(tiles), m, B.Tile{b, x, y, r, it, to, ls}), +n: Yes(Bool.not(plain(B.Tile{b, x, y, r, it, to, ls}))),
    +c: Yes(covers_cell(tiles, B.Tile{b, x, y, r, it, to, ls}, S.Cell{cx, cy})), +w: Yes(Nat.is_le(2n, B.size(b)))) -> Empty:
  +u = {2n+Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx) : Nat}
  +ix = {M.inside(1n+u, x, B.size(b)) : Bool}
  +iy = {M.inside(Nat.add(S.base_y(tiles), cy), y, B.size(b)) : Bool}
  wide_no2(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, m, b, x, y, r, it, to, ls, eq, n, u, {==}, Pl.and_r(ix, iy, c), twin(x, B.size(b), u, w, Pl.and_l(ix, iy, c), A.lt_or_ge(2n+u, Nat.add(x, B.size(b)))))

def size_one(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +m: Nat, b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +eq: TileAt(B.shift(tiles), m, B.Tile{b, x, y, r, it, to, ls}), +n: Yes(Bool.not(plain(B.Tile{b, x, y, r, it, to, ls}))),
    +c: Yes(covers_cell(tiles, B.Tile{b, x, y, r, it, to, ls}, S.Cell{cx, cy}))) -> {B.size(b) == 1n : Nat}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.size(B.Smelter{}) == 1n : Nat}, A.false_true(n))
    case B.Node{}:
      Empty.absurd({B.size(B.Node{}) == 1n : Nat}, A.false_true(n))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      Empty.absurd({B.size(B.Distributor{}) == 1n : Nat}, wide_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, m, B.Distributor{}, x, y, r, it, to, ls, eq, n, c, {==}))
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == 1n : Nat}, wide_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, m, B.Driver{}, x, y, r, it, to, ls, eq, n, c, {==}))
    case B.Void{}:
      {==}

# The block stands on the cell and nowhere else.
def edge_one(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +m: Nat, t: B.Tile, +eq: TileAt(B.shift(tiles), m, t), +n: Yes(Bool.not(plain(t))), +c: Yes(covers_cell(tiles, t, S.Cell{cx, cy})), +u: Nat, +w: Nat, h: Yes(edge_of(t, u, w))) -> Yes(edge(Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), 1n, u, w)):
  match t:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      +o = {size_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, m, b, x, y, r, it, to, ls, eq, n, c) : {B.size(b) == 1n : Nat}}
      +d = {(%o : Yes(M.inside(Nat.add(S.base_x(tiles), cx), x, _) && M.inside(Nat.add(S.base_y(tiles), cy), y, _)) c) : Yes(M.inside(Nat.add(S.base_x(tiles), cx), x, 1n) && M.inside(Nat.add(S.base_y(tiles), cy), y, 1n))}
      %Equal.sym(Nat, Nat.add(S.base_x(tiles), cx), x, one_of(Nat.add(S.base_x(tiles), cx), x, Pl.and_l(M.inside(Nat.add(S.base_x(tiles), cx), x, 1n), M.inside(Nat.add(S.base_y(tiles), cy), y, 1n), d))) : Yes(edge(_, Nat.add(S.base_y(tiles), cy), 1n, u, w))
      %Equal.sym(Nat, Nat.add(S.base_y(tiles), cy), y, one_of(Nat.add(S.base_y(tiles), cy), y, Pl.and_r(M.inside(Nat.add(S.base_x(tiles), cx), x, 1n), M.inside(Nat.add(S.base_y(tiles), cy), y, 1n), d))) : Yes(edge(x, _, 1n, u, w))
      %o : Yes(edge(x, y, _, u, w))
      h

def head_tile(+j: Nat, +q: B.Tile, +r: +List<B.Tile>, +ts: +List<B.Tile>, +e: {H.skip(j, ts) == q <> r : +List<B.Tile>}) -> TileAt(ts, j, q):
  Equal.trans(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, j), H.head_of(H.skip(j, ts)), Some{q}, H.skip_head(j, ts), Equal.cong(+List<B.Tile>, Maybe<&2, B.Tile>, H.head_of, H.skip(j, ts), q <> r, e))

def tail_tiles(+j: Nat, +q: B.Tile, +r: +List<B.Tile>, +ts: +List<B.Tile>, +e: {H.skip(j, ts) == q <> r : +List<B.Tile>}) -> {H.skip(1n+j, ts) == r : +List<B.Tile>}:
  Equal.trans(+List<B.Tile>, H.skip(1n+j, ts), H.tail_of(H.skip(j, ts)), r, H.skip_tail(j, ts), Equal.cong(+List<B.Tile>, +List<B.Tile>, H.tail_of, H.skip(j, ts), q <> r, e))

def imp_or(+a: Bool, +b: Bool, f: Yes(a) -> Yes(b), d: Yes(a) | Yes(Bool.not(a))) -> Yes(Bool.not(a) || b):
  match d:
    case Inl{+z}:
      PF.or_r(Bool.not(a), b, f(z))
    case Inr{z}:
      PF.or_l(Bool.not(a), b, z)

def cover_xy(+tiles: +List<B.Tile>, +cx: Nat, +cy: Nat, -t: B.Tile, h: Yes(covers_cell(tiles, t, S.Cell{cx, cy}))) -> Yes(B.covers(t, Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy))):
  h

def alone_two(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +j: Nat, +q: B.Tile, +f: TileAt(PF.ground(tiles, ins, os), j, q), +y: Yes(inside(j, List.length(&2, B.Tile, B.shift(tiles)), q)), +w: Yes(meets(q, ti)), d: Yes(plain(q)) | Yes(Bool.not(plain(q)))) -> Yes(plain(q) || Nat.is_eq(j, k)):
  match d:
    case Inl{z}:
      PF.or_l(plain(q), Nat.is_eq(j, k), z)
    case Inr{+n}:
      PF.or_r(plain(q), Nat.is_eq(j, k), (%one_index(B.shift(tiles), j, k, q, tk, Nat.add(S.base_x(tiles), cx), Nat.add(S.base_y(tiles), cy), PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), inner(tiles, ins, os, ok, i, ti, ei, j, q, meets_swap(q, ti, w), f, y), ek,
        on_cell(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, j, q, f, y, w, n), ck) : Yes(Nat.is_eq(j, _)) C.nat_same(j)))

def alone_all(qs: +List<B.Tile>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +j: Nat, +e: {H.skip(j, PF.ground(tiles, ins, os)) == qs : +List<B.Tile>}) -> Yes(alone(qs, j, List.length(&2, B.Tile, B.shift(tiles)), ti, k)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +n = {List.length(&2, B.Tile, B.shift(tiles)) : Nat}
      Pl.and_i(Bool.not(inside(j, n, q) && meets(q, ti)) || (plain(q) || Nat.is_eq(j, k)), alone(r, 1n+j, n, ti, k),
        imp_or(inside(j, n, q) && meets(q, ti), plain(q) || Nat.is_eq(j, k), +z => alone_two(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, j, q, head_tile(j, q, r, PF.ground(tiles, ins, os), e),
          Pl.and_l(inside(j, n, q), meets(q, ti), z), Pl.and_r(inside(j, n, q), meets(q, ti), z), Pl.decide(plain(q))), Pl.decide(inside(j, n, q) && meets(q, ti))),
        alone_all(r, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 1n+j, tail_tiles(j, q, r, PF.ground(tiles, ins, os), e)))

def hush_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +j: Nat, +q: B.Tile, +eq: TileAt(B.shift(tiles), j, q), +n: Yes(Bool.not(plain(q))), h: Beside(q, tk)) -> Empty:
  (+u, h1) = h
  (+w, h2) = h1
  (+c, e) = h2
  lone(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, j, q, eq, n, u, w, c, edge_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, u, w, e))

def hush_two(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +j: Nat, +q: B.Tile, +f: TileAt(PF.ground(tiles, ins, os), j, q), +y: Yes(inside(j, List.length(&2, B.Tile, B.shift(tiles)), q)), +w: Yes(meets(q, tk)), d: Yes(plain(q)) | Yes(Bool.not(plain(q)))) -> Yes(plain(q)):
  match d:
    case Inl{z}:
      z
    case Inr{+n}:
      Empty.absurd(Yes(plain(q)), hush_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, j, q, inner(tiles, ins, os, ok, k, tk, ek, j, q, meets_swap(q, tk, w), f, y), n, beside_of(q, tk, w)))

def hush_all(qs: +List<B.Tile>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +j: Nat, +e: {H.skip(j, PF.ground(tiles, ins, os)) == qs : +List<B.Tile>}) -> Yes(hush(qs, j, List.length(&2, B.Tile, B.shift(tiles)), tk)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +n = {List.length(&2, B.Tile, B.shift(tiles)) : Nat}
      Pl.and_i(Bool.not(inside(j, n, q) && meets(q, tk)) || plain(q), hush(r, 1n+j, n, tk),
        imp_or(inside(j, n, q) && meets(q, tk), plain(q), +z => hush_two(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, j, q, head_tile(j, q, r, PF.ground(tiles, ins, os), e),
          Pl.and_l(inside(j, n, q), meets(q, tk), z), Pl.and_r(inside(j, n, q), meets(q, tk), z), Pl.decide(plain(q))), Pl.decide(inside(j, n, q) && meets(q, tk))),
        hush_all(r, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 1n+j, tail_tiles(j, q, r, PF.ground(tiles, ins, os), e)))

# ---- Ports ----

def Covered(s: Maybe<&2, B.Spot>, +x: Nat, +y: Nat) -> Type:
  match s:
    case None{}:
      Unit
    case Some{B.Spot{k, t}}:
      Yes(B.covers(t, x, y))

def covered_hit(b: Bool, -k: Nat, -t: B.Tile, -x: Nat, -y: Nat, -f: Unit -> Maybe<&2, B.Spot>, e: {B.covers(t, x, y) == b : Bool}, r: Covered(f(Unit{}), x, y)) -> Covered(B.hit(b, k, t, f), x, y):
  match b:
    case True{}:
      e
    case False{}:
      r

def find_covers(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) -> Covered(B.find(ts, k, x, y), x, y):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+t, +r}:
      covered_hit(B.covers(t, x, y), k, t, x, y, u => B.find(r, 1n+k, x, y), {==}, find_covers(r, 1n+k, x, y))

# A port on the block t: its place, which is no smelter's, and that it is counted there.
def Port(-tiles: +List<B.Tile>, -t: B.Tile, -many: Nat -> Nat -> Nat) -> Type:
  &x: Nat -> (&y: Nat -> (Yes(B.covers(t, 4n+x, 4n+y)) & (Yes(S.off_k(tiles, False{}, x, y)) & Yes(Nat.is_le(1n, many(x)(y))))))

def port_more(-tiles: +List<B.Tile>, -t: B.Tile, -many: Nat -> Nat -> Nat, -more: Nat -> Nat -> Nat, f: @x:Nat -> @y:Nat -> Yes(Nat.is_le(1n, many(x)(y))) -> Yes(Nat.is_le(1n, more(x)(y))), h: Port(tiles, t, many)) -> Port(tiles, t, more):
  (+x, h1) = h
  (+y, h2) = h1
  (c, h3) = h2
  (o, m) = h3
  (x, (y, (c, (o, f(x, y, m)))))

def arrive_at(b: B.Block, +k: Nat, -d: Game.Rot, -n: Nat) -> {C.at_of(C.arrive(b, k, d, n)) == k : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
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

def stop_at(-x: Nat, a: C.Stop, b: C.Stop, e: {C.at_of(a) == x : Nat}, +h: Yes(C.same_stop(a, b))) -> {C.at_of(b) == x : Nat}:
  match a b:
    case C.Stop{+i, d, n} C.Stop{+j, +f, m}:
      Equal.trans(Nat, j, i, x, Equal.sym(Nat, i, j, PF.same_nat(i, j, Pl.and_l(Nat.is_eq(i, j), P.same_rot(d, f) && Nat.is_eq(n, m), h))), e)

def spot_in(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +dir: Game.Rot, +item: M.Item, +a: C.Stop, +t: B.Tile, +e: TileAt(ts, C.at_of(a), t), -x: Nat, -y: Nat, +sp: C.Spotted(ts, s), c: Covered(s, x, y), h: Yes(C.let_in(s, ts, dir, item, a))) -> Yes(B.covers(t, x, y)):
  match s:
    case None{}:
      Empty.absurd(Yes(B.covers(t, x, y)), A.false_true(h))
    case Some{B.Spot{+k, +u}}:
      +g = {Pl.and_l(C.same_stop(C.arrive(B.block_of(u), k, dir, 0n), a), C.is_span(B.block_of(u)) || C.takes(u, ts, dir, True{}, item), h) : Yes(C.same_stop(C.arrive(B.block_of(u), k, dir, 0n), a))}
      %tile_uniq(ts, k, u, t, sp, (%stop_at(k, C.arrive(B.block_of(u), k, dir, 0n), a, arrive_at(B.block_of(u), k, dir, 0n), g) : TileAt(ts, _, t) e)) : Yes(B.covers(_, x, y))
      c

def spot_out(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +dir: Game.Rot, a: C.Stop, +t: B.Tile, +e: TileAt(ts, C.at_of(a), t), -x: Nat, -y: Nat, +sp: C.Spotted(ts, s), c: Covered(s, x, y), h: Yes(C.let_out(s, ts, dir, a))) -> Yes(B.covers(t, x, y)):
  match s a:
    case None{} C.Stop{i, in, n}:
      Empty.absurd(Yes(B.covers(t, x, y)), A.false_true(h))
    case Some{B.Spot{+k, +u}} C.Stop{+i, +in, +n}:
      %tile_is(ts, k, i, t, u, PF.same_nat(k, i, Pl.and_l(Nat.is_eq(k, i), C.gives(u, ts, k, in, dir, M.Silicon{}), h)), sp, e) : Yes(B.covers(_, x, y))
      c

def place_self(+x: Nat, +y: Nat) -> Yes(S.at_place(x, y, x, y)):
  Pl.and_i(Nat.is_eq(x, x), Nat.is_eq(y, y), C.nat_same(x), C.nat_same(y))

def in_port(ps: +List<P.Inlet>, +tiles: +List<B.Tile>, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +t: B.Tile, +e: TileAt(ts, C.at_of(a), t), +ok: Yes(B.inlets_ok(ps, tiles, B.bounds(tiles))), h: Yes(C.enters(ps, ts, item, a))) ->
    Port(tiles, t, x => y => S.item_at(ps, item, x, y)):
  match ps:
    case Nil{}:
      Empty.absurd(Port(tiles, t, x => y => 0n), A.false_true(h))
    case Con{P.Inlet{+x, +y, +d, +i, +q}, +r}:
      +s = {B.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, B.Spot>}
      +g = {B.inlet_at(B.find(tiles, 0n, x, y), B.bounds(tiles), x, y, d, i, q) : Bool}
      S.either(M.same_item(i, item) && C.let_in(s, ts, B.back(d), item, a), C.enters(r, ts, item, a), Port(tiles, t, u => w => S.item_at(P.Inlet{x, y, d, i, q} <> r, item, u, w)), h,
        +z => (x, (y, (spot_in(s, ts, B.back(d), item, a, t, e, 4n+x, 4n+y, C.spotted(ts, 0n, ts, 4n+x, 4n+y, {==}), find_covers(ts, 0n, 4n+x, 4n+y), Pl.and_r(M.same_item(i, item), C.let_in(s, ts, B.back(d), item, a), z)),
          (S.spot_off(tiles, 0n, False{}, x, y, S.in_spot(B.find(tiles, 0n, x, y), B.bounds(tiles), x, y, d, i, q, Pl.and_l(g, B.inlets_ok(r, tiles, B.bounds(tiles)), ok))),
            PF.le_sum(PF.bit(M.same_item(i, item) && S.at_place(x, y, x, y)), S.item_at(r, item, x, y), 1n, Inl{PF.bit_i(M.same_item(i, item) && S.at_place(x, y, x, y),
              Pl.and_i(M.same_item(i, item), S.at_place(x, y, x, y), Pl.and_l(M.same_item(i, item), C.let_in(s, ts, B.back(d), item, a), z), place_self(x, y)))}))))),
        z => port_more(tiles, t, u => w => S.item_at(r, item, u, w), u => w => S.item_at(P.Inlet{x, y, d, i, q} <> r, item, u, w), +u => +w => m => PF.le_sum(PF.bit(M.same_item(i, item) && S.at_place(x, y, u, w)), S.item_at(r, item, u, w), 1n, Inr{m}),
          in_port(r, tiles, ts, item, a, t, e, Pl.and_r(g, B.inlets_ok(r, tiles, B.bounds(tiles)), ok), z)))

def out_port(ps: +List<P.Outlet>, +tiles: +List<B.Tile>, +ts: +List<B.Tile>, +a: C.Stop, +t: B.Tile, +e: TileAt(ts, C.at_of(a), t), +ok: Yes(B.outlets_ok(ps, tiles, B.bounds(tiles))), h: Yes(C.leaves(ps, ts, a))) ->
    Port(tiles, t, x => y => S.outs_at(ps, x, y)):
  match ps:
    case Nil{}:
      Empty.absurd(Port(tiles, t, x => y => 0n), A.false_true(h))
    case Con{P.Outlet{+x, +y, +d}, +r}:
      +s = {B.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, B.Spot>}
      +g = {B.outlet_at(B.find(tiles, 0n, x, y), B.bounds(tiles), x, y, d) : Bool}
      S.either(C.let_out(s, ts, d, a), C.leaves(r, ts, a), Port(tiles, t, u => w => S.outs_at(P.Outlet{x, y, d} <> r, u, w)), h,
        z => (x, (y, (spot_out(s, ts, d, a, t, e, 4n+x, 4n+y, C.spotted(ts, 0n, ts, 4n+x, 4n+y, {==}), find_covers(ts, 0n, 4n+x, 4n+y), z),
          (S.spot_off(tiles, 0n, False{}, x, y, S.out_spot(B.find(tiles, 0n, x, y), B.bounds(tiles), x, y, d, Pl.and_l(g, B.outlets_ok(r, tiles, B.bounds(tiles)), ok))),
            PF.le_sum(PF.bit(S.at_place(x, y, x, y)), S.outs_at(r, x, y), 1n, Inl{PF.bit_i(S.at_place(x, y, x, y), place_self(x, y))}))))),
        z => port_more(tiles, t, u => w => S.outs_at(r, u, w), u => w => S.outs_at(P.Outlet{x, y, d} <> r, u, w), +u => +w => m => PF.le_sum(PF.bit(S.at_place(x, y, u, w)), S.outs_at(r, u, w), 1n, Inr{m}), out_port(r, tiles, ts, a, t, e, Pl.and_r(g, B.outlets_ok(r, tiles, B.bounds(tiles)), ok), z)))

# No port is on a smelter.
def port_sm(+tiles: +List<B.Tile>, +a: Yes(B.apart(B.shift(tiles))), +i: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), i, t), +s: Yes(PF.sm(t)), -many: Nat -> Nat -> Nat, h: Port(tiles, t, many)) -> Empty:
  (+x, h1) = h
  (+y, h2) = h1
  (+c, h3) = h2
  (o, m) = h3
  S.one_kind(B.shift(tiles), False{}, 4n+x, 4n+y, a, on_get(B.shift(tiles), i, t, False{}, 4n+x, 4n+y, e, s, c),
    PF.fro(S.off_k(B.shift(tiles), False{}, 4n+x, 4n+y), S.off_k(tiles, False{}, x, y), S.off_shift(tiles, False{}, x, y), o))

# The block on the one cell covers no other place.
def at_one(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +m: Nat, t: B.Tile, +eq: TileAt(B.shift(tiles), m, t), +n: Yes(Bool.not(plain(t))), +c: Yes(covers_cell(tiles, t, S.Cell{cx, cy})), +u: Nat, +w: Nat, +h: Yes(B.covers(t, u, w))) -> {u == Nat.add(S.base_x(tiles), cx) : Nat} & {w == Nat.add(S.base_y(tiles), cy) : Nat}:
  match t:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      +o = {size_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, m, b, x, y, r, it, to, ls, eq, n, c) : {B.size(b) == 1n : Nat}}
      +d = {(%o : Yes(M.inside(Nat.add(S.base_x(tiles), cx), x, _) && M.inside(Nat.add(S.base_y(tiles), cy), y, _)) c) : Yes(M.inside(Nat.add(S.base_x(tiles), cx), x, 1n) && M.inside(Nat.add(S.base_y(tiles), cy), y, 1n))}
      +f = {(%o : Yes(M.inside(u, x, _) && M.inside(w, y, _)) h) : Yes(M.inside(u, x, 1n) && M.inside(w, y, 1n))}
      (Equal.trans(Nat, u, x, Nat.add(S.base_x(tiles), cx), one_of(u, x, Pl.and_l(M.inside(u, x, 1n), M.inside(w, y, 1n), f)), Equal.sym(Nat, Nat.add(S.base_x(tiles), cx), x, one_of(Nat.add(S.base_x(tiles), cx), x, Pl.and_l(M.inside(Nat.add(S.base_x(tiles), cx), x, 1n), M.inside(Nat.add(S.base_y(tiles), cy), y, 1n), d)))),
        Equal.trans(Nat, w, y, Nat.add(S.base_y(tiles), cy), one_of(w, y, Pl.and_r(M.inside(u, x, 1n), M.inside(w, y, 1n), f)), Equal.sym(Nat, Nat.add(S.base_y(tiles), cy), y, one_of(Nat.add(S.base_y(tiles), cy), y, Pl.and_r(M.inside(Nat.add(S.base_x(tiles), cx), x, 1n), M.inside(Nat.add(S.base_y(tiles), cy), y, 1n), d)))))

def less_four(-x: Nat, -z: Nat, e: {4n+x == 3n+z : Nat}) -> {x == A.pred(z) : Nat}:
  Equal.cong(Nat, Nat, m => A.pred(A.pred(A.pred(A.pred(m)))), 4n+x, 3n+z, e)

def port_to(-x: Nat, -y: Nat, +p: Nat, +q: Nat, -many: Nat -> Nat -> Nat, m: Yes(Nat.is_le(1n, many(x)(y))), w: {4n+x == 3n+p : Nat} & {4n+y == 3n+q : Nat}) -> Yes(Nat.is_le(1n, many(A.pred(p))(A.pred(q)))):
  (e, f) = w
  %less_four(x, p, e) : Yes(Nat.is_le(1n, many(_)(A.pred(q))))
  %less_four(y, q, f) : Yes(Nat.is_le(1n, many(x)(_)))
  m

# A port on it counts at that cell.
def port_one(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), -many: Nat -> Nat -> Nat, h: Port(tiles, tk, many)) -> Yes(Nat.is_le(1n, many(A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)))(A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))))):
  (+x, h1) = h
  (+y, h2) = h1
  (+c, h3) = h2
  (o, m) = h3
  port_to(x, y, Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx), Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy), many, m, at_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 4n+x, 4n+y, c))

# ---- What one smelter with one free cell shows ----

def kept_free(b: Bool, +d: S.Cell, +r: +List<S.Cell>, +c: S.Cell, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +e: {S.free(w, h, ss, v, d) == b : Bool}, +y: Yes(S.has(S.keep(b, d, r), c)), f: Yes(S.has(r, c)) -> Yes(S.free(w, h, ss, v, c))) -> Yes(S.free(w, h, ss, v, c)):
  match b:
    case True{}:
      S.either(S.same(d, c), S.has(r, c), Yes(S.free(w, h, ss, v, c)), y, +z => (%S.same_eq(d, c, z) : Yes(S.free(w, h, ss, v, _)) e), f)
    case False{}:
      f(y)

def free_of(cs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, +c: S.Cell, +y: Yes(S.has(S.frees(cs, w, h, ss, v), c))) -> Yes(S.free(w, h, ss, v, c)):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(S.free(w, h, ss, v, c)), A.false_true(y))
    case Con{+b, +r}:
      kept_free(S.free(w, h, ss, v, b), b, S.frees(r, w, h, ss, v), c, w, h, ss, v, {==}, y, +z => free_of(r, w, h, ss, v, c, z))

def corner_covers(t: B.Tile, +p: Nat, +q: Nat, +g: Nat, +l: Nat, +h: Yes(S.corner(t, p, q, S.Cell{g, l}))) -> Yes(B.covers(t, Nat.add(p, g), Nat.add(q, l))):
  match t:
    case B.Tile{+b, +x, +y, r, s, o, ls}:
      +e = {Pl.and_r(PF.smelts(b), Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)), h) : Yes(Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)))}
      %PF.same_nat(x, Nat.add(p, g), Pl.and_l(Nat.is_eq(x, Nat.add(p, g)), Nat.is_eq(y, Nat.add(q, l)), e)) : Yes(M.inside(_, x, B.size(b)) && M.inside(Nat.add(q, l), y, B.size(b)))
      %PF.same_nat(y, Nat.add(q, l), Pl.and_r(Nat.is_eq(x, Nat.add(p, g)), Nat.is_eq(y, Nat.add(q, l)), e)) : Yes(M.inside(x, x, B.size(b)) && M.inside(_, y, B.size(b)))
      %Equal.sym(Nat, B.size(b), 2n, sm_two(b, Pl.and_l(PF.smelts(b), Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)), h))) : Yes(M.inside(x, x, _) && M.inside(y, y, _))
      Pl.and_i(M.inside(x, x, 2n), M.inside(y, y, 2n), self_in(x, 2n, {==}), self_in(y, 2n, {==}))

def beside_put(ts: +List<S.Cell>, +s: S.Cell, +c: S.Cell, +t: S.Cell, +y: Yes(S.has(ts, t)), +n: Yes(Bool.not(S.same(t, s))), +r: Yes(S.has(S.ring(t), c))) -> Yes(beside(ts, s, c)):
  match ts:
    case Nil{}:
      y
    case Con{+b, +m}:
      S.either(S.same(b, t), S.has(m, t), Yes((Bool.not(S.same(b, s)) && S.has(S.ring(b), c)) || beside(m, s, c)), y,
        +z => PF.or_l(Bool.not(S.same(b, s)) && S.has(S.ring(b), c), beside(m, s, c), (%Equal.sym(S.Cell, b, t, S.same_eq(b, t, z)) : Yes(Bool.not(S.same(_, s)) && S.has(S.ring(_), c)) Pl.and_i(Bool.not(S.same(t, s)), S.has(S.ring(t), c), n, r))),
        z => PF.or_r(Bool.not(S.same(b, s)) && S.has(S.ring(b), c), beside(m, s, c), beside_put(m, s, c, t, z, n, r)))

# Two smelters with one corner are one.
def one_corner(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +j: Nat, +t: B.Tile, +ej: TileAt(B.shift(tiles), j, t), +d: S.Cell, +y: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d)), +n: Yes(Bool.not(Nat.is_eq(j, i)))) -> Yes(Bool.not(S.same(d, S.Cell{g, l}))):
  Pl.not_i(S.same(d, S.Cell{g, l}), +z => Pl.not_yes(Nat.is_eq(j, i), n,
    A.is_eq_of_eq(j, i, one_index(B.shift(tiles), j, i, t, ti, Nat.add(S.base_x(tiles), g), Nat.add(S.base_y(tiles), l), PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), ej, ei,
      corner_covers(t, S.base_x(tiles), S.base_y(tiles), g, l, (%S.same_eq(d, S.Cell{g, l}, z) : Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), _)) y)),
      corner_covers(ti, S.base_x(tiles), S.base_y(tiles), g, l, kc)))))

def ring_two(+tiles: +List<B.Tile>, +cx: Nat, +cy: Nat, +t: B.Tile, d: S.Cell, +y: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d)), +u: Nat, +w: Nat, +e: Yes(edge_of(t, u, w)), +eu: {u == Nat.add(S.base_x(tiles), cx) : Nat}, +ew: {w == Nat.add(S.base_y(tiles), cy) : Nat}) -> Yes(S.has(S.ring(d), S.Cell{cx, cy})):
  match d:
    case S.Cell{+p, +q}:
      in_ring(S.base_x(tiles), S.base_y(tiles), p, q, cx, cy,
        (%eu : Yes(edge(Nat.add(S.base_x(tiles), p), Nat.add(S.base_y(tiles), q), 2n, _, Nat.add(S.base_y(tiles), cy))) %ew : Yes(edge(Nat.add(S.base_x(tiles), p), Nat.add(S.base_y(tiles), q), 2n, u, _)) edge_at(t, S.base_x(tiles), S.base_y(tiles), p, q, u, w, y, e)))

def near3(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +j: Nat, +t: B.Tile, +ej: TileAt(B.shift(tiles), j, t), +n: Yes(Bool.not(Nat.is_eq(j, i))), +u: Nat, +w: Nat, +e: Yes(edge_of(t, u, w)), +eu: {u == Nat.add(S.base_x(tiles), cx) : Nat}, +ew: {w == Nat.add(S.base_y(tiles), cy) : Nat},
    +d: S.Cell, +y: Yes(S.has(S.drawing(tiles), d)), +z: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d))) -> Yes(beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})):
  beside_put(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}, d, y, one_corner(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, j, t, ej, d, z, n), ring_two(tiles, cx, cy, t, d, z, u, w, e, eu, ew))

def near2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +j: Nat, +t: B.Tile, +ej: TileAt(B.shift(tiles), j, t), +n: Yes(Bool.not(Nat.is_eq(j, i))), +u: Nat, +w: Nat, +e: Yes(edge_of(t, u, w)), b: {u == Nat.add(S.base_x(tiles), cx) : Nat} & {w == Nat.add(S.base_y(tiles), cy) : Nat},
    d: Cornered(S.drawing(tiles), t, S.base_x(tiles), S.base_y(tiles))) -> Yes(beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})):
  (+eu, ew) = b
  (+x, d1) = d
  (+y, z) = d1
  near3(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, j, t, ej, n, u, w, e, eu, ew, x, y, z)

def near1(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +j: Nat, +t: B.Tile, +ej: TileAt(B.shift(tiles), j, t), +s: Yes(PF.sm(t)), +n: Yes(Bool.not(Nat.is_eq(j, i))), h: Beside(tk, t)) -> Yes(beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})):
  (+u, h1) = h
  (+w, h2) = h1
  (+c, e) = h2
  near2(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, j, t, ej, n, u, w, e, at_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, u, w, c), drawn_tile(tiles, j, t, ej, s))

# Another smelter that touches the block touches its cell.
def near(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), o: Other(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk)) -> Yes(beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})):
  (+j, o1) = o
  (+t, o2) = o1
  (+e, o3) = o2
  (+s, o4) = o3
  (+n, o5) = o4
  (+w, y) = o5
  near1(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, j, t, inner(tiles, ins, os, ok, k, tk, ek, j, t, meets_swap(t, tk, w), e, y), s, n, beside_of(tk, t, meets_swap(t, tk, w)))

# ---- Ports and open sides ----

def sub_zero(l: Nat) -> {Nat.sub(0n, l) == 0n : Nat}:
  match l:
    case 0n:
      {==}
    case 1n+m:
      {==}

def sub_fits(hi: Nat, lo: Nat, +c: Nat, +h: Yes(Nat.is_le(hi, Nat.add(lo, c)))) -> Yes(Nat.is_le(Nat.sub(hi, lo), c)):
  match hi lo:
    case 0n +l:
      %Equal.sym(Nat, Nat.sub(0n, l), 0n, sub_zero(l)) : Yes(Nat.is_le(_, c))
      A.zero_le(c)
    case 1n+m 0n:
      h
    case 1n++m 1n++l:
      sub_fits(m, l, c, h)

def drop_le(l: Nat, -a: Nat, -b: Nat, h: Yes(Nat.is_le(Nat.add(l, a), Nat.add(l, b)))) -> Yes(Nat.is_le(a, b)):
  match l:
    case 0n:
      h
    case 1n+m:
      drop_le(m, a, b, h)

def side_mono(a: Bool, b: Bool, f: Yes(a) -> Yes(b)) -> Yes(Nat.is_le(PF.bit(a), PF.bit(b))):
  match a b:
    case False{} b:
      A.zero_le(PF.bit(b))
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(f({==})))

def up_pred(z: Nat, h: Yes(Nat.is_lt(0n, z))) -> {1n+A.pred(z) == z : Nat}:
  match z:
    case 0n:
      Empty.absurd({1n+A.pred(0n) == 0n : Nat}, A.false_true(h))
    case 1n+m:
      {==}

def far_side(+hi: Nat, +lo: Nat, +c: Nat, +p: Yes(Nat.is_lt(0n, c)), +h: Yes(Nat.is_le(hi, 1n+A.pred(Nat.add(lo, c))))) -> Yes(Nat.is_le(Nat.sub(hi, lo), c)):
  sub_fits(hi, lo, c, (%up_pred(Nat.add(lo, c), A.lt_le_trans(0n, c, Nat.add(lo, c), p, A.le_add_l(lo, c))) : Yes(Nat.is_le(hi, _)) h))

def low_side(+lo: Nat, +c: Nat, +p: Yes(Nat.is_lt(0n, c)), +h: Yes(Nat.is_le(A.pred(Nat.add(lo, c)), lo))) -> Yes(Nat.is_le(c, 1n)):
  +e = {up_pred(Nat.add(lo, c), A.lt_le_trans(0n, c, Nat.add(lo, c), p, A.le_add_l(lo, c))) : {1n+A.pred(Nat.add(lo, c)) == Nat.add(lo, c) : Nat}}
  drop_le(lo, c, 1n, (%Equal.sym(Nat, Nat.add(lo, 1n), 1n+lo, PF.add_one(lo)) : Yes(Nat.is_le(Nat.add(lo, c), _)) %e : Yes(Nat.is_le(_, 1n+lo)) h))

def sides_le(b: B.Bounds, +cx: Nat, +cy: Nat, +px: Yes(Nat.is_lt(0n, cx)), +py: Yes(Nat.is_lt(0n, cy))) ->
    Yes(Nat.is_le(S.open_sides(b, A.pred(Nat.add(PF.lo(Pl.X{}, b), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, b), cy))), outer_sides(PF.wide_side(Pl.X{}, b), PF.wide_side(Pl.Y{}, b), S.Cell{cx, cy}))):
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      +x = {A.pred(Nat.add(l, cx)) : Nat}
      +y = {A.pred(Nat.add(o, cy)) : Nat}
      +w = {Nat.sub(r, l) : Nat}
      +h = {Nat.sub(t, o) : Nat}
      A.add_le_add(Nat.add(PF.bit(Nat.is_le(r, 1n+x)), PF.bit(Nat.is_le(x, l))), Nat.add(PF.bit(Nat.is_le(w, cx)), PF.bit(Nat.is_le(cx, 1n))), Nat.add(PF.bit(Nat.is_le(t, 1n+y)), PF.bit(Nat.is_le(y, o))), Nat.add(PF.bit(Nat.is_le(h, cy)), PF.bit(Nat.is_le(cy, 1n))),
        A.add_le_add(PF.bit(Nat.is_le(r, 1n+x)), PF.bit(Nat.is_le(w, cx)), PF.bit(Nat.is_le(x, l)), PF.bit(Nat.is_le(cx, 1n)), side_mono(Nat.is_le(r, 1n+x), Nat.is_le(w, cx), +z => far_side(r, l, cx, px, z)), side_mono(Nat.is_le(x, l), Nat.is_le(cx, 1n), +z => low_side(l, cx, px, z))),
        A.add_le_add(PF.bit(Nat.is_le(t, 1n+y)), PF.bit(Nat.is_le(h, cy)), PF.bit(Nat.is_le(y, o)), PF.bit(Nat.is_le(cy, 1n)), side_mono(Nat.is_le(t, 1n+y), Nat.is_le(h, cy), +z => far_side(t, o, cy, py, z)), side_mono(Nat.is_le(y, o), Nat.is_le(cy, 1n), +z => low_side(o, cy, py, z))))

def cell_pos(+w: Nat, +h: Nat, +x: Nat, +y: Nat, +o: Bool, +f: Yes(S.in_box(w, h, S.Cell{x, y}) && o)) -> Yes(Nat.is_lt(0n, x) && Nat.is_lt(0n, y)):
  +i = {Pl.and_l(S.in_box(w, h, S.Cell{x, y}), o, f) : Yes((Nat.is_lt(0n, x) && Nat.is_le(x, w)) && (Nat.is_lt(0n, y) && Nat.is_le(y, h)))}
  Pl.and_i(Nat.is_lt(0n, x), Nat.is_lt(0n, y), Pl.and_l(Nat.is_lt(0n, x), Nat.is_le(x, w), Pl.and_l(Nat.is_lt(0n, x) && Nat.is_le(x, w), Nat.is_lt(0n, y) && Nat.is_le(y, h), i)),
    Pl.and_l(Nat.is_lt(0n, y), Nat.is_le(y, h), Pl.and_r(Nat.is_lt(0n, x) && Nat.is_le(x, w), Nat.is_lt(0n, y) && Nat.is_le(y, h), i)))

# The one cell is free.
def cell_free(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))))) -> Yes(S.free(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, S.Cell{cx, cy})):
  free_of(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, S.Cell{cx, cy}, (%Equal.sym(+List<S.Cell>, S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), [S.Cell{cx, cy}], fr) : Yes(S.has(_, S.Cell{cx, cy})) has_put(S.Cell{cx, cy}, S.Cell{cx, cy}, Nil{}, {==})))

# Two ports on it: it lies in a corner of the box.
def two_ports(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +m: Yes(Nat.is_le(2n, Nat.add(S.ins_at(ins, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), S.outs_at(os, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))))))) -> Yes(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy}))):
  +b = {B.bounds(tiles) : B.Bounds}
  +c = {Bool.not(S.taken(S.drawing(tiles), S.Cell{cx, cy})) && Bool.not(S.same(v, S.Cell{cx, cy})) : Bool}
  +p = {cell_pos(S.box_w(tiles), S.box_h(tiles), cx, cy, c, cell_free(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no)) : Yes(Nat.is_lt(0n, cx) && Nat.is_lt(0n, cy))}
  A.le_trans(2n, S.open_sides(b, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy}),
    A.le_trans(2n, Nat.add(S.ins_at(ins, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), S.outs_at(os, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)))), S.open_sides(b, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), m, S.ports_sides(tiles, ins, os, a, b, ok, ov, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)))),
    sides_le(b, cx, cy, Pl.and_l(Nat.is_lt(0n, cx), Nat.is_lt(0n, cy), p), Pl.and_r(Nat.is_lt(0n, cx), Nat.is_lt(0n, cy), p)))

# ---- All three lists together ----

def up_get(us: +List<B.Tile>, +ou: +List<B.Tile>, m: Nat, +t: B.Tile, +e: TileAt(us, m, t)) -> TileAt(PF.plus(us, ou), m, t):
  match us m:
    case Nil{} m:
      get_nil(m, t, TileAt(ou, m, t), e)
    case Con{+u, +r} 0n:
      e
    case Con{+u, +r} 1n+j:
      up_get(r, ou, j, t, e)

def up_tile(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +m: Nat, +t: B.Tile, +e: TileAt(B.shift(tiles), m, t)) -> TileAt(PF.ground(tiles, ins, os), m, t):
  up_get(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), m, t, e)

# The coal, or the sand: an inlet for it on the cell, or a smelter the unloader draws it from.
def Source(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -i: Nat, -tk: B.Tile, -cx: Nat, -cy: Nat, -item: M.Item) -> Type:
  Yes(Nat.is_le(1n, S.item_at(ins, item, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))))) | Taps(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk, item)

def at_i(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +item: M.Item, +c: C.Stop, +e: {C.at_of(c) == i : Nat}, +h: Yes(C.enters(ins, PF.ground(tiles, ins, os), item, c))) -> Empty:
  port_sm(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), i, ti, ei, si, x => y => S.item_at(ins, item, x, y),
    in_port(ins, tiles, PF.ground(tiles, ins, os), item, c, ti, (%Equal.sym(Nat, C.at_of(c), i, e) : TileAt(PF.ground(tiles, ins, os), _, ti) up_tile(tiles, ins, os, i, ti, ei)), ok, h))

def at_o(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +c: C.Stop, +e: {C.at_of(c) == i : Nat}, +h: Yes(C.leaves(os, PF.ground(tiles, ins, os), c))) -> Empty:
  port_sm(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), i, ti, ei, si, x => y => S.outs_at(os, x, y),
    out_port(os, tiles, PF.ground(tiles, ins, os), c, ti, (%Equal.sym(Nat, C.at_of(c), i, e) : TileAt(PF.ground(tiles, ins, os), _, ti) up_tile(tiles, ins, os, i, ti, ei)), ov, h))

def source_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +item: M.Item, +c: C.Stop, o: AtIn(i, k, c), +h: Yes(C.enters(ins, PF.ground(tiles, ins, os), item, c))) -> Yes(Nat.is_le(1n, S.item_at(ins, item, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))))):
  match o:
    case Inl{e}:
      Empty.absurd(Yes(Nat.is_le(1n, S.item_at(ins, item, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))))), at_i(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, item, c, e, h))
    case Inr{e}:
      port_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, x => y => S.item_at(ins, item, x, y),
        in_port(ins, tiles, PF.ground(tiles, ins, os), item, c, tk, (%Equal.sym(Nat, C.at_of(c), k, e) : TileAt(PF.ground(tiles, ins, os), _, tk) up_tile(tiles, ins, os, k, tk, ek)), ok, h))

def source_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +item: M.Item, x: (&c: C.Stop -> (AtIn(i, k, c) & Yes(C.enters(ins, PF.ground(tiles, ins, os), item, c))))) -> Yes(Nat.is_le(1n, S.item_at(ins, item, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))))):
  (+c, y) = x
  (o, h) = y
  source_at(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, item, c, o, h)

def source_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +item: M.Item, f: Fed(PF.ground(tiles, ins, os), ins, List.length(&2, B.Tile, B.shift(tiles)), i, k, tk, item)) -> Source(tiles, ins, os, i, tk, cx, cy, item):
  match f:
    case Inl{x}:
      Inl{source_in(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, item, x)}
    case Inr{x}:
      Inr{x}

def out_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +c: C.Stop, o: AtIn(i, k, c), +h: Yes(C.leaves(os, PF.ground(tiles, ins, os), c))) -> Port(tiles, tk, x => y => S.outs_at(os, x, y)):
  match o:
    case Inl{e}:
      Empty.absurd(Port(tiles, tk, x => y => S.outs_at(os, x, y)), at_o(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, c, e, h))
    case Inr{e}:
      out_port(os, tiles, PF.ground(tiles, ins, os), c, tk, (%Equal.sym(Nat, C.at_of(c), k, e) : TileAt(PF.ground(tiles, ins, os), _, tk) up_tile(tiles, ins, os, k, tk, ek)), ov, h)

def out_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), x: (&c: C.Stop -> (AtIn(i, k, c) & Yes(C.leaves(os, PF.ground(tiles, ins, os), c))))) -> Port(tiles, tk, x => y => S.outs_at(os, x, y)):
  (+c, y) = x
  (o, h) = y
  out_at(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, k, tk, ek, pk, ck, c, o, h)

def out_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), f: Gone(PF.ground(tiles, ins, os), os, List.length(&2, B.Tile, B.shift(tiles)), i, k, tk)) -> Port(tiles, tk, x => y => S.outs_at(os, x, y)) | Press(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk):
  match f:
    case Inl{x}:
      Inl{out_in(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, k, tk, ek, pk, ck, x)}
    case Inr{x}:
      Inr{x}

# Two ports on the cell and another smelter beside it: in a corner, against nq.
def crowd_no(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +nq: Yes(Bool.not(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +m: Yes(Nat.is_le(2n, Nat.add(S.ins_at(ins, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), S.outs_at(os, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)))))), o: Other(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk)) -> Empty:
  Pl.not_yes(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}), nq,
    Pl.and_i(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})), beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}), two_ports(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, m), near(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, o)))

def tap_other(-ts: +List<B.Tile>, -n: Nat, -i: Nat, -tk: B.Tile, -item: M.Item, t: Taps(ts, n, i, tk, item)) -> Other(ts, n, i, tk):
  (u, r) = t
  (l, o) = r
  o

def tap_unl(-ts: +List<B.Tile>, -n: Nat, -i: Nat, -tk: B.Tile, -item: M.Item, t: Taps(ts, n, i, tk, item)) -> Yes(is_unl(B.block_of(tk))) & Yes(H.lets(B.set_of(tk), item)):
  (u, r) = t
  (l, o) = r
  (u, l)

def press_other(-ts: +List<B.Tile>, -n: Nat, -i: Nat, -tk: B.Tile, t: Press(ts, n, i, tk)) -> Other(ts, n, i, tk):
  (u, o) = t
  o

def stack_unl(b: B.Block, s: Yes(B.stack_block(b)), h: Yes(is_unl(b))) -> Empty:
  match b:
    case B.Smelter{}:
      A.false_true(s)
    case B.Node{}:
      A.false_true(s)
    case B.Conveyor{}:
      A.false_true(s)
    case B.Titanium{}:
      A.false_true(s)
    case B.Armored{}:
      A.false_true(s)
    case B.Plastanium{}:
      A.false_true(h)
    case B.Junction{}:
      A.false_true(s)
    case B.Bridge{}:
      A.false_true(s)
    case B.Phase{}:
      A.false_true(s)
    case B.Sorter{}:
      A.false_true(s)
    case B.Inverted{}:
      A.false_true(s)
    case B.Router{}:
      A.false_true(s)
    case B.Distributor{}:
      A.false_true(s)
    case B.Overflow{}:
      A.false_true(s)
    case B.Underflow{}:
      A.false_true(s)
    case B.Unloader{}:
      A.false_true(s)
    case B.Driver{}:
      A.false_true(s)
    case B.Void{}:
      A.false_true(s)

def tap_press(-ts: +List<B.Tile>, -n: Nat, -i: Nat, +tk: B.Tile, -item: M.Item, t: Taps(ts, n, i, tk, item), p: Press(ts, n, i, tk)) -> Empty:
  (u, r) = t
  (s, o) = p
  stack_unl(B.block_of(tk), s, u)

# An unloader set to nothing is the outlet of i and hands it coal and sand out of other smelters.
def Leaks(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -tk: B.Tile) -> Type:
  (Yes(is_unl(B.block_of(tk))) & Yes(H.lets(B.set_of(tk), M.Coal{}))) & ((Yes(is_unl(B.block_of(tk))) & Yes(H.lets(B.set_of(tk), M.Sand{}))) & Port(tiles, tk, x => y => S.outs_at(os, x, y)))

def all_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +c: Yes(Nat.is_le(1n, S.item_at(ins, M.Coal{}, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))))), +s: Yes(Nat.is_le(1n, S.item_at(ins, M.Sand{}, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))))), +o: Yes(Nat.is_le(1n, S.outs_at(os, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)))))) -> Empty:
  S.no_triple(tiles, ins, os, a, B.bounds(tiles), ok, ov, wx, wy, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)), Pl.and_i(Nat.is_le(1n, S.item_at(ins, M.Coal{}, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)))), Nat.is_le(1n, S.item_at(ins, M.Sand{}, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)))) && Nat.is_le(1n, S.outs_at(os, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)))), c,
    Pl.and_i(Nat.is_le(1n, S.item_at(ins, M.Sand{}, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)))), Nat.is_le(1n, S.outs_at(os, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)))), s, o)))

def coal_le(+ins: +List<P.Inlet>, +x: Nat, +y: Nat, +h: Yes(Nat.is_le(1n, S.item_at(ins, M.Coal{}, x, y)))) -> Yes(Nat.is_le(1n, S.ins_at(ins, x, y))):
  A.le_trans(1n, Nat.add(S.item_at(ins, M.Coal{}, x, y), S.item_at(ins, M.Sand{}, x, y)), S.ins_at(ins, x, y), PF.le_sum(S.item_at(ins, M.Coal{}, x, y), S.item_at(ins, M.Sand{}, x, y), 1n, Inl{h}), S.items_le(ins, x, y))

def sand_le(+ins: +List<P.Inlet>, +x: Nat, +y: Nat, +h: Yes(Nat.is_le(1n, S.item_at(ins, M.Sand{}, x, y)))) -> Yes(Nat.is_le(1n, S.ins_at(ins, x, y))):
  A.le_trans(1n, Nat.add(S.item_at(ins, M.Coal{}, x, y), S.item_at(ins, M.Sand{}, x, y)), S.ins_at(ins, x, y), PF.le_sum(S.item_at(ins, M.Coal{}, x, y), S.item_at(ins, M.Sand{}, x, y), 1n, Inr{h}), S.items_le(ins, x, y))

def verdict(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +nq: Yes(Bool.not(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), f: Source(tiles, ins, os, i, tk, cx, cy, M.Coal{}), g2: Source(tiles, ins, os, i, tk, cx, cy, M.Sand{}), o: Port(tiles, tk, x => y => S.outs_at(os, x, y)) | Press(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk)) -> Leaks(tiles, ins, os, tk):
  match f g2 o:
    case Inl{+c} Inl{+s} Inl{p}:
      Empty.absurd(Leaks(tiles, ins, os, tk), all_in(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, wx, wy, c, s, port_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, x => y => S.outs_at(os, x, y), p)))
    case Inl{+c} Inl{+s} Inr{p}:
      Empty.absurd(Leaks(tiles, ins, os, tk), crowd_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, nq, k, tk, ek, pk, ck,
        PF.le_sum(S.ins_at(ins, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), S.outs_at(os, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), 2n, Inl{A.le_trans(2n, Nat.add(S.item_at(ins, M.Coal{}, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), S.item_at(ins, M.Sand{}, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)))), S.ins_at(ins, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))),
          A.add_le_add(1n, S.item_at(ins, M.Coal{}, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), 1n, S.item_at(ins, M.Sand{}, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), c, s), S.items_le(ins, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))))}), press_other(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk, p)))
    case Inl{+c} Inr{t} Inl{p}:
      Empty.absurd(Leaks(tiles, ins, os, tk), crowd_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, nq, k, tk, ek, pk, ck,
        A.add_le_add(1n, S.ins_at(ins, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), 1n, S.outs_at(os, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), coal_le(ins, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)), c), port_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, x => y => S.outs_at(os, x, y), p)), tap_other(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk, M.Sand{}, t)))
    case Inl{c} Inr{t} Inr{p}:
      Empty.absurd(Leaks(tiles, ins, os, tk), tap_press(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk, M.Sand{}, t, p))
    case Inr{t} Inl{+s} Inl{p}:
      Empty.absurd(Leaks(tiles, ins, os, tk), crowd_no(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, nq, k, tk, ek, pk, ck,
        A.add_le_add(1n, S.ins_at(ins, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), 1n, S.outs_at(os, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy))), sand_le(ins, A.pred(Nat.add(PF.lo(Pl.X{}, B.bounds(tiles)), cx)), A.pred(Nat.add(PF.lo(Pl.Y{}, B.bounds(tiles)), cy)), s), port_one(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, x => y => S.outs_at(os, x, y), p)), tap_other(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk, M.Coal{}, t)))
    case Inr{t} Inl{s} Inr{p}:
      Empty.absurd(Leaks(tiles, ins, os, tk), tap_press(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk, M.Coal{}, t, p))
    case Inr{t} Inr{t2} Inl{p}:
      (tap_unl(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk, M.Coal{}, t), (tap_unl(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk, M.Sand{}, t2), p))
    case Inr{t} Inr{t2} Inr{p}:
      Empty.absurd(Leaks(tiles, ins, os, tk), tap_press(PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, tk, M.Coal{}, t, p))

def walks(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +nq: Yes(Bool.not(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +nk: Yes(Bool.not(C.is_span(B.block_of(tk)))), +wc: C.Stop, +wr: +List<C.Stop>, +we: {C.at_of(wc) == i : Nat}, +wt: Yes(C.route(wc <> wr, False{}, PF.ground(tiles, ins, os), M.Coal{})), +wn: Yes(ends_in(C.last(wc <> wr), ins, PF.ground(tiles, ins, os), M.Coal{})), +ws: Yes(C.stays(wc <> wr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +zc: C.Stop, +zr: +List<C.Stop>, +ze: {C.at_of(zc) == i : Nat}, +zt: Yes(C.route(zc <> zr, False{}, PF.ground(tiles, ins, os), M.Sand{})), +zn: Yes(ends_in(C.last(zc <> zr), ins, PF.ground(tiles, ins, os), M.Sand{})), +zs: Yes(C.stays(zc <> zr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +uc: C.Stop, +ur: +List<C.Stop>, +ue: {C.at_of(uc) == i : Nat}, +ut: Yes(C.route(uc <> ur, True{}, PF.ground(tiles, ins, os), M.Silicon{})), +un: Yes(ends_out(C.last(uc <> ur), os, PF.ground(tiles, ins, os))), +us: Yes(C.stays(uc <> ur, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles))))) -> Leaks(tiles, ins, os, tk):
  verdict(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, wx, wy, nq, k, tk, ek, pk, ck,
    source_of(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, M.Coal{}, raw_walk(wr, wc, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, k, ti, tk, up_tile(tiles, ins, os, i, ti, ei), up_tile(tiles, ins, os, k, tk, ek), si, nk, alone_all(PF.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), hush_all(PF.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), M.Coal{}, {==}, ins, Inl{we}, wt, wn, ws)),
    source_of(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, M.Sand{}, raw_walk(zr, zc, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, k, ti, tk, up_tile(tiles, ins, os, i, ti, ei), up_tile(tiles, ins, os, k, tk, ek), si, nk, alone_all(PF.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), hush_all(PF.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), M.Sand{}, {==}, ins, Inl{ze}, zt, zn, zs)),
    out_of(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, k, tk, ek, pk, ck, sil_walk(ur, uc, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, k, ti, tk, up_tile(tiles, ins, os, i, ti, ei), up_tile(tiles, ins, os, k, tk, ek), si, nk, alone_all(PF.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), hush_all(PF.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}), os, Inl{Inl{ue}}, ut, un, us)))

def end_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), x: (&c: C.Stop -> ({C.at_of(c) == i : Nat} & Yes(C.enters(ins, PF.ground(tiles, ins, os), M.Coal{}, c))))) -> Empty:
  (+c, y) = x
  (e, h) = y
  at_i(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, M.Coal{}, c, e, h)

def end_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), x: (&c: C.Stop -> ({C.at_of(c) == i : Nat} & Yes(C.leaves(os, PF.ground(tiles, ins, os), c))))) -> Empty:
  (+c, y) = x
  (e, h) = y
  at_o(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, c, e, h)

def no_ends(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), h: Ends(PF.ground(tiles, ins, os), ins, os, i, M.Coal{})) -> Empty:
  match h:
    case Inl{x}:
      end_in(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, x)
    case Inr{x}:
      end_out(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, x)

def bridged(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +nq: Yes(Bool.not(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))), +k: Nat, +tk: B.Tile, +ek: TileAt(B.shift(tiles), k, tk), +pk: Yes(Bool.not(plain(tk))), +ck: Yes(covers_cell(tiles, tk, S.Cell{cx, cy})), +wc: C.Stop, +wr: +List<C.Stop>, +we: {C.at_of(wc) == i : Nat}, +wt: Yes(C.route(wc <> wr, False{}, PF.ground(tiles, ins, os), M.Coal{})), +wn: Yes(ends_in(C.last(wc <> wr), ins, PF.ground(tiles, ins, os), M.Coal{})), +ws: Yes(C.stays(wc <> wr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +zc: C.Stop, +zr: +List<C.Stop>, +ze: {C.at_of(zc) == i : Nat}, +zt: Yes(C.route(zc <> zr, False{}, PF.ground(tiles, ins, os), M.Sand{})), +zn: Yes(ends_in(C.last(zc <> zr), ins, PF.ground(tiles, ins, os), M.Sand{})), +zs: Yes(C.stays(zc <> zr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +uc: C.Stop, +ur: +List<C.Stop>, +ue: {C.at_of(uc) == i : Nat}, +ut: Yes(C.route(uc <> ur, True{}, PF.ground(tiles, ins, os), M.Silicon{})), +un: Yes(ends_out(C.last(uc <> ur), os, PF.ground(tiles, ins, os))), +us: Yes(C.stays(uc <> ur, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), d: Yes(C.is_span(B.block_of(tk))) | Yes(Bool.not(C.is_span(B.block_of(tk))))) -> Leaks(tiles, ins, os, tk):
  match d:
    case Inl{+sk}:
      Empty.absurd(Leaks(tiles, ins, os, tk), no_ends(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, bridge_ends(wr, wc, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), i, k, ti, tk, up_tile(tiles, ins, os, i, ti, ei), up_tile(tiles, ins, os, k, tk, ek), si, sk, alone_all(PF.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==}),
        M.Coal{}, {==}, ins, os, we, wt, wn, ws, ur, uc, ue, ut, un, us)))
    case Inr{+nk}:
      walks(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, wx, wy, nq, k, tk, ek, pk, ck, nk, wc, wr, we, wt, wn, ws, zc, zr, ze, zt, zn, zs, uc, ur, ue, ut, un, us)

# The block k: what the coal came from.
def Found(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -cx: Nat, -cy: Nat) -> Type:
  &k: Nat -> (&tk: B.Tile -> (TileAt(B.shift(tiles), k, tk) & (Yes(Bool.not(plain(tk))) & (Yes(covers_cell(tiles, tk, S.Cell{cx, cy})) & Leaks(tiles, ins, os, tk)))))

def begin3(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +nq: Yes(Bool.not(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))), +wc: C.Stop, +wr: +List<C.Stop>, +we: {C.at_of(wc) == i : Nat}, +wt: Yes(C.route(wc <> wr, False{}, PF.ground(tiles, ins, os), M.Coal{})), +wn: Yes(ends_in(C.last(wc <> wr), ins, PF.ground(tiles, ins, os), M.Coal{})), +ws: Yes(C.stays(wc <> wr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +zc: C.Stop, +zr: +List<C.Stop>, +ze: {C.at_of(zc) == i : Nat}, +zt: Yes(C.route(zc <> zr, False{}, PF.ground(tiles, ins, os), M.Sand{})), +zn: Yes(ends_in(C.last(zc <> zr), ins, PF.ground(tiles, ins, os), M.Sand{})), +zs: Yes(C.stays(zc <> zr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +uc: C.Stop, +ur: +List<C.Stop>, +ue: {C.at_of(uc) == i : Nat}, +ut: Yes(C.route(uc <> ur, True{}, PF.ground(tiles, ins, os), M.Silicon{})), +un: Yes(ends_out(C.last(uc <> ur), os, PF.ground(tiles, ins, os))), +us: Yes(C.stays(uc <> ur, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +p: B.Tile, +ep: TileAt(PF.ground(tiles, ins, os), C.at_of(b), p), +np: Yes(Bool.not(plain(p))), +w: Yes(meets(p, ti))) -> Found(tiles, ins, os, cx, cy):
  +k = {C.at_of(b) : Nat}
  +y = {stay_head(b, rest, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), p, ep, st) : Yes(inside(C.at_of(b), List.length(&2, B.Tile, B.shift(tiles)), p))}
  +ek = {inner(tiles, ins, os, ok, i, ti, ei, k, p, meets_swap(p, ti, w), ep, y) : TileAt(B.shift(tiles), k, p)}
  +ck = {on_cell(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, p, ep, y, w, np) : Yes(covers_cell(tiles, p, S.Cell{cx, cy}))}
  (k, (p, (ek, (np, (ck, bridged(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, wx, wy, nq, k, p, ek, np, ck, wc, wr, we, wt, wn, ws, zc, zr, ze, zt, zn, zs, uc, ur, ue, ut, un, us, Pl.decide(C.is_span(B.block_of(p)))))))))

def raw_plain2(+p: B.Tile, +ti: B.Tile, +si: Yes(PF.sm(ti)), +ts: +List<B.Tile>, +m: Nat, w: Gives(p, ti, ts, M.Coal{}, m) | Yes(C.draws(B.block_of(p), ti, M.Coal{})), s: Yes(PF.sm(p)) | Yes(PF.nd(p))) -> Empty:
  match w s:
    case Inl{g} Inl{z}:
      g_sm(p, ti, ts, M.Coal{}, m, {==}, g, z)
    case Inl{g} Inr{z}:
      g_nd(p, ti, ts, M.Coal{}, m, g, z)
    case Inr{g} z:
      sm_unl(ti, si, d_unl(B.block_of(p), ti, M.Coal{}, g))

# The block that hands i its coal is no smelter and no node.
def raw_plain(+p: B.Tile, +ti: B.Tile, +si: Yes(PF.sm(ti)), +ts: +List<B.Tile>, +m: Nat, h: How(p, ti, ts, M.Coal{}, m), s: Yes(PF.sm(p)) | Yes(PF.nd(p))) -> Empty:
  match h:
    case Inl{x}:
      (t, w) = x
      raw_plain2(p, ti, si, ts, m, w, s)
    case Inr{Inl{x}}:
      (a, b) = x
      sm_span(ti, si, b)
    case Inr{Inr{x}}:
      (a, t) = x
      no_stack(p, a, s)

def how_meets(+p: B.Tile, +ti: B.Tile, +si: Yes(PF.sm(ti)), -ts: +List<B.Tile>, -m: Nat, h: How(p, ti, ts, M.Coal{}, m)) -> Yes(meets(p, ti)):
  match h:
    case Inl{x}:
      (t, w) = x
      meets_l(p, ti, t)
    case Inr{Inl{x}}:
      (a, b) = x
      Empty.absurd(Yes(meets(p, ti)), sm_span(ti, si, b))
    case Inr{Inr{x}}:
      (a, t) = x
      meets_l(p, ti, t)

def coal_from(+ti: B.Tile, +si: Yes(PF.sm(ti)), +ts: +List<B.Tile>, +i: Nat, +ei: TileAt(ts, i, ti), +c: C.Stop, +e: {C.at_of(c) == i : Nat}, +b: C.Stop, m: Moves(ts, M.Coal{}, b, c)) ->
    (&p: B.Tile -> (TileAt(ts, C.at_of(b), p) & How(p, ti, ts, M.Coal{}, C.at_of(b)))):
  (+p, m1) = m
  (+q, m2) = m1
  (+ep, m3) = m2
  (+eq, h) = m3
  (p, (ep, (%tile_is(ts, C.at_of(c), i, ti, q, e, eq, ei) : How(p, _, ts, M.Coal{}, C.at_of(b)) h)))

def begin2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +nq: Yes(Bool.not(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))), +wc: C.Stop, +wr: +List<C.Stop>, +we: {C.at_of(wc) == i : Nat}, +wt: Yes(C.route(wc <> wr, False{}, PF.ground(tiles, ins, os), M.Coal{})), +wn: Yes(ends_in(C.last(wc <> wr), ins, PF.ground(tiles, ins, os), M.Coal{})), +ws: Yes(C.stays(wc <> wr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +zc: C.Stop, +zr: +List<C.Stop>, +ze: {C.at_of(zc) == i : Nat}, +zt: Yes(C.route(zc <> zr, False{}, PF.ground(tiles, ins, os), M.Sand{})), +zn: Yes(ends_in(C.last(zc <> zr), ins, PF.ground(tiles, ins, os), M.Sand{})), +zs: Yes(C.stays(zc <> zr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +uc: C.Stop, +ur: +List<C.Stop>, +ue: {C.at_of(uc) == i : Nat}, +ut: Yes(C.route(uc <> ur, True{}, PF.ground(tiles, ins, os), M.Silicon{})), +un: Yes(ends_out(C.last(uc <> ur), os, PF.ground(tiles, ins, os))), +us: Yes(C.stays(uc <> ur, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +p: B.Tile, +ep: TileAt(PF.ground(tiles, ins, os), C.at_of(b), p), +np: Yes(Bool.not(plain(p))) , w: How(p, ti, PF.ground(tiles, ins, os), M.Coal{}, C.at_of(b))) -> Found(tiles, ins, os, cx, cy):
  begin3(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, wx, wy, nq, wc, wr, we, wt, wn, ws, zc, zr, ze, zt, zn, zs, uc, ur, ue, ut, un, us, b, rest, st, p, ep, np, how_meets(p, ti, si, PF.ground(tiles, ins, os), C.at_of(b), w))

# ---- No more blocks beside a smelter than free cells ----

# How many of the cells the block covers.
def hits(cs: +List<S.Cell>, +tiles: +List<B.Tile>, +q: B.Tile) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{c, r}:
      Nat.add(PF.bit(covers_cell(tiles, q, c)), hits(r, tiles, q))

def hit_one(cs: +List<S.Cell>, +tiles: +List<B.Tile>, +q: B.Tile, +c: S.Cell, y: Yes(S.has(cs, c)), +h: Yes(covers_cell(tiles, q, c))) -> Yes(Nat.is_le(1n, hits(cs, tiles, q))):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(y))
    case Con{+b, +r}:
      S.either(S.same(b, c), S.has(r, c), Yes(Nat.is_le(1n, Nat.add(PF.bit(covers_cell(tiles, q, b)), hits(r, tiles, q)))), y,
        +z => PF.le_sum(PF.bit(covers_cell(tiles, q, b)), hits(r, tiles, q), 1n, Inl{PF.bit_i(covers_cell(tiles, q, b), (%Equal.sym(S.Cell, b, c, S.same_eq(b, c, z)) : Yes(covers_cell(tiles, q, _)) h))}),
        z => PF.le_sum(PF.bit(covers_cell(tiles, q, b)), hits(r, tiles, q), 1n, Inr{hit_one(r, tiles, q, c, z, h)}))

def meet_hit3(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +t: B.Tile, d: S.Cell, +cd: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d)), +q: B.Tile, +u: Nat, +w: Nat, +c: Yes(B.covers(q, u, w)), +e: Yes(edge_of(t, u, w)), h: Stand(tiles, v, u, w)) -> Yes(Nat.is_le(1n, hits(S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), tiles, q))):
  match d:
    case S.Cell{+g, +l}:
      (+x, h1) = h
      (+y, h2) = h1
      (+ex, h3) = h2
      (+ey, f) = h3
      hit_one(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), tiles, q, S.Cell{x, y},
        free_has(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, S.Cell{x, y}, in_ring(S.base_x(tiles), S.base_y(tiles), g, l, x, y,
          (%ex : Yes(edge(Nat.add(S.base_x(tiles), g), Nat.add(S.base_y(tiles), l), 2n, _, Nat.add(S.base_y(tiles), y))) %ey : Yes(edge(Nat.add(S.base_x(tiles), g), Nat.add(S.base_y(tiles), l), 2n, u, _)) edge_at(t, S.base_x(tiles), S.base_y(tiles), g, l, u, w, cd, e))), f),
        (%ex : Yes(B.covers(q, _, Nat.add(S.base_y(tiles), y))) %ey : Yes(B.covers(q, u, _)) c))

def meet_hit2(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +j: Nat, +t: B.Tile, +ej: TileAt(B.shift(tiles), j, t), +d: S.Cell, +cd: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d)), +m: Nat, +q: B.Tile, +eq: TileAt(B.shift(tiles), m, q), +n: Yes(Bool.not(plain(q))), h: Beside(q, t)) -> Yes(Nat.is_le(1n, hits(S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), tiles, q))):
  (+u, h1) = h
  (+w, h2) = h1
  (+c, e) = h2
  meet_hit3(tiles, ins, os, v, a, ok, nv, t, d, cd, q, u, w, c, e, stand(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), v, nv, m, q, eq, not_plain_sm(q, n), not_plain_nd(q, n), u, w, c))

# What touches the smelter t and is no smelter and no node stands on a free cell of its ring.
def meet_hit(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +j: Nat, +t: B.Tile, +ej: TileAt(B.shift(tiles), j, t), +d: S.Cell, +cd: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d)), +m: Nat, +q: B.Tile, +f: TileAt(PF.ground(tiles, ins, os), m, q), +y: Yes(inside(m, List.length(&2, B.Tile, B.shift(tiles)), q)), +w: Yes(meets(q, t)), +n: Yes(Bool.not(plain(q)))) -> Yes(Nat.is_le(1n, hits(S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), tiles, q))):
  meet_hit2(tiles, ins, os, v, a, ok, nv, j, t, ej, d, cd, m, q, inner(tiles, ins, os, ok, j, t, ej, m, q, meets_swap(q, t, w), f, y), n, beside_of(q, t, w))

# The blocks of the print beside t, smelters and nodes left out.
def ways(qs: +List<B.Tile>, +j: Nat, +n: Nat, +t: B.Tile) -> Nat:
  match qs:
    case Nil{}:
      0n
    case Con{+q, r}:
      Nat.add(PF.bit((inside(j, n, q) && meets(q, t)) && Bool.not(plain(q))), ways(r, 1n+j, n, t))

def all_hits(qs: +List<B.Tile>, +tiles: +List<B.Tile>, +cs: +List<S.Cell>) -> Nat:
  match qs:
    case Nil{}:
      0n
    case Con{+q, r}:
      Nat.add(hits(cs, tiles, q), all_hits(r, tiles, cs))

def ways_hits(qs: +List<B.Tile>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +j: Nat, +t: B.Tile, +ej: TileAt(B.shift(tiles), j, t), +d: S.Cell, +cd: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d)), +i: Nat, +e: {H.skip(i, PF.ground(tiles, ins, os)) == qs : +List<B.Tile>}) -> Yes(Nat.is_le(ways(qs, i, List.length(&2, B.Tile, B.shift(tiles)), t), all_hits(qs, tiles, S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +n = {List.length(&2, B.Tile, B.shift(tiles)) : Nat}
      +b = {inside(i, n, q) && meets(q, t) : Bool}
      A.add_le_add(PF.bit(b && Bool.not(plain(q))), hits(S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), tiles, q), ways(r, 1n+i, n, t), all_hits(r, tiles, S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)),
        PF.bit_le(b && Bool.not(plain(q)), hits(S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), tiles, q), +z => meet_hit(tiles, ins, os, v, a, ok, nv, j, t, ej, d, cd, i, q, head_tile(i, q, r, PF.ground(tiles, ins, os), e),
          Pl.and_l(inside(i, n, q), meets(q, t), Pl.and_l(b, Bool.not(plain(q)), z)), Pl.and_r(inside(i, n, q), meets(q, t), Pl.and_l(b, Bool.not(plain(q)), z)), Pl.and_r(b, Bool.not(plain(q)), z))),
        ways_hits(r, tiles, ins, os, v, a, ok, nv, j, t, ej, d, cd, 1n+i, tail_tiles(i, q, r, PF.ground(tiles, ins, os), e)))

def nil_hits(qs: +List<B.Tile>, +tiles: +List<B.Tile>) -> {all_hits(qs, tiles, Nil{}) == 0n : Nat}:
  match qs:
    case Nil{}:
      {==}
    case Con{q, r}:
      nil_hits(r, tiles)

def four_swap(+b: Nat, +h: Nat, +c: Nat, +m: Nat) -> {Nat.add(Nat.add(b, h), Nat.add(c, m)) == Nat.add(Nat.add(b, c), Nat.add(h, m)) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(b, h), Nat.add(c, m)), Nat.add(b, Nat.add(h, Nat.add(c, m))), A.add_assoc(b, h, Nat.add(c, m))) : {_ == Nat.add(Nat.add(b, c), Nat.add(h, m)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(b, c), Nat.add(h, m)), Nat.add(b, Nat.add(c, Nat.add(h, m))), A.add_assoc(b, c, Nat.add(h, m))) : {Nat.add(b, Nat.add(h, Nat.add(c, m))) == _ : Nat}
  Equal.cong(Nat, Nat, z => Nat.add(b, z), Nat.add(h, Nat.add(c, m)), Nat.add(c, Nat.add(h, m)), A.add_left_comm(h, c, m))

def swap_hits(qs: +List<B.Tile>, +tiles: +List<B.Tile>, +x: Nat, +y: Nat, +cs: +List<S.Cell>) ->
    {all_hits(qs, tiles, S.Cell{x, y} <> cs) == Nat.add(PF.cover(qs, Nat.add(S.base_x(tiles), x), Nat.add(S.base_y(tiles), y)), all_hits(qs, tiles, cs)) : Nat}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +b = {PF.bit(B.covers(q, Nat.add(S.base_x(tiles), x), Nat.add(S.base_y(tiles), y))) : Nat}
      +h = {hits(cs, tiles, q) : Nat}
      +c = {PF.cover(r, Nat.add(S.base_x(tiles), x), Nat.add(S.base_y(tiles), y)) : Nat}
      +m = {all_hits(r, tiles, cs) : Nat}
      %Equal.sym(Nat, all_hits(r, tiles, S.Cell{x, y} <> cs), Nat.add(c, m), swap_hits(r, tiles, x, y, cs)) : {Nat.add(Nat.add(b, h), _) == Nat.add(Nat.add(b, c), Nat.add(h, m)) : Nat}
      four_swap(b, h, c, m)

# Each place has one block at most, so the cells limit the blocks.
def hits_len(cs: +List<S.Cell>, +ts: +List<B.Tile>, +tiles: +List<B.Tile>, +a: Yes(B.apart(ts))) -> Yes(Nat.is_le(all_hits(ts, tiles, cs), S.len(cs))):
  match cs:
    case Nil{}:
      %Equal.sym(Nat, all_hits(ts, tiles, Nil{}), 0n, nil_hits(ts, tiles)) : Yes(Nat.is_le(_, 0n))
      {==}
    case Con{S.Cell{+x, +y}, +r}:
      %Equal.sym(Nat, all_hits(ts, tiles, S.Cell{x, y} <> r), Nat.add(PF.cover(ts, Nat.add(S.base_x(tiles), x), Nat.add(S.base_y(tiles), y)), all_hits(ts, tiles, r)), swap_hits(ts, tiles, x, y, r)) : Yes(Nat.is_le(_, 1n+S.len(r)))
      A.add_le_add(PF.cover(ts, Nat.add(S.base_x(tiles), x), Nat.add(S.base_y(tiles), y)), 1n, all_hits(ts, tiles, r), S.len(r), PF.cover_one(ts, Nat.add(S.base_x(tiles), x), Nat.add(S.base_y(tiles), y), a), hits_len(r, ts, tiles, a))

def ways_len(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +j: Nat, +t: B.Tile, +ej: TileAt(B.shift(tiles), j, t), +d: S.Cell, +cd: Yes(S.corner(t, S.base_x(tiles), S.base_y(tiles), d))) -> Yes(Nat.is_le(ways(PF.ground(tiles, ins, os), 0n, List.length(&2, B.Tile, B.shift(tiles)), t), S.len(S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))):
  A.le_trans(ways(PF.ground(tiles, ins, os), 0n, List.length(&2, B.Tile, B.shift(tiles)), t), all_hits(PF.ground(tiles, ins, os), tiles, S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), S.len(S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)),
    ways_hits(PF.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, j, t, ej, d, cd, 0n, {==}), hits_len(S.frees(S.ring(d), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), PF.ground(tiles, ins, os), tiles, a))

# ---- Designs with more smelters than the request needs ----
# Every smelter counts here, with or without power, idle ones that only hold items for an
# unloader too. The scans behind these three (S.seen_3_more, S.seen_4_more, S.seen_5_more) use
# only where the blocks stand and that a node has a place: no flow fact, no named argument.

def not_same(+m: Nat, +k: Nat, +s: Yes(Nat.is_le(1n+k, m)), +e: Yes(Nat.is_eq(m, k))) -> Empty:
  A.lt_not_le(k, 1n+k, A.lt_succ(k), (%PF.same_nat(m, k, e) : Yes(Nat.is_le(1n+k, _)) s))

def more_three(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Yes(Nat.is_le(3n, PF.powered(d))), +s: Yes(Nat.is_le(4n, S.smelters_of(d))), w: L.works(q, d, n)) -> Yes(Nat.is_le(18n, PF.area(d))):
  S.shared_three(q, d, n, p, w, +e => Empty.absurd(Yes(S.touches(d)), not_same(S.smelters_of(d), 3n, s, e)))

# The areas below 24.
def four_low(+c: Rate.Request, +d: B.Design, +p: Yes(Nat.is_le(4n, PF.powered(d))), +s: Yes(Nat.is_le(5n, S.smelters_of(d))), +y: Yes(B.legal(d, c)), +r: Yes(Nat.is_lt(PF.area(d), 24n))) -> Empty:
  A.false_true(S.legal_met(d, c, 13n, {==}, S.upto(5n, 19n), 5n, False{}, Nil{}, S.seen_4_more(), y, A.lt_le_trans(0n, 4n, PF.powered(d), {==}, p), s,
    S.upto_has(5n, 19n, PF.area(d), S.at_least(c, d, 4n, {==}, p, y), r), A.le_trans(PF.area(d), 23n, 27n, PF.lt_succ_e(PF.area(d), 23n, r), {==}), {==}))

def four_go(+q: Rate.Request, +d: B.Design, +p: Yes(Nat.is_le(4n, PF.powered(d))), +s: Yes(Nat.is_le(5n, S.smelters_of(d))), +y: Yes(B.legal(d, q)), e: Yes(Nat.is_le(24n, PF.area(d))) | Yes(Nat.is_lt(PF.area(d), 24n))) -> Yes(Nat.is_le(24n, PF.area(d))):
  match e:
    case Inl{g}:
      g
    case Inr{+r}:
      Empty.absurd(Yes(Nat.is_le(24n, PF.area(d))), four_low(q, d, p, s, y, r))

# Not one of the ten drawings either: those hold exactly four smelters.
def more_four(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Yes(Nat.is_le(4n, PF.powered(d))), +s: Yes(Nat.is_le(5n, S.smelters_of(d))), w: L.works(q, d, n)) -> Yes(Nat.is_le(24n, PF.area(d))):
  four_go(M.split(q, Nat.sub(n, 1n)), d, p, s, PF.works_legal(q, d, n, w), A.le_or_gt(24n, PF.area(d)))

def more_five(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Yes(Nat.is_le(5n, PF.powered(d))), +s: Yes(Nat.is_le(6n, S.smelters_of(d))), w: L.works(q, d, n)) -> Yes(Nat.is_le(28n, PF.area(d))):
  S.shared_five(q, d, n, p, w, +e => Empty.absurd(Yes(S.touches(d)), not_same(S.smelters_of(d), 5n, s, e)))

# ---- One smelter of a print that works ----

# An unloader with no item set, or set to nothing it must not draw, that is the outlet of smelter i
# and its only neighbour but for smelters and nodes, so that coal and sand come through it too.
def Leaky(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>) -> Type:
  &i: Nat -> (&ti: B.Tile -> (&k: Nat -> (&tk: B.Tile -> ((TileAt(B.shift(tiles), i, ti) & Yes(PF.sm(ti))) & ((TileAt(B.shift(tiles), k, tk) & Yes(alone(PF.ground(tiles, ins, os), 0n, List.length(&2, B.Tile, B.shift(tiles)), ti, k))) & Leaks(tiles, ins, os, tk))))))

def Bits(-z: Type, -b: Bool) -> Type:
  z | Yes(b)

def bits_r(-z: Type, +b: Bool, +c: Bool, h: Bits(z, c)) -> Bits(z, b || c):
  match h:
    case Inl{x}:
      Inl{x}
    case Inr{y}:
      Inr{PF.or_r(b, c, y)}

def leak_made(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), f: Found(tiles, ins, os, cx, cy)) -> Leaky(tiles, ins, os):
  (+k, f1) = f
  (+tk, f2) = f1
  (+ek, f3) = f2
  (+pk, f4) = f3
  (+ck, lk) = f4
  (i, (ti, (k, (tk, ((ei, si), ((ek, alone_all(PF.ground(tiles, ins, os), tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, k, tk, ek, pk, ck, 0n, {==})), lk))))))

def not_or(a: Bool, -b: Bool, h: Yes(Bool.not(a || b))) -> Yes(Bool.not(a)) & Yes(Bool.not(b)):
  match a:
    case True{}:
      Empty.absurd(Yes(False{}) & Yes(Bool.not(b)), A.false_true(h))
    case False{}:
      ({==}, h)

def one_left(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +cx: Nat, +cy: Nat, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [S.Cell{cx, cy}] : +List<S.Cell>}, +no: Yes(Bool.not(S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +wc: C.Stop, +wr: +List<C.Stop>, +we: {C.at_of(wc) == i : Nat}, +wt: Yes(C.route(wc <> wr, False{}, PF.ground(tiles, ins, os), M.Coal{})), +wn: Yes(ends_in(C.last(wc <> wr), ins, PF.ground(tiles, ins, os), M.Coal{})), +ws: Yes(C.stays(wc <> wr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +zc: C.Stop, +zr: +List<C.Stop>, +ze: {C.at_of(zc) == i : Nat}, +zt: Yes(C.route(zc <> zr, False{}, PF.ground(tiles, ins, os), M.Sand{})), +zn: Yes(ends_in(C.last(zc <> zr), ins, PF.ground(tiles, ins, os), M.Sand{})), +zs: Yes(C.stays(zc <> zr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +uc: C.Stop, +ur: +List<C.Stop>, +ue: {C.at_of(uc) == i : Nat}, +ut: Yes(C.route(uc <> ur, True{}, PF.ground(tiles, ins, os), M.Silicon{})), +un: Yes(ends_out(C.last(uc <> ur), os, PF.ground(tiles, ins, os))), +us: Yes(C.stays(uc <> ur, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +p: B.Tile, +ep: TileAt(PF.ground(tiles, ins, os), C.at_of(b), p), +np: Yes(Bool.not(plain(p))), +w: Yes(meets(p, ti)),
    d: Yes(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})) | Yes(Bool.not(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})))) ->
    Bits(Leaky(tiles, ins, os), Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy})):
  match d:
    case Inl{z}:
      Inr{z}
    case Inr{+nq}:
      Inl{leak_made(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, begin3(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, wx, wy, nq, wc, wr, we, wt, wn, ws, zc, zr, ze, zt, zn, zs, uc, ur, ue, ut, un, us, b, rest, st, p, ep, np, w))}

def one_free(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +wc: C.Stop, +wr: +List<C.Stop>, +we: {C.at_of(wc) == i : Nat}, +wt: Yes(C.route(wc <> wr, False{}, PF.ground(tiles, ins, os), M.Coal{})), +wn: Yes(ends_in(C.last(wc <> wr), ins, PF.ground(tiles, ins, os), M.Coal{})), +ws: Yes(C.stays(wc <> wr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +zc: C.Stop, +zr: +List<C.Stop>, +ze: {C.at_of(zc) == i : Nat}, +zt: Yes(C.route(zc <> zr, False{}, PF.ground(tiles, ins, os), M.Sand{})), +zn: Yes(ends_in(C.last(zc <> zr), ins, PF.ground(tiles, ins, os), M.Sand{})), +zs: Yes(C.stays(zc <> zr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +uc: C.Stop, +ur: +List<C.Stop>, +ue: {C.at_of(uc) == i : Nat}, +ut: Yes(C.route(uc <> ur, True{}, PF.ground(tiles, ins, os), M.Silicon{})), +un: Yes(ends_out(C.last(uc <> ur), os, PF.ground(tiles, ins, os))), +us: Yes(C.stays(uc <> ur, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +p: B.Tile, +ep: TileAt(PF.ground(tiles, ins, os), C.at_of(b), p), +np: Yes(Bool.not(plain(p))), +w: Yes(meets(p, ti)),
    c: S.Cell, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == [c] : +List<S.Cell>}, d: Yes(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))) | Yes(Bool.not(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))))) ->
    Bits(Leaky(tiles, ins, os), S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)) || (Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), c)) && beside(S.drawing(tiles), S.Cell{g, l}, c))):
  match c d:
    case c Inl{z}:
      Inr{PF.or_l(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), c)) && beside(S.drawing(tiles), S.Cell{g, l}, c), z)}
    case S.Cell{+cx, +cy} Inr{+no}:
      bits_r(Leaky(tiles, ins, os), S.some(S.frees(S.around(S.Cell{cx, cy}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}),
        one_left(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, cx, cy, fr, no, ov, wx, wy, wc, wr, we, wt, wn, ws, zc, zr, ze, zt, zn, zs, uc, ur, ue, ut, un, us, b, rest, st, p, ep, np, w, Pl.decide(Nat.is_le(2n, outer_sides(S.box_w(tiles), S.box_h(tiles), S.Cell{cx, cy})) && beside(S.drawing(tiles), S.Cell{g, l}, S.Cell{cx, cy}))))

def some_free(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +wc: C.Stop, +wr: +List<C.Stop>, +we: {C.at_of(wc) == i : Nat}, +wt: Yes(C.route(wc <> wr, False{}, PF.ground(tiles, ins, os), M.Coal{})), +wn: Yes(ends_in(C.last(wc <> wr), ins, PF.ground(tiles, ins, os), M.Coal{})), +ws: Yes(C.stays(wc <> wr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +zc: C.Stop, +zr: +List<C.Stop>, +ze: {C.at_of(zc) == i : Nat}, +zt: Yes(C.route(zc <> zr, False{}, PF.ground(tiles, ins, os), M.Sand{})), +zn: Yes(ends_in(C.last(zc <> zr), ins, PF.ground(tiles, ins, os), M.Sand{})), +zs: Yes(C.stays(zc <> zr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +uc: C.Stop, +ur: +List<C.Stop>, +ue: {C.at_of(uc) == i : Nat}, +ut: Yes(C.route(uc <> ur, True{}, PF.ground(tiles, ins, os), M.Silicon{})), +un: Yes(ends_out(C.last(uc <> ur), os, PF.ground(tiles, ins, os))), +us: Yes(C.stays(uc <> ur, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +p: B.Tile, +ep: TileAt(PF.ground(tiles, ins, os), C.at_of(b), p), +np: Yes(Bool.not(plain(p))), +w: Yes(meets(p, ti)),
    fs: +List<S.Cell>, +fr: {S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v) == fs : +List<S.Cell>}, +hit: Yes(Nat.is_le(1n, hits(fs, tiles, p)))) ->
    Bits(Leaky(tiles, ins, os), settled(fs, S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  match fs:
    case Nil{}:
      Inr{hit}
    case Con{+c, Nil{}}:
      one_free(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, ov, wx, wy, wc, wr, we, wt, wn, ws, zc, zr, ze, zt, zn, zs, uc, ur, ue, ut, un, us, b, rest, st, p, ep, np, w, c, fr, Pl.decide(S.some(S.frees(S.around(c), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))))
    case Con{c, Con{e, r}}:
      Inr{{==}}

def begun(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +wc: C.Stop, +wr: +List<C.Stop>, +we: {C.at_of(wc) == i : Nat}, +wt: Yes(C.route(wc <> wr, False{}, PF.ground(tiles, ins, os), M.Coal{})), +wn: Yes(ends_in(C.last(wc <> wr), ins, PF.ground(tiles, ins, os), M.Coal{})), +ws: Yes(C.stays(wc <> wr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +zc: C.Stop, +zr: +List<C.Stop>, +ze: {C.at_of(zc) == i : Nat}, +zt: Yes(C.route(zc <> zr, False{}, PF.ground(tiles, ins, os), M.Sand{})), +zn: Yes(ends_in(C.last(zc <> zr), ins, PF.ground(tiles, ins, os), M.Sand{})), +zs: Yes(C.stays(zc <> zr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +uc: C.Stop, +ur: +List<C.Stop>, +ue: {C.at_of(uc) == i : Nat}, +ut: Yes(C.route(uc <> ur, True{}, PF.ground(tiles, ins, os), M.Silicon{})), +un: Yes(ends_out(C.last(uc <> ur), os, PF.ground(tiles, ins, os))), +us: Yes(C.stays(uc <> ur, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +p: B.Tile, +ep: TileAt(PF.ground(tiles, ins, os), C.at_of(b), p), +w: Yes(meets(p, ti)), +np: Yes(Bool.not(plain(p)))) ->
    Bits(Leaky(tiles, ins, os), settled(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  some_free(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, ov, wx, wy, wc, wr, we, wt, wn, ws, zc, zr, ze, zt, zn, zs, uc, ur, ue, ut, un, us, b, rest, st, p, ep, np, w, S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), {==},
    meet_hit(tiles, ins, os, v, a, ok, nv, i, ti, ei, S.Cell{g, l}, kc, C.at_of(b), p, ep, stay_head(b, rest, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), p, ep, st), w, np))

def no_plain(+p: B.Tile, +ti: B.Tile, +si: Yes(PF.sm(ti)), +ts: +List<B.Tile>, +m: Nat, h: How(p, ti, ts, M.Coal{}, m), d: Yes(plain(p)) | Yes(Bool.not(plain(p)))) -> Yes(Bool.not(plain(p))):
  match d:
    case Inl{z}:
      Empty.absurd(Yes(Bool.not(plain(p))), raw_plain(p, ti, si, ts, m, h, S.either(PF.sm(p), PF.nd(p), Yes(PF.sm(p)) | Yes(PF.nd(p)), z, x => Inl{x}, y => Inr{y})))
    case Inr{z}:
      z

def begun_how(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +wc: C.Stop, +wr: +List<C.Stop>, +we: {C.at_of(wc) == i : Nat}, +wt: Yes(C.route(wc <> wr, False{}, PF.ground(tiles, ins, os), M.Coal{})), +wn: Yes(ends_in(C.last(wc <> wr), ins, PF.ground(tiles, ins, os), M.Coal{})), +ws: Yes(C.stays(wc <> wr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +zc: C.Stop, +zr: +List<C.Stop>, +ze: {C.at_of(zc) == i : Nat}, +zt: Yes(C.route(zc <> zr, False{}, PF.ground(tiles, ins, os), M.Sand{})), +zn: Yes(ends_in(C.last(zc <> zr), ins, PF.ground(tiles, ins, os), M.Sand{})), +zs: Yes(C.stays(zc <> zr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +uc: C.Stop, +ur: +List<C.Stop>, +ue: {C.at_of(uc) == i : Nat}, +ut: Yes(C.route(uc <> ur, True{}, PF.ground(tiles, ins, os), M.Silicon{})), +un: Yes(ends_out(C.last(uc <> ur), os, PF.ground(tiles, ins, os))), +us: Yes(C.stays(uc <> ur, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +p: B.Tile, +ep: TileAt(PF.ground(tiles, ins, os), C.at_of(b), p), hh: How(p, ti, PF.ground(tiles, ins, os), M.Coal{}, C.at_of(b)) & How(p, ti, PF.ground(tiles, ins, os), M.Coal{}, C.at_of(b))) ->
    Bits(Leaky(tiles, ins, os), settled(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  (h1, h2) = hh
  begun(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, ov, wx, wy, wc, wr, we, wt, wn, ws, zc, zr, ze, zt, zn, zs, uc, ur, ue, ut, un, us, b, rest, st, p, ep, how_meets(p, ti, si, PF.ground(tiles, ins, os), C.at_of(b), h1), no_plain(p, ti, si, PF.ground(tiles, ins, os), C.at_of(b), h2, Pl.decide(plain(p))))

def begun_from(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +wc: C.Stop, +wr: +List<C.Stop>, +we: {C.at_of(wc) == i : Nat}, +wt: Yes(C.route(wc <> wr, False{}, PF.ground(tiles, ins, os), M.Coal{})), +wn: Yes(ends_in(C.last(wc <> wr), ins, PF.ground(tiles, ins, os), M.Coal{})), +ws: Yes(C.stays(wc <> wr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +zc: C.Stop, +zr: +List<C.Stop>, +ze: {C.at_of(zc) == i : Nat}, +zt: Yes(C.route(zc <> zr, False{}, PF.ground(tiles, ins, os), M.Sand{})), +zn: Yes(ends_in(C.last(zc <> zr), ins, PF.ground(tiles, ins, os), M.Sand{})), +zs: Yes(C.stays(zc <> zr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +uc: C.Stop, +ur: +List<C.Stop>, +ue: {C.at_of(uc) == i : Nat}, +ut: Yes(C.route(uc <> ur, True{}, PF.ground(tiles, ins, os), M.Silicon{})), +un: Yes(ends_out(C.last(uc <> ur), os, PF.ground(tiles, ins, os))), +us: Yes(C.stays(uc <> ur, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +b: C.Stop, +rest: +List<C.Stop>, +st: Yes(C.stays(b <> rest, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), m1: (&p: B.Tile -> (TileAt(PF.ground(tiles, ins, os), C.at_of(b), p) & How(p, ti, PF.ground(tiles, ins, os), M.Coal{}, C.at_of(b)))), 
    m2: (&p: B.Tile -> (TileAt(PF.ground(tiles, ins, os), C.at_of(b), p) & How(p, ti, PF.ground(tiles, ins, os), M.Coal{}, C.at_of(b))))) ->
    Bits(Leaky(tiles, ins, os), settled(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  (+p, x) = m1
  (+ep, h) = x
  (+q, y) = m2
  (+eq, k) = y
  begun_how(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, ov, wx, wy, wc, wr, we, wt, wn, ws, zc, zr, ze, zt, zn, zs, uc, ur, ue, ut, un, us, b, rest, st, p, ep, (h, (%tile_is(PF.ground(tiles, ins, os), C.at_of(b), C.at_of(b), p, q, {==}, eq, ep) : How(_, ti, PF.ground(tiles, ins, os), M.Coal{}, C.at_of(b)) k)))

def coal_lone(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wc: C.Stop, +we: {C.at_of(wc) == i : Nat}, +wn: Yes(C.enters(ins, PF.ground(tiles, ins, os), M.Coal{}, wc))) -> Empty:
  port_sm(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), i, ti, ei, si, x => y => S.item_at(ins, M.Coal{}, x, y),
    in_port(ins, tiles, PF.ground(tiles, ins, os), M.Coal{}, wc, ti, (%Equal.sym(Nat, C.at_of(wc), i, we) : TileAt(PF.ground(tiles, ins, os), _, ti) up_tile(tiles, ins, os, i, ti, ei)), ok, wn))

def settle_i(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +wc: C.Stop, wr: +List<C.Stop>, +we: {C.at_of(wc) == i : Nat}, +wt: Yes(C.route(wc <> wr, False{}, PF.ground(tiles, ins, os), M.Coal{})), +wn: Yes(ends_in(C.last(wc <> wr), ins, PF.ground(tiles, ins, os), M.Coal{})), +ws: Yes(C.stays(wc <> wr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +zc: C.Stop, +zr: +List<C.Stop>, +ze: {C.at_of(zc) == i : Nat}, +zt: Yes(C.route(zc <> zr, False{}, PF.ground(tiles, ins, os), M.Sand{})), +zn: Yes(ends_in(C.last(zc <> zr), ins, PF.ground(tiles, ins, os), M.Sand{})), +zs: Yes(C.stays(zc <> zr, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)))), +uc: C.Stop, +ur: +List<C.Stop>, +ue: {C.at_of(uc) == i : Nat}, +ut: Yes(C.route(uc <> ur, True{}, PF.ground(tiles, ins, os), M.Silicon{})), +un: Yes(ends_out(C.last(uc <> ur), os, PF.ground(tiles, ins, os))), +us: Yes(C.stays(uc <> ur, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles))))) ->
    Bits(Leaky(tiles, ins, os), settled(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  match wr:
    case Nil{}:
      Empty.absurd(Bits(Leaky(tiles, ins, os), settled(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), coal_lone(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wc, we, wn))
    case Con{+b, +rest}:
      +s = {Pl.and_l(C.step(PF.ground(tiles, ins, os), M.Coal{}, b, wc), C.route(b <> rest, False{}, PF.ground(tiles, ins, os), M.Coal{}), wt) : Yes(C.step(PF.ground(tiles, ins, os), M.Coal{}, b, wc))}
      begun_from(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, ov, wx, wy, wc, b <> rest, we, wt, wn, ws, zc, zr, ze, zt, zn, zs, uc, ur, ue, ut, un, us, b, rest, stay_tail(wc, b <> rest, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles)), ws),
        coal_from(ti, si, PF.ground(tiles, ins, os), i, up_tile(tiles, ins, os, i, ti, ei), wc, we, b, moves(PF.ground(tiles, ins, os), M.Coal{}, b, wc, s)), coal_from(ti, si, PF.ground(tiles, ins, os), i, up_tile(tiles, ins, os, i, ti, ei), wc, we, b, moves(PF.ground(tiles, ins, os), M.Coal{}, b, wc, s)))

# ---- Every smelter of a print that needs them all ----

def end_in_as(m: Maybe<&2, C.Stop>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +item: M.Item, on: Yes(C.enters_at(m, B.Design{B.Layout{w, h, tiles}, ins, os, grid}, item))) -> Yes(ends_in(m, ins, PF.ground(tiles, ins, os), item)):
  match m:
    case None{}:
      on
    case Some{a}:
      on

def end_out_as(m: Maybe<&2, C.Stop>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, on: Yes(C.leaves_at(m, B.Design{B.Layout{w, h, tiles}, ins, os, grid}))) -> Yes(ends_out(m, os, PF.ground(tiles, ins, os))):
  match m:
    case None{}:
      on
    case Some{a}:
      on

def lasts(on: Bool, +m: Maybe<&2, C.Stop>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ts: +List<B.Tile>, +item: M.Item) -> Bool:
  match on:
    case False{}:
      ends_in(m, ins, ts, item)
    case True{}:
      ends_out(m, os, ts)

# The list of one item from smelter i on, its first block named.
def Begins(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>, -i: Nat, -on: Bool, -item: M.Item) -> Type:
  &c: C.Stop -> (&r: +List<C.Stop> -> ({C.at_of(c) == i : Nat} & (Yes(C.route(c <> r, on, PF.ground(tiles, ins, os), item)) & (Yes(lasts(on, C.last(c <> r), ins, os, PF.ground(tiles, ins, os), item)) & Yes(C.stays(c <> r, PF.ground(tiles, ins, os), List.length(&2, B.Tile, B.shift(tiles))))))))

def begins(xs: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +i: Nat, +on: Bool, +item: M.Item, +f: Yes(C.is_first(C.first(xs), i)), +e: Yes(lasts(on, C.last(xs), ins, os, PF.ground(tiles, ins, os), item)),
    +r: Yes(C.route(xs, on, PF.ground(tiles, ins, os), item)), +s: Yes(C.stays(xs, PF.ground(tiles, ins, os), List.length(&2, B.Tile, tiles)))) -> Begins(tiles, ins, os, i, on, item):
  match xs:
    case Nil{}:
      Empty.absurd(Begins(tiles, ins, os, i, on, item), A.false_true(f))
    case Con{+c, +m}:
      (c, (m, (Equal.cong(C.Stop, Nat, z => C.at_of(z), c, C.Stop{i, Game.East{}, 0n}, C.stop_true(c, C.Stop{i, Game.East{}, 0n}, f)), (r, (e,
        (%Equal.sym(Nat, List.length(&2, B.Tile, B.shift(tiles)), List.length(&2, B.Tile, tiles), C.shift_len(tiles)) : Yes(C.stays(c <> m, PF.ground(tiles, ins, os), _)) s))))))

def RawList(-d: B.Design, -item: M.Item, -i: Nat) -> Type:
  &xs: +List<C.Stop> -> Yes(C.brought(d, item, i, xs))

def OutList(-d: B.Design, -i: Nat) -> Type:
  &xs: +List<C.Stop> -> Yes(C.carried(d, i, xs))

def raw_begins2(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +item: M.Item, +xs: +List<C.Stop>, +b: Yes(C.brought(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, item, i, xs))) -> Begins(tiles, ins, os, i, False{}, item):
  +l = {C.is_first(C.first(xs), i) && C.enters_at(C.last(xs), B.Design{B.Layout{w, h, tiles}, ins, os, grid}, item) : Bool}
  +r = {C.route(xs, False{}, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), item) && C.stays(xs, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.own(B.Design{B.Layout{w, h, tiles}, ins, os, grid})) : Bool}
  begins(xs, tiles, ins, os, i, False{}, item, Pl.and_l(C.is_first(C.first(xs), i), C.enters_at(C.last(xs), B.Design{B.Layout{w, h, tiles}, ins, os, grid}, item), Pl.and_l(l, r, b)),
    end_in_as(C.last(xs), w, h, tiles, ins, os, grid, item, Pl.and_r(C.is_first(C.first(xs), i), C.enters_at(C.last(xs), B.Design{B.Layout{w, h, tiles}, ins, os, grid}, item), Pl.and_l(l, r, b))),
    Pl.and_l(C.route(xs, False{}, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), item), C.stays(xs, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.own(B.Design{B.Layout{w, h, tiles}, ins, os, grid})), Pl.and_r(l, r, b)),
    Pl.and_r(C.route(xs, False{}, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), item), C.stays(xs, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.own(B.Design{B.Layout{w, h, tiles}, ins, os, grid})), Pl.and_r(l, r, b)))

def out_begins2(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +xs: +List<C.Stop>, +b: Yes(C.carried(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i, xs))) -> Begins(tiles, ins, os, i, True{}, M.Silicon{}):
  +l = {C.is_first(C.first(xs), i) && C.leaves_at(C.last(xs), B.Design{B.Layout{w, h, tiles}, ins, os, grid}) : Bool}
  +r = {C.route(xs, True{}, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), M.Silicon{}) && C.stays(xs, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.own(B.Design{B.Layout{w, h, tiles}, ins, os, grid})) : Bool}
  begins(xs, tiles, ins, os, i, True{}, M.Silicon{}, Pl.and_l(C.is_first(C.first(xs), i), C.leaves_at(C.last(xs), B.Design{B.Layout{w, h, tiles}, ins, os, grid}), Pl.and_l(l, r, b)),
    end_out_as(C.last(xs), w, h, tiles, ins, os, grid, Pl.and_r(C.is_first(C.first(xs), i), C.leaves_at(C.last(xs), B.Design{B.Layout{w, h, tiles}, ins, os, grid}), Pl.and_l(l, r, b))),
    Pl.and_l(C.route(xs, True{}, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), M.Silicon{}), C.stays(xs, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.own(B.Design{B.Layout{w, h, tiles}, ins, os, grid})), Pl.and_r(l, r, b)),
    Pl.and_r(C.route(xs, True{}, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), M.Silicon{}), C.stays(xs, C.places(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.own(B.Design{B.Layout{w, h, tiles}, ins, os, grid})), Pl.and_r(l, r, b)))

def raw_begins(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, +item: M.Item, x: RawList(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, item, i)) -> Begins(tiles, ins, os, i, False{}, item):
  (+xs, b) = x
  raw_begins2(w, h, tiles, ins, os, grid, i, item, xs, b)

def out_begins(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +i: Nat, x: OutList(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i)) -> Begins(tiles, ins, os, i, True{}, M.Silicon{}):
  (+xs, b) = x
  out_begins2(w, h, tiles, ins, os, grid, i, xs, b)

def get_lt(us: +List<B.Tile>, i: Nat, +t: B.Tile, +e: TileAt(us, i, t)) -> Yes(Nat.is_lt(i, List.length(&2, B.Tile, us))):
  match us i:
    case Nil{} i:
      get_nil(i, t, Yes(Nat.is_lt(i, 0n)), e)
    case Con{+u, +r} 0n:
      {==}
    case Con{+u, +r} 1n+j:
      get_lt(r, j, t, e)

def listed_i(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +nc: Yes(Bool.not(C.crossed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +hk: Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti))) -> C.Chained(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i):
  C.chained(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q, i, lg, C.tidy_uncrossed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q, lg, nc), all_makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, hk, i,
    (%C.shift_len(tiles) : Yes(Nat.is_lt(i, _)) get_lt(B.shift(tiles), i, ti, ei)),
    (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, PF.ground(tiles, ins, os), i), Some{ti}, up_tile(tiles, ins, os, i, ti, ei)) : Yes(PF.sm_of(_)) si)))

def settle_3(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), x: Begins(tiles, ins, os, i, False{}, M.Coal{}), y: Begins(tiles, ins, os, i, False{}, M.Sand{}),
    z: Begins(tiles, ins, os, i, True{}, M.Silicon{})) -> Bits(Leaky(tiles, ins, os), settled(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  (+wc, x1) = x
  (+wr, x2) = x1
  (+we, x3) = x2
  (+wt, x4) = x3
  (+wn, ws) = x4
  (+zc, y1) = y
  (+zr, y2) = y1
  (+ze, y3) = y2
  (+zt, y4) = y3
  (+zn, zs) = y4
  (+uc, z1) = z
  (+ur, z2) = z1
  (+ue, z3) = z2
  (+ut, z4) = z3
  (+un, us) = z4
  settle_i(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, ov, wx, wy, wc, wr, we, wt, wn, ws, zc, zr, ze, zt, zn, zs, uc, ur, ue, ut, un, us)

def settle_2(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: TileAt(B.shift(tiles), i, ti), +si: Yes(PF.sm(ti)), +g: Nat, +l: Nat, +kc: Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), x: C.Chained(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i)) -> Bits(Leaky(tiles, ins, os), settled(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.Cell{g, l}, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  (c, x1) = x
  (s, o) = x1
  settle_3(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, ov, wx, wy, raw_begins(w, h, tiles, ins, os, grid, i, M.Coal{}, c), raw_begins(w, h, tiles, ins, os, grid, i, M.Sand{}, s), out_begins(w, h, tiles, ins, os, grid, i, o))

def corner_sm(t: B.Tile, +p: Nat, +q: Nat, c: S.Cell, h: Yes(S.corner(t, p, q, c))) -> Yes(PF.sm(t)):
  match t c:
    case B.Tile{+b, +x, +y, r, s, o, ls} S.Cell{+g, +l}:
      Pl.and_l(PF.smelts(b), Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)), h)

def settle_1(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +nc: Yes(Bool.not(C.crossed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +hk: Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), s: S.Cell, at: Placed(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s)) ->
    Bits(Leaky(tiles, ins, os), settled(S.frees(S.ring(s), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), s, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  match s:
    case S.Cell{+g, +l}:
      (+i, h1) = at
      (+ti, h2) = h1
      (+ei, +kc) = h2
      +si = {corner_sm(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l}, kc) : Yes(PF.sm(ti))}
      settle_2(w, h, tiles, ins, os, grid, v, a, ok, nv, i, ti, ei, si, g, l, kc, ov, wx, wy, listed_i(w, h, tiles, ins, os, grid, q, lg, nc, hk, i, ti, ei, si))

def bits_and(-z: Type, a: Bool, -b: Bool, x: Bits(z, a), y: Bits(z, b)) -> Bits(z, a && b):
  match x y:
    case Inl{l} y:
      Inl{l}
    case Inr{r} Inl{l}:
      Inl{l}
    case Inr{r} Inr{t}:
      Inr{Pl.and_i(a, b, r, t)}

def settle_all(qs: +List<S.Cell>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +nc: Yes(Bool.not(C.crossed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +hk: Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +v: S.Cell, +a: Yes(B.apart(PF.ground(tiles, ins, os))), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: Yes(S.node_in(tiles, v)), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +e: Yes(S.every(qs, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)))) ->
    Bits(Leaky(tiles, ins, os), all_settled(qs, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  match qs:
    case Nil{}:
      Inr{{==}}
    case Con{+s, +r}:
      bits_and(Leaky(tiles, ins, os), settled(S.frees(S.ring(s), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), s, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), all_settled(r, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v),
        settle_1(w, h, tiles, ins, os, grid, q, lg, nc, hk, v, a, ok, nv, ov, wx, wy, s, corner_tile(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s, Pl.and_l(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e))),
        settle_all(r, w, h, tiles, ins, os, grid, q, lg, nc, hk, v, a, ok, nv, ov, wx, wy, Pl.and_r(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e)))

# ---- The scan with this rule ----
# spare: the drawings with room for a node and two ports. Each is tried in every box of the area.

def good_two(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell) -> Bool:
  Nat.is_le(2n, S.len(S.rims(S.cells(w, h), w, h, ss, v))) && all_settled(ss, w, h, ss, v)

def none_two(vs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      (S.taken(ss, v) || Bool.not(good_two(w, h, ss, v))) && none_two(r, w, h, ss)

def within(ss: +List<S.Cell>, +cs: +List<S.Cell>) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{s, r}:
      S.has(cs, s) && within(r, cs)

def shut(+w: Nat, +h: Nat, +left: +List<S.Drawing>, +ss: +List<S.Cell>) -> Bool:
  Bool.not(within(ss, S.cells(A.pred(w), A.pred(h)))) || (none_two(S.cells(w, h), w, h, ss) || S.listed(left, ss))

def shut_boxes(bs: +List<S.Cell>, +areas: +List<Nat>, +left: +List<S.Drawing>, +ss: +List<S.Cell>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{S.Cell{+w, +h}, r}:
      (Bool.not(B.has_nat(areas, Nat.mul(w, h))) || shut(w, h, left, ss)) && shut_boxes(r, areas, left, ss)

def shut_all(ds: +List<S.Drawing>, +top: Nat, +areas: +List<Nat>, +left: +List<S.Drawing>) -> Bool:
  match ds:
    case Nil{}:
      True{}
    case Con{S.Drawing{+ss}, r}:
      shut_boxes(S.cells(top, top), areas, left, ss) && shut_all(r, top, areas, left)

def open_box(+areas: +List<Nat>, +left: +List<S.Drawing>, +ss: +List<S.Cell>, b: S.Cell) -> Bool:
  match b:
    case S.Cell{+w, +h}:
      Bool.not(B.has_nat(areas, Nat.mul(w, h))) || shut(w, h, left, ss)

def none_two_at(vs: +List<S.Cell>, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, y: Yes(S.has(vs, v)), +n: Yes(none_two(vs, w, h, ss))) -> Yes(S.taken(ss, v) || Bool.not(good_two(w, h, ss, v))):
  match vs:
    case Nil{}:
      Empty.absurd(Yes(S.taken(ss, v) || Bool.not(good_two(w, h, ss, v))), A.false_true(y))
    case Con{+u, +r}:
      +a = {S.taken(ss, u) || Bool.not(good_two(w, h, ss, u)) : Bool}
      S.either(S.same(u, v), S.has(r, v), Yes(S.taken(ss, v) || Bool.not(good_two(w, h, ss, v))), y,
        +e => (%S.same_eq(u, v, e) : Yes(S.taken(ss, _) || Bool.not(good_two(w, h, ss, _))) Pl.and_l(a, none_two(r, w, h, ss), n)),
        z => none_two_at(r, w, h, ss, v, z, Pl.and_r(a, none_two(r, w, h, ss), n)))

def here_box(+areas: +List<Nat>, +left: +List<S.Drawing>, +ss: +List<S.Cell>, +a: S.Cell, +b: S.Cell, +e: Yes(S.same(a, b)), y: Yes(open_box(areas, left, ss, a))) -> Yes(open_box(areas, left, ss, b)):
  %S.same_eq(a, b, e) : Yes(open_box(areas, left, ss, _))
  y

def shut_at(bs: +List<S.Cell>, +areas: +List<Nat>, +left: +List<S.Drawing>, +ss: +List<S.Cell>, +w: Nat, +h: Nat, y: Yes(S.has(bs, S.Cell{w, h})), +m: Yes(B.has_nat(areas, Nat.mul(w, h))), +n: Yes(shut_boxes(bs, areas, left, ss))) -> Yes(shut(w, h, left, ss)):
  match bs:
    case Nil{}:
      Empty.absurd(Yes(shut(w, h, left, ss)), A.false_true(y))
    case Con{S.Cell{+i, +j}, +r}:
      +a = {Bool.not(B.has_nat(areas, Nat.mul(i, j))) || shut(i, j, left, ss) : Bool}
      S.either(S.same(S.Cell{i, j}, S.Cell{w, h}), S.has(r, S.Cell{w, h}), Yes(shut(w, h, left, ss)), y,
        +e => S.second(B.has_nat(areas, Nat.mul(w, h)), shut(w, h, left, ss), here_box(areas, left, ss, S.Cell{i, j}, S.Cell{w, h}, e, Pl.and_l(a, shut_boxes(r, areas, left, ss), n)), m),
        z => shut_at(r, areas, left, ss, w, h, z, m, Pl.and_r(a, shut_boxes(r, areas, left, ss), n)))

def cells_same(a: +List<S.Cell>, b: +List<S.Cell>, +e: Yes(S.same_cells(a, b))) -> {a == b : +List<S.Cell>}:
  match a b:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{d, s}:
      Empty.absurd({Nil{} == (d <> s) : +List<S.Cell>}, A.false_true(e))
    case Con{c, r} Nil{}:
      Empty.absurd({(c <> r) == Nil{} : +List<S.Cell>}, A.false_true(e))
    case Con{+c, +r} Con{+d, +s}:
      %S.same_eq(c, d, Pl.and_l(S.same(c, d), S.same_cells(r, s), e)) : {(c <> r) == (_ <> s) : +List<S.Cell>}
      %cells_same(r, s, Pl.and_r(S.same(c, d), S.same_cells(r, s), e)) : {(c <> r) == (c <> _) : +List<S.Cell>}
      {==}

def shut_for(ds: +List<S.Drawing>, +top: Nat, +areas: +List<Nat>, +left: +List<S.Drawing>, +ss: +List<S.Cell>, y: Yes(S.listed(ds, ss)), +n: Yes(shut_all(ds, top, areas, left))) -> Yes(shut_boxes(S.cells(top, top), areas, left, ss)):
  match ds:
    case Nil{}:
      Empty.absurd(Yes(shut_boxes(S.cells(top, top), areas, left, ss)), A.false_true(y))
    case Con{S.Drawing{+cs}, +r}:
      S.either(S.same_cells(cs, ss), S.listed(r, ss), Yes(shut_boxes(S.cells(top, top), areas, left, ss)), y,
        +e => (%cells_same(cs, ss, e) : Yes(shut_boxes(S.cells(top, top), areas, left, _)) Pl.and_l(shut_boxes(S.cells(top, top), areas, left, cs), shut_all(r, top, areas, left), n)),
        z => shut_for(r, top, areas, left, ss, z, Pl.and_r(shut_boxes(S.cells(top, top), areas, left, cs), shut_all(r, top, areas, left), n)))

# The drawing of a print lies in its box.
def within_more(ss: +List<S.Cell>, +c: S.Cell, +cs: +List<S.Cell>, +h: Yes(within(ss, cs))) -> Yes(within(ss, c <> cs)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      Pl.and_i(S.same(c, s) || S.has(cs, s), within(r, c <> cs), PF.or_r(S.same(c, s), S.has(cs, s), Pl.and_l(S.has(cs, s), within(r, cs), h)), within_more(r, c, cs, Pl.and_r(S.has(cs, s), within(r, cs), h)))

def within_self(cs: +List<S.Cell>) -> Yes(within(cs, cs)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      Pl.and_i(S.same(c, c) || S.has(r, c), within(r, c <> r), PF.or_l(S.same(c, c), S.has(r, c), same_self(c)), within_more(r, c, r, within_self(r)))

def within_keep(b: Bool, +c: S.Cell, +acc: +List<S.Cell>, +cs: +List<S.Cell>, +x: Yes(S.has(cs, c)), +y: Yes(within(acc, cs))) -> Yes(within(S.keep(b, c, acc), cs)):
  match b:
    case True{}:
      Pl.and_i(S.has(cs, c), within(acc, cs), x, y)
    case False{}:
      y

def within_gather(qs: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>, +cs: +List<S.Cell>, +x: Yes(within(qs, cs)), +y: Yes(within(acc, cs))) -> Yes(within(S.gather(qs, us, p, q, acc), cs)):
  match qs:
    case Nil{}:
      y
    case Con{+c, +r}:
      within_gather(r, us, p, q, S.keep(S.corner_at(us, p, q, c), c, acc), cs, Pl.and_r(S.has(cs, c), within(r, cs), x), within_keep(S.corner_at(us, p, q, c), c, acc, cs, Pl.and_l(S.has(cs, c), within(r, cs), x), y))

def within_box(+tiles: +List<B.Tile>) -> Yes(within(S.drawing(tiles), S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))))):
  +cs = {S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))) : +List<S.Cell>}
  within_gather(cs, B.shift(tiles), S.base_x(tiles), S.base_y(tiles), Nil{}, cs, within_self(cs), {==})

# A print whose drawing is on the spare list, with a node at v and every smelter settled.
def shut_in(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +areas: +List<Nat>, +left: +List<S.Drawing>, +v: S.Cell, +n: Yes(S.node_in(tiles, v)), +i: Yes(S.has(S.cells(S.box_w(tiles), S.box_h(tiles)), v)), +a: Yes(B.apart(B.shift(tiles))),
    +two: Yes(Nat.is_le(2n, S.len(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)))), +y: Yes(shut(S.box_w(tiles), S.box_h(tiles), left, S.drawing(tiles))), al: Yes(all_settled(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))) -> Yes(S.listed(left, S.drawing(tiles))):
  +g = {none_two(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles)) : Bool}
  PF.or_no(g, S.listed(left, S.drawing(tiles)), Pl.not_i(g, +z =>
    S.either(S.taken(S.drawing(tiles), v), Bool.not(good_two(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), Empty, none_two_at(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, i, z), m => S.node_free(tiles, v, a, n, m),
      m => Pl.not_yes(good_two(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), m, Pl.and_i(Nat.is_le(2n, S.len(S.rims(S.cells(S.box_w(tiles), S.box_h(tiles)), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))), all_settled(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), two, al)))),
    S.second(within(S.drawing(tiles), S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles)))), g || S.listed(left, S.drawing(tiles)), y, within_box(tiles)))

def box_shut(+tiles: +List<B.Tile>, +top: Nat, +tt: Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>, +left: +List<S.Drawing>, +sh: Yes(shut_all(spare, top, areas, left)), +on: Yes(S.listed(spare, S.drawing(tiles))),
    +wx: Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))),
    +m: Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 27n))) -> Yes(shut(S.box_w(tiles), S.box_h(tiles), left, S.drawing(tiles))):
  +w = {S.box_w(tiles) : Nat}
  +h = {S.box_h(tiles) : Nat}
  +b = {B.bounds(tiles) : B.Bounds}
  +w2 = {S.two_side(b, Pl.X{}, wx) : Yes(Nat.is_le(2n, w))}
  +h2 = {S.two_side(b, Pl.Y{}, wy) : Yes(Nat.is_le(2n, h))}
  +ar = {(%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {Nat.is_le(_, 27n) == True{} : Bool} z) : Yes(Nat.is_le(Nat.mul(w, h), 27n))}
  shut_at(S.cells(top, top), areas, left, S.drawing(tiles), w, h,
    S.in_cells(top, top, w, h, A.lt_le_trans(0n, 2n, w, {==}, w2), A.le_trans(w, 13n, top, S.side_small(w, h, ar, h2, A.le_or_gt(w, 13n)), tt), A.lt_le_trans(0n, 2n, h, {==}, h2),
      A.le_trans(h, 13n, top, S.side_small(h, w, (%A.mul_comm(w, h) : {Nat.is_le(_, 27n) == True{} : Bool} ar), w2, A.le_or_gt(h, 13n)), tt)),
    (%Equal.sym(Nat, Nat.mul(w, h), PF.area_of(b), PF.area_sides(b)) : {B.has_nat(areas, _) == True{} : Bool} m), shut_for(spare, top, areas, left, S.drawing(tiles), on, sh))

# ---- From the limits of units to smelters ----

# One unit is 0.05 silicon a second, 30 to a smelter (Final.units). From is Top.From, word for word:
# a copy whose share is u units or more covers at least a tiles.
def From(+u: Nat, +a: Nat) -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> Yes(Nat.is_le(u, F.units(M.split(q, Nat.sub(n, 1n))))) ->
    L.works(q, d, n) -> Yes(Nat.is_le(a, F.area(d)))

def less_one(k: Nat) -> {Nat.sub(1n+k, 1n) == k : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      {==}

def halve(+a: Nat, +b: Nat, +h: Yes(Nat.is_le(Nat.add(a, a), Nat.add(b, b))), d: Yes(Nat.is_le(a, b)) | Yes(Nat.is_lt(b, a))) -> Yes(Nat.is_le(a, b)):
  match d:
    case Inl{z}:
      z
    case Inr{+z}:
      Empty.absurd(Yes(Nat.is_le(a, b)), A.lt_not_le(Nat.add(b, b), Nat.add(a, a),
        A.lt_le_trans(Nat.add(b, b), Nat.add(a, b), Nat.add(a, a), A.add_lt_add_r(b, a, b, z), A.add_le_add_l(a, b, a, A.lt_le(b, a, z))), h))

# Twice (30 m) v is (60 u) n m for v = n u.
def sixty(+u: Nat, +n: Nat, +m: Nat) -> {Nat.mul(Nat.mul(Nat.mul(60n, u), n), m) == Nat.mul(2n, Nat.mul(Nat.mul(30n, m), Nat.mul(n, u))) : Nat}:
  +v = {Nat.mul(n, u) : Nat}
  Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(60n, u), n), m), Nat.mul(m, Nat.mul(60n, v)), Nat.mul(2n, Nat.mul(Nat.mul(30n, m), v)),
    (%Equal.sym(Nat, Nat.mul(Nat.mul(60n, u), n), Nat.mul(60n, Nat.mul(u, n)), A.mul_assoc(60n, u, n)) : {Nat.mul(_, m) == Nat.mul(m, Nat.mul(60n, v)) : Nat}
     %A.mul_comm(n, u) : {Nat.mul(Nat.mul(60n, _), m) == Nat.mul(m, Nat.mul(60n, v)) : Nat} A.mul_comm(Nat.mul(60n, v), m)),
    Equal.sym(Nat, Nat.mul(2n, Nat.mul(Nat.mul(30n, m), v)), Nat.mul(m, Nat.mul(60n, v)),
      (%A.mul_assoc(2n, Nat.mul(30n, m), v) : {_ == Nat.mul(m, Nat.mul(60n, v)) : Nat}
       %A.mul_assoc(2n, 30n, m) : {Nat.mul(_, v) == Nat.mul(m, Nat.mul(60n, v)) : Nat}
       %A.mul_comm(m, 60n) : {Nat.mul(_, v) == Nat.mul(m, Nat.mul(60n, v)) : Nat}
       A.mul_assoc(m, 60n, v))))

def double(+a: Nat) -> {Nat.mul(a, 40n) == Nat.add(Nat.mul(a, 20n), Nat.mul(a, 20n)) : Nat}:
  A.mul_add(a, 20n, 20n)

# m makers in each of n copies make at most 30 m units a copy.
def units_cap(+a: Nat, +p: Nat, +e: Nat, +m: Nat, +h: Yes(Nat.is_le(Nat.mul(1n+a, 40n), Nat.mul(Nat.mul(Nat.mul(60n, 1n+p), 1n+e), m)))) -> Yes(Nat.is_le(F.units_of(Rate.Rate{1n+a, Nat.add(p, Nat.mul(e, 1n+p))}), Nat.mul(30n, m))):
  +r = {Nat.mul(Nat.mul(30n, m), Nat.mul(1n+e, 1n+p)) : Nat}
  +x = {Nat.mul(1n+a, 20n) : Nat}
  F.ceil_least(x, Nat.add(p, Nat.mul(e, 1n+p)), Nat.mul(30n, m), halve(x, r,
    (%double(1n+a) : Yes(Nat.is_le(_, Nat.add(r, r)))
     %A.add_zero(r) : Yes(Nat.is_le(Nat.mul(1n+a, 40n), Nat.add(r, _)))
     %sixty(1n+p, 1n+e, m) : Yes(Nat.is_le(Nat.mul(1n+a, 40n), _)) h), A.le_or_gt(x, r)))

def tens(+j: Nat, +m: Nat, +u: Nat, +x: Yes(Nat.is_le(1n+Nat.mul(30n, j), u)), +y: Yes(Nat.is_le(u, Nat.mul(30n, m))), d: Yes(Nat.is_le(1n+j, m)) | Yes(Nat.is_lt(m, 1n+j))) -> Yes(Nat.is_le(1n+j, m)):
  match d:
    case Inl{z}:
      z
    case Inr{+z}:
      Empty.absurd(Yes(Nat.is_le(1n+j, m)), A.lt_not_le(Nat.mul(30n, j), 1n+Nat.mul(30n, j), A.lt_succ(Nat.mul(30n, j)),
        A.le_trans(1n+Nat.mul(30n, j), Nat.mul(30n, m), Nat.mul(30n, j), A.le_trans(1n+Nat.mul(30n, j), u, Nat.mul(30n, m), x, y), A.mul_le_mul_l(30n, m, j, PF.lt_succ_e(m, j, z)))))

def makers_need(q: Rate.Request, n: Nat, +m: Nat, +j: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), +big: Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), am: Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, m))) -> Yes(Nat.is_le(1n+j, m)):
  match q n:
    case Rate.Request{Rate.Rate{0n, p}, c, s} n:
      Empty.absurd(Yes(Nat.is_le(1n+j, m)), A.false_true(want))
    case Rate.Request{w, c, s} 0n:
      Empty.absurd(Yes(Nat.is_le(1n+j, m)), A.false_true(pn))
    case Rate.Request{Rate.Rate{1n++a, +p}, +c, +s} 1n++e:
      tens(j, m, F.units_of(Rate.Rate{1n+a, Nat.add(p, Nat.mul(e, 1n+p))}), (%less_one(e) : Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units_of(Rate.Rate{1n+a, Nat.add(p, Nat.mul(_, 1n+p))}))) big),
        units_cap(a, p, e, m, am), A.le_or_gt(1n+j, m))

def lit_more(p: B.Part, +a: Nat, r: +List<B.Part>, h: Yes(Nat.is_le(a, PF.lit_ovens(r)))) -> Yes(Nat.is_le(Nat.add(M.ones(C.lit(Some{p})), a), PF.lit_ovens(p <> r))):
  match p:
    case B.Oven{True{}, g, f, ne}:
      h
    case B.Oven{False{}, g, f, ne}:
      h
    case B.Track{a0, a1, a2, a3, a4}:
      h
    case B.Hub{a0}:
      h
    case B.Cross{a0}:
      h
    case B.Span{a0, a1, a2, a3, a4}:
      h
    case B.Gate{a0, a1, a2}:
      h
    case B.Lifter{a0, a1, a2}:
      h
    case B.Stack{a0, a1, a2}:
      h
    case B.Sink{}:
      h
    case B.Fixed{}:
      h

def lits_pf(ps: +List<B.Part>, j: Nat) -> Yes(Nat.is_le(C.lits(ps, j), PF.lit_ovens(ps))):
  match ps j:
    case Nil{} 0n:
      {==}
    case Con{+p, +r} 0n:
      A.zero_le(PF.lit_ovens(p <> r))
    case Nil{} 1n+k:
      {==}
    case Con{+p, +r} 1n++k:
      lit_more(p, C.lits(r, k), r, lits_pf(r, k))

def plant_pf(p: B.Plant) -> {PF.lit_ovens(H.parts_of(p)) == PF.lit_plant(p) : Nat}:
  match p:
    case B.Plant{ps, fs}:
      {==}

def makers_pf(+d: B.Design) -> Yes(Nat.is_le(C.makers(d), PF.powered(d))):
  %plant_pf(B.compile(B.job(d))) : Yes(Nat.is_le(C.makers(d), _))
  A.le_trans(C.makers(d), C.lits(C.parts(d), C.own(d)), PF.lit_ovens(C.parts(d)), C.count_lit(d, C.own(d)), lits_pf(C.parts(d), C.own(d)))

# ---- What is left open ----

def Leaking(d: B.Design) -> Type:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      Leaky(tiles, ins, os)

# Every smelter of d is needed: one less cannot make the share of one of n copies.
def All_needed(+q: Rate.Request, +d: B.Design, +n: Nat) -> Data:
  Yes(Nat.is_le(1n+Nat.mul(30n, A.pred(S.smelters_of(d))), F.units(M.split(q, Nat.sub(n, 1n)))))

# If every smelter is needed, none is served by an unset unloader alone that also stands on an outlet.
def NoLeak() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> All_needed(q, d, n) -> L.works(q, d, n) -> Leaking(d) -> Empty

# Nor has it an inlet above 11 a second on a phase conveyor linked to the place two tiles outside (Chain.crossed).
def NoCross() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> All_needed(q, d, n) -> L.works(q, d, n) -> Yes(C.crossed(d)) -> Empty

# The ten drawings of S.left_22, in 11x2 and 2x11.
def Last() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> All_needed(q, d, n) -> L.works(q, d, n) -> Yes(S.listed(S.left_22(), S.drawing_of(d))) -> Empty

# ---- The drawings of a print that needs all of its smelters ----

def bits_map(-z: Type, -a: Bool, -b: Bool, h: Bits(z, a), f: Yes(a) -> Yes(b)) -> Bits(z, b):
  match h:
    case Inl{x}:
      Inl{x}
    case Inr{y}:
      Inr{f(y)}

def left_in(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +nc: Yes(Bool.not(C.crossed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +hk: Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +top: Nat, +tt: Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>, +left: +List<S.Drawing>, +sh: Yes(shut_all(spare, top, areas, left)), +on: Yes(S.listed(spare, S.drawing(tiles))), +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +m: Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 27n)), +v: S.Cell, +n: Yes(S.node_in(tiles, v)), +i: Yes(S.has(S.cells(S.box_w(tiles), S.box_h(tiles)), v)), +sm: Yes(Nat.is_lt(0n, B.smelters(tiles))), +so: Yes(B.some_outlet(os)), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +cc: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +cs: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))) -> Bits(Leaky(tiles, ins, os), S.listed(left, S.drawing(tiles))):
  +wx = {S.wide_two(tiles, Pl.X{}, sm) : Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles))))}
  +wy = {S.wide_two(tiles, Pl.Y{}, sm) : Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles))))}
  bits_map(Leaky(tiles, ins, os), all_settled(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), S.listed(left, S.drawing(tiles)), settle_all(S.drawing(tiles), w, h, tiles, ins, os, grid, q, lg, nc, hk, v, a, ok, n, ov, wx, wy, S.drawn(tiles)),
    al => shut_in(w, h, tiles, ins, os, grid, areas, left, v, n, i, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), S.rims_all(tiles, ins, os, v, a, n, wx, wy, so, ok, ov, cc, cs),
      box_shut(tiles, top, tt, areas, spare, left, sh, on, wx, wy, m, z), al))

def left_node(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +nc: Yes(Bool.not(C.crossed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +hk: Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +top: Nat, +tt: Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>, +left: +List<S.Drawing>, +sh: Yes(shut_all(spare, top, areas, left)), +on: Yes(S.listed(spare, S.drawing(tiles))), +a: Yes(B.apart(PF.ground(tiles, ins, os))),
    +m: Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 27n)), c: S.NodeCell(tiles), f: S.Facts(tiles, ins, os)) -> Bits(Leaky(tiles, ins, os), S.listed(left, S.drawing(tiles))):
  (+v, r) = c
  (+n, i) = r
  (+sm, f1) = f
  (+so, f2) = f1
  (+ok, f3) = f2
  (+ov, f4) = f3
  (+cc, cs) = f4
  left_in(w, h, tiles, ins, os, grid, q, lg, nc, hk, top, tt, areas, spare, left, sh, on, a, m, z, v, n, i, sm, so, ok, ov, cc, cs)

def left_for(+d: B.Design, +q: Rate.Request, +k: Nat, +top: Nat, +tt: Yes(Nat.is_le(13n, top)), +areas: +List<Nat>, +spare: +List<S.Drawing>, +left: +List<S.Drawing>, +cl: S.Clean(top, k, False{}, areas, spare), +sh: Yes(shut_all(spare, top, areas, left)),
    +lg: Yes(B.legal(d, q)), +nc: Yes(Bool.not(C.crossed(d))), +p: Yes(Nat.is_lt(0n, PF.powered(d))), +s: Yes(Nat.is_le(k, S.smelters_of(d))), +hk: Yes(Nat.is_le(S.smelters_of(d), C.makers(d))),
    +m: Yes(B.has_nat(areas, PF.area(d))), +z: Yes(Nat.is_le(PF.area(d), 27n))) -> Bits(Leaking(d), S.listed(left, S.drawing_of(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      +a = {Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), lg)) : Yes(B.apart(PF.ground(tiles, ins, os)))}
      left_node(w, h, tiles, ins, os, grid, q, lg, nc, hk, top, tt, areas, spare, left, sh, S.legal_met(e, q, top, tt, areas, k, False{}, spare, cl, lg, p, s, m, z, {==}), a, m, z,
        S.node_cell(tiles, S.node_find(tiles, S.node_some(w, h, tiles, ins, os, grid, a, p))), S.facts(w, h, tiles, ins, os, grid, q, Pl.and_r(B.placed(e), B.ports_ok(e, q), lg)))

def pred_down(s: Nat, +j: Nat, h: Yes(Nat.is_le(s, 1n+j))) -> Yes(Nat.is_le(A.pred(s), j)):
  match s:
    case 0n:
      A.zero_le(j)
    case 1n+k:
      h

def end_with(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +j: Nat, +big: Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +left: +List<S.Drawing>, +al: All_needed(q, d, n), leak: NoLeak(), last: All_needed(q, d, n) -> L.works(q, d, n) -> Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n), f: Bits(Leaking(d), S.listed(left, S.drawing_of(d)))) -> Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match f:
    case Inl{x}:
      Empty.absurd(Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), leak(q, d, n, want, pn, al, w, x))
    case Inr{y}:
      Empty.absurd(Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), last(al, w, y))

def small_area(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +j: Nat, +big: Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> Yes(Bool.not(C.crossed(d))) -> Yes(Nat.is_lt(0n, PF.powered(d))) -> Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> Yes(Nat.is_le(PF.area(d), 27n)) -> Bits(Leaking(d), S.listed(left, S.drawing_of(d))), +lg: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: Yes(Nat.is_le(1n+j, C.makers(d))), +al: All_needed(q, d, n), +sx: Yes(Nat.is_le(S.smelters_of(d), 1n+j)), +nc: Yes(Bool.not(C.crossed(d))), leak: NoLeak(), last: All_needed(q, d, n) -> L.works(q, d, n) -> Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n), c: Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))) | Yes(Nat.is_lt(PF.area(d), Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len)))) -> Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match c:
    case Inl{z}:
      z
    case Inr{+z}:
      +pw = {A.le_trans(1n+j, C.makers(d), PF.powered(d), hm, makers_pf(d)) : Yes(Nat.is_le(1n+j, PF.powered(d)))}
      +p0 = {A.lt_le_trans(0n, 1n+j, PF.powered(d), {==}, pw) : Yes(Nat.is_lt(0n, PF.powered(d)))}
      end_with(q, d, n, want, pn, j, big, len, left, al, leak, last, w,
        met(lg, nc, p0, A.le_trans(1n+j, PF.powered(d), S.smelters_of(d), pw, S.powered_some(d)),
          A.le_trans(S.smelters_of(d), 1n+j, C.makers(d), sx, hm), S.upto_has(len, Nat.add(Nat.mul(4n, 1n+j), 3n), PF.area(d), S.at_least(M.split(q, Nat.sub(n, 1n)), d, 1n+j, A.zero_le(j), pw, lg), z),
          PF.lt_succ_e(PF.area(d), 27n, A.lt_le_trans(PF.area(d), Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n, z, small))))

def pred_least(+s: Nat, +j: Nat, +u: Nat, +b: Yes(Nat.is_le(1n+Nat.mul(30n, j), u)), +h: Yes(Nat.is_le(s, 1n+j))) -> Yes(Nat.is_le(1n+Nat.mul(30n, A.pred(s)), u)):
  A.le_trans(1n+Nat.mul(30n, A.pred(s)), 1n+Nat.mul(30n, j), u, A.mul_le_mul_l(30n, A.pred(s), j, pred_down(s, j, h)), b)

def exact_go(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +j: Nat, +big: Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> Yes(Bool.not(C.crossed(d))) -> Yes(Nat.is_lt(0n, PF.powered(d))) -> Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> Yes(Nat.is_le(PF.area(d), 27n)) -> Bits(Leaking(d), S.listed(left, S.drawing_of(d))), +lg: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: Yes(Nat.is_le(1n+j, C.makers(d))), +sx: Yes(Nat.is_le(S.smelters_of(d), 1n+j)), +al: All_needed(q, d, n), cross: NoCross(), leak: NoLeak(), last: All_needed(q, d, n) -> L.works(q, d, n) -> Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n), c: Yes(C.crossed(d)) | Yes(Bool.not(C.crossed(d)))) -> Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match c:
    case Inl{y}:
      Empty.absurd(Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), cross(q, d, n, want, pn, al, w, y))
    case Inr{+y}:
      small_area(q, d, n, want, pn, j, big, len, small, left, met, lg, hm, al, sx, y, leak, last, w, A.le_or_gt(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d)))

def exact(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +j: Nat, +big: Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> Yes(Bool.not(C.crossed(d))) -> Yes(Nat.is_lt(0n, PF.powered(d))) -> Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> Yes(Nat.is_le(PF.area(d), 27n)) -> Bits(Leaking(d), S.listed(left, S.drawing_of(d))), +lg: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: Yes(Nat.is_le(1n+j, C.makers(d))), +sx: Yes(Nat.is_le(S.smelters_of(d), 1n+j)), cross: NoCross(), leak: NoLeak(), last: All_needed(q, d, n) -> L.works(q, d, n) -> Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n), c: Yes(C.crossed(d)) | Yes(Bool.not(C.crossed(d)))) -> Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  +al = {pred_least(S.smelters_of(d), j, F.units(M.split(q, Nat.sub(n, 1n))), big, sx) : All_needed(q, d, n)}
  exact_go(q, d, n, want, pn, j, big, len, small, left, met, lg, hm, sx, al, cross, leak, last, w, c)

def sized(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +j: Nat, +big: Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> Yes(Bool.not(C.crossed(d))) -> Yes(Nat.is_lt(0n, PF.powered(d))) -> Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> Yes(Nat.is_le(PF.area(d), 27n)) -> Bits(Leaking(d), S.listed(left, S.drawing_of(d))), +lg: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hm: Yes(Nat.is_le(1n+j, C.makers(d))), more: Yes(Nat.is_le(1n+j, PF.powered(d))) -> Yes(Nat.is_le(2n+j, S.smelters_of(d))) -> L.works(q, d, n) -> Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), cross: NoCross(), leak: NoLeak(), last: All_needed(q, d, n) -> L.works(q, d, n) -> Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n),
    c: Yes(Nat.is_le(2n+j, S.smelters_of(d))) | Yes(Nat.is_lt(S.smelters_of(d), 2n+j))) -> Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match c:
    case Inl{y}:
      more(A.le_trans(1n+j, C.makers(d), PF.powered(d), hm, makers_pf(d)), y, w)
    case Inr{+y}:
      exact(q, d, n, want, pn, j, big, len, small, left, met, lg, hm, PF.lt_succ_e(S.smelters_of(d), 1n+j, y), cross, leak, last, w, Pl.decide(C.crossed(d)))

def not_worked(+q: Rate.Request, +d: B.Design, +n: Nat, +z: Yes(Bool.not((B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d))))), h: C.Worked(q, d, n)) -> Empty:
  (x, y) = h
  Pl.not_yes((B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d))), z, Pl.and_i(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)), x, y))

def limit_go(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +j: Nat, +big: Yes(Nat.is_le(1n+Nat.mul(30n, j), F.units(M.split(q, Nat.sub(n, 1n))))), +len: Nat, +small: Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 28n)), +left: +List<S.Drawing>, met: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) -> Yes(Bool.not(C.crossed(d))) -> Yes(Nat.is_lt(0n, PF.powered(d))) -> Yes(Nat.is_le(1n+j, S.smelters_of(d))) -> Yes(Nat.is_le(S.smelters_of(d), C.makers(d))) -> Yes(B.has_nat(S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), PF.area(d))) -> Yes(Nat.is_le(PF.area(d), 27n)) -> Bits(Leaking(d), S.listed(left, S.drawing_of(d))), more: Yes(Nat.is_le(1n+j, PF.powered(d))) -> Yes(Nat.is_le(2n+j, S.smelters_of(d))) -> L.works(q, d, n) -> Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), cross: NoCross(), leak: NoLeak(), last: All_needed(q, d, n) -> L.works(q, d, n) -> Yes(S.listed(left, S.drawing_of(d))) -> Empty, w: L.works(q, d, n),
    c: Yes((B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))) | Yes(Bool.not((B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))) -> Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))):
  match c:
    case Inl{+y}:
      sized(q, d, n, want, pn, j, big, len, small, left, met, Pl.and_l(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)), y), makers_need(q, n, C.makers(d), j, want, pn, big, Pl.and_r(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)), y)), more, cross, leak, last, w, A.le_or_gt(2n+j, S.smelters_of(d)))
    case Inr{+y}:
      Empty.absurd(Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), PF.area(d))), not_worked(q, d, n, y, C.worked(q, d, n, w)))

# ---- The limits ----
# A share of 61 units needs 3 smelters, one of 91 needs 4, one of 121 needs 5.
# spare_k: every drawing of k smelters with room for a node and two ports, in the areas below the limit.

def area_two(b: B.Bounds) -> {PF.area_of(b) == F.area_of(b) : Nat}:
  match b:
    case B.Bounds{l, o, r, t}:
      {==}

def area_as(+a: Nat, d: B.Design, h: Yes(Nat.is_le(a, PF.area(d)))) -> Yes(Nat.is_le(a, F.area(d))):
  match d:
    case B.Design{B.Layout{w, h2, +tiles}, ins, os, grid}:
      %area_two(B.bounds(tiles)) : Yes(Nat.is_le(a, _))
      h

def spare_3() -> +List<S.Drawing>:
  [S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{7n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{2n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{3n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{1n, 2n}, S.Cell{3n, 3n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 6n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 7n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}]},
    S.Drawing{[S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}]}]

def spare_3_all() -> S.Clean(13n, 3n, False{}, S.upto(3n, 15n), spare_3()):
  {==}

def spare_3_shut() -> Yes(shut_all(spare_3(), 13n, S.upto(3n, 15n), Nil{})):
  {==}

def from_three(leak: NoLeak(), cross: NoCross()) -> From(61n, 18n):
  +q => +d => +n => +want => +pn => +big => w => area_as(18n, d, limit_go(q, d, n, want, pn, 2n, big, 3n, {==}, Nil{}, lg => nc => p => s => hk => +m => z => left_for(d, M.split(q, Nat.sub(n, 1n)), 3n, 13n, {==}, S.upto(3n, 15n), spare_3(), Nil{}, spare_3_all(), spare_3_shut(), lg, nc, p, s, hk, m, z),
    +p => +s => v => more_three(q, d, n, p, s, v), cross, leak, al => v => y => A.false_true(y), w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))

def spare_4() -> +List<S.Drawing>:
  [S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{8n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{9n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{2n, 3n}, S.Cell{4n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{2n, 3n}, S.Cell{4n, 3n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{2n, 3n}, S.Cell{4n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{3n, 3n}, S.Cell{1n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 3n}, S.Cell{3n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{1n, 2n}, S.Cell{3n, 3n}, S.Cell{1n, 4n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{3n, 2n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 8n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 6n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 6n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 3n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]}]

def spare_4_all() -> S.Clean(13n, 4n, False{}, S.upto(5n, 19n), spare_4()):
  {==}

def spare_4_shut() -> Yes(shut_all(spare_4(), 13n, S.upto(5n, 19n), S.left_22())):
  {==}

def from_four(leak: NoLeak(), cross: NoCross(), last: Last()) -> From(91n, 24n):
  +q => +d => +n => +want => +pn => +big => w => area_as(24n, d, limit_go(q, d, n, want, pn, 3n, big, 5n, {==}, S.left_22(), lg => nc => p => s => hk => +m => z => left_for(d, M.split(q, Nat.sub(n, 1n)), 4n, 13n, {==}, S.upto(5n, 19n), spare_4(), S.left_22(), spare_4_all(), spare_4_shut(), lg, nc, p, s, hk, m, z),
    +p => +s => v => more_four(q, d, n, p, s, v), cross, leak, al => v => y => last(q, d, n, want, pn, al, v, y), w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))

def spare_5() -> +List<S.Drawing>:
  [S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{8n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{9n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{11n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{1n, 3n}, S.Cell{5n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{2n, 3n}, S.Cell{4n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{2n, 3n}, S.Cell{5n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{3n, 3n}, S.Cell{5n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 2n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{5n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{5n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 3n}, S.Cell{5n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{5n, 3n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{5n, 3n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{5n, 3n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{1n, 2n}, S.Cell{3n, 3n}, S.Cell{5n, 3n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{5n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{1n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{2n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{3n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 4n}, S.Cell{1n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{3n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{2n, 3n}, S.Cell{1n, 5n}, S.Cell{3n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{3n, 3n}, S.Cell{1n, 4n}, S.Cell{3n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{3n, 3n}, S.Cell{1n, 5n}, S.Cell{3n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 3n}, S.Cell{3n, 4n}, S.Cell{1n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{3n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{1n, 5n}, S.Cell{3n, 5n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{1n, 5n}, S.Cell{3n, 5n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{1n, 2n}, S.Cell{3n, 3n}, S.Cell{1n, 4n}, S.Cell{3n, 5n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{1n, 2n}, S.Cell{3n, 3n}, S.Cell{1n, 5n}, S.Cell{3n, 5n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{1n, 5n}, S.Cell{3n, 5n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 8n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 9n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 6n}, S.Cell{1n, 9n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 9n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 9n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 11n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{8n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{9n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{5n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{10n, 1n}, S.Cell{12n, 1n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 8n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 9n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 6n}, S.Cell{1n, 9n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 6n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 3n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 9n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 4n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 5n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 9n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 5n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 2n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 9n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 7n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 3n}, S.Cell{1n, 5n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 3n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]},
    S.Drawing{[S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{1n, 8n}, S.Cell{1n, 10n}, S.Cell{1n, 12n}]}]

def spare_5_all() -> S.Clean(13n, 5n, False{}, [24n, 26n], spare_5()):
  {==}

def spare_5_shut() -> Yes(shut_all(spare_5(), 13n, [24n, 26n], Nil{})):
  {==}

# The odd areas are SharedSize.seen_5_odd; the kernel runs out of fuel on all five at once.
def fives_go(a: Bool, b: Bool, c: Bool, d: Bool, e: Bool, h: Yes(a || (b || (c || (d || (e || False{})))))) -> Yes(b || (d || False{})) | Yes(a || (c || (e || False{}))):
  match a b c d e:
    case True{} b c d e:
      Inr{{==}}
    case False{} True{} c d e:
      Inl{{==}}
    case False{} False{} True{} d e:
      Inr{{==}}
    case False{} False{} False{} True{} e:
      Inl{{==}}
    case False{} False{} False{} False{} True{}:
      Inr{{==}}
    case False{} False{} False{} False{} False{}:
      Inr{h}

def fives_two(+a: Nat, h: Yes(B.has_nat(S.upto(5n, 23n), a))) -> Yes(B.has_nat([24n, 26n], a)) | Yes(B.has_nat([23n, 25n, 27n], a)):
  fives_go(Nat.is_eq(23n, a), Nat.is_eq(24n, a), Nat.is_eq(25n, a), Nat.is_eq(26n, a), Nat.is_eq(27n, a), h)

def left_five(+d: B.Design, +q: Rate.Request, +lg: Yes(B.legal(d, q)), +nc: Yes(Bool.not(C.crossed(d))), +p: Yes(Nat.is_lt(0n, PF.powered(d))), +s: Yes(Nat.is_le(5n, S.smelters_of(d))), +hk: Yes(Nat.is_le(S.smelters_of(d), C.makers(d))),
    m: Yes(B.has_nat(S.upto(5n, 23n), PF.area(d))), +z: Yes(Nat.is_le(PF.area(d), 27n)), c: Yes(B.has_nat([24n, 26n], PF.area(d))) | Yes(B.has_nat([23n, 25n, 27n], PF.area(d)))) -> Bits(Leaking(d), S.listed(Nil{}, S.drawing_of(d))):
  match c:
    case Inl{+x}:
      left_for(d, q, 5n, 13n, {==}, [24n, 26n], spare_5(), Nil{}, spare_5_all(), spare_5_shut(), lg, nc, p, s, hk, x, z)
    case Inr{+x}:
      Inr{S.legal_met(d, q, 13n, {==}, [23n, 25n, 27n], 5n, False{}, Nil{}, S.seen_5_odd(), lg, p, s, x, z, {==})}

def from_five(leak: NoLeak(), cross: NoCross()) -> From(121n, 28n):
  +q => +d => +n => +want => +pn => +big => w => area_as(28n, d, limit_go(q, d, n, want, pn, 4n, big, 5n, {==}, Nil{}, lg => nc => p => s => hk => +m => z => left_five(d, M.split(q, Nat.sub(n, 1n)), lg, nc, p, s, hk, m, z, fives_two(PF.area(d), m)),
    +p => +s => v => more_five(q, d, n, p, s, v), cross, leak, al => v => y => A.false_true(y), w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))
