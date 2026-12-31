import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Swap.bend as Sw

# Two neighbours in the file change numbers, z and z + 1. e_X makes that change in
# a value of type X: in every block number it holds, and in the places of the lists
# of parts and cells. same_f says that f commutes with it, keep_f that the list of
# cells still has both places. same_step and keep_step at the end are about a tick.
# Written by explore/rename/make.py; what needs more than following the function's
# cases is from explore/rename/hand.bend.

# Whom a router took its item from; nobody, 0, when it holds none.
def giver(z: Nat, item: Maybe<&2, M.Item>, from: Nat) -> Nat:
  match item:
    case None{}:
      from
    case Some{i}:
      Sw.no(z, from)

# A gate that hands on knows its own number.
def known(part: Maybe<&2, B.Part>, me: Maybe<&2, Nat>) -> Bool:
  match part me:
    case None{} me:
      True{}
    case Some{p} Some{k}:
      True{}
    case Some{p} None{}:
      False{}

def known_some(part: Maybe<&2, B.Part>, k: Nat) -> M.Yes(known(part, Some{k})):
  match part:
    case None{}:
      {==}
    case Some{p}:
      {==}

def known_at(+parts: +List<B.Part>, me: Maybe<&2, Nat>) -> M.Yes(known(B.part_at(parts, me), me)):
  match me:
    case None{}:
      {==}
    case Some{+k}:
      known_some(List.get(&2, B.Part, parts, k), k)

def fitsL_Cell(z: Nat, cells: +List<B.Cell>) -> Bool:
  Sw.fits(z, B.Cell, cells)

def fitsL_Part(z: Nat, parts: +List<B.Part>) -> Bool:
  Sw.fits(z, B.Part, parts)

def fits_Work(z: Nat, w: B.Work) -> Bool:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      fitsL_Cell(z, cells)

def fitsM_Work(z: Nat, w: Maybe<&2, B.Work>) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      fits_Work(z, v)

def fits_Moved(z: Nat, r: B.Moved) -> Bool:
  match r:
    case B.Moved{c, w}:
      fits_Work(z, w)

def fits_Passed(z: Nat, r: B.Passed) -> Bool:
  match r:
    case B.Passed{c, w}:
      fits_Work(z, w)

def fits_Sent(z: Nat, r: B.Sent) -> Bool:
  match r:
    case B.Sent{k, i, w}:
      fits_Work(z, w)

def fitsM_Sent(z: Nat, r: Maybe<&2, B.Sent>) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{s}:
      fits_Sent(z, s)

def fits_Fill(z: Nat, r: B.Fill) -> Bool:
  match r:
    case B.Fill{l, c, w}:
      fits_Work(z, w)

def fits_Pour(z: Nat, r: B.Pour) -> Bool:
  match r:
    case B.Pour{l, c, s, w}:
      fits_Work(z, w)

def fits_State(z: Nat, r: B.State) -> Bool:
  match r:
    case B.State{cells, order, levels, clock, warm, fault}:
      fitsL_Cell(z, cells)

def fits_After(z: Nat, r: B.After) -> Bool:
  match r:
    case B.After{s, report}:
      fits_State(z, s)

def fits_Plant(z: Nat, r: B.Plant) -> Bool:
  match r:
    case B.Plant{parts, feeds}:
      fitsL_Part(z, parts)

def fits_Live(+z: Nat, r: B.Live) -> Bool:
  match r:
    case B.Live{m, s}:
      fits_Plant(z, m) && fits_State(z, s)

def eM_Nat(z: Nat, x: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{Sw.no(z, y)}

def e_Partner(+z: Nat, x: B.Partner) -> B.Partner:
  match x:
    case B.Partner{to, dir, used}:
      B.Partner{Sw.no(z, to), dir, used}

def eL_Partner(+z: Nat, xs: +List<B.Partner>) -> +List<B.Partner>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Partner(z, x) <> eL_Partner(z, r)

def e_Cell(+z: Nat, x: B.Cell) -> B.Cell:
  match x:
    case B.Belt{load, low, nap}:
      B.Belt{load, low, nap}
    case B.Smelt{coal, sand, made, progress, turn}:
      B.Smelt{coal, sand, made, progress, turn}
    case B.Held{+item, from, gate, age, sand, coal, silicon}:
      B.Held{item, giver(z, item, from), gate, age, sand, coal, silicon}
    case B.Lanes{seen, e, n, w, s}:
      B.Lanes{seen, e, n, w, s}
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      B.Stock{sand, coal, silicon, take, turn, buffer, count, had}
    case B.Flips{e, n, w, s}:
      B.Flips{e, n, w, s}
    case B.Lift{timer, last, partners}:
      B.Lift{timer, last, eL_Partner(z, partners)}
    case B.Tray{last, count, full, cool, warm, turn}:
      B.Tray{last, count, full, cool, warm, turn}
    case B.Still{}:
      B.Still{}

def each_Cell(+z: Nat, xs: +List<B.Cell>) -> +List<B.Cell>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Cell(z, x) <> each_Cell(z, r)

# The places too.
def eL_Cell(+z: Nat, xs: +List<B.Cell>) -> +List<B.Cell>:
  Sw.at(z, B.Cell, each_Cell(z, xs))

def each_fits_Cell(z: Nat, +y: Nat, xs: +List<B.Cell>) -> {Sw.fits(z, B.Cell, each_Cell(y, xs)) == Sw.fits(z, B.Cell, xs) : Bool}:
  match z xs:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n+z Con{a, r}:
      each_fits_Cell(z, y, r)

def e_Way(+z: Nat, x: B.Way) -> B.Way:
  match x:
    case B.Way{to, dir}:
      B.Way{Sw.no(z, to), dir}

def eL_Way(+z: Nat, xs: +List<B.Way>) -> +List<B.Way>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Way(z, x) <> eL_Way(z, r)

def e_Four(+z: Nat, x: B.Four) -> B.Four:
  match x:
    case B.Four{e, n, w, s}:
      B.Four{eM_Nat(z, e), eM_Nat(z, n), eM_Nat(z, w), eM_Nat(z, s)}

def eM_Way(z: Nat, x: Maybe<&2, B.Way>) -> Maybe<&2, B.Way>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Way(z, y)}

def e_Part(+z: Nat, x: B.Part) -> B.Part:
  match x:
    case B.Track{speed, armored, rot, front, aligned}:
      B.Track{speed, armored, rot, eM_Nat(z, front), aligned}
    case B.Oven{powered, gain, full, near}:
      B.Oven{powered, gain, full, eL_Way(z, near)}
    case B.Hub{near}:
      B.Hub{eL_Way(z, near)}
    case B.Cross{near}:
      B.Cross{e_Four(z, near)}
    case B.Span{phase, powered, to, open, near}:
      B.Span{phase, powered, eM_Way(z, to), open, eL_Way(z, near)}
    case B.Gate{kind, item, near}:
      B.Gate{kind, item, e_Four(z, near)}
    case B.Lifter{item, unit, full}:
      B.Lifter{item, unit, full}
    case B.Stack{dock, front, near}:
      B.Stack{dock, eM_Nat(z, front), eL_Way(z, near)}
    case B.Sink{}:
      B.Sink{}
    case B.Fixed{}:
      B.Fixed{}

def each_Part(+z: Nat, xs: +List<B.Part>) -> +List<B.Part>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Part(z, x) <> each_Part(z, r)

# The places too.
def eL_Part(+z: Nat, xs: +List<B.Part>) -> +List<B.Part>:
  Sw.at(z, B.Part, each_Part(z, xs))

def each_fits_Part(z: Nat, +y: Nat, xs: +List<B.Part>) -> {Sw.fits(z, B.Part, each_Part(y, xs)) == Sw.fits(z, B.Part, xs) : Bool}:
  match z xs:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n+z Con{a, r}:
      each_fits_Part(z, y, r)

def eM_Cell(z: Nat, x: Maybe<&2, B.Cell>) -> Maybe<&2, B.Cell>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Cell(z, y)}

def each_get_Cell(+z: Nat, xs: +List<B.Cell>, k: Nat) -> {List.get(&2, B.Cell, each_Cell(z, xs), k) == eM_Cell(z, List.get(&2, B.Cell, xs, k)) : Maybe<&2, B.Cell>}:
  match xs k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+k:
      each_get_Cell(z, r, k)

def get_Cell(+z: Nat, +xs: +List<B.Cell>, +k: Nat, +h: M.Yes(Sw.fits(z, B.Cell, xs))) -> {List.get(&2, B.Cell, eL_Cell(z, xs), Sw.no(z, k)) == eM_Cell(z, List.get(&2, B.Cell, xs, k)) : Maybe<&2, B.Cell>}:
  Equal.trans(Maybe<&2, B.Cell>, List.get(&2, B.Cell, eL_Cell(z, xs), Sw.no(z, k)), List.get(&2, B.Cell, each_Cell(z, xs), k), eM_Cell(z, List.get(&2, B.Cell, xs, k)),
    Sw.get_at(z, B.Cell, each_Cell(z, xs), k, %Equal.sym(Bool, Sw.fits(z, B.Cell, each_Cell(z, xs)), Sw.fits(z, B.Cell, xs), each_fits_Cell(z, z, xs)) : M.Yes(_)
      h), each_get_Cell(z, xs, k))

def each_len_Cell(+z: Nat, xs: +List<B.Cell>) -> {List.length(&2, B.Cell, each_Cell(z, xs)) == List.length(&2, B.Cell, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, B.Cell, each_Cell(z, r)), List.length(&2, B.Cell, r), each_len_Cell(z, r))

def len_Cell(+z: Nat, +xs: +List<B.Cell>) -> {List.length(&2, B.Cell, eL_Cell(z, xs)) == List.length(&2, B.Cell, xs) : Nat}:
  Equal.trans(Nat, List.length(&2, B.Cell, eL_Cell(z, xs)), List.length(&2, B.Cell, each_Cell(z, xs)), List.length(&2, B.Cell, xs), Sw.len_at(z, B.Cell, each_Cell(z, xs)), each_len_Cell(z, xs))

def each_set_Cell(+z: Nat, xs: +List<B.Cell>, k: Nat, +v: B.Cell) -> {List.set(&2, B.Cell, each_Cell(z, xs), k, e_Cell(z, v)) == each_Cell(z, List.set(&2, B.Cell, xs, k, v)) : +List<B.Cell>}:
  match xs k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{+x, +r} 1n++k:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, t => e_Cell(z, x) <> t, List.set(&2, B.Cell, each_Cell(z, r), k, e_Cell(z, v)), each_Cell(z, List.set(&2, B.Cell, r, k, v)), each_set_Cell(z, r, k, v))

def set_Cell(+z: Nat, +xs: +List<B.Cell>, +k: Nat, +v: B.Cell, +h: M.Yes(Sw.fits(z, B.Cell, xs))) -> {List.set(&2, B.Cell, eL_Cell(z, xs), Sw.no(z, k), e_Cell(z, v)) == eL_Cell(z, List.set(&2, B.Cell, xs, k, v)) : +List<B.Cell>}:
  Equal.trans(+List<B.Cell>, List.set(&2, B.Cell, eL_Cell(z, xs), Sw.no(z, k), e_Cell(z, v)), Sw.at(z, B.Cell, List.set(&2, B.Cell, each_Cell(z, xs), k, e_Cell(z, v))), eL_Cell(z, List.set(&2, B.Cell, xs, k, v)),
    Sw.set_at(z, B.Cell, each_Cell(z, xs), k, e_Cell(z, v), %Equal.sym(Bool, Sw.fits(z, B.Cell, each_Cell(z, xs)), Sw.fits(z, B.Cell, xs), each_fits_Cell(z, z, xs)) : M.Yes(_)
      h),
    Equal.cong(+List<B.Cell>, +List<B.Cell>, t => Sw.at(z, B.Cell, t), List.set(&2, B.Cell, each_Cell(z, xs), k, e_Cell(z, v)), each_Cell(z, List.set(&2, B.Cell, xs, k, v)), each_set_Cell(z, xs, k, v)))

def eM_Part(z: Nat, x: Maybe<&2, B.Part>) -> Maybe<&2, B.Part>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Part(z, y)}

def each_get_Part(+z: Nat, xs: +List<B.Part>, k: Nat) -> {List.get(&2, B.Part, each_Part(z, xs), k) == eM_Part(z, List.get(&2, B.Part, xs, k)) : Maybe<&2, B.Part>}:
  match xs k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+k:
      each_get_Part(z, r, k)

def get_Part(+z: Nat, +xs: +List<B.Part>, +k: Nat, +h: M.Yes(Sw.fits(z, B.Part, xs))) -> {List.get(&2, B.Part, eL_Part(z, xs), Sw.no(z, k)) == eM_Part(z, List.get(&2, B.Part, xs, k)) : Maybe<&2, B.Part>}:
  Equal.trans(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(z, xs), Sw.no(z, k)), List.get(&2, B.Part, each_Part(z, xs), k), eM_Part(z, List.get(&2, B.Part, xs, k)),
    Sw.get_at(z, B.Part, each_Part(z, xs), k, %Equal.sym(Bool, Sw.fits(z, B.Part, each_Part(z, xs)), Sw.fits(z, B.Part, xs), each_fits_Part(z, z, xs)) : M.Yes(_)
      h), each_get_Part(z, xs, k))

def each_len_Part(+z: Nat, xs: +List<B.Part>) -> {List.length(&2, B.Part, each_Part(z, xs)) == List.length(&2, B.Part, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, B.Part, each_Part(z, r)), List.length(&2, B.Part, r), each_len_Part(z, r))

def len_Part(+z: Nat, +xs: +List<B.Part>) -> {List.length(&2, B.Part, eL_Part(z, xs)) == List.length(&2, B.Part, xs) : Nat}:
  Equal.trans(Nat, List.length(&2, B.Part, eL_Part(z, xs)), List.length(&2, B.Part, each_Part(z, xs)), List.length(&2, B.Part, xs), Sw.len_at(z, B.Part, each_Part(z, xs)), each_len_Part(z, xs))

def e_From(+z: Nat, x: B.From) -> B.From:
  match x:
    case B.From{index, belt, inst, third, over, link}:
      B.From{Sw.no(z, index), belt, inst, third, over, link}

def same_plain(+z: Nat, +i: Nat) -> {B.plain(Sw.no(z, i)) == e_From(z, B.plain(i)) : B.From}:
  {==}

def eL_Nat(+z: Nat, xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      Sw.no(z, x) <> eL_Nat(z, r)

def e_Work(+z: Nat, x: B.Work) -> B.Work:
  match x:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      B.Work{eL_Cell(z, cells), eL_Nat(z, done), eL_Nat(z, todo), sold, wrong, lost}

def same_cells_of(+z: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> {B.cells_of(e_Work(z, w)) == eL_Cell(z, B.cells_of(w)) : +List<B.Cell>}:
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      {==}

def keep_cells_of(+z: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fitsL_Cell(z, B.cells_of(w))):
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      h_w

def same_lose(+z: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> {B.lose(e_Work(z, w)) == e_Work(z, B.lose(w)) : B.Work}:
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      {==}

def keep_lose(+z: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Work(z, B.lose(w))):
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      h_w

def same_part_at(+z: Nat, +parts: +List<B.Part>, +i: Maybe<&2, Nat>, +h_parts: M.Yes(fitsL_Part(z, parts))) -> {B.part_at(eL_Part(z, parts), eM_Nat(z, i)) == eM_Part(z, B.part_at(parts, i)) : Maybe<&2, B.Part>}:
  match i:
    case None{}:
      {==}
    case Some{+y_1}:
      get_Part(z, parts, y_1, h_parts)

def same_cell_at(+z: Nat, +cells: +List<B.Cell>, +i: Maybe<&2, Nat>, +h_cells: M.Yes(fitsL_Cell(z, cells))) -> {B.cell_at(eL_Cell(z, cells), eM_Nat(z, i)) == eM_Cell(z, B.cell_at(cells, i)) : Maybe<&2, B.Cell>}:
  match i:
    case None{}:
      {==}
    case Some{+y_1}:
      get_Cell(z, cells, y_1, h_cells)

def same_pick4(+z: Nat, +f: B.Four, +d: Game.Rot) -> {B.pick4(e_Four(z, f), d) == eM_Nat(z, B.pick4(f, d)) : Maybe<&2, Nat>}:
  match f:
    case B.Four{+e_1, +n_2, +w_3, +s_4}:
      match d:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}

def same_is_some(+z: Nat, +m: Maybe<&2, Nat>) -> {B.is_some(eM_Nat(z, m)) == B.is_some(m) : Bool}:
  match m:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_belted(+z: Nat, +l: Maybe<&2, M.Load>, +low: U32) -> {B.belted(l, low) == eM_Cell(z, B.belted(l, low)) : Maybe<&2, B.Cell>}:
  match l:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_belt_in(+z: Nat, +free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32) -> {B.belt_in(free, load, item, y, low) == eM_Cell(z, B.belt_in(free, load, item, y, low)) : Maybe<&2, B.Cell>}:
  match free:
    case True{}:
      same_belted(z, M.push(load, item, y), low)
    case False{}:
      {==}

def same_belt_take(+z: Nat, +e: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +item: M.Item, +low: U32) -> {B.belt_take(e, armored, belt, load, item, low) == eM_Cell(z, B.belt_take(e, armored, belt, load, item, low)) : Maybe<&2, B.Cell>}:
  match e:
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}
    case M.Into{+cell_1, +side_2}:
      same_belt_in(z, (M.open(low, side_2) && (Bool.not(armored) || (belt || Bool.not(side_2)))), load, item, M.entry(side_2), low)

def same_guard(+z: Nat, +ok: Bool, +c: B.Cell) -> {B.guard(ok, e_Cell(z, c)) == eM_Cell(z, B.guard(ok, c)) : Maybe<&2, B.Cell>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def same_oven_take(+z: Nat, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +item: M.Item) -> {B.oven_take(coal, sand, made, progress, turn, item) == eM_Cell(z, B.oven_take(coal, sand, made, progress, turn, item)) : Maybe<&2, B.Cell>}:
  match item:
    case M.Coal{}:
      same_guard(z, Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, progress, turn})
    case M.Sand{}:
      same_guard(z, Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, progress, turn})
    case M.Silicon{}:
      {==}

def same_index_of(+z: Nat, +f: B.From) -> {B.index_of(e_From(z, f)) == Sw.no(z, B.index_of(f)) : Nat}:
  match f:
    case B.From{+index_1, +belt_2, +inst_3, +third_4, +over_5, +link_6}:
      {==}

def same_belt_of(+z: Nat, +f: B.From) -> {B.belt_of(e_From(z, f)) == B.belt_of(f) : Bool}:
  match f:
    case B.From{+index_1, +belt_2, +inst_3, +third_4, +over_5, +link_6}:
      {==}

def same_inst_of(+z: Nat, +f: B.From) -> {B.inst_of(e_From(z, f)) == B.inst_of(f) : Bool}:
  match f:
    case B.From{+index_1, +belt_2, +inst_3, +third_4, +over_5, +link_6}:
      {==}

def same_third_of(+z: Nat, +f: B.From) -> {B.third_of(e_From(z, f)) == B.third_of(f) : Bool}:
  match f:
    case B.From{+index_1, +belt_2, +inst_3, +third_4, +over_5, +link_6}:
      {==}

def same_over_of(+z: Nat, +f: B.From) -> {B.over_of(e_From(z, f)) == B.over_of(f) : Bool}:
  match f:
    case B.From{+index_1, +belt_2, +inst_3, +third_4, +over_5, +link_6}:
      {==}

def same_link_of(+z: Nat, +f: B.From) -> {B.link_of(e_From(z, f)) == B.link_of(f) : Bool}:
  match f:
    case B.From{+index_1, +belt_2, +inst_3, +third_4, +over_5, +link_6}:
      {==}

def same_hub_take(+z: Nat, +held: Maybe<&2, M.Item>, +f: B.From, +item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> {B.hub_take(held, e_From(z, f), item, sand, coal, silicon) == eM_Cell(z, B.hub_take(held, f, item, sand, coal, silicon)) : Maybe<&2, B.Cell>}:
  match held:
    case None{}:
      %Equal.sym(Nat, B.index_of(e_From(z, f)), Sw.no(z, B.index_of(f)), same_index_of(z, f)) : {Some{B.Held{Some{item}, _, B.over_of(e_From(z, f)), 0n, sand, coal, silicon}} == eM_Cell(z, B.hub_take(None{}, f, item, sand, coal, silicon)) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, B.over_of(e_From(z, f)), B.over_of(f), same_over_of(z, f)) : {Some{B.Held{Some{item}, Sw.no(z, B.index_of(f)), _, 0n, sand, coal, silicon}} == eM_Cell(z, B.hub_take(None{}, f, item, sand, coal, silicon)) : Maybe<&2, B.Cell>}
      {==}
    case Some{+y_1}:
      {==}

def same_lane_ok(+z: Nat, +q: +List<B.Parcel>, +to: Maybe<&2, Nat>) -> {B.lane_ok(q, eM_Nat(z, to)) == B.lane_ok(q, to) : Bool}:
  %Equal.sym(Bool, B.is_some(eM_Nat(z, to)), B.is_some(to), same_is_some(z, to)) : {(Nat.is_lt(B.qlen(q), 6n) && _) == B.lane_ok(q, to) : Bool}
  {==}

def same_cross_take(+z: Nat, +near: B.Four, +seen: Bool, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +dir: Game.Rot, +item: M.Item, +tock: Bool) -> {B.cross_take(e_Four(z, near), seen, e, n, w, s, dir, item, tock) == eM_Cell(z, B.cross_take(near, seen, e, n, w, s, dir, item, tock)) : Maybe<&2, B.Cell>}:
  match dir:
    case Game.East{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near), Game.East{}), eM_Nat(z, B.pick4(near, Game.East{})), same_pick4(z, near, Game.East{})) : {B.guard(B.lane_ok(e, _), B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s}) == eM_Cell(z, B.cross_take(near, seen, e, n, w, s, Game.East{}, item, tock)) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, B.lane_ok(e, eM_Nat(z, B.pick4(near, Game.East{}))), B.lane_ok(e, B.pick4(near, Game.East{})), same_lane_ok(z, e, B.pick4(near, Game.East{}))) : {B.guard(_, B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s}) == eM_Cell(z, B.cross_take(near, seen, e, n, w, s, Game.East{}, item, tock)) : Maybe<&2, B.Cell>}
      same_guard(z, B.lane_ok(e, B.pick4(near, Game.East{})), B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s})
    case Game.North{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near), Game.North{}), eM_Nat(z, B.pick4(near, Game.North{})), same_pick4(z, near, Game.North{})) : {B.guard(B.lane_ok(n, _), B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s}) == eM_Cell(z, B.cross_take(near, seen, e, n, w, s, Game.North{}, item, tock)) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, B.lane_ok(n, eM_Nat(z, B.pick4(near, Game.North{}))), B.lane_ok(n, B.pick4(near, Game.North{})), same_lane_ok(z, n, B.pick4(near, Game.North{}))) : {B.guard(_, B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s}) == eM_Cell(z, B.cross_take(near, seen, e, n, w, s, Game.North{}, item, tock)) : Maybe<&2, B.Cell>}
      same_guard(z, B.lane_ok(n, B.pick4(near, Game.North{})), B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s})
    case Game.West{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near), Game.West{}), eM_Nat(z, B.pick4(near, Game.West{})), same_pick4(z, near, Game.West{})) : {B.guard(B.lane_ok(w, _), B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s}) == eM_Cell(z, B.cross_take(near, seen, e, n, w, s, Game.West{}, item, tock)) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, B.lane_ok(w, eM_Nat(z, B.pick4(near, Game.West{}))), B.lane_ok(w, B.pick4(near, Game.West{})), same_lane_ok(z, w, B.pick4(near, Game.West{}))) : {B.guard(_, B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s}) == eM_Cell(z, B.cross_take(near, seen, e, n, w, s, Game.West{}, item, tock)) : Maybe<&2, B.Cell>}
      same_guard(z, B.lane_ok(w, B.pick4(near, Game.West{})), B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s})
    case Game.South{}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near), Game.South{}), eM_Nat(z, B.pick4(near, Game.South{})), same_pick4(z, near, Game.South{})) : {B.guard(B.lane_ok(s, _), B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))}) == eM_Cell(z, B.cross_take(near, seen, e, n, w, s, Game.South{}, item, tock)) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, B.lane_ok(s, eM_Nat(z, B.pick4(near, Game.South{}))), B.lane_ok(s, B.pick4(near, Game.South{})), same_lane_ok(z, s, B.pick4(near, Game.South{}))) : {B.guard(_, B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))}) == eM_Cell(z, B.cross_take(near, seen, e, n, w, s, Game.South{}, item, tock)) : Maybe<&2, B.Cell>}
      same_guard(z, B.lane_ok(s, B.pick4(near, Game.South{})), B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))})

def same_not_ahead(+z: Nat, +to: Maybe<&2, B.Way>, +dir: Game.Rot) -> {B.not_ahead(eM_Way(z, to), dir) == B.not_ahead(to, dir) : Bool}:
  match to:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Way{+to_2, +dir_3}:
          {==}

def same_stock_add(+z: Nat, +item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool) -> {B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had) == e_Cell(z, B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)) : B.Cell}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_span_take(+z: Nat, +to: Maybe<&2, B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From, +item: M.Item) -> {B.span_take(eM_Way(z, to), sand, coal, silicon, take, turn, buffer, count, had, dir, e_From(z, f), item) == eM_Cell(z, B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item)) : Maybe<&2, B.Cell>}:
  %Equal.sym(Bool, B.link_of(e_From(z, f)), B.link_of(f), same_link_of(z, f)) : {B.guard((Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (_ || B.not_ahead(eM_Way(z, to), dir))), B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)) == eM_Cell(z, B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item)) : Maybe<&2, B.Cell>}
  %Equal.sym(Bool, B.not_ahead(eM_Way(z, to), dir), B.not_ahead(to, dir), same_not_ahead(z, to, dir)) : {B.guard((Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || _)), B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)) == eM_Cell(z, B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item)) : Maybe<&2, B.Cell>}
  %Equal.sym(B.Cell, B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had), e_Cell(z, B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)), same_stock_add(z, item, sand, coal, silicon, take, turn, buffer, count, had)) : {B.guard((Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir))), _) == eM_Cell(z, B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item)) : Maybe<&2, B.Cell>}
  same_guard(z, (Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir))), B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had))

def same_is_place(+z: Nat, +a: Maybe<&2, Nat>, +k: Nat) -> {B.is_place(eM_Nat(z, a), Sw.no(z, k)) == B.is_place(a, k) : Bool}:
  match a:
    case None{}:
      {==}
    case Some{+y_1}:
      Sw.eq_no(z, y_1, k)

