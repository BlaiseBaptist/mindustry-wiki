import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandAsk.bend as K
import ./RandBlocks.bend as X
import ./RandFrame.bend as Fr
import ./RandGive.bend as H
import ./RandMoves.bend as V
import ./RandRefs.bend as F
import ./RandScan.bend as N
import ./RandSide.bend as S

# The updates of bridges, unloaders and plastanium conveyors, and then of any block (update_same),
# do the same for a part alone as in the whole print.

# ---- Bridges ----

def out_same(beat: Bool, +q: +List<G.Parcel>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.free(c, to))) ->
    V.SimPassed(c, G.bridge_out(beat, q, Fr.parts(c), t, me, to, dir, Fr.whole(c, w)), G.bridge_out(beat, q, Fr.parts(c), t, me, to, dir, w)):
  match beat:
    case True{}:
      V.lane_same(q, 74n, c, fit, sh, t, Some{to}, dir, B.linked(me), w, g, h)
    case False{}:
      ({==}, g)

def done_same(ps: G.Passed, +c: Fr.Frame, gp: V.GoodPassed(c, ps), +held: +List<Nat>, +take: Nat, +turn: Nat) -> V.SimMoved(c, S.Busy{}, G.bridge_done(V.whole_passed(c, ps), held, take, turn), G.bridge_done(ps, held, take, turn)):
  match ps:
    case G.Passed{q, v}:
      ({==}, ({==}, gp))

def bridge_same(tk: G.Taken, +buffer: +List<G.Parcel>, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.free(c, to))) ->
    V.SimMoved(c, S.Busy{}, G.bridge(tk, buffer, turn, Fr.parts(c), t, me, to, dir, Fr.whole(c, w)), G.bridge(tk, buffer, turn, Fr.parts(c), t, me, to, dir, w)):
  match tk:
    case G.Taken{+item, +held, +take}:
      +y = G.bridge_out(B.beat_of(t), G.pushed(item, buffer), Fr.parts(c), t, me, to, dir, w)
      V.from_passed(c, G.bridge_out(B.beat_of(t), G.pushed(item, buffer), Fr.parts(c), t, me, to, dir, Fr.whole(c, w)), y, out_same(B.beat_of(t), G.pushed(item, buffer), c, fit, sh, t, me, to, dir, w, g, h),
        u => V.SimMoved(c, S.Busy{}, G.bridge_done(u, held, take, turn), G.bridge_done(y, held, take, turn)), gy => done_same(y, c, gy, held, take, turn))

def back_same(m: Maybe<&2, G.Work>, +c: Fr.Frame, gm: V.GoodMaybe(c, m), +i: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work, +g: H.Good(c, w)) ->
    V.SimMoved(c, S.Busy{}, G.phase_back(V.whole_maybe(c, m), i, held, take, turn, count, Fr.whole(c, w)), G.phase_back(m, i, held, take, turn, count, w)):
  match m:
    case Some{v}:
      ({==}, ({==}, gm))
    case None{}:
      ({==}, ({==}, g))

def phase_sent_same(tk: G.Taken, +count: Nat, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.free(c, to))) ->
    V.SimMoved(c, S.Busy{}, G.phase_sent(tk, count, turn, Fr.parts(c), t, me, to, dir, Fr.whole(c, w)), G.phase_sent(tk, count, turn, Fr.parts(c), t, me, to, dir, w)):
  match tk:
    case G.Taken{None{}, held, take}:
      ({==}, ({==}, g))
    case G.Taken{Some{+i}, +held, +take}:
      +y = G.give(Fr.parts(c), t, Some{to}, dir, B.linked(me), i, w)
      V.from_maybe(c, G.give(Fr.parts(c), t, Some{to}, dir, B.linked(me), i, Fr.whole(c, w)), y, V.give_same(c, fit, sh, t, Some{to}, dir, B.linked(me), i, w, g, Fr.ref_of(c, to, i, h)),
        u => V.SimMoved(c, S.Busy{}, G.phase_back(u, i, held, take, turn, count, Fr.whole(c, w)), G.phase_back(y, i, held, take, turn, count, w)), gm => back_same(y, c, gm, i, held, take, turn, count, w, g))

def phase_same(now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.free(c, to))) ->
    V.SimMoved(c, S.Busy{}, G.phase_go(now, count, take, held, turn, Fr.parts(c), t, me, to, dir, Fr.whole(c, w)), G.phase_go(now, count, take, held, turn, Fr.parts(c), t, me, to, dir, w)):
  match now:
    case False{}:
      ({==}, ({==}, g))
    case True{}:
      phase_sent_same(G.take_next(take, held), Nat.sub(count, 2n), turn, c, fit, sh, t, me, to, dir, w, g, h)

def out_go_same(m: Maybe<&2, G.Sent>, +c: Fr.Frame, gm: N.GoodSent(c, m), +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +w: G.Work, +g: H.Good(c, w)) ->
    V.SimMoved(c, S.Busy{}, G.out_go(N.whole_sent(c, m), held, take, turn, buffer, count, Fr.whole(c, w)), G.out_go(m, held, take, turn, buffer, count, w)):
  match m:
    case None{}:
      ({==}, ({==}, g))
    case Some{G.Sent{k, item, v}}:
      ({==}, ({==}, gm))

def hand_out_same(+held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.frees(near, c))) ->
    V.SimMoved(c, S.Busy{}, G.hand_out(held, take, turn, buffer, count, Fr.parts(c), t, me, open, near, Fr.whole(c, w)), G.hand_out(held, take, turn, buffer, count, Fr.parts(c), t, me, open, near, w)):
  +o = {G.Offer{G.held_items(held, 0n), open, None{}} : G.Offer}
  +y = G.unload(Fr.parts(c), t, me, near, turn, o, w)
  V.from_sent(c, G.unload(Fr.parts(c), t, me, near, turn, o, Fr.whole(c, w)), y, N.unload_same(c, fit, sh, t, me, near, turn, o, w, g, N.free_offer(near, c, G.held_items(held, 0n), h)),
    u => V.SimMoved(c, S.Busy{}, G.out_go(u, held, take, turn, buffer, count, Fr.whole(c, w)), G.out_go(y, held, take, turn, buffer, count, w)), gm => out_go_same(y, c, gm, held, take, turn, buffer, count, w, g))

def span_same(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +w: G.Work, +g: H.Good(c, w),
  h: F.Yes(Fr.freew(c, to)), k: F.Yes(Fr.frees(near, c))) ->
    V.SimMoved(c, S.Busy{}, G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, Fr.parts(c), t, me, Fr.whole(c, w)), G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, Fr.parts(c), t, me, w)):
  match to phase:
    case None{} _:
      hand_out_same(held, take, turn, buffer, count, c, fit, sh, t, me, open, near, w, g, k)
    case Some{B.Way{+j, +d}} False{}:
      bridge_same(G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, c, fit, sh, t, me, j, d, w, g, h)
    case Some{B.Way{+j, +d}} True{}:
      phase_same(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))), Nat.add(count, M.ones(B.warm_of(t) && (powered && had))), take, held, turn, c, fit, sh, t, me, j, d, w, g, h)

# ---- Unloaders ----

