
# ---- Any block that leads ----

def lead_belt(c: B.Cell, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat,
  +h: M.Yes(V.eye(full(parts, belt_part(speed, arm, rot, to), i, k), Some{c})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, B.Track{speed, arm, rot, Some{to}, False{}}, Q.rawm(), c)), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), rot, B.supply(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), c, parts, t, i, w)):
  match c:
    case B.Belt{+load, +low, +nap}:
      belt_step(load, low, nap, parts, last, t, i, j, w, speed, arm, rot, to, k, B.warm_of(t), M.right(Nat.is_eq(nap, 0n), V.nears(load, k, speed), h), cl, l, ga, np, fr)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w)), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, parts, t, i, w)), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Flips{z0, z1, z2, z3}, parts, t, i, w)), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Lift{z0, z1, z2}, parts, t, i, w)), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w)), h)
    case B.Still{}:
      H.no_yes(Stepped(parts, last, j, belt_part(speed, arm, rot, to), i, k, B.warm_of(t), B.update(belt_part(speed, arm, rot, to), B.Still{}, parts, t, i, w)), h)

def lead_hub(c: B.Cell, +to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat,
  +h: M.Yes(V.eye(full(parts, hub_part(to, dir, more), i, k), Some{c})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, B.Hub{B.Way{to, dir} <> more}, Q.rawm(), c)), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), c, parts, t, i, w)):
  match c:
    case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
      hub_all(held, from, gate, age, sand, coal, silicon, parts, last, t, i, j, w, to, dir, more, k, B.warm_of(t), h, cl, l, ga, np, fr)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Belt{z0, z1, z2}, parts, t, i, w)), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, parts, t, i, w)), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Flips{z0, z1, z2, z3}, parts, t, i, w)), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Lift{z0, z1, z2}, parts, t, i, w)), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w)), h)
    case B.Still{}:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, B.warm_of(t), B.update(hub_part(to, dir, more), B.Still{}, parts, t, i, w)), h)

def no_sil(+coal: Nat, +sand: Nat, +silicon: Nat, +h: M.Yes(H.store_ok(Q.rawk(), coal, sand, silicon))) -> M.Yes(H.imp(H.some(silicon), False{})):
  +a = H.imp(H.some(coal), True{})
  +b = H.imp(H.some(sand), True{})
  +c = H.imp(H.some(silicon), False{})
  M.right(b, c, M.right(a, b && c, h))

def lead_span(c: B.Cell, +to: Nat, +dir: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat,
  +h: M.Yes(V.eye(full(parts, span_part(to, dir, open, near), i, k), Some{c})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, B.Span{True{}, True{}, Some{B.Way{to, dir}}, open, near}, Q.rawm(), c)), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.linked(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), c, parts, t, i, w)):
  match c:
    case B.Stock{+sand, +coal, +silicon, +take, 0n, +buffer, +count, +had}:
      +a = V.loaded(sand, coal)
      +b = Nat.is_le(2n, Nat.add(k, Nat.add(count, M.ones(had))))
      phase_step(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && had))), B.warm_of(t), had, count, take, sand, coal, silicon, parts, last, t, i, j, w, to, dir, open, near, k, {==}, M.left(a, b, h), M.right(a, b, h), no_sil(coal, sand, silicon, M.left(H.store_ok(Q.rawk(), coal, sand, silicon), H.queue_ok(Q.rawk(), buffer), cl)), l, ga, np, fr)
    case B.Stock{+sand, +coal, +silicon, +take, 1n++turn, +buffer, +count, +had}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Stock{sand, coal, silicon, take, 1n+turn, buffer, count, had}, parts, t, i, w)), h)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Belt{z0, z1, z2}, parts, t, i, w)), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w)), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Flips{z0, z1, z2, z3}, parts, t, i, w)), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Lift{z0, z1, z2}, parts, t, i, w)), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w)), h)
    case B.Still{}:
      H.no_yes(Stepped(parts, last, j, span_part(to, dir, open, near), i, k, B.warm_of(t), B.update(span_part(to, dir, open, near), B.Still{}, parts, t, i, w)), h)

