import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Ports.bend as P
import ./RandAsk.bend as K
import ./RandBlocks.bend as X
import ./RandFrame.bend as Fr
import ./RandGive.bend as H
import ./RandRefs.bend as F
import ./RandScan.bend as N
import ./RandSide.bend as S

# The updates of belts, makers, routers and junctions do the same for a part alone as in the whole print.

# ---- What an update gives ----

def whole_maybe(+c: Fr.Frame, m: Maybe<&2, G.Work>) -> Maybe<&2, G.Work>:
  match m:
    case None{}:
      None{}
    case Some{w}:
      Some{Fr.whole(c, w)}

def GoodMaybe(+c: Fr.Frame, m: Maybe<&2, G.Work>) -> Data:
  match m:
    case None{}:
      F.Fact()
    case Some{w}:
      H.Good(c, w)

def SimMaybe(+c: Fr.Frame, x: Maybe<&2, G.Work>, +y: Maybe<&2, G.Work>) -> Data:
  M.Both({x == whole_maybe(c, y) : Maybe<&2, G.Work>}, GoodMaybe(c, y))

def whole_moved(+c: Fr.Frame, r: G.Moved) -> G.Moved:
  match r:
    case G.Moved{d, w}:
      G.Moved{d, Fr.whole(c, w)}

# rr: the role of the updated block, which it keeps.
def GoodMoved(+c: Fr.Frame, +rr: S.Role, r: G.Moved) -> Data:
  match r:
    case G.Moved{d, w}:
      M.Both({S.kind(d, Fr.side(c), Fr.own(c)) == rr : S.Role}, H.Good(c, w))

def SimMoved(+c: Fr.Frame, +rr: S.Role, x: G.Moved, +y: G.Moved) -> Data:
  M.Both({x == whole_moved(c, y) : G.Moved}, GoodMoved(c, rr, y))

def whole_passed(+c: Fr.Frame, r: G.Passed) -> G.Passed:
  match r:
    case G.Passed{q, w}:
      G.Passed{q, Fr.whole(c, w)}

def GoodPassed(+c: Fr.Frame, r: G.Passed) -> Data:
  match r:
    case G.Passed{q, w}:
      H.Good(c, w)

def SimPassed(+c: Fr.Frame, x: G.Passed, +y: G.Passed) -> Data:
  M.Both({x == whole_passed(c, y) : G.Passed}, GoodPassed(c, y))

def from_maybe(-c: Fr.Frame, -x: Maybe<&2, G.Work>, -y: Maybe<&2, G.Work>, s: SimMaybe(c, x, y), -P: Maybe<&2, G.Work> -> Data, r: GoodMaybe(c, y) -> P(whole_maybe(c, y))) -> P(x):
  (e, g) = s
  %Equal.sym(Maybe<&2, G.Work>, x, whole_maybe(c, y), e) : P(_)
  r(g)

def from_sent(-c: Fr.Frame, -x: Maybe<&2, G.Sent>, -y: Maybe<&2, G.Sent>, s: N.SimSent(c, x, y), -P: Maybe<&2, G.Sent> -> Data, r: N.GoodSent(c, y) -> P(N.whole_sent(c, y))) -> P(x):
  (e, g) = s
  %Equal.sym(Maybe<&2, G.Sent>, x, N.whole_sent(c, y), e) : P(_)
  r(g)

def from_moved(-c: Fr.Frame, -rr: S.Role, -x: G.Moved, -y: G.Moved, s: SimMoved(c, rr, x, y), -P: G.Moved -> Data, r: GoodMoved(c, rr, y) -> P(whole_moved(c, y))) -> P(x):
  (e, g) = s
  %Equal.sym(G.Moved, x, whole_moved(c, y), e) : P(_)
  r(g)

def from_passed(-c: Fr.Frame, -x: G.Passed, -y: G.Passed, s: SimPassed(c, x, y), -P: G.Passed -> Data, r: GoodPassed(c, y) -> P(whole_passed(c, y))) -> P(x):
  (e, g) = s
  %Equal.sym(G.Passed, x, whole_passed(c, y), e) : P(_)
  r(g)

# ---- Offering an item ----

def sent_same(ok: Bool, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.refm(c, to, item))) ->
    SimMaybe(c, G.sent(ok, Fr.parts(c), t, to, dir, f, item, Fr.whole(c, w)), G.sent(ok, Fr.parts(c), t, to, dir, f, item, w)):
  match ok:
    case False{}:
      ({==}, {==})
    case True{}:
      +v = G.hand(3n, Fr.parts(c), t, to, G.part_at(Fr.parts(c), to), G.cell_at(G.cells_of(w), to), dir, f, item, w)
      H.from(c, G.hand(3n, Fr.parts(c), t, to, G.part_at(Fr.parts(c), to), G.cell_at(K.full(c, G.cells_of(w)), to), dir, f, item, Fr.whole(c, w)), v, H.hand(3n, c, fit, sh, t, to, dir, f, item, w, g, h),
        u => SimMaybe(c, Some{u}, Some{v}), gv => ({==}, gv))

def give_same(+c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(Fr.refm(c, to, item))) ->
    SimMaybe(c, G.give(Fr.parts(c), t, to, dir, f, item, Fr.whole(c, w)), G.give(Fr.parts(c), t, to, dir, f, item, w)):
  +cs = G.cells_of(w)
  +p = G.part_at(Fr.parts(c), to)
  %Equal.sym(Bool, G.accepts(3n, Fr.parts(c), K.full(c, cs), to, p, G.cell_at(K.full(c, cs), to), dir, f, item), G.accepts(3n, Fr.parts(c), cs, to, p, G.cell_at(cs, to), dir, f, item),
    K.ask(3n, c, fit, sh, cs, H.alone_of(c, w, g), to, dir, f, item, h)) :
    SimMaybe(c, G.sent(_, Fr.parts(c), t, to, dir, f, item, Fr.whole(c, w)), G.give(Fr.parts(c), t, to, dir, f, item, w))
  sent_same(G.accepts(3n, Fr.parts(c), cs, to, p, G.cell_at(cs, to), dir, f, item), c, fit, sh, t, to, dir, f, item, w, g, h)

# ---- Belts ----

def exits_same(end: Bool, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +item: Nat, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.freem(c, front))) ->
    SimMaybe(c, G.exits(end, Fr.parts(c), t, B.Lane{me, front, rot}, item, Fr.whole(c, w)), G.exits(end, Fr.parts(c), t, B.Lane{me, front, rot}, item, w)):
  match end:
    case True{}:
      give_same(c, fit, sh, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w, g, Fr.refm_of(c, front, item, h))
    case False{}:
      ({==}, {==})

