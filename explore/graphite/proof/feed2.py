"""Writes feed2.src: the feed of the print of PressPair, before the turns of a tick.

  python3 explore/graphite/proof/feed2.py > explore/graphite/proof/feed2.src
"""
HEAD = '''#include pair3.inc
import ./PressBring.bend as Bi
import ./PressFeed.bend as Fd

# The feed of the print of PressPair, before the turns of a tick.
# Written by explore/graphite/proof/feed2.py and pre.py.

#= HalfT = +k: Nat, +g: Nat, +left0: Nat, +d0: Nat, +f0: Nat, +left1: Nat, +d1: Nat, +f1: Nat
#= Fixed = $Press0, $Press1, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +n5: Nat
#= fixed = $press0, $press1, b, u, low3, n3, n5
#= Vary = +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>
#= Wk = G.Work{cells($press0, $press1, b, u, low3, n3,
#= Tl = 0n, False{}, False{}}
#= P0 = $Wk r, low4, n4, n5), Nil{}, todo, $Tl
#= Woken = M.wake(Nat.is_eq(nap_of(r, n4), 60n), 4n, todo)
#= P1 = $Wk more(r, 0), low_of(r, low4), 0n, n5), Nil{}, $Woken, $Tl
#= Give = G.give($Parts, tk, Some{4n}, Game.South{}, B.supply(5n), 1n, $P0)

# What the feed gets done: a coal more on the belt, or nothing, and then the belt isn't empty.
def Fed($Plant, $Fixed, $Vary) -> Type:
  ({$Give == Some{$P1} : Maybe<&2, G.Work>} & ({P.len(more(r, 0)) == 1n+P.len(r) : Nat} & (@+x:Nat -> Fd.Wet(more(r, 0), x)))) | ({$Give == None{} : Maybe<&2, G.Work>} & (@+x:Nat -> Fd.Wet(r, x)))
'''

RIDES = [('r1', 'P.R1{x}', '+x: U32', 'x'), ('r2', 'P.R2{x, y}', '+x: U32, +y: U32', 'x, y'), ('r3', 'P.R3{x, y, z}', '+x: U32, +y: U32, +z: U32', 'x, y, z')]


def feed(name, r, params, args):
    now = f'$Wk {r}, low4, n4, n5), Nil{{}}, todo, $Tl'
    woken = f'M.wake(Nat.is_eq(nap_of({r}, n4), 60n), 4n, todo)'
    then = f'Some{{$Wk more({r}, 0), low_of({r}, low4), 0n, n5), Nil{{}}, {woken}, $Tl}}'
    taken = f'G.belt_in(_ && True{{}}, load_of(1n, {r}), 1n, 0, low4)'
    sent = f'G.sent(G.taken({taken}), $Parts, tk, Some{{4n}}, Game.South{{}}, B.supply(5n), 1n, {now})'
    put = f'Some{{G.stored({taken}, Nat.is_eq(nap_of({r}, n4), 60n), Some{{4n}}, {now})}}'
    end = ' : Maybe<&2, G.Work>}'
    eq = lambda c: f'%Equal.sym(Bool, U32.is_le(M.gap(), low4), {c}{{}}, ec)'
    full = name == 'r3'
    yes = (f'''      Inr{{(({eq('True')} : {{{sent} == None{{}}{end}
        {{==}}), w => Unit{{}})}}''' if full else f'''      Inl{{(({eq('True')} : {{{sent} == {then}{end}
        ({eq('True')} : {{{put} == {then}{end}
        {{==}})), ({{==}}, w => Unit{{}}))}}''')
    return f'''
def feed_{name}(c: Bool, $Plant, $Fixed, {params}, +low4: U32, +n4: Nat, +todo: +List<Nat>, +ec: {{U32.is_le(M.gap(), low4) == c : Bool}}) -> Fed($plant, $fixed, {r}, low4, n4, todo):
  match c:
    case False{{}}:
      Inr{{(({eq('False')} : {{{sent} == None{{}}{end}
        {{==}}), w => Unit{{}})}}
    case True{{}}:
{yes}
'''


