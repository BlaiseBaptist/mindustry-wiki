"""Writes ManyTurns.src: python3 turns.py > ManyTurns.src"""
ks=['0','1','2','3','8','9','10']
U=[f'u{k}' for k in ks]; Wk=[f'w{k}' for k in ks]; N=['n8','n9','n10']
P=lambda xs:', '.join(f'+{x}: Nat' for x in xs)
v=lambda k,ns: f'O.awake({ns[k]})' if k in('8','9','10') else '1n'
o='''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraOrder.bend as O
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The update order of the 4x2 of PulvManyFour within a tick.
# Written by explore/pulver/many/proof/turns.py and pre.py.
#
# u0 to u3: 1 if the pulverizer still has its turn. u8, u9, u10: the same for the
# belts, whose rest is n8, n9, n10. A turn costs one, and a pulverizer can wake
# a belt, so it counts twice. f turns are enough.

def Fuel(+todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +f: Nat) -> Data:
  @le{len + (u0 + (u1 + (u2 + u3))) <= f}

#: len = Tu.tally(todo, Tu.Each{})
#: lr = Tu.tally(rest, Tu.Each{})
#: s8 = O.slept(n8)
#: s9 = O.slept(n9)
#: s10 = O.slept(n10)
def Seats(+done: +List<Nat>, +todo: +List<Nat>, $US, $NS) -> Data:
  SEATS

def asleep(+n8: Nat, +n9: Nat, +n10: Nat) -> Nat:
  Nat.add(O.slept(n8), Nat.add(O.slept(n9), O.slept(n10)))

def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, $US, $NS) -> Data:
  M.Both(Seats(done, todo, $us, $ns), M.Both(O.Cnt(Tu.Past{14n}, done, todo, 0n), M.Both(O.Room(done, todo, asleep(n8, n9, n10), 10n), Fuel(todo, u0, u1, u2, u3, f))))

'''
def seats(done,todo,us,ns):
    m=dict(zip(['8','9','10'],ns))
    xs=[f'O.Seat(Tu.Of{{{k}n}}, {done}, {todo}, {v(k,m)}, {us[i]})' for i,k in enumerate(ks)]
    r=xs[-1]
    for x in reversed(xs[:-1]): r=f'M.Both({x}, {r})'
    return r
