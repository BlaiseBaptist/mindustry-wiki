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

# ---- A visit, seen from the block itself ----

def pop_other(+l: V.Line, +y: V.Eye, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +ne: {Nat.is_eq(i, j) == False{} : Bool},
  +h: M.Yes(V.placed(l, y, j, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(V.placed(l, y, j, B.Work{cells, done, rest, sold, wrong, lost})):
  %V.tally_other(i, rest, j, ne) : M.Yes(V.eye(y, List.get(&2, B.Cell, cells, j)) && V.lined(l, B.asleep(List.get(&2, B.Cell, cells, j)), V.tally(done, j), _))
  h

def zero_sum(s: Bool, a: Nat, +b: Nat, +x: M.Yes(Nat.is_eq(b, 0n)), +y: M.Yes(Nat.is_eq(Nat.add(M.ones(s), a), 0n))) -> M.Yes(Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, b)), 0n)):
  match s a:
    case False{} 0n:
      x
    case False{} 1n+a:
      H.no_yes(M.Yes(Nat.is_eq(1n+Nat.add(a, b), 0n)), y)
    case True{} a:
      H.no_yes(M.Yes(Nat.is_eq(1n+Nat.add(a, b), 0n)), y)

# Block i waited for its update and is taken out of the list.
def pop_own(+y: V.Eye, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(V.placed(V.Awaits{}, y, i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(V.placed(V.Midway{}, y, i, B.Work{cells, done, rest, sold, wrong, lost})):
  +s = B.asleep(List.get(&2, B.Cell, cells, i))
  +e = V.eye(y, List.get(&2, B.Cell, cells, i))
  +b = V.tally(rest, i)
  +g = {(%A.is_eq_refl(i) : M.Yes(e && (Nat.is_eq(Nat.add(M.ones(_), b), 1n) && Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n)))
    h) : M.Yes(e && (Nat.is_eq(1n+b, 1n) && Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n)))}
  +k = {M.right(e, Nat.is_eq(1n+b, 1n) && Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n), g) : M.Yes(Nat.is_eq(1n+b, 1n) && Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n))}
  M.joined(e, V.lined(V.Midway{}, s, V.tally(done, i), b), M.left(e, Nat.is_eq(1n+b, 1n) && Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n), g),
    zero_sum(s, V.tally(done, i), b, M.left(Nat.is_eq(1n+b, 1n), Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n), k), M.right(Nat.is_eq(1n+b, 1n), Nat.is_eq(Nat.add(M.ones(s), V.tally(done, i)), 0n), k)))

def no_succ(a: Nat, +b: Nat, +h: M.Yes(Nat.is_eq(Nat.add(a, 1n+b), 0n))) -> Empty:
  match a:
    case 0n:
      M.clash(h)
    case 1n+a:
      M.clash(h)

# A block that was updated is not in the list any more.
def not_done(+y: V.Eye, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(V.placed(V.Updated{}, y, i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> Empty:
  +s = B.asleep(List.get(&2, B.Cell, cells, i))
  +e = V.eye(y, List.get(&2, B.Cell, cells, i))
  +b = V.tally(rest, i)
  +g = {(%A.is_eq_refl(i) : M.Yes(e && (Nat.is_eq(Nat.add(M.ones(s), Nat.add(M.ones(_), b)), 0n) && Nat.is_eq(V.tally(done, i), 1n)))
    h) : M.Yes(e && (Nat.is_eq(Nat.add(M.ones(s), 1n+b), 0n) && Nat.is_eq(V.tally(done, i), 1n)))}
  no_succ(M.ones(s), b, M.left(Nat.is_eq(Nat.add(M.ones(s), 1n+b), 0n), Nat.is_eq(V.tally(done, i), 1n), M.right(e, Nat.is_eq(Nat.add(M.ones(s), 1n+b), 0n) && Nat.is_eq(V.tally(done, i), 1n), g)))

# Nothing of i is left anywhere, so its new cell gives it its place.
def place_new(s: Bool, a: Nat, b: Nat, +h: M.Yes(Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, b)), 0n))) -> M.Both({a == 0n : Nat}, {b == 0n : Nat}):
  match s a b:
    case False{} 0n 0n:
      ({==}, {==})
    case False{} 0n 1n+b:
      H.no_yes(M.Both({0n == 0n : Nat}, {1n+b == 0n : Nat}), h)
    case False{} 1n+a b:
      H.no_yes(M.Both({1n+a == 0n : Nat}, {b == 0n : Nat}), h)
    case True{} a b:
      H.no_yes(M.Both({a == 0n : Nat}, {b == 0n : Nat}), h)