def one_same(m: Maybe<&2, G.Work>, +c: Fr.Frame, gm: GoodMaybe(c, m), +a: Nat, +p: U32, +w: G.Work, +g: H.Good(c, w)) -> SimMoved(c, S.Rolling{}, G.one.go(whole_maybe(c, m), a, p, Fr.whole(c, w)), G.one.go(m, a, p, w)):
  match m:
    case Some{v}:
      ({==}, ({==}, gm))
    case None{}:
      ({==}, ({==}, g))

def move1_same(+a: Nat, +p: U32, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(Fr.freem(c, front))) ->
    SimMoved(c, S.Rolling{}, G.move1(a, p, Fr.parts(c), t, B.Lane{me, front, rot}, Fr.whole(c, w)), G.move1(a, p, Fr.parts(c), t, B.Lane{me, front, rot}, w)):
  +ln = {B.Lane{me, front, rot} : B.Lane}
  +y = G.leave(p, Fr.parts(c), t, ln, a, w)
  from_maybe(c, G.leave(p, Fr.parts(c), t, ln, a, Fr.whole(c, w)), y, exits_same(U32.is_le(M.one(), p), c, fit, sh, t, me, front, rot, a, w, g, h),
    u => SimMoved(c, S.Rolling{}, G.one.go(u, a, p, Fr.whole(c, w)), G.one.go(y, a, p, w)), gm => one_same(y, c, gm, a, p, w, g))

def two_same(m: Maybe<&2, G.Work>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, gm: GoodMaybe(c, m), +a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +me: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.freem(c, front))) ->
    SimMoved(c, S.Rolling{}, G.two.go(whole_maybe(c, m), a, p, b, q, speed, lim, Fr.parts(c), t, B.Lane{me, front, rot}, Fr.whole(c, w)), G.two.go(m, a, p, b, q, speed, lim, Fr.parts(c), t, B.Lane{me, front, rot}, w)):
  match m:
    case Some{+v}:
      move1_same(b, M.lead(q, speed, lim), c, fit, sh, t, me, front, rot, v, gm, h)
    case None{}:
      ({==}, ({==}, g))

def move2_same(+a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(Fr.freem(c, front))) ->
    SimMoved(c, S.Rolling{}, G.move2(a, p, b, q, speed, lim, Fr.parts(c), t, B.Lane{me, front, rot}, Fr.whole(c, w)), G.move2(a, p, b, q, speed, lim, Fr.parts(c), t, B.Lane{me, front, rot}, w)):
  +ln = {B.Lane{me, front, rot} : B.Lane}
  +y = G.leave(p, Fr.parts(c), t, ln, a, w)
  from_maybe(c, G.leave(p, Fr.parts(c), t, ln, a, Fr.whole(c, w)), y, exits_same(U32.is_le(M.one(), p), c, fit, sh, t, me, front, rot, a, w, g, h),
    u => SimMoved(c, S.Rolling{}, G.two.go(u, a, p, b, q, speed, lim, Fr.parts(c), t, ln, Fr.whole(c, w)), G.two.go(y, a, p, b, q, speed, lim, Fr.parts(c), t, ln, w)),
    gm => two_same(y, c, fit, sh, t, gm, a, p, b, q, speed, lim, me, front, rot, w, g, h))

def three_same(m: Maybe<&2, G.Work>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, gm: GoodMaybe(c, m), +a: Nat, +p: U32, +b: Nat, +q: U32, +d: Nat, +r: U32, +speed: U32, +lim: U32, +me: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.freem(c, front))) ->
    SimMoved(c, S.Rolling{}, G.three.go(whole_maybe(c, m), a, p, b, q, d, r, speed, lim, Fr.parts(c), t, B.Lane{me, front, rot}, Fr.whole(c, w)), G.three.go(m, a, p, b, q, d, r, speed, lim, Fr.parts(c), t, B.Lane{me, front, rot}, w)):
  match m:
    case Some{+v}:
      move2_same(b, M.lead(q, speed, lim), d, r, speed, lim, c, fit, sh, t, me, front, rot, v, gm, h)
    case None{}:
      ({==}, ({==}, g))

def move3_same(+a: Nat, +p: U32, +b: Nat, +q: U32, +d: Nat, +r: U32, +speed: U32, +lim: U32, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(Fr.freem(c, front))) ->
    SimMoved(c, S.Rolling{}, G.move3(a, p, b, q, d, r, speed, lim, Fr.parts(c), t, B.Lane{me, front, rot}, Fr.whole(c, w)), G.move3(a, p, b, q, d, r, speed, lim, Fr.parts(c), t, B.Lane{me, front, rot}, w)):
  +ln = {B.Lane{me, front, rot} : B.Lane}
  +y = G.leave(p, Fr.parts(c), t, ln, a, w)
  from_maybe(c, G.leave(p, Fr.parts(c), t, ln, a, Fr.whole(c, w)), y, exits_same(U32.is_le(M.one(), p), c, fit, sh, t, me, front, rot, a, w, g, h),
    u => SimMoved(c, S.Rolling{}, G.three.go(u, a, p, b, q, d, r, speed, lim, Fr.parts(c), t, ln, Fr.whole(c, w)), G.three.go(y, a, p, b, q, d, r, speed, lim, Fr.parts(c), t, ln, w)),
    gm => three_same(y, c, fit, sh, t, gm, a, p, b, q, d, r, speed, lim, me, front, rot, w, g, h))

def roll_same(load: G.Load, +nap: Nat, +speed: U32, +lim: U32, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.freem(c, front))) ->
    SimMoved(c, S.Rolling{}, G.roll(load, nap, speed, lim, Fr.parts(c), t, B.Lane{me, front, rot}, Fr.whole(c, w)), G.roll(load, nap, speed, lim, Fr.parts(c), t, B.Lane{me, front, rot}, w)):
  match load:
    case G.Empty{}:
      ({==}, ({==}, g))
    case G.One{+a, +p}:
      move1_same(a, M.lead(p, speed, lim), c, fit, sh, t, me, front, rot, w, g, h)
    case G.Two{+a, +p, +b, +q}:
      move2_same(a, M.lead(p, speed, lim), b, q, speed, lim, c, fit, sh, t, me, front, rot, w, g, h)
    case G.Three{+a, +p, +b, +q, +d, +r}:
      move3_same(a, M.lead(p, speed, lim), b, q, d, r, speed, lim, c, fit, sh, t, me, front, rot, w, g, h)

