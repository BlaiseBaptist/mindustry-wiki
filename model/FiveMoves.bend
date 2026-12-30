import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as Ent
import ./FiveBoard.bend as P
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# Where the silicon of the print with five smelters goes: from A and the unloader
# 6 (X) onto the belt below j, from L and H onto the one above i, from R and E
# onto the belt right of the node. Written by explore/three/gen/moves5.py after FourMoves.bend.

type Src is Data:
  A{}
  R{}
  H{}
  L{}
  E{}
  X{}

def src_at(w: Src) -> Nat:
  match w:
    case A{}:
      0n
    case R{}:
      3n
    case H{}:
      5n
    case L{}:
      7n
    case E{}:
      9n
    case X{}:
      2n

def src_base(w: Src) -> +List<B.Way>:
  match w:
    case A{}:
      P.base_a()
    case R{}:
      P.base_r()
    case H{}:
      P.base_h()
    case L{}:
      P.base_l()
    case E{}:
      P.base_e()
    case X{}:
      P.base_six()

def src_lane(w: Src) -> F.Lane:
  match w:
    case A{}:
      F.Jay{}
    case R{}:
      F.Cee{}
    case H{}:
      F.Eye{}
    case L{}:
      F.Eye{}
    case E{}:
      F.Cee{}
    case X{}:
      F.Jay{}

# E stands beside its belt, the others behind theirs.
def src_side(w: Src) -> Bool:
  match w:
    case A{}:
      False{}
    case R{}:
      False{}
    case H{}:
      False{}
    case L{}:
      False{}
    case E{}:
      True{}
    case X{}:
      False{}

# An item is off the belt 1 + stay visits after it entered, if nothing is ahead.
def src_stay(w: Src) -> Nat:
  match w:
    case A{}:
      28n
    case R{}:
      28n
    case H{}:
      28n
    case L{}:
      28n
    case E{}:
      14n
    case X{}:
      28n

# The flips of the sorters j and i and the gate g.
type Trio is Data:
  Trio{j: B.Sides, i: B.Sides, g: B.Sides}

def t_j(g: Trio) -> B.Sides:
  match g:
    case Trio{j, i, g}:
      j

def t_i(g: Trio) -> B.Sides:
  match g:
    case Trio{j, i, g}:
      i

def t_g(g: Trio) -> B.Sides:
  match g:
    case Trio{j, i, g}:
      g

def flip(+g: Trio, +z: F.Z) -> F.Z:
  F.with_flips(t_j(g), t_i(g), t_g(g), z)

# ---- A fact about every door of a block ----

def every(~Good: Mo.Door -> Bool, es: +List<Mo.Door>) -> Bool:
  match es:
    case Nil{}:
      True{}
    case Con{e, r}:
      Good(e) && every(~Good, r)

def every_in(~Good: Mo.Door -> Bool, es: +List<Mo.Door>, +d: Mo.Door, i: Mo.In(d, es), +h: M.Yes(every(~Good, es))) -> M.Yes(Good(d)):
  match es:
    case Nil{}:
      Empty.absurd(M.Yes(Good(d)), i)
    case Con{+e, +r}:
      match i:
        case Inl{q}:
          %q : M.Yes(Good(_))
          M.left(Good(e), every(~Good, r), h)
        case Inr{j}:
          every_in(~Good, r, d, j, M.right(Good(e), every(~Good, r), h))

def around(~Good: Mo.Door -> Bool, +ps: +List<B.Part>, +i: Nat, +item: M.Item, ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{+w, r}:
      every(~Good, Mo.beyond(ps, B.plain(i), item, w)) && around(~Good, ps, i, item, r)

def around_near(~Good: Mo.Door -> Bool, +ps: +List<B.Part>, +i: Nat, +item: M.Item, ws: +List<B.Way>, +y: B.Way, n: Mo.Near(y, ws), +h: M.Yes(around(~Good, ps, i, item, ws))) ->
    M.Yes(every(~Good, Mo.beyond(ps, B.plain(i), item, y))):
  match ws:
    case Nil{}:
      Empty.absurd(M.Yes(every(~Good, Mo.beyond(ps, B.plain(i), item, y))), n)
    case Con{+w, +r}:
      match n:
        case Inl{q}:
          %q : M.Yes(every(~Good, Mo.beyond(ps, B.plain(i), item, _)))
          M.left(every(~Good, Mo.beyond(ps, B.plain(i), item, w)), around(~Good, ps, i, item, r), h)
        case Inr{j}:
          around_near(~Good, ps, i, item, r, y, j, M.right(every(~Good, Mo.beyond(ps, B.plain(i), item, w)), around(~Good, ps, i, item, r), h))

def out_ways(+l: B.Luck, +i: Nat, +ws: +List<B.Way>, +y: B.Way, n: Mo.Near(y, P.near(l, i, ws))) -> Mo.Near(y, ws):
  Lu.from_order(y, B.row_at(B.orders_of(l), i), ws, n)

def in_ways(+l: B.Luck, +i: Nat, +ws: +List<B.Way>, +y: B.Way, n: Mo.Near(y, ws)) -> Mo.Near(y, P.near(l, i, ws)):
  Lu.in_order(y, B.row_at(B.orders_of(l), i), ws, n)

# ---- A block that takes nothing: the end of a link, for any other source ----

def yes_room(b: Bool, +c: B.Cell, h: {B.taken(B.guard(b, c)) == True{} : Bool}) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, A.false_true(h))

