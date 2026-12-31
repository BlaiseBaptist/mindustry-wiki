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

# A print ts with one node a, of which the buildings th stand. The links are the
# star of xs. What one more building does when it is finished:
#
# - user_step: a power user u links itself to the node or was joined with it.
# - node_auto: the node links itself; the links stay an allowed list.
# - node_file: the node applies the file's links.

# ---- Reading a tile by number ----

def lone(qs: +List<B.Tile>, +k: Nat, +a: Nat) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(Po.imp(G.is_node_tile(t), Nat.is_eq(k, a)), lone(r, 1n+k, a))

def lone_go(qs: +List<B.Tile>, +k: Nat, +a: Nat, i: Nat, +h: M.Yes(lone(qs, k, a))) -> M.Yes(Po.imp(G.is_node_tile(G.at(qs, i)), Nat.is_eq(Nat.add(i, k), a))):
  match qs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{+t, +r} 0n:
      M.left(Po.imp(G.is_node_tile(t), Nat.is_eq(k, a)), lone(r, 1n+k, a), h)
    case Con{+t, +r} 1n++j:
      %A.add_succ(j, k) : M.Yes(Po.imp(G.is_node_tile(G.at(r, j)), Nat.is_eq(_, a)))
      lone_go(r, 1n+k, a, j, M.right(Po.imp(G.is_node_tile(t), Nat.is_eq(k, a)), lone(r, 1n+k, a), h))

def lone_at(+ts: +List<B.Tile>, +a: Nat, +i: Nat, +h: M.Yes(lone(ts, 0n, a))) -> M.Yes(Po.imp(G.is_node_tile(G.at(ts, i)), Nat.is_eq(i, a))):
  %A.add_zero(i) : M.Yes(Po.imp(G.is_node_tile(G.at(ts, i)), Nat.is_eq(_, a)))
  lone_go(ts, 0n, a, i, h)

def power_lt(ts: +List<B.Tile>, i: Nat) -> M.Yes(Po.imp(B.has_power(B.block_of(G.at(ts, i))), Nat.is_lt(i, B.tlen(ts)))):
  match ts i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{t, r} 0n:
      St.yes_imp(B.has_power(B.block_of(t)))
    case Con{t, r} 1n+j:
      power_lt(r, j)

def near_in(ts: +List<B.Tile>, i: Nat, +q: B.Tile) -> M.Yes(Po.imp(B.near_power(q, G.at(ts, i)), St.any_near(ts, q))):
  match ts i:
    case Nil{} 0n:
      Fa.no_power(B.is_side(B.touching(q, G.at(Nil{}, 0n))), B.has_power(B.block_of(q)), False{})
    case Nil{} 1n+j:
      Fa.no_power(B.is_side(B.touching(q, G.at(Nil{}, 0n))), B.has_power(B.block_of(q)), False{})
    case Con{+t, +r} 0n:
      Li.imp_l(B.near_power(q, t), St.any_near(r, q))
    case Con{+t, +r} 1n++j:
      Po.imp_then(B.near_power(q, G.at(r, j)), St.any_near(r, q), B.near_power(q, t) || St.any_near(r, q), near_in(r, j, q), St.imp_r(St.any_near(r, q), B.near_power(q, t)))

# What stands is the file's building.
def stands_at(+ts: +List<B.Tile>, +th: +List<Bool>, +i: Nat, +v: M.Yes(Li.even(ts, th)), +y: M.Yes(B.bool_at(th, i))) -> {G.at(G.so_far(ts, th), i) == G.at(ts, i) : B.Tile}:
  %Equal.sym(B.Tile, G.at(G.so_far(ts, th), i), G.ghost(B.bool_at(th, i), G.at(ts, i)), Fa.ghosts(ts, th, i, v)) : {_ == G.at(ts, i) : B.Tile}
  %Equal.sym(Bool, B.bool_at(th, i), True{}, y) : {G.ghost(_, G.at(ts, i)) == G.at(ts, i) : B.Tile}
  {==}

