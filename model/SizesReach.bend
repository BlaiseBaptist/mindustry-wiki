import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./LeakFeeds.bend as Fe
import ./LeakMouth.bend as Mo
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Timing.bend as T
import ./Yield.bend as Y

# A smelter with power has a node whose laser reaches it: less than 6 tiles from the node's
# centre to the smelter's edge. PortFacts shows that a node feeds it, by a link or by touching.
# Here: a link of a node to a smelter is only ever made within the laser's range.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Links are within range ----

def laser_at(m: Maybe<&2, B.Tile>, n: Maybe<&2, B.Tile>) -> Bool:
  match m n:
    case Some{p} Some{q}:
      B.laser(p, q)
    case Some{p} None{}:
      False{}
    case None{} n:
      False{}

# If tile i is a smelter that stands in row j, then j's laser reaches it.
def beam(+all: +List<B.Tile>, +rs: +List<B.Row>, +j: Nat, +i: Nat) -> Bool:
  PF.imp(Bool.and(PF.sm_at(all, i), PF.has(rs, j, i)), laser_at(PF.at(all, j), PF.at(all, i)))

def beam_un(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +j: Nat, +i: Nat, +g: Yes(beam(all, rs, j, i))) -> Yes(beam(all, B.unlink(rs, a, b), j, i)):
  PF.imp_i(Bool.and(PF.sm_at(all, i), PF.has(B.unlink(rs, a, b), j, i)), laser_at(PF.at(all, j), PF.at(all, i)), +w =>
    PF.imp_e(Bool.and(PF.sm_at(all, i), PF.has(rs, j, i)), laser_at(PF.at(all, j), PF.at(all, i)), g,
      Pl.and_i(PF.sm_at(all, i), PF.has(rs, j, i), Pl.and_l(PF.sm_at(all, i), PF.has(B.unlink(rs, a, b), j, i), w),
        PF.un_sub(rs, a, b, j, i, Pl.and_r(PF.sm_at(all, i), PF.has(B.unlink(rs, a, b), j, i), w)))))

def beam_new(+all: +List<B.Tile>, +a: Nat, +b: Nat, +j: Nat, +i: Nat, +s: Yes(PF.sm_at(all, i)), f: Yes(PF.sm_at(all, b)) -> Yes(laser_at(PF.at(all, a), PF.at(all, b))),
    +e: {j == a : Nat}, +h: {b == i : Nat}) -> Yes(laser_at(PF.at(all, j), PF.at(all, i))):
  %h : Yes(laser_at(PF.at(all, j), PF.at(all, _)))
  %Equal.sym(Nat, j, a, e) : Yes(laser_at(PF.at(all, _), PF.at(all, b)))
  f((%Equal.sym(Nat, b, i, h) : Yes(PF.sm_at(all, _)) s))

def beam_mid(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +j: Nat, +i: Nat, +s: Yes(PF.sm_at(all, i)), +g: Yes(beam(all, rs, j, i)),
    f: Yes(PF.sm_at(all, b)) -> Yes(laser_at(PF.at(all, a), PF.at(all, b))), m: PF.Made(rs, a, b, j, i)) -> Yes(laser_at(PF.at(all, j), PF.at(all, i))):
  match m:
    case Inl{h}:
      PF.imp_e(Bool.and(PF.sm_at(all, i), PF.has(rs, j, i)), laser_at(PF.at(all, j), PF.at(all, i)), g, Pl.and_i(PF.sm_at(all, i), PF.has(rs, j, i), s, h))
    case Inr{p}:
      (e, h) = p
      beam_new(all, a, b, j, i, s, f, e, h)

def beam_top(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +j: Nat, +i: Nat, +s: Yes(PF.sm_at(all, i)), +n: Yes(PF.nd_at(all, a)), +g: Yes(beam(all, rs, j, i)),
    f: Yes(PF.sm_at(all, b)) -> Yes(laser_at(PF.at(all, a), PF.at(all, b))), m: PF.Made(PF.add(rs, a, b), b, a, j, i)) -> Yes(laser_at(PF.at(all, j), PF.at(all, i))):
  match m:
    case Inl{h}:
      beam_mid(all, rs, a, b, j, i, s, g, f, PF.add_e(rs, a, b, j, i, h))
    case Inr{p}:
      (e, h) = p
      Empty.absurd(Yes(laser_at(PF.at(all, j), PF.at(all, i))), PF.not_both(PF.at(all, a), (%Equal.sym(Nat, a, i, h) : Yes(PF.sm_at(all, _)) s), n))

