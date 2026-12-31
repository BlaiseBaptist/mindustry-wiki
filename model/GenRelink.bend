import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBare.bend as Ba
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLit.bend as Li
import ./GenQuiet.bend as Q
import ./GenWired.bend as W
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Pasting a file adds power links. PasteSame and PasteLinks of claude/bend2-paste
# (99a01bc) for every recipe, for small and large nodes and any number of them.
#
# - any_power: if a print works, and with its file's links every block that needs
#   power has it (powered, a computation), then it works just the same however the
#   power gets there, as long as it does get there (works_lit).
# - more_links: so it works with any further links between its blocks, if they leave
#   the nodes that the grid is linked to a free slot (adds, a computation).
#
# What stands around a print, other nodes included, is in GenCrowd.

# ---- A start in which on says who has power ----

def mk(w: Nat, h: Nat, us: +List<G.Tile>, ins: +List<G.Inlet>, outs: +List<P.Outlet>, gs: +List<Game.Link>) -> G.Design:
  G.Design{G.Layout{w, h, us}, ins, outs, gs}

def leads_at(+ts: +List<G.Tile>, +ins: +List<G.Inlet>) -> G.Leads:
  G.leads(ins, ts, G.tlen(ts))

# What stands around the blocks ts to supply them.
def around(+ld: G.Leads, +dr: G.Drains) -> +List<G.Tile>:
  List.append(&2, G.Tile, G.extra_of(ld), List.append(&2, G.Tile, G.drain_extra(dr),
    List.append(&2, G.Tile, G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr))))

def feeds_at(+n: Nat, +ld: G.Leads, +dr: G.Drains) -> +List<G.Feed>:
  G.feeds_of(G.grouped(G.leads_of(ld)), Nat.add(n, Nat.add(G.tlen(G.extra_of(ld)), G.tlen(G.drain_extra(dr)))))

def all_of(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>) -> +List<G.Tile>:
  Li.joined(ts, around(leads_at(ts, ins), G.drains(outs, ts)))

# known: every block of the print is modelled.
def live_at(+r: G.Recipe, +ps: +List<G.Tile>, +fs: +List<G.Feed>, +t: M.Timing, +on: +List<Bool>, l: B.Luck, +known: Bool) -> G.Live:
  match l:
    case B.Luck{+orders, +used}:
      G.Live{G.Plant{G.trays(G.has_tray(ps), G.parts(ps, 0n, r, ps, t, on, orders), ps, orders), fs, 0n},
        G.State{G.cells(ps, 0n, r, ps, orders, used), G.order(ps, 0n), G.zeros(fs), 0n, False{}, Bool.not(known && G.apart(ps)) || B.short_of(G.docks(ps, orders))}}

def live_of(+r: G.Recipe, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +t: M.Timing, +on: +List<Bool>, +l: B.Luck, +known: Bool) -> G.Live:
  live_at(r, all_of(ts, ins, outs), feeds_at(G.tlen(ts), leads_at(ts, ins), G.drains(outs, ts)), t, on, l, known)

# As G.init, but with this power.
def init_on(j: G.Job, +on: +List<Bool>) -> G.Live:
  match j:
    case G.Job{+r, G.Design{G.Layout{w, h, +us}, +ins, +outs, gs}, +t, +l}:
      live_of(r, G.shift(us), ins, outs, t, on, l, G.all_modelled(us))

# Who has power with the links of the file.
def lamps(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>) -> +List<Bool>:
  G.power(all_of(ts, ins, outs), G.grid_nodes(gs, ts), G.grid_of(leads_at(ts, ins)))

def init_is(+r: G.Recipe, +w: Nat, +h: Nat, +us: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +t: M.Timing, l: B.Luck) ->
    {G.init(G.Job{r, mk(w, h, us, ins, outs, gs), t, l}) == init_on(G.Job{r, mk(w, h, us, ins, outs, gs), t, l}, lamps(G.shift(us), ins, outs, gs)) : G.Live}:
  match l:
    case B.Luck{orders, used}:
      {==}

# ---- The same for bare tiles ----

def live_bare(+r: G.Recipe, +ps: +List<G.Tile>, +fs: +List<G.Feed>, +t: M.Timing, +on: +List<Bool>, l: B.Luck, +known: Bool) ->
    {live_at(r, Ba.bares(ps), fs, t, on, l, known) == live_at(r, ps, fs, t, on, l, known) : G.Live}:
  match l:
    case B.Luck{+orders, +used}:
      +qs = Ba.bares(ps)
      +was = live_at(r, qs, fs, t, on, B.Luck{orders, used}, known)
      +pt = G.parts(qs, 0n, r, qs, t, on, orders)
      +tr = G.trays(G.has_tray(qs), pt, qs, orders)
      +ce = G.cells(qs, 0n, r, qs, orders, used)
      %Ba.docks_bare(ps, orders) : {was == G.Live{G.Plant{G.trays(G.has_tray(ps), G.parts(ps, 0n, r, ps, t, on, orders), ps, orders), fs, 0n},
        G.State{G.cells(ps, 0n, r, ps, orders, used), G.order(ps, 0n), G.zeros(fs), 0n, False{}, Bool.not(known && G.apart(ps)) || B.short_of(_)}} : G.Live}
      %Ba.apart_bare(ps) : {was == G.Live{G.Plant{G.trays(G.has_tray(ps), G.parts(ps, 0n, r, ps, t, on, orders), ps, orders), fs, 0n},
        G.State{G.cells(ps, 0n, r, ps, orders, used), G.order(ps, 0n), G.zeros(fs), 0n, False{}, Bool.not(known && _) || B.short_of(G.docks(qs, orders))}} : G.Live}
      +bad = Bool.not(known && G.apart(qs)) || B.short_of(G.docks(qs, orders))
      %Ba.order_bare(ps, 0n) : {was == G.Live{G.Plant{G.trays(G.has_tray(ps), G.parts(ps, 0n, r, ps, t, on, orders), ps, orders), fs, 0n},
        G.State{G.cells(ps, 0n, r, ps, orders, used), _, G.zeros(fs), 0n, False{}, bad}} : G.Live}
      %Ba.cells_bare(ps, 0n, r, ps, orders, used) : {was == G.Live{G.Plant{G.trays(G.has_tray(ps), G.parts(ps, 0n, r, ps, t, on, orders), ps, orders), fs, 0n},
        G.State{_, G.order(qs, 0n), G.zeros(fs), 0n, False{}, bad}} : G.Live}
      +st = {G.State{ce, G.order(qs, 0n), G.zeros(fs), 0n, False{}, bad} : G.State}
      %Ba.parts_bare(ps, 0n, r, ps, t, on, orders) : {was == G.Live{G.Plant{G.trays(G.has_tray(ps), _, ps, orders), fs, 0n}, st} : G.Live}
      %Ba.has_tray_bare(ps) : {was == G.Live{G.Plant{G.trays(_, pt, ps, orders), fs, 0n}, st} : G.Live}
      %Ba.trays_bare(G.has_tray(qs), pt, ps, orders) : {was == G.Live{G.Plant{_, fs, 0n}, st} : G.Live}
      {==}

def leads_same(+ts: +List<G.Tile>, +ins: +List<G.Inlet>) -> {leads_at(Ba.bares(ts), ins) == leads_at(ts, ins) : G.Leads}:
  %Ba.tlen_bare(ts) : {leads_at(Ba.bares(ts), ins) == G.leads(ins, ts, _) : G.Leads}
  Ba.leads_bare(ins, ts, G.tlen(Ba.bares(ts)))

