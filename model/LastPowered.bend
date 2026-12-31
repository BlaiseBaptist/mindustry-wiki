import Base
import ./Arith.bend as A
import ./BlockPlace.bend as BP
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ../Inventory.bend as I
import ./Last.bend as Last
import ./LastCanon.bend as K
import ./LastFar.bend as F
import ./LastFull.bend as U
import ./LastLamps.bend as J
import ./LastLoose.bend as Z
import ./LastMoved.bend as MV
import ./LastPlan.bend as W
import ./LastPlanned.bend as V
import ./LastRoles.bend as R
import ./LastSet.bend as S
import ./LastSoak.bend as SK
import ./Law.bend as L
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Timing.bend as T
import ./Yield.bend as Y

# A print that stands to a plan and works has power at every smelter and at every linked phase conveyor, if four smelters are needed.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# ---- How such a print starts at full supply ----

def begun_at(+full: B.Design, +u: B.Design, +e: B.Design, +on: +List<Bool>, +l: B.Luck, s: S.Same(full, u, on, l), +mv: {K.fresh(e, on, l) == K.fresh(u, on, l) : B.Live}, +lit: {K.lights(B.site(full)) == on : +List<Bool>}) ->
    {B.init(B.Job{full, M.Nominal{}, l}) == K.fresh(e, on, l) : B.Live}:
  (+st, +fr) = s
  Equal.trans(B.Live, B.init(B.Job{full, M.Nominal{}, l}), K.fresh(full, on, l), K.fresh(e, on, l), K.fresh_is(full, on, l, st, lit),
    Equal.trans(B.Live, K.fresh(full, on, l), K.fresh(u, on, l), K.fresh(e, on, l), fr, Equal.sym(B.Live, K.fresh(e, on, l), K.fresh(u, on, l), mv)))

def begun(+w: Nat, +h: Nat, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +us: +List<B.Tile>, +js: +List<P.Inlet>, +ks: +List<P.Inlet>, +os: +List<P.Outlet>, +gr: +List<Game.Link>, +gr2: +List<Game.Link>, +on: +List<Bool>, +l: B.Luck,
    +mo: Yes(B.all_modelled(ts)), +c: Yes(S.calm(B.Design{B.Layout{w, h, us}, ks, os, gr2})), +cs: {Z.cuts(ts) == Z.cuts(BP.move_tiles(us, lx, ly)) : +List<B.Tile>}, +fi: {L.refit(js, Last.tops(js, us)) == ks : +List<P.Inlet>},
    +pr: {Z.pairs(B.Design{B.Layout{w, h, ts}, BP.move_ins(ks, lx, ly), BP.move_outs(os, lx, ly), gr}) == Z.pairs(BP.move(B.Design{B.Layout{w, h, us}, ks, os, gr2}, lx, ly)) : +List<Maybe<&2, B.Way>>},
    +lit: {K.lights(B.site(B.Design{B.Layout{w, h, ts}, BP.move_ins(ks, lx, ly), BP.move_outs(os, lx, ly), gr})) == on : +List<Bool>}) ->
    {B.init(B.Job{Last.filled(B.Design{B.Layout{w, h, ts}, BP.move_ins(js, lx, ly), BP.move_outs(os, lx, ly), gr}), M.Nominal{}, l}) == K.fresh(B.Design{B.Layout{w, h, us}, ks, os, gr2}, on, l) : B.Live}:
  +e = {B.Design{B.Layout{w, h, us}, ks, os, gr2} : B.Design}
  +mi = {BP.move_ins(ks, lx, ly) : +List<P.Inlet>}
  +mt = {BP.move_outs(os, lx, ly) : +List<P.Outlet>}
  +mu = {BP.move_tiles(us, lx, ly) : +List<B.Tile>}
  +full = {B.Design{B.Layout{w, h, ts}, mi, mt, gr} : B.Design}
  +cm = {Equal.trans(Bool, S.calm(BP.move(e, lx, ly)), S.calm(e), True{}, Equal.sym(Bool, S.calm(e), S.calm(BP.move(e, lx, ly)), S.calm_move(lx, ly, e)), c) : Yes(S.calm(BP.move(e, lx, ly)))}
  %Equal.sym(B.Design, Last.filled(B.Design{B.Layout{w, h, ts}, BP.move_ins(js, lx, ly), mt, gr}), full, U.filled_is(w, h, lx, ly, ts, us, js, ks, os, gr, cs, fi)) : {B.init(B.Job{_, M.Nominal{}, l}) == K.fresh(e, on, l) : B.Live}
  begun_at(full, BP.move(e, lx, ly), e, on, l, S.same_print(w, h, ts, mu, mi, mt, gr, BP.move_links(gr2, lx, ly), on, l, cm, mo, cs, pr), MV.fresh_move(lx, ly, e, on, l), lit)

