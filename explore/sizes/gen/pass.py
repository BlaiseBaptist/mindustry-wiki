src=open('/tmp/claude-0/s/022086466667/scratchpad/w/hop.py').read()
exec(src[:src.index("o=r'''")])
M['@SITE']=M['@SITE'].replace('Ok(','Hp.Ok(')
for k in ('@SITE','@PK','@RS','@A'): M[k]=M[k].replace('+v:','+nd:').replace(', v,',', nd,').replace(', v)',', nd)')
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
import ./SizesCells.bend as Ce
import ./SizesFlood.bend as Fl
import ./SizesGeo.bend as G
import ./SizesHop.bend as Hp
import ./SizesKind.bend as K
import ./SizesRole.bend as R
import ./SizesScan.bend as Sc
import ./SizesStep.bend as St
import ./SizesWay.bend as W

# From one block of a print to one it touches there is a way on the board, if it may hand something there.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Ways ----

def way_here(+raw: Bool, +rs: +List<K.Row>, +a: S.Cell, +b: S.Cell, y: Yes(S.same(a, b))) -> W.Way(raw, rs, a, b):
  (Nil{}, y)

def way_one(+raw: Bool, +rs: +List<K.Row>, +a: S.Cell, +b: S.Cell, y: Yes(S.has(K.next(rs, raw, rs, a, Nil{}), b))) -> W.Way(raw, rs, a, b):
  ([b], Pl.and_i(S.has(K.next(rs, raw, rs, a, Nil{}), b), S.same(b, b), y, Fl.same_self(b)))

def walk_join(ps: +List<S.Cell>, +qs: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +a: S.Cell, +b: S.Cell, +c: S.Cell, +x: Yes(W.walk(ps, raw, rs, a, b)), +y: Yes(W.walk(qs, raw, rs, b, c))) -> Yes(W.walk(List.append(&2, S.Cell, ps, qs), raw, rs, a, c)):
  match ps:
    case Nil{}:
      %Equal.sym(S.Cell, a, b, S.same_eq(a, b, x)) : Yes(W.walk(qs, raw, rs, _, c))
      y
    case Con{+p, +r}:
      +n = {S.has(K.next(rs, raw, rs, a, Nil{}), p) : Bool}
      Pl.and_i(n, W.walk(List.append(&2, S.Cell, r, qs), raw, rs, p, c), Pl.and_l(n, W.walk(r, raw, rs, p, b), x), walk_join(r, qs, raw, rs, p, b, c, Pl.and_r(n, W.walk(r, raw, rs, p, b), x), y))

def way_join(+raw: Bool, +rs: +List<K.Row>, +a: S.Cell, +b: S.Cell, +c: S.Cell, x: W.Way(raw, rs, a, b), y: W.Way(raw, rs, b, c)) -> W.Way(raw, rs, a, c):
  (+ps, u) = x
  (+qs, w) = y
  (List.append(&2, S.Cell, ps, qs), walk_join(ps, qs, raw, rs, a, b, c, u, w))

# ---- No block of side 3 ----

def Loose(-tiles: +List<B.Tile>, +t: B.Tile) -> Data:
  Yes(Bool.not(PF.sm(t)) && Bool.not(PF.nd(t)))

def cell_free(@SITE, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +u: S.Cell, +m: Yes(S.has(G.block(@SZ(t)), c), u))) -> Yes(Ce.on_cell(t, @P, @Q, u)):
  Hp.cov_in(t, @P, @Q, c, u, s, Hp.block_in(@SZ(t)), c, u, R.sizes(B.block_of(t)), m))

def cell_has(@SITE, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +u: S.Cell, +m: Yes(S.has(G.block(@SZ(t)), c), u))) -> Yes(S.has(@FS, u)):
  Hp.free_has(@A, u, Hp.free_at(@A, k, t, e, Pl.and_l(Bool.not(PF.sm(t)), Bool.not(PF.nd(t)), l), Pl.and_r(Bool.not(PF.sm(t)), Bool.not(PF.nd(t)), l), u, cell_free(@A, k, t, e, l, c, s, u, m)))

def cell_role(@SITE, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +u: S.Cell, +m: Yes(S.has(G.block(@SZ(t)), c), u))) -> {K.role_in(@PK, u) == @OF(t, @TS) : K.Role}:
  Hp.role_at(@A, k, t, e, Pl.and_l(Bool.not(PF.sm(t)), Bool.not(PF.nd(t)), l), Pl.and_r(Bool.not(PF.sm(t)), Bool.not(PF.nd(t)), l), u, cell_free(@A, k, t, e, l, c, s, u, m))