def beam_link(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +j: Nat, +i: Nat, +n: Yes(PF.nd_at(all, a)), +g: Yes(beam(all, rs, j, i)),
    f: Yes(PF.sm_at(all, b)) -> Yes(laser_at(PF.at(all, a), PF.at(all, b)))) -> Yes(beam(all, B.link(rs, a, b), j, i)):
  PF.imp_i(Bool.and(PF.sm_at(all, i), PF.has(B.link(rs, a, b), j, i)), laser_at(PF.at(all, j), PF.at(all, i)), +w =>
    beam_top(all, rs, a, b, j, i, Pl.and_l(PF.sm_at(all, i), PF.has(B.link(rs, a, b), j, i), w), n, g, f,
      PF.add_e(PF.add(rs, a, b), b, a, j, i, Pl.and_r(PF.sm_at(all, i), PF.has(B.link(rs, a, b), j, i), w))))

# What find names stands at that place.
def Spotted(-all: +List<B.Tile>, m: Maybe<&2, B.Spot>) -> Data:
  match m:
    case None{}:
      Yes(True{})
    case Some{B.Spot{k, t}}:
      {PF.at(all, k) == Some{t} : Maybe<&2, B.Tile>}

def hit_is(yes: Bool, -all: +List<B.Tile>, +k: Nat, +t: B.Tile, -rest: Unit -> Maybe<&2, B.Spot>, e: {PF.at(all, k) == Some{t} : Maybe<&2, B.Tile>}, r: Spotted(all, rest(Unit{}))) ->
    Spotted(all, B.hit(yes, k, t, rest)):
  match yes:
    case True{}:
      e
    case False{}:
      r

def find_is(ts: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +x: Nat, +y: Nat, +e: {PF.from(all, k) == ts : +List<B.Tile>}) -> Spotted(all, B.find(ts, k, x, y)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      hit_is(B.covers(t, x, y), all, k, t, u => B.find(r, 1n+k, x, y), PF.here(all, k, t, r, e), find_is(r, 1n+k, all, x, y, PF.next(all, k, t, r, e)))

def own_laser(+pa: B.Tile, +q: B.Tile, +s: Yes(PF.sm(q)), d: Yes(B.laser(pa, q)) | Yes(B.is_node(B.block_of(q)) && B.laser(q, pa))) -> Yes(B.laser(pa, q)):
  match d:
    case Inl{z}:
      z
    case Inr{z}:
      Empty.absurd(Yes(B.laser(pa, q)), PF.sm_not_nd(B.block_of(q), s, Pl.and_l(B.is_node(B.block_of(q)), B.laser(q, pa), z)))

def fits_laser(+rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +b: Nat, +q: B.Tile, +y: Yes(PF.fits(rs, a, pa, b, q)), +s: Yes(PF.sm(q))) -> Yes(B.laser(pa, q)):
  +l = {(B.laser(pa, q) || (B.is_node(B.block_of(q)) && B.laser(q, pa))) : Bool}
  +r = {(PF.imp(PF.nd(q), PF.room(rs, b, a)) && Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n)) : Bool}
  own_laser(pa, q, s, PF.or_e(B.laser(pa, q), B.is_node(B.block_of(q)) && B.laser(q, pa),
    Pl.and_l(l, r, Pl.and_r(B.has_power(B.block_of(q)), l && r, Pl.and_r(Bool.not(Nat.is_eq(a, b)), B.has_power(B.block_of(q)) && (l && r), y)))))

def lasers(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +b: Nat, +q: B.Tile, +ea: {PF.at(all, a) == Some{pa} : Maybe<&2, B.Tile>}, +eb: {PF.at(all, b) == Some{q} : Maybe<&2, B.Tile>},
    +y: Yes(PF.fits(rs, a, pa, b, q)), +s: Yes(PF.sm_at(all, b))) -> Yes(laser_at(PF.at(all, a), PF.at(all, b))):
  %Equal.sym(Maybe<&2, B.Tile>, PF.at(all, a), Some{pa}, ea) : Yes(laser_at(_, PF.at(all, b)))
  %Equal.sym(Maybe<&2, B.Tile>, PF.at(all, b), Some{q}, eb) : Yes(laser_at(Some{pa}, _))
  fits_laser(rs, a, pa, b, q, y, (%eb : Yes(PF.sm_of(_)) s))

