import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Machine.bend as M
import ./PasteAny.bend as An
import ./PasteCount.bend as Co
import ./PasteFar.bend as Fa
import ./PasteGame.bend as G
import ./PasteLight.bend as Li
import ./PasteNode.bend as No
import ./PastePower.bend as Po
import ./PasteRows.bend as Ro
import ./PasteStar.bend as St
import ./PasteStep.bend as S
import ./PasteAuto.bend as Au

# The node of a one-node print is finished. `node_auto`: it looks for links by
# itself. `node_file`: it applies the file's links ks, which lead to ls; those
# that stand are linked afterwards.

def and3(+a: Bool, +b: Bool, +c: Bool, +x: Bool, +h: M.Yes(a && (b && (c && x)))) -> M.Yes(a && (b && c)):
  +h2 = {M.right(a, b && (c && x), h) : M.Yes(b && (c && x))}
  Po.both(a, b && c, M.left(a, b && (c && x), h), Po.both(b, c, M.left(b, c && x, h2), M.left(c, x, M.right(b, c && x, h2))))

def reach_node(node: Bool, +pa: B.Tile, +q: B.Tile, +e: {node == True{} : Bool}, h: M.Yes(G.reach_from(node, pa, q))) -> M.Yes(B.laser(pa, q)):
  match node:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.Yes(B.laser(pa, q)), A.false_true(e))

# What the node links itself to is on its list of possible links.
def able_of(+ts: +List<B.Tile>, +th: +List<Bool>, +a: Nat, +j: Nat, +rs: +List<B.Row>, +v: M.Yes(Li.even(ts, th)), +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}, +ln: M.Yes(S.lone(ts, 0n, a)),
  +l: M.Yes(G.links_to(G.so_far(ts, th), rs, a, G.at(ts, a), j, G.at(G.so_far(ts, th), j)))) -> M.Yes(Co.able(ts, a, j)):
  +ps = G.so_far(ts, th)
  +pa = G.at(ts, a)
  +q = G.at(ps, j)
  +t = G.at(ts, j)
  +x = Bool.not(B.is_side(B.touching(pa, q))) && (G.free(pa, rs, a) && (G.free(q, rs, j) && Bool.not(G.joined(ps, rs, j, a))))
  +c1 = Bool.not(Nat.is_eq(a, j))
  +c2 = B.has_power(B.block_of(q))
  +c3 = G.reaches(pa, q)
  +h = {and3(c1, c2, c3, x, l) : M.Yes(c1 && (c2 && c3))}
  +h1 = {M.left(c1, c2 && c3, h) : M.Yes(c1)}
  +h2 = {M.left(c2, c3, M.right(c1, c2 && c3, h)) : M.Yes(c2)}
  +h3 = {reach_node(G.is_node_tile(pa), pa, q, na, M.right(c2, c3, M.right(c1, c2 && c3, h))) : M.Yes(B.laser(pa, q))}
  +tj = {Ro.apply(c2, B.bool_at(th, j), S.power_there(ts, th, j, v), h2) : M.Yes(B.bool_at(th, j))}
  +same = {S.stands_at(ts, th, j, v, tj) : {q == t : B.Tile}}
  +p2 = {(%same : M.Yes(B.has_power(B.block_of(_)))
    h2) : M.Yes(B.has_power(B.block_of(t)))}
  +p3 = {(%same : M.Yes(B.laser(pa, _))
    h3) : M.Yes(B.laser(pa, t))}
  +nn = Bool.not(B.is_node(B.block_of(t)))
  +p4 = {(%Equal.sym(Bool, G.is_node_tile(t), False{}, Fa.contra(G.is_node_tile(t), Nat.is_eq(j, a), S.lone_at(ts, a, j, ln), H.eq_turn(a, j, h1))) : M.Yes(Bool.not(_))
    {==}) : M.Yes(nn)}
  Po.both(Nat.is_lt(j, B.tlen(ts)), c1 && (B.has_power(B.block_of(t)) && (B.laser(pa, t) && nn)), Ro.apply(B.has_power(B.block_of(t)), Nat.is_lt(j, B.tlen(ts)), S.power_lt(ts, j), p2),
    Po.both(c1, B.has_power(B.block_of(t)) && (B.laser(pa, t) && nn), h1, Po.both(B.has_power(B.block_of(t)), B.laser(pa, t) && nn, p2, Po.both(B.laser(pa, t), nn, p3, p4))))

