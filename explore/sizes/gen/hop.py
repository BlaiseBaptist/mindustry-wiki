M={'@P':'S.base_x(tiles)','@Q':'S.base_y(tiles)','@W':'S.box_w(tiles)','@H':'S.box_h(tiles)','@SS':'S.drawing(tiles)','@FS':'Ce.free_of(tiles)','@TS':'PF.ground(tiles, ins, os)',
'@PK':'Ce.picks(Ce.free_of(tiles), v, PF.ground(tiles, ins, os), S.base_x(tiles), S.base_y(tiles))','@RS':'Ce.board_of(tiles, PF.ground(tiles, ins, os), v)','@US':'B.shift(tiles)',
'@SITE':'+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +ok: Ok(tiles, ins, os, v)','@A':'tiles, ins, os, v, ok','@OF(':'R.role_of(','@SZ(':'B.size(B.block_of('}
def exp(t):
    for k in sorted(M,key=len,reverse=True): t=t.replace(k,M[k])
    return t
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
import ./SizesKind.bend as K
import ./SizesRole.bend as R
import ./SizesScan.bend as Sc
import ./SizesStep.bend as St
import ./SizesWay.bend as W

# From one block of a print to the next it touches there is a way on the board of its drawing.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# What is known of the print: no two blocks lie on each other, its node is at v, and three facts of its drawing.
def Ok(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell) -> Data:
  M.Both(Yes(B.apart(@TS)), M.Both(Yes(S.node_in(tiles, v)), M.Both(Yes(G.geo(@W, @H)), M.Both(Yes(G.no_three(@FS, @FS)), Yes(K.every_in(@SS, S.cells(@W, @H)))))))

def ok_apart(@SITE) -> Yes(B.apart(@TS)):
  (a, r) = ok
  a

def ok_node(@SITE) -> Yes(S.node_in(tiles, v)):
  (a, r) = ok
  (b, s) = r
  b

def ok_geo(@SITE) -> Yes(G.geo(@W, @H)):
  (a, r) = ok
  (b, s) = r
  (c, t) = s
  c

def ok_three(@SITE) -> Yes(G.no_three(@FS, @FS)):
  (a, r) = ok
  (b, s) = r
  (c, t) = s
  (d, u) = t
  d

def ok_in(@SITE) -> Yes(K.every_in(@SS, S.cells(@W, @H))):
  (a, r) = ok
  (b, s) = r
  (c, t) = s
  (d, u) = t
  u

# ---- Moving both blocks by the same ----

def side(+px: Nat, +py: Nat, +n: Nat, +qx: Nat, +qy: Nat, +m: Nat) -> Maybe<&2, Game.Rot>:
  +ox = Nat.is_lt(px, Nat.add(qx, m)) && Nat.is_lt(qx, Nat.add(px, n))
  +oy = Nat.is_lt(py, Nat.add(qy, m)) && Nat.is_lt(qy, Nat.add(py, n))
  M.toward(oy && Nat.is_eq(qx, Nat.add(px, n)), ox && Nat.is_eq(qy, Nat.add(py, n)), oy && Nat.is_eq(Nat.add(qx, m), px), ox && Nat.is_eq(Nat.add(qy, m), py))

def slide_x(p: Nat, -i: Nat, -py: Nat, -n: Nat, -a: Nat, -qy: Nat, -m: Nat) -> {side(Nat.add(p, i), py, n, Nat.add(p, a), qy, m) == side(i, py, n, a, qy, m) : Maybe<&2, Game.Rot>}:
  match p:
    case 0n:
      {==}
    case 1n+r:
      slide_x(r, i, py, n, a, qy, m)

def slide_y(q: Nat, -px: Nat, -j: Nat, -n: Nat, -qx: Nat, -b: Nat, -m: Nat) -> {side(px, Nat.add(q, j), n, qx, Nat.add(q, b), m) == side(px, j, n, qx, b, m) : Maybe<&2, Game.Rot>}:
  match q:
    case 0n:
      {==}
    case 1n+r:
      slide_y(r, px, j, n, qx, b, m)

