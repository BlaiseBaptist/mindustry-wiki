import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T
import ./GenWeigh.bend as Y1

# Handing an item over raises the budget by that item at most.
# Written by explore/metaglass/gen/port.py from Yield.bend and port.src.

def turns_end(+k: Nat, +ps: +List<G.Part>, xs: +List<Nat>, +i: Nat) ->
    T.Le(Y1.turns(k, ps, List.append(&2, Nat, xs, [i])), Nat.add(Nat.mul(k, Y1.oven_on(List.get(&2, G.Part, ps, i))), Y1.turns(k, ps, xs))):
  match xs:
    case Nil{}:
      A.le_refl(Nat.add(Nat.mul(k, Y1.oven_on(List.get(&2, G.Part, ps, i))), 0n))
    case Con{+j, +r}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [Nat.mul(k, Y1.oven_on(List.get(&2, G.Part, ps, j))),
     Y1.turns(k, ps, List.append(&2, Nat, r, [i])),
     Nat.mul(k, Y1.oven_on(List.get(&2, G.Part, ps, i))),
     Y1.turns(k, ps, r)],
    (turns_end(k, ps, r, i), Unit{}), {==})

# Only belts sleep, so what wakes up brings no smelter's turn.
def Sleepy(got: Maybe<&2, G.Cell>, woke: Bool, n: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{c}:
      match woke:
        case True{}:
          {n == 0n : Nat}
        case False{}:
          Unit

def waking_ok(+k: Nat, +ps: +List<G.Part>, woke: Bool, +i: Nat, +todo: +List<Nat>, -c: G.Cell,
  z: Sleepy(Some{c}, woke, Y1.oven_on(List.get(&2, G.Part, ps, i)))) ->
    T.Le(Y1.turns(k, ps, M.wake(woke, i, todo)), Y1.turns(k, ps, todo)):
  match woke:
    case True{}:
      +zero = {Equal.trans(Nat, Nat.mul(k, Y1.oven_on(List.get(&2, G.Part, ps, i))), Nat.mul(k, 0n), 0n,
        Equal.cong(Nat, Nat, x => Nat.mul(k, x), Y1.oven_on(List.get(&2, G.Part, ps, i)), 0n, z), A.mul_zero(k)) :
        {Nat.mul(k, Y1.oven_on(List.get(&2, G.Part, ps, i))) == 0n : Nat}}
      T.lin(T.Claim{T.V{0n}, T.V{1n}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}},
     T.Claim{T.V{2n}, T.K{0n}}],
    [Y1.turns(k, ps, List.append(&2, Nat, todo, [i])),
     Y1.turns(k, ps, todo),
     Nat.mul(k, Y1.oven_on(List.get(&2, G.Part, ps, i)))],
    (turns_end(k, ps, todo, i), (A.le_of_eq(Nat.mul(k, Y1.oven_on(List.get(&2, G.Part, ps, i))), 0n, zero), Unit{})), {==})
    case False{}:
      A.le_refl(Y1.turns(k, ps, todo))

def put_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +i: Nat, +c: G.Cell, +woke: Bool, w: G.Work, +k: Nat,
  +hyp: T.Le(Y1.cw(g, c), Nat.add(k, Y1.cwm(g, G.cell_at(G.cells_of(w), Some{i})))),
  z: Sleepy(Some{c}, woke, Y1.oven_on(List.get(&2, G.Part, ps, i)))) ->
    T.Le(Y1.bud(g, ps, h, G.put(i, c, woke, w)), Nat.add(k, Y1.bud(g, ps, h, w))):
  match w:
    case G.Work{+cells, +done, +todo, +sold, wrong, lost}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{3n}}}}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{5n}}},
     T.Claim{T.V{2n}, T.V{6n}}],
    [Nat.mul(sold, Y1.sw(g, ps)),
     Y1.keep(g, h, List.set(&2, G.Cell, cells, i, c)),
     Y1.turns(Y1.todo_w(g), ps, M.wake(woke, i, todo)),
     Y1.turns(Y1.done_w(g), ps, done),
     k,
     Y1.keep(g, h, cells),
     Y1.turns(Y1.todo_w(g), ps, todo)],
    (Y1.keep_set(g, h, cells, i, c, k, hyp), (waking_ok(Y1.todo_w(g), ps, woke, i, todo, c, z), Unit{})), {==})

def lose_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, w: G.Work, +k: Nat) ->
    T.Le(Y1.bud(g, ps, h, G.lose(w)), Nat.add(k, Y1.bud(g, ps, h, w))):
  match w:
    case G.Work{+cells, +done, +todo, +sold, wrong, lost}:
      A.le_add_l(k, Y1.bud(g, ps, h, G.Work{cells, done, todo, sold, wrong, lost}))