def power_there(+ts: +List<B.Tile>, +th: +List<Bool>, +i: Nat, +v: M.Yes(Li.even(ts, th))) -> M.Yes(Po.imp(B.has_power(B.block_of(G.at(G.so_far(ts, th), i))), B.bool_at(th, i))):
  %Equal.sym(B.Tile, G.at(G.so_far(ts, th), i), G.ghost(B.bool_at(th, i), G.at(ts, i)), Fa.ghosts(ts, th, i, v)) : M.Yes(Po.imp(B.has_power(B.block_of(_)), B.bool_at(th, i)))
  Fa.ghost_power(B.bool_at(th, i), G.at(ts, i))

def node_power(b: B.Block, h: M.Yes(B.is_node(b))) -> M.Yes(B.has_power(b)):
  Ro.or_r(B.uses_power(b), B.is_node(b), h)

# ---- A power user ----

def want(+ts: +List<B.Tile>, +u: Nat, +ys: +List<Nat>) -> Bool:
  B.has_nat(ys, u) || St.any_near(ts, G.at(ts, u))

# The links are again a star, of an allowed list that has all of old and, if
# needed, u, unless u touches a node.
def Linked(+rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +old: +List<Nat>, +u: Nat, +need: Bool) -> Data:
  Sigma<&2, &2, +List<Nat>, ys => M.Both({rs == St.star(B.tlen(ts), a, ys) : +List<B.Row>}, M.Yes(An.each(ys, ts, a, Nil{}) && (Po.has_all(old, ys) && Po.imp(need, want(ts, u, ys)))))>

def joined_want(eq: Bool, +has: Bool, +n1: Bool, +n2: Bool, +e: {eq == False{} : Bool}, +i: M.Yes(Po.imp(n1, n2))) -> M.Yes(Po.imp((eq || has) || n1, has || n2)):
  match eq:
    case True{}:
      Empty.absurd(M.Yes(Po.imp(True{} || n1, has || n2)), A.true_false(e))
    case False{}:
      Po.imp_or(has, n1, has, n2, Po.imp_self(has), i)

def none_of(s: Bool, h: M.Yes(Po.imp(s, False{}))) -> M.Yes(Bool.not(s)):
  match s:
    case True{}:
      h
    case False{}:
      {==}

def or_want(w: Bool, +s: Bool, +f1: Bool, +f2: Bool, +jn: Bool, +hs: M.Yes(Po.imp(s, w)), +hj: M.Yes(Po.imp(jn, w)), +y1: M.Yes(f1), +y2: M.Yes(f2)) -> M.Yes(w || (Bool.not(s) && (f1 && (f2 && Bool.not(jn))))):
  match w:
    case True{}:
      {==}
    case False{}:
      Po.both(Bool.not(s), f1 && (f2 && Bool.not(jn)), none_of(s, hs), Po.both(f1, f2 && Bool.not(jn), y1, Po.both(f2, Bool.not(jn), y2, none_of(jn, hj))))

def or_outer(w: Bool, +c1: Bool, +c2: Bool, +c3: Bool, +x: Bool, +h1: M.Yes(c1), +h2: M.Yes(c2), +h3: M.Yes(c3), h: M.Yes(w || x)) -> M.Yes(w || (c1 && (c2 && (c3 && x)))):
  match w:
    case True{}:
      {==}
    case False{}:
      Po.both(c1, c2 && (c3 && x), h1, Po.both(c2, c3 && x, h2, Po.both(c3, x, h3, h)))

# The parts of `able`.
def able_parts(+ts: +List<B.Tile>, +a: Nat, +u: Nat, +h: M.Yes(Co.able(ts, a, u))) ->
    M.Yes(B.has_power(B.block_of(G.at(ts, u))) && (B.laser(G.at(ts, a), G.at(ts, u)) && Bool.not(B.is_node(B.block_of(G.at(ts, u)))))):
  +q = G.at(ts, u)
  +x = B.has_power(B.block_of(q)) && (B.laser(G.at(ts, a), q) && Bool.not(B.is_node(B.block_of(q))))
  M.right(Bool.not(Nat.is_eq(a, u)), x, M.right(Nat.is_lt(u, B.tlen(ts)), Bool.not(Nat.is_eq(a, u)) && x, h))

def free_node(+q: B.Tile, +rs: +List<B.Row>, +j: Nat, h: M.Yes(Nat.is_lt(B.rlen(B.row_at(rs, j)), 10n))) -> M.Yes(G.free(q, rs, j)):
  Ro.or_r(Bool.not(G.is_node_tile(q)), Nat.is_lt(B.rlen(B.row_at(rs, j)), 10n), h)