# With the lights as they are the print starts as its clean copy does.
def begins(+plan: +List<W.Slot>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +vs: +List<P.Inlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>,
    +c: Yes(S.calm(W.copy(plan, ins, outs, w, h, ts))), +fi: {L.refit(W.own(ins, vs), Last.tops(W.own(ins, vs), W.clean(plan, ts))) == ins : +List<P.Inlet>},
    +ok: Yes(V.can(plan)), +b: Yes(V.built_to(plan, ts, lx, ly)), +a: Yes(V.safe(V.starts(plan, lx, ly), e, eto)), +r: Yes(R.roles(V.starts(plan, lx, ly), e, eto, ts, V.tos(plan, lx, ly)))) ->
    {B.init(B.Job{Last.filled(V.stood(w, h, ts, W.own(ins, vs), outs, lx, ly, gr)), M.Nominal{}, W.luck()}) == K.fresh(W.copy(plan, ins, outs, w, h, ts), K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr))), W.luck()) : B.Live}:
  +us = {W.clean(plan, ts) : +List<B.Tile>}
  +mu = {BP.move_tiles(us, lx, ly) : +List<B.Tile>}
  +ps = {V.tos(plan, lx, ly) : +List<Maybe<&2, Game.Link>>}
  +rl = {R.relinks(ts, ps) : +List<B.Tile>}
  +mi = {BP.move_ins(ins, lx, ly) : +List<P.Inlet>}
  +mt = {BP.move_outs(outs, lx, ly) : +List<P.Outlet>}
  +on = {K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr))) : +List<Bool>}
  +cd = {V.copy_same(plan, ts, lx, ly, b) : {rl == mu : +List<B.Tile>}}
  +ev = {W.copy(plan, ins, outs, w, h, ts) : B.Design}
  +cm = {Equal.trans(Bool, S.calm(BP.move(ev, lx, ly)), S.calm(ev), True{}, Equal.sym(Bool, S.calm(ev), S.calm(BP.move(ev, lx, ly)), S.calm_move(lx, ly, ev)), c) : Yes(S.calm(BP.move(ev, lx, ly)))}
  +pl = {B.places_of(B.site(BP.move(ev, lx, ly))) : +List<B.Tile>}
  +dy = {M.right(B.apart(pl), Z.dry(mi, B.shift(mu)), M.right(Bool.not(B.has_tray(pl)), B.apart(pl) && Z.dry(mi, B.shift(mu)), cm)) : Yes(Z.dry(mi, B.shift(mu)))}
  begun(w, h, lx, ly, ts, us, W.own(ins, vs), ins, outs, gr, Nil{}, on, W.luck(), V.can_do(plan, ts, lx, ly, ok, b), c,
    Equal.trans(+List<B.Tile>, Z.cuts(ts), Z.cuts(rl), Z.cuts(mu), R.cuts_relink(ts, ps), Equal.cong(+List<B.Tile>, +List<B.Tile>, z => Z.cuts(z), rl, mu, cd)), fi,
    {%cd : {Z.pairs(B.Design{B.Layout{w, h, ts}, mi, mt, gr}) == Z.pairs(B.Design{B.Layout{w, h, _}, mi, mt, Nil{}}) : +List<Maybe<&2, B.Way>>}
      V.pairs_safe(w, h, ts, ps, mi, mt, gr, Nil{}, V.starts(plan, lx, ly), e, eto, a, r, {%Equal.sym(+List<B.Tile>, rl, mu, cd) : Yes(Z.dry(mi, B.shift(_)))
        dy : Yes(Z.dry(mi, B.shift(rl)))}) : {Z.pairs(B.Design{B.Layout{w, h, ts}, mi, mt, gr}) == Z.pairs(B.Design{B.Layout{w, h, mu}, mi, mt, Nil{}}) : +List<Maybe<&2, B.Way>>}}, {==})

