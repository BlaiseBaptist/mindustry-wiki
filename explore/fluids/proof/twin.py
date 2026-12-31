"""Prints the files about two centrifuges or cultivators at one belt, from those about
one maker (podclock.py, podtick.src, podany.src):

  python3 explore/fluids/proof/twin.py clock|tick|any > explore/fluids/proof/twinclock.src

After a craft the belt holds two items; 25 ticks later it is empty."""
import io, contextlib, os, sys
here = os.path.dirname(os.path.abspath(__file__))
read = lambda n: open(os.path.join(here, n)).read()
SOON = 25
# Where the two items are i ticks after a craft (computed with GenBlocks.step, checked by going_on).
FRONT = [287225952 + 18790496 * (i > 0) + 18790496 * max(0, i - 1) for i in range(14)]
BACK = [268435456] * 11 + [279173056 + 18790464 * 0, 297963520, 316754016]
LAST = [335544512 + 18790496 * i for i in range(11)]


def swap(s, *pairs):
    for a, b in pairs:
        assert a in s, a
        s = s.replace(a, b)
    return s


def between(s, a, b):
    """The text from a up to b."""
    i = s.index(a)
    return s[i:s.index(b, i)]


def clock():
    src = swap(read('podclock.py'), ('SOON = 14', f'SOON = {SOON}'))
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        exec(compile(src, 'podclock.py', 'exec'), {'__file__': os.path.join(here, 'podclock.py'), '__name__': 'x'})
    return swap(out.getvalue(), ('  14n\n', f'  {SOON}n\n'), ('explore/fluids/proof/podclock.py', 'explore/fluids/proof/twin.py'),
                ('# The clocks of the makers that take no item: the coal', '# FluidPodClock with a longer pause after a craft, for two makers at one belt.\n# The clocks of the makers that take no item: the coal'),
                ('an item is off the belt by then', 'two items are off the belt by then'))


BOOLS = ('True{}', 'False{}')


def tick():
    pod = read('podtick.src')
    s = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidTwinClock.bend as C
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PressClock.bend as K
import ./Timing.bend as T

# One tick of the print with two makers that take no item (coal centrifuges,
# cultivators) on both sides of a conveyor that takes their items out. They start
# together, so they are always at the same point of their craft and give their items
# in the same tick. The belt takes both at once; the first leaves after 14 ticks, the
# second after 25, and no craft ends within 25 of the one before.
# Written by explore/fluids/proof/twin.py and pre.py; as FluidPodTick.

'''
    s += between(pod, 'def name(z', 'def near()')
    s += f'''def near_a() -> +List<B.Way>:
  [B.Way{{2n, Game.East{{}}}}]

def near_b() -> +List<B.Way>:
  [B.Way{{2n, Game.West{{}}}}]

def parts(+z: C.Pod) -> +List<G.Part>:
  [G.Oven{{True{{}}, True{{}}, C.gain(z), C.full(z), near_a()}}, G.Oven{{True{{}}, True{{}}, C.gain(z), C.full(z), near_b()}}, G.Track{{18790482, False{{}}, Game.North{{}}, Some{{4n}}, False{{}}}}, G.Fixed{{}}, G.Sink{{0n}}]

# The belt: the items i ticks after a craft, empty for nap ticks, or asleep.
type Ph is Data:
  On{{i: Nat}}
  Off{{nap: Nat}}
  Asleep{{}}

# The front item and the one behind it, for the first 14 ticks; then the one that is left.
def front() -> +List<U32>:
  {FRONT}

def back() -> +List<U32>:
  {BACK}

def last() -> +List<U32>:
  {LAST}

def laid(i: Nat) -> G.Cell:
  match i:
''' + ''.join(f'    case {i}n:\n      G.Belt{{G.Two{{0n, {FRONT[i]}, 0n, {BACK[i]}}}, {BACK[i]}, 0n}}\n' for i in range(14)) + '''    case 14n++k:
      G.Belt{G.One{0n, K.at(last(), k)}, K.at(last(), k), 0n}

def belt(ph: Ph) -> G.Cell:
  match ph:
    case On{i}:
      laid(i)
    case Off{nap}:
      G.Belt{G.Empty{}, M.one(), nap}
    case Asleep{}:
      G.Belt{G.Empty{}, M.one(), 60n}

# Once the belt has slept its turn comes last.
def row(woke: Bool) -> +List<Nat>:
  match woke:
    case False{}:
      [0n, 1n, 2n, 4n]
    case True{}:
      [0n, 1n, 4n, 2n]

