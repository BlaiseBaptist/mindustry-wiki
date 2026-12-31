"""Writes dear.src: no print that makes graphite costs less than 107.

  python3 explore/graphite/proof/dear.py > explore/graphite/proof/dear.src
"""
import re

BLOCKS = {'Node': 8, 'Large': 18, 'Conveyor': 1, 'Titanium': 3, 'Armored': 3, 'Plastanium': 3, 'Junction': 3, 'Bridge': 12, 'Phase': 32,
          'Sorter': 4, 'Inverted': 4, 'Router': 3, 'Distributor': 8, 'Overflow': 6, 'Underflow': 6, 'Unloader': 55, 'Driver': 375, 'Void': 0}
HEAD = '''import Base
import ./AnySupply.bend as S0
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorSite.bend as S
import ./FloorTouch.bend as Tc
import ./Game.bend as Game
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./PressAim.bend as Am
import ./PressLone.bend as Lo
import ./Rate.bend as Rate
import ./Timing.bend as T

@DOC

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

#= Spot = +a: Nat, +b: Nat, +u: Nat, +v: Nat
#= spot = a, b, u, v
#= Rest = +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>
#= rest = pr, ps, pt, pl
#= Tail = +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>
#= tail = rot, qs, qt, ql
#= Pr = G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}
#= Cv = G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}
#= PrN = G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}
#= CvN = G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}
#= In = +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n))
#= in = i0, i1, free
#= OutAt = Yes(B.looks_out(bd, u, v,
#= Clear = Yes(Am.clear(

'''
GEN_HEAD = HEAD.replace('@DOC', '''# A print that makes graphite costs 107 or more: for less there is one press and at most one
# conveyor, and there no press works. Written by explore/graphite/proof/cheap.py and pre.py.''')
for old, more in (('import ./FloorRoom', 'import ./FloorFine.bend as FF\nimport ./FloorFlood.bend as Fl\nimport ./FloorNeed.bend as N\nimport ./FloorRoom'), ('import ./KilnSize', 'import ./GenUp.bend as U\nimport ./KilnSize'), ('import ./PressLone.bend as Lo', 'import ./PressDear.bend as Dr\nimport ./PressLone.bend as Lo\nimport ./PressSize.bend as Sz')):
    GEN_HEAD = GEN_HEAD.replace(old, more, 1)

O = []
put = O.append

