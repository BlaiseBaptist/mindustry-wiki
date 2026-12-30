
# ---- What the lead does at its own update ----

def less(k: Nat, +parts: +List<B.Part>, +p: Maybe<&2, B.Part>, +i: Nat, +c: B.Cell) -> Bool:
  match k:
    case 0n:
      False{}
    case 1n+n:
      V.eye(full(parts, p, i, n), Some{c})

# It hands its item to block j, or it is one step nearer to that. (In the very first tick, before the power is on, it may also stay as it is.)
def Stepped(+parts: +List<B.Part>, +last: S.Pace, +j: Nat, +p: Maybe<&2, B.Part>, +i: Nat, +k: Nat, +warm: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{+c, +v}:
      M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v) || (less(k, parts, p, i, c) || (Bool.not(warm) && V.eye(full(parts, p, i, k), Some{c}))))

def Litm(+parts: +List<B.Part>, +last: S.Pace, +j: Nat, r: B.Moved) -> Data:
  match r:
    case B.Moved{+c, +v}:
      M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v))

def step_lit(r: B.Moved, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +p: Maybe<&2, B.Part>, +i: Nat, +k: Nat, +warm: Bool, h: Litm(parts, last, j, r)) -> Stepped(parts, last, j, p, i, k, warm, r):
  match r:
    case B.Moved{+c, +v}:
      W.or_left(lit(parts, last, List.get(&2, B.Part, parts, j), j, v), less(k, parts, p, i, c) || (Bool.not(warm) && V.eye(full(parts, p, i, k), Some{c})), h)

def step_less(+c: B.Cell, +v: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +p: Maybe<&2, B.Part>, +i: Nat, +k: Nat, +warm: Bool, +h: M.Yes(less(k, parts, p, i, c))) -> Stepped(parts, last, j, p, i, k, warm, B.Moved{c, v}):
  +b = {Bool.not(warm) && V.eye(full(parts, p, i, k), Some{c}) : Bool}
  W.or_right(lit(parts, last, List.get(&2, B.Part, parts, j), j, v), less(k, parts, p, i, c) || b, W.or_left(less(k, parts, p, i, c), b, h))

def step_same(+c: B.Cell, +v: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +p: Maybe<&2, B.Part>, +i: Nat, +k: Nat, +h: M.Yes(V.eye(full(parts, p, i, k), Some{c}))) -> Stepped(parts, last, j, p, i, k, False{}, B.Moved{c, v}):
  W.or_right(lit(parts, last, List.get(&2, B.Part, parts, j), j, v), less(k, parts, p, i, c) || V.eye(full(parts, p, i, k), Some{c}), W.or_right(less(k, parts, p, i, c), V.eye(full(parts, p, i, k), Some{c}), h))

# What stays true of block j while the lead goes on with its update.
def fault_lit(r: B.Moved, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +y: V.Eye, h: V.Moved_seen(r, V.Fault{}, y, j)) -> Litm(parts, last, j, r):
  match r:
    case B.Moved{+c, +v}:
      W.or_left(W.broken(v), V.placed(V.Somewhere{}, full(parts, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j))), j, v), h)

def sits_lit(r: B.Moved, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, h: V.Moved_seen(r, V.Sits{V.Somewhere{}}, full(parts, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j))), j)) -> Litm(parts, last, j, r):
  match r:
    case B.Moved{+c, +v}:
      W.or_right(W.broken(v), V.placed(V.Somewhere{}, full(parts, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j))), j, v), h)

def bear_clear(+parts: +List<B.Part>, +last: S.Pace, +p: Maybe<&2, B.Part>, +j: Nat, +k: Nat, +np: M.Yes(V.clear(parts, ready(parts, last, p, j)))) -> M.Yes(V.clear(parts, full(parts, p, j, k))):
  +a = Bool.not(V.overflow(List.get(&2, B.Part, parts, skip_part(p, j))))
  M.joined(a, True{}, M.left(a, V.swift(ready(parts, last, p, j)), np), {==})

