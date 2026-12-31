import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCheck.bend as V
import ./LastHeld.bend as HE
import ./LastLone.bend as LO
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastShape.bend as N
import ./LastStep.bend as E
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# One inlet for an item in the print: so on the strip too.

# ---- The only inlet ----

def pick_if(b: Bool, p: P.Inlet, m: Maybe<&2, P.Inlet>) -> Maybe<&2, P.Inlet>:
  match b:
    case True{}:
      Some{p}
    case False{}:
      m

def pick(ins: +List<P.Inlet>, +i: M.Item) -> Maybe<&2, P.Inlet>:
  match ins:
    case Nil{}:
      None{}
    case Con{P.Inlet{+u, +w, +d, +k, +q}, r}:
      pick_if(M.same_item(k, i), P.Inlet{u, w, d, k, q}, pick(r, i))

# Its cell of the site, and its side.
def here(m: Maybe<&2, P.Inlet>, +x: Nat, +y: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{P.Inlet{u, w, d, k, q}}:
      Nat.is_eq(4n+u, x) && Nat.is_eq(4n+w, y)

def side(m: Maybe<&2, P.Inlet>, +s: Game.Rot) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{P.Inlet{u, w, d, k, q}}:
      P.same_rot(s, d)

def none_go(b: Bool, -r: +List<P.Inlet>, -i: M.Item, -x: Nat, -y: Nat, -s: Game.Rot, -p: Bool, +z: {Nat.add(M.ones(b), B.inlets_of(r, i)) == 0n : Nat}, +h: M.Yes((b && p) || W.has_in(r, i, x, y, s)), next: {B.inlets_of(r, i) == 0n : Nat} -> M.Yes(W.has_in(r, i, x, y, s)) -> Empty) -> Empty:
  match b:
    case True{}:
      M.clash((%Equal.sym(Nat, 1n+B.inlets_of(r, i), 0n, z) : M.Yes(Nat.is_eq(_, 0n))
        {==}))
    case False{}:
      next(z, h)

def none_in(ins: +List<P.Inlet>, +i: M.Item, +x: Nat, +y: Nat, +s: Game.Rot, +z: {B.inlets_of(ins, i) == 0n : Nat}, +h: M.Yes(W.has_in(ins, i, x, y, s))) -> Empty:
  match ins:
    case Nil{}:
      M.clash(h)
    case Con{P.Inlet{+u, +w, +d, +k, q}, +r}:
      none_go(M.same_item(k, i), r, i, x, y, s, P.same_rot(s, d) && (Nat.is_eq(4n+u, x) && Nat.is_eq(4n+w, y)), z, h, z1 => h1 => none_in(r, i, x, y, s, z1, h1))

def only_go(b: Bool, +r: +List<P.Inlet>, +i: M.Item, +x: Nat, +y: Nat, +s: Game.Rot, +u: Nat, +w: Nat, +d: Game.Rot, +k: M.Item, +q: Rate.Rate, +o: {Nat.add(M.ones(b), B.inlets_of(r, i)) == 1n : Nat}, +h: M.Yes((b && (P.same_rot(s, d) && (Nat.is_eq(4n+u, x) && Nat.is_eq(4n+w, y)))) || W.has_in(r, i, x, y, s)),
    next: {B.inlets_of(r, i) == 1n : Nat} -> M.Yes(W.has_in(r, i, x, y, s)) -> M.Yes(side(pick(r, i), s) && here(pick(r, i), x, y))) -> M.Yes(side(pick_if(b, P.Inlet{u, w, d, k, q}, pick(r, i)), s) && here(pick_if(b, P.Inlet{u, w, d, k, q}, pick(r, i)), x, y)):
  match b:
    case True{}:
      +a = {P.same_rot(s, d) && (Nat.is_eq(4n+u, x) && Nat.is_eq(4n+w, y)) : Bool}
      C.or_do(a, W.has_in(r, i, x, y, s), M.Yes(a), h, +z => z, +z => Empty.absurd(M.Yes(a), none_in(r, i, x, y, s, A.succ_inj(B.inlets_of(r, i), 0n, o), z)))
    case False{}:
      next(o, h)

def only(ins: +List<P.Inlet>, +i: M.Item, +x: Nat, +y: Nat, +s: Game.Rot, +o: {B.inlets_of(ins, i) == 1n : Nat}, +h: M.Yes(W.has_in(ins, i, x, y, s))) -> M.Yes(side(pick(ins, i), s) && here(pick(ins, i), x, y)):
  match ins:
    case Nil{}:
      h
    case Con{P.Inlet{+u, +w, +d, +k, +q}, +r}:
      only_go(M.same_item(k, i), r, i, x, y, s, u, w, d, k, q, o, h, o1 => h1 => only(r, i, x, y, s, o1, h1))

# ---- The cells of the strip ----

def same_cell(c: G.Cell, e: G.Cell) -> Bool:
  match c e:
    case G.Cell{i, j} G.Cell{u, w}:
      Nat.is_eq(i, u) && Nat.is_eq(j, w)

def in_cells(cs: +List<G.Cell>, +c: G.Cell) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case Con{+b, r}:
      same_cell(b, c) || in_cells(r, c)

def once(cs: +List<G.Cell>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, +r}:
      Bool.not(in_cells(r, c)) && once(r)

def cells_once(t: N.Ten) -> M.Yes(once(G.cells_of(N.frame(t)))):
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

# The inlet stands at one of them.
def on(cs: +List<G.Cell>, +m: Maybe<&2, P.Inlet>, +lx: Nat, +ly: Nat) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case Con{+c, r}:
      here(m, G.sx(lx, c), G.sy(ly, c)) || on(r, m, lx, ly)

def here_two(m: Maybe<&2, P.Inlet>, +x: Nat, +y: Nat, +u: Nat, +w: Nat, +a: M.Yes(here(m, x, y)), +b: M.Yes(here(m, u, w))) -> M.Both({x == u : Nat}, {y == w : Nat}):
  match m:
    case None{}:
      Empty.absurd(M.Both({x == u : Nat}, {y == w : Nat}), M.clash(a))
    case Some{P.Inlet{+p, +q, d, k, r}}:
      (Equal.trans(Nat, x, 4n+p, u, Equal.sym(Nat, 4n+p, x, C.nat_true(4n+p, x, M.left(Nat.is_eq(4n+p, x), Nat.is_eq(4n+q, y), a))), C.nat_true(4n+p, u, M.left(Nat.is_eq(4n+p, u), Nat.is_eq(4n+q, w), b))),
        Equal.trans(Nat, y, 4n+q, w, Equal.sym(Nat, 4n+q, y, C.nat_true(4n+q, y, M.right(Nat.is_eq(4n+p, x), Nat.is_eq(4n+q, y), a))), C.nat_true(4n+q, w, M.right(Nat.is_eq(4n+p, u), Nat.is_eq(4n+q, w), b))))

def cell_self(c: G.Cell) -> M.Yes(same_cell(c, c)):
  match c:
    case G.Cell{+i, +j}:
      M.joined(Nat.is_eq(i, i), Nat.is_eq(j, j), A.is_eq_refl(i), A.is_eq_refl(j))

def met_cells(+b: G.Cell, +c: G.Cell, +lx: Nat, +ly: Nat, e: M.Both({G.sx(lx, b) == G.sx(lx, c) : Nat}, {G.sy(ly, b) == G.sy(ly, c) : Nat})) -> M.Yes(same_cell(b, c)):
  (+x, y) = e
  %HE.cell_same(b, c, lx, ly, x, y) : M.Yes(same_cell(b, _))
  cell_self(b)

def on_in(cs: +List<G.Cell>, +c: G.Cell, +m: Maybe<&2, P.Inlet>, +lx: Nat, +ly: Nat, +a: M.Yes(here(m, G.sx(lx, c), G.sy(ly, c))), +h: M.Yes(on(cs, m, lx, ly))) -> M.Yes(in_cells(cs, c)):
  match cs:
    case Nil{}:
      h
    case Con{+b, +r}:
      C.or_do(here(m, G.sx(lx, b), G.sy(ly, b)), on(r, m, lx, ly), M.Yes(in_cells(b <> r, c)), h,
        +z => C.or_l(same_cell(b, c), in_cells(r, c), met_cells(b, c, lx, ly, here_two(m, G.sx(lx, b), G.sy(ly, b), G.sx(lx, c), G.sy(ly, c), z, a))),
        +z => C.or_r(same_cell(b, c), in_cells(r, c), on_in(r, c, m, lx, ly, a, z)))

# ---- Counting ----

def pick_raw(i: K.Item, a: Bool, b: Bool) -> Bool:
  match i:
    case K.Coal{}:
      a
    case K.Sand{}:
      b
    case K.Sil{}:
      False{}

def and_bit(c: Bool, n: Nat) -> Nat:
  match c:
    case True{}:
      n
    case False{}:
      0n

def of_in(i: K.Item, a: Bool, b: Bool, c: Bool, +rw: M.Yes(K.raw(i)), +h: M.Yes(K.ask_port(K.Of{i}, W.port_by(a, b, c)))) -> M.Yes(pick_raw(i, a, b)):
  match i a b c:
    case K.Coal{} True{} True{} True{}:
      {==}
    case K.Coal{} True{} True{} False{}:
      {==}
    case K.Coal{} True{} False{} True{}:
      {==}
    case K.Coal{} True{} False{} False{}:
      {==}
    case K.Coal{} False{} True{} True{}:
      h
    case K.Coal{} False{} True{} False{}:
      h
    case K.Coal{} False{} False{} True{}:
      h
    case K.Coal{} False{} False{} False{}:
      h
    case K.Sand{} True{} True{} True{}:
      {==}
    case K.Sand{} True{} True{} False{}:
      {==}
    case K.Sand{} True{} False{} True{}:
      h
    case K.Sand{} True{} False{} False{}:
      h
    case K.Sand{} False{} True{} True{}:
      {==}
    case K.Sand{} False{} True{} False{}:
      {==}
    case K.Sand{} False{} False{} True{}:
      h
    case K.Sand{} False{} False{} False{}:
      h
    case K.Sil{} a b c:
      Empty.absurd(M.Yes(pick_raw(K.Sil{}, a, b)), M.clash(rw))

def bit_and(a: Bool, b: Bool, c: Bool, f: M.Yes(a) -> M.Yes(b && c)) -> M.Yes(Nat.is_le(K.bit(a), and_bit(c, K.bit(b)))):
  match a b c:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      f({==})
    case True{} False{} True{}:
      f({==})
    case True{} False{} False{}:
      f({==})
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

# The inlet looks out at one side.
def one_dir(t: G.Turn, d: Game.Rot) -> M.Yes(Nat.is_le(Nat.add(K.bit(P.same_rot(G.un(t, Game.East{}), d)), Nat.add(K.bit(P.same_rot(G.un(t, Game.North{}), d)), Nat.add(K.bit(P.same_rot(G.un(t, Game.West{}), d)), K.bit(P.same_rot(G.un(t, Game.South{}), d))))), 1n)):
  match t d:
    case G.Same{} Game.East{}:
      {==}
    case G.Same{} Game.North{}:
      {==}
    case G.Same{} Game.West{}:
      {==}
    case G.Same{} Game.South{}:
      {==}
    case G.Flip{} Game.East{}:
      {==}
    case G.Flip{} Game.North{}:
      {==}
    case G.Flip{} Game.West{}:
      {==}
    case G.Flip{} Game.South{}:
      {==}
    case G.Swap{} Game.East{}:
      {==}
    case G.Swap{} Game.North{}:
      {==}
    case G.Swap{} Game.West{}:
      {==}
    case G.Swap{} Game.South{}:
      {==}
    case G.Spin{} Game.East{}:
      {==}
    case G.Spin{} Game.North{}:
      {==}
    case G.Spin{} Game.West{}:
      {==}
    case G.Spin{} Game.South{}:
      {==}

def one_side(m: Maybe<&2, P.Inlet>, +t: G.Turn) -> M.Yes(Nat.is_le(Nat.add(K.bit(side(m, G.un(t, Game.East{}))), Nat.add(K.bit(side(m, G.un(t, Game.North{}))), Nat.add(K.bit(side(m, G.un(t, Game.West{}))), K.bit(side(m, G.un(t, Game.South{})))))), 1n)):
  match m:
    case None{}:
      {==}
    case Some{P.Inlet{u, w, d, k, q}}:
      one_dir(t, d)

# Four sides of one cell, where the inlet is, and none of the rest.
def c_or(c: Bool, n: Nat) -> Nat:
  match c:
    case True{}:
      1n
    case False{}:
      n

def four_le(c: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +t: Nat, +rest: Nat, +b1: Nat, +b2: Nat, +b3: Nat, +b4: Nat, +h1: M.Yes(Nat.is_le(a1, and_bit(c, b1))), +h2: M.Yes(Nat.is_le(a2, and_bit(c, b2))), +h3: M.Yes(Nat.is_le(a3, and_bit(c, b3))), +h4: M.Yes(Nat.is_le(a4, and_bit(c, b4))), +s: M.Yes(Nat.is_le(Nat.add(b1, Nat.add(b2, Nat.add(b3, b4))), 1n)), +k: M.Yes(Nat.is_le(t, rest)), r0: M.Yes(c) -> {rest == 0n : Nat}) -> M.Yes(Nat.is_le(Nat.add(a1, Nat.add(a2, Nat.add(a3, Nat.add(a4, t)))), c_or(c, rest))):
  match c:
    case True{}:
      +e = {r0({==}) : {rest == 0n : Nat}}
      +t0 = {(%e : M.Yes(Nat.is_le(t, _))
        k) : M.Yes(Nat.is_le(t, 0n))}
      A.le_trans(Nat.add(a1, Nat.add(a2, Nat.add(a3, Nat.add(a4, t)))), Nat.add(b1, Nat.add(b2, Nat.add(b3, b4))), 1n, A.add_le_add(a1, b1, Nat.add(a2, Nat.add(a3, Nat.add(a4, t))), Nat.add(b2, Nat.add(b3, b4)), h1, A.add_le_add(a2, b2, Nat.add(a3, Nat.add(a4, t)), Nat.add(b3, b4), h2, A.add_le_add(a3, b3, Nat.add(a4, t), b4, h3,
        (%A.add_zero(b4) : M.Yes(Nat.is_le(Nat.add(a4, t), _))
          A.add_le_add(a4, b4, t, 0n, h4, t0))))), s)
    case False{}:
      A.add_le_add(a1, 0n, Nat.add(a2, Nat.add(a3, Nat.add(a4, t))), rest, h1, A.add_le_add(a2, 0n, Nat.add(a3, Nat.add(a4, t)), rest, h2, A.add_le_add(a3, 0n, Nat.add(a4, t), rest, h3, A.add_le_add(a4, 0n, t, rest, h4, k))))

def bit_zero(b: Bool, f: M.Yes(b) -> Empty) -> {K.bit(b) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({1n == 0n : Nat}, f({==}))
    case False{}:
      {==}

def or_bit(c: Bool, b: Bool) -> M.Yes(Nat.is_le(c_or(c, K.bit(b)), K.bit(c || b))):
  match c b:
    case True{} b:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def has_raw(i: K.Item, -a: Bool, -b: Bool, -ins: +List<P.Inlet>, -x: Nat, -y: Nat, -s: Game.Rot, +rw: M.Yes(K.raw(i)), +ea: {a == W.has_in(ins, M.Coal{}, x, y, s) : Bool}, +eb: {b == W.has_in(ins, M.Sand{}, x, y, s) : Bool}, h: M.Yes(pick_raw(i, a, b))) -> M.Yes(W.has_in(ins, W.item_of(i), x, y, s)):
  match i:
    case K.Coal{}:
      (%ea : M.Yes(_)
        h)
    case K.Sand{}:
      (%eb : M.Yes(_)
        h)
    case K.Sil{}:
      Empty.absurd(M.Yes(W.has_in(ins, W.item_of(K.Sil{}), x, y, s)), M.clash(rw))

def side_le(+i: K.Item, +rw: M.Yes(K.raw(i)), +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +one: {B.inlets_of(ins, W.item_of(i)) == 1n : Nat}, +x: Nat, +y: Nat, +s: Game.Rot) -> M.Yes(Nat.is_le(K.bit(K.ask_port(K.Of{i}, W.port(ins, outs, x, y, s))), and_bit(here(pick(ins, W.item_of(i)), x, y), K.bit(side(pick(ins, W.item_of(i)), s))))):
  bit_and(K.ask_port(K.Of{i}, W.port(ins, outs, x, y, s)), side(pick(ins, W.item_of(i)), s), here(pick(ins, W.item_of(i)), x, y), +h => only(ins, W.item_of(i), x, y, s, one,
    has_raw(i, W.has_in(ins, M.Coal{}, x, y, s), W.has_in(ins, M.Sand{}, x, y, s), ins, x, y, s, rw, {==}, {==}, of_in(i, W.has_in(ins, M.Coal{}, x, y, s), W.has_in(ins, M.Sand{}, x, y, s), W.has_out(outs, x, y, s), rw, h))))

def count(cs: +List<G.Cell>, +i: K.Item, +rw: M.Yes(K.raw(i)), +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +one: {B.inlets_of(ins, W.item_of(i)) == 1n : Nat}, +di: M.Yes(once(cs))) -> M.Yes(Nat.is_le(V.inlets(W.view(cs, g, lx, ly, ts, n, ins, outs), i), K.bit(on(cs, pick(ins, W.item_of(i)), lx, ly)))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +m = {pick(ins, W.item_of(i)) : Maybe<&2, P.Inlet>}
      +x = {G.sx(lx, c) : Nat}
      +y = {G.sy(ly, c) : Nat}
      +u = {G.turn_of(g) : G.Turn}
      +b = {on(r, m, lx, ly) : Bool}
      +f = {V.inlets(W.view(r, g, lx, ly, ts, n, ins, outs), i) : Nat}
      +s1 = {G.un(u, Game.East{}) : Game.Rot}
      +a1 = {K.bit(K.ask_port(K.Of{i}, W.port(ins, outs, x, y, s1))) : Nat}
      +s2 = {G.un(u, Game.North{}) : Game.Rot}
      +a2 = {K.bit(K.ask_port(K.Of{i}, W.port(ins, outs, x, y, s2))) : Nat}
      +s3 = {G.un(u, Game.West{}) : Game.Rot}
      +a3 = {K.bit(K.ask_port(K.Of{i}, W.port(ins, outs, x, y, s3))) : Nat}
      +s4 = {G.un(u, Game.South{}) : Game.Rot}
      +a4 = {K.bit(K.ask_port(K.Of{i}, W.port(ins, outs, x, y, s4))) : Nat}
      A.le_trans(Nat.add(a1, Nat.add(a2, Nat.add(a3, Nat.add(a4, f)))), c_or(here(m, x, y), K.bit(b)), K.bit(here(m, x, y) || b),
        four_le(here(m, x, y), a1, a2, a3, a4, f, K.bit(b), K.bit(side(m, s1)), K.bit(side(m, s2)), K.bit(side(m, s3)), K.bit(side(m, s4)), side_le(i, rw, ins, outs, one, x, y, s1), side_le(i, rw, ins, outs, one, x, y, s2), side_le(i, rw, ins, outs, one, x, y, s3), side_le(i, rw, ins, outs, one, x, y, s4),
          one_side(m, u), count(r, i, rw, g, lx, ly, ts, n, ins, outs, one, M.right(Bool.not(in_cells(r, c)), once(r), di)), +z => bit_zero(b, +h => LO.not_yes(in_cells(r, c), on_in(r, c, m, lx, ly, z, h), M.left(Bool.not(in_cells(r, c)), once(r), di)))), or_bit(here(m, x, y), b))