def order(ph: Ph, woke: Bool) -> +List<Nat>:
  match ph:
    case On{i}:
      row(woke)
    case Off{nap}:
      row(woke)
    case Asleep{}:
      [0n, 1n, 4n]

# p: the first maker's progress, q: the second's.
def pair(+z: C.Pod, +p: U32, +q: U32, +j: Nat, +k: Nat, b: G.Cell) -> +List<G.Cell>:
  [G.Craft{maker(z), [0n], p, j}, G.Craft{maker(z), [0n], q, k}, b, G.Still{}, G.Still{}]

def cells(+z: C.Pod, +p: U32, +turn: Bool, ph: Ph) -> +List<G.Cell>:
  pair(z, p, p, M.ones(turn), M.ones(turn), belt(ph))

'''.replace(f'def front() -> +List<U32>:\n  {FRONT}\n\ndef back() -> +List<U32>:\n  {BACK}\n\n', '')
    s = s.replace(f'def front() -> +List<U32>:\n  {FRONT}\n\ndef back() -> +List<U32>:\n  {BACK}\n\ndef last', 'def last')
    s += between(pod, 'def state(', '# ---- What a tick does to the belt')
    s += between(pod, '# ---- What a tick does to the belt', 'def next(')
    s += '''def next(ph: Ph) -> Ph:
  match ph:
    case On{+i}:
      gone(Nat.is_eq(i, 24n), i)
    case Off{+nap}:
      nodded(Nat.is_eq(1n+nap, 60n), nap)
    case Asleep{}:
      Asleep{}

def sells(ph: Ph) -> Nat:
  match ph:
    case On{+i}:
      Nat.add(M.ones(Nat.is_eq(i, 13n)), M.ones(Nat.is_eq(i, 24n)))
    case o:
      0n

# j: the ticks in which no craft ends.
def Fits(ph: Ph, +j: Nat) -> Data:
  match ph:
    case On{+i}:
      M.Both(T.Le(i, 24n), T.Le(25n, Nat.add(i, j)))
    case Off{+nap}:
      M.Yes(Nat.is_lt(nap, 60n))
    case Asleep{}:
      Unit

# ---- The tick with the end of a craft left open ----

def after(woke: Bool) -> +List<Nat>:
  match woke:
    case False{}:
      [1n, 2n, 4n]
    case True{}:
      [1n, 4n, 2n]

# Who comes after the first maker.
def rest(ph: Ph, woke: Bool) -> +List<Nat>:
  match ph:
    case On{i}:
      after(woke)
    case Off{nap}:
      after(woke)
    case Asleep{}:
      [1n, 4n]

# go: this tick doesn't end the craft. The first maker's part of the tick.
def cooked(go: Bool, +t: B.Tick, +z: C.Pod, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool) -> G.Work:
  G.settle(0n, G.dump(B.fire_of(t), parts(z), t, 0n, near_a(), G.heat(go, maker(z), [0n], C.stepped(z, p), C.full(z), M.ones(turn), parts(z), t, 0n, near_a(),
    G.Work{cells(z, p, turn, ph), [], rest(ph, woke), 0n, False{}, False{}})))

def tail(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

# The second maker's part, after the work w.
def second(go: Bool, +t: B.Tick, +z: C.Pod, +p: U32, +turn: Bool, w: G.Work) -> G.Work:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      G.settle(1n, G.dump(B.fire_of(t), parts(z), t, 1n, near_b(), G.heat(go, maker(z), [0n], C.stepped(z, p), C.full(z), M.ones(turn), parts(z), t, 1n, near_b(),
        G.Work{cells, done, tail(todo), sold, wrong, lost})))

def then(+t: B.Tick, +z: C.Pod, now: Nat, w: G.Work) -> G.After:
  G.close(G.Pour{[], G.run(19n, parts(z), t, w)}, now, False{})

def late(+t: B.Tick, +z: C.Pod, now: Nat, w: G.Work) -> G.After:
  G.close(G.Pour{[], G.run(18n, parts(z), t, w)}, now, False{})

def both(go: Bool, +t: B.Tick, +z: C.Pod, +p: U32, +turn: Bool, +now: Nat, +w: G.Work, +r: G.After, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == go : Bool}, h: {late(t, z, now, second(go, t, z, p, turn, w)) == r : G.After}) ->
    {late(t, z, now, second(U32.is_lt(C.stepped(z, p), C.full(z)), t, z, p, turn, w)) == r : G.After}:
  %Equal.sym(Bool, U32.is_lt(C.stepped(z, p), C.full(z)), go, e) : {late(t, z, now, second(_, t, z, p, turn, w)) == r : G.After}
  h