def lead_end(c: B.Cell, +phase: Bool, +powered: Bool, +to: Nat, +dir: Game.Rot, +open: B.Sides, +more: +List<B.Way>, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat,
  +h: M.Yes(V.eye(full(parts, end_part(phase, powered, open, to, dir, more), i, k), Some{c})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, B.Span{phase, powered, None{}, open, B.Way{to, dir} <> more}, Q.rawm(), c)), +op: M.Yes(B.bit(open, dir)), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), c, parts, t, i, w)):
  match c:
    case B.Stock{+sand, +coal, +silicon, +take, 0n, +buffer, +count, +had}:
      end_step(phase, powered, sand, coal, silicon, take, buffer, count, parts, last, t, i, j, w, to, dir, open, more, k, B.warm_of(t), M.left(V.loaded(sand, coal), Nat.is_le(2n, Nat.add(7n, Nat.add(count, M.ones(had)))), h), op,
        give_on(parts, last, t, Some{to}, dir, B.plain(i), lead_item(B.has(sand)), j, w, l, ga, lead_raw(B.has(sand)), np, {==}, fr))
    case B.Stock{+sand, +coal, +silicon, +take, 1n++turn, +buffer, +count, +had}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Stock{sand, coal, silicon, take, 1n+turn, buffer, count, had}, parts, t, i, w)), h)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Belt{z0, z1, z2}, parts, t, i, w)), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w)), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w)), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Flips{z0, z1, z2, z3}, parts, t, i, w)), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Lift{z0, z1, z2}, parts, t, i, w)), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w)), h)
    case B.Still{}:
      H.no_yes(Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, B.warm_of(t), B.update(end_part(phase, powered, open, to, dir, more), B.Still{}, parts, t, i, w)), h)

def lead_step(p: B.Part, +far: Nat, +c: B.Cell, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat, +ro: M.Yes(S.hands(far, parts, Some{p}, i, j)),
  +h: M.Yes(V.eye(full(parts, Some{p}, i, k), Some{c})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, p, Q.rawm(), c)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, Some{p}, i, k, B.warm_of(t), B.update(Some{p}, c, parts, t, i, w)):
  match p:
    case B.Track{+speed, +arm, +rot, Some{+to}, False{}}:
      lead_belt(c, speed, arm, rot, to, parts, last, t, i, j, w, k, h, cl, M.right(S.quick(S.soonest(far, 0n, speed), speed), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), rot, B.supply(i), j), ro), ga, np, fr)
    case B.Hub{Con{B.Way{+to, +dir}, +more}}:
      lead_hub(c, to, dir, more, parts, last, t, i, j, w, k, h, cl, M.right(Bool.not(S.is_over(List.get(&2, B.Part, parts, to))), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j), ro), ga, np, fr)
    case B.Span{True{}, True{}, Some{B.Way{+to, +dir}}, +open, +near}:
      lead_span(c, to, dir, open, near, parts, last, t, i, j, w, k, h, cl, ro, ga, np, fr)
    case B.Span{+phase, +powered, None{}, +open, Con{B.Way{+to, +dir}, +more}}:
      lead_end(c, phase, powered, to, dir, open, more, parts, last, t, i, j, w, k, h, cl, M.left(B.bit(open, dir), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j), ro),
        M.right(B.bit(open, dir), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j), ro), ga, np, fr)
    case B.Track{+speed, +arm, +rot, None{}, +al}:
      H.no_yes(Stepped(parts, last, j, Some{B.Track{speed, arm, rot, None{}, al}}, i, k, B.warm_of(t), B.update(Some{B.Track{speed, arm, rot, None{}, al}}, c, parts, t, i, w)), ro)
    case B.Track{+speed, +arm, +rot, Some{+to}, True{}}:
      H.no_yes(Stepped(parts, last, j, Some{B.Track{speed, arm, rot, Some{to}, True{}}}, i, k, B.warm_of(t), B.update(Some{B.Track{speed, arm, rot, Some{to}, True{}}}, c, parts, t, i, w)), ro)
    case B.Hub{Nil{}}:
      H.no_yes(Stepped(parts, last, j, Some{B.Hub{Nil{}}}, i, k, B.warm_of(t), B.update(Some{B.Hub{Nil{}}}, c, parts, t, i, w)), ro)
    case B.Span{True{}, False{}, Some{+way}, +open, +near}:
      H.no_yes(Stepped(parts, last, j, Some{B.Span{True{}, False{}, Some{way}, open, near}}, i, k, B.warm_of(t), B.update(Some{B.Span{True{}, False{}, Some{way}, open, near}}, c, parts, t, i, w)), ro)
    case B.Span{False{}, +powered, Some{+way}, +open, +near}:
      H.no_yes(Stepped(parts, last, j, Some{B.Span{False{}, powered, Some{way}, open, near}}, i, k, B.warm_of(t), B.update(Some{B.Span{False{}, powered, Some{way}, open, near}}, c, parts, t, i, w)), ro)
    case B.Span{+phase, +powered, None{}, +open, Nil{}}:
      H.no_yes(Stepped(parts, last, j, Some{B.Span{phase, powered, None{}, open, Nil{}}}, i, k, B.warm_of(t), B.update(Some{B.Span{phase, powered, None{}, open, Nil{}}}, c, parts, t, i, w)), ro)
    case B.Oven{+q0, +q1, +q2, +q3}:
      H.no_yes(Stepped(parts, last, j, Some{B.Oven{q0, q1, q2, q3}}, i, k, B.warm_of(t), B.update(Some{B.Oven{q0, q1, q2, q3}}, c, parts, t, i, w)), ro)
    case B.Cross{+q0}:
      H.no_yes(Stepped(parts, last, j, Some{B.Cross{q0}}, i, k, B.warm_of(t), B.update(Some{B.Cross{q0}}, c, parts, t, i, w)), ro)
    case B.Gate{+q0, +q1, +q2}:
      H.no_yes(Stepped(parts, last, j, Some{B.Gate{q0, q1, q2}}, i, k, B.warm_of(t), B.update(Some{B.Gate{q0, q1, q2}}, c, parts, t, i, w)), ro)
    case B.Lifter{+q0, +q1, +q2}:
      H.no_yes(Stepped(parts, last, j, Some{B.Lifter{q0, q1, q2}}, i, k, B.warm_of(t), B.update(Some{B.Lifter{q0, q1, q2}}, c, parts, t, i, w)), ro)
    case B.Stack{+q0, +q1, +q2}:
      H.no_yes(Stepped(parts, last, j, Some{B.Stack{q0, q1, q2}}, i, k, B.warm_of(t), B.update(Some{B.Stack{q0, q1, q2}}, c, parts, t, i, w)), ro)
    case B.Sink{}:
      H.no_yes(Stepped(parts, last, j, Some{B.Sink{}}, i, k, B.warm_of(t), B.update(Some{B.Sink{}}, c, parts, t, i, w)), ro)
    case B.Fixed{}:
      H.no_yes(Stepped(parts, last, j, Some{B.Fixed{}}, i, k, B.warm_of(t), B.update(Some{B.Fixed{}}, c, parts, t, i, w)), ro)

