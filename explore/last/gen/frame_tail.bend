def Maybe_seen(got: Maybe<&2, B.Work>, +now: Mode, +y: Eye, +j: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+v}:
      M.Yes(seen(now, y, j, v))

def Moved_seen(r: B.Moved, +now: Mode, +y: Eye, +j: Nat) -> Data:
  match r:
    case B.Moved{c, +v}:
      M.Yes(seen(now, y, j, v))

def Sent_seen(got: Maybe<&2, B.Sent>, +now: Mode, +y: Eye, +j: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{B.Sent{turn, item, +v}}:
      M.Yes(seen(now, y, j, v))

def Passed_seen(r: B.Passed, +now: Mode, +y: Eye, +j: Nat) -> Data:
  match r:
    case B.Passed{rest, +v}:
      M.Yes(seen(now, y, j, v))

def sent_seen(ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Maybe_seen(B.sent(ok, parts, t, to, dir, f, it, w), now, y, j):
  match ok:
    case True{}:
      hand_seen(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, w, now, y, j, h, {==})
    case False{}:
      Unit{}

def give_seen(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Maybe_seen(B.give(parts, t, to, dir, f, it, w), now, y, j):
  sent_seen(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it), parts, t, to, dir, f, it, w, now, y, j, h)

def emit_seen(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Sent_seen(B.emit(got, parts, t, f, w), now, y, j):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{+k, +to, +dir, +item}}:
      hand_seen(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w, now, y, j, h, {==})

def unload_seen(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Sent_seen(B.unload(parts, t, me, near, turn, o, w), now, y, j):
  emit_seen(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, now, y, j, h)

# ---- Belts ----

def exits_seen(end: Bool, +parts: +List<B.Part>, +t: B.Tick, ln: B.Lane, +it: M.Item, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Maybe_seen(B.exits(end, parts, t, ln, it, w), now, y, j):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_seen(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, it, w, now, y, j, h)
    case False{}:
      Unit{}

def one_seen(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), g: Maybe_seen(gone, now, y, j)) ->
    Moved_seen(B.one.go(gone, a, p, w), now, y, j):
  match gone:
    case Some{+v}:
      g
    case None{}:
      h

def move1_seen(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.move1(a, p, parts, t, ln, w), now, y, j):
  one_seen(B.leave(p, parts, t, ln, a, w), a, p, w, now, y, j, h, exits_seen(U32.is_le(M.one(), p), parts, t, ln, a, w, now, y, j, h))

def two_seen(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), +g: Maybe_seen(gone, now, y, j)) -> Moved_seen(B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w), now, y, j):
  match gone:
    case Some{+v}:
      move1_seen(b, M.lead(q, speed, lim), parts, t, ln, v, now, y, j, g)
    case None{}:
      h

def move2_seen(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.move2(a, p, b, q, speed, lim, parts, t, ln, w), now, y, j):
  two_seen(B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, now, y, j, h, exits_seen(U32.is_le(M.one(), p), parts, t, ln, a, w, now, y, j, h))

def three_seen(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), +g: Maybe_seen(gone, now, y, j)) -> Moved_seen(B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w), now, y, j):
  match gone:
    case Some{+v}:
      move2_seen(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v, now, y, j, g)
    case None{}:
      h

def roll_seen(load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.roll(load, nap, speed, lim, parts, t, ln, w), now, y, j):
  match load:
    case M.Empty{}:
      h
    case M.One{+a, +p}:
      move1_seen(a, M.lead(p, speed, lim), parts, t, ln, w, now, y, j, h)
    case M.Two{+a, +p, +b, +q}:
      move2_seen(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, now, y, j, h)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      +p2 = M.lead(p, speed, lim)
      three_seen(B.leave(p2, parts, t, ln, a, w), a, p2, b, q, c, r, speed, lim, parts, t, ln, w, now, y, j, h, exits_seen(U32.is_le(M.one(), p2), parts, t, ln, a, w, now, y, j, h))

