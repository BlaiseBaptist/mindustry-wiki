import Base
import ./BlockPlace.bend as BP
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Last.bend as Last
import ./LastCanon.bend as K
import ./LastLoose.bend as Z
import ./LastMoved.bend as V
import ./LastSet.bend as S
import ./LastWet.bend as W
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# From a run of the clean copy of a print at 0, 0 to the law about the print itself.

# ---- The most an inlet brings doesn't ask where the box stands ----

def most_cut(s: Maybe<&2, B.Spot>) -> {Last.most(s) == Last.most(Z.cut_spot(s)) : Rate.Rate}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, r, i, to, ls}}}:
      {==}

def most_up(s: Maybe<&2, B.Spot>, +bx: Bool, +by: Bool) -> {Last.most(s) == Last.most(BP.up_spot(s, bx, by)) : Rate.Rate}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, r, i, to, ls}}}:
      {==}

def tops_cut(ins: +List<P.Inlet>, +ts: +List<B.Tile>) -> {Last.tops(ins, ts) == Last.tops(ins, Z.cuts(ts)) : +List<Rate.Rate>}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +was = {Last.tops(P.Inlet{x, y, from, item, rate} <> r, ts) : +List<Rate.Rate>}
      %Z.find_cut(ts, 0n, x, y) : {was == Last.most(_) <> Last.tops(r, Z.cuts(ts)) : +List<Rate.Rate>}
      %most_cut(B.find(ts, 0n, x, y)) : {was == _ <> Last.tops(r, Z.cuts(ts)) : +List<Rate.Rate>}
      %tops_cut(r, ts) : {was == Last.most(B.find(ts, 0n, x, y)) <> _ : +List<Rate.Rate>}
      {==}

def tops_up(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +bx: Bool, +by: Bool) -> {Last.tops(ins, ts) == Last.tops(BP.up_ins(ins, bx, by), BP.up_tiles(ts, bx, by)) : +List<Rate.Rate>}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +was = {Last.tops(P.Inlet{x, y, from, item, rate} <> r, ts) : +List<Rate.Rate>}
      %BP.find_up(ts, 0n, x, y, bx, by) : {was == Last.most(_) <> Last.tops(BP.up_ins(r, bx, by), BP.up_tiles(ts, bx, by)) : +List<Rate.Rate>}
      %most_up(B.find(ts, 0n, x, y), bx, by) : {was == _ <> Last.tops(BP.up_ins(r, bx, by), BP.up_tiles(ts, bx, by)) : +List<Rate.Rate>}
      %tops_up(r, ts, bx, by) : {was == Last.most(B.find(ts, 0n, x, y)) <> _ : +List<Rate.Rate>}
      {==}

def tops_of(+d: B.Design) -> +List<Rate.Rate>:
  Last.tops(L.inlets(d), B.tiles_of(d))

def tops_up_of(d: B.Design, +bx: Bool, +by: Bool) -> {tops_of(d) == tops_of(BP.up_design(d, bx, by)) : +List<Rate.Rate>}:
  match d:
    case B.Design{B.Layout{w, h, +ts}, +ins, outs, gr}:
      tops_up(ins, ts, bx, by)

def tops_move(dx: Nat, dy: Nat, +d: B.Design) -> {tops_of(d) == tops_of(BP.move(d, dx, dy)) : +List<Rate.Rate>}:
  match dx dy:
    case 0n 0n:
      %Equal.sym(B.Design, BP.move(d, 0n, 0n), d, BP.z_design(d)) : {tops_of(d) == tops_of(_) : +List<Rate.Rate>}
      {==}
    case 0n 1n++p:
      %BP.y_design(d, p) : {tops_of(d) == tops_of(_) : +List<Rate.Rate>}
      Equal.trans(+List<Rate.Rate>, tops_of(d), tops_of(BP.move(d, 0n, p)), tops_of(BP.up_design(BP.move(d, 0n, p), False{}, True{})), tops_move(0n, p, d), tops_up_of(BP.move(d, 0n, p), False{}, True{}))
    case 1n++p +dy:
      %BP.x_design(d, p, dy) : {tops_of(d) == tops_of(_) : +List<Rate.Rate>}
      Equal.trans(+List<Rate.Rate>, tops_of(d), tops_of(BP.move(d, p, dy)), tops_of(BP.up_design(BP.move(d, p, dy), True{}, False{})), tops_move(p, dy, d), tops_up_of(BP.move(d, p, dy), True{}, False{}))

