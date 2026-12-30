exec(open('explore/columns/hop2.py').read())
o=open('model/LastHop.bend').read()
o+="""
# ---- Any step between own blocks ----

def body_poised(b: B.Block, +j: Nat, +v: Nat, +e: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.body(j), C.Stop{v, e, m}))) -> M.Yes(I.poised(b, e, m)):
  match b:
"""
Z="E.lt_three(m, zero_le(m, body_zero2(j, v, e, m, a)))"
for b in B:
    p={"Junction":"(%body_zero2(j, v, e, m, a) : M.Yes(K.zero(_))\n        {==})"}.get(b, "(%body_zero2(j, v, e, m, a) : M.Yes(Nat.is_lt(_, 3n))\n        {==})" if b in("Sorter","Inverted","Overflow","Underflow") else "E.lands_body(j, v, e, m, a)")
    o+=f"    case B.{b}{{}}:\n      {p}\n"
o=o.replace("def body_poised(","""def body_zero2(+j: Nat, +l: Nat, +e: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.body(j), C.Stop{l, e, m}))) -> {0n == m : Nat}:
  C.nat_true(0n, m, M.right(P.same_rot(Game.East{}, e), Nat.is_eq(0n, m), M.right(Nat.is_eq(j, l), P.same_rot(Game.East{}, e) && Nat.is_eq(0n, m), a)))

def body_poised(""")
o+=f"""
def link_poised(m: Maybe<&2, B.Way>, +b: B.Block, +l: Nat, +e: Game.Rot, +r: Nat, +x: M.Yes(C.by_link(m, C.Stop{{l, e, r}}))) -> M.Yes(I.poised(b, e, r)):
  match m:
    case None{{}}:
      S.false_yes(M.Yes(I.poised(b, e, r)), x)
    case Some{{B.Way{{+k, d}}}}:
      body_poised(b, k, l, e, r, x)

def side_poised(m: Maybe<&2, Game.Rot>, +t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +e: Game.Rot, +r: Nat, +x: M.Yes(C.by_side(m, t, u, ts, it, C.Stop{{k, d, n}}, l, C.Stop{{l, e, r}}))) -> M.Yes(I.poised(B.block_of(u), e, r)):
  match m:
    case None{{}}:
      S.false_yes(M.Yes(I.poised(B.block_of(u), e, r)), x)
    case Some{{+o}}:
      +aa = {{C.same_stop(C.arrive(B.block_of(u), l, o, n), C.Stop{{l, e, r}}) : Bool}}
      +ss = {{C.shallow(C.Stop{{l, e, r}}) : Bool}}
      +xa = {{M.left(aa && ss, (C.gives(t, ts, k, d, o, it) && C.takes(u, ts, o, B.is_belt(B.block_of(t)), it)) || C.draws(B.block_of(t), u, it), x) : M.Yes(aa && ss)}}
      E.lands(B.block_of(u), l, o, n, l, e, r, M.left(aa, ss, xa), M.right(aa, ss, xa))

# A step ends in the block as the block holds an item.
def hop_poised(+t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +e: Game.Rot, +r: Nat, +x: M.Yes(C.hopped(t, u, ts, it, C.Stop{{k, d, n}}, l, C.Stop{{l, e, r}}))) -> M.Yes(I.poised(B.block_of(u), e, r)):
  +a = {{C.by_side(B.touching(t, u), t, u, ts, it, C.Stop{{k, d, n}}, l, C.Stop{{l, e, r}}) : Bool}}
  +b = {{C.by_link(B.link_way(ts, t), C.Stop{{l, e, r}}) : Bool}}
  +c = {{C.by_stack(t, ts, l, C.Stop{{l, e, r}}) : Bool}}
  C.or_do(a, b || c, M.Yes(I.poised(B.block_of(u), e, r)), x, +y => side_poised(B.touching(t, u), t, u, ts, it, k, d, n, l, e, r, y),
    +y => C.or_do(b, c, M.Yes(I.poised(B.block_of(u), e, r)), y, +w => link_poised(B.link_way(ts, t), B.block_of(u), l, e, r, w),
      +w => body_poised(B.block_of(u), l, l, e, r, M.right(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(ts, t), l), C.same_stop(C.Stop{{l, Game.East{{}}, 0n}}, C.Stop{{l, e, r}}), w))))

def aim_span(m: Maybe<&2, B.Way>, +t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +l: Nat, +e: Game.Rot, +r: Nat, +eu: C.At(ts, l, u), +em: {{B.link_way(ts, t) == m : Maybe<&2, B.Way>}}, +x: M.Yes(C.by_link(m, C.Stop{{l, e, r}}))) -> M.Yes(C.is_span(B.block_of(u))):
  match m:
    case None{{}}:
      S.false_yes(M.Yes(C.is_span(B.block_of(u))), x)
    case Some{{B.Way{{+k, +d}}}}:
      (%eu : M.Yes(C.span_at(_))
        (%C.nat_true(k, l, M.left(Nat.is_eq(k, l), P.same_rot(Game.East{{}}, e) && Nat.is_eq(0n, r), x)) : M.Yes(C.span_at(List.get(&2, B.Tile, ts, _)))
          C.link_target(ts, t, k, d, em)))

def hop_own({CTX}, +po: M.Yes(I.poised(B.block_of(t), d, n)), +c: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i))),
    +x: M.Yes(C.hopped(t, u, E.site(v), W.item_of(i), C.Stop{{k, d, n}}, l, C.Stop{{l, e, m}}))) -> E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)):
  +ts = {{E.site(v) : +List<B.Tile>}}
  +pu = {{hop_poised(t, u, ts, W.item_of(i), k, d, n, l, e, m, x) : M.Yes(I.poised(B.block_of(u), e, m))}}
  +a = {{C.by_side(B.touching(t, u), t, u, ts, W.item_of(i), C.Stop{{k, d, n}}, l, C.Stop{{l, e, m}}) : Bool}}
  +b = {{C.by_link(B.link_way(ts, t), C.Stop{{l, e, m}}) : Bool}}
  +w = {{C.by_stack(t, ts, l, C.Stop{{l, e, m}}) : Bool}}
  C.or_do(a, b || w, E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)), x,
    +y => by_side(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, True{{}}, B.touching(t, u), {{==}}, po, c, cu, y),
    +y => C.or_do(b, w, E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)), y,
      +g => by_link(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, po, pu, aim_span(B.link_way(ts, t), t, u, ts, l, e, m, E.s_at(v, l, u, z, q, hq), {{==}}, g), g),
      +g => by_stack(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, po, c, pu, g)))
"""
open('model/LastHop.bend','w').write(o)
