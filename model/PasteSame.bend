import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./PasteQuiet.bend as Q
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./RuleHome.bend as RH
import ./Timing.bend as T

# Two designs with the same tiles but other power links run exactly alike, if
# the same smelters and linked bridge ends have power (works_powered). So it
# doesn't matter which links the game adds, only who has power through them.

# ---- A start with quiet parts ----

def still(x: B.Live) -> B.Live:
  match x:
    case B.Live{m, s}:
      B.Live{Q.still_plant(m), s}

def fed_still(m: B.Plant, +h: S.Haul, +s: B.State) -> {S.fed(Q.still_plant(m), h, s) == still(S.fed(m, h, s)) : B.Live}:
  match m:
    case B.Plant{parts, feeds}:
      {==}

def state_after(r: B.After) -> B.State:
  match r:
    case B.After{s, report}:
      s

def stepped(+m: B.Plant, r: B.After) -> {B.live_state(B.after(m, r)) == state_after(r) : B.State}:
  match r:
    case B.After{s, report}:
      {==}

def step_still(x: B.Live) -> {B.live_state(B.step(still(x))) == B.live_state(B.step(x)) : B.State}:
  match x:
    case B.Live{+m, +s}:
      +qm = Q.still_plant(m)
      %Equal.sym(B.State, B.live_state(B.after(qm, B.tick(qm, s))), state_after(B.tick(qm, s)), stepped(qm, B.tick(qm, s))) :
        {_ == B.live_state(B.after(m, B.tick(m, s))) : B.State}
      %Equal.sym(B.State, B.live_state(B.after(m, B.tick(m, s))), state_after(B.tick(m, s)), stepped(m, B.tick(m, s))) :
        {state_after(B.tick(qm, s)) == _ : B.State}
      Equal.cong(B.After, B.State, r => state_after(r), B.tick(qm, s), B.tick(m, s), Q.tick_quiet(m, s))

# What is counted reads no part.
def dial_of(s: B.State) -> T.Dial:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      T.Dial{fault, L.clocks(cells)}

def dial_is(x: B.Live) -> {L.dial(x) == dial_of(B.live_state(x)) : T.Dial}:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      {==}

def state_still(x: B.Live) -> {B.live_state(still(x)) == B.live_state(x) : B.State}:
  match x:
    case B.Live{m, s}:
      {==}

def dial_like(+x: B.Live, +y: B.Live, +e: {B.live_state(x) == B.live_state(y) : B.State}) -> {L.dial(x) == L.dial(y) : T.Dial}:
  %Equal.sym(T.Dial, L.dial(x), dial_of(B.live_state(x)), dial_is(x)) : {_ == L.dial(y) : T.Dial}
  %Equal.sym(T.Dial, L.dial(y), dial_of(B.live_state(y)), dial_is(y)) : {dial_of(B.live_state(x)) == _ : T.Dial}
  Equal.cong(B.State, T.Dial, z => dial_of(z), B.live_state(x), B.live_state(y), e)

def work(x: B.Live) -> Nat:
  T.work_on(~B.Live, ~B.step, ~L.dial, x)

def work_still(+x: B.Live) -> {work(still(x)) == work(x) : Nat}:
  %dial_like(still(x), x, state_still(x)) : {work(still(x)) == T.between(M.Float{}, _, L.dial(B.step(x))) : Nat}
  %dial_like(B.step(still(x)), B.step(x), step_still(x)) :
    {work(still(x)) == T.between(M.Float{}, L.dial(still(x)), _) : Nat}
  {==}

def silicon_still(x: B.Live) -> {B.silicon(still(x)) == B.silicon(x) : Nat}:
  match x:
    case B.Live{+m, +s}:
      Equal.cong(B.After, Nat, r => M.silicon_in(B.report_of(r)), B.tick(Q.still_plant(m), s), B.tick(m, s), Q.tick_quiet(m, s))

# ---- The same for all arrivals ----