# After its own update block i shows what its new cell shows.
def own_awake(+c: B.Cell, +i: Nat, v: B.Work, +y0: V.Eye, +y: V.Eye, +h: M.Yes(V.placed(V.Midway{}, y0, i, v)), +hc: M.Yes(V.eye(y, Some{c})), +ac: {B.cell_asleep(c) == False{} : Bool}, +as: {B.asleep(Some{c}) == False{} : Bool}) ->
    M.Yes(V.placed(V.Updated{}, y, i, B.settle(i, B.Moved{c, v}))):
  match v:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      %Equal.sym(Bool, B.cell_asleep(c), False{}, ac) : M.Yes(V.placed(V.Updated{}, y, i, B.requeue(_, c, i, B.Work{cells, done, todo, sold, wrong, lost})))
      +s = B.asleep(List.get(&2, B.Cell, cells, i))
      +e = V.eye(y0, List.get(&2, B.Cell, cells, i))
      +l = V.lined(V.Midway{}, s, V.tally(done, i), V.tally(todo, i))
      +z = {place_new(s, V.tally(done, i), V.tally(todo, i), M.right(e, l, h)) : M.Both({V.tally(done, i) == 0n : Nat}, {V.tally(todo, i) == 0n : Nat})}
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, c), i), Some{c}, V.get_same(cells, i, c, i, A.is_eq_refl(i), y0, M.left(e, l, h))) :
        M.Yes(V.eye(y, _) && (Nat.is_eq(Nat.add(M.ones(B.asleep(_)), V.tally(todo, i)), 0n) && Nat.is_eq(Nat.add(M.ones(Nat.is_eq(i, i)), V.tally(done, i)), 1n)))
      %Equal.sym(Bool, B.asleep(Some{c}), False{}, as) :
        M.Yes(V.eye(y, Some{c}) && (Nat.is_eq(Nat.add(M.ones(_), V.tally(todo, i)), 0n) && Nat.is_eq(Nat.add(M.ones(Nat.is_eq(i, i)), V.tally(done, i)), 1n)))
      %Equal.sym(Bool, Nat.is_eq(i, i), True{}, A.is_eq_refl(i)) :
        M.Yes(V.eye(y, Some{c}) && (Nat.is_eq(V.tally(todo, i), 0n) && Nat.is_eq(Nat.add(M.ones(_), V.tally(done, i)), 1n)))
      %Equal.sym(Nat, V.tally(done, i), 0n, T.first({V.tally(done, i) == 0n : Nat}, {V.tally(todo, i) == 0n : Nat}, z)) :
        M.Yes(V.eye(y, Some{c}) && (Nat.is_eq(V.tally(todo, i), 0n) && Nat.is_eq(1n+_, 1n)))
      %Equal.sym(Nat, V.tally(todo, i), 0n, T.second({V.tally(done, i) == 0n : Nat}, {V.tally(todo, i) == 0n : Nat}, z)) :
        M.Yes(V.eye(y, Some{c}) && (Nat.is_eq(_, 0n) && True{}))
      M.joined(V.eye(y, Some{c}), True{}, hc, {==})

# ---- All smelters, and all blocks, in one tick ----

# The smelter waits for update number 1 + t with its clock on one of the first 1 + t places, or has just had it.
def phased(+t: Nat, +j: Nat, +w: B.Work) -> Bool:
  V.placed(V.Awaits{}, V.Young{t}, j, w) || V.placed(V.Updated{}, V.Young{1n+t}, j, w)

# Every smelter is on Nominal timing.
def even(p: B.Part) -> Bool:
  match p:
    case B.Oven{on, gain, full, near}:
      U32.is_eq(gain, 1) && U32.is_eq(full, 40)
    case o:
      True{}

