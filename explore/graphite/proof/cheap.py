"""Writes cheap.src: a print that makes graphite costs 107 or more.

  python3 explore/graphite/proof/cheap.py > explore/graphite/proof/cheap.src
"""
from dear import BLOCKS, GEN_HEAD

O = []
put = O.append
TILE = 'G.Tile{G.%s{}, +x, +y, +rot, +item, +to, +links}'
put(GEN_HEAD + '''
def press_is(+k: G.Maker, +h: Yes(L.one_of([Rs.graphite_press()], k))) -> {k == Rs.graphite_press() : G.Maker}:
  S.maker_sound(k, Rs.graphite_press(), Z.or_out(L.same_maker(k, Rs.graphite_press()), h))

#= Kn = Yes(L.all_known(ts, Rs.graphite()))
#= Md = Yes(G.all_modelled(ts))
#= Gr = Rs.graphite()
#= FAC = G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}
#= KF = L.one_of([Rs.graphite_press()], k)
#= Itm = L.set_ok(item, $Gr)

# ---- What a print that costs little holds ----
''')


def cases(factory, other, conveyor=None):
    put('    case Con{$FAC, +r}:')
    put('      +e = {press_is(k, R.and_l($KF, $Itm, R.and_l($KF && $Itm, L.all_known(r, $Gr), kn))) : {k == Rs.graphite_press() : G.Maker}}')
    put('      ' + factory)
    for b, c in BLOCKS.items():
        put(f'    case Con{{{TILE % b}, +r}}:')
        if b == 'Conveyor' and conveyor:
            put('      ' + conveyor)
        elif b == 'Void':
            put('      ' + VOID)
        else:
            put('      ' + other(b, c))


RK = 'R.and_r($KF && $Itm, L.all_known(r, $Gr), kn)'
RKO = 'R.and_r($Itm, L.all_known(r, $Gr), kn)'
COST = '(%%e : T.Le(Nat.add(G.maker_cost(_), X.cost_sum(r)), %s); le)'
put('def nothing(ts: +List<G.Tile>, +kn: $Kn, +md: $Md, +le: T.Le(X.cost_sum(ts), 0n)) -> {Nil{} == ts : +List<G.Tile>}:')
put('  match ts:\n    case Nil{}:\n      {==}')
goal = lambda t: '{Nil{} == %s <> r : +List<G.Tile>}' % t
PL = lambda b: 'G.Tile{G.%s{}, x, y, rot, item, to, links}' % b
FA = 'G.Tile{G.Factory{k}, x, y, rot, item, to, links}'
VOID = f'Empty.absurd({goal(PL("Void"))}, M.clash(md))'
cases(f'Empty.absurd({goal(FA)}, M.clash({COST % "0n"}))', lambda b, c: f'Empty.absurd({goal(PL(b))}, M.clash(le))')
put('''
type Belt is Data:
  NoBelt{}
  OneBelt{u: Nat, v: Nat, rot: Game.Rot, qs: Maybe<&2, Nat>, qt: Maybe<&2, Game.Link>, ql: +List<Game.Link>}

def belt_tiles(k: Belt) -> +List<G.Tile>:
  match k:
    case NoBelt{}:
      Nil{}
    case OneBelt{u, v, rot, qs, qt, ql}:
      [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]

# For one coin: nothing, or one conveyor.
def light(ts: +List<G.Tile>, +kn: $Kn, +md: $Md, +le: T.Le(X.cost_sum(ts), 1n)) -> &k:Belt -> {belt_tiles(k) == ts : +List<G.Tile>}:
  match ts:
    case Nil{}:
      (NoBelt{}, {==})''')
goal2 = lambda t: '&k:Belt -> {belt_tiles(k) == %s <> r : +List<G.Tile>}' % t
goalF = '&k2:Belt -> {belt_tiles(k2) == %s <> r : +List<G.Tile>}' % FA
VOID = f'Empty.absurd({goal2(PL("Void"))}, M.clash(md))'
cases(f'Empty.absurd({goalF}, M.clash({COST % "1n"}))', lambda b, c: f'Empty.absurd({goal2(PL(b))}, M.clash(le))',
      f'(OneBelt{{x, y, rot, item, to, links}}, Equal.cong(+List<G.Tile>, +List<G.Tile>, z => {PL("Conveyor")} <> z, Nil{{}}, r, nothing(r, {RKO}, md, le)))')
