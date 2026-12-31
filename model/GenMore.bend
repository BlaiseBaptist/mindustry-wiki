import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBare.bend as Ba
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLit.bend as Li
import ./GenRelink.bend as Re
import ./GenWired.bend as W
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# `more_links`: a print works, and its file's links bring power to every block that
# needs it. Then it works with any further links between its blocks too, whatever
# nodes it has, if adds holds: all links of the file are still there, and each node
# that the grid is linked to and that had a free slot has one still.
#
# us are the blocks as in the file, vs the same with other lists of links on the
# nodes: bares equal.

def Alike(+us: +List<G.Tile>, +vs: +List<G.Tile>) -> Data:
  {Ba.bares(us) == Ba.bares(vs) : +List<G.Tile>}

def shifted(+us: +List<G.Tile>, +vs: +List<G.Tile>, +e: Alike(us, vs)) -> Alike(G.shift(us), G.shift(vs)):
  %Ba.shift_bare(us) : {_ == Ba.bares(G.shift(vs)) : +List<G.Tile>}
  %Ba.shift_bare(vs) : {G.shift(Ba.bares(us)) == _ : +List<G.Tile>}
  Equal.cong(+List<G.Tile>, +List<G.Tile>, z => G.shift(z), Ba.bares(us), Ba.bares(vs), e)

# What stays the same if the lists of links go is the same for both.
def both_ways(-A: Type, -f: +List<G.Tile> -> A, +us: +List<G.Tile>, +vs: +List<G.Tile>, x: {f(Ba.bares(us)) == f(us) : A}, y: {f(Ba.bares(vs)) == f(vs) : A}, e: Alike(us, vs)) -> {f(us) == f(vs) : A}:
  %x : {_ == f(vs) : A}
  %y : {f(Ba.bares(us)) == _ : A}
  Equal.cong(+List<G.Tile>, A, z => f(z), Ba.bares(us), Ba.bares(vs), e)

# ---- Who has power ----

def needs_bare(t: G.Tile) -> {Li.needs(Ba.bare(t)) == Li.needs(t) : Bool}:
  match t:
    case G.Tile{G.Factory{k}, x, y, rot, item, to, links}:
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
    case G.Tile{G.Phase{}, x, y, rot, item, to, links}:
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

def lit_bare(ts: +List<G.Tile>, on: +List<Bool>) -> {Li.all_lit(Ba.bares(ts), on) == Li.all_lit(ts, on) : Bool}:
  match ts on:
    case Nil{} _:
      {==}
    case Con{+t, +r} Nil{}:
      %lit_bare(r, Nil{}) : {Li.all_lit(Ba.bares(t <> r), Nil{}) == Bool.and(Li.imp(Li.needs(t), False{}), _) : Bool}
      %needs_bare(t) : {Li.all_lit(Ba.bares(t <> r), Nil{}) == Bool.and(Li.imp(_, False{}), Li.all_lit(Ba.bares(r), Nil{})) : Bool}
      {==}
    case Con{+t, +r} Con{+o, +os}:
      %lit_bare(r, os) : {Li.all_lit(Ba.bares(t <> r), o <> os) == Bool.and(Li.imp(Li.needs(t), o), _) : Bool}
      %needs_bare(t) : {Li.all_lit(Ba.bares(t <> r), o <> os) == Bool.and(Li.imp(_, o), Li.all_lit(Ba.bares(r), os)) : Bool}
      {==}

def with_bare(+ts: +List<G.Tile>, +gs: +List<Game.Link>, +rs: +List<B.Row>) -> {W.lit_with(Ba.bares(ts), gs, rs) == W.lit_with(ts, gs, rs) : Bool}:
  +bs = Ba.bares(ts)
  +was = W.lit_with(bs, gs, rs)
  %Ba.grid_nodes_bare(gs, ts) : {was == Li.all_lit(ts, G.spread(G.members(ts), ts, rs, G.lit_first(ts, 0n, _, Nil{}, rs))) : Bool}
  +ns = G.grid_nodes(gs, bs)
  %Ba.lit_first_bare(ts, 0n, ns, Nil{}, rs) : {was == Li.all_lit(ts, G.spread(G.members(ts), ts, rs, _)) : Bool}
  +on = G.lit_first(bs, 0n, ns, Nil{}, rs)
  %Ba.members_bare(ts) : {was == Li.all_lit(ts, G.spread(_, ts, rs, on)) : Bool}
  %Ba.spread_bare(G.members(bs), ts, rs, on) : {was == Li.all_lit(ts, _) : Bool}
  lit_bare(ts, G.spread(G.members(bs), bs, rs, on))

