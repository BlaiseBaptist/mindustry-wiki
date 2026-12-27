import Base
import ../Inventory.bend as I
import ../Generate.bend as G
import ./Arith.bend as A
import ./Cycle.bend as C
import ./Finite.bend as F
import ./Game.bend as Game
import ./Layouts.bend as L
import ./Lift.bend as Lift
import ./Machine.bend as M
import ./Msch.bend as Msch
import ./Place.bend as P
import ./Rate.bend as R
import ./Runs.bend as Runs
import ./Same.bend as Same
import ./Scores.bend as Scores
import ./Service.bend as Service

# The exact search behind Lift.generate: for any request, area and cost, a
# normal layout that meets the request at that score, or a proof of none.
#
# The walk of Layouts.bend visits sets of tiles without links. Each set is
# tried in every order, and its nodes with every sublist of the smelters.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# Links and turns
# ---------------

# The turn of a smelter or node means nothing, and only a node has links.
def dress(+ls: +List<Game.Link>, t: Game.Tile) -> Game.Tile:
  match t:
    case Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          Game.Tile{Game.Smelter{}, x, y, Game.East{}, Nil{}}
        case Game.Conveyor{}:
          Game.Tile{Game.Conveyor{}, x, y, r, Nil{}}
        case Game.Titanium{}:
          Game.Tile{Game.Titanium{}, x, y, r, Nil{}}
        case Game.Node{}:
          Game.Tile{Game.Node{}, x, y, Game.East{}, ls}

def dressed(ts: +List<Game.Tile>, +ls: +List<Game.Link>) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case t <> r:
      dress(ls, t) <> dressed(r, ls)

def anchor_of(t: Game.Tile, rest: +List<Game.Link>) -> +List<Game.Link>:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b:
        case Game.Smelter{}:
          Game.Link{x, y} <> rest
        case o:
          rest

# The smelters, in tile order.
def anchors(ts: +List<Game.Tile>) -> +List<Game.Link>:
  match ts:
    case Nil{}:
      Nil{}
    case t <> r:
      anchor_of(t, anchors(r))

def dress_twice(-ls: +List<Game.Link>, -ms: +List<Game.Link>, t: Game.Tile) ->
    {dress(ls, dress(ms, t)) == dress(ls, t) : Game.Tile}:
  match t:
    case Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}
        case Game.Node{}:
          {==}

def dressed_twice(ts: +List<Game.Tile>, +ls: +List<Game.Link>, +ms: +List<Game.Link>) ->
    {dressed(dressed(ts, ms), ls) == dressed(ts, ls) : +List<Game.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      %Equal.sym(Game.Tile, dress(ls, dress(ms, t)), dress(ls, t), dress_twice(ls, ms, t)) :
        {_ <> dressed(dressed(r, ms), ls) == dress(ls, t) <> dressed(r, ls) : +List<Game.Tile>}
      Equal.cong(+List<Game.Tile>, +List<Game.Tile>, z => dress(ls, t) <> z,
        dressed(dressed(r, ms), ls), dressed(r, ls), dressed_twice(r, ls, ms))

def dress_anchor(-ls: +List<Game.Link>, t: Game.Tile, -rest: +List<Game.Link>) ->
    {anchor_of(dress(ls, t), rest) == anchor_of(t, rest) : +List<Game.Link>}:
  match t:
    case Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}
        case Game.Node{}:
          {==}

def dressed_anchors(ts: +List<Game.Tile>, +ls: +List<Game.Link>) ->
    {anchors(dressed(ts, ls)) == anchors(ts) : +List<Game.Link>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      %dressed_anchors(r, ls) :
        {anchor_of(dress(ls, t), anchors(dressed(r, ls))) == anchor_of(t, _) : +List<Game.Link>}
      dress_anchor(ls, t, anchors(dressed(r, ls)))

# Nothing else changes, so bounds, overlap and cost stay as they were.
def dress_inside(-w: Nat, -h: Nat, -ls: +List<Game.Link>, t: Game.Tile) ->
    {L.inside(w, h, dress(ls, t)) == L.inside(w, h, t) : Bool}:
  match t:
    case Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}
        case Game.Node{}:
          {==}

def dress_price(-ls: +List<Game.Link>, t: Game.Tile) -> {L.price(dress(ls, t)) == L.price(t) : Nat}:
  match t:
    case Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}
        case Game.Node{}:
          {==}

def bare(t: Game.Tile) -> Game.Tile:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      L.plain(b, x, y)

def dress_bare(-ls: +List<Game.Link>, t: Game.Tile) -> {bare(dress(ls, t)) == bare(t) : Game.Tile}:
  match t:
    case Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}
        case Game.Node{}:
          {==}

def clear_bare(t: Game.Tile, u: Game.Tile) -> {L.clear(bare(t), bare(u)) == L.clear(t, u) : Bool}:
  match t u:
    case Game.Tile{b, x, y, r, ls} Game.Tile{c, i, j, o, ms}:
      {==}

def dress_clear(+ls: +List<Game.Link>, +t: Game.Tile, +u: Game.Tile) ->
    {L.clear(dress(ls, t), dress(ls, u)) == L.clear(t, u) : Bool}:
  %clear_bare(dress(ls, t), dress(ls, u)) : {_ == L.clear(t, u) : Bool}
  %clear_bare(t, u) : {L.clear(bare(dress(ls, t)), bare(dress(ls, u))) == _ : Bool}
  %dress_bare(ls, t) : {L.clear(bare(dress(ls, t)), bare(dress(ls, u))) == L.clear(_, bare(u)) : Bool}
  %dress_bare(ls, u) : {L.clear(bare(dress(ls, t)), bare(dress(ls, u))) == L.clear(bare(dress(ls, t)), _) : Bool}
  {==}

def dressed_free(us: +List<Game.Tile>, +t: Game.Tile, +ls: +List<Game.Link>) ->
    {L.free(dressed(us, ls), dress(ls, t)) == L.free(us, t) : Bool}:
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      L.and_cong(L.clear(dress(ls, t), dress(ls, u)), L.clear(t, u),
        L.free(dressed(r, ls), dress(ls, t)), L.free(r, t),
        dress_clear(ls, t, u), dressed_free(r, t, ls))