put('''
# A print with a press costs 105 at least.
def heavy(ts: +List<G.Tile>, +kn: $Kn, +some: Yes(Nat.is_lt(0n, L.makers(ts)))) -> T.Le(105n, X.cost_sum(ts)):
  match ts:
    case Nil{}:
      Empty.absurd(T.Le(105n, 0n), M.clash(some))''')
VOID = f'heavy(r, {RKO}, some)'
cases('%Equal.sym(G.Maker, k, Rs.graphite_press(), e) : T.Le(105n, Nat.add(G.maker_cost(_), X.cost_sum(r)))\n      A.zero_le(X.cost_sum(r))',
      lambda b, c: f'A.le_trans(105n, X.cost_sum(r), Nat.add({c}n, X.cost_sum(r)), heavy(r, {RKO}, some), A.le_add_l({c}n, X.cost_sum(r)))')
put('''
type Press is Data:
  OnePress{a: Nat, b: Nat, pr: Game.Rot, ps: Maybe<&2, Nat>, pt: Maybe<&2, Game.Link>, pl: +List<Game.Link>}

def press_tile(p: Press) -> G.Tile:
  match p:
    case OnePress{a, b, pr, ps, pt, pl}:
      G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}

# For 105, with a press: only that press.
def alone(ts: +List<G.Tile>, +kn: $Kn, +md: $Md, +some: Yes(Nat.is_lt(0n, L.makers(ts))), +le: T.Le(X.cost_sum(ts), 105n)) -> &p:Press -> {[press_tile(p)] == ts : +List<G.Tile>}:
  match ts:
    case Nil{}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == Nil{} : +List<G.Tile>}, M.clash(some))''')
goal3 = lambda t: '&p:Press -> {[press_tile(p)] == %s <> r : +List<G.Tile>}' % t
VOID = f'Empty.absurd({goal3(PL("Void"))}, M.clash(md))'
MD = 'R.and_r(G.modelled(G.%s{}) || G.idle_driver(%s), G.all_modelled(r), md)'
SAME = '{%s == G.Tile{G.Factory{_}, x, y, rot, item, to, links} <> r : +List<G.Tile>}'
OP = 'OnePress{x, y, rot, item, to, links}'
cases(f'({OP}, (%Equal.sym(G.Maker, k, Rs.graphite_press(), e) : {SAME % f"[press_tile({OP})]"}\n        Equal.cong(+List<G.Tile>, +List<G.Tile>, z => press_tile({OP}) <> z, Nil{{}}, r, nothing(r, {RK}, md, {COST % "105n"}))))',
      lambda b, c: f'Empty.absurd({goal3(PL(b))}, M.clash({"le" if c > 105 else f"A.le_trans(105n, X.cost_sum(r), {105-c}n, heavy(r, {RKO}, some), le)"}))')
put('''
type Few is Data:
  Bare{p: Press}
  First{p: Press, k: Belt}
  Last{k: Belt, p: Press}

def few_tiles(f: Few) -> +List<G.Tile>:
  match f:
    case Bare{p}:
      [press_tile(p)]
    case First{p, k}:
      press_tile(p) <> belt_tiles(k)
    case Last{k, p}:
      List.append(&2, G.Tile, belt_tiles(k), [press_tile(p)])

def with_belt(+x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, got: &k:Belt -> {belt_tiles(k) == r : +List<G.Tile>}) ->
    &f:Few -> {few_tiles(f) == press_tile(OnePress{x, y, rot, item, to, links}) <> r : +List<G.Tile>}:
  (+k, e) = got
  (First{OnePress{x, y, rot, item, to, links}, k}, Equal.cong(+List<G.Tile>, +List<G.Tile>, z => press_tile(OnePress{x, y, rot, item, to, links}) <> z, belt_tiles(k), r, e))

def with_press(+x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, got: &p:Press -> {[press_tile(p)] == r : +List<G.Tile>}) ->
    &f:Few -> {few_tiles(f) == G.Tile{G.Conveyor{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}:
  (+p, e) = got
  (Last{OneBelt{x, y, rot, item, to, links}, p}, Equal.cong(+List<G.Tile>, +List<G.Tile>, z => G.Tile{G.Conveyor{}, x, y, rot, item, to, links} <> z, [press_tile(p)], r, e))

# For 106, with a press: that press and at most one conveyor.
def few(ts: +List<G.Tile>, +kn: $Kn, +md: $Md, +some: Yes(Nat.is_lt(0n, L.makers(ts))), +le: T.Le(X.cost_sum(ts), 106n)) -> &f:Few -> {few_tiles(f) == ts : +List<G.Tile>}:
  match ts:
    case Nil{}:
      Empty.absurd(&f:Few -> {few_tiles(f) == Nil{} : +List<G.Tile>}, M.clash(some))''')
