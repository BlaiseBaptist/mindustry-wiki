o='''
# ---- The buffer is unloaded ----

def least_of(fire: Bool) -> Nat:
  match fire:
    case True{}:
      18n
    case False{}:
      17n

def slack_of(fire: Bool, +z: Nat) -> Nat:
  match fire:
    case True{}:
      0n
    case False{}:
      z

def woken_on(+b: Pos, +no: Nat, +todo: +List<Nat>, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +b2: Pos, +h: Woken(b, no, todo, b1, no1, todo1)) -> Woken(b, no, todo, b2, 0n, M.wake(Nat.is_eq(no1, 60n), 3n, todo1)):
  match h:
    case Inl{(+e1, (+e2, +e3))}:
      Inr{({==}, (%Equal.sym(Nat, no1, no, e2) : {M.wake(Nat.is_eq(_, 60n), 3n, todo1) == M.wake(Nat.is_eq(no, 60n), 3n, todo) : +List<Nat>}
        Equal.cong(+List<Nat>, +List<Nat>, l => M.wake(Nat.is_eq(no, 60n), 3n, l), todo1, todo, e3)))}
    case Inr{(+e1, +e2)}:
      Inr{({==}, (%Equal.sym(Nat, no1, 0n, e1) : {M.wake(Nat.is_eq(_, 60n), 3n, todo1) == M.wake(Nat.is_eq(no, 60n), 3n, todo) : +List<Nat>}
        e2))}

def nom_out(t: M.Timing, +x: Nat, +c: Nat, +k: Nat, +n1: Nat, +n2: Nat, +sz: {n2 == 1n+n1 : Nat}, +h: Nom(t, T.Le(x, Nat.add(Nat.mul(40n, Nat.add(1n+k, n1)), c)))) -> Nom(t, T.Le(x, Nat.add(Nat.mul(40n, Nat.add(k, n2)), c))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      %Equal.sym(Nat, n2, 1n+n1, sz) : T.Le(x, Nat.add(Nat.mul(40n, Nat.add(k, _)), c))
      @lin{X <= 40*(K + (1 + N)) + C ;; X: x ;; K: k ;; N: n1 ;; C: c ;; X <= 40*((1 + K) + N) + C := h}@

def unload_room(+mm: Nat, +k: Nat, +tt: Nat, +t1: Nat, +d: Nat, +c: Nat, +cc: Nat, +v: Nat, +z: Nat, +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +room: Room(mm, 1n+k, tt, d, c, cc, v),
  +wait: Wait(1n+k, 17n, tt, d, z), +up: Either<&2, &2, T.Le(t1, 29n), T.Le(t1, 12n+tt)>) -> Room(mm, k, t1, d, c, cc, v):
  match wait up:
    case wait Inr{+u}:
      @lin{34*(MM + K) + (2*TN + 2*D) <= 58 + (C + (CC + V)) ;; MM: mm ;; K: k ;; TT: tt ;; TN: t1 ;; D: d ;; CC: cc ;; V: v ;; C: c ;; 34*(MM + (1 + K)) + (2*TT + 2*D) <= 58 + (C + (CC + V)) := room ;; TN <= 12 + TT := u}@
    case Inl{+w} Inl{u}:
      is_clash(Room(mm, k, t1, d, c, cc, v), w)
    case Inr{+w} Inl{+u}:
      @lin{34*(MM + K) + (2*TN + 2*D) <= 58 + (C + (CC + V)) ;; MM: mm ;; K: k ;; TT: tt ;; TN: t1 ;; D: d ;; CC: cc ;; V: v ;; C: c ;; Z: z ;; 34*(MM + (1 + K)) + (2*TT + 2*D) <= 58 + (C + (CC + V)) := room ;; TN <= 29 := u ;; D <= 1 := hd ;; Z <= 4 := hz ;; 17 <= TT + (D + Z) := w}@

def unload_in(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +tt: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +k: Nat, +p1: U32, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +c1: Nat, +e1: Nat, +w: Nat, +tn: Nat, +y: U32,
  +core: Core(t, warm, a, s, p, c, a1, s1, p1, c1, w), +room: Room(mm, 1n+k, e1, d, c1, cc, 1n+v), +wait: Wait(1n+k, 17n, e1, d, z), +more: T.Le(tt, e1),
  +wok: Woken(b, no, todo, b1, no1, todo1), +nm: Nom(t, T.Le(Nat.add(w, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), c1)), Nat.add(Nat.mul(40n, Nat.add(1n+k, size(b1))), c))),
  +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +nw: Newest_o(e1, size(b1), pushed(b1, y), lo)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 18n, 0n, tt, b, no, todo, lo, Ov{a1, s1, k, p1, tn, pushed(b1, y), 0n, M.wake(Nat.is_eq(no1, 60n), 3n, todo1)}):
  (+e2, +n1) = nw
  (+hb, +n2) = n1
  (+far, +n3) = n2
  (+up, +n4) = n3
  (+top, +sz) = n4
  (c1, (e2, (w, (core, (hb, (unload_room(mm, k, e1, e2, d, c1, cc, 1n+v, z, hd, hz, room, wait, top),
    (Inr{@lin{18 <= TT + (D + 0) ;; TT: e2 ;; D: d ;; 29 <= TT := far}@}, (A.le_trans(tt, e1, e2, more, up), (woken_on(b, no, todo, b1, no1, todo1, pushed(b1, y), wok),
      nom_out(t, Nat.add(w, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), c1)), c, k, size(b1), size(pushed(b1, y)), sz, nm))))))))))

def unload_at(x: Maybe<&2, Hit>, +t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +tt: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +k: Nat, +p1: U32, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +tn: Nat, +c1: Nat, +e1: Nat, +w: Nat, +ch: Chosen(can(U32.is_le(M.gap(), lo), b1), x),
  +core: Core(t, warm, a, s, p, c, a1, s1, p1, c1, w), +hb: Far_o(e1, b1, lo), +room: Room(mm, 1n+k, e1, d, c1, cc, 1n+v), +wait: Wait(1n+k, 17n, e1, d, z), +more: T.Le(tt, e1),
  +wok: Woken(b, no, todo, b1, no1, todo1), +nm: Nom(t, T.Le(Nat.add(w, Nat.add(Nat.mul(40n, Nat.add(m, size(b))), c1)), Nat.add(Nat.mul(40n, Nat.add(1n+k, size(b1))), c))),
  +hd: T.Le(d, 1n), +hz: T.Le(z, 4n)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 18n, 0n, tt, b, no, todo, lo, mcrafted(x, a1, s1, k, p1, tn, b1, no1, todo1)):
  match x:
    case None{}:
      +far = {shut_far_o(U32.is_le(M.gap(), lo), b1, e1, lo, ch, {==}, hb) : T.Le(18n, e1)}
      (c1, (e1, (w, (core, (hb, (room, (Inr{@lin{18 <= TT + (D + 0) ;; TT: e1 ;; D: d ;; 18 <= TT := far}@}, (more, (wok, nm)))))))))
    case Some{Hit{j, +y}}:
      (+cn, +ty) = ch
      unload_in(t, warm, a, s, m, p, c, mm, cc, v, d, z, tt, b, no, todo, lo, a1, s1, k, p1, b1, no1, todo1, c1, e1, w, j, y, core, room, wait, more, wok, nm, hd, hz,
        newest_o(U32.is_le(M.gap(), lo), b1, y, ty, e1, lo, cn, hb))

def dump_ok(fire: Bool, o: Ov, +t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +tt: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +two: Bool, +e: Bool,
  +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +h: Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, 17n, z, tt, b, no, todo, lo, o)) ->
    Smelted(t, warm, a, s, m, p, c, mm, cc, v, d, least_of(fire), slack_of(fire, z), tt, b, no, todo, lo, mdump(fire, o, two, e, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo))):
  match fire o:
    case True{} Ov{+a1, +s1, 0n, +p1, +tn, +b1, +no1, +todo1}:
      (+c1, +h1) = h
      (+e1, +h2) = h1
      (+w, +h3) = h2
      (+core, +h4) = h3
      (+hb, +h5) = h4
      (+room, +h6) = h5
      (wait, +h7) = h6
      (c1, (e1, (w, (core, (hb, (room, (Inl{{==}}, h7)))))))
    case True{} Ov{+a1, +s1, 1n+(+k), +p1, +tn, +b1, +no1, +todo1}:
      (+c1, +h1) = h
      (+e1, +h2) = h1
      (+w, +h3) = h2
      (+core, +h4) = h3
      (+hb, +h5) = h4
      (+room, +h6) = h5
      (+wait, +h7) = h6
      (+more, +h8) = h7
      (+wok, +nm) = h8
      unload_at(offered(two, e, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, b1), t, warm, a, s, m, p, c, mm, cc, v, d, z, tt, b, no, todo, lo, a1, s1, k, p1, b1, no1, todo1, tn, c1, e1, w,
        chosen_ok(two, e, tn, can(U32.is_le(M.gap(), lo), b1), can(U32.is_lt(M.side_gap(), lo), b1), implies(U32.is_lt(M.side_gap(), lo), U32.is_le(M.gap(), lo), lo, b1, {==}, {==})),
        core, hb, room, wait, more, wok, nm, hd, hz)
    case False{} o:
      h

# A smelter's whole update.
def smelt_ok(+tk: B.Tick, +a: Nat, +s: Nat, +t: M.Timing, +m: Nat, +p: U32, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +z: Nat, +e: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +h: Clock(t, c, p), +hd: T.Le(d, 1n), +hz: T.Le(z, 4n), +hv: T.Le(v, 1n), +hc: T.Le(cc, 39n), +hb: Far_o(e, b, lo), +room: Room(mm, m, e, d, c, cc, v), +wait: Wait(Nat.add(mm, m), 17n, e, d, z), +mine: Wait(m, 17n, e, d, z)) ->
    Smelted(t, B.warm_of(tk), a, s, m, p, c, mm, cc, v, d, least_of(B.fire_of(tk)), slack_of(B.fire_of(tk), z), e, b, no, todo, lo,
      msmelt(tk, a, s, m, p, tn, gain_of(t), full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo)):
  +m10 = {A.lt_of_succ_le(m, 10n, few_silicon(m, c, mm, cc, v, d, e, clock_top(t, c, p, h), hv, hc, room)) : M.Yes(Nat.is_lt(m, 10n))}
  dump_ok(B.fire_of(tk), mcook(ready(tk, m), a, s, m, p, tn, gain_of(t), full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo), t, B.warm_of(tk), a, s, m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, two, e1, hd, hz,
    cook_ok(ready(tk, m), a, s, t, B.warm_of(tk), m, p, c, mm, cc, v, d, z, e, b, no, todo, lo, tn, two, e1, h, m10, {==}, hd, hz, hb, room, wait, mine))

def few_silicon(+m: Nat, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +tt: Nat, +hc: T.Le(c, 39n), +hv: T.Le(v, 1n), +hcc: T.Le(cc, 39n), +room: Room(mm, m, tt, d, c, cc, v)) -> T.Le(1n+m, 10n):
  few.if(Nat.is_le(1n+m, 10n), m, c, mm, cc, v, d, tt, {==}, hc, hv, hcc, room)

def few.if(b: Bool, +m: Nat, +c: Nat, +mm: Nat, +cc: Nat, +v: Nat, +d: Nat, +tt: Nat, +q: {Nat.is_le(1n+m, 10n) == b : Bool}, +hc: T.Le(c, 39n), +hv: T.Le(v, 1n), +hcc: T.Le(cc, 39n), +room: Room(mm, m, tt, d, c, cc, v)) -> T.Le(1n+m, 10n):
  match b:
    case True{}:
      q
    case False{}:
      Empty.absurd(T.Le(1n+m, 10n), T.false_le(@lin{1 <= 0 ;; M: m ;; C: c ;; MM: mm ;; CC: cc ;; V: v ;; D: d ;; TT: tt ;; 11 <= 1 + M := A.succ_le_of_lt(10n, 1n+m, A.lt_of_le_false(1n+m, 10n, q)) ;; C <= 39 := hc ;; V <= 1 := hv ;; CC <= 39 := hcc ;; 34*(MM + M) + (2*TT + 2*D) <= 58 + (C + (CC + V)) := room}@))
'''
open('u.b','w').write(o)
