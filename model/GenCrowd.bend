import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLinks.bend as K
import ./GenLit.bend as Li
import ./GenPaste.bend as Pa
import ./GenRelink.bend as Re
import ./GenWired.bend as W
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A print among other blocks: neighbours that use power, nodes of other prints, and
# all the links between them and the print that the game or the player adds.
#
# - linked: a print works, and with the links rs0 every block of it that needs power
#   has it. Then it works among any other blocks ws and with any links that hold
#   those of rs0, if the grid's node had a slot for the grid's link.
# - pasted: so it works when it is pasted, if its file passes queue_ok, with other
#   blocks finished before and after it in any order.
#
# As in GenBlocks a network has power enough or it isn't one: GenShare says when two
# networks that are joined have enough.

# ---- The power of the print ----

def app_twice(xs: +List<G.Tile>, +ys: +List<G.Tile>, +zs: +List<G.Tile>) -> {Li.joined(Li.joined(xs, ys), zs) == Li.joined(xs, Li.joined(ys, zs)) : +List<G.Tile>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.cong(+List<G.Tile>, +List<G.Tile>, w => x <> w, Li.joined(Li.joined(r, ys), zs), Li.joined(r, Li.joined(ys, zs)), app_twice(r, ys, zs))

def fewer_then(a: +List<Bool>, b: +List<Bool>, c: +List<Bool>, +h: M.Yes(Li.fewer(a, b)), +k: M.Yes(Li.fewer(b, c))) -> M.Yes(Li.fewer(a, c)):
  match a b c:
    case Nil{} _ _:
      {==}
    case Con{x, r} Nil{} d:
      Empty.absurd(M.Yes(Li.fewer(x <> r, d)), M.clash(h))
    case Con{x, r} Con{y, s} Nil{}:
      Empty.absurd(M.Yes(Li.fewer(x <> r, Nil{})), M.clash(k))
    case Con{+x, +r} Con{+y, +s} Con{+z, +t}:
      Li.both(Li.imp(x, z), Li.fewer(r, t), Li.imp_then(x, y, z, M.left(Li.imp(x, y), Li.fewer(r, s), h), M.left(Li.imp(y, z), Li.fewer(s, t), k)),
        fewer_then(r, s, t, M.right(Li.imp(x, y), Li.fewer(r, s), h), M.right(Li.imp(y, z), Li.fewer(s, t), k)))

# What has power before any link counts: the nodes at gs that had a slot free for the
# grid, with the links rs0, and those that have their own. ar: what supplies the print.
def first_on(+ts: +List<G.Tile>, +gs: +List<Game.Link>, +ar: +List<G.Tile>, +own: +List<Nat>, +rs0: +List<B.Row>) -> +List<Bool>:
  G.lit_first(Li.joined(ts, ar), 0n, G.grid_nodes(gs, ts), own, W.and_more(rs0, ar))

def lit_among(+ts: +List<G.Tile>, +gs: +List<Game.Link>, +ar: +List<G.Tile>, +own: +List<Nat>, +rs0: +List<B.Row>, +ws: +List<G.Tile>, +rs: +List<B.Row>, +start: +List<Bool>, +n: Nat,
  +h: M.Yes(W.lit_with(ts, gs, rs0)), +o: M.Yes(W.owned(ar, G.tlen(ts), own)), +r: M.Yes(Li.rows_in(rs0, rs)), +l: M.Yes(Nat.is_le(G.members(ts), n)),
  +f: M.Yes(Li.fewer(first_on(ts, gs, ar, own, rs0), start)), +t: M.Yes(Li.fits(start, Li.joined(Li.joined(ts, ar), ws)))) ->
    M.Yes(Li.all_lit(Li.joined(ts, ar), G.spread(n, Li.joined(Li.joined(ts, ar), ws), rs, start))):
  +ns = G.grid_nodes(gs, ts)
  +a = G.lit_first(ts, 0n, ns, Nil{}, rs0)
  +b = first_on(ts, gs, ar, own, rs0)
  +all = Li.joined(Li.joined(ts, ar), ws)
  W.both_lit(ts, ar, 0n, ns, own, W.and_more(rs0, ar), G.spread(n, all, rs, start),
    (%Equal.sym(+List<G.Tile>, all, Li.joined(ts, Li.joined(ar, ws)), app_twice(ts, ar, ws)) : M.Yes(Li.all_lit(ts, G.spread(n, _, rs, start)))
     Li.lit_more(G.members(ts), n, ts, Li.joined(ar, ws), rs0, rs, a, start, l, W.first_fits(ts, 0n, ns, Nil{}, rs0), fewer_then(a, b, start, W.first_app(ts, 0n, ns, own, rs0, ar), f), r, h)),
    fewer_then(b, start, G.spread(n, all, rs, start), f, W.stays_on(all, n, rs, start, t)),
    (%Equal.sym(Nat, Nat.add(G.tlen(ts), 0n), G.tlen(ts), A.add_zero(G.tlen(ts))) : M.Yes(W.owned(ar, _, own)); o))

# ---- A design ----

def print_of(d: G.Design) -> +List<G.Tile>:
  match d:
    case G.Design{G.Layout{w, h, us}, ins, outs, gs}:
      G.shift(us)

# With the links rs0 between its blocks the print d has power, and the start is that.
def start_of(d: G.Design, +rs0: +List<B.Row>) -> +List<Bool>:
  match d:
    case G.Design{G.Layout{w, h, +us}, +ins, +outs, +gs}:
      +ts = G.shift(us)
      +ld = Re.leads_at(ts, ins)
      first_on(ts, gs, Re.around(ld, G.drains(outs, ts)), G.grid_of(ld), rs0)

def lit_by(d: G.Design, +rs0: +List<B.Row>) -> Bool:
  match d:
    case G.Design{G.Layout{w, h, us}, ins, outs, +gs}:
      W.lit_with(G.shift(us), gs, rs0)

# As GenLaw.works, for the print among any other blocks ws, with any links rs that
# hold rs0. start: what has power before links count, at least start_of.
def works_among(+q: L.Request, +d: G.Design, +n: Nat, +rs0: +List<B.Row>) -> Type:
  M.Yes(L.legal(d, L.split(q, Nat.sub(n, 1n)))) & (@rs:+List<Rate.Rate> -> @gs:+List<Rate.Rate> ->
    M.Yes(L.offers(d, rs, L.split(q, Nat.sub(n, 1n)))) -> M.Yes(L.offers(d, gs, L.split(q, Nat.sub(n, 1n)))) ->
    M.Yes(L.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))) -> @l:B.Luck ->
    @ws:+List<G.Tile> -> @links:+List<B.Row> -> @start:+List<Bool> -> @m:Nat ->
      M.Yes(Li.rows_in(rs0, links)) -> M.Yes(Nat.is_le(G.members(print_of(d)), m)) ->
      M.Yes(Li.fewer(start_of(L.supplied(d, rs), rs0), start)) -> M.Yes(Li.fits(start, Li.joined(Re.places(L.supplied(d, rs)), ws))) ->
        Re.holds_on(q, n, L.supplied(d, rs), L.asked(L.supplied(d, gs)), l, G.spread(m, Li.joined(Re.places(L.supplied(d, rs)), ws), links, start)))

