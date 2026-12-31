import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./SharedSize.bend as S
import ./SizesFlood.bend as Fl
import ./SizesKind.bend as K
import ./SizesScan.bend as Sc

# If SizesKind.none says so, no full choice of blocks has a way for coal and sand to every smelter, from two outer
# sides, and a way out for the silicon of each.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Ways on a board ----

# From a over the places ps to z.
def walk(ps: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +a: S.Cell, +z: S.Cell) -> Bool:
  match ps:
    case Nil{}:
      S.same(a, z)
    case Con{+b, r}:
      S.has(K.next(rs, raw, rs, a, Nil{}), b) && walk(r, raw, rs, b, z)

def Way(+raw: Bool, +rs: +List<K.Row>, +a: S.Cell, +z: S.Cell) -> Type:
  &ps:+List<S.Cell> -> Yes(walk(ps, raw, rs, a, z))

def known_get(bs: +List<S.Cell>, +cs: +List<S.Cell>, +b: S.Cell, +y: Yes(Fl.known(bs, cs, Nil{})), h: Yes(S.has(bs, b))) -> Yes(S.has(cs, b)):
  match bs:
    case Nil{}:
      Empty.absurd(Yes(S.has(cs, b)), A.false_true(h))
    case Con{+c, +q}:
      S.either(S.same(c, b), S.has(q, b), Yes(S.has(cs, b)), h,
        +z => Fl.move_has(cs, c, b, S.either(S.has(cs, c), False{}, Yes(S.has(cs, c)), Pl.and_l(S.has(cs, c) || False{}, Fl.known(q, cs, Nil{}), y), w => w, w => Empty.absurd(Yes(S.has(cs, c)), A.false_true(w))), z),
        z => known_get(q, cs, b, Pl.and_r(S.has(cs, c) || False{}, Fl.known(q, cs, Nil{}), y), z))

def kept_get(ws: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +cs: +List<S.Cell>, +a: S.Cell, +y: Yes(Fl.kept(ws, raw, rs, cs, Nil{})), h: Yes(S.has(ws, a))) -> Yes(Fl.known(K.next(rs, raw, rs, a, Nil{}), cs, Nil{})):
  match ws:
    case Nil{}:
      Empty.absurd(Yes(Fl.known(K.next(rs, raw, rs, a, Nil{}), cs, Nil{})), A.false_true(h))
    case Con{+c, +q}:
      +l = {Fl.known(K.next(rs, raw, rs, c, Nil{}), cs, Nil{}) : Bool}
      S.either(S.same(c, a), S.has(q, a), Yes(Fl.known(K.next(rs, raw, rs, a, Nil{}), cs, Nil{})), h,
        z => (%S.same_eq(c, a, z) : Yes(Fl.known(K.next(rs, raw, rs, _, Nil{}), cs, Nil{}))
          Pl.and_l(l, Fl.kept(q, raw, rs, cs, Nil{}), y)),
        z => kept_get(q, raw, rs, cs, a, Pl.and_r(l, Fl.kept(q, raw, rs, cs, Nil{}), y), z))

# A way stays in a closed set.
def walk_in(ps: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +cs: +List<S.Cell>, +a: S.Cell, +z: S.Cell, +k: Yes(Fl.kept(cs, raw, rs, cs, Nil{})), +h: Yes(S.has(cs, a)), +w: Yes(walk(ps, raw, rs, a, z))) -> Yes(S.has(cs, z)):
  match ps:
    case Nil{}:
      Fl.move_has(cs, a, z, h, w)
    case Con{+b, +r}:
      +n = {S.has(K.next(rs, raw, rs, a, Nil{}), b) : Bool}
      walk_in(r, raw, rs, cs, b, z, k, known_get(K.next(rs, raw, rs, a, Nil{}), cs, b, kept_get(cs, raw, rs, cs, a, k, h), Pl.and_l(n, walk(r, raw, rs, b, z), w)), Pl.and_r(n, walk(r, raw, rs, b, z), w))

