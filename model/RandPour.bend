import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Ports.bend as P
import ./RandFrame.bend as Fr
import ./RandGive.bend as H
import ./RandJoin.bend as J
import ./RandLone.bend as L
import ./RandMoves.bend as V
import ./RandRefs.bend as F
import ./RandRound.bend as R
import ./RandSide.bend as S
import ./RandStep.bend as T
import ./RandStill.bend as Q
import ./Rate.bend as Rate

# What comes in on belts from outside: each feed belongs to the part that its first block belongs to.

def feed_on(s: Bool, +own: +List<Bool>, f: G.Feed) -> Bool:
  match f:
    case G.Feed{None{}, dir, back, item, rate}:
      s
    case G.Feed{Some{k}, dir, back, item, rate}:
      S.on(s, own, k)

def feed_if(yes: Bool, f: G.Feed, r: +List<G.Feed>) -> +List<G.Feed>:
  match yes:
    case True{}:
      f <> r
    case False{}:
      r

# The feeds of side s, and their backlogs.
def feeds_of(fs: +List<G.Feed>, +s: Bool, +own: +List<Bool>) -> +List<G.Feed>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{+f, r}:
      feed_if(feed_on(s, own, f), f, feeds_of(r, s, own))

def levels_of(fs: +List<G.Feed>, +s: Bool, +own: +List<Bool>, +ls: +List<Nat>) -> +List<Nat>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{f, r}:
      J.sift_if(feed_on(s, own, f), P.head0(ls), levels_of(r, s, own, P.tail0(ls)))

def feed_not(+s: Bool, +own: +List<Bool>, f: G.Feed) -> {feed_on(Bool.not(s), own, f) == Bool.not(feed_on(s, own, f)) : Bool}:
  match f:
    case G.Feed{None{}, dir, back, item, rate}:
      {==}
    case G.Feed{Some{k}, dir, back, item, rate}:
      S.on_not(s, own, k)

# ---- One feed ----

def whole_fill(+c: Fr.Frame, f: G.Fill) -> G.Fill:
  match f:
    case G.Fill{l, n, w}:
      G.Fill{l, n, Fr.whole(c, w)}

def GoodFill(+c: Fr.Frame, f: G.Fill) -> Data:
  match f:
    case G.Fill{l, n, w}:
      H.Good(c, w)

def SimFill(+c: Fr.Frame, x: G.Fill, +y: G.Fill) -> Data:
  M.Both({x == whole_fill(c, y) : G.Fill}, GoodFill(c, y))

def fed_sim(m: Maybe<&2, G.Work>, +c: Fr.Frame, gm: V.GoodMaybe(c, m), +level: Nat, +unit: Nat, +count: Nat, +w: G.Work, +g: H.Good(c, w)) ->
    SimFill(c, G.fed(V.whole_maybe(c, m), level, unit, count, Fr.whole(c, w)), G.fed(m, level, unit, count, w)):
  match m:
    case None{}:
      ({==}, g)
    case Some{v}:
      ({==}, gm)

def from_fill(-c: Fr.Frame, -x: G.Fill, -y: G.Fill, s: SimFill(c, x, y), -P: G.Fill -> Data, r: GoodFill(c, y) -> P(whole_fill(c, y))) -> P(x):
  (e, g) = s
  %Equal.sym(G.Fill, x, whole_fill(c, y), e) : P(_)
  r(g)

def filling(n: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: Nat, +h: F.Yes(Fr.refm(c, entry, item)), x: G.Fill, gx: GoodFill(c, x)) ->
    SimFill(c, G.fill.go(n, Fr.parts(c), t, entry, dir, back, unit, item, whole_fill(c, x)), G.fill.go(n, Fr.parts(c), t, entry, dir, back, unit, item, x)):
  match n x:
    case 0n G.Fill{l, k, w}:
      ({==}, gx)
    case 1n++p G.Fill{+l, +k, +w}:
      +g = {gx : H.Good(c, w)}
      +ripe = Nat.is_le(unit, l)
      +y = G.ripe_give(ripe, Fr.parts(c), t, entry, dir, B.supply(back), item, w)
      +z = G.fed(y, l, unit, k, w)
      from_fill(c, G.fed(G.ripe_give(ripe, Fr.parts(c), t, entry, dir, B.supply(back), item, Fr.whole(c, w)), l, unit, k, Fr.whole(c, w)), z,
        V.from_maybe(c, G.ripe_give(ripe, Fr.parts(c), t, entry, dir, B.supply(back), item, Fr.whole(c, w)), y, V.ripe_same(ripe, c, fit, sh, t, entry, dir, B.supply(back), item, w, g, h),
          u => SimFill(c, G.fed(u, l, unit, k, Fr.whole(c, w)), z), gy => fed_sim(y, c, gy, l, unit, k, w, g)),
        u => SimFill(c, G.fill.go(p, Fr.parts(c), t, entry, dir, back, unit, item, u), G.fill.go(p, Fr.parts(c), t, entry, dir, back, unit, item, z)),
        gz => filling(p, c, fit, sh, t, entry, dir, back, unit, item, h, z, gz))

