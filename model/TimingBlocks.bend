import Base
import ./Game.bend as Game
import ./Blocks.bend as B
import ./Arith.bend as A
import ./Cycle.bend as C
import ../Inventory.bend as I
import ./Law.bend as Law
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Repeat.bend as Rep
import ./Service.bend as Service
import ./Timing.bend as T

# When does a print of any blocks work, for ever, whatever the game leaves open?
#
# Law.runs asks it at the design's own rates, for every order of every block's
# neighbours and every start of the unloaders' counters: Nominal timing serves
# the request, and under Float the smelters lose only a bounded number of ticks.
# Law.keeps asks the same for every rate the outside may offer instead.
#
# quick_runs can be computed, and quick_runs_runs proves that it implies
# Law.runs, for any order in which the blocks update. quick_keeps does it for
# the second half, but only at the rates in its list (quick_keeps_at): the rates
# on offer are infinitely many, and no condition here covers them all. stops
# refutes Law.keeps from one rate at which the print makes too little.
#
# The first part shows that no block looks at a craft clock but the smelter it
# belongs to, for every block of Blocks.bend: the lemmas called f_dye say that f
# gives the same for other clocks. They were written by a program, one for each
# function of Blocks.bend; the checker checks each. The four laws
# blocks_swap, blocks_read, blocks_again and blocks_whole follow.

# ---- Other clocks ----

def word_or(p: U32, o: Maybe<&2, U32>) -> U32:
  match o:
    case Some{v}:
      v
    case None{}:
      p

# A smelter with another craft clock.
def tone(c: B.Cell, o: Maybe<&2, U32>) -> B.Cell:
  match c:
    case B.Smelt{coal, sand, made, p, turn}:
      B.Smelt{coal, sand, made, word_or(p, o), turn}
    case c:
      c

def toned(o: Maybe<&2, B.Cell>, v: Maybe<&2, U32>) -> Maybe<&2, B.Cell>:
  match o:
    case Some{c}:
      Some{tone(c, v)}
    case None{}:
      None{}

def nth(vs: +List<U32>, i: Nat) -> Maybe<&2, U32>:
  List.get(&2, U32, vs, i)

def wordm(vs: +List<U32>, i: Maybe<&2, Nat>) -> Maybe<&2, U32>:
  match i:
    case None{}:
      None{}
    case Some{k}:
      nth(vs, k)

# Word i for cell i. Only smelters take theirs.
def dye(cells: +List<B.Cell>, vs: +List<U32>) -> +List<B.Cell>:
  match cells vs:
    case Nil{} vs:
      Nil{}
    case Con{c, r} Con{v, s}:
      tone(c, Some{v}) <> dye(r, s)
    case Con{c, r} Nil{}:
      tone(c, None{}) <> dye(r, Nil{})

def dyed(w: B.Work, vs: +List<U32>) -> B.Work:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      B.Work{dye(cells, vs), done, todo, sold, wrong, lost}

def dyed_if(o: Maybe<&2, B.Work>, vs: +List<U32>) -> Maybe<&2, B.Work>:
  match o:
    case Some{w}:
      Some{dyed(w, vs)}
    case None{}:
      None{}

# A cell just updated, and the work with it.
def shaded(r: B.Moved, v: Maybe<&2, U32>, vs: +List<U32>) -> B.Moved:
  match r:
    case B.Moved{c, w}:
      B.Moved{tone(c, v), dyed(w, vs)}

def sent_dyed(s: B.Sent, vs: +List<U32>) -> B.Sent:
  match s:
    case B.Sent{t, i, w}:
      B.Sent{t, i, dyed(w, vs)}

def sent_dyed_if(o: Maybe<&2, B.Sent>, vs: +List<U32>) -> Maybe<&2, B.Sent>:
  match o:
    case Some{s}:
      Some{sent_dyed(s, vs)}
    case None{}:
      None{}

def passed_dyed(p: B.Passed, vs: +List<U32>) -> B.Passed:
  match p:
    case B.Passed{q, w}:
      B.Passed{q, dyed(w, vs)}

def fill_dyed(p: B.Fill, vs: +List<U32>) -> B.Fill:
  match p:
    case B.Fill{l, c, w}:
      B.Fill{l, c, dyed(w, vs)}

def pour_dyed(p: B.Pour, vs: +List<U32>) -> B.Pour:
  match p:
    case B.Pour{l, c, s, w}:
      B.Pour{l, c, s, dyed(w, vs)}

def dye_get(cells: +List<B.Cell>, vs: +List<U32>, i: Nat) -> {List.get(&2, B.Cell, dye(cells, vs), i) == toned(List.get(&2, B.Cell, cells, i), nth(vs, i)) : Maybe<&2, B.Cell>}:
  match cells vs i:
    case Nil{} vs i:
      {==}
    case Con{c, r} Con{v, s} 0n:
      {==}
    case Con{c, r} Con{v, s} 1n+j:
      dye_get(r, s, j)
    case Con{c, r} Nil{} 0n:
      {==}
    case Con{c, r} Nil{} 1n+j:
      dye_get(r, Nil{}, j)

def dye_set(cells: +List<B.Cell>, vs: +List<U32>, i: Nat, +c: B.Cell) -> {List.set(&2, B.Cell, dye(cells, vs), i, tone(c, nth(vs, i))) == dye(List.set(&2, B.Cell, cells, i, c), vs) : +List<B.Cell>}:
  match cells vs i:
    case Nil{} vs i:
      {==}
    case Con{d, r} Con{v, s} 0n:
      {==}
    case Con{+d, +r} Con{+v, +s} 1n++j:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, t => tone(d, Some{v}) <> t, List.set(&2, B.Cell, dye(r, s), j, tone(c, nth(s, j))), dye(List.set(&2, B.Cell, r, j, c), s), dye_set(r, s, j, c))
    case Con{d, r} Nil{} 0n:
      {==}
    case Con{+d, +r} Nil{} 1n++j:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, t => tone(d, None{}) <> t, List.set(&2, B.Cell, dye(r, Nil{}), j, tone(c, nth(Nil{}, j))), dye(List.set(&2, B.Cell, r, j, c), Nil{}), dye_set(r, Nil{}, j, c))

def work_cells(+a: +List<B.Cell>, +b: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +e: {a == b : +List<B.Cell>}) ->
    {B.Work{a, done, todo, sold, wrong, lost} == B.Work{b, done, todo, sold, wrong, lost} : B.Work}:
  Equal.cong(+List<B.Cell>, B.Work, x => B.Work{x, done, todo, sold, wrong, lost}, a, b, e)

def put_dye(+i: Nat, +c: B.Cell, +woke: Bool, w: B.Work, +vs: +List<U32>) ->
    {B.put(i, tone(c, nth(vs, i)), woke, dyed(w, vs)) == dyed(B.put(i, c, woke, w), vs) : B.Work}:
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      work_cells(List.set(&2, B.Cell, dye(cells, vs), i, tone(c, nth(vs, i))), dye(List.set(&2, B.Cell, cells, i, c), vs), done, M.wake(woke, i, todo), sold, wrong, lost, dye_set(cells, vs, i, c))

# ---- What the blocks do under other clocks ----
#
# One lemma for each function of Blocks.bend that sees the cells, in its order:
# with other clocks it does the same, and the clocks stay as they were. The
# text follows the text of Blocks.bend and was written by a program.

def cells_of_dye(+w: B.Work, +hs: +List<U32>) ->
    {B.cells_of(dyed(w, hs)) == dye(B.cells_of(w), hs) : +List<B.Cell>}:
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      {==}

def lose_dye(+w: B.Work, +hs: +List<U32>) ->
    {B.lose(dyed(w, hs)) == dyed(B.lose(w), hs) : B.Work}:
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      {==}

def cell_at_dye(+cells: +List<B.Cell>, +i: Maybe<&2, Nat>, +hs: +List<U32>) ->
    {B.cell_at(dye(cells, hs), i) == toned(B.cell_at(cells, i), wordm(hs, i)) : Maybe<&2, B.Cell>}:
  match i:
    case None{}:
      {==}
    case Some{+k}:
      dye_get(cells, hs, k)

def belted_dye(+l: Maybe<&2, M.Load>, +low: U32, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.belted(l, low) == toned(B.belted(l, low), hv) : Maybe<&2, B.Cell>}:
  match l:
    case None{}:
      {==}
    case Some{+v}:
      {==}

def belt_in_dye(+free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.belt_in(free, load, item, y, low) == toned(B.belt_in(free, load, item, y, low), hv) : Maybe<&2, B.Cell>}:
  match free:
    case True{}:
      belted_dye(M.push(load, item, y), low, hs, hv)
    case False{}:
      {==}

def belt_take_dye(+e: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +item: M.Item, +low: U32, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.belt_take(e, armored, belt, load, item, low) == toned(B.belt_take(e, armored, belt, load, item, low), hv) : Maybe<&2, B.Cell>}:
  match e:
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}
    case M.Into{+k, +side}:
      belt_in_dye(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, item, M.entry(side), low, hs, hv)

def guard_dye(+ok: Bool, +c: B.Cell, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.guard(ok, tone(c, hv)) == toned(B.guard(ok, c), hv) : Maybe<&2, B.Cell>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def oven_take_dye(+coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +item: M.Item, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.oven_take(coal, sand, made, word_or(progress, hv), turn, item) == toned(B.oven_take(coal, sand, made, progress, turn, item), hv) : Maybe<&2, B.Cell>}:
  match item:
    case M.Sand{}:
      guard_dye(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, progress, turn}, hs, hv)
    case M.Coal{}:
      guard_dye(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, progress, turn}, hs, hv)
    case M.Silicon{}:
      {==}

def hub_take_dye(+held: Maybe<&2, M.Item>, +f: B.From, +item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.hub_take(held, f, item, sand, coal, silicon) == toned(B.hub_take(held, f, item, sand, coal, silicon), hv) : Maybe<&2, B.Cell>}:
  match held:
    case None{}:
      {==}
    case Some{+i}:
      {==}

def cross_take_dye(+near: B.Four, +seen: Bool, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +dir: Game.Rot, +item: M.Item, +tock: Bool, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.cross_take(near, seen, e, n, w, s, dir, item, tock) == toned(B.cross_take(near, seen, e, n, w, s, dir, item, tock), hv) : Maybe<&2, B.Cell>}:
  match dir:
    case Game.East{}:
      guard_dye(B.lane_ok(e, B.pick4(near, Game.East{})), B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s}, hs, hv)
    case Game.North{}:
      guard_dye(B.lane_ok(n, B.pick4(near, Game.North{})), B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s}, hs, hv)
    case Game.West{}:
      guard_dye(B.lane_ok(w, B.pick4(near, Game.West{})), B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s}, hs, hv)
    case Game.South{}:
      guard_dye(B.lane_ok(s, B.pick4(near, Game.South{})), B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))}, hs, hv)

def stock_add_dye(+item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had) == tone(B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had), hv) : B.Cell}:
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def span_take_dye(+to: Maybe<&2, B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From, +item: M.Item, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item) == toned(B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item), hv) : Maybe<&2, B.Cell>}:
  Equal.trans(Maybe<&2, B.Cell>, B.guard(Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir)), B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)), B.guard(Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir)), tone(B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had), hv)), toned(B.guard(Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir)), B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)), hv), Equal.cong(B.Cell, Maybe<&2, B.Cell>, y_ => B.guard(Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir)), y_), B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had), tone(B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had), hv), stock_add_dye(item, sand, coal, silicon, take, turn, buffer, count, had, hs, hv)), guard_dye(Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir)), B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had), hs, hv))

def tray_in_dye(+ok: Bool, +item: M.Item, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.tray_in(ok, item, count, cool, warm, turn) == toned(B.tray_in(ok, item, count, cool, warm, turn), hv) : Maybe<&2, B.Cell>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def tray_take_dye(+dock: B.Dock, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +f: B.From, +item: M.Item, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.tray_take(dock, front, last, count, cool, warm, turn, f, item) == toned(B.tray_take(dock, front, last, count, cool, warm, turn, f, item), hv) : Maybe<&2, B.Cell>}:
  tray_in_dye(B.loads(dock) && (Nat.is_eq(warm, 0n) && ((Nat.is_eq(count, 0n) || B.is_item(last, item)) && (Nat.is_lt(count, 10n) && Bool.not(B.is_place(front, B.index_of(f)))))), item, count, cool, warm, turn, hs, hv)

def take_dye(+part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.take(part, toned(cell, hv), dir, f, item, tock) == toned(B.take(part, cell, dir, f, item, tock), hv) : Maybe<&2, B.Cell>}:
  match part:
    case None{}:
      {==}
    case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+load, +low, +nap}}:
          belt_take_dye(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, hs, hv)
        case Some{B.Smelt{+coal6_, +sand7_, +made8_, +progress9_, +turn10_}}:
          {==}
        case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
          {==}
        case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
          {==}
        case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
          {==}
        case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
          {==}
        case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
          {==}
        case Some{B.Tray{+last38_, +count39_, +full40_, +cool41_, +warm42_, +turn43_}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Oven{+powered, +gain, +full, +near}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+load3_, +low4_, +nap5_}}:
          {==}
        case Some{B.Smelt{+coal, +sand, +made, +progress, +turn}}:
          oven_take_dye(coal, sand, made, progress, turn, item, hs, hv)
        case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
          {==}
        case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
          {==}
        case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
          {==}
        case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
          {==}
        case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
          {==}
        case Some{B.Tray{+last38_, +count39_, +full40_, +cool41_, +warm42_, +turn43_}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Hub{+near}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+load3_, +low4_, +nap5_}}:
          {==}
        case Some{B.Smelt{+coal6_, +sand7_, +made8_, +progress9_, +turn10_}}:
          {==}
        case Some{B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}}:
          hub_take_dye(held, f, item, sand, coal, silicon, hs, hv)
        case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
          {==}
        case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
          {==}
        case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
          {==}
        case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
          {==}
        case Some{B.Tray{+last38_, +count39_, +full40_, +cool41_, +warm42_, +turn43_}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Cross{+near}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+load3_, +low4_, +nap5_}}:
          {==}
        case Some{B.Smelt{+coal6_, +sand7_, +made8_, +progress9_, +turn10_}}:
          {==}
        case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
          {==}
        case Some{B.Lanes{+seen, +e, +n, +w, +s}}:
          cross_take_dye(near, seen, e, n, w, s, dir, item, tock, hs, hv)
        case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
          {==}
        case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
          {==}
        case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
          {==}
        case Some{B.Tray{+last38_, +count39_, +full40_, +cool41_, +warm42_, +turn43_}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Span{+phase, +powered, +to, +open, +near}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+load3_, +low4_, +nap5_}}:
          {==}
        case Some{B.Smelt{+coal6_, +sand7_, +made8_, +progress9_, +turn10_}}:
          {==}
        case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
          {==}
        case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
          {==}
        case Some{B.Stock{+sand, +coal, +silicon, +tk, +turn, +buffer, +count, +had}}:
          span_take_dye(to, sand, coal, silicon, tk, turn, buffer, count, had, dir, f, item, hs, hv)
        case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
          {==}
        case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
          {==}
        case Some{B.Tray{+last38_, +count39_, +full40_, +cool41_, +warm42_, +turn43_}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Gate{+kind19_, +item20_, +near21_}}:
      {==}
    case Some{B.Lifter{+item22_, +unit23_, +full24_}}:
      {==}
    case Some{B.Stack{+dock, +front, +near}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+load3_, +low4_, +nap5_}}:
          {==}
        case Some{B.Smelt{+coal6_, +sand7_, +made8_, +progress9_, +turn10_}}:
          {==}
        case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
          {==}
        case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
          {==}
        case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
          {==}
        case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
          {==}
        case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
          {==}
        case Some{B.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          tray_take_dye(dock, front, last, count, cool, warm, turn, f, item, hs, hv)
        case Some{B.Still{}}:
          {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def taken_dye(+c: Maybe<&2, B.Cell>, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.taken(toned(c, hv)) == B.taken(c) : Bool}:
  match c:
    case None{}:
      {==}
    case Some{+v}:
      {==}

def accepts_dye(+fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +hs: +List<U32>) ->
    {B.accepts(fuel, parts, dye(cells, hs), me, part, toned(cell, wordm(hs, me)), dir, f, item) == B.accepts(fuel, parts, cells, me, part, cell, dir, f, item) : Bool}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      match part:
        case None{}:
          Equal.trans(Bool, B.taken(B.take(None{}, toned(cell, wordm(hs, me)), dir, f, item, False{})), B.taken(toned(B.take(None{}, cell, dir, f, item, False{}), wordm(hs, me))), B.taken(B.take(None{}, cell, dir, f, item, False{})), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.taken(y_), B.take(None{}, toned(cell, wordm(hs, me)), dir, f, item, False{}), toned(B.take(None{}, cell, dir, f, item, False{}), wordm(hs, me)), take_dye(None{}, cell, dir, f, item, False{}, hs, wordm(hs, me))), taken_dye(B.take(None{}, cell, dir, f, item, False{}), hs, wordm(hs, me)))
        case Some{B.Track{+speed3_, +armored4_, +rot5_, +front6_, +aligned7_}}:
          Equal.trans(Bool, B.taken(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, toned(cell, wordm(hs, me)), dir, f, item, False{})), B.taken(toned(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, False{}), wordm(hs, me))), B.taken(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, False{})), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.taken(y_), B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, toned(cell, wordm(hs, me)), dir, f, item, False{}), toned(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, False{}), wordm(hs, me)), take_dye(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, False{}, hs, wordm(hs, me))), taken_dye(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, False{}), hs, wordm(hs, me)))
        case Some{B.Oven{+powered8_, +gain9_, +full10_, +near11_}}:
          Equal.trans(Bool, B.taken(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, toned(cell, wordm(hs, me)), dir, f, item, False{})), B.taken(toned(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, False{}), wordm(hs, me))), B.taken(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, False{})), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.taken(y_), B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, toned(cell, wordm(hs, me)), dir, f, item, False{}), toned(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, False{}), wordm(hs, me)), take_dye(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, False{}, hs, wordm(hs, me))), taken_dye(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, False{}), hs, wordm(hs, me)))
        case Some{B.Hub{+near12_}}:
          Equal.trans(Bool, B.taken(B.take(Some{B.Hub{near12_}}, toned(cell, wordm(hs, me)), dir, f, item, False{})), B.taken(toned(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, False{}), wordm(hs, me))), B.taken(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, False{})), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.taken(y_), B.take(Some{B.Hub{near12_}}, toned(cell, wordm(hs, me)), dir, f, item, False{}), toned(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, False{}), wordm(hs, me)), take_dye(Some{B.Hub{near12_}}, cell, dir, f, item, False{}, hs, wordm(hs, me))), taken_dye(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, False{}), hs, wordm(hs, me)))
        case Some{B.Cross{+near13_}}:
          Equal.trans(Bool, B.taken(B.take(Some{B.Cross{near13_}}, toned(cell, wordm(hs, me)), dir, f, item, False{})), B.taken(toned(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, False{}), wordm(hs, me))), B.taken(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, False{})), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.taken(y_), B.take(Some{B.Cross{near13_}}, toned(cell, wordm(hs, me)), dir, f, item, False{}), toned(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, False{}), wordm(hs, me)), take_dye(Some{B.Cross{near13_}}, cell, dir, f, item, False{}, hs, wordm(hs, me))), taken_dye(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, False{}), hs, wordm(hs, me)))
        case Some{B.Span{+phase14_, +powered15_, +to16_, +open17_, +near18_}}:
          Equal.trans(Bool, B.taken(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, toned(cell, wordm(hs, me)), dir, f, item, False{})), B.taken(toned(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, False{}), wordm(hs, me))), B.taken(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, False{})), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.taken(y_), B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, toned(cell, wordm(hs, me)), dir, f, item, False{}), toned(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, False{}), wordm(hs, me)), take_dye(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, False{}, hs, wordm(hs, me))), taken_dye(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, False{}), hs, wordm(hs, me)))
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case None{}:
              {==}
            case Some{B.Belt{+load3_, +low4_, +nap5_}}:
              {==}
            case Some{B.Smelt{+coal6_, +sand7_, +made8_, +progress9_, +turn10_}}:
              {==}
            case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
              {==}
            case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
              {==}
            case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
              {==}
            case Some{B.Flips{+e, +n, +w, +s}}:
              Equal.cong(Bool, Bool, y_ => Bool.not(B.third_of(f)) && y_, B.going(B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, dye(cells, hs), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(dye(cells, hs), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s})), B.going(B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s})), Equal.cong(B.Pick, Bool, y_ => B.going(y_), B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, dye(cells, hs), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(dye(cells, hs), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s}), B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s}), Equal.trans(B.Pick, B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, dye(cells, hs), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(dye(cells, hs), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s}), B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s}), B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s}), Equal.cong(Bool, B.Pick, y_ => B.plan(kind, B.straight(kind, set, item), dir, y_, B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s}), B.accepts(p, parts, dye(cells, hs), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(dye(cells, hs), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), Equal.trans(Bool, B.accepts(p, parts, dye(cells, hs), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(dye(cells, hs), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), toned(B.cell_at(cells, B.pick4(near, dir)), wordm(hs, B.pick4(near, dir))), dir, B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.accepts(p, parts, dye(cells, hs), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), y_, dir, B.onward(me, kind, f), item), B.cell_at(dye(cells, hs), B.pick4(near, dir)), toned(B.cell_at(cells, B.pick4(near, dir)), wordm(hs, B.pick4(near, dir))), cell_at_dye(cells, B.pick4(near, dir), hs)), accepts_dye(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item, hs))), Equal.trans(B.Pick, B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s}), B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s}), B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s}), Equal.cong(Bool, B.Pick, y_ => B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), y_, B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w, s}), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), Equal.trans(Bool, B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), toned(B.cell_at(cells, B.pick4(near, B.right(dir))), wordm(hs, B.pick4(near, B.right(dir)))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), y_, B.right(dir), B.onward(me, kind, f), item), B.cell_at(dye(cells, hs), B.pick4(near, B.right(dir))), toned(B.cell_at(cells, B.pick4(near, B.right(dir))), wordm(hs, B.pick4(near, B.right(dir)))), cell_at_dye(cells, B.pick4(near, B.right(dir)), hs)), accepts_dye(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item, hs))), Equal.cong(Bool, B.Pick, y_ => B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), y_, B.Sides{e, n, w, s}), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), Equal.trans(Bool, B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(dye(cells, hs), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), toned(B.cell_at(cells, B.pick4(near, B.left(dir))), wordm(hs, B.pick4(near, B.left(dir)))), B.left(dir), B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.accepts(p, parts, dye(cells, hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), y_, B.left(dir), B.onward(me, kind, f), item), B.cell_at(dye(cells, hs), B.pick4(near, B.left(dir))), toned(B.cell_at(cells, B.pick4(near, B.left(dir))), wordm(hs, B.pick4(near, B.left(dir)))), cell_at_dye(cells, B.pick4(near, B.left(dir)), hs)), accepts_dye(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item, hs)))))))
            case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
              {==}
            case Some{B.Tray{+last38_, +count39_, +full40_, +cool41_, +warm42_, +turn43_}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case Some{B.Lifter{+item22_, +unit23_, +full24_}}:
          Equal.trans(Bool, B.taken(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, toned(cell, wordm(hs, me)), dir, f, item, False{})), B.taken(toned(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, False{}), wordm(hs, me))), B.taken(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, False{})), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.taken(y_), B.take(Some{B.Lifter{item22_, unit23_, full24_}}, toned(cell, wordm(hs, me)), dir, f, item, False{}), toned(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, False{}), wordm(hs, me)), take_dye(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, False{}, hs, wordm(hs, me))), taken_dye(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, False{}), hs, wordm(hs, me)))
        case Some{B.Stack{+dock25_, +front26_, +near27_}}:
          Equal.trans(Bool, B.taken(B.take(Some{B.Stack{dock25_, front26_, near27_}}, toned(cell, wordm(hs, me)), dir, f, item, False{})), B.taken(toned(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, False{}), wordm(hs, me))), B.taken(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, False{})), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.taken(y_), B.take(Some{B.Stack{dock25_, front26_, near27_}}, toned(cell, wordm(hs, me)), dir, f, item, False{}), toned(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, False{}), wordm(hs, me)), take_dye(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, False{}, hs, wordm(hs, me))), taken_dye(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, False{}), hs, wordm(hs, me)))
        case Some{B.Sink{}}:
          {==}
        case Some{B.Fixed{}}:
          Equal.trans(Bool, B.taken(B.take(Some{B.Fixed{}}, toned(cell, wordm(hs, me)), dir, f, item, False{})), B.taken(toned(B.take(Some{B.Fixed{}}, cell, dir, f, item, False{}), wordm(hs, me))), B.taken(B.take(Some{B.Fixed{}}, cell, dir, f, item, False{})), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.taken(y_), B.take(Some{B.Fixed{}}, toned(cell, wordm(hs, me)), dir, f, item, False{}), toned(B.take(Some{B.Fixed{}}, cell, dir, f, item, False{}), wordm(hs, me)), take_dye(Some{B.Fixed{}}, cell, dir, f, item, False{}, hs, wordm(hs, me))), taken_dye(B.take(Some{B.Fixed{}}, cell, dir, f, item, False{}), hs, wordm(hs, me)))

def asleep_dye(+c: Maybe<&2, B.Cell>, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.asleep(toned(c, hv)) == B.asleep(c) : Bool}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+load, +low, +nap}}:
      {==}
    case Some{B.Smelt{+coal6_, +sand7_, +made8_, +progress9_, +turn10_}}:
      {==}
    case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
      {==}
    case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
      {==}
    case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
      {==}
    case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
      {==}
    case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
      {==}
    case Some{B.Tray{+last38_, +count39_, +full40_, +cool41_, +warm42_, +turn43_}}:
      {==}
    case Some{B.Still{}}:
      {==}

def stored_dye(+got: Maybe<&2, B.Cell>, +woke: Bool, +me: Maybe<&2, Nat>, +w: B.Work, +hs: +List<U32>) ->
    {B.stored(toned(got, wordm(hs, me)), woke, me, dyed(w, hs)) == dyed(B.stored(got, woke, me, w), hs) : B.Work}:
  match got:
    case None{}:
      lose_dye(w, hs)
    case Some{+c}:
      match me:
        case None{}:
          lose_dye(w, hs)
        case Some{+i}:
          put_dye(i, c, woke, w, hs)