def no_room(b: Bool, +c: B.Cell, h: {B.taken(B.guard(b, c)) == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))

def and_right(a: Bool, +b: Bool, h: {a && b == True{} : Bool}) -> {b == True{} : Bool}:
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd({b == True{} : Bool}, A.false_true(h))

def shut_link(k: Bool, +n: M.Yes(Bool.not(k)), h: {k || False{} == True{} : Bool}) -> Empty:
  match k:
    case True{}:
      A.false_true(n)
    case False{}:
      A.false_true(h)

def span_shut(+u: Bool, +k: Bool, +c: B.Cell, +n: M.Yes(Bool.not(k)), h: {B.taken(B.guard(u && (k || False{}), c)) == True{} : Bool}) -> Empty:
  +a = {and_right(u, k || False{}, yes_room(u && (k || False{}), c, h)) : {k || False{} == True{} : Bool}}
  shut_link(k, n, a)

def closed(to: Maybe<&2, B.Way>, f: B.From) -> Bool:
  match to:
    case None{}:
      Bool.not(B.link_of(f))
    case Some{w}:
      False{}

def span_door(to: Maybe<&2, B.Way>, +ph: Bool, +pw: Bool, +op: B.Sides, +nr: +List<B.Way>, c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  +ok: M.Yes(closed(to, f)), h: {B.taken(B.take(Some{B.Span{ph, pw, to, op, nr}}, c, dir, f, item, False{})) == True{} : Bool}) -> Empty:
  match to c:
    case None{} Some{B.Stock{+a, +b, +s, +tk, +tn, +bf, +ct, +hd}}:
      span_shut(Nat.is_lt(Nat.add(a, Nat.add(b, s)), 10n), B.link_of(f), B.stock_add(item, a, b, s, tk, tn, bf, ct, hd), ok, h)
    case None{} None{}:
      A.false_true(h)
    case None{} Some{B.Belt{y0, y1, y2}}:
      A.false_true(h)
    case None{} Some{B.Smelt{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case None{} Some{B.Held{y0, y1, y2, y3, y4, y5, y6}}:
      A.false_true(h)
    case None{} Some{B.Lanes{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case None{} Some{B.Flips{y0, y1, y2, y3}}:
      A.false_true(h)
    case None{} Some{B.Lift{y0, y1, y2}}:
      A.false_true(h)
    case None{} Some{B.Tray{y0, y1, y2, y3, y4, y5}}:
      A.false_true(h)
    case None{} Some{B.Still{}}:
      A.false_true(h)
    case Some{w} c:
      A.false_true(ok)

# ---- Nobody takes it ----

def or_no_l(a: Bool, -b: Bool, h: {a || b == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))
    case False{}:
      {==}

def or_no_r(a: Bool, +b: Bool, h: {a || b == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.true_false(h))
    case False{}:
      h

def no_in(es: +List<Mo.Door>, +cells: +List<B.Cell>, +item: M.Item, n: Nat, +h: {Mo.any(es, cells, item) == False{} : Bool}) -> {Mo.any(List.drop(&2, Mo.Door, es, n), cells, item) == False{} : Bool}:
  match es n:
    case es 0n:
      h
    case Nil{} 1n+k:
      h
    case Con{+e, +r} 1n+k:
      no_in(r, cells, item, k, or_no_r(Mo.takes(cells, item, e), Mo.any(r, cells, item), h))

def not_way(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +i: Nat, +item: M.Item, +to: Nat, +dir: Game.Rot, +h: {Mo.would(P.parts(t, l), F.cells(b, z), B.plain(i), item, B.Way{to, dir}) == False{} : Bool}) ->
    {Mo.any(Mo.beyond(P.parts(t, l), B.plain(i), item, B.Way{to, dir}), F.cells(b, z), item) == False{} : Bool}:
  %Mo.accepts_is(3n, List.get(&2, B.Part, P.parts(t, l), to), List.get(&2, B.Cell, F.cells(b, z), to), P.parts(t, l), F.cells(b, z), Some{to}, dir, B.plain(i), item,
      F.valves(t, l, b, z), Mo.sound_get(P.parts(t, l), F.cells(b, z), to, F.valves(t, l, b, z)), {==}) : {_ == False{} : Bool}
  h

# ---- Any landing, with the flips named ----

def Landed(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +item: M.Item, +es: +List<Mo.Door>, +v: B.Work) -> Type:
  &g:Trio -> &d:Mo.Door -> (Mo.In(d, es) & ({Mo.takes(F.cells(b, z), item, d) == True{} : Bool} &
    {v == Mo.land(d, item, k, F.work_at(b, flip(g, z), todo)) : B.Work}))

def landed_at(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +item: M.Item, +es: +List<Mo.Door>, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  i: Mo.In(d, es), tk: {Mo.takes(F.cells(b, z), item, d) == True{} : Bool}, +end: {v == Mo.land(d, item, k, Mo.recell(F.work_at(b, z, todo), ds)) : B.Work}, x: F.Turned(b, z, ds)) ->
    Landed(t, l, b, z, todo, k, item, es, v):
  (+g1, y) = x
  (+g2, y1) = y
  (+g3, +e) = y1
  (Trio{g1, g2, g3}, (d, (i, (tk,
    (%e : {v == Mo.land(d, item, k, Mo.recell(F.work_at(b, z, todo), _)) : B.Work}
     end)))))

def landed(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +item: M.Item, +es: +List<Mo.Door>, +v: B.Work,
  x: Mo.Landing(P.parts(t, l), k, item, es, F.work_at(b, z, todo), v)) -> Landed(t, l, b, z, todo, k, item, es, v):
  (+ds, x1) = x
  (+d, x2) = x1
  (fl, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  landed_at(t, l, b, z, todo, k, item, es, v, ds, d, i, tk, end, F.turned(t, l, b, z, ds, fl))

# ---- Silicon onto a belt ----

def alike(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} True{}:
      True{}
    case False{} False{}:
      True{}
    case _ _:
      False{}

def exit_ok(e: M.Exit, +side: Bool) -> Bool:
  match e:
    case M.Into{k, s}:
      alike(s, side)
    case o:
      False{}

def lane_no(w: Src) -> Nat:
  F.lane_at(src_lane(w))

def shut_way(e: M.Exit) -> Bool:
  match e:
    case M.Wall{}:
      True{}
    case o:
      False{}

def track_ok(there: Bool, +armored: Bool, +e: M.Exit, +side: Bool) -> Bool:
  match there:
    case True{}:
      Bool.not(armored) && exit_ok(e, side)
    case False{}:
      shut_way(e)

def silicon_part(p: B.Part, +w: Src, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From) -> Bool:
  match p:
    case B.Oven{a, b, c, d}:
      True{}
    case B.Span{a, b, c, d, e}:
      closed(c, f)
    case B.Fixed{}:
      True{}
    case B.Track{a, armored, rot, d, e}:
      track_ok(B.is_place(to, lane_no(w)), armored, M.meet(0n, dir, rot), src_side(w))
    case B.Lifter{a, b, c}:
      True{}
    case o:
      False{}

def silicon_ok(+w: Src, e: Mo.Door) -> Bool:
  match e:
    case Mo.Door{to, dir, f, None{}}:
      False{}
    case Mo.Door{+to, +dir, +f, Some{p}}:
      silicon_part(p, w, to, dir, f)

# A belt with one more item, behind the others.
def fuller(+w: Src, +s: F.Strip, +next: M.Load) -> F.Strip:
  F.Strip{next, F.s_low(s), 0n, Ent.added(F.s_due(s), 12n, src_stay(w))}

def wakes(+s: F.Strip) -> Bool:
  Nat.is_eq(F.s_nap(s), 60n)

def Pushed(+w: Src, +s: F.Strip, +next: M.Load) -> Data:
  M.Both({M.push(F.s_load(s), M.Silicon{}, M.entry(src_side(w))) == Some{next} : Maybe<&2, M.Load>}, {M.open(F.s_low(s), src_side(w)) == True{} : Bool})

def my_lane(+w: Src, +z: F.Z) -> F.Strip:
  F.lane(src_lane(w), z)

def SiliconIn(+w: Src, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +v: B.Work) -> Type:
  &next:M.Load -> &g:Trio -> (Pushed(w, my_lane(w, z), next) &
    {v == F.work_at(b, F.set_lane(src_lane(w), fuller(w, my_lane(w, z), next), flip(g, z)), M.wake(wakes(my_lane(w, z)), lane_no(w), todo)) : B.Work})

def Taken(+got: Maybe<&2, B.Cell>, +load: M.Load, +side: Bool, +low: U32) -> Data:
  Sigma<&2, &2, M.Load, +next => M.Both(M.Both({M.push(load, M.Silicon{}, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}, {M.open(low, side) == True{} : Bool}), {got == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>

def pushed(got: Maybe<&2, M.Load>, +low: U32, +h: {B.taken(B.belted(got, low)) == True{} : Bool}) ->
    Sigma<&2, &2, M.Load, +next => M.Both({got == Some{next} : Maybe<&2, M.Load>}, {B.belted(got, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>:
  match got:
    case None{}:
      Empty.absurd(Sigma<&2, &2, M.Load, +next => M.Both({None{} == Some{next} : Maybe<&2, M.Load>}, {B.belted(None{}, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>, A.false_true(h))
    case Some{+next}:
      (next, ({==}, {==}))

def with_open(+got: Maybe<&2, B.Cell>, +load: M.Load, +side: Bool, +low: U32, +o: {M.open(low, side) == True{} : Bool},
  x: Sigma<&2, &2, M.Load, +next => M.Both({M.push(load, M.Silicon{}, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}, {got == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>) -> Taken(got, load, side, low):
  (+next, y) = x
  (a, b) = y
  (next, ((a, o), b))

def belt_got(free: Bool, +load: M.Load, +side: Bool, +low: U32, +f: {M.open(low, side) && True{} == free : Bool}, +h: {B.taken(B.belt_in(free, load, M.Silicon{}, M.entry(side), low)) == True{} : Bool}) ->
    Taken(B.belt_in(free, load, M.Silicon{}, M.entry(side), low), load, side, low):
  match free:
    case False{}:
      Empty.absurd(Taken(None{}, load, side, low), A.false_true(h))
    case True{}:
      with_open(B.belt_in(True{}, load, M.Silicon{}, M.entry(side), low), load, side, low, M.left(M.open(low, side), True{}, f), pushed(M.push(load, M.Silicon{}, M.entry(side)), low, h))

def track_got(e: M.Exit, armored: Bool, side: Bool, +belt: Bool, +load: M.Load, +low: U32, +ok: M.Yes(Bool.not(armored) && exit_ok(e, side)),
  +h: {B.taken(B.belt_take(e, armored, belt, load, M.Silicon{}, low)) == True{} : Bool}) -> Taken(B.belt_take(e, armored, belt, load, M.Silicon{}, low), load, side, low):
  match e armored side:
    case M.Into{k, True{}} False{} True{}:
      belt_got(M.open(low, True{}) && True{}, load, True{}, low, {==}, h)
    case M.Into{k, False{}} False{} False{}:
      belt_got(M.open(low, False{}) && True{}, load, False{}, low, {==}, h)
    case M.Wall{} True{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Wall{}, True{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Wall{} True{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Wall{}, True{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Wall{} False{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Wall{}, False{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Wall{} False{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Wall{}, False{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Sink{} True{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Sink{}, True{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Sink{} True{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Sink{}, True{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Sink{} False{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Sink{}, False{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Sink{} False{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Sink{}, False{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Into{+k, True{}} True{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, True{}}, True{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Into{+k, True{}} True{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, True{}}, True{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Into{+k, True{}} False{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, True{}}, False{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Into{+k, False{}} True{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, False{}}, True{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Into{+k, False{}} True{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, False{}}, True{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Into{+k, False{}} False{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, False{}}, False{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))

def place_is(to: Maybe<&2, Nat>, +k: Nat, +h: M.Yes(B.is_place(to, k))) -> {to == Some{k} : Maybe<&2, Nat>}:
  match to:
    case None{}:
      Empty.absurd({None{} == Some{k} : Maybe<&2, Nat>}, A.false_true(h))
    case Some{+x}:
      Equal.cong(Nat, Maybe<&2, Nat>, j => Some{j}, x, k, M.nat_sound(x, k, h))

def track_put(w: Src, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g: Trio,
  x: Taken(B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(my_lane(w, z)), M.Silicon{}, F.s_low(my_lane(w, z))), F.s_load(my_lane(w, z)), src_side(w), F.s_low(my_lane(w, z)))) ->
    SiliconIn(w, b, z, todo, Mo.land(Mo.Door{Some{lane_no(w)}, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))):
  match w:
    case A{}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(F.z_j(z)), M.Silicon{}, F.s_low(F.z_j(z))), Some{B.Belt{next, F.s_low(F.z_j(z)), 0n}}, es) :
           {B.stored(_, Nat.is_eq(F.s_nap(F.z_j(z)), 60n), Some{15n}, F.work_at(b, flip(g, z), todo)) ==
             F.work_at(b, F.set_lane(src_lane(A{}), fuller(A{}, F.z_j(z), next), flip(g, z)), M.wake(wakes(F.z_j(z)), 15n, todo)) : B.Work}
         {==}))))
    case R{}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(F.z_c(z)), M.Silicon{}, F.s_low(F.z_c(z))), Some{B.Belt{next, F.s_low(F.z_c(z)), 0n}}, es) :
           {B.stored(_, Nat.is_eq(F.s_nap(F.z_c(z)), 60n), Some{6n}, F.work_at(b, flip(g, z), todo)) ==
             F.work_at(b, F.set_lane(src_lane(R{}), fuller(R{}, F.z_c(z), next), flip(g, z)), M.wake(wakes(F.z_c(z)), 6n, todo)) : B.Work}
         {==}))))
    case H{}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(F.z_i(z)), M.Silicon{}, F.s_low(F.z_i(z))), Some{B.Belt{next, F.s_low(F.z_i(z)), 0n}}, es) :
           {B.stored(_, Nat.is_eq(F.s_nap(F.z_i(z)), 60n), Some{16n}, F.work_at(b, flip(g, z), todo)) ==
             F.work_at(b, F.set_lane(src_lane(H{}), fuller(H{}, F.z_i(z), next), flip(g, z)), M.wake(wakes(F.z_i(z)), 16n, todo)) : B.Work}
         {==}))))
    case L{}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(F.z_i(z)), M.Silicon{}, F.s_low(F.z_i(z))), Some{B.Belt{next, F.s_low(F.z_i(z)), 0n}}, es) :
           {B.stored(_, Nat.is_eq(F.s_nap(F.z_i(z)), 60n), Some{16n}, F.work_at(b, flip(g, z), todo)) ==
             F.work_at(b, F.set_lane(src_lane(L{}), fuller(L{}, F.z_i(z), next), flip(g, z)), M.wake(wakes(F.z_i(z)), 16n, todo)) : B.Work}
         {==}))))
    case E{}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(F.z_c(z)), M.Silicon{}, F.s_low(F.z_c(z))), Some{B.Belt{next, F.s_low(F.z_c(z)), 0n}}, es) :
           {B.stored(_, Nat.is_eq(F.s_nap(F.z_c(z)), 60n), Some{6n}, F.work_at(b, flip(g, z), todo)) ==
             F.work_at(b, F.set_lane(src_lane(E{}), fuller(E{}, F.z_c(z), next), flip(g, z)), M.wake(wakes(F.z_c(z)), 6n, todo)) : B.Work}
         {==}))))
    case X{}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(F.z_j(z)), M.Silicon{}, F.s_low(F.z_j(z))), Some{B.Belt{next, F.s_low(F.z_j(z)), 0n}}, es) :
           {B.stored(_, Nat.is_eq(F.s_nap(F.z_j(z)), 60n), Some{15n}, F.work_at(b, flip(g, z), todo)) ==
             F.work_at(b, F.set_lane(src_lane(X{}), fuller(X{}, F.z_j(z), next), flip(g, z)), M.wake(wakes(F.z_j(z)), 15n, todo)) : B.Work}
         {==}))))

def track_there(w: Src, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z,
  +ok: M.Yes(Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), src_side(w))),
  +h: {Mo.takes(F.cells(b, z), M.Silicon{}, Mo.Door{Some{lane_no(w)}, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}) == True{} : Bool}) ->
    Taken(B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(my_lane(w, z)), M.Silicon{}, F.s_low(my_lane(w, z))), F.s_load(my_lane(w, z)), src_side(w), F.s_low(my_lane(w, z))):
  match w:
    case A{}:
      track_got(M.meet(0n, dir, rot), ar, src_side(A{}), B.belt_of(f), F.s_load(F.z_j(z)), F.s_low(F.z_j(z)), ok, h)
    case R{}:
      track_got(M.meet(0n, dir, rot), ar, src_side(R{}), B.belt_of(f), F.s_load(F.z_c(z)), F.s_low(F.z_c(z)), ok, h)
    case H{}:
      track_got(M.meet(0n, dir, rot), ar, src_side(H{}), B.belt_of(f), F.s_load(F.z_i(z)), F.s_low(F.z_i(z)), ok, h)
    case L{}:
      track_got(M.meet(0n, dir, rot), ar, src_side(L{}), B.belt_of(f), F.s_load(F.z_i(z)), F.s_low(F.z_i(z)), ok, h)
    case E{}:
      track_got(M.meet(0n, dir, rot), ar, src_side(E{}), B.belt_of(f), F.s_load(F.z_c(z)), F.s_low(F.z_c(z)), ok, h)
    case X{}:
      track_got(M.meet(0n, dir, rot), ar, src_side(X{}), B.belt_of(f), F.s_load(F.z_j(z)), F.s_low(F.z_j(z)), ok, h)