def beam_toggle(undo: Bool, ok: Bool, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +j: Nat, +i: Nat, +g: Yes(beam(all, rs, j, i)), f: Yes(ok) -> Yes(beam(all, B.link(rs, a, b), j, i))) ->
    Yes(beam(all, B.toggle_go(undo, ok, rs, a, b), j, i)):
  match undo ok:
    case True{} True{}:
      beam_un(all, rs, a, b, j, i, g)
    case True{} False{}:
      beam_un(all, rs, a, b, j, i, g)
    case False{} True{}:
      f({==})
    case False{} False{}:
      g

def beam_relink(hit: Maybe<&2, B.Spot>, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +tx: Nat, +ty: Nat, +j: Nat, +i: Nat, +g: Yes(beam(all, rs, j, i)),
    +n: Yes(PF.nd_at(all, a)), +ea: {PF.at(all, a) == Some{pa} : Maybe<&2, B.Tile>}, +s: Spotted(all, hit)) -> Yes(beam(all, B.relink(hit, rs, a, pa, tx, ty), j, i)):
  match hit:
    case None{}:
      g
    case Some{B.Spot{+b, +q}}:
      beam_toggle(B.own_tile(q, tx, ty) && B.has_nat(B.row_at(rs, a), b), PF.fits(rs, a, pa, b, q), all, rs, a, b, j, i, g,
        +y => beam_link(all, rs, a, b, j, i, n, g, +z => lasers(all, rs, a, pa, b, q, ea, s, y, z)))

def beam_clear(olds: +List<Nat>, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +j: Nat, +i: Nat, g: Yes(beam(all, rs, j, i))) -> Yes(beam(all, B.clear(olds, rs, a), j, i)):
  match olds:
    case Nil{}:
      g
    case Con{+x, r}:
      beam_clear(r, all, B.unlink(rs, a, x), a, j, i, beam_un(all, rs, a, x, j, i, g))

def beam_links(ks: +List<Game.Link>, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +j: Nat, +i: Nat, g: Yes(beam(all, rs, j, i)), +n: Yes(PF.nd_at(all, a)),
    +ea: {PF.at(all, a) == Some{pa} : Maybe<&2, B.Tile>}) -> Yes(beam(all, B.node_links(ks, all, rs, a, pa), j, i)):
  match ks:
    case Nil{}:
      g
    case Con{Game.Link{+tx, +ty}, r}:
      beam_links(r, all, B.relink(B.find(all, 0n, tx, ty), rs, a, pa, tx, ty), a, pa, j, i,
        beam_relink(B.find(all, 0n, tx, ty), all, rs, a, pa, tx, ty, j, i, g, n, ea, find_is(all, 0n, all, tx, ty, {==})), n, ea)

def beam_one(ks: Maybe<&2, +List<Game.Link>>, +all: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +t: B.Tile, +j: Nat, +i: Nat, +e: {PF.at(all, k) == Some{t} : Maybe<&2, B.Tile>},
    f: Yes(PF.is_links(ks)) -> Yes(PF.nd(t)), g: Yes(beam(all, rs, j, i))) -> Yes(beam(all, B.wire_one(ks, all, rs, k, t), j, i)):
  match ks:
    case None{}:
      g
    case Some{ls}:
      beam_links(ls, all, B.clear(B.row_at(rs, k), rs, k), k, t, j, i, beam_clear(B.row_at(rs, k), all, rs, k, j, i, g), PF.nd_at_i(all, k, t, e, f({==})), e)

def beam_wire(ps: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +rs: +List<B.Row>, +j: Nat, +i: Nat, +e: {PF.from(all, k) == ps : +List<B.Tile>}, g: Yes(beam(all, rs, j, i))) ->
    Yes(beam(all, B.wire(ps, k, all, rs), j, i)):
  match ps:
    case Nil{}:
      g
    case Con{+t, +r}:
      beam_wire(r, 1n+k, all, B.wire_one(B.node_of(t), all, rs, k, t), j, i, PF.next(all, k, t, r, e),
        beam_one(B.node_of(t), all, rs, k, t, j, i, PF.here(all, k, t, r, e), y => PF.node_links_nd(t, y), g))

def beamed(+all: +List<B.Tile>, +j: Nat, +i: Nat) -> Yes(beam(all, PF.wires(all), j, i)):
  beam_wire(all, 0n, all, B.no_rows(all), j, i, {==},
    PF.imp_i(Bool.and(PF.sm_at(all, i), PF.has(B.no_rows(all), j, i)), laser_at(PF.at(all, j), PF.at(all, i)), y =>
      Empty.absurd(Yes(laser_at(PF.at(all, j), PF.at(all, i))), A.false_true(
        PF.has_to(B.row_at(B.no_rows(all), j), Nil{}, i, PF.no_rows_at(all, j), Pl.and_r(PF.sm_at(all, i), PF.has(B.no_rows(all), j, i), y))))))