def dressed_insides(ts: +List<Game.Tile>, +w: Nat, +h: Nat, +ls: +List<Game.Link>) ->
    {L.insides(dressed(ts, ls), w, h) == L.insides(ts, w, h) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      L.and_cong(L.inside(w, h, dress(ls, t)), L.inside(w, h, t), L.insides(dressed(r, ls), w, h),
        L.insides(r, w, h), dress_inside(w, h, ls, t), dressed_insides(r, w, h, ls))

def dressed_packed(ts: +List<Game.Tile>, +ls: +List<Game.Link>) ->
    {L.packed(dressed(ts, ls)) == L.packed(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      L.and_cong(L.free(dressed(r, ls), dress(ls, t)), L.free(r, t), L.packed(dressed(r, ls)), L.packed(r),
        dressed_free(r, t, ls), dressed_packed(r, ls))

def dressed_total(ts: +List<Game.Tile>, +ls: +List<Game.Link>) ->
    {L.total(dressed(ts, ls)) == L.total(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      %dress_price(ls, t) : {L.total(dressed(t <> r, ls)) == Nat.add(_, L.total(r)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(L.price(dress(ls, t)), z), L.total(dressed(r, ls)), L.total(r),
        dressed_total(r, ls))

def dressed_legal(+w: Nat, +h: Nat, -c: Nat, +ts: +List<Game.Tile>, +ls: +List<Game.Link>,
  l: L.Legal(w, h, c, ts)) -> L.Legal(w, h, c, dressed(ts, ls)):
  L.legal_back(w, h, c, dressed(ts, ls), ts,
    (dressed_insides(ts, w, h, ls), (dressed_packed(ts, ls), dressed_total(ts, ls))), l)

def undressed_legal(+w: Nat, +h: Nat, -c: Nat, +ts: +List<Game.Tile>, +ls: +List<Game.Link>,
  l: L.Legal(w, h, c, dressed(ts, ls))) -> L.Legal(w, h, c, ts):
  L.legal_on(w, h, c, dressed(ts, ls), ts,
    (dressed_insides(ts, w, h, ls), (dressed_packed(ts, ls), dressed_total(ts, ls))), l)

# Tiles as the walk lays them.
def none_wired(t: Game.Tile) -> L.Wired([Nil{}], dress(Nil{}, t)):
  match t:
    case Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          Inl{{==}}
        case Game.Conveyor{}:
          Inl{{==}}
        case Game.Titanium{}:
          Inl{{==}}
        case Game.Node{}:
          Inl{{==}}

def none_wires(ts: +List<Game.Tile>) -> L.Wires([Nil{}], dressed(ts, Nil{})):
  match ts:
    case Nil{}:
      Unit{}
    case t <> r:
      (none_wired(t), none_wires(r))

# A normal layout is legal for the walk
# -------------------------------------

def clear_overlap(t: Game.Tile, u: Game.Tile) -> {L.clear(t, u) == Bool.not(P.overlap(t, u)) : Bool}:
  match t u:
    case Game.Tile{b, x, y, r, ls} Game.Tile{c, i, j, o, ms}:
      {==}

def free_apart(us: +List<Game.Tile>, +t: Game.Tile) -> {L.free(us, t) == P.apart(us, t) : Bool}:
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      L.and_cong(L.clear(t, u), Bool.not(P.overlap(t, u)), L.free(r, t), P.apart(r, t),
        clear_overlap(t, u), free_apart(r, t))

def packed_separate(ts: +List<Game.Tile>) -> {L.packed(ts) == P.separate(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      L.and_cong(L.free(r, t), P.apart(r, t), L.packed(r), P.separate(r), free_apart(r, t),
        packed_separate(r))

def price_same(t: Game.Tile) -> {L.price(t) == P.price(t) : Nat}:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      {==}

def total_items(ts: +List<Game.Tile>) -> {L.total(ts) == P.cost_sum(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      %price_same(t) : {L.total(t <> r) == Nat.add(_, P.cost_sum(r)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(L.price(t), z), L.total(r), P.cost_sum(r), total_items(r))

def inside_edges(+w: Nat, +h: Nat, t: Game.Tile) ->
    {L.inside(w, h, t) == Bool.and(Nat.is_le(P.edge(P.X{}, t), w), Nat.is_le(P.edge(P.Y{}, t), h)) : Bool}:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      {==}

def roofs_insides(ts: +List<Game.Tile>, +w: Nat, +h: Nat, +a: Yes(P.roof(ts, P.X{}, w)),
  +b: Yes(P.roof(ts, P.Y{}, h))) -> Yes(L.insides(ts, w, h)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      +x = Nat.is_le(P.edge(P.X{}, t), w)
      +y = Nat.is_le(P.edge(P.Y{}, t), h)
      P.and_i(L.inside(w, h, t), L.insides(r, w, h),
        (%Equal.sym(Bool, L.inside(w, h, t), Bool.and(x, y), inside_edges(w, h, t)) : Yes(_)
         P.and_i(x, y, P.and_l(x, P.roof(r, P.X{}, w), a), P.and_l(y, P.roof(r, P.Y{}, h), b))),
        roofs_insides(r, w, h, P.and_r(x, P.roof(r, P.X{}, w), a), P.and_r(y, P.roof(r, P.Y{}, h), b)))

def valid_legal(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +v: Yes(P.valid(Game.Layout{w, h, ts}))) ->
    L.Legal(w, h, P.items(Game.Layout{w, h, ts}), ts):
  +l = {Game.Layout{w, h, ts} : Game.Layout}
  (roofs_insides(ts, w, h, P.valid_roof(P.X{}, l, v), P.valid_roof(P.Y{}, l, v)),
    ((%Equal.sym(Bool, L.packed(ts), P.separate(ts), packed_separate(ts)) : Yes(_)
      P.valid_separate(l, v)), total_items(ts)))

# The header of a normal layout is its tight box.
def normal_tight(+l: Game.Layout, +e: Yes(Msch.normal(l))) -> Yes(Msch.tight(l)):
  +rest = Bool.and(Msch.neat(P.tiles(l), P.tiles(l)), Msch.all_wired(P.tiles(l)))
  P.and_l(Msch.tight(l), rest, P.and_r(P.valid(l), Bool.and(Msch.tight(l), rest), e))

def normal_placed(+l: Game.Layout, +e: Yes(Msch.normal(l))) -> Yes(P.valid(l)):
  +rest = Bool.and(Msch.neat(P.tiles(l), P.tiles(l)), Msch.all_wired(P.tiles(l)))
  P.and_l(P.valid(l), Bool.and(Msch.tight(l), rest), e)

def tight_wide(+l: Game.Layout, +e: Yes(Msch.tight(l))) -> {P.header(P.X{}, l) == P.w(l) : Nat}:
  A.eq_of_is_eq(P.header(P.X{}, l), P.w(l),
    P.and_l(Nat.is_eq(P.header(P.X{}, l), P.w(l)), Bool.and(Nat.is_eq(P.header(P.Y{}, l), P.h(l)),
      Bool.and(Nat.is_eq(P.low(P.tiles(l), P.X{}), 0n), Nat.is_eq(P.low(P.tiles(l), P.Y{}), 0n))), e))

def tight_high(+l: Game.Layout, +e: Yes(Msch.tight(l))) -> {P.header(P.Y{}, l) == P.h(l) : Nat}:
  +low = Bool.and(Nat.is_eq(P.low(P.tiles(l), P.X{}), 0n), Nat.is_eq(P.low(P.tiles(l), P.Y{}), 0n))
  A.eq_of_is_eq(P.header(P.Y{}, l), P.h(l),
    P.and_l(Nat.is_eq(P.header(P.Y{}, l), P.h(l)), low,
      P.and_r(Nat.is_eq(P.header(P.X{}, l), P.w(l)), Bool.and(Nat.is_eq(P.header(P.Y{}, l), P.h(l)), low), e)))

# One copy count, box and cost
# ----------------------------

type Ask is Data:
  Ask{r: R.Request, n: Nat, w: Nat, h: Nat}

def if_so(b: Bool, more: Unit -> Bool) -> Bool:
  match b:
    case True{}:
      more(Unit{})
    case False{}:
      False{}

def if_both(-b: Bool, -more: Unit -> Bool, x: Yes(b), y: Yes(more(Unit{}))) -> Yes(if_so(b, more)):
  %Equal.sym(Bool, b, True{}, x) : Yes(if_so(_, more))
  y

def if_parts(b: Bool, -more: Unit -> Bool, e: Yes(if_so(b, more))) -> Yes(b) & Yes(more(Unit{})):
  match b:
    case True{}:
      ({==}, e)
    case False{}:
      Empty.absurd(Yes(False{}) & Yes(more(Unit{})), A.false_true(e))

def proven(-T: Type, d: T | (T -> Empty), e: Yes(Service.verdict(T, d))) -> T:
  match d:
    case Inl{yes}:
      yes
    case Inr{no}:
      Empty.absurd(T, A.false_true(e))

def judged(-T: Type, d: T | (T -> Empty), yes: T) -> Yes(Service.verdict(T, d)):
  match d:
    case Inl{x}:
      {==}
    case Inr{no}:
      Empty.absurd(Yes(False{}), no(yes))

# The run is simulated only for a normal layout.
def works(+r: R.Request, +n: Nat, +l: Game.Layout) -> Bool:
  if_so(Msch.normal(l), u => Service.verdict(Runs.runs(r, l, n), Runs.decide(r, l, n)))

def good(q: Ask, +ts: +List<Game.Tile>) -> Bool:
  match q:
    case Ask{+r, +n, w, h}:
      works(r, n, Game.Layout{w, h, ts})

def onto(-S: Type, -T: Type, -U: Type, p: S & T, go: T -> U) -> S & U:
  (a, b) = p
  (a, go(b))

def works_parts(+r: R.Request, +n: Nat, +l: Game.Layout, e: Yes(works(r, n, l))) ->
    Yes(Msch.normal(l)) & Runs.runs(r, l, n):
  onto(Yes(Msch.normal(l)), Yes(Service.verdict(Runs.runs(r, l, n), Runs.decide(r, l, n))), Runs.runs(r, l, n),
    if_parts(Msch.normal(l), u => Service.verdict(Runs.runs(r, l, n), Runs.decide(r, l, n)), e),
    b => proven(Runs.runs(r, l, n), Runs.decide(r, l, n), b))

def works_made(+r: R.Request, +n: Nat, +l: Game.Layout, a: Yes(Msch.normal(l)), b: Runs.runs(r, l, n)) ->
    Yes(works(r, n, l)):
  if_both(Msch.normal(l), u => Service.verdict(Runs.runs(r, l, n), Runs.decide(r, l, n)), a,
    judged(Runs.runs(r, l, n), Runs.decide(r, l, n), b))

# One layout for each choice of smelters to power.
def wirings(+ts: +List<Game.Tile>) -> +List<+List<Game.Tile>>:
  F.map(~(+List<Game.Tile>), ~(+List<Game.Link>), ~(+List<Game.Tile>), ~(ts => +ls => dressed(ts, ls)), ts,
    L.subsets(anchors(ts)))

def east(r: Game.Rot) -> Bool:
  match r:
    case Game.East{}:
      True{}
    case o:
      False{}

def straight(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b:
        case Game.Smelter{}:
          east(r)
        case Game.Conveyor{}:
          True{}
        case Game.Titanium{}:
          True{}
        case Game.Node{}:
          east(r)

# Of the four equal turns of a smelter or node the walk keeps one.
def upright(ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case t <> r:
      Bool.and(straight(t), upright(r))

def dress_straight(-ls: +List<Game.Link>, t: Game.Tile) -> Yes(straight(dress(ls, t))):
  match t:
    case Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}
        case Game.Node{}:
          {==}

def dressed_upright(ts: +List<Game.Tile>, +ls: +List<Game.Link>) -> Yes(upright(dressed(ts, ls))):
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      P.and_i(straight(dress(ls, t)), upright(dressed(r, ls)), dress_straight(ls, t), dressed_upright(r, ls))

def fine(+q: Ask, +ts: +List<Game.Tile>) -> Bool:
  if_so(upright(ts), u => L.some(~Ask, ~(q => +ts => good(q, ts)), wirings(ts), q))

# n copies of a w by h layout with plain turns, whose node powers some sublist
# of the smelters. No other choice of links or turns does better: see Few.
def Print(-r: R.Request, -n: Nat, -w: Nat, -h: Nat, -c: Nat) -> Type:
  &ts:+List<Game.Tile> -> &ls:+List<Game.Link> -> F.In(+List<Game.Link>, ls, L.subsets(anchors(ts))) &
    Yes(works(r, n, Game.Layout{w, h, dressed(ts, ls)})) & {L.total(ts) == c : Nat}

def Sweep(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +c: Nat) -> Type:
  F.answer(+List<Game.Tile>, ts => L.Any(w, h, [Nil{}], c, ts), ts => fine(Ask{r, n, w, h}, ts))

def legal_total(-w: Nat, -h: Nat, -c: Nat, -ts: +List<Game.Tile>, a: L.Any(w, h, [Nil{}], c, ts)) ->
    {L.total(ts) == c : Nat}:
  (m, (i, (p, e))) = a
  e

def hit_wired(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, -c: Nat, +ts: +List<Game.Tile>, -us: +List<Game.Tile>,
  e: {L.total(ts) == c : Nat}, yes: Yes(good(Ask{r, n, w, h}, us)),
  s: F.source(+List<Game.Link>, ls => {dressed(ts, ls) == us : +List<Game.Tile>}, L.subsets(anchors(ts)))) ->
    Print(r, n, w, h, c):
  (+ls, m, same) = s
  (ts, ls, m, (%Equal.sym(+List<Game.Tile>, dressed(ts, ls), us, same) : Yes(good(Ask{r, n, w, h}, _))
    yes), e)

def hit_good(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, -c: Nat, +ts: +List<Game.Tile>,
  e: {L.total(ts) == c : Nat}, s: F.source(+List<Game.Tile>, l => Yes(good(Ask{r, n, w, h}, l)), wirings(ts))) ->
    Print(r, n, w, h, c):
  (+us, m, yes) = s
  hit_wired(r, n, w, h, c, ts, us, e, yes,
    F.map_in(~(+List<Game.Tile>), ~(+List<Game.Link>), ~(+List<Game.Tile>), ~(ts => +ls => dressed(ts, ls)), ts,
      us, L.subsets(anchors(ts)), m))

def first_print(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, -c: Nat,
  hit: &ts:+List<Game.Tile> -> L.Any(w, h, [Nil{}], c, ts) & Yes(fine(Ask{r, n, w, h}, ts))) -> Print(r, n, w, h, c):
  (+ts, a, yes) = hit
  hit_good(r, n, w, h, c, ts, legal_total(w, h, c, ts, a),
    L.some_in(~Ask, ~(q => +ts => good(q, ts)), wirings(ts), Ask{r, n, w, h},
      Pair.snd(Yes(upright(ts)), Yes(L.some(~Ask, ~(q => +ts => good(q, ts)), wirings(ts), Ask{r, n, w, h})),
        if_parts(upright(ts), u => L.some(~Ask, ~(q => +ts => good(q, ts)), wirings(ts), Ask{r, n, w, h}), yes))))

def print_fine(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<Game.Tile>, +ls: +List<Game.Link>,
  m: F.In(+List<Game.Link>, ls, L.subsets(anchors(ts))), ok: Yes(works(r, n, Game.Layout{w, h, dressed(ts, ls)}))) ->
    Yes(fine(Ask{r, n, w, h}, dressed(ts, Nil{}))):
  +us = dressed(ts, Nil{})
  if_both(upright(us), u => L.some(~Ask, ~(q => +ts => good(q, ts)), wirings(us), Ask{r, n, w, h}),
    dressed_upright(ts, Nil{}),
    L.in_some(~Ask, ~(q => +ts => good(q, ts)), wirings(us), Ask{r, n, w, h}, dressed(ts, ls),
      (%dressed_twice(ts, ls, Nil{}) : F.In(+List<Game.Tile>, _, wirings(us))
       F.in_map(~(+List<Game.Tile>), ~(+List<Game.Link>), ~(+List<Game.Tile>), ~(ts => +ls => dressed(ts, ls)), us,
         ls, L.subsets(anchors(us)),
         (%Equal.sym(+List<Game.Link>, anchors(us), anchors(ts), dressed_anchors(ts, Nil{})) :
            F.In(+List<Game.Link>, ls, L.subsets(_))
          m))), ok))

def works_normal(+r: R.Request, +n: Nat, +l: Game.Layout, e: Yes(works(r, n, l))) -> Yes(Msch.normal(l)):
  Pair.fst(Yes(Msch.normal(l)), Runs.runs(r, l, n), works_parts(r, n, l, e))

# The walk offers the tiles of every print.
def print_any(+w: Nat, +h: Nat, -c: Nat, +ts: +List<Game.Tile>, +ls: +List<Game.Link>,
  +ok: Yes(Msch.normal(Game.Layout{w, h, dressed(ts, ls)})), e: {L.total(ts) == c : Nat}) ->
    L.Any(w, h, [Nil{}], c, dressed(ts, Nil{})):
  +l = {Game.Layout{w, h, dressed(ts, ls)} : Game.Layout}
  (none_wires(ts),
    dressed_legal(w, h, c, ts, Nil{},
      undressed_legal(w, h, c, ts, ls,
        (%Equal.trans(Nat, P.cost_sum(dressed(ts, ls)), L.total(dressed(ts, ls)), c,
            Equal.sym(Nat, L.total(dressed(ts, ls)), P.cost_sum(dressed(ts, ls)), total_items(dressed(ts, ls))),
            Equal.trans(Nat, L.total(dressed(ts, ls)), L.total(ts), c, dressed_total(ts, ls), e)) :
           L.Legal(w, h, _, dressed(ts, ls))
         valid_legal(w, h, dressed(ts, ls), normal_placed(l, ok))))))

def no_print(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, -c: Nat, p: Print(r, n, w, h, c),
  none: @ts:+List<Game.Tile> -> L.Any(w, h, [Nil{}], c, ts) -> Yes(fine(Ask{r, n, w, h}, ts)) -> Empty) -> Empty:
  (+ts, +ls, m, +ok, e) = p
  none(dressed(ts, Nil{}),
    print_any(w, h, c, ts, ls, works_normal(r, n, Game.Layout{w, h, dressed(ts, ls)}, ok), e),
    print_fine(r, n, w, h, ts, ls, m, ok))

def answered(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, -c: Nat, s: Sweep(r, n, w, h, c)) ->
    G.decide(Print(r, n, w, h, c)):
  match s:
    case Inl{hit}:
      Inl{first_print(r, n, w, h, c, hit)}
    case Inr{none}:
      Inr{p => no_print(r, n, w, h, c, p, none)}

def positive(x: Nat, e: Yes(Nat.is_le(1n, x))) -> Yes(Nat.is_lt(0n, x)):
  match x:
    case 0n:
      e
    case 1n+p:
      {==}

# What a print must contain
# -------------------------
#
# A need is a kind of tile that every print has at least count of, and the cost
# and cells each takes. A limit is a kind it has at most `most` of. Both count
# tiles, so neither depends on tile order or links.

type Want is Data:
  Made{block: Game.Block}
  Belt{x: Nat, y: Nat}
  Low{axis: P.Axis}
  High{axis: P.Axis, side: Nat}
  Bent{}

type Need is Data:
  Need{want: Want, count: Nat, cost: Nat, area: Nat}

type Limit is Data:
  Limit{want: Want, most: Nat}

def same_block(b: Game.Block, c: Game.Block) -> Bool:
  match b c:
    case Game.Smelter{} Game.Smelter{}:
      True{}
    case Game.Conveyor{} Game.Conveyor{}:
      True{}
    case Game.Titanium{} Game.Titanium{}:
      True{}
    case Game.Node{} Game.Node{}:
      True{}
    case o p:
      False{}

def belt(b: Game.Block) -> Bool:
  match b:
    case Game.Smelter{}:
      False{}
    case Game.Conveyor{}:
      True{}
    case Game.Titanium{}:
      True{}
    case Game.Node{}:
      False{}

# Whether some turn of b at (x, y) is wanted.
def could(k: Want, +b: Game.Block, +x: Nat, +y: Nat) -> Bool:
  match k:
    case Made{c}:
      same_block(b, c)
    case Belt{i, j}:
      Bool.and(belt(b), Bool.and(Nat.is_eq(x, i), Nat.is_eq(y, j)))
    case Low{a}:
      Nat.is_eq(P.pick(a, x, y), 0n)
    case High{a, s}:
      Nat.is_eq(Nat.add(P.pick(a, x, y), Game.size(b)), s)
    case Bent{}:
      Bool.not(belt(b))

def facing(k: Want, r: Game.Rot) -> Bool:
  match k:
    case Made{c}:
      True{}
    case Belt{i, j}:
      east(r)
    case Low{a}:
      True{}
    case High{a, s}:
      True{}
    case Bent{}:
      Bool.not(east(r))

def meets(+k: Want, t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      Bool.and(facing(k, r), could(k, b, x, y))

def lit(b: Bool) -> Nat:
  match b:
    case True{}:
      1n
    case False{}:
      0n

def tally(ts: +List<Game.Tile>, +k: Want) -> Nat:
  match ts:
    case Nil{}:
      0n
    case t <> r:
      Nat.add(lit(meets(k, t)), tally(r, k))

def Turnless(k: Want) -> Data:
  match k:
    case Bent{}:
      Empty
    case o:
      Unit

def and_no(b: Bool) -> {False{} == Bool.and(b, False{}) : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def dress_meets(k: Want, -ls: +List<Game.Link>, t: Game.Tile, ok: Turnless(k)) ->
    {meets(k, dress(ls, t)) == meets(k, t) : Bool}:
  match k t:
    case Made{c} Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}
        case Game.Node{}:
          {==}
    case Belt{i, j} Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          and_no(east(r))
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}
        case Game.Node{}:
          and_no(east(r))
    case Low{a} Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}
        case Game.Node{}:
          {==}
    case High{a, s} Game.Tile{b, x, y, r, old}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}
        case Game.Node{}:
          {==}
    case Bent{} t:
      match ok:

def dressed_tally(ts: +List<Game.Tile>, +k: Want, +ls: +List<Game.Link>, +ok: Turnless(k)) ->
    {tally(dressed(ts, ls), k) == tally(ts, k) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      %dress_meets(k, ls, t, ok) : {tally(dressed(t <> r, ls), k) == Nat.add(lit(_), tally(r, k)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(lit(meets(k, dress(ls, t))), z), tally(dressed(r, ls), k), tally(r, k),
        dressed_tally(r, k, ls, ok))

def insert_tally(+t: Game.Tile, -xs: +List<Game.Tile>, ys: +List<Game.Tile>, +k: Want,
  i: L.Insert(t, xs, ys)) -> {tally(t <> xs, k) == tally(ys, k) : Nat}:
  match ys:
    case Nil{}:
      match i:
    case +y <> +r:
      match i:
        case Inl{(e, d)}:
          %e : {tally(_ <> xs, k) == tally(y <> r, k) : Nat}
          %d : {tally(y <> _, k) == tally(y <> r, k) : Nat}
          {==}
        case Inr{(+zs, e, j)}:
          %Equal.sym(+List<Game.Tile>, xs, y <> zs, e) : {tally(t <> _, k) == tally(y <> r, k) : Nat}
          %insert_tally(t, zs, r, k, j) : {tally(t <> y <> zs, k) == Nat.add(lit(meets(k, y)), _) : Nat}
          A.add_left_comm(lit(meets(k, t)), lit(meets(k, y)), tally(zs, k))

def perm_tally(xs: +List<Game.Tile>, +ys: +List<Game.Tile>, +k: Want, p: L.Perm(xs, ys)) ->
    {tally(xs, k) == tally(ys, k) : Nat}:
  match xs:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, ys, Nil{}, p) : {0n == tally(_, k) : Nat}
      {==}
    case +t <> +r:
      (+zs, i, q) = p
      Equal.trans(Nat, tally(t <> r, k), tally(t <> zs, k), tally(ys, k),
        Equal.cong(Nat, Nat, z => Nat.add(lit(meets(k, t)), z), tally(r, k), tally(zs, k), perm_tally(r, zs, k, q)),
        insert_tally(t, zs, ys, k, i))

def rejoin_tally(placed: +List<Game.Tile>, +ts: +List<Game.Tile>, +k: Want) ->
    {tally(F.rejoin(Game.Tile, placed, ts), k) == Nat.add(tally(placed, k), tally(ts, k)) : Nat}:
  match placed:
    case Nil{}:
      {==}
    case +u <> +p:
      Equal.trans(Nat, tally(F.rejoin(Game.Tile, p, u <> ts), k), Nat.add(tally(p, k), Nat.add(lit(meets(k, u)), tally(ts, k))),
        Nat.add(Nat.add(lit(meets(k, u)), tally(p, k)), tally(ts, k)), rejoin_tally(p, u <> ts, k),
        Equal.trans(Nat, Nat.add(tally(p, k), Nat.add(lit(meets(k, u)), tally(ts, k))),
          Nat.add(lit(meets(k, u)), Nat.add(tally(p, k), tally(ts, k))),
          Nat.add(Nat.add(lit(meets(k, u)), tally(p, k)), tally(ts, k)),
          A.add_left_comm(tally(p, k), lit(meets(k, u)), tally(ts, k)),
          Equal.sym(Nat, Nat.add(Nat.add(lit(meets(k, u)), tally(p, k)), tally(ts, k)),
            Nat.add(lit(meets(k, u)), Nat.add(tally(p, k), tally(ts, k))),
            A.add_assoc(lit(meets(k, u)), tally(p, k), tally(ts, k)))))

# A counted tile is the first or a later one.
def lit_or(b: Bool, -n: Nat, e: Yes(Nat.is_lt(0n, Nat.add(lit(b), n)))) -> Yes(b) | Yes(Nat.is_lt(0n, n)):
  match b:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{e}

def meets_could(+k: Want, -b: Game.Block, -x: Nat, -y: Nat, +r: Game.Rot, -ls: +List<Game.Link>,
  e: Yes(meets(k, Game.Tile{b, x, y, r, ls}))) -> Yes(could(k, b, x, y)):
  P.and_r(facing(k, r), could(k, b, x, y), e)

# Room for a wanted tile
# ----------------------

def fits_some(bs: +List<Game.Block>, +k: Want, +w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat,
  +x: Nat, +y: Nat) -> Bool:
  match bs:
    case Nil{}:
      False{}
    case +b <> r:
      L.or_else(if_so(could(k, b, x, y), u => L.allowed(w, h, placed, rem, L.plain(b, x, y))),
        u => fits_some(r, k, w, h, placed, rem, x, y))

def opens(+k: Want, +w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat, c: Game.Link) -> Bool:
  match c:
    case Game.Link{x, y}:
      fits_some(L.blocks(), k, w, h, placed, rem, x, y)

# Whether a wanted tile still fits at one of the cells left.
def open(cs: +List<Game.Link>, +k: Want, +w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case c <> more:
      L.or_else(opens(k, w, h, placed, rem, c), u => open(more, k, w, h, placed, rem))

def some_fits(bs: +List<Game.Block>, +k: Want, +w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat,
  +x: Nat, +y: Nat, +b: Game.Block, m: F.In(Game.Block, b, bs), +a: Yes(could(k, b, x, y)),
  +e: Yes(L.allowed(w, h, placed, rem, L.plain(b, x, y)))) -> Yes(fits_some(bs, k, w, h, placed, rem, x, y)):
  match bs:
    case Nil{}:
      match m:
    case +c <> +r:
      match m:
        case Inl{q}:
          L.or_first(if_so(could(k, c, x, y), u => L.allowed(w, h, placed, rem, L.plain(c, x, y))),
            u => fits_some(r, k, w, h, placed, rem, x, y),
            %Equal.sym(Game.Block, c, b, q) :
              Yes(if_so(could(k, _, x, y), u => L.allowed(w, h, placed, rem, L.plain(_, x, y))))
            if_both(could(k, b, x, y), u => L.allowed(w, h, placed, rem, L.plain(b, x, y)), a, e))
        case Inr{n}:
          L.or_next(if_so(could(k, c, x, y), u => L.allowed(w, h, placed, rem, L.plain(c, x, y))),
            u => fits_some(r, k, w, h, placed, rem, x, y), some_fits(r, k, w, h, placed, rem, x, y, b, n, a, e))

def meets_opens(+k: Want, +w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat, t: Game.Tile,
  s: Yes(meets(k, t)), a: Yes(L.allowed(w, h, placed, rem, t))) -> Yes(opens(k, w, h, placed, rem, L.at(t))):
  match t:
    case Game.Tile{+b, +x, +y, +r, +ls}:
      some_fits(L.blocks(), k, w, h, placed, rem, x, y, b, L.in_blocks(b), meets_could(k, b, x, y, r, ls, s),
        Equal.trans(Bool, L.allowed(w, h, placed, rem, L.plain(b, x, y)),
          L.allowed(w, h, placed, rem, Game.Tile{b, x, y, r, ls}), True{},
          L.allowed_plain(w, h, placed, rem, b, x, y, r, ls), a))

def or_both(b: Bool, -more: Unit -> Bool, e: Yes(b) | Yes(more(Unit{}))) -> Yes(L.or_else(b, more)):
  match e:
    case Inl{x}:
      L.or_first(b, more, x)
    case Inr{y}:
      L.or_next(b, more, y)

def open_here(+k: Want, +w: Nat, +h: Nat, -us: +List<+List<Game.Link>>, +new: +List<Game.Tile>,
  +old: +List<Game.Tile>, +rem: Nat, +cap: Nat, -c: Game.Link, +t: Game.Tile,
  -more: +List<Game.Link>, +le: Yes(Nat.is_le(rem, cap)),
  f: L.Fit(w, h, us, List.append(&2, Game.Tile, new, old), rem, c, t),
  s: Yes(meets(k, t)) | Yes(open(more, k, w, h, old, cap))) ->
    Yes(opens(k, w, h, old, cap, c)) | Yes(open(more, k, w, h, old, cap)):
  (e, ok, m) = f
  match s:
    case Inl{y}:
      Inl{%e : Yes(opens(k, w, h, old, cap, _))
        meets_opens(k, w, h, old, cap, t, y, L.allowed_older(w, h, new, old, rem, cap, t, le,
          L.allowed_in(w, h, List.append(&2, Game.Tile, new, old), rem, t, ok)))}
    case Inr{n}:
      Inr{n}

# As Layouts.later_open, for any want.
def later_open(cs: +List<Game.Link>, ts: +List<Game.Tile>, +k: Want, +w: Nat, +h: Nat,
  +us: +List<+List<Game.Link>>, +new: +List<Game.Tile>, +old: +List<Game.Tile>, +rem: Nat,
  +cap: Nat, +le: Yes(Nat.is_le(rem, cap)),
  g: L.Rest(cs, ts, w, h, us, List.append(&2, Game.Tile, new, old), rem), s: Yes(Nat.is_lt(0n, tally(ts, k)))) ->
    Yes(open(cs, k, w, h, old, cap)):
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          s
        case t <> r:
          match g:
    case +c <> +more:
      match ts:
        case Nil{}:
          Empty.absurd(Yes(open(c <> more, k, w, h, old, cap)), A.false_true(s))
        case +t <> +r:
          match g:
            case Inl{j}:
              or_both(opens(k, w, h, old, cap, c), u => open(more, k, w, h, old, cap),
                Inr{later_open(more, t <> r, k, w, h, us, new, old, rem, cap, le, j, s)})
            case Inr{(f, j)}:
              or_both(opens(k, w, h, old, cap, c), u => open(more, k, w, h, old, cap),
                open_here(k, w, h, us, new, old, rem, cap, c, t, more, le, f,
                  L.or_map(Yes(meets(k, t)), Yes(Nat.is_lt(0n, tally(r, k))), Yes(open(more, k, w, h, old, cap)),
                    lit_or(meets(k, t), tally(r, k), s),
                    z => later_open(more, r, k, w, h, us, t <> new, old, Nat.sub(rem, L.price(t)), cap,
                      A.le_trans(Nat.sub(rem, L.price(t)), rem, cap, L.sub_le(rem, L.price(t)), le), j, z))))

# When a walk is stuck
# --------------------

def met(ns: +List<Need>, +ts: +List<Game.Tile>) -> Bool:
  match ns:
    case Nil{}:
      True{}
    case Need{k, count, cost, area} <> r:
      Bool.and(Nat.is_le(count, tally(ts, k)), met(r, ts))

def kept(ls: +List<Limit>, +ts: +List<Game.Tile>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Limit{k, most} <> r:
      Bool.and(Nat.is_le(tally(ts, k), most), kept(r, ts))

# A bill in items or in cells.
type Side is Data:
  Money{}
  Space{}

def per(s: Side, cost: Nat, area: Nat) -> Nat:
  match s:
    case Money{}:
      cost
    case Space{}:
      area

# The bill of the tiles still missing.
def due(ns: +List<Need>, +s: Side, +placed: +List<Game.Tile>) -> Nat:
  match ns:
    case Nil{}:
      0n
    case Need{k, count, cost, area} <> r:
      Nat.add(Nat.mul(per(s, cost, area), Nat.sub(count, tally(placed, k))), due(r, s, placed))

def unmet(done: Bool, room: Unit -> Bool) -> Bool:
  match done:
    case True{}:
      False{}
    case False{}:
      Bool.not(room(Unit{}))

# Some need has no tile and no cell for one.
def lacking(ns: +List<Need>, +w: Nat, +h: Nat, +cs: +List<Game.Link>, +placed: +List<Game.Tile>, +rem: Nat) -> Bool:
  match ns:
    case Nil{}:
      False{}
    case Need{+k, count, cost, area} <> r:
      L.or_else(unmet(Nat.is_le(count, tally(placed, k)), u => open(cs, k, w, h, placed, rem)),
        u => lacking(r, w, h, cs, placed, rem))

def stuck(+ns: +List<Need>, ls: +List<Limit>, +w: Nat, +h: Nat, +cs: +List<Game.Link>, +placed: +List<Game.Tile>,
  +rem: Nat) -> Bool:
  L.or_else(Bool.not(kept(ls, placed)), u => L.or_else(Nat.is_lt(rem, due(ns, Money{}, placed)),
    u => lacking(ns, w, h, cs, placed, rem)))

def kept_placed(ls: +List<Limit>, +placed: +List<Game.Tile>, +ts: +List<Game.Tile>,
  +e: Yes(kept(ls, F.rejoin(Game.Tile, placed, ts)))) -> Yes(kept(ls, placed)):
  match ls:
    case Nil{}:
      {==}
    case Limit{+k, +most} <> +r:
      +all = F.rejoin(Game.Tile, placed, ts)
      P.and_i(Nat.is_le(tally(placed, k), most), kept(r, placed),
        A.le_trans(tally(placed, k), tally(all, k), most,
          (%Equal.sym(Nat, tally(all, k), Nat.add(tally(placed, k), tally(ts, k)), rejoin_tally(placed, ts, k)) :
             Yes(Nat.is_le(tally(placed, k), _))
           A.le_add_r(tally(placed, k), tally(ts, k))),
          P.and_l(Nat.is_le(tally(all, k), most), kept(r, all), e)),
        kept_placed(r, placed, ts, P.and_r(Nat.is_le(tally(all, k), most), kept(r, all), e)))

# What was needed and not placed is still to come.
def to_come(+c: Nat, +p: Nat, +t: Nat, e: Yes(Nat.is_le(c, Nat.add(p, t)))) -> Yes(Nat.is_le(Nat.sub(c, p), t)):
  match c p:
    case 0n _:
      A.zero_le(t)
    case 1n++c 0n:
      e
    case 1n++c 1n++p:
      to_come(c, p, t, e)

def come(+c: Nat, +placed: +List<Game.Tile>, +ts: +List<Game.Tile>, +k: Want,
  e: Yes(Nat.is_le(c, tally(F.rejoin(Game.Tile, placed, ts), k)))) ->
    Yes(Nat.is_le(Nat.sub(c, tally(placed, k)), tally(ts, k))):
  to_come(c, tally(placed, k), tally(ts, k),
    %rejoin_tally(placed, ts, k) : Yes(Nat.is_le(c, _))
    e)

# What the needs cost, or cover, over the tiles that meet them.
def sum_met(ns: +List<Need>, +s: Side, +ts: +List<Game.Tile>) -> Nat:
  match ns:
    case Nil{}:
      0n
    case Need{k, count, cost, area} <> r:
      Nat.add(Nat.mul(per(s, cost, area), tally(ts, k)), sum_met(r, s, ts))

def one_met(ns: +List<Need>, +s: Side, +t: Game.Tile) -> Nat:
  match ns:
    case Nil{}:
      0n
    case Need{k, count, cost, area} <> r:
      Nat.add(Nat.mul(per(s, cost, area), lit(meets(k, t))), one_met(r, s, t))

def swap_add(+a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {Nat.add(Nat.add(a, b), Nat.add(c, d)) == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(a, Nat.add(b, Nat.add(c, d))),
      A.add_assoc(a, b, Nat.add(c, d))) : {_ == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(a, c), Nat.add(b, d)), Nat.add(a, Nat.add(c, Nat.add(b, d))),
      A.add_assoc(a, c, Nat.add(b, d))) : {Nat.add(a, Nat.add(b, Nat.add(c, d))) == _ : Nat}
  Equal.cong(Nat, Nat, z => Nat.add(a, z), Nat.add(b, Nat.add(c, d)), Nat.add(c, Nat.add(b, d)), A.add_left_comm(b, c, d))

def sum_step(ns: +List<Need>, +s: Side, +t: Game.Tile, +r: +List<Game.Tile>) ->
    {sum_met(ns, s, t <> r) == Nat.add(one_met(ns, s, t), sum_met(ns, s, r)) : Nat}:
  match ns:
    case Nil{}:
      {==}
    case Need{+k, count, +cost, +area} <> +more:
      +p = per(s, cost, area)
      %Equal.sym(Nat, Nat.mul(p, Nat.add(lit(meets(k, t)), tally(r, k))),
          Nat.add(Nat.mul(p, lit(meets(k, t))), Nat.mul(p, tally(r, k))), A.mul_add(p, lit(meets(k, t)), tally(r, k))) :
        {Nat.add(_, sum_met(more, s, t <> r)) ==
          Nat.add(Nat.add(Nat.mul(p, lit(meets(k, t))), one_met(more, s, t)),
            Nat.add(Nat.mul(p, tally(r, k)), sum_met(more, s, r))) : Nat}
      %Equal.sym(Nat, sum_met(more, s, t <> r), Nat.add(one_met(more, s, t), sum_met(more, s, r)),
          sum_step(more, s, t, r)) :
        {Nat.add(Nat.add(Nat.mul(p, lit(meets(k, t))), Nat.mul(p, tally(r, k))), _) ==
          Nat.add(Nat.add(Nat.mul(p, lit(meets(k, t))), one_met(more, s, t)),
            Nat.add(Nat.mul(p, tally(r, k)), sum_met(more, s, r))) : Nat}
      swap_add(Nat.mul(p, lit(meets(k, t))), Nat.mul(p, tally(r, k)), one_met(more, s, t), sum_met(more, s, r))

def due_sum(ns: +List<Need>, +s: Side, +placed: +List<Game.Tile>, +ts: +List<Game.Tile>,
  +e: Yes(met(ns, F.rejoin(Game.Tile, placed, ts)))) -> Yes(Nat.is_le(due(ns, s, placed), sum_met(ns, s, ts))):
  match ns:
    case Nil{}:
      {==}
    case Need{+k, +count, +cost, +area} <> +r:
      +all = F.rejoin(Game.Tile, placed, ts)
      +p = per(s, cost, area)
      A.add_le_add(Nat.mul(p, Nat.sub(count, tally(placed, k))), Nat.mul(p, tally(ts, k)),
        due(r, s, placed), sum_met(r, s, ts),
        A.mul_le_mul_l(p, Nat.sub(count, tally(placed, k)), tally(ts, k),
          come(count, placed, ts, k, P.and_l(Nat.is_le(count, tally(all, k)), met(r, all), e))),
        due_sum(r, s, placed, ts, P.and_r(Nat.is_le(count, tally(all, k)), met(r, all), e)))

def not_both(-b: Bool, no: Yes(Bool.not(b)), yes: Yes(b)) -> Empty:
  A.false_true(%yes : Yes(Bool.not(_)); no)

def room_met(done: Bool, -room: Unit -> Bool, e: Yes(unmet(done, room)), open: {done == False{} : Bool} -> Yes(room(Unit{}))) ->
    Empty:
  match done:
    case True{}:
      A.false_true(e)
    case False{}:
      not_both(room(Unit{}), e, open({==}))

# A need short of its count has a tile ahead.
def ahead(+c: Nat, +p: Nat, +t: Nat, e: Yes(Nat.is_le(c, Nat.add(p, t))), short: {Nat.is_le(c, p) == False{} : Bool}) ->
    Yes(Nat.is_lt(0n, t)):
  match t:
    case 0n:
      Empty.absurd(Yes(Nat.is_lt(0n, 0n)), F.clash(Nat.is_le(c, p), short,
        %A.add_zero(p) : Yes(Nat.is_le(c, _))
        e))
    case 1n+q:
      {==}

def lacking_next(+k: Want, +count: Nat, -r: +List<Need>, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>,
  +cs: +List<Game.Link>, +ts: +List<Game.Tile>, +placed: +List<Game.Tile>, +rem: Nat,
  g: L.Rest(cs, ts, w, h, us, placed, rem),
  e: Yes(Bool.and(Nat.is_le(count, tally(F.rejoin(Game.Tile, placed, ts), k)), met(r, F.rejoin(Game.Tile, placed, ts)))),
  x: Yes(unmet(Nat.is_le(count, tally(placed, k)), u => open(cs, k, w, h, placed, rem))) |
    Yes(lacking(r, w, h, cs, placed, rem)),
  more: L.Rest(cs, ts, w, h, us, placed, rem) -> Yes(lacking(r, w, h, cs, placed, rem)) -> Empty) -> Empty:
  match x:
    case Inl{y}:
      room_met(Nat.is_le(count, tally(placed, k)), u => open(cs, k, w, h, placed, rem), y,
        no => later_open(cs, ts, k, w, h, us, Nil{}, placed, rem, rem, A.le_refl(rem), g,
          ahead(count, tally(placed, k), tally(ts, k),
            (%rejoin_tally(placed, ts, k) : Yes(Nat.is_le(count, _))
             P.and_l(Nat.is_le(count, tally(F.rejoin(Game.Tile, placed, ts), k)),
               met(r, F.rejoin(Game.Tile, placed, ts)), e)), no)))
    case Inr{y}:
      more(g, y)

def lacking_none(ns: +List<Need>, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +cs: +List<Game.Link>,
  +ts: +List<Game.Tile>, +placed: +List<Game.Tile>, +rem: Nat,
  g: L.Rest(cs, ts, w, h, us, placed, rem), +e: Yes(met(ns, F.rejoin(Game.Tile, placed, ts))),
  x: Yes(lacking(ns, w, h, cs, placed, rem))) -> Empty:
  match ns:
    case Nil{}:
      A.false_true(x)
    case Need{+k, +count, +cost, +area} <> +r:
      +all = F.rejoin(Game.Tile, placed, ts)
      lacking_next(k, count, r, w, h, us, cs, ts, placed, rem, g, e,
        L.or_cases(unmet(Nat.is_le(count, tally(placed, k)), u => open(cs, k, w, h, placed, rem)),
          u => lacking(r, w, h, cs, placed, rem), x),
        g => y => lacking_none(r, w, h, us, cs, ts, placed, rem, g,
          P.and_r(Nat.is_le(count, tally(all, k)), met(r, all), e), y))
# The needs of every print
# ------------------------

def box_needs(+w: Nat, +h: Nat) -> +List<Need>:
  [Need{High{P.X{}, w}, 1n, 0n, 0n}, Need{High{P.Y{}, h}, 1n, 0n, 0n},
    Need{Low{P.X{}}, 1n, 0n, 0n}, Need{Low{P.Y{}}, 1n, 0n, 0n}]

# For silicon: the two ports on the west edge, the one on the east edge, the
# smelters and their node.
def silicon_needs(+crew: Nat, +w: Nat, +h: Nat) -> +List<Need>:
  Need{Belt{0n, 0n}, 1n, 1n, 1n} <> Need{Belt{0n, 1n}, 1n, 1n, 1n} <> Need{Belt{Nat.sub(w, 1n), 0n}, 1n, 1n, 1n} <>
    Need{Made{Game.Smelter{}}, crew, 55n, 4n} <> Need{Made{Game.Node{}}, 1n, 8n, 1n} <> box_needs(w, h)

def lit_small(b: Bool) -> Yes(Nat.is_le(lit(b), 1n)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def tile_area(t: Game.Tile) -> Nat:
  match t:
    case Game.Tile{+b, x, y, r, ls}:
      Nat.mul(Game.size(b), Game.size(b))

# No tile meets two priced needs, so its price covers what it meets.
def one_belt(+x: Nat, +y: Nat, +v: Nat) ->
    Yes(Nat.is_le(Nat.add(lit(Bool.and(Nat.is_eq(x, 0n), Nat.is_eq(y, 0n))),
      Nat.add(lit(Bool.and(Nat.is_eq(x, 0n), Nat.is_eq(y, 1n))), lit(Bool.and(Nat.is_eq(x, 1n+v), Nat.is_eq(y, 0n))))), 1n)):
  match x y:
    case 0n 0n:
      {==}
    case 0n 1n+0n:
      {==}
    case 0n 2n+q:
      {==}
    case 1n++p 0n:
      lit_small(Bool.and(Nat.is_eq(p, v), True{}))
    case 1n++p 1n++q:
      %and_no(Nat.is_eq(p, v)) : Yes(Nat.is_le(lit(_), 1n))
      {==}

def three(a: Bool, b: Bool, c: Bool, e: Yes(Nat.is_le(Nat.add(lit(a), Nat.add(lit(b), lit(c))), 1n))) ->
    Yes(Nat.is_le(Nat.add(Nat.mul(1n, lit(a)), Nat.add(Nat.mul(1n, lit(b)), Nat.add(Nat.mul(1n, lit(c)), 0n))), 1n)):
  match a b c:
    case False{} False{} False{}:
      e
    case False{} False{} True{}:
      e
    case False{} True{} False{}:
      e
    case False{} True{} True{}:
      e
    case True{} False{} False{}:
      e
    case True{} False{} True{}:
      e
    case True{} True{} False{}:
      e
    case True{} True{} True{}:
      e

def belt_bill(+x: Nat, +y: Nat, r: Game.Rot, +v: Nat) ->
    Yes(Nat.is_le(Nat.add(Nat.mul(1n, lit(Bool.and(east(r), Bool.and(Nat.is_eq(x, 0n), Nat.is_eq(y, 0n))))),
      Nat.add(Nat.mul(1n, lit(Bool.and(east(r), Bool.and(Nat.is_eq(x, 0n), Nat.is_eq(y, 1n))))),
        Nat.add(Nat.mul(1n, lit(Bool.and(east(r), Bool.and(Nat.is_eq(x, 1n+v), Nat.is_eq(y, 0n))))), 0n))), 1n)):
  match r:
    case Game.East{}:
      three(Bool.and(Nat.is_eq(x, 0n), Nat.is_eq(y, 0n)), Bool.and(Nat.is_eq(x, 0n), Nat.is_eq(y, 1n)),
        Bool.and(Nat.is_eq(x, 1n+v), Nat.is_eq(y, 0n)), one_belt(x, y, v))
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def price_of(s: Side, t: Game.Tile) -> Nat:
  match s:
    case Money{}:
      L.price(t)
    case Space{}:
      tile_area(t)

def no_belts(b: Bool, +n: Nat) ->
    Yes(Nat.is_le(Nat.add(Nat.mul(1n, lit(Bool.and(b, False{}))), Nat.add(Nat.mul(1n, lit(Bool.and(b, False{}))),
      Nat.add(Nat.mul(1n, lit(Bool.and(b, False{}))), n))), n)):
  match b:
    case True{}:
      A.le_refl(n)
    case False{}:
      A.le_refl(n)

def fair(s: Side, t: Game.Tile, +crew: Nat, +v: Nat, +h: Nat) ->
    Yes(Nat.is_le(one_met(silicon_needs(crew, 2n+v, h), s, t), price_of(s, t))):
  match s t:
    case Money{} Game.Tile{Game.Smelter{}, x, y, r, ls}:
      no_belts(east(r), 55n)
    case Money{} Game.Tile{Game.Conveyor{}, x, y, r, ls}:
      belt_bill(x, y, r, v)
    case Money{} Game.Tile{Game.Titanium{}, +x, +y, +r, ls}:
      A.le_trans(one_met(silicon_needs(crew, 2n+v, h), Money{}, Game.Tile{Game.Titanium{}, x, y, r, ls}), 1n, 3n,
        belt_bill(x, y, r, v), {==})
    case Money{} Game.Tile{Game.Node{}, x, y, r, ls}:
      no_belts(east(r), 8n)
    case Space{} Game.Tile{Game.Smelter{}, x, y, r, ls}:
      no_belts(east(r), 4n)
    case Space{} Game.Tile{Game.Conveyor{}, x, y, r, ls}:
      belt_bill(x, y, r, v)
    case Space{} Game.Tile{Game.Titanium{}, x, y, r, ls}:
      belt_bill(x, y, r, v)
    case Space{} Game.Tile{Game.Node{}, x, y, r, ls}:
      no_belts(east(r), 1n)

def whole(ts: +List<Game.Tile>, +s: Side) -> Nat:
  match ts:
    case Nil{}:
      0n
    case t <> r:
      Nat.add(price_of(s, t), whole(r, s))

def fair_sum(ts: +List<Game.Tile>, +s: Side, +crew: Nat, +v: Nat, +h: Nat) ->
    Yes(Nat.is_le(sum_met(silicon_needs(crew, 2n+v, h), s, ts), whole(ts, s))):
  match ts:
    case Nil{}:
      match s:
        case Money{}:
          {==}
        case Space{}:
          {==}
    case +t <> +r:
      +ns = silicon_needs(crew, 2n+v, h)
      %Equal.sym(Nat, sum_met(ns, s, t <> r), Nat.add(one_met(ns, s, t), sum_met(ns, s, r)), sum_step(ns, s, t, r)) :
        Yes(Nat.is_le(_, Nat.add(price_of(s, t), whole(r, s))))
      A.add_le_add(one_met(ns, s, t), price_of(s, t), sum_met(ns, s, r), whole(r, s), fair(s, t, crew, v, h),
        fair_sum(r, s, crew, v, h))

def whole_total(ts: +List<Game.Tile>) -> {whole(ts, Money{}) == L.total(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      Equal.cong(Nat, Nat, z => Nat.add(L.price(t), z), whole(r, Money{}), L.total(r), whole_total(r))

def tile_square(t: Game.Tile) -> {tile_area(t) == Nat.mul(P.extent(t), P.extent(t)) : Nat}:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      {==}

def whole_area(ts: +List<Game.Tile>) -> {whole(ts, Space{}) == P.area_sum(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      %tile_square(t) : {Nat.add(tile_area(t), whole(r, Space{})) == Nat.add(_, P.area_sum(r)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(tile_area(t), z), whole(r, Space{}), P.area_sum(r), whole_area(r))

# The box of a normal layout touches all four of its sides.
def lit_first(-b: Bool, +n: Nat, e: Yes(b)) -> Yes(Nat.is_le(1n, Nat.add(lit(b), n))):
  %Equal.sym(Bool, b, True{}, e) : Yes(Nat.is_le(1n, Nat.add(lit(_), n)))
  A.zero_le(n)

def lit_later(+b: Bool, +n: Nat, e: Yes(Nat.is_le(1n, n))) -> Yes(Nat.is_le(1n, Nat.add(lit(b), n))):
  A.le_trans(1n, n, Nat.add(lit(b), n), e, A.le_add_l(lit(b), n))

def counted(-t: Game.Tile, ts: +List<Game.Tile>, +k: Want, m: P.Has(t, ts), +e: Yes(meets(k, t))) ->
    Yes(Nat.is_le(1n, tally(ts, k))):
  match ts:
    case Nil{}:
      match m:
    case +u <> +r:
      match m:
        case Inl{q}:
          lit_first(meets(k, u), tally(r, k), %q : Yes(meets(k, _)); e)
        case Inr{n}:
          lit_later(meets(k, u), tally(r, k), counted(t, r, k, n, e))

def low_meets(t: Game.Tile, +a: P.Axis, e: {P.pos(a, t) == 0n : Nat}) -> Yes(meets(Low{a}, t)):
  match t:
    case Game.Tile{b, +x, +y, r, ls}:
      A.is_eq_of_eq(P.pick(a, x, y), 0n, e)

def high_meets(t: Game.Tile, +a: P.Axis, +s: Nat, e: {P.edge(a, t) == s : Nat}) -> Yes(meets(High{a, s}, t)):
  match t:
    case Game.Tile{+b, +x, +y, r, ls}:
      A.is_eq_of_eq(Nat.add(P.pick(a, x, y), Game.size(b)), s, e)

def touches_low(+ts: +List<Game.Tile>, +a: P.Axis, x: P.LowTouch(ts, a, 0n)) -> Yes(Nat.is_le(1n, tally(ts, Low{a}))):
  (+t, m, e) = x
  counted(t, ts, Low{a}, m, low_meets(t, a, e))

def touches_high(+ts: +List<Game.Tile>, +a: P.Axis, +s: Nat, x: P.HighTouch(ts, a, s)) ->
    Yes(Nat.is_le(1n, tally(ts, High{a, s}))):
  (+t, m, e) = x
  counted(t, ts, High{a, s}, m, high_meets(t, a, s, e))

def low_side(+ts: +List<Game.Tile>, +a: P.Axis, +f: Yes(P.filled(ts)), e: {P.low(ts, a) == 0n : Nat}) ->
    Yes(Nat.is_le(1n, tally(ts, Low{a}))):
  touches_low(ts, a, %e : P.LowTouch(ts, a, _); P.low_touch(ts, a, f))

def high_side(+ts: +List<Game.Tile>, +a: P.Axis, +s: Nat, +f: Yes(P.filled(ts)), +e: {P.low(ts, a) == 0n : Nat},
  +d: {s == P.span(ts, a) : Nat}) -> Yes(Nat.is_le(1n, tally(ts, High{a, s}))):
  touches_high(ts, a, s,
    %Equal.trans(Nat, P.high(ts, a), Nat.sub(P.high(ts, a), 0n), s,
        Equal.sym(Nat, Nat.sub(P.high(ts, a), 0n), P.high(ts, a), P.sub_zero(P.high(ts, a))),
        Equal.trans(Nat, Nat.sub(P.high(ts, a), 0n), P.span(ts, a), s,
          (%e : {Nat.sub(P.high(ts, a), _) == P.span(ts, a) : Nat}; {==}),
          Equal.sym(Nat, s, P.span(ts, a), d))) : P.HighTouch(ts, a, _)
    P.high_touch(ts, a, f))

def four(-a: Bool, -b: Bool, -c: Bool, -d: Bool, x: Yes(a), y: Yes(b), z: Yes(c), w: Yes(d)) ->
    Yes(Bool.and(a, Bool.and(b, Bool.and(c, Bool.and(d, True{}))))):
  %Equal.sym(Bool, a, True{}, x) : Yes(Bool.and(_, Bool.and(b, Bool.and(c, Bool.and(d, True{})))))
  %Equal.sym(Bool, b, True{}, y) : Yes(Bool.and(_, Bool.and(c, Bool.and(d, True{}))))
  %Equal.sym(Bool, c, True{}, z) : Yes(Bool.and(_, Bool.and(d, True{})))
  %Equal.sym(Bool, d, True{}, w) : Yes(Bool.and(_, True{}))
  {==}

def low_pick(+ts: +List<Game.Tile>, a: P.Axis, x: Yes(Nat.is_eq(P.low(ts, P.X{}), 0n)),
  y: Yes(Nat.is_eq(P.low(ts, P.Y{}), 0n))) -> {P.low(ts, a) == 0n : Nat}:
  match a:
    case P.X{}:
      A.eq_of_is_eq(P.low(ts, P.X{}), 0n, x)
    case P.Y{}:
      A.eq_of_is_eq(P.low(ts, P.Y{}), 0n, y)

def tight_low(+l: Game.Layout, a: P.Axis, +e: Yes(Msch.tight(l))) -> {P.low(P.tiles(l), a) == 0n : Nat}:
  +x = Nat.is_eq(P.low(P.tiles(l), P.X{}), 0n)
  +y = Nat.is_eq(P.low(P.tiles(l), P.Y{}), 0n)
  +s = Nat.is_eq(P.header(P.X{}, l), P.w(l))
  +t = Nat.is_eq(P.header(P.Y{}, l), P.h(l))
  +lows = {P.and_r(t, Bool.and(x, y), P.and_r(s, Bool.and(t, Bool.and(x, y)), e)) : Yes(Bool.and(x, y))}
  low_pick(P.tiles(l), a, P.and_l(x, y, lows), P.and_r(x, y, lows))

def box_met(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +e: Yes(Msch.normal(Game.Layout{w, h, ts}))) ->
    Yes(met(box_needs(w, h), ts)):
  +l = {Game.Layout{w, h, ts} : Game.Layout}
  +f = {P.valid_filled(l, normal_placed(l, e)) : Yes(P.filled(ts))}
  +t = {normal_tight(l, e) : Yes(Msch.tight(l))}
  four(Nat.is_le(1n, tally(ts, High{P.X{}, w})), Nat.is_le(1n, tally(ts, High{P.Y{}, h})),
    Nat.is_le(1n, tally(ts, Low{P.X{}})), Nat.is_le(1n, tally(ts, Low{P.Y{}})),
    high_side(ts, P.X{}, w, f, tight_low(l, P.X{}, t), tight_wide(l, t)),
    high_side(ts, P.Y{}, h, f, tight_low(l, P.Y{}, t), tight_high(l, t)),
    low_side(ts, P.X{}, f, tight_low(l, P.X{}, t)), low_side(ts, P.Y{}, f, tight_low(l, P.Y{}, t)))
# What silicon takes
# ------------------

def wanted(r: R.Request) -> R.Rate:
  match r:
    case R.Request{want, coal, sand}:
      want

def silicon(r: R.Request) -> Bool:
  Nat.is_lt(0n, R.num(wanted(r)))

def more_than(+p: Nat, +c: Nat, e: I.covers(Nat.mul(1n+p, 1n+c), c)) -> Empty:
  C.le_clash(c, C.le_trans(1n+c, Nat.mul(1n+p, 1n+c), c, I.base(1n+c, Nat.mul(p, 1n+c)), e))

def never_enough(w: R.Rate, +c: Nat, some: Yes(Nat.is_lt(0n, R.num(w))),
  e: I.covers(Nat.mul(R.num(R.per_tick(w)), 1n+c), c)) -> Empty:
  match w:
    case R.Rate{n, p}:
      match n:
        case 0n:
          A.false_true(some)
        case 1n++m:
          more_than(m, c, e)

def barren_none(r: R.Request, +l: Game.Layout, +n: Nat, some: Yes(silicon(r)), none: Same.Barren(r, l, n),
  ok: Same.Delivers(r, l, n)) -> Empty:
  match r:
    case R.Request{+w, +c, +s}:
      (+slack, holds) = ok
      never_enough(w, slack, some,
        Same.nothing_wanted(R.num(R.per_tick(w)), R.den(R.per_tick(w)), n, 1n+slack, slack,
          M.init(Runs.job(R.Request{w, c, s}, l, n)), none(1n+slack), holds(1n+slack)))

# A print that makes silicon passes the trial.
def tried_out(+r: R.Request, +l: Game.Layout, +n: Nat, some: Yes(silicon(r)), run: Runs.runs(r, l, n),
  b: Bool, +e: {M.trial(l) == b : Bool}) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), barren_none(r, l, n, some, Same.rejected(r, l, n, e), Same.silicon_part(r, l, n, run)))

def nodes_tally(ts: +List<Game.Tile>) -> {M.count_nodes(ts) == tally(ts, Made{Game.Node{}}) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, rest}:
      nodes_tally(rest)
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, rest}:
      nodes_tally(rest)
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, rest}:
      nodes_tally(rest)
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, rest}:
      A.succ_cong(M.count_nodes(rest), tally(rest, Made{Game.Node{}}), nodes_tally(rest))

def smelters_tally(ts: +List<Game.Tile>) -> {M.count_smelters(ts) == tally(ts, Made{Game.Smelter{}}) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, rest}:
      A.succ_cong(M.count_smelters(rest), tally(rest, Made{Game.Smelter{}}), smelters_tally(rest))
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, rest}:
      smelters_tally(rest)
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, rest}:
      smelters_tally(rest)
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, rest}:
      smelters_tally(rest)

# The machine's box of a layout that touches its sides is the header's.
def low_of(a: P.Axis, b: M.Box) -> Nat:
  match b:
    case M.Box{l, d, r}:
      P.pick(a, l, d)

def right_of(b: M.Box) -> Nat:
  match b:
    case M.Box{l, d, r}:
      r

def pick_min(a: P.Axis, +l: Nat, +x: Nat, +d: Nat, +y: Nat) ->
    {P.pick(a, Nat.min(l, x), Nat.min(d, y)) == Nat.min(P.pick(a, l, d), P.pick(a, x, y)) : Nat}:
  match a:
    case P.X{}:
      {==}
    case P.Y{}:
      {==}

def box_low(ts: +List<Game.Tile>, +a: P.Axis, +l: Nat, +d: Nat, +r: Nat) ->
    Yes(Nat.is_le(low_of(a, M.box(ts, M.Box{l, d, r})), P.pick(a, l, d))):
  match ts:
    case Nil{}:
      A.le_refl(P.pick(a, l, d))
    case Con{Game.Tile{+t, +x, +y, o, ls}, +rest}:
      +b = M.box(rest, M.Box{Nat.min(l, x), Nat.min(d, y), Nat.max(r, Nat.sub(Nat.add(x, Game.size(t)), 1n))})
      A.le_trans(low_of(a, b), P.pick(a, Nat.min(l, x), Nat.min(d, y)), P.pick(a, l, d),
        box_low(rest, a, Nat.min(l, x), Nat.min(d, y), Nat.max(r, Nat.sub(Nat.add(x, Game.size(t)), 1n))),
        %Equal.sym(Nat, P.pick(a, Nat.min(l, x), Nat.min(d, y)), Nat.min(P.pick(a, l, d), P.pick(a, x, y)),
            pick_min(a, l, x, d, y)) : Yes(Nat.is_le(_, P.pick(a, l, d)))
        P.min_le_l(P.pick(a, l, d), P.pick(a, x, y)))

def low_here(+a: P.Axis, +l: Nat, +x: Nat, +d: Nat, +y: Nat, +v: Nat,
  below: Yes(Nat.is_le(v, P.pick(a, Nat.min(l, x), Nat.min(d, y)))), e: Yes(Nat.is_eq(P.pick(a, x, y), 0n))) ->
    Yes(Nat.is_le(v, 0n)):
  A.le_trans(v, P.pick(a, Nat.min(l, x), Nat.min(d, y)), 0n, below,
    %Equal.sym(Nat, P.pick(a, Nat.min(l, x), Nat.min(d, y)), Nat.min(P.pick(a, l, d), P.pick(a, x, y)),
        pick_min(a, l, x, d, y)) : Yes(Nat.is_le(_, 0n))
    %A.eq_of_is_eq(P.pick(a, x, y), 0n, e) : Yes(Nat.is_le(Nat.min(P.pick(a, l, d), P.pick(a, x, y)), _))
    P.min_le_r(P.pick(a, l, d), P.pick(a, x, y)))

def either(-X: Type, -Y: Type, -Z: Type, m: X | Y, f: X -> Z, g: Y -> Z) -> Z:
  match m:
    case Inl{x}:
      f(x)
    case Inr{y}:
      g(y)

def box_floor(ts: +List<Game.Tile>, +a: P.Axis, +l: Nat, +d: Nat, +r: Nat,
  e: Yes(Nat.is_lt(0n, tally(ts, Low{a})))) -> Yes(Nat.is_le(low_of(a, M.box(ts, M.Box{l, d, r})), 0n)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(P.pick(a, l, d), 0n)), A.false_true(e))
    case Con{Game.Tile{+t, +x, +y, +o, +ls}, +rest}:
      +r2 = Nat.max(r, Nat.sub(Nat.add(x, Game.size(t)), 1n))
      either(Yes(Nat.is_eq(P.pick(a, x, y), 0n)), Yes(Nat.is_lt(0n, tally(rest, Low{a}))),
        Yes(Nat.is_le(low_of(a, M.box(rest, M.Box{Nat.min(l, x), Nat.min(d, y), r2})), 0n)),
        lit_or(Nat.is_eq(P.pick(a, x, y), 0n), tally(rest, Low{a}), e),
        z => low_here(a, l, x, d, y, low_of(a, M.box(rest, M.Box{Nat.min(l, x), Nat.min(d, y), r2})),
          box_low(rest, a, Nat.min(l, x), Nat.min(d, y), r2), z),
        z => box_floor(rest, a, Nat.min(l, x), Nat.min(d, y), r2, z))

def box_right(ts: +List<Game.Tile>, +l: Nat, +d: Nat, +r: Nat) ->
    Yes(Nat.is_le(r, right_of(M.box(ts, M.Box{l, d, r})))):
  match ts:
    case Nil{}:
      A.le_refl(r)
    case Con{Game.Tile{+t, +x, +y, o, ls}, +rest}:
      +s = Nat.sub(Nat.add(x, Game.size(t)), 1n)
      A.le_trans(r, Nat.max(r, s), right_of(M.box(rest, M.Box{Nat.min(l, x), Nat.min(d, y), Nat.max(r, s)})),
        P.max_ge_l(r, s), box_right(rest, Nat.min(l, x), Nat.min(d, y), Nat.max(r, s)))

def right_here(+r: Nat, +s: Nat, +w: Nat, +v: Nat, below: Yes(Nat.is_le(Nat.max(r, Nat.sub(s, 1n)), v)),
  e: Yes(Nat.is_eq(s, w))) -> Yes(Nat.is_le(Nat.sub(w, 1n), v)):
  %A.eq_of_is_eq(s, w, e) : Yes(Nat.is_le(Nat.sub(_, 1n), v))
  A.le_trans(Nat.sub(s, 1n), Nat.max(r, Nat.sub(s, 1n)), v, P.max_ge_r(r, Nat.sub(s, 1n)), below)

def box_reach(ts: +List<Game.Tile>, +w: Nat, +l: Nat, +d: Nat, +r: Nat,
  e: Yes(Nat.is_lt(0n, tally(ts, High{P.X{}, w})))) -> Yes(Nat.is_le(Nat.sub(w, 1n), right_of(M.box(ts, M.Box{l, d, r})))):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(Nat.sub(w, 1n), r)), A.false_true(e))
    case Con{Game.Tile{+t, +x, +y, +o, +ls}, +rest}:
      +s = Nat.add(x, Game.size(t))
      +v = right_of(M.box(rest, M.Box{Nat.min(l, x), Nat.min(d, y), Nat.max(r, Nat.sub(s, 1n))}))
      either(Yes(Nat.is_eq(s, w)), Yes(Nat.is_lt(0n, tally(rest, High{P.X{}, w}))), Yes(Nat.is_le(Nat.sub(w, 1n), v)),
        lit_or(Nat.is_eq(s, w), tally(rest, High{P.X{}, w}), e),
        z => right_here(r, s, w, v, box_right(rest, Nat.min(l, x), Nat.min(d, y), Nat.max(r, Nat.sub(s, 1n))), z),
        z => box_reach(rest, w, Nat.min(l, x), Nat.min(d, y), Nat.max(r, Nat.sub(s, 1n)), z))

def less_one(+a: Nat, +b: Nat, e: Yes(Nat.is_le(a, b))) -> Yes(Nat.is_le(Nat.sub(a, 1n), Nat.sub(b, 1n))):
  match a b:
    case 0n _:
      A.zero_le(Nat.sub(b, 1n))
    case 1n++p 0n:
      Empty.absurd(Yes(Nat.is_le(Nat.sub(1n+p, 1n), 0n)), A.false_true(e))
    case 1n++p 1n++q:
      %Equal.sym(Nat, Nat.sub(p, 0n), p, P.sub_zero(p)) : Yes(Nat.is_le(_, Nat.sub(q, 0n)))
      %Equal.sym(Nat, Nat.sub(q, 0n), q, P.sub_zero(q)) : Yes(Nat.is_le(p, _))
      e

def box_roof(ts: +List<Game.Tile>, +w: Nat, +l: Nat, +d: Nat, +r: Nat, +f: Yes(P.roof(ts, P.X{}, w)),
  e: Yes(Nat.is_le(r, Nat.sub(w, 1n)))) -> Yes(Nat.is_le(right_of(M.box(ts, M.Box{l, d, r})), Nat.sub(w, 1n))):
  match ts:
    case Nil{}:
      e
    case Con{Game.Tile{+t, +x, +y, o, ls}, +rest}:
      +s = Nat.add(x, Game.size(t))
      box_roof(rest, w, Nat.min(l, x), Nat.min(d, y), Nat.max(r, Nat.sub(s, 1n)),
        P.and_r(Nat.is_le(s, w), P.roof(rest, P.X{}, w), f),
        P.max_le(r, Nat.sub(s, 1n), Nat.sub(w, 1n), e,
          less_one(s, w, P.and_l(Nat.is_le(s, w), P.roof(rest, P.X{}, w), f))))

# Starting from the first tile is starting a fold over all of them.
def start_low(ts: +List<Game.Tile>, +a: P.Axis, +e: Yes(Nat.is_lt(0n, tally(ts, Low{a})))) ->
    {low_of(a, M.box_of(ts)) == 0n : Nat}:
  match ts:
    case Nil{}:
      Empty.absurd({low_of(a, M.Box{0n, 0n, 0n}) == 0n : Nat}, A.false_true(e))
    case Con{Game.Tile{+t, +x, +y, +o, +ls}, +rest}:
      +b = {M.Box{x, y, Nat.sub(Nat.add(x, Game.size(t)), 1n)} : M.Box}
      A.le_zero(low_of(a, M.box(rest, b)),
        either(Yes(Nat.is_eq(P.pick(a, x, y), 0n)), Yes(Nat.is_lt(0n, tally(rest, Low{a}))),
          Yes(Nat.is_le(low_of(a, M.box(rest, b)), 0n)),
          lit_or(Nat.is_eq(P.pick(a, x, y), 0n), tally(rest, Low{a}), e),
          z => (%A.eq_of_is_eq(P.pick(a, x, y), 0n, z) : Yes(Nat.is_le(low_of(a, M.box(rest, b)), _))
                box_low(rest, a, x, y, Nat.sub(Nat.add(x, Game.size(t)), 1n))),
          z => box_floor(rest, a, x, y, Nat.sub(Nat.add(x, Game.size(t)), 1n), z)))

def start_right(ts: +List<Game.Tile>, +w: Nat, +e: Yes(Nat.is_lt(0n, tally(ts, High{P.X{}, w}))),
  +f: Yes(P.roof(ts, P.X{}, w))) -> {right_of(M.box_of(ts)) == Nat.sub(w, 1n) : Nat}:
  match ts:
    case Nil{}:
      Empty.absurd({0n == Nat.sub(w, 1n) : Nat}, A.false_true(e))
    case Con{Game.Tile{+t, +x, +y, +o, +ls}, +rest}:
      +s = Nat.add(x, Game.size(t))
      +v = right_of(M.box(rest, M.Box{x, y, Nat.sub(s, 1n)}))
      A.le_antisym(v, Nat.sub(w, 1n),
        box_roof(rest, w, x, y, Nat.sub(s, 1n), P.and_r(Nat.is_le(s, w), P.roof(rest, P.X{}, w), f),
          less_one(s, w, P.and_l(Nat.is_le(s, w), P.roof(rest, P.X{}, w), f))),
        either(Yes(Nat.is_eq(s, w)), Yes(Nat.is_lt(0n, tally(rest, High{P.X{}, w}))), Yes(Nat.is_le(Nat.sub(w, 1n), v)),
          lit_or(Nat.is_eq(s, w), tally(rest, High{P.X{}, w}), e),
          z => (%A.eq_of_is_eq(s, w, z) : Yes(Nat.is_le(Nat.sub(_, 1n), v))
                box_right(rest, x, y, Nat.sub(s, 1n))),
          z => box_reach(rest, w, x, y, Nat.sub(s, 1n), z)))
# The ports are belts at the corners
# ----------------------------------

def inside_one(+x: Nat, +t: Nat, e: Yes(M.inside(1n+x, 1n+t, 1n))) -> Yes(Nat.is_eq(t, x)):
  match x t:
    case 0n 0n:
      {==}
    case 0n 1n++q:
      e
    case 1n+0n 0n:
      e
    case 2n++p 0n:
      e
    case 1n++p 1n++q:
      inside_one(p, q, e)

def port_square(+x: Nat, +y: Nat, +tx: Nat, +ty: Nat,
  +hit: Yes(Bool.and(M.inside(1n+x, 1n+tx, 1n), M.inside(1n+y, 1n+ty, 1n)))) ->
    Yes(Bool.and(Nat.is_eq(tx, x), Nat.is_eq(ty, y))):
  P.and_i(Nat.is_eq(tx, x), Nat.is_eq(ty, y),
    inside_one(x, tx, P.and_l(M.inside(1n+x, 1n+tx, 1n), M.inside(1n+y, 1n+ty, 1n), hit)),
    inside_one(y, ty, P.and_r(M.inside(1n+x, 1n+tx, 1n), M.inside(1n+y, 1n+ty, 1n), hit)))

def port_here(b: Game.Block, r: Game.Rot, -k: Nat, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, -ls: +List<Game.Link>,
  hit: Yes(Bool.and(M.inside(1n+x, 1n+tx, Game.size(b)), M.inside(1n+y, 1n+ty, Game.size(b)))),
  e: Yes(Maybe.is_some(&2, Nat, M.port_of(Some{M.Spot{k, b, 1n+tx, 1n+ty, r}})))) ->
    Yes(meets(Belt{x, y}, Game.Tile{b, tx, ty, r, ls})):
  match b r:
    case Game.Conveyor{} Game.East{}:
      port_square(x, y, tx, ty, hit)
    case Game.Titanium{} Game.East{}:
      port_square(x, y, tx, ty, hit)
    case Game.Conveyor{} Game.North{}:
      e
    case Game.Conveyor{} Game.West{}:
      e
    case Game.Conveyor{} Game.South{}:
      e
    case Game.Titanium{} Game.North{}:
      e
    case Game.Titanium{} Game.West{}:
      e
    case Game.Titanium{} Game.South{}:
      e
    case Game.Smelter{} +r:
      Empty.absurd(Yes(meets(Belt{x, y}, Game.Tile{Game.Smelter{}, tx, ty, r, ls})), A.false_true(e))
    case Game.Node{} +r:
      Empty.absurd(Yes(meets(Belt{x, y}, Game.Tile{Game.Node{}, tx, ty, r, ls})), A.false_true(e))

def port_next(hit: Bool, +b: Game.Block, +r: Game.Rot, +k: Nat, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat,
  +ls: +List<Game.Link>, +rest: +List<Game.Tile>,
  h: {Bool.and(M.inside(1n+x, 1n+tx, Game.size(b)), M.inside(1n+y, 1n+ty, Game.size(b))) == hit : Bool},
  e: Yes(Maybe.is_some(&2, Nat, M.port_of(M.find.if(hit, M.Spot{k, b, 1n+tx, 1n+ty, r},
    u => M.find(rest, 1n+k, 1n+x, 1n+y))))),
  more: Yes(Maybe.is_some(&2, Nat, M.port_of(M.find(rest, 1n+k, 1n+x, 1n+y)))) ->
    Yes(Nat.is_le(1n, tally(rest, Belt{x, y})))) ->
    Yes(Nat.is_le(1n, tally(Game.Tile{b, tx, ty, r, ls} <> rest, Belt{x, y}))):
  match hit:
    case True{}:
      lit_first(meets(Belt{x, y}, Game.Tile{b, tx, ty, r, ls}), tally(rest, Belt{x, y}),
        port_here(b, r, k, x, y, tx, ty, ls, h, e))
    case False{}:
      lit_later(meets(Belt{x, y}, Game.Tile{b, tx, ty, r, ls}), tally(rest, Belt{x, y}), more(e))

def port_belt(ts: +List<Game.Tile>, +k: Nat, +x: Nat, +y: Nat,
  e: Yes(Maybe.is_some(&2, Nat, M.port_of(M.find(ts, k, 1n+x, 1n+y))))) -> Yes(Nat.is_le(1n, tally(ts, Belt{x, y}))):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(e))
    case Con{Game.Tile{+b, +tx, +ty, +r, +ls}, +rest}:
      port_next(Bool.and(M.inside(1n+x, 1n+tx, Game.size(b)), M.inside(1n+y, 1n+ty, Game.size(b))),
        b, r, k, x, y, tx, ty, ls, rest, {==}, e, z => port_belt(rest, 1n+k, x, y, z))

def corners(b: M.Box, +ts: +List<Game.Tile>, -v: Nat, p: {low_of(P.X{}, b) == 0n : Nat},
  q: {low_of(P.Y{}, b) == 0n : Nat}, r: {right_of(b) == v : Nat}, e: Yes(M.ports(ts, b))) ->
    Yes(M.ports(ts, M.Box{0n, 0n, v})):
  match b:
    case M.Box{+left, +low, +right}:
      %p : Yes(M.ports(ts, M.Box{_, 0n, v}))
      %q : Yes(M.ports(ts, M.Box{left, _, v}))
      %r : Yes(M.ports(ts, M.Box{left, low, _}))
      e

def wide_two(w: Nat, e: Yes(Nat.is_lt(0n, Nat.sub(w, 1n)))) -> Yes(Nat.is_lt(1n, w)):
  match w:
    case 0n:
      e
    case 1n+0n:
      e
    case 2n+v:
      {==}

def three_more(-a: Bool, -b: Bool, -c: Bool, -d: Bool, -m: Bool, -n: Bool, x: Yes(a), y: Yes(b), z: Yes(c),
  s: Yes(d), t: Yes(m), u: Yes(n)) ->
    Yes(Bool.and(a, Bool.and(b, Bool.and(c, Bool.and(d, Bool.and(m, n)))))):
  %Equal.sym(Bool, a, True{}, x) : Yes(Bool.and(_, Bool.and(b, Bool.and(c, Bool.and(d, Bool.and(m, n))))))
  %Equal.sym(Bool, b, True{}, y) : Yes(Bool.and(_, Bool.and(c, Bool.and(d, Bool.and(m, n)))))
  %Equal.sym(Bool, c, True{}, z) : Yes(Bool.and(_, Bool.and(d, Bool.and(m, n))))
  %Equal.sym(Bool, d, True{}, s) : Yes(Bool.and(_, Bool.and(m, n)))
  %Equal.sym(Bool, m, True{}, t) : Yes(Bool.and(_, n))
  u

# What every print that makes silicon has, given its smelter count.
def Stocked(+crew: Nat, +w: Nat, +h: Nat, +ts: +List<Game.Tile>) -> Data:
  M.Both(Yes(Nat.is_lt(1n, w)), M.Both(Yes(met(silicon_needs(crew, w, h), ts)),
    {tally(ts, Made{Game.Node{}}) == 1n : Nat}))

def port_facts(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +crew: Nat, +box: Yes(met(box_needs(w, h), ts)),
  +nodes: {tally(ts, Made{Game.Node{}}) == 1n : Nat},
  +ovens: Yes(Nat.is_le(crew, tally(ts, Made{Game.Smelter{}}))),
  +e: Yes(M.ports(ts, M.Box{0n, 0n, Nat.sub(w, 1n)}))) -> Stocked(crew, w, h, ts):
  +v = Nat.sub(w, 1n)
  +a = Nat.is_lt(0n, v)
  +p = M.is_port(ts, 0n, 0n)
  +q = M.is_port(ts, 0n, 1n)
  +r = M.is_port(ts, v, 0n)
  +e1 = {P.and_r(a, Bool.and(p, Bool.and(q, r)), e) : Yes(Bool.and(p, Bool.and(q, r)))}
  +e2 = {P.and_r(p, Bool.and(q, r), e1) : Yes(Bool.and(q, r))}
  (wide_two(w, P.and_l(a, Bool.and(p, Bool.and(q, r)), e)),
    three_more(Nat.is_le(1n, tally(ts, Belt{0n, 0n})), Nat.is_le(1n, tally(ts, Belt{0n, 1n})),
      Nat.is_le(1n, tally(ts, Belt{v, 0n})), Nat.is_le(crew, tally(ts, Made{Game.Smelter{}})),
      Nat.is_le(1n, tally(ts, Made{Game.Node{}})), met(box_needs(w, h), ts),
      port_belt(ts, 0n, 0n, 0n, P.and_l(p, Bool.and(q, r), e1)),
      port_belt(ts, 0n, 0n, 1n, P.and_l(q, r, e2)),
      port_belt(ts, 0n, v, 0n, P.and_r(q, r, e2)), ovens,
      %Equal.sym(Nat, tally(ts, Made{Game.Node{}}), 1n, nodes) : Yes(Nat.is_le(1n, _))
      {==}, box), nodes)

def normal_box(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +n: Yes(Msch.normal(Game.Layout{w, h, ts})),
  +box: Yes(met(box_needs(w, h), ts)), e: Yes(M.ports(ts, M.box_of(ts)))) ->
    Yes(M.ports(ts, M.Box{0n, 0n, Nat.sub(w, 1n)})):
  +a = Nat.is_le(1n, tally(ts, High{P.X{}, w}))
  +b = Nat.is_le(1n, tally(ts, High{P.Y{}, h}))
  +c = Nat.is_le(1n, tally(ts, Low{P.X{}}))
  +d = Nat.is_le(1n, tally(ts, Low{P.Y{}}))
  +b1 = {P.and_r(a, Bool.and(b, Bool.and(c, Bool.and(d, True{}))), box) : Yes(Bool.and(b, Bool.and(c, Bool.and(d, True{}))))}
  +b2 = {P.and_r(b, Bool.and(c, Bool.and(d, True{})), b1) : Yes(Bool.and(c, Bool.and(d, True{})))}
  corners(M.box_of(ts), ts, Nat.sub(w, 1n),
    start_low(ts, P.X{}, positive(tally(ts, Low{P.X{}}), P.and_l(c, Bool.and(d, True{}), b2))),
    start_low(ts, P.Y{}, positive(tally(ts, Low{P.Y{}}), P.and_l(d, True{}, P.and_r(c, Bool.and(d, True{}), b2)))),
    start_right(ts, w, positive(tally(ts, High{P.X{}, w}), P.and_l(a, Bool.and(b, Bool.and(c, Bool.and(d, True{}))), box)),
      P.valid_roof(P.X{}, Game.Layout{w, h, ts}, normal_placed(Game.Layout{w, h, ts}, n))), e)

def one_node(+ts: +List<Game.Tile>, +e: Yes(M.trial.tiles(ts))) -> {tally(ts, Made{Game.Node{}}) == 1n : Nat}:
  %nodes_tally(ts) : {_ == 1n : Nat}
  A.eq_of_is_eq(M.count_nodes(ts), 1n, P.and_l(Nat.is_eq(M.count_nodes(ts), 1n),
    Bool.and(Nat.is_lt(0n, M.count_smelters(ts)), M.ports(ts, M.box_of(ts))), e))

def trial_ports(+ts: +List<Game.Tile>, +e: Yes(M.trial.tiles(ts))) -> Yes(M.ports(ts, M.box_of(ts))):
  P.and_r(Nat.is_lt(0n, M.count_smelters(ts)), M.ports(ts, M.box_of(ts)),
    P.and_r(Nat.is_eq(M.count_nodes(ts), 1n), Bool.and(Nat.is_lt(0n, M.count_smelters(ts)), M.ports(ts, M.box_of(ts))), e))

def stocked(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +crew: Nat, +n: Yes(Msch.normal(Game.Layout{w, h, ts})),
  +ovens: Yes(Nat.is_le(crew, tally(ts, Made{Game.Smelter{}}))), +t: Yes(M.trial(Game.Layout{w, h, ts}))) ->
    Stocked(crew, w, h, ts):
  +box = box_met(w, h, ts, n)
  +e = {P.and_r(P.placeable(Game.Layout{w, h, ts}), M.trial.tiles(ts), t) : Yes(M.trial.tiles(ts))}
  port_facts(w, h, ts, crew, box, one_node(ts, e), ovens, normal_box(w, h, ts, n, box, trial_ports(ts, e)))
# Counts do not depend on order or links
# --------------------------------------

def wants(ns: +List<Need>) -> +List<Want>:
  match ns:
    case Nil{}:
      Nil{}
    case Need{k, count, cost, area} <> r:
      k <> wants(r)

def tallies(ks: +List<Want>, +ts: +List<Game.Tile>) -> +List<Nat>:
  match ks:
    case Nil{}:
      Nil{}
    case k <> r:
      tally(ts, k) <> tallies(r, ts)

def marks(ks: +List<Want>, +t: Game.Tile) -> +List<Nat>:
  match ks:
    case Nil{}:
      Nil{}
    case k <> r:
      lit(meets(k, t)) <> marks(r, t)

def adds(xs: +List<Nat>, ys: +List<Nat>) -> +List<Nat>:
  match xs ys:
    case x <> xs y <> ys:
      Nat.add(x, y) <> adds(xs, ys)
    case xs ys:
      Nil{}

def same_list(+x: Nat, -y: Nat, -xs: +List<Nat>, +ys: +List<Nat>, a: {x == y : Nat}, b: {xs == ys : +List<Nat>}) ->
    {x <> xs == y <> ys : +List<Nat>}:
  %a : {x <> xs == _ <> ys : +List<Nat>}
  %b : {x <> xs == x <> _ : +List<Nat>}
  {==}

def tallies_cons(ks: +List<Want>, +t: Game.Tile, +r: +List<Game.Tile>) ->
    {tallies(ks, t <> r) == adds(marks(ks, t), tallies(ks, r)) : +List<Nat>}:
  match ks:
    case Nil{}:
      {==}
    case +k <> +more:
      same_list(tally(t <> r, k), tally(t <> r, k), tallies(more, t <> r), adds(marks(more, t), tallies(more, r)), {==},
        tallies_cons(more, t, r))

def marks_comm(ks: +List<Want>, +t: Game.Tile, +u: Game.Tile, +r: +List<Game.Tile>) ->
    {adds(marks(ks, t), adds(marks(ks, u), tallies(ks, r))) == adds(marks(ks, u), adds(marks(ks, t), tallies(ks, r))) : +List<Nat>}:
  match ks:
    case Nil{}:
      {==}
    case +k <> +more:
      +a = lit(meets(k, t))
      +b = lit(meets(k, u))
      +c = tally(r, k)
      same_list(Nat.add(a, Nat.add(b, c)), Nat.add(b, Nat.add(a, c)),
        adds(marks(more, t), adds(marks(more, u), tallies(more, r))),
        adds(marks(more, u), adds(marks(more, t), tallies(more, r))), A.add_left_comm(a, b, c), marks_comm(more, t, u, r))

def insert_counts(+ks: +List<Want>, +t: Game.Tile, -xs: +List<Game.Tile>, ys: +List<Game.Tile>,
  i: L.Insert(t, xs, ys)) -> {adds(marks(ks, t), tallies(ks, xs)) == tallies(ks, ys) : +List<Nat>}:
  match ys:
    case Nil{}:
      match i:
    case +y <> +r:
      match i:
        case Inl{(e, d)}:
          %e : {adds(marks(ks, _), tallies(ks, xs)) == tallies(ks, y <> r) : +List<Nat>}
          %d : {adds(marks(ks, y), tallies(ks, _)) == tallies(ks, y <> r) : +List<Nat>}
          Equal.sym(+List<Nat>, tallies(ks, y <> r), adds(marks(ks, y), tallies(ks, r)), tallies_cons(ks, y, r))
        case Inr{(+zs, e, j)}:
          %Equal.sym(+List<Game.Tile>, xs, y <> zs, e) : {adds(marks(ks, t), tallies(ks, _)) == tallies(ks, y <> r) : +List<Nat>}
          %Equal.sym(+List<Nat>, tallies(ks, y <> zs), adds(marks(ks, y), tallies(ks, zs)), tallies_cons(ks, y, zs)) :
            {adds(marks(ks, t), _) == tallies(ks, y <> r) : +List<Nat>}
          %Equal.sym(+List<Nat>, tallies(ks, y <> r), adds(marks(ks, y), tallies(ks, r)), tallies_cons(ks, y, r)) :
            {adds(marks(ks, t), adds(marks(ks, y), tallies(ks, zs))) == _ : +List<Nat>}
          %insert_counts(ks, t, zs, r, j) :
            {adds(marks(ks, t), adds(marks(ks, y), tallies(ks, zs))) == adds(marks(ks, y), _) : +List<Nat>}
          marks_comm(ks, t, y, zs)

def perm_counts(xs: +List<Game.Tile>, +ks: +List<Want>, +ys: +List<Game.Tile>, p: L.Perm(xs, ys)) ->
    {tallies(ks, xs) == tallies(ks, ys) : +List<Nat>}:
  match xs:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, ys, Nil{}, p) : {tallies(ks, Nil{}) == tallies(ks, _) : +List<Nat>}
      {==}
    case +t <> +r:
      (+zs, i, q) = p
      %Equal.sym(+List<Nat>, tallies(ks, t <> r), adds(marks(ks, t), tallies(ks, r)), tallies_cons(ks, t, r)) :
        {_ == tallies(ks, ys) : +List<Nat>}
      %insert_counts(ks, t, zs, ys, i) : {adds(marks(ks, t), tallies(ks, r)) == _ : +List<Nat>}
      %perm_counts(r, ks, zs, q) : {adds(marks(ks, t), tallies(ks, r)) == adds(marks(ks, t), _) : +List<Nat>}
      {==}

def Calm(ks: +List<Want>) -> Data:
  match ks:
    case Nil{}:
      Unit
    case k <> r:
      M.Both(Turnless(k), Calm(r))

def dressed_counts(ks: +List<Want>, +ts: +List<Game.Tile>, +ls: +List<Game.Link>, +ok: Calm(ks)) ->
    {tallies(ks, dressed(ts, ls)) == tallies(ks, ts) : +List<Nat>}:
  match ks:
    case Nil{}:
      {==}
    case +k <> +r:
      (+a, +b) = ok
      same_list(tally(dressed(ts, ls), k), tally(ts, k), tallies(r, dressed(ts, ls)), tallies(r, ts),
        dressed_tally(ts, k, ls, a), dressed_counts(r, ts, ls, b))

def first_nat(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case x <> r:
      x

def rest_nats(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case x <> r:
      r

def met_same(ns: +List<Need>, +xs: +List<Game.Tile>, +ys: +List<Game.Tile>,
  +e: {tallies(wants(ns), xs) == tallies(wants(ns), ys) : +List<Nat>}) -> {met(ns, xs) == met(ns, ys) : Bool}:
  match ns:
    case Nil{}:
      {==}
    case Need{+k, +count, +cost, +area} <> +r:
      %Equal.cong(+List<Nat>, Nat, z => first_nat(z), tally(xs, k) <> tallies(wants(r), xs), tally(ys, k) <> tallies(wants(r), ys), e) :
        {met(Need{k, count, cost, area} <> r, xs) == Bool.and(Nat.is_le(count, _), met(r, ys)) : Bool}
      %met_same(r, xs, ys, Equal.cong(+List<Nat>, +List<Nat>, z => rest_nats(z), tally(xs, k) <> tallies(wants(r), xs),
          tally(ys, k) <> tallies(wants(r), ys), e)) :
        {met(Need{k, count, cost, area} <> r, xs) == Bool.and(Nat.is_le(count, tally(xs, k)), _) : Bool}
      {==}

def and_flip(b: Bool) -> {Bool.and(b, False{}) == False{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def straight_plain(+t: Game.Tile, e: Yes(straight(t))) -> {meets(Bent{}, t) == False{} : Bool}:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b r:
        case Game.Conveyor{} +r:
          and_flip(Bool.not(east(r)))
        case Game.Titanium{} +r:
          and_flip(Bool.not(east(r)))
        case Game.Smelter{} Game.East{}:
          {==}
        case Game.Smelter{} Game.North{}:
          Empty.absurd({True{} == False{} : Bool}, A.false_true(e))
        case Game.Smelter{} Game.West{}:
          Empty.absurd({True{} == False{} : Bool}, A.false_true(e))
        case Game.Smelter{} Game.South{}:
          Empty.absurd({True{} == False{} : Bool}, A.false_true(e))
        case Game.Node{} Game.East{}:
          {==}
        case Game.Node{} Game.North{}:
          Empty.absurd({True{} == False{} : Bool}, A.false_true(e))
        case Game.Node{} Game.West{}:
          Empty.absurd({True{} == False{} : Bool}, A.false_true(e))
        case Game.Node{} Game.South{}:
          Empty.absurd({True{} == False{} : Bool}, A.false_true(e))

def upright_plain(ts: +List<Game.Tile>, +e: Yes(upright(ts))) -> {tally(ts, Bent{}) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      %Equal.sym(Bool, meets(Bent{}, t), False{}, straight_plain(t, P.and_l(straight(t), upright(r), e))) :
        {Nat.add(lit(_), tally(r, Bent{})) == 0n : Nat}
      upright_plain(r, P.and_r(straight(t), upright(r), e))
# The cut
# -------

# Smelters a print needs when silicon is wanted.
def crew(r: R.Request, n: Nat) -> Nat:
  1n

def needs_of(makes: Bool, +k: Nat, +w: Nat, +h: Nat) -> +List<Need>:
  match makes:
    case True{}:
      silicon_needs(k, w, h)
    case False{}:
      box_needs(w, h)

def limits_of(makes: Bool) -> +List<Limit>:
  match makes:
    case True{}:
      [Limit{Bent{}, 0n}, Limit{Made{Game.Node{}}, 1n}]
    case False{}:
      [Limit{Bent{}, 0n}]

type Plan is Data:
  Plan{ask: Ask, needs: +List<Need>, limits: +List<Limit>}

def plan(+r: R.Request, +n: Nat, +w: Nat, +h: Nat) -> Plan:
  Plan{Ask{r, n, w, h}, needs_of(silicon(r), crew(r, n), w, h), limits_of(silicon(r))}

def planned(q: Plan, +ts: +List<Game.Tile>) -> Bool:
  match q:
    case Plan{+ask, needs, limits}:
      L.tried(~Ask, ~(+q => +ts => fine(q, ts)), ask, ts)

def cut(q: Plan, +w: Nat, +h: Nat, +cs: +List<Game.Link>, +placed: +List<Game.Tile>, +rem: Nat) -> Bool:
  match q:
    case Plan{ask, needs, limits}:
      stuck(needs, limits, w, h, cs, placed, rem)

# What holds for the tiles of a print that works.
def Sound(makes: Bool, +k: Nat, +w: Nat, +h: Nat, +ts: +List<Game.Tile>) -> Data:
  match makes:
    case True{}:
      Stocked(k, w, h, ts)
    case False{}:
      Yes(met(box_needs(w, h), ts))

def tracked(makes: Bool, +k: Nat, +w: Nat, +h: Nat) -> +List<Want>:
  Made{Game.Node{}} <> wants(needs_of(makes, k, w, h))

def tracked_calm(makes: Bool, -k: Nat, -w: Nat, -h: Nat) -> Calm(tracked(makes, k, w, h)):
  match makes:
    case True{}:
      (Unit{}, Unit{}, Unit{}, Unit{}, Unit{}, Unit{}, Unit{}, Unit{}, Unit{}, Unit{}, Unit{})
    case False{}:
      (Unit{}, Unit{}, Unit{}, Unit{}, Unit{}, Unit{})

def rest_same(+k: Want, +ks: +List<Want>, +xs: +List<Game.Tile>, +ys: +List<Game.Tile>,
  e: {tallies(k <> ks, xs) == tallies(k <> ks, ys) : +List<Nat>}) -> {tallies(ks, xs) == tallies(ks, ys) : +List<Nat>}:
  Equal.cong(+List<Nat>, +List<Nat>, z => rest_nats(z), tally(xs, k) <> tallies(ks, xs), tally(ys, k) <> tallies(ks, ys), e)

def first_same(+k: Want, +ks: +List<Want>, +xs: +List<Game.Tile>, +ys: +List<Game.Tile>,
  e: {tallies(k <> ks, xs) == tallies(k <> ks, ys) : +List<Nat>}) -> {tally(xs, k) == tally(ys, k) : Nat}:
  Equal.cong(+List<Nat>, Nat, z => first_nat(z), tally(xs, k) <> tallies(ks, xs), tally(ys, k) <> tallies(ks, ys), e)

def sound_moves(makes: Bool, +k: Nat, +w: Nat, +h: Nat, +xs: +List<Game.Tile>, +ys: +List<Game.Tile>,
  +e: {tallies(tracked(makes, k, w, h), xs) == tallies(tracked(makes, k, w, h), ys) : +List<Nat>},
  s: Sound(makes, k, w, h, xs)) -> Sound(makes, k, w, h, ys):
  match makes:
    case True{}:
      (wide, (needs, nodes)) = s
      +ks = wants(silicon_needs(k, w, h))
      (wide,
        (%met_same(silicon_needs(k, w, h), xs, ys, rest_same(Made{Game.Node{}}, ks, xs, ys, e)) : Yes(_)
         needs),
        %first_same(Made{Game.Node{}}, ks, xs, ys, e) : {_ == 1n : Nat}
        nodes)
    case False{}:
      %met_same(box_needs(w, h), xs, ys, rest_same(Made{Game.Node{}}, wants(box_needs(w, h)), xs, ys, e)) : Yes(_)
      s

def less_one_more(x: Nat, e: Yes(Nat.is_lt(0n, x))) -> Yes(Nat.is_le(1n, x)):
  match x:
    case 0n:
      e
    case 1n+p:
      A.zero_le(p)

def some_oven(+ts: +List<Game.Tile>, +e: Yes(M.trial.tiles(ts))) -> Yes(Nat.is_le(1n, tally(ts, Made{Game.Smelter{}}))):
  +a = Nat.is_eq(M.count_nodes(ts), 1n)
  +b = Nat.is_lt(0n, M.count_smelters(ts))
  +c = M.ports(ts, M.box_of(ts))
  %smelters_tally(ts) : Yes(Nat.is_le(1n, _))
  less_one_more(M.count_smelters(ts), P.and_l(b, c, P.and_r(a, Bool.and(b, c), e)))

def made_stocked(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +a: Yes(Msch.normal(Game.Layout{w, h, ts})),
  +t: Yes(M.trial(Game.Layout{w, h, ts}))) -> Stocked(1n, w, h, ts):
  stocked(w, h, ts, 1n, a, some_oven(ts, P.and_r(P.placeable(Game.Layout{w, h, ts}), M.trial.tiles(ts), t)), t)

def made_sound(makes: Bool, +r: R.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<Game.Tile>,
  e: {silicon(r) == makes : Bool}, +a: Yes(Msch.normal(Game.Layout{w, h, ts})), run: Runs.runs(r, Game.Layout{w, h, ts}, n)) ->
    Sound(makes, crew(r, n), w, h, ts):
  match makes:
    case True{}:
      +l = {Game.Layout{w, h, ts} : Game.Layout}
      made_stocked(w, h, ts, a, tried_out(r, l, n, e, run, M.trial(l), {==}))
    case False{}:
      box_met(w, h, ts, a)

def both_made(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<Game.Tile>,
  p: Yes(Msch.normal(Game.Layout{w, h, ts})) & Runs.runs(r, Game.Layout{w, h, ts}, n)) ->
    Sound(silicon(r), crew(r, n), w, h, ts):
  (a, run) = p
  made_sound(silicon(r), r, n, w, h, ts, {==}, a, run)

def wired_sound(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +ys: +List<Game.Tile>, -us: +List<Game.Tile>,
  yes: Yes(good(Ask{r, n, w, h}, us)),
  s: F.source(+List<Game.Link>, ls => {dressed(ys, ls) == us : +List<Game.Tile>}, L.subsets(anchors(ys)))) ->
    Sound(silicon(r), crew(r, n), w, h, ys):
  (+ls, m, same) = s
  +l = {Game.Layout{w, h, dressed(ys, ls)} : Game.Layout}
  sound_moves(silicon(r), crew(r, n), w, h, dressed(ys, ls), ys,
    dressed_counts(tracked(silicon(r), crew(r, n), w, h), ys, ls, tracked_calm(silicon(r), crew(r, n), w, h)),
    both_made(r, n, w, h, dressed(ys, ls), works_parts(r, n, l,
      %Equal.sym(+List<Game.Tile>, dressed(ys, ls), us, same) : Yes(good(Ask{r, n, w, h}, _))
      yes)))

def good_sound(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +ys: +List<Game.Tile>,
  s: F.source(+List<Game.Tile>, l => Yes(good(Ask{r, n, w, h}, l)), wirings(ys))) ->
    Sound(silicon(r), crew(r, n), w, h, ys):
  (+us, m, yes) = s
  wired_sound(r, n, w, h, ys, us, yes,
    F.map_in(~(+List<Game.Tile>), ~(+List<Game.Link>), ~(+List<Game.Tile>), ~(ts => +ls => dressed(ts, ls)), ys,
      us, L.subsets(anchors(ys)), m))

def fine_sound(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +ys: +List<Game.Tile>,
  e: Yes(upright(ys)) & Yes(L.some(~Ask, ~(q => +ts => good(q, ts)), wirings(ys), Ask{r, n, w, h}))) ->
    M.Both({tally(ys, Bent{}) == 0n : Nat}, Sound(silicon(r), crew(r, n), w, h, ys)):
  (up, some) = e
  (upright_plain(ys, up), good_sound(r, n, w, h, ys,
    L.some_in(~Ask, ~(q => +ts => good(q, ts)), wirings(ys), Ask{r, n, w, h}, some)))

def Kept(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<Game.Tile>) -> Data:
  M.Both({tally(ts, Bent{}) == 0n : Nat}, Sound(silicon(r), crew(r, n), w, h, ts))

def kept_moves(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +xs: +List<Game.Tile>, +ys: +List<Game.Tile>,
  +e: {tallies(Bent{} <> tracked(silicon(r), crew(r, n), w, h), ys) ==
    tallies(Bent{} <> tracked(silicon(r), crew(r, n), w, h), xs) : +List<Nat>}, s: Kept(r, n, w, h, xs)) -> Kept(r, n, w, h, ys):
  (bent, sound) = s
  +ks = tracked(silicon(r), crew(r, n), w, h)
  (Equal.trans(Nat, tally(ys, Bent{}), tally(xs, Bent{}), 0n, first_same(Bent{}, ks, ys, xs, e), bent),
    sound_moves(silicon(r), crew(r, n), w, h, xs, ys,
      Equal.sym(+List<Nat>, tallies(ks, ys), tallies(ks, xs), rest_same(Bent{}, ks, ys, xs, e)), sound))

def order_kept(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<Game.Tile>,
  s: F.source(+List<Game.Tile>, ys => Yes(fine(Ask{r, n, w, h}, ys)), L.perms(ts))) -> Kept(r, n, w, h, ts):
  (+ys, m, yes) = s
  kept_moves(r, n, w, h, ys, ts,
    perm_counts(ts, Bent{} <> tracked(silicon(r), crew(r, n), w, h), ys, L.perms_in(ts, ys, m)),
    fine_sound(r, n, w, h, ys,
      if_parts(upright(ys), u => L.some(~Ask, ~(q => +ts => good(q, ts)), wirings(ys), Ask{r, n, w, h}), yes)))

def planned_kept(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<Game.Tile>,
  e: Yes(planned(plan(r, n, w, h), ts))) -> Kept(r, n, w, h, ts):
  order_kept(r, n, w, h, ts, L.some_in(~Ask, ~(+q => +ts => fine(q, ts)), L.perms(ts), Ask{r, n, w, h}, e))

# The needs of a plan never ask for more than the tiles still to come.
def wide_fair(w: Nat, +k: Nat, +h: Nat, +ts: +List<Game.Tile>, +s: Side, e: Yes(Nat.is_lt(1n, w))) ->
    Yes(Nat.is_le(sum_met(silicon_needs(k, w, h), s, ts), whole(ts, s))):
  match w:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(sum_met(silicon_needs(k, 0n, h), s, ts), whole(ts, s))), A.false_true(e))
    case 1n+0n:
      Empty.absurd(Yes(Nat.is_le(sum_met(silicon_needs(k, 1n, h), s, ts), whole(ts, s))), A.false_true(e))
    case 2n++v:
      fair_sum(ts, s, k, v, h)

def free_due(s: Side, +w: Nat, +h: Nat, +placed: +List<Game.Tile>, +n: Nat) ->
    Yes(Nat.is_le(due(box_needs(w, h), s, placed), n)):
  match s:
    case Money{}:
      A.zero_le(n)
    case Space{}:
      A.zero_le(n)

def due_whole(makes: Bool, +k: Nat, +w: Nat, +h: Nat, +side: Side, +placed: +List<Game.Tile>, +ts: +List<Game.Tile>,
  s: Sound(makes, k, w, h, F.rejoin(Game.Tile, placed, ts))) ->
    Yes(Nat.is_le(due(needs_of(makes, k, w, h), side, placed), whole(ts, side))):
  match makes:
    case True{}:
      (wide, (needs, nodes)) = s
      A.le_trans(due(silicon_needs(k, w, h), side, placed), sum_met(silicon_needs(k, w, h), side, ts), whole(ts, side),
        due_sum(silicon_needs(k, w, h), side, placed, ts, needs), wide_fair(w, k, h, ts, side, wide))
    case False{}:
      free_due(side, w, h, placed, whole(ts, side))

def sound_met(makes: Bool, -k: Nat, -w: Nat, -h: Nat, -ts: +List<Game.Tile>, s: Sound(makes, k, w, h, ts)) ->
    Yes(met(needs_of(makes, k, w, h), ts)):
  match makes:
    case True{}:
      (wide, (needs, nodes)) = s
      needs
    case False{}:
      s

def sound_limits(makes: Bool, -k: Nat, -w: Nat, -h: Nat, +ts: +List<Game.Tile>, b: {tally(ts, Bent{}) == 0n : Nat},
  s: Sound(makes, k, w, h, ts)) -> Yes(kept(limits_of(makes), ts)):
  match makes:
    case True{}:
      (wide, (needs, nodes)) = s
      %Equal.sym(Nat, tally(ts, Bent{}), 0n, b) :
        Yes(Bool.and(Nat.is_le(_, 0n), Bool.and(Nat.is_le(tally(ts, Made{Game.Node{}}), 1n), True{})))
      %Equal.sym(Nat, tally(ts, Made{Game.Node{}}), 1n, nodes) : Yes(Bool.and(Nat.is_le(_, 1n), True{}))
      {==}
    case False{}:
      %Equal.sym(Nat, tally(ts, Bent{}), 0n, b) : Yes(Bool.and(Nat.is_le(_, 0n), True{}))
      {==}

def state_total(-cs: +List<Game.Link>, +ts: +List<Game.Tile>, -w: Nat, -h: Nat, -us: +List<+List<Game.Link>>,
  -placed: +List<Game.Tile>, -rem: Nat, s: L.State(cs, ts, w, h, us, placed, rem)) -> {L.total(ts) == rem : Nat}:
  (a, (b, (c, (d, (e, f))))) = s
  f

def cut_wrong(+makes: Bool, +k: Nat, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +cs: +List<Game.Link>,
  +ts: +List<Game.Tile>, +placed: +List<Game.Tile>, +rem: Nat,
  g: L.Rest(cs, ts, w, h, us, placed, rem), +b: {tally(F.rejoin(Game.Tile, placed, ts), Bent{}) == 0n : Nat},
  +s: Sound(makes, k, w, h, F.rejoin(Game.Tile, placed, ts)),
  x: Yes(Bool.not(kept(limits_of(makes), placed))) | (Yes(Nat.is_lt(rem, due(needs_of(makes, k, w, h), Money{}, placed))) |
    Yes(lacking(needs_of(makes, k, w, h), w, h, cs, placed, rem)))) -> Empty:
  match x:
    case Inl{no}:
      not_both(kept(limits_of(makes), placed), no,
        kept_placed(limits_of(makes), placed, ts, sound_limits(makes, k, w, h, F.rejoin(Game.Tile, placed, ts), b, s)))
    case Inr{y}:
      match y:
        case Inl{short}:
          +owed = due(needs_of(makes, k, w, h), Money{}, placed)
          F.clash(Nat.is_lt(rem, rem), A.lt_irrefl(rem), A.lt_le_trans(rem, owed, rem, short,
            %state_total(cs, ts, w, h, us, placed, rem, L.of_rest(cs, ts, w, h, us, placed, rem, g)) : Yes(Nat.is_le(owed, _))
            %whole_total(ts) : Yes(Nat.is_le(owed, _))
            due_whole(makes, k, w, h, Money{}, placed, ts, s)))
        case Inr{lack}:
          lacking_none(needs_of(makes, k, w, h), w, h, us, cs, ts, placed, rem, g,
            sound_met(makes, k, w, h, F.rejoin(Game.Tile, placed, ts), s), lack)

def split_two(a: Bool, -b: Bool, -c: Unit -> Bool, e: Yes(L.or_else(a, u => L.or_else(b, c))), 
  next: Yes(L.or_else(b, c)) -> Yes(b) | Yes(c(Unit{}))) -> Yes(a) | (Yes(b) | Yes(c(Unit{}))):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{next(e)}

def stuck_cases(+ns: +List<Need>, +ls: +List<Limit>, +w: Nat, +h: Nat, +cs: +List<Game.Link>,
  +placed: +List<Game.Tile>, +rem: Nat, e: Yes(stuck(ns, ls, w, h, cs, placed, rem))) ->
    Yes(Bool.not(kept(ls, placed))) | (Yes(Nat.is_lt(rem, due(ns, Money{}, placed))) |
      Yes(lacking(ns, w, h, cs, placed, rem))):
  split_two(Bool.not(kept(ls, placed)), Nat.is_lt(rem, due(ns, Money{}, placed)),
    u => lacking(ns, w, h, cs, placed, rem), e,
    e => L.or_cases(Nat.is_lt(rem, due(ns, Money{}, placed)), u => lacking(ns, w, h, cs, placed, rem), e))

def cut_kept(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +cs: +List<Game.Link>,
  +ts: +List<Game.Tile>, +placed: +List<Game.Tile>, +rem: Nat, e: Yes(cut(plan(r, n, w, h), w, h, cs, placed, rem)),
  g: L.Rest(cs, ts, w, h, us, placed, rem), k: Kept(r, n, w, h, F.rejoin(Game.Tile, placed, ts))) -> Empty:
  (bent, sound) = k
  cut_wrong(silicon(r), crew(r, n), w, h, us, cs, ts, placed, rem, g, bent, sound,
    stuck_cases(needs_of(silicon(r), crew(r, n), w, h), limits_of(silicon(r)), w, h, cs, placed, rem, e))

def cut_ok(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>) ->
    L.Cut(Plan, q => ts => planned(q, ts), q => w => h => cs => placed => rem => cut(q, w, h, cs, placed, rem),
      plan(r, n, w, h), w, h, us):
  +cs => +ts => +placed => +rem => e => g => yes =>
    cut_kept(r, n, w, h, us, cs, ts, placed, rem, e, g,
      planned_kept(r, n, w, h, F.rejoin(Game.Tile, placed, ts), yes))

def swept(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +c: Nat) -> Sweep(r, n, w, h, c):
  L.every_order(~Ask, ~(+q => +ts => fine(q, ts)), Ask{r, n, w, h}, w, h, [Nil{}], c,
    L.canonical_cut(~Plan, ~(q => ts => planned(q, ts)),
      ~(q => w => h => cs => placed => rem => cut(q, w, h, cs, placed, rem)), plan(r, n, w, h), w, h, [Nil{}], c,
      cut_ok(r, n, w, h, [Nil{}])))
# Scores refused without a walk
# -----------------------------

def narrow(makes: Bool, w: Nat) -> Bool:
  match makes:
    case True{}:
      Bool.not(Nat.is_lt(1n, w))
    case False{}:
      False{}

def barred(+makes: Bool, +k: Nat, +w: Nat, +h: Nat, +c: Nat) -> Bool:
  L.or_else(narrow(makes, w), u => L.or_else(Nat.is_lt(c, due(needs_of(makes, k, w, h), Money{}, Nil{})),
    u => Nat.is_lt(Nat.mul(w, h), due(needs_of(makes, k, w, h), Space{}, Nil{}))))

def sound_wide(makes: Bool, -k: Nat, +w: Nat, -h: Nat, -ts: +List<Game.Tile>, s: Sound(makes, k, w, h, ts),
  e: Yes(narrow(makes, w))) -> Empty:
  match makes:
    case True{}:
      (wide, (needs, nodes)) = s
      not_both(Nat.is_lt(1n, w), e, wide)
    case False{}:
      A.false_true(e)

def over(+b: Nat, +owed: Nat, short: Yes(Nat.is_lt(b, owed)), e: Yes(Nat.is_le(owed, b))) -> Empty:
  F.clash(Nat.is_lt(b, b), A.lt_irrefl(b), A.lt_le_trans(b, owed, b, short, e))

def normal_fits(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +e: Yes(Msch.normal(Game.Layout{w, h, ts}))) ->
    Yes(Nat.is_le(whole(ts, Space{}), Nat.mul(w, h))):
  +l = {Game.Layout{w, h, ts} : Game.Layout}
  %Equal.sym(Nat, whole(ts, Space{}), P.area_sum(ts), whole_area(ts)) : Yes(Nat.is_le(_, Nat.mul(w, h)))
  %Equal.sym(Nat, w, P.w(l), tight_wide(l, normal_tight(l, e))) : Yes(Nat.is_le(P.area_sum(ts), Nat.mul(_, h)))
  %Equal.sym(Nat, h, P.h(l), tight_high(l, normal_tight(l, e))) : Yes(Nat.is_le(P.area_sum(ts), Nat.mul(P.w(l), _)))
  P.packing(l, normal_placed(l, e))

def barred_none(+makes: Bool, +k: Nat, +w: Nat, +h: Nat, +c: Nat, +ts: +List<Game.Tile>, +s: Sound(makes, k, w, h, ts),
  a: Yes(Msch.normal(Game.Layout{w, h, ts})), e: {L.total(ts) == c : Nat},
  x: Yes(narrow(makes, w)) | (Yes(Nat.is_lt(c, due(needs_of(makes, k, w, h), Money{}, Nil{}))) |
    Yes(Nat.is_lt(Nat.mul(w, h), due(needs_of(makes, k, w, h), Space{}, Nil{}))))) -> Empty:
  match x:
    case Inl{n}:
      sound_wide(makes, k, w, h, ts, s, n)
    case Inr{y}:
      match y:
        case Inl{short}:
          +owed = due(needs_of(makes, k, w, h), Money{}, Nil{})
          over(c, owed, short,
            %e : Yes(Nat.is_le(owed, _))
            %whole_total(ts) : Yes(Nat.is_le(owed, _))
            due_whole(makes, k, w, h, Money{}, Nil{}, ts, s))
        case Inr{short}:
          +owed = due(needs_of(makes, k, w, h), Space{}, Nil{})
          over(Nat.mul(w, h), owed, short, A.le_trans(owed, whole(ts, Space{}), Nat.mul(w, h),
            due_whole(makes, k, w, h, Space{}, Nil{}, ts, s), normal_fits(w, h, ts, a)))

def barred_works(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +c: Nat, +us: +List<Game.Tile>,
  p: Yes(Msch.normal(Game.Layout{w, h, us})) & Runs.runs(r, Game.Layout{w, h, us}, n), e: {L.total(us) == c : Nat},
  b: Yes(barred(silicon(r), crew(r, n), w, h, c))) -> Empty:
  (+a, run) = p
  +ns = needs_of(silicon(r), crew(r, n), w, h)
  barred_none(silicon(r), crew(r, n), w, h, c, us, made_sound(silicon(r), r, n, w, h, us, {==}, a, run), a, e,
    split_two(narrow(silicon(r), w), Nat.is_lt(c, due(ns, Money{}, Nil{})),
      u => Nat.is_lt(Nat.mul(w, h), due(ns, Space{}, Nil{})), b,
      e => L.or_cases(Nat.is_lt(c, due(ns, Money{}, Nil{})), u => Nat.is_lt(Nat.mul(w, h), due(ns, Space{}, Nil{})), e)))

def barred_print(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +c: Nat, b: Yes(barred(silicon(r), crew(r, n), w, h, c)),
  p: Print(r, n, w, h, c)) -> Empty:
  (+ts, +ls, m, ok, e) = p
  barred_works(r, n, w, h, c, dressed(ts, ls), works_parts(r, n, Game.Layout{w, h, dressed(ts, ls)}, ok),
    Equal.trans(Nat, L.total(dressed(ts, ls)), L.total(ts), c, dressed_total(ts, ls), e), b)

def guarded(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +c: Nat, stop: Bool,
  e: {barred(silicon(r), crew(r, n), w, h, c) == stop : Bool}) -> G.decide(Print(r, n, w, h, c)):
  match stop:
    case True{}:
      Inr{p => barred_print(r, n, w, h, c, e, p)}
    case False{}:
      answered(r, n, w, h, c, swept(r, n, w, h, c))

def print(+r: R.Request, +n: Nat, +w: Nat, +h: Nat, +c: Nat) -> G.decide(Print(r, n, w, h, c)):
  guarded(r, n, w, h, c, barred(silicon(r), crew(r, n), w, h, c), {==})

def Asked(+r: R.Request) -> Nat -> Nat -> Nat -> Nat -> Type:
  n => w => h => c => Print(r, n, w, h, c)

def with_height(h: Nat, +r: R.Request, +n: Nat, -q: Nat, +c: Nat, +k: Nat, e: {q == Nat.mul(1n+k, h) : Nat}) ->
    G.decide(Scores.Width(Asked(r), 1n+n, q, c, 1n+k)):
  match h:
    case 0n:
      Inr{x => Scores.flat(Asked(r), 1n+n, q, c, k, e, x)}
    case 1n++j:
      Scores.answered(Asked(r), 1n+n, q, c, k, j, e, print(r, 1n+n, 1n+k, 1n+j, c))

def at_width(+r: R.Request, +n: Nat, -q: Nat, +c: Nat, +k: Nat, d: G.decide(Scores.Quotient(q, k))) ->
    G.decide(Scores.Width(Asked(r), 1n+n, q, c, 1n+k)):
  match d:
    case Inl{(h, e)}:
      with_height(h, r, n, q, c, k, e)
    case Inr{no}:
      Inr{x => Scores.not_divisor(Asked(r), 1n+n, q, c, k, no, x)}

def widths(limit: Nat, +r: R.Request, +n: Nat, +q: Nat, +c: Nat) ->
    G.decide(Scores.Below(w => Scores.Width(Asked(r), 1n+n, q, c, w), limit)):
  match limit:
    case 0n:
      Inr{b => Scores.none_below(w => Scores.Width(Asked(r), 1n+n, q, c, w),
        x => Scores.no_width_zero(Asked(r), 1n+n, q, c, x), b)}
    case 1n++k:
      Scores.extend(w => Scores.Width(Asked(r), 1n+n, q, c, w), k, widths(k, r, n, q, c),
        u => at_width(r, n, q, c, k, Scores.divide(q, k)))

def with_cost(+r: R.Request, -a: Nat, -c: Nat, +k: Nat, +q: Nat, ea: {a == Nat.mul(1n+k, q) : Nat},
  d: G.decide(Scores.Quotient(c, k))) -> G.decide(Scores.Copies(Asked(r), a, c, 1n+k)):
  match d:
    case Inl{(+c0, ec)}:
      Scores.settled(Asked(r), a, c, k, q, c0, ea, ec, widths(q, r, k, q, c0))
    case Inr{no}:
      Inr{x => Scores.cost_indivisible(Asked(r), a, c, k, no, x)}

def at_count(+r: R.Request, -a: Nat, +c: Nat, +k: Nat, d: G.decide(Scores.Quotient(a, k))) ->
    G.decide(Scores.Copies(Asked(r), a, c, 1n+k)):
  match d:
    case Inl{(+q, ea)}:
      with_cost(r, a, c, k, q, ea, Scores.divide(c, k))
    case Inr{no}:
      Inr{x => Scores.area_indivisible(Asked(r), a, c, k, no, x)}

def counts(limit: Nat, +r: R.Request, +a: Nat, +c: Nat) ->
    G.decide(Scores.Below(n => Scores.Copies(Asked(r), a, c, n), limit)):
  match limit:
    case 0n:
      Inr{b => Scores.none_below(n => Scores.Copies(Asked(r), a, c, n), x => Scores.no_copies(Asked(r), a, c, x), b)}
    case 1n++k:
      Scores.extend(n => Scores.Copies(Asked(r), a, c, n), k, counts(k, r, a, c),
        u => at_count(r, a, c, k, Scores.divide(a, k)))

def scored(+r: R.Request, +a: Nat, +c: Nat) -> G.decide(Scores.Score(Asked(r), a, c)):
  Scores.conclude(Asked(r), a, c, counts(a, r, a, c))

# What a consumer asks
# --------------------

def Found(-r: R.Request, -a: Nat, -c: Nat) -> Type:
  Msch.Found(R.Request, r => l => n => Runs.runs(r, l, n), r, a, c)

# What the choice of links rests on: with plain turns and some sublist of its
# smelters as the links of its node, a normal layout that runs still does.
def Few(-r: R.Request, -n: Nat, +l: Game.Layout) -> Type:
  &ls:+List<Game.Link> -> F.In(+List<Game.Link>, ls, L.subsets(anchors(P.tiles(l)))) &
    Yes(Msch.normal(Game.Layout{P.header(P.X{}, l), P.header(P.Y{}, l), dressed(P.tiles(l), ls)})) &
    Runs.runs(r, Game.Layout{P.header(P.X{}, l), P.header(P.Y{}, l), dressed(P.tiles(l), ls)}, n)

# Turning smelters and nodes changes nothing
# ------------------------------------------
#
# Only belts have a direction, so the walk keeps one turn of the other two.
# These follow the strip lemmas of Same.bend.

def turn(b: Game.Block, r: Game.Rot) -> Game.Rot:
  match b:
    case Game.Smelter{}:
      Game.East{}
    case Game.Node{}:
      Game.East{}
    case o:
      r

def turned(ts: +List<Game.Tile>) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{Game.Tile{+b, x, y, r, ls}, t}:
      Game.Tile{b, x, y, turn(b, r), ls} <> turned(t)

def seen(m: Maybe<&2, M.Spot>) -> Maybe<&2, M.Spot>:
  match m:
    case None{}:
      None{}
    case Some{M.Spot{k, +b, x, y, r}}:
      Some{M.Spot{k, b, x, y, turn(b, r)}}

def seen_if(hit: Bool, -k: Nat, -b: Game.Block, -x: Nat, -y: Nat, -r: Game.Rot, -f: Unit -> Maybe<&2, M.Spot>,
  -g: Unit -> Maybe<&2, M.Spot>, e: {f(Unit{}) == seen(g(Unit{})) : Maybe<&2, M.Spot>}) ->
    {M.find.if(hit, M.Spot{k, b, x, y, turn(b, r)}, f) == seen(M.find.if(hit, M.Spot{k, b, x, y, r}, g)) : Maybe<&2, M.Spot>}:
  match hit:
    case True{}:
      {==}
    case False{}:
      e

def find_turn(ts: +List<Game.Tile>, +k: Nat, +x: Nat, +y: Nat) ->
    {M.find(turned(ts), k, x, y) == seen(M.find(ts, k, x, y)) : Maybe<&2, M.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +tx, +ty, +r, ls}, +t}:
      seen_if(Bool.and(M.inside(x, 1n+tx, Game.size(b)), M.inside(y, 1n+ty, Game.size(b))), k, b, 1n+tx, 1n+ty, r,
        u => M.find(turned(t), 1n+k, x, y), u => M.find(t, 1n+k, x, y), find_turn(t, 1n+k, x, y))

def track_seen(-speed: U32, -r: Game.Rot, m: Maybe<&2, M.Spot>) -> {M.track(speed, r, seen(m)) == M.track(speed, r, m) : M.Part}:
  match m:
    case None{}:
      {==}
    case Some{M.Spot{k, b, x, y, o}}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Node{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}

def port_seen(m: Maybe<&2, M.Spot>) -> {M.port_of(seen(m)) == M.port_of(m) : Maybe<&2, Nat>}:
  match m:
    case None{}:
      {==}
    case Some{M.Spot{k, b, x, y, o}}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Node{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}

def join_seen(m: Maybe<&2, M.Spot>, -nx: Nat, -ny: Nat, -hs: +List<M.Hub>) -> {M.join(seen(m), nx, ny, hs) == M.join(m, nx, ny, hs) : +List<M.Hub>}:
  match m:
    case None{}:
      {==}
    case Some{M.Spot{k, b, x, y, o}}:
      match b x y:
        case Game.Smelter{} 0n _:
          {==}
        case Game.Smelter{} 1n+i 0n:
          {==}
        case Game.Smelter{} 1n+i 1n+j:
          {==}
        case Game.Node{} _ _:
          {==}
        case Game.Conveyor{} _ _:
          {==}
        case Game.Titanium{} _ _:
          {==}

def port_found(+ts: +List<Game.Tile>, +x: Nat, +y: Nat) -> {M.port_of(M.find(turned(ts), 0n, x, y)) == M.port_of(M.find(ts, 0n, x, y)) : Maybe<&2, Nat>}:
  %Equal.sym(Maybe<&2, M.Spot>, M.find(turned(ts), 0n, x, y), seen(M.find(ts, 0n, x, y)), find_turn(ts, 0n, x, y)) :
    {M.port_of(_) == M.port_of(M.find(ts, 0n, x, y)) : Maybe<&2, Nat>}
  port_seen(M.find(ts, 0n, x, y))

def outs_turn(ts: +List<Game.Tile>, +k: Nat, +x: Nat, +y: Nat) -> {M.outs(turned(ts), k, x, y) == M.outs(ts, k, x, y) : +List<M.Exit>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, +bx, +by, +r, ls}, +t}:
      match b:
        case Game.Smelter{}:
          outs_turn(t, 1n+k, x, y)
        case Game.Node{}:
          outs_turn(t, 1n+k, x, y)
        case Game.Conveyor{}:
          Equal.cong(+List<M.Exit>, +List<M.Exit>, z => M.out_of(M.touch(x, y, bx, by), k, r, z), M.outs(turned(t), 1n+k, x, y),
            M.outs(t, 1n+k, x, y), outs_turn(t, 1n+k, x, y))
        case Game.Titanium{}:
          Equal.cong(+List<M.Exit>, +List<M.Exit>, z => M.out_of(M.touch(x, y, bx, by), k, r, z), M.outs(turned(t), 1n+k, x, y),
            M.outs(t, 1n+k, x, y), outs_turn(t, 1n+k, x, y))

def find_at_turn(+ts: +List<Game.Tile>, at: Nat & Nat) -> {M.find_at(turned(ts), at) == seen(M.find_at(ts, at)) : Maybe<&2, M.Spot>}:
  match at:
    case (+x, +y):
      find_turn(ts, 0n, x, y)

def port_turn(port: Bool, +speed: U32, +r: Game.Rot, +ts: +List<Game.Tile>, +x: Nat, +y: Nat) ->
    {M.port_track(port, speed, r, turned(ts), x, y) == M.port_track(port, speed, r, ts, x, y) : M.Part}:
  match port:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, M.Spot>, M.find_at(turned(ts), M.front(r, x, y)), seen(M.find_at(ts, M.front(r, x, y))), find_at_turn(ts, M.front(r, x, y))) :
        {M.track(speed, r, _) == M.track(speed, r, M.find_at(ts, M.front(r, x, y))) : M.Part}
      track_seen(speed, r, M.find_at(ts, M.front(r, x, y)))

def parts_turn(rest: +List<Game.Tile>, +ts: +List<Game.Tile>, +b: M.Box, +p: M.Power) ->
    {M.parts(turned(rest), turned(ts), M.Nominal{}, b, p) == M.parts(rest, ts, M.Nominal{}, b, p) : +List<M.Part>}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, +x, +y, +r, ls}, +t}:
      match k:
        case Game.Smelter{}:
          Same.cons_eq(M.oven(M.Nominal{}, M.powered(p, x, y), M.outs(turned(ts), 0n, x, y)),
            M.oven(M.Nominal{}, M.powered(p, x, y), M.outs(ts, 0n, x, y)),
            M.parts(turned(t), turned(ts), M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, p),
            Equal.cong(+List<M.Exit>, M.Part, z => M.oven(M.Nominal{}, M.powered(p, x, y), z), M.outs(turned(ts), 0n, x, y),
              M.outs(ts, 0n, x, y), outs_turn(ts, 0n, x, y)), parts_turn(t, ts, b, p))
        case Game.Conveyor{}:
          Same.cons_eq(M.port_track(M.is_sink(b, x, y, r), 18790482, r, turned(ts), x, y),
            M.port_track(M.is_sink(b, x, y, r), 18790482, r, ts, x, y),
            M.parts(turned(t), turned(ts), M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, p),
            port_turn(M.is_sink(b, x, y, r), 18790482, r, ts, x, y), parts_turn(t, ts, b, p))
        case Game.Titanium{}:
          Same.cons_eq(M.port_track(M.is_sink(b, x, y, r), 43003360, r, turned(ts), x, y),
            M.port_track(M.is_sink(b, x, y, r), 43003360, r, ts, x, y),
            M.parts(turned(t), turned(ts), M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, p),
            port_turn(M.is_sink(b, x, y, r), 43003360, r, ts, x, y), parts_turn(t, ts, b, p))
        case Game.Node{}:
          Same.cons_eq(M.Fixed{}, M.Fixed{}, M.parts(turned(t), turned(ts), M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, p), {==}, parts_turn(t, ts, b, p))

def boxed_turn(ts: +List<Game.Tile>, b: M.Box) -> {M.box(turned(ts), b) == M.box(ts, b) : M.Box}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, +x, +y, r, ls}, t}:
      match b:
        case M.Box{+l, +o, +i}:
          boxed_turn(t, M.Box{Nat.min(l, x), Nat.min(o, y), Nat.max(i, Nat.sub(Nat.add(x, Game.size(k)), 1n))})

def box_of_turn(ts: +List<Game.Tile>) -> {M.box_of(turned(ts)) == M.box_of(ts) : M.Box}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, +x, +y, r, ls}, t}:
      boxed_turn(t, M.Box{x, y, Nat.sub(Nat.add(x, Game.size(k)), 1n)})

def order_turn(ts: +List<Game.Tile>, +k: Nat) -> {M.order(turned(ts), k) == M.order(ts, k) : +List<Nat>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, r, ls}, +t}:
      match b:
        case Game.Node{}:
          order_turn(t, 1n+k)
        case Game.Smelter{}:
          Equal.cong(+List<Nat>, +List<Nat>, z => k <> z, M.order(turned(t), 1n+k), M.order(t, 1n+k), order_turn(t, 1n+k))
        case Game.Conveyor{}:
          Equal.cong(+List<Nat>, +List<Nat>, z => k <> z, M.order(turned(t), 1n+k), M.order(t, 1n+k), order_turn(t, 1n+k))
        case Game.Titanium{}:
          Equal.cong(+List<Nat>, +List<Nat>, z => k <> z, M.order(turned(t), 1n+k), M.order(t, 1n+k), order_turn(t, 1n+k))

