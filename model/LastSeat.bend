import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastPlace.bend as G
import ./Machine.bend as M

# What the tables of LastFrames say of two blocks of a design with one of the ten drawings.

def false_yes(-Z: Type, h: G.Yes(False{})) -> Z:
  Empty.absurd(Z, M.clash(h))

def both_l(a: Bool, -b: Bool, h: G.Yes(a && b)) -> G.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def both_r(a: Bool, -b: Bool, h: G.Yes(a && b)) -> G.Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      false_yes(G.Yes(b), h)

def either(a: Bool, -b: Bool, -Z: Type, h: G.Yes(a || b), f: G.Yes(a) -> Z, g: G.Yes(b) -> Z) -> Z:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(h)

def or_a(a: Bool, -b: Bool, h: G.Yes(a)) -> G.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      false_yes(G.Yes(b), h)

def or_b(a: Bool, -b: Bool, h: G.Yes(b)) -> G.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def num_true(a: Nat, b: Nat, h: G.Yes(Nat.is_eq(a, b))) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      false_yes({0n == 1n+q : Nat}, h)
    case 1n+p 0n:
      false_yes({1n+p == 0n : Nat}, h)
    case 1n+p 1n+q:
      Equal.cong(Nat, Nat, x => 1n+x, p, q, num_true(p, q, h))

def num_same(a: Nat) -> G.Yes(Nat.is_eq(a, a)):
  match a:
    case 0n:
      {==}
    case 1n+p:
      num_same(p)

# ---- Sides ----

def side_true(s: K.Side, t: K.Side, h: G.Yes(G.is_side(s, t))) -> {s == t : K.Side}:
  match s t:
    case K.Rim{} K.Rim{}:
      {==}
    case K.Rim{} K.By{k}:
      false_yes({K.Rim{} == K.By{k} : K.Side}, h)
    case K.Rim{} K.Fire{k}:
      false_yes({K.Rim{} == K.Fire{k} : K.Side}, h)
    case K.By{j} K.Rim{}:
      false_yes({K.By{j} == K.Rim{} : K.Side}, h)
    case K.By{j} K.By{k}:
      Equal.cong(Nat, K.Side, x => K.By{x}, j, k, num_true(j, k, h))
    case K.By{j} K.Fire{k}:
      false_yes({K.By{j} == K.Fire{k} : K.Side}, h)
    case K.Fire{j} K.Rim{}:
      false_yes({K.Fire{j} == K.Rim{} : K.Side}, h)
    case K.Fire{j} K.By{k}:
      false_yes({K.Fire{j} == K.By{k} : K.Side}, h)
    case K.Fire{j} K.Fire{k}:
      Equal.cong(Nat, K.Side, x => K.Fire{x}, j, k, num_true(j, k, h))

# Some tile of js has a tile of ks on its side x.
def Met(+js: +List<Nat>, +ks: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot) -> Type:
  &j:Nat -> &k:Nat -> (G.Yes(G.has_no(js, j)) & (G.Yes(G.has_no(ks, k)) & ({K.side(f, j, x) == K.By{k} : K.Side} & {K.side(f, k, K.back(x)) == K.By{j} : K.Side})))

def Fired(+js: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot, +q: Nat) -> Type:
  &j:Nat -> (G.Yes(G.has_no(js, j)) & {K.side(f, j, x) == K.Fire{q} : K.Side})

# The same for one tile j.
def Meets(+j: Nat, +ks: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot) -> Type:
  &k:Nat -> (G.Yes(G.has_no(ks, k)) & ({K.side(f, j, x) == K.By{k} : K.Side} & {K.side(f, k, K.back(x)) == K.By{j} : K.Side}))

def meets_up(+j: Nat, +k0: Nat, +ks: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot, h: Meets(j, ks, f, x)) -> Meets(j, k0 <> ks, f, x):
  (+k, (y, z)) = h
  (k, (or_b(Nat.is_eq(k0, k), G.has_no(ks, k), y), z))

