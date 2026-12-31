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
import ./SizesPass.bend as Pa
import ./SizesRole.bend as R
import ./SizesScan.bend as Sc
import ./SizesStep.bend as St
import ./SizesWay.bend as W

# What one block of a print may hand to one that it touches goes from cell to cell on the board.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Two of their cells touch ----

def pair_go(+w: Nat, +h: Nat, +n: Nat, +m: Nat, zn: Pa.Two(n), zm: Pa.Two(m), +a: S.Cell, +b: S.Cell, +ma: Yes(S.has(S.cells(w, h), a)), +mb: Yes(S.has(S.cells(w, h), b)), p11: Yes(G.pairs(S.cells(w, h), S.cells(w, h), 1n, 1n)), p12: Yes(G.pairs(S.cells(w, h), S.cells(w, h), 1n, 2n)), p21: Yes(G.pairs(S.cells(w, h), S.cells(w, h), 2n, 1n)), p22: Yes(G.pairs(S.cells(w, h), S.cells(w, h), 2n, 2n))) -> Yes(G.pair(K.touch(a, n, b, m), a, n, b, m)):
  match zn zm:
    case Inl{x} Inl{y}:
      %Equal.sym(Nat, n, 1n, x) : Yes(G.pair(K.touch(a, _, b, m), a, _, b, m))
      %Equal.sym(Nat, m, 1n, y) : Yes(G.pair(K.touch(a, 1n, b, _), a, 1n, b, _))
      G.pairs_get(S.cells(w, h), S.cells(w, h), 1n, 1n, a, b, p11, ma, mb)
    case Inl{x} Inr{y}:
      %Equal.sym(Nat, n, 1n, x) : Yes(G.pair(K.touch(a, _, b, m), a, _, b, m))
      %Equal.sym(Nat, m, 2n, y) : Yes(G.pair(K.touch(a, 1n, b, _), a, 1n, b, _))
      G.pairs_get(S.cells(w, h), S.cells(w, h), 1n, 2n, a, b, p12, ma, mb)
    case Inr{x} Inl{y}:
      %Equal.sym(Nat, n, 2n, x) : Yes(G.pair(K.touch(a, _, b, m), a, _, b, m))
      %Equal.sym(Nat, m, 1n, y) : Yes(G.pair(K.touch(a, 2n, b, _), a, 2n, b, _))
      G.pairs_get(S.cells(w, h), S.cells(w, h), 2n, 1n, a, b, p21, ma, mb)
    case Inr{x} Inr{y}:
      %Equal.sym(Nat, n, 2n, x) : Yes(G.pair(K.touch(a, _, b, m), a, _, b, m))
      %Equal.sym(Nat, m, 2n, y) : Yes(G.pair(K.touch(a, 2n, b, _), a, 2n, b, _))
      G.pairs_get(S.cells(w, h), S.cells(w, h), 2n, 2n, a, b, p22, ma, mb)

def pair_yes(+w: Nat, +h: Nat, +g: Yes(G.geo(w, h)), +n: Nat, +m: Nat, +a: S.Cell, +b: S.Cell, zn: Pa.Two(n), zm: Pa.Two(m), +ma: Yes(S.has(S.cells(w, h), a)), +mb: Yes(S.has(S.cells(w, h), b))) -> Yes(G.pair(K.touch(a, n, b, m), a, n, b, m)):
  +cs = {S.cells(w, h) : +List<S.Cell>}
  +x = {G.pairs(cs, cs, 1n, 1n) && G.pairs(cs, cs, 1n, 2n) : Bool}
  +y = {G.pairs(cs, cs, 2n, 1n) && G.pairs(cs, cs, 2n, 2n) : Bool}
  +gx = {Pl.and_l(x, y && G.solid(cs), g) : Yes(x)}
  +gy = {Pl.and_l(y, G.solid(cs), Pl.and_r(x, y && G.solid(cs), g)) : Yes(y)}
  pair_go(w, h, n, m, zn, zm, a, b, ma, mb, Pl.and_l(G.pairs(cs, cs, 1n, 1n), G.pairs(cs, cs, 1n, 2n), gx), Pl.and_r(G.pairs(cs, cs, 1n, 1n), G.pairs(cs, cs, 1n, 2n), gx), Pl.and_l(G.pairs(cs, cs, 2n, 1n), G.pairs(cs, cs, 2n, 2n), gy), Pl.and_r(G.pairs(cs, cs, 2n, 1n), G.pairs(cs, cs, 2n, 2n), gy))