def refit_move(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +dx: Nat, +dy: Nat) -> {L.refit(BP.move_ins(ins, dx, dy), rs) == BP.move_ins(L.refit(ins, rs), dx, dy) : +List<P.Inlet>}:
  match ins rs:
    case Nil{} rs:
      {==}
    case Con{P.Inlet{x, y, from, item, rate}, r} Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r} Con{+a, +s}:
      Equal.cong(+List<P.Inlet>, +List<P.Inlet>, z => P.Inlet{Nat.add(dx, x), Nat.add(dy, y), from, item, a} <> z, L.refit(BP.move_ins(r, dx, dy), s), BP.move_ins(L.refit(r, s), dx, dy), refit_move(r, s, dx, dy))

# ---- The law ----

# js: the inlets at the origin with the print's own rates; ks: with the most their blocks carry. ts: the print's tiles, us: the clean copy's.
law ended:
  for +q: Rate.Request
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for +lx: Nat
  for +ly: Nat
  for +ts: +List<B.Tile>
  for +us: +List<B.Tile>
  for +js: +List<P.Inlet>
  for +ks: +List<P.Inlet>
  for +os: +List<P.Outlet>
  for +gr: +List<Game.Link>
  for +gr2: +List<Game.Link>
  for +on: +List<Bool>
  for +l: B.Luck
  for +four: Last.Needs_four(q, n)
  for +mo: M.Yes(B.all_modelled(ts))
  for +c: M.Yes(S.calm(B.Design{B.Layout{w, h, us}, ks, os, gr2}))
  for +cs: {Z.cuts(ts) == Z.cuts(BP.move_tiles(us, lx, ly)) : +List<B.Tile>}
  for +fi: {L.refit(js, Last.tops(js, us)) == ks : +List<P.Inlet>}
  for +pr: {Z.pairs(B.Design{B.Layout{w, h, ts}, BP.move_ins(ks, lx, ly), BP.move_outs(os, lx, ly), gr}) == Z.pairs(BP.move(B.Design{B.Layout{w, h, us}, ks, os, gr2}, lx, ly)) : +List<Maybe<&2, B.Way>>}
  for +lit: {K.lights(B.site(B.Design{B.Layout{w, h, ts}, BP.move_ins(ks, lx, ly), BP.move_outs(os, lx, ly), gr})) == on : +List<Bool>}
  for f: W.Faults(K.fresh(B.Design{B.Layout{w, h, us}, ks, os, gr2}, on, l))
  for o: L.works(q, B.Design{B.Layout{w, h, ts}, BP.move_ins(js, lx, ly), BP.move_outs(os, lx, ly), gr}, n)
  Empty

def filled_is(+w: Nat, +h: Nat, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +us: +List<B.Tile>, +js: +List<P.Inlet>, +ks: +List<P.Inlet>, +os: +List<P.Outlet>, +gr: +List<Game.Link>,
    +cs: {Z.cuts(ts) == Z.cuts(BP.move_tiles(us, lx, ly)) : +List<B.Tile>}, +fi: {L.refit(js, Last.tops(js, us)) == ks : +List<P.Inlet>}) ->
    {Last.filled(B.Design{B.Layout{w, h, ts}, BP.move_ins(js, lx, ly), BP.move_outs(os, lx, ly), gr}) == B.Design{B.Layout{w, h, ts}, BP.move_ins(ks, lx, ly), BP.move_outs(os, lx, ly), gr} : B.Design}:
  +mj = {BP.move_ins(js, lx, ly) : +List<P.Inlet>}
  +mu = {BP.move_tiles(us, lx, ly) : +List<B.Tile>}
  +t = {Equal.trans(+List<Rate.Rate>, Last.tops(mj, ts), Last.tops(mj, Z.cuts(ts)), Last.tops(js, us), tops_cut(mj, ts),
    Equal.trans(+List<Rate.Rate>, Last.tops(mj, Z.cuts(ts)), Last.tops(mj, Z.cuts(mu)), Last.tops(js, us), Equal.cong(+List<B.Tile>, +List<Rate.Rate>, z => Last.tops(mj, z), Z.cuts(ts), Z.cuts(mu), cs),
      Equal.trans(+List<Rate.Rate>, Last.tops(mj, Z.cuts(mu)), Last.tops(mj, mu), Last.tops(js, us), Equal.sym(+List<Rate.Rate>, Last.tops(mj, mu), Last.tops(mj, Z.cuts(mu)), tops_cut(mj, mu)),
        Equal.sym(+List<Rate.Rate>, Last.tops(js, us), Last.tops(mj, mu), tops_move(lx, ly, B.Design{B.Layout{w, h, us}, js, os, gr}))))) : {Last.tops(mj, ts) == Last.tops(js, us) : +List<Rate.Rate>}}
  Equal.cong(+List<P.Inlet>, B.Design, z => B.Design{B.Layout{w, h, ts}, z, BP.move_outs(os, lx, ly), gr}, L.refit(mj, Last.tops(mj, ts)), BP.move_ins(ks, lx, ly),
    Equal.trans(+List<P.Inlet>, L.refit(mj, Last.tops(mj, ts)), L.refit(mj, Last.tops(js, us)), BP.move_ins(ks, lx, ly), Equal.cong(+List<Rate.Rate>, +List<P.Inlet>, z => L.refit(mj, z), Last.tops(mj, ts), Last.tops(js, us), t),
      Equal.trans(+List<P.Inlet>, L.refit(mj, Last.tops(js, us)), BP.move_ins(L.refit(js, Last.tops(js, us)), lx, ly), BP.move_ins(ks, lx, ly), refit_move(js, Last.tops(js, us), lx, ly),
        Equal.cong(+List<P.Inlet>, +List<P.Inlet>, z => BP.move_ins(z, lx, ly), L.refit(js, Last.tops(js, us)), ks, fi))))

