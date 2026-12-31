def asked_of(s: B.Site) -> +List<Rate.Rate>:
  S.feed_rates(S.site_feeds(s))

# The feeds' rates don't depend on the numbers of their belts.
def rates_from(ls: +List<B.Lead>, +j: Nat, +k: Nat) -> {S.feed_rates(B.feeds_of(ls, j)) == S.feed_rates(B.feeds_of(ls, k)) : +List<Rate.Rate>}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{item, entry, at, dir, +rate}, +r}:
      Equal.cong(+List<Rate.Rate>, +List<Rate.Rate>, t => Rate.per_tick(rate) <> t, S.feed_rates(B.feeds_of(r, 1n+j)), S.feed_rates(B.feeds_of(r, 1n+k)), rates_from(r, 1n+j, 1n+k))

def asked_out(+z: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d)))) -> {S.asked(L.supplied(Ou.let_out(z, d), gs)) == S.asked(L.supplied(d, gs)) : +List<Rate.Rate>}:
  +v = L.supplied(d, gs)
  %Equal.sym(B.Design, L.supplied(Ou.let_out(z, d), gs), Ou.let_out(z, v), Out.supplied_out(z, d, gs)) : {S.asked(_) == S.asked(v) : +List<Rate.Rate>}
  %Equal.sym(B.Site, B.site(Ou.let_out(z, v)), Out.after(z, v), Out.new_site(z, v, Out.fits_rates(z, d, gs, f))) : {asked_of(_) == S.asked(v) : +List<Rate.Rate>}
  %Equal.sym(B.Site, B.site(v), Ou.built(Out.tiles(v), Out.leads(v), Out.extras(v), Out.voids(v), Out.nodes(v)), Out.site_is(v)) : {asked_of(Out.after(z, v)) == asked_of(_) : +List<Rate.Rate>}
  +n = B.tlen(Out.tiles(v))
  +m = B.tlen(B.extra_of(Out.leads(v)))
  rates_from(B.grouped(B.leads_of(Out.leads(v))), Nat.add(n, Nat.add(m, B.tlen(Ou.may_at(Out.two(z, v), Out.extras(v))))), Nat.add(n, Nat.add(m, B.tlen(Out.extras(v)))))

def inlets_out(+z: Nat, d: B.Design, +rs: +List<Rate.Rate>) -> {L.inlets(L.supplied(Ou.let_out(z, d), rs)) == L.inlets(L.supplied(d, rs)) : +List<P.Inlet>}:
  match d:
    case B.Design{B.Layout{w, h, ts}, ins, outs, grid}:
      {==}

def suits_out(+z: Nat, +d: B.Design, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, h: M.Yes(S.suits(L.inlets(L.supplied(Ou.let_out(z, d), rs)), L.inlets(L.supplied(Ou.let_out(z, d), gs))))) -> M.Yes(S.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))):
  %inlets_out(z, d, rs) : M.Yes(S.suits(_, L.inlets(L.supplied(d, gs))))
  %inlets_out(z, d, gs) : M.Yes(S.suits(L.inlets(L.supplied(Ou.let_out(z, d), rs)), _))
  h

def swap_out(+z: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +ks: +List<Nat>, +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d))), +a: M.Yes(Out.apt(z, d)), +t: M.Yes(Bool.not(B.has_tray(B.tiles_of(d)))),
  w: Rule.works_in(L.Built{Out.back(z, d, ks)}, q, d, n)) -> Rule.works_in(L.Built{ks}, q, Ou.let_out(z, d), n):
  (leg, k) = w
  +i = M.split(q, Nat.sub(n, 1n))
  +e = Ou.let_out(z, d)
  ((%Equal.sym(Bool, L.legal(e, i), L.legal(d, i), Out.legal_out(z, d, i, f, a)) : M.Yes(_); leg), +rs => +gs => a1 => b1 => c1 => (
    +u = L.supplied(d, rs)
    +hs = S.asked(L.supplied(d, gs))
    %Equal.sym(+List<Rate.Rate>, S.asked(L.supplied(e, gs)), hs, asked_out(z, d, gs, f)) : stays_on(q, n, _, B.site(L.supplied(e, rs)), B.placed(L.supplied(e, rs)), ks)
    %Equal.sym(B.Design, L.supplied(e, rs), Ou.let_out(z, u), Out.supplied_out(z, d, rs)) : stays_on(q, n, hs, B.site(_), B.placed(_), ks)
    stay_out(z, q, u, n, hs, ks, Out.fits_rates(z, d, rs, f), Out.apt_rates(z, d, rs, a), Out.tray_rates(d, rs, t),
      (%Equal.sym(+List<Nat>, Out.back(z, u, ks), Out.back(z, d, ks), Out.back_rates(z, d, rs, ks)) : stays_on(q, n, hs, B.site(u), B.placed(u), _)
       k(rs, gs, (%Out.offers_out(z, d, rs, i) : M.Yes(_); a1), (%Out.offers_out(z, d, gs, i) : M.Yes(_); b1), suits_out(z, d, rs, gs, c1))))))

# The same with two neighbouring outlets changed.
law outlet_swap:
  for +z: Nat
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d)))
  for +t: M.Yes(Bool.not(B.has_tray(B.tiles_of(d))))
  for +w: M.Yes(B.placed(d))
  for b: Ever(q, d, n)
  Ever(q, Ou.let_out(z, d), n)

def outlet_swap(z, q, d, n, f, t, w, b):
  +a = {Out.apt_of(z, d, f, w) : M.Yes(Out.apt(z, d))}
  by_lists(q, Ou.let_out(z, d), n, +ks => +s => swap_out(z, q, d, n, ks, f, a, t, listed(q, d, n, b, Out.back(z, d, ks), Out.order_out(z, d, ks, f, a, t, s))))
