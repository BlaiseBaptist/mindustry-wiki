KS=[0,1,3,6,7,11,12]
def tot(k,x): return f'total({k}n, {x})'
o='''
# ---- The update order, counted ----

# What an entry i counts: k below 11, that it is k; 11, that it is none of the print's; 12, one.
def wt(k: Nat, +i: Nat) -> Nat:
  match k:
    case 11n:
      M.ones(Nat.is_lt(10n, i))
    case 12n:
      1n
    case +k:
      M.ones(Nat.is_eq(i, k))

def total(+k: Nat, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{+i, rest}:
      Nat.add(wt(k, i), total(k, rest))

def add_swap(+a: Nat, +b: Nat, +c: Nat) -> {Nat.add(a, Nat.add(b, c)) == Nat.add(b, Nat.add(a, c)) : Nat}:
  Equal.trans(Nat, Nat.add(a, Nat.add(b, c)), Nat.add(Nat.add(a, b), c), Nat.add(b, Nat.add(a, c)), Equal.sym(Nat, Nat.add(Nat.add(a, b), c), Nat.add(a, Nat.add(b, c)), A.add_assoc(a, b, c)),
    (%A.add_comm(b, a) : {Nat.add(_, c) == Nat.add(b, Nat.add(a, c)) : Nat}
      A.add_assoc(b, a, c)))

def total_rev(+k: Nat, xs: +List<Nat>, +ys: +List<Nat>) -> {total(k, List.reverse.go(&2, Nat, xs, ys)) == Nat.add(total(k, xs), total(k, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      Equal.trans(Nat, total(k, List.reverse.go(&2, Nat, r, i <> ys)), Nat.add(total(k, r), Nat.add(wt(k, i), total(k, ys))), Nat.add(Nat.add(wt(k, i), total(k, r)), total(k, ys)), total_rev(k, r, i <> ys),
        Equal.trans(Nat, Nat.add(total(k, r), Nat.add(wt(k, i), total(k, ys))), Nat.add(wt(k, i), Nat.add(total(k, r), total(k, ys))), Nat.add(Nat.add(wt(k, i), total(k, r)), total(k, ys)),
          add_swap(total(k, r), wt(k, i), total(k, ys)), Equal.sym(Nat, Nat.add(Nat.add(wt(k, i), total(k, r)), total(k, ys)), Nat.add(wt(k, i), Nat.add(total(k, r), total(k, ys))), A.add_assoc(wt(k, i), total(k, r), total(k, ys)))))

def total_go(+k: Nat, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {total(k, M.swap.go(t, h, acc)) == Nat.add(wt(k, h), Nat.add(total(k, t), total(k, acc))) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, n => Nat.add(wt(k, h), n), total(k, List.reverse(&2, Nat, acc)), total(k, acc), Equal.trans(Nat, total(k, List.reverse(&2, Nat, acc)), Nat.add(total(k, acc), 0n), total(k, acc), total_rev(k, acc, Nil{}), A.add_zero(total(k, acc))))
    case Con{+x, +r}:
      Equal.trans(Nat, total(k, M.swap.go(r, x, h <> acc)), Nat.add(wt(k, x), Nat.add(total(k, r), Nat.add(wt(k, h), total(k, acc)))), Nat.add(wt(k, h), Nat.add(Nat.add(wt(k, x), total(k, r)), total(k, acc))), total_go(k, r, x, h <> acc),
        Equal.trans(Nat, Nat.add(wt(k, x), Nat.add(total(k, r), Nat.add(wt(k, h), total(k, acc)))), Nat.add(Nat.add(wt(k, x), total(k, r)), Nat.add(wt(k, h), total(k, acc))), Nat.add(wt(k, h), Nat.add(Nat.add(wt(k, x), total(k, r)), total(k, acc))),
          Equal.sym(Nat, Nat.add(Nat.add(wt(k, x), total(k, r)), Nat.add(wt(k, h), total(k, acc))), Nat.add(wt(k, x), Nat.add(total(k, r), Nat.add(wt(k, h), total(k, acc)))), A.add_assoc(wt(k, x), total(k, r), Nat.add(wt(k, h), total(k, acc)))),
          add_swap(Nat.add(wt(k, x), total(k, r)), wt(k, h), total(k, acc))))

def total_swap(+k: Nat, xs: +List<Nat>) -> {total(k, xs) == total(k, M.swap(xs)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.sym(Nat, total(k, M.swap.go(t, h, Nil{})), Nat.add(wt(k, h), total(k, t)), (%A.add_zero(total(k, t)) : {total(k, M.swap.go(t, h, Nil{})) == Nat.add(wt(k, h), _) : Nat}
        total_go(k, t, h, Nil{})))

def total_end(+k: Nat, xs: +List<Nat>, +i: Nat) -> {Nat.add(wt(k, i), total(k, xs)) == total(k, List.append(&2, Nat, xs, [i])) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %total_end(k, t, i) : {Nat.add(wt(k, i), Nat.add(wt(k, h), total(k, t))) == Nat.add(wt(k, h), _) : Nat}
      add_swap(wt(k, i), wt(k, h), total(k, t))

# A belt with a turn in this tick, or asleep and empty.
def Slot(+b: Pos, +n: Nat, +x: Nat, +y: Nat) -> Data:
  Either<&2, &2, M.Both(M.No(Nat.is_eq(n, 60n)), Same(Nat.add(x, y), 1n)), M.Both(M.Yes(Nat.is_eq(n, 60n)), M.Both({b == P0{} : Pos}, T.Le(Nat.add(x, y), 0n)))>

# u: visits that the loop has left.
def Ordn(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, PARX, PARY) -> Data:
  M.Both(Same(Nat.add(x0, y0), 1n), M.Both(Same(Nat.add(x1, y1), 1n), M.Both(Slot(bo, no, x3, y3), M.Both(Slot(bc, nc, x6, y6), M.Both(Slot(bs, ns, x7, y7), M.Both(T.Le(Nat.add(x11, y11), 0n),
    M.Both(T.Le(Nat.add(x12, y12), Nat.add(5n, Nat.add(Nat.add(x3, y3), Nat.add(Nat.add(x6, y6), Nat.add(x7, y7))))), T.Le(Nat.add(x12, Nat.add(x0, x1)), u))))))))

def Ord(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +todo: +List<Nat>) -> Data:
  Ordn(u, bo, no, bc, nc, bs, ns, TOTX, TOTY)
'''.replace('PARX',', '.join(f'+x{k}: Nat' for k in KS)).replace('PARY',', '.join(f'+y{k}: Nat' for k in KS)).replace('TOTX',', '.join(tot(k,'todo') for k in KS)).replace('TOTY',', '.join(tot(k,'done') for k in KS))
SL='+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat'; sl='u, bo, no, bc, nc, bs, ns'
# transport from todo to a list with the same counts
def moved(name, src_i, dst, lem, extra=''):
    # Ordn(..., wt(k,i)+total(rest)...) -> Ord(.. dst)
    r=f'''
def {name}({SL}, +done: +List<Nat>, +rest: +List<Nat>{extra}, +h: Ordn({sl}, {', '.join(src_i(k) for k in KS)}, {', '.join(tot(k,'done') for k in KS)})) -> Ord({sl}, done, {dst}):
'''
    for j,k in enumerate(KS):
        args=[(tot(q,dst) if i<j else ('_' if i==j else tot(q,dst))) for i,q in enumerate(KS)]
        # rewrite goal: replace total(k,dst) by source, progressively
        args=[(src_i(q) if i<j else ('_' if i==j else tot(q,dst))) for i,q in enumerate(KS)]
        r+=f"  %{lem(k)} : Ordn({sl}, {', '.join(args)}, {', '.join(tot(q,'done') for q in KS)})\n"
    return r+'  h\n'
