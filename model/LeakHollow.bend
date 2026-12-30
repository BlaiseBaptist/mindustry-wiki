# A block that isn't a smelter never becomes one, whatever is visited.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakPair.bend as P
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def hollow(c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case Some{B.Smelt{a, b, m, p, t}}:
      False{}
    case o:
      True{}

def kept(r: B.Moved) -> Bool:
  match r:
    case B.Moved{c, w}:
      hollow(Some{c})

def one_go(got: Maybe<&2, B.Work>, +a: M.Item, +p: U32, w: B.Work) -> Yes(kept(B.one.go(got, a, p, w))):
  match got:
    case None{}:
      {==}
    case Some{v}:
      {==}

def two_go(got: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, w: B.Work) -> Yes(kept(B.two.go(got, a, p, b, q, speed, lim, parts, t, ln, w))):
  match got:
    case None{}:
      {==}
    case Some{+v}:
      one_go(B.leave(M.lead(q, speed, lim), parts, t, ln, b, v), b, M.lead(q, speed, lim), v)

def three_go(got: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, w: B.Work) -> Yes(kept(B.three.go(got, a, p, b, q, c, r, speed, lim, parts, t, ln, w))):
  match got:
    case None{}:
      {==}
    case Some{+v}:
      two_go(B.leave(M.lead(q, speed, lim), parts, t, ln, b, v), b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v)

def rolled(load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> Yes(kept(B.roll(load, nap, speed, lim, parts, t, ln, w))):
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a, +p}:
      one_go(B.leave(M.lead(p, speed, lim), parts, t, ln, a, w), a, M.lead(p, speed, lim), w)
    case M.Two{+a, +p, +b, +q}:
      two_go(B.leave(M.lead(p, speed, lim), parts, t, ln, a, w), a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      three_go(B.leave(M.lead(p, speed, lim), parts, t, ln, a, w), a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w)

def sent_hub(go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +s: Nat, +c: Nat, +i: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) ->
    Yes(kept(B.hub_send(go, parts, t, me, item, from, gate, age, s, c, i, k, to, dir, w))):
  match go item:
    case False{} item:
      {==}
    case True{} M.Sand{}:
      {==}
    case True{} M.Coal{}:
      {==}
    case True{} M.Silicon{}:
      {==}

def went_hub(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +s: Nat, +c: Nat, +i: Nat, +w: B.Work) ->
    Yes(kept(B.hub_go(got, parts, t, me, item, from, gate, age, s, c, i, w))):
  match got:
    case None{}:
      {==}
    case Some{B.Found{+k, +to, +dir, it}}:
      sent_hub(Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), parts, t, me, item, from, gate, age, s, c, i, k, to, dir, w)

def hubbed(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +s: Nat, +c: Nat, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    Yes(kept(B.hub(held, from, gate, age, s, c, i, parts, t, me, near, w))):
  match held:
    case None{}:
      {==}
    case Some{+x}:
      went_hub(B.scan(near, B.cycle(x, s, c, i), parts, B.cells_of(w), B.plain(me), B.only(x, B.skip_if(gate, from))), parts, t, me, x, from, gate, Nat.min(8n, 1n+age), s, c, i, w)

def crossed_s(ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick) -> Yes(kept(B.cross_s(ps, e, n, w, t))):
  match ps:
    case B.Passed{s, v}:
      {==}

def crossed_w(ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> Yes(kept(B.cross_w(ps, e, n, s, parts, t, me, near))):
  match ps:
    case B.Passed{+w, +v}:
      crossed_s(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v), e, n, w, t)

def crossed_n(ps: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> Yes(kept(B.cross_n(ps, e, w, s, parts, t, me, near))):
  match ps:
    case B.Passed{+n, +v}:
      crossed_w(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v), e, n, s, parts, t, me, near)

def crossed_e(ps: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> Yes(kept(B.cross_e(ps, n, w, s, parts, t, me, near))):
  match ps:
    case B.Passed{+e, +v}:
      crossed_n(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v), e, w, s, parts, t, me, near)

def lessened(item: M.Item, +s: Nat, +c: Nat, +i: Nat, +take: M.Item, +turn: Nat, +buf: +List<B.Parcel>, +count: Nat) -> Yes(hollow(Some{B.stock_less(item, s, c, i, take, turn, buf, count)})):
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def added(item: M.Item, +s: Nat, +c: Nat, +i: Nat, +take: M.Item, +turn: Nat, +buf: +List<B.Parcel>, +count: Nat, +had: Bool) -> Yes(hollow(Some{B.stock_add(item, s, c, i, take, turn, buf, count, had)})):
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def out(got: Maybe<&2, B.Sent>, +s: Nat, +c: Nat, +i: Nat, +take: M.Item, +turn: Nat, +buf: +List<B.Parcel>, +count: Nat, +w: B.Work) -> Yes(kept(B.out_go(got, s, c, i, take, turn, buf, count, w))):
  match got:
    case None{}:
      {==}
    case Some{B.Sent{+k, +item, +v}}:
      lessened(item, s, c, i, take, k, buf, count)

def bridge_end(ps: B.Passed, +s: Nat, +c: Nat, +i: Nat, +take: M.Item, +turn: Nat) -> Yes(kept(B.bridge_done(ps, s, c, i, take, turn))):
  match ps:
    case B.Passed{r, v}:
      {==}

def bridged(tk: B.Taken, +buf: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> Yes(kept(B.bridge(tk, buf, turn, parts, t, me, to, dir, w))):
  match tk:
    case B.Taken{+item, +s, +c, +i, +take}:
      bridge_end(B.bridge_out(B.beat_of(t), B.pushed(item, buf), parts, t, me, to, dir, w), s, c, i, take, turn)

def phase_end(got: Maybe<&2, B.Work>, +x: M.Item, +s: Nat, +c: Nat, +i: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work) -> Yes(kept(B.phase_back(got, x, s, c, i, take, turn, count, w))):
  match got:
    case None{}:
      added(x, s, c, i, take, turn, Nil{}, count, True{})
    case Some{v}:
      {==}

def phased(tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> Yes(kept(B.phase_sent(tk, count, turn, parts, t, me, to, dir, w))):
  match tk:
    case B.Taken{None{}, +s, +c, +i, +take}:
      {==}
    case B.Taken{Some{+x}, +s, +c, +i, +take}:
      phase_end(B.give(parts, t, Some{to}, dir, B.linked(me), x, w), x, s, c, i, take, turn, count, w)

def phase_do(now: Bool, +count: Nat, +take: M.Item, +s: Nat, +c: Nat, +i: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> Yes(kept(B.phase_go(now, count, take, s, c, i, turn, parts, t, me, to, dir, w))):
  match now:
    case False{}:
      {==}
    case True{}:
      phased(B.take3(take, s, c, i), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w)

def spanned(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +s: Nat, +c: Nat, +i: Nat, +take: M.Item, +turn: Nat, +buf: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) ->
    Yes(kept(B.span(to, phase, powered, open, near, s, c, i, take, turn, buf, count, had, parts, t, me, w))):
  match to phase:
    case None{} phase:
      out(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(s), B.has(c), B.has(i), open, None{}}), parts, t, B.plain(me), w), s, c, i, take, turn, buf, count, w)
    case Some{B.Way{+k, +d}} False{}:
      bridged(B.room_take(Nat.is_lt(B.qlen(buf), 14n), take, s, c, i), B.older(buf, 74n), turn, parts, t, me, k, d, w)
    case Some{B.Way{+k, +d}} True{}:
      phase_do(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))), Nat.add(count, M.ones(B.warm_of(t) && (powered && had))), take, s, c, i, turn, parts, t, me, k, d, w)