def meet(+w: Nat, +h: Nat, +g: Yes(G.geo(w, h)), +n: Nat, +m: Nat, +a: S.Cell, +b: S.Cell, zn: Pa.Two(n), zm: Pa.Two(m), +ma: Yes(S.has(S.cells(w, h), a)), +mb: Yes(S.has(S.cells(w, h), b)), +d: Game.Rot, q: {K.touch(a, n, b, m) == Some{d} : Maybe<&2, Game.Rot>}) -> G.Meet(G.block(n, a), G.block(m, b), a, n, b, m, d):
  G.meet_of(K.touch(a, n, b, m), a, n, b, m, d, q, pair_yes(w, h, g, n, m, a, b, zn, zm, ma, mb))

def fit_uv(+a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot, +u: S.Cell, +v: S.Cell, h: Yes(G.fits(a, n, c, m, d, u, v))) -> {Some{d} == K.touch(u, 1n, v, 1n) : Maybe<&2, Game.Rot>}:
  G.on_is(K.touch(u, 1n, v, 1n), d, Pl.and_l(G.on(K.touch(u, 1n, v, 1n), d), G.on(K.touch(a, n, v, 1n), d) && G.on(K.touch(u, 1n, c, m), d), h))

def fit_av(+a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot, +u: S.Cell, +v: S.Cell, h: Yes(G.fits(a, n, c, m, d, u, v))) -> {Some{d} == K.touch(a, n, v, 1n) : Maybe<&2, Game.Rot>}:
  G.on_is(K.touch(a, n, v, 1n), d, Pl.and_l(G.on(K.touch(a, n, v, 1n), d), G.on(K.touch(u, 1n, c, m), d), Pl.and_r(G.on(K.touch(u, 1n, v, 1n), d), G.on(K.touch(a, n, v, 1n), d) && G.on(K.touch(u, 1n, c, m), d), h)))

def fit_uc(+a: S.Cell, +n: Nat, +c: S.Cell, +m: Nat, +d: Game.Rot, +u: S.Cell, +v: S.Cell, h: Yes(G.fits(a, n, c, m, d, u, v))) -> {Some{d} == K.touch(u, 1n, c, m) : Maybe<&2, Game.Rot>}:
  G.on_is(K.touch(u, 1n, c, m), d, Pl.and_r(G.on(K.touch(a, n, v, 1n), d), G.on(K.touch(u, 1n, c, m), d), Pl.and_r(G.on(K.touch(u, 1n, v, 1n), d), G.on(K.touch(a, n, v, 1n), d) && G.on(K.touch(u, 1n, c, m), d), h)))

# ---- The lower left cells lie in the box ----

def cell_in(@SITE, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c))) -> Yes(S.has(S.cells(@W, @H), c)):
  Pa.cells_sub(S.cells(@W, @H), @SS, c, Pa.cell_has(@A, k, t, e, l, c, s, c, Pa.own_cell(t, c)))

def oven_in(@SITE, +c: S.Cell, +m: Yes(S.has(@SS, c))) -> Yes(S.has(S.cells(@W, @H), c)):
  Fl.every_get(@SS, S.cells(@W, @H), c, Hp.ok_in(@A), m)

# ---- The three ways to touch ----