def same_tray_in(+z: Nat, +ok: Bool, +item: M.Item, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat) -> {B.tray_in(ok, item, count, cool, warm, turn) == eM_Cell(z, B.tray_in(ok, item, count, cool, warm, turn)) : Maybe<&2, B.Cell>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def same_tray_take(+z: Nat, +dock: B.Dock, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +f: B.From, +item: M.Item) -> {B.tray_take(dock, eM_Nat(z, front), last, count, cool, warm, turn, e_From(z, f), item) == eM_Cell(z, B.tray_take(dock, front, last, count, cool, warm, turn, f, item)) : Maybe<&2, B.Cell>}:
  %Equal.sym(Nat, B.index_of(e_From(z, f)), Sw.no(z, B.index_of(f)), same_index_of(z, f)) : {B.tray_in((B.loads(dock) && (Nat.is_eq(warm, 0n) && ((Nat.is_eq(count, 0n) || B.is_item(last, item)) && (Nat.is_lt(count, 10n) && Bool.not(B.is_place(eM_Nat(z, front), _)))))), item, count, cool, warm, turn) == eM_Cell(z, B.tray_take(dock, front, last, count, cool, warm, turn, f, item)) : Maybe<&2, B.Cell>}
  %Equal.sym(Bool, B.is_place(eM_Nat(z, front), Sw.no(z, B.index_of(f))), B.is_place(front, B.index_of(f)), same_is_place(z, front, B.index_of(f))) : {B.tray_in((B.loads(dock) && (Nat.is_eq(warm, 0n) && ((Nat.is_eq(count, 0n) || B.is_item(last, item)) && (Nat.is_lt(count, 10n) && Bool.not(_))))), item, count, cool, warm, turn) == eM_Cell(z, B.tray_take(dock, front, last, count, cool, warm, turn, f, item)) : Maybe<&2, B.Cell>}
  same_tray_in(z, (B.loads(dock) && (Nat.is_eq(warm, 0n) && ((Nat.is_eq(count, 0n) || B.is_item(last, item)) && (Nat.is_lt(count, 10n) && Bool.not(B.is_place(front, B.index_of(f))))))), item, count, cool, warm, turn)

def same_take(+z: Nat, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool) -> {B.take(eM_Part(z, part), eM_Cell(z, cell), dir, e_From(z, f), item, tock) == eM_Cell(z, B.take(part, cell, dir, f, item, tock)) : Maybe<&2, B.Cell>}:
  match part:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          match cell:
            case None{}:
              {==}
            case Some{+y_7}:
              match y_7:
                case B.Belt{+load_8, +low_9, +nap_10}:
                  %Equal.sym(Bool, B.belt_of(e_From(z, f)), B.belt_of(f), same_belt_of(z, f)) : {B.belt_take(M.meet(0n, dir, rot_4), armored_3, _, load_8, item, low_9) == eM_Cell(z, B.take(Some{B.Track{speed_2, armored_3, rot_4, front_5, aligned_6}}, Some{B.Belt{load_8, low_9, nap_10}}, dir, f, item, tock)) : Maybe<&2, B.Cell>}
                  same_belt_take(z, M.meet(0n, dir, rot_4), armored_3, B.belt_of(f), load_8, item, low_9)
                case B.Smelt{+coal_11, +sand_12, +made_13, +progress_14, +turn_15}:
                  {==}
                case B.Held{+item_16, +from_17, +gate_18, +age_19, +sand_20, +coal_21, +silicon_22}:
                  {==}
                case B.Lanes{+seen_23, +e_24, +n_25, +w_26, +s_27}:
                  {==}
                case B.Stock{+sand_28, +coal_29, +silicon_30, +take_31, +turn_32, +buffer_33, +count_34, +had_35}:
                  {==}
                case B.Flips{+e_36, +n_37, +w_38, +s_39}:
                  {==}
                case B.Lift{+timer_40, +last_41, +partners_42}:
                  {==}
                case B.Tray{+last_43, +count_44, +full_45, +cool_46, +warm_47, +turn_48}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Oven{+powered_49, +gain_50, +full_51, +near_52}:
          match cell:
            case None{}:
              {==}
            case Some{+y_53}:
              match y_53:
                case B.Belt{+load_54, +low_55, +nap_56}:
                  {==}
                case B.Smelt{+coal_57, +sand_58, +made_59, +progress_60, +turn_61}:
                  same_oven_take(z, coal_57, sand_58, made_59, progress_60, turn_61, item)
                case B.Held{+item_62, +from_63, +gate_64, +age_65, +sand_66, +coal_67, +silicon_68}:
                  {==}
                case B.Lanes{+seen_69, +e_70, +n_71, +w_72, +s_73}:
                  {==}
                case B.Stock{+sand_74, +coal_75, +silicon_76, +take_77, +turn_78, +buffer_79, +count_80, +had_81}:
                  {==}
                case B.Flips{+e_82, +n_83, +w_84, +s_85}:
                  {==}
                case B.Lift{+timer_86, +last_87, +partners_88}:
                  {==}
                case B.Tray{+last_89, +count_90, +full_91, +cool_92, +warm_93, +turn_94}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Hub{+near_95}:
          match cell:
            case None{}:
              {==}
            case Some{+y_96}:
              match y_96:
                case B.Belt{+load_97, +low_98, +nap_99}:
                  {==}
                case B.Smelt{+coal_100, +sand_101, +made_102, +progress_103, +turn_104}:
                  {==}
                case B.Held{+item_105, +from_106, +gate_107, +age_108, +sand_109, +coal_110, +silicon_111}:
                  same_hub_take(z, item_105, f, item, sand_109, coal_110, silicon_111)
                case B.Lanes{+seen_112, +e_113, +n_114, +w_115, +s_116}:
                  {==}
                case B.Stock{+sand_117, +coal_118, +silicon_119, +take_120, +turn_121, +buffer_122, +count_123, +had_124}:
                  {==}
                case B.Flips{+e_125, +n_126, +w_127, +s_128}:
                  {==}
                case B.Lift{+timer_129, +last_130, +partners_131}:
                  {==}
                case B.Tray{+last_132, +count_133, +full_134, +cool_135, +warm_136, +turn_137}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Cross{+near_138}:
          match cell:
            case None{}:
              {==}
            case Some{+y_139}:
              match y_139:
                case B.Belt{+load_140, +low_141, +nap_142}:
                  {==}
                case B.Smelt{+coal_143, +sand_144, +made_145, +progress_146, +turn_147}:
                  {==}
                case B.Held{+item_148, +from_149, +gate_150, +age_151, +sand_152, +coal_153, +silicon_154}:
                  {==}
                case B.Lanes{+seen_155, +e_156, +n_157, +w_158, +s_159}:
                  same_cross_take(z, near_138, seen_155, e_156, n_157, w_158, s_159, dir, item, tock)
                case B.Stock{+sand_160, +coal_161, +silicon_162, +take_163, +turn_164, +buffer_165, +count_166, +had_167}:
                  {==}
                case B.Flips{+e_168, +n_169, +w_170, +s_171}:
                  {==}
                case B.Lift{+timer_172, +last_173, +partners_174}:
                  {==}
                case B.Tray{+last_175, +count_176, +full_177, +cool_178, +warm_179, +turn_180}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Span{+phase_181, +powered_182, +to_183, +open_184, +near_185}:
          match cell:
            case None{}:
              {==}
            case Some{+y_186}:
              match y_186:
                case B.Belt{+load_187, +low_188, +nap_189}:
                  {==}
                case B.Smelt{+coal_190, +sand_191, +made_192, +progress_193, +turn_194}:
                  {==}
                case B.Held{+item_195, +from_196, +gate_197, +age_198, +sand_199, +coal_200, +silicon_201}:
                  {==}
                case B.Lanes{+seen_202, +e_203, +n_204, +w_205, +s_206}:
                  {==}
                case B.Stock{+sand_207, +coal_208, +silicon_209, +take_210, +turn_211, +buffer_212, +count_213, +had_214}:
                  same_span_take(z, to_183, sand_207, coal_208, silicon_209, take_210, turn_211, buffer_212, count_213, had_214, dir, f, item)
                case B.Flips{+e_215, +n_216, +w_217, +s_218}:
                  {==}
                case B.Lift{+timer_219, +last_220, +partners_221}:
                  {==}
                case B.Tray{+last_222, +count_223, +full_224, +cool_225, +warm_226, +turn_227}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Gate{+kind_228, +item_229, +near_230}:
          {==}
        case B.Lifter{+item_231, +unit_232, +full_233}:
          {==}
        case B.Stack{+dock_234, +front_235, +near_236}:
          match cell:
            case None{}:
              {==}
            case Some{+y_237}:
              match y_237:
                case B.Belt{+load_238, +low_239, +nap_240}:
                  {==}
                case B.Smelt{+coal_241, +sand_242, +made_243, +progress_244, +turn_245}:
                  {==}
                case B.Held{+item_246, +from_247, +gate_248, +age_249, +sand_250, +coal_251, +silicon_252}:
                  {==}
                case B.Lanes{+seen_253, +e_254, +n_255, +w_256, +s_257}:
                  {==}
                case B.Stock{+sand_258, +coal_259, +silicon_260, +take_261, +turn_262, +buffer_263, +count_264, +had_265}:
                  {==}
                case B.Flips{+e_266, +n_267, +w_268, +s_269}:
                  {==}
                case B.Lift{+timer_270, +last_271, +partners_272}:
                  {==}
                case B.Tray{+last_273, +count_274, +full_275, +cool_276, +warm_277, +turn_278}:
                  same_tray_take(z, dock_234, front_235, last_273, count_274, cool_276, warm_277, turn_278, f, item)
                case B.Still{}:
                  {==}
        case B.Sink{}:
          {==}
        case B.Fixed{}:
          {==}

def same_target(+z: Nat, +near: B.Four, +p: B.Pick) -> {B.target(e_Four(z, near), p) == eM_Nat(z, B.target(near, p)) : Maybe<&2, Nat>}:
  match p:
    case B.Stay{}:
      {==}
    case B.Go{+turn_1, +flip_2}:
      same_pick4(z, near, turn_1)

def onward_some(z: Nat, me: Maybe<&2, Nat>, +kind: B.Valve, +f: B.From, +p: B.Part, h: M.Yes(known(Some{p}, me))) ->
    {B.onward(eM_Nat(z, me), kind, e_From(z, f)) == e_From(z, B.onward(me, kind, f)) : B.From}:
  match me f:
    case Some{k} B.From{index, belt, inst, third, over, link}:
      {==}
    case None{} +f:
      Empty.absurd({B.onward(None{}, kind, e_From(z, f)) == e_From(z, B.onward(None{}, kind, f)) : B.From}, M.clash(h))

def same_taken(+z: Nat, +c: Maybe<&2, B.Cell>) -> {B.taken(eM_Cell(z, c)) == B.taken(c) : Bool}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def same_accepts(+z: Nat, +fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_cells: M.Yes(fitsL_Cell(z, cells)), +kn: M.Yes(known(part, me))) -> {B.accepts(fuel, eL_Part(z, parts), eL_Cell(z, cells), eM_Nat(z, me), eM_Part(z, part), eM_Cell(z, cell), dir, e_From(z, f), item) == B.accepts(fuel, parts, cells, me, part, cell, dir, f, item) : Bool}:
  match fuel:
    case 0n:
      {==}
    case 1n++n_1:
      match part:
        case None{}:
          %Equal.sym(Maybe<&2, B.Cell>, B.take(None{}, eM_Cell(z, cell), dir, e_From(z, f), item, False{}), eM_Cell(z, B.take(None{}, cell, dir, f, item, False{})), same_take(z, None{}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, None{}, cell, dir, f, item) : Bool}
          same_taken(z, B.take(None{}, cell, dir, f, item, False{}))
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Track{speed_3, armored_4, rot_5, eM_Nat(z, front_6), aligned_7}}, eM_Cell(z, cell), dir, e_From(z, f), item, False{}), eM_Cell(z, B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{})), same_take(z, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item) : Bool}
              same_taken(z, B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{}))
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Oven{powered_8, gain_9, full_10, eL_Way(z, near_11)}}, eM_Cell(z, cell), dir, e_From(z, f), item, False{}), eM_Cell(z, B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{})), same_take(z, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item) : Bool}
              same_taken(z, B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{}))
            case B.Hub{+near_12}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Hub{eL_Way(z, near_12)}}, eM_Cell(z, cell), dir, e_From(z, f), item, False{}), eM_Cell(z, B.take(Some{B.Hub{near_12}}, cell, dir, f, item, False{})), same_take(z, Some{B.Hub{near_12}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Hub{near_12}}, cell, dir, f, item) : Bool}
              same_taken(z, B.take(Some{B.Hub{near_12}}, cell, dir, f, item, False{}))
            case B.Cross{+near_13}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Cross{e_Four(z, near_13)}}, eM_Cell(z, cell), dir, e_From(z, f), item, False{}), eM_Cell(z, B.take(Some{B.Cross{near_13}}, cell, dir, f, item, False{})), same_take(z, Some{B.Cross{near_13}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Cross{near_13}}, cell, dir, f, item) : Bool}
              same_taken(z, B.take(Some{B.Cross{near_13}}, cell, dir, f, item, False{}))
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Span{phase_14, powered_15, eM_Way(z, to_16), open_17, eL_Way(z, near_18)}}, eM_Cell(z, cell), dir, e_From(z, f), item, False{}), eM_Cell(z, B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, False{})), same_take(z, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item) : Bool}
              same_taken(z, B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, False{}))
            case B.Gate{+kind_19, +item_20, +near_21}:
              match cell:
                case None{}:
                  {==}
                case Some{+y_22}:
                  match y_22:
                    case B.Belt{+load_23, +low_24, +nap_25}:
                      {==}
                    case B.Smelt{+coal_26, +sand_27, +made_28, +progress_29, +turn_30}:
                      {==}
                    case B.Held{+item_31, +from_32, +gate_33, +age_34, +sand_35, +coal_36, +silicon_37}:
                      {==}
                    case B.Lanes{+seen_38, +e_39, +n_40, +w_41, +s_42}:
                      {==}
                    case B.Stock{+sand_43, +coal_44, +silicon_45, +take_46, +turn_47, +buffer_48, +count_49, +had_50}:
                      {==}
                    case B.Flips{+e_51, +n_52, +w_53, +s_54}:
                      %Equal.sym(Bool, B.third_of(e_From(z, f)), B.third_of(f), same_third_of(z, f)) : {(Bool.not(_) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), dir), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), dir)), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), dir)), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near_21), dir), eM_Nat(z, B.pick4(near_21, dir)), same_pick4(z, near_21, dir)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, cells), _), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(z, parts), eM_Nat(z, B.pick4(near_21, dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), same_part_at(z, parts, B.pick4(near_21, dir), h_parts)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, dir)), _, B.cell_at(eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, dir))), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, dir))), eM_Cell(z, B.cell_at(cells, B.pick4(near_21, dir))), same_cell_at(z, cells, B.pick4(near_21, dir), h_cells)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(B.From, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), e_From(z, B.onward(me, kind_19, f)), onward_some(z, me, kind_19, f, B.Gate{kind_19, item_20, near_21}, kn)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(z, B.cell_at(cells, B.pick4(near_21, dir))), dir, _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), _, item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(z, B.cell_at(cells, B.pick4(near_21, dir))), dir, e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), same_accepts(z, n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item, h_parts, h_cells, known_at(parts, B.pick4(near_21, dir)))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near_21), B.right(dir)), eM_Nat(z, B.pick4(near_21, B.right(dir))), same_pick4(z, near_21, B.right(dir))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, cells), _), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(z, parts), eM_Nat(z, B.pick4(near_21, B.right(dir)))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.right(dir)))), same_part_at(z, parts, B.pick4(near_21, B.right(dir)), h_parts)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, B.right(dir))), _, B.cell_at(eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, B.right(dir)))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, B.right(dir)))), eM_Cell(z, B.cell_at(cells, B.pick4(near_21, B.right(dir)))), same_cell_at(z, cells, B.pick4(near_21, B.right(dir)), h_cells)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, B.right(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, B.right(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.right(dir)))), eM_Cell(z, B.cell_at(cells, B.pick4(near_21, B.right(dir)))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), same_accepts(z, n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item, h_parts, h_cells, known_at(parts, B.pick4(near_21, B.right(dir))))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, cells), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near_21), B.left(dir)), eM_Nat(z, B.pick4(near_21, B.left(dir))), same_pick4(z, near_21, B.left(dir))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, cells), _), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(z, parts), eM_Nat(z, B.pick4(near_21, B.left(dir)))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.left(dir)))), same_part_at(z, parts, B.pick4(near_21, B.left(dir)), h_parts)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, B.left(dir))), _, B.cell_at(eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, B.left(dir)))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, B.left(dir)))), eM_Cell(z, B.cell_at(cells, B.pick4(near_21, B.left(dir)))), same_cell_at(z, cells, B.pick4(near_21, B.left(dir)), h_cells)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, B.left(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, cells), eM_Nat(z, B.pick4(near_21, B.left(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.left(dir)))), eM_Cell(z, B.cell_at(cells, B.pick4(near_21, B.left(dir)))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), same_accepts(z, n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item, h_parts, h_cells, known_at(parts, B.pick4(near_21, B.left(dir))))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      {==}
                    case B.Lift{+timer_55, +last_56, +partners_57}:
                      {==}
                    case B.Tray{+last_58, +count_59, +full_60, +cool_61, +warm_62, +turn_63}:
                      {==}
                    case B.Still{}:
                      {==}
            case B.Lifter{+item_64, +unit_65, +full_66}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, eM_Cell(z, cell), dir, e_From(z, f), item, False{}), eM_Cell(z, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{})), same_take(z, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item) : Bool}
              same_taken(z, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{}))
            case B.Stack{+dock_67, +front_68, +near_69}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Stack{dock_67, eM_Nat(z, front_68), eL_Way(z, near_69)}}, eM_Cell(z, cell), dir, e_From(z, f), item, False{}), eM_Cell(z, B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{})), same_take(z, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item) : Bool}
              same_taken(z, B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{}))
            case B.Sink{}:
              {==}
            case B.Fixed{}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Fixed{}}, eM_Cell(z, cell), dir, e_From(z, f), item, False{}), eM_Cell(z, B.take(Some{B.Fixed{}}, cell, dir, f, item, False{})), same_take(z, Some{B.Fixed{}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Fixed{}}, cell, dir, f, item) : Bool}
              same_taken(z, B.take(Some{B.Fixed{}}, cell, dir, f, item, False{}))

def same_asleep(+z: Nat, +c: Maybe<&2, B.Cell>) -> {B.asleep(eM_Cell(z, c)) == B.asleep(c) : Bool}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Belt{+load_2, +low_3, +nap_4}:
          {==}
        case B.Smelt{+coal_5, +sand_6, +made_7, +progress_8, +turn_9}:
          {==}
        case B.Held{+item_10, +from_11, +gate_12, +age_13, +sand_14, +coal_15, +silicon_16}:
          {==}
        case B.Lanes{+seen_17, +e_18, +n_19, +w_20, +s_21}:
          {==}
        case B.Stock{+sand_22, +coal_23, +silicon_24, +take_25, +turn_26, +buffer_27, +count_28, +had_29}:
          {==}
        case B.Flips{+e_30, +n_31, +w_32, +s_33}:
          {==}
        case B.Lift{+timer_34, +last_35, +partners_36}:
          {==}
        case B.Tray{+last_37, +count_38, +full_39, +cool_40, +warm_41, +turn_42}:
          {==}
        case B.Still{}:
          {==}

def app_Nat(+z: Nat, xs: +List<Nat>, +ys: +List<Nat>) -> {List.append(&2, Nat, eL_Nat(z, xs), eL_Nat(z, ys)) == eL_Nat(z, List.append(&2, Nat, xs, ys)) : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.cong(+List<Nat>, +List<Nat>, t => Sw.no(z, x) <> t, List.append(&2, Nat, eL_Nat(z, r), eL_Nat(z, ys)), eL_Nat(z, List.append(&2, Nat, r, ys)), app_Nat(z, r, ys))

def rev_Nat(+z: Nat, xs: +List<Nat>, +acc: +List<Nat>) -> {List.reverse.go(&2, Nat, eL_Nat(z, xs), eL_Nat(z, acc)) == eL_Nat(z, List.reverse.go(&2, Nat, xs, acc)) : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, r}:
      rev_Nat(z, r, x <> acc)

def same_wake(+z: Nat, woke: Bool, +i: Nat, +todo: +List<Nat>) -> {M.wake(woke, Sw.no(z, i), eL_Nat(z, todo)) == eL_Nat(z, M.wake(woke, i, todo)) : +List<Nat>}:
  match woke:
    case True{}:
      app_Nat(z, todo, [i])
    case False{}:
      {==}

def swap_go(+z: Nat, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {M.swap.go(eL_Nat(z, t), Sw.no(z, h), eL_Nat(z, acc)) == eL_Nat(z, M.swap.go(t, h, acc)) : +List<Nat>}:
  match t:
    case Nil{}:
      Equal.cong(+List<Nat>, +List<Nat>, t => Sw.no(z, h) <> t, List.reverse(&2, Nat, eL_Nat(z, acc)), eL_Nat(z, List.reverse(&2, Nat, acc)), rev_Nat(z, acc, Nil{}))
    case Con{x, r}:
      swap_go(z, r, x, h <> acc)

def same_swap(+z: Nat, todo: +List<Nat>) -> {M.swap(eL_Nat(z, todo)) == eL_Nat(z, M.swap(todo)) : +List<Nat>}:
  match todo:
    case Nil{}:
      {==}
    case Con{h, t}:
      swap_go(z, t, h, Nil{})

def same_put(+z: Nat, +i: Nat, +c: B.Cell, +woke: Bool, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> {B.put(Sw.no(z, i), e_Cell(z, c), woke, e_Work(z, w)) == e_Work(z, B.put(i, c, woke, w)) : B.Work}:
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      %Equal.sym(+List<B.Cell>, List.set(&2, B.Cell, eL_Cell(z, cells_1), Sw.no(z, i), e_Cell(z, c)), eL_Cell(z, List.set(&2, B.Cell, cells_1, i, c)), set_Cell(z, cells_1, i, c, h_w)) : {B.Work{_, eL_Nat(z, done_2), M.wake(woke, Sw.no(z, i), eL_Nat(z, todo_3)), sold_4, wrong_5, lost_6} == e_Work(z, B.put(i, c, woke, B.Work{cells_1, done_2, todo_3, sold_4, wrong_5, lost_6})) : B.Work}
      %Equal.sym(+List<Nat>, M.wake(woke, Sw.no(z, i), eL_Nat(z, todo_3)), eL_Nat(z, M.wake(woke, i, todo_3)), same_wake(z, woke, i, todo_3)) : {B.Work{eL_Cell(z, List.set(&2, B.Cell, cells_1, i, c)), eL_Nat(z, done_2), _, sold_4, wrong_5, lost_6} == e_Work(z, B.put(i, c, woke, B.Work{cells_1, done_2, todo_3, sold_4, wrong_5, lost_6})) : B.Work}
      {==}

def keep_put(+z: Nat, +i: Nat, +c: B.Cell, +woke: Bool, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Work(z, B.put(i, c, woke, w))):
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      Sw.set_fits(z, B.Cell, cells_1, i, c, h_w)

def same_stored(+z: Nat, +got: Maybe<&2, B.Cell>, +woke: Bool, +me: Maybe<&2, Nat>, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> {B.stored(eM_Cell(z, got), woke, eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.stored(got, woke, me, w)) : B.Work}:
  match got:
    case None{}:
      same_lose(z, w, h_w)
    case Some{+y_1}:
      match me:
        case None{}:
          same_lose(z, w, h_w)
        case Some{+y_2}:
          same_put(z, y_2, y_1, woke, w, h_w)

def keep_stored(+z: Nat, +got: Maybe<&2, B.Cell>, +woke: Bool, +me: Maybe<&2, Nat>, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Work(z, B.stored(got, woke, me, w))):
  match got:
    case None{}:
      keep_lose(z, w, h_w)
    case Some{+y_1}:
      match me:
        case None{}:
          keep_lose(z, w, h_w)
        case Some{+y_2}:
          keep_put(z, y_2, y_1, woke, w, h_w)

def same_ship(+z: Nat, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> {B.ship(item, e_Work(z, w)) == e_Work(z, B.ship(item, w)) : B.Work}:
  match item:
    case M.Coal{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          {==}
    case M.Sand{}:
      match w:
        case B.Work{+cells_7, +done_8, +todo_9, +sold_10, +wrong_11, +lost_12}:
          {==}
    case M.Silicon{}:
      match w:
        case B.Work{+cells_13, +done_14, +todo_15, +sold_16, +wrong_17, +lost_18}:
          {==}

def keep_ship(+z: Nat, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Work(z, B.ship(item, w))):
  match item:
    case M.Coal{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          h_w
    case M.Sand{}:
      match w:
        case B.Work{+cells_7, +done_8, +todo_9, +sold_10, +wrong_11, +lost_12}:
          h_w
    case M.Silicon{}:
      match w:
        case B.Work{+cells_13, +done_14, +todo_15, +sold_16, +wrong_17, +lost_18}:
          h_w

def same_toggle(+z: Nat, +f: B.Sides, +d: Game.Rot) -> {B.toggle(f, d) == e_Cell(z, B.toggle(f, d)) : B.Cell}:
  match f:
    case B.Sides{+e_1, +n_2, +w_3, +s_4}:
      match d:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}

def same_flip(+z: Nat, +me: Maybe<&2, Nat>, +p: B.Pick, +f: B.Sides, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> {B.flip(eM_Nat(z, me), p, f, e_Work(z, w)) == e_Work(z, B.flip(me, p, f, w)) : B.Work}:
  match p:
    case B.Stay{}:
      {==}
    case B.Go{+turn_1, +flip_2}:
      match flip_2:
        case None{}:
          {==}
        case Some{+y_3}:
          %Equal.sym(B.Cell, B.toggle(f, y_3), e_Cell(z, B.toggle(f, y_3)), same_toggle(z, f, y_3)) : {B.stored(Some{_}, False{}, eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.flip(me, B.Go{turn_1, Some{y_3}}, f, w)) : B.Work}
          same_stored(z, Some{B.toggle(f, y_3)}, False{}, me, w, h_w)

def keep_flip(+z: Nat, +me: Maybe<&2, Nat>, +p: B.Pick, +f: B.Sides, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Work(z, B.flip(me, p, f, w))):
  match p:
    case B.Stay{}:
      h_w
    case B.Go{+turn_1, +flip_2}:
      match flip_2:
        case None{}:
          h_w
        case Some{+y_3}:
          keep_stored(z, Some{B.toggle(f, y_3)}, False{}, me, w, h_w)

def same_hand(+z: Nat, +fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w)), +kn: M.Yes(known(part, me))) -> {B.hand(fuel, eL_Part(z, parts), t, eM_Nat(z, me), eM_Part(z, part), eM_Cell(z, cell), dir, e_From(z, f), item, e_Work(z, w)) == e_Work(z, B.hand(fuel, parts, t, me, part, cell, dir, f, item, w)) : B.Work}:
  match fuel:
    case 0n:
      same_lose(z, w, h_w)
    case 1n++n_1:
      match part:
        case None{}:
          %Equal.sym(Maybe<&2, B.Cell>, B.take(None{}, eM_Cell(z, cell), dir, e_From(z, f), item, B.tock_of(t)), eM_Cell(z, B.take(None{}, cell, dir, f, item, B.tock_of(t))), same_take(z, None{}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(z, cell)), eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, None{}, cell, dir, f, item, w)) : B.Work}
          %Equal.sym(Bool, B.asleep(eM_Cell(z, cell)), B.asleep(cell), same_asleep(z, cell)) : {B.stored(eM_Cell(z, B.take(None{}, cell, dir, f, item, B.tock_of(t))), _, eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, None{}, cell, dir, f, item, w)) : B.Work}
          same_stored(z, B.take(None{}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Track{speed_3, armored_4, rot_5, eM_Nat(z, front_6), aligned_7}}, eM_Cell(z, cell), dir, e_From(z, f), item, B.tock_of(t)), eM_Cell(z, B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t))), same_take(z, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(z, cell)), eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(z, cell)), B.asleep(cell), same_asleep(z, cell)) : {B.stored(eM_Cell(z, B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t))), _, eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, w)) : B.Work}
              same_stored(z, B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Oven{powered_8, gain_9, full_10, eL_Way(z, near_11)}}, eM_Cell(z, cell), dir, e_From(z, f), item, B.tock_of(t)), eM_Cell(z, B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t))), same_take(z, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(z, cell)), eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(z, cell)), B.asleep(cell), same_asleep(z, cell)) : {B.stored(eM_Cell(z, B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t))), _, eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, w)) : B.Work}
              same_stored(z, B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Hub{+near_12}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Hub{eL_Way(z, near_12)}}, eM_Cell(z, cell), dir, e_From(z, f), item, B.tock_of(t)), eM_Cell(z, B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t))), same_take(z, Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(z, cell)), eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Hub{near_12}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(z, cell)), B.asleep(cell), same_asleep(z, cell)) : {B.stored(eM_Cell(z, B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t))), _, eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Hub{near_12}}, cell, dir, f, item, w)) : B.Work}
              same_stored(z, B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Cross{+near_13}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Cross{e_Four(z, near_13)}}, eM_Cell(z, cell), dir, e_From(z, f), item, B.tock_of(t)), eM_Cell(z, B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t))), same_take(z, Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(z, cell)), eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Cross{near_13}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(z, cell)), B.asleep(cell), same_asleep(z, cell)) : {B.stored(eM_Cell(z, B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t))), _, eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Cross{near_13}}, cell, dir, f, item, w)) : B.Work}
              same_stored(z, B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Span{phase_14, powered_15, eM_Way(z, to_16), open_17, eL_Way(z, near_18)}}, eM_Cell(z, cell), dir, e_From(z, f), item, B.tock_of(t)), eM_Cell(z, B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t))), same_take(z, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(z, cell)), eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(z, cell)), B.asleep(cell), same_asleep(z, cell)) : {B.stored(eM_Cell(z, B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t))), _, eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, w)) : B.Work}
              same_stored(z, B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Gate{+kind_19, +item_20, +near_21}:
              match cell:
                case None{}:
                  same_lose(z, w, h_w)
                case Some{+y_22}:
                  match y_22:
                    case B.Belt{+load_23, +low_24, +nap_25}:
                      same_lose(z, w, h_w)
                    case B.Smelt{+coal_26, +sand_27, +made_28, +progress_29, +turn_30}:
                      same_lose(z, w, h_w)
                    case B.Held{+item_31, +from_32, +gate_33, +age_34, +sand_35, +coal_36, +silicon_37}:
                      same_lose(z, w, h_w)
                    case B.Lanes{+seen_38, +e_39, +n_40, +w_41, +s_42}:
                      same_lose(z, w, h_w)
                    case B.Stock{+sand_43, +coal_44, +silicon_45, +take_46, +turn_47, +buffer_48, +count_49, +had_50}:
                      same_lose(z, w, h_w)
                    case B.Flips{+e_51, +n_52, +w_53, +s_54}:
                      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, w)), eL_Cell(z, B.cells_of(w)), same_cells_of(z, w, h_w)) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), dir), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), dir)), B.cell_at(_, B.pick4(e_Four(z, near_21), dir)), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), dir), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), dir)), B.cell_at(_, B.pick4(e_Four(z, near_21), dir)), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), dir), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), dir)), B.cell_at(_, B.pick4(e_Four(z, near_21), dir)), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), dir), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), dir)), B.cell_at(_, B.pick4(e_Four(z, near_21), dir)), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), dir), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), dir)), B.cell_at(_, B.pick4(e_Four(z, near_21), dir)), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), dir), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), dir)), B.cell_at(_, B.pick4(e_Four(z, near_21), dir)), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), _, B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(_, B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near_21), dir), eM_Nat(z, B.pick4(near_21, dir)), same_pick4(z, near_21, dir)) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(z, parts), eM_Nat(z, B.pick4(near_21, dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), same_part_at(z, parts, B.pick4(near_21, dir), h_parts)) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir))), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir))), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir))), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir))), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir))), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir))), dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), same_cell_at(z, B.cells_of(w), B.pick4(near_21, dir), keep_cells_of(z, w, h_w))) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), _, dir, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(B.From, B.onward(eM_Nat(z, me), kind_19, e_From(z, f)), e_From(z, B.onward(me, kind_19, f)), onward_some(z, me, kind_19, f, B.Gate{kind_19, item_20, near_21}, kn)) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), dir, _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), _, item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), dir, _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), _, item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), dir, _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), _, item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), dir, _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), _, item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), dir, _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), _, item), B.Sides{e_51, n_52, w_53, s_54}), dir), _, item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), dir, _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), _, item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), _, item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, dir)), eM_Part(z, B.part_at(parts, B.pick4(near_21, dir))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, dir))), dir, e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), same_accepts(z, n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item, h_parts, keep_cells_of(z, w, h_w), known_at(parts, B.pick4(near_21, dir)))) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.right(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.right(dir))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near_21), B.right(dir)), eM_Nat(z, B.pick4(near_21, B.right(dir))), same_pick4(z, near_21, B.right(dir))) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(z, parts), eM_Nat(z, B.pick4(near_21, B.right(dir)))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.right(dir)))), same_part_at(z, parts, B.pick4(near_21, B.right(dir)), h_parts)) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir)))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir)))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir)))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir)))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir)))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir)))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir)))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir)))), same_cell_at(z, B.cells_of(w), B.pick4(near_21, B.right(dir)), keep_cells_of(z, w, h_w))) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.right(dir)))), _, B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.right(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.right(dir)))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir)))), B.right(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), same_accepts(z, n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item, h_parts, keep_cells_of(z, w, h_w), known_at(parts, B.pick4(near_21, B.right(dir))))) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir)), B.part_at(eL_Part(z, parts), B.pick4(e_Four(z, near_21), B.left(dir))), B.cell_at(eL_Cell(z, B.cells_of(w)), B.pick4(e_Four(z, near_21), B.left(dir))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near_21), B.left(dir)), eM_Nat(z, B.pick4(near_21, B.left(dir))), same_pick4(z, near_21, B.left(dir))) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.part_at(eL_Part(z, parts), _), B.cell_at(eL_Cell(z, B.cells_of(w)), _), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(z, parts), eM_Nat(z, B.pick4(near_21, B.left(dir)))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.left(dir)))), same_part_at(z, parts, B.pick4(near_21, B.left(dir)), h_parts)) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir)))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir)))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir)))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir)))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir)))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir)))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir)))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir)))), same_cell_at(z, B.cells_of(w), B.pick4(near_21, B.left(dir)), keep_cells_of(z, w, h_w))) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.left(dir)))), _, B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, B.pick4(near_21, B.left(dir))), eM_Part(z, B.part_at(parts, B.pick4(near_21, B.left(dir)))), eM_Cell(z, B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir)))), B.left(dir), e_From(z, B.onward(me, kind_19, f)), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), same_accepts(z, n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item, h_parts, keep_cells_of(z, w, h_w), known_at(parts, B.pick4(near_21, B.left(dir))))) : {B.hand(n_1, eL_Part(z, parts), t, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(z, parts), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, Nat>, B.target(e_Four(z, near_21), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), eM_Nat(z, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), same_target(z, near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))) : {B.hand(n_1, eL_Part(z, parts), t, _, B.part_at(eL_Part(z, parts), _), B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), _), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(z, parts), eM_Nat(z, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), eM_Part(z, B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), same_part_at(z, parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), h_parts)) : {B.hand(n_1, eL_Part(z, parts), t, eM_Nat(z, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), _, B.cell_at(B.cells_of(B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))), eM_Nat(z, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(B.Work, B.flip(eM_Nat(z, me), B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, e_Work(z, w)), e_Work(z, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), same_flip(z, me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w, h_w)) : {B.hand(n_1, eL_Part(z, parts), t, eM_Nat(z, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), eM_Part(z, B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), B.cell_at(B.cells_of(_), eM_Nat(z, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, _) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))), eL_Cell(z, B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))), same_cells_of(z, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w), keep_flip(z, me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w, h_w))) : {B.hand(n_1, eL_Part(z, parts), t, eM_Nat(z, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), eM_Part(z, B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), B.cell_at(_, eM_Nat(z, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, e_Work(z, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))), eM_Nat(z, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), eM_Cell(z, B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), same_cell_at(z, B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), keep_cells_of(z, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w), keep_flip(z, me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w, h_w)))) : {B.hand(n_1, eL_Part(z, parts), t, eM_Nat(z, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), eM_Part(z, B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), _, B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), e_From(z, B.onward(me, kind_19, f)), item, e_Work(z, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w)) : B.Work}
                      same_hand(z, n_1, parts, t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w), h_parts, keep_flip(z, me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w, h_w), known_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))))
                    case B.Lift{+timer_55, +last_56, +partners_57}:
                      same_lose(z, w, h_w)
                    case B.Tray{+last_58, +count_59, +full_60, +cool_61, +warm_62, +turn_63}:
                      same_lose(z, w, h_w)
                    case B.Still{}:
                      same_lose(z, w, h_w)
            case B.Lifter{+item_64, +unit_65, +full_66}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, eM_Cell(z, cell), dir, e_From(z, f), item, B.tock_of(t)), eM_Cell(z, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t))), same_take(z, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(z, cell)), eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(z, cell)), B.asleep(cell), same_asleep(z, cell)) : {B.stored(eM_Cell(z, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t))), _, eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, w)) : B.Work}
              same_stored(z, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Stack{+dock_67, +front_68, +near_69}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Stack{dock_67, eM_Nat(z, front_68), eL_Way(z, near_69)}}, eM_Cell(z, cell), dir, e_From(z, f), item, B.tock_of(t)), eM_Cell(z, B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t))), same_take(z, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(z, cell)), eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(z, cell)), B.asleep(cell), same_asleep(z, cell)) : {B.stored(eM_Cell(z, B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t))), _, eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, w)) : B.Work}
              same_stored(z, B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Sink{}:
              same_ship(z, item, w, h_w)
            case B.Fixed{}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Fixed{}}, eM_Cell(z, cell), dir, e_From(z, f), item, B.tock_of(t)), eM_Cell(z, B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t))), same_take(z, Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(eM_Cell(z, cell)), eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Fixed{}}, cell, dir, f, item, w)) : B.Work}
              %Equal.sym(Bool, B.asleep(eM_Cell(z, cell)), B.asleep(cell), same_asleep(z, cell)) : {B.stored(eM_Cell(z, B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t))), _, eM_Nat(z, me), e_Work(z, w)) == e_Work(z, B.hand(1n+n_1, parts, t, me, Some{B.Fixed{}}, cell, dir, f, item, w)) : B.Work}
              same_stored(z, B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)

