N40='\n'.join
o='''
# ---- A smelter's clock ----

# Progress with c more ticks before the one that ends the craft.
def nom(c: Nat) -> U32:
  match c:
'''+''.join(f'    case {i}n:\n      {39-i}\n' for i in range(39))+'''    case k:
      0

# c: at least so many full ticks are left before the one that ends the craft; exactly so many under Nominal timing.
def Clock(t: M.Timing, +c: Nat, +p: U32) -> Data:
  match t:
    case M.Float{}:
      T.Ahead(c, p)
    case M.Nominal{}:
      M.Both(T.Le(c, 39n), {p == nom(c) : U32})

def clock_top(t: M.Timing, +c: Nat, +p: U32, h: Clock(t, c, p)) -> T.Le(c, 39n):
  match t:
    case M.Float{}:
      (a, b) = h
      a
    case M.Nominal{}:
      (a, b) = h
      a

def Nom(t: M.Timing, A: Data) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      A

# A full tick: x is the progress before the check, b says that it is not yet full.
def Turned(+t: M.Timing, +c: Nat, +p: U32, +x: U32, b: Bool) -> Data:
  match b:
    case True{}:
      Sigma<&2, &2, Nat, +k => M.Both(Clock(t, k, M.within(x)), M.Both({M.within(x) == T.pace(t, p) : U32}, M.Both(T.Le(c, 1n+k), M.Both(T.Le(k, c), Nom(t, T.Le(1n+k, c))))))>
    case False{}:
      M.Both(Clock(t, 39n, M.within((x - full_of(t) : U32))), M.Both({M.within((x - full_of(t) : U32)) == T.pace(t, p) : U32}, T.Le(c, 0n)))

def adv(+t: M.Timing, +p: U32) -> U32:
  M.rounded((p + gain_of(t) : U32))

def turned_f(b: Bool, +c: Nat, +p: U32, +h: T.Ahead(c, p), +e: {U32.is_lt(T.stepped(p), M.one()) == b : Bool}) -> Turned(M.Float{}, c, p, T.stepped(p), b):
  match b:
    case True{}:
      (A.pred(c), (T.turn_on(c, p, h, e), (Equal.sym(U32, T.pace(M.Float{}, p), M.within(T.stepped(p)), T.pace_on(p, e)), (pred_up(c), (pred_le(c), Unit{})))))
    case False{}:
      turned_over(c, p, e, T.turn_over(c, p, h, e))

def turned_over(+c: Nat, +p: U32, +e: M.No(U32.is_lt(T.stepped(p), M.one())), h: M.Both({c == 0n : Nat}, T.Ahead(39n, M.within((T.stepped(p) - M.one() : U32))))) -> Turned(M.Float{}, c, p, T.stepped(p), False{}):
  (+z, a) = h
  (a, (Equal.sym(U32, T.pace(M.Float{}, p), M.within((T.stepped(p) - M.one() : U32)), T.pace_over(p, e)), A.le_of_eq(c, 0n, z)))

def pred_up(c: Nat) -> T.Le(c, 1n+A.pred(c)):
  match c:
    case 0n:
      {==}
    case 1n+(+c):
      A.le_refl(c)

def pred_le(c: Nat) -> T.Le(A.pred(c), c):
  match c:
    case 0n:
      {==}
    case 1n+(+c):
      A.le_succ(c)

def turned_n(b: Bool, c: Nat, +h: T.Le(c, 39n), +e: {U32.is_lt(M.rounded((nom(c) + 1 : U32)), 40) == b : Bool}) -> Turned(M.Nominal{}, c, nom(c), M.rounded((nom(c) + 1 : U32)), b):
  match b c:
    case True{} 0n:
      is_clash(Turned(M.Nominal{}, 0n, 39, M.rounded((39 + 1 : U32)), True{}), e)
    case False{} 0n:
      (({==}, {==}), ({==}, {==}))
'''
for i in range(1,40):
    o+=f'''    case True{{}} {i}n:
      ({i-1}n, (({{==}}, {{==}}), ({{==}}, ({{==}}, ({{==}}, {{==}})))))
    case False{{}} {i}n:
      is_clash(Turned(M.Nominal{{}}, {i}n, {39-i}, M.rounded(({39-i} + 1 : U32)), False{{}}), Equal.sym(Bool, True{{}}, False{{}}, e))
'''
o+='''    case b 40n+(+c):
      is_clash(Turned(M.Nominal{}, 40n+c, 0, M.rounded((0 + 1 : U32)), b), h)

def turned_ok(t: M.Timing, b: Bool, +c: Nat, +p: U32, +h: Clock(t, c, p), +e: {U32.is_lt(adv(t, p), full_of(t)) == b : Bool}) -> Turned(t, c, p, adv(t, p), b):
  match t:
    case M.Float{}:
      turned_f(b, c, p, h, e)
    case M.Nominal{}:
      (+a, +q) = h
      turned_at(b, c, p, a, q, e)

def turned_at(+b: Bool, +c: Nat, +p: U32, +a: T.Le(c, 39n), +q: {p == nom(c) : U32}, +e: {U32.is_lt(adv(M.Nominal{}, p), 40) == b : Bool}) -> Turned(M.Nominal{}, c, p, adv(M.Nominal{}, p), b):
  %Equal.sym(U32, p, nom(c), q) : Turned(M.Nominal{}, c, _, M.rounded((_ + 1 : U32)), b)
  turned_n(b, c, a, (%q : {U32.is_lt(M.rounded((_ + 1 : U32)), 40) == b : Bool}
    e))

# Under Nominal timing a smelter that waits doesn't pass for one that works.
def still_at(c: Nat, +h: T.Le(c, 39n)) -> M.No(U32.is_eq(nom(c), T.pace(M.Nominal{}, nom(c)))):
  match c:
'''+''.join(f'    case {i}n:\n      {{==}}\n' for i in range(40))+'''    case 40n+(+c):
      is_clash(M.No(U32.is_eq(0, T.pace(M.Nominal{}, 0))), h)

def still_ok(+c: Nat, +p: U32, h: Clock(M.Nominal{}, c, p)) -> M.No(U32.is_eq(p, T.pace(M.Nominal{}, p))):
  (a, +q) = h
  %Equal.sym(U32, p, nom(c), q) : M.No(U32.is_eq(_, T.pace(M.Nominal{}, _)))
  still_at(c, a)

# ---- The outlet belt's entrance ----

# If one entrance is open the one from behind is.
def Implies(a: Bool, b: Bool) -> Data:
  match a:
    case True{}:
      M.Yes(b)
    case False{}:
      Unit

def implies(a: Bool, +b: Bool, +lo: U32, b1: Pos, +e: {U32.is_lt(M.side_gap(), lo) == a : Bool}, +f: {U32.is_le(M.gap(), lo) == b : Bool}) -> Implies(can(a, b1), can(b, b1)):
  match a:
    case True{}:
      +y = {Equal.trans(Bool, b, U32.is_le(M.gap(), lo), True{}, Equal.sym(Bool, U32.is_le(M.gap(), lo), b, f), T.below_trans(M.gap(), M.side_gap(), lo, {==}, T.lt_le(M.side_gap(), lo, e))) : M.Yes(b)}
      %Equal.sym(Bool, b, True{}, y) : Implies(can(True{}, b1), can(_, b1))
      implies_self(can(True{}, b1))
    case False{}:
      Unit{}

def implies_self(a: Bool) -> Implies(a, a):
  match a:
    case True{}:
      {==}
    case False{}:
      Unit{}

def Chosen(back: Bool, x: Maybe<&2, Hit>) -> Data:
  match x:
    case None{}:
      M.No(back)
    case Some{Hit{k, +y}}:
      M.Both(M.Yes(back), T.Below(y, M.one()))

def picked(+one: Bool, l0: Bool, l1: Bool, back: Bool, side: Bool, +j: Nat, +k: Nat, +y: U32, +ty: T.Below(y, M.one()), +i: Implies(side, back)) ->
    M.Both(Chosen(back, pick2(~Hit, l0, l1, back, side, Hit{j, 0}, Hit{k, y})), Chosen(back, pick2(~Hit, l0, l1, side, back, Hit{j, y}, Hit{k, 0}))):
  match l0 l1 back side:
'''
for l0 in 'TF':
  for l1 in 'TF':
    for b in 'TF':
      for s in 'TF':
        w={'T':'True{}','F':'False{}'}; l=l0=='T'; m=l1=='T'
        def res(first,second,a,c):
            # returns 'z' or 'y' or None
            for flag,ok,v in ((l,first,a),(m,second,c),(not l,first,a),(not m,second,c)):
                if flag and ok: return v
            return None
        B=b=='T'; S=s=='T'
        o+=f'    case {w[l0]} {w[l1]} {w[b]} {w[s]}:\n'
        if S and not B: o+=f'      is_clash(M.Both(Chosen(False{{}}, pick2(~Hit, {w[l0]}, {w[l1]}, False{{}}, True{{}}, Hit{{j, 0}}, Hit{{k, y}})), Chosen(False{{}}, pick2(~Hit, {w[l0]}, {w[l1]}, True{{}}, False{{}}, Hit{{j, y}}, Hit{{k, 0}}))), i)\n'; continue
        t=lambda r: '{==}' if r is None else '({==}, %s)'%('ty' if r=='y' else '{==}')
        o+=f'      ({t(res(B,S,"z","y"))}, {t(res(S,B,"y","z"))})\n'
