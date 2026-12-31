"""Writes model/FluidWatch.bend from model/FloorKind.bend (session bend2-floor): the same
walk through a block's update, but place k may hold a machine, and its progress and its
turns in the order are watched. The run over a whole tick is in watched.src."""
import re
s = open('../../../model/FloorKind.bend').read()
body = s[s.index('def set_clean('):s.index('def requeue_ok(')] + s[s.index('def ok_fill('):s.index('def ran_ok(')]

HEAD = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorMade.bend as D
import ./FloorRoom.bend as R
import ./FloorTake.bend as K
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Written by explore/fluids/proof/watch.py from FloorKind.bend (session bend2-floor).
# One place is watched through a tick. at: the place. If it holds a machine, that
# is one with crafts of whole, and its progress is a or b. It stands in the order
# still to come at most left times, and in the whole order at most cap times.

type Eye is Data:
  Eye{at: Nat, a: U32, b: U32, left: Nat, cap: Nat, gain: U32, whole: U32}

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def at(k: Eye) -> Nat:
  match k:
    case Eye{i, a, b, left, cap, gain, whole}:
      i

def mine(m: G.Maker, +p: U32, k: Eye) -> Bool:
  match k:
    case Eye{i, a, b, left, cap, gain, whole}:
      U32.is_eq(G.whole_of(m), whole) && (U32.is_eq(p, a) || U32.is_eq(p, b))

def bare(c: G.Cell, k: Eye) -> Bool:
  match c:
    case G.Craft{m, held, p, turn}:
      mine(m, p, k)
    case o:
      True{}

def bare_at(c: Maybe<&2, G.Cell>, k: Eye) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      bare(d, k)

def clean(+cs: +List<G.Cell>, +k: Eye) -> Bool:
  bare_at(List.get(&2, G.Cell, cs, at(k)), k)

# How often j stands in a list.
def times(+j: Nat, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(M.ones(Nat.is_eq(x, j)), times(j, r))

def seats_in(+done: +List<Nat>, +todo: +List<Nat>, k: Eye) -> Bool:
  match k:
    case Eye{+i, a, b, left, cap, gain, whole}:
      Nat.is_le(times(i, todo), left) && Nat.is_le(Nat.add(times(i, done), times(i, todo)), cap)

def good(w: G.Work, +k: Eye) -> Bool:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      clean(cells, k) && seats_in(done, todo, k)

def Fit(+w: G.Work, +k: Eye) -> Data:
  Yes(good(w, k))

def fit_clean(w: G.Work, +k: Eye, y: Fit(w, k)) -> Yes(clean(G.cells_of(w), k)):
  match w:
    case G.Work{+cells, done, todo, sold, wrong, lost}:
      R.and_l(clean(cells, k), seats_in(done, todo, k), y)

# c may stand at i.
def fits(+i: Maybe<&2, Nat>, c: G.Cell, +k: Eye) -> Bool:
  Bool.or(Bool.not(B.is_place(i, at(k))), bare(c, k))

def fits_at(+i: Maybe<&2, Nat>, c: Maybe<&2, G.Cell>, +k: Eye) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      fits(i, d, k)

def okay(+i: Maybe<&2, Nat>, +k: Eye) -> Yes(Bool.or(Bool.not(B.is_place(i, at(k))), True{})):
  T.or_r(Bool.not(B.is_place(i, at(k))), True{}, {==})

def seen_go(b: Bool, +cs: +List<G.Cell>, +j: Nat, +k: Eye, e: {Nat.is_eq(j, at(k)) == b : Bool}, y: Yes(clean(cs, k))) -> Yes(Bool.or(Bool.not(b), bare_at(List.get(&2, G.Cell, cs, j), k))):
  match b:
    case True{}:
      %Equal.sym(Nat, j, at(k), A.eq_of_is_eq(j, at(k), e)) : Yes(bare_at(List.get(&2, G.Cell, cs, _), k))
      y
    case False{}:
      {==}

def lift(c: Maybe<&2, G.Cell>, +i: Maybe<&2, Nat>, +k: Eye, y: Yes(Bool.or(Bool.not(B.is_place(i, at(k))), bare_at(c, k)))) -> Yes(fits_at(i, c, k)):
  match c:
    case None{}:
      {==}
    case Some{d}:
      y

def seen_at(+cs: +List<G.Cell>, +j: Nat, +k: Eye, y: Yes(clean(cs, k))) -> Yes(fits_at(Some{j}, List.get(&2, G.Cell, cs, j), k)):
  lift(List.get(&2, G.Cell, cs, j), Some{j}, k, seen_go(Nat.is_eq(j, at(k)), cs, j, k, {==}, y))

def seen(+cs: +List<G.Cell>, i: Maybe<&2, Nat>, +k: Eye, y: Yes(clean(cs, k))) -> Yes(fits_at(i, G.cell_at(cs, i), k)):
  match i:
    case None{}:
      {==}
    case Some{+j}:
      seen_at(cs, j, k, y)

# ---- The part at the place: no belt, and a machine works at gain ----

def calm_at(p: Maybe<&2, G.Part>, k: Eye) -> Bool:
  match p k:
    case Some{G.Oven{powered, late, gain2, full, near}} Eye{i, a, b, left, cap, gain, whole}:
      U32.is_eq(gain2, gain) && U32.is_eq(full, whole)
    case Some{G.Track{speed, armored, rot, front, aligned}} k:
      False{}
    case o k:
      True{}

def calm(+parts: +List<G.Part>, +k: Eye) -> Bool:
  calm_at(List.get(&2, G.Part, parts, at(k)), k)

def soft(+me: Maybe<&2, Nat>, +part: Maybe<&2, G.Part>, +k: Eye) -> Bool:
  Bool.or(Bool.not(B.is_place(me, at(k))), Bool.not(D.is_track(part)))

def calm_soft(p: Maybe<&2, G.Part>, +k: Eye, y: Yes(calm_at(p, k))) -> Yes(Bool.not(D.is_track(p))):
  match p k:
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} Eye{i, a, b, left, cap, gain, whole}:
      y
