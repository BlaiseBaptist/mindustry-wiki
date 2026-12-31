#!/usr/bin/env python3
"""Writes model/BlastPairAny.bend: the 2x6 with two mixers keeps up for ever, whatever comes. After KilnAny."""
from loop import Z,ZP,o,sub,tup
from parts import write
import re
o.clear()
P=o.append
UP=f'U{{{ZP}, +order, +v1, +v2, +clock, +warm, +fault}}'; UX=f'U{{{Z}, order, v1, v2, clock, warm, fault}}'
GH=['c1','c2','tt','k','ec','es','gc','gs','ov']; GHA=', '.join(GH)
SC=['ck1','ck2','ca','cb','sc','ss','la','lb','cold','far','reach','k8','room','debt','oo','tot','fo','od']
def opn(src,last,ind='  '):
    r='';cur=src
    for i,g in enumerate(GH):
        n=last if i==len(GH)-1 else f'g_{i}'
        r+=f'{ind}(+{g}, +{n}) = {cur}\n'; cur=n
    return r
def sts(src,ind='  '):
    r='';cur=src
    for i,g in enumerate(SC[:-1]):
        n=SC[-1] if i==len(SC)-2 else f'i_{i}'
        r+=f'{ind}(+{g}, +{n}) = {cur}\n'; cur=n
    return r