o+='''
def middle_ok() -> T.Below(M.middle(), M.one()):
  {==}

def zero_ok() -> T.Below(0, M.one()):
  {==}

def chosen_ok(two: Bool, e: Bool, +turn: Nat, +back: Bool, +side: Bool, +i: Implies(side, back)) -> Chosen(back, choose(two, e, turn, back, side)):
  match two e:
    case False{} False{}:
      M.fst(Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, side, Hit{1n, 0}, Hit{2n, M.middle()})), Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), side, back, Hit{1n, M.middle()}, Hit{2n, 0})),
        picked(True{}, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, side, 1n, 2n, M.middle(), middle_ok(), i))
    case False{} True{}:
      M.snd(Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, side, Hit{1n, 0}, Hit{2n, M.middle()})), Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), side, back, Hit{1n, M.middle()}, Hit{2n, 0})),
        picked(True{}, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, side, 1n, 2n, M.middle(), middle_ok(), i))
    case True{} False{}:
      M.fst(Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, False{}, Hit{1n, 0}, Hit{2n, 0})), Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, back, Hit{1n, 0}, Hit{2n, 0})),
        picked(True{}, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, False{}, 1n, 2n, 0, zero_ok(), Unit{}))
    case True{} True{}:
      M.snd(Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, False{}, Hit{1n, 0}, Hit{2n, 0})), Chosen(back, pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, back, Hit{1n, 0}, Hit{2n, 0})),
        picked(True{}, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, False{}, 1n, 2n, 0, zero_ok(), Unit{}))

# A silicon is put on the outlet belt: at most 29 from the end, or 12 more than the last.
def Newer_o(+t: Nat, +n: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_o(e, b, lo), M.Both(T.Le(29n, len_o(e, b)), M.Both(T.Le(t, len_o(e, b)), M.Both(Either<&2, &2, T.Le(len_o(e, b), 29n), T.Le(len_o(e, b), 12n+t)>, {size(b) == 1n+n : Nat}))))>

def mx_side.if(c: Bool, +a: Nat, +b: Nat) -> Either<&2, &2, T.Le(pk_o(c, b, a), b), T.Le(pk_o(c, b, a), a)>:
  match c:
    case True{}:
      Inl{A.le_refl(b)}
    case False{}:
      Inr{A.le_refl(a)}

def mx_side(+a: Nat, +b: Nat) -> Either<&2, &2, T.Le(mx_o(a, b), b), T.Le(mx_o(a, b), a)>:
  mx_side.if(Nat.is_le(a, b), a, b)

def newer_o(open: Bool, b: Pos, +y: U32, +ty: T.Below(y, M.one()), +e: Nat, +lo: U32, +c: M.Yes(can(open, b)), +h: Belt_o(e, b, lo)) -> Newer_o(len_o(e, b), size(b), pushed(b, y), lo):
  match open b:
    case True{} P0{}:
      (+h1, +hl) = h
      (29n, ((at_any_o(29n, y, ty, {==}), at_up_o(0n, 29n, lo, {==}, hl)), ({==}, ({==}, (Inl{{==}}, {==})))))
    case True{} P1{+p}:
      (+hp, +hl) = h
      +d = {mx_o(e, 17n) : Nat}
      +le = {le_mx_l_o(e, 17n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(12n, 17n, d, le_mx_r_o(e, 17n)) : T.Le(29n, 12n+d)}
      +up = {A.le_trans(e, d, 12n+d, le, A.le_add_l(12n, d)) : T.Le(e, 12n+d)}
      (d, (((at_up_o(e, d, p, le, hp), at_any_o(12n+d, y, ty, l8)), at_up_o(e, 12n+d, lo, up, hl)), (l8, (up, (mx_side(e, 17n), {==})))))
    case True{} P2{+p, +q}:
      (+h1, +hl) = h
      (+hp, +hq) = h1
      +d = {mx_o(e, 5n) : Nat}
      +le = {le_mx_l_o(e, 5n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(24n, 5n, d, le_mx_r_o(e, 5n)) : T.Le(29n, 24n+d)}
      +up = {A.le_trans(e, d, 12n+d, le, A.le_add_l(12n, d)) : T.Le(e, 12n+d)}
      (d, (((at_up_o(e, d, p, le, hp), (at_up_o(12n+e, 12n+d, q, le, hq), at_any_o(24n+d, y, ty, l8))), at_up_o(12n+e, 24n+d, lo, up, hl)), (l8, (up, (mx_side(e, 5n), {==})))))
    case True{} P3{p, q, r}:
      is_clash(Newer_o(len_o(e, P3{p, q, r}), 3n, P3{p, q, r}, lo), c)
    case False{} b:
      is_clash(Newer_o(len_o(e, b), size(b), pushed(b, y), lo), c)

def shut_ok_o(open: Bool, b: Pos, +e: Nat, +lo: U32, +c: M.No(can(open, b)), +op: {U32.is_le(M.gap(), lo) == open : Bool}, +h: Belt_o(e, b, lo)) -> T.Le(18n, len_o(e, b)):
  match open b:
    case True{} P0{}:
      is_clash(T.Le(18n, 0n), Equal.sym(Bool, True{}, False{}, c))
    case True{} P1{p}:
      is_clash(T.Le(18n, e), Equal.sym(Bool, True{}, False{}, c))
    case True{} P2{p, q}:
      is_clash(T.Le(18n, 12n+e), Equal.sym(Bool, True{}, False{}, c))
    case True{} P3{p, q, r}:
      {==}
    case False{} +b:
      (h1, +hl) = h
      shut_o(lo, len_o(e, b), at_in_o(len_o(e, b), lo, hl), op, at_pos_o(len_o(e, b), lo, hl))

# tt: the last item is at most so many visits from the end. It counts down by itself, also when the belt is empty.
def Far_o(+tt: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_o(e, b, lo), T.Le(len_o(e, b), tt))>

def Newest_o(+t: Nat, +n: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +u => M.Both(Far_o(u, b, lo), M.Both(T.Le(29n, u), M.Both(T.Le(t, u), M.Both(Either<&2, &2, T.Le(u, 29n), T.Le(u, 12n+t)>, {size(b) == 1n+n : Nat}))))>

def top_side.if(c: Bool, +t: Nat, +n: Nat, +n1: Nat, +e: Nat, +b: Pos, +lo: U32, +q: {Nat.is_le(29n, 12n+t) == c : Bool}, +le: T.Le(n1, t), +hb: Belt_o(e, b, lo), +up: Either<&2, &2, T.Le(len_o(e, b), 29n), T.Le(len_o(e, b), 12n+n1)>, +sz: {size(b) == 1n+n : Nat}) -> Newest_o(t, n, b, lo):
  match c up:
    case True{} Inl{+a}:
      (12n+t, ((e, (hb, A.le_trans(len_o(e, b), 29n, 12n+t, a, q))), (q, (A.le_add_l(12n, t), (Inr{A.le_refl(t)}, sz)))))
    case True{} Inr{+a}:
      (12n+t, ((e, (hb, A.le_trans(len_o(e, b), 12n+n1, 12n+t, a, le))), (q, (A.le_add_l(12n, t), (Inr{A.le_refl(t)}, sz)))))
    case False{} Inl{+a}:
      (29n, ((e, (hb, a)), ({==}, (@lin{S <= 29 ;; S: t ;; 1 + (12 + S) <= 29 := A.succ_le_of_lt(12n+t, 29n, A.lt_of_le_false(29n, 12n+t, q))}@, (Inl{{==}}, sz)))))
    case False{} Inr{+a}:
      (29n, ((e, (hb, @lin{L <= 29 ;; L: len_o(e, b) ;; N: n1 ;; S: t ;; L <= 12 + N := a ;; N <= S := le ;; 1 + (12 + S) <= 29 := A.succ_le_of_lt(12n+t, 29n, A.lt_of_le_false(29n, 12n+t, q))}@)),
        ({==}, (@lin{S <= 29 ;; S: t ;; 1 + (12 + S) <= 29 := A.succ_le_of_lt(12n+t, 29n, A.lt_of_le_false(29n, 12n+t, q))}@, (Inl{{==}}, sz)))))

def newest_in(+t: Nat, +n: Nat, +n1: Nat, +b: Pos, +lo: U32, +le: T.Le(n1, t), +h: Newer_o(n1, n, b, lo)) -> Newest_o(t, n, b, lo):
  (+e, +h1) = h
  (+hb, +h2) = h1
  (a, +h3) = h2
  (b1, +h4) = h3
  (+up, +sz) = h4
  top_side.if(Nat.is_le(29n, 12n+t), t, n, n1, e, b, lo, {==}, le, hb, up, sz)

def newest_o(+open: Bool, +b: Pos, +y: U32, +ty: T.Below(y, M.one()), +t: Nat, +lo: U32, +c: M.Yes(can(open, b)), +h: Far_o(t, b, lo)) -> Newest_o(t, size(b), pushed(b, y), lo):
  (+e, +h1) = h
  (+hb, +le) = h1
  newest_in(t, size(b), len_o(e, b), pushed(b, y), lo, le, newer_o(open, b, y, ty, e, lo, c, hb))

def shut_far_o(+open: Bool, +b: Pos, +t: Nat, +lo: U32, +c: M.No(can(open, b)), +op: {U32.is_le(M.gap(), lo) == open : Bool}, +h: Far_o(t, b, lo)) -> T.Le(18n, t):
  (+e, +h1) = h
  (+hb, +le) = h1
  A.le_trans(18n, len_o(e, b), t, shut_ok_o(open, b, e, lo, c, op, hb), le)

# ---- A smelter's update ----
#
# It has a coal, s sand, m silicon and c ticks to go; mm, cc: the other's silicon and
# ticks; v: smelters updated before it in this tick; d: 1 once the outlet belt had its
# visit; z: ticks since the last one in which the buffers were unloaded; tt: how far the
# last item on the outlet belt is.

# It worked, for w = 1, or stood still.
def Did(+t: M.Timing, +p: U32, +q: U32, +w: Nat) -> Data:
  Either<&2, &2, M.Both({q == T.pace(t, p) : U32}, {w == 1n : Nat}), M.Both({q == p : U32}, {w == 0n : Nat})>

def Why(+warm: Bool, +a: Nat, +s: Nat, +w: Nat) -> Data:
  Either<&2, &2, T.Le(1n, w), Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(a, 0n), T.Le(s, 1n)>>>

def Core(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +p: U32, +c: Nat, +a1: Nat, +s1: Nat, +p1: U32, +c1: Nat, +w: Nat) -> Data:
  M.Both(Clock(t, c1, p1), M.Both(Did(t, p, p1, w), M.Both(M.Both(T.Le(a1, a), T.Le(s1, s)),
    M.Both(M.Both(T.Le(Nat.add(Nat.mul(40n, a), c), Nat.add(Nat.mul(40n, a1), Nat.add(c1, w))), T.Le(Nat.add(Nat.mul(40n, a1), c1), Nat.add(Nat.mul(40n, a), c))),
    M.Both(M.Both(T.Le(Nat.add(Nat.mul(20n, s), c), Nat.add(Nat.mul(20n, s1), Nat.add(c1, w))), T.Le(Nat.add(Nat.mul(20n, s1), c1), Nat.add(Nat.mul(20n, s), c))),
      Why(warm, a1, s1, w))))))

# What a push did to the update order: nothing, or a sleeping belt woke.
def Woken(+b: Pos, +no: Nat, +todo: +List<Nat>, +b1: Pos, +no1: Nat, +todo1: +List<Nat>) -> Data:
  Either<&2, &2, M.Both({b1 == b : Pos}, M.Both({no1 == no : Nat}, {todo1 == todo : +List<Nat>})), M.Both({no1 == 0n : Nat}, {todo1 == M.wake(Nat.is_eq(no, 60n), 3n, todo) : +List<Nat>})>

def Wait(+m: Nat, +least: Nat, +tt: Nat, +d: Nat, +z: Nat) -> Data:
  Either<&2, &2, T.Le(m, 0n), T.Le(least, Nat.add(tt, Nat.add(d, z)))>

def Room(+mm: Nat, +m: Nat, +tt: Nat, +d: Nat, +c: Nat, +cc: Nat, +v: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(34n, Nat.add(mm, m)), Nat.add(Nat.mul(2n, tt), Nat.mul(2n, d))), Nat.add(58n, Nat.add(c, Nat.add(cc, v))))

# least, z1: what a silicon in the buffer says of the outlet belt.
def Smelted(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +least: Nat, +z1: Nat, +tt: Nat,
  +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, o: Ov) -> Data:
  match o:
    case Ov{+a1, +s1, +m1, +p1, tn, +b1, +no1, +todo1}:
      Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +e1 => Sigma<&2, &2, Nat, +w => M.Both(Core(t, warm, a, s, p, c, a1, s1, p1, c1, w), M.Both(Far_o(e1, b1, lo), M.Both(Room(mm, m1, e1, d, c1, cc, 1n+v),
        M.Both(Wait(m1, least, e1, d, z1), M.Both(T.Le(tt, e1), M.Both(Woken(b, no, todo, b1, no1, todo1),
          Nom(t, T.Le(Nat.add(w, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), c1)), Nat.add(Nat.mul(40n, Nat.add(m1, size(b1))), c)))))))))>>>

# The craft is done and its silicon goes out or into the buffer.
def crafted_ok(x: Maybe<&2, Hit>, +t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +p1: U32, +tn: Nat, +core: Core(t, warm, a, s, p, c, a1, s1, p1, 39n, 1n), +c0: T.Le(c, 0n), +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +hb: Far_o(e, b, lo),
  +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(Nat.add(mm, m), 17n, e, d, z), +ch: Chosen(can(U32.is_le(M.gap(), lo), b), x)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 17n, z, e, b, no, todo, lo, mcrafted(x, a1, s1, m, p1, tn, b, no, todo)):
  match x:
    case None{}:
      +far = {shut_far_o(U32.is_le(M.gap(), lo), b, e, lo, ch, {==}, hb) : T.Le(18n, e)}
      (39n, (e, (1n, (core, (hb, (
        @lin{34*(MM + (1 + MI)) + (2*TT + 2*D) <= 58 + (39 + (CC + (1 + V))) ;; MM: mm ;; MI: m ;; TT: e ;; D: d ;; CC: cc ;; V: v ;; C: c ;; 34*(MM + MI) + (2*TT + 2*D) <= 58 + (C + (CC + V)) := room ;; C <= 0 := c0}@,
        (Inr{@lin{17 <= TT + (D + Z) ;; TT: e ;; D: d ;; Z: z ;; 18 <= TT := far}@}, (A.le_refl(e), (Inl{({==}, ({==}, {==}))},
          nom_in(t, T.Le(Nat.add(1n, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), 39n)), Nat.add(Nat.mul(40n, Nat.add(1n+m, size(b))), c)), @lin{1 + (40*(MI + N) + 39) <= 40*((1 + MI) + N) + C ;; MI: m ;; N: size(b) ;; C: c}@))))))))))
    case Some{Hit{k, +y}}:
      (+cn, +ty) = ch
      crafted_in(t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, a1, s1, p1, k, y, core, c0, hd, hz, room, wait, newest_o(U32.is_le(M.gap(), lo), b, y, ty, e, lo, cn, hb))

def nom_in(t: M.Timing, -A: Data, h: A) -> Nom(t, A):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      h

def crafted_room(+m: Nat, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +tt: Nat, +t1: Nat, +c0: T.Le(c, 0n), +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +room: Room(mm, m, tt, d, c, cc, v),
  wait: Wait(Nat.add(mm, m), 17n, tt, d, z), up: Either<&2, &2, T.Le(t1, 29n), T.Le(t1, 12n+tt)>) -> Room(mm, m, t1, d, 39n, cc, 1n+v):
  match wait up:
    case wait Inr{+u}:
      @lin{34*(MM + MI) + (2*TN + 2*D) <= 58 + (39 + (CC + (1 + V))) ;; MM: mm ;; MI: m ;; TT: tt ;; TN: t1 ;; D: d ;; CC: cc ;; V: v ;; C: c ;; 34*(MM + MI) + (2*TT + 2*D) <= 58 + (C + (CC + V)) := room ;; C <= 0 := c0 ;; TN <= 12 + TT := u}@
    case Inl{+w} Inl{+u}:
      @lin{34*(MM + MI) + (2*TN + 2*D) <= 58 + (39 + (CC + (1 + V))) ;; MM: mm ;; MI: m ;; TN: t1 ;; D: d ;; CC: cc ;; V: v ;; MM + MI <= 0 := w ;; TN <= 29 := u ;; D <= 1 := hd}@
    case Inr{+w} Inl{+u}:
      @lin{34*(MM + MI) + (2*TN + 2*D) <= 58 + (39 + (CC + (1 + V))) ;; MM: mm ;; MI: m ;; TT: tt ;; TN: t1 ;; D: d ;; CC: cc ;; V: v ;; C: c ;; Z: z ;; 34*(MM + MI) + (2*TT + 2*D) <= 58 + (C + (CC + V)) := room ;; C <= 0 := c0 ;; TN <= 29 := u ;; D <= 1 := hd ;; Z <= 4 := hz ;; 17 <= TT + (D + Z) := w}@

def crafted_in(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +p1: U32, +k: Nat, +y: U32, +core: Core(t, warm, a, s, p, c, a1, s1, p1, 39n, 1n), +c0: T.Le(c, 0n), +hd: T.Le(d, 1n), +hz: T.Le(z, 4n),
  +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(Nat.add(mm, m), 17n, e, d, z), +nw: Newest_o(e, size(b), pushed(b, y), lo)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 17n, z, e, b, no, todo, lo, Ov{a1, s1, m, p1, k, pushed(b, y), 0n, M.wake(Nat.is_eq(no, 60n), 3n, todo)}):
  (+e1, +n1) = nw
  (+hb, +n2) = n1
  (+far, +n3) = n2
  (+more, +n4) = n3
  (+up, +sz) = n4
  (39n, (e1, (1n, (core, (hb, (crafted_room(m, c, mm, cc, v, d, z, e, e1, c0, hd, hz, room, wait, up),
    (Inr{@lin{17 <= TT + (D + Z) ;; TT: e1 ;; D: d ;; Z: z ;; 29 <= TT := far}@}, (more, (Inr{({==}, {==})},
      nom_in(t, T.Le(Nat.add(1n, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), 39n)), Nat.add(Nat.mul(40n, Nat.add(m, size(pushed(b, y)))), c)),
(%Equal.sym(Nat, size(pushed(b, y)), 1n+size(b), sz) : T.Le(Nat.add(1n, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), 39n)), Nat.add(Nat.mul(40n, Nat.add(m, _)), c))
          @lin{1 + (40*(MI + N) + 39) <= 40*(MI + (1 + N)) + C ;; MI: m ;; N: size(b) ;; C: c}@)))))))))))

# The craft goes on, or nothing happens.
def same_belt(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +p1: U32, +tn: Nat, +c1: Nat, +w: Nat, +core: Core(t, warm, a, s, p, c, a1, s1, p1, c1, w), +hb: Far_o(e, b, lo), +down: T.Le(c, 1n+c1), +exact: Nom(t, T.Le(Nat.add(w, c1), c)),
  +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(m, 17n, e, d, z)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 17n, z, e, b, no, todo, lo, Ov{a1, s1, m, p1, tn, b, no, todo}):
  (c1, (e, (w, (core, (hb, (
    @lin{34*(MM + MI) + (2*TT + 2*D) <= 58 + (C1 + (CC + (1 + V))) ;; MM: mm ;; MI: m ;; TT: e ;; D: d ;; CC: cc ;; V: v ;; C: c ;; C1: c1 ;; 34*(MM + MI) + (2*TT + 2*D) <= 58 + (C + (CC + V)) := room ;; C <= 1 + C1 := down}@,
    (wait, (A.le_refl(e), (Inl{({==}, ({==}, {==}))}, nom_same(t, w, c1, c, Nat.mul(40n, Nat.add(m, size(b))), exact))))))))))

def nom_same(t: M.Timing, +w: Nat, +c1: Nat, +c: Nat, +x: Nat, +h: Nom(t, T.Le(Nat.add(w, c1), c))) -> Nom(t, T.Le(Nat.add(w, Nat.add(x, c1)), Nat.add(x, c))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      @lin{W + (X + C1) <= X + C ;; W: w ;; X: x ;; C1: c1 ;; C: c ;; W + C1 <= C := h}@

def Heated(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +tt: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +o: Ov) -> Data:
  Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 17n, z, tt, b, no, todo, lo, o)

def heat_ok(u: Bool, +t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +q: Turned(t, c, p, adv(t, p), u), +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +hb: Far_o(e, b, lo), +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(Nat.add(mm, m), 17n, e, d, z), +mine: Wait(m, 17n, e, d, z)) ->
    Heated(t, warm, 1n+a, 2n+s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, mheat(u, a, s, m, adv(t, p), full_of(t), tn, two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo)):
  match u:
    case True{}:
      (+k, +q1) = q
      (+cl, +q2) = q1
      (+pc, +q3) = q2
      (+dn, +q4) = q3
      (+up, +ex) = q4
      same_belt(t, warm, 1n+a, 2n+s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, 1n+a, 2n+s, M.within(adv(t, p)), tn, k, 1n,
        (cl, (Inl{(pc, {==})}, ((A.le_refl(a), A.le_refl(s)), (
          (@lin{40*(1 + AA) + C <= 40*(1 + AA) + (K + 1) ;; AA: a ;; C: c ;; K: k ;; C <= 1 + K := dn}@, @lin{40*(1 + AA) + K <= 40*(1 + AA) + C ;; AA: a ;; C: c ;; K: k ;; K <= C := up}@),
          ((@lin{20*(2 + AA) + C <= 20*(2 + AA) + (K + 1) ;; AA: s ;; C: c ;; K: k ;; C <= 1 + K := dn}@, @lin{20*(2 + AA) + K <= 20*(2 + AA) + C ;; AA: s ;; C: c ;; K: k ;; K <= C := up}@),
            Inl{{==}}))))), hb, dn, ex, room, mine)
    case False{}:
      (+cl, +q1) = q
      (+pc, +c0) = q1
      crafted_ok(offered(two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, b), t, warm, 1n+a, 2n+s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, a, s, M.within((adv(t, p) - full_of(t) : U32)), tn,
        (cl, (Inl{(pc, {==})}, ((A.le_succ(a), A.le_trans(s, 1n+s, 2n+s, A.le_succ(s), A.le_succ(s))), (
          (@lin{40*(1 + AA) + C <= 40*AA + (39 + 1) ;; AA: a ;; C: c ;; C <= 0 := c0}@, @lin{40*AA + 39 <= 40*(1 + AA) + C ;; AA: a ;; C: c}@),
          ((@lin{20*(2 + AA) + C <= 20*AA + (39 + 1) ;; AA: s ;; C: c ;; C <= 0 := c0}@, @lin{20*AA + 39 <= 20*(2 + AA) + C ;; AA: s ;; C: c}@),
            Inl{{==}}))))), c0, hd, hz, hb, room, wait,
        chosen_ok(two, e1, tn, can(U32.is_le(M.gap(), lo), b), can(U32.is_lt(M.side_gap(), lo), b), implies(U32.is_lt(M.side_gap(), lo), U32.is_le(M.gap(), lo), lo, b, {==}, {==})))

def idle_ok(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat,
  +h: Clock(t, c, p), +hb: Far_o(e, b, lo), +room: Room(mm, m, e, d, c, cc, v), +mine: Wait(m, 17n, e, d, z), +why: Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(a, 0n), T.Le(s, 1n)>>) ->
    Heated(t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, Ov{a, s, m, p, tn, b, no, todo}):
  same_belt(t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, a, s, p, tn, c, 0n,
    (h, (Inr{({==}, {==})}, ((A.le_refl(a), A.le_refl(s)), (
      (@lin{40*AA + C <= 40*AA + (C + 0) ;; AA: a ;; C: c}@, A.le_refl(Nat.add(Nat.mul(40n, a), c))),
      ((@lin{20*AA + C <= 20*AA + (C + 0) ;; AA: s ;; C: c}@, A.le_refl(Nat.add(Nat.mul(20n, s), c))), Inr{why}))))), hb, A.le_succ(c), nom_in(t, T.Le(Nat.add(0n, c), c), A.le_refl(c)), room, mine)

def not_ready(warm: Bool, +m: Nat, +h: M.Yes(Nat.is_lt(m, 10n)), +e: M.No(warm && Nat.is_lt(m, 10n))) -> M.No(warm):
  match warm:
    case True{}:
      is_clash(M.No(True{}), Equal.trans(Bool, False{}, Nat.is_lt(m, 10n), True{}, Equal.sym(Bool, Nat.is_lt(m, 10n), False{}, e), h))
    case False{}:
      {==}

def cook_ok(r: Bool, a: Nat, s: Nat, +t: M.Timing, +warm: Bool, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +h: Clock(t, c, p), +m10: M.Yes(Nat.is_lt(m, 10n)), +q: {(warm && Nat.is_lt(m, 10n)) == r : Bool}, +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +hb: Far_o(e, b, lo), +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(Nat.add(mm, m), 17n, e, d, z), +mine: Wait(m, 17n, e, d, z)) ->
    Heated(t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, mcook(r, a, s, m, p, tn, gain_of(t), full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo)):
  match r a s:
    case True{} 1n+(+a) 2n+(+s):
      heat_ok(U32.is_lt(adv(t, p), full_of(t)), t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, two, e1, turned_ok(t, U32.is_lt(adv(t, p), full_of(t)), c, p, h, {==}), hd, hz, hb, room, wait, mine)
    case True{} 0n +s:
      idle_ok(t, warm, 0n, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, h, hb, room, mine, Inr{Inl{{==}}})
    case True{} 1n+(+a) 0n:
      idle_ok(t, warm, 1n+a, 0n, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, h, hb, room, mine, Inr{Inr{{==}}})
    case True{} 1n+(+a) 1n:
      idle_ok(t, warm, 1n+a, 1n, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, h, hb, room, mine, Inr{Inr{{==}}})
    case False{} +a +s:
      idle_ok(t, warm, a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, h, hb, room, mine, Inl{not_ready(warm, m, m10, q)})
'''
open('m.b','w').write(o)