def keep_hand(+z: Nat, +fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Work(z, B.hand(fuel, parts, t, me, part, cell, dir, f, item, w))):
  match fuel:
    case 0n:
      keep_lose(z, w, h_w)
    case 1n++n_1:
      match part:
        case None{}:
          keep_stored(z, B.take(None{}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              keep_stored(z, B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              keep_stored(z, B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Hub{+near_12}:
              keep_stored(z, B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Cross{+near_13}:
              keep_stored(z, B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              keep_stored(z, B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Gate{+kind_19, +item_20, +near_21}:
              match cell:
                case None{}:
                  keep_lose(z, w, h_w)
                case Some{+y_22}:
                  match y_22:
                    case B.Belt{+load_23, +low_24, +nap_25}:
                      keep_lose(z, w, h_w)
                    case B.Smelt{+coal_26, +sand_27, +made_28, +progress_29, +turn_30}:
                      keep_lose(z, w, h_w)
                    case B.Held{+item_31, +from_32, +gate_33, +age_34, +sand_35, +coal_36, +silicon_37}:
                      keep_lose(z, w, h_w)
                    case B.Lanes{+seen_38, +e_39, +n_40, +w_41, +s_42}:
                      keep_lose(z, w, h_w)
                    case B.Stock{+sand_43, +coal_44, +silicon_45, +take_46, +turn_47, +buffer_48, +count_49, +had_50}:
                      keep_lose(z, w, h_w)
                    case B.Flips{+e_51, +n_52, +w_53, +s_54}:
                      keep_hand(z, n_1, parts, t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w), keep_flip(z, me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w, h_w))
                    case B.Lift{+timer_55, +last_56, +partners_57}:
                      keep_lose(z, w, h_w)
                    case B.Tray{+last_58, +count_59, +full_60, +cool_61, +warm_62, +turn_63}:
                      keep_lose(z, w, h_w)
                    case B.Still{}:
                      keep_lose(z, w, h_w)
            case B.Lifter{+item_64, +unit_65, +full_66}:
              keep_stored(z, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Stack{+dock_67, +front_68, +near_69}:
              keep_stored(z, B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)
            case B.Sink{}:
              keep_ship(z, item, w, h_w)
            case B.Fixed{}:
              keep_stored(z, B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w)

def eM_Work(z: Nat, x: Maybe<&2, B.Work>) -> Maybe<&2, B.Work>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Work(z, y)}

def same_sent(+z: Nat, +ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.sent(ok, eL_Part(z, parts), t, eM_Nat(z, to), dir, e_From(z, f), item, e_Work(z, w)) == eM_Work(z, B.sent(ok, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}:
  match ok:
    case True{}:
      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(z, parts), eM_Nat(z, to)), eM_Part(z, B.part_at(parts, to)), same_part_at(z, parts, to, h_parts)) : {Some{B.hand(3n, eL_Part(z, parts), t, eM_Nat(z, to), _, B.cell_at(B.cells_of(e_Work(z, w)), eM_Nat(z, to)), dir, e_From(z, f), item, e_Work(z, w))} == eM_Work(z, B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, w)), eL_Cell(z, B.cells_of(w)), same_cells_of(z, w, h_w)) : {Some{B.hand(3n, eL_Part(z, parts), t, eM_Nat(z, to), eM_Part(z, B.part_at(parts, to)), B.cell_at(_, eM_Nat(z, to)), dir, e_From(z, f), item, e_Work(z, w))} == eM_Work(z, B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, to)), eM_Cell(z, B.cell_at(B.cells_of(w), to)), same_cell_at(z, B.cells_of(w), to, keep_cells_of(z, w, h_w))) : {Some{B.hand(3n, eL_Part(z, parts), t, eM_Nat(z, to), eM_Part(z, B.part_at(parts, to)), _, dir, e_From(z, f), item, e_Work(z, w))} == eM_Work(z, B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
      %Equal.sym(B.Work, B.hand(3n, eL_Part(z, parts), t, eM_Nat(z, to), eM_Part(z, B.part_at(parts, to)), eM_Cell(z, B.cell_at(B.cells_of(w), to)), dir, e_From(z, f), item, e_Work(z, w)), e_Work(z, B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w)), same_hand(z, 3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w, h_parts, h_w, known_at(parts, to))) : {Some{_} == eM_Work(z, B.sent(True{}, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
      {==}
    case False{}:
      {==}

def keep_sent(+z: Nat, +ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fitsM_Work(z, B.sent(ok, parts, t, to, dir, f, item, w))):
  match ok:
    case True{}:
      keep_hand(z, 3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w, h_w)
    case False{}:
      {==}

def same_give(+z: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.give(eL_Part(z, parts), t, eM_Nat(z, to), dir, e_From(z, f), item, e_Work(z, w)) == eM_Work(z, B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}:
  %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, w)), eL_Cell(z, B.cells_of(w)), same_cells_of(z, w, h_w)) : {B.sent(B.accepts(3n, eL_Part(z, parts), _, eM_Nat(z, to), B.part_at(eL_Part(z, parts), eM_Nat(z, to)), B.cell_at(_, eM_Nat(z, to)), dir, e_From(z, f), item), eL_Part(z, parts), t, eM_Nat(z, to), dir, e_From(z, f), item, e_Work(z, w)) == eM_Work(z, B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
  %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(z, parts), eM_Nat(z, to)), eM_Part(z, B.part_at(parts, to)), same_part_at(z, parts, to, h_parts)) : {B.sent(B.accepts(3n, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, to), _, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, to)), dir, e_From(z, f), item), eL_Part(z, parts), t, eM_Nat(z, to), dir, e_From(z, f), item, e_Work(z, w)) == eM_Work(z, B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
  %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, to)), eM_Cell(z, B.cell_at(B.cells_of(w), to)), same_cell_at(z, B.cells_of(w), to, keep_cells_of(z, w, h_w))) : {B.sent(B.accepts(3n, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, to), eM_Part(z, B.part_at(parts, to)), _, dir, e_From(z, f), item), eL_Part(z, parts), t, eM_Nat(z, to), dir, e_From(z, f), item, e_Work(z, w)) == eM_Work(z, B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
  %Equal.sym(Bool, B.accepts(3n, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), eM_Nat(z, to), eM_Part(z, B.part_at(parts, to)), eM_Cell(z, B.cell_at(B.cells_of(w), to)), dir, e_From(z, f), item), B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), same_accepts(z, 3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, h_parts, keep_cells_of(z, w, h_w), known_at(parts, to))) : {B.sent(_, eL_Part(z, parts), t, eM_Nat(z, to), dir, e_From(z, f), item, e_Work(z, w)) == eM_Work(z, B.give(parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}
  same_sent(z, B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, h_parts, h_w)

def keep_give(+z: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fitsM_Work(z, B.give(parts, t, to, dir, f, item, w))):
  keep_sent(z, B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, h_w)

def same_low_of(+z: Nat, +c: Maybe<&2, B.Cell>) -> {B.low_of(eM_Cell(z, c)) == B.low_of(c) : U32}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Belt{+load_2, +low_3, +nap_4}:
          {==}
        case B.Smelt{+coal_5, +sand_6, +made_7, +progress_8, +turn_9}:
          {==}
        case B.Held{+item_10, +from_11, +gate_12, +age_13, +sand_14, +coal_15, +silicon_16}:
          {==}
        case B.Lanes{+seen_17, +e_18, +n_19, +w_20, +s_21}:
          {==}
        case B.Stock{+sand_22, +coal_23, +silicon_24, +take_25, +turn_26, +buffer_27, +count_28, +had_29}:
          {==}
        case B.Flips{+e_30, +n_31, +w_32, +s_33}:
          {==}
        case B.Lift{+timer_34, +last_35, +partners_36}:
          {==}
        case B.Tray{+last_37, +count_38, +full_39, +cool_40, +warm_41, +turn_42}:
          {==}
        case B.Still{}:
          {==}

def same_limit(+z: Nat, +aligned: Bool, +front: Maybe<&2, Nat>, +cells: +List<B.Cell>, +h_cells: M.Yes(fitsL_Cell(z, cells))) -> {B.limit(aligned, eM_Nat(z, front), eL_Cell(z, cells)) == B.limit(aligned, front, cells) : U32}:
  match aligned:
    case True{}:
      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, cells), eM_Nat(z, front)), eM_Cell(z, B.cell_at(cells, front)), same_cell_at(z, cells, front, h_cells)) : {M.rounded((M.one() - M.above(M.gap(), B.low_of(_)) : U32)) == B.limit(True{}, front, cells) : U32}
      %Equal.sym(U32, B.low_of(eM_Cell(z, B.cell_at(cells, front))), B.low_of(B.cell_at(cells, front)), same_low_of(z, B.cell_at(cells, front))) : {M.rounded((M.one() - M.above(M.gap(), _) : U32)) == B.limit(True{}, front, cells) : U32}
      {==}
    case False{}:
      {==}

def e_Lane(+z: Nat, x: B.Lane) -> B.Lane:
  match x:
    case B.Lane{me, front, rot}:
      B.Lane{Sw.no(z, me), eM_Nat(z, front), rot}

def same_exits(+z: Nat, +end: Bool, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.exits(end, eL_Part(z, parts), t, e_Lane(z, ln), item, e_Work(z, w)) == eM_Work(z, B.exits(end, parts, t, ln, item, w)) : Maybe<&2, B.Work>}:
  match end:
    case True{}:
      match ln:
        case B.Lane{+me_1, +front_2, +rot_3}:
          same_give(z, parts, t, front_2, rot_3, B.From{me_1, True{}, False{}, False{}, False{}, False{}}, item, w, h_parts, h_w)
    case False{}:
      {==}

def keep_exits(+z: Nat, +end: Bool, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fitsM_Work(z, B.exits(end, parts, t, ln, item, w))):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me_1, +front_2, +rot_3}:
          keep_give(z, parts, t, front_2, rot_3, B.From{me_1, True{}, False{}, False{}, False{}, False{}}, item, w, h_w)
    case False{}:
      {==}

def same_leave(+z: Nat, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.leave(p, eL_Part(z, parts), t, e_Lane(z, ln), item, e_Work(z, w)) == eM_Work(z, B.leave(p, parts, t, ln, item, w)) : Maybe<&2, B.Work>}:
  same_exits(z, U32.is_le(M.one(), p), parts, t, ln, item, w, h_parts, h_w)

def keep_leave(+z: Nat, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fitsM_Work(z, B.leave(p, parts, t, ln, item, w))):
  keep_exits(z, U32.is_le(M.one(), p), parts, t, ln, item, w, h_w)

def e_Moved(+z: Nat, x: B.Moved) -> B.Moved:
  match x:
    case B.Moved{cell, work}:
      B.Moved{e_Cell(z, cell), e_Work(z, work)}

def same_one.go(+z: Nat, +gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work, +h_gone: M.Yes(fitsM_Work(z, gone)), +h_w: M.Yes(fits_Work(z, w))) -> {B.one.go(eM_Work(z, gone), a, p, e_Work(z, w)) == e_Moved(z, B.one.go(gone, a, p, w)) : B.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def keep_one.go(+z: Nat, +gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work, +h_gone: M.Yes(fitsM_Work(z, gone)), +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.one.go(gone, a, p, w))):
  match gone:
    case None{}:
      h_w
    case Some{+y_1}:
      h_gone

def same_move1(+z: Nat, +a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.move1(a, p, eL_Part(z, parts), t, e_Lane(z, ln), e_Work(z, w)) == e_Moved(z, B.move1(a, p, parts, t, ln, w)) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Work>, B.leave(p, eL_Part(z, parts), t, e_Lane(z, ln), a, e_Work(z, w)), eM_Work(z, B.leave(p, parts, t, ln, a, w)), same_leave(z, p, parts, t, ln, a, w, h_parts, h_w)) : {B.one.go(_, a, p, e_Work(z, w)) == e_Moved(z, B.move1(a, p, parts, t, ln, w)) : B.Moved}
  same_one.go(z, B.leave(p, parts, t, ln, a, w), a, p, w, keep_leave(z, p, parts, t, ln, a, w, h_w), h_w)

def keep_move1(+z: Nat, +a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.move1(a, p, parts, t, ln, w))):
  keep_one.go(z, B.leave(p, parts, t, ln, a, w), a, p, w, keep_leave(z, p, parts, t, ln, a, w, h_w), h_w)

def same_two.go(+z: Nat, +gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_gone: M.Yes(fitsM_Work(z, gone)), +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.two.go(eM_Work(z, gone), a, p, b, q, speed, lim, eL_Part(z, parts), t, e_Lane(z, ln), e_Work(z, w)) == e_Moved(z, B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w)) : B.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      same_move1(z, b, M.lead(q, speed, lim), parts, t, ln, y_1, h_parts, h_gone)

def keep_two.go(+z: Nat, +gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_gone: M.Yes(fitsM_Work(z, gone)), +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w))):
  match gone:
    case None{}:
      h_w
    case Some{+y_1}:
      keep_move1(z, b, M.lead(q, speed, lim), parts, t, ln, y_1, h_gone)

def same_move2(+z: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.move2(a, p, b, q, speed, lim, eL_Part(z, parts), t, e_Lane(z, ln), e_Work(z, w)) == e_Moved(z, B.move2(a, p, b, q, speed, lim, parts, t, ln, w)) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Work>, B.leave(p, eL_Part(z, parts), t, e_Lane(z, ln), a, e_Work(z, w)), eM_Work(z, B.leave(p, parts, t, ln, a, w)), same_leave(z, p, parts, t, ln, a, w, h_parts, h_w)) : {B.two.go(_, a, p, b, q, speed, lim, eL_Part(z, parts), t, e_Lane(z, ln), e_Work(z, w)) == e_Moved(z, B.move2(a, p, b, q, speed, lim, parts, t, ln, w)) : B.Moved}
  same_two.go(z, B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, keep_leave(z, p, parts, t, ln, a, w, h_w), h_parts, h_w)

def keep_move2(+z: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.move2(a, p, b, q, speed, lim, parts, t, ln, w))):
  keep_two.go(z, B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, keep_leave(z, p, parts, t, ln, a, w, h_w), h_w)

def same_three.go(+z: Nat, +gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_gone: M.Yes(fitsM_Work(z, gone)), +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.three.go(eM_Work(z, gone), a, p, b, q, c, r, speed, lim, eL_Part(z, parts), t, e_Lane(z, ln), e_Work(z, w)) == e_Moved(z, B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w)) : B.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      same_move2(z, b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, y_1, h_parts, h_gone)

def keep_three.go(+z: Nat, +gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_gone: M.Yes(fitsM_Work(z, gone)), +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w))):
  match gone:
    case None{}:
      h_w
    case Some{+y_1}:
      keep_move2(z, b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, y_1, h_gone)

def same_move3(+z: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.move3(a, p, b, q, c, r, speed, lim, eL_Part(z, parts), t, e_Lane(z, ln), e_Work(z, w)) == e_Moved(z, B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w)) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Work>, B.leave(p, eL_Part(z, parts), t, e_Lane(z, ln), a, e_Work(z, w)), eM_Work(z, B.leave(p, parts, t, ln, a, w)), same_leave(z, p, parts, t, ln, a, w, h_parts, h_w)) : {B.three.go(_, a, p, b, q, c, r, speed, lim, eL_Part(z, parts), t, e_Lane(z, ln), e_Work(z, w)) == e_Moved(z, B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w)) : B.Moved}
  same_three.go(z, B.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w, keep_leave(z, p, parts, t, ln, a, w, h_w), h_parts, h_w)

def keep_move3(+z: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w))):
  keep_three.go(z, B.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w, keep_leave(z, p, parts, t, ln, a, w, h_w), h_w)

def same_roll(+z: Nat, +load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.roll(load, nap, speed, lim, eL_Part(z, parts), t, e_Lane(z, ln), e_Work(z, w)) == e_Moved(z, B.roll(load, nap, speed, lim, parts, t, ln, w)) : B.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a_1, +p_2}:
      same_move1(z, a_1, M.lead(p_2, speed, lim), parts, t, ln, w, h_parts, h_w)
    case M.Two{+a_3, +p_4, +b_5, +q_6}:
      same_move2(z, a_3, M.lead(p_4, speed, lim), b_5, q_6, speed, lim, parts, t, ln, w, h_parts, h_w)
    case M.Three{+a_7, +p_8, +b_9, +q_10, +c_11, +r_12}:
      same_move3(z, a_7, M.lead(p_8, speed, lim), b_9, q_10, c_11, r_12, speed, lim, parts, t, ln, w, h_parts, h_w)

def keep_roll(+z: Nat, +load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.roll(load, nap, speed, lim, parts, t, ln, w))):
  match load:
    case M.Empty{}:
      h_w
    case M.One{+a_1, +p_2}:
      keep_move1(z, a_1, M.lead(p_2, speed, lim), parts, t, ln, w, h_w)
    case M.Two{+a_3, +p_4, +b_5, +q_6}:
      keep_move2(z, a_3, M.lead(p_4, speed, lim), b_5, q_6, speed, lim, parts, t, ln, w, h_w)
    case M.Three{+a_7, +p_8, +b_9, +q_10, +c_11, +r_12}:
      keep_move3(z, a_7, M.lead(p_8, speed, lim), b_9, q_10, c_11, r_12, speed, lim, parts, t, ln, w, h_w)

def e_Offer(+z: Nat, x: B.Offer) -> B.Offer:
  match x:
    case B.Offer{sand, coal, silicon, open, skip}:
      B.Offer{sand, coal, silicon, open, eM_Nat(z, skip)}

def same_only(+z: Nat, +item: M.Item, +skip: Maybe<&2, Nat>) -> {B.only(item, eM_Nat(z, skip)) == e_Offer(z, B.only(item, skip)) : B.Offer}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_skipped(+z: Nat, +skip: Maybe<&2, Nat>, +to: Nat) -> {B.skipped(eM_Nat(z, skip), Sw.no(z, to)) == B.skipped(skip, to) : Bool}:
  match skip:
    case None{}:
      {==}
    case Some{+y_1}:
      Sw.eq_no(z, y_1, to)

def same_wants(+z: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +way: B.Way, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_cells: M.Yes(fitsL_Cell(z, cells))) -> {B.wants(eL_Part(z, parts), eL_Cell(z, cells), e_From(z, f), e_Offer(z, o), e_Way(z, way)) == B.wants(parts, cells, f, o, way) : Maybe<&2, M.Item>}:
  match o:
    case B.Offer{+sand_1, +coal_2, +silicon_3, +open_4, +skip_5}:
      match way:
        case B.Way{+to_6, +dir_7}:
          %Equal.sym(Bool, B.skipped(eM_Nat(z, skip_5), Sw.no(z, to_6)), B.skipped(skip_5, to_6), same_skipped(z, skip_5, to_6)) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(_)) && (sand_1 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to_6)), List.get(&2, B.Cell, eL_Cell(z, cells), Sw.no(z, to_6)), dir_7, e_From(z, f), M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(_)) && (coal_2 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to_6)), List.get(&2, B.Cell, eL_Cell(z, cells), Sw.no(z, to_6)), dir_7, e_From(z, f), M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(_)) && (silicon_3 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to_6)), List.get(&2, B.Cell, eL_Cell(z, cells), Sw.no(z, to_6)), dir_7, e_From(z, f), M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to_6)), eM_Part(z, List.get(&2, B.Part, parts, to_6)), get_Part(z, parts, to_6, h_parts)) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, _, List.get(&2, B.Cell, eL_Cell(z, cells), Sw.no(z, to_6)), dir_7, e_From(z, f), M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, _, List.get(&2, B.Cell, eL_Cell(z, cells), Sw.no(z, to_6)), dir_7, e_From(z, f), M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, _, List.get(&2, B.Cell, eL_Cell(z, cells), Sw.no(z, to_6)), dir_7, e_From(z, f), M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, eL_Cell(z, cells), Sw.no(z, to_6)), eM_Cell(z, List.get(&2, B.Cell, cells, to_6)), get_Cell(z, cells, to_6, h_cells)) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, eM_Part(z, List.get(&2, B.Part, parts, to_6)), _, dir_7, e_From(z, f), M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, eM_Part(z, List.get(&2, B.Part, parts, to_6)), _, dir_7, e_From(z, f), M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, eM_Part(z, List.get(&2, B.Part, parts, to_6)), _, dir_7, e_From(z, f), M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, eM_Part(z, List.get(&2, B.Part, parts, to_6)), eM_Cell(z, List.get(&2, B.Cell, cells, to_6)), dir_7, e_From(z, f), M.Sand{}), B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}), same_accepts(z, 3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}, h_parts, h_cells, known_some(List.get(&2, B.Part, parts, to_6), to_6))) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && _)), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, eM_Part(z, List.get(&2, B.Part, parts, to_6)), eM_Cell(z, List.get(&2, B.Cell, cells, to_6)), dir_7, e_From(z, f), M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, eM_Part(z, List.get(&2, B.Part, parts, to_6)), eM_Cell(z, List.get(&2, B.Cell, cells, to_6)), dir_7, e_From(z, f), M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, eM_Part(z, List.get(&2, B.Part, parts, to_6)), eM_Cell(z, List.get(&2, B.Cell, cells, to_6)), dir_7, e_From(z, f), M.Coal{}), B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{}), same_accepts(z, 3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{}, h_parts, h_cells, known_some(List.get(&2, B.Part, parts, to_6), to_6))) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && _)), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, eM_Part(z, List.get(&2, B.Part, parts, to_6)), eM_Cell(z, List.get(&2, B.Cell, cells, to_6)), dir_7, e_From(z, f), M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_6)}, eM_Part(z, List.get(&2, B.Part, parts, to_6)), eM_Cell(z, List.get(&2, B.Cell, cells, to_6)), dir_7, e_From(z, f), M.Silicon{}), B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Silicon{}), same_accepts(z, 3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Silicon{}, h_parts, h_cells, known_some(List.get(&2, B.Part, parts, to_6), to_6))) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && _))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          {==}

def same_due(+z: Nat, +now: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +way: B.Way, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_cells: M.Yes(fitsL_Cell(z, cells))) -> {B.due(now, eL_Part(z, parts), eL_Cell(z, cells), e_From(z, f), e_Offer(z, o), e_Way(z, way)) == B.due(now, parts, cells, f, o, way) : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      same_wants(z, parts, cells, f, o, way, h_parts, h_cells)
    case False{}:
      {==}

def e_Found(+z: Nat, x: B.Found) -> B.Found:
  match x:
    case B.Found{k, to, dir, item}:
      B.Found{k, Sw.no(z, to), dir, item}

def eM_Found(z: Nat, x: Maybe<&2, B.Found>) -> Maybe<&2, B.Found>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Found(z, y)}

def found_at(item: Maybe<&2, M.Item>, +z: Nat, way: B.Way, +k: Nat, +old: Maybe<&2, B.Found>, +new: Maybe<&2, B.Found>, +e: {new == eM_Found(z, old) : Maybe<&2, B.Found>}) ->
    {B.found(item, e_Way(z, way), k, u => new) == eM_Found(z, B.found(item, way, k, u => old)) : Maybe<&2, B.Found>}:
  match item:
    case None{}:
      e
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          {==}

def same_seek(+z: Nat, ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer,
    +h_parts: M.Yes(fitsL_Part(z, parts)), +h_cells: M.Yes(fitsL_Cell(z, cells))) ->
    {B.seek(eL_Way(z, ways), k, turn, late, eL_Part(z, parts), eL_Cell(z, cells), e_From(z, f), e_Offer(z, o)) == eM_Found(z, B.seek(ways, k, turn, late, parts, cells, f, o)) : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, k), late)) : Bool}
      +more = {B.seek(eL_Way(z, rest), 1n+k, turn, late, eL_Part(z, parts), eL_Cell(z, cells), e_From(z, f), e_Offer(z, o)) : Maybe<&2, B.Found>}
      +old = {B.seek(rest, 1n+k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}
      %Equal.sym(Maybe<&2, M.Item>, B.due(b, eL_Part(z, parts), eL_Cell(z, cells), e_From(z, f), e_Offer(z, o), e_Way(z, way)), B.due(b, parts, cells, f, o, way), same_due(z, b, parts, cells, f, o, way, h_parts, h_cells)) :
        {B.found(_, e_Way(z, way), k, u => more) == eM_Found(z, B.found(B.due(b, parts, cells, f, o, way), way, k, u => old)) : Maybe<&2, B.Found>}
      found_at(B.due(b, parts, cells, f, o, way), z, way, k, old, more, same_seek(z, rest, 1n+k, turn, late, parts, cells, f, o, h_parts, h_cells))

def same_or_early(+z: Nat, +got: Maybe<&2, B.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_cells: M.Yes(fitsL_Cell(z, cells))) -> {B.or_early(eM_Found(z, got), eL_Way(z, ways), turn, eL_Part(z, parts), eL_Cell(z, cells), e_From(z, f), e_Offer(z, o)) == eM_Found(z, B.or_early(got, ways, turn, parts, cells, f, o)) : Maybe<&2, B.Found>}:
  match got:
    case None{}:
      same_seek(z, ways, 0n, turn, False{}, parts, cells, f, o, h_parts, h_cells)
    case Some{+y_1}:
      {==}

def same_scan(+z: Nat, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_cells: M.Yes(fitsL_Cell(z, cells))) -> {B.scan(eL_Way(z, ways), turn, eL_Part(z, parts), eL_Cell(z, cells), e_From(z, f), e_Offer(z, o)) == eM_Found(z, B.scan(ways, turn, parts, cells, f, o)) : Maybe<&2, B.Found>}:
  %Equal.sym(Maybe<&2, B.Found>, B.seek(eL_Way(z, ways), 0n, turn, True{}, eL_Part(z, parts), eL_Cell(z, cells), e_From(z, f), e_Offer(z, o)), eM_Found(z, B.seek(ways, 0n, turn, True{}, parts, cells, f, o)), same_seek(z, ways, 0n, turn, True{}, parts, cells, f, o, h_parts, h_cells)) : {B.or_early(_, eL_Way(z, ways), turn, eL_Part(z, parts), eL_Cell(z, cells), e_From(z, f), e_Offer(z, o)) == eM_Found(z, B.scan(ways, turn, parts, cells, f, o)) : Maybe<&2, B.Found>}
  same_or_early(z, B.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o, h_parts, h_cells)

def e_Sent(+z: Nat, x: B.Sent) -> B.Sent:
  match x:
    case B.Sent{turn, item, work}:
      B.Sent{turn, item, e_Work(z, work)}

def eM_Sent(z: Nat, x: Maybe<&2, B.Sent>) -> Maybe<&2, B.Sent>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Sent(z, y)}