# All of these stand on the unloader's side.
def near_by(ss: +List<B.Stat>, +c: Fr.Frame) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{B.Stat{to, dir, used, load, gives, takes}, r}:
      Fr.in_part(c, to) && near_by(r, c)

def by(-a: Bool, -b: Bool, x: F.Yes(a), y: F.Yes(b)) -> F.Yes(a && b):
  M.joined(a, b, x, y)

def stats_by(ps: +List<B.Partner>, +c: Fr.Frame, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +g: G.Grain, +h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) -> F.Yes(near_by(G.stats(ps, parts, cells, me, item, g), c)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      by(Fr.in_part(c, to), near_by(G.stats(r, parts, cells, me, item, g), c), M.left(Fr.in_part(c, to), S.tidy(r, Fr.side(c), Fr.own(c)), h), stats_by(r, c, parts, cells, me, item, g, M.right(Fr.in_part(c, to), S.tidy(r, Fr.side(c), Fr.own(c)), h)))

def bump_by(ss: +List<B.Stat>, +c: Fr.Frame, +h: F.Yes(near_by(ss, c))) -> F.Yes(near_by(B.bump(ss), c)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      by(Fr.in_part(c, to), near_by(B.bump(r), c), M.left(Fr.in_part(c, to), near_by(r, c), h), bump_by(r, c, M.right(Fr.in_part(c, to), near_by(r, c), h)))

def stat_on(s: B.Stat, +c: Fr.Frame) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      Fr.in_part(c, to)

def ins_by(yes: Bool, x: B.Stat, e: B.Stat, +r: +List<B.Stat>, -f: Unit -> +List<B.Stat>, +c: Fr.Frame, hx: F.Yes(stat_on(x, c)), he: F.Yes(stat_on(e, c)), hr: F.Yes(near_by(r, c)), hf: F.Yes(near_by(f(Unit{}), c))) ->
    F.Yes(near_by(B.ins(yes, x, e, r, f), c)):
  match yes x e:
    case True{} B.Stat{+a, b1, c1, d1, e1, f1} B.Stat{+a2, b2, c2, d2, e2, f2}:
      by(Fr.in_part(c, a), Fr.in_part(c, a2) && near_by(r, c), hx, by(Fr.in_part(c, a2), near_by(r, c), he, hr))
    case False{} B.Stat{+a, b1, c1, d1, e1, f1} B.Stat{+a2, b2, c2, d2, e2, f2}:
      by(Fr.in_part(c, a2), near_by(f(Unit{}), c), he, hf)

def head_on(e: B.Stat, +r: +List<B.Stat>, +c: Fr.Frame, h: F.Yes(near_by(e <> r, c))) -> F.Yes(stat_on(e, c)):
  match e:
    case B.Stat{+to, dir, used, load, gives, takes}:
      M.left(Fr.in_part(c, to), near_by(r, c), h)

def tail_on(e: B.Stat, +r: +List<B.Stat>, +c: Fr.Frame, h: F.Yes(near_by(e <> r, c))) -> F.Yes(near_by(r, c)):
  match e:
    case B.Stat{+to, dir, used, load, gives, takes}:
      M.right(Fr.in_part(c, to), near_by(r, c), h)

def one_by(x: B.Stat, +c: Fr.Frame, h: F.Yes(stat_on(x, c))) -> F.Yes(near_by([x], c)):
  match x:
    case B.Stat{+to, dir, used, load, gives, takes}:
      by(Fr.in_part(c, to), True{}, h, {==})

def insert_by(ss: +List<B.Stat>, +full: Nat, +x: B.Stat, +c: Fr.Frame, +hx: F.Yes(stat_on(x, c)), +h: F.Yes(near_by(ss, c))) -> F.Yes(near_by(G.insert(full, x, ss), c)):
  match ss:
    case Nil{}:
      one_by(x, c, hx)
    case Con{+e, +r}:
      ins_by(G.before(full, x, e), x, e, r, u => G.insert(full, x, r), c, hx, head_on(e, r, c, h), tail_on(e, r, c, h), insert_by(r, full, x, c, hx, tail_on(e, r, c, h)))

def sort_by(ss: +List<B.Stat>, +full: Nat, +acc: +List<B.Stat>, +c: Fr.Frame, +h: F.Yes(near_by(ss, c)), +k: F.Yes(near_by(acc, c))) -> F.Yes(near_by(G.sort(full, ss, acc), c)):
  match ss:
    case Nil{}:
      k
    case Con{+s, +r}:
      sort_by(r, full, G.insert(full, s, acc), c, tail_on(s, r, c, h), insert_by(acc, full, s, c, head_on(s, r, c, h), k))

def kept_by(ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +c: Fr.Frame, +h: F.Yes(near_by(ss, c))) -> F.Yes(S.tidy(B.kept(ss, a, b), Fr.side(c), Fr.own(c))):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      by(Fr.in_part(c, to), S.tidy(B.kept(r, a, b), Fr.side(c), Fr.own(c)), M.left(Fr.in_part(c, to), near_by(r, c), h), kept_by(r, a, b, c, M.right(Fr.in_part(c, to), near_by(r, c), h)))

def ranks_by(ps: +List<B.Partner>, +all: +List<B.Partner>, +s: Bool, +own: +List<Bool>, +h: F.Yes(S.tidy(ps, s, own))) -> F.Yes(S.tidy(B.ranks.go(ps, all), s, own)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      by(S.on(s, own, to), S.tidy(B.ranks.go(r, all), s, own), M.left(S.on(s, own, to), S.tidy(r, s, own), h), ranks_by(r, all, s, own, M.right(S.on(s, own, to), S.tidy(r, s, own), h)))

def MaybeOn(+c: Fr.Frame, m: Maybe<&2, B.Stat>) -> Data:
  match m:
    case None{}:
      F.Fact()
    case Some{s}:
      F.Yes(stat_on(s, c))

def first_if_on(yes: Bool, s: B.Stat, -f: Unit -> Maybe<&2, B.Stat>, +c: Fr.Frame, h: F.Yes(stat_on(s, c)), r: MaybeOn(c, f(Unit{}))) -> MaybeOn(c, B.first_if(yes, s, f)):
  match yes:
    case True{}:
      h
    case False{}:
      r

def taker_on(ss: +List<B.Stat>, +c: Fr.Frame, +h: F.Yes(near_by(ss, c))) -> MaybeOn(c, B.first_taker(ss)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      first_if_on(B.takes_of(s), s, u => B.first_taker(r), c, head_on(s, r, c, h), taker_on(r, c, tail_on(s, r, c, h)))

def last_if_on(m: Maybe<&2, B.Stat>, yes: Bool, s: B.Stat, +c: Fr.Frame, k: MaybeOn(c, m), h: F.Yes(stat_on(s, c))) -> MaybeOn(c, B.last_if(m, yes, s)):
  match m yes:
    case Some{x} _:
      k
    case None{} True{}:
      h
    case None{} False{}:
      {==}

def giver_on(ss: +List<B.Stat>, +c: Fr.Frame, +h: F.Yes(near_by(ss, c))) -> MaybeOn(c, B.last_giver(ss)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      last_if_on(B.last_giver(r), B.gives_of(s), s, c, giver_on(r, c, tail_on(s, r, c, h)), head_on(s, r, c, h))

def less_kept(b: Maybe<&2, G.Cell>, item: Nat, s: Bool, own: +List<Bool>) -> H.Kept(G.less_one(b, item), S.kindm(b, s, own), s, own):
  match b:
    case None{}:
      {==}
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case Some{G.Still{}}:
      {==}

# An unloader keeps its neighbours, whatever it does to its counters.
def lift_role(+ps: +List<B.Partner>, +c: Fr.Frame, h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) -> {S.Moving{S.tidy(B.ranks(ps), Fr.side(c), Fr.own(c))} == S.Moving{True{}} : S.Role}:
  %Equal.sym(Bool, S.tidy(B.ranks(ps), Fr.side(c), Fr.own(c)), True{}, ranks_by(ps, ps, Fr.side(c), Fr.own(c), h)) : {S.Moving{_} == S.Moving{True{}} : S.Role}
  {==}

def lifted_same(m: Maybe<&2, G.Work>, +c: Fr.Frame, gm: V.GoodMaybe(c, m), +from: Nat, +to: Nat, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(near_by(sorted, c)), +o: F.Yes(Fr.in_part(c, from))) ->
    V.SimMoved(c, S.Moving{True{}}, G.lifted(V.whole_maybe(c, m), from, to, item, sorted, now, full, Fr.whole(c, w)), G.lifted(m, from, to, item, sorted, now, full, w)):
  match m:
    case None{}:
      +d = {G.Lift{M.lower(now, full), item, B.ranks(B.kept(sorted, None{}, None{}))} : G.Cell}
      H.from(c, G.lose(Fr.whole(c, w)), G.lose(w), H.lose_sim(c, w, g), u => V.SimMoved(c, S.Moving{True{}}, G.Moved{d, u}, G.Moved{d, G.lose(w)}),
        gv => ({==}, (lift_role(B.kept(sorted, None{}, None{}), c, kept_by(sorted, None{}, None{}, c, h)), gv)))
    case Some{+v}:
      +cs = G.cells_of(v)
      +gg = {gm : H.Good(c, v)}
      +d = {G.Lift{(now - full : U32), item, B.ranks(B.kept(sorted, Some{from}, Some{to}))} : G.Cell}
      +y = G.stored(G.less_one(S.get(cs, from), item), False{}, Some{from}, v)
      %Equal.sym(Maybe<&2, G.Cell>, S.get(K.full(c, cs), from), S.get(cs, from), S.get_on(Fr.side(c), cs, Fr.own(c), Fr.others(c), from, o)) :
        V.SimMoved(c, S.Moving{True{}}, G.Moved{d, G.stored(G.less_one(_, item), False{}, Some{from}, Fr.whole(c, v))}, G.Moved{d, y})
      H.from(c, G.stored(G.less_one(S.get(cs, from), item), False{}, Some{from}, Fr.whole(c, v)), y,
        H.stored_sim(c, G.less_one(S.get(cs, from), item), False{}, Some{from}, v, o, gg, less_kept(S.get(cs, from), item, Fr.side(c), Fr.own(c))),
        u => V.SimMoved(c, S.Moving{True{}}, G.Moved{d, u}, G.Moved{d, y}), gv => ({==}, (lift_role(B.kept(sorted, Some{from}, Some{to}), c, kept_by(sorted, Some{from}, Some{to}, c, h)), gv)))

def idle_lift(+c: Fr.Frame, +x: U32, +item: Nat, +sorted: +List<B.Stat>, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(near_by(sorted, c))) ->
    V.SimMoved(c, S.Moving{True{}}, G.Moved{G.Lift{x, item, B.ranks(B.kept(sorted, None{}, None{}))}, Fr.whole(c, w)}, G.Moved{G.Lift{x, item, B.ranks(B.kept(sorted, None{}, None{}))}, w}):
  ({==}, (lift_role(B.kept(sorted, None{}, None{}), c, kept_by(sorted, None{}, None{}, c, h)), g))

def moving_same(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +full: U32, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(near_by(sorted, c)), +o: F.Yes(Fr.in_part(c, from)), +ot: F.Yes(Fr.in_part(c, to))) ->
    V.SimMoved(c, S.Moving{True{}}, G.moving(yes, to, dir, from, item, sorted, now, full, Fr.parts(c), t, me, Fr.whole(c, w)), G.moving(yes, to, dir, from, item, sorted, now, full, Fr.parts(c), t, me, w)):
  match yes:
    case True{}:
      +y = G.give(Fr.parts(c), t, Some{to}, dir, B.plain(me), item, w)
      V.from_maybe(c, G.give(Fr.parts(c), t, Some{to}, dir, B.plain(me), item, Fr.whole(c, w)), y, V.give_same(c, fit, sh, t, Some{to}, dir, B.plain(me), item, w, g, N.ref_on(c, to, item, ot)),
        u => V.SimMoved(c, S.Moving{True{}}, G.lifted(u, from, to, item, sorted, now, full, Fr.whole(c, w)), G.lifted(y, from, to, item, sorted, now, full, w)), gm => lifted_same(y, c, gm, from, to, item, sorted, now, full, w, g, h, o))
    case False{}:
      idle_lift(c, M.lower(now, full), item, sorted, w, g, h)

def move_same(to: Maybe<&2, B.Stat>, fr: Maybe<&2, B.Stat>, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +full: U32, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(near_by(sorted, c)), a: MaybeOn(c, to), b: MaybeOn(c, fr)) ->
    V.SimMoved(c, S.Moving{True{}}, G.move(to, fr, item, sorted, now, full, Fr.parts(c), t, me, Fr.whole(c, w)), G.move(to, fr, item, sorted, now, full, Fr.parts(c), t, me, w)):
  match to fr:
    case Some{B.Stat{+tk, +td, +tu, +tl, +tg, +tt}} Some{B.Stat{+fk, +fd, +fu, +fl, +fg, +ft}}:
      moving_same(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, now, full, c, fit, sh, t, me, w, g, h, b, a)
    case None{} _:
      idle_lift(c, M.lower(now, full), item, sorted, w, g, h)
    case Some{B.Stat{+tk, +td, +tu, +tl, +tg, +tt}} None{}:
      idle_lift(c, M.lower(now, full), item, sorted, w, g, h)

def still_lift(+c: Fr.Frame, +x: U32, +last: Nat, +ps: +List<B.Partner>, +w: G.Work, +g: H.Good(c, w), h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) -> V.SimMoved(c, S.Moving{True{}}, G.Moved{G.Lift{x, last, ps}, Fr.whole(c, w)}, G.Moved{G.Lift{x, last, ps}, w}):
  ({==}, ((%Equal.sym(Bool, S.tidy(ps, Fr.side(c), Fr.own(c)), True{}, h) : {S.Moving{_} == S.Moving{True{}} : S.Role}; {==}), g))

# What an unloader chose came from its neighbours.
def ChosenBy(+c: Fr.Frame, m: Maybe<&2, G.Chosen>) -> Data:
  match m:
    case None{}:
      F.Fact()
    case Some{G.Chosen{item, ss}}:
      F.Yes(near_by(ss, c))

def chosen_by(yes: Bool, +item: Nat, +ss: +List<B.Stat>, +c: Fr.Frame, h: F.Yes(near_by(ss, c))) -> ChosenBy(c, G.chosen(yes, item, ss)):
  match yes:
    case True{}:
      h
    case False{}:
      {==}

def or_try_by(a: Maybe<&2, G.Chosen>, -f: Unit -> Maybe<&2, G.Chosen>, +c: Fr.Frame, h: ChosenBy(c, a), k: ChosenBy(c, f(Unit{}))) -> ChosenBy(c, G.or_try(a, f)):
  match a:
    case Some{G.Chosen{item, ss}}:
      h
    case None{}:
      k

def try_by(+ps: +List<B.Partner>, +c: Fr.Frame, +cs: +List<G.Cell>, +me: Nat, +item: Nat, +g: G.Grain, +h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) -> ChosenBy(c, G.try(ps, Fr.parts(c), cs, me, item, g)):
  chosen_by(B.distinct(G.stats(ps, Fr.parts(c), cs, me, item, g), False{}, False{}), item, G.stats(ps, Fr.parts(c), cs, me, item, g), c, stats_by(ps, c, Fr.parts(c), cs, me, item, g, h))

def seek_by(n: Nat, +i: Nat, +kinds: Nat, +ps: +List<B.Partner>, +c: Fr.Frame, +cs: +List<G.Cell>, +me: Nat, +g: G.Grain, +h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) -> ChosenBy(c, G.seek_item(n, i, kinds, ps, Fr.parts(c), cs, me, g)):
  match n:
    case 0n:
      {==}
    case 1n++m:
      or_try_by(G.try(ps, Fr.parts(c), cs, me, i, g), u => G.seek_item(m, G.wrapped(i, kinds), kinds, ps, Fr.parts(c), cs, me, g), c, try_by(ps, c, cs, me, i, g, h), seek_by(m, G.wrapped(i, kinds), kinds, ps, c, cs, me, g, h))

def choose_by(set: Maybe<&2, Nat>, +last: Nat, +kinds: Nat, +ps: +List<B.Partner>, +c: Fr.Frame, +cs: +List<G.Cell>, +me: Nat, +g: G.Grain, +h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) -> ChosenBy(c, G.choose(set, last, kinds, ps, Fr.parts(c), cs, me, g)):
  match set:
    case Some{+item}:
      try_by(ps, c, cs, me, item, g, h)
    case None{}:
      seek_by(kinds, G.wrapped(last, kinds), kinds, ps, c, cs, me, g, h)

def act_same(m: Maybe<&2, G.Chosen>, +gr: G.Grain, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +w: G.Work, +g: H.Good(c, w), k: ChosenBy(c, m), h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) ->
    V.SimMoved(c, S.Moving{True{}}, G.act(m, gr, now, full, last, ps, Fr.parts(c), t, me, Fr.whole(c, w)), G.act(m, gr, now, full, last, ps, Fr.parts(c), t, me, w)):
  match m:
    case None{}:
      still_lift(c, M.lower(now, full), last, ps, w, g, h)
    case Some{G.Chosen{+item, +ss}}:
      +so = G.sort(G.full_of(gr), B.bump(ss), Nil{})
      +hs = sort_by(B.bump(ss), G.full_of(gr), Nil{}, c, bump_by(ss, c, k), {==})
      move_same(B.first_taker(so), B.last_giver(so), item, so, now, full, c, fit, sh, t, me, w, g, hs, taker_on(so, c, hs), giver_on(so, c, hs))

def lifting_same(few: Bool, wait: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(S.tidy(ps, Fr.side(c), Fr.own(c)))) ->
    V.SimMoved(c, S.Moving{True{}}, G.lifting(few, wait, set, kinds, gr, timer, now, full, last, ps, Fr.parts(c), t, me, Fr.whole(c, w)), G.lifting(few, wait, set, kinds, gr, timer, now, full, last, ps, Fr.parts(c), t, me, w)):
  match few wait:
    case True{} _:
      still_lift(c, timer, last, ps, w, g, h)
    case False{} True{}:
      still_lift(c, now, last, ps, w, g, h)
    case False{} False{}:
      +cs = G.cells_of(w)
      %Equal.sym(Maybe<&2, G.Chosen>, G.choose(set, last, kinds, ps, Fr.parts(c), K.full(c, cs), me, gr), G.choose(set, last, kinds, ps, Fr.parts(c), cs, me, gr), N.choose_same(set, last, kinds, ps, c, fit, sh, cs, H.alone_of(c, w, g), me, gr, h)) :
        V.SimMoved(c, S.Moving{True{}}, G.act(_, gr, now, full, last, ps, Fr.parts(c), t, me, Fr.whole(c, w)), G.act(G.choose(set, last, kinds, ps, Fr.parts(c), cs, me, gr), gr, now, full, last, ps, Fr.parts(c), t, me, w))
      act_same(G.choose(set, last, kinds, ps, Fr.parts(c), cs, me, gr), gr, now, full, last, ps, c, fit, sh, t, me, w, g, choose_by(set, last, kinds, ps, c, cs, me, gr, h), h)

# ---- Plastanium conveyors ----

def tray_done_same(done: Bool, +k: Nat, +v: G.Work, +c: Fr.Frame, -f: Nat -> G.Work -> G.Moved, -h: Nat -> G.Work -> G.Moved, gv: H.Good(c, v), r: V.SimMoved(c, S.Busy{}, f(k, Fr.whole(c, v)), h(k, v))) ->
    V.SimMoved(c, S.Busy{}, G.tray_done(done, k, Fr.whole(c, v), f), G.tray_done(done, k, v, h)):
  match done:
    case True{}:
      ({==}, ({==}, gv))
    case False{}:
      r

def poured_same(m: Maybe<&2, G.Sent>, +c: Fr.Frame, gm: N.GoodSent(c, m), +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +w: G.Work, +g: H.Good(c, w), -f: Nat -> G.Work -> G.Moved, -h: Nat -> G.Work -> G.Moved,
  r: @k:Nat -> @v:G.Work -> H.Good(c, v) -> V.SimMoved(c, S.Busy{}, f(k, Fr.whole(c, v)), h(k, v))) ->
    V.SimMoved(c, S.Busy{}, G.poured(N.whole_sent(c, m), last, count, turn, Fr.whole(c, w), f), G.poured(m, last, count, turn, w, h)):
  match m:
    case None{}:
      ({==}, ({==}, g))
    case Some{G.Sent{+k, item, +v}}:
      +gg = {gm : H.Good(c, v)}
      tray_done_same(Nat.is_eq(count, 1n), k, v, c, f, h, gg, r(k, v, gg))

def pour_same(n: Nat, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(Fr.frees(near, c))) ->
    V.SimMoved(c, S.Busy{}, G.pour_out(n, last, count, turn, Fr.parts(c), t, me, near, Fr.whole(c, w)), G.pour_out(n, last, count, turn, Fr.parts(c), t, me, near, w)):
  match n:
    case 0n:
      ({==}, ({==}, g))
    case 1n++p:
      +o = G.tray_offer(last)
      +y = G.unload(Fr.parts(c), t, me, near, turn, o, w)
      V.from_sent(c, G.unload(Fr.parts(c), t, me, near, turn, o, Fr.whole(c, w)), y, N.unload_same(c, fit, sh, t, me, near, turn, o, w, g, N.free_offer(near, c, N.items_of(o), h)),
        u => V.SimMoved(c, S.Busy{}, G.poured(u, last, count, turn, Fr.whole(c, w), k => v => G.pour_out(p, last, Nat.sub(count, 1n), k, Fr.parts(c), t, me, near, v)),
          G.poured(y, last, count, turn, w, k => v => G.pour_out(p, last, Nat.sub(count, 1n), k, Fr.parts(c), t, me, near, v))),
        gm => poured_same(y, c, gm, last, count, turn, w, g, k => v => G.pour_out(p, last, Nat.sub(count, 1n), k, Fr.parts(c), t, me, near, v), k => v => G.pour_out(p, last, Nat.sub(count, 1n), k, Fr.parts(c), t, me, near, v),
          +k => +v => +gv => pour_same(p, last, Nat.sub(count, 1n), k, c, fit, sh, t, me, near, v, gv, h)))

# The stack that this one passes on to stands on the same side.
def pass_near(+k: Nat, part: Maybe<&2, G.Part>, +b: Maybe<&2, G.Cell>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +c: Fr.Frame, +w: G.Work, +g: H.Good(c, w), +o: F.Yes(Fr.in_part(c, k)), at: {S.get(G.cells_of(w), k) == b : Maybe<&2, G.Cell>}) ->
    V.SimMoved(c, S.Busy{}, G.pass_to(Some{k}, part, b, last, count, warm, turn, Fr.whole(c, w)), G.pass_to(Some{k}, part, b, last, count, warm, turn, w)):
  match part b:
    case None{} _:
      ({==}, ({==}, g))
    case Some{G.Stack{d2, f2, n2}} None{}:
      ({==}, ({==}, g))
    case Some{G.Stack{d2, f2, n2}} Some{G.Tray{l2, c2, True{}, cool2, warm2, t2}}:
      ({==}, ({==}, g))
    case Some{G.Stack{d2, f2, n2}} Some{G.Tray{+l2, +c2, False{}, +cool2, +warm2, +t2}}:
      +d = {G.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2} : G.Cell}
      +y = {G.Tray{last, 0n, False{}, 30n, 15n, turn} : G.Cell}
      H.from(c, G.put(k, d, False{}, Fr.whole(c, w)), G.put(k, d, False{}, w),
        (H.put_same(c, k, d, False{}, w, o), H.put_good(c, k, d, False{}, w, o, g, (%Equal.sym(Maybe<&2, G.Cell>, S.get(G.cells_of(w), k), Some{G.Tray{l2, c2, False{}, cool2, warm2, t2}}, at) : {S.kindm(_, Fr.side(c), Fr.own(c)) == Some{S.Busy{}} : Maybe<&2, S.Role>}; {==}))),
        u => V.SimMoved(c, S.Busy{}, G.Moved{y, u}, G.Moved{y, G.put(k, d, False{}, w)}), gv => ({==}, ({==}, gv)))
    case Some{G.Stack{d2, f2, n2}} Some{G.Belt{+load, +low, +nap}}:
      ({==}, ({==}, g))
    case Some{G.Stack{d2, f2, n2}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      ({==}, ({==}, g))
    case Some{G.Stack{d2, f2, n2}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      ({==}, ({==}, g))
    case Some{G.Stack{d2, f2, n2}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      ({==}, ({==}, g))
    case Some{G.Stack{d2, f2, n2}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      ({==}, ({==}, g))
    case Some{G.Stack{d2, f2, n2}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      ({==}, ({==}, g))
    case Some{G.Stack{d2, f2, n2}} Some{G.Lift{+timer0, +last0, +ps0}}:
      ({==}, ({==}, g))
    case Some{G.Stack{d2, f2, n2}} Some{G.Still{}}:
      ({==}, ({==}, g))
    case Some{G.Track{+speed0, +armored0, +rot0, +front0, +aligned0}} _:
      ({==}, ({==}, g))
    case Some{G.Oven{+powered0, +late0, +gain0, +full0, +near0}} _:
      ({==}, ({==}, g))
    case Some{G.Hub{+near0}} _:
      ({==}, ({==}, g))
    case Some{G.Cross{+near0}} _:
      ({==}, ({==}, g))
    case Some{G.Span{+phase0, +powered0, +to0, +open0, +near0}} _:
      ({==}, ({==}, g))
    case Some{G.Gate{+kind0, +set0, +near0}} _:
      ({==}, ({==}, g))
    case Some{G.Lifter{+set0, +kinds0, +grain0, +unit0, +full0}} _:
      ({==}, ({==}, g))
    case Some{G.Sink{+goal0}} _:
      ({==}, ({==}, g))
    case Some{G.Fixed{}} _:
      ({==}, ({==}, g))

# A block that refuses gets no stack.
def pass_away(+k: Nat, part: Maybe<&2, G.Part>, b: Maybe<&2, G.Cell>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +s: Bool, +own: +List<Bool>, h: F.Yes(F.refuses(part, S.kindm(b, s, own), 0n))) ->
    {G.pass_to(Some{k}, part, b, last, count, warm, turn, w) == G.Moved{G.Tray{last, count, True{}, 0n, warm, turn}, w} : G.Moved}:
  match part b:
    case None{} _:
      {==}
    case Some{G.Stack{d2, f2, n2}} None{}:
      {==}
    case Some{G.Stack{+d2, +f2, +n2}} Some{G.Tray{+l2, +c2, +full2, +cool2, +warm2, +t2}}:
      Empty.absurd({G.pass_to(Some{k}, Some{G.Stack{d2, f2, n2}}, Some{G.Tray{l2, c2, full2, cool2, warm2, t2}}, last, count, warm, turn, w) == G.Moved{G.Tray{last, count, True{}, 0n, warm, turn}, w} : G.Moved}, M.clash(h))
    case Some{G.Stack{d2, f2, n2}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Stack{d2, f2, n2}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case Some{G.Stack{d2, f2, n2}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case Some{G.Stack{d2, f2, n2}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Stack{d2, f2, n2}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case Some{G.Stack{d2, f2, n2}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case Some{G.Stack{d2, f2, n2}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case Some{G.Stack{d2, f2, n2}} Some{G.Still{}}:
      {==}
    case Some{G.Track{+speed0, +armored0, +rot0, +front0, +aligned0}} _:
      {==}
    case Some{G.Oven{+powered0, +late0, +gain0, +full0, +near0}} _:
      {==}
    case Some{G.Hub{+near0}} _:
      {==}
    case Some{G.Cross{+near0}} _:
      {==}
    case Some{G.Span{+phase0, +powered0, +to0, +open0, +near0}} _:
      {==}
    case Some{G.Gate{+kind0, +set0, +near0}} _:
      {==}
    case Some{G.Lifter{+set0, +kinds0, +grain0, +unit0, +full0}} _:
      {==}
    case Some{G.Sink{+goal0}} _:
      {==}
    case Some{G.Fixed{}} _:
      {==}

def pass_at(+k: Nat, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +w: G.Work, +g: H.Good(c, w), +h: F.Yes(Fr.free(c, k)), d: Fr.Dec(Fr.in_part(c, k))) ->
    V.SimMoved(c, S.Busy{}, G.pass_to(Some{k}, List.get(&2, G.Part, Fr.parts(c), k), S.get(K.full(c, G.cells_of(w)), k), last, count, warm, turn, Fr.whole(c, w)), G.pass_to(Some{k}, List.get(&2, G.Part, Fr.parts(c), k), S.get(G.cells_of(w), k), last, count, warm, turn, w)):
  match d:
    case Inl{+e}:
      +cs = G.cells_of(w)
      %Equal.sym(Maybe<&2, G.Cell>, S.get(K.full(c, cs), k), S.get(cs, k), S.get_on(Fr.side(c), cs, Fr.own(c), Fr.others(c), k, e)) :
        V.SimMoved(c, S.Busy{}, G.pass_to(Some{k}, List.get(&2, G.Part, Fr.parts(c), k), _, last, count, warm, turn, Fr.whole(c, w)), G.pass_to(Some{k}, List.get(&2, G.Part, Fr.parts(c), k), S.get(cs, k), last, count, warm, turn, w))
      pass_near(k, List.get(&2, G.Part, Fr.parts(c), k), S.get(cs, k), last, count, warm, turn, c, w, g, e, {==})
    case Inr{+e}:
      +cs = G.cells_of(w)
      +p = List.get(&2, G.Part, Fr.parts(c), k)
      +r = Fr.ref_of(c, k, 0n, h)
      %Equal.sym(G.Moved, G.pass_to(Some{k}, p, S.get(K.full(c, cs), k), last, count, warm, turn, Fr.whole(c, w)), G.Moved{G.Tray{last, count, True{}, 0n, warm, turn}, Fr.whole(c, w)},
        pass_away(k, p, S.get(K.full(c, cs), k), last, count, warm, turn, Fr.whole(c, w), Bool.not(Fr.side(c)), Fr.own(c), K.far_whole(c, fit, cs, k, 0n, r, e))) :
        V.SimMoved(c, S.Busy{}, _, G.pass_to(Some{k}, p, S.get(cs, k), last, count, warm, turn, w))
      %Equal.sym(G.Moved, G.pass_to(Some{k}, p, S.get(cs, k), last, count, warm, turn, w), G.Moved{G.Tray{last, count, True{}, 0n, warm, turn}, w},
        pass_away(k, p, S.get(cs, k), last, count, warm, turn, w, Bool.not(Fr.side(c)), Fr.own(c), K.far_alone(c, cs, H.alone_of(c, w, g), k, 0n, r, e))) :
        V.SimMoved(c, S.Busy{}, G.Moved{G.Tray{last, count, True{}, 0n, warm, turn}, Fr.whole(c, w)}, _)
      ({==}, ({==}, g))

def pass_on_same(go: Bool, front: Maybe<&2, Nat>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +w: G.Work, +g: H.Good(c, w), h: F.Yes(Fr.freem(c, front))) ->
    V.SimMoved(c, S.Busy{}, G.pass_on(go, front, last, count, warm, turn, Fr.parts(c), Fr.whole(c, w)), G.pass_on(go, front, last, count, warm, turn, Fr.parts(c), w)):
  match go front:
    case False{} _:
      ({==}, ({==}, g))
    case True{} None{}:
      ({==}, ({==}, g))
    case True{} Some{+k}:
      pass_at(k, last, count, warm, turn, c, fit, sh, t, w, g, h, Fr.dec(Fr.in_part(c, k)))

def hauling_same(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +w: G.Work, +g: H.Good(c, w), a: F.Yes(Fr.freem(c, front)), b: F.Yes(Fr.frees(near, c))) ->
    V.SimMoved(c, S.Busy{}, G.hauling(go, dock, front, near, last, count, full, cool, warm, turn, Fr.parts(c), t, me, Fr.whole(c, w)), G.hauling(go, dock, front, near, last, count, full, cool, warm, turn, Fr.parts(c), t, me, w)):
  match go dock:
    case False{} _:
      ({==}, ({==}, g))
    case True{} B.Unloads{}:
      pour_same(count, last, count, turn, c, fit, sh, t, me, near, w, g, b)
    case True{} B.Loads{}:
      pass_on_same(Nat.is_lt(9n, count), front, last, count, warm, turn, c, fit, sh, t, w, g, a)
    case True{} B.Hauls{}:
      pass_on_same(True{}, front, last, count, warm, turn, c, fit, sh, t, w, g, a)

# ---- Any block ----

def tidy_true(+c: Fr.Frame, b: Bool, h: F.Yes(b)) -> {S.Moving{True{}} == S.Moving{b} : S.Role}:
  %Equal.sym(Bool, b, True{}, h) : {S.Moving{True{}} == S.Moving{_} : S.Role}
  {==}

def own_role(+c: Fr.Frame, d: G.Cell, +w: G.Work, +g: H.Good(c, w)) -> V.SimMoved(c, S.kind(d, Fr.side(c), Fr.own(c)), G.Moved{d, Fr.whole(c, w)}, G.Moved{d, w}):
  +dd = d
  ({==}, ({==}, g))

# What Shut says of a block with this cell, from which these items are drawn.
def ShutRole(+c: Fr.Frame, p: Maybe<&2, G.Part>, d: G.Cell, outs: +List<Nat>) -> Data:
  match p:
    case None{}:
      F.Fact()
    case Some{q}:
      F.Yes(Fr.shut_part(q, Some{S.kind(d, Fr.side(c), Fr.own(c))}, outs, c))

def member(xs: +List<Nat>, +i: Nat) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      Nat.is_eq(x, i) || member(r, i)

def is_none(it: Maybe<&2, Nat>) -> Bool:
  match it:
    case None{}:
      True{}
    case Some{i}:
      False{}

# The item drawn in a tick: one of those that can be drawn there.
def drawn_ok(it: Maybe<&2, Nat>, outs: +List<Nat>) -> Bool:
  match it outs:
    case None{} Nil{}:
      True{}
    case Some{i} Nil{}:
      False{}
    case None{} Con{x, r}:
      False{}
    case Some{i} Con{x, r}:
      member(x <> r, i)

def Drawn(it: Maybe<&2, Nat>, outs: +List<Nat>) -> Data:
  F.Yes(drawn_ok(it, outs))

def heard_one.go(+x: Nat, +i: Nat, +r: +List<Nat>, +near: +List<B.Way>, +c: Fr.Frame, d: Fr.Dec(Nat.is_eq(x, i)), a: F.Yes(Fr.heard(near, c, x)), m: F.Yes(Nat.is_eq(x, i) || member(r, i)), f: F.Yes(member(r, i)) -> F.Yes(Fr.heard(near, c, i))) -> F.Yes(Fr.heard(near, c, i)):
  match d:
    case Inl{e}:
      %A.eq_of_is_eq(x, i, e) : F.Yes(Fr.heard(near, c, _))
      a
    case Inr{e}:
      f(Fr.drop_no(Nat.is_eq(x, i), member(r, i), m, e))

def heard_one(xs: +List<Nat>, +i: Nat, +near: +List<B.Way>, +c: Fr.Frame, +h: F.Yes(Fr.all_heard(xs, near, c)), m: F.Yes(member(xs, i))) -> F.Yes(Fr.heard(near, c, i)):
  match xs:
    case Nil{}:
      Empty.absurd(F.Yes(Fr.heard(near, c, i)), M.clash(m))
    case Con{+x, +r}:
      heard_one.go(x, i, r, near, c, Fr.dec(Nat.is_eq(x, i)), M.left(Fr.heard(near, c, x), Fr.all_heard(r, near, c), h), m,
        q => heard_one(r, i, near, c, M.right(Fr.heard(near, c, x), Fr.all_heard(r, near, c), h), q))

# me is a block of the part, d its cell.
def block_same(p: Maybe<&2, G.Part>, +d: G.Cell, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +w: G.Work, +g: H.Good(c, w), +h: ShutRole(c, p, d, Nil{})) ->
    V.SimMoved(c, S.kind(d, Fr.side(c), Fr.own(c)), G.update(p, d, Fr.parts(c), t, me, Fr.whole(c, w)), G.update(p, d, Fr.parts(c), t, me, w)):
  match p d:
    case None{} _:
      own_role(c, d, w, g)
    case Some{G.Track{+speed, +armored, +rot, +front, +aligned}} G.Belt{+load, +low, +nap}:
      %Equal.sym(U32, G.limit(aligned, front, K.full(c, G.cells_of(w))), G.limit(aligned, front, G.cells_of(w)), N.limit_same(aligned, c, fit, G.cells_of(w), H.alone_of(c, w, g), front, h)) :
        V.SimMoved(c, S.Rolling{}, G.roll(load, nap, speed, _, Fr.parts(c), t, B.Lane{me, front, rot}, Fr.whole(c, w)), G.roll(load, nap, speed, G.limit(aligned, front, G.cells_of(w)), Fr.parts(c), t, B.Lane{me, front, rot}, w))
      V.roll_same(load, nap, speed, G.limit(aligned, front, G.cells_of(w)), c, fit, sh, t, me, front, rot, w, g, h)
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Craft{+k, +held, +progress, +turn}:
      V.craft_same(powered, late, gain, full, near, k, held, progress, turn, c, fit, sh, t, me, w, g, h)
    case Some{G.Hub{+near}} G.Held{+held, +from, +gate, +age, +turns}:
      V.hub_same(held, from, gate, age, turns, c, fit, sh, t, me, near, w, g, h)
    case Some{G.Cross{+near}} G.Lanes{+seen, +e, +n, +w2, +s}:
      V.cross_same(e, n, w2, s, c, fit, sh, t, me, near, w, g, h)
    case Some{G.Span{+phase, +powered, +to, +open, +near}} G.Stock{+held, +take, +turn, +buffer, +count, +had}:
      +hh = h
      span_same(to, phase, powered, open, near, held, take, turn, buffer, count, had, c, fit, sh, t, me, w, g, M.left(Fr.freew(c, to), Fr.frees(near, c), hh), M.right(Fr.freew(c, to), Fr.frees(near, c), hh))
    case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}} G.Lift{+timer, +last, +ps}:
      +hh = h
      +now = (timer + unit : U32)
      V.recast(c, S.Moving{True{}}, S.Moving{S.tidy(ps, Fr.side(c), Fr.own(c))}, G.update(Some{G.Lifter{set, kinds, grain, unit, full}}, G.Lift{timer, last, ps}, Fr.parts(c), t, me, Fr.whole(c, w)), G.update(Some{G.Lifter{set, kinds, grain, unit, full}}, G.Lift{timer, last, ps}, Fr.parts(c), t, me, w),
        tidy_true(c, S.tidy(ps, Fr.side(c), Fr.own(c)), hh), lifting_same(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(now, full), set, kinds, grain, timer, now, full, last, ps, c, fit, sh, t, me, w, g, hh))
    case Some{G.Stack{+dock, +front, +near}} G.Tray{+last, +count, +full, +cool, +warm, +turn}:
      +hh = h
      hauling_same(full && Nat.is_eq(Nat.sub(cool, 1n), 0n), dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, c, fit, sh, t, me, w, g, M.left(Fr.freem(c, front), Fr.frees(near, c), hh), M.right(Fr.freem(c, front), Fr.frees(near, c), hh))
    case Some{G.Track{speed, armored, rot, front, aligned}} G.Craft{+k0, +held0, +progress0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Track{speed, armored, rot, front, aligned}} G.Held{+held0, +from0, +gate0, +age0, +turns0}:
      ({==}, ({==}, g))
    case Some{G.Track{speed, armored, rot, front, aligned}} G.Lanes{+seen0, +e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Track{speed, armored, rot, front, aligned}} G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}:
      ({==}, ({==}, g))
    case Some{G.Track{speed, armored, rot, front, aligned}} G.Flips{+e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Track{speed, armored, rot, front, aligned}} G.Lift{+timer0, +last0, +ps0}:
      ({==}, ({==}, g))
    case Some{G.Track{speed, armored, rot, front, aligned}} G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Track{speed, armored, rot, front, aligned}} G.Still{}:
      ({==}, ({==}, g))
    case Some{G.Oven{powered, late, gain, full, near}} G.Belt{+load, +low, +nap}:
      ({==}, ({==}, g))
    case Some{G.Oven{powered, late, gain, full, near}} G.Held{+held0, +from0, +gate0, +age0, +turns0}:
      ({==}, ({==}, g))
    case Some{G.Oven{powered, late, gain, full, near}} G.Lanes{+seen0, +e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Oven{powered, late, gain, full, near}} G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}:
      ({==}, ({==}, g))
    case Some{G.Oven{powered, late, gain, full, near}} G.Flips{+e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Oven{powered, late, gain, full, near}} G.Lift{+timer0, +last0, +ps0}:
      ({==}, ({==}, g))
    case Some{G.Oven{powered, late, gain, full, near}} G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Oven{powered, late, gain, full, near}} G.Still{}:
      ({==}, ({==}, g))
    case Some{G.Hub{near}} G.Belt{+load, +low, +nap}:
      ({==}, ({==}, g))
    case Some{G.Hub{near}} G.Craft{+k0, +held0, +progress0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Hub{near}} G.Lanes{+seen0, +e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Hub{near}} G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}:
      ({==}, ({==}, g))
    case Some{G.Hub{near}} G.Flips{+e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Hub{near}} G.Lift{+timer0, +last0, +ps0}:
      ({==}, ({==}, g))
    case Some{G.Hub{near}} G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Hub{near}} G.Still{}:
      ({==}, ({==}, g))
    case Some{G.Cross{near}} G.Belt{+load, +low, +nap}:
      ({==}, ({==}, g))
    case Some{G.Cross{near}} G.Craft{+k0, +held0, +progress0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Cross{near}} G.Held{+held0, +from0, +gate0, +age0, +turns0}:
      ({==}, ({==}, g))
    case Some{G.Cross{near}} G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}:
      ({==}, ({==}, g))
    case Some{G.Cross{near}} G.Flips{+e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Cross{near}} G.Lift{+timer0, +last0, +ps0}:
      ({==}, ({==}, g))
    case Some{G.Cross{near}} G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Cross{near}} G.Still{}:
      ({==}, ({==}, g))
    case Some{G.Span{phase, powered, to, open, near}} G.Belt{+load, +low, +nap}:
      ({==}, ({==}, g))
    case Some{G.Span{phase, powered, to, open, near}} G.Craft{+k0, +held0, +progress0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Span{phase, powered, to, open, near}} G.Held{+held0, +from0, +gate0, +age0, +turns0}:
      ({==}, ({==}, g))
    case Some{G.Span{phase, powered, to, open, near}} G.Lanes{+seen0, +e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Span{phase, powered, to, open, near}} G.Flips{+e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Span{phase, powered, to, open, near}} G.Lift{+timer0, +last0, +ps0}:
      ({==}, ({==}, g))
    case Some{G.Span{phase, powered, to, open, near}} G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Span{phase, powered, to, open, near}} G.Still{}:
      ({==}, ({==}, g))
    case Some{G.Lifter{set, kinds, grain, unit, full}} G.Belt{+load, +low, +nap}:
      ({==}, ({==}, g))
    case Some{G.Lifter{set, kinds, grain, unit, full}} G.Craft{+k0, +held0, +progress0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Lifter{set, kinds, grain, unit, full}} G.Held{+held0, +from0, +gate0, +age0, +turns0}:
      ({==}, ({==}, g))
    case Some{G.Lifter{set, kinds, grain, unit, full}} G.Lanes{+seen0, +e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Lifter{set, kinds, grain, unit, full}} G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}:
      ({==}, ({==}, g))
    case Some{G.Lifter{set, kinds, grain, unit, full}} G.Flips{+e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Lifter{set, kinds, grain, unit, full}} G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Lifter{set, kinds, grain, unit, full}} G.Still{}:
      ({==}, ({==}, g))
    case Some{G.Stack{dock, front, near}} G.Belt{+load, +low, +nap}:
      ({==}, ({==}, g))
    case Some{G.Stack{dock, front, near}} G.Craft{+k0, +held0, +progress0, +turn0}:
      ({==}, ({==}, g))
    case Some{G.Stack{dock, front, near}} G.Held{+held0, +from0, +gate0, +age0, +turns0}:
      ({==}, ({==}, g))
    case Some{G.Stack{dock, front, near}} G.Lanes{+seen0, +e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Stack{dock, front, near}} G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}:
      ({==}, ({==}, g))
    case Some{G.Stack{dock, front, near}} G.Flips{+e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{G.Stack{dock, front, near}} G.Lift{+timer0, +last0, +ps0}:
      ({==}, ({==}, g))
    case Some{G.Stack{dock, front, near}} G.Still{}:
      ({==}, ({==}, g))
    case Some{G.Gate{kind, set, near}} _:
      own_role(c, d, w, g)
    case Some{G.Sink{goal}} _:
      own_role(c, d, w, g)
    case Some{G.Fixed{}} _:
      own_role(c, d, w, g)

def update_same(it: Maybe<&2, Nat>, +outs: +List<Nat>, +p: Maybe<&2, G.Part>, +d: G.Cell, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick, +me: Nat, +w: G.Work, +g: H.Good(c, w), +h: ShutRole(c, p, d, outs), fair: Drawn(it, outs)) ->
    V.SimMoved(c, S.kind(d, Fr.side(c), Fr.own(c)), X.update(it, p, d, Fr.parts(c), t, me, Fr.whole(c, w)), X.update(it, p, d, Fr.parts(c), t, me, w)):
  match it outs p d:
    case None{} Nil{} _ _:
      block_same(p, d, c, fit, sh, t, me, w, g, h)
    case None{} Con{x, r} _ _:
      Empty.absurd(V.SimMoved(c, S.kind(d, Fr.side(c), Fr.own(c)), G.update(p, d, Fr.parts(c), t, me, Fr.whole(c, w)), G.update(p, d, Fr.parts(c), t, me, w)), M.clash(fair))
    case Some{+i} Nil{} _ _:
      Empty.absurd(V.SimMoved(c, S.kind(d, Fr.side(c), Fr.own(c)), X.update(Some{i}, p, d, Fr.parts(c), t, me, Fr.whole(c, w)), X.update(Some{i}, p, d, Fr.parts(c), t, me, w)), M.clash(fair))
    case Some{+i} Con{+x, +r} None{} _:
      own_role(c, d, w, g)
    case Some{+i} Con{+x, +r} Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Craft{+k, +held, +progress, +turn}:
      +hh = h
      V.brew_same(powered, late, gain, full, near, i, k, held, progress, turn, c, fit, sh, t, me, w, g,
        heard_one(x <> r, i, near, c, M.left(Fr.all_heard(x <> r, near, c), Fr.spare_heard(G.needs_of(k), 0n, near, c), hh), fair), M.right(Fr.all_heard(x <> r, near, c), Fr.spare_heard(G.needs_of(k), 0n, near, c), hh))
    case Some{i} Con{x, r} Some{G.Oven{powered, late, gain, full, near}} G.Belt{+load, +low, +nap}:
      ({==}, ({==}, g))
    case Some{i} Con{x, r} Some{G.Oven{powered, late, gain, full, near}} G.Held{+held0, +from0, +gate0, +age0, +turns0}:
      ({==}, ({==}, g))
    case Some{i} Con{x, r} Some{G.Oven{powered, late, gain, full, near}} G.Lanes{+seen0, +e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{i} Con{x, r} Some{G.Oven{powered, late, gain, full, near}} G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}:
      ({==}, ({==}, g))
    case Some{i} Con{x, r} Some{G.Oven{powered, late, gain, full, near}} G.Flips{+e0, +n0, +w0, +s0}:
      ({==}, ({==}, g))
    case Some{i} Con{x, r} Some{G.Oven{powered, late, gain, full, near}} G.Lift{+timer0, +last0, +ps0}:
      ({==}, ({==}, g))
    case Some{i} Con{x, r} Some{G.Oven{powered, late, gain, full, near}} G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}:
      ({==}, ({==}, g))
    case Some{i} Con{x, r} Some{G.Oven{powered, late, gain, full, near}} G.Still{}:
      ({==}, ({==}, g))
    case Some{i} Con{x, r} Some{G.Track{+speed0, +armored0, +rot0, +front0, +aligned0}} _:
      own_role(c, d, w, g)
    case Some{i} Con{x, r} Some{G.Hub{+near0}} _:
      own_role(c, d, w, g)
    case Some{i} Con{x, r} Some{G.Cross{+near0}} _:
      own_role(c, d, w, g)
    case Some{i} Con{x, r} Some{G.Span{+phase0, +powered0, +to0, +open0, +near0}} _:
      own_role(c, d, w, g)
    case Some{i} Con{x, r} Some{G.Gate{+kind0, +set0, +near0}} _:
      own_role(c, d, w, g)
    case Some{i} Con{x, r} Some{G.Lifter{+set0, +kinds0, +grain0, +unit0, +full0}} _:
      own_role(c, d, w, g)
    case Some{i} Con{x, r} Some{G.Stack{+dock0, +front0, +near0}} _:
      own_role(c, d, w, g)
    case Some{i} Con{x, r} Some{G.Sink{+goal0}} _:
      own_role(c, d, w, g)
    case Some{i} Con{x, r} Some{G.Fixed{}} _:
      own_role(c, d, w, g)