def evens(ps: +List<B.Part>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      even(p) && evens(r)

def even_at(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case None{}:
      True{}
    case Some{p}:
      even(p)

def evens_get(ps: +List<B.Part>, i: Nat, +h: M.Yes(evens(ps))) -> M.Yes(even_at(List.get(&2, B.Part, ps, i))):
  match ps i:
    case Nil{} i:
      {==}
    case Con{+p, +r} 0n:
      M.left(even(p), evens(r), h)
    case Con{+p, +r} 1n+k:
      evens_get(r, k, M.right(even(p), evens(r), h))

def no_young(p: Maybe<&2, B.Part>, b: Bool) -> Bool:
  match p:
    case Some{p}:
      dull(p) || b
    case None{}:
      True{}

def marks_at(+parts: +List<B.Part>, +i: Nat, +p: Maybe<&2, B.Part>, +ep: {List.get(&2, B.Part, parts, i) == p : Maybe<&2, B.Part>}) -> {List.get(&2, H.Mark, raws(parts), i) == some_part(p) : Maybe<&2, H.Mark>}:
  %ep : {List.get(&2, H.Mark, raws(parts), i) == some_part(_) : Maybe<&2, H.Mark>}
  raws_get(parts, i)

# A new cell for block i that holds no silicon.
def put_clean(+c: B.Cell, +i: Nat, +p: B.Part, +w: B.Work, +parts: +List<B.Part>, +hw: M.Yes(H.sane(parts, raws(parts), w)), +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>},
  +hc: M.Yes(H.hold(parts, raws(parts), i, p, rawm(), c)), +mz: {H.mass(p, rawm(), c) == 0n : Nat}) -> M.Yes(H.sane(parts, raws(parts), B.settle(i, B.Moved{c, w}))):
  +ms = raws(parts)
  +c0 = H.mass_at(parts, ms, B.cells_of(w), i)
  +b = Nat.add(c0, H.pay(p, rawm()))
  H.turn_sane(parts, ms, w, H.pay(p, rawm()), B.settle(i, B.Moved{c, w}),
    H.settle_ok(B.Moved{c, w}, parts, ms, i, p, rawm(), w, c0, ep, marks_at(parts, i, Some{p}, ep), {==},
      H.kept_same(parts, ms, i, p, rawm(), w, b, c, hw, hc, (%Equal.sym(Nat, H.mass(p, rawm(), c), 0n, mz) : T.Le(_, b)
        A.zero_le(b)))))

def no_mass(on: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +coal: Nat, +sand: Nat, +p: U32, +turn: Nat) -> {H.mass(B.Oven{on, gain, full, near}, rawm(), B.Smelt{coal, sand, 0n, p, turn}) == 0n : Nat}:
  match on:
    case True{}:
      {==}
    case False{}:
      {==}

# What holds after the update of a smelter in its first craft.
def Kept(+parts: +List<B.Part>, +t: Nat, +i: Nat, +u: B.Work) -> Data:
  M.Both(M.Yes(V.placed(V.Updated{}, V.Young{1n+t}, i, u)), M.Yes(H.sane(parts, raws(parts), u)))

def eq_nat0(n: Nat, +h: M.Yes(Nat.is_eq(n, 0n))) -> {n == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      H.no_yes({1n+m == 0n : Nat}, h)

def kept_oven(+c: Nat, +s: Nat, +made: Nat, +p: U32, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: Nat, +d: Nat, +i: Nat, +on: Bool, +gain: U32, +full: U32, +near: +List<B.Way>,
  +en: {Nat.add(d, 2n+t) == 40n : Nat}, +hw: M.Yes(H.sane(parts, raws(parts), w)), +ep: {List.get(&2, B.Part, parts, i) == Some{B.Oven{on, gain, full, near}} : Maybe<&2, B.Part>},
  +hm: M.Yes(V.placed(V.Midway{}, V.Young{t}, i, w)), +mz: {made == 0n : Nat}, +hs: M.Yes(H.seated(2n+t, p))) -> Kept(parts, t, i, B.settle(i, B.Moved{B.Smelt{c, s, made, p, turn}, w})):
  %Equal.sym(Nat, made, 0n, mz) : Kept(parts, t, i, B.settle(i, B.Moved{B.Smelt{c, s, _, p, turn}, w}))
  +pt = {B.Oven{on, gain, full, near} : B.Part}
  +x = {B.Smelt{c, s, 0n, p, turn} : B.Cell}
  (own_awake(x, i, w, V.Young{t}, V.Young{1n+t}, hm, hs, {==}, {==}),
    put_clean(x, i, pt, w, parts, hw, ep,
      M.joined(H.store_ok(rawk(), c, s, 0n), H.imp(H.timed(pt), H.seated(40n, p)), M.joined(H.imp(H.some(c), True{}), H.imp(H.some(s), True{}) && True{}, imp_true(H.some(c), True{}, {==}), M.joined(H.imp(H.some(s), True{}), True{}, imp_true(H.some(s), True{}, {==}), {==})),
        imp_true(H.timed(pt), H.seated(40n, p), (%en : M.Yes(H.seated(_, p))
          seated_more(d, 2n+t, p, hs)))),
      no_mass(on, gain, full, near, c, s, p, turn)))

def kept_still(r: B.Moved, +w: B.Work, +parts: +List<B.Part>, +t: Nat, +d: Nat, +i: Nat, +on: Bool, +gain: U32, +full: U32, +near: +List<B.Way>,
  +en: {Nat.add(d, 2n+t) == 40n : Nat}, +hw: M.Yes(H.sane(parts, raws(parts), w)), +ep: {List.get(&2, B.Part, parts, i) == Some{B.Oven{on, gain, full, near}} : Maybe<&2, B.Part>},
  +hm: M.Yes(V.placed(V.Midway{}, V.Young{t}, i, w)), h: Still(2n+t, w, r)) -> Kept(parts, t, i, B.settle(i, r)):
  match r:
    case B.Moved{B.Smelt{+c, +s, +made, +p, +turn}, +v}:
      (e, +f) = h
      %Equal.sym(B.Work, v, w, e) : Kept(parts, t, i, B.settle(i, B.Moved{B.Smelt{c, s, made, p, turn}, _}))
      kept_oven(c, s, made, p, turn, w, parts, t, d, i, on, gain, full, near, en, hw, ep, hm, eq_nat0(made, M.left(Nat.is_eq(made, 0n), H.seated(2n+t, p), f)), M.right(Nat.is_eq(made, 0n), H.seated(2n+t, p), f))
    case B.Moved{B.Belt{+z0, +z1, +z2}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Belt{z0, z1, z2}, v})), h)
    case B.Moved{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Held{z0, z1, z2, z3, z4, z5, z6}, v})), h)
    case B.Moved{B.Lanes{+z0, +z1, +z2, +z3, +z4}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Lanes{z0, z1, z2, z3, z4}, v})), h)
    case B.Moved{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, v})), h)
    case B.Moved{B.Flips{+z0, +z1, +z2, +z3}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Flips{z0, z1, z2, z3}, v})), h)
    case B.Moved{B.Lift{+z0, +z1, +z2}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Lift{z0, z1, z2}, v})), h)
    case B.Moved{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Tray{z0, z1, z2, z3, z4, z5}, v})), h)
    case B.Moved{B.Still{}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Still{}, v})), h)