def slide_in(p: Nat, -a: Nat, -i: Nat, -n: Nat) -> {M.inside(Nat.add(p, a), Nat.add(p, i), n) == M.inside(a, i, n) : Bool}:
  match p:
    case 0n:
      {==}
    case 1n+r:
      slide_in(r, a, i, n)

# The tile has its lower left cell at c.
def sits(t: B.Tile, +p: Nat, +q: Nat, c: S.Cell) -> Bool:
  match t c:
    case B.Tile{b, x, y, r, s, o, ls} S.Cell{i, j}:
      Nat.is_eq(x, Nat.add(p, i)) && Nat.is_eq(y, Nat.add(q, j))

def touch_same(t: B.Tile, u: B.Tile, +p: Nat, +q: Nat, c: S.Cell, e: S.Cell, +h: Yes(sits(t, p, q, c)), +g: Yes(sits(u, p, q, e))) -> {B.touching(t, u) == K.touch(c, @SZ(t)), e, @SZ(u))) : Maybe<&2, Game.Rot>}:
  match t u c e:
    case B.Tile{+b, +x, +y, r, s, o, ls} B.Tile{+b2, +x2, +y2, r2, s2, o2, ls2} S.Cell{+i, +j} S.Cell{+i2, +j2}:
      +n = {B.size(b) : Nat}
      +m = {B.size(b2) : Nat}
      +a = {PF.same_nat(x, Nat.add(p, i), Pl.and_l(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h)) : {x == Nat.add(p, i) : Nat}}
      +c2 = {PF.same_nat(y, Nat.add(q, j), Pl.and_r(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h)) : {y == Nat.add(q, j) : Nat}}
      +d = {PF.same_nat(x2, Nat.add(p, i2), Pl.and_l(Nat.is_eq(x2, Nat.add(p, i2)), Nat.is_eq(y2, Nat.add(q, j2)), g)) : {x2 == Nat.add(p, i2) : Nat}}
      +f = {PF.same_nat(y2, Nat.add(q, j2), Pl.and_r(Nat.is_eq(x2, Nat.add(p, i2)), Nat.is_eq(y2, Nat.add(q, j2)), g)) : {y2 == Nat.add(q, j2) : Nat}}
      %Equal.sym(Nat, x, Nat.add(p, i), a) : {side(_, y, n, x2, y2, m) == side(i, j, n, i2, j2, m) : Maybe<&2, Game.Rot>}
      %Equal.sym(Nat, y, Nat.add(q, j), c2) : {side(Nat.add(p, i), _, n, x2, y2, m) == side(i, j, n, i2, j2, m) : Maybe<&2, Game.Rot>}
      %Equal.sym(Nat, x2, Nat.add(p, i2), d) : {side(Nat.add(p, i), Nat.add(q, j), n, _, y2, m) == side(i, j, n, i2, j2, m) : Maybe<&2, Game.Rot>}
      %Equal.sym(Nat, y2, Nat.add(q, j2), f) : {side(Nat.add(p, i), Nat.add(q, j), n, Nat.add(p, i2), _, m) == side(i, j, n, i2, j2, m) : Maybe<&2, Game.Rot>}
      Equal.trans(Maybe<&2, Game.Rot>, side(Nat.add(p, i), Nat.add(q, j), n, Nat.add(p, i2), Nat.add(q, j2), m), side(i, Nat.add(q, j), n, i2, Nat.add(q, j2), m), side(i, j, n, i2, j2, m), slide_x(p, i, Nat.add(q, j), n, i2, Nat.add(q, j2), m), slide_y(q, i, j, n, i2, j2, m))

# ---- The cells of a tile ----

