# first
# Whom a router took its item from; nobody, 0, when it holds none.
def giver(z: Nat, item: Maybe<&2, M.Item>, from: Nat) -> Nat:
  match item:
    case None{}:
      from
    case Some{i}:
      Sw.no(z, from)

# first
# A gate that hands on knows its own number.
def known(part: Maybe<&2, B.Part>, me: Maybe<&2, Nat>) -> Bool:
  match part me:
    case None{} me:
      True{}
    case Some{p} Some{k}:
      True{}
    case Some{p} None{}:
      False{}

# first
def known_some(part: Maybe<&2, B.Part>, k: Nat) -> M.Yes(known(part, Some{k})):
  match part:
    case None{}:
      {==}
    case Some{p}:
      {==}

# first
def known_at(+parts: +List<B.Part>, me: Maybe<&2, Nat>) -> M.Yes(known(B.part_at(parts, me), me)):
  match me:
    case None{}:
      {==}
    case Some{+k}:
      known_some(List.get(&2, B.Part, parts, k), k)

# first
def fitsL_Cell(z: Nat, cells: +List<B.Cell>) -> Bool:
  Sw.fits(z, B.Cell, cells)

# first
def fitsL_Part(z: Nat, parts: +List<B.Part>) -> Bool:
  Sw.fits(z, B.Part, parts)

# first
def fits_Work(z: Nat, w: B.Work) -> Bool:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      fitsL_Cell(z, cells)

# first
def fitsM_Work(z: Nat, w: Maybe<&2, B.Work>) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      fits_Work(z, v)

# first
def fits_Moved(z: Nat, r: B.Moved) -> Bool:
  match r:
    case B.Moved{c, w}:
      fits_Work(z, w)

# first
def fits_Passed(z: Nat, r: B.Passed) -> Bool:
  match r:
    case B.Passed{c, w}:
      fits_Work(z, w)

# first
def fits_Sent(z: Nat, r: B.Sent) -> Bool:
  match r:
    case B.Sent{k, i, w}:
      fits_Work(z, w)

# first
def fitsM_Sent(z: Nat, r: Maybe<&2, B.Sent>) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{s}:
      fits_Sent(z, s)

# first
def fits_Fill(z: Nat, r: B.Fill) -> Bool:
  match r:
    case B.Fill{l, c, w}:
      fits_Work(z, w)

# first
def fits_Pour(z: Nat, r: B.Pour) -> Bool:
  match r:
    case B.Pour{l, c, s, w}:
      fits_Work(z, w)

# first
def fits_State(z: Nat, r: B.State) -> Bool:
  match r:
    case B.State{cells, order, levels, clock, warm, fault}:
      fitsL_Cell(z, cells)

# first
def fits_After(z: Nat, r: B.After) -> Bool:
  match r:
    case B.After{s, report}:
      fits_State(z, s)

# first
def fits_Plant(z: Nat, r: B.Plant) -> Bool:
  match r:
    case B.Plant{parts, feeds}:
      fitsL_Part(z, parts)

# first
def fits_Live(+z: Nat, r: B.Live) -> Bool:
  match r:
    case B.Live{m, s}:
      fits_Plant(z, m) && fits_State(z, s)

# before onward
def onward_some(z: Nat, me: Maybe<&2, Nat>, +kind: B.Valve, +f: B.From, +p: B.Part, h: M.Yes(known(Some{p}, me))) ->
    {B.onward(eM_Nat(z, me), kind, e_From(z, f)) == e_From(z, B.onward(me, kind, f)) : B.From}:
  match me f:
    case Some{k} B.From{index, belt, inst, third, over, link}:
      {==}
    case None{} +f:
      Empty.absurd({B.onward(None{}, kind, e_From(z, f)) == e_From(z, B.onward(None{}, kind, f)) : B.From}, M.clash(h))