def nodes_turn(ts: +List<Game.Tile>) -> {M.count_nodes(turned(ts)) == M.count_nodes(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, r, ls}, +t}:
      match b:
        case Game.Node{}:
          A.succ_cong(M.count_nodes(turned(t)), M.count_nodes(t), nodes_turn(t))
        case Game.Smelter{}:
          nodes_turn(t)
        case Game.Conveyor{}:
          nodes_turn(t)
        case Game.Titanium{}:
          nodes_turn(t)

def smelters_turn(ts: +List<Game.Tile>) -> {M.count_smelters(turned(ts)) == M.count_smelters(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, r, ls}, +t}:
      match b:
        case Game.Node{}:
          smelters_turn(t)
        case Game.Smelter{}:
          A.succ_cong(M.count_smelters(turned(t)), M.count_smelters(t), smelters_turn(t))
        case Game.Conveyor{}:
          smelters_turn(t)
        case Game.Titanium{}:
          smelters_turn(t)

def lowest_turn(ts: +List<Game.Tile>, +a: P.Axis, +b: Nat) -> {P.lowest(turned(ts), a, b) == P.lowest(ts, a, b) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, x, y, r, ls}, +t}:
      Equal.cong(Nat, Nat, z => Nat.min(P.pick(a, x, y), z), P.lowest(turned(t), a, b), P.lowest(t, a, b), lowest_turn(t, a, b))