def same_emit(+z: Nat, +got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.emit(eM_Found(z, got), eL_Part(z, parts), t, e_From(z, f), e_Work(z, w)) == eM_Sent(z, B.emit(got, parts, t, f, w)) : Maybe<&2, B.Sent>}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to_3)), eM_Part(z, List.get(&2, B.Part, parts, to_3)), get_Part(z, parts, to_3, h_parts)) : {Some{B.Sent{1n+k_2, item_5, B.hand(3n, eL_Part(z, parts), t, Some{Sw.no(z, to_3)}, _, List.get(&2, B.Cell, B.cells_of(e_Work(z, w)), Sw.no(z, to_3)), dir_4, e_From(z, f), item_5, e_Work(z, w))}} == eM_Sent(z, B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, B.Sent>}
          %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, w)), eL_Cell(z, B.cells_of(w)), same_cells_of(z, w, h_w)) : {Some{B.Sent{1n+k_2, item_5, B.hand(3n, eL_Part(z, parts), t, Some{Sw.no(z, to_3)}, eM_Part(z, List.get(&2, B.Part, parts, to_3)), List.get(&2, B.Cell, _, Sw.no(z, to_3)), dir_4, e_From(z, f), item_5, e_Work(z, w))}} == eM_Sent(z, B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, B.Sent>}
          %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, eL_Cell(z, B.cells_of(w)), Sw.no(z, to_3)), eM_Cell(z, List.get(&2, B.Cell, B.cells_of(w), to_3)), get_Cell(z, B.cells_of(w), to_3, keep_cells_of(z, w, h_w))) : {Some{B.Sent{1n+k_2, item_5, B.hand(3n, eL_Part(z, parts), t, Some{Sw.no(z, to_3)}, eM_Part(z, List.get(&2, B.Part, parts, to_3)), _, dir_4, e_From(z, f), item_5, e_Work(z, w))}} == eM_Sent(z, B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, B.Sent>}
          %Equal.sym(B.Work, B.hand(3n, eL_Part(z, parts), t, Some{Sw.no(z, to_3)}, eM_Part(z, List.get(&2, B.Part, parts, to_3)), eM_Cell(z, List.get(&2, B.Cell, B.cells_of(w), to_3)), dir_4, e_From(z, f), item_5, e_Work(z, w)), e_Work(z, B.hand(3n, parts, t, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w)), same_hand(z, 3n, parts, t, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w, h_parts, h_w, known_some(List.get(&2, B.Part, parts, to_3), to_3))) : {Some{B.Sent{1n+k_2, item_5, _}} == eM_Sent(z, B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w)) : Maybe<&2, B.Sent>}
          {==}

def keep_emit(+z: Nat, +got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fitsM_Sent(z, B.emit(got, parts, t, f, w))):
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          keep_hand(z, 3n, parts, t, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w, h_w)

def same_unload(+z: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.unload(eL_Part(z, parts), t, Sw.no(z, me), eL_Way(z, near), turn, e_Offer(z, o), e_Work(z, w)) == eM_Sent(z, B.unload(parts, t, me, near, turn, o, w)) : Maybe<&2, B.Sent>}:
  %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, w)), eL_Cell(z, B.cells_of(w)), same_cells_of(z, w, h_w)) : {B.emit(B.scan(eL_Way(z, near), turn, eL_Part(z, parts), _, B.plain(Sw.no(z, me)), e_Offer(z, o)), eL_Part(z, parts), t, B.plain(Sw.no(z, me)), e_Work(z, w)) == eM_Sent(z, B.unload(parts, t, me, near, turn, o, w)) : Maybe<&2, B.Sent>}
  %Equal.sym(B.From, B.plain(Sw.no(z, me)), e_From(z, B.plain(me)), same_plain(z, me)) : {B.emit(B.scan(eL_Way(z, near), turn, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, e_Offer(z, o)), eL_Part(z, parts), t, _, e_Work(z, w)) == eM_Sent(z, B.unload(parts, t, me, near, turn, o, w)) : Maybe<&2, B.Sent>}
  %Equal.sym(Maybe<&2, B.Found>, B.scan(eL_Way(z, near), turn, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), e_From(z, B.plain(me)), e_Offer(z, o)), eM_Found(z, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o)), same_scan(z, near, turn, parts, B.cells_of(w), B.plain(me), o, h_parts, keep_cells_of(z, w, h_w))) : {B.emit(_, eL_Part(z, parts), t, e_From(z, B.plain(me)), e_Work(z, w)) == eM_Sent(z, B.unload(parts, t, me, near, turn, o, w)) : Maybe<&2, B.Sent>}
  same_emit(z, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, h_parts, h_w)

def keep_unload(+z: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fitsM_Sent(z, B.unload(parts, t, me, near, turn, o, w))):
  keep_emit(z, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, h_w)

def same_silicon_only(+z: Nat) -> {B.silicon_only() == e_Offer(z, B.silicon_only()) : B.Offer}:
  same_only(z, M.Silicon{}, None{})

def same_crafted(+z: Nat, +out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +h_out: M.Yes(fitsM_Sent(z, out)), +h_w: M.Yes(fits_Work(z, w))) -> {B.crafted(eM_Sent(z, out), coal, sand, made, progress, turn, e_Work(z, w)) == e_Moved(z, B.crafted(out, coal, sand, made, progress, turn, w)) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          {==}

def keep_crafted(+z: Nat, +out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +h_out: M.Yes(fitsM_Sent(z, out)), +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.crafted(out, coal, sand, made, progress, turn, w))):
  match out:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          h_out

def same_heat(+z: Nat, +unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.heat(unfinished, coal, sand, made, progress, full, turn, eL_Part(z, parts), t, Sw.no(z, me), eL_Way(z, near), e_Work(z, w)) == e_Moved(z, B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w)) : B.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(B.Offer, B.silicon_only(), e_Offer(z, B.silicon_only()), same_silicon_only(z)) : {B.crafted(B.unload(eL_Part(z, parts), t, Sw.no(z, me), eL_Way(z, near), turn, _, e_Work(z, w)), coal, sand, made, M.within((progress - full : U32)), turn, e_Work(z, w)) == e_Moved(z, B.heat(False{}, coal, sand, made, progress, full, turn, parts, t, me, near, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(eL_Part(z, parts), t, Sw.no(z, me), eL_Way(z, near), turn, e_Offer(z, B.silicon_only()), e_Work(z, w)), eM_Sent(z, B.unload(parts, t, me, near, turn, B.silicon_only(), w)), same_unload(z, parts, t, me, near, turn, B.silicon_only(), w, h_parts, h_w)) : {B.crafted(_, coal, sand, made, M.within((progress - full : U32)), turn, e_Work(z, w)) == e_Moved(z, B.heat(False{}, coal, sand, made, progress, full, turn, parts, t, me, near, w)) : B.Moved}
      same_crafted(z, B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, M.within((progress - full : U32)), turn, w, keep_unload(z, parts, t, me, near, turn, B.silicon_only(), w, h_w), h_w)

def keep_heat(+z: Nat, +unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w))):
  match unfinished:
    case True{}:
      h_w
    case False{}:
      keep_crafted(z, B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, M.within((progress - full : U32)), turn, w, keep_unload(z, parts, t, me, near, turn, B.silicon_only(), w, h_w), h_w)

def same_cook(+z: Nat, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.cook(ready, coal, sand, made, progress, turn, gain, full, eL_Part(z, parts), t, Sw.no(z, me), eL_Way(z, near), e_Work(z, w)) == e_Moved(z, B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w)) : B.Moved}:
  match ready:
    case True{}:
      match coal:
        case 0n:
          {==}
        case 1n++n_1:
          match sand:
            case 0n:
              {==}
            case 1n++n_2:
              match n_2:
                case 0n:
                  {==}
                case 1n++n_4:
                  same_heat(z, U32.is_lt(M.rounded((progress + gain : U32)), full), n_1, n_4, made, M.rounded((progress + gain : U32)), full, turn, parts, t, me, near, w, h_parts, h_w)
    case False{}:
      {==}

def keep_cook(+z: Nat, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w))):
  match ready:
    case True{}:
      match coal:
        case 0n:
          h_w
        case 1n++n_1:
          match sand:
            case 0n:
              h_w
            case 1n++n_2:
              match n_2:
                case 0n:
                  h_w
                case 1n++n_4:
                  keep_heat(z, U32.is_lt(M.rounded((progress + gain : U32)), full), n_1, n_4, made, M.rounded((progress + gain : U32)), full, turn, parts, t, me, near, w, h_w)
    case False{}:
      h_w

def same_dumped(+z: Nat, +out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +h_out: M.Yes(fitsM_Sent(z, out)), +h_w: M.Yes(fits_Work(z, w))) -> {B.dumped(eM_Sent(z, out), coal, sand, made, progress, turn, e_Work(z, w)) == e_Moved(z, B.dumped(out, coal, sand, made, progress, turn, w)) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          {==}

def keep_dumped(+z: Nat, +out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +h_out: M.Yes(fitsM_Sent(z, out)), +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.dumped(out, coal, sand, made, progress, turn, w))):
  match out:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          h_out

def same_dump(+z: Nat, +fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: B.Moved, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_r: M.Yes(fits_Moved(z, r))) -> {B.dump(fire, eL_Part(z, parts), t, Sw.no(z, me), eL_Way(z, near), e_Moved(z, r)) == e_Moved(z, B.dump(fire, parts, t, me, near, r)) : B.Moved}:
  match fire:
    case True{}:
      match r:
        case B.Moved{+cell_1, +work_2}:
          match cell_1:
            case B.Belt{+load_3, +low_4, +nap_5}:
              {==}
            case B.Smelt{+coal_6, +sand_7, +made_8, +progress_9, +turn_10}:
              match made_8:
                case 0n:
                  {==}
                case 1n++n_11:
                  %Equal.sym(B.Offer, B.silicon_only(), e_Offer(z, B.silicon_only()), same_silicon_only(z)) : {B.dumped(B.unload(eL_Part(z, parts), t, Sw.no(z, me), eL_Way(z, near), turn_10, _, e_Work(z, work_2)), coal_6, sand_7, n_11, progress_9, turn_10, e_Work(z, work_2)) == e_Moved(z, B.dump(True{}, parts, t, me, near, B.Moved{B.Smelt{coal_6, sand_7, 1n+n_11, progress_9, turn_10}, work_2})) : B.Moved}
                  %Equal.sym(Maybe<&2, B.Sent>, B.unload(eL_Part(z, parts), t, Sw.no(z, me), eL_Way(z, near), turn_10, e_Offer(z, B.silicon_only()), e_Work(z, work_2)), eM_Sent(z, B.unload(parts, t, me, near, turn_10, B.silicon_only(), work_2)), same_unload(z, parts, t, me, near, turn_10, B.silicon_only(), work_2, h_parts, h_r)) : {B.dumped(_, coal_6, sand_7, n_11, progress_9, turn_10, e_Work(z, work_2)) == e_Moved(z, B.dump(True{}, parts, t, me, near, B.Moved{B.Smelt{coal_6, sand_7, 1n+n_11, progress_9, turn_10}, work_2})) : B.Moved}
                  same_dumped(z, B.unload(parts, t, me, near, turn_10, B.silicon_only(), work_2), coal_6, sand_7, n_11, progress_9, turn_10, work_2, keep_unload(z, parts, t, me, near, turn_10, B.silicon_only(), work_2, h_r), h_r)
            case B.Held{+item_12, +from_13, +gate_14, +age_15, +sand_16, +coal_17, +silicon_18}:
              {==}
            case B.Lanes{+seen_19, +e_20, +n_21, +w_22, +s_23}:
              {==}
            case B.Stock{+sand_24, +coal_25, +silicon_26, +take_27, +turn_28, +buffer_29, +count_30, +had_31}:
              {==}
            case B.Flips{+e_32, +n_33, +w_34, +s_35}:
              {==}
            case B.Lift{+timer_36, +last_37, +partners_38}:
              {==}
            case B.Tray{+last_39, +count_40, +full_41, +cool_42, +warm_43, +turn_44}:
              {==}
            case B.Still{}:
              {==}
    case False{}:
      {==}

def keep_dump(+z: Nat, +fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: B.Moved, +h_r: M.Yes(fits_Moved(z, r))) -> M.Yes(fits_Moved(z, B.dump(fire, parts, t, me, near, r))):
  match fire:
    case True{}:
      match r:
        case B.Moved{+cell_1, +work_2}:
          match cell_1:
            case B.Belt{+load_3, +low_4, +nap_5}:
              h_r
            case B.Smelt{+coal_6, +sand_7, +made_8, +progress_9, +turn_10}:
              match made_8:
                case 0n:
                  h_r
                case 1n++n_11:
                  keep_dumped(z, B.unload(parts, t, me, near, turn_10, B.silicon_only(), work_2), coal_6, sand_7, n_11, progress_9, turn_10, work_2, keep_unload(z, parts, t, me, near, turn_10, B.silicon_only(), work_2, h_r), h_r)
            case B.Held{+item_12, +from_13, +gate_14, +age_15, +sand_16, +coal_17, +silicon_18}:
              h_r
            case B.Lanes{+seen_19, +e_20, +n_21, +w_22, +s_23}:
              h_r
            case B.Stock{+sand_24, +coal_25, +silicon_26, +take_27, +turn_28, +buffer_29, +count_30, +had_31}:
              h_r
            case B.Flips{+e_32, +n_33, +w_34, +s_35}:
              h_r
            case B.Lift{+timer_36, +last_37, +partners_38}:
              h_r
            case B.Tray{+last_39, +count_40, +full_41, +cool_42, +warm_43, +turn_44}:
              h_r
            case B.Still{}:
              h_r
    case False{}:
      h_r

def same_emptied(+z: Nat, +item: M.Item, +k: Nat, +sand: Nat, +coal: Nat, +silicon: Nat) -> {B.emptied(item, k, sand, coal, silicon) == e_Cell(z, B.emptied(item, k, sand, coal, silicon)) : B.Cell}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_slow(+z: Nat, +p: Maybe<&2, B.Part>) -> {B.slow(eM_Part(z, p)) == B.slow(p) : Bool}:
  match p:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          {==}
        case B.Oven{+powered_7, +gain_8, +full_9, +near_10}:
          {==}
        case B.Hub{+near_11}:
          {==}
        case B.Cross{+near_12}:
          {==}
        case B.Span{+phase_13, +powered_14, +to_15, +open_16, +near_17}:
          {==}
        case B.Gate{+kind_18, +item_19, +near_20}:
          {==}
        case B.Lifter{+item_21, +unit_22, +full_23}:
          {==}
        case B.Stack{+dock_24, +front_25, +near_26}:
          {==}
        case B.Sink{}:
          {==}
        case B.Fixed{}:
          {==}

def same_hub_send(+z: Nat, +go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.hub_send(go, eL_Part(z, parts), t, Sw.no(z, me), item, Sw.no(z, from), gate, age, sand, coal, silicon, k, Sw.no(z, to), dir, e_Work(z, w)) == e_Moved(z, B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}:
  match go:
    case True{}:
      %Equal.sym(B.Cell, B.emptied(item, 1n+k, sand, coal, silicon), e_Cell(z, B.emptied(item, 1n+k, sand, coal, silicon)), same_emptied(z, item, 1n+k, sand, coal, silicon)) : {B.Moved{_, B.hand(3n, eL_Part(z, parts), t, Some{Sw.no(z, to)}, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to)), List.get(&2, B.Cell, B.cells_of(e_Work(z, w)), Sw.no(z, to)), dir, B.plain(Sw.no(z, me)), item, e_Work(z, w))} == e_Moved(z, B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to)), eM_Part(z, List.get(&2, B.Part, parts, to)), get_Part(z, parts, to, h_parts)) : {B.Moved{e_Cell(z, B.emptied(item, 1n+k, sand, coal, silicon)), B.hand(3n, eL_Part(z, parts), t, Some{Sw.no(z, to)}, _, List.get(&2, B.Cell, B.cells_of(e_Work(z, w)), Sw.no(z, to)), dir, B.plain(Sw.no(z, me)), item, e_Work(z, w))} == e_Moved(z, B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}
      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, w)), eL_Cell(z, B.cells_of(w)), same_cells_of(z, w, h_w)) : {B.Moved{e_Cell(z, B.emptied(item, 1n+k, sand, coal, silicon)), B.hand(3n, eL_Part(z, parts), t, Some{Sw.no(z, to)}, eM_Part(z, List.get(&2, B.Part, parts, to)), List.get(&2, B.Cell, _, Sw.no(z, to)), dir, B.plain(Sw.no(z, me)), item, e_Work(z, w))} == e_Moved(z, B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, eL_Cell(z, B.cells_of(w)), Sw.no(z, to)), eM_Cell(z, List.get(&2, B.Cell, B.cells_of(w), to)), get_Cell(z, B.cells_of(w), to, keep_cells_of(z, w, h_w))) : {B.Moved{e_Cell(z, B.emptied(item, 1n+k, sand, coal, silicon)), B.hand(3n, eL_Part(z, parts), t, Some{Sw.no(z, to)}, eM_Part(z, List.get(&2, B.Part, parts, to)), _, dir, B.plain(Sw.no(z, me)), item, e_Work(z, w))} == e_Moved(z, B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}
      %Equal.sym(B.From, B.plain(Sw.no(z, me)), e_From(z, B.plain(me)), same_plain(z, me)) : {B.Moved{e_Cell(z, B.emptied(item, 1n+k, sand, coal, silicon)), B.hand(3n, eL_Part(z, parts), t, Some{Sw.no(z, to)}, eM_Part(z, List.get(&2, B.Part, parts, to)), eM_Cell(z, List.get(&2, B.Cell, B.cells_of(w), to)), dir, _, item, e_Work(z, w))} == e_Moved(z, B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}
      %Equal.sym(B.Work, B.hand(3n, eL_Part(z, parts), t, Some{Sw.no(z, to)}, eM_Part(z, List.get(&2, B.Part, parts, to)), eM_Cell(z, List.get(&2, B.Cell, B.cells_of(w), to)), dir, e_From(z, B.plain(me)), item, e_Work(z, w)), e_Work(z, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w)), same_hand(z, 3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w, h_parts, h_w, known_some(List.get(&2, B.Part, parts, to), to))) : {B.Moved{e_Cell(z, B.emptied(item, 1n+k, sand, coal, silicon)), _} == e_Moved(z, B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)) : B.Moved}
      {==}
    case False{}:
      {==}

def keep_hub_send(+z: Nat, +go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w))):
  match go:
    case True{}:
      keep_hand(z, 3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w, h_w)
    case False{}:
      h_w

def same_hub_go(+z: Nat, +got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.hub_go(eM_Found(z, got), eL_Part(z, parts), t, Sw.no(z, me), item, Sw.no(z, from), gate, age, sand, coal, silicon, e_Work(z, w)) == e_Moved(z, B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w)) : B.Moved}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to_3)), eM_Part(z, List.get(&2, B.Part, parts, to_3)), get_Part(z, parts, to_3, h_parts)) : {B.hub_send((Nat.is_le(8n, age) || Bool.not(B.slow(_))), eL_Part(z, parts), t, Sw.no(z, me), item, Sw.no(z, from), gate, age, sand, coal, silicon, k_2, Sw.no(z, to_3), dir_4, e_Work(z, w)) == e_Moved(z, B.hub_go(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, me, item, from, gate, age, sand, coal, silicon, w)) : B.Moved}
          %Equal.sym(Bool, B.slow(eM_Part(z, List.get(&2, B.Part, parts, to_3))), B.slow(List.get(&2, B.Part, parts, to_3)), same_slow(z, List.get(&2, B.Part, parts, to_3))) : {B.hub_send((Nat.is_le(8n, age) || Bool.not(_)), eL_Part(z, parts), t, Sw.no(z, me), item, Sw.no(z, from), gate, age, sand, coal, silicon, k_2, Sw.no(z, to_3), dir_4, e_Work(z, w)) == e_Moved(z, B.hub_go(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, me, item, from, gate, age, sand, coal, silicon, w)) : B.Moved}
          same_hub_send(z, (Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to_3)))), parts, t, me, item, from, gate, age, sand, coal, silicon, k_2, to_3, dir_4, w, h_parts, h_w)

def keep_hub_go(+z: Nat, +got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w))):
  match got:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          keep_hub_send(z, (Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to_3)))), parts, t, me, item, from, gate, age, sand, coal, silicon, k_2, to_3, dir_4, w, h_w)

def same_skip_if(+z: Nat, +gate: Bool, +from: Nat) -> {B.skip_if(gate, Sw.no(z, from)) == eM_Nat(z, B.skip_if(gate, from)) : Maybe<&2, Nat>}:
  match gate:
    case True{}:
      {==}
    case False{}:
      {==}

def same_hub(+z: Nat, +held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.hub(held, giver(z, held, from), gate, age, sand, coal, silicon, eL_Part(z, parts), t, Sw.no(z, me), eL_Way(z, near), e_Work(z, w)) == e_Moved(z, B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : B.Moved}:
  match held:
    case None{}:
      {==}
    case Some{+y_1}:
      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, w)), eL_Cell(z, B.cells_of(w)), same_cells_of(z, w, h_w)) : {B.hub_go(B.scan(eL_Way(z, near), B.cycle(y_1, sand, coal, silicon), eL_Part(z, parts), _, B.plain(Sw.no(z, me)), B.only(y_1, B.skip_if(gate, Sw.no(z, from)))), eL_Part(z, parts), t, Sw.no(z, me), y_1, Sw.no(z, from), gate, Nat.min(8n, 1n+age), sand, coal, silicon, e_Work(z, w)) == e_Moved(z, B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : B.Moved}
      %Equal.sym(B.From, B.plain(Sw.no(z, me)), e_From(z, B.plain(me)), same_plain(z, me)) : {B.hub_go(B.scan(eL_Way(z, near), B.cycle(y_1, sand, coal, silicon), eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.only(y_1, B.skip_if(gate, Sw.no(z, from)))), eL_Part(z, parts), t, Sw.no(z, me), y_1, Sw.no(z, from), gate, Nat.min(8n, 1n+age), sand, coal, silicon, e_Work(z, w)) == e_Moved(z, B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : B.Moved}
      %Equal.sym(Maybe<&2, Nat>, B.skip_if(gate, Sw.no(z, from)), eM_Nat(z, B.skip_if(gate, from)), same_skip_if(z, gate, from)) : {B.hub_go(B.scan(eL_Way(z, near), B.cycle(y_1, sand, coal, silicon), eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), e_From(z, B.plain(me)), B.only(y_1, _)), eL_Part(z, parts), t, Sw.no(z, me), y_1, Sw.no(z, from), gate, Nat.min(8n, 1n+age), sand, coal, silicon, e_Work(z, w)) == e_Moved(z, B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : B.Moved}
      %Equal.sym(B.Offer, B.only(y_1, eM_Nat(z, B.skip_if(gate, from))), e_Offer(z, B.only(y_1, B.skip_if(gate, from))), same_only(z, y_1, B.skip_if(gate, from))) : {B.hub_go(B.scan(eL_Way(z, near), B.cycle(y_1, sand, coal, silicon), eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), e_From(z, B.plain(me)), _), eL_Part(z, parts), t, Sw.no(z, me), y_1, Sw.no(z, from), gate, Nat.min(8n, 1n+age), sand, coal, silicon, e_Work(z, w)) == e_Moved(z, B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Found>, B.scan(eL_Way(z, near), B.cycle(y_1, sand, coal, silicon), eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), e_From(z, B.plain(me)), e_Offer(z, B.only(y_1, B.skip_if(gate, from)))), eM_Found(z, B.scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from)))), same_scan(z, near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from)), h_parts, keep_cells_of(z, w, h_w))) : {B.hub_go(_, eL_Part(z, parts), t, Sw.no(z, me), y_1, Sw.no(z, from), gate, Nat.min(8n, 1n+age), sand, coal, silicon, e_Work(z, w)) == e_Moved(z, B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w)) : B.Moved}
      same_hub_go(z, B.scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from))), parts, t, me, y_1, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w, h_parts, h_w)

def keep_hub(+z: Nat, +held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w))):
  match held:
    case None{}:
      h_w
    case Some{+y_1}:
      keep_hub_go(z, B.scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from))), parts, t, me, y_1, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w, h_w)

def same_ripe_give(+z: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.ripe_give(ripe, eL_Part(z, parts), t, eM_Nat(z, to), dir, e_From(z, f), item, e_Work(z, w)) == eM_Work(z, B.ripe_give(ripe, parts, t, to, dir, f, item, w)) : Maybe<&2, B.Work>}:
  match ripe:
    case True{}:
      same_give(z, parts, t, to, dir, f, item, w, h_parts, h_w)
    case False{}:
      {==}

def keep_ripe_give(+z: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fitsM_Work(z, B.ripe_give(ripe, parts, t, to, dir, f, item, w))):
  match ripe:
    case True{}:
      keep_give(z, parts, t, to, dir, f, item, w, h_w)
    case False{}:
      {==}

def e_Passed(+z: Nat, x: B.Passed) -> B.Passed:
  match x:
    case B.Passed{rest, work}:
      B.Passed{rest, e_Work(z, work)}

def same_lane_go(+z: Nat, +got: Maybe<&2, B.Work>, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work, +h_got: M.Yes(fitsM_Work(z, got)), +h_w: M.Yes(fits_Work(z, w))) -> {B.lane_go(eM_Work(z, got), item, age, rest, e_Work(z, w)) == e_Passed(z, B.lane_go(got, item, age, rest, w)) : B.Passed}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def keep_lane_go(+z: Nat, +got: Maybe<&2, B.Work>, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work, +h_got: M.Yes(fitsM_Work(z, got)), +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Passed(z, B.lane_go(got, item, age, rest, w))):
  match got:
    case None{}:
      h_w
    case Some{+y_1}:
      h_got

def same_lane(+z: Nat, +q: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.lane(q, wait, eL_Part(z, parts), t, eM_Nat(z, to), dir, e_From(z, f), e_Work(z, w)) == e_Passed(z, B.lane(q, wait, parts, t, to, dir, f, w)) : B.Passed}:
  match q:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Parcel{+item_3, +age_4}:
          %Equal.sym(Maybe<&2, B.Work>, B.ripe_give(Nat.is_le(wait, age_4), eL_Part(z, parts), t, eM_Nat(z, to), dir, e_From(z, f), item_3, e_Work(z, w)), eM_Work(z, B.ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w)), same_ripe_give(z, Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w, h_parts, h_w)) : {B.lane_go(_, item_3, age_4, r_2, e_Work(z, w)) == e_Passed(z, B.lane(Con{B.Parcel{item_3, age_4}, r_2}, wait, parts, t, to, dir, f, w)) : B.Passed}
          same_lane_go(z, B.ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w), item_3, age_4, r_2, w, keep_ripe_give(z, Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w, h_w), h_w)

def keep_lane(+z: Nat, +q: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Passed(z, B.lane(q, wait, parts, t, to, dir, f, w))):
  match q:
    case Nil{}:
      h_w
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Parcel{+item_3, +age_4}:
          keep_lane_go(z, B.ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w), item_3, age_4, r_2, w, keep_ripe_give(z, Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w, h_w), h_w)

def same_cross_s(+z: Nat, +ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick, +h_ps: M.Yes(fits_Passed(z, ps))) -> {B.cross_s(e_Passed(z, ps), e, n, w, t) == e_Moved(z, B.cross_s(ps, e, n, w, t)) : B.Moved}:
  match ps:
    case B.Passed{+rest_1, +work_2}:
      {==}

def keep_cross_s(+z: Nat, +ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick, +h_ps: M.Yes(fits_Passed(z, ps))) -> M.Yes(fits_Moved(z, B.cross_s(ps, e, n, w, t))):
  match ps:
    case B.Passed{+rest_1, +work_2}:
      h_ps

def same_cross_w(+z: Nat, +pw: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +h_pw: M.Yes(fits_Passed(z, pw)), +h_parts: M.Yes(fitsL_Part(z, parts))) -> {B.cross_w(e_Passed(z, pw), e, n, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross_w(pw, e, n, s, parts, t, me, near)) : B.Moved}:
  match pw:
    case B.Passed{+rest_1, +work_2}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near), Game.South{}), eM_Nat(z, B.pick4(near, Game.South{})), same_pick4(z, near, Game.South{})) : {B.cross_s(B.lane(s, 26n, eL_Part(z, parts), t, _, Game.South{}, B.plain(Sw.no(z, me)), e_Work(z, work_2)), e, n, rest_1, t) == e_Moved(z, B.cross_w(B.Passed{rest_1, work_2}, e, n, s, parts, t, me, near)) : B.Moved}
      %Equal.sym(B.From, B.plain(Sw.no(z, me)), e_From(z, B.plain(me)), same_plain(z, me)) : {B.cross_s(B.lane(s, 26n, eL_Part(z, parts), t, eM_Nat(z, B.pick4(near, Game.South{})), Game.South{}, _, e_Work(z, work_2)), e, n, rest_1, t) == e_Moved(z, B.cross_w(B.Passed{rest_1, work_2}, e, n, s, parts, t, me, near)) : B.Moved}
      %Equal.sym(B.Passed, B.lane(s, 26n, eL_Part(z, parts), t, eM_Nat(z, B.pick4(near, Game.South{})), Game.South{}, e_From(z, B.plain(me)), e_Work(z, work_2)), e_Passed(z, B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2)), same_lane(z, s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2, h_parts, h_pw)) : {B.cross_s(_, e, n, rest_1, t) == e_Moved(z, B.cross_w(B.Passed{rest_1, work_2}, e, n, s, parts, t, me, near)) : B.Moved}
      same_cross_s(z, B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2), e, n, rest_1, t, keep_lane(z, s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2, h_pw))

def keep_cross_w(+z: Nat, +pw: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +h_pw: M.Yes(fits_Passed(z, pw))) -> M.Yes(fits_Moved(z, B.cross_w(pw, e, n, s, parts, t, me, near))):
  match pw:
    case B.Passed{+rest_1, +work_2}:
      keep_cross_s(z, B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2), e, n, rest_1, t, keep_lane(z, s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2, h_pw))

def same_cross_n(+z: Nat, +pn: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +h_pn: M.Yes(fits_Passed(z, pn)), +h_parts: M.Yes(fitsL_Part(z, parts))) -> {B.cross_n(e_Passed(z, pn), e, w, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross_n(pn, e, w, s, parts, t, me, near)) : B.Moved}:
  match pn:
    case B.Passed{+rest_1, +work_2}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near), Game.West{}), eM_Nat(z, B.pick4(near, Game.West{})), same_pick4(z, near, Game.West{})) : {B.cross_w(B.lane(w, 26n, eL_Part(z, parts), t, _, Game.West{}, B.plain(Sw.no(z, me)), e_Work(z, work_2)), e, rest_1, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross_n(B.Passed{rest_1, work_2}, e, w, s, parts, t, me, near)) : B.Moved}
      %Equal.sym(B.From, B.plain(Sw.no(z, me)), e_From(z, B.plain(me)), same_plain(z, me)) : {B.cross_w(B.lane(w, 26n, eL_Part(z, parts), t, eM_Nat(z, B.pick4(near, Game.West{})), Game.West{}, _, e_Work(z, work_2)), e, rest_1, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross_n(B.Passed{rest_1, work_2}, e, w, s, parts, t, me, near)) : B.Moved}
      %Equal.sym(B.Passed, B.lane(w, 26n, eL_Part(z, parts), t, eM_Nat(z, B.pick4(near, Game.West{})), Game.West{}, e_From(z, B.plain(me)), e_Work(z, work_2)), e_Passed(z, B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2)), same_lane(z, w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2, h_parts, h_pn)) : {B.cross_w(_, e, rest_1, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross_n(B.Passed{rest_1, work_2}, e, w, s, parts, t, me, near)) : B.Moved}
      same_cross_w(z, B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2), e, rest_1, s, parts, t, me, near, keep_lane(z, w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2, h_pn), h_parts)