MTYP="+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat"
MARG="a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no"
M2T=f"+v1: Nat, +q1: Nat, {MTYP}, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +now: Nat, +fault: Bool"
M2A=f"v1, q1, {MARG}, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault"
M1T=f"{MTYP}, +lc: U32, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +r2: R.Rate, +v2: Nat, +t: B.Tick, +now: Nat, +fault: Bool"
M1A=f"{MARG}, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, r2, v2, t, now, fault"
UP2='U{'+re.sub(r'\+(\w+)',r'+y_\1',ZP)+', +y_order, +y_v1, +y_v2, +y_clock, +y_warm, +y_fault}'
FE='Pair.feeds2(rb(b1_of(x)), rb(b2_of(x)))'; PF=lambda n: f'G.Plant{{Pair.parts(K.gain_of(t), K.full_of(t), e1, e2), {FE}, {n}}}'
UZ='U{z, order, v1, v2, clock, warm, fault}'
SX='Two.St{'+f'{Z}, Nil{{}}, todo, 0n, False{{}}}}'
TOCK='tock(t, e1, e2, x, u)'
PL='plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2, nm)'; PL0=PL.replace('nm','0n'); PLT=PL.replace('nm','10n')
ST=lambda u: f'Pair.state({u})'
N1='u_of(tock(t, e1, e2, x, u))'
D1=f'due_of(v1_of({N1}), ga, da, b1_of(x), oa)'; D2=f'due_of(v2_of({N1}), gb, db, b2_of(x), ob)'
TOCK_N,N1_N,D1_N,D2_N=[re.sub(r'\btock\(t,','tock(M.Nominal{},',x) for x in (TOCK,N1,D1,D2)]
TOCK_F,N1_F,D1_F,D2_F=[re.sub(r'\btock\(t,','tock(M.Float{},',x) for x in (TOCK,N1,D1,D2)]
HX='+hl: T.Le(l, Nat.mul(2n, m)), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(80n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(80n, m), gb))'
HA='hl, hn1, hn2, use1, use2'
GX='+ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat'; GA='ga, da, gb, db, oa, ob'
EN='+t: M.Timing, +e1: Bool, +e2: Bool'
P(f'''
# ---- Small laws ----

# What the inlets bring in a tick.
def b1_of(h: S.Haul) -> Bool:
  S.head_bool(S.brings_of(h))

def b2_of(h: S.Haul) -> Bool:
  S.head_bool(S.tail_bool(S.brings_of(h)))

# Fair can be used once only, so the two counts are read off it by cases.
def both_settle(a: Bool, b: Bool, +r1: R.Rate, +r2: R.Rate, +w: +List<S.Haul>, +m: G.Plant, +s: G.State,
  +e1: {{S.settles(L.seen(w, 0n, m, s), r1, 0n) == a : Bool}}, +e2: {{S.settles(L.seen(w, 1n, m, s), r2, 0n) == b : Bool}}, fair: L.Fair([r1, r2], w, m, s)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a:
    case False{{}}:
      Empty.absurd(M.Both(M.Yes(False{{}}), M.Yes(b)), S.broke_never(r1, L.seen(w, 0n, m, s), e1, fair(0n)))
    case True{{}}:
      match b:
        case False{{}}:
          Empty.absurd(M.Both(M.Yes(True{{}}), M.Yes(False{{}})), S.broke_never(r2, L.seen(w, 1n, m, s), e2, fair(1n)))
        case True{{}}:
          ({{==}}, {{==}})

def guard(+cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) -> +List<R.Rate>:
  [R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}})]

def no_way(-X: Type, e: {{True{{}} == False{{}} : Bool}}) -> X:
  Empty.absurd(X, A.true_false(e))

# The guarantee of an inlet, its last field: per_tick(R.Rate{{n, d}}) is R.Rate{{n, sixty(d)}}.
def sixty(+d: Nat) -> Nat:
  Nat.add(d, Nat.mul(59n, 1n+d))

# ---- What the short machine does over the arrivals ----

def p1_of(u: U) -> U32:
  match u:
    case {UP}:
      p1

def p2_of(u: U) -> U32:
  match u:
    case {UP}:
      p2

def v1_of(u: U) -> Nat:
  match u:
    case U{{z, order, v1, v2, clock, warm, fault}}:
      v1

def v2_of(u: U) -> Nat:
  match u:
    case U{{z, order, v1, v2, clock, warm, fault}}:
      v2

# A tick of the short machine with these arrivals.
def tock({EN}, +x: S.Haul, +u: U) -> Tk:
  mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(b1_of(x)), rb(b2_of(x)), u)

# The blast compound in the ticks of w.
def sells(w: +List<S.Haul>, {EN}, +u: U) -> Nat:
  match w:
    case Nil{{}}:
      0n
    case Con{{+x, rest}}:
      Nat.add(msold({TOCK}), sells(rest, t, e1, e2, {N1}))

# The mixers' ticks of work in the ticks of w, as the law counts them.
def toils(w: +List<S.Haul>, {EN}, +u: U) -> Nat:
  match w:
    case Nil{{}}:
      0n
    case Con{{+x, rest}}:
      Nat.add(L.between({ST('u')}, {ST(N1)}, 10n), toils(rest, t, e1, e2, {N1}))

# Neither inlet ever owes a whole item.
def Owes(w: +List<S.Haul>, {EN}, {GX}, +u: U) -> Data:
  match w:
    case Nil{{}}:
      Unit
    case Con{{+x, rest}}:
      M.Both(T.Le({D1}, da), M.Both(T.Le({D2}, db), Owes(rest, t, e1, e2, ga, da, gb, db, {D1}, {D2}, {N1})))

# ---- What waits at the inlets after a tick ----

def v1_mt3(st: St, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +now: Nat, +fault: Bool) -> {{v1_of(u_of(mt3(st, v1, v2, q1, q2, now, fault))) == v1 : Nat}}:
  match st:
    case St{{z, done, todo, sold, lost}}:
      {{==}}

def v2_mt3(st: St, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +now: Nat, +fault: Bool) -> {{v2_of(u_of(mt3(st, v1, v2, q1, q2, now, fault))) == v2 : Nat}}:
  match st:
    case St{{z, done, todo, sold, lost}}:
      {{==}}

def v1_mt2(f2: Fd, {M2T}) -> {{v1_of(u_of(mt2(f2, {M2A}))) == v1 : Nat}}:
  match f2:
    case Fd{{+v2, +q2, +bs, +ns, +todo}}:
      v1_mt3(mrun(44n, g, fu, e1, e2, t, {SX}), v1, v2, q1, q2, now, fault)

def v2_mt2(f2: Fd, {M2T}) -> {{v2_of(u_of(mt2(f2, {M2A}))) == lev(f2) : Nat}}:
  match f2:
    case Fd{{+v2, +q2, +bs, +ns, +todo}}:
      v2_mt3(mrun(44n, g, fu, e1, e2, t, {SX}), v1, v2, q1, q2, now, fault)

def v1_mt1(f1: Fd, {M1T}) -> {{v1_of(u_of(mt1(f1, {M1A}))) == lev(f1) : Nat}}:
  match f1:
    case Fd{{+v1, +q1, +bc, +nc, +todo}}:
      v1_mt2(mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), {M2A})

def all2_of(f1: Fd, {M1T.replace('+r2: R.Rate','+bb: Bool')}, +gb: Nat, +db: Nat, +ob: Nat, +ok: T.Le(due_of(v2_of(u_of(mt1(f1, {M1A.replace(', r2,',', rb(bb),')}))), gb, db, bb, ob), db)) -> All2(f1, gb, db, bb, ob, v2, bs, ls, ns):
  match f1:
    case Fd{{+v1, +q1, +bc, +nc, +todo}}:
      %v2_mt2(mfill(7n, U32.is_le(M.gap(), ls), M.ones(bb), 1n, v2, bs, ns, todo), {M2A}) : T.Le(due_of(_, gb, db, bb, ob), db)
      ok

# ---- From tick to tick ----

# The work that the ledger counts is work for the law too, under Float timing.
def Pays(t: M.Timing, +wk: Nat, +W: Nat) -> Data:
  match t:
    case M.Nominal{{}}:
      Unit
    case M.Float{{}}:
      T.Le(wk, W)

# The state with some ledger. W: the work so far, as the law counts it.
def Good(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +u: U) -> Data:
  Sigma<&2, &2, Nat, +wk => M.Both(Pays(t, wk, W), {''.join(f'Sigma<&2, &2, Nat, +{g} => ' for g in GH)}State(t, m, l, dm, da, db, oa, ob, s0, wk, {GHA}, u){'>'*len(GH)})>

def did_counts(+w: Nat, +p: U32, +p1: U32, h: Did(M.Float{{}}, w, p, p1)) -> T.Le(w, M.ones(U32.is_eq(p1, L.paced(13421773, 1073741824, p)))):
  match h:
    case Inl{{(+w0, +e)}}:
      A.le_trans(w, 0n, M.ones(U32.is_eq(p1, L.paced(13421773, 1073741824, p))), w0, A.zero_le(M.ones(U32.is_eq(p1, L.paced(13421773, 1073741824, p)))))
    case Inr{{(+w1, +e)}}:
      %Equal.sym(U32, p1, L.paced(13421773, 1073741824, p), e) : T.Le(w, M.ones(U32.is_eq(_, L.paced(13421773, 1073741824, p))))
      %Equal.sym(Bool, U32.is_eq(L.paced(13421773, 1073741824, p), L.paced(13421773, 1073741824, p)), True{{}}, M.u32_same(L.paced(13421773, 1073741824, p))) : T.Le(w, M.ones(_))
      w1

def pays_sum(+w1: Nat, +w2: Nat, +wk: Nat, +x1: Nat, +x2: Nat, +W: Nat, +h1: T.Le(w1, x1), +h2: T.Le(w2, x2), +hw: T.Le(wk, W)) -> T.Le(Nat.add(Nat.add(w1, w2), wk), Nat.add(Nat.add(x1, Nat.add(x2, 0n)), W)):
  @lin{{(W1 + W2) + WK <= (X1 + (X2 + 0)) + WW ;; W1: w1 ;; W2: w2 ;; WK: wk ;; X1: x1 ;; X2: x2 ;; WW: W ;; W1 <= X1 := h1 ;; W2 <= X2 := h2 ;; WK <= WW := hw}}@

def pays_on(t: M.Timing, u: U, z: Z, +order: +List<Nat>, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +w1: Nat, +w2: Nat, +wk: Nat, +W: Nat, +nf: {{fault == False{{}} : Bool}}, hw: Worked(t, p1_of(u), p2_of(u), w1, w2, z), hp: Pays(t, wk, W)) ->
    Pays(t, Nat.add(Nat.add(w1, w2), wk), Nat.add(L.between({ST('u')}, {ST('U{z, order, v1, v2, clock, warm, fault}')}, 10n), W)):
  match t:
    case M.Nominal{{}}:
      Unit{{}}
    case M.Float{{}}:
      match u z:
        case {UP2} {ZP}:
          (+d1, +d2) = hw
          %Equal.sym(Bool, fault, False{{}}, nf) : T.Le(Nat.add(Nat.add(w1, w2), wk), Nat.add(M.deliver(_, Nat.add(M.ones(U32.is_eq(p1, L.paced(13421773, 1073741824, y_p1))), Nat.add(M.ones(U32.is_eq(p2, L.paced(13421773, 1073741824, y_p2))), 0n))), W))
          pays_sum(w1, w2, wk, M.ones(U32.is_eq(p1, L.paced(13421773, 1073741824, y_p1))), M.ones(U32.is_eq(p2, L.paced(13421773, 1073741824, y_p2))), W, did_counts(w1, y_p1, p1, d1), did_counts(w2, y_p2, p2, d2), hp)

def no_fault(u: U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +wk: Nat, {', '.join(f'+{g}: Nat' for g in GH)}, +hy: State(t, m, l, dm, da, db, oa, ob, s0, wk, {GHA}, u)) -> {{fault_of(u) == False{{}} : Bool}}:
  match u:
    case {UP}:
{sts('hy','      ')}      fo

def sold_same(+z: Bool, +sold: Nat, +e: {{z == False{{}} : Bool}}) -> {{sold == M.deliver(z, sold) : Nat}}:
  %Equal.sym(Bool, z, False{{}}, e) : {{sold == M.deliver(_, sold) : Nat}}
  {{==}}

# A tick, with the work before it.
def Moved(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +W: Nat, +p01: U32, +p02: U32, +r: Tk) -> Data:
  Sigma<&2, &2, Nat, +wk => M.Both(Pays(t, wk, W), Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, wk, p01, p02, r))>

def next_of(r: Tk, +u: U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +W: Nat, +hm: Moved(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, W, p1_of(u), p2_of(u), r)) ->
    Good(t, m, l, Nat.add(l, dm), da, db, due_of(v1_of(u_of(r)), ga, da, ba, oa), due_of(v2_of(u_of(r)), gb, db, bb, ob), Nat.add(msold(r), s0), Nat.add(L.between({ST('u')}, {ST('u_of(r)')}, 10n), W), u_of(r)):
  match r:
    case Tk{{U{{+z, +order, +v1, +v2, +clock, +warm, +fault}}, +sold, x1, x2}}:
      (+wk, +hp0) = hm
      (+hp, +hy) = hp0
{opn('hy','h_1','      ')}      (+w1, +h_2) = h_1
      (+w2, +h_3) = h_2
      (+hw, +hz) = h_3
      %sold_same(fault, sold, no_fault({UZ}, t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), Nat.add(Nat.add(w1, w2), wk), {GHA}, hz)) :
        Good(t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(_, s0), Nat.add(L.between({ST('u')}, {ST(UZ)}, 10n), W), {UZ})
      (Nat.add(Nat.add(w1, w2), wk), (pays_on(t, u, z, order, v1, v2, clock, warm, fault, w1, w2, wk, W,
        no_fault({UZ}, t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), Nat.add(Nat.add(w1, w2), wk), {GHA}, hz), hw, hp), ({', ('.join(GH)}, hz{')'*len(GH)}))

def goes(u: U, {EN}, +ba: Bool, +bb: Bool, +m: Nat, +l: Nat, +dm: Nat, {GX}, +s0: Nat, +W: Nat, {HX},
  +w1: T.Le(due_of(v1_of(u_of(mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(ba), rb(bb), u))), ga, da, ba, oa), da), +w2: T.Le(due_of(v2_of(u_of(mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(ba), rb(bb), u))), gb, db, bb, ob), db), +gd: Good(t, m, l, dm, da, db, oa, ob, s0, W, u)) ->
    Moved(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, W, p1_of(u), p2_of(u), mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(ba), rb(bb), u)):
  match u:
    case {UP}:
      (+wk, +g_a) = gd
      (+hp, +g_b) = g_a
{opn('g_b','hy','      ')}      +f1 = {{mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order) : Fd}}
      +ok1 = {{(%v1_mt1(f1, {MARG}, lc, bs, ls, ns, n8, n9, K.gain_of(t), K.full_of(t), e1, e2, rb(bb), v2, B.tick_of(B.later(clock), warm), B.later(clock), fault) : T.Le(due_of(_, ga, da, ba, oa), da); w1) : T.Le(due_of(lev(f1), ga, da, ba, oa), da)}}
      (wk, (hp, tick_ok(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, wk, hl, e1, e2, hn1, hn2, use1, use2, {', '.join(re.findall(r'\+(\w+)',ZP))}, order, v1, v2, clock, warm, fault, {GHA}, ok1,
        all2_of(f1, {MARG}, lc, bs, ls, ns, n8, n9, K.gain_of(t), K.full_of(t), e1, e2, bb, v2, B.tick_of(B.later(clock), warm), B.later(clock), fault, gb, db, ob, w2), hy)))

# So far no more is owed than is delivered, and 1957 ticks of work: 24 blast compound and a part.
def near_done(u: U, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +gd: Good(M.Nominal{{}}, m, l, dm, da, db, oa, ob, s0, W, u)) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(80n, s0), 1957n))):
  match u:
    case {UP}:
      (+wk, +g_a) = gd
      (hp, +g_b) = g_a
{opn('g_b','hy','      ')}{sts('hy','      ')}      near_room(m, dm, ov, Nat.add(m1, m2), until(B.later(clock)), k, s0, size(bo), Nat.add(c1, c2), size_most(bo), oo, debt, room)

def near_room(+m: Nat, +dm: Nat, +ov: Nat, +mm: Nat, +q: Nat, +k: Nat, +s0: Nat, +n: Nat, +c: Nat, +n3: T.Le(n, 3n), +oo: T.Le(ov, 0n), +debt: Debt(m, dm, Nat.add(1599n, ov), mm, Nat.add(s0, n), c), h: Room1(m, ov, dm, mm, q, k, Nat.add(s0, n))) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(80n, s0), 1957n))):
  match h:
    case Inl{{+z}}:
      near_owe(m, dm, c, Nat.add(Nat.mul(80n, Nat.add(Nat.add(s0, n), mm)), Nat.add(1599n, ov)), Nat.add(Nat.mul(80n, s0), 1957n), @lin{{80*((SS + N) + O0) + (1599 + OV) <= 80*SS + 1957 ;; SS: s0 ;; N: n ;; O0: mm ;; N <= 3 := n3 ;; O0 <= 0 := z ;; OV <= 0 := oo}}@, debt)
    case Inr{{+z}}:
      near_owe(m, dm, Nat.mul(2n, 1n+far_off(q, k)), Nat.add(Nat.mul(80n, Nat.add(s0, n)), Nat.add(1717n, ov)), Nat.add(Nat.mul(80n, s0), 1957n), @lin{{80*(SS + N) + (1717 + OV) <= 80*SS + 1957 ;; SS: s0 ;; N: n ;; N <= 3 := n3 ;; OV <= 0 := oo}}@, z)

# Under Float timing: than is worked, and 1441 ticks.
def near_work(u: U, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +gd: Good(M.Float{{}}, m, l, dm, da, db, oa, ob, s0, W, u)) -> T.Le(dm, Nat.mul(m, Nat.add(W, 1441n))):
  match u:
    case {UP}:
      (+wk, +g_a) = gd
      (+hp, +g_b) = g_a
{opn('g_b','hy','      ')}{sts('hy','      ')}      work_owe(m, dm, ov, Nat.add(Nat.add(s0, size(bo)), Nat.add(m1, m2)), Nat.add(c1, c2), wk, W, hp, debt, tot)

def work_owe(+m: Nat, +dm: Nat, +ov: Nat, +x: Nat, +c: Nat, +wk: Nat, +W: Nat, +hp: T.Le(wk, W), +debt: Owe(m, dm, c, Nat.add(Nat.mul(80n, x), Nat.add(1599n, ov))), +tot: Total(wk, c, x, ov)) -> T.Le(dm, Nat.mul(m, Nat.add(W, 1441n))):
  (t1, +t2) = tot
  @lin{{DM <= Y ;; DM: dm ;; MC: Nat.mul(m, c) ;; Q0: Nat.mul(m, Nat.add(Nat.mul(80n, x), Nat.add(1599n, ov))) ;; Q1: Nat.mul(m, Nat.add(Nat.add(W, 1441n), c)) ;; Y: Nat.mul(m, Nat.add(W, 1441n)) ;; DM + MC <= Q0 := debt ;;
    Q0 <= Q1 := mul_up(m, Nat.add(Nat.mul(80n, x), Nat.add(1599n, ov)), Nat.add(Nat.add(W, 1441n), c), @lin{{80*XX + (1599 + OV) <= (WW + 1441) + C ;; XX: x ;; WW: W ;; C: c ;; WK: wk ;; WK <= WW := hp ;; (80*XX + OV) + 158 <= WK + C := t2}}@) ;;
    Q1 <= Y + MC := same_l(Nat.mul(m, Nat.add(Nat.add(W, 1441n), c)), Nat.add(Nat.mul(m, Nat.add(W, 1441n)), Nat.mul(m, c)), split_mul(m, Nat.add(W, 1441n), c))}}@

def near_owe(+m: Nat, +dm: Nat, +a: Nat, +b: Nat, +b1: Nat, +le: T.Le(b, b1), +h: Owe(m, dm, a, b)) -> T.Le(dm, Nat.mul(m, b1)):
  @lin{{DM <= Y ;; DM: dm ;; AA: Nat.mul(m, a) ;; BB: Nat.mul(m, b) ;; Y: Nat.mul(m, b1) ;; DM + AA <= BB := h ;; BB <= Y := mul_up(m, b, b1, le)}}@

# ---- For ever ----

# After w what is delivered is behind by no more than 1957 ticks of a mixer's work, whatever comes.
def beh(w: +List<S.Haul>, +e1: Bool, +e2: Bool, +m: Nat, +l: Nat, +dm: Nat, {GX}, +s0: Nat, +W: Nat, +u: U, {HX}, +ow: Owes(w, M.Nominal{{}}, e1, e2, {GA}, u), +gd: Good(M.Nominal{{}}, m, l, dm, da, db, oa, ob, s0, W, u)) ->
    T.Le(Nat.add(dm, Nat.mul(l, S.ticks(w))), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(sells(w, M.Nominal{{}}, e1, e2, u), s0)), 1957n))):
  match w:
    case Nil{{}}:
      @lin{{DM + Z0 <= Y ;; DM: dm ;; Z0: Nat.mul(l, 0n) ;; Y: Nat.mul(m, Nat.add(Nat.mul(80n, s0), 1957n)) ;; Z0 <= 0 := A.le_of_eq(Nat.mul(l, 0n), 0n, A.mul_zero(l)) ;; DM <= Y := near_done(u, m, l, dm, da, db, oa, ob, s0, W, gd)}}@
    case Con{{+x, +rest}}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      +g2 = {{next_of({TOCK_N}, u, M.Nominal{{}}, m, l, dm, ga, da, b1_of(x), oa, gb, db, b2_of(x), ob, s0, W, goes(u, M.Nominal{{}}, e1, e2, b1_of(x), b2_of(x), m, l, dm, {GA}, s0, W, {HA}, w1, w2, gd)) :
        Good(M.Nominal{{}}, m, l, Nat.add(l, dm), da, db, {D1_N}, {D2_N}, Nat.add(msold({TOCK_N}), s0), Nat.add(L.between({ST('u')}, {ST(N1_N)}, 10n), W), {N1_N})}}
      +r = {{beh(rest, e1, e2, m, l, Nat.add(l, dm), ga, da, gb, db, {D1_N}, {D2_N}, Nat.add(msold({TOCK_N}), s0), Nat.add(L.between({ST('u')}, {ST(N1_N)}, 10n), W), {N1_N}, {HA}, ow2, g2) :
        T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, S.ticks(rest))), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(sells(rest, M.Nominal{{}}, e1, e2, {N1_N}), Nat.add(msold({TOCK_N}), s0))), 1957n)))}}
      step_sum(m, l, dm, S.ticks(rest), msold({TOCK_N}), sells(rest, M.Nominal{{}}, e1, e2, {N1_N}), s0, r)

def step_sum(+m: Nat, +l: Nat, +dm: Nat, +n: Nat, +a: Nat, +b: Nat, +s0: Nat, +h: T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, n)), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(b, Nat.add(a, s0))), 1957n)))) ->
    T.Le(Nat.add(dm, Nat.mul(l, 1n+n)), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(Nat.add(a, b), s0)), 1957n))):
  @lin{{DM + L1 <= Y1 ;; DM: dm ;; LL: l ;; L0: Nat.mul(l, n) ;; L1: Nat.mul(l, 1n+n) ;; Y0: Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(b, Nat.add(a, s0))), 1957n)) ;; Y1: Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(Nat.add(a, b), s0)), 1957n)) ;;
    L1 <= LL + L0 := A.le_of_eq(Nat.mul(l, 1n+n), Nat.add(l, Nat.mul(l, n)), A.mul_succ(l, n)) ;; (LL + DM) + L0 <= Y0 := h ;;
    Y0 <= Y1 := mul_up(m, Nat.add(Nat.mul(80n, Nat.add(b, Nat.add(a, s0))), 1957n), Nat.add(Nat.mul(80n, Nat.add(Nat.add(a, b), s0)), 1957n), @lin{{80*(BB + (AA + SS)) + 1957 <= 80*((AA + BB) + SS) + 1957 ;; AA: a ;; BB: b ;; SS: s0}}@)}}@

# After w the mixers' work is behind by no more than 1441 ticks of a mixer's work, whatever comes.
def toil(w: +List<S.Haul>, +e1: Bool, +e2: Bool, +m: Nat, +l: Nat, +dm: Nat, {GX}, +s0: Nat, +W: Nat, +u: U, {HX}, +ow: Owes(w, M.Float{{}}, e1, e2, {GA}, u), +gd: Good(M.Float{{}}, m, l, dm, da, db, oa, ob, s0, W, u)) ->
    T.Le(Nat.add(dm, Nat.mul(l, S.ticks(w))), Nat.mul(m, Nat.add(Nat.add(toils(w, M.Float{{}}, e1, e2, u), W), 1441n))):
  match w:
    case Nil{{}}:
      @lin{{DM + Z0 <= Y ;; DM: dm ;; Z0: Nat.mul(l, 0n) ;; Y: Nat.mul(m, Nat.add(W, 1441n)) ;; Z0 <= 0 := A.le_of_eq(Nat.mul(l, 0n), 0n, A.mul_zero(l)) ;; DM <= Y := near_work(u, m, l, dm, da, db, oa, ob, s0, W, gd)}}@
    case Con{{+x, +rest}}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      +g2 = {{next_of({TOCK_F}, u, M.Float{{}}, m, l, dm, ga, da, b1_of(x), oa, gb, db, b2_of(x), ob, s0, W, goes(u, M.Float{{}}, e1, e2, b1_of(x), b2_of(x), m, l, dm, {GA}, s0, W, {HA}, w1, w2, gd)) :
        Good(M.Float{{}}, m, l, Nat.add(l, dm), da, db, {D1_F}, {D2_F}, Nat.add(msold({TOCK_F}), s0), Nat.add(L.between({ST('u')}, {ST(N1_F)}, 10n), W), {N1_F})}}
      +r = {{toil(rest, e1, e2, m, l, Nat.add(l, dm), ga, da, gb, db, {D1_F}, {D2_F}, Nat.add(msold({TOCK_F}), s0), Nat.add(L.between({ST('u')}, {ST(N1_F)}, 10n), W), {N1_F}, {HA}, ow2, g2) :
        T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, S.ticks(rest))), Nat.mul(m, Nat.add(Nat.add(toils(rest, M.Float{{}}, e1, e2, {N1_F}), Nat.add(L.between({ST('u')}, {ST(N1_F)}, 10n), W)), 1441n)))}}
      toil_sum(m, l, dm, S.ticks(rest), L.between({ST('u')}, {ST(N1_F)}, 10n), toils(rest, M.Float{{}}, e1, e2, {N1_F}), W, r)

def toil_sum(+m: Nat, +l: Nat, +dm: Nat, +n: Nat, +a: Nat, +b: Nat, +s0: Nat, +h: T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, n)), Nat.mul(m, Nat.add(Nat.add(b, Nat.add(a, s0)), 1441n)))) ->
    T.Le(Nat.add(dm, Nat.mul(l, 1n+n)), Nat.mul(m, Nat.add(Nat.add(Nat.add(a, b), s0), 1441n))):
  @lin{{DM + L1 <= Y1 ;; DM: dm ;; LL: l ;; L0: Nat.mul(l, n) ;; L1: Nat.mul(l, 1n+n) ;; Y0: Nat.mul(m, Nat.add(Nat.add(b, Nat.add(a, s0)), 1441n)) ;; Y1: Nat.mul(m, Nat.add(Nat.add(Nat.add(a, b), s0), 1441n)) ;;
    L1 <= LL + L0 := A.le_of_eq(Nat.mul(l, 1n+n), Nat.add(l, Nat.mul(l, n)), A.mul_succ(l, n)) ;; (LL + DM) + L0 <= Y0 := h ;;
    Y0 <= Y1 := mul_up(m, Nat.add(Nat.add(b, Nat.add(a, s0)), 1441n), Nat.add(Nat.add(Nat.add(a, b), s0), 1441n), @lin{{(BB + (AA + SS)) + 1441 <= ((AA + BB) + SS) + 1441 ;; AA: a ;; BB: b ;; SS: s0}}@)}}@

# The start.
def store0(+m: Nat, +l: Nat, +p: Nat) -> Store(m, l, p, 0n, 0n, 0n, Sk{{0n, 0n, False{{}}}}, P0{{}}, M.one(), 0n, 158n):
  (({{==}}, {{==}}), (A.zero_le(Nat.mul(Nat.mul(80n, m), Nat.add(Nat.mul(1n+p, 0n), 0n))), (A.zero_le(Nat.mul(400n, m)), ((Unit{{}}, (low_one(), Unit{{}})), (Unit{{}},
    Inl{{@lin{{0 + x1 <= 400*M1 + 8*LL ;; M1: m ;; LL: l ;; x1: Nat.mul(l, 1n) ;; x1 <= 1*LL := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}})))))

def pays0(t: M.Timing) -> Pays(t, 0n, 0n):
  match t:
    case M.Nominal{{}}:
      Unit{{}}
    case M.Float{{}}:
      {{==}}

def good0(+t: M.Timing, +m: Nat, +l: Nat, +da: Nat, +db: Nat) -> Good(t, m, l, 0n, da, db, 0n, 0n, 0n, 0n, u0()):
  {tup(['0n','pays0(t)','79n','79n']+['0n']*7+['K.clk0(t)','K.clk0(t)','(A.zero_le(da), Inr{{==}})','(A.zero_le(db), Inr{{==}})','store0(m, l, da)','store0(m, l, db)','A.zero_le(Nat.add(Nat.mul(m, 0n), 0n))','A.zero_le(Nat.add(Nat.mul(m, 0n), 0n))','Inr{{==}}',
    '(0n, ((Unit{}, low_one_o()), {==}))','Inl{{==}}','{==}','Inl{{==}}','mul_up(m, 158n, 1599n, {==})','K.over_none(t)','({==}, {==})','{==}',tup(['({==}, {==})','({==}, {==})']+['Inl{({==}, ({==}, {==}))}']*3+['{==}','{==}','{==}'])])}

# ---- The model and the short machine, with arrivals ----

# nm: the maker whose work is counted.
def plant_of(+g: U32, +fu: U32, +e1: Bool, +e2: Bool, +q1: R.Rate, +q2: R.Rate, +nm: Nat) -> G.Plant:
  G.Plant{{Pair.parts(g, fu, e1, e2), Pair.feeds2(q1, q2), nm}}

def run_of({EN}, +x: S.Haul, +u: U) -> Run:
  Run{{Env{{K.gain_of(t), K.full_of(t), e1, e2, rb(b1_of(x)), rb(b2_of(x))}}, u}}

def after0_eq({EN}, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +u: U) -> {{L.after({PL0}, x, {ST('u')}) == {ST(N1)} : G.State}}:
  %Equal.sym(G.Live, G.step(Pair.emb(run_of(t, e1, e2, x, u))), Pair.emb(Pair.mstep(run_of(t, e1, e2, x, u))), Pair.step_eq(run_of(t, e1, e2, x, u))) : {{L.live_state(_) == {ST(N1)} : G.State}}
  {{==}}

# The gauge changes nothing in a tick.
def past(r: G.After, +a: G.Plant, +b: G.Plant) -> {{L.live_state(G.after(a, r)) == L.live_state(G.after(b, r)) : G.State}}:
  match r:
    case G.After{{s, sold}}:
      {{==}}

def tick_free(u: U, +ps: +List<G.Part>, +fs: +List<G.Feed>, +nm: Nat) -> {{G.tick(G.Plant{{ps, fs, nm}}, {ST('u')}) == G.tick(G.Plant{{ps, fs, 0n}}, {ST('u')}) : G.After}}:
  match u:
    case U{{z, order, v1, v2, clock, warm, fault}}:
      {{==}}

def gauge_free(+u: U, {EN}, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +x: S.Haul) -> {{L.after({PL}, x, {ST('u')}) == L.after({PL0}, x, {ST('u')}) : G.State}}:
  %Equal.sym(G.After, G.tick({PF('nm')}, {ST('u')}), G.tick({PF('0n')}, {ST('u')}), tick_free(u, Pair.parts(K.gain_of(t), K.full_of(t), e1, e2), {FE}, nm)) :
    {{L.live_state(G.after({PF('nm')}, _)) == L.after({PL0}, x, {ST('u')}) : G.State}}
  past(G.tick({PF('0n')}, {ST('u')}), {PF('nm')}, {PF('0n')})

def after_eq({EN}, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +x: S.Haul, +u: U) -> {{L.after({PL}, x, {ST('u')}) == {ST(N1)} : G.State}}:
  Equal.trans(G.State, L.after({PL}, x, {ST('u')}), L.after({PL0}, x, {ST('u')}), {ST(N1)}, gauge_free(u, t, e1, e2, q1, q2, nm, x), after0_eq(t, e1, e2, q1, q2, x, u))

def gain_sil(w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +u: U) -> {{L.gained(~G.report, w, {PL0}, {ST('u')}) == sells(w, t, e1, e2, u) : Nat}}:
  match w:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +rest}}:
      %Equal.sym(G.State, L.after({PL0}, x, {ST('u')}), {ST(N1)}, after_eq(t, e1, e2, q1, q2, 0n, x, u)) :
        {{Nat.add(G.report(Pair.emb(run_of(t, e1, e2, x, u))), L.gained(~G.report, rest, {PL0}, _)) == sells(Con{{x, rest}}, t, e1, e2, u) : Nat}}
      %Equal.sym(Nat, L.gained(~G.report, rest, {PL0}, {ST(N1)}), sells(rest, t, e1, e2, {N1}), gain_sil(rest, t, e1, e2, q1, q2, {N1})) :
        {{Nat.add(G.report(Pair.emb(run_of(t, e1, e2, x, u))), _) == sells(Con{{x, rest}}, t, e1, e2, u) : Nat}}
      %Equal.sym(Nat, G.report(Pair.emb(run_of(t, e1, e2, x, u))), msold({TOCK}), Pair.glass_eq(run_of(t, e1, e2, x, u))) :
        {{Nat.add(_, sells(rest, t, e1, e2, {N1})) == sells(Con{{x, rest}}, t, e1, e2, u) : Nat}}
      {{==}}

def gain_work(w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +u: U) -> {{L.gained(~(y => L.work(y)), w, {PLT}, {ST('u')}) == toils(w, t, e1, e2, u) : Nat}}:
  match w:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +rest}}:
      %Equal.sym(G.State, L.after({PLT}, x, {ST('u')}), {ST(N1)}, after_eq(t, e1, e2, q1, q2, 10n, x, u)) :
        {{Nat.add(L.between({ST('u')}, _, 10n), L.gained(~(y => L.work(y)), rest, {PLT}, _)) == toils(Con{{x, rest}}, t, e1, e2, u) : Nat}}
      %Equal.sym(Nat, L.gained(~(y => L.work(y)), rest, {PLT}, {ST(N1)}), toils(rest, t, e1, e2, {N1}), gain_work(rest, t, e1, e2, q1, q2, {N1})) :
        {{Nat.add(L.between({ST('u')}, {ST(N1)}, 10n), _) == toils(Con{{x, rest}}, t, e1, e2, u) : Nat}}
      {{==}}

# ---- The guarantee on the short machine ----
''')
for i in (1,2):
    P(f'''
def look{i}(x: S.Haul, u: U) -> {{L.look({i-1}n, x, {ST('u')}) == S.Seen{{b{i}_of(x), Nat.is_le(5n, v{i}_of(u))}} : S.Seen}}:
  match x:
    case S.Haul{{bs}}:
      match bs:
'''+''.join(f'''        case {c}:
          match u:
            case U{{z, order, v1, v2, clock, warm, fault}}:
              {{==}}
''' for c in (['Nil{}','Con{b, r}'] if i==1 else ['Nil{}','Con{b, Nil{}}','Con{b, Con{b2, r}}'])))
    SN=f'S.Seen{{b{i}_of(x), Nat.is_le(5n, v{i}_of({N1}))}}'
    RS=f'L.seen(rest, {i-1}n, {PL}, {ST(N1)})'
    P(f'''
def log{i}({EN}, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +x: S.Haul, +rest: +List<S.Haul>, +u: U) -> {{L.seen(Con{{x, rest}}, {i-1}n, {PL}, {ST('u')}) == {SN} <> {RS} : +List<S.Seen>}}:
  %Equal.sym(G.State, L.after({PL}, x, {ST('u')}), {ST(N1)}, after_eq(t, e1, e2, q1, q2, nm, x, u)) : {{L.look({i-1}n, x, _) <> L.seen(rest, {i-1}n, {PL}, _) == {SN} <> {RS} : +List<S.Seen>}}
  %Equal.sym(S.Seen, L.look({i-1}n, x, {ST(N1)}), {SN}, look{i}(x, {N1})) : {{_ <> {RS} == {SN} <> {RS} : +List<S.Seen>}}
  {{==}}
''')
def SE(i,w,o_,u): return f'S.settles(L.seen({w}, {i-1}n, {PL}, {ST(u)}), R.Rate{{{"ga, da" if i==1 else "gb, db"}}}, {o_})'
D={1:D1,2:D2}; DD={1:'da',2:'db'}
AND=lambda i: f'Nat.is_le({D[i]}, {DD[i]}), {SE(i,"rest",D[i],N1)}'
P(f'''
def owes_of(w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +nm: Nat, {GX}, +u: U, +e_1: M.Yes({SE(1,'w','oa','u')}), +e_2: M.Yes({SE(2,'w','ob','u')})) -> Owes(w, t, e1, e2, {GA}, u):
  match w:
    case Nil{{}}:
      Unit{{}}
    case Con{{+x, +rest}}:
      +d1 = {{(%log1(t, e1, e2, q1, q2, nm, x, rest, u) : M.Yes(S.settles(_, R.Rate{{ga, da}}, oa)); e_1) : M.Yes({AND(1).replace(', S.settles',' && S.settles',1)})}}
      +d2 = {{(%log2(t, e1, e2, q1, q2, nm, x, rest, u) : M.Yes(S.settles(_, R.Rate{{gb, db}}, ob)); e_2) : M.Yes({AND(2).replace(', S.settles',' && S.settles',1)})}}
      (M.left({AND(1)}, d1), (M.left({AND(2)}, d2), owes_of(rest, t, e1, e2, q1, q2, nm, ga, da, gb, db, {D1}, {D2}, {N1}, M.right({AND(1)}, d1), M.right({AND(2)}, d2))))

def owes_fair(+w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +u: U, fair: L.Fair([R.Rate{{ga, da}}, R.Rate{{gb, db}}], w, {PL}, {ST('u')})) -> Owes(w, t, e1, e2, ga, da, gb, db, 0n, 0n, u):
  +e = {{both_settle({SE(1,'w','0n','u')}, {SE(2,'w','0n','u')}, R.Rate{{ga, da}}, R.Rate{{gb, db}}, w, {PL}, {ST('u')}, {{==}}, {{==}}, fair) : M.Both(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}))}}
  owes_of(w, t, e1, e2, q1, q2, nm, ga, da, gb, db, 0n, 0n, u, T.first(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}), e), T.second(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}), e))

# ---- The claim ----

# m = 3 (1 + p) and l = 4 a: at a / (1 + p) blast compound a second, 80 ticks of work each, a tick asks
# for l / m ticks of a mixer's work.
def pull(+a: Nat, +j: Nat, +s: Nat) -> {{Nat.mul(a, Nat.mul(j, s)) == Nat.mul(j, Nat.mul(a, s)) : Nat}}:
  %A.mul_assoc(a, j, s) : {{_ == Nat.mul(j, Nat.mul(a, s)) : Nat}}
  %A.mul_assoc(j, a, s) : {{Nat.mul(Nat.mul(a, j), s) == _ : Nat}}
  %A.mul_comm(a, j) : {{Nat.mul(Nat.mul(a, j), s) == Nat.mul(_, s) : Nat}}
  {{==}}

def assoc_l(+a: Nat, +b: Nat, +c: Nat) -> T.Le(Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c))):
  A.le_of_eq(Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), A.mul_assoc(a, b, c))

def assoc_r(+a: Nat, +b: Nat, +c: Nat) -> T.Le(Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c)):
  A.le_of_eq(Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c), Equal.sym(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), A.mul_assoc(a, b, c)))

def end_K(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.mul(Nat.mul(4n, a), n)), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, Nat.add(s, 0n)), 1957n)))) -> T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(1n+p, 1957n))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(1n+p, 1957n)))
  +h2 = {{(%A.add_zero(s) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, _), 1957n))); h) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, s), 1957n)))}}
  end_four(a, 1n+p, n, s, Nat.mul(1n+p, 1957n), Nat.mul(1n+p, Nat.add(Nat.mul(80n, s), 1957n)), A.le_trans(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, s), 1957n)), Nat.mul(3n, Nat.mul(1n+p, Nat.add(Nat.mul(80n, s), 1957n))), h2, assoc_l(3n, 1n+p, Nat.add(Nat.mul(80n, s), 1957n))),
    same_l(Nat.mul(1n+p, Nat.add(Nat.mul(80n, s), 1957n)), Nat.add(Nat.mul(1n+p, Nat.mul(80n, s)), Nat.mul(1n+p, 1957n)), split_mul(1n+p, Nat.mul(80n, s), 1957n)))

# q for 1 + p, v for what stays constant: the number 1957 needn't be written out in ones.
def end_four(+a: Nat, +q: Nat, +n: Nat, +s: Nat, +v: Nat, +y: Nat, +h1: T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(3n, y)), +h2: T.Le(y, Nat.add(Nat.mul(q, Nat.mul(80n, s)), v))) -> T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, q), s), v)):
  four_less(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, q), s), v), @lin{{4*AN <= 4*(U1 + VV) ;; AN: Nat.mul(a, n) ;; X0: Nat.mul(Nat.mul(4n, a), n) ;; PS: Nat.mul(q, s) ;; U1: Nat.mul(Nat.mul(60n, q), s) ;; VV: v ;; YY: y ;; Q1: Nat.mul(q, Nat.mul(80n, s)) ;;
    4*AN <= X0 := assoc_r(4n, a, n) ;; X0 <= 3*YY := h1 ;; YY <= Q1 + VV := h2 ;; Q1 <= 80*PS := A.le_of_eq(Nat.mul(q, Nat.mul(80n, s)), Nat.mul(80n, Nat.mul(q, s)), pull(q, 80n, s)) ;; 60*PS <= U1 := assoc_r(60n, q, s)}}@)

def four_less(+a: Nat, +b: Nat, +h: T.Le(Nat.mul(4n, a), Nat.mul(4n, b))) -> T.Le(a, b):
  R.le_mul_cancel(a, b, 3n, @lin{{A4 <= B4 ;; A4: Nat.mul(a, 4n) ;; B4: Nat.mul(b, 4n) ;; AA: a ;; BB: b ;; 4*AA <= 4*BB := h ;; A4 <= 4*AA := same_l(Nat.mul(a, 4n), Nat.mul(4n, a), swap_mul(a, 4n)) ;; 4*BB <= B4 := same_r(Nat.mul(b, 4n), Nat.mul(4n, b), swap_mul(b, 4n))}}@)

def end_W(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.mul(Nat.mul(4n, a), n)), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.add(s, 0n), 1441n)))) -> T.Le(Nat.mul(Nat.mul(80n, a), n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(Nat.mul(60n, 1n+p), 1441n))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : T.Le(Nat.mul(Nat.mul(80n, a), n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(Nat.mul(60n, 1n+p), 1441n)))
  +h2 = {{(%A.add_zero(s) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(_, 1441n))); h) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(s, 1441n)))}}
  end_wk(a, 1n+p, n, s, 1441n, h2)

def end_wk(+a: Nat, +q: Nat, +n: Nat, +s: Nat, +k: Nat, +h2: T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, q), Nat.add(s, k)))) -> T.Le(Nat.mul(Nat.mul(80n, a), n), Nat.add(Nat.mul(Nat.mul(60n, q), s), Nat.mul(Nat.mul(60n, q), k))):
  @lin{{BN <= U1 + V1 ;; BN: Nat.mul(Nat.mul(80n, a), n) ;; AN: Nat.mul(a, n) ;; X0: Nat.mul(Nat.mul(4n, a), n) ;; PS: Nat.mul(q, s) ;; PV: Nat.mul(q, k) ;; U1: Nat.mul(Nat.mul(60n, q), s) ;; V1: Nat.mul(Nat.mul(60n, q), k) ;; W1: Nat.mul(Nat.mul(3n, q), Nat.add(s, k)) ;; YY: Nat.mul(q, Nat.add(s, k)) ;;
    BN <= 80*AN := assoc_l(80n, a, n) ;; 4*AN <= X0 := assoc_r(4n, a, n) ;; X0 <= W1 := h2 ;; W1 <= 3*YY := assoc_l(3n, q, Nat.add(s, k)) ;; YY <= PS + PV := same_l(Nat.mul(q, Nat.add(s, k)), Nat.add(Nat.mul(q, s), Nat.mul(q, k)), split_mul(q, s, k)) ;;
    60*PS <= U1 := assoc_r(60n, q, s) ;; 60*PV <= V1 := assoc_r(60n, q, k)}}@

def rate_fits(+a: Nat, +p: Nat, +le: R.Le(R.Rate{{a, p}}, R.Rate{{3n, 1n}})) -> T.Le(Nat.mul(4n, a), Nat.mul(2n, Nat.mul(3n, 1n+p))):
  @lin{{4*AA <= 2*(3*(1 + P)) ;; AA: a ;; P: p ;; A2: Nat.mul(a, 2n) ;; 2*AA <= A2 := A.le_of_eq(Nat.mul(2n, a), Nat.mul(a, 2n), A.mul_comm(2n, a)) ;; A2 <= 3*(1 + P) := le}}@

# An inlet brings at most 11 items a second, less than one a tick.
def low_rate(+n: Nat, +d: Nat, +h: R.Le(R.Rate{{n, d}}, R.Rate{{11n, 0n}})) -> T.Le(n, sixty(d)):
  +h1 = {{(%A.mul_one(n) : T.Le(_, Nat.mul(11n, 1n+d)); h) : T.Le(n, Nat.mul(11n, 1n+d))}}
  @lin{{N <= P + 59*(1 + P) ;; N: n ;; P: d ;; N <= 11*(1 + P) := h1}}@

def sup_two(+a: Nat, +p: Nat, +n: Nat, +d: Nat, +h: R.Le(R.Rate{{Nat.mul(1n, a), p}}, R.Rate{{n, d}})) -> T.Le(Nat.mul(Nat.mul(4n, a), 1n+sixty(d)), Nat.mul(Nat.mul(80n, Nat.mul(3n, 1n+p)), n)):
  +h2 = {{(%A.one_mul(a) : T.Le(Nat.mul(_, 1n+d), Nat.mul(n, 1n+p)); h) : T.Le(Nat.mul(a, 1n+d), Nat.mul(n, 1n+p))}}
  @lin{{X0 <= Y0 ;; X0: Nat.mul(Nat.mul(4n, a), 1n+sixty(d)) ;; Y0: Nat.mul(Nat.mul(80n, Nat.mul(3n, 1n+p)), n) ;; X1: Nat.mul(a, Nat.mul(60n, 1n+d)) ;; AD: Nat.mul(a, 1n+d) ;; NP: Nat.mul(n, 1n+p) ;; PN: Nat.mul(1n+p, n) ;; Y1: Nat.mul(Nat.mul(3n, 1n+p), n) ;;
    X0 <= 4*X1 := assoc_l(4n, a, Nat.mul(60n, 1n+d)) ;; X1 <= 60*AD := A.le_of_eq(Nat.mul(a, Nat.mul(60n, 1n+d)), Nat.mul(60n, Nat.mul(a, 1n+d)), pull(a, 60n, 1n+d)) ;; AD <= NP := h2 ;; NP <= PN := A.le_of_eq(Nat.mul(n, 1n+p), Nat.mul(1n+p, n), A.mul_comm(n, 1n+p)) ;;
    3*PN <= Y1 := assoc_r(3n, 1n+p, n) ;; 80*Y1 <= Y0 := assoc_r(80n, Nat.mul(3n, 1n+p), n)}}@
''')
RP=lambda t,nm: f'plant_of(K.gain_of({t}), K.full_of({t}), turn1(l), turn2(l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}}), {nm})'
RB='+l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,\n  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 1n})'
RA='l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le'
JOB=lambda t: f'G.Job{{Rs.blast_compound(), Pair.two_fed(R.Rate{{cn, cd}}, R.Rate{{sn, sd}}), {t}, l}}'
P(f'''
# The mixers' two numbers are the ones of BlastClock.
def run_same(t: M.Timing, +l: B.Luck, +q1: R.Rate, +q2: R.Rate) -> {{Pair.emb(Pair.run0(t, l, q1, q2)) == Pair.emb(Run{{Env{{K.gain_of(t), K.full_of(t), turn1(l), turn2(l), R.per_tick(q1), R.per_tick(q2)}}, u0()}}) : G.Live}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

# cn, cd, sn, sd: what the print is connected for. en, ed, fn, fd: what is guaranteed.''')
for t,nm,out,Q,num,K_,sums,gain,end,law_,wrap in (
  ('M.Nominal{}','0n','G.report','out_sold','a','Nat.mul(1n+p, 1957n)','sells','gain_sil','end_K','beh',lambda x:x),
  ('M.Float{}','10n','(y => L.work(y))','out_work','Nat.mul(80n, a)','Nat.mul(Nat.mul(60n, 1n+p), 1441n)','toils','gain_work','end_W','toil',lambda x:f'G.aim(10n, {x})')):
    SL=f'{sums}(w, {t}, turn1(l), turn2(l), u0())'; GN=f"L.gained(~{out}, w, {RP(t,nm)}, {ST('u0()')})"; NUM='R.per_tick(R.Rate{a, p})' if Q=='out_sold' else 'R.per_tick(L.times(R.Rate{80n, 0n}, R.Rate{a, p}))'
    RUN=f'Pair.emb(Pair.run0({t}, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}}))'; RUN2=f'Pair.emb(Run{{Env{{K.gain_of({t}), K.full_of({t}), turn1(l), turn2(l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}})}}, u0()}})'
    SF=lambda x: f'L.sure_from(~{out}, {NUM}, 1n, guard(en, ed, fn, fd), {wrap(x)})'
    P(f'''
def {Q}.at(+w: +List<S.Haul>, {RB}, +ow: Owes(w, {t}, turn1(l), turn2(l), en, sixty(ed), fn, sixty(fd), 0n, 0n, u0())) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, {GN})), {K_})):
  %Equal.sym(Nat, {GN}, {SL}, {gain}(w, {t}, turn1(l), turn2(l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}}), u0())) :
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), {K_}))
  A.covers_of_le(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, {SL})), {K_}), {end}(a, p, S.ticks(w), {SL},
    {law_}(w, turn1(l), turn2(l), Nat.mul(3n, 1n+p), Nat.mul(4n, a), 0n, en, sixty(ed), fn, sixty(fd), 0n, 0n, 0n, 0n, u0(), rate_fits(a, p, le), low_rate(en, ed, tc), low_rate(fn, fd, ts), sup_two(a, p, en, ed, hc), sup_two(a, p, fn, fd, hs), ow, good0({t}, Nat.mul(3n, 1n+p), Nat.mul(4n, a), sixty(ed), sixty(fd)))))

def {Q}({RB}) -> {SF(f'G.init({JOB(t)})')}:
  %Equal.sym(G.Live, G.init({JOB(t)}), {RUN}, Pair.init_eq({t}, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})) : {SF('_')}
  %Equal.sym(G.Live, {RUN}, {RUN2}, run_same({t}, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})) : {SF('_')}
  ({K_}, +w => fair => {Q}.at(w, {RA},
    owes_fair(w, {t}, turn1(l), turn2(l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}}), {nm}, en, sixty(ed), fn, sixty(fd), u0(), fair)))
''')
P(f'''
# The 2x6 with two mixers: 12 tiles, cost 117.
def pair() -> U.Print:
  U.Print{{12n, 117n, Pair.two_fed(R.Rate{{3n, 1n}}, R.Rate{{3n, 1n}})}}

def Meets(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(pair())), rs, Rs.blast_compound(), r, G.tiles_of(U.base_of(pair())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.blast_compound(), r, 1n, L.asked(L.supplied(U.base_of(pair()), gs)), U.begin(Rs.blast_compound(), pair(), rs, M.Nominal{{}}, l), U.begin(Rs.blast_compound(), pair(), rs, M.Float{{}}, l))

def held2(r: R.Rate, x: R.Rate, y: R.Rate, v: R.Rate, w: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{3n, 1n}}), +h: Meets([x, y], r), +g: Meets([v, w], r)) -> Held([x, y], [v, w], r, l):
  match r x y v w:
    case R.Rate{{+a, +p}} R.Rate{{+cn, +cd}} R.Rate{{+sn, +sd}} R.Rate{{+en, +ed}} R.Rate{{+fn, +fd}}:
      (+g1, +g2) = g
      (+hc, +tc) = g1
      (+g3, +g4) = g2
      (+hs, +ts) = g3
      (out_sold(l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le), (out_work(l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le), Unit{{}}))

def held(rs: +List<R.Rate>, gs: +List<R.Rate>, r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{3n, 1n}}), +h: Meets(rs, r), +g: Meets(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{{}}:
      no_way(Held(Nil{{}}, gs, r, l), h)
    case Con{{x, Nil{{}}}}:
      (+h1, +h2) = h
      no_way(Held([x], gs, r, l), h2)
    case Con{{x, Con{{y, Con{{z, more}}}}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      no_way(Held(Con{{x, Con{{y, Con{{z, more}}}}}}, gs, r, l), h4)
    case Con{{x, Con{{y, Nil{{}}}}}}:
      match gs:
        case Nil{{}}:
          no_way(Held([x, y], Nil{{}}, r, l), g)
        case Con{{v, Nil{{}}}}:
          (+g1, +g2) = g
          no_way(Held([x, y], [v], r, l), g2)
        case Con{{v, Con{{w, Con{{z, more}}}}}}:
          (+g1, +g2) = g
          (+g3, +g4) = g2
          no_way(Held([x, y], Con{{v, Con{{w, Con{{z, more}}}}}}, r, l), g4)
        case Con{{v, Con{{w, Nil{{}}}}}}:
          held2(r, x, y, v, w, l, le, h, g)

# The 2x6 with two mixers keeps up at any rate up to 1.5 blast compound a second, for every
# arrival pattern of spore pods and pyratite that keeps the guarantee and every luck: under
# Nominal timing it delivers, under Float the mixers do the work for it.
law pair_any:
  U.AnyUp(Rs.blast_compound(), pair(), R.Rate{{3n, 1n}})

def pair_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    held(rs, gs, r, l, le, h, g)
''')
NOTE='''# The best print known for two mixers, the 2x6 of 12 tiles and cost 117, keeps up at every
# rate up to the mixers' 1.5 blast compound a second, whatever pattern spore pods and pyratite come in, for
# every luck: under Nominal timing it delivers, under Float the mixers do the work for it (AnyUp of GenUp for the recipe blast compound).
# It never falls more than 33 items, or 1441 ticks of work, behind. Written by explore/blast/two/any.py
# after KilnAny.bend.'''
if __name__=='__main__':
    write('BlastPairAny',NOTE,[('Tk1','BlastPairTick'),('Fe','BlastPairFeed'),('Ov1','BlastPairOven'),('Ln','BlastPairLine'),('Pair','BlastPair'),('Two','TwoRuns')],'\n'.join(o),[('I','../Inventory'),('K','BlastClock'),('S','AnySupply'),('L','GenLaw'),('Rs','GenRecipes'),('U','GenUp')])
