import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M

# A design with parts of it left open (stored rotations that a run doesn't ask for, the links of the node, the grid) compiled in
# stages. Which blocks have power is a hypothesis, `on`: the links decide it, and a refutation may not rest on lost power.
# Light on purpose: files that evaluate many runs import this one and not Last.bend.

# As Last.faulted.
def faulted(x: B.Live) -> Bool:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      fault

# ---- Only bridges and phase conveyors have a link that counts ----
# A stored link on any other block does nothing, but it keeps Blocks.open_sides from being worked out.

def bridges(+b: B.Block) -> Bool:
  B.same_span(b, B.Bridge{}) || B.same_span(b, B.Phase{})

def keep(yes: Bool, t: B.Tile, rest: +List<B.Tile>) -> +List<B.Tile>:
  match yes:
    case True{}:
      t <> rest
    case False{}:
      rest

def spans(ts: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      keep(bridges(B.block_of(t)), t, spans(r))

def clash_t(+h: {True{} == False{} : Bool}) -> Empty:
  M.clash(Equal.sym(Bool, True{}, False{}, h))

def hit_none(s: Maybe<&2, B.Spot>, b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +h: {bridges(b) == False{} : Bool}) -> {B.link_hit(s, b, x, y, tx, ty) == None{} : Maybe<&2, B.Way>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{qb, qx, qy, qr, qi, qt, ql}}}:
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
          Empty.absurd({B.link_hit(Some{B.Spot{k, B.Tile{qb, qx, qy, qr, qi, qt, ql}}}, B.Bridge{}, x, y, tx, ty) == None{} : Maybe<&2, B.Way>}, clash_t(h))
        case B.Phase{}:
          Empty.absurd({B.link_hit(Some{B.Spot{k, B.Tile{qb, qx, qy, qr, qi, qt, ql}}}, B.Phase{}, x, y, tx, ty) == None{} : Maybe<&2, B.Way>}, clash_t(h))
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
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def link_none(+ps: +List<B.Tile>, t: B.Tile, +h: {bridges(B.block_of(t)) == False{} : Bool}) -> {B.link_way(ps, t) == None{} : Maybe<&2, B.Way>}:
  match t:
    case B.Tile{+b, +x, +y, r, i, to, ls}:
      match to:
        case None{}:
          {==}
        case Some{Game.Link{+tx, +ty}}:
          hit_none(B.find(ps, 0n, tx, ty), b, x, y, tx, ty, h)

def comes_one(b: Bool, +t: B.Tile, +r: +List<B.Tile>, +ps: +List<B.Tile>, +i: Nat, +d: Game.Rot, +h: {bridges(B.block_of(t)) == b : Bool}, +rest: {B.any_comes(r, ps, i, d) == B.any_comes(spans(r), ps, i, d) : Bool}) ->
    {B.any_comes(t <> r, ps, i, d) == B.any_comes(keep(b, t, spans(r)), ps, i, d) : Bool}:
  match b:
    case True{}:
      Equal.cong(Bool, Bool, z => B.comes(B.link_way(ps, t), i, d) || z, B.any_comes(r, ps, i, d), B.any_comes(spans(r), ps, i, d), rest)
    case False{}:
      %Equal.sym(Maybe<&2, B.Way>, B.link_way(ps, t), None{}, link_none(ps, t, h)) : {(B.comes(_, i, d) || B.any_comes(r, ps, i, d)) == B.any_comes(spans(r), ps, i, d) : Bool}
      rest