def keep_cross_n(+z: Nat, +pn: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +h_pn: M.Yes(fits_Passed(z, pn))) -> M.Yes(fits_Moved(z, B.cross_n(pn, e, w, s, parts, t, me, near))):
  match pn:
    case B.Passed{+rest_1, +work_2}:
      keep_cross_w(z, B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2), e, rest_1, s, parts, t, me, near, keep_lane(z, w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2, h_pn))

def same_cross_e(+z: Nat, +pe: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +h_pe: M.Yes(fits_Passed(z, pe)), +h_parts: M.Yes(fitsL_Part(z, parts))) -> {B.cross_e(e_Passed(z, pe), n, w, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross_e(pe, n, w, s, parts, t, me, near)) : B.Moved}:
  match pe:
    case B.Passed{+rest_1, +work_2}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near), Game.North{}), eM_Nat(z, B.pick4(near, Game.North{})), same_pick4(z, near, Game.North{})) : {B.cross_n(B.lane(n, 26n, eL_Part(z, parts), t, _, Game.North{}, B.plain(Sw.no(z, me)), e_Work(z, work_2)), rest_1, w, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross_e(B.Passed{rest_1, work_2}, n, w, s, parts, t, me, near)) : B.Moved}
      %Equal.sym(B.From, B.plain(Sw.no(z, me)), e_From(z, B.plain(me)), same_plain(z, me)) : {B.cross_n(B.lane(n, 26n, eL_Part(z, parts), t, eM_Nat(z, B.pick4(near, Game.North{})), Game.North{}, _, e_Work(z, work_2)), rest_1, w, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross_e(B.Passed{rest_1, work_2}, n, w, s, parts, t, me, near)) : B.Moved}
      %Equal.sym(B.Passed, B.lane(n, 26n, eL_Part(z, parts), t, eM_Nat(z, B.pick4(near, Game.North{})), Game.North{}, e_From(z, B.plain(me)), e_Work(z, work_2)), e_Passed(z, B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2)), same_lane(z, n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2, h_parts, h_pe)) : {B.cross_n(_, rest_1, w, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross_e(B.Passed{rest_1, work_2}, n, w, s, parts, t, me, near)) : B.Moved}
      same_cross_n(z, B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2), rest_1, w, s, parts, t, me, near, keep_lane(z, n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2, h_pe), h_parts)

def keep_cross_e(+z: Nat, +pe: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +h_pe: M.Yes(fits_Passed(z, pe))) -> M.Yes(fits_Moved(z, B.cross_e(pe, n, w, s, parts, t, me, near))):
  match pe:
    case B.Passed{+rest_1, +work_2}:
      keep_cross_n(z, B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2), rest_1, w, s, parts, t, me, near, keep_lane(z, n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2, h_pe))

def same_cross(+z: Nat, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_v: M.Yes(fits_Work(z, v))) -> {B.cross(e, n, w, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near), e_Work(z, v)) == e_Moved(z, B.cross(e, n, w, s, parts, t, me, near, v)) : B.Moved}:
  %Equal.sym(Maybe<&2, Nat>, B.pick4(e_Four(z, near), Game.East{}), eM_Nat(z, B.pick4(near, Game.East{})), same_pick4(z, near, Game.East{})) : {B.cross_e(B.lane(e, 26n, eL_Part(z, parts), t, _, Game.East{}, B.plain(Sw.no(z, me)), e_Work(z, v)), n, w, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross(e, n, w, s, parts, t, me, near, v)) : B.Moved}
  %Equal.sym(B.From, B.plain(Sw.no(z, me)), e_From(z, B.plain(me)), same_plain(z, me)) : {B.cross_e(B.lane(e, 26n, eL_Part(z, parts), t, eM_Nat(z, B.pick4(near, Game.East{})), Game.East{}, _, e_Work(z, v)), n, w, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross(e, n, w, s, parts, t, me, near, v)) : B.Moved}
  %Equal.sym(B.Passed, B.lane(e, 26n, eL_Part(z, parts), t, eM_Nat(z, B.pick4(near, Game.East{})), Game.East{}, e_From(z, B.plain(me)), e_Work(z, v)), e_Passed(z, B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v)), same_lane(z, e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v, h_parts, h_v)) : {B.cross_e(_, n, w, s, eL_Part(z, parts), t, Sw.no(z, me), e_Four(z, near)) == e_Moved(z, B.cross(e, n, w, s, parts, t, me, near, v)) : B.Moved}
  same_cross_e(z, B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near, keep_lane(z, e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v, h_v), h_parts)

def keep_cross(+z: Nat, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work, +h_v: M.Yes(fits_Work(z, v))) -> M.Yes(fits_Moved(z, B.cross(e, n, w, s, parts, t, me, near, v))):
  keep_cross_e(z, B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near, keep_lane(z, e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v, h_v))

def same_linked(+z: Nat, +me: Nat) -> {B.linked(Sw.no(z, me)) == e_From(z, B.linked(me)) : B.From}:
  {==}

def same_bridge_out(+z: Nat, +beat: Bool, +q: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.bridge_out(beat, q, eL_Part(z, parts), t, Sw.no(z, me), Sw.no(z, to), dir, e_Work(z, w)) == e_Passed(z, B.bridge_out(beat, q, parts, t, me, to, dir, w)) : B.Passed}:
  match beat:
    case True{}:
      %Equal.sym(B.From, B.linked(Sw.no(z, me)), e_From(z, B.linked(me)), same_linked(z, me)) : {B.lane(q, 74n, eL_Part(z, parts), t, Some{Sw.no(z, to)}, dir, _, e_Work(z, w)) == e_Passed(z, B.bridge_out(True{}, q, parts, t, me, to, dir, w)) : B.Passed}
      same_lane(z, q, 74n, parts, t, Some{to}, dir, B.linked(me), w, h_parts, h_w)
    case False{}:
      {==}

def keep_bridge_out(+z: Nat, +beat: Bool, +q: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Passed(z, B.bridge_out(beat, q, parts, t, me, to, dir, w))):
  match beat:
    case True{}:
      keep_lane(z, q, 74n, parts, t, Some{to}, dir, B.linked(me), w, h_w)
    case False{}:
      h_w

def same_bridge_done(+z: Nat, +ps: B.Passed, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +h_ps: M.Yes(fits_Passed(z, ps))) -> {B.bridge_done(e_Passed(z, ps), sand, coal, silicon, take, turn) == e_Moved(z, B.bridge_done(ps, sand, coal, silicon, take, turn)) : B.Moved}:
  match ps:
    case B.Passed{+rest_1, +work_2}:
      {==}

def keep_bridge_done(+z: Nat, +ps: B.Passed, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +h_ps: M.Yes(fits_Passed(z, ps))) -> M.Yes(fits_Moved(z, B.bridge_done(ps, sand, coal, silicon, take, turn))):
  match ps:
    case B.Passed{+rest_1, +work_2}:
      h_ps

def same_bridge(+z: Nat, +tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.bridge(tk, buffer, turn, eL_Part(z, parts), t, Sw.no(z, me), Sw.no(z, to), dir, e_Work(z, w)) == e_Moved(z, B.bridge(tk, buffer, turn, parts, t, me, to, dir, w)) : B.Moved}:
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      %Equal.sym(B.Passed, B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), eL_Part(z, parts), t, Sw.no(z, me), Sw.no(z, to), dir, e_Work(z, w)), e_Passed(z, B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w)), same_bridge_out(z, B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w, h_parts, h_w)) : {B.bridge_done(_, sand_2, coal_3, silicon_4, take_5, turn) == e_Moved(z, B.bridge(B.Taken{item_1, sand_2, coal_3, silicon_4, take_5}, buffer, turn, parts, t, me, to, dir, w)) : B.Moved}
      same_bridge_done(z, B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w), sand_2, coal_3, silicon_4, take_5, turn, keep_bridge_out(z, B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w, h_w))

def keep_bridge(+z: Nat, +tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.bridge(tk, buffer, turn, parts, t, me, to, dir, w))):
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      keep_bridge_done(z, B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w), sand_2, coal_3, silicon_4, take_5, turn, keep_bridge_out(z, B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w, h_w))

def same_phase_back(+z: Nat, +got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work, +h_got: M.Yes(fitsM_Work(z, got)), +h_w: M.Yes(fits_Work(z, w))) -> {B.phase_back(eM_Work(z, got), i, sand, coal, silicon, take, turn, count, e_Work(z, w)) == e_Moved(z, B.phase_back(got, i, sand, coal, silicon, take, turn, count, w)) : B.Moved}:
  match got:
    case None{}:
      %Equal.sym(B.Cell, B.stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{}), e_Cell(z, B.stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{})), same_stock_add(z, i, sand, coal, silicon, take, turn, Nil{}, count, True{})) : {B.Moved{_, e_Work(z, w)} == e_Moved(z, B.phase_back(None{}, i, sand, coal, silicon, take, turn, count, w)) : B.Moved}
      {==}
    case Some{+y_1}:
      {==}

def keep_phase_back(+z: Nat, +got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work, +h_got: M.Yes(fitsM_Work(z, got)), +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.phase_back(got, i, sand, coal, silicon, take, turn, count, w))):
  match got:
    case None{}:
      h_w
    case Some{+y_1}:
      h_got

def same_phase_sent(+z: Nat, +tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.phase_sent(tk, count, turn, eL_Part(z, parts), t, Sw.no(z, me), Sw.no(z, to), dir, e_Work(z, w)) == e_Moved(z, B.phase_sent(tk, count, turn, parts, t, me, to, dir, w)) : B.Moved}:
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      match item_1:
        case None{}:
          {==}
        case Some{+y_6}:
          %Equal.sym(B.From, B.linked(Sw.no(z, me)), e_From(z, B.linked(me)), same_linked(z, me)) : {B.phase_back(B.give(eL_Part(z, parts), t, Some{Sw.no(z, to)}, dir, _, y_6, e_Work(z, w)), y_6, sand_2, coal_3, silicon_4, take_5, turn, count, e_Work(z, w)) == e_Moved(z, B.phase_sent(B.Taken{Some{y_6}, sand_2, coal_3, silicon_4, take_5}, count, turn, parts, t, me, to, dir, w)) : B.Moved}
          %Equal.sym(Maybe<&2, B.Work>, B.give(eL_Part(z, parts), t, Some{Sw.no(z, to)}, dir, e_From(z, B.linked(me)), y_6, e_Work(z, w)), eM_Work(z, B.give(parts, t, Some{to}, dir, B.linked(me), y_6, w)), same_give(z, parts, t, Some{to}, dir, B.linked(me), y_6, w, h_parts, h_w)) : {B.phase_back(_, y_6, sand_2, coal_3, silicon_4, take_5, turn, count, e_Work(z, w)) == e_Moved(z, B.phase_sent(B.Taken{Some{y_6}, sand_2, coal_3, silicon_4, take_5}, count, turn, parts, t, me, to, dir, w)) : B.Moved}
          same_phase_back(z, B.give(parts, t, Some{to}, dir, B.linked(me), y_6, w), y_6, sand_2, coal_3, silicon_4, take_5, turn, count, w, keep_give(z, parts, t, Some{to}, dir, B.linked(me), y_6, w, h_w), h_w)

def keep_phase_sent(+z: Nat, +tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.phase_sent(tk, count, turn, parts, t, me, to, dir, w))):
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      match item_1:
        case None{}:
          h_w
        case Some{+y_6}:
          keep_phase_back(z, B.give(parts, t, Some{to}, dir, B.linked(me), y_6, w), y_6, sand_2, coal_3, silicon_4, take_5, turn, count, w, keep_give(z, parts, t, Some{to}, dir, B.linked(me), y_6, w, h_w), h_w)

def same_phase_go(+z: Nat, +now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.phase_go(now, count, take, sand, coal, silicon, turn, eL_Part(z, parts), t, Sw.no(z, me), Sw.no(z, to), dir, e_Work(z, w)) == e_Moved(z, B.phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w)) : B.Moved}:
  match now:
    case True{}:
      same_phase_sent(z, B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, h_parts, h_w)
    case False{}:
      {==}

def keep_phase_go(+z: Nat, +now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w))):
  match now:
    case True{}:
      keep_phase_sent(z, B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, h_w)
    case False{}:
      h_w

def same_stock_less(+z: Nat, +item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat) -> {B.stock_less(item, sand, coal, silicon, take, turn, buffer, count) == e_Cell(z, B.stock_less(item, sand, coal, silicon, take, turn, buffer, count)) : B.Cell}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def same_out_go(+z: Nat, +s: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +w: B.Work, +h_s: M.Yes(fitsM_Sent(z, s)), +h_w: M.Yes(fits_Work(z, w))) -> {B.out_go(eM_Sent(z, s), sand, coal, silicon, take, turn, buffer, count, e_Work(z, w)) == e_Moved(z, B.out_go(s, sand, coal, silicon, take, turn, buffer, count, w)) : B.Moved}:
  match s:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          %Equal.sym(B.Cell, B.stock_less(item_3, sand, coal, silicon, take, turn_2, buffer, count), e_Cell(z, B.stock_less(item_3, sand, coal, silicon, take, turn_2, buffer, count)), same_stock_less(z, item_3, sand, coal, silicon, take, turn_2, buffer, count)) : {B.Moved{_, e_Work(z, work_4)} == e_Moved(z, B.out_go(Some{B.Sent{turn_2, item_3, work_4}}, sand, coal, silicon, take, turn, buffer, count, w)) : B.Moved}
          {==}

def keep_out_go(+z: Nat, +s: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +w: B.Work, +h_s: M.Yes(fitsM_Sent(z, s)), +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.out_go(s, sand, coal, silicon, take, turn, buffer, count, w))):
  match s:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          h_s

def same_hand_out(+z: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +open: B.Sides, +near: +List<B.Way>, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.hand_out(sand, coal, silicon, take, turn, buffer, count, eL_Part(z, parts), t, Sw.no(z, me), open, eL_Way(z, near), e_Work(z, w)) == e_Moved(z, B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : B.Moved}:
  %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, w)), eL_Cell(z, B.cells_of(w)), same_cells_of(z, w, h_w)) : {B.out_go(B.emit(B.scan(eL_Way(z, near), turn, eL_Part(z, parts), _, B.plain(Sw.no(z, me)), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), eL_Part(z, parts), t, B.plain(Sw.no(z, me)), e_Work(z, w)), sand, coal, silicon, take, turn, buffer, count, e_Work(z, w)) == e_Moved(z, B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : B.Moved}
  %Equal.sym(B.From, B.plain(Sw.no(z, me)), e_From(z, B.plain(me)), same_plain(z, me)) : {B.out_go(B.emit(B.scan(eL_Way(z, near), turn, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), _, B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), eL_Part(z, parts), t, _, e_Work(z, w)), sand, coal, silicon, take, turn, buffer, count, e_Work(z, w)) == e_Moved(z, B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : B.Moved}
  %Equal.sym(Maybe<&2, B.Found>, B.scan(eL_Way(z, near), turn, eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), e_From(z, B.plain(me)), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), eM_Found(z, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}})), same_scan(z, near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}, h_parts, keep_cells_of(z, w, h_w))) : {B.out_go(B.emit(_, eL_Part(z, parts), t, e_From(z, B.plain(me)), e_Work(z, w)), sand, coal, silicon, take, turn, buffer, count, e_Work(z, w)) == e_Moved(z, B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : B.Moved}
  %Equal.sym(Maybe<&2, B.Sent>, B.emit(eM_Found(z, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}})), eL_Part(z, parts), t, e_From(z, B.plain(me)), e_Work(z, w)), eM_Sent(z, B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w)), same_emit(z, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w, h_parts, h_w)) : {B.out_go(_, sand, coal, silicon, take, turn, buffer, count, e_Work(z, w)) == e_Moved(z, B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)) : B.Moved}
  same_out_go(z, B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), sand, coal, silicon, take, turn, buffer, count, w, keep_emit(z, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w, h_w), h_w)

def keep_hand_out(+z: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +open: B.Sides, +near: +List<B.Way>, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w))):
  keep_out_go(z, B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), sand, coal, silicon, take, turn, buffer, count, w, keep_emit(z, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w, h_w), h_w)

def same_span(+z: Nat, +to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.span(eM_Way(z, to), phase, powered, open, eL_Way(z, near), sand, coal, silicon, take, turn, buffer, count, had, eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w)) : B.Moved}:
  match to:
    case None{}:
      same_hand_out(z, sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w, h_parts, h_w)
    case Some{+y_1}:
      match y_1:
        case B.Way{+to_2, +dir_3}:
          match phase:
            case True{}:
              same_phase_go(z, Nat.is_le(2n, Nat.add(count, M.ones((B.warm_of(t) && (powered && had))))), Nat.add(count, M.ones((B.warm_of(t) && (powered && had)))), take, sand, coal, silicon, turn, parts, t, me, to_2, dir_3, w, h_parts, h_w)
            case False{}:
              same_bridge(z, B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, to_2, dir_3, w, h_parts, h_w)

def keep_span(+z: Nat, +to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w))):
  match to:
    case None{}:
      keep_hand_out(z, sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w, h_w)
    case Some{+y_1}:
      match y_1:
        case B.Way{+to_2, +dir_3}:
          match phase:
            case True{}:
              keep_phase_go(z, Nat.is_le(2n, Nat.add(count, M.ones((B.warm_of(t) && (powered && had))))), Nat.add(count, M.ones((B.warm_of(t) && (powered && had)))), take, sand, coal, silicon, turn, parts, t, me, to_2, dir_3, w, h_w)
            case False{}:
              keep_bridge(z, B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, to_2, dir_3, w, h_w)

def same_gives(+z: Nat, +c: Maybe<&2, B.Cell>, +item: M.Item) -> {B.gives(eM_Cell(z, c), item) == B.gives(c, item) : Bool}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Belt{+load_2, +low_3, +nap_4}:
          {==}
        case B.Smelt{+coal_5, +sand_6, +made_7, +progress_8, +turn_9}:
          {==}
        case B.Held{+item_10, +from_11, +gate_12, +age_13, +sand_14, +coal_15, +silicon_16}:
          {==}
        case B.Lanes{+seen_17, +e_18, +n_19, +w_20, +s_21}:
          {==}
        case B.Stock{+sand_22, +coal_23, +silicon_24, +take_25, +turn_26, +buffer_27, +count_28, +had_29}:
          {==}
        case B.Flips{+e_30, +n_31, +w_32, +s_33}:
          {==}
        case B.Lift{+timer_34, +last_35, +partners_36}:
          {==}
        case B.Tray{+last_37, +count_38, +full_39, +cool_40, +warm_41, +turn_42}:
          {==}
        case B.Still{}:
          {==}

def same_gives_at(+z: Nat, +p: Maybe<&2, B.Part>, +c: Maybe<&2, B.Cell>, +item: M.Item) -> {B.gives_at(eM_Part(z, p), eM_Cell(z, c), item) == B.gives_at(p, c, item) : Bool}:
  match p:
    case None{}:
      same_gives(z, c, item)
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          same_gives(z, c, item)
        case B.Oven{+powered_7, +gain_8, +full_9, +near_10}:
          same_gives(z, c, item)
        case B.Hub{+near_11}:
          same_gives(z, c, item)
        case B.Cross{+near_12}:
          same_gives(z, c, item)
        case B.Span{+phase_13, +powered_14, +to_15, +open_16, +near_17}:
          same_gives(z, c, item)
        case B.Gate{+kind_18, +item_19, +near_20}:
          same_gives(z, c, item)
        case B.Lifter{+item_21, +unit_22, +full_23}:
          same_gives(z, c, item)
        case B.Stack{+dock_24, +front_25, +near_26}:
          match c:
            case None{}:
              {==}
            case Some{+y_27}:
              match y_27:
                case B.Belt{+load_28, +low_29, +nap_30}:
                  {==}
                case B.Smelt{+coal_31, +sand_32, +made_33, +progress_34, +turn_35}:
                  {==}
                case B.Held{+item_36, +from_37, +gate_38, +age_39, +sand_40, +coal_41, +silicon_42}:
                  {==}
                case B.Lanes{+seen_43, +e_44, +n_45, +w_46, +s_47}:
                  {==}
                case B.Stock{+sand_48, +coal_49, +silicon_50, +take_51, +turn_52, +buffer_53, +count_54, +had_55}:
                  {==}
                case B.Flips{+e_56, +n_57, +w_58, +s_59}:
                  {==}
                case B.Lift{+timer_60, +last_61, +partners_62}:
                  {==}
                case B.Tray{+last_63, +count_64, +full_65, +cool_66, +warm_67, +turn_68}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Sink{}:
          same_gives(z, c, item)
        case B.Fixed{}:
          same_gives(z, c, item)

def same_load_of(+z: Nat, +c: Maybe<&2, B.Cell>, +item: M.Item) -> {B.load_of(eM_Cell(z, c), item) == B.load_of(c, item) : Nat}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Belt{+load_2, +low_3, +nap_4}:
          {==}
        case B.Smelt{+coal_5, +sand_6, +made_7, +progress_8, +turn_9}:
          {==}
        case B.Held{+item_10, +from_11, +gate_12, +age_13, +sand_14, +coal_15, +silicon_16}:
          {==}
        case B.Lanes{+seen_17, +e_18, +n_19, +w_20, +s_21}:
          {==}
        case B.Stock{+sand_22, +coal_23, +silicon_24, +take_25, +turn_26, +buffer_27, +count_28, +had_29}:
          {==}
        case B.Flips{+e_30, +n_31, +w_32, +s_33}:
          {==}
        case B.Lift{+timer_34, +last_35, +partners_36}:
          {==}
        case B.Tray{+last_37, +count_38, +full_39, +cool_40, +warm_41, +turn_42}:
          {==}
        case B.Still{}:
          {==}

def e_Stat(+z: Nat, x: B.Stat) -> B.Stat:
  match x:
    case B.Stat{to, dir, used, load, gives, takes}:
      B.Stat{Sw.no(z, to), dir, used, load, gives, takes}

def eL_Stat(+z: Nat, xs: +List<B.Stat>) -> +List<B.Stat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Stat(z, x) <> eL_Stat(z, r)

def same_stats(+z: Nat, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_cells: M.Yes(fitsL_Cell(z, cells))) -> {B.stats(eL_Partner(z, ps), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), item) == eL_Stat(z, B.stats(ps, parts, cells, me, item)) : +List<B.Stat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Partner{+to_3, +dir_4, +used_5}:
          %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, eL_Cell(z, cells), Sw.no(z, to_3)), eM_Cell(z, List.get(&2, B.Cell, cells, to_3)), get_Cell(z, cells, to_3, h_cells)) : {Con{B.Stat{Sw.no(z, to_3), dir_4, used_5, B.load_of(_, item), B.gives_at(List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to_3)), _, item), B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_3)}, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to_3)), _, dir_4, B.plain(Sw.no(z, me)), item)}, B.stats(eL_Partner(z, r_2), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), item)} == eL_Stat(z, B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          %Equal.sym(Nat, B.load_of(eM_Cell(z, List.get(&2, B.Cell, cells, to_3)), item), B.load_of(List.get(&2, B.Cell, cells, to_3), item), same_load_of(z, List.get(&2, B.Cell, cells, to_3), item)) : {Con{B.Stat{Sw.no(z, to_3), dir_4, used_5, _, B.gives_at(List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to_3)), eM_Cell(z, List.get(&2, B.Cell, cells, to_3)), item), B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_3)}, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to_3)), eM_Cell(z, List.get(&2, B.Cell, cells, to_3)), dir_4, B.plain(Sw.no(z, me)), item)}, B.stats(eL_Partner(z, r_2), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), item)} == eL_Stat(z, B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, to_3)), eM_Part(z, List.get(&2, B.Part, parts, to_3)), get_Part(z, parts, to_3, h_parts)) : {Con{B.Stat{Sw.no(z, to_3), dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(_, eM_Cell(z, List.get(&2, B.Cell, cells, to_3)), item), B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_3)}, _, eM_Cell(z, List.get(&2, B.Cell, cells, to_3)), dir_4, B.plain(Sw.no(z, me)), item)}, B.stats(eL_Partner(z, r_2), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), item)} == eL_Stat(z, B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          %Equal.sym(Bool, B.gives_at(eM_Part(z, List.get(&2, B.Part, parts, to_3)), eM_Cell(z, List.get(&2, B.Cell, cells, to_3)), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), same_gives_at(z, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item)) : {Con{B.Stat{Sw.no(z, to_3), dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), _, B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_3)}, eM_Part(z, List.get(&2, B.Part, parts, to_3)), eM_Cell(z, List.get(&2, B.Cell, cells, to_3)), dir_4, B.plain(Sw.no(z, me)), item)}, B.stats(eL_Partner(z, r_2), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), item)} == eL_Stat(z, B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          %Equal.sym(B.From, B.plain(Sw.no(z, me)), e_From(z, B.plain(me)), same_plain(z, me)) : {Con{B.Stat{Sw.no(z, to_3), dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_3)}, eM_Part(z, List.get(&2, B.Part, parts, to_3)), eM_Cell(z, List.get(&2, B.Cell, cells, to_3)), dir_4, _, item)}, B.stats(eL_Partner(z, r_2), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), item)} == eL_Stat(z, B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(z, parts), eL_Cell(z, cells), Some{Sw.no(z, to_3)}, eM_Part(z, List.get(&2, B.Part, parts, to_3)), eM_Cell(z, List.get(&2, B.Cell, cells, to_3)), dir_4, e_From(z, B.plain(me)), item), B.accepts(3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item), same_accepts(z, 3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item, h_parts, h_cells, known_some(List.get(&2, B.Part, parts, to_3), to_3))) : {Con{B.Stat{Sw.no(z, to_3), dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), _}, B.stats(eL_Partner(z, r_2), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), item)} == eL_Stat(z, B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          %Equal.sym(+List<B.Stat>, B.stats(eL_Partner(z, r_2), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), item), eL_Stat(z, B.stats(r_2, parts, cells, me, item)), same_stats(z, r_2, parts, cells, me, item, h_parts, h_cells)) : {Con{B.Stat{Sw.no(z, to_3), dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), B.accepts(3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item)}, _} == eL_Stat(z, B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item)) : +List<B.Stat>}
          {==}

def same_distinct(+z: Nat, +ss: +List<B.Stat>, +giver: Bool, +taker: Bool) -> {B.distinct(eL_Stat(z, ss), giver, taker) == B.distinct(ss, giver, taker) : Bool}:
  match ss:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Stat{+to_3, +dir_4, +used_5, +load_6, +gives_7, +takes_8}:
          %Equal.sym(Bool, B.distinct(eL_Stat(z, r_2), (giver || gives_7), (taker || takes_8)), B.distinct(r_2, (giver || gives_7), (taker || takes_8)), same_distinct(z, r_2, (giver || gives_7), (taker || takes_8))) : {(((giver && takes_8) || (taker && gives_7)) || _) == B.distinct(Con{B.Stat{to_3, dir_4, used_5, load_6, gives_7, takes_8}, r_2}, giver, taker) : Bool}
          {==}

def e_Chosen(+z: Nat, x: B.Chosen) -> B.Chosen:
  match x:
    case B.Chosen{item, stats}:
      B.Chosen{item, eL_Stat(z, stats)}

def eM_Chosen(z: Nat, x: Maybe<&2, B.Chosen>) -> Maybe<&2, B.Chosen>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Chosen(z, y)}

def same_chosen(+z: Nat, +yes: Bool, +item: M.Item, +ss: +List<B.Stat>) -> {B.chosen(yes, item, eL_Stat(z, ss)) == eM_Chosen(z, B.chosen(yes, item, ss)) : Maybe<&2, B.Chosen>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def same_try(+z: Nat, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_cells: M.Yes(fitsL_Cell(z, cells))) -> {B.try(eL_Partner(z, ps), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), item) == eM_Chosen(z, B.try(ps, parts, cells, me, item)) : Maybe<&2, B.Chosen>}:
  %Equal.sym(+List<B.Stat>, B.stats(eL_Partner(z, ps), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), item), eL_Stat(z, B.stats(ps, parts, cells, me, item)), same_stats(z, ps, parts, cells, me, item, h_parts, h_cells)) : {B.chosen(B.distinct(_, False{}, False{}), item, _) == eM_Chosen(z, B.try(ps, parts, cells, me, item)) : Maybe<&2, B.Chosen>}
  %Equal.sym(Bool, B.distinct(eL_Stat(z, B.stats(ps, parts, cells, me, item)), False{}, False{}), B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{}), same_distinct(z, B.stats(ps, parts, cells, me, item), False{}, False{})) : {B.chosen(_, item, eL_Stat(z, B.stats(ps, parts, cells, me, item))) == eM_Chosen(z, B.try(ps, parts, cells, me, item)) : Maybe<&2, B.Chosen>}
  same_chosen(z, B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{}), item, B.stats(ps, parts, cells, me, item))

def chosen3(z: Nat, a: Maybe<&2, B.Chosen>, b: Maybe<&2, B.Chosen>, c: Maybe<&2, B.Chosen>) ->
    {B.or_try(eM_Chosen(z, a), u => B.or_try(eM_Chosen(z, b), v => eM_Chosen(z, c))) == eM_Chosen(z, B.or_try(a, u => B.or_try(b, v => c))) : Maybe<&2, B.Chosen>}:
  match a b:
    case Some{x} b:
      {==}
    case None{} Some{x}:
      {==}
    case None{} None{}:
      {==}