# ---- Smelters ----

def crafted_seen(out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Sent_seen(out, now, y, j)) -> Moved_seen(B.crafted(out, coal, sand, made, progress, turn, w), now, y, j):
  match out:
    case Some{B.Sent{k, item, +v}}:
      g
    case None{}:
      h

def heat_seen(unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w), now, y, j):
  match unfinished:
    case True{}:
      h
    case False{}:
      crafted_seen(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, M.within((progress - full : U32)), turn, w, now, y, j, h,
        unload_seen(parts, t, me, near, turn, B.silicon_only(), w, now, y, j, h))

def cook_seen(ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w), now, y, j):
  match ready coal sand:
    case True{} 0n s:
      h
    case True{} 1n+c 0n:
      h
    case True{} 1n+c 1n:
      h
    case True{} 1n++c 2n++s:
      +p = M.rounded((progress + gain : U32))
      heat_seen(U32.is_lt(p, full), c, s, made, p, full, turn, parts, t, me, near, w, now, y, j, h)
    case False{} c s:
      h

def dumped_seen(out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Sent_seen(out, now, y, j)) -> Moved_seen(B.dumped(out, coal, sand, made, progress, turn, w), now, y, j):
  match out:
    case Some{B.Sent{k, item, +v}}:
      g
    case None{}:
      h

def dump_seen(fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, r: B.Moved, +now: Mode, +y: Eye, +j: Nat, +h: Moved_seen(r, now, y, j)) ->
    Moved_seen(B.dump(fire, parts, t, me, near, r), now, y, j):
  match fire:
    case False{}:
      h
    case True{}:
      match r:
        case B.Moved{B.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +w}:
          dumped_seen(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, progress, turn, w, now, y, j, h,
            unload_seen(parts, t, me, near, turn, B.silicon_only(), w, now, y, j, h))
        case B.Moved{B.Smelt{coal, sand, 0n, progress, turn}, w}:
          h
        case B.Moved{B.Belt{z0, z1, z2}, w}:
          h
        case B.Moved{B.Held{z0, z1, z2, z3, z4, z5, z6}, w}:
          h
        case B.Moved{B.Lanes{z0, z1, z2, z3, z4}, w}:
          h
        case B.Moved{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, w}:
          h
        case B.Moved{B.Flips{z0, z1, z2, z3}, w}:
          h
        case B.Moved{B.Lift{z0, z1, z2}, w}:
          h
        case B.Moved{B.Tray{z0, z1, z2, z3, z4, z5}, w}:
          h
        case B.Moved{B.Still{}, w}:
          h

# ---- Routers, junctions, bridges ----

def hub_send_seen(go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat,
  +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w), now, y, j):
  match go:
    case True{}:
      hand_seen(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w, now, y, j, h, {==})
    case False{}:
      h

def hub_go_seen(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w), now, y, j):
  match got:
    case None{}:
      h
    case Some{B.Found{+k, +to, +dir, it}}:
      hub_send_seen(Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w, now, y, j, h)

def hub_seen(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w), now, y, j):
  match held:
    case None{}:
      h
    case Some{+i}:
      hub_go_seen(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))),
        parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w, now, y, j, h)

def ripe_seen(ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Maybe_seen(B.ripe_give(ripe, parts, t, to, dir, f, item, w), now, y, j):
  match ripe:
    case True{}:
      give_seen(parts, t, to, dir, f, item, w, now, y, j, h)
    case False{}:
      Unit{}

def lane_go_seen(got: Maybe<&2, B.Work>, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), g: Maybe_seen(got, now, y, j)) ->
    Passed_seen(B.lane_go(got, item, age, rest, w), now, y, j):
  match got:
    case Some{+v}:
      g
    case None{}:
      h