def track_in(+w: Src, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g: Trio,
  +ok: M.Yes(B.is_place(to, lane_no(w)) && (Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), src_side(w)))),
  +h: {Mo.takes(F.cells(b, z), M.Silicon{}, Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}) == True{} : Bool}) ->
    SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))):
  +e = {place_is(to, lane_no(w), M.left(B.is_place(to, lane_no(w)), Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), src_side(w)), ok)) : {to == Some{lane_no(w)} : Maybe<&2, Nat>}}
  %Equal.sym(Maybe<&2, Nat>, to, Some{lane_no(w)}, e) : SiliconIn(w, b, z, todo, Mo.land(Mo.Door{_, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo)))
  track_put(w, sp, ar, rot, fr, al, dir, f, b, z, todo, k, g,
    track_there(w, sp, ar, rot, fr, al, dir, f, b, z, M.right(B.is_place(to, lane_no(w)), Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), src_side(w)), ok),
      (%e : {Mo.takes(F.cells(b, z), M.Silicon{}, Mo.Door{_, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}) == True{} : Bool}
        h)))

def oven_shut(c: Maybe<&2, B.Cell>, +on: Bool, +g: U32, +u: U32, +nr: +List<B.Way>, +dir: Game.Rot, +f: B.From, h: {B.taken(B.take(Some{B.Oven{on, g, u, nr}}, c, dir, f, M.Silicon{}, False{})) == True{} : Bool}) -> Empty:
  match c:
    case None{}:
      A.false_true(h)
    case Some{B.Belt{y0, y1, y2}}:
      A.false_true(h)
    case Some{B.Smelt{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case Some{B.Held{y0, y1, y2, y3, y4, y5, y6}}:
      A.false_true(h)
    case Some{B.Lanes{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case Some{B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}}:
      A.false_true(h)
    case Some{B.Flips{y0, y1, y2, y3}}:
      A.false_true(h)
    case Some{B.Lift{y0, y1, y2}}:
      A.false_true(h)
    case Some{B.Tray{y0, y1, y2, y3, y4, y5}}:
      A.false_true(h)
    case Some{B.Still{}}:
      A.false_true(h)

def wall_no(e: M.Exit, +ar: Bool, +belt: Bool, +load: M.Load, +low: U32, +ok: M.Yes(shut_way(e)), +h: {B.taken(B.belt_take(e, ar, belt, load, M.Silicon{}, low)) == True{} : Bool}) -> Empty:
  match e:
    case M.Wall{}:
      A.false_true(h)
    case M.Sink{}:
      A.false_true(ok)
    case M.Into{k, s}:
      A.false_true(ok)

def cell_no(c: Maybe<&2, B.Cell>, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +dir: Game.Rot, +f: B.From, +ok: M.Yes(shut_way(M.meet(0n, dir, rot))),
  +h: {B.taken(B.take(Some{B.Track{sp, ar, rot, fr, al}}, c, dir, f, M.Silicon{}, False{})) == True{} : Bool}) -> Empty:
  match c:
    case Some{B.Belt{+load, +low, +nap}}:
      wall_no(M.meet(0n, dir, rot), ar, B.belt_of(f), load, low, ok, h)
    case None{}:
      A.false_true(h)
    case Some{B.Smelt{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case Some{B.Held{y0, y1, y2, y3, y4, y5, y6}}:
      A.false_true(h)
    case Some{B.Lanes{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case Some{B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}}:
      A.false_true(h)
    case Some{B.Flips{y0, y1, y2, y3}}:
      A.false_true(h)
    case Some{B.Lift{y0, y1, y2}}:
      A.false_true(h)
    case Some{B.Tray{y0, y1, y2, y3, y4, y5}}:
      A.false_true(h)
    case Some{B.Still{}}:
      A.false_true(h)

def lifter_no(c: Maybe<&2, B.Cell>, +a: Maybe<&2, M.Item>, +u: U32, +fu: U32, +dir: Game.Rot, +f: B.From, h: {B.taken(B.take(Some{B.Lifter{a, u, fu}}, c, dir, f, M.Silicon{}, False{})) == True{} : Bool}) -> Empty:
  match c:
    case None{}:
      A.false_true(h)
    case Some{B.Belt{y0, y1, y2}}:
      A.false_true(h)
    case Some{B.Smelt{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case Some{B.Held{y0, y1, y2, y3, y4, y5, y6}}:
      A.false_true(h)
    case Some{B.Lanes{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case Some{B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}}:
      A.false_true(h)
    case Some{B.Flips{y0, y1, y2, y3}}:
      A.false_true(h)
    case Some{B.Lift{y0, y1, y2}}:
      A.false_true(h)
    case Some{B.Tray{y0, y1, y2, y3, y4, y5}}:
      A.false_true(h)
    case Some{B.Still{}}:
      A.false_true(h)

def track_any(there: Bool, +w: Src, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g: Trio,
  +p: {B.is_place(to, lane_no(w)) == there : Bool}, +ok: M.Yes(track_ok(there, ar, M.meet(0n, dir, rot), src_side(w))),
  +h: {Mo.takes(F.cells(b, z), M.Silicon{}, Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}) == True{} : Bool}) ->
    SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))):
  match there:
    case True{}:
      track_in(w, sp, ar, rot, fr, al, to, dir, f, b, z, todo, k, g, M.joined(B.is_place(to, lane_no(w)), Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), src_side(w)), p, ok), h)
    case False{}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))),
        cell_no(B.cell_at(F.cells(b, z), to), sp, ar, rot, fr, al, dir, f, ok, h))