def same_choose(+z: Nat, set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat,
    +h_parts: M.Yes(fitsL_Part(z, parts)), +h_cells: M.Yes(fitsL_Cell(z, cells))) ->
    {B.choose(set, last, eL_Partner(z, ps), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me)) == eM_Chosen(z, B.choose(set, last, ps, parts, cells, me)) : Maybe<&2, B.Chosen>}:
  match set:
    case Some{+i}:
      same_try(z, ps, parts, cells, me, i, h_parts, h_cells)
    case None{}:
      +x = {B.after_item(last) : M.Item}
      +y = {B.after_item(B.after_item(last)) : M.Item}
      +a = {B.try(ps, parts, cells, me, x) : Maybe<&2, B.Chosen>}
      +b = {B.try(ps, parts, cells, me, y) : Maybe<&2, B.Chosen>}
      +c = {B.try(ps, parts, cells, me, last) : Maybe<&2, B.Chosen>}
      +nb = {B.try(eL_Partner(z, ps), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), y) : Maybe<&2, B.Chosen>}
      +nc = {B.try(eL_Partner(z, ps), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), last) : Maybe<&2, B.Chosen>}
      +end = {eM_Chosen(z, B.or_try(a, u => B.or_try(b, v => c))) : Maybe<&2, B.Chosen>}
      %Equal.sym(Maybe<&2, B.Chosen>, B.try(eL_Partner(z, ps), eL_Part(z, parts), eL_Cell(z, cells), Sw.no(z, me), x), eM_Chosen(z, a), same_try(z, ps, parts, cells, me, x, h_parts, h_cells)) :
        {B.or_try(_, u => B.or_try(nb, v => nc)) == end : Maybe<&2, B.Chosen>}
      %Equal.sym(Maybe<&2, B.Chosen>, nb, eM_Chosen(z, b), same_try(z, ps, parts, cells, me, y, h_parts, h_cells)) :
        {B.or_try(eM_Chosen(z, a), u => B.or_try(_, v => nc)) == end : Maybe<&2, B.Chosen>}
      %Equal.sym(Maybe<&2, B.Chosen>, nc, eM_Chosen(z, c), same_try(z, ps, parts, cells, me, last, h_parts, h_cells)) :
        {B.or_try(eM_Chosen(z, a), u => B.or_try(eM_Chosen(z, b), v => _)) == end : Maybe<&2, B.Chosen>}
      chosen3(z, a, b, c)

def same_bump(+z: Nat, +ss: +List<B.Stat>) -> {B.bump(eL_Stat(z, ss)) == eL_Stat(z, B.bump(ss)) : +List<B.Stat>}:
  match ss:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Stat{+to_3, +dir_4, +used_5, +load_6, +gives_7, +takes_8}:
          %Equal.sym(+List<B.Stat>, B.bump(eL_Stat(z, r_2)), eL_Stat(z, B.bump(r_2)), same_bump(z, r_2)) : {Con{B.Stat{Sw.no(z, to_3), dir_4, 1n+used_5, load_6, gives_7, takes_8}, _} == eL_Stat(z, B.bump(Con{B.Stat{to_3, dir_4, used_5, load_6, gives_7, takes_8}, r_2})) : +List<B.Stat>}
          {==}

def same_before(+z: Nat, +a: B.Stat, +b: B.Stat) -> {B.before(e_Stat(z, a), e_Stat(z, b)) == B.before(a, b) : Bool}:
  match a:
    case B.Stat{+to_1, +dir_2, +used_3, +load_4, +gives_5, +takes_6}:
      match b:
        case B.Stat{+to_7, +dir_8, +used_9, +load_10, +gives_11, +takes_12}:
          {==}

def ins_at(yes: Bool, +z: Nat, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, +a: +List<B.Stat>, +b: +List<B.Stat>, h: {a == eL_Stat(z, b) : +List<B.Stat>}) ->
    {B.ins(yes, e_Stat(z, x), e_Stat(z, e), eL_Stat(z, rest), u => a) == eL_Stat(z, B.ins(yes, x, e, rest, u => b)) : +List<B.Stat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      Equal.cong(+List<B.Stat>, +List<B.Stat>, t => e_Stat(z, e) <> t, a, eL_Stat(z, b), h)

def same_insert(+z: Nat, +x: B.Stat, sorted: +List<B.Stat>) -> {B.insert(e_Stat(z, x), eL_Stat(z, sorted)) == eL_Stat(z, B.insert(x, sorted)) : +List<B.Stat>}:
  match sorted:
    case Nil{}:
      {==}
    case Con{+e, +rest}:
      +a = {B.insert(e_Stat(z, x), eL_Stat(z, rest)) : +List<B.Stat>}
      +b = {B.insert(x, rest) : +List<B.Stat>}
      %Equal.sym(Bool, B.before(e_Stat(z, x), e_Stat(z, e)), B.before(x, e), same_before(z, x, e)) :
        {B.ins(_, e_Stat(z, x), e_Stat(z, e), eL_Stat(z, rest), u => a) == eL_Stat(z, B.ins(B.before(x, e), x, e, rest, u => b)) : +List<B.Stat>}
      ins_at(B.before(x, e), z, x, e, rest, a, b, same_insert(z, x, rest))

def same_sort(+z: Nat, +ss: +List<B.Stat>, +acc: +List<B.Stat>) -> {B.sort(eL_Stat(z, ss), eL_Stat(z, acc)) == eL_Stat(z, B.sort(ss, acc)) : +List<B.Stat>}:
  match ss:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(+List<B.Stat>, B.insert(e_Stat(z, x_1), eL_Stat(z, acc)), eL_Stat(z, B.insert(x_1, acc)), same_insert(z, x_1, acc)) : {B.sort(eL_Stat(z, r_2), _) == eL_Stat(z, B.sort(Con{x_1, r_2}, acc)) : +List<B.Stat>}
      same_sort(z, r_2, B.insert(x_1, acc))

def same_takes_of(+z: Nat, +s: B.Stat) -> {B.takes_of(e_Stat(z, s)) == B.takes_of(s) : Bool}:
  match s:
    case B.Stat{+to_1, +dir_2, +used_3, +load_4, +gives_5, +takes_6}:
      {==}

def same_gives_of(+z: Nat, +s: B.Stat) -> {B.gives_of(e_Stat(z, s)) == B.gives_of(s) : Bool}:
  match s:
    case B.Stat{+to_1, +dir_2, +used_3, +load_4, +gives_5, +takes_6}:
      {==}

def eM_Stat(z: Nat, x: Maybe<&2, B.Stat>) -> Maybe<&2, B.Stat>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Stat(z, y)}

def first_at(yes: Bool, +z: Nat, +s: B.Stat, +a: Maybe<&2, B.Stat>, +b: Maybe<&2, B.Stat>, h: {a == eM_Stat(z, b) : Maybe<&2, B.Stat>}) ->
    {B.first_if(yes, e_Stat(z, s), u => a) == eM_Stat(z, B.first_if(yes, s, u => b)) : Maybe<&2, B.Stat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      h

def same_first_taker(+z: Nat, ss: +List<B.Stat>) -> {B.first_taker(eL_Stat(z, ss)) == eM_Stat(z, B.first_taker(ss)) : Maybe<&2, B.Stat>}:
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +rest}:
      +a = {B.first_taker(eL_Stat(z, rest)) : Maybe<&2, B.Stat>}
      +b = {B.first_taker(rest) : Maybe<&2, B.Stat>}
      %Equal.sym(Bool, B.takes_of(e_Stat(z, s)), B.takes_of(s), same_takes_of(z, s)) :
        {B.first_if(_, e_Stat(z, s), u => a) == eM_Stat(z, B.first_if(B.takes_of(s), s, u => b)) : Maybe<&2, B.Stat>}
      first_at(B.takes_of(s), z, s, a, b, same_first_taker(z, rest))

def same_last_if(+z: Nat, +later: Maybe<&2, B.Stat>, +yes: Bool, +s: B.Stat) -> {B.last_if(eM_Stat(z, later), yes, e_Stat(z, s)) == eM_Stat(z, B.last_if(later, yes, s)) : Maybe<&2, B.Stat>}:
  match later:
    case None{}:
      match yes:
        case True{}:
          {==}
        case False{}:
          {==}
    case Some{+y_1}:
      {==}

def same_last_giver(+z: Nat, +ss: +List<B.Stat>) -> {B.last_giver(eL_Stat(z, ss)) == eM_Stat(z, B.last_giver(ss)) : Maybe<&2, B.Stat>}:
  match ss:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Maybe<&2, B.Stat>, B.last_giver(eL_Stat(z, r_2)), eM_Stat(z, B.last_giver(r_2)), same_last_giver(z, r_2)) : {B.last_if(_, B.gives_of(e_Stat(z, x_1)), e_Stat(z, x_1)) == eM_Stat(z, B.last_giver(Con{x_1, r_2})) : Maybe<&2, B.Stat>}
      %Equal.sym(Bool, B.gives_of(e_Stat(z, x_1)), B.gives_of(x_1), same_gives_of(z, x_1)) : {B.last_if(eM_Stat(z, B.last_giver(r_2)), _, e_Stat(z, x_1)) == eM_Stat(z, B.last_giver(Con{x_1, r_2})) : Maybe<&2, B.Stat>}
      same_last_if(z, B.last_giver(r_2), B.gives_of(x_1), x_1)

def same_is_at(+z: Nat, +a: Maybe<&2, Nat>, +k: Nat) -> {B.is_at(eM_Nat(z, a), Sw.no(z, k)) == B.is_at(a, k) : Bool}:
  match a:
    case None{}:
      {==}
    case Some{+y_1}:
      Sw.eq_no(z, y_1, k)

def same_kept(+z: Nat, +ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>) -> {B.kept(eL_Stat(z, ss), eM_Nat(z, a), eM_Nat(z, b)) == eL_Partner(z, B.kept(ss, a, b)) : +List<B.Partner>}:
  match ss:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Stat{+to_3, +dir_4, +used_5, +load_6, +gives_7, +takes_8}:
          %Equal.sym(Bool, B.is_at(eM_Nat(z, a), Sw.no(z, to_3)), B.is_at(a, to_3), same_is_at(z, a, to_3)) : {Con{B.Partner{Sw.no(z, to_3), dir_4, B.zero_if((_ || B.is_at(eM_Nat(z, b), Sw.no(z, to_3))), used_5)}, B.kept(eL_Stat(z, r_2), eM_Nat(z, a), eM_Nat(z, b))} == eL_Partner(z, B.kept(Con{B.Stat{to_3, dir_4, used_5, load_6, gives_7, takes_8}, r_2}, a, b)) : +List<B.Partner>}
          %Equal.sym(Bool, B.is_at(eM_Nat(z, b), Sw.no(z, to_3)), B.is_at(b, to_3), same_is_at(z, b, to_3)) : {Con{B.Partner{Sw.no(z, to_3), dir_4, B.zero_if((B.is_at(a, to_3) || _), used_5)}, B.kept(eL_Stat(z, r_2), eM_Nat(z, a), eM_Nat(z, b))} == eL_Partner(z, B.kept(Con{B.Stat{to_3, dir_4, used_5, load_6, gives_7, takes_8}, r_2}, a, b)) : +List<B.Partner>}
          %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(z, r_2), eM_Nat(z, a), eM_Nat(z, b)), eL_Partner(z, B.kept(r_2, a, b)), same_kept(z, r_2, a, b)) : {Con{B.Partner{Sw.no(z, to_3), dir_4, B.zero_if((B.is_at(a, to_3) || B.is_at(b, to_3)), used_5)}, _} == eL_Partner(z, B.kept(Con{B.Stat{to_3, dir_4, used_5, load_6, gives_7, takes_8}, r_2}, a, b)) : +List<B.Partner>}
          {==}

def same_below(+z: Nat, +ps: +List<B.Partner>, +u: Nat) -> {B.below(eL_Partner(z, ps), u) == B.below(ps, u) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Partner{+to_3, +dir_4, +used_5}:
          %Equal.sym(Nat, B.below(eL_Partner(z, r_2), u), B.below(r_2, u), same_below(z, r_2, u)) : {Nat.add(M.ones(Nat.is_lt(used_5, u)), _) == B.below(Con{B.Partner{to_3, dir_4, used_5}, r_2}, u) : Nat}
          {==}

def same_ranks.go(+z: Nat, +ps: +List<B.Partner>, +all: +List<B.Partner>) -> {B.ranks.go(eL_Partner(z, ps), eL_Partner(z, all)) == eL_Partner(z, B.ranks.go(ps, all)) : +List<B.Partner>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Partner{+to_3, +dir_4, +used_5}:
          %Equal.sym(Nat, B.below(eL_Partner(z, all), used_5), B.below(all, used_5), same_below(z, all, used_5)) : {Con{B.Partner{Sw.no(z, to_3), dir_4, _}, B.ranks.go(eL_Partner(z, r_2), eL_Partner(z, all))} == eL_Partner(z, B.ranks.go(Con{B.Partner{to_3, dir_4, used_5}, r_2}, all)) : +List<B.Partner>}
          %Equal.sym(+List<B.Partner>, B.ranks.go(eL_Partner(z, r_2), eL_Partner(z, all)), eL_Partner(z, B.ranks.go(r_2, all)), same_ranks.go(z, r_2, all)) : {Con{B.Partner{Sw.no(z, to_3), dir_4, B.below(all, used_5)}, _} == eL_Partner(z, B.ranks.go(Con{B.Partner{to_3, dir_4, used_5}, r_2}, all)) : +List<B.Partner>}
          {==}

def same_ranks(+z: Nat, +ps: +List<B.Partner>) -> {B.ranks(eL_Partner(z, ps)) == eL_Partner(z, B.ranks(ps)) : +List<B.Partner>}:
  same_ranks.go(z, ps, ps)

def same_less_one(+z: Nat, +c: Maybe<&2, B.Cell>, +item: M.Item) -> {B.less_one(eM_Cell(z, c), item) == eM_Cell(z, B.less_one(c, item)) : Maybe<&2, B.Cell>}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Belt{+load_2, +low_3, +nap_4}:
          {==}
        case B.Smelt{+coal_5, +sand_6, +made_7, +progress_8, +turn_9}:
          match item:
            case M.Coal{}:
              {==}
            case M.Sand{}:
              {==}
            case M.Silicon{}:
              {==}
        case B.Held{+item_10, +from_11, +gate_12, +age_13, +sand_14, +coal_15, +silicon_16}:
          {==}
        case B.Lanes{+seen_17, +e_18, +n_19, +w_20, +s_21}:
          {==}
        case B.Stock{+sand_22, +coal_23, +silicon_24, +take_25, +turn_26, +buffer_27, +count_28, +had_29}:
          {==}
        case B.Flips{+e_30, +n_31, +w_32, +s_33}:
          {==}
        case B.Lift{+timer_34, +last_35, +partners_36}:
          {==}
        case B.Tray{+last_37, +count_38, +full_39, +cool_40, +warm_41, +turn_42}:
          {==}
        case B.Still{}:
          {==}

def same_lifted(+z: Nat, +got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work, +h_got: M.Yes(fitsM_Work(z, got)), +h_w: M.Yes(fits_Work(z, w))) -> {B.lifted(eM_Work(z, got), Sw.no(z, from), Sw.no(z, to), item, eL_Stat(z, sorted), now, full, e_Work(z, w)) == e_Moved(z, B.lifted(got, from, to, item, sorted, now, full, w)) : B.Moved}:
  match got:
    case None{}:
      %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(z, sorted), None{}, None{}), eL_Partner(z, B.kept(sorted, None{}, None{})), same_kept(z, sorted, None{}, None{})) : {B.Moved{B.Lift{M.lower(now, full), item, B.ranks(_)}, B.lose(e_Work(z, w))} == e_Moved(z, B.lifted(None{}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(+List<B.Partner>, B.ranks(eL_Partner(z, B.kept(sorted, None{}, None{}))), eL_Partner(z, B.ranks(B.kept(sorted, None{}, None{}))), same_ranks(z, B.kept(sorted, None{}, None{}))) : {B.Moved{B.Lift{M.lower(now, full), item, _}, B.lose(e_Work(z, w))} == e_Moved(z, B.lifted(None{}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(B.Work, B.lose(e_Work(z, w)), e_Work(z, B.lose(w)), same_lose(z, w, h_w)) : {B.Moved{B.Lift{M.lower(now, full), item, eL_Partner(z, B.ranks(B.kept(sorted, None{}, None{})))}, _} == e_Moved(z, B.lifted(None{}, from, to, item, sorted, now, full, w)) : B.Moved}
      {==}
    case Some{+y_1}:
      %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(z, sorted), Some{Sw.no(z, from)}, Some{Sw.no(z, to)}), eL_Partner(z, B.kept(sorted, Some{from}, Some{to})), same_kept(z, sorted, Some{from}, Some{to})) : {B.Moved{B.Lift{(now - full : U32), item, B.ranks(_)}, B.stored(B.less_one(B.cell_at(B.cells_of(e_Work(z, y_1)), Some{Sw.no(z, from)}), item), False{}, Some{Sw.no(z, from)}, e_Work(z, y_1))} == e_Moved(z, B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(+List<B.Partner>, B.ranks(eL_Partner(z, B.kept(sorted, Some{from}, Some{to}))), eL_Partner(z, B.ranks(B.kept(sorted, Some{from}, Some{to}))), same_ranks(z, B.kept(sorted, Some{from}, Some{to}))) : {B.Moved{B.Lift{(now - full : U32), item, _}, B.stored(B.less_one(B.cell_at(B.cells_of(e_Work(z, y_1)), Some{Sw.no(z, from)}), item), False{}, Some{Sw.no(z, from)}, e_Work(z, y_1))} == e_Moved(z, B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, y_1)), eL_Cell(z, B.cells_of(y_1)), same_cells_of(z, y_1, h_got)) : {B.Moved{B.Lift{(now - full : U32), item, eL_Partner(z, B.ranks(B.kept(sorted, Some{from}, Some{to})))}, B.stored(B.less_one(B.cell_at(_, Some{Sw.no(z, from)}), item), False{}, Some{Sw.no(z, from)}, e_Work(z, y_1))} == e_Moved(z, B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, B.cells_of(y_1)), Some{Sw.no(z, from)}), eM_Cell(z, B.cell_at(B.cells_of(y_1), Some{from})), same_cell_at(z, B.cells_of(y_1), Some{from}, keep_cells_of(z, y_1, h_got))) : {B.Moved{B.Lift{(now - full : U32), item, eL_Partner(z, B.ranks(B.kept(sorted, Some{from}, Some{to})))}, B.stored(B.less_one(_, item), False{}, Some{Sw.no(z, from)}, e_Work(z, y_1))} == e_Moved(z, B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Cell>, B.less_one(eM_Cell(z, B.cell_at(B.cells_of(y_1), Some{from})), item), eM_Cell(z, B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item)), same_less_one(z, B.cell_at(B.cells_of(y_1), Some{from}), item)) : {B.Moved{B.Lift{(now - full : U32), item, eL_Partner(z, B.ranks(B.kept(sorted, Some{from}, Some{to})))}, B.stored(_, False{}, Some{Sw.no(z, from)}, e_Work(z, y_1))} == e_Moved(z, B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      %Equal.sym(B.Work, B.stored(eM_Cell(z, B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item)), False{}, Some{Sw.no(z, from)}, e_Work(z, y_1)), e_Work(z, B.stored(B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item), False{}, Some{from}, y_1)), same_stored(z, B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item), False{}, Some{from}, y_1, h_got)) : {B.Moved{B.Lift{(now - full : U32), item, eL_Partner(z, B.ranks(B.kept(sorted, Some{from}, Some{to})))}, _} == e_Moved(z, B.lifted(Some{y_1}, from, to, item, sorted, now, full, w)) : B.Moved}
      {==}

def keep_lifted(+z: Nat, +got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work, +h_got: M.Yes(fitsM_Work(z, got)), +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.lifted(got, from, to, item, sorted, now, full, w))):
  match got:
    case None{}:
      keep_lose(z, w, h_w)
    case Some{+y_1}:
      keep_stored(z, B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item), False{}, Some{from}, y_1, h_got)

def same_moving(+z: Nat, +yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.moving(yes, Sw.no(z, to), dir, Sw.no(z, from), item, eL_Stat(z, sorted), now, full, eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}:
  match yes:
    case True{}:
      %Equal.sym(B.From, B.plain(Sw.no(z, me)), e_From(z, B.plain(me)), same_plain(z, me)) : {B.lifted(B.give(eL_Part(z, parts), t, Some{Sw.no(z, to)}, dir, _, item, e_Work(z, w)), Sw.no(z, from), Sw.no(z, to), item, eL_Stat(z, sorted), now, full, e_Work(z, w)) == e_Moved(z, B.moving(True{}, to, dir, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Work>, B.give(eL_Part(z, parts), t, Some{Sw.no(z, to)}, dir, e_From(z, B.plain(me)), item, e_Work(z, w)), eM_Work(z, B.give(parts, t, Some{to}, dir, B.plain(me), item, w)), same_give(z, parts, t, Some{to}, dir, B.plain(me), item, w, h_parts, h_w)) : {B.lifted(_, Sw.no(z, from), Sw.no(z, to), item, eL_Stat(z, sorted), now, full, e_Work(z, w)) == e_Moved(z, B.moving(True{}, to, dir, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}
      same_lifted(z, B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w, keep_give(z, parts, t, Some{to}, dir, B.plain(me), item, w, h_w), h_w)
    case False{}:
      %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(z, sorted), None{}, None{}), eL_Partner(z, B.kept(sorted, None{}, None{})), same_kept(z, sorted, None{}, None{})) : {B.Moved{B.Lift{M.lower(now, full), item, B.ranks(_)}, e_Work(z, w)} == e_Moved(z, B.moving(False{}, to, dir, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}
      %Equal.sym(+List<B.Partner>, B.ranks(eL_Partner(z, B.kept(sorted, None{}, None{}))), eL_Partner(z, B.ranks(B.kept(sorted, None{}, None{}))), same_ranks(z, B.kept(sorted, None{}, None{}))) : {B.Moved{B.Lift{M.lower(now, full), item, _}, e_Work(z, w)} == e_Moved(z, B.moving(False{}, to, dir, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}
      {==}

def keep_moving(+z: Nat, +yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w))):
  match yes:
    case True{}:
      keep_lifted(z, B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w, keep_give(z, parts, t, Some{to}, dir, B.plain(me), item, w, h_w), h_w)
    case False{}:
      h_w

def same_move(+z: Nat, +to: Maybe<&2, B.Stat>, +from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.move(eM_Stat(z, to), eM_Stat(z, from), item, eL_Stat(z, sorted), now, full, eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.move(to, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}:
  match to:
    case None{}:
      %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(z, sorted), None{}, None{}), eL_Partner(z, B.kept(sorted, None{}, None{})), same_kept(z, sorted, None{}, None{})) : {B.Moved{B.Lift{M.lower(now, full), item, B.ranks(_)}, e_Work(z, w)} == e_Moved(z, B.move(None{}, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}
      %Equal.sym(+List<B.Partner>, B.ranks(eL_Partner(z, B.kept(sorted, None{}, None{}))), eL_Partner(z, B.ranks(B.kept(sorted, None{}, None{}))), same_ranks(z, B.kept(sorted, None{}, None{}))) : {B.Moved{B.Lift{M.lower(now, full), item, _}, e_Work(z, w)} == e_Moved(z, B.move(None{}, from, item, sorted, now, full, parts, t, me, w)) : B.Moved}
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Stat{+to_2, +dir_3, +used_4, +load_5, +gives_6, +takes_7}:
          match from:
            case None{}:
              %Equal.sym(+List<B.Partner>, B.kept(eL_Stat(z, sorted), None{}, None{}), eL_Partner(z, B.kept(sorted, None{}, None{})), same_kept(z, sorted, None{}, None{})) : {B.Moved{B.Lift{M.lower(now, full), item, B.ranks(_)}, e_Work(z, w)} == e_Moved(z, B.move(Some{B.Stat{to_2, dir_3, used_4, load_5, gives_6, takes_7}}, None{}, item, sorted, now, full, parts, t, me, w)) : B.Moved}
              %Equal.sym(+List<B.Partner>, B.ranks(eL_Partner(z, B.kept(sorted, None{}, None{}))), eL_Partner(z, B.ranks(B.kept(sorted, None{}, None{}))), same_ranks(z, B.kept(sorted, None{}, None{}))) : {B.Moved{B.Lift{M.lower(now, full), item, _}, e_Work(z, w)} == e_Moved(z, B.move(Some{B.Stat{to_2, dir_3, used_4, load_5, gives_6, takes_7}}, None{}, item, sorted, now, full, parts, t, me, w)) : B.Moved}
              {==}
            case Some{+y_8}:
              match y_8:
                case B.Stat{+to_9, +dir_10, +used_11, +load_12, +gives_13, +takes_14}:
                  same_moving(z, (Bool.not(Nat.is_eq(load_12, load_5)) || Bool.not(takes_14)), to_2, dir_3, to_9, item, sorted, now, full, parts, t, me, w, h_parts, h_w)

def keep_move(+z: Nat, +to: Maybe<&2, B.Stat>, +from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.move(to, from, item, sorted, now, full, parts, t, me, w))):
  match to:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Stat{+to_2, +dir_3, +used_4, +load_5, +gives_6, +takes_7}:
          match from:
            case None{}:
              h_w
            case Some{+y_8}:
              match y_8:
                case B.Stat{+to_9, +dir_10, +used_11, +load_12, +gives_13, +takes_14}:
                  keep_moving(z, (Bool.not(Nat.is_eq(load_12, load_5)) || Bool.not(takes_14)), to_2, dir_3, to_9, item, sorted, now, full, parts, t, me, w, h_w)

def same_sorted_move(+z: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.sorted_move(item, eL_Stat(z, sorted), now, full, eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.sorted_move(item, sorted, now, full, parts, t, me, w)) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Stat>, B.first_taker(eL_Stat(z, sorted)), eM_Stat(z, B.first_taker(sorted)), same_first_taker(z, sorted)) : {B.move(_, B.last_giver(eL_Stat(z, sorted)), item, eL_Stat(z, sorted), now, full, eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.sorted_move(item, sorted, now, full, parts, t, me, w)) : B.Moved}
  %Equal.sym(Maybe<&2, B.Stat>, B.last_giver(eL_Stat(z, sorted)), eM_Stat(z, B.last_giver(sorted)), same_last_giver(z, sorted)) : {B.move(eM_Stat(z, B.first_taker(sorted)), _, item, eL_Stat(z, sorted), now, full, eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.sorted_move(item, sorted, now, full, parts, t, me, w)) : B.Moved}
  same_move(z, B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, parts, t, me, w, h_parts, h_w)

def keep_sorted_move(+z: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.sorted_move(item, sorted, now, full, parts, t, me, w))):
  keep_move(z, B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, parts, t, me, w, h_w)

def same_act(+z: Nat, +c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.act(eM_Chosen(z, c), now, full, last, eL_Partner(z, ps), eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.act(c, now, full, last, ps, parts, t, me, w)) : B.Moved}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Chosen{+item_2, +stats_3}:
          %Equal.sym(+List<B.Stat>, B.bump(eL_Stat(z, stats_3)), eL_Stat(z, B.bump(stats_3)), same_bump(z, stats_3)) : {B.sorted_move(item_2, B.sort(_, Nil{}), now, full, eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.act(Some{B.Chosen{item_2, stats_3}}, now, full, last, ps, parts, t, me, w)) : B.Moved}
          %Equal.sym(+List<B.Stat>, B.sort(eL_Stat(z, B.bump(stats_3)), Nil{}), eL_Stat(z, B.sort(B.bump(stats_3), Nil{})), same_sort(z, B.bump(stats_3), Nil{})) : {B.sorted_move(item_2, _, now, full, eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.act(Some{B.Chosen{item_2, stats_3}}, now, full, last, ps, parts, t, me, w)) : B.Moved}
          same_sorted_move(z, item_2, B.sort(B.bump(stats_3), Nil{}), now, full, parts, t, me, w, h_parts, h_w)

def keep_act(+z: Nat, +c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.act(c, now, full, last, ps, parts, t, me, w))):
  match c:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Chosen{+item_2, +stats_3}:
          keep_sorted_move(z, item_2, B.sort(B.bump(stats_3), Nil{}), now, full, parts, t, me, w, h_w)

def same_lifting(+z: Nat, +few: Bool, +wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.lifting(few, wait, set, timer, now, full, last, eL_Partner(z, ps), eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w)) : B.Moved}:
  match few:
    case True{}:
      {==}
    case False{}:
      match wait:
        case True{}:
          {==}
        case False{}:
          %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, w)), eL_Cell(z, B.cells_of(w)), same_cells_of(z, w, h_w)) : {B.act(B.choose(set, last, eL_Partner(z, ps), eL_Part(z, parts), _, Sw.no(z, me)), now, full, last, eL_Partner(z, ps), eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.lifting(False{}, False{}, set, timer, now, full, last, ps, parts, t, me, w)) : B.Moved}
          %Equal.sym(Maybe<&2, B.Chosen>, B.choose(set, last, eL_Partner(z, ps), eL_Part(z, parts), eL_Cell(z, B.cells_of(w)), Sw.no(z, me)), eM_Chosen(z, B.choose(set, last, ps, parts, B.cells_of(w), me)), same_choose(z, set, last, ps, parts, B.cells_of(w), me, h_parts, keep_cells_of(z, w, h_w))) : {B.act(_, now, full, last, eL_Partner(z, ps), eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.lifting(False{}, False{}, set, timer, now, full, last, ps, parts, t, me, w)) : B.Moved}
          same_act(z, B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w, h_parts, h_w)

def keep_lifting(+z: Nat, +few: Bool, +wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w))):
  match few:
    case True{}:
      h_w
    case False{}:
      match wait:
        case True{}:
          h_w
        case False{}:
          keep_act(z, B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w, h_w)

def len_Partner(+z: Nat, ps: +List<B.Partner>) -> {List.length(&2, B.Partner, eL_Partner(z, ps)) == List.length(&2, B.Partner, ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{x, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, B.Partner, eL_Partner(z, r)), List.length(&2, B.Partner, r), len_Partner(z, r))

def same_lifter(+z: Nat, +set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.lifter(set, unit, full, timer, last, eL_Partner(z, ps), eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.lifter(set, unit, full, timer, last, ps, parts, t, me, w)) : B.Moved}:
  %Equal.sym(Nat, List.length(&2, B.Partner, eL_Partner(z, ps)), List.length(&2, B.Partner, ps), len_Partner(z, ps)) : {B.lifting(Nat.is_lt(_, 2n), U32.is_lt((timer + unit : U32), full), set, timer, (timer + unit : U32), full, last, eL_Partner(z, ps), eL_Part(z, parts), t, Sw.no(z, me), e_Work(z, w)) == e_Moved(z, B.lifter(set, unit, full, timer, last, ps, parts, t, me, w)) : B.Moved}
  same_lifting(z, Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((timer + unit : U32), full), set, timer, (timer + unit : U32), full, last, ps, parts, t, me, w, h_parts, h_w)

def keep_lifter(+z: Nat, +set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.lifter(set, unit, full, timer, last, ps, parts, t, me, w))):
  keep_lifting(z, Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((timer + unit : U32), full), set, timer, (timer + unit : U32), full, last, ps, parts, t, me, w, h_w)

def same_tray_offer(+z: Nat, +last: Maybe<&2, M.Item>) -> {B.tray_offer(last) == e_Offer(z, B.tray_offer(last)) : B.Offer}:
  match last:
    case None{}:
      {==}
    case Some{+y_1}:
      same_only(z, y_1, None{})

