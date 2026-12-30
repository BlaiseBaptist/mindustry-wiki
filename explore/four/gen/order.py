import sys; sys.path.insert(0,'/root/w/gen')
from lia import *
raw('''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# The visiting order of the 24-tile print. Every smelter, conveyor end and outside
# conveyor is still listed or was visited, once; every belt is listed, was visited
# or sleeps.

def known(k: Nat) -> Bool:
  match k:
    case 0n:
      True{}
    case 1n:
      True{}
    case 2n:
      True{}
    case 3n:
      True{}
    case 4n:
      True{}
    case 5n:
      True{}
    case 8n:
      True{}
    case 9n:
      True{}
    case 11n:
      True{}
    case 12n:
      True{}
    case 13n:
      True{}
    case 14n:
      True{}
    case 15n:
      True{}
    case 16n:
      True{}
    case o:
      False{}

def asleep(+nap: Nat) -> Nat:
  M.ones(Nat.is_eq(nap, 60n))

def Seat(+todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +k: Nat) -> Data:
  M.Both({Nat.add(L.count(todo, i), k) == 1n : Nat}, {L.count(done, i) == k : Nat})

def Bed(+todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +nap: Nat) -> Data:
  {Nat.add(asleep(nap), Nat.add(L.count(todo, i), L.count(done, i))) == 1n : Nat}
''')
seats=[0,1,2,3,4,5,11,12]; beds=[8,9,13,14]
sn=[f's{i}' for i in seats]; nn=[f'n{i}' for i in beds]
def ordt(todo,done,S=None,N=None):
    S=S or sn; N=N or nn
    return f'Ord({todo}, {done}, {", ".join(S+N)})'
parts=[f'Seat(todo, done, {i}n, s{i})' for i in seats]+[f'Bed(todo, done, {i}n, n{i})' for i in beds]+['Or.All(~(k => known(k)), todo)','Or.All(~(k => known(k)), done)','T.Le(Nat.add(asleep(n8), Nat.add(asleep(n9), Nat.add(asleep(n13), Nat.add(asleep(n14), Nat.add(M.len(todo), M.len(done)))))), 14n)']
def nest(xs): return xs[0] if len(xs)==1 else f'M.Both({xs[0]}, {nest(xs[1:])})'
sig=', '.join(f'+{x}: Nat' for x in sn+nn)
raw(f'''# s: 1 if visited. n: the nap of a belt.
def Ord(+todo: +List<Nat>, +done: +List<Nat>, {sig}) -> Data:
  {nest(parts)}''')
names=[f'seat{i}' for i in seats]+[f'bed{i}' for i in beds]+['alltodo','alldone','span']
for j,(nm,p) in enumerate(zip(names,parts)):
    pat=f'x{len(parts)-1}'
    for q in range(len(parts)-2,-1,-1): pat=f'(x{q}, {pat})'
    raw(f'def ord_{nm}(+todo: +List<Nat>, +done: +List<Nat>, {sig}, x: {ordt("todo","done")}) -> {p}:\n  {pat} = x\n  x{j}')
