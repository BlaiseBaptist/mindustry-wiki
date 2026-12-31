# template -> model/SizesCells.bend
SITE='+tiles: +List<B.Tile>, +ts: +List<B.Tile>, +v: S.Cell'
M={'@P':'S.base_x(tiles)','@Q':'S.base_y(tiles)','@W':'S.box_w(tiles)','@H':'S.box_h(tiles)','@SS':'S.drawing(tiles)','@FS':'free_of(tiles)','@PK':'picks(free_of(tiles), v, ts, S.base_x(tiles), S.base_y(tiles))','@RS':'board_of(tiles, ts, v)','@US':'B.shift(tiles)','@SITE':SITE}
o=r'''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as Fw
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S
import ./SizesDead.bend as De
import ./SizesFlood.bend as Fl
import ./SizesKind.bend as K
import ./SizesRole.bend as R
import ./SizesScan.bend as Sc
import ./SizesStep.bend as St
import ./SizesWay.bend as W

# The cells under the tiles of a print, and their roles on the board of its drawing.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def free_of(+tiles: +List<B.Tile>) -> +List<S.Cell>:
  St.free(@W, @H, @SS)

# ---- What stands on each free cell ----

def seen_role(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>) -> K.Role:
  match s:
    case None{}:
      K.Any{}
    case Some{B.Spot{k, t}}:
      R.free_role(R.role_of(t, ts))

def spot_at(+ts: +List<B.Tile>, +p: Nat, +q: Nat, c: S.Cell) -> Maybe<&2, B.Spot>:
  match c:
    case S.Cell{+i, +j}:
      B.find(ts, 0n, Nat.add(p, i), Nat.add(q, j))

def pick_at(+v: S.Cell, +ts: +List<B.Tile>, +p: Nat, +q: Nat, +c: S.Cell) -> K.Role:
  K.pick(S.same(c, v), K.Idle{}, u => seen_role(spot_at(ts, p, q, c), ts))

def picks(cs: +List<S.Cell>, +v: S.Cell, +ts: +List<B.Tile>, +p: Nat, +q: Nat) -> +List<K.Pick>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      K.Pick{c, pick_at(v, ts, p, q, c)} <> picks(r, v, ts, p, q)

def board_of(+tiles: +List<B.Tile>, +ts: +List<B.Tile>, +v: S.Cell) -> +List<K.Row>:
  St.rows(@W, @H, @SS, @PK)

def pick_go(b: Bool, +c: S.Cell, +d: S.Cell, +v: S.Cell, +ts: +List<B.Tile>, +p: Nat, +q: Nat, +o: K.Role, +e: {S.same(c, d) == b : Bool}, h: Yes(b) | {o == pick_at(v, ts, p, q, d) : K.Role}) -> {K.pick(b, pick_at(v, ts, p, q, c), z => o) == pick_at(v, ts, p, q, d) : K.Role}:
  match b h:
    case True{} h:
      Equal.cong(S.Cell, K.Role, z => pick_at(v, ts, p, q, z), c, d, S.same_eq(c, d, e))
    case False{} Inl{y}:
      Empty.absurd({o == pick_at(v, ts, p, q, d) : K.Role}, A.false_true(y))
    case False{} Inr{y}:
      y

def role_pick(cs: +List<S.Cell>, +v: S.Cell, +ts: +List<B.Tile>, +p: Nat, +q: Nat, +d: S.Cell, h: Yes(S.has(cs, d))) -> {K.role_in(picks(cs, v, ts, p, q), d) == pick_at(v, ts, p, q, d) : K.Role}:
  match cs:
    case Nil{}:
      Empty.absurd({K.Open{} == pick_at(v, ts, p, q, d) : K.Role}, A.false_true(h))
    case Con{+c, +r}:
      +o = {K.role_in(picks(r, v, ts, p, q), d) : K.Role}
      pick_go(S.same(c, d), c, d, v, ts, p, q, o, {==}, S.either(S.same(c, d), S.has(r, d), Yes(S.same(c, d)) | {o == pick_at(v, ts, p, q, d) : K.Role}, h, y => Inl{y}, y => Inr{role_pick(r, v, ts, p, q, d, y)}))

def free_fine(k: K.Role) -> Yes(De.fine(R.free_role(k))):
  match k:
    case K.Open{}:
      {==}
    case K.Idle{}:
      {==}
    case K.Oven{}:
      {==}
    case K.Lift{}:
      {==}
    case K.End{}:
      {==}
    case K.Link{d}:
      {==}
    case K.Any{}:
      {==}

def seen_fine(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>) -> Yes(De.fine(seen_role(s, ts))):
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, t}}:
      free_fine(R.role_of(t, ts))

def pick_fine(b: Bool, -k: K.Role, +o: K.Role, n: Yes(Bool.not(b)), h: Yes(De.fine(o))) -> Yes(De.fine(K.pick(b, k, u => o))):
  match b:
    case True{}:
      Empty.absurd(Yes(De.fine(k)), A.false_true(n))
    case False{}:
      h

def fine_keep(b: Bool, +c: S.Cell, +r: +List<S.Cell>, +ts: +List<K.Pick>, f: Yes(b) -> Yes(De.fine(K.role_in(ts, c))), h: Yes(De.all_fine(r, ts))) -> Yes(De.all_fine(S.keep(b, c, r), ts)):
  match b:
    case True{}:
      Pl.and_i(De.fine(K.role_in(ts, c)), De.all_fine(r, ts), f({==}), h)
    case False{}:
      h

def drop_fine(cs: +List<S.Cell>, +fs: +List<S.Cell>, +v: S.Cell, +ts: +List<B.Tile>, +p: Nat, +q: Nat, +i: Yes(K.every_in(cs, fs))) -> Yes(De.all_fine(K.drop(cs, v), picks(fs, v, ts, p, q))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      fine_keep(Bool.not(S.same(c, v)), c, K.drop(r, v), picks(fs, v, ts, p, q),
        y => (%Equal.sym(K.Role, K.role_in(picks(fs, v, ts, p, q), c), pick_at(v, ts, p, q, c), role_pick(fs, v, ts, p, q, c, Pl.and_l(S.has(fs, c), K.every_in(r, fs), i))) : Yes(De.fine(_))
          pick_fine(S.same(c, v), K.Idle{}, seen_role(spot_at(ts, p, q, c), ts), y, seen_fine(spot_at(ts, p, q, c), ts))),
        drop_fine(r, fs, v, ts, p, q, Pl.and_r(S.has(fs, c), K.every_in(r, fs), i)))

def node_role(+fs: +List<S.Cell>, +v: S.Cell, +ts: +List<B.Tile>, +p: Nat, +q: Nat, h: Yes(S.has(fs, v))) -> Yes(Sc.same_role(K.Idle{}, K.role_in(picks(fs, v, ts, p, q), v))):
  %Equal.sym(K.Role, K.role_in(picks(fs, v, ts, p, q), v), K.Idle{}, Equal.trans(K.Role, K.role_in(picks(fs, v, ts, p, q), v), pick_at(v, ts, p, q, v), K.Idle{}, role_pick(fs, v, ts, p, q, v, h), St.pick_true(S.same(v, v), K.Idle{}, u => seen_role(spot_at(ts, p, q, v), ts), Fl.same_self(v)))) : Yes(Sc.same_role(K.Idle{}, _))
  {==}

# ---- The block on a place is found there ----

def hit_go(b: Bool, +j: Nat, +u: B.Tile, -f: Unit -> Maybe<&2, B.Spot>, +m: Maybe<&2, B.Spot>, g: Yes(b) -> {Some{B.Spot{j, u}} == m : Maybe<&2, B.Spot>}, h: {b == False{} : Bool} -> {f(Unit{}) == m : Maybe<&2, B.Spot>}) -> {B.hit(b, j, u, f) == m : Maybe<&2, B.Spot>}:
  match b:
    case True{}:
      g({==})
    case False{}:
      h({==})

def yes_no(b: Bool, a: Yes(b), h: {b == False{} : Bool}) -> Empty:
  match b:
    case True{}:
      A.false_true(Equal.sym(Bool, True{}, False{}, h))
    case False{}:
      A.false_true(a)

def find_it(us: +List<B.Tile>, k: Nat, +j: Nat, +t: B.Tile, +x: Nat, +y: Nat, +e: Fw.TileAt(us, k, t), +c: Yes(B.covers(t, x, y)), +a: Yes(B.apart(us))) -> {B.find(us, j, x, y) == Some{B.Spot{Nat.add(k, j), t}} : Maybe<&2, B.Spot>}:
  match us k:
    case Nil{} k:
      Fw.get_nil(k, t, {None{} == Some{B.Spot{Nat.add(k, j), t}} : Maybe<&2, B.Spot>}, e)
    case Con{+u, +r} 0n:
      +q = {Fw.tile_same(u, t, e) : {u == t : B.Tile}}
      hit_go(B.covers(u, x, y), j, u, z => B.find(r, 1n+j, x, y), Some{B.Spot{j, t}}, z => Equal.cong(B.Tile, Maybe<&2, B.Spot>, m => Some{B.Spot{j, m}}, u, t, q),
        z => Empty.absurd({B.find(r, 1n+j, x, y) == Some{B.Spot{j, t}} : Maybe<&2, B.Spot>}, yes_no(B.covers(u, x, y), (%Equal.sym(B.Tile, u, t, q) : Yes(B.covers(_, x, y)) c), z)))
    case Con{+u, +r} 1n++l:
      hit_go(B.covers(u, x, y), j, u, z => B.find(r, 1n+j, x, y), Some{B.Spot{1n+Nat.add(l, j), t}},
        z => Empty.absurd({Some{B.Spot{j, u}} == Some{B.Spot{1n+Nat.add(l, j), t}} : Maybe<&2, B.Spot>}, Fw.cover_two(u, r, x, y, a, z, Fw.covers_get(r, l, t, x, y, e, c))),
        z => (%A.add_succ(l, j) : {B.find(r, 1n+j, x, y) == Some{B.Spot{_, t}} : Maybe<&2, B.Spot>}
          find_it(r, l, 1n+j, t, x, y, e, c, Pl.and_r(B.clear_of(r, u), B.apart(r), a))))

# ---- Cells ----

def two_ways(-a: Type, -b: Type, -r: Type, h: a | b, f: a -> r, g: b -> r) -> r:
  match h:
    case Inl{x}:
      f(x)
    case Inr{x}:
      g(x)

def on_cell(+t: B.Tile, +p: Nat, +q: Nat, c: S.Cell) -> Bool:
  match c:
    case S.Cell{+i, +j}:
      B.covers(t, Nat.add(p, i), Nat.add(q, j))

def row_past(i: Nat, +j: Nat, +rest: +List<S.Cell>, +c: S.Cell, +h: Yes(S.has(rest, c))) -> Yes(S.has(S.row(i, j, rest), c)):
  match i:
    case 0n:
      h
    case 1n++m:
      PF.or_r(S.same(S.Cell{1n+m, j}, c), S.has(S.row(m, j, rest), c), row_past(m, j, rest, c, h))

def row_has(i: Nat, +j: Nat, +rest: +List<S.Cell>, +a: Nat, +p: Yes(Nat.is_lt(0n, a)), +l: Yes(Nat.is_le(a, i))) -> Yes(S.has(S.row(i, j, rest), S.Cell{a, j})):
  match i:
    case 0n:
      Empty.absurd(Yes(S.has(rest, S.Cell{a, j})), M.clash(A.lt_le_trans(0n, a, 0n, p, l)))
    case 1n++m:
      +t = {S.same(S.Cell{1n+m, j}, S.Cell{a, j}) : Bool}
      +u = {S.has(S.row(m, j, rest), S.Cell{a, j}) : Bool}
      two_ways(Yes(Nat.is_le(a, m)), Yes(Nat.is_lt(m, a)), Yes(t || u), A.le_or_gt(a, m), y => PF.or_r(t, u, row_has(m, j, rest, a, p, y)),
        y => PF.or_l(t, u, Pl.and_i(Nat.is_eq(1n+m, a), Nat.is_eq(j, j), A.is_eq_of_eq(1n+m, a, A.le_antisym(1n+m, a, A.succ_le_of_lt(m, a, y), l)), A.is_eq_refl(j))))

def cells_go(+w: Nat, h: Nat, +a: Nat, +b: Nat, +pa: Yes(Nat.is_lt(0n, a)), +la: Yes(Nat.is_le(a, w)), +pb: Yes(Nat.is_lt(0n, b)), +lb: Yes(Nat.is_le(b, h))) -> Yes(S.has(S.cells(w, h), S.Cell{a, b})):
  match h:
    case 0n:
      Empty.absurd(Yes(False{}), M.clash(A.lt_le_trans(0n, b, 0n, pb, lb)))
    case 1n++m:
      two_ways(Yes(Nat.is_le(b, m)), Yes(Nat.is_lt(m, b)), Yes(S.has(S.row(w, 1n+m, S.cells(w, m)), S.Cell{a, b})), A.le_or_gt(b, m), y => row_past(w, 1n+m, S.cells(w, m), S.Cell{a, b}, cells_go(w, m, a, b, pa, la, pb, y)),
        y => (%A.le_antisym(1n+m, b, A.succ_le_of_lt(m, b, y), lb) : Yes(S.has(S.row(w, 1n+m, S.cells(w, m)), S.Cell{a, _})) row_has(w, 1n+m, S.cells(w, m), a, pa, la)))

def unused_has(cs: +List<S.Cell>, +ss: +List<S.Cell>, +c: S.Cell, +n: Yes(Bool.not(S.taken(ss, c))), h: Yes(S.has(cs, c))) -> Yes(S.has(K.unused(cs, ss), c)):
  match cs:
    case Nil{}:
      h
    case Con{+b, +r}:
      S.either(S.same(b, c), S.has(r, c), Yes(S.has(S.keep(Bool.not(S.taken(ss, b)), b, K.unused(r, ss)), c)), h,
        y => (%Equal.sym(S.Cell, b, c, S.same_eq(b, c, y)) : Yes(S.has(S.keep(Bool.not(S.taken(ss, _)), _, K.unused(r, ss)), c)) St.keep_it(Bool.not(S.taken(ss, c)), c, K.unused(r, ss), n)),
        y => St.keep_has(Bool.not(S.taken(ss, b)), b, K.unused(r, ss), c, unused_has(r, ss, c, n, y)))

def keep_get(b: Bool, +a: S.Cell, +r: +List<S.Cell>, +c: S.Cell, h: Yes(S.has(S.keep(b, a, r), c))) -> (Yes(b) & Yes(S.same(a, c))) | Yes(S.has(r, c)):
  match b:
    case True{}:
      S.either(S.same(a, c), S.has(r, c), (Yes(True{}) & Yes(S.same(a, c))) | Yes(S.has(r, c)), h, y => Inl{({==}, y)}, y => Inr{y})
    case False{}:
      Inr{h}

def off_step(-r: +List<S.Cell>, +b: S.Cell, +ss: +List<S.Cell>, +c: S.Cell, h: (Yes(Bool.not(S.taken(ss, b))) & Yes(S.same(b, c))) | Yes(S.has(r, c)), f: Yes(S.has(r, c)) -> Yes(Bool.not(S.taken(ss, c)))) -> Yes(Bool.not(S.taken(ss, c))):
  match h:
    case Inl{x}:
      (y, z) = x
      %S.same_eq(b, c, z) : Yes(Bool.not(S.taken(ss, _)))
      y
    case Inr{x}:
      f(x)

def unused_off(cs: +List<S.Cell>, +ss: +List<S.Cell>, +c: S.Cell, h: Yes(S.has(K.unused(cs, ss), c))) -> Yes(Bool.not(S.taken(ss, c))):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(Bool.not(S.taken(ss, c))), A.false_true(h))
    case Con{+b, +r}:
      off_step(K.unused(r, ss), b, ss, c, keep_get(Bool.not(S.taken(ss, b)), b, K.unused(r, ss), c, h), z => unused_off(r, ss, c, z))

def under_self(s: S.Cell) -> Yes(S.under(s, s)):
  match s:
    case S.Cell{+i, +j}:
      Pl.and_i(M.inside(i, i, 2n), M.inside(j, j, 2n), Fw.self_in(i, 2n, {==}), Fw.self_in(j, 2n, {==}))

def taken_self(ss: +List<S.Cell>, +s: S.Cell, h: Yes(S.has(ss, s))) -> Yes(S.taken(ss, s)):
  match ss:
    case Nil{}:
      h
    case Con{+b, +r}:
      S.either(S.same(b, s), S.has(r, s), Yes(S.under(b, s) || S.taken(r, s)), h, y => PF.or_l(S.under(b, s), S.taken(r, s), (%Equal.sym(S.Cell, b, s, S.same_eq(b, s, y)) : Yes(S.under(_, s)) under_self(s))),
        y => PF.or_r(S.under(b, s), S.taken(r, s), taken_self(r, s, y)))

# A smelter's cell is not free.
def oven_off(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +s: S.Cell, +m: Yes(S.has(ss, s))) -> {S.has(St.free(w, h, ss), s) == False{} : Bool}:
  Pl.refute(S.has(St.free(w, h, ss), s), y => W.not_two(S.taken(ss, s), taken_self(ss, s, m), unused_off(S.cells(w, h), ss, s, y)))

def free_in(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, c: S.Cell, +f: Yes(S.free(w, h, ss, v, c))) -> Yes(S.has(St.free(w, h, ss), c)):
  match c:
    case S.Cell{+i, +j}:
      +n = {Bool.not(S.taken(ss, S.Cell{i, j})) && Bool.not(S.same(v, S.Cell{i, j})) : Bool}
      +l = {Pl.and_l(S.in_box(w, h, S.Cell{i, j}), n, f) : Yes((Nat.is_lt(0n, i) && Nat.is_le(i, w)) && (Nat.is_lt(0n, j) && Nat.is_le(j, h)))}
      +a = {Pl.and_l(Nat.is_lt(0n, i) && Nat.is_le(i, w), Nat.is_lt(0n, j) && Nat.is_le(j, h), l) : Yes(Nat.is_lt(0n, i) && Nat.is_le(i, w))}
      +b = {Pl.and_r(Nat.is_lt(0n, i) && Nat.is_le(i, w), Nat.is_lt(0n, j) && Nat.is_le(j, h), l) : Yes(Nat.is_lt(0n, j) && Nat.is_le(j, h))}
      unused_has(S.cells(w, h), ss, S.Cell{i, j}, Pl.and_l(Bool.not(S.taken(ss, S.Cell{i, j})), Bool.not(S.same(v, S.Cell{i, j})), Pl.and_r(S.in_box(w, h, S.Cell{i, j}), n, f)),
        cells_go(w, h, i, j, Pl.and_l(Nat.is_lt(0n, i), Nat.is_le(i, w), a), Pl.and_r(Nat.is_lt(0n, i), Nat.is_le(i, w), a), Pl.and_l(Nat.is_lt(0n, j), Nat.is_le(j, h), b), Pl.and_r(Nat.is_lt(0n, j), Nat.is_le(j, h), b)))
'''
extra={'def row_has':r'''def row_go(+m: Nat, +w: Nat, +j: Nat, +rest: +List<S.Cell>, +a: Nat, +p: Yes(Nat.is_lt(0n, a)), d: Yes(Nat.is_le(a, m)) | Yes(Nat.is_lt(m, a)), +l: Yes(Nat.is_le(a, 1n+m))) -> Yes(S.has(S.Cell{1n+m, j} <> S.row(m, j, rest), S.Cell{a, j})):
  match d:
    case Inl{y}:
      PF.or_r(S.same(S.Cell{1n+m, j}, S.Cell{a, j}), S.has(S.row(m, j, rest), S.Cell{a, j}), row_has(m, w, j, rest, a, p, y))
    case Inr{y}:
      PF.or_l(S.same(S.Cell{1n+m, j}, S.Cell{a, j}), S.has(S.row(m, j, rest), S.Cell{a, j}), Pl.and_i(Nat.is_eq(1n+m, a), Nat.is_eq(j, j), A.is_eq_of_eq(1n+m, a, A.le_antisym(1n+m, a, A.succ_le_of_lt(m, a, y), l)), A.is_eq_refl(j)))
'''}
for k,x in M.items():
    if k!='@SITE': pass
def exp(t):
    for k in sorted(M,key=len,reverse=True): t=t.replace(k,M[k])
    return t
open('/home/user/mindustry-wiki/model/SizesCells.bend','w').write(exp(o))
