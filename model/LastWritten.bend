import Base
import ./Arith.bend as A
import ./BlockPlace.bend as BP
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Last.bend as Last
import ./LastAnyBuild.bend as X
import ./LastCanon.bend as K
import ./LastPlan.bend as W
import ./LastPlanned.bend as V
import ./LastRoles.bend as R
import ./LastSlots.bend as T
import ./LastSorted.bend as D
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A print whose blocks are those of a plan (LastPlan), listed in any order, can be built in the order of the plan. So it doesn't work in every
# building order (LastAnyBuild.Built) if the plan's run ends at an outlet.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# ---- LastSlots' rearrangement is LastAnyBuild's ----

def put_same(+u: B.Tile, f: Maybe<&2, +List<B.Tile>>) -> {T.put(~B.Tile, u, f) == X.put(~B.Tile, u, f) : Maybe<&2, +List<B.Tile>>}:
  match f:
    case None{}:
      {==}
    case Some{r}:
      {==}

def here_same(c: Bool, +u: B.Tile, +r: +List<B.Tile>, +f: Maybe<&2, +List<B.Tile>>, +g: Maybe<&2, +List<B.Tile>>, +e: {f == g : Maybe<&2, +List<B.Tile>>}) ->
    {T.here(~B.Tile, c, u, r, _ => f) == X.here(~B.Tile, c, u, r, _ => g) : Maybe<&2, +List<B.Tile>>}:
  match c:
    case True{}:
      {==}
    case False{}:
      %e : {T.put(~B.Tile, u, f) == X.put(~B.Tile, u, _) : Maybe<&2, +List<B.Tile>>}
      put_same(u, f)

def without_same(+t: B.Tile, us: +List<B.Tile>) -> {T.without(~B.Tile, ~X.tile_is, t, us) == X.without(~B.Tile, ~X.tile_is, t, us) : Maybe<&2, +List<B.Tile>>}:
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      here_same(X.tile_is(t, u), u, r, T.without(~B.Tile, ~X.tile_is, t, r), X.without(~B.Tile, ~X.tile_is, t, r), without_same(t, r))

def then_same(m: Maybe<&2, +List<B.Tile>>, +r: +List<B.Tile>, +h: Yes(T.then(~B.Tile, m, v => T.mixed(~B.Tile, ~X.tile_is, r, v))), more: @+v:+List<B.Tile> -> @+h:Yes(T.mixed(~B.Tile, ~X.tile_is, r, v)) -> Yes(X.rearranged(r, v))) ->
    Yes(X.then(~B.Tile, m, v => X.mixed(~B.Tile, ~X.tile_is, r, v))):
  match m:
    case None{}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Some{+v}:
      more(v, h)

def empty_same(us: +List<B.Tile>, +h: Yes(T.empty(~B.Tile, us))) -> Yes(X.empty(~B.Tile, us)):
  match us:
    case Nil{}:
      {==}
    case Con{u, r}:
      Empty.absurd(Yes(False{}), M.clash(h))

def mixed_same(ts: +List<B.Tile>, +us: +List<B.Tile>, +h: Yes(T.mixed(~B.Tile, ~X.tile_is, ts, us))) -> Yes(X.rearranged(ts, us)):
  match ts:
    case Nil{}:
      empty_same(us, h)
    case Con{+t, +r}:
      %without_same(t, us) : Yes(X.then(~B.Tile, _, v => X.mixed(~B.Tile, ~X.tile_is, r, v)))
      then_same(T.without(~B.Tile, ~X.tile_is, t, us), r, h, +v => +k => mixed_same(r, v, k))

# ---- Put in the order of a list of places ----

# us: the tiles ts, one at each place of ps, in that order.
def Sorted(~eq: B.Tile -> B.Tile -> Bool, +ps: +List<Game.Link>, +ts: +List<B.Tile>) -> Type:
  &us:+List<B.Tile> -> M.Both(Yes(T.mixed(~B.Tile, ~eq, ts, us)), Yes(D.aligned(ps, us)))

