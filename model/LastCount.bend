import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as Fl
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastFire.bend as F
import ./LastHeld.bend as HE
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastSeat.bend as S
import ./LastShape.bend as N
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastView.bend as W
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./TapGiven.bend as TG

# The unloaders of the print that touch smelter q are no more than the tiles at q of which the strip says so.

def cell(+v: E.Env, +j: Nat) -> G.Cell:
  T.cell_of(List.get(&2, G.Cell, G.cells_of(E.frame(v)), j))

# Tile j has smelter q at one of its sides.
def at_fire(+f: +List<K.Sides>, +j: Nat, +q: Nat) -> Bool:
  K.is_fire(K.side(f, j, Game.East{}), q) || (K.is_fire(K.side(f, j, Game.North{}), q) || (K.is_fire(K.side(f, j, Game.West{}), q) || K.is_fire(K.side(f, j, Game.South{}), q)))

def fire_eq(s: K.Side, +q: Nat, e: {s == K.Fire{q} : K.Side}) -> M.Yes(K.is_fire(s, q)):
  %Equal.sym(K.Side, s, K.Fire{q}, e) : M.Yes(K.is_fire(_, q))
  A.is_eq_refl(q)

def at_fire_by(x: Game.Rot, +f: +List<K.Sides>, +j: Nat, +q: Nat, +e: {K.side(f, j, x) == K.Fire{q} : K.Side}) -> M.Yes(at_fire(f, j, q)):
  match x:
    case Game.East{}:
      C.or_l(K.is_fire(K.side(f, j, Game.East{}), q), K.is_fire(K.side(f, j, Game.North{}), q) || (K.is_fire(K.side(f, j, Game.West{}), q) || K.is_fire(K.side(f, j, Game.South{}), q)), fire_eq(K.side(f, j, Game.East{}), q, e))
    case Game.North{}:
      C.or_r(K.is_fire(K.side(f, j, Game.East{}), q), K.is_fire(K.side(f, j, Game.North{}), q) || (K.is_fire(K.side(f, j, Game.West{}), q) || K.is_fire(K.side(f, j, Game.South{}), q)), C.or_l(K.is_fire(K.side(f, j, Game.North{}), q), K.is_fire(K.side(f, j, Game.West{}), q) || K.is_fire(K.side(f, j, Game.South{}), q), fire_eq(K.side(f, j, Game.North{}), q, e)))
    case Game.West{}:
      C.or_r(K.is_fire(K.side(f, j, Game.East{}), q), K.is_fire(K.side(f, j, Game.North{}), q) || (K.is_fire(K.side(f, j, Game.West{}), q) || K.is_fire(K.side(f, j, Game.South{}), q)), C.or_r(K.is_fire(K.side(f, j, Game.North{}), q), K.is_fire(K.side(f, j, Game.West{}), q) || K.is_fire(K.side(f, j, Game.South{}), q), C.or_l(K.is_fire(K.side(f, j, Game.West{}), q), K.is_fire(K.side(f, j, Game.South{}), q), fire_eq(K.side(f, j, Game.West{}), q, e))))
    case Game.South{}:
      C.or_r(K.is_fire(K.side(f, j, Game.East{}), q), K.is_fire(K.side(f, j, Game.North{}), q) || (K.is_fire(K.side(f, j, Game.West{}), q) || K.is_fire(K.side(f, j, Game.South{}), q)), C.or_r(K.is_fire(K.side(f, j, Game.North{}), q), K.is_fire(K.side(f, j, Game.West{}), q) || K.is_fire(K.side(f, j, Game.South{}), q), C.or_r(K.is_fire(K.side(f, j, Game.West{}), q), K.is_fire(K.side(f, j, Game.South{}), q), fire_eq(K.side(f, j, Game.South{}), q, e))))

# Some unloader among qs, blocks p on of the print, covers x, y.
def cov(qs: +List<B.Tile>, +p: Nat, +n: Nat, +x: Nat, +y: Nat) -> Bool:
  match qs:
    case Nil{}:
      False{}
    case Con{+u, r}:
      ((Fl.is_unl(B.block_of(u)) && Nat.is_lt(p, n)) && B.covers(u, x, y)) || cov(r, 1n+p, n, x, y)

def gate(+v: E.Env, +q: Nat, +qs: +List<B.Tile>, +p: Nat, +j: Nat) -> Bool:
  at_fire(E.foot(v), j, q) && cov(qs, p, E.own(v), G.sx(E.left(v), cell(v, j)), G.sy(E.low(v), cell(v, j)))

def tot(js: +List<Nat>, +v: E.Env, +q: Nat, +qs: +List<B.Tile>, +p: Nat) -> Nat:
  match js:
    case Nil{}:
      0n
    case Con{+j, r}:
      Nat.add(PF.bit(gate(v, q, qs, p, j)), tot(r, v, q, qs, p))