# ts: the print's blocks. rs: the file's links, rs2: those in the end.
def keeps_slots(+ts: +List<G.Tile>, +gs: +List<Game.Link>, +rs: +List<B.Row>, +rs2: +List<B.Row>) -> Bool:
  +ns = G.grid_nodes(gs, ts)
  Li.fewer(G.lit_first(ts, 0n, ns, Nil{}, rs), G.lit_first(ts, 0n, ns, Nil{}, rs2))

def still_lit(+ts: +List<G.Tile>, +gs: +List<Game.Link>, +rs: +List<B.Row>, +rs2: +List<B.Row>, +h: M.Yes(W.lit_with(ts, gs, rs)), +r: M.Yes(Li.rows_in(rs, rs2)), +s: M.Yes(keeps_slots(ts, gs, rs, rs2))) ->
    M.Yes(W.lit_with(ts, gs, rs2)):
  +ns = G.grid_nodes(gs, ts)
  +n = G.members(ts)
  +a = G.lit_first(ts, 0n, ns, Nil{}, rs)
  +b = G.lit_first(ts, 0n, ns, Nil{}, rs2)
  %W.app_nil(ts) : M.Yes(Li.all_lit(ts, G.spread(n, _, rs2, b)))
  Li.lit_more(n, n, ts, Nil{}, rs, rs2, a, b, A.le_refl(n), W.first_fits(ts, 0n, ns, Nil{}, rs), s, r, h)

# The links of vs are those of us and more.
def adds_at(+ts: +List<G.Tile>, +vs: +List<G.Tile>, +gs: +List<Game.Link>) -> Bool:
  W.lands(vs, vs) && (Li.rows_in(W.links_of(ts), W.links_of(vs)) && keeps_slots(ts, gs, W.links_of(ts), W.links_of(vs)))

def adds(+us: +List<G.Tile>, +vs: +List<G.Tile>, +gs: +List<Game.Link>) -> Bool:
  adds_at(G.shift(us), G.shift(vs), gs)

def more_power(+ts: +List<G.Tile>, +vs: +List<G.Tile>, +gs: +List<Game.Link>, +e: Alike(ts, vs), +h: M.Yes(Re.powered_at(ts, gs)), +a: M.Yes(adds_at(ts, vs, gs))) -> M.Yes(Re.powered_at(vs, gs)):
  +rs = W.links_of(ts)
  +rs2 = W.links_of(vs)
  +x = W.lands(vs, vs)
  +y = Li.rows_in(rs, rs2)
  +z = keeps_slots(ts, gs, rs, rs2)
  +c = M.right(x, y && z, a)
  +f = {still_lit(ts, gs, rs, rs2, M.right(W.lands(ts, ts), W.lit_with(ts, gs, rs), h), M.left(y, z, c), M.right(y, z, c)) : M.Yes(W.lit_with(ts, gs, rs2))}
  Li.both(x, W.lit_with(vs, gs, rs2), M.left(x, y && z, a),
    (%with_bare(vs, gs, rs2) : M.Yes(_)
     %e : M.Yes(W.lit_with(_, gs, rs2))
     %Equal.sym(Bool, W.lit_with(Ba.bares(ts), gs, rs2), W.lit_with(ts, gs, rs2), with_bare(ts, gs, rs2)) : M.Yes(_)
     f))

# ---- Everything else ----

def placed_at(+us: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>) -> Bool:
  G.all_modelled(us) && G.apart(Re.all_of(G.shift(us), ins, outs))

def all_alike(+us: +List<G.Tile>, +vs: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +e: Alike(us, vs)) ->
    Alike(Re.all_of(G.shift(us), ins, outs), Re.all_of(G.shift(vs), ins, outs)):
  +ts = G.shift(us)
  +ws = G.shift(vs)
  %Re.all_bare(ts, ins, outs) : {_ == Ba.bares(Re.all_of(ws, ins, outs)) : +List<G.Tile>}
  %Re.all_bare(ws, ins, outs) : {Ba.bares(Re.all_of(Ba.bares(ts), ins, outs)) == _ : +List<G.Tile>}
  Equal.cong(+List<G.Tile>, +List<G.Tile>, z => Ba.bares(Re.all_of(z, ins, outs)), Ba.bares(ts), Ba.bares(ws), shifted(us, vs, e))