# Not a itself.
def able_other(+ts: +List<B.Tile>, +a: Nat, +j: Nat, +h: M.Yes(Co.able(ts, a, j))) -> {Nat.is_eq(j, a) == False{} : Bool}:
  +q = G.at(ts, j)
  +x = B.has_power(B.block_of(q)) && (B.laser(G.at(ts, a), q) && Bool.not(B.is_node(B.block_of(q))))
  Ro.not_false(Nat.is_eq(j, a), H.eq_turn(a, j, M.left(Bool.not(Nat.is_eq(a, j)), x, M.right(Nat.is_lt(j, B.tlen(ts)), Bool.not(Nat.is_eq(a, j)) && x, h))))

# The end of the node's step: the star of an allowed list with all of old.
def Kept(+rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +old: +List<Nat>) -> Data:
  Sigma<&2, &2, +List<Nat>, ys => M.Both({rs == St.star(B.tlen(ts), a, ys) : +List<B.Row>}, M.Yes(An.each(ys, ts, a, Nil{}) && Po.has_all(old, ys)))>

def kept_to(-rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +xs: +List<Nat>, +zs: +List<Nat>, +h: M.Yes(Po.has_all(xs, zs)), k: Kept(rs, ts, a, zs)) -> Kept(rs, ts, a, xs):
  (+ys, two) = k
  (+e, +y) = two
  (ys, (e, Po.both(An.each(ys, ts, a, Nil{}), Po.has_all(xs, ys), M.left(An.each(ys, ts, a, Nil{}), Po.has_all(zs, ys), y),
    Au.all_then(xs, zs, ys, h, M.right(An.each(ys, ts, a, Nil{}), Po.has_all(zs, ys), y)))))

def node_one(l: Bool, +j: Nat, +r: +List<Nat>, +ts: +List<B.Tile>, +th: +List<Bool>, +a: Nat, +xs: +List<Nat>, +la: M.Yes(Nat.is_lt(a, B.tlen(ts))),
  +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +ex: M.Yes(An.each(xs, ts, a, Nil{})), +ok: M.Yes(Po.imp(l, Co.able(ts, a, j))),
  ih: @+zs:+List<Nat> -> @+ez:M.Yes(An.each(zs, ts, a, Nil{})) -> Kept(G.auto(r, G.so_far(ts, th), St.star(B.tlen(ts), a, zs), a, G.at(ts, a)), ts, a, zs)) ->
    Kept(G.auto(r, G.so_far(ts, th), G.link_if(l, St.star(B.tlen(ts), a, xs), a, j), a, G.at(ts, a)), ts, a, xs):
  match l:
    case True{}:
      +n = B.tlen(ts)
      +zs = B.with(xs, j)
      %Equal.sym(+List<B.Row>, B.link(St.star(n, a, xs), a, j), St.star(n, a, zs), St.link_out(n, a, j, xs, la, Co.able_lt(ts, a, j, ok), able_other(ts, a, j, ok))) :
        Kept(G.auto(r, G.so_far(ts, th), _, a, G.at(ts, a)), ts, a, xs)
      kept_to(G.auto(r, G.so_far(ts, th), St.star(n, a, zs), a, G.at(ts, a)), ts, a, xs, zs, Co.with_all(xs, j), ih(zs, Co.with_each(xs, ts, a, j, ex, ok, Co.few(xs, ts, a, ex, t))))
    case False{}:
      ih(xs, ex)

def able_if(l: Bool, -b: Bool, f: @+h:M.Yes(l) -> M.Yes(b)) -> M.Yes(Po.imp(l, b)):
  match l:
    case True{}:
      f({==})
    case False{}:
      {==}