# ---- A block of the trail that holds nothing ----

# Its own update changes nothing but its own cell, and it stays ready.
def Idle(r: B.Moved, +w: B.Work, +y: V.Eye) -> Data:
  match r:
    case B.Moved{+c, +v}:
      M.Both(M.Yes(V.eye(y, Some{c})), {v == w : B.Work})

# No linked bridge, whose items take their time.
def plain_part(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Span{False{}, powered, Some{way}, open, near}}:
      False{}
    case o:
      True{}

def none3(ok: Bool, +a: Bool, +b: Bool, +c: Bool) -> {B.first3(ok && (False{} && a), ok && (False{} && b), ok && (False{} && c)) == None{} : Maybe<&2, M.Item>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def nothing() -> B.Offer:
  B.Offer{False{}, False{}, False{}, B.all_sides(), None{}}

def none_due(now: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides, way: B.Way) -> {B.due(now, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}, way) == None{} : Maybe<&2, M.Item>}:
  match now way:
    case True{} B.Way{+to, +dir}:
      +p = List.get(&2, B.Part, parts, to)
      +c = List.get(&2, B.Cell, cells, to)
      none3(B.bit(open, dir) && True{}, B.accepts(3n, parts, cells, Some{to}, p, c, dir, f, M.Sand{}), B.accepts(3n, parts, cells, Some{to}, p, c, dir, f, M.Coal{}), B.accepts(3n, parts, cells, Some{to}, p, c, dir, f, M.Silicon{}))
    case False{} way:
      {==}