# What stands around bare tiles is the same.
def all_bare(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>) ->
    {Ba.bares(all_of(Ba.bares(ts), ins, outs)) == Ba.bares(all_of(ts, ins, outs)) : +List<G.Tile>}:
  +bs = Ba.bares(ts)
  +ar = around(leads_at(ts, ins), G.drains(outs, ts))
  %Equal.sym(G.Leads, leads_at(bs, ins), leads_at(ts, ins), leads_same(ts, ins)) :
    {Ba.bares(Li.joined(bs, around(_, G.drains(outs, bs)))) == Ba.bares(all_of(ts, ins, outs)) : +List<G.Tile>}
  %Equal.sym(G.Drains, G.drains(outs, bs), G.drains(outs, ts), Ba.drains_bare(outs, ts)) :
    {Ba.bares(Li.joined(bs, around(leads_at(ts, ins), _))) == Ba.bares(all_of(ts, ins, outs)) : +List<G.Tile>}
  %Equal.sym(+List<G.Tile>, Ba.bares(Li.joined(bs, ar)), Li.joined(Ba.bares(bs), Ba.bares(ar)), Ba.append_bare(bs, ar)) : {_ == Ba.bares(Li.joined(ts, ar)) : +List<G.Tile>}
  %Equal.sym(+List<G.Tile>, Ba.bares(Li.joined(ts, ar)), Li.joined(bs, Ba.bares(ar)), Ba.append_bare(ts, ar)) : {Li.joined(Ba.bares(bs), Ba.bares(ar)) == _ : +List<G.Tile>}
  Equal.cong(+List<G.Tile>, +List<G.Tile>, z => Li.joined(z, Ba.bares(ar)), Ba.bares(bs), bs, Ba.bare_twice(ts))

def of_bare(+r: G.Recipe, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +t: M.Timing, +on: +List<Bool>, +l: B.Luck, +known: Bool) ->
    {live_of(r, Ba.bares(ts), ins, outs, t, on, l, known) == live_of(r, ts, ins, outs, t, on, l, known) : G.Live}:
  +bs = Ba.bares(ts)
  +was = live_of(r, bs, ins, outs, t, on, l, known)
  +fs = feeds_at(G.tlen(bs), leads_at(bs, ins), G.drains(outs, bs))
  %Ba.tlen_bare(ts) : {was == live_at(r, all_of(ts, ins, outs), feeds_at(_, leads_at(ts, ins), G.drains(outs, ts)), t, on, l, known) : G.Live}
  %leads_same(ts, ins) : {was == live_at(r, all_of(ts, ins, outs), feeds_at(G.tlen(bs), _, G.drains(outs, ts)), t, on, l, known) : G.Live}
  %Ba.drains_bare(outs, ts) : {was == live_at(r, all_of(ts, ins, outs), feeds_at(G.tlen(bs), leads_at(bs, ins), _), t, on, l, known) : G.Live}
  %live_bare(r, all_of(ts, ins, outs), fs, t, on, l, known) : {was == _ : G.Live}
  %all_bare(ts, ins, outs) : {was == live_at(r, _, fs, t, on, l, known) : G.Live}
  Equal.sym(G.Live, live_at(r, Ba.bares(all_of(bs, ins, outs)), fs, t, on, l, known), was, live_bare(r, all_of(bs, ins, outs), fs, t, on, l, known))

# ---- Only who has power counts ----

def oven_same(p: Bool, on: Bool) -> {G.oven_on(p, on) == G.oven_on(p, p && on) : Bool}:
  match p:
    case True{}:
      {==}
    case False{}:
      {==}

def oven_served(t: M.Timing, +k: G.Maker, +on: Bool, +ws: +List<B.Way>) -> {Q.quiet(G.oven(t, k, on, ws)) == Q.quiet(G.oven(t, k, G.power_of(k) && on, ws)) : G.Part}:
  match t:
    case M.Float{}:
      Equal.cong(Bool, G.Part, z => G.Oven{z, G.power_of(k), G.gain_of(k), G.whole_of(k), ws}, G.oven_on(G.power_of(k), on), G.oven_on(G.power_of(k), G.power_of(k) && on), oven_same(G.power_of(k), on))
    case M.Nominal{}:
      Equal.cong(Bool, G.Part, z => G.Oven{z, G.power_of(k), 1, U32.from_nat(G.ticks_of(k)), ws}, G.oven_on(G.power_of(k), on), G.oven_on(G.power_of(k), G.power_of(k) && on), oven_same(G.power_of(k), on))

def part_at(+t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>) -> G.Part:
  G.part_of(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, tm, ps, i, on, ws)