def lane_seen(l: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Passed_seen(B.lane(l, wait, parts, t, to, dir, f, w), now, y, j):
  match l:
    case Nil{}:
      h
    case Con{B.Parcel{+item, +age}, +rest}:
      lane_go_seen(B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, now, y, j, h, ripe_seen(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, now, y, j, h))

def cross_s_seen(ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick, +now: Mode, +y: Eye, +j: Nat, h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_s(ps, e, n, w, t), now, y, j):
  match ps:
    case B.Passed{s, +v}:
      h

def cross_w_seen(ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +now: Mode, +y: Eye, +j: Nat, +h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_w(ps, e, n, s, parts, t, me, near), now, y, j):
  match ps:
    case B.Passed{+w, +v}:
      cross_s_seen(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v), e, n, w, t, now, y, j,
        lane_seen(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v, now, y, j, h))

def cross_n_seen(ps: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +now: Mode, +y: Eye, +j: Nat, +h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_n(ps, e, w, s, parts, t, me, near), now, y, j):
  match ps:
    case B.Passed{+n, +v}:
      cross_w_seen(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v), e, n, s, parts, t, me, near, now, y, j,
        lane_seen(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v, now, y, j, h))

def cross_e_seen(ps: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +now: Mode, +y: Eye, +j: Nat, +h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_e(ps, n, w, s, parts, t, me, near), now, y, j):
  match ps:
    case B.Passed{+e, +v}:
      cross_n_seen(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v), e, w, s, parts, t, me, near, now, y, j,
        lane_seen(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v, now, y, j, h))

def cross_seen(+e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, v))) ->
    Moved_seen(B.cross(e, n, w, s, parts, t, me, near, v), now, y, j):
  cross_e_seen(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near, now, y, j,
    lane_seen(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v, now, y, j, h))

def bridge_out_seen(beat: Bool, +l: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Passed_seen(B.bridge_out(beat, l, parts, t, me, to, dir, w), now, y, j):
  match beat:
    case True{}:
      lane_seen(l, 74n, parts, t, Some{to}, dir, B.linked(me), w, now, y, j, h)
    case False{}:
      h

def bridge_done_seen(ps: B.Passed, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +now: Mode, +y: Eye, +j: Nat, h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.bridge_done(ps, sand, coal, silicon, take, turn), now, y, j):
  match ps:
    case B.Passed{rest, +v}:
      h

def bridge_seen(tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.bridge(tk, buffer, turn, parts, t, me, to, dir, w), now, y, j):
  match tk:
    case B.Taken{+item, +sand, +coal, +silicon, +take}:
      bridge_done_seen(B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w), sand, coal, silicon, take, turn, now, y, j,
        bridge_out_seen(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w, now, y, j, h))

def phase_back_seen(got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Maybe_seen(got, now, y, j)) -> Moved_seen(B.phase_back(got, i, sand, coal, silicon, take, turn, count, w), now, y, j):
  match got:
    case Some{+v}:
      g
    case None{}:
      h

def phase_sent_seen(tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.phase_sent(tk, count, turn, parts, t, me, to, dir, w), now, y, j):
  match tk:
    case B.Taken{item, +sand, +coal, +silicon, +take}:
      match item:
        case None{}:
          h
        case Some{+i}:
          phase_back_seen(B.give(parts, t, Some{to}, dir, B.linked(me), i, w), i, sand, coal, silicon, take, turn, count, w, now, y, j, h,
            give_seen(parts, t, Some{to}, dir, B.linked(me), i, w, now, y, j, h))

def phase_go_seen(go: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.phase_go(go, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w), now, y, j):
  match go:
    case False{}:
      h
    case True{}:
      phase_sent_seen(B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, now, y, j, h)

def out_go_seen(s: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Sent_seen(s, now, y, j)) -> Moved_seen(B.out_go(s, sand, coal, silicon, take, turn, buffer, count, w), now, y, j):
  match s:
    case None{}:
      h
    case Some{B.Sent{k, item, +v}}:
      g