# ---- Makers that make one item ----

# What a maker of this role hands out may be offered to its neighbours.
def makes_heard(rr: S.Role, +near: +List<B.Way>, +c: Fr.Frame) -> Bool:
  match rr:
    case S.Making{k}:
      Fr.heard(near, c, G.makes_of(k))
    case o:
      True{}

def crafted_same(m: Maybe<&2, G.Sent>, +c: Fr.Frame, gm: N.GoodSent(c, m), +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +w: G.Work, +g: H.Good(c, w)) ->
    SimMoved(c, S.Making{k}, G.crafted(N.whole_sent(c, m), k, held, progress, turn, Fr.whole(c, w)), G.crafted(m, k, held, progress, turn, w)):
  match m:
    case Some{G.Sent{j, item, v}}:
      ({==}, ({==}, gm))
    case None{}:
      ({==}, ({==}, g))

def dumped_same(m: Maybe<&2, G.Sent>, +c: Fr.Frame, gm: N.GoodSent(c, m), +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +w: G.Work, +g: H.Good(c, w)) ->
    SimMoved(c, S.Making{k}, G.dumped(N.whole_sent(c, m), k, held, progress, turn, Fr.whole(c, w)), G.dumped(m, k, held, progress, turn, w)):
  match m:
    case Some{G.Sent{j, item, v}}:
      ({==}, ({==}, gm))
    case None{}:
      ({==}, ({==}, g))

def craft_one(+c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.heard(near, c, G.makes_of(k)))) ->
    SimMoved(c, S.Making{k}, G.offload_one(Fr.parts(c), t, me, near, G.Moved{G.Craft{k, held, progress, turn}, Fr.whole(c, w)}), G.offload_one(Fr.parts(c), t, me, near, G.Moved{G.Craft{k, held, progress, turn}, w})):
  +o = G.only(G.makes_of(k), None{})
  +y = G.unload(Fr.parts(c), t, me, near, turn, o, w)
  from_sent(c, G.unload(Fr.parts(c), t, me, near, turn, o, Fr.whole(c, w)), y, N.unload_same(c, fit, sh, t, me, near, turn, o, w, g, N.one_offer(near, c, G.makes_of(k), h)),
    u => SimMoved(c, S.Making{k}, G.crafted(u, k, held, progress, turn, Fr.whole(c, w)), G.crafted(y, k, held, progress, turn, w)), gm => crafted_same(y, c, gm, k, held, progress, turn, w, g))

def dump_if_same(some: Bool, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.heard(near, c, G.makes_of(k)))) ->
    SimMoved(c, S.Making{k}, G.dump_if(some, k, held, progress, turn, Fr.parts(c), t, me, near, Fr.whole(c, w)), G.dump_if(some, k, held, progress, turn, Fr.parts(c), t, me, near, w)):
  match some:
    case True{}:
      +o = G.only(G.makes_of(k), None{})
      +y = G.unload(Fr.parts(c), t, me, near, turn, o, w)
      from_sent(c, G.unload(Fr.parts(c), t, me, near, turn, o, Fr.whole(c, w)), y, N.unload_same(c, fit, sh, t, me, near, turn, o, w, g, N.one_offer(near, c, G.makes_of(k), h)),
        u => SimMoved(c, S.Making{k}, G.dumped(u, k, held, progress, turn, Fr.whole(c, w)), G.dumped(y, k, held, progress, turn, w)), gm => dumped_same(y, c, gm, k, held, progress, turn, w, g))
    case False{}:
      ({==}, ({==}, g))

def role_to(-c: Fr.Frame, +near: +List<B.Way>, -a: S.Role, -b: S.Role, e: {a == b : S.Role}, h: F.Yes(makes_heard(b, near, c))) -> F.Yes(makes_heard(a, near, c)):
  %Equal.sym(S.Role, a, b, e) : F.Yes(makes_heard(_, near, c))
  h

def recast(-c: Fr.Frame, -a: S.Role, -b: S.Role, -x: G.Moved, -y: G.Moved, e: {a == b : S.Role}, s: SimMoved(c, a, x, y)) -> SimMoved(c, b, x, y):
  %e : SimMoved(c, _, x, y)
  s

def offload_one_same(r: G.Moved, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +rr: S.Role, +me: Nat, +near: +List<B.Way>, gr: GoodMoved(c, rr, r), +h: F.Yes(makes_heard(rr, near, c))) ->
    SimMoved(c, rr, G.offload_one(Fr.parts(c), t, me, near, whole_moved(c, r)), G.offload_one(Fr.parts(c), t, me, near, r)):
  match r:
    case G.Moved{G.Craft{+k, +held, +progress, +turn}, +w}:
      (+e, +g) = gr
      recast(c, S.Making{k}, rr, G.offload_one(Fr.parts(c), t, me, near, G.Moved{G.Craft{k, held, progress, turn}, Fr.whole(c, w)}), G.offload_one(Fr.parts(c), t, me, near, G.Moved{G.Craft{k, held, progress, turn}, w}), e,
        craft_one(c, fit, sh, t, me, near, k, held, progress, turn, w, g, role_to(c, near, S.Making{k}, rr, e, h)))
    case G.Moved{G.Belt{+load, +low, +nap}, w}:
      ({==}, gr)
    case G.Moved{G.Held{+held0, +from0, +gate0, +age0, +turns0}, w}:
      ({==}, gr)
    case G.Moved{G.Lanes{+seen0, +e0, +n0, +w0, +s0}, w}:
      ({==}, gr)
    case G.Moved{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}, w}:
      ({==}, gr)
    case G.Moved{G.Flips{+e0, +n0, +w0, +s0}, w}:
      ({==}, gr)
    case G.Moved{G.Lift{+timer0, +last0, +ps0}, w}:
      ({==}, gr)
    case G.Moved{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}, w}:
      ({==}, gr)
    case G.Moved{G.Still{}, w}:
      ({==}, gr)