def every_free(us: +List<S.Cell>, @SITE, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +m: Yes(K.every_in(us, G.block(@SZ(t)), c)))) -> Yes(K.every_in(us, @FS)):
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      +bs = {G.block(@SZ(t)), c) : +List<S.Cell>}
      Pl.and_i(S.has(@FS, u), K.every_in(r, @FS), cell_has(@A, k, t, e, l, c, s, u, Pl.and_l(S.has(bs, u), K.every_in(r, bs), m)), every_free(r, @A, k, t, e, l, c, s, Pl.and_r(S.has(bs, u), K.every_in(r, bs), m)))

def self_cell(+n: Nat, z: {n == 1n : Nat} | ({n == 2n : Nat} | {n == 3n : Nat}), c: S.Cell) -> Yes(S.has(G.block(n, c), c)):
  match z c:
    case Inl{e} S.Cell{+i, +j}:
      %Equal.sym(Nat, n, 1n, e) : Yes(S.has(G.block(_, S.Cell{i, j}), S.Cell{i, j}))
      PF.or_l(S.same(S.Cell{i, j}, S.Cell{i, j}), False{}, Fl.same_self(S.Cell{i, j}))
    case Inr{Inl{e}} S.Cell{+i, +j}:
      %Equal.sym(Nat, n, 2n, e) : Yes(S.has(G.block(_, S.Cell{i, j}), S.Cell{i, j}))
      PF.or_l(S.same(S.Cell{i, j}, S.Cell{i, j}), S.has([S.Cell{1n+i, j}, S.Cell{i, 1n+j}, S.Cell{1n+i, 1n+j}], S.Cell{i, j}), Fl.same_self(S.Cell{i, j}))
    case Inr{Inr{e}} S.Cell{+i, +j}:
      %Equal.sym(Nat, n, 3n, e) : Yes(S.has(G.block(_, S.Cell{i, j}), S.Cell{i, j}))
      PF.or_l(S.same(S.Cell{i, j}, S.Cell{i, j}), S.has([S.Cell{1n+i, j}, S.Cell{2n+i, j}, S.Cell{i, 1n+j}, S.Cell{1n+i, 1n+j}, S.Cell{2n+i, 1n+j}, S.Cell{i, 2n+j}, S.Cell{1n+i, 2n+j}, S.Cell{2n+i, 2n+j}], S.Cell{i, j}), Fl.same_self(S.Cell{i, j}))

def own_cell(+t: B.Tile, +c: S.Cell) -> Yes(S.has(G.block(@SZ(t)), c), c)):
  self_cell(@SZ(t)), R.sizes(B.block_of(t)), c)

def Two(-n: Nat) -> Type:
  {n == 1n : Nat} | {n == 2n : Nat}

def two_go(@SITE, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), z: {@SZ(t)) == 1n : Nat} | ({@SZ(t)) == 2n : Nat} | {@SZ(t)) == 3n : Nat})) -> Two(@SZ(t))):
  match z:
    case Inl{q}:
      Inl{q}
    case Inr{Inl{q}}:
      Inr{q}
    case Inr{Inr{+q}}:
      Empty.absurd(Two(@SZ(t))), W.not_two(K.every_in(G.block(3n, c), @FS), (%q : Yes(K.every_in(G.block(_, c), @FS)) every_free(G.block(@SZ(t)), c), @A, k, t, e, l, c, s, Fl.every_self(G.block(@SZ(t)), c)))),
        G.three_get(@FS, @FS, c, Hp.ok_three(@A), cell_has(@A, k, t, e, l, c, s, c, own_cell(t, c)))))

def two_size(@SITE, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c))) -> Two(@SZ(t))):
  two_go(@A, k, t, e, l, c, s, R.sizes(B.block_of(t)))

# ---- From one cell of a block to another ----

def Touch(-u: S.Cell, -v: S.Cell) -> Type:
  &d:Game.Rot -> {Some{d} == K.touch(u, 1n, v, 1n) : Maybe<&2, Game.Rot>}

def some_touch(m: Maybe<&2, Game.Rot>, h: Yes(G.some_side(m))) -> &d:Game.Rot -> {Some{d} == m : Maybe<&2, Game.Rot>}:
  match m:
    case None{}:
      Empty.absurd(&d:Game.Rot -> {Some{d} == None{} : Maybe<&2, Game.Rot>}, A.false_true(h))
    case Some{+d}:
      (d, {==})

