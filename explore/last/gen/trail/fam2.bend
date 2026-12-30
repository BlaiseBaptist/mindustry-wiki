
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