def silicon_door(+w: Src, d: Mo.Door, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g: Trio, +ok: M.Yes(silicon_ok(w, d)),
  +h: {Mo.takes(F.cells(b, z), M.Silicon{}, d) == True{} : Bool}) -> SiliconIn(w, b, z, todo, Mo.land(d, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))):
  match d:
    case Mo.Door{+to, +dir, +f, None{}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, None{}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Track{+y0, +y1, +y2, +y3, +y4}}}:
      track_any(B.is_place(to, lane_no(w)), w, y0, y1, y2, y3, y4, to, dir, f, b, z, todo, k, g, {==}, ok, h)
    case Mo.Door{+to, +dir, +f, Some{B.Oven{+y0, +y1, +y2, +y3}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Oven{y0, y1, y2, y3}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))), oven_shut(B.cell_at(F.cells(b, z), to), y0, y1, y2, y3, dir, f, h))
    case Mo.Door{+to, +dir, +f, Some{B.Hub{+y0}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Hub{y0}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Cross{+y0}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Cross{y0}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Span{+y0, +y1, +y2, +y3, +y4}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Span{y0, y1, y2, y3, y4}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))), span_door(y2, y0, y1, y3, y4, B.cell_at(F.cells(b, z), to), dir, f, M.Silicon{}, ok, h))
    case Mo.Door{+to, +dir, +f, Some{B.Gate{+y0, +y1, +y2}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Gate{y0, y1, y2}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Lifter{+y0, +y1, +y2}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Lifter{y0, y1, y2}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))), lifter_no(B.cell_at(F.cells(b, z), to), y0, y1, y2, dir, f, h))
    case Mo.Door{+to, +dir, +f, Some{B.Stack{+y0, +y1, +y2}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Stack{y0, y1, y2}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Sink{}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Sink{}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Fixed{}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Fixed{}}}, M.Silicon{}, k, F.work_at(b, flip(g, z), todo))), A.false_true(h))