def stored_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>,
  +w: G.Work, +k: Nat, +rec: Y1.Recv(g, got, k, Y1.cwm(g, G.cell_at(G.cells_of(w), me))),
  z: Sleepy(got, woke, Y1.oven_on(G.part_at(ps, me)))) ->
    T.Le(Y1.bud(g, ps, h, G.stored(got, woke, me, w)), Nat.add(k, Y1.bud(g, ps, h, w))):
  match got:
    case None{}:
      lose_ok(g, ps, h, w, k)
    case Some{+c}:
      match me:
        case None{}:
          lose_ok(g, ps, h, w, k)
        case Some{+i}:
          put_ok(g, ps, h, i, c, woke, w, k, rec, z)

def no_part(o: Maybe<&2, G.Part>) -> Bool:
  match o:
    case None{}:
      True{}
    case Some{p}:
      False{}

def part_or(p: G.Part, o: Maybe<&2, G.Part>) -> G.Part:
  match o:
    case None{}:
      p
    case Some{q}:
      q

# A part that is there is not missing.
def no_none(p: G.Part, e: {Some{p} == None{} : Maybe<&2, G.Part>}) -> Empty:
  M.clash(Equal.cong(Maybe<&2, G.Part>, Bool, x => no_part(x), Some{p}, None{}, e))

def min_l(a: Nat, b: Nat) -> T.Le(Y1.least2(a, b), a):
  match a b:
    case 0n b:
      {==}
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      min_l(p, q)

def min_r(a: Nat, b: Nat) -> T.Le(Y1.least2(a, b), b):
  match a b:
    case 0n b:
      A.zero_le(b)
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      min_r(p, q)

def toll_le(p: G.Part, +g: Y1.Side, +x: Nat) -> T.Le(Y1.toll(p, g, x), x):
  match p:
    case G.Sink{+goal}:
      min_r(Y1.iw(g, goal), x)
    case G.Track{speed, armored, rot, front, aligned}:
      A.le_refl(x)
    case G.Oven{powered, late, gain, full, near}:
      A.le_refl(x)
    case G.Hub{near}:
      A.le_refl(x)
    case G.Cross{near}:
      A.le_refl(x)
    case G.Span{phase, powered, to, open, near}:
      A.le_refl(x)
    case G.Gate{kind, item, near}:
      A.le_refl(x)
    case G.Lifter{item, kinds, grain, unit, full}:
      A.le_refl(x)
    case G.Stack{dock, front, near}:
      A.le_refl(x)
    case G.Fixed{}:
      A.le_refl(x)

def sink_at(ps: +List<G.Part>, i: Nat, +g: Y1.Side, +goal: Nat, e: {Some{G.Sink{goal}} == List.get(&2, G.Part, ps, i) : Maybe<&2, G.Part>}) -> T.Le(Y1.sw(g, ps), Y1.iw(g, goal)):
  match ps i:
    case Nil{} _:
      Empty.absurd(T.Le(Y1.iw(g, Y1.goal_of(Y1.kit_of(g))), Y1.iw(g, goal)), no_none(G.Sink{goal}, e))
    case Con{+p, +r} 0n:
      %e : T.Le(Y1.toll(part_or(p, _), g, Y1.least(r, g)), Y1.iw(g, goal))
      min_l(Y1.iw(g, goal), Y1.least(r, g))
    case Con{+p, +r} 1n+j:
      A.le_trans(Y1.toll(p, g, Y1.least(r, g)), Y1.least(r, g), Y1.iw(g, goal), toll_le(p, g, Y1.least(r, g)), sink_at(r, j, g, goal, e))

def sink_least(+ps: +List<G.Part>, me: Maybe<&2, Nat>, +g: Y1.Side, +goal: Nat, e: {Some{G.Sink{goal}} == G.part_at(ps, me) : Maybe<&2, G.Part>}) -> T.Le(Y1.sw(g, ps), Y1.iw(g, goal)):
  match me:
    case None{}:
      Empty.absurd(T.Le(Y1.sw(g, ps), Y1.iw(g, goal)), no_none(G.Sink{goal}, e))
    case Some{i}:
      sink_at(ps, i, g, goal, e)

def ship_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +item: Nat, +goal: Nat, yes: Bool, +e: {Nat.is_eq(item, goal) == yes : Bool}, w: G.Work,
  +le: T.Le(Y1.sw(g, ps), Y1.iw(g, goal))) -> T.Le(Y1.bud(g, ps, h, G.ship(yes, w)), Nat.add(Y1.iw(g, item), Y1.bud(g, ps, h, w))):
  match yes w:
    case True{} G.Work{+cells, +done, +todo, +sold, wrong, lost}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.V{3n}}], [Y1.sw(g, ps), Nat.mul(sold, Y1.sw(g, ps)), Nat.add(Y1.keep(g, h, cells), Nat.add(Y1.turns(Y1.todo_w(g), ps, todo), Y1.turns(Y1.done_w(g), ps, done))), Y1.iw(g, item)], ((%Equal.sym(Nat, item, goal, M.nat_sound(item, goal, e)) : T.Le(Y1.sw(g, ps), Y1.iw(g, _)) le), Unit{}), {==})
    case False{} G.Work{+cells, +done, +todo, +sold, wrong, lost}:
      A.le_add_l(Y1.iw(g, item), Nat.add(Nat.mul(sold, Y1.sw(g, ps)), Nat.add(Y1.keep(g, h, cells), Nat.add(Y1.turns(Y1.todo_w(g), ps, todo), Y1.turns(Y1.done_w(g), ps, done)))))