# These need what is known of the ports of one order, so there is one for each order.
PER_ORDER = '''def leads_clear(ins: +List<G.Inlet>, +k: Nat, $Pair, +ef: $Find, +hp: $InHere, +ok: Yes(L.inlets_ok(ins, Rs.graphite(), ts, bd))) -> Leds(G.leads(ins, tn, k), $PrN):
  match ins:
    case Nil{}:
      ({==}, {==})
    case Con{G.Inlet{+x, +y, +f, +item, +rate}, +r}:
      +one = {L.inlet_at(G.find(ts, 0n, x, y), Rs.graphite(), bd, x, y, f, item, rate) : Bool}
      +more = {L.inlets_ok(r, Rs.graphite(), ts, bd) : Bool}
      +l = {G.led(G.entry_kind(G.find(tn, 0n, 4n+x, 4n+y), f, rate), G.find(tn, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, f, item, rate) : G.Led}
      led_at(x, y, $pair, f, item, rate, k, G.leads(r, tn, G.next(l, k)), ef, hp(x, y, f, item, rate, R.and_l(one, more, ok)),
        leads_clear(r, G.next(l, k), $pair, ef, hp, R.and_r(one, more, ok)))

def drains_clear(outs: +List<P.Outlet>, $Pair, +ef: $Find, +hq: $OutHere, +ok: Yes(L.outlets_ok(outs, ts, bd))) -> Drn(G.drains(outs, tn), $PrN):
  match outs:
    case Nil{}:
      ({==}, {==})
    case Con{P.Outlet{+x, +y, +f}, +r}:
      +one = {L.outlet_at(G.find(ts, 0n, x, y), bd, x, y, f) : Bool}
      +more = {L.outlets_ok(r, ts, bd) : Bool}
      drain_at(x, y, $pair, f, G.drains(r, tn), ef, hq(x, y, f, R.and_l(one, more, ok)), drains_clear(r, $pair, ef, hq, R.and_r(one, more, ok)))

# The conveyor is an outlet, so it points out.
def points_out(outs: +List<P.Outlet>, $Pair, +hq: $OutHere, +some: Yes(B.some_outlet(outs)), +ok: Yes(L.outlets_ok(outs, ts, bd))) -> $OutAt rot)):
  match outs:
    case Nil{}:
      Empty.absurd($OutAt rot)), M.clash(some))
    case Con{P.Outlet{+x, +y, +f}, +r}:
      points_at(bd, u, v, rot, x, y, f, hq(x, y, f, R.and_l(L.outlet_at(G.find(ts, 0n, x, y), bd, x, y, f), L.outlets_ok(r, ts, bd), ok)))

def around_clear(+ins: +List<G.Inlet>, +outs: +List<P.Outlet>, $Pair, +ef: $Find, +hp: $InHere, +hq: $OutHere, +oi: Yes(L.inlets_ok(ins, Rs.graphite(), ts, bd)), +oo: Yes(L.outlets_ok(outs, ts, bd))) -> $Clear S.around(ins, outs, tn), $PrN)):
  +ld = {G.leads(ins, tn, G.tlen(tn)) : G.Leads}
  +dr = {G.drains(outs, tn) : G.Drains}
  +la = {leads_clear(ins, G.tlen(tn), $pair, ef, hp, oi) : Leds(ld, $PrN)}
  +dc = {drains_clear(outs, $pair, ef, hq, oo) : Drn(dr, $PrN)}
  clear_app(G.extra_of(ld), S.app(G.drain_extra(dr), S.app(G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr))), $PrN, led_extra(ld, $PrN, la),
    clear_app(G.drain_extra(dr), S.app(G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr)), $PrN, drn_extra(dr, $PrN, dc),
      clear_app(G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr), $PrN, grouped_clear(G.leads_of(ld), $PrN, led_backs(ld, $PrN, la)), drn_voids(dr, $PrN, dc))))

'''