def silicon_at(+w: Src, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +v: B.Work, +g: Trio, +d: Mo.Door, +ok: M.Yes(silicon_ok(w, d)),
  +tk: {Mo.takes(F.cells(b, z), M.Silicon{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Silicon{}, k, F.work_at(b, flip(g, z), todo)) : B.Work}) -> SiliconIn(w, b, z, todo, v):
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, k, F.work_at(b, flip(g, z), todo)), end) : SiliconIn(w, b, z, todo, _)
  silicon_door(w, d, b, z, todo, k, g, ok, tk)

law silicon_lands:
  for w: Src
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  for +y: B.Way
  for +v: B.Work
  for n: Mo.Near(y, P.near(l, src_at(w), src_base(w)))
  for x: Mo.Landing(P.parts(t, l), k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(src_at(w)), M.Silicon{}, y), F.work_at(b, z, todo), v)
  SiliconIn(w, b, z, todo, v)

def lands_a(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, P.near(l, 0n, P.base_a())),
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(0n), M.Silicon{}, y), v)) -> SiliconIn(A{}, b, z, todo, v):
  (+g, x1) = x
  (+d, x3) = x1
  (i, x4) = x3
  (tk, end) = x4
  silicon_at(A{}, b, z, todo, k, v, g, d,
    every_in(~(e => silicon_ok(A{}, e)), Mo.beyond(P.parts(t, l), B.plain(0n), M.Silicon{}, y), d, i,
      around_near(~(e => silicon_ok(A{}, e)), P.parts(t, l), 0n, M.Silicon{}, P.base_a(), y, out_ways(l, 0n, P.base_a(), y, n), {==})), tk, end)

