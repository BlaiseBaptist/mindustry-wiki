def tot(k,x): return f'total({k}n, {x})'
out=[]
def P(s): out.append(s)
P('''
# ---- What holds after every update of a tick ----

def Ended(+d: Nat, +b: Pos, +lo: U32) -> Data:
  Either<&2, &2, T.Le(d, 0n), Ends(b, lo)>
''')
for x,Pp,CAP in (('c',40,799),('s',20,459)):
    F=5*Pp
    P(f'''
# All about one supply belt: k and b hold its items, of which none is lost.
def Line_{x}(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat) -> Data:
  M.Both(Fits(k), M.Both(Belt_f(e, b, lo), M.Both(Ended(d, b, lo), M.Both(K_{x}(m, l, held_{x}(Nat.add(stock(k), size(b)), cc), g, len_f(e, b), w, d), Kept_{x}(m, l, zz, held_{x}(Nat.add(stock(k), size(b)), cc), g, w)))))

def line_bake_{x}(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +k1: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +cc1: Nat, +w: Nat, +w1: Nat, +d: Nat, +fit: Fits(k1),
  +le: T.Le(Nat.add(held_{x}(Nat.add(stock(k), size(b)), cc), w), Nat.add(held_{x}(Nat.add(stock(k1), size(b)), cc1), w1)), +h: Line_{x}(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Line_{x}(m, l, zz, g, k1, b, lo, e, cc1, w1, d):
  (f0, +h1) = h
  (+hb, +h2) = h1
  (+he, +h3) = h2
  (+kk, +kp) = h3
  (fit, (hb, (he, (K_more_{x}(m, l, held_{x}(Nat.add(stock(k), size(b)), cc), held_{x}(Nat.add(stock(k1), size(b)), cc1), g, len_f(e, b), w, w1, d, le, kk),
    Kept_more_{x}(m, l, zz, held_{x}(Nat.add(stock(k), size(b)), cc), held_{x}(Nat.add(stock(k1), size(b)), cc1), g, w, w1, le, kp)))))

def Lined_{x}(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +n: Nat, +cc: Nat, +w: Nat, +d: Nat, o: Out) -> Data:
  match o:
    case Out{{+k, +b, +lo}}:
      Sigma<&2, &2, Nat, +e => M.Both(Same(Nat.add(stock(k), size(b)), n), Line_{x}(m, l, zz, g, k, b, lo, e, cc, w, 1n+d))>

def held_up_{x}(+n: Nat, +n1: Nat, +cc: Nat, +le: T.Le(n, n1)) -> T.Le(held_{x}(n, cc), held_{x}(n1, cc)):
  @lin{{{Pp}*N + C <= {Pp}*N1 + C ;; N: n ;; N1: n1 ;; C: cc ;; N <= N1 := le}}@

def line_went_{x}(o: Out, d: Nat, +m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +first: T.Le(d, 0n), +hl: T.Le(l, Nat.mul(2n, m)), +top: T.Le(g, Nat.mul({F}n, m)),
  +went: Went(Nat.add(stock(k), size(b)), len_f(e, b), o), +h: Line_{x}(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Lined_{x}(m, l, zz, g, Nat.add(stock(k), size(b)), cc, w, d, o):
  match o d went:
    case Out{{+k1, +b1, +lo1}} 1n+(+d) went:
      is_clash(Lined_{x}(m, l, zz, g, Nat.add(stock(k), size(b)), cc, w, 1n+d, Out{{k1, b1, lo1}}), first)
    case Out{{+k1, +b1, +lo1}} 0n Inl{{(+fit, (+sm, (+e1, (+hb, (+en, +le)))))}}:
      (f0, +h1) = h
      (hb0, +h2) = h1
      (he0, +h3) = h2
      (+kk, +kp) = h3
      +up = {{held_up_{x}(Nat.add(stock(k), size(b)), Nat.add(stock(k1), size(b1)), cc, same_r(Nat.add(stock(k1), size(b1)), Nat.add(stock(k), size(b)), sm)) : T.Le(held_{x}(Nat.add(stock(k), size(b)), cc), held_{x}(Nat.add(stock(k1), size(b1)), cc))}}
      (e1, (sm, (fit, (hb, (Inr{{en}}, (K_near_{x}(m, l, held_{x}(Nat.add(stock(k), size(b)), cc), held_{x}(Nat.add(stock(k1), size(b1)), cc), g, len_f(e, b), len_f(e1, b1), w, up, le, top, kk),
        Kept_more_{x}(m, l, zz, held_{x}(Nat.add(stock(k), size(b)), cc), held_{x}(Nat.add(stock(k1), size(b1)), cc), g, w, w, A.add_le_add_r(held_{x}(Nat.add(stock(k), size(b)), cc), held_{x}(Nat.add(stock(k1), size(b1)), cc), w, up), kp)))))))
    case Out{{Sk{{+x1, +y1, +f1}}, +b1, +lo1}} 0n Inr{{((+jx, +jy), (+fit, (+sm, (+e1, (+hb, (+en, +le))))))}}:
      (f0, +h1) = h
      (hb0, +h2) = h1
      (he0, +h3) = h2
      (kk, +kp) = h3
      +up = {{held_up_{x}(Nat.add(stock(k), size(b)), Nat.add(Nat.add(x1, y1), size(b1)), cc, same_r(Nat.add(Nat.add(x1, y1), size(b1)), Nat.add(stock(k), size(b)), sm)) : T.Le(held_{x}(Nat.add(stock(k), size(b)), cc), held_{x}(Nat.add(Nat.add(x1, y1), size(b1)), cc))}}
      (e1, (sm, (fit, (hb, (Inr{{en}}, (K_jam_{x}(m, l, held_{x}(Nat.add(Nat.add(x1, y1), size(b1)), cc), g, len_f(e1, b1), w, hl,
          @lin{{{20*Pp} <= {Pp}*((X + Y) + N) + C ;; X: x1 ;; Y: y1 ;; N: size(b1) ;; C: cc ;; 10 <= X := jx ;; 10 <= Y := jy}}@, le),
        Kept_more_{x}(m, l, zz, held_{x}(Nat.add(stock(k), size(b)), cc), held_{x}(Nat.add(Nat.add(x1, y1), size(b1)), cc), g, w, w, A.add_le_add_r(held_{x}(Nat.add(stock(k), size(b)), cc), held_{x}(Nat.add(Nat.add(x1, y1), size(b1)), cc), w, up), kp)))))))

def line_empty_{x}(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +d1: Nat, +one_: T.Le(d1, 1n), +top: T.Le(g, Nat.mul({F}n, m)), +h: Line_{x}(m, l, zz, g, k, P0{{}}, lo, e, cc, w, d)) ->
    Line_{x}(m, l, zz, g, k, P0{{}}, M.one(), 0n, cc, w, d1):
  (+fit, +h1) = h
  (hb0, +h2) = h1
  (he0, +h3) = h2
  (kk, +kp) = h3
  (fit, ((Unit{{}}, (low_one(), Unit{{}})), (Inr{{Unit{{}}}}, (Inl{{@lin{{gg + x1 <= {F}*mm + 8*ll ;; gg: g ;; mm: m ;; ll: l ;; x1: Nat.mul(l, Nat.add(0n, d1)) ;; x2: Nat.mul(l, 1n) ;; gg <= {F}*mm := top ;;
    x1 <= x2 := mul_up(l, Nat.add(0n, d1), 1n, one_) ;; x2 <= 1*ll := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}}, kp))))
''')
P('''
# v: smelters updated so far. w: how many of them worked. If one didn't, coal or
# sand runs short, which it did before the power came on too.
def Lack(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat, +cc: Nat) -> Data:
  M.Both(Either<&2, &2, T.Le(v, w), Either<&2, &2, T.Le(held_c(nc, cc), 598n), T.Le(held_s(ns, cc), 358n)>>, Either<&2, &2, M.Yes(warm), T.Le(held_c(nc, cc), 598n)>)

def lack_go(+warm: Bool, +v: Nat, +v1: Nat, +w: Nat, +w1: Nat, +nc: Nat, +nc1: Nat, +ns: Nat, +ns1: Nat, +cc: Nat, +cc1: Nat, +on: T.Le(Nat.add(v1, w), Nat.add(v, w1)),
  +hc: T.Le(held_c(nc1, cc1), held_c(nc, cc)), +hs: T.Le(held_s(ns1, cc1), held_s(ns, cc)), +h: Lack(warm, v, w, nc, ns, cc)) -> Lack(warm, v1, w1, nc1, ns1, cc1):
  (+a, +b) = h
  (lack_a(v, v1, w, w1, nc, nc1, ns, ns1, cc, cc1, on, hc, hs, a), lack_b(warm, nc, nc1, cc, cc1, hc, b))

def lack_a(+v: Nat, +v1: Nat, +w: Nat, +w1: Nat, +nc: Nat, +nc1: Nat, +ns: Nat, +ns1: Nat, +cc: Nat, +cc1: Nat, +on: T.Le(Nat.add(v1, w), Nat.add(v, w1)),
  +hc: T.Le(held_c(nc1, cc1), held_c(nc, cc)), +hs: T.Le(held_s(ns1, cc1), held_s(ns, cc)), a: Either<&2, &2, T.Le(v, w), Either<&2, &2, T.Le(held_c(nc, cc), 598n), T.Le(held_s(ns, cc), 358n)>>) ->
    Either<&2, &2, T.Le(v1, w1), Either<&2, &2, T.Le(held_c(nc1, cc1), 598n), T.Le(held_s(ns1, cc1), 358n)>>:
  match a:
    case Inl{+a}:
      Inl{@lin{V1 <= W1 ;; V: v ;; V1: v1 ;; W: w ;; W1: w1 ;; V <= W := a ;; V1 + W <= V + W1 := on}@}
    case Inr{Inl{+a}}:
      Inr{Inl{A.le_trans(held_c(nc1, cc1), held_c(nc, cc), 598n, hc, a)}}
    case Inr{Inr{+a}}:
      Inr{Inr{A.le_trans(held_s(ns1, cc1), held_s(ns, cc), 358n, hs, a)}}

def lack_b(+warm: Bool, +nc: Nat, +nc1: Nat, +cc: Nat, +cc1: Nat, +hc: T.Le(held_c(nc1, cc1), held_c(nc, cc)), b: Either<&2, &2, M.Yes(warm), T.Le(held_c(nc, cc), 598n)>) -> Either<&2, &2, M.Yes(warm), T.Le(held_c(nc1, cc1), 598n)>:
  match b:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{A.le_trans(held_c(nc1, cc1), held_c(nc, cc), 598n, hc, a)}

# A smelter's update. a, s: what it has now; x, y: what the other one has.
def lack_bake(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +nc1: Nat, +ns: Nat, +ns1: Nat, +cc: Nat, +cc1: Nat, +wi: Nat, +a: Nat, +s: Nat, +x: Nat, +y: Nat,
  +hx: T.Le(x, 10n), +hy: T.Le(y, 10n), +nc_is: T.Le(nc1, Nat.add(Nat.add(a, x), 3n)), +ns_is: T.Le(ns1, Nat.add(Nat.add(s, y), 3n)), +c78: T.Le(cc1, 78n),
  +hc: T.Le(held_c(nc1, cc1), held_c(nc, cc)), +hs: T.Le(held_s(ns1, cc1), held_s(ns, cc)), why: Why(warm, a, s, wi), +h: Lack(warm, v, w, nc, ns, cc)) -> Lack(warm, 1n+v, Nat.add(wi, w), nc1, ns1, cc1):
  match why:
    case Inl{+k}:
      lack_go(warm, v, 1n+v, w, Nat.add(wi, w), nc, nc1, ns, ns1, cc, cc1, @lin{(1 + V) + W <= V + (I + W) ;; V: v ;; W: w ;; I: wi ;; 1 <= I := k}@, hc, hs, h)
    case Inr{Inl{+k}}:
      (a0, +b) = h
      lack_cold(warm, 1n+v, Nat.add(wi, w), nc, nc1, ns1, cc, cc1, k, hc, b)
    case Inr{Inr{Inl{+k}}}:
      (a0, +b) = h
      (Inr{Inl{@lin{40*N + C <= 598 ;; N: nc1 ;; C: cc1 ;; AA: a ;; X: x ;; N <= (AA + X) + 3 := nc_is ;; AA <= 0 := k ;; X <= 10 := hx ;; C <= 78 := c78}@}}, lack_b(warm, nc, nc1, cc, cc1, hc, b))
    case Inr{Inr{Inr{+k}}}:
      (a0, +b) = h
      (Inr{Inr{@lin{20*N + C <= 358 ;; N: ns1 ;; C: cc1 ;; AA: s ;; X: y ;; N <= (AA + X) + 3 := ns_is ;; AA <= 1 := k ;; X <= 10 := hy ;; C <= 78 := c78}@}}, lack_b(warm, nc, nc1, cc, cc1, hc, b))

def lack_cold(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +nc1: Nat, +ns1: Nat, +cc: Nat, +cc1: Nat, +k: M.No(warm), +hc: T.Le(held_c(nc1, cc1), held_c(nc, cc)), b: Either<&2, &2, M.Yes(warm), T.Le(held_c(nc, cc), 598n)>) -> Lack(warm, v, w, nc1, ns1, cc1):
  match b:
    case Inl{+a}:
      is_clash(Lack(warm, v, w, nc1, ns1, cc1), Equal.trans(Bool, False{}, warm, True{}, Equal.sym(Bool, warm, False{}, k), a))
    case Inr{+a}:
      +r = {A.le_trans(held_c(nc1, cc1), held_c(nc, cc), 598n, hc, a) : T.Le(held_c(nc1, cc1), 598n)}
      (Inr{Inl{r}}, Inr{r})

# A smelter: p0 is its progress when the tick began, w counts 1 if it worked, v 1 if it had its turn.
def Oven(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat) -> Data:
  M.Both(Clock(t, c, p), M.Both(Did(t, p0, p, w), Either<&2, &2, T.Le(1n, v), M.Both({p == p0 : U32}, {w == 0n : Nat})>))

def oven_clock(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +h: Oven(t, p0, p, c, w, v)) -> Clock(t, c, p):
  (a, b) = h
  a

def oven_fresh.of(+p0: U32, +p: U32, +w: Nat, +v: Nat, +first: T.Le(v, 0n), e: Either<&2, &2, T.Le(1n, v), M.Both({p == p0 : U32}, {w == 0n : Nat})>) -> M.Both({p == p0 : U32}, {w == 0n : Nat}):
  match e:
    case Inl{+a}:
      is_clash(M.Both({p == p0 : U32}, {w == 0n : Nat}), A.le_trans(1n, v, 0n, a, first))
    case Inr{b}:
      b

def oven_fresh(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +first: T.Le(v, 0n), +h: Oven(t, p0, p, c, w, v)) -> M.Both({p == p0 : U32}, {w == 0n : Nat}):
  (a, +b) = h
  (d, +e) = b
  oven_fresh.of(p0, p, w, v, first, e)

def oven_bake(+t: M.Timing, +p0: U32, +p: U32, +p1: U32, +c1: Nat, +w1: Nat, +v: Nat, +cl: Clock(t, c1, p1), +did: Did(t, p, p1, w1), +same_: {p == p0 : U32}) -> Oven(t, p0, p1, c1, w1, 1n+v):
  (cl, ((%same_ : Did(t, _, p1, w1)
    did), Inl{A.zero_le(v)}))

# The outlet belt and the two buffers.
def Waits(+fire: Bool, +z: Nat, +m: Nat, v: Nat, +tt: Nat, +d: Nat) -> Data:
  match v:
    case 0n:
      Wait(m, 17n, tt, d, z)
    case 1n+v:
      Wait(m, least_of(fire), tt, d, slack_of(fire, z))

def Outlet(+fire: Bool, +z: Nat, +m1: Nat, +m2: Nat, +b: Pos, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat, +v1: Nat, +v2: Nat, +d: Nat) -> Data:
  M.Both(Far_o(tt, b, lo), M.Both(Room(m2, m1, tt, d, c1, c2, Nat.add(v1, v2)), M.Both(Waits(fire, z, m1, v1, tt, d), Waits(fire, z, m2, v2, tt, d))))

def wait_more(+m: Nat, +least: Nat, +tt: Nat, +t1: Nat, +d: Nat, +z: Nat, +le: T.Le(tt, t1), h: Wait(m, least, tt, d, z)) -> Wait(m, least, t1, d, z):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{A.le_trans(least, Nat.add(tt, Nat.add(d, z)), Nat.add(t1, Nat.add(d, z)), a, A.add_le_add_r(tt, t1, Nat.add(d, z), le))}

def waits_more(v: Nat, +fire: Bool, +z: Nat, +m: Nat, +tt: Nat, +t1: Nat, +d: Nat, +le: T.Le(tt, t1), +h: Waits(fire, z, m, v, tt, d)) -> Waits(fire, z, m, v, t1, d):
  match v:
    case 0n:
      wait_more(m, 17n, tt, t1, d, z, le, h)
    case 1n+v:
      wait_more(m, least_of(fire), tt, t1, d, slack_of(fire, z), le, h)

def wait_fire(fire: Bool, +z: Nat, +m: Nat, +tt: Nat, +d: Nat, h: Wait(m, least_of(fire), tt, d, slack_of(fire, z))) -> Wait(m, 17n, tt, d, z):
  match fire h:
    case fire Inl{a}:
      Inl{a}
    case True{} Inr{+a}:
      Inr{@lin{17 <= TT + (D + Z) ;; TT: tt ;; D: d ;; Z: z ;; 18 <= TT + (D + 0) := a}@}
    case False{} Inr{a}:
      Inr{a}

def waits_any(v: Nat, +fire: Bool, +z: Nat, +m: Nat, +tt: Nat, +d: Nat, +h: Waits(fire, z, m, v, tt, d)) -> Wait(m, 17n, tt, d, z):
  match v:
    case 0n:
      h
    case 1n+v:
      wait_fire(fire, z, m, tt, d, h)

def wait_both(+m1: Nat, +m2: Nat, +tt: Nat, +d: Nat, +z: Nat, a: Wait(m1, 17n, tt, d, z), b: Wait(m2, 17n, tt, d, z)) -> Wait(Nat.add(m1, m2), 17n, tt, d, z):
  match a b:
    case Inl{+x} Inl{+y}:
      Inl{@lin{X + Y <= 0 ;; X: m1 ;; Y: m2 ;; X <= 0 := x ;; Y <= 0 := y}@}
    case Inr{x} b:
      Inr{x}
    case Inl{x} Inr{y}:
      Inr{y}

def room_swap(+m1: Nat, +m2: Nat, +tt: Nat, +d: Nat, +c1: Nat, +c2: Nat, +v: Nat, +v1: Nat, +le: T.Le(v, v1), +h: Room(m1, m2, tt, d, c2, c1, v)) -> Room(m2, m1, tt, d, c1, c2, v1):
  @lin{34*(M2 + M1) + (2*TT + 2*D) <= 58 + (C1 + (C2 + V1)) ;; M1: m1 ;; M2: m2 ;; TT: tt ;; D: d ;; C1: c1 ;; C2: c2 ;; V: v ;; V1: v1 ;; V <= V1 := le ;; 34*(M1 + M2) + (2*TT + 2*D) <= 58 + (C2 + (C1 + V)) := h}@

# The belt's own visit: tt comes down by one and d makes up for it.
def room_down(tt: Nat, +mm: Nat, +m: Nat, +c: Nat, +cc: Nat, +v: Nat, +z: Nat, +hz: T.Le(z, 4n), +room: Room(mm, m, tt, 0n, c, cc, v), w: Wait(Nat.add(mm, m), 17n, tt, 0n, z)) -> Room(mm, m, A.pred(tt), 1n, c, cc, v):
  match tt w:
    case 0n Inl{+a}:
      @lin{34*(MM + MI) + (2*0 + 2*1) <= 58 + (C + (CC + V)) ;; MM: mm ;; MI: m ;; C: c ;; CC: cc ;; V: v ;; MM + MI <= 0 := a}@
    case 0n Inr{+a}:
      is_clash(Room(mm, m, 0n, 1n, c, cc, v), A.le_trans(17n, Nat.add(0n, Nat.add(0n, z)), 4n, a, hz))
    case 1n+(+k) w:
      @lin{34*(MM + MI) + (2*K + 2*1) <= 58 + (C + (CC + V)) ;; MM: mm ;; MI: m ;; K: k ;; C: c ;; CC: cc ;; V: v ;; 34*(MM + MI) + (2*(1 + K) + 2*0) <= 58 + (C + (CC + V)) := room}@

def wait_down(tt: Nat, +m: Nat, +least: Nat, +z: Nat, h: Wait(m, least, tt, 0n, z)) -> Wait(m, least, A.pred(tt), 1n, z):
  match tt h:
    case tt Inl{a}:
      Inl{a}
    case 0n Inr{+a}:
      Inr{A.le_trans(least, z, 1n+z, a, A.le_succ(z))}
    case 1n+(+k) Inr{+a}:
      Inr{A.le_trans(least, 1n+Nat.add(k, z), Nat.add(k, 1n+z), a, A.le_of_eq(1n+Nat.add(k, z), Nat.add(k, 1n+z), Equal.sym(Nat, Nat.add(k, 1n+z), 1n+Nat.add(k, z), A.add_succ(k, z))))}

def waits_down(v: Nat, +fire: Bool, +z: Nat, +m: Nat, +tt: Nat, +h: Waits(fire, z, m, v, tt, 0n)) -> Waits(fire, z, m, v, A.pred(tt), 1n):
  match v:
    case 0n:
      wait_down(tt, m, 17n, z, h)
    case 1n+v:
      wait_down(tt, m, least_of(fire), slack_of(fire, z), h)

def outlet_down(d: Nat, +fire: Bool, +z: Nat, +m1: Nat, +m2: Nat, +b: Pos, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat, +v1: Nat, +v2: Nat, +b1: Pos, +lo1: U32, +first: T.Le(d, 0n), +hz: T.Le(z, 4n),
  +far: Far_o(A.pred(tt), b1, lo1), +h: Outlet(fire, z, m1, m2, b, lo, tt, c1, c2, v1, v2, d)) -> Outlet(fire, z, m1, m2, b1, lo1, A.pred(tt), c1, c2, v1, v2, 1n+d):
  match d:
    case 0n:
      (hb, +h1) = h
      (+room, +h2) = h1
      (+wa, +wb) = h2
      (far, (room_down(tt, m2, m1, c1, c2, Nat.add(v1, v2), z, hz, room, wait_both(m2, m1, tt, 0n, z, waits_any(v2, fire, z, m2, tt, 0n, wb), waits_any(v1, fire, z, m1, tt, 0n, wa))),
        (waits_down(v1, fire, z, m1, tt, wa), waits_down(v2, fire, z, m2, tt, wb))))
    case 1n+(+d):
      is_clash(Outlet(fire, z, m1, m2, b1, lo1, A.pred(tt), c1, c2, v1, v2, 2n+d), first)

def far_empty(+tt: Nat) -> Far_o(tt, P0{}, M.one()):
  (0n, ((Unit{}, low_one_o()), A.zero_le(tt)))

def far_moved(+tt: Nat, +b: Pos, +lo: U32, +u: Nat, +up: T.Le(u, tt), +h: Some_o(A.pred(u), b, lo)) -> Far_o(A.pred(tt), b, lo):
  (+e, +h1) = h
  (+hb, +le) = h1
  (e, (hb, A.le_trans(len_o(e, b), A.pred(u), A.pred(tt), le, pred_mono(u, tt, up))))

def pred_mono(a: Nat, b: Nat, +h: T.Le(a, b)) -> T.Le(A.pred(a), A.pred(b)):
  match a b:
    case 0n b:
      A.zero_le(A.pred(b))
    case 1n+a 0n:
      is_clash(T.Le(a, 0n), h)
    case 1n+a 1n+b:
      h

# The outlet belt's move, for any number of items.
def sent_ok(b: Pos, +x: Nat, +tt: Nat, +lo: U32, +h: Far_o(tt, b, lo)) -> Sent_of(b, x, tt):
  match b:
    case P0{}:
      Unit{}
    case P1{+p}:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+hp, hl) = hb
      sent_far(ov1(x, M.lead(p, slow(), M.one())), Nat.add(x, 1n), e, tt, le, ogo1(e, x, p, Nat.add(x, 1n), (A.le_refl(Nat.add(x, 1n)), A.le_refl(Nat.add(x, 1n))), hp))
    case P2{+p, +q}:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+hi, hl) = hb
      (+hp, +hq) = hi
      sent_far(ov2(x, M.lead(p, slow(), M.one()), q), Nat.add(x, 2n), 12n+e, tt, le, ogo2(e, x, p, q, Nat.add(x, 2n), (A.le_refl(Nat.add(x, 2n)), A.le_refl(Nat.add(x, 2n))), hp, hq))
    case P3{+p, +q, +r}:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+hi, hl) = hb
      (+hp, +hi2) = hi
      (+hq, +hr) = hi2
      sent_far(ov3(x, M.lead(p, slow(), M.one()), q, r), Nat.add(x, 3n), 24n+e, tt, le, ogo3(e, x, p, q, r, Nat.add(x, 3n), (A.le_refl(Nat.add(x, 3n)), A.le_refl(Nat.add(x, 3n))), hp, hq, hr))

def Sent_far(+s: Nat, +tt: Nat, o: Sold) -> Data:
  match o:
    case Sold{+x, +b, +lo}:
      M.Both(Same(Nat.add(x, size(b)), s), Far_o(A.pred(tt), b, lo))

def Sent_of(b: Pos, +x: Nat, +tt: Nat) -> Data:
  match b:
    case P0{}:
      Unit
    case P1{+p}:
      Sent_far(Nat.add(x, 1n), tt, ov1(x, M.lead(p, slow(), M.one())))
    case P2{+p, +q}:
      Sent_far(Nat.add(x, 2n), tt, ov2(x, M.lead(p, slow(), M.one()), q))
    case P3{+p, +q, +r}:
      Sent_far(Nat.add(x, 3n), tt, ov3(x, M.lead(p, slow(), M.one()), q, r))

def sent_far(o: Sold, +s: Nat, +u: Nat, +tt: Nat, +up: T.Le(u, tt), +h: Sent(s, A.pred(u), o)) -> Sent_far(s, tt, o):
  match o:
    case Sold{+x, +b, +lo}:
      (+sm, +so) = h
      (sm, far_moved(tt, b, lo, u, up, so))

# Nominal timing only: the work done is in the silicon sold, or still held.
# hh, c0: silicon held (40 each) and ticks to go when the tick began.
def Keep(+t: M.Timing, +hh: Nat, +c0: Nat, +w: Nat, +cc: Nat, +q: Nat, +n: Nat, +sold: Nat) -> Data:
  Nom(t, T.Le(Nat.add(Nat.add(w, hh), cc), Nat.add(Nat.mul(40n, Nat.add(sold, Nat.add(q, n))), c0)))

def keep_go(t: M.Timing, +hh: Nat, +c0: Nat, +w: Nat, +cc: Nat, +q: Nat, +n: Nat, +sold: Nat, +n1: Nat, +x: Nat, +sm: Same(Nat.add(x, n1), Nat.add(sold, n)), +h: Keep(t, hh, c0, w, cc, q, n, sold)) -> Keep(t, hh, c0, w, cc, q, n1, x):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      +s = {@lin{S + (Q + N) <= X + (Q + N1) ;; S: sold ;; Q: q ;; N: n ;; N1: n1 ;; X: x ;; S + N <= X + N1 := same_r(Nat.add(x, n1), Nat.add(sold, n), sm)}@ : T.Le(Nat.add(sold, Nat.add(q, n)), Nat.add(x, Nat.add(q, n1)))}
      A.le_trans(Nat.add(Nat.add(w, hh), cc), Nat.add(Nat.mul(40n, Nat.add(sold, Nat.add(q, n))), c0), Nat.add(Nat.mul(40n, Nat.add(x, Nat.add(q, n1))), c0), h,
        A.add_le_add_r(Nat.mul(40n, Nat.add(sold, Nat.add(q, n))), Nat.mul(40n, Nat.add(x, Nat.add(q, n1))), c0, mul_up(40n, Nat.add(sold, Nat.add(q, n)), Nat.add(x, Nat.add(q, n1)), s)))

# A smelter's update: m, c are its silicon and ticks to go, mm, cc the other's.
def keep_bake(t: M.Timing, +hh: Nat, +c0: Nat, +w: Nat, +wi: Nat, +c: Nat, +c1: Nat, +cc: Nat, +m: Nat, +m1: Nat, +mm: Nat, +n: Nat, +n1: Nat, +sold: Nat,
  +now: Nom(t, T.Le(Nat.add(wi, Nat.add(Nat.mul(40n, Nat.add(m, n)), c1)), Nat.add(Nat.mul(40n, Nat.add(m1, n1)), c))), +h: Keep(t, hh, c0, w, Nat.add(c, cc), Nat.add(m, mm), n, sold)) ->
    Keep(t, hh, c0, Nat.add(wi, w), Nat.add(c1, cc), Nat.add(m1, mm), n1, sold):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      +x0 = {Nat.add(m, n) : Nat}
      +x1 = {Nat.add(m1, n1) : Nat}
      +y = {Nat.add(sold, mm) : Nat}
      @lin{((I + W) + HH) + (C1 + CC) <= q1 + C0 ;; I: wi ;; W: w ;; HH: hh ;; C1: c1 ;; CC: cc ;; C: c ;; C0: c0 ;; q1: Nat.mul(40n, Nat.add(sold, Nat.add(Nat.add(m1, mm), n1))) ;; q0: Nat.mul(40n, Nat.add(sold, Nat.add(Nat.add(m, mm), n))) ;;
        a0: Nat.mul(40n, Nat.add(m, n)) ;; a1: Nat.mul(40n, Nat.add(m1, n1)) ;; yy: Nat.mul(40n, Nat.add(sold, mm)) ;; I + (a0 + C1) <= a1 + C := now ;; (W + HH) + (C + CC) <= q0 + C0 := h ;;
        q0 <= a0 + yy := forty(sold, m, mm, n) ;; a1 + yy <= q1 := forty_up(sold, m1, mm, n1)}@

def forty(+s: Nat, +m: Nat, +mm: Nat, +n: Nat) -> T.Le(Nat.mul(40n, Nat.add(s, Nat.add(Nat.add(m, mm), n))), Nat.add(Nat.mul(40n, Nat.add(m, n)), Nat.mul(40n, Nat.add(s, mm)))):
  @lin{40*(S + ((MI + MM) + N)) <= 40*(MI + N) + 40*(S + MM) ;; S: s ;; MI: m ;; MM: mm ;; N: n}@

def forty_up(+s: Nat, +m: Nat, +mm: Nat, +n: Nat) -> T.Le(Nat.add(Nat.mul(40n, Nat.add(m, n)), Nat.mul(40n, Nat.add(s, mm))), Nat.mul(40n, Nat.add(s, Nat.add(Nat.add(m, mm), n)))):
  @lin{40*(MI + N) + 40*(S + MM) <= 40*(S + ((MI + MM) + N)) ;; S: s ;; MI: m ;; MM: mm ;; N: n}@
''')
open('x.b','w').write('\n'.join(out))