def bit_le(a: Bool, b: Bool, f: M.Yes(a) -> M.Yes(b)) -> M.Yes(Nat.is_le(PF.bit(a), PF.bit(b))):
  match a b:
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(f({==})))

def bit_up(a: Bool, b: Bool, +n: {a == False{} : Bool}, +y: M.Yes(b)) -> M.Yes(Nat.is_le(Nat.add(1n, PF.bit(a)), PF.bit(b))):
  match a b:
    case False{} True{}:
      {==}
    case False{} False{}:
      y
    case True{} b:
      Empty.absurd(M.Yes(Nat.is_le(2n, PF.bit(b))), M.clash(Equal.sym(Bool, True{}, False{}, n)))

def gate_more(+v: E.Env, +q: Nat, +u: B.Tile, +r: +List<B.Tile>, +p: Nat, +j: Nat, +h: M.Yes(gate(v, q, r, 1n+p, j))) -> M.Yes(gate(v, q, u <> r, p, j)):
  +x = {G.sx(E.left(v), cell(v, j)) : Nat}
  +y = {G.sy(E.low(v), cell(v, j)) : Nat}
  +a = {at_fire(E.foot(v), j, q) : Bool}
  +b = {cov(r, 1n+p, E.own(v), x, y) : Bool}
  +c = {(Fl.is_unl(B.block_of(u)) && Nat.is_lt(p, E.own(v))) && B.covers(u, x, y) : Bool}
  M.joined(a, c || b, M.left(a, b, h), C.or_r(c, b, M.right(a, b, h)))

def tot_more(js: +List<Nat>, +v: E.Env, +q: Nat, +u: B.Tile, +r: +List<B.Tile>, +p: Nat) -> M.Yes(Nat.is_le(tot(js, v, q, r, 1n+p), tot(js, v, q, u <> r, p))):
  match js:
    case Nil{}:
      {==}
    case Con{+j, +t}:
      A.add_le_add(PF.bit(gate(v, q, r, 1n+p, j)), PF.bit(gate(v, q, u <> r, p, j)), tot(t, v, q, r, 1n+p), tot(t, v, q, u <> r, p), bit_le(gate(v, q, r, 1n+p, j), gate(v, q, u <> r, p, j), +h => gate_more(v, q, u, r, p, j, h)), tot_more(t, v, q, u, r, p))

def bump_pick(b: Bool, +j: Nat, +i: Nat, +t: +List<Nat>, +e: {Nat.is_eq(j, i) == b : Bool}, m: G.Yes(b || G.has_no(t, i))) -> {j == i : Nat} | G.Yes(G.has_no(t, i)):
  match b:
    case True{}:
      Inl{C.nat_true(j, i, e)}
    case False{}:
      Inr{m}

def bump_at(+j: Nat, +t: +List<Nat>, +i: Nat, d: {j == i : Nat} | G.Yes(G.has_no(t, i)), +v: E.Env, +q: Nat, +u: B.Tile, +r: +List<B.Tile>, +p: Nat, +y: M.Yes(gate(v, q, u <> r, p, i)), +n: {gate(v, q, r, 1n+p, i) == False{} : Bool}, next: G.Yes(G.has_no(t, i)) -> M.Yes(Nat.is_le(Nat.add(1n, tot(t, v, q, r, 1n+p)), tot(t, v, q, u <> r, p)))) -> M.Yes(Nat.is_le(Nat.add(1n, tot(j <> t, v, q, r, 1n+p)), tot(j <> t, v, q, u <> r, p))):
  match d:
    case Inl{+e}:
      A.add_le_add(Nat.add(1n, PF.bit(gate(v, q, r, 1n+p, j))), PF.bit(gate(v, q, u <> r, p, j)), tot(t, v, q, r, 1n+p), tot(t, v, q, u <> r, p),
        bit_up(gate(v, q, r, 1n+p, j), gate(v, q, u <> r, p, j), (%Equal.sym(Nat, j, i, e) : {gate(v, q, r, 1n+p, _) == False{} : Bool}
          n), (%Equal.sym(Nat, j, i, e) : M.Yes(gate(v, q, u <> r, p, _))
          y)), tot_more(t, v, q, u, r, p))
    case Inr{z}:
      %A.add_succ(PF.bit(gate(v, q, r, 1n+p, j)), tot(t, v, q, r, 1n+p)) : M.Yes(Nat.is_le(_, tot(j <> t, v, q, u <> r, p)))
      A.add_le_add(PF.bit(gate(v, q, r, 1n+p, j)), PF.bit(gate(v, q, u <> r, p, j)), Nat.add(1n, tot(t, v, q, r, 1n+p)), tot(t, v, q, u <> r, p), bit_le(gate(v, q, r, 1n+p, j), gate(v, q, u <> r, p, j), +h => gate_more(v, q, u, r, p, j, h)), next(z))