def placed_alike(+us: +List<G.Tile>, +vs: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +e: Alike(us, vs)) -> {placed_at(us, ins, outs) == placed_at(vs, ins, outs) : Bool}:
  +y = G.apart(Re.all_of(G.shift(vs), ins, outs))
  %both_ways(Bool, z => G.all_modelled(z), us, vs, Ba.all_modelled_bare(us), Ba.all_modelled_bare(vs), e) : {placed_at(us, ins, outs) == _ && y : Bool}
  %both_ways(Bool, z => G.apart(z), Re.all_of(G.shift(us), ins, outs), Re.all_of(G.shift(vs), ins, outs), Ba.apart_bare(Re.all_of(G.shift(us), ins, outs)), Ba.apart_bare(Re.all_of(G.shift(vs), ins, outs)), all_alike(us, vs, ins, outs, e)) :
    {placed_at(us, ins, outs) == G.all_modelled(us) && _ : Bool}
  {==}

def ports_at(+us: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +r: G.Recipe) -> Bool:
  +b = L.bounds(us)
  B.box_ok(b) && (Nat.is_lt(0n, L.makers(us)) && (B.some_outlet(outs) &&
    (L.inlets_ok(ins, r, us, b) && (L.outlets_ok(outs, us, b) &&
    ((B.some_link(gs) || Bool.not(L.needs_power(us))) && (P.distinct(gs) && L.all_nodes(gs, us)))))))

def ports_bare(+us: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +r: G.Recipe) -> {ports_at(Ba.bares(us), ins, outs, gs, r) == ports_at(us, ins, outs, gs, r) : Bool}:
  +bs = Ba.bares(us)
  +was = ports_at(bs, ins, outs, gs, r)
  %Ba.law_bounds_bare(us) : {was == B.box_ok(_) && (Nat.is_lt(0n, L.makers(us)) && (B.some_outlet(outs) &&
    (L.inlets_ok(ins, r, us, _) && (L.outlets_ok(outs, us, _) && ((B.some_link(gs) || Bool.not(L.needs_power(us))) && (P.distinct(gs) && L.all_nodes(gs, us))))))) : Bool}
  +b = L.bounds(bs)
  %Ba.law_makers_bare(us) : {was == B.box_ok(b) && (Nat.is_lt(0n, _) && (B.some_outlet(outs) &&
    (L.inlets_ok(ins, r, us, b) && (L.outlets_ok(outs, us, b) && ((B.some_link(gs) || Bool.not(L.needs_power(us))) && (P.distinct(gs) && L.all_nodes(gs, us))))))) : Bool}
  %Ba.law_inlets_ok_bare(ins, r, us, b) : {was == B.box_ok(b) && (Nat.is_lt(0n, L.makers(bs)) && (B.some_outlet(outs) &&
    (_ && (L.outlets_ok(outs, us, b) && ((B.some_link(gs) || Bool.not(L.needs_power(us))) && (P.distinct(gs) && L.all_nodes(gs, us))))))) : Bool}
  %Ba.law_outlets_ok_bare(outs, us, b) : {was == B.box_ok(b) && (Nat.is_lt(0n, L.makers(bs)) && (B.some_outlet(outs) &&
    (L.inlets_ok(ins, r, bs, b) && (_ && ((B.some_link(gs) || Bool.not(L.needs_power(us))) && (P.distinct(gs) && L.all_nodes(gs, us))))))) : Bool}
  %Ba.law_needs_power_bare(us) : {was == B.box_ok(b) && (Nat.is_lt(0n, L.makers(bs)) && (B.some_outlet(outs) &&
    (L.inlets_ok(ins, r, bs, b) && (L.outlets_ok(outs, bs, b) && ((B.some_link(gs) || Bool.not(_)) && (P.distinct(gs) && L.all_nodes(gs, us))))))) : Bool}
  %Ba.law_all_nodes_bare(gs, us) : {was == B.box_ok(b) && (Nat.is_lt(0n, L.makers(bs)) && (B.some_outlet(outs) &&
    (L.inlets_ok(ins, r, bs, b) && (L.outlets_ok(outs, bs, b) && ((B.some_link(gs) || Bool.not(L.needs_power(bs))) && (P.distinct(gs) && _)))))) : Bool}
  {==}