@REST@

def soft_go(b: Bool, +parts: +List<G.Part>, +j: Nat, +k: Eye, e: {Nat.is_eq(j, at(k)) == b : Bool}, y: Yes(calm(parts, k))) -> Yes(Bool.or(Bool.not(b), Bool.not(D.is_track(List.get(&2, G.Part, parts, j))))):
  match b:
    case True{}:
      %Equal.sym(Nat, j, at(k), A.eq_of_is_eq(j, at(k), e)) : Yes(Bool.not(D.is_track(List.get(&2, G.Part, parts, _))))
      calm_soft(List.get(&2, G.Part, parts, at(k)), k, y)
    case False{}:
      {==}

def soft_at(+parts: +List<G.Part>, i: Maybe<&2, Nat>, +k: Eye, y: Yes(calm(parts, k))) -> Yes(soft(i, G.part_at(parts, i), k)):
  match i:
    case None{}:
      {==}
    case Some{+j}:
      soft_go(Nat.is_eq(j, at(k)), parts, j, k, {==}, y)

# Nothing wakes the place.
def quiet_at(got: Maybe<&2, G.Cell>, woke: Bool, +me: Maybe<&2, Nat>, +k: Eye) -> Bool:
  match got:
    case None{}:
      True{}
    case Some{c}:
      Bool.or(Bool.not(woke), Bool.not(B.is_place(me, at(k))))

def calm_down(a: Bool, b: Bool, y: Yes(Bool.or(Bool.not(a), Bool.not(b))), z: Yes(b)) -> Yes(Bool.not(a)):
  match a b:
    case True{} True{}:
      y
    case True{} False{}:
      z
    case False{} b:
      {==}

def hushed(got: Maybe<&2, G.Cell>, woke: Bool, +me: Maybe<&2, Nat>, +part: Maybe<&2, G.Part>, +k: Eye, hu: Yes(D.hush(part, got, woke)), sf: Yes(soft(me, part, k))) -> Yes(quiet_at(got, woke, me, k)):
  match got woke:
    case None{} woke:
      {==}
    case Some{c} False{}:
      {==}
    case Some{c} True{}:
      calm_down(B.is_place(me, at(k)), D.is_track(part), sf, hu)