def comes_same(ts: +List<B.Tile>, +ps: +List<B.Tile>, +i: Nat, +d: Game.Rot) -> {B.any_comes(ts, ps, i, d) == B.any_comes(spans(ts), ps, i, d) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      comes_one(bridges(B.block_of(t)), t, r, ps, i, d, {==}, comes_same(r, ps, i, d))

def sides(+ps: +List<B.Tile>, +i: Nat) -> B.Sides:
  B.Sides{Bool.not(B.any_comes(spans(ps), ps, i, Game.East{})), Bool.not(B.any_comes(spans(ps), ps, i, Game.North{})), Bool.not(B.any_comes(spans(ps), ps, i, Game.West{})), Bool.not(B.any_comes(spans(ps), ps, i, Game.South{}))}

def sides_same(+ps: +List<B.Tile>, +i: Nat) -> {B.open_sides(ps, i) == sides(ps, i) : B.Sides}:
  %comes_same(ps, ps, i, Game.East{}) : {B.open_sides(ps, i) == B.Sides{Bool.not(_), Bool.not(B.any_comes(spans(ps), ps, i, Game.North{})), Bool.not(B.any_comes(spans(ps), ps, i, Game.West{})), Bool.not(B.any_comes(spans(ps), ps, i, Game.South{}))} : B.Sides}
  %comes_same(ps, ps, i, Game.North{}) : {B.open_sides(ps, i) == B.Sides{Bool.not(B.any_comes(ps, ps, i, Game.East{})), Bool.not(_), Bool.not(B.any_comes(spans(ps), ps, i, Game.West{})), Bool.not(B.any_comes(spans(ps), ps, i, Game.South{}))} : B.Sides}
  %comes_same(ps, ps, i, Game.West{}) : {B.open_sides(ps, i) == B.Sides{Bool.not(B.any_comes(ps, ps, i, Game.East{})), Bool.not(B.any_comes(ps, ps, i, Game.North{})), Bool.not(_), Bool.not(B.any_comes(spans(ps), ps, i, Game.South{}))} : B.Sides}
  %comes_same(ps, ps, i, Game.South{}) : {B.open_sides(ps, i) == B.Sides{Bool.not(B.any_comes(ps, ps, i, Game.East{})), Bool.not(B.any_comes(ps, ps, i, Game.North{})), Bool.not(B.any_comes(ps, ps, i, Game.West{})), Bool.not(_)} : B.Sides}
  {==}

# As Blocks.part_of, with those sides.
def part_of(b: B.Block, +rot: Game.Rot, item: Maybe<&2, M.Item>, +t: B.Tile, +ps: +List<B.Tile>, +i: Nat, on: Bool, +ws: +List<B.Way>) -> B.Part:
  match b:
    case B.Bridge{}:
      B.Span{False{}, on, B.link_way(ps, t), sides(ps, i), ws}
    case B.Phase{}:
      B.Span{True{}, on, B.link_way(ps, t), sides(ps, i), ws}
    case +o:
      B.part_of(o, rot, item, t, M.Nominal{}, ps, i, on, ws)

def parts(ts: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +on: +List<Bool>, +orders: +List<B.Row>) -> +List<B.Part>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, ps, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(ps, 0n, t))) <> parts(r, 1n+k, ps, on, orders)

def part_same(b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +t: B.Tile, +ps: +List<B.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>) ->
    {B.part_of(b, rot, item, t, M.Nominal{}, ps, i, on, ws) == part_of(b, rot, item, t, ps, i, on, ws) : B.Part}:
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
      Equal.cong(B.Sides, B.Part, z => B.Span{False{}, on, B.link_way(ps, t), z, ws}, B.open_sides(ps, i), sides(ps, i), sides_same(ps, i))
    case B.Phase{}:
      Equal.cong(B.Sides, B.Part, z => B.Span{True{}, on, B.link_way(ps, t), z, ws}, B.open_sides(ps, i), sides(ps, i), sides_same(ps, i))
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
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def parts_same(ts: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +on: +List<Bool>, +os: +List<B.Row>) -> {B.parts(ts, k, ps, M.Nominal{}, on, os) == parts(ts, k, ps, on, os) : +List<B.Part>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +ws = B.permute(B.row_at(os, k), B.near(ps, 0n, t))
      %part_same(B.block_of(t), B.rot_of(t), B.set_of(t), t, ps, k, B.bool_at(on, k), ws) : {B.parts(t <> r, k, ps, M.Nominal{}, on, os) == _ <> parts(r, 1n+k, ps, on, os) : +List<B.Part>}
      %parts_same(r, 1n+k, ps, on, os) : {B.parts(t <> r, k, ps, M.Nominal{}, on, os) == B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, M.Nominal{}, ps, k, B.bool_at(on, k), ws) <> _ : +List<B.Part>}
      {==}

# As Blocks.plant_of, with the power given.
def wired(s: B.Site, +on: +List<Bool>, luck: B.Luck) -> B.Plant:
  match s:
    case B.Site{+places, feeds, nodes, own}:
      match luck:
        case B.Luck{+orders, used}:
          B.Plant{B.trays(B.has_tray(places), parts(places, 0n, places, on, orders), places, orders), feeds}

# Which blocks of the site have power.
def lights(s: B.Site) -> +List<Bool>:
  match s:
    case B.Site{places, nodes_feeds, nodes, own}:
      B.power(places, nodes, own)