o+=moved('ord_swap', lambda k: tot(k,'rest'), 'M.swap(rest)', lambda k: f'total_swap({k}n, rest)')
o+=moved('ord_wake', lambda k: f'Nat.add(wt({k}n, 3n), {tot(k,"rest")})', 'List.append(&2, Nat, rest, [3n])', lambda k: f'total_end({k}n, rest, 3n)')
X=lambda k: tot(k,'rest'); Y=lambda k: tot(k,'done')
def same_sum(k):  # Same(1+x + y, 1) -> Same(x+(1+y),1)
    return f'turn_one({X(k)}, {Y(k)}, hK)'
o+='''
def turn_one(+x: Nat, +y: Nat, +h: Same(Nat.add(1n+x, y), 1n)) -> Same(Nat.add(x, 1n+y), 1n):
  (@lin{X + (1 + Y) <= 1 ;; X: x ;; Y: y ;; (1 + X) + Y <= 1 := same_l(Nat.add(1n+x, y), 1n, h)}@, @lin{1 <= X + (1 + Y) ;; X: x ;; Y: y}@)

# The belt whose turn it is had one; m is its new count of idle ticks.
def slot_turn(+b: Pos, +n: Nat, +x: Nat, +y: Nat, +b1: Pos, +m: Nat, +ok: M.No(Nat.is_eq(m, 60n)), +h: Slot(b, n, 1n+x, y)) -> Slot(b1, m, x, 1n+y):
  match h:
    case Inl{(a, +s)}:
      Inl{(ok, turn_one(x, y, s))}
    case Inr{(a, (b, +s))}:
      is_clash(Slot(b1, m, x, 1n+y), s)

def slot_sleep(+b: Pos, +n: Nat, +x: Nat, +y: Nat, +m: Nat, +ok: M.Yes(Nat.is_eq(m, 60n)), +h: Slot(b, n, 1n+x, y)) -> Slot(P0{}, m, x, y):
  match h:
    case Inl{(a, +s)}:
      Inr{(ok, ({==}, @lin{X + Y <= 0 ;; X: x ;; Y: y ;; (1 + X) + Y <= 1 := same_l(Nat.add(1n+x, y), 1n, s)}@))}
    case Inr{(a, (b, +s))}:
      is_clash(Slot(P0{}, m, x, y), s)

# Nobody has had its turn twice.
def first_turn(+b: Pos, +n: Nat, +x: Nat, +y: Nat, +h: Slot(b, n, 1n+x, y)) -> T.Le(y, 0n):
  match h:
    case Inl{(a, +s)}:
      @lin{Y <= 0 ;; X: x ;; Y: y ;; (1 + X) + Y <= 1 := same_l(Nat.add(1n+x, y), 1n, s)}@
    case Inr{(a, (b, +s))}:
      is_clash(T.Le(y, 0n), s)

def first_one(+x: Nat, +y: Nat, +s: Same(Nat.add(1n+x, y), 1n)) -> T.Le(y, 0n):
  @lin{Y <= 0 ;; X: x ;; Y: y ;; (1 + X) + Y <= 1 := same_l(Nat.add(1n+x, y), 1n, s)}@
'''
names={0:'h0',1:'h1',3:'h3',6:'h6',7:'h7'}
destr='''  (+h0, +r1) = h
  (+h1, +r2) = r1
  (+h3, +r3) = r2
  (+h6, +r4) = r3
  (+h7, +r5) = r4
  (+hb, +r6) = r5
  (+hl, +hu) = r6
'''
W=lambda k,i: 1 if (k==12 or (k==11 and i>10) or k==i) else 0
def lenfix(i, todo_plus, done_plus):  # proof of len claims
    S=lambda k,x: f'{x}{k}'
    atoms=' ;; '.join(f'X{k}: {X(k)} ;; Y{k}: {Y(k)}' for k in (3,6,7,12))
    s=lambda k: f"(({'1 + ' if W(k,i) else ''}X{k}) + Y{k})"
    def aft(k):
        a=W(k,i) if done_plus else 0
        return f"(X{k} + {'(1 + Y%d)'%k if a else 'Y%d'%k})"
    ge=lambda f: f"5 + ({f(3)} + ({f(6)} + {f(7)}))"
    return f"@lin{{{aft(12)} <= {ge(aft)} ;; {atoms} ;; {s(12)} <= {ge(s)} := hl}}@"