# What the flood from a holds.
def flood_has(+f: Nat, +raw: Bool, +rs: +List<K.Row>, +cs: +List<S.Cell>, +a: S.Cell, +z: S.Cell, e: {K.grow(f, [a], raw, rs, Nil{}) == Some{cs} : Maybe<&2, +List<S.Cell>>}, w: Way(raw, rs, a, z)) -> Yes(S.has(cs, z)):
  (+ps, y) = w
  +h = {Fl.grown(f, [a], raw, rs, Nil{}, cs, {==}, e) : Fl.Held(raw, rs, Nil{}, [a], cs)}
  +k = {Fl.kept(cs, raw, rs, cs, Nil{}) : Bool}
  walk_in(ps, raw, rs, cs, a, z, Pl.and_r(S.has(cs, a) && True{}, k, h), Pl.and_l(S.has(cs, a), True{}, Pl.and_l(S.has(cs, a) && True{}, k, h)), y)

# ---- From a full choice to an open one ----

def keep_up(a: Bool, b: Bool, +c: S.Cell, +l: +List<S.Cell>, +m: +List<S.Cell>, +x: S.Cell, f: Yes(a) -> Yes(b), g: Yes(S.has(l, x)) -> Yes(S.has(m, x)), h: Yes(S.has(S.keep(a, c, l), x))) -> Yes(S.has(S.keep(b, c, m), x)):
  match a b:
    case True{} True{}:
      S.either(S.same(c, x), S.has(l, x), Yes(S.has(c <> m, x)), h, z => PF.or_l(S.same(c, x), S.has(m, x), z), z => PF.or_r(S.same(c, x), S.has(m, x), g(z)))
    case True{} False{}:
      Empty.absurd(Yes(S.has(m, x)), A.false_true(f({==})))
    case False{} True{}:
      PF.or_r(S.same(c, x), S.has(m, x), g(h))
    case False{} False{}:
      g(h)

def fars_up(ps: +List<K.Pt>, +bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +a: K.Role, +b: K.Role, +x: S.Cell, +i: Yes(Sc.within(ms, ts)), +q: Yes(Sc.fit(b, a)), h: Yes(S.has(K.fars(ps, a, K.paint(bs, ts), Nil{}), x))) -> Yes(S.has(K.fars(ps, b, K.paint(bs, ms), Nil{}), x)):
  match ps:
    case Nil{}:
      h
    case Con{K.Pt{+d, +c}, +r}:
      +u = {K.kind_at(K.paint(bs, ts), c) : K.Role}
      +v = {K.kind_at(K.paint(bs, ms), c) : K.Role}
      keep_up(K.flies(a, d, u), K.flies(b, d, v), c, K.fars(r, a, K.paint(bs, ts), Nil{}), K.fars(r, b, K.paint(bs, ms), Nil{}), x, z => Sc.flies_up(a, u, d, b, v, q, Sc.fit_at(bs, ms, ts, c, i), z), z => fars_up(r, bs, ms, ts, a, b, x, i, q, z), h)

def nears_up(ps: +List<K.Pt>, +fs: +List<K.Pt>, +raw: Bool, +bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +a: K.Role, +b: K.Role, +x: S.Cell, +i: Yes(Sc.within(ms, ts)), +q: Yes(Sc.fit(b, a)), h: Yes(S.has(K.from_row(raw, a, ps, fs, K.paint(bs, ts), Nil{}), x))) -> Yes(S.has(K.from_row(raw, b, ps, fs, K.paint(bs, ms), Nil{}), x)):
  match ps:
    case Nil{}:
      fars_up(fs, bs, ms, ts, a, b, x, i, q, h)
    case Con{K.Pt{+d, +c}, +r}:
      +u = {K.kind_at(K.paint(bs, ts), c) : K.Role}
      +v = {K.kind_at(K.paint(bs, ms), c) : K.Role}
      keep_up(K.beside(raw, a, d, u), K.beside(raw, b, d, v), c, K.from_row(raw, a, r, fs, K.paint(bs, ts), Nil{}), K.from_row(raw, b, r, fs, K.paint(bs, ms), Nil{}), x, z => Sc.beside_up(raw, a, u, d, b, v, q, Sc.fit_at(bs, ms, ts, c, i), z),
        z => nears_up(r, fs, raw, bs, ms, ts, a, b, x, i, q, z), h)