def low_turn(ts: +List<Game.Tile>, +a: P.Axis) -> {P.low(turned(ts), a) == P.low(ts, a) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, +x, +y, r, ls}, +t}:
      lowest_turn(t, a, P.pick(a, x, y))

def high_turn(ts: +List<Game.Tile>, +a: P.Axis) -> {P.high(turned(ts), a) == P.high(ts, a) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, x, y, r, ls}, +t}:
      Equal.cong(Nat, Nat, z => Nat.max(Nat.add(P.pick(a, x, y), Game.size(k)), z), P.high(turned(t), a), P.high(t, a), high_turn(t, a))

def filled_turn(ts: +List<Game.Tile>) -> {P.filled(turned(ts)) == P.filled(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, x, y, r, ls}, t}:
      {==}

def roof_turn(ts: +List<Game.Tile>, +a: P.Axis, +d: Nat) -> {P.roof(turned(ts), a, d) == P.roof(ts, a, d) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+k, +x, +y, +r, +ls}, +t}:
      Equal.cong(Bool, Bool, z => Bool.and(Nat.is_le(P.edge(a, Game.Tile{k, x, y, turn(k, r), ls}), d), z), P.roof(turned(t), a, d), P.roof(t, a, d),
        roof_turn(t, a, d))

def span_turn(+ts: +List<Game.Tile>, +a: P.Axis) -> {P.span(turned(ts), a) == P.span(ts, a) : Nat}:
  %Equal.sym(Nat, P.high(turned(ts), a), P.high(ts, a), high_turn(ts, a)) : {Nat.sub(_, P.low(turned(ts), a)) == P.span(ts, a) : Nat}
  %Equal.sym(Nat, P.low(turned(ts), a), P.low(ts, a), low_turn(ts, a)) : {Nat.sub(P.high(ts, a), _) == P.span(ts, a) : Nat}
  {==}