def legal_alike(+q: L.Request, +w: Nat, +h: Nat, +us: +List<G.Tile>, +vs: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +e: Alike(us, vs)) ->
    {L.legal(Re.mk(w, h, us, ins, outs, gs), q) == L.legal(Re.mk(w, h, vs, ins, outs, gs), q) : Bool}:
  +r = L.recipe_of(q)
  +end = L.supplied_ok(G.kinds_of(r), 0n, ins, q)
  +was = L.legal(Re.mk(w, h, us, ins, outs, gs), q)
  %both_ways(Bool, z => L.all_known(z, r), us, vs, Ba.law_all_known_bare(us, r), Ba.law_all_known_bare(vs, r), e) : {was == (_ && placed_at(vs, ins, outs)) && (ports_at(vs, ins, outs, gs, r) && end) : Bool}
  %placed_alike(us, vs, ins, outs, e) : {was == (L.all_known(us, r) && _) && (ports_at(vs, ins, outs, gs, r) && end) : Bool}
  %both_ways(Bool, z => ports_at(z, ins, outs, gs, r), us, vs, ports_bare(us, ins, outs, gs, r), ports_bare(vs, ins, outs, gs, r), e) :
    {was == (L.all_known(us, r) && placed_at(us, ins, outs)) && (_ && end) : Bool}
  {==}

def offers_alike(+us: +List<G.Tile>, +vs: +List<G.Tile>, +ins: +List<G.Inlet>, +rs: +List<Rate.Rate>, +q: L.Request, +e: Alike(us, vs)) ->
    {L.offer(ins, rs, Nil{}, us, q) == L.offer(ins, rs, Nil{}, vs, q) : Bool}:
  both_ways(Bool, z => L.offer(ins, rs, Nil{}, z, q), us, vs, Ba.law_offer_bare(ins, rs, Nil{}, us, q), Ba.law_offer_bare(ins, rs, Nil{}, vs, q), e)

def feeds_of(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>) -> +List<G.Feed>:
  Re.feeds_at(G.tlen(ts), Re.leads_at(ts, ins), G.drains(outs, ts))

def feeds_bare(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>) -> {feeds_of(Ba.bares(ts), ins, outs) == feeds_of(ts, ins, outs) : +List<G.Feed>}:
  +bs = Ba.bares(ts)
  +was = feeds_of(bs, ins, outs)
  %Ba.tlen_bare(ts) : {was == Re.feeds_at(_, Re.leads_at(ts, ins), G.drains(outs, ts)) : +List<G.Feed>}
  %Re.leads_same(ts, ins) : {was == Re.feeds_at(G.tlen(bs), _, G.drains(outs, ts)) : +List<G.Feed>}
  %Ba.drains_bare(outs, ts) : {was == Re.feeds_at(G.tlen(bs), Re.leads_at(bs, ins), _) : +List<G.Feed>}
  {==}

def asked_alike(+w: Nat, +h: Nat, +us: +List<G.Tile>, +vs: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +e: Alike(us, vs)) ->
    {L.asked(Re.mk(w, h, us, ins, outs, gs)) == L.asked(Re.mk(w, h, vs, ins, outs, gs)) : +List<Rate.Rate>}:
  Equal.cong(+List<G.Feed>, +List<Rate.Rate>, z => L.feed_rates(z), feeds_of(G.shift(us), ins, outs), feeds_of(G.shift(vs), ins, outs),
    both_ways(+List<G.Feed>, z => feeds_of(z, ins, outs), G.shift(us), G.shift(vs), feeds_bare(G.shift(us), ins, outs), feeds_bare(G.shift(vs), ins, outs), shifted(us, vs, e)))

def start_alike(+r: G.Recipe, +w: Nat, +h: Nat, +us: +List<G.Tile>, +vs: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +t: M.Timing, +l: B.Luck, +on: +List<Bool>, +e: Alike(us, vs)) ->
    {Re.init_on(G.Job{r, Re.mk(w, h, us, ins, outs, gs), t, l}, on) == Re.init_on(G.Job{r, Re.mk(w, h, vs, ins, outs, gs), t, l}, on) : G.Live}:
  +was = Re.init_on(G.Job{r, Re.mk(w, h, us, ins, outs, gs), t, l}, on)
  %both_ways(Bool, z => G.all_modelled(z), us, vs, Ba.all_modelled_bare(us), Ba.all_modelled_bare(vs), e) : {was == Re.live_of(r, G.shift(vs), ins, outs, t, on, l, _) : G.Live}
  +k = G.all_modelled(us)
  both_ways(G.Live, z => Re.live_of(r, z, ins, outs, t, on, l, k), G.shift(us), G.shift(vs), Re.of_bare(r, G.shift(us), ins, outs, t, on, l, k), Re.of_bare(r, G.shift(vs), ins, outs, t, on, l, k), shifted(us, vs, e))