def ship_dye(+item: M.Item, +w: B.Work, +hs: +List<U32>) ->
    {B.ship(item, dyed(w, hs)) == dyed(B.ship(item, w), hs) : B.Work}:
  match item w:
    case M.Sand{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      {==}
    case M.Coal{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      {==}
    case M.Silicon{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      {==}

def toggle_dye(+f: B.Sides, +d: Game.Rot, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.toggle(f, d) == tone(B.toggle(f, d), hv) : B.Cell}:
  match f:
    case B.Sides{+e, +n, +w, +s}:
      match d:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}

def flip_dye(+me: Maybe<&2, Nat>, +p: B.Pick, +f: B.Sides, +w: B.Work, +hs: +List<U32>) ->
    {B.flip(me, p, f, dyed(w, hs)) == dyed(B.flip(me, p, f, w), hs) : B.Work}:
  match p:
    case B.Stay{}:
      {==}
    case B.Go{+turn2_, None{}}:
      {==}
    case B.Go{+turn, Some{+d}}:
      Equal.trans(B.Work, B.stored(Some{B.toggle(f, d)}, False{}, me, dyed(w, hs)), B.stored(toned(Some{B.toggle(f, d)}, wordm(hs, me)), False{}, me, dyed(w, hs)), dyed(B.stored(Some{B.toggle(f, d)}, False{}, me, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.stored(y_, False{}, me, dyed(w, hs)), Some{B.toggle(f, d)}, toned(Some{B.toggle(f, d)}, wordm(hs, me)), Equal.cong(B.Cell, Maybe<&2, B.Cell>, y_ => Some{y_}, B.toggle(f, d), tone(B.toggle(f, d), wordm(hs, me)), toggle_dye(f, d, hs, wordm(hs, me)))), stored_dye(Some{B.toggle(f, d)}, False{}, me, w, hs))

def hand_dye(+fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +hs: +List<U32>) ->
    {B.hand(fuel, parts, t, me, part, toned(cell, wordm(hs, me)), dir, f, item, dyed(w, hs)) == dyed(B.hand(fuel, parts, t, me, part, cell, dir, f, item, w), hs) : B.Work}:
  match fuel:
    case 0n:
      lose_dye(w, hs)
    case 1n++p:
      match part:
        case None{}:
          Equal.trans(B.Work, B.stored(B.take(None{}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(None{}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), dyed(B.stored(B.take(None{}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.stored(y_, B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.take(None{}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), toned(B.take(None{}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), take_dye(None{}, cell, dir, f, item, B.tock_of(t), hs, wordm(hs, me))), Equal.trans(B.Work, B.stored(toned(B.take(None{}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(None{}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(cell), me, dyed(w, hs)), dyed(B.stored(B.take(None{}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Bool, B.Work, y_ => B.stored(toned(B.take(None{}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), y_, me, dyed(w, hs)), B.asleep(toned(cell, wordm(hs, me))), B.asleep(cell), asleep_dye(cell, hs, wordm(hs, me))), stored_dye(B.take(None{}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, hs)))
        case Some{B.Track{+speed3_, +armored4_, +rot5_, +front6_, +aligned7_}}:
          Equal.trans(B.Work, B.stored(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.stored(y_, B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), toned(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), take_dye(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, B.tock_of(t), hs, wordm(hs, me))), Equal.trans(B.Work, B.stored(toned(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(cell), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Bool, B.Work, y_ => B.stored(toned(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), y_, me, dyed(w, hs)), B.asleep(toned(cell, wordm(hs, me))), B.asleep(cell), asleep_dye(cell, hs, wordm(hs, me))), stored_dye(B.take(Some{B.Track{speed3_, armored4_, rot5_, front6_, aligned7_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, hs)))
        case Some{B.Oven{+powered8_, +gain9_, +full10_, +near11_}}:
          Equal.trans(B.Work, B.stored(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.stored(y_, B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), toned(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), take_dye(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, B.tock_of(t), hs, wordm(hs, me))), Equal.trans(B.Work, B.stored(toned(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(cell), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Bool, B.Work, y_ => B.stored(toned(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), y_, me, dyed(w, hs)), B.asleep(toned(cell, wordm(hs, me))), B.asleep(cell), asleep_dye(cell, hs, wordm(hs, me))), stored_dye(B.take(Some{B.Oven{powered8_, gain9_, full10_, near11_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, hs)))
        case Some{B.Hub{+near12_}}:
          Equal.trans(B.Work, B.stored(B.take(Some{B.Hub{near12_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.stored(y_, B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.take(Some{B.Hub{near12_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), toned(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), take_dye(Some{B.Hub{near12_}}, cell, dir, f, item, B.tock_of(t), hs, wordm(hs, me))), Equal.trans(B.Work, B.stored(toned(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(cell), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Bool, B.Work, y_ => B.stored(toned(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), y_, me, dyed(w, hs)), B.asleep(toned(cell, wordm(hs, me))), B.asleep(cell), asleep_dye(cell, hs, wordm(hs, me))), stored_dye(B.take(Some{B.Hub{near12_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, hs)))
        case Some{B.Cross{+near13_}}:
          Equal.trans(B.Work, B.stored(B.take(Some{B.Cross{near13_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.stored(y_, B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.take(Some{B.Cross{near13_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), toned(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), take_dye(Some{B.Cross{near13_}}, cell, dir, f, item, B.tock_of(t), hs, wordm(hs, me))), Equal.trans(B.Work, B.stored(toned(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(cell), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Bool, B.Work, y_ => B.stored(toned(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), y_, me, dyed(w, hs)), B.asleep(toned(cell, wordm(hs, me))), B.asleep(cell), asleep_dye(cell, hs, wordm(hs, me))), stored_dye(B.take(Some{B.Cross{near13_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, hs)))
        case Some{B.Span{+phase14_, +powered15_, +to16_, +open17_, +near18_}}:
          Equal.trans(B.Work, B.stored(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.stored(y_, B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), toned(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), take_dye(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, B.tock_of(t), hs, wordm(hs, me))), Equal.trans(B.Work, B.stored(toned(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(cell), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Bool, B.Work, y_ => B.stored(toned(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), y_, me, dyed(w, hs)), B.asleep(toned(cell, wordm(hs, me))), B.asleep(cell), asleep_dye(cell, hs, wordm(hs, me))), stored_dye(B.take(Some{B.Span{phase14_, powered15_, to16_, open17_, near18_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, hs)))
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case None{}:
              lose_dye(w, hs)
            case Some{B.Belt{+load3_, +low4_, +nap5_}}:
              lose_dye(w, hs)
            case Some{B.Smelt{+coal6_, +sand7_, +made8_, +progress9_, +turn10_}}:
              lose_dye(w, hs)
            case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
              lose_dye(w, hs)
            case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
              lose_dye(w, hs)
            case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
              lose_dye(w, hs)
            case Some{B.Flips{+e, +n, +w2, +s}}:
              +pick = {B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}) : B.Pick}
              +pick2 = {B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}) : B.Pick}
              +pick_e = {Equal.trans(B.Pick, B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), Equal.cong(Bool, B.Pick, y_ => B.plan(kind, B.straight(kind, set, item), dir, y_, B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), Equal.trans(Bool, B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), Equal.cong(+List<B.Cell>, Bool, y_ => B.accepts(p, parts, y_, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), Equal.trans(Bool, B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), toned(B.cell_at(B.cells_of(w), B.pick4(near, dir)), wordm(hs, B.pick4(near, dir))), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), y_, dir, B.onward(me, kind, f), item), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, dir)), toned(B.cell_at(B.cells_of(w), B.pick4(near, dir)), wordm(hs, B.pick4(near, dir))), Equal.trans(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, dir)), B.cell_at(dye(B.cells_of(w), hs), B.pick4(near, dir)), toned(B.cell_at(B.cells_of(w), B.pick4(near, dir)), wordm(hs, B.pick4(near, dir))), Equal.cong(+List<B.Cell>, Maybe<&2, B.Cell>, y_ => B.cell_at(y_, B.pick4(near, dir)), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), cell_at_dye(B.cells_of(w), B.pick4(near, dir), hs))), accepts_dye(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item, hs)))), Equal.trans(B.Pick, B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), Equal.cong(Bool, B.Pick, y_ => B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), y_, B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), Equal.trans(Bool, B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), Equal.cong(+List<B.Cell>, Bool, y_ => B.accepts(p, parts, y_, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), Equal.trans(Bool, B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), toned(B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), wordm(hs, B.pick4(near, B.right(dir)))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), y_, B.right(dir), B.onward(me, kind, f), item), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), toned(B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), wordm(hs, B.pick4(near, B.right(dir)))), Equal.trans(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.right(dir))), B.cell_at(dye(B.cells_of(w), hs), B.pick4(near, B.right(dir))), toned(B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), wordm(hs, B.pick4(near, B.right(dir)))), Equal.cong(+List<B.Cell>, Maybe<&2, B.Cell>, y_ => B.cell_at(y_, B.pick4(near, B.right(dir))), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), cell_at_dye(B.cells_of(w), B.pick4(near, B.right(dir)), hs))), accepts_dye(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item, hs)))), Equal.cong(Bool, B.Pick, y_ => B.plan(kind, B.straight(kind, set, item), dir, B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), y_, B.Sides{e, n, w2, s}), B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), Equal.trans(Bool, B.accepts(p, parts, B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), Equal.cong(+List<B.Cell>, Bool, y_ => B.accepts(p, parts, y_, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), Equal.trans(Bool, B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), toned(B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), wordm(hs, B.pick4(near, B.left(dir)))), B.left(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.accepts(p, parts, dye(B.cells_of(w), hs), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), y_, B.left(dir), B.onward(me, kind, f), item), B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), toned(B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), wordm(hs, B.pick4(near, B.left(dir)))), Equal.trans(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(dyed(w, hs)), B.pick4(near, B.left(dir))), B.cell_at(dye(B.cells_of(w), hs), B.pick4(near, B.left(dir))), toned(B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), wordm(hs, B.pick4(near, B.left(dir)))), Equal.cong(+List<B.Cell>, Maybe<&2, B.Cell>, y_ => B.cell_at(y_, B.pick4(near, B.left(dir))), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), cell_at_dye(B.cells_of(w), B.pick4(near, B.left(dir)), hs))), accepts_dye(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item, hs)))))) : {pick2 == pick : B.Pick}}
              +v = {B.flip(me, pick, B.Sides{e, n, w2, s}, w) : B.Work}
              +v2 = {B.flip(me, pick2, B.Sides{e, n, w2, s}, dyed(w, hs)) : B.Work}
              +v_e = {Equal.trans(B.Work, B.flip(me, pick2, B.Sides{e, n, w2, s}, dyed(w, hs)), B.flip(me, pick, B.Sides{e, n, w2, s}, dyed(w, hs)), dyed(B.flip(me, pick, B.Sides{e, n, w2, s}, w), hs), Equal.cong(B.Pick, B.Work, y_ => B.flip(me, y_, B.Sides{e, n, w2, s}, dyed(w, hs)), pick2, pick, pick_e), flip_dye(me, pick, B.Sides{e, n, w2, s}, w, hs)) : {v2 == dyed(v, hs) : B.Work}}
              Equal.trans(B.Work, B.hand(p, parts, t, B.target(near, pick2), B.part_at(parts, B.target(near, pick2)), B.cell_at(B.cells_of(v2), B.target(near, pick2)), B.heading(pick2, dir), B.onward(me, kind, f), item, v2), B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick2)), B.cell_at(B.cells_of(v2), B.target(near, pick2)), B.heading(pick2, dir), B.onward(me, kind, f), item, v2), dyed(B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v), hs), Equal.cong(Maybe<&2, Nat>, B.Work, y_ => B.hand(p, parts, t, y_, B.part_at(parts, B.target(near, pick2)), B.cell_at(B.cells_of(v2), B.target(near, pick2)), B.heading(pick2, dir), B.onward(me, kind, f), item, v2), B.target(near, pick2), B.target(near, pick), Equal.cong(B.Pick, Maybe<&2, Nat>, y_ => B.target(near, y_), pick2, pick, pick_e)), Equal.trans(B.Work, B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick2)), B.cell_at(B.cells_of(v2), B.target(near, pick2)), B.heading(pick2, dir), B.onward(me, kind, f), item, v2), B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), B.cell_at(B.cells_of(v2), B.target(near, pick2)), B.heading(pick2, dir), B.onward(me, kind, f), item, v2), dyed(B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v), hs), Equal.cong(Maybe<&2, B.Part>, B.Work, y_ => B.hand(p, parts, t, B.target(near, pick), y_, B.cell_at(B.cells_of(v2), B.target(near, pick2)), B.heading(pick2, dir), B.onward(me, kind, f), item, v2), B.part_at(parts, B.target(near, pick2)), B.part_at(parts, B.target(near, pick)), Equal.cong(Maybe<&2, Nat>, Maybe<&2, B.Part>, y_ => B.part_at(parts, y_), B.target(near, pick2), B.target(near, pick), Equal.cong(B.Pick, Maybe<&2, Nat>, y_ => B.target(near, y_), pick2, pick, pick_e))), Equal.trans(B.Work, B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), B.cell_at(B.cells_of(v2), B.target(near, pick2)), B.heading(pick2, dir), B.onward(me, kind, f), item, v2), B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), toned(B.cell_at(B.cells_of(v), B.target(near, pick)), wordm(hs, B.target(near, pick))), B.heading(pick2, dir), B.onward(me, kind, f), item, v2), dyed(B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), y_, B.heading(pick2, dir), B.onward(me, kind, f), item, v2), B.cell_at(B.cells_of(v2), B.target(near, pick2)), toned(B.cell_at(B.cells_of(v), B.target(near, pick)), wordm(hs, B.target(near, pick))), Equal.trans(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(v2), B.target(near, pick2)), B.cell_at(dye(B.cells_of(v), hs), B.target(near, pick2)), toned(B.cell_at(B.cells_of(v), B.target(near, pick)), wordm(hs, B.target(near, pick))), Equal.cong(+List<B.Cell>, Maybe<&2, B.Cell>, y_ => B.cell_at(y_, B.target(near, pick2)), B.cells_of(v2), dye(B.cells_of(v), hs), Equal.trans(+List<B.Cell>, B.cells_of(v2), B.cells_of(dyed(v, hs)), dye(B.cells_of(v), hs), Equal.cong(B.Work, +List<B.Cell>, y_ => B.cells_of(y_), v2, dyed(v, hs), v_e), cells_of_dye(v, hs))), Equal.trans(Maybe<&2, B.Cell>, B.cell_at(dye(B.cells_of(v), hs), B.target(near, pick2)), B.cell_at(dye(B.cells_of(v), hs), B.target(near, pick)), toned(B.cell_at(B.cells_of(v), B.target(near, pick)), wordm(hs, B.target(near, pick))), Equal.cong(Maybe<&2, Nat>, Maybe<&2, B.Cell>, y_ => B.cell_at(dye(B.cells_of(v), hs), y_), B.target(near, pick2), B.target(near, pick), Equal.cong(B.Pick, Maybe<&2, Nat>, y_ => B.target(near, y_), pick2, pick, pick_e)), cell_at_dye(B.cells_of(v), B.target(near, pick), hs)))), Equal.trans(B.Work, B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), toned(B.cell_at(B.cells_of(v), B.target(near, pick)), wordm(hs, B.target(near, pick))), B.heading(pick2, dir), B.onward(me, kind, f), item, v2), B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), toned(B.cell_at(B.cells_of(v), B.target(near, pick)), wordm(hs, B.target(near, pick))), B.heading(pick, dir), B.onward(me, kind, f), item, v2), dyed(B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v), hs), Equal.cong(Game.Rot, B.Work, y_ => B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), toned(B.cell_at(B.cells_of(v), B.target(near, pick)), wordm(hs, B.target(near, pick))), y_, B.onward(me, kind, f), item, v2), B.heading(pick2, dir), B.heading(pick, dir), Equal.cong(B.Pick, Game.Rot, y_ => B.heading(y_, dir), pick2, pick, pick_e)), Equal.trans(B.Work, B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), toned(B.cell_at(B.cells_of(v), B.target(near, pick)), wordm(hs, B.target(near, pick))), B.heading(pick, dir), B.onward(me, kind, f), item, v2), B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), toned(B.cell_at(B.cells_of(v), B.target(near, pick)), wordm(hs, B.target(near, pick))), B.heading(pick, dir), B.onward(me, kind, f), item, dyed(v, hs)), dyed(B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v), hs), Equal.cong(B.Work, B.Work, y_ => B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), toned(B.cell_at(B.cells_of(v), B.target(near, pick)), wordm(hs, B.target(near, pick))), B.heading(pick, dir), B.onward(me, kind, f), item, y_), v2, dyed(v, hs), v_e), hand_dye(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)), B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v, hs))))))
            case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
              lose_dye(w, hs)
            case Some{B.Tray{+last38_, +count39_, +full40_, +cool41_, +warm42_, +turn43_}}:
              lose_dye(w, hs)
            case Some{B.Still{}}:
              lose_dye(w, hs)
        case Some{B.Lifter{+item22_, +unit23_, +full24_}}:
          Equal.trans(B.Work, B.stored(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.stored(y_, B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.take(Some{B.Lifter{item22_, unit23_, full24_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), toned(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), take_dye(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, B.tock_of(t), hs, wordm(hs, me))), Equal.trans(B.Work, B.stored(toned(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(cell), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Bool, B.Work, y_ => B.stored(toned(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), y_, me, dyed(w, hs)), B.asleep(toned(cell, wordm(hs, me))), B.asleep(cell), asleep_dye(cell, hs, wordm(hs, me))), stored_dye(B.take(Some{B.Lifter{item22_, unit23_, full24_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, hs)))
        case Some{B.Stack{+dock25_, +front26_, +near27_}}:
          Equal.trans(B.Work, B.stored(B.take(Some{B.Stack{dock25_, front26_, near27_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.stored(y_, B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.take(Some{B.Stack{dock25_, front26_, near27_}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), toned(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), take_dye(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, B.tock_of(t), hs, wordm(hs, me))), Equal.trans(B.Work, B.stored(toned(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(cell), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Bool, B.Work, y_ => B.stored(toned(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), y_, me, dyed(w, hs)), B.asleep(toned(cell, wordm(hs, me))), B.asleep(cell), asleep_dye(cell, hs, wordm(hs, me))), stored_dye(B.take(Some{B.Stack{dock25_, front26_, near27_}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, hs)))
        case Some{B.Sink{}}:
          ship_dye(item, w, hs)
        case Some{B.Fixed{}}:
          Equal.trans(B.Work, B.stored(B.take(Some{B.Fixed{}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.stored(y_, B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.take(Some{B.Fixed{}}, toned(cell, wordm(hs, me)), dir, f, item, B.tock_of(t)), toned(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), take_dye(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t), hs, wordm(hs, me))), Equal.trans(B.Work, B.stored(toned(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(toned(cell, wordm(hs, me))), me, dyed(w, hs)), B.stored(toned(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), B.asleep(cell), me, dyed(w, hs)), dyed(B.stored(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w), hs), Equal.cong(Bool, B.Work, y_ => B.stored(toned(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), wordm(hs, me)), y_, me, dyed(w, hs)), B.asleep(toned(cell, wordm(hs, me))), B.asleep(cell), asleep_dye(cell, hs, wordm(hs, me))), stored_dye(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, hs)))

def sent_dye(+ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +hs: +List<U32>) ->
    {B.sent(ok, parts, t, to, dir, f, item, dyed(w, hs)) == dyed_if(B.sent(ok, parts, t, to, dir, f, item, w), hs) : Maybe<&2, B.Work>}:
  match ok:
    case True{}:
      Equal.cong(B.Work, Maybe<&2, B.Work>, y_ => Some{y_}, B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(dyed(w, hs)), to), dir, f, item, dyed(w, hs)), dyed(B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w), hs), Equal.trans(B.Work, B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(dyed(w, hs)), to), dir, f, item, dyed(w, hs)), B.hand(3n, parts, t, to, B.part_at(parts, to), toned(B.cell_at(B.cells_of(w), to), wordm(hs, to)), dir, f, item, dyed(w, hs)), dyed(B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.hand(3n, parts, t, to, B.part_at(parts, to), y_, dir, f, item, dyed(w, hs)), B.cell_at(B.cells_of(dyed(w, hs)), to), toned(B.cell_at(B.cells_of(w), to), wordm(hs, to)), Equal.trans(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(dyed(w, hs)), to), B.cell_at(dye(B.cells_of(w), hs), to), toned(B.cell_at(B.cells_of(w), to), wordm(hs, to)), Equal.cong(+List<B.Cell>, Maybe<&2, B.Cell>, y_ => B.cell_at(y_, to), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), cell_at_dye(B.cells_of(w), to, hs))), hand_dye(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w, hs)))
    case False{}:
      {==}

def give_dye(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +hs: +List<U32>) ->
    {B.give(parts, t, to, dir, f, item, dyed(w, hs)) == dyed_if(B.give(parts, t, to, dir, f, item, w), hs) : Maybe<&2, B.Work>}:
  Equal.trans(Maybe<&2, B.Work>, B.sent(B.accepts(3n, parts, B.cells_of(dyed(w, hs)), to, B.part_at(parts, to), B.cell_at(B.cells_of(dyed(w, hs)), to), dir, f, item), parts, t, to, dir, f, item, dyed(w, hs)), B.sent(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, dyed(w, hs)), dyed_if(B.sent(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w), hs), Equal.cong(Bool, Maybe<&2, B.Work>, y_ => B.sent(y_, parts, t, to, dir, f, item, dyed(w, hs)), B.accepts(3n, parts, B.cells_of(dyed(w, hs)), to, B.part_at(parts, to), B.cell_at(B.cells_of(dyed(w, hs)), to), dir, f, item), B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), Equal.trans(Bool, B.accepts(3n, parts, B.cells_of(dyed(w, hs)), to, B.part_at(parts, to), B.cell_at(B.cells_of(dyed(w, hs)), to), dir, f, item), B.accepts(3n, parts, dye(B.cells_of(w), hs), to, B.part_at(parts, to), B.cell_at(B.cells_of(dyed(w, hs)), to), dir, f, item), B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), Equal.cong(+List<B.Cell>, Bool, y_ => B.accepts(3n, parts, y_, to, B.part_at(parts, to), B.cell_at(B.cells_of(dyed(w, hs)), to), dir, f, item), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), Equal.trans(Bool, B.accepts(3n, parts, dye(B.cells_of(w), hs), to, B.part_at(parts, to), B.cell_at(B.cells_of(dyed(w, hs)), to), dir, f, item), B.accepts(3n, parts, dye(B.cells_of(w), hs), to, B.part_at(parts, to), toned(B.cell_at(B.cells_of(w), to), wordm(hs, to)), dir, f, item), B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.accepts(3n, parts, dye(B.cells_of(w), hs), to, B.part_at(parts, to), y_, dir, f, item), B.cell_at(B.cells_of(dyed(w, hs)), to), toned(B.cell_at(B.cells_of(w), to), wordm(hs, to)), Equal.trans(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(dyed(w, hs)), to), B.cell_at(dye(B.cells_of(w), hs), to), toned(B.cell_at(B.cells_of(w), to), wordm(hs, to)), Equal.cong(+List<B.Cell>, Maybe<&2, B.Cell>, y_ => B.cell_at(y_, to), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), cell_at_dye(B.cells_of(w), to, hs))), accepts_dye(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, hs)))), sent_dye(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, hs))

def low_of_dye(+c: Maybe<&2, B.Cell>, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.low_of(toned(c, hv)) == B.low_of(c) : U32}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+load, +low, +nap}}:
      {==}
    case Some{B.Smelt{+coal6_, +sand7_, +made8_, +progress9_, +turn10_}}:
      {==}
    case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
      {==}
    case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
      {==}
    case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
      {==}
    case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
      {==}
    case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
      {==}
    case Some{B.Tray{+last38_, +count39_, +full40_, +cool41_, +warm42_, +turn43_}}:
      {==}
    case Some{B.Still{}}:
      {==}

def limit_dye(aligned: Bool, +front: Maybe<&2, Nat>, +cells: +List<B.Cell>, +hs: +List<U32>) -> {B.limit(aligned, front, dye(cells, hs)) == B.limit(aligned, front, cells) : U32}:
  match aligned:
    case True{}:
      +a = {B.cell_at(cells, front) : Maybe<&2, B.Cell>}
      Equal.cong(U32, U32, y => M.rounded((M.one() - M.above(M.gap(), y) : U32)), B.low_of(B.cell_at(dye(cells, hs), front)), B.low_of(a),
        Equal.trans(U32, B.low_of(B.cell_at(dye(cells, hs), front)), B.low_of(toned(a, wordm(hs, front))), B.low_of(a),
          Equal.cong(Maybe<&2, B.Cell>, U32, y => B.low_of(y), B.cell_at(dye(cells, hs), front), toned(a, wordm(hs, front)), cell_at_dye(cells, front, hs)), low_of_dye(a, hs, wordm(hs, front))))
    case False{}:
      {==}

def exits_dye(+end: Bool, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work, +hs: +List<U32>) ->
    {B.exits(end, parts, t, ln, item, dyed(w, hs)) == dyed_if(B.exits(end, parts, t, ln, item, w), hs) : Maybe<&2, B.Work>}:
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_dye(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w, hs)
    case False{}:
      {==}

def leave_dye(+p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work, +hs: +List<U32>) ->
    {B.leave(p, parts, t, ln, item, dyed(w, hs)) == dyed_if(B.leave(p, parts, t, ln, item, w), hs) : Maybe<&2, B.Work>}:
  exits_dye(U32.is_le(M.one(), p), parts, t, ln, item, w, hs)

def one_go_dye(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.one.go(dyed_if(gone, hs), a, p, dyed(w, hs)) == shaded(B.one.go(gone, a, p, w), hv, hs) : B.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+v}:
      {==}

def move1_dye(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.move1(a, p, parts, t, ln, dyed(w, hs)) == shaded(B.move1(a, p, parts, t, ln, w), hv, hs) : B.Moved}:
  Equal.trans(B.Moved, B.one.go(B.leave(p, parts, t, ln, a, dyed(w, hs)), a, p, dyed(w, hs)), B.one.go(dyed_if(B.leave(p, parts, t, ln, a, w), hs), a, p, dyed(w, hs)), shaded(B.one.go(B.leave(p, parts, t, ln, a, w), a, p, w), hv, hs), Equal.cong(Maybe<&2, B.Work>, B.Moved, y_ => B.one.go(y_, a, p, dyed(w, hs)), B.leave(p, parts, t, ln, a, dyed(w, hs)), dyed_if(B.leave(p, parts, t, ln, a, w), hs), leave_dye(p, parts, t, ln, a, w, hs)), one_go_dye(B.leave(p, parts, t, ln, a, w), a, p, w, hs, hv))

def two_go_dye(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.two.go(dyed_if(gone, hs), a, p, b, q, speed, lim, parts, t, ln, dyed(w, hs)) == shaded(B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w), hv, hs) : B.Moved}:
  match gone:
    case None{}:
      +q1 = {M.follow(q, p, speed, lim) : U32}
      {==}
    case Some{+v}:
      move1_dye(b, M.lead(q, speed, lim), parts, t, ln, v, hs, hv)

def move2_dye(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.move2(a, p, b, q, speed, lim, parts, t, ln, dyed(w, hs)) == shaded(B.move2(a, p, b, q, speed, lim, parts, t, ln, w), hv, hs) : B.Moved}:
  Equal.trans(B.Moved, B.two.go(B.leave(p, parts, t, ln, a, dyed(w, hs)), a, p, b, q, speed, lim, parts, t, ln, dyed(w, hs)), B.two.go(dyed_if(B.leave(p, parts, t, ln, a, w), hs), a, p, b, q, speed, lim, parts, t, ln, dyed(w, hs)), shaded(B.two.go(B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w), hv, hs), Equal.cong(Maybe<&2, B.Work>, B.Moved, y_ => B.two.go(y_, a, p, b, q, speed, lim, parts, t, ln, dyed(w, hs)), B.leave(p, parts, t, ln, a, dyed(w, hs)), dyed_if(B.leave(p, parts, t, ln, a, w), hs), leave_dye(p, parts, t, ln, a, w, hs)), two_go_dye(B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, hs, hv))

def three_go_dye(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.three.go(dyed_if(gone, hs), a, p, b, q, c, r, speed, lim, parts, t, ln, dyed(w, hs)) == shaded(B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w), hv, hs) : B.Moved}:
  match gone:
    case None{}:
      +q1 = {M.follow(q, p, speed, lim) : U32}
      +r1 = {M.follow(r, q1, speed, lim) : U32}
      {==}
    case Some{+v}:
      move2_dye(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v, hs, hv)

def move3_dye(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, dyed(w, hs)) == shaded(B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w), hv, hs) : B.Moved}:
  Equal.trans(B.Moved, B.three.go(B.leave(p, parts, t, ln, a, dyed(w, hs)), a, p, b, q, c, r, speed, lim, parts, t, ln, dyed(w, hs)), B.three.go(dyed_if(B.leave(p, parts, t, ln, a, w), hs), a, p, b, q, c, r, speed, lim, parts, t, ln, dyed(w, hs)), shaded(B.three.go(B.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w), hv, hs), Equal.cong(Maybe<&2, B.Work>, B.Moved, y_ => B.three.go(y_, a, p, b, q, c, r, speed, lim, parts, t, ln, dyed(w, hs)), B.leave(p, parts, t, ln, a, dyed(w, hs)), dyed_if(B.leave(p, parts, t, ln, a, w), hs), leave_dye(p, parts, t, ln, a, w, hs)), three_go_dye(B.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w, hs, hv))

def roll_dye(+load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.roll(load, nap, speed, lim, parts, t, ln, dyed(w, hs)) == shaded(B.roll(load, nap, speed, lim, parts, t, ln, w), hv, hs) : B.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a, +p}:
      move1_dye(a, M.lead(p, speed, lim), parts, t, ln, w, hs, hv)
    case M.Two{+a, +p, +b, +q}:
      move2_dye(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, hs, hv)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      move3_dye(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w, hs, hv)

def wants_dye(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +way: B.Way, +hs: +List<U32>) ->
    {B.wants(parts, dye(cells, hs), f, o, way) == B.wants(parts, cells, f, o, way) : Maybe<&2, M.Item>}:
  match o:
    case B.Offer{+sand, +coal, +silicon, +open, +skip}:
      match way:
        case B.Way{+to, +dir}:
          +ok = {B.bit(open, dir) && Bool.not(B.skipped(skip, to)) : Bool}
          Equal.trans(Maybe<&2, M.Item>, B.first3(ok && (sand && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Sand{})), ok && (coal && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Coal{})), ok && (silicon && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Silicon{}))), B.first3(ok && (sand && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})), ok && (coal && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Coal{})), ok && (silicon && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Silicon{}))), B.first3(ok && (sand && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})), ok && (coal && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{})), ok && (silicon && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{}))), Equal.cong(Bool, Maybe<&2, M.Item>, y_ => B.first3(y_, ok && (coal && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Coal{})), ok && (silicon && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Silicon{}))), ok && (sand && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Sand{})), ok && (sand && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})), Equal.cong(Bool, Bool, y_ => ok && y_, (sand && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Sand{})), (sand && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})), Equal.cong(Bool, Bool, y_ => sand && y_, B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Sand{}), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{}), Equal.trans(Bool, B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Sand{}), B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), dir, f, M.Sand{}), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{}), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), y_, dir, f, M.Sand{}), List.get(&2, B.Cell, dye(cells, hs), to), toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), dye_get(cells, hs, to)), accepts_dye(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{}, hs))))), Equal.trans(Maybe<&2, M.Item>, B.first3(ok && (sand && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})), ok && (coal && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Coal{})), ok && (silicon && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Silicon{}))), B.first3(ok && (sand && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})), ok && (coal && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{})), ok && (silicon && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Silicon{}))), B.first3(ok && (sand && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})), ok && (coal && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{})), ok && (silicon && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{}))), Equal.cong(Bool, Maybe<&2, M.Item>, y_ => B.first3(ok && (sand && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})), y_, ok && (silicon && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Silicon{}))), ok && (coal && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Coal{})), ok && (coal && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{})), Equal.cong(Bool, Bool, y_ => ok && y_, (coal && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Coal{})), (coal && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{})), Equal.cong(Bool, Bool, y_ => coal && y_, B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Coal{}), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{}), Equal.trans(Bool, B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Coal{}), B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), dir, f, M.Coal{}), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{}), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), y_, dir, f, M.Coal{}), List.get(&2, B.Cell, dye(cells, hs), to), toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), dye_get(cells, hs, to)), accepts_dye(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{}, hs))))), Equal.cong(Bool, Maybe<&2, M.Item>, y_ => B.first3(ok && (sand && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})), ok && (coal && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{})), y_), ok && (silicon && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Silicon{})), ok && (silicon && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{})), Equal.cong(Bool, Bool, y_ => ok && y_, (silicon && B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Silicon{})), (silicon && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{})), Equal.cong(Bool, Bool, y_ => silicon && y_, B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Silicon{}), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{}), Equal.trans(Bool, B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, f, M.Silicon{}), B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), dir, f, M.Silicon{}), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{}), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), y_, dir, f, M.Silicon{}), List.get(&2, B.Cell, dye(cells, hs), to), toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), dye_get(cells, hs, to)), accepts_dye(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{}, hs)))))))

def due_dye(+now: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +way: B.Way, +hs: +List<U32>) ->
    {B.due(now, parts, dye(cells, hs), f, o, way) == B.due(now, parts, cells, f, o, way) : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      wants_dye(parts, cells, f, o, way, hs)
    case False{}:
      {==}

def found_dye(+hs: +List<U32>, +item: Maybe<&2, M.Item>, +way: B.Way, +k: Nat, -rest: Unit -> Maybe<&2, B.Found>, -rest2: Unit -> Maybe<&2, B.Found>, +rest_e: {rest2(Unit{}) == rest(Unit{}) : Maybe<&2, B.Found>}) ->
    {B.found(item, way, k, rest2) == B.found(item, way, k, rest) : Maybe<&2, B.Found>}:
  match item:
    case None{}:
      rest_e
    case Some{+i}:
      match way:
        case B.Way{+to, +dir}:
          {==}

def seek_dye(+ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +hs: +List<U32>) ->
    {B.seek(ways, k, turn, late, parts, dye(cells, hs), f, o) == B.seek(ways, k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      Equal.trans(Maybe<&2, B.Found>, B.found(B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, dye(cells, hs), f, o, way), way, k, u => B.seek(rest, 1n+k, turn, late, parts, dye(cells, hs), f, o)), B.found(B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, way), way, k, u => B.seek(rest, 1n+k, turn, late, parts, dye(cells, hs), f, o)), B.found(B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, way), way, k, u => B.seek(rest, 1n+k, turn, late, parts, cells, f, o)), Equal.cong(Maybe<&2, M.Item>, Maybe<&2, B.Found>, y_ => B.found(y_, way, k, u => B.seek(rest, 1n+k, turn, late, parts, dye(cells, hs), f, o)), B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, dye(cells, hs), f, o, way), B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, way), due_dye(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, way, hs)), found_dye(hs, B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, way), way, k, u => B.seek(rest, 1n+k, turn, late, parts, cells, f, o), u => B.seek(rest, 1n+k, turn, late, parts, dye(cells, hs), f, o), seek_dye(rest, 1n+k, turn, late, parts, cells, f, o, hs)))

def or_early_dye(+got: Maybe<&2, B.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +hs: +List<U32>) ->
    {B.or_early(got, ways, turn, parts, dye(cells, hs), f, o) == B.or_early(got, ways, turn, parts, cells, f, o) : Maybe<&2, B.Found>}:
  match got:
    case None{}:
      seek_dye(ways, 0n, turn, False{}, parts, cells, f, o, hs)
    case Some{+x}:
      {==}

def scan_dye(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +hs: +List<U32>) ->
    {B.scan(ways, turn, parts, dye(cells, hs), f, o) == B.scan(ways, turn, parts, cells, f, o) : Maybe<&2, B.Found>}:
  Equal.trans(Maybe<&2, B.Found>, B.or_early(B.seek(ways, 0n, turn, True{}, parts, dye(cells, hs), f, o), ways, turn, parts, dye(cells, hs), f, o), B.or_early(B.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, dye(cells, hs), f, o), B.or_early(B.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o), Equal.cong(Maybe<&2, B.Found>, Maybe<&2, B.Found>, y_ => B.or_early(y_, ways, turn, parts, dye(cells, hs), f, o), B.seek(ways, 0n, turn, True{}, parts, dye(cells, hs), f, o), B.seek(ways, 0n, turn, True{}, parts, cells, f, o), seek_dye(ways, 0n, turn, True{}, parts, cells, f, o, hs)), or_early_dye(B.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o, hs))

def emit_dye(+got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work, +hs: +List<U32>) ->
    {B.emit(got, parts, t, f, dyed(w, hs)) == sent_dyed_if(B.emit(got, parts, t, f, w), hs) : Maybe<&2, B.Sent>}:
  match got:
    case None{}:
      {==}
    case Some{B.Found{+k, +to, +dir, +item}}:
      Equal.cong(B.Sent, Maybe<&2, B.Sent>, y_ => Some{y_}, B.Sent{1n+k, item, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), dir, f, item, dyed(w, hs))}, sent_dyed(B.Sent{1n+k, item, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w)}, hs), Equal.cong(B.Work, B.Sent, y_ => B.Sent{1n+k, item, y_}, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), dir, f, item, dyed(w, hs)), dyed(B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w), hs), Equal.trans(B.Work, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), dir, f, item, dyed(w, hs)), B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), toned(List.get(&2, B.Cell, B.cells_of(w), to), nth(hs, to)), dir, f, item, dyed(w, hs)), dyed(B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), y_, dir, f, item, dyed(w, hs)), List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), toned(List.get(&2, B.Cell, B.cells_of(w), to), nth(hs, to)), Equal.trans(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), List.get(&2, B.Cell, dye(B.cells_of(w), hs), to), toned(List.get(&2, B.Cell, B.cells_of(w), to), nth(hs, to)), Equal.cong(+List<B.Cell>, Maybe<&2, B.Cell>, y_ => List.get(&2, B.Cell, y_, to), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), dye_get(B.cells_of(w), hs, to))), hand_dye(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w, hs))))

def unload_dye(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work, +hs: +List<U32>) ->
    {B.unload(parts, t, me, near, turn, o, dyed(w, hs)) == sent_dyed_if(B.unload(parts, t, me, near, turn, o, w), hs) : Maybe<&2, B.Sent>}:
  Equal.trans(Maybe<&2, B.Sent>, B.emit(B.scan(near, turn, parts, B.cells_of(dyed(w, hs)), B.plain(me), o), parts, t, B.plain(me), dyed(w, hs)), B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), dyed(w, hs)), sent_dyed_if(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w), hs), Equal.cong(Maybe<&2, B.Found>, Maybe<&2, B.Sent>, y_ => B.emit(y_, parts, t, B.plain(me), dyed(w, hs)), B.scan(near, turn, parts, B.cells_of(dyed(w, hs)), B.plain(me), o), B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), Equal.trans(Maybe<&2, B.Found>, B.scan(near, turn, parts, B.cells_of(dyed(w, hs)), B.plain(me), o), B.scan(near, turn, parts, dye(B.cells_of(w), hs), B.plain(me), o), B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), Equal.cong(+List<B.Cell>, Maybe<&2, B.Found>, y_ => B.scan(near, turn, parts, y_, B.plain(me), o), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), scan_dye(near, turn, parts, B.cells_of(w), B.plain(me), o, hs))), emit_dye(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, hs))

def crafted_dye(+out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.crafted(sent_dyed_if(out, hs), coal, sand, made, word_or(progress, hv), turn, dyed(w, hs)) == shaded(B.crafted(out, coal, sand, made, progress, turn, w), hv, hs) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, +item, +v}}:
      {==}

def dumped_dye(+out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.dumped(sent_dyed_if(out, hs), coal, sand, made, word_or(progress, hv), turn, dyed(w, hs)) == shaded(B.dumped(out, coal, sand, made, progress, turn, w), hv, hs) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, +item, +v}}:
      {==}

def dump_dye(+fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: B.Moved, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.dump(fire, parts, t, me, near, shaded(r, hv, hs)) == shaded(B.dump(fire, parts, t, me, near, r), hv, hs) : B.Moved}:
  match fire:
    case True{}:
      match r:
        case B.Moved{B.Belt{+load4_, +low5_, +nap6_}, +w}:
          {==}
        case B.Moved{B.Smelt{+coal7_, +sand8_, 0n, +progress10_, +turn11_}, +w}:
          {==}
        case B.Moved{B.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +w}:
          Equal.trans(B.Moved, B.dumped(B.unload(parts, t, me, near, turn, B.silicon_only(), dyed(w, hs)), coal, sand, made, word_or(progress, hv), turn, dyed(w, hs)), B.dumped(sent_dyed_if(B.unload(parts, t, me, near, turn, B.silicon_only(), w), hs), coal, sand, made, word_or(progress, hv), turn, dyed(w, hs)), shaded(B.dumped(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, progress, turn, w), hv, hs), Equal.cong(Maybe<&2, B.Sent>, B.Moved, y_ => B.dumped(y_, coal, sand, made, word_or(progress, hv), turn, dyed(w, hs)), B.unload(parts, t, me, near, turn, B.silicon_only(), dyed(w, hs)), sent_dyed_if(B.unload(parts, t, me, near, turn, B.silicon_only(), w), hs), unload_dye(parts, t, me, near, turn, B.silicon_only(), w, hs)), dumped_dye(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, progress, turn, w, hs, hv))
        case B.Moved{B.Held{+item13_, +from14_, +gate15_, +age16_, +sand17_, +coal18_, +silicon19_}, +w}:
          {==}
        case B.Moved{B.Lanes{+seen20_, +e21_, +n22_, +w23_, +s24_}, +w}:
          {==}
        case B.Moved{B.Stock{+sand25_, +coal26_, +silicon27_, +take28_, +turn29_, +buffer30_, +count31_, +had32_}, +w}:
          {==}
        case B.Moved{B.Flips{+e33_, +n34_, +w35_, +s36_}, +w}:
          {==}
        case B.Moved{B.Lift{+timer37_, +last38_, +partners39_}, +w}:
          {==}
        case B.Moved{B.Tray{+last40_, +count41_, +full42_, +cool43_, +warm44_, +turn45_}, +w}:
          {==}
        case B.Moved{B.Still{}, +w}:
          {==}
    case False{}:
      {==}

def emptied_dye(+item: M.Item, +k: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.emptied(item, k, sand, coal, silicon) == tone(B.emptied(item, k, sand, coal, silicon), hv) : B.Cell}:
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def hub_send_dye(+go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, dyed(w, hs)) == shaded(B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w), hv, hs) : B.Moved}:
  match go:
    case True{}:
      Equal.trans(B.Moved, B.Moved{B.emptied(item, 1n+k, sand, coal, silicon), B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), dir, B.plain(me), item, dyed(w, hs))}, B.Moved{tone(B.emptied(item, 1n+k, sand, coal, silicon), hv), B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), dir, B.plain(me), item, dyed(w, hs))}, B.Moved{tone(B.emptied(item, 1n+k, sand, coal, silicon), hv), dyed(B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w), hs)}, Equal.cong(B.Cell, B.Moved, y_ => B.Moved{y_, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), dir, B.plain(me), item, dyed(w, hs))}, B.emptied(item, 1n+k, sand, coal, silicon), tone(B.emptied(item, 1n+k, sand, coal, silicon), hv), emptied_dye(item, 1n+k, sand, coal, silicon, hs, hv)), Equal.cong(B.Work, B.Moved, y_ => B.Moved{tone(B.emptied(item, 1n+k, sand, coal, silicon), hv), y_}, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), dir, B.plain(me), item, dyed(w, hs)), dyed(B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w), hs), Equal.trans(B.Work, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), dir, B.plain(me), item, dyed(w, hs)), B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), toned(List.get(&2, B.Cell, B.cells_of(w), to), nth(hs, to)), dir, B.plain(me), item, dyed(w, hs)), dyed(B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), y_, dir, B.plain(me), item, dyed(w, hs)), List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), toned(List.get(&2, B.Cell, B.cells_of(w), to), nth(hs, to)), Equal.trans(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(dyed(w, hs)), to), List.get(&2, B.Cell, dye(B.cells_of(w), hs), to), toned(List.get(&2, B.Cell, B.cells_of(w), to), nth(hs, to)), Equal.cong(+List<B.Cell>, Maybe<&2, B.Cell>, y_ => List.get(&2, B.Cell, y_, to), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), dye_get(B.cells_of(w), hs, to))), hand_dye(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w, hs))))
    case False{}:
      {==}

def hub_go_dye(+got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, dyed(w, hs)) == shaded(B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w), hv, hs) : B.Moved}:
  match got:
    case None{}:
      {==}
    case Some{B.Found{+k, +to, +dir, +it}}:
      hub_send_dye(Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w, hs, hv)

def hub_dye(+held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, dyed(w, hs)) == shaded(B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w), hv, hs) : B.Moved}:
  match held:
    case None{}:
      {==}
    case Some{+i}:
      Equal.trans(B.Moved, B.hub_go(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(dyed(w, hs)), B.plain(me), B.only(i, B.skip_if(gate, from))), parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, dyed(w, hs)), B.hub_go(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))), parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, dyed(w, hs)), shaded(B.hub_go(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))), parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w), hv, hs), Equal.cong(Maybe<&2, B.Found>, B.Moved, y_ => B.hub_go(y_, parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, dyed(w, hs)), B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(dyed(w, hs)), B.plain(me), B.only(i, B.skip_if(gate, from))), B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))), Equal.trans(Maybe<&2, B.Found>, B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(dyed(w, hs)), B.plain(me), B.only(i, B.skip_if(gate, from))), B.scan(near, B.cycle(i, sand, coal, silicon), parts, dye(B.cells_of(w), hs), B.plain(me), B.only(i, B.skip_if(gate, from))), B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))), Equal.cong(+List<B.Cell>, Maybe<&2, B.Found>, y_ => B.scan(near, B.cycle(i, sand, coal, silicon), parts, y_, B.plain(me), B.only(i, B.skip_if(gate, from))), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), scan_dye(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from)), hs))), hub_go_dye(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))), parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w, hs, hv))

def ripe_give_dye(+ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +hs: +List<U32>) ->
    {B.ripe_give(ripe, parts, t, to, dir, f, item, dyed(w, hs)) == dyed_if(B.ripe_give(ripe, parts, t, to, dir, f, item, w), hs) : Maybe<&2, B.Work>}:
  match ripe:
    case True{}:
      give_dye(parts, t, to, dir, f, item, w, hs)
    case False{}:
      {==}

def lane_go_dye(+got: Maybe<&2, B.Work>, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work, +hs: +List<U32>) ->
    {B.lane_go(dyed_if(got, hs), item, age, rest, dyed(w, hs)) == passed_dyed(B.lane_go(got, item, age, rest, w), hs) : B.Passed}:
  match got:
    case None{}:
      {==}
    case Some{+v}:
      {==}

def lane_dye(+q: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work, +hs: +List<U32>) ->
    {B.lane(q, wait, parts, t, to, dir, f, dyed(w, hs)) == passed_dyed(B.lane(q, wait, parts, t, to, dir, f, w), hs) : B.Passed}:
  match q:
    case Nil{}:
      {==}
    case Con{B.Parcel{+item, +age}, +rest}:
      Equal.trans(B.Passed, B.lane_go(B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, dyed(w, hs)), item, age, rest, dyed(w, hs)), B.lane_go(dyed_if(B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), hs), item, age, rest, dyed(w, hs)), passed_dyed(B.lane_go(B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w), hs), Equal.cong(Maybe<&2, B.Work>, B.Passed, y_ => B.lane_go(y_, item, age, rest, dyed(w, hs)), B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, dyed(w, hs)), dyed_if(B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), hs), ripe_give_dye(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, hs)), lane_go_dye(B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, hs))

def cross_s_dye(+ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.cross_s(passed_dyed(ps, hs), e, n, w, t) == shaded(B.cross_s(ps, e, n, w, t), hv, hs) : B.Moved}:
  match ps:
    case B.Passed{+s, +v}:
      {==}

def cross_w_dye(+pw: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.cross_w(passed_dyed(pw, hs), e, n, s, parts, t, me, near) == shaded(B.cross_w(pw, e, n, s, parts, t, me, near), hv, hs) : B.Moved}:
  match pw:
    case B.Passed{+w, +v}:
      Equal.trans(B.Moved, B.cross_s(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), dyed(v, hs)), e, n, w, t), B.cross_s(passed_dyed(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v), hs), e, n, w, t), shaded(B.cross_s(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v), e, n, w, t), hv, hs), Equal.cong(B.Passed, B.Moved, y_ => B.cross_s(y_, e, n, w, t), B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), dyed(v, hs)), passed_dyed(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v), hs), lane_dye(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v, hs)), cross_s_dye(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v), e, n, w, t, hs, hv))

def cross_n_dye(+pn: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.cross_n(passed_dyed(pn, hs), e, w, s, parts, t, me, near) == shaded(B.cross_n(pn, e, w, s, parts, t, me, near), hv, hs) : B.Moved}:
  match pn:
    case B.Passed{+n, +v}:
      Equal.trans(B.Moved, B.cross_w(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), dyed(v, hs)), e, n, s, parts, t, me, near), B.cross_w(passed_dyed(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v), hs), e, n, s, parts, t, me, near), shaded(B.cross_w(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v), e, n, s, parts, t, me, near), hv, hs), Equal.cong(B.Passed, B.Moved, y_ => B.cross_w(y_, e, n, s, parts, t, me, near), B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), dyed(v, hs)), passed_dyed(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v), hs), lane_dye(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v, hs)), cross_w_dye(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v), e, n, s, parts, t, me, near, hs, hv))

