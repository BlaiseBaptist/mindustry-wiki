#!/usr/bin/env python3
"""Writes model/KilnPairLine.bend: a supply line of the 2x6 with two kilns, for lead and sand alike. The proof is that of
model/TwoRuns.bend for coal and sand; an early craft counts as two ticks of work, so a tick has up to four."""
from parts import write
def holds(x,P,CAP,name,N=2,W=4,UP=4,FULL=20):
    """N: l is at most N m. W: ticks of work in a tick at most. UP: what a tick can add to the debt. FULL: items of full kilns."""
    F=5*P
    return f'''
# ---- The {name} line: what the print holds as {name}, in kiln-ticks ----
#
# m, l: the kilns owe l / m of a tick a tick. t: {name} in both kilns and on
# the belt. c: ticks both crafts still take at least. g: the feed's credit, {P} m
# for an item. w: ticks of work done in this tick. d: 1 once the belt had its visit.

def held_{x}(+t: Nat, +c: Nat) -> Nat:
  Nat.add(Nat.mul({P}n, t), c)

def stock_{x}(+m: Nat, +t: Nat, +c: Nat, +g: Nat) -> Nat:
  Nat.add(Nat.mul(m, held_{x}(t, c)), g)

def K1_{x}(+m: Nat, +l: Nat, +g: Nat, +n: Nat, +d: Nat) -> Data:
  T.Le(Nat.add(g, Nat.mul(l, Nat.add(n, d))), Nat.add(Nat.mul({F}n, m), Nat.mul(8n, l)))

def K2_{x}(+m: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  T.Le(Nat.mul(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, d)))), Nat.add(Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), g))

# The credit doesn't run over before the entrance opens, or there is plenty.
def K_{x}(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  Either<&2, &2, K1_{x}(m, l, g, n, d), K2_{x}(m, h, g, n, w, d)>

# z: what was held when the tick began.
def Kept_{x}(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +g: Nat, +w: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g)), T.Le(Nat.mul(m, {CAP+UP}n), Nat.add(Nat.mul(m, Nat.add(h, w)), g))>

def K_more_{x}(+m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, +n: Nat, +w: Nat, +w1: Nat, +d: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: K_{x}(m, l, h, g, n, w, d)) -> K_{x}(m, l, h1, g, n, w1, d):
  match k:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+a}}:
      Inr{{@lin{{x1 <= y1 + gg ;; x1: Nat.mul(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, d)))) ;; y1: Nat.mul(m, Nat.add(h1, Nat.add(w1, 14n))) ;; y0: Nat.mul(m, Nat.add(h, Nat.add(w, 14n))) ;; gg: g ;;
        x1 <= y0 + gg := a ;; y0 <= y1 := mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w1, 14n)),
          @lin{{hh + (ww + 14) <= h2 + (w2 + 14) ;; hh: h ;; ww: w ;; h2: h1 ;; w2: w1 ;; hh + ww <= h2 + w2 := le}}@)}}@}}

def Kept_more_{x}(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +h1: Nat, +g: Nat, +w: Nat, +w1: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: Kept_{x}(m, l, z, h, g, w)) -> Kept_{x}(m, l, z, h1, g, w1):
  match k:
    case Inl{{+a}}:
      Inl{{A.le_trans(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
        A.add_le_add_r(Nat.mul(m, Nat.add(h, w)), Nat.mul(m, Nat.add(h1, w1)), g, mul_up(m, Nat.add(h, w), Nat.add(h1, w1), le)))}}
    case Inr{{+a}}:
      Inr{{A.le_trans(Nat.mul(m, {CAP+UP}n), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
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
          Inr{{@lin{{x1 <= y1 + gg ;; gg: g ;; x1: Nat.mul(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n1, 1n)))) ;; x0: Nat.mul(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(1n+n, 0n)))) ;;
            y1: Nat.mul(m, Nat.add(h1, Nat.add(w, 14n))) ;; y0: Nat.mul(m, Nat.add(h, Nat.add(w, 14n))) ;; x0 <= y0 + gg := a ;;
            y0 <= y1 := mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w, 14n)), A.add_le_add_r(h, h1, Nat.add(w, 14n), le)) ;;
            x1 <= x0 := mul_up(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n1, 1n))), Nat.add({CAP}n, Nat.mul({W}n, Nat.add(1n+n, 0n))),
              @lin{{{CAP} + {W}*(N + 1) <= {CAP} + {W}*(1 + (O + 0)) ;; N: n1 ;; O: n ;; N + 1 <= 1 + (O + 0) := near_one(n1, n, up)}}@)}}@}}

# The belt waits because both kilns are full.
def K_jam_{x}.if(b: Bool, +m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul({N}n, m)), +full: T.Le({FULL*P}n, h), +n10: T.Le(n, 10n),
  +e: {{Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul({F}n, m), Nat.mul(8n, l))) == b : Bool}}) -> K_{x}(m, l, h, g, n, w, 1n):
  match b:
    case True{{}}:
      Inl{{e}}
    case False{{}}:
      Inr{{@lin{{x1 <= y1 + gg ;; gg: g ;; mm: m ;; ll: l ;; x1: Nat.mul(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 1n)))) ;; y1: Nat.mul(m, Nat.add(h, Nat.add(w, 14n))) ;;
        xk: Nat.mul(m, {CAP+11*W}n) ;; yk: Nat.mul(m, {FULL*P+14}n) ;; z1: Nat.mul(l, Nat.add(n, 1n)) ;; zk: Nat.mul(l, 11n) ;;
        1 + ({F}*mm + 8*ll) <= gg + z1 := A.succ_le_of_lt(Nat.add(Nat.mul({F}n, m), Nat.mul(8n, l)), Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), A.lt_of_le_false(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul({F}n, m), Nat.mul(8n, l)), e)) ;;
        z1 <= zk := mul_up(l, Nat.add(n, 1n), 11n, @lin{{N + 1 <= 11 ;; N: n ;; N <= 10 := n10}}@) ;; zk <= 11*ll := same_l(Nat.mul(l, 11n), Nat.mul(11n, l), swap_mul(l, 11n)) ;;
        ll <= {N}*mm := hl ;; x1 <= xk := mul_up(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 1n))), {CAP+11*W}n, @lin{{{CAP} + {W}*(N + 1) <= {CAP+11*W} ;; N: n ;; N <= 10 := n10}}@) ;;
        xk <= {CAP+11*W}*mm := same_l(Nat.mul(m, {CAP+11*W}n), Nat.mul({CAP+11*W}n, m), swap_mul(m, {CAP+11*W}n)) ;;
        {FULL*P+14}*mm <= yk := same_r(Nat.mul(m, {FULL*P+14}n), Nat.mul({FULL*P+14}n, m), swap_mul(m, {FULL*P+14}n)) ;;
        yk <= y1 := mul_up(m, {FULL*P+14}n, Nat.add(h, Nat.add(w, 14n)), @lin{{{FULL*P+14} <= hh + (ww + 14) ;; hh: h ;; ww: w ;; {FULL*P} <= hh := full}}@)}}@}}

def K_jam_{x}(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul({N}n, m)), +full: T.Le({FULL*P}n, h), +n10: T.Le(n, 10n)) -> K_{x}(m, l, h, g, n, w, 1n):
  K_jam_{x}.if(Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul({F}n, m), Nat.mul(8n, l))), m, l, h, g, n, w, hl, full, n10, {{==}})
'''
def feeds(x,P,CAP,N=2,W=4,UP=4):
    F=5*P
    return f'''
# A push: what holds before one, and after.
def Ripe_{x}(+m: Nat, +l: Nat, +g: Nat, +n: Nat) -> Data:
  Either<&2, &2, T.Le(n, 12n), M.Both(T.Le(13n, n), K1_{x}(m, l, g, n, 0n))>

def Put_{x}(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, f: Fd) -> Data:
  match f:
    case Fd{{+v, count, +b, i, todo}}:
      Sigma<&2, &2, Nat, +g => Sigma<&2, &2, Nat, +e => M.Both(T.Le(Nat.mul(g, den), Nat.mul(Nat.mul({P}n, m), v)), M.Both(Belt_f(e, b, lo), M.Both(T.Le(13n, len_f(e, b)),
        M.Both(T.Le(len_f(e, b), Nat.add(12n, Nat.mul(5n, size(b)))), M.Both(T.Le(Nat.add(g, Nat.mul({P}n, m)), Nat.add(Nat.mul({F}n, m), l)), M.Both(K1_{x}(m, l, g, len_f(e, b), 0n),
          T.Le(z, stock_{x}(m, Nat.add(s, size(b)), c, g))))))))>>

def k1_new_{x}(+m: Nat, +l: Nat, +g: Nat, +h: Nat, +n: Nat, +n1: Nat, +hl: T.Le(l, Nat.mul({N}n, m)), +hg: T.Le(g, Nat.add(Nat.mul({F}n, m), l)), +up: T.Le(n1, 5n+mx_f(n, 8n)), +low: T.Le(n1, 27n),
  r: Ripe_{x}(m, l, g, n), p: Either<&2, &2, T.Le(Nat.add(h, Nat.mul({P}n, m)), g), T.Le(h, 0n)>) -> K1_{x}(m, l, h, n1, 0n):
  match r p:
    case r Inr{{+z}}:
      @lin{{hh + x1 <= {F}*mm + 8*ll ;; hh: h ;; mm: m ;; ll: l ;; x1: Nat.mul(l, Nat.add(n1, 0n)) ;; x2: Nat.mul(l, 27n) ;; hh <= 0 := z ;;
        x1 <= x2 := mul_up(l, Nat.add(n1, 0n), 27n, @lin{{N + 0 <= 27 ;; N: n1 ;; N <= 27 := low}}@) ;; x2 <= 27*ll := same_l(Nat.mul(l, 27n), Nat.mul(27n, l), swap_mul(l, 27n)) ;; ll <= {N}*mm := hl}}@
    case Inl{{+t}} Inl{{+q}}:
      @lin{{hh + x1 <= {F}*mm + 8*ll ;; hh: h ;; gg: g ;; mm: m ;; ll: l ;; x1: Nat.mul(l, Nat.add(n1, 0n)) ;; x2: Nat.mul(l, 17n) ;; hh + {P}*mm <= gg := q ;; gg <= {F}*mm + ll := hg ;;
        x1 <= x2 := mul_up(l, Nat.add(n1, 0n), 17n, @lin{{N + 0 <= 17 ;; N: n1 ;; Q: mx_f(n, 8n) ;; N <= 5 + Q := up ;; Q <= 12 := mx_le(n, 8n, 12n, t, {{==}})}}@) ;;
        x2 <= 17*ll := same_l(Nat.mul(l, 17n), Nat.mul(17n, l), swap_mul(l, 17n)) ;; ll <= {N}*mm := hl}}@
    case Inr{{(+t1, +t2)}} Inl{{+q}}:
      @lin{{hh + x1 <= {F}*mm + 8*ll ;; hh: h ;; gg: g ;; mm: m ;; ll: l ;; x1: Nat.mul(l, Nat.add(n1, 0n)) ;; x2: Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)) ;; x3: Nat.mul(l, Nat.add(n, 0n)) ;; x4: Nat.mul(l, 5n) ;; hh + {P}*mm <= gg := q ;;
        gg + x3 <= {F}*mm + 8*ll := t2 ;;
        x1 <= x2 := mul_up(l, Nat.add(n1, 0n), Nat.add(Nat.add(n, 0n), 5n), @lin{{N + 0 <= (O + 0) + 5 ;; N: n1 ;; O: n ;; Q: mx_f(n, 8n) ;; N <= 5 + Q := up ;; Q <= O := mx_le(n, 8n, n, A.le_refl(n), A.le_trans(8n, 13n, n, {{==}}, t1))}}@) ;;
        x2 <= x3 + x4 := same_l(Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), Nat.add(Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, 5n)), split_mul(l, Nat.add(n, 0n), 5n)) ;;
        x4 <= 5*ll := same_l(Nat.mul(l, 5n), Nat.mul(5n, l), swap_mul(l, 5n)) ;; ll <= {N}*mm := hl}}@

def paid_top_{x}(+m: Nat, +l: Nat, +g: Nat, +h: Nat, +hg: T.Le(g, Nat.add(Nat.mul({F}n, m), l)), p: Either<&2, &2, T.Le(Nat.add(h, Nat.mul({P}n, m)), g), T.Le(h, 0n)>) ->
    T.Le(Nat.add(h, Nat.mul({P}n, m)), Nat.add(Nat.mul({F}n, m), l)):
  match p:
    case Inl{{+q}}:
      A.le_trans(Nat.add(h, Nat.mul({P}n, m)), g, Nat.add(Nat.mul({F}n, m), l), q, hg)
    case Inr{{+z}}:
      @lin{{hh + {P}*mm <= {F}*mm + ll ;; hh: h ;; mm: m ;; ll: l ;; hh <= 0 := z}}@

# An item more on the belt is worth what the credit paid.
def worth_{x}(+m: Nat, +s: Nat, +n: Nat, +c: Nat, +g: Nat, +h: Nat, +z: Nat, +hz: T.Le(z, stock_{x}(m, Nat.add(s, n), c, g)), +hg: T.Le(g, Nat.add(h, Nat.mul({P}n, m)))) -> T.Le(z, stock_{x}(m, Nat.add(s, 1n+n), c, h)):
  @lin{{zz <= x1 + hh ;; zz: z ;; hh: h ;; gg: g ;; mm: m ;; x1: Nat.mul(m, held_{x}(Nat.add(s, 1n+n), c)) ;; x0: Nat.mul(m, held_{x}(Nat.add(s, n), c)) ;; xs: Nat.mul(m, Nat.add(held_{x}(Nat.add(s, n), c), {P}n)) ;; mp: Nat.mul(m, {P}n) ;;
    zz <= x0 + gg := hz ;; gg <= hh + {P}*mm := hg ;; {P}*mm <= mp := same_r(Nat.mul(m, {P}n), Nat.mul({P}n, m), swap_mul(m, {P}n)) ;;
    x0 + mp <= xs := same_r(Nat.mul(m, Nat.add(held_{x}(Nat.add(s, n), c), {P}n)), Nat.add(Nat.mul(m, held_{x}(Nat.add(s, n), c)), Nat.mul(m, {P}n)), split_mul(m, held_{x}(Nat.add(s, n), c), {P}n)) ;;
    xs <= x1 := mul_up(m, Nat.add(held_{x}(Nat.add(s, n), c), {P}n), held_{x}(Nat.add(s, 1n+n), c), @lin{{({P}*(S + N) + C) + {P} <= {P}*(S + (1 + N)) + C ;; S: s ;; N: n ;; C: c}}@)}}@

def put_on_{x}.at(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +v: Nat, +count: Nat, +b: Pos, +todo: +List<Nat>, +g: Nat, +e: Nat, +open: Bool,
  +hl: T.Le(l, Nat.mul({N}n, m)), +can_: M.Yes(can(open, b)), +hd: T.Le(den, v), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul({P}n, m), v)), +hb: Belt_f(e, b, lo),
  +ht: T.Le(len_f(e, b), Nat.add(12n, Nat.mul(5n, size(b)))), +hg: T.Le(g, Nat.add(Nat.mul({F}n, m), l)), +hr: Ripe_{x}(m, l, g, len_f(e, b)), +hz: T.Le(z, stock_{x}(m, Nat.add(s, size(b)), c, g)),
  +pd0: Paid(Nat.mul({P}n, m), g, Nat.sub(v, den), den), +nw0: Newer(len_f(e, b), pushed(b, 0), lo), +sz0: M.Both({{size(pushed(b, 0)) == 1n+size(b) : Nat}}, T.Le(size(b), 2n))) ->
    Put_{x}(m, l, den, s, c, lo, z, Fd{{Nat.sub(v, den), count, pushed(b, 0), 0n, todo}}):
  (+h, pd) = pd0
  (+p1, pe) = pd
  (+p2, +p3) = pe
  (+e1, nw) = nw0
  (+n1, nx) = nw
  (+n2, +n3) = nx
  (+sz, +s2) = sz0
  +t1 = {{@lin{{N1 <= 12 + 5*(1 + S) ;; N1: len_f(e1, pushed(b, 0)) ;; S: size(b) ;; Q: mx_f(len_f(e, b), 8n) ;; N1 <= 5 + Q := n3 ;;
      Q <= 12 + 5*S := mx_le(len_f(e, b), 8n, Nat.add(12n, Nat.mul(5n, size(b))), ht, @lin{{8 <= 12 + 5*S ;; S: size(b)}}@)}}@ : T.Le(len_f(e1, pushed(b, 0)), Nat.add(12n, Nat.mul(5n, 1n+size(b))))}}
  (h, (e1, (p1, (n1, (n2, (
    (%Equal.sym(Nat, size(pushed(b, 0)), 1n+size(b), sz) : T.Le(len_f(e1, pushed(b, 0)), Nat.add(12n, Nat.mul(5n, _)))
      t1),
    (paid_top_{x}(m, l, g, h, hg, p3), (
      k1_new_{x}(m, l, g, h, len_f(e, b), len_f(e1, pushed(b, 0)), hl, hg, n3, @lin{{N1 <= 27 ;; N1: len_f(e1, pushed(b, 0)) ;; S: size(b) ;; N1 <= 12 + 5*(1 + S) := t1 ;; S <= 2 := s2}}@, hr, p3),
      (%Equal.sym(Nat, size(pushed(b, 0)), 1n+size(b), sz) : T.Le(z, stock_{x}(m, Nat.add(s, _), c, h))
        worth_{x}(m, s, size(b), c, g, h, z, hz, p2))))))))))

def put_on_{x}(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +v: Nat, +count: Nat, +b: Pos, +todo: +List<Nat>, +g: Nat, +e: Nat, +open: Bool,
  +hl: T.Le(l, Nat.mul({N}n, m)), +can_: M.Yes(can(open, b)), +hd: T.Le(den, v), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul({P}n, m), v)), +hb: Belt_f(e, b, lo),
  +ht: T.Le(len_f(e, b), Nat.add(12n, Nat.mul(5n, size(b)))), +hg: T.Le(g, Nat.add(Nat.mul({F}n, m), l)), +hr: Ripe_{x}(m, l, g, len_f(e, b)), +hz: T.Le(z, stock_{x}(m, Nat.add(s, size(b)), c, g))) ->
    Put_{x}(m, l, den, s, c, lo, z, Fd{{Nat.sub(v, den), count, pushed(b, 0), 0n, todo}}):
  put_on_{x}.at(m, l, den, s, c, lo, z, v, count, b, todo, g, e, open, hl, can_, hd, hc, hb, ht, hg, hr, hz,
    pay(Nat.mul({P}n, m), g, v, den, hd, hc), newer_ok(open, b, e, lo, can_, hb), size_push(open, b, can_))

def round_{x}(cond: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +k: Nat, +open: Bool, +v: Nat, +count: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>,
  +e: {{(Nat.is_le(den, v) && can(open, b)) == cond : Bool}}, +hl: T.Le(l, Nat.mul({N}n, m)), +h: Put_{x}(m, l, den, s, c, lo, z, Fd{{v, count, b, i, todo}}), +was: Was(cond, Nat.is_le(den, v), can(open, b))) ->
    Put_{x}(m, l, den, s, c, lo, z, mfed(cond, k, v, den, count, b, i, todo)):
  match cond:
    case True{{}}:
      (+g, h1) = h
      (+d, h2) = h1
      (+a1, h3) = h2
      (+a2, h4) = h3
      (+a3, h5) = h4
      (+a4, h6) = h5
      (+a5, h7) = h6
      (+a6, +a7) = h7
      (+hd, +hc) = was
      put_on_{x}(m, l, den, s, c, lo, z, v, 1n+count, b, M.wake(Nat.is_eq(i, 60n), k, todo), g, d, open, hl, hc, hd, a1, a2, a4,
        @lin{{gg <= pm + ll ;; gg: g ;; pm: Nat.mul({F}n, m) ;; ll: l ;; pp: Nat.mul({P}n, m) ;; gg + pp <= pm + ll := a5}}@, Inr{{(a3, a6)}}, a7)
    case False{{}}:
      h

def rounds_{x}(r: Nat, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +k: Nat, +open: Bool, +hl: T.Le(l, Nat.mul({N}n, m)), f: Fd, +h: Put_{x}(m, l, den, s, c, lo, z, f)) ->
    Put_{x}(m, l, den, s, c, lo, z, mfill.go(r, k, open, den, f)):
  match r f:
    case 0n f:
      h
    case 1n+(+p) Fd{{+v, +count, +b, +i, +todo}}:
      rounds_{x}(p, m, l, den, s, c, lo, z, k, open, hl, mfed(Nat.is_le(den, v) && can(open, b), k, v, den, count, b, i, todo),
        round_{x}(Nat.is_le(den, v) && can(open, b), m, l, den, s, c, lo, z, k, open, v, count, b, i, todo, {{==}}, hl, h, was_ok(Nat.is_le(den, v), can(open, b))))

# After the feed: the credit, the belt and the two halves of the invariant.
def Fed_{x}(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, f: Fd) -> Data:
  match f:
    case Fd{{+v, count, +b, i, todo}}:
      Sigma<&2, &2, Nat, +g => Sigma<&2, &2, Nat, +e => M.Both(T.Le(Nat.mul(g, den), Nat.mul(Nat.mul({P}n, m), v)), M.Both(Belt_f(e, b, lo), M.Both(T.Le(g, Nat.mul({F}n, m)),
        M.Both(K_{x}(m, l, held_{x}(Nat.add(s, size(b)), c), g, len_f(e, b), 0n, 0n), Kept_{x}(m, l, z, held_{x}(Nat.add(s, size(b)), c), g, 0n)))))>>

# At most five items of backlog are kept: a credit of five items fits.
def cut_{x}(+m: Nat, +g: Nat, +v: Nat, +den: Nat, +hg: T.Le(g, Nat.mul({F}n, m)), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul({P}n, m), v))) -> T.Le(Nat.mul(g, den), Nat.mul(Nat.mul({P}n, m), Nat.min(v, Nat.mul(5n, den)))):
  +a = {{Nat.mul({P}n, m) : Nat}}
  under_min.of(Nat.mul(g, den), a, v, Nat.mul(5n, den), hc,
    @lin{{gd <= ad ;; gd: Nat.mul(g, den) ;; ad: Nat.mul(a, Nat.mul(5n, den)) ;; bd: Nat.mul(Nat.mul(a, 5n), den) ;;
      gd <= bd := A.mul_le_mul_r(g, Nat.mul(a, 5n), den, @lin{{gg <= a5 ;; gg: g ;; a5: Nat.mul(a, 5n) ;; mm: m ;; gg <= {F}*mm := hg ;; 5*({P}*mm) <= a5 := same_r(Nat.mul(a, 5n), Nat.mul(5n, a), swap_mul(a, 5n))}}@) ;;
      bd <= ad := A.le_of_eq(Nat.mul(Nat.mul(a, 5n), den), Nat.mul(a, Nat.mul(5n, den)), A.mul_assoc(a, 5n, den))}}@,
    min_is(v, Nat.mul(5n, den)))

def plus_0_{x}(+m: Nat, +h: Nat, +g: Nat, +z: Nat, +l: Nat, +e: T.Le(Nat.add(z, l), Nat.add(Nat.mul(m, h), g))) -> Kept_{x}(m, l, z, h, g, 0n):
  Inl{{@lin{{zz + ll <= x1 + gg ;; zz: z ;; ll: l ;; gg: g ;; x1: Nat.mul(m, Nat.add(h, 0n)) ;; x0: Nat.mul(m, h) ;; zz + ll <= x0 + gg := e ;; x0 <= x1 := mul_up(m, h, Nat.add(h, 0n), A.le_add_r(h, 0n))}}@}}

def capped_{x}(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +hl: T.Le(l, Nat.mul({N}n, m)), f: Fd, +h: Put_{x}(m, l, den, s, c, lo, Nat.add(z, l), f)) -> Fed_{x}(m, l, den, s, c, lo, z, mcap(den, f)):
  match f:
    case Fd{{+v, +count, +b, +i, +todo}}:
      (+g, h1) = h
      (+d, h2) = h1
      (+a1, h3) = h2
      (+a2, h4) = h3
      (a3, h5) = h4
      (a4, h6) = h5
      (+a5, h7) = h6
      (+a6, +a7) = h7
      +top = {{@lin{{gg <= {F}*mm ;; gg: g ;; mm: m ;; ll: l ;; gg + {P}*mm <= {F}*mm + ll := a5 ;; ll <= {N}*mm := hl}}@ : T.Le(g, Nat.mul({F}n, m))}}
      (g, (d, (cut_{x}(m, g, v, den, top, a1), (a2, (top, (Inl{{a6}}, plus_0_{x}(m, held_{x}(Nat.add(s, size(b)), c), g, z, l, a7)))))))

# Nothing was put on the belt.
def K_wait_{x}(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +g1: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, {W}n), +up: T.Le(g1, Nat.add(g, l)), +more: T.Le(g, g1), k: K_{x}(m, l, h, g, n, w, 1n)) -> K_{x}(m, l, h, g1, n, 0n, 0n):
  match k:
    case Inl{{+a}}:
      Inl{{@lin{{g2 + x1 <= {F}*mm + 8*ll ;; g2: g1 ;; gg: g ;; mm: m ;; ll: l ;; x1: Nat.mul(l, Nat.add(n, 0n)) ;; x2: Nat.mul(l, Nat.add(n, 1n)) ;; x3: Nat.mul(l, n) ;; l1: Nat.mul(l, 1n) ;;
        gg + x2 <= {F}*mm + 8*ll := a ;; g2 <= gg + ll := up ;; x1 <= x3 := mul_up(l, Nat.add(n, 0n), n, @lin{{N + 0 <= N ;; N: n}}@) ;;
        x3 + l1 <= x2 := same_r(Nat.mul(l, Nat.add(n, 1n)), Nat.add(Nat.mul(l, n), Nat.mul(l, 1n)), split_mul(l, n, 1n)) ;; 1*ll <= l1 := same_r(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}}
    case Inr{{+a}}:
      Inr{{@lin{{x1 <= y1 + g2 ;; g2: g1 ;; gg: g ;; mm: m ;; x1: Nat.mul(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 0n)))) ;; y1: Nat.mul(m, Nat.add(h, Nat.add(0n, 14n))) ;;
        x2: Nat.mul(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 1n)))) ;; y2: Nat.mul(m, Nat.add(h, Nat.add(w, 14n))) ;; xs: Nat.mul(m, Nat.add(Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 0n))), {W}n)) ;; ys: Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), {W}n)) ;; m2: Nat.mul(m, {W}n) ;;
        x2 <= y2 + gg := a ;; gg <= g2 := more ;; xs <= x2 := mul_up(m, Nat.add(Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 0n))), {W}n), Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 1n))), @lin{{({CAP} + {W}*(N + 0)) + {W} <= {CAP} + {W}*(N + 1) ;; N: n}}@) ;;
        y2 <= ys := mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(Nat.add(h, Nat.add(0n, 14n)), {W}n), @lin{{H + (W + 14) <= (H + (0 + 14)) + {W} ;; H: h ;; W: w ;; W <= {W} := hw}}@) ;;
        x1 + m2 <= xs := same_r(Nat.mul(m, Nat.add(Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 0n))), {W}n)), Nat.add(Nat.mul(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 0n)))), Nat.mul(m, {W}n)), split_mul(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 0n))), {W}n)) ;;
        ys <= y1 + m2 := same_l(Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), {W}n)), Nat.add(Nat.mul(m, Nat.add(h, Nat.add(0n, 14n))), Nat.mul(m, {W}n)), split_mul(m, Nat.add(h, Nat.add(0n, 14n)), {W}n))}}@}}

# The credit runs over only when there is plenty.
def Over_{x}(+m: Nat, +l: Nat, +h: Nat, +g: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(g, l), Nat.mul({F}n, m)), T.Le(Nat.mul(m, {CAP+UP}n), Nat.add(Nat.mul(m, h), g))>

def over_{x}(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, {W}n), +far: T.Le(8n, n), k: K_{x}(m, l, h, g, n, w, 1n)) -> Over_{x}(m, l, h, g):
  match k:
    case Inl{{+a}}:
      Inl{{@lin{{gg + ll <= {F}*mm ;; gg: g ;; mm: m ;; ll: l ;; x2: Nat.mul(l, Nat.add(n, 1n)) ;; x9: Nat.mul(l, 9n) ;; gg + x2 <= {F}*mm + 8*ll := a ;;
        x9 <= x2 := mul_up(l, 9n, Nat.add(n, 1n), @lin{{9 <= N + 1 ;; N: n ;; 8 <= N := far}}@) ;; 9*ll <= x9 := same_r(Nat.mul(l, 9n), Nat.mul(9n, l), swap_mul(l, 9n))}}@}}
    case Inr{{+a}}:
      Inr{{@lin{{xk <= xh + gg ;; gg: g ;; xk: Nat.mul(m, {CAP+UP}n) ;; xh: Nat.mul(m, h) ;; x2: Nat.mul(m, Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 1n)))) ;; y2: Nat.mul(m, Nat.add(h, Nat.add(w, 14n))) ;;
        xs: Nat.mul(m, Nat.add({CAP+UP}n, {14+W}n)) ;; ys: Nat.mul(m, Nat.add(h, {14+W}n)) ;; mk: Nat.mul(m, {14+W}n) ;; x2 <= y2 + gg := a ;;
        xs <= x2 := mul_up(m, Nat.add({CAP+UP}n, {14+W}n), Nat.add({CAP}n, Nat.mul({W}n, Nat.add(n, 1n))), @lin{{{CAP+UP} + {14+W} <= {CAP} + {W}*(N + 1) ;; N: n ;; 8 <= N := far}}@) ;;
        y2 <= ys := mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h, {14+W}n), @lin{{H + (W + 14) <= H + {14+W} ;; H: h ;; W: w ;; W <= {W} := hw}}@) ;;
        xk + mk <= xs := same_r(Nat.mul(m, Nat.add({CAP+UP}n, {14+W}n)), Nat.add(Nat.mul(m, {CAP+UP}n), Nat.mul(m, {14+W}n)), split_mul(m, {CAP+UP}n, {14+W}n)) ;;
        ys <= xh + mk := same_l(Nat.mul(m, Nat.add(h, {14+W}n)), Nat.add(Nat.mul(m, h), Nat.mul(m, {14+W}n)), split_mul(m, h, {14+W}n))}}@}}

def spill_{x}.if(b: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +v: Nat, +count: Nat, +b1: Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, {W}n),
  +q: {{Nat.is_le(Nat.add(g, l), Nat.mul({F}n, m)) == b : Bool}}, +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul({P}n, m), v)), +hb: Belt_f(e, b1, lo), +hg: T.Le(g, Nat.mul({F}n, m)),
  +k: K_{x}(m, l, held_{x}(Nat.add(s, size(b1)), c), g, len_f(e, b1), w, 1n), o: Over_{x}(m, l, held_{x}(Nat.add(s, size(b1)), c), g)) ->
    Fed_{x}(m, l, den, s, c, lo, stock_{x}(m, Nat.add(s, size(b1)), c, g), mcap(den, Fd{{v, count, b1, i, todo}})):
  match b o:
    case True{{}} o:
      (Nat.add(g, l), (e, (cut_{x}(m, Nat.add(g, l), v, den, q, hc), (hb, (q, (K_wait_{x}(m, l, held_{x}(Nat.add(s, size(b1)), c), g, Nat.add(g, l), len_f(e, b1), w, hw, A.le_refl(Nat.add(g, l)), A.le_add_r(g, l), k),
        plus_0_{x}(m, held_{x}(Nat.add(s, size(b1)), c), Nat.add(g, l), stock_{x}(m, Nat.add(s, size(b1)), c, g), l,
          @lin{{(xx + gg) + ll <= xx + (gg + ll) ;; xx: Nat.mul(m, held_{x}(Nat.add(s, size(b1)), c)) ;; gg: g ;; ll: l}}@)))))))
    case False{{}} Inl{{+no}}:
      is_clash(Fed_{x}(m, l, den, s, c, lo, stock_{x}(m, Nat.add(s, size(b1)), c, g), mcap(den, Fd{{v, count, b1, i, todo}})),
        Equal.trans(Bool, False{{}}, Nat.is_le(Nat.add(g, l), Nat.mul({F}n, m)), True{{}}, Equal.sym(Bool, Nat.is_le(Nat.add(g, l), Nat.mul({F}n, m)), False{{}}, q), no))
    case False{{}} Inr{{+big}}:
      +top = {{Nat.mul({F}n, m) : Nat}}
      +lt = {{A.lt_le(top, Nat.add(g, l), A.lt_of_le_false(Nat.add(g, l), top, q)) : T.Le(top, Nat.add(g, l))}}
      (top, (e, (cut_{x}(m, top, v, den, A.le_refl(top), A.le_trans(Nat.mul(top, den), Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul({P}n, m), v), A.mul_le_mul_r(top, Nat.add(g, l), den, lt), hc)), (hb, (A.le_refl(top),
        (K_wait_{x}(m, l, held_{x}(Nat.add(s, size(b1)), c), g, top, len_f(e, b1), w, hw, lt, hg, k),
        Inr{{@lin{{xk <= x1 + tt ;; xk: Nat.mul(m, {CAP+UP}n) ;; x1: Nat.mul(m, Nat.add(held_{x}(Nat.add(s, size(b1)), c), 0n)) ;; xh: Nat.mul(m, held_{x}(Nat.add(s, size(b1)), c)) ;; tt: top ;; gg: g ;; xk <= xh + gg := big ;; gg <= tt := hg ;;
          xh <= x1 := mul_up(m, held_{x}(Nat.add(s, size(b1)), c), Nat.add(held_{x}(Nat.add(s, size(b1)), c), 0n), A.le_add_r(held_{x}(Nat.add(s, size(b1)), c), 0n))}}@}}))))))

def why_{x}(+m: Nat, +l: Nat, +den: Nat, +v: Nat, +g: Nat, +h: Nat, +e: Nat, +b: Pos, +lo: U32, +w: Nat, +hw: T.Le(w, {W}n), +hb: Belt_f(e, b, lo), +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul({P}n, m), v)),
  +k: K_{x}(m, l, h, g, len_f(e, b), w, 1n), n: Either<&2, &2, M.No(Nat.is_le(den, v)), M.No(can(U32.is_le(M.gap(), lo), b))>) -> Over_{x}(m, l, h, g):
  match n:
    case Inl{{+a}}:
      Inl{{@lin{{gl <= {F}*mm ;; gl: Nat.add(g, l) ;; mm: m ;; gl <= {P}*mm := low_credit(Nat.mul({P}n, m), Nat.add(g, l), v, den, A.succ_le_of_lt(v, den, A.lt_of_le_false(den, v, a)), hc)}}@}}
    case Inr{{+a}}:
      over_{x}(m, l, h, g, len_f(e, b), w, hw, shut_ok(U32.is_le(M.gap(), lo), b, e, lo, a, {{==}}, hb), k)

def first_{x}(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +v: Nat, +b: Pos, +todo: +List<Nat>, +g: Nat, +open: Bool, +hl: T.Le(l, Nat.mul({N}n, m)), +cn: M.Yes(can(open, b)), +hd: T.Le(den, v),
  +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul({P}n, m), v)), +hg: T.Le(g, Nat.mul({F}n, m)), +t: Nat, +f: Fresh(t, b, lo)) ->
    Put_{x}(m, l, den, s, c, lo, Nat.add(stock_{x}(m, Nat.add(s, size(b)), c, g), l), Fd{{Nat.sub(v, den), 1n, pushed(b, 0), 0n, todo}}):
  (+d, f1) = f
  (+nb, f2) = f1
  (f3, +n12) = f2
  put_on_{x}(m, l, den, s, c, lo, Nat.add(stock_{x}(m, Nat.add(s, size(b)), c, g), l), v, 1n, b, todo, Nat.add(g, l), d, open, hl, cn, hd, hc, nb,
    @lin{{N <= 12 + 5*S ;; N: len_f(d, b) ;; S: size(b) ;; N <= 12 := n12}}@, A.add_le_add_r(g, Nat.mul({F}n, m), l, hg), Inl{{n12}},
    @lin{{(xx + gg) + ll <= xx + (gg + ll) ;; xx: Nat.mul(m, held_{x}(Nat.add(s, size(b)), c)) ;; gg: g ;; ll: l}}@)

def feed_{x}.if(cond: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +v: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, {W}n), +hl: T.Le(l, Nat.mul({N}n, m)),
  +q: {{(Nat.is_le(den, v) && can(U32.is_le(M.gap(), lo), b)) == cond : Bool}}, +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul({P}n, m), v)), +hb: Belt_f(e, b, lo), +he: Ends(b, lo), +hg: T.Le(g, Nat.mul({F}n, m)),
  +kk: K_{x}(m, l, held_{x}(Nat.add(s, size(b)), c), g, len_f(e, b), w, 1n), +was: Was(cond, Nat.is_le(den, v), can(U32.is_le(M.gap(), lo), b)), +fr: Maybe_fresh(can(U32.is_le(M.gap(), lo), b), e, b, lo)) ->
    Fed_{x}(m, l, den, s, c, lo, stock_{x}(m, Nat.add(s, size(b)), c, g), mcap(den, mfill.go(5n, k, U32.is_le(M.gap(), lo), den, mfed(cond, k, v, den, 0n, b, i, todo)))):
  match cond:
    case True{{}}:
      (+hd, +cn) = was
      +z = {{stock_{x}(m, Nat.add(s, size(b)), c, g) : Nat}}
      capped_{x}(m, l, den, s, c, lo, z, hl, mfill.go(5n, k, U32.is_le(M.gap(), lo), den, Fd{{Nat.sub(v, den), 1n, pushed(b, 0), 0n, M.wake(Nat.is_eq(i, 60n), k, todo)}}),
        rounds_{x}(5n, m, l, den, s, c, lo, Nat.add(z, l), k, U32.is_le(M.gap(), lo), hl, Fd{{Nat.sub(v, den), 1n, pushed(b, 0), 0n, M.wake(Nat.is_eq(i, 60n), k, todo)}},
          first_{x}(m, l, den, s, c, lo, v, b, M.wake(Nat.is_eq(i, 60n), k, todo), g, U32.is_le(M.gap(), lo), hl, cn, hd, hc, hg, len_f(e, b), had(can(U32.is_le(M.gap(), lo), b), cn, e, b, lo, fr))))
    case False{{}}:
      %Equal.sym(Fd, mfill.go(5n, k, U32.is_le(M.gap(), lo), den, Fd{{v, 0n, b, i, todo}}), Fd{{v, 0n, b, i, todo}}, idle_go(5n, k, U32.is_le(M.gap(), lo), den, v, 0n, b, i, todo, q)) :
        Fed_{x}(m, l, den, s, c, lo, stock_{x}(m, Nat.add(s, size(b)), c, g), mcap(den, _))
      spill_{x}.if(Nat.is_le(Nat.add(g, l), Nat.mul({F}n, m)), m, l, den, s, c, lo, v, 0n, b, i, todo, g, e, w, hw, {{==}}, hc, hb, hg, kk,
        why_{x}(m, l, den, v, g, held_{x}(Nat.add(s, size(b)), c), e, b, lo, w, hw, hb, hc, kk, and_no(Nat.is_le(den, v), can(U32.is_le(M.gap(), lo), b), q)))

# num / den items a tick come in, worth at least l.
def feed_{x}(+m: Nat, +l: Nat, +num: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +v: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, {W}n), +hl: T.Le(l, Nat.mul({N}n, m)),
  +use: T.Le(Nat.mul(l, den), Nat.mul(Nat.mul({P}n, m), num)), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul({P}n, m), v)), +hb: Belt_f(e, b, lo), +he: Ends(b, lo), +hg: T.Le(g, Nat.mul({F}n, m)),
  +kk: K_{x}(m, l, held_{x}(Nat.add(s, size(b)), c), g, len_f(e, b), w, 1n)) ->
    Fed_{x}(m, l, den, s, c, lo, stock_{x}(m, Nat.add(s, size(b)), c, g), mfill(k, U32.is_le(M.gap(), lo), num, den, v, b, i, todo)):
  +v1 = {{Nat.add(num, v) : Nat}}
  feed_{x}.if(Nat.is_le(den, v1) && can(U32.is_le(M.gap(), lo), b), m, l, den, s, c, lo, k, v1, b, i, todo, g, e, w, hw, hl, {{==}},
    @lin{{x1 <= y1 ;; x1: Nat.mul(Nat.add(g, l), den) ;; y1: Nat.mul(Nat.mul({P}n, m), Nat.add(num, v)) ;; gd: Nat.mul(g, den) ;; ld: Nat.mul(l, den) ;; an: Nat.mul(Nat.mul({P}n, m), num) ;; av: Nat.mul(Nat.mul({P}n, m), v) ;;
      ld <= an := use ;; gd <= av := hc ;; x1 <= gd + ld := same_l(Nat.mul(Nat.add(g, l), den), Nat.add(Nat.mul(g, den), Nat.mul(l, den)), times_add(g, l, den)) ;;
      an + av <= y1 := same_r(Nat.mul(Nat.mul({P}n, m), Nat.add(num, v)), Nat.add(Nat.mul(Nat.mul({P}n, m), num), Nat.mul(Nat.mul({P}n, m), v)), split_mul(Nat.mul({P}n, m), num, v))}}@, hb, he, hg, kk,
    was_ok(Nat.is_le(den, v1), can(U32.is_le(M.gap(), lo), b)), fresh_if(can(U32.is_le(M.gap(), lo), b), e, b, lo, {{==}}, hb, he))
'''
o=holds('k',30,599,'supply')+feeds('k',30,599)
NOTE='''# The supply lines of the 2x6 with two kilns: what the feeds put on the belts for lead
# and sand, and how much is held when a belt is full. A kiln uses an item of each in 30 ticks,
# or in 29 where Float timing ends a craft a tick early: that tick counts as two.
# Written by explore/metaglass/two/line.py.'''
if __name__=='__main__': write('KilnPairLine',NOTE,[('Pair','KilnPair'),('Two','TwoRuns')],o)
