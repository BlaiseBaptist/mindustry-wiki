"""Prints explore/fluids/proof/duobelt.src: python3 explore/fluids/proof/duobelt.py > explore/fluids/proof/duobelt.src"""
s = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./FluidIn.bend as In
import ./FluidSums.bend as F
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# The turn of the titanium belt of FluidDuo: it offers its first item to the gate.
# Written by explore/fluids/proof/pre.py from duobelt.src, which duobelt.py writes.

#= Env = +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat
#= env = z, ws, vs, t, p, q, n5
#= Lists = +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>
#= lists = c, rest, done
#= Two = +a: Nat, +b: Nat
#= Parts = Du.parts(z, ws, vs)
#= ride = B.Lane{4n, Some{2n}, Game.South{}}
#= Held = Du.work(z, a, b, p, q, c, n5, done, rest)
#= Offer = G.leave(x, $Parts, t, $ride, 0n, $Held)
#= Maybe = Maybe<&2, G.Work>

def Full(+a: Nat, +b: Nat) -> Data:
  M.Both({a == 10n : Nat}, {b == 10n : Nat})

# What becomes of an item at the end of the belt: one of the makers takes it, or both are full.
def Taken($Env, $Lists, $Two, +got: $Maybe) -> Type:
  (&a2:Nat -> &b2:Nat -> {got == Some{Du.work(z, a2, b2, p, q, c, n5, done, rest)} : $Maybe} & M.Both({Nat.add(a2, b2) == 1n+Nat.add(a, b) : Nat}, M.Both(T.Le(a2, 10n), T.Le(b2, 10n)))) | ({got == None{} : $Maybe} & Full(a, b))

#= End = G.exits(True{}, $Parts, t, $ride, 0n, $Held)
def take1(b: Nat, $Env, $Lists, +ok: T.Le(b, 10n)) -> Taken($env, $lists, 10n, b, G.exits(True{}, $Parts, t, $ride, 0n, Du.work(z, 10n, b, p, q, c, n5, done, rest))):
  match b:
'''
for b in range(10):
    s += f'''    case {b}n:
      Inl{{(10n, ({b+1}n, ({{==}}, ({{==}}, ({{==}}, {{==}})))))}}
'''
s += '''    case 10n:
      Inr{({==}, ({==}, {==}))}
    case 11n++i:
      Empty.absurd(Taken($env, $lists, 10n, 11n+i, G.exits(True{}, $Parts, t, $ride, 0n, Du.work(z, 10n, 11n+i, p, q, c, n5, done, rest))), M.clash(ok))

def take(a: Nat, $Env, $Lists, +b: Nat, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n)) -> Taken($env, $lists, a, b, $End):
  match a:
'''
for a in range(10):
    s += f'''    case {a}n:
      Inl{{({a+1}n, (b, ({{==}}, ({{==}}, ({{==}}, okb)))))}}
'''
s += '''    case 10n:
      take1(b, $env, $lists, okb)
    case 11n++i:
      Empty.absurd(Taken($env, $lists, 11n+i, b, G.exits(True{}, $Parts, t, $ride, 0n, Du.work(z, 11n+i, b, p, q, c, n5, done, rest))), M.clash(oka))

# The first item at x: a maker takes it, or it isn't at the end, or both makers are full.
#= Gone = (&a2:Nat -> &b2:Nat -> {$Offer == Some{Du.work(z, a2, b2, p, q, c, n5, done, rest)} : $Maybe} & M.Both({Nat.add(a2, b2) == 1n+Nat.add(a, b) : Nat}, M.Both(T.Le(a2, 10n), T.Le(b2, 10n)))) | ({$Offer == None{} : $Maybe} & ({U32.is_le(M.one(), x) == False{} : Bool} | Full(a, b)))
def Went($Env, $Lists, $Two, +x: U32) -> Type:
  $Gone

def went_on($Env, $Lists, $Two, +x: U32, +its: {$Offer == $End : $Maybe}, got: Taken($env, $lists, a, b, $End)) -> Went($env, $lists, a, b, x):
  match got:
    case Inl{g}:
      (+a2, g1) = g
      (+b2, g2) = g1
      (e, facts) = g2
      Inl{(a2, (b2, (Equal.trans($Maybe, $Offer, $End, Some{Du.work(z, a2, b2, p, q, c, n5, done, rest)}, its, e), facts)))}
    case Inr{g}:
      (e, full) = g
      Inr{(Equal.trans($Maybe, $Offer, $End, None{}, its, e), Inr{full})}