put(HEAD.replace('@DOC', '''# In a print of one press and one conveyor no press may ever work. Written by
# explore/graphite/proof/dear.py and pre.py.''') + '''# ---- The belts outside, for any box ----

def own(bd: B.Bounds, $Spot, $Rest, $Tail, $In, +o: $OutAt rot))) -> Yes(Am.off_tile($CvN, $PrN)):
  match bd:
    case B.Bounds{+l, +d, +r, +t}:
      Lo.own_off(rot, $spot, l, d, r, t, i0, i1, pr, ps, B.shift_to(pt), B.shift_links(pl), qs, B.shift_to(qt), B.shift_links(ql), o)

def next(bd: B.Bounds, $Spot, $Rest, $In, +f: Game.Rot, +o: $OutAt f))) -> Yes(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 1n), B.back(f), None{}), $PrN)):
  match bd:
    case B.Bounds{+l, +d, +r, +t}:
      Lo.next_off(f, $spot, l, d, r, t, i0, i1, pr, ps, B.shift_to(pt), B.shift_links(pl), free, o)

def back(bd: B.Bounds, $Spot, $Rest, $In, +f: Game.Rot, +o: $OutAt f))) -> Yes(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 2n), B.back(f), None{}), $PrN)):
  match bd:
    case B.Bounds{+l, +d, +r, +t}:
      Lo.back_off(f, $spot, l, d, r, t, i0, i1, pr, ps, B.shift_to(pt), B.shift_links(pl), free, o)

def void_off(at: Game.Link, +dir: Game.Rot, +t: G.Tile) -> Yes(Am.off_tile(G.outside(G.Void{}, at, dir, None{}), t)):
  match at:
    case Game.Link{x, y}:
      {==}

# ---- Lists of tiles that hand t nothing ----

def clear_app(xs: +List<G.Tile>, +ys: +List<G.Tile>, +t: G.Tile, +x: $Clear xs, t)), +y: $Clear ys, t))) -> $Clear S.app(xs, ys), t)):
  match xs:
    case Nil{}:
      y
    case Con{+q, +r}:
      R.and_i(Am.off_tile(q, t), Am.clear(S.app(r, ys), t), R.and_l(Am.off_tile(q, t), Am.clear(r, t), x), clear_app(r, ys, t, R.and_r(Am.off_tile(q, t), Am.clear(r, t), x), y))

def keep_clear(yes: Bool, l: G.Lead, +rest: +List<G.Lead>, +one: +List<G.Lead>, +t: G.Tile, +h: $Clear G.backs(l <> one), t)), +y: $Clear G.backs(rest), t))) -> $Clear G.backs(G.keep(yes, l, rest)), t)):
  match yes l:
    case True{} G.Lead{item, entry, +at, +dir, rate}:
      +q = {G.outside(G.Conveyor{}, at, dir, None{}) : G.Tile}
      R.and_i(Am.off_tile(q, t), Am.clear(G.backs(rest), t), R.and_l(Am.off_tile(q, t), Am.clear(G.backs(one), t), h), y)
    case False{} l:
      y

def rest_clear(l: G.Lead, +r: +List<G.Lead>, +t: G.Tile, +h: $Clear G.backs(l <> r), t))) -> $Clear G.backs(r), t)):
  match l:
    case G.Lead{item, entry, +at, +dir, rate}:
      R.and_r(Am.off_tile(G.outside(G.Conveyor{}, at, dir, None{}), t), Am.clear(G.backs(r), t), h)

def group_clear(ls: +List<G.Lead>, +item: Nat, +want: Bool, +t: G.Tile, +h: $Clear G.backs(ls), t))) -> $Clear G.backs(G.group(ls, item, want)), t)):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      keep_clear(Bool.not(Bool.xor(Nat.is_eq(G.lead_item(l), item), want)), l, G.group(r, item, want), r, t, h, group_clear(r, item, want, t, rest_clear(l, r, t, h)))

def both_clear(xs: +List<G.Lead>, +ys: +List<G.Lead>, +t: G.Tile, +x: $Clear G.backs(xs), t)), +y: $Clear G.backs(ys), t))) -> $Clear G.backs(List.append(&2, G.Lead, xs, ys)), t)):
  match xs:
    case Nil{}:
      y
    case Con{G.Lead{item, entry, +at, +dir, rate}, +r}:
      +q = {G.outside(G.Conveyor{}, at, dir, None{}) : G.Tile}
      R.and_i(Am.off_tile(q, t), Am.clear(G.backs(List.append(&2, G.Lead, r, ys)), t), R.and_l(Am.off_tile(q, t), Am.clear(G.backs(r), t), x), both_clear(r, ys, t, R.and_r(Am.off_tile(q, t), Am.clear(G.backs(r), t), x), y))

def grouped_clear(+ls: +List<G.Lead>, +t: G.Tile, +h: $Clear G.backs(ls), t))) -> $Clear G.backs(G.grouped(ls)), t)):
  both_clear(G.group(ls, G.first_item(ls), True{}), G.group(ls, G.first_item(ls), False{}), t, group_clear(ls, G.first_item(ls), True{}, t, h), group_clear(ls, G.first_item(ls), False{}, t, h))

# ---- Every port is the conveyor ----

# What an inlet or outlet at (x, y) comes to.
def Here(+x: Nat, +y: Nat, +u: Nat, +v: Nat) -> Data:
  M.Both({x == u : Nat}, {y == v : Nat})

#= Cover = M.inside(x, u, 1n) && M.inside(y, v, 1n)
def same_x(+x: Nat, +y: Nat, +u: Nat, +v: Nat, h: Here(x, y, u, v)) -> {x == u : Nat}:
  (e, r) = h
  e

def same_y(+x: Nat, +y: Nat, +u: Nat, +v: Nat, h: Here(x, y, u, v)) -> {y == v : Nat}:
  (e, r) = h
  r

def one_in(+x: Nat, +u: Nat, +h: Yes(M.inside(x, u, 1n))) -> {x == u : Nat}:
  A.le_antisym(x, u, @lin{x <= u | 1 + x <= u + 1 : A.succ_le_of_lt(x, Nat.add(u, 1n), R.and_r(Nat.is_le(u, x), Nat.is_lt(x, Nat.add(u, 1n)), h))}, R.and_l(Nat.is_le(u, x), Nat.is_lt(x, Nat.add(u, 1n)), h))

def here(+x: Nat, +y: Nat, +u: Nat, +v: Nat, +h: Yes($Cover)) -> Here(x, y, u, v):
  (one_in(x, u, R.and_l(M.inside(x, u, 1n), M.inside(y, v, 1n), h)), one_in(y, v, R.and_r(M.inside(x, u, 1n), M.inside(y, v, 1n), h)))

def placed(+x: Nat, +y: Nat, +u: Nat, +v: Nat, -F: Data, got: M.Both(Yes($Cover), F)) -> M.Both(Here(x, y, u, v), F):
  (+c, more) = got
  (here(x, y, u, v, c), more)

def self_in(+u: Nat) -> Yes(M.inside(u, u, 1n)):
  Z.both(Nat.is_le(u, u), Nat.is_lt(u, Nat.add(u, 1n)), A.le_refl(u), A.lt_of_succ_le(u, Nat.add(u, 1n), @lin{1 + u <= u + 1}))

#= InFacts = M.Both(Here(x, y, u, v), Yes(B.looks_out(bd, x, y, f)))
#= OutFacts = M.Both(Here(x, y, u, v), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f))))
#= Find = {G.find(tn, 0n, 4n+u, 4n+v) == Some{G.Spot{i, $CvN}} : Maybe<&2, G.Spot>}
#= Pair = +ts: +List<G.Tile>, +tn: +List<G.Tile>, +i: Nat, +bd: B.Bounds, $Spot, $Rest, $Tail, $In
#= pair = ts, tn, i, bd, $spot, $rest, $tail, $in

# ---- What the inlets add ----

#= Led = M.Both($Clear G.extra_of(ld), $PrN)), $Clear G.backs(G.leads_of(ld)), $PrN)))
#= LedOf = M.Both($Clear G.extra_of(_), $PrN)), $Clear G.backs(G.leads_of(_)), $PrN)))
def Leds(ld: G.Leads, +t: G.Tile) -> Data:
  match ld:
    case G.Leads{+es, +ls, gs}:
      M.Both($Clear es, t)), $Clear G.backs(ls), t)))

def one_led(al: Bool, rest: G.Leads, +i: Nat, +k: Nat, +bd: B.Bounds, $Spot, $Rest, $Tail, $In, +f: Game.Rot, +item: Nat, +rate: Rate.Rate, +o: $OutAt f)), h: Leds(rest, $PrN)) ->
    Leds(G.join(G.led(G.belt_entry(al, G.Conveyor{}), Some{G.Spot{i, $CvN}}, k, 4n+u, 4n+v, f, item, rate), k, rest), $PrN):
  match al rest:
    case True{} G.Leads{+es, +ls, gs}:
      (h1, h2) = h
      (h1, R.and_i(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 1n), B.back(f), None{}), $PrN), Am.clear(G.backs(ls), $PrN), next(bd, $spot, $rest, $in, f, o), h2))
    case False{} G.Leads{+es, +ls, gs}:
      (h1, h2) = h
      (R.and_i(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 1n), B.back(f), None{}), $PrN), Am.clear(es, $PrN), next(bd, $spot, $rest, $in, f, o), h1),
        R.and_i(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 2n), B.back(f), None{}), $PrN), Am.clear(G.backs(ls), $PrN), back(bd, $spot, $rest, $in, f, o), h2))

#= LedAt = Leds(G.join(G.led(G.entry_kind(FIND, f, rate), FIND, k, 4n+PX, 4n+PY, f, item, rate), k, rest), $PrN)
def led_at(+x: Nat, +y: Nat, $Pair, +f: Game.Rot, +item: Nat, +rate: Rate.Rate, +k: Nat, +rest: G.Leads, +ef: $Find, facts: $InFacts, h: Leds(rest, $PrN)) ->
    @LED(G.find(tn, 0n, 4n+x, 4n+y);x;y):
  (+w, +lo) = facts
  +ex = {same_x(x, y, u, v, w) : {x == u : Nat}}
  +ey = {same_y(x, y, u, v, w) : {y == v : Nat}}
  +o = {(%ex : Yes(B.looks_out(bd, _, v, f)); (%ey : Yes(B.looks_out(bd, x, _, f)); lo)) : $OutAt f))}
  %Equal.sym(Nat, x, u, ex) : @LED(G.find(tn, 0n, 4n+_, 4n+y);_;y)
  %Equal.sym(Nat, y, v, ey) : @LED(G.find(tn, 0n, 4n+u, 4n+_);u;_)
  %Equal.sym(Maybe<&2, G.Spot>, G.find(tn, 0n, 4n+u, 4n+v), Some{G.Spot{i, $CvN}}, ef) : @LED(_;u;v)
  one_led(P.same_rot(rot, B.back(f)), rest, i, k, bd, $spot, $rest, $tail, $in, f, item, rate, o, h)

# ---- What the outlets add ----

def Drn(dr: G.Drains, +t: G.Tile) -> Data:
  match dr:
    case G.Drains{+es, +vs}:
      M.Both($Clear es, t)), $Clear vs, t)))

def one_drain(s: Bool, +hs: Yes(s), +x: Nat, +y: Nat, +f: Game.Rot, rest: G.Drains, +t: G.Tile, h: Drn(rest, t)) -> Drn(G.drain(s, x, y, f, rest), t):
  match s rest:
    case True{} G.Drains{+es, +vs}:
      (h1, h2) = h
      (h1, R.and_i(Am.off_tile(G.outside(G.Void{}, B.ahead(x, y, f, 1n), f, None{}), t), Am.clear(vs, t), void_off(B.ahead(x, y, f, 1n), f, t), h2))
    case False{} rest:
      Empty.absurd(Drn(G.drain(False{}, x, y, f, rest), t), M.clash(hs))

def drain_at(+x: Nat, +y: Nat, $Pair, +f: Game.Rot, +rest: G.Drains, +ef: $Find, facts: $OutFacts, h: Drn(rest, $PrN)) ->
    Drn(G.drain(G.faces_out(G.find(tn, 0n, 4n+x, 4n+y), f), 4n+x, 4n+y, f, rest), $PrN):
  (+w, +more) = facts
  +lo = {T.first(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)), more) : Yes(B.looks_out(bd, x, y, f))}
  +sr = {T.second(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)), more) : Yes(P.same_rot(rot, f))}
  +ex = {same_x(x, y, u, v, w) : {x == u : Nat}}
  +ey = {same_y(x, y, u, v, w) : {y == v : Nat}}
  one_drain(G.faces_out(G.find(tn, 0n, 4n+x, 4n+y), f),
    (%Equal.sym(Nat, x, u, ex) : Yes(G.faces_out(G.find(tn, 0n, 4n+_, 4n+y), f));
      %Equal.sym(Nat, y, v, ey) : Yes(G.faces_out(G.find(tn, 0n, 4n+u, 4n+_), f))
      %Equal.sym(Maybe<&2, G.Spot>, G.find(tn, 0n, 4n+u, 4n+v), Some{G.Spot{i, $CvN}}, ef) : Yes(G.faces_out(_, f))
      sr), 4n+x, 4n+y, f, rest, $PrN, h)

def rot_is(a: Game.Rot, b: Game.Rot, h: Yes(P.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:''')
R4 = ['East', 'North', 'West', 'South']
for x in R4:
    for y in R4:
        put(f'    case Game.{x}{{}} Game.{y}{{}}:\n      ' + ('{==}' if x == y else f'Empty.absurd({{Game.{x}{{}} == Game.{y}{{}} : Game.Rot}}, M.clash(h))'))