TAIL = '''
def feeds(r: P.Ride, $Plant, $Fixed, +low4: U32, +n4: Nat, +todo: +List<Nat>) -> Fed($plant, $fixed, r, low4, n4, todo):
  match r:
    case P.R0{}:
      Inl{({==}, ({==}, w => Unit{}))}
    case P.R1{+x}:
      feed_r1(U32.is_le(M.gap(), low4), $plant, $fixed, x, low4, n4, todo, {==})
    case P.R2{+x, +y}:
      feed_r2(U32.is_le(M.gap(), low4), $plant, $fixed, x, y, low4, n4, todo, {==})
    case P.R3{+x, +y, +z}:
      feed_r3(U32.is_le(M.gap(), low4), $plant, $fixed, x, y, z, low4, n4, todo, {==})

# ---- As often as it goes ----

#= Env4 = $Plant, +o1: U32, +gp: U32, +vf: Nat, +k: Nat
#= env4 = $plant, o1, gp, vf, k
#= Same = +left0: Nat, +d0: Nat, +left1: Nat, +d1: Nat, +e: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +h5: Nat, +f6: Nat, +g: Nat
#= same = left0, d0, left1, d1, e, f0, f1, f3, h5, f6, g
#= Bothh = Bi.Halves(k, g, left0, d0, 1n, left1, d1, 1n,
#= AllR = U.All([0n, 0n, 60n, nap_of(u, n3), nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], todo, Nil{})
#= Stock = $Bothh Nat.add(P.len(r), lv), b, a0, a1, e, 1n)
def Poured($Env4, $Fixed, $Same, +f: G.Fill) -> Type:
  &lv:Nat -> &ct:Nat -> &r:P.Ride -> &low4:U32 -> &n4:Nat -> &todo:+List<Nat> -> &f4:Nat -> {f == G.Fill{lv, ct, $P0} : G.Fill} & M.Both($AllR, M.Both($Stock, M.Both(Inward(o1, vf, r, e), Fd.Wet(r, lv))))

#= Fill = G.fill.go(n, $Parts, tk, Some{4n}, Game.South{}, 5n, 1n, 1n,
#= Next = @+lv:Nat -> @+ct:Nat -> @+r:P.Ride -> @+low4:U32 -> @+n4:Nat -> @+todo:+List<Nat> -> @+f4:Nat -> @+all:$AllR -> @+st:$Stock -> @+rid:Inward(o1, vf, r, e) -> @+wet:Fd.Wet(r, lv) -> Poured($env4, $fixed, $same, $Fill G.Fill{lv, ct, $P0}))
#= Gear4 = +gear: Fast(sf, o1, gp, vf)

def inward_more(r: P.Ride, +y: U32, +ey: {0 == y : U32}, +sf: U32, +o1: U32, +gp: U32, +vf: Nat, +e: Nat, $Gear4, rid: Inward(o1, vf, r, e)) -> Inward(o1, vf, more(r, y), e):
  match r:
    case P.R0{}:
      ((%ey : P.In(_); D.k10()), (%Equal.sym(Nat, e, 13n, rid) : D.Near(o1, y, Nat.mul(_, vf))
        anywhere(sf, o1, gp, vf, y, gear)))
    case P.R1{+p}:
      (rid, (%ey : P.In(_); D.k10()))
    case P.R2{+p, +q}:
      (x, y2) = rid
      (x, (y2, (%ey : P.In(_); D.k10())))
    case P.R3{+p, +q, +z}:
      rid

#= Halves_ = $Bothh _, b, a0, a1, e, 1n)
def round_got($Env4, $Fixed, $Same, $Vary, +n: Nat, +lv: Nat, +ct: Nat, +f4: Nat, $Gear4, +all: $AllR, +st: $Bothh Nat.add(P.len(r), 1n+lv), b, a0, a1, e, 1n),
  +rid: Inward(o1, vf, r, e), got: Fed($plant, $fixed, r, low4, n4, todo), then: $Next) -> Poured($env4, $fixed, $same, $Fill G.fed($Give, 1n+lv, 1n, ct, $P0))):
  match got:
    case Inl{g0}:
      (its, both) = g0
      (longer, wet) = both
      %Equal.sym(Maybe<&2, G.Work>, $Give, Some{$P1}, its) : Poured($env4, $fixed, $same, $Fill G.fed(_, 1n+lv, 1n, ct, $P0)))
      %Equal.sym(Nat, Nat.sub(lv, 0n), lv, Fd.sub_zero(lv)) : Poured($env4, $fixed, $same, $Fill G.Fill{_, 1n+ct, $P1}))
      then(lv, 1n+ct, more(r, 0), low_of(r, low4), 0n, $Woken, L.count($Woken, 4n),
        (%Equal.sym(Nat, nap_of(more(r, 0), 0n), 0n, nap_more(r, 0)) : U.All([0n, 0n, 60n, nap_of(u, n3), _, n5, 0n], [f0, f1, 0n, f3, L.count($Woken, 4n), h5, f6], $Woken, Nil{})
          U.woke(4n, Nat.is_eq(nap_of(r, n4), 60n), [0n, 0n, 60n, nap_of(u, n3), nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], todo, Nil{}, {==}, {==}, all)),
        (%Equal.sym(Nat, P.len(more(r, 0)), 1n+P.len(r), longer) : $Bothh Nat.add(_, lv), b, a0, a1, e, 1n)
          (%A.add_succ(P.len(r), lv) : $Halves_
            st)),
        inward_more(r, 0, {==}, sf, o1, gp, vf, e, gear, rid), wet(lv))
    case Inr{g1}:
      (its, wet) = g1
      %Equal.sym(Maybe<&2, G.Work>, $Give, None{}, its) : Poured($env4, $fixed, $same, $Fill G.fed(_, 1n+lv, 1n, ct, $P0)))
      then(1n+lv, ct, r, low4, n4, todo, f4, all, st, rid, wet(1n+lv))

def round(lv: Nat, $Env4, $Fixed, $Same, $Vary, +n: Nat, +ct: Nat, +f4: Nat, $Gear4, +all: $AllR, +st: $Stock,
  +rid: Inward(o1, vf, r, e), then: $Next) -> Poured($env4, $fixed, $same, G.fill.go(1n+n, $Parts, tk, Some{4n}, Game.South{}, 5n, 1n, 1n, G.Fill{lv, ct, $P0})):
  match lv:
    case 0n:
      then(0n, ct, r, low4, n4, todo, f4, all, st, rid, Fd.wet_none(r))
    case 1n++x:
      %Equal.sym(Bool, Nat.is_le(1n, 1n+x), True{}, Fd.one_in(x)) : Poured($env4, $fixed, $same, $Fill G.fed(G.ripe_give(_, $Parts, tk, Some{4n}, Game.South{}, B.supply(5n), 1n, $P0), 1n+x, 1n, ct, $P0)))
      round_got($env4, $fixed, $same, r, low4, n4, todo, n, x, ct, f4, gear, all, st, rid, feeds(r, $plant, $fixed, low4, n4, todo), then)

def rounds(n: Nat, $Env4, $Fixed, $Same, $Vary, +lv: Nat, +ct: Nat, +f4: Nat, $Gear4, +all: $AllR, +st: $Stock,
  +rid: Inward(o1, vf, r, e), +wet: Fd.Wet(r, lv)) -> Poured($env4, $fixed, $same, $Fill G.Fill{lv, ct, $P0})):
  match n:
    case 0n:
      (lv, (ct, (r, (low4, (n4, (todo, (f4, ({==}, (all, (st, (rid, wet)))))))))))
    case 1n++m:
      round(lv, $env4, $fixed, $same, r, low4, n4, todo, m, ct, f4, gear, all, st, rid,
        +l2 => +c2 => +r2 => +w2 => +m2 => +t2 => +k2 => +h1 => +h2 => +h3 => +h4 => rounds(m, $env4, $fixed, $same, r2, w2, m2, t2, l2, c2, k2, gear, h1, h2, h3, h4))

# All six rounds.
def fills($Env4, $Fixed, $Same, $Vary, +lv: Nat, +f4: Nat, $Gear4, +all: $AllR, +st: $Stock,
  +rid: Inward(o1, vf, r, e)) -> Poured($env4, $fixed, $same, G.fill.go(6n, $Parts, tk, Some{4n}, Game.South{}, 5n, 1n, 1n, G.Fill{lv, 0n, $P0})):
  round(lv, $env4, $fixed, $same, r, low4, n4, todo, 5n, 0n, f4, gear, all, st, rid,
    +l2 => +c2 => +r2 => +w2 => +m2 => +t2 => +k2 => +h1 => +h2 => +h3 => +h4 => rounds(5n, $env4, $fixed, $same, r2, w2, m2, t2, l2, c2, k2, gear, h1, h2, h3, h4))
'''
print(HEAD + ''.join(feed(*x) for x in RIDES) + TAIL)