def entry_ref(+c: Fr.Frame, e: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: Nat, +rate: Rate.Rate, h: F.Yes(feed_on(Fr.side(c), Fr.own(c), G.Feed{e, dir, back, item, rate}))) -> F.Yes(Fr.refm(c, e, item)):
  match e:
    case None{}:
      {==}
    case Some{+k}:
      Fr.or_left(Fr.in_part(c, k), F.refuses(List.get(&2, G.Part, Fr.parts(c), k), S.kind_at(Fr.away(c), k), item), h)

def capped_same(+unit: Nat, y: G.Fill, +c: Fr.Frame, g: GoodFill(c, y)) -> SimFill(c, G.capped(unit, whole_fill(c, y)), G.capped(unit, y)):
  match y:
    case G.Fill{l, n, w}:
      ({==}, g)

def fill_same(f: G.Feed, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +level: Nat, +w: G.Work, +g: H.Good(c, w), h: F.Yes(feed_on(Fr.side(c), Fr.own(c), f))) -> SimFill(c, G.fill(f, Fr.parts(c), t, level, Fr.whole(c, w)), G.fill(f, Fr.parts(c), t, level, w)):
  match f:
    case G.Feed{+entry, +dir, +back, +item, +rate}:
      +x = {G.Fill{Nat.add(Rate.num(rate), level), 0n, w} : G.Fill}
      +y = G.fill.go(6n, Fr.parts(c), t, entry, dir, back, Rate.den(rate), item, x)
      from_fill(c, G.fill.go(6n, Fr.parts(c), t, entry, dir, back, Rate.den(rate), item, whole_fill(c, x)), y,
        filling(6n, c, fit, sh, t, entry, dir, back, Rate.den(rate), item, entry_ref(c, entry, dir, back, item, rate, h), x, g),
        u => SimFill(c, G.capped(Rate.den(rate), u), G.capped(Rate.den(rate), y)), gy => capped_same(Rate.den(rate), y, c, gy))

# ---- One feed in the whole print ----

def work_in(f: G.Fill) -> G.Work:
  match f:
    case G.Fill{l, n, w}:
      w

def level_in(f: G.Fill) -> Nat:
  match f:
    case G.Fill{l, n, w}:
      l

# What a feed of p does (y: to p alone): a new list, and the other part is as it was.
def Fed(+s: Bool, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +x: G.Fill, +y: G.Fill, +q: G.Work, +d: +List<Nat>) -> Data:
  M.Both({level_in(x) == level_in(y) : Nat}, T.Halves(s, own, ks, js, work_in(x), work_in(y), q, 0n, 0n))

def feed_done(y: G.Fill, +s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +p: G.Work, +q: G.Work, +d: +List<Nat>, +t: +List<Nat>,
  +gq: J.Part(Bool.not(s), own, js, q), +lp: J.Lists(s, own, p, 0n, d, t), +lq: J.Lists(Bool.not(s), own, q, 0n, d, t), g: GoodFill(J.beside(s, own, parts, ks, js, outs, q, d, t), y)) ->
    Fed(s, own, ks, js, whole_fill(J.beside(s, own, parts, ks, js, outs, q, d, t), y), whole_fill(J.lone(s, own, parts, ks, js, outs, p, L.todo_of(p)), y), q, d):
  match y:
    case G.Fill{l, n, +v}:
      +fr = J.beside(s, own, parts, ks, js, outs, q, d, t)
      +hh = {g : H.Good(fr, v)}
      +a = H.alone_of(fr, v, hh)
      +r = H.roles_of(fr, v, hh)
      +o = H.todo_on(fr, v, hh)
      ({==}, (d, (J.cat(t, Fr.todo_of(v)), (J.then_mix(s, own, parts, ks, js, outs, p, q, d, t, L.todo_of(p), v, a),
        (((S.glue_twice(s, J.cells_of(v), own, Nil{}, Nil{}), (%Equal.sym(+List<G.Cell>, S.glue(s, J.cells_of(v), own, Nil{}), J.cells_of(v), a) : {S.kinds(_, s, own) == ks : +List<S.Role>}; r)), gq),
         ((T.done_eq(s, own, p, 0n, d, t, lp), T.on_todo(fr, t, L.todo_of(p), Fr.todo_of(v), o, T.todo_eq(s, own, p, 0n, d, t, lp))),
          (T.done_eq(Bool.not(s), own, q, 0n, d, t, lq), T.off_todo(fr, t, L.todo_of(q), Fr.todo_of(v), o, T.todo_eq(Bool.not(s), own, q, 0n, d, t, lq))))))))) 