# ---- A node that touches a smelter reaches it too ----

def sq_small(n: Nat, +y: Yes(Nat.is_le(n, 2n))) -> Yes(Nat.is_le(B.square(n), 4n)):
  match n:
    case 0n:
      {==}
    case 1n+0n:
      {==}
    case 1n+1n+0n:
      {==}
    case 1n+1n+1n+m:
      Empty.absurd(Yes(Nat.is_le(B.square(3n+m), 4n)), A.false_true(y))

def sub_by(a: Nat, b: Nat, +c: Nat, y: Yes(Nat.is_le(a, Nat.add(b, c)))) -> Yes(Nat.is_le(Nat.sub(a, b), c)):
  match a b:
    case a 0n:
      (%Equal.sym(Nat, Nat.sub(a, 0n), a, Pl.sub_zero(a)) : Yes(Nat.is_le(_, c)) y)
    case 0n 1n+q:
      A.zero_le(c)
    case 1n+p 1n+q:
      sub_by(p, q, c, y)

# On one axis the node lies along the smelter or right beside it.
def gap_small(+p: Nat, +q: Nat, h: Yes(Nat.is_le(q, 1n+p)) & Yes(Nat.is_le(p, 2n+q))) -> Yes(Nat.is_le(B.gap(Nat.add(Nat.mul(2n, p), 1n), q, 2n), 2n)):
  (a, b) = h
  +c = {Nat.add(Nat.mul(2n, p), 1n) : Nat}
  A.add_le_add(Nat.sub(Nat.mul(2n, q), c), 1n, Nat.sub(c, Nat.mul(2n, Nat.add(q, 2n))), 1n,
    sub_by(Nat.mul(2n, q), c, 1n, T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.K{1n}}, T.K{1n}}},
      [T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}], [q, p], (A.mul_le_mul_l(2n, q, 1n+p, a), Unit{}), {==})),
    sub_by(c, Nat.mul(2n, Nat.add(q, 2n)), 1n, T.lin(T.Claim{T.Plus{T.Times{2n, T.V{1n}}, T.K{1n}}, T.Plus{T.Times{2n, T.Plus{T.V{0n}, T.K{2n}}}, T.K{1n}}},
      [T.Claim{T.Times{2n, T.V{1n}}, T.Times{2n, T.Plus{T.K{2n}, T.V{0n}}}}], [q, p], (A.mul_le_mul_l(2n, p, 2n+q, b), Unit{}), {==})))

def Along(-p: Nat, -q: Nat) -> Type:
  Yes(Nat.is_le(q, 1n+p)) & Yes(Nat.is_le(p, 2n+q))

def along_in(+p: Nat, +q: Nat, +y: Yes(Nat.is_lt(p, Nat.add(q, 2n)) && Nat.is_lt(q, Nat.add(p, 1n)))) -> Along(p, q):
  +u = {A.succ_le_of_lt(p, Nat.add(q, 2n), Pl.and_l(Nat.is_lt(p, Nat.add(q, 2n)), Nat.is_lt(q, Nat.add(p, 1n)), y)) : Yes(Nat.is_le(1n+p, Nat.add(q, 2n)))}
  +v = {A.succ_le_of_lt(q, Nat.add(p, 1n), Pl.and_r(Nat.is_lt(p, Nat.add(q, 2n)), Nat.is_lt(q, Nat.add(p, 1n)), y)) : Yes(Nat.is_le(1n+q, Nat.add(p, 1n)))}
  (T.lin(T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{0n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{0n}, T.K{1n}}}], [p, q], (v, Unit{}), {==}),
   T.lin(T.Claim{T.V{0n}, T.Plus{T.K{2n}, T.V{1n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{2n}}}], [p, q], (u, Unit{}), {==}))

def along_low(+p: Nat, +q: Nat, y: Yes(Nat.is_eq(q, Nat.add(p, 1n)))) -> Along(p, q):
  +e = {A.eq_of_is_eq(q, Nat.add(p, 1n), y) : {q == Nat.add(p, 1n) : Nat}}
  +g = {A.le_of_eq(q, Nat.add(p, 1n), e) : Yes(Nat.is_le(q, Nat.add(p, 1n)))}
  +f = {A.le_of_eq(Nat.add(p, 1n), q, Equal.sym(Nat, q, Nat.add(p, 1n), e)) : Yes(Nat.is_le(Nat.add(p, 1n), q))}
  (T.lin(T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{0n}, T.K{1n}}}], [p, q], (g, Unit{}), {==}),
   T.lin(T.Claim{T.V{0n}, T.Plus{T.K{2n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}], [p, q], (f, Unit{}), {==}))