def apart_turn(us: +List<Game.Tile>, +b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>) ->
    {P.apart(turned(us), Game.Tile{b, x, y, turn(b, r), ls}) == P.apart(us, Game.Tile{b, x, y, r, ls}) : Bool}:
  match us:
    case Nil{}:
      {==}
    case Con{Game.Tile{+k, +i, +j, +o, +ms}, +more}:
      Equal.cong(Bool, Bool, z => Bool.and(Bool.not(P.overlap(Game.Tile{b, x, y, turn(b, r), ls}, Game.Tile{k, i, j, turn(k, o), ms})), z),
        P.apart(turned(more), Game.Tile{b, x, y, turn(b, r), ls}), P.apart(more, Game.Tile{b, x, y, r, ls}), apart_turn(more, b, x, y, r, ls))

def separate_turn(ts: +List<Game.Tile>) -> {P.separate(turned(ts)) == P.separate(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, +ls}, +t}:
      %Equal.sym(Bool, P.apart(turned(t), Game.Tile{b, x, y, turn(b, r), ls}), P.apart(t, Game.Tile{b, x, y, r, ls}),
        apart_turn(t, b, x, y, r, ls)) :
          {Bool.and(_, P.separate(turned(t))) == P.separate(Game.Tile{b, x, y, r, ls} <> t) : Bool}
      Equal.cong(Bool, Bool, z => Bool.and(P.apart(t, Game.Tile{b, x, y, r, ls}), z), P.separate(turned(t)), P.separate(t), separate_turn(t))

