from zed import *
W0='B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}'
VIS=lambda i: f'B.visit(List.get(&2, B.Cell, cells(z), {i}), List.get(&2, B.Part, plan(e), {i}), plan(e), e_k(e), {i}, {W0})'
D={0:'a_visit',3:'c_visit',4:'b_visit',6:'out_visit',8:'coal_visit',9:'sand_visit',10:'side_visit',11:'n11_visit',12:'n12_visit',13:'sink13_visit',14:'sink14_visit'}
out='''
# ---- The update list ----

def visit_at(+e: Env, +f: Nat, +z: Z, i: Nat, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{i, rest}), +kn: {known(i) == True{} : Bool}) -> Holds(e, f, '''+VIS('i')+'''):
  match i:
'''
for i in range(15):
    out+=f'    case {i}n:\n      '+(f'{D[i]}(e, f, z, rest, gear, facts)' if i in D else f'Empty.absurd(Holds(e, f, {VIS(str(i)+"n")}), A.false_true(kn))')+'\n'
out+='''    case 15n++r:
      Empty.absurd(Holds(e, f, '''+VIS('15n+r')+'''), A.false_true(kn))

def hall(e: Env) -> Or.Hall:
  +y = e
  Or.Hall{plan(y), e_k(y)}

def next_is(+e: Env, +z: Z, +i: Nat, +rest: +List<Nat>) -> {'''+VIS('i')+''' == Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), work_at(z, Con{i, rest})) : B.Work}:
  {==}

def turn_at(+e: Env, +n: Nat, +z: Z, todo: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+n, z, todo), +m: {Or.more(work_at(z, todo)) == True{} : Bool}) -> Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), work_at(z, todo))):
  match todo:
    case Nil{}:
      Empty.absurd(Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), work_at(z, Nil{}))), A.false_true(m))
    case Con{+i, +rest}:
      %next_is(e, z, i, rest) : Holds(e, n, _)
      visit_at(e, n, z, i, rest, gear, facts, M.fst(M.Yes(known(i)), Or.All(~known, rest), ord_todo(1n+n, z, Con{i, rest}, facts_ord(e, 1n+n, z, Con{i, rest}, facts))))

def turn_in(+e: Env, +n: Nat, +w: B.Work, h: Holds(e, 1n+n, w), +m: {Or.more(w) == True{} : Bool}) -> Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  (+z, h1) = h
  (+todo, h2) = h1
  (eq0, h3) = h2
  (gear, facts) = h3
  +eq = eq0
  %Equal.sym(B.Work, w, work_at(z, todo), eq) : Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), _))
  turn_at(e, n, z, todo, gear, facts, (%eq : {Or.more(_) == True{} : Bool}
    m))

# When the list is empty.
def Over(+e: Env, +w: B.Work) -> Data:
  '''+sigma([('n','Nat'),('z','Z')],'M.Both({w == work_at(z, Nil{}) : B.Work}, M.Both(Gear(e), Facts(e, n, z, Nil{})))')+'''

def over_at(+e: Env, +n: Nat, +z: Z, todo: +List<Nat>, +gear: Gear(e), +facts: Facts(e, n, z, todo), +m: {Or.more(work_at(z, todo)) == False{} : Bool}) -> Over(e, work_at(z, todo)):
  match todo:
    case Nil{}:
      (n, (z, ({==}, (gear, facts))))
    case Con{+i, +rest}:
      Empty.absurd(Over(e, work_at(z, Con{i, rest})), A.true_false(m))

def over_in(+e: Env, +n: Nat, +w: B.Work, h: Holds(e, n, w), +m: {Or.more(w) == False{} : Bool}) -> Over(e, w):
  (+z, h1) = h
  (+todo, h2) = h1
  (eq0, h3) = h2
  (gear, facts) = h3
  +eq = eq0
  %Equal.sym(B.Work, w, work_at(z, todo), eq) : Over(e, _)
  over_at(e, n, z, todo, gear, facts, (%eq : {Or.more(_) == False{} : Bool}
    m))

def short_at(+e: Env, +z: Z, todo: +List<Nat>, +facts: Facts(e, 0n, z, todo), +m: {Or.more(work_at(z, todo)) == True{} : Bool}) -> Empty:
  match todo:
    case Nil{}:
      A.false_true(m)
    case Con{+i, +rest}:
      A.false_true('''+L('1 <= 0',[('dz+2*(1+len) <= 0','ord_fuel(0n, z, Con{i, rest}, facts_ord(e, 0n, z, Con{i, rest}, facts))')],dict(dz='dozing(z)',len='M.len(rest)'))+''')

def short_in(+e: Env, +w: B.Work, h: Holds(e, 0n, w), +m: {Or.more(w) == True{} : Bool}, +v: B.Work) -> Over(e, v):
  (+z, h1) = h
  (+todo, h2) = h1
  (eq0, h3) = h2
  (gear, facts) = h3
  +eq = eq0
  Empty.absurd(Over(e, v), short_at(e, z, todo, facts, (%eq : {Or.more(_) == True{} : Bool}
    m)))

# One round: the list is empty, or a visit and then the rest.
def loop_step(b: Bool, +f: Nat, +e: Env, +w: B.Work, +h: Holds(e, 1n+f, w), +m: {Or.more(w) == b : Bool},
  then: @+h1:Holds(e, f, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)) -> Over(e, B.run(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)))) -> Over(e, B.run(1n+f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(1n+f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), w, Or.run_stops(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w, m)) : Over(e, _)
      over_in(e, 1n+f, w, h, m)
    case True{}:
      %Equal.sym(B.Work, B.run(1n+f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), B.run(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)), Or.run_next(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w, m)) : Over(e, _)
      then(turn_in(e, f, w, h, m))

def loop_end(b: Bool, +e: Env, +w: B.Work, +h: Holds(e, 0n, w), +m: {Or.more(w) == b : Bool}) -> Over(e, B.run(0n, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(0n, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), w, Or.run_dry(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w, m)) : Over(e, _)
      over_in(e, 0n, w, h, m)
    case True{}:
      short_in(e, w, h, m, B.run(0n, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w))

# The whole update loop: from the facts after the feeds to the facts at its end.
def loop_is(fuel: Nat, +e: Env, +w: B.Work, +h: Holds(e, fuel, w)) -> Over(e, B.run(fuel, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  match fuel:
    case 0n:
      loop_end(Or.more(w), e, w, h, {==})
    case 1n++f:
      loop_step(Or.more(w), f, e, w, h, {==}, +h1 => loop_is(f, e, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), h1))

'''
open('t.bend','w').write(out)