put('''
def points_at(+bd: B.Bounds, +u: Nat, +v: Nat, +rot: Game.Rot, +x: Nat, +y: Nat, +f: Game.Rot, facts: $OutFacts) -> $OutAt rot)):
  (+w, +more) = facts
  +lo = {T.first(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)), more) : Yes(B.looks_out(bd, x, y, f))}
  +sr = {T.second(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)), more) : Yes(P.same_rot(rot, f))}
  +ex = {same_x(x, y, u, v, w) : {x == u : Nat}}
  +ey = {same_y(x, y, u, v, w) : {y == v : Nat}}
  %Equal.sym(Game.Rot, rot, f, rot_is(rot, f, sr)) : $OutAt _))
  %ex : Yes(B.looks_out(bd, _, v, f))
  %ey : Yes(B.looks_out(bd, x, _, f))
  lo

def led_extra(ld: G.Leads, +t: G.Tile, h: Leds(ld, t)) -> $Clear G.extra_of(ld), t)):
  match ld:
    case G.Leads{+es, +ls, gs}:
      (h1, h2) = h
      h1

def led_backs(ld: G.Leads, +t: G.Tile, h: Leds(ld, t)) -> $Clear G.backs(G.leads_of(ld)), t)):
  match ld:
    case G.Leads{+es, +ls, gs}:
      (h1, h2) = h
      h2

def drn_extra(dr: G.Drains, +t: G.Tile, h: Drn(dr, t)) -> $Clear G.drain_extra(dr), t)):
  match dr:
    case G.Drains{+es, +vs}:
      (h1, h2) = h
      h1

def drn_voids(dr: G.Drains, +t: G.Tile, h: Drn(dr, t)) -> $Clear G.voids_of(dr), t)):
  match dr:
    case G.Drains{+es, +vs}:
      (h1, h2) = h
      h2

# ---- The two orders ----

#= PC = M.inside(x, a, 2n) && M.inside(y, b, 2n)
''')
PER = []
for n, order in ((0, ('Pr', 'Cv')), (1, ('Cv', 'Pr'))):
    ts = f'[${order[0]}, ${order[1]}]'
    tn = f'[${order[0]}N, ${order[1]}N]'
    ic, ip = (1, 0) if n == 0 else (0, 1)
    if n == 0:
        hit = 'G.hit(p, 0n, $Pr, z => G.hit(c, 1n, $Cv, zz => None{}))'
        order2 = 'p c'
    else:
        hit = 'G.hit(c, 0n, $Cv, z => G.hit(p, 1n, $Pr, zz => None{}))'
    Sg = '$Spot, $Rest, $Tail'
    sg = '$spot, $rest, $tail'
    for kind, call, facts in (('in', f'L.inlet_at({hit}, Rs.graphite(), bd, x, y, f, item, rate)', 'Yes(B.looks_out(bd, x, y, f))'),
                              ('out', f'L.outlet_at({hit}, bd, x, y, f)', 'M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)))')):
        extra = ', +item: Nat, +rate: Rate.Rate' if kind == 'in' else ''
        put(f'def {kind}_pick{n}(p: Bool, c: Bool, +bd: B.Bounds, {Sg}, +x: Nat, +y: Nat, +f: Game.Rot{extra}, +h: Yes({call})) -> M.Both(Yes(c), {facts}):')
        put('  match p c:')
        look = 'B.looks_out(bd, x, y, f)'
        if kind == 'in':
            good = f'({{==}}, R.and_l({look}, L.is_input(Rs.graphite(), item) && Rate.is_le(rate, L.carries(G.Conveyor{{}})), h))'
        else:
            good = f'({{==}}, (R.and_l({look}, P.same_rot(rot, f), h), R.and_r({look}, P.same_rot(rot, f), h)))'
        for p in ('True', 'False'):
            for c in ('True', 'False'):
                sees = ('Cv' if c == 'True' else 'Pr' if p == 'True' else None) if n == 1 else ('Pr' if p == 'True' else 'Cv' if c == 'True' else None)
                put(f'    case {p}{{}} {c}{{}}:')
                put('      ' + (good if sees == 'Cv' else f'Empty.absurd(M.Both(Yes({c}{{}}), {facts}), M.clash(h))'))
        put('')
        args = ', +item: Nat, +rate: Rate.Rate' if kind == 'in' else ''
        full = f'L.inlet_at(G.find({ts}, 0n, x, y), Rs.graphite(), bd, x, y, f, item, rate)' if kind == 'in' else f'L.outlet_at(G.find({ts}, 0n, x, y), bd, x, y, f)'
        put(f'def {kind}_here{n}(+bd: B.Bounds, {Sg}, +x: Nat, +y: Nat, +f: Game.Rot{args}, +h: Yes({full})) -> ${"In" if kind == "in" else "Out"}Facts:')
        put(f'  placed(x, y, u, v, {facts}, {kind}_pick{n}($PC, $Cover, bd, {sg}, x, y, f{", item, rate" if kind == "in" else ""}, h))\n')
    # found
    t = PER_ORDER.replace(', +hp: $InHere', '').replace(', +hq: $OutHere', '').replace(', ef, hp, hq,', ', ef,').replace(', ef, hp,', ', ef,').replace(', ef, hq,', ', ef,')
    t = t.replace('hp(x', f'in_here{n}(bd, $spot, $rest, $tail, x').replace('hq(x', f'out_here{n}(bd, $spot, $rest, $tail, x').replace('$Pair', '+bd: B.Bounds, $Spot, $Rest, $Tail, $In')
    for w in ('leads_clear', 'drains_clear', 'points_out', 'around_clear'):
        t = re.sub(w + r'\(', w + str(n) + '(', t)
    # Only led_at and drain_at take the two lists.
    t = re.sub(r'((?:led_at|drain_at)\(x, y, )\$pair', r'\1TS, TN, IC, bd, $spot, $rest, $tail, $in', t).replace('$pair', 'bd, $spot, $rest, $tail, $in').replace('$Find', f'$Find{n}')
    t = re.sub(r'\bts\b', lambda m: ts, t)
    t = re.sub(r'\btn\b', lambda m: tn, t).replace('TS', ts).replace('TN', tn).replace('IC', f'{ic}n')
    PER.append(t)
    put(f'def found{n}({Sg}, +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n))) -> {{G.find({tn}, 0n, 4n+u, 4n+v) == Some{{G.Spot{{{ic}n, $CvN}}}} : Maybe<&2, G.Spot>}}:')
    cov = 'M.inside(u, u, 1n) && M.inside(v, v, 1n)'
    if n == 0:
        put(f'  %Equal.sym(Bool, M.inside(u, a, 2n) && M.inside(v, b, 2n), False{{}}, free) : {{G.hit(_, 0n, $PrN, z => G.find([$CvN], 1n, 4n+u, 4n+v)) == Some{{G.Spot{{1n, $CvN}}}} : Maybe<&2, G.Spot>}}')
        put(f'  %Equal.sym(Bool, {cov}, True{{}}, Z.both(M.inside(u, u, 1n), M.inside(v, v, 1n), self_in(u), self_in(v))) : {{G.hit(_, 1n, $CvN, z => None{{}}) == Some{{G.Spot{{1n, $CvN}}}} : Maybe<&2, G.Spot>}}')
    else:
        put(f'  %Equal.sym(Bool, {cov}, True{{}}, Z.both(M.inside(u, u, 1n), M.inside(v, v, 1n), self_in(u), self_in(v))) : {{G.hit(_, 0n, $CvN, z => G.find([$PrN], 1n, 4n+u, 4n+v)) == Some{{G.Spot{{0n, $CvN}}}} : Maybe<&2, G.Spot>}}')
    put('  {==}\n')
    same = 'Nat.is_eq(a, a) && Nat.is_eq(b, b)'
    refl = 'Z.both(Nat.is_eq(a, a), Nat.is_eq(b, b), A.is_eq_refl(a), A.is_eq_refl(b))'
    put(PER.pop())
    put(f'def stands{n}({Sg}) -> Yes(Z.stands({ts}, a, b)):\n  Z.or_a({same}, False{{}}, {refl})\n')
    put(f'def port{n}({Sg}) -> Yes(Z.has(2n, {ts}, u, v)):\n  Z.or_a({cov}, False{{}}, Z.both(M.inside(u, u, 1n), M.inside(v, v, 1n), self_in(u), self_in(v)))\n')
    bd = f'L.bounds({ts})'
    first, second = ('Am.off_tile($CvN, $PrN)', 'own') if n == 0 else ('', '')
    ex = f'S.around(ins, outs, {tn})'
    put(f'# No press works in the print {" + ".join({"Pr": "press", "Cv": "conveyor"}[o] for o in order)}.')
    put(f'''def idle{n}(+wide: Nat, +high: Nat, {Sg}, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +ap: Yes(G.apart({tn})), +some: Yes(B.some_outlet(outs)),
  +oi: Yes(L.inlets_ok(ins, Rs.graphite(), {ts}, {bd})), +oo: Yes(L.outlets_ok(outs, {ts}, {bd}))) -> {{Am.handed(G.Design{{G.Layout{{wide, high, {ts}}}, ins, outs, grid}}) == 0n : Nat}}:
  +bd = {{{bd} : B.Bounds}}
  +k = {{stands{n}({sg}) : Yes(Z.stands({ts}, a, b))}}
  +i0 = {{Z.in_box(0n, {ts}, a, b, Z.under({ts}, a, b, a, b, k, Z.both(M.inside(a, a, 2n), M.inside(b, b, 2n), Z.first_in(a), Z.first_in(b)))) : Yes(Z.cell_in(bd, a, b))}}
  +i1 = {{Z.in_box(0n, {ts}, 1n+a, 1n+b, Z.under({ts}, a, b, 1n+a, 1n+b, k, Z.both(M.inside(1n+a, a, 2n), M.inside(1n+b, b, 2n), Z.corner_in(a), Z.corner_in(b)))) : Yes(Z.cell_in(bd, 1n+a, 1n+b))}}
  +free = {{M.snd(Yes(Z.cell_in(bd, u, v)), M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), Z.site_at(2n, {ts}, a, b, u, v, ap, {{==}}, {{==}}, k, port{n}({sg}))) : M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n))}}
  +ef = {{found{n}({sg}, free) : $Find{n}}}
  +ow = {{own(bd, {sg}, $in, points_out{n}(outs, bd, {sg}, $in, some, oo)) : Yes(Am.off_tile($CvN, $PrN))}}
  +ar = {{around_clear{n}(ins, outs, bd, {sg}, $in, ef, oi, oo) : $Clear {ex}, $PrN))}}
  %Equal.sym(Bool, Am.clear(S.app({tn}, {ex}), $PrN), True{{}}, R.and_i(Am.off_tile($CvN, $PrN), Am.clear({ex}, $PrN), ow, ar)) : {{@FED{n} == 0n : Nat}}
  {{==}}
''')
text = '\n'.join(O)
for n, (ts, tn, ic) in enumerate((('[$Pr, $Cv]', '[$PrN, $CvN]', 1), ('[$Cv, $Pr]', '[$CvN, $PrN]', 0))):
    fi = '{G.find(%s, 0n, 4n+u, 4n+v) == Some{G.Spot{%dn, $CvN}} : Maybe<&2, G.Spot>}' % (tn, ic)
    text = text.replace(f'$Find{n}', fi)
    one = 'R.bit(Bool.and(True{}, Bool.not(_)))'
    text = text.replace(f'@FED{n}', f'Nat.add({one}, 0n)' if n == 1 else f'Nat.add({one}, 0n)')
text = re.sub(r'@LED\((.*);(\w+);(\w+)\)', lambda m: 'Leds(G.join(G.led(G.entry_kind(%s, f, rate), %s, k, 4n+%s, 4n+%s, f, item, rate), k, rest), $PrN)' % (m[1], m[1], m[2], m[3]), text)
if __name__ == '__main__':
    print(text)