'''
    s += swap(between(pod, 'def opened(', '# ---- A tick that goes on'))
    # A tick that goes on.
    s += '''# ---- A tick that goes on ----

'''
    s += swap(between(pod, 'def lazy(', '#= Fine'), ('G.settle(1n', 'G.settle(2n'), (', 1n, w)', ', 2n, w)'))
    s += '''#= Go = {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}
#= New = C.cut(C.stepped(z, p))
#= Fine = {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, ph, woke)) == G.After{state(z, $New, turn, next(ph), woke, now, True{}), sells(ph)} : G.After}
def dozing(g: Bool, +nap: Nat, fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +now: Nat, +p: U32, +turn: Bool, +e: $Go, +a: {Nat.is_lt(nap, 60n) == True{} : Bool}, +b: {Nat.is_eq(1n+nap, 60n) == g : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, Off{nap}, woke)) == G.After{state(z, $New, turn, nodded(g, nap), woke, now, True{}), 0n} : G.After}:
  match g fire woke:
'''
    for g in BOOLS:
        for f in BOOLS:
            for w in BOOLS:
                done, todo, left = ('[1n, 0n]', '[4n]', 17) if w == 'False{}' else ('[4n, 1n, 0n]', '[]', 16)
                t = f'B.Tick{{{f}, beat, tock, True{{}}}}'
                R = f'G.After{{state(z, $New, turn, nodded({g}, nap), {w}, now, True{{}}), 0n}}'
                lz = f'G.Work{{pair(z, $New, $New, M.ones(turn), M.ones(turn), G.Belt{{G.Empty{{}}, M.one(), nap}}), {done}, {todo}, 0n, False{{}}, False{{}}}}'
                wa = f'G.Work{{pair(z, $New, p, M.ones(turn), M.ones(turn), G.Belt{{G.Empty{{}}, M.one(), nap}}), [0n], after({w}), 0n, False{{}}, False{{}}}}'
                s += f'''    case {g} {f} {w}:
      both(True{{}}, {t}, z, p, turn, now, {wa}, {R}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), {lz}), G.requeue({g}, belt(nodded({g}, nap)), 2n, {lz}), nods({g}, nap, {lz}, a, b)) :
          {{G.close(G.Pour{{[], G.run({left}n, parts(z), {t}, _)}}, now, False{{}}) == {R} : G.After}}
          {{==}}))
'''
    s += '''
def going_on(+i: Nat, fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +now: Nat, +p: U32, +turn: Bool, +e: $Go, +le: T.Le(i, 24n)) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, On{i}, woke)) == G.After{state(z, $New, turn, next(On{i}), woke, now, True{}), sells(On{i})} : G.After}:
  match i fire woke:
'''
    for i in range(SOON):
        for f in BOOLS:
            for w in BOOLS:
                wa = f'G.Work{{pair(z, $New, p, M.ones(turn), M.ones(turn), laid({i}n)), [0n], after({w}), 0n, False{{}}, False{{}}}}'
                s += f'''    case {i}n {f} {w}:
      both(True{{}}, B.Tick{{{f}, beat, tock, True{{}}}}, z, p, turn, now, {wa}, G.After{{state(z, $New, turn, next(On{{{i}n}}), {w}, now, True{{}}), sells(On{{{i}n}})}}, e, {{==}})
'''
    s += '''    case 25n++i fire woke:
      Empty.absurd({then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, On{25n+i}, woke)) == G.After{state(z, $New, turn, next(On{25n+i}), woke, now, True{}), sells(On{25n+i})} : G.After}, M.clash(le))

def goes(ph: Ph, +j: Nat, fire: Bool, +beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +now: Nat, +p: U32, +turn: Bool, +e: $Go, fit: Fits(ph, j)) -> $Fine:
  match ph fire:
    case On{+i} +fire:
      (le, more) = fit
      going_on(i, fire, woke, beat, tock, z, now, p, turn, e, le)
    case Off{+nap} +fire:
      dozing(Nat.is_eq(1n+nap, 60n), nap, fire, woke, beat, tock, z, now, p, turn, e, fit, {==})
