import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastFrame.bend as W
import ./LastLead.bend as V
import ./Machine.bend as M
import ./Timing.bend as T

# Before the first silicon: a smelter on Nominal timing crafts at its 40th update, so in the first 39
# ticks no block holds silicon and none is handed over. All marks of Handover are set to "coal and sand
# only"; every update keeps them, whatever the print, the luck and the order.

# ---- Marks ----

def rawk() -> H.Kinds:
  H.Kinds{True{}, True{}, False{}, True{}}

def rawm() -> H.Mark:
  H.Mark{rawk(), rawk(), rawk(), rawk()}

def raws(ps: +List<B.Part>) -> +List<H.Mark>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      rawm() <> raws(r)

def some_part(p: Maybe<&2, B.Part>) -> Maybe<&2, H.Mark>:
  match p:
    case None{}:
      None{}
    case Some{x}:
      Some{rawm()}

def raws_get(ps: +List<B.Part>, k: Nat) -> {List.get(&2, H.Mark, raws(ps), k) == some_part(List.get(&2, B.Part, ps, k)) : Maybe<&2, H.Mark>}:
  match ps k:
    case Nil{} k:
      {==}
    case Con{p, r} 0n:
      {==}
    case Con{p, +r} 1n+k:
      raws_get(r, k)

def raws_at(+ps: +List<B.Part>, to: Maybe<&2, Nat>) -> {H.mark_at(raws(ps), to) == some_part(B.part_at(ps, to)) : Maybe<&2, H.Mark>}:
  match to:
    case None{}:
      {==}
    case Some{+k}:
      raws_get(ps, k)

def slot_raw(d: Game.Rot) -> {H.slot(rawm(), d) == rawk() : H.Kinds}:
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def raw_land(item: M.Item, +c: Nat, +h: M.Yes(H.raw(item))) -> M.Yes(H.land(rawk(), item, c)):
  match item:
    case M.Coal{}:
      A.zero_le(c)
    case M.Sand{}:
      A.zero_le(c)
    case M.Silicon{}:
      H.no_yes(M.Yes(H.land(rawk(), M.Silicon{}, c)), h)

def raw_lands(+lane: Game.Rot, +item: M.Item, +c: Nat, +h: M.Yes(H.raw(item))) -> M.Yes(H.lands(Some{rawm()}, lane, item, c)):
  %Equal.sym(H.Kinds, H.slot(rawm(), lane), rawk(), slot_raw(lane)) : M.Yes(H.land(_, item, c))
  raw_land(item, c, h)

def or_true(b: Bool) -> M.Yes(b || True{}):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def ways_true(kind: B.Valve, s: Bool, +a: Bool, +b: Bool, +c: Bool, +ha: M.Yes(a), +hb: M.Yes(b), +hc: M.Yes(c)) -> M.Yes(H.gate_ways(kind, s, a, b, c)):
  match kind s:
    case B.Over{} s:
      M.joined(a, b && c, ha, M.joined(b, c, hb, hc))
    case B.Under{} s:
      M.joined(a, b && c, ha, M.joined(b, c, hb, hc))
    case B.Sort{} True{}:
      ha
    case B.Sort{} False{}:
      M.joined(b, c, hb, hc)
    case B.Invert{} True{}:
      ha
    case B.Invert{} False{}:
      M.joined(b, c, hb, hc)

# Handed coal or sand, whatever takes it is marked for it.
def last_lands(+o: B.Part, +parts: +List<B.Part>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +h: M.Yes(H.raw(item)), +ep: {Some{o} == B.part_at(parts, to) : Maybe<&2, B.Part>}) ->
    M.Yes(Bool.not(H.admits(Some{o}, dir, f, item)) || H.lands(H.mark_at(raws(parts), to), H.lane_of(Some{o}, dir), item, c)):
  %Equal.sym(Maybe<&2, H.Mark>, H.mark_at(raws(parts), to), some_part(B.part_at(parts, to)), raws_at(parts, to)) :
    M.Yes(Bool.not(H.admits(Some{o}, dir, f, item)) || H.lands(_, H.lane_of(Some{o}, dir), item, c))
  %ep : M.Yes(Bool.not(H.admits(Some{o}, dir, f, item)) || H.lands(some_part(_), H.lane_of(Some{o}, dir), item, c))
  W.or_right(Bool.not(H.admits(Some{o}, dir, f, item)), H.lands(Some{rawm()}, H.lane_of(Some{o}, dir), item, c), raw_lands(H.lane_of(Some{o}, dir), item, c, h))