def bump(js: +List<Nat>, +i: Nat, +v: E.Env, +q: Nat, +u: B.Tile, +r: +List<B.Tile>, +p: Nat, +m: G.Yes(G.has_no(js, i)), +y: M.Yes(gate(v, q, u <> r, p, i)), +n: {gate(v, q, r, 1n+p, i) == False{} : Bool}) -> M.Yes(Nat.is_le(Nat.add(1n, tot(js, v, q, r, 1n+p)), tot(js, v, q, u <> r, p))):
  match js:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(m))
    case Con{+j, +t}:
      bump_at(j, t, i, bump_pick(Nat.is_eq(j, i), j, i, t, {==}, m), v, q, u, r, p, y, n, +z => bump(t, i, v, q, u, r, p, z, y, n))

# ---- An unloader at the smelter ----

def six() -> +List<Nat>:
  [0n, 1n, 2n, 3n, 4n, 5n]

# Which block covers it.
def By(+qs: +List<B.Tile>, +p: Nat, +n: Nat, +x: Nat, +y: Nat) -> Type:
  &i:Nat -> (&u:B.Tile -> (C.At(qs, i, u) & (M.Yes(Fl.is_unl(B.block_of(u))) & (M.Yes(Nat.is_lt(Nat.add(i, p), n)) & M.Yes(B.covers(u, x, y))))))

def by_more(+u: B.Tile, +r: +List<B.Tile>, +p: Nat, +n: Nat, +x: Nat, +y: Nat, h: By(r, 1n+p, n, x, y)) -> By(u <> r, p, n, x, y):
  (+i, a) = h
  (w, b) = a
  (e, c) = b
  (f, d) = c
  (g, z) = d
  (1n+i, (w, (e, (f, ((%A.add_succ(i, p) : M.Yes(Nat.is_lt(_, n))
    g), z)))))

def by_of(qs: +List<B.Tile>, +p: Nat, +n: Nat, +x: Nat, +y: Nat, +h: M.Yes(cov(qs, p, n, x, y))) -> By(qs, p, n, x, y):
  match qs:
    case Nil{}:
      Empty.absurd(By(Nil{}, p, n, x, y), M.clash(h))
    case Con{+u, +r}:
      +a = {Fl.is_unl(B.block_of(u)) : Bool}
      +b = {Nat.is_lt(p, n) : Bool}
      +c = {B.covers(u, x, y) : Bool}
      C.or_do((a && b) && c, cov(r, 1n+p, n, x, y), By(u <> r, p, n, x, y), h,
        +z => (0n, (u, ({==}, (M.left(a, b, M.left(a && b, c, z)), (M.right(a, b, M.left(a && b, c, z)), M.right(a && b, c, z)))))),
        +z => by_more(u, r, p, n, x, y, by_of(r, 1n+p, n, x, y, z)))

def over_p(+i: Nat, +p: Nat) -> M.Yes(Nat.is_lt(p, Nat.add(1n+i, p))):
  A.le_lt_trans(p, Nat.add(i, p), 1n+Nat.add(i, p), A.le_add_l(i, p), A.lt_succ(Nat.add(i, p)))

def skip_at(ts: +List<B.Tile>, p: Nat, +i: Nat, +t: B.Tile, +e: C.At(H.skip(p, ts), i, t)) -> C.At(ts, Nat.add(i, p), t):
  match ts p:
    case ts 0n:
      %Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : C.At(ts, _, t)
      e
    case Nil{} 1n++m:
      Fl.get_nil(i, t, C.At(Nil{}, Nat.add(i, 1n+m), t), e)
    case Con{+u, +r} 1n++m:
      %Equal.sym(Nat, Nat.add(i, 1n+m), 1n+Nat.add(i, m), A.add_succ(i, m)) : C.At(u <> r, _, t)
      skip_at(r, m, i, t, e)

def none_twice(+ts: +List<B.Tile>, +ap: M.Yes(B.apart(ts)), +p: Nat, +u: B.Tile, +r: +List<B.Tile>, +n: Nat, +e: {H.skip(p, ts) == (u <> r) : +List<B.Tile>}, +x: Nat, +y: Nat, +c: M.Yes(B.covers(u, x, y)), h: By(r, 1n+p, n, x, y)) -> Empty:
  (+i, a) = h
  (+w, b) = a
  (+ei, d) = b
  (f, d1) = d
  (g, z) = d1
  +ew = {skip_at(ts, p, 1n+i, w, (%Equal.sym(+List<B.Tile>, H.skip(p, ts), u <> r, e) : C.At(_, 1n+i, w)
    ei)) : C.At(ts, Nat.add(1n+i, p), w)}
  +ee = {Fl.one_index(ts, Nat.add(1n+i, p), p, w, u, x, y, ap, ew, Fl.head_tile(p, u, r, ts, e), z, c) : {Nat.add(1n+i, p) == p : Nat}}
  A.lt_not_le(p, Nat.add(1n+i, p), over_p(i, p), (%Equal.sym(Nat, Nat.add(1n+i, p), p, ee) : M.Yes(Nat.is_le(_, p))
    A.le_refl(p)))