def within(c: S.Cell, +n: Nat, u: S.Cell) -> Bool:
  match c u:
    case S.Cell{i, j} S.Cell{a, b}:
      M.inside(a, i, n) && M.inside(b, j, n)

def in0(i: Nat, +n: Nat, +h: Yes(Nat.is_lt(0n, n))) -> Yes(M.inside(i, i, n)):
  Fw.self_in(i, n, h)

def in1(i: Nat, +n: Nat, +h: Yes(Nat.is_lt(1n, n))) -> Yes(M.inside(1n+i, i, n)):
  match i:
    case 0n:
      h
    case 1n+r:
      in1(r, n, h)

def in2(i: Nat, +n: Nat, +h: Yes(Nat.is_lt(2n, n))) -> Yes(M.inside(2n+i, i, n)):
  match i:
    case 0n:
      h
    case 1n+r:
      in2(r, n, h)

def hold(+b: S.Cell, +r: +List<S.Cell>, +u: S.Cell, +c: S.Cell, +n: Nat, +y: Yes(within(c, n, b)), h: Yes(S.has(b <> r, u)), f: Yes(S.has(r, u)) -> Yes(within(c, n, u))) -> Yes(within(c, n, u)):
  S.either(S.same(b, u), S.has(r, u), Yes(within(c, n, u)), h, z => (%S.same_eq(b, u, z) : Yes(within(c, n, _)) y), f)

def none_in(-u: S.Cell, -r: Type, h: Yes(S.has(Nil{}, u))) -> r:
  Empty.absurd(r, A.false_true(h))

def block_in(n: Nat, c: S.Cell, +u: S.Cell, +z: {n == 1n : Nat} | ({n == 2n : Nat} | {n == 3n : Nat}), h: Yes(S.has(G.block(n, c), u))) -> Yes(within(c, n, u)):
  match z:
    case Inl{+e}:
      BLK1
    case Inr{Inl{+e}}:
      BLK2
    case Inr{Inr{+e}}:
      BLK3

def cov_in(t: B.Tile, +p: Nat, +q: Nat, c: S.Cell, u: S.Cell, +h: Yes(sits(t, p, q, c)), +g: Yes(within(c, @SZ(t)), u))) -> Yes(Ce.on_cell(t, p, q, u)):
  match t c u:
    case B.Tile{+b, +x, +y, r, s, o, ls} S.Cell{+i, +j} S.Cell{+k, +l}:
      +n = {B.size(b) : Nat}
      +a = {PF.same_nat(x, Nat.add(p, i), Pl.and_l(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h)) : {x == Nat.add(p, i) : Nat}}
      +d = {PF.same_nat(y, Nat.add(q, j), Pl.and_r(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(y, Nat.add(q, j)), h)) : {y == Nat.add(q, j) : Nat}}
      %Equal.sym(Nat, x, Nat.add(p, i), a) : Yes(M.inside(Nat.add(p, k), _, n) && M.inside(Nat.add(q, l), y, n))
      %Equal.sym(Nat, y, Nat.add(q, j), d) : Yes(M.inside(Nat.add(p, k), Nat.add(p, i), n) && M.inside(Nat.add(q, l), _, n))
      %Equal.sym(Bool, M.inside(Nat.add(p, k), Nat.add(p, i), n), M.inside(k, i, n), slide_in(p, k, i, n)) : Yes(_ && M.inside(Nat.add(q, l), Nat.add(q, j), n))
      %Equal.sym(Bool, M.inside(Nat.add(q, l), Nat.add(q, j), n), M.inside(l, j, n), slide_in(q, l, j, n)) : Yes(M.inside(k, i, n) && _)
      g