# ---- The smelters ----

def Keeps(+q: Rate.Request, +n: Nat, +x: B.Live) -> Type:
  C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(Rate.per_tick(T.wanted_of(q))), Nat.mul(Rate.den(Rate.per_tick(T.wanted_of(q))), n), x)

# At full supply it keeps its request too.
def keeps(+q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, w: L.works(q, d, n)) -> Keeps(q, n, B.init(B.Job{Last.filled(d), M.Nominal{}, l})):
  Service.one_delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), B.init(B.Job{Last.filled(d), M.Nominal{}, l}), n, Last.full_kept(q, d, n, l, w))

def ports_good(+q: Rate.Request, +d: B.Design, +legal: Yes(L.legal(d, q))) -> Y.CleanInlets(Y.inlets_in(Last.filled(d))):
  Y.supplied_clean(d, Last.tops(L.inlets(d), B.tiles_of(d)), Y.legal_clean(d, q, M.left(B.legal(d, q), L.enough(L.inlets(d), M.Coal{}, L.use(q, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(q, M.Sand{})), legal)))

# So many smelters have power that they can make what is asked.
def powers(+r: Rate.Rate, +n: Nat, +d: B.Design, +l: B.Luck, clean: Y.CleanInlets(Y.inlets_in(d)), k: C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), B.init(B.Job{d, M.Nominal{}, l}))) -> Yes(H.ample(r, n, Y.powered(d))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(Rate.den(r), n), Y.powered(d)), Nat.mul(Nat.mul(n, Y.powered(d)), Rate.den(r)), Y.copies_first(Rate.den(r), n, Y.powered(d))) : T.Le(Nat.mul(Rate.num(r), 40n), _)
  Y.enough_at(Rate.num(r), Rate.den(r), n, d, M.Nominal{}, l, clean, k)

def powered_is(+d: B.Design) -> {Y.powered(d) == Y.lit_site(B.site(d)) : Nat}:
  Equal.trans(Nat, Y.powered(d), Y.ovens(Y.parts_in(B.compile(B.job(d)))), Y.lit_site(B.site(d)), Equal.sym(Nat, Y.ovens(Y.parts_in(B.compile(B.job(d)))), Y.powered(d), Y.plant_same(B.compile(B.job(d)))), Y.plant_lit(B.site(d), M.Nominal{}, B.no_luck()))

def site_lamps(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gr: +List<Game.Link>) ->
    T.Le(Y.powered(B.Design{B.Layout{w, h, ts}, ins, outs, gr}), J.lamps(ts, K.lights(B.site(B.Design{B.Layout{w, h, ts}, ins, outs, gr})))):
  +d = {B.Design{B.Layout{w, h, ts}, ins, outs, gr} : B.Design}
  +t4 = {B.shift(ts) : +List<B.Tile>}
  +us = {PF.outer(ins, outs, t4) : +List<B.Tile>}
  +pl = {PF.plus(t4, us) : +List<B.Tile>}
  +on = {K.lights(B.site(d)) : +List<Bool>}
  %Equal.sym(Nat, Y.powered(d), Y.lit_site(B.site(d)), powered_is(d)) : T.Le(_, J.lamps(ts, on))
  %J.lamps_in(ts, us, on, PF.outer_light(ins, outs, t4)) : T.Le(Y.lit_site(B.site(d)), _)
  J.lamps_of(B.has_tray(pl), pl, 0n, pl, on, on, {==})