law node_auto:
  for js: +List<Nat>
  for +ts: +List<B.Tile>
  for +th: +List<Bool>
  for +a: Nat
  for +xs: +List<Nat>
  for +v: M.Yes(Li.even(ts, th))
  for +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}
  for +la: M.Yes(Nat.is_lt(a, B.tlen(ts)))
  for +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n))
  for +ln: M.Yes(S.lone(ts, 0n, a))
  for +ex: M.Yes(An.each(xs, ts, a, Nil{}))
  Kept(G.auto(js, G.so_far(ts, th), St.star(B.tlen(ts), a, xs), a, G.at(ts, a)), ts, a, xs)

def node_auto(js, ts, th, a, xs, v, na, la, t, ln, ex):
  match js:
    case Nil{}:
      (xs, ({==}, Po.both(An.each(xs, ts, a, Nil{}), Po.has_all(xs, xs), ex, No.all_self(xs))))
    case Con{+j, +r}:
      +ps = G.so_far(ts, th)
      +rs = St.star(B.tlen(ts), a, xs)
      +l = G.links_to(ps, rs, a, G.at(ts, a), j, G.at(ps, j))
      node_one(l, j, r, ts, th, a, xs, la, t, ex, able_if(l, Co.able(ts, a, j), +h => able_of(ts, th, a, j, rs, v, na, ln, h)), +zs => +ez => node_auto(r, ts, th, a, zs, v, na, la, t, ln, ez))

# ---- The file's links ----

# Link by link, ks leads to ls: other buildings that the node can be linked to.
def files(ks: +List<Game.Link>, ls: +List<Nat>, +ts: +List<B.Tile>, +a: Nat) -> Bool:
  match ks ls:
    case Nil{} Nil{}:
      True{}
    case Con{Game.Link{+x, +y}, kr} Con{+j, +lr}:
      (Fa.hits(ts, 0n, x, y, j) && (Co.able(ts, a, j) && Bool.not(B.has_nat(lr, j)))) && files(kr, lr, ts, a)
    case _ _:
      False{}