def sink_lands(+parts: +List<B.Part>, +to: Maybe<&2, Nat>, +item: M.Item, +c: Nat, +h: M.Yes(H.raw(item)), +ep: {Some{B.Sink{}} == B.part_at(parts, to) : Maybe<&2, B.Part>}) ->
    M.Yes((H.raw(item) || Nat.is_le(1n, c)) && H.lands(H.mark_at(raws(parts), to), Game.East{}, item, c)):
  %Equal.sym(Maybe<&2, H.Mark>, H.mark_at(raws(parts), to), some_part(B.part_at(parts, to)), raws_at(parts, to)) :
    M.Yes((H.raw(item) || Nat.is_le(1n, c)) && H.lands(_, Game.East{}, item, c))
  %ep : M.Yes((H.raw(item) || Nat.is_le(1n, c)) && H.lands(some_part(_), Game.East{}, item, c))
  M.joined(H.raw(item) || Nat.is_le(1n, c), H.lands(Some{rawm()}, Game.East{}, item, c), W.or_left(H.raw(item), Nat.is_le(1n, c), h), raw_lands(Game.East{}, item, c, h))

def spill_raw(fuel: Nat, +parts: +List<B.Part>, +to: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +h: M.Yes(H.raw(item)),
  +ep: {part == B.part_at(parts, to) : Maybe<&2, B.Part>}) -> M.Yes(H.spill(fuel, parts, raws(parts), to, part, dir, f, item, c)):
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      match part:
        case None{}:
          {==}
        case Some{B.Gate{+kind, +set, +near}}:
          +way = {B.onward(to, kind, f) : B.From}
          ways_true(kind, B.straight(kind, set, item),
            H.spill(p, parts, raws(parts), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), dir, way, item, c),
            H.spill(p, parts, raws(parts), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.right(dir), way, item, c),
            H.spill(p, parts, raws(parts), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.left(dir), way, item, c),
            spill_raw(p, parts, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), dir, way, item, c, h, {==}),
            spill_raw(p, parts, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.right(dir), way, item, c, h, {==}),
            spill_raw(p, parts, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.left(dir), way, item, c, h, {==}))
        case Some{B.Sink{}}:
          sink_lands(parts, to, item, c, h, ep)
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          last_lands(B.Track{q0, q1, q2, q3, q4}, parts, to, dir, f, item, c, h, ep)
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          last_lands(B.Oven{q0, q1, q2, q3}, parts, to, dir, f, item, c, h, ep)
        case Some{B.Hub{+q0}}:
          last_lands(B.Hub{q0}, parts, to, dir, f, item, c, h, ep)
        case Some{B.Cross{+q0}}:
          last_lands(B.Cross{q0}, parts, to, dir, f, item, c, h, ep)
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          last_lands(B.Span{q0, q1, q2, q3, q4}, parts, to, dir, f, item, c, h, ep)
        case Some{B.Lifter{+q0, +q1, +q2}}:
          last_lands(B.Lifter{q0, q1, q2}, parts, to, dir, f, item, c, h, ep)
        case Some{B.Stack{+q0, +q1, +q2}}:
          last_lands(B.Stack{q0, q1, q2}, parts, to, dir, f, item, c, h, ep)
        case Some{B.Fixed{}}:
          last_lands(B.Fixed{}, parts, to, dir, f, item, c, h, ep)

def flow_raw(+parts: +List<B.Part>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From) -> M.Yes(H.flow(parts, raws(parts), rawk(), to, dir, f)):
  M.joined(H.flow1(parts, raws(parts), rawk(), to, dir, f, M.Coal{}), H.flow1(parts, raws(parts), rawk(), to, dir, f, M.Sand{}) && True{},
    spill_raw(3n, parts, to, B.part_at(parts, to), dir, f, M.Coal{}, 0n, {==}, {==}),
    M.joined(H.flow1(parts, raws(parts), rawk(), to, dir, f, M.Sand{}), True{}, spill_raw(3n, parts, to, B.part_at(parts, to), dir, f, M.Sand{}, 0n, {==}, {==}), {==}))