def went_if(c0: Bool, $Env, $Lists, $Two, +x: U32, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +ec: {U32.is_le(M.one(), x) == c0 : Bool}, +its: {$Offer == G.exits(c0, $Parts, t, $ride, 0n, $Held) : $Maybe}) -> Went($env, $lists, a, b, x):
  match c0:
    case True{}:
      went_on($env, $lists, a, b, x, its, take(a, $env, $lists, b, oka, okb))
    case False{}:
      Inr{(its, Inl{ec})}

def went($Env, $Lists, $Two, +x: U32, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n)) -> Went($env, $lists, a, b, x):
  went_if(U32.is_le(M.one(), x), $env, $lists, a, b, x, oka, okb, {==}, {==})

# ---- The first item stays ----

#= Fly = +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat
#= fly = s, o1, gp, v, E, h
#= Gear = P.Gear(s, o1, gp, v, E, h)
#= Sup = +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat
#= sup = k, qq, base, x0, n, left, lefu
#= Hyps = +gear: $Gear, +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu)
#= hyps = gear, sz, some, hx, near
#= tot = Nat.add(Nat.add(a, b), n)
#= Kept = &two:F.Row -> (M.Both(M.Both(S.Dues(two, k, qq, Nat.add(base, x0), $tot), S.Spaced(two, h)), {S.on(two, $tot) == S.on(row, $tot) : Nat}) & F.Kept(F.slide(row, h), two, E, h))

def full_due($Fly, $Sup, $Two, $Hyps, full: Full(a, b)) -> S.Due(k, qq, Nat.add(base, x0), $tot, E):
  (ea, eb) = full
  %Equal.sym(Nat, a, 10n, ea) : S.Due(k, qq, Nat.add(base, x0), Nat.add(Nat.add(_, b), n), E)
  %Equal.sym(Nat, b, 10n, eb) : S.Due(k, qq, Nat.add(base, x0), Nat.add(Nat.add(10n, _), n), E)
  S.due_full(k, qq, Nat.add(base, x0), n, left, lefu, E, h, sz, near)

def stays($Fly, $Sup, $Two, +row: F.Row, +x: U32, $Hyps, +at: P.Near(o1, v, x, A.pred(F.first_of(row))), +dues: S.Dues(row, k, qq, base, $tot), +spaced: S.Spaced(row, h),
  why: {U32.is_le(M.one(), x) == False{} : Bool} | Full(a, b)) -> $Kept:
  match why:
    case Inl{e}:
      (F.slide(row, h), (((S.dues_slide(row, k, qq, base, x0, $tot, E, h, hx, sz, spaced, dues), S.spaced_slide(row, h, D.still_to_go(A.pred(F.first_of(row)), o1, x, v, D.speed_one(o1, gp, s, v, h, P.gear_speed(s, o1, gp, v, E, h, gear)), at, e))), S.on_kept(row, $tot, h)), Inl{{==}}))
    case Inr{full}:
      (F.anew(row, E, h), (((S.dues_anew(row, k, qq, Nat.add(base, x0), $tot, E, h, sz, full_due($fly, $sup, a, b, $hyps, full)), S.spaced_anew(row, E, h, some)), S.on_anew(row, $tot, E, h)), Inr{In.anew_slide(row, E, h)}))

# ---- How the turn ends ----

# Belt 4 is still in the order, or it falls asleep.
def Placed($Env, $Lists, $Two, +r: P.Ride, +low: U32, +nap: Nat, +j: G.Work) -> Type:
  ({Nat.is_eq(P.nap1(r, nap), 60n) == False{} : Bool} & {j == Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, 4n <> done, rest) : G.Work}) | ({Nat.is_eq(P.nap1(r, nap), 60n) == True{} : Bool} & {j == Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, done, M.swap(rest)) : G.Work})

# tot2: the crafts done and the items in the makers. all: and those on the belt.
#= Facts = M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), M.Both(M.Both(S.Dues(row, k, qq, Nat.add(base, x0), $tot), S.Spaced(row, h)), M.Both({S.on(row, $tot) == all : Nat}, P.Rides(o1, v, r, row, low))))
def Rolled($Env, $Lists, $Fly, $Sup, +all: Nat, +j: G.Work) -> Type:
  &a:Nat -> &b:Nat -> &r:P.Ride -> &row:F.Row -> &low:U32 -> &nap:Nat -> Placed($env, $lists, a, b, r, low, nap, j) & $Facts