def tray_done_at(done: Bool, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +k: Nat, +v: B.Work, +z: Nat,
  h: {B.pour_out(p, last, c, k, eL_Part(z, parts), t, Sw.no(z, i), eL_Way(z, near), e_Work(z, v)) == e_Moved(z, B.pour_out(p, last, c, k, parts, t, i, near, v)) : B.Moved}) ->
    {B.tray_done(done, k, e_Work(z, v), n => w => B.pour_out(p, last, c, n, eL_Part(z, parts), t, Sw.no(z, i), eL_Way(z, near), w)) ==
      e_Moved(z, B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w))) : B.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      h

def poured_at(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +z: Nat,
  g: M.Yes(fitsM_Sent(z, out)),
  h: @+k:Nat -> @+v:B.Work -> M.Yes(fits_Work(z, v)) -> {B.pour_out(p, last, Nat.sub(count, 1n), k, eL_Part(z, parts), t, Sw.no(z, i), eL_Way(z, near), e_Work(z, v)) == e_Moved(z, B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)) : B.Moved}) ->
    {B.poured(eM_Sent(z, out), last, count, turn, e_Work(z, w), n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, eL_Part(z, parts), t, Sw.no(z, i), eL_Way(z, near), x)) ==
      e_Moved(z, B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x))) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      tray_done_at(Nat.is_eq(count, 1n), p, last, Nat.sub(count, 1n), parts, t, i, near, k, v, z, h(k, v, g))

def keep_tray_done(done: Bool, +k: Nat, +v: B.Work, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +z: Nat,
  g: M.Yes(fits_Work(z, v)), h: M.Yes(fits_Moved(z, B.pour_out(p, last, c, k, parts, t, i, near, v)))) ->
    M.Yes(fits_Moved(z, B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w)))):
  match done:
    case True{}:
      g
    case False{}:
      h

def keep_poured(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +z: Nat,
  +g: M.Yes(fitsM_Sent(z, out)), +g2: M.Yes(fits_Work(z, w)),
  h: @+k:Nat -> @+v:B.Work -> M.Yes(fits_Work(z, v)) -> M.Yes(fits_Moved(z, B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)))) ->
    M.Yes(fits_Moved(z, B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x)))):
  match out:
    case None{}:
      g2
    case Some{B.Sent{+k, item, +v}}:
      keep_tray_done(Nat.is_eq(count, 1n), k, v, p, last, Nat.sub(count, 1n), parts, t, i, near, z, g, h(k, v, g))

def same_pour_out(+z: Nat, fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work,
    +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) ->
    {B.pour_out(fuel, last, count, turn, eL_Part(z, parts), t, Sw.no(z, i), eL_Way(z, near), e_Work(z, w)) == e_Moved(z, B.pour_out(fuel, last, count, turn, parts, t, i, near, w)) : B.Moved}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      +old = {B.unload(parts, t, i, near, turn, B.tray_offer(last), w) : Maybe<&2, B.Sent>}
      +ts = {eL_Part(z, parts) : +List<B.Part>}
      +end = {e_Moved(z, B.poured(old, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x))) : B.Moved}
      %Equal.sym(B.Offer, B.tray_offer(last), e_Offer(z, B.tray_offer(last)), same_tray_offer(z, last)) :
        {B.poured(B.unload(ts, t, Sw.no(z, i), eL_Way(z, near), turn, _, e_Work(z, w)), last, count, turn, e_Work(z, w), n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, ts, t, Sw.no(z, i), eL_Way(z, near), x)) == end : B.Moved}
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(ts, t, Sw.no(z, i), eL_Way(z, near), turn, e_Offer(z, B.tray_offer(last)), e_Work(z, w)), eM_Sent(z, old), same_unload(z, parts, t, i, near, turn, B.tray_offer(last), w, h_parts, h_w)) :
        {B.poured(_, last, count, turn, e_Work(z, w), n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, ts, t, Sw.no(z, i), eL_Way(z, near), x)) == end : B.Moved}
      poured_at(old, p, last, count, turn, w, parts, t, i, near, z, keep_unload(z, parts, t, i, near, turn, B.tray_offer(last), w, h_w),
        +k => +v => +g => same_pour_out(z, p, last, Nat.sub(count, 1n), k, parts, t, i, near, v, h_parts, g))

def keep_pour_out(+z: Nat, fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work,
    +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.pour_out(fuel, last, count, turn, parts, t, i, near, w))):
  match fuel:
    case 0n:
      h_w
    case 1n++p:
      keep_poured(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), p, last, count, turn, w, parts, t, i, near, z, keep_unload(z, parts, t, i, near, turn, B.tray_offer(last), w, h_w), h_w,
        +k => +v => +g => keep_pour_out(z, p, last, Nat.sub(count, 1n), k, parts, t, i, near, v, g))

def same_pass_to(+z: Nat, +front: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> {B.pass_to(eM_Nat(z, front), eM_Part(z, part), eM_Cell(z, cell), last, count, warm, turn, e_Work(z, w)) == e_Moved(z, B.pass_to(front, part, cell, last, count, warm, turn, w)) : B.Moved}:
  match front:
    case None{}:
      {==}
    case Some{+y_1}:
      match part:
        case None{}:
          {==}
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              {==}
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              {==}
            case B.Hub{+near_12}:
              {==}
            case B.Cross{+near_13}:
              {==}
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              {==}
            case B.Gate{+kind_19, +item_20, +near_21}:
              {==}
            case B.Lifter{+item_22, +unit_23, +full_24}:
              {==}
            case B.Stack{+dock_25, +front_26, +near_27}:
              match cell:
                case None{}:
                  {==}
                case Some{+y_28}:
                  match y_28:
                    case B.Belt{+load_29, +low_30, +nap_31}:
                      {==}
                    case B.Smelt{+coal_32, +sand_33, +made_34, +progress_35, +turn_36}:
                      {==}
                    case B.Held{+item_37, +from_38, +gate_39, +age_40, +sand_41, +coal_42, +silicon_43}:
                      {==}
                    case B.Lanes{+seen_44, +e_45, +n_46, +w_47, +s_48}:
                      {==}
                    case B.Stock{+sand_49, +coal_50, +silicon_51, +take_52, +turn_53, +buffer_54, +count_55, +had_56}:
                      {==}
                    case B.Flips{+e_57, +n_58, +w_59, +s_60}:
                      {==}
                    case B.Lift{+timer_61, +last_62, +partners_63}:
                      {==}
                    case B.Tray{+last_64, +count_65, +full_66, +cool_67, +warm_68, +turn_69}:
                      match full_66:
                        case True{}:
                          {==}
                        case False{}:
                          %Equal.sym(B.Work, B.put(Sw.no(z, y_1), B.Tray{last, Nat.add(count_65, count), True{}, 16n, 0n, turn_69}, False{}, e_Work(z, w)), e_Work(z, B.put(y_1, B.Tray{last, Nat.add(count_65, count), True{}, 16n, 0n, turn_69}, False{}, w)), same_put(z, y_1, B.Tray{last, Nat.add(count_65, count), True{}, 16n, 0n, turn_69}, False{}, w, h_w)) : {B.Moved{B.Tray{last, 0n, False{}, 30n, 15n, turn}, _} == e_Moved(z, B.pass_to(Some{y_1}, Some{B.Stack{dock_25, front_26, near_27}}, Some{B.Tray{last_64, count_65, False{}, cool_67, warm_68, turn_69}}, last, count, warm, turn, w)) : B.Moved}
                          {==}
                    case B.Still{}:
                      {==}
            case B.Sink{}:
              {==}
            case B.Fixed{}:
              {==}

def keep_pass_to(+z: Nat, +front: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.pass_to(front, part, cell, last, count, warm, turn, w))):
  match front:
    case None{}:
      h_w
    case Some{+y_1}:
      match part:
        case None{}:
          h_w
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              h_w
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              h_w
            case B.Hub{+near_12}:
              h_w
            case B.Cross{+near_13}:
              h_w
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              h_w
            case B.Gate{+kind_19, +item_20, +near_21}:
              h_w
            case B.Lifter{+item_22, +unit_23, +full_24}:
              h_w
            case B.Stack{+dock_25, +front_26, +near_27}:
              match cell:
                case None{}:
                  h_w
                case Some{+y_28}:
                  match y_28:
                    case B.Belt{+load_29, +low_30, +nap_31}:
                      h_w
                    case B.Smelt{+coal_32, +sand_33, +made_34, +progress_35, +turn_36}:
                      h_w
                    case B.Held{+item_37, +from_38, +gate_39, +age_40, +sand_41, +coal_42, +silicon_43}:
                      h_w
                    case B.Lanes{+seen_44, +e_45, +n_46, +w_47, +s_48}:
                      h_w
                    case B.Stock{+sand_49, +coal_50, +silicon_51, +take_52, +turn_53, +buffer_54, +count_55, +had_56}:
                      h_w
                    case B.Flips{+e_57, +n_58, +w_59, +s_60}:
                      h_w
                    case B.Lift{+timer_61, +last_62, +partners_63}:
                      h_w
                    case B.Tray{+last_64, +count_65, +full_66, +cool_67, +warm_68, +turn_69}:
                      match full_66:
                        case True{}:
                          h_w
                        case False{}:
                          keep_put(z, y_1, B.Tray{last, Nat.add(count_65, count), True{}, 16n, 0n, turn_69}, False{}, w, h_w)
                    case B.Still{}:
                      h_w
            case B.Sink{}:
              h_w
            case B.Fixed{}:
              h_w

def same_pass_on(+z: Nat, +go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.pass_on(go, eM_Nat(z, front), last, count, warm, turn, eL_Part(z, parts), e_Work(z, w)) == e_Moved(z, B.pass_on(go, front, last, count, warm, turn, parts, w)) : B.Moved}:
  match go:
    case True{}:
      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(z, parts), eM_Nat(z, front)), eM_Part(z, B.part_at(parts, front)), same_part_at(z, parts, front, h_parts)) : {B.pass_to(eM_Nat(z, front), _, B.cell_at(B.cells_of(e_Work(z, w)), eM_Nat(z, front)), last, count, warm, turn, e_Work(z, w)) == e_Moved(z, B.pass_on(True{}, front, last, count, warm, turn, parts, w)) : B.Moved}
      %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, w)), eL_Cell(z, B.cells_of(w)), same_cells_of(z, w, h_w)) : {B.pass_to(eM_Nat(z, front), eM_Part(z, B.part_at(parts, front)), B.cell_at(_, eM_Nat(z, front)), last, count, warm, turn, e_Work(z, w)) == e_Moved(z, B.pass_on(True{}, front, last, count, warm, turn, parts, w)) : B.Moved}
      %Equal.sym(Maybe<&2, B.Cell>, B.cell_at(eL_Cell(z, B.cells_of(w)), eM_Nat(z, front)), eM_Cell(z, B.cell_at(B.cells_of(w), front)), same_cell_at(z, B.cells_of(w), front, keep_cells_of(z, w, h_w))) : {B.pass_to(eM_Nat(z, front), eM_Part(z, B.part_at(parts, front)), _, last, count, warm, turn, e_Work(z, w)) == e_Moved(z, B.pass_on(True{}, front, last, count, warm, turn, parts, w)) : B.Moved}
      same_pass_to(z, front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w, h_w)
    case False{}:
      {==}

def keep_pass_on(+z: Nat, +go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.pass_on(go, front, last, count, warm, turn, parts, w))):
  match go:
    case True{}:
      keep_pass_to(z, front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w, h_w)
    case False{}:
      h_w

def same_hauling(+z: Nat, +go: Bool, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.hauling(go, dock, eM_Nat(z, front), eL_Way(z, near), last, count, full, cool, warm, turn, eL_Part(z, parts), t, Sw.no(z, i), e_Work(z, w)) == e_Moved(z, B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)) : B.Moved}:
  match go:
    case True{}:
      match dock:
        case B.Hauls{}:
          same_pass_on(z, True{}, front, last, count, warm, turn, parts, w, h_parts, h_w)
        case B.Loads{}:
          same_pass_on(z, Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, h_parts, h_w)
        case B.Unloads{}:
          same_pour_out(z, count, last, count, turn, parts, t, i, near, w, h_parts, h_w)
    case False{}:
      {==}

def keep_hauling(+z: Nat, +go: Bool, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w))):
  match go:
    case True{}:
      match dock:
        case B.Hauls{}:
          keep_pass_on(z, True{}, front, last, count, warm, turn, parts, w, h_w)
        case B.Loads{}:
          keep_pass_on(z, Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, h_w)
        case B.Unloads{}:
          keep_pour_out(z, count, last, count, turn, parts, t, i, near, w, h_w)
    case False{}:
      h_w

def same_haul(+z: Nat, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.haul(dock, eM_Nat(z, front), eL_Way(z, near), last, count, full, cool, warm, turn, eL_Part(z, parts), t, Sw.no(z, i), e_Work(z, w)) == e_Moved(z, B.haul(dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)) : B.Moved}:
  same_hauling(z, (full && Nat.is_eq(cool, 0n)), dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w, h_parts, h_w)

def keep_haul(+z: Nat, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.haul(dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w))):
  keep_hauling(z, (full && Nat.is_eq(cool, 0n)), dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w, h_w)

def same_update(+z: Nat, +part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.update(eM_Part(z, part), e_Cell(z, c), eL_Part(z, parts), t, Sw.no(z, i), e_Work(z, w)) == e_Moved(z, B.update(part, c, parts, t, i, w)) : B.Moved}:
  match part:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          match c:
            case B.Belt{+load_7, +low_8, +nap_9}:
              %Equal.sym(+List<B.Cell>, B.cells_of(e_Work(z, w)), eL_Cell(z, B.cells_of(w)), same_cells_of(z, w, h_w)) : {B.roll(load_7, nap_9, speed_2, B.limit(aligned_6, eM_Nat(z, front_5), _), eL_Part(z, parts), t, B.Lane{Sw.no(z, i), eM_Nat(z, front_5), rot_4}, e_Work(z, w)) == e_Moved(z, B.update(Some{B.Track{speed_2, armored_3, rot_4, front_5, aligned_6}}, B.Belt{load_7, low_8, nap_9}, parts, t, i, w)) : B.Moved}
              %Equal.sym(U32, B.limit(aligned_6, eM_Nat(z, front_5), eL_Cell(z, B.cells_of(w))), B.limit(aligned_6, front_5, B.cells_of(w)), same_limit(z, aligned_6, front_5, B.cells_of(w), keep_cells_of(z, w, h_w))) : {B.roll(load_7, nap_9, speed_2, _, eL_Part(z, parts), t, B.Lane{Sw.no(z, i), eM_Nat(z, front_5), rot_4}, e_Work(z, w)) == e_Moved(z, B.update(Some{B.Track{speed_2, armored_3, rot_4, front_5, aligned_6}}, B.Belt{load_7, low_8, nap_9}, parts, t, i, w)) : B.Moved}
              same_roll(z, load_7, nap_9, speed_2, B.limit(aligned_6, front_5, B.cells_of(w)), parts, t, B.Lane{i, front_5, rot_4}, w, h_parts, h_w)
            case B.Smelt{+coal_10, +sand_11, +made_12, +progress_13, +turn_14}:
              {==}
            case B.Held{+item_15, +from_16, +gate_17, +age_18, +sand_19, +coal_20, +silicon_21}:
              {==}
            case B.Lanes{+seen_22, +e_23, +n_24, +w_25, +s_26}:
              {==}
            case B.Stock{+sand_27, +coal_28, +silicon_29, +take_30, +turn_31, +buffer_32, +count_33, +had_34}:
              {==}
            case B.Flips{+e_35, +n_36, +w_37, +s_38}:
              {==}
            case B.Lift{+timer_39, +last_40, +partners_41}:
              {==}
            case B.Tray{+last_42, +count_43, +full_44, +cool_45, +warm_46, +turn_47}:
              {==}
            case B.Still{}:
              {==}
        case B.Oven{+powered_48, +gain_49, +full_50, +near_51}:
          match c:
            case B.Belt{+load_52, +low_53, +nap_54}:
              {==}
            case B.Smelt{+coal_55, +sand_56, +made_57, +progress_58, +turn_59}:
              %Equal.sym(B.Moved, B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, eL_Part(z, parts), t, Sw.no(z, i), eL_Way(z, near_51), e_Work(z, w)), e_Moved(z, B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w)), same_cook(z, (powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w, h_parts, h_w)) : {B.dump(B.fire_of(t), eL_Part(z, parts), t, Sw.no(z, i), eL_Way(z, near_51), _) == e_Moved(z, B.update(Some{B.Oven{powered_48, gain_49, full_50, near_51}}, B.Smelt{coal_55, sand_56, made_57, progress_58, turn_59}, parts, t, i, w)) : B.Moved}
              same_dump(z, B.fire_of(t), parts, t, i, near_51, B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w), h_parts, keep_cook(z, (powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w, h_w))
            case B.Held{+item_60, +from_61, +gate_62, +age_63, +sand_64, +coal_65, +silicon_66}:
              {==}
            case B.Lanes{+seen_67, +e_68, +n_69, +w_70, +s_71}:
              {==}
            case B.Stock{+sand_72, +coal_73, +silicon_74, +take_75, +turn_76, +buffer_77, +count_78, +had_79}:
              {==}
            case B.Flips{+e_80, +n_81, +w_82, +s_83}:
              {==}
            case B.Lift{+timer_84, +last_85, +partners_86}:
              {==}
            case B.Tray{+last_87, +count_88, +full_89, +cool_90, +warm_91, +turn_92}:
              {==}
            case B.Still{}:
              {==}
        case B.Hub{+near_93}:
          match c:
            case B.Belt{+load_94, +low_95, +nap_96}:
              {==}
            case B.Smelt{+coal_97, +sand_98, +made_99, +progress_100, +turn_101}:
              {==}
            case B.Held{+item_102, +from_103, +gate_104, +age_105, +sand_106, +coal_107, +silicon_108}:
              same_hub(z, item_102, from_103, gate_104, age_105, sand_106, coal_107, silicon_108, parts, t, i, near_93, w, h_parts, h_w)
            case B.Lanes{+seen_109, +e_110, +n_111, +w_112, +s_113}:
              {==}
            case B.Stock{+sand_114, +coal_115, +silicon_116, +take_117, +turn_118, +buffer_119, +count_120, +had_121}:
              {==}
            case B.Flips{+e_122, +n_123, +w_124, +s_125}:
              {==}
            case B.Lift{+timer_126, +last_127, +partners_128}:
              {==}
            case B.Tray{+last_129, +count_130, +full_131, +cool_132, +warm_133, +turn_134}:
              {==}
            case B.Still{}:
              {==}
        case B.Cross{+near_135}:
          match c:
            case B.Belt{+load_136, +low_137, +nap_138}:
              {==}
            case B.Smelt{+coal_139, +sand_140, +made_141, +progress_142, +turn_143}:
              {==}
            case B.Held{+item_144, +from_145, +gate_146, +age_147, +sand_148, +coal_149, +silicon_150}:
              {==}
            case B.Lanes{+seen_151, +e_152, +n_153, +w_154, +s_155}:
              same_cross(z, e_152, n_153, w_154, s_155, parts, t, i, near_135, w, h_parts, h_w)
            case B.Stock{+sand_156, +coal_157, +silicon_158, +take_159, +turn_160, +buffer_161, +count_162, +had_163}:
              {==}
            case B.Flips{+e_164, +n_165, +w_166, +s_167}:
              {==}
            case B.Lift{+timer_168, +last_169, +partners_170}:
              {==}
            case B.Tray{+last_171, +count_172, +full_173, +cool_174, +warm_175, +turn_176}:
              {==}
            case B.Still{}:
              {==}
        case B.Span{+phase_177, +powered_178, +to_179, +open_180, +near_181}:
          match c:
            case B.Belt{+load_182, +low_183, +nap_184}:
              {==}
            case B.Smelt{+coal_185, +sand_186, +made_187, +progress_188, +turn_189}:
              {==}
            case B.Held{+item_190, +from_191, +gate_192, +age_193, +sand_194, +coal_195, +silicon_196}:
              {==}
            case B.Lanes{+seen_197, +e_198, +n_199, +w_200, +s_201}:
              {==}
            case B.Stock{+sand_202, +coal_203, +silicon_204, +take_205, +turn_206, +buffer_207, +count_208, +had_209}:
              same_span(z, to_179, phase_177, powered_178, open_180, near_181, sand_202, coal_203, silicon_204, take_205, turn_206, buffer_207, count_208, had_209, parts, t, i, w, h_parts, h_w)
            case B.Flips{+e_210, +n_211, +w_212, +s_213}:
              {==}
            case B.Lift{+timer_214, +last_215, +partners_216}:
              {==}
            case B.Tray{+last_217, +count_218, +full_219, +cool_220, +warm_221, +turn_222}:
              {==}
            case B.Still{}:
              {==}
        case B.Gate{+kind_223, +item_224, +near_225}:
          {==}
        case B.Lifter{+item_226, +unit_227, +full_228}:
          match c:
            case B.Belt{+load_229, +low_230, +nap_231}:
              {==}
            case B.Smelt{+coal_232, +sand_233, +made_234, +progress_235, +turn_236}:
              {==}
            case B.Held{+item_237, +from_238, +gate_239, +age_240, +sand_241, +coal_242, +silicon_243}:
              {==}
            case B.Lanes{+seen_244, +e_245, +n_246, +w_247, +s_248}:
              {==}
            case B.Stock{+sand_249, +coal_250, +silicon_251, +take_252, +turn_253, +buffer_254, +count_255, +had_256}:
              {==}
            case B.Flips{+e_257, +n_258, +w_259, +s_260}:
              {==}
            case B.Lift{+timer_261, +last_262, +partners_263}:
              same_lifter(z, item_226, unit_227, full_228, timer_261, last_262, partners_263, parts, t, i, w, h_parts, h_w)
            case B.Tray{+last_264, +count_265, +full_266, +cool_267, +warm_268, +turn_269}:
              {==}
            case B.Still{}:
              {==}
        case B.Stack{+dock_270, +front_271, +near_272}:
          match c:
            case B.Belt{+load_273, +low_274, +nap_275}:
              {==}
            case B.Smelt{+coal_276, +sand_277, +made_278, +progress_279, +turn_280}:
              {==}
            case B.Held{+item_281, +from_282, +gate_283, +age_284, +sand_285, +coal_286, +silicon_287}:
              {==}
            case B.Lanes{+seen_288, +e_289, +n_290, +w_291, +s_292}:
              {==}
            case B.Stock{+sand_293, +coal_294, +silicon_295, +take_296, +turn_297, +buffer_298, +count_299, +had_300}:
              {==}
            case B.Flips{+e_301, +n_302, +w_303, +s_304}:
              {==}
            case B.Lift{+timer_305, +last_306, +partners_307}:
              {==}
            case B.Tray{+last_308, +count_309, +full_310, +cool_311, +warm_312, +turn_313}:
              same_haul(z, dock_270, front_271, near_272, last_308, count_309, full_310, Nat.sub(cool_311, 1n), Nat.sub(warm_312, 1n), turn_313, parts, t, i, w, h_parts, h_w)
            case B.Still{}:
              {==}
        case B.Sink{}:
          {==}
        case B.Fixed{}:
          {==}

def keep_update(+z: Nat, +part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.update(part, c, parts, t, i, w))):
  match part:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          match c:
            case B.Belt{+load_7, +low_8, +nap_9}:
              keep_roll(z, load_7, nap_9, speed_2, B.limit(aligned_6, front_5, B.cells_of(w)), parts, t, B.Lane{i, front_5, rot_4}, w, h_w)
            case B.Smelt{+coal_10, +sand_11, +made_12, +progress_13, +turn_14}:
              h_w
            case B.Held{+item_15, +from_16, +gate_17, +age_18, +sand_19, +coal_20, +silicon_21}:
              h_w
            case B.Lanes{+seen_22, +e_23, +n_24, +w_25, +s_26}:
              h_w
            case B.Stock{+sand_27, +coal_28, +silicon_29, +take_30, +turn_31, +buffer_32, +count_33, +had_34}:
              h_w
            case B.Flips{+e_35, +n_36, +w_37, +s_38}:
              h_w
            case B.Lift{+timer_39, +last_40, +partners_41}:
              h_w
            case B.Tray{+last_42, +count_43, +full_44, +cool_45, +warm_46, +turn_47}:
              h_w
            case B.Still{}:
              h_w
        case B.Oven{+powered_48, +gain_49, +full_50, +near_51}:
          match c:
            case B.Belt{+load_52, +low_53, +nap_54}:
              h_w
            case B.Smelt{+coal_55, +sand_56, +made_57, +progress_58, +turn_59}:
              keep_dump(z, B.fire_of(t), parts, t, i, near_51, B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w), keep_cook(z, (powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w, h_w))
            case B.Held{+item_60, +from_61, +gate_62, +age_63, +sand_64, +coal_65, +silicon_66}:
              h_w
            case B.Lanes{+seen_67, +e_68, +n_69, +w_70, +s_71}:
              h_w
            case B.Stock{+sand_72, +coal_73, +silicon_74, +take_75, +turn_76, +buffer_77, +count_78, +had_79}:
              h_w
            case B.Flips{+e_80, +n_81, +w_82, +s_83}:
              h_w
            case B.Lift{+timer_84, +last_85, +partners_86}:
              h_w
            case B.Tray{+last_87, +count_88, +full_89, +cool_90, +warm_91, +turn_92}:
              h_w
            case B.Still{}:
              h_w
        case B.Hub{+near_93}:
          match c:
            case B.Belt{+load_94, +low_95, +nap_96}:
              h_w
            case B.Smelt{+coal_97, +sand_98, +made_99, +progress_100, +turn_101}:
              h_w
            case B.Held{+item_102, +from_103, +gate_104, +age_105, +sand_106, +coal_107, +silicon_108}:
              keep_hub(z, item_102, from_103, gate_104, age_105, sand_106, coal_107, silicon_108, parts, t, i, near_93, w, h_w)
            case B.Lanes{+seen_109, +e_110, +n_111, +w_112, +s_113}:
              h_w
            case B.Stock{+sand_114, +coal_115, +silicon_116, +take_117, +turn_118, +buffer_119, +count_120, +had_121}:
              h_w
            case B.Flips{+e_122, +n_123, +w_124, +s_125}:
              h_w
            case B.Lift{+timer_126, +last_127, +partners_128}:
              h_w
            case B.Tray{+last_129, +count_130, +full_131, +cool_132, +warm_133, +turn_134}:
              h_w
            case B.Still{}:
              h_w
        case B.Cross{+near_135}:
          match c:
            case B.Belt{+load_136, +low_137, +nap_138}:
              h_w
            case B.Smelt{+coal_139, +sand_140, +made_141, +progress_142, +turn_143}:
              h_w
            case B.Held{+item_144, +from_145, +gate_146, +age_147, +sand_148, +coal_149, +silicon_150}:
              h_w
            case B.Lanes{+seen_151, +e_152, +n_153, +w_154, +s_155}:
              keep_cross(z, e_152, n_153, w_154, s_155, parts, t, i, near_135, w, h_w)
            case B.Stock{+sand_156, +coal_157, +silicon_158, +take_159, +turn_160, +buffer_161, +count_162, +had_163}:
              h_w
            case B.Flips{+e_164, +n_165, +w_166, +s_167}:
              h_w
            case B.Lift{+timer_168, +last_169, +partners_170}:
              h_w
            case B.Tray{+last_171, +count_172, +full_173, +cool_174, +warm_175, +turn_176}:
              h_w
            case B.Still{}:
              h_w
        case B.Span{+phase_177, +powered_178, +to_179, +open_180, +near_181}:
          match c:
            case B.Belt{+load_182, +low_183, +nap_184}:
              h_w
            case B.Smelt{+coal_185, +sand_186, +made_187, +progress_188, +turn_189}:
              h_w
            case B.Held{+item_190, +from_191, +gate_192, +age_193, +sand_194, +coal_195, +silicon_196}:
              h_w
            case B.Lanes{+seen_197, +e_198, +n_199, +w_200, +s_201}:
              h_w
            case B.Stock{+sand_202, +coal_203, +silicon_204, +take_205, +turn_206, +buffer_207, +count_208, +had_209}:
              keep_span(z, to_179, phase_177, powered_178, open_180, near_181, sand_202, coal_203, silicon_204, take_205, turn_206, buffer_207, count_208, had_209, parts, t, i, w, h_w)
            case B.Flips{+e_210, +n_211, +w_212, +s_213}:
              h_w
            case B.Lift{+timer_214, +last_215, +partners_216}:
              h_w
            case B.Tray{+last_217, +count_218, +full_219, +cool_220, +warm_221, +turn_222}:
              h_w
            case B.Still{}:
              h_w
        case B.Gate{+kind_223, +item_224, +near_225}:
          h_w
        case B.Lifter{+item_226, +unit_227, +full_228}:
          match c:
            case B.Belt{+load_229, +low_230, +nap_231}:
              h_w
            case B.Smelt{+coal_232, +sand_233, +made_234, +progress_235, +turn_236}:
              h_w
            case B.Held{+item_237, +from_238, +gate_239, +age_240, +sand_241, +coal_242, +silicon_243}:
              h_w
            case B.Lanes{+seen_244, +e_245, +n_246, +w_247, +s_248}:
              h_w
            case B.Stock{+sand_249, +coal_250, +silicon_251, +take_252, +turn_253, +buffer_254, +count_255, +had_256}:
              h_w
            case B.Flips{+e_257, +n_258, +w_259, +s_260}:
              h_w
            case B.Lift{+timer_261, +last_262, +partners_263}:
              keep_lifter(z, item_226, unit_227, full_228, timer_261, last_262, partners_263, parts, t, i, w, h_w)
            case B.Tray{+last_264, +count_265, +full_266, +cool_267, +warm_268, +turn_269}:
              h_w
            case B.Still{}:
              h_w
        case B.Stack{+dock_270, +front_271, +near_272}:
          match c:
            case B.Belt{+load_273, +low_274, +nap_275}:
              h_w
            case B.Smelt{+coal_276, +sand_277, +made_278, +progress_279, +turn_280}:
              h_w
            case B.Held{+item_281, +from_282, +gate_283, +age_284, +sand_285, +coal_286, +silicon_287}:
              h_w
            case B.Lanes{+seen_288, +e_289, +n_290, +w_291, +s_292}:
              h_w
            case B.Stock{+sand_293, +coal_294, +silicon_295, +take_296, +turn_297, +buffer_298, +count_299, +had_300}:
              h_w
            case B.Flips{+e_301, +n_302, +w_303, +s_304}:
              h_w
            case B.Lift{+timer_305, +last_306, +partners_307}:
              h_w
            case B.Tray{+last_308, +count_309, +full_310, +cool_311, +warm_312, +turn_313}:
              keep_haul(z, dock_270, front_271, near_272, last_308, count_309, full_310, Nat.sub(cool_311, 1n), Nat.sub(warm_312, 1n), turn_313, parts, t, i, w, h_w)
            case B.Still{}:
              h_w
        case B.Sink{}:
          h_w
        case B.Fixed{}:
          h_w