o=o.replace('SEATS',seats('done','todo',U,N))
o=o.replace('#: len',f"#= US = {P(U)}\n#= us = {', '.join(U)}\n#= WS = {P(Wk)}\n#= ws = {', '.join(Wk)}\n#= NS = {P(N)}\n#= ns = {', '.join(N)}\n#: len",1)
tup=lambda xs:''.join('('+x+', ' for x in xs[:-1])+xs[-1]+')'*(len(xs)-1)
H=[f'h{k}' for k in ks]
o+=f'''# The law ord_go: g0 to g10 say what each count loses by this turn.
def less_le(+o: Nat, +u: Nat, +w: Nat, +e: {{u == Nat.add(o, w) : Nat}}) -> T.Le(w, u):
  %Equal.sym(Nat, u, Nat.add(o, w), e) : T.Le(w, _)
  @lin{{w <= o + w}}

# The block stays awake.
law ord_go:
  for +i: Nat
  for +f: Nat
  for +done: +List<Nat>
  for +rest: +List<Nat>
''' + ''.join(f'  for +{x}: Nat\n' for x in U+Wk+N) + '''  for h: Ord(1n+f, done, Con{i, rest}, $us, $ns)
'''+''.join(f"  for +g{k}: {{u{k} == Nat.add(Tu.one(Tu.Of{{{k}n}}, i), w{k}) : Nat}}\n" for k in ks)+'''  Ord(f, Con{i, done}, rest, $ws, $ns)

'''
own=lambda st: tup([st(k) for k in ks])
D='('+tup(H)+', (past, (room, fuel_))) = h'
o+=f'''def ord_go(i, f, done, rest, $us, $ws, $ns, h, {', '.join('g'+k for k in ks)}):
  {D}
  +fuel = {{fuel_ : @le{{(1 + lr) + (u0 + (u1 + (u2 + u3))) <= 1 + f}}}}
  ({tup([f'O.seat_go(Tu.Of{{{k}n}}, i, done, rest, {v(k,dict(zip(["8","9","10"],N)))}, u{k}, w{k}, h{k}, g{k})' for k in ks])},
    (O.cnt_go(Tu.Past{{14n}}, i, done, rest, 0n, past), (O.room_go(i, done, rest, asleep(n8, n9, n10), 10n, room),
      @lin{{lr + (w0 + (w1 + (w2 + w3))) <= f | (1 + lr) + (u0 + (u1 + (u2 + u3))) <= 1 + f : fuel{''.join(f' | w{j} <= u{j} : less_le(Tu.one(Tu.Of{{{j}n}}, i), u{j}, w{j}, g{j})' for j in range(4))}}})))

# After a pulverizer's turn one more turn is free, for a belt it wakes.
def Spare(+rest: +List<Nat>, +w0: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +f: Nat) -> Data:
  @le{{(1 + lr) + (w0 + (w1 + (w2 + w3))) <= f}}

def ord_spare(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, $US, $WS, $NS, h: Ord(1n+f, done, Con{{i, rest}}, $us, $ns), +one: {{Nat.add(u0, Nat.add(u1, Nat.add(u2, u3))) == 1n+Nat.add(w0, Nat.add(w1, Nat.add(w2, w3))) : Nat}}) -> Spare(rest, w0, w1, w2, w3, f):
  {D}
  +fuel = {{(%one : T.Le(Nat.add(1n+Tu.tally(rest, Tu.Each{{}}), _), 1n+f); fuel_) : @le{{(1 + lr) + (1 + (w0 + (w1 + (w2 + w3)))) <= 1 + f}}}}
  @lin{{(1 + lr) + (w0 + (w1 + (w2 + w3))) <= f | (1 + lr) + (1 + (w0 + (w1 + (w2 + w3)))) <= 1 + f : fuel}}

def both_one(c: Bool) -> {{Nat.add(M.ones(Bool.not(c)), M.ones(c)) == 1n : Nat}}:
  match c:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

'''
# wake
for j,k in enumerate(ks[4:]):
    q=4+j
    us2=U[:]; us2[q]=f'Nat.add(u{k}, O.slept(n{k}))'
    ns2=N[:]; ns2[j]='0n'
    wt=f'M.wake(Nat.is_eq(n{k}, 60n), {k}n, todo)'
    st=[]
    for kk in ks:
        vv=v(kk,dict(zip(["8","9","10"],N)))
        if kk==k:
            st.append(f'(%both_one(Nat.is_eq(n{k}, 60n)) : O.Seat(Tu.Of{{{k}n}}, done, {wt}, _, Nat.add(u{k}, O.slept(n{k}))); O.one_more(Nat.is_eq(n{k}, 60n), {k}n, done, todo, O.awake(n{k}), u{k}, {{==}}, h{k}))')
        else:
            st.append(f'O.none_more(Tu.Of{{{kk}n}}, Nat.is_eq(n{k}, 60n), {k}n, done, todo, {vv}, u{kk}, {{==}}, h{kk})')
    slp=lambda n: f'asleep({", ".join(n)})'
    S=['s8','s9','s10']; S2=S[:]; S2[j]='0'
    sm=lambda x:f'({x[0]} + ({x[1]} + {x[2]}))'
    o+=f'''# Belt {k} gets an item: if it slept, it goes to the end of the order.
def ord_wake{k}(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, $US, $NS, +spare: Spare(todo, u0, u1, u2, u3, f), h: Ord(f, done, todo, $us, $ns)) -> Ord(f, done, {wt}, {", ".join(us2)}, {", ".join(ns2)}):
  ({tup(H)}, (past, (room, fuel))) = h
  ({tup(st)},
    (past_more(Nat.is_eq(n{k}, 60n), {k}n, done, todo, {{==}}, past), (O.room_wake(Nat.is_eq(n{k}, 60n), {k}n, done, todo, {slp(N)}, {slp(ns2)}, 10n, room, @lin{{s{k} + {sm(S2)} <= {sm(S)}}}),
      fuel_wake(Nat.is_eq(n{k}, 60n), {k}n, todo, u0, u1, u2, u3, f, spare))))

'''
o=o.replace('# Belt 8 gets','''def past_more(+woke: Bool, +i: Nat, +done: +List<Nat>, +todo: +List<Nat>, +e: {Tu.one(Tu.Past{14n}, i) == 0n : Nat}, +h: O.Cnt(Tu.Past{14n}, done, todo, 0n)) -> O.Cnt(Tu.Past{14n}, done, M.wake(woke, i, todo), 0n):
  %A.mul_zero(M.ones(woke)) : O.Cnt(Tu.Past{14n}, done, M.wake(woke, i, todo), _)
  %e : O.Cnt(Tu.Past{14n}, done, M.wake(woke, i, todo), Nat.mul(M.ones(woke), _))
  O.cnt_wake(Tu.Past{14n}, woke, i, done, todo, 0n, h)

def ones_most(c: Bool) -> T.Le(M.ones(c), 1n):
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

#: lt = Tu.tally(todo, Tu.Each{})
#: wo = M.ones(woke)
def fuel_wake(+woke: Bool, +i: Nat, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +f: Nat, +spare: Spare(todo, u0, u1, u2, u3, f)) -> Fuel(M.wake(woke, i, todo), u0, u1, u2, u3, f):
  %Equal.sym(Nat, Tu.tally(M.wake(woke, i, todo), Tu.Each{}), Nat.add(Tu.tally(todo, Tu.Each{}), Nat.mul(M.ones(woke), 1n)), Tu.tally_wake(woke, i, todo, Tu.Each{})) : T.Le(Nat.add(_, Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), f)
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 1n), M.ones(woke), A.mul_one(M.ones(woke))) : T.Le(Nat.add(Nat.add(Tu.tally(todo, Tu.Each{}), _), Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), f)
  @lin{(lt + wo) + (u0 + (u1 + (u2 + u3))) <= f | (1 + lt) + (u0 + (u1 + (u2 + u3))) <= f : spare | wo <= 1 : ones_most(woke)}

# Belt 8 gets''',1)
# belt's own turn: nap to m
for j,k in enumerate(ks[4:]):
    q=4+j
    ns2=N[:]; ns2[j]='m'
    us1=U[:]; us1[q]='1n'; us0=U[:]; us0[q]='0n'
    S=['s8','s9','s10']; S0=S[:]; S0[j]='0'
    slp=lambda n: f'asleep({", ".join(n)})'
    sm=lambda x:f'({x[0]} + ({x[1]} + {x[2]}))'
    gs=', '.join(['{==}']*7)
    st=[]
    for i,kk in enumerate(ks):
        vv=v(kk,dict(zip(["8","9","10"],N)))
        if kk==k: vv='1n'
        z='0n' if kk==k else vv
        st.append(f'O.seat_nap(Tu.Of{{{kk}n}}, {k}n, done, rest, {vv}, {us1[i]}, {us0[i]}, {z}, h{kk}, {{==}}, {{==}})')
    mot=lambda x: f'Ord(f, M.pick2(c), rest)'
    usn=", ".join(us0)
    def seatsn(done,todo,us,hole):
        m={'8':'n8','9':'n9','10':'n10'}
        xs=[f'O.Seat(Tu.Of{{{kk}n}}, {done}, {todo}, {hole if kk==k else v(kk,m)}, {us[i]})' for i,kk in enumerate(ks)]
        r=xs[-1]
        for x in reversed(xs[:-1]): r=f'M.Both({x}, {r})'
        return r
    def aslp(h):
        x=[f'O.slept({n})' for n in N]; x[j]=h
        return f'Nat.add({x[0]}, Nat.add({x[1]}, {x[2]}))'
    ordx=lambda don,tod,c,ush: f'M.Both({seatsn(don,tod,ush,f"M.ones(Bool.not({c}))")}, M.Both(O.Cnt(Tu.Past{{14n}}, {don}, {tod}, 0n), M.Both(O.Room({don}, {tod}, {aslp(f"M.ones({c})")}, 10n), Fuel({tod}, u0, u1, u2, u3, f))))'
    o+=f'''# Belt {k} had its turn: it stays, or it falls asleep and the last in the order takes its place.
def After{k}(slept: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, $US, $NS) -> Data:
  match slept:
    case True{{}}:
      Ord(f, done, M.swap(rest), {usn}, $ns)
    case False{{}}:
      Ord(f, Con{{{k}n, done}}, rest, {usn}, $ns)

def fall{k}(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, $US, $NS, h: {ordx("done",f"Con{{{k}n, rest}}","False{}",us1).replace(", u0, u1, u2, u3, f)",", u0, u1, u2, u3, 1n+f)")}) -> {ordx("done","M.swap(rest)","True{}",us0)}:
  ({tup(H)}, (past, (room, fuel_))) = h
  +fuel = {{fuel_ : @le{{(1 + lr) + (u0 + (u1 + (u2 + u3))) <= 1 + f}}}}
  ({tup(st)}, (O.cnt_nap(Tu.Past{{14n}}, {k}n, done, rest, 0n, past), (O.room_nap({k}n, done, rest, {aslp("0n")}, {aslp("1n")}, 10n, room, @lin{{{sm([("1" if x=="0" else x) for x in S0])} <= 1 + {sm(S0)}}}),
    fuel_nap(rest, u0, u1, u2, u3, f, fuel))))

def ord_belt{k}(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, $US, $NS, +m: Nat, +was: {{Nat.is_eq(n{k}, 60n) == False{{}} : Bool}}, +now: {{Nat.is_eq(m, 60n) == c : Bool}}, h: Ord(1n+f, done, Con{{{k}n, rest}}, {", ".join(us1)}, $ns)) -> After{k}(c, f, done, rest, $us, {", ".join(ns2)}):
  match c:
    case False{{}}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), False{{}}, now) : {ordx(f"Con{{{k}n, done}}","rest","_",us0)}
      ord_go({k}n, f, done, rest, {", ".join(us1)}, {usn}, {", ".join(x if x!="m" else "0n" for x in ns2)},
        (%was : {ordx("done",f"Con{{{k}n, rest}}","_",us1).replace(", u0, u1, u2, u3, f)",", u0, u1, u2, u3, 1n+f)")}; h), {gs})
    case True{{}}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), True{{}}, now) : {ordx("done","M.swap(rest)","_",us0)}
      fall{k}(f, done, rest, $us, $ns, (%was : {ordx("done",f"Con{{{k}n, rest}}","_",us1).replace(", u0, u1, u2, u3, f)",", u0, u1, u2, u3, 1n+f)")}; h))

'''
o=o.replace('# Belt 8 had its','''def fuel_nap(+rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +f: Nat, +fuel: @le{(1 + lr) + (u0 + (u1 + (u2 + u3))) <= 1 + f}) -> Fuel(M.swap(rest), u0, u1, u2, u3, f):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Each{}), Tu.tally(rest, Tu.Each{}), Tu.tally_swap(rest, Tu.Each{})) : T.Le(Nat.add(_, Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), f)
  @lin{lr + (u0 + (u1 + (u2 + u3))) <= f | (1 + lr) + (u0 + (u1 + (u2 + u3))) <= 1 + f : fuel}

# Belt 8 had its''',1)
print(o, end='')