def imp_true(b: Bool, +c: Bool, h: M.Yes(c)) -> M.Yes(H.imp(b, c)):
  match b:
    case True{}:
      h
    case False{}:
      {==}

def around_raw(ways: +List<B.Way>, +open: B.Sides, +parts: +List<B.Part>, +f: B.From) -> M.Yes(H.around(ways, open, parts, raws(parts), rawk(), f)):
  match ways:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +rest}:
      M.joined(H.imp(B.bit(open, dir), H.flow(parts, raws(parts), rawk(), Some{to}, dir, f)), H.around(rest, open, parts, raws(parts), rawk(), f),
        imp_true(B.bit(open, dir), H.flow(parts, raws(parts), rawk(), Some{to}, dir, f), flow_raw(parts, Some{to}, dir, f)), around_raw(rest, open, parts, f))

def shunt_raw(p: Maybe<&2, B.Part>) -> M.Yes(H.shunt(rawk(), some_part(p))):
  match p:
    case None{}:
      {==}
    case Some{x}:
      {==}

def dull(p: B.Part) -> Bool:
  Bool.not(H.is_oven(p))

def and4(+a: Bool, +b: Bool, +c: Bool, +d: Bool, +ha: M.Yes(a), +hb: M.Yes(b), +hc: M.Yes(c), +hd: M.Yes(d)) -> M.Yes(a && (b && (c && d))):
  M.joined(a, b && (c && d), ha, M.joined(b, c && d, hb, M.joined(c, d, hc, hd)))

# Every block but a smelter hands on only what it may hold.
def sends_raw(p: B.Part, +parts: +List<B.Part>, +i: Nat, +o: M.Yes(dull(p))) -> M.Yes(H.sends(parts, raws(parts), i, p, rawm())):
  match p:
    case B.Track{speed, armored, +rot, +front, aligned}:
      flow_raw(parts, front, rot, B.From{i, True{}, False{}, False{}, False{}, False{}})
    case B.Oven{+powered, +gain, +full, +near}:
      H.no_yes(M.Yes(H.sends(parts, raws(parts), i, B.Oven{powered, gain, full, near}, rawm())), o)
    case B.Hub{+near}:
      around_raw(near, B.all_sides(), parts, B.plain(i))
    case B.Cross{+near}:
      and4(H.flow(parts, raws(parts), rawk(), B.pick4(near, Game.East{}), Game.East{}, B.plain(i)), H.flow(parts, raws(parts), rawk(), B.pick4(near, Game.North{}), Game.North{}, B.plain(i)),
        H.flow(parts, raws(parts), rawk(), B.pick4(near, Game.West{}), Game.West{}, B.plain(i)), H.flow(parts, raws(parts), rawk(), B.pick4(near, Game.South{}), Game.South{}, B.plain(i)),
        flow_raw(parts, B.pick4(near, Game.East{}), Game.East{}, B.plain(i)), flow_raw(parts, B.pick4(near, Game.North{}), Game.North{}, B.plain(i)),
        flow_raw(parts, B.pick4(near, Game.West{}), Game.West{}, B.plain(i)), flow_raw(parts, B.pick4(near, Game.South{}), Game.South{}, B.plain(i)))
    case B.Span{phase, powered, Some{B.Way{+k, +d}}, open, near}:
      flow_raw(parts, Some{k}, d, B.linked(i))
    case B.Span{phase, powered, None{}, +open, +near}:
      around_raw(near, open, parts, B.plain(i))
    case B.Stack{+dock, +front, +near}:
      M.joined(H.imp(B.unloads(dock), H.around(near, B.all_sides(), parts, raws(parts), rawk(), B.plain(i))), B.unloads(dock) || H.shunt(rawk(), H.mark_at(raws(parts), front)),
        imp_true(B.unloads(dock), H.around(near, B.all_sides(), parts, raws(parts), rawk(), B.plain(i)), around_raw(near, B.all_sides(), parts, B.plain(i))),
        W.or_right(B.unloads(dock), H.shunt(rawk(), H.mark_at(raws(parts), front)),
          (%Equal.sym(Maybe<&2, H.Mark>, H.mark_at(raws(parts), front), some_part(B.part_at(parts, front)), raws_at(parts, front)) : M.Yes(H.shunt(rawk(), _))
          shunt_raw(B.part_at(parts, front)))))
    case B.Gate{kind, item, near}:
      {==}
    case B.Lifter{item, unit, full}:
      {==}
    case B.Sink{}:
      {==}
    case B.Fixed{}:
      {==}