def any_any(raw: Bool) -> Yes(True{}):
  {==}

def near_go(@SITE, +raw: Bool, +u: S.Cell, +v: S.Cell, +mu: Yes(S.has(@FS, u)), +mv: Yes(S.has(@FS, v)), +au: {K.role_in(@PK, u) == K.Any{} : K.Role}, +av: {K.role_in(@PK, v) == K.Any{} : K.Role}, h: Touch(u, v)) -> W.Way(raw, @RS, u, v):
  (+d, e) = h
  way_one(raw, @RS, u, v, St.free_free(@W, @H, @SS, @PK, raw, u, v, d, mu, mv, e, (%Equal.sym(K.Role, K.role_in(@PK, u), K.Any{}, au) : Yes(K.beside(raw, _, d, K.role_in(@PK, v)))
    %Equal.sym(K.Role, K.role_in(@PK, v), K.Any{}, av) : Yes(K.beside(raw, K.Any{}, d, _))
    any_any(raw))))

def any_role(@SITE, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +two: {@SZ(t)) == 2n : Nat}, +u: S.Cell, +m: Yes(S.has(G.block(@SZ(t)), c), u))) -> {K.role_in(@PK, u) == K.Any{} : K.Role}:
  Equal.trans(K.Role, K.role_in(@PK, u), @OF(t, @TS), K.Any{}, cell_role(@A, k, t, e, l, c, s, u, m), R.two_role(t, @TS, Pl.and_l(Bool.not(PF.sm(t)), Bool.not(PF.nd(t)), l), A.is_eq_of_eq(@SZ(t)), 2n, two)))

def near_way(@SITE, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +two: {@SZ(t)) == 2n : Nat}, +u: S.Cell, +v: S.Cell, +mu: Yes(S.has(G.block(@SZ(t)), c), u)), +mv: Yes(S.has(G.block(@SZ(t)), c), v)), h: Yes(G.near(u, v))) -> W.Way(raw, @RS, u, v):
  near_go(@A, raw, u, v, cell_has(@A, k, t, e, l, c, s, u, mu), cell_has(@A, k, t, e, l, c, s, v, mv), any_role(@A, k, t, e, l, c, s, two, u, mu), any_role(@A, k, t, e, l, c, s, two, v, mv), some_touch(K.touch(u, 1n, v, 1n), h))

def over_way(xs: +List<S.Cell>, @SITE, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +two: {@SZ(t)) == 2n : Nat}, +u: S.Cell, +v: S.Cell, +mu: Yes(S.has(G.block(@SZ(t)), c), u)), +mv: Yes(S.has(G.block(@SZ(t)), c), v)), +i: Yes(K.every_in(xs, G.block(@SZ(t)), c))), h: Yes(G.over(xs, u, v))) -> W.Way(raw, @RS, u, v):
  match xs:
    case Nil{}:
      Empty.absurd(W.Way(raw, @RS, u, v), A.false_true(h))
    case Con{+x, +r}:
      +bs = {G.block(@SZ(t)), c) : +List<S.Cell>}
      +mx = {Pl.and_l(S.has(bs, x), K.every_in(r, bs), i) : Yes(S.has(bs, x))}
      S.either(G.near(u, x) && G.near(x, v), G.over(r, u, v), W.Way(raw, @RS, u, v), h,
        +y => way_join(raw, @RS, u, x, v, near_way(@A, raw, k, t, e, l, c, s, two, u, x, mu, mx, Pl.and_l(G.near(u, x), G.near(x, v), y)), near_way(@A, raw, k, t, e, l, c, s, two, x, v, mx, mv, Pl.and_r(G.near(u, x), G.near(x, v), y))),
        y => over_way(r, @A, raw, k, t, e, l, c, s, two, u, v, mu, mv, Pl.and_r(S.has(bs, x), K.every_in(r, bs), i), y))

def one_same(+c: S.Cell, +u: S.Cell, h: Yes(S.has([c], u))) -> {c == u : S.Cell}:
  S.either(S.same(c, u), False{}, {c == u : S.Cell}, h, +y => S.same_eq(c, u, y), y => Empty.absurd({c == u : S.Cell}, A.false_true(y)))

def one_way(+raw: Bool, +rs: +List<K.Row>, +c: S.Cell, +u: S.Cell, +v: S.Cell, a: {c == u : S.Cell}, b: {c == v : S.Cell}) -> W.Way(raw, rs, u, v):
  %a : W.Way(raw, rs, _, v)
  %b : W.Way(raw, rs, c, _)
  way_here(raw, rs, c, c, Fl.same_self(c))