'''
    for f in BOOLS:
        s += f'''    case Asleep{{}} {f}:
      both(True{{}}, B.Tick{{{f}, beat, tock, True{{}}}}, z, p, turn, now, G.Work{{pair(z, $New, p, M.ones(turn), M.ones(turn), belt(Asleep{{}})), [0n], [1n, 4n], 0n, False{{}}, False{{}}}}, G.After{{state(z, $New, turn, Asleep{{}}, woke, now, True{{}}), 0n}}, e, {{==}})
'''
    s += '\n' + swap(between(pod, '# ---- A tick that ends a craft', 'def ends('), ('takes the item', 'takes both items'), ('14n, Nat.add(i, 0n), 13n', '25n, Nat.add(i, 0n), 24n'), ('T.Le(14n', 'T.Le(25n'), ('T.Le(_, 13n)', 'T.Le(_, 24n)'))
    s += '''#= Not = {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}
#= Rest = C.cut((C.stepped(z, p) - C.full(z) : U32))
def ends(ph: Ph, fire: Bool, +beat: Bool, +tock: Bool, woke: Bool, +z: C.Pod, +now: Nat, +p: U32, turn: Bool, +e: $Not, bare: Bare(ph)) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(False{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, ph, woke)) == G.After{state(z, $Rest, True{}, On{0n}, woken(ph, woke), now, True{}), 0n} : G.After}:
  match ph fire woke turn:
    case On{i} fire woke turn:
      Empty.absurd({then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(False{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, On{i}, woke)) == G.After{state(z, $Rest, True{}, On{0n}, woke, now, True{}), 0n} : G.After}, A.true_false(bare))
'''
    for f in BOOLS:
        for w in BOOLS:
            for u in BOOLS:
                t = f'B.Tick{{{f}, beat, tock, True{{}}}}'
                wa = lambda todo: f'G.Work{{pair(z, $Rest, p, 1n, M.ones({u}), G.Belt{{G.One{{0n, 268435456}}, M.one(), 0n}}), [0n], {todo}, 0n, False{{}}, False{{}}}}'
                R = f'G.After{{state(z, $Rest, True{{}}, On{{0n}}, {w}, now, True{{}}), 0n}}'
                s += f'''    case Off{{+nap}} {f} {w} {u}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{{}}, bare) : {{then({t}, z, now, {wa(f'M.wake(_, 2n, after({w}))')}) == {R} : G.After}}
      both(False{{}}, {t}, z, p, {u}, now, {wa(f'after({w})')}, {R}, e, {{==}})
'''
    for f in BOOLS:
        for w in BOOLS:
            for u in BOOLS:
                t = f'B.Tick{{{f}, beat, tock, True{{}}}}'
                s += f'''    case Asleep{{}} {f} {w} {u}:
      both(False{{}}, {t}, z, p, {u}, now, G.Work{{pair(z, $Rest, p, 1n, M.ones({u}), G.Belt{{G.One{{0n, 268435456}}, M.one(), 0n}}), [0n], [1n, 4n, 2n], 0n, False{{}}, False{{}}}}, G.After{{state(z, $Rest, True{{}}, On{{0n}}, True{{}}, now, True{{}}), 0n}}, e, {{==}})
'''
    s += '\n' + swap(between(pod, '# ---- Both, for the law', '# ---- What the belt fits after it'), ('p, turn, fit)', 'p, turn, e, fit)'), ('p, turn, bare)', 'p, turn, e, bare)'))
    s += swap(between(pod, '# ---- What the belt fits after it', '# An item on the belt is there'), ('14n', '25n'), ('13n', '24n'))
    s += '''# An item on the belt is there or was sold.
def some(i: Nat) -> Nat:
  match i:
    case 14n+k:
      1n
    case k:
      2n

def kept(ph: Ph) -> Nat:
  match ph:
    case On{i}:
      some(i)
    case o:
      0n