def tray_end(done: Bool, +k: Nat, +v: B.Work, more: Nat -> B.Work -> B.Moved, h: @k:Nat -> @v:B.Work -> Yes(kept(more(k, v)))) -> Yes(kept(B.tray_done(done, k, v, more))):
  match done:
    case True{}:
      {==}
    case False{}:
      h(k, v)

def poured(got: Maybe<&2, B.Sent>, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, more: Nat -> B.Work -> B.Moved, h: @k:Nat -> @v:B.Work -> Yes(kept(more(k, v)))) -> Yes(kept(B.poured(got, last, count, turn, w, more))):
  match got:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      tray_end(Nat.is_eq(count, 1n), k, v, more, h)

def pouring(fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work) -> Yes(kept(B.pour_out(fuel, last, count, turn, parts, t, i, near, w))):
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      poured(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), last, count, turn, w, k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v), k => v => pouring(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))

def passed_tray(+k: Nat, cell: Maybe<&2, B.Cell>, +d2: B.Dock, +f2: Maybe<&2, Nat>, +n2: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work) -> Yes(kept(B.pass_to(Some{k}, Some{B.Stack{d2, f2, n2}}, cell, last, count, warm, turn, w))):
  match cell:
    case None{}:
      {==}
    case Some{B.Belt{a0, a1, a2}}:
      {==}
    case Some{B.Smelt{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case Some{B.Lift{a0, a1, a2}}:
      {==}
    case Some{B.Tray{l2, c2, True{}, cool2, warm2, t2}}:
      {==}
    case Some{B.Tray{l2, c2, False{}, cool2, warm2, t2}}:
      {==}
    case Some{B.Still{}}:
      {==}

def passed_to(front: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work) -> Yes(kept(B.pass_to(front, part, cell, last, count, warm, turn, w))):
  match front part:
    case None{} part:
      {==}
    case Some{k} None{}:
      {==}
    case Some{k} Some{B.Track{b0, b1, b2, b3, b4}}:
      {==}
    case Some{k} Some{B.Oven{b0, b1, b2, b3}}:
      {==}
    case Some{k} Some{B.Hub{b0}}:
      {==}
    case Some{k} Some{B.Cross{b0}}:
      {==}
    case Some{k} Some{B.Span{b0, b1, b2, b3, b4}}:
      {==}
    case Some{k} Some{B.Gate{b0, b1, b2}}:
      {==}
    case Some{k} Some{B.Lifter{b0, b1, b2}}:
      {==}
    case Some{k} Some{B.Sink{}}:
      {==}
    case Some{k} Some{B.Fixed{}}:
      {==}
    case Some{+k} Some{B.Stack{d2, f2, n2}}:
      passed_tray(k, cell, d2, f2, n2, last, count, warm, turn, w)

def pass_went(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work) -> Yes(kept(B.pass_on(go, front, last, count, warm, turn, parts, w))):
  match go:
    case False{}:
      {==}
    case True{}:
      passed_to(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w)

def hauled(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) ->
    Yes(kept(B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w))):
  match go dock:
    case False{} dock:
      {==}
    case True{} B.Unloads{}:
      pouring(count, last, count, turn, parts, t, i, near, w)
    case True{} B.Loads{}:
      pass_went(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w)
    case True{} B.Hauls{}:
      pass_went(True{}, front, last, count, warm, turn, parts, w)

def lift_hollow(c: B.Cell, +h: Yes(V.lifts(Some{c}))) -> Yes(hollow(Some{c})):
  match c:
    case B.Belt{a0, a1, a2}:
      {==}
    case B.Smelt{a0, a1, a2, a3, a4}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case B.Held{a0, a1, a2, a3, a4, a5, a6}:
      {==}
    case B.Lanes{a0, a1, a2, a3, a4}:
      {==}
    case B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}:
      {==}
    case B.Flips{a0, a1, a2, a3}:
      {==}
    case B.Lift{a0, a1, a2}:
      {==}
    case B.Tray{a0, a1, a2, a3, a4, a5}:
      {==}
    case B.Still{}:
      {==}