def eta(p: G.Work) -> {J.with_todo(p, L.todo_of(p)) == p : G.Work}:
  match p:
    case G.Work{c, d, t, s, w, l}:
      {==}

def feed_one(+f: G.Feed, +s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +tk: B.Tick, +level: Nat, +p: G.Work, +q: G.Work, +d: +List<Nat>, +t: +List<Nat>, +sh: T.Closed(s, own, parts, ks, js, outs),
  +o: F.Yes(feed_on(s, own, f)), +gp: J.Part(s, own, ks, p), +gq: J.Part(Bool.not(s), own, js, q), +lp: J.Lists(s, own, p, 0n, d, t), +lq: J.Lists(Bool.not(s), own, q, 0n, d, t)) ->
    Fed(s, own, ks, js, G.fill(f, parts, tk, level, J.mix(s, own, p, q, d, t)), G.fill(f, parts, tk, level, p), q, d):
  +fr = J.beside(s, own, parts, ks, js, outs, q, d, t)
  +fl = J.lone(s, own, parts, ks, js, outs, p, L.todo_of(p))
  +y = G.fill(f, parts, tk, level, J.bare(p))
  %eta(p) : Fed(s, own, ks, js, G.fill(f, parts, tk, level, J.mix(s, own, p, q, d, t)), G.fill(f, parts, tk, level, _), q, d)
  %J.whole_beside(s, own, parts, ks, js, outs, p, q, d, t) : Fed(s, own, ks, js, G.fill(f, parts, tk, level, _), G.fill(f, parts, tk, level, J.with_todo(p, L.todo_of(p))), q, d)
  %J.whole_lone(s, own, parts, ks, js, outs, p, L.todo_of(p), gp) : Fed(s, own, ks, js, G.fill(f, parts, tk, level, Fr.whole(fr, J.bare(p))), G.fill(f, parts, tk, level, _), q, d)
  from_fill(fl, G.fill(f, parts, tk, level, Fr.whole(fl, J.bare(p))), y, fill_same(f, fl, {==}, Q.shut_from(fl, sh), tk, level, J.bare(p), T.bare_good(fl, p, gp), o),
    z => Fed(s, own, ks, js, G.fill(f, parts, tk, level, Fr.whole(fr, J.bare(p))), z, q, d),
    g0 => from_fill(fr, G.fill(f, parts, tk, level, Fr.whole(fr, J.bare(p))), y, fill_same(f, fr, T.beside_fits(s, own, parts, ks, js, outs, q, d, t, gq), Q.shut_from(fr, sh), tk, level, J.bare(p), T.bare_good(fr, p, gp), o),
      z => Fed(s, own, ks, js, z, whole_fill(fl, y), q, d),
      g => feed_done(y, s, own, parts, ks, js, outs, p, q, d, t, gq, lp, lq, g)))

# ---- All feeds ----

def flip_halves(+own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, -x: G.Work, +p: G.Work, +q: G.Work, +n: Nat, +m: Nat, +ln: F.Yes(R.same_long(ks, js)), h: T.Halves(False{}, own, js, ks, x, q, p, n, m)) -> T.Halves(True{}, own, ks, js, x, p, q, m, n):
  (d, h1) = h
  (t, h2) = h1
  (e, h3) = h2
  (g, l) = h3
  (gq, gp) = g
  (lq, lp) = l
  +dd = d
  +tt = t
  +g1 = {gp : J.Part(True{}, own, ks, p)}
  +g2 = {gq : J.Part(False{}, own, js, q)}
  (dd, (tt, (Equal.trans(G.Work, x, J.mix(False{}, own, q, p, dd, tt), J.mix(True{}, own, p, q, dd, tt), e, Equal.sym(G.Work, J.mix(True{}, own, p, q, dd, tt), J.mix(False{}, own, q, p, dd, tt), R.mix_flip(True{}, own, ks, js, p, q, dd, tt, ln, g1, g2))), ((g1, g2), (lp, lq)))))

