"""Prints explore/fluids/proof/duofeed.src: python3 explore/fluids/proof/duofeed.py > explore/fluids/proof/duofeed.src"""
s = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./FluidFeed.bend as Fd
import ./FluidSums.bend as F
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# The feed of FluidDuo: what waits rides onto the titanium belt while there is room.
# Written by explore/fluids/proof/pre.py from duofeed.src, which duofeed.py writes.

#= Env = +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat
#= env = z, ws, vs, t, a, b, p, q, n5
#= Fly = +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat
#= fly = s, o1, gp, v, E, h
#= Gear = P.Gear(s, o1, gp, v, E, h)
#= Vary = +r: P.Ride, +low: U32, +n4: Nat, +todo: +List<Nat>
#= Parts = Du.parts(z, ws, vs)
#= Pw = Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)
#= Woken = M.wake(Nat.is_eq(P.nap1(r, n4), 60n), 4n, todo)
#= P1 = Du.work(z, a, b, p, q, P.belt1(Fd.more(r), Fd.low_at(r, low), 0n), n5, [], $Woken)
#= Rest = $Parts, t, Some{4n}, Game.South{}, B.supply(5n), 0n,
#= Give = G.give($Rest $Pw)

# What the feed gets done: an item more on the belt, or nothing.
def Fed($Env, $Vary) -> Type:
  ({$Give == Some{$P1} : Maybe<&2, G.Work>} & Fd.Free(r)) | ({$Give == None{} : Maybe<&2, G.Work>} & Fd.Shut(r, low))
'''
for n, vs in ((1, 'x'), (2, 'x, y'), (3, 'x, y, m')):
    R = f'P.R{n}{{{vs}}}'
    ty = ', '.join(f'+{v}: U32' for v in vs.split(', '))
    W = f'Du.work(z, a, b, p, q, P.belt1({R}, low, n4), n5, [], todo)'
    P1 = f'Du.work(z, a, b, p, q, P.belt1(Fd.more({R}), Fd.low_at({R}, low), 0n), n5, [], M.wake(Nat.is_eq(P.nap1({R}, n4), 60n), 4n, todo))'
    sent = f'G.sent(G.taken(G.belt_in(_ && True{{}}, Fd.load_of({R}), 0n, 0, low)), $Rest {W})'
    no = lambda c: f'''(%Equal.sym(Bool, U32.is_le(M.gap(), low), {c}, ec) : {{{sent} == None{{}} : Maybe<&2, G.Work>}}
        {{==}})'''
    s += f'''
def feed{n}(c: Bool, $Env, {ty}, +low: U32, +n4: Nat, +todo: +List<Nat>, +ec: {{U32.is_le(M.gap(), low) == c : Bool}}) -> Fed($env, {R}, low, n4, todo):
  match c:
    case False{{}}:
      Inr{{({no('False{}')}, {'ec' if n < 3 else 'Unit{}'})}}
    case True{{}}:
'''
    if n == 3:
        s += f"      Inr{{({no('True{}')}, Unit{{}})}}\n"
    else:
        s += f'''      Inl{{((%Equal.sym(Bool, U32.is_le(M.gap(), low), True{{}}, ec) : {{{sent} == Some{{{P1}}} : Maybe<&2, G.Work>}}
        (%Equal.sym(Bool, U32.is_le(M.gap(), low), True{{}}, ec) : {{Some{{G.stored(G.belt_in(_ && True{{}}, Fd.load_of({R}), 0n, 0, low), Nat.is_eq(P.nap1({R}, n4), 60n), Some{{4n}}, {W})}} == Some{{{P1}}} : Maybe<&2, G.Work>}}
        {{==}})), Unit{{}})}}
'''
s += '''
def feeds(r: P.Ride, $Env, +low: U32, +n4: Nat, +todo: +List<Nat>) -> Fed($env, r, low, n4, todo):
  match r:
    case P.R0{}:
      Inl{({==}, Unit{})}
    case P.R1{+x}:
      feed1(U32.is_le(M.gap(), low), $env, x, low, n4, todo, {==})
    case P.R2{+x, +y}:
      feed2(U32.is_le(M.gap(), low), $env, x, y, low, n4, todo, {==})
    case P.R3{+x, +y, +m}:
      feed3(U32.is_le(M.gap(), low), $env, x, y, m, low, n4, todo, {==})

# An item that has to wait: the last on the belt is close to its start.
def waits(r: P.Ride, row: F.Row, +l: Nat, $Fly, +low: U32, +gear: $Gear, shut: Fd.Shut(r, low), sp: S.Spaced(row, h), rid: P.Rides(o1, v, r, row, low)) -> F.Waits(l, E, h, row):
  match r row:
    case P.R1{+p} F.W1{+e}:
      (x, b) = rid
      Fd.waits_if(l, E, h, F.W1{e}, Unit{}, Fd.near_in(s, o1, gp, v, E, h, low, e, gear, shut, b))
    case P.R2{+p, +q} F.W2{+e, +f}:
      (x, (y, b)) = rid
      Fd.waits_if(l, E, h, F.W2{e, f}, Unit{}, Fd.near_in(s, o1, gp, v, E, h, low, f, gear, shut, b))
    case P.R3{+p, +q, +y} F.W3{+e, +f, +i}:
      (some, (ap1, ap2)) = sp
      Fd.waits_if(l, E, h, F.W3{e, f, i}, Unit{}, Fd.three_sum(E, h, e, f, i, some, ap1, ap2, Fd.gear_three(s, o1, gp, v, E, h, gear)))
    case P.R0{} row2:
      Empty.absurd(F.Waits(l, E, h, row2), shut)