def dump_one_same(r: G.Moved, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +rr: S.Role, +me: Nat, +near: +List<B.Way>, gr: GoodMoved(c, rr, r), +h: F.Yes(makes_heard(rr, near, c))) ->
    SimMoved(c, rr, G.dump_one(Fr.parts(c), t, me, near, whole_moved(c, r)), G.dump_one(Fr.parts(c), t, me, near, r)):
  match r:
    case G.Moved{G.Craft{+k, +held, +progress, +turn}, +w}:
      (+e, +g) = gr
      recast(c, S.Making{k}, rr, G.dump_one(Fr.parts(c), t, me, near, G.Moved{G.Craft{k, held, progress, turn}, Fr.whole(c, w)}), G.dump_one(Fr.parts(c), t, me, near, G.Moved{G.Craft{k, held, progress, turn}, w}), e,
        dump_if_same(G.needed(G.nth0(held, G.makes_of(k))), c, fit, sh, t, me, near, k, held, progress, turn, w, g, role_to(c, near, S.Making{k}, rr, e, h)))
    case G.Moved{G.Belt{+load, +low, +nap}, w}:
      ({==}, gr)
    case G.Moved{G.Held{+held0, +from0, +gate0, +age0, +turns0}, w}:
      ({==}, gr)
    case G.Moved{G.Lanes{+seen0, +e0, +n0, +w0, +s0}, w}:
      ({==}, gr)
    case G.Moved{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}, w}:
      ({==}, gr)
    case G.Moved{G.Flips{+e0, +n0, +w0, +s0}, w}:
      ({==}, gr)
    case G.Moved{G.Lift{+timer0, +last0, +ps0}, w}:
      ({==}, gr)
    case G.Moved{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}, w}:
      ({==}, gr)
    case G.Moved{G.Still{}, w}:
      ({==}, gr)

def offload_same(n: Nat, +r: G.Moved, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +rr: S.Role, +me: Nat, +near: +List<B.Way>, +gr: GoodMoved(c, rr, r), +h: F.Yes(makes_heard(rr, near, c))) ->
    SimMoved(c, rr, G.offload(n, Fr.parts(c), t, me, near, whole_moved(c, r)), G.offload(n, Fr.parts(c), t, me, near, r)):
  match n:
    case 0n:
      ({==}, gr)
    case 1n++m:
      +y = G.offload_one(Fr.parts(c), t, me, near, r)
      from_moved(c, rr, G.offload_one(Fr.parts(c), t, me, near, whole_moved(c, r)), y, offload_one_same(r, c, fit, sh, t, rr, me, near, gr, h),
        u => SimMoved(c, rr, G.offload(m, Fr.parts(c), t, me, near, u), G.offload(m, Fr.parts(c), t, me, near, y)), +gy => offload_same(m, y, c, fit, sh, t, rr, me, near, gy, h))

def dump_all_same(n: Nat, +r: G.Moved, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +rr: S.Role, +me: Nat, +near: +List<B.Way>, +gr: GoodMoved(c, rr, r), +h: F.Yes(makes_heard(rr, near, c))) ->
    SimMoved(c, rr, G.dump_all(n, Fr.parts(c), t, me, near, whole_moved(c, r)), G.dump_all(n, Fr.parts(c), t, me, near, r)):
  match n:
    case 0n:
      ({==}, gr)
    case 1n++m:
      +y = G.dump_one(Fr.parts(c), t, me, near, r)
      from_moved(c, rr, G.dump_one(Fr.parts(c), t, me, near, whole_moved(c, r)), y, dump_one_same(r, c, fit, sh, t, rr, me, near, gr, h),
        u => SimMoved(c, rr, G.dump_all(m, Fr.parts(c), t, me, near, u), G.dump_all(m, Fr.parts(c), t, me, near, y)), +gy => dump_all_same(m, y, c, fit, sh, t, rr, me, near, gy, h))

def count_same(+c: Fr.Frame, r: G.Moved) -> {G.moved_count(whole_moved(c, r)) == G.moved_count(r) : Nat}:
  match r:
    case G.Moved{G.Belt{+load, +low, +nap}, w}:
      {==}
    case G.Moved{G.Craft{+k0, +held0, +progress0, +turn0}, w}:
      {==}
    case G.Moved{G.Held{+held0, +from0, +gate0, +age0, +turns0}, w}:
      {==}
    case G.Moved{G.Lanes{+seen0, +e0, +n0, +w0, +s0}, w}:
      {==}
    case G.Moved{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}, w}:
      {==}
    case G.Moved{G.Flips{+e0, +n0, +w0, +s0}, w}:
      {==}
    case G.Moved{G.Lift{+timer0, +last0, +ps0}, w}:
      {==}
    case G.Moved{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}, w}:
      {==}
    case G.Moved{G.Still{}, w}:
      {==}

def dump_same(fire: Bool, +r: G.Moved, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +rr: S.Role, +me: Nat, +near: +List<B.Way>, +gr: GoodMoved(c, rr, r), +h: F.Yes(makes_heard(rr, near, c))) ->
    SimMoved(c, rr, G.dump(fire, Fr.parts(c), t, me, near, whole_moved(c, r)), G.dump(fire, Fr.parts(c), t, me, near, r)):
  match fire:
    case False{}:
      ({==}, gr)
    case True{}:
      %Equal.sym(Nat, G.moved_count(whole_moved(c, r)), G.moved_count(r), count_same(c, r)) :
        SimMoved(c, rr, G.dump_all(_, Fr.parts(c), t, me, near, whole_moved(c, r)), G.dump_all(G.moved_count(r), Fr.parts(c), t, me, near, r))
      dump_all_same(G.moved_count(r), r, c, fit, sh, t, rr, me, near, gr, h)

def heat_same(unfinished: Bool, +k: G.Maker, +held: +List<Nat>, +progress: U32, +full: U32, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(Fr.heard(near, c, G.makes_of(k)))) ->
    SimMoved(c, S.Making{k}, G.heat(unfinished, k, held, progress, full, turn, Fr.parts(c), t, me, near, Fr.whole(c, w)), G.heat(unfinished, k, held, progress, full, turn, Fr.parts(c), t, me, near, w)):
  match unfinished:
    case True{}:
      ({==}, ({==}, g))
    case False{}:
      offload_same(G.count_of(k), G.Moved{G.Craft{k, G.paid(held, G.needs_of(k)), M.lower((progress - full : U32), G.whole_of(k)), turn}, w}, c, fit, sh, t, S.Making{k}, me, near, ({==}, g), h)

def cook_same(ready: Bool, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(Fr.heard(near, c, G.makes_of(k)))) ->
    SimMoved(c, S.Making{k}, G.cook(ready, k, held, progress, turn, gain, full, Fr.parts(c), t, me, near, Fr.whole(c, w)), G.cook(ready, k, held, progress, turn, gain, full, Fr.parts(c), t, me, near, w)):
  match ready:
    case True{}:
      heat_same(U32.is_lt(M.rounded((progress + gain : U32)), full), k, held, M.rounded((progress + gain : U32)), full, turn, c, fit, sh, t, me, near, w, g, h)
    case False{}:
      ({==}, ({==}, g))