# The inlets carry coal and sand.
def all_raw(fs: +List<B.Feed>) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{f, rest}:
      H.raw(B.item_of(f)) && all_raw(rest)

def feeds_raw(fs: +List<B.Feed>, +parts: +List<B.Part>, +h: M.Yes(all_raw(fs))) -> M.Yes(H.feeds_in(fs, parts, raws(parts))):
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{+entry, +dir, +back, +item, +rate}, +rest}:
      M.joined(H.spill(3n, parts, raws(parts), entry, B.part_at(parts, entry), dir, B.supply(back), item, 0n), H.feeds_in(rest, parts, raws(parts)),
        spill_raw(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), item, 0n, M.left(H.raw(item), all_raw(rest), h), {==}), feeds_raw(rest, parts, M.right(H.raw(item), all_raw(rest), h)))

# ---- A smelter in its first craft ----

def step_at(+p: U32, +q: U32) -> Bool:
  U32.is_lt(M.rounded((p + 1 : U32)), 40) && U32.is_eq(M.within(M.rounded((p + 1 : U32))), q)

def steps(n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++z:
      step_at(U32.from_nat(z), U32.from_nat(1n+z)) && steps(z)

# The clock moved on by at most one, and the craft isn't finished.
def grown(+n: Nat, +p: U32) -> Bool:
  U32.is_lt(M.rounded((p + 1 : U32)), 40) && H.seated(1n+n, M.within(M.rounded((p + 1 : U32))))

def grow_more(+z: Nat, +p: U32, +g: M.Yes(grown(z, p))) -> M.Yes(grown(1n+z, p)):
  +r = M.rounded((p + 1 : U32))
  M.joined(U32.is_lt(r, 40), H.seated(2n+z, M.within(r)), M.left(U32.is_lt(r, 40), H.seated(1n+z, M.within(r)), g),
    W.or_right(U32.is_eq(M.within(r), U32.from_nat(1n+z)), H.seated(1n+z, M.within(r)), M.right(U32.is_lt(r, 40), H.seated(1n+z, M.within(r)), g)))

def grow_or(b: Bool, +z: Nat, +p: U32, +all: M.Yes(steps(1n+z)), +s: M.Yes(b || H.seated(z, p)), +e: {b == U32.is_eq(p, U32.from_nat(z)) : Bool}, more: M.Yes(H.seated(z, p)) -> M.Yes(grown(z, p))) ->
    M.Yes(grown(1n+z, p)):
  match b:
    case True{}:
      %Equal.sym(U32, p, U32.from_nat(z), M.u32_sound(p, U32.from_nat(z), Equal.sym(Bool, True{}, U32.is_eq(p, U32.from_nat(z)), e))) : M.Yes(grown(1n+z, _))
      +r = M.rounded((U32.from_nat(z) + 1 : U32))
      +st = {M.left(step_at(U32.from_nat(z), U32.from_nat(1n+z)), steps(z), all) : M.Yes(step_at(U32.from_nat(z), U32.from_nat(1n+z)))}
      M.joined(U32.is_lt(r, 40), H.seated(2n+z, M.within(r)), M.left(U32.is_lt(r, 40), U32.is_eq(M.within(r), U32.from_nat(1n+z)), st),
        W.or_left(U32.is_eq(M.within(r), U32.from_nat(1n+z)), H.seated(1n+z, M.within(r)), M.right(U32.is_lt(r, 40), U32.is_eq(M.within(r), U32.from_nat(1n+z)), st)))
    case False{}:
      +r = M.rounded((p + 1 : U32))
      grow_more(z, p, more(s))

def grow(n: Nat, +p: U32, +all: M.Yes(steps(n)), +s: M.Yes(H.seated(n, p))) -> M.Yes(grown(n, p)):
  match n:
    case 0n:
      H.no_yes(M.Yes(grown(0n, p)), s)
    case 1n++z:
      grow_or(U32.is_eq(p, U32.from_nat(z)), z, p, all, s, {==}, e => grow(z, p, M.right(step_at(U32.from_nat(z), U32.from_nat(1n+z)), steps(z), all), e))

def all_steps() -> M.Yes(steps(39n)):
  {==}

def steps_less(d: Nat, +n: Nat, +h: M.Yes(steps(Nat.add(d, n)))) -> M.Yes(steps(n)):
  match d:
    case 0n:
      h
    case 1n++e:
      steps_less(e, n, M.right(step_at(U32.from_nat(Nat.add(e, n)), U32.from_nat(1n+Nat.add(e, n))), steps(Nat.add(e, n)), h))

def seated_more(d: Nat, +n: Nat, +p: U32, +h: M.Yes(H.seated(n, p))) -> M.Yes(H.seated(Nat.add(d, n), p)):
  match d:
    case 0n:
      h
    case 1n++e:
      W.or_right(U32.is_eq(p, U32.from_nat(Nat.add(e, n))), H.seated(Nat.add(e, n), p), seated_more(e, n, p, h))

# What the update of a smelter leaves: it hands over nothing, and its clock stands on one of the first n places.
def Still(+n: Nat, +w: B.Work, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{coal, sand, +made, +progress, turn}, +v}:
      M.Both({v == w : B.Work}, M.Yes(Nat.is_eq(made, 0n) && H.seated(n, progress)))
    case o:
      Empty

def still_dump(fire: Bool, +n: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: B.Moved, h: Still(n, w, r)) -> Still(n, w, B.dump(fire, parts, t, i, near, r)):
  match fire r:
    case False{} r:
      h
    case True{} B.Moved{B.Smelt{coal, sand, 0n, progress, turn}, v}:
      h
    case True{} B.Moved{B.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +v}:
      (e, f) = h
      Empty.absurd(Still(n, w, B.dump(True{}, parts, t, i, near, B.Moved{B.Smelt{coal, sand, 1n+made, progress, turn}, v})), M.clash(f))
    case True{} B.Moved{B.Belt{+z0, +z1, +z2}, +v}:
      Empty.absurd(Still(n, w, B.dump(True{}, parts, t, i, near, B.Moved{B.Belt{z0, z1, z2}, v})), h)
    case True{} B.Moved{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}, +v}:
      Empty.absurd(Still(n, w, B.dump(True{}, parts, t, i, near, B.Moved{B.Held{z0, z1, z2, z3, z4, z5, z6}, v})), h)
    case True{} B.Moved{B.Lanes{+z0, +z1, +z2, +z3, +z4}, +v}:
      Empty.absurd(Still(n, w, B.dump(True{}, parts, t, i, near, B.Moved{B.Lanes{z0, z1, z2, z3, z4}, v})), h)
    case True{} B.Moved{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}, +v}:
      Empty.absurd(Still(n, w, B.dump(True{}, parts, t, i, near, B.Moved{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, v})), h)
    case True{} B.Moved{B.Flips{+z0, +z1, +z2, +z3}, +v}:
      Empty.absurd(Still(n, w, B.dump(True{}, parts, t, i, near, B.Moved{B.Flips{z0, z1, z2, z3}, v})), h)
    case True{} B.Moved{B.Lift{+z0, +z1, +z2}, +v}:
      Empty.absurd(Still(n, w, B.dump(True{}, parts, t, i, near, B.Moved{B.Lift{z0, z1, z2}, v})), h)
    case True{} B.Moved{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, +v}:
      Empty.absurd(Still(n, w, B.dump(True{}, parts, t, i, near, B.Moved{B.Tray{z0, z1, z2, z3, z4, z5}, v})), h)
    case True{} B.Moved{B.Still{}, +v}:
      Empty.absurd(Still(n, w, B.dump(True{}, parts, t, i, near, B.Moved{B.Still{}, v})), h)