def lands_r(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, P.near(l, 3n, P.base_r())),
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(3n), M.Silicon{}, y), v)) -> SiliconIn(R{}, b, z, todo, v):
  (+g, x1) = x
  (+d, x3) = x1
  (i, x4) = x3
  (tk, end) = x4
  silicon_at(R{}, b, z, todo, k, v, g, d,
    every_in(~(e => silicon_ok(R{}, e)), Mo.beyond(P.parts(t, l), B.plain(3n), M.Silicon{}, y), d, i,
      around_near(~(e => silicon_ok(R{}, e)), P.parts(t, l), 3n, M.Silicon{}, P.base_r(), y, out_ways(l, 3n, P.base_r(), y, n), {==})), tk, end)

def lands_h(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, P.near(l, 5n, P.base_h())),
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(5n), M.Silicon{}, y), v)) -> SiliconIn(H{}, b, z, todo, v):
  (+g, x1) = x
  (+d, x3) = x1
  (i, x4) = x3
  (tk, end) = x4
  silicon_at(H{}, b, z, todo, k, v, g, d,
    every_in(~(e => silicon_ok(H{}, e)), Mo.beyond(P.parts(t, l), B.plain(5n), M.Silicon{}, y), d, i,
      around_near(~(e => silicon_ok(H{}, e)), P.parts(t, l), 5n, M.Silicon{}, P.base_h(), y, out_ways(l, 5n, P.base_h(), y, n), {==})), tk, end)