# A maker of one item, as a whole.
def craft_same(powered: Bool, late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(Fr.heard(near, c, G.makes_of(k)))) ->
    SimMoved(c, S.Making{k}, G.update(Some{G.Oven{powered, late, gain, full, near}}, G.Craft{k, held, progress, turn}, Fr.parts(c), t, me, Fr.whole(c, w)), G.update(Some{G.Oven{powered, late, gain, full, near}}, G.Craft{k, held, progress, turn}, Fr.parts(c), t, me, w)):
  +ready = (powered && ((Bool.not(late) || B.warm_of(t)) && G.has_room(k, G.nth0(held, G.makes_of(k))))) && G.affords(held, G.needs_of(k))
  +y = G.cook(ready, k, held, progress, turn, gain, full, Fr.parts(c), t, me, near, w)
  from_moved(c, S.Making{k}, G.cook(ready, k, held, progress, turn, gain, full, Fr.parts(c), t, me, near, Fr.whole(c, w)), y, cook_same(ready, k, held, progress, turn, gain, full, c, fit, sh, t, me, near, w, g, h),
    u => SimMoved(c, S.Making{k}, G.dump(B.fire_of(t), Fr.parts(c), t, me, near, u), G.dump(B.fire_of(t), Fr.parts(c), t, me, near, y)), +gy => dump_same(B.fire_of(t), y, c, fit, sh, t, S.Making{k}, me, near, gy, h))

# ---- Makers that draw ----

def came_same(m: Maybe<&2, G.Sent>, +c: Fr.Frame, gm: N.GoodSent(c, m), +item: Nat, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +w: G.Work, +g: H.Good(c, w)) ->
    SimMoved(c, S.Making{k}, X.came(N.whole_sent(c, m), item, k, held, progress, turn, Fr.whole(c, w)), X.came(m, item, k, held, progress, turn, w)):
  match m:
    case Some{G.Sent{j, i, v}}:
      ({==}, ({==}, gm))
    case None{}:
      ({==}, ({==}, g))

def gone_same(m: Maybe<&2, G.Sent>, +c: Fr.Frame, gm: N.GoodSent(c, m), +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +w: G.Work, +g: H.Good(c, w)) ->
    SimMoved(c, S.Making{k}, X.gone(N.whole_sent(c, m), k, held, progress, turn, Fr.whole(c, w)), X.gone(m, k, held, progress, turn, w)):
  match m:
    case Some{G.Sent{j, item, v}}:
      ({==}, ({==}, gm))
    case None{}:
      ({==}, ({==}, g))

def make_same(room: Bool, +item: Nat, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.heard(near, c, item))) ->
    SimMoved(c, S.Making{k}, X.make(room, item, k, held, progress, turn, Fr.parts(c), t, me, near, Fr.whole(c, w)), X.make(room, item, k, held, progress, turn, Fr.parts(c), t, me, near, w)):
  match room:
    case True{}:
      +o = G.only(item, None{})
      +y = G.unload(Fr.parts(c), t, me, near, turn, o, w)
      from_sent(c, G.unload(Fr.parts(c), t, me, near, turn, o, Fr.whole(c, w)), y, N.unload_same(c, fit, sh, t, me, near, turn, o, w, g, N.one_offer(near, c, item, h)),
        u => SimMoved(c, S.Making{k}, X.came(u, item, k, held, progress, turn, Fr.whole(c, w)), X.came(y, item, k, held, progress, turn, w)), gm => came_same(y, c, gm, item, k, held, progress, turn, w, g))
    case False{}:
      ({==}, ({==}, g))

def xheat_same(unfinished: Bool, +item: Nat, +k: G.Maker, +held: +List<Nat>, +progress: U32, +full: U32, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.heard(near, c, item))) ->
    SimMoved(c, S.Making{k}, X.heat(unfinished, item, k, held, progress, full, turn, Fr.parts(c), t, me, near, Fr.whole(c, w)), X.heat(unfinished, item, k, held, progress, full, turn, Fr.parts(c), t, me, near, w)):
  match unfinished:
    case True{}:
      ({==}, ({==}, g))
    case False{}:
      make_same(Nat.is_lt(G.nth0(G.paid(held, G.needs_of(k)), item), G.cap_of(k)), item, k, G.paid(held, G.needs_of(k)), M.lower((progress - full : U32), G.whole_of(k)), turn, c, fit, sh, t, me, near, w, g, h)

def xcook_same(ready: Bool, +item: Nat, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.heard(near, c, item))) ->
    SimMoved(c, S.Making{k}, X.cook(ready, item, k, held, progress, turn, gain, full, Fr.parts(c), t, me, near, Fr.whole(c, w)), X.cook(ready, item, k, held, progress, turn, gain, full, Fr.parts(c), t, me, near, w)):
  match ready:
    case True{}:
      xheat_same(U32.is_lt(M.rounded((progress + gain : U32)), full), item, k, held, M.rounded((progress + gain : U32)), full, turn, c, fit, sh, t, me, near, w, g, h)
    case False{}:
      ({==}, ({==}, g))

def spare_heard(rr: S.Role, +near: +List<B.Way>, +c: Fr.Frame) -> Bool:
  match rr:
    case S.Making{k}:
      Fr.spare_heard(G.needs_of(k), 0n, near, c)
    case o:
      True{}

def offers_heard(held: +List<Nat>, needs: +List<Nat>, +k: Nat, +near: +List<B.Way>, +c: Fr.Frame, +h: F.Yes(Fr.spare_heard(needs, k, near, c))) -> F.Yes(N.offered(near, c, X.offers(held, needs, k))):
  match held needs:
    case Nil{} _:
      N.none_offer(near, c)
    case Con{0n, +hs} Nil{}:
      N.none_offer(near, c)
    case Con{1n+x, +hs} Nil{}:
      N.none_offer(near, c)
    case Con{0n, +hs} Con{0n, +ns}:
      offers_heard(hs, ns, 1n+k, near, c, M.right(Fr.heard(near, c, k), Fr.spare_heard(ns, 1n+k, near, c), h))
    case Con{0n, +hs} Con{1n+y, +ns}:
      offers_heard(hs, ns, 1n+k, near, c, h)
    case Con{1n+x, +hs} Con{0n, +ns}:
      N.more_offer(near, c, k, X.offers(hs, ns, 1n+k), M.left(Fr.heard(near, c, k), Fr.spare_heard(ns, 1n+k, near, c), h), offers_heard(hs, ns, 1n+k, near, c, M.right(Fr.heard(near, c, k), Fr.spare_heard(ns, 1n+k, near, c), h)))
    case Con{1n+x, +hs} Con{1n+y, +ns}:
      offers_heard(hs, ns, 1n+k, near, c, h)