'''
cells=[(0,0),(1,0),(0,1),(1,1)]
def blk(n):
    if n==1: cs=[(0,0)]
    elif n==2: cs=[(0,0),(1,0),(0,1),(1,1)]
    else: cs=[(a,b) for b in range(3) for a in range(3)]
    nm=lambda a,k: k if a==0 else f'{a}n+{k}'
    L=[f'S.Cell{{{nm(a,"i")}, {nm(b,"j")}}}' for a,b in cs]
    s='h'
    t='%s'
    out=''
    def rec(k,hyp):
        if k==len(cs): return f'none_in(u, Yes(within(S.Cell{{i, j}}, {n}n, u)), {hyp})'
        a,b=cs[k]
        return f'hold({L[k]}, [{", ".join(L[k+1:])}], u, S.Cell{{i, j}}, {n}n, Pl.and_i(M.inside({nm(a,"i")}, i, {n}n), M.inside({nm(b,"j")}, j, {n}n), in{a}(i, {n}n, {{==}}), in{b}(j, {n}n, {{==}})), {hyp}, z{k} => {rec(k+1,"z%d"%k)})'
    return f'def block_in{n}(c: S.Cell, +u: S.Cell, h: Yes(S.has(G.block({n}n, c), u))) -> Yes(within(c, {n}n, u)):\n  match c:\n    case S.Cell{{+i, +j}}:\n      {rec(0,"h")}\n\n'
i=o.index('def block_in(');j=o.index('def cov_in(')
o=o[:i]+blk(1)+blk(2)+blk(3)+r'''def Size(-n: Nat) -> Type:
  {n == 1n : Nat} | ({n == 2n : Nat} | {n == 3n : Nat})

def block_in(+n: Nat, +c: S.Cell, +u: S.Cell, z: Size(n), h: Yes(S.has(G.block(n, c), u))) -> Yes(within(c, n, u)):
  match z:
    case Inl{+e}:
      %Equal.sym(Nat, n, 1n, e) : Yes(within(c, _, u))
      block_in1(c, u, (%e : Yes(S.has(G.block(_, c), u)) h))
    case Inr{Inl{+e}}:
      %Equal.sym(Nat, n, 2n, e) : Yes(within(c, _, u))
      block_in2(c, u, (%e : Yes(S.has(G.block(_, c), u)) h))
    case Inr{Inr{+e}}:
      %Equal.sym(Nat, n, 3n, e) : Yes(within(c, _, u))
      block_in3(c, u, (%e : Yes(S.has(G.block(_, c), u)) h))

'''+o[j:]
o+=r'''
# ---- A tile that is no smelter and no node stands on free cells, in its role ----

def free_eq(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, -a: Nat, -b: Nat, -k: Nat, -l: Nat, x: {a == k : Nat}, y: {b == l : Nat}, f: Yes(S.free(w, h, ss, v, S.Cell{a, b}))) -> Yes(S.free(w, h, ss, v, S.Cell{k, l})):
  %x : Yes(S.free(w, h, ss, v, S.Cell{_, l}))
  %y : Yes(S.free(w, h, ss, v, S.Cell{a, _}))
  f

def free_go(@SITE, +k: Nat, +l: Nat, h: Fw.Stand(tiles, v, Nat.add(@P, k), Nat.add(@Q, l))) -> Yes(S.free(@W, @H, @SS, v, S.Cell{k, l})):
  (+a, h1) = h
  (+b, h2) = h1
  (x, h3) = h2
  (y, f) = h3
  free_eq(@W, @H, @SS, v, a, b, k, l, Equal.sym(Nat, k, a, Fw.off_base(@P, k, a, A.is_eq_of_eq(Nat.add(@P, k), Nat.add(@P, a), x))), Equal.sym(Nat, l, b, Fw.off_base(@Q, l, b, A.is_eq_of_eq(Nat.add(@Q, l), Nat.add(@Q, b), y))), f)

def free_at(@SITE, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +s: Yes(Bool.not(PF.sm(t))), +o: Yes(Bool.not(PF.nd(t))), u: S.Cell, +c: Yes(Ce.on_cell(t, @P, @Q, u))) -> Yes(S.free(@W, @H, @SS, v, u)):
  match u:
    case S.Cell{+i, +j}:
      free_go(@A, i, j, Fw.stand(tiles, PF.apart_pre(@US, PF.outer(ins, os, @US), ok_apart(@A)), v, ok_node(@A), k, t, e, s, o, Nat.add(@P, i), Nat.add(@Q, j), c))