def free_wake(got: Maybe<&2, G.Cell>, woke: Bool) -> Sleepy(got, woke, 0n):
  match got:
    case None{}:
      Unit{}
    case Some{c}:
      match woke:
        case True{}:
          {==}
        case False{}:
          Unit{}

def no_wake(got: Maybe<&2, G.Cell>, -n: Nat) -> Sleepy(got, False{}, n):
  match got:
    case None{}:
      Unit{}
    case Some{c}:
      Unit{}

def take_sleepy(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool) ->
    Sleepy(G.take(part, cell, dir, f, item, tock), G.asleep(cell), Y1.oven_on(part)):
  match part:
    case None{}:
      Unit{}
    case Some{G.Track{+speed, +armored, +rot, +front, +aligned}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{+load, +low, +nap}}:
          free_wake(G.take(Some{G.Track{speed, armored, rot, front, aligned}}, Some{G.Belt{load, low, nap}}, dir, f, item, tock), Nat.is_eq(nap, 60n))
        case Some{G.Craft{mk, held, progress, turn}}:
          Unit{}
        case Some{G.Held{held, from, gate, age, turns}}:
          Unit{}
        case Some{G.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{G.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{load, low, nap}}:
          Unit{}
        case Some{G.Craft{+mk, +held, +progress, +turn}}:
          no_wake(G.take(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Craft{mk, held, progress, turn}}, dir, f, item, tock), Y1.oven_on(Some{G.Oven{powered, late, gain, full, near}}))
        case Some{G.Held{held, from, gate, age, turns}}:
          Unit{}
        case Some{G.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{G.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Hub{+near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{load, low, nap}}:
          Unit{}
        case Some{G.Craft{mk, held, progress, turn}}:
          Unit{}
        case Some{G.Held{+held, +from, +gate, +age, +turns}}:
          no_wake(G.take(Some{G.Hub{near}}, Some{G.Held{held, from, gate, age, turns}}, dir, f, item, tock), Y1.oven_on(Some{G.Hub{near}}))
        case Some{G.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{G.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Cross{+near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{load, low, nap}}:
          Unit{}
        case Some{G.Craft{mk, held, progress, turn}}:
          Unit{}
        case Some{G.Held{held, from, gate, age, turns}}:
          Unit{}
        case Some{G.Lanes{+seen, +e0, +n0, +w3, +s0}}:
          no_wake(G.take(Some{G.Cross{near}}, Some{G.Lanes{seen, e0, n0, w3, s0}}, dir, f, item, tock), Y1.oven_on(Some{G.Cross{near}}))
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{G.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Span{+phase, +powered, +to, +open, +near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{load, low, nap}}:
          Unit{}
        case Some{G.Craft{mk, held, progress, turn}}:
          Unit{}
        case Some{G.Held{held, from, gate, age, turns}}:
          Unit{}
        case Some{G.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{G.Stock{+held, +tk, +turn, +buffer, +count, +had}}:
          no_wake(G.take(Some{G.Span{phase, powered, to, open, near}}, Some{G.Stock{held, tk, turn, buffer, count, had}}, dir, f, item, tock), Y1.oven_on(Some{G.Span{phase, powered, to, open, near}}))
        case Some{G.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Gate{+kind, +set, +near}}:
      Unit{}
    case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
      Unit{}
    case Some{G.Stack{+dock, +front, +near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{load, low, nap}}:
          Unit{}
        case Some{G.Craft{mk, held, progress, turn}}:
          Unit{}
        case Some{G.Held{held, from, gate, age, turns}}:
          Unit{}
        case Some{G.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{G.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          no_wake(G.take(Some{G.Stack{dock, front, near}}, Some{G.Tray{last, count, full, cool, warm, turn}}, dir, f, item, tock), Y1.oven_on(Some{G.Stack{dock, front, near}}))
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Sink{+goal}}:
      Unit{}
    case Some{G.Fixed{}}:
      Unit{}

def toggle_ok(+g: Y1.Side, f: B.Sides, d: Game.Rot) -> T.Le(Y1.cw(g, G.toggle(f, d)), 0n):
  match f:
    case B.Sides{e, n, w, s}:
      match d:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}

def flip_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: G.Work) ->
    T.Le(Y1.bud(g, ps, h, G.flip(me, p, f, w)), Y1.bud(g, ps, h, w)):
  match p:
    case B.Stay{}:
      A.le_refl(Y1.bud(g, ps, h, w))
    case B.Go{turn, x}:
      match x:
        case None{}:
          A.le_refl(Y1.bud(g, ps, h, w))
        case Some{+d}:
          stored_ok(g, ps, h, Some{G.toggle(f, d)}, False{}, me, w, 0n,
            A.le_trans(Y1.cw(g, G.toggle(f, d)), 0n, Y1.cwm(g, G.cell_at(G.cells_of(w), me)), toggle_ok(g, f, d),
              A.zero_le(Y1.cwm(g, G.cell_at(G.cells_of(w), me)))), Unit{})

# Where a sorter or gate sends the item, as hand computes it.
def picked(+p: Nat, +ps: +List<G.Part>, +me: Maybe<&2, Nat>, +kind: B.Valve, set: Maybe<&2, Nat>, +near: B.Four,
  +e: Bool, +n: Bool, +w2: Bool, +s: Bool, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) -> B.Pick:
  B.plan(kind, G.straight(kind, set, item), dir,
    G.accepts(p, ps, G.cells_of(w), B.pick4(near, dir), G.part_at(ps, B.pick4(near, dir)),
      G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item),
    G.accepts(p, ps, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(ps, B.pick4(near, B.right(dir))),
      G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item),
    G.accepts(p, ps, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(ps, B.pick4(near, B.left(dir))),
      G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item),
    B.Sides{e, n, w2, s})

# A block that takes the item in itself.
def plain_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, G.Part>,
  +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work,
  +ep: {part == G.part_at(ps, me) : Maybe<&2, G.Part>}, +ec: {cell == G.cell_at(G.cells_of(w), me) : Maybe<&2, G.Cell>}) ->
    T.Le(Y1.bud(g, ps, h, G.stored(G.take(part, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w)),
      Nat.add(Y1.iw(g, item), Y1.bud(g, ps, h, w))):
  stored_ok(g, ps, h, G.take(part, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, Y1.iw(g, item),
    (%ec : Y1.Recv(g, G.take(part, cell, dir, f, item, B.tock_of(t)), Y1.iw(g, item), Y1.cwm(g, _))
     Y1.take_ok(g, part, cell, dir, f, item, B.tock_of(t))),
    (%ep : Sleepy(G.take(part, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), Y1.oven_on(_))
     take_sleepy(part, cell, dir, f, item, B.tock_of(t))))

# Handing an item over raises the budget by the item at most.
def hand_ok(fuel: Nat, +g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>,
  +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work,
  +ep: {part == G.part_at(ps, me) : Maybe<&2, G.Part>}, +ec: {cell == G.cell_at(G.cells_of(w), me) : Maybe<&2, G.Cell>}) ->
    T.Le(Y1.bud(g, ps, h, G.hand(fuel, ps, t, me, part, cell, dir, f, item, w)), Nat.add(Y1.iw(g, item), Y1.bud(g, ps, h, w))):
  match fuel:
    case 0n:
      lose_ok(g, ps, h, w, Y1.iw(g, item))
    case 1n++p:
      match part:
        case None{}:
          plain_ok(g, ps, h, t, me, None{}, cell, dir, f, item, w, ep, ec)
        case Some{G.Track{+speed, +armored, +rot, +front, +aligned}}:
          plain_ok(g, ps, h, t, me, Some{G.Track{speed, armored, rot, front, aligned}}, cell, dir, f, item, w, ep, ec)
        case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
          plain_ok(g, ps, h, t, me, Some{G.Oven{powered, late, gain, full, near}}, cell, dir, f, item, w, ep, ec)
        case Some{G.Hub{+near}}:
          plain_ok(g, ps, h, t, me, Some{G.Hub{near}}, cell, dir, f, item, w, ep, ec)
        case Some{G.Cross{+near}}:
          plain_ok(g, ps, h, t, me, Some{G.Cross{near}}, cell, dir, f, item, w, ep, ec)
        case Some{G.Span{+phase, +powered, +to, +open, +near}}:
          plain_ok(g, ps, h, t, me, Some{G.Span{phase, powered, to, open, near}}, cell, dir, f, item, w, ep, ec)
        case Some{G.Gate{+kind, +set, +near}}:
          match cell:
            case None{}:
              lose_ok(g, ps, h, w, Y1.iw(g, item))
            case Some{G.Belt{load, low, nap}}:
              lose_ok(g, ps, h, w, Y1.iw(g, item))
            case Some{G.Craft{mk, held, progress, turn}}:
              lose_ok(g, ps, h, w, Y1.iw(g, item))
            case Some{G.Held{held, from, gate, age, turns}}:
              lose_ok(g, ps, h, w, Y1.iw(g, item))
            case Some{G.Lanes{seen, e0, n0, w3, s0}}:
              lose_ok(g, ps, h, w, Y1.iw(g, item))
            case Some{G.Stock{held, tk, turn, buffer, count, had}}:
              lose_ok(g, ps, h, w, Y1.iw(g, item))
            case Some{G.Flips{+e, +n, +w2, +s}}:
              +pick = {picked(p, ps, me, kind, set, near, e, n, w2, s, dir, f, item, w) : B.Pick}
              +v = {G.flip(me, pick, B.Sides{e, n, w2, s}, w) : G.Work}
              A.le_trans(Y1.bud(g, ps, h, G.hand(p, ps, t, B.target(near, pick), G.part_at(ps, B.target(near, pick)),
                  G.cell_at(G.cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v)),
                Nat.add(Y1.iw(g, item), Y1.bud(g, ps, h, v)), Nat.add(Y1.iw(g, item), Y1.bud(g, ps, h, w)),
                hand_ok(p, g, ps, h, t, B.target(near, pick), G.part_at(ps, B.target(near, pick)),
                  G.cell_at(G.cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v, {==}, {==}),
                A.add_le_add_l(Y1.iw(g, item), Y1.bud(g, ps, h, v), Y1.bud(g, ps, h, w), flip_ok(g, ps, h, me, pick, B.Sides{e, n, w2, s}, w)))
            case Some{G.Lift{timer, last, partners}}:
              lose_ok(g, ps, h, w, Y1.iw(g, item))
            case Some{G.Tray{last, count, full, cool, warm, turn}}:
              lose_ok(g, ps, h, w, Y1.iw(g, item))
            case Some{G.Still{}}:
              lose_ok(g, ps, h, w, Y1.iw(g, item))
        case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
          plain_ok(g, ps, h, t, me, Some{G.Lifter{set, kinds, grain, unit, full}}, cell, dir, f, item, w, ep, ec)
        case Some{G.Stack{+dock, +front, +near}}:
          plain_ok(g, ps, h, t, me, Some{G.Stack{dock, front, near}}, cell, dir, f, item, w, ep, ec)
        case Some{G.Sink{+goal}}:
          ship_ok(g, ps, h, item, goal, Nat.is_eq(item, goal), {==}, w, sink_least(ps, me, g, goal, ep))
        case Some{G.Fixed{}}:
          plain_ok(g, ps, h, t, me, Some{G.Fixed{}}, cell, dir, f, item, w, ep, ec)

def Off(+g: Y1.Side, +ps: +List<G.Part>, h: Maybe<&2, Nat>, got: Maybe<&2, G.Work>, k: Nat, base: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{v}:
      T.Le(Y1.bud(g, ps, h, v), Nat.add(k, base))

def sent_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, ok: Bool, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot,
  +f: B.From, +item: Nat, +w: G.Work) ->
    Off(g, ps, h, G.sent(ok, ps, t, to, dir, f, item, w), Y1.iw(g, item), Y1.bud(g, ps, h, w)):
  match ok:
    case True{}:
      hand_ok(3n, g, ps, h, t, to, G.part_at(ps, to), G.cell_at(G.cells_of(w), to), dir, f, item, w, {==}, {==})
    case False{}:
      Unit{}

def give_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot,
  +f: B.From, +item: Nat, +w: G.Work) ->
    Off(g, ps, h, G.give(ps, t, to, dir, f, item, w), Y1.iw(g, item), Y1.bud(g, ps, h, w)):
  sent_ok(g, ps, h, G.accepts(3n, ps, G.cells_of(w), to, G.part_at(ps, to), G.cell_at(G.cells_of(w), to), dir, f, item),
    t, to, dir, f, item, w)

# What an update leaves, in the block and elsewhere, weighs at most b.
def Moves(+g: Y1.Side, +ps: +List<G.Part>, h: Maybe<&2, Nat>, r: G.Moved, b: Nat) -> Data:
  match r:
    case G.Moved{c, w}:
      T.Le(Nat.add(Y1.cw(g, c), Y1.bud(g, ps, h, w)), b)

def moves_le(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, r: G.Moved, +b1: Nat, +b2: Nat, ok: Moves(g, ps, h, r, b1),
  le: T.Le(b1, b2)) -> Moves(g, ps, h, r, b2):
  match r:
    case G.Moved{+c, +w}:
      A.le_trans(Nat.add(Y1.cw(g, c), Y1.bud(g, ps, h, w)), b1, b2, ok, le)

def stay(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +c: G.Cell, +w: G.Work) ->
    Moves(g, ps, h, G.Moved{c, w}, Nat.add(Y1.cw(g, c), Y1.bud(g, ps, h, w))):
  A.le_refl(Nat.add(Y1.cw(g, c), Y1.bud(g, ps, h, w)))

def exits_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, end: Bool, +t: B.Tick, ln: B.Lane, +item: Nat, +w: G.Work) ->
    Off(g, ps, h, G.exits(end, ps, t, ln, item, w), Y1.iw(g, item), Y1.bud(g, ps, h, w)):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_ok(g, ps, h, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w)
    case False{}:
      Unit{}

def one_go_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +w: G.Work,
  sent: Off(g, ps, h, gone, Y1.iw(g, a), Y1.bud(g, ps, h, w))) ->
    Moves(g, ps, h, G.one.go(gone, a, p, w), Nat.add(Y1.iw(g, a), Y1.bud(g, ps, h, w))):
  match gone:
    case Some{v}:
      sent
    case None{}:
      A.le_refl(Nat.add(Y1.iw(g, a), Y1.bud(g, ps, h, w)))

def move1_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +a: Nat, +p: U32, +t: B.Tick, +ln: B.Lane, +w: G.Work) ->
    Moves(g, ps, h, G.move1(a, p, ps, t, ln, w), Nat.add(Y1.iw(g, a), Y1.bud(g, ps, h, w))):
  one_go_ok(g, ps, h, G.leave(p, ps, t, ln, a, w), a, p, w, exits_ok(g, ps, h, U32.is_le(M.one(), p), t, ln, a, w))

def two_go_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat,
  +q: U32, +speed: U32, +lim: U32, +t: B.Tick, +ln: B.Lane, +w: G.Work, +sent: Off(g, ps, h, gone, Y1.iw(g, a), Y1.bud(g, ps, h, w))) ->
    Moves(g, ps, h, G.two.go(gone, a, p, b, q, speed, lim, ps, t, ln, w), Nat.add(Nat.add(Y1.iw(g, a), Y1.iw(g, b)), Y1.bud(g, ps, h, w))):
  match gone:
    case Some{+v}:
      moves_le(g, ps, h, G.move1(b, M.lead(q, speed, lim), ps, t, ln, v), Nat.add(Y1.iw(g, b), Y1.bud(g, ps, h, v)),
        Nat.add(Nat.add(Y1.iw(g, a), Y1.iw(g, b)), Y1.bud(g, ps, h, w)), move1_ok(g, ps, h, b, M.lead(q, speed, lim), t, ln, v),
        T.lin(T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}},
    [T.Claim{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}],
    [Y1.iw(g, a),
     Y1.iw(g, b),
     Y1.bud(g, ps, h, v),
     Y1.bud(g, ps, h, w)],
    (sent, Unit{}), {==}))
    case None{}:
      A.le_refl(Nat.add(Nat.add(Y1.iw(g, a), Y1.iw(g, b)), Y1.bud(g, ps, h, w)))

def move2_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32,
  +lim: U32, +t: B.Tick, +ln: B.Lane, +w: G.Work) ->
    Moves(g, ps, h, G.move2(a, p, b, q, speed, lim, ps, t, ln, w), Nat.add(Nat.add(Y1.iw(g, a), Y1.iw(g, b)), Y1.bud(g, ps, h, w))):
  two_go_ok(g, ps, h, G.leave(p, ps, t, ln, a, w), a, p, b, q, speed, lim, t, ln, w,
    exits_ok(g, ps, h, U32.is_le(M.one(), p), t, ln, a, w))

def three_go_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat,
  +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +t: B.Tick, +ln: B.Lane, +w: G.Work,
  +sent: Off(g, ps, h, gone, Y1.iw(g, a), Y1.bud(g, ps, h, w))) ->
    Moves(g, ps, h, G.three.go(gone, a, p, b, q, c, r, speed, lim, ps, t, ln, w),
      Nat.add(Nat.add(Y1.iw(g, a), Nat.add(Y1.iw(g, b), Y1.iw(g, c))), Y1.bud(g, ps, h, w))):
  match gone:
    case Some{+v}:
      moves_le(g, ps, h, G.move2(b, M.lead(q, speed, lim), c, r, speed, lim, ps, t, ln, v),
        Nat.add(Nat.add(Y1.iw(g, b), Y1.iw(g, c)), Y1.bud(g, ps, h, v)),
        Nat.add(Nat.add(Y1.iw(g, a), Nat.add(Y1.iw(g, b), Y1.iw(g, c))), Y1.bud(g, ps, h, w)),
        move2_ok(g, ps, h, b, M.lead(q, speed, lim), c, r, speed, lim, t, ln, v),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{4n}}},
    [T.Claim{T.V{3n}, T.Plus{T.V{0n}, T.V{4n}}}],
    [Y1.iw(g, a),
     Y1.iw(g, b),
     Y1.iw(g, c),
     Y1.bud(g, ps, h, v),
     Y1.bud(g, ps, h, w)],
    (sent, Unit{}), {==}))
    case None{}:
      A.le_refl(Nat.add(Nat.add(Y1.iw(g, a), Nat.add(Y1.iw(g, b), Y1.iw(g, c))), Y1.bud(g, ps, h, w)))