def pick_up(s: Bool, -a: Unit -> +List<S.Cell>, -b: Unit -> +List<S.Cell>, -c: Unit -> +List<S.Cell>, -d: Unit -> +List<S.Cell>, -x: S.Cell, f: Yes(S.has(a(Unit{}), x)) -> Yes(S.has(c(Unit{}), x)), g: Yes(S.has(b(Unit{}), x)) -> Yes(S.has(d(Unit{}), x)),
    h: Yes(S.has(K.either_list(s, a, b), x))) -> Yes(S.has(K.either_list(s, c, d), x)):
  match s:
    case True{}:
      f(h)
    case False{}:
      g(h)

def next_up(qs: +List<K.Row>, +raw: Bool, +bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +a: S.Cell, +x: S.Cell, +i: Yes(Sc.within(ms, ts)), h: Yes(S.has(K.next(K.paint(qs, ts), raw, K.paint(bs, ts), a, Nil{}), x))) -> Yes(S.has(K.next(K.paint(qs, ms), raw, K.paint(bs, ms), a, Nil{}), x)):
  match qs:
    case Nil{}:
      h
    case Con{K.Row{+c, +k, +n, +f, o}, +r}:
      +u = {K.coat(k, K.role_in(ts, c)) : K.Role}
      +v = {K.coat(k, K.role_in(ms, c)) : K.Role}
      pick_up(S.same(c, a), w => K.from_row(raw, u, n, f, K.paint(bs, ts), Nil{}), w => K.next(K.paint(r, ts), raw, K.paint(bs, ts), a, Nil{}), w => K.from_row(raw, v, n, f, K.paint(bs, ms), Nil{}), w => K.next(K.paint(r, ms), raw, K.paint(bs, ms), a, Nil{}), x,
        z => nears_up(n, f, raw, bs, ms, ts, u, v, x, i, Sc.fit_coat(k, K.role_in(ms, c), K.role_in(ts, c), Sc.fit_in(ms, ts, c, i)), z), z => next_up(r, raw, bs, ms, ts, a, x, i, z), h)

def walk_up(ps: +List<S.Cell>, +raw: Bool, +bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +a: S.Cell, +z: S.Cell, +i: Yes(Sc.within(ms, ts)), +w: Yes(walk(ps, raw, K.paint(bs, ts), a, z))) -> Yes(walk(ps, raw, K.paint(bs, ms), a, z)):
  match ps:
    case Nil{}:
      w
    case Con{+b, +r}:
      +n = {S.has(K.next(K.paint(bs, ts), raw, K.paint(bs, ts), a, Nil{}), b) : Bool}
      +t = {walk(r, raw, K.paint(bs, ts), b, z) : Bool}
      Pl.and_i(S.has(K.next(K.paint(bs, ms), raw, K.paint(bs, ms), a, Nil{}), b), walk(r, raw, K.paint(bs, ms), b, z), next_up(bs, raw, bs, ms, ts, a, b, i, Pl.and_l(n, t, w)), walk_up(r, raw, bs, ms, ts, b, z, i, Pl.and_r(n, t, w)))

def way_up(+raw: Bool, +bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +a: S.Cell, +z: S.Cell, +i: Yes(Sc.within(ms, ts)), w: Way(raw, K.paint(bs, ts), a, z)) -> Way(raw, K.paint(bs, ms), a, z):
  (+ps, y) = w
  (ps, walk_up(ps, raw, bs, ms, ts, a, z, i, y))

# ---- What a print that works has ----

# At z, on an outer side, is a block where silicon can get out.
def exit_at(rs: +List<K.Row>, +z: S.Cell) -> Bool:
  match rs:
    case Nil{}:
      False{}
    case Con{K.Row{c, k, n, f, o}, r}:
      (S.same(c, z) && (Nat.is_lt(0n, o) && K.lets_out(k))) || exit_at(r, z)

# At z are m outer sides or more, and a block that an item can come in at.
def door_at(rs: +List<K.Row>, +m: Nat, +z: S.Cell) -> Bool:
  match rs:
    case Nil{}:
      False{}
    case Con{K.Row{c, k, n, f, +o}, r}:
      (S.same(c, z) && (Nat.is_le(m, o) && K.lets_in(k))) || door_at(r, m, z)