def span_seen(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w), now, y, j):
  match to:
    case None{}:
      +o = {B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}} : B.Offer}
      out_go_seen(B.unload(parts, t, me, near, turn, o, w), sand, coal, silicon, take, turn, buffer, count, w, now, y, j, h, unload_seen(parts, t, me, near, turn, o, w, now, y, j, h))
    case Some{B.Way{+k, +d}}:
      match phase:
        case False{}:
          bridge_seen(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, k, d, w, now, y, j, h)
        case True{}:
          +n = {Nat.add(count, M.ones(B.warm_of(t) && (powered && had))) : Nat}
          phase_go_seen(Nat.is_le(2n, n), n, take, sand, coal, silicon, turn, parts, t, me, k, d, w, now, y, j, h)

# ---- Unloaders ----

# What an unloader takes from is no belt and no bridge.
def less_seen(cell: Maybe<&2, B.Cell>, +item: M.Item, +v: B.Work, +from: Nat, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, v)),
  +ec: {cell == List.get(&2, B.Cell, B.cells_of(v), from) : Maybe<&2, B.Cell>}) -> M.Yes(seen(now, y, j, B.stored(B.less_one(cell, item), False{}, Some{from}, v))):
  match cell:
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      match item:
        case M.Coal{}:
          dull_seen(v, now, y, from, B.Smelt{z0, z1, z2, z3, z4}, B.Smelt{Nat.sub(z0, 1n), z1, z2, z3, z4}, j, h, ec, {==})
        case M.Sand{}:
          dull_seen(v, now, y, from, B.Smelt{z0, z1, z2, z3, z4}, B.Smelt{z0, Nat.sub(z1, 1n), z2, z3, z4}, j, h, ec, {==})
        case M.Silicon{}:
          dull_seen(v, now, y, from, B.Smelt{z0, z1, z2, z3, z4}, B.Smelt{z0, z1, Nat.sub(z2, 1n), z3, z4}, j, h, ec, {==})
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      dull_seen(v, now, y, from, B.Tray{z0, z1, z2, z3, z4, z5}, B.Tray{z0, Nat.sub(z1, 1n), Nat.is_lt(1n, z1), z3, z4, z5}, j, h, ec, {==})
    case None{}:
      lose_seen(v, now, y, j, h)
    case Some{B.Belt{z0, z1, z2}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Lanes{z0, z1, z2, z3, z4}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Flips{z0, z1, z2, z3}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Lift{z0, z1, z2}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Still{}}:
      lose_seen(v, now, y, j, h)

def lifted_seen(got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +at: U32, +full: U32, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  +g: Maybe_seen(got, now, y, j)) -> Moved_seen(B.lifted(got, from, to, item, sorted, at, full, w), now, y, j):
  match got:
    case None{}:
      lose_seen(w, now, y, j, h)
    case Some{+v}:
      less_seen(List.get(&2, B.Cell, B.cells_of(v), from), item, v, from, now, y, j, g, {==})

def moving_seen(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +at: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.moving(yes, to, dir, from, item, sorted, at, full, parts, t, me, w), now, y, j):
  match yes:
    case True{}:
      lifted_seen(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, at, full, w, now, y, j, h, give_seen(parts, t, Some{to}, dir, B.plain(me), item, w, now, y, j, h))
    case False{}:
      h

def move_seen(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +at: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.move(to, from, item, sorted, at, full, parts, t, me, w), now, y, j):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_seen(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, at, full, parts, t, me, w, now, y, j, h)
    case None{} from:
      h
    case Some{B.Stat{a, b, c, d, e, f}} None{}:
      h

def act_seen(c: Maybe<&2, B.Chosen>, +at: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.act(c, at, full, last, ps, parts, t, me, w), now, y, j):
  match c:
    case None{}:
      h
    case Some{B.Chosen{+item, +ss}}:
      +sorted = B.sort(B.bump(ss), Nil{})
      move_seen(B.first_taker(sorted), B.last_giver(sorted), item, sorted, at, full, parts, t, me, w, now, y, j, h)