def still_heat(u: Bool, +n: Nat, +coal: Nat, +sand: Nat, +r: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work, +hu: M.Yes(u), +hs: M.Yes(H.seated(n, M.within(r)))) ->
    Still(n, w, B.heat(u, coal, sand, 0n, r, 40, turn, parts, t, i, near, w)):
  match u:
    case True{}:
      ({==}, hs)
    case False{}:
      Empty.absurd(Still(n, w, B.heat(False{}, coal, sand, 0n, r, 40, turn, parts, t, i, near, w)), M.clash(hu))

def still_cook(ready: Bool, coal: Nat, sand: Nat, +n: Nat, +p: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work, +g: M.Yes(grown(n, p)), +s: M.Yes(H.seated(n, p))) ->
    Still(1n+n, w, B.cook(ready, coal, sand, 0n, p, turn, 1, 40, parts, t, i, near, w)):
  match ready coal sand:
    case True{} 1n++c 2n++s2:
      +r = M.rounded((p + 1 : U32))
      still_heat(U32.is_lt(r, 40), 1n+n, c, s2, r, turn, parts, t, i, near, w, M.left(U32.is_lt(r, 40), H.seated(1n+n, M.within(r)), g), M.right(U32.is_lt(r, 40), H.seated(1n+n, M.within(r)), g))
    case False{} +c +s2:
      ({==}, seated_more(1n, n, p, s))
    case True{} 0n +s2:
      ({==}, seated_more(1n, n, p, s))
    case True{} 1n++c 0n:
      ({==}, seated_more(1n, n, p, s))
    case True{} 1n++c 1n:
      ({==}, seated_more(1n, n, p, s))