def kept_nod(b: Bool, +nap: Nat) -> {0n == kept(nodded(b, nap)) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def kept_on(+i: Nat, +le: T.Le(i, 24n)) -> {some(i) == Nat.add(sells(On{i}), kept(next(On{i}))) : Nat}:
  match i:
''' + ''.join(f'    case {i}n:\n      {{==}}\n' for i in range(SOON)) + '''    case 25n++k:
      Empty.absurd({some(25n+k) == Nat.add(sells(On{25n+k}), kept(next(On{25n+k}))) : Nat}, M.clash(le))

def kept_next(ph: Ph, +j: Nat, fit: Fits(ph, j)) -> {kept(ph) == Nat.add(sells(ph), kept(next(ph))) : Nat}:
  match ph:
    case On{+i}:
      (le, more) = fit
      kept_on(i, le)
    case Off{+nap}:
      kept_nod(Nat.is_eq(1n+nap, 60n), nap)
    case Asleep{}:
      {==}

def two(i: Nat) -> T.Le(some(i), 2n):
  match i:
''' + ''.join(f'    case {i}n:\n      {{==}}\n' for i in range(14)) + '''    case 14n+k:
      {==}

def kept_two(ph: Ph) -> T.Le(kept(ph), 2n):
  match ph:
    case On{i}:
      two(i)
    case Off{nap}:
      {==}
    case Asleep{}:
      {==}

def kept_bare(ph: Ph, bare: Bare(ph)) -> {kept(ph) == 0n : Nat}:
  match ph:
    case On{i}:
      Empty.absurd({some(i) == 0n : Nat}, A.true_false(bare))
    case Off{nap}:
      {==}
    case Asleep{}:
      {==}
'''
    return s


def any_():
    s = read('podany.src')
    kept = '{P.kept(ph) == Nat.add(P.sells(ph), P.kept(P.next(ph))) : Nat}'
    s = swap(s, ('FluidPodClock', 'FluidTwinClock'), ('FluidPodTick', 'FluidTwinTick'), ('from podany.src.', 'and twin.py from podany.src.'),
             ('for the cultivator in\n# floats how long it worked', 'for the cultivators in\n# floats how long they worked'),
             ('# Every span ticks an item: with one on the belt', '''# Every half span an item.
def half(z: C.Pod) -> Nat:
  match z:
    case C.CoalN{}:
      15n
    case C.CoalF{}:
      15n
    case C.SporeN{}:
      50n
    case C.SporeF{}:
      50n

def halves(z: C.Pod) -> {Nat.mul(half(z), 2n) == C.span(z) : Nat}:
  match z:
    case C.CoalN{}:
      {==}
    case C.CoalF{}:
      {==}
    case C.SporeN{}:
      {==}
    case C.SporeF{}:
      {==}

# With some on the belt'''),
             ('Nat.mul(C.span(z)', 'Nat.mul(half(z)'))
    a = s.index('def one_kept('); b = s.index('def end_sells(')
    s = s[:a] + '''def one_kept(+z: C.Pod, +ph: P.Ph) -> T.Le(Nat.mul(half(z), P.kept(ph)), C.span(z)):
  %halves(z) : T.Le(Nat.mul(half(z), P.kept(ph)), _)
  A.mul_le_mul_l(half(z), P.kept(ph), 2n, P.kept_two(ph))

''' + s[b:]
    s = swap(s, ('def end_sells(+z: C.Pod, +ph: P.Ph, +left: Nat) -> Sells(z, 0n, ph, left, 0n):\n  +s = {C.span(z) : Nat}\n', 'def end_sells(+z: C.Pod, +ph: P.Ph, +left: Nat) -> Sells(z, 0n, ph, left, 0n):\n  +s = {C.span(z) : Nat}\n  +h = {half(z) : Nat}\n'),
             ('(%Equal.sym(Nat, Nat.mul(s, 0n), 0n, A.mul_zero(s)) : T.Le(Nat.mul(s, P.kept(ph)), Nat.add(_', '(%Equal.sym(Nat, Nat.mul(h, 0n), 0n, A.mul_zero(h)) : T.Le(Nat.mul(h, P.kept(ph)), Nat.add(_'),
             ('A.le_trans(Nat.mul(s, P.kept(ph)), s, Nat.add(left, s), one_kept(ph, s)', 'A.le_trans(Nat.mul(h, P.kept(ph)), s, Nat.add(left, s), one_kept(z, ph)'),
             ('+got: Nat, +one: T.Le(1n, left), +ih: Sells(z, n, P.next(ph)', '+got: Nat, +one: T.Le(1n, left), +same: ' + kept + ', +ih: Sells(z, n, P.next(ph)'),
             ('P.kept_next(ph)', 'same'), ('A.mul_add(C.span(z)', 'A.mul_add(half(z)'), ('#: ones = Nat.mul(half(z), 1n)', '#: ones = Nat.mul(half(z), 2n)'),
             ('A.mul_zero(C.span(z))', 'A.mul_zero(half(z))'),
             ('Equal.sym(Nat, Nat.mul(half(z), 1n), C.span(z), A.mul_one(C.span(z)))', 'Equal.sym(Nat, Nat.mul(half(z), 2n), C.span(z), halves(z))'),
             ('A.le_of_eq(C.span(z), Nat.mul(half(z), 1n)', 'A.le_of_eq(C.span(z), Nat.mul(half(z), 2n)'),
             ('some_left(C.by_tick(z), z, m, {==}, left, p, lf),\n        go(C.cut(C.stepped', 'some_left(C.by_tick(z), z, m, {==}, left, p, lf), P.kept_next(ph, j, fits),\n        go(C.cut(C.stepped'),
             ('def first_sum(+s: Nat,', 'def first_sum(+h: Nat, +s: Nat,'), ('first_sum(C.span(z)', 'first_sum(half(z), C.span(z)'))
    a = s.index('def first_sum('); b = s.index('def dawn(')
    s = s[:a] + swap(s[a:b], ('Nat.mul(s,', 'Nat.mul(h,')) + s[b:]
    s = swap(s, ('def same_work(', '# Each of the two.\ndef same_work('), ('GL.turns(P.cells(z, p, turn, ph)) == [GL.Turn{P.maker(z), p}]', 'GL.turns(P.cells(z, p, turn, ph)) == [GL.Turn{P.maker(z), p}, GL.Turn{P.maker(z), p}]'),
             ('[GL.Turn{P.maker($Z), p}], turns_in', '[GL.Turn{P.maker($Z), p}, GL.Turn{P.maker($Z), p}], turns_in'), ('[GL.Turn{P.maker($Z), x}], turns_in', '[GL.Turn{P.maker($Z), x}, GL.Turn{P.maker($Z), x}], turns_in'),
             ('GL.worked([GL.Turn{P.maker($Z), p}], _, 18n) == 1n', 'GL.worked([GL.Turn{P.maker($Z), p}, GL.Turn{P.maker($Z), p}], _, 18n) == 2n'),
             ('ph2)), 18n) == 1n', 'ph2)), 18n) == 2n'), ('clock2, True{}), 18n) == 1n', 'clock2, True{}), 18n) == 2n'),
             ('On2, 18n), 1n,', 'On2, 18n), 2n,'), ('Over2, 18n), 1n,', 'Over2, 18n), 2n,'))
    one = 'M.ones(True{} && U32.is_eq(x, GL.paced(5368709, 536870912, p)))'
    s = s.replace('{Nat.add(' + one + ', 0n) == 1n', '{Nat.add(' + one + ', Nat.add(' + one + ', 0n)) == 2n')
    for h in ('M.ones(True{} && U32.is_eq(x, _))', 'M.ones(True{} && _)'):
        assert h in s
        s = s.replace('{Nat.add(' + h + ', 0n) == 1n', '{Nat.add(' + h + ', Nat.add(' + h + ', 0n)) == 2n')
    s = swap(s, ('def turns_in(', '''def no_turn(i: Nat, +t: GL.Turn) -> {t <> t <> GL.turns([P.laid(i), G.Still{}, G.Still{}]) == [t, t] : +List<GL.Turn>}:
  match i:
''' + ''.join(f'    case {i}n:\n      {{==}}\n' for i in range(14)) + '''    case 14n+k:
      {==}

def twice(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+k:
      2n+twice(k)

def turns_in('''), ('    case P.On{i}:\n      {==}\n    case P.Off{nap}:\n      {==}', '    case P.On{i}:\n      no_turn(i, GL.Turn{P.maker(z), p})\n    case P.Off{nap}:\n      {==}'))
    a = s.index('def toil_day(')
    s = s[:a] + swap(s[a:], ('T.Le(Any.ticks(rest), toiled', 'T.Le(twice(Any.ticks(rest)), toiled'), ('T.Le(1n+Any.ticks(rest)', 'T.Le(twice(1n+Any.ticks(rest))'), ('T.Le(Any.ticks(w), toiled', 'T.Le(twice(Any.ticks(w)), toiled'),
                     ('T.Le(Any.ticks(w), 1n+toiled', 'T.Le(twice(Any.ticks(w)), 2n+toiled'), ('# It works in every tick but the first.', '# Both work in every tick but the first.'))
    return s


if __name__ == '__main__':
    print({'clock': clock, 'tick': tick, 'any': any_}[sys.argv[1]](), end='')
