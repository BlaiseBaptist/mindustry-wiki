exec(open('/tmp/claude-0/s/022086466667/scratchpad/w/route.py').read().split('\nif __na'+'me__')[0])
route=o
imp3=imp2.replace("import ./SizesTrip.bend as Tr\n","import ./SizesFar.bend as Fa\nimport ./SizesRoute.bend as Ro\nimport ./SizesTrip.bend as Tr\n")
W="W.Way(raw, @RS, c, z)"
def far(q): return "&n:Nat -> (&p:P.Inlet -> (C.InAt(ins, n, p) & (&b0:B.Block -> (Yes(C.is_span(b0)) & {@QG == %s : B.Tile}))))"%q
RZ="+raw: Bool, +z: S.Cell"
o=imp3+r'''# From each block of a list there is a way on the board to where the list ends.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- What holds at a block of the list ----

# It is the print's own, no node, and from its cell there is a way to z.
def Own(@TIO, +nd: S.Cell, @RZ, +k: Nat, +t: B.Tile) -> Type:
  Fw.TileAt(@US, k, t) & (Yes(Bool.not(PF.nd(t))) & (@c:S.Cell -> @x:Hp.Rep(tiles, t, c) -> @W))

# It is a bridge outside, and from each own bridge that links to it there is a way to z.
def Out(@TIO, +nd: S.Cell, @RZ, +k: Nat, +t: B.Tile) -> Type:
  Yes(Nat.is_le(B.tlen(@US), k)) & (Yes(C.is_span(B.block_of(t))) & (@i:Nat -> @x:B.Tile -> @ex:Fw.TileAt(@US, i, x) -> @c:S.Cell -> @xc:Hp.Rep(tiles, x, c) -> @h:Tr.Sent(x, @TS, k) -> @W))

def Reach(@TIO, +nd: S.Cell, @RZ, +k: Nat, +t: B.Tile) -> Type:
  Own(@IA, nd, raw, z, k, t) | Out(@IA, nd, raw, z, k, t)

# ---- An outside bridge hands on along its link only ----

def some_way(m: Maybe<&2, B.Way>, h: Yes(Bool.not(C.no_way(m)))) -> &j:Nat -> (&d:Game.Rot -> {m == Some{B.Way{j, d}} : Maybe<&2, B.Way>}):
  match m:
    case None{}:
      Empty.absurd(&j:Nat -> (&d:Game.Rot -> {None{} == Some{B.Way{j, d}} : Maybe<&2, B.Way>}), A.false_true(h))
    case Some{B.Way{+j, +d}}:
      (j, (d, {==}))

def Went(+t: B.Tile, +ts: +List<B.Tile>) -> Type:
  &j:Nat -> (&d:Game.Rot -> {B.link_way(ts, t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>})

def link_no_go(+t: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +r: K.Role, +s: Yes(C.is_span(B.block_of(t))), +h: Yes(K.beside(raw, R.role_of(t, ts), d, r)), w: Went(t, ts)) -> Empty:
  (+j, w1) = w
  (+e, q) = w1
  A.false_true((%R.link_role(t, ts, j, e, s, q) : Yes(K.beside(raw, _, d, r)) h))

def out_side(@TIO, @AL, +raw: Bool, +k: Nat, +t: B.Tile, +et: Fw.TileAt(@TS, k, t), +ge: Yes(Nat.is_le(B.tlen(@US), k)), +s: Yes(C.is_span(B.block_of(t))), +u: B.Tile, h: Tr.Turn(t, u, @TS, raw)) -> Empty:
  (+d, h1) = h
  (+y, q) = h1
  link_no_go(t, @TS, raw, d, R.role_of(u, @TS), s, y, some_way(B.link_way(@TS, t), C.link_sure(t, @TS, C.is_span(B.block_of(t)), {==}, s, C.linked_out(@IA, al, k, t, et, ge))))

# ---- A block of the print doesn't touch an outside bridge ----

def late(+k: Nat, +n: Nat, +l: Yes(Nat.is_lt(k, n)), +g: Yes(Nat.is_le(n, k))) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(k, k), True{}, Equal.sym(Bool, Nat.is_lt(k, k), False{}, A.lt_irrefl(k)), A.lt_le_trans(k, n, k, l, g)))

def own_out(@TIO, @AL, +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +j: Nat, +u: B.Tile, +f: Fw.TileAt(@TS, j, u), +ge: Yes(Nat.is_le(B.tlen(@US), j)), +s: Yes(C.is_span(B.block_of(u))), h: Tr.Turn(t, u, @TS, raw)) -> Empty:
  (+d, h1) = h
  (y, +q) = h1
  late(j, B.tlen(@US), C.at_short(@US, j, u, Fw.inner(@IA, Fa.inlets_ok_of(@IA, al), k, t, e, j, u,
    PF.or_l(Fw.touched(B.touching(t, u)), Fw.touched(B.touching(u, t)), (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(t, u), Some{d}, q) : Yes(Fw.touched(_)) {==})), f,
    PF.or_r(Nat.is_lt(j, List.length(&2, B.Tile, @US)), C.is_span(B.block_of(u)), s))), ge)

# ---- One step back ----

def join_go(@SITE, @RZ, +c: S.Cell, +u: B.Tile, w: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, @RS, c, b), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, @RS, b, z), +b: S.Cell, +y: Hp.Rep(tiles, u, b)) -> @W:
  Pa.way_join(raw, @RS, c, b, z, w(b)(y), f(b)(y))

def join_at(@SITE, @RZ, +c: S.Cell, +u: B.Tile, w: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, @RS, c, b), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, @RS, b, z), h: Hp.At(tiles, u)) -> @W:
  (+b, y) = h
  join_go(@A, raw, z, c, u, w, f, b, y)

def own_turn_1(@SITE, @RZ, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +j: Nat, +u: B.Tile, +g: Fw.TileAt(@US, j, u), +n: Yes(Bool.not(PF.nd(u))), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, @RS, b, z), +d: Game.Rot, +s: Yes(K.beside(raw, R.role_of(t, @TS), d, R.role_of(u, @TS))), +q: {B.touching(t, u) == Some{d} : Maybe<&2, Game.Rot>}) -> Own(@IA, nd, raw, z, k, t):
  (e, (Fa.no_nd(t, @TS, raw, d, R.role_of(u, @TS), s), +c => +x => join_at(@A, raw, z, c, u, +b => +y => Tr.own_step(@A, raw, k, t, e, c, x, j, u, g, b, y, Inl{(d, (s, q))}), f, Hp.rep_of(@A, j, u, g, n))))

def own_turn(@SITE, @RZ, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +j: Nat, +u: B.Tile, +g: Fw.TileAt(@US, j, u), +n: Yes(Bool.not(PF.nd(u))), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, @RS, b, z), h: Tr.Turn(t, u, @TS, raw)) -> Own(@IA, nd, raw, z, k, t):
  (+d, h1) = h
  (s, q) = h1
  own_turn_1(@A, raw, z, k, t, e, j, u, g, n, f, d, s, q)

def own_sent_1(@SITE, @RZ, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +j: Nat, +u: B.Tile, +g: Fw.TileAt(@US, j, u), +n: Yes(Bool.not(PF.nd(u))), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, @RS, b, z), +d: Game.Rot, +q: {B.link_way(@TS, t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Own(@IA, nd, raw, z, k, t):
  (e, (Fa.span_no_nd(B.block_of(t), Fw.way_span(@TS, t, j, d, q)), +c => +x => join_at(@A, raw, z, c, u, +b => +y => Tr.own_step(@A, raw, k, t, e, c, x, j, u, g, b, y, Inr{(d, q)}), f, Hp.rep_of(@A, j, u, g, n))))

def own_sent(@SITE, @RZ, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +j: Nat, +u: B.Tile, +g: Fw.TileAt(@US, j, u), +n: Yes(Bool.not(PF.nd(u))), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, @RS, b, z), h: Tr.Sent(t, @TS, j)) -> Own(@IA, nd, raw, z, k, t):
  (+d, q) = h
  own_sent_1(@A, raw, z, k, t, e, j, u, g, n, f, d, q)

def own_far_1(@SITE, @RZ, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +j: Nat, +u: B.Tile, f: @i:Nat -> @x:B.Tile -> @ex:Fw.TileAt(@US, i, x) -> @c:S.Cell -> @xc:Hp.Rep(tiles, x, c) -> @h:Tr.Sent(x, @TS, j) -> @W, +d: Game.Rot, +q: {B.link_way(@TS, t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Own(@IA, nd, raw, z, k, t):
  (e, (Fa.span_no_nd(B.block_of(t), Fw.way_span(@TS, t, j, d, q)), +c => +x => f(k)(t)(e)(c)(x)((d, q))))

def own_far(@SITE, @RZ, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +j: Nat, +u: B.Tile, f: @i:Nat -> @x:B.Tile -> @ex:Fw.TileAt(@US, i, x) -> @c:S.Cell -> @xc:Hp.Rep(tiles, x, c) -> @h:Tr.Sent(x, @TS, j) -> @W, h: Tr.Sent(t, @TS, j)) -> Own(@IA, nd, raw, z, k, t):
  (+d, q) = h
  own_far_1(@A, raw, z, k, t, e, j, u, f, d, q)
'''
TIO="+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>"
o=o.replace('@TIO',TIO).replace('@IA','tiles, ins, os').replace('@RZ',RZ)
import re
o=re.sub(r"@W\b(?!\w)",W,o)
o=o.replace('@QG',QF.replace('(b,','(b0,')).replace('@AL',AL)
if __name__=='__main__': open('/home/user/mindustry-wiki/model/SizesWalk.bend','w').write(exp(o))