def get_end(m: Nat, -d: G.Cell, e: {List.get(&2, G.Cell, Nil{}, m) == Some{d} : Maybe<&2, G.Cell>}) -> {None{} == Some{d} : Maybe<&2, G.Cell>}:
  match m:
    case 0n:
      e
    case 1n+k:
      e

def in_six(t: N.Ten, j: Nat, -d: G.Cell, +e: {List.get(&2, G.Cell, G.cells_of(N.frame(t)), j) == Some{d} : Maybe<&2, G.Cell>}) -> G.Yes(G.has_no(six(), j)):
  match t j:
    case N.ASwap{} 0n:
      {==}
    case N.ASwap{} 1n:
      {==}
    case N.ASwap{} 2n:
      {==}
    case N.ASwap{} 3n:
      {==}
    case N.ASwap{} 4n:
      {==}
    case N.ASwap{} 5n:
      {==}
    case N.ASwap{} 6n++m:
      T.no_cell(d, G.Yes(G.has_no(six(), 6n+m)), get_end(m, d, e))
    case N.BSwap{} 0n:
      {==}
    case N.BSwap{} 1n:
      {==}
    case N.BSwap{} 2n:
      {==}
    case N.BSwap{} 3n:
      {==}
    case N.BSwap{} 4n:
      {==}
    case N.BSwap{} 5n:
      {==}
    case N.BSwap{} 6n++m:
      T.no_cell(d, G.Yes(G.has_no(six(), 6n+m)), get_end(m, d, e))
    case N.CSwap{} 0n:
      {==}
    case N.CSwap{} 1n:
      {==}
    case N.CSwap{} 2n:
      {==}
    case N.CSwap{} 3n:
      {==}
    case N.CSwap{} 4n:
      {==}
    case N.CSwap{} 5n:
      {==}
    case N.CSwap{} 6n++m:
      T.no_cell(d, G.Yes(G.has_no(six(), 6n+m)), get_end(m, d, e))
    case N.BSpin{} 0n:
      {==}
    case N.BSpin{} 1n:
      {==}
    case N.BSpin{} 2n:
      {==}
    case N.BSpin{} 3n:
      {==}
    case N.BSpin{} 4n:
      {==}
    case N.BSpin{} 5n:
      {==}
    case N.BSpin{} 6n++m:
      T.no_cell(d, G.Yes(G.has_no(six(), 6n+m)), get_end(m, d, e))
    case N.ASpin{} 0n:
      {==}
    case N.ASpin{} 1n:
      {==}
    case N.ASpin{} 2n:
      {==}
    case N.ASpin{} 3n:
      {==}
    case N.ASpin{} 4n:
      {==}
    case N.ASpin{} 5n:
      {==}
    case N.ASpin{} 6n++m:
      T.no_cell(d, G.Yes(G.has_no(six(), 6n+m)), get_end(m, d, e))
    case N.ASame{} 0n:
      {==}
    case N.ASame{} 1n:
      {==}
    case N.ASame{} 2n:
      {==}
    case N.ASame{} 3n:
      {==}
    case N.ASame{} 4n:
      {==}
    case N.ASame{} 5n:
      {==}
    case N.ASame{} 6n++m:
      T.no_cell(d, G.Yes(G.has_no(six(), 6n+m)), get_end(m, d, e))
    case N.BSame{} 0n:
      {==}
    case N.BSame{} 1n:
      {==}
    case N.BSame{} 2n:
      {==}
    case N.BSame{} 3n:
      {==}
    case N.BSame{} 4n:
      {==}
    case N.BSame{} 5n:
      {==}
    case N.BSame{} 6n++m:
      T.no_cell(d, G.Yes(G.has_no(six(), 6n+m)), get_end(m, d, e))
    case N.CSame{} 0n:
      {==}
    case N.CSame{} 1n:
      {==}
    case N.CSame{} 2n:
      {==}
    case N.CSame{} 3n:
      {==}
    case N.CSame{} 4n:
      {==}
    case N.CSame{} 5n:
      {==}
    case N.CSame{} 6n++m:
      T.no_cell(d, G.Yes(G.has_no(six(), 6n+m)), get_end(m, d, e))
    case N.BFlip{} 0n:
      {==}
    case N.BFlip{} 1n:
      {==}
    case N.BFlip{} 2n:
      {==}
    case N.BFlip{} 3n:
      {==}
    case N.BFlip{} 4n:
      {==}
    case N.BFlip{} 5n:
      {==}
    case N.BFlip{} 6n++m:
      T.no_cell(d, G.Yes(G.has_no(six(), 6n+m)), get_end(m, d, e))
    case N.AFlip{} 0n:
      {==}
    case N.AFlip{} 1n:
      {==}
    case N.AFlip{} 2n:
      {==}
    case N.AFlip{} 3n:
      {==}
    case N.AFlip{} 4n:
      {==}
    case N.AFlip{} 5n:
      {==}
    case N.AFlip{} 6n++m:
      T.no_cell(d, G.Yes(G.has_no(six(), 6n+m)), get_end(m, d, e))