def made_none(made: Nat, +coal: Nat, +sand: Nat, +h: M.Yes(H.store_ok(rawk(), coal, sand, made))) -> {made == 0n : Nat}:
  match made:
    case 0n:
      {==}
    case 1n++m:
      Empty.absurd({1n+m == 0n : Nat}, M.clash(M.right(H.imp(H.some(sand), True{}), False{}, M.right(H.imp(H.some(coal), True{}), H.imp(H.some(sand), True{}) && False{}, h))))

# The update of a smelter with no silicon whose clock stands on one of the first n places.
def still_update(+n: Nat, +powered: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work,
  +tm: M.Yes(U32.is_eq(gain, 1) && U32.is_eq(full, 40)), +mz: {made == 0n : Nat}, +st: M.Yes(steps(n)), +s: M.Yes(H.seated(n, p))) ->
    Still(1n+n, w, B.update(Some{B.Oven{powered, gain, full, near}}, B.Smelt{coal, sand, made, p, turn}, parts, t, i, w)):
  %Equal.sym(U32, gain, 1, M.u32_sound(gain, 1, M.left(U32.is_eq(gain, 1), U32.is_eq(full, 40), tm))) :
    Still(1n+n, w, B.update(Some{B.Oven{powered, _, full, near}}, B.Smelt{coal, sand, made, p, turn}, parts, t, i, w))
  %Equal.sym(U32, full, 40, M.u32_sound(full, 40, M.right(U32.is_eq(gain, 1), U32.is_eq(full, 40), tm))) :
    Still(1n+n, w, B.update(Some{B.Oven{powered, 1, _, near}}, B.Smelt{coal, sand, made, p, turn}, parts, t, i, w))
  %Equal.sym(Nat, made, 0n, mz) : Still(1n+n, w, B.update(Some{B.Oven{powered, 1, 40, near}}, B.Smelt{coal, sand, _, p, turn}, parts, t, i, w))
  +rd = {powered && (B.warm_of(t) && Nat.is_lt(0n, 10n)) : Bool}
  still_dump(B.fire_of(t), 1n+n, w, parts, t, i, near, B.cook(rd, coal, sand, 0n, p, turn, 1, 40, parts, t, i, near, w), still_cook(rd, coal, sand, n, p, turn, parts, t, i, near, w, grow(n, p, st, s), s))