# One smelter's own update.
def young_visit(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, +w: B.Work, +parts: +List<B.Part>, +tk: B.Tick, +t: Nat, +d: Nat, +i: Nat, +en: {Nat.add(d, 2n+t) == 40n : Nat}, +st: M.Yes(steps(1n+t)),
  +hw: M.Yes(H.sane(parts, raws(parts), w)), +ep: {List.get(&2, B.Part, parts, i) == part : Maybe<&2, B.Part>}, +tm: M.Yes(even_at(part)), +f: M.Yes(H.fits(part, some_part(part), cell, i, parts, raws(parts))),
  +hm: M.Yes(V.placed(V.Midway{}, V.Young{t}, i, w)), +hy: M.Yes(V.eye(V.Young{t}, cell))) -> Kept(parts, t, i, B.visit(cell, part, parts, tk, i, w)):
  match cell part:
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Oven{+on, +gain, +full, +near}}:
      +tc = H.imp(H.timed(B.Oven{on, gain, full, near}), H.seated(40n, p))
      kept_still(B.update(Some{B.Oven{on, gain, full, near}}, B.Smelt{c, s, made, p, turn}, parts, tk, i, w), w, parts, t, d, i, on, gain, full, near, en, hw, ep, hm,
        still_update(1n+t, on, gain, full, near, c, s, made, p, turn, parts, tk, i, w, tm, made_none(made, c, s, M.left(H.store_ok(rawk(), c, s, made), tc, f)), st, hy))
    case Some{B.Belt{+z0, +z1, +z2}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Belt{z0, z1, z2}}, part, parts, tk, i, w)), hy)
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, part, parts, tk, i, w)), hy)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Lanes{z0, z1, z2, z3, z4}}, part, parts, tk, i, w)), hy)
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, part, parts, tk, i, w)), hy)
    case Some{B.Flips{+z0, +z1, +z2, +z3}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Flips{z0, z1, z2, z3}}, part, parts, tk, i, w)), hy)
    case Some{B.Lift{+z0, +z1, +z2}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Lift{z0, z1, z2}}, part, parts, tk, i, w)), hy)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, part, parts, tk, i, w)), hy)
    case Some{B.Still{}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Still{}}, part, parts, tk, i, w)), hy)
    case None{} +part:
      H.no_yes(Kept(parts, t, i, B.visit(None{}, part, parts, tk, i, w)), hy)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} None{}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, None{}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Track{q0, q1, q2, q3, q4}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Hub{+q0}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Hub{q0}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Cross{+q0}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Cross{q0}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Span{q0, q1, q2, q3, q4}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Gate{+q0, +q1, +q2}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Gate{q0, q1, q2}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Lifter{+q0, +q1, +q2}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Lifter{q0, q1, q2}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Stack{+q0, +q1, +q2}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Stack{q0, q1, q2}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Sink{}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Sink{}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Fixed{}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Fixed{}}, parts, tk, i, w)), f)


def calms(n: Nat, +t: Nat, +parts: +List<B.Part>, +w: B.Work) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++j:
      no_young(List.get(&2, B.Part, parts, j), phased(t, j, w)) && calms(j, t, parts, w)

# From w to v: what was seen of any smelter but i is still seen.
def young_other(+t: Nat, +j: Nat, +parts: +List<B.Part>, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>,
  +ne: {Nat.is_eq(i, j) == False{} : Bool}, +h: M.Yes(phased(t, j, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(phased(t, j, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
  +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
  +v = B.visit(cell, part, parts, tk, i, w)
  +a2 = V.placed(V.Awaits{}, V.Young{t}, j, v)
  +b2 = V.placed(V.Updated{}, V.Young{1n+t}, j, v)
  W.or_else(V.placed(V.Awaits{}, V.Young{t}, j, w0), V.placed(V.Updated{}, V.Young{1n+t}, j, w0), M.Yes(a2 || b2), h,
    x => W.or_left(a2, b2, V.visit_seen(cell, part, parts, tk, i, w, V.Sits{V.Awaits{}}, V.Young{t}, j, {==}, ne, pop_other(V.Awaits{}, V.Young{t}, j, cells, done, i, rest, sold, wrong, lost, ne, x))),
    x => W.or_right(a2, b2, V.visit_seen(cell, part, parts, tk, i, w, V.Sits{V.Updated{}}, V.Young{1n+t}, j, {==}, ne, pop_other(V.Updated{}, V.Young{1n+t}, j, cells, done, i, rest, sold, wrong, lost, ne, x))))

def young_map(p: Maybe<&2, B.Part>, +a: Bool, +b: Bool, +h: M.Yes(no_young(p, a)), f: M.Yes(a) -> M.Yes(b)) -> M.Yes(no_young(p, b)):
  match p:
    case None{}:
      {==}
    case Some{+p}:
      W.or_else(dull(p), a, M.Yes(dull(p) || b), h, x => W.or_left(dull(p), b, x), x => W.or_right(dull(p), b, f(x)))

def calm_one(same: Bool, +t: Nat, +j: Nat, +parts: +List<B.Part>, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>,
  +e: {Nat.is_eq(i, j) == same : Bool}, +h: M.Yes(no_young(List.get(&2, B.Part, parts, j), phased(t, j, B.Work{cells, done, i <> rest, sold, wrong, lost}))),
  +own: M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))))) ->
    M.Yes(no_young(List.get(&2, B.Part, parts, j), phased(t, j, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost})))):
  match same:
    case True{}:
      %M.nat_sound(i, j, e) : M.Yes(no_young(List.get(&2, B.Part, parts, _), phased(t, _, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))))
      own
    case False{}:
      young_map(List.get(&2, B.Part, parts, j), phased(t, j, B.Work{cells, done, i <> rest, sold, wrong, lost}), phased(t, j, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost})), h,
        +x => young_other(t, j, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, part, e, x))