'''
ds = ['', '{e}', '{e, i}', '{e, i, j}']
rs = ['', '{x}', '{x, y}', '{x, y, m}']
for r in (1, 2, 3):
    for w in range(4):
        if w != r:
            W = f'F.W{w}{ds[w] or "{}"}'
            s += f'''    case P.R{r}{rs[r]} {W}:
      Empty.absurd(F.Waits(l, E, h, {W}), rid)
'''
s += '''
# ---- As often as it goes ----

# all: what is on the belt or waits; six at most wait.
#= Fix = +k: Nat, +qq: Nat, +base: Nat, +tot: Nat, +all: Nat
#= fix = k, qq, base, tot, all
#= Three = M.Both(M.Both(S.Dues(row, k, qq, base, tot), S.Spaced(row, h)), M.Both(S.Due(k, qq, base, S.on(row, tot), E), P.Rides(o1, v, r, row, low)))
#= Two = M.Both({Nat.add(lv, S.on(row, tot)) == all : Nat}, T.Le(lv, 6n))
#= Loop = +lv: Nat, +ct: Nat, +row: F.Row
def Poured($Env, $Fly, $Fix, +f: G.Fill) -> Type:
  &lv:Nat -> &ct:Nat -> &r:P.Ride -> &row:F.Row -> &low:U32 -> &n4:Nat -> &todo:+List<Nat> -> {f == G.Fill{lv, ct, $Pw} : G.Fill} & (Du.Ord(todo, P.nap1(r, n4)) & M.Both($Three, M.Both($Two, F.Waits(lv, E, h, row))))

#= Fill = G.fill.go(n, $Parts, t, Some{4n}, Game.South{}, 5n, 1n, 0n,
#= Goal = Poured($env, $fly, $fix, $Fill
#= Next = @+lv:Nat -> @+ct:Nat -> @+r:P.Ride -> @+row:F.Row -> @+low:U32 -> @+n4:Nat -> @+todo:+List<Nat> -> @ord:Du.Ord(todo, P.nap1(r, n4)) -> @+three:$Three -> @+two:$Two -> @+wt:F.Waits(lv, E, h, row) -> $Goal G.Fill{lv, ct, $Pw}))

def some_e(+E: Nat, +k: Nat, +q: Nat, +h: Nat, +gear: T.Le(1n, E)) -> T.Le(1n, E):
  gear

def less_waits(+lv: Nat, +o: T.Le(1n+lv, 6n)) -> T.Le(lv, 6n):
  A.le_trans(lv, 1n+lv, 6n, A.le_succ(lv), o)

def pushed(+row: F.Row, +tot: Nat, +E: Nat, +h: Nat, +lv: Nat, +all: Nat, room: F.Room(row), +o: {Nat.add(1n+lv, S.on(row, tot)) == all : Nat}) -> {Nat.add(lv, S.on(F.push(row, E, h), tot)) == all : Nat}:
  %Equal.sym(Nat, S.on(F.push(row, E, h), tot), 1n+S.on(row, tot), S.on_push(row, tot, E, h, room)) : {Nat.add(lv, _) == all : Nat}
  Equal.trans(Nat, Nat.add(lv, 1n+S.on(row, tot)), 1n+Nat.add(lv, S.on(row, tot)), all, A.add_succ(lv, S.on(row, tot)), o)

def due_push(+row: F.Row, +tot: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, room: F.Room(row), +o: S.Due(k, qq, base, S.on(row, tot), E)) -> S.Due(k, qq, base, S.on(F.push(row, E, h), tot), E):
  %Equal.sym(Nat, S.on(F.push(row, E, h), tot), 1n+S.on(row, tot), S.on_push(row, tot, E, h, room)) : S.Due(k, qq, base, _, E)
  S.due_more(k, qq, base, S.on(row, tot), E, o)