def cover_get(js: +List<Nat>, +cs: +List<G.Cell>, +s: Nat, +c: G.Cell, +j: Nat, +m: G.Yes(G.has_no(js, j)), +h: G.Yes(G.cover_all(js, cs, s, c))) -> G.Yes(G.covers_no(List.get(&2, G.Cell, cs, j), s, c)):
  match js:
    case Nil{}:
      Empty.absurd(G.Yes(G.covers_no(List.get(&2, G.Cell, cs, j), s, c)), M.clash(m))
    case Con{+i, +r}:
      +a = {G.covers_no(List.get(&2, G.Cell, cs, i), s, c) : Bool}
      C.or_do(Nat.is_eq(i, j), G.has_no(r, j), M.Yes(G.covers_no(List.get(&2, G.Cell, cs, j), s, c)), m, +z => (%C.nat_true(i, j, z) : M.Yes(G.covers_no(List.get(&2, G.Cell, cs, _), s, c))
        S.both_l(a, G.cover_all(r, cs, s, c), h)), +z => cover_get(r, cs, s, c, j, z, S.both_r(a, G.cover_all(r, cs, s, c), h)))

def Over(+v: E.Env, +u: B.Tile, +j: Nat) -> Data:
  M.Both(G.Yes(G.has_no(six(), j)), M.Yes(B.covers(u, G.sx(E.left(v), cell(v, j)), G.sy(E.low(v), cell(v, j)))))

def over_at(m: Maybe<&2, G.Cell>, +t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +k: Nat, +u: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, u, s, p), +j: Nat, +e: {List.get(&2, G.Cell, G.cells_of(E.frame(v)), j) == m : Maybe<&2, G.Cell>}, +y: G.Yes(G.covers_no(m, G.size_of(p), G.at_of(p)))) -> Over(v, u, j):
  match m:
    case None{}:
      Empty.absurd(Over(v, u, j), M.clash(y))
    case Some{+d}:
      (in_six(t0, j, d, (%fr : {List.get(&2, G.Cell, G.cells_of(_), j) == Some{d} : Maybe<&2, G.Cell>}
        e)), (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells_of(E.frame(v)), j), Some{d}, e) : M.Yes(B.covers(u, G.sx(E.left(v), T.cell_of(_)), G.sy(E.low(v), T.cell_of(_))))
        T.sits_over(u, E.left(v), E.low(v), G.size_of(p), G.at_of(p), d, E.s_sits(v, k, u, s, p, h), E.s_size(v, k, u, s, p, h), T.cover_low(E.left(v), E.low(v), G.size_of(p), G.at_of(p), d, y))))

# A block of the print covers each tile of its seat.
def seat_over(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +k: Nat, +u: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, u, s, p), +j: Nat, +m: G.Yes(G.has_no(G.js_of(p), j))) -> Over(v, u, j):
  over_at(List.get(&2, G.Cell, G.cells_of(E.frame(v)), j), t0, v, fr, k, u, s, p, h, j, {==}, cover_get(G.js_of(p), G.cells_of(E.frame(v)), G.size_of(p), G.at_of(p), j, m, T.covers_of(p, E.frame(v), E.foot(v), E.has_of(v, fa, k, u, s, p, h))))

# ---- What stands at the smelter ----

def unl_dev(b: B.Block, +h: M.Yes(Fl.is_unl(b))) -> M.Yes(HE.dev(b)):
  match b:
    case B.Smelter{}:
      h
    case B.Node{}:
      h
    case B.Conveyor{}:
      h
    case B.Titanium{}:
      h
    case B.Armored{}:
      h
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      h
    case B.Bridge{}:
      h
    case B.Phase{}:
      h
    case B.Sorter{}:
      h
    case B.Inverted{}:
      h
    case B.Router{}:
      h
    case B.Distributor{}:
      h
    case B.Overflow{}:
      h
    case B.Underflow{}:
      h
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      h
    case B.Void{}:
      h

def touch_got(m: Maybe<&2, Game.Rot>, +h: M.Yes(Fl.touched(m))) -> &o:Game.Rot -> {m == Some{o} : Maybe<&2, Game.Rot>}:
  match m:
    case None{}:
      Empty.absurd(&o:Game.Rot -> {None{} == Some{o} : Maybe<&2, Game.Rot>}, M.clash(h))
    case Some{+o}:
      (o, {==})

# A tile of the strip that u covers and that has the smelter at a side.
def Mark(+v: E.Env, +u: B.Tile, +q: Nat) -> Type:
  &j:Nat -> (Over(v, u, j) & M.Yes(at_fire(E.foot(v), j, q)))

