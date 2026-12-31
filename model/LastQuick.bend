import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M

# Blocks.step with the rounding of a belt's positions written out, for long runs in the kernel. A third of such a run was the
# multiplication in Machine.rounded.go. step_same: it is Blocks.step.

def near0(+s: U32, fits: Bool) -> U32:
  M.nearest(s, 128)

def near0_same(+s: U32, fits: Bool) -> {near0(s, fits) == M.rounded.go(0n, s, 128, fits) : U32}:
  {==}

def near1(+s: U32, fits: Bool) -> U32:
  match fits:
    case True{}:
      M.nearest(s, 64)
    case False{}:
      near0(s, U32.is_lt(s, 0))

def near1_same(+s: U32, fits: Bool) -> {near1(s, fits) == M.rounded.go(1n, s, 64, fits) : U32}:
  match fits:
    case True{}:
      {==}
    case False{}:
      near0_same(s, U32.is_lt(s, 0))

def near2(+s: U32, fits: Bool) -> U32:
  match fits:
    case True{}:
      M.nearest(s, 32)
    case False{}:
      near1(s, U32.is_lt(s, 2147483648))

def near2_same(+s: U32, fits: Bool) -> {near2(s, fits) == M.rounded.go(2n, s, 32, fits) : U32}:
  match fits:
    case True{}:
      {==}
    case False{}:
      near1_same(s, U32.is_lt(s, 2147483648))

def near3(+s: U32, fits: Bool) -> U32:
  match fits:
    case True{}:
      M.nearest(s, 16)
    case False{}:
      near2(s, U32.is_lt(s, 1073741824))

def near3_same(+s: U32, fits: Bool) -> {near3(s, fits) == M.rounded.go(3n, s, 16, fits) : U32}:
  match fits:
    case True{}:
      {==}
    case False{}:
      near2_same(s, U32.is_lt(s, 1073741824))

def near4(+s: U32, fits: Bool) -> U32:
  match fits:
    case True{}:
      M.nearest(s, 8)
    case False{}:
      near3(s, U32.is_lt(s, 536870912))

def near4_same(+s: U32, fits: Bool) -> {near4(s, fits) == M.rounded.go(4n, s, 8, fits) : U32}:
  match fits:
    case True{}:
      {==}
    case False{}:
      near3_same(s, U32.is_lt(s, 536870912))

def near5(+s: U32, fits: Bool) -> U32:
  match fits:
    case True{}:
      M.nearest(s, 4)
    case False{}:
      near4(s, U32.is_lt(s, 268435456))

def near5_same(+s: U32, fits: Bool) -> {near5(s, fits) == M.rounded.go(5n, s, 4, fits) : U32}:
  match fits:
    case True{}:
      {==}
    case False{}:
      near4_same(s, U32.is_lt(s, 268435456))

def near6(+s: U32, fits: Bool) -> U32:
  match fits:
    case True{}:
      M.nearest(s, 2)
    case False{}:
      near5(s, U32.is_lt(s, 134217728))

def near6_same(+s: U32, fits: Bool) -> {near6(s, fits) == M.rounded.go(6n, s, 2, fits) : U32}:
  match fits:
    case True{}:
      {==}
    case False{}:
      near5_same(s, U32.is_lt(s, 134217728))

def near7(+s: U32, fits: Bool) -> U32:
  match fits:
    case True{}:
      M.nearest(s, 1)
    case False{}:
      near6(s, U32.is_lt(s, 67108864))

def near7_same(+s: U32, fits: Bool) -> {near7(s, fits) == M.rounded.go(7n, s, 1, fits) : U32}:
  match fits:
    case True{}:
      {==}
    case False{}:
      near6_same(s, U32.is_lt(s, 67108864))

def round_if(+s: U32, exact: Bool) -> U32:
  match exact:
    case True{}:
      s
    case False{}:
      near7(s, U32.is_lt(s, 33554432))

def round_if_same(+s: U32, exact: Bool) -> {round_if(s, exact) == M.rounded.if(s, exact) : U32}:
  match exact:
    case True{}:
      {==}
    case False{}:
      near7_same(s, U32.is_lt(s, 33554432))

def round(+s: U32) -> U32:
  round_if(s, U32.is_lt(s, 16777216))

def round_same(+s: U32) -> {round(s) == M.rounded(s) : U32}:
  round_if_same(s, U32.is_lt(s, 16777216))

def above(+a: U32, +b: U32) -> U32:
  M.pick(U32.is_lt(b, a), round((a - b : U32)), 0)