def Out(+rs: +List<K.Row>, +s: S.Cell) -> Type:
  &z:S.Cell -> Way(False{}, rs, s, z) & Yes(exit_at(rs, z))

def Outs(+rs: +List<K.Row>, ss: +List<S.Cell>) -> Type:
  match ss:
    case Nil{}:
      Unit
    case Con{+s, r}:
      Out(rs, s) & Outs(rs, r)

# From c there is a way to every smelter.
def Fed(+rs: +List<K.Row>, ss: +List<S.Cell>, +c: S.Cell) -> Type:
  match ss:
    case Nil{}:
      Unit
    case Con{+s, r}:
      Way(True{}, rs, c, s) & Fed(rs, r, c)

# Two inlets: at two places, or at one with two outer sides.
def apart(+rs: +List<K.Row>, +a: S.Cell, +b: S.Cell) -> Bool:
  Bool.not(S.same(a, b)) || door_at(rs, 2n, a)

def Doors(+rs: +List<K.Row>, +ss: +List<S.Cell>, +a: S.Cell, +b: S.Cell) -> Type:
  Yes(door_at(rs, 1n, a)) & (Yes(door_at(rs, 1n, b)) & (Yes(apart(rs, a, b)) & (Fed(rs, ss, a) & Fed(rs, ss, b))))

def Good(+rs: +List<K.Row>, +ss: +List<S.Cell>) -> Type:
  Outs(rs, ss) & (&a:S.Cell -> &b:S.Cell -> Doors(rs, ss, a, b))

# ---- The same on an opener board ----

def row_out(+k: K.Role, +u: K.Role, +v: K.Role, +c: S.Cell, +z: S.Cell, +o: Nat, +a: Bool, +b: Bool, +q: Yes(Sc.fit(v, u)), f: Yes(a) -> Yes(b), h: Yes((S.same(c, z) && (Nat.is_lt(0n, o) && K.lets_out(u))) || a)) -> Yes((S.same(c, z) && (Nat.is_lt(0n, o) && K.lets_out(v))) || b):
  +g = {S.same(c, z) && (Nat.is_lt(0n, o) && K.lets_out(v)) : Bool}
  S.either(S.same(c, z) && (Nat.is_lt(0n, o) && K.lets_out(u)), a, Yes(g || b), h,
    +y => PF.or_l(g, b, Pl.and_i(S.same(c, z), Nat.is_lt(0n, o) && K.lets_out(v), Pl.and_l(S.same(c, z), Nat.is_lt(0n, o) && K.lets_out(u), y),
      Pl.and_i(Nat.is_lt(0n, o), K.lets_out(v), Pl.and_l(Nat.is_lt(0n, o), K.lets_out(u), Pl.and_r(S.same(c, z), Nat.is_lt(0n, o) && K.lets_out(u), y)), Sc.out_up(u, v, q, Pl.and_r(Nat.is_lt(0n, o), K.lets_out(u), Pl.and_r(S.same(c, z), Nat.is_lt(0n, o) && K.lets_out(u), y)))))),
    y => PF.or_r(g, b, f(y)))

def row_in(+u: K.Role, +v: K.Role, +c: S.Cell, +z: S.Cell, +m: Nat, +o: Nat, +a: Bool, +b: Bool, +q: Yes(Sc.fit(v, u)), f: Yes(a) -> Yes(b), h: Yes((S.same(c, z) && (Nat.is_le(m, o) && K.lets_in(u))) || a)) -> Yes((S.same(c, z) && (Nat.is_le(m, o) && K.lets_in(v))) || b):
  +g = {S.same(c, z) && (Nat.is_le(m, o) && K.lets_in(v)) : Bool}
  S.either(S.same(c, z) && (Nat.is_le(m, o) && K.lets_in(u)), a, Yes(g || b), h,
    +y => PF.or_l(g, b, Pl.and_i(S.same(c, z), Nat.is_le(m, o) && K.lets_in(v), Pl.and_l(S.same(c, z), Nat.is_le(m, o) && K.lets_in(u), y),
      Pl.and_i(Nat.is_le(m, o), K.lets_in(v), Pl.and_l(Nat.is_le(m, o), K.lets_in(u), Pl.and_r(S.same(c, z), Nat.is_le(m, o) && K.lets_in(u), y)), Sc.in_up(u, v, q, Pl.and_r(Nat.is_le(m, o), K.lets_in(u), Pl.and_r(S.same(c, z), Nat.is_le(m, o) && K.lets_in(u), y)))))),
    y => PF.or_r(g, b, f(y)))