def dump_some_same(items: +List<Nat>, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work, +g: H.Good(c, w), h: F.Yes(N.offered(near, c, items))) ->
    SimMoved(c, S.Making{k}, X.dump_some(items, k, held, progress, turn, Fr.parts(c), t, me, near, Fr.whole(c, w)), X.dump_some(items, k, held, progress, turn, Fr.parts(c), t, me, near, w)):
  match items:
    case Nil{}:
      ({==}, ({==}, g))
    case Con{+i, +r}:
      +o = {G.Offer{i <> r, B.all_sides(), None{}} : G.Offer}
      +y = G.unload(Fr.parts(c), t, me, near, turn, o, w)
      from_sent(c, G.unload(Fr.parts(c), t, me, near, turn, o, Fr.whole(c, w)), y, N.unload_same(c, fit, sh, t, me, near, turn, o, w, g, h),
        u => SimMoved(c, S.Making{k}, X.gone(u, k, held, progress, turn, Fr.whole(c, w)), X.gone(y, k, held, progress, turn, w)), gm => gone_same(y, c, gm, k, held, progress, turn, w, g))

def spare_to(-c: Fr.Frame, +near: +List<B.Way>, -a: S.Role, -b: S.Role, e: {a == b : S.Role}, h: F.Yes(spare_heard(b, near, c))) -> F.Yes(spare_heard(a, near, c)):
  %Equal.sym(S.Role, a, b, e) : F.Yes(spare_heard(_, near, c))
  h

def xdump_true(r: G.Moved, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +rr: S.Role, +me: Nat, +near: +List<B.Way>, gr: GoodMoved(c, rr, r), +h: F.Yes(spare_heard(rr, near, c))) ->
    SimMoved(c, rr, X.dump(True{}, Fr.parts(c), t, me, near, whole_moved(c, r)), X.dump(True{}, Fr.parts(c), t, me, near, r)):
  match r:
    case G.Moved{G.Craft{+k, +held, +progress, +turn}, +w}:
      (+e, +g) = gr
      recast(c, S.Making{k}, rr, X.dump(True{}, Fr.parts(c), t, me, near, G.Moved{G.Craft{k, held, progress, turn}, Fr.whole(c, w)}), X.dump(True{}, Fr.parts(c), t, me, near, G.Moved{G.Craft{k, held, progress, turn}, w}), e,
        dump_some_same(X.offers(held, G.needs_of(k), 0n), k, held, progress, turn, c, fit, sh, t, me, near, w, g, offers_heard(held, G.needs_of(k), 0n, near, c, spare_to(c, near, S.Making{k}, rr, e, h))))
    case G.Moved{G.Belt{+load, +low, +nap}, w}:
      ({==}, gr)
    case G.Moved{G.Held{+held0, +from0, +gate0, +age0, +turns0}, w}:
      ({==}, gr)
    case G.Moved{G.Lanes{+seen0, +e0, +n0, +w0, +s0}, w}:
      ({==}, gr)
    case G.Moved{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}, w}:
      ({==}, gr)
    case G.Moved{G.Flips{+e0, +n0, +w0, +s0}, w}:
      ({==}, gr)
    case G.Moved{G.Lift{+timer0, +last0, +ps0}, w}:
      ({==}, gr)
    case G.Moved{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}, w}:
      ({==}, gr)
    case G.Moved{G.Still{}, w}:
      ({==}, gr)

def xdump_same(fire: Bool, +r: G.Moved, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +rr: S.Role, +me: Nat, +near: +List<B.Way>, +gr: GoodMoved(c, rr, r), +h: F.Yes(spare_heard(rr, near, c))) ->
    SimMoved(c, rr, X.dump(fire, Fr.parts(c), t, me, near, whole_moved(c, r)), X.dump(fire, Fr.parts(c), t, me, near, r)):
  match fire:
    case False{}:
      ({==}, gr)
    case True{}:
      xdump_true(r, c, fit, sh, t, rr, me, near, gr, h)

def brew_same(powered: Bool, late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +item: Nat, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.heard(near, c, item)), +sp: F.Yes(Fr.spare_heard(G.needs_of(k), 0n, near, c))) ->
    SimMoved(c, S.Making{k}, X.brew(powered, late, gain, full, near, item, k, held, progress, turn, Fr.parts(c), t, me, Fr.whole(c, w)), X.brew(powered, late, gain, full, near, item, k, held, progress, turn, Fr.parts(c), t, me, w)):
  +ready = (powered && ((Bool.not(late) || B.warm_of(t)) && Nat.is_lt(X.wares(held, G.needs_of(k)), G.cap_of(k)))) && G.affords(held, G.needs_of(k))
  +y = X.cook(ready, item, k, held, progress, turn, gain, full, Fr.parts(c), t, me, near, w)
  from_moved(c, S.Making{k}, X.cook(ready, item, k, held, progress, turn, gain, full, Fr.parts(c), t, me, near, Fr.whole(c, w)), y, xcook_same(ready, item, k, held, progress, turn, gain, full, c, fit, sh, t, me, near, w, g, h),
    u => SimMoved(c, S.Making{k}, X.dump(B.fire_of(t), Fr.parts(c), t, me, near, u), X.dump(B.fire_of(t), Fr.parts(c), t, me, near, y)), +gy => xdump_same(B.fire_of(t), y, c, fit, sh, t, S.Making{k}, me, near, gy, sp))

# ---- Routers ----

def hub_send_same(go: Bool, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +k: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.ref(c, to, item))) ->
    SimMoved(c, S.Busy{}, G.hub_send(go, Fr.parts(c), t, me, item, from, gate, age, turns, k, to, dir, Fr.whole(c, w)), G.hub_send(go, Fr.parts(c), t, me, item, from, gate, age, turns, k, to, dir, w)):
  match go:
    case True{}:
      +p = List.get(&2, G.Part, Fr.parts(c), to)
      +v = G.hand(3n, Fr.parts(c), t, Some{to}, p, S.get(G.cells_of(w), to), dir, B.plain(me), item, w)
      +d = G.emptied(item, 1n+k, turns)
      H.from(c, G.hand(3n, Fr.parts(c), t, Some{to}, p, S.get(K.full(c, G.cells_of(w)), to), dir, B.plain(me), item, Fr.whole(c, w)), v, H.hand(3n, c, fit, sh, t, Some{to}, dir, B.plain(me), item, w, g, h),
        u => SimMoved(c, S.Busy{}, G.Moved{d, u}, G.Moved{d, v}), gv => ({==}, ({==}, gv)))
    case False{}:
      ({==}, ({==}, g))