def site_lit(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +rs0: +List<B.Row>, +ws: +List<G.Tile>, +rs: +List<B.Row>, +start: +List<Bool>, +n: Nat,
  +h: M.Yes(W.lit_with(ts, gs, rs0)), +r: M.Yes(Li.rows_in(rs0, rs)), +l: M.Yes(Nat.is_le(G.members(ts), n)),
  +f: M.Yes(Li.fewer(first_on(ts, gs, Re.around(Re.leads_at(ts, ins), G.drains(outs, ts)), G.grid_of(Re.leads_at(ts, ins)), rs0), start)), +t: M.Yes(Li.fits(start, Li.joined(Re.all_of(ts, ins, outs), ws)))) ->
    M.Yes(Li.all_lit(Re.all_of(ts, ins, outs), G.spread(n, Li.joined(Re.all_of(ts, ins, outs), ws), rs, start))):
  +ld = Re.leads_at(ts, ins)
  +ar = Re.around(ld, G.drains(outs, ts))
  +own = G.grid_of(ld)
  lit_among(ts, gs, ar, own, rs0, ws, rs, start, n, h,
    M.left(W.owned(ar, G.tlen(ts), own), W.nodeless(ar), Re.around_ok(ld, G.drains(outs, ts), G.tlen(ts), Re.leads_around(ins, ts, G.tlen(ts)), Re.drains_calm(outs, ts))), r, l, f, t)