def lands_l(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, P.near(l, 7n, P.base_l())),
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(7n), M.Silicon{}, y), v)) -> SiliconIn(L{}, b, z, todo, v):
  (+g, x1) = x
  (+d, x3) = x1
  (i, x4) = x3
  (tk, end) = x4
  silicon_at(L{}, b, z, todo, k, v, g, d,
    every_in(~(e => silicon_ok(L{}, e)), Mo.beyond(P.parts(t, l), B.plain(7n), M.Silicon{}, y), d, i,
      around_near(~(e => silicon_ok(L{}, e)), P.parts(t, l), 7n, M.Silicon{}, P.base_l(), y, out_ways(l, 7n, P.base_l(), y, n), {==})), tk, end)

def lands_e(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, P.near(l, 9n, P.base_e())),
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(9n), M.Silicon{}, y), v)) -> SiliconIn(E{}, b, z, todo, v):
  (+g, x1) = x
  (+d, x3) = x1
  (i, x4) = x3
  (tk, end) = x4
  silicon_at(E{}, b, z, todo, k, v, g, d,
    every_in(~(e => silicon_ok(E{}, e)), Mo.beyond(P.parts(t, l), B.plain(9n), M.Silicon{}, y), d, i,
      around_near(~(e => silicon_ok(E{}, e)), P.parts(t, l), 9n, M.Silicon{}, P.base_e(), y, out_ways(l, 9n, P.base_e(), y, n), {==})), tk, end)

def lands_x(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, P.near(l, 2n, P.base_six())),
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(2n), M.Silicon{}, y), v)) -> SiliconIn(X{}, b, z, todo, v):
  (+g, x1) = x
  (+d, x3) = x1
  (i, x4) = x3
  (tk, end) = x4
  silicon_at(X{}, b, z, todo, k, v, g, d,
    every_in(~(e => silicon_ok(X{}, e)), Mo.beyond(P.parts(t, l), B.plain(2n), M.Silicon{}, y), d, i,
      around_near(~(e => silicon_ok(X{}, e)), P.parts(t, l), 2n, M.Silicon{}, P.base_six(), y, out_ways(l, 2n, P.base_six(), y, n), {==})), tk, end)

def silicon_lands(w, t, l, b, z, todo, k, y, v, n, x):
  match w:
    case A{}:
      lands_a(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(0n), M.Silicon{}, y), v, x))
    case R{}:
      lands_r(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(3n), M.Silicon{}, y), v, x))
    case H{}:
      lands_h(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(5n), M.Silicon{}, y), v, x))
    case L{}:
      lands_l(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(7n), M.Silicon{}, y), v, x))
    case E{}:
      lands_e(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(9n), M.Silicon{}, y), v, x))
    case X{}:
      lands_x(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(P.parts(t, l), B.plain(2n), M.Silicon{}, y), v, x))