# The item found is the one that was offered.
def OnlyItem(+item: Nat, m: Maybe<&2, G.Found>) -> Data:
  match m:
    case None{}:
      F.Fact()
    case Some{G.Found{k, to, dir, i}}:
      {i == item : Nat}

def hub_go_same(m: Maybe<&2, G.Found>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, fo: N.FoundOk(c, m), +me: Nat, +item: Nat, oi: OnlyItem(item, m), +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +w: G.Work, +g: H.Good(c, w)) ->
    SimMoved(c, S.Busy{}, G.hub_go(m, Fr.parts(c), t, me, item, from, gate, age, turns, Fr.whole(c, w)), G.hub_go(m, Fr.parts(c), t, me, item, from, gate, age, turns, w)):
  match m:
    case None{}:
      ({==}, ({==}, g))
    case Some{G.Found{+k, +to, +dir, +i}}:
      hub_send_same(Nat.is_le(8n, age) || Bool.not(G.slow(List.get(&2, G.Part, Fr.parts(c), to))), c, fit, sh, t, me, item, from, gate, age, turns, k, to, dir, w, g, (%oi : F.Yes(Fr.ref(c, to, _)); fo))

def only_taken(ok: Bool, +i: Nat, +way: B.Way, +k: Nat, -f: Unit -> Maybe<&2, G.Found>, r: OnlyItem(i, f(Unit{}))) -> OnlyItem(i, G.found(G.first_taken(ok, i, u => None{}), way, k, f)):
  match ok way:
    case True{} B.Way{to, dir}:
      {==}
    case False{} _:
      r

def only_if(ok: Bool, +i: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +k: Nat, -h: Unit -> Maybe<&2, G.Found>, r: OnlyItem(i, h(Unit{}))) ->
    OnlyItem(i, G.found(G.wants_if(ok, [i], parts, cells, f, to, dir), B.Way{to, dir}, k, h)):
  match ok:
    case True{}:
      only_taken(G.accepts(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), S.get(cells, to), dir, f, i), i, B.Way{to, dir}, k, h, r)
    case False{}:
      r

def only_due(now: Bool, +i: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +skip: Maybe<&2, Nat>, +to: Nat, +dir: Game.Rot, +k: Nat, -h: Unit -> Maybe<&2, G.Found>, r: OnlyItem(i, h(Unit{}))) ->
    OnlyItem(i, G.found(G.due(now, parts, cells, f, G.only(i, skip), B.Way{to, dir}), B.Way{to, dir}, k, h)):
  match now:
    case True{}:
      only_if(B.bit(B.all_sides(), dir) && Bool.not(B.skipped(skip, to)), i, parts, cells, f, to, dir, k, h, r)
    case False{}:
      r

def only_seek(near: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +i: Nat, +skip: Maybe<&2, Nat>) -> OnlyItem(i, G.seek(near, k, turn, late, parts, cells, f, G.only(i, skip))):
  match near:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      only_due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), i, parts, cells, f, skip, to, dir, k, u => G.seek(r, 1n+k, turn, late, parts, cells, f, G.only(i, skip)), only_seek(r, 1n+k, turn, late, parts, cells, f, i, skip))

def only_early(m: Maybe<&2, G.Found>, +i: Nat, h: OnlyItem(i, m), +near: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +skip: Maybe<&2, Nat>) -> OnlyItem(i, G.or_early(m, near, turn, parts, cells, f, G.only(i, skip))):
  match m:
    case Some{G.Found{k, to, dir, j}}:
      h
    case None{}:
      only_seek(near, 0n, turn, False{}, parts, cells, f, i, skip)

def hub_step(+m: Maybe<&2, G.Found>, +n: Maybe<&2, G.Found>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, s: N.Finds(c, m, n), +me: Nat, +item: Nat, oi: OnlyItem(item, n), +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +w: G.Work, +g: H.Good(c, w)) ->
    SimMoved(c, S.Busy{}, G.hub_go(m, Fr.parts(c), t, me, item, from, gate, age, turns, Fr.whole(c, w)), G.hub_go(n, Fr.parts(c), t, me, item, from, gate, age, turns, w)):
  (e, o) = s
  %Equal.sym(Maybe<&2, G.Found>, m, n, e) : SimMoved(c, S.Busy{}, G.hub_go(_, Fr.parts(c), t, me, item, from, gate, age, turns, Fr.whole(c, w)), G.hub_go(n, Fr.parts(c), t, me, item, from, gate, age, turns, w))
  hub_go_same(n, c, fit, sh, t, o, me, item, oi, from, gate, age, turns, w, g)

def hub_same(held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.frees(near, c))) ->
    SimMoved(c, S.Busy{}, G.hub(held, from, gate, age, turns, Fr.parts(c), t, me, near, Fr.whole(c, w)), G.hub(held, from, gate, age, turns, Fr.parts(c), t, me, near, w)):
  match held:
    case None{}:
      ({==}, ({==}, g))
    case Some{+i}:
      +o = G.only(i, B.skip_if(gate, from))
      +cs = G.cells_of(w)
      hub_step(G.scan(near, G.nth0(turns, i), Fr.parts(c), K.full(c, cs), B.plain(me), o), G.scan(near, G.nth0(turns, i), Fr.parts(c), cs, B.plain(me), o), c, fit, sh, t,
        N.scan_same(near, G.nth0(turns, i), c, fit, sh, cs, H.alone_of(c, w, g), B.plain(me), o, N.free_offer(near, c, [i], h)), me, i,
        only_early(G.seek(near, 0n, G.nth0(turns, i), True{}, Fr.parts(c), cs, B.plain(me), o), i, only_seek(near, 0n, G.nth0(turns, i), True{}, Fr.parts(c), cs, B.plain(me), i, B.skip_if(gate, from)), near, G.nth0(turns, i), Fr.parts(c), cs, B.plain(me), B.skip_if(gate, from)),
        from, gate, Nat.min(8n, 1n+age), turns, w, g)

# ---- Junctions ----