def exit_up(bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +z: S.Cell, +i: Yes(Sc.within(ms, ts)), h: Yes(exit_at(K.paint(bs, ts), z))) -> Yes(exit_at(K.paint(bs, ms), z)):
  match bs:
    case Nil{}:
      h
    case Con{K.Row{+c, +k, n, f, +o}, +r}:
      row_out(k, K.coat(k, K.role_in(ts, c)), K.coat(k, K.role_in(ms, c)), c, z, o, exit_at(K.paint(r, ts), z), exit_at(K.paint(r, ms), z), Sc.fit_coat(k, K.role_in(ms, c), K.role_in(ts, c), Sc.fit_in(ms, ts, c, i)), y => exit_up(r, ms, ts, z, i, y), h)

def door_up(bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +m: Nat, +z: S.Cell, +i: Yes(Sc.within(ms, ts)), h: Yes(door_at(K.paint(bs, ts), m, z))) -> Yes(door_at(K.paint(bs, ms), m, z)):
  match bs:
    case Nil{}:
      h
    case Con{K.Row{+c, +k, n, f, +o}, +r}:
      row_in(K.coat(k, K.role_in(ts, c)), K.coat(k, K.role_in(ms, c)), c, z, m, o, door_at(K.paint(r, ts), m, z), door_at(K.paint(r, ms), m, z), Sc.fit_coat(k, K.role_in(ms, c), K.role_in(ts, c), Sc.fit_in(ms, ts, c, i)), y => door_up(r, ms, ts, m, z, i, y), h)

def outs_up(ss: +List<S.Cell>, +bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +i: Yes(Sc.within(ms, ts)), h: Outs(K.paint(bs, ts), ss)) -> Outs(K.paint(bs, ms), ss):
  match ss:
    case Nil{}:
      h
    case Con{+s, +r}:
      (a, b) = h
      (+z, c) = a
      (w, e) = c
      ((z, (way_up(False{}, bs, ms, ts, s, z, i, w), exit_up(bs, ms, ts, z, i, e))), outs_up(r, bs, ms, ts, i, b))

def fed_up(ss: +List<S.Cell>, +bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +c: S.Cell, +i: Yes(Sc.within(ms, ts)), h: Fed(K.paint(bs, ts), ss, c)) -> Fed(K.paint(bs, ms), ss, c):
  match ss:
    case Nil{}:
      h
    case Con{+s, +r}:
      (a, b) = h
      (way_up(True{}, bs, ms, ts, c, s, i, a), fed_up(r, bs, ms, ts, c, i, b))

def apart_up(+bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +a: S.Cell, +b: S.Cell, +i: Yes(Sc.within(ms, ts)), h: Yes(apart(K.paint(bs, ts), a, b))) -> Yes(apart(K.paint(bs, ms), a, b)):
  +n = {Bool.not(S.same(a, b)) : Bool}
  S.either(n, door_at(K.paint(bs, ts), 2n, a), Yes(n || door_at(K.paint(bs, ms), 2n, a)), h, y => PF.or_l(n, door_at(K.paint(bs, ms), 2n, a), y), y => PF.or_r(n, door_at(K.paint(bs, ms), 2n, a), door_up(bs, ms, ts, 2n, a, i, y)))

def good_up(+bs: +List<K.Row>, +ss: +List<S.Cell>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +i: Yes(Sc.within(ms, ts)), g: Good(K.paint(bs, ts), ss)) -> Good(K.paint(bs, ms), ss):
  (o, g1) = g
  (+a, g2) = g1
  (+b, g3) = g2
  (x, g4) = g3
  (y, g5) = g4
  (z, g6) = g5
  (u, v) = g6
  (outs_up(ss, bs, ms, ts, i, o), (a, (b, (door_up(bs, ms, ts, 1n, a, i, x), (door_up(bs, ms, ts, 1n, b, i, y), (apart_up(bs, ms, ts, a, b, i, z), (fed_up(ss, bs, ms, ts, a, i, u), fed_up(ss, bs, ms, ts, b, i, v))))))))