def all_lit_alike(+us: +List<G.Tile>, +vs: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +on: +List<Bool>, +e: Alike(us, vs)) ->
    {Li.all_lit(Re.all_of(G.shift(us), ins, outs), on) == Li.all_lit(Re.all_of(G.shift(vs), ins, outs), on) : Bool}:
  both_ways(Bool, z => Li.all_lit(z, on), Re.all_of(G.shift(us), ins, outs), Re.all_of(G.shift(vs), ins, outs), lit_bare(Re.all_of(G.shift(us), ins, outs), on), lit_bare(Re.all_of(G.shift(vs), ins, outs), on), all_alike(us, vs, ins, outs, e))

# ---- The laws ----

# If it doesn't matter how the power gets there, the lists of links don't matter.
law relisted:
  for +q: L.Request
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for +us: +List<G.Tile>
  for +vs: +List<G.Tile>
  for +ins: +List<G.Inlet>
  for +outs: +List<P.Outlet>
  for +gs: +List<Game.Link>
  for +e: Alike(us, vs)
  for k: Re.works_lit(q, Re.mk(w, h, us, ins, outs, gs), n)
  Re.works_lit(q, Re.mk(w, h, vs, ins, outs, gs), n)

def relisted(q, n, w, h, us, vs, ins, outs, gs, e, k):
  (legal, keeps) = k
  +r = L.recipe_of(q)
  +want = L.wanted_of(q)
  +qs = L.split(q, Nat.sub(n, 1n))
  ((%legal_alike(qs, w, h, us, vs, ins, outs, gs, e) : M.Yes(_); legal),
   +rs => +bs => o => o2 => s => +l => +on => a =>
    (%start_alike(r, w, h, us, vs, L.refit(ins, rs), outs, gs, M.Nominal{}, l, on, e) :
       L.Steady(r, want, n, L.asked(Re.mk(w, h, vs, L.refit(ins, bs), outs, gs)), _, Re.init_on(G.Job{r, Re.mk(w, h, vs, L.refit(ins, rs), outs, gs), M.Float{}, l}, on))
     %start_alike(r, w, h, us, vs, L.refit(ins, rs), outs, gs, M.Float{}, l, on, e) :
       L.Steady(r, want, n, L.asked(Re.mk(w, h, vs, L.refit(ins, bs), outs, gs)), Re.init_on(G.Job{r, Re.mk(w, h, us, L.refit(ins, rs), outs, gs), M.Nominal{}, l}, on), _)
     %asked_alike(w, h, us, vs, L.refit(ins, bs), outs, gs, e) :
       L.Steady(r, want, n, _, Re.init_on(G.Job{r, Re.mk(w, h, us, L.refit(ins, rs), outs, gs), M.Nominal{}, l}, on), Re.init_on(G.Job{r, Re.mk(w, h, us, L.refit(ins, rs), outs, gs), M.Float{}, l}, on))
     keeps(rs, bs, (%Equal.sym(Bool, L.offer(ins, rs, Nil{}, us, qs), L.offer(ins, rs, Nil{}, vs, qs), offers_alike(us, vs, ins, rs, qs, e)) : M.Yes(_); o),
       (%Equal.sym(Bool, L.offer(ins, bs, Nil{}, us, qs), L.offer(ins, bs, Nil{}, vs, qs), offers_alike(us, vs, ins, bs, qs, e)) : M.Yes(_); o2), s, l, on,
       (%Equal.sym(Bool, Li.all_lit(Re.all_of(G.shift(us), L.refit(ins, rs), outs), on), Li.all_lit(Re.all_of(G.shift(vs), L.refit(ins, rs), outs), on), all_lit_alike(us, vs, L.refit(ins, rs), outs, on, e)) : M.Yes(_); a))))

law more_links:
  for +q: L.Request
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for +us: +List<G.Tile>
  for +vs: +List<G.Tile>
  for +ins: +List<G.Inlet>
  for +outs: +List<P.Outlet>
  for +gs: +List<Game.Link>
  for +e: Alike(us, vs)
  for +p: M.Yes(Re.powered(Re.mk(w, h, us, ins, outs, gs)))
  for +a: M.Yes(adds(us, vs, gs))
  for k: L.works(q, Re.mk(w, h, us, ins, outs, gs), n)
  L.works(q, Re.mk(w, h, vs, ins, outs, gs), n)

def more_links(q, n, w, h, us, vs, ins, outs, gs, e, p, a, k):
  Re.from_lit(q, n, w, h, vs, ins, outs, gs, more_power(G.shift(us), G.shift(vs), gs, shifted(us, vs, e), p, a),
    relisted(q, n, w, h, us, vs, ins, outs, gs, e, Re.any_power(q, n, w, h, us, ins, outs, gs, p, k)))