def met_k(ks: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot, +j: Nat, +h: G.Yes(G.some_k(ks, f, x, j))) -> Meets(j, ks, f, x):
  match ks:
    case Nil{}:
      false_yes(Meets(j, Nil{}, f, x), h)
    case Con{+k, +r}:
      +a = {G.is_side(K.side(f, j, x), K.By{k}) : Bool}
      +b = {G.is_side(K.side(f, k, K.back(x)), K.By{j}) : Bool}
      either(G.mutual(f, x, j, k), G.some_k(r, f, x, j), Meets(j, k <> r, f, x), h,
        +m => (k, (or_a(Nat.is_eq(k, k), G.has_no(r, k), num_same(k)), (side_true(K.side(f, j, x), K.By{k}, both_l(a, b, m)), side_true(K.side(f, k, K.back(x)), K.By{j}, both_r(a, b, m))))),
        +m => meets_up(j, k, r, f, x, met_k(r, f, x, j, m)))

def met_up(+j0: Nat, +js: +List<Nat>, +ks: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot, h: Met(js, ks, f, x)) -> Met(j0 <> js, ks, f, x):
  (+j, (+k, (y, z))) = h
  (j, (k, (or_b(Nat.is_eq(j0, j), G.has_no(js, j), y), z)))

def met_here(+j: Nat, +js: +List<Nat>, +ks: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot, h: Meets(j, ks, f, x)) -> Met(j <> js, ks, f, x):
  (+k, z) = h
  (j, (k, (or_a(Nat.is_eq(j, j), G.has_no(js, j), num_same(j)), z)))

def met(js: +List<Nat>, +ks: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot, +h: G.Yes(G.some_jk(js, ks, f, x))) -> Met(js, ks, f, x):
  match js:
    case Nil{}:
      false_yes(Met(Nil{}, ks, f, x), h)
    case Con{+j, +r}:
      either(G.some_k(ks, f, x, j), G.some_jk(r, ks, f, x), Met(j <> r, ks, f, x), h,
        +m => met_here(j, r, ks, f, x, met_k(ks, f, x, j, m)),
        +m => met_up(j, r, ks, f, x, met(r, ks, f, x, m)))

def fired_up(+j0: Nat, +js: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot, +q: Nat, h: Fired(js, f, x, q)) -> Fired(j0 <> js, f, x, q):
  (+j, (y, z)) = h
  (j, (or_b(Nat.is_eq(j0, j), G.has_no(js, j), y), z))

def fired(js: +List<Nat>, +f: +List<K.Sides>, +x: Game.Rot, +q: Nat, +h: G.Yes(G.some_fire(js, f, x, q))) -> Fired(js, f, x, q):
  match js:
    case Nil{}:
      false_yes(Fired(Nil{}, f, x, q), h)
    case Con{+j, +r}:
      either(G.is_side(K.side(f, j, x), K.Fire{q}), G.some_fire(r, f, x, q), Fired(j <> r, f, x, q), h,
        +m => (j, (or_a(Nat.is_eq(j, j), G.has_no(r, j), num_same(j)), side_true(K.side(f, j, x), K.Fire{q}, m))),
        +m => fired_up(j, r, f, x, q, fired(r, f, x, q, m)))

# ---- Seats and smelters of a frame ----

def fst(-X: Data, -Y: Data, h: M.Both(X, Y)) -> X:
  (a, b) = h
  a

def snd(-X: Data, -Y: Data, h: M.Both(X, Y)) -> Y:
  (a, b) = h
  b

# p is one of the seats.
def SeatIn(ps: +List<G.Seat>, +p: G.Seat) -> Type:
  match ps:
    case Nil{}:
      Empty
    case Con{+q, r}:
      {q == p : G.Seat} | SeatIn(r, p)

# Smelter number q of a list that starts with number k stands at c.
def OvenIn(os: +List<G.Cell>, +k: Nat, +q: Nat, +c: G.Cell) -> Type:
  match os:
    case Nil{}:
      Empty
    case Con{+o, r}:
      M.Both({o == c : G.Cell}, {k == q : Nat}) | OvenIn(r, 1n+k, q, c)