# ---- A dead board has none of it ----

def exits_in(rs: +List<K.Row>, +cs: +List<S.Cell>, +z: S.Cell, +y: Yes(S.has(cs, z)), h: Yes(exit_at(rs, z))) -> Yes(K.exits(cs, rs)):
  match rs:
    case Nil{}:
      h
    case Con{K.Row{+c, +k, n, f, +o}, +r}:
      +l = {Nat.is_lt(0n, o) && (K.lets_out(k) && S.has(cs, c)) : Bool}
      S.either(S.same(c, z) && (Nat.is_lt(0n, o) && K.lets_out(k)), exit_at(r, z), Yes(l || K.exits(cs, r)), h,
        +x => PF.or_l(l, K.exits(cs, r), Pl.and_i(Nat.is_lt(0n, o), K.lets_out(k) && S.has(cs, c), Pl.and_l(Nat.is_lt(0n, o), K.lets_out(k), Pl.and_r(S.same(c, z), Nat.is_lt(0n, o) && K.lets_out(k), x)),
          Pl.and_i(K.lets_out(k), S.has(cs, c), Pl.and_r(Nat.is_lt(0n, o), K.lets_out(k), Pl.and_r(S.same(c, z), Nat.is_lt(0n, o) && K.lets_out(k), x)),
            (%Equal.sym(S.Cell, c, z, S.same_eq(c, z, Pl.and_l(S.same(c, z), Nat.is_lt(0n, o) && K.lets_out(k), x))) : Yes(S.has(cs, _))
            y)))),
        x => PF.or_r(l, K.exits(cs, r), exits_in(r, cs, z, y, x)))

def not_two(b: Bool, y: Yes(b), n: Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      A.false_true(n)
    case False{}:
      A.false_true(y)

def not_both(+b: Bool, -r: Type, y: Yes(b), n: Yes(Bool.not(b))) -> r:
  Empty.absurd(r, not_two(b, y, n))

def stuck_r(-rs: +List<K.Row>, -s: S.Cell, -r: +List<S.Cell>, p: Out(rs, s) & Outs(rs, r), f: Outs(rs, r) -> Empty) -> Empty:
  (a, b) = p
  f(b)

def shut_no(m: Maybe<&2, +List<S.Cell>>, +rs: +List<K.Row>, +s: S.Cell, e: {K.grow(K.fuel(), [s], False{}, rs, Nil{}) == m : Maybe<&2, +List<S.Cell>>}, o: Out(rs, s), h: Yes(K.shut(m, rs))) -> Empty:
  match m:
    case None{}:
      A.false_true(h)
    case Some{+cs}:
      (+z, o1) = o
      (w, x) = o1
      not_both(K.exits(cs, rs), Empty, exits_in(rs, cs, z, flood_has(K.fuel(), False{}, rs, cs, s, z, e, w), x), h)

def stuck_l(+rs: +List<K.Row>, +s: S.Cell, -r: +List<S.Cell>, p: Out(rs, s) & Outs(rs, r), y: Yes(K.shut(K.grow(K.fuel(), [s], False{}, rs, Nil{}), rs))) -> Empty:
  (a, b) = p
  shut_no(K.grow(K.fuel(), [s], False{}, rs, Nil{}), rs, s, {==}, a, y)

def stuck_no(ss: +List<S.Cell>, +rs: +List<K.Row>, o: Outs(rs, ss), h: Yes(K.stuck(ss, rs))) -> Empty:
  match ss:
    case Nil{}:
      A.false_true(h)
    case Con{+s, +r}:
      +m = {K.grow(K.fuel(), [s], False{}, rs, Nil{}) : Maybe<&2, +List<S.Cell>>}
      S.either(K.shut(m, rs), K.stuck(r, rs), Out(rs, s) & Outs(rs, r) -> Empty, h, y => p => stuck_l(rs, s, r, p, y), y => p => stuck_r(rs, s, r, p, z => stuck_no(r, rs, z, y)))(o)