def away(ls: +List<Nat>, +xs: +List<Nat>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{+j, r}:
      Bool.not(B.has_nat(xs, j)) && away(r, xs)

def up_go(o: Bool, j: Nat, r: +List<Nat>) -> +List<Nat>:
  match o:
    case True{}:
      j <> r
    case False{}:
      r

# Those of ls that stand.
def up(ls: +List<Nat>, +th: +List<Bool>) -> +List<Nat>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{+j, r}:
      up_go(B.bool_at(th, j), j, up(r, th))

def away_with(ls: +List<Nat>, +xs: +List<Nat>, +j: Nat, +h: M.Yes(away(ls, xs)), +n: M.Yes(Bool.not(B.has_nat(ls, j)))) -> M.Yes(away(ls, B.with(xs, j))):
  match ls:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      Po.both(Bool.not(B.has_nat(B.with(xs, j), i)), away(r, B.with(xs, j)),
        Ro.with_off(xs, j, i, M.left(Bool.not(B.has_nat(xs, i)), away(r, xs), h), H.eq_turn(i, j, Ro.not_l(Nat.is_eq(i, j), B.has_nat(r, j), n))),
        away_with(r, xs, j, M.right(Bool.not(B.has_nat(xs, i)), away(r, xs), h), Ro.not_r(Nat.is_eq(i, j), B.has_nat(r, j), n)))

def Filed(+rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +old: +List<Nat>, +more: +List<Nat>) -> Data:
  Sigma<&2, &2, +List<Nat>, ys => M.Both({rs == St.star(B.tlen(ts), a, ys) : +List<B.Row>}, M.Yes(An.each(ys, ts, a, Nil{}) && (Po.has_all(old, ys) && Po.has_all(more, ys))))>

def filed_to(-rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +xs: +List<Nat>, +j: Nat, +more: +List<Nat>, k: Filed(rs, ts, a, B.with(xs, j), more)) -> Filed(rs, ts, a, xs, j <> more):
  (+ys, two) = k
  (+e, +y) = two
  +c = An.each(ys, ts, a, Nil{})
  +d = Po.has_all(B.with(xs, j), ys)
  +m = Po.has_all(more, ys)
  +dm = {M.right(c, d && m, y) : M.Yes(d && m)}
  +hd = {M.left(d, m, dm) : M.Yes(d)}
  (ys, (e, Po.both(c, Po.has_all(xs, ys) && Po.has_all(j <> more, ys), M.left(c, d && m, y), Po.both(Po.has_all(xs, ys), Po.has_all(j <> more, ys), Au.all_then(xs, B.with(xs, j), ys, Co.with_all(xs, j), hd),
    Po.both(B.has_nat(ys, j), m, Ro.apply(B.has_nat(B.with(xs, j), j), B.has_nat(ys, j), Po.has_in(B.with(xs, j), ys, j, hd), Ro.with_last(xs, j)), M.right(d, m, dm))))))

def stay_case(u: Bool, k: Bool, -rs: +List<B.Row>, -a: Nat, -b: Nat, +n: {u == False{} : Bool}, +y: {k == False{} : Bool}) -> {B.toggle_go(u, k, rs, a, b) == rs : +List<B.Row>}:
  match u k:
    case True{} _:
      Empty.absurd({B.unlink(rs, a, b) == rs : +List<B.Row>}, A.true_false(n))
    case False{} True{}:
      Empty.absurd({B.link(rs, a, b) == rs : +List<B.Row>}, A.true_false(y))
    case False{} False{}:
      {==}

def ghost_stays(t: B.Tile, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +x: Nat, +y: Nat, +j: Nat, +off: {B.has_nat(B.row_at(rs, a), j) == False{} : Bool}) ->
    {B.relink(Some{B.Spot{j, G.ghost(False{}, t)}}, rs, a, pa, x, y) == rs : +List<B.Row>}:
  match t:
    case B.Tile{b, +tx, +ty, rot, item, to, links}:
      +g = {B.Tile{B.Void{}, tx, ty, rot, None{}, None{}, Nil{}} : B.Tile}
      stay_case(B.own_tile(g, x, y) && B.has_nat(B.row_at(rs, a), j), Bool.not(Nat.is_eq(a, j)) && False{}, rs, a, j, No.and_no(B.own_tile(g, x, y), B.has_nat(B.row_at(rs, a), j), off), No.and_no(Bool.not(Nat.is_eq(a, j)), False{}, {==}))

def tile_links(+ts: +List<B.Tile>, +a: Nat, +j: Nat, +rs: +List<B.Row>, +x: Nat, +y: Nat, +ab: M.Yes(Co.able(ts, a, j)), +off: {B.has_nat(B.row_at(rs, a), j) == False{} : Bool}, +room: M.Yes(Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n))) ->
    {B.relink(Some{B.Spot{j, G.at(ts, j)}}, rs, a, G.at(ts, a), x, y) == B.link(rs, a, j) : +List<B.Row>}:
  +q = G.at(ts, j)
  +pa = G.at(ts, a)
  +c2 = Bool.not(Nat.is_eq(a, j))
  +c3 = B.has_power(B.block_of(q))
  +c4 = B.laser(pa, q)
  +c5 = Bool.not(B.is_node(B.block_of(q)))
  +far = B.is_node(B.block_of(q)) && B.laser(q, pa)
  +slot = Nat.is_lt(B.rlen(B.row_at(rs, j)), 10n) || B.has_nat(B.row_at(rs, j), a)
  +full = Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n)
  +r1 = {M.right(Nat.is_lt(j, B.tlen(ts)), c2 && (c3 && (c4 && c5)), ab) : M.Yes(c2 && (c3 && (c4 && c5)))}
  +r2 = {M.right(c2, c3 && (c4 && c5), r1) : M.Yes(c3 && (c4 && c5))}
  +r3 = {M.right(c3, c4 && c5, r2) : M.Yes(c4 && c5)}
  No.link_case(B.own_tile(q, x, y) && B.has_nat(B.row_at(rs, a), j), c2 && (c3 && ((c4 || far) && ((c5 || slot) && full))), rs, a, j, No.and_no(B.own_tile(q, x, y), B.has_nat(B.row_at(rs, a), j), off),
    Po.both(c2, c3 && ((c4 || far) && ((c5 || slot) && full)), M.left(c2, c3 && (c4 && c5), r1), Po.both(c3, (c4 || far) && ((c5 || slot) && full), M.left(c3, c4 && c5, r2),
      Po.both(c4 || far, (c5 || slot) && full, No.or_l(c4, far, M.left(c4, c5, r3)), Po.both(c5 || slot, full, No.or_l(c5, slot, M.right(c4, c5, r3)), room)))))