ar=lambda todo,done,h='h': f'{todo}, {done}, {", ".join(sn+nn)}, {h}'
get=lambda nm,todo,done: f'ord_{nm}({ar(todo,done)})'
nest2=lambda xs: xs[0] if len(xs)==1 else f'({xs[0]}, {nest2(xs[1:])})'
AT='M.Yes(known(i))'
raw('''def head_all(+i: Nat, +xs: +List<Nat>, +a: Or.All(~(k => known(k)), Con{i, xs})) -> M.Yes(known(i)):
  M.fst(M.Yes(known(i)), Or.All(~(k => known(k)), xs), a)

def tail_all(+i: Nat, +xs: +List<Nat>, +a: Or.All(~(k => known(k)), Con{i, xs})) -> Or.All(~(k => known(k)), xs):
  M.snd(M.Yes(known(i)), Or.All(~(k => known(k)), xs), a)
''')
lemma('seat_in','x s y: Nat',[('h','{Nat.add(1n+x, s) == 1n : Nat}'),('g','{y == s : Nat}')],'M.Both({Nat.add(x, 1n) == 1n : Nat}, {1n+y == 1n : Nat})')
lemma('seat_new','x s: Nat',[('h','{Nat.add(1n+x, s) == 1n : Nat}')],'{s == 0n : Nat}')
lemma('bed_in','a x y a1: Nat',[('h','{Nat.add(a, Nat.add(1n+x, y)) == 1n : Nat}'),('z','{a1 == 0n : Nat}')],'{Nat.add(a1, Nat.add(x, 1n+y)) == 1n : Nat}')
lemma('bed_off','a x y a1: Nat',[('h','{Nat.add(a, Nat.add(1n+x, y)) == 1n : Nat}'),('z','{a1 == 1n : Nat}')],'{Nat.add(a1, Nat.add(x, y)) == 1n : Nat}')
lemma('bed_new','a x y: Nat',[('h','{Nat.add(a, Nat.add(1n+x, y)) == 1n : Nat}')],'{a == 0n : Nat}')
lemma('span_in','a b c d t u: Nat',[('h','T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(1n+t, u))))), 14n)')],'T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(t, 1n+u))))), 14n)')
ND='todo done: +List<Nat>; '+' '.join(sn+nn)+': Nat'
sigl=f'+todo: +List<Nat>, +done: +List<Nat>, {sig}'
for i in seats:
    S2=[('1n' if s==f's{i}' else s) for s in sn]
    H=f'Con{{{i}n, todo}}'
    xs=[]
    for j in seats:
        if j==i:
            a=get(f'seat{i}',H,'done'); A1=f'{{Nat.add(1n+L.count(todo, {i}n), s{i}) == 1n : Nat}}'; A2=f'{{L.count(done, {i}n) == s{i} : Nat}}'
            xs.append(f'seat_in(L.count(todo, {i}n), s{i}, L.count(done, {i}n), M.fst({A1}, {A2}, {a}), M.snd({A1}, {A2}, {a}))')
        else: xs.append(get(f'seat{j}',H,'done'))
    xs+=[get(f'bed{j}',H,'done') for j in beds]
    xs+=[f'tail_all({i}n, todo, {get("alltodo",H,"done")})',f'(head_all({i}n, todo, {get("alltodo",H,"done")}), {get("alldone",H,"done")})',f'span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), {get("span",H,"done")})']
    raw(f'def visit{i}({sigl}, +h: {ordt(H,"done")}) -> {ordt("todo",f"Con{{{i}n, done}}",S2)}:\n  {nest2(xs)}')
    a=get(f'seat{i}',H,'done')
    raw(f'def new{i}({sigl}, +h: {ordt(H,"done")}) -> {{s{i} == 0n : Nat}}:\n  seat_new(L.count(todo, {i}n), s{i}, M.fst({{Nat.add(1n+L.count(todo, {i}n), s{i}) == 1n : Nat}}, {{L.count(done, {i}n) == s{i} : Nat}}, {a}))')
for i in (15,16):
    H=f'Con{{{i}n, todo}}'
    xs=[get(f'seat{j}',H,'done') for j in seats]+[get(f'bed{j}',H,'done') for j in beds]
    xs+=[f'tail_all({i}n, todo, {get("alltodo",H,"done")})',f'({{==}}, {get("alldone",H,"done")})',f'span_in(asleep(n8), asleep(n9), asleep(n13), asleep(n14), M.len(todo), M.len(done), {get("span",H,"done")})']
    raw(f'def visit{i}({sigl}, +h: {ordt(H,"done")}) -> {ordt("todo",f"Con{{{i}n, done}}")}:\n  {nest2(xs)}')