def along_high(+p: Nat, +q: Nat, y: Yes(Nat.is_eq(Nat.add(q, 2n), p))) -> Along(p, q):
  +e = {A.eq_of_is_eq(Nat.add(q, 2n), p, y) : {Nat.add(q, 2n) == p : Nat}}
  +g = {A.le_of_eq(Nat.add(q, 2n), p, e) : Yes(Nat.is_le(Nat.add(q, 2n), p))}
  +f = {A.le_of_eq(p, Nat.add(q, 2n), Equal.sym(Nat, Nat.add(q, 2n), p, e)) : Yes(Nat.is_le(p, Nat.add(q, 2n)))}
  (T.lin(T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{0n}}}, [T.Claim{T.Plus{T.V{1n}, T.K{2n}}, T.V{0n}}], [p, q], (g, Unit{}), {==}),
   T.lin(T.Claim{T.V{0n}, T.Plus{T.K{2n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{2n}}}], [p, q], (f, Unit{}), {==}))

def close(+px: Nat, +py: Nat, +qx: Nat, +qy: Nat, x: Along(px, qx), y: Along(py, qy)) ->
    Yes(Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, px), 1n), qx, 2n)), B.square(B.gap(Nat.add(Nat.mul(2n, py), 1n), qy, 2n))), 144n)):
  A.le_lt_trans(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, px), 1n), qx, 2n)), B.square(B.gap(Nat.add(Nat.mul(2n, py), 1n), qy, 2n))), 8n, 144n,
    A.add_le_add(B.square(B.gap(Nat.add(Nat.mul(2n, px), 1n), qx, 2n)), 4n, B.square(B.gap(Nat.add(Nat.mul(2n, py), 1n), qy, 2n)), 4n,
      sq_small(B.gap(Nat.add(Nat.mul(2n, px), 1n), qx, 2n), gap_small(px, qx, x)), sq_small(B.gap(Nat.add(Nat.mul(2n, py), 1n), qy, 2n), gap_small(py, qy, y))), {==})

def close_4(+px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +ox: Bool, +oy: Bool, fx: Yes(ox) -> Along(px, qx), fy: Yes(oy) -> Along(py, qy),
    h: PF.Or4(oy && Nat.is_eq(qx, Nat.add(px, 1n)), ox && Nat.is_eq(qy, Nat.add(py, 1n)), oy && Nat.is_eq(Nat.add(qx, 2n), px), ox && Nat.is_eq(Nat.add(qy, 2n), py))) ->
    Yes(Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, px), 1n), qx, 2n)), B.square(B.gap(Nat.add(Nat.mul(2n, py), 1n), qy, 2n))), 144n)):
  match h:
    case Inl{Inl{+z}}:
      close(px, py, qx, qy, along_low(px, qx, Pl.and_r(oy, Nat.is_eq(qx, Nat.add(px, 1n)), z)), fy(Pl.and_l(oy, Nat.is_eq(qx, Nat.add(px, 1n)), z)))
    case Inl{Inr{+z}}:
      close(px, py, qx, qy, fx(Pl.and_l(ox, Nat.is_eq(qy, Nat.add(py, 1n)), z)), along_low(py, qy, Pl.and_r(ox, Nat.is_eq(qy, Nat.add(py, 1n)), z)))
    case Inr{Inl{+z}}:
      close(px, py, qx, qy, along_high(px, qx, Pl.and_r(oy, Nat.is_eq(Nat.add(qx, 2n), px), z)), fy(Pl.and_l(oy, Nat.is_eq(Nat.add(qx, 2n), px), z)))
    case Inr{Inr{+z}}:
      close(px, py, qx, qy, fx(Pl.and_l(ox, Nat.is_eq(Nat.add(qy, 2n), py), z)), along_high(py, qy, Pl.and_r(ox, Nat.is_eq(Nat.add(qy, 2n), py), z)))

