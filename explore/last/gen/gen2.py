PART='B.Span{phase, powered, None{}, open, B.Way{o, dir} <> more}'
TRK='B.Track{speed, armored, rot, Some{v}, False{}}'
# parameter pack (declaration, use)
D='''+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +phase: Bool, +powered: Bool, +open: B.Sides, +more: +List<B.Way>, +me: H.Mark, +mo: H.Mark,
  +ee: {List.get(&2, B.Part, parts, e) == Some{%s} : Maybe<&2, B.Part>},
  +eo: {List.get(&2, B.Part, parts, o) == Some{%s} : Maybe<&2, B.Part>},
  +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == Some{me} : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>},
  +qe: {H.allow(H.main_of(me), M.Silicon{}) == False{} : Bool}, +qo: M.Yes(quiet(H.main_of(mo))),
  +op: M.Yes(B.bit(open, dir)), +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)),
  +sb: M.Yes(sends_but(parts, ms, 0n, e, parts, ms)), +ne: {Nat.is_eq(e, o) == False{} : Bool}'''%(PART,TRK)
U='parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, qe, qo, op, en, sb, ne'
S='''
# ---- A bridge end that hands its first item to a belt out ----

# Nothing is marked.
def quiet(+q: H.Kinds) -> Bool:
  Bool.not(H.allow(q, M.Coal{})) && (Bool.not(H.allow(q, M.Sand{})) && Bool.not(H.allow(q, M.Silicon{})))

def spot(x: M.Exit) -> U32:
  match x:
    case M.Into{k, side}:
      M.entry(side)
    case o:
      0

# A bridge can hand an item to a belt that it meets like this, and the item reaches the end of the belt.
def enters(x: M.Exit, armored: Bool, +k: Nat, +speed: U32) -> Bool:
  match x:
    case M.Into{z, +side}:
      (Bool.not(armored) || Bool.not(side)) && W.soon(k, speed, M.entry(side))
    case o:
      False{}

def yes_eq(b: Bool, +c: Bool, e: M.Yes(b && c)) -> {True{} == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(e))

def belt_gets(x: M.Exit, armored: Bool, +k: Nat, +speed: U32, +it: M.Item, +low: U32, +en: M.Yes(enters(x, armored, k, speed)), +room: M.Yes(M.open(low, False{}) && M.open(low, True{}))) ->
    {B.belt_take(x, armored, False{}, M.Empty{}, it, low) == Some{B.Belt{M.One{it, spot(x)}, low, 0n}} : Maybe<&2, B.Cell>}:
  match x armored:
    case M.Wall{} +a:
      Empty.absurd({None{} == Some{B.Belt{M.One{it, 0}, low, 0n}} : Maybe<&2, B.Cell>}, M.clash(en))
    case M.Sink{} +a:
      Empty.absurd({None{} == Some{B.Belt{M.One{it, 0}, low, 0n}} : Maybe<&2, B.Cell>}, M.clash(en))
    case M.Into{z, False{}} False{}:
      %yes_eq(M.open(low, False{}), M.open(low, True{}), room) : {B.belt_in(_ && True{}, M.Empty{}, it, M.entry(False{}), low) == Some{B.Belt{M.One{it, M.entry(False{})}, low, 0n}} : Maybe<&2, B.Cell>}
      {==}
    case M.Into{z, False{}} True{}:
      %yes_eq(M.open(low, False{}), M.open(low, True{}), room) : {B.belt_in(_ && True{}, M.Empty{}, it, M.entry(False{}), low) == Some{B.Belt{M.One{it, M.entry(False{})}, low, 0n}} : Maybe<&2, B.Cell>}
      {==}
    case M.Into{z, True{}} False{}:
      %Equal.sym(Bool, M.open(low, True{}), True{}, M.right(M.open(low, False{}), M.open(low, True{}), room)) :
        {B.belt_in(_ && True{}, M.Empty{}, it, M.entry(True{}), low) == Some{B.Belt{M.One{it, M.entry(True{})}, low, 0n}} : Maybe<&2, B.Cell>}
      {==}
    case M.Into{z, True{}} True{}:
      Empty.absurd({B.belt_in(M.open(low, True{}) && False{}, M.Empty{}, it, M.entry(True{}), low) == Some{B.Belt{M.One{it, M.entry(True{})}, low, 0n}} : Maybe<&2, B.Cell>}, M.clash(en))

def enters_soon(x: M.Exit, armored: Bool, +k: Nat, +speed: U32, +en: M.Yes(enters(x, armored, k, speed))) -> M.Yes(W.soon(k, speed, spot(x))):
  match x:
    case M.Into{z, +side}:
      M.right(Bool.not(armored) || Bool.not(side), W.soon(k, speed, M.entry(side)), en)
    case M.Wall{}:
      H.no_yes(M.Yes(W.soon(k, speed, 0)), en)
    case M.Sink{}:
      H.no_yes(M.Yes(W.soon(k, speed, 0)), en)

# The new cell of a block that is in the order, or is put into it.
def fresh(w: B.Work, +y: W.Eye, +j: Nat, +d: B.Cell, +woke: Bool, +c0: B.Cell, +ec: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c0} : Maybe<&2, B.Cell>},
  +l: M.Yes(W.lined(False{}, j, List.get(&2, B.Cell, B.cells_of(w), j), dones(w), todos(w))), +h: M.Yes(W.eye(y, Some{d})),
  +n: M.Yes(Bool.not(B.asleep(List.get(&2, B.Cell, B.cells_of(w), j))) || woke)) -> M.Yes(W.placed(False{}, y, j, B.put(j, d, woke, w))):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +new = List.get(&2, B.Cell, List.set(&2, B.Cell, cells, j, d), j)
      M.joined(W.eye(y, new), W.lined(False{}, j, new, done, M.wake(woke, j, todo)),
        (%Equal.sym(Maybe<&2, B.Cell>, new, Some{d}, set_get(cells, j, c0, d, ec)) : M.Yes(W.eye(y, _))
        h),
        W.line_set(True{}, False{}, cells, done, todo, j, d, woke, j, M.nat_same(j), l, n))

def dones(w: B.Work) -> +List<Nat>:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      done

def todos(w: B.Work) -> +List<Nat>:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      todo

def placed_line(w: B.Work, +y: W.Eye, +j: Nat, +h: M.Yes(W.placed(False{}, y, j, w))) -> M.Yes(W.lined(False{}, j, List.get(&2, B.Cell, B.cells_of(w), j), dones(w), todos(w))):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      M.right(W.eye(y, List.get(&2, B.Cell, cells, j)), W.lined(False{}, j, List.get(&2, B.Cell, cells, j), done, todo), h)

# The item is on the belt now.
def lands_on(+parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +e: Nat, +it: M.Item, +w: B.Work, +low: U32, +nap: Nat,
  +eo: {List.get(&2, B.Part, parts, o) == Some{TRK} : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{B.Belt{M.Empty{}, low, nap}} : Maybe<&2, B.Cell>},
  +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)), +room: M.Yes(M.open(low, False{}) && M.open(low, True{})), +ri: M.Yes(H.raw(it)),
  +l: M.Yes(W.lined(False{}, o, List.get(&2, B.Cell, B.cells_of(w), o), dones(w), todos(w)))) ->
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.hand(3n, parts, t, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, B.cells_of(w), o), dir, B.plain(e), it, w))):
  +x = M.meet(0n, dir, rot)
  +woke = B.asleep(Some{B.Belt{M.Empty{}, low, nap}})
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, o), Some{TRK}, eo) :
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.hand(3n, parts, t, Some{o}, _, List.get(&2, B.Cell, B.cells_of(w), o), dir, B.plain(e), it, w)))
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), o), Some{B.Belt{M.Empty{}, low, nap}}, ec) :
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.hand(3n, parts, t, Some{o}, Some{TRK}, _, dir, B.plain(e), it, w)))
  %Equal.sym(Maybe<&2, B.Cell>, B.belt_take(x, armored, False{}, M.Empty{}, it, low), Some{B.Belt{M.One{it, spot(x)}, low, 0n}}, belt_gets(x, armored, k, speed, it, low, en, room)) :
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.stored(_, woke, Some{o}, w)))
  fresh(w, W.Lead{k, speed}, o, B.Belt{M.One{it, spot(x)}, low, 0n}, woke, B.Belt{M.Empty{}, low, nap}, ec, l,
    M.joined(H.raw(it), W.soon(k, speed, spot(x)), ri, enters_soon(x, armored, k, speed, en)),
    (%Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), o), Some{B.Belt{M.Empty{}, low, nap}}, ec) : M.Yes(Bool.not(B.asleep(_)) || woke)
    W.not_or(woke)))

def takes_it(+parts: +List<B.Part>, +cells: +List<B.Cell>, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +e: Nat, +it: M.Item, +low: U32, +nap: Nat,
  +eo: {List.get(&2, B.Part, parts, o) == Some{TRK} : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, cells, o) == Some{B.Belt{M.Empty{}, low, nap}} : Maybe<&2, B.Cell>},
  +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)), +room: M.Yes(M.open(low, False{}) && M.open(low, True{}))) ->
    M.Yes(B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), it)):
  +x = M.meet(0n, dir, rot)
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, o), Some{TRK}, eo) :
    M.Yes(B.accepts(3n, parts, cells, Some{o}, _, List.get(&2, B.Cell, cells, o), dir, B.plain(e), it))
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, cells, o), Some{B.Belt{M.Empty{}, low, nap}}, ec) :
    M.Yes(B.accepts(3n, parts, cells, Some{o}, Some{TRK}, _, dir, B.plain(e), it))
  %Equal.sym(Maybe<&2, B.Cell>, B.belt_take(x, armored, False{}, M.Empty{}, it, low), Some{B.Belt{M.One{it, spot(x)}, low, 0n}}, belt_gets(x, armored, k, speed, it, low, en, room)) :
    M.Yes(B.taken(_))
  {==}

# Coal or sand in the bridge end goes to that belt.
def first_goes(+parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +k: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +dir: Game.Rot, +e: Nat, +it: M.Item, +w: B.Work, +low: U32, +nap: Nat,
  +eo: {List.get(&2, B.Part, parts, o) == Some{TRK} : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{B.Belt{M.Empty{}, low, nap}} : Maybe<&2, B.Cell>},
  +en: M.Yes(enters(M.meet(0n, dir, rot), armored, k, speed)), +room: M.Yes(M.open(low, False{}) && M.open(low, True{})), +ri: M.Yes(H.raw(it)),
  +l: M.Yes(W.lined(False{}, o, List.get(&2, B.Cell, B.cells_of(w), o), dones(w), todos(w))), +ne: {Nat.is_eq(e, o) == False{} : Bool},
  +more: +List<B.Way>, +off: B.Offer, +hw: {B.wants(parts, B.cells_of(w), B.plain(e), off, B.Way{o, dir}) == Some{it} : Maybe<&2, M.Item>},
  +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +buffer: +List<B.Parcel>, +count: Nat) ->
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.settle(e, B.out_go(B.unload(parts, t, e, B.Way{o, dir} <> more, 0n, off, w), sand, coal, silicon, tk, 0n, buffer, count, w)))):
  +cells = B.cells_of(w)
  +f = B.plain(e)
  %Equal.sym(Maybe<&2, M.Item>, B.wants(parts, cells, f, off, B.Way{o, dir}), Some{it}, hw) :
    M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.settle(e, B.out_go(B.emit(B.or_early(B.found(_, B.Way{o, dir}, 0n, u => B.seek(more, 1n, 0n, True{}, parts, cells, f, off)), B.Way{o, dir} <> more, 0n, parts, cells, f, off), parts, t, f, w),
      sand, coal, silicon, tk, 0n, buffer, count, w))))
  +u = B.hand(3n, parts, t, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, f, it, w)
  W.settle_seen(B.Moved{B.stock_less(it, sand, coal, silicon, tk, 1n, buffer, count), u}, e, W.Place{False{}}, W.Lead{k, speed}, o, ne,
    lands_on(parts, t, o, v, k, speed, armored, rot, dir, e, it, w, low, nap, eo, ec, en, room, ri, l))

def and_no(a: Bool) -> {False{} == (a && False{}) : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def none_due(now: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides, way: B.Way) ->
    {B.due(now, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}, way) == None{} : Maybe<&2, M.Item>}:
  match now way:
    case False{} way:
      {==}
    case True{} B.Way{+to, +dir}:
      +ok = B.bit(open, dir) && True{}
      %and_no(ok) : {B.first3(_, _, _) == None{} : Maybe<&2, M.Item>}
      {==}

def none_seek(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides) ->
    {B.seek(ways, k, turn, late, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}) == None{} : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +off = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
      +now = Bool.not(Bool.xor(Nat.is_le(turn, k), late))
      %Equal.sym(Maybe<&2, M.Item>, B.due(now, parts, cells, f, off, way), None{}, none_due(now, parts, cells, f, open, way)) :
        {B.found(_, way, k, u => B.seek(rest, 1n+k, turn, late, parts, cells, f, off)) == None{} : Maybe<&2, B.Found>}
      none_seek(rest, 1n+k, turn, late, parts, cells, f, open)

# An empty bridge end does nothing.
def none_goes(+parts: +List<B.Part>, +t: B.Tick, +e: Nat, +near: +List<B.Way>, +open: B.Sides, +w: B.Work, +tk: M.Item, +buffer: +List<B.Parcel>, +count: Nat) ->
    {B.out_go(B.unload(parts, t, e, near, 0n, B.Offer{False{}, False{}, False{}, open, None{}}, w), 0n, 0n, 0n, tk, 0n, buffer, count, w) == B.Moved{B.Stock{0n, 0n, 0n, tk, 0n, buffer, count, False{}}, w} : B.Moved}:
  +off = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
  +cells = B.cells_of(w)
  +f = B.plain(e)
  %Equal.sym(Maybe<&2, B.Found>, B.seek(near, 0n, 0n, True{}, parts, cells, f, off), None{}, none_seek(near, 0n, 0n, True{}, parts, cells, f, open)) :
    {B.out_go(B.emit(B.or_early(_, near, 0n, parts, cells, f, off), parts, t, f, w), 0n, 0n, 0n, tk, 0n, buffer, count, w) == B.Moved{B.Stock{0n, 0n, 0n, tk, 0n, buffer, count, False{}}, w} : B.Moved}
  %Equal.sym(Maybe<&2, B.Found>, B.seek(near, 0n, 0n, False{}, parts, cells, f, off), None{}, none_seek(near, 0n, 0n, False{}, parts, cells, f, open)) :
    {B.out_go(B.emit(_, parts, t, f, w), 0n, 0n, 0n, tk, 0n, buffer, count, w) == B.Moved{B.Stock{0n, 0n, 0n, tk, 0n, buffer, count, False{}}, w} : B.Moved}
  {==}

# ---- One update ----

# Every block but e hands on only what is marked.
def sends_but(ps: +List<B.Part>, ks: +List<H.Mark>, +i: Nat, +e: Nat, +parts: +List<B.Part>, +ms: +List<H.Mark>) -> Bool:
  match ps ks:
    case Nil{} Nil{}:
      True{}
    case Con{p, r} Con{+m, s}:
      (Nat.is_eq(i, e) || H.sends(parts, ms, i, p, m)) && sends_but(r, s, 1n+i, e, parts, ms)
    case _ _:
      False{}

def or_no(a: Bool, -b: Bool, +f: {a == False{} : Bool}, e: M.Yes(a || b)) -> M.Yes(b):
  match a:
    case True{}:
      Empty.absurd(M.Yes(b), M.clash(Equal.sym(Bool, True{}, False{}, f)))
    case False{}:
      e

def send_but(ps: +List<B.Part>, ks: +List<H.Mark>, i: Nat, +j: Nat, +e: Nat, +parts: +List<B.Part>, +ms: +List<H.Mark>, +ne: {Nat.is_eq(Nat.add(i, j), e) == False{} : Bool}, +h: M.Yes(sends_but(ps, ks, j, e, parts, ms))) ->
    M.Yes(H.send1(List.get(&2, B.Part, ps, i), List.get(&2, H.Mark, ks, i), Nat.add(i, j), parts, ms)):
  match ps ks i:
    case Nil{} Nil{} i:
      {==}
    case Con{+p, +r} Con{+m, +s} 0n:
      or_no(Nat.is_eq(j, e), H.sends(parts, ms, j, p, m), ne, M.left(Nat.is_eq(j, e) || H.sends(parts, ms, j, p, m), sends_but(r, s, 1n+j, e, parts, ms), h))
    case Con{+p, +r} Con{+m, +s} 1n++n:
      %A.add_succ(n, j) : M.Yes(H.send1(List.get(&2, B.Part, r, n), List.get(&2, H.Mark, s, n), _, parts, ms))
      send_but(r, s, n, 1n+j, e, parts, ms,
        (%Equal.sym(Nat, Nat.add(n, 1n+j), 1n+Nat.add(n, j), A.add_succ(n, j)) : {Nat.is_eq(_, e) == False{} : Bool}
        ne), M.right(Nat.is_eq(j, e) || H.sends(parts, ms, j, p, m), sends_but(r, s, 1n+j, e, parts, ms), h))
    case Nil{} Con{m, s} i:
      Empty.absurd(M.Yes(H.send1(None{}, List.get(&2, H.Mark, Con{m, s}, i), Nat.add(i, j), parts, ms)), M.clash(h))
    case Con{p, r} Nil{} i:
      Empty.absurd(M.Yes(H.send1(List.get(&2, B.Part, Con{p, r}, i), None{}, Nat.add(i, j), parts, ms)), M.clash(h))

# Handover's visit_ok asks this of every block; only the one updated matters.
VISIT
# What stands in the cell of block i weighs what the marks say.
def weighs(+parts: +List<B.Part>, +ms: +List<H.Mark>, +w: B.Work, +i: Nat, +p: B.Part, +m: H.Mark, +c: B.Cell, +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>},
  +em: {List.get(&2, H.Mark, ms, i) == Some{m} : Maybe<&2, H.Mark>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}) -> {H.mass_at(parts, ms, B.cells_of(w), i) == H.mass(p, m, c) : Nat}:
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : {H.old_mass(_, List.get(&2, H.Mark, ms, i), List.get(&2, B.Cell, B.cells_of(w), i)) == H.mass(p, m, c) : Nat}
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, ms, i), Some{m}, em) : {H.old_mass(Some{p}, _, List.get(&2, B.Cell, B.cells_of(w), i)) == H.mass(p, m, c) : Nat}
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), i), Some{c}, ec) : {H.old_mass(Some{p}, Some{m}, _) == H.mass(p, m, c) : Nat}
  {==}

def holds_at(+parts: +List<B.Part>, +ms: +List<H.Mark>, +w: B.Work, +i: Nat, +p: B.Part, +m: H.Mark, +c: B.Cell, +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>},
  +em: {List.get(&2, H.Mark, ms, i) == Some{m} : Maybe<&2, H.Mark>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +hw: M.Yes(H.sane(parts, ms, w))) -> M.Yes(H.hold(parts, ms, i, p, m, c)):
  %ec : M.Yes(H.fits(Some{p}, Some{m}, _, i, parts, ms))
  %em : M.Yes(H.fits(Some{p}, _, List.get(&2, B.Cell, B.cells_of(w), i), i, parts, ms))
  %ep : M.Yes(H.fits(_, List.get(&2, H.Mark, ms, i), List.get(&2, B.Cell, B.cells_of(w), i), i, parts, ms))
  H.fine_in(parts, ms, w, i, hw)

# An unmarked belt is empty.
def quiet_load(l: M.Load, +q: H.Kinds, +h: M.Yes(H.load_ok(q, l)), +n: M.Yes(quiet(q))) -> {l == M.Empty{} : M.Load}:
  match l:
    case M.Empty{}:
      {==}
    case M.One{+a, +p}:
      Empty.absurd({M.One{a, p} == M.Empty{} : M.Load}, quiet_no(a, q, h, n))
    case M.Two{+a, +p, +b, +r}:
      Empty.absurd({M.Two{a, p, b, r} == M.Empty{} : M.Load}, quiet_no(a, q, M.left(H.allow(q, a), H.allow(q, b), h), n))
    case M.Three{+a, +p, +b, +r, +c, +s}:
      Empty.absurd({M.Three{a, p, b, r, c, s} == M.Empty{} : M.Load}, quiet_no(a, q, M.left(H.allow(q, a), H.allow(q, b) && H.allow(q, c), h), n))

def not_and(b: Bool, a: M.Yes(b), n: M.Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      M.clash(n)
    case False{}:
      M.clash(a)

def quiet_no(a: M.Item, +q: H.Kinds, +h: M.Yes(H.allow(q, a)), +n: M.Yes(quiet(q))) -> Empty:
  match a:
    case M.Coal{}:
      not_and(H.allow(q, M.Coal{}), h, M.left(Bool.not(H.allow(q, M.Coal{})), Bool.not(H.allow(q, M.Sand{})) && Bool.not(H.allow(q, M.Silicon{})), n))
    case M.Sand{}:
      not_and(H.allow(q, M.Sand{}), h, M.left(Bool.not(H.allow(q, M.Sand{})), Bool.not(H.allow(q, M.Silicon{})), M.right(Bool.not(H.allow(q, M.Coal{})), Bool.not(H.allow(q, M.Sand{})) && Bool.not(H.allow(q, M.Silicon{})), n)))
    case M.Silicon{}:
      not_and(H.allow(q, M.Silicon{}), h, M.right(Bool.not(H.allow(q, M.Sand{})), Bool.not(H.allow(q, M.Silicon{})), M.right(Bool.not(H.allow(q, M.Coal{})), Bool.not(H.allow(q, M.Sand{})) && Bool.not(H.allow(q, M.Silicon{})), n)))

# No silicon where none is marked.
def no_silicon(s: Nat, +q: H.Kinds, +coal: Nat, +sand: Nat, +h: M.Yes(H.store_ok(q, coal, sand, s)), +n: {H.allow(q, M.Silicon{}) == False{} : Bool}) -> {s == 0n : Nat}:
  match s:
    case 0n:
      {==}
    case 1n++p:
      +a = H.imp(H.some(coal), H.allow(q, M.Coal{}))
      +b = H.imp(H.some(sand), H.allow(q, M.Sand{}))
      Empty.absurd({1n+p == 0n : Nat}, M.clash(Equal.trans(Bool, False{}, H.allow(q, M.Silicon{}), True{}, Equal.sym(Bool, H.allow(q, M.Silicon{}), False{}, n),
        M.right(b, H.allow(q, M.Silicon{}), M.right(a, b && H.allow(q, M.Silicon{}), h)))))

# What one update does while nothing went wrong.
def Good(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +w: B.Work, +i: Nat, +u: B.Work) -> Data:
  M.Both(H.Turn(parts, ms, w, H.due_at(parts, ms, i), u), M.Both(M.Yes(W.placed(False{}, W.Turn{}, e, u)), M.Yes(W.placed(False{}, W.Room{}, o, u))))

def Next(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +k: Nat, +speed: U32, +w: B.Work, +i: Nat, +u: B.Work) -> Data:
  (M.Yes(W.placed(False{}, W.Lead{k, speed}, o, u)) -> Empty) -> Good(parts, ms, e, o, w, i, u)
'''
S=S.replace('TRK',TRK)
# visit copy without `all`
import re
h=open('/home/user/mindustry-wiki/model/Handover.bend').read()
a=h.index('def visit_ok('); b=h.index('\n# What a whole pass over the blocks does.')
v=h[a:b].replace('visit_ok','visit_kept').replace(' +all: M.Yes(all_send(parts, ms, 0n, parts, ms)),','')
for n in ['Mark','sane','fits','send1','Turn','due_at','due_of','turn_none','old_mass','mass','mass_at','settle_ok','update_ok','no_yes']:
    v=re.sub(r'(?<![\w.])'+n+r'(?=[(<>,\s])',lambda m:'H.'+n,v)
S=S.replace('VISIT',v)
S=S[:S.index('# What one update does while')]
open('last2.bend','w').write(S)