# belts
raw('''def nap_no(+nap: Nat, +e: {Nat.is_eq(nap, 60n) == False{} : Bool}) -> {asleep(nap) == 0n : Nat}:
  %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, e) : {M.ones(_) == 0n : Nat}
  {==}

def nap_yes(+nap: Nat, +e: {Nat.is_eq(nap, 60n) == True{} : Bool}) -> {asleep(nap) == 1n : Nat}:
  %Equal.sym(Bool, Nat.is_eq(nap, 60n), True{}, e) : {M.ones(_) == 1n : Nat}
  {==}

def seat_swap(+xs: +List<Nat>, +done: +List<Nat>, +i: Nat, +k: Nat, +h: Seat(xs, done, i, k)) -> Seat(M.swap(xs), done, i, k):
  %Equal.sym(Nat, L.count(M.swap(xs), i), L.count(xs, i), Or.count_swap(xs, i)) : M.Both({Nat.add(_, k) == 1n : Nat}, {L.count(done, i) == k : Nat})
  h

def bed_swap(+xs: +List<Nat>, +done: +List<Nat>, +i: Nat, +nap: Nat, +h: Bed(xs, done, i, nap)) -> Bed(M.swap(xs), done, i, nap):
  %Equal.sym(Nat, L.count(M.swap(xs), i), L.count(xs, i), Or.count_swap(xs, i)) : {Nat.add(asleep(nap), Nat.add(_, L.count(done, i))) == 1n : Nat}
  h

def swap_len_go(t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {M.len(M.swap.go(t, h, acc)) == Nat.add(1n+M.len(t), M.len(acc)) : Nat}:
  match t:
    case Nil{}:
      A.succ_cong(M.len(List.reverse(&2, Nat, acc)), M.len(acc), Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(M.len(acc), 0n), M.len(acc), len_reverse(acc, Nil{}), A.add_zero(M.len(acc))))
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(M.swap.go(r, x, Con{h, acc})), Nat.add(1n+M.len(r), 1n+M.len(acc)), Nat.add(2n+M.len(r), M.len(acc)), swap_len_go(r, x, Con{h, acc}), A.add_succ(1n+M.len(r), M.len(acc)))

def swap_len(xs: +List<Nat>) -> {M.len(M.swap(xs)) == M.len(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, M.len(M.swap.go(t, h, Nil{})), Nat.add(1n+M.len(t), 0n), 1n+M.len(t), swap_len_go(t, h, Nil{}), A.add_zero(1n+M.len(t)))
''')
x=OUT.pop(); i=x.index('def swap_len_go('); OUT.append(x[:i]+'''def len_reverse(xs: +List<Nat>, +ys: +List<Nat>) -> {M.len(List.reverse.go(&2, Nat, xs, ys)) == Nat.add(M.len(xs), M.len(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, r, Con{x, ys})), Nat.add(M.len(r), 1n+M.len(ys)), Nat.add(1n+M.len(r), M.len(ys)), len_reverse(r, Con{x, ys}), A.add_succ(M.len(r), M.len(ys)))

'''+x[i:])
lemma('span_belt','a a1 r t u: Nat',[('h','T.Le(Nat.add(a, Nat.add(r, Nat.add(1n+t, u))), 14n)'),('z','{a1 == 0n : Nat}')],'T.Le(Nat.add(a1, Nat.add(r, Nat.add(t, 1n+u))), 14n)')
for w,(i,goal_t,goal_d,z,sw) in {}.items(): pass
pos={8:0,9:1,13:2,14:3}
def spanx(ns,t,u): return f'Nat.add({ns[0]}, Nat.add({ns[1]}, Nat.add({ns[2]}, Nat.add({ns[3]}, Nat.add({t}, {u})))))'
for i in beds:
    aa=['a','b','c','d']; bb=list(aa); bb[pos[i]]='e'
    lemma(f'span_awake{i}','a b c d e t u: Nat',[('h',f'T.Le({spanx(aa,"1n+t","u")}, 14n)'),('z','{e == 0n : Nat}')],f'T.Le({spanx(bb,"t","1n+u")}, 14n)')
    lemma(f'span_asleep{i}','a b c d e t u y: Nat',[('h',f'T.Le({spanx(aa,"1n+t","u")}, 14n)'),('z','{e == 1n : Nat}'),('yy',"{y == t : Nat}")],f'T.Le({spanx(bb,"y","u")}, 14n)')
    H=f'Con{{{i}n, todo}}'; N2=[('nap' if n==f'n{i}' else n) for n in nn]
    arg=', '.join(f'asleep({n})' for n in nn)
    xs=[get(f'seat{j}',H,'done') for j in seats]
    xs+=[get(f'bed{j}',H,'done') if j!=i else f'bed_in(asleep(n{i}), L.count(todo, {i}n), L.count(done, {i}n), asleep(nap), {get(f"bed{i}",H,"done")}, nap_no(nap, z))' for j in beds]
    xs+=[f'tail_all({i}n, todo, {get("alltodo",H,"done")})',f'({{==}}, {get("alldone",H,"done")})',f'span_awake{i}({arg}, asleep(nap), M.len(todo), M.len(done), {get("span",H,"done")}, nap_no(nap, z))']
    raw(f'def visit{i}({sigl}, +nap: Nat, +h: {ordt(H,"done")}, +z: {{Nat.is_eq(nap, 60n) == False{{}} : Bool}}) -> {ordt("todo",f"Con{{{i}n, done}}",N=N2)}:\n  {nest2(xs)}')
    xs=[f'seat_swap(todo, done, {j}n, s{j}, {get(f"seat{j}",H,"done")})' for j in seats]
    xs+=[f'bed_swap(todo, done, {j}n, n{j}, {get(f"bed{j}",H,"done")})' if j!=i else f'bed_swap(todo, done, {i}n, nap, bed_off(asleep(n{i}), L.count(todo, {i}n), L.count(done, {i}n), asleep(nap), {get(f"bed{i}",H,"done")}, nap_yes(nap, z)))' for j in beds]
    xs+=[f'Or.all_swap(~(k => known(k)), todo, tail_all({i}n, todo, {get("alltodo",H,"done")}))',get("alldone",H,"done"),f'span_asleep{i}({arg}, asleep(nap), M.len(todo), M.len(done), M.len(M.swap(todo)), {get("span",H,"done")}, nap_yes(nap, z), swap_len(todo))']
    raw(f'def nap{i}({sigl}, +nap: Nat, +h: {ordt(H,"done")}, +z: {{Nat.is_eq(nap, 60n) == True{{}} : Bool}}) -> {ordt("M.swap(todo)","done",N=N2)}:\n  {nest2(xs)}')