def mark_fired(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +k: Nat, +u: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, u, s, p), +q: Nat, +o: Game.Rot, x: S.Fired(G.js_of(p), E.foot(v), G.tn(G.turn_of(E.frame(v)), o), q)) -> Mark(v, u, q):
  (+j, y) = x
  (+m, sd) = y
  (j, (seat_over(t0, v, fr, fa, k, u, s, p, h, j, m), at_fire_by(G.tn(G.turn_of(E.frame(v)), o), E.foot(v), j, q, sd)))

def mark_all(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +k: Nat, +u: B.Tile, +l: Nat, +w: B.Tile, +q: Nat, +c: G.Cell, +fi: F.Fired(v, l, w, q, c), +s: Nat, +p: G.Seat, +st: E.Seated(v, k, u, s, p), +o: Game.Rot, +e: {B.touching(u, w) == Some{o} : Maybe<&2, Game.Rot>}) -> Mark(v, u, q):
  mark_fired(t0, v, fr, fa, k, u, s, p, st, q, o, F.fire_met(v, fa, k, u, s, p, st, l, w, q, c, fi, o, e))

def mark_seat(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +k: Nat, +u: B.Tile, +l: Nat, +w: B.Tile, +q: Nat, +c: G.Cell, +fi: F.Fired(v, l, w, q, c), h: HE.Seat(v, k, u), g: &o:Game.Rot -> {B.touching(u, w) == Some{o} : Maybe<&2, Game.Rot>}) -> Mark(v, u, q):
  (+s, h1) = h
  (+p, st) = h1
  (+o, e) = g
  mark_all(t0, v, fr, fa, k, u, l, w, q, c, fi, s, p, st, o, e)

def mark(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: Z.Laid(v), +k: Nat, +u: B.Tile, +e: C.At(E.site(v), k, u), +l: Nat, +w: B.Tile, +q: Nat, +c: G.Cell, +fi: F.Fired(v, l, w, q, c), +un: M.Yes(Fl.is_unl(B.block_of(u))), +to: M.Yes(Fl.touched(B.touching(u, w)))) -> Mark(v, u, q):
  mark_seat(t0, v, fr, fa, k, u, l, w, q, c, fi, HE.dev_seat(v, la, k, u, e, unl_dev(B.block_of(u), un)), touch_got(B.touching(u, w), to))

def no_of(b: Bool, f: M.Yes(b) -> Empty) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, f({==}))
    case False{}:
      {==}

def lift_go(+v: E.Env, +ap: M.Yes(B.apart(E.site(v))), +u: B.Tile, +r: +List<B.Tile>, +p: Nat, +q: Nat, +e: {H.skip(p, E.site(v)) == u <> r : +List<B.Tile>}, +own: M.Yes(Fl.is_unl(B.block_of(u)) && Nat.is_lt(p, E.own(v))), +j: Nat, ov: Over(v, u, j), +af: M.Yes(at_fire(E.foot(v), j, q))) -> M.Yes(Nat.is_le(Nat.add(1n, tot(six(), v, q, r, 1n+p)), tot(six(), v, q, u <> r, p))):
  (m, co0) = ov
  +co = {co0 : M.Yes(B.covers(u, G.sx(E.left(v), cell(v, j)), G.sy(E.low(v), cell(v, j))))}
  +x = {G.sx(E.left(v), cell(v, j)) : Nat}
  +y = {G.sy(E.low(v), cell(v, j)) : Nat}
  +a = {at_fire(E.foot(v), j, q) : Bool}
  +b = {cov(r, 1n+p, E.own(v), x, y) : Bool}
  +o = {Fl.is_unl(B.block_of(u)) && Nat.is_lt(p, E.own(v)) : Bool}
  bump(six(), j, v, q, u, r, p, m, M.joined(a, (o && B.covers(u, x, y)) || b, af, C.or_l(o && B.covers(u, x, y), b, M.joined(o, B.covers(u, x, y), own, co))),
    no_of(a && b, +h => none_twice(E.site(v), ap, p, u, r, E.own(v), e, x, y, co, by_of(r, 1n+p, E.own(v), x, y, M.right(a, b, h)))))

def lift_up(+v: E.Env, +ap: M.Yes(B.apart(E.site(v))), +u: B.Tile, +r: +List<B.Tile>, +p: Nat, +q: Nat, +e: {H.skip(p, E.site(v)) == u <> r : +List<B.Tile>}, +own: M.Yes(Fl.is_unl(B.block_of(u)) && Nat.is_lt(p, E.own(v))), m: Mark(v, u, q)) -> M.Yes(Nat.is_le(Nat.add(1n, tot(six(), v, q, r, 1n+p)), tot(six(), v, q, u <> r, p))):
  (+j, m1) = m
  (ov, af) = m1
  lift_go(v, ap, u, r, p, q, e, own, j, ov, af)

