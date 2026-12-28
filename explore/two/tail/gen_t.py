import sys; sys.path.insert(0,'.')
exec(open(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'gen_y.py')).read().split("o=[]\ndef P(s)")[0])
KS=[0,1,3,6,7,11,12]
o=[]
def P(s): o.append(s)
X=lambda k: tot(k,'todo')
P('''
# ---- From one tick to the next ----

def slot_most(+b: Pos, +n: Nat, +x: Nat, +y: Nat, +h: Slot(b, n, x, y)) -> T.Le(Nat.add(x, y), 1n):
  match h:
    case Inl{(a, +s)}:
      same_l(Nat.add(x, y), 1n, s)
    case Inr{(a, (b, +s))}:
      A.le_trans(Nat.add(x, y), 0n, 1n, s, {==})

def add_nil(+x: Nat, +h: T.Le(Nat.add(x, 0n), 1n)) -> T.Le(x, 1n):
  @lin{X <= 1 ;; X: x ;; X + 0 <= 1 := h}@
''')
B={6:('bc','nc'),7:('bs','ns')}
for i,(b,n) in B.items():
    ar=lambda bb,nn: ', '.join({'bc':bb,'nc':nn}.get(q,q) if i==6 else {'bs':bb,'ns':nn}.get(q,q) for q in ('bo','no','bc','nc','bs','ns'))
    a1=ar('b1','0n')
    rew=''
    dst=f'List.append(&2, Nat, todo, [{i}n])'
    for j,k in enumerate(KS):
        args=[(f'Nat.add(wt({q}n, {i}n), {tot(q,"todo")})' if a<j else ('_' if a==j else tot(q,dst))) for a,q in enumerate(KS)]
        rew+=f"      %total_end({k}n, todo, {i}n) : Ordn(44n, {a1}, {', '.join(args)}, {', '.join(['0n']*7)})\n"
    s=lambda k: f'(({"1 + " if k==i else ""}X{k}) + 0)'
    atoms=' ;; '.join(f'X{k}: {X(k)}' for k in (0,1,3,6,7,12))
    slots={3:('bo','no','h3'),6:('bc','nc','h6'),7:('bs','ns','h7')}
    low=' ;; '.join(f'X{k} + 0 <= 1 := slot_most({q[0]}, {q[1]}, {X(k)}, 0n, {q[2]})' for k,q in slots.items())
    dest='''      (+h0, +r1) = h
      (+h1, +r2) = r1
      (+h3, +r3) = r2
      (+h6, +r4) = r3
      (+h7, +r5) = r4
      (+hb, +r6) = r5
      (+hl, +hu) = r6
'''
    sl=lambda k: f'slot_wake(BB, {b}, {n}, {X(k)}, 0n, b1, e, h{k})' if k==i else f'h{k}'
    P(f'''
def ord_in{i}(b: Bool, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +todo: +List<Nat>, +b1: Pos, +e: {{Nat.is_eq({n}, 60n) == b : Bool}}, +h: Ord(44n, bo, no, bc, nc, bs, ns, Nil{{}}, todo)) -> Ord(44n, {a1}, Nil{{}}, M.wake(b, {i}n, todo)):
  match b:
    case True{{}}:
{dest}{rew}      (h0, (h1, ({sl(3)}, ({sl(6)}, ({sl(7)}, (hb, (@lin{{(1 + X12) + 0 <= 5 + ({s(3)} + ({s(6)} + {s(7)})) ;; {atoms} ;; X12 + 0 <= 5 + ((X3 + 0) + ((X6 + 0) + (X7 + 0))) := hl}}@,
        @lin{{(1 + X12) + (X0 + X1) <= 44 ;; {atoms} ;; X12 + 0 <= 5 + ((X3 + 0) + ((X6 + 0) + (X7 + 0))) := hl ;; {low} ;; X0 + 0 <= 1 := same_l(Nat.add({X(0)}, 0n), 1n, h0) ;; X1 + 0 <= 1 := same_l(Nat.add({X(1)}, 0n), 1n, h1)}}@)))))))
'''.replace('BB','True{}')+f'''    case False{{}}:
{dest}      (h0, (h1, ({sl(3)}, ({sl(6)}, ({sl(7)}, r5)))))
'''.replace('BB','False{}'))
    oth=('bs','ns') if i==6 else ('bc','nc'); ob=f'+{oth[0]}: Pos, +{oth[1]}: Nat'; oa=f'bo, no, {oth[0]}, {oth[1]}'
    P(f'''
def Fedo{i}(+bo: Pos, +no: Nat, {ob}, f: Fd) -> Data:
  match f:
    case Fd{{level, count, +{b}, +{n}, +todo}}:
      Ord(44n, bo, no, bc, nc, bs, ns, Nil{{}}, todo)

def fedo{i}_round(cond: Bool, +bo: Pos, +no: Nat, {ob}, +v: Nat, +unit: Nat, +count: Nat, +{b}: Pos, +{n}: Nat, +todo: +List<Nat>, +h: Fedo{i}({oa}, Fd{{v, count, {b}, {n}, todo}})) -> Fedo{i}({oa}, mfed(cond, {i}n, v, unit, count, {b}, {n}, todo)):
  match cond:
    case True{{}}:
      ord_in{i}(Nat.is_eq({n}, 60n), bo, no, bc, nc, bs, ns, todo, pushed({b}, 0), {{==}}, h)
    case False{{}}:
      h

def fedo{i}_go(r: Nat, +bo: Pos, +no: Nat, {ob}, +open: Bool, +unit: Nat, f: Fd, +h: Fedo{i}({oa}, f)) -> Fedo{i}({oa}, mfill.go(r, {i}n, open, unit, f)):
  match r f:
    case 0n f:
      h
    case 1n+(+p) Fd{{+v, +count, +b, +n, +todo}}:
      fedo{i}_go(p, {oa}, open, unit, mfed(Nat.is_le(unit, v) && can(open, b), {i}n, v, unit, count, b, n, todo), fedo{i}_round(Nat.is_le(unit, v) && can(open, b), {oa}, v, unit, count, b, n, todo, h))

def fedo{i}_cap({'+bo: Pos, +no: Nat, '+ob}, +unit: Nat, f: Fd, +h: Fedo{i}({oa}, f)) -> Fedo{i}({oa}, mcap(unit, f)):
  match f:
    case Fd{{+v, +count, +b, +n, +todo}}:
      h

def fedo{i}_ok(+bo: Pos, +no: Nat, {ob}, +open: Bool, +num: Nat, +unit: Nat, +v: Nat, +{b}: Pos, +{n}: Nat, +todo: +List<Nat>, +h: Ord(44n, bo, no, bc, nc, bs, ns, Nil{{}}, todo)) -> Fedo{i}({oa}, mfill({i}n, open, num, unit, v, {b}, {n}, todo)):
  fedo{i}_cap({oa}, unit, mfill.go(6n, {i}n, open, unit, Fd{{Nat.add(num, v), 0n, {b}, {n}, todo}}), fedo{i}_go(6n, {oa}, open, unit, Fd{{Nat.add(num, v), 0n, {b}, {n}, todo}}, h))
''')
# order at the end of the loop
dst='List.reverse.go(&2, Nat, done, Nil{})'
rew=''
SL='bo, no, bc, nc, bs, ns'
for j,k in enumerate(KS):
    args=[(f'Nat.add({tot(q,"done")}, 0n)' if a<j else ('_' if a==j else tot(q,dst))) for a,q in enumerate(KS)]
    rew+=f"  %Equal.sym(Nat, {tot(k,dst)}, Nat.add({tot(k,'done')}, 0n), total_rev({k}n, done, Nil{{}})) : Ordn(44n, {SL}, {', '.join(args)}, {', '.join(['0n']*7)})\n"