def seat_seats_at(qs: +List<G.Seat>, +q: G.Seat, +p: G.Seat, +t: G.Turn, +f: +List<K.Sides>, w: SeatIn(qs, q), +h: G.Yes(G.seat_seats(qs, p, t, f))) ->
    G.Yes(G.meets(G.touch_at(0n, 0n, G.size_of(p), G.at_of(p), G.size_of(q), G.at_of(q)), t, f, G.js_of(p), G.js_of(q))):
  match qs:
    case Nil{}:
      Empty.absurd(G.Yes(G.meets(G.touch_at(0n, 0n, G.size_of(p), G.at_of(p), G.size_of(q), G.at_of(q)), t, f, G.js_of(p), G.js_of(q))), w)
    case Con{+q0, +r}:
      match w:
        case Inl{e}:
          +a = {G.meets(G.touch_at(0n, 0n, G.size_of(p), G.at_of(p), G.size_of(q0), G.at_of(q0)), t, f, G.js_of(p), G.js_of(q0)) : Bool}
          (%e : G.Yes(G.meets(G.touch_at(0n, 0n, G.size_of(p), G.at_of(p), G.size_of(_), G.at_of(_)), t, f, G.js_of(p), G.js_of(_)))
            both_l(a, G.seat_seats(r, p, t, f), h))
        case Inr{v}:
          +a = {G.meets(G.touch_at(0n, 0n, G.size_of(p), G.at_of(p), G.size_of(q0), G.at_of(q0)), t, f, G.js_of(p), G.js_of(q0)) : Bool}
          seat_seats_at(r, q, p, t, f, v, both_r(a, G.seat_seats(r, p, t, f), h))

def OvenBeside(+p: G.Seat, +c: G.Cell, +q: Nat, +t: G.Turn, +f: +List<K.Sides>) -> Data:
  M.Both(G.Yes(G.drops(G.touch_at(0n, 0n, G.size_of(p), G.at_of(p), 2n, c), t, f, G.js_of(p), q)), G.Yes(G.lifts(G.touch_at(0n, 0n, 2n, c, G.size_of(p), G.at_of(p)), t, f, G.js_of(p), q)))

def seat_ovens_at(os: +List<G.Cell>, +k: Nat, +q: Nat, +c: G.Cell, +p: G.Seat, +t: G.Turn, +f: +List<K.Sides>, w: OvenIn(os, k, q, c), +h: G.Yes(G.seat_ovens(os, k, p, t, f))) -> OvenBeside(p, c, q, t, f):
  match os:
    case Nil{}:
      Empty.absurd(OvenBeside(p, c, q, t, f), w)
    case Con{+o, +r}:
      match w:
        case Inl{+e}:
          +a = {G.drops(G.touch_at(0n, 0n, G.size_of(p), G.at_of(p), 2n, o), t, f, G.js_of(p), k) : Bool}
          +b = {G.lifts(G.touch_at(0n, 0n, 2n, o, G.size_of(p), G.at_of(p)), t, f, G.js_of(p), k) : Bool}
          (%fst({o == c : G.Cell}, {k == q : Nat}, e) : OvenBeside(p, _, q, t, f)
            (%snd({o == c : G.Cell}, {k == q : Nat}, e) : OvenBeside(p, o, _, t, f)
              (both_l(a, b, both_l(a && b, G.seat_ovens(r, 1n+k, p, t, f), h)), both_r(a, b, both_l(a && b, G.seat_ovens(r, 1n+k, p, t, f), h)))))
        case Inr{v}:
          +a = {G.drops(G.touch_at(0n, 0n, G.size_of(p), G.at_of(p), 2n, o), t, f, G.js_of(p), k) : Bool}
          +b = {G.lifts(G.touch_at(0n, 0n, 2n, o, G.size_of(p), G.at_of(p)), t, f, G.js_of(p), k) : Bool}
          seat_ovens_at(r, 1n+k, q, c, p, t, f, v, both_r(a && b, G.seat_ovens(r, 1n+k, p, t, f), h))

def SeatOk(+p: G.Seat, +g: G.Frame, +f: +List<K.Sides>) -> Data:
  M.Both(G.Yes(G.seat_seats(G.seats_of(g), p, G.turn_of(g), f)), G.Yes(G.seat_ovens(G.ovens_of(g), 0n, p, G.turn_of(g), f)))