def lift_step(b: Bool, +t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: Z.Laid(v), +l: Nat, +w: B.Tile, +q: Nat, +c: G.Cell, +fi: F.Fired(v, l, w, q, c), +u: B.Tile, +r: +List<B.Tile>, +p: Nat, +e: {H.skip(p, E.site(v)) == u <> r : +List<B.Tile>}, +h: {((Fl.is_unl(B.block_of(u)) && Nat.is_lt(p, E.own(v))) && Fl.touched(B.touching(u, w))) == b : Bool}, +n: Nat, +ih: M.Yes(Nat.is_le(n, tot(six(), v, q, r, 1n+p)))) -> M.Yes(Nat.is_le(Nat.add(PF.bit(b), n), tot(six(), v, q, u <> r, p))):
  match b:
    case True{}:
      +a = {Fl.is_unl(B.block_of(u)) : Bool}
      +o = {Nat.is_lt(p, E.own(v)) : Bool}
      +z = {Fl.touched(B.touching(u, w)) : Bool}
      A.le_trans(1n+n, Nat.add(1n, tot(six(), v, q, r, 1n+p)), tot(six(), v, q, u <> r, p), ih,
        lift_up(v, E.apart_of(v, fa), u, r, p, q, e, M.left(a && o, z, h), mark(t0, v, fr, fa, la, p, u, Fl.head_tile(p, u, r, E.site(v), e), l, w, q, c, fi, M.left(a, o, M.left(a && o, z, h)), M.right(a && o, z, h))))
    case False{}:
      A.le_trans(n, tot(six(), v, q, r, 1n+p), tot(six(), v, q, u <> r, p), ih, tot_more(six(), v, q, u, r, p))

def lifts_tot(qs: +List<B.Tile>, +t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: Z.Laid(v), +l: Nat, +w: B.Tile, +q: Nat, +c: G.Cell, +fi: F.Fired(v, l, w, q, c), +p: Nat, +e: {H.skip(p, E.site(v)) == qs : +List<B.Tile>}) -> M.Yes(Nat.is_le(TG.lifts(qs, p, E.own(v), w), tot(six(), v, q, qs, p))):
  match qs:
    case Nil{}:
      A.zero_le(tot(six(), v, q, Nil{}, p))
    case Con{+u, +r}:
      lift_step((Fl.is_unl(B.block_of(u)) && Nat.is_lt(p, E.own(v))) && Fl.touched(B.touching(u, w)), t0, v, fr, fa, la, l, w, q, c, fi, u, r, p, e, {==}, TG.lifts(r, 1n+p, E.own(v), w), lifts_tot(r, t0, v, fr, fa, la, l, w, q, c, fi, 1n+p, Fl.tail_tiles(p, u, r, E.site(v), e)))

# ---- What the strip counts ----

def said(js: +List<Nat>, +f: +List<K.Sides>, +ms: +List<K.Mask>, +q: Nat) -> Nat:
  match js:
    case Nil{}:
      0n
    case Con{+j, r}:
      Nat.add(K.bit(at_fire(f, j, q) && K.any(K.Unls{}, K.kinds(ms, j))), said(r, f, ms, q))

def all_low(js: +List<Nat>) -> Bool:
  match js:
    case Nil{}:
      True{}
    case Con{j, r}:
      Nat.is_lt(j, 6n) && all_low(r)

def bits(a: Bool, b: Bool, f: M.Yes(a) -> M.Yes(b)) -> M.Yes(Nat.is_le(PF.bit(a), K.bit(b))):
  match a b:
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(f({==})))