def lit_move1(+b: M.Item, +q: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +v: B.Work, +last: S.Pace, +j: Nat, +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))),
  +h: M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v))) -> Litm(parts, last, j, B.move1(b, q, parts, t, ln, v)):
  +y = full(parts, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)))
  W.or_else(W.broken(v), V.placed(V.Somewhere{}, y, j, v), Litm(parts, last, j, B.move1(b, q, parts, t, ln, v)), h,
    x => fault_lit(B.move1(b, q, parts, t, ln, v), parts, last, j, y, V.move1_seen(b, q, parts, t, ln, v, V.Fault{}, y, j, bear_clear(parts, last, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)), np), x)),
    x => sits_lit(B.move1(b, q, parts, t, ln, v), parts, last, j, V.move1_seen(b, q, parts, t, ln, v, V.Sits{V.Somewhere{}}, y, j, bear_clear(parts, last, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)), np), x)))

def lit_move2(+b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +v: B.Work, +last: S.Pace, +j: Nat,
  +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +h: M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v))) -> Litm(parts, last, j, B.move2(b, q, c, r, speed, lim, parts, t, ln, v)):
  +y = full(parts, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)))
  W.or_else(W.broken(v), V.placed(V.Somewhere{}, y, j, v), Litm(parts, last, j, B.move2(b, q, c, r, speed, lim, parts, t, ln, v)), h,
    x => fault_lit(B.move2(b, q, c, r, speed, lim, parts, t, ln, v), parts, last, j, y, V.move2_seen(b, q, c, r, speed, lim, parts, t, ln, v, V.Fault{}, y, j, bear_clear(parts, last, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)), np), x)),
    x => sits_lit(B.move2(b, q, c, r, speed, lim, parts, t, ln, v), parts, last, j, V.move2_seen(b, q, c, r, speed, lim, parts, t, ln, v, V.Sits{V.Somewhere{}}, y, j, bear_clear(parts, last, List.get(&2, B.Part, parts, j), j, count(parts, last, List.get(&2, B.Part, parts, j)), np), x)))

# Handing to the next block of the trail, for whatever coal or sand.
def give_on(+parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +j: Nat, +w: B.Work, +l: M.Yes(S.lands(3n, parts, to, B.part_at(parts, to), dir, f, j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +r: M.Yes(H.raw(it)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))),
  +cf: M.Yes(V.fair(ready(parts, last, List.get(&2, B.Part, parts, j), j), f)), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Landed(3n, parts, last, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, j, w):
  land(3n, parts, last, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, j, w, l, ga, r, np, cf, fr, {==}, {==})

def Got(got: Maybe<&2, B.Work>, +parts: +List<B.Part>, +last: S.Pace, +j: Nat) -> Data:
  match got:
    case None{}:
      Empty
    case Some{+v}:
      M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v))

def sent_got(ok: Bool, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +j: Nat, +w: B.Work, +h: M.Yes(ok),
  +li: M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, w)))) -> Got(B.sent(ok, parts, t, to, dir, f, it, w), parts, last, j):
  match ok:
    case True{}:
      li
    case False{}:
      M.clash(h)

def give_got(+parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +j: Nat, +w: B.Work, x: Landed(3n, parts, last, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, j, w)) ->
    Got(B.give(parts, t, to, dir, f, it, w), parts, last, j):
  (+a, +b) = x
  sent_got(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it), parts, last, t, to, dir, f, it, j, w, a, b)

# ---- A belt that leads ----

def still_soon(k: Nat, +speed: U32, +p: U32) -> Bool:
  match k:
    case 0n:
      False{}
    case 1n+n:
      W.soon(n, speed, p)

# What becomes of the first item.
def Left(got: Maybe<&2, B.Work>, +k: Nat, +speed: U32, +p1: U32, +parts: +List<B.Part>, +last: S.Pace, +j: Nat) -> Data:
  match got:
    case None{}:
      M.Yes(still_soon(k, speed, p1))
    case Some{+v}:
      M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, v))

