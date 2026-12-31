"""Writes made2.src: the compiled 5x2 for two graphite presses, for every order of neighbours.

  python3 explore/graphite/proof/made2.py > explore/graphite/proof/made2.src
"""
two = [('Fo.T12{}',), ('Fo.T21{}',)]


def cases(ind):
    """All 24 orders: match k, then its Three, then its Two; each by {==}."""
    out = [f'{ind}match k:']
    for a in range(1, 5):
        out.append(f'{ind}  case K{a}{{h}}:')
        out.append(f'{ind}    match h:')
        for b in range(1, 4):
            out.append(f'{ind}      case Fo.H{b}{{o}}:')
            out.append(f'{ind}        match o:')
            for c in ('T12', 'T21'):
                out += [f'{ind}          case Fo.{c}{{}}:', f'{ind}            {{==}}']
    return '\n'.join(out)


def lift(i, first, others):
    return f'''def lift{i}(+r: +List<Nat>, $Ws, p: &k:Fo.Three -> {{B.permute(r, [{others}]) == Fo.three(k, {others}) : +List<B.Way>}}) -> &k:Four -> {{{first} <> B.permute(r, [{others}]) == orders(k, x, y, z, w) : +List<B.Way>}}:
  (+k, e) = p
  (K{i}{{k}}, (%Equal.sym(+List<B.Way>, B.permute(r, [{others}]), Fo.three(k, {others}), e) : {{{first} <> _ == {first} <> Fo.three(k, {others}) : +List<B.Way>}}
    {{==}}))

'''


ROWS = [('x', 'y, z, w'), ('y', 'x, z, w'), ('z', 'x, y, w'), ('w', 'x, y, z')]
WS = 'way(0n, Game.West{}), way(1n, Game.East{}), way(3n, Game.South{}), way(4n, Game.North{})'
WB = 'way(0n, Game.West{}), way(1n, Game.East{}), way(2n, Game.North{}), way(6n, Game.South{})'

print('''#include pair3.inc
import ./FourRuns.bend as Fo
import ./GenLaw.bend as GL
import ./GenUp.bend as Up
import ./Ports.bend as Po
import ./PressAny2.bend as An
import ./Rate.bend as R

# The compiled 5x2 for two graphite presses, for every order of neighbours. Written by
# explore/graphite/proof/made2.py and pre.py.

# ---- Four neighbours in any order ----

#= Ws = +x: B.Way, +y: B.Way, +z: B.Way, +w: B.Way
type Four is Data:
  K1{h: Fo.Three}
  K2{h: Fo.Three}
  K3{h: Fo.Three}
  K4{h: Fo.Three}

def orders(k: Four, $Ws) -> +List<B.Way>:
  match k:''')
for i, (f, o) in enumerate(ROWS):
    print(f'    case K{i+1}{{h}}:\n      {f} <> Fo.three(h, {o})')
print()
for i, (f, o) in enumerate(ROWS):
    print(lift(i + 1, f, o), end='')
print('''def permute_four(cs: +List<Nat>, $Ws) -> &k:Four -> {B.permute(cs, [x, y, z, w]) == orders(k, x, y, z, w) : +List<B.Way>}:
  match cs:
    case Nil{}:
      (K1{Fo.H1{Fo.T12{}}}, {==})''')
for i, (f, o) in enumerate(ROWS):
    pat = f'{i}n' if i < 3 else '3n+c'
    print(f'    case Con{{{pat}, +r}}:\n      lift{i+1}(r, x, y, z, w, Fo.permute_three(r, {o}))')