def times_app(xs: +List<Nat>, +i: Nat, +j: Nat, +n: {Nat.is_eq(i, j) == False{} : Bool}) -> {times(j, List.append(&2, Nat, xs, [i])) == times(j, xs) : Nat}:
  match xs:
    case Nil{}:
      %Equal.sym(Bool, Nat.is_eq(i, j), False{}, n) : {Nat.add(M.ones(_), 0n) == 0n : Nat}
      {==}
    case Con{+x, +r}:
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(Nat.is_eq(x, j)), n), times(j, List.append(&2, Nat, r, [i])), times(j, r), times_app(r, i, j, n))

def not_yes(b: Bool, y: Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Equal.sym(Bool, False{}, True{}, y)

def wake_seats(woke: Bool, +i: Nat, +done: +List<Nat>, +todo: +List<Nat>, k: Eye, y: Yes(seats_in(done, todo, k)), q: Yes(Bool.or(Bool.not(woke), Bool.not(Nat.is_eq(i, at(k)))))) -> Yes(seats_in(done, M.wake(woke, i, todo), k)):
  match woke k:
    case False{} k:
      y
    case True{} Eye{+j, a, b, +left, +cap, gain, whole}:
      %Equal.sym(Nat, times(j, List.append(&2, Nat, todo, [i])), times(j, todo), times_app(todo, i, j, not_yes(Nat.is_eq(i, j), q))) : Yes(Nat.is_le(_, left) && Nat.is_le(Nat.add(times(j, done), _), cap))
      y

'''
NO = [('Oven{+pw, +lt, +gn, +fu, +nr}'),'Hub{+nr}','Cross{+nr}','Span{+ph, +pw, +tt, +op, +nr}','Gate{+kd, +it, +nr}','Lifter{+it, +ks, +gr, +un, +fu}','Stack{+dk, +fr, +nr}','Sink{+gl}','Fixed{}']
HEAD = HEAD.replace('@REST@', '    case None{} k:\n      {==}\n' + '\n'.join('    case Some{G.%s} k:\n      {==}' % n for n in NO))

def split_args(t, angle=False):
    out, d, cur = [], 0, ''
    o, c2 = ('([{<', ')]}>') if angle else ('([{', ')]}')
    i = 0
    while i < len(t):
        c = t[i]
        if angle and t[i:i+2] == '->': cur += '->'; i += 2; continue
        if c in o: d += 1
        if c in c2: d -= 1
        if c == ',' and d == 0: out.append(cur); cur = ''
        else: cur += c
        i += 1
    out.append(cur)
    return out
def close(t, i):
    d = 0
    for j in range(i, len(t)):
        if t[j] in '([{': d += 1
        if t[j] in ')]}':
            d -= 1
            if d == 0: return j

# lemmas that see the parts get nt right after k; hand_ok also sf
sig = {}
for m in re.finditer(r'^def ([\w.]+)\(', body, re.M):
    a = split_args(body[m.end():close(body, m.end()-1)], True)
    names = [x.strip().lstrip('+-').split(':')[0] for x in a]
    if 'parts' in names and 'k' in names: sig[m.group(1)] = names.index('k')
pat = re.compile(r'(?<![\w.])(def )?\b(' + '|'.join(sorted(map(re.escape, sig), key=len, reverse=True)) + r')\(')
def rewrite(t):
    out, i = '', 0
    while True:
        m = pat.search(t, i)
        if not m: return out + t[i:]
        j = close(t, m.end()-1)
        f, p = m.group(2), sig[m.group(2)]
        a = split_args(t[m.end():j], bool(m.group(1)))
        if m.group(1):
            a.insert(p+1, ' +nt: Yes(calm(parts, k))' + (', +sf: Yes(soft(me, part, k))' if f == 'hand_ok' else ''))
        else:
            a = [rewrite(x) for x in a]
            a.insert(p+1, ' nt' + (f', soft_at(parts,{a[3]}, k, nt)' if f == 'hand_ok' else ''))
        out += t[i:m.end()] + ','.join(a) + ')'
        i = j+1
b = rewrite(body)
b = b.replace('+k: Nat', '+k: Eye').replace('B.is_place(i, k)', 'B.is_place(i, at(k))')
b = re.sub(r'(?<!def set_)clean\(G\.cells_of\((\w+)\), k\)', r'good(\1, k)', b)
# the walk over the cells
i0, i1 = b.index('def set_clean('), b.index('def lose_ok(')
b = b[:i0] + '''def set_clean_go(cs: +List<G.Cell>, i: Nat, j: Nat, +k: Eye, +c: G.Cell, y: Yes(bare_at(List.get(&2, G.Cell, cs, j), k)), o: Yes(Bool.or(Bool.not(Nat.is_eq(i, j)), bare(c, k)))) -> Yes(bare_at(List.get(&2, G.Cell, List.set(&2, G.Cell, cs, i, c), j), k)):
  match cs i j:
    case Nil{} i j:
      y
    case Con{d, r} 0n 0n:
      o
    case Con{d, r} 0n 1n+q:
      y
    case Con{d, r} 1n+p 0n:
      y
    case Con{d, +r} 1n+p 1n+q:
      set_clean_go(r, p, q, k, c, y, o)

def set_clean(+cs: +List<G.Cell>, +i: Nat, +k: Eye, +c: G.Cell, y: Yes(clean(cs, k)), o: Yes(fits(Some{i}, c, k))) -> Yes(clean(List.set(&2, G.Cell, cs, i, c), k)):
  set_clean_go(cs, i, at(k), k, c, y, o)

''' + b[i1:]
i0, i1 = b.index('def put_ok('), b.index('def ship_ok(')
b = b[:i0] + '''def put_ok(+i: Nat, +c: G.Cell, +woke: Bool, w: G.Work, +k: Eye, y: Fit(w, k), f: Yes(fits(Some{i}, c, k)), q: Yes(quiet_at(Some{c}, woke, Some{i}, k))) -> Fit(G.put(i, c, woke, w), k):
  match w:
    case G.Work{+cells, +done, +todo, sold, wrong, lost}:
      put_go(i, c, woke, cells, done, todo, k, y, f, q)

def stored_ok(got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work, +k: Eye, y: Fit(w, k), f: Yes(fits_at(me, got, k)), q: Yes(quiet_at(got, woke, me, k))) -> Fit(G.stored(got, woke, me, w), k):
  match got me:
    case None{} me:
      lose_ok(w, k, y)
    case Some{c} None{}:
      lose_ok(w, k, y)
    case Some{+c} Some{+i}:
      put_ok(i, c, woke, w, k, y, f, q)

''' + b[i1:]
PUT = '''def put_go(+i: Nat, +c: G.Cell, +woke: Bool, +cells: +List<G.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +k: Eye, +y: Yes(Bool.and(clean(cells, k), seats_in(done, todo, k))), +f: Yes(fits(Some{i}, c, k)), +q: Yes(quiet_at(Some{c}, woke, Some{i}, k))) -> Yes(Bool.and(clean(List.set(&2, G.Cell, cells, i, c), k), seats_in(done, M.wake(woke, i, todo), k))):
  R.and_i(clean(List.set(&2, G.Cell, cells, i, c), k), seats_in(done, M.wake(woke, i, todo), k),
    set_clean(cells, i, k, c, R.and_l(clean(cells, k), seats_in(done, todo, k), y), f),
    wake_seats(woke, i, done, todo, k, R.and_r(clean(cells, k), seats_in(done, todo, k), y), q))

'''
b = b.replace('def put_ok(', PUT + 'def put_ok(', 1)
# seen: from the work
b = re.sub(r'seen(_at)?\(G\.cells_of\((\w+)\), (Some\{from\}|\w+), k, (\w+)\)', r'seen\1(G.cells_of(\2), \3, k, fit_clean(\2, k, \4))', b)
# storing calls: nothing wakes the place
def fix_stored(t):
    out, i = '', 0
    for m in re.finditer(r'(?<!def )(?<![\w.])(stored_ok|put_ok)\(', t):
        if m.start() < i: continue
        j = close(t, m.end()-1)
        a = split_args(t[m.end():j])
        if len(a) == 7 or (m.group(1) == 'put_ok' and len(a) == 7):
            if 'G.take(' in a[0]:
                g = split_args(a[0].strip()[7:-1])
                e = f' hushed({a[0]},{a[1]},{a[2]}, {g[0]}, k, K.take_hush({a[0].strip()[7:-1]}), sf)'
            elif 'False{}' in a[1] and m.group(1) == 'stored_ok' and a[0].strip() == 'c':
                e = f' quiet_no(c, Some{{from}}, k)'
            else: e = ' {==}'
            a.append(e)
        out += t[i:m.end()] + ','.join(a) + ')'
        i = j+1
    return out + t[i:]
b = fix_stored(b)
b = b.replace('# ---- Taking in ----', '''def quiet_no(got: Maybe<&2, G.Cell>, +me: Maybe<&2, Nat>, +k: Eye) -> Yes(quiet_at(got, False{}, me, k)):
  match got:
    case None{}:
      {==}
    case Some{c}:
      {==}

# ---- Taking in ----''', 1)
# machines
b = b.replace('# ---- Machines: e says that i isn\'t k ----', '''# ---- Machines: e says that i isn't the place, or that the progress is a or b ----

def own(+m: G.Maker, +p: U32, +i: Nat, +k: Eye) -> Bool:
  Bool.or(Bool.not(Nat.is_eq(i, at(k))), mine(m, p, k))

# The progress after a step.
def stepped(unfinished: Bool, +q: U32, +full: U32, +whole: U32) -> U32:
  match unfinished:
    case True{}:
      M.lower(q, whole)
    case False{}:
      M.lower((q - full : U32), whole)''')
E0 = '+e: Yes(Bool.or(Bool.not(Nat.is_eq(i, k)), False{}))'
assert E0 in b
for f, e in [('heat_ok', '+e: Yes(own(m, stepped(unfinished, p, full, G.whole_of(m)), i, k))'),
             ('cook_ok', '+e: Yes(own(m, p, i, k)), +e1: Yes(own(m, stepped(U32.is_lt(M.rounded((p + gain : U32)), full), M.rounded((p + gain : U32)), full, G.whole_of(m)), i, k))')]:
    j = b.index('def %s(' % f); n = b.index(E0, j)
    b = b[:n] + e + b[n+len(E0):]
b = b.replace(E0, '+e: Yes(own(m, p, i, k))')
b = b.replace('near, w, k, nt, e, y)\n    case False{}:', 'near, w, k, nt, e1, y)\n    case False{}:', 1)
# update_ok
b = b.replace('+h: Yes(fits(Some{i}, c, k)), +y: Fit(w, k)) -> Yes(ok(G.update(', '+h: Yes(fits(Some{i}, c, k)), +on: Yes(onward(part, c, i, k)), +y: Fit(w, k)) -> Yes(ok(G.update(')
b = b.replace('parts, t, i, near, w, k, nt, h, y))', 'parts, t, i, near, w, k, nt, h, on, y))')
b = b.replace('def update_ok(', '''# What a step of the machine at i leaves is all right too.
def onward(part: Maybe<&2, G.Part>, c: G.Cell, +i: Nat, +k: Eye) -> Bool:
  match part c:
    case Some{G.Oven{powered, late, +gain, +full, near}} G.Craft{+m, held, +p, turn}:
      own(m, stepped(U32.is_lt(M.rounded((p + gain : U32)), full), M.rounded((p + gain : U32)), full, G.whole_of(m)), i, k)
    case o c:
      True{}

def update_ok(''', 1)
open('watch.src','w').write(HEAD + b)