# A block sees its power only if it needs it.
def part_served(t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>) ->
    {Q.quiet(part_at(t, r, tm, ps, i, on, ws)) == Q.quiet(part_at(t, r, tm, ps, i, Li.needs(t) && on, ws)) : G.Part}:
  match t:
    case G.Tile{G.Factory{+k}, x, y, rot, item, to, links}:
      oven_served(tm, k, on, ws)
    case G.Tile{G.Phase{}, x, y, rot, item, None{}, links}:
      {==}
    case G.Tile{G.Phase{}, x, y, rot, item, Some{l}, links}:
      {==}
    case G.Tile{G.Conveyor{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Titanium{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Armored{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Junction{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Bridge{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Sorter{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Inverted{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Overflow{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Underflow{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Router{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Distributor{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Unloader{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Void{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Node{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Large{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Driver{}, x, y, rot, item, to, links}:
      {==}
    case G.Tile{G.Plastanium{}, x, y, rot, item, to, links}:
      {==}

def both_on(u: Bool, +a: Bool, +b: Bool, h: M.Yes(Li.imp(u, a)), k: M.Yes(Li.imp(u, b))) -> {Bool.and(u, a) == Bool.and(u, b) : Bool}:
  match u:
    case True{}:
      %Equal.sym(Bool, b, True{}, k) : {a == _ : Bool}
      h
    case False{}:
      {==}

# Every block that needs power has it, by number.
def lit_at(ts: +List<G.Tile>, +k: Nat, +on: +List<Bool>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(Li.imp(Li.needs(t), B.bool_at(on, k)), lit_at(r, 1n+k, on))

def next_at(ts: +List<G.Tile>, +k: Nat, +o: Bool, +os: +List<Bool>, +h: M.Yes(lit_at(ts, k, os))) -> M.Yes(lit_at(ts, 1n+k, o <> os)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +a = Li.imp(Li.needs(t), B.bool_at(os, k))
      Li.both(a, lit_at(r, 2n+k, o <> os), M.left(a, lit_at(r, 1n+k, os), h), next_at(r, 1n+k, o, os, M.right(a, lit_at(r, 1n+k, os), h)))

def nil_at(ts: +List<G.Tile>, +k: Nat, +h: M.Yes(lit_at(ts, k, Nil{}))) -> M.Yes(lit_at(ts, 1n+k, Nil{})):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +a = Li.imp(Li.needs(t), False{})
      Li.both(a, lit_at(r, 2n+k, Nil{}), M.left(a, lit_at(r, 1n+k, Nil{}), h), nil_at(r, 1n+k, M.right(a, lit_at(r, 1n+k, Nil{}), h)))

def to_at(ts: +List<G.Tile>, on: +List<Bool>, +h: M.Yes(Li.all_lit(ts, on))) -> M.Yes(lit_at(ts, 0n, on)):
  match ts on:
    case Nil{} _:
      {==}
    case Con{+t, +r} Nil{}:
      +a = Li.imp(Li.needs(t), False{})
      Li.both(a, lit_at(r, 1n, Nil{}), M.left(a, Li.all_lit(r, Nil{}), h), nil_at(r, 0n, to_at(r, Nil{}, M.right(a, Li.all_lit(r, Nil{}), h))))
    case Con{+t, +r} Con{+o, +os}:
      +a = Li.imp(Li.needs(t), o)
      Li.both(a, lit_at(r, 1n, o <> os), M.left(a, Li.all_lit(r, os), h), next_at(r, 0n, o, os, to_at(r, os, M.right(a, Li.all_lit(r, os), h))))

def parts_same(qs: +List<G.Tile>, +k: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +t: M.Timing, +on: +List<Bool>, +on2: +List<Bool>, +orders: +List<B.Row>,
  +f: M.Yes(lit_at(qs, k, on)), +g: M.Yes(lit_at(qs, k, on2))) ->
    {Q.quiets(G.parts(qs, k, r, ps, t, on, orders)) == Q.quiets(G.parts(qs, k, r, ps, t, on2, orders)) : +List<G.Part>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +m}:
      +u = Li.needs(q)
      +a = B.bool_at(on, k)
      +b = B.bool_at(on2, k)
      +ws = B.permute(B.row_at(orders, k), G.near(ps, 0n, q))
      +was = Q.quiets(G.parts(q <> m, k, r, ps, t, on, orders))
      +later = Q.quiets(G.parts(m, 1n+k, r, ps, t, on2, orders))
      %Equal.sym(G.Part, Q.quiet(part_at(q, r, t, ps, k, b, ws)), Q.quiet(part_at(q, r, t, ps, k, u && b, ws)), part_served(q, r, t, ps, k, b, ws)) : {was == _ <> later : +List<G.Part>}
      %both_on(u, a, b, M.left(Li.imp(u, a), lit_at(m, 1n+k, on), f), M.left(Li.imp(u, b), lit_at(m, 1n+k, on2), g)) :
        {was == Q.quiet(part_at(q, r, t, ps, k, _, ws)) <> later : +List<G.Part>}
      %part_served(q, r, t, ps, k, a, ws) : {was == _ <> later : +List<G.Part>}
      %parts_same(m, 1n+k, r, ps, t, on, on2, orders, M.right(Li.imp(u, a), lit_at(m, 1n+k, on), f), M.right(Li.imp(u, b), lit_at(m, 1n+k, on2), g)) :
        {was == Q.quiet(part_at(q, r, t, ps, k, a, ws)) <> _ : +List<G.Part>}
      {==}

def stacked_quiet(tray: Bool, +p: G.Part, +dock: B.Dock, +front: Maybe<&2, Nat>, +ws: +List<B.Way>) ->
    {Q.quiet(G.stacked(tray, p, dock, front, ws)) == G.stacked(tray, Q.quiet(p), dock, front, ws) : G.Part}:
  match tray:
    case True{}:
      {==}
    case False{}:
      {==}

def stacks_quiet(ps: +List<G.Part>, +k: Nat, +places: +List<G.Tile>, +rings: +List<B.Ring>, +ds: +List<B.Dock>) ->
    {Q.quiets(G.stacks(ps, k, places, rings, ds)) == G.stacks(Q.quiets(ps), k, places, rings, ds) : +List<G.Part>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +yes = G.is_tray(places, Some{k})
      +d = B.dock_at(ds, Some{k})
      +f = B.pick4(B.four(B.ring_at(rings, k)), G.rot_at(places, Some{k}))
      +ws = B.ring_at(rings, k)
      +was = Q.quiets(G.stacks(p <> r, k, places, rings, ds))
      %stacks_quiet(r, 1n+k, places, rings, ds) : {was == G.stacked(yes, Q.quiet(p), d, f, ws) <> _ : +List<G.Part>}
      %stacked_quiet(yes, p, d, f, ws) : {was == _ <> Q.quiets(G.stacks(r, 1n+k, places, rings, ds)) : +List<G.Part>}
      {==}

def trays_quiet(any: Bool, +ps: +List<G.Part>, +places: +List<G.Tile>, +orders: +List<B.Row>) ->
    {Q.quiets(G.trays(any, ps, places, orders)) == G.trays(any, Q.quiets(ps), places, orders) : +List<G.Part>}:
  match any:
    case False{}:
      {==}
    case True{}:
      stacks_quiet(ps, 0n, places, G.rings(places, 0n, places, orders), B.docks_of(G.docks(places, orders)))

def still(x: G.Live) -> G.Live:
  match x:
    case G.Live{m, s}:
      G.Live{Q.still_plant(m), s}

def live_lit(+r: G.Recipe, +ps: +List<G.Tile>, +fs: +List<G.Feed>, +t: M.Timing, +on: +List<Bool>, +on2: +List<Bool>, l: B.Luck, +known: Bool,
  +f: M.Yes(Li.all_lit(ps, on)), +g: M.Yes(Li.all_lit(ps, on2))) ->
    {still(live_at(r, ps, fs, t, on, l, known)) == still(live_at(r, ps, fs, t, on2, l, known)) : G.Live}:
  match l:
    case B.Luck{+orders, +used}:
      +any = G.has_tray(ps)
      +a = G.parts(ps, 0n, r, ps, t, on, orders)
      +b = G.parts(ps, 0n, r, ps, t, on2, orders)
      +s = {G.State{G.cells(ps, 0n, r, ps, orders, used), G.order(ps, 0n), G.zeros(fs), 0n, False{}, Bool.not(known && G.apart(ps)) || B.short_of(G.docks(ps, orders))} : G.State}
      +was = {G.Live{G.Plant{Q.quiets(G.trays(any, a, ps, orders)), fs, 0n}, s} : G.Live}
      %Equal.sym(+List<G.Part>, Q.quiets(G.trays(any, b, ps, orders)), G.trays(any, Q.quiets(b), ps, orders), trays_quiet(any, b, ps, orders)) :
        {was == G.Live{G.Plant{_, fs, 0n}, s} : G.Live}
      %parts_same(ps, 0n, r, ps, t, on, on2, orders, to_at(ps, on, f), to_at(ps, on2, g)) : {was == G.Live{G.Plant{G.trays(any, _, ps, orders), fs, 0n}, s} : G.Live}
      %trays_quiet(any, a, ps, orders) : {was == G.Live{G.Plant{_, fs, 0n}, s} : G.Live}
      {==}

# ---- A start with quiet parts runs the same ----

def fed_still(m: G.Plant, +h: S.Haul, +s: G.State) -> {L.fed(Q.still_plant(m), h, s) == still(L.fed(m, h, s)) : G.Live}:
  match m:
    case G.Plant{parts, feeds, gauge}:
      {==}

def state_after(r: G.After) -> G.State:
  match r:
    case G.After{s, sold}:
      s

def stepped(+m: G.Plant, r: G.After) -> {L.live_state(G.after(m, r)) == state_after(r) : G.State}:
  match r:
    case G.After{s, sold}:
      {==}

def step_still(x: G.Live) -> {L.live_state(G.step(still(x))) == L.live_state(G.step(x)) : G.State}:
  match x:
    case G.Live{+m, +s}:
      +qm = Q.still_plant(m)
      %Equal.sym(G.State, L.live_state(G.after(qm, G.tick(qm, s))), state_after(G.tick(qm, s)), stepped(qm, G.tick(qm, s))) :
        {_ == L.live_state(G.after(m, G.tick(m, s))) : G.State}
      %Equal.sym(G.State, L.live_state(G.after(m, G.tick(m, s))), state_after(G.tick(m, s)), stepped(m, G.tick(m, s))) :
        {state_after(G.tick(qm, s)) == _ : G.State}
      Equal.cong(G.After, G.State, r => state_after(r), G.tick(qm, s), G.tick(m, s), Q.tick_quiet(m, s))

def state_still(x: G.Live) -> {L.live_state(still(x)) == L.live_state(x) : G.State}:
  match x:
    case G.Live{m, s}:
      {==}

def gauge_still(x: G.Live) -> {L.gauge_of(still(x)) == L.gauge_of(x) : Nat}:
  match x:
    case G.Live{G.Plant{parts, feeds, gauge}, s}:
      {==}

def work_still(+x: G.Live) -> {L.work(still(x)) == L.work(x) : Nat}:
  %gauge_still(x) : {L.work(still(x)) == L.between(L.live_state(x), L.live_state(G.step(x)), _) : Nat}
  %step_still(x) : {L.work(still(x)) == L.between(L.live_state(x), _, L.gauge_of(still(x))) : Nat}
  %state_still(x) : {L.work(still(x)) == L.between(_, L.live_state(G.step(still(x))), L.gauge_of(still(x))) : Nat}
  {==}

def report_still(+x: G.Live) -> {G.report(still(x)) == G.report(x) : Nat}:
  match x:
    case G.Live{+m, +s}:
      Equal.cong(G.After, Nat, r => G.report_of(r), G.tick(Q.still_plant(m), s), G.tick(m, s), Q.tick_quiet(m, s))

def aim_still(+name: Nat, x: G.Live) -> {G.aim(name, still(x)) == still(G.aim(name, x)) : G.Live}:
  match x:
    case G.Live{G.Plant{parts, feeds, old}, s}:
      {==}

# ---- The same for all arrivals ----

def after_still(+m: G.Plant, +h: S.Haul, +s: G.State) -> {L.after(Q.still_plant(m), h, s) == L.after(m, h, s) : G.State}:
  %Equal.sym(G.Live, L.fed(Q.still_plant(m), h, s), still(L.fed(m, h, s)), fed_still(m, h, s)) :
    {L.live_state(G.step(_)) == L.after(m, h, s) : G.State}
  step_still(L.fed(m, h, s))

def gained_still(~out: G.Live -> Nat, ~same: @+x:G.Live -> {out(still(x)) == out(x) : Nat}, w: +List<S.Haul>, +m: G.Plant, +s: G.State) ->
    {L.gained(~out, w, Q.still_plant(m), s) == L.gained(~out, w, m, s) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      +qm = Q.still_plant(m)
      +was = L.gained(~out, h <> rest, qm, s)
      %gained_still(~out, ~same, rest, m, L.after(m, h, s)) : {was == Nat.add(out(L.fed(m, h, s)), _) : Nat}
      %after_still(m, h, s) : {was == Nat.add(out(L.fed(m, h, s)), L.gained(~out, rest, qm, _)) : Nat}
      %same(L.fed(m, h, s)) : {was == Nat.add(_, L.gained(~out, rest, qm, L.after(qm, h, s))) : Nat}
      %fed_still(m, h, s) : {was == Nat.add(out(_), L.gained(~out, rest, qm, L.after(qm, h, s))) : Nat}
      {==}

def seen_still(w: +List<S.Haul>, +i: Nat, +m: G.Plant, +s: G.State) -> {L.seen(w, i, Q.still_plant(m), s) == L.seen(w, i, m, s) : +List<S.Seen>}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      +qm = Q.still_plant(m)
      +was = L.seen(h <> rest, i, qm, s)
      %seen_still(rest, i, m, L.after(m, h, s)) : {was == L.look(i, h, L.after(m, h, s)) <> _ : +List<S.Seen>}
      %after_still(m, h, s) : {was == L.look(i, h, _) <> L.seen(rest, i, qm, _) : +List<S.Seen>}
      {==}

def fair_still(+gs: +List<Rate.Rate>, +w: +List<S.Haul>, +m: G.Plant, +s: G.State, f: L.Fair(gs, w, Q.still_plant(m), s)) -> L.Fair(gs, w, m, s):
  +i => (%seen_still(w, i, m, s) : S.Enough(S.nth_rate(gs, i), _); f(i))

def fair_back(+gs: +List<Rate.Rate>, +w: +List<S.Haul>, +m: G.Plant, +s: G.State, f: L.Fair(gs, w, m, s)) -> L.Fair(gs, w, Q.still_plant(m), s):
  +i => (%Equal.sym(+List<S.Seen>, L.seen(w, i, Q.still_plant(m), s), L.seen(w, i, m, s), seen_still(w, i, m, s)) : S.Enough(S.nth_rate(gs, i), _); f(i))

def Makes(+r: Rate.Rate, +n: Nat, +w: +List<S.Haul>, +c: Nat, +g: Nat) -> Type:
  I.covers(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, g)), c))

def sure_still(~out: G.Live -> Nat, ~same: @+x:G.Live -> {out(still(x)) == out(x) : Nat}, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>,
  x: G.Live, h: L.sure_from(~out, r, n, gs, x)) -> L.sure_from(~out, r, n, gs, still(x)):
  match x:
    case G.Live{+m, +s}:
      (+c, f) = h
      (c, +w => fair => (%Equal.sym(Nat, L.gained(~out, w, Q.still_plant(m), s), L.gained(~out, w, m, s), gained_still(~out, ~same, w, m, s)) :
        Makes(r, n, w, c, _); f(w, fair_still(gs, w, m, s, fair))))

def sure_back(~out: G.Live -> Nat, ~same: @+x:G.Live -> {out(still(x)) == out(x) : Nat}, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>,
  x: G.Live, h: L.sure_from(~out, r, n, gs, still(x))) -> L.sure_from(~out, r, n, gs, x):
  match x:
    case G.Live{+m, +s}:
      (+c, f) = h
      (c, +w => fair => (%gained_still(~out, ~same, w, m, s) : Makes(r, n, w, c, _); f(w, fair_back(gs, w, m, s, fair))))

# From a start to any start with the same quiet parts.
def sure_like(~out: G.Live -> Nat, ~same: @+x:G.Live -> {out(still(x)) == out(x) : Nat}, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>,
  +x: G.Live, +y: G.Live, +e: {still(x) == still(y) : G.Live}, h: L.sure_from(~out, r, n, gs, x)) -> L.sure_from(~out, r, n, gs, y):
  sure_back(~out, ~same, r, n, gs, y, (%e : L.sure_from(~out, r, n, gs, _); sure_still(~out, ~same, r, n, gs, x, h)))

def aim_like(+name: Nat, +x: G.Live, +y: G.Live, +e: {still(x) == still(y) : G.Live}) -> {still(G.aim(name, x)) == still(G.aim(name, y)) : G.Live}:
  %aim_still(name, x) : {_ == still(G.aim(name, y)) : G.Live}
  %aim_still(name, y) : {G.aim(name, still(x)) == _ : G.Live}
  Equal.cong(G.Live, G.Live, z => G.aim(name, z), still(x), still(y), e)

def works_like(ts: +List<G.Toil>, +w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +x: G.Live, +y: G.Live, +e: {still(x) == still(y) : G.Live}, h: L.Works(ts, w, n, gs, x)) -> L.Works(ts, w, n, gs, y):
  match ts:
    case Nil{}:
      Unit{}
    case Con{G.Toil{+name, +ticks}, +rest}:
      (a, b) = h
      (sure_like(~(z => L.work(z)), ~work_still, Rate.per_tick(L.times(ticks, w)), n, gs, G.aim(name, x), G.aim(name, y), aim_like(name, x, y, e), a), works_like(rest, w, n, gs, x, y, e, b))

def floats_like(ts: +List<G.Toil>, +w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +x: G.Live, +y: G.Live, +e: {still(x) == still(y) : G.Live}, h: L.Floats(ts, w, n, gs, x)) -> L.Floats(ts, w, n, gs, y):
  match ts:
    case Nil{}:
      sure_like(~G.report, ~report_still, Rate.per_tick(w), n, gs, x, y, e, h)
    case Con{+t, +rest}:
      works_like(t <> rest, w, n, gs, x, y, e, h)

# The print makes w a second from the starts x and y, under either timing.
def steady_like(+r: G.Recipe, +w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +x: G.Live, +y: G.Live, +x2: G.Live, +y2: G.Live,
  +e: {still(x) == still(x2) : G.Live}, +f: {still(y) == still(y2) : G.Live}, h: L.Steady(r, w, n, gs, x, y)) -> L.Steady(r, w, n, gs, x2, y2):
  (a, b) = h
  (sure_like(~G.report, ~report_still, Rate.per_tick(w), n, gs, x, x2, e, a), floats_like(G.toils_of(r), w, n, gs, y, y2, f, b))

# ---- Who has power, whatever the rates ----

# The outside blocks of an inlet: only a phase conveyor needs power, and it is
# counted as one that has it.
def tame(e: G.Entry) -> Bool:
  match e:
    case G.Direct{}:
      True{}
    case G.Pushed{+b}:
      Bool.not(G.uses_power(b)) && Bool.not(G.is_node(b))
    case G.Beamed{+b}:
      Li.imp(G.uses_power(b), G.is_phase(b)) && Bool.not(G.is_node(b))

# Blocks that need no power and are no nodes.
def calm(ws: +List<G.Tile>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{+t, r}:
      Bool.and(Bool.not(Li.needs(t)) && W.is_none(G.node_of(t)), calm(r))

def belt_tame(aligned: Bool, +b: G.Block, h: M.Yes(tame(G.Pushed{b}))) -> M.Yes(tame(G.belt_entry(aligned, b))):
  match aligned:
    case True{}:
      {==}
    case False{}:
      h

def bridge_tame(beam: Bool, +b: G.Block, h: M.Yes(tame(G.Beamed{b}))) -> M.Yes(tame(G.bridge_entry(beam, b))):
  match beam:
    case True{}:
      h
    case False{}:
      {==}

def entry_tame(b: G.Block, +aligned: Bool, +bare: Bool, +fast: Bool) -> M.Yes(tame(G.entry_of(b, aligned, bare, fast))):
  match b:
    case G.Factory{k}:
      {==}
    case G.Conveyor{}:
      belt_tame(aligned, G.Conveyor{}, {==})
    case G.Titanium{}:
      belt_tame(aligned, G.Titanium{}, {==})
    case G.Armored{}:
      belt_tame(aligned, G.Armored{}, {==})
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      bridge_tame(bare, G.Bridge{}, {==})
    case G.Phase{}:
      bridge_tame(bare || fast, G.Phase{}, {==})
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Void{}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Plastanium{}:
      {==}

def kind_tame(s: Maybe<&2, G.Spot>, +from: Game.Rot, +rate: Rate.Rate) -> M.Yes(tame(G.entry_kind(s, from, rate))):
  match s:
    case None{}:
      {==}
    case Some{G.Spot{k, G.Tile{+b, x, y, +rot, item, +to, links}}}:
      entry_tame(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(rate))

def pushed_go(p: Bool, h: M.Yes(Bool.not(p) && True{})) -> M.Yes(Bool.not(p) && True{}):
  h

def beamed_go(p: Bool, -b: Bool, h: M.Yes(Li.imp(p, False{}) && True{})) -> M.Yes(Li.imp(p, b)):
  match p:
    case True{}:
      Empty.absurd(M.Yes(b), M.clash(h))
    case False{}:
      {==}

def any_true(b: Bool) -> M.Yes(Li.imp(b, True{})):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def pushed_calm(b: G.Block, at: Game.Link, +rot: Game.Rot, h: M.Yes(tame(G.Pushed{b}))) ->
    M.Yes(Bool.not(Li.needs(G.outside(b, at, rot, None{}))) && W.is_none(G.node_of(G.outside(b, at, rot, None{})))):
  match b at:
    case G.Factory{+k} Game.Link{x, y}:
      pushed_go(G.power_of(k), h)
    case G.Conveyor{} Game.Link{x, y}:
      {==}
    case G.Titanium{} Game.Link{x, y}:
      {==}
    case G.Armored{} Game.Link{x, y}:
      {==}
    case G.Junction{} Game.Link{x, y}:
      {==}
    case G.Bridge{} Game.Link{x, y}:
      {==}
    case G.Phase{} Game.Link{x, y}:
      Empty.absurd(M.Yes(Bool.not(Li.needs(G.outside(G.Phase{}, Game.Link{x, y}, rot, None{}))) && W.is_none(G.node_of(G.outside(G.Phase{}, Game.Link{x, y}, rot, None{})))), M.clash(h))
    case G.Sorter{} Game.Link{x, y}:
      {==}
    case G.Inverted{} Game.Link{x, y}:
      {==}
    case G.Overflow{} Game.Link{x, y}:
      {==}
    case G.Underflow{} Game.Link{x, y}:
      {==}
    case G.Router{} Game.Link{x, y}:
      {==}
    case G.Distributor{} Game.Link{x, y}:
      {==}
    case G.Unloader{} Game.Link{x, y}:
      {==}
    case G.Void{} Game.Link{x, y}:
      {==}
    case G.Node{} Game.Link{x, y}:
      Empty.absurd(M.Yes(Bool.not(Li.needs(G.outside(G.Node{}, Game.Link{x, y}, rot, None{}))) && W.is_none(G.node_of(G.outside(G.Node{}, Game.Link{x, y}, rot, None{})))), M.clash(h))
    case G.Large{} Game.Link{x, y}:
      Empty.absurd(M.Yes(Bool.not(Li.needs(G.outside(G.Large{}, Game.Link{x, y}, rot, None{}))) && W.is_none(G.node_of(G.outside(G.Large{}, Game.Link{x, y}, rot, None{})))), M.clash(h))
    case G.Driver{} Game.Link{x, y}:
      Empty.absurd(M.Yes(Bool.not(Li.needs(G.outside(G.Driver{}, Game.Link{x, y}, rot, None{}))) && W.is_none(G.node_of(G.outside(G.Driver{}, Game.Link{x, y}, rot, None{})))), M.clash(h))
    case G.Plastanium{} Game.Link{x, y}:
      {==}

def beamed_node(b: G.Block, at: Game.Link, +rot: Game.Rot, +to: Maybe<&2, Game.Link>, h: M.Yes(tame(G.Beamed{b}))) -> M.Yes(W.is_none(G.node_of(G.outside(b, at, rot, to)))):
  match b at:
    case G.Factory{+k} Game.Link{x, y}:
      {==}
    case G.Conveyor{} Game.Link{x, y}:
      {==}
    case G.Titanium{} Game.Link{x, y}:
      {==}
    case G.Armored{} Game.Link{x, y}:
      {==}
    case G.Junction{} Game.Link{x, y}:
      {==}
    case G.Bridge{} Game.Link{x, y}:
      {==}
    case G.Phase{} Game.Link{x, y}:
      {==}
    case G.Sorter{} Game.Link{x, y}:
      {==}
    case G.Inverted{} Game.Link{x, y}:
      {==}
    case G.Overflow{} Game.Link{x, y}:
      {==}
    case G.Underflow{} Game.Link{x, y}:
      {==}
    case G.Router{} Game.Link{x, y}:
      {==}
    case G.Distributor{} Game.Link{x, y}:
      {==}
    case G.Unloader{} Game.Link{x, y}:
      {==}
    case G.Void{} Game.Link{x, y}:
      {==}
    case G.Node{} Game.Link{x, y}:
      Empty.absurd(M.Yes(W.is_none(G.node_of(G.outside(G.Node{}, Game.Link{x, y}, rot, to)))), M.clash(h))
    case G.Large{} Game.Link{x, y}:
      Empty.absurd(M.Yes(W.is_none(G.node_of(G.outside(G.Large{}, Game.Link{x, y}, rot, to)))), M.clash(h))
    case G.Driver{} Game.Link{x, y}:
      {==}
    case G.Plastanium{} Game.Link{x, y}:
      {==}

def beamed_own(b: G.Block, at: Game.Link, +rot: Game.Rot, +to: Maybe<&2, Game.Link>, +j: Nat, +gs: +List<Nat>, h: M.Yes(tame(G.Beamed{b}))) ->
    M.Yes(Li.imp(Li.needs(G.outside(b, at, rot, to)), B.has_nat(B.cons_if(G.is_phase(b), j, gs), j))):
  match b at:
    case G.Factory{+k} Game.Link{x, y}:
      beamed_go(G.power_of(k), B.has_nat(gs, j), h)
    case G.Conveyor{} Game.Link{x, y}:
      {==}
    case G.Titanium{} Game.Link{x, y}:
      {==}
    case G.Armored{} Game.Link{x, y}:
      {==}
    case G.Junction{} Game.Link{x, y}:
      {==}
    case G.Bridge{} Game.Link{x, y}:
      {==}
    case G.Phase{} Game.Link{x, y}:
      Li.imp_then(Li.goes(to), True{}, B.has_nat(j <> gs, j), any_true(Li.goes(to)), (%Equal.sym(Bool, Nat.is_eq(j, j), True{}, A.is_eq_refl(j)) : M.Yes(_ || B.has_nat(gs, j)); {==}))
    case G.Sorter{} Game.Link{x, y}:
      {==}
    case G.Inverted{} Game.Link{x, y}:
      {==}
    case G.Overflow{} Game.Link{x, y}:
      {==}
    case G.Underflow{} Game.Link{x, y}:
      {==}
    case G.Router{} Game.Link{x, y}:
      {==}
    case G.Distributor{} Game.Link{x, y}:
      {==}
    case G.Unloader{} Game.Link{x, y}:
      {==}
    case G.Void{} Game.Link{x, y}:
      {==}
    case G.Node{} Game.Link{x, y}:
      {==}
    case G.Large{} Game.Link{x, y}:
      {==}
    case G.Driver{} Game.Link{x, y}:
      {==}
    case G.Plastanium{} Game.Link{x, y}:
      {==}

def cons_has(o: Bool, +k: Nat, +gs: +List<Nat>, +j: Nat) -> M.Yes(Li.imp(B.has_nat(gs, j), B.has_nat(B.cons_if(o, k, gs), j))):
  match o:
    case True{}:
      Li.imp_or(False{}, B.has_nat(gs, j), Nat.is_eq(k, j), B.has_nat(gs, j), {==}, Li.imp_self(B.has_nat(gs, j)))
    case False{}:
      Li.imp_self(B.has_nat(gs, j))

# More that has power of its own changes nothing for the others.
def owned_more(ws: +List<G.Tile>, +k: Nat, +gs: +List<Nat>, +o: Bool, +j: Nat, +h: M.Yes(W.owned(ws, k, gs))) -> M.Yes(W.owned(ws, k, B.cons_if(o, j, gs))):
  match ws:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +u = Li.needs(t)
      +a = Li.imp(u, B.has_nat(gs, k))
      Li.both(Li.imp(u, B.has_nat(B.cons_if(o, j, gs), k)), W.owned(r, 1n+k, B.cons_if(o, j, gs)),
        Li.imp_then(u, B.has_nat(gs, k), B.has_nat(B.cons_if(o, j, gs), k), M.left(a, W.owned(r, 1n+k, gs), h), cons_has(o, j, gs, k)), owned_more(r, 1n+k, gs, o, j, M.right(a, W.owned(r, 1n+k, gs), h)))

def Around(l: G.Leads, +k: Nat) -> Data:
  match l:
    case G.Leads{+es, ls, +gs}:
      M.Yes(W.owned(es, k, gs) && W.nodeless(es))

def not_then(+u: Bool, -b: Bool, h: M.Yes(Bool.not(u))) -> M.Yes(Li.imp(u, b)):
  match u:
    case True{}:
      Empty.absurd(M.Yes(b), M.clash(h))
    case False{}:
      {==}

def join_around(e: G.Entry, +s: Maybe<&2, G.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, rest: G.Leads,
  +h: M.Yes(tame(e)), g: Around(rest, G.next(G.led(e, s, k, x, y, from, item, rate), k))) -> Around(G.join(G.led(e, s, k, x, y, from, item, rate), k, rest), k):
  match e rest:
    case G.Direct{} G.Leads{es, ls, gs}:
      g
    case G.Pushed{+b} G.Leads{+es, ls, +gs}:
      +t = {G.outside(b, B.ahead(x, y, from, 1n), B.back(from), None{}) : G.Tile}
      +c = {pushed_calm(b, B.ahead(x, y, from, 1n), B.back(from), h) : M.Yes(Bool.not(Li.needs(t)) && W.is_none(G.node_of(t)))}
      +f = {g : M.Yes(W.owned(es, 1n+k, gs) && W.nodeless(es))}
      +own = Li.imp(Li.needs(t), B.has_nat(gs, k))
      Li.both(own && W.owned(es, 1n+k, gs), W.is_none(G.node_of(t)) && W.nodeless(es),
        Li.both(own, W.owned(es, 1n+k, gs), not_then(Li.needs(t), B.has_nat(gs, k), M.left(Bool.not(Li.needs(t)), W.is_none(G.node_of(t)), c)), M.left(W.owned(es, 1n+k, gs), W.nodeless(es), f)),
        Li.both(W.is_none(G.node_of(t)), W.nodeless(es), M.right(Bool.not(Li.needs(t)), W.is_none(G.node_of(t)), c), M.right(W.owned(es, 1n+k, gs), W.nodeless(es), f)))
    case G.Beamed{+b} G.Leads{+es, ls, +gs}:
      +t = {G.outside(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}}) : G.Tile}
      +f = {g : M.Yes(W.owned(es, 1n+k, gs) && W.nodeless(es))}
      +hs = B.cons_if(G.is_phase(b), k, gs)
      +own = Li.imp(Li.needs(t), B.has_nat(hs, k))
      Li.both(own && W.owned(es, 1n+k, hs), W.is_none(G.node_of(t)) && W.nodeless(es),
        Li.both(own, W.owned(es, 1n+k, hs), beamed_own(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}}, k, gs, h),
          owned_more(es, 1n+k, gs, G.is_phase(b), k, M.left(W.owned(es, 1n+k, gs), W.nodeless(es), f))),
        Li.both(W.is_none(G.node_of(t)), W.nodeless(es), beamed_node(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}}, h), M.right(W.owned(es, 1n+k, gs), W.nodeless(es), f)))

def leads_around(ins: +List<G.Inlet>, +ts: +List<G.Tile>, +k: Nat) -> Around(G.leads(ins, ts, k), k):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +s = G.find(ts, 0n, 4n+x, 4n+y)
      +e = G.entry_kind(s, from, rate)
      +n = G.next(G.led(e, s, k, 4n+x, 4n+y, from, item, rate), k)
      join_around(e, s, k, 4n+x, 4n+y, from, item, rate, G.leads(rest, ts, n), kind_tame(s, from, rate), leads_around(rest, ts, n))

def calm_belt(at: Game.Link, rot: Game.Rot, +ws: +List<G.Tile>, h: M.Yes(calm(ws))) -> M.Yes(calm(G.outside(G.Conveyor{}, at, rot, None{}) <> ws)):
  match at:
    case Game.Link{x, y}:
      h

def calm_void(at: Game.Link, rot: Game.Rot, +ws: +List<G.Tile>, h: M.Yes(calm(ws))) -> M.Yes(calm(G.outside(G.Void{}, at, rot, None{}) <> ws)):
  match at:
    case Game.Link{x, y}:
      h

def calm_both(d: G.Drains) -> Bool:
  match d:
    case G.Drains{es, vs}:
      calm(es) && calm(vs)

def drain_calm(direct: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, rest: G.Drains, h: M.Yes(calm_both(rest))) -> M.Yes(calm_both(G.drain(direct, x, y, dir, rest))):
  match direct rest:
    case True{} G.Drains{+es, +vs}:
      +g = {h : M.Yes(calm(es) && calm(vs))}
      Li.both(calm(es), calm(G.outside(G.Void{}, B.ahead(x, y, dir, 1n), dir, None{}) <> vs), M.left(calm(es), calm(vs), g), calm_void(B.ahead(x, y, dir, 1n), dir, vs, M.right(calm(es), calm(vs), g)))
    case False{} G.Drains{+es, +vs}:
      +g = {h : M.Yes(calm(es) && calm(vs))}
      Li.both(calm(G.outside(G.Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{}) <> es), calm(G.outside(G.Void{}, B.ahead(x, y, dir, 2n), dir, None{}) <> vs),
        calm_belt(B.ahead(x, y, dir, 1n), dir, es, M.left(calm(es), calm(vs), g)), calm_void(B.ahead(x, y, dir, 2n), dir, vs, M.right(calm(es), calm(vs), g)))

def drains_calm(outs: +List<P.Outlet>, +ts: +List<G.Tile>) -> M.Yes(calm_both(G.drains(outs, ts))):
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      drain_calm(G.faces_out(G.find(ts, 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, G.drains(rest, ts), drains_calm(rest, ts))

def backs_calm(ls: +List<G.Lead>) -> M.Yes(calm(G.backs(ls))):
  match ls:
    case Nil{}:
      {==}
    case Con{G.Lead{item, entry, +at, +dir, rate}, +r}:
      calm_belt(at, dir, G.backs(r), backs_calm(r))

def calm_app(xs: +List<G.Tile>, +ys: +List<G.Tile>, +h: M.Yes(calm(xs)), +g: M.Yes(calm(ys))) -> M.Yes(calm(List.append(&2, G.Tile, xs, ys))):
  match xs:
    case Nil{}:
      g
    case Con{+t, +r}:
      +a = Bool.not(Li.needs(t)) && W.is_none(G.node_of(t))
      Li.both(a, calm(List.append(&2, G.Tile, r, ys)), M.left(a, calm(r), h), calm_app(r, ys, M.right(a, calm(r), h), g))

def owned_calm(ys: +List<G.Tile>, +k: Nat, +gs: +List<Nat>, +g: M.Yes(calm(ys))) -> M.Yes(W.owned(ys, k, gs) && W.nodeless(ys)):
  match ys:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +u = Li.needs(t)
      +z = W.is_none(G.node_of(t))
      +a = M.left(Bool.not(u) && z, calm(r), g)
      +f = owned_calm(r, 1n+k, gs, M.right(Bool.not(u) && z, calm(r), g))
      +own = Li.imp(u, B.has_nat(gs, k))
      Li.both(own && W.owned(r, 1n+k, gs), z && W.nodeless(r),
        Li.both(own, W.owned(r, 1n+k, gs), not_then(u, B.has_nat(gs, k), M.left(Bool.not(u), z, a)), M.left(W.owned(r, 1n+k, gs), W.nodeless(r), f)),
        Li.both(z, W.nodeless(r), M.right(Bool.not(u), z, a), M.right(W.owned(r, 1n+k, gs), W.nodeless(r), f)))

def owned_app(xs: +List<G.Tile>, +ys: +List<G.Tile>, +k: Nat, +gs: +List<Nat>, +h: M.Yes(W.owned(xs, k, gs) && W.nodeless(xs)), +g: M.Yes(calm(ys))) ->
    M.Yes(W.owned(List.append(&2, G.Tile, xs, ys), k, gs) && W.nodeless(List.append(&2, G.Tile, xs, ys))):
  match xs:
    case Nil{}:
      owned_calm(ys, k, gs, g)
    case Con{+t, +r}:
      +all = List.append(&2, G.Tile, r, ys)
      +z = W.is_none(G.node_of(t))
      +own = Li.imp(Li.needs(t), B.has_nat(gs, k))
      +a = M.left(own && W.owned(r, 1n+k, gs), z && W.nodeless(r), h)
      +b = M.right(own && W.owned(r, 1n+k, gs), z && W.nodeless(r), h)
      +f = owned_app(r, ys, 1n+k, gs, Li.both(W.owned(r, 1n+k, gs), W.nodeless(r), M.right(own, W.owned(r, 1n+k, gs), a), M.right(z, W.nodeless(r), b)), g)
      Li.both(own && W.owned(all, 1n+k, gs), z && W.nodeless(all),
        Li.both(own, W.owned(all, 1n+k, gs), M.left(own, W.owned(r, 1n+k, gs), a), M.left(W.owned(all, 1n+k, gs), W.nodeless(all), f)),
        Li.both(z, W.nodeless(all), M.left(z, W.nodeless(r), b), M.right(W.owned(all, 1n+k, gs), W.nodeless(all), f)))

def around_ok(l: G.Leads, d: G.Drains, +k: Nat, h: Around(l, k), g: M.Yes(calm_both(d))) -> M.Yes(W.owned(around(l, d), k, G.grid_of(l)) && W.nodeless(around(l, d))):
  match l d:
    case G.Leads{+es, +ls, +gs} G.Drains{+ds, +vs}:
      +f = {g : M.Yes(calm(ds) && calm(vs))}
      owned_app(es, List.append(&2, G.Tile, ds, List.append(&2, G.Tile, G.backs(G.grouped(ls)), vs)), k, gs, h,
        calm_app(ds, List.append(&2, G.Tile, G.backs(G.grouped(ls)), vs), M.left(calm(ds), calm(vs), f),
          calm_app(G.backs(G.grouped(ls)), vs, backs_calm(G.grouped(ls)), M.right(calm(ds), calm(vs), f))))

# ---- A design ----

# With the file's links every block that needs power has it, and no link leads out
# of the print.
def powered_at(+ts: +List<G.Tile>, +gs: +List<Game.Link>) -> Bool:
  W.lands(ts, ts) && W.lit_with(ts, gs, W.links_of(ts))

def powered(d: G.Design) -> Bool:
  match d:
    case G.Design{G.Layout{w, h, us}, ins, outs, gs}:
      powered_at(G.shift(us), gs)

def lamps_lit(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +h: M.Yes(powered_at(ts, gs))) ->
    M.Yes(Li.all_lit(all_of(ts, ins, outs), lamps(ts, ins, outs, gs))):
  +ld = leads_at(ts, ins)
  +ar = around(ld, G.drains(outs, ts))
  +own = G.grid_of(ld)
  +f = around_ok(ld, G.drains(outs, ts), G.tlen(ts), leads_around(ins, ts, G.tlen(ts)), drains_calm(outs, ts))
  W.all_powered(ts, gs, ar, own, M.right(W.lands(ts, ts), W.lit_with(ts, gs, W.links_of(ts)), h), M.left(W.lands(ts, ts), W.lit_with(ts, gs, W.links_of(ts)), h),
    M.right(W.owned(ar, G.tlen(ts), own), W.nodeless(ar), f), M.left(W.owned(ar, G.tlen(ts), own), W.nodeless(ar), f))

# ---- However the power gets there ----

# Everything that stands, the outside belts included.
def places(d: G.Design) -> +List<G.Tile>:
  match d:
    case G.Design{G.Layout{w, h, us}, +ins, +outs, gs}:
      all_of(G.shift(us), ins, outs)

# As GenLaw.holds, when on says who has power.
def holds_on(+q: L.Request, +n: Nat, +d: G.Design, +gs: +List<Rate.Rate>, +l: B.Luck, +on: +List<Bool>) -> Type:
  +r = L.recipe_of(q)
  L.Steady(r, L.wanted_of(q), n, gs, init_on(G.Job{r, d, M.Nominal{}, l}, on), init_on(G.Job{r, d, M.Float{}, l}, on))

# As GenLaw.works, but for every on that gives power to each block that needs it.
def works_lit(+q: L.Request, +d: G.Design, +n: Nat) -> Type:
  M.Yes(L.legal(d, L.split(q, Nat.sub(n, 1n)))) & (@rs:+List<Rate.Rate> -> @gs:+List<Rate.Rate> ->
    M.Yes(L.offers(d, rs, L.split(q, Nat.sub(n, 1n)))) -> M.Yes(L.offers(d, gs, L.split(q, Nat.sub(n, 1n)))) ->
    M.Yes(L.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))) -> @l:B.Luck -> @on:+List<Bool> ->
      M.Yes(Li.all_lit(places(L.supplied(d, rs)), on)) -> holds_on(q, n, L.supplied(d, rs), L.asked(L.supplied(d, gs)), l, on))

def start_like(+r: G.Recipe, +w: Nat, +h: Nat, +us: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +t: M.Timing, +l: B.Luck, +on: +List<Bool>,
  +p: M.Yes(powered_at(G.shift(us), gs)), +a: M.Yes(Li.all_lit(all_of(G.shift(us), ins, outs), on))) ->
    {still(L.start(G.Job{r, mk(w, h, us, ins, outs, gs), t, l})) == still(init_on(G.Job{r, mk(w, h, us, ins, outs, gs), t, l}, on)) : G.Live}:
  +j = {G.Job{r, mk(w, h, us, ins, outs, gs), t, l} : G.Job}
  +ts = G.shift(us)
  %Equal.sym(G.Live, G.init(j), init_on(j, lamps(ts, ins, outs, gs)), init_is(r, w, h, us, ins, outs, gs, t, l)) : {still(_) == still(init_on(j, on)) : G.Live}
  live_lit(r, all_of(ts, ins, outs), feeds_at(G.tlen(ts), leads_at(ts, ins), G.drains(outs, ts)), t, lamps(ts, ins, outs, gs), on, l, G.all_modelled(us), lamps_lit(ts, ins, outs, gs, p), a)

law any_power:
  for +q: L.Request
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for +us: +List<G.Tile>
  for +ins: +List<G.Inlet>
  for +outs: +List<P.Outlet>
  for +gs: +List<Game.Link>
  for +p: M.Yes(powered(mk(w, h, us, ins, outs, gs)))
  for k: L.works(q, mk(w, h, us, ins, outs, gs), n)
  works_lit(q, mk(w, h, us, ins, outs, gs), n)

def any_power(q, n, w, h, us, ins, outs, gs, p, k):
  (legal, keeps) = k
  +r = L.recipe_of(q)
  (legal, +rs => +bs => o => o2 => s => +l => +on => +a =>
    steady_like(r, L.wanted_of(q), n, L.asked(L.supplied(mk(w, h, us, ins, outs, gs), bs)), L.start(G.Job{r, mk(w, h, us, L.refit(ins, rs), outs, gs), M.Nominal{}, l}),
      L.start(G.Job{r, mk(w, h, us, L.refit(ins, rs), outs, gs), M.Float{}, l}), init_on(G.Job{r, mk(w, h, us, L.refit(ins, rs), outs, gs), M.Nominal{}, l}, on),
      init_on(G.Job{r, mk(w, h, us, L.refit(ins, rs), outs, gs), M.Float{}, l}, on), start_like(r, w, h, us, L.refit(ins, rs), outs, gs, M.Nominal{}, l, on, p, a),
      start_like(r, w, h, us, L.refit(ins, rs), outs, gs, M.Float{}, l, on, p, a), keeps(rs, bs, o, o2, s, l)))

# And back: if it works for every such on, it does with the links of its file.
law from_lit:
  for +q: L.Request
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for +us: +List<G.Tile>
  for +ins: +List<G.Inlet>
  for +outs: +List<P.Outlet>
  for +gs: +List<Game.Link>
  for +p: M.Yes(powered(mk(w, h, us, ins, outs, gs)))
  for k: works_lit(q, mk(w, h, us, ins, outs, gs), n)
  L.works(q, mk(w, h, us, ins, outs, gs), n)

def from_lit(q, n, w, h, us, ins, outs, gs, p, k):
  (legal, keeps) = k
  +r = L.recipe_of(q)
  +want = L.wanted_of(q)
  (legal, +rs => +bs => o => o2 => s => +l =>
    (%Equal.sym(G.Live, L.start(G.Job{r, mk(w, h, us, L.refit(ins, rs), outs, gs), M.Nominal{}, l}), init_on(G.Job{r, mk(w, h, us, L.refit(ins, rs), outs, gs), M.Nominal{}, l}, lamps(G.shift(us), L.refit(ins, rs), outs, gs)),
        init_is(r, w, h, us, L.refit(ins, rs), outs, gs, M.Nominal{}, l)) :
      L.Steady(r, want, n, L.asked(L.supplied(mk(w, h, us, ins, outs, gs), bs)), _, L.start(G.Job{r, mk(w, h, us, L.refit(ins, rs), outs, gs), M.Float{}, l}))
     %Equal.sym(G.Live, L.start(G.Job{r, mk(w, h, us, L.refit(ins, rs), outs, gs), M.Float{}, l}), init_on(G.Job{r, mk(w, h, us, L.refit(ins, rs), outs, gs), M.Float{}, l}, lamps(G.shift(us), L.refit(ins, rs), outs, gs)),
        init_is(r, w, h, us, L.refit(ins, rs), outs, gs, M.Float{}, l)) :
      L.Steady(r, want, n, L.asked(L.supplied(mk(w, h, us, ins, outs, gs), bs)),
        init_on(G.Job{r, mk(w, h, us, L.refit(ins, rs), outs, gs), M.Nominal{}, l}, lamps(G.shift(us), L.refit(ins, rs), outs, gs)), _)
     keeps(rs, bs, o, o2, s, l, lamps(G.shift(us), L.refit(ins, rs), outs, gs), lamps_lit(G.shift(us), L.refit(ins, rs), outs, gs, p))))