def cross_e_dye(+pe: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.cross_e(passed_dyed(pe, hs), n, w, s, parts, t, me, near) == shaded(B.cross_e(pe, n, w, s, parts, t, me, near), hv, hs) : B.Moved}:
  match pe:
    case B.Passed{+e, +v}:
      Equal.trans(B.Moved, B.cross_n(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), dyed(v, hs)), e, w, s, parts, t, me, near), B.cross_n(passed_dyed(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v), hs), e, w, s, parts, t, me, near), shaded(B.cross_n(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v), e, w, s, parts, t, me, near), hv, hs), Equal.cong(B.Passed, B.Moved, y_ => B.cross_n(y_, e, w, s, parts, t, me, near), B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), dyed(v, hs)), passed_dyed(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v), hs), lane_dye(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v, hs)), cross_n_dye(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v), e, w, s, parts, t, me, near, hs, hv))

def cross_dye(+e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.cross(e, n, w, s, parts, t, me, near, dyed(v, hs)) == shaded(B.cross(e, n, w, s, parts, t, me, near, v), hv, hs) : B.Moved}:
  Equal.trans(B.Moved, B.cross_e(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), dyed(v, hs)), n, w, s, parts, t, me, near), B.cross_e(passed_dyed(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), hs), n, w, s, parts, t, me, near), shaded(B.cross_e(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near), hv, hs), Equal.cong(B.Passed, B.Moved, y_ => B.cross_e(y_, n, w, s, parts, t, me, near), B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), dyed(v, hs)), passed_dyed(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), hs), lane_dye(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v, hs)), cross_e_dye(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near, hs, hv))

def bridge_out_dye(+beat: Bool, +q: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +hs: +List<U32>) ->
    {B.bridge_out(beat, q, parts, t, me, to, dir, dyed(w, hs)) == passed_dyed(B.bridge_out(beat, q, parts, t, me, to, dir, w), hs) : B.Passed}:
  match beat:
    case True{}:
      lane_dye(q, 74n, parts, t, Some{to}, dir, B.linked(me), w, hs)
    case False{}:
      {==}

def bridge_done_dye(+ps: B.Passed, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.bridge_done(passed_dyed(ps, hs), sand, coal, silicon, take, turn) == shaded(B.bridge_done(ps, sand, coal, silicon, take, turn), hv, hs) : B.Moved}:
  match ps:
    case B.Passed{+rest, +v}:
      {==}

def bridge_dye(+tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.bridge(tk, buffer, turn, parts, t, me, to, dir, dyed(w, hs)) == shaded(B.bridge(tk, buffer, turn, parts, t, me, to, dir, w), hv, hs) : B.Moved}:
  match tk:
    case B.Taken{+item, +sand, +coal, +silicon, +take}:
      Equal.trans(B.Moved, B.bridge_done(B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, dyed(w, hs)), sand, coal, silicon, take, turn), B.bridge_done(passed_dyed(B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w), hs), sand, coal, silicon, take, turn), shaded(B.bridge_done(B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w), sand, coal, silicon, take, turn), hv, hs), Equal.cong(B.Passed, B.Moved, y_ => B.bridge_done(y_, sand, coal, silicon, take, turn), B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, dyed(w, hs)), passed_dyed(B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w), hs), bridge_out_dye(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w, hs)), bridge_done_dye(B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w), sand, coal, silicon, take, turn, hs, hv))

def phase_back_dye(+got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.phase_back(dyed_if(got, hs), i, sand, coal, silicon, take, turn, count, dyed(w, hs)) == shaded(B.phase_back(got, i, sand, coal, silicon, take, turn, count, w), hv, hs) : B.Moved}:
  match got:
    case None{}:
      Equal.cong(B.Cell, B.Moved, y_ => B.Moved{y_, dyed(w, hs)}, B.stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{}), tone(B.stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{}), hv), stock_add_dye(i, sand, coal, silicon, take, turn, Nil{}, count, True{}, hs, hv))
    case Some{+v}:
      {==}

def phase_sent_dye(+tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.phase_sent(tk, count, turn, parts, t, me, to, dir, dyed(w, hs)) == shaded(B.phase_sent(tk, count, turn, parts, t, me, to, dir, w), hv, hs) : B.Moved}:
  match tk:
    case B.Taken{+item, +sand, +coal, +silicon, +take}:
      match item:
        case None{}:
          {==}
        case Some{+i}:
          Equal.trans(B.Moved, B.phase_back(B.give(parts, t, Some{to}, dir, B.linked(me), i, dyed(w, hs)), i, sand, coal, silicon, take, turn, count, dyed(w, hs)), B.phase_back(dyed_if(B.give(parts, t, Some{to}, dir, B.linked(me), i, w), hs), i, sand, coal, silicon, take, turn, count, dyed(w, hs)), shaded(B.phase_back(B.give(parts, t, Some{to}, dir, B.linked(me), i, w), i, sand, coal, silicon, take, turn, count, w), hv, hs), Equal.cong(Maybe<&2, B.Work>, B.Moved, y_ => B.phase_back(y_, i, sand, coal, silicon, take, turn, count, dyed(w, hs)), B.give(parts, t, Some{to}, dir, B.linked(me), i, dyed(w, hs)), dyed_if(B.give(parts, t, Some{to}, dir, B.linked(me), i, w), hs), give_dye(parts, t, Some{to}, dir, B.linked(me), i, w, hs)), phase_back_dye(B.give(parts, t, Some{to}, dir, B.linked(me), i, w), i, sand, coal, silicon, take, turn, count, w, hs, hv))

def phase_go_dye(+now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, dyed(w, hs)) == shaded(B.phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w), hv, hs) : B.Moved}:
  match now:
    case True{}:
      phase_sent_dye(B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, hs, hv)
    case False{}:
      {==}

def stock_less_dye(+item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.stock_less(item, sand, coal, silicon, take, turn, buffer, count) == tone(B.stock_less(item, sand, coal, silicon, take, turn, buffer, count), hv) : B.Cell}:
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def out_go_dye(+s: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.out_go(sent_dyed_if(s, hs), sand, coal, silicon, take, turn, buffer, count, dyed(w, hs)) == shaded(B.out_go(s, sand, coal, silicon, take, turn, buffer, count, w), hv, hs) : B.Moved}:
  match s:
    case None{}:
      {==}
    case Some{B.Sent{+k, +item, +v}}:
      Equal.cong(B.Cell, B.Moved, y_ => B.Moved{y_, dyed(v, hs)}, B.stock_less(item, sand, coal, silicon, take, k, buffer, count), tone(B.stock_less(item, sand, coal, silicon, take, k, buffer, count), hv), stock_less_dye(item, sand, coal, silicon, take, k, buffer, count, hs, hv))

def hand_out_dye(+sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +open: B.Sides, +near: +List<B.Way>, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, dyed(w, hs)) == shaded(B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w), hv, hs) : B.Moved}:
  Equal.trans(B.Moved, B.out_go(B.emit(B.scan(near, turn, parts, B.cells_of(dyed(w, hs)), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), dyed(w, hs)), sand, coal, silicon, take, turn, buffer, count, dyed(w, hs)), B.out_go(sent_dyed_if(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), hs), sand, coal, silicon, take, turn, buffer, count, dyed(w, hs)), shaded(B.out_go(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), sand, coal, silicon, take, turn, buffer, count, w), hv, hs), Equal.cong(Maybe<&2, B.Sent>, B.Moved, y_ => B.out_go(y_, sand, coal, silicon, take, turn, buffer, count, dyed(w, hs)), B.emit(B.scan(near, turn, parts, B.cells_of(dyed(w, hs)), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), dyed(w, hs)), sent_dyed_if(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), hs), Equal.trans(Maybe<&2, B.Sent>, B.emit(B.scan(near, turn, parts, B.cells_of(dyed(w, hs)), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), dyed(w, hs)), B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), dyed(w, hs)), sent_dyed_if(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), hs), Equal.cong(Maybe<&2, B.Found>, Maybe<&2, B.Sent>, y_ => B.emit(y_, parts, t, B.plain(me), dyed(w, hs)), B.scan(near, turn, parts, B.cells_of(dyed(w, hs)), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), Equal.trans(Maybe<&2, B.Found>, B.scan(near, turn, parts, B.cells_of(dyed(w, hs)), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), B.scan(near, turn, parts, dye(B.cells_of(w), hs), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), Equal.cong(+List<B.Cell>, Maybe<&2, B.Found>, y_ => B.scan(near, turn, parts, y_, B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), scan_dye(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}, hs))), emit_dye(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w, hs))), out_go_dye(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), sand, coal, silicon, take, turn, buffer, count, w, hs, hv))

def span_dye(+to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, dyed(w, hs)) == shaded(B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w), hv, hs) : B.Moved}:
  match to:
    case None{}:
      hand_out_dye(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w, hs, hv)
    case Some{B.Way{+k, +d}}:
      match phase:
        case True{}:
          phase_go_dye(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))), Nat.add(count, M.ones(B.warm_of(t) && (powered && had))), take, sand, coal, silicon, turn, parts, t, me, k, d, w, hs, hv)
        case False{}:
          bridge_dye(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, k, d, w, hs, hv)

def gives_dye(+c: Maybe<&2, B.Cell>, +item: M.Item, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.gives(toned(c, hv), item) == B.gives(c, item) : Bool}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+load3_, +low4_, +nap5_}}:
      {==}
    case Some{B.Smelt{+coal, +sand, +made, +progress, +turn}}:
      {==}
    case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
      {==}
    case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
      {==}
    case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
      {==}
    case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
      {==}
    case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
      {==}
    case Some{B.Tray{+last38_, +count39_, +full40_, +cool41_, +warm42_, +turn43_}}:
      {==}
    case Some{B.Still{}}:
      {==}

def gives_at_dye(+p: Maybe<&2, B.Part>, +c: Maybe<&2, B.Cell>, +item: M.Item, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.gives_at(p, toned(c, hv), item) == B.gives_at(p, c, item) : Bool}:
  match p:
    case None{}:
      gives_dye(c, item, hs, hv)
    case Some{B.Track{+speed3_, +armored4_, +rot5_, +front6_, +aligned7_}}:
      gives_dye(c, item, hs, hv)
    case Some{B.Oven{+powered8_, +gain9_, +full10_, +near11_}}:
      gives_dye(c, item, hs, hv)
    case Some{B.Hub{+near12_}}:
      gives_dye(c, item, hs, hv)
    case Some{B.Cross{+near13_}}:
      gives_dye(c, item, hs, hv)
    case Some{B.Span{+phase14_, +powered15_, +to16_, +open17_, +near18_}}:
      gives_dye(c, item, hs, hv)
    case Some{B.Gate{+kind19_, +item20_, +near21_}}:
      gives_dye(c, item, hs, hv)
    case Some{B.Lifter{+item22_, +unit23_, +full24_}}:
      gives_dye(c, item, hs, hv)
    case Some{B.Stack{+dock, +front, +near}}:
      match c:
        case None{}:
          {==}
        case Some{B.Belt{+load3_, +low4_, +nap5_}}:
          {==}
        case Some{B.Smelt{+coal6_, +sand7_, +made8_, +progress9_, +turn10_}}:
          {==}
        case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
          {==}
        case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
          {==}
        case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
          {==}
        case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
          {==}
        case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
          {==}
        case Some{B.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Sink{}}:
      gives_dye(c, item, hs, hv)
    case Some{B.Fixed{}}:
      gives_dye(c, item, hs, hv)

def load_of_dye(+c: Maybe<&2, B.Cell>, +item: M.Item, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.load_of(toned(c, hv), item) == B.load_of(c, item) : Nat}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+load, +low, +nap}}:
      {==}
    case Some{B.Smelt{+coal, +sand, +made, +progress, +turn}}:
      {==}
    case Some{B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}}:
      {==}
    case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
      {==}
    case Some{B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}}:
      {==}
    case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
      {==}
    case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
      {==}
    case Some{B.Tray{+last, +count, +full, +cool, +warm, +turn}}:
      {==}
    case Some{B.Still{}}:
      {==}

def stats_dye(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +hs: +List<U32>) ->
    {B.stats(ps, parts, dye(cells, hs), me, item) == B.stats(ps, parts, cells, me, item) : +List<B.Stat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +rest}:
      Equal.trans(+List<B.Stat>, B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, dye(cells, hs), to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), item), B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, B.plain(me), item)} <> B.stats(rest, parts, dye(cells, hs), me, item), B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item)} <> B.stats(rest, parts, dye(cells, hs), me, item), B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item)} <> B.stats(rest, parts, cells, me, item), Equal.cong(B.Stat, +List<B.Stat>, y_ => y_ <> B.stats(rest, parts, dye(cells, hs), me, item), B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, dye(cells, hs), to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), item), B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, B.plain(me), item)}, B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item)}, Equal.trans(B.Stat, B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, dye(cells, hs), to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), item), B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, B.plain(me), item)}, B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), item), B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, B.plain(me), item)}, B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item)}, Equal.cong(Nat, B.Stat, y_ => B.Stat{to, dir, used, y_, B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), item), B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, B.plain(me), item)}, B.load_of(List.get(&2, B.Cell, dye(cells, hs), to), item), B.load_of(List.get(&2, B.Cell, cells, to), item), Equal.trans(Nat, B.load_of(List.get(&2, B.Cell, dye(cells, hs), to), item), B.load_of(toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), item), B.load_of(List.get(&2, B.Cell, cells, to), item), Equal.cong(Maybe<&2, B.Cell>, Nat, y_ => B.load_of(y_, item), List.get(&2, B.Cell, dye(cells, hs), to), toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), dye_get(cells, hs, to)), load_of_dye(List.get(&2, B.Cell, cells, to), item, hs, nth(hs, to)))), Equal.trans(B.Stat, B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), item), B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, B.plain(me), item)}, B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, B.plain(me), item)}, B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item)}, Equal.cong(Bool, B.Stat, y_ => B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), y_, B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, B.plain(me), item)}, B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), Equal.trans(Bool, B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), item), B.gives_at(List.get(&2, B.Part, parts, to), toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.gives_at(List.get(&2, B.Part, parts, to), y_, item), List.get(&2, B.Cell, dye(cells, hs), to), toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), dye_get(cells, hs, to)), gives_at_dye(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item, hs, nth(hs, to)))), Equal.cong(Bool, B.Stat, y_ => B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), y_}, B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, B.plain(me), item), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item), Equal.trans(Bool, B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, dye(cells, hs), to), dir, B.plain(me), item), B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), dir, B.plain(me), item), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item), Equal.cong(Maybe<&2, B.Cell>, Bool, y_ => B.accepts(3n, parts, dye(cells, hs), Some{to}, List.get(&2, B.Part, parts, to), y_, dir, B.plain(me), item), List.get(&2, B.Cell, dye(cells, hs), to), toned(List.get(&2, B.Cell, cells, to), nth(hs, to)), dye_get(cells, hs, to)), accepts_dye(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item, hs)))))), Equal.cong(+List<B.Stat>, +List<B.Stat>, y_ => B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item)} <> y_, B.stats(rest, parts, dye(cells, hs), me, item), B.stats(rest, parts, cells, me, item), stats_dye(rest, parts, cells, me, item, hs)))

def try_dye(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +hs: +List<U32>) ->
    {B.try(ps, parts, dye(cells, hs), me, item) == B.try(ps, parts, cells, me, item) : Maybe<&2, B.Chosen>}:
  Equal.trans(Maybe<&2, B.Chosen>, B.chosen(B.distinct(B.stats(ps, parts, dye(cells, hs), me, item), False{}, False{}), item, B.stats(ps, parts, dye(cells, hs), me, item)), B.chosen(B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{}), item, B.stats(ps, parts, dye(cells, hs), me, item)), B.chosen(B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{}), item, B.stats(ps, parts, cells, me, item)), Equal.cong(Bool, Maybe<&2, B.Chosen>, y_ => B.chosen(y_, item, B.stats(ps, parts, dye(cells, hs), me, item)), B.distinct(B.stats(ps, parts, dye(cells, hs), me, item), False{}, False{}), B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{}), Equal.cong(+List<B.Stat>, Bool, y_ => B.distinct(y_, False{}, False{}), B.stats(ps, parts, dye(cells, hs), me, item), B.stats(ps, parts, cells, me, item), stats_dye(ps, parts, cells, me, item, hs))), Equal.cong(+List<B.Stat>, Maybe<&2, B.Chosen>, y_ => B.chosen(B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{}), item, y_), B.stats(ps, parts, dye(cells, hs), me, item), B.stats(ps, parts, cells, me, item), stats_dye(ps, parts, cells, me, item, hs)))

def or_try_dye(+hs: +List<U32>, +a: Maybe<&2, B.Chosen>, -b: Unit -> Maybe<&2, B.Chosen>, -b2: Unit -> Maybe<&2, B.Chosen>, +b_e: {b2(Unit{}) == b(Unit{}) : Maybe<&2, B.Chosen>}) ->
    {B.or_try(a, b2) == B.or_try(a, b) : Maybe<&2, B.Chosen>}:
  match a:
    case None{}:
      b_e
    case Some{+c}:
      {==}

def choose_dye(+set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +hs: +List<U32>) ->
    {B.choose(set, last, ps, parts, dye(cells, hs), me) == B.choose(set, last, ps, parts, cells, me) : Maybe<&2, B.Chosen>}:
  match set:
    case None{}:
      Equal.trans(Maybe<&2, B.Chosen>, B.or_try(B.try(ps, parts, dye(cells, hs), me, B.after_item(last)), u => B.or_try(B.try(ps, parts, dye(cells, hs), me, B.after_item(B.after_item(last))), v => B.try(ps, parts, dye(cells, hs), me, last))), B.or_try(B.try(ps, parts, cells, me, B.after_item(last)), u => B.or_try(B.try(ps, parts, dye(cells, hs), me, B.after_item(B.after_item(last))), v => B.try(ps, parts, dye(cells, hs), me, last))), B.or_try(B.try(ps, parts, cells, me, B.after_item(last)), u => B.or_try(B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, me, last))), Equal.cong(Maybe<&2, B.Chosen>, Maybe<&2, B.Chosen>, y_ => B.or_try(y_, u => B.or_try(B.try(ps, parts, dye(cells, hs), me, B.after_item(B.after_item(last))), v => B.try(ps, parts, dye(cells, hs), me, last))), B.try(ps, parts, dye(cells, hs), me, B.after_item(last)), B.try(ps, parts, cells, me, B.after_item(last)), try_dye(ps, parts, cells, me, B.after_item(last), hs)), or_try_dye(hs, B.try(ps, parts, cells, me, B.after_item(last)), u => B.or_try(B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, me, last)), u => B.or_try(B.try(ps, parts, dye(cells, hs), me, B.after_item(B.after_item(last))), v => B.try(ps, parts, dye(cells, hs), me, last)), Equal.trans(Maybe<&2, B.Chosen>, B.or_try(B.try(ps, parts, dye(cells, hs), me, B.after_item(B.after_item(last))), v => B.try(ps, parts, dye(cells, hs), me, last)), B.or_try(B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => B.try(ps, parts, dye(cells, hs), me, last)), B.or_try(B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, me, last)), Equal.cong(Maybe<&2, B.Chosen>, Maybe<&2, B.Chosen>, y_ => B.or_try(y_, v => B.try(ps, parts, dye(cells, hs), me, last)), B.try(ps, parts, dye(cells, hs), me, B.after_item(B.after_item(last))), B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), try_dye(ps, parts, cells, me, B.after_item(B.after_item(last)), hs)), or_try_dye(hs, B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, me, last), v => B.try(ps, parts, dye(cells, hs), me, last), try_dye(ps, parts, cells, me, last, hs)))))
    case Some{+item}:
      try_dye(ps, parts, cells, me, item, hs)

def ins_dye(+hs: +List<U32>, +yes: Bool, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, -more: Unit -> +List<B.Stat>, -more2: Unit -> +List<B.Stat>, +more_e: {more2(Unit{}) == more(Unit{}) : +List<B.Stat>}) ->
    {B.ins(yes, x, e, rest, more2) == B.ins(yes, x, e, rest, more) : +List<B.Stat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      Equal.cong(+List<B.Stat>, +List<B.Stat>, y_ => e <> y_, more2(Unit{}), more(Unit{}), more_e)

def first_if_dye(+hs: +List<U32>, +yes: Bool, +s: B.Stat, -rest: Unit -> Maybe<&2, B.Stat>, -rest2: Unit -> Maybe<&2, B.Stat>, +rest_e: {rest2(Unit{}) == rest(Unit{}) : Maybe<&2, B.Stat>}) ->
    {B.first_if(yes, s, rest2) == B.first_if(yes, s, rest) : Maybe<&2, B.Stat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      rest_e

def less_one_dye(+c: Maybe<&2, B.Cell>, +item: M.Item, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.less_one(toned(c, hv), item) == toned(B.less_one(c, item), hv) : Maybe<&2, B.Cell>}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+load3_, +low4_, +nap5_}}:
      {==}
    case Some{B.Smelt{+coal, +sand, +made, +progress, +turn}}:
      match item:
        case M.Sand{}:
          {==}
        case M.Coal{}:
          {==}
        case M.Silicon{}:
          {==}
    case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
      {==}
    case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
      {==}
    case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
      {==}
    case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
      {==}
    case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
      {==}
    case Some{B.Tray{+last, +count, +full, +cool, +warm, +turn}}:
      {==}
    case Some{B.Still{}}:
      {==}

def lifted_dye(+got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.lifted(dyed_if(got, hs), from, to, item, sorted, now, full, dyed(w, hs)) == shaded(B.lifted(got, from, to, item, sorted, now, full, w), hv, hs) : B.Moved}:
  match got:
    case None{}:
      Equal.cong(B.Work, B.Moved, y_ => B.Moved{B.Lift{M.lower(now, full), item, B.ranks(B.kept(sorted, None{}, None{}))}, y_}, B.lose(dyed(w, hs)), dyed(B.lose(w), hs), lose_dye(w, hs))
    case Some{+v}:
      Equal.cong(B.Work, B.Moved, y_ => B.Moved{B.Lift{(now - full : U32), item, B.ranks(B.kept(sorted, Some{from}, Some{to}))}, y_}, B.stored(B.less_one(B.cell_at(B.cells_of(dyed(v, hs)), Some{from}), item), False{}, Some{from}, dyed(v, hs)), dyed(B.stored(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), False{}, Some{from}, v), hs), Equal.trans(B.Work, B.stored(B.less_one(B.cell_at(B.cells_of(dyed(v, hs)), Some{from}), item), False{}, Some{from}, dyed(v, hs)), B.stored(toned(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), wordm(hs, Some{from})), False{}, Some{from}, dyed(v, hs)), dyed(B.stored(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), False{}, Some{from}, v), hs), Equal.cong(Maybe<&2, B.Cell>, B.Work, y_ => B.stored(y_, False{}, Some{from}, dyed(v, hs)), B.less_one(B.cell_at(B.cells_of(dyed(v, hs)), Some{from}), item), toned(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), wordm(hs, Some{from})), Equal.trans(Maybe<&2, B.Cell>, B.less_one(B.cell_at(B.cells_of(dyed(v, hs)), Some{from}), item), B.less_one(toned(B.cell_at(B.cells_of(v), Some{from}), wordm(hs, Some{from})), item), toned(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), wordm(hs, Some{from})), Equal.cong(Maybe<&2, B.Cell>, Maybe<&2, B.Cell>, y_ => B.less_one(y_, item), B.cell_at(B.cells_of(dyed(v, hs)), Some{from}), toned(B.cell_at(B.cells_of(v), Some{from}), wordm(hs, Some{from})), Equal.trans(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(dyed(v, hs)), Some{from}), B.cell_at(dye(B.cells_of(v), hs), Some{from}), toned(B.cell_at(B.cells_of(v), Some{from}), wordm(hs, Some{from})), Equal.cong(+List<B.Cell>, Maybe<&2, B.Cell>, y_ => B.cell_at(y_, Some{from}), B.cells_of(dyed(v, hs)), dye(B.cells_of(v), hs), cells_of_dye(v, hs)), cell_at_dye(B.cells_of(v), Some{from}, hs))), less_one_dye(B.cell_at(B.cells_of(v), Some{from}), item, hs, wordm(hs, Some{from})))), stored_dye(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), False{}, Some{from}, v, hs)))

def moving_dye(+yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, dyed(w, hs)) == shaded(B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w), hv, hs) : B.Moved}:
  match yes:
    case True{}:
      Equal.trans(B.Moved, B.lifted(B.give(parts, t, Some{to}, dir, B.plain(me), item, dyed(w, hs)), from, to, item, sorted, now, full, dyed(w, hs)), B.lifted(dyed_if(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), hs), from, to, item, sorted, now, full, dyed(w, hs)), shaded(B.lifted(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w), hv, hs), Equal.cong(Maybe<&2, B.Work>, B.Moved, y_ => B.lifted(y_, from, to, item, sorted, now, full, dyed(w, hs)), B.give(parts, t, Some{to}, dir, B.plain(me), item, dyed(w, hs)), dyed_if(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), hs), give_dye(parts, t, Some{to}, dir, B.plain(me), item, w, hs)), lifted_dye(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w, hs, hv))
    case False{}:
      {==}

def move_dye(+to: Maybe<&2, B.Stat>, +from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.move(to, from, item, sorted, now, full, parts, t, me, dyed(w, hs)) == shaded(B.move(to, from, item, sorted, now, full, parts, t, me, w), hv, hs) : B.Moved}:
  match to from:
    case None{} +x2_:
      {==}
    case Some{B.Stat{+to4_, +dir5_, +used6_, +load7_, +gives8_, +takes9_}} None{}:
      {==}
    case Some{B.Stat{+tk, +td, +tu, +tl, +tg, +tt}} Some{B.Stat{+fk, +fd, +fu, +fl, +fg, +ft}}:
      moving_dye(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, now, full, parts, t, me, w, hs, hv)

def sorted_move_dye(+item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.sorted_move(item, sorted, now, full, parts, t, me, dyed(w, hs)) == shaded(B.sorted_move(item, sorted, now, full, parts, t, me, w), hv, hs) : B.Moved}:
  move_dye(B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, parts, t, me, w, hs, hv)

def act_dye(+c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.act(c, now, full, last, ps, parts, t, me, dyed(w, hs)) == shaded(B.act(c, now, full, last, ps, parts, t, me, w), hv, hs) : B.Moved}:
  match c:
    case None{}:
      {==}
    case Some{B.Chosen{+item, +ss}}:
      sorted_move_dye(item, B.sort(B.bump(ss), Nil{}), now, full, parts, t, me, w, hs, hv)

def lifting_dye(+few: Bool, +wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, dyed(w, hs)) == shaded(B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w), hv, hs) : B.Moved}:
  match few wait:
    case True{} +x2_:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      Equal.trans(B.Moved, B.act(B.choose(set, last, ps, parts, B.cells_of(dyed(w, hs)), me), now, full, last, ps, parts, t, me, dyed(w, hs)), B.act(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, dyed(w, hs)), shaded(B.act(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w), hv, hs), Equal.cong(Maybe<&2, B.Chosen>, B.Moved, y_ => B.act(y_, now, full, last, ps, parts, t, me, dyed(w, hs)), B.choose(set, last, ps, parts, B.cells_of(dyed(w, hs)), me), B.choose(set, last, ps, parts, B.cells_of(w), me), Equal.trans(Maybe<&2, B.Chosen>, B.choose(set, last, ps, parts, B.cells_of(dyed(w, hs)), me), B.choose(set, last, ps, parts, dye(B.cells_of(w), hs), me), B.choose(set, last, ps, parts, B.cells_of(w), me), Equal.cong(+List<B.Cell>, Maybe<&2, B.Chosen>, y_ => B.choose(set, last, ps, parts, y_, me), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), choose_dye(set, last, ps, parts, B.cells_of(w), me, hs))), act_dye(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w, hs, hv))

def lifter_dye(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.lifter(set, unit, full, timer, last, ps, parts, t, me, dyed(w, hs)) == shaded(B.lifter(set, unit, full, timer, last, ps, parts, t, me, w), hv, hs) : B.Moved}:
  +now = {(timer + unit : U32) : U32}
  lifting_dye(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(now, full), set, timer, now, full, last, ps, parts, t, me, w, hs, hv)

def tray_done_dye(+hs: +List<U32>, +hv: Maybe<&2, U32>, +done: Bool, +k: Nat, +v: B.Work, -more: Nat -> B.Work -> B.Moved, -more2: Nat -> B.Work -> B.Moved, more_e: @+u0:Nat -> @+u1:B.Work -> {more2(u0, dyed(u1, hs)) == shaded(more(u0, u1), hv, hs) : B.Moved}) ->
    {B.tray_done(done, k, dyed(v, hs), more2) == shaded(B.tray_done(done, k, v, more), hv, hs) : B.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      more_e(k, v)

def poured_dye(+hs: +List<U32>, +hv: Maybe<&2, U32>, +out: Maybe<&2, B.Sent>, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, -more: Nat -> B.Work -> B.Moved, -more2: Nat -> B.Work -> B.Moved, more_e: @+u0:Nat -> @+u1:B.Work -> {more2(u0, dyed(u1, hs)) == shaded(more(u0, u1), hv, hs) : B.Moved}) ->
    {B.poured(sent_dyed_if(out, hs), last, count, turn, dyed(w, hs), more2) == shaded(B.poured(out, last, count, turn, w, more), hv, hs) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, +item, +v}}:
      tray_done_dye(hs, hv, Nat.is_eq(count, 1n), k, v, more, more2, more_e)

def pour_out_dye(+fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.pour_out(fuel, last, count, turn, parts, t, i, near, dyed(w, hs)) == shaded(B.pour_out(fuel, last, count, turn, parts, t, i, near, w), hv, hs) : B.Moved}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      Equal.trans(B.Moved, B.poured(B.unload(parts, t, i, near, turn, B.tray_offer(last), dyed(w, hs)), last, count, turn, dyed(w, hs), k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)), B.poured(sent_dyed_if(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), hs), last, count, turn, dyed(w, hs), k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)), shaded(B.poured(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), last, count, turn, w, k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)), hv, hs), Equal.cong(Maybe<&2, B.Sent>, B.Moved, y_ => B.poured(y_, last, count, turn, dyed(w, hs), k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)), B.unload(parts, t, i, near, turn, B.tray_offer(last), dyed(w, hs)), sent_dyed_if(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), hs), unload_dye(parts, t, i, near, turn, B.tray_offer(last), w, hs)), poured_dye(hs, hv, B.unload(parts, t, i, near, turn, B.tray_offer(last), w), last, count, turn, w, k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v), k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v), +k => +v => pour_out_dye(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v, hs, hv)))

def pass_to_dye(+front: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.pass_to(front, part, toned(cell, wordm(hs, front)), last, count, warm, turn, dyed(w, hs)) == shaded(B.pass_to(front, part, cell, last, count, warm, turn, w), hv, hs) : B.Moved}:
  match front:
    case None{}:
      {==}
    case Some{+k}:
      match part:
        case None{}:
          {==}
        case Some{B.Track{+speed3_, +armored4_, +rot5_, +front6_, +aligned7_}}:
          {==}
        case Some{B.Oven{+powered8_, +gain9_, +full10_, +near11_}}:
          {==}
        case Some{B.Hub{+near12_}}:
          {==}
        case Some{B.Cross{+near13_}}:
          {==}
        case Some{B.Span{+phase14_, +powered15_, +to16_, +open17_, +near18_}}:
          {==}
        case Some{B.Gate{+kind19_, +item20_, +near21_}}:
          {==}
        case Some{B.Lifter{+item22_, +unit23_, +full24_}}:
          {==}
        case Some{B.Stack{+d2, +f2, +n2}}:
          match cell:
            case None{}:
              {==}
            case Some{B.Belt{+load3_, +low4_, +nap5_}}:
              {==}
            case Some{B.Smelt{+coal6_, +sand7_, +made8_, +progress9_, +turn10_}}:
              {==}
            case Some{B.Held{+item11_, +from12_, +gate13_, +age14_, +sand15_, +coal16_, +silicon17_}}:
              {==}
            case Some{B.Lanes{+seen18_, +e19_, +n20_, +w21_, +s22_}}:
              {==}
            case Some{B.Stock{+sand23_, +coal24_, +silicon25_, +take26_, +turn27_, +buffer28_, +count29_, +had30_}}:
              {==}
            case Some{B.Flips{+e31_, +n32_, +w33_, +s34_}}:
              {==}
            case Some{B.Lift{+timer35_, +last36_, +partners37_}}:
              {==}
            case Some{B.Tray{+l2, +c2, +full2, +cool2, +warm2, +t2}}:
              match full2:
                case True{}:
                  {==}
                case False{}:
                  Equal.cong(B.Work, B.Moved, y_ => B.Moved{B.Tray{last, 0n, False{}, 30n, 15n, turn}, y_}, B.put(k, B.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2}, False{}, dyed(w, hs)), dyed(B.put(k, B.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2}, False{}, w), hs), put_dye(k, B.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2}, False{}, w, hs))
            case Some{B.Still{}}:
              {==}
        case Some{B.Sink{}}:
          {==}
        case Some{B.Fixed{}}:
          {==}

def pass_on_dye(+go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.pass_on(go, front, last, count, warm, turn, parts, dyed(w, hs)) == shaded(B.pass_on(go, front, last, count, warm, turn, parts, w), hv, hs) : B.Moved}:
  match go:
    case True{}:
      Equal.trans(B.Moved, B.pass_to(front, B.part_at(parts, front), B.cell_at(B.cells_of(dyed(w, hs)), front), last, count, warm, turn, dyed(w, hs)), B.pass_to(front, B.part_at(parts, front), toned(B.cell_at(B.cells_of(w), front), wordm(hs, front)), last, count, warm, turn, dyed(w, hs)), shaded(B.pass_to(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w), hv, hs), Equal.cong(Maybe<&2, B.Cell>, B.Moved, y_ => B.pass_to(front, B.part_at(parts, front), y_, last, count, warm, turn, dyed(w, hs)), B.cell_at(B.cells_of(dyed(w, hs)), front), toned(B.cell_at(B.cells_of(w), front), wordm(hs, front)), Equal.trans(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(dyed(w, hs)), front), B.cell_at(dye(B.cells_of(w), hs), front), toned(B.cell_at(B.cells_of(w), front), wordm(hs, front)), Equal.cong(+List<B.Cell>, Maybe<&2, B.Cell>, y_ => B.cell_at(y_, front), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), cell_at_dye(B.cells_of(w), front, hs))), pass_to_dye(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w, hs, hv))
    case False{}:
      {==}

def hauling_dye(+go: Bool, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, dyed(w, hs)) == shaded(B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), hv, hs) : B.Moved}:
  match go:
    case True{}:
      match dock:
        case B.Hauls{}:
          pass_on_dye(True{}, front, last, count, warm, turn, parts, w, hs, hv)
        case B.Loads{}:
          pass_on_dye(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, hs, hv)
        case B.Unloads{}:
          pour_out_dye(count, last, count, turn, parts, t, i, near, w, hs, hv)
    case False{}:
      {==}

def haul_dye(+dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.haul(dock, front, near, last, count, full, cool, warm, turn, parts, t, i, dyed(w, hs)) == shaded(B.haul(dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), hv, hs) : B.Moved}:
  hauling_dye(full && Nat.is_eq(cool, 0n), dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w, hs, hv)

def cell_asleep_dye(+c: B.Cell, +hs: +List<U32>, +hv: Maybe<&2, U32>) ->
    {B.cell_asleep(tone(c, hv)) == B.cell_asleep(c) : Bool}:
  match c:
    case B.Belt{+load, +low, +nap}:
      {==}
    case B.Smelt{+coal5_, +sand6_, +made7_, +progress8_, +turn9_}:
      {==}
    case B.Held{+item10_, +from11_, +gate12_, +age13_, +sand14_, +coal15_, +silicon16_}:
      {==}
    case B.Lanes{+seen17_, +e18_, +n19_, +w20_, +s21_}:
      {==}
    case B.Stock{+sand22_, +coal23_, +silicon24_, +take25_, +turn26_, +buffer27_, +count28_, +had29_}:
      {==}
    case B.Flips{+e30_, +n31_, +w32_, +s33_}:
      {==}
    case B.Lift{+timer34_, +last35_, +partners36_}:
      {==}
    case B.Tray{+last37_, +count38_, +full39_, +cool40_, +warm41_, +turn42_}:
      {==}
    case B.Still{}:
      {==}

def fed_dye(+took: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +hs: +List<U32>) ->
    {B.fed(dyed_if(took, hs), level, unit, count, dyed(w, hs)) == fill_dyed(B.fed(took, level, unit, count, w), hs) : B.Fill}:
  match took:
    case None{}:
      {==}
    case Some{+v}:
      {==}

def fill_go_dye(+n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +f: B.Fill, +hs: +List<U32>) ->
    {B.fill.go(n, parts, t, entry, dir, back, unit, item, fill_dyed(f, hs)) == fill_dyed(B.fill.go(n, parts, t, entry, dir, back, unit, item, f), hs) : B.Fill}:
  match n:
    case 0n:
      {==}
    case 1n++p:
      match f:
        case B.Fill{+level, +count, +w}:
          Equal.trans(B.Fill, B.fill.go(p, parts, t, entry, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, dyed(w, hs)), level, unit, count, dyed(w, hs))), B.fill.go(p, parts, t, entry, dir, back, unit, item, fill_dyed(B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), level, unit, count, w), hs)), fill_dyed(B.fill.go(p, parts, t, entry, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), level, unit, count, w)), hs), Equal.cong(B.Fill, B.Fill, y_ => B.fill.go(p, parts, t, entry, dir, back, unit, item, y_), B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, dyed(w, hs)), level, unit, count, dyed(w, hs)), fill_dyed(B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), level, unit, count, w), hs), Equal.trans(B.Fill, B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, dyed(w, hs)), level, unit, count, dyed(w, hs)), B.fed(dyed_if(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), hs), level, unit, count, dyed(w, hs)), fill_dyed(B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), level, unit, count, w), hs), Equal.cong(Maybe<&2, B.Work>, B.Fill, y_ => B.fed(y_, level, unit, count, dyed(w, hs)), B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, dyed(w, hs)), dyed_if(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), hs), ripe_give_dye(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, hs)), fed_dye(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), level, unit, count, w, hs))), fill_go_dye(p, parts, t, entry, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), level, unit, count, w), hs))