def free_user(+q: B.Tile, +rs: +List<B.Row>, +j: Nat, +h: {G.is_node_tile(q) == False{} : Bool}) -> M.Yes(G.free(q, rs, j)):
  %Equal.sym(Bool, G.is_node_tile(q), False{}, h) : M.Yes(Bool.not(_) || Nat.is_lt(B.rlen(B.row_at(rs, j)), 10n))
  {==}

def side_go(s: Bool, +x: Bool, h: M.Yes(x)) -> M.Yes(Po.imp(s, s && x)):
  match s:
    case True{}:
      h
    case False{}:
      {==}

def near_of(+pu: B.Tile, +pa: B.Tile, +h1: M.Yes(B.has_power(B.block_of(pu))), +h2: M.Yes(B.has_power(B.block_of(pa))), +h3: M.Yes(B.is_node(B.block_of(pa)))) ->
    M.Yes(Po.imp(B.is_side(B.touching(pu, pa)), B.near_power(pu, pa))):
  %Equal.sym(Bool, B.has_power(B.block_of(pu)), True{}, h1) : M.Yes(Po.imp(B.is_side(B.touching(pu, pa)), B.is_side(B.touching(pu, pa)) && (_ && (B.has_power(B.block_of(pa)) && (B.is_node(B.block_of(pu)) || B.is_node(B.block_of(pa)))))))
  %Equal.sym(Bool, B.has_power(B.block_of(pa)), True{}, h2) : M.Yes(Po.imp(B.is_side(B.touching(pu, pa)), B.is_side(B.touching(pu, pa)) && (_ && (B.is_node(B.block_of(pu)) || B.is_node(B.block_of(pa))))))
  side_go(B.is_side(B.touching(pu, pa)), B.is_node(B.block_of(pu)) || B.is_node(B.block_of(pa)), Ro.or_r(B.is_node(B.block_of(pu)), B.is_node(B.block_of(pa)), h3))

def reach_user(node: Bool, +pu: B.Tile, +pa: B.Tile, +e: {node == False{} : Bool}, +h1: M.Yes(G.is_node_tile(pa)), +h2: M.Yes(G.in_box(pu, pa)), +h3: M.Yes(B.laser(pa, pu))) -> M.Yes(G.reach_from(node, pu, pa)):
  match node:
    case True{}:
      Empty.absurd(M.Yes(B.laser(pu, pa)), A.true_false(e))
    case False{}:
      Po.both(G.is_node_tile(pa), G.in_box(pu, pa) && B.laser(pa, pu), h1, Po.both(G.in_box(pu, pa), B.laser(pa, pu), h2, h3))