def sorted_with(~eq: B.Tile -> B.Tile -> Bool, ~same: @+a:B.Tile -> @+b:B.Tile -> @+h:Yes(eq(a, b)) -> {a == b : B.Tile}, ~refl: @+a:B.Tile -> Yes(eq(a, a)), +p: Game.Link, +r: +List<Game.Link>, +ts: +List<B.Tile>, +u: B.Tile, +w: +List<B.Tile>,
    +e: {D.taken(p, ts) == Some{T.Pull{u, w}} : Maybe<&2, T.Pull<B.Tile>>}, x: Sorted(~eq, r, w)) -> Sorted(~eq, p <> r, ts):
  (+us, y) = x
  (+a, +b) = y
  (u <> us, (T.mix_in(~B.Tile, ~Game.Link, ~eq, ~D.fit, ~same, ~refl, p, ts, u, w, us, e, a), M.joined(D.fit(p, u), D.aligned(r, us), T.took_fits(~B.Tile, ~Game.Link, ~D.fit, p, ts, u, w, e), b)))

# Every tile's corner is in ps; no two tiles have the same; every place of ps has a tile.
def Meets(+ps: +List<Game.Link>, +ts: +List<B.Tile>) -> Data:
  Yes(D.once(ps) && (D.once(D.corners(ts)) && (D.all_among(D.corners(ts), ps) && D.all_among(ps, D.corners(ts)))))

def meets_less(+p: Game.Link, +r: +List<Game.Link>, +ts: +List<B.Tile>, +u: B.Tile, +w: +List<B.Tile>, +k: Nat, +i: D.Ins(ts, u, k, w), +f: Yes(D.fit(p, u)), +m: Meets(p <> r, ts)) -> Meets(r, w):
  +a1 = {Bool.not(D.among(r, p)) : Bool}
  +a2 = {D.once(r) : Bool}
  +a3 = {D.once(D.corners(ts)) : Bool}
  +a4 = {D.all_among(D.corners(ts), p <> r) : Bool}
  +a5 = {D.among(D.corners(ts), p) : Bool}
  +a6 = {D.all_among(r, D.corners(ts)) : Bool}
  +h1 = {M.left(a1 && a2, a3 && (a4 && (a5 && a6)), m) : Yes(a1 && a2)}
  +h2 = {M.right(a1 && a2, a3 && (a4 && (a5 && a6)), m) : Yes(a3 && (a4 && (a5 && a6)))}
  +h3 = {M.right(a3, a4 && (a5 && a6), h2) : Yes(a4 && (a5 && a6))}
  +o = {M.left(a3, a4 && (a5 && a6), h2) : Yes(a3)}
  +q = {D.spot_true(p, D.corner(u), f) : {p == D.corner(u) : Game.Link}}
  M.joined(D.once(r), D.once(D.corners(w)) && (D.all_among(D.corners(w), r) && D.all_among(r, D.corners(w))), M.right(a1, a2, h1),
    M.joined(D.once(D.corners(w)), D.all_among(D.corners(w), r) && D.all_among(r, D.corners(w)), D.ins_once(ts, u, k, w, i, o),
      M.joined(D.all_among(D.corners(w), r), D.all_among(r, D.corners(w)),
        D.drop_place(D.corners(w), p, r, {%Equal.sym(Game.Link, p, D.corner(u), q) : Yes(Bool.not(D.among(D.corners(w), _)))
          D.ins_none(ts, u, k, w, i, o) : Yes(Bool.not(D.among(D.corners(w), p)))}, D.ins_all(ts, u, k, w, i, p <> r, M.left(a4, a5 && a6, h3))),
        D.keep_places(r, ts, u, k, w, i, {%q : Yes(Bool.not(D.among(r, _)))
          M.left(a1, a2, h1) : Yes(Bool.not(D.among(r, D.corner(u))))}, M.right(a5, a6, M.right(a4, a5 && a6, h3))))))

def meets_first(+p: Game.Link, +r: +List<Game.Link>, +ts: +List<B.Tile>, +m: Meets(p <> r, ts)) -> Yes(D.among(D.corners(ts), p)):
  +a = {D.once(p <> r) : Bool}
  +b = {D.once(D.corners(ts)) : Bool}
  +c = {D.all_among(D.corners(ts), p <> r) : Bool}
  +d = {D.all_among(p <> r, D.corners(ts)) : Bool}
  M.left(D.among(D.corners(ts), p), D.all_among(r, D.corners(ts)), M.right(c, d, M.right(b, c && d, M.right(a, b && (c && d), m))))