#= Goal = Rolled($env, $lists, $fly, $sup, all, G.settle(4n,
#= Ride = +r: P.Ride, +low: U32, +row: F.Row
def awake_on(r: P.Ride, +e: {P.nap1(r, 0n) == 0n : Nat}) -> {Nat.is_eq(P.nap1(r, 0n), 60n) == False{} : Bool}:
  %Equal.sym(Nat, P.nap1(r, 0n), 0n, e) : {Nat.is_eq(_, 60n) == False{} : Bool}
  {==}

#= Ends = +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +dues: S.Dues($Row k, qq, base, $tot), +spaced: S.Spaced($Row h), +cnt: {S.on($Row $tot) == all : Nat}
def rolls($Env, $Lists, $Fly, $Sup, +all: Nat, $Two, $Ride, $Hyps, +awake: {P.nap1(r, 0n) == 0n : Nat}, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +cnt: {S.on(row, $tot) == all : Nat}, rid: P.Rides(o1, v, r, F.slide(row, h), low), kept: $Kept) ->
    Rolled($env, $lists, $fly, $sup, all, Du.work(z, a, b, p, q, P.belt1(r, low, 0n), n5, 4n <> done, rest)):
  (+two, both) = kept
  (facts, how) = both
  ((dues, spaced), same) = facts
  (a, (b, (r, (two, (low, (0n, (Inl{(awake_on(r, awake), {==})}, ((oka, okb), ((dues, spaced), (Equal.trans(Nat, S.on(two, $tot), S.on(row, $tot), all, same, cnt), P.rides_kept(r, F.slide(row, h), two, s, gp, o1, v, E, h, low, gear, rid, how)))))))))))

def dues_to(row: F.Row, +k: Nat, +qq: Nat, +base: Nat, +n: Nat, +a: Nat, +b: Nat, +a2: Nat, +b2: Nat, +e: {Nat.add(a2, b2) == 1n+Nat.add(a, b) : Nat}, d: S.Dues(row, k, qq, base, 1n+$tot)) -> S.Dues(row, k, qq, base, Nat.add(Nat.add(a2, b2), n)):
  %Equal.sym(Nat, Nat.add(a2, b2), 1n+Nat.add(a, b), e) : S.Dues(row, k, qq, base, Nat.add(_, n))
  d

def on_to(row: F.Row, +n: Nat, +all: Nat, +a: Nat, +b: Nat, +a2: Nat, +b2: Nat, +e: {Nat.add(a2, b2) == 1n+Nat.add(a, b) : Nat}, c: {S.on(row, 1n+$tot) == all : Nat}) -> {S.on(row, Nat.add(Nat.add(a2, b2), n)) == all : Nat}:
  %Equal.sym(Nat, Nat.add(a2, b2), 1n+Nat.add(a, b), e) : {S.on(row, Nat.add(_, n)) == all : Nat}
  c