# With the node, a user is linked by the rule, or was joined with it already.
def user_wants(+ts: +List<B.Tile>, +th: +List<Bool>, +a: Nat, +u: Nat, +xs: +List<Nat>, +v: M.Yes(Li.even(ts, th)), +tu: M.Yes(B.bool_at(th, u)), +ta: M.Yes(B.bool_at(th, a)),
  +nu: {G.is_node_tile(G.at(ts, u)) == False{} : Bool}, +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}, +ua: {Nat.is_eq(u, a) == False{} : Bool}, +au: M.Yes(Co.able(ts, a, u)),
  +la: M.Yes(Nat.is_lt(a, B.tlen(ts))), +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +ln: M.Yes(lone(ts, 0n, a)), +bx: M.Yes(G.in_box(G.at(ts, u), G.at(ts, a))), +ex: M.Yes(An.each(xs, ts, a, Nil{}))) ->
    M.Yes(want(ts, u, xs) || G.links_to(G.so_far(ts, th), St.star(B.tlen(ts), a, xs), u, G.at(ts, u), a, G.at(ts, a))):
  +ps = G.so_far(ts, th)
  +n = B.tlen(ts)
  +rs = St.star(n, a, xs)
  +pu = G.at(ts, u)
  +pa = G.at(ts, a)
  +w = want(ts, u, xs)
  +nn = B.is_node(B.block_of(pu))
  +pt = {able_parts(ts, a, u, au) : M.Yes(B.has_power(B.block_of(pu)) && (B.laser(pa, pu) && Bool.not(nn)))}
  +wu = {M.left(B.has_power(B.block_of(pu)), B.laser(pa, pu) && Bool.not(nn), pt) : M.Yes(B.has_power(B.block_of(pu)))}
  +lz = {M.left(B.laser(pa, pu), Bool.not(nn), M.right(B.has_power(B.block_of(pu)), B.laser(pa, pu) && Bool.not(nn), pt)) : M.Yes(B.laser(pa, pu))}
  +wa = {node_power(B.block_of(pa), na) : M.Yes(B.has_power(B.block_of(pa)))}
  +s = B.is_side(B.touching(pu, pa))
  +f1 = G.free(pu, rs, u)
  +f2 = G.free(pa, rs, a)
  +jn = G.joined(ps, rs, a, u)
  +near = St.any_near(ts, pu)
  +atu = {stands_at(ts, th, u, v, tu) : {G.at(ps, u) == pu : B.Tile}}
  +tie = {(%atu : M.Yes(Po.imp(jn, St.tied(ps, a, xs, u, _)))
    St.joined_star(ps, n, a, xs, u, (%Equal.sym(Nat, B.tlen(ps), B.tlen(ts), Fa.so_long(ts, th, v)) : M.Yes(Nat.is_lt(u, _))
      Co.able_lt(ts, a, u, au)))) : M.Yes(Po.imp(jn, St.tied(ps, a, xs, u, pu)))}
  or_outer(w, Bool.not(Nat.is_eq(u, a)), B.has_power(B.block_of(pa)), G.reaches(pu, pa), Bool.not(s) && (f1 && (f2 && Bool.not(jn))),
    (%Equal.sym(Bool, Nat.is_eq(u, a), False{}, ua) : M.Yes(Bool.not(_))
     {==}), wa, reach_user(G.is_node_tile(pu), pu, pa, nu, na, bx, lz),
    or_want(w, s, f1, f2, jn,
      Po.imp_then(s, near, w, Po.imp_then(s, B.near_power(pu, pa), near, near_of(pu, pa, wu, wa, na), near_in(ts, a, pu)), St.imp_r(near, B.has_nat(xs, u))),
      Po.imp_then(jn, St.tied(ps, a, xs, u, pu), w, tie, joined_want(Nat.is_eq(u, a), B.has_nat(xs, u), St.any_near(ps, pu), near, ua, Fa.any_ghost(ts, th, pu))),
      free_user(pu, rs, u, nu),
      free_node(pa, rs, a, (%Equal.sym(+List<Nat>, B.row_at(rs, a), xs, St.own_row(n, a, xs, xs, la)) : M.Yes(Nat.is_lt(B.rlen(_), 10n))
        Co.few(xs, ts, a, ex, t)))))

def ands(a: Bool, b: Bool) -> {(a && (b && False{})) == False{} : Bool}:
  match a b:
    case False{} _:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}

# A user looks at nodes only.
def user_link(+ts: +List<B.Tile>, +a: Nat, +u: Nat, +ps: +List<B.Tile>, +rs: +List<B.Row>, +j: Nat, +q: B.Tile, +nu: {G.is_node_tile(G.at(ts, u)) == False{} : Bool}, +nq: {G.is_node_tile(q) == False{} : Bool}) ->
    {G.links_to(ps, rs, u, G.at(ts, u), j, q) == False{} : Bool}:
  +pu = G.at(ts, u)
  +x = Bool.not(B.is_side(B.touching(pu, q))) && (G.free(pu, rs, u) && (G.free(q, rs, j) && Bool.not(G.joined(ps, rs, j, u))))
  %Equal.sym(Bool, G.is_node_tile(pu), False{}, nu) : {(Bool.not(Nat.is_eq(u, j)) && (B.has_power(B.block_of(q)) && (G.reach_from(_, pu, q) && x))) == False{} : Bool}
  %Equal.sym(Bool, G.is_node_tile(q), False{}, nq) : {(Bool.not(Nat.is_eq(u, j)) && (B.has_power(B.block_of(q)) && ((_ && (G.in_box(pu, q) && B.laser(q, pu))) && x))) == False{} : Bool}
  ands(Bool.not(Nat.is_eq(u, j)), B.has_power(B.block_of(q)))