def unl_kind(t: B.Tile, +v: E.Env, +k: Nat, +h: M.Yes(Fl.is_unl(B.block_of(t)))) -> M.Yes(K.ask(K.Unls{}, E.kind(v, t, k))):
  match t:
    case B.Tile{b, +x, +y, +r, +it, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Smelter{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Node{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Node{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Conveyor{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Conveyor{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Titanium{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Titanium{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Armored{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Armored{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Plastanium{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Plastanium{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Junction{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Junction{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Bridge{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Bridge{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Phase{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Phase{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Sorter{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Sorter{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Inverted{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Inverted{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Router{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Router{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Distributor{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Distributor{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Overflow{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Overflow{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Underflow{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Underflow{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Driver{}, x, y, r, it, to, ls}, k))), M.clash(h))
        case B.Void{}:
          Empty.absurd(M.Yes(K.ask(K.Unls{}, E.kind(v, B.Tile{B.Void{}, x, y, r, it, to, ls}, k))), M.clash(h))

def shown_all(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +i: Nat, +u: B.Tile, +un: M.Yes(Fl.is_unl(B.block_of(u))), +co: M.Yes(B.covers(u, G.sx(E.left(v), cell(v, j)), G.sy(E.low(v), cell(v, j)))), +s: Nat, +p: G.Seat, +st: E.Seated(v, i, u, s, p)) -> M.Yes(K.any(K.Unls{}, K.kinds(V.single(E.view(v)), j))):
  +ho = {HE.holds_at(t0, v, fr, fa, j, lt, i, u, unl_dev(B.block_of(u), un), (%fr : M.Yes(B.covers(u, G.sx(E.left(v), T.cell_of(List.get(&2, G.Cell, G.cells_of(_), j))), G.sy(E.low(v), T.cell_of(List.get(&2, G.Cell, G.cells_of(_), j)))))
    co), s, p, st) : HE.Holds(v, j, i, u, s, p)}
  HE.any_one(K.Unls{}, E.view(v), j, E.kind(v, u, i), R.are_at(G.js_of(p), E.view(v), E.kind(v, u, i), j, E.are_of(v, fa, i, u, s, p, st), HE.h_has(v, j, i, u, s, p, ho)), unl_kind(u, v, i, un))

def shown_seat(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +i: Nat, +u: B.Tile, +un: M.Yes(Fl.is_unl(B.block_of(u))), +co: M.Yes(B.covers(u, G.sx(E.left(v), cell(v, j)), G.sy(E.low(v), cell(v, j)))), h: HE.Seat(v, i, u)) -> M.Yes(K.any(K.Unls{}, K.kinds(V.single(E.view(v)), j))):
  (+s, h1) = h
  (+p, st) = h1
  shown_all(t0, v, fr, fa, j, lt, i, u, un, co, s, p, st)

def shown(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: Z.Laid(v), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), h: By(E.site(v), 0n, E.own(v), G.sx(E.left(v), cell(v, j)), G.sy(E.low(v), cell(v, j)))) -> M.Yes(K.any(K.Unls{}, K.kinds(V.single(E.view(v)), j))):
  (+i, a) = h
  (+u, b) = a
  (+e, c) = b
  (+un, d) = c
  (g, co) = d
  shown_seat(t0, v, fr, fa, j, lt, i, u, un, co, HE.dev_seat(v, la, i, u, e, unl_dev(B.block_of(u), un)))

def under(js: +List<Nat>, +t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: Z.Laid(v), +q: Nat, +six_in: G.Yes(all_low(js))) -> M.Yes(Nat.is_le(tot(js, v, q, E.site(v), 0n), said(js, E.foot(v), V.single(E.view(v)), q))):
  match js:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +a = {at_fire(E.foot(v), j, q) : Bool}
      +b = {cov(E.site(v), 0n, E.own(v), G.sx(E.left(v), cell(v, j)), G.sy(E.low(v), cell(v, j))) : Bool}
      +c = {K.any(K.Unls{}, K.kinds(V.single(E.view(v)), j)) : Bool}
      A.add_le_add(PF.bit(a && b), K.bit(a && c), tot(r, v, q, E.site(v), 0n), said(r, E.foot(v), V.single(E.view(v)), q),
        bits(a && b, a && c, +h => M.joined(a, c, M.left(a, b, h), shown(t0, v, fr, fa, la, j, M.left(Nat.is_lt(j, 6n), all_low(r), six_in), by_of(E.site(v), 0n, E.own(v), G.sx(E.left(v), cell(v, j)), G.sy(E.low(v), cell(v, j)), M.right(a, b, h))))),
        under(r, t0, v, fr, fa, la, q, M.right(Nat.is_lt(j, 6n), all_low(r), six_in)))

def said_all(t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +q: Nat) -> {said(six(), N.foot(t), V.single(E.view(N.env(t, tiles, ins, outs))), q) == K.drains(N.foot(t), V.single(E.view(N.env(t, tiles, ins, outs))), q) : Nat}:
  match t:
    case N.ASwap{}:
      {==}
    case N.BSwap{}:
      {==}
    case N.CSwap{}:
      {==}
    case N.BSpin{}:
      {==}
    case N.ASpin{}:
      {==}
    case N.ASame{}:
      {==}
    case N.BSame{}:
      {==}
    case N.CSame{}:
      {==}
    case N.BFlip{}:
      {==}
    case N.AFlip{}:
      {==}

# At most as many unloaders touch smelter q as the strip counts there.
def lifts_few(+t0: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +fa: E.Facts(N.env(t0, tiles, ins, outs)), +la: Z.Laid(N.env(t0, tiles, ins, outs)), +l: Nat, +w: B.Tile, +q: Nat, +c: G.Cell, +fi: F.Fired(N.env(t0, tiles, ins, outs), l, w, q, c)) ->
    M.Yes(Nat.is_le(TG.lifts(C.ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), w), K.drains(N.foot(t0), V.single(E.view(N.env(t0, tiles, ins, outs))), q))):
  +v = {N.env(t0, tiles, ins, outs) : E.Env}
  %said_all(t0, tiles, ins, outs, q) : M.Yes(Nat.is_le(TG.lifts(C.ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), w), _))
  A.le_trans(TG.lifts(E.site(v), 0n, E.own(v), w), tot(six(), v, q, E.site(v), 0n), said(six(), E.foot(v), V.single(E.view(v)), q), lifts_tot(E.site(v), t0, v, {==}, fa, la, l, w, q, c, fi, 0n, {==}), under(six(), t0, v, {==}, fa, la, q, {==}))