D=lambda k: tot(k,'done')
atoms=' ;; '.join(f'X{k}: {D(k)}' for k in (0,1,3,6,7,12))
slots={3:('bo','no','h3'),6:('bc','nc','h6'),7:('bs','ns','h7')}
low=' ;; '.join(f'0 + X{k} <= 1 := slot_most({q[0]}, {q[1]}, 0n, {D(k)}, {q[2]})' for k,q in slots.items())
z=lambda k: f'((X{k} + 0) + 0)'
P(f'''
def turn_over(+y: Nat, +h: Same(Nat.add(0n, y), 1n)) -> Same(Nat.add(Nat.add(y, 0n), 0n), 1n):
  (@lin{{(Y + 0) + 0 <= 1 ;; Y: y ;; 0 + Y <= 1 := same_l(Nat.add(0n, y), 1n, h)}}@, @lin{{1 <= (Y + 0) + 0 ;; Y: y ;; 1 <= 0 + Y := same_r(Nat.add(0n, y), 1n, h)}}@)

def slot_over(+b: Pos, +n: Nat, +y: Nat, +h: Slot(b, n, 0n, y)) -> Slot(b, n, Nat.add(y, 0n), 0n):
  match h:
    case Inl{{(a, +s)}}:
      Inl{{(a, turn_over(y, s))}}
    case Inr{{(a, (b1, +s))}}:
      Inr{{(a, (b1, @lin{{(Y + 0) + 0 <= 0 ;; Y: y ;; 0 + Y <= 0 := s}}@))}}

def ord_over(+bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +h: Ord(0n, {SL}, done, Nil{{}})) -> Ord(44n, {SL}, Nil{{}}, {dst}):
  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, hu) = r6
{rew}  (turn_over({D(0)}, h0), (turn_over({D(1)}, h1), (slot_over(bo, no, {D(3)}, h3), (slot_over(bc, nc, {D(6)}, h6), (slot_over(bs, ns, {D(7)}, h7), (@lin{{(Y + 0) + 0 <= 0 ;; Y: {D(11)} ;; 0 + Y <= 0 := hb}}@,
    (@lin{{{z(12)} <= 5 + ({z(3)} + ({z(6)} + {z(7)})) ;; {atoms} ;; 0 + X12 <= 5 + ((0 + X3) + ((0 + X6) + (0 + X7))) := hl}}@,
     @lin{{(X12 + 0) + ((X0 + 0) + (X1 + 0)) <= 44 ;; {atoms} ;; 0 + X12 <= 5 + ((0 + X3) + ((0 + X6) + (0 + X7))) := hl ;; {low} ;; 0 + X0 <= 1 := same_l(Nat.add(0n, {D(0)}), 1n, h0) ;; 0 + X1 <= 1 := same_l(Nat.add(0n, {D(1)}), 1n, h1)}}@)))))))

# ---- The clock ----

# The buffers are unloaded in this tick, or one more tick has passed since.
def Beat(+c: Nat) -> Data:
  Either<&2, &2, M.Yes(Nat.is_eq(B.rem5(B.later(c)), 0n)), M.Both(M.No(Nat.is_eq(B.rem5(B.later(c)), 0n)), {{B.rem5(B.later(c)) == 1n+B.rem5(c) : Nat}})>

def beat(c: Nat) -> Beat(c):
  match c:
'''+''.join(f"    case {i}n:\n      {'Inl{{==}}' if (i+1)%5==0 else 'Inr{({==}, {==})}'}\n" for i in range(19))+'''    case 19n+(+c):
      Inl{{==}}

def rem5_low(c: Nat) -> T.Le(B.rem5(c), 4n):
  match c:
'''+''.join(f"    case {i}n:\n      {{==}}\n" for i in range(5))+'''    case 5n+c:
      rem5_low(c)

def wait_next.at(+c: Nat, +fire: Bool, +is_: {Nat.is_eq(B.rem5(B.later(c)), 0n) == fire : Bool}, +m: Nat, +tt: Nat, +d: Nat, +hd: T.Le(d, 1n), +b: Beat(c), +h: Wait(m, least_of(fire), tt, d, slack_of(fire, B.rem5(c)))) -> Wait(m, 17n, tt, 0n, B.rem5(B.later(c))):
  match fire b h:
    case fire b Inl{a}:
      Inl{a}
    case True{} b Inr{+a}:
      Inr{@lin{17 <= TT + (0 + Z) ;; TT: tt ;; D: d ;; Z: B.rem5(B.later(c)) ;; 18 <= TT + (D + 0) := a ;; D <= 1 := hd}@}
    case False{} Inl{+y} Inr{a}:
      is_clash(Wait(m, 17n, tt, 0n, B.rem5(B.later(c))), Equal.trans(Bool, False{}, Nat.is_eq(B.rem5(B.later(c)), 0n), True{}, Equal.sym(Bool, Nat.is_eq(B.rem5(B.later(c)), 0n), False{}, is_), y))
    case False{} Inr{(n, +y)} Inr{+a}:
      Inr{@lin{17 <= TT + (0 + Z) ;; TT: tt ;; D: d ;; Z: B.rem5(B.later(c)) ;; Y: B.rem5(c) ;; 17 <= TT + (D + Y) := a ;; D <= 1 := hd ;; 1 + Y <= Z := A.le_of_eq(1n+B.rem5(c), B.rem5(B.later(c)), Equal.sym(Nat, B.rem5(B.later(c)), 1n+B.rem5(c), y))}@}

# An empty belt that sleeps had no visit: its count comes down here.
def wait_nap.at(tt: Nat, +c: Nat, +fire: Bool, +is_: {Nat.is_eq(B.rem5(B.later(c)), 0n) == fire : Bool}, +m: Nat, +d: Nat, +hd: T.Le(d, 0n), +b: Beat(c), +h: Wait(m, least_of(fire), tt, d, slack_of(fire, B.rem5(c)))) -> Wait(m, 17n, A.pred(tt), 0n, B.rem5(B.later(c))):
  match tt fire b h:
    case tt fire b Inl{a}:
      Inl{a}
    case 0n True{} b Inr{+a}:
      is_clash(Wait(m, 17n, 0n, 0n, B.rem5(B.later(c))), @lin{18 <= 0 ;; D: d ;; D <= 0 := hd ;; 18 <= 0 + (D + 0) := a}@)
    case 0n False{} b Inr{+a}:
      is_clash(Wait(m, 17n, 0n, 0n, B.rem5(B.later(c))), @lin{17 <= 4 ;; D: d ;; Y: B.rem5(c) ;; Y <= 4 := rem5_low(c) ;; D <= 0 := hd ;; 17 <= 0 + (D + Y) := a}@)
    case 1n+(+k) True{} b Inr{+a}:
      Inr{@lin{17 <= K + (0 + Z) ;; K: k ;; D: d ;; Z: B.rem5(B.later(c)) ;; 18 <= (1 + K) + (D + 0) := a ;; D <= 0 := hd}@}
    case 1n+(+k) False{} Inl{+y} Inr{a}:
      is_clash(Wait(m, 17n, k, 0n, B.rem5(B.later(c))), Equal.trans(Bool, False{}, Nat.is_eq(B.rem5(B.later(c)), 0n), True{}, Equal.sym(Bool, Nat.is_eq(B.rem5(B.later(c)), 0n), False{}, is_), y))
    case 1n+(+k) False{} Inr{(n, +y)} Inr{+a}:
      Inr{@lin{17 <= K + (0 + Z) ;; K: k ;; D: d ;; Z: B.rem5(B.later(c)) ;; Y: B.rem5(c) ;; 17 <= (1 + K) + (D + Y) := a ;; D <= 0 := hd ;; 1 + Y <= Z := A.le_of_eq(1n+B.rem5(c), B.rem5(B.later(c)), Equal.sym(Nat, B.rem5(B.later(c)), 1n+B.rem5(c), y))}@}

def Outlet0(+z: Nat, +m1: Nat, +m2: Nat, +b: Pos, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat) -> Data:
  M.Both(Far_o(tt, b, lo), M.Both(Room(m2, m1, tt, 0n, c1, c2, 0n), M.Both(Wait(m1, 17n, tt, 0n, z), Wait(m2, 17n, tt, 0n, z))))

def waits_seen(v: Nat, +fire: Bool, +z: Nat, +m: Nat, +tt: Nat, +d: Nat, +seen: T.Le(1n, v), +h: Waits(fire, z, m, v, tt, d)) -> Wait(m, least_of(fire), tt, d, slack_of(fire, z)):
  match v:
    case 0n:
      is_clash(Wait(m, least_of(fire), tt, d, slack_of(fire, z)), seen)
    case 1n+v:
      h

def room_nap(tt: Nat, +mm: Nat, +m: Nat, +c1: Nat, +c2: Nat, +d: Nat, +v: Nat, +z: Nat, +hz: T.Le(z, 4n), +hd: T.Le(d, 0n), +hv: T.Le(v, 2n), +room: Room(mm, m, tt, d, c1, c2, v), +w: Wait(Nat.add(mm, m), 17n, tt, d, z)) -> Room(mm, m, A.pred(tt), 0n, c1, c2, 0n):
  match tt w:
    case 0n Inl{+a}:
      @lin{34*(MM + MI) + (2*0 + 2*0) <= 58 + (C + (CC + 0)) ;; MM: mm ;; MI: m ;; C: c1 ;; CC: c2 ;; MM + MI <= 0 := a}@
    case 0n Inr{+a}:
      is_clash(Room(mm, m, 0n, 0n, c1, c2, 0n), @lin{17 <= 4 ;; D: d ;; Z: z ;; 17 <= 0 + (D + Z) := a ;; D <= 0 := hd ;; Z <= 4 := hz}@)
    case 1n+(+k) w:
      @lin{34*(MM + MI) + (2*K + 2*0) <= 58 + (C + (CC + 0)) ;; MM: mm ;; MI: m ;; K: k ;; D: d ;; C: c1 ;; CC: c2 ;; V: v ;; V <= 2 := hv ;; 34*(MM + MI) + (2*(1 + K) + 2*D) <= 58 + (C + (CC + V)) := room}@

def outlet_next(+c: Nat, +m1: Nat, +m2: Nat, +b: Pos, +n: Nat, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat, +v1: Nat, +v2: Nat, +d: Nat, +o1: Same(Nat.add(0n, v1), 1n), +o2: Same(Nat.add(0n, v2), 1n), +sl: Slot(b, n, 0n, d),
  +h: Outlet(Nat.is_eq(B.rem5(B.later(c)), 0n), B.rem5(c), m1, m2, b, lo, tt, c1, c2, v1, v2, d)) -> Sigma<&2, &2, Nat, +u => Outlet0(B.rem5(B.later(c)), m1, m2, b, lo, u, c1, c2)>:
  match sl:
    case Inl{(a, +s)}:
      (+far, +i1) = h
      (+room, +i2) = i1
      (+wa, +wb) = i2
      +fire = {Nat.is_eq(B.rem5(B.later(c)), 0n) : Bool}
      (tt, (far, (@lin{34*(M2 + M1) + (2*TT + 2*0) <= 58 + (C1 + (C2 + 0)) ;; M1: m1 ;; M2: m2 ;; TT: tt ;; D: d ;; C1: c1 ;; C2: c2 ;; V1: v1 ;; V2: v2 ;; 34*(M2 + M1) + (2*TT + 2*D) <= 58 + (C1 + (C2 + (V1 + V2))) := room ;;
          1 <= 0 + D := same_r(Nat.add(0n, d), 1n, s) ;; 0 + V1 <= 1 := same_l(Nat.add(0n, v1), 1n, o1) ;; 0 + V2 <= 1 := same_l(Nat.add(0n, v2), 1n, o2)}@,
        (wait_next.at(c, fire, {==}, m1, tt, d, same_l(Nat.add(0n, d), 1n, s), beat(c), waits_seen(v1, fire, B.rem5(c), m1, tt, d, same_r(Nat.add(0n, v1), 1n, o1), wa)),
         wait_next.at(c, fire, {==}, m2, tt, d, same_l(Nat.add(0n, d), 1n, s), beat(c), waits_seen(v2, fire, B.rem5(c), m2, tt, d, same_r(Nat.add(0n, v2), 1n, o2), wb))))))
    case Inr{(a, (+e, +s))}:
      (+far, +i1) = h
      (+room, +i2) = i1
      (+wa, +wb) = i2
      +fire = {Nat.is_eq(B.rem5(B.later(c)), 0n) : Bool}
      (A.pred(tt), (far_nap(tt, b, lo, e, far), (room_nap(tt, m2, m1, c1, c2, d, Nat.add(v1, v2), B.rem5(c), rem5_low(c), s, @lin{V1 + V2 <= 2 ;; V1: v1 ;; V2: v2 ;; 0 + V1 <= 1 := same_l(Nat.add(0n, v1), 1n, o1) ;; 0 + V2 <= 1 := same_l(Nat.add(0n, v2), 1n, o2)}@, room,
          wait_both(m2, m1, tt, d, B.rem5(c), waits_any(v2, fire, B.rem5(c), m2, tt, d, wb), waits_any(v1, fire, B.rem5(c), m1, tt, d, wa))),
        (wait_nap.at(tt, c, fire, {==}, m1, d, s, beat(c), waits_seen(v1, fire, B.rem5(c), m1, tt, d, same_r(Nat.add(0n, v1), 1n, o1), wa)),
         wait_nap.at(tt, c, fire, {==}, m2, d, s, beat(c), waits_seen(v2, fire, B.rem5(c), m2, tt, d, same_r(Nat.add(0n, v2), 1n, o2), wb))))))

def far_nap(+tt: Nat, +b: Pos, +lo: U32, +e: {b == P0{} : Pos}, +h: Far_o(tt, b, lo)) -> Far_o(A.pred(tt), b, lo):
  (+u, +h1) = h
  (+hb, le) = h1
  %Equal.sym(Pos, b, P0{}, e) : Far_o(A.pred(tt), _, lo)
  (0n, ((Unit{}, far_low(u, b, lo, e, hb)), A.zero_le(A.pred(tt))))

def far_low(+u: Nat, +b: Pos, +lo: U32, +e: {b == P0{} : Pos}, +h: Belt_o(u, b, lo)) -> At_o(0n, lo):
  (h1, +hl) = h
  %Equal.cong(Pos, Nat, q => len_o(u, q), b, P0{}, e) : At_o(_, lo)
  hl
''')
for x,Pp,CAP in (('c',40,799),('s',20,459)):
    F=5*Pp
    P(f'''
# A supply line between two ticks. r: what comes in a tick; v: the backlog.
def Store_{x}(+m: Nat, +l: Nat, +r: R.Rate, +v: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat) -> Data:
  M.Both(Fits(k), M.Both(T.Le(Nat.mul(g, R.den(r)), Nat.mul(Nat.mul({Pp}n, m), v)), M.Both(T.Le(g, Nat.mul({F}n, m)), M.Both(Belt_f(e, b, lo), M.Both(Ends(b, lo),
    K_{x}(m, l, held_{x}(Nat.add(stock(k), size(b)), cc), g, len_f(e, b), 2n, 1n))))))

def k_seen_{x}(d: Nat, +m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, 2n), +a: T.Le(1n, d), +b: T.Le(d, 1n), +k: K_{x}(m, l, h, g, n, w, d)) -> K_{x}(m, l, h, g, n, 2n, 1n):
  match d:
    case 0n:
      is_clash(K_{x}(m, l, h, g, n, 2n, 1n), a)
    case 1n:
      K_more_{x}(m, l, h, h, g, n, w, 2n, 1n, A.add_le_add_l(h, w, 2n, hw), k)
    case 2n+d:
      is_clash(K_{x}(m, l, h, g, n, 2n, 1n), b)

def ends_seen.of(d: Nat, +b: Pos, +lo: U32, +a: T.Le(1n, d), +h: Ended(d, b, lo)) -> Ends(b, lo):
  match h:
    case Inl{{+n}}:
      is_clash(Ends(b, lo), A.le_trans(1n, d, 0n, a, n))
    case Inr{{e}}:
      e

def ends_nap(b: Pos, +lo: U32, +e: {{b == P0{{}} : Pos}}) -> Ends(b, lo):
  %Equal.sym(Pos, b, P0{{}}, e) : Ends(_, lo)
  Unit{{}}

def len_nap(+u: Nat, +b: Pos, +e: {{b == P0{{}} : Pos}}) -> T.Le(len_f(u, b), 0n):
  %Equal.sym(Pos, b, P0{{}}, e) : T.Le(len_f(u, _), 0n)
  {{==}}

def store_{x}(+m: Nat, +l: Nat, +zz: Nat, +r: R.Rate, +v: Nat, +g: Nat, +k: Sk, +b: Pos, +n: Nat, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +hw: T.Le(w, 2n), +cr: T.Le(Nat.mul(g, R.den(r)), Nat.mul(Nat.mul({Pp}n, m), v)), +top: T.Le(g, Nat.mul({F}n, m)),
  +sl: Slot(b, n, 0n, d), +h: Line_{x}(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Store_{x}(m, l, r, v, g, k, b, lo, e, cc):
  match sl:
    case Inl{{(a, +s)}}:
      (+fit, +h1) = h
      (+hb, +h2) = h1
      (+he, +h3) = h2
      (+kk, kp) = h3
      (fit, (cr, (top, (hb, (ends_seen.of(d, b, lo, same_r(Nat.add(0n, d), 1n, s), he), k_seen_{x}(d, m, l, held_{x}(Nat.add(stock(k), size(b)), cc), g, len_f(e, b), w, hw, same_r(Nat.add(0n, d), 1n, s), same_l(Nat.add(0n, d), 1n, s), kk))))))
    case Inr{{(a, (+q, s))}}:
      (+fit, +h1) = h
      (+hb, +h2) = h1
      (he, h3) = h2
      (fit, (cr, (top, (hb, (ends_nap(b, lo, q), Inl{{@lin{{gg + x1 <= {F}*mm + 8*ll ;; gg: g ;; mm: m ;; ll: l ;; x1: Nat.mul(l, Nat.add(len_f(e, b), 1n)) ;; x2: Nat.mul(l, 1n) ;; gg <= {F}*mm := top ;;
        x1 <= x2 := mul_up(l, Nat.add(len_f(e, b), 1n), 1n, @lin{{N + 1 <= 1 ;; N: len_f(e, b) ;; N <= 0 := len_nap(e, b, q)}}@) ;; x2 <= 1*ll := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}})))))
''')
s='\n'.join(o)
# shared helpers were emitted twice (once per line): keep the first
import re
parts=re.split(r'\n(?=def |# )',s); seen=set(); keep=[]
for p in parts:
    mm=re.match(r'def ([\w.]+)',p)
    if mm:
        if mm.group(1) in seen: continue
        seen.add(mm.group(1))
    keep.append(p)
open('t.b','w').write('\n'.join(keep))