def lit_ends(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gr: +List<Game.Link>, +plan: +List<W.Slot>, +lx: Nat, +ly: Nat, +b: Yes(V.built_to(plan, ts, lx, ly))) -> Yes(J.fit(plan, K.lights(B.site(B.Design{B.Layout{w, h, ts}, ins, outs, gr})))):
  +t4 = {B.shift(ts) : +List<B.Tile>}
  +us = {PF.outer(ins, outs, t4) : +List<B.Tile>}
  J.fit_from(plan, ts, K.lights(B.site(B.Design{B.Layout{w, h, ts}, ins, outs, gr})), us, lx, ly, b, J.long_power(PF.plus(t4, us), B.grid_nodes(gr, t4), B.grid_of(B.leads(ins, t4, B.tlen(t4)))))

def four_or(+q: Rate.Request, +n: Nat, +k: Nat, +four: Last.Needs_four(q, n), +a: Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, k)), c: {Nat.is_le(k, 3n) == True{} : Bool} | {Nat.is_lt(3n, k) == True{} : Bool}) -> T.Le(4n, k):
  match c:
    case Inl{+x}:
      Empty.absurd(T.Le(4n, k), Last.not_both(H.ample(Rate.per_tick(T.wanted_of(q)), n, 3n), Last.more_ample(Rate.per_tick(T.wanted_of(q)), n, k, 3n, x, a), four))
    case Inr{+x}:
      A.succ_le_of_lt(3n, k, x)

def smelters_on(+q: Rate.Request, +n: Nat, +four: Last.Needs_four(q, n), +plan: +List<W.Slot>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +b: Yes(V.built_to(plan, ts, lx, ly)), +o4: T.Le(J.ovens(plan), 4n),
    +a: Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, Y.powered(B.Design{B.Layout{w, h, ts}, ins, outs, gr})))) -> Yes(J.all_on(plan, K.lights(B.site(B.Design{B.Layout{w, h, ts}, ins, outs, gr})))):
  +d = {B.Design{B.Layout{w, h, ts}, ins, outs, gr} : B.Design}
  +on = {K.lights(B.site(d)) : +List<Bool>}
  J.all_lit(plan, ts, on, lx, ly, b, A.le_trans(J.ovens(plan), 4n, J.lamps(ts, on), o4, A.le_trans(4n, Y.powered(d), J.lamps(ts, on), four_or(q, n, Y.powered(d), four, a, A.le_or_gt(Y.powered(d), 3n)), site_lamps(w, h, ts, ins, outs, gr))))

# ---- The links ----

# With the dark links led astray at most three smelters are of use: ms marks what can come where.
def few(+x: B.Live, +ms: +List<H.Mark>) -> Bool:
  F.calm_live(x) && (H.certifies(F.e_Live(x), ms) && Nat.is_le(H.makers_in(F.e_Live(x), ms), 3n))

# The start of a print, with the turns of its blocks read off as bits.
def started(+e: B.Design, +on: +List<Bool>) -> B.Live:
  B.Live{K.wired(B.site(e), on, W.luck()), SK.begin(B.site(e), SK.site_bits(B.site(e)), W.luck())}

def started_is(+e: B.Design, +on: +List<Bool>) -> {started(e, on) == K.fresh(e, on, W.luck()) : B.Live}:
  Equal.cong(B.State, B.Live, z => B.Live{K.wired(B.site(e), on, W.luck()), z}, SK.begin(B.site(e), SK.site_bits(B.site(e)), W.luck()), B.start(B.site(e), W.luck(), False{}),
    Equal.sym(B.State, B.start(B.site(e), W.luck(), False{}), SK.begin(B.site(e), SK.site_bits(B.site(e)), W.luck()), SK.begin_is(B.site(e), W.luck())))

