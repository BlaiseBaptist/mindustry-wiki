import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandAsk.bend as K
import ./RandFrame.bend as Fr
import ./RandGive.bend as H
import ./RandRefs.bend as F
import ./RandSide.bend as S

# The searches among the neighbours find the same for a part alone as in the whole print.

# ---- The belt ahead ----

def low_away(b: Maybe<&2, G.Cell>, p: Maybe<&2, G.Part>, item: Nat, s: Bool, own: +List<Bool>, h: F.Yes(F.refuses(p, S.kindm(b, s, own), item))) -> {G.low_of(b) == M.one() : U32}:
  match b p:
    case None{} _:
      {==}
    case Some{G.Belt{+load, +low, +nap}} None{}:
      Empty.absurd({low == M.one() : U32}, M.clash(h))
    case Some{G.Belt{+load, +low, +nap}} Some{G.Track{+speed0, +armored0, +rot0, +front0, +aligned0}}:
      Empty.absurd({low == M.one() : U32}, M.clash(h))
    case Some{G.Belt{+load, +low, +nap}} Some{G.Oven{+powered0, +late0, +gain0, +full0, +near0}}:
      Empty.absurd({low == M.one() : U32}, M.clash(h))
    case Some{G.Belt{+load, +low, +nap}} Some{G.Hub{+near0}}:
      Empty.absurd({low == M.one() : U32}, M.clash(h))
    case Some{G.Belt{+load, +low, +nap}} Some{G.Cross{+near0}}:
      Empty.absurd({low == M.one() : U32}, M.clash(h))
    case Some{G.Belt{+load, +low, +nap}} Some{G.Span{+phase0, +powered0, +to0, +open0, +near0}}:
      Empty.absurd({low == M.one() : U32}, M.clash(h))
    case Some{G.Belt{+load, +low, +nap}} Some{G.Gate{+kind0, +set0, +near0}}:
      Empty.absurd({low == M.one() : U32}, M.clash(h))
    case Some{G.Belt{+load, +low, +nap}} Some{G.Lifter{+set0, +kinds0, +grain0, +unit0, +full0}}:
      Empty.absurd({low == M.one() : U32}, M.clash(h))
    case Some{G.Belt{+load, +low, +nap}} Some{G.Stack{+dock0, +front0, +near0}}:
      Empty.absurd({low == M.one() : U32}, M.clash(h))
    case Some{G.Belt{+load, +low, +nap}} Some{G.Sink{+goal0}}:
      Empty.absurd({low == M.one() : U32}, M.clash(h))
    case Some{G.Belt{+load, +low, +nap}} Some{G.Fixed{}}:
      Empty.absurd({low == M.one() : U32}, M.clash(h))
    case Some{G.Craft{+k0, +held0, +progress0, +turn0}} _:
      {==}
    case Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}} _:
      {==}
    case Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}} _:
      {==}
    case Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}} _:
      {==}
    case Some{G.Flips{+e0, +n0, +w0, +s0}} _:
      {==}
    case Some{G.Lift{+timer0, +last0, +ps0}} _:
      {==}
    case Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}} _:
      {==}
    case Some{G.Still{}} _:
      {==}