def seat_ok(ps: +List<G.Seat>, +p: G.Seat, +g: G.Frame, +f: +List<K.Sides>, w: SeatIn(ps, p), +h: G.Yes(G.beside_ok(ps, g, f))) -> SeatOk(p, g, f):
  match ps:
    case Nil{}:
      Empty.absurd(SeatOk(p, g, f), w)
    case Con{+p0, +r}:
      match w:
        case Inl{e}:
          +a = {G.seat_seats(G.seats_of(g), p0, G.turn_of(g), f) : Bool}
          +b = {G.seat_ovens(G.ovens_of(g), 0n, p0, G.turn_of(g), f) : Bool}
          (%e : SeatOk(_, g, f)
            (both_l(a, b, both_l(a && b, G.beside_ok(r, g, f), h)), both_r(a, b, both_l(a && b, G.beside_ok(r, g, f), h))))
        case Inr{v}:
          +a = {G.seat_seats(G.seats_of(g), p0, G.turn_of(g), f) : Bool}
          +b = {G.seat_ovens(G.ovens_of(g), 0n, p0, G.turn_of(g), f) : Bool}
          seat_ok(r, p, g, f, v, both_r(a && b, G.beside_ok(r, g, f), h))

# ---- Two blocks that touch, wherever the box stands ----

# Seats p and q touch, q on side d of p: a tile of p has a tile of q on that side.
def seats_meet(+g: G.Frame, +f: +List<K.Sides>, +lx: Nat, +ly: Nat, +p: G.Seat, +q: G.Seat, +d: Game.Rot, wp: SeatIn(G.seats_of(g), p), wq: SeatIn(G.seats_of(g), q), +ok: G.Yes(G.beside_ok(G.seats_of(g), g, f)),
  +e: {G.touch_at(lx, ly, G.size_of(p), G.at_of(p), G.size_of(q), G.at_of(q)) == Some{d} : Maybe<&2, Game.Rot>}) -> Met(G.js_of(p), G.js_of(q), f, G.tn(G.turn_of(g), d)):
  +t0 = {G.touch_at(0n, 0n, G.size_of(p), G.at_of(p), G.size_of(q), G.at_of(q)) : Maybe<&2, Game.Rot>}
  +t1 = {G.touch_at(lx, ly, G.size_of(p), G.at_of(p), G.size_of(q), G.at_of(q)) : Maybe<&2, Game.Rot>}
  +e0 = {Equal.trans(Maybe<&2, Game.Rot>, t0, t1, Some{d}, Equal.sym(Maybe<&2, Game.Rot>, t1, t0, G.touch_low(lx, ly, G.size_of(p), G.at_of(p), G.size_of(q), G.at_of(q))), e) : {t0 == Some{d} : Maybe<&2, Game.Rot>}}
  +o = {seat_ok(G.seats_of(g), p, g, f, wp, ok) : SeatOk(p, g, f)}
  met(G.js_of(p), G.js_of(q), f, G.tn(G.turn_of(g), d), (%e0 : G.Yes(G.meets(_, G.turn_of(g), f, G.js_of(p), G.js_of(q)))
    seat_seats_at(G.seats_of(g), q, p, G.turn_of(g), f, wq, fst(G.Yes(G.seat_seats(G.seats_of(g), p, G.turn_of(g), f)), G.Yes(G.seat_ovens(G.ovens_of(g), 0n, p, G.turn_of(g), f)), o))))