def dim(+plan: +List<W.Slot>, +e: B.Design, +on: +List<Bool>, +ms: +List<H.Mark>, +ks: +List<Bool>) -> Bool:
  J.full(ks) || few(started(e, J.dusk(plan, on, ks)), ms)

def app(ks: +List<Bool>, +js: +List<Bool>) -> +List<Bool>:
  match ks:
    case Nil{}:
      js
    case Con{k, r}:
      k <> app(r, js)

def app_one(ks: +List<Bool>, +k: Bool, +js: +List<Bool>) -> {app(app(ks, k <> Nil{}), js) == app(ks, k <> js) : +List<Bool>}:
  match ks:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      Equal.cong(+List<Bool>, +List<Bool>, z => i <> z, app(app(r, k <> Nil{}), js), app(r, k <> js), app_one(r, k, js))

def app_none(ks: +List<Bool>) -> {app(ks, Nil{}) == ks : +List<Bool>}:
  match ks:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      Equal.cong(+List<Bool>, +List<Bool>, z => i <> z, app(r, Nil{}), r, app_none(r))

# The marks for each choice of the links that have power: the first link lit, then dark.
type Marks is Data:
  Leaf{ms: +List<H.Mark>}
  Fork{lit: Marks, dark: Marks}

# For every choice of m more links with power.
def each(m: Nat, tr: Marks, +ks: +List<Bool>, +plan: +List<W.Slot>, +e: B.Design, +on: +List<Bool>) -> Bool:
  match m tr:
    case 0n Leaf{ms}:
      dim(plan, e, on, ms, ks)
    case 1n++p Fork{a, b}:
      each(p, a, app(ks, True{} <> Nil{}), plan, e, on) && each(p, b, app(ks, False{} <> Nil{}), plan, e, on)
    case _ _:
      False{}

# Marks for this choice.
def Dim(+plan: +List<W.Slot>, +e: B.Design, +on: +List<Bool>, +ks: +List<Bool>) -> Type:
  &ms: +List<H.Mark> -> Yes(dim(plan, e, on, ms, ks))

def each_has(js: +List<Bool>, tr: Marks, +ks: +List<Bool>, +plan: +List<W.Slot>, +e: B.Design, +on: +List<Bool>, +h: Yes(each(J.size(js), tr, ks, plan, e, on))) -> Dim(plan, e, on, app(ks, js)):
  match js tr:
    case Nil{} Leaf{+ms}:
      %Equal.sym(+List<Bool>, app(ks, Nil{}), ks, app_none(ks)) : Dim(plan, e, on, _)
      (ms, h)
    case Con{True{}, +r} Fork{+a, +b}:
      %app_one(ks, True{}, r) : Dim(plan, e, on, _)
      each_has(r, a, app(ks, True{} <> Nil{}), plan, e, on, M.left(each(J.size(r), a, app(ks, True{} <> Nil{}), plan, e, on), each(J.size(r), b, app(ks, False{} <> Nil{}), plan, e, on), h))
    case Con{False{}, +r} Fork{+a, +b}:
      %app_one(ks, False{}, r) : Dim(plan, e, on, _)
      each_has(r, b, app(ks, False{} <> Nil{}), plan, e, on, M.right(each(J.size(r), a, app(ks, True{} <> Nil{}), plan, e, on), each(J.size(r), b, app(ks, False{} <> Nil{}), plan, e, on), h))
    case Nil{} Fork{a, b}:
      Empty.absurd(Dim(plan, e, on, app(ks, Nil{})), M.clash(h))
    case Con{True{}, r} Leaf{ms}:
      Empty.absurd(Dim(plan, e, on, app(ks, True{} <> r)), M.clash(h))
    case Con{False{}, r} Leaf{ms}:
      Empty.absurd(Dim(plan, e, on, app(ks, False{} <> r)), M.clash(h))