# x: the feeds of the whole print, y and z: those of its parts. ls, la, lb: the backlogs of the feeds before.
def Poured(+fs: +List<G.Feed>, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +ls: +List<Nat>, +la: +List<Nat>, +lb: +List<Nat>, +x: G.Pour, +y: G.Pour, +z: G.Pour) -> Data:
  Sigma<&2, &2, +List<Nat>, +n =>
    M.Both({L.levels_of(x) == J.cat(ls, n) : +List<Nat>}, M.Both({L.levels_of(y) == J.cat(la, levels_of(fs, True{}, own, n)) : +List<Nat>}, M.Both({L.levels_of(z) == J.cat(lb, levels_of(fs, False{}, own, n)) : +List<Nat>},
      T.Halves(True{}, own, ks, js, G.work_of(x), G.work_of(y), G.work_of(z), 0n, 0n))))>

def absorbed(y: G.Fill, +ls: +List<Nat>, +w: G.Work) -> {G.absorb(y, G.Pour{ls, w}) == G.Pour{J.cat(ls, [level_in(y)]), work_in(y)} : G.Pour}:
  match y:
    case G.Fill{l, n, v}:
      {==}

def snoc_cat(+ls: +List<Nat>, +l: Nat, +n: +List<Nat>, -x: +List<Nat>, e: {x == J.cat(J.cat(ls, [l]), n) : +List<Nat>}) -> {x == J.cat(ls, l <> n) : +List<Nat>}:
  %H.append_assoc(ls, [l], n) : {x == _ : +List<Nat>}
  e

def one_a(+f: G.Feed, +fs: +List<G.Feed>, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +ls: +List<Nat>, +la: +List<Nat>, +lb: +List<Nat>, +l: Nat, -x: G.Pour, -y: G.Pour, -z: G.Pour,
  ya: F.Yes(feed_on(True{}, own, f)), nb: F.No(feed_on(False{}, own, f)), h: Poured(fs, own, ks, js, J.cat(ls, [l]), J.cat(la, [l]), lb, x, y, z)) -> Poured(f <> fs, own, ks, js, ls, la, lb, x, y, z):
  (n, h1) = h
  (a, h2) = h1
  (b, h3) = h2
  (c, k) = h3
  +nn = n
  (l <> nn, (snoc_cat(ls, l, nn, L.levels_of(x), a),
    ((%Equal.sym(Bool, feed_on(True{}, own, f), True{}, ya) : {L.levels_of(y) == J.cat(la, J.sift_if(_, l, levels_of(fs, True{}, own, nn))) : +List<Nat>}; snoc_cat(la, l, levels_of(fs, True{}, own, nn), L.levels_of(y), b)),
     ((%Equal.sym(Bool, feed_on(False{}, own, f), False{}, nb) : {L.levels_of(z) == J.cat(lb, J.sift_if(_, l, levels_of(fs, False{}, own, nn))) : +List<Nat>}; c), k))))

def one_b(+f: G.Feed, +fs: +List<G.Feed>, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +ls: +List<Nat>, +la: +List<Nat>, +lb: +List<Nat>, +l: Nat, -x: G.Pour, -y: G.Pour, -z: G.Pour,
  na: F.No(feed_on(True{}, own, f)), yb: F.Yes(feed_on(False{}, own, f)), h: Poured(fs, own, ks, js, J.cat(ls, [l]), la, J.cat(lb, [l]), x, y, z)) -> Poured(f <> fs, own, ks, js, ls, la, lb, x, y, z):
  (n, h1) = h
  (a, h2) = h1
  (b, h3) = h2
  (c, k) = h3
  +nn = n
  (l <> nn, (snoc_cat(ls, l, nn, L.levels_of(x), a),
    ((%Equal.sym(Bool, feed_on(True{}, own, f), False{}, na) : {L.levels_of(y) == J.cat(la, J.sift_if(_, l, levels_of(fs, True{}, own, nn))) : +List<Nat>}; b),
     ((%Equal.sym(Bool, feed_on(False{}, own, f), True{}, yb) : {L.levels_of(z) == J.cat(lb, J.sift_if(_, l, levels_of(fs, False{}, own, nn))) : +List<Nat>}; snoc_cat(lb, l, levels_of(fs, False{}, own, nn), L.levels_of(z), c)), k))))

