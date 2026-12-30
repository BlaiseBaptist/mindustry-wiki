f='model/LastFire.bend'; o=open(f).read()
i=o.find("\n# What an unloader lets through"); o=o[:i] if i>=0 else o
B=["Smelter","Node","Conveyor","Titanium","Armored","Plastanium","Junction","Bridge","Phase","Sorter","Inverted","Router","Distributor","Overflow","Underflow","Unloader","Driver","Void"]
def T(b): return f"B.Tile{{B.{b}{{}}, x, y, r, z, to, ls}}"
CTX="+v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat"
o+='''
# What an unloader lets through; it holds it in one way only.
def LetsIt(+i: K.Item, +a: Game.Rot, +n: Nat, +q: K.K) -> Data:
  M.Both(M.Yes(K.east(a, n)), M.Yes(K.ask(K.Lets{i}, q)))

def lets_at(t: B.Tile, +from: B.Block, +i: K.Item, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +a: Game.Rot, +d: Game.Rot, +n: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)), +x: M.Yes(C.draws(from, t, W.item_of(i)))) ->
    LetsIt(i, W.dir_if(W.steers(B.block_of(t)), a), n, W.kind(t, k, g, lx, ly, ts, m)):
  match t:
    case B.Tile{b, +x1, +y1, +r, +z, +to, +ls}:
      match b:
'''.replace("+x1, +y1","+x0, +y0")
for b in B:
    tt=f"B.Tile{{B.{b}{{}}, x0, y0, r, z, to, ls}}"
    if b=="Unloader": pr="(I.east_zero(d, n, po), I.to_yes(K.pick(i, H.lets(z, M.Coal{}), H.lets(z, M.Sand{}), H.lets(z, M.Silicon{})), H.lets(z, W.item_of(i)), I.pick_lets(i, z), lets_of(from, z, W.item_of(i), x)))"
    else: pr=f"S.false_yes(LetsIt(i, W.dir_if(W.steers(B.{b}{{}}), a), n, W.kind({tt}, k, g, lx, ly, ts, m)), x)"
    o+=f"        case B.{b}{{}}:\n          {pr}\n"