def cells_sub(cs: +List<S.Cell>, +ss: +List<S.Cell>, +c: S.Cell, h: Yes(S.has(K.unused(cs, ss), c))) -> Yes(S.has(cs, c)):
  match cs:
    case Nil{}:
      h
    case Con{+b, +r}:
      sub_go(Bool.not(S.taken(ss, b)), b, r, K.unused(r, ss), c, Ce.keep_get(Bool.not(S.taken(ss, b)), b, K.unused(r, ss), c, h), y => cells_sub(r, ss, c, y))

def inside_go(@SITE, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +u: S.Cell, +v: S.Cell, +mu: Yes(S.has(G.block(@SZ(t)), c), u)), +mv: Yes(S.has(G.block(@SZ(t)), c), v)), z: Two(@SZ(t)))) -> W.Way(raw, @RS, u, v):
  match z:
    case Inl{+q}:
      one_way(raw, @RS, c, u, v, one_same(c, u, (%q : Yes(S.has(G.block(_, c), u)) mu)), one_same(c, v, (%q : Yes(S.has(G.block(_, c), v)) mv)))
    case Inr{+q}:
      +bs = {G.block(@SZ(t)), c) : +List<S.Cell>}
      +gs = {Hp.ok_geo(@A) : Yes(G.geo(@W, @H))}
      +so = {Pl.and_r(G.pairs(S.cells(@W, @H), S.cells(@W, @H), 2n, 1n) && G.pairs(S.cells(@W, @H), S.cells(@W, @H), 2n, 2n), G.solid(S.cells(@W, @H)), Pl.and_r(G.pairs(S.cells(@W, @H), S.cells(@W, @H), 1n, 1n) && G.pairs(S.cells(@W, @H), S.cells(@W, @H), 1n, 2n),
        (G.pairs(S.cells(@W, @H), S.cells(@W, @H), 2n, 1n) && G.pairs(S.cells(@W, @H), S.cells(@W, @H), 2n, 2n)) && G.solid(S.cells(@W, @H)), gs)) : Yes(G.solid(S.cells(@W, @H)))}
      +ja = {(%Equal.sym(Nat, @SZ(t)), 2n, q) : Yes(G.joined_all(G.block(_, c), G.block(_, c))) G.solid_get(S.cells(@W, @H), c, so, cells_sub(S.cells(@W, @H), @SS, c, cell_has(@A, k, t, e, l, c, s, c, own_cell(t, c))))) : Yes(G.joined_all(bs, bs))}
      S.either(S.same(u, v), G.near(u, v) || G.over(bs, u, v), W.Way(raw, @RS, u, v), G.joined_get(bs, bs, u, v, G.joined_all_get(bs, bs, u, ja, mu), mv), y => way_here(raw, @RS, u, v, y),
        y => S.either(G.near(u, v), G.over(bs, u, v), W.Way(raw, @RS, u, v), y, x => near_way(@A, raw, k, t, e, l, c, s, q, u, v, mu, mv, x), x => over_way(bs, @A, raw, k, t, e, l, c, s, q, u, v, mu, mv, Fl.every_self(bs), x)))

# From any cell of a block to any other.
def inside(@SITE, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +u: S.Cell, +v: S.Cell, +mu: Yes(S.has(G.block(@SZ(t)), c), u)), +mv: Yes(S.has(G.block(@SZ(t)), c), v))) -> W.Way(raw, @RS, u, v):
  inside_go(@A, raw, k, t, e, l, c, s, u, v, mu, mv, two_size(@A, k, t, e, l, c, s))
'''
o=o.replace("def cells_sub(","""def sub_go(b: Bool, +a: S.Cell, +r: +List<S.Cell>, -m: +List<S.Cell>, +c: S.Cell, h: (Yes(b) & Yes(S.same(a, c))) | Yes(S.has(m, c)), f: Yes(S.has(m, c)) -> Yes(S.has(r, c))) -> Yes(S.has(a <> r, c)):
  match h:
    case Inl{x}:
      (y, z) = x
      PF.or_l(S.same(a, c), S.has(r, c), z)
    case Inr{x}:
      PF.or_r(S.same(a, c), S.has(r, c), f(x))

def cells_sub(""",1)
open('/home/user/mindustry-wiki/model/SizesPass.bend','w').write(exp(o))