# wake
raw('''# ---- A belt that wakes ----

def count_woke(woke: Bool, +i: Nat, +xs: +List<Nat>, +k: Nat) -> {L.count(M.wake(woke, i, xs), k) == Nat.add(L.count(xs, k), Nat.mul(M.ones(woke), Or.one(i, k))) : Nat}:
  match woke:
    case False{}:
      Equal.sym(Nat, Nat.add(L.count(xs, k), 0n), L.count(xs, k), A.add_zero(L.count(xs, k)))
    case True{}:
      %Equal.sym(Nat, Nat.add(Or.one(i, k), 0n), Or.one(i, k), A.add_zero(Or.one(i, k))) : {L.count(M.wake(True{}, i, xs), k) == Nat.add(L.count(xs, k), _) : Nat}
      Or.count_wake(xs, i, k)

def len_woke(woke: Bool, +i: Nat, +xs: +List<Nat>) -> {M.len(M.wake(woke, i, xs)) == Nat.add(M.ones(woke), M.len(xs)) : Nat}:
  match woke:
    case False{}:
      {==}
    case True{}:
      Or.len_wake(xs, i)

def all_woke(woke: Bool, +i: Nat, +xs: +List<Nat>, +g: M.Yes(known(i)), +a: Or.All(~(k => known(k)), xs)) -> Or.All(~(k => known(k)), M.wake(woke, i, xs)):
  match woke:
    case False{}:
      a
    case True{}:
      Or.all_wake(~(k => known(k)), xs, i, a, g)

def other(+woke: Bool, +i: Nat, +xs: +List<Nat>, +k: Nat, +ne: {Or.one(i, k) == 0n : Nat}) -> {L.count(xs, k) == L.count(M.wake(woke, i, xs), k) : Nat}:
  %Equal.sym(Nat, L.count(M.wake(woke, i, xs), k), Nat.add(L.count(xs, k), Nat.mul(M.ones(woke), Or.one(i, k))), count_woke(woke, i, xs, k)) : {L.count(xs, k) == _ : Nat}
  %Equal.sym(Nat, Or.one(i, k), 0n, ne) : {L.count(xs, k) == Nat.add(L.count(xs, k), Nat.mul(M.ones(woke), _)) : Nat}
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 0n), 0n, A.mul_zero(M.ones(woke))) : {L.count(xs, k) == Nat.add(L.count(xs, k), _) : Nat}
  Equal.sym(Nat, Nat.add(L.count(xs, k), 0n), L.count(xs, k), A.add_zero(L.count(xs, k)))

def own(+woke: Bool, +i: Nat, +xs: +List<Nat>, +eq: {Or.one(i, i) == 1n : Nat}) -> {L.count(M.wake(woke, i, xs), i) == Nat.add(L.count(xs, i), M.ones(woke)) : Nat}:
  %Equal.sym(Nat, L.count(M.wake(woke, i, xs), i), Nat.add(L.count(xs, i), Nat.mul(M.ones(woke), Or.one(i, i))), count_woke(woke, i, xs, i)) : {_ == Nat.add(L.count(xs, i), M.ones(woke)) : Nat}
  %Equal.sym(Nat, Or.one(i, i), 1n, eq) : {Nat.add(L.count(xs, i), Nat.mul(M.ones(woke), _)) == Nat.add(L.count(xs, i), M.ones(woke)) : Nat}
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 1n), M.ones(woke), A.mul_one(M.ones(woke))) : {Nat.add(L.count(xs, i), _) == Nat.add(L.count(xs, i), M.ones(woke)) : Nat}
  {==}

def seat_wake(+woke: Bool, +i: Nat, +xs: +List<Nat>, +done: +List<Nat>, +k: Nat, +s: Nat, +ne: {Or.one(i, k) == 0n : Nat}, +h: Seat(xs, done, k, s)) -> Seat(M.wake(woke, i, xs), done, k, s):
  %other(woke, i, xs, k, ne) : M.Both({Nat.add(_, s) == 1n : Nat}, {L.count(done, k) == s : Nat})
  h

def bed_wake(+woke: Bool, +i: Nat, +xs: +List<Nat>, +done: +List<Nat>, +k: Nat, +nap: Nat, +ne: {Or.one(i, k) == 0n : Nat}, +h: Bed(xs, done, k, nap)) -> Bed(M.wake(woke, i, xs), done, k, nap):
  %other(woke, i, xs, k, ne) : {Nat.add(asleep(nap), Nat.add(_, L.count(done, k))) == 1n : Nat}
  h

def woke_one(+woke: Bool, +nap: Nat, +e: {woke == Nat.is_eq(nap, 60n) : Bool}) -> {asleep(nap) == M.ones(woke) : Nat}:
  %e : {M.ones(_) == M.ones(woke) : Nat}
  {==}
''')
x=OUT.pop().replace("  %e : {M.ones(_) == M.ones(woke) : Nat}\n  {==}","  %Equal.sym(Bool, woke, Nat.is_eq(nap, 60n), e) : {asleep(nap) == M.ones(_) : Nat}\n  {==}"); OUT.append(x)
lemma('bed_own','a x y c w: Nat',[('h','{Nat.add(a, Nat.add(x, y)) == 1n : Nat}'),('cc','{c == Nat.add(x, w) : Nat}'),('ww','{a == w : Nat}')],'{Nat.add(0n, Nat.add(c, y)) == 1n : Nat}')
for i in (8,9):
    aa=['a','b','c','d']; bb=list(aa); bb[pos[i]]='0n'
    lemma(f'span_wake{i}','a b c d t u y w: Nat',[('h',f'T.Le({spanx(aa,"t","u")}, 14n)'),('yy','{y == Nat.add(w, t) : Nat}'),('ww',f'{{{aa[pos[i]]} == w : Nat}}')],f'T.Le({spanx(bb,"y","u")}, 14n)')
    N2=[('0n' if n==f'n{i}' else n) for n in nn]; H='todo'; W=f'M.wake(woke, {i}n, todo)'
    arg=', '.join(f'asleep({n})' for n in nn)
    xs=[f'seat_wake(woke, {i}n, todo, done, {j}n, s{j}, {{==}}, {get(f"seat{j}",H,"done")})' for j in seats]
    xs+=[f'bed_wake(woke, {i}n, todo, done, {j}n, n{j}, {{==}}, {get(f"bed{j}",H,"done")})' if j!=i else f'bed_own(asleep(n{i}), L.count(todo, {i}n), L.count(done, {i}n), L.count({W}, {i}n), M.ones(woke), {get(f"bed{i}",H,"done")}, own(woke, {i}n, todo, {{==}}), woke_one(woke, n{i}, e))' for j in beds]
    xs+=[f'all_woke(woke, {i}n, todo, {{==}}, {get("alltodo",H,"done")})',get("alldone",H,"done"),f'span_wake{i}({arg}, M.len(todo), M.len(done), M.len({W}), M.ones(woke), {get("span",H,"done")}, len_woke(woke, {i}n, todo), woke_one(woke, n{i}, e))']
    raw(f'def wake{i}({sigl}, +woke: Bool, +h: {ordt(H,"done")}, +e: {{woke == Nat.is_eq(n{i}, 60n) : Bool}}) -> {ordt(W,"done",N=N2)}:\n  {nest2(xs)}')
open('/home/user/mindustry-wiki/model/FourOrder.bend','w').write(''.join(OUT))