def got_left(got: Maybe<&2, B.Work>, +k: Nat, +speed: U32, +p1: U32, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, g: Got(got, parts, last, j)) -> Left(got, k, speed, p1, parts, last, j):
  match got:
    case None{}:
      Empty.absurd(M.Yes(still_soon(k, speed, p1)), g)
    case Some{+v}:
      g

def not_yet(k: Nat, +speed: U32, +p: U32, +e: {U32.is_le(M.one(), M.lead(p, speed, M.one())) == False{} : Bool}, +h: M.Yes(W.soon(k, speed, p))) -> M.Yes(still_soon(k, speed, M.lead(p, speed, M.one()))):
  match k:
    case 0n:
      %e : M.Yes(_)
      h
    case 1n++n2:
      %e : M.Yes(_ || W.soon(n2, speed, M.lead(p, speed, M.one())))
      h

def belt_left(end: Bool, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +to: Nat, +rot: Game.Rot, +it: M.Item, +j: Nat, +w: B.Work, +k: Nat, +speed: U32, +p: U32,
  +e: {U32.is_le(M.one(), M.lead(p, speed, M.one())) == end : Bool}, +h: M.Yes(W.soon(k, speed, p)), x: Landed(3n, parts, last, t, Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), rot, B.supply(i), it, j, w)) ->
    Left(B.exits(end, parts, t, B.Lane{i, Some{to}, rot}, it, w), k, speed, M.lead(p, speed, M.one()), parts, last, j):
  match end:
    case True{}:
      got_left(B.give(parts, t, Some{to}, rot, B.supply(i), it, w), k, speed, M.lead(p, speed, M.one()), parts, last, j, give_got(parts, last, t, Some{to}, rot, B.supply(i), it, j, w, x))
    case False{}:
      not_yet(k, speed, p, e, h)

def belt_part(speed: U32, armored: Bool, rot: Game.Rot, to: Nat) -> Maybe<&2, B.Part>:
  Some{B.Track{speed, armored, rot, Some{to}, False{}}}

def less_one(k: Nat, +parts: +List<B.Part>, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +a: M.Item, +p: U32, +low: U32, +h: M.Yes(still_soon(k, speed, p))) -> M.Yes(less(k, parts, belt_part(speed, arm, rot, to), i, B.Belt{M.One{a, p}, low, 0n})):
  match k:
    case 0n:
      h
    case 1n++n:
      h

def less_two(k: Nat, +parts: +List<B.Part>, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +low: U32, +h: M.Yes(still_soon(k, speed, p))) ->
    M.Yes(less(k, parts, belt_part(speed, arm, rot, to), i, B.Belt{M.Two{a, p, b, q}, low, 0n})):
  match k:
    case 0n:
      h
    case 1n++n:
      h

def less_three(k: Nat, +parts: +List<B.Part>, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +low: U32, +h: M.Yes(still_soon(k, speed, p))) ->
    M.Yes(less(k, parts, belt_part(speed, arm, rot, to), i, B.Belt{M.Three{a, p, b, q, c, r}, low, 0n})):
  match k:
    case 0n:
      h
    case 1n++n:
      h

def one_step(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +k: Nat, +warm: Bool, +g: Left(gone, k, speed, p, parts, last, j)) ->
    Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, B.one.go(gone, a, p, w)):
  match gone:
    case Some{+v}:
      step_lit(B.Moved{B.Belt{M.Empty{}, M.one(), 0n}, v}, parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, g)
    case None{}:
      step_less(B.Belt{M.One{a, p}, p, 0n}, w, parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, less_one(k, parts, speed, arm, rot, to, i, a, p, p, g))

def two_step(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +t: B.Tick, +ln: B.Lane, +w: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +k: Nat, +warm: Bool,
  +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +g: Left(gone, k, speed, p, parts, last, j)) ->
    Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, B.two.go(gone, a, p, b, q, speed, M.one(), parts, t, ln, w)):
  match gone:
    case Some{+v}:
      step_lit(B.move1(b, M.lead(q, speed, M.one()), parts, t, ln, v), parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, lit_move1(b, M.lead(q, speed, M.one()), parts, t, ln, v, last, j, np, g))
    case None{}:
      +q1 = M.follow(q, p, speed, M.one())
      step_less(B.Belt{M.Two{a, p, b, q1}, M.lower(p, q1), 0n}, w, parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, less_two(k, parts, speed, arm, rot, to, i, a, p, b, q1, M.lower(p, q1), g))

