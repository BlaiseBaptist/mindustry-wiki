import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as Chain
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./Last.bend as Last
import ./LastQuiet.bend as Q
import ./LastSplit.bend as S
import ./LastStart.bend as Start
import ./LastTick.bend as Z
import ./LastWay.bend as Y
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# The last case of four needed smelters, part 7: a design with a trail (LastSplit.Family) never works, for
# every order of its tiles.

# ---- The inlets of the design at full supply bring only coal and sand ----

def refit_raw(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +h: M.Yes(Chain.raw_ins(ins))) -> M.Yes(Chain.raw_ins(L.refit(ins, rs))):
  match ins rs:
    case Nil{} rs:
      {==}
    case Con{i, rest} Nil{}:
      h
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      M.joined(H.raw(item), Chain.raw_ins(L.refit(rest, more)), M.left(H.raw(item), Chain.raw_ins(rest), h), refit_raw(rest, more, M.right(H.raw(item), Chain.raw_ins(rest), h)))

def same_raw(fs: +List<B.Feed>, +h: M.Yes(Chain.feeds_raw(fs))) -> M.Yes(Q.all_raw(fs)):
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{+entry, +dir, +back, +item, +rate}, +r}:
      M.joined(H.raw(item), Q.all_raw(r), M.left(H.raw(item), Chain.feeds_raw(r), h), same_raw(r, M.right(H.raw(item), Chain.feeds_raw(r), h)))

def site_feeds(s: B.Site) -> +List<B.Feed>:
  match s:
    case B.Site{places, feeds, nodes, own}:
      feeds

def raw_supplied(d: B.Design, +rs: +List<Rate.Rate>, +h: M.Yes(B.inlets_ok(L.inlets(d), B.tiles_of(d), B.bounds(B.tiles_of(d))))) -> M.Yes(Q.all_raw(site_feeds(B.site(L.supplied(d, rs))))):
  match d:
    case B.Design{B.Layout{w, hi, +ts}, +old, +outs, grid}:
      +ins = L.refit(old, rs)
      +us = B.shift(ts)
      +ld = B.leads(ins, us, B.tlen(us))
      +ls = B.leads_of(ld)
      +rl = {Chain.all_leads_raw(ins, us, B.tlen(us), refit_raw(old, rs, Chain.ins_raw(old, ts, B.bounds(ts), h))) : M.Yes(Chain.leads_raw(ls))}
      +k = Nat.add(B.tlen(us), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(B.drains(outs, us)))))
      same_raw(B.feeds_of(B.grouped(ls), k), Chain.feeds_of_raw(B.grouped(ls), k,
        Chain.append_raw(B.group(ls, B.first_item(ls), True{}), B.group(ls, B.first_item(ls), False{}), Chain.group_raw(ls, B.first_item(ls), True{}, rl), Chain.group_raw(ls, B.first_item(ls), False{}, rl))))

# ---- The first dawn ----

def zeros_at(k: Nat, fs: +List<B.Feed>) -> {Z.nth0(k, B.zeros(fs)) == 0n : Nat}:
  match k fs:
    case 0n Nil{}:
      {==}
    case 0n Con{f, r}:
      {==}
    case 1n+j Nil{}:
      zeros_at(j, Nil{})
    case 1n+j Con{f, r}:
      zeros_at(j, r)

# The inlet of the trail is due in time.
def due_of(f: Maybe<&2, B.Feed>, +parts: +List<B.Part>, +n: Nat, +end: Nat, +h: M.Yes(S.fed_first(f, parts, n, end))) -> M.Yes(S.due_by(n, Z.rate_at(f))):
  match f:
    case None{}:
      H.no_yes(M.Yes(S.due_by(n, Rate.Rate{0n, 0n})), h)
    case Some{B.Feed{+entry, +dir, +back, +item, +rate}}:
      +a = S.due_by(n, rate)
      +b = S.lands(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), end)
      M.left(a, b, M.right(H.raw(item), a && b, h))

def time_first(+ws: Nat, +r: Rate.Rate, +du: M.Yes(S.due_by(Nat.sub(39n, ws), r))) -> M.Yes(Nat.is_le(1n+ws, 39n)):
  +e = Nat.sub(39n, ws)
  +u = Rate.den(r)
  +nn = Rate.num(r)
  +p = Nat.is_lt(0n, u)
  +q = Nat.is_le(u, Nat.mul(e, nn))
  Z.sub_left(39n, ws, 0n, Z.below(0n, e, nn, A.lt_le_trans(0n, u, Nat.mul(e, nn), M.left(p, q, du), M.right(p, q, du))))

def first_dawn(+path: +List<Nat>, +far: Nat, +k: Nat, +places: +List<B.Tile>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +feeds: +List<B.Feed>, +fault: Bool, +g: Start.Born(places, parts, cells, 0n, parts),
  +le: M.Yes(S.leads(path, far, parts)), +di: M.Yes(S.distinct(path)), +du: M.Yes(S.due_by(Nat.sub(39n, S.waits(path, far, parts)), Z.rate_at(List.get(&2, B.Feed, feeds, k))))) ->
    Z.Dawns(path, far, 39n, 0n, Z.rate_at(List.get(&2, B.Feed, feeds, k)), k, parts, B.State{cells, B.order(places, 0n), B.zeros(feeds), 0n, False{}, fault}):
  (+st, +hs) = g
  +r = Z.rate_at(List.get(&2, B.Feed, feeds, k))
  +w = Start.work0(places, cells)
  +n = List.length(&2, B.Part, parts)
  +pos = Nat.is_lt(0n, Rate.den(r))
  (Y.Hopes{}, ((Start.later_start(path, far, places, parts, cells, st, le), (le, (di, (time_first(S.waits(path, far, parts), r, du),
      M.joined(Nat.is_eq(Z.nth0(k, B.zeros(feeds)), 0n), pos, (%Equal.sym(Nat, Z.nth0(k, B.zeros(feeds)), 0n, zeros_at(k, feeds)) : M.Yes(Nat.is_eq(_, 0n))
        {==}), M.left(pos, Nat.is_le(Rate.den(r), Nat.mul(Nat.sub(39n, S.waits(path, far, parts)), Rate.num(r))), du)))))),
    (M.joined(H.sane(parts, Q.raws(parts), w), Q.calms(n, 0n, parts, w), hs, Start.calms_start(n, places, parts, cells, st)), Start.gated_start(n, places, parts, cells, st))))