def file_one(o: Bool, +j: Nat, +kr: +List<Game.Link>, +more: +List<Nat>, +x: Nat, +y: Nat, +ts: +List<B.Tile>, +ps: +List<B.Tile>, +a: Nat, +xs: +List<Nat>, +la: M.Yes(Nat.is_lt(a, B.tlen(ts))),
  +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +ex: M.Yes(An.each(xs, ts, a, Nil{})), +ab: M.Yes(Co.able(ts, a, j)), +new: M.Yes(Bool.not(B.has_nat(xs, j))), +lr: +List<Nat>, +aw: M.Yes(away(lr, xs)), +nj: M.Yes(Bool.not(B.has_nat(lr, j))),
  ih: @+zs:+List<Nat> -> @+ez:M.Yes(An.each(zs, ts, a, Nil{})) -> @+az:M.Yes(away(lr, zs)) -> Filed(B.node_links(kr, ps, St.star(B.tlen(ts), a, zs), a, G.at(ts, a)), ts, a, zs, more)) ->
    Filed(B.node_links(kr, ps, B.relink(Some{B.Spot{j, G.ghost(o, G.at(ts, j))}}, St.star(B.tlen(ts), a, xs), a, G.at(ts, a), x, y), a, G.at(ts, a)), ts, a, xs, up_go(o, j, more)):
  match o:
    case True{}:
      +n = B.tlen(ts)
      +pa = G.at(ts, a)
      +rs = St.star(n, a, xs)
      +zs = B.with(xs, j)
      +row = {St.own_row(n, a, xs, xs, la) : {B.row_at(rs, a) == xs : +List<Nat>}}
      %Equal.sym(+List<B.Row>, B.relink(Some{B.Spot{j, G.at(ts, j)}}, rs, a, pa, x, y), B.link(rs, a, j), tile_links(ts, a, j, rs, x, y, ab,
        (%Equal.sym(+List<Nat>, B.row_at(rs, a), xs, row) : {B.has_nat(_, j) == False{} : Bool}
         Ro.not_false(B.has_nat(xs, j), new)),
        (%Equal.sym(+List<Nat>, B.row_at(rs, a), xs, row) : M.Yes(Nat.is_lt(B.rlen(_), 10n))
         Co.few(xs, ts, a, ex, t)))) : Filed(B.node_links(kr, ps, _, a, pa), ts, a, xs, j <> more)
      %Equal.sym(+List<B.Row>, B.link(rs, a, j), St.star(n, a, zs), St.link_out(n, a, j, xs, la, Co.able_lt(ts, a, j, ab), able_other(ts, a, j, ab))) : Filed(B.node_links(kr, ps, _, a, pa), ts, a, xs, j <> more)
      filed_to(B.node_links(kr, ps, St.star(n, a, zs), a, pa), ts, a, xs, j, more, ih(zs, Co.with_each(xs, ts, a, j, ex, ab, Co.few(xs, ts, a, ex, t)), away_with(lr, xs, j, aw, nj)))
    case False{}:
      +n = B.tlen(ts)
      +pa = G.at(ts, a)
      +rs = St.star(n, a, xs)
      %Equal.sym(+List<B.Row>, B.relink(Some{B.Spot{j, G.ghost(False{}, G.at(ts, j))}}, rs, a, pa, x, y), rs, ghost_stays(G.at(ts, j), rs, a, pa, x, y, j,
        (%Equal.sym(+List<Nat>, B.row_at(rs, a), xs, St.own_row(n, a, xs, xs, la)) : {B.has_nat(_, j) == False{} : Bool}
         Ro.not_false(B.has_nat(xs, j), new)))) : Filed(B.node_links(kr, ps, _, a, pa), ts, a, xs, more)
      ih(xs, ex, aw)

