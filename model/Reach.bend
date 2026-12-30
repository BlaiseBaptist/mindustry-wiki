import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as Fl
import ./Game.bend as Game
import ./Handover.bend as H
import ./Machine.bend as M
import ./Place.bend as Pl
import ./Ports.bend as P
import ./PortFacts.bend as PF

# Every smelter that has power stands beside a power node, or a node's laser reaches it (Blocks.laser: less than six tiles
# from the node's middle to the smelter's edge). PortFacts shows that a lit smelter has a node with a link to it; here
# links are never longer than a laser.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# ---- Links are no longer than a laser ----

def shines(p: B.Tile, q: B.Tile) -> Bool:
  match p q:
    case +p +q:
      PF.nd(p) && B.laser(p, q)

# One of them is a node whose laser reaches the other.
def beam(+p: B.Tile, +q: B.Tile) -> Bool:
  shines(p, q) || shines(q, p)

def beam_with(+p: B.Tile, m: Maybe<&2, B.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{q}:
      beam(p, q)

def beam_of(m: Maybe<&2, B.Tile>, n: Maybe<&2, B.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{p}:
      beam_with(p, n)

def beam_at(+all: +List<B.Tile>, +i: Nat, +j: Nat) -> Bool:
  beam_of(PF.at(all, i), PF.at(all, j))

# If i has a link to j, one lights the other.
def near(+all: +List<B.Tile>, +rs: +List<B.Row>, +i: Nat, +j: Nat) -> Bool:
  PF.imp(PF.has(rs, i, j), beam_at(all, i, j))

def swap_or(a: Bool, b: Bool, h: Yes(a || b)) -> Yes(b || a):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      h

def near_un(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +v: Yes(near(all, rs, i, j))) -> Yes(near(all, B.unlink(rs, a, b), i, j)):
  PF.imp_i(PF.has(B.unlink(rs, a, b), i, j), beam_at(all, i, j), y =>
    PF.imp_e(PF.has(rs, i, j), beam_at(all, i, j), v, PF.un_sub(rs, a, b, i, j, y)))

def near_made(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +v: Yes(near(all, rs, i, j)), +l: Yes(beam_at(all, a, b)), h: PF.Made(rs, a, b, i, j)) -> Yes(beam_at(all, i, j)):
  match h:
    case Inl{y}:
      PF.imp_e(PF.has(rs, i, j), beam_at(all, i, j), v, y)
    case Inr{(e, f)}:
      %Equal.sym(Nat, i, a, e) : Yes(beam_at(all, _, j))
      %f : Yes(beam_at(all, a, _))
      l

def near_add(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +v: Yes(near(all, rs, i, j)), +l: Yes(beam_at(all, a, b))) -> Yes(near(all, PF.add(rs, a, b), i, j)):
  PF.imp_i(PF.has(PF.add(rs, a, b), i, j), beam_at(all, i, j), y => near_made(all, rs, a, b, i, j, v, l, PF.add_e(rs, a, b, i, j, y)))

def two_ways(+a: Nat, +b: Nat, +all: +List<B.Tile>, +p: B.Tile, +q: B.Tile, +ea: {PF.at(all, a) == Some{p} : Maybe<&2, B.Tile>}, +eb: {PF.at(all, b) == Some{q} : Maybe<&2, B.Tile>}, +l: Yes(beam(p, q))) -> Yes(beam_at(all, a, b)):
  %Equal.sym(Maybe<&2, B.Tile>, PF.at(all, a), Some{p}, ea) : Yes(beam_of(_, PF.at(all, b)))
  %Equal.sym(Maybe<&2, B.Tile>, PF.at(all, b), Some{q}, eb) : Yes(beam_of(Some{p}, _))
  l

def near_link(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +v: Yes(near(all, rs, i, j)), +l: Yes(beam_at(all, a, b)), +k: Yes(beam_at(all, b, a))) -> Yes(near(all, B.link(rs, a, b), i, j)):
  near_add(all, PF.add(rs, a, b), b, a, i, j, near_add(all, rs, a, b, i, j, v, l), k)

# What relink asks before it links.
def beamed(b: Bool, +pa: B.Tile, +q: B.Tile, n: Yes(PF.nd(pa)), h: Yes(b || shines(q, pa)), f: Yes(b) -> Yes(B.laser(pa, q))) -> Yes(beam(pa, q)):
  match b:
    case True{}:
      PF.or_l(shines(pa, q), shines(q, pa), Pl.and_i(PF.nd(pa), B.laser(pa, q), n, f({==})))
    case False{}:
      swap_or(shines(q, pa), shines(pa, q), PF.or_l(shines(q, pa), shines(pa, q), h))

def fits_beam(+rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +b: Nat, +q: B.Tile, n: Yes(PF.nd(pa)), +y: Yes(PF.fits(rs, a, pa, b, q))) -> Yes(beam(pa, q)):
  +l = {(B.laser(pa, q) || (B.is_node(B.block_of(q)) && B.laser(q, pa))) : Bool}
  +w = {(Bool.not(B.is_node(B.block_of(q))) || (Nat.is_lt(B.rlen(B.row_at(rs, b)), 10n) || B.has_nat(B.row_at(rs, b), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n) : Bool}
  beamed(B.laser(pa, q), pa, q, n,
    Pl.and_l(l, w, Pl.and_r(B.has_power(B.block_of(q)), l && w, Pl.and_r(Bool.not(Nat.is_eq(a, b)), B.has_power(B.block_of(q)) && (l && w), y))), z => z)

def turn(+p: B.Tile, +q: B.Tile, h: Yes(beam(p, q))) -> Yes(beam(q, p)):
  swap_or(shines(p, q), shines(q, p), h)

def near_toggle(undo: Bool, ok: Bool, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +v: Yes(near(all, rs, i, j)), f: Yes(ok) -> Yes(near(all, B.link(rs, a, b), i, j))) -> Yes(near(all, B.toggle_go(undo, ok, rs, a, b), i, j)):
  match undo ok:
    case True{} True{}:
      near_un(all, rs, a, b, i, j, v)
    case True{} False{}:
      near_un(all, rs, a, b, i, j, v)
    case False{} True{}:
      f({==})
    case False{} False{}:
      v

def Spots(-all: +List<B.Tile>, m: Maybe<&2, B.Spot>) -> Data:
  match m:
    case None{}:
      Unit
    case Some{B.Spot{k, t}}:
      {PF.at(all, k) == Some{t} : Maybe<&2, B.Tile>}

def spots_hit(yes: Bool, -all: +List<B.Tile>, +k: Nat, +t: B.Tile, -rest: Unit -> Maybe<&2, B.Spot>, e: {PF.at(all, k) == Some{t} : Maybe<&2, B.Tile>}, r: Spots(all, rest(Unit{}))) -> Spots(all, B.hit(yes, k, t, rest)):
  match yes:
    case True{}:
      e
    case False{}:
      r

def spots(ts: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +x: Nat, +y: Nat, +e: {PF.from(all, k) == ts : +List<B.Tile>}) -> Spots(all, B.find(ts, k, x, y)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+t, +r}:
      spots_hit(B.covers(t, x, y), all, k, t, u => B.find(r, 1n+k, x, y), PF.here(all, k, t, r, e), spots(r, 1n+k, all, x, y, PF.next(all, k, t, r, e)))

def near_relink(hit: Maybe<&2, B.Spot>, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +tx: Nat, +ty: Nat, +i: Nat, +j: Nat, +v: Yes(near(all, rs, i, j)), +n: Yes(PF.nd(pa)),
    +e: {PF.at(all, a) == Some{pa} : Maybe<&2, B.Tile>}, +s: Spots(all, hit)) -> Yes(near(all, B.relink(hit, rs, a, pa, tx, ty), i, j)):
  match hit:
    case None{}:
      v
    case Some{B.Spot{+b, +q}}:
      near_toggle(B.own_tile(q, tx, ty) && B.has_nat(B.row_at(rs, a), b), PF.fits(rs, a, pa, b, q), all, rs, a, b, i, j, v, +y =>
        near_link(all, rs, a, b, i, j, v, two_ways(a, b, all, pa, q, e, s, fits_beam(rs, a, pa, b, q, n, y)),
          two_ways(b, a, all, q, pa, s, e, turn(pa, q, fits_beam(rs, a, pa, b, q, n, y)))))

def near_clear(olds: +List<Nat>, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +i: Nat, +j: Nat, +v: Yes(near(all, rs, i, j))) -> Yes(near(all, B.clear(olds, rs, a), i, j)):
  match olds:
    case Nil{}:
      v
    case Con{+x, r}:
      near_clear(r, all, B.unlink(rs, a, x), a, i, j, near_un(all, rs, a, x, i, j, v))

def near_links(ks: +List<Game.Link>, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +i: Nat, +j: Nat, +v: Yes(near(all, rs, i, j)), +n: Yes(PF.nd(pa)),
    +e: {PF.at(all, a) == Some{pa} : Maybe<&2, B.Tile>}) -> Yes(near(all, B.node_links(ks, all, rs, a, pa), i, j)):
  match ks:
    case Nil{}:
      v
    case Con{Game.Link{+tx, +ty}, r}:
      near_links(r, all, B.relink(B.find(all, 0n, tx, ty), rs, a, pa, tx, ty), a, pa, i, j,
        near_relink(B.find(all, 0n, tx, ty), all, rs, a, pa, tx, ty, i, j, v, n, e, spots(all, 0n, all, tx, ty, {==})), n, e)

def near_one(ks: Maybe<&2, +List<Game.Link>>, +all: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +t: B.Tile, +i: Nat, +j: Nat, +e: {PF.at(all, k) == Some{t} : Maybe<&2, B.Tile>},
    f: Yes(PF.is_links(ks)) -> Yes(PF.nd(t)), +v: Yes(near(all, rs, i, j))) -> Yes(near(all, B.wire_one(ks, all, rs, k, t), i, j)):
  match ks:
    case None{}:
      v
    case Some{ls}:
      near_links(ls, all, B.clear(B.row_at(rs, k), rs, k), k, t, i, j, near_clear(B.row_at(rs, k), all, rs, k, i, j, v), f({==}), e)

def near_wire(ps: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +rs: +List<B.Row>, +i: Nat, +j: Nat, +e: {PF.from(all, k) == ps : +List<B.Tile>}, +v: Yes(near(all, rs, i, j))) ->
    Yes(near(all, B.wire(ps, k, all, rs), i, j)):
  match ps:
    case Nil{}:
      v
    case Con{+t, +r}:
      near_wire(r, 1n+k, all, B.wire_one(B.node_of(t), all, rs, k, t), i, j, PF.next(all, k, t, r, e),
        near_one(B.node_of(t), all, rs, k, t, i, j, PF.here(all, k, t, r, e), y => PF.node_links_nd(t, y), v))

# Once all nodes are configured, a link is never longer than a laser.
def near_all(+all: +List<B.Tile>, +i: Nat, +j: Nat) -> Yes(near(all, PF.wires(all), i, j)):
  near_wire(all, 0n, all, B.no_rows(all), i, j, {==}, PF.imp_i(PF.has(B.no_rows(all), i, j), beam_at(all, i, j), y =>
    Empty.absurd(Yes(beam_at(all, i, j)), A.false_true(PF.has_to(B.row_at(B.no_rows(all), i), Nil{}, j, PF.no_rows_at(all, i), y)))))

# ---- The node that lights a smelter ----

# A node p that touches the block q or whose laser reaches it.
def lights(+p: B.Tile, +q: B.Tile) -> Bool:
  PF.nd(p) && (B.laser(p, q) || PF.side(p, q))

def some_node(ts: +List<B.Tile>, +q: B.Tile) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      lights(t, q) || some_node(r, q)

def only_first(+j: B.Tile, +i: B.Tile, +n: Yes(PF.nd(j)), +s: Yes(PF.sm(i)), h: Yes(shines(j, i)) | Yes(shines(i, j))) -> Yes(B.laser(j, i)):
  match h:
    case Inl{y}:
      Pl.and_r(PF.nd(j), B.laser(j, i), y)
    case Inr{y}:
      Empty.absurd(Yes(B.laser(j, i)), PF.sm_not_nd(B.block_of(i), s, Pl.and_l(PF.nd(i), B.laser(i, j), y)))

def lit_link(+all: +List<B.Tile>, +k: Nat, +t: B.Tile, +i: Nat, +pi: B.Tile, +ek: {PF.at(all, k) == Some{t} : Maybe<&2, B.Tile>}, +ei: {PF.at(all, i) == Some{pi} : Maybe<&2, B.Tile>},
    +n: Yes(PF.nd(t)), +s: Yes(PF.sm(pi)), h: Yes(PF.has(PF.wires(all), k, i)) | Yes(PF.side(t, pi))) -> Yes(B.laser(t, pi) || PF.side(t, pi)):
  match h:
    case Inl{y}:
      PF.or_l(B.laser(t, pi), PF.side(t, pi), only_first(t, pi, n, s, PF.or_e(shines(t, pi), shines(pi, t),
        (%ei : Yes(beam_of(Some{t}, _))
         %ek : Yes(beam_of(_, PF.at(all, i)))
         PF.imp_e(PF.has(PF.wires(all), k, i), beam_at(all, k, i), near_all(all, k, i), y)))))
    case Inr{y}:
      swap_or(PF.side(t, pi), B.laser(t, pi), PF.or_l(PF.side(t, pi), B.laser(t, pi), y))

def one_or_more(b: Bool, -n: Nat, h: Yes(Nat.is_le(1n, Nat.add(PF.bit(b), n)))) -> Yes(b) | Yes(Nat.is_le(1n, n)):
  match b:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{h}

def feed_go(+all: +List<B.Tile>, +k: Nat, +t: B.Tile, +r: +List<B.Tile>, +i: Nat, +pi: B.Tile, +ek: {PF.at(all, k) == Some{t} : Maybe<&2, B.Tile>}, +ei: {PF.at(all, i) == Some{pi} : Maybe<&2, B.Tile>},
    +s: Yes(PF.sm(pi)), h: Yes(PF.nd(t) && (PF.sm(pi) && PF.reaches(PF.wires(all), k, t, i, pi))) | Yes(some_node(r, pi))) -> Yes(some_node(t <> r, pi)):
  match h:
    case Inl{+y}:
      +n = {Pl.and_l(PF.nd(t), PF.sm(pi) && PF.reaches(PF.wires(all), k, t, i, pi), y) : Yes(PF.nd(t))}
      PF.or_l(lights(t, pi), some_node(r, pi), Pl.and_i(PF.nd(t), B.laser(t, pi) || PF.side(t, pi), n,
        lit_link(all, k, t, i, pi, ek, ei, n, s, PF.or_e(PF.has(PF.wires(all), k, i), PF.side(t, pi),
          Pl.and_r(PF.sm(pi), PF.reaches(PF.wires(all), k, t, i, pi), Pl.and_r(PF.nd(t), PF.sm(pi) && PF.reaches(PF.wires(all), k, t, i, pi), y))))))
    case Inr{y}:
      swap_or(some_node(r, pi), lights(t, pi), PF.or_l(some_node(r, pi), lights(t, pi), y))

def right_map(-a: Type, -b: Type, -c: Type, h: a | b, f: b -> c) -> a | c:
  match h:
    case Inl{x}:
      Inl{x}
    case Inr{y}:
      Inr{f(y)}

def feed_node(ts: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +i: Nat, +pi: B.Tile, +e: {PF.from(all, k) == ts : +List<B.Tile>}, +ei: {PF.at(all, i) == Some{pi} : Maybe<&2, B.Tile>},
    +s: Yes(PF.sm(pi)), h: Yes(Nat.is_le(1n, PF.feed(ts, k, PF.wires(all), i, pi)))) -> Yes(some_node(ts, pi)):
  match ts:
    case Nil{}:
      h
    case Con{+t, +r}:
      feed_go(all, k, t, r, i, pi, PF.here(all, k, t, r, e), ei, s,
        right_map(Yes(PF.nd(t) && (PF.sm(pi) && PF.reaches(PF.wires(all), k, t, i, pi))), Yes(Nat.is_le(1n, PF.feed(r, 1n+k, PF.wires(all), i, pi))), Yes(some_node(r, pi)),
          one_or_more(PF.nd(t) && (PF.sm(pi) && PF.reaches(PF.wires(all), k, t, i, pi)), PF.feed(r, 1n+k, PF.wires(all), i, pi), h),
          y => feed_node(r, 1n+k, all, i, pi, PF.next(all, k, t, r, e), ei, s, y)))

# The smelter at place i of the list of all lights.
def lit_get(ts: +List<B.Tile>, on: +List<Bool>, i: Nat, +k: Nat, +all: +List<B.Tile>, +t: B.Tile, +e: Fl.TileAt(ts, i, t), +o: Yes(B.bool_at(on, i)), +s: Yes(PF.sm(t)),
    +h: Yes(PF.lit(ts, on, k, all, PF.wires(all)))) -> Yes(Nat.is_le(1n, PF.feed(all, 0n, PF.wires(all), Nat.add(i, k), t))):
  match ts on i:
    case Nil{} on i:
      Fl.get_nil(i, t, Yes(Nat.is_le(1n, PF.feed(all, 0n, PF.wires(all), Nat.add(i, k), t))), e)
    case Con{u, r} Nil{} i:
      Empty.absurd(Yes(Nat.is_le(1n, PF.feed(all, 0n, PF.wires(all), Nat.add(i, k), t))), M.clash(o))
    case Con{+u, +r} Con{+b, +bs} 0n:
      %Fl.tile_same(u, t, e) : Yes(Nat.is_le(1n, PF.feed(all, 0n, PF.wires(all), k, _)))
      PF.imp_e(b && PF.sm(u), Nat.is_le(1n, PF.feed(all, 0n, PF.wires(all), k, u)),
        Pl.and_l(PF.imp(b && PF.sm(u), Nat.is_le(1n, PF.feed(all, 0n, PF.wires(all), k, u))), PF.lit(r, bs, 1n+k, all, PF.wires(all)), h),
        Pl.and_i(b, PF.sm(u), o, (%Equal.sym(B.Tile, u, t, Fl.tile_same(u, t, e)) : Yes(PF.sm(_)) s)))
    case Con{+u, +r} Con{+b, +bs} 1n++j:
      %A.add_succ(j, k) : Yes(Nat.is_le(1n, PF.feed(all, 0n, PF.wires(all), _, t)))
      lit_get(r, bs, j, 1n+k, all, t, e, o, s, Pl.and_r(PF.imp(b && PF.sm(u), Nat.is_le(1n, PF.feed(all, 0n, PF.wires(all), k, u))), PF.lit(r, bs, 1n+k, all, PF.wires(all)), h))