#= dummy = z, ws, True{}, True{}, True{}, True{}, s, None{}, False{}, o1, gp, v, k, E, h
#= All = $Env, $Lists, $Fly, $Sup, +all: Nat, $Two
#= al = $env, $lists, $fly, $sup, all, a, b
#= al2 = $env, $lists, $fly, $sup, all, a2, b2
#= Oks = +oka: T.Le(a, 10n), +okb: T.Le(b, 10n)
#= Offers = +x: U32, +ex: {M.lead(q1, s, M.one()) == x : U32}, got: Went($env, $lists, a, b, x)
'''
f = {1: 'one', 2: 'two', 3: 'three'}
ys = {1: [], 2: ['y1'], 3: ['y1', 'y2']}
es = {1: ['e'], 2: ['e', 'f'], 3: ['e', 'f', 'i']}
for n in (1, 2, 3):
    row = f'F.W{n}{{{", ".join(es[n])}}}'
    vs = ['q1'] + ys[n]
    R = f'P.R{n}{{{", ".join(vs)}}}'
    vt = ', '.join(f'+{v}: U32' for v in vs) + ', +low: U32, ' + ', '.join(f'+{e}: Nat' for e in es[n])
    va = ', '.join(vs) + ', low, ' + ', '.join(es[n])
    facts = f'+dues: S.Dues({row}, k, qq, base, $tot), +spaced: S.Spaced({row}, h), +cnt: {{S.on({row}, $tot) == all : Nat}}, +rid: P.Rides(o1, v, {R}, {row}, low)'
    items = ''.join(f', 0n, {y}' for y in ys[n])
    tail = {1: '$Held', 2: 's, M.one(), $Parts, t, $ride, $Held', 3: 's, M.one(), $Parts, t, $ride, $Held'}[n]
    go = lambda o: f'$Goal G.{f[n]}.go({o}, 0n, x{items}, {tail})))'
    # moved ride
    xs = ['x'] + [f'z{i+1}' for i in range(n - 1)]
    lets = ''
    follow = lambda y, x: f'M.follow({y}, {x}, s, M.one())'
    if n > 1:
        lets += f'      +z1 = {{{follow("y1", "x")} : U32}}\n'
    if n > 2:
        lets += f'      +z2 = {{{follow("y2", "z1")} : U32}}\n'
    hole = ['_'] + ([follow('y1', '_')] if n > 1 else []) + ([follow('y2', follow('y1', '_'))] if n > 2 else [])
    lowof = lambda v: v[0] if n == 1 else (f'M.lower({v[0]}, {v[1]})' if n == 2 else f'M.lower(M.lower({v[0]}, {v[1]}), {v[2]})')
    R2 = f'P.R{n}{{{", ".join(xs)}}}'
    lw = lowof(xs)
    slid = f'F.slide({row}, h)'
    near = {1: 'T.second(P.In(x), P.Near(o1, v, x, A.pred(e)), T.first(M.Both(P.In(x), P.Near(o1, v, x, A.pred(e))), P.Near(o1, v, x, A.pred(e)), moved))',
            2: f'In.first2(o1, v, x, z1, A.pred(e), F.moved(f, A.pred(e), h), {lw}, moved)',
            3: f'In.first3(o1, v, x, z1, z2, A.pred(e), F.moved(f, A.pred(e), h), F.moved(i, F.moved(f, A.pred(e), h), h), {lw}, moved)'}[n]
    if n == 1:
        gone = f'''      (a2, (b2, (P.R0{{}}, (F.W0{{}}, (M.one(), (0n, (Inl{{({{==}}, {{==}})}}, ((oka2, okb2), ((Unit{{}}, Unit{{}}), (on_to(F.W0{{}}, n, all, a, b, a2, b2, more1, cnt), Unit{{}}))))))))))
'''
    else:
        m = n - 1
        row1 = f'F.W{m}{{{", ".join(es[n][1:])}}}'
        d = {2: 'T.second(S.Due(k, qq, base, $tot, e), S.Due(k, qq, base, 1n+$tot, f), dues)',
             3: 'T.second(S.Due(k, qq, base, $tot, e), M.Both(S.Due(k, qq, base, 1n+$tot, f), S.Due(k, qq, base, 2n+$tot, i)), dues)'}[n]
        sp = {2: 'spaced2(e, f, h, spaced)', 3: 'spaced3(e, f, i, h, spaced)'}[n]
        drop = {2: 'In.drop2(o1, v, q1, y1, e, f, low, rid)', 3: 'In.drop3(o1, v, q1, y1, y2, e, f, i, low, rid)'}[n]
        gone = f'''      {f[m]}_turn($al2, {", ".join(vs[1:])}, low, {", ".join(es[n][1:])}, $hyps, oka2, okb2, dues_to({row1}, k, qq, base, n, a, b, a2, b2, more1, {d}), {sp}, on_to({row1}, n, all, a, b, a2, b2, more1, cnt), {drop})
'''
    if n == 2:
        s += '''
def spaced2(+e: Nat, +f: Nat, +h: Nat, o: S.Spaced(F.W2{e, f}, h)) -> S.Spaced(F.W1{f}, h):
  (some, ap) = o
  F.after_one(e, h, f, some, ap)

def spaced3(+e: Nat, +f: Nat, +i: Nat, +h: Nat, o: S.Spaced(F.W3{e, f, i}, h)) -> S.Spaced(F.W2{f, i}, h):
  (some, (ap, ap2)) = o
  (F.after_one(e, h, f, some, ap), ap2)
'''
    s += f'''
def {f[n]}_ends($All, {vt}, $Hyps, $Oks, {facts}, $Offers) -> {go('$Offer')}:
  match got:
    case Inl{{g}}:
      (+a2, g1) = g
      (+b2, g2) = g1
      (+its, g3) = g2
      (+more1, g4) = g3
      (+oka2, okb2_) = g4
      +okb2 = {{okb2_ : T.Le(b2, 10n)}}
      %Equal.sym($Maybe, $Offer, Some{{Du.work(z, a2, b2, p, q, c, n5, done, rest)}}, its) : {go('_')}
{gone}    case Inr{{g}}:
      (+its, why) = g
      %Equal.sym($Maybe, $Offer, None{{}}, its) : {go('_')}
{lets}      +moved = {{(%ex : P.Rides(o1, v, P.R{n}{{{", ".join(hole)}}}, {slid}, {lowof(hole)}); In.rides_next({R}, {row}, $dummy, low, gear, rid)) : P.Rides(o1, v, {R2}, {slid}, {lw})}}
      rolls($al, {R2}, {lw}, {row}, $hyps, {{==}}, oka, okb, cnt, moved, stays($fly, $sup, a, b, {row}, x, $hyps, {near}, dues, spaced, why))