def lift_kept(r: B.Moved, +h: Yes(V.lifts(Some{V.cell_of(r)}))) -> Yes(kept(r)):
  match r:
    case B.Moved{c, w}:
      lift_hollow(c, h)

# One visit, of the block itself.
def updated(part: Maybe<&2, B.Part>, c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h: Yes(hollow(Some{c}))) -> Yes(kept(B.update(part, c, parts, t, i, w))):
  match part c:
    case None{} c:
      h
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}} B.Belt{+a0, +a1, +a2}:
      rolled(a0, a2, b0, B.limit(b4, b3, B.cells_of(w)), parts, t, B.Lane{i, b3, b2}, w)
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}} B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      Empty.absurd(Yes(kept(B.update(Some{B.Track{b0, b1, b2, b3, b4}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w))), M.clash(h))
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}} B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      {==}
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}} B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}} B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      {==}
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}} B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}} B.Lift{+a0, +a1, +a2}:
      {==}
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}} B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      {==}
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}} B.Still{}:
      {==}
    case Some{B.Oven{+b0, +b1, +b2, +b3}} B.Belt{+a0, +a1, +a2}:
      {==}
    case Some{B.Oven{+b0, +b1, +b2, +b3}} B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      Empty.absurd(Yes(kept(B.update(Some{B.Oven{b0, b1, b2, b3}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w))), M.clash(h))
    case Some{B.Oven{+b0, +b1, +b2, +b3}} B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      {==}
    case Some{B.Oven{+b0, +b1, +b2, +b3}} B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case Some{B.Oven{+b0, +b1, +b2, +b3}} B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      {==}
    case Some{B.Oven{+b0, +b1, +b2, +b3}} B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case Some{B.Oven{+b0, +b1, +b2, +b3}} B.Lift{+a0, +a1, +a2}:
      {==}
    case Some{B.Oven{+b0, +b1, +b2, +b3}} B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      {==}
    case Some{B.Oven{+b0, +b1, +b2, +b3}} B.Still{}:
      {==}
    case Some{B.Hub{+b0}} B.Belt{+a0, +a1, +a2}:
      {==}
    case Some{B.Hub{+b0}} B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      Empty.absurd(Yes(kept(B.update(Some{B.Hub{b0}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w))), M.clash(h))
    case Some{B.Hub{+b0}} B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      hubbed(a0, a1, a2, a3, a4, a5, a6, parts, t, i, b0, w)
    case Some{B.Hub{+b0}} B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case Some{B.Hub{+b0}} B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      {==}
    case Some{B.Hub{+b0}} B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case Some{B.Hub{+b0}} B.Lift{+a0, +a1, +a2}:
      {==}
    case Some{B.Hub{+b0}} B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      {==}
    case Some{B.Hub{+b0}} B.Still{}:
      {==}
    case Some{B.Cross{+b0}} B.Belt{+a0, +a1, +a2}:
      {==}
    case Some{B.Cross{+b0}} B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      Empty.absurd(Yes(kept(B.update(Some{B.Cross{b0}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w))), M.clash(h))
    case Some{B.Cross{+b0}} B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      {==}
    case Some{B.Cross{+b0}} B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      crossed_e(B.lane(a1, 26n, parts, t, B.pick4(b0, Game.East{}), Game.East{}, B.plain(i), w), a2, a3, a4, parts, t, i, b0)
    case Some{B.Cross{+b0}} B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      {==}
    case Some{B.Cross{+b0}} B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case Some{B.Cross{+b0}} B.Lift{+a0, +a1, +a2}:
      {==}
    case Some{B.Cross{+b0}} B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      {==}
    case Some{B.Cross{+b0}} B.Still{}:
      {==}
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}} B.Belt{+a0, +a1, +a2}:
      {==}
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}} B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      Empty.absurd(Yes(kept(B.update(Some{B.Span{b0, b1, b2, b3, b4}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w))), M.clash(h))
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}} B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      {==}
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}} B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}} B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      spanned(b2, b0, b1, b3, b4, a0, a1, a2, a3, a4, a5, a6, a7, parts, t, i, w)
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}} B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}} B.Lift{+a0, +a1, +a2}:
      {==}
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}} B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      {==}
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}} B.Still{}:
      {==}
    case Some{B.Gate{+b0, +b1, +b2}} B.Belt{+a0, +a1, +a2}:
      {==}
    case Some{B.Gate{+b0, +b1, +b2}} B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      Empty.absurd(Yes(kept(B.update(Some{B.Gate{b0, b1, b2}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w))), M.clash(h))
    case Some{B.Gate{+b0, +b1, +b2}} B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      {==}
    case Some{B.Gate{+b0, +b1, +b2}} B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case Some{B.Gate{+b0, +b1, +b2}} B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      {==}
    case Some{B.Gate{+b0, +b1, +b2}} B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case Some{B.Gate{+b0, +b1, +b2}} B.Lift{+a0, +a1, +a2}:
      {==}
    case Some{B.Gate{+b0, +b1, +b2}} B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      {==}
    case Some{B.Gate{+b0, +b1, +b2}} B.Still{}:
      {==}
    case Some{B.Lifter{+b0, +b1, +b2}} B.Belt{+a0, +a1, +a2}:
      {==}
    case Some{B.Lifter{+b0, +b1, +b2}} B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      Empty.absurd(Yes(kept(B.update(Some{B.Lifter{b0, b1, b2}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w))), M.clash(h))
    case Some{B.Lifter{+b0, +b1, +b2}} B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      {==}
    case Some{B.Lifter{+b0, +b1, +b2}} B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case Some{B.Lifter{+b0, +b1, +b2}} B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      {==}
    case Some{B.Lifter{+b0, +b1, +b2}} B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case Some{B.Lifter{+b0, +b1, +b2}} B.Lift{+a0, +a1, +a2}:
      lift_kept(B.update(Some{B.Lifter{b0, b1, b2}}, B.Lift{a0, a1, a2}, parts, t, i, w), L.lifting_lift(Nat.is_lt(List.length(&2, B.Partner, a2), 2n), U32.is_lt((a0 + b1 : U32), b2), b0, a0, (a0 + b1 : U32), b2, a1, a2, parts, t, i, w))
    case Some{B.Lifter{+b0, +b1, +b2}} B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      {==}
    case Some{B.Lifter{+b0, +b1, +b2}} B.Still{}:
      {==}
    case Some{B.Stack{+b0, +b1, +b2}} B.Belt{+a0, +a1, +a2}:
      {==}
    case Some{B.Stack{+b0, +b1, +b2}} B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      Empty.absurd(Yes(kept(B.update(Some{B.Stack{b0, b1, b2}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w))), M.clash(h))
    case Some{B.Stack{+b0, +b1, +b2}} B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      {==}
    case Some{B.Stack{+b0, +b1, +b2}} B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case Some{B.Stack{+b0, +b1, +b2}} B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      {==}
    case Some{B.Stack{+b0, +b1, +b2}} B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case Some{B.Stack{+b0, +b1, +b2}} B.Lift{+a0, +a1, +a2}:
      {==}
    case Some{B.Stack{+b0, +b1, +b2}} B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      hauled(a2 && Nat.is_eq(Nat.sub(a3, 1n), 0n), b0, b1, b2, a0, a1, a2, Nat.sub(a3, 1n), Nat.sub(a4, 1n), a5, parts, t, i, w)
    case Some{B.Stack{+b0, +b1, +b2}} B.Still{}:
      {==}
    case Some{B.Sink{}} B.Belt{+a0, +a1, +a2}:
      {==}
    case Some{B.Sink{}} B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      Empty.absurd(Yes(kept(B.update(Some{B.Sink{}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w))), M.clash(h))
    case Some{B.Sink{}} B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      {==}
    case Some{B.Sink{}} B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case Some{B.Sink{}} B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      {==}
    case Some{B.Sink{}} B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case Some{B.Sink{}} B.Lift{+a0, +a1, +a2}:
      {==}
    case Some{B.Sink{}} B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      {==}
    case Some{B.Sink{}} B.Still{}:
      {==}
    case Some{B.Fixed{}} B.Belt{+a0, +a1, +a2}:
      {==}
    case Some{B.Fixed{}} B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      Empty.absurd(Yes(kept(B.update(Some{B.Fixed{}}, B.Smelt{a0, a1, a2, a3, a4}, parts, t, i, w))), M.clash(h))
    case Some{B.Fixed{}} B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      {==}
    case Some{B.Fixed{}} B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case Some{B.Fixed{}} B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      {==}
    case Some{B.Fixed{}} B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case Some{B.Fixed{}} B.Lift{+a0, +a1, +a2}:
      {==}
    case Some{B.Fixed{}} B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      {==}
    case Some{B.Fixed{}} B.Still{}:
      {==}

def cell_kept(r: B.Moved, +h: Yes(kept(r))) -> Yes(hollow(Some{V.cell_of(r)})):
  match r:
    case B.Moved{c, w}:
      h

def still_none(a: Maybe<&2, B.Cell>, +c: Nat, +s: Nat, +m: Nat, +p: U32, +h: Yes(hollow(a)), f: V.Thinner(V.core(a), Some{V.Core{c, s, m, p}})) -> Yes(False{}):
  match a:
    case None{}:
      Empty.absurd(Yes(False{}), f)
    case Some{B.Belt{+a0, +a1, +a2}}:
      Empty.absurd(Yes(False{}), f)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      h
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      Empty.absurd(Yes(False{}), f)
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Yes(False{}), f)
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      Empty.absurd(Yes(False{}), f)
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      Empty.absurd(Yes(False{}), f)
    case Some{B.Lift{+a0, +a1, +a2}}:
      Empty.absurd(Yes(False{}), f)
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Yes(False{}), f)
    case Some{B.Still{}}:
      Empty.absurd(Yes(False{}), f)

def core_hollow(a: Maybe<&2, B.Cell>, b: Maybe<&2, B.Cell>, +h: Yes(hollow(a)), f: V.Thinner(V.core(a), V.core(b))) -> Yes(hollow(b)):
  match b:
    case None{}:
      {==}
    case Some{B.Belt{+a0, +a1, +a2}}:
      {==}
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      still_none(a, a0, a1, a2, a3, h, f)
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      {==}
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      {==}
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      {==}
    case Some{B.Lift{+a0, +a1, +a2}}:
      {==}
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      {==}
    case Some{B.Still{}}:
      {==}

def dropped_hollow(+x: Nat, +w: B.Work, +v: B.Work, +h: Yes(hollow(V.cell(B.cells_of(w), x))), o: S.OtherD(x, w, v)) -> Yes(hollow(V.cell(B.cells_of(v), x))):
  (d, p) = o
  (f, r) = d
  core_hollow(V.cell(B.cells_of(w), x), V.cell(B.cells_of(v), x), h, f)

def set_hollow(cs: +List<B.Cell>, a: Nat, +c: B.Cell, +h: Yes(hollow(Some{c}))) -> Yes(hollow(V.cell(List.set(&2, B.Cell, cs, a, c), a))):
  match cs a:
    case Nil{} a:
      {==}
    case Con{d, r} 0n:
      h
    case Con{+d, +r} 1n+b:
      set_hollow(r, b, c, h)

def requeued(gone: Bool, +c: B.Cell, +a: Nat, w: B.Work, +h: Yes(hollow(Some{c}))) -> Yes(hollow(V.cell(B.cells_of(B.requeue(gone, c, a, w)), a))):
  match gone w:
    case True{} B.Work{+cells, done, todo, sold, wrong, lost}:
      set_hollow(cells, a, c, h)
    case False{} B.Work{+cells, done, todo, sold, wrong, lost}:
      set_hollow(cells, a, c, h)

def settled(+a: Nat, r: B.Moved, +h: Yes(hollow(Some{V.cell_of(r)}))) -> Yes(hollow(V.cell(B.cells_of(B.settle(a, r)), a))):
  match r:
    case B.Moved{+c, +w}:
      requeued(B.cell_asleep(c), c, a, w, h)

# Any visit.
def self_visit(c: Maybe<&2, B.Cell>, +p: Maybe<&2, B.Part>, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work, +ec: {V.cell(B.cells_of(w), a) == c : Maybe<&2, B.Cell>}, +h: Yes(hollow(c))) -> Yes(hollow(V.cell(B.cells_of(B.visit(c, p, parts, t, a, w)), a))):
  match c:
    case None{}:
      match w:
        case B.Work{cells, done, todo, sold, wrong, lost}:
          %Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), None{}, ec) : Yes(hollow(_))
          {==}
    case Some{+d}:
      +w2 = w
      +r = {B.update(p, d, parts, t, a, w2) : B.Moved}
      settled(a, r, cell_kept(r, updated(p, d, parts, t, a, w2, h)))

def hollow_step(q: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +x: Nat, +e: {Nat.is_eq(a, x) == q : Bool}, +h: Yes(hollow(V.cell(cells, x)))) -> Yes(hollow(V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), x))):
  match q:
    case True{}:
      +n = {M.nat_sound(a, x, e) : {a == x : Nat}}
      %n : Yes(hollow(V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), _)))
      self_visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), a, parts, t, B.Work{cells, done, rest, sold, wrong, lost}, {==}, (%Equal.sym(Nat, a, x, n) : Yes(hollow(V.cell(cells, _)))
        h))
    case False{}:
      dropped_hollow(x, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), h, S.visit_drop(V.cell(cells, a), List.get(&2, B.Part, parts, a), x, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}, e))