def wired_is(s: B.Site, +on: +List<Bool>, l: B.Luck, +e: {lights(s) == on : +List<Bool>}) -> {B.plant_of(s, M.Nominal{}, l) == wired(s, on, l) : B.Plant}:
  match s l:
    case B.Site{+places, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      %e : {B.plant_of(B.Site{places, feeds, nodes, own}, M.Nominal{}, B.Luck{orders, used}) == wired(B.Site{places, feeds, nodes, own}, _, B.Luck{orders, used}) : B.Plant}
      +pw = B.power(places, nodes, own)
      Equal.cong(+List<B.Part>, B.Plant, z => B.Plant{B.trays(B.has_tray(places), z, places, orders), feeds}, B.parts(places, 0n, places, M.Nominal{}, pw, orders), parts(places, 0n, places, pw, orders), parts_same(places, 0n, places, pw, orders))

# s: the site, p: the plant, x: the state at the start, all written out up to what is open.
law begun_on:
  for +d: B.Design
  for +l: B.Luck
  for +s: B.Site
  for +on: +List<Bool>
  for +p: B.Plant
  for +x: B.State
  for +e: {B.site(d) == s : B.Site}
  for +ok: M.Yes(B.all_modelled(B.tiles_of(d)) && B.apart(B.places_of(s)))
  for +docks: {B.dock_short(s, l) == False{} : Bool}
  for +lit: {lights(s) == on : +List<Bool>}
  for +plant: {wired(s, on, l) == p : B.Plant}
  for +state: {B.start(s, l, False{}) == x : B.State}
  {B.init(B.Job{d, M.Nominal{}, l}) == B.Live{p, x} : B.Live}

def begun_on(d, l, s, on, p, x, e, ok, docks, lit, plant, state):
  +y = B.all_modelled(B.tiles_of(d))
  %Equal.sym(B.Site, B.site(d), s, e) : {B.Live{B.plant_of(_, M.Nominal{}, l), B.start(_, l, Bool.not(y && B.apart(B.places_of(_))) || B.dock_short(_, l))} == B.Live{p, x} : B.Live}
  %Equal.sym(Bool, y && B.apart(B.places_of(s)), True{}, ok) : {B.Live{B.plant_of(s, M.Nominal{}, l), B.start(s, l, Bool.not(_) || B.dock_short(s, l))} == B.Live{p, x} : B.Live}
  %Equal.sym(Bool, B.dock_short(s, l), False{}, docks) : {B.Live{B.plant_of(s, M.Nominal{}, l), B.start(s, l, _)} == B.Live{p, x} : B.Live}
  %Equal.sym(B.Plant, B.plant_of(s, M.Nominal{}, l), wired(s, on, l), wired_is(s, on, l, lit)) : {B.Live{_, B.start(s, l, False{})} == B.Live{p, x} : B.Live}
  %plant : {B.Live{wired(s, on, l), B.start(s, l, False{})} == B.Live{_, x} : B.Live}
  %state : {B.Live{wired(s, on, l), B.start(s, l, False{})} == B.Live{wired(s, on, l), _} : B.Live}
  {==}

# ---- A leak found by running ----

# The blocks can be placed and no replay of plastanium conveyors runs out of fuel.
def stands(+d: B.Design, +l: B.Luck) -> Bool:
  (B.all_modelled(B.tiles_of(d)) && B.apart(B.places_of(B.site(d)))) && Bool.not(B.dock_short(B.site(d), l))

# The print at the start, with that power.
def fresh(+d: B.Design, +on: +List<Bool>, +l: B.Luck) -> B.Live:
  B.Live{wired(B.site(d), on, l), B.start(B.site(d), l, False{})}

def no_true(b: Bool, +e: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(e))
    case False{}:
      {==}

law fresh_is:
  for +d: B.Design
  for +on: +List<Bool>
  for +l: B.Luck
  for +ok: M.Yes(stands(d, l))
  for +lit: {lights(B.site(d)) == on : +List<Bool>}
  {B.init(B.Job{d, M.Nominal{}, l}) == fresh(d, on, l) : B.Live}

def fresh_is(d, on, l, ok, lit):
  +a = B.all_modelled(B.tiles_of(d)) && B.apart(B.places_of(B.site(d)))
  +c = Bool.not(B.dock_short(B.site(d), l))
  begun_on(d, l, B.site(d), on, wired(B.site(d), on, l), B.start(B.site(d), l, False{}), {==}, M.left(a, c, ok), no_true(B.dock_short(B.site(d), l), M.right(a, c, ok)), lit, {==}, {==})

# Coal or sand has left the print k ticks after its start.
law leaks_on:
  for +d: B.Design
  for +on: +List<Bool>
  for +l: B.Luck
  for +k: Nat
  for +ok: M.Yes(stands(d, l))
  for +lit: {lights(B.site(d)) == on : +List<Bool>}
  for +f: M.Yes(faulted(C.run(~B.Live, ~B.step, k, fresh(d, on, l))))
  M.Yes(faulted(C.run(~B.Live, ~B.step, k, B.init(B.Job{d, M.Nominal{}, l}))))

def leaks_on(d, on, l, k, ok, lit, f):
  %Equal.sym(B.Live, B.init(B.Job{d, M.Nominal{}, l}), fresh(d, on, l), fresh_is(d, on, l, ok, lit)) : M.Yes(faulted(C.run(~B.Live, ~B.step, k, _)))
  f