def linked_go(+q: L.Request, +n: Nat, +w: Nat, +h: Nat, +us: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +rs0: +List<B.Row>, +o: M.Yes(lit_by(Re.mk(w, h, us, ins, outs, gs), rs0)), k: Re.works_lit(q, Re.mk(w, h, us, ins, outs, gs), n)) -> works_among(q, Re.mk(w, h, us, ins, outs, gs), n, rs0):
  (legal, keeps) = k
  (legal, +rs => +bs => a => b => s => +l => +ws => +links => +start => +m => +r => +e => +f => +t =>
    keeps(rs, bs, a, b, s, l, G.spread(m, Li.joined(Re.all_of(G.shift(us), L.refit(ins, rs), outs), ws), links, start),
      site_lit(G.shift(us), L.refit(ins, rs), outs, gs, rs0, ws, links, start, m, o, r, e, f, t)))

law linked:
  for +q: L.Request
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for +us: +List<G.Tile>
  for +ins: +List<G.Inlet>
  for +outs: +List<P.Outlet>
  for +gs: +List<Game.Link>
  for +rs0: +List<B.Row>
  for +p: M.Yes(Re.powered(Re.mk(w, h, us, ins, outs, gs)))
  for +o: M.Yes(lit_by(Re.mk(w, h, us, ins, outs, gs), rs0))
  for k: L.works(q, Re.mk(w, h, us, ins, outs, gs), n)
  works_among(q, Re.mk(w, h, us, ins, outs, gs), n, rs0)

def linked(q, n, w, h, us, ins, outs, gs, rs0, p, o, k):
  linked_go(q, n, w, h, us, ins, outs, gs, rs0, o, Re.any_power(q, n, w, h, us, ins, outs, gs, p, k))

# ---- Pasted ----

# A test of the file, and one of the print with the links that the paste gives it.
def paste_ok(d: G.Design) -> Bool:
  match d:
    case G.Design{G.Layout{w, h, +us}, ins, outs, +gs}:
      +ts = G.shift(us)
      Pa.queue_ok(ts) && W.lit_with(ts, gs, Pa.file_links(ts))

# What has power in the end.
def powered_by(+ps: +List<G.Tile>, +start: +List<Bool>, +rs: +List<B.Row>) -> +List<Bool>:
  G.spread(G.members(ps), ps, rs, start)

# As GenLaw.works, for the print pasted among any other blocks ws. o1: what is finished
# before its nodes: its other blocks and any of ws; o2: what is finished later. The
# grid is linked to its nodes at gs when the print is finished, or start has more.
def works_pasted(+q: L.Request, +d: G.Design, +n: Nat) -> Type:
  +ts = print_of(d)
  M.Yes(L.legal(d, L.split(q, Nat.sub(n, 1n)))) & (@rs:+List<Rate.Rate> -> @gs:+List<Rate.Rate> ->
    M.Yes(L.offers(d, rs, L.split(q, Nat.sub(n, 1n)))) -> M.Yes(L.offers(d, gs, L.split(q, Nat.sub(n, 1n)))) ->
    M.Yes(L.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))) -> @l:B.Luck ->
    @ws:+List<G.Tile> -> @ties:+List<Nat> -> @seen:Nat -> @o1:+List<Nat> -> @o2:+List<Nat> -> @start:+List<Bool> ->
      M.Yes(Pa.ready(ts, 0n, o1)) -> M.Yes(Pa.beyond(o2, G.tlen(ts))) ->
      M.Yes(Li.fewer(start_of(L.supplied(d, rs), Pa.file_links(ts)), start)) -> M.Yes(Li.fits(start, Li.joined(Re.places(L.supplied(d, rs)), ws))) ->
        Re.holds_on(q, n, L.supplied(d, rs), L.asked(L.supplied(d, gs)), l, powered_by(Li.joined(Re.places(L.supplied(d, rs)), ws), start,
          K.links_made(List.append(&2, Nat, List.append(&2, Nat, o1, Pa.nodes(ts)), o2), ties, seen, Li.joined(Re.places(L.supplied(d, rs)), ws)))))