#= Hyps = +gear: $Gear, +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E)
#= hyps = gear, sz, some
def round_got($Env, $Fly, $Fix, $Vary, +n: Nat, $Loop, $Hyps, ord: Du.Ord(todo, P.nap1(r, n4)), +dues: S.Dues(row, k, qq, base, tot), +spaced: S.Spaced(row, h), +due: S.Due(k, qq, base, S.on(row, tot), E), +rid: P.Rides(o1, v, r, row, low), +sum: {Nat.add(1n+lv, S.on(row, tot)) == all : Nat}, +six: T.Le(1n+lv, 6n), got: Fed($env, r, low, n4, todo), then: $Next) -> $Goal G.fed($Give, 1n+lv, 1n, ct, $Pw))):
  match got:
    case Inl{g0}:
      (its, free_) = g0
      +free = {free_ : Fd.Free(r)}
      +rm = {Fd.room(r, row, o1, v, low, free, rid) : F.Room(row)}
      %Equal.sym(Maybe<&2, G.Work>, $Give, Some{$P1}, its) : $Goal G.fed(_, 1n+lv, 1n, ct, $Pw)))
      %Equal.sym(Nat, Nat.sub(lv, 0n), lv, Fd.sub_zero(lv)) : $Goal G.Fill{_, 1n+ct, $P1}))
      then(lv, 1n+ct, Fd.more(r), F.push(row, E, h), Fd.low_at(r, low), 0n, $Woken,
        (%Equal.sym(Nat, P.nap1(Fd.more(r), 0n), 0n, Fd.awake_more(r)) : Du.Ord($Woken, _); Du.ord_woke(P.nap1(r, n4), todo, ord)),
        ((S.dues_push(row, k, qq, base, tot, E, h, sz, rm, due, dues), S.spaced_push(row, E, h, rm, some, spaced)),
          (due_push(row, tot, E, h, k, qq, base, rm, due), Fd.rides_more(r, row, s, gp, o1, v, E, h, low, Fd.low_at(r, low), {==}, gear, free, rid))),
        (pushed(row, tot, E, h, lv, all, rm, sum), less_waits(lv, six)), Fd.waits_push(row, lv, E, h, S.some_h(k, qq, E, h, sz), rm))
    case Inr{g1}:
      (its, shut) = g1
      %Equal.sym(Maybe<&2, G.Work>, $Give, None{}, its) : $Goal G.fed(_, 1n+lv, 1n, ct, $Pw)))
      then(1n+lv, ct, r, row, low, n4, todo, ord, ((dues, spaced), (due, rid)), (sum, six), waits(r, row, 1n+lv, $fly, low, gear, shut, spaced, rid))

def round(lv: Nat, $Env, $Fly, $Fix, $Vary, +n: Nat, +ct: Nat, +row: F.Row, $Hyps, ord: Du.Ord(todo, P.nap1(r, n4)), +three: $Three, +two: $Two, then: $Next) ->
    Poured($env, $fly, $fix, G.fill.go(1n+n, $Parts, t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.Fill{lv, ct, $Pw})):
  match lv:
    case 0n:
      then(0n, ct, r, row, low, n4, todo, ord, three, two, Unit{})
    case 1n++x:
      ((dues, spaced), (due, rid)) = three
      (sum, six) = two
      %Equal.sym(Bool, Nat.is_le(1n, 1n+x), True{}, Fd.one_in(x)) : $Goal G.fed(G.ripe_give(_, $Parts, t, Some{4n}, Game.South{}, B.supply(5n), 0n, $Pw), 1n+x, 1n, ct, $Pw)))
      round_got($env, $fly, $fix, r, low, n4, todo, n, x, ct, row, $hyps, ord, dues, spaced, due, rid, sum, six, feeds(r, $env, low, n4, todo), then)

#= Again = +l2 => +c2 => +r2 => +row2 => +w2 => +m2 => +t2 => h1 => +h2 => +h3 => +h4 =>
def rounds(n: Nat, $Env, $Fly, $Fix, $Vary, $Loop, $Hyps, ord: Du.Ord(todo, P.nap1(r, n4)), +three: $Three, +two: $Two, +wt: F.Waits(lv, E, h, row)) -> $Goal G.Fill{lv, ct, $Pw})):
  match n:
    case 0n:
      (lv, (ct, (r, (row, (low, (n4, (todo, ({==}, (ord, (three, (two, wt)))))))))))
    case 1n++m:
      round(lv, $env, $fly, $fix, r, low, n4, todo, m, ct, row, $hyps, ord, three, two,
        $Again rounds(m, $env, $fly, $fix, r2, w2, m2, t2, l2, c2, row2, $hyps, h1, h2, h3, h4))

# All six rounds.
def fills($Env, $Fly, $Fix, $Vary, +lv: Nat, +row: F.Row, $Hyps, ord: Du.Ord(todo, P.nap1(r, n4)), +three: $Three, +two: $Two) -> Poured($env, $fly, $fix, G.fill.go(6n, $Parts, t, Some{4n}, Game.South{}, 5n, 1n, 0n, G.Fill{lv, 0n, $Pw})):
  round(lv, $env, $fly, $fix, r, low, n4, todo, 5n, 0n, row, $hyps, ord, three, two,
    $Again rounds(5n, $env, $fly, $fix, r2, w2, m2, t2, l2, c2, row2, $hyps, h1, h2, h3, h4))
'''
s = s.replace('''def some_e(+E: Nat, +k: Nat, +q: Nat, +h: Nat, +gear: T.Le(1n, E)) -> T.Le(1n, E):
  gear

''', '')
print(s, end='')