def calm_visit(n: Nat, +t: Nat, +parts: +List<B.Part>, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>,
  +h: M.Yes(calms(n, t, parts, B.Work{cells, done, i <> rest, sold, wrong, lost})),
  +own: M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))))) ->
    M.Yes(calms(n, t, parts, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +v = B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost})
      +a = no_young(List.get(&2, B.Part, parts, j), phased(t, j, w0))
      M.joined(no_young(List.get(&2, B.Part, parts, j), phased(t, j, v)), calms(j, t, parts, v),
        calm_one(Nat.is_eq(i, j), t, j, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, part, {==}, M.left(a, calms(j, t, parts, w0), h), own),
        calm_visit(j, t, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, part, M.right(a, calms(j, t, parts, w0), h), own))

def is_there(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case None{}:
      False{}
    case Some{p}:
      True{}

def no_part(+p: B.Part, +e: {None{} == Some{p} : Maybe<&2, B.Part>}) -> Empty:
  M.clash(Equal.cong(Maybe<&2, B.Part>, Bool, z => is_there(z), None{}, Some{p}, e))

def in_list(ps: +List<B.Part>, i: Nat, +p: B.Part, +e: {List.get(&2, B.Part, ps, i) == Some{p} : Maybe<&2, B.Part>}) -> M.Yes(Nat.is_lt(i, List.length(&2, B.Part, ps))):
  match ps i:
    case Nil{} i:
      Empty.absurd(M.Yes(Nat.is_lt(i, 0n)), no_part(p, e))
    case Con{+q, +r} 0n:
      {==}
    case Con{+q, +r} 1n++k:
      in_list(r, k, p, e)

def lt_not_eq(a: Nat, b: Nat, +l: M.Yes(Nat.is_lt(a, 1n+b)), +e: {Nat.is_eq(a, b) == False{} : Bool}) -> M.Yes(Nat.is_lt(a, b)):
  match a b:
    case 0n 0n:
      H.no_yes(M.Yes(Nat.is_lt(0n, 0n)), Equal.sym(Bool, True{}, False{}, e))
    case 0n 1n+b:
      {==}
    case 1n++a 0n:
      Empty.absurd(M.Yes(Nat.is_lt(1n+a, 0n)), A.not_lt_zero(a, l))
    case 1n++a 1n++b:
      lt_not_eq(a, b, l, e)

def calms_or(same: Bool, +i: Nat, +j: Nat, +t: Nat, +parts: +List<B.Part>, +w: B.Work, +e: {Nat.is_eq(i, j) == same : Bool}, +l: M.Yes(Nat.is_lt(i, 1n+j)), +h: M.Yes(no_young(List.get(&2, B.Part, parts, j), phased(t, j, w))),
  more: M.Yes(Nat.is_lt(i, j)) -> M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, w)))) -> M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, w))):
  match same:
    case True{}:
      %Equal.sym(Nat, i, j, M.nat_sound(i, j, e)) : M.Yes(no_young(List.get(&2, B.Part, parts, _), phased(t, _, w)))
      h
    case False{}:
      more(lt_not_eq(i, j, l, e))

def calms_get(n: Nat, +i: Nat, +t: Nat, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(calms(n, t, parts, w)), +l: M.Yes(Nat.is_lt(i, n))) -> M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, w))):
  match n:
    case 0n:
      Empty.absurd(M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, w))), A.not_lt_zero(i, l))
    case 1n++j:
      +a = no_young(List.get(&2, B.Part, parts, j), phased(t, j, w))
      calms_or(Nat.is_eq(i, j), i, j, t, parts, w, {==}, l, M.left(a, calms(j, t, parts, w), h), k => calms_get(j, i, t, parts, w, M.right(a, calms(j, t, parts, w), h), k))

# The update of any block but a smelter keeps the marks.
def dull_visit(cell: Maybe<&2, B.Cell>, w: B.Work, +p: B.Part, +parts: +List<B.Part>, +tk: B.Tick, +i: Nat, +hw: M.Yes(H.sane(parts, raws(parts), w)), +o: M.Yes(dull(p)),
  +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == cell : Maybe<&2, B.Cell>}, +f: M.Yes(H.fits(Some{p}, Some{rawm()}, cell, i, parts, raws(parts)))) ->
    M.Yes(H.sane(parts, raws(parts), B.visit(cell, Some{p}, parts, tk, i, w))):
  match cell w:
    case None{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      hw
    case Some{+c} +w:
      +ms = raws(parts)
      +m = rawm()
      +em = marks_at(parts, i, Some{p}, ep)
      +z = {(%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : {H.old_mass(_, List.get(&2, H.Mark, ms, i), List.get(&2, B.Cell, B.cells_of(w), i)) == H.mass(p, m, c) : Nat}
        %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, ms, i), Some{m}, em) : {H.old_mass(Some{p}, _, List.get(&2, B.Cell, B.cells_of(w), i)) == H.mass(p, m, c) : Nat}
        %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), i), Some{c}, ec) : {H.old_mass(Some{p}, Some{m}, _) == H.mass(p, m, c) : Nat}
        {==}) : {H.mass_at(parts, ms, B.cells_of(w), i) == H.mass(p, m, c) : Nat}}
      H.turn_sane(parts, ms, w, H.pay(p, m), B.settle(i, B.update(Some{p}, c, parts, tk, i, w)),
        H.settle_ok(B.update(Some{p}, c, parts, tk, i, w), parts, ms, i, p, m, w, H.mass(p, m, c), ep, em, z, H.update_ok(p, m, c, parts, ms, tk, i, w, hw, f, sends_raw(p, parts, i, o), z)))