# Nobody takes the silicon: the belt has no room.
def belt_full(w: Src, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +no: Mo.Nobody(P.near(l, src_at(w), src_base(w)), P.parts(t, l), F.cells(b, z), B.plain(src_at(w)), M.Silicon{})) ->
    {B.taken(B.belt_in(M.open(F.s_low(my_lane(w, z)), src_side(w)) && True{}, F.s_load(my_lane(w, z)), M.Silicon{}, M.entry(src_side(w)), F.s_low(my_lane(w, z)))) == False{} : Bool}:
  match w:
    case A{}:
      or_no_l(B.taken(B.belt_in(M.open(F.s_low(F.z_j(z)), False{}) && True{}, F.s_load(F.z_j(z)), M.Silicon{}, M.entry(False{}), F.s_low(F.z_j(z)))), False{},
        not_way(t, l, b, z, 0n, M.Silicon{}, 1n, Game.East{},
          Lu.not_one(B.Way{1n, Game.East{}}, P.near(l, 0n, P.base_a()), P.parts(t, l), F.cells(b, z), B.plain(0n), M.Silicon{}, in_ways(l, 0n, P.base_a(), B.Way{1n, Game.East{}}, Inl{{==}}), no)))
    case R{}:
      or_no_l(B.taken(B.belt_in(M.open(F.s_low(F.z_c(z)), False{}) && True{}, F.s_load(F.z_c(z)), M.Silicon{}, M.entry(False{}), F.s_low(F.z_c(z)))), False{},
        not_way(t, l, b, z, 3n, M.Silicon{}, 6n, Game.East{},
          Lu.not_one(B.Way{6n, Game.East{}}, P.near(l, 3n, P.base_r()), P.parts(t, l), F.cells(b, z), B.plain(3n), M.Silicon{}, in_ways(l, 3n, P.base_r(), B.Way{6n, Game.East{}}, Inr{Inr{Inr{Inl{{==}}}}}), no)))
    case H{}:
      or_no_l(B.taken(B.belt_in(M.open(F.s_low(F.z_i(z)), False{}) && True{}, F.s_load(F.z_i(z)), M.Silicon{}, M.entry(False{}), F.s_low(F.z_i(z)))), False{},
        or_no_r(B.taken(B.guard(Nat.is_lt(Nat.add(F.k_n(F.z_p(z)), 0n), 10n) && False{}, B.Stock{F.k_n(F.z_p(z)), 0n, 1n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z)), [], 0n, False{}})), B.taken(B.belt_in(M.open(F.s_low(F.z_i(z)), False{}) && True{}, F.s_load(F.z_i(z)), M.Silicon{}, M.entry(False{}), F.s_low(F.z_i(z)))) || False{},
        not_way(t, l, b, z, 5n, M.Silicon{}, 11n, Game.North{},
          Lu.not_one(B.Way{11n, Game.North{}}, P.near(l, 5n, P.base_h()), P.parts(t, l), F.cells(b, z), B.plain(5n), M.Silicon{}, in_ways(l, 5n, P.base_h(), B.Way{11n, Game.North{}}, Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}), no))))
    case L{}:
      or_no_l(B.taken(B.belt_in(M.open(F.s_low(F.z_i(z)), False{}) && True{}, F.s_load(F.z_i(z)), M.Silicon{}, M.entry(False{}), F.s_low(F.z_i(z)))), False{},
        not_way(t, l, b, z, 7n, M.Silicon{}, 10n, Game.East{},
          Lu.not_one(B.Way{10n, Game.East{}}, P.near(l, 7n, P.base_l()), P.parts(t, l), F.cells(b, z), B.plain(7n), M.Silicon{}, in_ways(l, 7n, P.base_l(), B.Way{10n, Game.East{}}, Inr{Inr{Inl{{==}}}}), no)))
    case E{}:
      or_no_l(B.taken(B.belt_in(M.open(F.s_low(F.z_c(z)), True{}) && True{}, F.s_load(F.z_c(z)), M.Silicon{}, M.entry(True{}), F.s_low(F.z_c(z)))), False{},
        not_way(t, l, b, z, 9n, M.Silicon{}, 6n, Game.South{},
          Lu.not_one(B.Way{6n, Game.South{}}, P.near(l, 9n, P.base_e()), P.parts(t, l), F.cells(b, z), B.plain(9n), M.Silicon{}, in_ways(l, 9n, P.base_e(), B.Way{6n, Game.South{}}, Inr{Inl{{==}}}), no)))
    case X{}:
      or_no_l(B.taken(B.belt_in(M.open(F.s_low(F.z_j(z)), False{}) && True{}, F.s_load(F.z_j(z)), M.Silicon{}, M.entry(False{}), F.s_low(F.z_j(z)))), False{},
        not_way(t, l, b, z, 2n, M.Silicon{}, 1n, Game.West{},
          Lu.not_one(B.Way{1n, Game.West{}}, P.near(l, 2n, P.base_six()), P.parts(t, l), F.cells(b, z), B.plain(2n), M.Silicon{}, in_ways(l, 2n, P.base_six(), B.Way{1n, Game.West{}}, Inl{{==}}), no)))
