f='model/LastFire.bend'; o=open(f).read()
i=o.find("\n# ---- A step into a smelter ----"); o=o[:i] if i>=0 else o
B=["Smelter","Node","Conveyor","Titanium","Armored","Plastanium","Junction","Bridge","Phase","Sorter","Inverted","Router","Distributor","Overflow","Underflow","Unloader","Driver","Void"]
CTX="+v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat"
def T(b): return f"B.Tile{{B.{b}{{}}, x, y, r, z, to, ls}}"
o+='''
# ---- A step into a smelter ----

def oven_draws(u: B.Tile, +b: B.Block, +it: M.Item, +h: {W.is_oven(B.block_of(u)) == True{} : Bool}, +x: M.Yes(C.draws(b, u, it))) -> Empty:
  match u:
    case B.Tile{c, +x1, +y1, r, z, to, ls}:
      match c:
'''+"".join(f"        case B.{b}{{}}:\n          "+("M.clash(x)" if b!="Unloader" else "M.clash(h)")+"\n" for b in B)
o+='''
def oven_span(b: B.Block, +h: {W.is_oven(b) == True{} : Bool}, +x: M.Yes(C.is_span(b))) -> Empty:
  M.clash((%oven_block(b, h) : M.Yes(C.is_span(_))
    x))

def oven_stack(b: B.Block, +h: {W.is_oven(b) == True{} : Bool}, +x: M.Yes(B.stack_block(b))) -> Empty:
  M.clash((%oven_block(b, h) : M.Yes(B.stack_block(_))
    x))

def tray_gives(+i: K.Item, +a: Game.Rot, +n: Nat, +o: Game.Rot, +q: K.K, +e: {q == K.Tray{} : K.K}, +h: M.Yes(K.east(a, n))) -> M.Yes(K.ask(K.Give{i, a, n, o}, q)):
  %Equal.sym(K.K, q, K.Tray{}, e) : M.Yes(K.ask(K.Give{i, a, n, o}, _))
  h

def rests_east(+a: Game.Rot, +d: Game.Rot, +n: Nat, +r: J.Rests(a, d, n)) -> M.Yes(K.east(a, n)):
  %J.rests_n(a, d, n, r) : M.Yes(K.east(a, _))
  %Equal.sym(Game.Rot, a, Game.East{}, J.rests_d(a, d, n, r)) : M.Yes(K.east(_, 0n))
  {==}
'''
o+=f'''
def into_side({CTX}, +e: Game.Rot, +m: Nat, +rw: M.Yes(K.raw(i)), +po: M.Yes(I.poised(B.block_of(t), d, n)), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +mm: Maybe<&2, Game.Rot>, +em: {{B.touching(t, u) == mm : Maybe<&2, Game.Rot>}},
    +x: M.Yes(C.by_side(mm, t, u, E.site(v), W.item_of(i), C.Stop{{k, d, n}}, l, C.Stop{{l, e, m}}))) -> E.carry(v, i, E.at(v, t, d, n), K.Oven{{q}}):
  match mm:
    case None{{}}:
      S.false_yes(E.carry(v, i, E.at(v, t, d, n), K.Oven{{q}}), x)
    case Some{{+o}}:
      +it = {{W.item_of(i) : M.Item}}
      +aa = {{C.same_stop(C.arrive(B.block_of(u), l, o, n), C.Stop{{l, e, m}}) && C.shallow(C.Stop{{l, e, m}}) : Bool}}
      +gg = {{C.gives(t, E.site(v), k, d, o, it) : Bool}}
      +tt = {{C.takes(u, E.site(v), o, B.is_belt(B.block_of(t)), it) : Bool}}
      +dd = {{C.draws(B.block_of(t), u, it) : Bool}}
      C.or_do(gg && tt, dd, E.carry(v, i, E.at(v, t, d, n), K.Oven{{q}}), M.right(aa, (gg && tt) || dd, x),
        +y => into(v, fa, i, k, t, s, p, h, l, u, q, c, hq, d, n, rw, o, po, I.gives_ok(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), i, d, n, o, E.s_no(v, k, t, s, p, h), ct, po, M.left(gg, tt, y)), fire_met(v, fa, k, t, s, p, h, l, u, q, c, hq, o, em)),
        +y => Empty.absurd(E.carry(v, i, E.at(v, t, d, n), K.Oven{{q}}), oven_draws(u, B.block_of(t), it, f_is(v, l, u, q, c, hq), y)))

def into_stack({CTX}, +rw: M.Yes(K.raw(i)), +po: M.Yes(I.poised(B.block_of(t), d, n)), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +y: M.Yes(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(E.site(v), t), l))) -> E.carry(v, i, E.at(v, t, d, n), K.Oven{{q}}):
  +sb = {{M.left(B.stack_block(B.block_of(t)), B.is_place(C.ahead_of(E.site(v), t), l), y) : M.Yes(B.stack_block(B.block_of(t)))}}
  +a = {{E.dir(v, t, d) : Game.Rot}}
  into(v, fa, i, k, t, s, p, h, l, u, q, c, hq, d, n, rw, B.rot_of(t), po, tray_gives(i, a, n, G.tn(G.turn_of(E.frame(v)), B.rot_of(t)), E.kind(v, t, k), J.tray_kind(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), W.item_of(i), sb, ct), rests_east(a, d, n, J.tray_rests(t, d, n, G.tn(G.turn_of(E.frame(v)), d), sb, po))),
    fire_met(v, fa, k, t, s, p, h, l, u, q, c, hq, B.rot_of(t), J.side_some(B.touching(t, u), B.rot_of(t), C.stack_touch(C.ahead_of(E.site(v), t), t, u, E.site(v), l, f_at(v, l, u, q, c, hq), C.near_side(E.site(v), t, B.rot_of(t)), M.right(B.stack_block(B.block_of(t)), B.is_place(C.ahead_of(E.site(v), t), l), y)))))

def hop_into({CTX}, +e: Game.Rot, +m: Nat, +rw: M.Yes(K.raw(i)), +po: M.Yes(I.poised(B.block_of(t), d, n)), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))),
    +x: M.Yes(C.hopped(t, u, E.site(v), W.item_of(i), C.Stop{{k, d, n}}, l, C.Stop{{l, e, m}}))) -> E.carry(v, i, E.at(v, t, d, n), K.Oven{{q}}):
  +ts = {{E.site(v) : +List<B.Tile>}}
  +a = {{C.by_side(B.touching(t, u), t, u, ts, W.item_of(i), C.Stop{{k, d, n}}, l, C.Stop{{l, e, m}}) : Bool}}
  +b = {{C.by_link(B.link_way(ts, t), C.Stop{{l, e, m}}) : Bool}}
  +w = {{C.by_stack(t, ts, l, C.Stop{{l, e, m}}) : Bool}}
  C.or_do(a, b || w, E.carry(v, i, E.at(v, t, d, n), K.Oven{{q}}), x,
    +y => into_side(v, fa, i, k, t, s, p, h, l, u, q, c, hq, d, n, e, m, rw, po, ct, B.touching(t, u), {{==}}, y),
    +y => C.or_do(b, w, E.carry(v, i, E.at(v, t, d, n), K.Oven{{q}}), y,
      +g => Empty.absurd(E.carry(v, i, E.at(v, t, d, n), K.Oven{{q}}), oven_span(B.block_of(u), f_is(v, l, u, q, c, hq), J.aim_span(B.link_way(ts, t), t, u, ts, l, e, m, f_at(v, l, u, q, c, hq), {{==}}, g))),
      +g => into_stack(v, fa, i, k, t, s, p, h, l, u, q, c, hq, d, n, rw, po, ct, M.left(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(ts, t), l), C.same_stop(C.Stop{{l, Game.East{{}}, 0n}}, C.Stop{{l, e, m}}), g))))

# ---- A step out of a smelter ----

def met_fire(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: Fired(v, l, u, q, c), +o: Game.Rot, +e: {{B.touching(u, t) == Some{{o}} : Maybe<&2, Game.Rot>}}) ->
    S.Fired(G.js_of(p), E.foot(v), K.back(G.tn(G.turn_of(E.frame(v)), o)), q):
  S.fire_seats(E.frame(v), E.foot(v), E.left(v), E.low(v), p, q, c, o, E.s_in(v, k, t, s, p, h), oven_at(G.ovens_of(E.frame(v)), q, c, f_no(v, l, u, q, c, hq)), E.beside_of(v, fa),
    (%E.s_size(v, k, t, s, p, h) : {{G.touch_at(E.left(v), E.low(v), 2n, c, _, G.at_of(p)) == Some{{o}} : Maybe<&2, Game.Rot>}}
      (%two_of(u, f_is(v, l, u, q, c, hq)) : {{G.touch_at(E.left(v), E.low(v), _, c, B.size(B.block_of(t)), G.at_of(p)) == Some{{o}} : Maybe<&2, Game.Rot>}}
        Equal.trans(Maybe<&2, Game.Rot>, G.touch_at(E.left(v), E.low(v), B.size(B.block_of(u)), c, B.size(B.block_of(t)), G.at_of(p)), B.touching(u, t), Some{{o}}, E.touch_sits(u, t, E.left(v), E.low(v), c, G.at_of(p), f_sits(v, l, u, q, c, hq), E.s_sits(v, k, t, s, p, h)), e))))

def drawn(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +q: Nat, +j: Nat, +d: Game.Rot, +n: Nat, h: V.Drawn(f, vs, i, q, j, d, n)) -> R.Carry(i, f, vs, K.Oven{{q}}, K.At{{j, d, n}}):
  match i:
    case K.Coal{{}}:
      s => R.longer(K.Coal{{}}, f, vs, K.At{{j, d, n}}, K.Oven{{q}}, h, s)
    case K.Sand{{}}:
      s => R.longer(K.Sand{{}}, f, vs, K.At{{j, d, n}}, K.Oven{{q}}, h, s)
    case K.Sil{{}}:
      s => R.longer(K.Sil{{}}, f, vs, K.Oven{{q}}, K.At{{j, d, n}}, Inl{{h}}, s)

def taken(+f: +List<K.Sides>, +vs: +List<V.View>, +q: Nat, +j: Nat, +d: Game.Rot, +n: Nat, h: V.Taken(f, vs, q, j, d, n)) -> R.Carry(K.Sil{{}}, f, vs, K.Oven{{q}}, K.At{{j, d, n}}):
  s => R.longer(K.Sil{{}}, f, vs, K.Oven{{q}}, K.At{{j, d, n}}, Inr{{h}}, s)
'''
open(f,'w').write(o)