def sort_none(~eq: B.Tile -> B.Tile -> Bool, ts: +List<B.Tile>, +m: Meets(Nil{}, ts)) -> Sorted(~eq, Nil{}, ts):
  match ts:
    case Nil{}:
      (Nil{}, ({==}, {==}))
    case Con{+t, +l}:
      Empty.absurd(Sorted(~eq, Nil{}, t <> l), M.clash(M.right(D.once(D.corners(t <> l)), False{}, m)))

def sort_go(~eq: B.Tile -> B.Tile -> Bool, ~same: @+a:B.Tile -> @+b:B.Tile -> @+h:Yes(eq(a, b)) -> {a == b : B.Tile}, ~refl: @+a:B.Tile -> Yes(eq(a, a)), +p: Game.Link, +r: +List<Game.Link>, +ts: +List<B.Tile>, +m: Meets(p <> r, ts), g: D.Gone(D.taken(p, ts), ts),
    more: @+w:+List<B.Tile> -> @+n:Meets(r, w) -> Sorted(~eq, r, w)) -> Sorted(~eq, p <> r, ts):
  (+u, x) = g
  (+w, y) = x
  (+k, z) = y
  (+e, +i) = z
  sorted_with(~eq, ~same, ~refl, p, r, ts, u, w, e, more(w, meets_less(p, r, ts, u, w, k, i, T.took_fits(~B.Tile, ~Game.Link, ~D.fit, p, ts, u, w, e), m)))

def sort(~eq: B.Tile -> B.Tile -> Bool, ~same: @+a:B.Tile -> @+b:B.Tile -> @+h:Yes(eq(a, b)) -> {a == b : B.Tile}, ~refl: @+a:B.Tile -> Yes(eq(a, a)), ps: +List<Game.Link>, +ts: +List<B.Tile>, +m: Meets(ps, ts)) -> Sorted(~eq, ps, ts):
  match ps:
    case Nil{}:
      sort_none(~eq, ts, m)
    case Con{+p, +r}:
      sort_go(~eq, ~same, ~refl, p, r, ts, m, D.gone(ts, p, meets_first(p, r, ts, m)), +w => +n => sort(~eq, ~same, ~refl, r, w, n))

# ---- What each tile has to be ----

def link_ok(s: W.Slot, t: B.Tile, +dx: Nat, +dy: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>) -> Bool:
  match s t:
    case W.Slot{+b, x, y, set, None{}} B.Tile{b2, x2, y2, r, i, to2, ls}:
      Bool.not(K.bridges(b)) || (R.is_phase(b) && (D.same_spot(e, Game.Link{x2, y2}) && R.same_to(to2, eto)))
    case W.Slot{+b, x, y, set, Some{k}} B.Tile{b2, x2, y2, r, i, to2, ls}:
      Bool.not(K.bridges(b)) || (R.is_phase(b) && R.same_to(to2, Some{BP.move_link(k, dx, dy)}))

def is_slot(+s: W.Slot, +t: B.Tile, +dx: Nat, +dy: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>) -> Bool:
  V.fits(s, t, dx, dy) && link_ok(s, t, dx, dy, e, eto)

def some_slot(plan: +List<W.Slot>, +t: B.Tile, +dx: Nat, +dy: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>) -> Bool:
  match plan:
    case Nil{}:
      False{}
    case Con{s, p}:
      is_slot(s, t, dx, dy, e, eto) || some_slot(p, t, dx, dy, e, eto)

def all_slots(ts: +List<B.Tile>, +plan: +List<W.Slot>, +dx: Nat, +dy: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, r}:
      some_slot(plan, t, dx, dy, e, eto) && all_slots(r, plan, dx, dy, e, eto)

def corners(plan: +List<W.Slot>, +dx: Nat, +dy: Nat) -> +List<Game.Link>:
  match plan:
    case Nil{}:
      Nil{}
    case Con{W.Slot{b, x, y, set, to}, p}:
      Game.Link{Nat.add(dx, x), Nat.add(dy, y)} <> corners(p, dx, dy)

# ---- A rearrangement has the same tiles ----

def list_or(m: Maybe<&2, +List<B.Tile>>, d: +List<B.Tile>) -> +List<B.Tile>:
  match m:
    case None{}:
      d
    case Some{w}:
      w