def loose_go(@SITE, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(@US, j, u), +o: Pa.Loose(tiles, u), +b: S.Cell, +z: Yes(Hp.sits(u, @P, @Q, b)), +d: Game.Rot, +h: Yes(K.beside(raw, @OF(t, @TS), d, @OF(u, @TS))), y: G.Meet(G.block(@SZ(t)), c), G.block(@SZ(u)), b), c, @SZ(t)), b, @SZ(u)), d)) -> W.Way(raw, @RS, c, b):
  (+x, y1) = y
  (+v, y2) = y1
  (+mx, y3) = y2
  (+mv, y4) = y3
  Pa.way_join(raw, @RS, c, x, b, Pa.inside(@A, raw, k, t, e, l, c, s, c, x, Pa.own_cell(t, c), mx), Pa.way_join(raw, @RS, x, v, b, Pa.way_one(raw, @RS, x, v,
    St.free_free(@W, @H, @SS, @PK, raw, x, v, d, Pa.cell_has(@A, k, t, e, l, c, s, x, mx), Pa.cell_has(@A, j, u, f, o, b, z, v, mv), fit_uv(c, @SZ(t)), b, @SZ(u)), d, x, v, y4),
      (%Equal.sym(K.Role, K.role_in(@PK, x), @OF(t, @TS), Pa.cell_role(@A, k, t, e, l, c, s, x, mx)) : Yes(K.beside(raw, _, d, K.role_in(@PK, v)))
        %Equal.sym(K.Role, K.role_in(@PK, v), @OF(u, @TS), Pa.cell_role(@A, j, u, f, o, b, z, v, mv)) : Yes(K.beside(raw, @OF(t, @TS), d, _))
        h))), Pa.inside(@A, raw, j, u, f, o, b, z, v, b, mv, Pa.own_cell(u, b))))

def loose_way(@SITE, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(@US, j, u), +o: Pa.Loose(tiles, u), +b: S.Cell, +z: Yes(Hp.sits(u, @P, @Q, b)), +d: Game.Rot, +h: Yes(K.beside(raw, @OF(t, @TS), d, @OF(u, @TS))), +q: {K.touch(c, @SZ(t)), b, @SZ(u))) == Some{d} : Maybe<&2, Game.Rot>}) -> W.Way(raw, @RS, c, b):
  loose_go(@A, raw, k, t, e, l, c, s, j, u, f, o, b, z, d, h, meet(@W, @H, Hp.ok_geo(@A), @SZ(t)), @SZ(u)), c, b, Pa.two_size(@A, k, t, e, l, c, s), Pa.two_size(@A, j, u, f, o, b, z), cell_in(@A, k, t, e, l, c, s), cell_in(@A, j, u, f, o, b, z), d, q))

def into_go(@SITE, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +b: S.Cell, +mb: Yes(S.has(@SS, b)), +d: Game.Rot, +h: Yes(K.beside(raw, @OF(t, @TS), d, K.Oven{})), y: G.Meet(G.block(@SZ(t)), c), G.block(2n, b), c, @SZ(t)), b, 2n, d)) -> W.Way(raw, @RS, c, b):
  (+x, y1) = y
  (+v, y2) = y1
  (+mx, y3) = y2
  (+mv, y4) = y3
  Pa.way_join(raw, @RS, c, x, b, Pa.inside(@A, raw, k, t, e, l, c, s, c, x, Pa.own_cell(t, c), mx), Pa.way_one(raw, @RS, x, b,
    St.free_oven(@W, @H, @SS, @PK, raw, x, b, d, Pa.cell_has(@A, k, t, e, l, c, s, x, mx), Ce.oven_off(@W, @H, @SS, b, mb), mb, fit_uc(c, @SZ(t)), b, 2n, d, x, v, y4),
      (%Equal.sym(K.Role, K.role_in(@PK, x), @OF(t, @TS), Pa.cell_role(@A, k, t, e, l, c, s, x, mx)) : Yes(K.beside(raw, _, d, K.Oven{})) h))))