# Reading Halves.
def from_halves(+own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, -x: G.Work, -p: G.Work, -q: G.Work, h: T.Halves(True{}, own, ks, js, x, p, q, 0n, 0n), -P: G.Work -> Data,
  k: @+d:+List<Nat> -> @+t:+List<Nat> -> J.Part(True{}, own, ks, p) -> J.Part(False{}, own, js, q) -> J.Lists(True{}, own, p, 0n, d, t) -> J.Lists(False{}, own, q, 0n, d, t) -> P(J.mix(True{}, own, p, q, d, t))) -> P(x):
  (d, h1) = h
  (t, h2) = h1
  (e, h3) = h2
  (g, l) = h3
  (gp, gq) = g
  (lp, lq) = l
  +dd = d
  +tt = t
  %Equal.sym(G.Work, x, J.mix(True{}, own, p, q, dd, tt), e) : P(_)
  k(dd, tt, gp, gq, lp, lq)

def level_eq(-s: Bool, -own: +List<Bool>, -ks: +List<S.Role>, -js: +List<S.Role>, -x: G.Fill, -y: G.Fill, -q: G.Work, -d: +List<Nat>, h: Fed(s, own, ks, js, x, y, q, d)) -> {level_in(x) == level_in(y) : Nat}:
  (a, b) = h
  a

def halves_in(-s: Bool, -own: +List<Bool>, -ks: +List<S.Role>, -js: +List<S.Role>, -x: G.Fill, -y: G.Fill, -q: G.Work, -d: +List<Nat>, h: Fed(s, own, ks, js, x, y, q, d)) -> T.Halves(s, own, ks, js, work_in(x), work_in(y), q, 0n, 0n):
  (a, b) = h
  b

# The feeds of side s when the first is f.
def fork(+yes: Bool, +f: G.Feed, +fs: +List<G.Feed>, +parts: +List<G.Part>, +tk: B.Tick, +s: Bool, +own: +List<Bool>, +levels: +List<Nat>, +acc: G.Pour) -> G.Pour:
  G.pour(feed_if(yes, f, feeds_of(fs, s, own)), parts, tk, J.sift_if(yes, P.head0(levels), levels_of(fs, s, own, P.tail0(levels))), acc)

def other_no(+own: +List<Bool>, +f: G.Feed, o: F.Yes(feed_on(True{}, own, f))) -> F.No(feed_on(False{}, own, f)):
  %Equal.sym(Bool, feed_on(False{}, own, f), Bool.not(feed_on(True{}, own, f)), feed_not(True{}, own, f)) : F.No(_)
  Fr.no_not(feed_on(True{}, own, f), o)

def other_yes(+own: +List<Bool>, +f: G.Feed, e: F.No(feed_on(True{}, own, f))) -> F.Yes(feed_on(False{}, own, f)):
  %Equal.sym(Bool, feed_on(False{}, own, f), Bool.not(feed_on(True{}, own, f)), feed_not(True{}, own, f)) : F.Yes(_)
  %Equal.sym(Bool, feed_on(True{}, own, f), False{}, e) : F.Yes(Bool.not(_))
  {==}