def above_same(+a: U32, +b: U32) -> {above(a, b) == M.above(a, b) : U32}:
  Equal.cong(U32, U32, z => M.pick(U32.is_lt(b, a), z, 0), round((a - b : U32)), M.rounded((a - b : U32)), round_same((a - b : U32)))

def lead(+p: U32, speed: U32, limit: U32) -> U32:
  M.within(M.lower(round((p + speed : U32)), limit))

def lead_same(+p: U32, +speed: U32, +limit: U32) -> {lead(p, speed, limit) == M.lead(p, speed, limit) : U32}:
  Equal.cong(U32, U32, z => M.within(M.lower(z, limit)), round((p + speed : U32)), M.rounded((p + speed : U32)), round_same((p + speed : U32)))

def follow(+q: U32, ahead: U32, speed: U32, limit: U32) -> U32:
  M.within(M.lower(round((q + M.lower(above(above(ahead, M.gap()), q), speed) : U32)), limit))

def follow_same(+q: U32, +ahead: U32, +speed: U32, +limit: U32) -> {follow(q, ahead, speed, limit) == M.follow(q, ahead, speed, limit) : U32}:
  +r = M.above(ahead, M.gap())
  +g = M.above(r, q)
  %Equal.sym(U32, above(ahead, M.gap()), r, above_same(ahead, M.gap())) : {M.within(M.lower(round((q + M.lower(above(_, q), speed) : U32)), limit)) == M.follow(q, ahead, speed, limit) : U32}
  %Equal.sym(U32, above(r, q), g, above_same(r, q)) : {M.within(M.lower(round((q + M.lower(_, speed) : U32)), limit)) == M.follow(q, ahead, speed, limit) : U32}
  Equal.cong(U32, U32, z => M.within(M.lower(z, limit)), round((q + M.lower(g, speed) : U32)), M.rounded((q + M.lower(g, speed) : U32)), round_same((q + M.lower(g, speed) : U32)))

# ---- A belt's update ----