# Smelter q on side d of the seat p.
def seat_fires(+g: G.Frame, +f: +List<K.Sides>, +lx: Nat, +ly: Nat, +p: G.Seat, +q: Nat, +c: G.Cell, +d: Game.Rot, wp: SeatIn(G.seats_of(g), p), wq: OvenIn(G.ovens_of(g), 0n, q, c), +ok: G.Yes(G.beside_ok(G.seats_of(g), g, f)),
  +e: {G.touch_at(lx, ly, G.size_of(p), G.at_of(p), 2n, c) == Some{d} : Maybe<&2, Game.Rot>}) -> Fired(G.js_of(p), f, G.tn(G.turn_of(g), d), q):
  +t0 = {G.touch_at(0n, 0n, G.size_of(p), G.at_of(p), 2n, c) : Maybe<&2, Game.Rot>}
  +t1 = {G.touch_at(lx, ly, G.size_of(p), G.at_of(p), 2n, c) : Maybe<&2, Game.Rot>}
  +e0 = {Equal.trans(Maybe<&2, Game.Rot>, t0, t1, Some{d}, Equal.sym(Maybe<&2, Game.Rot>, t1, t0, G.touch_low(lx, ly, G.size_of(p), G.at_of(p), 2n, c)), e) : {t0 == Some{d} : Maybe<&2, Game.Rot>}}
  +o = {seat_ok(G.seats_of(g), p, g, f, wp, ok) : SeatOk(p, g, f)}
  +b = {seat_ovens_at(G.ovens_of(g), 0n, q, c, p, G.turn_of(g), f, wq, snd(G.Yes(G.seat_seats(G.seats_of(g), p, G.turn_of(g), f)), G.Yes(G.seat_ovens(G.ovens_of(g), 0n, p, G.turn_of(g), f)), o)) : OvenBeside(p, c, q, G.turn_of(g), f)}
  fired(G.js_of(p), f, G.tn(G.turn_of(g), d), q, (%e0 : G.Yes(G.drops(_, G.turn_of(g), f, G.js_of(p), q))
    fst(G.Yes(G.drops(t0, G.turn_of(g), f, G.js_of(p), q)), G.Yes(G.lifts(G.touch_at(0n, 0n, 2n, c, G.size_of(p), G.at_of(p)), G.turn_of(g), f, G.js_of(p), q)), b)))

# The seat p on side d of smelter q.
def fire_seats(+g: G.Frame, +f: +List<K.Sides>, +lx: Nat, +ly: Nat, +p: G.Seat, +q: Nat, +c: G.Cell, +d: Game.Rot, wp: SeatIn(G.seats_of(g), p), wq: OvenIn(G.ovens_of(g), 0n, q, c), +ok: G.Yes(G.beside_ok(G.seats_of(g), g, f)),
  +e: {G.touch_at(lx, ly, 2n, c, G.size_of(p), G.at_of(p)) == Some{d} : Maybe<&2, Game.Rot>}) -> Fired(G.js_of(p), f, K.back(G.tn(G.turn_of(g), d)), q):
  +t0 = {G.touch_at(0n, 0n, 2n, c, G.size_of(p), G.at_of(p)) : Maybe<&2, Game.Rot>}
  +t1 = {G.touch_at(lx, ly, 2n, c, G.size_of(p), G.at_of(p)) : Maybe<&2, Game.Rot>}
  +e0 = {Equal.trans(Maybe<&2, Game.Rot>, t0, t1, Some{d}, Equal.sym(Maybe<&2, Game.Rot>, t1, t0, G.touch_low(lx, ly, 2n, c, G.size_of(p), G.at_of(p))), e) : {t0 == Some{d} : Maybe<&2, Game.Rot>}}
  +o = {seat_ok(G.seats_of(g), p, g, f, wp, ok) : SeatOk(p, g, f)}
  +b = {seat_ovens_at(G.ovens_of(g), 0n, q, c, p, G.turn_of(g), f, wq, snd(G.Yes(G.seat_seats(G.seats_of(g), p, G.turn_of(g), f)), G.Yes(G.seat_ovens(G.ovens_of(g), 0n, p, G.turn_of(g), f)), o)) : OvenBeside(p, c, q, G.turn_of(g), f)}
  fired(G.js_of(p), f, K.back(G.tn(G.turn_of(g), d)), q, (%e0 : G.Yes(G.lifts(_, G.turn_of(g), f, G.js_of(p), q))
    snd(G.Yes(G.drops(G.touch_at(0n, 0n, G.size_of(p), G.at_of(p), 2n, c), G.turn_of(g), f, G.js_of(p), q)), G.Yes(G.lifts(t0, G.turn_of(g), f, G.js_of(p), q)), b)))

# ---- The number of a cell, wherever the box stands ----

def eq_low(l: Nat, +i: Nat, +u: Nat) -> {Nat.is_eq(Nat.add(3n+l, i), Nat.add(3n+l, u)) == Nat.is_eq(Nat.add(3n, i), Nat.add(3n, u)) : Bool}:
  match l:
    case 0n:
      {==}
    case 1n+m:
      eq_low(m, i, u)