def {f[n]}_turn($All, {vt}, $Hyps, $Oks, {facts}) -> $Goal G.move{n}(0n, M.lead(q1, s, M.one()){items}, {'' if n == 1 else 's, M.one(), '}$Parts, t, $ride, $Held))):
  {f[n]}_ends($al, {va}, $hyps, oka, okb, dues, spaced, cnt, rid, M.lead(q1, s, M.one()), {{==}}, went($env, $lists, a, b, M.lead(q1, s, M.one()), oka, okb))
'''
s += '''
# ---- The belt's turn ----

def dozed(+n4: Nat) -> Nat:
  M.doze(Nat.is_lt(n4, 60n), n4)

def nods(c0: Bool, $All, +low: U32, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c0 : Bool}, $Oks, +cnt: {$tot == all : Nat}) -> Rolled($env, $lists, $fly, $sup, all, G.requeue(c0, G.Belt{G.Empty{}, M.one(), new}, 4n, $Held)):
  match c0:
    case True{}:
      (a, (b, (P.R0{}, (F.W0{}, (low, (new, (Inr{(ec, {==})}, ((oka, okb), ((Unit{}, Unit{}), (cnt, Unit{}))))))))))
    case False{}:
      (a, (b, (P.R0{}, (F.W0{}, (low, (new, (Inl{(ec, {==})}, ((oka, okb), ((Unit{}, Unit{}), (cnt, Unit{}))))))))))

#= Track = G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}
#= Fl4 = 43003360, o1, gp, v, E, h
#= Al4 = $env, P.belt1(r, low, n4), rest, done, $Fl4, $sup, all
def belt_turn(r: P.Ride, row: F.Row, $Env, +rest: +List<Nat>, +done: +List<Nat>, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, $Sup, +all: Nat, $Two, +low: U32, +n4: Nat, +gear: P.Gear($Fl4), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), $Oks,
  +dues: S.Dues(row, k, qq, base, $tot), +spaced: S.Spaced(row, h), +cnt: {S.on(row, $tot) == all : Nat}, +rid: P.Rides(o1, v, r, row, low)) ->
    Rolled($Al4, G.visit(Some{P.belt1(r, low, n4)}, Some{$Track}, $Parts, t, 4n, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, done, rest))):
  match r row:
    case P.R0{} F.W0{}:
      nods(Nat.is_eq(dozed(n4), 60n), $env, P.belt1(P.R0{}, low, n4), rest, done, $Fl4, $sup, all, a, b, low, dozed(n4), {==}, oka, okb, cnt)
    case P.R1{+x} F.W1{+e}:
      one_turn($env, P.belt1(P.R1{x}, low, n4), rest, done, $Fl4, $sup, all, a, b, x, low, e, $hyps, oka, okb, dues, spaced, cnt, rid)
    case P.R2{+x, +y} F.W2{+e, +i}:
      two_turn($env, P.belt1(P.R2{x, y}, low, n4), rest, done, $Fl4, $sup, all, a, b, x, y, low, e, i, $hyps, oka, okb, dues, spaced, cnt, rid)
    case P.R3{+x, +y, +m} F.W3{+e, +i, +j}:
      three_turn($env, P.belt1(P.R3{x, y, m}, low, n4), rest, done, $Fl4, $sup, all, a, b, x, y, m, low, e, i, j, $hyps, oka, okb, dues, spaced, cnt, rid)
'''
ds = ['', '{e}', '{e, i}', '{e, i, j}']
rs = ['', '{x}', '{x, y}', '{x, y, m}']
for r in range(4):
    for w in range(4):
        if w != r:
            R = f'P.R{r}{rs[r] or "{}"}'
            s += f'''    case {R} F.W{w}{ds[w] or "{}"}:
      Empty.absurd(Rolled($env, P.belt1({R}, low, n4), rest, done, $Fl4, $sup, all, G.visit(Some{{P.belt1({R}, low, n4)}}, Some{{$Track}}, $Parts, t, 4n, Du.work(z, a, b, p, q, P.belt1({R}, low, n4), n5, done, rest))), rid)
'''
import re
s = re.sub(r'#= Ends = .*\n', '', s)
print(s, end='')