def stay_among(+ts: +List<G.Tile>, +ar: +List<G.Tile>, +ws: +List<G.Tile>, +ties: +List<Nat>, +seen: Nat, +o1: +List<Nat>, +o2: +List<Nat>,
  +q: M.Yes(Pa.queue_ok(ts)), +r: M.Yes(Pa.ready(ts, 0n, o1)), +b: M.Yes(Pa.beyond(o2, G.tlen(ts)))) ->
    M.Yes(Li.rows_in(Pa.file_links(ts), K.links_made(List.append(&2, Nat, List.append(&2, Nat, o1, Pa.nodes(ts)), o2), ties, seen, Li.joined(Li.joined(ts, ar), ws)))):
  %Equal.sym(+List<G.Tile>, Li.joined(Li.joined(ts, ar), ws), Li.joined(ts, Li.joined(ar, ws)), app_twice(ts, ar, ws)) :
    M.Yes(Li.rows_in(Pa.file_links(ts), K.links_made(List.append(&2, Nat, List.append(&2, Nat, o1, Pa.nodes(ts)), o2), ties, seen, _)))
  Pa.links_stay(ts, Li.joined(ar, ws), ties, seen, o1, o2, q, r, b)

def enough_rounds(+ts: +List<G.Tile>, +ar: +List<G.Tile>, +ws: +List<G.Tile>) -> M.Yes(Nat.is_le(G.members(ts), G.members(Li.joined(Li.joined(ts, ar), ws)))):
  A.le_trans(G.members(ts), G.members(Li.joined(ts, ar)), G.members(Li.joined(Li.joined(ts, ar), ws)), W.members_app(ts, ar), W.members_app(Li.joined(ts, ar), ws))

def pasted_go(+q: L.Request, +n: Nat, +w: Nat, +h: Nat, +us: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +o: M.Yes(paste_ok(Re.mk(w, h, us, ins, outs, gs))), k: works_among(q, Re.mk(w, h, us, ins, outs, gs), n, Pa.file_links(G.shift(us)))) -> works_pasted(q, Re.mk(w, h, us, ins, outs, gs), n):
  (legal, keeps) = k
  +ts = G.shift(us)
  +qo = Pa.queue_ok(ts)
  +lo = W.lit_with(ts, gs, Pa.file_links(ts))
  (legal, +rs => +bs => a => b => s => +l => +ws => +ties => +seen => +o1 => +o2 => +start => +r => +y => +f => +t =>
    keeps(rs, bs, a, b, s, l, ws, K.links_made(List.append(&2, Nat, List.append(&2, Nat, o1, Pa.nodes(ts)), o2), ties, seen, Li.joined(Re.all_of(ts, L.refit(ins, rs), outs), ws)), start,
      G.members(Li.joined(Re.all_of(ts, L.refit(ins, rs), outs), ws)),
      stay_among(ts, Re.around(Re.leads_at(ts, L.refit(ins, rs)), G.drains(outs, ts)), ws, ties, seen, o1, o2, M.left(qo, lo, o), r, y),
      enough_rounds(ts, Re.around(Re.leads_at(ts, L.refit(ins, rs)), G.drains(outs, ts)), ws), f, t))

law pasted:
  for +q: L.Request
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for +us: +List<G.Tile>
  for +ins: +List<G.Inlet>
  for +outs: +List<P.Outlet>
  for +gs: +List<Game.Link>
  for +p: M.Yes(Re.powered(Re.mk(w, h, us, ins, outs, gs)))
  for +o: M.Yes(paste_ok(Re.mk(w, h, us, ins, outs, gs)))
  for k: L.works(q, Re.mk(w, h, us, ins, outs, gs), n)
  works_pasted(q, Re.mk(w, h, us, ins, outs, gs), n)

def pasted(q, n, w, h, us, ins, outs, gs, p, o, k):
  +ts = G.shift(us)
  pasted_go(q, n, w, h, us, ins, outs, gs, o, linked(q, n, w, h, us, ins, outs, gs, Pa.file_links(ts), p, M.right(Pa.queue_ok(ts), W.lit_with(ts, gs, Pa.file_links(ts)), o), k))

# The same for a design as a whole.
def pasted_print(+q: L.Request, d: G.Design, +n: Nat, +p: M.Yes(Re.powered(d)), +o: M.Yes(paste_ok(d)), k: L.works(q, d, n)) -> works_pasted(q, d, n):
  match d:
    case G.Design{G.Layout{+w, +h, +us}, +ins, +outs, +gs}:
      pasted(q, n, w, h, us, ins, outs, gs, p, o, k)