def free_has(@SITE, +u: S.Cell, +f: Yes(S.free(@W, @H, @SS, v, u))) -> Yes(S.has(@FS, u)):
  Ce.free_in(@W, @H, @SS, v, u, f)

def find_cell(+ts: +List<B.Tile>, +p: Nat, +q: Nat, +k: Nat, +t: B.Tile, u: S.Cell, +e: Fw.TileAt(ts, k, t), +c: Yes(Ce.on_cell(t, p, q, u)), +a: Yes(B.apart(ts))) -> {Ce.spot_at(ts, p, q, u) == Some{B.Spot{Nat.add(k, 0n), t}} : Maybe<&2, B.Spot>}:
  match u:
    case S.Cell{+i, +j}:
      Ce.find_it(ts, k, 0n, t, Nat.add(p, i), Nat.add(q, j), e, c, a)

def same_turn(+a: S.Cell, +b: S.Cell, +h: Yes(S.same(a, b))) -> Yes(S.same(b, a)):
  %S.same_eq(a, b, h) : Yes(S.same(_, a))
  Fl.same_self(a)

def role_at(@SITE, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +s: Yes(Bool.not(PF.sm(t))), +o: Yes(Bool.not(PF.nd(t))), +u: S.Cell, +c: Yes(Ce.on_cell(t, @P, @Q, u))) -> {K.role_in(@PK, u) == @OF(t, @TS) : K.Role}:
  +ts = {@TS : +List<B.Tile>}
  +f = {free_at(@A, k, t, e, s, o, u, c) : Yes(S.free(@W, @H, @SS, v, u))}
  +n = {Bool.not(S.taken(@SS, u)) && Bool.not(S.same(v, u)) : Bool}
  +g = {Pl.and_r(Bool.not(S.taken(@SS, u)), Bool.not(S.same(v, u)), Pl.and_r(S.in_box(@W, @H, u), n, f)) : Yes(Bool.not(S.same(v, u)))}
  +m = {Ce.spot_at(ts, @P, @Q, u) : Maybe<&2, B.Spot>}
  Equal.trans(K.Role, K.role_in(@PK, u), Ce.pick_at(v, ts, @P, @Q, u), @OF(t, ts), Ce.role_pick(@FS, v, ts, @P, @Q, u, free_has(@A, u, f)),
    Equal.trans(K.Role, Ce.pick_at(v, ts, @P, @Q, u), Ce.seen_role(m, ts), @OF(t, ts), St.pick_false(S.same(u, v), K.Idle{}, z => Ce.seen_role(m, ts), Pl.refute(S.same(u, v), y => W.not_two(S.same(v, u), same_turn(u, v, y), g))),
      Equal.trans(K.Role, Ce.seen_role(m, ts), R.free_role(@OF(t, ts)), @OF(t, ts), Equal.cong(Maybe<&2, B.Spot>, K.Role, z => Ce.seen_role(z, ts), m, Some{B.Spot{Nat.add(k, 0n), t}}, find_cell(ts, @P, @Q, k, t, u, Fw.up_tile(tiles, ins, os, k, t, e), c, ok_apart(@A))), R.free_same(t, ts, s, o))))

# ---- Its lower left cell ----

def Rep(+tiles: +List<B.Tile>, +t: B.Tile, +c: S.Cell) -> Data:
  M.Both(Yes(sits(t, @P, @Q, c)), Yes((PF.sm(t) && S.has(@SS, c)) || (Bool.not(PF.sm(t)) && Bool.not(PF.nd(t)))))

def At(+tiles: +List<B.Tile>, +t: B.Tile) -> Type:
  &c:S.Cell -> Rep(tiles, t, c)