# What is shown of each design: with any of its links dark at most three smelters are of use.
def Dims(+tr: Marks, +plan: +List<W.Slot>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> Type:
  @+w:Nat -> @+h:Nat -> @+ts:+List<B.Tile> -> @+on:+List<Bool> -> Yes(each(J.links(plan), tr, Nil{}, plan, W.copy(plan, ins, outs, w, h, ts), J.opened(plan, on)))

def astray(+num: Nat, +den: Nat, +x: B.Live, +c: Yes(F.calm_live(x)), k: C.sustained(~B.Live, ~B.step, ~B.silicon, num, den, x)) -> C.sustained(~B.Live, ~B.step, ~B.silicon, num, den, F.e_Live(x)):
  (+a, all) = k
  (a, +t => (%Equal.sym(Nat, C.made(~B.Live, ~B.step, ~B.silicon, t, F.e_Live(x)), C.made(~B.Live, ~B.step, ~B.silicon, t, x), F.same_made(t, x, c)) : I.covers(Nat.mul(num, t), Nat.add(Nat.mul(den, _), a))
    all(t)))

def few_ends(+q: Rate.Request, +n: Nat, +four: Last.Needs_four(q, n), +x: B.Live, +ms: +List<H.Mark>, +f: Yes(few(x, ms)), k: Keeps(q, n, x)) -> Empty:
  +r = {Rate.per_tick(T.wanted_of(q)) : Rate.Rate}
  +y = {F.e_Live(x) : B.Live}
  +c = {M.left(F.calm_live(x), H.certifies(y, ms) && Nat.is_le(H.makers_in(y, ms), 3n), f) : Yes(F.calm_live(x))}
  +g = {M.right(F.calm_live(x), H.certifies(y, ms) && Nat.is_le(H.makers_in(y, ms), 3n), f) : Yes(H.certifies(y, ms) && Nat.is_le(H.makers_in(y, ms), 3n))}
  Last.not_both(H.ample(r, n, 3n), Last.more_ample(r, n, H.makers_in(y, ms), 3n, M.right(H.certifies(y, ms), Nat.is_le(H.makers_in(y, ms), 3n), g),
    H.delivers_ample(y, ms, r, n, M.left(H.certifies(y, ms), Nat.is_le(H.makers_in(y, ms), 3n), g), astray(Rate.num(r), Nat.mul(Rate.den(r), n), x, c, k))), four)

def links_on(+q: Rate.Request, +n: Nat, +four: Last.Needs_four(q, n), a: Bool, +x: B.Live, +ms: +List<H.Mark>, +h: Yes(a || few(x, ms)), k: Keeps(q, n, x)) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), few_ends(q, n, four, x, ms, h, k))

def links_by(+q: Rate.Request, +n: Nat, +four: Last.Needs_four(q, n), +plan: +List<W.Slot>, +e: B.Design, +on: +List<Bool>, +f: Yes(J.fit(plan, on)), +s: Yes(J.all_on(plan, on)), d: Dim(plan, e, on, J.bits(plan, on)), k: Keeps(q, n, K.fresh(e, on, W.luck()))) -> Yes(J.full(J.bits(plan, on))):
  (+ms, g) = d
  +ks = {J.bits(plan, on) : +List<Bool>}
  links_on(q, n, four, J.full(ks), K.fresh(e, on, W.luck()), ms, {%started_is(e, on) : Yes(J.full(ks) || few(_, ms))
    {%J.dusk_same(plan, on, f, s) : Yes(J.full(ks) || few(started(e, _), ms))
      g : Yes(J.full(ks) || few(started(e, on), ms))} : Yes(J.full(ks) || few(K.fresh(e, on, W.luck()), ms))}, k)

