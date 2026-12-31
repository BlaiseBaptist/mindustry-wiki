lsrc=open('/tmp/claude-0/s/022086466667/scratchpad/w/pass.py').read()
exec(lsrc[:lsrc.index("\no=r'''")])
imp=lsrc[lsrc.index("\no=r'''")+7:lsrc.index("# From one block of a print to one it touches")].replace("import ./SizesRole.bend as R\n","import ./SizesLine.bend as Li\nimport ./SizesPass.bend as Pa\nimport ./SizesRole.bend as R\n")
o=imp+r'''# Along the link of a bridge or phase conveyor there is a way on the board, also by way of one outside an inlet.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def at_x(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      x

def at_y(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      y

def to_of(t: B.Tile) -> Maybe<&2, Game.Link>:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      to

# ---- What a link that holds says ----

# t links to u in the direction d.
def Linked(+t: B.Tile, +u: B.Tile, +d: Game.Rot) -> Data:
  M.Both(Li.Lined(at_x(t), at_y(t), at_x(u), at_y(u), d), Yes(B.points_at(to_of(t), at_x(u), at_y(u))))

def way_to(w: B.Way) -> Nat:
  match w:
    case B.Way{k, d}:
      k

def way_dir(w: B.Way) -> Game.Rot:
  match w:
    case B.Way{k, d}:
      d

def way_in(m: Maybe<&2, B.Way>, +w: B.Way) -> B.Way:
  match m:
    case None{}:
      w
    case Some{v}:
      v

def way_is(yes: Bool, +w: B.Way, +v: B.Way, e: {B.way_or(yes, w) == Some{v} : Maybe<&2, B.Way>}) -> {w == v : B.Way}:
  match yes:
    case True{}:
      Equal.cong(Maybe<&2, B.Way>, B.Way, m => way_in(m, w), Some{w}, Some{v}, e)
    case False{}:
      Empty.absurd({w == v : B.Way}, C.no_way_some(v, e))

def linked_go(-b: B.Block, +x: Nat, +y: Nat, -r: Game.Rot, -i: Maybe<&2, M.Item>, -ls: +List<Game.Link>, +tx: Nat, +ty: Nat, +qx: Nat, +qy: Nat, +d: Game.Rot, +ex: {qx == tx : Nat}, +ey: {qy == ty : Nat}, +l: Yes(Nat.is_eq(x, tx) || Nat.is_eq(y, ty)), +q: {B.link_dir(x, y, tx, ty) == d : Game.Rot}) ->
    M.Both(Li.Lined(x, y, qx, qy, d), Yes(Nat.is_eq(tx, qx) && Nat.is_eq(ty, qy))):
  %Equal.sym(Nat, qx, tx, ex) : M.Both(Li.Lined(x, y, _, qy, d), Yes(Nat.is_eq(tx, _) && Nat.is_eq(ty, qy)))
  %Equal.sym(Nat, qy, ty, ey) : M.Both(Li.Lined(x, y, tx, _, d), Yes(Nat.is_eq(tx, tx) && Nat.is_eq(ty, _)))
  ((l, q), Pl.and_i(Nat.is_eq(tx, tx), Nat.is_eq(ty, ty), A.is_eq_refl(tx), A.is_eq_refl(ty)))

def hit_linked(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +ls: +List<Game.Link>, +tx: Nat, +ty: Nat, +j: Nat, +u: B.Tile, +d: Game.Rot, +sp: C.Spotted(ts, s), +eu: Fw.TileAt(ts, j, u), +e: {B.link_hit(s, b, x, y, tx, ty) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Linked(B.Tile{b, x, y, r, i, Some{Game.Link{tx, ty}}, ls}, u, d):
  match s:
    case None{}:
      Empty.absurd(Linked(B.Tile{b, x, y, r, i, Some{Game.Link{tx, ty}}, ls}, u, d), C.no_way_some(B.Way{j, d}, e))
    case Some{B.Spot{+k, B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}}}:
      +l5 = {Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qt, x, y))) : Bool}
      +l4 = {(Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && l5 : Bool}
      +l3 = {Nat.is_eq(qy, ty) && l4 : Bool}
      +l2 = {Nat.is_eq(qx, tx) && l3 : Bool}
      +w = {B.Way{k, B.link_dir(x, y, tx, ty)} : B.Way}
      +y1 = {C.way_yes(B.same_span(b, qb) && l2, w, j, d, e) : Yes(B.same_span(b, qb) && l2)}
      +y2 = {Pl.and_r(B.same_span(b, qb), l2, y1) : Yes(l2)}
      +y3 = {Pl.and_r(Nat.is_eq(qx, tx), l3, y2) : Yes(l3)}
      +y4 = {Pl.and_r(Nat.is_eq(qy, ty), l4, y3) : Yes(l4)}
      +v = {way_is(B.same_span(b, qb) && l2, w, B.Way{j, d}, e) : {w == B.Way{j, d} : B.Way}}
      +ek = {Equal.cong(B.Way, Nat, way_to, w, B.Way{j, d}, v) : {k == j : Nat}}
      +q = {Equal.cong(B.Way, Game.Rot, way_dir, w, B.Way{j, d}, v) : {B.link_dir(x, y, tx, ty) == d : Game.Rot}}
      %Fw.tile_uniq(ts, j, B.Tile{qb, qx, qy, qr, qi, qt, ql}, u, (%ek : Fw.TileAt(ts, _, B.Tile{qb, qx, qy, qr, qi, qt, ql}) sp), eu) : Linked(B.Tile{b, x, y, r, i, Some{Game.Link{tx, ty}}, ls}, _, d)
      linked_go(b, x, y, r, i, ls, tx, ty, qx, qy, d, PF.same_nat(qx, tx, Pl.and_l(Nat.is_eq(qx, tx), l3, y2)), PF.same_nat(qy, ty, Pl.and_l(Nat.is_eq(qy, ty), l4, y3)), Pl.and_l(Nat.is_eq(x, tx) || Nat.is_eq(y, ty), l5, y4), q)

def linked(+ts: +List<B.Tile>, t: B.Tile, +j: Nat, +u: B.Tile, +d: Game.Rot, +eu: Fw.TileAt(ts, j, u), +e: {B.link_way(ts, t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Linked(t, u, d):
  match t:
    case B.Tile{+b, +x, +y, +r, +i, None{}, +ls}:
      Empty.absurd(Linked(B.Tile{b, x, y, r, i, None{}, ls}, u, d), C.no_way_some(B.Way{j, d}, e))
    case B.Tile{+b, +x, +y, +r, +i, Some{Game.Link{+tx, +ty}}, +ls}:
      hit_linked(B.find(ts, 0n, tx, ty), ts, b, x, y, r, i, ls, tx, ty, j, u, d, C.spotted(ts, 0n, ts, tx, ty, {==}), eu, e)

# ---- Along a line ----

def not_yes(b: Bool, h: Yes(b) | Yes(Bool.not(b)), -r: Type, f: Yes(b) -> r, g: Yes(Bool.not(b)) -> r) -> r:
  match h:
    case Inl{y}:
      f(y)
    case Inr{y}:
      g(y)

def rot_self(d: Game.Rot) -> Yes(P.same_rot(d, d)):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def sat_x(t: B.Tile, +p: Nat, +q: Nat, +i: Nat, +j: Nat, h: Yes(Hp.sits(t, p, q, S.Cell{i, j}))) -> {at_x(t) == Nat.add(p, i) : Nat}:
  match t:
    case B.Tile{b, +x, +y, r, s, o, ls}:
      PF.same_nat(x, Nat.add(p, i), Pl.and_l(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h))

def sat_y(t: B.Tile, +p: Nat, +q: Nat, +i: Nat, +j: Nat, h: Yes(Hp.sits(t, p, q, S.Cell{i, j}))) -> {at_y(t) == Nat.add(q, j) : Nat}:
  match t:
    case B.Tile{b, +x, +y, r, s, o, ls}:
      PF.same_nat(y, Nat.add(q, j), Pl.and_r(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h))

def ahead_of(c: S.Cell, b: S.Cell, +t: B.Tile, +u: B.Tile, +p: Nat, +q: Nat, +d: Game.Rot, +s: Yes(Hp.sits(t, p, q, c)), +z: Yes(Hp.sits(u, p, q, b)), +n: Yes(Bool.not(S.same(c, b))), +l: Li.Lined(at_x(t), at_y(t), at_x(u), at_y(u), d)) -> {Some{d} == K.ahead(c, b) : Maybe<&2, Game.Rot>}:
  match c b:
    case S.Cell{+i, +j} S.Cell{+a, +e}:
      Li.lined_cells(p, q, i, j, a, e, d, n,
        (%sat_x(t, p, q, i, j, s) : Li.Lined(_, Nat.add(q, j), Nat.add(p, a), Nat.add(q, e), d)
         %sat_y(t, p, q, i, j, s) : Li.Lined(at_x(t), _, Nat.add(p, a), Nat.add(q, e), d)
         %sat_x(u, p, q, a, e, z) : Li.Lined(at_x(t), at_y(t), _, Nat.add(q, e), d)
         %sat_y(u, p, q, a, e, z) : Li.Lined(at_x(t), at_y(t), at_x(u), _, d)
         l))

# t sends in the direction d, u lies there and is a bridge or phase conveyor too.
def glide(@SITE, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +l: Pa.Loose(tiles, t), +c: S.Cell, +s: Yes(Hp.sits(t, @P, @Q, c)), +j: Nat, +u: B.Tile, +f: Fw.TileAt(@US, j, u), +o: Pa.Loose(tiles, u), +b: S.Cell, +z: Yes(Hp.sits(u, @P, @Q, b)), +d: Game.Rot,
    +r: {@OF(t, @TS) == K.Link{d} : K.Role}, +h: Yes(K.spans(@OF(u, @TS))), +ln: Li.Lined(at_x(t), at_y(t), at_x(u), at_y(u), d)) -> W.Way(raw, @RS, c, b):
  not_yes(S.same(c, b), Pl.decide(S.same(c, b)), W.Way(raw, @RS, c, b), y => Pa.way_here(raw, @RS, c, b, y),
    y => Pa.way_one(raw, @RS, c, b, St.free_far(@W, @H, @SS, @PK, raw, c, b, d, Pa.cell_has(@A, k, t, e, l, c, s, c, Pa.own_cell(t, c)), Pa.cell_has(@A, j, u, f, o, b, z, b, Pa.own_cell(u, b)), ahead_of(c, b, t, u, @P, @Q, d, s, z, y, ln),
      (%Equal.sym(K.Role, K.role_in(@PK, c), K.Link{d}, Equal.trans(K.Role, K.role_in(@PK, c), @OF(t, @TS), K.Link{d}, Pa.cell_role(@A, k, t, e, l, c, s, c, Pa.own_cell(t, c)), r)) : Yes(K.flies(_, d, K.role_in(@PK, b)))
       %Equal.sym(K.Role, K.role_in(@PK, b), @OF(u, @TS), Pa.cell_role(@A, j, u, f, o, b, z, b, Pa.own_cell(u, b))) : Yes(K.flies(K.Link{d}, d, _))
       Pl.and_i(P.same_rot(d, d), K.spans(@OF(u, @TS)), rot_self(d), h)))))

# ---- By way of the one outside ----

# A place in the box lies no further out than the block at an inlet.
def inner_of(b: B.Bounds, +p: Nat, +q: Nat, +u: Nat, +v: Nat, s: Game.Rot, +i: Yes(S.in_bounds(b, p, q)), +o: Yes(B.looks_out(b, u, v, s))) -> Yes(Li.inner(4n+p, 4n+q, 4n+u, 4n+v, s)):
  match b s:
    case B.Bounds{+l, +w, +r, +t} Game.East{}:
      A.le_pred_of_lt(p, 1n+u, A.lt_le_trans(p, r, 1n+u, in_right(l, w, r, t, p, q, i), o))
    case B.Bounds{+l, +w, +r, +t} Game.North{}:
      A.le_pred_of_lt(q, 1n+v, A.lt_le_trans(q, t, 1n+v, in_top(l, w, r, t, p, q, i), o))
    case B.Bounds{+l, +w, +r, +t} Game.West{}:
      A.le_trans(u, l, p, o, in_left(l, w, r, t, p, q, i))
    case B.Bounds{+l, +w, +r, +t} Game.South{}:
      A.le_trans(v, w, q, o, in_low(l, w, r, t, p, q, i))
'''
h=''
names=[('left','Nat.is_le(l, p)'),('right','Nat.is_lt(p, r)'),('low','Nat.is_le(w, q)'),('top','Nat.is_lt(q, t)')]
X='Yes(Nat.is_le(l, p)) & Yes(Nat.is_lt(p, r))'
for n,g in names:
    a='x' if n in('left','right') else 'y'; b='u' if n in('left','low') else 'v'
    h+=f'''def part_{n}(-a: Data, -b: Data, -c: Data, -d: Data, z: (a & b) & (c & d)) -> { {'left':'a','right':'b','low':'c','top':'d'}[n]}:
  (x, y) = z
  (u, v) = {a}
  {b}

def in_{n}(+l: Nat, +w: Nat, +r: Nat, +t: Nat, +p: Nat, +q: Nat, +i: Yes(S.in_bounds(B.Bounds{{l, w, r, t}}, p, q))) -> Yes({g}):
  part_{n}({', '.join('Yes(%s)'%x[1] for x in names)}, S.in_parts(B.Bounds{{l, w, r, t}}, p, q, i))

'''
o=o.replace("# A place in the box lies no",h+"# A place in the box lies no",1).replace("A.le_pred_of_lt(p, 1n+u, ","A.succ_le_of_lt(p, 1n+u, ").replace("A.le_pred_of_lt(q, 1n+v, ","A.succ_le_of_lt(q, 1n+v, ")
open('/home/user/mindustry-wiki/model/SizesLink.bend','w').write(exp(o))