def one(+a: M.Item, +p: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> B.Moved:
  B.move1(a, lead(p, speed, lim), parts, t, ln, w)

def one_same(+a: M.Item, +p: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {one(a, p, speed, lim, parts, t, ln, w) == B.move1(a, M.lead(p, speed, lim), parts, t, ln, w) : B.Moved}:
  Equal.cong(U32, B.Moved, z => B.move1(a, z, parts, t, ln, w), lead(p, speed, lim), M.lead(p, speed, lim), lead_same(p, speed, lim))

def two(gone: Maybe<&2, B.Work>, a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> B.Moved:
  match gone:
    case Some{+v}:
      one(b, q, speed, lim, parts, t, ln, v)
    case None{}:
      +u = follow(q, p, speed, lim)
      B.Moved{B.Belt{M.Two{a, p, b, u}, M.lower(p, u), 0n}, w}

def two_same(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {two(gone, a, p, b, q, speed, lim, parts, t, ln, w) == B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w) : B.Moved}:
  match gone:
    case Some{+v}:
      one_same(b, q, speed, lim, parts, t, ln, v)
    case None{}:
      Equal.cong(U32, B.Moved, u => B.Moved{B.Belt{M.Two{a, p, b, u}, M.lower(p, u), 0n}, w}, follow(q, p, speed, lim), M.follow(q, p, speed, lim), follow_same(q, p, speed, lim))

def three(gone: Maybe<&2, B.Work>, a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> B.Moved:
  match gone:
    case Some{+v}:
      +u = lead(q, speed, lim)
      two(B.leave(u, parts, t, ln, b, v), b, u, c, r, speed, lim, parts, t, ln, v)
    case None{}:
      +u = follow(q, p, speed, lim)
      +s = follow(r, u, speed, lim)
      B.Moved{B.Belt{M.Three{a, p, b, u, c, s}, M.lower(M.lower(p, u), s), 0n}, w}

def three_same(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {three(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w) == B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w) : B.Moved}:
  match gone:
    case Some{+v}:
      +u = M.lead(q, speed, lim)
      %Equal.sym(U32, lead(q, speed, lim), M.lead(q, speed, lim), lead_same(q, speed, lim)) : {two(B.leave(_, parts, t, ln, b, v), b, _, c, r, speed, lim, parts, t, ln, v) == B.move2(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v) : B.Moved}
      two_same(B.leave(u, parts, t, ln, b, v), b, u, c, r, speed, lim, parts, t, ln, v)
    case None{}:
      +u = M.follow(q, p, speed, lim)
      %Equal.sym(U32, follow(q, p, speed, lim), M.follow(q, p, speed, lim), follow_same(q, p, speed, lim)) : {B.Moved{B.Belt{M.Three{a, p, b, _, c, follow(r, _, speed, lim)}, M.lower(M.lower(p, _), follow(r, _, speed, lim)), 0n}, w} == B.three.go(None{}, a, p, b, q, c, r, speed, lim, parts, t, ln, w) : B.Moved}
      Equal.cong(U32, B.Moved, s => B.Moved{B.Belt{M.Three{a, p, b, u, c, s}, M.lower(M.lower(p, u), s), 0n}, w}, follow(r, u, speed, lim), M.follow(r, u, speed, lim), follow_same(r, u, speed, lim))

def roll(load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> B.Moved:
  match load:
    case M.Empty{}:
      B.Moved{B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, w}
    case M.One{+a, +p}:
      one(a, p, speed, lim, parts, t, ln, w)
    case M.Two{+a, +p, +b, +q}:
      +v = lead(p, speed, lim)
      two(B.leave(v, parts, t, ln, a, w), a, v, b, q, speed, lim, parts, t, ln, w)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      +v = lead(p, speed, lim)
      three(B.leave(v, parts, t, ln, a, w), a, v, b, q, c, r, speed, lim, parts, t, ln, w)

def roll_same(load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {roll(load, nap, speed, lim, parts, t, ln, w) == B.roll(load, nap, speed, lim, parts, t, ln, w) : B.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a, +p}:
      one_same(a, p, speed, lim, parts, t, ln, w)
    case M.Two{+a, +p, +b, +q}:
      +v = M.lead(p, speed, lim)
      %Equal.sym(U32, lead(p, speed, lim), M.lead(p, speed, lim), lead_same(p, speed, lim)) : {two(B.leave(_, parts, t, ln, a, w), a, _, b, q, speed, lim, parts, t, ln, w) == B.move2(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w) : B.Moved}
      two_same(B.leave(v, parts, t, ln, a, w), a, v, b, q, speed, lim, parts, t, ln, w)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      +v = M.lead(p, speed, lim)
      %Equal.sym(U32, lead(p, speed, lim), M.lead(p, speed, lim), lead_same(p, speed, lim)) : {three(B.leave(_, parts, t, ln, a, w), a, _, b, q, c, r, speed, lim, parts, t, ln, w) == B.move3(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w) : B.Moved}
      three_same(B.leave(v, parts, t, ln, a, w), a, v, b, q, c, r, speed, lim, parts, t, ln, w)

# ---- A tick ----

def limit(aligned: Bool, front: Maybe<&2, Nat>, cells: +List<B.Cell>) -> U32:
  match aligned:
    case True{}:
      round((M.one() - above(M.gap(), B.low_of(B.cell_at(cells, front))) : U32))
    case False{}:
      M.one()

def limit_same(aligned: Bool, +front: Maybe<&2, Nat>, +cells: +List<B.Cell>) -> {limit(aligned, front, cells) == B.limit(aligned, front, cells) : U32}:
  match aligned:
    case True{}:
      +l = B.low_of(B.cell_at(cells, front))
      +a = M.above(M.gap(), l)
      %Equal.sym(U32, above(M.gap(), l), a, above_same(M.gap(), l)) : {round((M.one() - _ : U32)) == M.rounded((M.one() - a : U32)) : U32}
      round_same((M.one() - a : U32))
    case False{}:
      {==}

def rolled(c: B.Cell, +speed: U32, +front: Maybe<&2, Nat>, +rot: Game.Rot, aligned: Bool, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, rest: B.Cell -> B.Moved) -> B.Moved:
  match c:
    case B.Belt{load, low, +nap}:
      roll(load, nap, speed, limit(aligned, front, B.cells_of(w)), parts, t, B.Lane{i, front, rot}, w)
    case o:
      rest(o)

# Blocks.update, a belt with the numbers settled.
def update(part: Maybe<&2, B.Part>, c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> B.Moved:
  match part:
    case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
      rolled(c, speed, front, rot, aligned, parts, t, i, w, o => B.update(Some{B.Track{speed, armored, rot, front, aligned}}, o, parts, t, i, w))
    case o:
      B.update(o, c, parts, t, i, w)

def rolled_same(c: B.Cell, +speed: U32, +armored: Bool, +front: Maybe<&2, Nat>, +rot: Game.Rot, +aligned: Bool, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) ->
    {update(Some{B.Track{speed, armored, rot, front, aligned}}, c, parts, t, i, w) == B.update(Some{B.Track{speed, armored, rot, front, aligned}}, c, parts, t, i, w) : B.Moved}:
  match c:
    case B.Belt{load, low, +nap}:
      +l = B.limit(aligned, front, B.cells_of(w))
      %Equal.sym(U32, limit(aligned, front, B.cells_of(w)), l, limit_same(aligned, front, B.cells_of(w))) : {roll(load, nap, speed, _, parts, t, B.Lane{i, front, rot}, w) == B.roll(load, nap, speed, l, parts, t, B.Lane{i, front, rot}, w) : B.Moved}
      roll_same(load, nap, speed, l, parts, t, B.Lane{i, front, rot}, w)
    case B.Smelt{a0, a1, a2, a3, a4}:
      {==}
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

def update_same(part: Maybe<&2, B.Part>, c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {update(part, c, parts, t, i, w) == B.update(part, c, parts, t, i, w) : B.Moved}:
  match part:
    case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
      rolled_same(c, speed, armored, front, rot, aligned, parts, t, i, w)
    case None{}:
      {==}
    case Some{B.Oven{a0, a1, a2, a3}}:
      {==}
    case Some{B.Hub{a0}}:
      {==}
    case Some{B.Cross{a0}}:
      {==}
    case Some{B.Span{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Gate{a0, a1, a2}}:
      {==}
    case Some{B.Lifter{a0, a1, a2}}:
      {==}
    case Some{B.Stack{a0, a1, a2}}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def visit(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, w: B.Work) -> B.Work:
  match cell:
    case None{}:
      B.visit(None{}, part, parts, t, i, w)
    case Some{c}:
      B.settle(i, update(part, c, parts, t, i, w))

def visit_same(cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {visit(cell, part, parts, t, i, w) == B.visit(cell, part, parts, t, i, w) : B.Work}:
  match cell:
    case None{}:
      {==}
    case Some{+c}:
      Equal.cong(B.Moved, B.Work, z => B.settle(i, z), update(part, c, parts, t, i, w), B.update(part, c, parts, t, i, w), update_same(part, c, parts, t, i, w))

def run(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work) -> B.Work:
  match fuel:
    case 0n:
      B.run(0n, parts, t, w)
    case 1n+f:
      match w:
        case B.Work{cells, done, Nil{}, sold, wrong, lost}:
          B.Work{cells, done, Nil{}, sold, wrong, lost}
        case B.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
          run(f, parts, t, visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))

def run_same(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work) -> {run(fuel, parts, t, w) == B.run(fuel, parts, t, w) : B.Work}:
  match fuel:
    case 0n:
      {==}
    case 1n++f:
      match w:
        case B.Work{cells, done, Nil{}, sold, wrong, lost}:
          {==}
        case B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          +v = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
          +c = List.get(&2, B.Cell, cells, i)
          +p = List.get(&2, B.Part, parts, i)
          %Equal.sym(B.Work, visit(c, p, parts, t, i, v), B.visit(c, p, parts, t, i, v), visit_same(c, p, parts, t, i, v)) : {run(f, parts, t, _) == B.run(f, parts, t, B.visit(c, p, parts, t, i, v)) : B.Work}
          run_same(f, parts, t, B.visit(c, p, parts, t, i, v))

def ran(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour) -> B.Pour:
  match p:
    case B.Pour{levels, coal, sand, w}:
      B.Pour{levels, coal, sand, run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, w)}

def ran_same(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour) -> {ran(parts, t, p) == B.ran(parts, t, p) : B.Pour}:
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      +n = Nat.mul(4n, List.length(&2, B.Part, parts))
      Equal.cong(B.Work, B.Pour, z => B.Pour{levels, coal, sand, z}, run(n, parts, t, w), B.run(n, parts, t, w), run_same(n, parts, t, w))

def step(x: B.Live) -> B.Live:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, B.State{cells, order, +levels, clock, warm, fault}}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      B.after(B.Plant{parts, feeds}, B.close(ran(parts, t, B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), now, fault))

law step_same:
  for x: B.Live
  {step(x) == B.step(x) : B.Live}

def step_same(x):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +p = B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})
      Equal.cong(B.Pour, B.Live, z => B.after(B.Plant{parts, feeds}, B.close(z, now, fault)), ran(parts, t, p), B.ran(parts, t, p), ran_same(parts, t, p))

law steps_same:
  for n: Nat
  for +x: B.Live
  {C.run(~B.Live, ~step, n, x) == C.run(~B.Live, ~B.step, n, x) : B.Live}

def steps_same(n, x):
  match n:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(B.Live, step(x), B.step(x), step_same(x)) : {C.run(~B.Live, ~step, p, _) == C.run(~B.Live, ~B.step, p, B.step(x)) : B.Live}
      steps_same(p, B.step(x))