def move3_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32,
  +speed: U32, +lim: U32, +t: B.Tick, +ln: B.Lane, +w: G.Work) ->
    Moves(g, ps, h, G.move3(a, p, b, q, c, r, speed, lim, ps, t, ln, w),
      Nat.add(Nat.add(Y1.iw(g, a), Nat.add(Y1.iw(g, b), Y1.iw(g, c))), Y1.bud(g, ps, h, w))):
  three_go_ok(g, ps, h, G.leave(p, ps, t, ln, a, w), a, p, b, q, c, r, speed, lim, t, ln, w,
    exits_ok(g, ps, h, U32.is_le(M.one(), p), t, ln, a, w))

def roll_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, load: G.Load, +nap: Nat, +speed: U32, +lim: U32, +t: B.Tick,
  +ln: B.Lane, +w: G.Work) ->
    Moves(g, ps, h, G.roll(load, nap, speed, lim, ps, t, ln, w), Nat.add(Y1.lw(g, load), Y1.bud(g, ps, h, w))):
  match load:
    case G.Empty{}:
      A.le_refl(Y1.bud(g, ps, h, w))
    case G.One{+a, +p}:
      move1_ok(g, ps, h, a, M.lead(p, speed, lim), t, ln, w)
    case G.Two{+a, +p, +b, +q}:
      move2_ok(g, ps, h, a, M.lead(p, speed, lim), b, q, speed, lim, t, ln, w)
    case G.Three{+a, +p, +b, +q, +c, +r}:
      move3_ok(g, ps, h, a, M.lead(p, speed, lim), b, q, c, r, speed, lim, t, ln, w)