def fuel(i, slack):
    s=lambda k: f"{'(1 + X%d)'%k if W(k,i) else 'X%d'%k}"
    atoms=' ;; '.join(f'X{k}: {X(k)}' for k in (0,1,12))
    return f"@lin{{{'1 + (' if slack else ''}X12 + (X0 + X1){')' if slack else ''} <= U ;; {atoms} ;; U: u ;; {s(12)} + ({s(0)} + {s(1)}) <= 1 + U := hu}}@"
B={3:('bo','no'),6:('bc','nc'),7:('bs','ns')}
def ordargs(i,b,n,u='u'):
    a={'bo':'bo','no':'no','bc':'bc','nc':'nc','bs':'bs','ns':'ns'}
    if i in B: a[B[i][0]]=b; a[B[i][1]]=n
    return ', '.join([u]+[a[q] for q in ('bo','no','bc','nc','bs','ns')])
for i in (0,1,2,3,4,5,6,7,8,9,10):
    par=', +b1: Pos, +n1: Nat, +ok: M.No(Nat.is_eq(n1, 60n))' if i in B else ''
    def comp(k):
        if k in (0,1): return f'turn_one({X(k)}, {Y(k)}, h{k})' if i==k else f'h{k}'
        return f'slot_turn({B[k][0]}, {B[k][1]}, {X(k)}, {Y(k)}, b1, n1, ok, h{k})' if i==k else f'h{k}'
    slack=i in (0,1)
    U='1n+u' 
    target=f"Ord({ordargs(i,'b1','n1')}, {i}n <> done, rest)"
    if slack:  # keep one visit in hand for a belt that wakes
        o+=f'''
def ord_turn{i}({SL}, +done: +List<Nat>, +rest: +List<Nat>, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, {i}n <> rest)) -> M.Both(Ord(u, bo, no, bc, nc, bs, ns, {i}n <> done, rest), T.Le(1n+Nat.add({X(12)}, Nat.add({X(0)}, {X(1)})), u)):
{destr}  (({comp(0)}, ({comp(1)}, (h3, (h6, (h7, (hb, ({lenfix(i,0,1)}, {fuel(i,False)}))))))), {fuel(i,True)})
'''
    else:
        o+=f'''
def ord_turn{i}({SL}, +done: +List<Nat>, +rest: +List<Nat>{par}, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, {i}n <> rest)) -> {target}:
{destr}  ({comp(0)}, ({comp(1)}, ({comp(3)}, ({comp(6)}, ({comp(7)}, (hb, ({lenfix(i,0,1)}, {fuel(i,False)})))))))
'''
for i in (3,6,7,8,9):
    par=', +n1: Nat, +ok: M.Yes(Nat.is_eq(n1, 60n))' if i in B else ''
    def comp(k): return f'slot_sleep({B[k][0]}, {B[k][1]}, {X(k)}, {Y(k)}, n1, ok, h{k})' if i==k else f'h{k}'
    a=ordargs(i,'P0{}','n1')
    o+=f'''
def ord_sleep{i}({SL}, +done: +List<Nat>, +rest: +List<Nat>{par}, +h: Ord(1n+u, bo, no, bc, nc, bs, ns, done, {i}n <> rest)) -> Ord({a}, done, M.swap(rest)):
{destr}  ord_swap({a}, done, rest, (h0, (h1, ({comp(3)}, ({comp(6)}, ({comp(7)}, (hb, ({lenfix(i,0,0)}, {fuel(i,False)}))))))))
'''
# a push onto the outlet belt
o+=f'''
def slot_wake(b: Bool, +bo: Pos, +no: Nat, +x: Nat, +y: Nat, +b1: Pos, +e: {{Nat.is_eq(no, 60n) == b : Bool}}, +h: Slot(bo, no, x, y)) -> Slot(b1, 0n, Nat.add(M.ones(b), x), y):
  match b h:
    case True{{}} Inl{{(+a, s)}}:
      is_clash(Slot(b1, 0n, 1n+x, y), Equal.trans(Bool, False{{}}, Nat.is_eq(no, 60n), True{{}}, Equal.sym(Bool, Nat.is_eq(no, 60n), False{{}}, a), e))
    case True{{}} Inr{{(a, (b, +s))}}:
      Inl{{({{==}}, (@lin{{(1 + X) + Y <= 1 ;; X: x ;; Y: y ;; X + Y <= 0 := s}}@, @lin{{1 <= (1 + X) + Y ;; X: x ;; Y: y}}@))}}
    case False{{}} Inl{{(a, +s)}}:
      Inl{{({{==}}, s)}}
    case False{{}} Inr{{(+a, s)}}:
      is_clash(Slot(b1, 0n, x, y), Equal.trans(Bool, False{{}}, Nat.is_eq(no, 60n), True{{}}, Equal.sym(Bool, Nat.is_eq(no, 60n), False{{}}, e), a))

def ord_push.if(b: Bool, {SL}, +done: +List<Nat>, +rest: +List<Nat>, +b1: Pos, +e: {{Nat.is_eq(no, 60n) == b : Bool}}, +h: Ord({sl}, done, rest), +hv: T.Le(1n+Nat.add({X(12)}, Nat.add({X(0)}, {X(1)})), u)) ->
    Ord(u, b1, 0n, bc, nc, bs, ns, done, M.wake(b, 3n, rest)):
  match b:
    case True{{}}:
{chr(10).join('    '+q for q in destr.rstrip().split(chr(10)))}
      ord_wake(u, b1, 0n, bc, nc, bs, ns, done, rest, (h0, (h1, (slot_wake(True{{}}, bo, no, {X(3)}, {Y(3)}, b1, e, h3), (h6, (h7, (hb, (
        @lin{{(1 + X12) + Y12 <= 5 + (((1 + X3) + Y3) + ((X6 + Y6) + (X7 + Y7))) ;; {' ;; '.join(f'X{k}: {X(k)} ;; Y{k}: {Y(k)}' for k in (3,6,7,12))} ;; X12 + Y12 <= 5 + ((X3 + Y3) + ((X6 + Y6) + (X7 + Y7))) := hl}}@, hv))))))))
    case False{{}}:
{chr(10).join('    '+q for q in destr.rstrip().split(chr(10)))}
      (h0, (h1, (slot_wake(False{{}}, bo, no, {X(3)}, {Y(3)}, b1, e, h3), (h6, (h7, r5)))))

def ord_woken({SL}, +done: +List<Nat>, +rest: +List<Nat>, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +h: Ord({sl}, done, rest), +hv: T.Le(1n+Nat.add({X(12)}, Nat.add({X(0)}, {X(1)})), u), +w: Woken(bo, no, rest, b1, no1, todo1)) ->
    Ord(u, b1, no1, bc, nc, bs, ns, done, todo1):
  match w:
    case Inl{{(+e1, (+e2, +e3))}}:
      %Equal.sym(Pos, b1, bo, e1) : Ord(u, _, no1, bc, nc, bs, ns, done, todo1)
      %Equal.sym(Nat, no1, no, e2) : Ord(u, bo, _, bc, nc, bs, ns, done, todo1)
      %Equal.sym(+List<Nat>, todo1, rest, e3) : Ord(u, bo, no, bc, nc, bs, ns, done, _)
      h
    case Inr{{(+e1, +e2)}}:
      %Equal.sym(Nat, no1, 0n, e1) : Ord(u, b1, _, bc, nc, bs, ns, done, todo1)
      %Equal.sym(+List<Nat>, todo1, M.wake(Nat.is_eq(no, 60n), 3n, rest), e2) : Ord(u, b1, 0n, bc, nc, bs, ns, done, _)
      ord_push.if(Nat.is_eq(no, 60n), {sl}, done, rest, b1, {{==}}, h, hv)
'''
open('w.b','w').write(o)