def after_still(+m: B.Plant, +h: S.Haul, +s: B.State) -> {S.after(Q.still_plant(m), h, s) == S.after(m, h, s) : B.State}:
  %Equal.sym(B.Live, S.fed(Q.still_plant(m), h, s), still(S.fed(m, h, s)), fed_still(m, h, s)) :
    {B.live_state(B.step(_)) == S.after(m, h, s) : B.State}
  step_still(S.fed(m, h, s))

def gained_still(~out: B.Live -> Nat, ~same: @+x:B.Live -> {out(still(x)) == out(x) : Nat}, w: +List<S.Haul>, +m: B.Plant, +s: B.State) ->
    {S.gained(~out, w, Q.still_plant(m), s) == S.gained(~out, w, m, s) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      +qm = Q.still_plant(m)
      +was = S.gained(~out, h <> rest, qm, s)
      %gained_still(~out, ~same, rest, m, S.after(m, h, s)) : {was == Nat.add(out(S.fed(m, h, s)), _) : Nat}
      %after_still(m, h, s) : {was == Nat.add(out(S.fed(m, h, s)), S.gained(~out, rest, qm, _)) : Nat}
      %same(S.fed(m, h, s)) : {was == Nat.add(_, S.gained(~out, rest, qm, S.after(qm, h, s))) : Nat}
      %fed_still(m, h, s) : {was == Nat.add(out(_), S.gained(~out, rest, qm, S.after(qm, h, s))) : Nat}
      {==}

def seen_still(w: +List<S.Haul>, +i: Nat, +m: B.Plant, +s: B.State) ->
    {S.seen(w, i, Q.still_plant(m), s) == S.seen(w, i, m, s) : +List<S.Seen>}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      +qm = Q.still_plant(m)
      +was = S.seen(h <> rest, i, qm, s)
      %seen_still(rest, i, m, S.after(m, h, s)) : {was == S.look(i, h, S.after(m, h, s)) <> _ : +List<S.Seen>}
      %after_still(m, h, s) : {was == S.look(i, h, _) <> S.seen(rest, i, qm, _) : +List<S.Seen>}
      {==}

def fair_still(+gs: +List<Rate.Rate>, +w: +List<S.Haul>, +m: B.Plant, +s: B.State, f: S.Fair(gs, w, Q.still_plant(m), s)) -> S.Fair(gs, w, m, s):
  +i => (%seen_still(w, i, m, s) : S.Enough(S.nth_rate(gs, i), _); f(i))

def fair_back(+gs: +List<Rate.Rate>, +w: +List<S.Haul>, +m: B.Plant, +s: B.State, f: S.Fair(gs, w, m, s)) -> S.Fair(gs, w, Q.still_plant(m), s):
  +i => (%Equal.sym(+List<S.Seen>, S.seen(w, i, Q.still_plant(m), s), S.seen(w, i, m, s), seen_still(w, i, m, s)) :
    S.Enough(S.nth_rate(gs, i), _); f(i))

def Makes(+r: Rate.Rate, +n: Nat, +w: +List<S.Haul>, +c: Nat, +g: Nat) -> Type:
  I.covers(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, g)), c))

def sure_still(~out: B.Live -> Nat, ~same: @+x:B.Live -> {out(still(x)) == out(x) : Nat}, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>,
  x: B.Live, h: S.sure_from(~out, r, n, gs, x)) -> S.sure_from(~out, r, n, gs, still(x)):
  match x:
    case B.Live{+m, +s}:
      (+c, f) = h
      (c, +w => fair => (%Equal.sym(Nat, S.gained(~out, w, Q.still_plant(m), s), S.gained(~out, w, m, s), gained_still(~out, ~same, w, m, s)) :
        Makes(r, n, w, c, _); f(w, fair_still(gs, w, m, s, fair))))

def sure_back(~out: B.Live -> Nat, ~same: @+x:B.Live -> {out(still(x)) == out(x) : Nat}, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>,
  x: B.Live, h: S.sure_from(~out, r, n, gs, still(x))) -> S.sure_from(~out, r, n, gs, x):
  match x:
    case B.Live{+m, +s}:
      (+c, f) = h
      (c, +w => fair => (%gained_still(~out, ~same, w, m, s) : Makes(r, n, w, c, _); f(w, fair_back(gs, w, m, s, fair))))