def isin(xs: +List<Nat>, +i: Nat) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      Nat.is_eq(x, i) || isin(r, i)

def offers(o: G.Offer, +item: Nat) -> Bool:
  match o:
    case G.Offer{items, open, skip}:
      isin(items, item)

def Wanted(o: G.Offer, i: Maybe<&2, Nat>) -> Data:
  match i:
    case None{}:
      Unit
    case Some{i}:
      M.Yes(offers(o, i))

def Seen(o: G.Offer, x: Maybe<&2, G.Found>) -> Data:
  match x:
    case None{}:
      Unit
    case Some{G.Found{k, to, dir, item}}:
      M.Yes(offers(o, item))

def or_l(a: Bool, -b: Bool, e: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(e))

def or_r(a: Bool, -b: Bool, e: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def WantedIn(xs: +List<Nat>, r: Maybe<&2, Nat>) -> Data:
  match r:
    case None{}:
      Unit
    case Some{i}:
      M.Yes(isin(xs, i))

def weaken(+x: Nat, +r: +List<Nat>, got: Maybe<&2, Nat>, ok: WantedIn(r, got)) -> WantedIn(x <> r, got):
  match got:
    case None{}:
      Unit{}
    case Some{+i}:
      or_r(Nat.is_eq(x, i), isin(r, i), ok)

def first_ok(ok: Bool, +x: Nat, +r: +List<Nat>, rest: Unit -> Maybe<&2, Nat>, next: WantedIn(r, rest(Unit{}))) -> WantedIn(x <> r, G.first_taken(ok, x, rest)):
  match ok:
    case True{}:
      or_l(Nat.is_eq(x, x), isin(r, x), A.is_eq_refl(x))
    case False{}:
      weaken(x, r, rest(Unit{}), next)

def wanted_ok(xs: +List<Nat>, +ps: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot) -> WantedIn(xs, G.wanted_one(xs, ps, cells, f, to, dir)):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      first_ok(G.accepts(3n, ps, cells, Some{to}, List.get(&2, G.Part, ps, to), List.get(&2, G.Cell, cells, to), dir, f, x), x, r,
        u => G.wanted_one(r, ps, cells, f, to, dir), wanted_ok(r, ps, cells, f, to, dir))

def wants_if_ok(ok: Bool, +xs: +List<Nat>, +ps: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot) -> WantedIn(xs, G.wants_if(ok, xs, ps, cells, f, to, dir)):
  match ok:
    case True{}:
      wanted_ok(xs, ps, cells, f, to, dir)
    case False{}:
      Unit{}

def as_wanted(-open: B.Sides, -skip: Maybe<&2, Nat>, -xs: +List<Nat>, got: Maybe<&2, Nat>, ok: WantedIn(xs, got)) -> Wanted(G.Offer{xs, open, skip}, got):
  match got:
    case None{}:
      Unit{}
    case Some{i}:
      ok

def wants_ok(+ps: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, o: G.Offer, way: B.Way) ->
    Wanted(o, G.wants(ps, cells, f, o, way)):
  match o:
    case G.Offer{+xs, +open, +skip}:
      match way:
        case B.Way{+to, +dir}:
          as_wanted(open, skip, xs, G.wants_if(B.bit(open, dir) && Bool.not(B.skipped(skip, to)), xs, ps, cells, f, to, dir),
            wants_if_ok(B.bit(open, dir) && Bool.not(B.skipped(skip, to)), xs, ps, cells, f, to, dir))

def due_ok(now: Bool, +ps: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +way: B.Way) ->
    Wanted(o, G.due(now, ps, cells, f, o, way)):
  match now:
    case True{}:
      wants_ok(ps, cells, f, o, way)
    case False{}:
      Unit{}

def found_ok(-o: G.Offer, item: Maybe<&2, Nat>, way: B.Way, +k: Nat, rest: Unit -> Maybe<&2, G.Found>,
  ok: Wanted(o, item), next: @u:Unit -> Seen(o, rest(u))) -> Seen(o, G.found(item, way, k, rest)):
  match item:
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          ok
    case None{}:
      next(Unit{})

def seek_ok(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +ps: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From,
  +o: G.Offer) -> Seen(o, G.seek(ways, k, turn, late, ps, cells, f, o)):
  match ways:
    case Nil{}:
      Unit{}
    case Con{+way, +rest}:
      found_ok(o, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), ps, cells, f, o, way), way, k,
        u => G.seek(rest, 1n+k, turn, late, ps, cells, f, o),
        due_ok(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), ps, cells, f, o, way),
        u => seek_ok(rest, 1n+k, turn, late, ps, cells, f, o))