def none_seek(ways: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides) ->
    {B.seek(ways, n, turn, late, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}) == None{} : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      +o = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
      %Equal.sym(Maybe<&2, M.Item>, B.due(Bool.not(Bool.xor(Nat.is_le(turn, n), late)), parts, cells, f, o, way), None{}, none_due(Bool.not(Bool.xor(Nat.is_le(turn, n), late)), parts, cells, f, open, way)) :
        {B.found(_, way, n, u => B.seek(r, 1n+n, turn, late, parts, cells, f, o)) == None{} : Maybe<&2, B.Found>}
      none_seek(r, 1n+n, turn, late, parts, cells, f, open)

def none_scan(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides) -> {B.scan(ways, turn, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}) == None{} : Maybe<&2, B.Found>}:
  +o = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
  %Equal.sym(Maybe<&2, B.Found>, B.seek(ways, 0n, turn, True{}, parts, cells, f, o), None{}, none_seek(ways, 0n, turn, True{}, parts, cells, f, open)) : {B.or_early(_, ways, turn, parts, cells, f, o) == None{} : Maybe<&2, B.Found>}
  none_seek(ways, 0n, turn, False{}, parts, cells, f, open)

def idle_phase(now: Bool, take: M.Item, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +h: M.Yes(Nat.is_eq(turn, 0n))) ->
    Idle(B.phase_go(now, count, take, 0n, 0n, 0n, turn, parts, t, i, to, dir, w), w, V.Unused{1n, k, speed, skip}):
  match now take:
    case False{} +take:
      (h, {==})
    case True{} M.Sand{}:
      (h, {==})
    case True{} M.Coal{}:
      (h, {==})
    case True{} M.Silicon{}:
      (h, {==})

def idle_belt(c: B.Cell, +q0: U32, +q1: Bool, +q2: Game.Rot, +q3: Maybe<&2, Nat>, +q4: Bool, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{0n, k, speed, skip}, Some{c}))) ->
    Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, c, parts, t, i, w), w, V.Unused{0n, k, speed, skip}):
  match c:
    case B.Belt{M.Empty{}, +low, +nap}:
      ({==}, {==})
    case B.Belt{M.One{+a, +x}, +low, +nap}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Belt{M.One{a, x}, low, nap}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), va)
    case B.Belt{M.Two{+a, +x, +b, +z}, +low, +nap}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Belt{M.Two{a, x, b, z}, low, nap}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), va)
    case B.Belt{M.Three{+a, +x, +b, +z, +e, +r}, +low, +nap}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Belt{M.Three{a, x, b, z, e, r}, low, nap}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), va)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Flips{z0, z1, z2, z3}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Lift{z0, z1, z2}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)
    case B.Still{}:
      H.no_yes(Idle(B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Still{}, parts, t, i, w), w, V.Unused{0n, k, speed, skip}), h)

def idle_hub(c: B.Cell, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{2n, k, speed, skip}, Some{c}))) ->
    Idle(B.update(Some{B.Hub{near}}, c, parts, t, i, w), w, V.Unused{2n, k, speed, skip}):
  match c:
    case B.Held{None{}, +from, +gate, +age, +sand, +coal, +silicon}:
      (h, {==})
    case B.Held{Some{+x}, +from, +gate, +age, +sand, +coal, +silicon}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Held{Some{x}, from, gate, age, sand, coal, silicon}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), va)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Belt{z0, z1, z2}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Flips{z0, z1, z2, z3}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Lift{z0, z1, z2}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)
    case B.Still{}:
      H.no_yes(Idle(B.update(Some{B.Hub{near}}, B.Still{}, parts, t, i, w), w, V.Unused{2n, k, speed, skip}), h)