# before put
# needs List<Ix>
def app_Nat(+z: Nat, xs: +List<Nat>, +ys: +List<Nat>) -> {List.append(&2, Nat, eL_Nat(z, xs), eL_Nat(z, ys)) == eL_Nat(z, List.append(&2, Nat, xs, ys)) : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.cong(+List<Nat>, +List<Nat>, t => Sw.no(z, x) <> t, List.append(&2, Nat, eL_Nat(z, r), eL_Nat(z, ys)), eL_Nat(z, List.append(&2, Nat, r, ys)), app_Nat(z, r, ys))

# before put
def rev_Nat(+z: Nat, xs: +List<Nat>, +acc: +List<Nat>) -> {List.reverse.go(&2, Nat, eL_Nat(z, xs), eL_Nat(z, acc)) == eL_Nat(z, List.reverse.go(&2, Nat, xs, acc)) : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, r}:
      rev_Nat(z, r, x <> acc)

# before put
def same_wake(+z: Nat, woke: Bool, +i: Nat, +todo: +List<Nat>) -> {M.wake(woke, Sw.no(z, i), eL_Nat(z, todo)) == eL_Nat(z, M.wake(woke, i, todo)) : +List<Nat>}:
  match woke:
    case True{}:
      app_Nat(z, todo, [i])
    case False{}:
      {==}

# before put
def swap_go(+z: Nat, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {M.swap.go(eL_Nat(z, t), Sw.no(z, h), eL_Nat(z, acc)) == eL_Nat(z, M.swap.go(t, h, acc)) : +List<Nat>}:
  match t:
    case Nil{}:
      Equal.cong(+List<Nat>, +List<Nat>, t => Sw.no(z, h) <> t, List.reverse(&2, Nat, eL_Nat(z, acc)), eL_Nat(z, List.reverse(&2, Nat, acc)), rev_Nat(z, acc, Nil{}))
    case Con{x, r}:
      swap_go(z, r, x, h <> acc)

# before put
def same_swap(+z: Nat, todo: +List<Nat>) -> {M.swap(eL_Nat(z, todo)) == eL_Nat(z, M.swap(todo)) : +List<Nat>}:
  match todo:
    case Nil{}:
      {==}
    case Con{h, t}:
      swap_go(z, t, h, Nil{})

# before seek
# needs Maybe<&2, B.Found>;B.Way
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

# before choose
# needs Maybe<&2, B.Chosen>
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

# before insert
# needs List<B.Stat>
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

# before first_taker
# needs Maybe<&2, B.Stat>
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

# before lifter
def len_Partner(+z: Nat, ps: +List<B.Partner>) -> {List.length(&2, B.Partner, eL_Partner(z, ps)) == List.length(&2, B.Partner, ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{x, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, B.Partner, eL_Partner(z, r)), List.length(&2, B.Partner, r), len_Partner(z, r))

# before pour_out
def tray_done_at(done: Bool, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +k: Nat, +v: B.Work, +z: Nat,
  h: {B.pour_out(p, last, c, k, eL_Part(z, parts), t, Sw.no(z, i), eL_Way(z, near), e_Work(z, v)) == e_Moved(z, B.pour_out(p, last, c, k, parts, t, i, near, v)) : B.Moved}) ->
    {B.tray_done(done, k, e_Work(z, v), n => w => B.pour_out(p, last, c, n, eL_Part(z, parts), t, Sw.no(z, i), eL_Way(z, near), w)) ==
      e_Moved(z, B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w))) : B.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      h

# before pour_out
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

# before pour_out
def keep_tray_done(done: Bool, +k: Nat, +v: B.Work, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +z: Nat,
  g: M.Yes(fits_Work(z, v)), h: M.Yes(fits_Moved(z, B.pour_out(p, last, c, k, parts, t, i, near, v)))) ->
    M.Yes(fits_Moved(z, B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w)))):
  match done:
    case True{}:
      g
    case False{}:
      h

# before pour_out
def keep_poured(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +z: Nat,
  +g: M.Yes(fitsM_Sent(z, out)), +g2: M.Yes(fits_Work(z, w)),
  h: @+k:Nat -> @+v:B.Work -> M.Yes(fits_Work(z, v)) -> M.Yes(fits_Moved(z, B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)))) ->
    M.Yes(fits_Moved(z, B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x)))):
  match out:
    case None{}:
      g2
    case Some{B.Sent{+k, item, +v}}:
      keep_tray_done(Nat.is_eq(count, 1n), k, v, p, last, Nat.sub(count, 1n), parts, t, i, near, z, g, h(k, v, g))

def keep_pour_out(+z: Nat, fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work,
    +h_w: M.Yes(fits_Work(z, w))) -> M.Yes(fits_Moved(z, B.pour_out(fuel, last, count, turn, parts, t, i, near, w))):
  match fuel:
    case 0n:
      h_w
    case 1n++p:
      keep_poured(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), p, last, count, turn, w, parts, t, i, near, z, keep_unload(z, parts, t, i, near, turn, B.tray_offer(last), w, h_w), h_w,
        +k => +v => +g => keep_pour_out(z, p, last, Nat.sub(count, 1n), k, parts, t, i, near, v, g))

def same_after(+z: Nat, +m: B.Plant, r: B.After) -> {B.after(e_Plant(z, m), e_After(z, r)) == e_Live(z, B.after(m, r)) : B.Live}:
  match r:
    case B.After{s, report}:
      {==}

def keep_after(+z: Nat, +m: B.Plant, r: B.After, +h: M.Yes(fits_Plant(z, m)), g: M.Yes(fits_After(z, r))) -> M.Yes(fits_Live(z, B.after(m, r))):
  match r:
    case B.After{s, report}:
      %Equal.sym(Bool, fits_Plant(z, m), True{}, h) : M.Yes(_ && fits_State(z, s))
      g

# before step
def left_of(a: Bool, +b: Bool, h: M.Yes(a && b)) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      h

# before step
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
