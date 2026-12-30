exec(open('explore/columns/hop.py').read())
o=open('model/LastHop.bend').read()
o+=f"""
def stop_dir(+a: C.Stop, +j: Nat, +e: Game.Rot, +m: Nat, +h: M.Yes(C.same_stop(a, C.Stop{{j, e, m}}))) -> {{a == C.Stop{{j, e, m}} : C.Stop}}:
  C.stop_true(a, C.Stop{{j, e, m}}, h)

# A stack.
def by_stack({CTX}, +po: M.Yes(I.poised(B.block_of(t), d, n)), +c: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +pu: M.Yes(I.poised(B.block_of(u), e, m)),
    +x: M.Yes(C.by_stack(t, E.site(v), l, C.Stop{{l, e, m}}))) -> E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)):
  +sb = {{B.stack_block(B.block_of(t)) : Bool}}
  +pl = {{B.is_place(C.ahead_of(E.site(v), t), l) : Bool}}
  +sa = {{C.same_stop(C.Stop{{l, Game.East{{}}, 0n}}, C.Stop{{l, e, m}}) : Bool}}
  +y = {{M.left(sb && pl, sa, x) : M.Yes(sb && pl)}}
  stack_met(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, B.rot_of(t), pu, M.left(sb, pl, y), c, po, body_zero(l, e, m, M.right(sb && pl, sa, x)),
    E.meet_of(v, fa, k, t, s, p, h, l, u, z, q, hq, B.rot_of(t), side_some(B.touching(t, u), B.rot_of(t), C.stack_touch(C.ahead_of(E.site(v), t), t, u, E.site(v), l, E.s_at(v, l, u, z, q, hq), C.near_side(E.site(v), t, B.rot_of(t)), M.right(sb, pl, y)))))

# ---- A link ----

# The tile that stands for block l: that of the bridge itself, or of the inlet it serves.
def goal_no(+v: E.Env, +l: Nat) -> Nat:
  W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(List.get(&2, B.Tile, E.site(v), l), Nat.is_lt(l, E.own(v))))

def goal_own(+v: E.Env, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q)) -> {{goal_no(v, l) == T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}}:
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), l), Some{{u}}, E.s_at(v, l, u, z, q, hq)) : {{W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(_, Nat.is_lt(l, E.own(v)))) == T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}}
  %Equal.sym(Bool, Nat.is_lt(l, E.own(v)), True{{}}, E.s_lt(v, l, u, z, q, hq)) : {{W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(Some{{u}}, _)) == T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}}
  T.spot_num(u, E.frame(v), E.left(v), E.low(v))

# Block t links to block c, whose tile is that of the bridge u: the item goes from t to u.
def linked(m: Maybe<&2, B.Way>, +v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +c: Nat, +e: Game.Rot, +r: Nat,
    +po: M.Yes(I.poised(B.block_of(t), d, n)), +em: {{B.link_way(E.site(v), t) == m : Maybe<&2, B.Way>}}, +x: M.Yes(C.by_link(m, C.Stop{{c, e, r}})), +su: M.Yes(C.is_span(B.block_of(u))), +go: {{goal_no(v, c) == T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}}) ->
    E.carry(v, i, E.at(v, t, d, n), K.At{{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{{}}, 0n}}):
  match m:
    case None{{}}:
      S.false_yes(E.carry(v, i, E.at(v, t, d, n), K.At{{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{{}}, 0n}}), x)
    case Some{{B.Way{{+k0, +dd}}}}:
      +w0 = {{B.Way{{k0, dd}} : B.Way}}
      +to = {{T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}}
      +fr = {{T.num_of(t, E.frame(v), E.left(v), E.low(v)) : Nat}}
      +kc = {{C.nat_true(k0, c, M.left(Nat.is_eq(k0, c), P.same_rot(Game.East{{}}, e) && Nat.is_eq(0n, r), x)) : {{k0 == c : Nat}}}}
      +st = {{C.link_owner(t, E.site(v), C.Stop{{c, e, r}}, (%Equal.sym(Maybe<&2, B.Way>, B.link_way(E.site(v), t), Some{{w0}}, em) : M.Yes(C.by_link(_, C.Stop{{c, e, r}}))
        x)) : M.Yes(C.is_span(B.block_of(t)))}}
      +rs = {{span_rests(t, d, n, G.tn(G.turn_of(E.frame(v)), d), st, po) : Rests(E.dir(v, t, d), d, n)}}
      +kt = {{(%Equal.sym(K.K, E.kind(v, t, k), W.link_kind(B.link_way(E.site(v), t), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)), span_link(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), st)) : {{_ == K.Link{{to, G.tn(G.turn_of(E.frame(v)), dd)}} : K.K}}
        (%Equal.sym(Maybe<&2, B.Way>, B.link_way(E.site(v), t), Some{{w0}}, em) : {{W.link_kind(_, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)) == K.Link{{to, G.tn(G.turn_of(E.frame(v)), dd)}} : K.K}}
          (%go : {{K.Link{{goal_no(v, k0), G.tn(G.turn_of(E.frame(v)), dd)}} == K.Link{{_, G.tn(G.turn_of(E.frame(v)), dd)}} : K.K}}
            (%kc : {{K.Link{{goal_no(v, k0), G.tn(G.turn_of(E.frame(v)), dd)}} == K.Link{{goal_no(v, _), G.tn(G.turn_of(E.frame(v)), dd)}} : K.K}}
              {{==}})))) : {{E.kind(v, t, k) == K.Link{{to, G.tn(G.turn_of(E.frame(v)), dd)}} : K.K}}}}
      (%rests_n(E.dir(v, t, d), d, n, rs) : E.carry(v, i, K.At{{fr, E.dir(v, t, d), _}}, K.At{{to, Game.East{{}}, 0n}})
        (%Equal.sym(Game.Rot, E.dir(v, t, d), Game.East{{}}, rests_d(E.dir(v, t, d), d, n, rs)) : E.carry(v, i, K.At{{fr, _, 0n}}, K.At{{to, Game.East{{}}, 0n}})
          R.jump(i, E.foot(v), E.view(v), fr, to, G.tn(G.turn_of(E.frame(v)), dd), E.kind(v, u, l), (%kt : R.Is(E.view(v), fr, _)
            R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), fr, E.are_of(v, fa, k, t, s, p, h), E.num_js(v, fa, k, t, s, p, h))),
            R.are_at(G.js_of(q), E.view(v), E.kind(v, u, l), to, E.are_of(v, fa, l, u, z, q, hq), E.num_js(v, fa, l, u, z, q, hq)), spans(u, l, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), su))))

# To an own bridge.
def by_link({CTX}, +po: M.Yes(I.poised(B.block_of(t), d, n)), +pu: M.Yes(I.poised(B.block_of(u), e, m)), +su: M.Yes(C.is_span(B.block_of(u))),
    +x: M.Yes(C.by_link(B.link_way(E.site(v), t), C.Stop{{l, e, m}}))) -> E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)):
  +rs = {{span_rests(u, e, m, G.tn(G.turn_of(E.frame(v)), e), su, pu) : Rests(E.dir(v, u, e), e, m)}}
  (%rests_n(E.dir(v, u, e), e, m, rs) : E.carry(v, i, E.at(v, t, d, n), K.At{{T.num_of(u, E.frame(v), E.left(v), E.low(v)), E.dir(v, u, e), _}})
    (%Equal.sym(Game.Rot, E.dir(v, u, e), Game.East{{}}, rests_d(E.dir(v, u, e), e, m, rs)) : E.carry(v, i, E.at(v, t, d, n), K.At{{T.num_of(u, E.frame(v), E.left(v), E.low(v)), _, 0n}})
      linked(B.link_way(E.site(v), t), v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, l, e, m, po, {{==}}, x, su, goal_own(v, l, u, z, q, hq))))
"""
open('model/LastHop.bend','w').write(o)