# Into a smelter.
def into_way(@SITE, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +b: S.Cell, +mb: Yes(S.has(@SS, b)), +d: Game.Rot, +h: Yes(K.beside(raw, @OF(t, @TS), d, K.Oven{})), +q: {K.touch(c, @SZ(t)), b, 2n) == Some{d} : Maybe<&2, Game.Rot>}) -> W.Way(raw, @RS, c, b):
  into_go(@A, raw, k, t, e, l, c, s, b, mb, d, h, meet(@W, @H, Hp.ok_geo(@A), @SZ(t)), 2n, c, b, Pa.two_size(@A, k, t, e, l, c, s), Inr{{==}}, cell_in(@A, k, t, e, l, c, s), oven_in(@A, b, mb), d, q))

def out_go(@SITE, +raw: Bool, +c: S.Cell, +mc: Yes(S.has(@SS, c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(@US, j, u), +o: Pa.Loose(tiles, u), +b: S.Cell, +z: Yes(Hp.sits(u, @P, @Q, b)), +d: Game.Rot, +h: Yes(K.beside(raw, K.Oven{}, d, @OF(u, @TS))), y: G.Meet(G.block(2n, c), G.block(@SZ(u)), b), c, 2n, b, @SZ(u)), d)) -> W.Way(raw, @RS, c, b):
  (+x, y1) = y
  (+v, y2) = y1
  (+mx, y3) = y2
  (+mv, y4) = y3
  Pa.way_join(raw, @RS, c, v, b, Pa.way_one(raw, @RS, c, v,
    St.oven_free(@W, @H, @SS, @PK, raw, c, v, d, Ce.oven_off(@W, @H, @SS, c, mc), mc, Pa.cell_has(@A, j, u, f, o, b, z, v, mv), fit_av(c, 2n, b, @SZ(u)), d, x, v, y4),
      (%Equal.sym(K.Role, K.role_in(@PK, v), @OF(u, @TS), Pa.cell_role(@A, j, u, f, o, b, z, v, mv)) : Yes(K.beside(raw, K.Oven{}, d, _)) h))), Pa.inside(@A, raw, j, u, f, o, b, z, v, b, mv, Pa.own_cell(u, b)))

# Out of a smelter.
def out_way(@SITE, +raw: Bool, +c: S.Cell, +mc: Yes(S.has(@SS, c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(@US, j, u), +o: Pa.Loose(tiles, u), +b: S.Cell, +z: Yes(Hp.sits(u, @P, @Q, b)), +d: Game.Rot, +h: Yes(K.beside(raw, K.Oven{}, d, @OF(u, @TS))), +q: {K.touch(c, 2n, b, @SZ(u))) == Some{d} : Maybe<&2, Game.Rot>}) -> W.Way(raw, @RS, c, b):
  out_go(@A, raw, c, mc, j, u, f, o, b, z, d, h, meet(@W, @H, Hp.ok_geo(@A), 2n, @SZ(u)), c, b, Inr{{==}}, Pa.two_size(@A, j, u, f, o, b, z), oven_in(@A, c, mc), cell_in(@A, j, u, f, o, b, z), d, q))

# ---- One hand-over ----

def no_ovens(raw: Bool, d: Game.Rot, -r: Type, h: Yes(K.beside(raw, K.Oven{}, d, K.Oven{}))) -> r:
  match raw:
    case True{}:
      Empty.absurd(r, A.false_true(h))
    case False{}:
      Empty.absurd(r, A.false_true(h))

def sm_split(+tiles: +List<B.Tile>, +t: B.Tile, +c: S.Cell, h: Yes((PF.sm(t) && S.has(@SS, c)) || (Bool.not(PF.sm(t)) && Bool.not(PF.nd(t))))) -> Yes(PF.sm(t) && S.has(@SS, c)) | Pa.Loose(tiles, t):
  S.either(PF.sm(t) && S.has(@SS, c), Bool.not(PF.sm(t)) && Bool.not(PF.nd(t)), Yes(PF.sm(t) && S.has(@SS, c)) | Pa.Loose(tiles, t), h, y => Inl{y}, y => Inr{y})

