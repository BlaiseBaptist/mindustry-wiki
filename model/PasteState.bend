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
import ./PasteOwn.bend as Ow
import ./PasteServed.bend as Se

# `any_order`: a print with one node is built in any order, with nothing else
# near. If it passes the tests of `fit`, its node then has an allowed list of links
# (PasteAny.Allowed), whichever of equally near buildings the game looks at first.

# ---- Who is not a node ----

def not_filed(t: B.Tile, +h: {G.is_node_tile(t) == False{} : Bool}) -> {B.node_of(t) == None{} : Maybe<&2, +List<Game.Link>>}:
  match t:
    case B.Tile{B.Node{}, x, y, rot, item, to, links}:
      Empty.absurd({Some{links} == None{} : Maybe<&2, +List<Game.Link>>}, A.true_false(h))
    case B.Tile{B.Smelter{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Conveyor{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Titanium{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Armored{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Plastanium{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Junction{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Bridge{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Phase{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Sorter{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Inverted{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Router{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Distributor{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Overflow{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Underflow{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Unloader{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Driver{}, x, y, rot, item, to, links}:
      {==}
    case B.Tile{B.Void{}, x, y, rot, item, to, links}:
      {==}

def swap_go(x: Bool, y: Bool, +r: Bool, +m: Bool, +h: M.Yes(Po.imp(x || r, m))) -> M.Yes(Po.imp(x || (y || r), y || m)):
  match x y:
    case True{} True{}:
      {==}
    case True{} False{}:
      h
    case False{} True{}:
      {==}
    case False{} False{}:
      h

def insert_go(c: Bool, +j: Nat, +i: Nat, +r: +List<Nat>, +m: +List<Nat>, +a: Nat, +h: M.Yes(Po.imp(Nat.is_eq(j, a) || B.has_nat(r, a), B.has_nat(m, a)))) ->
    M.Yes(Po.imp(Nat.is_eq(j, a) || (Nat.is_eq(i, a) || B.has_nat(r, a)), B.has_nat(G.insert_if(c, j, i, r, u => m), a))):
  match c:
    case True{}:
      Po.imp_self(Nat.is_eq(j, a) || (Nat.is_eq(i, a) || B.has_nat(r, a)))
    case False{}:
      swap_go(Nat.is_eq(j, a), Nat.is_eq(i, a), B.has_nat(r, a), B.has_nat(m, a), h)

def in_insert(js: +List<Nat>, +j: Nat, +ps: +List<B.Tile>, +p: B.Tile, +a: Nat) -> M.Yes(Po.imp(Nat.is_eq(j, a) || B.has_nat(js, a), B.has_nat(G.insert(j, js, ps, p), a))):
  match js:
    case Nil{}:
      Po.imp_self(Nat.is_eq(j, a) || False{})
    case Con{+i, +r}:
      insert_go(Bool.not(G.sooner(p, G.at(ps, i), G.at(ps, j))), j, i, r, G.insert(j, r, ps, p), a, in_insert(r, j, ps, p, a))

def in_sorted(js: +List<Nat>, +ps: +List<B.Tile>, +p: B.Tile, +a: Nat) -> M.Yes(Po.imp(B.has_nat(js, a), B.has_nat(G.by_distance(js, ps, p), a))):
  match js:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +s = G.by_distance(r, ps, p)
      Po.imp_then(Nat.is_eq(j, a) || B.has_nat(r, a), Nat.is_eq(j, a) || B.has_nat(s, a), B.has_nat(G.insert(j, s, ps, p), a),
        Po.imp_or(Nat.is_eq(j, a), B.has_nat(r, a), Nat.is_eq(j, a), B.has_nat(s, a), Po.imp_self(Nat.is_eq(j, a)), in_sorted(r, ps, p, a)), in_insert(s, j, ps, p, a))

# ---- Before the node stands ----

def no_node(+ts: +List<B.Tile>, +th: +List<Bool>, +a: Nat, +j: Nat, +v: M.Yes(Li.even(ts, th)), +ln: M.Yes(S.lone(ts, 0n, a)), +na: {B.bool_at(th, a) == False{} : Bool}, c: Bool, +e: {Nat.is_eq(j, a) == c : Bool}) ->
    {G.is_node_tile(G.at(G.so_far(ts, th), j)) == False{} : Bool}:
  match c:
    case True{}:
      %Equal.sym(Nat, j, a, A.eq_of_is_eq(j, a, e)) : {G.is_node_tile(G.at(G.so_far(ts, th), _)) == False{} : Bool}
      %Equal.sym(B.Tile, G.at(G.so_far(ts, th), a), G.ghost(B.bool_at(th, a), G.at(ts, a)), Fa.ghosts(ts, th, a, v)) : {G.is_node_tile(_) == False{} : Bool}
      Fa.contra(G.is_node_tile(G.ghost(B.bool_at(th, a), G.at(ts, a))), B.bool_at(th, a), Fa.ghost_node(B.bool_at(th, a), G.at(ts, a)), (%Equal.sym(Bool, B.bool_at(th, a), False{}, na) : M.Yes(Bool.not(_))
        {==}))
    case False{}:
      Au.not_node(ts, th, a, j, v, ln, e)

def idle(js: +List<Nat>, +ts: +List<B.Tile>, +th: +List<Bool>, +a: Nat, +u: Nat, +rs: +List<B.Row>, +v: M.Yes(Li.even(ts, th)), +ln: M.Yes(S.lone(ts, 0n, a)), +na: {B.bool_at(th, a) == False{} : Bool},
  +nu: {G.is_node_tile(G.at(ts, u)) == False{} : Bool}) -> {G.auto(js, G.so_far(ts, th), rs, u, G.at(ts, u)) == rs : +List<B.Row>}:
  match js:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +ps = G.so_far(ts, th)
      %Equal.sym(Bool, G.links_to(ps, rs, u, G.at(ts, u), j, G.at(ps, j)), False{}, S.user_link(ts, a, u, ps, rs, j, G.at(ps, j), nu, no_node(ts, th, a, j, v, ln, na, Nat.is_eq(j, a), {==}))) :
        {G.auto(r, ps, G.link_if(_, rs, u, j), u, G.at(ts, u)) == rs : +List<B.Row>}
      idle(r, ts, th, a, u, rs, v, ln, na, nu)

# ---- One building ----

def inv(+ts: +List<B.Tile>, +a: Nat, +nd: +List<Bool>, +th: +List<Bool>, +xs: +List<Nat>) -> Bool:
  An.each(xs, ts, a, Nil{}) && (Po.imp(Bool.not(B.bool_at(th, a)), Ro.is_empty(xs)) && Po.imp(B.bool_at(th, a), Se.served(B.tlen(ts), ts, nd, th, xs)))

# The buildings th stand; the links are the star of an allowed list. Until the
# node stands there are none, and then each that needs power has it.
def State(+rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +nd: +List<Bool>, +th: +List<Bool>) -> Data:
  Sigma<&2, &2, +List<Nat>, xs => M.Both({rs == St.star(B.tlen(ts), a, xs) : +List<B.Row>}, M.Yes(inv(ts, a, nd, th, xs)))>

def imp_f(a: Bool, +b: Bool, +e: {a == False{} : Bool}) -> M.Yes(Po.imp(a, b)):
  match a:
    case True{}:
      Empty.absurd(M.Yes(b), A.true_false(e))
    case False{}:
      {==}

# A state once the node stands.
def state_on(-rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +nd: +List<Bool>, +th: +List<Bool>, +ys: +List<Nat>, e: {rs == St.star(B.tlen(ts), a, ys) : +List<B.Row>}, +ta: M.Yes(B.bool_at(th, a)),
  +ex: M.Yes(An.each(ys, ts, a, Nil{})), +s: M.Yes(Se.served(B.tlen(ts), ts, nd, th, ys))) -> State(rs, ts, a, nd, th):
  +on = B.bool_at(th, a)
  +sv = Se.served(B.tlen(ts), ts, nd, th, ys)
  (ys, (e, Po.both(An.each(ys, ts, a, Nil{}), Po.imp(Bool.not(on), Ro.is_empty(ys)) && Po.imp(on, sv), ex, Po.both(Po.imp(Bool.not(on), Ro.is_empty(ys)), Po.imp(on, sv),
    imp_f(Bool.not(on), Ro.is_empty(ys), (%Equal.sym(Bool, on, True{}, ta) : {Bool.not(_) == False{} : Bool}
      {==})), Au.imp_yes(on, sv, s)))))

def state_off(-rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +nd: +List<Bool>, +th: +List<Bool>, +ys: +List<Nat>, e: {rs == St.star(B.tlen(ts), a, ys) : +List<B.Row>}, +ta: {B.bool_at(th, a) == False{} : Bool},
  +ex: M.Yes(An.each(ys, ts, a, Nil{})), +s: M.Yes(Ro.is_empty(ys))) -> State(rs, ts, a, nd, th):
  +on = B.bool_at(th, a)
  +sv = Se.served(B.tlen(ts), ts, nd, th, ys)
  (ys, (e, Po.both(An.each(ys, ts, a, Nil{}), Po.imp(Bool.not(on), Ro.is_empty(ys)) && Po.imp(on, sv), ex, Po.both(Po.imp(Bool.not(on), Ro.is_empty(ys)), Po.imp(on, sv),
    Au.imp_yes(Bool.not(on), Ro.is_empty(ys), s), imp_f(on, sv, ta)))))

# A power user, when the node stands.
def user_end(-rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +nd: +List<Bool>, +th: +List<Bool>, +xs: +List<Nat>, +u: Nat, +need: Bool, +nn: M.Yes(need), +ta: M.Yes(B.bool_at(G.finished(th, u), a)),
  +s: M.Yes(Se.served(B.tlen(ts), ts, nd, th, xs)), l: S.Linked(rs, ts, a, xs, u, need)) -> State(rs, ts, a, nd, G.finished(th, u)):
  (+ys, two) = l
  (+e, +y) = two
  +c = An.each(ys, ts, a, Nil{})
  +d = Po.has_all(xs, ys)
  +w = Po.imp(need, S.want(ts, u, ys))
  +dw = {M.right(c, d && w, y) : M.Yes(d && w)}
  state_on(rs, ts, a, nd, G.finished(th, u), ys, e, ta, M.left(c, d && w, y),
    Se.served_new(B.tlen(ts), ts, nd, th, xs, ys, u, M.left(d, w, dw), Au.imp_yes(B.bool_at(nd, u), S.want(ts, u, ys), Ro.apply(need, S.want(ts, u, ys), M.right(d, w, dw), nn)), s))

# The node, after the links of the file.
def node_kept(-rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +ls: +List<Nat>, +nd: +List<Bool>, +th: +List<Bool>, +ys: +List<Nat>, +ta: M.Yes(B.bool_at(th, a)), +f: M.Yes(Se.facts(B.tlen(ts), ts, a, ls, nd)),
  +h: M.Yes(Po.has_all(Ow.up(ls, th), ys)), k: Ow.Kept(rs, ts, a, ys)) -> State(rs, ts, a, nd, th):
  (+zs, two) = k
  (+e, +y) = two
  +c = An.each(zs, ts, a, Nil{})
  +d = Po.has_all(ys, zs)
  state_on(rs, ts, a, nd, th, zs, e, ta, M.left(c, d, y), Se.served_node(B.tlen(ts), ts, a, ls, nd, th, zs, f, Au.all_then(Ow.up(ls, th), ys, zs, h, M.right(c, d, y))))

def kept_if(l: Bool, +ties: +List<Nat>, +ts: +List<B.Tile>, +th: +List<Bool>, +a: Nat, +ys: +List<Nat>, +v: M.Yes(Li.even(ts, th)), +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}, +la: M.Yes(Nat.is_lt(a, B.tlen(ts))),
  +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +ln: M.Yes(S.lone(ts, 0n, a)), +ex: M.Yes(An.each(ys, ts, a, Nil{}))) ->
    Ow.Kept(G.auto_if(l, ties, G.so_far(ts, th), St.star(B.tlen(ts), a, ys), a, G.at(ts, a)), ts, a, ys):
  match l:
    case True{}:
      Ow.node_auto(G.by_distance(ties, G.so_far(ts, th), G.at(ts, a)), ts, th, a, ys, v, na, la, t, ln, ex)
    case False{}:
      (ys, ({==}, Po.both(An.each(ys, ts, a, Nil{}), Po.has_all(ys, ys), ex, No.all_self(ys))))

def node_end(+rs: +List<B.Row>, +ties: +List<Nat>, +ts: +List<B.Tile>, +a: Nat, +ls: +List<Nat>, +nd: +List<Bool>, +th: +List<Bool>, +ta: M.Yes(B.bool_at(th, a)), +f: M.Yes(Se.facts(B.tlen(ts), ts, a, ls, nd)),
  +v: M.Yes(Li.even(ts, th)), +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}, +la: M.Yes(Nat.is_lt(a, B.tlen(ts))), +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +ln: M.Yes(S.lone(ts, 0n, a)),
  k: Ow.Filed(rs, ts, a, Nil{}, Ow.up(ls, th))) -> State(G.after_config(ties, G.so_far(ts, th), rs, a, G.at(ts, a)), ts, a, nd, th):
  (+ys, two) = k
  (+e, +y) = two
  +c = An.each(ys, ts, a, Nil{})
  +ex = {M.left(c, Po.has_all(Ow.up(ls, th), ys), y) : M.Yes(c)}
  +l = G.linkless(B.row_at(St.star(B.tlen(ts), a, ys), a))
  %Equal.sym(+List<B.Row>, rs, St.star(B.tlen(ts), a, ys), e) : State(G.after_config(ties, G.so_far(ts, th), _, a, G.at(ts, a)), ts, a, nd, th)
  node_kept(G.auto_if(l, ties, G.so_far(ts, th), St.star(B.tlen(ts), a, ys), a, G.at(ts, a)), ts, a, ls, nd, th, ys, ta, f, M.right(c, Po.has_all(Ow.up(ls, th), ys), y),
    kept_if(l, ties, ts, th, a, ys, v, na, la, t, ln, ex))