def nd_only(b: B.Block, y: Yes(B.is_node(b))) -> {B.Node{} == b : B.Block}:
  match b:
    case B.Node{}:
      {==}
    case B.Smelter{}:
      Empty.absurd({B.Node{} == B.Smelter{} : B.Block}, A.false_true(y))
    case B.Conveyor{}:
      Empty.absurd({B.Node{} == B.Conveyor{} : B.Block}, A.false_true(y))
    case B.Titanium{}:
      Empty.absurd({B.Node{} == B.Titanium{} : B.Block}, A.false_true(y))
    case B.Armored{}:
      Empty.absurd({B.Node{} == B.Armored{} : B.Block}, A.false_true(y))
    case B.Plastanium{}:
      Empty.absurd({B.Node{} == B.Plastanium{} : B.Block}, A.false_true(y))
    case B.Junction{}:
      Empty.absurd({B.Node{} == B.Junction{} : B.Block}, A.false_true(y))
    case B.Bridge{}:
      Empty.absurd({B.Node{} == B.Bridge{} : B.Block}, A.false_true(y))
    case B.Phase{}:
      Empty.absurd({B.Node{} == B.Phase{} : B.Block}, A.false_true(y))
    case B.Sorter{}:
      Empty.absurd({B.Node{} == B.Sorter{} : B.Block}, A.false_true(y))
    case B.Inverted{}:
      Empty.absurd({B.Node{} == B.Inverted{} : B.Block}, A.false_true(y))
    case B.Router{}:
      Empty.absurd({B.Node{} == B.Router{} : B.Block}, A.false_true(y))
    case B.Distributor{}:
      Empty.absurd({B.Node{} == B.Distributor{} : B.Block}, A.false_true(y))
    case B.Overflow{}:
      Empty.absurd({B.Node{} == B.Overflow{} : B.Block}, A.false_true(y))
    case B.Underflow{}:
      Empty.absurd({B.Node{} == B.Underflow{} : B.Block}, A.false_true(y))
    case B.Unloader{}:
      Empty.absurd({B.Node{} == B.Unloader{} : B.Block}, A.false_true(y))
    case B.Driver{}:
      Empty.absurd({B.Node{} == B.Driver{} : B.Block}, A.false_true(y))
    case B.Void{}:
      Empty.absurd({B.Node{} == B.Void{} : B.Block}, A.false_true(y))

def sm_only(b: B.Block, y: Yes(PF.smelts(b))) -> {B.Smelter{} == b : B.Block}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Conveyor{}:
      Empty.absurd({B.Smelter{} == B.Conveyor{} : B.Block}, A.false_true(y))
    case B.Titanium{}:
      Empty.absurd({B.Smelter{} == B.Titanium{} : B.Block}, A.false_true(y))
    case B.Armored{}:
      Empty.absurd({B.Smelter{} == B.Armored{} : B.Block}, A.false_true(y))
    case B.Plastanium{}:
      Empty.absurd({B.Smelter{} == B.Plastanium{} : B.Block}, A.false_true(y))
    case B.Junction{}:
      Empty.absurd({B.Smelter{} == B.Junction{} : B.Block}, A.false_true(y))
    case B.Bridge{}:
      Empty.absurd({B.Smelter{} == B.Bridge{} : B.Block}, A.false_true(y))
    case B.Phase{}:
      Empty.absurd({B.Smelter{} == B.Phase{} : B.Block}, A.false_true(y))
    case B.Sorter{}:
      Empty.absurd({B.Smelter{} == B.Sorter{} : B.Block}, A.false_true(y))
    case B.Inverted{}:
      Empty.absurd({B.Smelter{} == B.Inverted{} : B.Block}, A.false_true(y))
    case B.Router{}:
      Empty.absurd({B.Smelter{} == B.Router{} : B.Block}, A.false_true(y))
    case B.Distributor{}:
      Empty.absurd({B.Smelter{} == B.Distributor{} : B.Block}, A.false_true(y))
    case B.Overflow{}:
      Empty.absurd({B.Smelter{} == B.Overflow{} : B.Block}, A.false_true(y))
    case B.Underflow{}:
      Empty.absurd({B.Smelter{} == B.Underflow{} : B.Block}, A.false_true(y))
    case B.Unloader{}:
      Empty.absurd({B.Smelter{} == B.Unloader{} : B.Block}, A.false_true(y))
    case B.Driver{}:
      Empty.absurd({B.Smelter{} == B.Driver{} : B.Block}, A.false_true(y))
    case B.Void{}:
      Empty.absurd({B.Smelter{} == B.Void{} : B.Block}, A.false_true(y))
    case B.Node{}:
      Empty.absurd({B.Smelter{} == B.Node{} : B.Block}, A.false_true(y))