def capped_dye(+unit: Nat, +f: B.Fill, +hs: +List<U32>) ->
    {B.capped(unit, fill_dyed(f, hs)) == fill_dyed(B.capped(unit, f), hs) : B.Fill}:
  match f:
    case B.Fill{+level, +count, +w}:
      {==}

def fill_dye(+f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work, +hs: +List<U32>) ->
    {B.fill(f, parts, t, level, dyed(w, hs)) == fill_dyed(B.fill(f, parts, t, level, w), hs) : B.Fill}:
  match f:
    case B.Feed{+entry, +dir, +back, +item, +rate}:
      Equal.trans(B.Fill, B.capped(Rate.den(rate), B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), level), 0n, dyed(w, hs)})), B.capped(Rate.den(rate), fill_dyed(B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), level), 0n, w}), hs)), fill_dyed(B.capped(Rate.den(rate), B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), level), 0n, w})), hs), Equal.cong(B.Fill, B.Fill, y_ => B.capped(Rate.den(rate), y_), B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), level), 0n, dyed(w, hs)}), fill_dyed(B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), level), 0n, w}), hs), fill_go_dye(6n, parts, t, entry, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), level), 0n, w}, hs)), capped_dye(Rate.den(rate), B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), level), 0n, w}), hs))

def absorb_dye(+f: B.Fill, +acc: B.Pour, +item: M.Item, +hs: +List<U32>) ->
    {B.absorb(fill_dyed(f, hs), pour_dyed(acc, hs), item) == pour_dyed(B.absorb(f, acc, item), hs) : B.Pour}:
  match f:
    case B.Fill{+level, +count, +w}:
      match acc:
        case B.Pour{+levels, +coal, +sand, +old}:
          match item:
            case M.Sand{}:
              {==}
            case M.Coal{}:
              {==}
            case M.Silicon{}:
              {==}

def work_of_dye(+p: B.Pour, +hs: +List<U32>) ->
    {B.work_of(pour_dyed(p, hs)) == dyed(B.work_of(p), hs) : B.Work}:
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      {==}

def pour_dye(+feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +hs: +List<U32>) ->
    {B.pour(feeds, parts, t, levels, pour_dyed(acc, hs)) == pour_dyed(B.pour(feeds, parts, t, levels, acc), hs) : B.Pour}:
  match feeds:
    case Nil{}:
      {==}
    case Con{+f, +rest}:
      Equal.trans(B.Pour, B.pour(rest, parts, t, P.tail0(levels), B.absorb(B.fill(f, parts, t, P.head0(levels), B.work_of(pour_dyed(acc, hs))), pour_dyed(acc, hs), B.item_of(f))), B.pour(rest, parts, t, P.tail0(levels), pour_dyed(B.absorb(B.fill(f, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(f)), hs)), pour_dyed(B.pour(rest, parts, t, P.tail0(levels), B.absorb(B.fill(f, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(f))), hs), Equal.cong(B.Pour, B.Pour, y_ => B.pour(rest, parts, t, P.tail0(levels), y_), B.absorb(B.fill(f, parts, t, P.head0(levels), B.work_of(pour_dyed(acc, hs))), pour_dyed(acc, hs), B.item_of(f)), pour_dyed(B.absorb(B.fill(f, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(f)), hs), Equal.trans(B.Pour, B.absorb(B.fill(f, parts, t, P.head0(levels), B.work_of(pour_dyed(acc, hs))), pour_dyed(acc, hs), B.item_of(f)), B.absorb(fill_dyed(B.fill(f, parts, t, P.head0(levels), B.work_of(acc)), hs), pour_dyed(acc, hs), B.item_of(f)), pour_dyed(B.absorb(B.fill(f, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(f)), hs), Equal.cong(B.Fill, B.Pour, y_ => B.absorb(y_, pour_dyed(acc, hs), B.item_of(f)), B.fill(f, parts, t, P.head0(levels), B.work_of(pour_dyed(acc, hs))), fill_dyed(B.fill(f, parts, t, P.head0(levels), B.work_of(acc)), hs), Equal.trans(B.Fill, B.fill(f, parts, t, P.head0(levels), B.work_of(pour_dyed(acc, hs))), B.fill(f, parts, t, P.head0(levels), dyed(B.work_of(acc), hs)), fill_dyed(B.fill(f, parts, t, P.head0(levels), B.work_of(acc)), hs), Equal.cong(B.Work, B.Fill, y_ => B.fill(f, parts, t, P.head0(levels), y_), B.work_of(pour_dyed(acc, hs)), dyed(B.work_of(acc), hs), work_of_dye(acc, hs)), fill_dye(f, parts, t, P.head0(levels), B.work_of(acc), hs))), absorb_dye(B.fill(f, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(f), hs))), pour_dye(rest, parts, t, P.tail0(levels), B.absorb(B.fill(f, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(f)), hs))

# ---- One update ----

# Every update but that of a powered, full-speed smelter.
def Plainly(part: Maybe<&2, B.Part>, c: B.Cell) -> Data:
  match part:
    case Some{B.Oven{on, gain, full, near}}:
      match c:
        case B.Smelt{a, b, m, p, t}:
          Empty
        case o:
          Unit
    case o:
      Unit

def update_dye(+part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +hs: +List<U32>, +hv: Maybe<&2, U32>, +no: Plainly(part, c)) ->
    {B.update(part, tone(c, hv), parts, t, i, dyed(w, hs)) == shaded(B.update(part, c, parts, t, i, w), hv, hs) : B.Moved}:
  match part:
    case None{}:
      {==}
    case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
      match c:
        case B.Belt{+load, +low, +nap}:
          Equal.trans(B.Moved, B.roll(load, nap, speed, B.limit(aligned, front, B.cells_of(dyed(w, hs))), parts, t, B.Lane{i, front, rot}, dyed(w, hs)), B.roll(load, nap, speed, B.limit(aligned, front, B.cells_of(w)), parts, t, B.Lane{i, front, rot}, dyed(w, hs)), shaded(B.roll(load, nap, speed, B.limit(aligned, front, B.cells_of(w)), parts, t, B.Lane{i, front, rot}, w), hv, hs), Equal.cong(U32, B.Moved, y_ => B.roll(load, nap, speed, y_, parts, t, B.Lane{i, front, rot}, dyed(w, hs)), B.limit(aligned, front, B.cells_of(dyed(w, hs))), B.limit(aligned, front, B.cells_of(w)), Equal.trans(U32, B.limit(aligned, front, B.cells_of(dyed(w, hs))), B.limit(aligned, front, dye(B.cells_of(w), hs)), B.limit(aligned, front, B.cells_of(w)), Equal.cong(+List<B.Cell>, U32, y_ => B.limit(aligned, front, y_), B.cells_of(dyed(w, hs)), dye(B.cells_of(w), hs), cells_of_dye(w, hs)), limit_dye(aligned, front, B.cells_of(w), hs))), roll_dye(load, nap, speed, B.limit(aligned, front, B.cells_of(w)), parts, t, B.Lane{i, front, rot}, w, hs, hv))
        case B.Smelt{+coal5_, +sand6_, +made7_, +progress8_, +turn9_}:
          {==}
        case B.Held{+item10_, +from11_, +gate12_, +age13_, +sand14_, +coal15_, +silicon16_}:
          {==}
        case B.Lanes{+seen17_, +e18_, +n19_, +w20_, +s21_}:
          {==}
        case B.Stock{+sand22_, +coal23_, +silicon24_, +take25_, +turn26_, +buffer27_, +count28_, +had29_}:
          {==}
        case B.Flips{+e30_, +n31_, +w32_, +s33_}:
          {==}
        case B.Lift{+timer34_, +last35_, +partners36_}:
          {==}
        case B.Tray{+last37_, +count38_, +full39_, +cool40_, +warm41_, +turn42_}:
          {==}
        case B.Still{}:
          {==}
    case Some{B.Oven{+powered, +gain, +full, +near}}:
      match c:
        case B.Belt{+load2_, +low3_, +nap4_}:
          {==}
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          Empty.absurd({B.update(Some{B.Oven{powered, gain, full, near}}, B.Smelt{coal, sand, made, word_or(progress, hv), turn}, parts, t, i, dyed(w, hs)) == shaded(B.update(Some{B.Oven{powered, gain, full, near}}, B.Smelt{coal, sand, made, progress, turn}, parts, t, i, w), hv, hs) : B.Moved}, no)
        case B.Held{+item10_, +from11_, +gate12_, +age13_, +sand14_, +coal15_, +silicon16_}:
          {==}
        case B.Lanes{+seen17_, +e18_, +n19_, +w20_, +s21_}:
          {==}
        case B.Stock{+sand22_, +coal23_, +silicon24_, +take25_, +turn26_, +buffer27_, +count28_, +had29_}:
          {==}
        case B.Flips{+e30_, +n31_, +w32_, +s33_}:
          {==}
        case B.Lift{+timer34_, +last35_, +partners36_}:
          {==}
        case B.Tray{+last37_, +count38_, +full39_, +cool40_, +warm41_, +turn42_}:
          {==}
        case B.Still{}:
          {==}
    case Some{B.Hub{+near}}:
      match c:
        case B.Belt{+load2_, +low3_, +nap4_}:
          {==}
        case B.Smelt{+coal5_, +sand6_, +made7_, +progress8_, +turn9_}:
          {==}
        case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
          hub_dye(held, from, gate, age, sand, coal, silicon, parts, t, i, near, w, hs, hv)
        case B.Lanes{+seen17_, +e18_, +n19_, +w20_, +s21_}:
          {==}
        case B.Stock{+sand22_, +coal23_, +silicon24_, +take25_, +turn26_, +buffer27_, +count28_, +had29_}:
          {==}
        case B.Flips{+e30_, +n31_, +w32_, +s33_}:
          {==}
        case B.Lift{+timer34_, +last35_, +partners36_}:
          {==}
        case B.Tray{+last37_, +count38_, +full39_, +cool40_, +warm41_, +turn42_}:
          {==}
        case B.Still{}:
          {==}
    case Some{B.Cross{+near}}:
      match c:
        case B.Belt{+load2_, +low3_, +nap4_}:
          {==}
        case B.Smelt{+coal5_, +sand6_, +made7_, +progress8_, +turn9_}:
          {==}
        case B.Held{+item10_, +from11_, +gate12_, +age13_, +sand14_, +coal15_, +silicon16_}:
          {==}
        case B.Lanes{+seen, +e, +n, +w2, +s}:
          cross_dye(e, n, w2, s, parts, t, i, near, w, hs, hv)
        case B.Stock{+sand22_, +coal23_, +silicon24_, +take25_, +turn26_, +buffer27_, +count28_, +had29_}:
          {==}
        case B.Flips{+e30_, +n31_, +w32_, +s33_}:
          {==}
        case B.Lift{+timer34_, +last35_, +partners36_}:
          {==}
        case B.Tray{+last37_, +count38_, +full39_, +cool40_, +warm41_, +turn42_}:
          {==}
        case B.Still{}:
          {==}
    case Some{B.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case B.Belt{+load2_, +low3_, +nap4_}:
          {==}
        case B.Smelt{+coal5_, +sand6_, +made7_, +progress8_, +turn9_}:
          {==}
        case B.Held{+item10_, +from11_, +gate12_, +age13_, +sand14_, +coal15_, +silicon16_}:
          {==}
        case B.Lanes{+seen17_, +e18_, +n19_, +w20_, +s21_}:
          {==}
        case B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}:
          span_dye(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, i, w, hs, hv)
        case B.Flips{+e30_, +n31_, +w32_, +s33_}:
          {==}
        case B.Lift{+timer34_, +last35_, +partners36_}:
          {==}
        case B.Tray{+last37_, +count38_, +full39_, +cool40_, +warm41_, +turn42_}:
          {==}
        case B.Still{}:
          {==}
    case Some{B.Gate{+kind19_, +item20_, +near21_}}:
      {==}
    case Some{B.Lifter{+set, +unit, +full}}:
      match c:
        case B.Belt{+load2_, +low3_, +nap4_}:
          {==}
        case B.Smelt{+coal5_, +sand6_, +made7_, +progress8_, +turn9_}:
          {==}
        case B.Held{+item10_, +from11_, +gate12_, +age13_, +sand14_, +coal15_, +silicon16_}:
          {==}
        case B.Lanes{+seen17_, +e18_, +n19_, +w20_, +s21_}:
          {==}
        case B.Stock{+sand22_, +coal23_, +silicon24_, +take25_, +turn26_, +buffer27_, +count28_, +had29_}:
          {==}
        case B.Flips{+e30_, +n31_, +w32_, +s33_}:
          {==}
        case B.Lift{+timer, +last, +ps}:
          lifter_dye(set, unit, full, timer, last, ps, parts, t, i, w, hs, hv)
        case B.Tray{+last37_, +count38_, +full39_, +cool40_, +warm41_, +turn42_}:
          {==}
        case B.Still{}:
          {==}
    case Some{B.Stack{+dock, +front, +near}}:
      match c:
        case B.Belt{+load2_, +low3_, +nap4_}:
          {==}
        case B.Smelt{+coal5_, +sand6_, +made7_, +progress8_, +turn9_}:
          {==}
        case B.Held{+item10_, +from11_, +gate12_, +age13_, +sand14_, +coal15_, +silicon16_}:
          {==}
        case B.Lanes{+seen17_, +e18_, +n19_, +w20_, +s21_}:
          {==}
        case B.Stock{+sand22_, +coal23_, +silicon24_, +take25_, +turn26_, +buffer27_, +count28_, +had29_}:
          {==}
        case B.Flips{+e30_, +n31_, +w32_, +s33_}:
          {==}
        case B.Lift{+timer34_, +last35_, +partners36_}:
          {==}
        case B.Tray{+last, +count, +full, +cool, +warm, +turn}:
          haul_dye(dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, parts, t, i, w, hs, hv)
        case B.Still{}:
          {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

# A smelter that crafts at full speed and was not updated before in this tick.
def at_work(ready: Bool, coal: Nat, sand: Nat, +p: U32, +gain: U32, +full: U32) -> Bool:
  match coal sand:
    case 1n+c 2n+s:
      ready && (U32.is_eq(gain, 13421773) && (U32.is_eq(full, M.one()) && T.marked(p)))
    case _ _:
      False{}

def in_order(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +t: B.Tick) -> Bool:
  match part:
    case Some{B.Oven{on, gain, full, near}}:
      match cell:
        case Some{B.Smelt{coal, sand, +made, p, turn}}:
          at_work(on && (B.warm_of(t) && Nat.is_lt(made, 10n)), coal, sand, p, gain, full)
        case o:
          True{}
    case o:
      True{}

# The words after cell i was updated.
def hues(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +vs: +List<U32>, +i: Nat) -> +List<U32>:
  match part:
    case Some{B.Oven{on, gain, full, near}}:
      match cell:
        case Some{B.Smelt{a, b, m, p, t}}:
          T.set_next(nth(vs, i), vs, i)
        case o:
          vs
    case o:
      vs

# If the cell is a smelter's, its clock and the word for it end their crafts together.
def InStep(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, o: Maybe<&2, U32>) -> Data:
  match part:
    case Some{B.Oven{on, gain, full, near}}:
      match cell:
        case Some{B.Smelt{a, b, m, p, t}}:
          match o:
            case Some{q}:
              {T.ends(q) == T.ends(p) : Bool}
            case None{}:
              Empty
        case x:
          Unit
    case x:
      Unit

# A craft goes on or ends alike for p and q, if it does so for both.
def heat_dye(b: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +q: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +vs: +List<U32>) ->
    {B.heat(b, a, s, m, q, M.one(), turn, parts, t, me, near, dyed(w, vs)) ==
      shaded(B.heat(b, a, s, m, p, M.one(), turn, parts, t, me, near, w), Some{M.within(M.pick(b, q, (q - M.one() : U32)))}, vs) : B.Moved}:
  match b:
    case True{}:
      {==}
    case False{}:
      +o = {B.unload(parts, t, me, near, turn, B.silicon_only(), w) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(parts, t, me, near, turn, B.silicon_only(), dyed(w, vs)), sent_dyed_if(o, vs), unload_dye(parts, t, me, near, turn, B.silicon_only(), w, vs)) :
        {B.crafted(_, a, s, m, M.within((q - M.one() : U32)), turn, dyed(w, vs)) ==
          shaded(B.crafted(o, a, s, m, M.within((p - M.one() : U32)), turn, w), Some{M.within((q - M.one() : U32))}, vs) : B.Moved}
      crafted_dye(o, a, s, m, M.within((p - M.one() : U32)), turn, w, vs, Some{M.within((q - M.one() : U32))})

def full_heat(+a: Nat, +s: Nat, +m: Nat, +p: U32, +q: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +vs: +List<U32>, +e: {T.ends(q) == T.ends(p) : Bool}) ->
    {B.heat(U32.is_lt(T.stepped(q), M.one()), a, s, m, T.stepped(q), M.one(), turn, parts, t, me, near, dyed(w, vs)) ==
      shaded(B.heat(U32.is_lt(T.stepped(p), M.one()), a, s, m, T.stepped(p), M.one(), turn, parts, t, me, near, w), Some{T.pace(M.Float{}, q)}, vs) : B.Moved}:
  %T.not_same(U32.is_lt(T.stepped(q), M.one()), U32.is_lt(T.stepped(p), M.one()), e) :
    {B.heat(U32.is_lt(T.stepped(q), M.one()), a, s, m, T.stepped(q), M.one(), turn, parts, t, me, near, dyed(w, vs)) ==
      shaded(B.heat(_, a, s, m, T.stepped(p), M.one(), turn, parts, t, me, near, w), Some{T.pace(M.Float{}, q)}, vs) : B.Moved}
  heat_dye(U32.is_lt(T.stepped(q), M.one()), a, s, m, T.stepped(p), T.stepped(q), turn, parts, t, me, near, w, vs)

def cook_dye(+ready: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +q: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +vs: +List<U32>,
  +r: M.Yes(ready), +g: {gain == 13421773 : U32}, +f: {full == M.one() : U32}, +e: {T.ends(q) == T.ends(p) : Bool}) ->
    {B.cook(ready, 1n+a, 2n+s, m, q, turn, gain, full, parts, t, me, near, dyed(w, vs)) ==
      shaded(B.cook(ready, 1n+a, 2n+s, m, p, turn, gain, full, parts, t, me, near, w), Some{T.pace(M.Float{}, q)}, vs) : B.Moved}:
  %Equal.sym(Bool, ready, True{}, r) : {B.cook(_, 1n+a, 2n+s, m, q, turn, gain, full, parts, t, me, near, dyed(w, vs)) == shaded(B.cook(_, 1n+a, 2n+s, m, p, turn, gain, full, parts, t, me, near, w), Some{T.pace(M.Float{}, q)}, vs) : B.Moved}
  %Equal.sym(U32, gain, 13421773, g) : {B.cook(True{}, 1n+a, 2n+s, m, q, turn, _, full, parts, t, me, near, dyed(w, vs)) == shaded(B.cook(True{}, 1n+a, 2n+s, m, p, turn, _, full, parts, t, me, near, w), Some{T.pace(M.Float{}, q)}, vs) : B.Moved}
  %Equal.sym(U32, full, M.one(), f) : {B.cook(True{}, 1n+a, 2n+s, m, q, turn, 13421773, _, parts, t, me, near, dyed(w, vs)) == shaded(B.cook(True{}, 1n+a, 2n+s, m, p, turn, 13421773, _, parts, t, me, near, w), Some{T.pace(M.Float{}, q)}, vs) : B.Moved}
  full_heat(a, s, m, p, q, turn, parts, t, me, near, w, vs, e)

def Baked(+on: Bool, +coal: Nat, +sand: Nat, +m: Nat, +p: U32, +q: U32, +turn: Nat, +gain: U32, +full: U32, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +vs: +List<U32>) -> Data:
  {B.update(Some{B.Oven{on, gain, full, near}}, B.Smelt{coal, sand, m, q, turn}, parts, t, i, dyed(w, vs)) ==
    shaded(B.update(Some{B.Oven{on, gain, full, near}}, B.Smelt{coal, sand, m, p, turn}, parts, t, i, w), Some{T.pace(M.Float{}, q)}, vs) : B.Moved}

def oven_dye(+on: Bool, coal: Nat, sand: Nat, +m: Nat, +p: U32, +q: U32, +turn: Nat, +gain: U32, +full: U32, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +vs: +List<U32>,
  +ok: M.Yes(at_work(on && (B.warm_of(t) && Nat.is_lt(m, 10n)), coal, sand, p, gain, full)), +e: {T.ends(q) == T.ends(p) : Bool}) ->
    Baked(on, coal, sand, m, p, q, turn, gain, full, near, parts, t, i, w, vs):
  match coal sand:
    case 1n++a 2n++s:
      +u = {on && (B.warm_of(t) && Nat.is_lt(m, 10n)) : Bool}
      +g = {U32.is_eq(gain, 13421773) : Bool}
      +f = {U32.is_eq(full, M.one()) : Bool}
      +k = {T.marked(p) : Bool}
      +o2 = {M.right(u, g && (f && k), ok) : M.Yes(g && (f && k))}
      +r = {B.cook(u, 1n+a, 2n+s, m, p, turn, gain, full, parts, t, i, near, w) : B.Moved}
      +c = {cook_dye(u, a, s, m, p, q, turn, gain, full, parts, t, i, near, w, vs, M.left(u, g && (f && k), ok),
        M.u32_sound(gain, 13421773, M.left(g, f && k, o2)), M.u32_sound(full, M.one(), M.left(f, k, M.right(g, f && k, o2))), e) :
        {B.cook(u, 1n+a, 2n+s, m, q, turn, gain, full, parts, t, i, near, dyed(w, vs)) == shaded(r, Some{T.pace(M.Float{}, q)}, vs) : B.Moved}}
      %Equal.sym(B.Moved, B.cook(u, 1n+a, 2n+s, m, q, turn, gain, full, parts, t, i, near, dyed(w, vs)), shaded(r, Some{T.pace(M.Float{}, q)}, vs), c) :
        {B.dump(B.fire_of(t), parts, t, i, near, _) == shaded(B.dump(B.fire_of(t), parts, t, i, near, r), Some{T.pace(M.Float{}, q)}, vs) : B.Moved}
      dump_dye(B.fire_of(t), parts, t, i, near, r, vs, Some{T.pace(M.Float{}, q)})
    case 0n +s:
      Empty.absurd(Baked(on, 0n, s, m, p, q, turn, gain, full, near, parts, t, i, w, vs), M.clash(ok))
    case 1n++a 0n:
      Empty.absurd(Baked(on, 1n+a, 0n, m, p, q, turn, gain, full, near, parts, t, i, w, vs), M.clash(ok))
    case 1n++a 1n:
      Empty.absurd(Baked(on, 1n+a, 1n, m, p, q, turn, gain, full, near, parts, t, i, w, vs), M.clash(ok))

# ---- One visit ----

def set_word(vs: +List<U32>, i: Nat, u: U32) -> +List<U32>:
  List.set(&2, U32, vs, i, u)

def dye_new(cells: +List<B.Cell>, vs: +List<U32>, i: Nat, +c: B.Cell, +u: U32, +v: U32, +e: {nth(vs, i) == Some{v} : Maybe<&2, U32>}) ->
    {List.set(&2, B.Cell, dye(cells, vs), i, tone(c, Some{u})) == dye(List.set(&2, B.Cell, cells, i, c), set_word(vs, i, u)) : +List<B.Cell>}:
  match cells vs i:
    case Nil{} vs i:
      {==}
    case Con{d, r} Con{w, s} 0n:
      {==}
    case Con{+d, +r} Con{+w, +s} 1n++j:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, t => tone(d, Some{w}) <> t, List.set(&2, B.Cell, dye(r, s), j, tone(c, Some{u})), dye(List.set(&2, B.Cell, r, j, c), set_word(s, j, u)), dye_new(r, s, j, c, u, v, e))
    case Con{+d, +r} Nil{} +i:
      Empty.absurd({List.set(&2, B.Cell, dye(d <> r, Nil{}), i, tone(c, Some{u})) == dye(List.set(&2, B.Cell, d <> r, i, c), set_word(Nil{}, i, u)) : +List<B.Cell>}, T.none_some(U32, v, e))

def requeue_dye(gone: Bool, +c: B.Cell, +i: Nat, w: B.Work, +vs: +List<U32>, +us: +List<U32>, +v: Maybe<&2, U32>,
  e: @+cells:+List<B.Cell> -> {List.set(&2, B.Cell, dye(cells, vs), i, tone(c, v)) == dye(List.set(&2, B.Cell, cells, i, c), us) : +List<B.Cell>}) ->
    {B.requeue(gone, tone(c, v), i, dyed(w, vs)) == dyed(B.requeue(gone, c, i, w), us) : B.Work}:
  match gone w:
    case True{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      work_cells(List.set(&2, B.Cell, dye(cells, vs), i, tone(c, v)), dye(List.set(&2, B.Cell, cells, i, c), us), done, M.swap(todo), sold, wrong, lost, e(cells))
    case False{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      work_cells(List.set(&2, B.Cell, dye(cells, vs), i, tone(c, v)), dye(List.set(&2, B.Cell, cells, i, c), us), i <> done, todo, sold, wrong, lost, e(cells))

def settle_dye(r: B.Moved, +i: Nat, +vs: +List<U32>, +us: +List<U32>, +v: Maybe<&2, U32>,
  e: @+c:B.Cell -> @+cells:+List<B.Cell> -> {List.set(&2, B.Cell, dye(cells, vs), i, tone(c, v)) == dye(List.set(&2, B.Cell, cells, i, c), us) : +List<B.Cell>}) ->
    {B.settle(i, shaded(r, v, vs)) == dyed(B.settle(i, r), us) : B.Work}:
  match r:
    case B.Moved{+c, +w}:
      %Equal.sym(Bool, B.cell_asleep(tone(c, v)), B.cell_asleep(c), cell_asleep_dye(c, vs, v)) :
        {B.requeue(_, tone(c, v), i, dyed(w, vs)) == dyed(B.requeue(B.cell_asleep(c), c, i, w), us) : B.Work}
      requeue_dye(B.cell_asleep(c), c, i, w, vs, us, v, e(c))

def lost_visit(+part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, w: B.Work, +vs: +List<U32>) ->
    {B.visit(None{}, part, parts, t, i, dyed(w, vs)) == dyed(B.visit(None{}, part, parts, t, i, w), vs) : B.Work}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def plain_visit(+part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +vs: +List<U32>, +o: Maybe<&2, U32>, +n: {nth(vs, i) == o : Maybe<&2, U32>}, +no: Plainly(part, c)) ->
    {B.visit(Some{tone(c, o)}, part, parts, t, i, dyed(w, vs)) == dyed(B.visit(Some{c}, part, parts, t, i, w), vs) : B.Work}:
  +r = {B.update(part, c, parts, t, i, w) : B.Moved}
  %Equal.sym(B.Moved, B.update(part, tone(c, o), parts, t, i, dyed(w, vs)), shaded(r, o, vs), update_dye(part, c, parts, t, i, w, vs, o, no)) :
    {B.settle(i, _) == dyed(B.settle(i, r), vs) : B.Work}
  settle_dye(r, i, vs, vs, o, +d => +cells => (%n : {List.set(&2, B.Cell, dye(cells, vs), i, tone(d, _)) == dye(List.set(&2, B.Cell, cells, i, d), vs) : +List<B.Cell>}
    dye_set(cells, vs, i, d)))

def Changed(+part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +vs: +List<U32>, +o: Maybe<&2, U32>) -> Data:
  {B.visit(toned(cell, o), part, parts, t, i, dyed(w, vs)) == dyed(B.visit(cell, part, parts, t, i, w), hues(part, cell, vs, i)) : B.Work}

# An update in order comes out the same under other clocks, the words having
# moved on if it was a smelter's.
def visit_dye(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +vs: +List<U32>, +o: Maybe<&2, U32>, +n: {nth(vs, i) == o : Maybe<&2, U32>},
  +ok: M.Yes(in_order(part, cell, t)), +h: InStep(part, cell, o)) -> Changed(part, cell, parts, t, i, w, vs, o):
  match part cell o:
    case None{} None{} +o:
      lost_visit(None{}, parts, t, i, w, vs)
    case None{} Some{+c} +o:
      plain_visit(None{}, c, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} None{} +o:
      lost_visit(Some{B.Track{q0, q1, q2, q3, q4}}, parts, t, i, w, vs)
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}} Some{+c} +o:
      plain_visit(Some{B.Track{q0, q1, q2, q3, q4}}, c, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Hub{+q0}} None{} +o:
      lost_visit(Some{B.Hub{q0}}, parts, t, i, w, vs)
    case Some{B.Hub{+q0}} Some{+c} +o:
      plain_visit(Some{B.Hub{q0}}, c, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Cross{+q0}} None{} +o:
      lost_visit(Some{B.Cross{q0}}, parts, t, i, w, vs)
    case Some{B.Cross{+q0}} Some{+c} +o:
      plain_visit(Some{B.Cross{q0}}, c, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} None{} +o:
      lost_visit(Some{B.Span{q0, q1, q2, q3, q4}}, parts, t, i, w, vs)
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}} Some{+c} +o:
      plain_visit(Some{B.Span{q0, q1, q2, q3, q4}}, c, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Gate{+q0, +q1, +q2}} None{} +o:
      lost_visit(Some{B.Gate{q0, q1, q2}}, parts, t, i, w, vs)
    case Some{B.Gate{+q0, +q1, +q2}} Some{+c} +o:
      plain_visit(Some{B.Gate{q0, q1, q2}}, c, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Lifter{+q0, +q1, +q2}} None{} +o:
      lost_visit(Some{B.Lifter{q0, q1, q2}}, parts, t, i, w, vs)
    case Some{B.Lifter{+q0, +q1, +q2}} Some{+c} +o:
      plain_visit(Some{B.Lifter{q0, q1, q2}}, c, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Stack{+q0, +q1, +q2}} None{} +o:
      lost_visit(Some{B.Stack{q0, q1, q2}}, parts, t, i, w, vs)
    case Some{B.Stack{+q0, +q1, +q2}} Some{+c} +o:
      plain_visit(Some{B.Stack{q0, q1, q2}}, c, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Sink{}} None{} +o:
      lost_visit(Some{B.Sink{}}, parts, t, i, w, vs)
    case Some{B.Sink{}} Some{+c} +o:
      plain_visit(Some{B.Sink{}}, c, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Fixed{}} None{} +o:
      lost_visit(Some{B.Fixed{}}, parts, t, i, w, vs)
    case Some{B.Fixed{}} Some{+c} +o:
      plain_visit(Some{B.Fixed{}}, c, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Oven{+on, +gain, +full, +near}} None{} +o:
      lost_visit(Some{B.Oven{on, gain, full, near}}, parts, t, i, w, vs)
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Belt{+x0, +x1, +x2}} +o:
      plain_visit(Some{B.Oven{on, gain, full, near}}, B.Belt{x0, x1, x2}, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Held{+x0, +x1, +x2, +x3, +x4, +x5, +x6}} +o:
      plain_visit(Some{B.Oven{on, gain, full, near}}, B.Held{x0, x1, x2, x3, x4, x5, x6}, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Lanes{+x0, +x1, +x2, +x3, +x4}} +o:
      plain_visit(Some{B.Oven{on, gain, full, near}}, B.Lanes{x0, x1, x2, x3, x4}, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Stock{+x0, +x1, +x2, +x3, +x4, +x5, +x6, +x7}} +o:
      plain_visit(Some{B.Oven{on, gain, full, near}}, B.Stock{x0, x1, x2, x3, x4, x5, x6, x7}, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Flips{+x0, +x1, +x2, +x3}} +o:
      plain_visit(Some{B.Oven{on, gain, full, near}}, B.Flips{x0, x1, x2, x3}, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Lift{+x0, +x1, +x2}} +o:
      plain_visit(Some{B.Oven{on, gain, full, near}}, B.Lift{x0, x1, x2}, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Tray{+x0, +x1, +x2, +x3, +x4, +x5}} +o:
      plain_visit(Some{B.Oven{on, gain, full, near}}, B.Tray{x0, x1, x2, x3, x4, x5}, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Still{}} +o:
      plain_visit(Some{B.Oven{on, gain, full, near}}, B.Still{}, parts, t, i, w, vs, o, n, Unit{})
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Smelt{+a, +b, +m, +p, +u}} None{}:
      Empty.absurd(Changed(Some{B.Oven{on, gain, full, near}}, Some{B.Smelt{a, b, m, p, u}}, parts, t, i, w, vs, None{}), h)
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Smelt{+a, +b, +m, +p, +u}} Some{+q}:
      +r = {B.update(Some{B.Oven{on, gain, full, near}}, B.Smelt{a, b, m, p, u}, parts, t, i, w) : B.Moved}
      %T.set_at(nth(vs, i), vs, i, q, n) : {B.visit(Some{B.Smelt{a, b, m, q, u}}, Some{B.Oven{on, gain, full, near}}, parts, t, i, dyed(w, vs)) == dyed(B.settle(i, r), _) : B.Work}
      %Equal.sym(B.Moved, B.update(Some{B.Oven{on, gain, full, near}}, B.Smelt{a, b, m, q, u}, parts, t, i, dyed(w, vs)), shaded(r, Some{T.pace(M.Float{}, q)}, vs), oven_dye(on, a, b, m, p, q, u, gain, full, near, parts, t, i, w, vs, ok, h)) :
        {B.settle(i, _) == dyed(B.settle(i, r), set_word(vs, i, T.pace(M.Float{}, q))) : B.Work}
      settle_dye(r, i, vs, set_word(vs, i, T.pace(M.Float{}, q)), Some{T.pace(M.Float{}, q)}, +c => +cells => dye_new(cells, vs, i, c, T.pace(M.Float{}, q), q, n))

# ---- A whole update loop under other clocks ----

def at_work_marked(+ready: Bool, coal: Nat, sand: Nat, +p: U32, +gain: U32, +full: U32, +ok: M.Yes(at_work(ready, coal, sand, p, gain, full))) -> M.Yes(T.marked(p)):
  match coal sand:
    case 1n+a 2n+s:
      +g = {U32.is_eq(gain, 13421773) : Bool}
      +f = {U32.is_eq(full, M.one()) : Bool}
      M.right(f, T.marked(p), M.right(g, f && T.marked(p), M.right(ready, g && (f && T.marked(p)), ok)))
    case 0n s:
      Empty.absurd(M.Yes(T.marked(p)), M.clash(ok))
    case 1n+a 0n:
      Empty.absurd(M.Yes(T.marked(p)), M.clash(ok))
    case 1n+a 1n:
      Empty.absurd(M.Yes(T.marked(p)), M.clash(ok))

def progress_of(c: Maybe<&2, B.Cell>) -> U32:
  match c:
    case Some{B.Smelt{a, b, m, p, t}}:
      p
    case o:
      0

def progress_same(+a: Nat, +b: Nat, +m: Nat, +p: U32, +t: Nat, +q: U32, e: {Some{B.Smelt{a, b, m, p, t}} == Some{B.Smelt{a, b, m, q, t}} : Maybe<&2, B.Cell>}) -> {p == q : U32}:
  Equal.cong(Maybe<&2, B.Cell>, U32, x => progress_of(x), Some{B.Smelt{a, b, m, p, t}}, Some{B.Smelt{a, b, m, q, t}}, e)

# What two words do to one cell: a leaves it as it is, and b ends crafts with it.
def in_step(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +tk: B.Tick, +a: U32, +b: U32, +v: U32, +t: T.Tie(a, b, v), +ok: M.Yes(in_order(part, cell, tk)),
  e: {toned(cell, Some{a}) == cell : Maybe<&2, B.Cell>}) -> InStep(part, cell, Some{b}):
  match part cell:
    case Some{B.Oven{on, +gain, +full, near}} Some{B.Smelt{+x, +y, +m, +p, +u}}:
      T.in_step_ends(a, b, v, p, t, at_work_marked(on && (B.warm_of(tk) && Nat.is_lt(m, 10n)), x, y, p, gain, full, ok), progress_same(x, y, m, a, u, p, e))
    case None{} cell:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} None{}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Belt{x0, x1, x2}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Held{x0, x1, x2, x3, x4, x5, x6}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Lanes{x0, x1, x2, x3, x4}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Stock{x0, x1, x2, x3, x4, x5, x6, x7}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Flips{x0, x1, x2, x3}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Lift{x0, x1, x2}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Tray{x0, x1, x2, x3, x4, x5}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Still{}}:
      Unit{}
    case Some{B.Track{q0, q1, q2, q3, q4}} cell:
      Unit{}
    case Some{B.Hub{q0}} cell:
      Unit{}
    case Some{B.Cross{q0}} cell:
      Unit{}
    case Some{B.Span{q0, q1, q2, q3, q4}} cell:
      Unit{}
    case Some{B.Gate{q0, q1, q2}} cell:
      Unit{}
    case Some{B.Lifter{q0, q1, q2}} cell:
      Unit{}
    case Some{B.Stack{q0, q1, q2}} cell:
      Unit{}
    case Some{B.Sink{}} cell:
      Unit{}
    case Some{B.Fixed{}} cell:
      Unit{}