def or_early_ok(got: Maybe<&2, G.Found>, +ways: +List<B.Way>, +turn: Nat, +ps: +List<G.Part>, +cells: +List<G.Cell>,
  +f: B.From, +o: G.Offer, ok: Seen(o, got)) -> Seen(o, G.or_early(got, ways, turn, ps, cells, f, o)):
  match got:
    case Some{x}:
      ok
    case None{}:
      seek_ok(ways, 0n, turn, False{}, ps, cells, f, o)

def scan_ok(+ways: +List<B.Way>, +turn: Nat, +ps: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer) ->
    Seen(o, G.scan(ways, turn, ps, cells, f, o)):
  or_early_ok(G.seek(ways, 0n, turn, True{}, ps, cells, f, o), ways, turn, ps, cells, f, o,
    seek_ok(ways, 0n, turn, True{}, ps, cells, f, o))

# The item that went was on offer, and the budget rose by it at most.
def SentOk(+g: Y1.Side, +ps: +List<G.Part>, h: Maybe<&2, Nat>, o: G.Offer, out: Maybe<&2, G.Sent>, base: Nat) -> Data:
  match out:
    case None{}:
      Unit
    case Some{G.Sent{k, +item, v}}:
      M.Both(M.Yes(offers(o, item)), T.Le(Y1.bud(g, ps, h, v), Nat.add(Y1.iw(g, item), base)))