def beside_go(+px: Nat, +py: Nat, pr: Game.Rot, pi: Maybe<&2, M.Item>, pt: Maybe<&2, Game.Link>, pl: +List<Game.Link>, +qx: Nat, +qy: Nat, qr: Game.Rot, qi: Maybe<&2, M.Item>, qt: Maybe<&2, Game.Link>, ql: +List<Game.Link>,
    y: Yes(PF.side(B.Tile{B.Node{}, px, py, pr, pi, pt, pl}, B.Tile{B.Smelter{}, qx, qy, qr, qi, qt, ql}))) ->
    Yes(B.laser(B.Tile{B.Node{}, px, py, pr, pi, pt, pl}, B.Tile{B.Smelter{}, qx, qy, qr, qi, qt, ql})):
  +ox = {Nat.is_lt(px, Nat.add(qx, 2n)) && Nat.is_lt(qx, Nat.add(px, 1n)) : Bool}
  +oy = {Nat.is_lt(py, Nat.add(qy, 2n)) && Nat.is_lt(qy, Nat.add(py, 1n)) : Bool}
  close_4(px, py, qx, qy, ox, oy, u => along_in(px, qx, u), u => along_in(py, qy, u),
    PF.toward_e(oy && Nat.is_eq(qx, Nat.add(px, 1n)), ox && Nat.is_eq(qy, Nat.add(py, 1n)), oy && Nat.is_eq(Nat.add(qx, 2n), px), ox && Nat.is_eq(Nat.add(qy, 2n), py), y))

def beside(p: B.Tile, q: B.Tile, n: Yes(PF.nd(p)), s: Yes(PF.sm(q)), +y: Yes(PF.side(p, q))) -> Yes(B.laser(p, q)):
  match p q:
    case B.Tile{+pb, +px, +py, +pr, +pi, +pt, +pl} B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}:
      +f = {nd_only(pb, n) : {B.Node{} == pb : B.Block}}
      +g = {sm_only(qb, s) : {B.Smelter{} == qb : B.Block}}
      %f : Yes(B.laser(B.Tile{_, px, py, pr, pi, pt, pl}, B.Tile{qb, qx, qy, qr, qi, qt, ql}))
      %g : Yes(B.laser(B.Tile{B.Node{}, px, py, pr, pi, pt, pl}, B.Tile{_, qx, qy, qr, qi, qt, ql}))
      beside_go(px, py, pr, pi, pt, pl, qx, qy, qr, qi, qt, ql,
        (%Equal.sym(B.Block, B.Node{}, pb, f) : Yes(PF.side(B.Tile{_, px, py, pr, pi, pt, pl}, B.Tile{B.Smelter{}, qx, qy, qr, qi, qt, ql}))
         %Equal.sym(B.Block, B.Smelter{}, qb, g) : Yes(PF.side(B.Tile{pb, px, py, pr, pi, pt, pl}, B.Tile{_, qx, qy, qr, qi, qt, ql}))
         y))

# ---- A smelter with power ----

# A node at place j reaches tile pi.
def Lit(-all: +List<B.Tile>, -pi: B.Tile) -> Type:
  &j: Nat -> (&pj: B.Tile -> ({PF.at(all, j) == Some{pj} : Maybe<&2, B.Tile>} & (Yes(PF.nd(pj)) & Yes(B.laser(pj, pi)))))

def laser_of(+all: +List<B.Tile>, +j: Nat, +pj: B.Tile, +i: Nat, +pi: B.Tile, +ej: {PF.at(all, j) == Some{pj} : Maybe<&2, B.Tile>}, +ei: {PF.at(all, i) == Some{pi} : Maybe<&2, B.Tile>},
    +n: Yes(PF.nd(pj)), +s: Yes(PF.sm(pi)), d: Yes(PF.has(PF.wires(all), j, i)) | Yes(PF.side(pj, pi))) -> Yes(B.laser(pj, pi)):
  match d:
    case Inl{h}:
      %ei : Yes(laser_at(Some{pj}, _))
      %ej : Yes(laser_at(_, PF.at(all, i)))
      PF.imp_e(Bool.and(PF.sm_at(all, i), PF.has(PF.wires(all), j, i)), laser_at(PF.at(all, j), PF.at(all, i)), beamed(all, j, i),
        Pl.and_i(PF.sm_at(all, i), PF.has(PF.wires(all), j, i), PF.sm_at_i(all, i, pi, ei, s), h))
    case Inr{h}:
      beside(pj, pi, n, s, h)