def own_step(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +a: U32, e: {toned(cell, Some{a}) == cell : Maybe<&2, B.Cell>}) -> InStep(part, cell, Some{a}):
  match part cell:
    case Some{B.Oven{on, gain, full, near}} Some{B.Smelt{+x, +y, +m, +p, +u}}:
      Equal.cong(U32, Bool, z => T.ends(z), a, p, progress_same(x, y, m, a, u, p, e))
    case None{} cell:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} None{}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Belt{x0, x1, x2}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Held{x0, x1, x2, x3, x4, x5, x6}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Lanes{x0, x1, x2, x3, x4}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Stock{x0, x1, x2, x3, x4, x5, x6, x7}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Flips{x0, x1, x2, x3}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Lift{x0, x1, x2}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Tray{x0, x1, x2, x3, x4, x5}}:
      Unit{}
    case Some{B.Oven{on, gain, full, near}} Some{B.Still{}}:
      Unit{}
    case Some{B.Track{q0, q1, q2, q3, q4}} cell:
      Unit{}
    case Some{B.Hub{q0}} cell:
      Unit{}
    case Some{B.Cross{q0}} cell:
      Unit{}
    case Some{B.Span{q0, q1, q2, q3, q4}} cell:
      Unit{}
    case Some{B.Gate{q0, q1, q2}} cell:
      Unit{}
    case Some{B.Lifter{q0, q1, q2}} cell:
      Unit{}
    case Some{B.Stack{q0, q1, q2}} cell:
      Unit{}
    case Some{B.Sink{}} cell:
      Unit{}
    case Some{B.Fixed{}} cell:
      Unit{}

def oven_marked(+ready: Bool, +gain: U32, +full: U32, +x: Nat, +y: Nat, +m: Nat, +p: U32, +u: Nat, +a: U32, +ok: M.Yes(at_work(ready, x, y, p, gain, full)),
  e: {toned(Some{B.Smelt{x, y, m, p, u}}, Some{a}) == Some{B.Smelt{x, y, m, p, u}} : Maybe<&2, B.Cell>}) -> M.Yes(T.marked(a)):
  %Equal.sym(U32, a, p, progress_same(x, y, m, a, u, p, e)) : M.Yes(T.marked(_))
  at_work_marked(ready, x, y, p, gain, full, ok)

def ties_hues(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +tk: B.Tick, +ks: +List<Bool>, +as: +List<U32>, +bs: +List<U32>, +vs: +List<U32>, +i: Nat, +a: U32, +b: U32,
  +ok: M.Yes(in_order(part, cell, tk)), +e: {toned(cell, Some{a}) == cell : Maybe<&2, B.Cell>},
  +x: {nth(as, i) == Some{a} : Maybe<&2, U32>}, +y: {nth(bs, i) == Some{b} : Maybe<&2, U32>}, h: T.Ties(ks, as, bs, vs)) -> T.Ties(ks, hues(part, cell, as, i), hues(part, cell, bs, i), vs):
  match part cell:
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Smelt{+c, +s, +m, +p, +u}}:
      %T.set_at(nth(as, i), as, i, a, x) : T.Ties(ks, _, T.set_next(nth(bs, i), bs, i), vs)
      %T.set_at(nth(bs, i), bs, i, b, y) : T.Ties(ks, set_word(as, i, T.pace(M.Float{}, a)), _, vs)
      T.ties_next(ks, as, bs, vs, i, h, a, b, x, y, oven_marked(on && (B.warm_of(tk) && Nat.is_lt(m, 10n)), gain, full, c, s, m, p, u, a, ok, e))
    case None{} cell:
      h
    case Some{B.Oven{on, gain, full, near}} None{}:
      h
    case Some{B.Oven{on, gain, full, near}} Some{B.Belt{x0, x1, x2}}:
      h
    case Some{B.Oven{on, gain, full, near}} Some{B.Held{x0, x1, x2, x3, x4, x5, x6}}:
      h
    case Some{B.Oven{on, gain, full, near}} Some{B.Lanes{x0, x1, x2, x3, x4}}:
      h
    case Some{B.Oven{on, gain, full, near}} Some{B.Stock{x0, x1, x2, x3, x4, x5, x6, x7}}:
      h
    case Some{B.Oven{on, gain, full, near}} Some{B.Flips{x0, x1, x2, x3}}:
      h
    case Some{B.Oven{on, gain, full, near}} Some{B.Lift{x0, x1, x2}}:
      h
    case Some{B.Oven{on, gain, full, near}} Some{B.Tray{x0, x1, x2, x3, x4, x5}}:
      h
    case Some{B.Oven{on, gain, full, near}} Some{B.Still{}}:
      h
    case Some{B.Track{q0, q1, q2, q3, q4}} cell:
      h
    case Some{B.Hub{q0}} cell:
      h
    case Some{B.Cross{q0}} cell:
      h
    case Some{B.Span{q0, q1, q2, q3, q4}} cell:
      h
    case Some{B.Gate{q0, q1, q2}} cell:
      h
    case Some{B.Lifter{q0, q1, q2}} cell:
      h
    case Some{B.Stack{q0, q1, q2}} cell:
      h
    case Some{B.Sink{}} cell:
      h
    case Some{B.Fixed{}} cell:
      h

def kinds(cells: +List<B.Cell>) -> +List<Bool>:
  match cells:
    case Nil{}:
      Nil{}
    case Con{B.Smelt{a, b, m, p, t}, r}:
      True{} <> kinds(r)
    case Con{c, r}:
      False{} <> kinds(r)

# The update loop, with every update in order, and the smelters where ks says.
def clean(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +ks: +List<Bool>, w: B.Work) -> Bool:
  match fuel w:
    case fuel B.Work{cells, done, Nil{}, sold, wrong, lost}:
      T.same_bits(kinds(cells), ks)
    case 0n B.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
      False{}
    case 1n+f B.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
      +part = List.get(&2, B.Part, parts, i)
      +cell = List.get(&2, B.Cell, cells, i)
      (T.is_some(Bool, List.get(&2, Bool, ks, i)) && in_order(part, cell, t)) &&
        clean(f, parts, t, ks, B.visit(cell, part, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))

def hued(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work, vs: +List<U32>) -> +List<U32>:
  match fuel w:
    case 1n+f B.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
      +part = List.get(&2, B.Part, parts, i)
      +cell = List.get(&2, B.Cell, cells, i)
      hued(f, parts, t, B.visit(cell, part, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}), hues(part, cell, vs, i))
    case _ _:
      vs

# w is what a loop ended with; as and bs are the words it ended with.
def RanIn(+ks: +List<Bool>, +w: B.Work, +w2: B.Work, +as: +List<U32>, +bs: +List<U32>, +vs: +List<U32>) -> Data:
  M.Both({w2 == dyed(w, bs) : B.Work}, M.Both({dye(B.cells_of(w), as) == B.cells_of(w) : +List<B.Cell>}, M.Both(T.Ties(ks, as, bs, vs), M.Yes(T.same_bits(kinds(B.cells_of(w)), ks)))))

def own_look(+cells: +List<B.Cell>, +as: +List<U32>, +i: Nat, +a: U32, +e: {dye(cells, as) == cells : +List<B.Cell>}, +x: {nth(as, i) == Some{a} : Maybe<&2, U32>}) ->
    {toned(List.get(&2, B.Cell, cells, i), Some{a}) == List.get(&2, B.Cell, cells, i) : Maybe<&2, B.Cell>}:
  %x : {toned(List.get(&2, B.Cell, cells, i), _) == List.get(&2, B.Cell, cells, i) : Maybe<&2, B.Cell>}
  %dye_get(cells, as, i) : {_ == List.get(&2, B.Cell, cells, i) : Maybe<&2, B.Cell>}
  Equal.cong(+List<B.Cell>, Maybe<&2, B.Cell>, y => List.get(&2, B.Cell, y, i), dye(cells, as), cells, e)

def work_dyed(w: B.Work, +as: +List<U32>, +e: {dye(B.cells_of(w), as) == B.cells_of(w) : +List<B.Cell>}) -> {dyed(w, as) == w : B.Work}:
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      work_cells(dye(cells, as), cells, done, todo, sold, wrong, lost, e)

def cells_dyed(w: B.Work, +as: +List<U32>) -> {dye(B.cells_of(w), as) == B.cells_of(dyed(w, as)) : +List<B.Cell>}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

# After one update in order: the same with b's words, and a's words still fit.
def own_visit(+part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +as: +List<U32>, +a: U32, +x: {nth(as, i) == Some{a} : Maybe<&2, U32>},
  +ok: M.Yes(in_order(part, cell, t)), +e: {toned(cell, Some{a}) == cell : Maybe<&2, B.Cell>}, +inv: {dye(B.cells_of(w), as) == B.cells_of(w) : +List<B.Cell>}) ->
    {dye(B.cells_of(B.visit(cell, part, parts, t, i, w)), hues(part, cell, as, i)) == B.cells_of(B.visit(cell, part, parts, t, i, w)) : +List<B.Cell>}:
  +r = {B.visit(cell, part, parts, t, i, w) : B.Work}
  +us = {hues(part, cell, as, i) : +List<U32>}
  +v = {visit_dye(part, cell, parts, t, i, w, as, Some{a}, x, ok, own_step(part, cell, a, e)) :
    {B.visit(toned(cell, Some{a}), part, parts, t, i, dyed(w, as)) == dyed(r, us) : B.Work}}
  +v2 = {(%e : {B.visit(_, part, parts, t, i, w) == dyed(r, us) : B.Work}
    (%work_dyed(w, as, inv) : {B.visit(toned(cell, Some{a}), part, parts, t, i, _) == dyed(r, us) : B.Work}
      v)) : {r == dyed(r, us) : B.Work}}
  Equal.trans(+List<B.Cell>, dye(B.cells_of(r), us), B.cells_of(dyed(r, us)), B.cells_of(r), cells_dyed(r, us),
    Equal.cong(B.Work, +List<B.Cell>, y => B.cells_of(y), dyed(r, us), r, Equal.sym(B.Work, r, dyed(r, us), v2)))

def ran_step(+f: Nat, +parts: +List<B.Part>, +t: B.Tick, +ks: +List<Bool>, +r: B.Work, +r2: B.Work, +as: +List<U32>, +bs: +List<U32>, +vs: +List<U32>, +e: {r2 == dyed(r, bs) : B.Work},
  h: RanIn(ks, B.run(f, parts, t, r), B.run(f, parts, t, dyed(r, bs)), hued(f, parts, t, r, as), hued(f, parts, t, r, bs), vs)) ->
    RanIn(ks, B.run(f, parts, t, r), B.run(f, parts, t, r2), hued(f, parts, t, r, as), hued(f, parts, t, r, bs), vs):
  %Equal.sym(B.Work, r2, dyed(r, bs), e) :
    RanIn(ks, B.run(f, parts, t, r), B.run(f, parts, t, _), hued(f, parts, t, r, as), hued(f, parts, t, r, bs), vs)
  h

def run_two(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +ks: +List<Bool>, w: B.Work, +as: +List<U32>, +bs: +List<U32>, +vs: +List<U32>,
  +inv: {dye(B.cells_of(w), as) == B.cells_of(w) : +List<B.Cell>}, +tt: T.Ties(ks, as, bs, vs), +ok: M.Yes(clean(fuel, parts, t, ks, w))) ->
    RanIn(ks, B.run(fuel, parts, t, w), B.run(fuel, parts, t, dyed(w, bs)), hued(fuel, parts, t, w, as), hued(fuel, parts, t, w, bs), vs):
  match fuel w:
    case 0n B.Work{cells, done, Nil{}, sold, wrong, lost}:
      ({==}, (inv, (tt, ok)))
    case 1n+f B.Work{cells, done, Nil{}, sold, wrong, lost}:
      ({==}, (inv, (tt, ok)))
    case 0n B.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
      Empty.absurd(RanIn(ks, B.run(0n, parts, t, B.Work{cells, done, i <> rest, sold, wrong, lost}), B.run(0n, parts, t, dyed(B.Work{cells, done, i <> rest, sold, wrong, lost}, bs)),
        hued(0n, parts, t, B.Work{cells, done, i <> rest, sold, wrong, lost}, as), hued(0n, parts, t, B.Work{cells, done, i <> rest, sold, wrong, lost}, bs), vs), M.clash(ok))
    case 1n++f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      +part = {List.get(&2, B.Part, parts, i) : Maybe<&2, B.Part>}
      +cell = {List.get(&2, B.Cell, cells, i) : Maybe<&2, B.Cell>}
      +w0 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +k = {List.get(&2, Bool, ks, i) : Maybe<&2, Bool>}
      +r = {B.visit(cell, part, parts, t, i, w0) : B.Work}
      +c1 = {T.is_some(Bool, k) : Bool}
      +c2 = {in_order(part, cell, t) : Bool}
      +c3 = {clean(f, parts, t, ks, r) : Bool}
      +o1 = {M.left(c1 && c2, c3, ok) : M.Yes(c1 && c2)}
      +o3 = {M.right(c1 && c2, c3, ok) : M.Yes(c3)}
      +o2 = {M.right(c1, c2, o1) : M.Yes(c2)}
      T.ties_apart(RanIn(ks, B.run(1n+f, parts, t, B.Work{cells, done, i <> rest, sold, wrong, lost}), B.run(1n+f, parts, t, dyed(B.Work{cells, done, i <> rest, sold, wrong, lost}, bs)),
          hued(1n+f, parts, t, B.Work{cells, done, i <> rest, sold, wrong, lost}, as), hued(1n+f, parts, t, B.Work{cells, done, i <> rest, sold, wrong, lost}, bs), vs),
        ks, as, bs, vs, i, tt, k, {==}, M.left(c1, c2, o1),
        +a => +b => +v => +x => +y => +tie =>
          +e = {own_look(cells, as, i, a, inv, x) : {toned(cell, Some{a}) == cell : Maybe<&2, B.Cell>}}
          ran_step(f, parts, t, ks, r, B.visit(List.get(&2, B.Cell, dye(cells, bs), i), part, parts, t, i, dyed(w0, bs)), hues(part, cell, as, i), hues(part, cell, bs, i), vs,
            (%Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, dye(cells, bs), i), toned(cell, nth(bs, i)), dye_get(cells, bs, i)) :
              {B.visit(_, part, parts, t, i, dyed(w0, bs)) == dyed(r, hues(part, cell, bs, i)) : B.Work}
             (%Equal.sym(Maybe<&2, U32>, nth(bs, i), Some{b}, y) : {B.visit(toned(cell, _), part, parts, t, i, dyed(w0, bs)) == dyed(r, hues(part, cell, bs, i)) : B.Work}
              visit_dye(part, cell, parts, t, i, w0, bs, Some{b}, y, o2, in_step(part, cell, t, a, b, v, tie, o2, e)))),
            run_two(f, parts, t, ks, r, hues(part, cell, as, i), hues(part, cell, bs, i), vs, own_visit(part, cell, parts, t, i, w0, as, a, x, o2, e, inv),
              ties_hues(part, cell, t, ks, as, bs, vs, i, a, b, o2, e, x, y, tt), o3)))

# ---- Painting the clocks ----

def coat(vs: +List<U32>, +cells: +List<B.Cell>) -> +List<B.Cell>:
  dye(cells, T.spread(kinds(cells), vs))

# A print with other craft clocks.
def paint(vs: +List<U32>, x: B.Live) -> B.Live:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      B.Live{m, B.State{coat(vs, cells), order, levels, clock, warm, fault}}

def start_pour(cells: +List<B.Cell>, order: +List<Nat>) -> B.Pour:
  B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}

def fuel_of(+parts: +List<B.Part>) -> Nat:
  Nat.mul(4n, List.length(&2, B.Part, parts))

# The coming tick updates every smelter once at most, crafting at full speed.
def in_line(x: B.Live) -> Bool:
  match x:
    case B.Live{B.Plant{+parts, feeds}, B.State{+cells, order, levels, clock, warm, fault}}:
      +t = B.tick_of(B.later(clock), warm)
      clean(fuel_of(parts), parts, t, kinds(cells), B.work_of(B.pour(feeds, parts, t, levels, start_pour(cells, order))))

def coat_twice(cells: +List<B.Cell>, us: +List<U32>, vs: +List<U32>) ->
    {dye(dye(cells, T.spread(kinds(cells), us)), T.spread(kinds(cells), vs)) == dye(cells, T.spread(kinds(cells), vs)) : +List<B.Cell>}:
  match cells us vs:
    case Nil{} us vs:
      {==}
    case Con{B.Smelt{+a, +b, +m, p, +t}, r} Con{u, us} Con{+v, vs}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Smelt{a, b, m, v, t} <> y, dye(dye(r, T.spread(kinds(r), us)), T.spread(kinds(r), vs)), dye(r, T.spread(kinds(r), vs)), coat_twice(r, us, vs))
    case Con{B.Smelt{+a, +b, +m, p, +t}, r} Nil{} Con{+v, vs}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Smelt{a, b, m, v, t} <> y, dye(dye(r, T.spread(kinds(r), Nil{})), T.spread(kinds(r), vs)), dye(r, T.spread(kinds(r), vs)), coat_twice(r, Nil{}, vs))
    case Con{B.Smelt{+a, +b, +m, p, +t}, r} Con{u, us} Nil{}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Smelt{a, b, m, 0, t} <> y, dye(dye(r, T.spread(kinds(r), us)), T.spread(kinds(r), Nil{})), dye(r, T.spread(kinds(r), Nil{})), coat_twice(r, us, Nil{}))
    case Con{B.Smelt{+a, +b, +m, p, +t}, r} Nil{} Nil{}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Smelt{a, b, m, 0, t} <> y, dye(dye(r, T.spread(kinds(r), Nil{})), T.spread(kinds(r), Nil{})), dye(r, T.spread(kinds(r), Nil{})), coat_twice(r, Nil{}, Nil{}))
    case Con{B.Belt{+x0, +x1, +x2}, r} us vs:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Belt{x0, x1, x2} <> y, dye(dye(r, T.spread(kinds(r), us)), T.spread(kinds(r), vs)), dye(r, T.spread(kinds(r), vs)), coat_twice(r, us, vs))
    case Con{B.Held{+x0, +x1, +x2, +x3, +x4, +x5, +x6}, r} us vs:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Held{x0, x1, x2, x3, x4, x5, x6} <> y, dye(dye(r, T.spread(kinds(r), us)), T.spread(kinds(r), vs)), dye(r, T.spread(kinds(r), vs)), coat_twice(r, us, vs))
    case Con{B.Lanes{+x0, +x1, +x2, +x3, +x4}, r} us vs:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Lanes{x0, x1, x2, x3, x4} <> y, dye(dye(r, T.spread(kinds(r), us)), T.spread(kinds(r), vs)), dye(r, T.spread(kinds(r), vs)), coat_twice(r, us, vs))
    case Con{B.Stock{+x0, +x1, +x2, +x3, +x4, +x5, +x6, +x7}, r} us vs:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Stock{x0, x1, x2, x3, x4, x5, x6, x7} <> y, dye(dye(r, T.spread(kinds(r), us)), T.spread(kinds(r), vs)), dye(r, T.spread(kinds(r), vs)), coat_twice(r, us, vs))
    case Con{B.Flips{+x0, +x1, +x2, +x3}, r} us vs:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Flips{x0, x1, x2, x3} <> y, dye(dye(r, T.spread(kinds(r), us)), T.spread(kinds(r), vs)), dye(r, T.spread(kinds(r), vs)), coat_twice(r, us, vs))
    case Con{B.Lift{+x0, +x1, +x2}, r} us vs:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Lift{x0, x1, x2} <> y, dye(dye(r, T.spread(kinds(r), us)), T.spread(kinds(r), vs)), dye(r, T.spread(kinds(r), vs)), coat_twice(r, us, vs))
    case Con{B.Tray{+x0, +x1, +x2, +x3, +x4, +x5}, r} us vs:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Tray{x0, x1, x2, x3, x4, x5} <> y, dye(dye(r, T.spread(kinds(r), us)), T.spread(kinds(r), vs)), dye(r, T.spread(kinds(r), vs)), coat_twice(r, us, vs))
    case Con{B.Still{}, r} us vs:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Still{} <> y, dye(dye(r, T.spread(kinds(r), us)), T.spread(kinds(r), vs)), dye(r, T.spread(kinds(r), vs)), coat_twice(r, us, vs))

def kinds_dye(cells: +List<B.Cell>, vs: +List<U32>) -> {kinds(dye(cells, vs)) == kinds(cells) : +List<Bool>}:
  match cells vs:
    case Nil{} vs:
      {==}
    case Con{B.Smelt{a, b, m, p, t}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => True{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))
    case Con{B.Smelt{a, b, m, p, t}, r} Nil{}:
      Equal.cong(+List<Bool>, +List<Bool>, y => True{} <> y, kinds(dye(r, Nil{})), kinds(r), kinds_dye(r, Nil{}))
    case Con{B.Belt{x0, x1, x2}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))
    case Con{B.Belt{x0, x1, x2}, r} Nil{}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, Nil{})), kinds(r), kinds_dye(r, Nil{}))
    case Con{B.Held{x0, x1, x2, x3, x4, x5, x6}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))
    case Con{B.Held{x0, x1, x2, x3, x4, x5, x6}, r} Nil{}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, Nil{})), kinds(r), kinds_dye(r, Nil{}))
    case Con{B.Lanes{x0, x1, x2, x3, x4}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))
    case Con{B.Lanes{x0, x1, x2, x3, x4}, r} Nil{}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, Nil{})), kinds(r), kinds_dye(r, Nil{}))
    case Con{B.Stock{x0, x1, x2, x3, x4, x5, x6, x7}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))
    case Con{B.Stock{x0, x1, x2, x3, x4, x5, x6, x7}, r} Nil{}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, Nil{})), kinds(r), kinds_dye(r, Nil{}))
    case Con{B.Flips{x0, x1, x2, x3}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))
    case Con{B.Flips{x0, x1, x2, x3}, r} Nil{}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, Nil{})), kinds(r), kinds_dye(r, Nil{}))
    case Con{B.Lift{x0, x1, x2}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))
    case Con{B.Lift{x0, x1, x2}, r} Nil{}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, Nil{})), kinds(r), kinds_dye(r, Nil{}))
    case Con{B.Tray{x0, x1, x2, x3, x4, x5}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))
    case Con{B.Tray{x0, x1, x2, x3, x4, x5}, r} Nil{}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, Nil{})), kinds(r), kinds_dye(r, Nil{}))
    case Con{B.Still{}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))
    case Con{B.Still{}, r} Nil{}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, Nil{})), kinds(r), kinds_dye(r, Nil{}))

def coat_read(cells: +List<B.Cell>, vs: +List<U32>, e: {T.size_of_words(vs) == T.size_of_words(Law.clocks(cells)) : Nat}) -> {Law.clocks(dye(cells, T.spread(kinds(cells), vs))) == vs : +List<U32>}:
  match cells vs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{v, s}:
      Empty.absurd({Nil{} == v <> s : +List<U32>}, T.succ_zero(T.size_of_words(s), e))
    case Con{B.Smelt{a, b, m, p, t}, +r} Nil{}:
      Empty.absurd({0 <> Law.clocks(dye(r, T.spread(kinds(r), Nil{}))) == Nil{} : +List<U32>}, T.succ_zero(T.size_of_words(Law.clocks(r)), Equal.sym(Nat, 0n, 1n+T.size_of_words(Law.clocks(r)), e)))
    case Con{B.Smelt{a, b, m, p, t}, +r} Con{+v, +s}:
      Equal.cong(+List<U32>, +List<U32>, y => v <> y, Law.clocks(dye(r, T.spread(kinds(r), s))), s, coat_read(r, s, Equal.cong(Nat, Nat, n => T.less_one(n), 1n+T.size_of_words(s), 1n+T.size_of_words(Law.clocks(r)), e)))
    case Con{B.Belt{+x0, +x1, +x2}, r} vs:
      coat_read(r, vs, e)
    case Con{B.Held{+x0, +x1, +x2, +x3, +x4, +x5, +x6}, r} vs:
      coat_read(r, vs, e)
    case Con{B.Lanes{+x0, +x1, +x2, +x3, +x4}, r} vs:
      coat_read(r, vs, e)
    case Con{B.Stock{+x0, +x1, +x2, +x3, +x4, +x5, +x6, +x7}, r} vs:
      coat_read(r, vs, e)
    case Con{B.Flips{+x0, +x1, +x2, +x3}, r} vs:
      coat_read(r, vs, e)
    case Con{B.Lift{+x0, +x1, +x2}, r} vs:
      coat_read(r, vs, e)
    case Con{B.Tray{+x0, +x1, +x2, +x3, +x4, +x5}, r} vs:
      coat_read(r, vs, e)
    case Con{B.Still{}, r} vs:
      coat_read(r, vs, e)

def coat_whole(cells: +List<B.Cell>) -> {dye(cells, T.spread(kinds(cells), Law.clocks(cells))) == cells : +List<B.Cell>}:
  match cells:
    case Nil{}:
      {==}
    case Con{B.Smelt{+a, +b, +m, +p, +t}, +r}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Smelt{a, b, m, p, t} <> y, dye(r, T.spread(kinds(r), Law.clocks(r))), r, coat_whole(r))
    case Con{B.Belt{+x0, +x1, +x2}, +r}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Belt{x0, x1, x2} <> y, dye(r, T.spread(kinds(r), Law.clocks(r))), r, coat_whole(r))
    case Con{B.Held{+x0, +x1, +x2, +x3, +x4, +x5, +x6}, +r}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Held{x0, x1, x2, x3, x4, x5, x6} <> y, dye(r, T.spread(kinds(r), Law.clocks(r))), r, coat_whole(r))
    case Con{B.Lanes{+x0, +x1, +x2, +x3, +x4}, +r}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Lanes{x0, x1, x2, x3, x4} <> y, dye(r, T.spread(kinds(r), Law.clocks(r))), r, coat_whole(r))
    case Con{B.Stock{+x0, +x1, +x2, +x3, +x4, +x5, +x6, +x7}, +r}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Stock{x0, x1, x2, x3, x4, x5, x6, x7} <> y, dye(r, T.spread(kinds(r), Law.clocks(r))), r, coat_whole(r))
    case Con{B.Flips{+x0, +x1, +x2, +x3}, +r}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Flips{x0, x1, x2, x3} <> y, dye(r, T.spread(kinds(r), Law.clocks(r))), r, coat_whole(r))
    case Con{B.Lift{+x0, +x1, +x2}, +r}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Lift{x0, x1, x2} <> y, dye(r, T.spread(kinds(r), Law.clocks(r))), r, coat_whole(r))
    case Con{B.Tray{+x0, +x1, +x2, +x3, +x4, +x5}, +r}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Tray{x0, x1, x2, x3, x4, x5} <> y, dye(r, T.spread(kinds(r), Law.clocks(r))), r, coat_whole(r))
    case Con{B.Still{}, +r}:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Still{} <> y, dye(r, T.spread(kinds(r), Law.clocks(r))), r, coat_whole(r))

def head_cell(xs: +List<B.Cell>) -> Maybe<&2, B.Cell>:
  List.get(&2, B.Cell, xs, 0n)

def rest_cells(xs: +List<B.Cell>) -> +List<B.Cell>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def tail_cells(+c: B.Cell, +r: +List<B.Cell>, +d: B.Cell, +s: +List<B.Cell>, e: {c <> r == d <> s : +List<B.Cell>}) -> {r == s : +List<B.Cell>}:
  Equal.cong(+List<B.Cell>, +List<B.Cell>, x => rest_cells(x), c <> r, d <> s, e)

def head_progress(+a: Nat, +b: Nat, +m: Nat, +w: U32, +t: Nat, +p: U32, +r: +List<B.Cell>, +s: +List<B.Cell>, e: {B.Smelt{a, b, m, w, t} <> r == B.Smelt{a, b, m, p, t} <> s : +List<B.Cell>}) -> {w == p : U32}:
  Equal.cong(+List<B.Cell>, U32, x => progress_of(head_cell(x)), B.Smelt{a, b, m, w, t} <> r, B.Smelt{a, b, m, p, t} <> s, e)