def same_cell_asleep(+z: Nat, +c: B.Cell) -> {B.cell_asleep(e_Cell(z, c)) == B.cell_asleep(c) : Bool}:
  match c:
    case B.Belt{+load_1, +low_2, +nap_3}:
      {==}
    case B.Smelt{+coal_4, +sand_5, +made_6, +progress_7, +turn_8}:
      {==}
    case B.Held{+item_9, +from_10, +gate_11, +age_12, +sand_13, +coal_14, +silicon_15}:
      {==}
    case B.Lanes{+seen_16, +e_17, +n_18, +w_19, +s_20}:
      {==}
    case B.Stock{+sand_21, +coal_22, +silicon_23, +take_24, +turn_25, +buffer_26, +count_27, +had_28}:
      {==}
    case B.Flips{+e_29, +n_30, +w_31, +s_32}:
      {==}
    case B.Lift{+timer_33, +last_34, +partners_35}:
      {==}
    case B.Tray{+last_36, +count_37, +full_38, +cool_39, +warm_40, +turn_41}:
      {==}
    case B.Still{}:
      {==}

def same_requeue(+z: Nat, +gone: Bool, +c: B.Cell, +i: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> {B.requeue(gone, e_Cell(z, c), Sw.no(z, i), e_Work(z, w)) == e_Work(z, B.requeue(gone, c, i, w)) : B.Work}:
  match gone:
    case True{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          %Equal.sym(+List<B.Cell>, List.set(&2, B.Cell, eL_Cell(z, cells_1), Sw.no(z, i), e_Cell(z, c)), eL_Cell(z, List.set(&2, B.Cell, cells_1, i, c)), set_Cell(z, cells_1, i, c, h_w)) : {B.Work{_, eL_Nat(z, done_2), M.swap(eL_Nat(z, todo_3)), sold_4, wrong_5, lost_6} == e_Work(z, B.requeue(True{}, c, i, B.Work{cells_1, done_2, todo_3, sold_4, wrong_5, lost_6})) : B.Work}
          %Equal.sym(+List<Nat>, M.swap(eL_Nat(z, todo_3)), eL_Nat(z, M.swap(todo_3)), same_swap(z, todo_3)) : {B.Work{eL_Cell(z, List.set(&2, B.Cell, cells_1, i, c)), eL_Nat(z, done_2), _, sold_4, wrong_5, lost_6} == e_Work(z, B.requeue(True{}, c, i, B.Work{cells_1, done_2, todo_3, sold_4, wrong_5, lost_6})) : B.Work}
          {==}
    case False{}:
      match w:
        case B.Work{+cells_7, +done_8, +todo_9, +sold_10, +wrong_11, +lost_12}:
          %Equal.sym(+List<B.Cell>, List.set(&2, B.Cell, eL_Cell(z, cells_7), Sw.no(z, i), e_Cell(z, c)), eL_Cell(z, List.set(&2, B.Cell, cells_7, i, c)), set_Cell(z, cells_7, i, c, h_w)) : {B.Work{_, Con{Sw.no(z, i), eL_Nat(z, done_8)}, eL_Nat(z, todo_9), sold_10, wrong_11, lost_12} == e_Work(z, B.requeue(False{}, c, i, B.Work{cells_7, done_8, todo_9, sold_10, wrong_11, lost_12})) : B.Work}
          {==}

def keep_requeue(+z: Nat, +gone: Bool, +c: B.Cell, +i: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Work(z, B.requeue(gone, c, i, w))):
  match gone:
    case True{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          Sw.set_fits(z, B.Cell, cells_1, i, c, h_w)
    case False{}:
      match w:
        case B.Work{+cells_7, +done_8, +todo_9, +sold_10, +wrong_11, +lost_12}:
          Sw.set_fits(z, B.Cell, cells_7, i, c, h_w)

def same_settle(+z: Nat, +i: Nat, +r: B.Moved, +h_r: M.Yes(fits_Moved(z, r))) -> {B.settle(Sw.no(z, i), e_Moved(z, r)) == e_Work(z, B.settle(i, r)) : B.Work}:
  match r:
    case B.Moved{+cell_1, +work_2}:
      %Equal.sym(Bool, B.cell_asleep(e_Cell(z, cell_1)), B.cell_asleep(cell_1), same_cell_asleep(z, cell_1)) : {B.requeue(_, e_Cell(z, cell_1), Sw.no(z, i), e_Work(z, work_2)) == e_Work(z, B.settle(i, B.Moved{cell_1, work_2})) : B.Work}
      same_requeue(z, B.cell_asleep(cell_1), cell_1, i, work_2, h_r)

def keep_settle(+z: Nat, +i: Nat, +r: B.Moved, +h_r: M.Yes(fits_Moved(z, r))) -> M.Yes(fits_Work(z, B.settle(i, r))):
  match r:
    case B.Moved{+cell_1, +work_2}:
      keep_requeue(z, B.cell_asleep(cell_1), cell_1, i, work_2, h_r)

def same_visit(+z: Nat, +cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.visit(eM_Cell(z, cell), eM_Part(z, part), eL_Part(z, parts), t, Sw.no(z, i), e_Work(z, w)) == e_Work(z, B.visit(cell, part, parts, t, i, w)) : B.Work}:
  match cell:
    case None{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          {==}
    case Some{+y_7}:
      %Equal.sym(B.Moved, B.update(eM_Part(z, part), e_Cell(z, y_7), eL_Part(z, parts), t, Sw.no(z, i), e_Work(z, w)), e_Moved(z, B.update(part, y_7, parts, t, i, w)), same_update(z, part, y_7, parts, t, i, w, h_parts, h_w)) : {B.settle(Sw.no(z, i), _) == e_Work(z, B.visit(Some{y_7}, part, parts, t, i, w)) : B.Work}
      same_settle(z, i, B.update(part, y_7, parts, t, i, w), keep_update(z, part, y_7, parts, t, i, w, h_w))

def keep_visit(+z: Nat, +cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Work(z, B.visit(cell, part, parts, t, i, w))):
  match cell:
    case None{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          h_w
    case Some{+y_7}:
      keep_settle(z, i, B.update(part, y_7, parts, t, i, w), keep_update(z, part, y_7, parts, t, i, w, h_w))

def same_run(+z: Nat, +fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.run(fuel, eL_Part(z, parts), t, e_Work(z, w)) == e_Work(z, B.run(fuel, parts, t, w)) : B.Work}:
  match fuel:
    case 0n:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          match todo_3:
            case Nil{}:
              {==}
            case Con{+x_7, +r_8}:
              {==}
    case 1n++n_9:
      match w:
        case B.Work{+cells_10, +done_11, +todo_12, +sold_13, +wrong_14, +lost_15}:
          match todo_12:
            case Nil{}:
              {==}
            case Con{+x_16, +r_17}:
              %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, eL_Cell(z, cells_10), Sw.no(z, x_16)), eM_Cell(z, List.get(&2, B.Cell, cells_10, x_16)), get_Cell(z, cells_10, x_16, h_w)) : {B.run(n_9, eL_Part(z, parts), t, B.visit(_, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, x_16)), eL_Part(z, parts), t, Sw.no(z, x_16), B.Work{eL_Cell(z, cells_10), eL_Nat(z, done_11), eL_Nat(z, r_17), sold_13, wrong_14, lost_15})) == e_Work(z, B.run(1n+n_9, parts, t, B.Work{cells_10, done_11, Con{x_16, r_17}, sold_13, wrong_14, lost_15})) : B.Work}
              %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(z, parts), Sw.no(z, x_16)), eM_Part(z, List.get(&2, B.Part, parts, x_16)), get_Part(z, parts, x_16, h_parts)) : {B.run(n_9, eL_Part(z, parts), t, B.visit(eM_Cell(z, List.get(&2, B.Cell, cells_10, x_16)), _, eL_Part(z, parts), t, Sw.no(z, x_16), B.Work{eL_Cell(z, cells_10), eL_Nat(z, done_11), eL_Nat(z, r_17), sold_13, wrong_14, lost_15})) == e_Work(z, B.run(1n+n_9, parts, t, B.Work{cells_10, done_11, Con{x_16, r_17}, sold_13, wrong_14, lost_15})) : B.Work}
              %Equal.sym(B.Work, B.visit(eM_Cell(z, List.get(&2, B.Cell, cells_10, x_16)), eM_Part(z, List.get(&2, B.Part, parts, x_16)), eL_Part(z, parts), t, Sw.no(z, x_16), B.Work{eL_Cell(z, cells_10), eL_Nat(z, done_11), eL_Nat(z, r_17), sold_13, wrong_14, lost_15}), e_Work(z, B.visit(List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15})), same_visit(z, List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15}, h_parts, h_w)) : {B.run(n_9, eL_Part(z, parts), t, _) == e_Work(z, B.run(1n+n_9, parts, t, B.Work{cells_10, done_11, Con{x_16, r_17}, sold_13, wrong_14, lost_15})) : B.Work}
              same_run(z, n_9, parts, t, B.visit(List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15}), h_parts, keep_visit(z, List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15}, h_w))

def keep_run(+z: Nat, +fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Work(z, B.run(fuel, parts, t, w))):
  match fuel:
    case 0n:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          match todo_3:
            case Nil{}:
              h_w
            case Con{+x_7, +r_8}:
              h_w
    case 1n++n_9:
      match w:
        case B.Work{+cells_10, +done_11, +todo_12, +sold_13, +wrong_14, +lost_15}:
          match todo_12:
            case Nil{}:
              h_w
            case Con{+x_16, +r_17}:
              keep_run(z, n_9, parts, t, B.visit(List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15}), keep_visit(z, List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15}, h_w))

def e_Fill(+z: Nat, x: B.Fill) -> B.Fill:
  match x:
    case B.Fill{level, count, work}:
      B.Fill{level, count, e_Work(z, work)}

def same_fed(+z: Nat, +took: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +h_took: M.Yes(fitsM_Work(z, took)), +h_w: M.Yes(fits_Work(z, w))) -> {B.fed(eM_Work(z, took), level, unit, count, e_Work(z, w)) == e_Fill(z, B.fed(took, level, unit, count, w)) : B.Fill}:
  match took:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def keep_fed(+z: Nat, +took: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +h_took: M.Yes(fitsM_Work(z, took)), +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Fill(z, B.fed(took, level, unit, count, w))):
  match took:
    case None{}:
      h_w
    case Some{+y_1}:
      h_took

def same_supply(+z: Nat, +back: Nat) -> {B.supply(Sw.no(z, back)) == e_From(z, B.supply(back)) : B.From}:
  {==}

def same_fill.go(+z: Nat, +n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +f: B.Fill, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_f: M.Yes(fits_Fill(z, f))) -> {B.fill.go(n, eL_Part(z, parts), t, eM_Nat(z, entry), dir, Sw.no(z, back), unit, item, e_Fill(z, f)) == e_Fill(z, B.fill.go(n, parts, t, entry, dir, back, unit, item, f)) : B.Fill}:
  match n:
    case 0n:
      {==}
    case 1n++n_1:
      match f:
        case B.Fill{+level_2, +count_3, +work_4}:
          %Equal.sym(B.From, B.supply(Sw.no(z, back)), e_From(z, B.supply(back)), same_supply(z, back)) : {B.fill.go(n_1, eL_Part(z, parts), t, eM_Nat(z, entry), dir, Sw.no(z, back), unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level_2), eL_Part(z, parts), t, eM_Nat(z, entry), dir, _, item, e_Work(z, work_4)), level_2, unit, count_3, e_Work(z, work_4))) == e_Fill(z, B.fill.go(1n+n_1, parts, t, entry, dir, back, unit, item, B.Fill{level_2, count_3, work_4})) : B.Fill}
          %Equal.sym(Maybe<&2, B.Work>, B.ripe_give(Nat.is_le(unit, level_2), eL_Part(z, parts), t, eM_Nat(z, entry), dir, e_From(z, B.supply(back)), item, e_Work(z, work_4)), eM_Work(z, B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4)), same_ripe_give(z, Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4, h_parts, h_f)) : {B.fill.go(n_1, eL_Part(z, parts), t, eM_Nat(z, entry), dir, Sw.no(z, back), unit, item, B.fed(_, level_2, unit, count_3, e_Work(z, work_4))) == e_Fill(z, B.fill.go(1n+n_1, parts, t, entry, dir, back, unit, item, B.Fill{level_2, count_3, work_4})) : B.Fill}
          %Equal.sym(B.Fill, B.fed(eM_Work(z, B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4)), level_2, unit, count_3, e_Work(z, work_4)), e_Fill(z, B.fed(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4)), same_fed(z, B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4, keep_ripe_give(z, Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4, h_f), h_f)) : {B.fill.go(n_1, eL_Part(z, parts), t, eM_Nat(z, entry), dir, Sw.no(z, back), unit, item, _) == e_Fill(z, B.fill.go(1n+n_1, parts, t, entry, dir, back, unit, item, B.Fill{level_2, count_3, work_4})) : B.Fill}
          same_fill.go(z, n_1, parts, t, entry, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4), h_parts, keep_fed(z, B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4, keep_ripe_give(z, Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4, h_f), h_f))

def keep_fill.go(+z: Nat, +n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +f: B.Fill, +h_f: M.Yes(fits_Fill(z, f))) -> M.Yes(fits_Fill(z, B.fill.go(n, parts, t, entry, dir, back, unit, item, f))):
  match n:
    case 0n:
      h_f
    case 1n++n_1:
      match f:
        case B.Fill{+level_2, +count_3, +work_4}:
          keep_fill.go(z, n_1, parts, t, entry, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4), keep_fed(z, B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4, keep_ripe_give(z, Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4, h_f), h_f))

def same_capped(+z: Nat, +unit: Nat, +f: B.Fill, +h_f: M.Yes(fits_Fill(z, f))) -> {B.capped(unit, e_Fill(z, f)) == e_Fill(z, B.capped(unit, f)) : B.Fill}:
  match f:
    case B.Fill{+level_1, +count_2, +work_3}:
      {==}

def keep_capped(+z: Nat, +unit: Nat, +f: B.Fill, +h_f: M.Yes(fits_Fill(z, f))) -> M.Yes(fits_Fill(z, B.capped(unit, f))):
  match f:
    case B.Fill{+level_1, +count_2, +work_3}:
      h_f

def e_Feed(+z: Nat, x: B.Feed) -> B.Feed:
  match x:
    case B.Feed{entry, dir, back, item, rate}:
      B.Feed{eM_Nat(z, entry), dir, Sw.no(z, back), item, rate}

def same_fill(+z: Nat, +f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_w: M.Yes(fits_Work(z, w))) -> {B.fill(e_Feed(z, f), eL_Part(z, parts), t, level, e_Work(z, w)) == e_Fill(z, B.fill(f, parts, t, level, w)) : B.Fill}:
  match f:
    case B.Feed{+entry_1, +dir_2, +back_3, +item_4, +rate_5}:
      %Equal.sym(B.Fill, B.fill.go(6n, eL_Part(z, parts), t, eM_Nat(z, entry_1), dir_2, Sw.no(z, back_3), Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, e_Work(z, w)}), e_Fill(z, B.fill.go(6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w})), same_fill.go(z, 6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w}, h_parts, h_w)) : {B.capped(Rate.den(rate_5), _) == e_Fill(z, B.fill(B.Feed{entry_1, dir_2, back_3, item_4, rate_5}, parts, t, level, w)) : B.Fill}
      same_capped(z, Rate.den(rate_5), B.fill.go(6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w}), keep_fill.go(z, 6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w}, h_w))

def keep_fill(+z: Nat, +f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Fill(z, B.fill(f, parts, t, level, w))):
  match f:
    case B.Feed{+entry_1, +dir_2, +back_3, +item_4, +rate_5}:
      keep_capped(z, Rate.den(rate_5), B.fill.go(6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w}), keep_fill.go(z, 6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w}, h_w))

def e_Pour(+z: Nat, x: B.Pour) -> B.Pour:
  match x:
    case B.Pour{levels, coal, sand, work}:
      B.Pour{levels, coal, sand, e_Work(z, work)}

def same_absorb(+z: Nat, +f: B.Fill, +acc: B.Pour, +item: M.Item, +h_f: M.Yes(fits_Fill(z, f)), +h_acc: M.Yes(fits_Pour(z, acc))) -> {B.absorb(e_Fill(z, f), e_Pour(z, acc), item) == e_Pour(z, B.absorb(f, acc, item)) : B.Pour}:
  match f:
    case B.Fill{+level_1, +count_2, +work_3}:
      match acc:
        case B.Pour{+levels_4, +coal_5, +sand_6, +work_7}:
          match item:
            case M.Coal{}:
              {==}
            case M.Sand{}:
              {==}
            case M.Silicon{}:
              {==}

def keep_absorb(+z: Nat, +f: B.Fill, +acc: B.Pour, +item: M.Item, +h_f: M.Yes(fits_Fill(z, f)), +h_acc: M.Yes(fits_Pour(z, acc))) -> M.Yes(fits_Pour(z, B.absorb(f, acc, item))):
  match f:
    case B.Fill{+level_1, +count_2, +work_3}:
      match acc:
        case B.Pour{+levels_4, +coal_5, +sand_6, +work_7}:
          match item:
            case M.Coal{}:
              h_f
            case M.Sand{}:
              h_f
            case M.Silicon{}:
              h_f

def same_work_of(+z: Nat, +p: B.Pour, +h_p: M.Yes(fits_Pour(z, p))) -> {B.work_of(e_Pour(z, p)) == e_Work(z, B.work_of(p)) : B.Work}:
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      {==}

def keep_work_of(+z: Nat, +p: B.Pour, +h_p: M.Yes(fits_Pour(z, p))) -> M.Yes(fits_Work(z, B.work_of(p))):
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      h_p

def same_item_of(+z: Nat, +f: B.Feed) -> {B.item_of(e_Feed(z, f)) == B.item_of(f) : M.Item}:
  match f:
    case B.Feed{+entry_1, +dir_2, +back_3, +item_4, +rate_5}:
      {==}

def eL_Feed(+z: Nat, xs: +List<B.Feed>) -> +List<B.Feed>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Feed(z, x) <> eL_Feed(z, r)

def same_pour(+z: Nat, +feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_acc: M.Yes(fits_Pour(z, acc))) -> {B.pour(eL_Feed(z, feeds), eL_Part(z, parts), t, levels, e_Pour(z, acc)) == e_Pour(z, B.pour(feeds, parts, t, levels, acc)) : B.Pour}:
  match feeds:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(B.Work, B.work_of(e_Pour(z, acc)), e_Work(z, B.work_of(acc)), same_work_of(z, acc, h_acc)) : {B.pour(eL_Feed(z, r_2), eL_Part(z, parts), t, P.tail0(levels), B.absorb(B.fill(e_Feed(z, x_1), eL_Part(z, parts), t, P.head0(levels), _), e_Pour(z, acc), B.item_of(e_Feed(z, x_1)))) == e_Pour(z, B.pour(Con{x_1, r_2}, parts, t, levels, acc)) : B.Pour}
      %Equal.sym(B.Fill, B.fill(e_Feed(z, x_1), eL_Part(z, parts), t, P.head0(levels), e_Work(z, B.work_of(acc))), e_Fill(z, B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc))), same_fill(z, x_1, parts, t, P.head0(levels), B.work_of(acc), h_parts, keep_work_of(z, acc, h_acc))) : {B.pour(eL_Feed(z, r_2), eL_Part(z, parts), t, P.tail0(levels), B.absorb(_, e_Pour(z, acc), B.item_of(e_Feed(z, x_1)))) == e_Pour(z, B.pour(Con{x_1, r_2}, parts, t, levels, acc)) : B.Pour}
      %Equal.sym(M.Item, B.item_of(e_Feed(z, x_1)), B.item_of(x_1), same_item_of(z, x_1)) : {B.pour(eL_Feed(z, r_2), eL_Part(z, parts), t, P.tail0(levels), B.absorb(e_Fill(z, B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc))), e_Pour(z, acc), _)) == e_Pour(z, B.pour(Con{x_1, r_2}, parts, t, levels, acc)) : B.Pour}
      %Equal.sym(B.Pour, B.absorb(e_Fill(z, B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc))), e_Pour(z, acc), B.item_of(x_1)), e_Pour(z, B.absorb(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1))), same_absorb(z, B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1), keep_fill(z, x_1, parts, t, P.head0(levels), B.work_of(acc), keep_work_of(z, acc, h_acc)), h_acc)) : {B.pour(eL_Feed(z, r_2), eL_Part(z, parts), t, P.tail0(levels), _) == e_Pour(z, B.pour(Con{x_1, r_2}, parts, t, levels, acc)) : B.Pour}
      same_pour(z, r_2, parts, t, P.tail0(levels), B.absorb(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1)), h_parts, keep_absorb(z, B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1), keep_fill(z, x_1, parts, t, P.head0(levels), B.work_of(acc), keep_work_of(z, acc, h_acc)), h_acc))

def keep_pour(+z: Nat, +feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +h_acc: M.Yes(fits_Pour(z, acc))) -> M.Yes(fits_Pour(z, B.pour(feeds, parts, t, levels, acc))):
  match feeds:
    case Nil{}:
      h_acc
    case Con{+x_1, +r_2}:
      keep_pour(z, r_2, parts, t, P.tail0(levels), B.absorb(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1)), keep_absorb(z, B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1), keep_fill(z, x_1, parts, t, P.head0(levels), B.work_of(acc), keep_work_of(z, acc, h_acc)), h_acc))

def e_State(+z: Nat, x: B.State) -> B.State:
  match x:
    case B.State{cells, order, levels, clock, warm, fault}:
      B.State{eL_Cell(z, cells), eL_Nat(z, order), levels, clock, warm, fault}

def e_After(+z: Nat, x: B.After) -> B.After:
  match x:
    case B.After{state, report}:
      B.After{e_State(z, state), report}

def same_finish(+z: Nat, +fault: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +sold: Nat, +coal_in: Nat, +sand_in: Nat, +h_cells: M.Yes(fitsL_Cell(z, cells))) -> {B.finish(fault, eL_Cell(z, cells), eL_Nat(z, order), levels, clock, sold, coal_in, sand_in) == e_After(z, B.finish(fault, cells, order, levels, clock, sold, coal_in, sand_in)) : B.After}:
  {==}

def keep_finish(+z: Nat, +fault: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +sold: Nat, +coal_in: Nat, +sand_in: Nat, +h_cells: M.Yes(fitsL_Cell(z, cells))) -> M.Yes(fits_After(z, B.finish(fault, cells, order, levels, clock, sold, coal_in, sand_in))):
  h_cells

def same_close(+z: Nat, +p: B.Pour, +clock: Nat, +fault: Bool, +h_p: M.Yes(fits_Pour(z, p))) -> {B.close(e_Pour(z, p), clock, fault) == e_After(z, B.close(p, clock, fault)) : B.After}:
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      match work_4:
        case B.Work{+cells_5, +done_6, +todo_7, +sold_8, +wrong_9, +lost_10}:
          %Equal.sym(+List<Nat>, List.reverse.go(&2, Nat, eL_Nat(z, done_6), eL_Nat(z, todo_7)), eL_Nat(z, List.reverse.go(&2, Nat, done_6, todo_7)), rev_Nat(z, done_6, todo_7)) : {B.finish((fault || (lost_10 || wrong_9)), eL_Cell(z, cells_5), _, levels_1, clock, sold_8, coal_2, sand_3) == e_After(z, B.close(B.Pour{levels_1, coal_2, sand_3, B.Work{cells_5, done_6, todo_7, sold_8, wrong_9, lost_10}}, clock, fault)) : B.After}
          same_finish(z, (fault || (lost_10 || wrong_9)), cells_5, List.reverse.go(&2, Nat, done_6, todo_7), levels_1, clock, sold_8, coal_2, sand_3, h_p)

def keep_close(+z: Nat, +p: B.Pour, +clock: Nat, +fault: Bool, +h_p: M.Yes(fits_Pour(z, p))) -> M.Yes(fits_After(z, B.close(p, clock, fault))):
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      match work_4:
        case B.Work{+cells_5, +done_6, +todo_7, +sold_8, +wrong_9, +lost_10}:
          keep_finish(z, (fault || (lost_10 || wrong_9)), cells_5, List.reverse.go(&2, Nat, done_6, todo_7), levels_1, clock, sold_8, coal_2, sand_3, h_p)

def same_ran(+z: Nat, +parts: +List<B.Part>, +t: B.Tick, +p: B.Pour, +h_parts: M.Yes(fitsL_Part(z, parts)), +h_p: M.Yes(fits_Pour(z, p))) -> {B.ran(eL_Part(z, parts), t, e_Pour(z, p)) == e_Pour(z, B.ran(parts, t, p)) : B.Pour}:
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      %Equal.sym(Nat, List.length(&2, B.Part, eL_Part(z, parts)), List.length(&2, B.Part, parts), len_Part(z, parts)) : {B.Pour{levels_1, coal_2, sand_3, B.run(Nat.mul(4n, _), eL_Part(z, parts), t, e_Work(z, work_4))} == e_Pour(z, B.ran(parts, t, B.Pour{levels_1, coal_2, sand_3, work_4})) : B.Pour}
      %Equal.sym(B.Work, B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), eL_Part(z, parts), t, e_Work(z, work_4)), e_Work(z, B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, work_4)), same_run(z, Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, work_4, h_parts, h_p)) : {B.Pour{levels_1, coal_2, sand_3, _} == e_Pour(z, B.ran(parts, t, B.Pour{levels_1, coal_2, sand_3, work_4})) : B.Pour}
      {==}

def keep_ran(+z: Nat, +parts: +List<B.Part>, +t: B.Tick, +p: B.Pour, +h_p: M.Yes(fits_Pour(z, p))) -> M.Yes(fits_Pour(z, B.ran(parts, t, p))):
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      keep_run(z, Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, work_4, h_p)

def e_Plant(+z: Nat, x: B.Plant) -> B.Plant:
  match x:
    case B.Plant{parts, feeds}:
      B.Plant{eL_Part(z, parts), eL_Feed(z, feeds)}

def same_tick(+z: Nat, +m: B.Plant, +s: B.State, +h_m: M.Yes(fits_Plant(z, m)), +h_s: M.Yes(fits_State(z, s))) -> {B.tick(e_Plant(z, m), e_State(z, s)) == e_After(z, B.tick(m, s)) : B.After}:
  match m:
    case B.Plant{+parts_1, +feeds_2}:
      match s:
        case B.State{+cells_3, +order_4, +levels_5, +clock_6, +warm_7, +fault_8}:
          %Equal.sym(B.Pour, B.pour(eL_Feed(z, feeds_2), eL_Part(z, parts_1), B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{eL_Cell(z, cells_3), Nil{}, eL_Nat(z, order_4), 0n, False{}, False{}}}), e_Pour(z, B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}})), same_pour(z, feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}, h_m, h_s)) : {B.close(B.ran(eL_Part(z, parts_1), B.tick_of(B.later(clock_6), warm_7), _), B.later(clock_6), fault_8) == e_After(z, B.tick(B.Plant{parts_1, feeds_2}, B.State{cells_3, order_4, levels_5, clock_6, warm_7, fault_8})) : B.After}
          %Equal.sym(B.Pour, B.ran(eL_Part(z, parts_1), B.tick_of(B.later(clock_6), warm_7), e_Pour(z, B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}))), e_Pour(z, B.ran(parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}))), same_ran(z, parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}), h_m, keep_pour(z, feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}, h_s))) : {B.close(_, B.later(clock_6), fault_8) == e_After(z, B.tick(B.Plant{parts_1, feeds_2}, B.State{cells_3, order_4, levels_5, clock_6, warm_7, fault_8})) : B.After}
          same_close(z, B.ran(parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}})), B.later(clock_6), fault_8, keep_ran(z, parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}), keep_pour(z, feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}, h_s)))

def keep_tick(+z: Nat, +m: B.Plant, +s: B.State, +h_s: M.Yes(fits_State(z, s))) -> M.Yes(fits_After(z, B.tick(m, s))):
  match m:
    case B.Plant{+parts_1, +feeds_2}:
      match s:
        case B.State{+cells_3, +order_4, +levels_5, +clock_6, +warm_7, +fault_8}:
          keep_close(z, B.ran(parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}})), B.later(clock_6), fault_8, keep_ran(z, parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}), keep_pour(z, feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}, h_s)))

def e_Live(+z: Nat, x: B.Live) -> B.Live:
  match x:
    case B.Live{plant, state}:
      B.Live{e_Plant(z, plant), e_State(z, state)}

def same_after(+z: Nat, +m: B.Plant, r: B.After) -> {B.after(e_Plant(z, m), e_After(z, r)) == e_Live(z, B.after(m, r)) : B.Live}:
  match r:
    case B.After{s, report}:
      {==}

def keep_after(+z: Nat, +m: B.Plant, r: B.After, +h: M.Yes(fits_Plant(z, m)), g: M.Yes(fits_After(z, r))) -> M.Yes(fits_Live(z, B.after(m, r))):
  match r:
    case B.After{s, report}:
      %Equal.sym(Bool, fits_Plant(z, m), True{}, h) : M.Yes(_ && fits_State(z, s))
      g

def left_of(a: Bool, +b: Bool, h: M.Yes(a && b)) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def right_of(a: Bool, +b: Bool, h: M.Yes(a && b)) -> M.Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(h))

# A tick of the machine with the two numbers changed is the tick of the machine, changed.
def same_step(+z: Nat, x: B.Live, +h: M.Yes(fits_Live(z, x))) -> {B.step(e_Live(z, x)) == e_Live(z, B.step(x)) : B.Live}:
  match x:
    case B.Live{+m, +s}:
      %Equal.sym(B.After, B.tick(e_Plant(z, m), e_State(z, s)), e_After(z, B.tick(m, s)), same_tick(z, m, s, left_of(fits_Plant(z, m), fits_State(z, s), h), right_of(fits_Plant(z, m), fits_State(z, s), h))) :
        {B.after(e_Plant(z, m), _) == e_Live(z, B.after(m, B.tick(m, s))) : B.Live}
      same_after(z, m, B.tick(m, s))

def keep_step(+z: Nat, x: B.Live, +h: M.Yes(fits_Live(z, x))) -> M.Yes(fits_Live(z, B.step(x))):
  match x:
    case B.Live{+m, +s}:
      keep_after(z, m, B.tick(m, s), left_of(fits_Plant(z, m), fits_State(z, s), h), keep_tick(z, m, s, right_of(fits_Plant(z, m), fits_State(z, s), h)))