def le_turn(+ts: +List<Game.Tile>, +a: P.Axis) -> {Nat.is_le(P.span(turned(ts), a), 128n) == Nat.is_le(P.span(ts, a), 128n) : Bool}:
  Equal.cong(Nat, Bool, z => Nat.is_le(z, 128n), P.span(turned(ts), a), P.span(ts, a), span_turn(ts, a))

def placeable_turn(+ts: +List<Game.Tile>) ->
    {P.placeable(Game.Layout{0n, 0n, turned(ts)}) == P.placeable(Game.Layout{0n, 0n, ts}) : Bool}:
  +us = turned(ts)
  +wide = Nat.is_le(P.span(ts, P.X{}), 128n)
  +tall = Nat.is_le(P.span(ts, P.Y{}), 128n)
  Same.and_eq(P.filled(us), P.filled(ts), Bool.and(Nat.is_le(P.span(us, P.X{}), 128n), Bool.and(Nat.is_le(P.span(us, P.Y{}), 128n), P.separate(us))),
    Bool.and(wide, Bool.and(tall, P.separate(ts))), filled_turn(ts),
    Same.and_eq(Nat.is_le(P.span(us, P.X{}), 128n), wide, Bool.and(Nat.is_le(P.span(us, P.Y{}), 128n), P.separate(us)),
      Bool.and(tall, P.separate(ts)), le_turn(ts, P.X{}),
      Same.and_eq(Nat.is_le(P.span(us, P.Y{}), 128n), tall, P.separate(us), P.separate(ts), le_turn(ts, P.Y{}), separate_turn(ts))))