# From a start to any start with the same quiet parts.
def sure_like(~out: B.Live -> Nat, ~same: @+x:B.Live -> {out(still(x)) == out(x) : Nat}, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>,
  +x: B.Live, +y: B.Live, +e: {still(x) == still(y) : B.Live}, h: S.sure_from(~out, r, n, gs, x)) -> S.sure_from(~out, r, n, gs, y):
  sure_back(~out, ~same, r, n, gs, y, (%e : S.sure_from(~out, r, n, gs, _); sure_still(~out, ~same, r, n, gs, x, h)))

# ---- Who has power ----

# The blocks that power does something for: smelters and bridge ends with a link.
def uses(b: B.Block, way: Maybe<&2, B.Way>) -> Bool:
  match b:
    case B.Smelter{}:
      True{}
    case B.Bridge{}:
      Q.leads(way)
    case B.Phase{}:
      Q.leads(way)
    case o:
      False{}

def served(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, +k: Nat, +on: +List<Bool>) -> +List<Bool>:
  match qs ls:
    case Con{t, r} Con{l, more}:
      Bool.and(uses(B.block_of(t), l), B.bool_at(on, k)) <> served(r, more, 1n+k, on)
    case _ _:
      Nil{}

def quiet_oven(t: M.Timing, on: Bool, ws: +List<B.Way>) -> {Q.quiet(B.oven(t, on, ws)) == B.oven(t, on, ws) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def quiet_lifter(t: M.Timing, item: Maybe<&2, M.Item>) -> {Q.quiet(B.lifter_part(t, item)) == B.lifter_part(t, item) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# A block sees its power only if it uses it.
def part_served(b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +way: Maybe<&2, B.Way>, +sides: B.Sides,
  +timing: M.Timing, +ps: +List<B.Tile>, +on: Bool, +ws: +List<B.Way>) ->
    {Q.quiet(H.part_in(b, rot, item, way, sides, timing, ps, on, ws)) ==
      Q.quiet(H.part_in(b, rot, item, way, sides, timing, ps, Bool.and(uses(b, way), on), ws)) : B.Part}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      match way:
        case None{}:
          {==}
        case Some{w}:
          {==}
    case B.Phase{}:
      match way:
        case None{}:
          {==}
        case Some{w}:
          {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Void{}:
      {==}
    case B.Node{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Plastanium{}:
      {==}

def heads(bs: +List<Bool>) -> Bool:
  match bs:
    case Nil{}:
      False{}
    case Con{b, r}:
      b

def tails(bs: +List<Bool>) -> +List<Bool>:
  match bs:
    case Nil{}:
      Nil{}
    case Con{b, r}:
      r

def parts_served(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, +k: Nat, +ps: +List<B.Tile>, +timing: M.Timing, +on: +List<Bool>,
  +on2: +List<Bool>, +orders: +List<B.Row>, +all: +List<Maybe<&2, B.Way>>, +e: {served(qs, ls, k, on) == served(qs, ls, k, on2) : +List<Bool>}) ->
    {Q.quiets(H.parts_in(qs, ls, k, ps, timing, on, orders, all)) == Q.quiets(H.parts_in(qs, ls, k, ps, timing, on2, orders, all)) : +List<B.Part>}:
  match qs ls:
    case Nil{} _:
      {==}
    case Con{t, r} Nil{}:
      {==}
    case Con{+t, +r} Con{+l, +more}:
      +b = B.block_of(t)
      +ws = B.permute(B.row_at(orders, k), B.near(ps, 0n, t))
      +sd = H.sides_in(all, k)
      +was = Q.quiets(H.parts_in(t <> r, l <> more, k, ps, timing, on, orders, all))
      +one = {Equal.cong(+List<Bool>, Bool, z => heads(z), served(t <> r, l <> more, k, on), served(t <> r, l <> more, k, on2), e) :
        {Bool.and(uses(b, l), B.bool_at(on, k)) == Bool.and(uses(b, l), B.bool_at(on2, k)) : Bool}}
      +two = {Equal.cong(+List<Bool>, +List<Bool>, z => tails(z), served(t <> r, l <> more, k, on), served(t <> r, l <> more, k, on2), e) :
        {served(r, more, 1n+k, on) == served(r, more, 1n+k, on2) : +List<Bool>}}
      +rest2 = Q.quiets(H.parts_in(r, more, 1n+k, ps, timing, on2, orders, all))
      %Equal.sym(B.Part, Q.quiet(H.part_in(b, B.rot_of(t), B.set_of(t), l, sd, timing, ps, B.bool_at(on2, k), ws)),
        Q.quiet(H.part_in(b, B.rot_of(t), B.set_of(t), l, sd, timing, ps, Bool.and(uses(b, l), B.bool_at(on2, k)), ws)),
        part_served(b, B.rot_of(t), B.set_of(t), l, sd, timing, ps, B.bool_at(on2, k), ws)) : {was == _ <> rest2 : +List<B.Part>}
      %one : {was == Q.quiet(H.part_in(b, B.rot_of(t), B.set_of(t), l, sd, timing, ps, _, ws)) <> rest2 : +List<B.Part>}
      %part_served(b, B.rot_of(t), B.set_of(t), l, sd, timing, ps, B.bool_at(on, k), ws) : {was == _ <> rest2 : +List<B.Part>}
      %parts_served(r, more, 1n+k, ps, timing, on, on2, orders, all, two) :
        {was == Q.quiet(H.part_in(b, B.rot_of(t), B.set_of(t), l, sd, timing, ps, B.bool_at(on, k), ws)) <> _ : +List<B.Part>}
      {==}

# ---- Plastanium conveyors are put in the same ----

def stacked_quiet(tray: Bool, +p: B.Part, +dock: B.Dock, +front: Maybe<&2, Nat>, +ws: +List<B.Way>) ->
    {Q.quiet(B.stacked(tray, p, dock, front, ws)) == B.stacked(tray, Q.quiet(p), dock, front, ws) : B.Part}:
  match tray:
    case True{}:
      {==}
    case False{}:
      {==}

def stacks_quiet(ps: +List<B.Part>, +k: Nat, +places: +List<B.Tile>, +rings: +List<B.Ring>, +ds: +List<B.Dock>) ->
    {Q.quiets(B.stacks(ps, k, places, rings, ds)) == B.stacks(Q.quiets(ps), k, places, rings, ds) : +List<B.Part>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +yes = B.is_tray(places, Some{k})
      +d = B.dock_at(ds, Some{k})
      +f = B.pick4(B.four(B.ring_at(rings, k)), B.rot_at(places, Some{k}))
      +ws = B.ring_at(rings, k)
      +was = Q.quiets(B.stacks(p <> r, k, places, rings, ds))
      %stacks_quiet(r, 1n+k, places, rings, ds) : {was == B.stacked(yes, Q.quiet(p), d, f, ws) <> _ : +List<B.Part>}
      %stacked_quiet(yes, p, d, f, ws) : {was == _ <> Q.quiets(B.stacks(r, 1n+k, places, rings, ds)) : +List<B.Part>}
      {==}

def trays_quiet(any: Bool, +ps: +List<B.Part>, +places: +List<B.Tile>, +orders: +List<B.Row>) ->
    {Q.quiets(B.trays(any, ps, places, orders)) == B.trays(any, Q.quiets(ps), places, orders) : +List<B.Part>}:
  match any:
    case False{}:
      {==}
    case True{}:
      stacks_quiet(ps, 0n, places, B.rings(places, 0n, places, orders), B.docks_of(B.docks(places, orders)))

# ---- The start of a design ----

def live_served(+sk: +List<B.Tile>, +ls: +List<Maybe<&2, B.Way>>, +rs: +List<B.Row>, +rs2: +List<B.Row>, +feeds: +List<B.Feed>,
  +nodes: +List<Nat>, +own: +List<Nat>, +timing: M.Timing, l: B.Luck, +bad: Bool,
  +e: {served(sk, ls, 0n, Pl.power_with(sk, nodes, own, rs)) == served(sk, ls, 0n, Pl.power_with(sk, nodes, own, rs2)) : +List<Bool>}) ->
    {still(H.live_in(sk, ls, rs, feeds, nodes, own, timing, l, bad)) == still(H.live_in(sk, ls, rs2, feeds, nodes, own, timing, l, bad)) : B.Live}:
  match l:
    case B.Luck{+orders, +used}:
      +any = B.has_tray(sk)
      +a = H.parts_in(sk, ls, 0n, sk, timing, Pl.power_with(sk, nodes, own, rs), orders, ls)
      +b = H.parts_in(sk, ls, 0n, sk, timing, Pl.power_with(sk, nodes, own, rs2), orders, ls)
      +s = {B.State{B.cells(sk, 0n, sk, orders, used), B.order(sk, 0n), B.zeros(feeds), 0n, False{}, bad || B.short_of(B.docks(sk, orders))} : B.State}
      +was = {B.Live{B.Plant{Q.quiets(B.trays(any, a, sk, orders)), feeds}, s} : B.Live}
      %Equal.sym(+List<B.Part>, Q.quiets(B.trays(any, b, sk, orders)), B.trays(any, Q.quiets(b), sk, orders), trays_quiet(any, b, sk, orders)) :
        {was == B.Live{B.Plant{_, feeds}, s} : B.Live}
      %parts_served(sk, ls, 0n, sk, timing, Pl.power_with(sk, nodes, own, rs), Pl.power_with(sk, nodes, own, rs2), orders, ls, e) :
        {was == B.Live{B.Plant{B.trays(any, _, sk, orders), feeds}, s} : B.Live}
      %trays_quiet(any, a, sk, orders) : {was == B.Live{B.Plant{_, feeds}, s} : B.Live}
      {==}

# What stands is known by its skeleton sk, without the links' targets.
def all_of(+sk: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> +List<B.Tile>:
  List.append(&2, B.Tile, sk, H.skels(H.around(sk, ins, outs)))

# Who has power, with these links between everything that stands.
def lit(+sk: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +rs: +List<B.Row>) -> +List<Bool>:
  Pl.power_with(all_of(sk, ins, outs), B.grid_nodes(gs, sk), B.grid_of(H.leads_in(sk, ins)), rs)

# The same, of the blocks that use power only. For the print with tiles us.
def users_lit(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>) -> +List<Bool>:
  +ps = H.standing(us, ins, outs)
  served(all_of(H.skels(B.shift(us)), ins, outs), H.ways(ps, ps), 0n, lit(H.skels(B.shift(us)), ins, outs, gs, H.wires(ps)))

# Bridge links and power agree when the inlets have these rates.
def Alike(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>) -> Data:
  M.Both({H.ways(H.standing(us, ins, outs), H.standing(us, ins, outs)) ==
      H.ways(H.standing(vs, ins, outs), H.standing(vs, ins, outs)) : +List<Maybe<&2, B.Way>>},
    {users_lit(us, ins, outs, gs) == users_lit(vs, ins, outs, gs) : +List<Bool>})

def init_like(+sk: +List<B.Tile>, +ls: +List<Maybe<&2, B.Way>>, +rs: +List<B.Row>, +rs2: +List<B.Row>, +known: Bool,
  +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +t: M.Timing, +l: B.Luck,
  +e: {served(all_of(sk, ins, outs), ls, 0n, lit(sk, ins, outs, gs, rs)) == served(all_of(sk, ins, outs), ls, 0n, lit(sk, ins, outs, gs, rs2)) : +List<Bool>}) ->
    {still(H.init_in(sk, ls, rs, known, ins, outs, gs, t, l)) == still(H.init_in(sk, ls, rs2, known, ins, outs, gs, t, l)) : B.Live}:
  live_served(all_of(sk, ins, outs), ls, rs, rs2, B.feeds_of(B.grouped(B.leads_of(H.leads_in(sk, ins))), Nat.add(B.tlen(sk),
      Nat.add(B.tlen(B.extra_of(H.leads_in(sk, ins))), B.tlen(B.drain_extra(B.drains(outs, sk)))))),
    B.grid_nodes(gs, sk), B.grid_of(H.leads_in(sk, ins)), t, l, Bool.not(known && B.apart(all_of(sk, ins, outs))), e)

def job_like(+w: Nat, +h: Nat, +us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>, +t: M.Timing, +l: B.Luck, +e: {H.skels(us) == H.skels(vs) : +List<B.Tile>}, +a: Alike(us, vs, ins, outs, gs)) ->
    {still(B.init(B.Job{H.mk(w, h, us, ins, outs, gs), t, l})) == still(B.init(B.Job{H.mk(w, h, vs, ins, outs, gs), t, l})) : B.Live}:
  (+way, +lamp) = a
  +pu = H.standing(us, ins, outs)
  +pv = H.standing(vs, ins, outs)
  +su = H.skels(B.shift(us))
  +sv = H.skels(B.shift(vs))
  +x = B.init(B.Job{H.mk(w, h, us, ins, outs, gs), t, l})
  +y = B.init(B.Job{H.mk(w, h, vs, ins, outs, gs), t, l})
  +sh = {H.skels_shift(us, vs, e) : {su == sv : +List<B.Tile>}}
  %Equal.sym(B.Live, y, H.init_in(sv, H.ways(pv, pv), H.wires(pv), B.all_modelled(vs), ins, outs, gs, t, l), H.init_sk(w, h, vs, ins, outs, gs, t, l)) :
    {still(x) == still(_) : B.Live}
  %Equal.sym(B.Live, x, H.init_in(su, H.ways(pu, pu), H.wires(pu), B.all_modelled(us), ins, outs, gs, t, l), H.init_sk(w, h, us, ins, outs, gs, t, l)) :
    {still(_) == still(H.init_in(sv, H.ways(pv, pv), H.wires(pv), B.all_modelled(vs), ins, outs, gs, t, l)) : B.Live}
  +left = still(H.init_in(su, H.ways(pu, pu), H.wires(pu), B.all_modelled(us), ins, outs, gs, t, l))
  %H.modelled_twin(us, vs, e) : {left == still(H.init_in(sv, H.ways(pv, pv), H.wires(pv), _, ins, outs, gs, t, l)) : B.Live}
  %way : {left == still(H.init_in(sv, _, H.wires(pv), B.all_modelled(us), ins, outs, gs, t, l)) : B.Live}
  %sh : {left == still(H.init_in(_, H.ways(pu, pu), H.wires(pv), B.all_modelled(us), ins, outs, gs, t, l)) : B.Live}
  init_like(su, H.ways(pu, pu), H.wires(pu), H.wires(pv), B.all_modelled(us), ins, outs, gs, t, l,
    (%Equal.sym(+List<B.Tile>, su, sv, sh) : {served(all_of(su, ins, outs), H.ways(pu, pu), 0n, lit(su, ins, outs, gs, H.wires(pu))) ==
        served(all_of(_, ins, outs), H.ways(pu, pu), 0n, lit(_, ins, outs, gs, H.wires(pv))) : +List<Bool>}
     %Equal.sym(+List<Maybe<&2, B.Way>>, H.ways(pu, pu), H.ways(pv, pv), way) :
      {users_lit(us, ins, outs, gs) == served(all_of(sv, ins, outs), _, 0n, lit(sv, ins, outs, gs, H.wires(pv))) : +List<Bool>}
     lamp))

def asked_like(+w: Nat, +h: Nat, +us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>) ->
    {S.asked(H.mk(w, h, vs, ins, outs, gs)) == S.asked(H.mk(w, h, us, ins, outs, gs)) : +List<Rate.Rate>}:
  %Equal.sym(+List<Rate.Rate>, S.asked(H.mk(w, h, us, ins, outs, gs)), RH.ticked(RH.ordered(RH.in_items(ins), RH.in_rates(ins))), RH.asked_is(H.mk(w, h, us, ins, outs, gs))) :
    {S.asked(H.mk(w, h, vs, ins, outs, gs)) == _ : +List<Rate.Rate>}
  RH.asked_is(H.mk(w, h, vs, ins, outs, gs))

def holds_like(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +gs: +List<Game.Link>, +as: +List<Rate.Rate>, +l: B.Luck, +e: {H.skels(us) == H.skels(vs) : +List<B.Tile>}, +a: Alike(us, vs, ins, outs, gs),
  k: S.holds(L.Filed{}, q, n, H.mk(w, h, us, ins, outs, gs), as, l)) -> S.holds(L.Filed{}, q, n, H.mk(w, h, vs, ins, outs, gs), as, l):
  (x, y) = k
  (sure_like(~B.silicon, ~(+z => silicon_still(z)), Rate.per_tick(T.wanted_of(q)), n, as, B.init(B.Job{H.mk(w, h, us, ins, outs, gs), M.Nominal{}, l}),
     B.init(B.Job{H.mk(w, h, vs, ins, outs, gs), M.Nominal{}, l}), job_like(w, h, us, vs, ins, outs, gs, M.Nominal{}, l, e, a), x),
   sure_like(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), ~(+z => work_still(z)), Rate.per_tick(T.labour(T.wanted_of(q))), n, as,
     B.init(B.Job{H.mk(w, h, us, ins, outs, gs), M.Float{}, l}), B.init(B.Job{H.mk(w, h, vs, ins, outs, gs), M.Float{}, l}),
     job_like(w, h, us, vs, ins, outs, gs, M.Float{}, l, e, a), y))

# us and vs: the same tiles in the same order, but for the links of the nodes.
# If at all rates the inlets may be connected for the same smelters and linked
# bridge ends have power, then what works with the links of us works with those of vs.
law works_powered:
  for +q: Rate.Request
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for +us: +List<B.Tile>
  for +vs: +List<B.Tile>
  for +ins: +List<P.Inlet>
  for +outs: +List<P.Outlet>
  for +gs: +List<Game.Link>
  for +e: {H.skels(us) == H.skels(vs) : +List<B.Tile>}
  for alike: @+rs:+List<Rate.Rate> -> Alike(us, vs, L.refit(ins, rs), outs, gs)
  for k: Rule.works(q, H.mk(w, h, us, ins, outs, gs), n)
  Rule.works(q, H.mk(w, h, vs, ins, outs, gs), n)

def works_powered(q, n, w, h, us, vs, ins, outs, gs, e, alike, k):
  (+ok, any) = k
  +r = M.split(q, Nat.sub(n, 1n))
  +d = H.mk(w, h, us, ins, outs, gs)
  +f = H.mk(w, h, vs, ins, outs, gs)
  ((%H.twin_legal(w, h, us, vs, ins, outs, gs, r, e) : M.Yes(_); ok),
   +rs => +ks => +oa => +ob => +su => +l =>
     (%Equal.sym(+List<Rate.Rate>, S.asked(L.supplied(f, ks)), S.asked(L.supplied(d, ks)), asked_like(w, h, us, vs, L.refit(ins, ks), outs, gs)) :
        S.holds(L.Filed{}, q, n, L.supplied(f, rs), _, l)
      holds_like(q, n, w, h, us, vs, L.refit(ins, rs), outs, gs, S.asked(L.supplied(d, ks)), l, e, alike(rs),
        any(rs, ks,
          (%Equal.sym(Bool, L.offers(d, rs, r), L.offers(f, rs, r), H.twin_offers(w, h, us, vs, ins, outs, gs, rs, r, e)) : M.Yes(_); oa),
          (%Equal.sym(Bool, L.offers(d, ks, r), L.offers(f, ks, r), H.twin_offers(w, h, us, vs, ins, outs, gs, ks, r, e)) : M.Yes(_); ob),
          su, l))))