def is_some(m: Maybe<&2, +List<B.Tile>>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{w}:
      True{}

def some_list(+a: +List<B.Tile>, +b: +List<B.Tile>, +e: {Some{a} == Some{b} : Maybe<&2, +List<B.Tile>>}) -> {a == b : +List<B.Tile>}:
  Equal.cong(Maybe<&2, +List<B.Tile>>, +List<B.Tile>, z => list_or(z, a), Some{a}, Some{b}, e)

def none_some(+b: +List<B.Tile>, +e: {None{} == Some{b} : Maybe<&2, +List<B.Tile>>}) -> Empty:
  M.clash(Equal.cong(Maybe<&2, +List<B.Tile>>, Bool, z => is_some(z), None{}, Some{b}, e))

def back_put(+u: B.Tile, m: Maybe<&2, +List<B.Tile>>, +v: +List<B.Tile>, +e: {X.put(~B.Tile, u, m) == Some{v} : Maybe<&2, +List<B.Tile>>}, +plan: +List<W.Slot>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +hv: Yes(all_slots(v, plan, dx, dy, c, eto)), +r: +List<B.Tile>,
    more: @+w:+List<B.Tile> -> @+z:{m == Some{w} : Maybe<&2, +List<B.Tile>>} -> @+k:Yes(all_slots(w, plan, dx, dy, c, eto)) -> Yes(all_slots(r, plan, dx, dy, c, eto))) -> Yes(some_slot(plan, u, dx, dy, c, eto) && all_slots(r, plan, dx, dy, c, eto)):
  match m:
    case None{}:
      Empty.absurd(Yes(some_slot(plan, u, dx, dy, c, eto) && all_slots(r, plan, dx, dy, c, eto)), none_some(v, e))
    case Some{+w}:
      +q = {(%Equal.sym(+List<B.Tile>, u <> w, v, some_list(u <> w, v, e)) : Yes(all_slots(_, plan, dx, dy, c, eto))
        hv) : Yes(some_slot(plan, u, dx, dy, c, eto) && all_slots(w, plan, dx, dy, c, eto))}
      M.joined(some_slot(plan, u, dx, dy, c, eto), all_slots(r, plan, dx, dy, c, eto), M.left(some_slot(plan, u, dx, dy, c, eto), all_slots(w, plan, dx, dy, c, eto), q), more(w, {==}, M.right(some_slot(plan, u, dx, dy, c, eto), all_slots(w, plan, dx, dy, c, eto), q)))

def back_here(y: Bool, +t: B.Tile, +u: B.Tile, +ye: {X.tile_is(t, u) == y : Bool}, +r: +List<B.Tile>, +m: Maybe<&2, +List<B.Tile>>, +v: +List<B.Tile>, +e: {X.here(~B.Tile, y, u, r, _ => m) == Some{v} : Maybe<&2, +List<B.Tile>>}, +plan: +List<W.Slot>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>,
    +ht: Yes(some_slot(plan, t, dx, dy, c, eto)), +hv: Yes(all_slots(v, plan, dx, dy, c, eto)), more: @+w:+List<B.Tile> -> @+z:{m == Some{w} : Maybe<&2, +List<B.Tile>>} -> @+k:Yes(all_slots(w, plan, dx, dy, c, eto)) -> Yes(all_slots(r, plan, dx, dy, c, eto))) -> Yes(some_slot(plan, u, dx, dy, c, eto) && all_slots(r, plan, dx, dy, c, eto)):
  match y:
    case True{}:
      M.joined(some_slot(plan, u, dx, dy, c, eto), all_slots(r, plan, dx, dy, c, eto), (%X.tile_true(t, u, ye) : Yes(some_slot(plan, _, dx, dy, c, eto))
        ht), (%Equal.sym(+List<B.Tile>, r, v, some_list(r, v, e)) : Yes(all_slots(_, plan, dx, dy, c, eto))
        hv))
    case False{}:
      back_put(u, m, v, e, plan, dx, dy, c, eto, hv, r, more)

def back(us: +List<B.Tile>, +t: B.Tile, +v: +List<B.Tile>, +e: {X.without(~B.Tile, ~X.tile_is, t, us) == Some{v} : Maybe<&2, +List<B.Tile>>}, +plan: +List<W.Slot>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +ht: Yes(some_slot(plan, t, dx, dy, c, eto)), +hv: Yes(all_slots(v, plan, dx, dy, c, eto))) -> Yes(all_slots(us, plan, dx, dy, c, eto)):
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      back_here(X.tile_is(t, u), t, u, {==}, r, X.without(~B.Tile, ~X.tile_is, t, r), v, e, plan, dx, dy, c, eto, ht, hv, +w => +z => +k => back(r, t, w, z, plan, dx, dy, c, eto, ht, k))

def carried_then(m: Maybe<&2, +List<B.Tile>>, +t: B.Tile, +r: +List<B.Tile>, +us: +List<B.Tile>, +e: {X.without(~B.Tile, ~X.tile_is, t, us) == m : Maybe<&2, +List<B.Tile>>}, +h: Yes(X.then(~B.Tile, m, v => X.mixed(~B.Tile, ~X.tile_is, r, v))), +plan: +List<W.Slot>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +ht: Yes(some_slot(plan, t, dx, dy, c, eto)),
    more: @+v:+List<B.Tile> -> @+k:Yes(X.rearranged(r, v)) -> Yes(all_slots(v, plan, dx, dy, c, eto))) -> Yes(all_slots(us, plan, dx, dy, c, eto)):
  match m:
    case None{}:
      Empty.absurd(Yes(all_slots(us, plan, dx, dy, c, eto)), M.clash(h))
    case Some{+v}:
      back(us, t, v, e, plan, dx, dy, c, eto, ht, more(v, h))

def carried_nil(us: +List<B.Tile>, +h: Yes(X.empty(~B.Tile, us)), +plan: +List<W.Slot>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>) -> Yes(all_slots(us, plan, dx, dy, c, eto)):
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      Empty.absurd(Yes(all_slots(u <> r, plan, dx, dy, c, eto)), M.clash(h))

def carried(ts: +List<B.Tile>, +us: +List<B.Tile>, +h: Yes(X.rearranged(ts, us)), +plan: +List<W.Slot>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +g: Yes(all_slots(ts, plan, dx, dy, c, eto))) -> Yes(all_slots(us, plan, dx, dy, c, eto)):
  match ts:
    case Nil{}:
      carried_nil(us, h, plan, dx, dy, c, eto)
    case Con{+t, +r}:
      carried_then(X.without(~B.Tile, ~X.tile_is, t, us), t, r, us, {==}, h, plan, dx, dy, c, eto, M.left(some_slot(plan, t, dx, dy, c, eto), all_slots(r, plan, dx, dy, c, eto), g), +v => +k => carried(r, v, k, plan, dx, dy, c, eto, M.right(some_slot(plan, t, dx, dy, c, eto), all_slots(r, plan, dx, dy, c, eto), g)))

# ---- In the order of the plan each tile is the one of its slot ----

def slot_corner(s: W.Slot, +dx: Nat, +dy: Nat) -> Game.Link:
  match s:
    case W.Slot{b, x, y, set, to}:
      Game.Link{Nat.add(dx, x), Nat.add(dy, y)}

def corners_is(s: W.Slot, +p: +List<W.Slot>, +dx: Nat, +dy: Nat) -> {corners(s <> p, dx, dy) == slot_corner(s, dx, dy) <> corners(p, dx, dy) : +List<Game.Link>}:
  match s:
    case W.Slot{b, x, y, set, to}:
      {==}

def fits_at(s: W.Slot, t: B.Tile, +dx: Nat, +dy: Nat, +h: Yes(V.fits(s, t, dx, dy))) -> Yes(D.same_spot(D.corner(t), slot_corner(s, dx, dy))):
  match s t:
    case W.Slot{+b, +x, +y, +set, +to} B.Tile{+b2, +x2, +y2, r, +i, to2, ls}:
      +k2 = {D.same_spot(Game.Link{x2, y2}, Game.Link{Nat.add(dx, x), Nat.add(dy, y)}) : Bool}
      M.left(k2, V.set_ok(set, i), M.right(Nat.is_eq(V.code(b2), V.code(b)), k2 && V.set_ok(set, i), h))

def slot_at(+s: W.Slot, +t: B.Tile, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +h: Yes(is_slot(s, t, dx, dy, c, eto))) -> {D.corner(t) == slot_corner(s, dx, dy) : Game.Link}:
  D.spot_true(D.corner(t), slot_corner(s, dx, dy), fits_at(s, t, dx, dy, M.left(V.fits(s, t, dx, dy), link_ok(s, t, dx, dy, c, eto), h)))

# A tile of some slot stands at one of the plan's places.
def some_at(plan: +List<W.Slot>, +t: B.Tile, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +h: Yes(some_slot(plan, t, dx, dy, c, eto))) -> Yes(D.among(corners(plan, dx, dy), D.corner(t))):
  match plan:
    case Nil{}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Con{+s, +plan}:
      %Equal.sym(+List<Game.Link>, corners(s <> plan, dx, dy), slot_corner(s, dx, dy) <> corners(plan, dx, dy), corners_is(s, plan, dx, dy)) : Yes(D.among(_, D.corner(t)))
      +a = {D.same_spot(slot_corner(s, dx, dy), D.corner(t)) : Bool}
      +b = {D.among(corners(plan, dx, dy), D.corner(t)) : Bool}
      D.or_do(is_slot(s, t, dx, dy, c, eto), some_slot(plan, t, dx, dy, c, eto), Yes(a || b), h,
        +y => D.or_l(a, b, (%Equal.sym(Game.Link, D.corner(t), slot_corner(s, dx, dy), slot_at(s, t, dx, dy, c, eto, y)) : Yes(D.same_spot(slot_corner(s, dx, dy), _))
          D.spot_refl(slot_corner(s, dx, dy)))),
        +y => D.or_r(a, b, some_at(plan, t, dx, dy, c, eto, y)))

# The first tile, which stands at the first place, is the first slot's.
def first_is(+s: W.Slot, +plan: +List<W.Slot>, +t: B.Tile, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +o: Yes(Bool.not(D.among(corners(plan, dx, dy), slot_corner(s, dx, dy)))), +f: Yes(D.same_spot(slot_corner(s, dx, dy), D.corner(t))),
    +h: Yes(is_slot(s, t, dx, dy, c, eto) || some_slot(plan, t, dx, dy, c, eto))) -> Yes(is_slot(s, t, dx, dy, c, eto)):
  D.or_do(is_slot(s, t, dx, dy, c, eto), some_slot(plan, t, dx, dy, c, eto), Yes(is_slot(s, t, dx, dy, c, eto)), h, +y => y,
    +y => Empty.absurd(Yes(is_slot(s, t, dx, dy, c, eto)), D.both_ways(D.among(corners(plan, dx, dy), slot_corner(s, dx, dy)), o,
      (%Equal.sym(Game.Link, slot_corner(s, dx, dy), D.corner(t), D.spot_true(slot_corner(s, dx, dy), D.corner(t), f)) : Yes(D.among(corners(plan, dx, dy), _))
        some_at(plan, t, dx, dy, c, eto, y)))))

# The others aren't.
def rest_is(ps: +List<Game.Link>, ts: +List<B.Tile>, +s: W.Slot, +plan: +List<W.Slot>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +in: Yes(D.all_among(ps, corners(plan, dx, dy))), +o: Yes(Bool.not(D.among(corners(plan, dx, dy), slot_corner(s, dx, dy)))), +al: Yes(D.aligned(ps, ts)), +h: Yes(all_slots(ts, s <> plan, dx, dy, c, eto))) -> Yes(all_slots(ts, plan, dx, dy, c, eto)):
  match ps ts:
    case Nil{} Nil{}:
      {==}
    case Con{+q, +r} Con{+t, +l}:
      +g1 = {is_slot(s, t, dx, dy, c, eto) || some_slot(plan, t, dx, dy, c, eto) : Bool}
      +g2 = {all_slots(l, s <> plan, dx, dy, c, eto) : Bool}
      +am = {D.among(corners(plan, dx, dy), q) : Bool}
      +ar = {D.all_among(r, corners(plan, dx, dy)) : Bool}
      M.joined(some_slot(plan, t, dx, dy, c, eto), all_slots(l, plan, dx, dy, c, eto),
        D.or_do(is_slot(s, t, dx, dy, c, eto), some_slot(plan, t, dx, dy, c, eto), Yes(some_slot(plan, t, dx, dy, c, eto)), M.left(g1, g2, h),
          +y => Empty.absurd(Yes(some_slot(plan, t, dx, dy, c, eto)), D.both_ways(D.among(corners(plan, dx, dy), slot_corner(s, dx, dy)), o,
            (%slot_at(s, t, dx, dy, c, eto, y) : Yes(D.among(corners(plan, dx, dy), _))
              %D.spot_true(q, D.corner(t), M.left(D.fit(q, t), D.aligned(r, l), al)) : Yes(D.among(corners(plan, dx, dy), _))
              M.left(am, ar, in)))),
          +y => y),
        rest_is(r, l, s, plan, dx, dy, c, eto, M.right(am, ar, in), o, M.right(D.fit(q, t), D.aligned(r, l), al), M.right(g1, g2, h)))
    case Nil{} Con{+t, +l}:
      Empty.absurd(Yes(all_slots(t <> l, plan, dx, dy, c, eto)), M.clash(al))
    case Con{q, r} Nil{}:
      {==}

def among_more(cs: +List<Game.Link>, +p: Game.Link, +ps: +List<Game.Link>, +h: Yes(D.all_among(cs, ps))) -> Yes(D.all_among(cs, p <> ps)):
  match cs:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      M.joined(D.same_spot(p, k) || D.among(ps, k), D.all_among(r, p <> ps), D.or_r(D.same_spot(p, k), D.among(ps, k), M.left(D.among(ps, k), D.all_among(r, ps), h)), among_more(r, p, ps, M.right(D.among(ps, k), D.all_among(r, ps), h)))

def among_self(cs: +List<Game.Link>) -> Yes(D.all_among(cs, cs)):
  match cs:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      M.joined(D.same_spot(k, k) || D.among(r, k), D.all_among(r, k <> r), D.or_l(D.same_spot(k, k), D.among(r, k), D.spot_refl(k)), among_more(r, k, r, among_self(r)))

# Slot by slot.
def each(plan: +List<W.Slot>, ts: +List<B.Tile>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>) -> Bool:
  match plan ts:
    case Nil{} Nil{}:
      True{}
    case Con{s, p} Con{t, r}:
      is_slot(s, t, dx, dy, c, eto) && each(p, r, dx, dy, c, eto)
    case Nil{} Con{t, r}:
      False{}
    case Con{s, p} Nil{}:
      False{}

def each_is(plan: +List<W.Slot>, ts: +List<B.Tile>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +o: Yes(D.once(corners(plan, dx, dy))), +al: Yes(D.aligned(corners(plan, dx, dy), ts)), +h: Yes(all_slots(ts, plan, dx, dy, c, eto))) -> Yes(each(plan, ts, dx, dy, c, eto)):
  match plan ts:
    case Nil{} Nil{}:
      {==}
    case Con{+s, +plan} Con{+t, +l}:
      +e = {corners_is(s, plan, dx, dy) : {corners(s <> plan, dx, dy) == slot_corner(s, dx, dy) <> corners(plan, dx, dy) : +List<Game.Link>}}
      +sc = {slot_corner(s, dx, dy) : Game.Link}
      +pc = {corners(plan, dx, dy) : +List<Game.Link>}
      +o2 = {(%e : Yes(D.once(_))
        o) : Yes(Bool.not(D.among(pc, sc)) && D.once(pc))}
      +a2 = {(%e : Yes(D.aligned(_, t <> l))
        al) : Yes(D.fit(sc, t) && D.aligned(pc, l))}
      +g1 = {is_slot(s, t, dx, dy, c, eto) || some_slot(plan, t, dx, dy, c, eto) : Bool}
      +g2 = {all_slots(l, s <> plan, dx, dy, c, eto) : Bool}
      +n1 = {M.left(Bool.not(D.among(pc, sc)), D.once(pc), o2) : Yes(Bool.not(D.among(pc, sc)))}
      +al2 = {M.right(D.fit(sc, t), D.aligned(pc, l), a2) : Yes(D.aligned(pc, l))}
      M.joined(is_slot(s, t, dx, dy, c, eto), each(plan, l, dx, dy, c, eto), first_is(s, plan, t, dx, dy, c, eto, n1, M.left(D.fit(sc, t), D.aligned(pc, l), a2), M.left(g1, g2, h)),
        each_is(plan, l, dx, dy, c, eto, M.right(Bool.not(D.among(pc, sc)), D.once(pc), o2), al2, rest_is(pc, l, s, plan, dx, dy, c, eto, among_self(pc), n1, al2, M.right(g1, g2, h))))
    case Nil{} Con{t, l}:
      Empty.absurd(Yes(False{}), M.clash(al))
    case Con{+s, +plan} Nil{}:
      Empty.absurd(Yes(False{}), M.clash((%corners_is(s, plan, dx, dy) : Yes(D.aligned(_, Nil{}))
        al)))