def is_port_turn(+ts: +List<Game.Tile>, +x: Nat, +y: Nat) -> {M.is_port(turned(ts), x, y) == M.is_port(ts, x, y) : Bool}:
  Equal.cong(Maybe<&2, Nat>, Bool, z => Maybe.is_some(&2, Nat, z), M.port_of(M.find(turned(ts), 0n, 1n+x, 1n+y)),
    M.port_of(M.find(ts, 0n, 1n+x, 1n+y)), port_found(ts, 1n+x, 1n+y))

def ports_turn(+ts: +List<Game.Tile>, b: M.Box) -> {M.ports(turned(ts), b) == M.ports(ts, b) : Bool}:
  match b:
    case M.Box{+l, +o, +i}:
      +us = turned(ts)
      Same.and_eq(Nat.is_lt(l, i), Nat.is_lt(l, i), Bool.and(M.is_port(us, l, o), Bool.and(M.is_port(us, l, 1n+o), M.is_port(us, i, o))),
        Bool.and(M.is_port(ts, l, o), Bool.and(M.is_port(ts, l, 1n+o), M.is_port(ts, i, o))), {==},
        Same.and_eq(M.is_port(us, l, o), M.is_port(ts, l, o), Bool.and(M.is_port(us, l, 1n+o), M.is_port(us, i, o)),
          Bool.and(M.is_port(ts, l, 1n+o), M.is_port(ts, i, o)), is_port_turn(ts, l, o),
          Same.and_eq(M.is_port(us, l, 1n+o), M.is_port(ts, l, 1n+o), M.is_port(us, i, o), M.is_port(ts, i, o), is_port_turn(ts, l, 1n+o),
            is_port_turn(ts, i, o))))

def ports_of_turn(+ts: +List<Game.Tile>) -> {M.ports(turned(ts), M.box_of(turned(ts))) == M.ports(ts, M.box_of(ts)) : Bool}:
  %Equal.sym(M.Box, M.box_of(turned(ts)), M.box_of(ts), box_of_turn(ts)) : {M.ports(turned(ts), _) == M.ports(ts, M.box_of(ts)) : Bool}
  ports_turn(ts, M.box_of(ts))

def trial_turn(+ts: +List<Game.Tile>) -> {M.trial.tiles(turned(ts)) == M.trial.tiles(ts) : Bool}:
  +us = turned(ts)
  Same.and_eq(Nat.is_eq(M.count_nodes(us), 1n), Nat.is_eq(M.count_nodes(ts), 1n),
    Bool.and(Nat.is_lt(0n, M.count_smelters(us)), M.ports(us, M.box_of(us))),
    Bool.and(Nat.is_lt(0n, M.count_smelters(ts)), M.ports(ts, M.box_of(ts))),
    Equal.cong(Nat, Bool, z => Nat.is_eq(z, 1n), M.count_nodes(us), M.count_nodes(ts), nodes_turn(ts)),
    Same.and_eq(Nat.is_lt(0n, M.count_smelters(us)), Nat.is_lt(0n, M.count_smelters(ts)), M.ports(us, M.box_of(us)), M.ports(ts, M.box_of(ts)),
      Equal.cong(Nat, Bool, z => Nat.is_lt(0n, z), M.count_smelters(us), M.count_smelters(ts), smelters_turn(ts)), ports_of_turn(ts)))

def accepted_turn(+ts: +List<Game.Tile>) -> {Same.accepted(turned(ts)) == Same.accepted(ts) : Bool}:
  Same.and_eq(P.placeable(Game.Layout{0n, 0n, turned(ts)}), P.placeable(Game.Layout{0n, 0n, ts}), M.trial.tiles(turned(ts)), M.trial.tiles(ts),
    placeable_turn(ts), trial_turn(ts))

def link_turn(again: Bool, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +x: Nat, +y: Nat, +hs: +List<M.Hub>) ->
    {M.link.if(again, turned(ts), nx, ny, x, y, hs) == M.link.if(again, ts, nx, ny, x, y, hs) : +List<M.Hub>}:
  match again:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, M.Spot>, M.find(turned(ts), 0n, 1n+x, 1n+y), seen(M.find(ts, 0n, 1n+x, 1n+y)), find_turn(ts, 0n, 1n+x, 1n+y)) :
        {M.join(_, nx, ny, hs) == M.join(M.find(ts, 0n, 1n+x, 1n+y), nx, ny, hs) : +List<M.Hub>}
      join_seen(M.find(ts, 0n, 1n+x, 1n+y), nx, ny, hs)

def links_turn(ks: +List<Game.Link>, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>) ->
    {M.link_all(ks, turned(ts), nx, ny, hs) == M.link_all(ks, ts, nx, ny, hs) : +List<M.Hub>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      %Equal.sym(+List<M.Hub>, M.link.if(M.linked_at(hs, x, y), turned(ts), nx, ny, x, y, hs), M.link.if(M.linked_at(hs, x, y), ts, nx, ny, x, y, hs),
          link_turn(M.linked_at(hs, x, y), ts, nx, ny, x, y, hs)) :
        {M.link_all(r, turned(ts), nx, ny, _) == M.link_all(Game.Link{x, y} <> r, ts, nx, ny, hs) : +List<M.Hub>}
      links_turn(r, ts, nx, ny, M.link.if(M.linked_at(hs, x, y), ts, nx, ny, x, y, hs))

def grid_turn(rest: +List<Game.Tile>, +ts: +List<Game.Tile>) -> {M.grid(turned(rest), turned(ts)) == M.grid(rest, ts) : M.Power}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, +x, +y, r, +ls}, t}:
      match b:
        case Game.Node{}:
          Equal.cong(+List<M.Hub>, M.Power, z => M.grid.at(z, x, y), M.link_all(ls, turned(ts), x, y, Nil{}), M.link_all(ls, ts, x, y, Nil{}),
            links_turn(ls, ts, x, y, Nil{}))
        case Game.Smelter{}:
          grid_turn(t, ts)
        case Game.Conveyor{}:
          grid_turn(t, ts)
        case Game.Titanium{}:
          grid_turn(t, ts)