goal4 = lambda t: '&f:Few -> {few_tiles(f) == %s <> r : +List<G.Tile>}' % t
VOID = f'Empty.absurd({goal4(PL("Void"))}, M.clash(md))'
cases(f'%Equal.sym(G.Maker, k, Rs.graphite_press(), e) : &f:Few -> {SAME % "few_tiles(f)"}\n      with_belt(x, y, rot, item, to, links, r, light(r, {RK}, md, {COST % "106n"}))',
      lambda b, c: f'Empty.absurd({goal4(PL(b))}, M.clash({"le" if c > 106 else f"A.le_trans(105n, X.cost_sum(r), {106-c}n, heavy(r, {RKO}, some), le)"}))',
      f'with_press(x, y, rot, item, to, links, r, alone(r, {RKO}, md, some, le))')
put('''
# ---- None of these makes graphite ----

# What is known of a print that works.
#= Des = G.Design{G.Layout{wide, high, ts}, ins, outs, grid}
#= Known = Known(ts, wide, high, ins, outs, grid)
#= K1 = M.Both(Yes(G.apart(G.shift(ts))), Yes(B.some_outlet(outs)))
#= K2 = M.Both(Yes(L.inlets_ok(ins, $Gr, ts, L.bounds(ts))), Yes(L.outlets_ok(outs, ts, L.bounds(ts))))
#= K3 = M.Both(Z.Source(ins, ts, L.bounds(ts), 1n), Yes(Nat.is_lt(0n, Am.handed($Des))))
#= Des5 = +wide: Nat, +high: Nat, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>
#= des5 = wide, high, ins, outs, grid
def Known(+ts: +List<G.Tile>, $Des5) -> Data:
  M.Both($K1, M.Both($K2, $K3))

def no_source(+t: G.Tile, +ins: +List<G.Inlet>, +bd: B.Bounds, +no: M.No(Z.isa(2n, t)), s: Z.Source(ins, [t], bd, 1n)) -> Empty:
  (+x, a1) = s
  (+y, a2) = a1
  (+f, a3) = a2
  (h, c) = a3
  (+at, out) = c
  M.clash((%no : Yes((_ && G.covers(t, x, y)) || False{}); at))

def none_handed(+n: Nat, +z: {n == 0n : Nat}, +h: Yes(Nat.is_lt(0n, n))) -> Empty:
  M.clash((%z : Yes(Nat.is_lt(0n, _)); h))

def none_works(f: Few, $Des5, kn: Known(few_tiles(f), $des5)) -> Empty:
  match f:
    case Bare{OnePress{+a, +b, +pr, +ps, +pt, +pl}}:
      bare_no(a, b, pr, ps, pt, pl, $des5, kn)
    case First{OnePress{+a, +b, +pr, +ps, +pt, +pl}, NoBelt{}}:
      bare_no(a, b, pr, ps, pt, pl, $des5, kn)
    case First{OnePress{+a, +b, +pr, +ps, +pt, +pl}, OneBelt{+u, +v, +rot, +qs, +qt, +ql}}:
      first_no(a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, $des5, kn)
    case Last{NoBelt{}, OnePress{+a, +b, +pr, +ps, +pt, +pl}}:
      bare_no(a, b, pr, ps, pt, pl, $des5, kn)
    case Last{OneBelt{+u, +v, +rot, +qs, +qt, +ql}, OnePress{+a, +b, +pr, +ps, +pt, +pl}}:
      last_no(a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, $des5, kn)

# ---- The law ----

# One kind of machine, as the floor files name it: graphite, one a craft, 90 ticks.
def kind() -> FF.Orb:
  FF.Orb{0n, 1n, 90n, 1073741824}

def positive_num(w: Rate.Rate, u: Nat, +want: U.positive(w), h: Fl.Fits(Rate.per_tick(w), 1n, kind(), u)) -> Yes(Nat.is_lt(0n, u)):
  match w u:
    case Rate.Rate{0n, p} u:
      Empty.absurd(Yes(Nat.is_lt(0n, u)), M.clash(want))
    case Rate.Rate{1n+n, +p} 0n:
      Empty.absurd(Yes(Nat.is_lt(0n, 0n)), M.clash((%A.mul_zero(Rate.den(Rate.per_tick(Rate.Rate{1n+n, p}))) : T.Le(Nat.mul(1n+n, 90n), _); h)))
    case Rate.Rate{1n+n, +p} 1n+v:
      {==}

def some_handed(+w: Rate.Rate, +bs: +List<Rate.Rate>, +d: G.Design, +want: U.positive(w), +kn: Yes(L.all_known(G.tiles_of(d), $Gr)), h: L.works(L.Request{$Gr, w, bs}, d, 1n)) -> Yes(Nat.is_lt(0n, Am.handed(d))):
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +u = {N.busy_of(L.start(G.Job{$Gr, d, M.Nominal{}, l}), 0n) : Nat}
  A.lt_le_trans(0n, u, Am.handed(d), positive_num(w, u, want, Fl.enough(L.Request{$Gr, w, bs}, d, 1n, l, 0n, kind(), {==}, {==}, {==}, h)), Am.busy_handed($Gr, d, M.Nominal{}, l, {==}, kn))

def shared(w: Rate.Rate, h: U.positive(w)) -> Yes(Nat.is_lt(0n, Rate.num(M.share(w, 0n)))):
  match w:
    case Rate.Rate{n, p}:
      h

def legal_of(-A0: Data, -B0: Type, z: A0 & B0) -> A0:
  (a, b) = z
  a

def cheap_no(+w: Rate.Rate, +bs: +List<Rate.Rate>, +ts: +List<G.Tile>, $Des5, +want: U.positive(w), +h: Yes(L.legal($Des, L.split(L.Request{$Gr, w, bs}, 0n))), +hand: Yes(Nat.is_lt(0n, Am.handed($Des))), +le: T.Le(X.cost_sum(ts), 106n)) -> Empty:
  +d1 = {$Des : G.Design}
  +w1 = {M.share(w, 0n) : Rate.Rate}
  +b1 = {L.shares(bs, 0n) : +List<Rate.Rate>}
  +q = {L.Request{$Gr, w1, b1} : L.Request}
  +b = {L.bounds(ts) : B.Bounds}
  +front = {Z.left(L.all_known(ts, $Gr) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(2n, 0n, ins, q), h) : Yes(L.all_known(ts, $Gr) && G.placed(d1))}
  +rest = {Z.right(L.all_known(ts, $Gr) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(2n, 0n, ins, q), h) : Yes(L.ports_ok(d1, q) && L.supplied_ok(2n, 0n, ins, q))}
  +pl = {Z.right(L.all_known(ts, $Gr), G.placed(d1), front) : Yes(G.placed(d1))}
  +md = {Z.left(G.all_modelled(ts), G.apart(G.places_of(G.site(d1))), pl) : Yes(G.all_modelled(ts))}
  +sup = {Z.right(L.ports_ok(d1, q), L.supplied_ok(2n, 0n, ins, q), rest) : Yes(L.supplied_ok(2n, 0n, ins, q))}
  +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
  +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
  +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
  +G2 = {L.inlets_ok(ins, $Gr, ts, b) && G3 : Bool}
  +G1 = {B.some_outlet(outs) && G2 : Bool}
  +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
  +p0 = {Z.right(B.box_ok(b), G0, Z.left(L.ports_ok(d1, q), L.supplied_ok(2n, 0n, ins, q), rest)) : Yes(G0)}
  +p1 = {Z.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
  +p2 = {Z.right(B.some_outlet(outs), G2, p1) : Yes(G2)}
  +p3 = {Z.right(L.inlets_ok(ins, $Gr, ts, b), G3, p2) : Yes(G3)}
  +one = {L.within(ins, 1n, S0.nth_rate(b1, 1n)) && L.enough(ins, 1n, L.use(q, 1n)) : Bool}
  +oi = {Z.left(L.inlets_ok(ins, $Gr, ts, b), G3, p2) : Yes(L.inlets_ok(ins, $Gr, ts, b))}
  picked(ts, $des5, few(ts, Z.left(L.all_known(ts, $Gr), G.placed(d1), front), md, Z.left(Nat.is_lt(0n, L.makers(ts)), G1, p0), le),
    ((Z.apart_print(ts, ins, outs, grid, Z.right(G.all_modelled(ts), G.apart(G.places_of(G.site(d1))), pl)), Z.left(B.some_outlet(outs), G2, p1)),
      ((oi, Z.left(L.outlets_ok(outs, ts, b), G4, p3)), (Z.supply(ins, ts, q, 1n, oi, Sz.twice_used(w1, shared(w, want)), Z.left(one, True{}, sup)), hand))))

# NO PRINT THAT MAKES GRAPHITE COSTS LESS THAN 107. d: a design that keeps any request
# for graphite above zero in one copy, whatever its size.
law dearest:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +want: U.positive(w)
  for +d: G.Design
  for h: L.works(L.Request{Rs.graphite(), w, bs}, d, 1n)
  Yes(Nat.is_le(107n, X.cost(d)))

def dearest(w, bs, want, d, h):
  (+lg, keeps) = h
  dear_go(w, bs, want, d, lg, some_handed(w, bs, d, want, known_of(w, bs, d, lg), (lg, keeps)))
''')
text = '\n'.join(O)
late = '''#= PrV = +a: Nat, +b: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>
#= All = $Spot, $Rest, $Tail
def bare_no($PrV, $Des5, kn: Known([$Pr], $des5)) -> Empty:
  (k1, more) = kn
  (k2, k3) = more
  (s, hand) = k3
  no_source($Pr, ins, L.bounds([$Pr]), {==}, s)
'''
for n, name, ts in ((0, 'first', '[$Pr, $Cv]'), (1, 'last', '[$Cv, $Pr]')):
    des = f'G.Design{{G.Layout{{wide, high, {ts}}}, ins, outs, grid}}'
    a1, b1 = f'Yes(G.apart(G.shift({ts})))', 'Yes(B.some_outlet(outs))'
    a2, b2 = f'Yes(L.inlets_ok(ins, $Gr, {ts}, L.bounds({ts})))', f'Yes(L.outlets_ok(outs, {ts}, L.bounds({ts})))'
    a3, b3 = f'Z.Source(ins, {ts}, L.bounds({ts}), 1n)', f'Yes(Nat.is_lt(0n, Am.handed({des})))'
    k1, k2, k3 = f'M.Both({a1}, {b1})', f'M.Both({a2}, {b2})', f'M.Both({a3}, {b3})'
    late += f'''
def {name}_no($All, $Des5, +kn: Known({ts}, $des5)) -> Empty:
  +k1 = {{T.first({k1}, M.Both({k2}, {k3}), kn) : {k1}}}
  +more = {{T.second({k1}, M.Both({k2}, {k3}), kn) : M.Both({k2}, {k3})}}
  +k2 = {{T.first({k2}, {k3}, more) : {k2}}}
  none_handed(Am.handed({des}), Dr.idle{n}(wide, high, $spot, $rest, $tail, ins, outs, grid, T.first({a1}, {b1}, k1), T.second({a1}, {b1}, k1), T.first({a2}, {b2}, k2), T.second({a2}, {b2}, k2)),
    T.second({a3}, {b3}, T.second({k2}, {k3}, more)))
'''
text = text.replace('def none_works(', late + '\ndef none_works(', 1)
text = text.replace('# ---- The law ----', '''def picked(+ts: +List<G.Tile>, $Des5, got: &f:Few -> {few_tiles(f) == ts : +List<G.Tile>}, kn: Known(ts, $des5)) -> Empty:
  (+f, e) = got
  none_works(f, $des5, (%Equal.sym(+List<G.Tile>, few_tiles(f), ts, e) : Known(_, $des5); kn))

# ---- The law ----''', 1)
text = text.replace('# NO PRINT THAT MAKES', '''def known_of(+w: Rate.Rate, +bs: +List<Rate.Rate>, d: G.Design, +h: Yes(L.legal(d, L.split(L.Request{$Gr, w, bs}, 0n)))) -> Yes(L.all_known(G.tiles_of(d), $Gr)):
  match d:
    case G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}:
      +q = {L.split(L.Request{$Gr, w, bs}, 0n) : L.Request}
      Z.left(L.all_known(ts, $Gr), G.placed($Des), Z.left(L.all_known(ts, $Gr) && G.placed($Des), L.ports_ok($Des, q) && L.supplied_ok(2n, 0n, ins, q), h))

def ended(b: Bool, +n: Nat, e: {Nat.is_le(107n, n) == b : Bool}, f: T.Le(n, 106n) -> Empty) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), f(A.succ_le_of_lt(n, 107n, A.lt_of_le_false(107n, n, e))))

def dear_go(+w: Rate.Rate, +bs: +List<Rate.Rate>, +want: U.positive(w), d: G.Design, +lg: Yes(L.legal(d, L.split(L.Request{$Gr, w, bs}, 0n))), +hand: Yes(Nat.is_lt(0n, Am.handed(d)))) -> Yes(Nat.is_le(107n, X.cost(d))):
  match d:
    case G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}:
      ended(Nat.is_le(107n, X.cost_sum(ts)), X.cost_sum(ts), {==}, le => cheap_no(w, bs, ts, $des5, want, lg, hand, le))

# NO PRINT THAT MAKES''', 1)
print(text)