def evens_of(+places: +List<B.Tile>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +g: Start.Born(places, parts, cells, 0n, parts)) -> M.Yes(Q.evens(parts)):
  (+st, +hs) = g
  Start.evens_start(places, parts, cells, st)

def trail_breaks(+path: +List<Nat>, +far: Nat, +k: Nat, +places: +List<B.Tile>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +feeds: +List<B.Feed>, +fault: Bool, +l: B.Luck, +g: Start.Born(places, parts, cells, 0n, parts), +raw: M.Yes(Q.all_raw(feeds)),
  +ru: M.Yes(S.rushes(far, parts, feeds, S.Trail{l, k, path}))) -> Z.Broke(Nat.add(39n, 1n+far), parts, feeds, B.State{cells, B.order(places, 0n), B.zeros(feeds), 0n, False{}, fault}):
  +n = Nat.sub(39n, S.waits(path, far, parts))
  +f = List.get(&2, B.Feed, feeds, k)
  +a = S.leads(path, far, parts)
  +b = S.distinct(path)
  +c = S.fed_first(f, parts, n, S.head_of(path))
  +ab = {M.left(a && b, c, ru) : M.Yes(a && b)}
  +ff = {M.right(a && b, c, ru) : M.Yes(c)}
  +du = {due_of(f, parts, n, S.head_of(path), ff) : M.Yes(S.due_by(n, Z.rate_at(f)))}
  Z.days(39n, B.State{cells, B.order(places, 0n), B.zeros(feeds), 0n, False{}, fault}, path, far, 0n, k, parts, feeds, {==}, evens_of(places, parts, cells, g), raw, ff, du,
    first_dawn(path, far, k, places, parts, cells, feeds, fault, g, M.left(a, b, ab), M.right(a, b, ab), du))

def site_breaks(s: B.Site, l: B.Luck, +far: Nat, +k: Nat, +path: +List<Nat>, +fault: Bool, +raw: M.Yes(Q.all_raw(site_feeds(s))),
  +ru: M.Yes(S.rushes(far, S.parts_of(B.plant_of(s, M.Nominal{}, l)), S.feeds_of(B.plant_of(s, M.Nominal{}, l)), S.Trail{l, k, path}))) ->
    M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(39n, 1n+far), B.Live{B.plant_of(s, M.Nominal{}, l), B.start(s, l, fault)}))):
  match s l:
    case B.Site{+places, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      +on = B.power(places, nodes, own)
      +ps = B.trays(B.has_tray(places), B.parts(places, 0n, places, M.Nominal{}, on, orders), places, orders)
      trail_breaks(path, far, k, places, ps, B.cells(places, 0n, places, orders, used), feeds, fault, B.Luck{orders, used}, Start.born(B.has_tray(places), places, on, orders, used, ps), raw, ru)

def inlets_fine(+q: Rate.Request, +d: B.Design, +legal: M.Yes(L.legal(d, q))) -> M.Yes(B.inlets_ok(L.inlets(d), B.tiles_of(d), B.bounds(B.tiles_of(d)))):
  Last.inlets_legal(d, q, M.right(B.placed(d), B.ports_ok(d, q), M.left(B.legal(d, q), L.enough(L.inlets(d), M.Coal{}, L.use(q, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(q, M.Sand{})), legal)))

# ---- Such a design never works ----

def family_faults(+d: B.Design, t: S.Trail, +raw: M.Yes(Q.all_raw(site_feeds(B.site(Last.filled(d))))), +h: M.Yes(S.rushed(d, t))) ->
    M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 100n, B.init(S.job_of(d, S.luck_of(t)))))):
  match t:
    case S.Trail{+l, +k, +path}:
      site_breaks(B.site(Last.filled(d)), l, 60n, k, path, Bool.not(B.placed(Last.filled(d))) || B.dock_short(B.site(Last.filled(d)), l), raw, h)

def trail_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +t: S.Trail, +h: M.Yes(S.rushed(d, t)), +four: Last.Needs_four(q, n), w: L.works(q, d, n)) -> Empty:
  (+legal, more) = w
  +s = M.split(q, Nat.sub(n, 1n))
  +raw = {raw_supplied(d, Last.tops(L.inlets(d), B.tiles_of(d)), inlets_fine(s, d, legal)) : M.Yes(Q.all_raw(site_feeds(B.site(Last.filled(d)))))}
  Last.fault_ends(B.init(S.job_of(d, S.luck_of(t))), Rate.per_tick(T.wanted_of(q)), n, 100n, H.wanted_tick(T.wanted_of(q), Last.needs_wanted(q, n, four)),
    family_faults(d, t, raw, h), Last.full_kept(q, d, n, S.luck_of(t), (legal, more)))

# The seam, part (b): for any design, listed or not, and any order of its tiles. No open argument.
def family_fails(+q: Rate.Request, +d: B.Design, +n: Nat, fam: S.Family(d), +four: Last.Needs_four(q, n), w: L.works(q, d, n)) -> Empty:
  (+t, h) = fam
  trail_fails(q, d, n, t, h, four, w)