def ripe_same(ripe: Bool, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.refm(c, to, item))) ->
    SimMaybe(c, G.ripe_give(ripe, Fr.parts(c), t, to, dir, f, item, Fr.whole(c, w)), G.ripe_give(ripe, Fr.parts(c), t, to, dir, f, item, w)):
  match ripe:
    case True{}:
      give_same(c, fit, sh, t, to, dir, f, item, w, g, h)
    case False{}:
      ({==}, {==})

def lane_go_same(m: Maybe<&2, G.Work>, +c: Fr.Frame, gm: GoodMaybe(c, m), +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work, +g: H.Good(c, w)) -> SimPassed(c, G.lane_go(whole_maybe(c, m), item, age, rest, Fr.whole(c, w)), G.lane_go(m, item, age, rest, w)):
  match m:
    case Some{v}:
      ({==}, gm)
    case None{}:
      ({==}, g)

def lane_same(q: +List<G.Parcel>, +wait: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.freem(c, to))) ->
    SimPassed(c, G.lane(q, wait, Fr.parts(c), t, to, dir, f, Fr.whole(c, w)), G.lane(q, wait, Fr.parts(c), t, to, dir, f, w)):
  match q:
    case Nil{}:
      ({==}, g)
    case Con{G.Parcel{+item, +age}, +rest}:
      +y = G.ripe_give(Nat.is_le(wait, age), Fr.parts(c), t, to, dir, f, item, w)
      from_maybe(c, G.ripe_give(Nat.is_le(wait, age), Fr.parts(c), t, to, dir, f, item, Fr.whole(c, w)), y, ripe_same(Nat.is_le(wait, age), c, fit, sh, t, to, dir, f, item, w, g, Fr.refm_of(c, to, item, h)),
        u => SimPassed(c, G.lane_go(u, item, age, rest, Fr.whole(c, w)), G.lane_go(y, item, age, rest, w)), gm => lane_go_same(y, c, gm, item, age, rest, w, g))

def cross_s_same(ps: G.Passed, +c: Fr.Frame, gp: GoodPassed(c, ps), +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +t: B.Tick) -> SimMoved(c, S.Busy{}, G.cross_s(whole_passed(c, ps), e, n, w, t), G.cross_s(ps, e, n, w, t)):
  match ps:
    case G.Passed{s, v}:
      ({==}, ({==}, gp))

def cross_w_same(ps: G.Passed, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, gp: GoodPassed(c, ps), +e: +List<G.Parcel>, +n: +List<G.Parcel>, +s: +List<G.Parcel>, +me: Nat, +near: B.Four, +h: F.Yes(Fr.free4(c, near))) ->
    SimMoved(c, S.Busy{}, G.cross_w(whole_passed(c, ps), e, n, s, Fr.parts(c), t, me, near), G.cross_w(ps, e, n, s, Fr.parts(c), t, me, near)):
  match ps:
    case G.Passed{+q, +v}:
      +y = G.lane(s, 26n, Fr.parts(c), t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v)
      from_passed(c, G.lane(s, 26n, Fr.parts(c), t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), Fr.whole(c, v)), y, lane_same(s, 26n, c, fit, sh, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v, gp, Fr.pick_free(c, near, Game.South{}, h)),
        u => SimMoved(c, S.Busy{}, G.cross_s(u, e, n, q, t), G.cross_s(y, e, n, q, t)), gy => cross_s_same(y, c, gy, e, n, q, t))

def cross_n_same(ps: G.Passed, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, gp: GoodPassed(c, ps), +e: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +me: Nat, +near: B.Four, +h: F.Yes(Fr.free4(c, near))) ->
    SimMoved(c, S.Busy{}, G.cross_n(whole_passed(c, ps), e, w, s, Fr.parts(c), t, me, near), G.cross_n(ps, e, w, s, Fr.parts(c), t, me, near)):
  match ps:
    case G.Passed{+q, +v}:
      +y = G.lane(w, 26n, Fr.parts(c), t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v)
      from_passed(c, G.lane(w, 26n, Fr.parts(c), t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), Fr.whole(c, v)), y, lane_same(w, 26n, c, fit, sh, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v, gp, Fr.pick_free(c, near, Game.West{}, h)),
        u => SimMoved(c, S.Busy{}, G.cross_w(u, e, q, s, Fr.parts(c), t, me, near), G.cross_w(y, e, q, s, Fr.parts(c), t, me, near)), gy => cross_w_same(y, c, fit, sh, t, gy, e, q, s, me, near, h))

def cross_e_same(ps: G.Passed, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, gp: GoodPassed(c, ps), +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +me: Nat, +near: B.Four, +h: F.Yes(Fr.free4(c, near))) ->
    SimMoved(c, S.Busy{}, G.cross_e(whole_passed(c, ps), n, w, s, Fr.parts(c), t, me, near), G.cross_e(ps, n, w, s, Fr.parts(c), t, me, near)):
  match ps:
    case G.Passed{+q, +v}:
      +y = G.lane(n, 26n, Fr.parts(c), t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v)
      from_passed(c, G.lane(n, 26n, Fr.parts(c), t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), Fr.whole(c, v)), y, lane_same(n, 26n, c, fit, sh, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v, gp, Fr.pick_free(c, near, Game.North{}, h)),
        u => SimMoved(c, S.Busy{}, G.cross_n(u, q, w, s, Fr.parts(c), t, me, near), G.cross_n(y, q, w, s, Fr.parts(c), t, me, near)), gy => cross_n_same(y, c, fit, sh, t, gy, q, w, s, me, near, h))

def cross_same(+e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: B.Four, +v: G.Work, +g: H.Good(c, v), +h: F.Yes(Fr.free4(c, near))) ->
    SimMoved(c, S.Busy{}, G.cross(e, n, w, s, Fr.parts(c), t, me, near, Fr.whole(c, v)), G.cross(e, n, w, s, Fr.parts(c), t, me, near, v)):
  +y = G.lane(e, 26n, Fr.parts(c), t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v)
  from_passed(c, G.lane(e, 26n, Fr.parts(c), t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), Fr.whole(c, v)), y, lane_same(e, 26n, c, fit, sh, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v, g, Fr.pick_free(c, near, Game.East{}, h)),
    u => SimMoved(c, S.Busy{}, G.cross_e(u, n, w, s, Fr.parts(c), t, me, near), G.cross_e(y, n, w, s, Fr.parts(c), t, me, near)), gy => cross_e_same(y, c, fit, sh, t, gy, n, w, s, me, near, h))