def lifting_seen(few: Bool, wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +at: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.lifting(few, wait, set, timer, at, full, last, ps, parts, t, me, w), now, y, j):
  match few wait:
    case True{} wait:
      h
    case False{} True{}:
      h
    case False{} False{}:
      act_seen(B.choose(set, last, ps, parts, B.cells_of(w), me), at, full, last, ps, parts, t, me, w, now, y, j, h)

def lifter_seen(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.lifter(set, unit, full, timer, last, ps, parts, t, me, w), now, y, j):
  +at = {(timer + unit : U32) : U32}
  lifting_seen(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(at, full), set, timer, at, full, last, ps, parts, t, me, w, now, y, j, h)

# ---- Plastanium conveyors ----

def tray_done_seen(done: Bool, +last: Maybe<&2, M.Item>, +left: Nat, +k: Nat, +v: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +p: Nat, +now: Mode, +y: Eye, +j: Nat,
  +g: M.Yes(seen(now, y, j, v)), more: @k2:Nat -> @v2:B.Work -> M.Yes(seen(now, y, j, v2)) -> Moved_seen(B.pour_out(p, last, left, k2, parts, t, i, near, v2), now, y, j)) ->
    Moved_seen(B.tray_done(done, k, v, k2 => v2 => B.pour_out(p, last, left, k2, parts, t, i, near, v2)), now, y, j):
  match done:
    case True{}:
      g
    case False{}:
      more(k, v, g)

def poured_seen(out: Maybe<&2, B.Sent>, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +p: Nat, +now: Mode, +y: Eye, +j: Nat,
  +h: M.Yes(seen(now, y, j, w)), +g: Sent_seen(out, now, y, j),
  more: @k2:Nat -> @v2:B.Work -> M.Yes(seen(now, y, j, v2)) -> Moved_seen(B.pour_out(p, last, Nat.sub(count, 1n), k2, parts, t, i, near, v2), now, y, j)) ->
    Moved_seen(B.poured(out, last, count, turn, w, k2 => v2 => B.pour_out(p, last, Nat.sub(count, 1n), k2, parts, t, i, near, v2)), now, y, j):
  match out:
    case None{}:
      h
    case Some{B.Sent{+k, item, +v}}:
      tray_done_seen(Nat.is_eq(count, 1n), last, Nat.sub(count, 1n), k, v, parts, t, i, near, p, now, y, j, g, more)

def pour_out_seen(fuel: Nat, +last: Maybe<&2, M.Item>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +now: Mode, +y: Eye, +j: Nat) ->
    @count:Nat -> @turn:Nat -> @w:B.Work -> M.Yes(seen(now, y, j, w)) -> Moved_seen(B.pour_out(fuel, last, count, turn, parts, t, i, near, w), now, y, j):
  match fuel:
    case 0n:
      count => turn => w => h => h
    case 1n++p:
      +count => +turn => +w => +h => poured_seen(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), last, count, turn, w, parts, t, i, near, p, now, y, j, h,
        unload_seen(parts, t, i, near, turn, B.tray_offer(last), w, now, y, j, h), pour_out_seen(p, last, parts, t, i, near, now, y, j, Nat.sub(count, 1n)))

def tray_seen(full2: Bool, +d2: B.Dock, +f2: Maybe<&2, Nat>, +n2: +List<B.Way>, +k: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work, +l2: Maybe<&2, M.Item>, +c2: Nat, +cool2: Nat, +warm2: Nat, +t2: Nat,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), +ec: {Some{B.Tray{l2, c2, full2, cool2, warm2, t2}} == List.get(&2, B.Cell, B.cells_of(w), k) : Maybe<&2, B.Cell>}) ->
    Moved_seen(B.pass_to(Some{k}, Some{B.Stack{d2, f2, n2}}, Some{B.Tray{l2, c2, full2, cool2, warm2, t2}}, last, count, warm, turn, w), now, y, j):
  match full2:
    case True{}:
      h
    case False{}:
      dull_seen(w, now, y, k, B.Tray{l2, c2, False{}, cool2, warm2, t2}, B.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2}, j, h, ec, {==})