def files_none(k: Game.Link, r: +List<Game.Link>, +ts: +List<B.Tile>, +a: Nat, h: M.Yes(files(k <> r, Nil{}, ts, a))) -> M.Yes(False{}):
  match k:
    case Game.Link{x, y}:
      h

law node_file:
  for ks: +List<Game.Link>
  for ls: +List<Nat>
  for +ts: +List<B.Tile>
  for +th: +List<Bool>
  for +a: Nat
  for +xs: +List<Nat>
  for +v: M.Yes(Li.even(ts, th))
  for +la: M.Yes(Nat.is_lt(a, B.tlen(ts)))
  for +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n))
  for +ex: M.Yes(An.each(xs, ts, a, Nil{}))
  for +aw: M.Yes(away(ls, xs))
  for +f: M.Yes(files(ks, ls, ts, a))
  Filed(B.node_links(ks, G.so_far(ts, th), St.star(B.tlen(ts), a, xs), a, G.at(ts, a)), ts, a, xs, up(ls, th))

def node_file(ks, ls, ts, th, a, xs, v, la, t, ex, aw, f):
  match ks ls:
    case Nil{} Nil{}:
      (xs, ({==}, Po.both(An.each(xs, ts, a, Nil{}), Po.has_all(xs, xs) && True{}, ex, Po.both(Po.has_all(xs, xs), True{}, No.all_self(xs), {==}))))
    case Nil{} Con{j, r}:
      Empty.absurd(Filed(St.star(B.tlen(ts), a, xs), ts, a, xs, up(j <> r, th)), M.clash(f))
    case Con{k, r} Nil{}:
      Empty.absurd(Filed(B.node_links(k <> r, G.so_far(ts, th), St.star(B.tlen(ts), a, xs), a, G.at(ts, a)), ts, a, xs, Nil{}), M.clash(files_none(k, r, ts, a, f)))
    case Con{Game.Link{+x, +y}, +kr} Con{+j, +lr}:
      +ps = G.so_far(ts, th)
      +rs = St.star(B.tlen(ts), a, xs)
      +pa = G.at(ts, a)
      +o = B.bool_at(th, j)
      +c1 = Fa.hits(ts, 0n, x, y, j)
      +c2 = Co.able(ts, a, j)
      +c3 = Bool.not(B.has_nat(lr, j))
      +g = files(kr, lr, ts, a)
      +h = {M.left(c1 && (c2 && c3), g, f) : M.Yes(c1 && (c2 && c3))}
      +h23 = {M.right(c1, c2 && c3, h) : M.Yes(c2 && c3)}
      +new = Bool.not(B.has_nat(xs, j))
      +found = {(%Fa.ghosts(ts, th, j, v) : {B.find(ps, 0n, x, y) == Some{B.Spot{j, _}} : Maybe<&2, B.Spot>}
        %A.add_zero(j) : {B.find(ps, 0n, x, y) == Some{B.Spot{_, G.at(ps, j)}} : Maybe<&2, B.Spot>}
        Fa.finds(ts, th, 0n, x, y, j, v, M.left(c1, c2 && c3, h))) : {B.find(ps, 0n, x, y) == Some{B.Spot{j, G.ghost(o, G.at(ts, j))}} : Maybe<&2, B.Spot>}}
      %Equal.sym(Maybe<&2, B.Spot>, B.find(ps, 0n, x, y), Some{B.Spot{j, G.ghost(o, G.at(ts, j))}}, found) : Filed(B.node_links(kr, ps, B.relink(_, rs, a, pa, x, y), a, pa), ts, a, xs, up_go(o, j, up(lr, th)))
      file_one(o, j, kr, up(lr, th), x, y, ts, ps, a, xs, la, t, ex, M.left(c2, c3, h23), M.left(new, away(lr, xs), aw), lr, M.right(new, away(lr, xs), aw), M.right(c2, c3, h23),
        +zs => +ez => +az => node_file(kr, lr, ts, th, a, zs, v, la, t, ez, az, M.right(c1 && (c2 && c3), g, f)))