# k: the other feeds.
def pour_one(+own: +List<Bool>, +f: G.Feed, w: Fr.Dec(feed_on(True{}, own, f)), +fs: +List<G.Feed>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +tk: B.Tick, +levels: +List<Nat>, +p: G.Work, +q: G.Work, +d: +List<Nat>, +t: +List<Nat>, +ls: +List<Nat>, +la: +List<Nat>, +lb: +List<Nat>,
  +ca: T.Closed(True{}, own, parts, ks, js, outs), +cb: T.Closed(False{}, own, parts, js, ks, outs), +ln: F.Yes(R.same_long(ks, js)),
  +gp: J.Part(True{}, own, ks, p), +gq: J.Part(False{}, own, js, q), +lp: J.Lists(True{}, own, p, 0n, d, t), +lq: J.Lists(False{}, own, q, 0n, d, t),
  k: @+p1:G.Work -> @+q1:G.Work -> @+d1:+List<Nat> -> @+t1:+List<Nat> -> @+l1:+List<Nat> -> @+l2:+List<Nat> -> @+l3:+List<Nat> -> J.Part(True{}, own, ks, p1) -> J.Part(False{}, own, js, q1) -> J.Lists(True{}, own, p1, 0n, d1, t1) -> J.Lists(False{}, own, q1, 0n, d1, t1) ->
    Poured(fs, own, ks, js, l1, l2, l3, G.pour(fs, parts, tk, P.tail0(levels), G.Pour{l1, J.mix(True{}, own, p1, q1, d1, t1)}), G.pour(feeds_of(fs, True{}, own), parts, tk, levels_of(fs, True{}, own, P.tail0(levels)), G.Pour{l2, p1}), G.pour(feeds_of(fs, False{}, own), parts, tk, levels_of(fs, False{}, own, P.tail0(levels)), G.Pour{l3, q1}))) ->
    Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(f <> fs, parts, tk, levels, G.Pour{ls, J.mix(True{}, own, p, q, d, t)}), fork(feed_on(True{}, own, f), f, fs, parts, tk, True{}, own, levels, G.Pour{la, p}), fork(feed_on(False{}, own, f), f, fs, parts, tk, False{}, own, levels, G.Pour{lb, q})):
  match w:
    case Inl{+o}:
      +y = G.fill(f, parts, tk, P.head0(levels), p)
      +nb = other_no(own, f, o)
      +h = feed_one(f, True{}, own, parts, ks, js, outs, tk, P.head0(levels), p, q, d, t, ca, o, gp, gq, lp, lq)
      +l = level_in(y)
      %Equal.sym(Bool, feed_on(True{}, own, f), True{}, o) : Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(f <> fs, parts, tk, levels, G.Pour{ls, J.mix(True{}, own, p, q, d, t)}), fork(_, f, fs, parts, tk, True{}, own, levels, G.Pour{la, p}), fork(feed_on(False{}, own, f), f, fs, parts, tk, False{}, own, levels, G.Pour{lb, q}))
      %Equal.sym(Bool, feed_on(False{}, own, f), False{}, nb) : Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(f <> fs, parts, tk, levels, G.Pour{ls, J.mix(True{}, own, p, q, d, t)}), fork(True{}, f, fs, parts, tk, True{}, own, levels, G.Pour{la, p}), fork(_, f, fs, parts, tk, False{}, own, levels, G.Pour{lb, q}))
      %Equal.sym(G.Pour, G.absorb(G.fill(f, parts, tk, P.head0(levels), J.mix(True{}, own, p, q, d, t)), G.Pour{ls, J.mix(True{}, own, p, q, d, t)}), G.Pour{J.cat(ls, [level_in(G.fill(f, parts, tk, P.head0(levels), J.mix(True{}, own, p, q, d, t)))]), work_in(G.fill(f, parts, tk, P.head0(levels), J.mix(True{}, own, p, q, d, t)))},
        absorbed(G.fill(f, parts, tk, P.head0(levels), J.mix(True{}, own, p, q, d, t)), ls, J.mix(True{}, own, p, q, d, t))) :
        Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(fs, parts, tk, P.tail0(levels), _), fork(True{}, f, fs, parts, tk, True{}, own, levels, G.Pour{la, p}), fork(False{}, f, fs, parts, tk, False{}, own, levels, G.Pour{lb, q}))
      %Equal.sym(G.Pour, G.absorb(y, G.Pour{la, p}), G.Pour{J.cat(la, [l]), work_in(y)}, absorbed(y, la, p)) :
        Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(fs, parts, tk, P.tail0(levels), G.Pour{J.cat(ls, [level_in(G.fill(f, parts, tk, P.head0(levels), J.mix(True{}, own, p, q, d, t)))]), work_in(G.fill(f, parts, tk, P.head0(levels), J.mix(True{}, own, p, q, d, t)))}),
          G.pour(feeds_of(fs, True{}, own), parts, tk, levels_of(fs, True{}, own, P.tail0(levels)), _), fork(False{}, f, fs, parts, tk, False{}, own, levels, G.Pour{lb, q}))
      %Equal.sym(Nat, level_in(G.fill(f, parts, tk, P.head0(levels), J.mix(True{}, own, p, q, d, t))), l, level_eq(True{}, own, ks, js, G.fill(f, parts, tk, P.head0(levels), J.mix(True{}, own, p, q, d, t)), y, q, d, h)) :
        Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(fs, parts, tk, P.tail0(levels), G.Pour{J.cat(ls, [_]), work_in(G.fill(f, parts, tk, P.head0(levels), J.mix(True{}, own, p, q, d, t)))}),
          G.pour(feeds_of(fs, True{}, own), parts, tk, levels_of(fs, True{}, own, P.tail0(levels)), G.Pour{J.cat(la, [l]), work_in(y)}), fork(False{}, f, fs, parts, tk, False{}, own, levels, G.Pour{lb, q}))
      from_halves(own, ks, js, work_in(G.fill(f, parts, tk, P.head0(levels), J.mix(True{}, own, p, q, d, t))), work_in(y), q, halves_in(True{}, own, ks, js, G.fill(f, parts, tk, P.head0(levels), J.mix(True{}, own, p, q, d, t)), y, q, d, h),
        u => Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(fs, parts, tk, P.tail0(levels), G.Pour{J.cat(ls, [l]), u}),
          G.pour(feeds_of(fs, True{}, own), parts, tk, levels_of(fs, True{}, own, P.tail0(levels)), G.Pour{J.cat(la, [l]), work_in(y)}), fork(False{}, f, fs, parts, tk, False{}, own, levels, G.Pour{lb, q})),
        +d1 => +t1 => +g1 => +g2 => +n1 => +n2 =>
          one_a(f, fs, own, ks, js, ls, la, lb, l, G.pour(fs, parts, tk, P.tail0(levels), G.Pour{J.cat(ls, [l]), J.mix(True{}, own, work_in(y), q, d1, t1)}),
            G.pour(feeds_of(fs, True{}, own), parts, tk, levels_of(fs, True{}, own, P.tail0(levels)), G.Pour{J.cat(la, [l]), work_in(y)}), G.pour(feeds_of(fs, False{}, own), parts, tk, levels_of(fs, False{}, own, P.tail0(levels)), G.Pour{lb, q}),
            o, nb, k(work_in(y), q, d1, t1, J.cat(ls, [l]), J.cat(la, [l]), lb, g1, g2, n1, n2)))
    case Inr{+e}:
      +y = G.fill(f, parts, tk, P.head0(levels), q)
      +o = other_yes(own, f, e)
      +h = feed_one(f, False{}, own, parts, js, ks, outs, tk, P.head0(levels), q, p, d, t, cb, o, gq, gp, lq, lp)
      +l = level_in(y)
      +xx = G.fill(f, parts, tk, P.head0(levels), J.mix(False{}, own, q, p, d, t))
      %Equal.sym(Bool, feed_on(True{}, own, f), False{}, e) : Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(f <> fs, parts, tk, levels, G.Pour{ls, J.mix(True{}, own, p, q, d, t)}), fork(_, f, fs, parts, tk, True{}, own, levels, G.Pour{la, p}), fork(feed_on(False{}, own, f), f, fs, parts, tk, False{}, own, levels, G.Pour{lb, q}))
      %Equal.sym(Bool, feed_on(False{}, own, f), True{}, o) : Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(f <> fs, parts, tk, levels, G.Pour{ls, J.mix(True{}, own, p, q, d, t)}), fork(False{}, f, fs, parts, tk, True{}, own, levels, G.Pour{la, p}), fork(_, f, fs, parts, tk, False{}, own, levels, G.Pour{lb, q}))
      %Equal.sym(G.Work, J.mix(True{}, own, p, q, d, t), J.mix(False{}, own, q, p, d, t), R.mix_flip(True{}, own, ks, js, p, q, d, t, ln, gp, gq)) : Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(f <> fs, parts, tk, levels, G.Pour{ls, _}), fork(False{}, f, fs, parts, tk, True{}, own, levels, G.Pour{la, p}), fork(True{}, f, fs, parts, tk, False{}, own, levels, G.Pour{lb, q}))
      %Equal.sym(G.Pour, G.absorb(xx, G.Pour{ls, J.mix(False{}, own, q, p, d, t)}), G.Pour{J.cat(ls, [level_in(xx)]), work_in(xx)}, absorbed(xx, ls, J.mix(False{}, own, q, p, d, t))) :
        Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(fs, parts, tk, P.tail0(levels), _), fork(False{}, f, fs, parts, tk, True{}, own, levels, G.Pour{la, p}), fork(True{}, f, fs, parts, tk, False{}, own, levels, G.Pour{lb, q}))
      %Equal.sym(G.Pour, G.absorb(y, G.Pour{lb, q}), G.Pour{J.cat(lb, [l]), work_in(y)}, absorbed(y, lb, q)) :
        Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(fs, parts, tk, P.tail0(levels), G.Pour{J.cat(ls, [level_in(xx)]), work_in(xx)}), fork(False{}, f, fs, parts, tk, True{}, own, levels, G.Pour{la, p}), G.pour(feeds_of(fs, False{}, own), parts, tk, levels_of(fs, False{}, own, P.tail0(levels)), _))
      %Equal.sym(Nat, level_in(xx), l, level_eq(False{}, own, js, ks, xx, y, p, d, h)) :
        Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(fs, parts, tk, P.tail0(levels), G.Pour{J.cat(ls, [_]), work_in(xx)}), fork(False{}, f, fs, parts, tk, True{}, own, levels, G.Pour{la, p}), G.pour(feeds_of(fs, False{}, own), parts, tk, levels_of(fs, False{}, own, P.tail0(levels)), G.Pour{J.cat(lb, [l]), work_in(y)}))
      from_halves(own, ks, js, work_in(xx), p, work_in(y), flip_halves(own, ks, js, work_in(xx), p, work_in(y), 0n, 0n, ln, halves_in(False{}, own, js, ks, xx, y, p, d, h)),
        u => Poured(f <> fs, own, ks, js, ls, la, lb, G.pour(fs, parts, tk, P.tail0(levels), G.Pour{J.cat(ls, [l]), u}), fork(False{}, f, fs, parts, tk, True{}, own, levels, G.Pour{la, p}), G.pour(feeds_of(fs, False{}, own), parts, tk, levels_of(fs, False{}, own, P.tail0(levels)), G.Pour{J.cat(lb, [l]), work_in(y)})),
        +d1 => +t1 => +g1 => +g2 => +n1 => +n2 =>
          one_b(f, fs, own, ks, js, ls, la, lb, l, G.pour(fs, parts, tk, P.tail0(levels), G.Pour{J.cat(ls, [l]), J.mix(True{}, own, p, work_in(y), d1, t1)}),
            G.pour(feeds_of(fs, True{}, own), parts, tk, levels_of(fs, True{}, own, P.tail0(levels)), G.Pour{la, p}), G.pour(feeds_of(fs, False{}, own), parts, tk, levels_of(fs, False{}, own, P.tail0(levels)), G.Pour{J.cat(lb, [l]), work_in(y)}),
            e, o, k(p, work_in(y), d1, t1, J.cat(ls, [l]), la, J.cat(lb, [l]), g1, g2, n1, n2)))

