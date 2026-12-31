exec(open('/tmp/claude-0/s/022086466667/scratchpad/w/trip.py').read().split("open('/home/user")[0].replace("\no=imp","\no0=imp",1).replace("o=o.replace('SPANS","o0=o0.replace('SPANS"))
imp2=imp.replace("import ./Handover.bend as H\n","import ./Handover.bend as H\n").replace("import ./SizesWay.bend as W\n","import ./SizesTrip.bend as Tr\nimport ./SizesWay.bend as W\n")
def cases(f): return ''.join(f'    case B.{b}{{}}:\n      {f(b)}\n' for b in BL)
AL="+al: C.All(tiles, ins, os)"
QF="C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p))"
o=imp2+r'''# A bridge outside the print that hands to an inlet, and a print's own bridge that links to it: on the board there is a
# way from the own one to the block at the inlet.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- No node on the way ----

def no_nd_go(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +r: K.Role, h: Yes(K.beside(raw, R.role_of(B.Tile{b, x, y, rot, set, to, ls}, ts), d, r))) -> Yes(Bool.not(B.is_node(b))):
  match b:
NODE
def no_nd(t: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +r: K.Role, h: Yes(K.beside(raw, R.role_of(t, ts), d, r))) -> Yes(Bool.not(PF.nd(t))):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      no_nd_go(b, x, y, rot, set, to, ls, ts, raw, d, r, h)

def span_live(w: Maybe<&2, B.Way>) -> Yes(R.live(R.span_role(w))):
  match w:
    case None{}:
      {==}
    case Some{B.Way{k, d}}:
      {==}

def live_go(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +ts: +List<B.Tile>, h: Yes(Bool.not(B.is_node(b)))) -> Yes(R.live(R.role_of(B.Tile{b, x, y, rot, set, to, ls}, ts))):
  match b:
LIVE
def live_of(t: B.Tile, +ts: +List<B.Tile>, h: Yes(Bool.not(PF.nd(t)))) -> Yes(R.live(R.role_of(t, ts))):
  match t:
    case B.Tile{b, +x, +y, +rot, +set, +to, +ls}:
      live_go(b, x, y, rot, set, to, ls, ts, h)

def span_no_nd(b: B.Block, h: Yes(C.is_span(b))) -> Yes(Bool.not(B.is_node(b))):
  match b:
SPN
# ---- Where a tile is ----

def self_in(+x: Nat, +n: Nat, +h: Yes(Nat.is_le(1n, n))) -> Yes(M.inside(x, x, n)):
  match n:
    case 0n:
      Empty.absurd(Yes(M.inside(x, x, 0n)), A.false_true(h))
    case 1n++m:
      Pl.and_i(Nat.is_le(x, x), Nat.is_lt(x, Nat.add(x, 1n+m)), A.le_refl(x), (%Equal.sym(Nat, Nat.add(x, 1n+m), 1n+Nat.add(x, m), A.add_succ(x, m)) : Yes(Nat.is_lt(x, _)) A.lt_of_succ_le(x, 1n+Nat.add(x, m), A.le_add_r(x, m))))

def size_one(b: B.Block) -> Yes(Nat.is_le(1n, B.size(b))):
  match b:
SIZE
def covers_own(t: B.Tile) -> Yes(B.covers(t, Lk.at_x(t), Lk.at_y(t))):
  match t:
    case B.Tile{+b, +x, +y, rot, set, to, ls}:
      Pl.and_i(M.inside(x, x, B.size(b)), M.inside(y, y, B.size(b)), self_in(x, B.size(b), size_one(b)), self_in(y, B.size(b), size_one(b)))

def drop(p: Nat, +i: Nat, +a: Nat, h: Yes(Nat.is_eq(Nat.add(p, i), Nat.add(p, a)))) -> Yes(Nat.is_eq(i, a)):
  match p:
    case 0n:
      h
    case 1n+r:
      drop(r, i, a, h)

# Two at the same place have the same cell.
def one_place(t: B.Tile, u: B.Tile, +p: Nat, +q: Nat, c: S.Cell, b: S.Cell, +s: Yes(Hp.sits(t, p, q, c)), +z: Yes(Hp.sits(u, p, q, b)), +e: {Lk.at_x(t) == Lk.at_x(u) : Nat}, +f: {Lk.at_y(t) == Lk.at_y(u) : Nat}) -> Yes(S.same(c, b)):
  match t u c b:
    case B.Tile{+b1, +x, +y, r1, s1, o1, l1} B.Tile{+b2, +x2, +y2, r2, s2, o2, l2} S.Cell{+i, +j} S.Cell{+g, +l}:
      +ex = {PF.same_nat(x, Nat.add(p, i), Pl.and_l(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), s)) : {x == Nat.add(p, i) : Nat}}
      +ey = {PF.same_nat(y, Nat.add(q, j), Pl.and_r(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), s)) : {y == Nat.add(q, j) : Nat}}
      +xz = {(%Equal.sym(Nat, x, x2, e) : Yes(Nat.is_eq(_, Nat.add(p, g))) Pl.and_l(Nat.is_eq(x2, Nat.add(p, g)), Nat.is_eq(y2, Nat.add(q, l)), z)) : Yes(Nat.is_eq(x, Nat.add(p, g)))}
      +yz = {(%Equal.sym(Nat, y, y2, f) : Yes(Nat.is_eq(_, Nat.add(q, l))) Pl.and_r(Nat.is_eq(x2, Nat.add(p, g)), Nat.is_eq(y2, Nat.add(q, l)), z)) : Yes(Nat.is_eq(y, Nat.add(q, l)))}
      Pl.and_i(Nat.is_eq(i, g), Nat.is_eq(j, l), drop(p, i, g, (%ex : Yes(Nat.is_eq(_, Nat.add(p, g))) xz)), drop(q, j, l, (%ey : Yes(Nat.is_eq(_, Nat.add(q, l))) yz)))

def out_x(l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>) -> {Lk.at_x(B.outside(b, l, r, to)) == Li.link_x(l) : Nat}:
  match l:
    case Game.Link{x, y}:
      {==}

def out_y(l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>) -> {Lk.at_y(B.outside(b, l, r, to)) == Li.link_y(l) : Nat}:
  match l:
    case Game.Link{x, y}:
      {==}

def out_to(l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>) -> {Lk.to_of(B.outside(b, l, r, to)) == to : Maybe<&2, Game.Link>}:
  match l:
    case Game.Link{x, y}:
      {==}

# ---- The block at the inlet ----

# Block u is the print's own, stands at the inlet p, and the inlet's side is an outer one.
def Seat(+tiles: +List<B.Tile>, +p: P.Inlet, +j: Nat, +u: B.Tile) -> Data:
  M.Both(Fw.TileAt(@US, j, u), M.Both({Lk.at_x(u) == 4n+C.in_x(p) : Nat}, M.Both({Lk.at_y(u) == 4n+C.in_y(p) : Nat}, Yes(B.looks_out(B.bounds(tiles), C.in_x(p), C.in_y(p), C.in_side(p))))))

def seat_in(+tiles: +List<B.Tile>, +p: P.Inlet, +j: Nat, +u: B.Tile, h: Seat(tiles, p, j, u)) -> Fw.TileAt(@US, j, u):
  (a, r) = h
  a

def seat_x(+tiles: +List<B.Tile>, +p: P.Inlet, +j: Nat, +u: B.Tile, h: Seat(tiles, p, j, u)) -> {Lk.at_x(u) == 4n+C.in_x(p) : Nat}:
  (a, r) = h
  (b, s) = r
  b

def seat_y(+tiles: +List<B.Tile>, +p: P.Inlet, +j: Nat, +u: B.Tile, h: Seat(tiles, p, j, u)) -> {Lk.at_y(u) == 4n+C.in_y(p) : Nat}:
  (a, r) = h
  (b, s) = r
  (c, l) = s
  c

def seat_out(+tiles: +List<B.Tile>, +p: P.Inlet, +j: Nat, +u: B.Tile, h: Seat(tiles, p, j, u)) -> Yes(B.looks_out(B.bounds(tiles), C.in_x(p), C.in_y(p), C.in_side(p))):
  (a, r) = h
  (b, s) = r
  (c, l) = s
  l

def seat_go(@SITE, +p: P.Inlet, +j: Nat, +u: B.Tile, +f: Fw.TileAt(@TS, j, u), +ex: {4n+C.in_x(p) == Lk.at_x(u) : Nat}, +ey: {4n+C.in_y(p) == Lk.at_y(u) : Nat}, h: C.Port(@US, B.bounds(tiles), C.in_x(p), C.in_y(p), C.in_side(p))) -> Seat(tiles, p, j, u):
  (+i, h1) = h
  (+t, h2) = h1
  (+e, h3) = h2
  (+c, h4) = h3
  (g, l) = h4
  +cu = {(%Equal.sym(Nat, 4n+C.in_x(p), Lk.at_x(u), ex) : Yes(B.covers(u, _, 4n+C.in_y(p))) %Equal.sym(Nat, 4n+C.in_y(p), Lk.at_y(u), ey) : Yes(B.covers(u, Lk.at_x(u), _)) covers_own(u)) : Yes(B.covers(u, 4n+C.in_x(p), 4n+C.in_y(p)))}
  +ij = {Fw.one_index(@TS, i, j, t, u, 4n+C.in_x(p), 4n+C.in_y(p), Hp.ok_apart(tiles, ins, os, nd, ok), Fw.up_tile(tiles, ins, os, i, t, e), f, c, cu) : {i == j : Nat}}
  (C.low_at(@US, j, C.rim_of(tiles, ins, os), u, f, (%ij : Yes(Nat.is_lt(_, B.tlen(@US))) C.at_short(@US, i, t, e))), (Equal.sym(Nat, 4n+C.in_x(p), Lk.at_x(u), ex), (Equal.sym(Nat, 4n+C.in_y(p), Lk.at_y(u), ey), l)))

def seat_at(@SITE, @AL, +p: P.Inlet, +n: Nat, +ep: C.InAt(ins, n, p), +j: Nat, +u: B.Tile, +f: Fw.TileAt(@TS, j, u), +h: Yes(B.points_at(Some{C.port_cell(C.in_x(p), C.in_y(p))}, Lk.at_x(u), Lk.at_y(u)))) -> Seat(tiles, p, j, u):
  seat_go(@A, p, j, u, f, PF.same_nat(4n+C.in_x(p), Lk.at_x(u), Pl.and_l(Nat.is_eq(4n+C.in_x(p), Lk.at_x(u)), Nat.is_eq(4n+C.in_y(p), Lk.at_y(u)), h)), PF.same_nat(4n+C.in_y(p), Lk.at_y(u), Pl.and_r(Nat.is_eq(4n+C.in_x(p), Lk.at_x(u)), Nat.is_eq(4n+C.in_y(p), Lk.at_y(u)), h)),
    C.in_port(ins, n, tiles, B.bounds(tiles), p, ep, inlets_ok_of(tiles, ins, os, al)))

def both_r(-a: Data, -b: Data, h: M.Both(a, b)) -> b:
  (x, y) = h
  y

# What the outside bridge hands to is the block at its inlet.
def seat_of(@SITE, @AL, +p: P.Inlet, +n: Nat, +ep: C.InAt(ins, n, p), +b: B.Block, +j: Nat, +u: B.Tile, +f: Fw.TileAt(@TS, j, u), w: Tr.Sent(@QF, @TS, j)) -> Seat(tiles, p, j, u):
  (+d, e) = w
  seat_at(@A, al, p, n, ep, j, u, f, (%out_to(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), b, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}) : Yes(B.points_at(_, Lk.at_x(u), Lk.at_y(u)))
    both_r(Li.Lined(Lk.at_x(@QF), Lk.at_y(@QF), Lk.at_x(u), Lk.at_y(u), d), Yes(B.points_at(Lk.to_of(@QF), Lk.at_x(u), Lk.at_y(u))), Lk.linked(@TS, @QF, j, u, d, f, e))))
'''
IOK='''def inlets_ok_of(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +al: C.All(tiles, ins, os)) -> Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))):
  C.world_ins(tiles, ins, os, C.world(tiles, ins, os, al))

'''
o=o.replace("def seat_at(",IOK+"def seat_at(",1)
def ab(g,b): return "Empty.absurd(%s, A.false_true(h))"%g
o=o.replace('NODE\n',cases(lambda b: ab("Yes(Bool.not(B.is_node(B.Node{})))",b) if b=='Node' else '{==}')+'\n')
o=o.replace('LIVE\n',cases(lambda b: ab("Yes(R.live(R.role_of(B.Tile{B.Node{}, x, y, rot, set, to, ls}, ts)))",b) if b=='Node' else ('span_live(B.link_way(ts, B.Tile{B.%s{}, x, y, rot, set, to, ls}))'%b if b in('Bridge','Phase') else '{==}'))+'\n')
o=o.replace('SPN\n',cases(lambda b: ab("Yes(Bool.not(B.is_node(B.Node{})))",b) if b=='Node' else '{==}')+'\n')
o=o.replace('SIZE\n',cases(lambda b:'{==}')+'\n').replace('@QF',QF).replace('@AL',AL)
if __name__=='__main__': open('/home/user/mindustry-wiki/model/SizesFar.bend','w').write(exp(o))