def links_all(+q: Rate.Request, +n: Nat, +four: Last.Needs_four(q, n), +tr: Marks, +plan: +List<W.Slot>, +e: B.Design, +on: +List<Bool>, +f: Yes(J.fit(plan, on)), +s: Yes(J.all_on(plan, on)), +d: Yes(each(J.links(plan), tr, Nil{}, plan, e, on)), k: Keeps(q, n, K.fresh(e, on, W.luck()))) -> Yes(J.full(J.bits(plan, on))):
  +ks = {J.bits(plan, on) : +List<Bool>}
  links_by(q, n, four, plan, e, on, f, s, each_has(ks, tr, Nil{}, plan, e, on, (%Equal.sym(Nat, J.size(ks), J.links(plan), J.size_bits(plan, on, f)) : Yes(each(_, tr, Nil{}, plan, e, on))
    d)), k)

# ---- Together ----

def split_on(+q: Rate.Request, +n: Nat, +four: Last.Needs_four(q, n), +plan: +List<W.Slot>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +d: B.Design,
    +o4: T.Le(J.ovens(plan), 4n), +b: Yes(V.built_to(plan, ts, lx, ly)), +tr: Marks, dims: Dims(tr, plan, ins, outs), +fd: {Last.filled(d) == V.stood(w, h, ts, ins, outs, lx, ly, gr) : B.Design},
    +be: {B.init(B.Job{Last.filled(d), M.Nominal{}, W.luck()}) == K.fresh(W.copy(plan, ins, outs, w, h, ts), K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr))), W.luck()) : B.Live},
    clean: Y.CleanInlets(Y.inlets_in(Last.filled(d))), k: Keeps(q, n, B.init(B.Job{Last.filled(d), M.Nominal{}, W.luck()})), a: Bool, +ea: {J.all_on(plan, K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr)))) == a : Bool}) ->
    Yes(V.bright(plan, K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr))))):
  match a:
    case True{}:
      +mi = {BP.move_ins(ins, lx, ly) : +List<P.Inlet>}
      +mt = {BP.move_outs(outs, lx, ly) : +List<P.Outlet>}
      +e = {W.copy(plan, ins, outs, w, h, ts) : B.Design}
      +on = {K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr))) : +List<Bool>}
      +f = {lit_ends(w, h, ts, mi, mt, gr, plan, lx, ly, b) : Yes(J.fit(plan, on))}
      J.bright_all(plan, on, f, ea, links_all(q, n, four, tr, plan, e, on, f, ea, {%J.opened_same(plan, on, f) : Yes(each(J.links(plan), tr, Nil{}, plan, e, _))
          dims(w, h, ts, on) : Yes(each(J.links(plan), tr, Nil{}, plan, e, on))}, (%be : Keeps(q, n, _)
        k)))
    case False{}:
      +mi = {BP.move_ins(ins, lx, ly) : +List<P.Inlet>}
      +mt = {BP.move_outs(outs, lx, ly) : +List<P.Outlet>}
      +on = {K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr))) : +List<Bool>}
      Empty.absurd(Yes(V.bright(plan, on)), Last.not_both(J.all_on(plan, on), smelters_on(q, n, four, plan, w, h, ts, mi, mt, lx, ly, gr, b, o4, (%fd : Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, Y.powered(_)))
        powers(Rate.per_tick(T.wanted_of(q)), n, Last.filled(d), W.luck(), clean, k))), ea))

def work_on(+q: Rate.Request, +n: Nat, +d: B.Design, -Z: Type, go: Y.CleanInlets(Y.inlets_in(Last.filled(d))) -> Keeps(q, n, B.init(B.Job{Last.filled(d), M.Nominal{}, W.luck()})) -> Z, o: L.works(q, d, n)) -> Z:
  (+legal, more) = o
  go(ports_good(M.split(q, Nat.sub(n, 1n)), d, legal), keeps(q, d, n, W.luck(), (legal, more)))