def idle_span(c: B.Cell, +powered: Bool, +to: Nat, +dir: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{1n, k, speed, skip}, Some{c}))) ->
    Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, c, parts, t, i, w), w, V.Unused{1n, k, speed, skip}):
  match c:
    case B.Stock{0n, 0n, 0n, +take, +turn, +buffer, +count, +had}:
      +n = Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))
      idle_phase(Nat.is_le(2n, n), take, n, turn, parts, t, i, to, dir, w, k, speed, skip, h)
    case B.Stock{1n++a, +b, +e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Stock{1n+a, b, e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Stock{0n, 1n++b, +e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Stock{0n, 1n+b, e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Stock{0n, 0n, 1n++e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Stock{0n, 0n, 1n+e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Belt{z0, z1, z2}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Flips{z0, z1, z2, z3}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Lift{z0, z1, z2}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Still{}:
      H.no_yes(Idle(B.update(Some{B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}}, B.Still{}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)

def idle_end(c: B.Cell, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{1n, k, speed, skip}, Some{c}))) ->
    Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, c, parts, t, i, w), w, V.Unused{1n, k, speed, skip}):
  match c:
    case B.Stock{0n, 0n, 0n, +take, +turn, +buffer, +count, +had}:
      +o = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
      %Equal.sym(Maybe<&2, B.Found>, B.scan(near, turn, parts, B.cells_of(w), B.plain(i), o), None{}, none_scan(near, turn, parts, B.cells_of(w), B.plain(i), open)) :
        Idle(B.out_go(B.emit(_, parts, t, B.plain(i), w), 0n, 0n, 0n, take, turn, buffer, count, w), w, V.Unused{1n, k, speed, skip})
      (h, {==})
    case B.Stock{1n++a, +b, +e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Stock{1n+a, b, e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Stock{0n, 1n++b, +e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Stock{0n, 1n+b, e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Stock{0n, 0n, 1n++e, +take, +turn, +buffer, +count, +had}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Stock{0n, 0n, 1n+e, take, turn, buffer, count, had}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), va)
    case B.Belt{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Belt{z0, z1, z2}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Flips{z0, z1, z2, z3}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Lift{+z0, +z1, +z2}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Lift{z0, z1, z2}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)
    case B.Still{}:
      H.no_yes(Idle(B.update(Some{B.Span{phase, powered, None{}, open, near}}, B.Still{}, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), h)

def idle_step(p: B.Part, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +pl: M.Yes(plain_part(Some{p})), +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{kind_part(Some{p}), k, speed, skip}, Some{c}))) ->
    Idle(B.update(Some{p}, c, parts, t, i, w), w, V.Unused{kind_part(Some{p}), k, speed, skip}):
  match p:
    case B.Track{+q0, +q1, +q2, +q3, +q4}:
      idle_belt(c, q0, q1, q2, q3, q4, parts, t, i, w, k, speed, skip, va, h)
    case B.Hub{+near}:
      idle_hub(c, near, parts, t, i, w, k, speed, skip, va, h)
    case B.Span{True{}, +powered, Some{B.Way{+to, +dir}}, +open, +near}:
      idle_span(c, powered, to, dir, open, near, parts, t, i, w, k, speed, skip, va, h)
    case B.Span{+phase, +powered, None{}, +open, +near}:
      idle_end(c, phase, powered, open, near, parts, t, i, w, k, speed, skip, va, h)
    case B.Span{False{}, +powered, Some{+way}, +open, +near}:
      H.no_yes(Idle(B.update(Some{B.Span{False{}, powered, Some{way}, open, near}}, c, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), pl)
    case B.Oven{+q0, +q1, +q2, +q3}:
      Empty.absurd(Idle(B.update(Some{B.Oven{q0, q1, q2, q3}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Cross{+q0}:
      Empty.absurd(Idle(B.update(Some{B.Cross{q0}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Gate{+q0, +q1, +q2}:
      Empty.absurd(Idle(B.update(Some{B.Gate{q0, q1, q2}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Lifter{+q0, +q1, +q2}:
      Empty.absurd(Idle(B.update(Some{B.Lifter{q0, q1, q2}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Stack{+q0, +q1, +q2}:
      Empty.absurd(Idle(B.update(Some{B.Stack{q0, q1, q2}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Sink{}:
      Empty.absurd(Idle(B.update(Some{B.Sink{}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))
    case B.Fixed{}:
      Empty.absurd(Idle(B.update(Some{B.Fixed{}}, c, parts, t, i, w), w, V.Unused{3n, k, speed, skip}), odd_kind(c, k, speed, skip, va, h))

def odd_kind(c: B.Cell, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{3n, k, speed, skip}, Some{c}))) -> Empty:
  match c:
    case B.Belt{+z0, +z1, +z2}:
      M.clash(h)
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      M.clash(va)
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      M.clash(h)
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      M.clash(va)
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      M.clash(h)
    case B.Flips{+z0, +z1, +z2, +z3}:
      M.clash(va)
    case B.Lift{+z0, +z1, +z2}:
      M.clash(va)
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      M.clash(va)
    case B.Still{}:
      M.clash(va)