def fits_at(+parts: +List<B.Part>, +i: Nat, +p: Maybe<&2, B.Part>, +w: B.Work, +ep: {List.get(&2, B.Part, parts, i) == p : Maybe<&2, B.Part>}, +hw: M.Yes(H.sane(parts, raws(parts), w))) ->
    M.Yes(H.fits(p, some_part(p), List.get(&2, B.Cell, B.cells_of(w), i), i, parts, raws(parts))):
  %marks_at(parts, i, p, ep) : M.Yes(H.fits(p, _, List.get(&2, B.Cell, B.cells_of(w), i), i, parts, raws(parts)))
  %ep : M.Yes(H.fits(_, List.get(&2, H.Mark, raws(parts), i), List.get(&2, B.Cell, B.cells_of(w), i), i, parts, raws(parts)))
  H.fine_in(parts, raws(parts), w, i, hw)

# No silicon anywhere, and every smelter in its first craft.
def quiet(+t: Nat, +parts: +List<B.Part>, +w: B.Work) -> Bool:
  H.sane(parts, raws(parts), w) && calms(List.length(&2, B.Part, parts), t, parts, w)

def none_go(cell: Maybe<&2, B.Cell>, w: B.Work, +parts: +List<B.Part>, +tk: B.Tick, +i: Nat, +hw: M.Yes(H.sane(parts, raws(parts), w)), +f: M.Yes(H.fits(None{}, None{}, cell, i, parts, raws(parts)))) ->
    M.Yes(H.sane(parts, raws(parts), B.visit(cell, None{}, parts, tk, i, w))):
  match cell w:
    case None{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      hw
    case Some{+c} +w:
      H.no_yes(M.Yes(H.sane(parts, raws(parts), B.visit(Some{c}, None{}, parts, tk, i, w))), f)

def none_visit(+cell: Maybe<&2, B.Cell>, w: B.Work, +parts: +List<B.Part>, +tk: B.Tick, +i: Nat, +hw: M.Yes(H.sane(parts, raws(parts), w)), +f: M.Yes(H.fits(None{}, None{}, cell, i, parts, raws(parts)))) ->
    M.Yes(H.sane(parts, raws(parts), B.visit(cell, None{}, parts, tk, i, w))):
  none_go(cell, w, parts, tk, i, hw, f)

def dull_true(b: Bool, +c: Bool, +h: M.Yes(b)) -> M.Yes(b || c):
  W.or_left(b, c, h)

def dull_go(+p: B.Part, +parts: +List<B.Part>, +t: Nat, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +o: M.Yes(dull(p)),
  +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>}, +h: M.Yes(quiet(t, parts, B.Work{cells, done, i <> rest, sold, wrong, lost}))) ->
    M.Yes(quiet(t, parts, B.visit(List.get(&2, B.Cell, cells, i), Some{p}, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
  +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
  +n = List.length(&2, B.Part, parts)
  +cell = List.get(&2, B.Cell, cells, i)
  +hw = {M.left(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h) : M.Yes(H.sane(parts, raws(parts), w))}
  +v = B.visit(cell, Some{p}, parts, tk, i, w)
  M.joined(H.sane(parts, raws(parts), v), calms(n, t, parts, v), dull_visit(cell, w, p, parts, tk, i, hw, o, ep, {==}, fits_at(parts, i, Some{p}, w, ep, hw)),
    calm_visit(n, t, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, Some{p}, M.right(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h),
      (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : M.Yes(no_young(_, phased(t, i, v)))
      W.or_left(dull(p), phased(t, i, v), o))))

def own_young(+on: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +parts: +List<B.Part>, +t: Nat, +d: Nat, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +en: {Nat.add(d, 2n+t) == 40n : Nat}, +st: M.Yes(steps(1n+t)), +ev: M.Yes(evens(parts)), +ep: {List.get(&2, B.Part, parts, i) == Some{B.Oven{on, gain, full, near}} : Maybe<&2, B.Part>},
  +hw: M.Yes(H.sane(parts, raws(parts), B.Work{cells, done, rest, sold, wrong, lost})), +ph: M.Yes(phased(t, i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) ->
    Kept(parts, t, i, B.visit(List.get(&2, B.Cell, cells, i), Some{B.Oven{on, gain, full, near}}, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost})):
  +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
  +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
  +cell = List.get(&2, B.Cell, cells, i)
  +pt = {Some{B.Oven{on, gain, full, near}} : Maybe<&2, B.Part>}
  W.or_else(V.placed(V.Awaits{}, V.Young{t}, i, w0), V.placed(V.Updated{}, V.Young{1n+t}, i, w0), Kept(parts, t, i, B.visit(cell, pt, parts, tk, i, w)), ph,
    +a =>
      +hm = pop_own(V.Young{t}, cells, done, i, rest, sold, wrong, lost, a)
      young_visit(cell, pt, w, parts, tk, t, d, i, en, st, hw, ep, (%ep : M.Yes(even_at(_))
        evens_get(parts, i, ev)), fits_at(parts, i, pt, w, ep, hw), hm, V.placed_eye(w, V.Midway{}, V.Young{t}, i, hm)),
    b => Empty.absurd(Kept(parts, t, i, B.visit(cell, pt, parts, tk, i, w)), not_done(V.Young{1n+t}, cells, done, i, rest, sold, wrong, lost, b)))

def quiet_go(part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: Nat, +d: Nat, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +en: {Nat.add(d, 2n+t) == 40n : Nat}, +st: M.Yes(steps(1n+t)), +ev: M.Yes(evens(parts)), +ep: {List.get(&2, B.Part, parts, i) == part : Maybe<&2, B.Part>},
  +h: M.Yes(quiet(t, parts, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(quiet(t, parts, B.visit(List.get(&2, B.Cell, cells, i), part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match part:
    case None{}:
      +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +n = List.length(&2, B.Part, parts)
      +cell = List.get(&2, B.Cell, cells, i)
      +hw = {M.left(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h) : M.Yes(H.sane(parts, raws(parts), w))}
      +v = B.visit(cell, None{}, parts, tk, i, w)
      M.joined(H.sane(parts, raws(parts), v), calms(n, t, parts, v), none_visit(cell, w, parts, tk, i, hw, fits_at(parts, i, None{}, w, ep, hw)),
        calm_visit(n, t, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, None{}, M.right(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h),
          (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), None{}, ep) : M.Yes(no_young(_, phased(t, i, v)))
          {==})))
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
      dull_go(B.Track{q0, q1, q2, q3, q4}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Hub{+q0}}:
      dull_go(B.Hub{q0}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Cross{+q0}}:
      dull_go(B.Cross{q0}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
      dull_go(B.Span{q0, q1, q2, q3, q4}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Gate{+q0, +q1, +q2}}:
      dull_go(B.Gate{q0, q1, q2}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Lifter{+q0, +q1, +q2}}:
      dull_go(B.Lifter{q0, q1, q2}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Stack{+q0, +q1, +q2}}:
      dull_go(B.Stack{q0, q1, q2}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Sink{}}:
      dull_go(B.Sink{}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Fixed{}}:
      dull_go(B.Fixed{}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Oven{+on, +gain, +full, +near}}:
      +p = {B.Oven{on, gain, full, near} : B.Part}
      +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +n = List.length(&2, B.Part, parts)
      +cell = List.get(&2, B.Cell, cells, i)
      +hw = {M.left(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h) : M.Yes(H.sane(parts, raws(parts), w))}
      +hc = {M.right(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h) : M.Yes(calms(n, t, parts, w0))}
      +v = B.visit(cell, Some{p}, parts, tk, i, w)
      +ph = {(%ep : M.Yes(no_young(_, phased(t, i, w0)))
        calms_get(n, i, t, parts, w0, hc, in_list(parts, i, p, ep))) : M.Yes(phased(t, i, w0))}
      +k = {own_young(on, gain, full, near, parts, t, d, tk, cells, done, i, rest, sold, wrong, lost, en, st, ev, ep, hw, ph) : Kept(parts, t, i, v)}
      M.joined(H.sane(parts, raws(parts), v), calms(n, t, parts, v), T.second(M.Yes(V.placed(V.Updated{}, V.Young{1n+t}, i, v)), M.Yes(H.sane(parts, raws(parts), v)), k),
        calm_visit(n, t, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, Some{p}, hc,
          (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : M.Yes(no_young(_, phased(t, i, v)))
          W.or_right(V.placed(V.Awaits{}, V.Young{t}, i, v), V.placed(V.Updated{}, V.Young{1n+t}, i, v), T.first(M.Yes(V.placed(V.Updated{}, V.Young{1n+t}, i, v)), M.Yes(H.sane(parts, raws(parts), v)), k)))))

# One visit.
def quiet_visit(+parts: +List<B.Part>, +t: Nat, +d: Nat, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +en: {Nat.add(d, 2n+t) == 40n : Nat}, +st: M.Yes(steps(1n+t)), +ev: M.Yes(evens(parts)),
  +h: M.Yes(quiet(t, parts, B.Work{cells, done, i <> rest, sold, wrong, lost}))) ->
    M.Yes(quiet(t, parts, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  quiet_go(List.get(&2, B.Part, parts, i), parts, t, d, tk, cells, done, i, rest, sold, wrong, lost, en, st, ev, {==}, h)

# ---- The inlets, and the end of a tick ----

def calm_pour(n: Nat, +t: Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +tk: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +h: M.Yes(calms(n, t, parts, B.work_of(acc)))) ->
    M.Yes(calms(n, t, parts, B.work_of(B.pour(fs, parts, tk, levels, acc)))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = B.work_of(acc)
      +v = B.work_of(B.pour(fs, parts, tk, levels, acc))
      +a = no_young(List.get(&2, B.Part, parts, j), phased(t, j, w))
      +a2 = V.placed(V.Awaits{}, V.Young{t}, j, v)
      +b2 = V.placed(V.Updated{}, V.Young{1n+t}, j, v)
      M.joined(no_young(List.get(&2, B.Part, parts, j), phased(t, j, v)), calms(j, t, parts, v),
        young_map(List.get(&2, B.Part, parts, j), phased(t, j, w), phased(t, j, v), M.left(a, calms(j, t, parts, w), h),
          +x => W.or_else(V.placed(V.Awaits{}, V.Young{t}, j, w), V.placed(V.Updated{}, V.Young{1n+t}, j, w), M.Yes(a2 || b2), x,
            y => W.or_left(a2, b2, V.pour_seen(fs, parts, tk, levels, acc, V.Sits{V.Awaits{}}, V.Young{t}, j, {==}, y)),
            y => W.or_right(a2, b2, V.pour_seen(fs, parts, tk, levels, acc, V.Sits{V.Updated{}}, V.Young{1n+t}, j, {==}, y)))),
        calm_pour(j, t, parts, fs, tk, levels, acc, M.right(a, calms(j, t, parts, w), h)))

def quiet_pour(+t: Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +tk: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +raw: M.Yes(all_raw(fs)), +h: M.Yes(quiet(t, parts, B.work_of(acc)))) ->
    M.Yes(quiet(t, parts, B.work_of(B.pour(fs, parts, tk, levels, acc)))):
  +n = List.length(&2, B.Part, parts)
  +w = B.work_of(acc)
  +v = B.work_of(B.pour(fs, parts, tk, levels, acc))
  +hs = {M.left(H.sane(parts, raws(parts), w), calms(n, t, parts, w), h) : M.Yes(H.sane(parts, raws(parts), w))}
  M.joined(H.sane(parts, raws(parts), v), calms(n, t, parts, v),
    H.pass_sane(parts, raws(parts), w, v, H.pour_ok(fs, parts, raws(parts), tk, levels, acc, w, feeds_raw(fs, parts, raw), H.pass_none(parts, raws(parts), w, hs))),
    calm_pour(n, t, parts, fs, tk, levels, acc, M.right(H.sane(parts, raws(parts), w), calms(n, t, parts, w), h)))

# The list is empty after the last update, and the next tick starts with what was done.
def next_work(w: B.Work) -> B.Work:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, todo), 0n, False{}, False{}}

def turn_line(+s: Bool, a: Nat, +h: M.Yes(Nat.is_eq(Nat.add(M.ones(s), 0n), 0n) && Nat.is_eq(a, 1n))) -> M.Yes(Nat.is_eq(Nat.add(a, 0n), 1n) && Nat.is_eq(Nat.add(M.ones(s), 0n), 0n)):
  match a:
    case 0n:
      H.no_yes(M.Yes(False{}), M.right(Nat.is_eq(Nat.add(M.ones(s), 0n), 0n), False{}, h))
    case 1n:
      M.left(Nat.is_eq(Nat.add(M.ones(s), 0n), 0n), True{}, h)
    case 2n+b:
      H.no_yes(M.Yes(Nat.is_eq(Nat.add(2n+b, 0n), 1n) && Nat.is_eq(Nat.add(M.ones(s), 0n), 0n)), M.right(Nat.is_eq(Nat.add(M.ones(s), 0n), 0n), False{}, h))

def next_young(+y: V.Eye, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(V.placed(V.Updated{}, y, j, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(V.placed(V.Awaits{}, y, j, next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  +c = List.get(&2, B.Cell, cells, j)
  +s = B.asleep(c)
  +a = V.tally(done, j)
  +l0 = {Nat.is_eq(Nat.add(M.ones(s), 0n), 0n) && Nat.is_eq(a, 1n) : Bool}
  M.joined(V.eye(y, c), Nat.is_eq(V.tally(List.reverse.go(&2, Nat, done, Nil{}), j), 1n) && Nat.is_eq(Nat.add(M.ones(s), 0n), 0n), M.left(V.eye(y, c), l0, h),
    (%Equal.sym(Nat, V.tally(List.reverse.go(&2, Nat, done, Nil{}), j), Nat.add(a, 0n), V.tally_rev(done, Nil{}, j)) : M.Yes(Nat.is_eq(_, 1n) && Nat.is_eq(Nat.add(M.ones(s), 0n), 0n))
    turn_line(s, a, M.right(V.eye(y, c), l0, h))))

def calm_next(n: Nat, +t: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(calms(n, t, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(calms(n, 1n+t, parts, next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = {B.Work{cells, done, Nil{}, sold, wrong, lost} : B.Work}
      +v = next_work(w)
      +a = no_young(List.get(&2, B.Part, parts, j), phased(t, j, w))
      +e = V.eye(V.Young{t}, List.get(&2, B.Cell, cells, j))
      +z = {Nat.is_eq(Nat.add(M.ones(B.asleep(List.get(&2, B.Cell, cells, j))), V.tally(done, j)), 0n) : Bool}
      M.joined(no_young(List.get(&2, B.Part, parts, j), phased(1n+t, j, v)), calms(j, 1n+t, parts, v),
        young_map(List.get(&2, B.Part, parts, j), phased(t, j, w), phased(1n+t, j, v), M.left(a, calms(j, t, parts, w), h),
          +x => W.or_else(V.placed(V.Awaits{}, V.Young{t}, j, w), V.placed(V.Updated{}, V.Young{1n+t}, j, w), M.Yes(phased(1n+t, j, v)), x,
            y => H.no_yes(M.Yes(phased(1n+t, j, v)), M.right(e, False{} && z, y)),
            y => W.or_left(V.placed(V.Awaits{}, V.Young{1n+t}, j, v), V.placed(V.Updated{}, V.Young{2n+t}, j, v), next_young(V.Young{1n+t}, j, cells, done, sold, wrong, lost, y)))),
        calm_next(j, t, parts, cells, done, sold, wrong, lost, M.right(a, calms(j, t, parts, w), h)))

def quiet_next(+t: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(quiet(t, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(quiet(1n+t, parts, next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  +n = List.length(&2, B.Part, parts)
  +w = {B.Work{cells, done, Nil{}, sold, wrong, lost} : B.Work}
  M.joined(H.sane(parts, raws(parts), next_work(w)), calms(n, 1n+t, parts, next_work(w)), M.left(H.sane(parts, raws(parts), w), calms(n, t, parts, w), h),
    calm_next(n, t, parts, cells, done, sold, wrong, lost, M.right(H.sane(parts, raws(parts), w), calms(n, t, parts, w), h)))
