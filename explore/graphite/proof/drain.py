"""Writes drain.src: the turns of the belts of the three-press print that never hand on coal.

  python3 explore/graphite/proof/drain.py > explore/graphite/proof/drain.src
"""
print('''#include trio.inc

# The turns of the two belts out of the three-press print, of the belt that stays empty and of
# what takes the graphite: what is on them afterwards, as plain functions of what was.
# Written by explore/graphite/proof/drain.py and pre.py.

# What a belt holds after its turn, and what has been sold by then.
type Dr is Data:
  Dr{u: P.Ride, low: U32, sold: Nat}

# c: whether its first item, at y, is at the end. What takes it never refuses.
def out1(c: Bool, +y: U32, +low: U32, +sold: Nat) -> Dr:
  match c:
    case True{}:
      Dr{P.R0{}, low, 1n+sold}
    case False{}:
      Dr{P.R1{y}, y, sold}

def out2(c: Bool, +y: U32, +q: U32, +s: U32, +low: U32, +sold: Nat) -> Dr:
  match c:
    case True{}:
      out1(U32.is_le(M.one(), M.lead(q, s, M.one())), M.lead(q, s, M.one()), low, 1n+sold)
    case False{}:
      Dr{P.R2{y, M.follow(q, y, s, M.one())}, M.lower(y, M.follow(q, y, s, M.one())), sold}

def out3(c: Bool, +y: U32, +q: U32, +z: U32, +s: U32, +low: U32, +sold: Nat) -> Dr:
  match c:
    case True{}:
      out2(U32.is_le(M.one(), M.lead(q, s, M.one())), M.lead(q, s, M.one()), z, s, low, 1n+sold)
    case False{}:
      Dr{P.R3{y, M.follow(q, y, s, M.one()), M.follow(z, M.follow(q, y, s, M.one()), s, M.one())},
        M.lower(M.lower(y, M.follow(q, y, s, M.one())), M.follow(z, M.follow(q, y, s, M.one()), s, M.one())), sold}

def drain(r: P.Ride, +s: U32, +low: U32, +sold: Nat) -> Dr:
  match r:
    case P.R0{}:
      Dr{P.R0{}, low, sold}
    case P.R1{+x}:
      out1(U32.is_le(M.one(), M.lead(x, s, M.one())), M.lead(x, s, M.one()), low, sold)
    case P.R2{+x, +q}:
      out2(U32.is_le(M.one(), M.lead(x, s, M.one())), M.lead(x, s, M.one()), q, s, low, sold)
    case P.R3{+x, +q, +z}:
      out3(U32.is_le(M.one(), M.lead(x, s, M.one())), M.lead(x, s, M.one()), q, z, s, low, sold)

def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

#= MidU = +b: Bool, +low4: U32, +n4: Nat
#= midu = b, low4, n4
#= EndsV = +r: P.Ride, +low7: U32, +n7: Nat, +low8: U32, +n8: Nat, +n9: Nat
#= endsv = r, low7, n7, low8, n8, n9
''')
for i, sink, mid, ends, args, params, ride, low, nap in (
        (4, 10, 'b, u2, low2, 0n', '$ends', '$midu, b2, $lifts, $ends', '$MidU, +b2: Bool, $Lifts, $Ends', 'u', 'low4', 'n4'),
        (8, 11, '$mid', 'r, low7, n7, u2, low2, 0n, n9', '$mid, b2, $lifts, $endsv', '$Mid, +b2: Bool, $Lifts, $EndsV', 'v', 'low8', 'n8')):
    F = '$pressA, $pressB, $pressC, ' + args
    P_ = '$PressA, $PressB, $PressC, ' + params
    held = lambda r: ('b, %s, low4, n4, b2, $lifts, $ends' % r) if i == 4 else ('$mid, b2, $lifts, r, low7, n7, %s, low8, n8, n9' % r)
    ln = f'B.Lane{{{i}n, Some{{{sink}n}}, Game.South{{}}}}'
    W = lambda r: f'G.Work{{cells3($pressA, $pressB, $pressC, {held(r)}), done, rest, sold, False{{}}, False{{}}}}'
    leave = f'G.exits(c, $Pt, tk, {ln}, 0n, {W("u")})'
    print(f'''# ---- Belt {i} ----

def put{i}(d: Dr, {P_}, $Lists) -> G.Work:
  match d:
    case Dr{{+u2, +low2, +s2}}:
      G.Work{{cells3($pressA, $pressB, $pressC, {mid}, b2, $lifts, {ends}), {i}n <> done, rest, s2, False{{}}, False{{}}}}

def one{i}(c: Bool, $PlantT, {P_}, +tk: B.Tick, $Lists, +sold: Nat, +u: P.Ride, +y: U32) ->
    {{G.settle({i}n, G.one.go({leave}, 0n, y, {W("u")})) == put{i}(out1(c, y, {low}, sold), {F}, rest, done) : G.Work}}:
  match c:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def two{i}(c: Bool, $PlantT, {P_}, +tk: B.Tick, $Lists, +sold: Nat, +u: P.Ride, +y: U32, +q: U32) ->
    {{G.settle({i}n, G.two.go({leave}, 0n, y, 0n, q, s, M.one(), $Pt, tk, {ln}, {W("u")})) == put{i}(out2(c, y, q, s, {low}, sold), {F}, rest, done) : G.Work}}:
  match c:
    case True{{}}:
      one{i}(U32.is_le(M.one(), M.lead(q, s, M.one())), $plantT, {F}, tk, rest, done, 1n+sold, u, M.lead(q, s, M.one()))
    case False{{}}:
      {{==}}

def three{i}(c: Bool, $PlantT, {P_}, +tk: B.Tick, $Lists, +sold: Nat, +u: P.Ride, +y: U32, +q: U32, +z: U32) ->
    {{G.settle({i}n, G.three.go({leave}, 0n, y, 0n, q, 0n, z, s, M.one(), $Pt, tk, {ln}, {W("u")})) == put{i}(out3(c, y, q, z, s, {low}, sold), {F}, rest, done) : G.Work}}:
  match c:
    case True{{}}:
      two{i}(U32.is_le(M.one(), M.lead(q, s, M.one())), $plantT, {F}, tk, rest, done, 1n+sold, u, M.lead(q, s, M.one()), z)
    case False{{}}:
      {{==}}

# With nothing on it, it may fall asleep.
def after{i}(u: P.Ride, {P_}, $PlantT, $Lists, +sold: Nat) -> G.Work:
  match u:
    case P.R0{{}}:
      G.requeue(Nat.is_eq(dozed({nap}), 60n), G.Belt{{G.Empty{{}}, M.one(), dozed({nap})}}, {i}n, {W("P.R0{}")})''')
    for pat in ('P.R1{+x}', 'P.R2{+x, +q}', 'P.R3{+x, +q, +z}'):
        print(f'    case {pat}:\n      put{i}(drain({pat.replace("+", "")}, s, {low}, sold), {F}, rest, done)')
    print(f'''
def turn{i}(u: P.Ride, $PlantT, {P_}, +tk: B.Tick, $Lists, +sold: Nat) ->
    {{G.visit(Some{{belt(0n, u, {low}, {nap})}}, Some{{G.Track{{s, False{{}}, Game.South{{}}, Some{{{sink}n}}, False{{}}}}}}, $Pt, tk, {i}n, {W("u")}) == after{i}(u, {F}, $plantT, rest, done, sold) : G.Work}}:
  match u:
    case P.R0{{}}:
      {{==}}
    case P.R1{{+x}}:
      one{i}(U32.is_le(M.one(), M.lead(x, s, M.one())), $plantT, {F}, tk, rest, done, sold, P.R1{{x}}, M.lead(x, s, M.one()))
    case P.R2{{+x, +q}}:
      two{i}(U32.is_le(M.one(), M.lead(x, s, M.one())), $plantT, {F}, tk, rest, done, sold, P.R2{{x, q}}, M.lead(x, s, M.one()), q)
    case P.R3{{+x, +q, +z}}:
      three{i}(U32.is_le(M.one(), M.lead(x, s, M.one())), $plantT, {F}, tk, rest, done, sold, P.R3{{x, q, z}}, M.lead(x, s, M.one()), q, z)
''')