def ended_at(+q: Rate.Request, +n: Nat, +four: Last.Needs_four(q, n), +d: B.Design, +full: B.Design, +e: B.Design, +on: +List<Bool>, +l: B.Luck, +fu: {Last.filled(d) == full : B.Design}, +st: M.Yes(K.stands(full, l)),
    +fr: {K.fresh(full, on, l) == K.fresh(e, on, l) : B.Live}, +lit: {K.lights(B.site(full)) == on : +List<Bool>}, f: W.Faults(K.fresh(e, on, l)), o: L.works(q, d, n)) -> Empty:
  (+k, y) = f
  Last.run_off(q, d, n, four, l, full, K.fresh(e, on, l), k, fu, Equal.trans(B.Live, B.init(B.Job{full, M.Nominal{}, l}), K.fresh(full, on, l), K.fresh(e, on, l), K.fresh_is(full, on, l, st, lit), fr), y, o)

def same_ends(+q: Rate.Request, +n: Nat, +four: Last.Needs_four(q, n), +d: B.Design, +full: B.Design, +u: B.Design, +e: B.Design, +on: +List<Bool>, +l: B.Luck, +fu: {Last.filled(d) == full : B.Design}, s: S.Same(full, u, on, l),
    +mv: {K.fresh(e, on, l) == K.fresh(u, on, l) : B.Live}, +lit: {K.lights(B.site(full)) == on : +List<Bool>}, f: W.Faults(K.fresh(e, on, l)), o: L.works(q, d, n)) -> Empty:
  (+st, +fr) = s
  ended_at(q, n, four, d, full, e, on, l, fu, st, Equal.trans(B.Live, K.fresh(full, on, l), K.fresh(u, on, l), K.fresh(e, on, l), fr, Equal.sym(B.Live, K.fresh(e, on, l), K.fresh(u, on, l), mv)), lit, f, o)

def ended(q, n, w, h, lx, ly, ts, us, js, ks, os, gr, gr2, on, l, four, mo, c, cs, fi, pr, lit, f, o):
  +e = {B.Design{B.Layout{w, h, us}, ks, os, gr2} : B.Design}
  +mi = {BP.move_ins(ks, lx, ly) : +List<P.Inlet>}
  +mt = {BP.move_outs(os, lx, ly) : +List<P.Outlet>}
  +mu = {BP.move_tiles(us, lx, ly) : +List<B.Tile>}
  +cm = {Equal.trans(Bool, S.calm(BP.move(e, lx, ly)), S.calm(e), True{}, Equal.sym(Bool, S.calm(e), S.calm(BP.move(e, lx, ly)), S.calm_move(lx, ly, e)), c) : M.Yes(S.calm(BP.move(e, lx, ly)))}
  same_ends(q, n, four, B.Design{B.Layout{w, h, ts}, BP.move_ins(js, lx, ly), mt, gr}, B.Design{B.Layout{w, h, ts}, mi, mt, gr}, BP.move(e, lx, ly), e, on, l, filled_is(w, h, lx, ly, ts, us, js, ks, os, gr, cs, fi),
    S.same_print(w, h, ts, mu, mi, mt, gr, BP.move_links(gr2, lx, ly), on, l, cm, mo, cs, pr), V.fresh_move(lx, ly, e, on, l), lit, f, o)