def lit_here(+all: +List<B.Tile>, +j: Nat, +pj: B.Tile, +i: Nat, +pi: B.Tile, +ej: {PF.at(all, j) == Some{pj} : Maybe<&2, B.Tile>}, +ei: {PF.at(all, i) == Some{pi} : Maybe<&2, B.Tile>},
    +y: Yes(Bool.and(PF.nd(pj), Bool.and(PF.sm(pi), PF.reaches(PF.wires(all), j, pj, i, pi))))) -> Lit(all, pi):
  +r = {PF.reaches(PF.wires(all), j, pj, i, pi) : Bool}
  +n = {Pl.and_l(PF.nd(pj), Bool.and(PF.sm(pi), r), y) : Yes(PF.nd(pj))}
  +m = {Pl.and_r(PF.nd(pj), Bool.and(PF.sm(pi), r), y) : Yes(Bool.and(PF.sm(pi), r))}
  (j, (pj, (ej, (n, laser_of(all, j, pj, i, pi, ej, ei, n, Pl.and_l(PF.sm(pi), r, m), PF.or_e(PF.has(PF.wires(all), j, i), PF.side(pj, pi), Pl.and_r(PF.sm(pi), r, m)))))))

def lit_step(b: Bool, +n: Nat, -g: Type, y: Yes(Nat.is_le(1n, Nat.add(PF.bit(b), n))), f: Yes(b) -> g, h: Yes(Nat.is_le(1n, n)) -> g) -> g:
  match b:
    case True{}:
      f({==})
    case False{}:
      h(y)

def lit_feed(ts: +List<B.Tile>, +j: Nat, +all: +List<B.Tile>, +i: Nat, +pi: B.Tile, +e: {PF.from(all, j) == ts : +List<B.Tile>}, +ei: {PF.at(all, i) == Some{pi} : Maybe<&2, B.Tile>},
    y: Yes(Nat.is_le(1n, PF.feed(ts, j, PF.wires(all), i, pi)))) -> Lit(all, pi):
  match ts:
    case Nil{}:
      Empty.absurd(Lit(all, pi), A.false_true(y))
    case Con{+t, +r}:
      lit_step(Bool.and(PF.nd(t), Bool.and(PF.sm(pi), PF.reaches(PF.wires(all), j, t, i, pi))), PF.feed(r, 1n+j, PF.wires(all), i, pi), Lit(all, pi), y,
        z => lit_here(all, j, t, i, pi, PF.here(all, j, t, r, e), ei, z), z => lit_feed(r, 1n+j, all, i, pi, PF.next(all, j, t, r, e), ei, z))

# Tile m of ts, with its power.
def lit_get(ts: +List<B.Tile>, on: +List<Bool>, m: Nat, +k: Nat, +all: +List<B.Tile>, +rs: +List<B.Row>, +t: B.Tile, +h: Yes(PF.lit(ts, on, k, all, rs)), +e: {PF.at(ts, m) == Some{t} : Maybe<&2, B.Tile>},
    +s: Yes(PF.sm(t)), +o: Yes(B.bool_at(on, m))) -> Yes(Nat.is_le(1n, PF.feed(all, 0n, rs, Nat.add(m, k), t))):
  match ts on m:
    case Nil{} on m:
      Empty.absurd(Yes(Nat.is_le(1n, PF.feed(all, 0n, rs, Nat.add(m, k), t))), C.no_some(t, C.get_nil(m, t, e)))
    case Con{u, r} Nil{} m:
      Empty.absurd(Yes(Nat.is_le(1n, PF.feed(all, 0n, rs, Nat.add(m, k), t))), A.false_true(o))
    case Con{+u, +r} Con{+b, +os} 0n:
      %C.some_eq(u, t, e) : Yes(Nat.is_le(1n, PF.feed(all, 0n, rs, k, _)))
      PF.imp_e(Bool.and(b, PF.sm(u)), Nat.is_le(1n, PF.feed(all, 0n, rs, k, u)), Pl.and_l(PF.imp(Bool.and(b, PF.sm(u)), Nat.is_le(1n, PF.feed(all, 0n, rs, k, u))), PF.lit(r, os, 1n+k, all, rs), h),
        Pl.and_i(b, PF.sm(u), o, (%Equal.sym(B.Tile, u, t, C.some_eq(u, t, e)) : Yes(PF.sm(_)) s)))
    case Con{+u, +r} Con{+b, +os} 1n++p:
      (%A.add_succ(p, k) : Yes(Nat.is_le(1n, PF.feed(all, 0n, rs, _, t)))
       lit_get(r, os, p, 1n+k, all, rs, t, Pl.and_r(PF.imp(Bool.and(b, PF.sm(u)), Nat.is_le(1n, PF.feed(all, 0n, rs, k, u))), PF.lit(r, os, 1n+k, all, rs), h), e, s, o))