def no_low(cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +i: Nat, +j: Nat, +k: Nat) -> {G.cell_no(cs, lx, ly, Nat.add(3n+lx, i), Nat.add(3n+ly, j), k) == G.cell_no(cs, 0n, 0n, Nat.add(3n, i), Nat.add(3n, j), k) : Nat}:
  match cs:
    case Nil{}:
      {==}
    case Con{G.Cell{+u, +v}, +r}:
      +w = {G.num_or(Nat.is_eq(Nat.add(3n, i), Nat.add(3n, u)) && Nat.is_eq(Nat.add(3n, j), Nat.add(3n, v)), k, G.cell_no(r, 0n, 0n, Nat.add(3n, i), Nat.add(3n, j), 1n+k)) : Nat}
      %Equal.sym(Bool, Nat.is_eq(Nat.add(3n+lx, i), Nat.add(3n+lx, u)), Nat.is_eq(Nat.add(3n, i), Nat.add(3n, u)), eq_low(lx, i, u)) : {G.num_or(_ && Nat.is_eq(Nat.add(3n+ly, j), Nat.add(3n+ly, v)), k, G.cell_no(r, lx, ly, Nat.add(3n+lx, i), Nat.add(3n+ly, j), 1n+k)) == w : Nat}
      %Equal.sym(Bool, Nat.is_eq(Nat.add(3n+ly, j), Nat.add(3n+ly, v)), Nat.is_eq(Nat.add(3n, j), Nat.add(3n, v)), eq_low(ly, j, v)) : {G.num_or(Nat.is_eq(Nat.add(3n, i), Nat.add(3n, u)) && _, k, G.cell_no(r, lx, ly, Nat.add(3n+lx, i), Nat.add(3n+ly, j), 1n+k)) == w : Nat}
      %Equal.sym(Nat, G.cell_no(r, lx, ly, Nat.add(3n+lx, i), Nat.add(3n+ly, j), 1n+k), G.cell_no(r, 0n, 0n, Nat.add(3n, i), Nat.add(3n, j), 1n+k), no_low(r, lx, ly, i, j, 1n+k)) : {G.num_or(Nat.is_eq(Nat.add(3n, i), Nat.add(3n, u)) && Nat.is_eq(Nat.add(3n, j), Nat.add(3n, v)), k, _) == w : Nat}
      {==}

# Cell number j of the frame.
def CellIn(cs: +List<G.Cell>, +k: Nat, +j: Nat, +c: G.Cell) -> Type:
  OvenIn(cs, k, j, c)

def numbered_at(cs: +List<G.Cell>, +all: +List<G.Cell>, +k: Nat, +j: Nat, +c: G.Cell, w: OvenIn(cs, k, j, c), +h: G.Yes(G.numbered(cs, all, k))) -> {G.number_of(all, c) == j : Nat}:
  match cs w:
    case Nil{} w:
      Empty.absurd({G.number_of(all, c) == j : Nat}, w)
    case Con{+o, +r} Inl{+e}:
      %fst({o == c : G.Cell}, {k == j : Nat}, e) : {G.number_of(all, _) == j : Nat}
      %snd({o == c : G.Cell}, {k == j : Nat}, e) : {G.number_of(all, o) == _ : Nat}
      num_true(G.number_of(all, o), k, both_l(Nat.is_eq(G.number_of(all, o), k), G.numbered(r, all, 1n+k), h))
    case Con{+o, +r} Inr{v}:
      numbered_at(r, all, 1n+k, j, c, v, both_r(Nat.is_eq(G.number_of(all, o), k), G.numbered(r, all, 1n+k), h))

# The site place of cell number j has the number j, wherever the box stands.
def number(+cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +j: Nat, +c: G.Cell, w: OvenIn(cs, 0n, j, c), +h: G.Yes(G.numbered(cs, cs, 0n))) -> {G.cell_no(cs, lx, ly, G.sx(lx, c), G.sy(ly, c), 0n) == j : Nat}:
  match c:
    case G.Cell{+u, +v}:
      Equal.trans(Nat, G.cell_no(cs, lx, ly, Nat.add(3n+lx, u), Nat.add(3n+ly, v), 0n), G.cell_no(cs, 0n, 0n, Nat.add(3n, u), Nat.add(3n, v), 0n), j, no_low(cs, lx, ly, u, v, 0n), numbered_at(cs, cs, 0n, j, G.Cell{u, v}, w, h))