# All feeds of the whole print are those of its two parts, each on its own.
def pours(fs: +List<G.Feed>, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +tk: B.Tick, +levels: +List<Nat>, +p: G.Work, +q: G.Work, +d: +List<Nat>, +t: +List<Nat>, +ls: +List<Nat>, +la: +List<Nat>, +lb: +List<Nat>,
  +ca: T.Closed(True{}, own, parts, ks, js, outs), +cb: T.Closed(False{}, own, parts, js, ks, outs), +ln: F.Yes(R.same_long(ks, js)),
  +gp: J.Part(True{}, own, ks, p), +gq: J.Part(False{}, own, js, q), +lp: J.Lists(True{}, own, p, 0n, d, t), +lq: J.Lists(False{}, own, q, 0n, d, t)) ->
    Poured(fs, own, ks, js, ls, la, lb, G.pour(fs, parts, tk, levels, G.Pour{ls, J.mix(True{}, own, p, q, d, t)}), G.pour(feeds_of(fs, True{}, own), parts, tk, levels_of(fs, True{}, own, levels), G.Pour{la, p}), G.pour(feeds_of(fs, False{}, own), parts, tk, levels_of(fs, False{}, own, levels), G.Pour{lb, q})):
  match fs:
    case Nil{}:
      (Nil{}, (Equal.sym(+List<Nat>, J.cat(ls, Nil{}), ls, J.cat_nil(ls)), (Equal.sym(+List<Nat>, J.cat(la, Nil{}), la, J.cat_nil(la)), (Equal.sym(+List<Nat>, J.cat(lb, Nil{}), lb, J.cat_nil(lb)), (d, (t, ({==}, ((gp, gq), (lp, lq)))))))))
    case Con{+f, +r}:
      pour_one(own, f, Fr.dec(feed_on(True{}, own, f)), r, parts, ks, js, outs, tk, levels, p, q, d, t, ls, la, lb, ca, cb, ln, gp, gq, lp, lq,
        +p1 => +q1 => +d1 => +t1 => +l1 => +l2 => +l3 => +g1 => +g2 => +n1 => +n2 => pours(r, own, parts, ks, js, outs, tk, P.tail0(levels), p1, q1, d1, t1, l1, l2, l3, ca, cb, ln, g1, g2, n1, n2))