def side_go(@SITE, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(@US, j, u), +b: S.Cell, +z: Yes(Hp.sits(u, @P, @Q, b)), +d: Game.Rot, +h: Yes(K.beside(raw, @OF(t, @TS), d, @OF(u, @TS))), +q: {K.touch(c, @SZ(t)), b, @SZ(u))) == Some{d} : Maybe<&2, Game.Rot>},
    x: Yes(PF.sm(t) && S.has(@SS, c)) | Pa.Loose(tiles, t), y: Yes(PF.sm(u) && S.has(@SS, b)) | Pa.Loose(tiles, u)) -> W.Way(raw, @RS, c, b):
  match x y:
    case Inl{+m} Inl{+n}:
      +st = {Pl.and_l(PF.sm(t), S.has(@SS, c), m) : Yes(PF.sm(t))}
      +su = {Pl.and_l(PF.sm(u), S.has(@SS, b), n) : Yes(PF.sm(u))}
      no_ovens(raw, d, W.Way(raw, @RS, c, b), (%R.sm_role(t, @TS, st) : Yes(K.beside(raw, _, d, K.Oven{})) %R.sm_role(u, @TS, su) : Yes(K.beside(raw, @OF(t, @TS), d, _)) h))
    case Inl{+m} Inr{+n}:
      +st = {Pl.and_l(PF.sm(t), S.has(@SS, c), m) : Yes(PF.sm(t))}
      out_way(@A, raw, c, Pl.and_r(PF.sm(t), S.has(@SS, c), m), j, u, f, n, b, z, d, (%R.sm_role(t, @TS, st) : Yes(K.beside(raw, _, d, @OF(u, @TS))) h), (%R.sm_size(B.block_of(t), st) : {K.touch(c, _, b, @SZ(u))) == Some{d} : Maybe<&2, Game.Rot>} q))
    case Inr{+m} Inl{+n}:
      +su = {Pl.and_l(PF.sm(u), S.has(@SS, b), n) : Yes(PF.sm(u))}
      into_way(@A, raw, k, t, e, m, c, s, b, Pl.and_r(PF.sm(u), S.has(@SS, b), n), d, (%R.sm_role(u, @TS, su) : Yes(K.beside(raw, @OF(t, @TS), d, _)) h), (%R.sm_size(B.block_of(u), su) : {K.touch(c, @SZ(t)), b, _) == Some{d} : Maybe<&2, Game.Rot>} q))
    case Inr{+m} Inr{+n}:
      loose_way(@A, raw, k, t, e, m, c, s, j, u, f, n, b, z, d, h, q)

def side_way(@SITE, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +c: S.Cell, +x: Hp.Rep(tiles, t, c), +j: Nat, +u: B.Tile, +f: Fw.TileAt(@US, j, u), +b: S.Cell, +y: Hp.Rep(tiles, u, b), +d: Game.Rot, +h: Yes(K.beside(raw, @OF(t, @TS), d, @OF(u, @TS))), +q: {B.touching(t, u) == Some{d} : Maybe<&2, Game.Rot>}) -> W.Way(raw, @RS, c, b):
  (+s, m) = x
  (+z, n) = y
  side_go(@A, raw, k, t, e, c, s, j, u, f, b, z, d, h, (%Hp.touch_same(t, u, @P, @Q, c, b, s, z) : {_ == Some{d} : Maybe<&2, Game.Rot>} q), sm_split(tiles, t, c, m), sm_split(tiles, u, b, n))
'''
open('/home/user/mindustry-wiki/model/SizesSide.bend','w').write(exp(o))