def low_same.go(+c: Fr.Frame, +fit: Fr.Fit(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +k: Nat, +h: F.Yes(Fr.ref(c, k, 0n)), d: Fr.Dec(Fr.in_part(c, k))) ->
    {G.low_of(S.get(K.full(c, cs), k)) == G.low_of(S.get(cs, k)) : U32}:
  match d:
    case Inl{e}:
      %Equal.sym(Maybe<&2, G.Cell>, S.get(K.full(c, cs), k), S.get(cs, k), S.get_on(Fr.side(c), cs, Fr.own(c), Fr.others(c), k, e)) : {G.low_of(_) == G.low_of(S.get(cs, k)) : U32}
      {==}
    case Inr{+e}:
      Equal.trans(U32, G.low_of(S.get(K.full(c, cs), k)), M.one(), G.low_of(S.get(cs, k)),
        low_away(S.get(K.full(c, cs), k), List.get(&2, G.Part, Fr.parts(c), k), 0n, Bool.not(Fr.side(c)), Fr.own(c), K.far_whole(c, fit, cs, k, 0n, h, e)),
        Equal.sym(U32, G.low_of(S.get(cs, k)), M.one(), low_away(S.get(cs, k), List.get(&2, G.Part, Fr.parts(c), k), 0n, Bool.not(Fr.side(c)), Fr.own(c), K.far_alone(c, cs, al, k, 0n, h, e))))

def low_same(+c: Fr.Frame, +fit: Fr.Fit(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), m: Maybe<&2, Nat>, h: F.Yes(Fr.freem(c, m))) ->
    {G.low_of(G.cell_at(K.full(c, cs), m)) == G.low_of(G.cell_at(cs, m)) : U32}:
  match m:
    case None{}:
      {==}
    case Some{+k}:
      low_same.go(c, fit, cs, al, k, Fr.ref_of(c, k, 0n, h), Fr.dec(Fr.in_part(c, k)))

def limit_same(aligned: Bool, +c: Fr.Frame, +fit: Fr.Fit(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +m: Maybe<&2, Nat>, h: F.Yes(Fr.freem(c, m))) ->
    {G.limit(aligned, m, K.full(c, cs)) == G.limit(aligned, m, cs) : U32}:
  match aligned:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(U32, G.low_of(G.cell_at(K.full(c, cs), m)), G.low_of(G.cell_at(cs, m)), low_same(c, fit, cs, al, m, h)) :
        {M.rounded((M.one() - M.above(M.gap(), _) : U32)) == M.rounded((M.one() - M.above(M.gap(), G.low_of(G.cell_at(cs, m))) : U32)) : U32}
      {==}

# ---- Offers ----

# The block at place to is one these items may be offered to.
def heard_by(items: +List<Nat>, +c: Fr.Frame, +to: Nat) -> Bool:
  match items:
    case Nil{}:
      True{}
    case Con{+i, r}:
      Fr.ref(c, to, i) && heard_by(r, c, to)

def offered(near: +List<B.Way>, +c: Fr.Frame, +items: +List<Nat>) -> Bool:
  match near:
    case Nil{}:
      True{}
    case Con{B.Way{+to, dir}, r}:
      heard_by(items, c, to) && offered(r, c, items)

def items_of(o: G.Offer) -> +List<Nat>:
  match o:
    case G.Offer{items, open, skip}:
      items

def free_by(items: +List<Nat>, +c: Fr.Frame, +to: Nat, +h: F.Yes(Fr.free(c, to))) -> F.Yes(heard_by(items, c, to)):
  match items:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      M.joined(Fr.ref(c, to, i), heard_by(r, c, to), Fr.ref_of(c, to, i, h), free_by(r, c, to, h))

# Neighbours that may be offered anything.
def free_offer(near: +List<B.Way>, +c: Fr.Frame, +items: +List<Nat>, +h: F.Yes(Fr.frees(near, c))) -> F.Yes(offered(near, c, items)):
  match near:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      M.joined(heard_by(items, c, to), offered(r, c, items), free_by(items, c, to, M.left(Fr.free(c, to), Fr.frees(r, c), h)), free_offer(r, c, items, M.right(Fr.free(c, to), Fr.frees(r, c), h)))

def none_offer(near: +List<B.Way>, +c: Fr.Frame) -> F.Yes(offered(near, c, Nil{})):
  match near:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      none_offer(r, c)

def more_offer(near: +List<B.Way>, +c: Fr.Frame, +i: Nat, +js: +List<Nat>, +h: F.Yes(Fr.heard(near, c, i)), +g: F.Yes(offered(near, c, js))) -> F.Yes(offered(near, c, i <> js)):
  match near:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      M.joined(Fr.ref(c, to, i) && heard_by(js, c, to), offered(r, c, i <> js),
        M.joined(Fr.ref(c, to, i), heard_by(js, c, to), M.left(Fr.ref(c, to, i), Fr.heard(r, c, i), h), M.left(heard_by(js, c, to), offered(r, c, js), g)),
        more_offer(r, c, i, js, M.right(Fr.ref(c, to, i), Fr.heard(r, c, i), h), M.right(heard_by(js, c, to), offered(r, c, js), g)))

def one_offer(+near: +List<B.Way>, +c: Fr.Frame, +i: Nat, h: F.Yes(Fr.heard(near, c, i))) -> F.Yes(offered(near, c, [i])):
  more_offer(near, c, i, Nil{}, h, none_offer(near, c))

# ---- The first that accepts ----

def WantOk(+c: Fr.Frame, +to: Nat, m: Maybe<&2, Nat>) -> Data:
  match m:
    case None{}:
      F.Fact()
    case Some{i}:
      F.Yes(Fr.ref(c, to, i))

def Wants(+c: Fr.Frame, +to: Nat, x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>) -> Data:
  M.Both({x == y : Maybe<&2, Nat>}, WantOk(c, to, y))

def taken_same(ok: Bool, +i: Nat, -f: Unit -> Maybe<&2, Nat>, -g: Unit -> Maybe<&2, Nat>, +c: Fr.Frame, +to: Nat, h: F.Yes(Fr.ref(c, to, i)), r: Wants(c, to, f(Unit{}), g(Unit{}))) ->
    Wants(c, to, G.first_taken(ok, i, f), G.first_taken(ok, i, g)):
  match ok:
    case True{}:
      ({==}, h)
    case False{}:
      r

def wanted_same(items: +List<Nat>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +f: B.From, +to: Nat, +dir: Game.Rot, +h: F.Yes(heard_by(items, c, to))) ->
    Wants(c, to, G.wanted_one(items, Fr.parts(c), K.full(c, cs), f, to, dir), G.wanted_one(items, Fr.parts(c), cs, f, to, dir)):
  match items:
    case Nil{}:
      ({==}, {==})
    case Con{+i, +r}:
      +p = List.get(&2, G.Part, Fr.parts(c), to)
      +hi = M.left(Fr.ref(c, to, i), heard_by(r, c, to), h)
      %Equal.sym(Bool, G.accepts(3n, Fr.parts(c), K.full(c, cs), Some{to}, p, S.get(K.full(c, cs), to), dir, f, i), G.accepts(3n, Fr.parts(c), cs, Some{to}, p, S.get(cs, to), dir, f, i),
        K.ask(3n, c, fit, sh, cs, al, Some{to}, dir, f, i, hi)) :
        Wants(c, to, G.first_taken(_, i, u => G.wanted_one(r, Fr.parts(c), K.full(c, cs), f, to, dir)), G.wanted_one(i <> r, Fr.parts(c), cs, f, to, dir))
      taken_same(G.accepts(3n, Fr.parts(c), cs, Some{to}, p, S.get(cs, to), dir, f, i), i, u => G.wanted_one(r, Fr.parts(c), K.full(c, cs), f, to, dir), u => G.wanted_one(r, Fr.parts(c), cs, f, to, dir),
        c, to, hi, wanted_same(r, c, fit, sh, cs, al, f, to, dir, M.right(Fr.ref(c, to, i), heard_by(r, c, to), h)))

def way_to(w: B.Way) -> Nat:
  match w:
    case B.Way{to, dir}:
      to

def wants_if_same(ok: Bool, +items: +List<Nat>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +f: B.From, +to: Nat, +dir: Game.Rot, +h: F.Yes(heard_by(items, c, to))) ->
    Wants(c, to, G.wants_if(ok, items, Fr.parts(c), K.full(c, cs), f, to, dir), G.wants_if(ok, items, Fr.parts(c), cs, f, to, dir)):
  match ok:
    case True{}:
      wanted_same(items, c, fit, sh, cs, al, f, to, dir, h)
    case False{}:
      ({==}, {==})

def due_same(now: Bool, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +f: B.From, o: G.Offer, +to: Nat, +dir: Game.Rot, h: F.Yes(heard_by(items_of(o), c, to))) ->
    Wants(c, to, G.due(now, Fr.parts(c), K.full(c, cs), f, o, B.Way{to, dir}), G.due(now, Fr.parts(c), cs, f, o, B.Way{to, dir})):
  match now o:
    case False{} _:
      ({==}, {==})
    case True{} G.Offer{+items, +open, +skip}:
      wants_if_same(B.bit(open, dir) && Bool.not(B.skipped(skip, to)), items, c, fit, sh, cs, al, f, to, dir, h)

def FoundOk(+c: Fr.Frame, m: Maybe<&2, G.Found>) -> Data:
  match m:
    case None{}:
      F.Fact()
    case Some{G.Found{k, +to, dir, item}}:
      F.Yes(Fr.ref(c, to, item))

def Finds(+c: Fr.Frame, x: Maybe<&2, G.Found>, +y: Maybe<&2, G.Found>) -> Data:
  M.Both({x == y : Maybe<&2, G.Found>}, FoundOk(c, y))

def found_same(m: Maybe<&2, Nat>, +c: Fr.Frame, +to: Nat, +dir: Game.Rot, +k: Nat, -f: Unit -> Maybe<&2, G.Found>, -g: Unit -> Maybe<&2, G.Found>, w: WantOk(c, to, m), r: Finds(c, f(Unit{}), g(Unit{}))) ->
    Finds(c, G.found(m, B.Way{to, dir}, k, f), G.found(m, B.Way{to, dir}, k, g)):
  match m:
    case None{}:
      r
    case Some{i}:
      ({==}, w)

def seek_step(+m: Maybe<&2, Nat>, +n: Maybe<&2, Nat>, +c: Fr.Frame, +to: Nat, +dir: Game.Rot, +k: Nat, -f: Unit -> Maybe<&2, G.Found>, -g: Unit -> Maybe<&2, G.Found>, s: Wants(c, to, m, n), r: Finds(c, f(Unit{}), g(Unit{}))) ->
    Finds(c, G.found(m, B.Way{to, dir}, k, f), G.found(n, B.Way{to, dir}, k, g)):
  (e, w) = s
  %Equal.sym(Maybe<&2, Nat>, m, n, e) : Finds(c, G.found(_, B.Way{to, dir}, k, f), G.found(n, B.Way{to, dir}, k, g))
  found_same(n, c, to, dir, k, f, g, w, r)

def seek_same(near: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +f: B.From, +o: G.Offer, +h: F.Yes(offered(near, c, items_of(o)))) ->
    Finds(c, G.seek(near, k, turn, late, Fr.parts(c), K.full(c, cs), f, o), G.seek(near, k, turn, late, Fr.parts(c), cs, f, o)):
  match near:
    case Nil{}:
      ({==}, {==})
    case Con{B.Way{+to, +dir}, +r}:
      +now = Bool.not(Bool.xor(Nat.is_le(turn, k), late))
      seek_step(G.due(now, Fr.parts(c), K.full(c, cs), f, o, B.Way{to, dir}), G.due(now, Fr.parts(c), cs, f, o, B.Way{to, dir}), c, to, dir, k,
        u => G.seek(r, 1n+k, turn, late, Fr.parts(c), K.full(c, cs), f, o), u => G.seek(r, 1n+k, turn, late, Fr.parts(c), cs, f, o),
        due_same(now, c, fit, sh, cs, al, f, o, to, dir, M.left(heard_by(items_of(o), c, to), offered(r, c, items_of(o)), h)),
        seek_same(r, 1n+k, turn, late, c, fit, sh, cs, al, f, o, M.right(heard_by(items_of(o), c, to), offered(r, c, items_of(o)), h)))

def early_ok(m: Maybe<&2, G.Found>, +c: Fr.Frame, w: FoundOk(c, m), +near: +List<B.Way>, +turn: Nat, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +f: B.From, +o: G.Offer, h: F.Yes(offered(near, c, items_of(o)))) ->
    Finds(c, G.or_early(m, near, turn, Fr.parts(c), K.full(c, cs), f, o), G.or_early(m, near, turn, Fr.parts(c), cs, f, o)):
  match m:
    case Some{G.Found{k, +to, dir, item}}:
      ({==}, w)
    case None{}:
      seek_same(near, 0n, turn, False{}, c, fit, sh, cs, al, f, o, h)

def early_same(+m: Maybe<&2, G.Found>, +n: Maybe<&2, G.Found>, +c: Fr.Frame, s: Finds(c, m, n), +near: +List<B.Way>, +turn: Nat, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +f: B.From, +o: G.Offer, h: F.Yes(offered(near, c, items_of(o)))) ->
    Finds(c, G.or_early(m, near, turn, Fr.parts(c), K.full(c, cs), f, o), G.or_early(n, near, turn, Fr.parts(c), cs, f, o)):
  (e, w) = s
  %Equal.sym(Maybe<&2, G.Found>, m, n, e) : Finds(c, G.or_early(_, near, turn, Fr.parts(c), K.full(c, cs), f, o), G.or_early(n, near, turn, Fr.parts(c), cs, f, o))
  early_ok(n, c, w, near, turn, fit, sh, cs, al, f, o, h)

def scan_same(+near: +List<B.Way>, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +f: B.From, +o: G.Offer, +h: F.Yes(offered(near, c, items_of(o)))) ->
    Finds(c, G.scan(near, turn, Fr.parts(c), K.full(c, cs), f, o), G.scan(near, turn, Fr.parts(c), cs, f, o)):
  early_same(G.seek(near, 0n, turn, True{}, Fr.parts(c), K.full(c, cs), f, o), G.seek(near, 0n, turn, True{}, Fr.parts(c), cs, f, o), c,
    seek_same(near, 0n, turn, True{}, c, fit, sh, cs, al, f, o, h), near, turn, fit, sh, cs, al, f, o, h)

# ---- And what it gets ----

def whole_sent(+c: Fr.Frame, m: Maybe<&2, G.Sent>) -> Maybe<&2, G.Sent>:
  match m:
    case None{}:
      None{}
    case Some{G.Sent{k, item, w}}:
      Some{G.Sent{k, item, Fr.whole(c, w)}}

def GoodSent(+c: Fr.Frame, m: Maybe<&2, G.Sent>) -> Data:
  match m:
    case None{}:
      F.Fact()
    case Some{G.Sent{k, item, w}}:
      H.Good(c, w)

def SimSent(+c: Fr.Frame, x: Maybe<&2, G.Sent>, +y: Maybe<&2, G.Sent>) -> Data:
  M.Both({x == whole_sent(c, y) : Maybe<&2, G.Sent>}, GoodSent(c, y))

def emit_ok(m: Maybe<&2, G.Found>, +c: Fr.Frame, w0: FoundOk(c, m), +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +f: B.From, +w: G.Work, +g: H.Good(c, w)) ->
    SimSent(c, G.emit(m, Fr.parts(c), t, f, Fr.whole(c, w)), G.emit(m, Fr.parts(c), t, f, w)):
  match m:
    case None{}:
      ({==}, {==})
    case Some{G.Found{+k, +to, +dir, +item}}:
      +p = List.get(&2, G.Part, Fr.parts(c), to)
      +v = G.hand(3n, Fr.parts(c), t, Some{to}, p, S.get(G.cells_of(w), to), dir, f, item, w)
      H.from(c, G.hand(3n, Fr.parts(c), t, Some{to}, p, S.get(K.full(c, G.cells_of(w)), to), dir, f, item, Fr.whole(c, w)), v, H.hand(3n, c, fit, sh, t, Some{to}, dir, f, item, w, g, w0),
        u => SimSent(c, Some{G.Sent{1n+k, item, u}}, Some{G.Sent{1n+k, item, v}}), gv => ({==}, gv))

def emit_same(+m: Maybe<&2, G.Found>, +n: Maybe<&2, G.Found>, +c: Fr.Frame, s: Finds(c, m, n), +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +f: B.From, +w: G.Work, +g: H.Good(c, w)) ->
    SimSent(c, G.emit(m, Fr.parts(c), t, f, Fr.whole(c, w)), G.emit(n, Fr.parts(c), t, f, w)):
  (e, o) = s
  %Equal.sym(Maybe<&2, G.Found>, m, n, e) : SimSent(c, G.emit(_, Fr.parts(c), t, f, Fr.whole(c, w)), G.emit(n, Fr.parts(c), t, f, w))
  emit_ok(n, c, o, fit, sh, t, f, w, g)

def unload_same(+c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: G.Offer, +w: G.Work, +g: H.Good(c, w), h: F.Yes(offered(near, c, items_of(o)))) ->
    SimSent(c, G.unload(Fr.parts(c), t, me, near, turn, o, Fr.whole(c, w)), G.unload(Fr.parts(c), t, me, near, turn, o, w)):
  emit_same(G.scan(near, turn, Fr.parts(c), K.full(c, G.cells_of(w)), B.plain(me), o), G.scan(near, turn, Fr.parts(c), G.cells_of(w), B.plain(me), o), c,
    scan_same(near, turn, c, fit, sh, G.cells_of(w), H.alone_of(c, w, g), B.plain(me), o, h), fit, sh, t, B.plain(me), w, g)

# ---- Unloaders ----

def ref_on(+c: Fr.Frame, +k: Nat, +item: Nat, h: F.Yes(Fr.in_part(c, k))) -> F.Yes(Fr.ref(c, k, item)):
  Fr.or_left(Fr.in_part(c, k), F.refuses(List.get(&2, G.Part, Fr.parts(c), k), S.kind_at(Fr.away(c), k), item), h)

def stats_same(ps: +List<B.Partner>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +me: Nat, +item: Nat, +g: G.Grain, +h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) ->
    {G.stats(ps, Fr.parts(c), K.full(c, cs), me, item, g) == G.stats(ps, Fr.parts(c), cs, me, item, g) : +List<B.Stat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      +e = M.left(S.on(Fr.side(c), Fr.own(c), to), S.tidy(r, Fr.side(c), Fr.own(c)), h)
      +p = List.get(&2, G.Part, Fr.parts(c), to)
      +was = {B.Stat{to, dir, used, G.load_of(g, S.get(cs, to), item), G.gives_at(p, S.get(cs, to), item), G.accepts(3n, Fr.parts(c), cs, Some{to}, p, S.get(cs, to), dir, B.plain(me), item)} : B.Stat}
      %stats_same(r, c, fit, sh, cs, al, me, item, g, M.right(S.on(Fr.side(c), Fr.own(c), to), S.tidy(r, Fr.side(c), Fr.own(c)), h)) :
        {G.stats(B.Partner{to, dir, used} <> r, Fr.parts(c), K.full(c, cs), me, item, g) == was <> _ : +List<B.Stat>}
      %Equal.sym(Bool, G.accepts(3n, Fr.parts(c), K.full(c, cs), Some{to}, p, S.get(K.full(c, cs), to), dir, B.plain(me), item), G.accepts(3n, Fr.parts(c), cs, Some{to}, p, S.get(cs, to), dir, B.plain(me), item),
        K.ask(3n, c, fit, sh, cs, al, Some{to}, dir, B.plain(me), item, ref_on(c, to, item, e))) :
        {B.Stat{to, dir, used, G.load_of(g, S.get(K.full(c, cs), to), item), G.gives_at(p, S.get(K.full(c, cs), to), item), _} <> G.stats(r, Fr.parts(c), K.full(c, cs), me, item, g) == was <> G.stats(r, Fr.parts(c), K.full(c, cs), me, item, g) : +List<B.Stat>}
      %Equal.sym(Maybe<&2, G.Cell>, S.get(K.full(c, cs), to), S.get(cs, to), S.get_on(Fr.side(c), cs, Fr.own(c), Fr.others(c), to, e)) :
        {B.Stat{to, dir, used, G.load_of(g, _, item), G.gives_at(p, _, item), G.accepts(3n, Fr.parts(c), cs, Some{to}, p, S.get(cs, to), dir, B.plain(me), item)} <> G.stats(r, Fr.parts(c), K.full(c, cs), me, item, g) == was <> G.stats(r, Fr.parts(c), K.full(c, cs), me, item, g) : +List<B.Stat>}
      {==}

def try_same(+ps: +List<B.Partner>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +me: Nat, +item: Nat, +g: G.Grain, +h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) ->
    {G.try(ps, Fr.parts(c), K.full(c, cs), me, item, g) == G.try(ps, Fr.parts(c), cs, me, item, g) : Maybe<&2, G.Chosen>}:
  %Equal.sym(+List<B.Stat>, G.stats(ps, Fr.parts(c), K.full(c, cs), me, item, g), G.stats(ps, Fr.parts(c), cs, me, item, g), stats_same(ps, c, fit, sh, cs, al, me, item, g, h)) :
    {G.chosen(B.distinct(_, False{}, False{}), item, _) == G.try(ps, Fr.parts(c), cs, me, item, g) : Maybe<&2, G.Chosen>}
  {==}

def or_try_same(a: Maybe<&2, G.Chosen>, -f: Unit -> Maybe<&2, G.Chosen>, -g: Unit -> Maybe<&2, G.Chosen>, e: {f(Unit{}) == g(Unit{}) : Maybe<&2, G.Chosen>}) -> {G.or_try(a, f) == G.or_try(a, g) : Maybe<&2, G.Chosen>}:
  match a:
    case Some{x}:
      {==}
    case None{}:
      e

def seek_item_same(n: Nat, +i: Nat, +kinds: Nat, +ps: +List<B.Partner>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +me: Nat, +g: G.Grain, +h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) ->
    {G.seek_item(n, i, kinds, ps, Fr.parts(c), K.full(c, cs), me, g) == G.seek_item(n, i, kinds, ps, Fr.parts(c), cs, me, g) : Maybe<&2, G.Chosen>}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      +j = G.wrapped(i, kinds)
      %Equal.sym(Maybe<&2, G.Chosen>, G.try(ps, Fr.parts(c), K.full(c, cs), me, i, g), G.try(ps, Fr.parts(c), cs, me, i, g), try_same(ps, c, fit, sh, cs, al, me, i, g, h)) :
        {G.or_try(_, u => G.seek_item(m, j, kinds, ps, Fr.parts(c), K.full(c, cs), me, g)) == G.seek_item(1n+m, i, kinds, ps, Fr.parts(c), cs, me, g) : Maybe<&2, G.Chosen>}
      or_try_same(G.try(ps, Fr.parts(c), cs, me, i, g), u => G.seek_item(m, j, kinds, ps, Fr.parts(c), K.full(c, cs), me, g), u => G.seek_item(m, j, kinds, ps, Fr.parts(c), cs, me, g),
        seek_item_same(m, j, kinds, ps, c, fit, sh, cs, al, me, g, h))

def choose_same(set: Maybe<&2, Nat>, +last: Nat, +kinds: Nat, +ps: +List<B.Partner>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: K.Alone(c, cs), +me: Nat, +g: G.Grain, +h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) ->
    {G.choose(set, last, kinds, ps, Fr.parts(c), K.full(c, cs), me, g) == G.choose(set, last, kinds, ps, Fr.parts(c), cs, me, g) : Maybe<&2, G.Chosen>}:
  match set:
    case Some{+item}:
      try_same(ps, c, fit, sh, cs, al, me, item, g, h)
    case None{}:
      seek_item_same(kinds, G.wrapped(last, kinds), kinds, ps, c, fit, sh, cs, al, me, g, h)