lo='''def lets_of(from: B.Block, +z: Maybe<&2, M.Item>, +it: M.Item, +x: M.Yes(C.drawn_by(B.Unloader{}, from, z, it))) -> M.Yes(H.lets(z, it)):
  match from:
'''+"".join(f"    case B.{b}{{}}:\n      "+("x" if b in("Smelter","Plastanium") else "S.false_yes(M.Yes(H.lets(z, it)), x)")+"\n" for b in B)+"\n"
o=o.replace("def lets_at(",lo+"def lets_at(")
gv='''
def oven_gives(u: B.Tile, +ts: +List<B.Tile>, +l: Nat, +d: Game.Rot, +o: Game.Rot, +it: M.Item, +h: {W.is_oven(B.block_of(u)) == True{} : Bool}, +x: M.Yes(C.gives(u, ts, l, d, o, it))) -> M.Yes(M.same_item(it, M.Silicon{})):
  match u:
    case B.Tile{b, +x0, +y0, +r, +z, +to, +ls}:
      match b:
'''+"".join(f"        case B.{b}{{}}:\n          "+("x" if b=="Smelter" else "S.false_yes(M.Yes(M.same_item(it, M.Silicon{})), h)")+"\n" for b in B)
o+=gv+f'''
# Silicon that the smelter puts into a block at its side.
def takes_out(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +q: Nat, +j: Nat, +d: Game.Rot, +n: Nat, +si: M.Yes(M.same_item(W.item_of(i), M.Silicon{{}})), h: V.Taken(f, vs, q, j, d, n)) -> R.Carry(i, f, vs, K.Oven{{q}}, K.At{{j, d, n}}):
  match i:
    case K.Coal{{}}:
      S.false_yes(R.Carry(K.Coal{{}}, f, vs, K.Oven{{q}}, K.At{{j, d, n}}), si)
    case K.Sand{{}}:
      S.false_yes(R.Carry(K.Sand{{}}, f, vs, K.Oven{{q}}, K.At{{j, d, n}}), si)
    case K.Sil{{}}:
      taken(f, vs, q, j, d, n, h)

def out_given({CTX}, +o: Game.Rot, +si: M.Yes(M.same_item(W.item_of(i), M.Silicon{{}})), +po: M.Yes(I.poised(B.block_of(t), d, n)), +w: M.Yes(K.ask(K.Take{{G.tn(G.turn_of(E.frame(v)), o), 0n, E.dir(v, t, d), n}}, E.kind(v, t, k))),
    x: S.Fired(G.js_of(p), E.foot(v), K.back(G.tn(G.turn_of(E.frame(v)), o)), q)) -> E.carry(v, i, K.Oven{{q}}, E.at(v, t, d, n)):
  (+j, (+mj, y)) = x
  +a = {{G.tn(G.turn_of(E.frame(v)), o) : Game.Rot}}
  +e = {{Equal.sym(Game.Rot, K.back(K.back(a)), a, R.back_back(a)) : {{a == K.back(K.back(a)) : Game.Rot}}}}
  R.and_on(i, E.foot(v), E.view(v), K.Oven{{q}}, K.At{{j, E.dir(v, t, d), n}}, E.at(v, t, d, n),
    takes_out(i, E.foot(v), E.view(v), q, j, E.dir(v, t, d), n, si, (K.back(a), (y, (%e : M.Yes(V.tile(E.view(v), j, K.Take{{_, 0n, E.dir(v, t, d), n}}))
      R.asks(E.view(v), j, E.kind(v, t, k), K.Take{{a, 0n, E.dir(v, t, d), n}}, R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), j, E.are_of(v, fa, k, t, s, p, h), mj), w))))),
    E.of_tile(v, fa, i, k, t, s, p, h, d, n, po, j, mj))

def out_drawn({CTX}, +o: Game.Rot, +po: M.Yes(I.poised(B.block_of(t), d, n)), +w: LetsIt(i, E.dir(v, t, d), n, E.kind(v, t, k)),
    x: S.Fired(G.js_of(p), E.foot(v), K.back(G.tn(G.turn_of(E.frame(v)), o)), q)) -> E.carry(v, i, K.Oven{{q}}, E.at(v, t, d, n)):
  (+j, (+mj, y)) = x
  +a = {{G.tn(G.turn_of(E.frame(v)), o) : Game.Rot}}
  R.and_on(i, E.foot(v), E.view(v), K.Oven{{q}}, K.At{{j, E.dir(v, t, d), n}}, E.at(v, t, d, n),
    drawn(i, E.foot(v), E.view(v), q, j, E.dir(v, t, d), n, (K.back(a), (y, (S.fst(M.Yes(K.east(E.dir(v, t, d), n)), M.Yes(K.ask(K.Lets{{i}}, E.kind(v, t, k))), w),
      R.asks(E.view(v), j, E.kind(v, t, k), K.Lets{{i}}, R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), j, E.are_of(v, fa, k, t, s, p, h), mj), S.snd(M.Yes(K.east(E.dir(v, t, d), n)), M.Yes(K.ask(K.Lets{{i}}, E.kind(v, t, k))), w)))))),
    E.of_tile(v, fa, i, k, t, s, p, h, d, n, po, j, mj))

def out_side({CTX}, +e: Game.Rot, +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +mm: Maybe<&2, Game.Rot>, +em: {{B.touching(u, t) == mm : Maybe<&2, Game.Rot>}},
    +x: M.Yes(C.by_side(mm, u, t, E.site(v), W.item_of(i), C.Stop{{l, e, 0n}}, k, C.Stop{{k, d, n}}))) -> E.carry(v, i, K.Oven{{q}}, E.at(v, t, d, n)):
  match mm:
    case None{{}}:
      S.false_yes(E.carry(v, i, K.Oven{{q}}, E.at(v, t, d, n)), x)
    case Some{{+o}}:
      +it = {{W.item_of(i) : M.Item}}
      +aa = {{C.same_stop(C.arrive(B.block_of(t), k, o, 0n), C.Stop{{k, d, n}}) : Bool}}
      +ss = {{C.shallow(C.Stop{{k, d, n}}) : Bool}}
      +gg = {{C.gives(u, E.site(v), l, e, o, it) : Bool}}
      +tt = {{C.takes(t, E.site(v), o, B.is_belt(B.block_of(u)), it) : Bool}}
      +dd = {{C.draws(B.block_of(u), t, it) : Bool}}
      +xa = {{M.left(aa && ss, (gg && tt) || dd, x) : M.Yes(aa && ss)}}
      +po = {{E.lands(B.block_of(t), k, o, 0n, k, d, n, M.left(aa, ss, xa), M.right(aa, ss, xa)) : M.Yes(I.poised(B.block_of(t), d, n))}}
      C.or_do(gg && tt, dd, E.carry(v, i, K.Oven{{q}}, E.at(v, t, d, n)), M.right(aa && ss, (gg && tt) || dd, x),
        +y => out_given(v, fa, i, k, t, s, p, h, l, u, q, c, hq, d, n, o, oven_gives(u, E.site(v), l, e, o, it, f_is(v, l, u, q, c, hq), M.left(gg, tt, y)), po,
          U.takes_ok(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), i, o, 0n, B.is_belt(B.block_of(u)), k, k, d, n, E.s_no(v, k, t, s, p, h), E.s_nv(v, k, t, s, p, h), ct, M.right(aa, ss, xa), M.left(aa, ss, xa), M.right(gg, tt, y)),
          met_fire(v, fa, k, t, s, p, h, l, u, q, c, hq, o, em)),
        +y => out_drawn(v, fa, i, k, t, s, p, h, l, u, q, c, hq, d, n, o, po, lets_at(t, B.block_of(u), i, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), G.tn(G.turn_of(E.frame(v)), d), d, n, po, y), met_fire(v, fa, k, t, s, p, h, l, u, q, c, hq, o, em)))

def hop_out({CTX}, +e: Game.Rot, +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))),
    +x: M.Yes(C.hopped(u, t, E.site(v), W.item_of(i), C.Stop{{l, e, 0n}}, k, C.Stop{{k, d, n}}))) -> E.carry(v, i, K.Oven{{q}}, E.at(v, t, d, n)):
  +ts = {{E.site(v) : +List<B.Tile>}}
  +a = {{C.by_side(B.touching(u, t), u, t, ts, W.item_of(i), C.Stop{{l, e, 0n}}, k, C.Stop{{k, d, n}}) : Bool}}
  +b = {{C.by_link(B.link_way(ts, u), C.Stop{{k, d, n}}) : Bool}}
  +w = {{C.by_stack(u, ts, k, C.Stop{{k, d, n}}) : Bool}}
  C.or_do(a, b || w, E.carry(v, i, K.Oven{{q}}, E.at(v, t, d, n)), x,
    +y => out_side(v, fa, i, k, t, s, p, h, l, u, q, c, hq, d, n, e, ct, B.touching(u, t), {{==}}, y),
    +y => C.or_do(b, w, E.carry(v, i, K.Oven{{q}}, E.at(v, t, d, n)), y,
      +g => Empty.absurd(E.carry(v, i, K.Oven{{q}}, E.at(v, t, d, n)), oven_span(B.block_of(u), f_is(v, l, u, q, c, hq), C.link_owner(u, ts, C.Stop{{k, d, n}}, g))),
      +g => Empty.absurd(E.carry(v, i, K.Oven{{q}}, E.at(v, t, d, n)), oven_stack(B.block_of(u), f_is(v, l, u, q, c, hq), M.left(B.stack_block(B.block_of(u)), B.is_place(C.ahead_of(ts, u), k), M.left(B.stack_block(B.block_of(u)) && B.is_place(C.ahead_of(ts, u), k), C.same_stop(C.Stop{{k, Game.East{{}}, 0n}}, C.Stop{{k, d, n}}), g))))))
'''
o=o.rstrip()
if o.endswith("\n)"): o=o[:-2]
open(f,'w').write(o+"\n")
