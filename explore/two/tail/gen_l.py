o='''
# ---- An open entrance brings the ghosts of a supply belt up to date ----

def wide_pos() -> pos_f(7n, wide()):
  {==}

def wide_nt() -> M.No(T.tall32(wide())):
  {==}

def gap_wide() -> M.No(U32.is_le(M.gap(), wide_over())):
  {==}

def at_past_f(+d: Nat, +o: U32, +p: U32, +tp: T.Below(p, M.one()), +ho: pos_f(d, o), +h: T.Below(o, p)) -> At_f(d, p):
  (tp, T.below_trans(M.one(), (o + del_f(d) : U32), (p + del_f(d) : U32), ho, T.shift_le(o, p, del_f(d), T.small(p, M.one(), tp, k1_f()), del_tall_f(d), h)))

def Fresh(+t: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_f(e, b, lo), M.Both(T.Le(len_f(e, b), t), T.Le(len_f(e, b), 12n)))>

def fresh1.if(c: Bool, +e: Nat, +p: U32, +lo: U32, +q: {Nat.is_le(e, 8n) == c : Bool}, +h: Belt_f(e, P1{p}, lo), +g: At_f(8n, p), +gl: At_f(8n, lo)) -> Fresh(e, P1{p}, lo):
  match c:
    case True{}:
      (e, (h, (A.le_refl(e), A.le_trans(e, 8n, 12n, q, {==}))))
    case False{}:
      (8n, ((g, (gl, Unit{})), (A.lt_le(8n, e, A.lt_of_le_false(e, 8n, q)), {==})))

def fresh2.if(c: Bool, +e: Nat, +p: U32, +r: U32, +lo: U32, +q: {Nat.is_le(e, 7n) == c : Bool}, +h: Belt_f(e, P2{p, r}, lo), +g: At_f(7n, p), +gr: At_f(12n, r), +gl: At_f(12n, lo), +hs: Sp(p, r)) ->
    Fresh(5n+e, P2{p, r}, lo):
  match c:
    case True{}:
      (e, (h, (A.le_refl(5n+e), q)))
    case False{}:
      (7n, (((g, gr), (gl, hs)), (A.lt_le(7n, e, A.lt_of_le_false(e, 7n, q)), {==})))

def sp_open(+p: U32, +q: U32, +h: T.Below(M.gap(), q), s: Sp(p, q)) -> T.Below(wide(), p):
  match s:
    case Inl{w}:
      w
    case Inr{+w}:
      Empty.absurd(T.Below(wide(), p), M.clash(Equal.trans(Bool, False{}, U32.is_le(M.gap(), wide_over()), True{},
        Equal.sym(Bool, U32.is_le(M.gap(), wide_over()), False{}, gap_wide()), T.below_trans(M.gap(), q, wide_over(), h, w))))

def is_clash(-X: Data, h: {False{} == True{} : Bool}) -> X:
  Empty.absurd(X, M.clash(h))

def fresh_ok(open: Bool, b: Pos, +e: Nat, +lo: U32, +c: M.Yes(can(open, b)), +op: {U32.is_le(M.gap(), lo) == open : Bool}, +h: Belt_f(e, b, lo), +n: Ends(b, lo)) -> Fresh(len_f(e, b), b, lo):
  match open b:
    case True{} P0{}:
      (0n, (h, ({==}, {==})))
    case True{} P1{+p}:
      (+h1, +h2) = h
      +hl = {M.fst(At_f(e, lo), Unit, h2) : At_f(e, lo)}
      +tl = {at_in_f(e, lo, hl) : T.Below(lo, M.one())}
      +l8 = {(tl, opened_f(lo, tl, op)) : At_f(8n, lo)}
      fresh1.if(Nat.is_le(e, 8n), e, p, lo, {==}, h, at_past_f(8n, lo, p, at_in_f(e, p, h1), at_pos_f(8n, lo, l8), n), l8)
    case True{} P2{+p, +q}:
      (+h1, +h2) = h
      (+hp, +hq) = h1
      (+hl, +hs) = h2
      +tl = {at_in_f(5n+e, lo, hl) : T.Below(lo, M.one())}
      +l8 = {(tl, opened_f(lo, tl, op)) : At_f(8n, lo)}
      +tq = {at_in_f(5n+e, q, hq) : T.Below(q, M.one())}
      +wp = {sp_open(p, q, T.below_trans(M.gap(), lo, q, op, n), hs) : T.Below(wide(), p)}
      fresh2.if(Nat.is_le(e, 7n), e, p, q, lo, {==}, (h1, (hl, hs)), at_past_f(7n, wide(), p, at_in_f(e, p, hp), wide_pos(), wp),
        at_up_f(8n, 12n, q, {==}, at_past_f(8n, lo, q, tq, at_pos_f(8n, lo, l8), n)), at_up_f(8n, 12n, lo, {==}, l8), hs)
    case True{} P3{p, q, r}:
      is_clash(Fresh(len_f(e, P3{p, q, r}), P3{p, q, r}, lo), c)
    case False{} b:
      is_clash(Fresh(len_f(e, b), b, lo), c)

# An item is put on the belt: at most 13 from the end, or 5 more than the last.
def Newer(+t: Nat, +b: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +e => M.Both(Belt_f(e, b, lo), M.Both(T.Le(13n, len_f(e, b)), T.Le(len_f(e, b), 5n+mx_f(t, 8n))))>

def newer_ok(open: Bool, b: Pos, +e: Nat, +lo: U32, +c: M.Yes(can(open, b)), +h: Belt_f(e, b, lo)) -> Newer(len_f(e, b), pushed(b, 0), lo):
  match open b:
    case True{} P0{}:
      (+h1, +h2) = h
      +hl = {M.fst(At_f(0n, lo), Unit, h2) : At_f(0n, lo)}
      (13n, ((at_new_f(13n, {==}), (at_up_f(0n, 13n, lo, {==}, hl), Unit{})), ({==}, {==})))
    case True{} P1{+p}:
      (+hp, +h2) = h
      +hl = {M.fst(At_f(e, lo), Unit, h2) : At_f(e, lo)}
      +d = {mx_f(e, 8n) : Nat}
      +le = {le_mx_l_f(e, 8n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(5n, 8n, d, le_mx_r_f(e, 8n)) : T.Le(13n, 5n+d)}
      (d, (((at_up_f(e, d, p, le, hp), at_new_f(5n+d, l8)), (at_up_f(e, 5n+d, lo, A.le_trans(e, d, 5n+d, le, A.le_add_l(5n, d)), hl), Inr{k10_over()})), (l8, A.le_refl(5n+d))))
    case True{} P2{+p, +q}:
      (+h1, +h2) = h
      (+hp, +hq) = h1
      (+hl, +hs) = h2
      +d = {mx_f(e, 3n) : Nat}
      +le = {le_mx_l_f(e, 3n) : T.Le(e, d)}
      +l8 = {A.add_le_add_l(10n, 3n, d, le_mx_r_f(e, 3n)) : T.Le(13n, 10n+d)}
      (d, (((at_up_f(e, d, p, le, hp), (at_up_f(5n+e, 5n+d, q, le, hq), at_new_f(10n+d, l8))),
          (at_up_f(5n+e, 10n+d, lo, A.le_trans(e, d, 5n+d, le, A.le_add_l(5n, d)), hl), (hs, Inr{k10_over()}))), (l8, mx_five(e))))
    case True{} P3{p, q, r}:
      is_clash(Newer(len_f(e, P3{p, q, r}), pushed(P3{p, q, r}, 0), lo), c)
    case False{} b:
      is_clash(Newer(len_f(e, b), pushed(b, 0), lo), c)

def k10_over() -> T.Below(0, wide_over()):
  {==}

def mx_five.if(c: Bool, +e: Nat, +q: {Nat.is_le(e, 3n) == c : Bool}) -> T.Le(10n+pk_f(c, 3n, e), 5n+pk_f(c, 8n, 5n+e)):
  match c:
    case True{}:
      {==}
    case False{}:
      A.le_refl(e)

def mx_five(+e: Nat) -> T.Le(10n+mx_f(e, 3n), 5n+mx_f(5n+e, 8n)):
  mx_five.if(Nat.is_le(e, 3n), e, {==})

# A shut or full belt has its last item at least 8 from the end.
def shut_ok(open: Bool, b: Pos, +e: Nat, +lo: U32, +c: M.No(can(open, b)), +op: {U32.is_le(M.gap(), lo) == open : Bool}, +h: Belt_f(e, b, lo)) -> T.Le(8n, len_f(e, b)):
  match open b:
    case True{} P0{}:
      is_clash(T.Le(8n, 0n), Equal.sym(Bool, True{}, False{}, c))
    case True{} P1{p}:
      is_clash(T.Le(8n, e), Equal.sym(Bool, True{}, False{}, c))
    case True{} P2{p, q}:
      is_clash(T.Le(8n, 5n+e), Equal.sym(Bool, True{}, False{}, c))
    case True{} P3{p, q, r}:
      {==}
    case False{} +b:
      (h1, +h2) = h
      +hl = {M.fst(At_f(len_f(e, b), lo), Space(b), h2) : At_f(len_f(e, b), lo)}
      shut_f(lo, len_f(e, b), at_in_f(len_f(e, b), lo, hl), op, at_pos_f(len_f(e, b), lo, hl))

def mul_up(+m: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(Nat.mul(m, a), Nat.mul(m, b)):
  A.mul_le_mul_l(m, a, b, h)

def swap_mul(+a: Nat, +b: Nat) -> Same(Nat.mul(a, b), Nat.mul(b, a)):
  (A.le_of_eq(Nat.mul(a, b), Nat.mul(b, a), A.mul_comm(a, b)), A.le_of_eq(Nat.mul(b, a), Nat.mul(a, b), A.mul_comm(b, a)))

def split_mul(+m: Nat, +a: Nat, +b: Nat) -> Same(Nat.mul(m, Nat.add(a, b)), Nat.add(Nat.mul(m, a), Nat.mul(m, b))):
  (A.le_of_eq(Nat.mul(m, Nat.add(a, b)), Nat.add(Nat.mul(m, a), Nat.mul(m, b)), A.mul_add(m, a, b)),
    A.le_of_eq(Nat.add(Nat.mul(m, a), Nat.mul(m, b)), Nat.mul(m, Nat.add(a, b)), Equal.sym(Nat, Nat.mul(m, Nat.add(a, b)), Nat.add(Nat.mul(m, a), Nat.mul(m, b)), A.mul_add(m, a, b))))
'''
def line(x,P,CAP,name):
    F=5*P
    return f'''
# ---- The {name} line: what the print holds as {name}, in smelter-ticks ----
#
# m, l: the smelters owe l / m of a tick a tick. t: {name} in both smelters and on
# the belt. c: ticks both crafts still take at least. g: the feed's credit, {P} m
# for an item. w: ticks of work done in this tick. d: 1 once the belt had its visit.

def held_{x}(+t: Nat, +c: Nat) -> Nat:
  Nat.add(Nat.mul({P}n, t), c)

def stock_{x}(+m: Nat, +t: Nat, +c: Nat, +g: Nat) -> Nat:
  Nat.add(Nat.mul(m, held_{x}(t, c)), g)

def K1_{x}(+m: Nat, +l: Nat, +g: Nat, +n: Nat, +d: Nat) -> Data:
  T.Le(Nat.add(g, Nat.mul(l, Nat.add(n, d))), Nat.add(Nat.mul({F}n, m), Nat.mul(8n, l)))

def K2_{x}(+m: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  T.Le(Nat.mul(m, Nat.add({CAP}n, Nat.mul(2n, Nat.add(n, d)))), Nat.add(Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), g))

# The credit doesn't run over before the entrance opens, or there is plenty.
def K_{x}(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  Either<&2, &2, K1_{x}(m, l, g, n, d), K2_{x}(m, h, g, n, w, d)>

# z: what was held when the tick began.
def Kept_{x}(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +g: Nat, +w: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g)), T.Le(Nat.mul(m, {CAP+2}n), Nat.add(Nat.mul(m, Nat.add(h, w)), g))>

def K_more_{x}(+m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, +n: Nat, +w: Nat, +w1: Nat, +d: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: K_{x}(m, l, h, g, n, w, d)) -> K_{x}(m, l, h1, g, n, w1, d):
  match k:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+a}}:
      Inr{{@lin{{x1 <= y1 + gg ;; x1: Nat.mul(m, Nat.add({CAP}n, Nat.mul(2n, Nat.add(n, d)))) ;; y1: Nat.mul(m, Nat.add(h1, Nat.add(w1, 14n))) ;; y0: Nat.mul(m, Nat.add(h, Nat.add(w, 14n))) ;; gg: g ;;
        x1 <= y0 + gg := a ;; y0 <= y1 := mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w1, 14n)),
          @lin{{hh + (ww + 14) <= h2 + (w2 + 14) ;; hh: h ;; ww: w ;; h2: h1 ;; w2: w1 ;; hh + ww <= h2 + w2 := le}}@)}}@}}

def Kept_more_{x}(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +h1: Nat, +g: Nat, +w: Nat, +w1: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: Kept_{x}(m, l, z, h, g, w)) -> Kept_{x}(m, l, z, h1, g, w1):
  match k:
    case Inl{{+a}}:
      Inl{{A.le_trans(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
        A.add_le_add_r(Nat.mul(m, Nat.add(h, w)), Nat.mul(m, Nat.add(h1, w1)), g, mul_up(m, Nat.add(h, w), Nat.add(h1, w1), le)))}}
    case Inr{{+a}}:
      Inr{{A.le_trans(Nat.mul(m, {CAP+2}n), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
        A.add_le_add_r(Nat.mul(m, Nat.add(h, w)), Nat.mul(m, Nat.add(h1, w1)), g, mul_up(m, Nat.add(h, w), Nat.add(h1, w1), le)))}}

# The belt's visit brought the last item nearer.
def K_near_{x}(+m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, n: Nat, +n1: Nat, +w: Nat, +le: T.Le(h, h1), +up: T.Le(n1, A.pred(n)), +top: T.Le(g, Nat.mul({F}n, m)), k: K_{x}(m, l, h, g, n, w, 0n)) -> K_{x}(m, l, h1, g, n1, w, 1n):
  match n:
    case 0n:
      Inl{{@lin{{gg + x1 <= {F}*mm + 8*ll ;; gg: g ;; x1: Nat.mul(l, Nat.add(n1, 1n)) ;; mm: m ;; ll: l ;; y1: Nat.mul(l, 1n) ;; y2: Nat.mul(1n, l) ;;
        gg <= {F}*mm := top ;; x1 <= y1 := mul_up(l, Nat.add(n1, 1n), 1n, @lin{{N + 1 <= 1 ;; N: n1 ;; N <= 0 := up}}@) ;; y1 <= y2 := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n)) ;; y2 <= ll := one_mul(l)}}@}}
    case 1n+(+n):
      match k:
        case Inl{{+a}}:
          Inl{{@lin{{gg + x1 <= {F}*mm + 8*ll ;; gg: g ;; x1: Nat.mul(l, Nat.add(n1, 1n)) ;; x0: Nat.mul(l, Nat.add(1n+n, 0n)) ;; mm: m ;; ll: l ;;
            gg + x0 <= {F}*mm + 8*ll := a ;; x1 <= x0 := mul_up(l, Nat.add(n1, 1n), Nat.add(1n+n, 0n), near_one(n1, n, up))}}@}}
        case Inr{{+a}}:
          Inr{{@lin{{x1 <= y1 + gg ;; gg: g ;; x1: Nat.mul(m, Nat.add({CAP}n, Nat.mul(2n, Nat.add(n1, 1n)))) ;; x0: Nat.mul(m, Nat.add({CAP}n, Nat.mul(2n, Nat.add(1n+n, 0n)))) ;;
            y1: Nat.mul(m, Nat.add(h1, Nat.add(w, 14n))) ;; y0: Nat.mul(m, Nat.add(h, Nat.add(w, 14n))) ;; x0 <= y0 + gg := a ;;
            y0 <= y1 := mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w, 14n)), A.add_le_add_r(h, h1, Nat.add(w, 14n), le)) ;;
            x1 <= x0 := mul_up(m, Nat.add({CAP}n, Nat.mul(2n, Nat.add(n1, 1n))), Nat.add({CAP}n, Nat.mul(2n, Nat.add(1n+n, 0n))),
              @lin{{{CAP} + 2*(N + 1) <= {CAP} + 2*(1 + (O + 0)) ;; N: n1 ;; O: n ;; N + 1 <= 1 + (O + 0) := near_one(n1, n, up)}}@)}}@}}

# The belt waits because both smelters are full.
def K_jam_{x}.if(b: Bool, +m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +full: T.Le({20*P}n, h), +n10: T.Le(n, 10n),
  +e: {{Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul({F}n, m), Nat.mul(8n, l))) == b : Bool}}) -> K_{x}(m, l, h, g, n, w, 1n):
  match b:
    case True{{}}:
      Inl{{e}}
    case False{{}}:
      Inr{{@lin{{x1 <= y1 + gg ;; gg: g ;; mm: m ;; ll: l ;; x1: Nat.mul(m, Nat.add({CAP}n, Nat.mul(2n, Nat.add(n, 1n)))) ;; y1: Nat.mul(m, Nat.add(h, Nat.add(w, 14n))) ;;
        xk: Nat.mul(m, {CAP+22}n) ;; yk: Nat.mul(m, {20*P+14}n) ;; z1: Nat.mul(l, Nat.add(n, 1n)) ;; zk: Nat.mul(l, 11n) ;;
        1 + ({F}*mm + 8*ll) <= gg + z1 := A.succ_le_of_lt(Nat.add(Nat.mul({F}n, m), Nat.mul(8n, l)), Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), A.lt_of_le_false(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul({F}n, m), Nat.mul(8n, l)), e)) ;;
        z1 <= zk := mul_up(l, Nat.add(n, 1n), 11n, @lin{{N + 1 <= 11 ;; N: n ;; N <= 10 := n10}}@) ;; zk <= 11*ll := same_l(Nat.mul(l, 11n), Nat.mul(11n, l), swap_mul(l, 11n)) ;;
        ll <= 2*mm := hl ;; x1 <= xk := mul_up(m, Nat.add({CAP}n, Nat.mul(2n, Nat.add(n, 1n))), {CAP+22}n, @lin{{{CAP} + 2*(N + 1) <= {CAP+22} ;; N: n ;; N <= 10 := n10}}@) ;;
        xk <= {CAP+22}*mm := same_l(Nat.mul(m, {CAP+22}n), Nat.mul({CAP+22}n, m), swap_mul(m, {CAP+22}n)) ;;
        {20*P+14}*mm <= yk := same_r(Nat.mul(m, {20*P+14}n), Nat.mul({20*P+14}n, m), swap_mul(m, {20*P+14}n)) ;;
        yk <= y1 := mul_up(m, {20*P+14}n, Nat.add(h, Nat.add(w, 14n)), @lin{{{20*P+14} <= hh + (ww + 14) ;; hh: h ;; ww: w ;; {20*P} <= hh := full}}@)}}@}}

def K_jam_{x}(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +full: T.Le({20*P}n, h), +n10: T.Le(n, 10n)) -> K_{x}(m, l, h, g, n, w, 1n):
  K_jam_{x}.if(Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul({F}n, m), Nat.mul(8n, l))), m, l, h, g, n, w, hl, full, n10, {{==}})
'''
o+='''
def near_one(+a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(Nat.add(a, 1n), Nat.add(1n+b, 0n)):
  @lin{N + 1 <= 1 + (O + 0) ;; N: a ;; O: b ;; N <= O := h}@

def one_mul(+l: Nat) -> T.Le(Nat.mul(1n, l), l):
  @lin{1*L <= L ;; L: l}@
'''
o+=line('c',40,799,'coal')+line('s',20,459,'sand')
open('l.b','w').write(o)