def sit_sm(t: B.Tile, +p: Nat, +q: Nat, c: S.Cell, h: Yes(S.corner(t, p, q, c))) -> Yes(sits(t, p, q, c)):
  match t c:
    case B.Tile{+b, +x, +y, r, s, o, ls} S.Cell{+i, +j}:
      Pl.and_r(PF.smelts(b), Nat.is_eq(x, Nat.add(p, i)) && Nat.is_eq(y, Nat.add(q, j)), h)

def rep_sm(+tiles: +List<B.Tile>, +t: B.Tile, +s: Yes(PF.sm(t)), h: Fw.Cornered(@SS, t, @P, @Q)) -> At(tiles, t):
  (+c, a) = h
  (y, z) = a
  (c, (sit_sm(t, @P, @Q, c, z), PF.or_l(PF.sm(t) && S.has(@SS, c), Bool.not(PF.sm(t)) && Bool.not(PF.nd(t)), Pl.and_i(PF.sm(t), S.has(@SS, c), s, y))))

def rep_go(+tiles: +List<B.Tile>, +v: S.Cell, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +n: Yes(Bool.not(PF.smelts(b)) && Bool.not(B.is_node(b))), h: Fw.Stand(tiles, v, x, y)) -> At(tiles, B.Tile{b, x, y, r, i, to, ls}):
  (+a, h1) = h
  (+c, h2) = h1
  (p, h3) = h2
  (q, f) = h3
  (S.Cell{a, c}, (Pl.and_i(Nat.is_eq(x, Nat.add(@P, a)), Nat.is_eq(y, Nat.add(@Q, c)), A.is_eq_of_eq(x, Nat.add(@P, a), p), A.is_eq_of_eq(y, Nat.add(@Q, c), q)), PF.or_r(PF.smelts(b) && S.has(@SS, S.Cell{a, c}), Bool.not(PF.smelts(b)) && Bool.not(B.is_node(b)), n)))

def size_some(b: B.Block) -> Yes(Nat.is_lt(0n, B.size(b))):
  match b:
SIZES
def rep_other(@SITE, +k: Nat, t: B.Tile, +e: Fw.TileAt(@US, k, t), +s: Yes(Bool.not(PF.sm(t))), +o: Yes(Bool.not(PF.nd(t)))) -> At(tiles, t):
  match t:
    case B.Tile{+b, +x, +y, +r, +i, +to, +ls}:
      rep_go(tiles, v, b, x, y, r, i, to, ls, Pl.and_i(Bool.not(PF.smelts(b)), Bool.not(B.is_node(b)), s, o), Fw.stand(tiles, PF.apart_pre(@US, PF.outer(ins, os, @US), ok_apart(@A)), v, ok_node(@A), k, B.Tile{b, x, y, r, i, to, ls}, e, s, o, x, y,
        Pl.and_i(M.inside(x, x, B.size(b)), M.inside(y, y, B.size(b)), Fw.self_in(x, B.size(b), size_some(b)), Fw.self_in(y, B.size(b), size_some(b)))))

def rep_of(@SITE, +k: Nat, +t: B.Tile, +e: Fw.TileAt(@US, k, t), +o: Yes(Bool.not(PF.nd(t)))) -> At(tiles, t):
  Ce.two_ways(Yes(PF.sm(t)), Yes(Bool.not(PF.sm(t))), At(tiles, t), Pl.decide(PF.sm(t)), +y => rep_sm(tiles, t, y, Fw.drawn_tile(tiles, k, t, e, y)), +y => rep_other(@A, k, t, e, y, o))
'''
BL='Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void'.split()
o=o.replace('SIZES\n',''.join(f'    case B.{b}{{}}:\n      {{==}}\n' for b in BL)+'\n')
open('/home/user/mindustry-wiki/model/SizesHop.bend','w').write(exp(o))