def coat_end(cells: +List<B.Cell>, c: +List<Bool>, vs: +List<U32>, as: +List<U32>, bs: +List<U32>, f: T.Flags(c, vs),
  +e: {Law.clocks(cells) == T.paces(T.marks(c)) : +List<U32>}, +inv: {dye(cells, as) == cells : +List<B.Cell>}, t: T.Ties(kinds(cells), as, bs, T.spread(kinds(cells), vs))) ->
    {dye(cells, bs) == dye(cells, T.spread(kinds(cells), T.paces(vs))) : +List<B.Cell>}:
  match cells c vs as bs:
    case Nil{} c vs as bs:
      {==}
    case Con{B.Smelt{+a, +b, +m, +p, +u}, +r} Con{+x, +c2} Con{+v, +vr} Con{+w, +ar} Con{+z, +br}:
      (f1, f2) = f
      (t1, t2) = t
      +pw = {T.head_clock(p, Law.clocks(r), T.pace(M.Float{}, T.mark(x)), T.paces(T.marks(c2)), e) : {p == T.pace(M.Float{}, T.mark(x)) : U32}}
      +wp = {head_progress(a, b, m, w, u, p, dye(r, ar), r, inv) : {w == p : U32}}
      +zv = {T.tie_end(w, z, v, x, t1, Equal.trans(U32, w, p, T.pace(M.Float{}, T.mark(x)), wp, pw)) : {z == T.pace(M.Float{}, v) : U32}}
      %Equal.sym(U32, z, T.pace(M.Float{}, v), zv) : {B.Smelt{a, b, m, _, u} <> dye(r, br) == B.Smelt{a, b, m, T.pace(M.Float{}, v), u} <> dye(r, T.spread(kinds(r), T.paces(vr))) : +List<B.Cell>}
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => B.Smelt{a, b, m, T.pace(M.Float{}, v), u} <> y, dye(r, br), dye(r, T.spread(kinds(r), T.paces(vr))),
        coat_end(r, c2, vr, ar, br, f2, T.tail_clocks(p, Law.clocks(r), T.pace(M.Float{}, T.mark(x)), T.paces(T.marks(c2)), e), tail_cells(B.Smelt{a, b, m, w, u}, dye(r, ar), B.Smelt{a, b, m, p, u}, r, inv), t2))
    case Con{B.Belt{+x0, +x1, +x2}, +r} +c +vs Con{w, +ar} Con{z, +br}:
      (t1, t2) = t
      Equal.cong(+List<B.Cell>, +List<B.Cell>, q => B.Belt{x0, x1, x2} <> q, dye(r, br), dye(r, T.spread(kinds(r), T.paces(vs))),
        coat_end(r, c, vs, ar, br, f, e, tail_cells(B.Belt{x0, x1, x2}, dye(r, ar), B.Belt{x0, x1, x2}, r, inv), t2))
    case Con{B.Held{+x0, +x1, +x2, +x3, +x4, +x5, +x6}, +r} +c +vs Con{w, +ar} Con{z, +br}:
      (t1, t2) = t
      Equal.cong(+List<B.Cell>, +List<B.Cell>, q => B.Held{x0, x1, x2, x3, x4, x5, x6} <> q, dye(r, br), dye(r, T.spread(kinds(r), T.paces(vs))),
        coat_end(r, c, vs, ar, br, f, e, tail_cells(B.Held{x0, x1, x2, x3, x4, x5, x6}, dye(r, ar), B.Held{x0, x1, x2, x3, x4, x5, x6}, r, inv), t2))
    case Con{B.Lanes{+x0, +x1, +x2, +x3, +x4}, +r} +c +vs Con{w, +ar} Con{z, +br}:
      (t1, t2) = t
      Equal.cong(+List<B.Cell>, +List<B.Cell>, q => B.Lanes{x0, x1, x2, x3, x4} <> q, dye(r, br), dye(r, T.spread(kinds(r), T.paces(vs))),
        coat_end(r, c, vs, ar, br, f, e, tail_cells(B.Lanes{x0, x1, x2, x3, x4}, dye(r, ar), B.Lanes{x0, x1, x2, x3, x4}, r, inv), t2))
    case Con{B.Stock{+x0, +x1, +x2, +x3, +x4, +x5, +x6, +x7}, +r} +c +vs Con{w, +ar} Con{z, +br}:
      (t1, t2) = t
      Equal.cong(+List<B.Cell>, +List<B.Cell>, q => B.Stock{x0, x1, x2, x3, x4, x5, x6, x7} <> q, dye(r, br), dye(r, T.spread(kinds(r), T.paces(vs))),
        coat_end(r, c, vs, ar, br, f, e, tail_cells(B.Stock{x0, x1, x2, x3, x4, x5, x6, x7}, dye(r, ar), B.Stock{x0, x1, x2, x3, x4, x5, x6, x7}, r, inv), t2))
    case Con{B.Flips{+x0, +x1, +x2, +x3}, +r} +c +vs Con{w, +ar} Con{z, +br}:
      (t1, t2) = t
      Equal.cong(+List<B.Cell>, +List<B.Cell>, q => B.Flips{x0, x1, x2, x3} <> q, dye(r, br), dye(r, T.spread(kinds(r), T.paces(vs))),
        coat_end(r, c, vs, ar, br, f, e, tail_cells(B.Flips{x0, x1, x2, x3}, dye(r, ar), B.Flips{x0, x1, x2, x3}, r, inv), t2))
    case Con{B.Lift{+x0, +x1, +x2}, +r} +c +vs Con{w, +ar} Con{z, +br}:
      (t1, t2) = t
      Equal.cong(+List<B.Cell>, +List<B.Cell>, q => B.Lift{x0, x1, x2} <> q, dye(r, br), dye(r, T.spread(kinds(r), T.paces(vs))),
        coat_end(r, c, vs, ar, br, f, e, tail_cells(B.Lift{x0, x1, x2}, dye(r, ar), B.Lift{x0, x1, x2}, r, inv), t2))
    case Con{B.Tray{+x0, +x1, +x2, +x3, +x4, +x5}, +r} +c +vs Con{w, +ar} Con{z, +br}:
      (t1, t2) = t
      Equal.cong(+List<B.Cell>, +List<B.Cell>, q => B.Tray{x0, x1, x2, x3, x4, x5} <> q, dye(r, br), dye(r, T.spread(kinds(r), T.paces(vs))),
        coat_end(r, c, vs, ar, br, f, e, tail_cells(B.Tray{x0, x1, x2, x3, x4, x5}, dye(r, ar), B.Tray{x0, x1, x2, x3, x4, x5}, r, inv), t2))
    case Con{B.Still{}, +r} +c +vs Con{w, +ar} Con{z, +br}:
      (t1, t2) = t
      Equal.cong(+List<B.Cell>, +List<B.Cell>, q => B.Still{} <> q, dye(r, br), dye(r, T.spread(kinds(r), T.paces(vs))),
        coat_end(r, c, vs, ar, br, f, e, tail_cells(B.Still{}, dye(r, ar), B.Still{}, r, inv), t2))
    case Con{B.Smelt{a, b, m, p, u}, +r} Nil{} Nil{} Nil{} Nil{}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(Nil{}))) : +List<B.Cell>}, t)
    case Con{B.Smelt{a, b, m, p, u}, +r} Nil{} Nil{} Nil{} Con{z, br}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, z <> br) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(Nil{}))) : +List<B.Cell>}, t)
    case Con{B.Smelt{a, b, m, p, u}, +r} Nil{} Nil{} Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(Nil{}))) : +List<B.Cell>}, t)
    case Con{B.Smelt{a, b, m, p, u}, +r} Nil{} Nil{} Con{w, ar} Con{z, br}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, z <> br) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(Nil{}))) : +List<B.Cell>}, T.cons_nil(p, Law.clocks(r), e))
    case Con{B.Smelt{a, b, m, p, u}, +r} Nil{} Con{v, vr} Nil{} Nil{}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(v <> vr))) : +List<B.Cell>}, f)
    case Con{B.Smelt{a, b, m, p, u}, +r} Nil{} Con{v, vr} Nil{} Con{z, br}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, z <> br) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(v <> vr))) : +List<B.Cell>}, f)
    case Con{B.Smelt{a, b, m, p, u}, +r} Nil{} Con{v, vr} Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(v <> vr))) : +List<B.Cell>}, f)
    case Con{B.Smelt{a, b, m, p, u}, +r} Nil{} Con{v, vr} Con{w, ar} Con{z, br}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, z <> br) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(v <> vr))) : +List<B.Cell>}, f)
    case Con{B.Smelt{a, b, m, p, u}, +r} Con{x, c2} Nil{} Nil{} Nil{}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(Nil{}))) : +List<B.Cell>}, f)
    case Con{B.Smelt{a, b, m, p, u}, +r} Con{x, c2} Nil{} Nil{} Con{z, br}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, z <> br) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(Nil{}))) : +List<B.Cell>}, f)
    case Con{B.Smelt{a, b, m, p, u}, +r} Con{x, c2} Nil{} Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(Nil{}))) : +List<B.Cell>}, f)
    case Con{B.Smelt{a, b, m, p, u}, +r} Con{x, c2} Nil{} Con{w, ar} Con{z, br}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, z <> br) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(Nil{}))) : +List<B.Cell>}, f)
    case Con{B.Smelt{a, b, m, p, u}, +r} Con{x, c2} Con{v, vr} Nil{} Nil{}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(v <> vr))) : +List<B.Cell>}, t)
    case Con{B.Smelt{a, b, m, p, u}, +r} Con{x, c2} Con{v, vr} Nil{} Con{z, br}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, z <> br) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(v <> vr))) : +List<B.Cell>}, t)
    case Con{B.Smelt{a, b, m, p, u}, +r} Con{x, c2} Con{v, vr} Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(B.Smelt{a, b, m, p, u} <> r, T.spread(kinds(B.Smelt{a, b, m, p, u} <> r), T.paces(v <> vr))) : +List<B.Cell>}, t)
    case Con{B.Belt{+x0, +x1, +x2}, +r} c +vs Nil{} +bs:
      Empty.absurd({dye(B.Belt{x0, x1, x2} <> r, bs) == dye(B.Belt{x0, x1, x2} <> r, T.spread(kinds(B.Belt{x0, x1, x2} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Held{+x0, +x1, +x2, +x3, +x4, +x5, +x6}, +r} c +vs Nil{} +bs:
      Empty.absurd({dye(B.Held{x0, x1, x2, x3, x4, x5, x6} <> r, bs) == dye(B.Held{x0, x1, x2, x3, x4, x5, x6} <> r, T.spread(kinds(B.Held{x0, x1, x2, x3, x4, x5, x6} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Lanes{+x0, +x1, +x2, +x3, +x4}, +r} c +vs Nil{} +bs:
      Empty.absurd({dye(B.Lanes{x0, x1, x2, x3, x4} <> r, bs) == dye(B.Lanes{x0, x1, x2, x3, x4} <> r, T.spread(kinds(B.Lanes{x0, x1, x2, x3, x4} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Stock{+x0, +x1, +x2, +x3, +x4, +x5, +x6, +x7}, +r} c +vs Nil{} +bs:
      Empty.absurd({dye(B.Stock{x0, x1, x2, x3, x4, x5, x6, x7} <> r, bs) == dye(B.Stock{x0, x1, x2, x3, x4, x5, x6, x7} <> r, T.spread(kinds(B.Stock{x0, x1, x2, x3, x4, x5, x6, x7} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Flips{+x0, +x1, +x2, +x3}, +r} c +vs Nil{} +bs:
      Empty.absurd({dye(B.Flips{x0, x1, x2, x3} <> r, bs) == dye(B.Flips{x0, x1, x2, x3} <> r, T.spread(kinds(B.Flips{x0, x1, x2, x3} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Lift{+x0, +x1, +x2}, +r} c +vs Nil{} +bs:
      Empty.absurd({dye(B.Lift{x0, x1, x2} <> r, bs) == dye(B.Lift{x0, x1, x2} <> r, T.spread(kinds(B.Lift{x0, x1, x2} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Tray{+x0, +x1, +x2, +x3, +x4, +x5}, +r} c +vs Nil{} +bs:
      Empty.absurd({dye(B.Tray{x0, x1, x2, x3, x4, x5} <> r, bs) == dye(B.Tray{x0, x1, x2, x3, x4, x5} <> r, T.spread(kinds(B.Tray{x0, x1, x2, x3, x4, x5} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Still{}, +r} c +vs Nil{} +bs:
      Empty.absurd({dye(B.Still{} <> r, bs) == dye(B.Still{} <> r, T.spread(kinds(B.Still{} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Belt{+x0, +x1, +x2}, +r} c +vs Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Belt{x0, x1, x2} <> r, Nil{}) == dye(B.Belt{x0, x1, x2} <> r, T.spread(kinds(B.Belt{x0, x1, x2} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Held{+x0, +x1, +x2, +x3, +x4, +x5, +x6}, +r} c +vs Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Held{x0, x1, x2, x3, x4, x5, x6} <> r, Nil{}) == dye(B.Held{x0, x1, x2, x3, x4, x5, x6} <> r, T.spread(kinds(B.Held{x0, x1, x2, x3, x4, x5, x6} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Lanes{+x0, +x1, +x2, +x3, +x4}, +r} c +vs Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Lanes{x0, x1, x2, x3, x4} <> r, Nil{}) == dye(B.Lanes{x0, x1, x2, x3, x4} <> r, T.spread(kinds(B.Lanes{x0, x1, x2, x3, x4} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Stock{+x0, +x1, +x2, +x3, +x4, +x5, +x6, +x7}, +r} c +vs Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Stock{x0, x1, x2, x3, x4, x5, x6, x7} <> r, Nil{}) == dye(B.Stock{x0, x1, x2, x3, x4, x5, x6, x7} <> r, T.spread(kinds(B.Stock{x0, x1, x2, x3, x4, x5, x6, x7} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Flips{+x0, +x1, +x2, +x3}, +r} c +vs Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Flips{x0, x1, x2, x3} <> r, Nil{}) == dye(B.Flips{x0, x1, x2, x3} <> r, T.spread(kinds(B.Flips{x0, x1, x2, x3} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Lift{+x0, +x1, +x2}, +r} c +vs Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Lift{x0, x1, x2} <> r, Nil{}) == dye(B.Lift{x0, x1, x2} <> r, T.spread(kinds(B.Lift{x0, x1, x2} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Tray{+x0, +x1, +x2, +x3, +x4, +x5}, +r} c +vs Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Tray{x0, x1, x2, x3, x4, x5} <> r, Nil{}) == dye(B.Tray{x0, x1, x2, x3, x4, x5} <> r, T.spread(kinds(B.Tray{x0, x1, x2, x3, x4, x5} <> r), T.paces(vs))) : +List<B.Cell>}, t)
    case Con{B.Still{}, +r} c +vs Con{w, ar} Nil{}:
      Empty.absurd({dye(B.Still{} <> r, Nil{}) == dye(B.Still{} <> r, T.spread(kinds(B.Still{} <> r), T.paces(vs))) : +List<B.Cell>}, t)

# ---- A whole tick under other clocks ----

def end_of(+m: B.Plant, p: B.Pour, clock: Nat, fault: Bool) -> B.Live:
  B.after(m, B.close(p, clock, fault))

def end_two(+m: B.Plant, +levels: +List<Nat>, +coal: Nat, +sand: Nat, w: B.Work, +w2: B.Work, +now: Nat, +fault: Bool, +ks: +List<Bool>, +c: +List<Bool>,
  +vs: +List<U32>, +as: +List<U32>, +bs: +List<U32>, +f: T.Flags(c, vs), +r: RanIn(ks, w, w2, as, bs, T.spread(ks, vs)),
  +e: {T.clocks_in(Law.dial(end_of(m, B.Pour{levels, coal, sand, w}, now, fault))) == T.paces(T.marks(c)) : +List<U32>}) ->
    {end_of(m, B.Pour{levels, coal, sand, w2}, now, fault) == paint(T.paces(vs), end_of(m, B.Pour{levels, coal, sand, w}, now, fault)) : B.Live}:
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      +w1 = {B.Work{cells, done, todo, sold, wrong, lost} : B.Work}
      +R1 = {T.first({w2 == dyed(w1, bs) : B.Work}, M.Both({dye(cells, as) == cells : +List<B.Cell>}, M.Both(T.Ties(ks, as, bs, T.spread(ks, vs)), M.Yes(T.same_bits(kinds(cells), ks)))), r) : {w2 == dyed(w1, bs) : B.Work}}
      +q2 = {T.second({w2 == dyed(w1, bs) : B.Work}, M.Both({dye(cells, as) == cells : +List<B.Cell>}, M.Both(T.Ties(ks, as, bs, T.spread(ks, vs)), M.Yes(T.same_bits(kinds(cells), ks)))), r) :
        M.Both({dye(cells, as) == cells : +List<B.Cell>}, M.Both(T.Ties(ks, as, bs, T.spread(ks, vs)), M.Yes(T.same_bits(kinds(cells), ks))))}
      +inv = {T.first({dye(cells, as) == cells : +List<B.Cell>}, M.Both(T.Ties(ks, as, bs, T.spread(ks, vs)), M.Yes(T.same_bits(kinds(cells), ks))), q2) : {dye(cells, as) == cells : +List<B.Cell>}}
      +q3 = {T.second({dye(cells, as) == cells : +List<B.Cell>}, M.Both(T.Ties(ks, as, bs, T.spread(ks, vs)), M.Yes(T.same_bits(kinds(cells), ks))), q2) : M.Both(T.Ties(ks, as, bs, T.spread(ks, vs)), M.Yes(T.same_bits(kinds(cells), ks)))}
      +k = {T.bits_sound(kinds(cells), ks, T.second(T.Ties(ks, as, bs, T.spread(ks, vs)), M.Yes(T.same_bits(kinds(cells), ks)), q3)) : {kinds(cells) == ks : +List<Bool>}}
      +t = {(%Equal.sym(+List<Bool>, kinds(cells), ks, k) : T.Ties(_, as, bs, T.spread(_, vs))
        T.first(T.Ties(ks, as, bs, T.spread(ks, vs)), M.Yes(T.same_bits(kinds(cells), ks)), q3)) : T.Ties(kinds(cells), as, bs, T.spread(kinds(cells), vs))}
      +rest = {List.reverse.go(&2, Nat, done, todo) : +List<Nat>}
      %Equal.sym(B.Work, w2, dyed(w1, bs), R1) :
        {end_of(m, B.Pour{levels, coal, sand, _}, now, fault) == paint(T.paces(vs), end_of(m, B.Pour{levels, coal, sand, w1}, now, fault)) : B.Live}
      Equal.cong(+List<B.Cell>, B.Live, y => B.Live{m, B.State{y, rest, levels, now, True{}, fault || (lost || wrong)}}, dye(cells, bs), dye(cells, T.spread(kinds(cells), T.paces(vs))),
        coat_end(cells, c, vs, as, bs, f, e, inv, t))

def ran_two(+m: B.Plant, +parts: +List<B.Part>, +t: B.Tick, p: B.Pour, +now: Nat, +fault: Bool, +ks: +List<Bool>, +c: +List<Bool>, +vs: +List<U32>, +as: +List<U32>,
  +tt: T.Ties(ks, as, T.spread(ks, vs), T.spread(ks, vs)), +f: T.Flags(c, vs), inv: {pour_dyed(p, as) == p : B.Pour}, +ok: M.Yes(clean(fuel_of(parts), parts, t, ks, B.work_of(p))),
  +e: {T.clocks_in(Law.dial(end_of(m, B.ran(parts, t, p), now, fault))) == T.paces(T.marks(c)) : +List<U32>}) ->
    {end_of(m, B.ran(parts, t, pour_dyed(p, T.spread(ks, vs))), now, fault) == paint(T.paces(vs), end_of(m, B.ran(parts, t, p), now, fault)) : B.Live}:
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      +bs = {T.spread(ks, vs) : +List<U32>}
      end_two(m, levels, coal, sand, B.run(fuel_of(parts), parts, t, w), B.run(fuel_of(parts), parts, t, dyed(w, bs)), now, fault, ks, c, vs,
        hued(fuel_of(parts), parts, t, w, as), hued(fuel_of(parts), parts, t, w, bs), f,
        run_two(fuel_of(parts), parts, t, ks, w, as, bs, bs, Equal.trans(+List<B.Cell>, dye(B.cells_of(w), as), B.cells_of(dyed(w, as)), B.cells_of(w), cells_dyed(w, as),
          Equal.cong(B.Pour, +List<B.Cell>, y => B.cells_of(B.work_of(y)), B.Pour{levels, coal, sand, dyed(w, as)}, B.Pour{levels, coal, sand, w}, inv)), tt, ok), e)

def pour_twice(+feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +cells: +List<B.Cell>, +order: +List<Nat>, +us: +List<U32>, +vs: +List<U32>) ->
    {B.pour(feeds, parts, t, levels, start_pour(coat(vs, cells), order)) == pour_dyed(B.pour(feeds, parts, t, levels, start_pour(coat(us, cells), order)), T.spread(kinds(cells), vs)) : B.Pour}:
  +bs = {T.spread(kinds(cells), vs) : +List<U32>}
  %pour_dye(feeds, parts, t, levels, start_pour(coat(us, cells), order), bs) : {B.pour(feeds, parts, t, levels, start_pour(coat(vs, cells), order)) == _ : B.Pour}
  Equal.cong(+List<B.Cell>, B.Pour, y => B.pour(feeds, parts, t, levels, start_pour(y, order)), coat(vs, cells), dye(coat(us, cells), bs), Equal.sym(+List<B.Cell>, dye(coat(us, cells), bs), coat(vs, cells), coat_twice(cells, us, vs)))

law blocks_swap:
  for +x: B.Live
  for +c: +List<Bool>
  for +vs: +List<U32>
  for +f: T.Flags(c, vs)
  for +t: M.Yes(in_line(paint(T.marks(c), x)))
  for +e: {T.clocks_in(Law.dial(B.step(paint(T.marks(c), x)))) == T.paces(T.marks(c)) : +List<U32>}
  {B.step(paint(vs, x)) == paint(T.paces(vs), B.step(paint(T.marks(c), x))) : B.Live}

def blocks_swap(x, c, vs, f, t, e):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      +ks = {kinds(cells) : +List<Bool>}
      +as = {T.spread(ks, T.marks(c)) : +List<U32>}
      +bs = {T.spread(ks, vs) : +List<U32>}
      +now = {B.later(clock) : Nat}
      +tk = {B.tick_of(now, warm) : B.Tick}
      +m = {B.Plant{parts, feeds} : B.Plant}
      +p = {B.pour(feeds, parts, tk, levels, start_pour(coat(T.marks(c), cells), order)) : B.Pour}
      %Equal.sym(B.Pour, B.pour(feeds, parts, tk, levels, start_pour(coat(vs, cells), order)), pour_dyed(p, bs), pour_twice(feeds, parts, tk, levels, cells, order, T.marks(c), vs)) :
        {end_of(m, B.ran(parts, tk, _), now, fault) == paint(T.paces(vs), end_of(m, B.ran(parts, tk, p), now, fault)) : B.Live}
      ran_two(m, parts, tk, p, now, fault, ks, c, vs, as, T.ties_start(ks, c, vs, f), f,
        Equal.sym(B.Pour, p, pour_dyed(p, as), pour_twice(feeds, parts, tk, levels, cells, order, T.marks(c), T.marks(c))),
        (%kinds_dye(cells, as) : M.Yes(clean(fuel_of(parts), parts, tk, _, B.work_of(p)))
         t), e)

law blocks_read:
  for +y: B.Live
  for +vs: +List<U32>
  for +e: {T.size_of_words(vs) == T.size_of_words(T.clocks_in(Law.dial(y))) : Nat}
  {Law.dial(paint(vs, y)) == T.Dial{T.fault_in(Law.dial(y)), vs} : T.Dial}

def blocks_read(y, vs, e):
  match y:
    case B.Live{m, B.State{+cells, order, levels, clock, warm, +fault}}:
      Equal.cong(+List<U32>, T.Dial, x => T.Dial{fault, x}, Law.clocks(coat(vs, cells)), vs, coat_read(cells, vs, e))

law blocks_again:
  for +y: B.Live
  for +us: +List<U32>
  for +vs: +List<U32>
  for +e: {T.size_of_words(us) == T.size_of_words(vs) : Nat}
  {paint(vs, paint(us, y)) == paint(vs, y) : B.Live}

def blocks_again(y, us, vs, e):
  match y:
    case B.Live{+m, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      Equal.cong(+List<B.Cell>, B.Live, x => B.Live{m, B.State{x, order, levels, clock, warm, fault}}, coat(vs, coat(us, cells)), coat(vs, cells),
        (%Equal.sym(+List<Bool>, kinds(coat(us, cells)), kinds(cells), kinds_dye(cells, T.spread(kinds(cells), us))) : {dye(coat(us, cells), T.spread(_, vs)) == coat(vs, cells) : +List<B.Cell>}
         coat_twice(cells, us, vs)))

law blocks_whole:
  for +y: B.Live
  {paint(T.clocks_in(Law.dial(y)), y) == y : B.Live}

def blocks_whole(y):
  match y:
    case B.Live{+m, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      Equal.cong(+List<B.Cell>, B.Live, x => B.Live{m, B.State{x, order, levels, clock, warm, fault}}, coat(Law.clocks(cells), cells), cells, coat_whole(cells))

# ---- The condition for one start ----

# After w ticks from x the print is in a state of the cover c, and the check of
# Timing.covered says yes: from each state of c, one craft on time and one late
# craft are full work of every smelter and lead back into c.
def quick(+x: B.Live, +w: Nat, +c: T.Cover<B.Live>) -> Bool:
  T.covered(~B.Live, ~B.step, ~Law.dial, ~paint, ~in_line, ~B.same_live, c, C.run(~B.Live, ~B.step, w, x))

# Only a bounded number of smelter-ticks is ever lost.
law quick_tireless:
  for +x: B.Live
  for +w: Nat
  for +c: T.Cover<B.Live>
  for +ok: M.Yes(quick(x, w, c))
  T.tireless(~B.Live, ~B.step, ~Law.dial, x, T.smelters_of(B.Live, c))

def quick_tireless(x, w, c, ok):
  T.tireless_later(~B.Live, ~B.step, ~Law.dial, w, x, T.smelters_of(B.Live, c),
    T.cover_tireless(~B.Live, ~B.step, ~Law.dial, ~paint, ~in_line, ~B.same_live, ~blocks_swap, ~blocks_read, ~blocks_again, ~blocks_whole, ~B.live_sound,
      c, C.run(~B.Live, ~B.step, w, x), ok))

law quick_busy:
  for +x: B.Live
  for +q: Rate.Request
  for +n: Nat
  for +w: Nat
  for +c: T.Cover<B.Live>
  for +reach: M.Yes(T.within_reach(q, T.smelters_of(B.Live, c), n))
  for +ok: M.Yes(quick(x, w, c))
  Law.busy(x, q, n)

def quick_busy(x, q, n, w, c, reach, ok):
  T.tireless_busy(~B.Live, ~B.step, ~Law.dial, x, q, T.smelters_of(B.Live, c), n, reach, quick_tireless(x, w, c, ok))

# ---- The Nominal half ----

# The state after i ticks from x is back after p + 1 more.
def back(+x: B.Live, +i: Nat, +p: Nat) -> Bool:
  B.same_live(Rep.run(~B.Live, ~B.step, i, x), Rep.run(~B.Live, ~B.step, Nat.add(i, 1n+p), x))

def returns(+x: B.Live, +i: Nat, +p: Nat, +ok: M.Yes(back(x, i, p))) -> Rep.repeat_at(~B.Live, ~B.step, x, i, 1n+p):
  B.live_sound(Rep.run(~B.Live, ~B.step, i, x), Rep.run(~B.Live, ~B.step, Nat.add(i, 1n+p), x), ok)

# What the loop makes and takes.
def round(+x: B.Live, +i: Nat, +p: Nat) -> Service.Tally<B.Live>:
  Service.lap(~B.Live, ~B.beat, 1n+p, Service.head(~B.Live, ~B.beat, i, x))

def rich(+x: B.Live, +r: Rate.Rate, +n: Nat, +i: Nat, +p: Nat) -> Bool:
  Service.enough(Rate.num(r), Rate.den(r), n, 1n+p, Service.silicon_of(B.Live, round(x, i, p)))

def frugal(+x: B.Live, +c: Rate.Rate, +s: Rate.Rate, +n: Nat, +i: Nat, +p: Nat) -> Bool:
  Service.within(Rate.num(c), Rate.den(c), n, 1n+p, Service.coal_of(B.Live, round(x, i, p))) &&
    Service.within(Rate.num(s), Rate.den(s), n, 1n+p, Service.sand_of(B.Live, round(x, i, p)))

# The loop makes the silicon that q asks for.
def delivering(+x: B.Live, +q: Rate.Request, +n: Nat, +i: Nat, +p: Nat) -> Bool:
  back(x, i, p) && rich(x, Rate.per_tick(T.wanted_of(q)), n, i, p)

law delivering_delivers:
  for +x: B.Live
  for +q: Rate.Request
  for +n: Nat
  for +i: Nat
  for +p: Nat
  for +ok: M.Yes(delivering(x, q, n, i, p))
  Law.delivers(x, q, n)

def delivering_delivers(x, q, n, i, p, ok):
  +r = {Rate.per_tick(T.wanted_of(q)) : Rate.Rate}
  Service.does_deliver(~B.Live, ~B.step, ~B.silicon, r, n, x, i, p, returns(x, i, p, M.left(back(x, i, p), rich(x, r, n, i, p), ok)),
    Service.silicon_of(B.Live, Service.head(~B.Live, ~B.beat, i, x)), Service.silicon_of(B.Live, round(x, i, p)),
    u => Service.silicon_ok(~B.Live, ~B.step, ~B.silicon, ~B.coal, ~B.sand, ~B.beat, ~B.beats, i, 1n+p, x), M.right(back(x, i, p), rich(x, r, n, i, p), ok))

# The loop makes less than q asks for.
def starving(+x: B.Live, +q: Rate.Request, +n: Nat, +i: Nat, +p: Nat) -> Bool:
  back(x, i, p) && Bool.not(rich(x, Rate.per_tick(T.wanted_of(q)), n, i, p))

law starving_stops:
  for +x: B.Live
  for +q: Rate.Request
  for +n: Nat
  for +i: Nat
  for +p: Nat
  for +ok: M.Yes(starving(x, q, n, i, p))
  Law.delivers(x, q, n) -> Empty

def starving_stops(x, q, n, i, p, ok):
  +r = {Rate.per_tick(T.wanted_of(q)) : Rate.Rate}
  +b = {rich(x, r, n, i, p) : Bool}
  claim => Service.not_deliver(~B.Live, ~B.step, ~B.silicon, r, n, x, i, 1n+p, returns(x, i, p, M.left(back(x, i, p), Bool.not(b), ok)),
    Service.silicon_of(B.Live, Service.head(~B.Live, ~B.beat, i, x)), Service.silicon_of(B.Live, round(x, i, p)),
    Service.silicon_ok(~B.Live, ~B.step, ~B.silicon, ~B.coal, ~B.sand, ~B.beat, ~B.beats, i, 1n+p, x), T.no_of(b, M.right(back(x, i, p), Bool.not(b), ok)), claim)

# The loop also keeps to q's budgets of coal and sand.
def serving(+x: B.Live, q: Rate.Request, +n: Nat, +i: Nat, +p: Nat) -> Bool:
  match q:
    case Rate.Request{+w, +c, +s}:
      delivering(x, Rate.Request{w, c, s}, n, i, p) && frugal(x, Rate.per_tick(c), Rate.per_tick(s), n, i, p)

law serving_serves:
  for +x: B.Live
  for +q: Rate.Request
  for +n: Nat
  for +i: Nat
  for +p: Nat
  for +ok: M.Yes(serving(x, q, n, i, p))
  Law.serves(x, q, n)

def serving_serves(x, q, n, i, p, ok):
  match q:
    case Rate.Request{+w, +c, +s}:
      +cr = {Rate.per_tick(c) : Rate.Rate}
      +sr = {Rate.per_tick(s) : Rate.Rate}
      +a = {delivering(x, Rate.Request{w, c, s}, n, i, p) : Bool}
      +b = {frugal(x, cr, sr, n, i, p) : Bool}
      +fr = {M.right(a, b, ok) : M.Yes(b)}
      +c1 = {Service.within(Rate.num(cr), Rate.den(cr), n, 1n+p, Service.coal_of(B.Live, round(x, i, p))) : Bool}
      +s1 = {Service.within(Rate.num(sr), Rate.den(sr), n, 1n+p, Service.sand_of(B.Live, round(x, i, p))) : Bool}
      +e = {returns(x, i, p, M.left(back(x, i, p), rich(x, Rate.per_tick(w), n, i, p), M.left(a, b, ok))) : Rep.repeat_at(~B.Live, ~B.step, x, i, 1n+p)}
      (delivering_delivers(x, Rate.Request{w, c, s}, n, i, p, M.left(a, b, ok)),
        (Service.does_draw(~B.Live, ~B.step, ~B.coal, cr, n, x, i, p, e, Service.coal_of(B.Live, Service.head(~B.Live, ~B.beat, i, x)), Service.coal_of(B.Live, round(x, i, p)),
          u => Service.coal_ok(~B.Live, ~B.step, ~B.silicon, ~B.coal, ~B.sand, ~B.beat, ~B.beats, i, 1n+p, x), M.left(c1, s1, fr)),
         Service.does_draw(~B.Live, ~B.step, ~B.sand, sr, n, x, i, p, e, Service.sand_of(B.Live, Service.head(~B.Live, ~B.beat, i, x)), Service.sand_of(B.Live, round(x, i, p)),
          u => Service.sand_ok(~B.Live, ~B.step, ~B.silicon, ~B.coal, ~B.sand, ~B.beat, ~B.beats, i, 1n+p, x), M.right(c1, s1, fr))))

# ---- One print, one luck ----

# ---- The Float half from a loop ----

def shift(x: B.Live) -> Service.Tally<B.Live>:
  T.shift_on(~B.Live, ~B.step, ~Law.dial, x)

def shifts(x: B.Live) -> {shift(x) == Service.Tally{T.work_on(~B.Live, ~B.step, ~Law.dial, x), T.nought(~B.Live, x), T.nought(~B.Live, x), B.step(x)} : Service.Tally<B.Live>}:
  {==}

def labour_of(q: Rate.Request) -> Rate.Rate:
  Rate.per_tick(T.labour(T.wanted_of(q)))

def shift_round(+x: B.Live, +i: Nat, +p: Nat) -> Service.Tally<B.Live>:
  Service.lap(~B.Live, ~shift, 1n+p, Service.head(~B.Live, ~shift, i, x))

def hard(+x: B.Live, +r: Rate.Rate, +n: Nat, +i: Nat, +p: Nat) -> Bool:
  Service.enough(Rate.num(r), Rate.den(r), n, 1n+p, Service.silicon_of(B.Live, shift_round(x, i, p)))

# After i ticks from x the state comes back every p + 1 ticks, and in that loop the
# smelters do the labour of q. They may wait, so this also settles a request of
# less than the full rate. Under Float a loop is millions of ticks long.
def labouring(+x: B.Live, +q: Rate.Request, +n: Nat, +i: Nat, +p: Nat) -> Bool:
  back(x, i, p) && hard(x, labour_of(q), n, i, p)

law labouring_busy:
  for +x: B.Live
  for +q: Rate.Request
  for +n: Nat
  for +i: Nat
  for +p: Nat
  for +ok: M.Yes(labouring(x, q, n, i, p))
  Law.busy(x, q, n)

def labouring_busy(x, q, n, i, p, ok):
  +r = {labour_of(q) : Rate.Rate}
  Service.does_deliver(~B.Live, ~B.step, ~(y => T.work_on(~B.Live, ~B.step, ~Law.dial, y)), r, n, x, i, p, returns(x, i, p, M.left(back(x, i, p), hard(x, r, n, i, p), ok)),
    Service.silicon_of(B.Live, Service.head(~B.Live, ~shift, i, x)), Service.silicon_of(B.Live, shift_round(x, i, p)),
    u => Service.silicon_ok(~B.Live, ~B.step, ~(y => T.work_on(~B.Live, ~B.step, ~Law.dial, y)), ~(y => T.nought(~B.Live, y)), ~(y => T.nought(~B.Live, y)), ~shift, ~shifts, i, 1n+p, x),
    M.right(back(x, i, p), hard(x, r, n, i, p), ok))

# What a run shows about one luck, found by a program nobody has to trust: the
# Nominal run repeats after i ticks with period p + 1, and c is a cover of the
# Float run from tick w on. Or, where smelters wait, the Float run repeats after
# j ticks with period r + 1.
type Proof is Data:
  Proof{i: Nat, p: Nat, w: Nat, c: T.Cover<B.Live>}
  Loops{i: Nat, p: Nat, j: Nat, r: Nat}

# held: with the budgets of coal and sand, as Law.runs asks; without them, as
# Law.keeps asks.
def making(held: Bool, +x: B.Live, +q: Rate.Request, +n: Nat, +i: Nat, +p: Nat) -> Bool:
  match held:
    case True{}:
      serving(x, q, n, i, p)
    case False{}:
      delivering(x, q, n, i, p)

def Makes(held: Bool, +x: B.Live, +q: Rate.Request, +n: Nat) -> Type:
  match held:
    case True{}:
      Law.serves(x, q, n)
    case False{}:
      Law.delivers(x, q, n)

def making_makes(held: Bool, +x: B.Live, +q: Rate.Request, +n: Nat, +i: Nat, +p: Nat, +ok: M.Yes(making(held, x, q, n, i, p))) -> Makes(held, x, q, n):
  match held:
    case True{}:
      serving_serves(x, q, n, i, p, ok)
    case False{}:
      delivering_delivers(x, q, n, i, p, ok)

def proves(+held: Bool, +o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, f: Proof) -> Bool:
  match f:
    case Proof{i, p, w, +c}:
      making(held, Law.start(o, B.Job{d, M.Nominal{}, l}), q, n, i, p) && (T.within_reach(q, T.smelters_of(B.Live, c), n) && quick(Law.start(o, B.Job{d, M.Float{}, l}), w, c))
    case Loops{i, p, j, r}:
      making(held, Law.start(o, B.Job{d, M.Nominal{}, l}), q, n, i, p) && labouring(Law.start(o, B.Job{d, M.Float{}, l}), q, n, j, r)

def Fine(+held: Bool, +o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck) -> Type:
  Makes(held, Law.start(o, B.Job{d, M.Nominal{}, l}), q, n) & Law.busy(Law.start(o, B.Job{d, M.Float{}, l}), q, n)

law proves_fine:
  for +held: Bool
  for +o: Law.Order
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +l: B.Luck
  for f: Proof
  for +ok: M.Yes(proves(held, o, q, d, n, l, f))
  Fine(held, o, q, d, n, l)

def proves_fine(held, o, q, d, n, l, f, ok):
  match f:
    case Proof{+i, +p, +w, +c}:
      +a = {making(held, Law.start(o, B.Job{d, M.Nominal{}, l}), q, n, i, p) : Bool}
      +b = {T.within_reach(q, T.smelters_of(B.Live, c), n) : Bool}
      +e = {quick(Law.start(o, B.Job{d, M.Float{}, l}), w, c) : Bool}
      +ok2 = {M.right(a, b && e, ok) : M.Yes(b && e)}
      (making_makes(held, Law.start(o, B.Job{d, M.Nominal{}, l}), q, n, i, p, M.left(a, b && e, ok)),
        quick_busy(Law.start(o, B.Job{d, M.Float{}, l}), q, n, w, c, M.left(b, e, ok2), M.right(b, e, ok2)))
    case Loops{+i, +p, +j, +r}:
      +a = {making(held, Law.start(o, B.Job{d, M.Nominal{}, l}), q, n, i, p) : Bool}
      +b = {labouring(Law.start(o, B.Job{d, M.Float{}, l}), q, n, j, r) : Bool}
      (making_makes(held, Law.start(o, B.Job{d, M.Nominal{}, l}), q, n, i, p, M.left(a, b, ok)),
        labouring_busy(Law.start(o, B.Job{d, M.Float{}, l}), q, n, j, r, M.right(a, b, ok)))

# ---- Every luck comes down to a finite list ----

def least(a: Nat, b: Nat) -> Nat:
  match a b:
    case 0n b:
      0n
    case 1n+a 0n:
      0n
    case 1n+a 1n+b:
      1n+least(a, b)

def least_le(a: Nat, b: Nat) -> {Nat.is_le(least(a, b), b) == True{} : Bool}:
  match a b:
    case 0n +b:
      A.zero_le(b)
    case 1n+a 0n:
      {==}
    case 1n+a 1n+b:
      least_le(a, b)

def len_ways(ws: +List<B.Way>) -> Nat:
  match ws:
    case Nil{}:
      0n
    case Con{w, r}:
      1n+len_ways(r)

def head_nat(xs: +List<Nat>) -> Nat:
  P.head0(xs)

# The same order from a code of exactly n numbers, the i-th below n - i.
def norm.go(n: Nat, codes: +List<Nat>) -> +List<Nat>:
  match n codes:
    case 0n codes:
      Nil{}
    case 1n++p Nil{}:
      0n <> norm.go(p, Nil{})
    case 1n++p Con{c, cs}:
      least(c, p) <> norm.go(p, cs)

def norm(codes: +List<Nat>, n: Nat) -> +List<Nat>:
  norm.go(n, codes)

def nth_least(ws: +List<B.Way>, +h: B.Way, c: Nat) -> {B.nth(h <> ws, least(c, len_ways(ws))) == B.nth(h <> ws, c) : Maybe<&2, B.Way>}:
  match ws c:
    case Nil{} c:
      {==}
    case Con{+x, r} 0n:
      {==}
    case Con{+x, r} 1n+c:
      nth_least(r, x, c)

def drop_least(ws: +List<B.Way>, +h: B.Way, c: Nat) -> {B.drop(h <> ws, least(c, len_ways(ws))) == B.drop(h <> ws, c) : +List<B.Way>}:
  match ws c:
    case Nil{} c:
      {==}
    case Con{+x, r} 0n:
      {==}
    case Con{+x, +r} 1n++c:
      Equal.cong(+List<B.Way>, +List<B.Way>, y => h <> y, B.drop(x <> r, least(c, len_ways(r))), B.drop(x <> r, c), drop_least(r, x, c))

def len_drop(ws: +List<B.Way>, +h: B.Way, c: Nat) -> {len_ways(B.drop(h <> ws, c)) == len_ways(ws) : Nat}:
  match ws c:
    case Nil{} c:
      {==}
    case Con{+x, r} 0n:
      {==}
    case Con{+x, +r} 1n++c:
      Equal.cong(Nat, Nat, y => 1n+y, len_ways(B.drop(x <> r, c)), len_ways(r), len_drop(r, x, c))

def permute_nil(codes: +List<Nat>) -> {Nil{} == B.permute(codes, Nil{}) : +List<B.Way>}:
  match codes:
    case Nil{}:
      {==}
    case Con{c, cs}:
      permute_nil(cs)

def norm_nil(ws: +List<B.Way>) -> {B.permute(norm(Nil{}, len_ways(ws)), ws) == ws : +List<B.Way>}:
  match ws:
    case Nil{}:
      {==}
    case Con{+h, Nil{}}:
      {==}
    case Con{+h, Con{+x, +r}}:
      Equal.cong(+List<B.Way>, +List<B.Way>, y => h <> y, B.permute(norm(Nil{}, len_ways(x <> r)), x <> r), x <> r, norm_nil(x <> r))

def norm_same(n: Nat, codes: +List<Nat>, ws: +List<B.Way>, +e: {len_ways(ws) == n : Nat}) -> {B.permute(norm(codes, n), ws) == B.permute(codes, ws) : +List<B.Way>}:
  match n codes ws:
    case 0n +codes Nil{}:
      permute_nil(codes)
    case 0n +codes Con{+h, +r}:
      Empty.absurd({B.permute(norm(codes, 0n), h <> r) == B.permute(codes, h <> r) : +List<B.Way>}, T.succ_zero(len_ways(r), e))
    case 1n++p codes Nil{}:
      Empty.absurd({B.permute(norm(codes, 1n+p), Nil{}) == B.permute(codes, Nil{}) : +List<B.Way>}, T.succ_zero(p, Equal.sym(Nat, 0n, 1n+p, e)))
    case 1n++p Nil{} Con{+h, +r}:
      %e : {B.permute(norm(Nil{}, _), h <> r) == h <> r : +List<B.Way>}
      norm_nil(h <> r)
    case 1n++p Con{+c, +cs} Con{+h, +r}:
      +q = {Equal.cong(Nat, Nat, y => T.less_one(y), len_ways(h <> r), 1n+p, e) : {len_ways(r) == p : Nat}}
      %q : {B.cons_way(B.nth(h <> r, least(c, _)), B.permute(norm(cs, _), B.drop(h <> r, least(c, _)))) == B.cons_way(B.nth(h <> r, c), B.permute(cs, B.drop(h <> r, c))) : +List<B.Way>}
      %Equal.sym(Maybe<&2, B.Way>, B.nth(h <> r, least(c, len_ways(r))), B.nth(h <> r, c), nth_least(r, h, c)) :
        {B.cons_way(_, B.permute(norm(cs, len_ways(r)), B.drop(h <> r, least(c, len_ways(r))))) == B.cons_way(B.nth(h <> r, c), B.permute(cs, B.drop(h <> r, c))) : +List<B.Way>}
      %Equal.sym(+List<B.Way>, B.drop(h <> r, least(c, len_ways(r))), B.drop(h <> r, c), drop_least(r, h, c)) :
        {B.cons_way(B.nth(h <> r, c), B.permute(norm(cs, len_ways(r)), _)) == B.cons_way(B.nth(h <> r, c), B.permute(cs, B.drop(h <> r, c))) : +List<B.Way>}
      %Equal.sym(Nat, len_ways(r), p, q) : {B.cons_way(B.nth(h <> r, c), B.permute(norm(cs, _), B.drop(h <> r, c))) == B.cons_way(B.nth(h <> r, c), B.permute(cs, B.drop(h <> r, c))) : +List<B.Way>}
      Equal.cong(+List<B.Way>, +List<B.Way>, y => B.cons_way(B.nth(h <> r, c), y), B.permute(norm(cs, p), B.drop(h <> r, c)), B.permute(cs, B.drop(h <> r, c)),
        norm_same(p, cs, B.drop(h <> r, c), Equal.trans(Nat, len_ways(B.drop(h <> r, c)), len_ways(r), p, len_drop(r, h, c), q)))

def each_head(+c: Nat, rows: +List<B.Row>, tail: +List<B.Row>) -> +List<B.Row>:
  match rows:
    case Nil{}:
      tail
    case Con{B.Row{xs}, r}:
      B.Row{c <> xs} <> each_head(c, r, tail)

# Every row with one of the numbers 0 to c in front.
def under(c: Nat, +rows: +List<B.Row>) -> +List<B.Row>:
  match c:
    case 0n:
      each_head(0n, rows, Nil{})
    case 1n++k:
      each_head(1n+k, rows, under(k, rows))

# A code for every order of n things.
def codes_of(n: Nat) -> +List<B.Row>:
  match n:
    case 0n:
      [B.Row{Nil{}}]
    case 1n++p:
      under(p, codes_of(p))

# Every n numbers from 0 to m.
def words_of(n: Nat, +m: Nat) -> +List<B.Row>:
  match n:
    case 0n:
      [B.Row{Nil{}}]
    case 1n+p:
      under(m, words_of(p, m))

def row_of(r: B.Row) -> +List<Nat>:
  match r:
    case B.Row{xs}:
      xs

def in_each(+c: Nat, +xs: +List<Nat>, rows: +List<B.Row>, +tail: +List<B.Row>, h: T.In(B.Row, B.Row{xs}, rows)) -> T.In(B.Row, B.Row{c <> xs}, each_head(c, rows, tail)):
  match rows:
    case Nil{}:
      Empty.absurd(T.In(B.Row, B.Row{c <> xs}, tail), h)
    case Con{B.Row{+ys}, +r}:
      (b, g) = h
      match b:
        case True{}:
          (True{}, Equal.cong(B.Row, B.Row, y => B.Row{c <> row_of(y)}, B.Row{xs}, B.Row{ys}, g))
        case False{}:
          (False{}, in_each(c, xs, r, tail, g))

def in_tail(+c: Nat, +z: B.Row, rows: +List<B.Row>, +tail: +List<B.Row>, h: T.In(B.Row, z, tail)) -> T.In(B.Row, z, each_head(c, rows, tail)):
  match rows:
    case Nil{}:
      h
    case Con{B.Row{ys}, r}:
      (False{}, in_tail(c, z, r, tail, h))

def in_under_or(b: Bool, +k: Nat, +c: Nat, +xs: +List<Nat>, +rows: +List<B.Row>, +h: T.In(B.Row, B.Row{xs}, rows), +e: {Nat.is_le(c, 1n+k) == True{} : Bool}, +g: {Nat.is_le(c, k) == b : Bool},
  rec: @+g:{Nat.is_le(c, k) == True{} : Bool} -> T.In(B.Row, B.Row{c <> xs}, under(k, rows))) -> T.In(B.Row, B.Row{c <> xs}, under(1n+k, rows)):
  match b:
    case True{}:
      in_tail(1n+k, B.Row{c <> xs}, rows, under(k, rows), rec(g))
    case False{}:
      %Equal.sym(Nat, c, 1n+k, A.le_antisym(c, 1n+k, e, A.succ_le_of_lt(k, c, A.lt_of_le_false(c, k, g)))) : T.In(B.Row, B.Row{_ <> xs}, under(1n+k, rows))
      in_each(1n+k, xs, rows, under(k, rows), h)

def in_under_at(m: Nat, +c: Nat, +xs: +List<Nat>, +rows: +List<B.Row>, +h: T.In(B.Row, B.Row{xs}, rows), +e: {Nat.is_le(c, m) == True{} : Bool}) -> T.In(B.Row, B.Row{c <> xs}, under(m, rows)):
  match m:
    case 0n:
      %Equal.sym(Nat, c, 0n, A.le_zero(c, e)) : T.In(B.Row, B.Row{_ <> xs}, each_head(0n, rows, Nil{}))
      in_each(0n, xs, rows, Nil{}, h)
    case 1n++k:
      in_under_or(Nat.is_le(c, k), k, c, xs, rows, h, e, {==}, +g => in_under_at(k, c, xs, rows, h, g))

def in_under(c: Nat, +m: Nat, +xs: +List<Nat>, +rows: +List<B.Row>, +h: T.In(B.Row, B.Row{xs}, rows), +e: {Nat.is_le(c, m) == True{} : Bool}) -> T.In(B.Row, B.Row{c <> xs}, under(m, rows)):
  in_under_at(m, c, xs, rows, h, e)

def tile_part(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +tm: M.Timing, +ws: +List<B.Way>) -> B.Part:
  B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, tm, places, k, B.bool_at(on, k), ws)

def tile_cell(+t: B.Tile, +ws: +List<B.Way>, +us: +List<Nat>) -> B.Cell:
  B.fresh(B.block_of(t), B.rot_of(t), ws, us)

# ---- Counters: only their ranks matter ----

def Has(+u: Nat, all: +List<B.Partner>) -> Data:
  match all:
    case Nil{}:
      Empty
    case Con{B.Partner{to, dir, used}, r}:
      T.OneOf({used == u : Nat}, Has(u, r))

def Within(ps: +List<B.Partner>, +all: +List<B.Partner>) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{B.Partner{to, dir, used}, r}:
      M.Both(Has(used, all), Within(r, all))

def within_more(ps: +List<B.Partner>, +x: B.Partner, +all: +List<B.Partner>, h: Within(ps, all)) -> Within(ps, x <> all):
  match ps x:
    case Nil{} x:
      Unit{}
    case Con{B.Partner{to, dir, used}, r} B.Partner{+to2, +dir2, +used2}:
      (a, b) = h
      ((False{}, a), within_more(r, B.Partner{to2, dir2, used2}, all, b))

def within_all(all: +List<B.Partner>) -> Within(all, all):
  match all:
    case Nil{}:
      Unit{}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      ((True{}, {==}), within_more(r, B.Partner{to, dir, used}, r, within_all(r)))

def ones_le(b: Bool, c: Bool, h: @+e:M.Yes(b) -> M.Yes(c)) -> {Nat.is_le(M.ones(b), M.ones(c)) == True{} : Bool}:
  match b c:
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd({Nat.is_le(1n, 0n) == True{} : Bool}, M.clash(h({==})))

def below_le(all: +List<B.Partner>, +u: Nat, +v: Nat, +e: {Nat.is_le(u, v) == True{} : Bool}) -> {Nat.is_le(B.below(all, u), B.below(all, v)) == True{} : Bool}:
  match all:
    case Nil{}:
      {==}
    case Con{B.Partner{to, dir, +x}, +r}:
      A.add_le_add(M.ones(Nat.is_lt(x, u)), M.ones(Nat.is_lt(x, v)), B.below(r, u), B.below(r, v),
        ones_le(Nat.is_lt(x, u), Nat.is_lt(x, v), +a => A.lt_le_trans(x, u, v, a, e)), below_le(r, u, v, e))

def below_lt(all: +List<B.Partner>, +w: Nat, +u: Nat, h: Has(w, all), +e: {Nat.is_lt(w, u) == True{} : Bool}) -> {Nat.is_lt(B.below(all, w), B.below(all, u)) == True{} : Bool}:
  match all:
    case Nil{}:
      Empty.absurd({Nat.is_lt(0n, 0n) == True{} : Bool}, h)
    case Con{B.Partner{to, dir, +x}, +r}:
      (b, g) = h
      match b:
        case True{}:
          %Equal.sym(Nat, x, w, g) : {Nat.is_lt(Nat.add(M.ones(Nat.is_lt(_, w)), B.below(r, w)), Nat.add(M.ones(Nat.is_lt(_, u)), B.below(r, u))) == True{} : Bool}
          %Equal.sym(Bool, Nat.is_lt(w, w), False{}, A.lt_irrefl(w)) : {Nat.is_lt(Nat.add(M.ones(_), B.below(r, w)), Nat.add(M.ones(Nat.is_lt(w, u)), B.below(r, u))) == True{} : Bool}
          %Equal.sym(Bool, Nat.is_lt(w, u), True{}, e) : {Nat.is_lt(B.below(r, w), Nat.add(M.ones(_), B.below(r, u))) == True{} : Bool}
          A.le_lt_trans(B.below(r, w), B.below(r, u), 1n+B.below(r, u), below_le(r, w, u, A.lt_le(w, u, e)), A.lt_succ(B.below(r, u)))
        case False{}:
          +a = {M.ones(Nat.is_lt(x, w)) : Nat}
          +c = {M.ones(Nat.is_lt(x, u)) : Nat}
          A.lt_le_trans(Nat.add(a, B.below(r, w)), Nat.add(a, B.below(r, u)), Nat.add(c, B.below(r, u)),
            A.add_lt_add_l(a, B.below(r, w), B.below(r, u), below_lt(r, w, u, g, e)),
            A.add_le_add_r(a, c, B.below(r, u), ones_le(Nat.is_lt(x, w), Nat.is_lt(x, u), +q => A.lt_trans(x, w, u, q, e))))

def not_lt(b: Bool, +x: Nat, +y: Nat, +e: {Nat.is_lt(x, y) == b : Bool}, +h: {Nat.is_le(y, x) == True{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.lt_not_le(x, y, e, h))

def rank_cmp(b: Bool, +all: +List<B.Partner>, +w: Nat, +u: Nat, h: Has(w, all), +e: {Nat.is_lt(w, u) == b : Bool}) -> {Nat.is_lt(B.below(all, w), B.below(all, u)) == b : Bool}:
  match b:
    case True{}:
      below_lt(all, w, u, h, e)
    case False{}:
      not_lt(Nat.is_lt(B.below(all, w), B.below(all, u)), B.below(all, w), B.below(all, u), {==}, below_le(all, u, w, A.le_of_lt_false(w, u, e)))

def rank_below(ps: +List<B.Partner>, +all: +List<B.Partner>, +u: Nat, h: Within(ps, all)) -> {B.below(B.ranks.go(ps, all), B.below(all, u)) == B.below(ps, u) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{to, dir, +w}, +r}:
      (a, b) = h
      %Equal.sym(Bool, Nat.is_lt(B.below(all, w), B.below(all, u)), Nat.is_lt(w, u), rank_cmp(Nat.is_lt(w, u), all, w, u, a, {==})) :
        {Nat.add(M.ones(_), B.below(B.ranks.go(r, all), B.below(all, u))) == Nat.add(M.ones(Nat.is_lt(w, u)), B.below(r, u)) : Nat}
      Equal.cong(Nat, Nat, y => Nat.add(M.ones(Nat.is_lt(w, u)), y), B.below(B.ranks.go(r, all), B.below(all, u)), B.below(r, u), rank_below(r, all, u, b))

def ranks_twice(ps: +List<B.Partner>, +all: +List<B.Partner>) -> {B.ranks.go(B.ranks.go(ps, all), B.ranks(all)) == B.ranks.go(ps, all) : +List<B.Partner>}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +w}, +r}:
      %Equal.sym(Nat, B.below(B.ranks(all), B.below(all, w)), B.below(all, w), rank_below(all, all, w, within_all(all))) :
        {B.Partner{to, dir, _} <> B.ranks.go(B.ranks.go(r, all), B.ranks(all)) == B.Partner{to, dir, B.below(all, w)} <> B.ranks.go(r, all) : +List<B.Partner>}
      Equal.cong(+List<B.Partner>, +List<B.Partner>, y => B.Partner{to, dir, B.below(all, w)} <> y, B.ranks.go(B.ranks.go(r, all), B.ranks(all)), B.ranks.go(r, all), ranks_twice(r, all))

def uses(ps: +List<B.Partner>) -> +List<Nat>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{B.Partner{to, dir, u}, r}:
      u <> uses(r)

def uses_back(ws: +List<B.Way>, us: +List<Nat>, +all: +List<B.Partner>) -> {B.partners(ws, uses(B.ranks.go(B.partners(ws, us), all))) == B.ranks.go(B.partners(ws, us), all) : +List<B.Partner>}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      +xs = us
      +b = {B.below(all, P.head0(xs)) : Nat}
      Equal.cong(+List<B.Partner>, +List<B.Partner>, y => B.Partner{to, dir, b} <> y, B.partners(r, uses(B.ranks.go(B.partners(r, P.tail0(xs)), all))), B.ranks.go(B.partners(r, P.tail0(xs)), all), uses_back(r, P.tail0(xs), all))

# The counters of the k-th block as ranks: the same start of an unloader.
def ranked(+ws: +List<B.Way>, us: +List<Nat>) -> +List<Nat>:
  uses(B.ranks(B.partners(ws, us)))

def ranked_same(+ws: +List<B.Way>, +us: +List<Nat>) -> {B.ranks(B.partners(ws, ranked(ws, us))) == B.ranks(B.partners(ws, us)) : +List<B.Partner>}:
  +ps = {B.partners(ws, us) : +List<B.Partner>}
  %Equal.sym(+List<B.Partner>, B.partners(ws, ranked(ws, us)), B.ranks(ps), uses_back(ws, us, ps)) : {B.ranks(_) == B.ranks(ps) : +List<B.Partner>}
  ranks_twice(ps, ps)

def len_partners(ps: +List<B.Partner>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{p, r}:
      1n+len_partners(r)

def len_same(ws: +List<B.Way>, us: +List<Nat>) -> {len_partners(B.partners(ws, us)) == len_ways(ws) : Nat}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{to, dir}, +r}:
      +xs = us
      Equal.cong(Nat, Nat, y => 1n+y, len_partners(B.partners(r, P.tail0(xs))), len_ways(r), len_same(r, P.tail0(xs)))

def ones_one(b: Bool, +n: Nat) -> {Nat.is_le(Nat.add(M.ones(b), n), 1n+n) == True{} : Bool}:
  match b:
    case True{}:
      A.le_refl(n)
    case False{}:
      A.le_succ(n)

def below_len(ps: +List<B.Partner>, +u: Nat) -> {Nat.is_le(B.below(ps, u), len_partners(ps)) == True{} : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{to, dir, +w}, +r}:
      +b = {Nat.is_lt(w, u) : Bool}
      A.le_trans(Nat.add(M.ones(b), B.below(r, u)), 1n+B.below(r, u), 1n+len_partners(r), ones_one(b, B.below(r, u)), below_len(r, u))

def uses_in(ws: +List<B.Way>, us: +List<Nat>, +all: +List<B.Partner>, +m: Nat, +e: {len_partners(all) == m : Nat}) -> T.In(B.Row, B.Row{uses(B.ranks.go(B.partners(ws, us), all))}, words_of(len_ways(ws), m)):
  match ws:
    case Nil{}:
      (True{}, {==})
    case Con{B.Way{to, dir}, +r}:
      +xs = us
      +b = {B.below(all, P.head0(xs)) : Nat}
      in_under(b, m, uses(B.ranks.go(B.partners(r, P.tail0(xs)), all)), words_of(len_ways(r), m), uses_in(r, P.tail0(xs), all, m, e),
        (%e : {Nat.is_le(b, _) == True{} : Bool}
         below_len(all, P.head0(xs))))

def ranked_in(+ws: +List<B.Way>, +us: +List<Nat>) -> T.In(B.Row, B.Row{ranked(ws, us)}, words_of(len_ways(ws), len_ways(ws))):
  uses_in(ws, us, B.partners(ws, us), len_ways(ws), len_same(ws, us))

def norm_in(n: Nat, codes: +List<Nat>) -> T.In(B.Row, B.Row{norm(codes, n)}, codes_of(n)):
  match n codes:
    case 0n codes:
      (True{}, {==})
    case 1n++p Nil{}:
      in_under(0n, p, norm(Nil{}, p), codes_of(p), norm_in(p, Nil{}), A.zero_le(p))
    case 1n++p Con{+c, +cs}:
      in_under(least(c, p), p, norm(cs, p), codes_of(p), norm_in(p, cs), least_le(c, p))

# ---- The starts of one block ----

# Only an unloader has counters.
def counts(b: B.Block) -> Bool:
  match b:
    case B.Unloader{}:
      True{}
    case o:
      False{}

def starts_if(yes: Bool, +n: Nat) -> +List<B.Row>:
  match yes:
    case True{}:
      words_of(n, n)
    case False{}:
      [B.Row{Nil{}}]

def start_if(yes: Bool, +ws: +List<B.Way>, us: +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      ranked(ws, us)
    case False{}:
      Nil{}

def start_in(yes: Bool, +ws: +List<B.Way>, +us: +List<Nat>) -> T.In(B.Row, B.Row{start_if(yes, ws, us)}, starts_if(yes, len_ways(ws))):
  match yes:
    case True{}:
      ranked_in(ws, us)
    case False{}:
      (True{}, {==})

def fresh_start(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>) -> {B.fresh(b, rot, ws, start_if(counts(b), ws, us)) == B.fresh(b, rot, ws, us) : B.Cell}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      Equal.cong(+List<B.Partner>, B.Cell, y => B.Lift{0, M.Silicon{}, y}, B.ranks(B.partners(ws, ranked(ws, us))), B.ranks(B.partners(ws, us)), ranked_same(ws, us))
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

# One order of a block's neighbours and one start of its counters.
type Choice is Data:
  Choice{codes: +List<Nat>, used: +List<Nat>}

def codes_in(c: Choice) -> +List<Nat>:
  match c:
    case Choice{codes, used}:
      codes

def used_in(c: Choice) -> +List<Nat>:
  match c:
    case Choice{codes, used}:
      used

def same_if(tray: Bool, xs: +List<B.Way>, ys: +List<B.Way>) -> Bool:
  match tray:
    case True{}:
      B.same_ways(xs, ys)
    case False{}:
      True{}

# The k-th block is the same under both, or, in a print with plastanium
# conveyors, its neighbours come in the same order.
def alike(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, +xs: +List<B.Way>, +vs: +List<Nat>) -> Bool:
  B.same_part(tile_part(t, k, places, on, tray, M.Nominal{}, ws), tile_part(t, k, places, on, tray, M.Nominal{}, xs)) &&
    (B.same_part(tile_part(t, k, places, on, tray, M.Float{}, ws), tile_part(t, k, places, on, tray, M.Float{}, xs)) &&
    (B.same_cell(tile_cell(t, ws, us), tile_cell(t, xs, vs)) && same_if(tray, ws, xs)))

def SameIf(tray: Bool, +xs: +List<B.Way>, +ys: +List<B.Way>) -> Data:
  match tray:
    case True{}:
      {xs == ys : +List<B.Way>}
    case False{}:
      Unit

def same_if_sound(tray: Bool, +xs: +List<B.Way>, +ys: +List<B.Way>, +ok: M.Yes(same_if(tray, xs, ys))) -> SameIf(tray, xs, ys):
  match tray:
    case True{}:
      B.ways_sound(xs, ys, ok)
    case False{}:
      Unit{}

def Agree(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, +xs: +List<B.Way>, +vs: +List<Nat>) -> Data:
  M.Both({tile_part(t, k, places, on, tray, M.Nominal{}, ws) == tile_part(t, k, places, on, tray, M.Nominal{}, xs) : B.Part},
    M.Both({tile_part(t, k, places, on, tray, M.Float{}, ws) == tile_part(t, k, places, on, tray, M.Float{}, xs) : B.Part},
    M.Both({tile_cell(t, ws, us) == tile_cell(t, xs, vs) : B.Cell}, SameIf(tray, ws, xs))))

def alike_sound(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, +xs: +List<B.Way>, +vs: +List<Nat>, +ok: M.Yes(alike(t, k, places, on, tray, ws, us, xs, vs))) -> Agree(t, k, places, on, tray, ws, us, xs, vs):
  +a = {B.same_part(tile_part(t, k, places, on, tray, M.Nominal{}, ws), tile_part(t, k, places, on, tray, M.Nominal{}, xs)) : Bool}
  +b = {B.same_part(tile_part(t, k, places, on, tray, M.Float{}, ws), tile_part(t, k, places, on, tray, M.Float{}, xs)) : Bool}
  +c = {B.same_cell(tile_cell(t, ws, us), tile_cell(t, xs, vs)) : Bool}
  +d = {same_if(tray, ws, xs) : Bool}
  +o1 = {M.right(a, b && (c && d), ok) : M.Yes(b && (c && d))}
  +o2 = {M.right(b, c && d, o1) : M.Yes(c && d)}
  (B.part_sound(tile_part(t, k, places, on, tray, M.Nominal{}, ws), tile_part(t, k, places, on, tray, M.Nominal{}, xs), M.left(a, b && (c && d), ok)),
    (B.part_sound(tile_part(t, k, places, on, tray, M.Float{}, ws), tile_part(t, k, places, on, tray, M.Float{}, xs), M.left(b, c && d, o1)),
    (B.cell_sound(tile_cell(t, ws, us), tile_cell(t, xs, vs), M.left(c, d, o2)), same_if_sound(tray, ws, xs, M.right(c, d, o2)))))

def near_of(+t: B.Tile, +places: +List<B.Tile>) -> +List<B.Way>:
  B.near(places, 0n, t)

def like(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, c: Choice) -> Bool:
  match c:
    case Choice{codes, +vs}:
      alike(t, k, places, on, tray, ws, us, B.permute(codes, near_of(t, places)), vs)

def pick_if(yes: Bool, c: Choice, rest: Choice) -> Choice:
  match yes:
    case True{}:
      c
    case False{}:
      rest

# The first of the reps that gives the same block.
def pick(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, reps: +List<Choice>) -> Choice:
  match reps:
    case Nil{}:
      Choice{Nil{}, Nil{}}
    case Con{+c, r}:
      pick_if(like(t, k, places, on, tray, ws, us, c), c, pick(t, k, places, on, tray, ws, us, r))

def hit(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, reps: +List<Choice>) -> Bool:
  match reps:
    case Nil{}:
      False{}
    case Con{+c, r}:
      like(t, k, places, on, tray, ws, us, c) || hit(t, k, places, on, tray, ws, us, r)

def Chosen(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, +reps: +List<Choice>, +c: Choice) -> Data:
  M.Both(T.In(Choice, c, reps), M.Yes(like(t, k, places, on, tray, ws, us, c)))

def chosen_more(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, +d: Choice, +r: +List<Choice>, +c: Choice, h: Chosen(t, k, places, on, tray, ws, us, r, c)) -> Chosen(t, k, places, on, tray, ws, us, d <> r, c):
  (i, y) = h
  ((False{}, i), y)

def pick_step(b: Bool, +t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, +c: Choice, +r: +List<Choice>, +e: {like(t, k, places, on, tray, ws, us, c) == b : Bool},
  +ok: M.Yes(b || hit(t, k, places, on, tray, ws, us, r)), rec: @+o:M.Yes(hit(t, k, places, on, tray, ws, us, r)) -> Chosen(t, k, places, on, tray, ws, us, r, pick(t, k, places, on, tray, ws, us, r))) ->
    Chosen(t, k, places, on, tray, ws, us, c <> r, pick_if(b, c, pick(t, k, places, on, tray, ws, us, r))):
  match b:
    case True{}:
      ((True{}, {==}), e)
    case False{}:
      chosen_more(t, k, places, on, tray, ws, us, c, r, pick(t, k, places, on, tray, ws, us, r), rec(ok))

def pick_ok(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, reps: +List<Choice>, +ok: M.Yes(hit(t, k, places, on, tray, ws, us, reps))) -> Chosen(t, k, places, on, tray, ws, us, reps, pick(t, k, places, on, tray, ws, us, reps)):
  match reps:
    case Nil{}:
      Empty.absurd(Chosen(t, k, places, on, tray, ws, us, Nil{}, Choice{Nil{}, Nil{}}), M.clash(ok))
    case Con{+c, +r}:
      pick_step(like(t, k, places, on, tray, ws, us, c), t, k, places, on, tray, ws, us, c, r, {==}, ok, +o => pick_ok(t, k, places, on, tray, ws, us, r, o))

def starts_hit(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, rows: +List<B.Row>, +reps: +List<Choice>) -> Bool:
  match rows:
    case Nil{}:
      True{}
    case Con{B.Row{us}, r}:
      hit(t, k, places, on, tray, ws, us, reps) && starts_hit(t, k, places, on, tray, ws, r, reps)

def orders_hit(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, rows: +List<B.Row>, +reps: +List<Choice>) -> Bool:
  match rows:
    case Nil{}:
      True{}
    case Con{B.Row{cs}, r}:
      +ws = B.permute(cs, near_of(t, places))
      starts_hit(t, k, places, on, tray, ws, starts_if(counts(B.block_of(t)), len_ways(ws)), reps) && orders_hit(t, k, places, on, tray, r, reps)

# Every order and every start of the k-th block is one of the reps.
def tile_ok(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +reps: +List<Choice>) -> Bool:
  orders_hit(t, k, places, on, tray, codes_of(len_ways(near_of(t, places))), reps)

def starts_all(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, rows: +List<B.Row>, +reps: +List<Choice>, +us: +List<Nat>, +ok: M.Yes(starts_hit(t, k, places, on, tray, ws, rows, reps)), h: T.In(B.Row, B.Row{us}, rows)) -> M.Yes(hit(t, k, places, on, tray, ws, us, reps)):
  match rows:
    case Nil{}:
      Empty.absurd(M.Yes(hit(t, k, places, on, tray, ws, us, reps)), h)
    case Con{B.Row{+vs}, +r}:
      (x, g) = h
      match x:
        case True{}:
          +a = {hit(t, k, places, on, tray, ws, vs, reps) : Bool}
          +b = {starts_hit(t, k, places, on, tray, ws, r, reps) : Bool}
          %Equal.cong(B.Row, +List<Nat>, y => row_of(y), B.Row{vs}, B.Row{us}, Equal.sym(B.Row, B.Row{us}, B.Row{vs}, g)) : M.Yes(hit(t, k, places, on, tray, ws, _, reps))
          M.left(a, b, ok)
        case False{}:
          +a = {hit(t, k, places, on, tray, ws, vs, reps) : Bool}
          +b = {starts_hit(t, k, places, on, tray, ws, r, reps) : Bool}
          starts_all(t, k, places, on, tray, ws, r, reps, us, M.right(a, b, ok), g)

def orders_all(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, rows: +List<B.Row>, +reps: +List<Choice>, +cs: +List<Nat>, +ok: M.Yes(orders_hit(t, k, places, on, tray, rows, reps)), h: T.In(B.Row, B.Row{cs}, rows)) ->
    M.Yes(starts_hit(t, k, places, on, tray, B.permute(cs, near_of(t, places)), starts_if(counts(B.block_of(t)), len_ways(B.permute(cs, near_of(t, places)))), reps)):
  match rows:
    case Nil{}:
      Empty.absurd(M.Yes(starts_hit(t, k, places, on, tray, B.permute(cs, near_of(t, places)), starts_if(counts(B.block_of(t)), len_ways(B.permute(cs, near_of(t, places)))), reps)), h)
    case Con{B.Row{+vs}, +r}:
      (x, g) = h
      match x:
        case True{}:
          +a = {starts_hit(t, k, places, on, tray, B.permute(vs, near_of(t, places)), starts_if(counts(B.block_of(t)), len_ways(B.permute(vs, near_of(t, places)))), reps) : Bool}
          +b = {orders_hit(t, k, places, on, tray, r, reps) : Bool}
          %Equal.cong(B.Row, +List<Nat>, y => row_of(y), B.Row{vs}, B.Row{cs}, Equal.sym(B.Row, B.Row{cs}, B.Row{vs}, g)) :
            M.Yes(starts_hit(t, k, places, on, tray, B.permute(_, near_of(t, places)), starts_if(counts(B.block_of(t)), len_ways(B.permute(_, near_of(t, places)))), reps))
          M.left(a, b, ok)
        case False{}:
          +a = {starts_hit(t, k, places, on, tray, B.permute(vs, near_of(t, places)), starts_if(counts(B.block_of(t)), len_ways(B.permute(vs, near_of(t, places)))), reps) : Bool}
          +b = {orders_hit(t, k, places, on, tray, r, reps) : Bool}
          orders_all(t, k, places, on, tray, r, reps, cs, M.right(a, b, ok), g)

# What stands for the real order codes and counters us of the k-th block.
def stand(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +codes: +List<Nat>, +us: +List<Nat>, +reps: +List<Choice>) -> Choice:
  +ws = B.permute(codes, near_of(t, places))
  pick(t, k, places, on, tray, ws, start_if(counts(B.block_of(t)), ws, us), reps)

def Stands(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +codes: +List<Nat>, +us: +List<Nat>, +reps: +List<Choice>, +c: Choice) -> Data:
  M.Both(T.In(Choice, c, reps), Agree(t, k, places, on, tray, B.permute(codes, near_of(t, places)), us, B.permute(codes_in(c), near_of(t, places)), used_in(c)))

def like_agree(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, c: Choice, +ok: M.Yes(like(t, k, places, on, tray, ws, us, c))) -> Agree(t, k, places, on, tray, ws, us, B.permute(codes_in(c), near_of(t, places)), used_in(c)):
  match c:
    case Choice{+codes, +vs}:
      alike_sound(t, k, places, on, tray, ws, us, B.permute(codes, near_of(t, places)), vs, ok)

def agree_start(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, +xs: +List<B.Way>, +vs: +List<Nat>, h: Agree(t, k, places, on, tray, ws, start_if(counts(B.block_of(t)), ws, us), xs, vs)) -> Agree(t, k, places, on, tray, ws, us, xs, vs):
  (pn, z1) = h
  (pf, z2) = z1
  (pc, pw) = z2
  +s = {start_if(counts(B.block_of(t)), ws, us) : +List<Nat>}
  (pn, (pf, (Equal.trans(B.Cell, tile_cell(t, ws, us), tile_cell(t, ws, s), tile_cell(t, xs, vs),
    Equal.sym(B.Cell, tile_cell(t, ws, s), tile_cell(t, ws, us), fresh_start(B.block_of(t), B.rot_of(t), ws, us)), pc), pw)))

def stood(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +codes: +List<Nat>, +us: +List<Nat>, +reps: +List<Choice>, +c: Choice,
  h: Chosen(t, k, places, on, tray, B.permute(codes, near_of(t, places)), start_if(counts(B.block_of(t)), B.permute(codes, near_of(t, places)), us), reps, c)) -> Stands(t, k, places, on, tray, codes, us, reps, c):
  (i, +y) = h
  +ws = {B.permute(codes, near_of(t, places)) : +List<B.Way>}
  (i, agree_start(t, k, places, on, tray, ws, us, B.permute(codes_in(c), near_of(t, places)), used_in(c), like_agree(t, k, places, on, tray, ws, start_if(counts(B.block_of(t)), ws, us), c, y)))

def stand_ok(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +codes: +List<Nat>, +us: +List<Nat>, +reps: +List<Choice>, +ok: M.Yes(tile_ok(t, k, places, on, tray, reps))) -> Stands(t, k, places, on, tray, codes, us, reps, stand(t, k, places, on, tray, codes, us, reps)):
  +nr = {near_of(t, places) : +List<B.Way>}
  +n = {len_ways(nr) : Nat}
  +ws = {B.permute(codes, nr) : +List<B.Way>}
  +b = {counts(B.block_of(t)) : Bool}
  +s = {start_if(b, ws, us) : +List<Nat>}
  +c = {stand(t, k, places, on, tray, codes, us, reps) : Choice}
  +h0 = {orders_all(t, k, places, on, tray, codes_of(n), reps, norm(codes, n), ok, norm_in(n, codes)) :
    M.Yes(starts_hit(t, k, places, on, tray, B.permute(norm(codes, n), nr), starts_if(b, len_ways(B.permute(norm(codes, n), nr))), reps))}
  +h1 = {(%norm_same(n, codes, nr, {==}) : M.Yes(starts_hit(t, k, places, on, tray, _, starts_if(b, len_ways(_)), reps))
    h0) : M.Yes(starts_hit(t, k, places, on, tray, ws, starts_if(b, len_ways(ws)), reps))}
  +h2 = {starts_all(t, k, places, on, tray, ws, starts_if(b, len_ways(ws)), reps, s, h1, start_in(b, ws, us)) : M.Yes(hit(t, k, places, on, tray, ws, s, reps))}
  stood(t, k, places, on, tray, codes, us, reps, c, pick_ok(t, k, places, on, tray, ws, s, reps, h2))

# ---- The starts of a whole print ----

def head_choice(cs: +List<Choice>) -> Choice:
  match cs:
    case Nil{}:
      Choice{Nil{}, Nil{}}
    case Con{c, r}:
      c

def tail_choices(cs: +List<Choice>) -> +List<Choice>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      r

def after_first(k: Nat, cs: +List<Choice>) -> +List<Choice>:
  match k:
    case 0n:
      cs
    case 1n+p:
      after_first(p, tail_choices(cs))

def order_rows(cs: +List<Choice>) -> +List<B.Row>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{Choice{codes, used}, r}:
      B.Row{codes} <> order_rows(r)

def used_rows(cs: +List<Choice>) -> +List<B.Row>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{Choice{codes, used}, r}:
      B.Row{used} <> used_rows(r)

def luck_from(+cs: +List<Choice>) -> B.Luck:
  B.Luck{order_rows(cs), used_rows(cs)}

def first_empty(k: Nat) -> {after_first(k, Nil{}) == Nil{} : +List<Choice>}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      first_empty(p)

def order_at(k: Nat, cs: +List<Choice>) -> {B.row_at(order_rows(cs), k) == codes_in(head_choice(after_first(k, cs))) : +List<Nat>}:
  match k cs:
    case 0n Nil{}:
      {==}
    case 0n Con{Choice{codes, used}, r}:
      {==}
    case 1n++p Nil{}:
      %Equal.sym(+List<Choice>, after_first(p, Nil{}), Nil{}, first_empty(p)) : {Nil{} == codes_in(head_choice(_)) : +List<Nat>}
      {==}
    case 1n++p Con{Choice{codes, used}, r}:
      order_at(p, r)

def used_at(k: Nat, cs: +List<Choice>) -> {B.row_at(used_rows(cs), k) == used_in(head_choice(after_first(k, cs))) : +List<Nat>}:
  match k cs:
    case 0n Nil{}:
      {==}
    case 0n Con{Choice{codes, used}, r}:
      {==}
    case 1n++p Nil{}:
      %Equal.sym(+List<Choice>, after_first(p, Nil{}), Nil{}, first_empty(p)) : {Nil{} == used_in(head_choice(_)) : +List<Nat>}
      {==}
    case 1n++p Con{Choice{codes, used}, r}:
      used_at(p, r)

def first_next(k: Nat, cs: +List<Choice>) -> {after_first(1n+k, cs) == tail_choices(after_first(k, cs)) : +List<Choice>}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      first_next(p, tail_choices(cs))

# The reps of every block of the print; Reps has one entry for each.
type Reps is Data:
  Reps{all: +List<Choice>}

def tiles_ok(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, repss: +List<Reps>) -> Bool:
  match ps repss:
    case Nil{} Nil{}:
      True{}
    case Con{+t, rest} Con{Reps{+reps}, more}:
      tile_ok(t, k, places, on, tray, reps) && tiles_ok(rest, 1n+k, places, on, tray, more)
    case Nil{} Con{r, more}:
      False{}
    case Con{t, rest} Nil{}:
      False{}

# What stands for the orders and the counters, block by block.
def stands(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +orders: +List<B.Row>, +used: +List<B.Row>, repss: +List<Reps>) -> +List<Choice>:
  match ps repss:
    case Con{+t, rest} Con{Reps{+reps}, more}:
      stand(t, k, places, on, tray, B.row_at(orders, k), B.row_at(used, k), reps) <> stands(rest, 1n+k, places, on, tray, orders, used, more)
    case Nil{} repss:
      Nil{}
    case Con{t, rest} Nil{}:
      Nil{}

def Fit(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +orders: +List<B.Row>, +used: +List<B.Row>, +o2: +List<B.Row>, +u2: +List<B.Row>) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{+t, rest}:
      M.Both(Agree(t, k, places, on, tray, B.permute(B.row_at(orders, k), B.near(places, 0n, t)), B.row_at(used, k), B.permute(B.row_at(o2, k), B.near(places, 0n, t)), B.row_at(u2, k)),
        Fit(rest, 1n+k, places, on, tray, orders, used, o2, u2))

def stood_agree(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +codes: +List<Nat>, +us: +List<Nat>, +reps: +List<Choice>, +c: Choice, h: Stands(t, k, places, on, tray, codes, us, reps, c)) ->
    Agree(t, k, places, on, tray, B.permute(codes, B.near(places, 0n, t)), us, B.permute(codes_in(c), B.near(places, 0n, t)), used_in(c)):
  (i, a) = h
  a

def stood_in(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +codes: +List<Nat>, +us: +List<Nat>, +reps: +List<Choice>, +c: Choice, h: Stands(t, k, places, on, tray, codes, us, reps, c)) -> T.In(Choice, c, reps):
  (i, a) = h
  i

def fits(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +orders: +List<B.Row>, +used: +List<B.Row>, repss: +List<Reps>, +full: +List<Choice>, +ok: M.Yes(tiles_ok(ps, k, places, on, tray, repss)),
  +e: {after_first(k, full) == stands(ps, k, places, on, tray, orders, used, repss) : +List<Choice>}) -> Fit(ps, k, places, on, tray, orders, used, order_rows(full), used_rows(full)):
  match ps repss:
    case Nil{} repss:
      Unit{}
    case Con{+t, +rest} Nil{}:
      Empty.absurd(Fit(t <> rest, k, places, on, tray, orders, used, order_rows(full), used_rows(full)), M.clash(ok))
    case Con{+t, +rest} Con{Reps{+reps}, +more}:
      +a = {tile_ok(t, k, places, on, tray, reps) : Bool}
      +b = {tiles_ok(rest, 1n+k, places, on, tray, more) : Bool}
      +cs = {B.row_at(orders, k) : +List<Nat>}
      +us = {B.row_at(used, k) : +List<Nat>}
      +c = {stand(t, k, places, on, tray, cs, us, reps) : Choice}
      +tl = {stands(rest, 1n+k, places, on, tray, orders, used, more) : +List<Choice>}
      +e1 = {Equal.trans(+List<Nat>, B.row_at(order_rows(full), k), codes_in(head_choice(after_first(k, full))), codes_in(c), order_at(k, full),
        Equal.cong(+List<Choice>, +List<Nat>, y => codes_in(head_choice(y)), after_first(k, full), c <> tl, e)) : {B.row_at(order_rows(full), k) == codes_in(c) : +List<Nat>}}
      +e2 = {Equal.trans(+List<Nat>, B.row_at(used_rows(full), k), used_in(head_choice(after_first(k, full))), used_in(c), used_at(k, full),
        Equal.cong(+List<Choice>, +List<Nat>, y => used_in(head_choice(y)), after_first(k, full), c <> tl, e)) : {B.row_at(used_rows(full), k) == used_in(c) : +List<Nat>}}
      ((%Equal.sym(+List<Nat>, B.row_at(order_rows(full), k), codes_in(c), e1) : Agree(t, k, places, on, tray, B.permute(cs, B.near(places, 0n, t)), us, B.permute(_, B.near(places, 0n, t)), B.row_at(used_rows(full), k))
        (%Equal.sym(+List<Nat>, B.row_at(used_rows(full), k), used_in(c), e2) : Agree(t, k, places, on, tray, B.permute(cs, B.near(places, 0n, t)), us, B.permute(codes_in(c), B.near(places, 0n, t)), _)
         stood_agree(t, k, places, on, tray, cs, us, reps, c, stand_ok(t, k, places, on, tray, cs, us, reps, M.left(a, b, ok))))),
        fits(rest, 1n+k, places, on, tray, orders, used, more, full, M.right(a, b, ok),
          Equal.trans(+List<Choice>, after_first(1n+k, full), tail_choices(after_first(k, full)), tl, first_next(k, full),
            Equal.cong(+List<Choice>, +List<Choice>, y => tail_choices(y), after_first(k, full), c <> tl, e))))

def cons_two(-A: Data, +x: A, +y: A, +xs: +List<A>, +ys: +List<A>, +e: {x == y : A}, f: {xs == ys : +List<A>}) -> {x <> xs == y <> ys : +List<A>}:
  %e : {x <> xs == _ <> ys : +List<A>}
  Equal.cong(+List<A>, +List<A>, z => x <> z, xs, ys, f)

def agree_part(tm: M.Timing, +t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, +xs: +List<B.Way>, +vs: +List<Nat>, h: Agree(t, k, places, on, tray, ws, us, xs, vs)) ->
    {tile_part(t, k, places, on, tray, tm, ws) == tile_part(t, k, places, on, tray, tm, xs) : B.Part}:
  match tm:
    case M.Nominal{}:
      (a, b) = h
      a
    case M.Float{}:
      (a, b) = h
      M.fst({tile_part(t, k, places, on, tray, M.Float{}, ws) == tile_part(t, k, places, on, tray, M.Float{}, xs) : B.Part}, M.Both({tile_cell(t, ws, us) == tile_cell(t, xs, vs) : B.Cell}, SameIf(tray, ws, xs)), b)

def agree_cell(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, +xs: +List<B.Way>, +vs: +List<Nat>, h: Agree(t, k, places, on, tray, ws, us, xs, vs)) -> {tile_cell(t, ws, us) == tile_cell(t, xs, vs) : B.Cell}:
  (a, b) = h
  (c, d) = b
  (x, y) = d
  x

def agree_tray(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +ws: +List<B.Way>, +us: +List<Nat>, +xs: +List<B.Way>, +vs: +List<Nat>, h: Agree(t, k, places, on, True{}, ws, us, xs, vs)) -> {ws == xs : +List<B.Way>}:
  (a, b) = h
  (c, d) = b
  (x, y) = d
  y

def parts_same(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +tm: M.Timing, +orders: +List<B.Row>, +used: +List<B.Row>, +o2: +List<B.Row>, +u2: +List<B.Row>, h: Fit(ps, k, places, on, tray, orders, used, o2, u2)) ->
    {B.parts(ps, k, places, tm, on, orders) == B.parts(ps, k, places, tm, on, o2) : +List<B.Part>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      (a, b) = h
      cons_two(B.Part, tile_part(t, k, places, on, tray, tm, B.permute(B.row_at(orders, k), B.near(places, 0n, t))), tile_part(t, k, places, on, tray, tm, B.permute(B.row_at(o2, k), B.near(places, 0n, t))), B.parts(rest, 1n+k, places, tm, on, orders), B.parts(rest, 1n+k, places, tm, on, o2),
        agree_part(tm, t, k, places, on, tray, B.permute(B.row_at(orders, k), B.near(places, 0n, t)), B.row_at(used, k), B.permute(B.row_at(o2, k), B.near(places, 0n, t)), B.row_at(u2, k), a), parts_same(rest, 1n+k, places, on, tray, tm, orders, used, o2, u2, b))

def cells_same(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +orders: +List<B.Row>, +used: +List<B.Row>, +o2: +List<B.Row>, +u2: +List<B.Row>, h: Fit(ps, k, places, on, tray, orders, used, o2, u2)) ->
    {B.cells(ps, k, places, orders, used) == B.cells(ps, k, places, o2, u2) : +List<B.Cell>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      (a, b) = h
      cons_two(B.Cell, tile_cell(t, B.permute(B.row_at(orders, k), B.near(places, 0n, t)), B.row_at(used, k)), tile_cell(t, B.permute(B.row_at(o2, k), B.near(places, 0n, t)), B.row_at(u2, k)), B.cells(rest, 1n+k, places, orders, used), B.cells(rest, 1n+k, places, o2, u2),
        agree_cell(t, k, places, on, tray, B.permute(B.row_at(orders, k), B.near(places, 0n, t)), B.row_at(used, k), B.permute(B.row_at(o2, k), B.near(places, 0n, t)), B.row_at(u2, k), a), cells_same(rest, 1n+k, places, on, tray, orders, used, o2, u2, b))

def rings_same(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +orders: +List<B.Row>, +used: +List<B.Row>, +o2: +List<B.Row>, +u2: +List<B.Row>, h: Fit(ps, k, places, on, True{}, orders, used, o2, u2)) ->
    {B.rings(ps, k, places, orders) == B.rings(ps, k, places, o2) : +List<B.Ring>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      (a, b) = h
      cons_two(B.Ring, B.Ring{B.permute(B.row_at(orders, k), B.near(places, 0n, t))}, B.Ring{B.permute(B.row_at(o2, k), B.near(places, 0n, t))}, B.rings(rest, 1n+k, places, orders), B.rings(rest, 1n+k, places, o2),
        Equal.cong(+List<B.Way>, B.Ring, y => B.Ring{y}, B.permute(B.row_at(orders, k), B.near(places, 0n, t)), B.permute(B.row_at(o2, k), B.near(places, 0n, t)), agree_tray(t, k, places, on, B.permute(B.row_at(orders, k), B.near(places, 0n, t)), B.row_at(used, k), B.permute(B.row_at(o2, k), B.near(places, 0n, t)), B.row_at(u2, k), a)),
        rings_same(rest, 1n+k, places, on, orders, used, o2, u2, b))

# The plastanium conveyors see the orders only through the rings.
def docked_same(tray: Bool, +places: +List<B.Tile>, +on: +List<Bool>, +orders: +List<B.Row>, +used: +List<B.Row>, +o2: +List<B.Row>, +u2: +List<B.Row>, h: Fit(places, 0n, places, on, tray, orders, used, o2, u2)) ->
    {B.docked(tray, places, orders) == B.docked(tray, places, o2) : B.Net}:
  match tray:
    case False{}:
      {==}
    case True{}:
      Equal.cong(+List<B.Ring>, B.Net, y => B.lay(places, 0n, places, y, Nat.mul(64n, 1n+B.tlen(places)), B.Net{B.hauls(places), B.idle(places), False{}}),
        B.rings(places, 0n, places, orders), B.rings(places, 0n, places, o2), rings_same(places, 0n, places, on, orders, used, o2, u2, h))

def trays_same(tray: Bool, +ps: +List<B.Part>, +places: +List<B.Tile>, +on: +List<Bool>, +orders: +List<B.Row>, +used: +List<B.Row>, +o2: +List<B.Row>, +u2: +List<B.Row>, +h: Fit(places, 0n, places, on, tray, orders, used, o2, u2),
  +n: {B.docks(places, orders) == B.docks(places, o2) : B.Net}) -> {B.trays(tray, ps, places, orders) == B.trays(tray, ps, places, o2) : +List<B.Part>}:
  match tray:
    case False{}:
      {==}
    case True{}:
      %rings_same(places, 0n, places, on, orders, used, o2, u2, h) :
        {B.stacks(ps, 0n, places, B.rings(places, 0n, places, orders), B.docks_of(B.docks(places, orders))) == B.stacks(ps, 0n, places, _, B.docks_of(B.docks(places, o2))) : +List<B.Part>}
      Equal.cong(B.Net, +List<B.Part>, y => B.stacks(ps, 0n, places, B.rings(places, 0n, places, orders), B.docks_of(y)), B.docks(places, orders), B.docks(places, o2), n)

# The start of a site; init(Job{d, t, l}) is starts_as(site(d), not(placed(d)), t, l).
def starts_as(+s: B.Site, +bad: Bool, tm: M.Timing, +l: B.Luck) -> B.Live:
  B.Live{B.plant_of(s, tm, l), B.start(s, l, bad || B.dock_short(s, l))}

def site_ok(s: B.Site, repss: +List<Reps>) -> Bool:
  match s:
    case B.Site{+places, feeds, nodes, own}:
      tiles_ok(places, 0n, places, B.power(places, nodes, own), B.has_tray(places), repss)

def site_stands(s: B.Site, l: B.Luck, repss: +List<Reps>) -> +List<Choice>:
  match s l:
    case B.Site{+places, feeds, nodes, own} B.Luck{orders, used}:
      stands(places, 0n, places, B.power(places, nodes, own), B.has_tray(places), orders, used, repss)

def start_same(s: B.Site, +bad: Bool, +tm: M.Timing, l: B.Luck, +repss: +List<Reps>, +ok: M.Yes(site_ok(s, repss))) ->
    {starts_as(s, bad, tm, l) == starts_as(s, bad, tm, luck_from(site_stands(s, l, repss))) : B.Live}:
  match s l:
    case B.Site{+places, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      +on = {B.power(places, nodes, own) : +List<Bool>}
      +tray = {B.has_tray(places) : Bool}
      +full = {stands(places, 0n, places, on, tray, orders, used, repss) : +List<Choice>}
      +o2 = {order_rows(full) : +List<B.Row>}
      +u2 = {used_rows(full) : +List<B.Row>}
      +h = {fits(places, 0n, places, on, tray, orders, used, repss, full, ok, {==}) : Fit(places, 0n, places, on, tray, orders, used, o2, u2)}
      +n = {docked_same(tray, places, on, orders, used, o2, u2, h) : {B.docks(places, orders) == B.docks(places, o2) : B.Net}}
      +z = {B.trays(tray, B.parts(places, 0n, places, tm, on, orders), places, orders) : +List<B.Part>}
      +p2 = {Equal.trans(+List<B.Part>, z, B.trays(tray, B.parts(places, 0n, places, tm, on, orders), places, o2), B.trays(tray, B.parts(places, 0n, places, tm, on, o2), places, o2),
        trays_same(tray, B.parts(places, 0n, places, tm, on, orders), places, on, orders, used, o2, u2, h, n),
        Equal.cong(+List<B.Part>, +List<B.Part>, y => B.trays(tray, y, places, o2), B.parts(places, 0n, places, tm, on, orders), B.parts(places, 0n, places, tm, on, o2), parts_same(places, 0n, places, on, tray, tm, orders, used, o2, u2, h))) :
        {z == B.trays(tray, B.parts(places, 0n, places, tm, on, o2), places, o2) : +List<B.Part>}}
      +st = {B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), B.zeros(feeds), 0n, False{}, bad || B.short_of(B.docks(places, orders))} : B.State}
      %p2 : {B.Live{B.Plant{z, feeds}, st} == B.Live{B.Plant{_, feeds}, B.State{B.cells(places, 0n, places, o2, u2), B.order(places, 0n), B.zeros(feeds), 0n, False{}, bad || B.short_of(B.docks(places, o2))}} : B.Live}
      %cells_same(places, 0n, places, on, tray, orders, used, o2, u2, h) :
        {B.Live{B.Plant{z, feeds}, st} == B.Live{B.Plant{z, feeds}, B.State{_, B.order(places, 0n), B.zeros(feeds), 0n, False{}, bad || B.short_of(B.docks(places, o2))}} : B.Live}
      Equal.cong(B.Net, B.Live, y => B.Live{B.Plant{z, feeds}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), B.zeros(feeds), 0n, False{}, bad || B.short_of(y)}}, B.docks(places, orders), B.docks(places, o2), n)

# Every way to choose one rep for each block.
def add_front(c: Choice, rows: +List<Reps>, tail: +List<Reps>) -> +List<Reps>:
  match rows:
    case Nil{}:
      tail
    case Con{Reps{cs}, r}:
      +d = c
      Reps{d <> cs} <> add_front(d, r, tail)

def cross(cs: +List<Choice>, +rows: +List<Reps>) -> +List<Reps>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      add_front(c, rows, cross(r, rows))

def combos(repss: +List<Reps>) -> +List<Reps>:
  match repss:
    case Nil{}:
      [Reps{Nil{}}]
    case Con{Reps{cs}, r}:
      cross(cs, combos(r))

def reps_of(r: Reps) -> +List<Choice>:
  match r:
    case Reps{cs}:
      cs

def in_front(+c: Choice, +xs: +List<Choice>, rows: +List<Reps>, +tail: +List<Reps>, h: T.In(Reps, Reps{xs}, rows)) -> T.In(Reps, Reps{c <> xs}, add_front(c, rows, tail)):
  match rows:
    case Nil{}:
      Empty.absurd(T.In(Reps, Reps{c <> xs}, tail), h)
    case Con{Reps{+ys}, +r}:
      (b, g) = h
      match b:
        case True{}:
          (True{}, Equal.cong(Reps, Reps, y => Reps{c <> reps_of(y)}, Reps{xs}, Reps{ys}, g))
        case False{}:
          (False{}, in_front(c, xs, r, tail, g))

def in_behind(+c: Choice, +z: Reps, rows: +List<Reps>, +tail: +List<Reps>, h: T.In(Reps, z, tail)) -> T.In(Reps, z, add_front(c, rows, tail)):
  match rows:
    case Nil{}:
      h
    case Con{Reps{ys}, r}:
      (False{}, in_behind(c, z, r, tail, h))

def in_cross(+c: Choice, +xs: +List<Choice>, cs: +List<Choice>, +rows: +List<Reps>, h: T.In(Choice, c, cs), +i: T.In(Reps, Reps{xs}, rows)) -> T.In(Reps, Reps{c <> xs}, cross(cs, rows)):
  match cs:
    case Nil{}:
      h
    case Con{+d, +r}:
      (b, g) = h
      match b:
        case True{}:
          %g : T.In(Reps, Reps{c <> xs}, add_front(_, rows, cross(r, rows)))
          in_front(c, xs, rows, cross(r, rows), i)
        case False{}:
          in_behind(d, Reps{c <> xs}, rows, cross(r, rows), in_cross(c, xs, r, rows, g, i))

def in_combos(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +orders: +List<B.Row>, +used: +List<B.Row>, repss: +List<Reps>, +ok: M.Yes(tiles_ok(ps, k, places, on, tray, repss))) ->
    T.In(Reps, Reps{stands(ps, k, places, on, tray, orders, used, repss)}, combos(repss)):
  match ps repss:
    case Nil{} Nil{}:
      (True{}, {==})
    case Con{+t, +rest} Con{Reps{+reps}, +more}:
      +a = {tile_ok(t, k, places, on, tray, reps) : Bool}
      +b = {tiles_ok(rest, 1n+k, places, on, tray, more) : Bool}
      +cs = {B.row_at(orders, k) : +List<Nat>}
      +us = {B.row_at(used, k) : +List<Nat>}
      +c = {stand(t, k, places, on, tray, cs, us, reps) : Choice}
      in_cross(c, stands(rest, 1n+k, places, on, tray, orders, used, more), reps, combos(more),
        stood_in(t, k, places, on, tray, cs, us, reps, c, stand_ok(t, k, places, on, tray, cs, us, reps, M.left(a, b, ok))),
        in_combos(rest, 1n+k, places, on, tray, orders, used, more, M.right(a, b, ok)))
    case Nil{} Con{Reps{r}, +more}:
      Empty.absurd(T.In(Reps, Reps{Nil{}}, combos(Reps{r} <> more)), M.clash(ok))
    case Con{t, rest} Nil{}:
      Empty.absurd(T.In(Reps, Reps{Nil{}}, combos(Nil{})), M.clash(ok))

def site_in(s: B.Site, l: B.Luck, +repss: +List<Reps>, +ok: M.Yes(site_ok(s, repss))) -> T.In(Reps, Reps{site_stands(s, l, repss)}, combos(repss)):
  match s l:
    case B.Site{+places, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      in_combos(places, 0n, places, B.power(places, nodes, own), B.has_tray(places), orders, used, repss, ok)

# ---- Every luck ----

# Each choice of reps has its proof.
def each(+held: Bool, +o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, rows: +List<Reps>, fs: +List<Proof>) -> Bool:
  match rows fs:
    case Nil{} fs:
      True{}
    case Con{Reps{cs}, r} Con{f, more}:
      proves(held, o, q, d, n, luck_from(cs), f) && each(held, o, q, d, n, r, more)
    case Con{c, r} Nil{}:
      False{}

def each_fine(+held: Bool, +o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +cs: +List<Choice>, rows: +List<Reps>, fs: +List<Proof>, +ok: M.Yes(each(held, o, q, d, n, rows, fs)), h: T.In(Reps, Reps{cs}, rows)) ->
    Fine(held, o, q, d, n, luck_from(cs)):
  match rows fs:
    case Nil{} fs:
      Empty.absurd(Fine(held, o, q, d, n, luck_from(cs)), h)
    case Con{Reps{+ys}, +r} Con{+f, +more}:
      (b, g) = h
      match b:
        case True{}:
          %Equal.cong(Reps, +List<Choice>, y => reps_of(y), Reps{ys}, Reps{cs}, Equal.sym(Reps, Reps{cs}, Reps{ys}, g)) : Fine(held, o, q, d, n, luck_from(_))
          proves_fine(held, o, q, d, n, luck_from(ys), f, M.left(proves(held, o, q, d, n, luck_from(ys), f), each(held, o, q, d, n, r, more), ok))
        case False{}:
          each_fine(held, o, q, d, n, cs, r, more, M.right(proves(held, o, q, d, n, luck_from(ys), f), each(held, o, q, d, n, r, more), ok), g)
    case Con{c, r} Nil{}:
      Empty.absurd(Fine(held, o, q, d, n, luck_from(cs)), M.clash(ok))

# The reps cover every order of every block's neighbours and every start of
# every unloader's counters, and each choice of reps has a Nominal loop that
# makes enough and a Float cover.
def quick_all(+held: Bool, +o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +repss: +List<Reps>, fs: +List<Proof>) -> Bool:
  site_ok(B.site(d), repss) && each(held, o, q, d, n, combos(repss), fs)

def start_put(o: Law.Order, x: B.Live) -> B.Live:
  match o:
    case Law.Filed{}:
      x
    case Law.Built{ks}:
      Law.reorder(x, ks)

def start_is(o: Law.Order, +j: B.Job) -> {Law.start(o, j) == start_put(o, B.init(j)) : B.Live}:
  match o:
    case Law.Filed{}:
      {==}
    case Law.Built{ks}:
      {==}

def start_like(+o: Law.Order, +j: B.Job, +k: B.Job, +e: {B.init(j) == B.init(k) : B.Live}) -> {Law.start(o, j) == Law.start(o, k) : B.Live}:
  Equal.trans(B.Live, Law.start(o, j), start_put(o, B.init(j)), Law.start(o, k), start_is(o, j),
    Equal.trans(B.Live, start_put(o, B.init(j)), start_put(o, B.init(k)), Law.start(o, k), Equal.cong(B.Live, B.Live, y => start_put(o, y), B.init(j), B.init(k), e),
      Equal.sym(B.Live, Law.start(o, k), start_put(o, B.init(k)), start_is(o, k))))

def fine_as(+held: Bool, +o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, +m: B.Luck,
  +a: {Law.start(o, B.Job{d, M.Nominal{}, l}) == Law.start(o, B.Job{d, M.Nominal{}, m}) : B.Live}, +b: {Law.start(o, B.Job{d, M.Float{}, l}) == Law.start(o, B.Job{d, M.Float{}, m}) : B.Live}, h: Fine(held, o, q, d, n, m)) -> Fine(held, o, q, d, n, l):
  (x, y) = h
  ((%Equal.sym(B.Live, Law.start(o, B.Job{d, M.Nominal{}, l}), Law.start(o, B.Job{d, M.Nominal{}, m}), a) : Makes(held, _, q, n)
    x),
   (%Equal.sym(B.Live, Law.start(o, B.Job{d, M.Float{}, l}), Law.start(o, B.Job{d, M.Float{}, m}), b) : Law.busy(_, q, n)
    y))

law quick_all_fine:
  for +held: Bool
  for +o: Law.Order
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +repss: +List<Reps>
  for +fs: +List<Proof>
  for +ok: M.Yes(quick_all(held, o, q, d, n, repss, fs))
  for +l: B.Luck
  Fine(held, o, q, d, n, l)

def quick_all_fine(held, o, q, d, n, repss, fs, ok, l):
  +a = {site_ok(B.site(d), repss) : Bool}
  +b = {each(held, o, q, d, n, combos(repss), fs) : Bool}
  +o1 = {M.left(a, b, ok) : M.Yes(a)}
  +cs = {site_stands(B.site(d), l, repss) : +List<Choice>}
  fine_as(held, o, q, d, n, l, luck_from(cs),
    start_like(o, B.Job{d, M.Nominal{}, l}, B.Job{d, M.Nominal{}, luck_from(cs)}, start_same(B.site(d), Bool.not(B.placed(d)), M.Nominal{}, l, repss, o1)),
    start_like(o, B.Job{d, M.Float{}, l}, B.Job{d, M.Float{}, luck_from(cs)}, start_same(B.site(d), Bool.not(B.placed(d)), M.Float{}, l, repss, o1)),
    each_fine(held, o, q, d, n, cs, combos(repss), fs, M.right(a, b, ok), site_in(B.site(d), l, repss, o1)))

# ---- The first half of the law: at the design's own rates ----

def quick_runs(+o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +repss: +List<Reps>, fs: +List<Proof>) -> Bool:
  quick_all(True{}, o, q, d, n, repss, fs)

law quick_runs_runs:
  for +o: Law.Order
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +repss: +List<Reps>
  for +fs: +List<Proof>
  for +ok: M.Yes(quick_runs(o, q, d, n, repss, fs))
  Law.runs(o, q, d, n)

def quick_runs_runs(o, q, d, n, repss, fs, ok):
  l => quick_all_fine(True{}, o, q, d, n, repss, fs, ok, l)

# ---- The second half: at other rates ----

# What Law.keeps asks for one choice rs of the rates.
def keeps_at(+o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +rs: +List<Rate.Rate>) -> Type:
  @l:B.Luck -> Law.delivers(Law.start(o, B.Job{Law.supplied(d, rs), M.Nominal{}, l}), q, n) &
    Law.busy(Law.start(o, B.Job{Law.supplied(d, rs), M.Float{}, l}), q, n)

# One choice of the rates and what shows that the print keeps working at it.
type Tried is Data:
  Tried{rs: +List<Rate.Rate>, repss: +List<Reps>, fs: +List<Proof>}

type Rates is Data:
  Rates{rs: +List<Rate.Rate>}

def rates_of(ts: +List<Tried>) -> +List<Rates>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{Tried{rs, repss, fs}, r}:
      Rates{rs} <> rates_of(r)

def quick_at(+o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, t: Tried) -> Bool:
  match t:
    case Tried{rs, repss, fs}:
      quick_all(False{}, o, q, Law.supplied(d, rs), n, repss, fs)

def quick_keeps(+o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, ts: +List<Tried>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      quick_at(o, q, d, n, t) && quick_keeps(o, q, d, n, r)

def rates_in(r: Rates) -> +List<Rate.Rate>:
  match r:
    case Rates{rs}:
      rs

# It covers the rates in the list, and no others.
law quick_keeps_at:
  for +o: Law.Order
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for ts: +List<Tried>
  for +ok: M.Yes(quick_keeps(o, q, d, n, ts))
  for +rs: +List<Rate.Rate>
  for h: T.In(Rates, Rates{rs}, rates_of(ts))
  keeps_at(o, q, d, n, rs)

def quick_keeps_at(o, q, d, n, ts, ok, rs, h):
  match ts:
    case Nil{}:
      Empty.absurd(keeps_at(o, q, d, n, rs), h)
    case Con{Tried{+ys, +repss, +fs}, +r}:
      (b, g) = h
      match b:
        case True{}:
          %Equal.cong(Rates, +List<Rate.Rate>, y => rates_in(y), Rates{ys}, Rates{rs}, Equal.sym(Rates, Rates{rs}, Rates{ys}, g)) : keeps_at(o, q, d, n, _)
          l => quick_all_fine(False{}, o, q, Law.supplied(d, ys), n, repss, fs, M.left(quick_all(False{}, o, q, Law.supplied(d, ys), n, repss, fs), quick_keeps(o, q, d, n, r), ok), l)
        case False{}:
          quick_keeps_at(o, q, d, n, r, M.right(quick_all(False{}, o, q, Law.supplied(d, ys), n, repss, fs), quick_keeps(o, q, d, n, r), ok), rs, g)

# Law.keeps itself, from something that holds at every rate on offer.
law keeps_if:
  for +o: Law.Order
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for all: @rs:+List<Rate.Rate> -> M.Yes(Law.offers(d, rs, M.split(q, Nat.sub(n, 1n)))) -> keeps_at(o, q, d, n, rs)
  Law.keeps(o, q, d, n)

def keeps_if(o, q, d, n, all):
  all

# ---- Smaller requests and more copies ----

# What one copy does at rate r, n copies do at rate n r, and so at any less.
def more(+n: Nat, +a: Nat, +d: Nat, +t: Nat, +m: Nat, +c: Nat,
  +h: T.Le(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(d, 1n), m), c))) ->
    T.Le(Nat.mul(Nat.mul(n, a), t), Nat.add(Nat.mul(d, Nat.mul(n, m)), Nat.mul(n, c))):
  +h2 = {(%A.mul_one(d) : T.Le(Nat.mul(a, t), Nat.add(Nat.mul(_, m), c))
      h) : T.Le(Nat.mul(a, t), Nat.add(Nat.mul(d, m), c))}
  %Equal.sym(Nat, Nat.mul(Nat.mul(n, a), t), Nat.mul(n, Nat.mul(a, t)), A.mul_assoc(n, a, t)) :
    T.Le(_, Nat.add(Nat.mul(d, Nat.mul(n, m)), Nat.mul(n, c)))
  %Rate.mul_left(n, d, m) : T.Le(Nat.mul(n, Nat.mul(a, t)), Nat.add(_, Nat.mul(n, c)))
  %A.mul_add(n, Nat.mul(d, m), c) : T.Le(Nat.mul(n, Nat.mul(a, t)), _)
  A.mul_le_mul_l(n, Nat.mul(a, t), Nat.add(Nat.mul(d, m), c), h2)

def many_copies(~S: Data, ~step: S -> S, ~out: S -> Nat, r: Rate.Rate, +s: S, +n: Nat,
  claim: C.sustained(~S, ~step, ~out, Rate.num(r), Nat.mul(Rate.den(r), 1n), s)) -> Service.delivers(~S, ~step, ~out, Rate.scale(n, r), s, n):
  match r:
    case Rate.Rate{+a, +e}:
      (+c, all) = claim
      (Nat.mul(n, c), +t =>
        (%Equal.sym(Nat, Service.fleet_made(~S, ~step, ~out, t, Service.copies(S, n, s)), Nat.mul(n, C.made(~S, ~step, ~out, t, s)),
           Service.copies_made(~S, ~step, ~out, t, n, s)) :
           I.covers(Nat.mul(Nat.mul(n, a), t), Nat.add(Nat.mul(1n+e, _), Nat.mul(n, c)))
         T.as_covers(Nat.mul(Nat.mul(n, a), t), Nat.add(Nat.mul(1n+e, Nat.mul(n, C.made(~S, ~step, ~out, t, s))), Nat.mul(n, c)),
           more(n, a, 1n+e, t, C.made(~S, ~step, ~out, t, s), c,
             T.as_le(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(1n+e, 1n), C.made(~S, ~step, ~out, t, s)), c), all(t))))))

def more_copies(~S: Data, ~step: S -> S, ~out: S -> Nat, +r: Rate.Rate, +s: S, +n: Nat,
  claim: Service.delivers(~S, ~step, ~out, r, s, 1n)) -> Service.delivers(~S, ~step, ~out, Rate.scale(n, r), s, n):
  many_copies(~S, ~step, ~out, r, s, n, Service.one_delivers(~S, ~step, ~out, r, s, 1n, claim))

def tick_scale(+n: Nat, r: Rate.Rate) -> {Rate.per_tick(Rate.scale(n, r)) == Rate.scale(n, Rate.per_tick(r)) : Rate.Rate}:
  match r:
    case Rate.Rate{a, +p}:
      {==}

def labour_scale(+n: Nat, w: Rate.Rate) -> {T.labour(Rate.scale(n, w)) == Rate.scale(n, T.labour(w)) : Rate.Rate}:
  match w:
    case Rate.Rate{+a, +p}:
      Equal.cong(Nat, Rate.Rate, x => Rate.Rate{x, p}, Nat.mul(40n, Nat.mul(n, a)), Nat.mul(n, Nat.mul(40n, a)), Rate.mul_left(40n, n, a))

def delivers_more(+x: B.Live, +q: Rate.Request, +q2: Rate.Request, +n: Nat, +le: Rate.Le(T.wanted_of(q2), Rate.scale(n, T.wanted_of(q))),
  claim: Law.delivers(x, q, 1n)) -> Law.delivers(x, q2, n):
  +w = {T.wanted_of(q) : Rate.Rate}
  +w2 = {T.wanted_of(q2) : Rate.Rate}
  Service.delivers_less(~B.Live, ~B.step, ~B.silicon, Rate.scale(n, Rate.per_tick(w)), Rate.per_tick(w2), x, n,
    (%tick_scale(n, w) : Rate.Le(Rate.per_tick(w2), _)
     Service.per_tick_mono(w2, Rate.scale(n, w), le)),
    more_copies(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(w), x, n, claim))

def busy_more(+x: B.Live, +q: Rate.Request, +q2: Rate.Request, +n: Nat, +le: Rate.Le(T.wanted_of(q2), Rate.scale(n, T.wanted_of(q))),
  claim: Law.busy(x, q, 1n)) -> Law.busy(x, q2, n):
  +w = {T.wanted_of(q) : Rate.Rate}
  +w2 = {T.wanted_of(q2) : Rate.Rate}
  Service.delivers_less(~B.Live, ~B.step, ~(y => T.work_on(~B.Live, ~B.step, ~Law.dial, y)), Rate.scale(n, Rate.per_tick(T.labour(w))), Rate.per_tick(T.labour(w2)), x, n,
    (%tick_scale(n, T.labour(w)) : Rate.Le(Rate.per_tick(T.labour(w2)), _)
     Service.per_tick_mono(T.labour(w2), Rate.scale(n, T.labour(w)),
       (%labour_scale(n, w) : Rate.Le(T.labour(w2), _)
        Rate.scale_mono(40n, w2, Rate.scale(n, w), le)))),
    more_copies(~B.Live, ~B.step, ~(y => T.work_on(~B.Live, ~B.step, ~Law.dial, y)), Rate.per_tick(T.labour(w)), x, n, claim))

def both_more(+x: B.Live, +y: B.Live, +q: Rate.Request, +q2: Rate.Request, +n: Nat, +le: Rate.Le(T.wanted_of(q2), Rate.scale(n, T.wanted_of(q))),
  h: Law.delivers(x, q, 1n) & Law.busy(y, q, 1n)) -> Law.delivers(x, q2, n) & Law.busy(y, q2, n):
  (a, b) = h
  (delivers_more(x, q, q2, n, le, a), busy_more(y, q, q2, n, le, b))

# One copy that keeps working at the rates rs for the request q shows it for n
# copies and every request of at most n times q, for designs that differ in the
# inlets' own rates only. With q the full rate of a print this settles every
# request that the print serves, at the rates rs.
law keeps_less:
  for +o: Law.Order
  for +q: Rate.Request
  for +q2: Rate.Request
  for +d: B.Design
  for +d2: B.Design
  for +n: Nat
  for +rs: +List<Rate.Rate>
  for +le: Rate.Le(T.wanted_of(q2), Rate.scale(n, T.wanted_of(q)))
  for +same: {Law.supplied(d, rs) == Law.supplied(d2, rs) : B.Design}
  for claim: keeps_at(o, q, d, 1n, rs)
  keeps_at(o, q2, d2, n, rs)

def keeps_less(o, q, q2, d, d2, n, rs, le, same, claim):
  %same : @l:B.Luck -> Law.delivers(Law.start(o, B.Job{_, M.Nominal{}, l}), q2, n) & Law.busy(Law.start(o, B.Job{_, M.Float{}, l}), q2, n)
  +l => both_more(Law.start(o, B.Job{Law.supplied(d, rs), M.Nominal{}, l}), Law.start(o, B.Job{Law.supplied(d, rs), M.Float{}, l}), q, q2, n, le, claim(l))

# ---- Prints that stop ----

# At the rates rs, which may be offered, and with the luck l, the Nominal run
# is back after p + 1 ticks and makes too little.
def stops(+o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +rs: +List<Rate.Rate>, +l: B.Luck, +i: Nat, +p: Nat) -> Bool:
  Law.offers(d, rs, M.split(q, Nat.sub(n, 1n))) && starving(Law.start(o, B.Job{Law.supplied(d, rs), M.Nominal{}, l}), q, n, i, p)

def first_half(-A: Type, -Z: Type, h: A & Z) -> A:
  (a, z) = h
  a

law stops_fails:
  for +o: Law.Order
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +rs: +List<Rate.Rate>
  for +l: B.Luck
  for +i: Nat
  for +p: Nat
  for +ok: M.Yes(stops(o, q, d, n, rs, l, i, p))
  Law.keeps(o, q, d, n) -> Empty

def stops_fails(o, q, d, n, rs, l, i, p, ok):
  +a = {Law.offers(d, rs, M.split(q, Nat.sub(n, 1n))) : Bool}
  +x = {Law.start(o, B.Job{Law.supplied(d, rs), M.Nominal{}, l}) : B.Live}
  keeps => starving_stops(x, q, n, i, p, M.right(a, starving(x, q, n, i, p), ok),
    first_half(Law.delivers(x, q, n), Law.busy(Law.start(o, B.Job{Law.supplied(d, rs), M.Float{}, l}), q, n), keeps(rs, M.left(a, starving(x, q, n, i, p), ok), l)))

# The Float run is back after p + 1 ticks and its smelters do less than the
# labour of q.
def slacking(+x: B.Live, +q: Rate.Request, +n: Nat, +i: Nat, +p: Nat) -> Bool:
  back(x, i, p) && Bool.not(hard(x, labour_of(q), n, i, p))

law slacking_stops:
  for +x: B.Live
  for +q: Rate.Request
  for +n: Nat
  for +i: Nat
  for +p: Nat
  for +ok: M.Yes(slacking(x, q, n, i, p))
  Law.busy(x, q, n) -> Empty

def slacking_stops(x, q, n, i, p, ok):
  +r = {labour_of(q) : Rate.Rate}
  +b = {hard(x, r, n, i, p) : Bool}
  claim => Service.not_deliver(~B.Live, ~B.step, ~(y => T.work_on(~B.Live, ~B.step, ~Law.dial, y)), r, n, x, i, 1n+p, returns(x, i, p, M.left(back(x, i, p), Bool.not(b), ok)),
    Service.silicon_of(B.Live, Service.head(~B.Live, ~shift, i, x)), Service.silicon_of(B.Live, shift_round(x, i, p)),
    Service.silicon_ok(~B.Live, ~B.step, ~(y => T.work_on(~B.Live, ~B.step, ~Law.dial, y)), ~(y => T.nought(~B.Live, y)), ~(y => T.nought(~B.Live, y)), ~shift, ~shifts, i, 1n+p, x),
    T.no_of(b, M.right(back(x, i, p), Bool.not(b), ok)), claim)

# What shows that a start fails: the Nominal loop makes too little silicon, or
# the Float loop does too little work.
type Miss is Data:
  Short{i: Nat, p: Nat}
  Slack{j: Nat, r: Nat}

def misses(+o: Law.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, m: Miss) -> Bool:
  match m:
    case Short{i, p}:
      starving(Law.start(o, B.Job{d, M.Nominal{}, l}), q, n, i, p)
    case Slack{j, r}:
      slacking(Law.start(o, B.Job{d, M.Float{}, l}), q, n, j, r)

def second_half(-A: Type, -Z: Type, h: A & Z) -> Z:
  (a, z) = h
  z

law misses_stops:
  for +o: Law.Order
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +l: B.Luck
  for m: Miss
  for +ok: M.Yes(misses(o, q, d, n, l, m))
  Law.delivers(Law.start(o, B.Job{d, M.Nominal{}, l}), q, n) & Law.busy(Law.start(o, B.Job{d, M.Float{}, l}), q, n) -> Empty

def misses_stops(o, q, d, n, l, m, ok):
  match m:
    case Short{+i, +p}:
      h => starving_stops(Law.start(o, B.Job{d, M.Nominal{}, l}), q, n, i, p, ok,
        first_half(Law.delivers(Law.start(o, B.Job{d, M.Nominal{}, l}), q, n), Law.busy(Law.start(o, B.Job{d, M.Float{}, l}), q, n), h))
    case Slack{+j, +r}:
      h => slacking_stops(Law.start(o, B.Job{d, M.Float{}, l}), q, n, j, r, ok,
        second_half(Law.delivers(Law.start(o, B.Job{d, M.Nominal{}, l}), q, n), Law.busy(Law.start(o, B.Job{d, M.Float{}, l}), q, n), h))

def silicon_part(+x: B.Live, q: Rate.Request, +n: Nat, h: Law.serves(x, q, n)) -> Law.delivers(x, q, n):
  match q:
    case Rate.Request{+w, +c, +s}:
      (a, z) = h
      a

# One bad start refutes Law.runs.
law misses_runs:
  for +o: Law.Order
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +l: B.Luck
  for +m: Miss
  for +ok: M.Yes(misses(o, q, d, n, l, m))
  Law.runs(o, q, d, n) -> Empty

def served_part(+x: B.Live, +y: B.Live, +q: Rate.Request, +n: Nat, h: Law.serves(x, q, n) & Law.busy(y, q, n)) -> Law.delivers(x, q, n) & Law.busy(y, q, n):
  (a, b) = h
  (silicon_part(x, q, n, a), b)

def misses_runs(o, q, d, n, l, m, ok):
  runs => misses_stops(o, q, d, n, l, m, ok,
    served_part(Law.start(o, B.Job{d, M.Nominal{}, l}), Law.start(o, B.Job{d, M.Float{}, l}), q, n, runs(l)))

# One bad start at rates on offer refutes Law.keeps.
law misses_keeps:
  for +o: Law.Order
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +rs: +List<Rate.Rate>
  for +l: B.Luck
  for +m: Miss
  for +on: M.Yes(Law.offers(d, rs, M.split(q, Nat.sub(n, 1n))))
  for +ok: M.Yes(misses(o, q, Law.supplied(d, rs), n, l, m))
  Law.keeps(o, q, d, n) -> Empty

def misses_keeps(o, q, d, n, rs, l, m, on, ok):
  keeps => misses_stops(o, q, Law.supplied(d, rs), n, l, m, ok, keeps(rs, on, l))