def feeds_eq(-a: +List<M.Part>, +b: +List<M.Part>, -c: Maybe<&2, Nat>, +d: Maybe<&2, Nat>, -e: Maybe<&2, Nat>,
  +f: Maybe<&2, Nat>, +r: R.Rate, +s: R.Rate, x: {a == b : +List<M.Part>}, y: {c == d : Maybe<&2, Nat>},
  z: {e == f : Maybe<&2, Nat>}) ->
    {M.Machine{a, M.Feed{c, r}, M.Feed{e, s}} == M.Machine{b, M.Feed{d, r}, M.Feed{f, s}} : M.Machine}:
  %Equal.sym(+List<M.Part>, a, b, x) : {M.Machine{_, M.Feed{c, r}, M.Feed{e, s}} == M.Machine{b, M.Feed{d, r}, M.Feed{f, s}} : M.Machine}
  %Equal.sym(Maybe<&2, Nat>, c, d, y) : {M.Machine{b, M.Feed{_, r}, M.Feed{e, s}} == M.Machine{b, M.Feed{d, r}, M.Feed{f, s}} : M.Machine}
  %Equal.sym(Maybe<&2, Nat>, e, f, z) : {M.Machine{b, M.Feed{d, r}, M.Feed{_, s}} == M.Machine{b, M.Feed{d, r}, M.Feed{f, s}} : M.Machine}
  {==}

def built_turn(+ts: +List<Game.Tile>, b: M.Box, +p: M.Power, q: R.Request) -> {Same.built(turned(ts), b, p, q) == Same.built(ts, b, p, q) : M.Machine}:
  match b q:
    case M.Box{+l, +o, +i} R.Request{w, +c, +s}:
      feeds_eq(M.parts(turned(ts), turned(ts), M.Nominal{}, M.Box{l, o, i}, p), M.parts(ts, ts, M.Nominal{}, M.Box{l, o, i}, p),
        M.port_of(M.find(turned(ts), 0n, 1n+l, 1n+o)), M.port_of(M.find(ts, 0n, 1n+l, 1n+o)),
        M.port_of(M.find(turned(ts), 0n, 1n+l, 2n+o)), M.port_of(M.find(ts, 0n, 1n+l, 2n+o)),
        R.per_tick(c), R.per_tick(s), parts_turn(ts, ts, M.Box{l, o, i}, p), port_found(ts, 1n+l, 1n+o), port_found(ts, 1n+l, 2n+o))

def start_turn(+ts: +List<Game.Tile>, +p: M.Power, +q: R.Request) -> {Same.start(turned(ts), p, q) == Same.start(ts, p, q) : M.Live}:
  Same.start_eq(Same.built(turned(ts), M.box_of(turned(ts)), p, q), Same.built(ts, M.box_of(ts), p, q), M.order(turned(ts), 0n), M.order(ts, 0n),
    Same.accepted(turned(ts)), Same.accepted(ts),
    (%Equal.sym(M.Box, M.box_of(turned(ts)), M.box_of(ts), box_of_turn(ts)) :
        {Same.built(turned(ts), _, p, q) == Same.built(ts, M.box_of(ts), p, q) : M.Machine};
      built_turn(ts, M.box_of(ts), p, q)), order_turn(ts, 0n), accepted_turn(ts))

def turned_runs(+q: R.Request, +w: Nat, +h: Nat, +ts: +List<Game.Tile>, +n: Nat, runs: Runs.runs(q, Game.Layout{w, h, ts}, n)) ->
    Runs.runs(q, Game.Layout{w, h, turned(ts)}, n):
  +us = turned(ts)
  +r = M.split(q, Nat.sub(n, 1n))
  Same.carry(q, Game.Layout{w, h, ts}, Game.Layout{w, h, us}, n,
    (%Equal.sym(M.Power, M.grid(us, us), M.grid(ts, ts), grid_turn(ts, ts)) : {Same.start(ts, M.grid(ts, ts), r) == Same.start(us, _, r) : M.Live}
     Equal.sym(M.Live, Same.start(us, M.grid(ts, ts), r), Same.start(ts, M.grid(ts, ts), r), start_turn(ts, M.grid(ts, ts), r))), runs)

def valid_turn(+w: Nat, +h: Nat, +ts: +List<Game.Tile>) ->
    {P.valid(Game.Layout{w, h, turned(ts)}) == P.valid(Game.Layout{w, h, ts}) : Bool}:
  +us = turned(ts)
  +a = Bool.and(P.roof(us, P.X{}, w), Bool.and(P.roof(us, P.Y{}, h), P.separate(us)))
  +b = Bool.and(P.roof(ts, P.X{}, w), Bool.and(P.roof(ts, P.Y{}, h), P.separate(ts)))
  Equal.cong(Bool, Bool, z => Bool.and(Nat.is_le(1n, w), Bool.and(Nat.is_le(w, 128n), Bool.and(Nat.is_le(1n, h), Bool.and(Nat.is_le(h, 128n), z)))),
    Bool.and(P.filled(us), a), Bool.and(P.filled(ts), b),
    Same.and_eq(P.filled(us), P.filled(ts), a, b, filled_turn(ts),
      Same.and_eq(P.roof(us, P.X{}, w), P.roof(ts, P.X{}, w), Bool.and(P.roof(us, P.Y{}, h), P.separate(us)),
        Bool.and(P.roof(ts, P.Y{}, h), P.separate(ts)), roof_turn(ts, P.X{}, w),
        Same.and_eq(P.roof(us, P.Y{}, h), P.roof(ts, P.Y{}, h), P.separate(us), P.separate(ts), roof_turn(ts, P.Y{}, h),
          separate_turn(ts)))))

def tight_turn(+w: Nat, +h: Nat, +ts: +List<Game.Tile>) ->
    {Msch.tight(Game.Layout{w, h, turned(ts)}) == Msch.tight(Game.Layout{w, h, ts}) : Bool}:
  +us = turned(ts)
  +a = Bool.and(Nat.is_eq(P.low(us, P.X{}), 0n), Nat.is_eq(P.low(us, P.Y{}), 0n))
  +b = Bool.and(Nat.is_eq(P.low(ts, P.X{}), 0n), Nat.is_eq(P.low(ts, P.Y{}), 0n))
  Same.and_eq(Nat.is_eq(w, P.span(us, P.X{})), Nat.is_eq(w, P.span(ts, P.X{})), Bool.and(Nat.is_eq(h, P.span(us, P.Y{})), a),
    Bool.and(Nat.is_eq(h, P.span(ts, P.Y{})), b),
    Equal.cong(Nat, Bool, z => Nat.is_eq(w, z), P.span(us, P.X{}), P.span(ts, P.X{}), span_turn(ts, P.X{})),
    Same.and_eq(Nat.is_eq(h, P.span(us, P.Y{})), Nat.is_eq(h, P.span(ts, P.Y{})), a, b,
      Equal.cong(Nat, Bool, z => Nat.is_eq(h, z), P.span(us, P.Y{}), P.span(ts, P.Y{}), span_turn(ts, P.Y{})),
      Same.and_eq(Nat.is_eq(P.low(us, P.X{}), 0n), Nat.is_eq(P.low(ts, P.X{}), 0n), Nat.is_eq(P.low(us, P.Y{}), 0n),
        Nat.is_eq(P.low(ts, P.Y{}), 0n),
        Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), P.low(us, P.X{}), P.low(ts, P.X{}), low_turn(ts, P.X{})),
        Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), P.low(us, P.Y{}), P.low(ts, P.Y{}), low_turn(ts, P.Y{})))))

def hit_turn(ts: +List<Game.Tile>, +i: Nat, +j: Nat) ->
    {Msch.hit(turned(ts), Game.Link{i, j}) == Msch.hit(ts, Game.Link{i, j}) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, ls}, +t}:
      Equal.cong(Bool, Bool, z => Bool.or(Msch.takes(Msch.bare(b, x, y, r), Game.Link{i, j}), z), Msch.hit(turned(t), Game.Link{i, j}),
        Msch.hit(t, Game.Link{i, j}), hit_turn(t, i, j))

def aimed_turn(ks: +List<Game.Link>, +b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot, +ts: +List<Game.Tile>) ->
    {Msch.aimed(Msch.bare(b, x, y, turn(b, r)) <> turned(ts), ks) == Msch.aimed(Msch.bare(b, x, y, r) <> ts, ks) : Bool}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+i, +j}, +more}:
      +k = {Game.Link{i, j} : Game.Link}
      Same.and_eq(Msch.hit(Msch.bare(b, x, y, turn(b, r)) <> turned(ts), k), Msch.hit(Msch.bare(b, x, y, r) <> ts, k),
        Msch.aimed(Msch.bare(b, x, y, turn(b, r)) <> turned(ts), more), Msch.aimed(Msch.bare(b, x, y, r) <> ts, more),
        Equal.cong(Bool, Bool, z => Bool.or(Msch.takes(Msch.bare(b, x, y, r), k), z), Msch.hit(turned(ts), k), Msch.hit(ts, k),
          hit_turn(ts, i, j)), aimed_turn(more, b, x, y, r, ts))

def neat_turn(us: +List<Game.Tile>, +ts: +List<Game.Tile>) -> {Msch.neat(turned(ts), turned(us)) == Msch.neat(ts, us) : Bool}:
  match us:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, +ls}, +more}:
      Same.and_eq(Msch.aimed(Msch.bare(b, x, y, turn(b, r)) <> turned(ts), ls), Msch.aimed(Msch.bare(b, x, y, r) <> ts, ls),
        Msch.neat(turned(ts), turned(more)), Msch.neat(ts, more), aimed_turn(ls, b, x, y, r, ts), neat_turn(more, ts))

def one_wired(b: Game.Block, -x: Nat, -y: Nat, -r: Game.Rot, -ls: +List<Game.Link>) ->
    {Msch.wired(Game.Tile{b, x, y, turn(b, r), ls}) == Msch.wired(Game.Tile{b, x, y, r, ls}) : Bool}:
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      {==}

def wired_turn(ts: +List<Game.Tile>) -> {Msch.all_wired(turned(ts)) == Msch.all_wired(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, +ls}, +t}:
      Same.and_eq(Msch.wired(Game.Tile{b, x, y, turn(b, r), ls}), Msch.wired(Game.Tile{b, x, y, r, ls}),
        Msch.all_wired(turned(t)), Msch.all_wired(t), one_wired(b, x, y, r, ls), wired_turn(t))

def normal_turn(+w: Nat, +h: Nat, +ts: +List<Game.Tile>) ->
    {Msch.normal(Game.Layout{w, h, turned(ts)}) == Msch.normal(Game.Layout{w, h, ts}) : Bool}:
  +us = turned(ts)
  +l = {Game.Layout{w, h, us} : Game.Layout}
  +k = {Game.Layout{w, h, ts} : Game.Layout}
  Same.and_eq(P.valid(l), P.valid(k), Bool.and(Msch.tight(l), Bool.and(Msch.neat(us, us), Msch.all_wired(us))),
    Bool.and(Msch.tight(k), Bool.and(Msch.neat(ts, ts), Msch.all_wired(ts))), valid_turn(w, h, ts),
    Same.and_eq(Msch.tight(l), Msch.tight(k), Bool.and(Msch.neat(us, us), Msch.all_wired(us)),
      Bool.and(Msch.neat(ts, ts), Msch.all_wired(ts)), tight_turn(w, h, ts),
      Same.and_eq(Msch.neat(us, us), Msch.neat(ts, ts), Msch.all_wired(us), Msch.all_wired(ts), neat_turn(ts, ts), wired_turn(ts))))

# Same.simple, turned
# -------------------

def tile_dress(b: Game.Block, -x: Nat, -y: Nat, -r: Game.Rot, -old: +List<Game.Link>, -ks: +List<Game.Link>) ->
    {Game.Tile{b, x, y, turn(b, r), Same.plug(b, ks)} == dress(ks, Game.Tile{b, x, y, r, old}) : Game.Tile}:
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      {==}

def dressed_rewire(ts: +List<Game.Tile>, +ks: +List<Game.Link>) -> {turned(Same.rewire(ts, ks)) == dressed(ts, ks) : +List<Game.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, +ls}, +t}:
      %tile_dress(b, x, y, r, ls, ks) :
        {turned(Same.rewire(Game.Tile{b, x, y, r, ls} <> t, ks)) == _ <> dressed(t, ks) : +List<Game.Tile>}
      Equal.cong(+List<Game.Tile>, +List<Game.Tile>, z => Game.Tile{b, x, y, turn(b, r), Same.plug(b, ks)} <> z,
        turned(Same.rewire(t, ks)), dressed(t, ks), dressed_rewire(t, ks))

def picked_in(b: Bool, +c: Game.Link, -s: +List<Game.Link>, +r: +List<Game.Link>, m: F.In(+List<Game.Link>, s, L.subsets(r))) ->
    F.In(+List<Game.Link>, P.keep_link(b, c, s), L.subsets(c <> r)):
  match b:
    case True{}:
      F.in_right(+List<Game.Link>, c <> s, L.subsets(r),
        F.map(~Game.Link, ~(+List<Game.Link>), ~(+List<Game.Link>), ~L.link, c, L.subsets(r)),
        F.in_map(~Game.Link, ~(+List<Game.Link>), ~(+List<Game.Link>), ~L.link, c, s, L.subsets(r), m))
    case False{}:
      F.in_left(+List<Game.Link>, s, L.subsets(r),
        F.map(~Game.Link, ~(+List<Game.Link>), ~(+List<Game.Link>), ~L.link, c, L.subsets(r)), m)

def chosen_in(ts: +List<Game.Tile>, +p: M.Power) -> F.In(+List<Game.Link>, Same.chosen(ts, p), L.subsets(anchors(ts))):
  match ts:
    case Nil{}:
      Inl{{==}}
    case Con{Game.Tile{b, +x, +y, r, ls}, +t}:
      match b:
        case Game.Smelter{}:
          picked_in(Same.want(p, x, y), Game.Link{x, y}, Same.chosen(t, p), anchors(t), chosen_in(t, p))
        case Game.Conveyor{}:
          chosen_in(t, p)
        case Game.Titanium{}:
          chosen_in(t, p)
        case Game.Node{}:
          chosen_in(t, p)

# With plain turns, and as the links of its node the smelters it powers without
# touching them, a normal layout that runs still does.
def few(+r: R.Request, +n: Nat, +l: Game.Layout, +e: Yes(Msch.normal(l)), run: Runs.runs(r, l, n)) -> Few(r, n, l):
  +ks = Same.needed(l)
  +w = P.header(P.X{}, l)
  +h = P.header(P.Y{}, l)
  +us = Same.rewire(P.tiles(l), ks)
  +same = {dressed_rewire(P.tiles(l), ks) : {turned(us) == dressed(P.tiles(l), ks) : +List<Game.Tile>}}
  (ks, chosen_in(P.tiles(l), M.grid(P.tiles(l), P.tiles(l))),
    (%same : Yes(Msch.normal(Game.Layout{w, h, _}))
     Equal.trans(Bool, Msch.normal(Game.Layout{w, h, turned(us)}), Msch.normal(Game.Layout{w, h, us}), True{},
       normal_turn(w, h, us), Same.simple_normal(l, e))),
    %same : Runs.runs(r, Game.Layout{w, h, _}, n)
    turned_runs(r, w, h, us, n, Same.simple_runs(r, l, n, run)))

def few_print(+r: R.Request, +n: Nat, +l: Game.Layout, +e: Yes(Msch.normal(l)), f: Few(r, n, l)) ->
    Print(r, n, P.w(l), P.h(l), P.items(l)):
  (+ls, m, ok, run) = f
  +t = {normal_tight(l, e) : Yes(Msch.tight(l))}
  %tight_wide(l, t) : Print(r, n, _, P.h(l), P.items(l))
  %tight_high(l, t) : Print(r, n, P.header(P.X{}, l), _, P.items(l))
  (P.tiles(l), ls, m,
    works_made(r, n, Game.Layout{P.header(P.X{}, l), P.header(P.Y{}, l), dressed(P.tiles(l), ls)}, ok, run),
    total_items(P.tiles(l)))

def found_score(+r: R.Request, -a: Nat, -c: Nat, +l: Game.Layout, n: Nat,
  +e: Yes(Msch.normal(l)), pos: Yes(Nat.is_lt(0n, n)), run: Runs.runs(r, l, n),
  ea: {a == Nat.mul(n, Nat.mul(P.w(l), P.h(l))) : Nat}, ec: {c == Nat.mul(n, P.items(l)) : Nat}) ->
    Scores.Score(Asked(r), a, c):
  match n:
    case 0n:
      Empty.absurd(Scores.Score(Asked(r), a, c), A.false_true(pos))
    case 1n++k:
      +v = {normal_placed(l, e) : Yes(P.valid(l))}
      (1n+k, P.w(l), P.h(l), P.items(l), {==},
        A.mul_pos(P.w(l), P.h(l), positive(P.w(l), P.span_positive(P.X{}, l, v)),
          positive(P.h(l), P.span_positive(P.Y{}, l, v))), ea, ec, few_print(r, 1n+k, l, e, few(r, 1n+k, l, e, run)))

def print_found(+r: R.Request, -a: Nat, -c: Nat, +n: Nat, +w: Nat, +h: Nat, -c0: Nat, pos: Yes(Nat.is_lt(0n, n)),
  ea: {a == Nat.mul(n, Nat.mul(w, h)) : Nat}, ec: {c == Nat.mul(n, c0) : Nat}, +ts: +List<Game.Tile>,
  e: {P.cost_sum(ts) == c0 : Nat}, ok: Yes(Msch.normal(Game.Layout{w, h, ts})) & Runs.runs(r, Game.Layout{w, h, ts}, n)) ->
    Found(r, a, c):
  (+good, run) = ok
  +l = {Game.Layout{w, h, ts} : Game.Layout}
  +t = {normal_tight(l, good) : Yes(Msch.tight(l))}
  (l, good, n, pos, Msch.normal_valid(l, good), run,
    (%tight_wide(l, t) : {a == Nat.mul(n, Nat.mul(_, P.h(l))) : Nat}
     %tight_high(l, t) : {a == Nat.mul(n, Nat.mul(w, _)) : Nat}
     ea),
    (%Equal.sym(Nat, P.cost_sum(ts), c0, e) : {c == Nat.mul(n, _) : Nat}
     ec))

def score_found(+r: R.Request, -a: Nat, -c: Nat, s: Scores.Score(Asked(r), a, c)) -> Found(r, a, c):
  (+n, +w, +h, c0, pos, solid, ea, ec, (+ts, +ls, m, ok, e)) = s
  print_found(r, a, c, n, w, h, c0, pos, ea, ec, dressed(ts, ls),
    Equal.trans(Nat, P.cost_sum(dressed(ts, ls)), L.total(dressed(ts, ls)), c0,
      Equal.sym(Nat, L.total(dressed(ts, ls)), P.cost_sum(dressed(ts, ls)), total_items(dressed(ts, ls))),
      Equal.trans(Nat, L.total(dressed(ts, ls)), L.total(ts), c0, dressed_total(ts, ls), e)),
    works_parts(r, n, Game.Layout{w, h, dressed(ts, ls)}, ok))

def no_found(+r: R.Request, -a: Nat, -c: Nat,
  none: Scores.Score(Asked(r), a, c) -> Empty, f: Found(r, a, c)) -> Empty:
  (l, e, n, pos, v, run, ea, ec) = f
  none(found_score(r, a, c, l, n, e, pos, run, ea, ec))

def settle(+r: R.Request, -a: Nat, -c: Nat, d: G.decide(Scores.Score(Asked(r), a, c))) -> G.decide(Found(r, a, c)):
  match d:
    case Inl{s}:
      Inl{score_found(r, a, c, s)}
    case Inr{none}:
      Inr{f => no_found(r, a, c, none, f)}

# Every request, area and cost: a normal layout that meets the request at that
# score, or a proof that there is none.
law search:
  for +r: R.Request
  for +a: Nat
  for +c: Nat
  G.decide(Found(r, a, c))

def search(r, a, c):
  settle(r, a, c, scored(r, a, c))

def hit(-T: Type, d: G.decide(T)) -> Bool:
  match d:
    case Inl{yes}:
      True{}
    case Inr{no}:
      False{}

def missed(-T: Type, d: G.decide(T), e: {hit(T, d) == False{} : Bool}, x: T) -> Empty:
  match d:
    case Inl{y}:
      A.false_true(Equal.sym(Bool, True{}, False{}, e))
    case Inr{no}:
      no(x)

# A search that comes back empty, as a proof.
law refuted:
  for +r: R.Request
  for +a: Nat
  for +c: Nat
  for e: {hit(Found(r, a, c), search(r, a, c)) == False{} : Bool}
  for f: Found(r, a, c)
  Empty

def refuted(r, a, c, e, f):
  missed(Found(r, a, c), search(r, a, c), e, f)

def struck(-T: Type, d: G.decide(T), x: T) -> {hit(T, d) == True{} : Bool}:
  match d:
    case Inl{y}:
      {==}
    case Inr{no}:
      Empty.absurd({hit(T, Inr{no}) == True{} : Bool}, no(x))

# The search finds something wherever there is something.
law complete:
  for +r: R.Request
  for +a: Nat
  for +c: Nat
  for f: Found(r, a, c)
  {hit(Found(r, a, c), search(r, a, c)) == True{} : Bool}

def complete(r, a, c, f):
  struck(Found(r, a, c), search(r, a, c), f)