def three_step(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +t: B.Tick, +ln: B.Lane, +w: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +k: Nat, +warm: Bool,
  +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +g: Left(gone, k, speed, p, parts, last, j)) ->
    Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, B.three.go(gone, a, p, b, q, c, r, speed, M.one(), parts, t, ln, w)):
  match gone:
    case Some{+v}:
      step_lit(B.move2(b, M.lead(q, speed, M.one()), c, r, speed, M.one(), parts, t, ln, v), parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, lit_move2(b, M.lead(q, speed, M.one()), c, r, speed, M.one(), parts, t, ln, v, last, j, np, g))
    case None{}:
      +q1 = M.follow(q, p, speed, M.one())
      +r1 = M.follow(r, q1, speed, M.one())
      step_less(B.Belt{M.Three{a, p, b, q1, c, r1}, M.lower(M.lower(p, q1), r1), 0n}, w, parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, less_three(k, parts, speed, arm, rot, to, i, a, p, b, q1, c, r1, M.lower(M.lower(p, q1), r1), g))

def raw_ok(a: M.Item, +h: M.Yes(H.allow(Q.rawk(), a))) -> M.Yes(H.raw(a)):
  match a:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      h

def belt_step(load: M.Load, +low: U32, +nap: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +k: Nat, +warm: Bool,
  +h: M.Yes(V.nears(load, k, speed)), +rw: M.Yes(H.load_ok(Q.rawk(), load)), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), rot, B.supply(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, B.roll(load, nap, speed, M.one(), parts, t, B.Lane{i, Some{to}, rot}, w)):
  match load:
    case M.Empty{}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, warm, B.roll(M.Empty{}, nap, speed, M.one(), parts, t, B.Lane{i, Some{to}, rot}, w)), h)
    case M.One{+a, +p}:
      +p1 = M.lead(p, speed, M.one())
      one_step(B.leave(p1, parts, t, B.Lane{i, Some{to}, rot}, a, w), a, p1, w, parts, last, j, speed, arm, rot, to, i, k, warm,
        belt_left(U32.is_le(M.one(), p1), parts, last, t, i, to, rot, a, j, w, k, speed, p, {==}, h, give_on(parts, last, t, Some{to}, rot, B.supply(i), a, j, w, l, ga, raw_ok(a, rw), np, {==}, fr)))
    case M.Two{+a, +p, +b, +q}:
      +p1 = M.lead(p, speed, M.one())
      two_step(B.leave(p1, parts, t, B.Lane{i, Some{to}, rot}, a, w), a, p1, b, q, t, B.Lane{i, Some{to}, rot}, w, parts, last, j, speed, arm, rot, to, i, k, warm, np,
        belt_left(U32.is_le(M.one(), p1), parts, last, t, i, to, rot, a, j, w, k, speed, p, {==}, h, give_on(parts, last, t, Some{to}, rot, B.supply(i), a, j, w, l, ga, raw_ok(a, M.left(H.allow(Q.rawk(), a), H.allow(Q.rawk(), b), rw)), np, {==}, fr)))
    case M.Three{+a, +p, +b, +q, +c, +r}:
      +p1 = M.lead(p, speed, M.one())
      three_step(B.leave(p1, parts, t, B.Lane{i, Some{to}, rot}, a, w), a, p1, b, q, c, r, t, B.Lane{i, Some{to}, rot}, w, parts, last, j, speed, arm, rot, to, i, k, warm, np,
        belt_left(U32.is_le(M.one(), p1), parts, last, t, i, to, rot, a, j, w, k, speed, p, {==}, h, give_on(parts, last, t, Some{to}, rot, B.supply(i), a, j, w, l, ga, raw_ok(a, M.left(H.allow(Q.rawk(), a), H.allow(Q.rawk(), b) && H.allow(Q.rawk(), c), rw)), np, {==}, fr)))