def emit_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, -o: G.Offer, got: Maybe<&2, G.Found>, +t: B.Tick, +f: B.From,
  +w: G.Work, ok: Seen(o, got)) -> SentOk(g, ps, h, o, G.emit(got, ps, t, f, w), Y1.bud(g, ps, h, w)):
  match got:
    case None{}:
      Unit{}
    case Some{G.Found{k, +to, +dir, +item}}:
      (ok, hand_ok(3n, g, ps, h, t, Some{to}, List.get(&2, G.Part, ps, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f,
        item, w, {==}, {==}))

def unload_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat,
  +o: G.Offer, +w: G.Work) -> SentOk(g, ps, h, o, G.unload(ps, t, me, near, turn, o, w), Y1.bud(g, ps, h, w)):
  emit_ok(g, ps, h, o, G.scan(near, turn, ps, G.cells_of(w), B.plain(me), o), t, B.plain(me), w,
    scan_ok(near, turn, ps, G.cells_of(w), B.plain(me), o))

def or_none(a: Bool, e: M.Yes(a || False{})) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def only_ok(+i: Nat, -skip: Maybe<&2, Nat>, +item: Nat, e: M.Yes(offers(G.only(i, skip), item))) -> {item == i : Nat}:
  Equal.sym(Nat, i, item, M.nat_sound(i, item, or_none(Nat.is_eq(i, item), e)))

def no_mark(+t: Y1.Kit, +mk: G.Maker, +p: U32, ok: M.Yes(Y1.fine(t, mk, p))) -> {M.ones(Bool.not(Y1.fine(t, mk, p))) == 0n : Nat}:
  %Equal.sym(Bool, Y1.fine(t, mk, p), True{}, ok) : {M.ones(Bool.not(_)) == 0n : Nat}
  {==}
