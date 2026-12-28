# lemmas for one belt kind x with step S, new distance N, table fit F
def common(x,S,N,F,sp):
    return f'''
# d: an item on the belt has at most d visits to the end.
def At_{x}(d: Nat, +p: U32) -> Data:
  M.Both(T.Below(p, M.one()), pos_{x}(d, p))

def at_in_{x}(-d: Nat, +p: U32, h: At_{x}(d, p)) -> T.Below(p, M.one()):
  (a, b) = h
  a

def at_pos_{x}(-d: Nat, +p: U32, h: At_{x}(d, p)) -> pos_{x}(d, p):
  (a, b) = h
  b

def at_up_{x}(+d: Nat, +e: Nat, +p: U32, +le: T.Le(d, e), +h: At_{x}(d, p)) -> At_{x}(e, p):
  (at_in_{x}(d, p, h), pos_mono_{x}(d, e, p, at_in_{x}(d, p, h), le, at_pos_{x}(d, p, h)))

def zero_low_{x}(+p: U32) -> T.Below(0, p):
  T.val_le(0, p, A.le_trans(T.val(0), 0n, T.val(p), k13_{x}(), A.zero_le(T.val(p))))

# From anywhere on the belt it is {N} at most.
def at_any_{x}(+d: Nat, +p: U32, +tp: T.Below(p, M.one()), +le: T.Le({N}n, d)) -> At_{x}(d, p):
  (tp, pos_mono_{x}({N}n, d, p, tp, le, T.below_trans(M.one(), (0 + del_{x}({N}n) : U32), (p + del_{x}({N}n) : U32), pos_new_{x}(),
    T.shift_le(0, p, del_{x}({N}n), T.small(p, M.one(), tp, k1_{x}()), del_tall_{x}({N}n), zero_low_{x}(p)))))

def at_new_{x}(+d: Nat, +le: T.Le({N}n, d)) -> At_{x}(d, 0):
  at_any_{x}(d, 0, k10_{x}(), le)

def at_lead_{x}(+p: U32, +d: Nat, +h: At_{x}(1n+d, p)) -> At_{x}(d, M.lead(p, {sp}(), M.one())):
  (in_belt_{x}(M.lead(p, {sp}(), M.one()), M.lead_ok(p, {sp}(), M.one())), lead_far_{x}(p, d, at_in_{x}(1n+d, p, h), at_pos_{x}(1n+d, p, h)))

def at_lead0_{x}(+p: U32, +h: At_{x}(0n, p)) -> At_{x}(0n, M.lead(p, {sp}(), M.one())):
  at_lead_{x}(p, 0n, at_up_{x}(0n, 1n, p, {{==}}, h))

def same_pk_{x}(c: Bool, +a: Nat) -> T.Le(pk_{x}(c, a, a), a):
  match c:
    case True{{}}:
      A.le_refl(a)
    case False{{}}:
      A.le_refl(a)

def at_follow_{x}.if(b: Bool, +q: U32, +p: U32, +d: Nat, +e: {{Nat.is_le(d, {F}n) == b : Bool}}, +hq: At_{x}({S+1}n+d, q), +hp: At_{x}(d, p)) ->
    At_{x}({S}n+d, M.follow(q, p, {sp}(), M.one())):
  match b:
    case True{{}}:
      +to = {{in_belt_{x}(M.follow(q, p, {sp}(), M.one()), M.follow_ok(q, p, {sp}(), M.one())) : T.Below(M.follow(q, p, {sp}(), M.one()), M.one())}}
      (to, pos_mono_{x}(mx_{x}({S}n+d, {S}n+d), {S}n+d, M.follow(q, p, {sp}(), M.one()), to, same_pk_{x}(Nat.is_le({S}n+d, {S}n+d), {S}n+d),
        follow_far_{x}(q, p, {S+1}n+d, d, at_in_{x}({S+1}n+d, q, hq), at_in_{x}(d, p, hp), at_pos_{x}({S+1}n+d, q, hq), at_pos_{x}(d, p, hp), e)))
    case False{{}}:
      at_any_{x}({S}n+d, M.follow(q, p, {sp}(), M.one()), in_belt_{x}(M.follow(q, p, {sp}(), M.one()), M.follow_ok(q, p, {sp}(), M.one())),
        @lin{{{N} <= {S} + dd ;; dd: d ;; {F+1} <= dd := A.succ_le_of_lt({F}n, d, A.lt_of_le_false(d, {F}n, e))}}@)

# The follower of an item that is d from the end after its own move.
def at_follow_{x}(+q: U32, +p: U32, +d: Nat, +hq: At_{x}({S+1}n+d, q), +hp: At_{x}(d, p)) -> At_{x}({S}n+d, M.follow(q, p, {sp}(), M.one())):
  at_follow_{x}.if(Nat.is_le(d, {F}n), q, p, d, {{==}}, hq, hp)

def at_low_{x}(+d: Nat, +a: U32, +b: U32, +ha: At_{x}(d, a), +hb: At_{x}(d, b)) -> At_{x}(d, M.lower(a, b)):
  (T.below_trans(M.lower(a, b), a, M.one(), low_l_{x}(a, b), at_in_{x}(d, a, ha)), pos_low_{x}(d, a, b, at_pos_{x}(d, a, ha), at_pos_{x}(d, b, hb)))

# e: the front item's distance. Each item further back is {S} more.
def Items_{x}(+e: Nat, b: Pos) -> Data:
  match b:
    case P0{{}}:
      Unit
    case P1{{+p}}:
      At_{x}(e, p)
    case P2{{+p, +q}}:
      M.Both(At_{x}(e, p), At_{x}({S}n+e, q))
    case P3{{+p, +q, +r}}:
      M.Both(At_{x}(e, p), M.Both(At_{x}({S}n+e, q), At_{x}({2*S}n+e, r)))

# The distance of the last item: when it is at the end the belt is empty.
def len_{x}(+e: Nat, b: Pos) -> Nat:
  match b:
    case P0{{}}:
      0n
    case P1{{p}}:
      e
    case P2{{p, q}}:
      {S}n+e
    case P3{{p, q, r}}:
      {2*S}n+e

def not_end_{x}(+p: U32, +h: At_{x}(0n, p), +e: M.No(U32.is_le(M.one(), p))) -> Empty:
  M.clash(Equal.trans(Bool, False{{}}, U32.is_le(M.one(), p), True{{}}, Equal.sym(Bool, U32.is_le(M.one(), p), False{{}}, e),
    pos_end_{x}(p, at_in_{x}(0n, p, h), at_pos_{x}(0n, p, h))))
'''
o='''
# ---- The visit of a belt ----

def size(b: Pos) -> Nat:
  match b:
    case P0{}:
      0n
    case P1{p}:
      1n
    case P2{p, q}:
      2n
    case P3{p, q, r}:
      3n

def Same(+a: Nat, +b: Nat) -> Data:
  M.Both(T.Le(a, b), T.Le(b, a))

def same_l(+a: Nat, +b: Nat, h: Same(a, b)) -> T.Le(a, b):
  (x, y) = h
  x

def same_r(+a: Nat, +b: Nat, h: Same(a, b)) -> T.Le(b, a):
  (x, y) = h
  y
'''
o+=common('f',5,13,25,'fast')+common('o',12,29,54,'slow')
o+='''
# ---- A supply belt ----

def stock(k: Sk) -> Nat:
  match k:
    case Sk{x, y, f}:
      Nat.add(x, y)

def Fits(k: Sk) -> Data:
  match k:
    case Sk{+x, +y, f}:
      M.Both(T.Le(x, 10n), T.Le(y, 10n))

def Full(k: Sk) -> Data:
  match k:
    case Sk{+x, +y, f}:
      M.Both(T.Le(10n, x), T.Le(10n, y))

def Took(+k: Sk, m: Maybe<&2, Sk>) -> Data:
  match m:
    case None{}:
      Full(k)
    case Some{+j}:
      M.Both(Fits(j), Same(stock(j), 1n+stock(k)))

def took.at(b: Bool, c: Bool, +x: Nat, +y: Nat, f: Bool, +e: {Nat.is_lt(x, 10n) == b : Bool}, +g: {Nat.is_lt(y, 10n) == c : Bool}, +hx: T.Le(x, 10n), +hy: T.Le(y, 10n)) ->
    Took(Sk{x, y, f}, takes(b, c, Sk{x, y, f})):
  match b c f:
    case True{} True{} False{}:
      ((A.succ_le_of_lt(x, 10n, e), hy), (A.le_refl(1n+Nat.add(x, y)), A.le_refl(1n+Nat.add(x, y))))
    case True{} True{} True{}:
      ((hx, A.succ_le_of_lt(y, 10n, g)), (@lin{X + (1 + Y) <= 1 + (X + Y) ;; X: x ;; Y: y}@, @lin{1 + (X + Y) <= X + (1 + Y) ;; X: x ;; Y: y}@))
    case True{} False{} f:
      ((A.succ_le_of_lt(x, 10n, e), hy), (A.le_refl(1n+Nat.add(x, y)), A.le_refl(1n+Nat.add(x, y))))
    case False{} True{} f:
      ((hx, A.succ_le_of_lt(y, 10n, g)), (@lin{X + (1 + Y) <= 1 + (X + Y) ;; X: x ;; Y: y}@, @lin{1 + (X + Y) <= X + (1 + Y) ;; X: x ;; Y: y}@))
    case False{} False{} f:
      (A.le_of_lt_false(x, 10n, e), A.le_of_lt_false(y, 10n, g))

def took_ok(k: Sk, h: Fits(k)) -> Took(k, through(k)):
  match k:
    case Sk{+x, +y, f}:
      (+hx, +hy) = h
      took.at(Nat.is_lt(x, 10n), Nat.is_lt(y, 10n), x, y, f, {==}, {==}, hx, hy)

def Space(b: Pos) -> Data:
  match b:
    case P0{}:
      Unit
    case P1{p}:
      Unit
    case P2{+p, +q}:
      Sp(p, q)
    case P3{+p, +q, +r}:
      M.Both(Sp(p, q), Sp(q, r))

# lo is not above the last item. True from a belt's visit to the next feed.
def Ends(b: Pos, +lo: U32) -> Data:
  match b:
    case P0{}:
      Unit
    case P1{p}:
      T.Below(lo, p)
    case P2{p, q}:
      T.Below(lo, q)
    case P3{p, q, r}:
      T.Below(lo, r)

def Belt_f(+e: Nat, +b: Pos, +lo: U32) -> Data:
  M.Both(Items_f(e, b), M.Both(At_f(len_f(e, b), lo), Space(b)))

def Some_f(+u: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_f(e, b, lo), M.Both(Ends(b, lo), T.Le(len_f(e, b), u)))>

# After a visit: s items in the smelters and on the belt, the last of them at most u from the end.
def Done(+s: Nat, +u: Nat, o: Out) -> Data:
  match o:
    case Out{+k, +b, +lo}:
      M.Both(Fits(k), M.Both(Same(Nat.add(stock(k), size(b)), s), Some_f(u, b, lo)))

def Jam(o: Out) -> Data:
  match o:
    case Out{+k, b, lo}:
      Full(k)

def low_one() -> At_f(0n, M.one()):
  (below_refl_f(M.one()), pos_at_f(M.one(), below_refl_f(M.one()), below_refl_f(M.one())))

def same_on(+a: Nat, +b: Nat, +s: Nat, +h: Same(a, 1n+b), +g: Same(s, 1n+b)) -> Same(a, s):
  (@lin{A1 <= S ;; A1: a ;; B: b ;; S: s ;; A1 <= 1 + B := same_l(a, 1n+b, h) ;; 1 + B <= S := same_r(s, 1n+b, g)}@,
    @lin{S <= A1 ;; A1: a ;; B: b ;; S: s ;; S <= 1 + B := same_l(s, 1n+b, g) ;; 1 + B <= A1 := same_r(a, 1n+b, h)}@)

def add0(+a: Nat, +s: Nat, +h: Same(a, s)) -> Same(Nat.add(a, 0n), s):
  (@lin{A1 + 0 <= S ;; A1: a ;; S: s ;; A1 <= S := same_l(a, s, h)}@, @lin{S <= A1 + 0 ;; A1: a ;; S: s ;; S <= A1 := same_r(a, s, h)}@)

def shift(+a: Nat, +b: Nat, +n: Nat, +s: Nat, +h: Same(a, 1n+b), +g: Same(Nat.add(b, 1n+n), s)) -> Same(Nat.add(a, n), s):
  (@lin{A1 + N <= S ;; A1: a ;; B: b ;; N: n ;; S: s ;; A1 <= 1 + B := same_l(a, 1n+b, h) ;; B + (1 + N) <= S := same_l(Nat.add(b, 1n+n), s, g)}@,
    @lin{S <= A1 + N ;; A1: a ;; B: b ;; N: n ;; S: s ;; 1 + B <= A1 := same_r(a, 1n+b, h) ;; S <= B + (1 + N) := same_r(Nat.add(b, 1n+n), s, g)}@)

# One item, d from the end after its move.
def stay1_ok(+k: Sk, +p: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 1n), s), +hp: At_f(d, p)) -> Done(s, d, Out{k, P1{p}, p}):
  (fit, (hs, (d, ((hp, (hp, Unit{})), (below_refl_f(p), A.le_refl(d))))))

def gone1_ok(+k: Sk, +j: Sk, +d: Nat, +s: Nat, +hs: Same(Nat.add(stock(k), 1n), s), +t: M.Both(Fits(j), Same(stock(j), 1n+stock(k)))) -> Done(s, d, Out{j, P0{}, M.one()}):
  (+fj, +hj) = t
  (fj, (shift(stock(j), stock(k), 0n, s, hj, hs), (0n, ((Unit{}, (low_one(), Unit{})), (Unit{}, A.zero_le(d))))))

def at1_ok(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 1n), s), +hp: At_f(d, p), +t: Took(k, m)) ->
    Done(s, d, at1(end, m, k, p)):
  match end m:
    case True{} Some{+j}:
      gone1_ok(k, j, d, s, hs, t)
    case True{} None{}:
      stay1_ok(k, p, d, s, fit, hs, hp)
    case False{} m:
      stay1_ok(k, p, d, s, fit, hs, hp)

def mv1_ok(+k: Sk, +p: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 1n), s), +hp: At_f(d, p)) -> Done(s, d, mv1(k, p)):
  at1_ok(U32.is_le(M.one(), p), through(k), k, p, d, s, fit, hs, hp, took_ok(k, fit))

def stay2_ok(+k: Sk, +p: U32, +q: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 2n), s), +hp: At_f(d, p), +hq: At_f(5n+d, q), +hs2: Sp(p, q)) ->
    Done(s, 5n+d, stay2(k, p, q)):
  (fit, (hs, (d, (((hp, hq), (at_low_f(5n+d, p, q, at_up_f(d, 5n+d, p, A.le_add_l(5n, d), hp), hq), hs2)), (low_r_f(p, q), A.le_refl(5n+d))))))

def at2_ok(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +q: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 2n), s), +hp: At_f(d, p), +hq: At_f(6n+d, q), +hs2: Sp(p, q), +t: Took(k, m)) ->
    Done(s, 5n+d, at2(end, m, k, p, q)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      mv1_ok(j, M.lead(q, fast(), M.one()), 5n+d, s, fj, shift(stock(j), stock(k), 1n, s, hj, hs), at_lead_f(q, 5n+d, hq))
    case True{} None{}:
      stay2_ok(k, p, M.follow(q, p, fast(), M.one()), d, s, fit, hs, hp, at_follow_f(q, p, d, hq, hp), sp_on(p, p, q, hs2, h => h))
    case False{} m:
      stay2_ok(k, p, M.follow(q, p, fast(), M.one()), d, s, fit, hs, hp, at_follow_f(q, p, d, hq, hp), sp_on(p, p, q, hs2, h => h))

def mv2_ok(+k: Sk, +p: U32, +q: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 2n), s), +hp: At_f(d, p), +hq: At_f(6n+d, q), +hs2: Sp(p, q)) ->
    Done(s, 5n+d, mv2(k, p, q)):
  at2_ok(U32.is_le(M.one(), p), through(k), k, p, q, d, s, fit, hs, hp, hq, hs2, took_ok(k, fit))

def stay3_ok(+k: Sk, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(d, p), +hq: At_f(5n+d, q), +hr: At_f(10n+d, r),
  +hs2: Sp(p, q), +hs3: Sp(q, r)) -> Done(s, 10n+d, stay3(k, p, q, r)):
  (fit, (hs, (d, (((hp, (hq, hr)), (at_low_f(10n+d, M.lower(p, q), r, at_low_f(10n+d, p, q, at_up_f(d, 10n+d, p, A.le_add_l(10n, d), hp), at_up_f(5n+d, 10n+d, q, A.le_add_l(5n, 5n+d), hq)), hr), (hs2, hs3))),
    (low_r_f(M.lower(p, q), r), A.le_refl(10n+d))))))

def jam3_ok(+k: Sk, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(d, p), +hq: At_f(6n+d, q), +hr: At_f(11n+d, r),
  +hs2: Sp(p, q), +hs3: Sp(q, r)) -> Done(s, 10n+d, stay3q(k, p, M.follow(q, p, fast(), M.one()), r)):
  +q1 = {M.follow(q, p, fast(), M.one()) : U32}
  +h1 = {at_follow_f(q, p, d, hq, hp) : At_f(5n+d, q1)}
  stay3_ok(k, p, q1, M.follow(r, q1, fast(), M.one()), d, s, fit, hs, hp, h1, at_follow_f(r, q1, 5n+d, hr, h1), sp_on(p, p, q, hs2, h => h),
    sp_on(q, q1, r, hs3, h => wide_follow(q, p, at_in_f(6n+d, q, hq), h)))

def at3_ok(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(d, p), +hq: At_f(6n+d, q), +hr: At_f(11n+d, r),
  +hs2: Sp(p, q), +hs3: Sp(q, r), +t: Took(k, m)) -> Done(s, 10n+d, at3(end, m, k, p, q, r)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      mv2_ok(j, M.lead(q, fast(), M.one()), r, 5n+d, s, fj, shift(stock(j), stock(k), 2n, s, hj, hs), at_lead_f(q, 5n+d, hq), hr,
        sp_up(q, M.lead(q, fast(), M.one()), r, hs3, h => wide_lead(q, at_in_f(6n+d, q, hq), h)))
    case True{} None{}:
      jam3_ok(k, p, q, r, d, s, fit, hs, hp, hq, hr, hs2, hs3)
    case False{} m:
      jam3_ok(k, p, q, r, d, s, fit, hs, hp, hq, hr, hs2, hs3)

def mv3_ok(+k: Sk, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(d, p), +hq: At_f(6n+d, q), +hr: At_f(11n+d, r),
  +hs2: Sp(p, q), +hs3: Sp(q, r)) -> Done(s, 10n+d, mv3(k, p, q, r)):
  at3_ok(U32.is_le(M.one(), p), through(k), k, p, q, r, d, s, fit, hs, hp, hq, hr, hs2, hs3, took_ok(k, fit))

# The end of a visit: the last item came one nearer, or both smelters are full.
def Went(+s: Nat, +t: Nat, +o: Out) -> Data:
  Either<&2, &2, Done(s, A.pred(t), o), M.Both(Jam(o), Done(s, 10n, o))>

# The front item stood at the end already.
def top1(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 1n), s), +hp: At_f(0n, p), +t: Took(k, m)) -> Went(s, 0n, at1(end, m, k, p)):
  match end m:
    case True{} Some{+j}:
      Inl{gone1_ok(k, j, 0n, s, hs, t)}
    case True{} None{}:
      Inl{stay1_ok(k, p, 0n, s, fit, hs, hp)}
    case False{} m:
      Inl{stay1_ok(k, p, 0n, s, fit, hs, hp)}

def top2(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +q: U32, +s: Nat, +e: {U32.is_le(M.one(), p) == end : Bool}, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 2n), s), +hp: At_f(0n, p), +hq: At_f(5n, q), +hs2: Sp(p, q), +t: Took(k, m)) ->
    Went(s, 5n, at2(end, m, k, p, q)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      Inl{mv1_ok(j, M.lead(q, fast(), M.one()), 4n, s, fj, shift(stock(j), stock(k), 1n, s, hj, hs), at_lead_f(q, 4n, hq))}
    case True{} None{}:
      Inr{(t, up_done(5n, 10n, s, stay2(k, p, M.follow(q, p, fast(), M.one())), {==}, at2_ok(True{}, None{}, k, p, q, 0n, s, fit, hs, hp, at_up_f(5n, 6n, q, {==}, hq), hs2, t)))}
    case False{} m:
      Empty.absurd(Went(s, 5n, at2(False{}, m, k, p, q)), not_end_f(p, hp, e))

def top3(end: Bool, m: Maybe<&2, Sk>, +k: Sk, +p: U32, +q: U32, +r: U32, +s: Nat, +e: {U32.is_le(M.one(), p) == end : Bool}, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(0n, p), +hq: At_f(5n, q), +hr: At_f(10n, r),
  +hs2: Sp(p, q), +hs3: Sp(q, r), +t: Took(k, m)) -> Went(s, 10n, at3(end, m, k, p, q, r)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      Inl{mv2_ok(j, M.lead(q, fast(), M.one()), r, 4n, s, fj, shift(stock(j), stock(k), 2n, s, hj, hs), at_lead_f(q, 4n, hq), hr,
        sp_up(q, M.lead(q, fast(), M.one()), r, hs3, h => wide_lead(q, at_in_f(5n, q, hq), h)))}
    case True{} None{}:
      Inr{(t, at3_ok(True{}, None{}, k, p, q, r, 0n, s, fit, hs, hp, at_up_f(5n, 6n, q, {==}, hq), at_up_f(10n, 11n, r, {==}, hr), hs2, hs3, t))}
    case False{} m:
      Empty.absurd(Went(s, 10n, at3(False{}, m, k, p, q, r)), not_end_f(p, hp, e))

def go1_ok(e: Nat, +k: Sk, +p: U32, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 1n), s), +hp: At_f(e, p)) -> Went(s, e, mv1(k, M.lead(p, fast(), M.one()))):
  match e:
    case 0n:
      top1(U32.is_le(M.one(), M.lead(p, fast(), M.one())), through(k), k, M.lead(p, fast(), M.one()), s, fit, hs, at_lead0_f(p, hp), took_ok(k, fit))
    case 1n+(+d):
      Inl{mv1_ok(k, M.lead(p, fast(), M.one()), d, s, fit, hs, at_lead_f(p, d, hp))}

def go2_ok(e: Nat, +k: Sk, +p: U32, +q: U32, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 2n), s), +hp: At_f(e, p), +hq: At_f(5n+e, q), +hs2: Sp(p, q)) ->
    Went(s, 5n+e, mv2(k, M.lead(p, fast(), M.one()), q)):
  match e:
    case 0n:
      top2(U32.is_le(M.one(), M.lead(p, fast(), M.one())), through(k), k, M.lead(p, fast(), M.one()), q, s, {==}, fit, hs, at_lead0_f(p, hp), hq,
        sp_up(p, M.lead(p, fast(), M.one()), q, hs2, h => wide_lead(p, at_in_f(0n, p, hp), h)), took_ok(k, fit))
    case 1n+(+d):
      Inl{mv2_ok(k, M.lead(p, fast(), M.one()), q, d, s, fit, hs, at_lead_f(p, d, hp), hq, sp_up(p, M.lead(p, fast(), M.one()), q, hs2, h => wide_lead(p, at_in_f(1n+d, p, hp), h)))}

def go3_ok(e: Nat, +k: Sk, +p: U32, +q: U32, +r: U32, +s: Nat, +fit: Fits(k), +hs: Same(Nat.add(stock(k), 3n), s), +hp: At_f(e, p), +hq: At_f(5n+e, q), +hr: At_f(10n+e, r), +hs2: Sp(p, q), +hs3: Sp(q, r)) ->
    Went(s, 10n+e, mv3(k, M.lead(p, fast(), M.one()), q, r)):
  match e:
    case 0n:
      top3(U32.is_le(M.one(), M.lead(p, fast(), M.one())), through(k), k, M.lead(p, fast(), M.one()), q, r, s, {==}, fit, hs, at_lead0_f(p, hp), hq, hr,
        sp_up(p, M.lead(p, fast(), M.one()), q, hs2, h => wide_lead(p, at_in_f(0n, p, hp), h)), hs3, took_ok(k, fit))
    case 1n+(+d):
      Inl{mv3_ok(k, M.lead(p, fast(), M.one()), q, r, d, s, fit, hs, at_lead_f(p, d, hp), hq, hr, sp_up(p, M.lead(p, fast(), M.one()), q, hs2, h => wide_lead(p, at_in_f(1n+d, p, hp), h)), hs3)}

# ---- The outlet belt ----

def Belt_o(+e: Nat, +b: Pos, +lo: U32) -> Data:
  M.Both(Items_o(e, b), At_o(len_o(e, b), lo))

def Some_o(+u: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_o(e, b, lo), T.Le(len_o(e, b), u))>

# s: silicon on the belt and sold so far in this tick.
def Sent(+s: Nat, +u: Nat, o: Sold) -> Data:
  match o:
    case Sold{+x, +b, +lo}:
      M.Both(Same(Nat.add(x, size(b)), s), Some_o(u, b, lo))

def low_one_o() -> At_o(0n, M.one()):
  (below_refl_o(M.one()), pos_at_o(M.one(), below_refl_o(M.one()), below_refl_o(M.one())))

def step_one(+x: Nat, +n: Nat, +s: Nat, +g: Same(Nat.add(x, 1n+n), s)) -> Same(Nat.add(1n+x, n), s):
  shift(1n+x, x, n, s, (A.le_refl(1n+x), A.le_refl(1n+x)), g)

def o1_ok(end: Bool, +x: Nat, +p: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 1n), s), +hp: At_o(d, p)) -> Sent(s, d, o1(end, x, p)):
  match end:
    case False{}:
      (hs, (d, ((hp, hp), A.le_refl(d))))
    case True{}:
      (step_one(x, 0n, s, hs), (0n, ((Unit{}, low_one_o()), A.zero_le(d))))

def ov1_ok(+x: Nat, +p: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 1n), s), +hp: At_o(d, p)) -> Sent(s, d, ov1(x, p)):
  o1_ok(U32.is_le(M.one(), p), x, p, d, s, hs, hp)

def o2_ok(end: Bool, +x: Nat, +p: U32, +q: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 2n), s), +hp: At_o(d, p), +hq: At_o(13n+d, q)) -> Sent(s, 12n+d, o2(end, x, p, q)):
  match end:
    case False{}:
      +q1 = {M.follow(q, p, slow(), M.one()) : U32}
      +h1 = {at_follow_o(q, p, d, hq, hp) : At_o(12n+d, q1)}
      (hs, (d, (((hp, h1), at_low_o(12n+d, p, q1, at_up_o(d, 12n+d, p, A.le_add_l(12n, d), hp), h1)), A.le_refl(12n+d))))
    case True{}:
      ov1_ok(1n+x, M.lead(q, slow(), M.one()), 12n+d, s, step_one(x, 1n, s, hs), at_lead_o(q, 12n+d, hq))

def ov2_ok(+x: Nat, +p: U32, +q: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 2n), s), +hp: At_o(d, p), +hq: At_o(13n+d, q)) -> Sent(s, 12n+d, ov2(x, p, q)):
  o2_ok(U32.is_le(M.one(), p), x, p, q, d, s, hs, hp, hq)

def o3_ok(end: Bool, +x: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 3n), s), +hp: At_o(d, p), +hq: At_o(13n+d, q), +hr: At_o(25n+d, r)) -> Sent(s, 24n+d, o3(end, x, p, q, r)):
  match end:
    case False{}:
      +q1 = {M.follow(q, p, slow(), M.one()) : U32}
      +h1 = {at_follow_o(q, p, d, hq, hp) : At_o(12n+d, q1)}
      +r1 = {M.follow(r, q1, slow(), M.one()) : U32}
      +h2 = {at_follow_o(r, q1, 12n+d, hr, h1) : At_o(24n+d, r1)}
      (hs, (d, (((hp, (h1, h2)), at_low_o(24n+d, M.lower(p, q1), r1, at_low_o(24n+d, p, q1, at_up_o(d, 24n+d, p, A.le_add_l(24n, d), hp), at_up_o(12n+d, 24n+d, q1, A.le_add_l(12n, 12n+d), h1)), h2)), A.le_refl(24n+d))))
    case True{}:
      ov2_ok(1n+x, M.lead(q, slow(), M.one()), r, 12n+d, s, step_one(x, 2n, s, hs), at_lead_o(q, 12n+d, hq), hr)

def ov3_ok(+x: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 3n), s), +hp: At_o(d, p), +hq: At_o(13n+d, q), +hr: At_o(25n+d, r)) -> Sent(s, 24n+d, ov3(x, p, q, r)):
  o3_ok(U32.is_le(M.one(), p), x, p, q, r, d, s, hs, hp, hq, hr)

# With the front item at the end already it leaves.
def out2(end: Bool, +x: Nat, +p: U32, +q: U32, +s: Nat, +e: {U32.is_le(M.one(), p) == end : Bool}, +hs: Same(Nat.add(x, 2n), s), +hp: At_o(0n, p), +hq: At_o(12n, q)) -> Sent(s, 11n, o2(end, x, p, q)):
  match end:
    case False{}:
      Empty.absurd(Sent(s, 11n, o2(False{}, x, p, q)), not_end_o(p, hp, e))
    case True{}:
      ov1_ok(1n+x, M.lead(q, slow(), M.one()), 11n, s, step_one(x, 1n, s, hs), at_lead_o(q, 11n, hq))

def out3(end: Bool, +x: Nat, +p: U32, +q: U32, +r: U32, +s: Nat, +e: {U32.is_le(M.one(), p) == end : Bool}, +hs: Same(Nat.add(x, 3n), s), +hp: At_o(0n, p), +hq: At_o(12n, q), +hr: At_o(24n, r)) -> Sent(s, 23n, o3(end, x, p, q, r)):
  match end:
    case False{}:
      Empty.absurd(Sent(s, 23n, o3(False{}, x, p, q, r)), not_end_o(p, hp, e))
    case True{}:
      ov2_ok(1n+x, M.lead(q, slow(), M.one()), r, 11n, s, step_one(x, 2n, s, hs), at_lead_o(q, 11n, hq), hr)

def ogo1(e: Nat, +x: Nat, +p: U32, +s: Nat, +hs: Same(Nat.add(x, 1n), s), +hp: At_o(e, p)) -> Sent(s, A.pred(e), ov1(x, M.lead(p, slow(), M.one()))):
  match e:
    case 0n:
      ov1_ok(x, M.lead(p, slow(), M.one()), 0n, s, hs, at_lead0_o(p, hp))
    case 1n+(+d):
      ov1_ok(x, M.lead(p, slow(), M.one()), d, s, hs, at_lead_o(p, d, hp))

def ogo2(e: Nat, +x: Nat, +p: U32, +q: U32, +s: Nat, +hs: Same(Nat.add(x, 2n), s), +hp: At_o(e, p), +hq: At_o(12n+e, q)) -> Sent(s, 11n+e, ov2(x, M.lead(p, slow(), M.one()), q)):
  match e:
    case 0n:
      out2(U32.is_le(M.one(), M.lead(p, slow(), M.one())), x, M.lead(p, slow(), M.one()), q, s, {==}, hs, at_lead0_o(p, hp), hq)
    case 1n+(+d):
      ov2_ok(x, M.lead(p, slow(), M.one()), q, d, s, hs, at_lead_o(p, d, hp), hq)

def ogo3(e: Nat, +x: Nat, +p: U32, +q: U32, +r: U32, +s: Nat, +hs: Same(Nat.add(x, 3n), s), +hp: At_o(e, p), +hq: At_o(12n+e, q), +hr: At_o(24n+e, r)) -> Sent(s, 23n+e, ov3(x, M.lead(p, slow(), M.one()), q, r)):
  match e:
    case 0n:
      out3(U32.is_le(M.one(), M.lead(p, slow(), M.one())), x, M.lead(p, slow(), M.one()), q, r, s, {==}, hs, at_lead0_o(p, hp), hq, hr)
    case 1n+(+d):
      ov3_ok(x, M.lead(p, slow(), M.one()), q, r, d, s, hs, at_lead_o(p, d, hp), hq, hr)
'''
o=o.replace("# The end of a visit: the last item came","""def up_done(+u: Nat, +v: Nat, +s: Nat, o: Out, +le: T.Le(u, v), h: Done(s, u, o)) -> Done(s, v, o):
  match o:
    case Out{+k, +b, +lo}:
      (a, r1) = h
      (c, r2) = r1
      (+e, r3) = r2
      (x, r4) = r3
      (y, z) = r4
      (a, (c, (e, (x, (y, A.le_trans(len_f(e, b), u, v, z, le))))))

# The end of a visit: the last item came""")
open('v.b','w').write(o)