# A print that stands to the plan and works has the power it needs.
law works_bright:
  for +q: Rate.Request
  for +n: Nat
  for +plan: +List<W.Slot>
  for +ins: +List<P.Inlet>
  for +outs: +List<P.Outlet>
  for +w: Nat
  for +h: Nat
  for +ts: +List<B.Tile>
  for +vs: +List<P.Inlet>
  for +lx: Nat
  for +ly: Nat
  for +gr: +List<Game.Link>
  for +e: Game.Link
  for +eto: Maybe<&2, Game.Link>
  for +four: Last.Needs_four(q, n)
  for calm: W.Calm(plan, ins, outs)
  for full: V.Full(plan, ins)
  for +tr: Marks
  for dims: Dims(tr, plan, ins, outs)
  for +ok: Yes(V.can(plan))
  for +o4: T.Le(J.ovens(plan), 4n)
  for +b: Yes(V.built_to(plan, ts, lx, ly))
  for +k: V.Linked(plan, ts, lx, ly, e, eto)
  for o: L.works(q, V.stood(w, h, ts, W.own(ins, vs), outs, lx, ly, gr), n)
  Yes(V.bright(plan, K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr)))))

def bright_go(+q: Rate.Request, +n: Nat, +plan: +List<W.Slot>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +vs: +List<P.Inlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>,
    +four: Last.Needs_four(q, n), +c: Yes(S.calm(W.copy(plan, ins, outs, w, h, ts))), +fi: {L.refit(W.own(ins, vs), Last.tops(W.own(ins, vs), W.clean(plan, ts))) == ins : +List<P.Inlet>}, +tr: Marks, dims: Dims(tr, plan, ins, outs),
    +ok: Yes(V.can(plan)), +o4: T.Le(J.ovens(plan), 4n), +b: Yes(V.built_to(plan, ts, lx, ly)), +a: Yes(V.safe(V.starts(plan, lx, ly), e, eto)), +r: Yes(R.roles(V.starts(plan, lx, ly), e, eto, ts, V.tos(plan, lx, ly))),
    o: L.works(q, V.stood(w, h, ts, W.own(ins, vs), outs, lx, ly, gr), n)) -> Yes(V.bright(plan, K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr))))):
  +d = {V.stood(w, h, ts, W.own(ins, vs), outs, lx, ly, gr) : B.Design}
  +ps = {V.tos(plan, lx, ly) : +List<Maybe<&2, Game.Link>>}
  +us = {W.clean(plan, ts) : +List<B.Tile>}
  +cs = {Equal.trans(+List<B.Tile>, Z.cuts(ts), Z.cuts(R.relinks(ts, ps)), Z.cuts(BP.move_tiles(us, lx, ly)), R.cuts_relink(ts, ps),
    Equal.cong(+List<B.Tile>, +List<B.Tile>, z => Z.cuts(z), R.relinks(ts, ps), BP.move_tiles(us, lx, ly), V.copy_same(plan, ts, lx, ly, b))) : {Z.cuts(ts) == Z.cuts(BP.move_tiles(us, lx, ly)) : +List<B.Tile>}}
  +fd = {U.filled_is(w, h, lx, ly, ts, us, W.own(ins, vs), ins, outs, gr, cs, fi) : {Last.filled(d) == V.stood(w, h, ts, ins, outs, lx, ly, gr) : B.Design}}
  work_on(q, n, d, Yes(V.bright(plan, K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr))))), cl => k => split_on(q, n, four, plan, ins, outs, w, h, ts, lx, ly, gr, d, o4, b, tr, dims, fd,
    begins(plan, ins, outs, w, h, ts, vs, lx, ly, gr, e, eto, c, fi, ok, b, a, r), cl, k, J.all_on(plan, K.lights(B.site(V.stood(w, h, ts, ins, outs, lx, ly, gr)))), {==}), o)

def works_bright(q, n, plan, ins, outs, w, h, ts, vs, lx, ly, gr, e, eto, four, calm, full, tr, dims, ok, o4, b, k, o):
  (+a, +r) = k
  bright_go(q, n, plan, ins, outs, w, h, ts, vs, lx, ly, gr, e, eto, four, calm(w, h, ts), full(ts, vs), tr, dims, ok, o4, b, a, r, o)
