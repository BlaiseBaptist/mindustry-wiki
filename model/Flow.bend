import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./Timing.bend as T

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