print('''
def four_by(+cs: +List<Nat>, $Ws, +r: B.Four, all: @k:Four -> {B.four(orders(k, x, y, z, w)) == r : B.Four},
  p: &k:Four -> {B.permute(cs, [x, y, z, w]) == orders(k, x, y, z, w) : +List<B.Way>}) -> {B.four(B.permute(cs, [x, y, z, w])) == r : B.Four}:
  (k, e) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [x, y, z, w]), orders(k, x, y, z, w), e) : {B.four(_) == r : B.Four}
  all(k)

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def sorter_sees(k: Four) -> {B.four(orders(k, ''' + WS + ''')) == Q.around() : B.Four}:
''' + cases('  ') + '''

def under() -> B.Four:
  B.Four{Some{1n}, Some{2n}, Some{0n}, Some{6n}}

def belt_sees(k: Four) -> {B.four(orders(k, ''' + WB + ''')) == under() : B.Four}:
''' + cases('  ') + '''

# ---- The print ----

def tile(b: G.Block, x: Nat, y: Nat, r: Game.Rot, item: Maybe<&2, Nat>) -> G.Tile:
  G.Tile{b, x, y, r, item, None{}, []}

# A press on each side. Between them, above, a sorter set to graphite that shares
# out the coal from the north; below it the belt that takes graphite out to the south.
def print() -> Up.Print:
  Up.Print{10n, 215n, G.Design{G.Layout{5n, 2n, [tile(G.Factory{Rs.graphite_press()}, 0n, 0n, Game.East{}, None{}), tile(G.Factory{Rs.graphite_press()}, 3n, 0n, Game.East{}, None{}),
    tile(G.Sorter{}, 2n, 1n, Game.East{}, Some{0n}), tile(G.Conveyor{}, 2n, 0n, Game.South{}, None{})]},
    [G.Inlet{2n, 1n, Game.North{}, 1n, R.Rate{8n, 2n}}], [Po.Outlet{2n, 0n, Game.South{}}], []}}

def places() -> +List<G.Tile>:
  [tile(G.Factory{Rs.graphite_press()}, 4n, 4n, Game.East{}, None{}), tile(G.Factory{Rs.graphite_press()}, 7n, 4n, Game.East{}, None{}), tile(G.Sorter{}, 6n, 5n, Game.East{}, Some{0n}), tile(G.Conveyor{}, 6n, 4n, Game.South{}, None{}),
    tile(G.Titanium{}, 6n, 6n, Game.South{}, None{}), tile(G.Conveyor{}, 6n, 7n, Game.South{}, None{}), tile(G.Void{}, 6n, 3n, Game.South{}, None{})]

def track(+s: U32, +f: Maybe<&2, Nat>) -> G.Part:
  G.Track{s, False{}, Game.South{}, f, G.belt_facing(G.tile_at(places(), f), Game.South{})}

def first() -> St:
  St{0n, 0n, 0, 0n, 0n, 0n, 0, 0n, False{}, P.R0{}, M.one(), 0n, P.R0{}, M.one(), 0n, 0n, 0n}

def dawn() -> G.State:
  An.state(first(), [6n, 5n, 4n, 3n, 1n, 0n], 0n, 0n, False{})

#= Feeds = [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}]
#= Rn = +n: Nat, +d: Nat
def live(+t: M.Timing, +w0: +List<B.Way>, +w1: +List<B.Way>, +fo: B.Four, +fb: B.Four, +f4: Maybe<&2, Nat>, +f5: Maybe<&2, Nat>, $Rn) -> G.Live:
  G.Live{G.Plant{[G.oven(t, Rs.graphite_press(), False{}, w0), G.oven(t, Rs.graphite_press(), False{}, w1), G.Gate{B.Sort{}, Some{0n}, fo}, track(18790482, B.pick4(fb, Game.South{})), track(43003360, f4), track(18790482, f5), G.Sink{0n}],
    $Feeds, 0n}, dawn()}

def ready(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, $Rn) -> G.Live:
  G.Live{G.Plant{parts(t, oa, ob, 18790482, 43003360, Some{4n}, True{}), $Feeds, 0n}, dawn()}

#= Begin = Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, B.Luck{os, us})
#= Os = +os: +List<B.Row>, +us: +List<B.Row>
#= Row = B.row_at(os,
#= Near0 = way(2n, Game.East{}), way(3n, Game.East{})
#= Near1 = way(2n, Game.West{}), way(3n, Game.West{})
#= W0 = B.permute($Row 0n), [$Near0])
#= W1 = B.permute($Row 1n), [$Near1])
#= FO = B.four(B.permute($Row 2n), [@WS]))
#= FB = B.four(B.permute($Row 3n), [@WB]))
#= F4 = B.pick4(B.four(B.permute($Row 4n), [way(2n, Game.South{}), way(5n, Game.North{})])), Game.South{})
#= F5 = B.pick4(B.four(B.permute($Row 5n), [way(4n, Game.South{})])), Game.South{})
def begins(+t: M.Timing, $Os, $Rn) -> {live(t, $W0, $W1, $FO, $FB, $F4, $F5, n, d) == $Begin : G.Live}:
  {==}

def front4(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, way(2n, Game.South{}), way(5n, Game.North{}))), Game.South{}) == Some{2n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def front5(+cs: +List<Nat>) -> {B.pick4(B.four(B.permute(cs, [way(4n, Game.South{})])), Game.South{}) == Some{4n} : Maybe<&2, Nat>}:
  %Equal.sym(+List<B.Way>, B.permute(cs, [way(4n, Game.South{})]), [way(4n, Game.South{})], Fo.permute_one(cs, way(4n, Game.South{}))) : {B.pick4(B.four(_), Game.South{}) == Some{4n} : Maybe<&2, Nat>}
  {==}

def order(o: Fo.Two) -> P.Order2:
  match o:
    case Fo.T12{}:
      P.T12{}
    case Fo.T21{}:
      P.T21{}

#= Plain = Q.around(), under(), Some{2n}, Some{4n}, n, d)
def ready_is(t: M.Timing, oa: Fo.Two, ob: Fo.Two, $Rn) -> {ready(t, order(oa), order(ob), n, d) == live(t, Fo.two(oa, $Near0), Fo.two(ob, $Near1), $Plain : G.Live}:
  match t oa ob:
@EIGHT
#= Is = == live(t, w0, w1, fo, fb, f4, f5, n, d) : G.Live}
def set_live(+t: M.Timing, +w0: +List<B.Way>, +v0: +List<B.Way>, +w1: +List<B.Way>, +v1: +List<B.Way>, +fo: B.Four, +fb: B.Four, +f4: Maybe<&2, Nat>, +f5: Maybe<&2, Nat>, $Rn,
  e0: {w0 == v0 : +List<B.Way>}, e1: {w1 == v1 : +List<B.Way>}, e2: {fo == Q.around() : B.Four}, e3: {fb == under() : B.Four}, e4: {f4 == Some{2n} : Maybe<&2, Nat>}, e5: {f5 == Some{4n} : Maybe<&2, Nat>}) ->
    {live(t, v0, v1, $Plain $Is:
  %e0 : {live(t, _, v1, $Plain $Is
  %e1 : {live(t, w0, _, $Plain $Is
  %e2 : {live(t, w0, w1, _, under(), Some{2n}, Some{4n}, n, d) $Is
  %e3 : {live(t, w0, w1, fo, _, Some{2n}, Some{4n}, n, d) $Is
  %e4 : {live(t, w0, w1, fo, fb, _, Some{4n}, n, d) $Is
  %e5 : {live(t, w0, w1, fo, fb, f4, _, n, d) $Is
  {==}

#= Ready = &oa:P.Order2 -> &ob:P.Order2 -> {ready(t, oa, ob, n, d) ==
def begins_at(+t: M.Timing, $Os, $Rn, p: &o:Fo.Two -> {$W0 == Fo.two(o, $Near0) : +List<B.Way>}, q: &o:Fo.Two -> {$W1 == Fo.two(o, $Near1) : +List<B.Way>}) -> $Ready $Begin : G.Live}:
  (+oa, e0) = p
  (+ob, e1) = q
  +v0 = {Fo.two(oa, $Near0) : +List<B.Way>}
  +v1 = {Fo.two(ob, $Near1) : +List<B.Way>}
  (order(oa), (order(ob), Equal.trans(G.Live, ready(t, order(oa), order(ob), n, d), live(t, v0, v1, $Plain, $Begin, ready_is(t, oa, ob, n, d),
    Equal.trans(G.Live, live(t, v0, v1, $Plain, live(t, $W0, $W1, $FO, $FB, $F4, $F5, n, d), $Begin,
      set_live(t, $W0, v0, $W1, v1, $FO, $FB, $F4, $F5, n, d, e0, e1,
        four_by($Row 2n), @WS, Q.around(), k => sorter_sees(k), permute_four($Row 2n), @WS)),
        four_by($Row 3n), @WB, under(), k => belt_sees(k), permute_four($Row 3n), @WB)),
        Fo.front_two($Row 4n), way(2n, Game.South{}), way(5n, Game.North{}), Game.South{}, Some{2n}, k => front4(k)), front5($Row 5n))),
      begins(t, os, us, n, d)))))

def begins_ready(+t: M.Timing, l: B.Luck, $Rn) -> $Ready Up.begin(Rs.graphite(), print(), [R.Rate{n, d}], t, l) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      begins_at(t, os, us, n, d, Fo.permute_two($Row 0n), $Near0), Fo.permute_two($Row 1n), $Near1))'''
      .replace('@WS', WS).replace('@WB', WB)
      .replace('@EIGHT', ''.join(f'    case M.{t}{{}} Fo.{a}{{}} Fo.{b}{{}}:\n      {{==}}\n' for t in ('Float', 'Nominal') for a in ('T12', 'T21') for b in ('T12', 'T21'))))
